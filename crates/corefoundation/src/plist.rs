//! plist — minimal CFPropertyList XML reader/writer.
//!
//! Supports the CFPropertyList XML document type with the standard plist
//! element vocabulary: dict, array, string, integer, real, true, false, data,
//! date. Serialization emits an Apple-compatible XML plist; parsing yields
//! the same CFType graph our runtime uses (CFString/CFNumber/CFArray/
//! CFDictionary/CFBoolean/CFData).

use std::ffi::c_void;
use crate::{str_obj, obj_of, str_bytes, Obj, CFRetain, CFRelease,
            CFArrayAppendValue, CFArrayCreateMutable, CFArrayGetCount, CFArrayGetValueAtIndex,
            CFDictionaryCreateMutable, CFDictionarySetValue, CFDictionaryGetValue,
            CFDictionaryGetCount, CFDictionaryGetKeysAndValues,
            CFNumberCreate, CFDataCreate, CFBooleanGetValue, CFGetTypeID, CFNumberGetValue,
            kCFBooleanTrue, kCFBooleanFalse, CF_TYPE_STRING, CF_TYPE_ARRAY, CF_TYPE_DICTIONARY,
            CF_TYPE_NUMBER, CF_TYPE_BOOLEAN, CF_TYPE_DATA};

#[repr(C)]
struct XmlPlistTag {
    _unused: u8,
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
            // Store as a CFString (ISO 8601) in Phase 1; CFDate round-trip not
            // required by tests yet.
            str_obj(node.text.trim().as_bytes().to_vec())
        }
        _ => str_obj(Vec::new()),
    }
}

/// CFPropertyListCreateWithData(alloc, data, options, format, error) -> root
/// (options: 0 or kCFPropertyListImmutable=1; format/error output optional).
#[no_mangle] pub extern "C" fn CFPropertyListCreateWithData(
    _alloc: *const c_void, data: *const c_void, _options: u64,
    _format: *mut u64, _error: *mut *mut c_void,
) -> *mut c_void {
    let Some(o) = (unsafe { obj_of(data) }) else { return std::ptr::null_mut(); };
    let bytes = match &o.obj { Obj::Data(v) => v.clone(), _ => return std::ptr::null_mut() };
    let text = String::from_utf8_lossy(&bytes);
    let root = match parse_xml(&text) { Some(r) => r, None => return std::ptr::null_mut() };
    for ch in &root.children {
        if ch.tag == "dict" || ch.tag == "array" || ch.tag == "string" || ch.tag == "integer"
            || ch.tag == "real" || ch.tag == "true" || ch.tag == "false" || ch.tag == "data" || ch.tag == "date" {
            return node_to_cf(ch);
        }
    }
    std::ptr::null_mut()
}

/// CFPropertyListCreateData(alloc, propertyList, format, options, error) ->
/// CFData with an Apple-style XML plist.
#[no_mangle] pub extern "C" fn CFPropertyListCreateData(
    _alloc: *const c_void, plist: *const c_void, _format: u64, _options: u64, _error: *mut *mut c_void,
) -> *mut c_void {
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
