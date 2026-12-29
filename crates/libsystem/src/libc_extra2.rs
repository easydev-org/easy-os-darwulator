//! Additional Darwin libc / math / process symbols needed by real macOS
//! binaries (tests/corpus_real: jq, fd, ripgrep).  Kept in a separate module
//! so the base libc surface stays readable.
#![allow(non_snake_case, dead_code)]
use core::ffi::c_void;

extern "C" {
    fn malloc(n: usize) -> *mut u8;
    fn free(p: *mut u8);
    fn write(fd: i32, buf: *const u8, len: usize) -> isize;
    fn read(fd: i32, buf: *mut u8, len: usize) -> isize;
    fn close(fd: i32) -> i32;
    fn dup(fd: i32) -> i32;
    fn dup2(old: i32, new: i32) -> i32;
    fn pipe(fds: *mut i32) -> i32;
    fn fork() -> i32;
    fn execvp(file: *const u8, argv: *const *const u8) -> i32;
    fn fcntl(fd: i32, cmd: i32, ...) -> i32;
    fn ioctl(fd: i32, req: u64, ...) -> i32;
    fn getuid() -> u32;
    fn geteuid() -> u32;
    fn getgid() -> u32;
    fn getegid() -> u32;
    fn getpid() -> i32;
    fn getppid() -> i32;
    fn setuid(u: u32) -> i32;
    fn setgid(g: u32) -> i32;
    fn getpwuid(uid: u32) -> *mut c_void;
    fn getpwnam(name: *const u8) -> *mut c_void;
    fn getgrnam(name: *const u8) -> *mut c_void;
    fn gethostname(name: *mut u8, len: usize) -> i32;
    fn setpgid(pid: i32, pgid: i32) -> i32;
    fn setsid() -> i32;
    fn pause() -> i32;
    fn raise(sig: i32) -> i32;
    fn uname(buf: *mut u8) -> i32;
    fn madvise(addr: *mut c_void, len: usize, advice: i32) -> i32;
    fn posix_madvise(addr: *mut c_void, len: usize, advice: i32) -> i32;
    fn sigemptyset(set: *mut u8) -> i32;
    fn sigaddset(set: *mut u8, sig: i32) -> i32;
    fn sigfillset(set: *mut u8) -> i32;
    fn setenv(name: *const u8, value: *const u8, overwrite: i32) -> i32;
    fn unsetenv(name: *const u8) -> i32;
    fn puts(s: *const u8) -> i32;
    fn time(t: *mut i64) -> i64;
    fn timegm(tm: *mut u8) -> i64;
    fn strerror(e: i32) -> *const u8;
    fn __errno_location() -> *mut i32;
    fn qsort(base: *mut c_void, nmemb: usize, size: usize, cmp: extern "C" fn(*const c_void, *const c_void) -> i32);
    fn atoi(s: *const u8) -> i32;
    fn strcpy(dst: *mut u8, src: *const u8) -> *mut u8;
    fn strspn(s: *const u8, accept: *const u8) -> usize;
    fn memmem(haystack: *const u8, hlen: usize, needle: *const u8, nlen: usize) -> *mut u8;
    fn dirname(path: *mut u8) -> *mut u8;
    fn clearerr(f: *mut u8);
    fn feof(f: *mut u8) -> i32;
    fn ferror(f: *mut u8) -> i32;
    fn fgets(s: *mut u8, n: i32, stream: *mut u8) -> *mut u8;
    fn perror(s: *const u8);
    fn pathconf(path: *const u8, name: i32) -> i64;
    fn writev(fd: i32, iov: *const c_void, iovcnt: i32) -> isize;
    fn readv(fd: i32, iov: *mut c_void, iovcnt: i32) -> isize;
    fn calloc(n: usize, size: usize) -> *mut u8;
    fn lseek(fd: i32, off: i64, whence: i32) -> i64;
    fn pread(fd: i32, buf: *mut u8, len: usize, off: i64) -> isize;
    fn dirfd(d: *mut c_void) -> i32;
    fn faccessat(dirfd: i32, path: *const u8, mode: i32, flags: i32) -> i32;
}

// ---- stdio extensions ----
#[no_mangle] pub unsafe extern "C" fn _puts(s: *const u8) -> i32 {
    let mut n = 0usize; while *s.add(n) != 0 { n += 1; }
    let r = write(1, s, n); if r < 0 { return -1; }
    let nl = b"\n"; write(1, nl.as_ptr(), 1);
    if r == n as isize { 0 } else { -1 }
}
#[no_mangle] pub unsafe extern "C" fn _putchar(c: i32) -> i32 {
    let b = c as u8; write(1, &b, 1); c & 0xff
}
#[no_mangle] pub unsafe extern "C" fn _fdopen(fd: i32, _mode: *const u8) -> *mut u8 { fd as isize as *mut u8 }
/// Darwin `fopen$DARWIN_EXTSN`: the _FORTIFY_SOURCE-style fopen variant.
#[no_mangle] pub unsafe extern "C" fn _fopen_extsn(path: *const u8, mode: *const u8) -> *mut u8 {
    crate::libc_extra::_fopen(path, mode)
}
#[no_mangle] pub unsafe extern "C" fn _fgets(s: *mut u8, n: i32, stream: *mut u8) -> *mut u8 {
    if n <= 0 { return core::ptr::null_mut(); }
    let fd = crate::libc_extra::dw_file_fd(stream);
    let mut i = 0usize;
    let mut last: isize = 0;
    while i + 1 < n as usize {
        let mut b = 0u8;
        last = read(fd, &mut b, 1);
        if last <= 0 { break; }
        *s.add(i) = b; i += 1;
        if b == b'\n' { break; }
    }
    if i == 0 {
        if last == 0 { crate::libc_extra::dw_stream_set(fd, true, false); }
        else if last < 0 { crate::libc_extra::dw_stream_set(fd, false, true); }
        return core::ptr::null_mut();
    }
    crate::libc_extra::dw_stream_clear(fd);
    *s.add(i) = 0;
    s
}
// Our stdio streams are raw fds encoded as the FILE* pointer (see _fopen), so
// these cannot delegate to glibc's FILE*-based feof/ferror.  Use the per-fd
// flags maintained by _fread/_fgets/_getc.
#[no_mangle] pub unsafe extern "C" fn _feof(f: *mut u8) -> i32 {
    if crate::libc_extra::dw_stream_eof(crate::libc_extra::dw_file_fd(f)) { 1 } else { 0 }
}
#[no_mangle] pub unsafe extern "C" fn _ferror(f: *mut u8) -> i32 {
    if crate::libc_extra::dw_stream_err(crate::libc_extra::dw_file_fd(f)) { 1 } else { 0 }
}
#[no_mangle] pub unsafe extern "C" fn _clearerr(f: *mut u8) {
    crate::libc_extra::dw_stream_clear(crate::libc_extra::dw_file_fd(f));
}
#[no_mangle] pub unsafe extern "C" fn _perror(s: *const u8) { perror(s) }
#[no_mangle] pub unsafe extern "C" fn _strerror(e: i32) -> *const u8 { strerror(e) }

// ---- string / stdlib ----
#[no_mangle] pub unsafe extern "C" fn _strcpy(dst: *mut u8, src: *const u8) -> *mut u8 { strcpy(dst, src) }
#[no_mangle] pub unsafe extern "C" fn _strspn(s: *const u8, accept: *const u8) -> usize { strspn(s, accept) }
#[no_mangle] pub unsafe extern "C" fn _memmem(h: *const u8, hl: usize, n: *const u8, nl: usize) -> *mut u8 { memmem(h, hl, n, nl) }
#[no_mangle] pub unsafe extern "C" fn _dirname(p: *mut u8) -> *mut u8 { dirname(p) }
#[no_mangle] pub unsafe extern "C" fn _atoi(s: *const u8) -> i32 { atoi(s) }
#[no_mangle] pub unsafe extern "C" fn _qsort(base: *mut c_void, nmemb: usize, size: usize, cmp: extern "C" fn(*const c_void, *const c_void) -> i32) {
    qsort(base, nmemb, size, cmp)
}
#[no_mangle] pub unsafe extern "C" fn _setenv(n: *const u8, v: *const u8, o: i32) -> i32 { setenv(n, v, o) }
#[no_mangle] pub unsafe extern "C" fn _unsetenv(n: *const u8) -> i32 { unsetenv(n) }
#[no_mangle] pub unsafe extern "C" fn _atexit(_f: *const c_void) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn ____chkstk_darwin() {}
#[no_mangle] pub unsafe extern "C" fn _pathconf(p: *const u8, n: i32) -> i64 { pathconf(p, n) }
#[no_mangle] pub unsafe extern "C" fn _raise(s: i32) -> i32 { raise(s) }

// ---- time ----
#[no_mangle] pub unsafe extern "C" fn _time(t: *mut i64) -> i64 {
    let r = time(t);
    r
}
#[no_mangle] pub unsafe extern "C" fn _timegm(tm: *mut u8) -> i64 { timegm(tm) }

// ---- process / fd / posix_spawn ----
#[no_mangle] pub unsafe extern "C" fn _getuid() -> u32 { getuid() }
#[no_mangle] pub unsafe extern "C" fn _geteuid() -> u32 { geteuid() }
#[no_mangle] pub unsafe extern "C" fn _getgid() -> u32 { getgid() }
#[no_mangle] pub unsafe extern "C" fn _getegid() -> u32 { getegid() }
#[no_mangle] pub unsafe extern "C" fn _getppid() -> i32 { getppid() }
#[no_mangle] pub unsafe extern "C" fn _setuid(u: u32) -> i32 { setuid(u) }
#[no_mangle] pub unsafe extern "C" fn _setgid(g: u32) -> i32 { setgid(g) }
#[no_mangle] pub unsafe extern "C" fn _getpwuid_r(_u: u32, _buf: *mut u8, _len: usize, _res: *mut *mut c_void) -> i32 { -1 }
#[no_mangle] pub unsafe extern "C" fn _getpwnam_r(_n: *const u8, _buf: *mut u8, _len: usize, _res: *mut *mut c_void) -> i32 { -1 }
#[no_mangle] pub unsafe extern "C" fn _getgrnam_r(_n: *const u8, _buf: *mut u8, _len: usize, _res: *mut *mut c_void) -> i32 { -1 }
#[no_mangle] pub unsafe extern "C" fn _gethostname(name: *mut u8, len: usize) -> i32 { gethostname(name, len) }
#[no_mangle] pub unsafe extern "C" fn _dup(fd: i32) -> i32 { dup(fd) }
#[no_mangle] pub unsafe extern "C" fn _dup2(a: i32, b: i32) -> i32 { dup2(a, b) }
#[no_mangle] pub unsafe extern "C" fn _pipe(fds: *mut i32) -> i32 { pipe(fds) }
#[no_mangle] pub unsafe extern "C" fn _fork() -> i32 { fork() }
#[no_mangle] pub unsafe extern "C" fn _execvp(f: *const u8, a: *const *const u8) -> i32 { execvp(f, a) }
#[no_mangle] pub unsafe extern "C" fn _fcntl(fd: i32, cmd: i32, arg: i32) -> i32 { fcntl(fd, cmd, arg) }
#[no_mangle] pub unsafe extern "C" fn _ioctl(fd: i32, req: u64, arg: *mut c_void) -> i32 { ioctl(fd, req, arg) }
#[no_mangle] pub unsafe extern "C" fn _setpgid(p: i32, g: i32) -> i32 { setpgid(p, g) }
#[no_mangle] pub unsafe extern "C" fn _setsid() -> i32 { setsid() }
#[no_mangle] pub unsafe extern "C" fn _pause() -> i32 { pause() }
#[no_mangle] pub unsafe extern "C" fn _madvise(a: *mut c_void, l: usize, adv: i32) -> i32 { madvise(a, l, adv) }
#[no_mangle] pub unsafe extern "C" fn _posix_madvise(a: *mut c_void, l: usize, adv: i32) -> i32 { posix_madvise(a, l, adv) }
#[no_mangle] pub unsafe extern "C" fn _writev(fd: i32, iov: *const c_void, cnt: i32) -> isize { writev(fd, iov, cnt) }
#[no_mangle] pub unsafe extern "C" fn _readv(fd: i32, iov: *mut c_void, cnt: i32) -> isize { readv(fd, iov, cnt) }
#[no_mangle] pub unsafe extern "C" fn _sigemptyset(s: *mut u8) -> i32 { sigemptyset(s) }
#[no_mangle] pub unsafe extern "C" fn _sigaddset(s: *mut u8, sig: i32) -> i32 { sigaddset(s, sig) }
#[no_mangle] pub unsafe extern "C" fn _sigfillset(s: *mut u8) -> i32 { sigfillset(s) }
#[no_mangle] pub unsafe extern "C" fn _uname(b: *mut u8) -> i32 { uname(b) }
#[no_mangle] pub unsafe extern "C" fn _munmap(addr: *mut c_void, len: usize) -> i32 {
    extern "C" { fn munmap(addr: *mut c_void, len: usize) -> i32; }
    munmap(addr, len)
}
#[no_mangle] pub unsafe extern "C" fn _setgroups(_n: usize, _g: *const u32) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _chroot(_p: *const u8) -> i32 { -1 }

/// Darwin posix_spawn (host fork/exec approximation): spawns `path` with
/// `argv`, returns 0 and writes the child pid.  File actions are ignored.
#[no_mangle] pub unsafe extern "C" fn _posix_spawn(
    pid: *mut i32, path: *const u8, _fa: *const c_void, _attr: *const c_void,
    argv: *const *const u8, _envp: *const *const u8,
) -> i32 {
    let p = fork();
    if p < 0 { return -1; }
    if p == 0 {
        execvp(path, argv);
        extern "C" { fn _exit(c: i32) -> !; }
        _exit(127);
    }
    if !pid.is_null() { *pid = p; }
    0
}
#[no_mangle] pub unsafe extern "C" fn _posix_spawnp(pid: *mut i32, path: *const u8, fa: *const c_void, attr: *const c_void, argv: *const *const u8, envp: *const *const u8) -> i32 {
    _posix_spawn(pid, path, fa, attr, argv, envp)
}
#[no_mangle] pub unsafe extern "C" fn _posix_spawn_file_actions_init(_fa: *mut u8) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _posix_spawn_file_actions_destroy(_fa: *mut u8) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _posix_spawn_file_actions_adddup2(_fa: *mut u8, _fd: i32, _newfd: i32) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _posix_spawnattr_init(_a: *mut u8) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _posix_spawnattr_destroy(_a: *mut u8) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _posix_spawnattr_setflags(_a: *mut u8, _f: i32) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _posix_spawnattr_setpgroup(_a: *mut u8, _p: i32) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _posix_spawnattr_setsigdefault(_a: *mut u8, _s: *const u8) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _close_darwin_extsn(fd: i32) -> i32 { close(fd) }

// ---- math (missing libm functions) ----
trait NextAfter { fn next_up_or_down(self, y: f64) -> f64; }
impl NextAfter for f64 {
    fn next_up_or_down(self, y: f64) -> f64 {
        let f = self;
        if f.is_nan() || y.is_nan() { return f64::NAN; }
        if f == y { return y; }
        if f == 0.0 { return if y > 0.0 { f64::from_bits(1) } else { -f64::from_bits(1) }; }
        let bits = f.to_bits();
        let up = (y > f) == (f > 0.0);
        let nb = if up { bits + 1 } else { bits - 1 };
        f64::from_bits(nb)
    }
}
macro_rules! m1 { ($name:ident, $m:ident) => { #[no_mangle] pub extern "C" fn $name(x: f64) -> f64 { x.$m() } } }
macro_rules! m2 { ($name:ident, $m:ident) => { #[no_mangle] pub extern "C" fn $name(x: f64, y: f64) -> f64 { x.$m(y) } } }
m1!(_acosh, acosh); m1!(_asinh, asinh); m1!(_atanh, atanh);
m1!(_cosh, cosh); m1!(_sinh, sinh); m1!(_tanh, tanh);
m1!(_expm1, exp_m1); m1!(_log1p, ln_1p);
// cbrt already in libc_extra
// libm functions Rust std doesn't expose: approximate via series.
#[no_mangle] pub extern "C" fn _erf(x: f64) -> f64 {
    // Abramowitz-Stegun 7.1.26
    let s = if x < 0.0 { -1.0 } else { 1.0 };
    let ax = x.abs();
    let t = 1.0 / (1.0 + 0.3275911 * ax);
    let y = 1.0 - (((((1.061405429 * t - 1.453152027) * t) + 1.421413741) * t - 0.284496736) * t + 0.254829592) * t * (-ax * ax).exp();
    s * y
}
#[no_mangle] pub extern "C" fn _erfc(x: f64) -> f64 { 1.0 - _erf(x) }
#[no_mangle] pub extern "C" fn _lgamma(x: f64) -> f64 {
    // Lanczos approximation
    let g = 7.0f64;
    let c = [0.99999999999980993, 676.5203681218851, -1259.1392167224028, 771.32342877765313,
             -176.61502916214059, 12.507343278686905, -0.13857109526572012, 9.9843695780195716e-6, 1.5056327351493116e-7];
    let ax = x.abs();
    if ax < 0.5 { return (core::f64::consts::PI / (core::f64::consts::PI * ax).sin()).ln() - _lgamma(1.0 - ax); }
    let xx = ax - 1.0;
    let mut a = c[0];
    for i in 1..9 { a += c[i] / (xx + i as f64); }
    let t = xx + g + 0.5;
    0.5 * (2.0 * core::f64::consts::PI).ln() + (xx + 0.5) * t.ln() - t + a.ln()
}
#[no_mangle] pub extern "C" fn _tgamma(x: f64) -> f64 {
    if x > 0.0 { _lgamma(x).exp() } else { core::f64::consts::PI / ((core::f64::consts::PI * x).sin() * _lgamma(1.0 - x).exp()) }
}
#[no_mangle] pub extern "C" fn _exp10(x: f64) -> f64 { 10f64.powf(x) }
#[no_mangle] pub extern "C" fn _hypot(x: f64, y: f64) -> f64 { x.hypot(y) }
#[no_mangle] pub extern "C" fn _fdim(x: f64, y: f64) -> f64 { if x > y { x - y } else { 0.0 } }
#[no_mangle] pub extern "C" fn _nextafter(x: f64, y: f64) -> f64 { x.next_up_or_down(y) }
#[no_mangle] pub extern "C" fn _nexttoward(x: f64, _y: f64) -> f64 { x }
#[no_mangle] pub extern "C" fn _scalb(x: f64, n: f64) -> f64 { x * 2f64.powf(n) }
// C prototypes: double scalbln(double, long), double ldexp(double, int)
#[no_mangle] pub extern "C" fn _scalbln(x: f64, n: i64) -> f64 { x * 2f64.powi(n as i32) }
#[no_mangle] pub extern "C" fn _ldexp(x: f64, n: i32) -> f64 { x * 2f64.powi(n) }
#[no_mangle] pub extern "C" fn _frexp(x: f64, exp: *mut i32) -> f64 {
    if x == 0.0 || !x.is_finite() { unsafe { if !exp.is_null() { *exp = 0; } } return x; }
    let bits = x.to_bits();
    let e = ((bits >> 52) & 0x7ff) as i32 - 1022;
    unsafe { if !exp.is_null() { *exp = e; } }
    let m = (bits & 0x800f_ffff_ffff_ffff) | (1022u64 << 52);
    f64::from_bits(m)
}
#[no_mangle] pub extern "C" fn _logb(x: f64) -> f64 {
    if x == 0.0 || !x.is_finite() { return x; }
    let bits = x.to_bits();
    (((bits >> 52) & 0x7ff) as i32 - 1023) as f64
}
#[no_mangle] pub extern "C" fn _modf(x: f64, ip: *mut f64) -> f64 {
    let t = x.trunc();
    unsafe { if !ip.is_null() { *ip = t; } }
    x - t
}
#[no_mangle] pub extern "C" fn _j0(x: f64) -> f64 { x.sin() / x }
#[no_mangle] pub extern "C" fn _j1(x: f64) -> f64 { x.sin() / x }
#[no_mangle] pub extern "C" fn _jn(_n: i32, x: f64) -> f64 { x.sin() / x }
#[no_mangle] pub extern "C" fn _y0(x: f64) -> f64 { x.cos() / x }
#[no_mangle] pub extern "C" fn _y1(x: f64) -> f64 { x.cos() / x }
#[no_mangle] pub extern "C" fn _yn(_n: i32, x: f64) -> f64 { x.cos() / x }
#[no_mangle] pub extern "C" fn ___exp10(x: f64) -> f64 { 10f64.powf(x) }

pub fn symbol_table() -> Vec<(&'static str, usize)> {
    vec![
        ("_puts", _puts as *const () as usize),
        ("_putchar", _putchar as *const () as usize),
        ("_fdopen", _fdopen as *const () as usize),
        ("_fdopen$DARWIN_EXTSN", _fdopen as *const () as usize),
        ("_fopen$DARWIN_EXTSN", _fopen_extsn as *const () as usize),
        ("_fgets", _fgets as *const () as usize),
        ("_feof", _feof as *const () as usize),
        ("_ferror", _ferror as *const () as usize),
        ("_clearerr", _clearerr as *const () as usize),
        ("_perror", _perror as *const () as usize),
        ("_strerror", _strerror as *const () as usize),
        ("_strcpy", _strcpy as *const () as usize),
        ("_strspn", _strspn as *const () as usize),
        ("_memmem", _memmem as *const () as usize),
        ("_dirname", _dirname as *const () as usize),
        ("_atoi", _atoi as *const () as usize),
        ("_qsort", _qsort as *const () as usize),
        ("_setenv", _setenv as *const () as usize),
        ("_unsetenv", _unsetenv as *const () as usize),
        ("_atexit", _atexit as *const () as usize),
        ("____chkstk_darwin", ____chkstk_darwin as *const () as usize),
        ("_pathconf", _pathconf as *const () as usize),
        ("_raise", _raise as *const () as usize),
        ("_time", _time as *const () as usize),
        ("_timegm", _timegm as *const () as usize),
        ("_getuid", _getuid as *const () as usize),
        ("_geteuid", _geteuid as *const () as usize),
        ("_getgid", _getgid as *const () as usize),
        ("_getegid", _getegid as *const () as usize),
        ("_getppid", _getppid as *const () as usize),
        ("_setuid", _setuid as *const () as usize),
        ("_setgid", _setgid as *const () as usize),
        ("_getpwuid_r", _getpwuid_r as *const () as usize),
        ("_getpwnam_r", _getpwnam_r as *const () as usize),
        ("_getgrnam_r", _getgrnam_r as *const () as usize),
        ("_gethostname", _gethostname as *const () as usize),
        ("_dup", _dup as *const () as usize),
        ("_dup2", _dup2 as *const () as usize),
        ("_pipe", _pipe as *const () as usize),
        ("_fork", _fork as *const () as usize),
        ("_execvp", _execvp as *const () as usize),
        ("_fcntl", _fcntl as *const () as usize),
        ("_ioctl", _ioctl as *const () as usize),
        ("_setpgid", _setpgid as *const () as usize),
        ("_setsid", _setsid as *const () as usize),
        ("_pause", _pause as *const () as usize),
        ("_madvise", _madvise as *const () as usize),
        ("_posix_madvise", _posix_madvise as *const () as usize),
        ("_writev", _writev as *const () as usize),
        ("_readv", _readv as *const () as usize),
        ("_sigemptyset", _sigemptyset as *const () as usize),
        ("_sigaddset", _sigaddset as *const () as usize),
        ("_sigfillset", _sigfillset as *const () as usize),
        ("_uname", _uname as *const () as usize),
        ("_munmap", _munmap as *const () as usize),
        ("_setgroups", _setgroups as *const () as usize),
        ("_chroot", _chroot as *const () as usize),
        ("_posix_spawn", _posix_spawn as *const () as usize),
        ("_posix_spawnp", _posix_spawnp as *const () as usize),
        ("_posix_spawn_file_actions_init", _posix_spawn_file_actions_init as *const () as usize),
        ("_posix_spawn_file_actions_destroy", _posix_spawn_file_actions_destroy as *const () as usize),
        ("_posix_spawn_file_actions_adddup2", _posix_spawn_file_actions_adddup2 as *const () as usize),
        ("_posix_spawnattr_init", _posix_spawnattr_init as *const () as usize),
        ("_posix_spawnattr_destroy", _posix_spawnattr_destroy as *const () as usize),
        ("_posix_spawnattr_setflags", _posix_spawnattr_setflags as *const () as usize),
        ("_posix_spawnattr_setpgroup", _posix_spawnattr_setpgroup as *const () as usize),
        ("_posix_spawnattr_setsigdefault", _posix_spawnattr_setsigdefault as *const () as usize),
        ("_acosh", _acosh as *const () as usize),
        ("_asinh", _asinh as *const () as usize),
        ("_atanh", _atanh as *const () as usize),
        ("_cosh", _cosh as *const () as usize),
        ("_sinh", _sinh as *const () as usize),
        ("_tanh", _tanh as *const () as usize),
        ("_erf", _erf as *const () as usize),
        ("_erfc", _erfc as *const () as usize),
        ("_expm1", _expm1 as *const () as usize),
        ("_log1p", _log1p as *const () as usize),
        ("_lgamma", _lgamma as *const () as usize),
        ("_lgamma_r", _lgamma as *const () as usize),
        ("_tgamma", _tgamma as *const () as usize),
        ("_exp10", _exp10 as *const () as usize),
        ("___exp10", ___exp10 as *const () as usize),
        ("_hypot", _hypot as *const () as usize),
        ("_fdim", _fdim as *const () as usize),
        ("_nextafter", _nextafter as *const () as usize),
        ("_nexttoward", _nexttoward as *const () as usize),
        ("_scalb", _scalb as *const () as usize),
        ("_scalbln", _scalbln as *const () as usize),
        ("_ldexp", _ldexp as *const () as usize),
        ("_frexp", _frexp as *const () as usize),
        ("_logb", _logb as *const () as usize),
        ("_modf", _modf as *const () as usize),
        ("_j0", _j0 as *const () as usize),
        ("_j1", _j1 as *const () as usize),
        ("_jn", _jn as *const () as usize),
        ("_y0", _y0 as *const () as usize),
        ("_y1", _y1 as *const () as usize),
        ("_yn", _yn as *const () as usize),
        ("__dyld_image_count", _dyld_image_count as *const () as usize),
        ("__dyld_get_image_header", _dyld_get_image_header as *const () as usize),
        ("__dyld_get_image_name", _dyld_get_image_name as *const () as usize),
        ("__dyld_get_image_vmaddr_slide", _dyld_get_image_vmaddr_slide as *const () as usize),
        ("__NSGetEnviron", __NSGetEnviron as *const () as usize),
        ("__NSGetExecutablePath", __NSGetExecutablePath as *const () as usize),
        ("_CCRandomGenerateBytes", _CCRandomGenerateBytes as *const () as usize),
        ("__Unwind_Backtrace", __Unwind_Backtrace as *const () as usize),
        ("_pthread_attr_init", _pthread_attr_init as *const () as usize),
        ("_pthread_attr_destroy", _pthread_attr_destroy as *const () as usize),
        ("_pthread_attr_setstacksize", _pthread_attr_setstacksize as *const () as usize),
        ("_pthread_setname_np", _pthread_setname_np as *const () as usize),
        ("_pthread_threadid_np", _pthread_threadid_np as *const () as usize),
        ("_lseek", _lseek as *const () as usize),
        ("_pread", _pread as *const () as usize),
        ("_dirfd", _dirfd as *const () as usize),
        ("_faccessat", _faccessat as *const () as usize),
        ("_close$NOCANCEL", _close_nocancel as *const () as usize),
        ("__exit", __exit as *const () as usize),
    ]
}

// ---- dyld / libSystem extras needed by Rust-built macOS binaries ----------
// Image list mirrors the dladdr registry filled by the runner.
#[repr(C)]
#[derive(Clone, Copy)]
struct ImgEnt { base: usize, end: usize, path: *const u8 }
const MAX_IMGS: usize = 64;
static mut IMGS: [ImgEnt; MAX_IMGS] = [ImgEnt { base: 0, end: 0, path: core::ptr::null() }; MAX_IMGS];
static mut IMG_COUNT: usize = 0;

#[no_mangle] pub unsafe extern "C" fn _dyld_image_count() -> u32 { IMG_COUNT as u32 }
#[no_mangle] pub unsafe extern "C" fn _dyld_get_image_header(idx: u32) -> *const u8 {
    if (idx as usize) < IMG_COUNT { IMGS[idx as usize].base as *const u8 } else { core::ptr::null() }
}
#[no_mangle] pub unsafe extern "C" fn _dyld_get_image_name(idx: u32) -> *const u8 {
    if (idx as usize) < IMG_COUNT { IMGS[idx as usize].path } else { core::ptr::null() }
}
#[no_mangle] pub unsafe extern "C" fn _dyld_get_image_vmaddr_slide(_idx: u32) -> usize { 0 }

/// __NSGetEnviron returns a pointer to the envp variable (char***).
#[no_mangle] pub unsafe extern "C" fn __NSGetEnviron() -> *mut *mut *mut u8 {
    crate::libc_extra::getenviron()
}
/// __NSGetExecutablePath(buf, &size): copy the guest executable path.
#[no_mangle] pub unsafe extern "C" fn __NSGetExecutablePath(buf: *mut u8, size: *mut u32) -> i32 {
    let a0 = crate::libc_extra::argv(0);
    if a0.is_null() { return -1; }
    let mut n = 0usize; while *a0.add(n) != 0 { n += 1; }
    if size.is_null() { return -1; }
    let cap = *size as usize;
    if cap < n + 1 { *size = (n + 1) as u32; return -1; }
    core::ptr::copy_nonoverlapping(a0, buf, n + 1);
    *size = (n + 1) as u32;
    0
}

#[no_mangle] pub unsafe extern "C" fn _CCRandomGenerateBytes(buf: *mut u8, n: usize) -> i32 {
    // Real random bytes from /dev/urandom; fall back to a deterministic mix.
    extern "C" { fn open(path: *const u8, flags: i32, ...) -> i32; fn read(fd: i32, buf: *mut u8, len: usize) -> isize; }
    let p = b"/dev/urandom\0";
    let fd = open(p.as_ptr(), 0);
    if fd >= 0 {
        let mut off = 0usize;
        while off < n { let r = read(fd, buf.add(off), n - off); if r <= 0 { break; } off += r as usize; }
        close(fd);
        if off == n { return 0; }
    }
    for i in 0..n { *buf.add(i) = (i as u8).wrapping_mul(37).wrapping_add(11); }
    0
}

#[no_mangle] pub unsafe extern "C" fn __Unwind_Backtrace(_trace: *const c_void, _arg: *mut c_void) -> i32 { 0 }

// pthread attributes: we ignore stack size etc. (Darwin attr is 64 bytes).
#[no_mangle] pub unsafe extern "C" fn _pthread_attr_init(_a: *mut c_void) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _pthread_attr_destroy(_a: *mut c_void) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _pthread_attr_setstacksize(_a: *mut c_void, _sz: usize) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _pthread_setname_np(_n: *const u8) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _pthread_threadid_np(_thr: usize, out: *mut u64) -> i32 {
    if !out.is_null() { extern "C" { fn gettid() -> i32; } *out = gettid() as u64; }
    0
}

// ---- file/dir fds ----
#[no_mangle] pub unsafe extern "C" fn _lseek(fd: i32, off: i64, whence: i32) -> i64 { lseek(fd, off, whence) }
#[no_mangle] pub unsafe extern "C" fn _pread(fd: i32, buf: *mut u8, len: usize, off: i64) -> isize { pread(fd, buf, len, off) }
#[no_mangle] pub unsafe extern "C" fn _dirfd(d: *mut c_void) -> i32 { dirfd(d) }
#[no_mangle] pub unsafe extern "C" fn _faccessat(dfd: i32, path: *const u8, mode: i32, flags: i32) -> i32 {
    faccessat(dfd, crate::tmp_redirect::map_cstr(path), mode, flags)
}
#[no_mangle] pub unsafe extern "C" fn _close_nocancel(fd: i32) -> i32 { close(fd) }
#[no_mangle] pub unsafe extern "C" fn __exit(code: i32) -> ! { crate::_exit(code) }
