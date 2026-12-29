#![allow(dead_code, improper_ctypes_definitions, clashing_extern_declarations, unused_imports, dangling_pointers_from_locals)]
//! Broader Darwin libc symbols needed by libswiftCore.dylib (stdio, strings,
//! math, pthread/TLS, Mach port stubs, blocks, compiler builtins).

use core::ffi::c_void;
use crate::varargs;

extern "C" {
    fn write(fd: i32, buf: *const u8, len: usize) -> isize;
    fn malloc(size: usize) -> *mut u8;
    fn calloc(n: usize, size: usize) -> *mut u8;
    fn free(p: *mut u8);
    fn realloc(p: *mut u8, size: usize) -> *mut u8;
    fn memcpy(dst: *mut u8, src: *const u8, n: usize) -> *mut u8;
    fn memmove(dst: *mut u8, src: *const u8, n: usize) -> *mut u8;
    fn memset(dst: *mut u8, c: i32, n: usize) -> *mut u8;
    fn memcmp(a: *const u8, b: *const u8, n: usize) -> i32;
    fn memchr(s: *const u8, c: i32, n: usize) -> *mut u8;
    fn strlen(s: *const u8) -> usize;
    fn strcmp(a: *const u8, b: *const u8) -> i32;
    fn strncmp(a: *const u8, b: *const u8, n: usize) -> i32;
    fn strchr(s: *const u8, c: i32) -> *mut u8;
    fn strrchr(s: *const u8, c: i32) -> *mut u8;
    fn strdup(s: *const u8) -> *mut u8;
    fn strtol(s: *const u8, end: *mut *mut u8, base: i32) -> i64;
    fn strtoll(s: *const u8, end: *mut *mut u8, base: i32) -> i64;
    fn getenv(name: *const u8) -> *mut u8;
    fn abort() -> !;
    fn getpid() -> i32;
    fn isatty(fd: i32) -> i32;
    fn sched_yield() -> i32;
    fn sysconf(name: i32) -> i64;
    fn pthread_self() -> usize;
    fn __errno_location() -> *mut i32;
    fn clock_gettime(clk: i32, ts: *mut c_void) -> i32;
}

extern "C" { fn open(path: *const u8, flags: i32, ...) -> i32; fn close(fd: i32) -> i32; fn read(fd: i32, buf: *mut u8, len: usize) -> isize; fn lseek(fd: i32, off: i64, whence: i32) -> i64; }

#[no_mangle] pub unsafe extern "C" fn _open(path: *const u8, flags: i32, mode: i32) -> i32 { open(crate::tmp_redirect::map_cstr(path), crate::cxx_shims::darwin_open_flags(flags), mode) }
#[no_mangle] pub unsafe extern "C" fn _close(fd: i32) -> i32 { close(fd) }
#[no_mangle] pub unsafe extern "C" fn _read(fd: i32, buf: *mut u8, len: usize) -> isize { read(fd, buf, len) }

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
        let n = write(fd, ptr.add(off), total - off);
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
        last = read(fd, ptr.add(off), total - off);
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
    if fd > 2 { close(fd); dw_stream_clear(fd); }
    0
}
#[no_mangle] pub unsafe extern "C" fn _fseek(s: *mut u8, off: i64, whence: i32) -> i32 {
    if lseek(dw_file_fd(s), off, whence) < 0 { -1 } else { 0 }
}
#[no_mangle] pub unsafe extern "C" fn _ftell(s: *mut u8) -> i64 { lseek(dw_file_fd(s), 0, 1) }
#[no_mangle] pub unsafe extern "C" fn _rewind(s: *mut u8) { lseek(dw_file_fd(s), 0, 0); }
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
    let fd = open(crate::tmp_redirect::map_cstr(path), crate::cxx_shims::darwin_open_flags(flags), 0o666);
    if fd < 0 { core::ptr::null_mut() } else { dw_stream_clear(fd); fd as isize as *mut u8 }
}
#[no_mangle] pub unsafe extern "C" fn _fputs(s: *const u8, stream: *mut u8) -> i32 {
    let n = strlen(s);
    if write(dw_file_fd(stream), s, n) == n as isize { 0 } else { -1 }
}
#[no_mangle] pub unsafe extern "C" fn _putc(c: i32, stream: *mut u8) -> i32 {
    let b = c as u8;
    write(dw_file_fd(stream), &b, 1);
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

#[no_mangle] pub extern "C" fn _memchr(s: *const u8, c: i32, n: usize) -> *mut u8 { unsafe { memchr(s, c, n) } }
#[no_mangle] pub extern "C" fn _strcmp(a: *const u8, b: *const u8) -> i32 { unsafe { strcmp(a, b) } }
#[no_mangle] pub extern "C" fn _strncmp(a: *const u8, b: *const u8, n: usize) -> i32 { unsafe { strncmp(a, b, n) } }
#[no_mangle] pub extern "C" fn _strchr(s: *const u8, c: i32) -> *mut u8 { unsafe { strchr(s, c) } }
#[no_mangle] pub extern "C" fn _strrchr(s: *const u8, c: i32) -> *mut u8 { unsafe { strrchr(s, c) } }
#[no_mangle] pub extern "C" fn _strdup(s: *const u8) -> *mut u8 { unsafe { strdup(s) } }
#[no_mangle] pub extern "C" fn _strtol(s: *const u8, end: *mut *mut u8, base: i32) -> i64 { unsafe { strtol(s, end, base) } }
#[no_mangle] pub extern "C" fn _strtoll(s: *const u8, end: *mut *mut u8, base: i32) -> i64 { unsafe { strtoll(s, end, base) } }
#[no_mangle] pub extern "C" fn _bzero(dst: *mut u8, n: usize) { unsafe { memset(dst, 0, n); } }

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
        let a = malloc((n + 1) * core::mem::size_of::<*mut u8>()) as *mut *mut u8;
        for (i, s) in v.iter().enumerate() {
            let mut b = s.as_bytes().to_vec(); b.push(0);
            let p = malloc(b.len());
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
        let v = malloc((n + 1) * core::mem::size_of::<*mut u8>()) as *mut *mut u8;
        for (i, a) in args.iter().enumerate() {
            let mut b = a.as_bytes().to_vec();
            b.push(0);
            let p = malloc(b.len());
            core::ptr::copy_nonoverlapping(b.as_ptr(), p, b.len());
            *v.add(i) = p;
        }
        *v.add(n) = core::ptr::null_mut();
        ARGC = n as i32;
        ARGV = v;
        // Real envp array built from the host environment, so getenv()/posix_spawn
        // /Rust std::env all see PATH, HOME, TMPDIR, ... (Darwin _environ points
        // at this NULL-terminated array).
        extern "C" { static environ: *const *const u8; }
        let mut cnt = 0usize;
        while !environ.is_null() && !(*environ.add(cnt)).is_null() { cnt += 1; }
        let ev = malloc((cnt + 1) * core::mem::size_of::<*mut u8>()) as *mut *mut u8;
        for i in 0..cnt {
            let src = *environ.add(i);
            let mut l = 0usize; while *src.add(l) != 0 { l += 1; }
            let p = malloc(l + 1);
            core::ptr::copy_nonoverlapping(src, p, l + 1);
            *ev.add(i) = p;
        }
        *ev.add(cnt) = core::ptr::null_mut();
        _environ = ev;
    }
}
#[no_mangle] pub extern "C" fn _getenv(name: *const u8) -> *mut u8 { unsafe { getenv(name) } }
#[no_mangle] pub extern "C" fn _isatty(fd: i32) -> i32 { unsafe { isatty(fd) } }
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
            if spins > 100000 { extern "C" { fn sched_yield() -> i32; } sched_yield(); spins = 0; }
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

#[no_mangle] pub extern "C" fn ___error() -> *mut i32 { unsafe { __errno_location() } }
#[no_mangle] pub extern "C" fn _sigaction(_sig: i32, _act: *const u8, _old: *mut u8) -> i32 { 0 }
#[no_mangle] pub extern "C" fn _signal(_sig: i32, _h: usize) -> usize { 0 }
#[no_mangle] pub extern "C" fn _sigaltstack(_ss: *const u8, _old: *mut u8) -> i32 { 0 }
/// Real waitpid: posix_spawn (just, hyperfine, ...) waits for its child.
#[no_mangle] pub unsafe extern "C" fn _waitpid(pid: i32, status: *mut i32, opts: i32) -> i32 {
    extern "C" { fn waitpid(pid: i32, status: *mut i32, opts: i32) -> i32; }
    waitpid(pid, status, opts)
}
// _posix_spawn is implemented in libc_extra2 (real fork/exec).
#[no_mangle] pub extern "C" fn ___stack_chk_fail() -> ! { unsafe { abort() } }
#[no_mangle] pub static mut ___stack_chk_guard: u64 = 0x595e9fbd94fda701;

// ---- dl ----


// ---- pthread TLS (per-host-thread) ----

const MAX_KEYS: usize = 512;
thread_local! {
    static KEY_VALS: core::cell::RefCell<[usize; MAX_KEYS]> = const { core::cell::RefCell::new([0; MAX_KEYS]) };
}
#[no_mangle] pub extern "C" fn _pthread_self() -> usize { unsafe { pthread_self() } }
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

// ---- math (delegate to host libm; same SysV ABI) ----

extern "C" {
    fn sin(x: f64) -> f64; fn sinf(x: f32) -> f32; fn cos(x: f64) -> f64; fn cosf(x: f32) -> f32;
    fn tan(x: f64) -> f64; fn tanf(x: f32) -> f32;
    fn exp(x: f64) -> f64; fn expf(x: f32) -> f32; fn exp2(x: f64) -> f64; fn exp2f(x: f32) -> f32;
    fn log(x: f64) -> f64; fn logf(x: f32) -> f32; fn log2(x: f64) -> f64; fn log2f(x: f32) -> f32;
    fn log10(x: f64) -> f64; fn log10f(x: f32) -> f32;
    fn fmod(x: f64, y: f64) -> f64; fn fmodf(x: f32, y: f32) -> f32;
    fn fma(x: f64, y: f64, z: f64) -> f64; fn fmaf(x: f32, y: f32, z: f32) -> f32;
    fn remainder(x: f64, y: f64) -> f64; fn remainderf(x: f32, y: f32) -> f32;
    fn floor(x: f64) -> f64; fn floorf(x: f32) -> f32; fn ceil(x: f64) -> f64; fn ceilf(x: f32) -> f32;
    fn truncl(x: f64) -> f64; fn roundl(x: f64) -> f64; fn nearbyintl(x: f64) -> f64; fn rintl(x: f64) -> f64;
}
macro_rules! math1 { ($name:ident, $host:ident, $t:ty) => {
    #[no_mangle] pub extern "C" fn $name(x: $t) -> $t { unsafe { $host(x) } }
}; }
macro_rules! math2 { ($name:ident, $host:ident, $t:ty) => {
    #[no_mangle] pub extern "C" fn $name(x: $t, y: $t) -> $t { unsafe { $host(x, y) } }
}; }
math1!(_sin, sin, f64); math1!(_sinf, sinf, f32); math1!(_sinl, sin, f64);
math1!(_cos, cos, f64); math1!(_cosf, cosf, f32); math1!(_cosl, cos, f64);
math1!(_exp, exp, f64); math1!(_expf, expf, f32); math1!(_expl, exp, f64);
math1!(_exp2, exp2, f64); math1!(_exp2f, exp2f, f32); math1!(_exp2l, exp2, f64);
math1!(_log, log, f64); math1!(_logf, logf, f32); math1!(_logl, log, f64);
math1!(_log2, log2, f64); math1!(_log2f, log2f, f32); math1!(_log2l, log2, f64);


math1!(_log10, log10, f64); math1!(_log10f, log10f, f32); math1!(_log10l, log10, f64);
math1!(_ceill, ceil, f64); math1!(_floorl, floor, f64); math1!(_truncl, truncl, f64);
math1!(_roundl, roundl, f64); math1!(_nearbyintl, nearbyintl, f64); math1!(_rintl, rintl, f64);
math2!(_fmod, fmod, f64); math2!(_fmodf, fmodf, f32); math2!(_fmodl, fmod, f64);
math2!(_remainder, remainder, f64); math2!(_remainderf, remainderf, f32); math2!(_remainderl, remainder, f64);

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
        extern "C" { fn objc_retain(o: *mut u8) -> *mut u8; }
        objc_retain(obj);
    }
    *dest = obj;
}
#[no_mangle] pub unsafe extern "C" fn __Block_object_dispose(obj: *mut u8, flags: i32) {
    let is_obj = (flags & 3) != 0 || (flags & 16) != 0;
    let is_block = (flags & 7) == 7 || (flags & 32) != 0;
    if !obj.is_null() && (is_obj || is_block) {
        extern "C" { fn objc_release(o: *mut u8); }
        objc_release(obj);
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
    let p = malloc(size + 16) as *mut u8;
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
    free(p);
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
#[no_mangle] pub extern "C" fn __Znwm(n: usize) -> *mut u8 { unsafe { malloc(n) } }
#[no_mangle] pub extern "C" fn __Znam(n: usize) -> *mut u8 { unsafe { malloc(n) } }
#[no_mangle] pub extern "C" fn __ZdlPvm(p: *mut u8, _n: usize) { unsafe { free(p) } }
#[no_mangle] pub extern "C" fn __ZdlPv(p: *mut u8) { unsafe { free(p) } }
#[no_mangle] pub extern "C" fn __ZdaPv(p: *mut u8) { unsafe { free(p) } }

// C++ std::string ABI v1 layout (libc++): { long cap_and_flags, long size, char* data }
// with short-string flag bit in first byte >= 0x80. These shims back the few
// libswiftCore runtime uses (crash reporting, demangling).
#[no_mangle] pub unsafe extern "C" fn _ZNSt3__112basic_stringIcNS_11char_traitsIcEENS_9allocatorIcEEE6appendEPKc(s: *mut [u64; 3], c: *const u8) -> *mut [u64; 3] {
    let len = strlen(c);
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
        memcpy(data.add(size), src, n);
        *(data.add(size + n)) = 0;
        if is_long { st[1] = (size + n) as u64; } else { st[0] = ((size + n) << 1) as u64; }
    } else {
        let ncap = ((size + n + 1) * 2).max(32);
        let nd = malloc(ncap);
        if !data.is_null() { memcpy(nd, data, size); }
        memcpy(nd.add(size), src, n);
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
extern "C" { fn malloc_usable_size(p: *mut u8) -> usize; }
unsafe fn libc_malloc_usable(p: *mut u8) -> usize { if p.is_null() { 0 } else { malloc_usable_size(p) } }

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
extern "C" { fn posix_memalign(memptr: *mut *mut u8, alignment: usize, size: usize) -> i32; }
/// Standard libSystem ABI: the pointer returned by posix_memalign MUST be
/// releasable with plain `free()`. Swift's `_swift_slowAlloc`/`_swift_slowDealloc`
/// rely on that, so delegate to the host allocator instead of returning an
/// offset interior pointer.
#[no_mangle] pub extern "C" fn _posix_memalign(out: *mut *mut u8, align: usize, size: usize) -> i32 {
    unsafe {
        if align < core::mem::size_of::<usize>() { return 22; }
        if align & (align - 1) != 0 { return 22; }
        let mut p: *mut u8 = core::ptr::null_mut();
        let rc = posix_memalign(&mut p, align, size);
        if rc != 0 { return rc; }
        *out = p;
        0
    }
}
#[inline(never)]
unsafe fn alloc_aligned(align: usize, size: usize) -> *mut u8 {
    let p = malloc(size + align + 8);
    if p.is_null() { return p; }
    let addr = p as usize + 8;
    let aligned = (addr + align - 1) & !(align - 1);
    let r = aligned as *mut u8;
    *(r.sub(8) as *mut usize) = p as usize;
    r
}
#[no_mangle] pub unsafe extern "C" fn _free_aligned(p: *mut u8) { if !p.is_null() { let orig = *(p.sub(8) as *mut usize) as *mut u8; free(orig); } }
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
    let n = strlen(c);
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
    let alen = strlen(a);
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
#[no_mangle] pub unsafe extern "C" fn _fma(x: f64, y: f64, z: f64) -> f64 { fma(x, y, z) }
#[no_mangle] pub unsafe extern "C" fn _fmaf(x: f32, y: f32, z: f32) -> f32 { fmaf(x, y, z) }
#[no_mangle] pub unsafe extern "C" fn _fmal(x: f64, y: f64, z: f64) -> f64 { fma(x, y, z) }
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
    extern "C" { fn mmap(addr: *mut u8, len: usize, prot: i32, flags: i32, fd: i32, off: i64) -> *mut u8; }
    let sz: usize = 64 << 20;
    let mem = mmap(core::ptr::null_mut(), sz, 3 /* RW */, 0x22 /* PRIVATE|ANON */, -1, 0);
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
static mut GS_SCRATCH: [u8; 65536] = [0; 65536];
#[no_mangle] pub unsafe extern "C" fn dw_init_gs_base() {
    extern "C" { fn syscall(num: i64, ...) -> i64; }
    // SYS_arch_prctl = 158, ARCH_SET_GS = 0x1001
    let base = (&raw mut GS_SCRATCH) as usize;
    syscall(158, 0x1001i64, base);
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

#[no_mangle] pub extern "C" fn _pow(x: f64, y: f64) -> f64 { x.powf(y) }
#[no_mangle] pub extern "C" fn _powf(x: f32, y: f32) -> f32 { x.powf(y) }
#[no_mangle] pub extern "C" fn _sqrt(x: f64) -> f64 { x.sqrt() }
#[no_mangle] pub extern "C" fn _sqrtf(x: f32) -> f32 { x.sqrt() }
#[no_mangle] pub extern "C" fn _cbrt(x: f64) -> f64 { x.cbrt() }
#[no_mangle] pub extern "C" fn _cbrtf(x: f32) -> f32 { x.cbrt() }
#[no_mangle] pub extern "C" fn _tan(x: f64) -> f64 { x.tan() }
#[no_mangle] pub extern "C" fn _tanf(x: f32) -> f32 { x.tan() }
#[no_mangle] pub extern "C" fn _rint(x: f64) -> f64 { x.round_ties_even() }
#[no_mangle] pub extern "C" fn _rintf(x: f32) -> f32 { x.round_ties_even() }
#[no_mangle] pub extern "C" fn _fabs(x: f64) -> f64 { x.abs() }
#[no_mangle] pub extern "C" fn _fabsf(x: f32) -> f32 { x.abs() }
#[no_mangle] pub extern "C" fn _floor(x: f64) -> f64 { x.floor() }
#[no_mangle] pub extern "C" fn _floorf(x: f32) -> f32 { x.floor() }
#[no_mangle] pub extern "C" fn _ceil(x: f64) -> f64 { x.ceil() }
#[no_mangle] pub extern "C" fn _ceilf(x: f32) -> f32 { x.ceil() }


#[no_mangle] pub extern "C" fn _atan(x: f64) -> f64 { x.atan() }
#[no_mangle] pub extern "C" fn _asin(x: f64) -> f64 { x.asin() }
#[no_mangle] pub extern "C" fn _acos(x: f64) -> f64 { x.acos() }
#[no_mangle] pub extern "C" fn _atan2(y: f64, x: f64) -> f64 { y.atan2(x) }

#[no_mangle] pub extern "C" fn _round(x: f64) -> f64 { x.round() }


// ---- time / math / printf shims used by libduktape (vendored) -----------
extern "C" {
    fn gettimeofday(tv: *mut c_void, tz: *mut c_void) -> i32;
    fn localtime_r(t: *const i64, tm: *mut u8) -> *mut u8;
    fn gmtime_r(t: *const i64, tm: *mut u8) -> *mut u8;
    fn mktime(tm: *mut u8) -> i64;
    fn strftime(s: *mut u8, max: usize, fmt: *const u8, tm: *const u8) -> usize;
    fn strptime(s: *const u8, fmt: *const u8, tm: *mut u8) -> *mut u8;
    fn difftime(a: i64, b: i64) -> f64;
    // __fpclassifyd is a libm function in glibc: compute it directly instead.
}
#[no_mangle] pub unsafe extern "C" fn _gettimeofday(tv: *mut c_void, tz: *mut c_void) -> i32 {
    // Darwin timeval is 16 bytes {i64 sec; i32 usec; ...}: glibc layout matches on x86_64.
    gettimeofday(tv, tz)
}
#[no_mangle] pub unsafe extern "C" fn _localtime_r(t: *const i64, tm: *mut u8) -> *mut u8 { localtime_r(t, tm) }
#[no_mangle] pub unsafe extern "C" fn _gmtime_r(t: *const i64, tm: *mut u8) -> *mut u8 { gmtime_r(t, tm) }
#[no_mangle] pub unsafe extern "C" fn _mktime(tm: *mut u8) -> i64 { mktime(tm) }
#[no_mangle] pub unsafe extern "C" fn _strftime(s: *mut u8, max: usize, fmt: *const u8, tm: *const u8) -> usize { strftime(s, max, fmt, tm) }
#[no_mangle] pub unsafe extern "C" fn _strptime(s: *const u8, fmt: *const u8, tm: *mut u8) -> *mut u8 { strptime(s, fmt, tm) }
#[no_mangle] pub unsafe extern "C" fn _difftime(a: i64, b: i64) -> f64 { difftime(a, b) }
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
    extern "C" { fn access(path: *const u8, mode: i32) -> i32; }
    access(crate::tmp_redirect::map_cstr(path), mode)
}
