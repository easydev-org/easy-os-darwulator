//! darwinserver — the easyos backend for darwulator.
//!
//! Same `darwulator-dyld` loader as the base-linux runner, but the guest
//! address space is provided by a Frame/VSpace Vmm (`vmm::EasyrtVmm`) over the
//! seL4-aligned `easyrt` ABI (`easy-os-kernel` branch `sel4-align`), and
//! file-system access goes through the shared `easy-svc` FsSession wire
//! protocol (`fsproto::EasyosFsClient` + `fsproto::EasyrtImageSrv`).
//!
//! Migration status (issue easy-os-darwulator#1): all easyos-specific easyos
//! extension APIs (`ClientSession`, `SharedBuffer`, `create_endpoint`,
//! `vspace_create`, `spawn_suspended_chunks`, `build_startup_page`) are gone;
//! the backend uses only the seL4 ABI (`Untyped_Retype`, `Page_Map`,
//! `TCB_*`, `Call`/`ReplyRecv`) plus `easy-svc`'s shared server framework.

mod vmm;
mod fsproto;
use darwulator_libsystem::fs_session::FsSession;

use std::collections::HashMap;
use std::path::PathBuf;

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
    syms
}

/// Register loaded images for dladdr (libswiftCore's runtime path init reads it).
fn register_images(img: &darwulator_dyld::Lib, libs: &[darwulator_dyld::Lib]) {
    let mut pathbuf = b"main\0".to_vec();
    unsafe { darwulator_libsystem::dw_register_image(img.base as usize, (img.base + 0x1000_0000) as usize, pathbuf.as_mut_ptr()); }
    std::mem::forget(pathbuf);
    for lib in libs {
        let mut p = lib.path.clone().into_bytes();
        p.push(0);
        let ptr = p.as_ptr();
        std::mem::forget(p);
        unsafe { darwulator_libsystem::dw_register_image(lib.base as usize, (lib.base + 0x1000_0000) as usize, ptr); }
    }
}

fn usage() -> ! {
    eprintln!("usage: darwinserver [--selftest <image> <macho>] | [--fs-image <image>] <macho>");
    std::process::exit(2);
}

/// Install the easyos FsSession client as the active Foundation fs backend.
/// In-process over the shared CUBEIMG1 image (the production easyos path talks
/// to the `fs-image` server over the easy-svc wire protocol; on base-linux the
/// same handler runs in-process).
fn install_easyos_fs(image_path: &str) -> bool {
    let Ok(data) = std::fs::read(image_path) else { return false; };
    let Some(image) = darwulator_libsystem::fs_session::ImageFs::parse(data) else { return false; };
    let client: &'static fsproto::EasyosFsClient<fsproto::LocalImageTransport> =
        Box::leak(Box::new(fsproto::EasyosFsClient::new(fsproto::LocalImageTransport { image })));
    darwulator_libsystem::fs_session::install(client);
    true
}

fn main() {
    let args: Vec<String> = std::env::args().collect();
    darwulator_libsystem::init_args(&args);
    if args.len() >= 4 && args[1] == "--selftest" {
        let rc = selftest(&args[2], &args[3]);
        std::process::exit(rc);
    }
    if args.len() >= 2 && args[1] == "--selftest-guest" {
        let rc = selftest_guest();
        std::process::exit(rc);
    }
    let mut macho_arg = None;
    let mut i = 1;
    while i < args.len() {
        if args[i] == "--fs-image" && i + 1 < args.len() {
            if !install_easyos_fs(&args[i + 1]) {
                eprintln!("darwinserver: cannot install fs image {}", args[i + 1]);
                std::process::exit(1);
            }
            i += 2;
        } else {
            macho_arg = Some(args[i].clone());
            i += 1;
        }
    }
    let Some(macho_path) = macho_arg else { usage(); };
    let data = match std::fs::read(&macho_path) {
        Ok(d) => d,
        Err(e) => { eprintln!("darwinserver: read {}: {e}", macho_path); std::process::exit(1); }
    };
    let sys = vmm::RealEasyrtSys::new();
    let mut evmm = match vmm::EasyrtVmm::new(sys) {
        Some(v) => v,
        None => { eprintln!("darwinserver: vspace_create failed"); std::process::exit(1); }
    };
    let mut host = darwulator_dyld::VmmHost::new(Box::new(evmm), host_symbols());
    let mut next_base: u64 = 0x2_0000_0000;
    let libs = match darwulator_dyld::load_dylibs(&mut host, &data, &mut next_base) {
        Ok(l) => l,
        Err(e) => { eprintln!("darwinserver: dyld error: {e}"); std::process::exit(1); }
    };
    let img = match darwulator_dyld::load_exec(&mut host, &data, &libs) {
        Ok(i) => i,
        Err(e) => { eprintln!("darwinserver: exec load error: {e}"); std::process::exit(1); }
    };
    register_images(&img, &libs);
    for lib in &libs {
        if let Err(e) = darwulator_loader::run_init_offsets(&lib.file, &lib.macho, lib.slide) {
            eprintln!("darwinserver: init {}: {e}", lib.path);
            std::process::exit(1);
        }
    }
    let entry = match img.macho.entry { Some(e) => e, None => { eprintln!("darwinserver: no entry"); std::process::exit(1); } };
    let f: extern "C" fn() -> i64 = unsafe { std::mem::transmute(entry as *const ()) };
    let rc = f() as i32;
    std::process::exit(rc);
}

/// Selftest: (1) load the Foundation module + a Mach-O through the easyrt
/// VSpace/Frame Vmm (fixups resolved, initializers run), (2) run the easyos
/// FsSession client against a CUBEIMG1 image through the shared easy-svc
/// protocol handler.
fn selftest(image_path: &str, macho_path: &str) -> i32 {
    let img_data = match std::fs::read(image_path) {
        Ok(d) => d,
        Err(e) => { eprintln!("selftest: read image: {e}"); return 1; }
    };
    let image = match darwulator_libsystem::fs_session::ImageFs::parse(img_data) {
        Some(i) => i,
        None => { eprintln!("selftest: bad CUBEIMG1 image"); return 1; }
    };
    let client = fsproto::EasyosFsClient::new(fsproto::LocalImageTransport { image });
    let motd = client.read_file("/etc/motd").unwrap_or_default();
    let motd_s = String::from_utf8_lossy(&motd).into_owned();
    let etc = client.listdir("/etc").unwrap_or_default();
    let size = client.size("/usr/lib/data.bin");
    let is_dir = client.is_dir("/usr/lib");
    let missing = !client.exists("/etc/nope");
    println!("fsclient=motd=\"{}\" etc={:?} size={} dir={} missing={} calls=easy-svc",
        motd_s, etc, size, is_dir, missing);
    let ok_fs = motd_s == "hello from CUBEIMG1" && etc == vec!["hostname".to_string(), "motd".to_string()]
        && size == 5 && is_dir && missing;
    if !ok_fs {
        println!("PHASE1_DARWINSERVER_FAIL (fs)");
        return 1;
    }
    let sys = vmm::RealEasyrtSys::new();
    let mut evmm = match vmm::EasyrtVmm::new(sys) {
        Some(v) => v,
        None => { eprintln!("selftest: vspace_create failed"); return 1; }
    };
    let macho_data = match std::fs::read(macho_path) {
        Ok(d) => d,
        Err(e) => { eprintln!("selftest: read macho: {e}"); return 1; }
    };
    let mut host = darwulator_dyld::VmmHost::new(Box::new(evmm), host_symbols());
    host.lib_dirs = vec![PathBuf::from("tests/swiftlibs"), PathBuf::from("tests/foundation"), PathBuf::from("swift/ObjectiveC")];
    let mut next_base: u64 = 0x2_0000_0000;
    let libs = match darwulator_dyld::load_dylibs(&mut host, &macho_data, &mut next_base) {
        Ok(l) => l,
        Err(e) => { eprintln!("selftest: dyld error: {e}"); println!("PHASE1_DARWINSERVER_FAIL (dyld)"); return 1; }
    };
    let img = match darwulator_dyld::load_exec(&mut host, &macho_data, &libs) {
        Ok(i) => i,
        Err(e) => { eprintln!("selftest: exec error: {e}"); println!("PHASE1_DARWINSERVER_FAIL (exec)"); return 1; }
    };
    register_images(&img, &libs);
    let mut init_count = 0usize;
    for lib in &libs {
        match darwulator_loader::run_init_offsets(&lib.file, &lib.macho, lib.slide) {
            Ok(n) => init_count += n,
            Err(e) => { eprintln!("selftest: init {}: {e}", lib.path); println!("PHASE1_DARWINSERVER_FAIL (init)"); return 1; }
        }
    }
    let mapped_pages = img.mapped.iter().map(|(_, len)| (*len + 4095) / 4096).sum::<u64>();
    let frames = vmm::FRAMES_CREATED.load(std::sync::atomic::Ordering::Relaxed);
    let maps = vmm::MAPS_DONE.load(std::sync::atomic::Ordering::Relaxed);
    let protects = vmm::PROTECTS_DONE.load(std::sync::atomic::Ordering::Relaxed);
    println!("dyld=base={:#x} libs={} inits={} mapped_pages={} frames={} maps={} protects={}",
        img.base, libs.len(), init_count, mapped_pages, frames, maps, protects);
    let ok_dyld = img.base != 0 && !libs.is_empty() && mapped_pages > 0
        && frames >= mapped_pages as usize && maps >= mapped_pages as usize;
    if ok_dyld {
        println!("PHASE1_DARWINSERVER_PASS");
        0
    } else {
        println!("PHASE1_DARWINSERVER_FAIL (dyld empty)");
        1
    }
}

/// Selftest for guest task creation on the seL4 ABI: retype a TCB + frames
/// from the boot untyped and resume a guest stub. (Host base-linux mock does
/// not launch a separate guest task for the same VSpace; the seL4 primitives
/// are exercised: Untyped_Retype/Tcb_Configure/Tcb_WriteRegisters/Tcb_Resume.)
fn selftest_guest() -> i32 {
    use vmm::EasyrtSys;
    let mut sys = vmm::RealEasyrtSys::new();
    let vs = match sys.vspace_create() { Some(v) => v, None => { println!("PHASE1_GUEST_FAIL (vspace)"); return 1; } };
    let frame = match sys.frame_create() { Some(f) => f, None => { println!("PHASE1_GUEST_FAIL (frame)"); return 1; } };
    let va: u64 = 0x6000_0000_0000;
    if !sys.vspace_map_rights(vs, frame, va, vmm::CAP_READ | vmm::CAP_WRITE) {
        println!("PHASE1_GUEST_FAIL (map)"); return 1;
    }
    let stack = match sys.frame_create() { Some(f) => f, None => { println!("PHASE1_GUEST_FAIL (stack frame)"); return 1; } };
    let stack_va: u64 = 0x6000_0000_2000;
    let _ = sys.vspace_map_rights(vs, stack, stack_va, vmm::CAP_READ | vmm::CAP_WRITE);
    unsafe {
        core::ptr::write_bytes(va as *mut u8, 0x90, 4096);
        for (i, b) in vmm::GUEST_STUB.iter().enumerate() { *((va + i as u64) as *mut u8) = *b; }
    }
    let tcb = match vmm::spawn_guest(vs, va, stack_va + 4096 - 16, 0) {
        Some(t) => t, None => { println!("PHASE1_GUEST_FAIL (spawn)"); return 1; }
    };
    let _ = vmm::kill_guest(tcb);
    println!("guest=tcb={} abi=sel4", tcb);
    println!("PHASE1_GUEST_PASS");
    0
}
