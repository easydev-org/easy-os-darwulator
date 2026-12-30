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
    fn chmod(path: *const u8, mode: u32) -> i32;
    fn fchown(fd: i32, uid: u32, gid: u32) -> i32;
    fn fsync(fd: i32) -> i32;
    fn mkdirat(dfd: i32, path: *const u8, mode: u32) -> i32;
    fn fchdir(fd: i32) -> i32;
    fn readlinkat(dfd: i32, path: *const u8, buf: *mut u8, sz: usize) -> isize;
    fn renameat(od: i32, op: *const u8, nd: i32, np: *const u8) -> i32;
    fn readlink(p: *const u8, buf: *mut u8, sz: usize) -> isize;
    fn pwrite(fd: i32, buf: *const u8, len: usize, off: i64) -> isize;
    fn kill(pid: i32, sig: i32) -> i32;
    fn execve(path: *const u8, argv: *const *const u8, envp: *const *const u8) -> i32;
    fn getrlimit(res: i32, rl: *mut u8) -> i32;
    fn setrlimit(res: i32, rl: *const u8) -> i32;
    fn wait4(pid: i32, status: *mut i32, opts: i32, ru: *mut c_void) -> i32;
    fn waitid(idtype: i32, id: i32, info: *mut u8, opts: i32) -> i32;
    fn getentropy(buf: *mut u8, len: usize) -> i32;
    fn strnlen(s: *const u8, n: usize) -> usize;
    fn strncasecmp(a: *const u8, b: *const u8, n: usize) -> i32;
    fn strncat(d: *mut u8, s: *const u8, n: usize) -> *mut u8;
    fn bsearch(key: *const c_void, base: *const c_void, n: usize, size: usize, cmp: extern "C" fn(*const c_void, *const c_void) -> i32) -> *mut c_void;
    fn sendfile(out: i32, inp: i32, off: *mut i64, cnt: usize) -> isize;
    fn recvmsg(fd: i32, msg: *mut u8, flags: i32) -> isize;
    fn sendmsg(fd: i32, msg: *const u8, flags: i32) -> isize;
    fn socketpair(domain: i32, ty: i32, proto: i32, sv: *mut i32) -> i32;
    fn pthread_sigmask(how: i32, set: *const u8, old: *mut u8) -> i32;
    fn mach_absolute_time() -> u64;
    fn clock_gettime(clk: i32, ts: *mut u8) -> i32;
    fn sysctl(name: *const i32, namelen: u32, oldp: *mut c_void, oldlenp: *mut usize, newp: *const c_void, newlen: usize) -> i32;
    fn gai_strerror(e: i32) -> *const u8;
    fn cfmakeraw(t: *mut u8);
    fn tcgetattr(fd: i32, t: *mut u8) -> i32;
    fn tcsetattr(fd: i32, opt: i32, t: *const u8) -> i32;

    fn munmap(addr: *mut c_void, len: usize) -> i32;
    fn _exit(c: i32) -> !;
    fn open(path: *const u8, flags: i32, ...) -> i32;
    fn gettid() -> i32;
    fn clock() -> i64;
    fn freopen(path: *const u8, mode: *const u8, stream: *mut u8) -> *mut u8;
    fn getsid(pid: i32) -> i32;
    fn if_nametoindex(name: *const u8) -> u32;
    fn localeconv() -> *mut u8;
    fn mkstemp(t: *mut u8) -> i32;
    fn mlock(addr: *mut c_void, len: usize) -> i32;
    fn munlock(addr: *mut c_void, len: usize) -> i32;
    fn pclose(stream: *mut u8) -> i32;
    fn popen(cmd: *const u8, mode: *const u8) -> *mut u8;
    fn setvbuf(stream: *mut u8, buf: *mut u8, mode: i32, sz: usize) -> i32;
    fn shm_open(name: *const u8, flags: i32, mode: u32) -> i32;
    fn shm_unlink(name: *const u8) -> i32;
    fn strcoll(a: *const u8, b: *const u8) -> i32;
    fn strpbrk(s: *const u8, accept: *const u8) -> *mut u8;
    fn system(cmd: *const u8) -> i32;
    fn tmpfile() -> *mut u8;
    fn getpgid(pid: i32) -> i32;
    fn mkfifo(path: *const u8, mode: u32) -> i32;
    fn select(nfds: i32, rfds: *mut u8, wfds: *mut u8, efds: *mut u8, tv: *mut u8) -> i32;
    fn linkat(od: i32, op: *const u8, nd: i32, np: *const u8, flags: i32) -> i32;
    fn pthread_key_delete(key: u32) -> i32;
    fn sleep(secs: u32) -> u32;
    fn umask(mask: u32) -> u32;
    fn flock(fd: i32, op: i32) -> i32;
    fn chown(p: *const u8, uid: u32, gid: u32) -> i32;
    fn utimes(p: *const u8, times: *const c_void) -> i32;
    fn getpgrp() -> i32;
    fn getrusage(who: i32, ru: *mut c_void) -> i32;
    fn getgrgid_r(gid: u32, grp: *mut c_void, buf: *mut u8, len: usize, res: *mut *mut c_void) -> i32;
    fn eventfd(initval: u32, flags: i32) -> i32;
    fn pthread_cond_wait(c: *mut c_void, m: *mut c_void) -> i32;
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
#[no_mangle] pub unsafe extern "C" fn _raise(s: i32) -> i32 { raise(crate::libc_extra::dw_d2l_sig(s)) }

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
/// Darwin fcntl: map the Darwin-only commands Rust/Go use for durable writes.
/// F_FULLFSYNC (51) -> fsync; F_NOCACHE (48) -> 0; F_GETPATH (50) -> /proc/self/fd.
#[no_mangle] pub unsafe extern "C" fn _fcntl(fd: i32, cmd: i32, arg: i32) -> i32 {
    match cmd {
        51 /* F_FULLFSYNC */ => {  fsync(fd) }
        48 /* F_NOCACHE */ | 49 /* F_LOG2PHYS */ | 73 /* F_SETNOSIGPIPE */ => 0,
        // Darwin F_DUPFD_CLOEXEC = 67; Linux F_DUPFD_CLOEXEC = 1030.
        67 => { let r = fcntl(fd, 1030, arg); if r >= 0 { kq_dup_fd(fd, r); } r }
        // Darwin F_GETLK/F_SETLK/F_SETLKW: Linux values are 5/6/7 (Darwin 7/8/9).
        7 => fcntl(fd, 5, arg),
        8 => fcntl(fd, 6, arg),
        9 => fcntl(fd, 7, arg),
        // F_SETNOSIGPIPE: 0x43? not needed; generic F_GETFD/F_SETFD/F_GETFL/F_SETFL match.
        50 /* F_GETPATH */ => {
            let mut p = [0u8; 64];
            let pre = b"/proc/self/fd/";
            core::ptr::copy_nonoverlapping(pre.as_ptr(), p.as_mut_ptr(), pre.len());
            let mut v = fd; let mut i = 0usize;
            let mut digits = [0u8; 16];
            if v == 0 { digits[0] = b'0'; i = 1; }
            while v > 0 { digits[i] = b'0' + (v % 10) as u8; i += 1; v /= 10; }
            let mut j = 0; while j < i { p[pre.len() + j] = digits[i - 1 - j]; j += 1; }
            p[pre.len() + i] = 0;
            let n = readlink(p.as_ptr(), arg as *mut u8, 1024);
            if n < 0 { -1 } else { *(arg as *mut u8).add(n as usize) = 0; 0 }
        }
        _ => fcntl(fd, cmd, arg),
    }
}
/// Darwin ioctl: translate Darwin tty request codes to Linux ones so terminal
/// probes (fzf's TIOCGETA etc.) behave correctly; unknown Darwin request codes
/// are accepted as no-ops (tools probe capabilities).
#[no_mangle] pub unsafe extern "C" fn _ioctl(fd: i32, req: u64, arg: *mut c_void) -> i32 {
    // Darwin: TIOCGETA _IOR('t',19,termios72) = 0x40487413 -> Linux TCGETS 0x5401
    //         TIOCSETA  _IOW('t',20,..) = 0x80487414 -> TCSETS 0x5402,
    //         TIOCSETAW = 0x80487415 -> TCSETSW 0x5403, TIOCSETAF = 0x80487416 -> TCSETSF 0x5404,
    //         TIOCGWINSZ 0x40087468 -> 0x5413, TIOCSWINSZ 0x80087467 -> 0x5414
    let (lreq, map_ok) = match req {
        0x4048_7413 => (0x5401u64, true),
        0x8048_7414 => (0x5402, true),
        0x8048_7415 => (0x5403, true),
        0x8048_7416 => (0x5404, true),
        0x4008_7468 => (0x5413, true),
        0x8008_7467 => (0x5414, true),
        _ => (req, false),
    };
    if map_ok {
        // Darwin termios is 72 bytes (Linux 60); both start with c_iflag..c_cc.
        // Linux tcgetattr writes 60 bytes; give it a scratch buffer to avoid
        // overrunning the caller's 72-byte struct (it fits anyway).
        let r = ioctl(fd, lreq, arg);
        if r != 0 { return r; }
        return 0;
    }
    let r = ioctl(fd, req, arg);
    if r == -1 && req >= 0x2000_0000 { 0 } else { r }
}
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
        ("_chmod", _chmod as *const () as usize),
        ("_fchown", _fchown as *const () as usize),
        ("_fsync", _fsync as *const () as usize),
        ("_mkdirat", _mkdirat as *const () as usize),
        ("_fchdir", _fchdir as *const () as usize),
        ("_readlinkat", _readlinkat as *const () as usize),
        ("_renameat", _renameat as *const () as usize),
        ("_pwrite", _pwrite as *const () as usize),
        ("_kill", _kill as *const () as usize),
        ("_execve", _execve as *const () as usize),
        ("_getrlimit", _getrlimit as *const () as usize),
        ("_setrlimit", _setrlimit as *const () as usize),
        ("_wait4", _wait4 as *const () as usize),
        ("_waitid", _waitid as *const () as usize),
        ("_getentropy", _getentropy as *const () as usize),
        ("_strnlen", _strnlen as *const () as usize),
        ("_strncasecmp", _strncasecmp as *const () as usize),
        ("_strncat", _strncat as *const () as usize),
        ("___strncat_chk", ___strncat_chk as *const () as usize),
        ("_bsearch", _bsearch as *const () as usize),
        ("_sendfile", _sendfile as *const () as usize),
        ("_recvmsg", _recvmsg as *const () as usize),
        ("_sendmsg", _sendmsg as *const () as usize),
        ("_socketpair", _socketpair as *const () as usize),
        ("_pthread_sigmask", _pthread_sigmask as *const () as usize),
        ("_pthread_kill", _pthread_kill as *const () as usize),
        ("_gai_strerror", _gai_strerror as *const () as usize),
        ("_cfmakeraw", _cfmakeraw as *const () as usize),
        ("_tcgetattr", _tcgetattr as *const () as usize),
        ("_tcsetattr", _tcsetattr as *const () as usize),
        ("_pselect", _pselect as *const () as usize),
        ("_pselect$1050", _pselect as *const () as usize),
        ("_mach_absolute_time", _mach_absolute_time as *const () as usize),
        ("_mach_timebase_info", _mach_timebase_info as *const () as usize),
        ("_OSSpinLockLock", _OSSpinLockLock as *const () as usize),
        ("_OSSpinLockUnlock", _OSSpinLockUnlock as *const () as usize),
        ("_stat64", _stat64 as *const () as usize),
        ("_lstat64", _lstat64 as *const () as usize),
        ("_fstat64", _fstat64 as *const () as usize),
        ("_fstatat64", _fstatat64 as *const () as usize),
        ("_kqueue", _kqueue as *const () as usize),
        ("_kevent", _kevent as *const () as usize),
        ("_sysctlbyname", _sysctlbyname as *const () as usize),
        ("_sysctl", _sysctl as *const () as usize),
        ("_notify_is_valid_token", _notify_is_valid_token as *const () as usize),
        ("_xpc_date_create_from_current", _xpc_date_create_from_current as *const () as usize),
        ("_ptrace", _ptrace as *const () as usize),
        ("_proc_pid_rusage", _proc_pid_rusage as *const () as usize),
        ("_pthread_cond_timedwait_relative_np", _pthread_cond_timedwait_relative_np as *const () as usize),
        ("_pthread_attr_getstacksize", _pthread_attr_getstacksize as *const () as usize),
        ("_pthread_attr_setdetachstate", _pthread_attr_setdetachstate as *const () as usize),
        ("_confstr", _confstr as *const () as usize),
        ("_getpwnam", _getpwnam as *const () as usize),
        ("_flock", _flock as *const () as usize),
        ("_chown", _chown as *const () as usize),
        ("_utimes", _utimes as *const () as usize),
        ("_getpgrp", _getpgrp as *const () as usize),
        ("_getrusage", _getrusage as *const () as usize),
        ("_getgrgid_r", _getgrgid_r as *const () as usize),
        ("_setitimer", _setitimer as *const () as usize),
        ("_sigwait", _sigwait as *const () as usize),
        ("_mach_vm_region", _mach_vm_region as *const () as usize),
        ("_vm_page_size", vm_page_size_addr as *const () as usize),
        ("_proc_regionfilename", _proc_regionfilename as *const () as usize),
        ("_getpgid", _getpgid as *const () as usize),
        ("_mkfifo", _mkfifo as *const () as usize),
        ("_select", _select as *const () as usize),
        ("_select$1050", _select as *const () as usize),
        ("_linkat", _linkat as *const () as usize),
        ("_pthread_key_delete", _pthread_key_delete as *const () as usize),
        ("_sleep", _sleep as *const () as usize),
        ("_task_info", _task_info as *const () as usize),
        ("_umask", _umask as *const () as usize),
        ("_getattrlist", _getattrlist as *const () as usize),
        ("_getattrlistbulk", _getattrlistbulk as *const () as usize),
        ("_dlclose", _dlclose as *const () as usize),
        ("_clock", _clock as *const () as usize),
        ("_copyfile_state_get", _copyfile_state_get as *const () as usize),
        ("_fclonefileat", _fclonefileat as *const () as usize),
        ("_freopen", _freopen as *const () as usize),
        ("_fsetattrlist", _fsetattrlist as *const () as usize),
        ("_getsid", _getsid as *const () as usize),
        ("_if_nametoindex", _if_nametoindex as *const () as usize),
        ("_localeconv", _localeconv as *const () as usize),
        ("_mkstemp", _mkstemp as *const () as usize),
        ("_mlock", _mlock as *const () as usize),
        ("_munlock", _munlock as *const () as usize),
        ("_pclose", _pclose as *const () as usize),
        ("_popen", _popen as *const () as usize),
        ("_proc_pidinfo", _proc_pidinfo as *const () as usize),
        ("_setvbuf", _setvbuf as *const () as usize),
        ("_shm_open", _shm_open as *const () as usize),
        ("_shm_unlink", _shm_unlink as *const () as usize),
        ("_strcoll", _strcoll as *const () as usize),
        ("_strpbrk", _strpbrk as *const () as usize),
        ("_system", _system as *const () as usize),
        ("_tmpfile", _tmpfile as *const () as usize),
        ("___srget", ___srget as *const () as usize),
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
    if !out.is_null() {  *out = gettid() as u64; }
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

// ---- fifth-wave corpus symbols (yazi) -------------------------------------
#[no_mangle] pub unsafe extern "C" fn _dlclose(_h: *mut u8) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _clock() -> i64 {
    
    clock()
}
#[no_mangle] pub unsafe extern "C" fn _copyfile_state_get(_st: *mut u8, _key: u32, _dst: *mut c_void) -> i32 { -1 }
#[no_mangle] pub unsafe extern "C" fn _fclonefileat(_src: i32, _dst: i32, _path: *const u8, _flags: u32) -> i32 { -1 }
#[no_mangle] pub unsafe extern "C" fn _freopen(path: *const u8, mode: *const u8, stream: *mut u8) -> *mut u8 {
    
    freopen(crate::tmp_redirect::map_cstr(path), mode, stream)
}
#[no_mangle] pub unsafe extern "C" fn _fsetattrlist(_fd: i32, _a: *mut u8, _v: *mut u8, _l: usize, _o: u32) -> i32 { -1 }
#[no_mangle] pub unsafe extern "C" fn _getsid(pid: i32) -> i32 {
    
    getsid(pid)
}
#[no_mangle] pub unsafe extern "C" fn _if_nametoindex(name: *const u8) -> u32 {
    
    if_nametoindex(name)
}
#[no_mangle] pub unsafe extern "C" fn _localeconv() -> *mut u8 {
    
    localeconv()
}
#[no_mangle] pub unsafe extern "C" fn _mkstemp(t: *mut u8) -> i32 {
    
    mkstemp(t)
}
#[no_mangle] pub unsafe extern "C" fn _mlock(addr: *mut c_void, len: usize) -> i32 {
    
    mlock(addr, len)
}
#[no_mangle] pub unsafe extern "C" fn _munlock(addr: *mut c_void, len: usize) -> i32 {
    
    munlock(addr, len)
}
#[no_mangle] pub unsafe extern "C" fn _pclose(stream: *mut u8) -> i32 {
    
    pclose(stream)
}
#[no_mangle] pub unsafe extern "C" fn _popen(cmd: *const u8, mode: *const u8) -> *mut u8 {
    
    popen(cmd, mode)
}
#[no_mangle] pub unsafe extern "C" fn _proc_pidinfo(_pid: i32, _flavor: i32, _arg: u64, _buf: *mut u8, _sz: i32) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _setvbuf(stream: *mut u8, buf: *mut u8, mode: i32, sz: usize) -> i32 {
    
    setvbuf(stream, buf, mode, sz)
}
#[no_mangle] pub unsafe extern "C" fn _shm_open(name: *const u8, flags: i32, mode: u32) -> i32 {
    
    shm_open(name, flags, mode)
}
#[no_mangle] pub unsafe extern "C" fn _shm_unlink(name: *const u8) -> i32 {
    
    shm_unlink(name)
}
#[no_mangle] pub unsafe extern "C" fn _strcoll(a: *const u8, b: *const u8) -> i32 {
    
    strcoll(a, b)
}
#[no_mangle] pub unsafe extern "C" fn _strpbrk(s: *const u8, accept: *const u8) -> *mut u8 {
    
    strpbrk(s, accept)
}
#[no_mangle] pub unsafe extern "C" fn _system(cmd: *const u8) -> i32 {
    
    system(cmd)
}
#[no_mangle] pub unsafe extern "C" fn _tmpfile() -> *mut u8 {
    
    tmpfile()
}
#[no_mangle] pub unsafe extern "C" fn ___srget(_stream: *mut u8) -> i32 { -1 }

// ---- fourth-wave corpus symbols (fzf/jaq/dua) -----------------------------
#[no_mangle] pub unsafe extern "C" fn _getpgid(pid: i32) -> i32 {
    
    getpgid(pid)
}
#[no_mangle] pub unsafe extern "C" fn _mkfifo(path: *const u8, mode: u32) -> i32 {
    
    mkfifo(crate::tmp_redirect::map_cstr(path), mode)
}
#[no_mangle] pub unsafe extern "C" fn _select(nfds: i32, rfds: *mut u8, wfds: *mut u8, efds: *mut u8, tv: *mut u8) -> i32 {
    
    select(nfds, rfds, wfds, efds, tv)
}
#[no_mangle] pub unsafe extern "C" fn _linkat(od: i32, op: *const u8, nd: i32, np: *const u8, flags: i32) -> i32 {
    
    linkat(od, crate::tmp_redirect::map_cstr(op), nd, crate::tmp_redirect::map_cstr(np), flags)
}
#[no_mangle] pub unsafe extern "C" fn _pthread_key_delete(key: u32) -> i32 {
    
    pthread_key_delete(key)
}
#[no_mangle] pub unsafe extern "C" fn _sleep(secs: u32) -> u32 {
    
    sleep(secs)
}
#[no_mangle] pub unsafe extern "C" fn _task_info(_task: u32, _flavor: i32, _info: *mut u8, _cnt: *mut u32) -> i32 { -1 }
#[no_mangle] pub unsafe extern "C" fn _umask(mask: u32) -> u32 {
    
    umask(mask)
}
#[no_mangle] pub unsafe extern "C" fn _getattrlist(_path: *const u8, _attr: *mut u8, _buf: *mut u8, _size: usize, _opts: u32) -> i32 { -1 }
#[no_mangle] pub unsafe extern "C" fn _getattrlistbulk(_fd: i32, _attr: *mut u8, _buf: *mut u8, _size: usize, _opts: u64) -> i32 { 0 }

// ---- third-wave corpus symbols (just/genact/lazygit) ---------------------
#[no_mangle] pub unsafe extern "C" fn _flock(fd: i32, op: i32) -> i32 {
    
    flock(fd, op)
}
#[no_mangle] pub unsafe extern "C" fn _chown(p: *const u8, uid: u32, gid: u32) -> i32 {
    
    chown(crate::tmp_redirect::map_cstr(p), uid, gid)
}
#[no_mangle] pub unsafe extern "C" fn _utimes(p: *const u8, times: *const c_void) -> i32 {
    
    utimes(crate::tmp_redirect::map_cstr(p), times)
}
#[no_mangle] pub unsafe extern "C" fn _getpgrp() -> i32 {
    
    getpgrp()
}
#[no_mangle] pub unsafe extern "C" fn _getrusage(who: i32, ru: *mut c_void) -> i32 {
    
    getrusage(who, ru)
}
#[no_mangle] pub unsafe extern "C" fn _getgrgid_r(gid: u32, buf: *mut u8, len: usize, res: *mut *mut c_void) -> i32 {
    
    getgrgid_r(gid, core::ptr::null_mut(), buf, len, res)
}
#[no_mangle] pub unsafe extern "C" fn _setitimer(which: i32, nv: *const c_void, ov: *mut c_void) -> i32 {
    // Timers not implemented: pretend the request was accepted with no old value.
    if !ov.is_null() { core::ptr::write_bytes(ov as *mut u8, 0, 32); }
    let _ = (which, nv);
    0
}
#[no_mangle] pub unsafe extern "C" fn _sigwait(set: *const u8, sig: *mut i32) -> i32 {
    // No signal delivery support: report EINTR-like failure.
    let _ = (set, sig);
    -1
}
#[no_mangle] pub static mut _vm_page_size: u32 = 4096;
pub fn vm_page_size_addr() -> *mut u32 { unsafe { &raw mut _vm_page_size } }
#[no_mangle] pub unsafe extern "C" fn _mach_vm_region(_task: u32, _addr: *mut u64, _size: *mut u64, _flavor: i32, _info: *mut u8, _icnt: *mut u32, _obj: *mut u32) -> i32 { 1 }
#[no_mangle] pub unsafe extern "C" fn _proc_regionfilename(_pid: i32, _addr: u64, buf: *mut u8, sz: u32) -> i32 {
    if !buf.is_null() && sz > 0 { *buf = 0; }
    0
}

// ---- second-wave corpus symbols (bat/hyperfine/zoxide/xsv/yq) ------------

#[no_mangle] pub unsafe extern "C" fn _chmod(p: *const u8, mode: u32) -> i32 { chmod(crate::tmp_redirect::map_cstr(p), mode) }
#[no_mangle] pub unsafe extern "C" fn _fchown(fd: i32, uid: u32, gid: u32) -> i32 { fchown(fd, uid, gid) }
#[no_mangle] pub unsafe extern "C" fn _fsync(fd: i32) -> i32 { fsync(fd) }
#[no_mangle] pub unsafe extern "C" fn _mkdirat(dfd: i32, p: *const u8, mode: u32) -> i32 { mkdirat(dfd, crate::tmp_redirect::map_cstr(p), mode) }
#[no_mangle] pub unsafe extern "C" fn _fchdir(fd: i32) -> i32 { fchdir(fd) }
#[no_mangle] pub unsafe extern "C" fn _readlinkat(dfd: i32, p: *const u8, buf: *mut u8, sz: usize) -> isize { readlinkat(dfd, crate::tmp_redirect::map_cstr(p), buf, sz) }
#[no_mangle] pub unsafe extern "C" fn _renameat(od: i32, op: *const u8, nd: i32, np: *const u8) -> i32 {
    renameat(od, crate::tmp_redirect::map_cstr(op), nd, crate::tmp_redirect::map_cstr(np))
}
#[no_mangle] pub unsafe extern "C" fn _pwrite(fd: i32, buf: *const u8, len: usize, off: i64) -> isize { pwrite(fd, buf, len, off) }
#[no_mangle] pub unsafe extern "C" fn _kill(pid: i32, sig: i32) -> i32 { kill(pid, crate::libc_extra::dw_d2l_sig(sig)) }
#[no_mangle] pub unsafe extern "C" fn _execve(p: *const u8, argv: *const *const u8, envp: *const *const u8) -> i32 { execve(p, argv, envp) }
#[no_mangle] pub unsafe extern "C" fn _getrlimit(res: i32, rl: *mut u8) -> i32 { getrlimit(res, rl) }
#[no_mangle] pub unsafe extern "C" fn _setrlimit(res: i32, rl: *const u8) -> i32 { setrlimit(res, rl) }
#[no_mangle] pub unsafe extern "C" fn _wait4(pid: i32, status: *mut i32, opts: i32, ru: *mut c_void) -> i32 { wait4(pid, status, opts, ru) }
#[no_mangle] pub unsafe extern "C" fn _waitid(idt: i32, id: i32, info: *mut u8, opts: i32) -> i32 { waitid(idt, id, info, opts) }
#[no_mangle] pub unsafe extern "C" fn _getentropy(buf: *mut u8, len: usize) -> i32 { getentropy(buf, len) }
#[no_mangle] pub unsafe extern "C" fn _strnlen(s: *const u8, n: usize) -> usize { strnlen(s, n) }
#[no_mangle] pub unsafe extern "C" fn _strncasecmp(a: *const u8, b: *const u8, n: usize) -> i32 { strncasecmp(a, b, n) }
#[no_mangle] pub unsafe extern "C" fn _strncat(d: *mut u8, s: *const u8, n: usize) -> *mut u8 { strncat(d, s, n) }
#[no_mangle] pub unsafe extern "C" fn ___strncat_chk(d: *mut u8, s: *const u8, n: usize, _dl: usize) -> *mut u8 { strncat(d, s, n) }
#[no_mangle] pub unsafe extern "C" fn _bsearch(key: *const c_void, base: *const c_void, n: usize, size: usize, cmp: extern "C" fn(*const c_void, *const c_void) -> i32) -> *mut c_void {
    bsearch(key, base, n, size, cmp)
}
#[no_mangle] pub unsafe extern "C" fn _sendfile(out: i32, inp: i32, off: *mut i64, cnt: usize) -> isize { sendfile(out, inp, off, cnt) }
#[no_mangle] pub unsafe extern "C" fn _recvmsg(fd: i32, msg: *mut u8, flags: i32) -> isize { recvmsg(fd, msg, flags) }
#[no_mangle] pub unsafe extern "C" fn _sendmsg(fd: i32, msg: *const u8, flags: i32) -> isize { sendmsg(fd, msg, flags) }
#[no_mangle] pub unsafe extern "C" fn _socketpair(d: i32, t: i32, p: i32, sv: *mut i32) -> i32 { socketpair(d, t, p, sv) }
/// Darwin sigset_t is a 32-bit word (signals 1..31); Linux sigset_t is 128
/// bytes.  Translate both directions (Go's sigprocmask_trampoline treats a
/// nonzero return as fatal).
#[no_mangle] pub unsafe extern "C" fn _pthread_sigmask(how: i32, set: *const u8, old: *mut u8) -> i32 {
    let mut lset = [0u64; 16];
    let mut lold = [0u64; 16];
    let sp: *const u8 = if set.is_null() { core::ptr::null() } else {
        let bits = *(set as *const u32);
        for sig in 1..32 {
            if bits & (1u32 << (sig - 1)) != 0 {
                // Linux sigset bit index is sig-1; layout is 64-bit words.
                lset[((sig - 1) / 64) as usize] |= 1u64 << ((sig - 1) % 64);
            }
        }
        lset.as_ptr() as *const u8
    };
    let op: *mut u8 = if old.is_null() { core::ptr::null_mut() } else { lold.as_mut_ptr() as *mut u8 };
    // Darwin how: SIG_BLOCK=1, SIG_UNBLOCK=2, SIG_SETMASK=3;
    // Linux: 0, 1, 2.  Passing Darwin's 3 to glibc returns EINVAL, which Go's
    // sigprocmask_trampoline turns into the deliberate 0xf1 crash.
    let lhow = match how { 1 => 0, 2 => 1, 3 => 2, other => other };
    let rc = pthread_sigmask(lhow, sp, op);
    if rc != 0 { return rc; }
    if !old.is_null() {
        let mut bits = 0u32;
        for sig in 1..32 {
            if lold[((sig - 1) / 64) as usize] & (1u64 << ((sig - 1) % 64)) != 0 { bits |= 1u32 << (sig - 1); }
        }
        *(old as *mut u32) = bits;
    }
    0
}
/// Darwin pthread_kill(thr, sig): map the Darwin signal number (Go's async
/// preemption sends SIGURG = 16, which is Linux SIGSTKFLT "Stack fault" if
/// passed through unmapped) and deliver to the process (thread-directed
/// delivery is not available to us without a host thread handle).
/// Darwin pthread_kill(thr, sig): map the Darwin signal number (Go's async
/// preemption sends SIGURG=16, which is Linux SIGSTKFLT "Stack fault" if
/// passed through unmapped) and deliver to the *target* thread with
/// tgkill(getpid(), gettid_of(thr), sig).  Delivering to the whole process
/// (kill(0, sig)) let any thread run the Go async-preempt handler, corrupting
/// the target thread's stack (yq crashed ~50% in runtime scheduling).
#[no_mangle] pub unsafe extern "C" fn _pthread_kill(thr: usize, sig: i32) -> i32 {
    let lsig = crate::libc_extra::dw_d2l_sig(sig);
    let h = darwulator_hostsys::host();
    // pthread_t on Linux is the kernel TID (glibc pthread_t == tid).
    let tid = if thr != 0 { thr as i32 } else { h.thread_id() };
    h.proc_tgkill(h.proc_id(), tid, lsig)
}
#[no_mangle] pub unsafe extern "C" fn _gai_strerror(e: i32) -> *const u8 { gai_strerror(e) }
#[no_mangle] pub unsafe extern "C" fn _cfmakeraw(t: *mut u8) { cfmakeraw(t) }
#[no_mangle] pub unsafe extern "C" fn _tcgetattr(fd: i32, t: *mut u8) -> i32 { tcgetattr(fd, t) }
#[no_mangle] pub unsafe extern "C" fn _tcsetattr(fd: i32, opt: i32, t: *const u8) -> i32 { tcsetattr(fd, opt, t) }
#[no_mangle] pub unsafe extern "C" fn _pselect(_n: i32, _r: *mut u8, _w: *mut u8, _e: *mut u8, _t: *const u8, _s: *const u8) -> i32 { 0 }

// ---- Mach time ----
/// Darwin mach_absolute_time: nanoseconds (mach_absolute_time units on Intel
/// are nanoseconds).  mach_timebase_info numer/denom = 1/1.
#[no_mangle] pub unsafe extern "C" fn _mach_absolute_time() -> u64 {
    let mut ts = [0u64; 2];
    clock_gettime(1 /* CLOCK_MONOTONIC */, ts.as_mut_ptr() as *mut u8);
    ts[0].wrapping_mul(1_000_000_000).wrapping_add(ts[1])
}
#[repr(C)] pub struct MachTimebaseInfo { pub numer: u32, pub denom: u32 }
#[no_mangle] pub unsafe extern "C" fn _mach_timebase_info(out: *mut MachTimebaseInfo) -> i32 {
    if !out.is_null() { (*out).numer = 1; (*out).denom = 1; }
    0
}

// ---- OSSpinLock (xsv) ----
#[no_mangle] pub unsafe extern "C" fn _OSSpinLockLock(l: *mut i32) {
    if l.is_null() { return; }
    loop {
        if core::sync::atomic::AtomicI32::from_ptr(l).compare_exchange(0, 1, core::sync::atomic::Ordering::Acquire, core::sync::atomic::Ordering::Relaxed).is_ok() { return; }
        core::hint::spin_loop();
    }
}
#[no_mangle] pub unsafe extern "C" fn _OSSpinLockUnlock(l: *mut i32) {
    if l.is_null() { return; }
    core::sync::atomic::AtomicI32::from_ptr(l).store(0, core::sync::atomic::Ordering::Release);
}

// ---- stat64 aliases ----
#[no_mangle] pub unsafe extern "C" fn _stat64(p: *const u8, out: *mut u8) -> i32 { crate::cxx_shims::_stat(p, out) }
#[no_mangle] pub unsafe extern "C" fn _lstat64(p: *const u8, out: *mut u8) -> i32 { crate::cxx_shims::_lstat(p, out) }
#[no_mangle] pub unsafe extern "C" fn _fstat64(fd: i32, out: *mut u8) -> i32 { crate::cxx_shims::_fstat(fd, out) }
#[no_mangle] pub unsafe extern "C" fn _fstatat64(dfd: i32, p: *const u8, out: *mut u8, flags: i32) -> i32 { crate::cxx_shims::_fstatat(dfd, p, out, flags) }

// ---- kqueue/kevent: minimal (no events; used for timers by Go runtime) ----
/// Minimal real kqueue/kevent subset: EVFILT_READ / EVFILT_WRITE on fds
/// (poll-based) and EVFILT_TIMER (deadline based).  Enough for Rust
/// mio/tokio event loops (readiness polling) and simple timers.
#[repr(C)]
#[derive(Clone, Copy)]
pub struct DwKevent {
    pub ident: usize,
    pub filter: i16,
    pub flags: u16,
    pub fflags: u32,
    pub data: i64,
    pub udata: usize,
}
unsafe impl Send for DwKevent {}
const EV_ADD: u16 = 0x0001;
const EV_DELETE: u16 = 0x0002;
const EV_ENABLE: u16 = 0x0004;
const EV_DISABLE: u16 = 0x0008;
const EV_ONESHOT: u16 = 0x0010;
const EV_CLEAR: u16 = 0x0020;
const EV_EOF: u16 = 0x8000;
const EVFILT_READ: i16 = -1;
const EVFILT_WRITE: i16 = -2;
const EVFILT_TIMER: i16 = -7;
const EVFILT_USER: i16 = -10;
const NOTE_TRIGGER: u32 = 0x0100_0000;

struct KqState {
    fd: i32,
    events: Vec<DwKevent>,
    timers: Vec<(DwKevent, u64)>, // (event, deadline_ns)
    /// EVFILT_USER events currently triggered (ready to report).
    users: Vec<DwKevent>,
}
/// A duplicated kqueue fd (tokio fcntl(F_DUPFD_CLOEXEC) on the kqueue fd and
/// closes the original) shares the same kqueue state: clone the state under the
/// new fd so kevent(newfd, ...) works.
pub fn kq_dup_fd(old: i32, new: i32) {
    if old == new { return; }
    let mut table = kq_table().lock().unwrap();
    if table.iter().any(|s| s.fd == old) && !table.iter().any(|s| s.fd == new) {
        let src = table.iter().find(|s| s.fd == old).unwrap();
        let ev = src.events.clone();
        let tm = src.timers.clone();
        let us = src.users.clone();
        table.push(KqState { fd: new, events: ev, timers: tm, users: us });
    }
}

fn kq_table() -> &'static std::sync::Mutex<Vec<KqState>> {
    static T: std::sync::OnceLock<std::sync::Mutex<Vec<KqState>>> = std::sync::OnceLock::new();
    T.get_or_init(|| std::sync::Mutex::new(Vec::new()))
}
fn mono_ns() -> u64 {
    let mut ts = [0i64; 2];
    extern "C" { fn clock_gettime(clk: i32, ts: *mut i64) -> i32; }
    unsafe { clock_gettime(1 /* CLOCK_MONOTONIC */, ts.as_mut_ptr()); }
    (ts[0] as u64).wrapping_mul(1_000_000_000).wrapping_add(ts[1] as u64)
}

#[no_mangle] pub unsafe extern "C" fn _kqueue() -> i32 {
    // eventfd with EFD_NONBLOCK|EFD_CLOEXEC is a valid waitable fd on Linux.
    let fd = eventfd(0, 0x800 | 0x80000);
    if fd >= 0 {
        kq_table().lock().unwrap().push(KqState { fd, events: Vec::new(), timers: Vec::new(), users: Vec::new() });
    }
    fd
}

#[no_mangle] pub unsafe extern "C" fn _kevent(kq: i32, changelist: *const u8, nchanges: i32, eventlist: *mut u8, nevents: i32, timeout: *const u8) -> i32 {
    let mut table = kq_table().lock().unwrap();
    let Some(st) = table.iter_mut().find(|s| s.fd == kq) else { return -1; };
    // Apply changes.
    if !changelist.is_null() && nchanges > 0 {
        for i in 0..nchanges {
            let ev = *(changelist as *const DwKevent).add(i as usize);
            if ev.flags & EV_DELETE != 0 {
                st.events.retain(|e| !(e.ident == ev.ident && e.filter == ev.filter));
                st.timers.retain(|(e, _)| !(e.ident == ev.ident && e.filter == ev.filter));
                continue;
            }
            if ev.filter == EVFILT_USER {
                // User events live in a separate list: NOTE_TRIGGER makes them
                // ready immediately (EV_CLEAR clears after reporting).
                if ev.fflags & NOTE_TRIGGER != 0 {
                    st.users.retain(|u| !(u.ident == ev.ident && u.filter == ev.filter));
                    st.users.push(ev);
                } else if ev.flags & EV_ADD != 0 && !st.users.iter().any(|u| u.ident == ev.ident && u.filter == ev.filter) {
                    // registered but not triggered yet -> no-op
                }
                continue;
            }
            if ev.flags & EV_ADD != 0 {
                if let Some(e) = st.events.iter_mut().find(|e| e.ident == ev.ident && e.filter == ev.filter) {
                    *e = ev;
                } else if ev.filter == EVFILT_TIMER {
                    let ms = ev.data.max(1) as u64;
                    let deadline = mono_ns() + ms * 1_000_000;
                    st.timers.push((ev, deadline));
                } else {
                    st.events.push(ev);
                }
            }
            if ev.flags & EV_ENABLE != 0 {
                if let Some(e) = st.events.iter_mut().find(|e| e.ident == ev.ident && e.filter == ev.filter) { e.flags &= !EV_DISABLE; }
            }
            if ev.flags & EV_DISABLE != 0 {
                if let Some(e) = st.events.iter_mut().find(|e| e.ident == ev.ident && e.filter == ev.filter) { e.flags |= EV_DISABLE; }
            }
        }
    }
    if eventlist.is_null() || nevents <= 0 { return 0; }
    // Timeout in ms (timespec pointer, or NULL = infinite).
    let mut timeout_ms: i32 = -1;
    if !timeout.is_null() {
        let ts = timeout as *const i64;
        let (sec, nsec) = (*ts, *ts.add(1));
        if sec == 0 && nsec == 0 { timeout_ms = 0; }
        else { timeout_ms = (sec * 1000 + (nsec + 999_999) / 1_000_000) as i32; }
    }
    // Wait for readiness among registered read/write fds with poll.
    let mut out = 0i32;
    let mut pollfds: Vec<PollFd> = Vec::new();
    for e in &st.events {
        if e.flags & EV_DISABLE != 0 { continue; }
        if e.filter == EVFILT_READ || e.filter == EVFILT_WRITE {
            let mut p = PollFd { fd: e.ident as i32, events: 0, revents: 0 };
            if e.filter == EVFILT_READ { p.events |= 0x001; } // POLLIN
            if e.filter == EVFILT_WRITE { p.events |= 0x004; } // POLLOUT
            pollfds.push(p);
        }
    }
    // Triggered EVFILT_USER events are ready immediately (mio's waker).
    let mut user_ready: Vec<DwKevent> = Vec::new();
    if !st.users.is_empty() {
        user_ready = st.users.clone();
        st.users.clear();
    }
    let wait = if !user_ready.is_empty() { 0 } else if pollfds.is_empty() {
        // No fd readiness sources: sleep until the earliest timer deadline
        // (capped by the caller's timeout).
        if !st.timers.is_empty() {
            let now0 = mono_ns();
            let mut earliest = u64::MAX;
            for (_, dl) in st.timers.iter() { if *dl < earliest { earliest = *dl; } }
            let mut ms = if earliest > now0 { ((earliest - now0) + 999_999) / 1_000_000 } else { 0 };
            if timeout_ms >= 0 { ms = ms.min(timeout_ms as u64); }
            ms as i32
        } else { 0 }
    } else { timeout_ms };
    if wait > 0 {
        darwulator_hostsys::host().sleep_us((wait as u32) * 1000);
    }
    if !pollfds.is_empty() {
        #[repr(C)]
        struct Pf { fd: i32, events: i16, revents: i16 }
        let fds_ptr = pollfds.as_mut_ptr() as *mut core::ffi::c_void;
        // If a timer exists, cap the poll wait at the earliest deadline so the
        // timer fires even when only fd sources are registered (mio registers a
        // timer + fds on the same kqueue).
        let mut w = wait;
        if !st.timers.is_empty() {
            let now0 = mono_ns();
            let mut earliest = u64::MAX;
            for (_, dl) in st.timers.iter() { if *dl < earliest { earliest = *dl; } }
            let ms = if earliest > now0 { (earliest - now0 + 999_999) / 1_000_000 } else { 0 };
            w = if w < 0 { ms as i32 } else { w.min(ms as i32) };
        }
        // Waker trigger may arrive while we block: cap infinite waits modestly.
        if w < 0 { w = 50; }
        let _ = darwulator_hostsys::host().net_poll(fds_ptr, pollfds.len() as u64, w);
        let arr = core::slice::from_raw_parts_mut(fds_ptr as *mut Pf, pollfds.len());
        for (i, p) in arr.iter().enumerate() {
            let e = &st.events[i];
            let ready = if e.filter == EVFILT_READ { p.revents & 0x001 != 0 } else { p.revents & 0x004 != 0 };
            if ready && out < nevents {
                let mut k = *e;
                if k.filter == EVFILT_READ { k.data = 1; }
                if p.revents & 0x010 != 0 { k.flags |= EV_EOF; } // POLLHUP
                *(eventlist as *mut DwKevent).add(out as usize) = k;
                out += 1;
                if k.flags & EV_ONESHOT != 0 { st.events.retain(|x| !(x.ident == k.ident && x.filter == k.filter)); }
            }
        }
    }
    // Emit triggered user events first.
    for mut u in user_ready.into_iter() {
        if out >= nevents { break; }
        u.data = 0;
        *(eventlist as *mut DwKevent).add(out as usize) = u;
        out += 1;
    }
    // Timers
    let now = mono_ns();
    let mut due: Vec<usize> = Vec::new();
    for (i, (ev, dl)) in st.timers.iter().enumerate() {
        if now >= *dl { due.push(i); }
    }
    for i in due.into_iter().rev() {
        if out >= nevents { break; }
        let (mut k, dl) = st.timers.remove(i);
        k.data = ((now - dl) / 1_000_000) as i64;
        *(eventlist as *mut DwKevent).add(out as usize) = k;
        out += 1;
        if k.flags & EV_ONESHOT == 0 {
            let ms = k.data.max(1);
            let nd = mono_ns() + (if ms > 0 { ms as u64 * 1_000_000 } else { 1_000_000 });
            st.timers.push((k, nd));
        }
    }
    out
}
struct PollFd { fd: i32, events: i16, revents: i16 }

// ---- sysctl / sysctlbyname (minimal plausible answers) ----
#[no_mangle] pub unsafe extern "C" fn _sysctlbyname(name: *const u8, oldp: *mut c_void, oldlenp: *mut usize, newp: *const c_void, newlen: usize) -> i32 {
    let mut n = 0usize; while *name.add(n) != 0 { n += 1; }
    let nm = core::str::from_utf8_unchecked(core::slice::from_raw_parts(name, n));
    // hw.memsize -> 8 GiB; hw.ncpu -> 4; kern.osproductversion -> 14.0; others 0.
    let mut val: u64 = 0;
    let is_str = nm == "kern.osproductversion" || nm == "kern.osrelease" || nm == "hw.machine";
    if nm == "hw.memsize" { val = 8u64 << 30; }
    else if nm == "hw.ncpu" || nm == "hw.physicalcpu" || nm == "hw.logicalcpu" { val = 4; }
    else if nm == "hw.pagesize" { val = 4096; }
    if is_str {
        let s: &[u8] = if nm == "kern.osproductversion" { b"14.0\0" } else if nm == "hw.machine" { b"x86_64\0" } else { b"23.0.0\0" };
        if oldp.is_null() { if !oldlenp.is_null() { *oldlenp = s.len(); } return 0; }
        if oldlenp.is_null() || *oldlenp < s.len() { if !oldlenp.is_null() { *oldlenp = s.len(); } return -1; }
        core::ptr::copy_nonoverlapping(s.as_ptr(), oldp as *mut u8, s.len());
        *oldlenp = s.len();
        return 0;
    }
    let sz = core::mem::size_of::<u64>();
    if oldp.is_null() { if !oldlenp.is_null() { *oldlenp = sz; } return 0; }
    if oldlenp.is_null() { return -1; }
    let cp = sz.min(*oldlenp);
    core::ptr::copy_nonoverlapping((&val as *const u64) as *const u8, oldp as *mut u8, cp);
    *oldlenp = cp;
    let _ = (newp, newlen);
    0
}
/// Darwin `sysctl(3)` for the MIBs Go/Rust runtimes ask about at startup.
#[no_mangle] pub unsafe extern "C" fn _sysctl(name: *const i32, namelen: u32, oldp: *mut c_void, oldlenp: *mut usize, newp: *const c_void, newlen: usize) -> i32 {
    let _ = (newp, newlen);
    if name.is_null() || namelen < 2 { return -1; }
    let ctl = *name;
    let mib = *name.add(1);
    // string answers: CTL_KERN(1): OSTYPE=1, OSRELEASE=2, VERSION=4, OSVERSION=65;
    // CTL_HW(6): MACHINE=1, MODEL=2
    let mut sval: Option<&[u8]> = None;
    let mut ival: Option<i64> = None;
    let mut lval: Option<u64> = None;
    match ctl {
        1 => match mib {
            1 => sval = Some(b"Darwin\0"),
            2 => sval = Some(b"23.0.0\0"),
            4 => sval = Some(b"Darwin Kernel Version 23.0.0\0"),
            65 => sval = Some(b"14.0\0"),
            _ => {}
        },
        6 => match mib {
            1 => sval = Some(b"x86_64\0"),
            2 => sval = Some(b"MacBookPro\0"),
            3 | 102 | 103 => ival = Some(4),
            7 => ival = Some(4096),          // HW_PAGESIZE
            24 => lval = Some(8u64 << 30),   // HW_MEMSIZE
            _ => {}
        },
        _ => {}
    }
    if let Some(s) = sval {
        if oldp.is_null() { if !oldlenp.is_null() { *oldlenp = s.len(); } return 0; }
        if oldlenp.is_null() || *oldlenp < s.len() { if !oldlenp.is_null() { *oldlenp = s.len(); } return -1; }
        core::ptr::copy_nonoverlapping(s.as_ptr(), oldp as *mut u8, s.len());
        *oldlenp = s.len();
        return 0;
    }
    let (val, sz): (u64, usize) = if let Some(v) = ival { (v as u64, 4) } else if let Some(v) = lval { (v, 8) } else { (0, 4) };
    if oldp.is_null() { if !oldlenp.is_null() { *oldlenp = sz; } return 0; }
    if oldlenp.is_null() { return -1; }
    let cp = sz.min(*oldlenp);
    core::ptr::copy_nonoverlapping((&val as *const u64) as *const u8, oldp as *mut u8, cp);
    *oldlenp = cp;
    0
}
#[no_mangle] pub unsafe extern "C" fn _notify_is_valid_token(_tok: i32) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _xpc_date_create_from_current() -> *mut c_void { core::ptr::null_mut() }
#[no_mangle] pub unsafe extern "C" fn _ptrace(_req: i32, _pid: i32, _addr: *mut c_void, _data: *mut c_void) -> i32 { -1 }
#[no_mangle] pub unsafe extern "C" fn _proc_pid_rusage(_pid: i32, _flavor: i32, _buf: *mut u8) -> i32 { -1 }
#[no_mangle] pub unsafe extern "C" fn _pthread_cond_timedwait_relative_np(c: *mut c_void, m: *mut c_void, _rel: *const c_void) -> i32 {
    
    pthread_cond_wait(c, m)
}
#[no_mangle] pub unsafe extern "C" fn _pthread_attr_getstacksize(_a: *const c_void, out: *mut usize) -> i32 {
    if !out.is_null() { *out = 8 << 20; }
    0
}
#[no_mangle] pub unsafe extern "C" fn _pthread_attr_setdetachstate(_a: *mut c_void, _st: i32) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _confstr(name: i32, buf: *mut u8, len: usize) -> usize {
    // _CS_PATH = 1 -> "/usr/bin:/bin"
    let _ = name;
    let s = b"/usr/bin:/bin\0";
    if !buf.is_null() && len > 0 {
        let n = s.len().min(len);
        core::ptr::copy_nonoverlapping(s.as_ptr(), buf, n);
        if n < len { *buf.add(n) = 0; }
    }
    s.len()
}
#[no_mangle] pub unsafe extern "C" fn _getpwnam(name: *const u8) -> *mut c_void {
    
    getpwnam(name)
}
