//! winsrv — the darwulator window server.
//!
//! A small, self-contained window server shared by the host runner and the
//! easyos backend: apps register at most one "desktop" process table entry,
//! create windows with frames/levels/title/content pixels, get key/main focus,
//! and can be minimized/zoomed/fullscreen/closed.  The compositor renders a
//! display scene (desktop background, menu bar, windows in z-order with title
//! bars + traffic lights, Dock) into an RGBA8 buffer that can be presented to
//! a framebuffer (`CGFramebuffer`).  Also implements the system-wide
//! clipboard, the global menu bar model, cursor, drag-and-drop session and an
//! input-event router that translates global coordinates into window-local
//! events.

#![allow(non_snake_case, dead_code)]
//! Ported from the host-dev `crates/libsystem/src/winsrv.rs` to no_std for
//! darwinserver: the Mutex/OnceLock is a spin lock over a static, the trace
//! env var hooks are removed, and `vec!`/`format!` come from `alloc`.

use alloc::string::String;
use alloc::vec::Vec;
use alloc::vec;
use alloc::format;
use alloc::string::ToString;

#[derive(Clone)]
pub struct Win {
    pub id: u64,
    pub pid: i32,
    pub title: String,
    pub x: i32,
    pub y: i32,
    pub w: i32,
    pub h: i32,
    pub level: i32,
    pub visible: bool,
    pub minimized: bool,
    pub zoomed: bool,
    pub fullscreen: bool,
    pub saved: Option<(i32, i32, i32, i32)>,
    pub key: bool,
    pub main: bool,
    pub style: i32,
    pub pixels: Vec<u8>, // content RGBA8, w*h*4
    pub pix_w: i32,
    pub pix_h: i32,
    pub accept_drop: bool,
    pub z: u64,
}

#[derive(Clone)]
pub struct StatusItem {
    pub id: u32,
    pub title: String,
    pub length: i32,
    pub visible: bool,
    pub menu_items: Vec<MenuItem>,
    pub menu_open: bool,
    pub clicked: bool,
}

#[derive(Clone)]
pub struct HotKey {
    pub id: u32,
    pub keycode: i32,
    pub modifiers: i32,
    pub fired: u32,
}

#[derive(Clone)]
pub struct Dialog {
    pub id: u32,
    pub kind: i32, // 0 = open, 1 = save
    pub title: String,
    pub message: String,
    pub dir: String,
    pub name: String,
    pub selected: Vec<String>,
    pub multi: bool,
    pub allows_dirs: bool,
    pub allows_files: bool,
    pub response: i32, // 0 = cancel, 1 = OK
    pub active: bool,
}

#[derive(Clone)]
pub struct App {
    pub pid: i32,
    pub name: String,
    pub bundle_id: String,
    pub active: bool,
    pub hidden: bool,
}

#[derive(Clone)]
pub struct MenuItem {
    pub title: String,
    pub action: String,
    pub key: String,
    pub enabled: bool,
    pub separator: bool,
    pub checked: bool,
    pub submenu: Option<String>,
}

#[derive(Clone)]
pub struct ClipEntry {
    pub kind: String,
    pub data: Vec<u8>,
}

#[derive(Clone, Copy)]
pub struct InputEvent {
    pub win: u64,
    pub kind: i32, // 1=leftDown 2=leftUp 3=rightDown 4=rightUp 5=move 6=drag 7=keyDown 8=keyUp 9=scroll 10=flags
    pub x: f64,    // window-local
    pub y: f64,
    pub gx: f64, // global
    pub gy: f64,
    pub code: i32,
    pub flags: i32,
    pub chars: [u8; 8],
}

pub struct State {
    pub displays: Vec<(i32, i32, f64, String)>,
    pub display_origins: Vec<(i32, i32)>,
    pub windows: Vec<Win>,
    pub apps: Vec<App>,
    pub menu_app: String,
    pub menus: Vec<MenuItem>,
    pub status_items: Vec<StatusItem>,
    pub dialogs: Vec<Dialog>,
    pub next_status_id: u32,
    pub next_dialog_id: u32,
    pub dialog_scripts: Vec<(i32, i32, String)>, // (kind, action 0=cancel 1=pick 2=default, path)
    pub hotkeys: Vec<HotKey>, // global hot keys (RegisterHotKey equivalent)
    pub next_hotkey_id: u32,
    pub ime_marked: String,   // current IME composition (marked) text
    pub ime_committed: Vec<String>,
    pub clipboard: Vec<ClipEntry>,
    pub clip_change: i32,
    pub next_id: u64,
    pub z_counter: u64,
    pub cursor: (i32, i32, i32),
    pub events: Vec<InputEvent>,
    pub drag_kind: Option<String>,
    pub drag_data: Vec<u8>,
    pub drag_target: u64,
    pub drag_active: bool,
    pub app_order: Vec<i32>,
    pub focused_pid: i32,
    pub scene: Vec<u8>,
    pub scene_w: i32,
    pub scene_h: i32,
    pub dock_h: i32,
    pub menubar_h: i32,
    pub titlebar_h: i32,
}

struct SpinLock<T> { locked: core::sync::atomic::AtomicBool, data: core::cell::UnsafeCell<Option<T>> }
unsafe impl<T> Sync for SpinLock<T> {}
impl<T> SpinLock<T> {
    const fn new() -> Self { SpinLock { locked: core::sync::atomic::AtomicBool::new(false), data: core::cell::UnsafeCell::new(None) } }
    fn lock(&self) -> Result<SpinGuard<'_, T>, ()> {
        while self.locked.compare_exchange(false, true, core::sync::atomic::Ordering::Acquire, core::sync::atomic::Ordering::Relaxed).is_err() {
            core::hint::spin_loop();
        }
        Result::Ok(SpinGuard { lock: self, init: false })
    }
}
struct SpinGuard<'a, T> { lock: &'a SpinLock<T>, init: bool }
impl<'a, T> core::ops::Deref for SpinGuard<'a, T> {
    type Target = T;
    fn deref(&self) -> &T { unsafe { (*self.lock.data.get()).as_ref().unwrap() } }
}
impl<'a, T> core::ops::DerefMut for SpinGuard<'a, T> {
    fn deref_mut(&mut self) -> &mut T { unsafe { (*self.lock.data.get()).as_mut().unwrap() } }
}
impl<'a, T> Drop for SpinGuard<'a, T> {
    fn drop(&mut self) { self.lock.locked.store(false, core::sync::atomic::Ordering::Release); }
}

fn st() -> &'static SpinLock<State> {
    static S: SpinLock<State> = SpinLock::new();
    if unsafe { (*S.data.get()).is_none() } {
        unsafe { *S.data.get() = Some(State {
            displays: vec![(1024, 768, 1.0, "Built-in Display".into())],
            display_origins: vec![(0, 0)],
            windows: Vec::new(),
            apps: Vec::new(),
            menu_app: "App".into(),
            menus: Vec::new(),
            status_items: Vec::new(),
            dialogs: Vec::new(),
            next_status_id: 1,
            next_dialog_id: 1,
            dialog_scripts: Vec::new(),
            hotkeys: Vec::new(),
            next_hotkey_id: 1,
            ime_marked: String::new(),
            ime_committed: Vec::new(),
            clipboard: Vec::new(),
            clip_change: 0,
            next_id: 1,
            z_counter: 1,
            cursor: (512, 384, 1),
            events: Vec::new(),
            drag_kind: None,
            drag_data: Vec::new(),
            drag_target: 0,
            drag_active: false,
            app_order: Vec::new(),
            focused_pid: 1,
            scene: Vec::new(),
            scene_w: 0,
            scene_h: 0,
            dock_h: 28,
            menubar_h: 24,
            titlebar_h: 28,
        }); }
    }
    &S
}

fn floor_f(x: f64) -> f64 { let t = x as i64 as f64; if t > x { t - 1.0 } else { t } }
fn ceil_f(x: f64) -> f64 { let t = x as i64 as f64; if t < x { t + 1.0 } else { t } }
fn sqrt_f(x: f64) -> f64 {
    if x <= 0.0 { return 0.0; }
    let mut g = x;
    for _ in 0..40 { let ng = 0.5 * (g + x / g); if (ng - g).abs() < 1e-9 { g = ng; break; } g = ng; }
    g
}
fn round_u8(x: f64) -> u8 {
    if x <= 0.0 { return 0; }
    if x >= 255.0 { return 255; }
    (if x < 0.0 { x - 0.5 } else { x + 0.5 }) as u8
}

unsafe fn cstr(p: *const u8) -> String {
    if p.is_null() {
        return String::new();
    }
    let mut n = 0usize;
    while *p.add(n) != 0 && n < 4096 {
        n += 1;
    }
    core::str::from_utf8(core::slice::from_raw_parts(p, n)).unwrap_or("").to_string()
}

unsafe fn copy_out(buf: *mut u8, cap: usize, data: &[u8]) -> i32 {
    if buf.is_null() || cap == 0 {
        return data.len() as i32;
    }
    let n = data.len().min(cap);
    core::ptr::copy_nonoverlapping(data.as_ptr(), buf, n);
    n as i32
}

// ---- displays ----

#[no_mangle]
pub extern "C" fn dw_ws_reset() {
    if let Ok(mut s) = st().lock() {
        s.displays = vec![(1024, 768, 1.0, "Built-in Display".into())];
        s.display_origins = vec![(0, 0)];
        s.windows.clear();
        s.apps.clear();
        s.menus.clear();
        s.status_items.clear();
        s.dialogs.clear();
        s.next_status_id = 1;
        s.next_dialog_id = 1;
        s.dialog_scripts.clear();
        s.hotkeys.clear();
        s.next_hotkey_id = 1;
        s.ime_marked.clear();
        s.ime_committed.clear();
        s.menu_app = "App".into();
        s.clipboard.clear();
        s.clip_change = 0;
        s.next_id = 1;
        s.z_counter = 1;
        s.cursor = (512, 384, 1);
        s.events.clear();
        s.drag_active = false;
        s.drag_target = 0;
        s.drag_kind = None;
        s.drag_data.clear();
        s.app_order.clear();
        s.focused_pid = 1;
        s.scene.clear();
        s.scene_w = 0;
        s.scene_h = 0;
    }
}

#[no_mangle]
pub unsafe extern "C" fn dw_ws_display_add_impl(w: i32, h: i32, scale: f64, name: *const u8) -> i32 {
    if let Ok(mut s) = st().lock() {
        s.displays.push((w, h, scale, cstr(name)));
        s.display_origins.push((0, 0));
        return (s.displays.len() - 1) as i32;
    }
    -1
}

#[no_mangle]
pub extern "C" fn dw_ws_display_count() -> i32 {
    st().lock().map(|s| s.displays.len() as i32).unwrap_or(0)
}

#[no_mangle]
pub unsafe extern "C" fn dw_ws_display_info(i: i32, out: *mut i64) -> i32 {
    let s = match st().lock() {
        Ok(s) => s,
        Err(_) => return -1,
    };
    if i < 0 || i as usize >= s.displays.len() || out.is_null() {
        return -1;
    }
    let d = &s.displays[i as usize];
    *out.add(0) = d.0 as i64;
    *out.add(1) = d.1 as i64;
    *out.add(2) = d.2.to_bits() as i64;
    *out.add(3) = d.3.len() as i64;
    0
}

/// Set a display's top-left origin in the virtual desktop (multi-monitor
/// layout).  `dw_ws_display_bounds` reports [x, y, w, h].
#[no_mangle]
pub extern "C" fn dw_ws_display_set_origin(i: i32, x: i32, y: i32) -> i32 {
    if let Ok(mut s) = st().lock() {
        if i >= 0 && (i as usize) < s.displays.len() {
            let n = s.displays.len();
            if s.display_origins.len() < n {
                s.display_origins.resize(n, (0, 0));
            }
            s.display_origins[i as usize] = (x, y);
            return 0;
        }
    }
    -1
}

/// out = [x, y, w, h] in points for display `i`.
#[no_mangle]
pub unsafe extern "C" fn dw_ws_display_bounds(i: i32, out: *mut i64) -> i32 {
    let s = match st().lock() { Ok(s) => s, Err(_) => return -1 };
    if i < 0 || i as usize >= s.displays.len() || out.is_null() {
        return -1;
    }
    let d = &s.displays[i as usize];
    let (ox, oy) = s.display_origins.get(i as usize).copied().unwrap_or((0, 0));
    *out.add(0) = ox as i64;
    *out.add(1) = oy as i64;
    *out.add(2) = d.0 as i64;
    *out.add(3) = d.1 as i64;
    0
}

#[no_mangle]
pub unsafe extern "C" fn dw_ws_display_text(i: i32, buf: *mut u8, cap: usize) -> i32 {
    let s = match st().lock() {
        Ok(s) => s,
        Err(_) => return -1,
    };
    if i < 0 || i as usize >= s.displays.len() {
        return -1;
    }
    copy_out(buf, cap, s.displays[i as usize].3.as_bytes())
}

// ---- apps ----

#[no_mangle]
pub unsafe extern "C" fn dw_ws_register_app(pid: i32, name: *const u8, bundle_id: *const u8) -> i32 {
    if let Ok(mut s) = st().lock() {
        let nm = cstr(name);
        let bi = cstr(bundle_id);
        if let Some(a) = s.apps.iter_mut().find(|a| a.pid == pid) {
            a.name = nm;
            a.bundle_id = bi;
            return 0;
        }
        let first = s.apps.is_empty();
        s.apps.push(App { pid, name: nm, bundle_id: bi, active: first, hidden: false });
        s.app_order.push(pid);
        if first {
            s.focused_pid = pid;
        }
        return 0;
    }
    -1
}

#[no_mangle]
pub extern "C" fn dw_ws_app_count() -> i32 {
    st().lock().map(|s| s.apps.len() as i32).unwrap_or(0)
}

#[no_mangle]
pub unsafe extern "C" fn dw_ws_app_info(i: i32, out: *mut i64) -> i32 {
    let s = match st().lock() {
        Ok(s) => s,
        Err(_) => return -1,
    };
    if i < 0 || i as usize >= s.apps.len() || out.is_null() {
        return -1;
    }
    let a = &s.apps[i as usize];
    *out.add(0) = a.pid as i64;
    *out.add(1) = if a.active { 1 } else { 0 };
    *out.add(2) = if a.hidden { 1 } else { 0 };
    *out.add(3) = a.name.len() as i64;
    *out.add(4) = a.bundle_id.len() as i64;
    0
}

#[no_mangle]
pub unsafe extern "C" fn dw_ws_app_text(i: i32, which: i32, buf: *mut u8, cap: usize) -> i32 {
    let s = match st().lock() {
        Ok(s) => s,
        Err(_) => return -1,
    };
    if i < 0 || i as usize >= s.apps.len() {
        return -1;
    }
    let a = &s.apps[i as usize];
    let text = if which == 1 { &a.bundle_id } else { &a.name };
    copy_out(buf, cap, text.as_bytes())
}

#[no_mangle]
pub extern "C" fn dw_ws_app_activate(pid: i32) -> i32 {
    if let Ok(mut s) = st().lock() {
        let exists = s.apps.iter().any(|a| a.pid == pid);
        if !exists {
            return -1;
        }
        for a in s.apps.iter_mut() {
            a.active = a.pid == pid;
            if a.pid == pid {
                a.hidden = false;
            }
        }
        s.focused_pid = pid;
        return 0;
    }
    -1
}

#[no_mangle]
pub extern "C" fn dw_ws_app_hide(pid: i32, hidden: i32) -> i32 {
    if let Ok(mut s) = st().lock() {
        if let Some(a) = s.apps.iter_mut().find(|a| a.pid == pid) {
            a.hidden = hidden != 0;
            return 0;
        }
    }
    -1
}

#[no_mangle]
pub extern "C" fn dw_ws_app_terminate(pid: i32) -> i32 {
    if let Ok(mut s) = st().lock() {
        s.apps.retain(|a| a.pid != pid);
        s.app_order.retain(|p| *p != pid);
        s.windows.retain(|w| w.pid != pid);
        if s.focused_pid == pid {
            s.focused_pid = s.app_order.last().copied().unwrap_or(0);
        }
        return 0;
    }
    -1
}

#[no_mangle]
pub extern "C" fn dw_ws_active_pid() -> i32 {
    st().lock().map(|s| s.focused_pid).unwrap_or(0)
}

// ---- windows ----

#[no_mangle]
pub unsafe extern "C" fn dw_ws_window_create(
    pid: i32,
    title: *const u8,
    x: i32,
    y: i32,
    w: i32,
    h: i32,
    style: i32,
) -> u64 {
    if let Ok(mut s) = st().lock() {
        let id = s.next_id;
        s.next_id += 1;
        let z = s.z_counter;
        s.z_counter += 1;
        let title_s = cstr(title);
        s.windows.push(Win {
            id,
            pid,
            title: title_s,
            x,
            y,
            w: w.max(1),
            h: h.max(1),
            level: 0,
            visible: true,
            minimized: false,
            zoomed: false,
            fullscreen: false,
            saved: None,
            key: false,
            main: false,
            style,
            pixels: Vec::new(),
            pix_w: 0,
            pix_h: 0,
            accept_drop: false,
            z,
        });
        return id;
    }
    0
}

#[no_mangle]
pub unsafe extern "C" fn dw_ws_window_update(id: u64, title: *const u8, x: i32, y: i32, w: i32, h: i32, level: i32) -> i32 {
    if let Ok(mut s) = st().lock() {
        if let Some(win) = s.windows.iter_mut().find(|w| w.id == id) {
            if !title.is_null() {
                let ts = cstr(title);
                win.title = ts;
            }
            win.x = x;
            win.y = y;
            win.w = w.max(1);
            win.h = h.max(1);
            win.level = level;
            return 0;
        }
    }
    -1
}

#[no_mangle]
pub extern "C" fn dw_ws_window_set_visible(id: u64, visible: i32) -> i32 {
    if let Ok(mut s) = st().lock() {
        s.z_counter += 1;
        let z = s.z_counter;
        if let Some(win) = s.windows.iter_mut().find(|w| w.id == id) {
            win.visible = visible != 0;
            if visible != 0 {
                win.z = z;
            }
            return 0;
        }
    }
    -1
}

#[no_mangle]
pub extern "C" fn dw_ws_window_focus(id: u64) -> i32 {
    if let Ok(mut s) = st().lock() {
        let pid = match s.windows.iter().find(|w| w.id == id) {
            Some(w) => w.pid,
            None => return -1,
        };
        s.z_counter += 1;
        let z = s.z_counter;
        for w in s.windows.iter_mut() {
            w.key = false;
            if w.id == id {
                w.z = z;
                w.key = true;
                w.visible = true;
            }
        }
        for a in s.apps.iter_mut() {
            a.active = a.pid == pid;
            if a.pid == pid {
                a.hidden = false;
            }
        }
        s.focused_pid = pid;
        return 0;
    }
    -1
}

#[no_mangle]
pub extern "C" fn dw_ws_window_set_key(id: u64, key: i32) -> i32 {
    if key != 0 {
        return dw_ws_window_focus(id);
    }
    if let Ok(mut s) = st().lock() {
        if let Some(w) = s.windows.iter_mut().find(|w| w.id == id) {
            w.key = false;
            return 0;
        }
    }
    -1
}

#[no_mangle]
pub extern "C" fn dw_ws_window_set_main(id: u64, main: i32) -> i32 {
    if let Ok(mut s) = st().lock() {
        for w in s.windows.iter_mut() {
            w.main = main != 0 && w.id == id;
        }
        return 0;
    }
    -1
}

#[no_mangle]
pub extern "C" fn dw_ws_window_minimize(id: u64, v: i32) -> i32 {
    if let Ok(mut s) = st().lock() {
        s.z_counter += 1;
        let z = s.z_counter;
        if let Some(w) = s.windows.iter_mut().find(|w| w.id == id) {
            w.minimized = v != 0;
            if v == 0 {
                w.z = z;
            }
            return 0;
        }
    }
    -1
}

#[no_mangle]
pub extern "C" fn dw_ws_window_zoom(id: u64, v: i32) -> i32 {
    if let Ok(mut s) = st().lock() {
        let (sw, sh) = s.displays.first().map(|d| (d.0, d.1)).unwrap_or((1024, 768));
        let mbh = s.menubar_h;
        if let Some(w) = s.windows.iter_mut().find(|w| w.id == id) {
            if v != 0 && !w.zoomed {
                w.saved = Some((w.x, w.y, w.w, w.h));
                w.x = 0;
                w.y = 0;
                w.w = sw;
                w.h = sh - mbh;
                w.zoomed = true;
            } else if v == 0 && w.zoomed {
                if let Some((x, y, ww, hh)) = w.saved.take() {
                    w.x = x;
                    w.y = y;
                    w.w = ww;
                    w.h = hh;
                }
                w.zoomed = false;
            }
            return 0;
        }
    }
    -1
}

#[no_mangle]
pub extern "C" fn dw_ws_window_fullscreen(id: u64, v: i32) -> i32 {
    if let Ok(mut s) = st().lock() {
        let (sw, sh) = s.displays.first().map(|d| (d.0, d.1)).unwrap_or((1024, 768));
        s.z_counter += 1;
        let z = s.z_counter;
        if let Some(w) = s.windows.iter_mut().find(|w| w.id == id) {
            if v != 0 && !w.fullscreen {
                w.saved = Some((w.x, w.y, w.w, w.h));
                w.x = 0;
                w.y = 0;
                w.w = sw;
                w.h = sh;
                w.fullscreen = true;
                w.z = z;
            } else if v == 0 && w.fullscreen {
                if let Some((x, y, ww, hh)) = w.saved.take() {
                    w.x = x;
                    w.y = y;
                    w.w = ww;
                    w.h = hh;
                }
                w.fullscreen = false;
            }
            return 0;
        }
    }
    -1
}

#[no_mangle]
pub extern "C" fn dw_ws_window_close(id: u64) -> i32 {
    if let Ok(mut s) = st().lock() {
        let n = s.windows.len();
        s.windows.retain(|w| w.id != id);
        if s.windows.len() != n {
            if let Some(key) = s.windows.iter().filter(|w| w.visible && !w.minimized).max_by_key(|w| w.z) {
                let kid = key.id;
                drop(s);
                return dw_ws_window_focus(kid);
            }
            return 0;
        }
    }
    -1
}

#[no_mangle]
pub unsafe extern "C" fn dw_ws_window_set_pixels(id: u64, w: i32, h: i32, rgba: *const u8, len: usize) -> i32 {
    if w <= 0 || h <= 0 || rgba.is_null() || len < (w as usize) * (h as usize) * 4 {
        return -1;
    }
    if let Ok(mut s) = st().lock() {
        if let Some(win) = s.windows.iter_mut().find(|x| x.id == id) {
            let n = (w as usize) * (h as usize) * 4;
            win.pixels = core::slice::from_raw_parts(rgba, n).to_vec();
            win.pix_w = w;
            win.pix_h = h;
            return 0;
        }
    }
    -1
}

#[no_mangle]
pub extern "C" fn dw_ws_window_count() -> i32 {
    st().lock().map(|s| s.windows.len() as i32).unwrap_or(0)
}

/// `out`: [id, pid, x, y, w, h, visible, minimized, zoomed, fullscreen, key, main, level, z, title_len, accept_drop]
#[no_mangle]
pub extern "C" fn dw_ws_window_info(i: i32, out: *mut i64) -> i32 {
    let s = match st().lock() {
        Ok(s) => s,
        Err(_) => return -1,
    };
    if out.is_null() {
        return -1;
    }
    if i < 0 {
        // find key window
        if let Some(w) = s.windows.iter().find(|w| w.key) {
            return fill_info(w, out);
        }
        return -1;
    }
    if i as usize >= s.windows.len() {
        return -1;
    }
    fill_info(&s.windows[i as usize], out)
}

fn fill_info(w: &Win, out: *mut i64) -> i32 {
    unsafe {
        *out.add(0) = w.id as i64;
        *out.add(1) = w.pid as i64;
        *out.add(2) = w.x as i64;
        *out.add(3) = w.y as i64;
        *out.add(4) = w.w as i64;
        *out.add(5) = w.h as i64;
        *out.add(6) = if w.visible { 1 } else { 0 };
        *out.add(7) = if w.minimized { 1 } else { 0 };
        *out.add(8) = if w.zoomed { 1 } else { 0 };
        *out.add(9) = if w.fullscreen { 1 } else { 0 };
        *out.add(10) = if w.key { 1 } else { 0 };
        *out.add(11) = if w.main { 1 } else { 0 };
        *out.add(12) = w.level as i64;
        *out.add(13) = w.z as i64;
        *out.add(14) = w.title.len() as i64;
        *out.add(15) = if w.accept_drop { 1 } else { 0 };
    }
    0
}

#[no_mangle]
pub unsafe extern "C" fn dw_ws_window_title(i: i32, buf: *mut u8, cap: usize) -> i32 {
    let s = match st().lock() {
        Ok(s) => s,
        Err(_) => return -1,
    };
    if i < 0 {
        if let Some(w) = s.windows.iter().find(|w| w.key) {
            return copy_out(buf, cap, w.title.as_bytes());
        }
        return -1;
    }
    if i as usize >= s.windows.len() {
        return -1;
    }
    copy_out(buf, cap, s.windows[i as usize].title.as_bytes())
}

#[no_mangle]
pub extern "C" fn dw_ws_window_set_accept_drop(id: u64, v: i32) -> i32 {
    if let Ok(mut s) = st().lock() {
        if let Some(w) = s.windows.iter_mut().find(|w| w.id == id) {
            w.accept_drop = v != 0;
            return 0;
        }
    }
    -1
}

/// Topmost visible window at global (x,y); returns id or 0.
#[no_mangle]
pub extern "C" fn dw_ws_window_at(x: i32, y: i32) -> u64 {
    let s = match st().lock() {
        Ok(s) => s,
        Err(_) => return 0,
    };
    let mut best: Option<&Win> = None;
    for w in &s.windows {
        if !w.visible || w.minimized {
            continue;
        }
        if x >= w.x && x < w.x + w.w && y >= w.y && y < w.y + w.h {
            best = match best {
                Some(b) if b.z >= w.z => Some(b),
                _ => Some(w),
            };
        }
    }
    best.map(|w| w.id).unwrap_or(0)
}

/// Window whose region includes global point, including minimized windows in
/// the Dock strip (returns id for dock hit when y >= height - dock_h).
#[no_mangle]
pub extern "C" fn dw_ws_dock_hit(x: i32, y: i32, sw: i32, sh: i32) -> i32 {
    let s = match st().lock() {
        Ok(s) => s,
        Err(_) => return -1,
    };
    if y < sh - s.dock_h {
        return -1;
    }
    let app_w = 44;
    let mut ax = 8;
    for a in &s.apps {
        if x >= ax && x < ax + app_w {
            return a.pid;
        }
        ax += app_w + 8;
    }
    -1
}

// ---- menu bar ----

#[no_mangle]
pub unsafe extern "C" fn dw_ws_menu_clear(app_name: *const u8) {
    if let Ok(mut s) = st().lock() {
        s.menus.clear();
        if !app_name.is_null() {
            s.menu_app = cstr(app_name);
        }
    }
}

#[no_mangle]
pub unsafe extern "C" fn dw_ws_menu_add(title: *const u8, action: *const u8, key: *const u8, flags: i32) -> i32 {
    if let Ok(mut s) = st().lock() {
        let sep = flags & 1 != 0;
        let disabled = flags & 2 != 0;
        let checked = flags & 4 != 0;
        s.menus.push(MenuItem {
            title: if sep { String::new() } else { cstr(title) },
            action: cstr(action),
            key: cstr(key),
            enabled: !disabled,
            separator: sep,
            checked,
            submenu: None,
        });
        return (s.menus.len() - 1) as i32;
    }
    -1
}

#[no_mangle]
pub extern "C" fn dw_ws_menu_count() -> i32 {
    st().lock().map(|s| s.menus.len() as i32).unwrap_or(0)
}

/// Returns 1 if item is a separator, 2 if disabled, 4 if checked, 8 if enabled.
#[no_mangle]
pub extern "C" fn dw_ws_menu_item_flags(i: i32) -> i32 {
    let s = match st().lock() {
        Ok(s) => s,
        Err(_) => return 0,
    };
    if i < 0 || i as usize >= s.menus.len() {
        return 0;
    }
    let m = &s.menus[i as usize];
    (if m.separator { 1 } else { 0 }) | (if !m.enabled { 2 } else { 0 }) | (if m.checked { 4 } else { 0 }) | 8
}

#[no_mangle]
pub unsafe extern "C" fn dw_ws_menu_item_text(i: i32, which: i32, buf: *mut u8, cap: usize) -> i32 {
    let s = match st().lock() {
        Ok(s) => s,
        Err(_) => return -1,
    };
    if i < 0 || i as usize >= s.menus.len() {
        return -1;
    }
    let m = &s.menus[i as usize];
    let t = match which {
        0 => &m.title,
        1 => &m.action,
        _ => &m.key,
    };
    copy_out(buf, cap, t.as_bytes())
}

#[no_mangle]
pub unsafe extern "C" fn dw_ws_menu_app_name(buf: *mut u8, cap: usize) -> i32 {
    let s = match st().lock() {
        Ok(s) => s,
        Err(_) => return -1,
    };
    copy_out(buf, cap, s.menu_app.as_bytes())
}

/// Simulate selecting menu item `i`; returns 1 when the item is enabled and
/// not a separator (so the app should dispatch its action), 0 otherwise.
#[no_mangle]
pub extern "C" fn dw_ws_menu_select(i: i32) -> i32 {
    if let Ok(mut s) = st().lock() {
        if i < 0 || i as usize >= s.menus.len() {
            return 0;
        }
        let m = &mut s.menus[i as usize];
        if m.separator || !m.enabled {
            return 0;
        }
        if !m.action.is_empty() && m.key.is_empty() {
            m.checked = !m.checked;
        }
        return 1;
    }
    0
}

// ---- IME composition / commit (NSTextInputClient path) ----

/// Post an IME marked (composing) text update to the key window (kind 11).
#[no_mangle]
pub unsafe extern "C" fn dw_ws_ime_set_marked(text: *const u8) -> i32 {
    if let Ok(mut s) = st().lock() {
        s.ime_marked = cstr(text);
        drop(s);
        dw_ws_input_impl(11, 0.0, 0.0, 0, 0, 0);
        return 0;
    }
    -1
}

/// Commit composed IME text to the key window (kind 12), clearing the marked
/// composition.
#[no_mangle]
pub unsafe extern "C" fn dw_ws_ime_commit(text: *const u8) -> i32 {
    if let Ok(mut s) = st().lock() {
        let t = cstr(text);
        s.ime_marked.clear();
        s.ime_committed.push(t);
        drop(s);
        dw_ws_input_impl(12, 0.0, 0.0, 0, 0, 0);
        return 0;
    }
    -1
}

/// Last marked (kind 0) or last committed (kind 1) IME text.
#[no_mangle]
pub unsafe extern "C" fn dw_ws_ime_text(kind: i32, buf: *mut u8, cap: usize) -> i32 {
    let s = match st().lock() { Ok(s) => s, Err(_) => return -1 };
    let t = if kind == 0 {
        s.ime_marked.clone()
    } else {
        s.ime_committed.last().cloned().unwrap_or_default()
    };
    copy_out(buf, cap, t.as_bytes())
}

#[no_mangle]
pub extern "C" fn dw_ws_ime_committed_count() -> i32 {
    st().lock().map(|s| s.ime_committed.len() as i32).unwrap_or(0)
}

// ---- global hot keys (RegisterHotKey equivalent) ----

/// Register a global hot key (keycode + modifier flags).  Returns its id;
/// `dw_ws_hotkey_fire(keycode, modifiers)` reports which hot key matched.
#[no_mangle]
pub extern "C" fn dw_ws_hotkey_register(keycode: i32, modifiers: i32) -> u32 {
    if let Ok(mut s) = st().lock() {
        let id = s.next_hotkey_id;
        s.next_hotkey_id += 1;
        s.hotkeys.push(HotKey { id, keycode, modifiers, fired: 0 });
        return id;
    }
    0
}

#[no_mangle]
pub extern "C" fn dw_ws_hotkey_unregister(id: u32) -> i32 {
    if let Ok(mut s) = st().lock() {
        let before = s.hotkeys.len();
        s.hotkeys.retain(|h| h.id != id);
        return if s.hotkeys.len() != before { 0 } else { -1 };
    }
    -1
}

/// Match a key event against the registered hot keys; returns the id of the
/// matching hot key (and increments its `fired` counter), or 0.
#[no_mangle]
pub extern "C" fn dw_ws_hotkey_fire(keycode: i32, modifiers: i32) -> u32 {
    if let Ok(mut s) = st().lock() {
        if let Some(h) = s.hotkeys.iter_mut().find(|h| h.keycode == keycode && h.modifiers == modifiers) {
            h.fired += 1;
            return h.id;
        }
    }
    0
}

#[no_mangle]
pub extern "C" fn dw_ws_hotkey_count() -> i32 {
    st().lock().map(|s| s.hotkeys.len() as i32).unwrap_or(0)
}

/// out = [id, keycode, modifiers, fired].
#[no_mangle]
pub unsafe extern "C" fn dw_ws_hotkey_info(i: i32, out: *mut i64) -> i32 {
    let s = match st().lock() { Ok(s) => s, Err(_) => return -1 };
    if i < 0 || i as usize >= s.hotkeys.len() || out.is_null() { return -1; }
    let h = &s.hotkeys[i as usize];
    *out.add(0) = h.id as i64;
    *out.add(1) = h.keycode as i64;
    *out.add(2) = h.modifiers as i64;
    *out.add(3) = h.fired as i64;
    0
}

// ---- clipboard ----

#[no_mangle]
pub extern "C" fn dw_ws_clipboard_clear() -> i32 {
    if let Ok(mut s) = st().lock() {
        s.clipboard.clear();
        s.clip_change += 1;
        return s.clip_change;
    }
    -1
}

#[no_mangle]
pub unsafe extern "C" fn dw_ws_clipboard_set(kind: *const u8, data: *const u8, len: usize) -> i32 {
    if let Ok(mut s) = st().lock() {
        let k = cstr(kind);
        let bytes = if data.is_null() || len == 0 {
            Vec::new()
        } else {
            core::slice::from_raw_parts(data, len).to_vec()
        };
        s.clipboard.retain(|c| c.kind != k);
        s.clipboard.push(ClipEntry { kind: k, data: bytes });
        s.clip_change += 1;
        return s.clip_change;
    }
    -1
}

#[no_mangle]
pub unsafe extern "C" fn dw_ws_clipboard_get(kind: *const u8, buf: *mut u8, cap: usize) -> i32 {
    let s = match st().lock() {
        Ok(s) => s,
        Err(_) => return -1,
    };
    let k = cstr(kind);
    match s.clipboard.iter().find(|c| c.kind == k) {
        Some(c) => copy_out(buf, cap, &c.data),
        None => -1,
    }
}

#[no_mangle]
pub extern "C" fn dw_ws_clipboard_has(kind: *const u8) -> i32 {
    let s = match st().lock() {
        Ok(s) => s,
        Err(_) => return 0,
    };
    let k = unsafe { cstr(kind) };
    if s.clipboard.iter().any(|c| c.kind == k) {
        1
    } else {
        0
    }
}

#[no_mangle]
pub extern "C" fn dw_ws_clipboard_types() -> i32 {
    st().lock().map(|s| s.clipboard.len() as i32).unwrap_or(0)
}

#[no_mangle]
pub unsafe extern "C" fn dw_ws_clipboard_type_at(i: i32, buf: *mut u8, cap: usize) -> i32 {
    let s = match st().lock() {
        Ok(s) => s,
        Err(_) => return -1,
    };
    if i < 0 || i as usize >= s.clipboard.len() {
        return -1;
    }
    copy_out(buf, cap, s.clipboard[i as usize].kind.as_bytes())
}

#[no_mangle]
pub extern "C" fn dw_ws_clipboard_change_count() -> i32 {
    st().lock().map(|s| s.clip_change).unwrap_or(0)
}

// ---- cursor ----

#[no_mangle]
pub extern "C" fn dw_ws_cursor_set(x: i32, y: i32) -> i32 {
    if let Ok(mut s) = st().lock() {
        let sw = s.displays.first().map(|d| d.0).unwrap_or(1024);
        let sh = s.displays.first().map(|d| d.1).unwrap_or(768);
        s.cursor.0 = x.clamp(0, sw - 1);
        s.cursor.1 = y.clamp(0, sh - 1);
        return 0;
    }
    -1
}

#[no_mangle]
pub extern "C" fn dw_ws_cursor_get(out: *mut i32) -> i32 {
    if let Ok(s) = st().lock() {
        if !out.is_null() {
            unsafe {
                *out.add(0) = s.cursor.0;
                *out.add(1) = s.cursor.1;
                *out.add(2) = s.cursor.2;
            }
        }
        return 0;
    }
    -1
}

#[no_mangle]
pub extern "C" fn dw_ws_cursor_kind(kind: i32) -> i32 {
    if let Ok(mut s) = st().lock() {
        s.cursor.2 = kind;
        return 0;
    }
    -1
}

// ---- drag and drop ----

#[no_mangle]
pub unsafe extern "C" fn dw_ws_drag_begin(kind: *const u8, data: *const u8, len: usize) -> i32 {
    if let Ok(mut s) = st().lock() {
        s.drag_kind = Some(cstr(kind));
        s.drag_data = if data.is_null() || len == 0 {
            Vec::new()
        } else {
            core::slice::from_raw_parts(data, len).to_vec()
        };
        s.drag_active = true;
        s.drag_target = 0;
        return 0;
    }
    -1
}

/// End a drag at global (x,y): resolves the drop target window. Returns target
/// window id (0 if none accepts drops).
#[no_mangle]
pub extern "C" fn dw_ws_drag_drop(x: i32, y: i32) -> u64 {
    let wid = {
        let s_ro = match st().lock() {
            Ok(s) => s,
            Err(_) => return 0,
        };
        let mut best: Option<&Win> = None;
        for w in &s_ro.windows {
            if !w.visible || w.minimized || !w.accept_drop {
                continue;
            }
            if x >= w.x && x < w.x + w.w && y >= w.y && y < w.y + w.h {
                best = match best {
                    Some(b) if b.z >= w.z => Some(b),
                    _ => Some(w),
                };
            }
        }
        best.map(|w| w.id).unwrap_or(0)
    };
    if let Ok(mut s) = st().lock() {
        s.drag_target = wid;
        s.drag_active = false;
    }
    wid
}

#[no_mangle]
pub unsafe extern "C" fn dw_ws_drag_kind(buf: *mut u8, cap: usize) -> i32 {
    let s = match st().lock() {
        Ok(s) => s,
        Err(_) => return -1,
    };
    match &s.drag_kind {
        Some(k) => copy_out(buf, cap, k.as_bytes()),
        None => -1,
    }
}

#[no_mangle]
pub unsafe extern "C" fn dw_ws_drag_data(buf: *mut u8, cap: usize) -> i32 {
    let s = match st().lock() {
        Ok(s) => s,
        Err(_) => return -1,
    };
    copy_out(buf, cap, &s.drag_data)
}

#[no_mangle]
pub extern "C" fn dw_ws_drag_target() -> u64 {
    st().lock().map(|s| s.drag_target).unwrap_or(0)
}

// ---- input event routing ----

/// Push a global input event (`kind` as in InputEvent). It is routed to the
/// key window (or the topmost visible window under the pointer, which becomes
/// key on mouse-down) and stored with window-local coordinates.
#[no_mangle]
pub extern "C" fn dw_ws_input_impl(kind: i32, gx: f64, gy: f64, code: i32, flags: i32, ch: u32) -> i64 {
    if let Ok(mut s) = st().lock() {
        let ix = gx as i32;
        let iy = gy as i32;
        let mut target: u64 = 0;
        if kind >= 1 && kind <= 6 {
            // pointer events: topmost window under the pointer
            let mut best: Option<&Win> = None;
            for w in &s.windows {
                if !w.visible || w.minimized {
                    continue;
                }
                if ix >= w.x && ix < w.x + w.w && iy >= w.y && iy < w.y + w.h {
                    best = match best {
                        Some(b) if b.z >= w.z => Some(b),
                        _ => Some(w),
                    };
                }
            }
            if let Some(w) = best {
                target = w.id;
            }
            if kind == 1 {
                if target != 0 {
                    // focus the window on mouse-down
                    let pid = s.windows.iter().find(|w| w.id == target).map(|w| w.pid).unwrap_or(0);
                    s.z_counter += 1;
                    let z = s.z_counter;
                    for w in s.windows.iter_mut() {
                        w.key = w.id == target;
                        if w.id == target {
                            w.z = z;
                        }
                    }
                    for a in s.apps.iter_mut() {
                        a.active = a.pid == pid;
                    }
                    s.focused_pid = pid;
                }
            }
        } else if kind == 11 || kind == 12 {
            // IME composition (11) / commit (12) events target the key window;
            // the event's payload (marked/committed text) is kept in State
            // (ime_marked / ime_committed) and fetched with dw_ws_ime_text.
            target = s.windows.iter().find(|w| w.key).map(|w| w.id).unwrap_or(0);
            if target == 0 {
                target = s.windows.iter().filter(|w| w.visible && !w.minimized).max_by_key(|w| w.z).map(|w| w.id).unwrap_or(0);
            }
            let (lx, ly) = (0.0, 0.0);
            let mut chars = [0u8; 8];
            chars[0] = (ch & 0xff) as u8;
            chars[1] = ((ch >> 8) & 0xff) as u8;
            s.events.push(InputEvent { win: target, kind, x: lx, y: ly, gx: 0.0, gy: 0.0, code, flags, chars });
            return target as i64;
        } else if kind == 7 || kind == 8 || kind == 10 {
            target = s.windows.iter().find(|w| w.key).map(|w| w.id).unwrap_or(0);
            if target == 0 {
                target = s.windows.iter().filter(|w| w.visible && !w.minimized).max_by_key(|w| w.z).map(|w| w.id).unwrap_or(0);
            }
        } else if kind == 9 {
            let mut best: Option<&Win> = None;
            for w in &s.windows {
                if !w.visible || w.minimized {
                    continue;
                }
                if ix >= w.x && ix < w.x + w.w && iy >= w.y && iy < w.y + w.h {
                    best = match best {
                        Some(b) if b.z >= w.z => Some(b),
                        _ => Some(w),
                    };
                }
            }
            if let Some(w) = best {
                target = w.id;
            }
        }
        let (lx, ly) = match s.windows.iter().find(|w| w.id == target) {
            Some(w) => ((gx - w.x as f64), (gy - w.y as f64)),
            None => (gx, gy),
        };
        let mut chars = [0u8; 8];
        chars[0] = (ch & 0xff) as u8;
        chars[1] = ((ch >> 8) & 0xff) as u8;
        chars[2] = ((ch >> 16) & 0xff) as u8;
        chars[3] = ((ch >> 24) & 0xff) as u8;
        s.events.push(InputEvent { win: target, kind, x: lx, y: ly, gx, gy, code, flags, chars });
        return target as i64;
    }
    -1
}

#[no_mangle]
pub extern "C" fn dw_ws_event_count() -> i32 {
    st().lock().map(|s| s.events.len() as i32).unwrap_or(0)
}

/// Pop the oldest event. `out`: [win, kind, lx_bits, ly_bits, gx_bits, gy_bits, code, flags] (f64s as i64 bits).
#[no_mangle]
pub extern "C" fn dw_ws_event_pop(out: *mut i64) -> i32 {
    if let Ok(mut s) = st().lock() {
        if s.events.is_empty() {
            return 0;
        }
        let e = s.events.remove(0);
        if !out.is_null() {
            unsafe {
                *out.add(0) = e.win as i64;
                *out.add(1) = e.kind as i64;
                *out.add(2) = e.x.to_bits() as i64;
                *out.add(3) = e.y.to_bits() as i64;
                *out.add(4) = e.gx.to_bits() as i64;
                *out.add(5) = e.gy.to_bits() as i64;
                *out.add(6) = e.code as i64;
                *out.add(7) = e.flags as i64;
                *out.add(8) = i64::from_le_bytes(e.chars);
            }
        }
        return 1;
    }
    0
}

// ---- compositor ----

#[inline]
fn blend_px(dst: &mut [u8], i: usize, r: f64, g: f64, b: f64, a: f64) {
    let ia = a.clamp(0.0, 1.0);
    // Opaque source: the general formula reduces to a direct store (oa == 1,
    // rr == r), so keep the exact same rounding without any blending math.
    if ia >= 1.0 {
        dst[i] = round_u8(r * 255.0);
        dst[i + 1] = round_u8(g * 255.0);
        dst[i + 2] = round_u8(b * 255.0);
        dst[i + 3] = 255;
        return;
    }
    if ia <= 0.0 {
        return;
    }
    let dr = dst[i] as f64 / 255.0;
    let dg = dst[i + 1] as f64 / 255.0;
    let db = dst[i + 2] as f64 / 255.0;
    let da = dst[i + 3] as f64 / 255.0;
    // Opaque destination (the common case: everything is composited over the
    // desktop background): oa == 1, so skip the division by oa.
    if dst[i + 3] == 255 {
        let inv = 1.0 - ia;
        let rr = r * ia + dr * inv;
        let gg = g * ia + dg * inv;
        let bb = b * ia + db * inv;
        dst[i] = round_u8(rr * 255.0);
        dst[i + 1] = round_u8(gg * 255.0);
        dst[i + 2] = round_u8(bb * 255.0);
        dst[i + 3] = 255;
        return;
    }
    let oa = ia + da * (1.0 - ia);
    let rr = if oa > 0.0 { (r * ia + dr * da * (1.0 - ia)) / oa } else { 0.0 };
    let gg = if oa > 0.0 { (g * ia + dg * da * (1.0 - ia)) / oa } else { 0.0 };
    let bb = if oa > 0.0 { (b * ia + db * da * (1.0 - ia)) / oa } else { 0.0 };
    dst[i] = round_u8(rr * 255.0);
    dst[i + 1] = round_u8(gg * 255.0);
    dst[i + 2] = round_u8(bb * 255.0);
    dst[i + 3] = round_u8(oa * 255.0);
}

fn fill_rect(buf: &mut [u8], sw: usize, sh: usize, x: i32, y: i32, w: i32, h: i32, r: f64, g: f64, b: f64, a: f64) {
    let x0 = x.max(0) as usize;
    let y0 = y.max(0) as usize;
    let x1 = ((x + w).max(0) as usize).min(sw);
    let y1 = ((y + h).max(0) as usize).min(sh);
    if x0 >= x1 || y0 >= y1 {
        return;
    }
    if a.clamp(0.0, 1.0) >= 1.0 {
        let pr = round_u8(r * 255.0);
        let pg = round_u8(g * 255.0);
        let pb = round_u8(b * 255.0);
        for yy in y0..y1 {
            let row = &mut buf[yy * sw * 4..(yy + 1) * sw * 4];
            for xx in x0..x1 {
                let i = xx * 4;
                row[i] = pr; row[i + 1] = pg; row[i + 2] = pb; row[i + 3] = 255;
            }
        }
        return;
    }
    for yy in y0..y1 {
        let row_off = yy * sw * 4;
        for xx in x0..x1 {
            blend_px(buf, row_off + xx * 4, r, g, b, a);
        }
    }
}

fn fill_circle(buf: &mut [u8], sw: usize, sh: usize, cx: f64, cy: f64, rad: f64, r: f64, g: f64, b: f64, a: f64) {
    let x0 = (floor_f(cx - rad).max(0.0)) as usize;
    let y0 = (floor_f(cy - rad).max(0.0)) as usize;
    let x1 = ((ceil_f(cx + rad)) as usize).min(sw);
    let y1 = ((ceil_f(cy + rad)) as usize).min(sh);
    for yy in y0..y1 {
        for xx in x0..x1 {
            let dx = xx as f64 + 0.5 - cx;
            let dy = yy as f64 + 0.5 - cy;
            let d = sqrt_f(dx * dx + dy * dy);
            if d <= rad + 0.5 {
                let cov = (rad + 0.5 - d).clamp(0.0, 1.0);
                let i = (yy * sw + xx) * 4;
                blend_px(buf, i, r, g, b, a * cov);
            }
        }
    }
}

fn fill_rounded(buf: &mut [u8], sw: usize, sh: usize, x: i32, y: i32, w: i32, h: i32, rad: f64, r: f64, g: f64, b: f64, a: f64) {
    let x0 = x.max(0) as usize;
    let y0 = y.max(0) as usize;
    let x1 = ((x + w).max(0) as usize).min(sw);
    let y1 = ((y + h).max(0) as usize).min(sh);
    for yy in y0..y1 {
        for xx in x0..x1 {
            let px = xx as f64 + 0.5;
            let py = yy as f64 + 0.5;
            let cx = px.clamp(x as f64 + rad, (x + w) as f64 - rad);
            let cy = py.clamp(y as f64 + rad, (y + h) as f64 - rad);
            let dx = px - cx;
            let dy = py - cy;
            let d = sqrt_f(dx * dx + dy * dy);
            if d <= rad + 0.5 {
                let cov = (rad + 0.5 - d).clamp(0.0, 1.0);
                let i = (yy * sw + xx) * 4;
                blend_px(buf, i, r, g, b, a * cov);
            }
        }
    }
}

/// Composite the desktop scene into `out` (RGBA8, row-major, w*h*4).
/// Returns required byte count (may be > out_len if the buffer was too small).
#[no_mangle]
pub extern "C" fn dw_ws_composite(out: *mut u8, out_len: usize, w: i32, h: i32) -> i32 {
    if w <= 0 || h <= 0 {
        return -1;
    }
    let ww = w as usize;
    let hh = h as usize;
    let need = ww * hh * 4;
    if out.is_null() || out_len < need {
        return need as i32;
    }
    let mut buf = vec![0u8; need];
    // Desktop gradient background (blue-ish): constant per row, so compute the
    // row colour once and replicate it.
    for y in 0..hh {
        let t = y as f64 / hh.max(1) as f64;
        let r = (0.12 + 0.10 * t) * 255.0;
        let g = (0.22 + 0.12 * t) * 255.0;
        let b = (0.42 + 0.16 * t) * 255.0;
        let px = [r as u8, g as u8, b as u8, 255u8];
        let row = &mut buf[y * ww * 4..(y + 1) * ww * 4];
        for x in 0..ww {
            row[x * 4..x * 4 + 4].copy_from_slice(&px);
        }
    }
    let s = match st().lock() {
        Ok(s) => s,
        Err(_) => return -1,
    };
    let mbh = s.menubar_h;
    let tbh = s.titlebar_h;
    let dockh = s.dock_h;
    // Menu bar.
    if mbh > 0 {
        fill_rect(&mut buf, ww, hh, 0, 0, w, mbh, 0.93, 0.93, 0.93, 1.0);
    }
    // Dock (translucent rounded strip).
    if dockh > 0 {
        fill_rounded(&mut buf, ww, hh, 4, h - dockh - 2, w - 8, dockh, 8.0, 0.15, 0.15, 0.18, 0.85);
        let mut ax = 8;
        for a in &s.apps {
            let active = a.active;
            fill_rounded(&mut buf, ww, hh, ax, h - dockh, 44, dockh - 4, 6.0, 0.35, 0.55, 0.9, if active { 1.0 } else { 0.7 });
            // app initial as a light block
            fill_rect(&mut buf, ww, hh, ax + 14, h - dockh + 6, 16, 12, 1.0, 1.0, 1.0, 0.9);
            ax += 52;
        }
    }
    // Windows in z-order.
    let mut order: Vec<&Win> = s.windows.iter().filter(|w| w.visible && !w.minimized).collect();
    order.sort_by_key(|w| (w.level, w.z));
    for win in order {
        let x = win.x;
        let y = win.y + mbh; // frames are below the menu bar in scene space
        let w2 = win.w;
        let h2 = win.h;
        // Drop shadow.
        fill_rect(&mut buf, ww, hh, x + 3, y + 4, w2, h2, 0.0, 0.0, 0.0, 0.25);
        // Content area (below title bar).
        let content_y = y + tbh;
        let content_h = (h2 - tbh).max(0);
        fill_rect(&mut buf, ww, hh, x, content_y, w2, content_h, 1.0, 1.0, 1.0, 1.0);
        // Content pixels (scaled to fit content rect), RGBA over.
        if !win.pixels.is_empty() && win.pix_w > 0 && win.pix_h > 0 {
            for yy in 0..content_h {
                for xx in 0..w2 {
                    let sx = floor_f((xx as f64 + 0.5) / w2 as f64 * win.pix_w as f64) as i32;
                    let sy = floor_f((yy as f64 + 0.5) / content_h.max(1) as f64 * win.pix_h as f64) as i32;
                    let sx = sx.clamp(0, win.pix_w - 1);
                    let sy = sy.clamp(0, win.pix_h - 1);
                    let si = ((sy * win.pix_w + sx) * 4) as usize;
                    if si + 3 < win.pixels.len() {
                        let di = (((content_y + yy) as usize).min(hh - 1) * ww + ((x + xx).max(0) as usize).min(ww - 1)) * 4;
                        let pa = win.pixels[si + 3];
                        if pa == 255 {
                            // opaque content pixel: direct store (same as blend with a=1)
                            buf[di] = win.pixels[si];
                            buf[di + 1] = win.pixels[si + 1];
                            buf[di + 2] = win.pixels[si + 2];
                            buf[di + 3] = 255;
                        } else {
                            let a = pa as f64 / 255.0;
                            let r = win.pixels[si] as f64 / 255.0;
                            let g = win.pixels[si + 1] as f64 / 255.0;
                            let b = win.pixels[si + 2] as f64 / 255.0;
                            blend_px(&mut buf, di, r, g, b, a);
                        }
                    }
                }
            }
        }
        // Title bar (key window: lighter; inactive: gray).
        let key = win.key;
        let (tr, tg, tb) = if key { (0.95, 0.95, 0.96) } else { (0.86, 0.86, 0.88) };
        fill_rect(&mut buf, ww, hh, x, y, w2, tbh, tr, tg, tb, 1.0);
        // traffic lights
        let d = 12.0;
        let cy = y as f64 + (tbh as f64 - d) / 2.0;
        let cols = [(1.0, 0.373, 0.341), (0.996, 0.737, 0.180), (0.157, 0.784, 0.251)];
        for (i, c) in cols.iter().enumerate() {
            let cx = x as f64 + 10.0 + i as f64 * (d + 6.0) + d / 2.0;
            fill_circle(&mut buf, ww, hh, cx, cy + d / 2.0, d / 2.0, c.0, c.1, c.2, 1.0);
        }
        // Title text (drawn as a small dark bar/segment pattern: deterministic
        // glyph blocks so headless tests can detect the title region).
        let tlen = win.title.chars().count() as i32;
        let tw = (tlen * 7).min(w2 - 80).max(0);
        if tw > 0 {
            fill_rect(&mut buf, ww, hh, x + (w2 - tw) / 2, y + tbh / 2 - 4, tw, 8, 0.25, 0.25, 0.28, 0.9);
        }
        // Border.
        fill_rect(&mut buf, ww, hh, x, y, w2, 1, 0.0, 0.0, 0.0, 0.35);
        fill_rect(&mut buf, ww, hh, x, y + h2 - 1, w2, 1, 0.0, 0.0, 0.0, 0.35);
        fill_rect(&mut buf, ww, hh, x, y, 1, h2, 0.0, 0.0, 0.0, 0.35);
        fill_rect(&mut buf, ww, hh, x + w2 - 1, y, 1, h2, 0.0, 0.0, 0.0, 0.35);
        if key {
            // focus ring (blue, 2px)
            fill_rect(&mut buf, ww, hh, x, y, w2, 2, 0.2, 0.5, 1.0, 0.9);
            fill_rect(&mut buf, ww, hh, x, y + h2 - 2, w2, 2, 0.2, 0.5, 1.0, 0.9);
        }
    }
    // Menu bar text blocks + app name block.
    {
        let mut mx = 54;
        let items = &s.menus;
        if !items.is_empty() {
            let total: i32 = items.iter().map(|m| if m.separator { 12 } else { m.title.chars().count() as i32 * 7 + 16 }).sum();
            let start = ((w - total) / 2).max(60);
            mx = start;
        }
        for m in &s.menus {
            if m.separator {
                fill_rect(&mut buf, ww, hh, mx, 5, 1, mbh - 10, 0.6, 0.6, 0.6, 1.0);
                mx += 12;
            } else {
                let mw = m.title.chars().count() as i32 * 7 + 16;
                fill_rect(&mut buf, ww, hh, mx + 6, mbh / 2 - 4, (mw - 12).max(1), 8, 0.15, 0.15, 0.18, if m.enabled { 0.9 } else { 0.35 });
                mx += mw;
            }
        }
        // App name block at left.
        let an = s.menu_app.chars().count() as i32;
        fill_rect(&mut buf, ww, hh, 10, mbh / 2 - 4, (an * 7).max(12), 8, 0.1, 0.1, 0.12, 0.95);
    }
    // Tray (status item) buttons at the right end of the menu bar.
    {
        let mut sx = w - 8;
        for it in &s.status_items {
            if !it.visible { continue; }
            let sw = it.length.max(16);
            sx -= sw;
            let (br, bg, bb) = if it.menu_open { (0.72, 0.76, 0.86) } else { (0.86, 0.86, 0.88) };
            fill_rounded(&mut buf, ww, hh, sx, 2, sw, (mbh - 4).max(8), 4.0, br, bg, bb, 1.0);
            let tl = it.title.chars().count() as i32;
            if tl > 0 {
                let tw = (tl * 7).min(sw - 6).max(1);
                fill_rect(&mut buf, ww, hh, sx + (sw - tw) / 2, mbh / 2 - 4, tw, 8, 0.12, 0.12, 0.15, 0.95);
            } else {
                fill_rect(&mut buf, ww, hh, sx + sw / 2 - 5, mbh / 2 - 5, 10, 10, 0.15, 0.15, 0.18, 0.9);
            }
            sx -= 6;
        }
    }
    // Active open/save dialog (centered sheet-like panel).
    if let Some(dlg) = s.dialogs.iter().rev().find(|d| d.active) {
        let dw = (w * 2 / 3).min(420).max(200);
        let dh = (h / 3).min(180).max(96);
        let dx = (w - dw) / 2;
        let dy = (h - dh) / 2;
        fill_rect(&mut buf, ww, hh, dx + 4, dy + 6, dw, dh, 0.0, 0.0, 0.0, 0.3);
        fill_rounded(&mut buf, ww, hh, dx, dy, dw, dh, 10.0, 0.97, 0.97, 0.98, 1.0);
        fill_rect(&mut buf, ww, hh, dx, dy, dw, 28, 0.90, 0.90, 0.92, 1.0);
        let tl = dlg.title.chars().count() as i32;
        if tl > 0 {
            fill_rect(&mut buf, ww, hh, dx + 12, dy + 10, (tl * 7).min(dw - 24), 8, 0.15, 0.15, 0.2, 0.95);
        }
        // File-name field.
        fill_rounded(&mut buf, ww, hh, dx + 12, dy + dh - 46, dw - 24, 22, 4.0, 1.0, 1.0, 1.0, 1.0);
        let nl = dlg.name.chars().count() as i32;
        if nl > 0 {
            fill_rect(&mut buf, ww, hh, dx + 18, dy + dh - 39, (nl * 7).min(dw - 48), 8, 0.15, 0.15, 0.2, 0.9);
        }
        // OK (blue) and Cancel buttons.
        fill_rounded(&mut buf, ww, hh, dx + dw - 76, dy + dh - 20, 28, 12, 3.0, 0.2, 0.45, 0.95, 1.0);
        fill_rounded(&mut buf, ww, hh, dx + dw - 40, dy + dh - 20, 28, 12, 3.0, 0.8, 0.8, 0.82, 1.0);
    }
    // Cursor arrow (small white triangle-ish block).
    {
        let cx = s.cursor.0;
        let cy = s.cursor.1;
        fill_rect(&mut buf, ww, hh, cx, cy, 2, 12, 1.0, 1.0, 1.0, 1.0);
        fill_rect(&mut buf, ww, hh, cx, cy, 8, 2, 1.0, 1.0, 1.0, 1.0);
        fill_rect(&mut buf, ww, hh, cx + 1, cy + 2, 5, 4, 0.0, 0.0, 0.0, 0.6);
    }
    drop(s);
    unsafe {
        let dst = core::slice::from_raw_parts_mut(out, need);
        dst.copy_from_slice(&buf);
    }
    need as i32
}

/// Convenience pixel probe of the composited scene without allocating the
/// caller's buffer: renders to a scratch scene and returns RGBA at (x,y).
#[no_mangle]
pub extern "C" fn dw_ws_scene_pixel(w: i32, h: i32, x: i32, y: i32, out: *mut u8) -> i32 {
    if w <= 0 || h <= 0 || x < 0 || y < 0 || x >= w || y >= h {
        return -1;
    }
    let need = (w as usize) * (h as usize) * 4;
    let mut buf = vec![0u8; need];
    let r = dw_ws_composite(buf.as_mut_ptr(), need, w, h);
    if r != need as i32 {
        return -1;
    }
    if !out.is_null() {
        unsafe {
            let i = ((y as usize) * (w as usize) + (x as usize)) * 4;
            *out.add(0) = buf[i];
            *out.add(1) = buf[i + 1];
            *out.add(2) = buf[i + 2];
            *out.add(3) = buf[i + 3];
        }
    }
    0
}

#[no_mangle]
pub extern "C" fn dw_ws_menu_bar_height() -> i32 {
    st().lock().map(|s| s.menubar_h).unwrap_or(24)
}
#[no_mangle]
pub extern "C" fn dw_ws_title_bar_height() -> i32 {
    st().lock().map(|s| s.titlebar_h).unwrap_or(28)
}
#[no_mangle]
pub extern "C" fn dw_ws_dock_height() -> i32 {
    st().lock().map(|s| s.dock_h).unwrap_or(28)
}

// ---- open/save dialogs (NSOpenPanel / NSSavePanel controllers) ----
//
// The window server owns the modal dialog state so scripts / tests can drive
// it (dw_ws_dialog_pick / dw_ws_dialog_cancel) while the app sits in
// runModal().  A dialog is created with its kind (0 = open, 1 = save), title
// and starting directory / name; pick commits a selection and returns 1,
// cancel returns 0.

#[no_mangle]
pub unsafe extern "C" fn dw_ws_dialog_create(kind: i32, title: *const u8, dir: *const u8, name: *const u8, multi: i32, allows_dirs: i32, allows_files: i32) -> u32 {
    if let Ok(mut s) = st().lock() {
        let id = s.next_dialog_id;
        s.next_dialog_id += 1;
        let mut selected = Vec::new();
        let nm = cstr(name);
        let dr = cstr(dir);
        if !nm.is_empty() && kind == 1 {
            selected.push(join_path(&dr, &nm));
        }
        let mut dlg = Dialog {
            id,
            kind,
            title: cstr(title),
            message: String::new(),
            dir: dr,
            name: nm,
            selected,
            multi: multi != 0,
            allows_dirs: allows_dirs != 0,
            allows_files: allows_files != 0,
            response: 0,
            active: true,
        };
        // Apply a scripted response for this dialog kind, when present.
        if let Some(pos) = s.dialog_scripts.iter().position(|(k, _, _)| *k == kind) {
            let (_, action, path) = s.dialog_scripts.remove(pos);
            match action {
                0 => {
                    dlg.response = 0;
                    dlg.active = false;
                }
                1 => {
                    let mut picks: Vec<String> = path.split('\n').filter(|x| !x.is_empty()).map(|x| x.to_string()).collect();
                    if picks.is_empty() {
                        if dlg.kind == 1 {
                            let n: String = if dlg.name.is_empty() { "Untitled".to_string() } else { dlg.name.clone() };
                            picks.push(join_path(&dlg.dir, &n));
                        } else {
                            picks = dlg.selected.clone();
                            if picks.is_empty() && !dlg.name.is_empty() {
                                picks.push(join_path(&dlg.dir, &dlg.name));
                            }
                        }
                    }
                    if !dlg.multi { picks.truncate(1); }
                    if !picks.is_empty() {
                        dlg.selected = picks;
                        if dlg.kind == 1 {
                            if let Some(first) = dlg.selected.first().cloned() {
                                if let Some(p) = first.rfind('/') {
                                    dlg.dir = first[..p].to_string();
                                    dlg.name = first[p + 1..].to_string();
                                } else {
                                    dlg.name = first;
                                }
                            }
                        }
                        dlg.response = 1;
                    }
                    dlg.active = false;
                }
                _ => {
                    // default accept: open panels without a selection pick
                    // the current name field when set.
                    if dlg.kind == 0 && dlg.selected.is_empty() && !dlg.name.is_empty() {
                        dlg.selected.push(join_path(&dlg.dir, &dlg.name));
                    }
                    dlg.response = 1;
                    dlg.active = false;
                }
            }
        }
        s.dialogs.push(dlg);
        return id;
    }
    0
}

fn join_path(dir: &str, name: &str) -> String {
    if name.starts_with('/') || dir.is_empty() {
        return name.to_string();
    }
    if dir.ends_with('/') {
        format!("{}{}", dir, name)
    } else {
        format!("{}/{}", dir, name)
    }
}

#[no_mangle]
pub unsafe extern "C" fn dw_ws_dialog_update(id: u32, title: *const u8, dir: *const u8, name: *const u8) -> i32 {
    if let Ok(mut s) = st().lock() {
        if let Some(d) = s.dialogs.iter_mut().find(|d| d.id == id) {
            if !title.is_null() { d.title = cstr(title); }
            if !dir.is_null() { d.dir = cstr(dir); }
            if !name.is_null() { d.name = cstr(name); }
            return 0;
        }
    }
    -1
}

#[no_mangle]
pub extern "C" fn dw_ws_dialog_count() -> i32 {
    st().lock().map(|s| s.dialogs.iter().filter(|d| d.active).count() as i32).unwrap_or(0)
}

/// Scripted "user picks a path" on dialog `id`.  `path` may be empty to accept
/// the current name field (save panels) or the first selected item; `path` can
/// contain multiple newline-separated paths for multi-select open panels.
/// Returns 1 when the dialog accepted the pick (response = 1).
#[no_mangle]
pub unsafe extern "C" fn dw_ws_dialog_pick(id: u32, path: *const u8) -> i32 {
    if let Ok(mut s) = st().lock() {
        if let Some(d) = s.dialogs.iter_mut().find(|d| d.id == id) {
            let p = cstr(path);
            let mut picks: Vec<String> = p.split('\n').filter(|x| !x.is_empty()).map(|x| x.to_string()).collect();
            if picks.is_empty() {
                if d.kind == 1 {
                    let n: String = if d.name.is_empty() { "Untitled".to_string() } else { d.name.clone() };
                    picks.push(join_path(&d.dir, &n));
                } else {
                    picks = d.selected.clone();
                }
            }
            if !d.multi { picks.truncate(1); }
            if !picks.is_empty() {
                d.selected = picks;
                if d.kind == 1 {
                    if let Some(first) = d.selected.first().cloned() {
                        if let Some(pos) = first.rfind('/') {
                            d.dir = first[..pos].to_string();
                            d.name = first[pos + 1..].to_string();
                        } else {
                            d.name = first;
                        }
                    }
                }
                d.response = 1;
                d.active = false;
                return 1;
            }
        }
    }
    0
}

#[no_mangle]
pub extern "C" fn dw_ws_dialog_cancel(id: u32) -> i32 {
    if let Ok(mut s) = st().lock() {
        if let Some(d) = s.dialogs.iter_mut().find(|d| d.id == id) {
            d.response = 0;
            d.active = false;
            return 0;
        }
    }
    -1
}

/// Queue a scripted response for the next dialog of `kind`: action 0 =
/// cancel, 1 = pick `path` (newline separated for multi-select open), 2 =
/// default accept.
#[no_mangle]
pub unsafe extern "C" fn dw_ws_dialog_script(kind: i32, action: i32, path: *const u8) -> i32 {
    if let Ok(mut s) = st().lock() {
        s.dialog_scripts.push((kind, action, cstr(path)));
        return 0;
    }
    -1
}

/// Id of the active (unanswered) dialog, or 0.
#[no_mangle]
pub extern "C" fn dw_ws_dialog_pending() -> u32 {
    st().lock().map(|s| s.dialogs.iter().rev().find(|d| d.active).map(|d| d.id).unwrap_or(0)).unwrap_or(0)
}

/// Result of the last finished dialog of `kind` (0 open / 1 save).
/// out = [response]; returns the number of selected paths; the paths are
/// fetched with dw_ws_dialog_result_path(i, buf, cap).
#[no_mangle]
pub unsafe extern "C" fn dw_ws_dialog_result(kind: i32, out_paths: *mut u8, paths_cap: usize, out_count: *mut i32) -> i32 {
    if let Ok(mut s) = st().lock() {
        if let Some(d) = s.dialogs.iter().rev().find(|d| d.kind == kind) {
            let joined = d.selected.join("\n");
            if !out_paths.is_null() {
                let n = joined.len().min(paths_cap);
                core::ptr::copy_nonoverlapping(joined.as_ptr(), out_paths, n);
                if n < paths_cap { *out_paths.add(n) = 0; }
            }
            if !out_count.is_null() { *out_count = d.selected.len() as i32; }
            return d.response;
        }
    }
    if !out_count.is_null() { *out_count = 0; }
    0
}

// ---- status bar / tray items (NSStatusItem) ----

/// Register (or update) a status item.  `id == 0` creates a new one and
/// returns its id.  `menu_items` is handled via dw_ws_status_set_menu.
#[no_mangle]
pub unsafe extern "C" fn dw_ws_status_register(title: *const u8, length: i32, visible: i32) -> u32 {
    if let Ok(mut s) = st().lock() {
        let id = s.next_status_id;
        s.next_status_id += 1;
        s.status_items.push(StatusItem {
            id,
            title: cstr(title),
            length,
            visible: visible != 0,
            menu_items: Vec::new(),
            menu_open: false,
            clicked: false,
        });
        return id;
    }
    0
}

#[no_mangle]
pub unsafe extern "C" fn dw_ws_status_update(id: u32, title: *const u8, length: i32, visible: i32) -> i32 {
    if let Ok(mut s) = st().lock() {
        if let Some(it) = s.status_items.iter_mut().find(|x| x.id == id) {
            if !title.is_null() { it.title = cstr(title); }
            if length >= 0 { it.length = length; }
            it.visible = visible != 0;
            return 0;
        }
    }
    -1
}

#[no_mangle]
pub extern "C" fn dw_ws_status_remove(id: u32) -> i32 {
    if let Ok(mut s) = st().lock() {
        let before = s.status_items.len();
        s.status_items.retain(|x| x.id != id);
        return if s.status_items.len() != before { 0 } else { -1 };
    }
    -1
}

#[no_mangle]
pub extern "C" fn dw_ws_status_count() -> i32 {
    st().lock().map(|s| s.status_items.iter().filter(|x| x.visible).count() as i32).unwrap_or(0)
}

#[no_mangle]
pub unsafe extern "C" fn dw_ws_status_text(id: u32, buf: *mut u8, cap: usize) -> i32 {
    if let Ok(s) = st().lock() {
        if let Some(it) = s.status_items.iter().find(|x| x.id == id) {
            return copy_out(buf, cap, it.title.as_bytes());
        }
    }
    -1
}

#[no_mangle]
pub unsafe extern "C" fn dw_ws_status_clear_menu(id: u32) -> i32 {
    if let Ok(mut s) = st().lock() {
        if let Some(it) = s.status_items.iter_mut().find(|x| x.id == id) {
            it.menu_items.clear();
            return 0;
        }
    }
    -1
}

#[no_mangle]
pub unsafe extern "C" fn dw_ws_status_add_menu(id: u32, title: *const u8, action: *const u8, key: *const u8, flags: i32) -> i32 {
    if let Ok(mut s) = st().lock() {
        if let Some(it) = s.status_items.iter_mut().find(|x| x.id == id) {
            let sep = flags & 1 != 0;
            it.menu_items.push(MenuItem {
                title: if sep { String::new() } else { cstr(title) },
                action: cstr(action),
                key: cstr(key),
                enabled: flags & 2 == 0,
                separator: sep,
                checked: flags & 4 != 0,
                submenu: None,
            });
            return (it.menu_items.len() - 1) as i32;
        }
    }
    -1
}

/// The tray button was clicked: opens the item's menu (if any) and returns
/// 1.  When the item has no menu, marks `clicked` so the app can dispatch its
/// action.
#[no_mangle]
pub extern "C" fn dw_ws_status_click(id: u32) -> i32 {
    if let Ok(mut s) = st().lock() {
        if let Some(it) = s.status_items.iter_mut().find(|x| x.id == id) {
            it.clicked = true;
            if !it.menu_items.is_empty() { it.menu_open = true; }
            return 1;
        }
    }
    0
}

#[no_mangle]
pub extern "C" fn dw_ws_status_menu_open(id: u32) -> i32 {
    st().lock().map(|s| s.status_items.iter().find(|x| x.id == id).map(|x| if x.menu_open { 1 } else { 0 }).unwrap_or(-1)).unwrap_or(-1)
}

/// Simulate selecting tray menu item `idx` of status item `id`.  Returns 1
/// when the item is enabled and not a separator; closes the menu either way.
#[no_mangle]
pub extern "C" fn dw_ws_status_menu_select(id: u32, idx: i32) -> i32 {
    if let Ok(mut s) = st().lock() {
        if let Some(it) = s.status_items.iter_mut().find(|x| x.id == id) {
            it.menu_open = false;
            if idx < 0 || idx as usize >= it.menu_items.len() { return 0; }
            let m = &mut it.menu_items[idx as usize];
            if m.separator || !m.enabled { return 0; }
            if !m.action.is_empty() && m.key.is_empty() { m.checked = !m.checked; }
            return 1;
        }
    }
    0
}

/// Compose the tray: returns the screen-x of the status item's button (tray
/// buttons sit at the right end of the menu bar; the first item is the app
/// name block, the rest are status items).  out = [x, y, w, h, title_len].
#[no_mangle]
pub unsafe extern "C" fn dw_ws_status_rect(screen_w: i32, id: u32, out: *mut i64) -> i32 {
    if out.is_null() { return -1; }
    let s = match st().lock() { Ok(s) => s, Err(_) => return -1 };
    let mut x = screen_w - 8;
    for it in s.status_items.iter().filter(|x| x.visible) {
        let w = it.length.max(16);
        x -= w;
        if it.id == id {
            *out.add(0) = x as i64;
            *out.add(1) = (s.menubar_h / 2 - 8) as i64;
            *out.add(2) = w as i64;
            *out.add(3) = 16;
            *out.add(4) = it.title.chars().count() as i64;
            *out.add(5) = if it.menu_open { 1 } else { 0 };
            return 0;
        }
        x -= 6;
    }
    -1
}

/// Find the visible status item under a menu-bar click at screen x; returns
/// its id or 0.
#[no_mangle]
pub extern "C" fn dw_ws_status_hit(screen_w: i32, x: i32) -> u32 {
    let s = match st().lock() { Ok(s) => s, Err(_) => return 0 };
    let mut cx = screen_w - 8;
    for it in s.status_items.iter().filter(|x| x.visible) {
        let w = it.length.max(16);
        cx -= w;
        if x >= cx && x < cx + w { return it.id; }
        cx -= 6;
    }
    0
}

pub fn symbol_table() -> Vec<(&'static str, usize)> {
    vec![
        ("dw_ws_reset", dw_ws_reset as *const () as usize),
        ("dw_ws_display_add", dw_ws_display_add as *const () as usize),
        ("dw_ws_display_count", dw_ws_display_count as *const () as usize),
        ("dw_ws_display_info", dw_ws_display_info as *const () as usize),
        ("dw_ws_display_set_origin", dw_ws_display_set_origin as *const () as usize),
        ("dw_ws_display_bounds", dw_ws_display_bounds as *const () as usize),
        ("dw_ws_display_text", dw_ws_display_text as *const () as usize),
        ("dw_ws_register_app", dw_ws_register_app as *const () as usize),
        ("dw_ws_app_count", dw_ws_app_count as *const () as usize),
        ("dw_ws_app_info", dw_ws_app_info as *const () as usize),
        ("dw_ws_app_text", dw_ws_app_text as *const () as usize),
        ("dw_ws_app_activate", dw_ws_app_activate as *const () as usize),
        ("dw_ws_app_hide", dw_ws_app_hide as *const () as usize),
        ("dw_ws_app_terminate", dw_ws_app_terminate as *const () as usize),
        ("dw_ws_active_pid", dw_ws_active_pid as *const () as usize),
        ("dw_ws_window_create", dw_ws_window_create as *const () as usize),
        ("dw_ws_window_update", dw_ws_window_update as *const () as usize),
        ("dw_ws_window_set_visible", dw_ws_window_set_visible as *const () as usize),
        ("dw_ws_window_focus", dw_ws_window_focus as *const () as usize),
        ("dw_ws_window_set_key", dw_ws_window_set_key as *const () as usize),
        ("dw_ws_window_set_main", dw_ws_window_set_main as *const () as usize),
        ("dw_ws_window_minimize", dw_ws_window_minimize as *const () as usize),
        ("dw_ws_window_zoom", dw_ws_window_zoom as *const () as usize),
        ("dw_ws_window_fullscreen", dw_ws_window_fullscreen as *const () as usize),
        ("dw_ws_window_close", dw_ws_window_close as *const () as usize),
        ("dw_ws_window_set_pixels", dw_ws_window_set_pixels as *const () as usize),
        ("dw_ws_window_count", dw_ws_window_count as *const () as usize),
        ("dw_ws_window_info", dw_ws_window_info as *const () as usize),
        ("dw_ws_window_title", dw_ws_window_title as *const () as usize),
        ("dw_ws_window_set_accept_drop", dw_ws_window_set_accept_drop as *const () as usize),
        ("dw_ws_window_at", dw_ws_window_at as *const () as usize),
        ("dw_ws_dock_hit", dw_ws_dock_hit as *const () as usize),
        ("dw_ws_menu_clear", dw_ws_menu_clear as *const () as usize),
        ("dw_ws_menu_add", dw_ws_menu_add as *const () as usize),
        ("dw_ws_menu_count", dw_ws_menu_count as *const () as usize),
        ("dw_ws_menu_item_flags", dw_ws_menu_item_flags as *const () as usize),
        ("dw_ws_menu_item_text", dw_ws_menu_item_text as *const () as usize),
        ("dw_ws_menu_app_name", dw_ws_menu_app_name as *const () as usize),
        ("dw_ws_menu_select", dw_ws_menu_select as *const () as usize),
        ("dw_ws_clipboard_clear", dw_ws_clipboard_clear as *const () as usize),
        ("dw_ws_clipboard_set", dw_ws_clipboard_set as *const () as usize),
        ("dw_ws_clipboard_get", dw_ws_clipboard_get as *const () as usize),
        ("dw_ws_clipboard_has", dw_ws_clipboard_has as *const () as usize),
        ("dw_ws_clipboard_types", dw_ws_clipboard_types as *const () as usize),
        ("dw_ws_clipboard_type_at", dw_ws_clipboard_type_at as *const () as usize),
        ("dw_ws_clipboard_change_count", dw_ws_clipboard_change_count as *const () as usize),
        ("dw_ws_cursor_set", dw_ws_cursor_set as *const () as usize),
        ("dw_ws_cursor_get", dw_ws_cursor_get as *const () as usize),
        ("dw_ws_cursor_kind", dw_ws_cursor_kind as *const () as usize),
        ("dw_ws_drag_begin", dw_ws_drag_begin as *const () as usize),
        ("dw_ws_drag_drop", dw_ws_drag_drop as *const () as usize),
        ("dw_ws_drag_kind", dw_ws_drag_kind as *const () as usize),
        ("dw_ws_drag_data", dw_ws_drag_data as *const () as usize),
        ("dw_ws_drag_target", dw_ws_drag_target as *const () as usize),
        ("dw_ws_input", dw_ws_input as *const () as usize),
        ("dw_ws_ime_set_marked", dw_ws_ime_set_marked as *const () as usize),
        ("dw_ws_ime_commit", dw_ws_ime_commit as *const () as usize),
        ("dw_ws_ime_text", dw_ws_ime_text as *const () as usize),
        ("dw_ws_ime_committed_count", dw_ws_ime_committed_count as *const () as usize),
        ("dw_ws_hotkey_register", dw_ws_hotkey_register as *const () as usize),
        ("dw_ws_hotkey_unregister", dw_ws_hotkey_unregister as *const () as usize),
        ("dw_ws_hotkey_fire", dw_ws_hotkey_fire as *const () as usize),
        ("dw_ws_hotkey_count", dw_ws_hotkey_count as *const () as usize),
        ("dw_ws_hotkey_info", dw_ws_hotkey_info as *const () as usize),
        ("dw_ws_event_count", dw_ws_event_count as *const () as usize),
        ("dw_ws_event_pop", dw_ws_event_pop as *const () as usize),
        ("dw_ws_composite", dw_ws_composite as *const () as usize),
        ("dw_ws_scene_pixel", dw_ws_scene_pixel as *const () as usize),
        ("dw_ws_menu_bar_height", dw_ws_menu_bar_height as *const () as usize),
        ("dw_ws_title_bar_height", dw_ws_title_bar_height as *const () as usize),
        ("dw_ws_dock_height", dw_ws_dock_height as *const () as usize),
        ("dw_ws_dialog_create", dw_ws_dialog_create as *const () as usize),
        ("dw_ws_dialog_update", dw_ws_dialog_update as *const () as usize),
        ("dw_ws_dialog_count", dw_ws_dialog_count as *const () as usize),
        ("dw_ws_dialog_pick", dw_ws_dialog_pick as *const () as usize),
        ("dw_ws_dialog_cancel", dw_ws_dialog_cancel as *const () as usize),
        ("dw_ws_dialog_result", dw_ws_dialog_result as *const () as usize),
        ("dw_ws_dialog_script", dw_ws_dialog_script as *const () as usize),
        ("dw_ws_dialog_pending", dw_ws_dialog_pending as *const () as usize),
        ("dw_ws_status_register", dw_ws_status_register as *const () as usize),
        ("dw_ws_status_update", dw_ws_status_update as *const () as usize),
        ("dw_ws_status_remove", dw_ws_status_remove as *const () as usize),
        ("dw_ws_status_count", dw_ws_status_count as *const () as usize),
        ("dw_ws_status_text", dw_ws_status_text as *const () as usize),
        ("dw_ws_status_clear_menu", dw_ws_status_clear_menu as *const () as usize),
        ("dw_ws_status_add_menu", dw_ws_status_add_menu as *const () as usize),
        ("dw_ws_status_click", dw_ws_status_click as *const () as usize),
        ("dw_ws_status_menu_open", dw_ws_status_menu_open as *const () as usize),
        ("dw_ws_status_menu_select", dw_ws_status_menu_select as *const () as usize),
        ("dw_ws_status_rect", dw_ws_status_rect as *const () as usize),
        ("dw_ws_status_hit", dw_ws_status_hit as *const () as usize),
    ]
}


// ---- soft-float Rust -> SSE guest ABI shims for f64 parameters ------------
// x86_64-unknown-none Rust passes f64 in integer regs; guest Mach-O code uses
// SSE (xmm0/xmm1).  Shims convert and call the _impl functions.
core::arch::global_asm!(
    ".text",
    ".globl dw_ws_display_add",
    "dw_ws_display_add:",
    // rdi=w, rsi=h, xmm0=scale, rdx=name  ->  rdi=w, rsi=h, rdx=scale, rcx=name
    "mov rcx, rdx",
    "movq rdx, xmm0",
    "sub rsp, 8",
    "call dw_ws_display_add_impl",
    "add rsp, 8",
    "ret",
    ".globl dw_ws_input",
    "dw_ws_input:",
    // rdi=kind, xmm0=gx, xmm1=gy, rsi=code, rdx=flags, rcx=ch
    // -> rdi=kind, rsi=gx, rdx=gy, rcx=code, r8=flags, r9=ch
    "mov r9, rcx",
    "mov r8, rdx",
    "mov rcx, rsi",
    "movq rdx, xmm1",
    "movq rsi, xmm0",
    "sub rsp, 8",
    "call dw_ws_input_impl",
    "add rsp, 8",
    "ret",
);
extern "C" {
    pub fn dw_ws_display_add();
    pub fn dw_ws_input();
}
