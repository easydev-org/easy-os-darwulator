//! watch_shims — inotify-backed directory watching for FSEvents (P3.4).
//!
//! FSEventStream watches a directory tree and reports created / removed /
//! renamed / modified entries.  The previous implementation polled directory
//! listings every latency period; this backend uses the host kernel's inotify
//! through a tiny dlopen of libc (so it works on any Linux host without the
//! hostsys trait knowing about inotify) and falls back to -1 when inotify is
//! unavailable (easyos guest), in which case FSEventsImpl.c keeps polling.
//!
//! A watch is a recursive inotify instance: `dw_fs_watch_open(path)` creates
//! an inotify fd, adds a watch on every directory below `path` (IN_CREATE |
//! IN_DELETE | IN_MODIFY | IN_MOVED_FROM | IN_MOVED_TO | IN_CLOSE_WRITE |
//! IN_ATTRIB | IN_DELETE_SELF | IN_MOVE_SELF), and `dw_fs_watch_next()`
//! drains events as fixed records:
//!
//!   struct { int wd; uint32_t mask; char name[264]; }  (272 bytes)
//!
//! with the directory name stored for `wd` in a per-watch table so callers
//! get full paths if desired (name is just the entry basename, 0 = the
//! watched directory itself).

#![allow(non_snake_case)]

use core::ffi::{c_char, c_int, c_void};
use std::sync::Mutex;

const IN_ACCESS: u32 = 0x0000_0001;
const IN_MODIFY: u32 = 0x0000_0002;
const IN_ATTRIB: u32 = 0x0000_0004;
const IN_CLOSE_WRITE: u32 = 0x0000_0008;
const IN_MOVED_FROM: u32 = 0x0000_0040;
const IN_MOVED_TO: u32 = 0x0000_0080;
const IN_CREATE: u32 = 0x0000_0100;
const IN_DELETE: u32 = 0x0000_0200;
const IN_DELETE_SELF: u32 = 0x0000_0400;
const IN_MOVE_SELF: u32 = 0x0000_0800;
const IN_ISDIR: u32 = 0x4000_0000;

const WATCH_MASK: u32 = IN_MODIFY | IN_ATTRIB | IN_CLOSE_WRITE | IN_MOVED_FROM
    | IN_MOVED_TO | IN_CREATE | IN_DELETE | IN_DELETE_SELF | IN_MOVE_SELF;

#[repr(C)]
struct InotifyEvent {
    wd: i32,
    mask: u32,
    cookie: u32,
    len: u32,
    // name follows (len bytes, NUL padded)
}

type InotifyInit1 = unsafe extern "C" fn(c_int) -> c_int;
type InotifyAddWatch = unsafe extern "C" fn(c_int, *const c_char, u32) -> c_int;

struct Watch {
    fd: c_int,
    add: InotifyAddWatch,
    dirs: Vec<(i32, String)>, // wd -> directory path
    pending: Vec<u8>,         // unread byte buffer
}

static WATCHES: Mutex<Vec<usize>> = Mutex::new(Vec::new());
static INIT1: Mutex<Option<InotifyInit1>> = Mutex::new(None);
static ADDW: Mutex<Option<InotifyAddWatch>> = Mutex::new(None);
static INIT_TRIED: Mutex<bool> = Mutex::new(false);

/// Resolve inotify_init1 / inotify_add_watch from libc (dlopen).  Returns the
/// two function pointers when available.
unsafe fn resolve() -> Option<(InotifyInit1, InotifyAddWatch)> {
    {
        let t = INIT_TRIED.lock().unwrap();
        if *t {
            let i = *INIT1.lock().unwrap();
            let a = *ADDW.lock().unwrap();
            return match (i, a) { (Some(i), Some(a)) => Some((i, a)), _ => None };
        }
    }
    let mut tried = INIT_TRIED.lock().unwrap();
    *tried = true;
    let lib = crate::net_shims::dw_host_dlopen(b"libc.so.6\0".as_ptr(), 2);
    let lib = if lib.is_null() { crate::net_shims::dw_host_dlopen(b"libc.so\0".as_ptr(), 2) } else { lib };
    if lib.is_null() { return None; }
    let i = crate::net_shims::dw_host_dlsym(lib, b"inotify_init1\0".as_ptr());
    let a = crate::net_shims::dw_host_dlsym(lib, b"inotify_add_watch\0".as_ptr());
    if i.is_null() || a.is_null() { return None; }
    let init1: InotifyInit1 = core::mem::transmute(i);
    let addw: InotifyAddWatch = core::mem::transmute(a);
    *INIT1.lock().unwrap() = Some(init1);
    *ADDW.lock().unwrap() = Some(addw);
    Some((init1, addw))
}

fn cstr(p: *const u8) -> Option<String> {
    if p.is_null() { return None; }
    let mut n = 0usize;
    unsafe { while *p.add(n) != 0 { n += 1; if n > 4096 { return None; } } }
    Some(String::from_utf8_lossy(unsafe { core::slice::from_raw_parts(p, n) }).into_owned())
}

unsafe fn dir_is_dir(dir: &str) -> bool {
    let mut st = [0u8; 144];
    if darwulator_hostsys::host().file_stat(dir, st.as_mut_ptr(), true) != 0 { return false; }
    // Darwin st_mode is at offset 4 (u16); S_IFDIR = 0o040000
    let mode = (st[4] as u16) | ((st[5] as u16) << 8);
    (mode & 0o170000) == 0o040000
}

unsafe fn list_subdirs(dir: &str) -> Vec<String> {
    let mut out = Vec::new();
    let h = darwulator_hostsys::host();
    let d = h.file_opendir(dir);
    if d == 0 { return out; }
    let mut ent = [0u8; 1048];
    loop {
        if h.file_readdir(d, ent.as_mut_ptr()) <= 0 { break; }
        let namelen = u16::from_le_bytes([ent[18], ent[19]]) as usize;
        let name = String::from_utf8_lossy(&ent[21..21 + namelen.min(255)]).into_owned();
        if name == "." || name == ".." { continue; }
        // Darwin dirent d_type at offset 20: DT_DIR = 4
        let is_dir = ent[20] == 4 || dir_is_dir(&format!("{}/{}", dir, name));
        if is_dir { out.push(format!("{}/{}", dir, name)); }
    }
    h.file_closedir(d);
    out
}

unsafe fn add_tree(w: &mut Watch, root: &str) {
    let mut stack: Vec<String> = vec![root.to_string()];
    while let Some(dir) = stack.pop() {
        let mut cs: Vec<u8> = dir.as_bytes().to_vec();
        cs.push(0);
        let wd = (w.add)(w.fd, cs.as_ptr() as *const c_char, WATCH_MASK);
        if wd < 0 { continue; }
        w.dirs.push((wd, dir.clone()));
        for sub in list_subdirs(&dir) { stack.push(sub); }
    }
}

/// Open a recursive watch on `path`.  Returns an opaque handle or NULL when
/// inotify is unavailable.  (Non-recursive failures on subdirs are ignored.)
#[no_mangle]
pub unsafe extern "C" fn dw_fs_watch_open(path: *const u8) -> *mut c_void {
    let Some(root) = cstr(path) else { return core::ptr::null_mut(); };
    let Some((init1, addw)) = resolve() else { return core::ptr::null_mut(); };
    let fd = init1(0o4000 /* IN_NONBLOCK */ | 0o2000000 /* IN_CLOEXEC */);
    if fd < 0 { return core::ptr::null_mut(); }
    let mut w = Watch { fd, add: addw, dirs: Vec::new(), pending: Vec::new() };
    add_tree(&mut w, &root);
    if w.dirs.is_empty() {
        // Nothing could be watched (e.g. path missing): fail cleanly.
        crate::libc_extra::_close(fd);
        return core::ptr::null_mut();
    }
    let boxed = Box::new(w);
    let raw = Box::into_raw(boxed) as usize;
    WATCHES.lock().unwrap().push(raw);
    raw as *mut c_void
}

/// Read pending events into `out` (array of 272-byte records: wd:i32,
/// mask:u32, cookie:u32, name:264) — returns the number of records written,
/// or -1 on error, 0 when no events are ready.  `timeout_ms` < 0 blocks.
#[no_mangle]
pub unsafe extern "C" fn dw_fs_watch_next(handle: *mut c_void, out: *mut u8, max_records: usize, mut timeout_ms: i32) -> i32 {
    let raw = handle as usize;
    if raw == 0 || out.is_null() || max_records == 0 { return -1; }
    let w = &mut *(raw as *mut Watch);
    let mut count = 0usize;
    loop {
        // Parse complete records already buffered.
        while count < max_records && w.pending.len() >= 16 {
            let wd = i32::from_ne_bytes([w.pending[0], w.pending[1], w.pending[2], w.pending[3]]);
            let mask = u32::from_ne_bytes([w.pending[4], w.pending[5], w.pending[6], w.pending[7]]);
            let cookie = u32::from_ne_bytes([w.pending[8], w.pending[9], w.pending[10], w.pending[11]]);
            let len = u32::from_ne_bytes([w.pending[12], w.pending[13], w.pending[14], w.pending[15]]) as usize;
            let total = 16 + len;
            if w.pending.len() < total { break; }
            let name_bytes = &w.pending[16..total];
            let nlen = name_bytes.iter().position(|&b| b == 0).unwrap_or(name_bytes.len()).min(259);
            let rec = out.add(count * 272);
            core::ptr::write_bytes(rec, 0, 272);
            core::ptr::write_unaligned(rec as *mut i32, wd);
            core::ptr::write_unaligned(rec.add(4) as *mut u32, mask);
            core::ptr::write_unaligned(rec.add(8) as *mut u32, cookie);
            if nlen > 0 { core::ptr::copy_nonoverlapping(name_bytes.as_ptr(), rec.add(12), nlen); }
            w.pending.drain(..total);
            count += 1;
        }
        if count > 0 || timeout_ms == 0 { break; }
        // poll the inotify fd (same layout as Darwin pollfd) and read more.
        let mut pfd = crate::net_shims::DarwinPollFd { fd: w.fd, events: 1, revents: 0 };
        let rc = crate::net_shims::_poll(&mut pfd, 1, if timeout_ms < 0 { -1 } else { timeout_ms });
        if rc <= 0 { break; }
        let mut buf = [0u8; 8192];
        let n = crate::libc_extra::_read(w.fd, buf.as_mut_ptr(), buf.len());
        if n <= 0 { break; }
        w.pending.extend_from_slice(&buf[..n as usize]);
        timeout_ms = 0; // parse what we have now
    }
    count as i32
}

/// Resolve a watch descriptor to its directory path; writes the directory
/// into `buf` and returns its length (0 when unknown).
#[no_mangle]
pub unsafe extern "C" fn dw_fs_watch_dirdesc(handle: *mut c_void, wd: i32, buf: *mut u8, cap: usize) -> i32 {
    let raw = handle as usize;
    if raw == 0 || buf.is_null() { return -1; }
    let w = &*(raw as *mut Watch);
    for (id, dir) in w.dirs.iter() {
        if *id == wd {
            let b = dir.as_bytes();
            let n = b.len().min(cap.saturating_sub(1));
            core::ptr::copy_nonoverlapping(b.as_ptr(), buf, n);
            *buf.add(n) = 0;
            return n as i32;
        }
    }
    *buf = 0;
    0
}

/// Add a watch on one more directory below the watched root (used when a new
/// subdirectory is created while watching).
#[no_mangle]
pub unsafe extern "C" fn dw_fs_watch_add(handle: *mut c_void, path: *const u8) -> i32 {
    let raw = handle as usize;
    let Some(dir) = cstr(path) else { return -1; };
    if raw == 0 { return -1; }
    let w = &mut *(raw as *mut Watch);
    if w.dirs.iter().any(|(_, d)| d == &dir) { return 0; }
    let mut cs: Vec<u8> = dir.as_bytes().to_vec();
    cs.push(0);
    let wd = (w.add)(w.fd, cs.as_ptr() as *const c_char, WATCH_MASK);
    if wd < 0 { return -1; }
    w.dirs.push((wd, dir));
    0
}

#[no_mangle]
pub unsafe extern "C" fn dw_fs_watch_close(handle: *mut c_void) {
    let raw = handle as usize;
    if raw == 0 { return; }
    WATCHES.lock().unwrap().retain(|&x| x != raw);
    let w = Box::from_raw(raw as *mut Watch);
    crate::libc_extra::_close(w.fd);
}

#[no_mangle]
pub unsafe extern "C" fn dw_fs_watch_available() -> i32 {
    if resolve().is_some() { 1 } else { 0 }
}

// ---- xattr shims (Darwin signatures) -----------------------------------
// getxattr(path, name, value, size, position, options)
// setxattr(path, name, value, size, position, options)
// listxattr(path, namebuf, size, options)
// removexattr(path, name, options)

type GetXattr = unsafe extern "C" fn(*const c_char, *const c_char, *mut u8, usize) -> isize;
type SetXattr = unsafe extern "C" fn(*const c_char, *const c_char, *const u8, usize, c_int) -> c_int;
type ListXattr = unsafe extern "C" fn(*const c_char, *mut u8, usize) -> isize;
type RemoveXattr = unsafe extern "C" fn(*const c_char, *const c_char) -> c_int;

#[derive(Clone, Copy)]
struct XattrSyms {
    lib: *mut c_void,
    get: GetXattr,
    set: SetXattr,
    list: ListXattr,
    remove: RemoveXattr,
}
unsafe impl Send for XattrSyms {}
static XATTR_LIB: Mutex<Option<XattrSyms>> = Mutex::new(None);

unsafe fn xattr_syms() -> Option<(GetXattr, SetXattr, ListXattr, RemoveXattr)> {
    if let Ok(g) = XATTR_LIB.lock() {
        if let Some(x) = *g { return Some((x.get, x.set, x.list, x.remove)); }
    }
    let lib = crate::net_shims::dw_host_dlopen(b"libc.so.6\0".as_ptr(), 2);
    if lib.is_null() { return None; }
    let g = crate::net_shims::dw_host_dlsym(lib, b"getxattr\0".as_ptr());
    let s = crate::net_shims::dw_host_dlsym(lib, b"setxattr\0".as_ptr());
    let l = crate::net_shims::dw_host_dlsym(lib, b"listxattr\0".as_ptr());
    let r = crate::net_shims::dw_host_dlsym(lib, b"removexattr\0".as_ptr());
    if g.is_null() || s.is_null() || l.is_null() || r.is_null() { return None; }
    let sx: SetXattr = core::mem::transmute(s);
    let gx: GetXattr = core::mem::transmute(g);
    let lx: ListXattr = core::mem::transmute(l);
    let rx: RemoveXattr = core::mem::transmute(r);
    *XATTR_LIB.lock().unwrap() = Some(XattrSyms { lib, get: gx, set: sx, list: lx, remove: rx });
    Some((gx, sx, lx, rx))
}

unsafe fn cpath(p: *const u8) -> Option<Vec<u8>> {
    if p.is_null() { return None; }
    let mut n = 0usize;
    while *p.add(n) != 0 { n += 1; if n > 4096 { return None; } }
    let mut v = core::slice::from_raw_parts(p, n).to_vec();
    v.push(0);
    Some(v)
}

/// Darwin getxattr → Linux getxattr (returns the number of bytes).
#[no_mangle]
pub unsafe extern "C" fn dw_xattr_get(path: *const u8, name: *const u8, value: *mut u8, size: usize, _pos: u32, _opts: i32) -> isize {
    let Some((gx, _, _, _)) = xattr_syms() else { return -1; };
    let (Some(p), Some(n)) = (cpath(path), cpath(name)) else { return -1; };
    gx(p.as_ptr() as *const c_char, n.as_ptr() as *const c_char, value, size)
}

#[no_mangle]
pub unsafe extern "C" fn dw_xattr_set(path: *const u8, name: *const u8, value: *const u8, size: usize, _pos: u32, _opts: i32) -> i32 {
    let Some((_, sx, _, _)) = xattr_syms() else { return -1; };
    let (Some(p), Some(n)) = (cpath(path), cpath(name)) else { return -1; };
    sx(p.as_ptr() as *const c_char, n.as_ptr() as *const c_char, value, size, 0)
}

#[no_mangle]
pub unsafe extern "C" fn dw_xattr_list(path: *const u8, namebuf: *mut u8, size: usize, _opts: i32) -> isize {
    let Some((_, _, lx, _)) = xattr_syms() else { return -1; };
    let Some(p) = cpath(path) else { return -1; };
    lx(p.as_ptr() as *const c_char, namebuf, size)
}

#[no_mangle]
pub unsafe extern "C" fn dw_xattr_remove(path: *const u8, name: *const u8, _opts: i32) -> i32 {
    let Some((_, _, _, rx)) = xattr_syms() else { return -1; };
    let (Some(p), Some(n)) = (cpath(path), cpath(name)) else { return -1; };
    rx(p.as_ptr() as *const c_char, n.as_ptr() as *const c_char)
}

#[no_mangle]
pub extern "C" fn syscall_table() -> Vec<(&'static str, usize)> {
    vec![
        ("dw_fs_watch_open", dw_fs_watch_open as *const () as usize),
        ("dw_fs_watch_next", dw_fs_watch_next as *const () as usize),
        ("dw_fs_watch_dirdesc", dw_fs_watch_dirdesc as *const () as usize),
        ("dw_fs_watch_add", dw_fs_watch_add as *const () as usize),
        ("dw_fs_watch_close", dw_fs_watch_close as *const () as usize),
        ("dw_fs_watch_available", dw_fs_watch_available as *const () as usize),
        ("dw_xattr_get", dw_xattr_get as *const () as usize),
        ("dw_xattr_set", dw_xattr_set as *const () as usize),
        ("dw_xattr_list", dw_xattr_list as *const () as usize),
        ("dw_xattr_remove", dw_xattr_remove as *const () as usize),
    ]
}
