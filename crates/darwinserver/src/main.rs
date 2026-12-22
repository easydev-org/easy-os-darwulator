//! darwinserver — the easyos backend for darwulator.
//!
//! Same `darwulator-dyld` loader as the base-linux runner, but the guest
//! address space is provided by an easyrt-shaped VSpace/Frame Vmm
//! (`vmm::EasyrtVmm`) instead of host `mmap`, and file-system access goes
//! through the easyos `FsSession` wire protocol (`fsproto::EasyosFsClient`).
//!
//! The whole pipeline runs on the vendored `easyrt` crate:
//!   * `vmm::RealEasyrtSys` — `easyrt::frame_create` / `vspace_create` /
//!     `vspace_map_rights` / `vspace_protect` per Mach-O page (the same API on
//!     easyrt's base-linux and microkernel backends);
//!   * `fsproto::EasyrtFsTransport` — a real easyrt per-client fs session
//!     (`create_endpoint` + `ClientSession::open` + SharedBuffer RPC) talking to
//!     an `easyrt::serve_server_session` imagefs server;
//!   * `--selftest` / `--selftest-easyrt`: load a test Mach-O through the Vmm
//!     and run the FsSession client against a CUBEIMG1 image;
//!   * `--fs-image <img> <macho>`: run a Mach-O with the easyrt fs session
//!     installed as the Foundation fs backend.

mod vmm;
mod fsproto;
use darwulator_libsystem::fs_session::FsSession;

use std::collections::HashMap;
use std::path::PathBuf;
use std::sync::atomic::{AtomicI32, Ordering};

/// Pid of the forked easyrt fs-server child (killed when the app finishes).
static FS_CHILD: AtomicI32 = AtomicI32::new(0);

fn stop_fs_child() {
    let pid = FS_CHILD.swap(0, Ordering::Relaxed);
    if pid > 0 {
        extern "C" { fn kill(pid: i32, sig: i32) -> i32; }
        unsafe { kill(pid, 9); }
    }
}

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

/// Install the easyos FsSession wire-protocol client as the active Foundation
/// fs backend, talking to an easyrt per-client fs session server (serving a
/// CUBEIMG1 image with the imagefs_rs protocol) running in a forked task.
fn install_easyos_fs(image_path: &str) -> bool {
    let Ok(data) = std::fs::read(image_path) else { return false; };
    let Some(image) = darwulator_libsystem::fs_session::ImageFs::parse(data) else { return false; };
    let Some(ep) = easyrt::create_endpoint(easyrt::CAP_SEND | easyrt::CAP_RECV | easyrt::CAP_GRANT) else { return false; };
    let Some(srv_fd) = easyrt::linux::endpoint_fd(ep) else { return false; };
    let Some(cli_fd) = easyrt::linux::endpoint_peer_fd(ep) else { return false; };
    match easyrt::linux::fork() {
        Some(0) => {
            // child: close inherited stdio so a caller reading our stdout does
            // not block on the long-lived server process.
            extern "C" { fn close(fd: i32) -> i32; }
            unsafe { close(0); close(1); close(2); }
            // child: serve the fs session protocol over real easyrt
            easyrt::serve_server_session(srv_fd, EasyrtImageSrv { image });
        }
        Some(pid) => {
            FS_CHILD.store(pid as i32, Ordering::Relaxed);
            let Some(transport) = fsproto::EasyrtFsTransport::open(cli_fd) else { return false; };
            let client: &'static fsproto::EasyosFsClient<fsproto::EasyrtFsTransport> =
                Box::leak(Box::new(fsproto::EasyosFsClient::new(transport)));
            darwulator_libsystem::fs_session::install(client);
            true
        }
        None => false,
    }
}

fn main() {
    let args: Vec<String> = std::env::args().collect();
    darwulator_libsystem::init_args(&args);
    if args.len() >= 4 && args[1] == "--selftest" {
        let rc = selftest(&args[2], &args[3]);
        std::process::exit(rc);
    }
    if args.len() >= 4 && args[1] == "--selftest-easyrt" {
        let rc = selftest_easyrt(&args[2], &args[3]);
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
    // Normal mode: load the Mach-O through the easyrt-shaped Vmm and run it.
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
    stop_fs_child();
    std::process::exit(rc);
}


// ---- real easyrt imagefs server (easyos FsSession protocol) ----------------
//
// Serves a CUBEIMG1 image over the real easyrt per-client session server
// (`easyrt::serve_server_session`): OPEN endpoint + SharedBuffer requests with
// the imagefs_rs reply envelope. Used by the `--selftest-easyrt` path so the
// production transport (EasyrtFsTransport) and production Vmm (RealEasyrtSys)
// are exercised end-to-end.

struct EasyrtImageSrv {
    image: darwulator_libsystem::fs_session::ImageFs,
}

fn rd_cstr_local(b: &[u8]) -> String {
    let end = b.iter().position(|&c| c == 0).unwrap_or(b.len());
    String::from_utf8_lossy(&b[..end]).into_owned()
}

impl easyrt::Server for EasyrtImageSrv {
    fn handle(&mut self, req: easyrt::Request) -> easyrt::Action {
        use fsproto::*;
        let mut data = match req.data {
            Some(b) => b,
            None => return easyrt::Action::Reply(reply_err(ERR_INVAL)),
        };
        let slice = data.as_slice();
        let path = rd_cstr_local(&slice[..SESS_HDR.min(slice.len())]);
        let rep: u64 = match req.op {
            SOP_SIZE => match self.image.stat(&path) {
                Some((true, _)) => reply_err(ERR_ISDIR),
                Some((false, sz)) => reply_ok(sz),
                None => reply_err(ERR_NOENT),
            },
            SOP_STAT => match self.image.stat(&path) {
                Some((is_dir, sz)) => {
                    let mut w = reply_ok(sz);
                    if is_dir { w |= STAT_DIR; }
                    w
                }
                None => reply_err(ERR_NOENT),
            },
            SOP_READ => match self.image.stat(&path) {
                Some((true, _)) => reply_err(ERR_ISDIR),
                Some((false, sz)) => match self.image.read_file(&path) {
                    Some(bytes) => {
                        let want = core::cmp::min(req.arg as usize, data.len().saturating_sub(SESS_HDR));
                        let want = core::cmp::min(want, bytes.len());
                        data.as_mut_slice()[SESS_HDR..SESS_HDR + want].copy_from_slice(&bytes[..want]);
                        reply_ok(want as u64)
                    }
                    None => reply_err(ERR_NOENT),
                },
                None => reply_err(ERR_NOENT),
            },
            SOP_READDIR => match self.image.stat(&path) {
                Some((true, _)) => {
                    let names = self.image.listdir(&path).unwrap_or_default();
                    let cap = core::cmp::min(req.arg as usize, data.len().saturating_sub(SESS_HDR));
                    let mut off = 0usize;
                    for name in names {
                        let nb = name.as_bytes();
                        if nb.is_empty() || nb.len() > 255 { continue; }
                        if off + 2 + nb.len() > cap { break; }
                        data.as_mut_slice()[SESS_HDR + off] = self.image.kind_of(&path, &name);
                        data.as_mut_slice()[SESS_HDR + off + 1] = nb.len() as u8;
                        data.as_mut_slice()[SESS_HDR + off + 2..SESS_HDR + off + 2 + nb.len()].copy_from_slice(nb);
                        off += 2 + nb.len();
                    }
                    reply_ok(off as u64)
                }
                Some((false, _)) => reply_err(ERR_NOTDIR),
                None => reply_err(ERR_NOENT),
            },
            _ => reply_err(ERR_INVAL),
        };
        easyrt::Action::Reply(rep)
    }
}

/// Selftest exercising the real easyrt primitives:
///  (1) RealEasyrtSys VSpace/Frame mapping of a Mach-O through dyld;
///  (2) an easyrt per-client fs session server (imagefs protocol) serving a
///      CUBEIMG1 image, driven by EasyrtFsTransport over SharedBuffer + RPC.
fn selftest_easyrt(image_path: &str, macho_path: &str) -> i32 {
    use darwulator_libsystem::fs_session::FsSession;
    // ---- (2) real easyrt fs session over SharedBuffer RPC ----
    let Ok(img_data) = std::fs::read(image_path) else { eprintln!("selftest-easyrt: read image"); return 1; };
    let Some(image) = darwulator_libsystem::fs_session::ImageFs::parse(img_data) else {
        eprintln!("selftest-easyrt: bad image"); return 1;
    };
    let ep = match easyrt::create_endpoint(easyrt::CAP_SEND | easyrt::CAP_RECV | easyrt::CAP_GRANT) {
        Some(e) => e, None => { eprintln!("selftest-easyrt: create_endpoint failed"); return 1; }
    };
    let srv_fd = match easyrt::linux::endpoint_fd(ep) { Some(f) => f, None => { eprintln!("selftest-easyrt: endpoint_fd"); return 1; } };
    let cli_fd = match easyrt::linux::endpoint_peer_fd(ep) { Some(f) => f, None => { eprintln!("selftest-easyrt: endpoint_peer_fd"); return 1; } };
    match easyrt::linux::fork() {
        Some(0) => {
            // child: serve the fs session protocol over real easyrt
            easyrt::serve_server_session(srv_fd, EasyrtImageSrv { image });
        }
        Some(pid) => {
            FS_CHILD.store(pid as i32, Ordering::Relaxed);
            // parent: open a session as a client and drive the imagefs ops
            let transport = match fsproto::EasyrtFsTransport::open(cli_fd) {
                Some(t) => t, None => { println!("PHASE1_DARWINSERVER_EASYRT_FAIL (open)"); return 1; }
            };
            let client = fsproto::EasyosFsClient::new(transport);
            let motd = client.read_file("/etc/motd").unwrap_or_default();
            let motd_s = String::from_utf8_lossy(&motd).into_owned();
            let etc = client.listdir("/etc").unwrap_or_default();
            let size = client.size("/usr/lib/data.bin");
            let is_dir = client.is_dir("/usr/lib");
            let missing = !client.exists("/etc/nope");
            println!("rtfs=motd=\"{}\" etc={:?} size={} dir={} missing={}",
                motd_s, etc, size, is_dir, missing);
            let ok_fs = motd_s == "hello from CUBEIMG1"
                && etc == vec!["hostname".to_string(), "motd".to_string()]
                && size == 5 && is_dir && missing;
            if !ok_fs {
                stop_fs_child();
                println!("PHASE1_DARWINSERVER_EASYRT_FAIL (fs)");
                return 1;
            }
            // ---- (1) dyld through the real easyrt VSpace/Frame Vmm ----
            let sys = vmm::RealEasyrtSys::new();
            let mut evmm = match vmm::EasyrtVmm::new(sys) {
                Some(v) => v, None => { eprintln!("selftest-easyrt: vspace_create failed"); println!("PHASE1_DARWINSERVER_EASYRT_FAIL (vspace)"); return 1; }
            };
            let macho_data = match std::fs::read(macho_path) {
                Ok(d) => d, Err(e) => { eprintln!("selftest-easyrt: read macho: {e}"); return 1; }
            };
            let mut host = darwulator_dyld::VmmHost::new(Box::new(evmm), host_symbols());
            host.lib_dirs = vec![PathBuf::from("tests/swiftlibs"), PathBuf::from("tests/foundation"), PathBuf::from("swift/ObjectiveC")];
            let mut next_base: u64 = 0x2_0000_0000;
            let libs = match darwulator_dyld::load_dylibs(&mut host, &macho_data, &mut next_base) {
                Ok(l) => l,
                Err(e) => { eprintln!("selftest-easyrt: dyld error: {e}"); println!("PHASE1_DARWINSERVER_EASYRT_FAIL (dyld)"); return 1; }
            };
            let img = match darwulator_dyld::load_exec(&mut host, &macho_data, &libs) {
                Ok(i) => i,
                Err(e) => { eprintln!("selftest-easyrt: exec error: {e}"); println!("PHASE1_DARWINSERVER_EASYRT_FAIL (exec)"); return 1; }
            };
            register_images(&img, &libs);
            let mut init_count = 0usize;
            for lib in &libs {
                match darwulator_loader::run_init_offsets(&lib.file, &lib.macho, lib.slide) {
                    Ok(n) => init_count += n,
                    Err(e) => { eprintln!("selftest-easyrt: init {}: {e}", lib.path); println!("PHASE1_DARWINSERVER_EASYRT_FAIL (init)"); return 1; }
                }
            }
            let frames = vmm::FRAMES_CREATED.load(std::sync::atomic::Ordering::Relaxed);
            let maps = vmm::MAPS_DONE.load(std::sync::atomic::Ordering::Relaxed);
            let protects = vmm::PROTECTS_DONE.load(std::sync::atomic::Ordering::Relaxed);
            let mapped_pages = img.mapped.iter().map(|(_, len)| (*len + 4095) / 4096).sum::<u64>();
            println!("rtdyld=base={:#x} libs={} inits={} mapped_pages={} frames={} maps={} protects={}",
                img.base, libs.len(), init_count, mapped_pages, frames, maps, protects);
            let ok_dyld = img.base != 0 && !libs.is_empty() && mapped_pages > 0
                && frames >= mapped_pages as usize && maps >= mapped_pages as usize && protects > 0;
            stop_fs_child();
            if ok_dyld {
                println!("PHASE1_DARWINSERVER_EASYRT_PASS");
                0
            } else {
                println!("PHASE1_DARWINSERVER_EASYRT_FAIL (dyld empty)");
                1
            }
        }
        None => { eprintln!("selftest-easyrt: fork failed"); 1 }
    }
}


/// Selftest for guest task entry + fault-endpoint dispatch: map a guest stub
/// page into a VSpace, create a task there, delegate its syscalls to a fault
/// endpoint, receive the kind-3 Call, read/edit its TCB registers and resume.
fn selftest_guest() -> i32 {
    let vs = match easyrt::vspace_create() { Some(v) => v, None => { println!("PHASE1_GUEST_FAIL (vspace)"); return 1; } };
    // Map a 4 KiB frame at a fixed VA for the guest code.
    let va: u64 = 0x6000_0000_0000;
    let frame = match easyrt::frame_create() { Some(f) => f, None => { println!("PHASE1_GUEST_FAIL (frame)"); return 1; } };
    if !easyrt::vspace_map_rights(vs, frame, va, easyrt::CAP_READ | easyrt::CAP_WRITE | easyrt::CAP_EXEC) {
        println!("PHASE1_GUEST_FAIL (map)"); return 1;
    }
    // Write the guest stub into the frame's backing page.
    let view = unsafe { easyrt::linux::frame_view(frame) };
    if view == 0 { println!("PHASE1_GUEST_FAIL (view)"); return 1; }
    unsafe {
        core::ptr::write_bytes(view as *mut u8, 0x90, 4096);
        for (i, b) in vmm::GUEST_STUB.iter().enumerate() { *((view + i as u64) as *mut u8) = *b; }
    }
    // Stack page.
    let stack_frame = match easyrt::frame_create() { Some(f) => f, None => { println!("PHASE1_GUEST_FAIL (stack frame)"); return 1; } };
    let stack_va: u64 = 0x6000_0000_2000;
    if !easyrt::vspace_map_rights(vs, stack_frame, stack_va, easyrt::CAP_READ | easyrt::CAP_WRITE) {
        println!("PHASE1_GUEST_FAIL (stack map)"); return 1;
    }
    let (tid, ep_id, _ep) = match vmm::spawn_guest(vs, va, stack_va + 4096 - 16, 0) {
        Some(t) => t, None => { println!("PHASE1_GUEST_FAIL (spawn)"); return 1; }
    };
    let mut kinds: Vec<u64> = Vec::new();
    let mut saw_tid = false;
    let mut saw_pc = false;
    let handled = vmm::dispatch_guest_faults(tid, ep_id, 2, |f, regs| {
        kinds.push(f.kind);
        if f.tid == tid { saw_tid = true; }
        // x86_64 RIP is register 17; RAX (syscall nr) is 14.
        if regs[17] != 0 { saw_pc = true; }
        regs[14] = 0x4321;
        vmm::FaultAction::Resume
    });
    // After resume the stub loops on syscall 0xE0 -> a second delegated fault.
    let _ = easyrt::task_kill(tid);
    println!("guest=tid={} handled={} kinds={:?} badge_ok={} pc_ok={}", tid, handled, kinds, saw_tid, saw_pc);
    if handled >= 1 && saw_tid && saw_pc && kinds.iter().all(|&k| k == 1 || k == 2 || k == 3) {
        println!("PHASE1_GUEST_PASS");
        0
    } else {
        println!("PHASE1_GUEST_FAIL");
        1
    }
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
    let Some(ep) = easyrt::create_endpoint(easyrt::CAP_SEND | easyrt::CAP_RECV | easyrt::CAP_GRANT) else {
        eprintln!("selftest: create_endpoint failed"); return 1;
    };
    let Some(srv_fd) = easyrt::linux::endpoint_fd(ep) else { return 1; };
    let Some(cli_fd) = easyrt::linux::endpoint_peer_fd(ep) else { return 1; };
    let motd_s;
    let etc;
    let size;
    let is_dir;
    let missing;
    let ok_fs;
    match easyrt::linux::fork() {
        Some(0) => {
            extern "C" { fn close(fd: i32) -> i32; }
            unsafe { close(0); close(1); close(2); }
            easyrt::serve_server_session(srv_fd, EasyrtImageSrv { image });
        }
        Some(pid) => {
            FS_CHILD.store(pid as i32, Ordering::Relaxed);
            let Some(transport) = fsproto::EasyrtFsTransport::open(cli_fd) else {
                stop_fs_child();
                println!("PHASE1_DARWINSERVER_FAIL (fs open)");
                return 1;
            };
            let client = fsproto::EasyosFsClient::new(transport);
            let motd = client.read_file("/etc/motd").unwrap_or_default();
            motd_s = String::from_utf8_lossy(&motd).into_owned();
            etc = client.listdir("/etc").unwrap_or_default();
            size = client.size("/usr/lib/data.bin");
            is_dir = client.is_dir("/usr/lib");
            missing = !client.exists("/etc/nope");
            println!("fsclient=motd=\"{}\" etc={:?} size={} dir={} missing={} calls=easyrt",
                motd_s, etc, size, is_dir, missing);
            ok_fs = motd_s == "hello from CUBEIMG1" && etc == vec!["hostname".to_string(), "motd".to_string()]
                && size == 5 && is_dir && missing;
            if !ok_fs {
                stop_fs_child();
                println!("PHASE1_DARWINSERVER_FAIL (fs)");
                return 1;
            }
        }
        None => { eprintln!("selftest: fork failed"); return 1; }
    }

    // ---- dyld through the easyrt-shaped Vmm ----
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
    stop_fs_child();
    if ok_dyld {
        println!("PHASE1_DARWINSERVER_PASS");
        0
    } else {
        println!("PHASE1_DARWINSERVER_FAIL (dyld empty)");
        1
    }
}
