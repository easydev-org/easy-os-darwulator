//! corefoundation — minimal Rust CoreFoundation (C ABI) for darwulator.
//!
//! Phase 1 start: CFType/CFRetain/CFRelease, CFString (UTF-8 storage),
//! CFArray, CFDictionary (pointer-keyed with CFType callbacks), CFNumber,
//! CFBoolean, CFNull, CFData. Objects are heap boxes with a common header;
//! the public CF types are opaque pointers (as on Darwin).

#![cfg_attr(feature = "no-std", no_std)]
#![allow(non_snake_case)]

#[cfg(feature = "no-std")]
#[macro_use]
extern crate alloc;
#[cfg(feature = "no-std")]
extern crate core as std;
#[cfg(feature = "no-std")]
use alloc::{boxed::Box, format, string::{String, ToString}, vec, vec::Vec};
#[cfg(feature = "no-std")]
mod no_std_host;

use core::ffi::c_void;
use core::sync::atomic::{AtomicUsize, Ordering};

mod runloop;
mod format;
mod plist;
mod json;

// ---- type IDs ------------------------------------------------------------

pub const CF_TYPE_STRING: u64 = 1;
pub const CF_TYPE_ARRAY: u64 = 2;
pub const CF_TYPE_DICTIONARY: u64 = 3;
pub const CF_TYPE_NUMBER: u64 = 4;
pub const CF_TYPE_BOOLEAN: u64 = 5;
pub const CF_TYPE_NULL: u64 = 6;
pub const CF_TYPE_DATA: u64 = 7;
pub const CF_TYPE_DATE: u64 = 9;
pub const CF_TYPE_ERROR: u64 = 10;
pub const CF_TYPE_TIMEZONE: u64 = 11;

#[repr(C)]
pub(crate) struct Header {
    pub(crate) type_id: u64,
    pub(crate) rc: AtomicUsize,
}

pub(crate) enum Obj {
    String { utf8: Vec<u8>, cstr: Vec<u8>, utf16_len: usize },
    Array { items: Vec<*const c_void> },
    Dict { keys: Vec<*const c_void>, vals: Vec<*const c_void> },
    Number { kind: i32, bits: u64 },
    Boolean(bool),
    Null,
    Data(Vec<u8>),
    Date(f64),
    Url(format::Url),
    Error { domain: i64, code: i64, desc: Vec<u8> },
    TimeZone { name: Vec<u8> },
}

#[repr(C)]
pub(crate) struct CfObj {
    pub(crate) hdr: Header,
    pub(crate) obj: Obj,
}

pub(crate) unsafe fn obj_of<'a>(p: *const c_void) -> Option<&'a CfObj> {
    if p.is_null() { return None; }
    // Defensive: callers occasionally pass a C string / Swift buffer instead
    // of a CF object.  A real CfObj starts with { type_id: 1..=11, rc } so
    // requiring the type_id in range filters those out instead of faulting.
    let addr = p as usize;
    if addr < 0x10000 || addr > 0x0000_7fff_ffff_f000 { return None; }
    let o = &*(p as *const CfObj);
    let t = o.hdr.type_id;
    if !(1..=11).contains(&t) { return None; }
    Some(o)
}

pub(crate) fn str_obj(utf8: Vec<u8>) -> *mut c_void {
    let utf16_len = { let st = String::from_utf8_lossy(&utf8); utf16_len(&st) };
    let mut cstr = utf8.clone();
    cstr.push(0);
    alloc_obj(CF_TYPE_STRING, Obj::String { utf8, cstr, utf16_len })
}

fn alloc_obj(type_id: u64, obj: Obj) -> *mut c_void {
    let b = Box::new(CfObj { hdr: Header { type_id, rc: AtomicUsize::new(1) }, obj });
    Box::into_raw(b) as *mut c_void
}

pub(crate) fn alloc_typed(type_id: u64, obj: Obj) -> *mut c_void { alloc_obj(type_id, obj) }

fn type_id_of(p: *const c_void) -> u64 {
    unsafe { obj_of(p).map(|o| o.hdr.type_id).unwrap_or(0) }
}

fn is_cfobject(p: *const c_void) -> bool {
    if p.is_null() { return false; }
    let t = type_id_of(p);
    (1..=9).contains(&t) && unsafe { (*obj_of(p).unwrap()).hdr.rc.load(Ordering::Relaxed) } > 0
}

// ---- lifetime ------------------------------------------------------------

#[no_mangle] pub extern "C" fn CFRetain(p: *const c_void) -> *const c_void {
    if let Some(o) = unsafe { obj_of(p) } { o.hdr.rc.fetch_add(1, Ordering::Relaxed); }
    p
}

#[no_mangle] pub extern "C" fn CFRelease(p: *const c_void) {
    if p.is_null() { return; }
    let Some(o) = (unsafe { obj_of(p) }) else { return; };
    if o.hdr.rc.fetch_sub(1, Ordering::AcqRel) == 1 {
        // Release children of containers before freeing.
        unsafe {
            match &o.obj {
                Obj::Array { items } => for i in 0..items.len() { CFRelease(items[i]); },
                Obj::Dict { keys, vals } => {
                    for i in 0..keys.len() { CFRelease(keys[i]); CFRelease(vals[i]); }
                }
                _ => {}
            }
            drop(Box::from_raw(p as *mut CfObj));
        }
    }
}

#[no_mangle] pub extern "C" fn CFGetRetainCount(p: *const c_void) -> isize {
    unsafe { obj_of(p).map(|o| o.hdr.rc.load(Ordering::Relaxed) as isize).unwrap_or(0) }
}

#[no_mangle] pub extern "C" fn CFGetTypeID(p: *const c_void) -> u64 { type_id_of(p) }
#[no_mangle] pub extern "C" fn CFStringGetTypeID() -> u64 { CF_TYPE_STRING }
#[no_mangle] pub extern "C" fn CFArrayGetTypeID() -> u64 { CF_TYPE_ARRAY }
#[no_mangle] pub extern "C" fn CFDictionaryGetTypeID() -> u64 { CF_TYPE_DICTIONARY }
#[no_mangle] pub extern "C" fn CFNumberGetTypeID() -> u64 { CF_TYPE_NUMBER }
#[no_mangle] pub extern "C" fn CFBooleanGetTypeID() -> u64 { CF_TYPE_BOOLEAN }
#[no_mangle] pub extern "C" fn CFNullGetTypeID() -> u64 { CF_TYPE_NULL }
#[no_mangle] pub extern "C" fn CFDataGetTypeID() -> u64 { CF_TYPE_DATA }
#[no_mangle] pub extern "C" fn CFDateGetTypeID() -> u64 { CF_TYPE_DATE }

// ---- CFString ------------------------------------------------------------

fn utf16_len(s: &str) -> usize { s.encode_utf16().count() }

#[no_mangle] pub extern "C" fn CFStringCreateWithCString(_alloc: *const c_void, s: *const u8, _enc: u32) -> *mut c_void {
    if s.is_null() { return std::ptr::null_mut(); }
    let bytes = unsafe { std::ffi::CStr::from_ptr(s as *const i8) }.to_bytes().to_vec();
    str_obj(bytes)
}

#[no_mangle] pub extern "C" fn CFStringCreateWithBytes(_alloc: *const c_void, bytes: *const u8, len: isize, _enc: u32, _ext: u8) -> *mut c_void {
    if bytes.is_null() || len < 0 { return std::ptr::null_mut(); }
    let v = unsafe { std::slice::from_raw_parts(bytes, len as usize) }.to_vec();
    str_obj(v)
}

#[no_mangle] pub extern "C" fn CFStringCreateWithSubstring(_alloc: *const c_void, s: *const c_void, start: isize, len: isize) -> *mut c_void {
    let Some(o) = (unsafe { obj_of(s) }) else { return std::ptr::null_mut(); };
    if let Obj::String { utf8, .. } = &o.obj {
        let st = String::from_utf8_lossy(utf8);
        let units: Vec<u16> = st.encode_utf16().collect();
        if start < 0 || len < 0 || (start as usize) >= units.len() { return str_obj(Vec::new()); }
        let end = ((start + len) as usize).min(units.len());
        let sub = String::from_utf16_lossy(&units[start as usize..end]);
        return str_obj(sub.as_bytes().to_vec());
    }
    std::ptr::null_mut()
}

#[no_mangle] pub extern "C" fn CFStringGetLength(s: *const c_void) -> isize {
    match unsafe { obj_of(s) } { Some(o) => match &o.obj { Obj::String { utf16_len, .. } => *utf16_len as isize, _ => 0 }, None => 0 }
}

/// CFStringGetCString(str, buf, bufsize, encoding): writes NUL-terminated UTF-8.
#[no_mangle] pub extern "C" fn CFStringGetCString(s: *const c_void, buf: *mut u8, bufsize: isize, _enc: u32) -> bool {
    let Some(o) = (unsafe { obj_of(s) }) else { return false; };
    if let Obj::String { utf8, .. } = &o.obj {
        if buf.is_null() || bufsize <= 0 { return utf8.is_empty(); }
        let n = (bufsize as usize) - 1;
        let c = n.min(utf8.len());
        unsafe {
            std::ptr::copy_nonoverlapping(utf8.as_ptr(), buf, c);
            *buf.add(c) = 0;
        }
        true
    } else { false }
}

/// CFStringGetCStringPtr: our strings are contiguous UTF-8, so return the
/// internal pointer when the requested encoding is UTF-8 (0x08000100).
#[no_mangle] pub extern "C" fn CFStringGetCStringPtr(s: *const c_void, _enc: u32) -> *const u8 {
    let Some(o) = (unsafe { obj_of(s) }) else { return std::ptr::null(); };
    if let Obj::String { cstr, .. } = &o.obj { cstr.as_ptr() } else { std::ptr::null() }
}

/// CFStringGetCharactersPtr (UTF-16): not stored natively; null forces the
/// caller to use CFStringGetCharacters.
#[no_mangle] pub extern "C" fn CFStringGetCharactersPtr(_s: *const c_void) -> *const u16 { std::ptr::null() }

#[no_mangle] pub extern "C" fn CFStringGetCharacters(s: *const c_void, range: [isize; 2], buf: *mut u16) {
    let Some(o) = (unsafe { obj_of(s) }) else { return; };
    if let Obj::String { utf8, .. } = &o.obj {
        let st = String::from_utf8_lossy(utf8);
        let units: Vec<u16> = st.encode_utf16().collect();
        let start = range[0].max(0) as usize;
        let len = range[1].max(0) as usize;
        for i in 0..len {
            if start + i < units.len() { unsafe { *buf.add(i) = units[start + i]; } }
        }
    }
}

#[no_mangle] pub extern "C" fn CFStringGetMaximumSizeForEncoding(length: isize, _enc: u32) -> isize { length * 3 + 1 }

#[no_mangle] pub extern "C" fn CFStringCompare(a: *const c_void, b: *const c_void, _opts: u64) -> i32 {
    let (sa, sb) = (str_bytes(a), str_bytes(b));
    match (sa, sb) {
        (Some(x), Some(y)) => {
            let x = String::from_utf8_lossy(&x); let y = String::from_utf8_lossy(&y);
            if x < y { -1 } else if x > y { 1 } else { 0 }
        }
        _ => 0,
    }
}

pub(crate) fn cf_string_bytes(p: *const c_void) -> Option<Vec<u8>> { str_bytes(p) }

fn str_bytes(p: *const c_void) -> Option<Vec<u8>> {
    let o = unsafe { obj_of(p) }?;
    if let Obj::String { utf8, .. } = &o.obj { Some(utf8.clone()) } else { None }
}

#[no_mangle] pub extern "C" fn CFStringCreateCopy(alloc: *const c_void, s: *const c_void) -> *mut c_void {
    match str_bytes(s) {
        Some(b) => str_obj(b),
        None => { let _ = alloc; std::ptr::null_mut() }
    }
}

#[no_mangle] pub extern "C" fn CFStringGetUTF8CString(s: *const c_void, buf: *mut u8, size: isize) -> isize {
    let Some(b) = str_bytes(s) else { return 0; };
    if buf.is_null() || size <= 0 { return 0; }
    let n = (size as usize - 1).min(b.len());
    unsafe { std::ptr::copy_nonoverlapping(b.as_ptr(), buf, n); *buf.add(n) = 0; }
    (n + 1) as isize
}

// ---- CFArray -------------------------------------------------------------

#[no_mangle] pub extern "C" fn CFArrayCreate(_alloc: *const c_void, values: *const *const c_void, count: isize, _cb: *const c_void) -> *mut c_void {
    let mut items = Vec::new();
    if !values.is_null() && count > 0 {
        for i in 0..count as usize {
            let v = unsafe { *values.add(i) };
            if is_cfobject(v) { CFRetain(v); }
            items.push(v);
        }
    }
    alloc_obj(CF_TYPE_ARRAY, Obj::Array { items })
}

#[no_mangle] pub extern "C" fn CFArrayCreateMutable(_alloc: *const c_void, _cap: isize, _cb: *const c_void) -> *mut c_void {
    alloc_obj(CF_TYPE_ARRAY, Obj::Array { items: Vec::new() })
}

#[no_mangle] pub extern "C" fn CFArrayCreateCopy(_alloc: *const c_void, a: *const c_void) -> *mut c_void {
    let Some(o) = (unsafe { obj_of(a) }) else { return std::ptr::null_mut(); };
    if let Obj::Array { items } = &o.obj {
        for &it in items { if is_cfobject(it) { CFRetain(it); } }
        return alloc_obj(CF_TYPE_ARRAY, Obj::Array { items: items.clone() });
    }
    std::ptr::null_mut()
}

#[no_mangle] pub extern "C" fn CFArrayGetCount(a: *const c_void) -> isize {
    match unsafe { obj_of(a) } { Some(o) => match &o.obj { Obj::Array { items } => items.len() as isize, _ => 0 }, None => 0 }
}

#[no_mangle] pub extern "C" fn CFArrayGetValueAtIndex(a: *const c_void, idx: isize) -> *const c_void {
    match unsafe { obj_of(a) } {
        Some(o) => match &o.obj { Obj::Array { items } => items.get(idx as usize).copied().unwrap_or(std::ptr::null()), _ => std::ptr::null() },
        None => std::ptr::null(),
    }
}

#[no_mangle] pub extern "C" fn CFArrayAppendValue(a: *const c_void, v: *const c_void) {
    if let Some(m) = unsafe { (a as *mut CfObj).as_mut() } {
        if let Obj::Array { items } = &mut m.obj {
            if is_cfobject(v) { CFRetain(v); }
            items.push(v);
        }
    }
}

#[no_mangle] pub extern "C" fn CFArrayAppendArray(a: *const c_void, b: *const c_void, _range: [isize; 2]) {
    let Some(ob) = (unsafe { obj_of(b) }) else { return; };
    if let Obj::Array { items } = &ob.obj {
        for &it in items { CFArrayAppendValue(a, it); }
    }
}

#[no_mangle] pub extern "C" fn CFArrayRemoveAllValues(a: *const c_void) {
    if let Some(o) = unsafe { obj_of(a) } {
        let m = unsafe { &mut *(a as *mut CfObj) };
        if let Obj::Array { items } = &mut m.obj {
            for i in 0..items.len() { CFRelease(items[i]); }
            items.clear();
        }
        let _ = o;
    }
}

#[no_mangle] pub extern "C" fn CFArrayInsertValueAtIndex(a: *const c_void, idx: isize, v: *const c_void) {
    if let Some(m) = unsafe { (a as *mut CfObj).as_mut() } {
        if let Obj::Array { items } = &mut m.obj {
            let at = if idx < 0 { 0 } else if (idx as usize) > items.len() { items.len() } else { idx as usize };
            if is_cfobject(v) { CFRetain(v); }
            items.insert(at, v);
        }
    }
}

#[no_mangle] pub extern "C" fn CFArrayRemoveValueAtIndex(a: *const c_void, idx: isize) {
    if let Some(m) = unsafe { (a as *mut CfObj).as_mut() } {
        if let Obj::Array { items } = &mut m.obj {
            if idx >= 0 && (idx as usize) < items.len() {
                let v = items.remove(idx as usize);
                if is_cfobject(v) { CFRelease(v); }
            }
        }
    }
}

#[no_mangle] pub extern "C" fn CFArrayExchangeValuesAtIndices(a: *const c_void, i: isize, j: isize) {
    if let Some(m) = unsafe { (a as *mut CfObj).as_mut() } {
        if let Obj::Array { items } = &mut m.obj {
            if i >= 0 && j >= 0 && (i as usize) < items.len() && (j as usize) < items.len() {
                items.swap(i as usize, j as usize);
            }
        }
    }
}

// ---- CFDictionary --------------------------------------------------------

#[no_mangle] pub extern "C" fn CFDictionaryCreate(_alloc: *const c_void, keys: *const *const c_void, vals: *const *const c_void, count: isize, _kcb: *const c_void, _vcb: *const c_void) -> *mut c_void {
    let mut k = Vec::new();
    let mut v = Vec::new();
    if !keys.is_null() && !vals.is_null() && count > 0 {
        for i in 0..count as usize {
            let ki = unsafe { *keys.add(i) };
            let vi = unsafe { *vals.add(i) };
            if is_cfobject(ki) { CFRetain(ki); }
            if is_cfobject(vi) { CFRetain(vi); }
            k.push(ki); v.push(vi);
        }
    }
    alloc_obj(CF_TYPE_DICTIONARY, Obj::Dict { keys: k, vals: v })
}

#[no_mangle] pub extern "C" fn CFDictionaryCreateMutable(_alloc: *const c_void, _cap: isize, _kcb: *const c_void, _vcb: *const c_void) -> *mut c_void {
    alloc_obj(CF_TYPE_DICTIONARY, Obj::Dict { keys: Vec::new(), vals: Vec::new() })
}

fn dict_find(o: &CfObj, key: *const c_void) -> Option<usize> {
    if let Obj::Dict { keys, .. } = &o.obj {
        for (i, &k) in keys.iter().enumerate() {
            if k == key { return Some(i); }
            if let (Some(a), Some(b)) = (cstr_key(k), cstr_key(key)) {
                if a == b { return Some(i); }
            }
        }
    }
    None
}

/// Key bytes for a CFString object *or* a CFSTR("...") / __CFConstantString
/// record: { isa, flags, cstr, length } (the compiler emits these for
/// `CFSTR("PixelWidth")` and for our exported kCGImage* constants).
fn cstr_key(p: *const c_void) -> Option<Vec<u8>> {
    if let Some(b) = str_bytes(p) { return Some(b); }
    if p.is_null() { return None; }
    unsafe {
        let w = p as *const usize;
        let flags = *w.add(1);
        let cstr = *w.add(2) as *const u8;
        if cstr.is_null() || (flags & 0x7c8) == 0 { return None; }
        // CFSTR records carry the length in word 3; guard against garbage.
        let len = *w.add(3);
        if len == 0 || len > 4096 { return None; }
        let mut v = Vec::with_capacity(len);
        for i in 0..len { v.push(*cstr.add(i)); }
        Some(v)
    }
}

#[no_mangle] pub extern "C" fn CFDictionaryGetValueIfPresent(d: *const c_void, key: *const c_void, out: *mut *const c_void) -> u8 {
    let v = CFDictionaryGetValue(d, key);
    if !v.is_null() { if !out.is_null() { unsafe { *out = v; } } 1 } else { 0 }
}

#[no_mangle] pub extern "C" fn CFDictionaryGetValue(d: *const c_void, key: *const c_void) -> *const c_void {
    let Some(o) = (unsafe { obj_of(d) }) else { return std::ptr::null(); };
    if let Obj::Dict { vals, .. } = &o.obj {
        if let Some(i) = dict_find(o, key) { return vals[i]; }
    }
    std::ptr::null()
}

#[no_mangle] pub extern "C" fn CFDictionaryGetCount(d: *const c_void) -> isize {
    match unsafe { obj_of(d) } { Some(o) => match &o.obj { Obj::Dict { keys, .. } => keys.len() as isize, _ => 0 }, None => 0 }
}

#[no_mangle] pub extern "C" fn CFDictionarySetValue(d: *const c_void, key: *const c_void, val: *const c_void) {
    let Some(m) = (unsafe { (d as *mut CfObj).as_mut() }) else { return; };
    if let Obj::Dict { keys, vals } = &mut m.obj {
        if is_cfobject(key) { CFRetain(key); }
        if is_cfobject(val) { CFRetain(val); }
        if let Some(i) = dict_find_val(keys, key) {
            let oldv = vals[i];
            vals[i] = val;
            CFRelease(oldv);
        } else {
            keys.push(key);
            vals.push(val);
        }
    }
}

fn dict_find_val(keys: &[*const c_void], key: *const c_void) -> Option<usize> {
    for (i, &k) in keys.iter().enumerate() {
        if k == key { return Some(i); }
        if !is_cfobject(k) || !is_cfobject(key) { continue; }
        if let (Some(a), Some(b)) = (cstr_key(k), cstr_key(key)) { if a == b { return Some(i); } }
    }
    None
}

#[no_mangle] pub extern "C" fn CFDictionaryAddValue(d: *const c_void, key: *const c_void, val: *const c_void) {
    CFDictionarySetValue(d, key, val);
}

#[no_mangle] pub extern "C" fn CFDictionaryRemoveValue(d: *const c_void, key: *const c_void) {
    let Some(m) = (unsafe { (d as *mut CfObj).as_mut() }) else { return; };
    if let Obj::Dict { keys, vals } = &mut m.obj {
        if let Some(i) = dict_find_val(keys, key) {
            let (k, v) = (keys.remove(i), vals.remove(i));
            CFRelease(k); CFRelease(v);
        }
    }
}

#[no_mangle] pub extern "C" fn CFDictionaryRemoveAllValues(d: *const c_void) {
    let Some(m) = (unsafe { (d as *mut CfObj).as_mut() }) else { return; };
    if let Obj::Dict { keys, vals } = &mut m.obj {
        for i in 0..keys.len() { CFRelease(keys[i]); CFRelease(vals[i]); }
        keys.clear(); vals.clear();
    }
}

/// CFDictionaryGetKeysAndValues(dict, keys, values): fills caller arrays.
#[no_mangle] pub extern "C" fn CFDictionaryGetKeysAndValues(d: *const c_void, keys_out: *mut *const c_void, vals_out: *mut *const c_void) {
    let Some(o) = (unsafe { obj_of(d) }) else { return; };
    if let Obj::Dict { keys, vals } = &o.obj {
        unsafe {
            for i in 0..keys.len() {
                if !keys_out.is_null() { *keys_out.add(i) = keys[i]; }
                if !vals_out.is_null() { *vals_out.add(i) = vals[i]; }
            }
        }
    }
}

// ---- CFNumber ------------------------------------------------------------

// kCFNumberSInt8Type=1, SInt16=2, SInt32=3, SInt64=4, Float32=5, Float64=6,
// Char=7, Short=8, Int=9, Long=10, LongLong=11, Float=12, Double=13,
// CFIndex=14, NSInteger=15, CGFloat=16
#[no_mangle] pub extern "C" fn CFNumberCreate(_alloc: *const c_void, kind: i32, value: *const c_void) -> *mut c_void {
    if value.is_null() { return std::ptr::null_mut(); }
    let bits: u64 = unsafe {
        match kind {
            5 => (*(value as *const f32) as f64).to_bits(),
            6 | 16 => (*(value as *const f64)).to_bits(),
            1 | 7 => (*(value as *const i8)) as i64 as u64,
            2 | 8 => (*(value as *const i16)) as i64 as u64,
            3 | 9 => (*(value as *const i32)) as i64 as u64,
            _ => *(value as *const i64) as u64,
        }
    };
    alloc_obj(CF_TYPE_NUMBER, Obj::Number { kind, bits })
}

fn num_i64(o: &CfObj) -> Option<i64> {
    if let Obj::Number { kind, bits } = &o.obj {
        let v = match kind {
            5 => f32::from_bits(*bits as u32) as i64,
            6 | 16 => f64::from_bits(*bits) as i64,
            1 | 7 => (*bits as i8) as i64,
            2 | 8 => (*bits as i16) as i64,
            3 | 9 => (*bits as i32) as i64,
            _ => *bits as i64,
        };
        Some(v)
    } else { None }
}

fn num_f64(o: &CfObj) -> Option<f64> {
    if let Obj::Number { kind, bits } = &o.obj {
        let v = match kind {
            5 => f32::from_bits(*bits as u32) as f64,
            6 | 16 => f64::from_bits(*bits),
            1 | 7 => (*bits as i8) as f64,
            2 | 8 => (*bits as i16) as f64,
            3 | 9 => (*bits as i32) as f64,
            _ => *bits as i64 as f64,
        };
        Some(v)
    } else { None }
}

/// CFNumberGetValue(number, kind, valuePtr): writes the requested C type.
#[no_mangle] pub extern "C" fn CFNumberGetValue(n: *const c_void, kind: i32, out: *mut c_void) -> bool {
    let Some(o) = (unsafe { obj_of(n) }) else { return false; };
    let Some(iv) = num_i64(o) else { return false; };
    let fv = num_f64(o).unwrap_or(iv as f64);
    if out.is_null() { return false; }
    unsafe {
        match kind {
            1 | 7 => *(out as *mut i8) = iv as i8,
            2 | 8 => *(out as *mut i16) = iv as i16,
            3 | 9 => *(out as *mut i32) = iv as i32,
            5 => *(out as *mut f32) = fv as f32,
            6 | 16 => *(out as *mut f64) = fv,
            _ => *(out as *mut i64) = iv,
        }
    }
    true
}

#[no_mangle] pub extern "C" fn CFNumberGetByteSize(n: *const c_void) -> isize {
    let Some(o) = (unsafe { obj_of(n) }) else { return 8; };
    if let Obj::Number { kind, .. } = &o.obj {
        return match kind { 1 | 7 => 1, 2 | 8 => 2, 3 | 9 | 5 => 4, _ => 8 };
    }
    8
}

/// CFNumberIsFloatType
#[no_mangle] pub extern "C" fn CFNumberIsFloatType(n: *const c_void) -> bool {
    match unsafe { obj_of(n) } { Some(o) => matches!(&o.obj, Obj::Number { kind, .. } if matches!(kind, 5 | 6 | 12 | 13 | 16)), None => false }
}

// ---- CFBoolean -----------------------------------------------------------

static BOOL_TRUE: u8 = 1;
static BOOL_FALSE: u8 = 0;

fn bool_obj(v: bool) -> *mut c_void { alloc_obj(CF_TYPE_BOOLEAN, Obj::Boolean(v)) }

#[no_mangle] pub extern "C" fn CFBooleanGetValue(b: *const c_void) -> bool {
    match unsafe { obj_of(b) } { Some(o) => matches!(&o.obj, Obj::Boolean(true)), None => false }
}

/// CFBooleanTrue / CFBooleanFalse are data symbols on Darwin. We export
/// functions `dw_cf_boolean_true()` returning a singleton box; the symbol
/// table points CFBooleanTrue at a pointer-to-pointer global.
#[no_mangle] pub static mut kCFBooleanTrue: *const c_void = std::ptr::null();
#[no_mangle] pub static mut kCFBooleanFalse: *const c_void = std::ptr::null();
#[no_mangle] pub static kCFTypeDictionaryKeyCallBacks: [u64; 5] = [0; 5];
#[no_mangle] pub static kCFTypeDictionaryValueCallBacks: [u64; 5] = [0; 5];
#[no_mangle] pub static kCFTypeArrayCallBacks: [u64; 5] = [0; 5];

#[no_mangle] pub extern "C" fn CFBooleanInit() {
    unsafe {
        if kCFBooleanTrue.is_null() { kCFBooleanTrue = bool_obj(true); }
        if kCFBooleanFalse.is_null() { kCFBooleanFalse = bool_obj(false); }
    }
}

// ---- CFNull --------------------------------------------------------------

#[no_mangle] pub static mut kCFNull: *const c_void = std::ptr::null();
#[no_mangle] pub extern "C" fn CFNullInit() {
    unsafe { if kCFNull.is_null() { kCFNull = alloc_obj(CF_TYPE_NULL, Obj::Null); } }
}
pub fn init() { CFBooleanInit(); CFNullInit(); runloop::init(); init_bundle_keys(); }

// ---- CFData --------------------------------------------------------------

#[no_mangle] pub extern "C" fn CFDataCreate(_alloc: *const c_void, bytes: *const u8, len: isize) -> *mut c_void {
    let mut v = Vec::new();
    if !bytes.is_null() && len > 0 { v.extend_from_slice(unsafe { std::slice::from_raw_parts(bytes, len as usize) }); }
    alloc_obj(CF_TYPE_DATA, Obj::Data(v))
}

#[no_mangle] pub extern "C" fn CFDataCreateMutable(_alloc: *const c_void, _cap: isize) -> *mut c_void {
    alloc_obj(CF_TYPE_DATA, Obj::Data(Vec::new()))
}
#[no_mangle] pub extern "C" fn CFDataAppendBytes(d: *const c_void, bytes: *const u8, len: isize) {
    let Some(m) = (unsafe { (d as *mut CfObj).as_mut() }) else { return; };
    if let Obj::Data(v) = &mut m.obj {
        if !bytes.is_null() && len > 0 {
            v.extend_from_slice(unsafe { std::slice::from_raw_parts(bytes, len as usize) });
        }
    }
}
#[no_mangle] pub extern "C" fn CFDataDeleteBytes(d: *const c_void, range: [isize; 2]) {
    let Some(m) = (unsafe { (d as *mut CfObj).as_mut() }) else { return; };
    if let Obj::Data(v) = &mut m.obj {
        let start = range[0].max(0) as usize;
        let len = range[1].max(0) as usize;
        if start < v.len() {
            let end = (start + len).min(v.len());
            v.drain(start..end);
        }
    }
}
#[no_mangle] pub extern "C" fn CFDataGetLength(d: *const c_void) -> isize {
    match unsafe { obj_of(d) } { Some(o) => match &o.obj { Obj::Data(v) => v.len() as isize, _ => 0 }, None => 0 }
}

#[no_mangle] pub extern "C" fn CFDataGetBytePtr(d: *const c_void) -> *const u8 {
    match unsafe { obj_of(d) } { Some(o) => match &o.obj { Obj::Data(v) => v.as_ptr(), _ => std::ptr::null() }, None => std::ptr::null() }
}

#[no_mangle] pub extern "C" fn CFDataGetBytes(d: *const c_void, range: [isize; 2], buf: *mut u8) {
    let Some(o) = (unsafe { obj_of(d) }) else { return; };
    if let Obj::Data(v) = &o.obj {
        let start = range[0].max(0) as usize;
        let len = range[1].max(0) as usize;
        let avail = v.len().saturating_sub(start).min(len);
        if avail > 0 { unsafe { std::ptr::copy_nonoverlapping(v.as_ptr().add(start), buf, avail); } }
    }
}

// ---- equality / hash / description --------------------------------------

fn cf_equal(a: *const c_void, b: *const c_void) -> bool {
    if a == b { return true; }
    let (Some(x), Some(y)) = (unsafe { obj_of(a) }, unsafe { obj_of(b) }) else { return false; };
    if x.hdr.type_id != y.hdr.type_id { return false; }
    match (&x.obj, &y.obj) {
        (Obj::String { utf8: a, .. }, Obj::String { utf8: b, .. }) => a == b,
        (Obj::Number { .. }, Obj::Number { .. }) => num_f64(x) == num_f64(y),
        (Obj::Boolean(a), Obj::Boolean(b)) => a == b,
        (Obj::Null, Obj::Null) => true,
        (Obj::Data(a), Obj::Data(b)) => a == b,
        (Obj::Url(a), Obj::Url(b)) => a.bytes == b.bytes && a.is_file == b.is_file && a.is_directory == b.is_directory,
        (Obj::Array { items: a }, Obj::Array { items: b }) => a.len() == b.len() && a.iter().zip(b.iter()).all(|(&p, &q)| cf_equal(p, q)),
        (Obj::Dict { keys: ka, vals: va }, Obj::Dict { keys: kb, vals: vb }) => {
            ka.len() == kb.len() && ka.iter().zip(va.iter()).all(|(&k, &v)| {
                let Some(i) = dict_find(y, k) else { return false; };
                cf_equal(v, vb[i])
            })
        }
        _ => false,
    }
}

#[no_mangle] pub extern "C" fn CFEqual(a: *const c_void, b: *const c_void) -> bool { cf_equal(a, b) }

#[no_mangle] pub extern "C" fn CFHash(p: *const c_void) -> usize {
    let Some(o) = (unsafe { obj_of(p) }) else { return 0; };
    match &o.obj {
        Obj::String { utf8, .. } => {
            let mut h: u64 = 0xcbf29ce484222325;
            for &b in utf8 { h ^= b as u64; h = h.wrapping_mul(0x100000001b3); }
            h as usize
        }
        Obj::Number { .. } => num_f64(o).unwrap_or(0.0).to_bits() as usize,
        Obj::Boolean(b) => *b as usize,
        _ => p as usize,
    }
}

fn desc(p: *const c_void) -> String {
    let Some(o) = (unsafe { obj_of(p) }) else { return String::new(); };
    match &o.obj {
        Obj::String { utf8, .. } => format!("<CFString 0x{:x}>{{length = {}}}", p as usize, utf8.len()),
        Obj::Array { items } => format!("<CFArray 0x{:x}>{{type = immutable, count = {}}}", p as usize, items.len()),
        Obj::Dict { keys, .. } => format!("<CFDictionary 0x{:x}>{{type = immutable, count = {}}}", p as usize, keys.len()),
        Obj::Number { .. } => format!("<CFNumber 0x{:x}>{{value = {}}}", p as usize, num_i64(o).unwrap_or(0)),
        Obj::Boolean(b) => format!("<CFBoolean 0x{:x}>{{value = {}}}", p as usize, b),
        Obj::Null => "null".to_string(),
        Obj::Data(v) => format!("<CFData 0x{:x}>{{length = {}}}", p as usize, v.len()),
        Obj::Date(t) => format!("<CFDate 0x{:x}>{{absolute-time = {}}}", p as usize, t),
        Obj::Url(u) => format!("<CFURL 0x{:x}>{{path = {}}}", p as usize, String::from_utf8_lossy(&u.bytes)),
        Obj::Error { code, desc, .. } => format!("<CFError 0x{:x}>{{code = {}, desc = {}}}", p as usize, code, String::from_utf8_lossy(desc)),
        Obj::TimeZone { name } => format!("<CFTimeZone 0x{:x}>{{name = {}}}", p as usize, String::from_utf8_lossy(name)),
    }
}

#[no_mangle] pub extern "C" fn CFShow(p: *const c_void) {
    let s = desc(p);
    #[cfg(not(feature = "no-std"))]
    println!("{s}");
    #[cfg(feature = "no-std")]
    {
        let mut b = s.into_bytes();
        b.push(b'\n');
        unsafe { crate::no_std_host::write(1, b.as_ptr(), b.len()); }
    }
}

#[no_mangle] pub extern "C" fn CFShowStr(p: *const c_void) { CFShow(p); }

/// CFStringGetCString helper that allocates: useful from Swift (returns a
/// freshly malloc'd C string; free with CFStringFreeCString / free).
#[no_mangle] pub extern "C" fn dw_cfstring_cstr(p: *const c_void) -> *mut u8 {
    let Some(b) = str_bytes(p) else { return std::ptr::null_mut(); };
    let mut v = b.clone();
    v.push(0);
    let boxed = v.into_boxed_slice();
    Box::into_raw(boxed) as *mut u8
}


// ---- CFString mutable + helpers -----------------------------------------

/// CFStringCreateMutableCopy(alloc, capacity, theString): returns a new
/// mutable string object holding a copy of `s` (CFStringCreateMutable gives an
/// empty one).
#[no_mangle] pub extern "C" fn CFStringCreateMutable(_alloc: *const c_void, _cap: isize) -> *mut c_void {
    str_obj(Vec::new())
}

#[no_mangle] pub extern "C" fn CFStringCreateMutableCopy(_alloc: *const c_void, _cap: isize, s: *const c_void) -> *mut c_void {
    match str_bytes(s) { Some(b) => str_obj(b), None => str_obj(Vec::new()) }
}

#[no_mangle] pub extern "C" fn CFStringAppend(s: *const c_void, other: *const c_void) {
    let Some(ob) = str_bytes(other) else { return; };
    let Some(m) = (unsafe { (s as *mut CfObj).as_mut() }) else { return; };
    if let Obj::String { utf8, cstr, utf16_len } = &mut m.obj {
        utf8.extend_from_slice(&ob);
        cstr.clear();
        cstr.extend_from_slice(utf8);
        cstr.push(0);
        *utf16_len = utf16_len_of(utf8);
    }
}

#[no_mangle] pub extern "C" fn CFStringAppendCString(s: *const c_void, c: *const u8, _enc: u32) {
    if c.is_null() { return; }
    let b = unsafe { std::ffi::CStr::from_ptr(c as *const i8) }.to_bytes();
    let Some(m) = (unsafe { (s as *mut CfObj).as_mut() }) else { return; };
    if let Obj::String { utf8, cstr, utf16_len } = &mut m.obj {
        utf8.extend_from_slice(b);
        cstr.clear();
        cstr.extend_from_slice(utf8);
        cstr.push(0);
        *utf16_len = utf16_len_of(utf8);
    }
}

fn utf16_len_of(utf8: &[u8]) -> usize { utf16_len(&String::from_utf8_lossy(utf8)) }

#[no_mangle] pub extern "C" fn CFStringHasPrefix(s: *const c_void, pfx: *const c_void) -> bool {
    match (str_bytes(s), str_bytes(pfx)) { (Some(a), Some(b)) => a.starts_with(&b), _ => false }
}

#[no_mangle] pub extern "C" fn CFStringHasSuffix(s: *const c_void, sfx: *const c_void) -> bool {
    match (str_bytes(s), str_bytes(sfx)) { (Some(a), Some(b)) => a.ends_with(&b), _ => false }
}

/// CFStringGetIntValue: strict integer parse of the leading digits.
#[no_mangle] pub extern "C" fn CFStringGetIntValue(s: *const c_void) -> i32 {
    let Some(b) = str_bytes(s) else { return 0; };
    let st = String::from_utf8_lossy(&b);
    let t = st.trim_start();
    let mut end = 0usize;
    let bytes = t.as_bytes();
    if end < bytes.len() && (bytes[end] == b'-' || bytes[end] == b'+') { end += 1; }
    while end < bytes.len() && bytes[end].is_ascii_digit() { end += 1; }
    t[..end].parse::<i32>().unwrap_or(0)
}

/// CFStringGetDoubleValue
#[no_mangle] pub extern "C" fn CFStringGetDoubleValue(s: *const c_void) -> f64 {
    let Some(b) = str_bytes(s) else { return 0.0; };
    let st = String::from_utf8_lossy(&b);
    st.trim().parse::<f64>().unwrap_or(0.0)
}
#[no_mangle] pub extern "C" fn CFStringGetDoubleValue_impl(s: *const c_void) -> u64 { CFStringGetDoubleValue(s).to_bits() }

/// CFStringCreateWithFormat (no formatting; returns the literal format string).
#[no_mangle] pub extern "C" fn dw_cfstring_literal(c: *const u8) -> *mut c_void {
    if c.is_null() { return str_obj(Vec::new()); }
    str_obj(unsafe { std::ffi::CStr::from_ptr(c as *const i8) }.to_bytes().to_vec())
}

// ---- CFString encoding helpers ------------------------------------------

/// CFStringGetBytes(str, range, encoding, lossByte, isExternal, buffer,
/// maxBufLen, usedBufLen): UTF-8 / UTF-16 / ASCII conversions.
/// Encodings: UTF-8 = 0x08000100, UTF-16 = 0x0100, UTF-16BE = 0x10000100,
/// MacRoman/ASCII-ish = 0 / 0x0600; we treat unknown as UTF-8.
#[no_mangle] pub extern "C" fn CFStringGetBytes(s: *const c_void, range: [isize; 2], encoding: u32, _loss: u8, _ext: u8, buffer: *mut u8, max_len: isize, used: *mut isize) -> isize {
    let Some(o) = (unsafe { obj_of(s) }) else { return 0; };
    let Obj::String { utf8, .. } = &o.obj else { return 0; };
    let st = String::from_utf8_lossy(utf8);
    let units: Vec<u16> = st.encode_utf16().collect();
    let start = range[0].max(0) as usize;
    let len = range[1].max(0) as usize;
    let end = (start + len).min(units.len());
    if start >= units.len() { if !used.is_null() { unsafe { *used = 0; } } return 0; }
    let enc_utf16 = encoding == 0x0100 || encoding == 0x10000100 || encoding == 0x14000100;
    let out: Vec<u8> = if enc_utf16 {
        let mut v = Vec::new();
        for &u in &units[start..end] {
            if encoding == 0x0100 { v.extend_from_slice(&u.to_le_bytes()); } else { v.extend_from_slice(&u.to_be_bytes()); }
        }
        v
    } else {
        String::from_utf16_lossy(&units[start..end]).into_bytes()
    };
    if !used.is_null() { unsafe { *used = out.len() as isize; } }
    if !buffer.is_null() && max_len > 0 {
        let n = out.len().min(max_len as usize);
        unsafe { std::ptr::copy_nonoverlapping(out.as_ptr(), buffer, n); }
        n as isize
    } else {
        out.len() as isize
    }
}

/// CFStringCreateExternalRepresentation(alloc, str, encoding, lossByte) -> CFData
#[no_mangle] pub extern "C" fn CFStringCreateExternalRepresentation(_alloc: *const c_void, s: *const c_void, encoding: u32, _loss: u8) -> *mut c_void {
    let Some(o) = (unsafe { obj_of(s) }) else { return std::ptr::null_mut(); };
    let Obj::String { utf8, .. } = &o.obj else { return std::ptr::null_mut(); };
    let st = String::from_utf8_lossy(utf8);
    let bytes: Vec<u8> = if encoding == 0x0100 {
        let mut v = Vec::new();
        for u in st.encode_utf16() { v.extend_from_slice(&u.to_le_bytes()); }
        v
    } else { utf8.clone() };
    alloc_obj(CF_TYPE_DATA, Obj::Data(bytes))
}

/// CFStringCreateWithBytesNoCopy(alloc, bytes, len, encoding, isExternal, dealloc)
#[no_mangle] pub extern "C" fn CFStringCreateWithBytesNoCopy(_alloc: *const c_void, bytes: *const u8, len: isize, encoding: u32, _ext: u8, _dealloc: *const c_void) -> *mut c_void {
    if bytes.is_null() || len < 0 { return std::ptr::null_mut(); }
    let raw = unsafe { std::slice::from_raw_parts(bytes, len as usize) };
    let v: Vec<u8> = if encoding == 0x0100 {
        let mut units = Vec::with_capacity(raw.len() / 2);
        for ch in raw.chunks_exact(2) { units.push(u16::from_le_bytes([ch[0], ch[1]])); }
        String::from_utf16_lossy(&units).into_bytes()
    } else if encoding == 0x10000100 || encoding == 0x14000100 {
        let mut units = Vec::with_capacity(raw.len() / 2);
        for ch in raw.chunks_exact(2) { units.push(u16::from_be_bytes([ch[0], ch[1]])); }
        String::from_utf16_lossy(&units).into_bytes()
    } else { raw.to_vec() };
    str_obj(v)
}

/// kCFAllocatorNull: a non-null sentinel allocator (never freed).
#[no_mangle] pub static kCFAllocatorNull: u64 = 0;
/// kCFAllocatorDefault is NULL on Darwin (the default allocator).
#[no_mangle] pub static kCFAllocatorDefault: u64 = 0;
/// Seconds between 1970-01-01 and 2001-01-01 (CFAbsoluteTime epoch).
#[no_mangle] pub static kCFAbsoluteTimeIntervalSince1970: f64 = 978307200.0;

// ---- CFError -------------------------------------------------------------

#[no_mangle] pub extern "C" fn CFErrorGetTypeID() -> u64 { CF_TYPE_ERROR }
#[no_mangle] pub extern "C" fn CFErrorGetCode(err: *const c_void) -> isize {
    let Some(o) = (unsafe { obj_of(err) }) else { return 0; };
    if let Obj::Error { code, .. } = &o.obj { *code as isize } else { 0 }
}
#[no_mangle] pub extern "C" fn CFErrorCopyDescription(err: *const c_void) -> *mut c_void {
    let Some(o) = (unsafe { obj_of(err) }) else { return str_obj(b"Unknown error".to_vec()); };
    if let Obj::Error { desc, .. } = &o.obj { return str_obj(desc.clone()); }
    str_obj(b"Unknown error".to_vec())
}
#[no_mangle] pub extern "C" fn CFErrorGetDomain(err: *const c_void) -> *mut c_void {
    let Some(o) = (unsafe { obj_of(err) }) else { return str_obj(b"".to_vec()); };
    if let Obj::Error { domain, .. } = &o.obj {
        let s = match *domain { 1 => b"NSOSStatusErrorDomain".to_vec(), _ => b"DarwinErrorDomain".to_vec() };
        return str_obj(s);
    }
    str_obj(b"".to_vec())
}
/// CFErrorCreate(alloc, domain, code, userInfo) — used by Security/Foundation.
#[no_mangle] pub extern "C" fn CFErrorCreate(_alloc: *const c_void, _domain: *const c_void, code: isize, _info: *const c_void) -> *mut c_void {
    let d = format!("Error {}", code).into_bytes();
    alloc_obj(CF_TYPE_ERROR, Obj::Error { domain: 1, code: code as i64, desc: d })
}

// ---- CFTimeZone ----------------------------------------------------------

#[no_mangle] pub extern "C" fn CFTimeZoneGetTypeID() -> u64 { CF_TYPE_TIMEZONE }
#[no_mangle] pub extern "C" fn CFTimeZoneCopySystem() -> *mut c_void {
    // Read TZ env or default UTC; localtime is not needed for name purposes.
    #[cfg(not(feature = "no-std"))]
    let name = std::env::var("TZ").unwrap_or_else(|_| "GMT".to_string());
    #[cfg(feature = "no-std")]
    let name = {
        let p = unsafe { crate::no_std_host::getenv(b"TZ\0".as_ptr()) };
        if p.is_null() { String::from("GMT") } else {
            let mut v = Vec::new(); let mut i = 0usize;
            while unsafe { *p.add(i) } != 0 { v.push(unsafe { *p.add(i) }); i += 1; }
            String::from_utf8_lossy(&v).into_owned()
        }
    };
    alloc_obj(CF_TYPE_TIMEZONE, Obj::TimeZone { name: name.into_bytes() })
}
#[no_mangle] pub extern "C" fn CFTimeZoneResetSystem() {}
#[no_mangle] pub extern "C" fn CFTimeZoneGetName(tz: *const c_void) -> *mut c_void {
    if let Some(o) = unsafe { obj_of(tz) } {
        if let Obj::TimeZone { name } = &o.obj { return str_obj(name.clone()); }
    }
    str_obj(b"GMT".to_vec())
}

// ---- misc CoreFoundation helpers (GUI apps: KeyCastr/Sparkle) ------------

/// CFAutorelease(obj): we have no autorelease pools; return the object as-is.
#[no_mangle] pub extern "C" fn CFAutorelease(obj: *mut c_void) -> *mut c_void { obj }
/// CFMachPortCreateRunLoopSource(alloc, port, order): Mach ports are not
/// supported; return NULL so callers skip the source.
#[no_mangle] pub extern "C" fn CFMachPortCreateRunLoopSource(_alloc: *const c_void, _port: *const c_void, _order: isize) -> *mut c_void { std::ptr::null_mut() }
#[no_mangle] pub extern "C" fn CFMachPortCreate(_alloc: *const c_void, _cb: *const c_void, _ctx: *const c_void, _info: *mut u8) -> *mut c_void { std::ptr::null_mut() }
#[no_mangle] pub extern "C" fn CFMachPortInvalidate(_port: *const c_void) {}
/// CFPreferences: no user defaults database; return NULL / false.
#[no_mangle] pub extern "C" fn CFPreferencesCopyAppValue(_key: *const c_void, _app: *const c_void) -> *mut c_void { std::ptr::null_mut() }
#[no_mangle] pub extern "C" fn CFPreferencesAppSynchronize(_app: *const c_void) -> u8 { 1 }
#[no_mangle] pub extern "C" fn CFPreferencesSetAppValue(_key: *const c_void, _val: *const c_void, _app: *const c_void) {}
/// CFStringConvertEncodingToNSStringEncoding / back: NSString encodings match
/// CFString encodings for UTF-8/UTF-16/ASCII (identity is enough).
#[no_mangle] pub extern "C" fn CFStringConvertEncodingToNSStringEncoding(enc: u32) -> u64 { enc as u64 }
#[no_mangle] pub extern "C" fn CFStringConvertNSStringEncodingToEncoding(enc: u64) -> u32 { enc as u32 }
/// CFStringConvertIANACharSetNameToEncoding(name): "utf-8"/"utf8" -> UTF-8.
#[no_mangle] pub extern "C" fn CFStringConvertIANACharSetNameToEncoding(name: *const c_void) -> u32 {
    if let Some(o) = unsafe { obj_of(name) } {
        if let Obj::String { utf8, .. } = &o.obj {
            let n = String::from_utf8_lossy(utf8).to_ascii_lowercase();
            if n.contains("utf-8") || n == "utf8" { return 0x0800_0100; }
            if n.contains("utf-16") || n == "utf16" { return 0x0100; }
            if n.contains("ascii") || n.contains("us-ascii") { return 0x0600; }
            if n.contains("iso-8859-1") || n.contains("latin1") { return 0x0201; }
        }
    }
    u32::MAX
}
#[no_mangle] pub extern "C" fn CFStringConvertEncodingToIANACharSetName(enc: u32) -> *mut c_void {
    let s: &[u8] = match enc { 0x0800_0100 => b"utf-8", 0x0100 => b"utf-16", 0x0600 => b"us-ascii", 0x0201 => b"iso-8859-1", _ => b"utf-8" };
    str_obj(s.to_vec())
}
/// CFBundleCopyInfoDictionaryInDirectory(alloc, url): parse Contents/Info.plist
/// of a file URL (or the directory itself) as a CFDictionary.
#[no_mangle] pub extern "C" fn CFBundleCopyInfoDictionaryInDirectory(_alloc: *const c_void, url: *const c_void) -> *mut c_void {
    let Some(o) = (unsafe { obj_of(url) }) else { return core::ptr::null_mut(); };
    let path = match &o.obj {
        Obj::Url(u) => { let st = String::from_utf8_lossy(&u.bytes); st.strip_prefix("file://").unwrap_or(&st).to_string() }
        Obj::String { utf8, .. } => String::from_utf8_lossy(utf8).into_owned(),
        _ => return core::ptr::null_mut(),
    };
    #[cfg(not(feature = "no-std"))]
    {
        let p = std::path::Path::new(&path);
        let candidates = [p.join("Contents/Info.plist"), p.join("Info.plist"), p.to_path_buf()];
        for c in candidates {
            if let Some(data) = darwulator_hostsys::host().file_read_all(&c.to_string_lossy()) {
                let d = CFDataCreate(core::ptr::null(), data.as_ptr(), data.len() as isize);
                let mut fmt = 0u64;
                let r = plist::CFPropertyListCreateWithData(core::ptr::null(), d, 0, &mut fmt, core::ptr::null_mut());
                CFRelease(d);
                if !r.is_null() { return r; }
            }
        }
    }
    #[cfg(feature = "no-std")]
    { let _ = path; }
    core::ptr::null_mut()
}
#[no_mangle] pub static mut kCFBundleVersionKey: *const c_void = std::ptr::null();
#[no_mangle] pub static mut kCFBundleIdentifierKey: *const c_void = std::ptr::null();
#[no_mangle] pub static mut kCFBundleNameKey: *const c_void = std::ptr::null();
/// CFBundle*InfoDictionaryKey constants (CFStringRef) — init at CF init.
pub fn init_bundle_keys() {
    unsafe {
        if kCFBundleVersionKey.is_null() { kCFBundleVersionKey = str_obj(b"CFBundleVersion".to_vec()); }
        if kCFBundleIdentifierKey.is_null() { kCFBundleIdentifierKey = str_obj(b"CFBundleIdentifier".to_vec()); }
        if kCFBundleNameKey.is_null() { kCFBundleNameKey = str_obj(b"CFBundleName".to_vec()); }
    }
}

// ---- retain/release callbacks (exported for callers) ---------------------

#[no_mangle] pub extern "C" fn dw_cf_retain_cb(p: *const c_void, _info: *const c_void) -> *const c_void { CFRetain(p) }
#[no_mangle] pub extern "C" fn dw_cf_release_cb(p: *const c_void, _info: *const c_void) { CFRelease(p) }

/// Symbol table for the dyld host resolver.
pub fn symbol_table() -> Vec<(&'static str, usize)> {
    let mut t: Vec<(&'static str, usize)> = Vec::new();
    macro_rules! f { ($($n:ident),* $(,)?) => { $( t.push((concat!("_", stringify!($n)), $n as *const () as usize)); )* } }
    f!(
        CFRetain, CFRelease, CFGetRetainCount, CFGetTypeID,
        CFStringGetTypeID, CFArrayGetTypeID, CFDictionaryGetTypeID, CFNumberGetTypeID,
        CFBooleanGetTypeID, CFNullGetTypeID, CFDataGetTypeID, CFDateGetTypeID,
        CFStringCreateWithCString, CFStringCreateWithBytes, CFStringCreateWithSubstring,
        CFStringGetLength, CFStringGetCString, CFStringGetCStringPtr, CFStringGetCharactersPtr,
        CFStringGetCharacters, CFStringGetMaximumSizeForEncoding, CFStringCompare,
        CFStringCreateCopy, CFStringGetUTF8CString,
        CFStringCreateMutable, CFStringCreateMutableCopy, CFStringAppend, CFStringAppendCString,
        CFStringHasPrefix, CFStringHasSuffix, CFStringGetIntValue, CFStringGetDoubleValue,
        dw_cfstring_literal,
        CFArrayCreate, CFArrayCreateMutable, CFArrayCreateCopy, CFArrayGetCount,
        CFArrayGetValueAtIndex, CFArrayAppendValue, CFArrayAppendArray,
        CFArrayRemoveAllValues, CFArrayExchangeValuesAtIndices,
        CFDictionaryCreate, CFDictionaryCreateMutable, CFDictionaryGetValue, CFDictionaryGetCount,
        CFDictionarySetValue, CFDictionaryAddValue, CFDictionaryRemoveValue,
        CFDictionaryRemoveAllValues, CFDictionaryGetKeysAndValues,
        CFNumberCreate, CFNumberGetValue, CFNumberGetByteSize, CFNumberIsFloatType,
        CFBooleanInit, CFBooleanGetValue, CFNullInit,
        CFDataCreate, CFDataCreateMutable, CFDataAppendBytes, CFDataDeleteBytes, CFDataGetLength, CFDataGetBytePtr, CFDataGetBytes,
        CFEqual, CFHash, CFShow, CFShowStr, dw_cfstring_cstr,
        dw_cf_retain_cb, dw_cf_release_cb,
        CFStringGetBytes, CFStringCreateExternalRepresentation, CFStringCreateWithBytesNoCopy,
        CFErrorGetTypeID, CFErrorGetCode, CFErrorCopyDescription, CFErrorGetDomain, CFErrorCreate,
        CFTimeZoneGetTypeID, CFTimeZoneCopySystem, CFTimeZoneResetSystem, CFTimeZoneGetName,
        CFBundleGetBundleWithIdentifier, CFBundleGetFunctionPointerForName, CFBundleGetMainBundle, CFBundleCopyBundleURL, CFBundleGetIdentifier, CFBundleGetValueForInfoDictionaryKey, CFUUIDCreate, CFUUIDGetUUIDBytes, CFUUIDCreateString,
        CFArrayInsertValueAtIndex, CFArrayRemoveValueAtIndex, CFDictionaryGetValueIfPresent,
        CFAutorelease, CFMachPortCreateRunLoopSource, CFMachPortCreate, CFMachPortInvalidate,
        CFPreferencesCopyAppValue, CFPreferencesAppSynchronize, CFPreferencesSetAppValue,
        CFStringConvertEncodingToNSStringEncoding, CFStringConvertNSStringEncodingToEncoding,
        CFStringConvertIANACharSetNameToEncoding, CFStringConvertEncodingToIANACharSetName,
        CFBundleCopyInfoDictionaryInDirectory,
    );
    t.push(("_kCFAllocatorNull", &raw const kCFAllocatorNull as *const () as usize));
    t.push(("_kCFAllocatorDefault", &raw const kCFAllocatorDefault as *const () as usize));
    t.push(("__kCFBooleanTrue", &raw const kCFBooleanTrue as *const () as usize));
    t.push(("__kCFBooleanFalse", &raw const kCFBooleanFalse as *const () as usize));
    t.push(("__kCFBooleanTrue_dummy", &raw const kCFBooleanTrue as *const () as usize));
    t.push(("_kCFBundleVersionKey", &raw const kCFBundleVersionKey as *const () as usize));
    t.push(("_kCFBundleIdentifierKey", &raw const kCFBundleIdentifierKey as *const () as usize));
    t.push(("_kCFBundleNameKey", &raw const kCFBundleNameKey as *const () as usize));
    t.push(("_kCFAbsoluteTimeIntervalSince1970", &raw const kCFAbsoluteTimeIntervalSince1970 as *const () as usize));
    t.push(("_kCFBooleanTrue", &raw const kCFBooleanTrue as *const () as usize));
    t.push(("_kCFBooleanFalse", &raw const kCFBooleanFalse as *const () as usize));
    t.push(("_kCFTypeDictionaryKeyCallBacks", &raw const kCFTypeDictionaryKeyCallBacks as *const () as usize));
    t.push(("_kCFTypeDictionaryValueCallBacks", &raw const kCFTypeDictionaryValueCallBacks as *const () as usize));
    t.push(("_kCFTypeArrayCallBacks", &raw const kCFTypeArrayCallBacks as *const () as usize));
    t.push(("_kCFBooleanFalse", &raw const kCFBooleanFalse as *const () as usize));
    t.push(("_kCFNull", &raw const kCFNull as *const () as usize));
    t.extend(runloop::symbol_table());
    t.extend(format::symbol_table());
    t.extend(plist::symbol_table());
    t.extend(json::symbol_table());
    t
}

// ---- CFBundle lookups (used by CFBundleGetBundleWithIdentifier / function lookup) ----
#[no_mangle] pub extern "C" fn CFBundleGetBundleWithIdentifier(_ident: *const c_void) -> *const c_void { std::ptr::null() }
#[no_mangle] pub extern "C" fn CFBundleGetFunctionPointerForName(_bundle: *const c_void, _name: *const c_void) -> *const c_void { std::ptr::null() }
#[no_mangle] pub extern "C" fn CFBundleGetMainBundle() -> *const c_void { std::ptr::null() }
#[no_mangle] pub extern "C" fn CFBundleCopyBundleURL(_bundle: *const c_void) -> *const c_void { std::ptr::null() }
#[no_mangle] pub extern "C" fn CFBundleGetIdentifier(_bundle: *const c_void) -> *const c_void { std::ptr::null() }
#[no_mangle] pub extern "C" fn CFBundleGetValueForInfoDictionaryKey(_bundle: *const c_void, _key: *const c_void) -> *const c_void { std::ptr::null() }
#[no_mangle] pub extern "C" fn CFUUIDCreate(_alloc: *const c_void) -> *const c_void { std::ptr::null() }
#[no_mangle] pub extern "C" fn CFUUIDGetUUIDBytes(_uuid: *const c_void) -> [u8; 16] { [0u8; 16] }
#[no_mangle] pub extern "C" fn CFUUIDCreateString(_alloc: *const c_void, _uuid: *const c_void) -> *const c_void { std::ptr::null() }
