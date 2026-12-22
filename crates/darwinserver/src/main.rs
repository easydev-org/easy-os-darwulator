//! darwinserver — the easyos backend for darwulator.
//!
//! Same `darwulator-dyld` loader as the base-linux runner, but the guest
//! address space is provided by an easyrt-shaped VSpace/Frame Vmm
//! (`vmm::EasyrtVmm`) instead of host `mmap`, and file-system access goes
//! through the easyos `FsSession` wire protocol (`fsproto::EasyosFsClient`).
//!
//! On base-linux this binary runs the whole pipeline with:
//!   * `vmm::SimEasyrtSys` — a faithful model of easyrt's base-linux
//!     VSpace/Frame backend (backing memfd sliced into 4 KiB frames, mapped
//!     with MAP_SHARED|MAP_FIXED into a VSpace);
//!   * `fsproto::InProcImageServer` — a CUBEIMG1 image server speaking the
//!     imagefs_rs request/reply envelope and buffer layout;
//!   * `--selftest`: loads the Foundation module + a test Mach-O through the
//!     easyrt Vmm, and runs the FsSession client against the image server.
//!
//! On easyos the same `EasyrtVmm` / `EasyosFsClient` code is driven by
//! `easyrt::frame_create`/`vspace_create`/`vspace_map_rights` and the easyrt
//! `FsSession` transport.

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

/// Install the easyos FsSession wire-protocol client (served from a CUBEIMG1
/// image in-process on base-linux) as the active Foundation fs backend.
fn install_easyos_fs(image_path: &str) -> bool {
    let Ok(data) = std::fs::read(image_path) else { return false; };
    let Some(image) = darwulator_libsystem::fs_session::ImageFs::parse(data) else { return false; };
    let server = fsproto::InProcImageServer::new(image);
    let client: &'static fsproto::EasyosFsClient<fsproto::InProcImageServer> =
        Box::leak(Box::new(fsproto::EasyosFsClient::new(server)));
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
    // Normal mode: load the Mach-O through the easyrt-shaped Vmm and run it.
    let data = match std::fs::read(&macho_path) {
        Ok(d) => d,
        Err(e) => { eprintln!("darwinserver: read {}: {e}", macho_path); std::process::exit(1); }
    };
    let sys = match vmm::SimEasyrtSys::new() {
        Some(s) => s,
        None => { eprintln!("darwinserver: easyrt backing init failed"); std::process::exit(1); }
    };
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
    std::process::exit(f() as i32);
}

/// Self-test: (1) load the Foundation module + a Mach-O through the easyrt
/// VSpace/Frame Vmm (fixups resolved, initializers run), (2) run the easyos
/// FsSession wire-protocol client against a CUBEIMG1 image server.
fn selftest(image_path: &str, macho_path: &str) -> i32 {
    // ---- FsSession client over the easyos wire protocol ----
    let img_data = match std::fs::read(image_path) {
        Ok(d) => d,
        Err(e) => { eprintln!("selftest: read image: {e}"); return 1; }
    };
    let image = match darwulator_libsystem::fs_session::ImageFs::parse(img_data) {
        Some(i) => i,
        None => { eprintln!("selftest: bad CUBEIMG1 image"); return 1; }
    };
    let server = fsproto::InProcImageServer::new(image);
    let client = fsproto::EasyosFsClient::new(server);
    let motd = client.read_file("/etc/motd").unwrap_or_default();
    let motd_s = String::from_utf8_lossy(&motd);
    let etc = client.listdir("/etc").unwrap_or_default();
    let size = client.size("/usr/lib/data.bin");
    let is_dir = client.is_dir("/usr/lib");
    let missing = !client.exists("/etc/nope");
    let calls = client.transport.calls.load(std::sync::atomic::Ordering::Relaxed);
    println!("fsclient=motd=\"{}\" etc={:?} size={} dir={} missing={} calls={}",
        motd_s, etc, size, is_dir, missing, calls);
    let ok_fs = motd_s == "hello from CUBEIMG1" && etc == vec!["hostname".to_string(), "motd".to_string()]
        && size == 5 && is_dir && missing && calls >= 5;
    if !ok_fs {
        println!("PHASE1_DARWINSERVER_FAIL (fs)");
        return 1;
    }

    // ---- dyld through the easyrt-shaped Vmm ----
    let sys = match vmm::SimEasyrtSys::new() {
        Some(s) => s,
        None => { eprintln!("selftest: SimEasyrtSys init failed"); return 1; }
    };
    let mut evmm = match vmm::EasyrtVmm::new(sys) {
        Some(v) => v,
        None => { eprintln!("selftest: vspace_create failed"); return 1; }
    };
    let macho_data = match std::fs::read(macho_path) {
        Ok(d) => d,
        Err(e) => { eprintln!("selftest: read macho: {e}"); return 1; }
    };
    let mut host = darwulator_dyld::VmmHost::new(Box::new(evmm), host_symbols());
    // Point the loader at the repo's test library dirs.
    host.lib_dirs = vec![PathBuf::from("tests/swiftlibs"), PathBuf::from("tests/foundation"), PathBuf::from("swift/ObjectiveC")];
    let mut next_base: u64 = 0x2_0000_0000;
    if std::env::var_os("DARWINSERVER_DEBUG").is_some() { eprintln!("[dbg] load_dylibs start"); }
    let libs = match darwulator_dyld::load_dylibs(&mut host, &macho_data, &mut next_base) {
        Ok(l) => l,
        Err(e) => { eprintln!("selftest: dyld error: {e}"); println!("PHASE1_DARWINSERVER_FAIL (dyld)"); return 1; }
    };
    if std::env::var_os("DARWINSERVER_DEBUG").is_some() { eprintln!("[dbg] load_dylibs done: {} libs", libs.len()); }
    if std::env::var_os("DARWINSERVER_DEBUG").is_some() { eprintln!("[dbg] load_exec start"); }
    let img = match darwulator_dyld::load_exec(&mut host, &macho_data, &libs) {
        Ok(i) => i,
        Err(e) => { eprintln!("selftest: exec error: {e}"); println!("PHASE1_DARWINSERVER_FAIL (exec)"); return 1; }
    };
    if std::env::var_os("DARWINSERVER_DEBUG").is_some() { eprintln!("[dbg] load_exec done"); }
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
    println!("dylibs={:?}", libs.iter().map(|l| l.path.clone()).collect::<Vec<_>>());
    let ok_dyld = img.base != 0 && !libs.is_empty() && mapped_pages > 0
        && frames >= mapped_pages as usize && maps >= mapped_pages as usize && protects > 0;
    if ok_dyld {
        println!("PHASE1_DARWINSERVER_PASS");
        0
    } else {
        println!("PHASE1_DARWINSERVER_FAIL (dyld empty)");
        1
    }
}
