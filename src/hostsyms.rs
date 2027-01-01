//! hostsyms — the host symbol table darwinserver resolves guest imports to
//! (the no_std equivalent of the Rust libSystem tables in the host-dev
//! `crates/rt` runner).
//!
//! Implemented so far (enough for the first C guest probe):
//!   * `memset`, `strlen`, `getenv`, `__stack_chk_fail`, `__stack_chk_guard`,
//!     `dyld_stub_binder`;
//!   * `printf` via a real SysV varargs trampoline (global_asm!): the six
//!     integer/pointer args are spilled into a `[u64; 6]` array and formatted
//!     into the easyos console (`easyrt::console_write`).
//!
//! The table is `alloc::collections::BTreeMap<&'static str, u64>` (the same
//! `HashMap` alias dyld uses is a hashbrown map, but a BTreeMap is enough for
//! the symbol lookup and needs no hashing at startup).
use alloc::format;
use alloc::string::String;
use alloc::vec::Vec;
use easyrt as e;

pub type SymMap = darwulator_dyld::HashMap<String, u64>;

// ---- C varargs trampoline for printf ---------------------------------------

core::arch::global_asm!(
    ".text",
    ".globl dw_host_printf_tramp",
    "dw_host_printf_tramp:",
    "push rbp",
    "mov rbp, rsp",
    "sub rsp, 80",
    // spill the six SysV argument registers (rdi = fmt, rsi..r9 = args)
    "mov [rsp], rdi",
    "mov [rsp+8], rsi",
    "mov [rsp+16], rdx",
    "mov [rsp+24], rcx",
    "mov [rsp+32], r8",
    "mov [rsp+40], r9",
    // rdi = fmt, rsi = &args[0]
    "mov rdi, [rsp]",
    "lea rsi, [rsp+8]",
    "call dw_host_printf_impl",
    "mov rsp, rbp",
    "pop rbp",
    "ret",
);

extern "C" {
    fn dw_host_printf_tramp();
}

/// Called from the trampoline: `fmt` plus the five varargs words (rsi..r9).
#[no_mangle]
pub extern "C" fn dw_host_printf_impl(fmt: *const u8, args: *const u64) -> i32 {
    if fmt.is_null() { return -1; }
    let f = unsafe { cstr_bytes(fmt) };
    let mut a = [0u64; 5];
    if !args.is_null() {
        for i in 0..5 { a[i] = unsafe { *args.add(i) }; }
    }
    let s = format_printf(&f, &a);
    e::console_write(s.as_bytes());
    s.len() as i32
}

/// Format a printf-style string.  `args[0..5]` are the varargs after the
/// format pointer (rsi..r9); arguments beyond the fifth would be on the stack
/// (not used by the current probes).
pub fn format_printf(fmt: &[u8], args: &[u64; 5]) -> String {
    let mut out = String::new();
    let mut i = 0usize;
    let mut ai = 0usize;
    while i < fmt.len() {
        if fmt[i] != b'%' { out.push(fmt[i] as char); i += 1; continue; }
        i += 1;
        if i < fmt.len() && fmt[i] == b'%' { out.push('%'); i += 1; continue; }
        let mut l = 0;
        while i < fmt.len() && (fmt[i] == b'l' || fmt[i] == b'z') { l += 1; i += 1; }
        if i >= fmt.len() { break; }
        let c = fmt[i]; i += 1;
        match c {
            b'd' | b'i' | b'u' | b'x' | b'X' | b'p' => {
                let v = if ai < 5 { args[ai] } else { 0 }; ai += 1;
                let s = match c {
                    b'd' | b'i' => format!("{}", v as i64),
                    b'u' => format!("{}", v),
                    b'x' => format!("{:x}", v),
                    b'X' => format!("{:X}", v),
                    _ => format!("0x{:x}", v),
                };
                let _ = l;
                out.push_str(&s);
            }
            b's' => {
                let p = if ai < 5 { args[ai] as *const u8 } else { core::ptr::null() }; ai += 1;
                if !p.is_null() {
                    let b = unsafe { cstr_bytes(p) };
                    out.push_str(core::str::from_utf8(&b).unwrap_or("?"));
                } else { out.push_str("(null)"); }
            }
            b'c' => {
                let v = if ai < 5 { args[ai] } else { 0 }; ai += 1;
                out.push((v & 0xff) as u8 as char);
            }
            _ => { out.push('%'); out.push(c as char); }
        }
    }
    out
}

unsafe fn cstr_bytes(p: *const u8) -> Vec<u8> {
    let mut v = Vec::new();
    let mut i = 0usize;
    while *p.add(i) != 0 { v.push(*p.add(i)); i += 1; }
    v
}

// ---- plain libc symbols ----------------------------------------------------

pub extern "C" fn host_strlen(s: *const u8) -> usize {
    if s.is_null() { return 0; }
    let mut n = 0usize;
    unsafe { while *s.add(n) != 0 { n += 1; } }
    n
}

pub extern "C" fn host_memset(dst: *mut u8, c: i32, n: usize) -> *mut u8 {
    if !dst.is_null() { unsafe { core::ptr::write_bytes(dst, c as u8, n); } }
    dst
}

pub extern "C" fn host_memcpy(dst: *mut u8, src: *const u8, n: usize) -> *mut u8 {
    if !dst.is_null() && !src.is_null() { unsafe { core::ptr::copy_nonoverlapping(src, dst, n); } }
    dst
}

pub extern "C" fn host_getenv(name: *const u8) -> *mut u8 {
    if name.is_null() { return core::ptr::null_mut(); }
    let mut want: Vec<u8> = unsafe { cstr_bytes(name) };
    want.push(b'=');
    let mut buf = [0u8; 256];
    for i in 0..64usize {
        let n = easy_svc::startup::env(i, &mut buf);
        if n == 0 { break; }
        let ent = &buf[..n];
        if ent.len() > want.len() && ent.starts_with(&want) {
            let mut v = ent[want.len()..].to_vec();
            v.push(0);
            let b = v.into_boxed_slice();
            let p = b.as_ptr() as *mut u8;
            core::mem::forget(b);
            return p;
        }
    }
    core::ptr::null_mut()
}

pub extern "C" fn host_stack_chk_fail() -> ! {
    e::console_write(b"[darwinserver] stack smashing detected\n");
    e::exit(1)
}

/// `__stack_chk_guard` is a data symbol (the canary); expose a static u64.
#[no_mangle]
pub static mut dw_host_stack_chk_guard: u64 = 0x5a5a_5a5a_5a5a_5a5a;

pub extern "C" fn host_stub_binder() -> ! {
    e::console_write(b"[darwinserver] dyld_stub_binder called\n");
    e::exit(1)
}

/// `dw_xpc_call(name, req, req_len, buf, cap)` — the AF_UNIX framed XPC
/// transport (same semantics as the host-dev libsystem version; implemented
/// here over easyos `easyrt` syscalls / netd).  For the first migration slice
/// the socket path is unavailable inside the QEMU zone, so this returns -1
/// (the guest probe then prints `client=call=-1 reply=` and exits normally).
pub extern "C" fn host_dw_xpc_call(name: *const u8, _req: *const u8, _req_len: usize, _buf: *mut u8, _cap: usize) -> i32 {
    if !name.is_null() {
        let n = unsafe { cstr_bytes(name) };
        let _ = n;
    }
    -1
}

/// Build the host symbol table (names include the Mach-O leading underscore).
pub fn build() -> SymMap {
    let mut m = SymMap::new();
    let mut add = |n: &str, a: u64| { m.insert(String::from(n), a); };
    add("_printf", dw_host_printf_tramp as *const () as u64);
    add("printf", dw_host_printf_tramp as *const () as u64);
    add("_memset", host_memset as *const () as u64);
    add("memset", host_memset as *const () as u64);
    add("_memcpy", host_memcpy as *const () as u64);
    add("memcpy", host_memcpy as *const () as u64);
    add("_strlen", host_strlen as *const () as u64);
    add("strlen", host_strlen as *const () as u64);
    add("_getenv", host_getenv as *const () as u64);
    add("getenv", host_getenv as *const () as u64);
    add("___stack_chk_fail", host_stack_chk_fail as *const () as u64);
    add("__stack_chk_fail", host_stack_chk_fail as *const () as u64);
    add("___stack_chk_guard", core::ptr::addr_of!(dw_host_stack_chk_guard) as u64);
    add("__stack_chk_guard", core::ptr::addr_of!(dw_host_stack_chk_guard) as u64);
    add("dyld_stub_binder", host_stub_binder as *const () as u64);
    add("_dw_xpc_call", host_dw_xpc_call as *const () as u64);
    add("dw_xpc_call", host_dw_xpc_call as *const () as u64);
    m
}
