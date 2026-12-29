//! C++ runtime / Darwin libc ABI shims needed by libc++ and libc++abi.
#![allow(non_snake_case, dead_code, improper_ctypes_definitions, clashing_extern_declarations)]
use core::ffi::c_void;

extern "C" {
    fn malloc(n: usize) -> *mut u8;
    fn calloc(n: usize, sz: usize) -> *mut u8;
    fn free(p: *mut u8);
    fn write(fd: i32, buf: *const u8, len: usize) -> isize;
    fn abort() -> !;
    fn open(path: *const u8, flags: i32, ...) -> i32;
    fn close(fd: i32) -> i32;
    fn read(fd: i32, buf: *mut u8, len: usize) -> isize;
    fn lseek(fd: i32, off: i64, whence: i32) -> i64;
    fn chdir(path: *const u8) -> i32;
    fn getcwd(buf: *mut u8, size: usize) -> *mut u8;
    fn mkdir(path: *const u8, mode: u32) -> i32;
    fn rmdir(path: *const u8) -> i32;
    fn unlink(path: *const u8) -> i32;
    fn remove(path: *const u8) -> i32;
    fn rename(a: *const u8, b: *const u8) -> i32;
    fn link(a: *const u8, b: *const u8) -> i32;
    fn symlink(a: *const u8, b: *const u8) -> i32;
    fn readlink(p: *const u8, buf: *mut u8, n: usize) -> isize;
    fn chmod(p: *const u8, mode: u32) -> i32;
    fn fchmod(fd: i32, mode: u32) -> i32;
    fn fchmodat(dirfd: i32, p: *const u8, mode: u32, flags: i32) -> i32;
    fn ftruncate(fd: i32, len: i64) -> i32;
    fn truncate(p: *const u8, len: i64) -> i32;
    fn utimensat(dirfd: i32, p: *const u8, times: *const Timespec, flags: i32) -> i32;
    fn openat(dirfd: i32, p: *const u8, flags: i32, ...) -> i32;
    fn unlinkat(dirfd: i32, p: *const u8, flags: i32) -> i32;
    fn statvfs(p: *const u8, buf: *mut LinuxStatvfs) -> i32;
    fn sysconf(name: i32) -> i64;
    fn setlocale(cat: i32, loc: *const u8) -> *mut u8;
    fn strtod(s: *const u8, end: *mut *mut u8) -> f64;
    fn strtof(s: *const u8, end: *mut *mut u8) -> f32;
    fn strtold(s: *const u8, end: *mut *mut u8) -> f64;
    fn strtol(s: *const u8, end: *mut *mut u8, base: i32) -> i64;
    fn strtoul(s: *const u8, end: *mut *mut u8, base: i32) -> u64;
    fn strtoll(s: *const u8, end: *mut *mut u8, base: i32) -> i64;
    fn strtoull(s: *const u8, end: *mut *mut u8, base: i32) -> u64;
    fn wcstod(s: *const i32, end: *mut *mut i32) -> f64;
    fn wcstof(s: *const i32, end: *mut *mut i32) -> f32;
    fn wcstold(s: *const i32, end: *mut *mut i32) -> f64;
    fn wcstol(s: *const i32, end: *mut *mut i32, base: i32) -> i64;
    fn wcstoul(s: *const i32, end: *mut *mut i32, base: i32) -> u64;
    fn wcstoll(s: *const i32, end: *mut *mut i32, base: i32) -> i64;
    fn wcstoull(s: *const i32, end: *mut *mut i32, base: i32) -> u64;
    fn wcslen(s: *const i32) -> usize;
    fn wmemchr(s: *const i32, c: i32, n: usize) -> *mut i32;
    fn wmemcmp(a: *const i32, b: *const i32, n: usize) -> i32;
    fn wcscoll(a: *const i32, b: *const i32) -> i32;
    fn wcsxfrm(d: *mut i32, s: *const i32, n: usize) -> usize;
    fn strcoll(a: *const u8, b: *const u8) -> i32;
    fn strxfrm(d: *mut u8, s: *const u8, n: usize) -> usize;
    fn strftime(d: *mut u8, max: usize, fmt: *const u8, tm: *const c_void) -> usize;
    fn mbrtowc(pwc: *mut i32, s: *const u8, n: usize, ps: *mut c_void) -> usize;
    fn mbtowc(pwc: *mut i32, s: *const u8, n: usize) -> i32;
    fn mbrlen(s: *const u8, n: usize, ps: *mut c_void) -> usize;
    fn mbsrtowcs(dst: *mut i32, src: *mut *const u8, n: usize, ps: *mut c_void) -> usize;
    fn wcsrtombs(dst: *mut u8, src: *mut *const i32, n: usize, ps: *mut c_void) -> usize;
    fn wcrtomb(s: *mut u8, wc: i32, ps: *mut c_void) -> usize;
    fn btowc(c: i32) -> i32;
    fn wctob(c: i32) -> i32;
    fn __xpg_strerror_r(err: i32, buf: *mut u8, len: usize) -> i32;
    fn aligned_alloc(align: usize, size: usize) -> *mut u8;
    fn posix_memalign(out: *mut *mut u8, align: usize, size: usize) -> i32;
    fn arc4random() -> u32;
    fn pthread_self() -> usize;
}

#[repr(C)]
#[derive(Clone, Copy)]
struct Timespec { tv_sec: i64, tv_nsec: i64 }

#[repr(C)]
struct LinuxStatvfs {
    f_bsize: u64, f_frsize: u64, f_blocks: u64, f_bfree: u64, f_bavail: u64,
    f_files: u64, f_ffree: u64, f_favail: u64, f_fsid: u64, f_flag: u64, f_namemax: u64,
    __pad: [i32; 6],
}

#[repr(C)]
struct LinuxStat {
    st_dev: u64, st_ino: u64, st_nlink: u64, st_mode: u32, st_uid: u32, st_gid: u32,
    __pad0: u32, st_rdev: u64, st_size: i64, st_blksize: i64, st_blocks: i64,
    st_atime: i64, st_atime_nsec: i64, st_mtime: i64, st_mtime_nsec: i64,
    st_ctime: i64, st_ctime_nsec: i64, __unused: [i64; 3],
}

extern "C" {
    #[link_name = "stat"]
    fn host_stat(p: *const u8, buf: *mut LinuxStat) -> i32;
    #[link_name = "lstat"]
    fn host_lstat(p: *const u8, buf: *mut LinuxStat) -> i32;
    #[link_name = "fstat"]
    fn host_fstat(fd: i32, buf: *mut LinuxStat) -> i32;
    #[link_name = "opendir"]
    fn host_opendir(p: *const u8) -> *mut c_void;
    #[link_name = "fdopendir"]
    fn host_fdopendir(fd: i32) -> *mut c_void;
    #[link_name = "readdir"]
    fn host_readdir(d: *mut c_void) -> *mut LinuxDirent;
    #[link_name = "closedir"]
    fn host_closedir(d: *mut c_void) -> i32;
}

#[repr(C)]
struct LinuxDirent {
    d_ino: u64, d_off: i64, d_reclen: u16, d_type: u8, d_name: [u8; 256],
}

fn fill_darwin_stat(src: &LinuxStat, out: *mut u8) {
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

#[no_mangle] pub unsafe extern "C" fn _stat(p: *const u8, out: *mut u8) -> i32 {
    let mut s: LinuxStat = core::mem::zeroed();
    if host_stat(crate::tmp_redirect::map_cstr(p), &mut s) != 0 { return -1; }
    fill_darwin_stat(&s, out); 0
}
#[no_mangle] pub unsafe extern "C" fn _lstat(p: *const u8, out: *mut u8) -> i32 {
    let mut s: LinuxStat = core::mem::zeroed();
    if host_lstat(crate::tmp_redirect::map_cstr(p), &mut s) != 0 { return -1; }
    fill_darwin_stat(&s, out); 0
}
#[no_mangle] pub unsafe extern "C" fn _fstat(fd: i32, out: *mut u8) -> i32 {
    let mut s: LinuxStat = core::mem::zeroed();
    if host_fstat(fd, &mut s) != 0 { return -1; }
    fill_darwin_stat(&s, out); 0
}
extern "C" {
    #[link_name = "fstatat"]
    fn host_fstatat(dfd: i32, p: *const u8, buf: *mut LinuxStat, flags: i32) -> i32;
}
#[no_mangle] pub unsafe extern "C" fn _fstatat(dfd: i32, p: *const u8, out: *mut u8, flags: i32) -> i32 {
    let mut s: LinuxStat = core::mem::zeroed();
    if host_fstatat(dfd, crate::tmp_redirect::map_cstr(p), &mut s, flags) != 0 { return -1; }
    fill_darwin_stat(&s, out); 0
}

// ---- directory streams (Darwin dirent is 1048 bytes) ----
thread_local! {
    static DIRENT_BUF: core::cell::RefCell<[u8; 1048]> = const { core::cell::RefCell::new([0u8; 1048]) };
}
#[no_mangle] pub unsafe extern "C" fn _opendir(p: *const u8) -> *mut c_void { host_opendir(crate::tmp_redirect::map_cstr(p)) }
#[no_mangle] pub unsafe extern "C" fn _fdopendir(fd: i32) -> *mut c_void { host_fdopendir(fd) }
#[no_mangle] pub unsafe extern "C" fn _closedir(d: *mut c_void) -> i32 { host_closedir(d) }
#[no_mangle] pub unsafe extern "C" fn _readdir(d: *mut c_void) -> *mut u8 {
    let e = host_readdir(d);
    if e.is_null() { return core::ptr::null_mut(); }
    let name = &(*e).d_name;
    let mut nlen = 0usize;
    while nlen < 256 && name[nlen] != 0 { nlen += 1; }
    DIRENT_BUF.with(|b| {
        let mut b = b.borrow_mut();
        let p = b.as_mut_ptr();
        core::ptr::write_bytes(p, 0, 1048);
        *(p as *mut u64) = (*e).d_ino;
        *(p.add(8) as *mut u64) = (*e).d_off as u64;
        *(p.add(16) as *mut u16) = 1048;
        *(p.add(18) as *mut u16) = nlen as u16;
        *p.add(20) = (*e).d_type;
        core::ptr::copy_nonoverlapping(name.as_ptr(), p.add(21), nlen);
        p
    })
}

/// Darwin `readdir_r(dirp, entry, &result)`: fills the caller's dirent and
/// sets result to NULL at end of stream.  Uses the same encoding as _readdir.
#[no_mangle] pub unsafe extern "C" fn _readdir_r(d: *mut c_void, entry: *mut u8, result: *mut *mut u8) -> i32 {
    let e = host_readdir(d);
    if e.is_null() {
        if !result.is_null() { *result = core::ptr::null_mut(); }
        return 0;
    }
    let name = &(*e).d_name;
    let mut nlen = 0usize;
    while nlen < 256 && name[nlen] != 0 { nlen += 1; }
    core::ptr::write_bytes(entry, 0, 1048);
    *(entry as *mut u64) = (*e).d_ino;
    *(entry.add(8) as *mut u64) = (*e).d_off as u64;
    *(entry.add(16) as *mut u16) = 1048;
    *(entry.add(18) as *mut u16) = nlen as u16;
    *entry.add(20) = (*e).d_type;
    core::ptr::copy_nonoverlapping(name.as_ptr(), entry.add(21), nlen);
    if !result.is_null() { *result = entry; }
    0
}

// ---- open flag translation ----
pub fn darwin_open_flags(f: i32) -> i32 {
    let mut o = f & 3; // O_RDONLY/WRONLY/RDWR match
    if f & 0x0004 != 0 { o |= 0o4000; }      // O_NONBLOCK
    if f & 0x0008 != 0 { o |= 0o2000; }      // O_APPEND
    if f & 0x0100 != 0 { o |= 0o400000; }    // O_NOFOLLOW
    if f & 0x0200 != 0 { o |= 0o100; }       // O_CREAT
    if f & 0x0400 != 0 { o |= 0o1000; }      // O_TRUNC
    if f & 0x0800 != 0 { o |= 0o200; }       // O_EXCL
    if f & 0x100000 != 0 { o |= 0o200000; }  // O_DIRECTORY
    if f & 0x1000000 != 0 { o |= 0o2000000; } // O_CLOEXEC
    o
}
#[no_mangle] pub unsafe extern "C" fn _openat(dirfd: i32, p: *const u8, flags: i32, mode: i32) -> i32 {
    let q = if dirfd == -2 || dirfd == -100 { crate::tmp_redirect::map_cstr(p) } else { p };
    openat(dirfd, q, darwin_open_flags(flags), mode)
}
#[no_mangle] pub unsafe extern "C" fn _unlinkat(dirfd: i32, p: *const u8, flags: i32) -> i32 {
    let lf = if flags & 0x80 != 0 { 0x200 } else { 0 };
    let q = if dirfd == -2 || dirfd == -100 { crate::tmp_redirect::map_cstr(p) } else { p };
    unlinkat(dirfd, q, lf)
}

// ---- fs wrappers ----
#[no_mangle] pub unsafe extern "C" fn _chdir(p: *const u8) -> i32 { chdir(crate::tmp_redirect::map_cstr(p)) }
#[no_mangle] pub unsafe extern "C" fn _getcwd(buf: *mut u8, size: usize) -> *mut u8 { getcwd(buf, size) }
#[no_mangle] pub unsafe extern "C" fn _mkdir(p: *const u8, mode: u32) -> i32 { mkdir(crate::tmp_redirect::map_cstr(p), mode) }
#[no_mangle] pub unsafe extern "C" fn _rmdir(p: *const u8) -> i32 { rmdir(crate::tmp_redirect::map_cstr(p)) }
#[no_mangle] pub unsafe extern "C" fn _unlink(p: *const u8) -> i32 { unlink(crate::tmp_redirect::map_cstr(p)) }
#[no_mangle] pub unsafe extern "C" fn _remove(p: *const u8) -> i32 { remove(crate::tmp_redirect::map_cstr(p)) }
#[no_mangle] pub unsafe extern "C" fn _rename(a: *const u8, b: *const u8) -> i32 {
    let (ma, mb) = crate::tmp_redirect::map_cstr2(a, b);
    rename(ma, mb)
}
#[no_mangle] pub unsafe extern "C" fn _link(a: *const u8, b: *const u8) -> i32 {
    let (ma, mb) = crate::tmp_redirect::map_cstr2(a, b);
    link(ma, mb)
}
#[no_mangle] pub unsafe extern "C" fn _symlink(a: *const u8, b: *const u8) -> i32 {
    let (ma, mb) = crate::tmp_redirect::map_cstr2(a, b);
    symlink(ma, mb)
}
#[no_mangle] pub unsafe extern "C" fn _readlink(p: *const u8, buf: *mut u8, n: usize) -> isize { readlink(crate::tmp_redirect::map_cstr(p), buf, n) }
#[no_mangle] pub unsafe extern "C" fn _fchmod(fd: i32, mode: u32) -> i32 { fchmod(fd, mode) }
#[no_mangle] pub unsafe extern "C" fn _fchmodat(dirfd: i32, p: *const u8, mode: u32, flags: i32) -> i32 {
    let lf = if flags & 0x20 != 0 { 0x100 } else { 0 };
    fchmodat(dirfd, p, mode, lf)
}
#[no_mangle] pub unsafe extern "C" fn _ftruncate(fd: i32, len: i64) -> i32 { ftruncate(fd, len) }
#[no_mangle] pub unsafe extern "C" fn _truncate(p: *const u8, len: i64) -> i32 { truncate(crate::tmp_redirect::map_cstr(p), len) }
#[no_mangle] pub unsafe extern "C" fn _utimensat(dirfd: i32, p: *const u8, times: *const Timespec, flags: i32) -> i32 {
    utimensat(dirfd, crate::tmp_redirect::map_cstr(p), times, flags)
}
#[no_mangle] pub unsafe extern "C" fn _realpath(p: *const u8, resolved: *mut u8) -> *mut u8 {
    let s = match core::ffi::CStr::from_ptr(p as *const i8).to_str() { Ok(s) => s, Err(_) => return core::ptr::null_mut() };
    let canon = match std::fs::canonicalize(crate::tmp_redirect::map_str(s)) { Ok(c) => c, Err(_) => return core::ptr::null_mut() };
    let bytes = canon.to_string_lossy().into_owned().into_bytes();
    let dst = if resolved.is_null() { malloc(bytes.len() + 1) } else { resolved };
    if dst.is_null() { return core::ptr::null_mut(); }
    core::ptr::copy_nonoverlapping(bytes.as_ptr(), dst, bytes.len());
    *dst.add(bytes.len()) = 0;
    dst
}
#[no_mangle] pub unsafe extern "C" fn _statvfs(p: *const u8, out: *mut u8) -> i32 {
    let mut s: LinuxStatvfs = core::mem::zeroed();
    if statvfs(crate::tmp_redirect::map_cstr(p), &mut s) != 0 { return -1; }
    core::ptr::write_bytes(out, 0, 64);
    *(out as *mut u64) = s.f_bsize;
    *(out.add(8) as *mut u64) = s.f_frsize;
    *(out.add(16) as *mut u32) = s.f_blocks as u32;
    *(out.add(20) as *mut u32) = s.f_bfree as u32;
    *(out.add(24) as *mut u32) = s.f_bavail as u32;
    *(out.add(28) as *mut u32) = s.f_files as u32;
    *(out.add(32) as *mut u32) = s.f_ffree as u32;
    *(out.add(36) as *mut u32) = s.f_favail as u32;
    *(out.add(40) as *mut u64) = s.f_fsid;
    *(out.add(48) as *mut u64) = s.f_flag;
    *(out.add(56) as *mut u64) = s.f_namemax;
    0
}

// ---- stdio ----
#[no_mangle] pub unsafe extern "C" fn _fputc(c: i32, stream: *mut u8) -> i32 {
    let b = c as u8; write(crate::libc_extra::dw_file_fd(stream), &b, 1); c & 0xff
}
#[no_mangle] pub unsafe extern "C" fn _fgetc(stream: *mut u8) -> i32 {
    let fd = crate::libc_extra::dw_file_fd(stream);
    let mut b = 0u8;
    let r = read(fd, &mut b, 1);
    if r == 1 { crate::libc_extra::dw_stream_clear(fd); b as i32 }
    else { crate::libc_extra::dw_stream_set(fd, r == 0, r < 0); -1 }
}
#[no_mangle] pub unsafe extern "C" fn _getc(stream: *mut u8) -> i32 { _fgetc(stream) }
#[no_mangle] pub unsafe extern "C" fn _ungetc(c: i32, stream: *mut u8) -> i32 {
    lseek(crate::libc_extra::dw_file_fd(stream), -1, 1); c
}
#[no_mangle] pub unsafe extern "C" fn _fileno(stream: *mut u8) -> i32 { crate::libc_extra::dw_file_fd(stream) }
#[no_mangle] pub unsafe extern "C" fn _fseeko(stream: *mut u8, off: i64, whence: i32) -> i32 {
    if lseek(crate::libc_extra::dw_file_fd(stream), off, whence) < 0 { -1 } else { 0 }
}
#[no_mangle] pub unsafe extern "C" fn _ftello(stream: *mut u8) -> i64 { lseek(crate::libc_extra::dw_file_fd(stream), 0, 1) }
#[no_mangle] pub unsafe extern "C" fn _setbuf(_s: *mut u8, _b: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn _fputwc(wc: i32, stream: *mut u8) -> i32 {
    let mut b = [0u8; 8];
    let n = wcrtomb(b.as_mut_ptr(), wc, core::ptr::null_mut());
    if n == usize::MAX { return -1; }
    write(crate::libc_extra::dw_file_fd(stream), b.as_ptr(), n); wc
}
#[no_mangle] pub unsafe extern "C" fn _getwc(stream: *mut u8) -> i32 {
    let c = _fgetc(stream);
    if c < 0 { return -1; }
    if c < 0x80 { return c; }
    let mut buf = [0u8; 4]; buf[0] = c as u8;
    let need = if c & 0xe0 == 0xc0 { 1 } else if c & 0xf0 == 0xe0 { 2 } else { 3 };
    for i in 1..=need { let r = read(crate::libc_extra::dw_file_fd(stream), buf.as_mut_ptr().add(i), 1); if r != 1 { return -1; } }
    let mut wc = 0i32;
    mbrtowc(&mut wc, buf.as_ptr(), 4, core::ptr::null_mut());
    wc
}
#[no_mangle] pub unsafe extern "C" fn _ungetwc(_wc: i32, stream: *mut u8) -> i32 { lseek(crate::libc_extra::dw_file_fd(stream), -1, 1); _wc }

// ---- locale / ctype ----
const CTYPE_A: u32 = 0x100; const CTYPE_C: u32 = 0x200; const CTYPE_D: u32 = 0x400;
const CTYPE_G: u32 = 0x800; const CTYPE_L: u32 = 0x1000; const CTYPE_P: u32 = 0x2000;
const CTYPE_S: u32 = 0x4000; const CTYPE_U: u32 = 0x8000; const CTYPE_X: u32 = 0x10000;
const CTYPE_B: u32 = 0x20000; const CTYPE_R: u32 = 0x40000;

#[no_mangle] pub extern "C" fn __maskrune(c: i32, f: u32) -> i32 {
    if c < 0 || c > 0x10ffff { return 0; }
    let ch = c as u32;
    let mut m = 0u32;
    if ch < 128 {
        let b = ch as u8;
        if b.is_ascii_uppercase() { m |= CTYPE_A | CTYPE_U | CTYPE_G | CTYPE_R | CTYPE_X; }
        if b.is_ascii_lowercase() { m |= CTYPE_A | CTYPE_L | CTYPE_G | CTYPE_R | CTYPE_X; }
        if b.is_ascii_digit() { m |= CTYPE_D | CTYPE_G | CTYPE_R | CTYPE_X; }
        if b.is_ascii_whitespace() { m |= CTYPE_S; }
        if b == b' ' || b == b'\t' { m |= CTYPE_B; }
        if b.is_ascii_punctuation() { m |= CTYPE_P | CTYPE_G | CTYPE_R; }
        if b < 0x20 || b == 0x7f { m |= CTYPE_C; }
    }
    if m & f != 0 { 1 } else { 0 }
}
#[no_mangle] pub extern "C" fn __maskrune_l(c: i32, f: u32, _l: *mut u8) -> i32 { __maskrune(c, f) }
#[no_mangle] pub extern "C" fn __tolower(c: i32) -> i32 {
    if c >= 'A' as i32 && c <= 'Z' as i32 { c + 32 } else { c }
}
#[no_mangle] pub extern "C" fn __toupper(c: i32) -> i32 {
    if c >= 'a' as i32 && c <= 'z' as i32 { c - 32 } else { c }
}
#[no_mangle] pub extern "C" fn ___tolower_l(c: i32, _l: *mut u8) -> i32 { __tolower(c) }
#[no_mangle] pub extern "C" fn ___toupper_l(c: i32, _l: *mut u8) -> i32 { __toupper(c) }
#[no_mangle] pub extern "C" fn ___mb_cur_max_l(_l: *mut u8) -> i32 { 1 }
#[no_mangle] pub extern "C" fn ___mb_cur_max_l_func(_l: *mut u8) -> i32 { 1 }

#[no_mangle] pub unsafe extern "C" fn _setlocale(cat: i32, loc: *const u8) -> *mut u8 { setlocale(cat, loc) }
#[no_mangle] pub extern "C" fn _newlocale(_mask: i32, _loc: *const u8, _base: *mut u8) -> *mut u8 { 1 as *mut u8 }
#[no_mangle] pub extern "C" fn _freelocale(_l: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn _localeconv_l(_l: *mut u8) -> *const DarwinLconv {
    static DOT: [u8; 2] = [b'.', 0];
    static EMPTY: [u8; 1] = [0];
    static L: SyncLconv = SyncLconv(DarwinLconv {
        decimal_point: DOT.as_ptr(), thousands_sep: EMPTY.as_ptr(), grouping: EMPTY.as_ptr(),
        int_curr_symbol: EMPTY.as_ptr(), currency_symbol: EMPTY.as_ptr(),
        mon_decimal_point: EMPTY.as_ptr(), mon_thousands_sep: EMPTY.as_ptr(),
        mon_grouping: EMPTY.as_ptr(), positive_sign: EMPTY.as_ptr(), negative_sign: EMPTY.as_ptr(),
        int_frac_digits: 127, frac_digits: 127, p_cs_precedes: 127, p_sep_by_space: 127,
        n_cs_precedes: 127, n_sep_by_space: 127, p_sign_posn: 127, n_sign_posn: 127,
        int_p_cs_precedes: 127, int_n_cs_precedes: 127, int_p_sep_by_space: 127,
        int_n_sep_by_space: 127, int_p_sign_posn: 127, int_n_sign_posn: 127,
    });
    &L.0
}
struct SyncLconv(DarwinLconv);
unsafe impl Sync for SyncLconv {}
#[repr(C)]
#[derive(Clone, Copy)]
struct DarwinLconv {
    decimal_point: *const u8, thousands_sep: *const u8, grouping: *const u8,
    int_curr_symbol: *const u8, currency_symbol: *const u8, mon_decimal_point: *const u8,
    mon_thousands_sep: *const u8, mon_grouping: *const u8, positive_sign: *const u8,
    negative_sign: *const u8, int_frac_digits: i8, frac_digits: i8, p_cs_precedes: i8,
    p_sep_by_space: i8, n_cs_precedes: i8, n_sep_by_space: i8, p_sign_posn: i8,
    n_sign_posn: i8, int_p_cs_precedes: i8, int_n_cs_precedes: i8, int_p_sep_by_space: i8,
    int_n_sep_by_space: i8, int_p_sign_posn: i8, int_n_sign_posn: i8,
}
#[no_mangle] pub unsafe extern "C" fn _strcoll_l(a: *const u8, b: *const u8, _l: *mut u8) -> i32 { strcoll(a, b) }
#[no_mangle] pub unsafe extern "C" fn _strxfrm_l(d: *mut u8, s: *const u8, n: usize, _l: *mut u8) -> usize { strxfrm(d, s, n) }
#[no_mangle] pub unsafe extern "C" fn _strftime_l(d: *mut u8, max: usize, fmt: *const u8, tm: *const c_void, _l: *mut u8) -> usize { strftime(d, max, fmt, tm) }
#[no_mangle] pub unsafe extern "C" fn _wcscoll_l(a: *const i32, b: *const i32, _l: *mut u8) -> i32 { wcscoll(a, b) }
#[no_mangle] pub unsafe extern "C" fn _wcsxfrm_l(d: *mut i32, s: *const i32, n: usize, _l: *mut u8) -> usize { wcsxfrm(d, s, n) }
#[no_mangle] pub unsafe extern "C" fn _mbrtowc_l(pwc: *mut i32, s: *const u8, n: usize, ps: *mut c_void, _l: *mut u8) -> usize { mbrtowc(pwc, s, n, ps) }
#[no_mangle] pub unsafe extern "C" fn _mbtowc_l(pwc: *mut i32, s: *const u8, n: usize, _l: *mut u8) -> i32 { mbtowc(pwc, s, n) }
#[no_mangle] pub unsafe extern "C" fn _mbrlen_l(s: *const u8, n: usize, ps: *mut c_void, _l: *mut u8) -> usize { mbrlen(s, n, ps) }
#[no_mangle] pub unsafe extern "C" fn _mbsrtowcs_l(dst: *mut i32, src: *mut *const u8, n: usize, ps: *mut c_void, _l: *mut u8) -> usize { mbsrtowcs(dst, src, n, ps) }
#[no_mangle] pub unsafe extern "C" fn _wcsrtombs_l(dst: *mut u8, src: *mut *const i32, n: usize, ps: *mut c_void, _l: *mut u8) -> usize { wcsrtombs(dst, src, n, ps) }
#[no_mangle] pub unsafe extern "C" fn _wcrtomb_l(s: *mut u8, wc: i32, ps: *mut c_void, _l: *mut u8) -> usize { wcrtomb(s, wc, ps) }
#[no_mangle] pub unsafe extern "C" fn _btowc_l(c: i32, _l: *mut u8) -> i32 { btowc(c) }
#[no_mangle] pub unsafe extern "C" fn _wctob_l(c: i32, _l: *mut u8) -> i32 { wctob(c) }
#[no_mangle] pub unsafe extern "C" fn _mbsnrtowcs_l(dst: *mut i32, src: *mut *const u8, nms: usize, len: usize, ps: *mut c_void, _l: *mut u8) -> usize {
    let mut s = *src; let mut count = 0usize; let mut consumed = 0usize;
    while consumed < nms && count < len {
        if *s == 0 { *src = core::ptr::null(); return count; }
        let mut wc = 0i32;
        let r = mbrtowc(&mut wc, s, nms - consumed, ps);
        if r == usize::MAX || r == usize::MAX - 1 { return usize::MAX; }
        if !dst.is_null() { *dst.add(count) = wc; }
        count += 1; consumed += r; s = s.add(r);
    }
    if !dst.is_null() { *src = s; }
    count
}
#[no_mangle] pub unsafe extern "C" fn _wcsnrtombs_l(dst: *mut u8, src: *mut *const i32, nwc: usize, len: usize, ps: *mut c_void, _l: *mut u8) -> usize {
    let mut s = *src; let mut out = 0usize; let mut count = 0usize;
    while count < nwc && out < len {
        if *s == 0 { *src = core::ptr::null(); return out; }
        let mut b = [0u8; 8];
        let r = wcrtomb(b.as_mut_ptr(), *s, ps);
        if r == usize::MAX { return usize::MAX; }
        if out + r > len { break; }
        if !dst.is_null() { core::ptr::copy_nonoverlapping(b.as_ptr(), dst.add(out), r); }
        out += r; count += 1; s = s.add(1);
    }
    if !dst.is_null() { *src = s; }
    out
}
#[no_mangle] pub extern "C" fn _catopen(_n: *const u8, _f: i32) -> i32 { -1 }
#[no_mangle] pub unsafe extern "C" fn _catgets(_d: i32, _s: i32, _m: i32, d: *const u8) -> *const u8 { d }
#[no_mangle] pub extern "C" fn _catclose(_d: i32) -> i32 { 0 }

// ---- numeric parsing ----
#[no_mangle] pub unsafe extern "C" fn _strtod(s: *const u8, e: *mut *mut u8) -> f64 { strtod(s, e) }
#[no_mangle] pub unsafe extern "C" fn _strtof(s: *const u8, e: *mut *mut u8) -> f32 { strtof(s, e) }
#[no_mangle] pub unsafe extern "C" fn _strtold(s: *const u8, e: *mut *mut u8) -> f64 { strtold(s, e) }
#[no_mangle] pub unsafe extern "C" fn _strtoul(s: *const u8, e: *mut *mut u8, b: i32) -> u64 { strtoul(s, e, b) }
#[no_mangle] pub unsafe extern "C" fn _strtoull(s: *const u8, e: *mut *mut u8, b: i32) -> u64 { strtoull(s, e, b) }
#[no_mangle] pub unsafe extern "C" fn _strtoll_l(s: *const u8, e: *mut *mut u8, b: i32, _l: *mut u8) -> i64 { strtoll(s, e, b) }
#[no_mangle] pub unsafe extern "C" fn _strtoull_l(s: *const u8, e: *mut *mut u8, b: i32, _l: *mut u8) -> u64 { strtoull(s, e, b) }
#[no_mangle] pub unsafe extern "C" fn _wcstod(s: *const i32, e: *mut *mut i32) -> f64 { wcstod(s, e) }
#[no_mangle] pub unsafe extern "C" fn _wcstof(s: *const i32, e: *mut *mut i32) -> f32 { wcstof(s, e) }
#[no_mangle] pub unsafe extern "C" fn _wcstold(s: *const i32, e: *mut *mut i32) -> f64 { wcstold(s, e) }
#[no_mangle] pub unsafe extern "C" fn _wcstol(s: *const i32, e: *mut *mut i32, b: i32) -> i64 { wcstol(s, e, b) }
#[no_mangle] pub unsafe extern "C" fn _wcstoul(s: *const i32, e: *mut *mut i32, b: i32) -> u64 { wcstoul(s, e, b) }
#[no_mangle] pub unsafe extern "C" fn _wcstoll(s: *const i32, e: *mut *mut i32, b: i32) -> i64 { wcstoll(s, e, b) }
#[no_mangle] pub unsafe extern "C" fn _wcstoull(s: *const i32, e: *mut *mut i32, b: i32) -> u64 { wcstoull(s, e, b) }
#[no_mangle] pub unsafe extern "C" fn _wcslen(s: *const i32) -> usize { wcslen(s) }
#[no_mangle] pub unsafe extern "C" fn _wmemchr(s: *const i32, c: i32, n: usize) -> *mut i32 { wmemchr(s, c, n) }
#[no_mangle] pub unsafe extern "C" fn _wmemcmp(a: *const i32, b: *const i32, n: usize) -> i32 { wmemcmp(a, b, n) }

// ---- misc ----
#[no_mangle] pub unsafe extern "C" fn __assert_rtn(func: *const u8, file: *const u8, line: i32, expr: *const u8) -> ! {
    let msg = b"Assertion failed\n";
    write(2, msg.as_ptr(), msg.len());
    let _ = (func, file, line, expr);
    abort()
}
#[no_mangle] pub extern "C" fn __ulock_wait(_op: u32, addr: *mut u64, val: u64, timeout_us: u32) -> i32 {
    unsafe {
        let cur = *(addr as *const u64);
        if cur != val { return 0; }
        let us = if timeout_us == 0 { 1000 } else { timeout_us.min(100_000) as u64 };
        let ts = Timespec { tv_sec: (us / 1_000_000) as i64, tv_nsec: ((us % 1_000_000) * 1000) as i64 };
        extern "C" { fn nanosleep(req: *const Timespec, rem: *mut Timespec) -> i32; }
        nanosleep(&ts, core::ptr::null_mut());
        0
    }
}
#[no_mangle] pub extern "C" fn __ulock_wake(_op: u32, _addr: *mut u64, _wake: u64) -> i32 { 0 }
#[no_mangle] pub extern "C" fn _aligned_alloc(align: usize, size: usize) -> *mut u8 {
    let mut p: *mut u8 = core::ptr::null_mut();
    unsafe { if posix_memalign(&mut p, align, size) != 0 { core::ptr::null_mut() } else { p } }
}
#[no_mangle] pub extern "C" fn _arc4random() -> u32 { unsafe { arc4random() } }
#[no_mangle] pub extern "C" fn _pthread_mach_thread_np(_p: usize) -> u32 { 0 }
#[no_mangle] pub extern "C" fn _pthread_key_create(key: *mut u32, _destr: usize) -> i32 {
    use core::sync::atomic::{AtomicU32, Ordering};
    static NEXT: AtomicU32 = AtomicU32::new(1);
    let k = NEXT.fetch_add(1, Ordering::Relaxed);
    if !key.is_null() { unsafe { *key = k; } }
    0
}
#[no_mangle] pub extern "C" fn _sysconf(name: i32) -> i64 {
    let host = match name {
        29 => 30,  // _SC_PAGESIZE
        58 => 84,  // _SC_NPROCESSORS_ONLN
        1 => 0,    // _SC_ARG_MAX
        3 => 2,    // _SC_CLK_TCK
        5 => 4,    // _SC_OPEN_MAX
        _ => name,
    };
    darwulator_hostsys::host().sysconf(host as i64)
}
#[no_mangle] pub unsafe extern "C" fn _strerror_r(err: i32, buf: *mut u8, len: usize) -> i32 { __xpg_strerror_r(err, buf, len) }
#[no_mangle] pub extern "C" fn _copyfile_state_alloc() -> *mut u8 { 1 as *mut u8 }
#[no_mangle] pub extern "C" fn _copyfile_state_free(_s: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn _fcopyfile(from: i32, to: i32, _state: *mut u8, _flags: u32) -> i32 {
    let mut buf = [0u8; 8192];
    loop {
        let n = read(from, buf.as_mut_ptr(), buf.len());
        if n < 0 { return -1; }
        if n == 0 { break; }
        let mut off = 0usize;
        while off < n as usize {
            let w = write(to, buf.as_ptr().add(off), n as usize - off);
            if w <= 0 { return -1; }
            off += w as usize;
        }
    }
    0
}
#[no_mangle] pub extern "C" fn dyld_stub_binder() -> ! { unsafe { abort() } }

// trampoline targets (see varargs.rs)
extern "C" {
    pub fn dw_snprintf_l_impl(buf: *mut u8, n: usize, fmt: *const u8, loc: *mut u8, va: *mut c_void) -> i32;
    pub fn dw_sscanf_l_impl(s: *const u8, fmt: *const u8, loc: *mut u8, va: *mut c_void) -> i32;
    pub fn dw_asprintf_l_impl(out: *mut *mut u8, fmt: *const u8, loc: *mut u8, va: *mut c_void) -> i32;
    pub fn dw_swprintf_impl(buf: *mut u8, n: usize, fmt: *const i32, va: *mut c_void) -> i32;
    pub fn dw_snprintf_l_tramp();
    pub fn dw_sscanf_l_tramp();
    pub fn dw_asprintf_l_tramp();
    pub fn dw_swprintf_tramp();
}

pub fn symbol_table() -> Vec<(&'static str, usize)> {
    let mut t: Vec<(&'static str, usize)> = Vec::new();
    t.push(("_openat", _openat as *const () as usize));
    t.push(("_unlinkat", _unlinkat as *const () as usize));
    t.push(("_chdir", _chdir as *const () as usize));
    t.push(("_getcwd", _getcwd as *const () as usize));
    t.push(("_mkdir", _mkdir as *const () as usize));
    t.push(("_rmdir", _rmdir as *const () as usize));
    t.push(("_unlink", _unlink as *const () as usize));
    t.push(("_remove", _remove as *const () as usize));
    t.push(("_rename", _rename as *const () as usize));
    t.push(("_link", _link as *const () as usize));
    t.push(("_symlink", _symlink as *const () as usize));
    t.push(("_readlink", _readlink as *const () as usize));
    t.push(("_fchmod", _fchmod as *const () as usize));
    t.push(("_fchmodat", _fchmodat as *const () as usize));
    t.push(("_ftruncate", _ftruncate as *const () as usize));
    t.push(("_truncate", _truncate as *const () as usize));
    t.push(("_utimensat", _utimensat as *const () as usize));
    t.push(("_realpath", _realpath as *const () as usize));
    t.push(("_statvfs", _statvfs as *const () as usize));
    t.push(("_fputc", _fputc as *const () as usize));
    t.push(("_fgetc", _fgetc as *const () as usize));
    t.push(("_getc", _getc as *const () as usize));
    t.push(("_ungetc", _ungetc as *const () as usize));
    t.push(("_fileno", _fileno as *const () as usize));
    t.push(("_fseeko", _fseeko as *const () as usize));
    t.push(("_ftello", _ftello as *const () as usize));
    t.push(("_setbuf", _setbuf as *const () as usize));
    t.push(("_fputwc", _fputwc as *const () as usize));
    t.push(("_getwc", _getwc as *const () as usize));
    t.push(("_ungetwc", _ungetwc as *const () as usize));
    t.push(("_setlocale", _setlocale as *const () as usize));
    t.push(("_newlocale", _newlocale as *const () as usize));
    t.push(("_freelocale", _freelocale as *const () as usize));
    t.push(("_localeconv_l", _localeconv_l as *const () as usize));
    t.push(("_strcoll_l", _strcoll_l as *const () as usize));
    t.push(("_strxfrm_l", _strxfrm_l as *const () as usize));
    t.push(("_strftime_l", _strftime_l as *const () as usize));
    t.push(("_wcscoll_l", _wcscoll_l as *const () as usize));
    t.push(("_wcsxfrm_l", _wcsxfrm_l as *const () as usize));
    t.push(("_mbrtowc_l", _mbrtowc_l as *const () as usize));
    t.push(("_mbtowc_l", _mbtowc_l as *const () as usize));
    t.push(("_mbrlen_l", _mbrlen_l as *const () as usize));
    t.push(("_mbsrtowcs_l", _mbsrtowcs_l as *const () as usize));
    t.push(("_wcsrtombs_l", _wcsrtombs_l as *const () as usize));
    t.push(("_wcrtomb_l", _wcrtomb_l as *const () as usize));
    t.push(("_btowc_l", _btowc_l as *const () as usize));
    t.push(("_wctob_l", _wctob_l as *const () as usize));
    t.push(("_mbsnrtowcs_l", _mbsnrtowcs_l as *const () as usize));
    t.push(("_wcsnrtombs_l", _wcsnrtombs_l as *const () as usize));
    t.push(("_catopen", _catopen as *const () as usize));
    t.push(("_catgets", _catgets as *const () as usize));
    t.push(("_catclose", _catclose as *const () as usize));
    t.push(("_strtod", _strtod as *const () as usize));
    t.push(("_strtof", _strtof as *const () as usize));
    t.push(("_strtold", _strtold as *const () as usize));
    t.push(("_strtoul", _strtoul as *const () as usize));
    t.push(("_strtoull", _strtoull as *const () as usize));
    t.push(("_strtoll_l", _strtoll_l as *const () as usize));
    t.push(("_strtoull_l", _strtoull_l as *const () as usize));
    t.push(("_wcstod", _wcstod as *const () as usize));
    t.push(("_wcstof", _wcstof as *const () as usize));
    t.push(("_wcstold", _wcstold as *const () as usize));
    t.push(("_wcstol", _wcstol as *const () as usize));
    t.push(("_wcstoul", _wcstoul as *const () as usize));
    t.push(("_wcstoll", _wcstoll as *const () as usize));
    t.push(("_wcstoull", _wcstoull as *const () as usize));
    t.push(("_wcslen", _wcslen as *const () as usize));
    t.push(("_wmemchr", _wmemchr as *const () as usize));
    t.push(("_wmemcmp", _wmemcmp as *const () as usize));
    t.push(("_aligned_alloc", _aligned_alloc as *const () as usize));
    t.push(("_arc4random", _arc4random as *const () as usize));
    t.push(("_pthread_mach_thread_np", _pthread_mach_thread_np as *const () as usize));
    t.push(("_pthread_key_create", _pthread_key_create as *const () as usize));
    t.push(("_sysconf", _sysconf as *const () as usize));
    t.push(("_strerror_r", _strerror_r as *const () as usize));
    t.push(("_copyfile_state_alloc", _copyfile_state_alloc as *const () as usize));
    t.push(("_copyfile_state_free", _copyfile_state_free as *const () as usize));
    t.push(("_fcopyfile", _fcopyfile as *const () as usize));
    t.push(("___maskrune", __maskrune as *const () as usize));
    t.push(("___maskrune_l", __maskrune_l as *const () as usize));
    t.push(("___tolower", __tolower as *const () as usize));
    t.push(("___toupper", __toupper as *const () as usize));
    t.push(("____mb_cur_max_l", ___mb_cur_max_l as *const () as usize));
    t.push(("____tolower_l", ___tolower_l as *const () as usize));
    t.push(("____toupper_l", ___toupper_l as *const () as usize));
    t.push(("___assert_rtn", __assert_rtn as *const () as usize));
    t.push(("___ulock_wait", __ulock_wait as *const () as usize));
    t.push(("___ulock_wake", __ulock_wake as *const () as usize));
    t.push(("_stat$INODE64", _stat as *const () as usize));
    t.push(("_fstat$INODE64", _fstat as *const () as usize));
    t.push(("_fstatat", _fstatat as *const () as usize));
    t.push(("_fstatat$INODE64", _fstatat as *const () as usize));
    t.push(("_lstat$INODE64", _lstat as *const () as usize));
    t.push(("_opendir$INODE64", _opendir as *const () as usize));
    t.push(("_fdopendir$INODE64", _fdopendir as *const () as usize));
    t.push(("_readdir$INODE64", _readdir as *const () as usize));
    t.push(("_realpath$DARWIN_EXTSN", _realpath as *const () as usize));
    t.push(("_snprintf_l", dw_snprintf_l_tramp as *const () as usize));
    t.push(("_sscanf_l", dw_sscanf_l_tramp as *const () as usize));
    t.push(("_asprintf_l", dw_asprintf_l_tramp as *const () as usize));
    t.push(("_swprintf", dw_swprintf_tramp as *const () as usize));
    t.push(("dyld_stub_binder", dyld_stub_binder as *const () as usize));
    t.push(("_closedir", _closedir as *const () as usize));
    t.push(("_opendir", _opendir as *const () as usize));
    t.push(("_fdopendir", _fdopendir as *const () as usize));
    t.push(("_readdir", _readdir as *const () as usize));
    t.push(("_readdir_r", _readdir_r as *const () as usize));
    t.push(("_readdir_r$INODE64", _readdir_r as *const () as usize));
    t.push(("_stat", _stat as *const () as usize));
    t.push(("_fstat", _fstat as *const () as usize));
    t.push(("_lstat", _lstat as *const () as usize));
    t.push(("_memset_pattern16", _memset_pattern16 as *const () as usize));
    t.push(("_strstr", _strstr as *const () as usize));
    t.push(("___memcpy_chk", ___memcpy_chk as *const () as usize));
    t.push(("___memmove_chk", ___memmove_chk as *const () as usize));
    t.push(("___memset_chk", ___memset_chk as *const () as usize));
    t.push(("___strcpy_chk", ___strcpy_chk as *const () as usize));
    t.push(("___strcat_chk", ___strcat_chk as *const () as usize));
    t.push(("___sprintf_chk", ___sprintf_chk as *const () as usize));
    t.push(("___strncpy_chk", ___strncpy_chk as *const () as usize));
    t.push(("_dw_http_simple_get", dw_http_simple_get as *const () as usize));
    t.push(("_dw_free", dw_free as *const () as usize));
    t
}


/// Minimal blocking HTTP GET used by CFNetwork's CFReadStream (host sockets).
#[no_mangle]
pub unsafe extern "C" fn dw_http_simple_get(url: *const u8, out_len: *mut usize) -> *mut u8 {
    let Ok(u) = core::ffi::CStr::from_ptr(url as *const i8).to_str() else { return core::ptr::null_mut(); };
    let u = u.strip_prefix("http://").unwrap_or(u);
    let (hostport, path) = match u.find('/') { Some(i) => (&u[..i], &u[i..]), None => (u, "/") };
    let (host, port) = match hostport.find(':') {
        Some(i) => (&hostport[..i], hostport[i+1..].parse::<u16>().unwrap_or(80)),
        None => (hostport, 80u16),
    };
    use std::io::{Read, Write};
    let addr = format!("{host}:{port}");
    let Ok(mut s) = std::net::TcpStream::connect(&addr) else { return core::ptr::null_mut(); };
    let req = format!("GET {path} HTTP/1.0\r\nHost: {host}\r\nUser-Agent: darwulator\r\nConnection: close\r\n\r\n");
    if s.write_all(req.as_bytes()).is_err() { return core::ptr::null_mut(); }
    let mut buf = Vec::new();
    if s.read_to_end(&mut buf).is_err() { return core::ptr::null_mut(); }
    let body = match buf.windows(4).position(|w| w == b"\r\n\r\n") { Some(i) => &buf[i+4..], None => &buf[..] };
    let p = malloc(body.len().max(1));
    if p.is_null() { return core::ptr::null_mut(); }
    core::ptr::copy_nonoverlapping(body.as_ptr(), p, body.len());
    if !out_len.is_null() { *out_len = body.len(); }
    p
}


/// Darwin `memset_pattern16(dst, pattern, len)` — repeat a 16-byte pattern.
#[no_mangle]
pub unsafe extern "C" fn _memset_pattern16(dst: *mut u8, pattern: *const u8, len: usize) {
    if dst.is_null() || pattern.is_null() { return; }
    let pat = core::slice::from_raw_parts(pattern, 16);
    let mut i = 0usize;
    while i < len {
        let n = (len - i).min(16);
        core::ptr::copy_nonoverlapping(pat.as_ptr(), dst.add(i), n);
        i += 16;
    }
}

/// Public free() for Swift/C shims that allocate via dw_fs_read_file etc.
#[no_mangle]
pub unsafe extern "C" fn dw_free(p: *mut u8) { if !p.is_null() { free(p); } }

#[no_mangle]
pub unsafe extern "C" fn _strstr(hay: *const u8, needle: *const u8) -> *mut u8 {
    if hay.is_null() || needle.is_null() { return core::ptr::null_mut(); }
    let h = core::ffi::CStr::from_ptr(hay as *const i8).to_bytes();
    let n = core::ffi::CStr::from_ptr(needle as *const i8).to_bytes();
    if n.is_empty() { return hay as *mut u8; }
    if n.len() > h.len() { return core::ptr::null_mut(); }
    for i in 0..=(h.len() - n.len()) {
        if &h[i..i + n.len()] == n { return hay.add(i) as *mut u8; }
    }
    core::ptr::null_mut()
}

#[no_mangle]
pub unsafe extern "C" fn ___memcpy_chk(dst: *mut u8, src: *const u8, len: usize, _dstlen: usize) -> *mut u8 {
    core::ptr::copy_nonoverlapping(src, dst, len);
    dst
}
#[no_mangle]
pub unsafe extern "C" fn ___memmove_chk(dst: *mut u8, src: *const u8, len: usize, _dstlen: usize) -> *mut u8 {
    core::ptr::copy(src, dst, len);
    dst
}
#[no_mangle]
pub unsafe extern "C" fn ___memset_chk(dst: *mut u8, c: i32, len: usize, _dstlen: usize) -> *mut u8 {
    core::ptr::write_bytes(dst, c as u8, len);
    dst
}
#[no_mangle]
pub unsafe extern "C" fn ___strcpy_chk(dst: *mut u8, src: *const u8, _dstlen: usize) -> *mut u8 {
    let n = core::ffi::CStr::from_ptr(src as *const i8).to_bytes().len();
    core::ptr::copy_nonoverlapping(src, dst, n + 1);
    dst
}
#[no_mangle]
pub unsafe extern "C" fn ___strcat_chk(dst: *mut u8, src: *const u8, _dstlen: usize) -> *mut u8 {
    let dl = core::ffi::CStr::from_ptr(dst as *const i8).to_bytes().len();
    let sl = core::ffi::CStr::from_ptr(src as *const i8).to_bytes().len();
    core::ptr::copy_nonoverlapping(src, dst.add(dl), sl + 1);
    dst
}
#[no_mangle]
pub unsafe extern "C" fn ___sprintf_chk(_dst: *mut u8, _flag: i32, _dstlen: usize, _fmt: *const u8) -> i32 { 0 }
#[no_mangle]
pub unsafe extern "C" fn ___strncpy_chk(dst: *mut u8, src: *const u8, n: usize, _dstlen: usize) -> *mut u8 {
    let mut i = 0usize;
    while i < n {
        let c = *src.add(i);
        *dst.add(i) = c;
        i += 1;
        if c == 0 {
            while i < n { *dst.add(i) = 0; i += 1; }
            break;
        }
    }
    dst
}
