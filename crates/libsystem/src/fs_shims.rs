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
    ]
}
