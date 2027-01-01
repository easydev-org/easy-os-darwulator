//! no_std host bindings for CoreFoundation on easyos: libc symbols come from
//! darwinserver's `hostlibc` module; filesystem/time helpers from the server.
#![allow(dead_code)]
extern "C" {
    pub fn malloc(n: usize) -> *mut u8;
    pub fn free(p: *mut u8);
    pub fn calloc(n: usize, sz: usize) -> *mut u8;
    pub fn realloc(p: *mut u8, n: usize) -> *mut u8;
    pub fn memcpy(d: *mut u8, s: *const u8, n: usize) -> *mut u8;
    pub fn memmove(d: *mut u8, s: *const u8, n: usize) -> *mut u8;
    pub fn memset(d: *mut u8, c: i32, n: usize) -> *mut u8;
    pub fn getenv(name: *const u8) -> *mut u8;
    pub fn write(fd: i32, buf: *const u8, n: usize) -> isize;
    pub fn strlen(s: *const u8) -> usize;
    pub fn snprintf(buf: *mut u8, n: usize, fmt: *const u8) -> i32;
    pub fn vsnprintf(buf: *mut u8, n: usize, fmt: *const u8, ap: *mut core::ffi::c_void) -> i32;
}
