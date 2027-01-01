//! Unix path normalization/joining (`/`, `.`, `..`), no_std.
use alloc::vec::Vec;

/// Normalize an absolute Unix path: collapse `//`, resolve `.` and `..`.
pub fn normalize(path: &[u8]) -> Vec<u8> {
    let abs = path.first() == Some(&b'/');
    let mut out: Vec<&[u8]> = Vec::new();
    for comp in path.split(|&c| c == b'/') {
        if comp.is_empty() || comp == b"." { continue; }
        if comp == b".." {
            if let Some(&last) = out.last() {
                if last != b".." { out.pop(); continue; }
            }
            if abs { continue; }
        }
        out.push(comp);
    }
    let mut v = Vec::new();
    if abs { v.push(b'/'); }
    for (i, c) in out.iter().enumerate() {
        if i > 0 { v.push(b'/'); }
        v.extend_from_slice(c);
    }
    if v.is_empty() { v.push(b'.'); }
    v
}

/// Join a directory and a possibly-relative path, then normalize.
pub fn join(dir: &[u8], rel: &[u8]) -> Vec<u8> {
    if rel.first() == Some(&b'/') { return normalize(rel); }
    let mut v = Vec::with_capacity(dir.len() + 1 + rel.len());
    v.extend_from_slice(dir);
    if v.last() != Some(&b'/') { v.push(b'/'); }
    v.extend_from_slice(rel);
    normalize(&v)
}
