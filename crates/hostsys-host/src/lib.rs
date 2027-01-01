//! darwulator-hostsys — the single host-OS boundary of the Darwin runtime.
//!
//! Everything above this crate (`libsystem`, `objc`, `corefoundation`, `dyld`,
//! the Swift frameworks) is Darwin-ABI logic.  This crate is the only place
//! that knows how to talk to the host kernel:
//!
//! * on base-linux the default implementation issues raw Linux syscalls /
//!   glibc calls (`linux::LinuxHostSys`);
//! * on a microkernel backend (easyos / seL4, `darwinserver`) another impl of
//!   the same [`HostSys`] trait maps the operations onto the kernel object
//!   protocol (VSpace/Frames, FsSession endpoints, TCBs for threads).
//!
//! The surface is split by OS primitive (mirroring windulator's `crates/sys`):
//!
//!   mem     – virtual memory (map/protect/unmap)
//!   file    – open/read/write/seek/stat/mkdir/readdir/rename/unlink/access
//!   console – stdin/stdout/stderr byte streams (write/read on fd 0..2)
//!   time    – clock_gettime / sleep
//!   proc    – pid, exit, spawn/wait/kill, threads, yield
//!   signal  – sigaction/sigaltstack/raise/sigmask
//!   misc    – entropy, self path
//!
//! `tools/host_gate.py` enforces the boundary: outside `crates/hostsys`, direct
//! use of `std::fs` / `std::process` / `std::thread` / raw `asm!("syscall")`
//! is rejected (with a shrinking baseline while migration is in progress).

#![allow(non_snake_case)]

pub mod linux;

use core::ffi::c_void;

/// Protection bits (same values on Darwin and Linux).
pub const PROT_NONE: i32 = 0;
pub const PROT_READ: i32 = 1;
pub const PROT_WRITE: i32 = 2;
pub const PROT_EXEC: i32 = 4;

/// Host-OS operations.  Implementations must be cheap to call (the runtime
/// keeps a `&'static dyn HostSys`).
pub trait HostSys: Send + Sync {
    // ---- memory ----
    /// `mmap(2)` with Linux flag/prot values; returns the mapping address or
    /// `MAP_FAILED` (`usize::MAX`) on error.
    fn mem_map(&self, addr: usize, len: usize, prot: i32, flags: i32, fd: i32, off: i64) -> usize;
    fn mem_protect(&self, addr: usize, len: usize, prot: i32) -> i32;
    fn mem_unmap(&self, addr: usize, len: usize) -> i32;

    // ---- files ----
    /// `open(2)` with Linux flags; returns fd or negative errno.
    fn file_open(&self, path: &str, flags: i32, mode: u32) -> i32;
    fn file_read(&self, fd: i32, buf: &mut [u8]) -> isize;
    fn file_write(&self, fd: i32, buf: &[u8]) -> isize;
    fn file_close(&self, fd: i32) -> i32;
    fn file_lseek(&self, fd: i32, off: i64, whence: i32) -> i64;
    fn file_pread(&self, fd: i32, buf: &mut [u8], off: i64) -> isize;
    fn file_pwrite(&self, fd: i32, buf: &[u8], off: i64) -> isize;
    /// Fill a Darwin `struct stat` (144 bytes) for an open fd.
    fn file_fstat(&self, fd: i32, out: *mut u8) -> i32;
    /// `fstatat(2)` filling a Darwin `struct stat`.
    fn file_fstatat(&self, dfd: i32, path: &str, out: *mut u8, flags: i32) -> i32;
    /// Fill a Darwin `struct stat` for a path (`stat`/`lstat`).
    fn file_stat(&self, path: &str, out: *mut u8, follow: bool) -> i32;
    fn file_mkdir(&self, path: &str, mode: u32) -> i32;
    fn file_unlink(&self, path: &str) -> i32;
    fn file_rename(&self, from: &str, to: &str) -> i32;
    fn file_access(&self, path: &str, mode: i32) -> i32;
    fn file_chdir(&self, path: &str) -> i32;
    /// getcwd(buffer) -> length (0 on error)
    fn file_getcwd(&self, buf: &mut [u8]) -> usize;
    /// Read a whole file into memory (None on error).
    fn file_read_all(&self, path: &str) -> Option<Vec<u8>>;
    /// Create a unique temporary directory from a template ending in "XXXXXX".
    fn mkdtemp(&self, template: &str) -> Option<String>;
    fn file_opendir(&self, path: &str) -> usize;
    fn file_readdir(&self, dir: usize, out: *mut u8) -> i32;
    fn file_closedir(&self, dir: usize) -> i32;

    // ---- time ----
    /// `nanosleep(secs, nsecs)` (Linux timespec semantics); returns 0 or -1.
    fn host_nanosleep(&self, secs: i64, nsecs: i64) -> i32;
    /// `clock_gettime(clock, &ts)` -> nanoseconds (0 on error).
    fn clock_now_ns(&self, clock: i32) -> u64;
    fn sleep_us(&self, us: u32);

    // ---- process / thread ----
    fn proc_id(&self) -> i32;
    fn proc_abort(&self) -> !;
    fn isatty(&self, fd: i32) -> i32;
    fn sysconf(&self, name: i64) -> i64;
    fn getenv(&self, name: *const u8) -> *mut u8;
    fn setenv_host(&self, name: *const u8, value: *const u8, overwrite: i32) -> i32;
    fn proc_exit(&self, code: i32) -> !;
    /// Spawn a host process (detached or waited by caller); returns 0 on
    /// success.
    fn proc_spawn(&self, path: &str, argv: &[String]) -> i32;
    fn proc_wait(&self, pid: i32, status: *mut i32, opts: i32) -> i32;
    fn proc_kill(&self, pid: i32, sig: i32) -> i32;
    /// `tgkill(tgid, tid, sig)` — deliver a signal to one thread.
    fn proc_tgkill(&self, tgid: i32, tid: i32, sig: i32) -> i32;
    /// Kernel thread id of the calling thread (Linux `gettid`).
    fn thread_id(&self) -> i32;
    fn thread_self(&self) -> usize;
    fn thread_yield(&self);
    /// Run `f(arg)` on a new detached host thread; returns 0 on success.
    fn thread_spawn(&self, f: extern "C" fn(*mut c_void) -> *mut c_void, arg: *mut c_void) -> i32;

    // ---- signals ----
    /// Install a Linux-layout `sigaction` (glibc 152-byte struct) for a
    /// **Linux** signal number.  Returns 0 on success.
    fn signal_install(&self, lsig: i32, handler: usize, flags: i32, mask: [u64; 16]) -> i32;
    fn signal_query(&self, lsig: i32, out: *mut u8) -> i32;
    fn signal_altstack(&self, ss: *const u8, old: *mut u8) -> i32;
    fn signal_raise(&self, lsig: i32) -> i32;
    fn sigmask(&self, how: i32, set: *const u64, old: *mut u64) -> i32;

    // ---- network ----
    fn net_socket(&self, domain: i32, ty: i32, proto: i32) -> i32;
    fn net_bind(&self, fd: i32, addr: *const c_void, len: u32) -> i32;
    fn net_listen(&self, fd: i32, backlog: i32) -> i32;
    fn net_accept(&self, fd: i32, addr: *mut c_void, len: *mut u32) -> i32;
    fn net_connect(&self, fd: i32, addr: *const c_void, len: u32) -> i32;
    fn net_send(&self, fd: i32, buf: *const u8, len: usize, flags: i32) -> isize;
    fn net_recv(&self, fd: i32, buf: *mut u8, len: usize, flags: i32) -> isize;
    fn net_sendto(&self, fd: i32, buf: *const u8, len: usize, flags: i32, addr: *const c_void, alen: u32) -> isize;
    fn net_recvfrom(&self, fd: i32, buf: *mut u8, len: usize, flags: i32, addr: *mut c_void, alen: *mut u32) -> isize;
    fn net_shutdown(&self, fd: i32, how: i32) -> i32;
    fn net_setsockopt(&self, fd: i32, level: i32, name: i32, val: *const c_void, len: u32) -> i32;
    fn net_getsockopt(&self, fd: i32, level: i32, name: i32, val: *mut c_void, len: *mut u32) -> i32;
    fn net_getsockname(&self, fd: i32, addr: *mut c_void, len: *mut u32) -> i32;
    fn net_getpeername(&self, fd: i32, addr: *mut c_void, len: *mut u32) -> i32;
    fn net_poll(&self, fds: *mut c_void, nfds: u64, timeout: i32) -> i32;
    /// Current host errno / set it.
    fn errno(&self) -> i32;
    fn set_errno(&self, e: i32);

    // ---- math / ctype (libm & locale) ----
    fn math_sin(&self, x: f64) -> f64;
    fn math_cos(&self, x: f64) -> f64;
    fn math_tan(&self, x: f64) -> f64;
    fn math_exp(&self, x: f64) -> f64;
    fn math_log(&self, x: f64) -> f64;
    fn math_log10(&self, x: f64) -> f64;
    fn math_pow(&self, x: f64, y: f64) -> f64;
    fn math_floor(&self, x: f64) -> f64;
    fn math_ceil(&self, x: f64) -> f64;
    fn math_round(&self, x: f64) -> f64;
    fn math_fmod(&self, x: f64, y: f64) -> f64;
    fn math_fabs(&self, x: f64) -> f64;
    fn math_sqrt(&self, x: f64) -> f64;
    fn math_atan2(&self, y: f64, x: f64) -> f64;

    // ---- time ----
    fn time_wall_seconds(&self) -> i64;
    /// gettimeofday -> (sec, usec)
    fn time_gettimeofday(&self) -> (i64, i64);
    /// Broken-down time for Unix time `t`: [sec, min, hour, mday, mon, year-1900,
    /// wday, yday, isdst] (local or UTC).
    fn time_tm(&self, t: i64, utc: bool) -> [i32; 9];
    /// Format Unix time `t` with strftime-like fmt into a C buffer (HostSys
    /// helper for gmtime_r/localtime_r/strftime paths).
    fn time_format(&self, t: i64, fmt: &str, utc: bool) -> String;

    // ---- heap / memory / string primitives ----
    /// Host allocator: malloc / calloc / realloc / free (the same glibc heap
    /// that backs Rust std in the runtime process).
    fn heap_alloc(&self, size: usize) -> *mut u8;
    fn heap_alloc_zeroed(&self, n: usize, size: usize) -> *mut u8;
    fn heap_realloc(&self, p: *mut u8, size: usize) -> *mut u8;
    fn heap_free(&self, p: *mut u8);
    fn heap_usable_size(&self, p: *mut u8) -> usize;
    /// posix_memalign-style aligned allocation: returns the pointer or null.
    fn heap_alloc_aligned(&self, align: usize, size: usize) -> *mut u8;
    fn mem_copy(&self, dst: *mut u8, src: *const u8, n: usize) -> *mut u8;
    fn mem_move(&self, dst: *mut u8, src: *const u8, n: usize) -> *mut u8;
    fn mem_set(&self, dst: *mut u8, c: i32, n: usize) -> *mut u8;
    fn mem_compare(&self, a: *const u8, b: *const u8, n: usize) -> i32;
    fn mem_find(&self, s: *const u8, c: i32, n: usize) -> *mut u8;
    fn cstr_len(&self, s: *const u8) -> usize;
    fn cstr_cmp(&self, a: *const u8, b: *const u8) -> i32;
    fn cstr_ncmp(&self, a: *const u8, b: *const u8, n: usize) -> i32;
    fn cstr_find(&self, s: *const u8, c: i32) -> *mut u8;
    fn cstr_rfind(&self, s: *const u8, c: i32) -> *mut u8;
    fn cstr_dup(&self, s: *const u8) -> *mut u8;
    /// strtol/strtoll: parse with base (0 = auto), write the end pointer into
    /// `end` when non-null.
    fn cstr_to_i64(&self, s: *const u8, end: *mut *mut u8, base: i32) -> i64;
    /// Pointer to the host errno slot (`__errno_location`).
    fn errno_ptr(&self) -> *mut i32;
    /// Raw host syscall (only used by the Linux syscall passthrough shim).
    fn raw_syscall(&self, num: i64, a0: i64, a1: i64, a2: i64, a3: i64, a4: i64, a5: i64) -> i64;

    // ---- dynamic loading (host libc) ----
    fn dlopen_host(&self, filename: *const core::ffi::c_char, flags: i32) -> *mut c_void;
    fn dlsym_host(&self, handle: *mut c_void, symbol: *const core::ffi::c_char) -> *mut c_void;
    fn dlerror_host(&self) -> *const core::ffi::c_char;

    // ---- misc ----
    fn entropy(&self, buf: &mut [u8]) -> i32;
    fn self_exe_path(&self) -> String;
}

static mut HOST: &'static dyn HostSys = &linux::LinuxHostSys;

/// The active host-OS backend.
#[inline]
pub fn host() -> &'static dyn HostSys {
    unsafe { HOST }
}

/// Install a backend (called once at startup on easyos; base-linux keeps the
/// default `LinuxHostSys`).
pub fn install(h: &'static dyn HostSys) {
    unsafe { HOST = h; }
}

/// `fstatat` flags used by callers.
pub const AT_SYMLINK_NOFOLLOW: i32 = 0x100;

// ---- host libc bindings used by the C/C++ shims (single host boundary) ----
pub mod hostlibc {
    use core::ffi::c_void;
    pub type Timespec = [i64; 2];
    extern "C" {
    pub fn malloc(n: usize) -> *mut u8;
    pub fn calloc(n: usize, sz: usize) -> *mut u8;
    pub fn free(p: *mut u8);
    pub fn write(fd: i32, buf: *const u8, len: usize) -> isize;
    pub fn abort() -> !;
    pub fn open(path: *const u8, flags: i32, ...) -> i32;
    pub fn close(fd: i32) -> i32;
    pub fn read(fd: i32, buf: *mut u8, len: usize) -> isize;
    pub fn lseek(fd: i32, off: i64, whence: i32) -> i64;
    pub fn chdir(path: *const u8) -> i32;
    pub fn getcwd(buf: *mut u8, size: usize) -> *mut u8;
    pub fn mkdir(path: *const u8, mode: u32) -> i32;
    pub fn rmdir(path: *const u8) -> i32;
    pub fn unlink(path: *const u8) -> i32;
    pub fn remove(path: *const u8) -> i32;
    pub fn rename(a: *const u8, b: *const u8) -> i32;
    pub fn link(a: *const u8, b: *const u8) -> i32;
    pub fn symlink(a: *const u8, b: *const u8) -> i32;
    pub fn readlink(p: *const u8, buf: *mut u8, n: usize) -> isize;
    pub fn chmod(p: *const u8, mode: u32) -> i32;
    pub fn fchmod(fd: i32, mode: u32) -> i32;
    pub fn fchmodat(dirfd: i32, p: *const u8, mode: u32, flags: i32) -> i32;
    pub fn ftruncate(fd: i32, len: i64) -> i32;
    pub fn truncate(p: *const u8, len: i64) -> i32;
    pub fn utimensat(dirfd: i32, p: *const u8, times: *const c_void, flags: i32) -> i32;
    pub fn openat(dirfd: i32, p: *const u8, flags: i32, ...) -> i32;
    pub fn unlinkat(dirfd: i32, p: *const u8, flags: i32) -> i32;
    pub fn statvfs(p: *const u8, buf: *mut c_void) -> i32;
    pub fn sysconf(name: i32) -> i64;
    pub fn setlocale(cat: i32, loc: *const u8) -> *mut u8;
    pub fn strtod(s: *const u8, end: *mut *mut u8) -> f64;
    pub fn strtof(s: *const u8, end: *mut *mut u8) -> f32;
    pub fn strtold(s: *const u8, end: *mut *mut u8) -> f64;
    pub fn strtol(s: *const u8, end: *mut *mut u8, base: i32) -> i64;
    pub fn strtoul(s: *const u8, end: *mut *mut u8, base: i32) -> u64;
    pub fn strtoll(s: *const u8, end: *mut *mut u8, base: i32) -> i64;
    pub fn strtoull(s: *const u8, end: *mut *mut u8, base: i32) -> u64;
    pub fn wcstod(s: *const i32, end: *mut *mut i32) -> f64;
    pub fn wcstof(s: *const i32, end: *mut *mut i32) -> f32;
    pub fn wcstold(s: *const i32, end: *mut *mut i32) -> f64;
    pub fn wcstol(s: *const i32, end: *mut *mut i32, base: i32) -> i64;
    pub fn wcstoul(s: *const i32, end: *mut *mut i32, base: i32) -> u64;
    pub fn wcstoll(s: *const i32, end: *mut *mut i32, base: i32) -> i64;
    pub fn wcstoull(s: *const i32, end: *mut *mut i32, base: i32) -> u64;
    pub fn wcslen(s: *const i32) -> usize;
    pub fn wmemchr(s: *const i32, c: i32, n: usize) -> *mut i32;
    pub fn wmemcmp(a: *const i32, b: *const i32, n: usize) -> i32;
    pub fn wcscoll(a: *const i32, b: *const i32) -> i32;
    pub fn wcsxfrm(d: *mut i32, s: *const i32, n: usize) -> usize;
    pub fn strcoll(a: *const u8, b: *const u8) -> i32;
    pub fn strxfrm(d: *mut u8, s: *const u8, n: usize) -> usize;
    pub fn strftime(d: *mut u8, max: usize, fmt: *const u8, tm: *const c_void) -> usize;
    pub fn mbrtowc(pwc: *mut i32, s: *const u8, n: usize, ps: *mut c_void) -> usize;
    pub fn mbtowc(pwc: *mut i32, s: *const u8, n: usize) -> i32;
    pub fn mbrlen(s: *const u8, n: usize, ps: *mut c_void) -> usize;
    pub fn mbsrtowcs(dst: *mut i32, src: *mut *const u8, n: usize, ps: *mut c_void) -> usize;
    pub fn wcsrtombs(dst: *mut u8, src: *mut *const i32, n: usize, ps: *mut c_void) -> usize;
    pub fn wcrtomb(s: *mut u8, wc: i32, ps: *mut c_void) -> usize;
    pub fn btowc(c: i32) -> i32;
    pub fn wctob(c: i32) -> i32;
    pub fn __xpg_strerror_r(err: i32, buf: *mut u8, len: usize) -> i32;
    pub fn aligned_alloc(align: usize, size: usize) -> *mut u8;
    pub fn posix_memalign(out: *mut *mut u8, align: usize, size: usize) -> i32;
    pub fn arc4random() -> u32;
    pub fn pthread_self() -> usize;
}
}

// ---- Darwin libc bindings for the extra shims (host boundary: hostsys) ----
pub mod hostlibc2 {
    use core::ffi::c_void;
    extern "C" {
    pub fn malloc(n: usize) -> *mut u8;
    pub fn free(p: *mut u8);
    pub fn write(fd: i32, buf: *const u8, len: usize) -> isize;
    pub fn read(fd: i32, buf: *mut u8, len: usize) -> isize;
    pub fn close(fd: i32) -> i32;
    pub fn dup(fd: i32) -> i32;
    pub fn dup2(old: i32, new: i32) -> i32;
    pub fn pipe(fds: *mut i32) -> i32;
    pub fn fork() -> i32;
    pub fn execvp(file: *const u8, argv: *const *const u8) -> i32;
    pub fn fcntl(fd: i32, cmd: i32, ...) -> i32;
    pub fn ioctl(fd: i32, req: u64, ...) -> i32;
    pub fn getuid() -> u32;
    pub fn geteuid() -> u32;
    pub fn getgid() -> u32;
    pub fn getegid() -> u32;
    pub fn getpid() -> i32;
    pub fn getppid() -> i32;
    pub fn setuid(u: u32) -> i32;
    pub fn setgid(g: u32) -> i32;
    pub fn getpwuid(uid: u32) -> *mut c_void;
    pub fn getpwnam(name: *const u8) -> *mut c_void;
    pub fn getgrnam(name: *const u8) -> *mut c_void;
    pub fn gethostname(name: *mut u8, len: usize) -> i32;
    pub fn setpgid(pid: i32, pgid: i32) -> i32;
    pub fn setsid() -> i32;
    pub fn pause() -> i32;
    pub fn raise(sig: i32) -> i32;
    pub fn uname(buf: *mut u8) -> i32;
    pub fn madvise(addr: *mut c_void, len: usize, advice: i32) -> i32;
    pub fn posix_madvise(addr: *mut c_void, len: usize, advice: i32) -> i32;
    pub fn sigemptyset(set: *mut u8) -> i32;
    pub fn sigaddset(set: *mut u8, sig: i32) -> i32;
    pub fn sigfillset(set: *mut u8) -> i32;
    pub fn setenv(name: *const u8, value: *const u8, overwrite: i32) -> i32;
    pub fn unsetenv(name: *const u8) -> i32;
    pub fn puts(s: *const u8) -> i32;
    pub fn time(t: *mut i64) -> i64;
    pub fn timegm(tm: *mut u8) -> i64;
    pub fn strerror(e: i32) -> *const u8;
    pub fn __errno_location() -> *mut i32;
    pub fn qsort(base: *mut c_void, nmemb: usize, size: usize, cmp: extern "C" fn(*const c_void, *const c_void) -> i32);
    pub fn atoi(s: *const u8) -> i32;
    pub fn strcpy(dst: *mut u8, src: *const u8) -> *mut u8;
    pub fn strspn(s: *const u8, accept: *const u8) -> usize;
    pub fn memmem(haystack: *const u8, hlen: usize, needle: *const u8, nlen: usize) -> *mut u8;
    pub fn dirname(path: *mut u8) -> *mut u8;
    pub fn clearerr(f: *mut u8);
    pub fn feof(f: *mut u8) -> i32;
    pub fn ferror(f: *mut u8) -> i32;
    pub fn fgets(s: *mut u8, n: i32, stream: *mut u8) -> *mut u8;
    pub fn perror(s: *const u8);
    pub fn pathconf(path: *const u8, name: i32) -> i64;
    pub fn writev(fd: i32, iov: *const c_void, iovcnt: i32) -> isize;
    pub fn readv(fd: i32, iov: *mut c_void, iovcnt: i32) -> isize;
    pub fn calloc(n: usize, size: usize) -> *mut u8;
    pub fn lseek(fd: i32, off: i64, whence: i32) -> i64;
    pub fn pread(fd: i32, buf: *mut u8, len: usize, off: i64) -> isize;
    pub fn dirfd(d: *mut c_void) -> i32;
    pub fn faccessat(dirfd: i32, path: *const u8, mode: i32, flags: i32) -> i32;
    pub fn chmod(path: *const u8, mode: u32) -> i32;
    pub fn fchown(fd: i32, uid: u32, gid: u32) -> i32;
    pub fn fsync(fd: i32) -> i32;
    pub fn mkdirat(dfd: i32, path: *const u8, mode: u32) -> i32;
    pub fn fchdir(fd: i32) -> i32;
    pub fn readlinkat(dfd: i32, path: *const u8, buf: *mut u8, sz: usize) -> isize;
    pub fn renameat(od: i32, op: *const u8, nd: i32, np: *const u8) -> i32;
    pub fn readlink(p: *const u8, buf: *mut u8, sz: usize) -> isize;
    pub fn pwrite(fd: i32, buf: *const u8, len: usize, off: i64) -> isize;
    pub fn kill(pid: i32, sig: i32) -> i32;
    pub fn execve(path: *const u8, argv: *const *const u8, envp: *const *const u8) -> i32;
    pub fn getrlimit(res: i32, rl: *mut u8) -> i32;
    pub fn setrlimit(res: i32, rl: *const u8) -> i32;
    pub fn wait4(pid: i32, status: *mut i32, opts: i32, ru: *mut c_void) -> i32;
    pub fn waitid(idtype: i32, id: i32, info: *mut u8, opts: i32) -> i32;
    pub fn getentropy(buf: *mut u8, len: usize) -> i32;
    pub fn strnlen(s: *const u8, n: usize) -> usize;
    pub fn strncasecmp(a: *const u8, b: *const u8, n: usize) -> i32;
    pub fn strncat(d: *mut u8, s: *const u8, n: usize) -> *mut u8;
    pub fn bsearch(key: *const c_void, base: *const c_void, n: usize, size: usize, cmp: extern "C" fn(*const c_void, *const c_void) -> i32) -> *mut c_void;
    pub fn sendfile(out: i32, inp: i32, off: *mut i64, cnt: usize) -> isize;
    pub fn recvmsg(fd: i32, msg: *mut u8, flags: i32) -> isize;
    pub fn sendmsg(fd: i32, msg: *const u8, flags: i32) -> isize;
    pub fn socketpair(domain: i32, ty: i32, proto: i32, sv: *mut i32) -> i32;
    pub fn pthread_sigmask(how: i32, set: *const u8, old: *mut u8) -> i32;
    pub fn mach_absolute_time() -> u64;
    pub fn clock_gettime(clk: i32, ts: *mut u8) -> i32;
    pub fn sysctl(name: *const i32, namelen: u32, oldp: *mut c_void, oldlenp: *mut usize, newp: *const c_void, newlen: usize) -> i32;
    pub fn gai_strerror(e: i32) -> *const u8;
    pub fn cfmakeraw(t: *mut u8);
    pub fn tcgetattr(fd: i32, t: *mut u8) -> i32;
    pub fn tcsetattr(fd: i32, opt: i32, t: *const u8) -> i32;

    pub fn munmap(addr: *mut c_void, len: usize) -> i32;
    pub fn _exit(c: i32) -> !;
    pub fn open(path: *const u8, flags: i32, ...) -> i32;
    pub fn gettid() -> i32;
    pub fn clock() -> i64;
    pub fn freopen(path: *const u8, mode: *const u8, stream: *mut u8) -> *mut u8;
    pub fn getsid(pid: i32) -> i32;
    pub fn if_nametoindex(name: *const u8) -> u32;
    pub fn localeconv() -> *mut u8;
    pub fn mkstemp(t: *mut u8) -> i32;
    pub fn mlock(addr: *mut c_void, len: usize) -> i32;
    pub fn munlock(addr: *mut c_void, len: usize) -> i32;
    pub fn pclose(stream: *mut u8) -> i32;
    pub fn popen(cmd: *const u8, mode: *const u8) -> *mut u8;
    pub fn setvbuf(stream: *mut u8, buf: *mut u8, mode: i32, sz: usize) -> i32;
    pub fn shm_open(name: *const u8, flags: i32, mode: u32) -> i32;
    pub fn shm_unlink(name: *const u8) -> i32;
    pub fn strcoll(a: *const u8, b: *const u8) -> i32;
    pub fn strpbrk(s: *const u8, accept: *const u8) -> *mut u8;
    pub fn system(cmd: *const u8) -> i32;
    pub fn tmpfile() -> *mut u8;
    pub fn getpgid(pid: i32) -> i32;
    pub fn mkfifo(path: *const u8, mode: u32) -> i32;
    pub fn select(nfds: i32, rfds: *mut u8, wfds: *mut u8, efds: *mut u8, tv: *mut u8) -> i32;
    pub fn linkat(od: i32, op: *const u8, nd: i32, np: *const u8, flags: i32) -> i32;
    pub fn pthread_key_delete(key: u32) -> i32;
    pub fn sleep(secs: u32) -> u32;
    pub fn umask(mask: u32) -> u32;
    pub fn flock(fd: i32, op: i32) -> i32;
    pub fn chown(p: *const u8, uid: u32, gid: u32) -> i32;
    pub fn utimes(p: *const u8, times: *const c_void) -> i32;
    pub fn getpgrp() -> i32;
    pub fn getrusage(who: i32, ru: *mut c_void) -> i32;
    pub fn getgrgid_r(gid: u32, grp: *mut c_void, buf: *mut u8, len: usize, res: *mut *mut c_void) -> i32;
    pub fn eventfd(initval: u32, flags: i32) -> i32;
    pub fn pthread_cond_wait(c: *mut c_void, m: *mut c_void) -> i32;
    }

}

// ---- threading/sleep bindings for the concurrency shims ----
pub mod hostlibc3 {
    use core::ffi::c_void;
    extern "C" {
        pub fn write(fd: i32, buf: *const u8, len: usize) -> isize;
        pub fn usleep(usec: u32) -> i32;
        pub fn clock_gettime(clk: i32, ts: *mut c_void) -> i32;
        pub fn pthread_create(t: *mut usize, attr: *const c_void, start: extern "C" fn(*mut c_void) -> *mut c_void, arg: *mut c_void) -> i32;
        pub fn pthread_detach(t: usize) -> i32;
    }
}

// ---- printf/scanf libc bindings (host boundary: hostsys) ----
pub mod hostlibc4 {
    use core::ffi::c_void;
    extern "C" {
        pub fn vswprintf(buf: *mut i32, n: usize, fmt: *const i32, ap: *mut c_void) -> i32;
    pub fn vsnprintf(buf: *mut u8, n: usize, fmt: *const u8, ap: *mut c_void) -> i32;
    pub fn vsscanf(s: *const u8, fmt: *const u8, ap: *mut c_void) -> i32;
    pub fn write(fd: i32, buf: *const u8, len: usize) -> isize;
    pub fn malloc(n: usize) -> *mut u8;
    pub fn free(p: *mut u8);}
}

// ---- minimal heap/console bindings for the ObjC runtime ----
pub mod hostlibc5 {
    extern "C" {
        pub fn calloc(n: usize, sz: usize) -> *mut u8;
        pub fn free(p: *mut u8);
        pub fn write(fd: i32, buf: *const u8, len: usize) -> isize;
        pub fn abort() -> !;
        pub fn mmap(addr: *mut u8, len: usize, prot: i32, flags: i32, fd: i32, off: i64) -> *mut u8;
        pub fn objc_retain(o: *mut u8) -> *mut u8;
        pub fn objc_release(o: *mut u8);
        static environ: *const *const u8;
    }
    pub fn environ_ptr() -> *const *const u8 { unsafe { environ } }
}

// ---- stat/nanosleep bindings for the C shims ----
#[repr(C)]
pub struct LinuxStat {
    pub st_dev: u64, pub st_ino: u64, pub st_nlink: u64, pub st_mode: u32, pub st_uid: u32, pub st_gid: u32,
    pub __pad0: u32, pub st_rdev: u64, pub st_size: i64, pub st_blksize: i64, pub st_blocks: i64,
    pub st_atime: i64, pub st_atime_nsec: i64, pub st_mtime: i64, pub st_mtime_nsec: i64,
    pub st_ctime: i64, pub st_ctime_nsec: i64, pub __unused: [i64; 3],
}
pub mod hostlibc6 {
    use super::LinuxStat;
    extern "C" {
        #[link_name = "stat"] pub fn host_stat(p: *const u8, buf: *mut LinuxStat) -> i32;
        #[link_name = "lstat"] pub fn host_lstat(p: *const u8, buf: *mut LinuxStat) -> i32;
        #[link_name = "fstat"] pub fn host_fstat(fd: i32, buf: *mut LinuxStat) -> i32;
        #[link_name = "fstatat"] pub fn host_fstatat(dfd: i32, p: *const u8, buf: *mut LinuxStat, flags: i32) -> i32;
        pub fn nanosleep(req: *const [i64; 2], rem: *mut [i64; 2]) -> i32;
    }
}


// ---- pthread bindings for the pthread shim (host boundary: hostsys) ----
pub mod hostlibc_pthread {
    use core::ffi::c_void;
    extern "C" {
    pub fn pthread_create(t: *mut usize, attr: *const c_void, start: extern "C" fn(*mut c_void) -> *mut c_void, arg: *mut c_void) -> i32;
    pub fn pthread_join(t: usize, ret: *mut *mut c_void) -> i32;
    pub fn pthread_detach(t: usize) -> i32;
    pub fn pthread_exit(ret: *mut c_void) -> !;
    pub fn pthread_self() -> usize;
    pub fn pthread_mutex_init(m: *mut c_void, attr: *const c_void) -> i32;
    pub fn pthread_mutex_destroy(m: *mut c_void) -> i32;
    pub fn pthread_mutex_lock(m: *mut c_void) -> i32;
    pub fn pthread_mutex_unlock(m: *mut c_void) -> i32;
    pub fn pthread_mutex_trylock(m: *mut c_void) -> i32;
    pub fn pthread_mutexattr_init(a: *mut c_void) -> i32;
    pub fn pthread_mutexattr_destroy(a: *mut c_void) -> i32;
    pub fn pthread_mutexattr_settype(a: *mut c_void, t: i32) -> i32;
    pub fn pthread_cond_init(c: *mut c_void, attr: *const c_void) -> i32;
    pub fn pthread_cond_destroy(c: *mut c_void) -> i32;
    pub fn pthread_cond_wait(c: *mut c_void, m: *mut c_void) -> i32;
    pub fn pthread_cond_timedwait(c: *mut c_void, m: *mut c_void, ts: *const c_void) -> i32;
    pub fn pthread_cond_signal(c: *mut c_void) -> i32;
    pub fn pthread_cond_broadcast(c: *mut c_void) -> i32;
    pub fn pthread_condattr_init(a: *mut c_void) -> i32;
    pub fn pthread_condattr_destroy(a: *mut c_void) -> i32;
    pub fn sem_init(s: *mut c_void, pshared: i32, value: u32) -> i32;
    pub fn sem_destroy(s: *mut c_void) -> i32;
    pub fn sem_wait(s: *mut c_void) -> i32;
    pub fn sem_trywait(s: *mut c_void) -> i32;
    pub fn sem_timedwait(s: *mut c_void, ts: *const c_void) -> i32;
    pub fn sem_post(s: *mut c_void) -> i32;
    pub fn sem_getvalue(s: *mut c_void, v: *mut i32) -> i32;
    pub fn malloc(n: usize) -> *mut u8;
    pub fn free(p: *mut u8);
}
}
