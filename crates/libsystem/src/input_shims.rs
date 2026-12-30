//! input_shims — read Linux evdev input_event records (24 bytes each) from
//! /dev/input/event0 (keyboard) / event1 (mouse). On the host, tests can
//! redirect each device to a regular file via DW_INPUT_FILE /
//! DW_INPUT_FILE_MOUSE.

#![allow(non_snake_case)]

#[inline] unsafe fn open(path: *const u8, flags: i32) -> i32 {
    let p = crate::tmp_redirect::map_cstr(path);
    if p.is_null() { return -1; }
    let ps = core::ffi::CStr::from_ptr(p as *const i8).to_string_lossy();
    darwulator_hostsys::host().file_open(&ps, flags, 0)
}
#[inline] unsafe fn close(fd: i32) -> i32 { darwulator_hostsys::host().file_close(fd) }
#[inline] unsafe fn read(fd: i32, buf: *mut u8, len: usize) -> isize {
    darwulator_hostsys::host().file_read(fd, core::slice::from_raw_parts_mut(buf, len))
}
#[inline] unsafe fn getenv(name: *const u8) -> *const u8 { darwulator_hostsys::host().getenv(name) }

unsafe fn ends_with(p: *const u8, suffix: &[u8]) -> bool {
    let mut n = 0usize;
    while *p.add(n) != 0 { n += 1; if n > 256 { return false; } }
    if n < suffix.len() { return false; }
    let start = n - suffix.len();
    for i in 0..suffix.len() {
        if *p.add(start + i) != suffix[i] { return false; }
    }
    true
}

/// Open an input device. `is_mouse`: 0 = keyboard, 1 = mouse. Returns fd or -1.
#[no_mangle]
pub unsafe extern "C" fn dw_input_open(is_mouse: i32) -> i32 {
    let mut path: &[u8] = if is_mouse != 0 { b"/dev/input/event1\0" } else { b"/dev/input/event0\0" };
    // Host test redirects.
    let env_name: &[u8] = if is_mouse != 0 { b"DW_INPUT_FILE_MOUSE\0" } else { b"DW_INPUT_FILE\0" };
    let env = getenv(env_name.as_ptr());
    if !env.is_null() && *env != 0 {
        path = core::slice::from_raw_parts(env, {
            let mut n = 0usize; while *env.add(n) != 0 { n += 1; } n
        });
        // open needs NUL-terminated: env is already NUL-terminated by libc.
    }
    let _ = ends_with;
    // O_RDONLY = 0, O_NONBLOCK = 0x800
    let fd = open(crate::tmp_redirect::map_cstr(path.as_ptr()), 0x800);
    if fd < 0 { -1 } else { fd }
}

/// Read available input_event records (up to `len` bytes, rounded down to a
/// whole number of 24-byte records). Returns bytes read (0 = none).
#[no_mangle]
pub unsafe extern "C" fn dw_input_read(fd: i32, buf: *mut u8, len: usize) -> isize {
    if fd < 0 || buf.is_null() { return -1; }
    let want = len - (len % 24);
    if want == 0 { return 0; }
    let mut got = 0usize;
    // Non-blocking: one read returns what is queued; loop for partial records.
    let n = read(fd, buf, want);
    if n > 0 { got += n as usize; }
    got as isize
}

#[no_mangle]
pub unsafe extern "C" fn dw_input_close(fd: i32) -> i32 {
    if fd >= 0 { close(fd) } else { 0 }
}

pub fn symbol_table() -> Vec<(&'static str, usize)> {
    vec![
        ("dw_input_open", dw_input_open as *const () as usize),
        ("dw_input_read", dw_input_read as *const () as usize),
        ("dw_input_close", dw_input_close as *const () as usize),
    ]
}
