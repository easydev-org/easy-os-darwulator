//! plist — minimal CFPropertyList XML reader/writer.
//!
//! Supports the CFPropertyList XML document type with the standard plist
//! element vocabulary: dict, array, string, integer, real, true, false, data,
//! date. Serialization emits an Apple-compatible XML plist; parsing yields
//! the same CFType graph our runtime uses (CFString/CFNumber/CFArray/
//! CFDictionary/CFBoolean/CFData).

#[cfg(feature = "no-std")]
use alloc::{format, string::{String, ToString}, vec, vec::Vec};
use std::ffi::c_void;
use crate::{str_obj, obj_of, str_bytes, Obj, CFRetain, CFRelease,
            CFArrayAppendValue, CFArrayCreateMutable, CFArrayGetCount, CFArrayGetValueAtIndex,
            CFDictionaryCreateMutable, CFDictionarySetValue, CFDictionaryGetValue,
            CFDictionaryGetCount, CFDictionaryGetKeysAndValues,
            CFNumberCreate, CFDataCreate, CFBooleanGetValue, CFGetTypeID, CFNumberGetValue,
            kCFBooleanTrue, kCFBooleanFalse, CF_TYPE_STRING, CF_TYPE_ARRAY, CF_TYPE_DICTIONARY,
            CF_TYPE_NUMBER, CF_TYPE_BOOLEAN, CF_TYPE_NULL, CF_TYPE_DATA, CF_TYPE_DATE};

#[repr(C)]
struct XmlPlistTag {
    _unused: u8,
}


/// Days since 1970-01-01 from civil date (Howard Hinnant's algorithm).
fn days_from_civil(y: i64, m: i64, d: i64) -> i64 {
    let y = if m <= 2 { y - 1 } else { y };
    let era = if y >= 0 { y } else { y - 399 } / 400;
    let yoe = y - era * 400;
    let mp = if m > 2 { m - 3 } else { m + 9 };
    let doy = (153 * mp + 2) / 5 + d - 1;
    let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;
    era * 146097 + doe - 719468
}

/// Civil date from days since 1970-01-01.
fn civil_from_days(z: i64) -> (i64, i64, i64) {
    let z = z + 719468;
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

/// Parse "YYYY-MM-DDTHH:MM:SSZ" (also without Z or with fractional seconds).
fn parse_iso_date(s: &str) -> Option<f64> {
    let t = s.trim().trim_end_matches('Z');
    let parts: Vec<&str> = t.split(|c| c == '-' || c == 'T' || c == ':').collect();
    if parts.len() < 3 { return None; }
    let y: i64 = parts[0].parse().ok()?;
    let mo: i64 = parts[1].parse().ok()?;
    let d: i64 = parts[2].parse().ok()?;
    if parts.len() == 3 {
        // date-only form
        return Some((days_from_civil(y, mo, d) * 86400) as f64);
    }
    let h: i64 = parts[3].parse().ok()?;
    let mi: i64 = parts[4].parse().ok()?;
    let sec_str = parts[5].split('.').next().unwrap_or("0");
    let se: i64 = sec_str.parse().unwrap_or(0);
    Some((days_from_civil(y, mo, d) * 86400 + h * 3600 + mi * 60 + se) as f64)
}

/// Format seconds since 1970 as "YYYY-MM-DDTHH:MM:SSZ".
#[inline]
fn f_floor(x: f64) -> f64 { let t = x as i64 as f64; if t > x { t - 1.0 } else { t } }

fn format_iso_date(t: f64) -> String {
    let secs = f_floor(t) as i64;
    let days = secs.div_euclid(86400);
    let rem = secs.rem_euclid(86400);
    let (y, m, d) = civil_from_days(days);
    format!("{:04}-{:02}-{:02}T{:02}:{:02}:{:02}Z", y, m, d, rem / 3600, (rem % 3600) / 60, rem % 60)
}
// ---- tiny XML parser -----------------------------------------------------

struct XmlNode {
    tag: String,
    children: Vec<XmlNode>,
    text: String,
}

fn decode_entities(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    let b = s.as_bytes();
    let mut i = 0;
    while i < b.len() {
        if b[i] == b'&' {
            if let Some(semi) = s[i..].find(';') {
                let ent = &s[i + 1..i + semi];
                let rep = match ent {
                    "lt" => "<".to_string(),
                    "gt" => ">".to_string(),
                    "amp" => "&".to_string(),
                    "quot" => "\"".to_string(),
                    "apos" => "'".to_string(),
                    _ => {
                        if let Some(hex) = ent.strip_prefix("#x").or_else(|| ent.strip_prefix("#X")) {
                            u32::from_str_radix(hex, 16).ok().and_then(char::from_u32).map(|c| c.to_string())
                        } else if let Some(dec) = ent.strip_prefix('#') {
                            dec.parse::<u32>().ok().and_then(char::from_u32).map(|c| c.to_string())
                        } else { None }
                    }.unwrap_or_else(|| format!("&{ent};")),
                };
                out.push_str(&rep);
                i += semi + 1;
                continue;
            }
        }
        let ch = s[i..].chars().next().unwrap();
        out.push(ch);
        i += ch.len_utf8();
    }
    out
}

fn escape_xml(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    for c in s.chars() {
        match c {
            '&' => out.push_str("&amp;"),
            '<' => out.push_str("&lt;"),
            '>' => out.push_str("&gt;"),
            _ => out.push(c),
        }
    }
    out
}

/// Parse an XML plist into a node tree; returns the root element (the plist
/// wrapper) or None.
fn parse_xml(s: &str) -> Option<XmlNode> {
    let b = s.as_bytes();
    let mut i = 0usize;
    let mut stack: Vec<XmlNode> = Vec::new();
    while i < b.len() {
        if b[i] != b'<' {
            // text
            let start = i;
            while i < b.len() && b[i] != b'<' { i += 1; }
            let txt = decode_entities(&s[start..i]);
            if let Some(top) = stack.last_mut() { top.text.push_str(&txt); }
            continue;
        }
        if s[i..].starts_with("<!--") {
            if let Some(e) = s[i..].find("-->") { i += e + 3; continue; } else { break; }
        }
        if s[i..].starts_with("<![CDATA[") {
            if let Some(e) = s[i..].find("]]>") {
                if let Some(top) = stack.last_mut() { top.text.push_str(&s[i + 9..i + e]); }
                i += e + 3;
                continue;
            } else { break; }
        }
        if s[i..].starts_with("<?") {
            if let Some(e) = s[i..].find("?>") { i += e + 2; continue; } else { break; }
        }
        if s[i..].starts_with("<!") {
            if let Some(e) = s[i..].find('>') { i += e + 1; continue; } else { break; }
        }
        if s[i..].starts_with("</") {
            if let Some(e) = s[i..].find('>') {
                let name = s[i + 2..i + e].trim().to_string();
                i += e + 1;
                if let Some(mut node) = stack.pop() {
                    node.tag = name;
                    if let Some(parent) = stack.last_mut() { parent.children.push(node); }
                    else { return Some(node); }
                }
            } else { break; }
        } else {
            // opening tag
            let start = i + 1;
            let mut j = start;
            while j < b.len() && b[j] != b'>' && b[j] != b'/' { j += 1; }
            let self_close = j < b.len() && b[j] == b'/';
            let name_full = s[start..j].trim();
            // strip attributes
            let name = name_full.split_whitespace().next().unwrap_or("").to_string();
            if let Some(e) = s[j..].find('>') {
                i = j + e + 1;
                let node = XmlNode { tag: name, children: Vec::new(), text: String::new() };
                if self_close {
                    if let Some(parent) = stack.last_mut() { parent.children.push(node); }
                    else { return Some(node); }
                } else {
                    stack.push(node);
                }
            } else { break; }
        }
    }
    stack.pop()
}

fn base64_decode(s: &str) -> Vec<u8> {
    let mut out = Vec::new();
    let mut buf = 0u32;
    let mut bits = 0u32;
    for c in s.bytes() {
        let v = match c {
            b'A'..=b'Z' => c - b'A',
            b'a'..=b'z' => c - b'a' + 26,
            b'0'..=b'9' => c - b'0' + 52,
            b'+' => 62,
            b'/' => 63,
            b'=' => break,
            _ => continue,
        } as u32;
        buf = (buf << 6) | v;
        bits += 6;
        if bits >= 8 {
            bits -= 8;
            out.push(((buf >> bits) & 0xff) as u8);
        }
    }
    out
}

fn base64_encode(data: &[u8]) -> String {
    const T: &[u8] = b"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    let mut out = String::new();
    let mut i = 0;
    while i < data.len() {
        let b0 = data[i] as u32;
        let b1 = if i + 1 < data.len() { data[i + 1] as u32 } else { 0 };
        let b2 = if i + 2 < data.len() { data[i + 2] as u32 } else { 0 };
        let n = (b0 << 16) | (b1 << 8) | b2;
        out.push(T[((n >> 18) & 63) as usize] as char);
        out.push(T[((n >> 12) & 63) as usize] as char);
        if i + 1 < data.len() { out.push(T[((n >> 6) & 63) as usize] as char); } else { out.push('='); }
        if i + 2 < data.len() { out.push(T[(n & 63) as usize] as char); } else { out.push('='); }
        i += 3;
    }
    out
}

// Convert an XML node (the value element) into a CF object. `invite` borrows
// the node tree only; the returned CF object is freshly created/owned.
fn node_to_cf(node: &XmlNode) -> *mut c_void {
    match node.tag.as_str() {
        "dict" => {
            let d = CFDictionaryCreateMutable(std::ptr::null(), 0, std::ptr::null(), std::ptr::null());
            let mut i = 0;
            while i + 1 < node.children.len() {
                let key_node = &node.children[i];
                let val_node = &node.children[i + 1];
                let key = str_obj(key_node.text.clone().into_bytes());
                let val = node_to_cf(val_node);
                CFDictionarySetValue(d, key, val);
                CFRelease(key); CFRelease(val);
                i += 2;
            }
            d
        }
        "array" => {
            let a = CFArrayCreateMutable(std::ptr::null(), 0, std::ptr::null());
            for ch in &node.children {
                let v = node_to_cf(ch);
                CFArrayAppendValue(a, v);
                CFRelease(v);
            }
            a
        }
        "string" => str_obj(node.text.clone().into_bytes()),
        "integer" => {
            let v: i64 = node.text.trim().parse().unwrap_or(0);
            let mut x = v;
            CFNumberCreate(std::ptr::null(), 4, &mut x as *mut i64 as *const c_void)
        }
        "real" => {
            let v: f64 = node.text.trim().parse().unwrap_or(0.0);
            let mut x = v;
            CFNumberCreate(std::ptr::null(), 6, &mut x as *mut f64 as *const c_void)
        }
        "true" => unsafe { CFRetain(kCFBooleanTrue) as *mut c_void },
        "false" => unsafe { CFRetain(kCFBooleanFalse) as *mut c_void },
        "data" => {
            let bytes = base64_decode(node.text.trim());
            CFDataCreate(std::ptr::null(), bytes.as_ptr(), bytes.len() as isize)
        }
        "date" => {
            let t = parse_iso_date(&node.text).unwrap_or(0.0);
            crate::runloop::CFDateCreate(std::ptr::null(), t)
        }
        _ => str_obj(Vec::new()),
    }
}

// ---- binary plist (bplist00) reader/writer --------------------------------

fn rd_u8(b: &[u8], o: usize) -> u8 { if o < b.len() { b[o] } else { 0 } }
fn rd_be16(b: &[u8], o: usize) -> u16 { ((rd_u8(b, o) as u16) << 8) | rd_u8(b, o + 1) as u16 }
fn rd_be32(b: &[u8], o: usize) -> u32 { ((rd_be16(b, o) as u32) << 16) | rd_be16(b, o + 2) as u32 }
fn rd_be64(b: &[u8], o: usize) -> u64 { ((rd_be32(b, o) as u64) << 32) | rd_be32(b, o + 4) as u64 }

struct BPList<'a> { b: &'a [u8], off_size: usize, ref_size: usize, top: u64, table: usize }

impl<'a> BPList<'a> {
    fn obj_off(&self, idx: u64) -> Option<usize> {
        let o = self.table + (idx as usize) * self.off_size;
        if o + self.off_size > self.b.len() { return None; }
        Some(match self.off_size {
            1 => rd_u8(self.b, o) as usize,
            2 => rd_be16(self.b, o) as usize,
            4 => rd_be32(self.b, o) as usize,
            8 => rd_be64(self.b, o) as usize,
            _ => return None,
        })
    }
    fn read_ref(&self, off: usize) -> Option<u64> {
        if off + self.ref_size > self.b.len() { return None; }
        Some(match self.ref_size {
            1 => rd_u8(self.b, off) as u64,
            2 => rd_be16(self.b, off) as u64,
            4 => rd_be32(self.b, off) as u64,
            8 => rd_be64(self.b, off),
            _ => return None,
        })
    }
    fn len_from_marker(&self, off: &mut usize, lo: u8) -> usize {
        if lo != 0xF { return lo as usize; }
        let m = rd_u8(self.b, *off);
        *off += 1;
        let n = 1usize << (m & 0xF);
        let mut v = 0usize;
        for i in 0..n { v = (v << 8) | rd_u8(self.b, *off + i) as usize; }
        *off += n;
        v
    }
    fn parse(&self, idx: u64, depth: usize) -> *mut c_void {
        if depth > 64 { return std::ptr::null_mut(); }
        let Some(off) = self.obj_off(idx) else { return std::ptr::null_mut(); };
        let marker = rd_u8(self.b, off);
        let mut p = off + 1;
        match marker >> 4 {
            0x0 => match marker & 0xF {
                // Apple bplist: 0x00 null, 0x08 false, 0x09 true.
                0x0 => unsafe { CFRetain(crate::kCFNull) as *mut c_void },
                0x8 => unsafe { CFRetain(kCFBooleanFalse) as *mut c_void },
                0x9 => unsafe { CFRetain(kCFBooleanTrue) as *mut c_void },
                _ => std::ptr::null_mut(),
            },
            0x1 => {
                // int: 2^(marker&0xf) bytes, big-endian
                let n = 1usize << (marker & 0xF);
                let mut v: i64 = 0;
                for i in 0..n.min(8) { v = (v << 8) | rd_u8(self.b, p + i) as i64; }
                // sign-extend for < 8 bytes
                if n < 8 { let bits = n * 8; v = (v << (64 - bits)) >> (64 - bits); }
                CFNumberCreate(std::ptr::null(), 4, &v as *const i64 as *const c_void)
            }
            0x2 => {
                let n = 1usize << (marker & 0xF);
                let v: f64 = if n == 4 { f32::from_bits(rd_be32(self.b, p)) as f64 } else { f64::from_bits(rd_be64(self.b, p)) };
                CFNumberCreate(std::ptr::null(), 6, &v as *const f64 as *const c_void)
            }
            0x3 => {
                let v: f64 = f64::from_bits(rd_be64(self.b, p));
                crate::runloop::CFDateCreate(std::ptr::null(), v)
            }
            0x4 => {
                let mut q = p;
                let n = self.len_from_marker(&mut q, marker & 0xF);
                if q + n > self.b.len() { return std::ptr::null_mut(); }
                CFDataCreate(std::ptr::null(), self.b[q..q + n].as_ptr(), n as isize)
            }
            0x5 => {
                let mut q = p;
                let n = self.len_from_marker(&mut q, marker & 0xF);
                if q + n > self.b.len() { return std::ptr::null_mut(); }
                let bytes = &self.b[q..q + n];
                crate::str_obj(bytes.to_vec())
            }
            0x6 => {
                // UTF-16BE string
                let mut q = p;
                let n = self.len_from_marker(&mut q, marker & 0xF); // number of UTF-16 units
                if q + n * 2 > self.b.len() { return std::ptr::null_mut(); }
                let mut u = Vec::with_capacity(n);
                for i in 0..n { u.push(((rd_u8(self.b, q + i * 2) as u16) << 8) | rd_u8(self.b, q + i * 2 + 1) as u16); }
                let s = String::from_utf16_lossy(&u);
                crate::str_obj(s.into_bytes())
            }
            0xA => {
                let mut q = p;
                let n = self.len_from_marker(&mut q, marker & 0xF);
                let arr = CFArrayCreateMutable(std::ptr::null(), 0, std::ptr::null());
                for i in 0..n {
                    let Some(r) = self.read_ref(q + i * self.ref_size) else { break; };
                    let v = self.parse(r, depth + 1);
                    CFArrayAppendValue(arr, v);
                    if !v.is_null() { CFRelease(v); }
                }
                arr
            }
            0xD => {
                let mut q = p;
                let n = self.len_from_marker(&mut q, marker & 0xF);
                let dict = CFDictionaryCreateMutable(std::ptr::null(), 0, std::ptr::null(), std::ptr::null());
                for i in 0..n {
                    let Some(kr) = self.read_ref(q + i * self.ref_size) else { break; };
                    let Some(vr) = self.read_ref(q + (n + i) * self.ref_size) else { break; };
                    let k = self.parse(kr, depth + 1);
                    let v = self.parse(vr, depth + 1);
                    if !k.is_null() && !v.is_null() { CFDictionarySetValue(dict, k, v); }
                    if !k.is_null() { CFRelease(k); }
                    if !v.is_null() { CFRelease(v); }
                }
                dict
            }
            _ => std::ptr::null_mut(),
        }
    }
}

fn parse_bplist(bytes: &[u8], format_out: *mut u64) -> *mut c_void {
    if bytes.len() < 40 || &bytes[0..6] != b"bplist" { return std::ptr::null_mut(); }
    let trailer = bytes.len() - 32;
    let off_size = bytes[trailer + 6] as usize;
    let ref_size = bytes[trailer + 7] as usize;
    let num = rd_be64(bytes, trailer + 8);
    let top = rd_be64(bytes, trailer + 16);
    let table = rd_be64(bytes, trailer + 24) as usize;
    if off_size == 0 || off_size > 8 || ref_size == 0 || ref_size > 8 || table > bytes.len() { return std::ptr::null_mut(); }
    if num > 0 && table + (num as usize) * off_size > bytes.len() { return std::ptr::null_mut(); }
    if !format_out.is_null() { unsafe { *format_out = 200; } }
    BPList { b: bytes, off_size, ref_size, top, table }.parse(top, 0)
}

struct BOut { objs: Vec<Vec<u8>>, refs: Vec<(usize, u64, usize)> }

fn bplist_int(marker_hi: u8, val: u64) -> Vec<u8> {
    let bytes: u8 = if val <= 0xff { 1 } else if val <= 0xffff { 2 } else if val <= 0xffff_ffff { 4 } else { 8 };
    let mut out = vec![marker_hi << 4 | bytes.trailing_zeros() as u8];
    for i in (0..bytes).rev() { out.push(((val >> (i * 8)) & 0xff) as u8); }
    out
}

fn bplist_len(hi: u8, n: usize, head: &mut Vec<u8>) {
    if n < 15 { head.push(hi << 4 | n as u8); }
    else {
        head.push(hi << 4 | 0xF);
        let v = n as u64;
        let bytes: u8 = if v <= 0xff { 1 } else if v <= 0xffff { 2 } else if v <= 0xffff_ffff { 4 } else { 8 };
        head.push(0x10 | bytes.trailing_zeros() as u8);
        for i in (0..bytes).rev() { head.push(((v >> (i * 8)) & 0xff) as u8); }
    }
}

// Returns object table index for the value; appends objects (and their refs)
fn bplist_add(out: &mut BOut, p: *const c_void) -> Option<u64> {
    let tid = CFGetTypeID(p);
    match tid {
        CF_TYPE_STRING => {
            let b = str_bytes(p)?;
            let idx = out.objs.len();
            let mut o = Vec::new();
            if b.iter().all(|&c| c < 0x80) {
                bplist_len(0x5, b.len(), &mut o);
                o.extend_from_slice(&b);
            } else {
                let enc: Vec<u16> = String::from_utf8_lossy(&b).encode_utf16().collect();
                bplist_len(0x6, enc.len(), &mut o);
                for u in enc { o.push((u >> 8) as u8); o.push((u & 0xff) as u8); }
            }
            out.objs.push(o);
            Some(idx as u64)
        }
        CF_TYPE_NUMBER => {
            let o = unsafe { obj_of(p) }?;
            let idx = out.objs.len();
            if let Obj::Number { kind, bits } = &o.obj {
                if matches!(kind, 5 | 6 | 12 | 13 | 16) {
                    let f = match kind { 5 => f32::from_bits(*bits as u32) as f64, _ => f64::from_bits(*bits) };
                    let mut o = vec![0x23];
                    o.extend_from_slice(&f.to_bits().to_be_bytes());
                    out.objs.push(o);
                    return Some(idx as u64);
                }
            }
            let mut v: i64 = 0;
            CFNumberGetValue(p, 4, &mut v as *mut i64 as *mut c_void);
            let mut o = Vec::new();
            if v < 0 { o.push(0x13); o.extend_from_slice(&(v as u64).to_be_bytes()); }
            else { o.extend_from_slice(&bplist_int(0x1, v as u64)); }
            out.objs.push(o);
            Some(idx as u64)
        }
        CF_TYPE_BOOLEAN => {
            let idx = out.objs.len();
            out.objs.push(vec![if CFBooleanGetValue(p) { 0x09 } else { 0x08 }]);
            Some(idx as u64)
        }
        CF_TYPE_NULL => {
            let idx = out.objs.len();
            out.objs.push(vec![0x00]);
            Some(idx as u64)
        }
        CF_TYPE_DATA => {
            let o = unsafe { obj_of(p) }?;
            let data = match &o.obj { Obj::Data(v) => v.clone(), _ => return None };
            let idx = out.objs.len();
            let mut o = Vec::new();
            bplist_len(0x4, data.len(), &mut o);
            o.extend_from_slice(&data);
            out.objs.push(o);
            Some(idx as u64)
        }
        CF_TYPE_DATE => {
            let t = crate::runloop::CFDateGetAbsoluteTime(p);
            let idx = out.objs.len();
            let mut o = vec![0x33];
            o.extend_from_slice(&t.to_bits().to_be_bytes());
            out.objs.push(o);
            Some(idx as u64)
        }
        CF_TYPE_ARRAY => {
            // reserve slot first so refs can be backpatched
            let idx = out.objs.len();
            out.objs.push(Vec::new());
            let n = CFArrayGetCount(p) as usize;
            let mut child: Vec<u64> = Vec::with_capacity(n);
            for i in 0..n {
                let v = CFArrayGetValueAtIndex(p, i as isize);
                if v.is_null() { child.push(0); continue; }
                child.push(bplist_add(out, v)?);
            }
            let mut o = Vec::new();
            bplist_len(0xA, n, &mut o);
            for r in &child { o.extend_from_slice(&(*r as u32).to_be_bytes()); }
            out.objs[idx] = o;
            Some(idx as u64)
        }
        CF_TYPE_DICTIONARY => {
            let idx = out.objs.len();
            out.objs.push(Vec::new());
            let n = CFDictionaryGetCount(p) as usize;
            let mut keys = vec![std::ptr::null(); n];
            let mut vals = vec![std::ptr::null(); n];
            CFDictionaryGetKeysAndValues(p, keys.as_mut_ptr(), vals.as_mut_ptr());
            let mut kr: Vec<u64> = Vec::with_capacity(n);
            let mut vr: Vec<u64> = Vec::with_capacity(n);
            for i in 0..n {
                kr.push(bplist_add(out, keys[i])?);
                vr.push(bplist_add(out, vals[i])?);
            }
            let mut o = Vec::new();
            bplist_len(0xD, n, &mut o);
            for r in &kr { o.extend_from_slice(&(*r as u32).to_be_bytes()); }
            for r in &vr { o.extend_from_slice(&(*r as u32).to_be_bytes()); }
            out.objs[idx] = o;
            Some(idx as u64)
        }
        _ => {
            // Fallback: string
            let idx = out.objs.len();
            out.objs.push(vec![0x50]);
            Some(idx as u64)
        }
    }
}

fn serialize_bplist(plist: *const c_void) -> *mut c_void {
    let mut out = BOut { objs: Vec::new(), refs: Vec::new() };
    let Some(top) = bplist_add(&mut out, plist) else { return std::ptr::null_mut(); };
    // object table: offset of each object relative to start of file
    let header = b"bplist00";
    let table = header.len();
    // compute offsets
    let mut offs: Vec<usize> = Vec::with_capacity(out.objs.len());
    let mut cur = table;
    for o in &out.objs { offs.push(cur); cur += o.len(); }
    let table_off = cur;
    let off_size = if cur <= 0xff { 1 } else if cur <= 0xffff { 2 } else if cur <= 0xffff_ffff { 4 } else { 8 };
    let mut bytes: Vec<u8> = Vec::with_capacity(table_off + out.objs.len() * off_size + 32);
    bytes.extend_from_slice(header);
    for o in &out.objs { bytes.extend_from_slice(o); }
    for off in &offs {
        match off_size { 1 => bytes.push(*off as u8), 2 => bytes.extend_from_slice(&(*off as u16).to_be_bytes()),
            4 => bytes.extend_from_slice(&(*off as u32).to_be_bytes()), _ => bytes.extend_from_slice(&(*off as u64).to_be_bytes()) }
    }
    // trailer (32 bytes)
    let mut trailer = [0u8; 32];
    trailer[6] = off_size as u8;
    trailer[7] = 4; // ref size: 4 bytes
    trailer[8..16].copy_from_slice(&(out.objs.len() as u64).to_be_bytes());
    trailer[16..24].copy_from_slice(&top.to_be_bytes());
    trailer[24..32].copy_from_slice(&(table_off as u64).to_be_bytes());
    bytes.extend_from_slice(&trailer);
    CFDataCreate(std::ptr::null(), bytes.as_ptr(), bytes.len() as isize)
}

/// CFPropertyListCreateWithData(alloc, data, options, format, error) -> root
/// Supports XML (format 100) and binary bplist00 (format 200) input.
#[no_mangle] pub extern "C" fn CFPropertyListCreateWithData(
    _alloc: *const c_void, data: *const c_void, _options: u64,
    format: *mut u64, _error: *mut *mut c_void,
) -> *mut c_void {
    let Some(o) = (unsafe { obj_of(data) }) else { return std::ptr::null_mut(); };
    let bytes = match &o.obj { Obj::Data(v) => v.clone(), _ => return std::ptr::null_mut() };
    if bytes.len() >= 8 && &bytes[0..8] == b"bplist00" {
        return parse_bplist(&bytes, format);
    }
    let text = String::from_utf8_lossy(&bytes);
    let root = match parse_xml(&text) { Some(r) => r, None => return std::ptr::null_mut() };
    for ch in &root.children {
        if ch.tag == "dict" || ch.tag == "array" || ch.tag == "string" || ch.tag == "integer"
            || ch.tag == "real" || ch.tag == "true" || ch.tag == "false" || ch.tag == "data" || ch.tag == "date" {
            if !format.is_null() { unsafe { *format = 100; } }
            return node_to_cf(ch);
        }
    }
    std::ptr::null_mut()
}

/// CFPropertyListCreateData(alloc, propertyList, format, options, error) ->
/// CFData; format 200 = binary plist (bplist00), anything else = Apple XML.
#[no_mangle] pub extern "C" fn CFPropertyListCreateData(
    _alloc: *const c_void, plist: *const c_void, format: u64, _options: u64, _error: *mut *mut c_void,
) -> *mut c_void {
    if format == 200 {
        return serialize_bplist(plist);
    }
    let mut s = String::new();
    s.push_str("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n");
    s.push_str("<!DOCTYPE plist PUBLIC \"-//Apple//DTD PLIST 1.0//EN\" \"http://www.apple.com/DTDs/PropertyList-1.0.dtd\">\n");
    s.push_str("<plist version=\"1.0\">\n");
    emit_cf(plist, &mut s, 0);
    s.push_str("</plist>\n");
    CFDataCreate(std::ptr::null(), s.as_ptr(), s.len() as isize)
}

fn indent(out: &mut String, depth: usize) {
    for _ in 0..depth { out.push('\t'); }
}

fn emit_cf(p: *const c_void, out: &mut String, depth: usize) {
    let tid = CFGetTypeID(p);
    indent(out, depth);
    match tid {
        CF_TYPE_STRING => {
            let b = str_bytes(p).unwrap_or_default();
            out.push_str("<string>");
            out.push_str(&escape_xml(&String::from_utf8_lossy(&b)));
            out.push_str("</string>\n");
        }
        CF_TYPE_NUMBER => {
            let Some(o) = (unsafe { obj_of(p) }) else { return; };
            if let Obj::Number { kind, bits } = &o.obj {
                if matches!(kind, 5 | 6 | 12 | 13 | 16) {
                    let f = match kind {
                        5 => f32::from_bits(*bits as u32) as f64,
                        _ => f64::from_bits(*bits),
                    };
                    out.push_str(&format!("<real>{f}</real>\n"));
                } else {
                    let mut v: i64 = 0;
                    CFNumberGetValue(p, 4, &mut v as *mut i64 as *mut c_void);
                    out.push_str(&format!("<integer>{v}</integer>\n"));
                }
            }
        }
        CF_TYPE_BOOLEAN => {
            if CFBooleanGetValue(p) { out.push_str("<true/>\n"); } else { out.push_str("<false/>\n"); }
        }
        CF_TYPE_DATA => {
            let Some(o) = (unsafe { obj_of(p) }) else { return; };
            if let Obj::Data(v) = &o.obj {
                out.push_str("<data>");
                out.push_str(&base64_encode(v));
                out.push_str("</data>\n");
            }
        }
        CF_TYPE_DATE => {
            let t = crate::runloop::CFDateGetAbsoluteTime(p);
            out.push_str(&format!("<date>{}</date>\n", format_iso_date(t)));
        }
        CF_TYPE_ARRAY => {
            out.push_str("<array>\n");
            let n = CFArrayGetCount(p);
            for i in 0..n {
                emit_cf(CFArrayGetValueAtIndex(p, i), out, depth + 1);
            }
            indent(out, depth);
            out.push_str("</array>\n");
        }
        CF_TYPE_DICTIONARY => {
            out.push_str("<dict>\n");
            let n = CFDictionaryGetCount(p) as usize;
            let mut keys = vec![std::ptr::null(); n];
            let mut vals = vec![std::ptr::null(); n];
            CFDictionaryGetKeysAndValues(p, keys.as_mut_ptr(), vals.as_mut_ptr());
            for i in 0..n {
                indent(out, depth + 1);
                let kb = str_bytes(keys[i]).unwrap_or_default();
                out.push_str("<key>");
                out.push_str(&escape_xml(&String::from_utf8_lossy(&kb)));
                out.push_str("</key>\n");
                emit_cf(vals[i], out, depth + 1);
            }
            indent(out, depth);
            out.push_str("</dict>\n");
        }
        _ => {
            out.push_str("<string></string>\n");
        }
    }
}

#[no_mangle] pub extern "C" fn CFPropertyListCreateFromXMLData(
    alloc: *const c_void, data: *const c_void, _opts: u64, _err: *mut *mut c_void,
) -> *mut c_void {
    CFPropertyListCreateWithData(alloc, data, 0, std::ptr::null_mut(), std::ptr::null_mut())
}

pub fn symbol_table() -> Vec<(&'static str, usize)> {
    let mut t: Vec<(&'static str, usize)> = Vec::new();
    macro_rules! f { ($($n:ident),* $(,)?) => { $( t.push((concat!("_", stringify!($n)), $n as *const () as usize)); )* } }
    f!(CFPropertyListCreateWithData, CFPropertyListCreateData, CFPropertyListCreateFromXMLData);
    t
}
