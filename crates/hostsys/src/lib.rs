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
    /// Read a whole file into memory (None on error).
    fn file_read_all(&self, path: &str) -> Option<Vec<u8>>;
    /// Create a unique temporary directory from a template ending in "XXXXXX".
    fn mkdtemp(&self, template: &str) -> Option<String>;
    fn file_opendir(&self, path: &str) -> usize;
    fn file_readdir(&self, dir: usize, out: *mut u8) -> i32;
    fn file_closedir(&self, dir: usize) -> i32;

    // ---- time ----
    /// `clock_gettime(clock, &ts)` -> nanoseconds (0 on error).
    fn clock_now_ns(&self, clock: i32) -> u64;
    fn sleep_us(&self, us: u32);

    // ---- process / thread ----
    fn proc_id(&self) -> i32;
    fn proc_abort(&self) -> !;
    fn isatty(&self, fd: i32) -> i32;
    fn sysconf(&self, name: i64) -> i64;
    fn getenv(&self, name: *const u8) -> *mut u8;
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
