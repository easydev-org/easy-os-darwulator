//! Darwin thread-local variable descriptors (Mach-O __thread_vars / __tlv_bootstrap).
#![allow(non_snake_case)]
use core::sync::atomic::{AtomicUsize, Ordering};
use std::collections::HashMap;
use std::sync::Mutex;

#[derive(Clone, Copy)]
struct TlvImage {
    desc_base: usize,
    desc_count: usize,
    init: usize,
    size: usize,
}

static REGISTRY: Mutex<Vec<TlvImage>> = Mutex::new(Vec::new());
static NEXT_KEY: AtomicUsize = AtomicUsize::new(1);

thread_local! {
    static BLOCKS: std::cell::RefCell<HashMap<usize, usize>> = std::cell::RefCell::new(HashMap::new());
}

#[no_mangle]
pub extern "C" fn dw_tlv_register(desc_base: usize, desc_count: usize, init: usize, size: usize) {
    if desc_count == 0 || size == 0 { return; }
    let mut r = REGISTRY.lock().unwrap();
    r.push(TlvImage { desc_base, desc_count, init, size });
}

/// Darwin TLV accessor: the compiler treats this call like a load and keeps
/// values in caller-saved registers across it, so preserve them all.
core::arch::global_asm!(
    ".text",
    ".globl __tlv_bootstrap",
    "__tlv_bootstrap:",
    "push rdi",
    "push rsi",
    "push rdx",
    "push rcx",
    "push r8",
    "push r9",
    "push r10",
    "push r11",
    "sub rsp, 8",
    "call dw_tlv_bootstrap_impl",
    "add rsp, 8",
    "pop r11",
    "pop r10",
    "pop r9",
    "pop r8",
    "pop rcx",
    "pop rdx",
    "pop rsi",
    "pop rdi",
    "ret",
);

pub fn bootstrap_addr() -> usize {
    extern "C" { fn __tlv_bootstrap(desc: *mut u64) -> *mut u8; }
    __tlv_bootstrap as *const () as usize
}

#[no_mangle]
pub extern "C" fn dw_tlv_bootstrap_impl(desc: *mut u64) -> *mut u8 {
    if desc.is_null() { return core::ptr::null_mut(); }
    let d = desc as usize;
    let img = {
        let r = REGISTRY.lock().unwrap();
        r.iter().find(|i| d >= i.desc_base && d < i.desc_base + i.desc_count * 24).copied()
    };
    let Some(img) = img else { return core::ptr::null_mut(); };
    let base = BLOCKS.with(|b| {
        let mut m = b.borrow_mut();
        if let Some(&p) = m.get(&img.desc_base) { return p; }
        let p = unsafe { malloc(img.size) as usize };
        if p == 0 { return 0; }
        unsafe {
            core::ptr::write_bytes(p as *mut u8, 0, img.size);
            if img.init != 0 {
                core::ptr::copy_nonoverlapping(img.init as *const u8, p as *mut u8, img.size);
            }
        }
        m.insert(img.desc_base, p);
        p
    });
    if base == 0 { return core::ptr::null_mut(); }
    let offset = unsafe { *desc.add(2) } as usize;
    (base + offset) as *mut u8
}

extern "C" { fn malloc(n: usize) -> *mut u8; }


// ---- thread_local destructors (__tlv_atexit) ----
thread_local! {
    static DTORS: std::cell::RefCell<Vec<(usize, usize)>> = std::cell::RefCell::new(Vec::new());
}

#[no_mangle]
pub extern "C" fn __tlv_atexit(dtor: usize, obj: usize) {
    if dtor != 0 { DTORS.with(|d| d.borrow_mut().push((dtor, obj))); }
}

/// Run and clear the current thread's registered thread_local destructors.
pub fn run_tlv_dtors() {
    loop {
        let item = DTORS.with(|d| d.borrow_mut().pop());
        match item {
            Some((f, o)) if f != 0 => unsafe {
                let cb: extern "C" fn(usize) = core::mem::transmute(f);
                cb(o);
            },
            _ => break,
        }
    }
}
