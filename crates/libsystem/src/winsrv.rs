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

use std::sync::Mutex;
use std::sync::OnceLock;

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
    pub windows: Vec<Win>,
    pub apps: Vec<App>,
    pub menu_app: String,
    pub menus: Vec<MenuItem>,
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

fn st() -> &'static Mutex<State> {
    static S: OnceLock<Mutex<State>> = OnceLock::new();
    S.get_or_init(|| {
        Mutex::new(State {
            displays: vec![(1024, 768, 1.0, "Built-in Display".into())],
            windows: Vec::new(),
            apps: Vec::new(),
            menu_app: "App".into(),
            menus: Vec::new(),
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
        })
    })
}

unsafe fn cstr(p: *const u8) -> String {
    if p.is_null() {
        return String::new();
    }
    let mut n = 0usize;
    while *p.add(n) != 0 && n < 4096 {
        n += 1;
    }
    String::from_utf8_lossy(std::slice::from_raw_parts(p, n)).into_owned()
}

unsafe fn copy_out(buf: *mut u8, cap: usize, data: &[u8]) -> i32 {
    if buf.is_null() || cap == 0 {
        return data.len() as i32;
    }
    let n = data.len().min(cap);
    std::ptr::copy_nonoverlapping(data.as_ptr(), buf, n);
    n as i32
}

// ---- displays ----

#[no_mangle]
pub extern "C" fn dw_ws_reset() {
    if let Ok(mut s) = st().lock() {
        s.displays = vec![(1024, 768, 1.0, "Built-in Display".into())];
        s.windows.clear();
        s.apps.clear();
        s.menus.clear();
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
pub unsafe extern "C" fn dw_ws_display_add(w: i32, h: i32, scale: f64, name: *const u8) -> i32 {
    if let Ok(mut s) = st().lock() {
        s.displays.push((w, h, scale, cstr(name)));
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
        if std::env::var_os("DW_WS_TRACE").is_some() {
            eprintln!("WINDOW_CREATE id={} title={:?} {}x{} style={:#x}", id, title_s, w.max(1), h.max(1), style);
        }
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
                if std::env::var_os("DW_WS_TRACE").is_some() && ts != win.title {
                    eprintln!("WINDOW_TITLE id={} title={:?}", id, ts);
                }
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
            win.pixels = std::slice::from_raw_parts(rgba, n).to_vec();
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
            std::slice::from_raw_parts(data, len).to_vec()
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
            std::slice::from_raw_parts(data, len).to_vec()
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
pub extern "C" fn dw_ws_input(kind: i32, gx: f64, gy: f64, code: i32, flags: i32, ch: u32) -> i64 {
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
        dst[i] = (r * 255.0).round().clamp(0.0, 255.0) as u8;
        dst[i + 1] = (g * 255.0).round().clamp(0.0, 255.0) as u8;
        dst[i + 2] = (b * 255.0).round().clamp(0.0, 255.0) as u8;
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
        dst[i] = (rr * 255.0).round().clamp(0.0, 255.0) as u8;
        dst[i + 1] = (gg * 255.0).round().clamp(0.0, 255.0) as u8;
        dst[i + 2] = (bb * 255.0).round().clamp(0.0, 255.0) as u8;
        dst[i + 3] = 255;
        return;
    }
    let oa = ia + da * (1.0 - ia);
    let rr = if oa > 0.0 { (r * ia + dr * da * (1.0 - ia)) / oa } else { 0.0 };
    let gg = if oa > 0.0 { (g * ia + dg * da * (1.0 - ia)) / oa } else { 0.0 };
    let bb = if oa > 0.0 { (b * ia + db * da * (1.0 - ia)) / oa } else { 0.0 };
    dst[i] = (rr * 255.0).round().clamp(0.0, 255.0) as u8;
    dst[i + 1] = (gg * 255.0).round().clamp(0.0, 255.0) as u8;
    dst[i + 2] = (bb * 255.0).round().clamp(0.0, 255.0) as u8;
    dst[i + 3] = (oa * 255.0).round().clamp(0.0, 255.0) as u8;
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
        let pr = (r * 255.0).round().clamp(0.0, 255.0) as u8;
        let pg = (g * 255.0).round().clamp(0.0, 255.0) as u8;
        let pb = (b * 255.0).round().clamp(0.0, 255.0) as u8;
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
    let x0 = ((cx - rad).floor().max(0.0)) as usize;
    let y0 = ((cy - rad).floor().max(0.0)) as usize;
    let x1 = (((cx + rad).ceil()) as usize).min(sw);
    let y1 = (((cy + rad).ceil()) as usize).min(sh);
    for yy in y0..y1 {
        for xx in x0..x1 {
            let dx = xx as f64 + 0.5 - cx;
            let dy = yy as f64 + 0.5 - cy;
            let d = (dx * dx + dy * dy).sqrt();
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
            let d = (dx * dx + dy * dy).sqrt();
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
                    let sx = ((xx as f64 + 0.5) / w2 as f64 * win.pix_w as f64).floor() as i32;
                    let sy = ((yy as f64 + 0.5) / content_h.max(1) as f64 * win.pix_h as f64).floor() as i32;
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

pub fn symbol_table() -> Vec<(&'static str, usize)> {
    vec![
        ("dw_ws_reset", dw_ws_reset as *const () as usize),
        ("dw_ws_display_add", dw_ws_display_add as *const () as usize),
        ("dw_ws_display_count", dw_ws_display_count as *const () as usize),
        ("dw_ws_display_info", dw_ws_display_info as *const () as usize),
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
        ("dw_ws_event_count", dw_ws_event_count as *const () as usize),
        ("dw_ws_event_pop", dw_ws_event_pop as *const () as usize),
        ("dw_ws_composite", dw_ws_composite as *const () as usize),
        ("dw_ws_scene_pixel", dw_ws_scene_pixel as *const () as usize),
        ("dw_ws_menu_bar_height", dw_ws_menu_bar_height as *const () as usize),
        ("dw_ws_title_bar_height", dw_ws_title_bar_height as *const () as usize),
        ("dw_ws_dock_height", dw_ws_dock_height as *const () as usize),
    ]
}
