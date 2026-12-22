//! dlopen/dlsym/dlerror backed by the runner's dyld image registry.
//!
//! The runner registers every loaded image's install-name and exported
//! symbols here after fixups; `dlopen` matches by base name (or absolute
//! path suffix), `dlsym` searches the handle's exports then all loaded
//! images (RTLD_DEFAULT/RTLD_NEXT), and an optional on-demand loader hook
//! lets the runner load a not-yet-loaded dylib through dyld.

use std::collections::HashMap;
use std::ffi::CStr;
use std::sync::Mutex;
use std::sync::OnceLock;

struct DlState {
    /// handle id -> (path, exports)
    handles: HashMap<usize, (String, HashMap<String, usize>)>,
    /// next handle id
    next: usize,
    /// last error string (NUL-terminated)
    err: Vec<u8>,
    /// on-demand loader: given a C path, returns a handle id or 0
    loader: usize,
}

fn state() -> &'static Mutex<DlState> {
    static S: OnceLock<Mutex<DlState>> = OnceLock::new();
    S.get_or_init(|| {
        Mutex::new(DlState {
            handles: HashMap::new(),
            next: 1,
            err: vec![0],
            loader: 0,
        })
    })
}

fn set_err(msg: &str) {
    if let Ok(mut s) = state().lock() {
        s.err = msg.as_bytes().to_vec();
        s.err.push(0);
    }
}

#[no_mangle]
pub extern "C" fn dw_dl_set_loader(f: usize) {
    if let Ok(mut s) = state().lock() {
        s.loader = f;
    }
}

/// Register an image handle: `path` is its install name, `names`/`addrs` are
/// parallel arrays of exported symbol names (C strings) and addresses.
#[no_mangle]
pub extern "C" fn dw_dl_register_image(
    path: *const u8,
    names: *const *const u8,
    addrs: *const usize,
    count: usize,
) -> usize {
    if path.is_null() {
        return 0;
    }
    let p = unsafe { CStr::from_ptr(path as *const i8) }.to_string_lossy().into_owned();
    let mut ex = HashMap::new();
    for i in 0..count {
        unsafe {
            let np = *names.add(i);
            if np.is_null() {
                continue;
            }
            let n = CStr::from_ptr(np as *const i8).to_string_lossy().into_owned();
            ex.insert(n, *addrs.add(i));
        }
    }
    if let Ok(mut s) = state().lock() {
        let id = s.next;
        s.next += 1;
        s.handles.insert(id, (p, ex));
        return id;
    }
    0
}

fn base_name(p: &str) -> &str {
    p.rsplit('/').next().unwrap_or(p)
}

/// Normalize a dylib/framework name for matching: strip a leading `lib` and a
/// trailing `.dylib` so `libFoundation.dylib` matches the Apple framework name
/// `Foundation` (and vice versa).
fn norm(p: &str) -> String {
    let b = base_name(p);
    let mut s = b.to_string();
    if let Some(r) = s.strip_suffix(".dylib") {
        s = r.to_string();
    }
    if let Some(r) = s.strip_prefix("lib") {
        s = r.to_string();
    }
    s
}

fn find_handle(s: &DlState, path: &str) -> Option<usize> {
    let want = base_name(path);
    let wn = norm(path);
    for (id, (p, _)) in &s.handles {
        if p == path || base_name(p) == want || norm(p) == wn {
            return Some(*id);
        }
    }
    None
}

#[no_mangle]
pub extern "C" fn _dlopen(path: *const u8, _mode: i32) -> *mut u8 {
    if path.is_null() {
        // RTLD_DEFAULT / main program handle.
        return 1 as *mut u8;
    }
    let p = unsafe { CStr::from_ptr(path as *const i8) }.to_string_lossy().into_owned();
    // Already loaded?
    {
        if let Ok(s) = state().lock() {
            if let Some(id) = find_handle(&s, &p) {
                return id as *mut u8;
            }
            let loader = s.loader;
            drop(s);
            if loader != 0 {
                let f: extern "C" fn(*const u8) -> usize = unsafe { core::mem::transmute(loader) };
                let id = f(path);
                if id != 0 {
                    return id as *mut u8;
                }
            }
        }
    }
    // Try framework alias by base name for common system libs.
    set_err(&format!("dlopen: image not found: {p}"));
    core::ptr::null_mut()
}

#[no_mangle]
pub extern "C" fn _dlsym(handle: *mut u8, name: *const u8) -> *mut u8 {
    if name.is_null() {
        return core::ptr::null_mut();
    }
    let n = unsafe { CStr::from_ptr(name as *const i8) }.to_string_lossy().into_owned();
    let h = handle as usize;
    // Darwin RTLD_DEFAULT is (void*)-2 and RTLD_NEXT is (void*)-1.
    let global = h <= 1 || h == usize::MAX || h == usize::MAX - 1;
    if let Ok(s) = state().lock() {
        if !global {
            if let Some((_, ex)) = s.handles.get(&h) {
                if let Some(&a) = ex.get(&n) {
                    return a as *mut u8;
                }
                // C symbols may carry a leading underscore in Mach-O.
                let alt = if n.starts_with('_') { n[1..].to_string() } else { format!("_{n}") };
                if let Some(&a) = ex.get(&alt) {
                    return a as *mut u8;
                }
            }
        } else {
            // RTLD_DEFAULT: search every loaded image.
            for (_, (_, ex)) in &s.handles {
                if let Some(&a) = ex.get(&n) {
                    return a as *mut u8;
                }
                let alt = if n.starts_with('_') { n[1..].to_string() } else { format!("_{n}") };
                if let Some(&a) = ex.get(&alt) {
                    return a as *mut u8;
                }
            }
        }
    }
    set_err(&format!("dlsym: symbol not found: {n}"));
    core::ptr::null_mut()
}

#[no_mangle]
pub extern "C" fn _dlerror() -> *mut u8 {
    if let Ok(mut s) = state().lock() {
        let p = s.err.as_mut_ptr();
        s.err = vec![0];
        return p;
    }
    core::ptr::null_mut()
}

pub fn symbol_table() -> Vec<(&'static str, usize)> {
    vec![
        ("_dlopen", _dlopen as *const () as usize),
        ("_dlsym", _dlsym as *const () as usize),
        ("_dlerror", _dlerror as *const () as usize),
        ("dw_dl_set_loader", dw_dl_set_loader as *const () as usize),
        ("dw_dl_register_image", dw_dl_register_image as *const () as usize),
    ]
}
