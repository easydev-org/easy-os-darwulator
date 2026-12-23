//! darwinserver ring-3 (easyos microkernel): a native no_std easyos task that
//!  1. opens a real FsSession against the imagefs server (CUBEIMG1 rootfs),
//!  2. reads `/etc/motd` + a Mach-O guest image from that session,
//!  3. parses the Mach-O segments and maps them into a fresh VSpace using
//!     Frame/VSpace capabilities (frame_create / map_frame / vspace_map_rights),
//!  4. creates a TCB in that VSpace, enables syscall delegation and runs the
//!     guest; delegated syscalls arrive on the fault endpoint and are answered
//!     from ring 3 by a Darwin BSD/Mach system-call layer (open/read/write/
//!     close/stat/mmap/mprotect/munmap/lseek/gettimeofday/ioctl/fcntl/select/
//!     poll/getpid/getuid/getdirentries/getentropy/bsdthread_* + Mach traps
//!     task_self/thread_self/host_self/mach_reply_port/mach_msg/absolute_time).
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

// ---- guest address-space access -------------------------------------------
// Every guest page is backed by a Frame cap that is mapped BOTH into the
// guest's VSpace (at the guest VA) and into darwinserver's own VSpace (at an
// arbitrary alias VA returned by map_frame).  `GuestMem` records the alias so
// the delegated-syscall handler can copy strings/buffers/structs to and from
// guest memory.
struct GuestMem {
    pages: alloc::vec::Vec<(u64, usize)>,
}

impl GuestMem {
    fn new() -> Self { GuestMem { pages: alloc::vec::Vec::new() } }
    fn add(&mut self, gva: u64, hva: usize) {
        self.pages.push((gva & !0xfffu64, hva & !0xfffusize));
    }
    fn translate(&self, gva: u64) -> Option<usize> {
        let g = gva & !0xfffu64;
        let off = (gva & 0xfff) as usize;
        for &(pg, hv) in &self.pages {
            if pg == g { return Some(hv + off); }
        }
        None
    }
    fn unmap_va(&mut self, gva: u64) {
        let g = gva & !0xfffu64;
        self.pages.retain(|&(pg, _)| pg != g);
    }
    fn read(&self, gva: u64, out: &mut [u8]) -> bool {
        let mut done = 0usize;
        while done < out.len() {
            let a = gva + done as u64;
            let h = match self.translate(a) { Some(h) => h, None => return false };
            let n = core::cmp::min(out.len() - done, 4096 - (a & 0xfff) as usize);
            unsafe { core::ptr::copy_nonoverlapping(h as *const u8, out.as_mut_ptr().add(done), n); }
            done += n;
        }
        true
    }
    fn write(&self, gva: u64, data: &[u8]) -> bool {
        let mut done = 0usize;
        while done < data.len() {
            let a = gva + done as u64;
            let h = match self.translate(a) { Some(h) => h, None => return false };
            let n = core::cmp::min(data.len() - done, 4096 - (a & 0xfff) as usize);
            unsafe { core::ptr::copy_nonoverlapping(data.as_ptr().add(done), h as *mut u8, n); }
            done += n;
        }
        true
    }
    fn read_u64(&self, gva: u64) -> Option<u64> {
        let mut b = [0u8; 8];
        if !self.read(gva, &mut b) { return None; }
        Some(u64::from_le_bytes(b))
    }
    fn read_cstr(&self, gva: u64, max: usize) -> Option<alloc::vec::Vec<u8>> {
        let mut out = alloc::vec::Vec::new();
        let mut i = 0usize;
        while i < max {
            let mut b = [0u8; 1];
            if !self.read(gva + i as u64, &mut b) { return None; }
            if b[0] == 0 { return Some(out); }
            out.push(b[0]);
            i += 1;
        }
        Some(out)
    }
}

struct File {
    path: alloc::vec::Vec<u8>,
    data: alloc::vec::Vec<u8>,
    off: usize,
    is_dir: bool,
}

struct Server<'a> {
    gm: GuestMem,
    sess: &'a e::FsSession,
    files: alloc::vec::Vec<Option<File>>,
    vs: usize,
    ep: usize,
    ep_id: u64,
    threads: alloc::vec::Vec<usize>,
    main_tid: usize,
    next_mmap: u64,
    next_port: u32,
    syscalls: u64,
    saw_exit: bool,
    exit_code: i64,
    // counters for the E2E summary
    opens: u64,
    stats: u64,
    mmaps: u64,
    threads_created: u64,
    mach_traps: u64,
}

const DARWIN_EPOCH: i64 = 1704067200; // 2024-01-01T00:00:00Z

impl<'a> Server<'a> {
    fn mem_read(&self, gva: u64, len: usize) -> Option<alloc::vec::Vec<u8>> {
        let mut v = alloc::vec![0u8; len];
        if !self.gm.read(gva, &mut v) { return None; }
        Some(v)
    }
    fn write_stat(&self, gva: u64, is_dir: bool, size: u64) -> bool {
        let mut s = [0u8; 144];
        let mode: u16 = if is_dir { 0o040755 } else { 0o100644 };
        s[0..4].copy_from_slice(&0i32.to_le_bytes());
        s[4..6].copy_from_slice(&mode.to_le_bytes());
        s[6..8].copy_from_slice(&1u16.to_le_bytes());
        s[8..16].copy_from_slice(&1u64.to_le_bytes());
        s[16..20].copy_from_slice(&501u32.to_le_bytes());
        s[20..24].copy_from_slice(&20u32.to_le_bytes());
        for base in [32usize, 48, 64, 80] {
            s[base..base + 8].copy_from_slice(&DARWIN_EPOCH.to_le_bytes());
        }
        s[96..104].copy_from_slice(&(size as i64).to_le_bytes());
        s[104..112].copy_from_slice(&(((size + 511) / 512) as i64).to_le_bytes());
        s[112..116].copy_from_slice(&4096i32.to_le_bytes());
        self.gm.write(gva, &s)
    }
    fn open_path(&mut self, path: &[u8], flags: u64) -> i64 {
        // Special devices.
        if path == b"/dev/null" || path == b"/dev/zero" {
            self.files.push(Some(File { path: path.to_vec(), data: alloc::vec::Vec::new(), off: 0, is_dir: false }));
            self.opens += 1;
            return (self.files.len() + 2) as i64;
        }
        match self.sess.try_stat(path) {
            Ok(st) => {
                if st.is_dir {
                    if flags & 3 != 0 { return -21; } // EISDIR for write open
                    self.files.push(Some(File { path: path.to_vec(), data: alloc::vec::Vec::new(), off: 0, is_dir: true }));
                    self.opens += 1;
                    return (self.files.len() + 2) as i64;
                }
                match self.sess.try_read_all(path) {
                    Ok((buf, n)) => {
                        let data = buf.as_slice()[..n].to_vec();
                        self.files.push(Some(File { path: path.to_vec(), data, off: 0, is_dir: false }));
                        self.opens += 1;
                        (self.files.len() + 2) as i64
                    }
                    Err(er) => -(er as i64),
                }
            }
            Err(er) => {
                if flags & 0x600 != 0 {
                    // O_CREAT/O_TRUNC on the read-only imagefs
                    return -30; // EROFS
                }
                -(er as i64)
            }
        }
    }
    fn alloc_region(&mut self, addr: u64, len: usize, prot: u64) -> i64 {
        let pages = ((len + 4095) / 4096).max(1);
        let mut base = if addr != 0 && addr % 4096 == 0 {
            addr
        } else {
            let b = self.next_mmap;
            self.next_mmap += ((pages as u64) * 4096 + 0x10_0000 - 1) & !(0x10_0000 - 1);
            b
        };
        if base == 0 { base = 0x6000_0000_0000; }
        let mut rights = e::CAP_READ;
        if prot & 2 != 0 { rights |= e::CAP_WRITE; }
        if prot & 4 != 0 { rights |= e::CAP_EXEC; }
        for i in 0..pages {
            let f = match e::frame_create() { Some(f) => f, None => return -12 };
            let hva = match e::map_frame(f) { Some(v) => v, None => return -12 };
            let dst = unsafe { core::slice::from_raw_parts_mut(hva as *mut u8, 4096) };
            for b in dst.iter_mut() { *b = 0; }
            let gva = base + (i as u64) * 4096;
            if !e::vspace_map_rights(self.vs, f, gva, rights) { return -12; }
            self.gm.add(gva, hva);
        }
        self.mmaps += 1;
        base as i64
    }

    /// Handle one Darwin syscall for thread `tid`; returns true when the thread
    /// should be resumed via `reply`, false when it exited/was terminated.
    fn handle_syscall(&mut self, tid: usize, regs: &mut [u64]) -> bool {
        let nr_raw = regs[e::reg::x86::RAX];
        let a0 = regs[e::reg::x86::RDI];
        let a1 = regs[e::reg::x86::RSI];
        let a2 = regs[e::reg::x86::RDX];
        let a3 = regs[e::reg::x86::R10];
        let a4 = regs[e::reg::x86::R8];
        let a5 = regs[6]; // TrapFrame.r9 (TrapFrame index 6: r15,r14,r13,r12,r11,r10,r9,r8,...)
        let _ = a5;
        let mut ret: i64 = -38; // ENOSYS
        let mut reply = true;

        if nr_raw & 0x0100_0000 != 0 && nr_raw & 0x0200_0000 == 0 {
            // ---- Mach traps (0x1000000 + trap) ----
            self.mach_traps += 1;
            let trap = nr_raw & 0x00ff_ffff;
            ret = match trap {
                3 => (e::clock_ns() / 1000) as i64, // mach_absolute_time
                26 => { self.next_port += 1; (0x1000 + self.next_port) as i64 } // mach_reply_port
                28 => 0x103, // task_self_trap
                29 => (0x200 + tid as i64), // thread_self_trap
                30 => 0x102, // host_self_trap
                31 => {
                    // mach_msg_trap(msg, option, send_size, rcv_size, rcv_name, timeout)
                    // Minimal in-process semantics: a receive-only call gets a
                    // zero-length message header; everything else succeeds.
                    if a0 != 0 {
                        if a1 & 0x2 != 0 && a2 == 0 && a3 >= 24 {
                            let mut hdr = [0u8; 24];
                            hdr[0..4].copy_from_slice(&0x0100_001cu32.to_le_bytes()); // remote port
                            hdr[4..8].copy_from_slice(&(a3 as u32).to_le_bytes());    // msgh_size
                            let _ = self.gm.write(a0, &hdr);
                        }
                    }
                    0 // KERN_SUCCESS
                }
                _ => -38,
            };
        } else if nr_raw & 0x0200_0000 != 0 {
            // ---- BSD syscalls (0x2000000 + nr) ----
            let nr = nr_raw & 0x00ff_ffff;
            match nr {
                1 => { // exit
                    self.saw_exit = true;
                    self.exit_code = a0 as i64;
                    ret = 0;
                    reply = false;
                }
                3 => { // read(fd, buf, n)
                    let n = a2 as usize;
                    if a0 == 0 {
                        ret = 0;
                    } else if a0 >= 3 {
                        let idx = (a0 - 3) as usize;
                        let mut out: alloc::vec::Vec<u8> = alloc::vec![0u8; n];
                        let mut got = 0usize;
                        if let Some(Some(f)) = self.files.get_mut(idx) {
                            if f.is_dir { ret = -21; }
                            else {
                                let avail = f.data.len().saturating_sub(f.off);
                                got = core::cmp::min(n, avail);
                                out[..got].copy_from_slice(&f.data[f.off..f.off + got]);
                                f.off += got;
                                if self.gm.write(a1, &out[..got]) { ret = got as i64; } else { ret = -14; }
                            }
                        } else { ret = -9; }
                    } else { ret = -9; }
                }
                4 => { // write(fd, buf, n)
                    let n = a2 as usize;
                    if a0 == 1 || a0 == 2 {
                        if let Some(data) = self.mem_read(a1, n) {
                            e::console_write(&data);
                            ret = n as i64;
                        } else { ret = -14; }
                    } else if a0 >= 3 {
                        let idx = (a0 - 3) as usize;
                        let path = match self.files.get(idx) {
                            Some(Some(f)) => Some(f.path.clone()),
                            _ => None,
                        };
                        if let Some(path) = path {
                            if let Some(data) = self.mem_read(a1, n) {
                                let ok = self.sess.try_write_all(&path, &data).is_ok();
                                ret = if ok { n as i64 } else { -30 };
                            } else { ret = -14; }
                        } else { ret = -9; }
                    } else { ret = -9; }
                }
                5 => { // open(path, flags, mode)
                    if let Some(p) = self.gm.read_cstr(a0, 512) {
                        ret = self.open_path(&p, a1);
                    } else { ret = -14; }
                }
                6 => { // close(fd)
                    if a0 >= 3 && ((a0 - 3) as usize) < self.files.len() {
                        self.files[(a0 - 3) as usize] = None;
                        ret = 0;
                    } else { ret = -9; }
                }
                10 => ret = -30, // unlink: read-only imagefs
                12 => ret = 0,   // chdir
                20 => ret = 1000, // getpid
                24 | 25 => ret = 501, // getuid / geteuid
                41 => { // dup(fd)
                    if a0 >= 3 && ((a0 - 3) as usize) < self.files.len() {
                        let f = self.files[(a0 - 3) as usize].take();
                        match f {
                            Some(f) => {
                                let nf = File { path: f.path, data: f.data, off: f.off, is_dir: f.is_dir };
                                self.files.push(Some(nf));
                                ret = (self.files.len() + 2) as i64;
                            }
                            None => ret = -9,
                        }
                    } else { ret = -9; }
                }
                48 | 329 => ret = 0, // sigprocmask / __pthread_sigmask
                54 => ret = -25, // ioctl: ENOTTY
                58 => { // readlink(path, buf, n)
                    if let Some(p) = self.gm.read_cstr(a0, 512) {
                        let n = a2 as usize;
                        if self.gm.write(a1, &p[..core::cmp::min(n, p.len())]) { ret = p.len() as i64; } else { ret = -14; }
                    } else { ret = -14; }
                }
                73 => { // munmap(addr, len)
                    let pages = ((a1 + 4095) / 4096).max(1);
                    for i in 0..pages {
                        let va = a0 + i * 4096;
                        let _ = e::vspace_unmap_va(self.vs, va);
                        self.gm.unmap_va(va);
                    }
                    ret = 0;
                }
                74 => { // mprotect(addr, len, prot)
                    let pages = ((a1 + 4095) / 4096).max(1);
                    let mut rights = e::CAP_READ;
                    if a2 & 2 != 0 { rights |= e::CAP_WRITE; }
                    if a2 & 4 != 0 { rights |= e::CAP_EXEC; }
                    let mut ok = true;
                    for i in 0..pages {
                        if !e::vspace_protect(self.vs, a0 + i * 4096, rights) { ok = false; break; }
                    }
                    ret = if ok { 0 } else { -1 };
                }
                90 => ret = 0, // dup2
                92 => ret = 0, // fcntl
                93 => ret = 0, // select: no fds ready
                95 => ret = 0, // fsync
                116 => { // gettimeofday(tv, tz)
                    let ns = e::clock_ns();
                    let sec = DARWIN_EPOCH + (ns / 1_000_000_000) as i64;
                    let usec = ((ns % 1_000_000_000) / 1000) as i32;
                    if a0 != 0 {
                        let mut tv = [0u8; 16];
                        tv[0..8].copy_from_slice(&sec.to_le_bytes());
                        tv[8..12].copy_from_slice(&usec.to_le_bytes());
                        if !self.gm.write(a0, &tv) { ret = -14; } else { ret = 0; }
                    } else { ret = 0; }
                    if a1 != 0 {
                        let tz = [0u8; 8];
                        let _ = self.gm.write(a1, &tz);
                    }
                }
                136 => ret = -30, // mkdir: read-only imagefs
                157 | 158 => ret = -1, // statfs / fstatfs
                188 | 338 => { // stat / stat64(path, buf)
                    if let Some(p) = self.gm.read_cstr(a0, 512) {
                        match self.sess.try_stat(&p) {
                            Ok(st) => {
                                if self.write_stat(a1, st.is_dir, st.size) { ret = 0; self.stats += 1; } else { ret = -14; }
                            }
                            Err(er) => ret = -(er as i64),
                        }
                    } else { ret = -14; }
                }
                189 | 339 => { // fstat / fstat64(fd, buf)
                    if a0 >= 3 && ((a0 - 3) as usize) < self.files.len() {
                        if let Some(Some(f)) = self.files.get((a0 - 3) as usize) {
                            let (dir, size) = (f.is_dir, f.data.len() as u64);
                            if self.write_stat(a1, dir, size) { ret = 0; self.stats += 1; } else { ret = -14; }
                        } else { ret = -9; }
                    } else if a0 <= 2 {
                        if self.write_stat(a1, false, 0) { ret = 0; self.stats += 1; } else { ret = -14; }
                    } else { ret = -9; }
                }
                196 | 344 => { // getdirentries / getdirentries64(fd, buf, n, basep)
                    let idx = if a0 >= 3 { (a0 - 3) as usize } else { usize::MAX };
                    let is_dir = matches!(self.files.get(idx), Some(Some(f)) if f.is_dir);
                    if !is_dir { ret = -20; }
                    else {
                        if a3 != 0 { let _ = self.gm.write(a3, &0u64.to_le_bytes()); }
                        ret = 0; // empty directory stream (no readdir op in FsSession yet)
                    }
                }
                194 => { // getrlimit(resource, rlp)
                    let mut rl = [0u8; 16];
                    rl[0..8].copy_from_slice(&0x7fff_ffffu64.to_le_bytes());
                    rl[8..16].copy_from_slice(&0x7fff_ffffu64.to_le_bytes());
                    if self.gm.write(a1, &rl) { ret = 0; } else { ret = -14; }
                }
                195 => ret = 0, // setrlimit
                197 => { // mmap(addr, len, prot, flags, fd, offset)
                    if a2 == 0 { ret = -1; }
                    else { ret = self.alloc_region(a0, a1 as usize, a2); }
                }
                199 => { // lseek(fd, off, whence)
                    let idx = if a0 >= 3 { (a0 - 3) as usize } else { usize::MAX };
                    match self.files.get_mut(idx) {
                        Some(Some(f)) => {
                            let base: i64 = match a2 { 0 => 0, 1 => f.off as i64, 2 => f.data.len() as i64, _ => -1 };
                            if base < 0 { ret = -22; }
                            else {
                                let no = base + a1 as i64;
                                if no < 0 { ret = -22; } else { f.off = no as usize; ret = no; }
                            }
                        }
                        _ => ret = -9,
                    }
                }
                220 => ret = -45, // getattrlist: EOPNOTSUPP
                230 => ret = 0, // poll: no fds ready
                286 => ret = tid as i64, // gettid
                301..=312 => ret = 0, // psynch_* (single-threaded test guest: no contention)
                327 => ret = 0, // issetugid
                328 | 331 | 332 | 333 => ret = 0, // __pthread_*
                360 => { // bsdthread_create(func, stack, pthread, flags, pth_unique)
                    let ntid = e::create_task_in_vspace(self.vs, a0, a1 & !0xfu64, a2);
                    match ntid {
                        Some(nt) => {
                            let ok = e::set_fault_endpoint(nt, Some(self.ep))
                                && e::set_delegate(nt, true)
                                && e::start_task(nt);
                            if ok {
                                self.threads.push(nt);
                                self.threads_created += 1;
                                ret = 0;
                            } else {
                                let _ = e::task_kill(nt);
                                ret = -12;
                            }
                        }
                        None => ret = -12,
                    }
                }
                361 => { // bsdthread_terminate
                    ret = 0;
                    reply = false;
                }
                366 => ret = 0, // bsdthread_register
                367 => ret = 0, // workq_open
                372 => ret = (0x200 + tid as i64), // thread_selfid
                500 => { // getentropy(buf, len)
                    let n = core::cmp::min(a1 as usize, 256);
                    let mut v = alloc::vec![0u8; n];
                    let ns = e::clock_ns();
                    for i in 0..n { v[i] = ((ns >> ((i % 8) * 8)) ^ (i as u64 * 37)) as u8; }
                    if self.gm.write(a0, &v) { ret = 0; } else { ret = -14; }
                }
                _ => ret = -38,
            }
        } else if nr_raw == 0 {
            // syscall(0) indirect: number in a0, args shifted — not supported
            ret = -38;
        }

        regs[e::reg::x86::RAX] = ret as u64;
        reply
    }

    fn handle_fault(&mut self, tid: usize) -> bool {
        // VM / user fault: kill the faulting guest thread; the supervisor stops
        // when the main thread dies.
        let _ = tid;
        true
    }
}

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
    let mut gm = GuestMem::new();
    let mut pages_mapped = 0u64;
    let mut frames_ok = true;
    for seg in &segs {
        let pages = ((seg.vmsize + 4095) / 4096) as usize;
        for i in 0..pages {
            let f = match e::frame_create() { Some(f) => f, None => { frames_ok = false; break; } };
            // Map the frame into our own VSpace to fill it; the mapping is KEPT
            // so the syscall layer can access guest memory through this alias.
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
            gm.add(va, view);
            pages_mapped += 1;
        }
    }
    // stack: 4 pages RW at 0x7000_0000_0000
    let stack_va = 0x7000_0000_0000u64;
    let mut stack_top = stack_va;
    for i in 0..4u64 {
        let f = match e::frame_create() { Some(f) => f, None => { frames_ok = false; break; } };
        let view = match e::map_frame(f) { Some(v) => v, None => { frames_ok = false; break; } };
        let dst = unsafe { core::slice::from_raw_parts_mut(view as *mut u8, 4096) };
        for b in dst.iter_mut() { *b = 0; }
        if !e::vspace_map_rights(vs, f, stack_va + i * 4096, e::CAP_READ | e::CAP_WRITE) { frames_ok = false; break; }
        gm.add(stack_va + i * 4096, view);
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

    let mut srv = Server {
        gm,
        sess: &sess,
        files: alloc::vec::Vec::new(),
        vs,
        ep,
        ep_id,
        threads: alloc::vec![tid],
        main_tid: tid,
        next_mmap: 0x6000_0000_0000,
        next_port: 0,
        syscalls: 0,
        saw_exit: false,
        exit_code: 0,
        opens: 0,
        stats: 0,
        mmaps: 0,
        threads_created: 0,
        mach_traps: 0,
    };

    // Fault-dispatch loop: answer delegated syscalls from ring 3.
    let mut i = 0;
    while i < 4096 && !srv.saw_exit {
        let mut w = [0u64; 4];
        let n = e::recvv(ep_id, &mut w);
        if n == 0 || n == usize::MAX { break; }
        let kind = w[0];
        let badge = e::msg_badge();
        let cur_tid = if badge != 0 && srv.threads.iter().any(|&t| t as u64 == badge) { badge as usize } else { tid };
        if kind == e::FAULT_SYSCALL {
            srv.syscalls += 1;
            let mut regs = [0u64; 22];
            let _ = e::read_regs(cur_tid, &mut regs);
            let reply = srv.handle_syscall(cur_tid, &mut regs);
            let _ = e::write_regs(cur_tid, &regs);
            if !reply {
                let _ = e::task_kill(cur_tid);
                if cur_tid == tid {
                    break;
                }
            } else {
                let _ = e::reply(0);
            }
        } else {
            // VM / user fault: stop the faulting thread.
            puts(b"[ds3] guest_fault kind="); putn(kind); puts(b" tid="); putn(cur_tid as u64); puts(b"\n");
            let _ = e::task_kill(cur_tid);
            if cur_tid == tid {
                let _ = e::reply(0);
                break;
            }
        }
        i += 1;
    }
    puts(b"[ds3] guest_syscalls="); putn(srv.syscalls);
    puts(b" exit="); putn(if srv.saw_exit { 1 } else { 0 });
    puts(b" code="); putn(srv.exit_code as u64);
    puts(b"\n");
    puts(b"[ds3] darwin_syscalls opens="); putn(srv.opens);
    puts(b" stats="); putn(srv.stats);
    puts(b" mmaps="); putn(srv.mmaps);
    puts(b" threads="); putn(srv.threads_created);
    puts(b" mach="); putn(srv.mach_traps);
    puts(b"\n");
    let ok = motd && is_dir && missing && frames_ok && pages_mapped > 0 && srv.saw_exit
        && srv.exit_code == 7 && srv.opens >= 1 && srv.stats >= 1 && srv.mmaps >= 1
        && srv.threads_created >= 1 && srv.mach_traps >= 1;
    puts(if ok { b"[ds3] PHASE12_RING3_DARWINSERVER_PASS\n" } else { b"[ds3] PHASE12_RING3_DARWINSERVER_FAIL\n" });
    for t in &srv.threads { let _ = e::task_kill(*t); }
    e::exit(if ok { 0 } else { 1 })
}
e::easy_entry!(main);
