//! Linux/base-linux backend of [`HostSys`]: raw Linux syscalls and glibc
//! wrappers.  This is the only module allowed to bind host libc directly.

#![allow(non_snake_case)]

use core::ffi::c_void;
use crate::HostSys;

extern "C" {
    fn mmap(addr: *mut c_void, len: usize, prot: i32, flags: i32, fd: i32, off: i64) -> *mut c_void;
    fn mprotect(addr: *mut c_void, len: usize, prot: i32) -> i32;
    fn munmap(addr: *mut c_void, len: usize) -> i32;
    fn open(path: *const u8, flags: i32, ...) -> i32;
    fn read(fd: i32, buf: *mut u8, len: usize) -> isize;
    fn write(fd: i32, buf: *const u8, len: usize) -> isize;
    fn close(fd: i32) -> i32;
    fn lseek(fd: i32, off: i64, whence: i32) -> i64;
    fn pread(fd: i32, buf: *mut u8, len: usize, off: i64) -> isize;
    fn pwrite(fd: i32, buf: *const u8, len: usize, off: i64) -> isize;
    fn mkdir(path: *const u8, mode: u32) -> i32;
    fn unlink(path: *const u8) -> i32;
    fn rename(from: *const u8, to: *const u8) -> i32;
    fn access(path: *const u8, mode: i32) -> i32;
    fn chdir(path: *const u8) -> i32;
    fn getcwd(buf: *mut u8, size: usize) -> *mut u8;
    fn clock_gettime(clk: i32, ts: *mut u8) -> i32;
    fn usleep(us: u32) -> i32;
    fn nanosleep(req: *const u8, rem: *mut u8) -> i32;
    fn getpid() -> i32;
    fn kill(pid: i32, sig: i32) -> i32;
    fn raise(sig: i32) -> i32;
    fn pthread_self() -> usize;
    fn sched_yield() -> i32;
    fn pthread_create(t: *mut usize, attr: *const c_void, start: extern "C" fn(*mut c_void) -> *mut c_void, arg: *mut c_void) -> i32;
    fn pthread_detach(t: usize) -> i32;
    fn waitpid(pid: i32, status: *mut i32, opts: i32) -> i32;
    fn fork() -> i32;
    fn execvp(file: *const u8, argv: *const *const u8) -> i32;
    fn sigaction(sig: i32, act: *const u8, old: *mut u8) -> i32;
    fn sigaltstack(ss: *const u8, old: *mut u8) -> i32;
    fn pthread_sigmask(how: i32, set: *const u8, old: *mut u8) -> i32;
    fn getrandom(buf: *mut u8, len: usize, flags: u32) -> isize;
    fn abort() -> !;
    fn isatty(fd: i32) -> i32;
    fn sysconf(name: i32) -> i64;
    fn getenv(name: *const u8) -> *mut u8;
    fn setenv(name: *const u8, value: *const u8, overwrite: i32) -> i32;
    fn dlopen(filename: *const core::ffi::c_char, flags: i32) -> *mut c_void;
    fn dlsym(handle: *mut c_void, symbol: *const core::ffi::c_char) -> *mut c_void;
    fn dlerror() -> *const core::ffi::c_char;
    fn malloc(size: usize) -> *mut c_void;
    fn calloc(n: usize, size: usize) -> *mut c_void;
    fn realloc(p: *mut c_void, size: usize) -> *mut c_void;
    fn free(p: *mut c_void);
    fn malloc_usable_size(p: *mut c_void) -> usize;
    fn posix_memalign(memptr: *mut *mut c_void, alignment: usize, size: usize) -> i32;
    fn memcpy(dst: *mut c_void, src: *const c_void, n: usize) -> *mut c_void;
    fn memmove(dst: *mut c_void, src: *const c_void, n: usize) -> *mut c_void;
    fn memset(dst: *mut c_void, c: i32, n: usize) -> *mut c_void;
    fn memcmp(a: *const c_void, b: *const c_void, n: usize) -> i32;
    fn memchr(s: *const c_void, c: i32, n: usize) -> *mut c_void;
    fn strlen(s: *const u8) -> usize;
    fn strcmp(a: *const u8, b: *const u8) -> i32;
    fn strncmp(a: *const u8, b: *const u8, n: usize) -> i32;
    fn strchr(s: *const u8, c: i32) -> *mut u8;
    fn strrchr(s: *const u8, c: i32) -> *mut u8;
    fn strdup(s: *const u8) -> *mut u8;
    fn strtoll(s: *const u8, end: *mut *mut i8, base: i32) -> i64;
    fn socket(domain: i32, ty: i32, proto: i32) -> i32;
    fn bind(fd: i32, addr: *const c_void, len: u32) -> i32;
    fn listen(fd: i32, backlog: i32) -> i32;
    fn accept(fd: i32, addr: *mut c_void, len: *mut u32) -> i32;
    fn connect(fd: i32, addr: *const c_void, len: u32) -> i32;
    fn send(fd: i32, buf: *const u8, len: usize, flags: i32) -> isize;
    fn recv(fd: i32, buf: *mut u8, len: usize, flags: i32) -> isize;
    fn sendto(fd: i32, buf: *const u8, len: usize, flags: i32, addr: *const c_void, alen: u32) -> isize;
    fn recvfrom(fd: i32, buf: *mut u8, len: usize, flags: i32, addr: *mut c_void, alen: *mut u32) -> isize;
    fn shutdown(fd: i32, how: i32) -> i32;
    fn setsockopt(fd: i32, level: i32, name: i32, val: *const c_void, len: u32) -> i32;
    fn getsockopt(fd: i32, level: i32, name: i32, val: *mut c_void, len: *mut u32) -> i32;
    fn getsockname(fd: i32, addr: *mut c_void, len: *mut u32) -> i32;
    fn getpeername(fd: i32, addr: *mut c_void, len: *mut u32) -> i32;
    fn poll(fds: *mut c_void, nfds: u64, timeout: i32) -> i32;
    fn sin(x: f64) -> f64; fn cos(x: f64) -> f64; fn tan(x: f64) -> f64;
    fn exp(x: f64) -> f64; fn log(x: f64) -> f64; fn log10(x: f64) -> f64;
    fn pow(x: f64, y: f64) -> f64; fn floor(x: f64) -> f64; fn ceil(x: f64) -> f64;
    fn round(x: f64) -> f64; fn fmod(x: f64, y: f64) -> f64; fn fabs(x: f64) -> f64;
    fn sqrt(x: f64) -> f64; fn atan2(y: f64, x: f64) -> f64;
    fn time(t: *mut i64) -> i64;
    fn gmtime_r(t: *const i64, tm: *mut u8) -> *mut u8;
    fn localtime_r(t: *const i64, tm: *mut u8) -> *mut u8;
    fn strftime(s: *mut u8, max: usize, fmt: *const u8, tm: *const u8) -> usize;
    fn syscall(num: i64, ...) -> i64;
    fn gettimeofday(tv: *mut c_void, tz: *mut c_void) -> i32;
    fn __errno_location() -> *mut i32;
}

pub struct LinuxHostSys;

#[inline]
fn cstr(s: &str) -> Vec<u8> { let mut v = s.as_bytes().to_vec(); v.push(0); v }

impl HostSys for LinuxHostSys {
    fn mem_map(&self, addr: usize, len: usize, prot: i32, flags: i32, fd: i32, off: i64) -> usize {
        let r = unsafe { mmap(addr as *mut c_void, len, prot, flags, fd, off) };
        if r as isize == -1 { usize::MAX } else { r as usize }
    }
    fn mem_protect(&self, addr: usize, len: usize, prot: i32) -> i32 { unsafe { mprotect(addr as *mut c_void, len, prot) } }
    fn mem_unmap(&self, addr: usize, len: usize) -> i32 { unsafe { munmap(addr as *mut c_void, len) } }

    fn file_open(&self, path: &str, flags: i32, mode: u32) -> i32 {
        let p = cstr(path);
        unsafe { open(p.as_ptr(), flags, mode) }
    }
    fn file_read(&self, fd: i32, buf: &mut [u8]) -> isize { unsafe { read(fd, buf.as_mut_ptr(), buf.len()) } }
    fn file_write(&self, fd: i32, buf: &[u8]) -> isize { unsafe { write(fd, buf.as_ptr(), buf.len()) } }
    fn file_close(&self, fd: i32) -> i32 { unsafe { close(fd) } }
    fn file_lseek(&self, fd: i32, off: i64, whence: i32) -> i64 { unsafe { lseek(fd, off, whence) } }
    fn file_pread(&self, fd: i32, buf: &mut [u8], off: i64) -> isize { unsafe { pread(fd, buf.as_mut_ptr(), buf.len(), off) } }
    fn file_pwrite(&self, fd: i32, buf: &[u8], off: i64) -> isize { unsafe { pwrite(fd, buf.as_ptr(), buf.len(), off) } }
    fn file_fstat(&self, fd: i32, out: *mut u8) -> i32 { crate::linux::host_fstat(fd, out) }
    fn file_fstatat(&self, dfd: i32, path: &str, out: *mut u8, flags: i32) -> i32 {
        let p = cstr(path);
        crate::linux::host_fstatat(dfd, p.as_ptr(), out, flags)
    }
    fn file_stat(&self, path: &str, out: *mut u8, follow: bool) -> i32 {
        let p = cstr(path);
        crate::linux::host_stat_path(p.as_ptr(), out, follow)
    }
    fn file_mkdir(&self, path: &str, mode: u32) -> i32 { let p = cstr(path); unsafe { mkdir(p.as_ptr(), mode) } }
    fn file_unlink(&self, path: &str) -> i32 { let p = cstr(path); unsafe { unlink(p.as_ptr()) } }
    fn file_rename(&self, from: &str, to: &str) -> i32 {
        let a = cstr(from); let b = cstr(to);
        unsafe { rename(a.as_ptr(), b.as_ptr()) }
    }
    fn file_access(&self, path: &str, mode: i32) -> i32 { let p = cstr(path); unsafe { access(p.as_ptr(), mode) } }
    fn file_chdir(&self, path: &str) -> i32 { let p = cstr(path); unsafe { chdir(p.as_ptr()) } }
    fn file_getcwd(&self, buf: &mut [u8]) -> usize {
        let r = unsafe { getcwd(buf.as_mut_ptr(), buf.len()) };
        if r.is_null() { 0 } else { let mut n = 0usize; while n < buf.len() && buf[n] != 0 { n += 1; } n }
    }
    fn file_read_all(&self, path: &str) -> Option<Vec<u8>> {
        std::fs::read(path).ok()
    }
    fn mkdtemp(&self, template: &str) -> Option<String> {
        extern "C" { fn mkdtemp(t: *mut u8) -> *mut u8; }
        let mut b = cstr(template);
        let r = unsafe { mkdtemp(b.as_mut_ptr()) };
        if r.is_null() { return None; }
        Some(unsafe { std::ffi::CStr::from_ptr(r as *const i8) }.to_string_lossy().into_owned())
    }
    fn file_opendir(&self, path: &str) -> usize {
        let p = cstr(path);
        // Linux opendir via glibc; opaque DIR*.
        extern "C" { fn opendir(p: *const u8) -> *mut c_void; }
        unsafe { opendir(p.as_ptr()) as usize }
    }
    fn file_readdir(&self, dir: usize, out: *mut u8) -> i32 {
        // Fill a Darwin dirent (1048 bytes); returns 1 on entry, 0 at end.
        extern "C" { fn readdir(d: *mut c_void) -> *mut u8; }
        #[repr(C)] struct LinuxDirent { d_ino: u64, d_off: i64, d_reclen: u16, d_type: u8, d_name: [u8; 256] }
        let e = unsafe { readdir(dir as *mut c_void) as *const LinuxDirent };
        if e.is_null() { return 0; }
        unsafe {
            let name = &(*e).d_name;
            let mut n = 0usize; while n < 256 && name[n] != 0 { n += 1; }
            core::ptr::write_bytes(out, 0, 1048);
            *(out as *mut u64) = (*e).d_ino;
            *(out.add(8) as *mut u64) = (*e).d_off as u64;
            *(out.add(16) as *mut u16) = 1048;
            *(out.add(18) as *mut u16) = n as u16;
            *out.add(20) = (*e).d_type;
            core::ptr::copy_nonoverlapping(name.as_ptr(), out.add(21), n);
        }
        1
    }
    fn file_closedir(&self, dir: usize) -> i32 {
        extern "C" { fn closedir(d: *mut c_void) -> i32; }
        unsafe { closedir(dir as *mut c_void) }
    }

    fn host_nanosleep(&self, secs: i64, nsecs: i64) -> i32 {
        let ts = [secs, nsecs];
        unsafe { nanosleep(ts.as_ptr() as *const u8, core::ptr::null_mut()) }
    }
    fn clock_now_ns(&self, clock: i32) -> u64 {
        let mut ts = [0u64; 2];
        if unsafe { clock_gettime(clock, ts.as_mut_ptr() as *mut u8) } != 0 { return 0; }
        ts[0].wrapping_mul(1_000_000_000).wrapping_add(ts[1])
    }
    fn sleep_us(&self, us: u32) { unsafe { usleep(us); } }

    fn proc_id(&self) -> i32 { unsafe { getpid() } }
    fn proc_abort(&self) -> ! { unsafe { abort() } }
    fn isatty(&self, fd: i32) -> i32 { unsafe { isatty(fd) } }
    fn sysconf(&self, name: i64) -> i64 { unsafe { sysconf(name as i32) } }
    fn getenv(&self, name: *const u8) -> *mut u8 { unsafe { getenv(name) } }
    fn setenv_host(&self, name: *const u8, value: *const u8, overwrite: i32) -> i32 { unsafe { setenv(name, value, overwrite) } }
    fn proc_exit(&self, code: i32) -> ! {
        unsafe { syscall(231, code as i64); loop { core::hint::spin_loop(); } }
    }
    fn proc_spawn(&self, path: &str, argv: &[String]) -> i32 {
        let p = cstr(path);
        let mut cargs: Vec<Vec<u8>> = argv.iter().map(|a| cstr(a)).collect();
        let mut ptrs: Vec<*const u8> = cargs.iter_mut().map(|a| a.as_ptr()).collect();
        ptrs.push(core::ptr::null());
        let pid = unsafe { fork() };
        if pid < 0 { return -1; }
        if pid == 0 {
            unsafe { execvp(p.as_ptr(), ptrs.as_ptr()); syscall(231, 127i64); }
        }
        0
    }
    fn proc_wait(&self, pid: i32, status: *mut i32, opts: i32) -> i32 { unsafe { waitpid(pid, status, opts) } }
    fn proc_kill(&self, pid: i32, sig: i32) -> i32 { unsafe { kill(pid, sig) } }
    fn proc_tgkill(&self, tgid: i32, tid: i32, sig: i32) -> i32 {
        unsafe { syscall(234, tgid as i64, tid as i64, sig as i64) as i32 }
    }
    fn thread_id(&self) -> i32 {
        unsafe { syscall(186) as i32 } // SYS_gettid
    }
    fn thread_self(&self) -> usize { unsafe { pthread_self() } }
    fn thread_yield(&self) { unsafe { sched_yield(); } }
    fn thread_spawn(&self, f: extern "C" fn(*mut c_void) -> *mut c_void, arg: *mut c_void) -> i32 {
        let mut t = 0usize;
        let rc = unsafe { pthread_create(&mut t, core::ptr::null(), f, arg) };
        if rc != 0 { return rc; }
        unsafe { pthread_detach(t); }
        0
    }

    fn signal_install(&self, lsig: i32, handler: usize, flags: i32, mask: [u64; 16]) -> i32 {
        // glibc x86_64 struct sigaction is 152 bytes: handler, mask[16], flags, pad, restorer.
        #[repr(C)] struct L { handler: usize, mask: [u64; 16], flags: i32, _pad: i32, restorer: usize }
        let a = L { handler, mask, flags, _pad: 0, restorer: 0 };
        unsafe { sigaction(lsig, &a as *const L as *const u8, core::ptr::null_mut()) }
    }
    fn signal_query(&self, lsig: i32, out: *mut u8) -> i32 {
        unsafe { sigaction(lsig, core::ptr::null(), out) }
    }
    fn signal_altstack(&self, ss: *const u8, old: *mut u8) -> i32 { unsafe { sigaltstack(ss, old) } }
    fn signal_raise(&self, lsig: i32) -> i32 { unsafe { raise(lsig) } }
    fn sigmask(&self, how: i32, set: *const u64, old: *mut u64) -> i32 {
        unsafe { pthread_sigmask(how, set as *const u8, old as *mut u8) }
    }


    // ---- network ----
    fn net_socket(&self, domain: i32, ty: i32, proto: i32) -> i32 { unsafe { socket(domain, ty, proto) } }
    fn net_bind(&self, fd: i32, addr: *const c_void, len: u32) -> i32 { unsafe { bind(fd, addr, len) } }
    fn net_listen(&self, fd: i32, backlog: i32) -> i32 { unsafe { listen(fd, backlog) } }
    fn net_accept(&self, fd: i32, addr: *mut c_void, len: *mut u32) -> i32 { unsafe { accept(fd, addr, len) } }
    fn net_connect(&self, fd: i32, addr: *const c_void, len: u32) -> i32 { unsafe { connect(fd, addr, len) } }
    fn net_send(&self, fd: i32, buf: *const u8, len: usize, flags: i32) -> isize { unsafe { send(fd, buf, len, flags) } }
    fn net_recv(&self, fd: i32, buf: *mut u8, len: usize, flags: i32) -> isize { unsafe { recv(fd, buf, len, flags) } }
    fn net_sendto(&self, fd: i32, buf: *const u8, len: usize, flags: i32, addr: *const c_void, alen: u32) -> isize {
        unsafe { sendto(fd, buf, len, flags, addr, alen) }
    }
    fn net_recvfrom(&self, fd: i32, buf: *mut u8, len: usize, flags: i32, addr: *mut c_void, alen: *mut u32) -> isize {
        unsafe { recvfrom(fd, buf, len, flags, addr, alen) }
    }
    fn net_shutdown(&self, fd: i32, how: i32) -> i32 { unsafe { shutdown(fd, how) } }
    fn net_setsockopt(&self, fd: i32, level: i32, name: i32, val: *const c_void, len: u32) -> i32 { unsafe { setsockopt(fd, level, name, val, len) } }
    fn net_getsockopt(&self, fd: i32, level: i32, name: i32, val: *mut c_void, len: *mut u32) -> i32 { unsafe { getsockopt(fd, level, name, val, len) } }
    fn net_getsockname(&self, fd: i32, addr: *mut c_void, len: *mut u32) -> i32 { unsafe { getsockname(fd, addr, len) } }
    fn net_getpeername(&self, fd: i32, addr: *mut c_void, len: *mut u32) -> i32 { unsafe { getpeername(fd, addr, len) } }
    fn net_poll(&self, fds: *mut c_void, nfds: u64, timeout: i32) -> i32 { unsafe { poll(fds, nfds, timeout) } }
    fn errno(&self) -> i32 { unsafe { *__errno_location() } }
    fn set_errno(&self, e: i32) { unsafe { *__errno_location() = e; } }


    fn math_sin(&self, x: f64) -> f64 { unsafe { sin(x) } }
    fn math_cos(&self, x: f64) -> f64 { unsafe { cos(x) } }
    fn math_tan(&self, x: f64) -> f64 { unsafe { tan(x) } }
    fn math_exp(&self, x: f64) -> f64 { unsafe { exp(x) } }
    fn math_log(&self, x: f64) -> f64 { unsafe { log(x) } }
    fn math_log10(&self, x: f64) -> f64 { unsafe { log10(x) } }
    fn math_pow(&self, x: f64, y: f64) -> f64 { unsafe { pow(x, y) } }
    fn math_floor(&self, x: f64) -> f64 { unsafe { floor(x) } }
    fn math_ceil(&self, x: f64) -> f64 { unsafe { ceil(x) } }
    fn math_round(&self, x: f64) -> f64 { unsafe { round(x) } }
    fn math_fmod(&self, x: f64, y: f64) -> f64 { unsafe { fmod(x, y) } }
    fn math_fabs(&self, x: f64) -> f64 { unsafe { fabs(x) } }
    fn math_sqrt(&self, x: f64) -> f64 { unsafe { sqrt(x) } }
    fn math_atan2(&self, y: f64, x: f64) -> f64 { unsafe { atan2(y, x) } }
    fn time_wall_seconds(&self) -> i64 { unsafe { time(core::ptr::null_mut()) } }
    fn time_tm(&self, t: i64, utc: bool) -> [i32; 9] {
        let mut raw = [0u8; 128];
        let tp: *const i64 = &t;
        unsafe {
            let r = if utc { gmtime_r(tp, raw.as_mut_ptr()) } else { localtime_r(tp, raw.as_mut_ptr()) };
            if r.is_null() { return [0; 9]; }
        }
        // glibc struct tm: 9 ints followed by long tm_gmtoff, char* tm_zone.
        let p = raw.as_ptr() as *const i32;
        let mut out = [0i32; 9];
        for i in 0..9 { out[i] = unsafe { *p.add(i) }; }
        out
    }
    fn time_gettimeofday(&self) -> (i64, i64) {
        // Linux `struct timeval` is two i64 (tv_sec, tv_usec=64-bit).  Bytes 8..16
        // hold the 64-bit usec; the high half (bytes 12..16) is zero on Linux.
        let mut tv = [0i64; 2];
        unsafe { gettimeofday(tv.as_mut_ptr() as *mut c_void, core::ptr::null_mut()); }
        (tv[0], tv[1])
    }
    fn time_format(&self, t: i64, fmt: &str, utc: bool) -> String {
        // Use the host libc strftime with a tm from gmtime_r/localtime_r.
        let mut tm = [0u8; 128];
        let tp: *const i64 = &t;
        unsafe {
            let r = if utc { gmtime_r(tp, tm.as_mut_ptr()) } else { localtime_r(tp, tm.as_mut_ptr()) };
            if r.is_null() { return String::new(); }
        }
        let f = cstr(fmt);
        let mut out = vec![0u8; 256];
        let n = unsafe { strftime(out.as_mut_ptr(), out.len(), f.as_ptr(), tm.as_ptr()) };
        String::from_utf8_lossy(&out[..n]).into_owned()
    }

    fn heap_alloc(&self, size: usize) -> *mut u8 { unsafe { malloc(size) as *mut u8 } }
    fn heap_alloc_zeroed(&self, n: usize, size: usize) -> *mut u8 { unsafe { calloc(n, size) as *mut u8 } }
    fn heap_realloc(&self, p: *mut u8, size: usize) -> *mut u8 { unsafe { realloc(p as *mut c_void, size) as *mut u8 } }
    fn heap_free(&self, p: *mut u8) { unsafe { free(p as *mut c_void) } }
    fn heap_usable_size(&self, p: *mut u8) -> usize { unsafe { malloc_usable_size(p as *mut c_void) } }
    fn heap_alloc_aligned(&self, align: usize, size: usize) -> *mut u8 {
        let mut out: *mut c_void = core::ptr::null_mut();
        let r = unsafe { posix_memalign(&mut out, align, size) };
        if r == 0 { out as *mut u8 } else { core::ptr::null_mut() }
    }
    fn mem_copy(&self, dst: *mut u8, src: *const u8, n: usize) -> *mut u8 { unsafe { memcpy(dst as *mut c_void, src as *const c_void, n) as *mut u8 } }
    fn mem_move(&self, dst: *mut u8, src: *const u8, n: usize) -> *mut u8 { unsafe { memmove(dst as *mut c_void, src as *const c_void, n) as *mut u8 } }
    fn mem_set(&self, dst: *mut u8, c: i32, n: usize) -> *mut u8 { unsafe { memset(dst as *mut c_void, c, n) as *mut u8 } }
    fn mem_compare(&self, a: *const u8, b: *const u8, n: usize) -> i32 { unsafe { memcmp(a as *const c_void, b as *const c_void, n) } }
    fn mem_find(&self, s: *const u8, c: i32, n: usize) -> *mut u8 { unsafe { memchr(s as *const c_void, c, n) as *mut u8 } }
    fn cstr_len(&self, s: *const u8) -> usize { unsafe { strlen(s) } }
    fn cstr_cmp(&self, a: *const u8, b: *const u8) -> i32 { unsafe { strcmp(a, b) } }
    fn cstr_ncmp(&self, a: *const u8, b: *const u8, n: usize) -> i32 { unsafe { strncmp(a, b, n) } }
    fn cstr_find(&self, s: *const u8, c: i32) -> *mut u8 { unsafe { strchr(s, c) as *mut u8 } }
    fn cstr_rfind(&self, s: *const u8, c: i32) -> *mut u8 { unsafe { strrchr(s, c) as *mut u8 } }
    fn cstr_dup(&self, s: *const u8) -> *mut u8 { unsafe { strdup(s) } }
    fn cstr_to_i64(&self, s: *const u8, end: *mut *mut u8, base: i32) -> i64 {
        unsafe { strtoll(s, end as *mut *mut u8 as *mut *mut i8, base) as i64 }
    }
    fn errno_ptr(&self) -> *mut i32 { unsafe { __errno_location() } }
    fn raw_syscall(&self, num: i64, a0: i64, a1: i64, a2: i64, a3: i64, a4: i64, a5: i64) -> i64 {
        unsafe { syscall(num, a0, a1, a2, a3, a4, a5) }
    }

    fn dlopen_host(&self, filename: *const core::ffi::c_char, flags: i32) -> *mut c_void {
        unsafe { dlopen(filename, flags) }
    }
    fn dlsym_host(&self, handle: *mut c_void, symbol: *const core::ffi::c_char) -> *mut c_void {
        unsafe { dlsym(handle, symbol) }
    }
    fn dlerror_host(&self) -> *const core::ffi::c_char {
        unsafe { dlerror() }
    }
    fn entropy(&self, buf: &mut [u8]) -> i32 {
        let r = unsafe { getrandom(buf.as_mut_ptr(), buf.len(), 0) };
        if r == buf.len() as isize { 0 } else { -1 }
    }
    fn self_exe_path(&self) -> String {
        std::env::current_exe().ok().and_then(|p| p.to_str().map(|s| s.to_string())).unwrap_or_default()
    }
}

// ---- stat helpers (Linux struct stat -> Darwin struct stat, 144 bytes) -----

#[repr(C)]
struct LinuxStat {
    st_dev: u64, st_ino: u64, st_nlink: u64, st_mode: u32, st_uid: u32, st_gid: u32,
    __pad0: u32, st_rdev: u64, st_size: i64, st_blksize: i64, st_blocks: i64,
    st_atime: i64, st_atime_nsec: i64, st_mtime: i64, st_mtime_nsec: i64,
    st_ctime: i64, st_ctime_nsec: i64, __unused: [i64; 3],
}
extern "C" {
    #[link_name = "fstat"] fn l_fstat(fd: i32, buf: *mut LinuxStat) -> i32;
    #[link_name = "fstatat"] fn l_fstatat(dfd: i32, p: *const u8, buf: *mut LinuxStat, flags: i32) -> i32;
    #[link_name = "stat"] fn l_stat(p: *const u8, buf: *mut LinuxStat) -> i32;
    #[link_name = "lstat"] fn l_lstat(p: *const u8, buf: *mut LinuxStat) -> i32;
}
pub(crate) fn fill_darwin_stat(src: &LinuxStat, out: *mut u8) {
    unsafe {
        core::ptr::write_bytes(out, 0, 144);
        let put32 = |off: usize, v: u32| *(out.add(off) as *mut u32) = v;
        let put64 = |off: usize, v: u64| *(out.add(off) as *mut u64) = v;
        let put16 = |off: usize, v: u16| *(out.add(off) as *mut u16) = v;
        put32(0, src.st_dev as u32);
        put16(4, (src.st_mode & 0xffff) as u16);
        put16(6, src.st_nlink as u16);
        put64(8, src.st_ino);
        put32(16, src.st_uid);
        put32(20, src.st_gid);
        put32(24, src.st_rdev as u32);
        put64(32, src.st_atime as u64); put64(40, src.st_atime_nsec as u64);
        put64(48, src.st_mtime as u64); put64(56, src.st_mtime_nsec as u64);
        put64(64, src.st_ctime as u64); put64(72, src.st_ctime_nsec as u64);
        put64(80, src.st_mtime as u64); put64(88, src.st_mtime_nsec as u64);
        put64(96, src.st_size as u64);
        put64(104, src.st_blocks as u64);
        put32(112, src.st_blksize as u32);
    }
}
pub(crate) fn host_fstat(fd: i32, out: *mut u8) -> i32 {
    let mut s: LinuxStat = unsafe { core::mem::zeroed() };
    if unsafe { l_fstat(fd, &mut s) } != 0 { return -1; }
    fill_darwin_stat(&s, out); 0
}
pub(crate) fn host_fstatat(dfd: i32, p: *const u8, out: *mut u8, flags: i32) -> i32 {
    let mut s: LinuxStat = unsafe { core::mem::zeroed() };
    if unsafe { l_fstatat(dfd, p, &mut s, flags) } != 0 { return -1; }
    fill_darwin_stat(&s, out); 0
}
pub(crate) fn host_stat_path(p: *const u8, out: *mut u8, follow: bool) -> i32 {
    let mut s: LinuxStat = unsafe { core::mem::zeroed() };
    let rc = unsafe { if follow { l_stat(p, &mut s) } else { l_lstat(p, &mut s) } };
    if rc != 0 { return -1; }
    fill_darwin_stat(&s, out); 0
}
