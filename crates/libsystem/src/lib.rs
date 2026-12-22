//! libsystem — minimal Darwin libc ABI for the base-linux backend.
//!
//! Every symbol here is exported with the Mach-O C name (leading underscore
//! stripped; the loader's resolver adds/tries the underscore). Phase 0 only
//! carries what a `-parse-stdlib` Swift Mach-O needs to prove the pipeline:
//! write/exit/mmap/mprotect/malloc/free/mem*/str* and the test hook
//! `dw_print_hello`.

#![allow(non_snake_case)]

use core::ffi::c_void;

extern "C" {
    #[link_name = "write"]
    fn c_write(fd: i32, buf: *const u8, len: usize) -> isize;
    #[link_name = "_exit"]
    fn c_exit(code: i32) -> !;
    fn mmap(addr: *mut c_void, len: usize, prot: i32, flags: i32, fd: i32, off: i64) -> *mut c_void;
    fn mprotect(addr: *mut c_void, len: usize, prot: i32) -> i32;
    fn malloc(size: usize) -> *mut c_void;
    fn free(p: *mut c_void);
    fn calloc(n: usize, size: usize) -> *mut c_void;
    fn realloc(p: *mut c_void, size: usize) -> *mut c_void;
    fn memcpy(dst: *mut c_void, src: *const c_void, n: usize) -> *mut c_void;
    fn memmove(dst: *mut c_void, src: *const c_void, n: usize) -> *mut c_void;
    fn memset(dst: *mut c_void, c: i32, n: usize) -> *mut c_void;
    fn memcmp(a: *const c_void, b: *const c_void, n: usize) -> i32;
    fn strlen(s: *const u8) -> usize;
    fn abort() -> !;
    fn getpid() -> i32;
    fn clock_gettime(clk: i32, ts: *mut c_void) -> i32;
    fn sched_yield() -> i32;
    fn syscall(num: i64, ...) -> i64;
}

// ---- Darwin libc exports (underscore names are matched by the loader) ----

#[no_mangle] pub extern "C" fn _write(fd: i32, buf: *const u8, len: usize) -> isize { unsafe { c_write(fd, buf, len) } }
#[no_mangle] pub extern "C" fn _exit(code: i32) -> ! { unsafe { c_exit(code) } }
#[no_mangle] pub extern "C" fn _mmap(addr: *mut c_void, len: usize, prot: i32, flags: i32, fd: i32, off: i64) -> *mut c_void {
    unsafe { mmap(addr, len, prot, flags, fd, off) }
}
#[no_mangle] pub extern "C" fn _mprotect(addr: *mut c_void, len: usize, prot: i32) -> i32 { unsafe { mprotect(addr, len, prot) } }
#[no_mangle] pub extern "C" fn _malloc(size: usize) -> *mut c_void { unsafe { malloc(size) } }
#[no_mangle] pub extern "C" fn _free(p: *mut c_void) { unsafe { free(p) } }
#[no_mangle] pub extern "C" fn _calloc(n: usize, size: usize) -> *mut c_void { unsafe { calloc(n, size) } }
#[no_mangle] pub extern "C" fn _realloc(p: *mut c_void, size: usize) -> *mut c_void { unsafe { realloc(p, size) } }
#[no_mangle] pub extern "C" fn _memcpy(dst: *mut c_void, src: *const c_void, n: usize) -> *mut c_void { unsafe { memcpy(dst, src, n) } }
#[no_mangle] pub extern "C" fn _memmove(dst: *mut c_void, src: *const c_void, n: usize) -> *mut c_void { unsafe { memmove(dst, src, n) } }
#[no_mangle] pub extern "C" fn _memset(dst: *mut c_void, c: i32, n: usize) -> *mut c_void { unsafe { memset(dst, c, n) } }
#[no_mangle] pub extern "C" fn _memcmp(a: *const c_void, b: *const c_void, n: usize) -> i32 { unsafe { memcmp(a, b, n) } }
#[no_mangle] pub extern "C" fn _strlen(s: *const u8) -> usize { unsafe { strlen(s) } }
#[no_mangle] pub extern "C" fn _abort() -> ! { unsafe { abort() } }
#[no_mangle] pub extern "C" fn _getpid() -> i32 { unsafe { getpid() } }
#[no_mangle] pub extern "C" fn _clock_gettime(clk: i32, ts: *mut c_void) -> i32 { unsafe { clock_gettime(clk, ts) } }
#[no_mangle] pub extern "C" fn _sched_yield() -> i32 { unsafe { sched_yield() } }
#[no_mangle] pub extern "C" fn _syscall(num: i64, a0: i64, a1: i64, a2: i64, a3: i64, a4: i64, a5: i64) -> i64 {
    unsafe { syscall(num, a0, a1, a2, a3, a4, a5) }
}

/// Phase 0 test hook: the Swift hello Mach-O imports this symbol.
#[no_mangle] pub extern "C" fn dw_print_hello() {
    let msg = b"hello darwin from swift mach-o\n";
    unsafe { c_write(1, msg.as_ptr(), msg.len()); }
}

/// Table of exported Darwin symbols for the loader's resolver.
pub fn symbol_table() -> Vec<(&'static str, usize)> {
    vec![
        ("_write", _write as usize),
        ("_exit", _exit as usize),
        ("_mmap", _mmap as usize),
        ("_mprotect", _mprotect as usize),
        ("_malloc", _malloc as usize),
        ("_free", _free as usize),
        ("_calloc", _calloc as usize),
        ("_realloc", _realloc as usize),
        ("_memcpy", _memcpy as usize),
        ("_memmove", _memmove as usize),
        ("_memset", _memset as usize),
        ("_memcmp", _memcmp as usize),
        ("_strlen", _strlen as usize),
        ("_abort", _abort as usize),
        ("_getpid", _getpid as usize),
        ("_clock_gettime", _clock_gettime as usize),
        ("_sched_yield", _sched_yield as usize),
        ("_syscall", _syscall as usize),
        ("dw_print_hello", dw_print_hello as usize),
        ("_dw_print_hello", dw_print_hello as usize),
    ]
}
