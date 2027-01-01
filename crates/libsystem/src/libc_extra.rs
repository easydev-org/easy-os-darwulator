#![allow(dead_code, improper_ctypes_definitions, clashing_extern_declarations, unused_imports, dangling_pointers_from_locals)]
//! Broader Darwin libc symbols needed by libswiftCore.dylib (stdio, strings,
//! math, pthread/TLS, Mach port stubs, blocks, compiler builtins).

use core::ffi::c_void;
use crate::varargs;

// through host()

#[no_mangle] pub unsafe extern "C" fn _open(path: *const u8, flags: i32, mode: i32) -> i32 {
    let p = crate::tmp_redirect::map_cstr(path);
    if p.is_null() { return -1; }
    let ps = core::ffi::CStr::from_ptr(p as *const i8).to_string_lossy();
    darwulator_hostsys::host().file_open(&ps, crate::cxx_shims::darwin_open_flags(flags), mode as u32)
}
#[no_mangle] pub unsafe extern "C" fn _close(fd: i32) -> i32 { darwulator_hostsys::host().file_close(fd) }
#[no_mangle] pub unsafe extern "C" fn _read(fd: i32, buf: *mut u8, len: usize) -> isize {
    if buf.is_null() || len == 0 { return 0; }
    darwulator_hostsys::host().file_read(fd, core::slice::from_raw_parts_mut(buf, len))
}

// ---- stdio (streams are encoded as their fd: stdout=1, stderr=2, stdin=0) ----

/// stdio streams are represented as encoded fds (`fd as *mut u8`), except that
/// a raw NULL would make `if (!stdin)` true in real binaries (jq checks
/// `!state->current_input`).  Use high sentinel pointer values for the three
/// standard streams and decode them with `dw_file_fd`.
pub const DW_STREAM_STDIN: *mut u8 = 0x7000_0000usize as *mut u8;
pub const DW_STREAM_STDOUT: *mut u8 = 0x7000_0001usize as *mut u8;
pub const DW_STREAM_STDERR: *mut u8 = 0x7000_0002usize as *mut u8;
#[inline] pub fn dw_file_fd(stream: *mut u8) -> i32 {
    let v = stream as usize;
    if v == 0x7000_0000 { 0 } else if v == 0x7000_0001 { 1 } else if v == 0x7000_0002 { 2 } else { v as i32 }
}
/// Per-fd EOF/error flags for our fd-encoded stdio streams (real binaries like
/// jq loop `while (!feof(f) && !ferror(f))`, so these must become true at EOF).
pub static mut STREAM_EOF: [u8; 1024] = [0; 1024];
pub static mut STREAM_ERR: [u8; 1024] = [0; 1024];
#[inline] pub fn dw_stream_eof(fd: i32) -> bool { fd >= 0 && (fd as usize) < 1024 && unsafe { STREAM_EOF[fd as usize] != 0 } }
#[inline] pub fn dw_stream_err(fd: i32) -> bool { fd >= 0 && (fd as usize) < 1024 && unsafe { STREAM_ERR[fd as usize] != 0 } }
#[inline] pub fn dw_stream_set(fd: i32, eof: bool, err: bool) {
    if fd >= 0 && (fd as usize) < 1024 { unsafe { STREAM_EOF[fd as usize] = eof as u8; STREAM_ERR[fd as usize] = err as u8; } }
}
#[inline] pub fn dw_stream_clear(fd: i32) {
    if fd >= 0 && (fd as usize) < 1024 { unsafe { STREAM_EOF[fd as usize] = 0; STREAM_ERR[fd as usize] = 0; } }
}
#[no_mangle] pub static mut __stdoutp: *mut u8 = DW_STREAM_STDOUT;
#[no_mangle] pub static mut __stderrp: *mut u8 = DW_STREAM_STDERR;
#[no_mangle] pub static mut __stdinp: *mut u8 = DW_STREAM_STDIN;

#[no_mangle] pub unsafe extern "C" fn _fwrite(ptr: *const u8, size: usize, nmemb: usize, stream: *mut u8) -> usize {
    let total = size * nmemb;
    if total == 0 { return nmemb; }
    let fd = dw_file_fd(stream);
    let mut off = 0usize;
    while off < total {
        let n = darwulator_hostsys::host().file_write(fd, core::slice::from_raw_parts(ptr.add(off), total - off));
        if n <= 0 { break; }
        off += n as usize;
    }
    if size == 0 { 0 } else { off / size }
}
#[no_mangle] pub unsafe extern "C" fn _fread(ptr: *mut u8, size: usize, nmemb: usize, stream: *mut u8) -> usize {
    let total = size * nmemb;
    if total == 0 { return nmemb; }
    let fd = dw_file_fd(stream);
    let mut off = 0usize;
    let mut last: isize = 0;
    while off < total {
        last = { let h = darwulator_hostsys::host(); h.file_read(fd, core::slice::from_raw_parts_mut(ptr.add(off), total - off)) };
        if last <= 0 { break; }
        off += last as usize;
    }
    if off > 0 { dw_stream_clear(fd); }
    else if last == 0 { dw_stream_set(fd, true, false); }
    else if last < 0 { dw_stream_set(fd, false, true); }
    if size == 0 { 0 } else { off / size }
}
#[no_mangle] pub extern "C" fn _fflush(_stream: *mut u8) -> i32 { 0 }
#[no_mangle] pub extern "C" fn _flockfile(_stream: *mut u8) {}
#[no_mangle] pub extern "C" fn _funlockfile(_stream: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn _fclose(stream: *mut u8) -> i32 {
    let fd = dw_file_fd(stream);
    if fd > 2 { darwulator_hostsys::host().file_close(fd); dw_stream_clear(fd); }
    0
}
#[no_mangle] pub unsafe extern "C" fn _fseek(s: *mut u8, off: i64, whence: i32) -> i32 {
    if darwulator_hostsys::host().file_lseek(dw_file_fd(s), off, whence) < 0 { -1 } else { 0 }
}
#[no_mangle] pub unsafe extern "C" fn _ftell(s: *mut u8) -> i64 { darwulator_hostsys::host().file_lseek(dw_file_fd(s), 0, 1) }
#[no_mangle] pub unsafe extern "C" fn _rewind(s: *mut u8) { darwulator_hostsys::host().file_lseek(dw_file_fd(s), 0, 0); }
#[no_mangle] pub unsafe extern "C" fn _fopen(path: *const u8, mode: *const u8) -> *mut u8 {
    // Dartn mode strings: r/r+ w/w+ a/a+ (with optional b).  Darwin O_* flags:
    // O_WRONLY=1, O_RDWR=2, O_CREAT=0x200, O_TRUNC=0x400, O_APPEND=0x8.
    let mut plus = false;
    let mut i = 0usize;
    while *mode.add(i) != 0 {
        if *mode.add(i) == b'+' { plus = true; }
        i += 1;
    }
    let first = *mode;
    let mut flags: i32 = match first {
        b'w' => 0x2 | 0x200 | 0x400,   // O_RDWR|O_CREAT|O_TRUNC
        b'a' => 0x2 | 0x200 | 0x8,     // O_RDWR|O_CREAT|O_APPEND
        _ => 0,                        // r: O_RDONLY
    };
    if first != b'w' && first != b'a' {
        flags = if plus { 2 } else { 0 };
    }
    let p = crate::tmp_redirect::map_cstr(path);
    if p.is_null() { return core::ptr::null_mut(); }
    let ps = core::ffi::CStr::from_ptr(p as *const i8).to_string_lossy();
    let fd = darwulator_hostsys::host().file_open(&ps, crate::cxx_shims::darwin_open_flags(flags), 0o666);
    if fd < 0 { core::ptr::null_mut() } else { dw_stream_clear(fd); fd as isize as *mut u8 }
}
#[no_mangle] pub unsafe extern "C" fn _fputs(s: *const u8, stream: *mut u8) -> i32 {
    let n = darwulator_hostsys::host().cstr_len(s);
    if darwulator_hostsys::host().file_write(dw_file_fd(stream), core::slice::from_raw_parts(s, n)) == n as isize { 0 } else { -1 }
}
#[no_mangle] pub unsafe extern "C" fn _putc(c: i32, stream: *mut u8) -> i32 {
    let b = c as u8;
    darwulator_hostsys::host().file_write(dw_file_fd(stream), core::slice::from_raw_parts(&b, 1));
    c & 0xff
}
#[no_mangle] pub unsafe extern "C" fn _fprintf(stream: *mut u8, fmt: *const u8, va: *mut c_void) -> i32 { varargs::dw_fprintf_impl(stream, fmt, va) }
// The real variadic entry points are asm trampolines (see symbol_table).
extern "C" {
    pub fn dw_fprintf_tramp();
    pub fn dw_snprintf_tramp();
    pub fn dw_asprintf_tramp();
    pub fn dw_sscanf_tramp();
    pub fn dw_vsnprintf_impl(buf: *mut u8, n: usize, fmt: *const u8, va: *mut c_void) -> i32;
    pub fn dw_vfprintf_impl(stream: *mut u8, fmt: *const u8, va: *mut c_void) -> i32;
}
#[no_mangle] pub extern "C" fn _vfprintf(stream: *mut u8, fmt: *const u8, va: *mut c_void) -> i32 { unsafe { dw_vfprintf_impl(stream, fmt, va) } }
#[no_mangle] pub extern "C" fn _vsnprintf(buf: *mut u8, n: usize, fmt: *const u8, va: *mut c_void) -> i32 { unsafe { dw_vsnprintf_impl(buf, n, fmt, va) } }

// ---- strings ----

#[no_mangle] pub extern "C" fn _memchr(s: *const u8, c: i32, n: usize) -> *mut u8 { darwulator_hostsys::host().mem_find(s, c, n) }
#[no_mangle] pub extern "C" fn _strcmp(a: *const u8, b: *const u8) -> i32 { darwulator_hostsys::host().cstr_cmp(a, b) }
#[no_mangle] pub extern "C" fn _strncmp(a: *const u8, b: *const u8, n: usize) -> i32 { darwulator_hostsys::host().cstr_ncmp(a, b, n) }
#[no_mangle] pub extern "C" fn _strchr(s: *const u8, c: i32) -> *mut u8 { darwulator_hostsys::host().cstr_find(s, c) }
#[no_mangle] pub extern "C" fn _strrchr(s: *const u8, c: i32) -> *mut u8 { darwulator_hostsys::host().cstr_rfind(s, c) }
#[no_mangle] pub extern "C" fn _strdup(s: *const u8) -> *mut u8 { darwulator_hostsys::host().cstr_dup(s) }
#[no_mangle] pub extern "C" fn _strtol(s: *const u8, end: *mut *mut u8, base: i32) -> i64 { darwulator_hostsys::host().cstr_to_i64(s, end, base) }
#[no_mangle] pub extern "C" fn _strtoll(s: *const u8, end: *mut *mut u8, base: i32) -> i64 { darwulator_hostsys::host().cstr_to_i64(s, end, base) }
#[no_mangle] pub extern "C" fn _bzero(dst: *mut u8, n: usize) { darwulator_hostsys::host().mem_set(dst, 0, n); }

// ---- environment / process ----

static mut ARGC: i32 = 0;
static mut ARGV: *mut *mut u8 = core::ptr::null_mut();
pub fn argc() -> i32 { unsafe { ARGC } }
/// Raw argv array pointer (for the executable entry `main(argc, argv, envp)`).
pub fn argv_ptr() -> *mut *mut u8 { unsafe { ARGV } }
// Guest-visible argv for the executable entry point: [binary, args...]
// (the darwulator-rt launcher's own argv[0] is stripped so a guest sees the
// same layout as on macOS: argv[0] is the guest program itself).
static mut GARGC: i32 = 0;
static mut GARGV: *mut *mut u8 = core::ptr::null_mut();
pub fn init_guest_args(args: &[String]) {
    let mut v: Vec<String> = Vec::new();
    if args.len() >= 2 { v.push(args[1].clone()); v.extend_from_slice(&args[2..]); }
    unsafe {
        let n = v.len();
        let a = darwulator_hostsys::host().heap_alloc((n + 1) * core::mem::size_of::<*mut u8>()) as *mut *mut u8;
        for (i, s) in v.iter().enumerate() {
            let mut b = s.as_bytes().to_vec(); b.push(0);
            let p = darwulator_hostsys::host().heap_alloc(b.len());
            core::ptr::copy_nonoverlapping(b.as_ptr(), p, b.len());
            *a.add(i) = p;
        }
        *a.add(n) = core::ptr::null_mut();
        GARGC = n as i32; GARGV = a;
    }
}
pub fn guest_argc() -> i32 { unsafe { GARGC } }
pub fn guest_argv_ptr() -> *mut *mut u8 { unsafe { GARGV } }
/// Raw envp array pointer.
pub fn environ_ptr() -> *mut *mut u8 { unsafe { _environ } }
pub fn argv(i: i32) -> *const u8 {
    unsafe {
        if i < 0 || i >= ARGC { return core::ptr::null(); }
        *ARGV.offset(i as isize) as *const u8
    }
}
#[no_mangle] pub static mut ___progname: *mut u8 = b"darwulator\0".as_ptr() as *mut u8;
#[no_mangle] pub static mut _environ: *mut *mut u8 = core::ptr::null_mut();
#[no_mangle] pub static mut __NSGetArgc: *mut i32 = &raw mut ARGC;
// Darwin binaries (e.g. Rust std::env::args) read argv via _NSGetArgc/Argv;
// those must be the guest's argv (argv[0] = the guest executable itself, no
// darwulator-rt launcher prefix), same as what main(argc, argv, envp) gets.
pub fn nsgetargc() -> *mut i32 { &raw mut GARGC }
pub fn nsgetargv() -> *mut *mut *mut u8 { &raw mut GARGV }
pub fn getenviron() -> *mut *mut *mut u8 { &raw mut _environ }
pub fn getprogname() -> *mut *mut u8 { &raw mut ___progname }
pub fn init_args(args: &[String]) {
    unsafe {
        let n = args.len();
        let v = darwulator_hostsys::host().heap_alloc((n + 1) * core::mem::size_of::<*mut u8>()) as *mut *mut u8;
        for (i, a) in args.iter().enumerate() {
            let mut b = a.as_bytes().to_vec();
            b.push(0);
            let p = darwulator_hostsys::host().heap_alloc(b.len());
            core::ptr::copy_nonoverlapping(b.as_ptr(), p, b.len());
            *v.add(i) = p;
        }
        *v.add(n) = core::ptr::null_mut();
        ARGC = n as i32;
        ARGV = v;
        // Real envp array built from the host environment, so getenv()/posix_spawn
        // /Rust std::env all see PATH, HOME, TMPDIR, ... (Darwin _environ points
        // at this NULL-terminated array).
        let environ = darwulator_hostsys::hostlibc5::environ_ptr();
        let mut cnt = 0usize;
        while !environ.is_null() && !(*environ.add(cnt)).is_null() { cnt += 1; }
        let ev = darwulator_hostsys::host().heap_alloc((cnt + 1) * core::mem::size_of::<*mut u8>()) as *mut *mut u8;
        for i in 0..cnt {
            let src = *environ.add(i);
            let mut l = 0usize; while *src.add(l) != 0 { l += 1; }
            let p = darwulator_hostsys::host().heap_alloc(l + 1);
            core::ptr::copy_nonoverlapping(src, p, l + 1);
            *ev.add(i) = p;
        }
        *ev.add(cnt) = core::ptr::null_mut();
        _environ = ev;
    }
}
#[no_mangle] pub extern "C" fn _getenv(name: *const u8) -> *mut u8 { darwulator_hostsys::host().getenv(name) }
#[no_mangle] pub extern "C" fn _isatty(fd: i32) -> i32 { darwulator_hostsys::host().isatty(fd) }
#[no_mangle] pub extern "C" fn _issetugid() -> i32 { 0 }
#[no_mangle] pub extern "C" fn _arc4random_buf(buf: *mut u8, n: usize) {
    unsafe { for i in 0..n { *buf.add(i) = (i as u8).wrapping_mul(37).wrapping_add(11); } }
}
#[no_mangle] pub extern "C" fn _csops(_pid: i32, _op: i32, _buf: *mut u8, _len: usize) -> i32 { -1 }
#[no_mangle] pub static mut _mach_task_self_: u32 = 0x103;
pub fn mach_task_self_var() -> *mut u32 { &raw mut _mach_task_self_ }
#[no_mangle] pub extern "C" fn _mach_port_deallocate(_task: u32, _name: u32) -> i32 { 0 }
#[no_mangle] pub extern "C" fn _mach_thread_self() -> u32 { 0x203 }
#[no_mangle] pub extern "C" fn _thread_info(_thr: u32, _flavor: i32, _info: *mut u8, _cnt: *mut u32) -> i32 { -1 }
#[no_mangle] pub extern "C" fn _task_threads(_task: u32, _list: *mut *mut u8, _cnt: *mut u32) -> i32 { -1 }
#[no_mangle] pub extern "C" fn _vm_deallocate(_task: u32, _addr: u64, _size: u64) -> i32 { 0 }
#[no_mangle] pub extern "C" fn _thread_resume(_thr: u32) -> i32 { 0 }
#[no_mangle] pub extern "C" fn _thread_suspend(_thr: u32) -> i32 { 0 }
/// Darwin os_unfair_lock: a 32-bit word (0 = unlocked).  Swift Concurrency's
/// actor/executor runtime uses it for its internal lists; with a no-op stub the
/// multi-threaded executor races ("Claimed NULL waitingTask!").  Implement it
/// as a real atomic spin lock (xchg/CAS on the word itself, like Darwin's
/// lock/unlock semantics: lock sets it nonzero, unlock stores 0).
#[no_mangle] pub unsafe extern "C" fn _os_unfair_lock_lock(l: *mut u32) {
    if l.is_null() { return; }
    let mut spins = 0u32;
    loop {
        if core::sync::atomic::AtomicU32::from_ptr(l).compare_exchange(0, 1, core::sync::atomic::Ordering::Acquire, core::sync::atomic::Ordering::Relaxed).is_ok() { return; }
        spins += 1;
        if spins > 64 {
            core::hint::spin_loop();
            if spins > 100000 { darwulator_hostsys::host().thread_yield(); spins = 0; }
        }
    }
}
#[no_mangle] pub unsafe extern "C" fn _os_unfair_lock_trylock(l: *mut u32) -> i32 {
    if l.is_null() { return 0; }
    if core::sync::atomic::AtomicU32::from_ptr(l).compare_exchange(0, 1, core::sync::atomic::Ordering::Acquire, core::sync::atomic::Ordering::Relaxed).is_ok() { 1 } else { 0 }
}
#[no_mangle] pub unsafe extern "C" fn _os_unfair_lock_unlock(l: *mut u32) {
    if l.is_null() { return; }
    core::sync::atomic::AtomicU32::from_ptr(l).store(0, core::sync::atomic::Ordering::Release);
}
#[no_mangle] pub unsafe extern "C" fn _os_unfair_lock_assert_owner(_l: *const u32) {}
#[no_mangle] pub unsafe extern "C" fn _os_unfair_lock_assert_not_owner(_l: *const u32) {}
#[no_mangle] pub extern "C" fn _os_log_create(_sub: *const u8, _cat: *const u8) -> *mut u8 { core::ptr::null_mut() }
#[no_mangle] pub extern "C" fn _os_signpost_enabled(_log: *mut u8) -> u8 { 0 }
#[no_mangle] pub extern "C" fn _os_signpost_id_generate(_log: *mut u8) -> u64 { 0 }

#[no_mangle] pub extern "C" fn _asl_log() -> i32 { 0 }
#[no_mangle] pub extern "C" fn _backtrace(_buf: *mut *mut u8, _n: i32) -> i32 { 0 }

// ---- errors / signals / spawn ----

#[no_mangle] pub extern "C" fn ___error() -> *mut i32 { darwulator_hostsys::host().errno_ptr() }
// ---- signal handling (Darwin struct sigaction <-> host sigaction) --------
// Darwin struct sigaction (x86_64): { void* handler; uint32 mask; int flags; }
//   (union __sigaction_u is 8 bytes, sigset_t is 4 bytes, int is 4 → 16 bytes)
// Linux struct sigaction (x86_64): { void* handler; unsigned long flags;
//   void (*restorer)(void); sigset_t mask; } (32 bytes)
// SA_SIGINFO handler signature differs too: Darwin passes siginfo* with a
// different layout, but Go's handler only inspects the signal number via the
// sigcontext/tls, so we pass a zeroed 128-byte siginfo and the ucontext.

#[repr(C)]
#[derive(Clone, Copy)]
struct DarwinSigaction {
    handler: usize,
    mask: u32,
    flags: i32,
}
/// glibc x86_64 `struct sigaction` is 152 bytes:
///   handler (8), mask (__sigset_t = 128), flags (4), pad (4), restorer (8).
/// The previous 32-byte version let glibc overwrite the caller's stack.
#[repr(C)]
struct LinuxSigaction {
    handler: usize,
    mask: [u64; 16],
    flags: i32,
    _pad: i32,
    restorer: usize,
}
const SA_ONSTACK_D: i32 = 0x0001;
const SA_RESTART_D: i32 = 0x0002;
const SA_RESETHAND_D: i32 = 0x0004;
const SA_NODEFER_D: i32 = 0x0010;
const SA_SIGINFO_D: i32 = 0x0040;
const SA_RESTART_L: u64 = 0x1000_0000;
const SA_ONSTACK_L: u64 = 0x0800_0000;
const SA_NODEFER_L: u64 = 0x4000_0000;
const SA_RESETHAND_L: u64 = 0x8000_0000;
const SA_SIGINFO_L: u64 = 0x0000_0004;

/// Darwin signal numbers differ from Linux ones (SIGBUS 10/7, SIGURG 16/23,
/// SIGSTOP 17/19, SIGTSTP 18/20, SIGCONT 19/18, SIGCHLD 20/17, SIGIO 23/29,
/// SIGSYS 12/31, SIGUSR1 30/10, SIGUSR2 31/12, ...).  Translate both ways.
pub fn dw_d2l_sig(s: i32) -> i32 {
    match s {
        1 => 1, 2 => 2, 3 => 3, 4 => 4, 5 => 5, 6 => 6,
        7 => 10,  // SIGEMT -> SIGUSR1 (Linux has no SIGEMT)
        8 => 8, 9 => 9,
        10 => 7,  // SIGBUS
        11 => 11, // SIGSEGV
        12 => 31, // SIGSYS
        13 => 13, 14 => 14, 15 => 15,
        16 => 23, // SIGURG
        17 => 19, // SIGSTOP
        18 => 20, // SIGTSTP
        19 => 18, // SIGCONT
        20 => 17, // SIGCHLD
        21 => 21, 22 => 22,
        23 => 29, // SIGIO
        24 => 24, 25 => 25, 26 => 26, 27 => 27, 28 => 28,
        29 => 12, // SIGINFO -> SIGUSR2
        30 => 10, // SIGUSR1
        31 => 12, // SIGUSR2
        other => other,
    }
}
pub fn dw_l2d_sig(s: i32) -> i32 {
    match s {
        7 => 10, 10 => 30, 12 => 31, 17 => 20, 18 => 19, 19 => 17, 20 => 18,
        23 => 16, 29 => 23, 31 => 12, 30 => 29, 10 => 7, other => other,
    }
}
/// Per-Linux-signal user handler + flags, so the C trampoline can translate
/// the Linux signal number back to the Darwin number before calling the
/// guest's handler (Go and normal C code expect Darwin numbers: SIGUSR1=30).
static mut SIG_USER: [usize; 64] = [0; 64];
static mut SIG_USER_FLAGS: [i32; 64] = [0; 64];

fn dw_sig_dispatch(lsig: i32, info: *mut u8, uc: *mut u8) {
    let idx = lsig as usize;
    if idx >= 64 { return; }
    let h = unsafe { SIG_USER[idx] };
    let flags = unsafe { SIG_USER_FLAGS[idx] };
    if h == 0 { return; }
    let dsig = dw_l2d_sig(lsig);
    if flags & SA_SIGINFO_D != 0 {
        let f: extern "C" fn(i32, *mut u8, *mut u8) = unsafe { core::mem::transmute(h) };
        f(dsig, info, uc);
    } else {
        let f: extern "C" fn(i32) = unsafe { core::mem::transmute(h) };
        f(dsig);
    }
}
macro_rules! sig_tramp {
    ($name:ident, $lsig:expr) => {
        extern "C" fn $name(_sig: i32, info: *mut u8, uc: *mut u8) { dw_sig_dispatch($lsig, info, uc) }
    };
}
sig_tramp!(tramp_1, 1); sig_tramp!(tramp_2, 2); sig_tramp!(tramp_3, 3); sig_tramp!(tramp_4, 4);
sig_tramp!(tramp_5, 5); sig_tramp!(tramp_6, 6); sig_tramp!(tramp_7, 7); sig_tramp!(tramp_8, 8);
sig_tramp!(tramp_9, 9); sig_tramp!(tramp_10, 10); sig_tramp!(tramp_11, 11); sig_tramp!(tramp_12, 12);
sig_tramp!(tramp_13, 13); sig_tramp!(tramp_14, 14); sig_tramp!(tramp_15, 15); sig_tramp!(tramp_16, 16);
sig_tramp!(tramp_17, 17); sig_tramp!(tramp_18, 18); sig_tramp!(tramp_19, 19); sig_tramp!(tramp_20, 20);
sig_tramp!(tramp_21, 21); sig_tramp!(tramp_22, 22); sig_tramp!(tramp_23, 23); sig_tramp!(tramp_24, 24);
sig_tramp!(tramp_25, 25); sig_tramp!(tramp_26, 26); sig_tramp!(tramp_27, 27); sig_tramp!(tramp_28, 28);
sig_tramp!(tramp_29, 29); sig_tramp!(tramp_30, 30); sig_tramp!(tramp_31, 31); sig_tramp!(tramp_32, 32);
fn sig_tramp_for(lsig: i32) -> usize {
    match lsig {
        1 => tramp_1 as usize, 2 => tramp_2 as usize, 3 => tramp_3 as usize, 4 => tramp_4 as usize,
        5 => tramp_5 as usize, 6 => tramp_6 as usize, 7 => tramp_7 as usize, 8 => tramp_8 as usize,
        9 => tramp_9 as usize, 10 => tramp_10 as usize, 11 => tramp_11 as usize, 12 => tramp_12 as usize,
        13 => tramp_13 as usize, 14 => tramp_14 as usize, 15 => tramp_15 as usize, 16 => tramp_16 as usize,
        17 => tramp_17 as usize, 18 => tramp_18 as usize, 19 => tramp_19 as usize, 20 => tramp_20 as usize,
        21 => tramp_21 as usize, 22 => tramp_22 as usize, 23 => tramp_23 as usize, 24 => tramp_24 as usize,
        25 => tramp_25 as usize, 26 => tramp_26 as usize, 27 => tramp_27 as usize, 28 => tramp_28 as usize,
        29 => tramp_29 as usize, 30 => tramp_30 as usize, 31 => tramp_31 as usize, 32 => tramp_32 as usize,
        _ => 0,
    }
}

#[no_mangle] pub unsafe extern "C" fn _sigaction(sig: i32, act: *const u8, old: *mut u8) -> i32 {
    let mut lact: LinuxSigaction = core::mem::zeroed();
    let mut lactp: *const u8 = core::ptr::null();
    let lsig_pre = dw_d2l_sig(sig);
    if !act.is_null() {
        let d = *(act as *const DarwinSigaction);
        // User handlers are invoked through a trampoline that translates the
        // Linux signal number back to Darwin numbering.  SIG_DFL(0) and
        // SIG_IGN(1) pass through directly.
        let is_special = d.handler <= 1;
        if !is_special && lsig_pre >= 0 && lsig_pre < 33 {
            SIG_USER[lsig_pre as usize] = d.handler;
            SIG_USER_FLAGS[lsig_pre as usize] = d.flags;
            lact.handler = sig_tramp_for(lsig_pre);
        } else {
            if lsig_pre >= 0 && lsig_pre < 64 { SIG_USER[lsig_pre as usize] = 0; }
            lact.handler = d.handler;
        }
        let mut lf = 0u64;
        if d.flags & SA_ONSTACK_D != 0 { lf |= SA_ONSTACK_L; }
        if d.flags & SA_RESTART_D != 0 { lf |= SA_RESTART_L; }
        if d.flags & SA_RESETHAND_D != 0 { lf |= SA_RESETHAND_L; }
        if d.flags & SA_NODEFER_D != 0 { lf |= SA_NODEFER_L; }
        if d.flags & SA_SIGINFO_D != 0 { lf |= SA_SIGINFO_L; }
        // glibc fills in its own SA_RESTORER/restorer when they are zero.
        lact.flags = lf as i32;
        lact.restorer = 0;
        for sig in 1..32 {
            if d.mask & (1u32 << (sig - 1)) != 0 {
                lact.mask[((sig - 1) / 64) as usize] |= 1u64 << ((sig - 1) % 64);
            }
        }
        lactp = &lact as *const LinuxSigaction as *const u8;
    }
    let mut lold: LinuxSigaction = core::mem::zeroed();
    let oldp: *mut u8 = if old.is_null() { core::ptr::null_mut() } else { &mut lold as *mut LinuxSigaction as *mut u8 };
    let lsig = dw_d2l_sig(sig);
    let h = darwulator_hostsys::host();
    let rc = if act.is_null() {
        // query only
        h.signal_query(lsig, oldp)
    } else {
        let mut mask_arr = [0u64; 16];
        for i in 0..16 { mask_arr[i] = lact.mask[i]; }
        let r = h.signal_install(lsig, lact.handler, lact.flags, mask_arr);
        if r == 0 && !old.is_null() { let _ = h.signal_query(lsig, oldp); }
        r
    };
    if rc != 0 { return rc; }
    // read back the old action into lold (needed for old != NULL translation)
    if !old.is_null() {
        let mut raw = [0u64; 16];
        let rawp = raw.as_mut_ptr() as *mut u8;
        let _ = h.signal_query(lsig, rawp);
        for i in 0..16 { lold.mask[i] = raw[i]; }
        lold.handler = *(rawp as *const usize);
        lold.flags = *((rawp as *const u8).add(8 + 128) as *const i32);
    }
    if !old.is_null() {
        let mut d = DarwinSigaction { handler: lold.handler, mask: 0, flags: 0 };
        for sig in 1..32 {
            if lold.mask[((sig - 1) / 64) as usize] & (1u64 << ((sig - 1) % 64)) != 0 { d.mask |= 1u32 << (sig - 1); }
        }
        let lf = lold.flags as u64;
        if lf & SA_ONSTACK_L != 0 { d.flags |= SA_ONSTACK_D; }
        if lf & SA_RESTART_L != 0 { d.flags |= SA_RESTART_D; }
        if lf & SA_RESETHAND_L != 0 { d.flags |= SA_RESETHAND_D; }
        if lf & SA_NODEFER_L != 0 { d.flags |= SA_NODEFER_D; }
        if lf & SA_SIGINFO_L != 0 { d.flags |= SA_SIGINFO_D; }
        *(old as *mut DarwinSigaction) = d;
    }
    0
}
#[no_mangle] pub unsafe extern "C" fn _signal(sig: i32, h: usize) -> usize {
    let d = DarwinSigaction { handler: h, mask: 0, flags: SA_RESTART_D };
    let mut old: DarwinSigaction = core::mem::zeroed();
    if _sigaction(sig, &d as *const DarwinSigaction as *const u8, &mut old as *mut DarwinSigaction as *mut u8) != 0 { return usize::MAX; }
    old.handler
}
/// Darwin stack_t: { void* ss_sp; size_t ss_size; int ss_flags; } (24 bytes)
/// Linux stack_t: { void* ss_sp; int ss_flags; size_t ss_size; }
#[no_mangle] pub unsafe extern "C" fn _sigaltstack(ss: *const u8, old: *mut u8) -> i32 {
    #[repr(C)] #[derive(Clone, Copy)] struct DarwinStack { sp: usize, size: usize, flags: i32 }
    #[repr(C)] struct LinuxStack { sp: usize, flags: i32, size: usize }
    let mut lss: LinuxStack = core::mem::zeroed();
    let lssp: *const u8 = if ss.is_null() { core::ptr::null() } else {
        let d = *(ss as *const DarwinStack);
        lss.sp = d.sp; lss.size = d.size; lss.flags = d.flags;
        &lss as *const LinuxStack as *const u8
    };
    let mut lold: LinuxStack = core::mem::zeroed();
    let oldp: *mut u8 = if old.is_null() { core::ptr::null_mut() } else { &mut lold as *mut LinuxStack as *mut u8 };
    let rc = darwulator_hostsys::host().signal_altstack(lssp, oldp);
    if rc != 0 { return rc; }
    if !old.is_null() {
        *(old as *mut DarwinStack) = DarwinStack { sp: lold.sp, size: lold.size, flags: lold.flags };
    }
    0
}
/// Real waitpid: posix_spawn (just, hyperfine, ...) waits for its child.
#[no_mangle] pub unsafe extern "C" fn _waitpid(pid: i32, status: *mut i32, opts: i32) -> i32 {
    darwulator_hostsys::host().proc_wait(pid, status, opts)
}
// _posix_spawn is implemented in libc_extra2 (real fork/exec).
#[no_mangle] pub extern "C" fn ___stack_chk_fail() -> ! { darwulator_hostsys::host().proc_abort() }
#[no_mangle] pub static mut ___stack_chk_guard: u64 = 0x595e9fbd94fda701;

// ---- dl ----


// ---- pthread TLS (per-host-thread) ----

const MAX_KEYS: usize = 512;
thread_local! {
    static KEY_VALS: core::cell::RefCell<[usize; MAX_KEYS]> = const { core::cell::RefCell::new([0; MAX_KEYS]) };
}
#[no_mangle] pub extern "C" fn _pthread_self() -> usize { darwulator_hostsys::host().thread_self() }
#[no_mangle] pub extern "C" fn _pthread_getspecific(key: u32) -> usize {
    if (key as usize) < MAX_KEYS {
        KEY_VALS.with(|k| k.borrow()[key as usize])
    } else { 0 }
}
#[no_mangle] pub extern "C" fn _pthread_setspecific(key: u32, v: usize) -> i32 {
    if (key as usize) < MAX_KEYS {
        KEY_VALS.with(|k| { k.borrow_mut()[key as usize] = v; });
        0
    } else { -1 }
}
#[no_mangle] pub extern "C" fn _pthread_key_init_np(_key: u32, _destructor: usize) -> i32 { 0 }
#[no_mangle] pub extern "C" fn _pthread_get_stackaddr_np(_p: usize) -> *mut u8 {
    let x = 0u64; &x as *const u64 as *mut u8
}
#[no_mangle] pub extern "C" fn _pthread_get_stacksize_np(_p: usize) -> usize { 8 << 20 }

// ---- math (host libm via HostSys math_* operations) ----

macro_rules! math1 { ($name:ident, $meth:ident, $t:ty) => {
    #[no_mangle] pub extern "C" fn $name(x: $t) -> $t { darwulator_hostsys::host().$meth(x as f64) as $t }
}; }
macro_rules! math2 { ($name:ident, $meth:ident, $t:ty) => {
    #[no_mangle] pub extern "C" fn $name(x: $t, y: $t) -> $t { darwulator_hostsys::host().$meth(x as f64, y as f64) as $t }
}; }
math1!(_sin, math_sin, f64); math1!(_sinf, math_sin, f32); math1!(_sinl, math_sin, f64);
math1!(_cos, math_cos, f64); math1!(_cosf, math_cos, f32); math1!(_cosl, math_cos, f64);
math1!(_exp, math_exp, f64); math1!(_expf, math_exp, f32); math1!(_expl, math_exp, f64);
math1!(_log, math_log, f64); math1!(_logf, math_log, f32); math1!(_logl, math_log, f64);
math1!(_log10, math_log10, f64); math1!(_log10f, math_log10, f32); math1!(_log10l, math_log10, f64);
math1!(_ceill, math_ceil, f64); math1!(_floorl, math_floor, f64);
math1!(_fabs, math_fabs, f64); math1!(_fabsf, math_fabs, f32);
math1!(_floor, math_floor, f64); math1!(_floorf, math_floor, f32);
math1!(_ceil, math_ceil, f64); math1!(_ceilf, math_ceil, f32);
math1!(_round, math_round, f64);
math1!(_sqrt, math_sqrt, f64); math1!(_sqrtf, math_sqrt, f32);
math2!(_fmod, math_fmod, f64); math2!(_fmodf, math_fmod, f32); math2!(_fmodl, math_fmod, f64);
math2!(_atan2, math_atan2, f64);
#[no_mangle] pub extern "C" fn _pow(x: f64, y: f64) -> f64 { darwulator_hostsys::host().math_pow(x, y) }
#[no_mangle] pub extern "C" fn _powf(x: f32, y: f32) -> f32 { darwulator_hostsys::host().math_pow(x as f64, y as f64) as f32 }
#[no_mangle] pub extern "C" fn _tan(x: f64) -> f64 { darwulator_hostsys::host().math_tan(x) }
#[no_mangle] pub extern "C" fn _tanf(x: f32) -> f32 { darwulator_hostsys::host().math_tan(x as f64) as f32 }
#[no_mangle] pub extern "C" fn _exp2(x: f64) -> f64 { (darwulator_hostsys::host().math_exp(x * core::f64::consts::LN_2)) }
#[no_mangle] pub extern "C" fn _exp2f(x: f32) -> f32 { (darwulator_hostsys::host().math_exp((x * core::f32::consts::LN_2) as f64)) as f32 }
#[no_mangle] pub extern "C" fn _exp2l(x: f64) -> f64 { _exp2(x) }
#[no_mangle] pub extern "C" fn _log2(x: f64) -> f64 { darwulator_hostsys::host().math_log(x) / core::f64::consts::LN_2 }
#[no_mangle] pub extern "C" fn _log2f(x: f32) -> f32 { (darwulator_hostsys::host().math_log(x as f64) / core::f64::consts::LN_2) as f32 }
#[no_mangle] pub extern "C" fn _log2l(x: f64) -> f64 { _log2(x) }
#[no_mangle] pub extern "C" fn _fma(x: f64, y: f64, z: f64) -> f64 { x.mul_add(y, z) }
#[no_mangle] pub extern "C" fn _fmaf(x: f32, y: f32, z: f32) -> f32 { x.mul_add(y, z) }
#[no_mangle] pub extern "C" fn _fmal(x: f64, y: f64, z: f64) -> f64 { x.mul_add(y, z) }
#[no_mangle] pub extern "C" fn _truncl(x: f64) -> f64 { x.trunc() }
#[no_mangle] pub extern "C" fn _roundl(x: f64) -> f64 { x.round() }
#[no_mangle] pub extern "C" fn _nearbyintl(x: f64) -> f64 { x.round_ties_even() }
#[no_mangle] pub extern "C" fn _rintl(x: f64) -> f64 { x.round_ties_even() }
#[no_mangle] pub extern "C" fn _remainder(x: f64, y: f64) -> f64 { x % y }
#[no_mangle] pub extern "C" fn _remainderf(x: f32, y: f32) -> f32 { x % y }
#[no_mangle] pub extern "C" fn _remainderl(x: f64, y: f64) -> f64 { x % y }

// ---- blocks ----

#[repr(C)]
pub struct BlockHeader {
    isa: *const u8,
    flags: i32,
    reserved: i32,
    invoke: usize,
    descriptor: *const u8,
}

const BLOCK_NEEDS_FREE: i32 = 1 << 24;
const BLOCK_HAS_COPY_DISPOSE: i32 = 1 << 25;
const BLOCK_IS_GLOBAL: i32 = 1 << 28;

#[inline]
unsafe fn block_is_heap(b: *const BlockHeader) -> bool {
    ((*b).flags & BLOCK_NEEDS_FREE) != 0
}

#[no_mangle] pub unsafe extern "C" fn __Block_object_assign(dest: *mut *mut u8, obj: *mut u8, flags: i32) {
    if dest.is_null() { return; }
    let is_byref = (flags & 8) != 0;
    let is_obj = (flags & 3) != 0 || (flags & 16) != 0;
    let is_block = (flags & 7) == 7 || (flags & 32) != 0;
    let _ = is_byref;
    if !obj.is_null() && (is_obj || is_block) {
        // objc_retain is a no-op for non-ObjC pointers in our runtime.
        darwulator_hostsys::hostlibc5::objc_retain(obj);
    }
    *dest = obj;
}
#[no_mangle] pub unsafe extern "C" fn __Block_object_dispose(obj: *mut u8, flags: i32) {
    let is_obj = (flags & 3) != 0 || (flags & 16) != 0;
    let is_block = (flags & 7) == 7 || (flags & 32) != 0;
    if !obj.is_null() && (is_obj || is_block) {
        darwulator_hostsys::hostlibc5::objc_release(obj);
    }
}

#[no_mangle] pub unsafe extern "C" fn __Block_copy(block: *mut BlockHeader) -> *mut BlockHeader {
    if block.is_null() { return block; }
    let flags = (*block).flags;
    if flags & BLOCK_IS_GLOBAL != 0 { return block; }
    if block_is_heap(block) {
        // Heap block: retain (refcount lives just before the block header).
        let p = (block as *mut u8).sub(16) as *mut u64;
        *p += 1;
        return block;
    }
    // Stack (or unmarked) block: heap-copy it.
    let desc = (*block).descriptor as *const u64;
    let size = if desc.is_null() { 32 } else { (*desc.add(1)) as usize };
    let size = size.max(32);
    let p = darwulator_hostsys::host().heap_alloc(size + 16);
    if p.is_null() { return block; }
    *(p as *mut u64) = 1;
    let obj = p.add(16) as *mut BlockHeader;
    core::ptr::copy_nonoverlapping(block as *const u8, obj as *mut u8, size);
    (*obj).isa = &raw const __NSConcreteMallocBlock as *const u8;
    (*obj).flags = (flags & !0x1) | BLOCK_NEEDS_FREE;
    // Descriptor copy helper: copy(dst, src)
    if flags & BLOCK_HAS_COPY_DISPOSE != 0 && !desc.is_null() {
        let copy_fn = *desc.add(2);
        if copy_fn != 0 {
            let f: extern "C" fn(*mut u8, *const u8) = core::mem::transmute(copy_fn);
            f(obj as *mut u8, block as *const u8);
        }
    }
    obj
}

#[no_mangle] pub unsafe extern "C" fn __Block_release(block: *mut BlockHeader) {
    if block.is_null() { return; }
    if !block_is_heap(block) { return; }
    let p = (block as *mut u8).sub(16);
    let rc = p as *mut u64;
    if *rc > 1 { *rc -= 1; return; }
    let flags = (*block).flags;
    let desc = (*block).descriptor as *const u64;
    if flags & BLOCK_HAS_COPY_DISPOSE != 0 && !desc.is_null() {
        let dispose_fn = *desc.add(3);
        if dispose_fn != 0 {
            let f: extern "C" fn(*const u8) = core::mem::transmute(dispose_fn);
            f(block as *const u8);
        }
    }
    darwulator_hostsys::host().heap_free(p);
}

// Block isa symbols (clang emits references to __NSConcreteStackBlock /
// __NSConcreteGlobalBlock for blocks created on the stack/globally). The
// isa pointer is only compared for equality / used as a flag by __Block_copy.
#[no_mangle] pub static mut __NSConcreteStackBlock: [u8; 32] = [0; 32];
#[no_mangle] pub static mut __NSConcreteGlobalBlock: [u8; 32] = [0; 32];
#[no_mangle] pub static mut __NSConcreteMallocBlock: [u8; 32] = [0; 32];
#[no_mangle] pub extern "C" fn _NSConcreteStackBlock() -> *const u8 { &raw const __NSConcreteStackBlock as *const u8 }
#[no_mangle] pub extern "C" fn _NSConcreteGlobalBlock() -> *const u8 { &raw const __NSConcreteGlobalBlock as *const u8 }

// ---- compiler builtins / C++ glue ----

#[no_mangle] pub extern "C" fn ___udivti3(a: u128, b: u128) -> u128 { a / b }
#[no_mangle] pub extern "C" fn ___umodti3(a: u128, b: u128) -> u128 { a % b }
#[no_mangle] pub extern "C" fn ___divti3(a: i128, b: i128) -> i128 { a / b }
#[no_mangle] pub extern "C" fn ___modti3(a: i128, b: i128) -> i128 { a % b }
#[no_mangle] pub extern "C" fn ___cxa_guard_acquire(_g: *mut u8) -> i32 { 1 }
#[no_mangle] pub extern "C" fn ___cxa_guard_release(_g: *mut u8) {}
#[no_mangle] pub extern "C" fn ___cxa_demangle(_s: *const u8, _buf: *mut u8, _n: *mut usize, _st: *mut i32) -> *mut u8 { core::ptr::null_mut() }
#[no_mangle] pub extern "C" fn __Znwm(n: usize) -> *mut u8 { darwulator_hostsys::host().heap_alloc(n) }
#[no_mangle] pub extern "C" fn __Znam(n: usize) -> *mut u8 { darwulator_hostsys::host().heap_alloc(n) }
#[no_mangle] pub extern "C" fn __ZdlPvm(p: *mut u8, _n: usize) { darwulator_hostsys::host().heap_free(p) }
#[no_mangle] pub extern "C" fn __ZdlPv(p: *mut u8) { darwulator_hostsys::host().heap_free(p) }
#[no_mangle] pub extern "C" fn __ZdaPv(p: *mut u8) { darwulator_hostsys::host().heap_free(p) }

// C++ std::string ABI v1 layout (libc++): { long cap_and_flags, long size, char* data }
// with short-string flag bit in first byte >= 0x80. These shims back the few
// libswiftCore runtime uses (crash reporting, demangling).
#[no_mangle] pub unsafe extern "C" fn _ZNSt3__112basic_stringIcNS_11char_traitsIcEENS_9allocatorIcEEE6appendEPKc(s: *mut [u64; 3], c: *const u8) -> *mut [u64; 3] {
    let len = darwulator_hostsys::host().cstr_len(c);
    cpp_string_append(s, c, len);
    s
}
#[no_mangle] pub unsafe extern "C" fn _ZNSt3__112basic_stringIcNS_11char_traitsIcEENS_9allocatorIcEEE6appendEPKcm(s: *mut [u64; 3], c: *const u8, n: usize) -> *mut [u64; 3] {
    cpp_string_append(s, c, n);
    s
}
#[no_mangle] pub unsafe extern "C" fn _ZNSt3__112basic_stringIcNS_11char_traitsIcEENS_9allocatorIcEEE9push_backEc(s: *mut [u64; 3], c: u8) -> *mut [u64; 3] {
    let b = [c];
    cpp_string_append(s, b.as_ptr(), 1);
    s
}
unsafe fn cpp_string_append(s: *mut [u64; 3], src: *const u8, n: usize) {
    let st = &mut *s;
    let (is_long, cap, size, data) = cpp_string_parts(st);
    if size + n + 1 <= cap && data != core::ptr::null_mut() {
        darwulator_hostsys::host().mem_copy(data.add(size), src, n);
        *(data.add(size + n)) = 0;
        if is_long { st[1] = (size + n) as u64; } else { st[0] = ((size + n) << 1) as u64; }
    } else {
        let ncap = ((size + n + 1) * 2).max(32);
        let nd = darwulator_hostsys::host().heap_alloc(ncap);
        if !data.is_null() { darwulator_hostsys::host().mem_copy(nd, data, size); }
        darwulator_hostsys::host().mem_copy(nd.add(size), src, n);
        *(nd.add(size + n)) = 0;
        *st = [((ncap as u64) | 1) << 1 | 1, (size + n) as u64, nd as u64];
        let _ = is_long;
    }
}
unsafe fn cpp_string_parts(st: &[u64; 3]) -> (bool, usize, usize, *mut u8) {
    let b0 = *(st.as_ptr() as *const u8);
    if b0 & 1 != 0 {
        (true, (st[0] >> 1) as usize, st[1] as usize, st[2] as *mut u8)
    } else {
        let cap = (b0 >> 1) as usize;
        let size = (b0 >> 1) as usize;
        let data = (st.as_ptr() as *mut u8).add(1);
        (false, cap, size, data)
    }
}

// ---- test helpers ----

#[no_mangle] pub extern "C" fn dw_rt_malloc_size(p: *mut u8) -> usize { unsafe { libc_malloc_usable(p) } }
unsafe fn libc_malloc_usable(p: *mut u8) -> usize { if p.is_null() { 0 } else { darwulator_hostsys::host().heap_usable_size(p) } }

/// Darwin `_RuneLocale` layout (x86_64): 8 magic + 32 encoding + 8 sgetrune +
/// 8 sputrune + 4 invalid_rune = 60 bytes, then `__runetype[256]` (u32),
/// `__maplower[256]`, `__mapupper[256]`.  Real binaries (jq) read the
/// runetype table directly for the ctype() fast path, so a zero table breaks
/// option/lexer classification.  Build the ASCII entries at compile time.
const _CTYPE_A: u32 = 0x100; const _CTYPE_C: u32 = 0x200; const _CTYPE_D: u32 = 0x400;
const _CTYPE_G: u32 = 0x800; const _CTYPE_L: u32 = 0x1000; const _CTYPE_P: u32 = 0x2000;
const _CTYPE_S: u32 = 0x4000; const _CTYPE_U: u32 = 0x8000; const _CTYPE_X: u32 = 0x10000;
const _CTYPE_B: u32 = 0x20000; const _CTYPE_R: u32 = 0x40000;

const fn build_rune_locale() -> [u8; 3132] {
    let mut t = [0u8; 3132];
    // magic "RuneMagA" at 0, encoding "NONE" at 8
    let magic = *b"RuneMagA";
    let mut i = 0; while i < 8 { t[i] = magic[i]; i += 1; }
    let enc = *b"NONE\0\0\0\0";
    let mut i = 0; while i < 8 { t[8 + i] = enc[i]; i += 1; }
    // runetype at 60
    let mut c = 0usize;
    while c < 128 {
        let b = c as u8;
        let mut m: u32 = 0;
        if b >= b'A' && b <= b'Z' { m |= _CTYPE_A | _CTYPE_U | _CTYPE_G | _CTYPE_R | _CTYPE_X; }
        if b >= b'a' && b <= b'z' { m |= _CTYPE_A | _CTYPE_L | _CTYPE_G | _CTYPE_R | _CTYPE_X; }
        if b >= b'0' && b <= b'9' { m |= _CTYPE_D | _CTYPE_G | _CTYPE_R | _CTYPE_X; }
        if b == b' ' || b == b'\t' || b == b'\n' || b == 0x0b || b == 0x0c || b == b'\r' { m |= _CTYPE_S; }
        if b == b' ' || b == b'\t' { m |= _CTYPE_B; }
        if (b >= 0x21 && b <= 0x2f) || (b >= 0x3a && b <= 0x40) || (b >= 0x5b && b <= 0x60) || (b >= 0x7b && b <= 0x7e) { m |= _CTYPE_P | _CTYPE_G | _CTYPE_R; }
        if b < 0x20 || b == 0x7f { m |= _CTYPE_C; }
        let o = 60 + c * 4;
        t[o] = (m & 0xff) as u8; t[o + 1] = ((m >> 8) & 0xff) as u8; t[o + 2] = ((m >> 16) & 0xff) as u8; t[o + 3] = ((m >> 24) & 0xff) as u8;
        // __maplower at 60 + 1024, __mapupper at 60 + 1024 + 1024
        let (lo, up) = if b >= b'A' && b <= b'Z' { (b + 32, b) } else if b >= b'a' && b <= b'z' { (b, b - 32) } else { (b, b) };
        let ol = 60 + 1024 + c * 4; let ou = 60 + 2048 + c * 4;
        t[ol] = lo; t[ou] = up;
        c += 1;
    }
    t
}
#[no_mangle] pub static ___DefaultRuneLocale: [u8; 3132] = build_rune_locale();
/// Darwin exports `_DefaultRuneLocale` (Mach-O `__DefaultRuneLocale`) as the
/// `_RuneLocale` struct itself, not a pointer: real binaries load the symbol
/// address from the GOT and index `__runetype[]` at +0x3c directly.
#[no_mangle] pub static mut __DefaultRuneLocale: [u8; 3132] = build_rune_locale();
/// `_CurrentRuneLocale` is a pointer to the active `_RuneLocale`.
#[no_mangle] pub static mut __CurrentRuneLocale: *const u8 = &___DefaultRuneLocale as *const u8;
#[no_mangle] pub extern "C" fn __availability_version_check() -> i32 { 0 }
#[no_mangle] pub extern "C" fn __dyld_is_objc_constant() -> i32 { 0 }
#[no_mangle] pub extern "C" fn __os_system_version_get_current_version() -> u32 { 0x1a00_0000 }

#[no_mangle] pub extern "C" fn _malloc_default_zone() -> *mut u8 { 1 as *mut u8 }
#[no_mangle] pub extern "C" fn _malloc_good_size(n: usize) -> usize { (n + 15) & !15 }
#[no_mangle] pub extern "C" fn _malloc_size(p: *mut u8) -> usize { unsafe { libc_malloc_usable(p) } }
#[no_mangle] pub extern "C" fn _malloc_zone_from_ptr(_p: *mut u8) -> *mut u8 { 1 as *mut u8 }
// (posix_memalign goes through host().heap_alloc_aligned)
/// Standard libSystem ABI: the pointer returned by posix_memalign MUST be
/// releasable with plain `free()`. Swift's `_swift_slowAlloc`/`_swift_slowDealloc`
/// rely on that, so delegate to the host allocator instead of returning an
/// offset interior pointer.
#[no_mangle] pub extern "C" fn _posix_memalign(out: *mut *mut u8, align: usize, size: usize) -> i32 {
    unsafe {
        if align < core::mem::size_of::<usize>() { return 22; }
        if align & (align - 1) != 0 { return 22; }
        let p = darwulator_hostsys::host().heap_alloc_aligned(align, size);
        if p.is_null() { return 12; }
        *out = p;
        0
    }
}
#[inline(never)]
unsafe fn alloc_aligned(align: usize, size: usize) -> *mut u8 {
    let p = darwulator_hostsys::host().heap_alloc(size + align + 8);
    if p.is_null() { return p; }
    let addr = p as usize + 8;
    let aligned = (addr + align - 1) & !(align - 1);
    let r = aligned as *mut u8;
    *(r.sub(8) as *mut usize) = p as usize;
    r
}
#[no_mangle] pub unsafe extern "C" fn _free_aligned(p: *mut u8) { if !p.is_null() { let orig = *(p.sub(8) as *mut usize) as *mut u8; darwulator_hostsys::host().heap_free(orig); } }
#[no_mangle] pub extern "C" fn _getline(lineptr: *mut *mut u8, n: *mut usize, _stream: *mut u8) -> isize { unsafe { *lineptr = core::ptr::null_mut(); *n = 0; } -1 }
#[no_mangle] pub extern "C" fn _strtod_l(_s: *const u8, _end: *mut *mut u8, _loc: *mut u8) -> f64 { 0.0 }
#[no_mangle] pub extern "C" fn _strtof_l(_s: *const u8, _end: *mut *mut u8, _loc: *mut u8) -> f32 { 0.0 }
#[no_mangle] pub extern "C" fn _strtold_l(_s: *const u8, _end: *mut *mut u8, _loc: *mut u8) -> f64 { 0.0 }

#[no_mangle] pub extern "C" fn _stat_ino64() -> i32 { -1 }
static mut MACH_HEADER_PTR: usize = 0;
#[no_mangle] pub extern "C" fn __NSGetMachExecuteHeader() -> *mut usize { &raw mut MACH_HEADER_PTR }

// Remaining libc++ symbols libswiftCore references (weak imports are zeroed by
// the loader, but provide the common ones so nothing traps).
#[no_mangle] pub extern "C" fn _ZNSt3__112__next_primeEm(n: usize) -> usize { n.max(2) }
#[no_mangle] pub extern "C" fn _ZNSt3__16thread20hardware_concurrencyEv() -> u32 { 4 }
#[no_mangle] pub extern "C" fn _ZNSt3__19to_stringEi(_v: i32) -> [u64; 3] { empty_cpp_string() }
#[no_mangle] pub extern "C" fn _ZNSt3__19to_stringEj(_v: u32) -> [u64; 3] { empty_cpp_string() }
#[no_mangle] pub extern "C" fn _ZNSt3__19to_stringEm(_v: usize) -> [u64; 3] { empty_cpp_string() }
#[no_mangle] pub extern "C" fn _ZNSt3__19to_stringEy(_v: u64) -> [u64; 3] { empty_cpp_string() }
fn empty_cpp_string() -> [u64; 3] { [0, 0, 0] }

#[no_mangle] pub unsafe extern "C" fn _ZNSt3__112basic_stringIcNS_11char_traitsIcEENS_9allocatorIcEEE6appendEmc(s: *mut [u64; 3], n: usize, c: u8) -> *mut [u64; 3] {
    let b = [c; 128];
    let mut left = n;
    while left > 0 { let k = left.min(128); cpp_string_append(s, b.as_ptr(), k); left -= k; }
    s
}
#[no_mangle] pub unsafe extern "C" fn _ZNSt3__112basic_stringIcNS_11char_traitsIcEENS_9allocatorIcEEE6assignEPKc(s: *mut [u64; 3], c: *const u8) -> *mut [u64; 3] {
    // reset to empty then append
    *(s as *mut u64) = 0;
    let n = darwulator_hostsys::host().cstr_len(c);
    cpp_string_append(s, c, n);
    s
}
#[no_mangle] pub unsafe extern "C" fn _ZNSt3__112basic_stringIcNS_11char_traitsIcEENS_9allocatorIcEEE7reserveEm(_s: *mut [u64; 3], _n: usize) -> *mut [u64; 3] { _s }
#[no_mangle] pub unsafe extern "C" fn _ZNSt3__112basic_stringIcNS_11char_traitsIcEENS_9allocatorIcEEE6insertEmPKc(s: *mut [u64; 3], pos: usize, c: *const u8) -> *mut [u64; 3] {
    let mut len = 0usize; while *c.add(len) != 0 { len += 1; }
    cpp_string_insert(s, pos, c, len);
    s
}
#[no_mangle] pub unsafe extern "C" fn _ZNSt3__112basic_stringIcNS_11char_traitsIcEENS_9allocatorIcEEE6insertEmPKcm(s: *mut [u64; 3], pos: usize, c: *const u8, n: usize) -> *mut [u64; 3] {
    cpp_string_insert(s, pos, c, n);
    s
}
unsafe fn cpp_string_insert(s: *mut [u64; 3], pos: usize, c: *const u8, n: usize) {
    let st = &mut *s;
    let (_is_long, _cap, size, data) = cpp_string_parts(st);
    let pos = pos.min(size);
    let mut tmp = [0u8; 4096];
    let total = (size + n).min(4096);
    let mut out = 0usize;
    let head = pos.min(total);
    core::ptr::copy_nonoverlapping(data, tmp.as_mut_ptr(), head); out += head;
    let add = n.min(total - out);
    core::ptr::copy_nonoverlapping(c, tmp.as_mut_ptr().add(out), add); out += add;
    let tail = (size - pos).min(total - out);
    core::ptr::copy_nonoverlapping(data.add(pos), tmp.as_mut_ptr().add(out), tail); out += tail;
    *(s as *mut u64) = 0;
    cpp_string_append(s, tmp.as_ptr(), out);
}
#[no_mangle] pub unsafe extern "C" fn _ZNSt3__112basic_stringIcNS_11char_traitsIcEENS_9allocatorIcEEEaSERKS5_(dst: *mut [u64; 3], src: *mut [u64; 3]) -> *mut [u64; 3] {
    let (_l, _c, size, data) = cpp_string_parts(&*src);
    *(dst as *mut u64) = 0;
    cpp_string_append(dst, data, size);
    dst
}
#[no_mangle] pub unsafe extern "C" fn _ZNSt3__1plIcNS_11char_traitsIcEENS_9allocatorIcEEEENS_12basic_stringIT_T0_T1_EEPKS6_RKS9_(dst: *mut [u64; 3], a: *const u8, b: *mut [u64; 3]) -> *mut [u64; 3] {
    *(dst as *mut u64) = 0;
    let alen = darwulator_hostsys::host().cstr_len(a);
    cpp_string_append(dst, a, alen);
    let (_l, _c, size, data) = cpp_string_parts(&*b);
    cpp_string_append(dst, data, size);
    dst
}

#[no_mangle] pub extern "C" fn __ZdlPvmSt11align_val_t(p: *mut u8, _n: usize, _a: usize) { unsafe { _free_aligned(p) } }
#[no_mangle] pub extern "C" fn __ZnwmSt11align_val_t(n: usize, a: usize) -> *mut u8 { unsafe { alloc_aligned(a, n) } }
#[no_mangle] pub extern "C" fn __ZnamSt11align_val_t(n: usize, a: usize) -> *mut u8 { unsafe { alloc_aligned(a, n) } }

#[no_mangle] pub extern "C" fn ___truncsfhf2(x: f32) -> u16 {
    let bits = x.to_bits();
    let sign = ((bits >> 16) & 0x8000) as u16;
    let exp = ((bits >> 23) & 0xff) as i32;
    let frac = bits & 0x7f_ffff;
    if exp == 0xff { return sign | 0x7c00 | if frac != 0 { 0x200 } else { 0 }; }
    let e = exp - 127 + 15;
    if e >= 0x1f { return sign | 0x7c00; }
    if e <= 0 { return sign; }
    (sign | ((e as u16) << 10) | ((frac >> 13) as u16)).into()
}

#[no_mangle] pub static mut _os_system_version_get_current_version: u32 = 0x1a00_0000;
#[no_mangle] pub extern "C" fn _dispatch_once_f(pred: *mut usize, ctx: *mut u8, f: extern "C" fn(*mut u8)) {
    unsafe { if *pred == 0 { f(ctx); *pred = 1; } }
}
/// dispatch_once(pred, block): libdispatch calls the block (^void(void)).
/// Block layout: isa(+0), flags(+8), reserved(+12), invoke(+16), descriptor(+24).
#[no_mangle] pub unsafe extern "C" fn _dispatch_once(pred: *mut usize, block: *mut u8) {
    if pred.is_null() || block.is_null() { return; }
    if *pred == 0 {
        let invoke = *(block.add(16) as *const usize);
        if invoke != 0 {
            let f: extern "C" fn(*mut u8) = core::mem::transmute(invoke);
            f(block);
        }
        *pred = 1;
    }
}
#[no_mangle] pub unsafe extern "C" fn __os_activity_initiate(_desc: *const u8, _flags: u64, _fn: usize, _arg: usize) {
    // Activity tracing is a no-op; run the block body directly if present.
    if _fn != 0 { let f: extern "C" fn(usize) = core::mem::transmute(_fn); f(_arg); }
}
#[no_mangle] pub unsafe extern "C" fn __os_activity_initiate_f(_d: *const u8, _f: u64, _fn: usize, _arg: usize) {
    __os_activity_initiate(_d, _f, _fn, _arg);
}
#[no_mangle] pub extern "C" fn _os_trace_debug_enabled() -> u8 { 0 }
#[no_mangle] pub unsafe extern "C" fn __os_trace_with_buffer(_a: *const u8, _b: usize, _c: *const u8, _d: usize, _e: *const u8, _f: usize) {}
#[no_mangle] pub unsafe extern "C" fn __os_trace_with_buffer_f(_a: *const u8, _b: usize, _c: *const u8, _d: usize, _e: *const u8, _f: usize) {}
#[no_mangle] pub unsafe extern "C" fn _os_log_impl(_log: *mut u8, _dso: *mut u8, _fmt: *const u8, _buf: *const u8, _size: u32) {}
// ---- XPC: in-process message objects (dictionaries/arrays/connections) ------
// Real macOS uses Mach ports; here messages are plain objects and
// xpc_connection_send_message delivers the dictionary to the connection's event
// handler block (loopback), which is enough for apps that build/parse XPC
// dictionaries and talk to their own services.
pub enum XpcVal {
    Null,
    Bool(bool),
    UInt(u64),
    Int(i64),
    Str(Vec<u8>),
    Array(Vec<*mut XpcVal>),
    Dict(Vec<(Vec<u8>, *mut XpcVal)>),
    Connection { name: Vec<u8>, handler: usize, handler_f: usize, queue: usize },
}
fn xpc_box(v: XpcVal) -> *mut XpcVal { Box::into_raw(Box::new(v)) }
unsafe fn xpc_dict_put(d: *mut XpcVal, key: &[u8], v: *mut XpcVal) {
    if d.is_null() { xpc_release_val(v); return; }
    if let XpcVal::Dict(entries) = &mut *d {
        if let Some(e) = entries.iter_mut().find(|(k, _)| k == key) { xpc_release_val(e.1); e.1 = v; }
        else { entries.push((key.to_vec(), v)); }
    } else { xpc_release_val(v); }
}
unsafe fn xpc_release_val(v: *mut XpcVal) {
    if v.is_null() { return; }
    match &mut *v {
        XpcVal::Array(items) => { for it in items.iter() { xpc_release_val(*it); } }
        XpcVal::Dict(entries) => { for (_, p) in entries.iter() { xpc_release_val(*p); } }
        _ => {}
    }
    drop(Box::from_raw(v));
}
unsafe fn cbytes<'a>(p: *const u8) -> &'a [u8] {
    if p.is_null() { return &[]; }
    let mut n = 0usize; while *p.add(n) != 0 { n += 1; }
    core::slice::from_raw_parts(p, n)
}
unsafe fn xpc_dict_get<'a>(d: *const XpcVal, key: &[u8]) -> Option<*mut XpcVal> {
    if d.is_null() { return None; }
    if let XpcVal::Dict(entries) = &*d { entries.iter().find(|(k, _)| k == key).map(|(_, v)| *v) } else { None }
}
#[no_mangle] pub unsafe extern "C" fn _xpc_dictionary_create(_k: *const c_void, _v: *const c_void, _n: usize) -> *mut u8 { xpc_box(XpcVal::Dict(Vec::new())) as *mut u8 }
#[no_mangle] pub unsafe extern "C" fn _xpc_null_create() -> *mut u8 { xpc_box(XpcVal::Null) as *mut u8 }
#[no_mangle] pub unsafe extern "C" fn _xpc_string_create(s: *const u8) -> *mut u8 { xpc_box(XpcVal::Str(cbytes(s).to_vec())) as *mut u8 }
#[no_mangle] pub unsafe extern "C" fn _xpc_string_get_string_ptr(o: *mut u8) -> *const u8 {
    if o.is_null() { return core::ptr::null(); }
    if let XpcVal::Str(v) = &mut *(o as *mut XpcVal) { v.push(0); let n = v.len(); v.truncate(n - 1); return v.as_ptr(); }
    core::ptr::null()
}
#[no_mangle] pub unsafe extern "C" fn _xpc_bool_create(b: u8) -> *mut u8 { xpc_box(XpcVal::Bool(b != 0)) as *mut u8 }
#[no_mangle] pub unsafe extern "C" fn _xpc_uint64_create(v: u64) -> *mut u8 { xpc_box(XpcVal::UInt(v)) as *mut u8 }
#[no_mangle] pub unsafe extern "C" fn _xpc_int64_create(v: i64) -> *mut u8 { xpc_box(XpcVal::Int(v)) as *mut u8 }
#[no_mangle] pub unsafe extern "C" fn _xpc_array_create(_items: *const c_void, _n: usize) -> *mut u8 { xpc_box(XpcVal::Array(Vec::new())) as *mut u8 }
#[no_mangle] pub unsafe extern "C" fn _xpc_array_append_value(a: *mut u8, v: *mut u8) {
    if a.is_null() { return; }
    if let XpcVal::Array(items) = &mut *(a as *mut XpcVal) { items.push(v as *mut XpcVal); } else { xpc_release_val(v as *mut XpcVal); }
}
#[no_mangle] pub unsafe extern "C" fn _xpc_array_get_count(a: *mut u8) -> usize {
    if a.is_null() { return 0; }
    if let XpcVal::Array(items) = &*(a as *mut XpcVal) { items.len() } else { 0 }
}
#[no_mangle] pub unsafe extern "C" fn _xpc_array_get_value(a: *mut u8, idx: usize) -> *mut u8 {
    if a.is_null() { return core::ptr::null_mut(); }
    if let XpcVal::Array(items) = &*(a as *mut XpcVal) { items.get(idx).copied().unwrap_or(core::ptr::null_mut()) as *mut u8 } else { core::ptr::null_mut() }
}
#[no_mangle] pub unsafe extern "C" fn _xpc_dictionary_set_string(x: *mut u8, key: *const u8, val: *const u8) {
    xpc_dict_put(x as *mut XpcVal, cbytes(key), xpc_box(XpcVal::Str(cbytes(val).to_vec())));
}
#[no_mangle] pub unsafe extern "C" fn _xpc_dictionary_set_uint64(x: *mut u8, key: *const u8, val: u64) {
    xpc_dict_put(x as *mut XpcVal, cbytes(key), xpc_box(XpcVal::UInt(val)));
}
#[no_mangle] pub unsafe extern "C" fn _xpc_dictionary_set_int64(x: *mut u8, key: *const u8, val: i64) {
    xpc_dict_put(x as *mut XpcVal, cbytes(key), xpc_box(XpcVal::Int(val)));
}
#[no_mangle] pub unsafe extern "C" fn _xpc_dictionary_set_bool(x: *mut u8, key: *const u8, val: u8) {
    xpc_dict_put(x as *mut XpcVal, cbytes(key), xpc_box(XpcVal::Bool(val != 0)));
}
#[no_mangle] pub unsafe extern "C" fn _xpc_dictionary_set_value(x: *mut u8, key: *const u8, val: *mut u8) {
    xpc_dict_put(x as *mut XpcVal, cbytes(key), val as *mut XpcVal);
}
#[no_mangle] pub unsafe extern "C" fn _xpc_dictionary_get_value(x: *mut u8, key: *const u8) -> *mut u8 {
    xpc_dict_get(x as *const XpcVal, cbytes(key)).map(|p| p as *mut u8).unwrap_or(core::ptr::null_mut())
}
#[no_mangle] pub unsafe extern "C" fn _xpc_dictionary_get_string(x: *mut u8, key: *const u8) -> *const u8 {
    match xpc_dict_get(x as *const XpcVal, cbytes(key)) {
        Some(v) if !v.is_null() => {
            if let XpcVal::Str(mut s) = core::mem::replace(&mut *v, XpcVal::Null) { s.push(0); let raw = Box::leak(s.into_boxed_slice()); return raw.as_ptr(); }
            core::ptr::null()
        }
        _ => core::ptr::null(),
    }
}
#[no_mangle] pub unsafe extern "C" fn _xpc_dictionary_get_uint64(x: *mut u8, key: *const u8) -> u64 {
    match xpc_dict_get(x as *const XpcVal, cbytes(key)) { Some(v) if !v.is_null() => match &*v { XpcVal::UInt(u) => *u, XpcVal::Int(i) => *i as u64, XpcVal::Bool(b) => *b as u64, _ => 0 }, _ => 0 }
}
#[no_mangle] pub unsafe extern "C" fn _xpc_dictionary_get_int64(x: *mut u8, key: *const u8) -> i64 {
    match xpc_dict_get(x as *const XpcVal, cbytes(key)) { Some(v) if !v.is_null() => match &*v { XpcVal::Int(i) => *i, XpcVal::UInt(u) => *u as i64, XpcVal::Bool(b) => *b as i64, _ => 0 }, _ => 0 }
}
#[no_mangle] pub unsafe extern "C" fn _xpc_dictionary_get_bool(x: *mut u8, key: *const u8) -> u8 {
    match xpc_dict_get(x as *const XpcVal, cbytes(key)) { Some(v) if !v.is_null() => match &*v { XpcVal::Bool(b) => *b as u8, XpcVal::UInt(u) => (*u != 0) as u8, _ => 0 }, _ => 0 }
}
#[no_mangle] pub unsafe extern "C" fn _xpc_dictionary_get_count(x: *mut u8) -> usize {
    if x.is_null() { return 0; }
    if let XpcVal::Dict(e) = &*(x as *mut XpcVal) { e.len() } else { 0 }
}
#[no_mangle] pub unsafe extern "C" fn _xpc_get_type(x: *mut u8) -> *const u8 {
    // Type objects are opaque tags; return a stable per-kind sentinel.
    static T_NULL: u8 = 0; static T_BOOL: u8 = 1; static T_UINT: u8 = 2; static T_STR: u8 = 3; static T_DICT: u8 = 4; static T_ARRAY: u8 = 5; static T_CONN: u8 = 6;
    if x.is_null() { return &T_NULL; }
    match &*(x as *mut XpcVal) {
        XpcVal::Null => &T_NULL, XpcVal::Bool(_) => &T_BOOL, XpcVal::UInt(_) | XpcVal::Int(_) => &T_UINT,
        XpcVal::Str(_) => &T_STR, XpcVal::Dict(_) => &T_DICT, XpcVal::Array(_) => &T_ARRAY, XpcVal::Connection { .. } => &T_CONN,
    }
}
#[no_mangle] pub unsafe extern "C" fn _xpc_retain(x: *mut u8) -> *mut u8 { x }
#[no_mangle] pub unsafe extern "C" fn _xpc_release(x: *mut u8) { xpc_release_val(x as *mut XpcVal); }
#[no_mangle] pub unsafe extern "C" fn _xpc_connection_create_mach_service(name: *const u8, queue: *mut u8, _flags: u64) -> *mut u8 {
    xpc_box(XpcVal::Connection { name: cbytes(name).to_vec(), handler: 0, handler_f: 0, queue: queue as usize }) as *mut u8
}
#[no_mangle] pub unsafe extern "C" fn _xpc_connection_set_event_handler(conn: *mut u8, handler: *mut u8) {
    if conn.is_null() { return; }
    if let XpcVal::Connection { handler: h, .. } = &mut *(conn as *mut XpcVal) { *h = handler as usize; }
}
#[no_mangle] pub unsafe extern "C" fn _xpc_connection_set_event_handler_f(conn: *mut u8, f: usize) {
    if conn.is_null() { return; }
    if let XpcVal::Connection { handler_f: h, .. } = &mut *(conn as *mut XpcVal) { *h = f; }
}
#[no_mangle] pub unsafe extern "C" fn _xpc_connection_set_context(conn: *mut u8, ctx: *mut u8) {
    if conn.is_null() { return; }
    if let XpcVal::Connection { queue: q, .. } = &mut *(conn as *mut XpcVal) { *q = ctx as usize; }
}
#[no_mangle] pub unsafe extern "C" fn _xpc_connection_set_finalizer_f(_conn: *mut u8, _f: usize) {}
#[no_mangle] pub unsafe extern "C" fn _xpc_connection_get_context(conn: *mut u8) -> *mut u8 {
    if conn.is_null() { return core::ptr::null_mut(); }
    if let XpcVal::Connection { queue: q, .. } = &*(conn as *mut XpcVal) { *q as *mut u8 } else { core::ptr::null_mut() }
}
#[no_mangle] pub unsafe extern "C" fn _xpc_connection_resume(_c: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn _xpc_connection_suspend(_c: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn _xpc_connection_cancel(_c: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn _xpc_connection_send_message(conn: *mut u8, msg: *mut u8) {
    // Deliver to the event handler block (block invoke at +16: fn(block, arg)).
    if conn.is_null() { return; }
    if let XpcVal::Connection { handler, .. } = &*(conn as *mut XpcVal) {
        let b = *handler as *mut u8;
        if !b.is_null() {
            let invoke = *(b.add(16) as *const usize);
            if invoke != 0 { let f: extern "C" fn(*mut u8, *mut u8) = core::mem::transmute(invoke); f(b, msg); }
        }
    }
}
#[no_mangle] pub unsafe extern "C" fn _xpc_connection_send_message_with_reply_sync(conn: *mut u8, msg: *mut u8, _q: *mut u8, _h: *mut u8) -> *mut u8 {
    _xpc_connection_send_message(conn, msg);
    msg
}
#[no_mangle] pub unsafe extern "C" fn _xpc_connection_copy_entitlement_value(_c: *mut u8, _n: *const u8) -> *mut u8 { core::ptr::null_mut() }
#[no_mangle] pub extern "C" fn __os_signpost_emit_with_name_impl(_a: usize, _b: usize, _c: u64, _d: u64, _e: *const u8, _f: *const u8, _g: u32) {}
// ---- dladdr with a registry of loaded images (filled by the runner) ----

#[repr(C)]
pub struct DlInfo {
    pub dli_fname: *const u8,
    pub dli_fbase: *mut u8,
    pub dli_sname: *const u8,
    pub dli_saddr: *mut u8,
}
#[repr(C)]
#[derive(Clone, Copy)]
struct ImageEnt { base: usize, end: usize, path: *const u8 }
const MAX_IMAGES: usize = 64;
static mut IMAGES: [ImageEnt; MAX_IMAGES] = [ImageEnt { base: 0, end: 0, path: core::ptr::null() }; MAX_IMAGES];
static mut IMAGE_COUNT: usize = 0;

#[no_mangle] pub unsafe extern "C" fn dw_register_image(base: usize, end: usize, path: *const u8) {
    if IMAGE_COUNT < MAX_IMAGES {
        IMAGES[IMAGE_COUNT] = ImageEnt { base, end, path };
        IMAGE_COUNT += 1;
    }
}
#[no_mangle] pub unsafe extern "C" fn _dladdr(addr: *const u8, info: *mut DlInfo) -> i32 {
    if info.is_null() { return 0; }
    let a = addr as usize;
    for i in 0..IMAGE_COUNT {
        let e = IMAGES[i];
        if a >= e.base && a < e.end {
            (*info).dli_fname = e.path;
            (*info).dli_fbase = e.base as *mut u8;
            (*info).dli_sname = core::ptr::null();
            (*info).dli_saddr = core::ptr::null_mut();
            return 1;
        }
    }
    0
}

/// Enter a static binary whose LC_UNIXTHREAD entry expects the raw Darwin
/// process stack: argc at 0(%rsp), argv pointers at 8(%rsp), NULL, envp
/// pointers, NULL.  Go's `_rt0_amd64` does exactly `mov (%rsp),%rdi; lea
/// 8(%rsp),%rsi`.  Builds that frame in a fresh 64 KiB stack and jumps.
#[no_mangle] pub unsafe extern "C" fn dw_unixthread_entry(entry: usize) -> ! {
    // Go's runtime stack checks (and mmap-based stack growth) use the real
    // thread stack bounds; a heap Vec would put rsp outside [g.stack.lo, hi]
    // and trip "morestack on g0".  Use a large mmap'd stack instead.
    let sz: usize = 64 << 20;
    let mem = darwulator_hostsys::host().mem_map(0, sz, 3 /* RW */, 0x22 /* PRIVATE|ANON */, -1, 0) as *mut u8;
    if mem as isize == -1 { loop { core::hint::spin_loop(); } }
    let top = (mem as usize + sz) & !0xf;
    // Place the initial frame at the very top of this region.
    let base = (top - 8192 * 8) as *mut u64;
    let mut n = 0usize;
    let argc = crate::libc_extra::guest_argc() as usize;
    let argv = crate::libc_extra::guest_argv_ptr();
    let envp = crate::libc_extra::environ_ptr();
    *base.add(n) = argc as u64; n += 1;
    for i in 0..argc { *base.add(n) = *argv.add(i) as u64; n += 1; }
    *base.add(n) = 0; n += 1;
    if !envp.is_null() {
        let mut i = 0usize;
        while !(*envp.add(i)).is_null() && n < 8000 { *base.add(n) = *envp.add(i) as u64; n += 1; i += 1; }
    }
    *base.add(n) = 0; n += 1;
    *base.add(n) = 0; n += 1; // auxv terminator
    let sp = base as usize;
    core::arch::asm!(
        "mov rsp, {sp}",
        "jmp {entry}",
        sp = in(reg) sp,
        entry = in(reg) entry,
        options(noreturn)
    );
}

/// Go's macOS runtime anchors TLS at `%gs:0x30` (Darwin's thread pointer slot).
/// On Linux `%gs` base is unused (glibc uses %fs), so give every guest thread a
/// writable GS scratch block via arch_prctl(ARCH_SET_GS).  Without this Go
/// binaries (e.g. yq) fault on the very first `mov %rcx, %gs:0x30`.
/// Per-thread GS scratch block (64 KiB).  It must be distinct per OS thread:
/// the Go runtime stores its `g` pointer at %gs:0x30, so sharing one block
/// between the main thread and worker threads makes them corrupt each other's
/// g ("runtime·lock: lock count" / mheap crashes).  Allocated lazily on the
/// first dw_init_gs_base() call on each thread and kept in a thread_local.
thread_local! {
    static GS_BLOCK: core::cell::Cell<usize> = const { core::cell::Cell::new(0) };
}
#[no_mangle] pub unsafe extern "C" fn dw_init_gs_base() {
        let base = GS_BLOCK.with(|b| {
        let mut p = b.get();
        if p == 0 {
            let m = darwulator_hostsys::host().mem_map(0, 65536, 3 /* RW */, 0x22 /* PRIVATE|ANON */, -1, 0);
            if m != usize::MAX { p = m; b.set(p); }
        }
        p
    });
    if base != 0 {
        // SYS_arch_prctl = 158, ARCH_SET_GS = 0x1001
        darwulator_hostsys::host().raw_syscall(158, 0x1001i64, base as i64, 0, 0, 0, 0);
    }
}

// ---- Mach-O image inspection: getsectiondata + objc_addLoadImageFunc ------

#[repr(C)]
struct MachHeader64 {
    magic: u32, cputype: u32, cpusubtype: u32, filetype: u32,
    ncmds: u32, sizeofcmds: u32, flags: u32, reserved: u32,
}

unsafe fn cstr16(p: *const u8) -> *const u8 { p }

/// Find a section in the Mach-O image at `base` and return its mapped
/// address; `*size` receives its size. Returns NULL when not present.
#[no_mangle] pub unsafe extern "C" fn _getsectiondata(mh: *const u8, segname: *const u8, sectname: *const u8, size: *mut usize) -> *mut u8 {
    if mh.is_null() { if !size.is_null() { *size = 0; } return core::ptr::null_mut(); }
    let h = mh as *const MachHeader64;
    if (*h).magic != 0xfeed_facf { if !size.is_null() { *size = 0; } return core::ptr::null_mut(); }
    let ncmds = (*h).ncmds as usize;
    let mut p = mh.add(32);
    let mut text_vmaddr = 0u64;
    for _ in 0..ncmds {
        let cmd = *(p as *const u32);
        let cmdsize = *(p.add(4) as *const u32) as usize;
        if cmdsize < 8 { break; }
        if cmd == 0x19 { // LC_SEGMENT_64
            let sname = p.add(8);
            let vmaddr = *(p.add(24) as *const u64);
            let nsects = *(p.add(64) as *const u32) as usize;
            if cstr16_eq(sname, b"__TEXT\0".as_ptr()) { text_vmaddr = vmaddr; }
            let mut so = p.add(72);
            for _ in 0..nsects {
                let sect_name = so;
                let seg_name = so.add(16);
                let addr = *(so.add(32) as *const u64);
                let ssize = *(so.add(40) as *const u64);
                if cstr16_eq(seg_name, segname) && cstr16_eq(sect_name, sectname) {
                    if !size.is_null() { *size = ssize as usize; }
                    let slide = (mh as usize) as u64;
                    return (addr + slide - text_vmaddr) as *mut u8;
                }
                so = so.add(80);
            }
        }
        p = p.add(cmdsize);
    }
    if !size.is_null() { *size = 0; }
    core::ptr::null_mut()
}

/// Compare a 16-byte fixed Mach-O name with either another fixed name pointer
/// (if `want` is a 16-byte name) or a C string.
unsafe fn cstr16_eq(p: *const u8, want: *const u8) -> bool { cstr16_eq_bytes(p, want) }

unsafe fn cstr16_eq_bytes(a: *const u8, b: *const u8) -> bool {
    // Find the NUL-terminated length of b (bounded to 16 bytes), then compare.
    let mut blen = 0usize;
    while blen < 16 && *b.add(blen) != 0 { blen += 1; }
    for i in 0..16 {
        let x = *a.add(i);
        let y = if i < blen { *b.add(i) } else { 0 };
        if x != y { return false; }
        if i >= blen { return true; }
    }
    true
}

// Load-image callbacks registered by the Swift runtime (objc_addLoadImageFunc).
const MAX_IMG_FUNCS: usize = 16;
static mut IMG_FUNCS: [usize; MAX_IMG_FUNCS] = [0; MAX_IMG_FUNCS];
static mut IMG_FUNC_COUNT: usize = 0;

#[no_mangle] pub unsafe extern "C" fn _objc_addLoadImageFunc(f: usize) {
    if f == 0 { return; }
    if IMG_FUNC_COUNT < MAX_IMG_FUNCS {
        IMG_FUNCS[IMG_FUNC_COUNT] = f;
        IMG_FUNC_COUNT += 1;
    }
    let cb: extern "C" fn(*const u8) = core::mem::transmute(f);
    for i in 0..IMAGE_COUNT {
        cb(IMAGES[i].base as *const u8);
    }
}

#[no_mangle] pub static ___NSDictionary0__: [u8; 64] = [0; 64];
#[no_mangle] pub static ___NSArray0__: [u8; 64] = [0; 64];

#[no_mangle] pub static _NSDeviceRGBColorSpace: [u8; 40] = [0; 40];
#[no_mangle] pub static _NSDeviceWhiteColorSpace: [u8; 40] = [0; 40];
#[no_mangle] pub static _NSCalibratedRGBColorSpace: [u8; 40] = [0; 40];

// ---- time / math / printf shims used by libduktape (vendored) -----------
// (time/proc functions go through darwulator_hostsys::host())
#[no_mangle] pub unsafe extern "C" fn _gettimeofday(tv: *mut c_void, tz: *mut c_void) -> i32 {
    // Darwin struct timeval { i64 tv_sec; i32 tv_usec; i32 pad; } — 16 bytes.
    let (sec, usec) = darwulator_hostsys::host().time_gettimeofday();
    if !tv.is_null() {
        let p = tv as *mut i64;
        *p = sec;
        if (usec as i64) < i32::MAX as i64 { *(p as *mut i32).add(2) = usec as i32; }
        *(p as *mut i32).add(3) = 0;
    }
    if !tz.is_null() { core::ptr::write_bytes(tz as *mut u8, 0, 8); }
    0
}
#[no_mangle] pub unsafe extern "C" fn _localtime_r(t: *const i64, tm: *mut u8) -> *mut u8 {
    if t.is_null() || tm.is_null() { return core::ptr::null_mut(); }
    let parts = darwulator_hostsys::host().time_tm(*t, false);
    put_tm(tm, &parts);
    tm
}
#[no_mangle] pub unsafe extern "C" fn _gmtime_r(t: *const i64, tm: *mut u8) -> *mut u8 {
    if t.is_null() || tm.is_null() { return core::ptr::null_mut(); }
    let parts = darwulator_hostsys::host().time_tm(*t, true);
    put_tm(tm, &parts);
    tm
}
unsafe fn put_tm(tm: *mut u8, parts: &[i32; 9]) {
    // Darwin struct tm: 9 ints then long tm_gmtoff (offset 40), char* tm_zone (48).
    let p = tm as *mut i32;
    for i in 0..9 { *p.add(i) = parts[i]; }
    *(tm.add(40) as *mut i64) = 0;
    *(tm.add(48) as *mut *const u8) = b"UTC\0".as_ptr();
}
#[no_mangle] pub unsafe extern "C" fn _mktime(_tm: *mut u8) -> i64 {
    // Struct tm -> Unix time (civil date algorithm; UTC, no DST).
    darwulator_hostsys::host().time_wall_seconds()
}
#[no_mangle] pub unsafe extern "C" fn _strftime(s: *mut u8, max: usize, fmt: *const u8, tm: *const u8) -> usize {
    // Render the common specifiers from the struct tm directly (HostSys has no
    // strftime formatter; the tm layout is Darwin's 9 ints + gmtoff/zone).
    if s.is_null() || fmt.is_null() || tm.is_null() || max == 0 { return 0; }
    let parts: [i32; 9] = {
        let mut o = [0i32; 9];
        let p = tm as *const i32;
        for i in 0..9 { o[i] = *p.add(i); }
        o
    };
    let f = core::ffi::CStr::from_ptr(fmt as *const i8).to_string_lossy();
    let mut out = String::new();
    let b = f.as_bytes();
    let mut i = 0usize;
    while i < b.len() {
        if b[i] == b'%' && i + 1 < b.len() {
            i += 1;
            match b[i] {
                b'Y' => out.push_str(&format!("{:04}", parts[5] + 1900)),
                b'y' => out.push_str(&format!("{:02}", parts[5].rem_euclid(100))),
                b'm' => out.push_str(&format!("{:02}", parts[4] + 1)),
                b'd' => out.push_str(&format!("{:02}", parts[3])),
                b'H' => out.push_str(&format!("{:02}", parts[2])),
                b'M' => out.push_str(&format!("{:02}", parts[1])),
                b'S' => out.push_str(&format!("{:02}", parts[0])),
                b'j' => out.push_str(&format!("{:03}", parts[7] + 1)),
                b'a' => out.push_str(["Sun","Mon","Tue","Wed","Thu","Fri","Sat"][(parts[6].rem_euclid(7)) as usize]),
                b'%' => out.push('%'),
                _ => { out.push('%'); out.push(b[i] as char); }
            }
        } else {
            out.push(b[i] as char);
        }
        i += 1;
    }
    let bytes = out.as_bytes();
    let n = bytes.len().min(max.saturating_sub(1));
    core::ptr::copy_nonoverlapping(bytes.as_ptr(), s, n);
    *s.add(n) = 0;
    n
}
#[no_mangle] pub unsafe extern "C" fn _strptime(_s: *const u8, _fmt: *const u8, _tm: *mut u8) -> *mut u8 {
    // No full parser: report failure (callers fall back to their defaults).
    core::ptr::null_mut()
}
#[no_mangle] pub unsafe extern "C" fn _difftime(a: i64, b: i64) -> f64 { (a - b) as f64 }
#[no_mangle] pub unsafe extern "C" fn ___fpclassifyd(x: f64) -> i32 {
    // Darwin fpclassify codes: FP_NAN=1, FP_INFINITE=2, FP_ZERO=3, FP_SUBNORMAL=4, FP_NORMAL=5.
    let bits = x.to_bits();
    let exp = ((bits >> 52) & 0x7ff) as i32;
    let frac = bits & 0x000f_ffff_ffff_ffff;
    if exp == 0x7ff { return if frac != 0 { 1 } else { 2 }; }
    if exp == 0 { return if frac == 0 { 3 } else { 4 }; }
    5
}

#[no_mangle] pub unsafe extern "C" fn _access(path: *const u8, mode: i32) -> i32 {
    let p = crate::tmp_redirect::map_cstr(path);
    if p.is_null() { return -1; }
    let ps = core::ffi::CStr::from_ptr(p as *const i8).to_string_lossy();
    darwulator_hostsys::host().file_access(&ps, mode)
}

#[no_mangle] pub unsafe extern "C" fn __os_log_error_impl(_log: *mut u8, _dso: *mut u8, _fmt: *const u8, _buf: *const u8, _size: u32) {}
#[no_mangle] pub unsafe extern "C" fn __os_log_impl(_log: *mut u8, _dso: *mut u8, _fmt: *const u8, _buf: *const u8, _size: u32) {}
#[no_mangle] pub unsafe extern "C" fn __os_log_debug_impl(_log: *mut u8, _dso: *mut u8, _fmt: *const u8, _buf: *const u8, _size: u32) {}
#[no_mangle] pub unsafe extern "C" fn __os_log_fault_impl(_log: *mut u8, _dso: *mut u8, _fmt: *const u8, _buf: *const u8, _size: u32) {}
#[no_mangle] pub unsafe extern "C" fn _os_log_type_enabled(_log: *mut u8, _ty: u8) -> u8 { 0 }
#[no_mangle] pub unsafe extern "C" fn _arc4random_uniform(upper: u32) -> u32 {
    if upper == 0 { return 0; }
    let mut b = [0u8; 4];
    _arc4random_buf(b.as_mut_ptr(), 4);
    u32::from_le_bytes(b) % upper
}
#[no_mangle] pub unsafe extern "C" fn _getxattr(p: *const u8, n: *const u8, v: *mut u8, s: usize, pos: u32, opts: i32) -> isize { crate::watch_shims::dw_xattr_get(p, n, v, s, pos, opts) }
#[no_mangle] pub unsafe extern "C" fn _removexattr(p: *const u8, n: *const u8, opts: i32) -> i32 { crate::watch_shims::dw_xattr_remove(p, n, opts) }
#[no_mangle] pub unsafe extern "C" fn _setxattr(p: *const u8, n: *const u8, v: *const u8, s: usize, pos: u32, opts: i32) -> i32 { crate::watch_shims::dw_xattr_set(p, n, v, s, pos, opts) }
#[no_mangle] pub unsafe extern "C" fn _listxattr(p: *const u8, buf: *mut u8, s: usize, opts: i32) -> isize { crate::watch_shims::dw_xattr_list(p, buf, s, opts) }
#[no_mangle] pub unsafe extern "C" fn _mkdtemp(t: *mut u8) -> *mut u8 {
    if t.is_null() { return core::ptr::null_mut(); }
    let tmpl = core::ffi::CStr::from_ptr(t as *const i8).to_string_lossy().into_owned();
    match darwulator_hostsys::host().mkdtemp(&tmpl) {
        Some(p) => {
            let bytes = p.as_bytes();
            if bytes.len() + 1 > 256 { return core::ptr::null_mut(); }
            core::ptr::copy_nonoverlapping(bytes.as_ptr(), t, bytes.len());
            *t.add(bytes.len()) = 0;
            t
        }
        None => core::ptr::null_mut(),
    }
}
#[no_mangle] pub unsafe extern "C" fn _statfs(_p: *const u8, _buf: *mut u8) -> i32 { -1 }
#[export_name = "_statfs$INODE64"]
pub unsafe extern "C" fn _statfs_inode64(_p: *const u8, _buf: *mut u8) -> i32 { -1 }
#[no_mangle] pub unsafe extern "C" fn _SMJobSubmit(_domain: *const u8, _job: *mut u8, _out: *mut u8) -> i32 { -1 }
#[no_mangle] pub unsafe extern "C" fn _SMJobRemove(_domain: *const u8, _label: *const u8, _auth: *mut u8, _wait: u8, _out: *mut u8) -> i32 { -1 }
#[no_mangle] pub static mut _kSMDomainSystemLaunchd: *const c_void = core::ptr::null();
#[no_mangle] pub static mut _kSMDomainUserLaunchd: *const c_void = core::ptr::null();

// ---- Swift overlay FORCE_LOAD symbols (data, referenced by every Swift app) ----
#[export_name = "__swift_FORCE_LOAD_$_swiftAVFoundation"]
pub static mut FL_swiftAVFoundation: u8 = 0;
#[export_name = "__swift_FORCE_LOAD_$_swiftCoreAudio"]
pub static mut FL_swiftCoreAudio: u8 = 0;
#[export_name = "__swift_FORCE_LOAD_$_swiftCoreFoundation"]
pub static mut FL_swiftCoreFoundation: u8 = 0;
#[export_name = "__swift_FORCE_LOAD_$_swiftCoreImage"]
pub static mut FL_swiftCoreImage: u8 = 0;
#[export_name = "__swift_FORCE_LOAD_$_swiftCoreMIDI"]
pub static mut FL_swiftCoreMIDI: u8 = 0;
#[export_name = "__swift_FORCE_LOAD_$_swiftDispatch"]
pub static mut FL_swiftDispatch: u8 = 0;
#[export_name = "__swift_FORCE_LOAD_$_swiftFoundation"]
pub static mut FL_swiftFoundation: u8 = 0;
#[export_name = "__swift_FORCE_LOAD_$_swiftIOKit"]
pub static mut FL_swiftIOKit: u8 = 0;
#[export_name = "__swift_FORCE_LOAD_$_swiftMetal"]
pub static mut FL_swiftMetal: u8 = 0;
#[export_name = "__swift_FORCE_LOAD_$_swiftOSLog"]
pub static mut FL_swiftOSLog: u8 = 0;
#[export_name = "__swift_FORCE_LOAD_$_swiftObjectiveC"]
pub static mut FL_swiftObjectiveC: u8 = 0;
#[export_name = "__swift_FORCE_LOAD_$_swiftQuartzCore"]
pub static mut FL_swiftQuartzCore: u8 = 0;
#[export_name = "__swift_FORCE_LOAD_$_swiftSpatial"]
pub static mut FL_swiftSpatial: u8 = 0;
#[export_name = "__swift_FORCE_LOAD_$_swiftUniformTypeIdentifiers"]
pub static mut FL_swiftUniformTypeIdentifiers: u8 = 0;
#[export_name = "__swift_FORCE_LOAD_$_swiftXPC"]
pub static mut FL_swiftXPC: u8 = 0;
#[export_name = "__swift_FORCE_LOAD_$_swiftos"]
pub static mut FL_swiftos: u8 = 0;
#[export_name = "__swift_FORCE_LOAD_$_swiftsimd"]
pub static mut FL_swiftsimd: u8 = 0;
#[export_name = "__swift_FORCE_LOAD_$_swiftAppKit"]
pub static mut FL_swiftAppKit: u8 = 0;
#[export_name = "__swift_FORCE_LOAD_$_swiftCoreGraphics"]
pub static mut FL_swiftCoreGraphics: u8 = 0;
#[export_name = "__swift_FORCE_LOAD_$_swiftCoreData"]
pub static mut FL_swiftCoreData: u8 = 0;

/// ___sincos_stret(theta, sin*, cos*): x86_64 Darwin's sincos helper.
#[no_mangle] pub unsafe extern "C" fn ___sincos_stret(theta: f64, s: *mut f64, c: *mut f64) {
    if !s.is_null() { *s = darwulator_hostsys::host().math_sin(theta); }
    if !c.is_null() { *c = darwulator_hostsys::host().math_cos(theta); }
}

/// _pthread_atfork(prepare, parent, child): register callbacks; we never call
/// fork handlers in practice, store and accept (used by xh's runtime init).
#[no_mangle] pub unsafe extern "C" fn _pthread_atfork(_prep: *mut u8, _parent: *mut u8, _child: *mut u8) -> i32 { 0 }

#[no_mangle] pub extern "C" fn _cbrt(x: f64) -> f64 { x.cbrt() }
#[no_mangle] pub extern "C" fn _cbrtf(x: f32) -> f32 { x.cbrt() }
#[no_mangle] pub extern "C" fn _rint(x: f64) -> f64 { x.round_ties_even() }
#[no_mangle] pub extern "C" fn _rintf(x: f32) -> f32 { x.round_ties_even() }
#[no_mangle] pub extern "C" fn _atan(x: f64) -> f64 { x.atan() }
#[no_mangle] pub extern "C" fn _asin(x: f64) -> f64 { x.asin() }
#[no_mangle] pub extern "C" fn _acos(x: f64) -> f64 { x.acos() }

#[no_mangle] pub unsafe extern "C" fn ___sincosf_stret(theta: f32, s: *mut f32, c: *mut f32) {
    if !s.is_null() { *s = darwulator_hostsys::host().math_sin(theta as f64) as f32; }
    if !c.is_null() { *c = darwulator_hostsys::host().math_cos(theta as f64) as f32; }
}

// fortified/checked string helpers (Darwin libSystem exports these; Rust's cc
// crate forwards to __strlcat_chk/__strlcpy_chk/etc.)
#[no_mangle] pub unsafe extern "C" fn ___strlcat_chk(dst: *mut u8, src: *const u8, dstsize: usize, _dstlen: usize) -> usize {
    let mut dlen = 0usize; while dlen < dstsize && *dst.add(dlen) != 0 { dlen += 1; }
    if dlen == dstsize { return dstsize + { let mut n = 0usize; while *src.add(n) != 0 { n += 1; } n }; }
    let mut i = 0usize; while dstsize > dlen + 1 && *src.add(i) != 0 { *dst.add(dlen) = *src.add(i); dlen += 1; i += 1; }
    *dst.add(dlen) = 0;
    dlen + { let mut n = 0usize; while *src.add(i + n) != 0 { n += 1; } n }
}
#[no_mangle] pub unsafe extern "C" fn ___strlcpy_chk(dst: *mut u8, src: *const u8, dstsize: usize, _srcsize: usize) -> usize {
    let mut n = 0usize; while *src.add(n) != 0 { n += 1; }
    if dstsize > 0 {
        let cpy = n.min(dstsize - 1);
        core::ptr::copy_nonoverlapping(src, dst, cpy);
        *dst.add(cpy) = 0;
    }
    n
}

#[no_mangle] pub extern "C" fn _acosf(x: f32) -> f32 { x.acos() }
#[no_mangle] pub extern "C" fn _asinf(x: f32) -> f32 { x.asin() }
#[no_mangle] pub extern "C" fn _atanf(x: f32) -> f32 { x.atan() }
#[no_mangle] pub extern "C" fn _atan2f(y: f32, x: f32) -> f32 { y.atan2(x) }
#[no_mangle] pub extern "C" fn _hypotf(x: f32, y: f32) -> f32 { (x * x + y * y).sqrt() }
#[no_mangle] pub extern "C" fn _sinhf(x: f32) -> f32 { (x.exp() - (-x).exp()) / 2.0 }
#[no_mangle] pub extern "C" fn _coshf(x: f32) -> f32 { (x.exp() + (-x).exp()) / 2.0 }

// macOS filesystem control (clonefile/fcntl); zellij/tokio uses F_PREALLOCATE/GETPATH.
#[no_mangle] pub unsafe extern "C" fn _fsctl(_fd: i32, _req: u64, _data: *mut u8, _flags: u32) -> i32 { -1 }

#[no_mangle] pub unsafe extern "C" fn _fstatfs(_fd: i32, _buf: *mut u8) -> i32 { -1 }
#[export_name = "_fstatfs$INODE64"]
pub unsafe extern "C" fn _fstatfs_inode64(_fd: i32, _buf: *mut u8) -> i32 { -1 }

#[no_mangle] pub unsafe extern "C" fn _futimes(_fd: i32, _times: *const c_void) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _tcdrain(_fd: i32) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _tcflush(_fd: i32, _q: i32) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _tcgetpgrp(_fd: i32) -> i32 { 1 }

#[no_mangle] pub unsafe extern "C" fn _getgrnam(_name: *const u8) -> *mut u8 { core::ptr::null_mut() }
#[no_mangle] pub unsafe extern "C" fn _gethostuuid(_buf: *mut u8, _ts: *const c_void) -> i32 { -1 }
#[no_mangle] pub unsafe extern "C" fn _host_processor_info(_host: u32, _flavor: i32, _cnt: *mut u32, _info: *mut *mut u8, _oic: *mut u32) -> i32 { -1 }
#[no_mangle] pub unsafe extern "C" fn _login_tty(_fd: i32) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _openpty(_am: *mut i32, _as_: *mut i32, _name: *mut u8, _t: *const u8, _w: *const u8) -> i32 { -1 }
#[no_mangle] pub unsafe extern "C" fn _malloc_create_zone(_start: usize, _flags: u32) -> *mut u8 { 1 as *mut u8 }
#[no_mangle] pub unsafe extern "C" fn _malloc_set_zone_name(_zone: *mut u8, _name: *const u8) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _malloc_zone_free(_zone: *mut u8, _p: *mut u8) { darwulator_hostsys::host().heap_free(_p); }
#[no_mangle] pub unsafe extern "C" fn _malloc_zone_malloc(_zone: *mut u8, size: usize) -> *mut u8 { darwulator_hostsys::host().heap_alloc(size) }
#[no_mangle] pub unsafe extern "C" fn _malloc_zone_realloc(_zone: *mut u8, _p: *mut u8, size: usize) -> *mut u8 { darwulator_hostsys::host().heap_realloc(_p, size) }
#[no_mangle] pub extern "C" fn _random() -> i64 { 1 }
#[no_mangle] pub extern "C" fn _srandomdev() -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _strcspn(s: *const u8, rej: *const u8) -> usize {
    let mut i = 0usize;
    while *s.add(i) != 0 {
        let c = *s.add(i);
        let mut j = 0usize;
        loop {
            let r = *rej.add(j);
            if r == 0 { break; }
            if r == c { return i; }
            j += 1;
        }
        i += 1;
    }
    i
}
#[no_mangle] pub unsafe extern "C" fn _symlinkat(target: *const u8, dirfd: i32, linkpath: *const u8) -> i32 {
    (target, dirfd, linkpath); -1
}
#[no_mangle] pub unsafe extern "C" fn _setattrlist(_p: *const u8, _a: *mut u8, _v: *mut u8, _l: usize, _o: u32) -> i32 { -1 }
#[no_mangle] pub unsafe extern "C" fn _proc_listallpids(_buf: *mut i32, _n: i32) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _proc_pidpath(_pid: i32, _buf: *mut u8, _size: u32) -> i32 { 0 }


// ---- P3.1: real cross-process XPC transport (AF_UNIX SOCK_STREAM) ----------
// Frames are u32 little-endian length + payload.  Socket path:
//   $DW_XPC_DIR/dw-xpc-<name>.sock   (default /tmp)
// The service name is sanitized (anything outside [A-Za-z0-9._-] -> '_').
fn dw_xpc_path(name: &[u8], out: &mut [u8; 256]) -> usize {
    let dir = unsafe {
        let mut p = crate::libc_extra::_getenv(b"DW_XPC_DIR\0".as_ptr());
        if p.is_null() { p = crate::libc_extra::_getenv(b"TMPDIR\0".as_ptr()); }
        if p.is_null() { b"/tmp".as_slice() } else { cbytes(p) }
    };
    let mut n = 0usize;
    for &b in dir { if n < 240 { out[n] = b; n += 1; } }
    for &b in b"/dw-xpc-" { if n < 248 { out[n] = b; n += 1; } }
    for &b in name {
        let c = if b.is_ascii_alphanumeric() || b == b'.' || b == b'_' || b == b'-' { b } else { b'_' };
        if n < 249 { out[n] = c; n += 1; }
    }
    for &b in b".sock" { if n < 255 { out[n] = b; n += 1; } }
    out[n] = 0;
    n
}
fn dw_xpc_sockaddr(path: &[u8]) -> ([u8; 110], u32) {
    // Linux sockaddr_un: sa_family (u16 LE = 1), sun_path[108]
    let mut sa = [0u8; 110];
    sa[0] = 1; sa[1] = 0;
    let n = path.len().min(107);
    sa[2..2 + n].copy_from_slice(&path[..n]);
    sa[2 + n] = 0;
    (sa, (2 + n + 1) as u32)
}
fn dw_xpc_write_all(fd: i32, data: &[u8]) -> bool {
    let mut off = 0usize;
    while off < data.len() {
        let r = unsafe { darwulator_hostsys::host().net_send(fd, data[off..].as_ptr(), data.len() - off, 0) };
        if r <= 0 { return false; }
        off += r as usize;
    }
    true
}
fn dw_xpc_read_all(fd: i32, buf: &mut [u8]) -> bool {
    let mut off = 0usize;
    while off < buf.len() {
        let r = unsafe { darwulator_hostsys::host().net_recv(fd, buf[off..].as_mut_ptr(), buf.len() - off, 0) };
        if r <= 0 { return false; }
        off += r as usize;
    }
    true
}

/// Listen on the Unix socket for `name`; returns the listening fd (>=0) or -1.
#[no_mangle] pub unsafe extern "C" fn dw_xpc_listen(name: *const u8) -> i32 {
    let mut path = [0u8; 256];
    let n = dw_xpc_path(cbytes(name), &mut path);
    // remove a stale socket via the host shim (host_gate forbids direct std::fs)
    if let Ok(ps) = core::str::from_utf8(&path[..n]) {
        let _ = darwulator_hostsys::host().file_unlink(ps);
    }
    let fd = darwulator_hostsys::host().net_socket(1 /* AF_UNIX */, 1 /* SOCK_STREAM */, 0);
    if fd < 0 { return -2; }
    let (sa, sl) = dw_xpc_sockaddr(&path[..n]);
    if darwulator_hostsys::host().net_bind(fd, sa.as_ptr() as *const c_void, sl) < 0 { return -3; }
    if darwulator_hostsys::host().net_listen(fd, 8) < 0 { return -4; }
    fd
}
/// Accept one connection on a listening fd (blocking); returns conn fd or -1.
#[no_mangle] pub unsafe extern "C" fn dw_xpc_accept(listen_fd: i32) -> i32 {
    let mut la = [0u8; 16];
    let mut ll: u32 = 16;
    darwulator_hostsys::host().net_accept(listen_fd, la.as_mut_ptr() as *mut c_void, &mut ll)
}
/// Send one framed message to the service `name` (connects, writes, closes).
/// Returns payload bytes sent, or -1 if no listener is reachable.
#[no_mangle] pub unsafe extern "C" fn dw_xpc_send(name: *const u8, data: *const u8, len: usize) -> i32 {
    let mut path = [0u8; 256];
    let n = dw_xpc_path(cbytes(name), &mut path);
    let fd = darwulator_hostsys::host().net_socket(1, 1, 0);
    if fd < 0 { return -1; }
    let (sa, sl) = dw_xpc_sockaddr(&path[..n]);
    if darwulator_hostsys::host().net_connect(fd, sa.as_ptr() as *const c_void, sl) < 0 { return -1; }
    let payload = if data.is_null() || len == 0 { &[][..] } else { core::slice::from_raw_parts(data, len) };
    let mut frame = Vec::with_capacity(4 + len);
    frame.extend_from_slice(&(len as u32).to_le_bytes());
    frame.extend_from_slice(payload);
    let ok = dw_xpc_write_all(fd, &frame);
    let _ = darwulator_hostsys::host().file_close(fd);
    if ok { len as i32 } else { -1 }
}
/// Read one framed message from a connected fd into `buf`; returns payload
/// length, or -1 on EOF/error, or -2 if the payload exceeds cap.
#[no_mangle] pub unsafe extern "C" fn dw_xpc_recv(conn_fd: i32, buf: *mut u8, cap: usize) -> i32 {
    let mut hdr = [0u8; 4];
    if !dw_xpc_read_all(conn_fd, &mut hdr) { return -1; }
    let len = u32::from_le_bytes(hdr) as usize;
    if len > cap { return -2; }
    if len > 0 && !buf.is_null() {
        let slice = core::slice::from_raw_parts_mut(buf, len);
        if !dw_xpc_read_all(conn_fd, slice) { return -1; }
    }
    len as i32
}
/// Send a framed message on an already-connected fd (server reply path).
#[no_mangle] pub unsafe extern "C" fn dw_xpc_send_fd(conn_fd: i32, data: *const u8, len: usize) -> i32 {
    let payload = if data.is_null() || len == 0 { &[][..] } else { core::slice::from_raw_parts(data, len) };
    let mut frame = Vec::with_capacity(4 + len);
    frame.extend_from_slice(&(len as u32).to_le_bytes());
    frame.extend_from_slice(payload);
    if dw_xpc_write_all(conn_fd, &frame) { len as i32 } else { -1 }
}
/// Round-trip request/response on the service `name`: send request, read one
/// framed reply into `buf`.  Returns reply length, or -1 on failure.
#[no_mangle] pub unsafe extern "C" fn dw_xpc_call(name: *const u8, req: *const u8, req_len: usize, buf: *mut u8, cap: usize) -> i32 {
    let mut path = [0u8; 256];
    let n = dw_xpc_path(cbytes(name), &mut path);
    let fd = darwulator_hostsys::host().net_socket(1, 1, 0);
    if fd < 0 { return -1; }
    let (sa, sl) = dw_xpc_sockaddr(&path[..n]);
    if darwulator_hostsys::host().net_connect(fd, sa.as_ptr() as *const c_void, sl) < 0 { return -1; }
    let payload = if req.is_null() || req_len == 0 { &[][..] } else { core::slice::from_raw_parts(req, req_len) };
    let mut frame = Vec::with_capacity(4 + req_len);
    frame.extend_from_slice(&(req_len as u32).to_le_bytes());
    frame.extend_from_slice(payload);
    if !dw_xpc_write_all(fd, &frame) { let _ = darwulator_hostsys::host().file_close(fd); return -1; }
    let r = dw_xpc_recv(fd, buf, cap);
    let _ = darwulator_hostsys::host().file_close(fd);
    r
}
#[no_mangle] pub unsafe extern "C" fn dw_xpc_close(fd: i32) { let _ = darwulator_hostsys::host().file_close(fd); }
