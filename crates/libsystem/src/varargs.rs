#![allow(dead_code, improper_ctypes_definitions, clashing_extern_declarations, unused_imports, dangling_pointers_from_locals)]
//! C variadic printf-family bridges: x86_64 SysV va_list constructed in asm,
//! formatted through the host glibc vsnprintf (same SysV va_list layout).

use core::ffi::c_void;

extern "C" {
    fn vsnprintf(buf: *mut u8, n: usize, fmt: *const u8, ap: *mut c_void) -> i32;
    fn vsscanf(s: *const u8, fmt: *const u8, ap: *mut c_void) -> i32;
    fn write(fd: i32, buf: *const u8, len: usize) -> isize;
    fn malloc(n: usize) -> *mut u8;
    fn free(p: *mut u8);
}

core::arch::global_asm!(
    ".text",
    ".macro DW_VA_PROLOGUE named",
    "push rbp",
    "mov rbp, rsp",
    "sub rsp, 240",
    "mov [rsp+32], rdi",
    "mov [rsp+40], rsi",
    "mov [rsp+48], rdx",
    "mov [rsp+56], rcx",
    "mov [rsp+64], r8",
    "mov [rsp+72], r9",
    "test al, al",
    "jz 9f",
    "movaps [rsp+80], xmm0",
    "movaps [rsp+96], xmm1",
    "movaps [rsp+112], xmm2",
    "movaps [rsp+128], xmm3",
    "movaps [rsp+144], xmm4",
    "movaps [rsp+160], xmm5",
    "movaps [rsp+176], xmm6",
    "movaps [rsp+192], xmm7",
    "9:",
    "mov dword ptr [rsp], 8*\\named",
    "mov dword ptr [rsp+4], 48",
    "lea rax, [rbp+16]",
    "mov [rsp+8], rax",
    "lea rax, [rsp+32]",
    "mov [rsp+16], rax",
    ".endm",
    ".macro DW_VA_EPILOGUE",
    "mov rsp, rbp",
    "pop rbp",
    "ret",
    ".endm",

    ".globl dw_snprintf_tramp",
    "dw_snprintf_tramp:",
    "DW_VA_PROLOGUE 3",
    "mov rcx, rsp",
    "call dw_snprintf_impl",
    "DW_VA_EPILOGUE",

    ".globl dw_fprintf_tramp",
    "dw_fprintf_tramp:",
    "DW_VA_PROLOGUE 2",
    "mov rdx, rsp",
    "call dw_fprintf_impl",
    "DW_VA_EPILOGUE",

    ".globl dw_asprintf_tramp",
    "dw_asprintf_tramp:",
    "DW_VA_PROLOGUE 2",
    "mov rdx, rsp",
    "call dw_asprintf_impl",
    "DW_VA_EPILOGUE",

    ".globl dw_sscanf_tramp",
    "dw_sscanf_tramp:",
    "DW_VA_PROLOGUE 2",
    "mov rdx, rsp",
    "call dw_sscanf_impl",
    "DW_VA_EPILOGUE",

    ".globl dw_printf_tramp",
    "dw_printf_tramp:",
    "DW_VA_PROLOGUE 1",
    "mov rsi, rsp",
    "call dw_printf_impl",
    "DW_VA_EPILOGUE",

    ".globl dw_sprintf_tramp",
    "dw_sprintf_tramp:",
    "DW_VA_PROLOGUE 2",
    "mov rdx, rsp",
    "call dw_sprintf_impl",
    "DW_VA_EPILOGUE",

    // __snprintf_chk(buf, maxlen, flag, dstlen, fmt, ...)
    ".globl dw_snprintf_chk_tramp",
    "dw_snprintf_chk_tramp:",
    "DW_VA_PROLOGUE 5",
    "mov r9, rsp",
    "call dw_snprintf_chk_impl",
    "DW_VA_EPILOGUE",

    ".globl dw_snprintf_l_tramp",
    "dw_snprintf_l_tramp:",
    "DW_VA_PROLOGUE 5",
    "mov r9, rsp",
    "call dw_snprintf_l_impl",
    "DW_VA_EPILOGUE",

    ".globl dw_sscanf_l_tramp",
    "dw_sscanf_l_tramp:",
    "DW_VA_PROLOGUE 3",
    "mov rcx, rsp",
    "call dw_sscanf_l_impl",
    "DW_VA_EPILOGUE",

    ".globl dw_asprintf_l_tramp",
    "dw_asprintf_l_tramp:",
    "DW_VA_PROLOGUE 3",
    "mov rcx, rsp",
    "call dw_asprintf_l_impl",
    "DW_VA_EPILOGUE",

    ".globl dw_swprintf_tramp",
    "dw_swprintf_tramp:",
    "DW_VA_PROLOGUE 4",
    "mov rcx, rsp",
    "call dw_swprintf_impl",
    "DW_VA_EPILOGUE",
);

extern "C" {
    fn vswprintf(buf: *mut i32, n: usize, fmt: *const i32, ap: *mut c_void) -> i32;
    pub fn dw_snprintf_tramp();
    pub fn dw_fprintf_tramp();
    pub fn dw_asprintf_tramp();
    pub fn dw_sscanf_tramp();
    pub fn dw_printf_tramp();
    pub fn dw_sprintf_tramp();
    pub fn dw_snprintf_chk_tramp();
}

/// __snprintf_chk(dst, dstlen, flag, os_len, fmt, ...): fortify variant of
/// snprintf; ignores the extra flag/os_len arguments.
#[no_mangle] pub unsafe extern "C" fn dw_snprintf_chk_impl(dst: *mut u8, dstlen: usize, _flag: i32, _os_len: usize, fmt: *const u8, va: *mut c_void) -> i32 {
    vsnprintf(dst, dstlen, fmt, va)
}

/// `sprintf(buf, fmt, ...)`: vsnprintf into a 4 KiB temp then copy (safe for
/// the formats libduktape uses).
#[no_mangle] pub unsafe extern "C" fn dw_sprintf_impl(buf: *mut u8, fmt: *const u8, va: *mut c_void) -> i32 {
    let mut tmp = [0u8; 4096];
    let n = vsnprintf(tmp.as_mut_ptr(), tmp.len(), fmt, va);
    if n < 0 { return n; }
    let len = (n as usize).min(tmp.len() - 1);
    core::ptr::copy_nonoverlapping(tmp.as_ptr(), buf, len);
    *buf.add(len) = 0;
    n
}

pub fn fd_of(stream: *mut u8) -> i32 {
    crate::libc_extra::dw_file_fd(stream)
}

#[no_mangle]
pub unsafe extern "C" fn dw_snprintf_impl(buf: *mut u8, n: usize, fmt: *const u8, va: *mut c_void) -> i32 {
    vsnprintf(buf, n, fmt, va)
}

pub unsafe fn format_to(fmt: *const u8, va: *mut c_void) -> Option<(*mut u8, usize)> {
    let mut cap = 512usize;
    loop {
        let p = malloc(cap);
        if p.is_null() { return None; }
        let n = vsnprintf(p, cap, fmt, va);
        if n < 0 { free(p); return None; }
        if (n as usize) < cap { return Some((p, n as usize)); }
        free(p);
        cap = (n as usize) + 1;
        if cap > 1 << 22 { return None; }
    }
}

#[no_mangle]
pub unsafe extern "C" fn dw_fprintf_impl(stream: *mut u8, fmt: *const u8, va: *mut c_void) -> i32 {
    let fd = fd_of(stream);
    // vfprintf reuses the va_list; copy it so the caller's list stays valid.
    let mut copy = [0u8; 24];
    core::ptr::copy_nonoverlapping(va as *const u8, copy.as_mut_ptr(), 24);
    match format_to(fmt, copy.as_mut_ptr() as *mut c_void) {
        Some((p, n)) => { write(fd, p, n); free(p); n as i32 }
        None => -1,
    }
}

#[no_mangle]
pub unsafe extern "C" fn dw_asprintf_impl(out: *mut *mut u8, fmt: *const u8, va: *mut c_void) -> i32 {
    let mut copy = [0u8; 24];
    core::ptr::copy_nonoverlapping(va as *const u8, copy.as_mut_ptr(), 24);
    match format_to(fmt, copy.as_mut_ptr() as *mut c_void) {
        Some((p, n)) => {
            let r = malloc(n + 1);
            if r.is_null() { free(p); *out = core::ptr::null_mut(); return -1; }
            core::ptr::copy_nonoverlapping(p, r, n);
            *r.add(n) = 0;
            free(p);
            *out = r;
            n as i32
        }
        None => { *out = core::ptr::null_mut(); -1 }
    }
}

#[no_mangle]
pub unsafe extern "C" fn dw_sscanf_impl(s: *const u8, fmt: *const u8, va: *mut c_void) -> i32 {
    let mut copy = [0u8; 24];
    core::ptr::copy_nonoverlapping(va as *const u8, copy.as_mut_ptr(), 24);
    vsscanf(s, fmt, copy.as_mut_ptr() as *mut c_void)
}

#[no_mangle]
pub unsafe extern "C" fn dw_printf_impl(fmt: *const u8, va: *mut c_void) -> i32 {
    let mut copy = [0u8; 24];
    core::ptr::copy_nonoverlapping(va as *const u8, copy.as_mut_ptr(), 24);
    match format_to(fmt, copy.as_mut_ptr() as *mut c_void) {
        Some((p, n)) => { write(1, p, n); free(p); n as i32 }
        None => -1,
    }
}

#[no_mangle]
pub unsafe extern "C" fn dw_vsnprintf_impl(buf: *mut u8, n: usize, fmt: *const u8, va: *mut c_void) -> i32 {
    if va.is_null() { return -1; }
    vsnprintf(buf, n, fmt, va)
}

#[no_mangle]
pub unsafe extern "C" fn dw_vfprintf_impl(stream: *mut u8, fmt: *const u8, va: *mut c_void) -> i32 {
    if va.is_null() { return -1; }
    dw_fprintf_impl(stream, fmt, va)
}

#[no_mangle]
pub unsafe extern "C" fn dw_snprintf_l_impl(buf: *mut u8, n: usize, fmt: *const u8, _loc: *mut u8, va: *mut c_void) -> i32 {
    let mut copy = [0u8; 24];
    core::ptr::copy_nonoverlapping(va as *const u8, copy.as_mut_ptr(), 24);
    vsnprintf(buf, n, fmt, copy.as_mut_ptr() as *mut c_void)
}
#[no_mangle]
pub unsafe extern "C" fn dw_sscanf_l_impl(s: *const u8, fmt: *const u8, _loc: *mut u8, va: *mut c_void) -> i32 {
    let mut copy = [0u8; 24];
    core::ptr::copy_nonoverlapping(va as *const u8, copy.as_mut_ptr(), 24);
    vsscanf(s, fmt, copy.as_mut_ptr() as *mut c_void)
}
#[no_mangle]
pub unsafe extern "C" fn dw_asprintf_l_impl(out: *mut *mut u8, fmt: *const u8, _loc: *mut u8, va: *mut c_void) -> i32 {
    let mut copy = [0u8; 24];
    core::ptr::copy_nonoverlapping(va as *const u8, copy.as_mut_ptr(), 24);
    dw_asprintf_impl(out, fmt, copy.as_mut_ptr() as *mut c_void)
}
#[no_mangle]
pub unsafe extern "C" fn dw_swprintf_impl(buf: *mut u8, n: usize, fmt: *const i32, va: *mut c_void) -> i32 {
    let mut copy = [0u8; 24];
    core::ptr::copy_nonoverlapping(va as *const u8, copy.as_mut_ptr(), 24);
    vswprintf(buf as *mut i32, n, fmt, copy.as_mut_ptr() as *mut c_void)
}
