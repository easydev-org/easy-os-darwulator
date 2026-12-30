//! FreeType-backed glyph rasterization (runtime dlopen of the host
//! `libfreetype.so.6`).  Used by CoreText shims so SwiftUI text matches Apple
//! CoreText: no-hinting grayscale AA with subpixel positioning, variable-font
//! optical-size (opsz) axis and CoreText-like gamma.
//!
//! When libfreetype is not present (e.g. inside easyos) every entry point
//! returns `None`/`false` and the caller falls back to the built-in analytic
//! outline rasterizer.

#![allow(non_snake_case, dead_code)]

use core::ffi::{c_char, c_int, c_long, c_void};
use std::collections::HashMap;
use std::sync::{Mutex, OnceLock};

const RTLD_NOW: c_int = 2;
#[inline] unsafe fn dlopen(filename: *const c_char, flags: c_int) -> *mut c_void { darwulator_hostsys::host().dlopen_host(filename, flags) }
#[inline] unsafe fn dlsym(handle: *mut c_void, symbol: *const c_char) -> *mut c_void { darwulator_hostsys::host().dlsym_host(handle, symbol) }

#[repr(C)] #[derive(Clone, Copy)]
struct FT_Generic { data: *mut c_void, finalizer: *mut c_void }
#[repr(C)] #[derive(Clone, Copy)]
struct FT_BBox { xMin: c_long, yMin: c_long, xMax: c_long, yMax: c_long }
#[repr(C)] #[derive(Clone, Copy)]
struct FT_Glyph_Metrics {
    width: c_long, height: c_long, horiBearingX: c_long, horiBearingY: c_long, horiAdvance: c_long,
    vertBearingX: c_long, vertBearingY: c_long, vertAdvance: c_long,
}
#[repr(C)] #[derive(Clone, Copy)]
struct FT_Vector { x: c_long, y: c_long }
#[repr(C)]
struct FT_Outline {
    n_contours: i16, n_points: i16,
    points: *mut FT_Vector, tags: *mut u8, contours: *mut i16, flags: c_int,
}
#[repr(C)]
struct FT_Bitmap {
    rows: u32, width: u32, pitch: c_int,
    buffer: *mut u8, num_grays: u16, pixel_mode: u8, palette_mode: u8, palette: *mut c_void,
}
#[repr(C)]
struct FT_GlyphSlotRec {
    library: *mut c_void, face: *mut c_void, next: *mut c_void, glyph_index: u32,
    generic: FT_Generic, metrics: FT_Glyph_Metrics,
    linearHoriAdvance: c_long, linearVertAdvance: c_long, advance: FT_Vector,
    format: u32, bitmap: FT_Bitmap, bitmap_left: c_int, bitmap_top: c_int,
    outline: FT_Outline,
}
#[repr(C)]
struct FT_FaceRec {
    num_faces: c_long, face_index: c_long, face_flags: c_long, style_flags: c_long,
    num_glyphs: c_long, family_name: *mut u8, style_name: *mut u8,
    num_fixed_sizes: c_int, available_sizes: *mut c_void,
    num_charmaps: c_int, charmaps: *mut c_void, generic: FT_Generic, bbox: FT_BBox,
    units_per_EM: u16, ascender: i16, descender: i16, height: i16,
    max_advance_width: i16, max_advance_height: i16,
    underline_position: i16, underline_thickness: i16,
    glyph: *mut FT_GlyphSlotRec,
}

type FnInit = unsafe extern "C" fn(*mut *mut c_void) -> c_int;
type FnNewMemoryFace = unsafe extern "C" fn(*mut c_void, *const u8, c_long, c_long, *mut *mut FT_FaceRec) -> c_int;
type FnSetVar = unsafe extern "C" fn(*mut FT_FaceRec, u32, *const c_long) -> c_int;
type FnSetCharSize = unsafe extern "C" fn(*mut FT_FaceRec, c_long, c_long, u32, u32) -> c_int;
type FnLoadGlyph = unsafe extern "C" fn(*mut FT_FaceRec, u32, i32) -> c_int;
type FnRenderGlyph = unsafe extern "C" fn(*mut FT_GlyphSlotRec, c_int) -> c_int;
type FnSetTransform = unsafe extern "C" fn(*mut FT_FaceRec, *const c_void, *const FT_Vector);

struct Ft {
    lib: *mut c_void,
    library: *mut c_void,
    new_memory_face: FnNewMemoryFace,
    set_var: Option<FnSetVar>,
    set_char_size: FnSetCharSize,
    load_glyph: FnLoadGlyph,
    render_glyph: FnRenderGlyph,
    set_transform: FnSetTransform,
}

unsafe impl Send for Ft {}
unsafe impl Sync for Ft {}

fn ft() -> Option<&'static Ft> {
    static FT: OnceLock<Option<Ft>> = OnceLock::new();
    FT.get_or_init(|| unsafe {
        let lib = dlopen(b"libfreetype.so.6\0".as_ptr() as *const c_char, RTLD_NOW);
        if lib.is_null() { return None; }
        macro_rules! sym { ($n:expr) => {{
            let p = dlsym(lib, concat!($n, "\0").as_ptr() as *const c_char);
            if p.is_null() { return None; }
            std::mem::transmute(p)
        }}; }
        let init: FnInit = sym!("FT_Init_FreeType");
        let new_memory_face: FnNewMemoryFace = sym!("FT_New_Memory_Face");
        let set_char_size: FnSetCharSize = sym!("FT_Set_Char_Size");
        let load_glyph: FnLoadGlyph = sym!("FT_Load_Glyph");
        let render_glyph: FnRenderGlyph = sym!("FT_Render_Glyph");
        let set_transform: FnSetTransform = sym!("FT_Set_Transform");
        let sp = dlsym(lib, b"FT_Set_Var_Design_Coordinates\0".as_ptr() as *const c_char);
        let set_var: Option<FnSetVar> = if sp.is_null() { None } else { Some(std::mem::transmute(sp)) };
        let mut l: *mut c_void = std::ptr::null_mut();
        if init(&mut l) != 0 || l.is_null() { return None; }
        Some(Ft { lib, library: l, new_memory_face, set_var, set_char_size, load_glyph, render_glyph, set_transform })
    }).as_ref()
}

/// Cached FT_Face per (font data pointer, length).
fn faces() -> &'static Mutex<HashMap<(usize, usize), usize>> {
    static F: OnceLock<Mutex<HashMap<(usize, usize), usize>>> = OnceLock::new();
    F.get_or_init(|| Mutex::new(HashMap::new()))
}

/// Map a point size to SF Pro's optical-size axis value (opsz), fitted to
/// Apple CoreText advances measured on macOS 14 (11pt->17, 13pt->19,
/// 17pt->21.5, 22pt->23.5, 28pt->23.5, 40pt->24).
fn opsz_for(size: f64) -> f64 {
    let pts: &[(f64, f64)] = &[(11.0, 17.0), (12.0, 18.5), (13.0, 19.0), (15.0, 20.5),
                              (17.0, 21.5), (20.0, 23.0), (22.0, 23.5), (24.0, 23.5),
                              (28.0, 23.5), (32.0, 23.5), (40.0, 24.0)];
    if size <= pts[0].0 { return pts[0].1; }
    for w in pts.windows(2) {
        let (s0, o0) = w[0];
        let (s1, o1) = w[1];
        if size <= s1 {
            return o0 + (o1 - o0) * (size - s0) / (s1 - s0);
        }
    }
    pts[pts.len() - 1].1
}

/// Optical-size axis value used for *rasterization*.  CoreText's glyph
/// outlines at a given point size fit FreeType's opsz axis at a slightly
/// different value than the advance fit above: the stem width / top-row AA
/// of the real-macOS golden matches opsz 22.0 at 22pt (was 23.5), 22.0 at
/// 17pt (was 21.5) and 23.5 at 10pt (was 16.5).  Advances keep using
/// `opsz_for` so the fitted text widths stay unchanged.
fn opsz_raster_for(size: f64) -> f64 {
    if let Ok(v) = std::env::var("DW_OPSZ_R") {
        for part in v.split(',') {
            if let Some((sz, oz)) = part.split_once(':') {
                if let (Ok(a), Ok(b)) = (sz.parse::<f64>(), oz.parse::<f64>()) {
                    if (a - size).abs() < 0.01 { return b; }
                }
            } else if let Ok(x) = part.parse::<f64>() { return x; }
        }
    }
    let pts: &[(f64, f64)] = &[(10.0, 23.5), (11.0, 17.0), (12.0, 18.5), (13.0, 19.0),
                              (15.0, 20.5), (17.0, 22.0), (20.0, 22.0), (22.0, 22.0),
                              (24.0, 22.5), (28.0, 23.0), (32.0, 23.0), (40.0, 23.5)];
    if size <= pts[0].0 { return pts[0].1; }
    for w in pts.windows(2) {
        let (s0, o0) = w[0];
        let (s1, o1) = w[1];
        if size <= s1 {
            return o0 + (o1 - o0) * (size - s0) / (s1 - s0);
        }
    }
    pts[pts.len() - 1].1
}

fn with_face<R>(ft: &Ft, data: *const u8, len: usize, size: f64, wght: f64, f: impl FnOnce(&mut FT_FaceRec) -> R) -> Option<R> {
    with_face_opsz(ft, data, len, size, wght, opsz_for(size), f)
}

fn with_face_opsz<R>(ft: &Ft, data: *const u8, len: usize, size: f64, wght: f64, opsz: f64, f: impl FnOnce(&mut FT_FaceRec) -> R) -> Option<R> {
    if data.is_null() || len < 12 { return None; }
    let key = (data as usize, len);
    let mut map = faces().lock().ok()?;
    let face_ptr = if let Some(&p) = map.get(&key) {
        p as *mut FT_FaceRec
    } else {
        let mut face: *mut FT_FaceRec = std::ptr::null_mut();
        let rc = unsafe { (ft.new_memory_face)(ft.library, data, len as c_long, 0, &mut face) };
        if rc != 0 || face.is_null() { return None; }
        map.insert(key, face as usize);
        face
    };
    let face = unsafe { &mut *face_ptr };
    if let Some(sv) = ft.set_var {
        let w = if wght <= 0.0 { 400.0 } else { wght };
        let coords: [c_long; 4] = [100 * 65536, (opsz * 65536.0) as c_long, 400 * 65536, (w * 65536.0) as c_long];
        unsafe { sv(face, 4, coords.as_ptr()); }
    }
    let sz = (size * 64.0).round() as c_long;
    if unsafe { (ft.set_char_size)(face, 0, sz, 72, 72) } != 0 { return None; }
    Some(f(face))
}

/// Pixel advance for one glyph at a point size (CoreText-compatible, opsz
/// applied).  Returns None when FreeType is unavailable.
pub fn advance(data: *const u8, len: usize, gid: u16, size: f64, wght: f64) -> Option<f64> {
    let ft = ft()?;
    with_face(ft, data, len, size, wght, |face| {
        if unsafe { (ft.load_glyph)(face, gid as u32, 2) } != 0 { return None; }
        let slot = unsafe { &*face.glyph };
        Some(slot.linearHoriAdvance as f64 / 65536.0)
    }).flatten()
}

/// Rasterize one glyph with FreeType (no hinting, grayscale AA, subpixel x)
/// and blend it into `out` (RGBA8, straight alpha like the analytic path).
/// Returns true when FreeType produced the glyph.
pub fn rasterize(
    data: *const u8, len: usize, gid: u16, size: f64, wght: f64, origin_x: f64, baseline_y: f64,
    width: usize, height: usize, out: *mut u8,
    r: f64, g: f64, b: f64, a: f64, alpha_mul: f64, clip: *const f64,
) -> bool {
    let ft = match ft() { Some(f) => f, None => return false };
    if out.is_null() || width == 0 || height == 0 { return false; }
    let clip_rect = if clip.is_null() { None } else {
        let c = unsafe { std::slice::from_raw_parts(clip, 4) };
        Some((c[0], c[1], c[0] + c[2], c[1] + c[3]))
    };
    let res = with_face_opsz(ft, data, len, size, wght, opsz_raster_for(size), |face| {
        let fx = origin_x - origin_x.floor();
        let delta = FT_Vector { x: (fx * 64.0).round() as c_long, y: 0 };
        unsafe { (ft.set_transform)(face, std::ptr::null(), &delta); }
        if unsafe { (ft.load_glyph)(face, gid as u32, 2) } != 0 { return false; }
        let slot_ptr = face.glyph;
        if slot_ptr.is_null() { return false; }
        if unsafe { (ft.render_glyph)(slot_ptr, 0) } != 0 { return false; }
        let slot = unsafe { &*slot_ptr };
        let bm = &slot.bitmap;
        if bm.buffer.is_null() || bm.rows == 0 || bm.width == 0 { return false; }
        let bx = origin_x.floor() as isize + slot.bitmap_left as isize;
        let by = baseline_y.round() as isize - slot.bitmap_top as isize;
        let pitch = bm.pitch.abs() as usize;
        let buf = unsafe { std::slice::from_raw_parts(bm.buffer, pitch * bm.rows as usize) };
        let dst = unsafe { std::slice::from_raw_parts_mut(out, width * height * 4) };
        const GAMMA: f64 = 0.70;
        for row in 0..bm.rows as usize {
            let py = by + row as isize;
            if py < 0 || py >= height as isize { continue; }
            for col in 0..bm.width as usize {
                let v = buf[row * pitch + col];
                if v == 0 { continue; }
                let px = bx + col as isize;
                if px < 0 || px >= width as isize { continue; }
                let pxd = px as f64;
                if let Some((cx0, cy0, cx1, cy1)) = clip_rect {
                    if pxd < cx0 || pxd + 1.0 > cx1 || (py as f64) < cy0 || (py as f64) >= cy1 { continue; }
                }
                let cov = (v as f64 / 255.0).powf(GAMMA);
                let aa = (a * alpha_mul * cov).clamp(0.0, 1.0);
                if aa <= 0.0 { continue; }
                let idx = (py as usize * width + px as usize) * 4;
                let dr = dst[idx] as f64 / 255.0;
                let dg = dst[idx + 1] as f64 / 255.0;
                let db = dst[idx + 2] as f64 / 255.0;
                let da = dst[idx + 3] as f64 / 255.0;
                let rr = r * aa + dr * (1.0 - aa);
                let gg = g * aa + dg * (1.0 - aa);
                let bb = b * aa + db * (1.0 - aa);
                let oa = aa + da * (1.0 - aa);
                dst[idx] = (rr * 255.0).round().clamp(0.0, 255.0) as u8;
                dst[idx + 1] = (gg * 255.0).round().clamp(0.0, 255.0) as u8;
                dst[idx + 2] = (bb * 255.0).round().clamp(0.0, 255.0) as u8;
                dst[idx + 3] = (oa * 255.0).round().clamp(0.0, 255.0) as u8;
            }
        }
        unsafe { (ft.set_transform)(face, std::ptr::null(), std::ptr::null()); }
        true
    });
    res.unwrap_or(false)
}
