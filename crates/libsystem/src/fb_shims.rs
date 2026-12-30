//! fb_shims — minimal framebuffer device access for the Swift CoreGraphics
//! framebuffer presenter (`CGFramebuffer`). Works against the easyos virtual
//! `/dev/fb0` (fbdev ioctls + pwrite/pread) and against a plain file on the
//! host for tests.

#![allow(non_snake_case)]

// (file/fd primitives go through darwulator_hostsys::host() / hostlibc)

fn rd_u32(b: &[u8], off: usize) -> u32 {
    u32::from_le_bytes([b[off], b[off + 1], b[off + 2], b[off + 3]])
}

/// Open a framebuffer device (or file). Returns the fd (>= 0) or -1.
/// On success `*out_w`, `*out_h`, `*out_line`, `*out_bpp` are filled in.
/// For a regular file (no fbdev ioctls) the geometry is taken from the
/// `DW_FB_W` / `DW_FB_H` environment variables (default 320x240, 32bpp).
#[no_mangle]
pub unsafe extern "C" fn dw_fb_open(
    path: *const u8,
    out_w: *mut i32,
    out_h: *mut i32,
    out_line: *mut i32,
    out_bpp: *mut i32,
) -> i32 {
    if path.is_null() { return -1; }
    // O_RDWR | O_CREAT = 0x42; the easyos /dev/fb0 path ignores O_CREAT.
    let p = crate::tmp_redirect::map_cstr(path);
    let ps = if p.is_null() { String::new() } else { core::ffi::CStr::from_ptr(p as *const i8).to_string_lossy().into_owned() };
    let fd = darwulator_hostsys::host().file_open(&ps, 0x42, 0o644);
    if fd < 0 { return -1; }
    let mut var = [0u8; 160];
    let r = crate::libc_extra2::_ioctl(fd, 0x4600, var.as_mut_ptr() as *mut core::ffi::c_void);
    let mut w: i32 = 0;
    let mut h: i32 = 0;
    let mut bpp: i32 = 32;
    let mut line: i32 = 0;
    if r == 0 && var[0..4] != [0, 0, 0, 0] {
        w = rd_u32(&var, 0) as i32;
        h = rd_u32(&var, 4) as i32;
        let bp = rd_u32(&var, 24);
        if bp == 16 || bp == 24 || bp == 32 { bpp = bp as i32; }
        let mut fix = [0u8; 80];
        if crate::libc_extra2::_ioctl(fd, 0x4602, fix.as_mut_ptr() as *mut core::ffi::c_void) == 0 {
            let ll = rd_u32(&fix, 48);
            if ll > 0 { line = ll as i32; }
        }
        if line <= 0 { line = w * (bpp / 8); }
    } else {
        // Regular file fallback: geometry from env (or defaults).
        w = 320; h = 240;
        if let Some(v) = env_num("DW_FB_W") { w = v as i32; }
        if let Some(v) = env_num("DW_FB_H") { h = v as i32; }
        line = w * 4;
        // Size the file so pread/pwrite offsets are valid.
        let total = (line as i64) * (h as i64);
        if darwulator_hostsys::host().file_lseek(fd, total - 1, 0) >= 0 {
            let z: u8 = 0;
            let _ = darwulator_hostsys::host().file_pwrite(fd, core::slice::from_raw_parts(&z, 1), total - 1);
        }
        let _ = darwulator_hostsys::host().file_lseek(fd, 0, 0);
    }
    if w <= 0 || h <= 0 { darwulator_hostsys::host().file_close(fd); return -1; }
    if !out_w.is_null() { *out_w = w; }
    if !out_h.is_null() { *out_h = h; }
    if !out_line.is_null() { *out_line = line; }
    if !out_bpp.is_null() { *out_bpp = bpp; }
    fd
}

unsafe fn env_num(name: &str) -> Option<u64> {
    // getenv is resolved through the host libc (the runner is a Linux ELF).
    
    let mut key = name.as_bytes().to_vec();
    key.push(0);
    let p = darwulator_hostsys::host().getenv(key.as_ptr());
    if p.is_null() { return None; }
    let mut v: u64 = 0;
    let mut i = 0usize;
    loop {
        let c = *p.add(i);
        if c == 0 { break; }
        if c >= b'0' && c <= b'9' { v = v * 10 + (c - b'0') as u64; }
        i += 1;
        if i > 16 { break; }
    }
    if i == 0 { None } else { Some(v) }
}

/// Write `len` bytes at byte offset `off` (pwrite loop). Returns bytes written
/// or -1 on error.
#[no_mangle]
pub unsafe extern "C" fn dw_fb_pwrite(fd: i32, buf: *const u8, len: usize, off: i64) -> i64 {
    if fd < 0 || buf.is_null() { return -1; }
    let mut done = 0usize;
    while done < len {
        let n = darwulator_hostsys::host().file_pwrite(fd, core::slice::from_raw_parts(buf.add(done), len - done), off + done as i64);
        if n <= 0 { return if done > 0 { done as i64 } else { -1 }; }
        done += n as usize;
    }
    done as i64
}

/// Read `len` bytes at byte offset `off` (pread loop). Returns bytes read or -1.
#[no_mangle]
pub unsafe extern "C" fn dw_fb_pread(fd: i32, buf: *mut u8, len: usize, off: i64) -> i64 {
    if fd < 0 || buf.is_null() { return -1; }
    let mut done = 0usize;
    while done < len {
        let n = darwulator_hostsys::host().file_pread(fd, core::slice::from_raw_parts_mut(buf.add(done), len - done), off + done as i64);
        if n <= 0 { break; }
        done += n as usize;
    }
    done as i64
}

#[no_mangle]
pub unsafe extern "C" fn dw_fb_close(fd: i32) -> i32 {
    if fd >= 0 { darwulator_hostsys::host().file_close(fd) } else { 0 }
}

pub fn symbol_table() -> Vec<(&'static str, usize)> {
    vec![
        ("dw_fb_open", dw_fb_open as *const () as usize),
        ("dw_fb_pwrite", dw_fb_pwrite as *const () as usize),
        ("dw_fb_pread", dw_fb_pread as *const () as usize),
        ("dw_fb_close", dw_fb_close as *const () as usize),
    ]
}
