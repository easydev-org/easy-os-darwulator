//! fs_shims — file-system / process / time helpers exported to the Swift
//! Foundation surface (NSFileManager/NSData/NSProcessInfo/NSDate).
//!
//! All file operations go through the [`crate::fs_session::FsSession`]
//! backend: the default is the base-linux [`HostFs`](crate::fs_session::HostFs)
//! (host Linux filesystem); on easyos `darwinserver` installs an FsSession
//! backend over the easyos VFS protocol, so the same Foundation code runs on
//! both.

#![allow(non_snake_case)]

extern "C" {
    fn malloc(n: usize) -> *mut u8;
    fn free(p: *mut u8);
    fn memcpy(dst: *mut u8, src: *const u8, n: usize) -> *mut u8;
}

fn cstr(p: *const u8) -> Option<String> {
    if p.is_null() { return None; }
    let mut n = 0usize;
    unsafe {
        while *p.add(n) != 0 { n += 1; if n > 65536 { return None; } }
        core::str::from_utf8(core::slice::from_raw_parts(p, n)).ok().map(|s| s.to_owned())
    }
}

fn to_malloc(data: &[u8], out_len: *mut usize) -> *mut u8 {
    let p = unsafe { malloc(data.len().max(1)) };
    if p.is_null() { return core::ptr::null_mut(); }
    if !data.is_empty() { unsafe { memcpy(p, data.as_ptr(), data.len()); } }
    if !out_len.is_null() { unsafe { *out_len = data.len(); } }
    p
}

/// Read a whole file. Returns a malloc'd buffer (caller frees with `dw_fs_free`),
/// `*out_len` receives the byte count, or NULL on failure.
#[no_mangle] pub unsafe extern "C" fn dw_fs_read_file(path: *const u8, out_len: *mut usize) -> *mut u8 {
    let Some(p) = cstr(path) else { return core::ptr::null_mut(); };
    match crate::fs_session::with_fs(|fs| fs.read_file(&p)) {
        Some(v) => to_malloc(&v, out_len),
        None => { if !out_len.is_null() { *out_len = 0; } core::ptr::null_mut() }
    }
}

/// Write `len` bytes from `data` to `path`. Returns 0 on success, -1 on error.
#[no_mangle] pub unsafe extern "C" fn dw_fs_write_file(path: *const u8, data: *const u8, len: usize) -> i32 {
    let Some(p) = cstr(path) else { return -1; };
    let bytes = if data.is_null() || len == 0 { &[][..] } else { core::slice::from_raw_parts(data, len) };
    if crate::fs_session::with_fs(|fs| fs.write_file(&p, bytes)) { 0 } else { -1 }
}

#[no_mangle] pub unsafe extern "C" fn dw_fs_exists(path: *const u8) -> i32 {
    match cstr(path) {
        Some(p) => if crate::fs_session::with_fs(|fs| fs.exists(&p)) { 1 } else { 0 },
        None => 0,
    }
}

#[no_mangle] pub unsafe extern "C" fn dw_fs_is_dir(path: *const u8) -> i32 {
    match cstr(path) {
        Some(p) => if crate::fs_session::with_fs(|fs| fs.is_dir(&p)) { 1 } else { 0 },
        None => 0,
    }
}

#[no_mangle] pub unsafe extern "C" fn dw_fs_remove(path: *const u8) -> i32 {
    let Some(p) = cstr(path) else { return -1; };
    if crate::fs_session::with_fs(|fs| fs.remove(&p)) { 0 } else { -1 }
}

#[no_mangle] pub unsafe extern "C" fn dw_fs_mkdir(path: *const u8, recursive: i32) -> i32 {
    let Some(p) = cstr(path) else { return -1; };
    if crate::fs_session::with_fs(|fs| fs.mkdir(&p, recursive != 0)) { 0 } else { -1 }
}

/// List directory entries (excluding "." / ".."), newline separated, malloc'd.
#[no_mangle] pub unsafe extern "C" fn dw_fs_listdir(path: *const u8, out_len: *mut usize) -> *mut u8 {
    let Some(p) = cstr(path) else { return core::ptr::null_mut(); };
    match crate::fs_session::with_fs(|fs| fs.listdir(&p)) {
        Some(names) => {
            let mut out = Vec::new();
            for n in names { out.extend_from_slice(n.as_bytes()); out.push(b'\n'); }
            to_malloc(&out, out_len)
        }
        None => { if !out_len.is_null() { *out_len = 0; } core::ptr::null_mut() }
    }
}

/// File size in bytes, or -1 if missing.
#[no_mangle] pub unsafe extern "C" fn dw_fs_size(path: *const u8) -> i64 {
    match cstr(path) {
        Some(p) => crate::fs_session::with_fs(|fs| fs.size(&p)),
        None => -1,
    }
}

// ---- process / time ----

#[no_mangle] pub unsafe extern "C" fn dw_argc() -> i32 { crate::libc_extra::argc() }
#[no_mangle] pub unsafe extern "C" fn dw_argv(i: i32) -> *const u8 { crate::libc_extra::argv(i) }

/// Seconds since 1970-01-01 (Unix time) as f64.
#[no_mangle] pub extern "C" fn dw_time_interval_since_1970() -> f64 {
    use std::time::{SystemTime, UNIX_EPOCH};
    SystemTime::now().duration_since(UNIX_EPOCH).map(|d| d.as_secs_f64()).unwrap_or(0.0)
}

/// Current working directory into `buf` (NUL terminated). Returns length or -1.
#[no_mangle] pub unsafe extern "C" fn dw_getcwd(buf: *mut u8, len: usize) -> i32 {
    if buf.is_null() || len == 0 { return -1; }
    match crate::fs_session::with_fs(|fs| fs.current_dir()) {
        Some(s) => {
            let b = s.as_bytes();
            if b.len() + 1 > len { return -1; }
            core::ptr::copy_nonoverlapping(b.as_ptr(), buf, b.len());
            *buf.add(b.len()) = 0;
            b.len() as i32
        }
        None => -1,
    }
}

// ---- time formatting ----

extern "C" {
    fn localtime_r(t: *const i64, tm: *mut u8) -> *mut u8;
    fn strftime(s: *mut u8, max: usize, fmt: *const u8, tm: *const u8) -> usize;
}

/// Format a Unix timestamp with a strftime(3) format string into `out`
/// (NUL-terminated). Returns the written length or -1.
#[no_mangle] pub unsafe extern "C" fn dw_format_time(secs: f64, fmt: *const u8, out: *mut u8, outlen: usize) -> i32 {
    if fmt.is_null() || out.is_null() || outlen == 0 { return -1; }
    let t = secs as i64;
    let mut tm = [0u8; 128];
    if localtime_r(&t, tm.as_mut_ptr()).is_null() { return -1; }
    let n = strftime(out, outlen, fmt, tm.as_ptr());
    n as i32
}

/// Copy a file or directory tree from `src` to `dst`.
#[no_mangle] pub unsafe extern "C" fn dw_fs_copy(src: *const u8, dst: *const u8) -> i32 {
    let (Some(a), Some(b)) = (cstr(src), cstr(dst)) else { return -1; };
    if crate::fs_session::with_fs(|fs| fs.copy(&a, &b)) { 0 } else { -1 }
}

/// Move/rename a file or directory.
#[no_mangle] pub unsafe extern "C" fn dw_fs_move(src: *const u8, dst: *const u8) -> i32 {
    let (Some(a), Some(b)) = (cstr(src), cstr(dst)) else { return -1; };
    if crate::fs_session::with_fs(|fs| fs.move_path(&a, &b)) { 0 } else { -1 }
}

/// File modification time (seconds since 1970), or -1 on error.
#[no_mangle] pub unsafe extern "C" fn dw_fs_mtime(path: *const u8) -> f64 {
    match cstr(path) {
        Some(p) => crate::fs_session::with_fs(|fs| fs.mtime(&p)),
        None => -1.0,
    }
}

/// File mode bits of a path (0 on error).
#[no_mangle] pub unsafe extern "C" fn dw_fs_mode(path: *const u8) -> u32 {
    match cstr(path) {
        Some(p) => crate::fs_session::with_fs(|fs| fs.mode(&p)),
        None => 0,
    }
}


// ---- symlink / realpath helpers ----

#[no_mangle] pub unsafe extern "C" fn dw_fs_symlink(target: *const u8, linkpath: *const u8) -> i32 {
    let (Some(t), Some(l)) = (cstr(target), cstr(linkpath)) else { return -1; };
    if crate::fs_session::with_fs(|fs| fs.symlink(&t, &l)) { 0 } else { -1 }
}

#[no_mangle] pub unsafe extern "C" fn dw_fs_readlink(path: *const u8, out_len: *mut usize) -> *mut u8 {
    let Some(p) = cstr(path) else { return core::ptr::null_mut(); };
    match crate::fs_session::with_fs(|fs| fs.read_link(&p)) {
        Some(v) => to_malloc(v.as_bytes(), out_len),
        None => { if !out_len.is_null() { *out_len = 0; } core::ptr::null_mut() }
    }
}

#[no_mangle] pub unsafe extern "C" fn dw_fs_realpath(path: *const u8, out_len: *mut usize) -> *mut u8 {
    let Some(p) = cstr(path) else { return core::ptr::null_mut(); };
    match crate::fs_session::with_fs(|fs| fs.realpath(&p)) {
        Some(v) => to_malloc(v.as_bytes(), out_len),
        None => { if !out_len.is_null() { *out_len = 0; } core::ptr::null_mut() }
    }
}


#[no_mangle] pub unsafe extern "C" fn dw_fs_chdir(path: *const u8) -> i32 {
    let Some(p) = cstr(path) else { return -1; };
    if crate::fs_session::with_fs(|fs| fs.change_dir(&p)) { 0 } else { -1 }
}

#[no_mangle] pub unsafe extern "C" fn dw_fs_chmod(path: *const u8, mode: u32) -> i32 {
    let Some(p) = cstr(path) else { return -1; };
    if crate::fs_session::with_fs(|fs| fs.set_mode(&p, mode)) { 0 } else { -1 }
}

#[no_mangle] pub unsafe extern "C" fn dw_fs_symlink_stat(path: *const u8) -> i32 {
    let Some(p) = cstr(path) else { return 0; };
    if crate::fs_session::with_fs(|fs| fs.read_link(&p)).is_some() { 1 } else { 0 }
}

// ---- civil time (UTC) helpers: days_from_civil / civil_from_days ----

fn civil_from_days(z0: i64) -> (i64, i64, i64) {
    let z = z0 + 719468;
    let era = if z >= 0 { z } else { z - 146096 } / 146097;
    let doe = z - era * 146097;
    let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365;
    let y = yoe + era * 400;
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
    let mp = (5 * doy + 2) / 153;
    let d = doy - (153 * mp + 2) / 5 + 1;
    let m = if mp < 10 { mp + 3 } else { mp - 9 };
    (if m <= 2 { y + 1 } else { y }, m, d)
}

fn days_from_civil(y: i64, m: i64, d: i64) -> i64 {
    let y = if m <= 2 { y - 1 } else { y };
    let era = if y >= 0 { y } else { y - 399 } / 400;
    let yoe = y - era * 400;
    let mp = if m > 2 { m - 3 } else { m + 9 };
    let doy = (153 * mp + 2) / 5 + d - 1;
    let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;
    era * 146097 + doe - 719468
}

/// Fill `out[0..7]` with [year, month(1-12), day, hour, minute, second,
/// weekday(0=Sunday)] for a Unix timestamp (UTC).
#[no_mangle] pub unsafe extern "C" fn dw_time_components(secs: f64, out: *mut i32) {
    if out.is_null() { return; }
    let total = secs.floor() as i64;
    let days = total.div_euclid(86400);
    let rem = total.rem_euclid(86400);
    let (y, m, d) = civil_from_days(days);
    let wd = (days + 4).rem_euclid(7); // 1970-01-01 was Thursday(4)
    *out.add(0) = y as i32;
    *out.add(1) = m as i32;
    *out.add(2) = d as i32;
    *out.add(3) = (rem / 3600) as i32;
    *out.add(4) = ((rem % 3600) / 60) as i32;
    *out.add(5) = (rem % 60) as i32;
    *out.add(6) = wd as i32;
}

/// Seconds since 1970 for a UTC civil date/time; out-of-range fields are
/// normalised (month/day overflow rolls over like mktime).
#[no_mangle] pub extern "C" fn dw_epoch_from_civil(year: i32, month: i32, day: i32, hour: i32, minute: i32, second: i32) -> f64 {
    let (mut y, mut m) = (year as i64, month as i64);
    while m < 1 { m += 12; y -= 1; }
    while m > 12 { m -= 12; y += 1; }
    let days = days_from_civil(y, m, 1) + (day as i64 - 1);
    (days * 86400 + hour as i64 * 3600 + minute as i64 * 60 + second as i64) as f64
}

#[no_mangle] pub extern "C" fn dw_fs_free(p: *mut u8) { if !p.is_null() { unsafe { free(p); } } }
#[no_mangle] pub extern "C" fn dw_malloc(n: usize) -> *mut u8 { unsafe { malloc(n) } }
#[no_mangle] pub extern "C" fn dw_memcpy(d: *mut u8, s: *const u8, n: usize) -> *mut u8 { unsafe { memcpy(d, s, n) } }
#[no_mangle] pub unsafe extern "C" fn dw_strlen(s: *const u8) -> usize {
    if s.is_null() { return 0; }
    let mut n = 0usize; while *s.add(n) != 0 { n += 1; } n
}

/// Test hook: install a tiny in-memory FsSession (proves the shims route
/// through the FsSession abstraction instead of the host fs directly).
#[no_mangle] pub extern "C" fn dw_fs_install_memtest() -> i32 {
    crate::fs_session::install_memtest();
    1
}

/// Install a CUBEIMG1 rootfs image as the active FsSession backend (the same
/// image format the easyos `imagefs_rs` server serves). Returns 1 on success.
#[no_mangle] pub unsafe extern "C" fn dw_fs_install_image(path: *const u8) -> i32 {
    match cstr(path) {
        Some(p) => if crate::fs_session::install_image(&p) { 1 } else { 0 },
        None => 0,
    }
}

pub fn symbol_table() -> Vec<(&'static str, usize)> {
    vec![
        ("dw_fs_read_file", dw_fs_read_file as *const () as usize),
        ("dw_fs_write_file", dw_fs_write_file as *const () as usize),
        ("dw_fs_exists", dw_fs_exists as *const () as usize),
        ("dw_fs_is_dir", dw_fs_is_dir as *const () as usize),
        ("dw_fs_remove", dw_fs_remove as *const () as usize),
        ("dw_fs_mkdir", dw_fs_mkdir as *const () as usize),
        ("dw_fs_listdir", dw_fs_listdir as *const () as usize),
        ("dw_fs_size", dw_fs_size as *const () as usize),
        ("dw_fs_free", dw_fs_free as *const () as usize),
        ("dw_argc", dw_argc as *const () as usize),
        ("dw_argv", dw_argv as *const () as usize),
        ("dw_time_interval_since_1970", dw_time_interval_since_1970 as *const () as usize),
        ("dw_getcwd", dw_getcwd as *const () as usize),
        ("dw_malloc", dw_malloc as *const () as usize),
        ("dw_memcpy", dw_memcpy as *const () as usize),
        ("dw_strlen", dw_strlen as *const () as usize),
        ("dw_format_time", dw_format_time as *const () as usize),
        ("dw_fs_copy", dw_fs_copy as *const () as usize),
        ("dw_fs_move", dw_fs_move as *const () as usize),
        ("dw_fs_mtime", dw_fs_mtime as *const () as usize),
        ("dw_fs_mode", dw_fs_mode as *const () as usize),
        ("dw_fs_symlink", dw_fs_symlink as *const () as usize),
        ("dw_fs_readlink", dw_fs_readlink as *const () as usize),
        ("dw_fs_realpath", dw_fs_realpath as *const () as usize),
        ("dw_fs_chdir", dw_fs_chdir as *const () as usize),
        ("dw_fs_chmod", dw_fs_chmod as *const () as usize),
        ("dw_fs_symlink_stat", dw_fs_symlink_stat as *const () as usize),
        ("dw_time_components", dw_time_components as *const () as usize),
        ("dw_epoch_from_civil", dw_epoch_from_civil as *const () as usize),
        ("dw_fs_install_memtest", dw_fs_install_memtest as *const () as usize),
        ("dw_fs_install_image", dw_fs_install_image as *const () as usize),
    ]
}
