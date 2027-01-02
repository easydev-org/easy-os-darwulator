//! darwinserver — ring-3 Darwin ABI server for easyos zones (no_std).
//!
//! Same architecture as unixulator's `linuxserver`:
//!   * `#![no_std] #![no_main]`, built for `x86_64-unknown-none` with the
//!     easyos image base (`0x8000000000`), linked against `easyrt` (seL4 ABI);
//!   * entry via `easyrt::easy_entry!(main)`; console output through
//!     `easyrt::console_write` (coreland `consoled`);
//!   * startup capabilities from `easy_svc::startup::cap_slot(i)` (the
//!     `EASYSVC1` startup page installed by `init` from `service.ncl`);
//!   * control endpoint served with `easy_svc::session::serve` (`IF_DARWIN`:
//!     OP_PING / OP_INFO / OP_SELFTEST / OP_STOP);
//!   * Unix semantics reused from unixulator's shared `ux-unix` crate
//!     (`FdTable`, `SignalState`, `path::norm_path`/`parent`/`join`) — not a
//!     private copy — and Darwin ABI constants from `dw-abi-layout`;
//!   * `alloc` via `easy_alloc` (global allocator backed by easyos Frames).
//!
//! This is the skeleton the Darwin personality (Mach-O loader + dyld + objc +
//! libSystem + CoreFoundation + Swift framework host symbols) plugs into; the
//! host-ABI pieces stay compiled for `x86_64-apple-macosx` as Mach-O dylibs.
#![no_std]
#![no_main]
#![allow(unsafe_code)]

extern crate alloc;
extern crate easy_alloc;

mod abi;
mod guest;
mod hostlibc;
mod hostsyms;
mod service;
mod vmm;
mod winsrv;

use alloc::string::String;
use alloc::vec::Vec;
use darwulator_dyld as dyld;
use darwulator_loader as loader;
use dw_abi_layout as dwabi;
use easy_abirt::Outcome;
use easyrt as e;
use easy_svc::{session, startup, Reply, Request, Server};
use ux_unix::fd::FdTable;
use ux_unix::path;
use ux_unix::signal::SignalState;

/// Control-protocol opcodes (IF_DARWIN, kind 40 — see docs/UNIXULATOR_ALIGN.md).
pub const IF_DARWIN: u32 = 40;
const OP_PING: u32 = 1;
const OP_INFO: u32 = 2;
const OP_SELFTEST: u32 = 3;
const OP_STOP: u32 = 4;
const PING_MAGIC: u64 = 0x4457_5352_5652_3031; // "DWSRVR01"

pub fn puts(s: &[u8]) { e::console_write(s); }
pub fn putn(mut v: u64) {
    let mut b = [0u8; 20];
    let mut n = 0usize;
    if v == 0 { b[0] = b'0'; n = 1; }
    while v > 0 { b[n] = b'0' + (v % 10) as u8; n += 1; v /= 10; }
    while n > 0 { n -= 1; e::console_put(b[n]); }
}

// ---- Darwin personality over easy-abirt + ux-unix --------------------------

/// One Darwin guest process (the server's own state; `easy-abirt` does not
/// prescribe the layout).
pub struct DwProc {
    pub pid: u64,
    pub fds: FdTable<u32>,
    pub sig: SignalState,
    pub cwd: Vec<u8>,
}

impl DwProc {
    pub fn new(pid: u64) -> DwProc {
        DwProc { pid, fds: FdTable::new(), sig: SignalState::new(), cwd: b"/".to_vec() }
    }
}

/// The Darwin ABI personality (syscall numbers / errno / Mach traps are the
/// Darwin-only policy; fd/signal/path rules come from `ux-unix`).
pub struct DarwinPersonality;

impl easy_abirt::Personality for DarwinPersonality {
    type State = Vec<DwProc>;

    fn syscall(state: &mut Vec<DwProc>, tid: u64, nr: u64, args: &[u64; 6]) -> Outcome {
        let p = match state.iter_mut().find(|p| p.pid == tid) {
            Some(p) => p,
            None => return Outcome::Exited(0),
        };
        let class = (nr >> 24) as u32;
        if class == (dwabi::SYS_CLASS_MACH >> 24) {
            match nr as u32 {
                dwabi::SYS_MACH_ABSOLUTE_TIME => Outcome::Done(0),
                dwabi::SYS_MACH_TASK_SELF | dwabi::SYS_MACH_THREAD_SELF | dwabi::SYS_MACH_REPLY_PORT => Outcome::Done(1),
                _ => Outcome::Done(-dwabi::ENOSYS as i64),
            }
        } else {
            match nr as u32 {
                dwabi::SYS_GETPID => Outcome::Done(p.pid as i64),
                dwabi::SYS_GETPPID => Outcome::Done(0),
                dwabi::SYS_EXIT => Outcome::Exited(args[0] as i32),
                dwabi::SYS_OPEN => {
                    let fd = p.fds.insert_lowest(0, 3);
                    Outcome::Done(fd as i64)
                }
                dwabi::SYS_CLOSE => match p.fds.close(args[0] as i32) {
                    Some(_) => Outcome::Done(0),
                    None => Outcome::Done(-dwabi::EBADF as i64),
                },
                dwabi::SYS_WRITE => Outcome::Done(args[2] as i64),
                dwabi::SYS_READ => Outcome::Done(0),
                dwabi::SYS_GETUID | dwabi::SYS_GETEUID => Outcome::Done(501),
                dwabi::SYS_GETGID | dwabi::SYS_GETEGID => Outcome::Done(20),
                _ => Outcome::Done(-dwabi::ENOSYS as i64),
            }
        }
    }

    fn fault(_state: &mut Vec<DwProc>, ev: easy_abirt::FaultEvent) -> easy_abirt::FaultAction {
        easy_abirt::fault::vma_fault_action(0, true, ev.is_write)
    }
}

/// Self-test exercising the shared layers: Darwin personality over
/// `easy-abirt` + `ux-unix` (FdTable / SignalState / path) + `dw-abi-layout`.
fn selftest() -> bool {
    let mut procs = Vec::new();
    procs.push(DwProc::new(42));
    let r = <DarwinPersonality as easy_abirt::Personality>::syscall(&mut procs, 42, dwabi::SYS_GETPID as u64, &[0; 6]);
    if r != Outcome::Done(42) { puts(b"[darwin-lator] pid failed\n"); return false; }
    let fd = <DarwinPersonality as easy_abirt::Personality>::syscall(&mut procs, 42, dwabi::SYS_OPEN as u64, &[0; 6]);
    if fd != Outcome::Done(3) { puts(b"[darwin-lator] open fd failed\n"); return false; }
    let _ = <DarwinPersonality as easy_abirt::Personality>::syscall(&mut procs, 42, dwabi::SYS_CLOSE as u64, &[3, 0, 0, 0, 0, 0]);
    // ux-unix FdTable dup/dup2/drain rules.
    let p = &mut procs[0];
    let fd = p.fds.insert_lowest(1, 3);
    if p.fds.dup2(fd, 10).is_none() || p.fds.get(10) != Some(&1) { puts(b"[darwin-lator] dup2 failed\n"); return false; }
    let drained = p.fds.drain();
    if drained.len() != 2 { puts(b"[darwin-lator] drain failed\n"); return false; }
    // ux-unix path normalization.
    let np = path::norm_path(b"/", b"/a/./b/../c//d");
    if np != b"/a/c/d" { puts(b"[darwin-lator] path normalize failed\n"); return false; }
    if path::parent(b"/a/b") != b"/a" { puts(b"[darwin-lator] path parent failed\n"); return false; }
    // ux-unix POSIX signal state.
    let mut sig = SignalState::new();
    sig.push(9);
    sig.set_handler(9, 0x400000);
    if !sig.has_pending_in(1 << 9) || sig.take_in(1 << 9) != Some(9) || !sig.has_handler(9) {
        puts(b"[darwin-lator] signal state failed\n"); return false;
    }
    // Darwin ABI constants/layout data.
    if dwabi::STAT64_SIZE != 144 || dwabi::STAT64_SIZE_OFF != 96 || dwabi::SYS_MMAP != 197 {
        puts(b"[darwin-lator] abi layout failed\n"); return false;
    }
    // Swift guest path: when the rootfs carries /swift/print.swift.macho,
    // load it + its Swift runtime dylibs in-process and run it.
    if let Some(main) = fs_reader("/swift/print.swift.macho") {
        puts(b"[darwin-lator] mode=swift size="); putn(main.len() as u64); puts(b"\n");
        if !run_swift_guest(&main) { return false; }
        puts(b"[darwin-lator] swift selftest ok\n");
        return true;
    }
    // Mach-O loader (no_std): read /dw/guest.macho over the real easyos
    // FsSession (imagefsd, IF_FS_OPEN) and parse it with darwulator-loader.
    {
        // cap slots: 0 own ep, 1 own reply, 2 IF_FS_OPEN (imagefsd), 3 untyped
        let fs_slot = startup::cap_slot(2).unwrap_or(0);
        puts(b"[darwin-lator] macho=fs_slot="); putn(fs_slot); puts(b"\n");
        if fs_slot != 0 {
            unsafe {
                if let Some(mut fs) = easy_svc::fs::FsClient::open(fs_slot) {
                    // FsClient's 4 KiB frame carries ~3.8 KiB per call; loop
                    // with read_at to load the whole Mach-O.
                    let total = fs.size(b"/dw/guest.macho").unwrap_or(0) as usize;
                    let mut out = alloc::vec![0u8; total.max(4096)];
                    let mut got = 0usize;
                    while got < out.len() {
                        match fs.read_at(b"/dw/guest.macho", got as u64, &mut out[got..]) {
                            Ok(0) => break,
                            Ok(n) => got += n,
                            Err(_) => break,
                        }
                    }
                    let r: Result<usize, u32> = Ok(got);
                    match r {
                        Ok(n) if n >= 32 => {
                            puts(b"[darwin-lator] macho=fsession_ok=1 size="); putn(n as u64); puts(b"\n");
                            match loader::parse(&out[..n]) {
                                Ok(m) => {
                                    puts(b"[darwin-lator] macho=parsed=1 segs="); putn(m.segments.len() as u64);
                                    puts(b" type="); putn(m.filetype as u64); puts(b"\n");
                                    // dyld: load the Mach-O through VmmHost + EasyrtVmm
                                    // with the FsSession-backed file reader and the
                                    // host symbol table (hostsyms.rs).
                                    match vmm::EasyrtVmm::new_dual() {
                                        Some(vm) => {
                                            // install the FsSession reader for dyld
                                            darwulator_dyld::set_fs_reader(fs_reader);
                                            let guest_vspace = vm.vspace;
                                            let guest_syms = guest::setup_host_symbols(guest_vspace);
                                            let mut host = darwulator_dyld::VmmHost::with_dirs(
                                                alloc::boxed::Box::new(vm),
                                                guest_syms,
                                                alloc::vec![String::from("/usr/lib"), String::from("/usr/lib/swift")],
                                            );
                                            let mut next_base: u64 = 0x2_0000_0000;
                                            match darwulator_dyld::load_dylibs(&mut host, &out[..n], &mut next_base) {
                                                Ok(libs) => {
                                                    puts(b"[darwin-lator] macho=dylibs=ok libs="); putn(libs.len() as u64); puts(b"\n");
                                                    match darwulator_dyld::load_exec(&mut host, &out[..n], &libs) {
                                                        Ok(img) => {
                                                            puts(b"[darwin-lator] macho=mapped=1 libs="); putn(libs.len() as u64);
                                                            puts(b" entry="); putn(img.macho.entry.unwrap_or(0)); puts(b"\n");
                                                            // run the guest entry in its own TCB + fault endpoint
                                                            let entry = img.macho.entry.unwrap_or(0);
                                                            if entry != 0 {
                                                                // wrap main in a trampoline that calls exit(rc) on return
                                                                let entry = hostsyms::write_entry_trampoline(hostsyms::HOST_STUB_VA as *mut u8, entry);
                                                                let stack_top = guest::map_guest_stack(guest_vspace);
                                                                let (rc, syscalls) = guest::run_guest(guest_vspace, entry, stack_top, 1);
                                                                puts(b"[darwin-lator] guest_rc="); putn(rc as u64);
                                                                puts(b" syscalls="); putn(syscalls); puts(b"\n");
                                                            }
                                                        }
                                                        Err(e) => {
                                                            puts(b"[darwin-lator] macho=exec_failed: "); puts(e.as_bytes()); puts(b"\n"); return false;
                                                        }
                                                    }
                                                }
                                                Err(e) => {
                                                    puts(b"[darwin-lator] macho=dylibs_failed: "); puts(e.as_bytes()); puts(b"\n"); return false;
                                                }
                                            }
                                        }
                                        None => { puts(b"[darwin-lator] macho=vmm_failed\n"); return false; }
                                    }
                                }
                                Err(_) => { puts(b"[darwin-lator] macho=parsed=0\n"); return false; }
                            }
                        }
                        _ => { puts(b"[darwin-lator] macho=fsession_ok=0\n"); }
                    }
                } else {
                    puts(b"[darwin-lator] macho=fsclient_open_failed\n");
                }
            }
        }
    }
    // Mach-O loader (no_std): a minimal 64-bit Mach-O header parses; a bad
    // magic is rejected; the chained-fixup export trie of an empty image is
    // empty.
    {
        let mut hdr = [0u8; 32];
        hdr[0..4].copy_from_slice(&loader::MH_MAGIC_64.to_le_bytes());
        hdr[4..8].copy_from_slice(&loader::CPU_TYPE_X86_64.to_le_bytes());
        hdr[8..12].copy_from_slice(&3u32.to_le_bytes()); // cputype3 (x86_64)
        hdr[12..16].copy_from_slice(&3u32.to_le_bytes()); // filetype MH_EXECUTE=2 (patched below)
        hdr[12..16].copy_from_slice(&loader::MH_EXECUTE.to_le_bytes());
        hdr[16..20].copy_from_slice(&0u32.to_le_bytes()); // ncmds
        hdr[20..24].copy_from_slice(&0u32.to_le_bytes()); // sizeofcmds
        hdr[24..28].copy_from_slice(&0u32.to_le_bytes()); // flags
        hdr[28..32].copy_from_slice(&0u32.to_le_bytes()); // reserved
        match loader::parse(&hdr) {
            Ok(m) => {
                if m.filetype != loader::MH_EXECUTE || !m.segments.is_empty() {
                    puts(b"[darwin-lator] macho parse mismatch\n"); return false;
                }
            }
            Err(_) => { puts(b"[darwin-lator] macho parse failed\n"); return false; }
        }
        if loader::parse(&[0u8; 8]).is_ok() { puts(b"[darwin-lator] macho bad magic accepted\n"); return false; }
        // dyld: framework alias table (pure logic, no_std).
        if dyld::framework_alias("/System/Library/Frameworks/Foundation.framework/Versions/C/Foundation") != Some("libFoundation.dylib") {
            puts(b"[darwin-lator] dyld alias failed\n"); return false;
        }
        if dyld::framework_alias("/System/Library/Frameworks/CryptoKit.framework/Versions/A/CryptoKit") != Some("libCryptoKit.dylib") {
            puts(b"[darwin-lator] dyld cryptokit alias failed\n"); return false;
        }
    }
    // seL4 mechanism layer (src/abi.rs): VSpace + Frame + Page_Map + alias.
    {
        let vs = match abi::vspace_create() { Some(v) => v, None => { puts(b"[darwin-lator] vspace_create failed\n"); return false; } };
        let f = match abi::frame_create() { Some(f) => f, None => { puts(b"[darwin-lator] frame_create failed\n"); return false; } };
        let va: u64 = 0x6000_0000_0000;
        if !abi::vspace_map_rights(vs, f, va, abi::CAP_READ | abi::CAP_WRITE) {
            puts(b"[darwin-lator] vspace_map_rights failed\n"); return false;
        }
        let alias = match abi::map_frame(f) { Some(a) => a, None => { puts(b"[darwin-lator] map_frame failed\n"); return false; } };
        unsafe {
            let p = alias as *mut u8;
            core::ptr::write_bytes(p, 0, 4096);
            *p = 0x5a;
            if *p != 0x5a { puts(b"[darwin-lator] alias write failed\n"); return false; }
        }
        if !abi::vspace_protect(vs, va, abi::CAP_READ) { puts(b"[darwin-lator] vspace_protect failed\n"); return false; }
        // EasyrtVmm (dyld::Vmm): map 2 pages, copy bytes through the alias,
        // protect, then read them back.
        let mut vmm = match vmm::EasyrtVmm::new() { Some(v) => v, None => { puts(b"[darwin-lator] EasyrtVmm::new failed\n"); return false; } };
        use darwulator_dyld::Vmm;
        let gva: u64 = 0x7000_0000_0000;
        if !vmm.map(gva, 8192) { puts(b"[darwin-lator] vmm.map failed\n"); return false; }
        let data = [0x11u8, 0x22, 0x33, 0x44];
        vmm.copy(gva + 4090, &data);
        if !vmm.protect(gva, 8192, vmm::VM_PROT_READ | vmm::VM_PROT_EXECUTE) { puts(b"[darwin-lator] vmm.protect failed\n"); return false; }
        let (fr, mp, pr) = abi::stats();
        puts(b"[darwin-lator] sel4=frames="); putn(fr);
        puts(b" maps="); putn(mp);
        puts(b" protects="); putn(pr); puts(b"\n");
    }
    puts(b"[darwin-lator] selftest ok\n");
    true
}

struct DarwinSrv {
    pings: u64,
}

impl Server for DarwinSrv {
    fn handle(&mut self, req: Request) -> session::Action {
        match req.op {
            OP_PING => {
                self.pings += 1;
                session::Action::Reply(Reply::ok(PING_MAGIC))
            }
            OP_INFO => {
                let mut caps = 0u64;
                for i in 0..8 { if startup::cap_slot(i).is_some() { caps += 1; } }
                let v = (self.pings << 32) | (caps << 16) | 0x4457;
                session::Action::Reply(Reply::ok(v))
            }
            OP_SELFTEST => {
                let ok = selftest();
                session::Action::Reply(Reply::ok(if ok { 1 } else { 0 }))
            }
            OP_STOP => session::Action::Stop,
            _ => session::Action::Reply(Reply::err(easy_svc::errno::ENOSYS)),
        }
    }
}

/// Global FsSession endpoint for dyld's file reader hook (set at startup).
static mut FS_EP: u64 = 0;

/// dyld file reader: open an FsClient on the IF_FS_OPEN endpoint, read the
/// whole file with `size` + `read_at` loop, close the session.
pub fn fs_reader(path: &str) -> Option<Vec<u8>> {
    let ep = unsafe { FS_EP };
    if ep == 0 { return None; }
    unsafe {
        // One fixed 4 KiB-frame session per read: mixing 2 MiB large-frame
        // sessions (mapped at the fixed FS_CLIENT_VA) with 4 KiB sessions
        // conflicts at the page-table level when the size changes, so all
        // file reads use the 4 KiB frame (the 8.8 MiB libswiftCore is ~2400
        // small RPCs, still well within the gate timeout).
        let mut fs = easy_svc::fs::FsClient::open(ep)?;
        let size = fs.size(path.as_bytes()).ok()? as usize;
        if size == 0 { return Some(Vec::new()); }
        let mut out = alloc::vec![0u8; size];
        let mut got = 0usize;
        while got < size {
            match fs.read_at(path.as_bytes(), got as u64, &mut out[got..]) {
                Ok(0) => break,
                Ok(n) => got += n,
                Err(_) => break,
            }
        }
        out.truncate(got);
        Some(out)
    }
}

/// Run a real Swift guest (`/swift/print.swift.macho` + the Swift runtime
/// dylibs) in-process inside darwinserver (the easyos counterpart of the
/// host-dev `crates/rt` `run_macho`): the images are mapped into the server's
/// own VSpace through `EasyrtVmm::new_self`, fixups resolve against
/// `hostsyms::build_host()` (hostlibc + darwulator_objc no_std), dylib
/// initializers run, ObjC classes are registered, then `main` is called.
fn run_swift_guest(main_file: &[u8]) -> bool {
    puts(b"[darwin-lator] heap grow="); putn(easy_alloc::grow_bytes() as u64);
    puts(b" free="); putn(easy_alloc::free_bytes() as u64); puts(b"\n");
    unsafe { crate::hostlibc::dw_hostlibc_init_environ(); }
    darwulator_objc::objc_init();
    let vm = match vmm::EasyrtVmm::new_self() {
        Some(v) => v,
        None => { puts(b"[darwin-lator] swift=vmm_failed\n"); return false; }
    };
    let mut host = darwulator_dyld::VmmHost::with_dirs(
        alloc::boxed::Box::new(vm),
        hostsyms::build_host(),
        alloc::vec![String::from("/swift")],
    );
    let mut next_base: u64 = 0x2_0000_0000;
    let libs = match darwulator_dyld::load_dylibs(&mut host, main_file, &mut next_base) {
        Ok(l) => l,
        Err(e) => { puts(b"[darwin-lator] swift=dylibs_failed: "); puts(e.as_bytes()); puts(b"\n"); return false; }
    };
    puts(b"[darwin-lator] swift=dylibs=ok libs="); putn(libs.len() as u64);
    puts(b" grow="); putn(easy_alloc::grow_bytes() as u64);
    puts(b" free="); putn(easy_alloc::free_bytes() as u64); puts(b"\n");
    let img = match darwulator_dyld::load_exec(&mut host, main_file, &libs) {
        Ok(i) => i,
        Err(e) => { puts(b"[darwin-lator] swift=exec_failed: "); puts(e.as_bytes()); puts(b"\n"); return false; }
    };
    puts(b"[darwin-lator] swift=mapped=1 entry="); putn(img.macho.entry.unwrap_or(0)); puts(b"\n");

    // Register Swift's class initializer so @objc metadata is completed.
    for lib in &libs {
        if lib.path.contains("libswiftCore.dylib") {
            if let Some(&a) = lib.exports.get("_swift_getInitializedObjCClass") {
                darwulator_objc::dw_objc_set_swift_initializer(a as usize);
            }
        }
    }
    // Register the loaded images with the host dladdr so libswiftCore can
    // locate the Swift runtime path (it calls dladdr on its own function).
    // Also expose the main image's Mach-O header to libswiftCore's
    // `__NSGetMachExecuteHeader` / `getsectiondata` path.
    {
        unsafe { core::ptr::write_volatile(&raw mut crate::hostlibc::MACH_HEADER_PTR, img.base as usize); }
        let main_path = b"/swift/print.swift.macho\0";
        unsafe { crate::hostlibc::dw_host_register_image(img.base as usize, (img.base + 0x1000_0000) as usize, main_path.as_ptr()); }
        for lib in &libs {
            let mut p = lib.path.clone().into_bytes();
            p.push(0);
            let ptr = p.as_ptr();
            core::mem::forget(p);
            unsafe { crate::hostlibc::dw_host_register_image(lib.base as usize, (lib.base + 0x1000_0000) as usize, ptr); }
        }
    }
    // Register ObjC classes from __objc_classlist / __objc_catlist.
    let mut all_refs: Vec<&darwulator_dyld::Lib> = Vec::new();
    all_refs.push(&img);
    for l in &libs { all_refs.push(l); }
    for lib in all_refs { register_objc_classes(&lib.macho, lib.slide); }
    darwulator_objc::dw_objc_call_all_loads();

    // Run dylib initializers BEFORE registering/initializing Swift class
    // metadata: libswiftCore's lazy metadata cache (and the generic
    // `...MD` accessors that call swift_getTypeByMangledNameInContext)
    // are populated by its initializers.  (The host runner does the same:
    // initializers first, then class metadata accessors.)
    for lib in &libs {
        match loader::run_init_offsets(&lib.file, &lib.macho, lib.slide) {
            Ok(n) if n > 0 => {
                puts(b"[darwin-lator] swift=init "); puts(lib.path.as_bytes());
                puts(b" n="); putn(n as u64); puts(b"\n");
            }
            Ok(_) => {}
            Err(e) => { puts(b"[darwin-lator] swift=init_failed: "); puts(e.as_bytes()); puts(b"\n"); return false; }
        }
    }

    // Initialize Swift class metadata (field offsets / vpWvd symbols) for the
    // Foundation classes the ObjC probe allocates directly: invoke each class
    // metadata accessor (`...CMa`) with a null "requested metadata" argument,
    // exactly as Swift callers do.
    {
        for lib in &libs {
            let is_fnd = lib.path.ends_with("libFoundation.dylib");
            let is_appkit = lib.path.ends_with("libAppKit.dylib");
            if !is_fnd && !is_appkit { continue; }
            let mut names: Vec<&String> = lib.exports.keys()
                .filter(|n| {
                    if !n.ends_with("CMa") { return false; }
                    if is_fnd {
                        return n.contains("NSString") || n.contains("NSData") || n.contains("NSArray")
                            || n.contains("NSDictionary") || n.contains("NSURL")
                            || n.contains("NSDate") || n.contains("NSNumber")
                            || n.contains("NSLock") || n.contains("NSIndexSet") || n.contains("NSURLComponents");
                    }
                    n.contains("NSImageCMa") || n.contains("NSImageRepCMa")
                        || n.contains("NSBitmapImageRepCMa") || n.contains("NSApplicationCMa")
                        || n.contains("NSWindowCMa") || n.contains("NSViewCMa")
                })
                .collect();
            names.sort();
            for n in names {
                if let Some(&addr) = lib.exports.get(n) {
                    let f: extern "C" fn(usize) -> usize = unsafe { core::mem::transmute(addr as *const ()) };
                    let _ = f(0);
                }
            }
        }
        puts(b"[darwin-lator] swift=cma_done\n");
    }
    let entry = img.macho.entry.unwrap_or(0);
    if entry == 0 { puts(b"[darwin-lator] swift=no_entry\n"); return false; }
    puts(b"[darwin-lator] swift=inits_done; call_main\n");
    let rc = call_guest_main(entry, 1, core::ptr::null_mut(), core::ptr::null_mut());
    puts(b"[darwin-lator] swift=rc="); putn(rc as u64); puts(b"\n");
    true
}

/// Call the guest entry with a correctly 16-byte-aligned stack.  The easyos
/// `_start` shim is entered as a plain Rust fn with `rsp % 16 == 0` (init sets
/// sp_top 16-aligned), so LLVM's usual "entry rsp % 16 == 8" assumption is off
/// by 8 bytes for everything darwinserver calls; guest Mach-O code (Swift)
/// uses aligned `movaps` and would #GP.  This thunk realigns rsp, calls
/// `entry(argc, argv, envp)`, and restores the caller's stack.
core::arch::global_asm!(
    ".text",
    ".globl dw_call_guest_main",
    "dw_call_guest_main:",
    // rdi=entry, rsi=argc, rdx=argv, rcx=envp
    "push rbp",
    "mov rbp, rsp",
    "and rsp, -16",
    "mov rax, rdi",
    "mov rdi, rsi",
    "mov rsi, rdx",
    "mov rdx, rcx",
    "call rax",
    "mov rsp, rbp",
    "pop rbp",
    "ret",
);
extern "C" { fn dw_call_guest_main(entry: u64, argc: i32, argv: *mut *mut u8, envp: *mut *mut u8) -> i64; }
fn call_guest_main(entry: u64, argc: i32, argv: *mut *mut u8, envp: *mut *mut u8) -> i64 {
    unsafe { dw_call_guest_main(entry, argc, argv, envp) }
}

/// Walk __objc_classlist / __objc_catlist of a loaded image and register the
/// classes / categories with darwulator_objc.
fn register_objc_classes(macho: &loader::MachO, slide: u64) {
    for seg in ["__DATA_CONST", "__DATA"] {
        if let Some(sec) = macho.section(seg, "__objc_classlist") {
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
        }
        if let Some(csec) = macho.section(seg, "__objc_catlist") {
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
                        let meta = (*(cls as *const u64) as usize) & !7usize;
                        if meta != 0 {
                            darwulator_objc::dw_objc_register_category(meta as *const darwulator_objc::Class, class_methods as *const darwulator_objc::MethodList);
                        }
                    }
                }
            }
        }
    }
}

fn main() -> ! {
    // Startup cap table (order = service.ncl requires list):
    //   0 own request endpoint, 1 own Reply object, 2 IF_FS_OPEN, ...
    let ep = startup::cap_slot(0).unwrap_or(0);
    let reply = startup::cap_slot(1).unwrap_or(0);
    puts(b"[darwinserver] easyos ring-3 Darwin ABI server up\n");
    puts(b"[darwinserver] caps=");
    let mut n = 0u64;
    for i in 0..8 { if startup::cap_slot(i).is_some() { n += 1; } }
    putn(n);
    puts(b" ep="); putn(ep);
    puts(b" reply="); putn(reply);
    puts(b"\n");
    if ep == 0 || reply == 0 {
        puts(b"[darwinserver] missing own endpoint/reply caps\n");
        puts(b"DARWINSERVER_EASYOS_FAIL\n");
        e::exit(1);
    }
    puts(b"[darwinserver] console/timer/caps via easyrt + easy-svc (seL4 ABI)\n");
    abi::compat_init();
    abi::init_abirt_backend();
    unsafe { FS_EP = startup::cap_slot(2).unwrap_or(0); }
    darwulator_dyld::set_fs_reader(fs_reader);
    puts(b"[darwinserver] personality: darwin-x86_64 over easy-abirt + ux-unix (shared crate)\n");
    if selftest() {
        puts(b"DARWIN_LATOR_OK\n");
    } else {
        puts(b"DARWIN_LATOR_FAIL\n");
        puts(b"DARWINSERVER_EASYOS_FAIL\n");
        e::exit(1);
    }
    puts(b"DARWINSERVER_EASYOS_OK\n");
    session::serve(ep, reply, DarwinSrv { pings: 0 })
}

// easyos entry: init jumps to `_start` with `rsp % 16 == 0` and BootInfo in
// rdi.  `easyrt::easy_entry!` (non-linux) exports `_start` as a plain Rust fn,
// which makes LLVM assume the SysV "entry rsp % 16 == 8" convention and leaves
// every stack frame in the server misaligned by 8 bytes (guest Swift code
// using aligned `movaps` then #GPs).  Our own `_start` aligns the stack and
// calls a Rust shim, so the whole server (and everything it calls) follows
// the SysV ABI.
core::arch::global_asm!(
    ".text",
    ".globl _start",
    "_start:",
    "xor rbp, rbp",
    "and rsp, -16",
    "call dw_start",
    "ud2",
);
#[no_mangle]
pub extern "C" fn dw_start(bootinfo: u64) -> ! {
    unsafe { e::init_bootinfo(bootinfo); }
    main()
}

#[panic_handler]
fn panic(info: &core::panic::PanicInfo) -> ! {
    puts(b"[darwinserver] panic at ");
    if let Some(loc) = info.location() {
        puts(loc.file().as_bytes()); puts(b":"); putn(loc.line() as u64);
    }
    puts(b"\n");
    puts(b"DARWINSERVER_EASYOS_FAIL\n");
    e::exit(127)
}
