//! json — JSON encode/decode over CFType objects (C ABI for Foundation's
//! NSJSONSerialization).
//!
//! Parse produces CFDictionary/CFArray/CFString/CFNumber/CFBoolean/CFNull.
//! Serialize accepts the same CF graph and emits compact UTF-8 JSON.

#[cfg(feature = "no-std")]
use alloc::{string::String, vec::Vec};
use std::ffi::c_void;
use crate::{str_obj, obj_of, str_bytes, Obj, CFRetain, CFRelease, CF_TYPE_STRING, CF_TYPE_ARRAY,
            CF_TYPE_DICTIONARY, CF_TYPE_NUMBER, CF_TYPE_BOOLEAN, CF_TYPE_NULL,
            CFArrayCreateMutable, CFArrayAppendValue, CFDictionaryCreateMutable,
            CFDictionarySetValue, CFNumberCreate, CFBooleanGetValue, CFStringGetCStringPtr,
            kCFBooleanTrue, kCFBooleanFalse, kCFNull, CF_TYPE_DATA};

#[cfg(not(feature = "no-std"))]
#[inline] unsafe fn malloc(n: usize) -> *mut u8 { darwulator_hostsys::host().heap_alloc(n) }
#[cfg(not(feature = "no-std"))]
#[inline] unsafe fn free(p: *mut u8) { darwulator_hostsys::host().heap_free(p) }
#[cfg(not(feature = "no-std"))]
#[inline] unsafe fn memcpy(d: *mut u8, s: *const u8, n: usize) -> *mut u8 { darwulator_hostsys::host().mem_copy(d, s, n) }
#[cfg(feature = "no-std")]
#[inline] unsafe fn malloc(n: usize) -> *mut u8 { crate::no_std_host::malloc(n) }
#[cfg(feature = "no-std")]
#[inline] unsafe fn free(p: *mut u8) { crate::no_std_host::free(p) }
#[cfg(feature = "no-std")]
#[inline] unsafe fn memcpy(d: *mut u8, s: *const u8, n: usize) -> *mut u8 { crate::no_std_host::memcpy(d, s, n) }

fn cstr_ptr(p: *const c_void) -> *const u8 {
    if p.is_null() { return std::ptr::null(); }
    unsafe {
        match obj_of(p) {
            Some(o) => match &o.obj { Obj::String { cstr, .. } => cstr.as_ptr(), _ => std::ptr::null() },
            None => std::ptr::null(),
        }
    }
}

fn num_i64_or_f64(o: &crate::CfObj) -> Option<i64> {
    if let Obj::Number { kind, bits } = &o.obj {
        Some(match kind {
            5 => f32::from_bits(*bits as u32) as i64,
            6 | 16 => f64::from_bits(*bits) as i64,
            1 | 7 => (*bits as i8) as i64,
            2 | 8 => (*bits as i16) as i64,
            3 | 9 => (*bits as i32) as i64,
            _ => *bits as i64,
        })
    } else { None }
}
fn num_f64(o: &crate::CfObj) -> Option<f64> {
    if let Obj::Number { kind, bits } = &o.obj {
        Some(match kind {
            5 => f32::from_bits(*bits as u32) as f64,
            6 | 16 => f64::from_bits(*bits),
            1 | 7 => (*bits as i8) as f64,
            2 | 8 => (*bits as i16) as f64,
            3 | 9 => (*bits as i32) as f64,
            _ => *bits as i64 as f64,
        })
    } else { None }
}
fn is_float_kind(o: &crate::CfObj) -> bool {
    matches!(&o.obj, Obj::Number { kind, .. } if matches!(kind, 5 | 6 | 12 | 13 | 16))
}

// ---- parser ---------------------------------------------------------------

struct Parser<'a> {
    b: &'a [u8],
    i: usize,
}

impl<'a> Parser<'a> {
    fn ws(&mut self) {
        while self.i < self.b.len() && matches!(self.b[self.i], b' ' | b'\t' | b'\n' | b'\r') { self.i += 1; }
    }
    fn peek(&self) -> Option<u8> { self.b.get(self.i).copied() }
    fn parse_value(&mut self) -> Option<*mut c_void> {
        self.ws();
        match self.peek()? {
            b'{' => self.parse_object(),
            b'[' => self.parse_array(),
            b'"' => { let s = self.parse_string()?; Some(str_obj(s)) }
            b't' => { self.expect(b"true")?; Some(unsafe { CFRetain(kCFBooleanTrue) as *mut c_void }) }
            b'f' => { self.expect(b"false")?; Some(unsafe { CFRetain(kCFBooleanFalse) as *mut c_void }) }
            b'n' => { self.expect(b"null")?; Some(unsafe { CFRetain(kCFNull) as *mut c_void }) }
            b'-' | b'0'..=b'9' => self.parse_number(),
            _ => None,
        }
    }
    fn expect(&mut self, kw: &[u8]) -> Option<()> {
        if self.b.len() >= self.i + kw.len() && &self.b[self.i..self.i + kw.len()] == kw {
            self.i += kw.len(); Some(())
        } else { None }
    }
    fn parse_object(&mut self) -> Option<*mut c_void> {
        self.i += 1; // {
        let d = CFDictionaryCreateMutable(std::ptr::null(), 0, std::ptr::null(), std::ptr::null());
        self.ws();
        if self.peek() == Some(b'}') { self.i += 1; return Some(d); }
        loop {
            self.ws();
            if self.peek() != Some(b'"') { CFRelease(d); return None; }
            let key_bytes = self.parse_string()?;
            let key = str_obj(key_bytes);
            self.ws();
            if self.peek() != Some(b':') { CFRelease(key); CFRelease(d); return None; }
            self.i += 1;
            let val = match self.parse_value() { Some(v) => v, None => { CFRelease(key); CFRelease(d); return None; } };
            CFDictionarySetValue(d, key, val);
            CFRelease(key); CFRelease(val);
            self.ws();
            match self.peek()? {
                b',' => { self.i += 1; continue; }
                b'}' => { self.i += 1; return Some(d); }
                _ => { CFRelease(d); return None; }
            }
        }
    }
    fn parse_array(&mut self) -> Option<*mut c_void> {
        self.i += 1; // [
        let a = CFArrayCreateMutable(std::ptr::null(), 0, std::ptr::null());
        self.ws();
        if self.peek() == Some(b']') { self.i += 1; return Some(a); }
        loop {
            let v = match self.parse_value() { Some(v) => v, None => { CFRelease(a); return None; } };
            CFArrayAppendValue(a, v);
            CFRelease(v);
            self.ws();
            match self.peek()? {
                b',' => { self.i += 1; continue; }
                b']' => { self.i += 1; return Some(a); }
                _ => { CFRelease(a); return None; }
            }
        }
    }
    fn parse_string(&mut self) -> Option<Vec<u8>> {
        self.i += 1; // opening quote
        let mut out = Vec::new();
        while self.i < self.b.len() {
            let c = self.b[self.i];
            self.i += 1;
            match c {
                b'"' => return Some(out),
                b'\\' => {
                    if self.i >= self.b.len() { return None; }
                    let e = self.b[self.i];
                    self.i += 1;
                    match e {
                        b'"' => out.push(b'"'),
                        b'\\' => out.push(b'\\'),
                        b'/' => out.push(b'/'),
                        b'b' => out.push(8),
                        b'f' => out.push(12),
                        b'n' => out.push(b'\n'),
                        b'r' => out.push(b'\r'),
                        b't' => out.push(b'\t'),
                        b'u' => {
                            if self.i + 4 > self.b.len() { return None; }
                            let hex = std::str::from_utf8(&self.b[self.i..self.i + 4]).ok()?;
                            let cp = u32::from_str_radix(hex, 16).ok()?;
                            self.i += 4;
                            // Handle surrogate pair.
                            let ch = if (0xD800..0xDC00).contains(&cp) {
                                if self.i + 6 <= self.b.len() && &self.b[self.i..self.i + 2] == b"\\u" {
                                    let hex2 = std::str::from_utf8(&self.b[self.i + 2..self.i + 6]).ok()?;
                                    let lo = u32::from_str_radix(hex2, 16).ok()?;
                                    self.i += 6;
                                    char::from_u32(0x10000 + ((cp - 0xD800) << 10) + (lo - 0xDC00)).unwrap_or('\u{FFFD}')
                                } else { '\u{FFFD}' }
                            } else { char::from_u32(cp).unwrap_or('\u{FFFD}') };
                            let mut buf = [0u8; 4];
                            out.extend_from_slice(ch.encode_utf8(&mut buf).as_bytes());
                        }
                        _ => return None,
                    }
                }
                _ => out.push(c),
            }
        }
        None
    }
    fn parse_number(&mut self) -> Option<*mut c_void> {
        let start = self.i;
        if self.peek() == Some(b'-') { self.i += 1; }
        while self.i < self.b.len() && self.b[self.i].is_ascii_digit() { self.i += 1; }
        let mut is_float = false;
        if self.peek() == Some(b'.') { is_float = true; self.i += 1; while self.i < self.b.len() && self.b[self.i].is_ascii_digit() { self.i += 1; } }
        if matches!(self.peek(), Some(b'e') | Some(b'E')) {
            is_float = true; self.i += 1;
            if matches!(self.peek(), Some(b'+') | Some(b'-')) { self.i += 1; }
            while self.i < self.b.len() && self.b[self.i].is_ascii_digit() { self.i += 1; }
        }
        let s = std::str::from_utf8(&self.b[start..self.i]).ok()?;
        if !is_float {
            if let Ok(v) = s.parse::<i64>() {
                let mut x = v;
                let n = CFNumberCreate(std::ptr::null(), 4, &mut x as *mut i64 as *const c_void);
                return Some(n);
            }
        }
        let v: f64 = s.parse().ok()?;
        let mut x = v;
        Some(CFNumberCreate(std::ptr::null(), 6, &mut x as *mut f64 as *const c_void))
    }
}

/// Parse JSON `[ptr, ptr+len)` into a CF object tree (caller owns it).
#[no_mangle] pub unsafe extern "C" fn dw_cf_json_parse(ptr: *const u8, len: isize) -> *mut c_void {
    if ptr.is_null() || len <= 0 { return std::ptr::null_mut(); }
    let b = std::slice::from_raw_parts(ptr, len as usize);
    let mut p = Parser { b, i: 0 };
    let v = match p.parse_value() { Some(v) => v, None => return std::ptr::null_mut() };
    p.ws();
    if p.i != b.len() { CFRelease(v); return std::ptr::null_mut(); }
    v
}

// ---- serializer -----------------------------------------------------------

fn escape_into(s: &[u8], out: &mut String) {
    out.push('"');
    for &c in s {
        match c {
            b'"' => out.push_str("\\\""),
            b'\\' => out.push_str("\\\\"),
            b'\n' => out.push_str("\\n"),
            b'\r' => out.push_str("\\r"),
            b'\t' => out.push_str("\\t"),
            8 => out.push_str("\\b"),
            12 => out.push_str("\\f"),
            0..=0x1f => out.push_str(&format!("\\u{:04x}", c)),
            _ => out.push(c as char),
        }
    }
    out.push('"');
}

fn serialize_into(p: *const c_void, out: &mut String) -> bool {
    let Some(o) = (unsafe { obj_of(p) }) else { return false; };
    match &o.obj {
        Obj::String { utf8, .. } => {
            // Ensure valid UTF-8; invalid bytes map to replacement characters.
            let s = String::from_utf8_lossy(utf8);
            escape_into(s.as_bytes(), out);
            true
        }
        Obj::Error { .. } | Obj::TimeZone { .. } => false,
        Obj::Number { .. } => {
            if is_float_kind(o) {
                let f = num_f64(o).unwrap_or(0.0);
                if f.is_finite() { out.push_str(&format!("{}", f)); } else { out.push_str("null"); }
            } else {
                let i = num_i64_or_f64(o).unwrap_or(0);
                out.push_str(&format!("{}", i));
            }
            true
        }
        Obj::Boolean(true) => { out.push_str("true"); true }
        Obj::Boolean(false) => { out.push_str("false"); true }
        Obj::Null => { out.push_str("null"); true }
        Obj::Data(v) => {
            // JSON has no data type: base64 string.
            const T: &[u8] = b"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
            let mut enc = String::new();
            let mut i = 0;
            while i < v.len() {
                let b0 = v[i] as u32;
                let b1 = if i + 1 < v.len() { v[i + 1] as u32 } else { 0 };
                let b2 = if i + 2 < v.len() { v[i + 2] as u32 } else { 0 };
                let n = (b0 << 16) | (b1 << 8) | b2;
                enc.push(T[((n >> 18) & 63) as usize] as char);
                enc.push(T[((n >> 12) & 63) as usize] as char);
                if i + 1 < v.len() { enc.push(T[((n >> 6) & 63) as usize] as char); } else { enc.push('='); }
                if i + 2 < v.len() { enc.push(T[(n & 63) as usize] as char); } else { enc.push('='); }
                i += 3;
            }
            out.push('"'); out.push_str(&enc); out.push('"');
            true
        }
        Obj::Array { items } => {
            out.push('[');
            for (i, &it) in items.iter().enumerate() {
                if i > 0 { out.push(','); }
                if !serialize_into(it, out) { return false; }
            }
            out.push(']');
            true
        }
        Obj::Dict { keys, vals } => {
            out.push('{');
            for i in 0..keys.len() {
                if i > 0 { out.push(','); }
                let Some(kb) = str_bytes(keys[i]) else { return false; };
                let ks = String::from_utf8_lossy(&kb);
                escape_into(ks.as_bytes(), out);
                out.push(':');
                if !serialize_into(vals[i], out) { return false; }
            }
            out.push('}');
            true
        }
        Obj::Date(_) => { out.push_str("null"); true }
        Obj::Url(u) => {
            let s = String::from_utf8_lossy(&u.bytes);
            escape_into(s.as_bytes(), out);
            true
        }
    }
}

/// Serialize a CF object tree to compact JSON. Returns a malloc'd UTF-8 buffer
/// (not NUL-terminated); `*out_len` receives its length, or NULL on error.
#[no_mangle] pub unsafe extern "C" fn dw_cf_json_serialize(obj: *const c_void, out_len: *mut isize) -> *mut u8 {
    if !out_len.is_null() { *out_len = 0; }
    let mut s = String::new();
    if !serialize_into(obj, &mut s) { return std::ptr::null_mut(); }
    let b = s.as_bytes();
    let p = malloc(b.len().max(1));
    if p.is_null() { return std::ptr::null_mut(); }
    memcpy(p, b.as_ptr(), b.len());
    if !out_len.is_null() { *out_len = b.len() as isize; }
    p
}

pub fn symbol_table() -> Vec<(&'static str, usize)> {
    vec![
        ("dw_cf_json_parse", dw_cf_json_parse as *const () as usize),
        ("dw_cf_json_serialize", dw_cf_json_serialize as *const () as usize),
    ]
}
