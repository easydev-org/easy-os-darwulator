//! CFString formatting helpers (C variadic trampolines) and CFURL.

#[cfg(feature = "no-std")]
use alloc::{string::String, vec::Vec};
use std::ffi::c_void;
use crate::{str_obj, obj_of, str_bytes, Obj};

#[cfg(not(feature = "no-std"))]
use darwulator_hostsys::hostlibc4::{vsnprintf, malloc, free};
#[cfg(feature = "no-std")]
use crate::no_std_host::{malloc, free, vsnprintf};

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

/// Resolve `rel` (URL reference) against `base` bytes per RFC 3986 §5.
fn resolve_ref(base: &[u8], rel: &[u8]) -> Vec<u8> {
    let split = |u: &[u8]| -> (Option<Vec<u8>>, Option<Vec<u8>>, Vec<u8>, Option<Vec<u8>>, Option<Vec<u8>>) {
        // returns (scheme, authority, path, query, fragment)
        let mut rest = u;
        let mut frag = None;
        if let Some(i) = rest.iter().position(|&c| c == b'#') { frag = Some(rest[i + 1..].to_vec()); rest = &rest[..i]; }
        let mut query = None;
        if let Some(i) = rest.iter().position(|&c| c == b'?') { query = Some(rest[i + 1..].to_vec()); rest = &rest[..i]; }
        let mut scheme = None;
        if let Some(i) = find_sub(rest, b"://") {
            scheme = Some(rest[..i].to_vec());
            rest = &rest[i + 3..];
        }
        // authority: up to '/' (or all if no slash)
        let mut auth = None;
        let mut path = rest.to_vec();
        if scheme.is_some() || rest.starts_with(b"//") {
            let r = if scheme.is_some() { rest } else { &rest[2..] };
            let end = r.iter().position(|&c| c == b'/').unwrap_or(r.len());
            auth = Some(r[..end].to_vec());
            path = r[end..].to_vec();
        }
        (scheme, auth, path, query, frag)
    };
    let (b_scheme, b_auth, b_path, b_query, _b_frag) = split(base);
    let (r_scheme, r_auth, r_path, r_query, r_frag) = split(rel);
    let has_scheme = r_scheme.is_some();
    let scheme = r_scheme.or(b_scheme.clone());
    let (auth, path, query) = if has_scheme {
        (r_auth, normalize_components(&r_path), r_query)
    } else if r_auth.is_some() {
        (r_auth, normalize_components(&r_path), r_query)
    } else if r_path.is_empty() {
        (b_auth, b_path, r_query.or(b_query))
    } else if r_path.starts_with(b"/") {
        (b_auth, normalize_components(&r_path), r_query)
    } else {
        // merge paths
        let mut merged = if b_path.is_empty() { b"/".to_vec() } else {
            match b_path.iter().rposition(|&c| c == b'/') { Some(i) => b_path[..i + 1].to_vec(), None => b"/".to_vec() }
        };
        merged.extend_from_slice(&r_path);
        (b_auth, normalize_components(&merged), r_query)
    };
    let mut out = Vec::new();
    if let Some(sc) = scheme { out.extend_from_slice(&sc); out.extend_from_slice(b"://"); }
    if let Some(a) = auth { out.extend_from_slice(&a); }
    out.extend_from_slice(&path);
    if let Some(q) = query { out.push(b'?'); out.extend_from_slice(&q); }
    if let Some(f) = r_frag { out.push(b'#'); out.extend_from_slice(&f); }
    out
}

/// CFURLCreateWithString(alloc, URLString, baseURL)
#[no_mangle] pub extern "C" fn CFURLCreateWithString(_alloc: *const c_void, s: *const c_void, base: *const c_void) -> *mut c_void {
    let Some(b) = str_bytes(s) else { return std::ptr::null_mut(); };
    // absolute-with-base resolution (relative references)
    if !base.is_null() {
        if !find_sub(&b, b"://").is_some() {
            let base_bytes: Vec<u8> = if let Some(u) = url_of(base) {
                if u.is_file { let mut v = b"file://".to_vec(); v.extend_from_slice(&u.bytes); v } else { u.bytes.clone() }
            } else { Vec::new() };
            if !base_bytes.is_empty() {
                let resolved = resolve_ref(&base_bytes, &b);
                if let Some(rest) = resolved.strip_prefix(b"file://") {
                    let po = path_only(rest);
                    let dir = po.ends_with(b"/");
                    return url_obj(rest.to_vec(), true, dir);
                }
                return url_obj(resolved, false, false);
            }
        }
    }
    if let Some(rest) = b.strip_prefix(b"file://") {
        let po = path_only(rest);
        let dir = po.ends_with(b"/");
        return url_obj(if po.is_empty() { b"/".to_vec() } else { rest.to_vec() }, true, dir);
    }
    url_obj(b, false, false)
}


fn find_sub(h: &[u8], n: &[u8]) -> Option<usize> {
    if n.is_empty() || h.len() < n.len() { return None; }
    for i in 0..=h.len() - n.len() {
        if &h[i..i + n.len()] == n { return Some(i); }
    }
    None
}

fn path_only(b: &[u8]) -> &[u8] {
    match b.iter().position(|&c| c == b'?' || c == b'#') { Some(i) => &b[..i], None => b }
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
        Some(u) if u.is_file => str_obj(path_only(&u.bytes).to_vec()),
        Some(u) => {
            // Non-file URLs: Apple returns the URL path component (without
            // scheme/authority/query/fragment).
            let b = path_only(&u.bytes);
            let rest = if let Some(i) = find_sub(b, b"://") { &b[i + 3..] } else { b };
            let path = match rest.iter().position(|&c| c == b'/') {
                Some(i) => rest[i..].to_vec(),
                None => Vec::new(),
            };
            str_obj(path)
        }
        _ => std::ptr::null_mut(),
    }
}

/// CFURLGetFileSystemRepresentation(url, resolveAgainstBase, buffer, maxBufLen)
#[no_mangle] pub extern "C" fn CFURLGetFileSystemRepresentation(url: *const c_void, _resolve: u8, buf: *mut u8, maxlen: isize) -> bool {
    let Some(u) = url_of(url) else { return false; };
    let pb = path_only(&u.bytes);
    if !u.is_file || buf.is_null() || maxlen <= 0 { return false; }
    let max = (maxlen as usize) - 1;
    if pb.len() > max { return false; }
    unsafe { std::ptr::copy_nonoverlapping(pb.as_ptr(), buf, pb.len()); *buf.add(pb.len()) = 0; }
    true
}

/// CFURLCreateFilePathURL(alloc, url, error) -> CFURL (file URL from path)
#[no_mangle] pub extern "C" fn CFURLCreateFilePathURL(_alloc: *const c_void, url: *const c_void, _err: *mut *mut c_void) -> *mut c_void {
    let Some(o) = (unsafe { obj_of(url) }) else { return std::ptr::null_mut(); };
    if let Obj::Url(u) = &o.obj {
        let mut b = u.bytes.clone();
        if !b.starts_with(b"file://") && !b.starts_with(b"/") { b.insert(0, b'/'); }
        return crate::alloc_typed(URL_TYPE_ID, Obj::Url(Url { bytes: b, is_file: true, is_directory: u.is_directory }));
    }
    std::ptr::null_mut()
}
#[no_mangle] pub extern "C" fn CFURLCreateFileReferenceURL(_alloc: *const c_void, url: *const c_void, _err: *mut *mut c_void) -> *mut c_void {
    CFURLCreateFilePathURL(_alloc, url, _err)
}
/// CFURLResourceIsReachable(url, error): 1 when the file path exists.
#[no_mangle] pub extern "C" fn CFURLResourceIsReachable(url: *const c_void, _err: *mut *mut c_void) -> u8 {
    let Some(o) = (unsafe { obj_of(url) }) else { return 0; };
    if let Obj::Url(u) = &o.obj {
        let st = String::from_utf8_lossy(&u.bytes);
        let p = st.strip_prefix("file://").unwrap_or(&st);
        #[cfg(not(feature = "no-std"))]
        if std::path::Path::new(p).exists() { return 1; }
    }
    0
}

/// CFURLCopyLastPathComponent(url) -> CFString
#[no_mangle] pub extern "C" fn CFURLCopyLastPathComponent(url: *const c_void) -> *mut c_void {
    let Some(u) = url_of(url) else { return std::ptr::null_mut(); };
    let b = path_only(&u.bytes);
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
    let b = path_only(&u.bytes);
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
    let suffix_start = v.iter().position(|&ch| ch == b'?' || ch == b'#').unwrap_or(v.len());
    let mut tail = v.split_off(suffix_start);
    if !v.ends_with(b"/") { v.push(b'/'); }
    v.extend_from_slice(&c);
    if is_dir != 0 && !v.ends_with(b"/") { v.push(b'/'); }
    v.append(&mut tail);
    url_obj(v, u.is_file, is_dir != 0)
}


/// Normalize POSIX path: collapse `.`/`..`/duplicate slashes (keep trailing
/// slash only if the input had one and is not root).
fn normalize_components(p: &[u8]) -> Vec<u8> {
    let had_trailing = p.len() > 1 && p.ends_with(b"/");
    let mut comps: Vec<&[u8]> = Vec::new();
    for c in p.split(|&b| b == b'/') {
        if c.is_empty() || c == b"." { continue; }
        if c == b".." { comps.pop(); continue; }
        comps.push(c);
    }
    let mut out: Vec<u8> = Vec::new();
    for c in &comps {
        out.push(b'/');
        out.extend_from_slice(c);
    }
    if out.is_empty() { out.push(b'/'); }
    if had_trailing && out != b"/" { out.push(b'/'); }
    out
}

/// CFURLCopyStandardizedURL(url) -> CFURL
#[no_mangle] pub extern "C" fn CFURLCopyStandardizedURL(url: *const c_void) -> *mut c_void {
    match url_of(url) {
        Some(u) if u.is_file => {
            let mut v = normalize_components(path_only(&u.bytes));
            if u.is_directory && !v.ends_with(b"/") && v != b"/" { v.push(b'/'); }
            url_obj(v, true, u.is_directory)
        }
        Some(u) => url_obj(u.bytes.clone(), false, false),
        None => std::ptr::null_mut(),
    }
}

/// CFURLCopyScheme(url) -> CFString (or NULL if no scheme).
#[no_mangle] pub extern "C" fn CFURLCopyScheme(url: *const c_void) -> *mut c_void {
    match url_of(url) {
        Some(u) if u.is_file => str_obj(b"file".to_vec()),
        Some(u) => {
            let b = &u.bytes;
            match b.iter().position(|&c| c == b':') {
                Some(i) if i > 0 => str_obj(b[..i].to_vec()),
                _ => std::ptr::null_mut(),
            }
        }
        None => std::ptr::null_mut(),
    }
}

/// CFURLCopyPath(url) -> CFString
#[no_mangle] pub extern "C" fn CFURLCopyPath(url: *const c_void) -> *mut c_void {
    match url_of(url) {
        Some(u) if u.is_file => str_obj(u.bytes.clone()),
        Some(u) => {
            let b = &u.bytes;
            // skip scheme://authority
            let start = if let Some(ss) = find_sub(b, b"://") {
                let after = ss + 3;
                b[after..].iter().position(|&c| c == b'/' || c == b'?' || c == b'#').map(|i| after + i).unwrap_or(b.len())
            } else if let Some(c) = b.iter().position(|&c| c == b'/' || c == b'?' || c == b'#') { c } else { b.len() };
            if start < b.len() && b[start] == b'/' {
                let rest = &b[start..];
                let end = rest.iter().position(|&c| c == b'?' || c == b'#').unwrap_or(rest.len());
                str_obj(rest[..end].to_vec())
            } else { str_obj(b"/".to_vec()) }
        }
        None => std::ptr::null_mut(),
    }
}

/// CFURLCopyStrictPath(url, &isAbsolute) -> CFString
#[no_mangle] pub extern "C" fn CFURLCopyStrictPath(url: *const c_void, is_abs: *mut u8) -> *mut c_void {
    let p = CFURLCopyPath(url);
    if is_abs.is_null() { return p; }
    let Some(b) = (unsafe { obj_of(p) }.and_then(|o| match &o.obj { Obj::String { utf8, .. } => Some(utf8.clone()), _ => None })) else { return p; };
    unsafe {
        if b.starts_with(b"/") { *is_abs = 1; crate::CFRelease(p); str_obj(b[1..].to_vec()) }
        else { *is_abs = 0; p }
    }
}

fn url_part(url: *const c_void, marker: u8) -> *mut c_void {
    let Some(u) = url_of(url) else { return std::ptr::null_mut(); };
    let b = &u.bytes;
    let start = if marker == b'#' {
        b.iter().position(|&c| c == b'#').map(|i| i + 1)
    } else if marker == b'?' {
        b.iter().position(|&c| c == b'?').map(|i| i + 1)
    } else { None };
    let s = match start { Some(s) => s, None => return std::ptr::null_mut() };
    let end = if marker == b'?' { b[s..].iter().position(|&c| c == b'#').map(|i| s + i).unwrap_or(b.len()) } else { b.len() };
    str_obj(b[s..end].to_vec())
}
#[no_mangle] pub extern "C" fn CFURLCopyQueryString(url: *const c_void, _delim: *const c_void) -> *mut c_void { url_part(url, b'?') }
#[no_mangle] pub extern "C" fn CFURLCopyFragment(url: *const c_void, _delim: *const c_void) -> *mut c_void { url_part(url, b'#') }

/// CFURLCreateCopyDeletingLastPathComponent(alloc, url)
#[no_mangle] pub extern "C" fn CFURLCreateCopyDeletingLastPathComponent(_alloc: *const c_void, url: *const c_void) -> *mut c_void {
    let Some(u) = url_of(url) else { return std::ptr::null_mut(); };
    let mut v = u.bytes.clone();
    while v.len() > 1 && v.ends_with(b"/") { v.pop(); }
    let cut = match v.iter().rposition(|&c| c == b'/') {
        Some(0) => 0,
        Some(i) => i,
        None => return url_obj(b"/".to_vec(), u.is_file, true),
    };
    let parent = if cut == 0 { b"/".to_vec() } else { v[..cut].to_vec() };
    url_obj(parent, u.is_file, true)
}

/// CFURLCreateCopyAppendingPathExtension(alloc, url, ext)
#[no_mangle] pub extern "C" fn CFURLCreateCopyAppendingPathExtension(_alloc: *const c_void, url: *const c_void, ext: *const c_void) -> *mut c_void {
    let Some(u) = url_of(url) else { return std::ptr::null_mut(); };
    let Some(e) = str_bytes(ext) else { return std::ptr::null_mut(); };
    let mut v = u.bytes.clone();
    if !e.is_empty() { v.push(b'.'); v.extend_from_slice(&e); }
    url_obj(v, u.is_file, u.is_directory)
}

/// CFURLCreateCopyDeletingPathExtension(alloc, url)
#[no_mangle] pub extern "C" fn CFURLCreateCopyDeletingPathExtension(_alloc: *const c_void, url: *const c_void) -> *mut c_void {
    let Some(u) = url_of(url) else { return std::ptr::null_mut(); };
    let v = &u.bytes;
    let last_slash = v.iter().rposition(|&c| c == b'/').map(|i| i + 1).unwrap_or(0);
    let mut out = v.clone();
    if let Some(dot) = v[last_slash..].iter().rposition(|&c| c == b'.') {
        if dot > 0 { out.truncate(last_slash + dot); }
    }
    url_obj(out, u.is_file, u.is_directory)
}

/// CFURLCopyPathComponents(url) -> CFArray of CFString
#[no_mangle] pub extern "C" fn CFURLCopyPathComponents(url: *const c_void) -> *mut c_void {
    use crate::{CFArrayCreateMutable, CFArrayAppendValue};
    let Some(u) = url_of(url) else { return std::ptr::null_mut(); };
    let arr = CFArrayCreateMutable(std::ptr::null(), 0, std::ptr::null());
    let p = if u.is_file { path_only(&u.bytes).to_vec() } else {
        let ps = CFURLCopyPath(url);
        let bytes = unsafe { obj_of(ps) }.and_then(|o| match &o.obj { Obj::String { utf8, .. } => Some(utf8.clone()), _ => None }).unwrap_or_else(|| b"/".to_vec());
        bytes
    };
    if p == b"/" { CFArrayAppendValue(arr, str_obj(b"/".to_vec())); return arr; }
    for c in p.split(|&b| b == b'/') {
        if c.is_empty() { continue; }
        CFArrayAppendValue(arr, str_obj(c.to_vec()));
    }
    arr
}

/// CFURLCopyResolvedFileSystemPath(url) -> CFString (realpath for file URLs).
#[no_mangle] pub extern "C" fn CFURLCopyResolvedFileSystemPath(url: *const c_void) -> *mut c_void {
    let Some(u) = url_of(url) else { return std::ptr::null_mut(); };
    if !u.is_file { return std::ptr::null_mut(); }
    let p = String::from_utf8_lossy(path_only(&u.bytes)).into_owned();
    #[cfg(feature = "no-std")]
    let _ = &p;
    #[cfg(not(feature = "no-std"))]
    {
        return match std::fs::canonicalize(&p) {
            Ok(c) => str_obj(c.to_string_lossy().as_bytes().to_vec()),
            Err(_) => str_obj(path_only(&u.bytes).to_vec()),
        };
    }
    #[cfg(feature = "no-std")]
    { let _ = p; str_obj(path_only(&u.bytes).to_vec()) }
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
        CFURLCopyStandardizedURL, CFURLCopyScheme, CFURLCopyPath, CFURLCopyStrictPath,
        CFURLCopyQueryString, CFURLCopyFragment, CFURLCreateCopyDeletingLastPathComponent,
        CFURLCreateCopyAppendingPathExtension, CFURLCreateCopyDeletingPathExtension,
        CFURLCopyPathComponents, CFURLCopyResolvedFileSystemPath,
        CFURLCreateFilePathURL, CFURLCreateFileReferenceURL, CFURLResourceIsReachable,
    );
    t
}
