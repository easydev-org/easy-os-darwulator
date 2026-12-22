//! fs_shims — host file-system / process / time helpers exported to the
//! Swift Foundation surface (NSFileManager/NSData/NSProcessInfo/NSDate).
//!
//! On base-linux these call Rust std (the host Linux fs); on easyos the same
//! symbols will be routed to the FsSession VFS by `darwinserver`.

#![allow(non_snake_case)]

use core::ffi::c_void;

extern "C" {
    fn malloc(n: usize) -> *mut u8;
    fn free(p: *mut u8);
    fn memcpy(dst: *mut u8, src: *const u8, n: usize) -> *mut u8;
}

fn cstr(p: *const u8) -> Option<&'static str> {
    if p.is_null() { return None; }
    let mut n = 0usize;
    unsafe {
        while *p.add(n) != 0 { n += 1; if n > 65536 { return None; } }
        core::str::from_utf8(core::slice::from_raw_parts(p, n)).ok()
    }
}

fn to_malloc(data: &[u8], out_len: *mut usize) -> *mut u8 {
    let p = unsafe { malloc(data.len().max(1)) };
    if p.is_null() { return core::ptr::null_mut(); }
    if !data.is_empty() { unsafe { memcpy(p, data.as_ptr(), data.len()); } }
    if !out_len.is_null() { unsafe { *out_len = data.len(); } }
    p
}

/// Read a whole file. Returns a malloc'd buffer (caller frees with `_free`),
/// `*out_len` receives the byte count, or NULL on failure.
#[no_mangle] pub unsafe extern "C" fn dw_fs_read_file(path: *const u8, out_len: *mut usize) -> *mut u8 {
    let Some(p) = cstr(path) else { return core::ptr::null_mut(); };
    match std::fs::read(p) {
        Ok(v) => to_malloc(&v, out_len),
        Err(_) => { if !out_len.is_null() { *out_len = 0; } core::ptr::null_mut() }
    }
}

/// Write `len` bytes from `data` to `path`. Returns 0 on success, -1 on error.
#[no_mangle] pub unsafe extern "C" fn dw_fs_write_file(path: *const u8, data: *const u8, len: usize) -> i32 {
    let Some(p) = cstr(path) else { return -1; };
    let bytes = if data.is_null() || len == 0 { &[][..] } else { core::slice::from_raw_parts(data, len) };
    match std::fs::write(p, bytes) { Ok(_) => 0, Err(_) => -1 }
}

#[no_mangle] pub unsafe extern "C" fn dw_fs_exists(path: *const u8) -> i32 {
    match cstr(path) { Some(p) => if std::path::Path::new(p).exists() { 1 } else { 0 }, None => 0 }
}

#[no_mangle] pub unsafe extern "C" fn dw_fs_is_dir(path: *const u8) -> i32 {
    match cstr(path) { Some(p) => if std::path::Path::new(p).is_dir() { 1 } else { 0 }, None => 0 }
}

#[no_mangle] pub unsafe extern "C" fn dw_fs_remove(path: *const u8) -> i32 {
    let Some(p) = cstr(path) else { return -1; };
    let path = std::path::Path::new(p);
    let r = if path.is_dir() { std::fs::remove_dir_all(path) } else { std::fs::remove_file(path) };
    match r { Ok(_) => 0, Err(_) => -1 }
}

#[no_mangle] pub unsafe extern "C" fn dw_fs_mkdir(path: *const u8, recursive: i32) -> i32 {
    let Some(p) = cstr(path) else { return -1; };
    let path = std::path::Path::new(p);
    let r = if recursive != 0 { std::fs::create_dir_all(path) } else { std::fs::create_dir(path) };
    match r { Ok(_) => 0, Err(_) => -1 }
}

/// List directory entries (excluding "." / ".."), newline separated, malloc'd.
#[no_mangle] pub unsafe extern "C" fn dw_fs_listdir(path: *const u8, out_len: *mut usize) -> *mut u8 {
    let Some(p) = cstr(path) else { return core::ptr::null_mut(); };
    match std::fs::read_dir(p) {
        Ok(rd) => {
            let mut out = Vec::new();
            let mut names: Vec<String> = rd.filter_map(|e| e.ok()).map(|e| e.file_name().to_string_lossy().into_owned()).collect();
            names.sort();
            for n in names { out.extend_from_slice(n.as_bytes()); out.push(b'\n'); }
            to_malloc(&out, out_len)
        }
        Err(_) => { if !out_len.is_null() { *out_len = 0; } core::ptr::null_mut() }
    }
}

/// File size in bytes, or -1 if missing.
#[no_mangle] pub unsafe extern "C" fn dw_fs_size(path: *const u8) -> i64 {
    match cstr(path) {
        Some(p) => match std::fs::metadata(p) { Ok(m) => m.len() as i64, Err(_) => -1 },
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
    match std::env::current_dir() {
        Ok(p) => {
            let s = p.to_string_lossy();
            let b = s.as_bytes();
            if b.len() + 1 > len { return -1; }
            core::ptr::copy_nonoverlapping(b.as_ptr(), buf, b.len());
            *buf.add(b.len()) = 0;
            b.len() as i32
        }
        Err(_) => -1,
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


/// Copy a file or directory tree from `src` to `dst` (recursive when dir).
#[no_mangle] pub unsafe extern "C" fn dw_fs_copy(src: *const u8, dst: *const u8) -> i32 {
    let (Some(a), Some(b)) = (cstr(src), cstr(dst)) else { return -1; };
    let sp = std::path::Path::new(a);
    let dp = std::path::Path::new(b);
    fn copy_rec(sp: &std::path::Path, dp: &std::path::Path) -> std::io::Result<()> {
        let md = std::fs::metadata(sp)?;
        if md.is_dir() {
            std::fs::create_dir_all(dp)?;
            for e in std::fs::read_dir(sp)? {
                let e = e?;
                copy_rec(&e.path(), &dp.join(e.file_name()))?;
            }
            Ok(())
        } else {
            if let Some(par) = dp.parent() { if !par.as_os_str().is_empty() { let _ = std::fs::create_dir_all(par); } }
            std::fs::copy(sp, dp).map(|_| ())
        }
    }
    match copy_rec(sp, dp) { Ok(_) => 0, Err(_) => -1 }
}

/// Move/rename a file or directory.
#[no_mangle] pub unsafe extern "C" fn dw_fs_move(src: *const u8, dst: *const u8) -> i32 {
    let (Some(a), Some(b)) = (cstr(src), cstr(dst)) else { return -1; };
    match std::fs::rename(a, b) { Ok(_) => 0, Err(_) => -1 }
}

/// File modification time (seconds since 1970), or -1 on error.
#[no_mangle] pub unsafe extern "C" fn dw_fs_mtime(path: *const u8) -> f64 {
    let Some(p) = cstr(path) else { return -1.0; };
    match std::fs::metadata(p).and_then(|m| m.modified()) {
        Ok(t) => t.duration_since(std::time::UNIX_EPOCH).map(|d| d.as_secs_f64()).unwrap_or(-1.0),
        Err(_) => -1.0,
    }
}

/// File mode bits of a path (0 on error).
#[no_mangle] pub unsafe extern "C" fn dw_fs_mode(path: *const u8) -> u32 {
    let Some(p) = cstr(path) else { return 0; };
    use std::os::unix::fs::MetadataExt;
    match std::fs::metadata(p) { Ok(m) => m.mode(), Err(_) => 0 }
}


// ---- civil time (UTC) helpers: days_from_civil / civil_from_days ----

fn civil_from_days(z0: i64) -> (i64, i64, i64) {
    let z = z0 + 719468;
    let era = if z >= 0 { z } else { z - 146096 } / 146097;
    let doe = (z - era * 146097) as i64;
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
    // normalise months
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
        ("dw_time_components", dw_time_components as *const () as usize),
        ("dw_epoch_from_civil", dw_epoch_from_civil as *const () as usize),
    ]
}
