//! no_std host bindings for the objc runtime on easyos: the libc symbols
//! (calloc/free/write/abort/mmap) come from darwinserver's `hostlibc` module
//! and resolve at link time.
#![allow(dead_code)]
extern "C" {
    pub fn calloc(n: usize, size: usize) -> *mut u8;
    pub fn free(p: *mut u8);
    pub fn write(fd: i32, buf: *const u8, n: usize) -> isize;
    pub fn abort() -> !;
    pub fn mmap(addr: *mut u8, len: usize, prot: i32, flags: i32, fd: i32, off: i64) -> *mut u8;
}
