//! rt — base-linux runner: loads a Mach-O image and its dyld-style dylibs
//! through `darwulator-dyld` and runs it against the Rust libSystem + objc
//! runtime. The easyos backend will reuse the same dyld crate with an
//! easyrt-backed `dyld::Host` inside the ring-3 `darwinserver`.

use std::collections::HashMap;
use core::ffi::c_void;

fn host_symbols() -> HashMap<String, u64> {
    darwulator_objc::objc_init();
    darwulator_corefoundation::init();
    let mut syms: HashMap<String, u64> = HashMap::new();
    for (name, addr) in darwulator_libsystem::symbol_table() {
        syms.insert(name.to_string(), addr as u64);
    }
    for (name, addr) in darwulator_objc::symbol_table() {
        syms.insert(name.to_string(), addr as u64);
    }
    for (name, addr) in darwulator_corefoundation::symbol_table() {
        syms.insert(name.to_string(), addr as u64);
    }
    // Apple Clang-module mangling uses `So<len>ObjCClassC` for NS types, while
    // our Swift modules use `AA<len>ObjCClassC` / `So...C` differently.  When a
    // symbol is not found under its Apple spelling, the dyld resolver falls
    // back here: try replacing the `So<len>NameC` prefix with `AA<len>NameC`
    // and vice versa using the loaded dylibs' exports (populated below).
    syms
}

pub fn run_macho(file: &[u8]) -> Result<i64, String> {
    let syms = host_symbols();
    let syms: darwulator_dyld::HashMap<String, u64> = syms.into_iter().collect();
    let mut host = darwulator_dyld::LinuxHost::new(syms);
    let mut next_base: u64 = 0x2_0000_0000;
    let libs = darwulator_dyld::load_dylibs(&mut host, file, &mut next_base)?;
    let img = darwulator_dyld::load_exec(&mut host, file, &libs)?;

    // Register images for dladdr (used by libswiftCore's runtime path init).
    {
        let mut pathbuf = b"main\0".to_vec();
        unsafe { darwulator_libsystem::dw_register_image(img.base as usize, (img.base + 0x1000_0000) as usize, pathbuf.as_mut_ptr()); }
        std::mem::forget(pathbuf);
        for lib in &libs {
            let mut p = lib.path.clone().into_bytes();
            p.push(0);
            let ptr = p.as_ptr();
            std::mem::forget(p);
            unsafe { darwulator_libsystem::dw_register_image(lib.base as usize, (lib.base + 0x1000_0000) as usize, ptr); }
        }
    }
    eprintln!(
        "[darwulator] loaded image base={:#x} entry={:#x} segments={} dylibs={:?}",
        img.macho.base,
        img.macho.entry.unwrap_or(0),
        img.macho.segments.len(),
        img.macho.dylibs
    );

    // Register Darwin thread-local variable descriptors (__thread_vars) so
    // __tlv_bootstrap can allocate per-thread blocks.
    for lib in std::iter::once(&img).chain(libs.iter()) {
        register_tlv(&lib.macho, lib.slide);
    }

    // Wire libswiftCore's Swift class initializer so Swift @objc class
    // metadata (field offsets) is completed before ObjC alloc/message sends.
    {
        let mut init_fn = 0usize;
        for lib in libs.iter() {
            if lib.path.contains("libswiftCore.dylib") {
                if let Some(&a) = lib.exports.get("_swift_getInitializedObjCClass") {
                    init_fn = a as usize;
                }
            }
        }
        if init_fn != 0 {
            darwulator_objc::dw_objc_set_swift_initializer(init_fn);
        }
    }

    // Register Objective-C / Swift classes from every loaded image's
    // __objc_classlist so objc_getClass/NSClassFromString can find them.
    for (file, macho, slide) in std::iter::once((img.file.clone(), img.macho.clone(), img.slide))
        .chain(libs.iter().map(|l| (l.file.clone(), l.macho.clone(), l.slide)))
    {
        register_objc_classes(&file, &macho, slide);
        register_unwind_image(&macho, slide);
    }

    // Invoke +load on every registered class (after all classes are known,
    // before dylib initializers and the main entry).
    darwulator_objc::dw_objc_call_all_loads();

    // Install the ObjC exception personality hooks (NSException EHTYPE class,
    // +[NSException raise:format:]) once all images' classes are registered.
    darwulator_objc::dw_objc_install_exceptions();

    // Register every loaded image's exports with dlopen/dlsym.
    register_dl_images(&img, &libs);

    // Run dylib initializers (dependency order) before the main entry.
    for lib in &libs {
        let n = darwulator_loader::run_init_offsets(&lib.file, &lib.macho, lib.slide)?;
        if n > 0 { eprintln!("[darwulator] {}: {} initializer(s)", lib.path, n); }
    }
    // Initialize Swift class metadata (field offsets / vpWvd symbols) for
    // Tier-2 Swift modules by invoking each class metadata accessor (`...CMa`)
    // with a null "requested metadata" argument, exactly as Swift callers do.
    init_swift_class_metadata(&libs);
    let entry = img.macho.entry.ok_or("no entry point")?;
    // Give the guest a writable %gs TLS anchor (Go runtime uses %gs:0x30).
    unsafe { darwulator_libsystem::dw_init_gs_base(); }
    // LC_UNIXTHREAD binaries (Go) read argc/argv from the initial stack.
    if img.macho.unixthread {
        unsafe { darwulator_libsystem::dw_unixthread_entry(entry as usize); }
    }
    // Darwin executables enter via `main(argc, argv, envp)`; pass the real
    // arguments instead of leaving rdi/rsi/rdx as garbage.
    let f: extern "C" fn(i32, *mut *mut u8, *mut *mut u8) -> i64 = unsafe { std::mem::transmute(entry as *const ()) };
    let rc = f(darwulator_libsystem::guest_argc(), darwulator_libsystem::guest_argv_ptr(), darwulator_libsystem::environ_ptr());
    darwulator_libsystem::dw_run_tlv_dtors();
    darwulator_libsystem::dw_run_atexit();
    Ok(rc)
}

/// Register `__thread_vars` descriptors with libsystem's TLV bootstrap.
fn register_tlv(m: &darwulator_loader::MachO, slide: u64) {
    let Some(vars) = m.section("__DATA", "__thread_vars") else { return; };
    if vars.size == 0 { return; }
    let data = m.section("__DATA", "__thread_data");
    let bss = m.section("__DATA", "__thread_bss");
    let init = data.map(|s| (s.addr + slide) as usize).unwrap_or(0);
    let size = data.map(|s| s.size).unwrap_or(0) + bss.map(|s| s.size).unwrap_or(0);
    let count = (vars.size / 24) as usize;
    darwulator_libsystem::dw_tlv_register((vars.addr + slide) as usize, count, init, size as usize);
}

/// Publish loaded images (install name -> exports) to libsystem's dlopen/dlsym.
fn register_dl_images(img: &darwulator_dyld::Lib, libs: &[darwulator_dyld::Lib]) {
    fn add(lib: &darwulator_dyld::Lib) {
        let mut names: Vec<std::ffi::CString> = Vec::new();
        let mut addrs: Vec<usize> = Vec::new();
        for (k, v) in &lib.exports {
            if let Ok(c) = std::ffi::CString::new(k.as_str()) {
                names.push(c);
                addrs.push(*v as usize);
            }
        }
        let name_ptrs: Vec<*const u8> = names.iter().map(|c| c.as_ptr() as *const u8).collect();
        let mut path = lib.path.clone().into_bytes();
        path.push(0);
        unsafe {
            darwulator_libsystem::dl_shim::dw_dl_register_image(
                path.as_ptr(),
                name_ptrs.as_ptr(),
                addrs.as_ptr(),
                addrs.len(),
            );
        }
    }
    add(img);
    for l in libs {
        add(l);
    }
    // Host runtime symbols (objc/libSystem/CF) are visible through dlsym.
    {
        let syms = host_symbols();
        let mut names: Vec<std::ffi::CString> = Vec::new();
        let mut addrs: Vec<usize> = Vec::new();
        for (k, v) in &syms {
            if let Ok(c) = std::ffi::CString::new(k.as_str()) {
                names.push(c);
                addrs.push(*v as usize);
            }
        }
        let name_ptrs: Vec<*const u8> = names.iter().map(|c| c.as_ptr() as *const u8).collect();
        let mut path = b"libSystem.B.dylib\0".to_vec();
        unsafe {
            darwulator_libsystem::dl_shim::dw_dl_register_image(
                path.as_ptr(),
                name_ptrs.as_ptr(),
                addrs.as_ptr(),
                addrs.len(),
            );
        }
        let mut path2 = b"libobjc.A.dylib\0".to_vec();
        unsafe {
            darwulator_libsystem::dl_shim::dw_dl_register_image(
                path2.as_ptr(),
                name_ptrs.as_ptr(),
                addrs.as_ptr(),
                addrs.len(),
            );
        }
    }
}

/// Register an image's compact-unwind / eh_frame sections with the unwinder.
/// Call every Swift class metadata accessor (`...CMa`) exported by
/// libFoundation so stored-property offsets (`vpWvd`) are populated before
/// ObjC code allocates and initializes those classes (e.g. NSString.cf).
fn init_swift_class_metadata(libs: &[darwulator_dyld::Lib]) {
    for lib in libs {
        let is_fnd = lib.path.ends_with("libFoundation.dylib");
        let is_appkit = lib.path.ends_with("libAppKit.dylib");
        if !is_fnd && !is_appkit { continue; }
        let mut names: Vec<&String> = lib.exports.keys()
            .filter(|n| {
                if !n.ends_with("CMa") { return false; }
                if is_fnd {
                    return n.contains("NSString") || n.contains("NSData") || n.contains("NSArray")
                        || n.contains("NSDictionary") || n.contains("NSURL");
                }
                // AppKit: only classes our ObjC clients allocate directly.
                n.contains("NSImageCMa") || n.contains("NSImageRepCMa")
                    || n.contains("NSBitmapImageRepCMa") || n.contains("NSApplicationCMa")
                    || n.contains("NSWindowCMa") || n.contains("NSViewCMa")
            })
            .collect();
        names.sort();
        for n in names {
            if let Some(&addr) = lib.exports.get(n) {
                if std::env::var("DW_CMA_DEBUG").is_ok() { eprintln!("[cma] {}", n); }
                let f: extern "C" fn(usize) -> usize = unsafe { std::mem::transmute(addr as *const ()) };
                let _ = f(0);
            }
        }
    }
}

fn register_unwind_image(macho: &darwulator_loader::MachO, slide: u64) {
    let ui = macho.section("__TEXT", "__unwind_info");
    let eh = macho.section("__TEXT", "__eh_frame");
    let (uip, uil) = match ui {
        Some(s) if s.size > 0 => ((s.addr + slide) as *const u8, s.size as usize),
        _ => (std::ptr::null(), 0),
    };
    let (ehp, ehl) = match eh {
        Some(s) if s.size > 0 => ((s.addr + slide) as *const u8, s.size as usize),
        _ => (std::ptr::null(), 0),
    };
    let end = macho.segments.iter().map(|s| s.vmaddr + s.vmsize).max().unwrap_or(macho.base) + slide;
    unsafe {
        darwulator_objc::dw_register_unwind_image(macho.base as usize + slide as usize, end as usize, uip, uil, ehp, ehl);
    }
}

/// Walk __objc_classlist and register each class's name -> class pointer.
fn register_objc_classes(file: &[u8], macho: &darwulator_loader::MachO, slide: u64) {
    for seg in ["__DATA_CONST", "__DATA"] {
        let Some(sec) = macho.section(seg, "__objc_classlist") else { continue; };
        if sec.size == 0 || sec.offset == 0 { continue; }
        let n = (sec.size / 8) as usize;
        for i in 0..n {
            let p = (sec.addr + slide + (i as u64) * 8) as *const u64;
            let cls = unsafe { *p } as usize;
            if cls < 0x10000 || cls % 8 != 0 { continue; }
            unsafe {
                let data = (*((cls + 32) as *const u64) as usize) & !7usize;
                if data < 0x10000 || data % 8 != 0 { continue; }
                let name = *((data + 0x18) as *const u64) as *const u8;
                if !name.is_null() && (name as usize) >= 0x10000 {
                    darwulator_objc::dw_objc_register_class(name, cls as *const darwulator_objc::Class);
                }
            }
        }
        let _ = file;
        // Categories: __objc_catlist entries are category_t pointers:
        // { name, cls, instanceMethods, classMethods, protocols, ... }.
        let Some(csec) = macho.section(seg, "__objc_catlist") else { continue; };
        if csec.size == 0 { continue; }
        let cn = (csec.size / 8) as usize;
        for i in 0..cn {
            let p = (csec.addr + slide + (i as u64) * 8) as *const u64;
            let cat = unsafe { *p } as *const u64;
            if cat.is_null() { continue; }
            unsafe {
                let cls = *cat.add(1) as usize;
                let methods = *cat.add(2) as usize;
                let class_methods = *cat.add(3) as usize;
                if cls != 0 && methods != 0 {
                    darwulator_objc::dw_objc_register_category(cls as *const darwulator_objc::Class, methods as *const darwulator_objc::MethodList);
                }
                if cls != 0 && class_methods != 0 {
                    // Category class methods are attached to the metaclass
                    // (class->isa), which is where objc_msgSend lookups start
                    // for class-method messages.
                    let meta = (*(cls as *const u64) as usize) & !7usize;
                    if meta != 0 {
                        darwulator_objc::dw_objc_register_category(meta as *const darwulator_objc::Class, class_methods as *const darwulator_objc::MethodList);
                    }
                }
            }
        }
    }
}

fn main() {
    let args: Vec<String> = std::env::args().collect();
    if args.len() >= 2 && args[1] == "--dump-symbols" {
        let mut names: Vec<String> = host_symbols().keys().cloned().collect();
        names.sort();
        for n in names { println!("{n}"); }
        return;
    }
    if args.len() < 2 {
        eprintln!("usage: darwulator-rt <macho>");
        std::process::exit(2);
    }
    darwulator_libsystem::init_args(&args);
    // dyld's @executable_path must resolve against the guest Mach-O, not the
    // host darwulator-rt launcher (GUI .app bundles rely on it for Frameworks).
    if args.len() >= 2 {
        std::env::set_var("DW_GUEST_EXE", &args[1]);
    }
    darwulator_libsystem::init_guest_args(&args);
    // Host-only: when the sandbox makes /tmp read-only (easyos zones use
    // Landlock), transparently redirect guest /tmp paths to $TMPDIR so the
    // prebuilt tests that hard-code /tmp still work.  Inside easyos /tmp is
    // writable and TMPDIR is unset, so nothing changes there.
    if std::env::var_os("DW_TMP_REDIR").is_none() {
        let tmp = std::path::Path::new("/tmp");
        let probe = tmp.join(format!(".dw_probe_{}", std::process::id()));
        let writable = std::fs::OpenOptions::new().write(true).create_new(true).open(&probe).is_ok();
        if writable { let _ = std::fs::remove_file(&probe); }
        if !writable {
            if let Some(t) = std::env::var_os("TMPDIR") {
                if !t.is_empty() {
                    let t = std::path::PathBuf::from(t);
                    let _ = std::fs::create_dir_all(&t);
                    std::env::set_var("DW_TMP_REDIR", t);
                }
            }
        }
    }
    let data = match std::fs::read(&args[1]) {
        Ok(d) => d,
        Err(e) => { eprintln!("read {}: {e}", args[1]); std::process::exit(1); }
    };
    match run_macho(&data) {
        Ok(rc) => std::process::exit(rc as i32),
        Err(e) => { eprintln!("[darwulator] error: {e}"); std::process::exit(1); }
    }
}
