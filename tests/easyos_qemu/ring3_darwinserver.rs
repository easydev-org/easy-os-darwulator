//! darwinserver ring-3 (easyos microkernel): a native no_std easyos task that
//!  1. opens a real FsSession against the imagefs server (CUBEIMG1 rootfs),
//!  2. reads `/etc/motd` + a Mach-O guest image from that session,
//!  3. parses the Mach-O segments and maps them into a fresh VSpace using
//!     Frame/VSpace capabilities (frame_create / map_frame / vspace_map_rights),
//!  4. creates a TCB in that VSpace, enables syscall delegation and runs the
//!     guest; delegated syscalls arrive on the fault endpoint and are answered
//!     from ring 3.
//! Prints a machine-checkable summary for the QEMU E2E test.
#![no_std]
#![no_main]
#![allow(unsafe_code)]

extern crate alloc;

use easyrt as e;

struct Bump;
static mut HEAP: [u8; 1 << 20] = [0; 1 << 20];
static NEXT: core::sync::atomic::AtomicUsize = core::sync::atomic::AtomicUsize::new(0);
unsafe impl core::alloc::GlobalAlloc for Bump {
    unsafe fn alloc(&self, layout: core::alloc::Layout) -> *mut u8 {
        let base = core::ptr::addr_of_mut!(HEAP) as *mut u8;
        let cur = NEXT.load(core::sync::atomic::Ordering::Relaxed);
        let aligned = (cur + layout.align() - 1) & !(layout.align() - 1);
        let end = aligned + layout.size();
        if end > (1 << 20) { return core::ptr::null_mut(); }
        NEXT.store(end, core::sync::atomic::Ordering::Relaxed);
        base.add(aligned)
    }
    unsafe fn dealloc(&self, _p: *mut u8, _l: core::alloc::Layout) {}
}
#[global_allocator]
static ALLOC: Bump = Bump;

fn puts(s: &[u8]) { e::console_write(s); }
fn putn(mut v: u64) {
    let mut b = [0u8; 20];
    let mut n = 0usize;
    if v == 0 { b[0] = b'0'; n = 1; }
    while v > 0 { b[n] = b'0' + (v % 10) as u8; n += 1; v /= 10; }
    for i in 0..n { e::console_put(b[n - 1 - i]); }
}
fn puthex(mut v: u64) {
    let h = b"0123456789abcdef";
    puts(b"0x");
    let mut started = false;
    for i in (0..16).rev() {
        let d = ((v >> (i * 4)) & 0xf) as usize;
        if d != 0 || started || i == 0 { e::console_put(h[d]); started = true; }
    }
}

fn rd32(b: &[u8], o: usize) -> u32 { u32::from_le_bytes([b[o], b[o+1], b[o+2], b[o+3]]) }
fn rd64(b: &[u8], o: usize) -> u64 {
    let mut a = [0u8; 8];
    a.copy_from_slice(&b[o..o+8]);
    u64::from_le_bytes(a)
}

struct Seg { vmaddr: u64, vmsize: u64, fileoff: u64, filesize: u64, initprot: u32 }

fn main() -> ! {
    puts(b"[ds3] ring3 darwinserver up\n");
    // ---- 1. FsSession against imagefs (real easyos IPC) ----
    let open_ep = match e::endpoint_named(b"fs-open") {
        Some(x) => x,
        None => { puts(b"[ds3] no fs-open endpoint\n"); e::exit(1) }
    };
    let sess = match e::FsSession::open(open_ep) {
        Some(s) => s,
        None => { puts(b"[ds3] FsSession::open failed\n"); e::exit(2) }
    };
    puts(b"[ds3] fs_session=open\n");
    // stat + read /etc/motd
    let motd = match sess.try_read_all(b"/etc/motd") {
        Ok((buf, n)) => {
            let s = &buf.as_slice()[..n];
            puts(b"[ds3] motd="); puts(s); puts(b"\n");
            let ok = s == b"hello from ring3 imagefs";
            ok
        }
        Err(_) => { puts(b"[ds3] motd=ERR\n"); false }
    };
    // stat a directory and a missing path
    let is_dir = match sess.try_stat(b"/etc") { Ok(st) => st.is_dir, Err(_) => false };
    let missing = sess.try_stat(b"/etc/nope").is_err();
    puts(b"[ds3] fs_ok="); putn(if motd { 1 } else { 0 });
    puts(b" dir="); putn(if is_dir { 1 } else { 0 });
    puts(b" missing="); putn(if missing { 1 } else { 0 }); puts(b"\n");

    // ---- 2. read the Mach-O guest image from the FsSession ----
    let (macho_buf, macho_len) = match sess.try_read_all(b"/dw/tests/guest.macho") {
        Ok(v) => v,
        Err(_) => { puts(b"[ds3] guest.macho missing\n"); e::exit(3) }
    };
    let file = &macho_buf.as_slice()[..macho_len];
    if macho_len < 32 || rd32(file, 0) != 0xfeed_facf {
        puts(b"[ds3] bad macho magic\n"); e::exit(4);
    }
    let ncmds = rd32(file, 16) as usize;
    let mut segs: alloc::vec::Vec<Seg> = alloc::vec::Vec::new();
    let mut entryoff: u64 = 0;
    let mut base: u64 = u64::MAX;
    let mut off = 32usize;
    for _ in 0..ncmds {
        if off + 8 > file.len() { break; }
        let cmd = rd32(file, off);
        let cmdsize = rd32(file, off + 4) as usize;
        if cmdsize < 8 || off + cmdsize > file.len() { break; }
        if cmd == 0x19 && cmdsize >= 72 {
            let vmaddr = rd64(file, off + 24);
            let vmsize = rd64(file, off + 32);
            let fileoff = rd64(file, off + 40);
            let filesize = rd64(file, off + 48);
            let initprot = rd32(file, off + 60);
            let name = &file[off + 8..off + 24];
            let is_pagezero = name.starts_with(b"__PAGEZERO\0");
            if !is_pagezero {
                if vmaddr < base { base = vmaddr; }
                segs.push(Seg { vmaddr, vmsize, fileoff, filesize, initprot });
            }
        } else if cmd == 0x8000_0028 {
            entryoff = rd64(file, off + 8);
        }
        off += cmdsize;
    }
    if base == u64::MAX { base = 0; }
    let slide = 0x100_0000_0000u64.wrapping_sub(base);
    let entry = 0x100_0000_0000u64 + entryoff;

    // ---- 3. build a VSpace from Frames and map the Mach-O segments ----
    let vs = match e::vspace_create() { Some(v) => v, None => { puts(b"[ds3] vspace_create failed\n"); e::exit(5) } };
    let mut pages_mapped = 0u64;
    let mut frames_ok = true;
    for seg in &segs {
        let pages = ((seg.vmsize + 4095) / 4096) as usize;
        for i in 0..pages {
            let f = match e::frame_create() { Some(f) => f, None => { frames_ok = false; break; } };
            // Map the frame into our own VSpace to fill it.
            let view = match e::map_frame(f) { Some(v) => v, None => { frames_ok = false; break; } };
            let dst = unsafe { core::slice::from_raw_parts_mut(view as *mut u8, 4096) };
            for b in dst.iter_mut() { *b = 0; }
            let page_off = (i as u64) * 4096;
            if page_off < seg.filesize {
                let fstart = (seg.fileoff + page_off) as usize;
                let n = core::cmp::min(4096u64, seg.filesize - page_off) as usize;
                if fstart + n <= file.len() {
                    dst[..n].copy_from_slice(&file[fstart..fstart + n]);
                }
            }
            let mut rights = e::CAP_READ;
            if seg.initprot & 2 != 0 { rights |= e::CAP_WRITE; }
            if seg.initprot & 4 != 0 { rights |= e::CAP_EXEC; }
            let va = seg.vmaddr.wrapping_add(slide) + page_off;
            if !e::vspace_map_rights(vs, f, va, rights) { frames_ok = false; break; }
            pages_mapped += 1;
        }
    }
    // stack: 2 pages RW at 0x7000_0000_0000
    let stack_va = 0x7000_0000_0000u64;
    let mut stack_top = stack_va;
    for i in 0..2u64 {
        let f = match e::frame_create() { Some(f) => f, None => { frames_ok = false; break; } };
        if let Some(view) = e::map_frame(f) {
            let dst = unsafe { core::slice::from_raw_parts_mut(view as *mut u8, 4096) };
            for b in dst.iter_mut() { *b = 0; }
        }
        if !e::vspace_map_rights(vs, f, stack_va + i * 4096, e::CAP_READ | e::CAP_WRITE) { frames_ok = false; break; }
        stack_top = stack_va + (i + 1) * 4096;
    }
    puts(b"[ds3] macho_segs="); putn(segs.len() as u64);
    puts(b" pages="); putn(pages_mapped);
    puts(b" entry="); puthex(entry);
    puts(b" mapped="); putn(if frames_ok { 1 } else { 0 }); puts(b"\n");

    // ---- 4. run the guest in that VSpace with syscall delegation ----
    let ep = match e::create_endpoint(e::CAP_SEND | e::CAP_RECV | e::CAP_GRANT) { Some(s) => s, None => { puts(b"[ds3] ep failed\n"); e::exit(6) } };
    let ep_id = match e::cap_objid(ep) { Some(i) => i, None => { puts(b"[ds3] ep id failed\n"); e::exit(6) } };
    let tid = match e::create_task_in_vspace(vs, entry, stack_top - 16, 0) {
        Some(t) => t,
        None => { puts(b"[ds3] create_task_in_vspace failed\n"); e::exit(7) }
    };
    if !e::set_fault_endpoint(tid, Some(ep)) { puts(b"[ds3] set_fault_endpoint failed\n"); e::exit(8); }
    if !e::set_delegate(tid, true) { puts(b"[ds3] set_delegate failed\n"); e::exit(8); }
    if !e::start_task(tid) { puts(b"[ds3] start_task failed\n"); e::exit(8); }

    // Fault-dispatch loop: answer delegated syscalls from ring 3.
    let mut syscalls = 0u64;
    let mut saw_exit = false;
    let mut i = 0;
    while i < 16 {
        let mut w = [0u64; 4];
        let n = e::recvv(ep_id, &mut w);
        if n == 0 || n == usize::MAX { break; }
        let kind = w[0];
        if kind == e::FAULT_SYSCALL {
            syscalls += 1;
            let mut regs = [0u64; 22];
            let _ = e::read_regs(tid, &mut regs);
            let nr = regs[e::reg::x86::RAX];
            let a0 = regs[e::reg::x86::RDI];
            puts(b"[ds3] guest_syscall nr="); putn(nr);
            puts(b" a0="); putn(a0); puts(b"\n");
            if nr == 0x200_0001 || nr == 0x3c { saw_exit = true; }
            regs[e::reg::x86::RAX] = 0;
            let wr = e::write_regs(tid, &regs);
            puts(b"[ds3] wr="); putn(if wr.is_some() { 1 } else { 0 });
            if saw_exit {
                // Do not resume the guest on exit; the supervisor kills it.
                puts(b" exit_break\n");
                break;
            }
            let rp = e::reply(0);
            puts(b" rp="); putn(if rp { 1 } else { 0 }); puts(b"\n");
        } else {
            // VM / user fault: stop the guest.
            puts(b"[ds3] guest_fault kind="); putn(kind); puts(b"\n");
            let _ = e::reply(0);
            break;
        }
        i += 1;
    }
    puts(b"[ds3] guest_syscalls="); putn(syscalls);
    puts(b" exit="); putn(if saw_exit { 1 } else { 0 }); puts(b"\n");
    let ok = motd && is_dir && missing && frames_ok && pages_mapped > 0 && saw_exit;
    puts(if ok { b"[ds3] PHASE12_RING3_DARWINSERVER_PASS\n" } else { b"[ds3] PHASE12_RING3_DARWINSERVER_FAIL\n" });
    let _ = e::task_kill(tid);
    e::exit(if ok { 0 } else { 1 })
}
e::easy_entry!(main);
