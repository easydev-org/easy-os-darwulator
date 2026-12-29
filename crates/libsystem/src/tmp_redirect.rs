//! Host-only `/tmp` redirect for the base-linux runner.
//!
//! The easyos zone sandbox (Landlock) only allows writes under `$HOME`, while
//! the prebuilt test Mach-Os and several scripts use hard-coded `/tmp/...`
//! paths.  On the host we transparently map a leading `/tmp` to
//! `$DW_TMP_REDIR` (set by `darwulator-rt` from `TMPDIR` when `/tmp` is not
//! writable).  Inside easyos (no env var) this is a no-op, and `/dev/...`
//! paths are never touched.

use core::ffi::CStr;
use std::sync::OnceLock;

fn prefix() -> Option<&'static str> {
    static P: OnceLock<Option<String>> = OnceLock::new();
    P.get_or_init(|| {
        let v = std::env::var("DW_TMP_REDIR").ok()?;
        if v.is_empty() || v == "/tmp" { return None; }
        Some(v.trim_end_matches('/').to_string())
    }).as_deref()
}

/// True when `path` starts with the `/tmp` component (`/tmp` itself or
/// `/tmp/...`), but not `/tmpfoo`.
fn is_tmp(path: &str) -> bool {
    path == "/tmp" || path.starts_with("/tmp/")
}

/// Map a C path pointer to a possibly redirected C string.  Returns the
/// original pointer when no redirect applies; otherwise a thread-local
/// CString (callers pass the result straight to libc; a few call sites hold
/// two mapped paths at once, so use [`map_cstr2`] there).
pub unsafe fn map_cstr(path: *const u8) -> *const u8 {
    let Some(pfx) = prefix() else { return path };
    if path.is_null() { return path; }
    let Ok(s) = CStr::from_ptr(path as *const i8).to_str() else { return path };
    if !is_tmp(s) { return path; }
    let mapped = format!("{}{}", pfx, &s[4..]);
    match std::ffi::CString::new(mapped) {
        Ok(c) => {
            thread_local! {
                static SLOT: core::cell::RefCell<Option<std::ffi::CString>> = const { core::cell::RefCell::new(None) };
            }
            SLOT.with(|slot| {
                let mut g = slot.borrow_mut();
                *g = Some(c);
                g.as_ref().unwrap().as_ptr() as *const u8
            })
        }
        Err(_) => path,
    }
}

/// Two-path variant for calls like `rename(a, b)` / `link(a, b)`.
pub unsafe fn map_cstr2(a: *const u8, b: *const u8) -> (*const u8, *const u8) {
    thread_local! {
        static A: core::cell::RefCell<Option<std::ffi::CString>> = const { core::cell::RefCell::new(None) };
        static B: core::cell::RefCell<Option<std::ffi::CString>> = const { core::cell::RefCell::new(None) };
    }
    let ma = map_to(a, &A);
    let mb = map_to(b, &B);
    (ma, mb)
}

unsafe fn map_to(path: *const u8, slot: &'static std::thread::LocalKey<core::cell::RefCell<Option<std::ffi::CString>>>) -> *const u8 {
    let Some(pfx) = prefix() else { return path };
    if path.is_null() { return path; }
    let Ok(s) = CStr::from_ptr(path as *const i8).to_str() else { return path };
    if !is_tmp(s) { return path; }
    let mapped = format!("{}{}", pfx, &s[4..]);
    match std::ffi::CString::new(mapped) {
        Ok(c) => slot.with(|sl| {
            let mut g = sl.borrow_mut();
            *g = Some(c);
            g.as_ref().unwrap().as_ptr() as *const u8
        }),
        Err(_) => path,
    }
}

/// Map an owned Rust path string (`&str` -> `String`).
pub fn map_str(path: &str) -> String {
    let Some(pfx) = prefix() else { return path.to_string() };
    if !is_tmp(path) { return path.to_string(); }
    format!("{}{}", pfx, &path[4..])
}
