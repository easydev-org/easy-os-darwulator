//! CFString formatting helpers (C variadic trampolines) and CFURL.

use std::ffi::c_void;
use crate::{str_obj, obj_of, str_bytes, Obj};

extern "C" {
    fn vsnprintf(buf: *mut u8, n: usize, fmt: *const u8, ap: *mut c_void) -> i32;
    fn malloc(n: usize) -> *mut u8;
    fn free(p: *mut u8);
}

/// Darwin: CFStringRef CFStringCreateWithFormatAndArguments(CFAllocatorRef alloc,
/// CFDictionaryRef formatOptions, CFStringRef format, va_list arguments).
#[no_mangle] pub unsafe extern "C" fn CFStringCreateWithFormatAndArguments(
    _alloc: *const c_void, _opts: *const c_void, format: *const c_void, va: *mut c_void,
) -> *mut c_void {
    let Some(fmt) = str_bytes(format) else { return str_obj(Vec::new()); };
    let mut f = fmt; f.push(0);
    str_obj(format_va(&f, va))
}

fn format_va(fmt: &[u8], va: *mut c_void) -> Vec<u8> {
    if va.is_null() { return fmt[..fmt.len().saturating_sub(1)].to_vec(); }
    let mut copy = [0u8; 24];
    unsafe { core::ptr::copy_nonoverlapping(va as *const u8, copy.as_mut_ptr(), 24); }
    let mut cap = 256usize;
    loop {
        let p = unsafe { malloc(cap) };
        if p.is_null() { return Vec::new(); }
        let n = unsafe { vsnprintf(p, cap, fmt.as_ptr(), copy.as_mut_ptr() as *mut c_void) };
        if n >= 0 && (n as usize) < cap {
            let v = unsafe { core::slice::from_raw_parts(p, n as usize) }.to_vec();
            unsafe { free(p); }
            return v;
        }
        unsafe { free(p); }
        if n < 0 { return Vec::new(); }
        cap = (n as usize) + 1;
    }
}

/// Darwin: void CFStringAppendFormatAndArguments(CFMutableStringRef str,
/// CFDictionaryRef formatOptions, CFStringRef format, va_list arguments).
#[no_mangle] pub unsafe extern "C" fn CFStringAppendFormatAndArguments(
    s: *const c_void, _opts: *const c_void, format: *const c_void, va: *mut c_void,
) {
    let Some(fmt) = str_bytes(format) else { return; };
    let mut f = fmt; f.push(0);
    let v = format_va(&f, va);
    let sf = str_obj(v);
    crate::CFStringAppend(s, sf);
    crate::CFRelease(sf);
}

// ---- CFURL ---------------------------------------------------------------

pub const URL_TYPE_ID: u64 = 8;

#[derive(Clone)]
pub struct Url {
    /// Raw path or URL bytes (UTF-8), no NUL.
    pub bytes: Vec<u8>,
    pub is_file: bool,
    pub is_directory: bool,
}

pub fn url_obj(bytes: Vec<u8>, is_file: bool, is_directory: bool) -> *mut c_void {
    let mut b = bytes;
    if is_file && !is_directory && b.is_empty() { b = b"/".to_vec(); }
    crate::alloc_typed(URL_TYPE_ID, Obj::Url(Url { bytes: b, is_file, is_directory }))
}

fn url_of<'a>(p: *const c_void) -> Option<&'a Url> {
    let o = unsafe { obj_of(p) }?;
    match &o.obj { Obj::Url(u) => Some(u), _ => None }
}

#[no_mangle] pub extern "C" fn CFURLGetTypeID() -> u64 { URL_TYPE_ID }

/// CFURLCreateWithFileSystemPath(alloc, path, pathStyle, isDirectory)
/// pathStyle: 0 = POSIX, 1 = HFS, 2 = URL(Windows)
#[no_mangle] pub extern "C" fn CFURLCreateWithFileSystemPath(_alloc: *const c_void, path: *const c_void, style: i32, is_dir: u8) -> *mut c_void {
    if style != 0 { return std::ptr::null_mut(); }
    let Some(b) = str_bytes(path) else { return std::ptr::null_mut(); };
    let b = normalize_path(&b);
    url_obj(b, true, is_dir != 0)
}

/// CFURLCreateFromFileSystemRepresentation(alloc, bytes, len, isDirectory)
#[no_mangle] pub extern "C" fn CFURLCreateFromFileSystemRepresentation(_alloc: *const c_void, bytes: *const u8, len: isize, is_dir: u8) -> *mut c_void {
    if bytes.is_null() || len < 0 { return std::ptr::null_mut(); }
    let v = unsafe { std::slice::from_raw_parts(bytes, len as usize) }.to_vec();
    url_obj(normalize_path(&v), true, is_dir != 0)
}

/// CFURLCreateWithString(alloc, URLString, baseURL)
#[no_mangle] pub extern "C" fn CFURLCreateWithString(_alloc: *const c_void, s: *const c_void, _base: *const c_void) -> *mut c_void {
    let Some(b) = str_bytes(s) else { return std::ptr::null_mut(); };
    if let Some(rest) = b.strip_prefix(b"file://") {
        let path = if rest.is_empty() { b"/".to_vec() } else { rest.to_vec() };
        return url_obj(path, true, false);
    }
    url_obj(b, false, false)
}

fn normalize_path(p: &[u8]) -> Vec<u8> {
    if p.is_empty() { return b"/".to_vec(); }
    let mut v = p.to_vec();
    while v.len() > 1 && v.ends_with(b"/") { v.pop(); }
    v
}

/// CFURLCopyFileSystemPath(url, style) -> CFString (POSIX)
#[no_mangle] pub extern "C" fn CFURLCopyFileSystemPath(url: *const c_void, style: i32) -> *mut c_void {
    if style != 0 { return std::ptr::null_mut(); }
    match url_of(url) {
        Some(u) if u.is_file => str_obj(u.bytes.clone()),
        _ => std::ptr::null_mut(),
    }
}

/// CFURLGetFileSystemRepresentation(url, resolveAgainstBase, buffer, maxBufLen)
#[no_mangle] pub extern "C" fn CFURLGetFileSystemRepresentation(url: *const c_void, _resolve: u8, buf: *mut u8, maxlen: isize) -> bool {
    let Some(u) = url_of(url) else { return false; };
    if !u.is_file || buf.is_null() || maxlen <= 0 { return false; }
    let max = (maxlen as usize) - 1;
    if u.bytes.len() > max { return false; }
    unsafe { std::ptr::copy_nonoverlapping(u.bytes.as_ptr(), buf, u.bytes.len()); *buf.add(u.bytes.len()) = 0; }
    true
}

/// CFURLCopyLastPathComponent(url) -> CFString
#[no_mangle] pub extern "C" fn CFURLCopyLastPathComponent(url: *const c_void) -> *mut c_void {
    let Some(u) = url_of(url) else { return std::ptr::null_mut(); };
    let b = &u.bytes;
    let trimmed = if b.len() > 1 && b.ends_with(b"/") { &b[..b.len() - 1] } else { &b[..] };
    let comp = match trimmed.iter().rposition(|&c| c == b'/') {
        Some(i) => &trimmed[i + 1..],
        None => trimmed,
    };
    str_obj(comp.to_vec())
}

/// CFURLCopyPathExtension(url) -> CFString
#[no_mangle] pub extern "C" fn CFURLCopyPathExtension(url: *const c_void) -> *mut c_void {
    let Some(u) = url_of(url) else { return std::ptr::null_mut(); };
    let b = &u.bytes;
    let last = match b.iter().rposition(|&c| c == b'/') { Some(i) => &b[i + 1..], None => &b[..] };
    match last.iter().rposition(|&c| c == b'.') {
        Some(i) if i + 1 < last.len() => str_obj(last[i + 1..].to_vec()),
        _ => std::ptr::null_mut(),
    }
}

/// CFURLGetString(url) -> CFString (file URLs as file://...)
#[no_mangle] pub extern "C" fn CFURLGetString(url: *const c_void) -> *mut c_void {
    let Some(u) = url_of(url) else { return std::ptr::null_mut(); };
    if u.is_file {
        let mut v = b"file://".to_vec();
        v.extend_from_slice(&u.bytes);
        str_obj(v)
    } else {
        str_obj(u.bytes.clone())
    }
}

/// CFURLCopyAbsoluteURL(url) -> CFURL
#[no_mangle] pub extern "C" fn CFURLCopyAbsoluteURL(url: *const c_void) -> *mut c_void {
    match url_of(url) {
        Some(u) => url_obj(u.bytes.clone(), u.is_file, u.is_directory),
        None => std::ptr::null_mut(),
    }
}

/// CFURLCreateCopyAppendingPathComponent(alloc, url, pathComponent, isDirectory)
#[no_mangle] pub extern "C" fn CFURLCreateCopyAppendingPathComponent(_alloc: *const c_void, url: *const c_void, comp: *const c_void, is_dir: u8) -> *mut c_void {
    let Some(u) = url_of(url) else { return std::ptr::null_mut(); };
    let Some(c) = str_bytes(comp) else { return std::ptr::null_mut(); };
    let mut v = u.bytes.clone();
    if !v.ends_with(b"/") { v.push(b'/'); }
    v.extend_from_slice(&c);
    if is_dir != 0 && !v.ends_with(b"/") { v.push(b'/'); }
    url_obj(v, u.is_file, is_dir != 0)
}

pub fn symbol_table() -> Vec<(&'static str, usize)> {
    let mut t: Vec<(&'static str, usize)> = Vec::new();
    macro_rules! f { ($($n:ident),* $(,)?) => { $( t.push((concat!("_", stringify!($n)), $n as *const () as usize)); )* } }
    f!(
        CFURLGetTypeID, CFURLCreateWithFileSystemPath, CFURLCreateFromFileSystemRepresentation,
        CFURLCreateWithString, CFURLCopyFileSystemPath, CFURLGetFileSystemRepresentation,
        CFURLCopyLastPathComponent, CFURLCopyPathExtension, CFURLGetString,
        CFURLCopyAbsoluteURL, CFURLCreateCopyAppendingPathComponent,
        CFStringCreateWithFormatAndArguments, CFStringAppendFormatAndArguments,
    );
    t.push(("_CFURLCopyPath", CFURLCopyFileSystemPath as *const () as usize));
    t
}
