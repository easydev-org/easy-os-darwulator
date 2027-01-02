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
                // C printf: without a length modifier, int = 32-bit (sign-extended
                // for %d/%i) and unsigned = 32-bit; with l/ll it is 64-bit.
                let s = match c {
                    b'd' | b'i' => if l >= 1 { format!("{}", v as i64) } else { format!("{}", v as i32) },
                    b'u' => if l >= 1 { format!("{}", v) } else { format!("{}", v as u32) },
                    b'x' => if l >= 1 { format!("{:x}", v) } else { format!("{:x}", v as u32) },
                    b'X' => if l >= 1 { format!("{:X}", v) } else { format!("{:X}", v as u32) },
                    _ => format!("0x{:x}", v),
                };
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

/// Guest-side trampoline page: each host function becomes a 8-byte stub
/// `mov eax, HOST_CALL_BASE + idx; syscall; ret` that traps into our fault
/// endpoint (the guest runs in its own VSpace, so it cannot call host code
/// directly).
pub const HOST_CALL_BASE: u64 = 0x4457_0000;
pub const HOST_STUB_VA: u64 = 0x7000_2000_0000;
pub const HOST_DATA_VA: u64 = 0x7000_2000_1000;

pub const HC_PRINTF: u64 = 0;
pub const HC_MEMSET: u64 = 1;
pub const HC_MEMCPY: u64 = 2;
pub const HC_STRLEN: u64 = 3;
pub const HC_GETENV: u64 = 4;
pub const HC_XPC_CALL: u64 = 5;
pub const HC_STACK_CHK_FAIL: u64 = 6;

/// Fill the guest stub page (16-byte aligned stubs) with the host-call
/// trampolines; returns the guest VAs for each call.
pub fn write_stubs(page: *mut u8) -> [u64; 7] {
    let mut out = [0u64; 7];
    for i in 0..7u64 {
        let off = (i as usize) * 16;
        let imm = (HOST_CALL_BASE + i) as u32;
        unsafe {
            *page.add(off) = 0xb8; // mov eax, imm32
            let imm_bytes = imm.to_le_bytes();
            for k in 0..4 { *page.add(off + 1 + k) = imm_bytes[k]; }
            *page.add(off + 5) = 0x0f; // syscall
            *page.add(off + 6) = 0x05;
            *page.add(off + 7) = 0xc3; // ret
        }
        out[i as usize] = HOST_STUB_VA + off as u64;
    }
    out
}

/// Write the guest entry trampoline at HOST_STUB_VA + 0x800:
///   mov rax, <main_entry>; call rax; mov rdi, rax; mov eax, 0x2000001; syscall; hlt
/// so that when `main` returns, the guest calls Darwin exit(rc) cleanly.
pub fn write_entry_trampoline(page: *mut u8, main_entry: u64) -> u64 {
    let off = 0x800usize;
    let mut code: alloc::vec::Vec<u8> = alloc::vec::Vec::new();
    code.extend_from_slice(&[0x48, 0xb8]); // movabs rax, imm64
    code.extend_from_slice(&main_entry.to_le_bytes());
    code.extend_from_slice(&[0xff, 0xd0]); // call rax
    code.extend_from_slice(&[0x48, 0x89, 0xc7]); // mov rdi, rax
    code.extend_from_slice(&[0xb8, 0x01, 0x00, 0x00, 0x02]); // mov eax, 0x2000001 (SYS_exit)
    code.extend_from_slice(&[0x0f, 0x05]); // syscall
    code.push(0xf4); // hlt
    unsafe { for (i, b) in code.iter().enumerate() { *page.add(off + i) = *b; } }
    HOST_STUB_VA + off as u64
}

/// Build the host symbol table (names include the Mach-O leading underscore).
pub fn build() -> SymMap {
    let mut m = SymMap::new();
    let mut add = |n: &str, a: u64| { m.insert(String::from(n), a); };
    add("_printf", dw_host_printf_tramp as *const () as u64);
    add("printf", dw_host_printf_tramp as *const () as u64);
    add("_fprintf", crate::hostlibc::fprintf_tramp as *const () as u64);
    add("fprintf", crate::hostlibc::fprintf_tramp as *const () as u64);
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

/// Guest-VSpace symbol table: host functions resolve to the trampoline stubs
/// in the guest stub page (HOST_STUB_VA), data (`__stack_chk_guard`) to the
/// guest data page (HOST_DATA_VA).
///
/// For the real libswiftCore/libc++ load (many imports), the host function
/// table is `build()` merged with `crate::hostlibc` + `darwulator_objc`; their
/// code runs in darwinserver's address space and is reachable from the guest
/// because every guest page is mapped into our VSpace (the guest cannot call
/// host code directly, so those entries are *addresses* resolved at load time
/// and the guest only ever jumps to them when the page is executable in our
/// VSpace — the Swift runtime runs its code in the guest VSpace, so host
/// symbols are called via the stub trampolines only for the C probe).
pub fn build_guest(stubs: &[u64; 7]) -> SymMap {
    let mut m = build();
    let mut add = |n: &str, a: u64| { m.insert(String::from(n), a); };
    add("_printf", stubs[HC_PRINTF as usize]); add("printf", stubs[HC_PRINTF as usize]);
    add("_memset", stubs[HC_MEMSET as usize]); add("memset", stubs[HC_MEMSET as usize]);
    add("_memcpy", stubs[HC_MEMCPY as usize]); add("memcpy", stubs[HC_MEMCPY as usize]);
    add("_strlen", stubs[HC_STRLEN as usize]); add("strlen", stubs[HC_STRLEN as usize]);
    add("_getenv", stubs[HC_GETENV as usize]); add("getenv", stubs[HC_GETENV as usize]);
    add("_dw_xpc_call", stubs[HC_XPC_CALL as usize]); add("dw_xpc_call", stubs[HC_XPC_CALL as usize]);
    add("___stack_chk_fail", stubs[HC_STACK_CHK_FAIL as usize]); add("__stack_chk_fail", stubs[HC_STACK_CHK_FAIL as usize]);
    add("___stack_chk_guard", HOST_DATA_VA); add("__stack_chk_guard", HOST_DATA_VA);
    add("dyld_stub_binder", stubs[HC_STACK_CHK_FAIL as usize]);
    m
}

/// Full host symbol table for a real guest (libswiftCore/libc++): the no_std
/// `hostlibc` + `darwulator_objc` implementations, plus the C transport stubs.
pub fn build_full(stubs: &[u64; 7]) -> SymMap {
    let mut m = build();
    // hostlibc symbols are exported by `#[no_mangle]` in the same binary; we
    // enumerate them explicitly through a helper table built in hostlibc.rs.
    for (n, a) in crate::hostlibc::symbol_table() { m.insert(String::from(n), a as u64); }
    for (n, a) in darwulator_objc::symbol_table() { m.insert(String::from(n), a as u64); }
    // C transport stubs override for the C probe.
    let mut add = |n: &str, a: u64| { m.insert(String::from(n), a); };
    add("_printf", stubs[HC_PRINTF as usize]); add("printf", stubs[HC_PRINTF as usize]);
    add("_memset", stubs[HC_MEMSET as usize]); add("memset", stubs[HC_MEMSET as usize]);
    add("_memcpy", stubs[HC_MEMCPY as usize]); add("memcpy", stubs[HC_MEMCPY as usize]);
    add("_strlen", stubs[HC_STRLEN as usize]); add("strlen", stubs[HC_STRLEN as usize]);
    add("_getenv", stubs[HC_GETENV as usize]); add("getenv", stubs[HC_GETENV as usize]);
    add("_dw_xpc_call", stubs[HC_XPC_CALL as usize]); add("dw_xpc_call", stubs[HC_XPC_CALL as usize]);
    add("___stack_chk_fail", stubs[HC_STACK_CHK_FAIL as usize]); add("__stack_chk_fail", stubs[HC_STACK_CHK_FAIL as usize]);
    add("___stack_chk_guard", HOST_DATA_VA); add("__stack_chk_guard", HOST_DATA_VA);
    add("dyld_stub_binder", stubs[HC_STACK_CHK_FAIL as usize]);
    m
}

/// Dispatch a guest host-call trap (`nr` = HOST_CALL_BASE + idx) with the
/// guest's argument words; the guest runs in its own VSpace but every guest
/// page is also mapped into our VSpace at the same VA, so pointers are direct.
pub fn dispatch_host_call(nr: u64, args: &[u64; 6]) -> i64 {
    match nr - HOST_CALL_BASE {
        HC_PRINTF => {
            let fmt = args[0] as *const u8;
            let rest = [args[1], args[2], args[3], args[4], args[5]];
            let f = unsafe { cstr_bytes(fmt) };
            let s = format_printf(&f, &rest);
            e::console_write(s.as_bytes());
            s.len() as i64
        }
        HC_MEMSET => { host_memset(args[0] as *mut u8, args[1] as i32, args[2] as usize) as i64 }
        HC_MEMCPY => { host_memcpy(args[0] as *mut u8, args[1] as *const u8, args[2] as usize) as i64 }
        HC_STRLEN => host_strlen(args[0] as *const u8) as i64,
        HC_GETENV => host_getenv(args[0] as *const u8) as i64,
        HC_XPC_CALL => -1,
        HC_STACK_CHK_FAIL => { e::console_write(b"[guest] stack smashing detected\n"); e::exit(1) }
        _ => -1,
    }
}


/// Host symbol table for a real Swift guest loaded in-process (the easyos
/// counterpart of the host-dev `crates/rt` `host_symbols()`): hostlibc +
/// objc + unwind + the C transport helpers, plus generic stubs for the
/// Darwin symbols libswiftCore/libc++ import but never call on this path.
pub fn build_host() -> SymMap {
    let mut m = SymMap::new();
    darwulator_corefoundation::init();
    for (n, a) in crate::hostlibc::symbol_table() { m.insert(String::from(n), a as u64); }
    for (n, a) in darwulator_objc::symbol_table() { m.insert(String::from(n), a as u64); }
    for (n, a) in darwulator_corefoundation::symbol_table() { m.insert(String::from(n), a as u64); }
    // soft-float Rust -> SSE guest ABI shims for CF entries taking/returning f64
    for (n, a) in crate::hostlibc::cf_abi_shims() { m.insert(String::from(n), a as u64); }
    // Window server (no_std port of crates/libsystem/src/winsrv.rs): Mach-O
    // imports appear as `_dw_ws_*` (leading underscore added by the loader).
    for (n, a) in crate::winsrv::symbol_table() {
        m.insert(format!("_{}", n), a as u64);
        m.insert(String::from(n), a as u64);
    }
    m.insert(String::from("__dw_generic_fallback"), crate::hostlibc::host_generic_stub as *const () as u64);
    // dw_objc_msg*/dw_objc_isKindOf/dw_objc_className/dw_objc_alloc_init are
    // exported by the objc crate with their C names; Mach-O code refers to
    // them as `_dw_objc_*` (one extra underscore) — add those aliases too.
    for (n, a) in darwulator_objc::symbol_table() {
        if n.starts_with("dw_objc_") { m.insert(String::from("_") + n, a as u64); }
    }
    m.insert(String::from("___bzero"), crate::hostlibc::___bzero as *const () as u64);
    m.insert(String::from("__bzero"), crate::hostlibc::___bzero as *const () as u64);
    m.insert(String::from("_bzero"), crate::hostlibc::___bzero as *const () as u64);
    m.insert(String::from("___cxa_thread_atexit_impl"),
             crate::hostlibc::___cxa_thread_atexit_impl as *const () as u64);
    m.insert(String::from("__cxa_thread_atexit_impl"),
             crate::hostlibc::___cxa_thread_atexit_impl as *const () as u64);
    // Darwin $INODE64 / $DARWIN_EXTSN variant symbols resolve to the base
    // name via VmmHost's `$` stripping; make sure `_stat$INODE64` etc. also
    // resolve to the unsuffixed entries (dynamic resolver falls back on '$'
    // split, so adding `_stat` suffices).
    m.entry(String::from("_stat")).or_insert(crate::hostlibc::stat_stub as *const () as u64);
    m.entry(String::from("stat")).or_insert(crate::hostlibc::stat_stub as *const () as u64);
    m.entry(String::from("_lstat")).or_insert(crate::hostlibc::stat_stub as *const () as u64);
    m.entry(String::from("_fstat")).or_insert(crate::hostlibc::stat_stub as *const () as u64);
    for n in crate::hostlibc::GENERIC_STUB_SYMS {
        m.entry(String::from(*n)).or_insert(crate::hostlibc::host_generic_stub as *const () as u64);
        if let Some(rest) = n.strip_prefix('_') {
            m.entry(String::from(rest)).or_insert(crate::hostlibc::host_generic_stub as *const () as u64);
        }
    }
    // C transport helpers (fd1/2 console, process ids, stack guard).
    let mut add = |n: &str, a: u64| { m.insert(String::from(n), a); };
    add("_printf", dw_host_printf_tramp as *const () as u64);
    add("printf", dw_host_printf_tramp as *const () as u64);
    add("_dw_xpc_call", host_dw_xpc_call as *const () as u64);
    add("dw_xpc_call", host_dw_xpc_call as *const () as u64);
    add("dyld_stub_binder", host_stub_binder as *const () as u64);
    m
}
