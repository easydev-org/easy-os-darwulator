//! TrueType/OpenType font backend for CoreText (`dw_ct_*` C ABI).
//!
//! Parses head/hhea/maxp/hmtx/cmap (format 4 + 12)/loca/glyf/kern/name,
//! exposes glyph ids, advances, kerning, metrics and an analytic-coverage
//! outline rasterizer that blends into an RGBA8 buffer.

use std::collections::HashMap;
use std::sync::atomic::{AtomicUsize, Ordering};
use std::sync::{Mutex, OnceLock};

struct Font {
    data: Vec<u8>,
    units_per_em: f64,
    ascent: f64,
    descent: f64,
    line_gap: f64,
    num_glyphs: usize,
    num_hmetrics: usize,
    index_to_loc_format: i16,
    loca: Vec<u32>,
    glyf: (usize, usize),
    hmtx: (usize, usize),
    cmap: HashMap<u32, u16>,
    kern: HashMap<(u16, u16), i16>,
    name: String,
    outlines: HashMap<u16, Vec<Vec<(f64, f64)>>>,
}

fn rd16(d: &[u8], o: usize) -> u16 {
    if o + 2 > d.len() { return 0; }
    u16::from_be_bytes([d[o], d[o + 1]])
}
fn rdi16(d: &[u8], o: usize) -> i16 {
    rd16(d, o) as i16
}
fn rd32(d: &[u8], o: usize) -> u32 {
    if o + 4 > d.len() { return 0; }
    u32::from_be_bytes([d[o], d[o + 1], d[o + 2], d[o + 3]])
}

fn find_table(d: &[u8], tag: &[u8; 4]) -> Option<(usize, usize)> {
    if d.len() < 12 { return None; }
    let n = rd16(d, 4) as usize;
    for i in 0..n {
        let o = 12 + i * 16;
        if o + 16 > d.len() { break; }
        if &d[o..o + 4] == tag {
            let off = rd32(d, o + 8) as usize;
            let len = rd32(d, o + 12) as usize;
            return Some((off, len));
        }
    }
    None
}

impl Font {
    fn parse(data: Vec<u8>) -> Option<Font> {
        let base = if data.len() >= 12 && &data[0..4] == b"ttcf" {
            rd32(&data, 12) as usize
        } else {
            0
        };
        if data.len() < base + 12 { return None; }
        let slice = &data[base..];
        let head = find_table(slice, b"head")?;
        let hhea = find_table(slice, b"hhea")?;
        let maxp = find_table(slice, b"maxp")?;
        let hmtx = find_table(slice, b"hmtx")?;
        let loca = find_table(slice, b"loca")?;
        let glyf = find_table(slice, b"glyf")?;
        let units_per_em = rd16(slice, head.0 + 18) as f64;
        let index_to_loc_format = rdi16(slice, head.0 + 50);
        let ascent = rdi16(slice, hhea.0 + 4) as f64;
        let descent = rdi16(slice, hhea.0 + 6) as f64;
        let line_gap = rdi16(slice, hhea.0 + 8) as f64;
        let num_hmetrics = rd16(slice, hhea.0 + 34) as usize;
        let num_glyphs = rd16(slice, maxp.0 + 4) as usize;
        let mut loca_v = Vec::with_capacity(num_glyphs + 1);
        for i in 0..=num_glyphs {
            let v = if index_to_loc_format == 0 {
                rd16(slice, loca.0 + i * 2) as u32 * 2
            } else {
                rd32(slice, loca.0 + i * 4)
            };
            loca_v.push(v);
        }
        let mut cmap = HashMap::new();
        if let Some(cm) = find_table(slice, b"cmap") {
            let n = rd16(slice, cm.0 + 2) as usize;
            let mut best4 = None;
            let mut best12 = None;
            for i in 0..n {
                let rec = cm.0 + 4 + i * 8;
                let plat = rd16(slice, rec);
                let enc = rd16(slice, rec + 2);
                let off = cm.0 + rd32(slice, rec + 4) as usize;
                let fmt = rd16(slice, off);
                if fmt == 12 && ((plat == 3 && enc == 10) || plat == 0) {
                    best12 = Some(off);
                } else if fmt == 4 && ((plat == 3 && enc == 1) || plat == 0) && best4.is_none() {
                    best4 = Some(off);
                }
            }
            if let Some(off) = best12 {
                let ngroups = rd32(slice, off + 12) as usize;
                for g in 0..ngroups.min(20000) {
                    let go = off + 16 + g * 12;
                    let start = rd32(slice, go);
                    let end = rd32(slice, go + 4);
                    let gid = rd32(slice, go + 8);
                    for c in start..=end.min(start + 65535) {
                        cmap.insert(c, (gid + (c - start)) as u16);
                    }
                }
            } else if let Some(off) = best4 {
                let segx2 = rd16(slice, off + 6) as usize;
                let seg = segx2 / 2;
                let end_codes = off + 14;
                let start_codes = end_codes + segx2 + 2;
                let id_deltas = start_codes + segx2;
                let id_ranges = id_deltas + segx2;
                for s in 0..seg {
                    let end = rd16(slice, end_codes + s * 2) as u32;
                    let start = rd16(slice, start_codes + s * 2) as u32;
                    let delta = rd16(slice, id_deltas + s * 2);
                    let ro = rd16(slice, id_ranges + s * 2) as usize;
                    if start == 0xffff { continue; }
                    for c in start..=end.min(start + 65535) {
                        let gid = if ro == 0 {
                            (c as u16).wrapping_add(delta)
                        } else {
                            let idx = id_ranges + s * 2 + ro + (c - start) as usize * 2;
                            let g = rd16(slice, idx);
                            if g == 0 { 0 } else { g.wrapping_add(delta) }
                        };
                        if gid != 0 {
                            cmap.insert(c, gid);
                        }
                    }
                }
            }
        }
        let mut kern = HashMap::new();
        if let Some(k) = find_table(slice, b"kern") {
            let nt = rd16(slice, k.0 + 2) as usize;
            let mut o = k.0 + 4;
            for _ in 0..nt {
                if o + 6 > slice.len() { break; }
                let len = rd16(slice, o + 2) as usize;
                let cov = rd16(slice, o + 4);
                if cov >> 8 == 0 {
                    let npairs = rd16(slice, o + 6) as usize;
                    for p in 0..npairs {
                        let po = o + 14 + p * 6;
                        let left = rd16(slice, po);
                        let right = rd16(slice, po + 2);
                        let val = rdi16(slice, po + 4);
                        kern.insert((left, right), val);
                    }
                }
                o += len.max(6);
            }
        }
        let mut name = String::from("Untitled");
        if let Some(nm) = find_table(slice, b"name") {
            let count = rd16(slice, nm.0 + 2) as usize;
            let string_off = nm.0 + rd16(slice, nm.0 + 4) as usize;
            for i in 0..count {
                let rec = nm.0 + 6 + i * 12;
                let plat = rd16(slice, rec);
                let name_id = rd16(slice, rec + 6);
                if (plat == 3 || plat == 0) && (name_id == 4 || name_id == 1) {
                    let len = rd16(slice, rec + 8) as usize;
                    let off = string_off + rd16(slice, rec + 10) as usize;
                    if off + len <= slice.len() && plat == 3 {
                        let mut s = String::new();
                        let mut j = 0;
                        while j + 1 < len {
                            let ch = rd16(slice, off + j);
                            if let Some(c) = char::from_u32(ch as u32) { s.push(c); }
                            j += 2;
                        }
                        if !s.is_empty() && (name_id == 4 || name == "Untitled") {
                            name = s;
                        }
                    }
                }
            }
        }
        Some(Font {
            data,
            units_per_em: if units_per_em > 0.0 { units_per_em } else { 1000.0 },
            ascent,
            descent,
            line_gap,
            num_glyphs,
            num_hmetrics,
            index_to_loc_format,
            loca: loca_v,
            glyf,
            hmtx,
            cmap,
            kern,
            name,
            outlines: HashMap::new(),
        })
    }

    fn glyph_id(&self, ch: u32) -> u16 {
        if let Some(&g) = self.cmap.get(&ch) { return g; }
        if let Some(&g) = self.cmap.get(&0xfffd) { return g; }
        0
    }
    fn advance(&self, gid: u16) -> f64 {
        let d = &self.data;
        let i = if (gid as usize) < self.num_hmetrics { gid as usize } else { self.num_hmetrics.saturating_sub(1) };
        rd16(d, self.hmtx.0 + i * 4) as f64
    }
    fn kerning(&self, a: u16, b: u16) -> f64 {
        self.kern.get(&(a, b)).copied().unwrap_or(0) as f64
    }
    fn outline(&mut self, gid: u16) -> Vec<Vec<(f64, f64)>> {
        if let Some(v) = self.outlines.get(&gid) { return v.clone(); }
        let polys = self.parse_outline(gid);
        self.outlines.insert(gid, polys.clone());
        polys
    }
    fn parse_outline(&self, gid: u16) -> Vec<Vec<(f64, f64)>> {
        let d = &self.data;
        let gi = gid as usize;
        if gi + 1 >= self.loca.len() { return Vec::new(); }
        let start = self.glyf.0 + self.loca[gi] as usize;
        let end = self.glyf.0 + self.loca[gi + 1] as usize;
        if end <= start || end > d.len() { return Vec::new(); }
        let g = &d[start..end];
        if g.len() < 10 { return Vec::new(); }
        let ncont = rd16(g, 0) as i16;
        if ncont < 0 { return Vec::new(); }
        let n = ncont as usize;
        if 10 + n * 2 + 2 > g.len() { return Vec::new(); }
        let mut ends = Vec::with_capacity(n);
        for i in 0..n { ends.push(rd16(g, 10 + i * 2) as usize); }
        let npts = ends.last().copied().unwrap_or(0) + 1;
        let ins_len = rd16(g, 10 + n * 2) as usize;
        let mut p = 10 + n * 2 + 2 + ins_len;
        let mut flags = Vec::with_capacity(npts);
        while flags.len() < npts && p < g.len() {
            let f = g[p]; p += 1;
            flags.push(f);
            if f & 8 != 0 && p < g.len() {
                let r = g[p]; p += 1;
                for _ in 0..r { if flags.len() < npts { flags.push(f); } }
            }
        }
        let mut xs = Vec::with_capacity(npts);
        let mut x = 0i32;
        for i in 0..npts {
            let f = flags[i];
            if f & 2 != 0 {
                if p >= g.len() { break; }
                let dx = g[p] as i32; p += 1;
                x += if f & 16 != 0 { dx } else { -dx };
            } else if f & 16 == 0 {
                if p + 2 > g.len() { break; }
                x += rdi16(g, p) as i32; p += 2;
            }
            xs.push(x as f64);
        }
        let mut ys = Vec::with_capacity(npts);
        let mut y = 0i32;
        for i in 0..npts {
            let f = flags[i];
            if f & 4 != 0 {
                if p >= g.len() { break; }
                let dy = g[p] as i32; p += 1;
                y += if f & 32 != 0 { dy } else { -dy };
            } else if f & 32 == 0 {
                if p + 2 > g.len() { break; }
                y += rdi16(g, p) as i32; p += 2;
            }
            ys.push(y as f64);
        }
        let mut polys: Vec<Vec<(f64, f64)>> = Vec::new();
        let mut s = 0usize;
        for e in ends {
            if e >= xs.len() { break; }
            let mut pts: Vec<(f64, f64, bool)> = Vec::new();
            for i in s..=e {
                pts.push((xs[i], ys[i], flags[i] & 1 != 0));
            }
            s = e + 1;
            if pts.is_empty() { continue; }
            let start_pt;
            let start_idx;
            if pts[0].2 {
                start_pt = (pts[0].0, pts[0].1);
                start_idx = 1;
            } else if pts[pts.len() - 1].2 {
                start_pt = (pts[pts.len() - 1].0, pts[pts.len() - 1].1);
                start_idx = 0;
            } else {
                start_pt = ((pts[0].0 + pts[pts.len() - 1].0) / 2.0, (pts[0].1 + pts[pts.len() - 1].1) / 2.0);
                start_idx = 0;
            }
            let mut poly: Vec<(f64, f64)> = Vec::new();
            poly.push(start_pt);
            let count = pts.len();
            let mut cur = start_pt;
            let mut i = start_idx;
            let mut consumed = 0usize;
            let mut ctrl: Option<(f64, f64)> = None;
            while consumed < count {
                let idx = i % count;
                let (px, py, on) = pts[idx];
                if on {
                    if let Some(c) = ctrl.take() {
                        flatten_quad(&mut poly, cur, c, (px, py));
                    } else {
                        poly.push((px, py));
                    }
                    cur = (px, py);
                } else if let Some(c) = ctrl.take() {
                    let mid = ((c.0 + px) / 2.0, (c.1 + py) / 2.0);
                    flatten_quad(&mut poly, cur, c, mid);
                    cur = mid;
                    ctrl = Some((px, py));
                } else {
                    ctrl = Some((px, py));
                }
                i += 1;
                consumed += 1;
            }
            if let Some(c) = ctrl.take() {
                flatten_quad(&mut poly, cur, c, start_pt);
            }
            if poly.len() >= 3 {
                polys.push(poly);
            }
        }
        polys
    }
}

fn flatten_quad(out: &mut Vec<(f64, f64)>, p0: (f64, f64), c: (f64, f64), p1: (f64, f64)) {
    let steps = 8;
    for k in 1..=steps {
        let t = k as f64 / steps as f64;
        let mt = 1.0 - t;
        let x = mt * mt * p0.0 + 2.0 * mt * t * c.0 + t * t * p1.0;
        let y = mt * mt * p0.1 + 2.0 * mt * t * c.1 + t * t * p1.1;
        out.push((x, y));
    }
}

fn fonts() -> &'static Mutex<HashMap<usize, Font>> {
    static F: OnceLock<Mutex<HashMap<usize, Font>>> = OnceLock::new();
    F.get_or_init(|| Mutex::new(HashMap::new()))
}
static NEXT_ID: AtomicUsize = AtomicUsize::new(1);

#[no_mangle]
pub extern "C" fn dw_ct_font_create(data: *const u8, len: usize) -> usize {
    if data.is_null() || len < 12 { return 0; }
    let bytes = unsafe { std::slice::from_raw_parts(data, len) }.to_vec();
    let f = match Font::parse(bytes) { Some(f) => f, None => return 0 };
    let id = NEXT_ID.fetch_add(1, Ordering::Relaxed);
    if let Ok(mut m) = fonts().lock() { m.insert(id, f); }
    id
}

#[no_mangle]
pub extern "C" fn dw_ct_font_destroy(h: usize) {
    if let Ok(mut m) = fonts().lock() { m.remove(&h); }
}

#[no_mangle]
pub extern "C" fn dw_ct_font_units(h: usize) -> f64 {
    fonts().lock().ok().and_then(|m| m.get(&h).map(|f| f.units_per_em)).unwrap_or(1000.0)
}
#[no_mangle]
pub extern "C" fn dw_ct_font_ascent(h: usize) -> f64 {
    fonts().lock().ok().and_then(|m| m.get(&h).map(|f| f.ascent)).unwrap_or(800.0)
}
#[no_mangle]
pub extern "C" fn dw_ct_font_descent(h: usize) -> f64 {
    fonts().lock().ok().and_then(|m| m.get(&h).map(|f| f.descent)).unwrap_or(-200.0)
}
#[no_mangle]
pub extern "C" fn dw_ct_font_linegap(h: usize) -> f64 {
    fonts().lock().ok().and_then(|m| m.get(&h).map(|f| f.line_gap)).unwrap_or(0.0)
}
#[no_mangle]
pub extern "C" fn dw_ct_font_num_glyphs(h: usize) -> usize {
    fonts().lock().ok().and_then(|m| m.get(&h).map(|f| f.num_glyphs)).unwrap_or(0)
}
#[no_mangle]
pub extern "C" fn dw_ct_font_glyph_id(h: usize, cp: u32) -> u16 {
    fonts().lock().ok().and_then(|m| m.get(&h).map(|f| f.glyph_id(cp))).unwrap_or(0)
}
#[no_mangle]
pub extern "C" fn dw_ct_font_has_glyph(h: usize, cp: u32) -> i32 {
    fonts().lock().ok().and_then(|m| m.get(&h).map(|f| if f.cmap.contains_key(&cp) { 1 } else { 0 })).unwrap_or(0)
}
#[no_mangle]
pub extern "C" fn dw_ct_font_advance(h: usize, gid: u16) -> f64 {
    fonts().lock().ok().and_then(|m| m.get(&h).map(|f| f.advance(gid))).unwrap_or(0.0)
}
#[no_mangle]
/// CoreText-compatible pixel advance for one glyph at a point size: uses
/// FreeType with the SF Pro optical-size (opsz) axis when available, else the
/// hmtx advance scaled by size/units_per_em.
#[no_mangle]
pub extern "C" fn dw_ct_font_advance_px(h: usize, gid: u16, size: f64, wght: f64) -> f64 {
    let (ptr, len, units, raw) = {
        let m = match fonts().lock() { Ok(m) => m, Err(_) => return 0.0 };
        match m.get(&h) {
            Some(f) => (f.data.as_ptr(), f.data.len(), f.units_per_em, f.advance(gid)),
            None => return 0.0,
        }
    };
    if let Some(px) = crate::ft_shims::advance(ptr, len, gid, size, wght) { return px; }
    raw * size / (if units > 0.0 { units } else { 1000.0 })
}
#[no_mangle]
pub extern "C" fn dw_ct_font_kern(h: usize, a: u16, b: u16) -> f64 {
    fonts().lock().ok().and_then(|m| m.get(&h).map(|f| f.kerning(a, b))).unwrap_or(0.0)
}
#[no_mangle]
pub extern "C" fn dw_ct_font_name(h: usize, buf: *mut u8, cap: usize) -> i32 {
    if buf.is_null() || cap == 0 { return 0; }
    let n = fonts().lock().ok().and_then(|m| m.get(&h).map(|f| f.name.clone())).unwrap_or_default();
    let b = n.as_bytes();
    let k = b.len().min(cap - 1);
    unsafe {
        std::ptr::copy_nonoverlapping(b.as_ptr(), buf, k);
        *buf.add(k) = 0;
    }
    k as i32
}

/// Rasterize glyph `gid` of font `h` into an RGBA8 buffer at `size` points,
/// with pen origin `origin_x`, baseline `baseline_y` (y down). `clip` is an
/// optional 4-element rect `[x, y, w, h]`.
#[no_mangle]
pub extern "C" fn dw_ct_font_rasterize(
    h: usize,
    gid: u16,
    size: f64,
    wght: f64,
    origin_x: f64,
    baseline_y: f64,
    width: usize,
    height: usize,
    rgba: *mut u8,
    r: f64,
    g: f64,
    b: f64,
    a: f64,
    alpha_mul: f64,
    clip: *const f64,
) {
    if rgba.is_null() || width == 0 || height == 0 { return; }
    let mut m = match fonts().lock() { Ok(m) => m, Err(_) => return };
    let font = match m.get_mut(&h) { Some(f) => f, None => return };
    // Prefer FreeType (CoreText-compatible no-hinting AA + variable axes).
    if crate::ft_shims::rasterize(font.data.as_ptr(), font.data.len(), gid, size, wght,
                                  origin_x, baseline_y, width, height, rgba,
                                  r, g, b, a, alpha_mul, clip) {
        return;
    }
    let polys = font.outline(gid);
    if polys.is_empty() { return; }
    let scale = size / font.units_per_em;
    let mut edges: Vec<(f64, f64, f64, f64, i32)> = Vec::new();
    let mut min_y = f64::INFINITY;
    let mut max_y = f64::NEG_INFINITY;
    for poly in &polys {
        let n = poly.len();
        for i in 0..n {
            let p0 = poly[i];
            let p1 = poly[(i + 1) % n];
            let ax = origin_x + p0.0 * scale;
            let ay = baseline_y - p0.1 * scale;
            let bx = origin_x + p1.0 * scale;
            let by = baseline_y - p1.1 * scale;
            if (ay - by).abs() < 1e-9 { continue; }
            let dir = if by > ay { 1 } else { -1 };
            let (y0, x0, y1, x1) = if ay < by { (ay, ax, by, bx) } else { (by, bx, ay, ax) };
            min_y = min_y.min(y0);
            max_y = max_y.max(y1);
            edges.push((x0, y0, x1, y1, dir));
        }
    }
    if edges.is_empty() { return; }
    let out = unsafe { std::slice::from_raw_parts_mut(rgba, width * height * 4) };
    let clip_rect = if clip.is_null() { None } else {
        let c = unsafe { std::slice::from_raw_parts(clip, 4) };
        Some((c[0], c[1], c[0] + c[2], c[1] + c[3]))
    };
    let y_start = (min_y.floor() as isize).max(0) as usize;
    let y_end = ((max_y.ceil() as isize).min(height as isize)).max(0) as usize;
    if y_start >= y_end { return; }
    // Glyph rasterization: analytic horizontal coverage, 4x vertical
    // supersampling (CoreText-quality AA), clamped and composited once per
    // pixel per row so edges never double-accumulate.
    let vs = 4usize;
    let mut cov = vec![0.0f64; width];
    let mut used_min = width;
    let mut used_max = 0usize;
    for y in y_start..y_end {
        for sub in 0..vs {
            let py = y as f64 + (sub as f64 + 0.5) / vs as f64;
            let mut xs: Vec<(f64, i32)> = Vec::new();
            for e in &edges {
                if py >= e.1 && py < e.3 {
                    let t = (py - e.1) / (e.3 - e.1);
                    xs.push((e.0 + t * (e.2 - e.0), e.4));
                }
            }
            if xs.is_empty() { continue; }
            xs.sort_by(|p, q| p.0.partial_cmp(&q.0).unwrap_or(std::cmp::Ordering::Equal));
            let mut winding = 0;
            let mut i = 0;
            while i + 1 < xs.len() {
                winding += xs[i].1;
                let xa = xs[i].0;
                let xb = xs[i + 1].0;
                if winding != 0 && xb > xa {
                    let mut px = xa.floor() as isize;
                    while (px as f64) < xb {
                        let l = (px as f64).max(xa);
                        let rgt = ((px + 1) as f64).min(xb);
                        let c = rgt - l;
                        if c > 0.0 && px >= 0 && (px as usize) < width {
                            let p = px as usize;
                            cov[p] += c / vs as f64;
                            if p < used_min { used_min = p; }
                            if p > used_max { used_max = p; }
                        }
                        px += 1;
                    }
                }
                i += 1;
            }
        }
        if used_max >= used_min {
            for px in used_min..=used_max {
                let c = cov[px].min(1.0);
                cov[px] = 0.0;
                if c <= 0.0 { continue; }
                let pxd = px as f64;
                if let Some((cx0, cy0, cx1, cy1)) = clip_rect {
                    if pxd < cx0 || pxd + 1.0 > cx1 || (y as f64) < cy0 || (y as f64) >= cy1 {
                        continue;
                    }
                }
                let aa = (a * alpha_mul * c).clamp(0.0, 1.0);
                if aa > 0.0 {
                    let idx = (y * width + px) * 4;
                    let dr = out[idx] as f64 / 255.0;
                    let dg = out[idx + 1] as f64 / 255.0;
                    let db = out[idx + 2] as f64 / 255.0;
                    let da = out[idx + 3] as f64 / 255.0;
                    let rr = r * aa + dr * (1.0 - aa);
                    let gg = g * aa + dg * (1.0 - aa);
                    let bb = b * aa + db * (1.0 - aa);
                    let oa = aa + da * (1.0 - aa);
                    out[idx] = (rr * 255.0).round().clamp(0.0, 255.0) as u8;
                    out[idx + 1] = (gg * 255.0).round().clamp(0.0, 255.0) as u8;
                    out[idx + 2] = (bb * 255.0).round().clamp(0.0, 255.0) as u8;
                    out[idx + 3] = (oa * 255.0).round().clamp(0.0, 255.0) as u8;
                }
            }
            used_min = width; used_max = 0;
        }
    }
}

/// Glyph outline as flat polygon points: returns the number of points written
/// into `xy` (x,y pairs) and `contour_ends` (index of last point per contour).
/// Call with `xy == null` to query the required point count.
#[no_mangle]
pub extern "C" fn dw_ct_font_outline(
    h: usize,
    gid: u16,
    xy: *mut f64,
    cap: usize,
    contour_ends: *mut i32,
    ends_cap: usize,
) -> usize {
    let mut m = match fonts().lock() { Ok(m) => m, Err(_) => return 0 };
    let font = match m.get_mut(&h) { Some(f) => f, None => return 0 };
    let polys = font.outline(gid);
    let mut total = 0usize;
    let mut nc = 0usize;
    for poly in &polys {
        for p in poly {
            if !xy.is_null() && total < cap {
                unsafe {
                    *xy.add(total * 2) = p.0;
                    *xy.add(total * 2 + 1) = p.1;
                }
            }
            total += 1;
        }
        if !contour_ends.is_null() && nc < ends_cap {
            unsafe { *contour_ends.add(nc) = total as i32; }
        }
        nc += 1;
    }
    total
}

/// Load a font by file path (cached by path).
#[no_mangle]
pub extern "C" fn dw_ct_font_create_path(path: *const u8) -> usize {
    if path.is_null() { return 0; }
    let p = unsafe { std::ffi::CStr::from_ptr(path as *const i8) }.to_string_lossy().into_owned();
    {
        let mut m = match fonts().lock() { Ok(m) => m, Err(_) => return 0 };
        if let Some((&id, _)) = m.iter().find(|(_, f)| f.name == p) { return id; }
        let _ = &mut m;
    }
    // Cache path -> handle in a separate map.
    static PATHS: OnceLock<Mutex<HashMap<String, usize>>> = OnceLock::new();
    let pm = PATHS.get_or_init(|| Mutex::new(HashMap::new()));
    if let Ok(m) = pm.lock() { if let Some(&h) = m.get(&p) { return h; } }
    // Read through the installed FsSession (host fs on base-linux, imagefs /
    // FsSession protocol on easyos) so bundled fonts resolve in both backends.
    let mut cpath = p.as_bytes().to_vec();
    cpath.push(0);
    let mut len = 0usize;
    let ptr = unsafe { crate::fs_shims::dw_fs_read_file(cpath.as_ptr(), &mut len) };
    if ptr.is_null() || len < 12 { return 0; }
    let data = unsafe { std::slice::from_raw_parts(ptr, len) }.to_vec();
    unsafe { crate::fs_shims::dw_fs_free(ptr); }
    let f = match Font::parse(data) { Some(f) => f, None => return 0 };
    let id = NEXT_ID.fetch_add(1, Ordering::Relaxed);
    if let Ok(mut m) = fonts().lock() { m.insert(id, f); }
    if let Ok(mut m) = pm.lock() { m.insert(p, id); }
    id
}

/// Default font handle: first readable font from the standard search list.
#[no_mangle]
pub extern "C" fn dw_ct_default_font() -> usize {
    static DEF: OnceLock<Mutex<usize>> = OnceLock::new();
    let dm = DEF.get_or_init(|| Mutex::new(usize::MAX));
    if let Ok(m) = dm.lock() { if *m != usize::MAX { return *m; } }
    // SFNS.ttf is the real macOS system font (copied from the macOS 14 VM);
    // using it makes text metrics/rendering match the Apple golden.
    let candidates = [
        "swift/CoreText/SFNS.ttf",
        "/dw/fonts/SFNS.ttf",
        "/dw/fonts/DejaVuSans.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
        "swift/CoreText/DejaVuSans.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSerif.ttf",
    ];
    let mut h = 0usize;
    for c in candidates {
        let mut cs = c.as_bytes().to_vec();
        cs.push(0);
        h = dw_ct_font_create_path(cs.as_ptr());
        if h != 0 { break; }
    }
    if let Ok(mut m) = dm.lock() { *m = h; }
    h
}

pub fn symbol_table() -> Vec<(&'static str, usize)> {
    vec![
        ("dw_ct_font_create", dw_ct_font_create as *const () as usize),
        ("dw_ct_font_create_path", dw_ct_font_create_path as *const () as usize),
        ("dw_ct_default_font", dw_ct_default_font as *const () as usize),
        ("dw_ct_font_destroy", dw_ct_font_destroy as *const () as usize),
        ("dw_ct_font_units", dw_ct_font_units as *const () as usize),
        ("dw_ct_font_ascent", dw_ct_font_ascent as *const () as usize),
        ("dw_ct_font_descent", dw_ct_font_descent as *const () as usize),
        ("dw_ct_font_linegap", dw_ct_font_linegap as *const () as usize),
        ("dw_ct_font_num_glyphs", dw_ct_font_num_glyphs as *const () as usize),
        ("dw_ct_font_glyph_id", dw_ct_font_glyph_id as *const () as usize),
        ("dw_ct_font_has_glyph", dw_ct_font_has_glyph as *const () as usize),
        ("dw_ct_font_advance", dw_ct_font_advance as *const () as usize),
        ("dw_ct_font_advance_px", dw_ct_font_advance_px as *const () as usize),
        ("dw_ct_font_kern", dw_ct_font_kern as *const () as usize),
        ("dw_ct_font_name", dw_ct_font_name as *const () as usize),
        ("dw_ct_font_rasterize", dw_ct_font_rasterize as *const () as usize),
        ("dw_ct_font_outline", dw_ct_font_outline as *const () as usize),
    ]
}
