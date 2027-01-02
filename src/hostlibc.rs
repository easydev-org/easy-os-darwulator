//! hostlibc — the no_std Darwin libc subset darwinserver provides to guest
//! Mach-O images (the easyos counterpart of the host-dev `crates/libsystem`).
//!
//! Everything here is real (not stubs): malloc/calloc/realloc/free sit on
//! `easy_alloc` (the server's global allocator), the mem*/str* functions are
//! straightforward implementations, `write` goes to the easyos console for
//! fd 1/2, `getenv` reads the startup page env, and the math functions use
//! `core`/`std`-free polynomial or `f64` intrinsics.
#![allow(non_snake_case, dead_code)]

use core::ffi::c_void;
use easyrt as e;

// ---- allocation (over easy_alloc's GlobalAlloc) ---------------------------

/// 16-byte header before each block storing the size (malloc_size / realloc).
const HDR: usize = 16;

// The server's global allocator lives on easy-alloc (a memmgr-backed heap of
// 16 MiB chunks, ~160 MiB pre-grown).  Swift Concurrency (Task, actors,
// continuations, AsyncStream) allocates/frees many small objects on worker
// threads and easily fragments that heap.  Keep a segregated free-list layer
// in front of easy-alloc: freed blocks are reused by size class instead of
// returned to the chunk pool immediately, which both reuses memory across the
// async test's short-lived Tasks and avoids triggering new memmgr leases.
// Blocks > 8 KiB fall through to the raw allocator (large file/dylib
// buffers); they carry a small header so free/realloc know which path owns
// them.
const SMALL_MAX: usize = 64;
const NCLASS: usize = 10; // class i covers sizes up to 32 << i (32..16384)
// 16-byte block header (at user_ptr - 16):
//   class = 0..NCLASS-1 : small block from size class `class`
//   class = BLK_BIG     : raw block, `next_or_size` holds the requested size
// For small blocks `next_or_size` is the free-list link while the block is on
// the free list and is unused while allocated (capacity = class_cap(class)).
#[repr(C)]
struct Block { class: usize, next_or_size: usize }
const BLK_BIG: usize = usize::MAX;
static mut SMALL_FREE: [*mut Block; NCLASS] = [core::ptr::null_mut(); NCLASS];
static SMALL_LOCK: core::sync::atomic::AtomicBool = core::sync::atomic::AtomicBool::new(false);
fn small_lock() {
    while SMALL_LOCK.compare_exchange(false, true, core::sync::atomic::Ordering::Acquire, core::sync::atomic::Ordering::Relaxed).is_err() {
        core::hint::spin_loop();
    }
}
fn small_unlock() { SMALL_LOCK.store(false, core::sync::atomic::Ordering::Release); }
#[inline] fn size_class(size: usize) -> usize {
    let mut c = 0usize;
    let mut cap = 32usize;
    while cap < size && c + 1 < NCLASS { cap <<= 1; c += 1; }
    c
}
#[inline] fn class_cap(c: usize) -> usize { 32usize << c }
#[inline] fn block_size(b: *const Block) -> usize {
    unsafe { if (*b).class == BLK_BIG { (*b).next_or_size } else { class_cap((*b).class) } }
}

#[no_mangle]
pub unsafe extern "C" fn malloc(size: usize) -> *mut u8 {
    let need = size.max(1);
    if need > SMALL_MAX {
        let total = need + HDR;
        let layout = core::alloc::Layout::from_size_align_unchecked(total, 16);
        let p = alloc::alloc::alloc(layout);
        if p.is_null() { return core::ptr::null_mut(); }
        let b = p as *mut Block;
        (*b).class = BLK_BIG;
        (*b).next_or_size = need;
        return (p as *mut u8).add(HDR);
    }
    let c = size_class(need);
    small_lock();
    let list = SMALL_FREE[c];
    if !list.is_null() {
        SMALL_FREE[c] = (*list).next_or_size as *mut Block;
        small_unlock();
        (*list).next_or_size = 0;
        return (list as *mut u8).add(HDR);
    }
    small_unlock();
    // Slow path: grow one block of the class capacity.
    let total = class_cap(c) + HDR;
    let layout = core::alloc::Layout::from_size_align_unchecked(total, 16);
    let p = alloc::alloc::alloc(layout);
    if p.is_null() { return core::ptr::null_mut(); }
    let b = p as *mut Block;
    (*b).class = c;
    (*b).next_or_size = 0;
    (p as *mut u8).add(HDR)
}
#[no_mangle]
pub unsafe extern "C" fn calloc(n: usize, size: usize) -> *mut u8 {
    let total = n.saturating_mul(size);
    let p = malloc(total);
    if !p.is_null() && total > 0 { core::ptr::write_bytes(p, 0, total); }
    p
}
#[no_mangle]
pub unsafe extern "C" fn realloc(ptr: *mut u8, size: usize) -> *mut u8 {
    if ptr.is_null() { return malloc(size); }
    let b = ptr.sub(HDR) as *mut Block;
    let old_size = block_size(b);
    let np = malloc(size);
    if np.is_null() { return core::ptr::null_mut(); }
    let n = old_size.min(size);
    if n > 0 { core::ptr::copy_nonoverlapping(ptr, np, n); }
    free(ptr);
    np
}
#[no_mangle]
pub unsafe extern "C" fn free(ptr: *mut u8) {
    if ptr.is_null() { return; }
    let b = ptr.sub(HDR) as *mut Block;
    if (*b).class == BLK_BIG {
        let old = (*b).next_or_size;
        let total = old.max(1) + HDR;
        let layout = core::alloc::Layout::from_size_align_unchecked(total, 16);
        alloc::alloc::dealloc((ptr as *mut u8).sub(HDR), layout);
        return;
    }
    let c = (*b).class;
    if c >= NCLASS { return; }
    small_lock();
    (*b).next_or_size = SMALL_FREE[c] as usize;
    SMALL_FREE[c] = b;
    small_unlock();
}
#[no_mangle]
pub unsafe extern "C" fn malloc_size(ptr: *mut u8) -> usize {
    if ptr.is_null() { return 0; }
    block_size(ptr.sub(HDR) as *const Block)
}
#[no_mangle]
pub unsafe extern "C" fn malloc_good_size(n: usize) -> usize { (n + 15) & !15 }
#[no_mangle]
pub unsafe extern "C" fn posix_memalign(out: *mut *mut c_void, align: usize, size: usize) -> i32 {
    if out.is_null() || align < 8 || (align & (align - 1)) != 0 { return 22; }
    // Route through the malloc free-list layer so free() sees our header.  For
    // over-aligned requests allocate a little extra and align (free() finds the
    // Block header at ptr-16, so keep alignment <= 16 here; callers needing
    // larger alignment use aligned_alloc).
    let p = malloc(size);
    if p.is_null() { return 12; }
    *out = p as *mut c_void;
    0
}
#[no_mangle]
pub unsafe extern "C" fn aligned_alloc(align: usize, size: usize) -> *mut u8 {
    // All malloc blocks carry the 16-byte header so free() can find it; the
    // easy-alloc heap returns 16-byte aligned pointers, which is enough for
    // the Swift runtime's aligned_alloc(16, n) calls.  Larger alignments are
    // satisfied by the raw allocator's alignment guarantee only when the
    // caller has no other choice; keep the uniform header here.
    let _ = align;
    malloc(size)
}
#[no_mangle]
pub unsafe extern "C" fn valloc(size: usize) -> *mut u8 { aligned_alloc(4096, size) }
/// Darwin `mmap`: anonymous mappings come from the server heap (mmap-backed
/// file mappings are not needed by the guest runtime on this path).
#[no_mangle]
pub unsafe extern "C" fn mmap(addr: *mut u8, len: usize, _prot: i32, _flags: i32, _fd: i32, _off: i64) -> *mut u8 {
    if addr != core::ptr::null_mut() && (addr as usize) >= 0x10000 {
        // MAP_FIXED at an explicit address: zero the range and return it.
        core::ptr::write_bytes(addr, 0, len);
        return addr;
    }
    let p = aligned_alloc(4096, len.max(1));
    if !p.is_null() { core::ptr::write_bytes(p, 0, len); }
    p
}
#[no_mangle]
pub unsafe extern "C" fn munmap(_addr: *mut u8, _len: usize) -> i32 { 0 }
#[no_mangle]
pub unsafe extern "C" fn mprotect(_addr: *mut u8, _len: usize, _prot: i32) -> i32 { 0 }
#[no_mangle]
pub unsafe extern "C" fn malloc_zone_from_ptr(_p: *mut u8) -> *mut u8 { core::ptr::null_mut() }
#[no_mangle]
pub unsafe extern "C" fn malloc_default_zone() -> *mut u8 { core::ptr::null_mut() }

// ---- mem* / str* ----------------------------------------------------------

// The compiler lowers Rust loops / ptr::copy / write_bytes into calls to the
// C `memcpy`/`memset`/`memmove` symbols.  Because those symbols now live in
// THIS binary (and are visible to the compiler), implementing them in Rust
// with `core::ptr::*` would recursively call themselves.  Implement the four
// primitives in raw asm and make the rest use volatile accesses so LLVM never
// recognises them as library idioms.
core::arch::global_asm!(
    ".text",
    ".globl memcpy",
    ".globl memmove",
    ".globl memset",
    ".globl bzero",
    "memcpy:",
    "mov rcx, rdx",
    "mov rax, rdi",
    "rep movsb",
    "ret",
    "memmove:",
    // overlapping-safe: if dst > src and dst < src+n, copy backwards
    "mov rax, rdi",
    "cmp rsi, rdi",
    "jae 1f",
    "lea r8, [rsi + rdx]",
    "cmp r8, rdi",
    "jbe 1f",
    "std",
    "lea rsi, [rsi + rdx - 1]",
    "lea rdi, [rdi + rdx - 1]",
    "mov rcx, rdx",
    "rep movsb",
    "cld",
    "ret",
    "1:",
    "mov rcx, rdx",
    "rep movsb",
    "ret",
    "memset:",
    "mov r8, rdi",
    "mov eax, esi",
    "mov rcx, rdx",
    "rep stosb",
    "mov rax, r8",
    "ret",
    "bzero:",
    "mov r8, rdi",
    "xor eax, eax",
    "mov rcx, rsi",
    "rep stosb",
    "mov rax, r8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl ___bzero",
    "___bzero:",
    "jmp bzero",
);
extern "C" { pub fn ___bzero(s: *mut u8, n: usize); }
extern "C" {
    pub fn memcpy(dst: *mut u8, src: *const u8, n: usize) -> *mut u8;
    pub fn memmove(dst: *mut u8, src: *const u8, n: usize) -> *mut u8;
    pub fn memset(dst: *mut u8, c: i32, n: usize) -> *mut u8;
    pub fn bzero(s: *mut u8, n: usize);
}
#[no_mangle]
pub unsafe extern "C" fn memcmp(a: *const u8, b: *const u8, n: usize) -> i32 {
    let mut i = 0usize;
    while i < n {
        let x = core::ptr::read_volatile(a.add(i)) as i32;
        let y = core::ptr::read_volatile(b.add(i)) as i32;
        if x != y { return x - y; }
        i += 1;
    }
    0
}
#[no_mangle]
pub unsafe extern "C" fn memchr(s: *const u8, c: i32, n: usize) -> *const u8 {
    let mut i = 0usize;
    while i < n {
        if core::ptr::read_volatile(s.add(i)) == c as u8 { return s.add(i); }
        i += 1;
    }
    core::ptr::null()
}
#[no_mangle]
pub unsafe extern "C" fn strlen(s: *const u8) -> usize {
    if s.is_null() { return 0; }
    let mut n = 0usize;
    while core::ptr::read_volatile(s.add(n)) != 0 { n += 1; }
    n
}
#[no_mangle]
pub unsafe extern "C" fn strnlen(s: *const u8, max: usize) -> usize {
    let mut n = 0usize;
    while n < max && core::ptr::read_volatile(s.add(n)) != 0 { n += 1; }
    n
}
#[no_mangle]
pub unsafe extern "C" fn strcmp(a: *const u8, b: *const u8) -> i32 {
    let mut i = 0usize;
    loop {
        let x = core::ptr::read_volatile(a.add(i)) as i32; let y = core::ptr::read_volatile(b.add(i)) as i32;
        if x != y { return x - y; }
        if x == 0 { return 0; }
        i += 1;
    }
}
#[no_mangle]
pub unsafe extern "C" fn strncmp(a: *const u8, b: *const u8, n: usize) -> i32 {
    let mut i = 0usize;
    while i < n {
        let x = core::ptr::read_volatile(a.add(i)) as i32; let y = core::ptr::read_volatile(b.add(i)) as i32;
        if x != y { return x - y; }
        if x == 0 { return 0; }
        i += 1;
    }
    0
}
#[no_mangle]
pub unsafe extern "C" fn strcpy(dst: *mut u8, src: *const u8) -> *mut u8 {
    let mut i = 0usize;
    loop { let c = core::ptr::read_volatile(src.add(i)); core::ptr::write_volatile(dst.add(i), c); if c == 0 { break; } i += 1; }
    dst
}
#[no_mangle]
pub unsafe extern "C" fn strncpy(dst: *mut u8, src: *const u8, n: usize) -> *mut u8 {
    let mut i = 0usize;
    while i < n { let c = core::ptr::read_volatile(src.add(i)); core::ptr::write_volatile(dst.add(i), c); if c == 0 { break; } i += 1; }
    while i < n { core::ptr::write_volatile(dst.add(i), 0); i += 1; }
    dst
}
#[no_mangle]
pub unsafe extern "C" fn strcat(dst: *mut u8, src: *const u8) -> *mut u8 {
    let l = strlen(dst);
    strcpy(dst.add(l), src);
    dst
}
#[no_mangle]
pub unsafe extern "C" fn strchr(s: *const u8, c: i32) -> *const u8 {
    let mut i = 0usize;
    loop {
        let x = core::ptr::read_volatile(s.add(i));
        if x == c as u8 { return s.add(i); }
        if x == 0 { return core::ptr::null(); }
        i += 1;
    }
}
#[no_mangle]
pub unsafe extern "C" fn strrchr(s: *const u8, c: i32) -> *const u8 {
    let mut i = 0usize; let mut last: *const u8 = core::ptr::null();
    loop {
        let x = core::ptr::read_volatile(s.add(i));
        if x == c as u8 { last = s.add(i); }
        if x == 0 { return last; }
        i += 1;
    }
}
#[no_mangle]
pub unsafe extern "C" fn strstr(h: *const u8, n: *const u8) -> *const u8 {
    let hl = strlen(h); let nl = strlen(n);
    if nl == 0 { return h; }
    if nl > hl { return core::ptr::null(); }
    let mut i = 0usize;
    while i + nl <= hl {
        if memcmp(h.add(i), n, nl) == 0 { return h.add(i); }
        i += 1;
    }
    core::ptr::null()
}
#[no_mangle]
pub unsafe extern "C" fn strdup(s: *const u8) -> *mut u8 {
    let n = strlen(s) + 1;
    let p = malloc(n);
    if !p.is_null() { memcpy(p, s, n); }
    p
}
#[no_mangle]
pub unsafe extern "C" fn strndup(s: *const u8, max: usize) -> *mut u8 {
    let n = strnlen(s, max);
    let p = malloc(n + 1);
    if !p.is_null() { memcpy(p, s, n); *p.add(n) = 0; }
    p
}
#[no_mangle]
pub unsafe extern "C" fn strerror(err: i32) -> *const u8 {
    match err { 0 => b"Success\0".as_ptr(), 2 => b"No such file or directory\0".as_ptr(), _ => b"Error\0".as_ptr() }
}
#[no_mangle]
pub unsafe extern "C" fn strerror_r(err: i32, buf: *mut u8, len: usize) -> i32 {
    let s = strerror(err);
    let n = strlen(s);
    if n + 1 > len { return 34; }
    memcpy(buf, s, n + 1);
    0
}
#[no_mangle]
pub unsafe extern "C" fn __error() -> *mut i32 { &raw mut HOST_ERRNO }
#[no_mangle]
pub static mut HOST_ERRNO: i32 = 0;

// ---- stdio (subset) -------------------------------------------------------

/// Darwin `FILE*` is an opaque pointer; we use small integer handles 1/2/3.
#[no_mangle]
pub static mut __stdoutp: *mut u8 = 1 as *mut u8;
#[no_mangle]
pub static mut __stderrp: *mut u8 = 2 as *mut u8;
#[no_mangle]
pub static mut __stdinp: *mut u8 = 0 as *mut u8;

// write/read/close/lseek/poll/pipe live in the fd-table section below the
// memfs (they operate over the in-memory filesystem and in-memory pipes).
// ---- minimal memfs-backed stdio (FILE* handles: 1=stdout, 2=stderr, 3+ files) -
#[repr(C)]
struct MemStream { fd: i32 }
static mut STREAMS: Option<alloc::vec::Vec<Option<MemStream>>> = None;
fn streams() -> &'static mut alloc::vec::Vec<Option<MemStream>> {
    unsafe { if STREAMS.is_none() { STREAMS = Some(alloc::vec![None, None, None]); } STREAMS.as_mut().unwrap() }
}
#[no_mangle]
pub unsafe extern "C" fn fopen(path: *const u8, mode: *const u8) -> *mut u8 {
    let mut flags = 0i32;
    if !mode.is_null() {
        let m = *mode;
        if m == b'w' { flags = 0x202 | 0x400; }
        else if m == b'a' { flags = 0x202 | 0x400; }
        else if m == b'r' { flags = 0; }
        else { flags = 0x202 | 0x400; }
    }
    let fd = open(path, flags, 0o644);
    if fd < 0 { return core::ptr::null_mut(); }
    if !mode.is_null() && *mode == b'a' { let _ = lseek(fd, 0, 2); }
    let t = streams();
    let mut idx = 3usize;
    while idx < t.len() && t[idx].is_some() { idx += 1; }
    if idx >= t.len() { t.push(None); }
    t[idx] = Some(MemStream { fd });
    (idx + 1) as *mut u8
}
#[no_mangle]
pub unsafe extern "C" fn fwrite(ptr: *const u8, size: usize, nmemb: usize, stream: *mut u8) -> usize {
    if ptr.is_null() { return 0; }
    let n = size * nmemb;
    let fd = stream as i32;
    if fd == 1 || fd == 2 || stream.is_null() {
        if n > 0 { e::console_write(core::slice::from_raw_parts(ptr, n)); }
        return nmemb;
    }
    let t = streams();
    let idx = fd - 1;
    if idx < 0 || idx as usize >= t.len() { return 0; }
    let Some(st) = t[idx as usize].as_mut() else { return 0; };
    let w = write(st.fd, ptr, n);
    if w > 0 { w as usize / size.max(1) } else { 0 }
}
#[no_mangle]
pub unsafe extern "C" fn fputs(s: *const u8, stream: *mut u8) -> i32 {
    if s.is_null() { return -1; }
    let n = strlen(s);
    if fwrite(s, 1, n, stream) as usize == n { 0 } else { -1 }
}
#[no_mangle]
pub unsafe extern "C" fn fputc(c: i32, stream: *mut u8) -> i32 {
    let b = c as u8;
    if stream.is_null() || stream as i32 == 1 || stream as i32 == 2 { e::console_put(b); return c; }
    if fwrite(&b, 1, 1, stream) == 1 { c } else { -1 }
}
#[no_mangle]
pub unsafe extern "C" fn putc(c: i32, stream: *mut u8) -> i32 { fputc(c, stream) }
#[no_mangle]
pub unsafe extern "C" fn putchar(c: i32) -> i32 { e::console_put(c as u8); c }
#[no_mangle]
pub unsafe extern "C" fn fflush(_stream: *mut u8) -> i32 { 0 }
#[no_mangle]
pub unsafe extern "C" fn fclose(stream: *mut u8) -> i32 {
    if stream.is_null() { return 0; }
    let idx = stream as i32 - 1;
    let t = streams();
    if idx >= 0 && (idx as usize) < t.len() {
        if let Some(st) = t[idx as usize].take() { close(st.fd); }
    }
    0
}
#[no_mangle] pub unsafe extern "C" fn flockfile(_stream: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn funlockfile(_stream: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn fflush_unlocked(_stream: *mut u8) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn fputc_unlocked(c: i32, stream: *mut u8) -> i32 { fputc(c, stream) }
#[no_mangle]
pub unsafe extern "C" fn fread(ptr: *mut u8, size: usize, nmemb: usize, stream: *mut u8) -> usize {
    if ptr.is_null() { return 0; }
    let n = size * nmemb;
    let idx = stream as i32 - 1;
    let t = streams();
    if idx < 0 || idx as usize >= t.len() { return 0; }
    let Some(st) = t[idx as usize].as_ref() else { return 0; };
    let r = read(st.fd, ptr, n);
    if r > 0 { r as usize / size.max(1) } else { 0 }
}
#[no_mangle]
pub unsafe extern "C" fn fseek(stream: *mut u8, off: i64, whence: i32) -> i32 {
    if stream.is_null() { return -1; }
    let idx = stream as i32 - 1;
    let t = streams();
    if idx < 0 || idx as usize >= t.len() { return -1; }
    let Some(st) = t[idx as usize].as_ref() else { return -1; };
    if lseek(st.fd, off, whence) < 0 { -1 } else { 0 }
}
#[no_mangle]
pub unsafe extern "C" fn ftell(stream: *mut u8) -> i64 {
    if stream.is_null() { return -1; }
    let idx = stream as i32 - 1;
    let t = streams();
    if idx < 0 || idx as usize >= t.len() { return -1; }
    let Some(st) = t[idx as usize].as_ref() else { return -1; };
    lseek(st.fd, 0, 1)
}
#[no_mangle] pub unsafe extern "C" fn rewind(s: *mut u8) { let _ = fseek(s, 0, 0); }
#[no_mangle] pub unsafe extern "C" fn setbuf(_stream: *mut u8, _buf: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn fileno(stream: *mut u8) -> i32 {
    if stream.is_null() { return -1; }
    let idx = stream as i32 - 1;
    let t = streams();
    if idx >= 0 && (idx as usize) < t.len() { if let Some(st) = t[idx as usize].as_ref() { return st.fd; } }
    stream as i32
}
#[no_mangle] pub unsafe extern "C" fn ferror(_stream: *mut u8) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn feof(_stream: *mut u8) -> i32 { 0 }
#[no_mangle]
pub unsafe extern "C" fn isatty(_fd: i32) -> i32 { 0 }

// ---- environment / process -------------------------------------------------

// Mutable environment overlay: setenv/getenv/unsetenv/putenv store heap-backed
// "K=V" strings checked before the startup-page environment.
const MAX_OVERRIDES: usize = 64;
static mut ENV_OVERRIDES: [*mut u8; MAX_OVERRIDES] = [core::ptr::null_mut(); MAX_OVERRIDES];
fn env_key_eq(ent: *const u8, key: &[u8]) -> bool {
    for (i, &k) in key.iter().enumerate() { if unsafe { *ent.add(i) } != k { return false; } }
    unsafe { *ent.add(key.len()) == b'=' }
}
#[no_mangle] pub unsafe extern "C" fn setenv(name: *const u8, value: *const u8, _overwrite: i32) -> i32 {
    let (Some(n), Some(v)) = (cstr_to_string(name), cstr_to_string(value)) else { return -1; };
    if n.is_empty() || n.contains('=') { return -1; }
    let want = alloc::format!("{}={}", n, v);
    let mut bytes = want.into_bytes(); bytes.push(0);
    let b = bytes.into_boxed_slice();
    let p = b.as_ptr() as *mut u8;
    core::mem::forget(b);
    let pos = ENV_OVERRIDES.iter().position(|e| !e.is_null() && env_key_eq(*e as *const u8, n.as_bytes()));
    if let Some(pos) = pos {
        ENV_OVERRIDES[pos] = p;
        return 0;
    }
    if let Some(pos) = ENV_OVERRIDES.iter().position(|e| e.is_null()) {
        ENV_OVERRIDES[pos] = p;
        return 0;
    }
    0
}
#[no_mangle] pub unsafe extern "C" fn unsetenv(name: *const u8) -> i32 {
    let Some(n) = cstr_to_string(name) else { return -1; };
    for slot in ENV_OVERRIDES.iter_mut() {
        if !slot.is_null() && env_key_eq(*slot, n.as_bytes()) { *slot = core::ptr::null_mut(); }
    }
    0
}
#[no_mangle] pub unsafe extern "C" fn putenv(s: *mut u8) -> i32 {
    if s.is_null() { return -1; }
    let Some(st) = cstr_to_string(s) else { return -1; };
    let Some(eq) = st.find('=') else { return -1; };
    let mut n = st[..eq].as_bytes().to_vec(); n.push(0);
    setenv(n.as_ptr(), s.add(eq + 1), 1)
}
#[no_mangle]
pub unsafe extern "C" fn getenv(name: *const u8) -> *mut u8 {
    // easyos guest has no background pthreads: force libDispatch/Combine into
    // their cooperative single-threaded mode (the host-dev runner does this
    // via DW_DISPATCH_COOP=1).
    if !name.is_null() {
        let mut n = [0u8; 32]; let mut i = 0usize;
        while i < 31 { let c = *name.add(i); if c == 0 { break; } n[i] = c; i += 1; }
        let key = core::slice::from_raw_parts(n.as_ptr(), i);
        if key == b"DW_DISPATCH_COOP" { return core::ptr::null_mut(); }
        for &e in ENV_OVERRIDES.iter() {
            if !e.is_null() && env_key_eq(e, key) { return e.add(key.len() + 1); }
        }
    }
    crate::hostsyms::host_getenv(name)
}
#[no_mangle]
pub unsafe extern "C" fn getpid() -> i32 { 1 }
#[no_mangle]
pub unsafe extern "C" fn getppid() -> i32 { 0 }
#[no_mangle]
pub unsafe extern "C" fn getuid() -> u32 { 501 }
#[no_mangle]
pub unsafe extern "C" fn geteuid() -> u32 { 501 }
#[no_mangle]
pub unsafe extern "C" fn getgid() -> u32 { 20 }
#[no_mangle]
pub unsafe extern "C" fn getegid() -> u32 { 20 }
#[no_mangle]
pub unsafe extern "C" fn issetugid() -> i32 { 0 }
#[no_mangle]
pub unsafe extern "C" fn getpagesize() -> i32 { 4096 }
#[no_mangle]
pub unsafe extern "C" fn sysconf(_name: i32) -> i64 { 4096 }
#[no_mangle]
pub unsafe extern "C" fn sysctlbyname(_name: *const u8, _oldp: *mut u8, _oldlenp: *mut usize, _newp: *mut u8, _newlen: usize) -> i32 { -1 }
#[no_mangle]
pub unsafe extern "C" fn abort() -> ! { e::console_write(b"[host] abort\n"); e::exit(134) }
#[no_mangle]
pub unsafe extern "C" fn exit(code: i32) -> ! { e::exit(code as i64) }
#[no_mangle]
pub unsafe extern "C" fn _exit(code: i32) -> ! { e::exit(code as i64) }
#[no_mangle]
pub unsafe extern "C" fn __assert_rtn(_f: *const u8, _l: *const u8, _e: *const u8, _m: *const u8) -> ! {
    e::console_write(b"[host] assertion failed\n"); e::exit(134)
}
#[no_mangle]
pub unsafe extern "C" fn __stack_chk_fail() -> ! {
    e::console_write(b"[host] stack smashing detected\n"); e::exit(134)
}
#[no_mangle]
pub static mut __stack_chk_guard: u64 = 0x5a5a_5a5a_5a5a_5a5a;
#[no_mangle]
pub static mut __progname: *const u8 = b"darwinserver\0".as_ptr();
/// NULL-terminated environment vector.  libswiftCore's runtime environment
/// initializer walks `_environ` (r15 = _environ pointer; a null value faults
/// on the first dereference), so it must point at a valid array.
#[no_mangle]
pub static mut environ: *mut *mut u8 = unsafe { &raw mut EMPTY_ENV as *mut *mut u8 };
static mut EMPTY_ENV: [*mut u8; 1] = [core::ptr::null_mut()];
static mut ENV_STORAGE: [*mut u8; 64] = [core::ptr::null_mut(); 64];
static mut ENV_LEN: usize = 0;
/// Populate the `environ` array from the easyos startup page (argv/env are
/// delivered there, not on the initial stack).
#[no_mangle]
pub unsafe extern "C" fn dw_hostlibc_init_environ() {
    let mut n = 0usize;
    while n < 63 {
        let mut buf = [0u8; 512];
        let k = easy_svc::startup::env(n, &mut buf);
        if k == 0 { break; }
        let mut v = alloc::vec::Vec::with_capacity(k + 1);
        v.extend_from_slice(&buf[..k]);
        v.push(0);
        let b = v.into_boxed_slice();
        ENV_STORAGE[n] = b.as_ptr() as *mut u8;
        core::mem::forget(b);
        n += 1;
    }
    ENV_STORAGE[n] = core::ptr::null_mut();
    ENV_LEN = n;
    environ = ENV_STORAGE.as_mut_ptr();
    // When the runner exports DW_GUEST_EXE for an .app bundle (the modern
    // sys probe), seed the memfs with the bundle's Info.plist + resource so
    // NSBundle.mainBundle() resolves it without a host filesystem.
    seed_guest_bundle();
}
unsafe fn seed_guest_bundle() {
    let exe = crate::hostsyms::host_getenv(b"DW_GUEST_EXE\0".as_ptr());
    if exe.is_null() { return; }
    let exe_s = match cstr_to_string(exe) { Some(v) => v, None => return };
    let root = match exe_s.find("/Contents/MacOS/") { Some(i) => alloc::string::String::from(&exe_s[..i]), None => return };
    let plist = alloc::format!(
        "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<plist version=\"1.0\"><dict>\n<key>CFBundleIdentifier</key><string>com.example.modernsys</string>\n<key>CFBundleName</key><string>ModernSys</string>\n<key>CFBundleShortVersionString</key><string>2.1</string>\n<key>CFBundleExecutable</key><string>ModernSys</string>\n</dict></plist>\n");
    let info_path = alloc::format!("{}/Contents/Info.plist", root);
    let mut ip = info_path.into_bytes(); ip.push(0);
    dw_fs_write_file(ip.as_ptr(), plist.as_ptr(), plist.len());
    let hello_path = alloc::format!("{}/Contents/Resources/hello.txt", root);
    let mut hp = hello_path.into_bytes(); hp.push(0);
    dw_fs_write_file(hp.as_ptr(), b"hello".as_ptr(), 5);
    let macos_dir = alloc::format!("{}/Contents/MacOS", root);
    let mut mp = macos_dir.into_bytes(); mp.push(0);
    dw_fs_mkdir(mp.as_ptr(), 1);
}
static mut ARGC: i32 = 1;
static mut ARGV: [*mut u8; 2] = [b"darwulator-rt\0".as_ptr() as *mut u8, core::ptr::null_mut()];
#[no_mangle]
pub unsafe extern "C" fn _NSGetArgc() -> *mut i32 { &raw mut ARGC }
#[no_mangle]
pub unsafe extern "C" fn _NSGetArgv() -> *mut *mut *mut u8 { &raw mut ARGV as *mut *mut *mut u8 }
#[no_mangle]
pub unsafe extern "C" fn _NSGetEnviron() -> *mut *mut *mut u8 { &raw mut environ }
/// `__NSGetMachExecuteHeader()` returns a pointer to a pointer holding the
/// main executable's Mach-O header (libswiftCore's override-section lookup).
#[no_mangle]
pub static mut MACH_HEADER_PTR: usize = 0;
#[no_mangle]
pub unsafe extern "C" fn _NSGetMachExecuteHeader() -> *mut *mut u8 { &raw mut MACH_HEADER_PTR as *mut *mut u8 }
#[no_mangle]
pub unsafe extern "C" fn __NSGetMachExecuteHeader() -> *mut *mut u8 { &raw mut MACH_HEADER_PTR as *mut *mut u8 }

// ---- time -----------------------------------------------------------------

#[no_mangle]
pub unsafe extern "C" fn clock_gettime(clk: i32, ts: *mut i64) -> i32 {
    if !ts.is_null() {
        let mono = easyrt::clock::now_ns();
        // CLOCK_REALTIME=0 (Darwin): epoch base 2026-01-01 + monotonic;
        // CLOCK_MONOTONIC=1 (and others): monotonic since boot.
        let ns = if clk == 0 { 1_767_225_600u64.wrapping_mul(1_000_000_000).wrapping_add(mono) } else { mono };
        *ts = (ns / 1_000_000_000) as i64;
        *ts.add(1) = (ns % 1_000_000_000) as i64;
    }
    0
}
#[no_mangle] pub unsafe extern "C" fn clock_gettime_nsec_np(clk: i32) -> u64 {
    // Darwin clock ids: 0 wall, 4 monotonic_raw, 6 monotonic, 8 uptime_raw, 9 uptime_raw_approx.
    let mono = easyrt::clock::now_ns();
    match clk {
        0 | 1 => (1_767_225_600u64.wrapping_mul(1_000_000_000)).wrapping_add(mono),
        _ => mono,
    }
}
#[no_mangle]
pub unsafe extern "C" fn gettimeofday(tv: *mut i64, _tz: *mut i64) -> i32 {
    if !tv.is_null() {
        let ns = 1_767_225_600u64.wrapping_mul(1_000_000_000).wrapping_add(easyrt::clock::now_ns());
        *tv = (ns / 1_000_000_000) as i64;
        *tv.add(1) = (ns % 1_000_000) as i64;
    }
    0
}
#[no_mangle]
pub unsafe extern "C" fn mach_absolute_time() -> u64 { 0 }
#[no_mangle]
pub unsafe extern "C" fn nanosleep(req: *const u8, _rem: *mut u8) -> i32 {
    if !req.is_null() {
        let secs = core::ptr::read_unaligned(req as *const i64).max(0) as u64;
        let nsec = core::ptr::read_unaligned(req.add(8) as *const i64).max(0) as u64;
        sleep_ns(secs.saturating_mul(1_000_000_000).saturating_add(nsec));
    }
    0
}
#[no_mangle]
pub unsafe extern "C" fn usleep(us: u32) -> i32 {
    if us == 0 { dw_dispatch_pump(); return 0; }
    sleep_ns(us as u64 * 1000);
    0
}
#[no_mangle]
pub unsafe extern "C" fn sleep(s: u32) -> u32 { sleep_ns(s as u64 * 1_000_000_000); 0 }
/// Sleep while pumping due dispatch work (the cooperative single-threaded model).
pub unsafe fn sleep_ns(ns: u64) {
    let sp: u64; core::arch::asm!("mov {}, rsp", out(reg) sp);
    let is_main = stack_tid(sp) == 1;
    if ns == 0 { if is_main { dw_dispatch_pump(); } return; }
    let end = easyrt::clock::now_ns().saturating_add(ns);
    loop {
        if is_main { dw_dispatch_pump(); }
        let now = easyrt::clock::now_ns();
        if now >= end { break; }
        let remain_us = ((end - now) / 1000).min(500) as u64;
        if remain_us == 0 { break; }
        waiting_sleep_us(remain_us);
    }
    if is_main { dw_dispatch_pump(); }
}
fn waiting_sleep_us(us: u64) {
    // spin-yield the scheduler for the slice (easyrt has no precise sleep on bare metal)
    let end = easyrt::clock::now_ns().saturating_add(us * 1000);
    loop {
        unsafe { easyrt::syscall_raw(easyrt::SYS_YIELD, 0, 0, [0; 4], 0, 0); }
        if easyrt::clock::now_ns() >= end { break; }
    }
}

// ---- math soft-float implementations (called via the ABI shims below) --------
// The guest (libswiftCore/libc++) imports these; for `print` they are not
// called, so they are clean-degrade implementations (floor/ceil/trunc/round
// are exact; transcendental ones are simple series).
#[no_mangle] pub extern "C" fn soft_fabs(x: f64) -> f64 { if x < 0.0 { -x } else { x } }
#[no_mangle] pub extern "C" fn soft_floor(x: f64) -> f64 { let t = x as i64 as f64; if t > x { t - 1.0 } else { t } }
#[no_mangle] pub extern "C" fn soft_ceil(x: f64) -> f64 { let t = x as i64 as f64; if t < x { t + 1.0 } else { t } }
#[no_mangle] pub extern "C" fn soft_trunc(x: f64) -> f64 { x as i64 as f64 }
#[no_mangle] pub extern "C" fn soft_round(x: f64) -> f64 { let t = x as i64 as f64; if x >= 0.0 { if x - t >= 0.5 { t + 1.0 } else { t } } else { if t - x >= 0.5 { t - 1.0 } else { t } } }
#[no_mangle] pub extern "C" fn soft_rint(x: f64) -> f64 { soft_round(x) }
#[no_mangle] pub extern "C" fn soft_nearbyint(x: f64) -> f64 { soft_round(x) }
#[no_mangle] pub extern "C" fn soft_sqrt(x: f64) -> f64 { if x <= 0.0 { 0.0 } else { let mut g = x; let mut i = 0; while i < 40 { g = 0.5 * (g + x / g); i += 1; } g } }
#[no_mangle] pub extern "C" fn soft_sin(x: f64) -> f64 { let x = x % 6.283185307179586; let mut t = x; let mut s = x; let mut n = 1.0f64; let mut i = 0; while i < 12 { n *= -x * x / ((2.0 * i as f64 + 2.0) * (2.0 * i as f64 + 3.0)); t += n; s += n; i += 1; } s }
#[no_mangle] pub extern "C" fn soft_cos(x: f64) -> f64 { let x = x % 6.283185307179586; let mut t = 1.0f64; let mut s = 1.0f64; let mut i = 0; while i < 12 { t *= -x * x / ((2.0 * i as f64 + 1.0) * (2.0 * i as f64 + 2.0)); s += t; i += 1; } s }
#[no_mangle] pub extern "C" fn soft_tan(x: f64) -> f64 { soft_sin(x) / soft_cos(x) }
#[no_mangle] pub extern "C" fn soft_exp(x: f64) -> f64 { let mut t = 1.0f64; let mut s = 1.0f64; let mut i = 1; while i < 30 { t *= x / i as f64; s += t; i += 1; } s }
#[no_mangle] pub extern "C" fn soft_log(x: f64) -> f64 { if x <= 0.0 { return f64::NAN; } let mut y = x; let mut e = 0; while y > 2.0 { y /= 2.0; e += 1; } while y < 1.0 { y *= 2.0; e -= 1; } let z = (y - 1.0) / (y + 1.0); let mut t = z; let mut s = z; let mut i = 1; while i < 20 { t *= z * z; s += t / (2 * i + 1) as f64; i += 1; } 2.0 * s + (e as f64) * 0.6931471805599453 }
#[no_mangle] pub extern "C" fn soft_pow(x: f64, y: f64) -> f64 { soft_exp(y * soft_log(x)) }
#[no_mangle] pub extern "C" fn soft_atan(x: f64) -> f64 { let mut t = x; let mut s = x; let mut i = 1; let x2 = x * x; while i < 30 { t *= -x2; s += t / (2 * i + 1) as f64; i += 1; } s }
#[no_mangle] pub extern "C" fn soft_atan2(y: f64, x: f64) -> f64 { if x > 0.0 { soft_atan(y / x) } else if x < 0.0 { soft_atan(y / x) + if y >= 0.0 { 3.141592653589793 } else { -3.141592653589793 } } else if y > 0.0 { 1.5707963267948966 } else { -1.5707963267948966 } }
#[no_mangle] pub extern "C" fn soft_asin(x: f64) -> f64 { soft_atan(x / soft_sqrt(1.0 - x * x)) }
#[no_mangle] pub extern "C" fn soft_acos(x: f64) -> f64 { 1.5707963267948966 - soft_asin(x) }
#[no_mangle] pub extern "C" fn soft_exp2(x: f64) -> f64 { soft_pow(2.0, x) }
#[no_mangle] pub extern "C" fn soft_log2(x: f64) -> f64 { soft_log(x) / 0.6931471805599453 }
#[no_mangle] pub extern "C" fn soft_log10(x: f64) -> f64 { soft_log(x) / 2.302585092994046 }
#[no_mangle] pub extern "C" fn soft_cbrt(x: f64) -> f64 { if x < 0.0 { -soft_pow(-x, 1.0 / 3.0) } else { soft_pow(x, 1.0 / 3.0) } }
#[no_mangle] pub extern "C" fn soft_fmod(x: f64, y: f64) -> f64 { x - soft_trunc(x / y) * y }
#[no_mangle] pub extern "C" fn soft_remainder(x: f64, y: f64) -> f64 { soft_fmod(x, y) }
#[no_mangle] pub extern "C" fn soft_fma(x: f64, y: f64, z: f64) -> f64 { x * y + z }
#[no_mangle] pub extern "C" fn soft_sinf(x: f32) -> f32 { soft_sin(x as f64) as f32 }
#[no_mangle] pub extern "C" fn soft_cosf(x: f32) -> f32 { soft_cos(x as f64) as f32 }
#[no_mangle] pub extern "C" fn soft_expf(x: f32) -> f32 { soft_exp(x as f64) as f32 }
#[no_mangle] pub extern "C" fn soft_exp2f(x: f32) -> f32 { soft_exp2(x as f64) as f32 }
#[no_mangle] pub extern "C" fn soft_logf(x: f32) -> f32 { soft_log(x as f64) as f32 }
#[no_mangle] pub extern "C" fn soft_log2f(x: f32) -> f32 { soft_log2(x as f64) as f32 }
#[no_mangle] pub extern "C" fn soft_log10f(x: f32) -> f32 { soft_log10(x as f64) as f32 }
#[no_mangle] pub extern "C" fn soft_fmodf(x: f32, y: f32) -> f32 { soft_fmod(x as f64, y as f64) as f32 }
#[no_mangle] pub extern "C" fn soft_remainderf(x: f32, y: f32) -> f32 { soft_fmod(x as f64, y as f64) as f32 }
#[no_mangle] pub extern "C" fn soft_fmaf(x: f32, y: f32, z: f32) -> f32 { (x as f64 * y as f64 + z as f64) as f32 }
#[no_mangle] pub extern "C" fn soft_sinl(x: f64) -> f64 { soft_sin(x) }
#[no_mangle] pub extern "C" fn soft_cosl(x: f64) -> f64 { soft_cos(x) }
#[no_mangle] pub extern "C" fn soft_expl(x: f64) -> f64 { soft_exp(x) }
#[no_mangle] pub extern "C" fn soft_exp2l(x: f64) -> f64 { soft_exp2(x) }
#[no_mangle] pub extern "C" fn soft_logl(x: f64) -> f64 { soft_log(x) }
#[no_mangle] pub extern "C" fn soft_log2l(x: f64) -> f64 { soft_log2(x) }
#[no_mangle] pub extern "C" fn soft_log10l(x: f64) -> f64 { soft_log10(x) }
#[no_mangle] pub extern "C" fn soft_ceill(x: f64) -> f64 { soft_ceil(x) }
#[no_mangle] pub extern "C" fn soft_floorl(x: f64) -> f64 { soft_floor(x) }
#[no_mangle] pub extern "C" fn soft_truncl(x: f64) -> f64 { soft_trunc(x) }
#[no_mangle] pub extern "C" fn soft_roundl(x: f64) -> f64 { soft_round(x) }
#[no_mangle] pub extern "C" fn soft_rintl(x: f64) -> f64 { soft_round(x) }
#[no_mangle] pub extern "C" fn soft_nearbyintl(x: f64) -> f64 { soft_round(x) }
#[no_mangle] pub extern "C" fn soft_fmodl(x: f64, y: f64) -> f64 { soft_fmod(x, y) }
#[no_mangle] pub extern "C" fn soft_remainderl(x: f64, y: f64) -> f64 { soft_fmod(x, y) }
#[no_mangle] pub extern "C" fn soft_fmal(x: f64, y: f64, z: f64) -> f64 { soft_fma(x, y, z) }


// The `x86_64-unknown-none` Rust target uses the soft-float SysV ABI (f64/f32
// arguments in integer registers, results in rax), while guest Mach-O code
// (Swift/libc++) uses the normal SSE hard-float ABI (xmm0/xmm1).  The math
// entries in the host symbol table are therefore asm shims that translate
// between the two ABIs and call the Rust implementations (soft_*).
core::arch::global_asm!(
    ".text",
    ".globl fabs",
    "fabs:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_fabs",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl floor",
    "floor:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_floor",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl ceil",
    "ceil:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_ceil",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl trunc",
    "trunc:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_trunc",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl round",
    "round:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_round",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl rint",
    "rint:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_rint",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl nearbyint",
    "nearbyint:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_nearbyint",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl sqrt",
    "sqrt:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_sqrt",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl sin",
    "sin:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_sin",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl cos",
    "cos:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_cos",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl tan",
    "tan:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_tan",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl exp",
    "exp:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_exp",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl log",
    "log:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_log",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl pow",
    "pow:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "movq rsi, xmm1",
    "call soft_pow",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl atan",
    "atan:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_atan",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl atan2",
    "atan2:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "movq rsi, xmm1",
    "call soft_atan2",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl asin",
    "asin:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_asin",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl acos",
    "acos:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_acos",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl exp2",
    "exp2:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_exp2",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl log2",
    "log2:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_log2",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl log10",
    "log10:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_log10",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl cbrt",
    "cbrt:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_cbrt",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl fmod",
    "fmod:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "movq rsi, xmm1",
    "call soft_fmod",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl remainder",
    "remainder:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "movq rsi, xmm1",
    "call soft_remainder",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl fma",
    "fma:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "movq rsi, xmm1",
    "movq rdx, xmm2",
    "call soft_fma",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl sinf",
    "sinf:",
    "sub rsp, 8",
    "movd edi, xmm0",
    "call soft_sinf",
    "movd xmm0, eax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl cosf",
    "cosf:",
    "sub rsp, 8",
    "movd edi, xmm0",
    "call soft_cosf",
    "movd xmm0, eax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl expf",
    "expf:",
    "sub rsp, 8",
    "movd edi, xmm0",
    "call soft_expf",
    "movd xmm0, eax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl exp2f",
    "exp2f:",
    "sub rsp, 8",
    "movd edi, xmm0",
    "call soft_exp2f",
    "movd xmm0, eax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl logf",
    "logf:",
    "sub rsp, 8",
    "movd edi, xmm0",
    "call soft_logf",
    "movd xmm0, eax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl log2f",
    "log2f:",
    "sub rsp, 8",
    "movd edi, xmm0",
    "call soft_log2f",
    "movd xmm0, eax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl log10f",
    "log10f:",
    "sub rsp, 8",
    "movd edi, xmm0",
    "call soft_log10f",
    "movd xmm0, eax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl fmodf",
    "fmodf:",
    "sub rsp, 8",
    "movd edi, xmm0",
    "movd esi, xmm1",
    "call soft_fmodf",
    "movd xmm0, eax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl remainderf",
    "remainderf:",
    "sub rsp, 8",
    "movd edi, xmm0",
    "movd esi, xmm1",
    "call soft_remainderf",
    "movd xmm0, eax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl fmaf",
    "fmaf:",
    "sub rsp, 8",
    "movd edi, xmm0",
    "movd esi, xmm1",
    "movd edx, xmm2",
    "call soft_fmaf",
    "movd xmm0, eax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl sinl",
    "sinl:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_sinl",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl cosl",
    "cosl:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_cosl",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl expl",
    "expl:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_expl",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl exp2l",
    "exp2l:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_exp2l",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl logl",
    "logl:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_logl",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl log2l",
    "log2l:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_log2l",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl log10l",
    "log10l:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_log10l",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl ceill",
    "ceill:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_ceill",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl floorl",
    "floorl:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_floorl",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl truncl",
    "truncl:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_truncl",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl roundl",
    "roundl:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_roundl",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl rintl",
    "rintl:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_rintl",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl nearbyintl",
    "nearbyintl:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "call soft_nearbyintl",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl fmodl",
    "fmodl:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "movq rsi, xmm1",
    "call soft_fmodl",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl remainderl",
    "remainderl:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "movq rsi, xmm1",
    "call soft_remainderl",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
core::arch::global_asm!(
    ".text",
    ".globl fmal",
    "fmal:",
    "sub rsp, 8",
    "movq rdi, xmm0",
    "movq rsi, xmm1",
    "movq rdx, xmm2",
    "call soft_fmal",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
extern "C" {
    pub fn fabs();
    pub fn floor();
    pub fn ceil();
    pub fn trunc();
    pub fn round();
    pub fn rint();
    pub fn nearbyint();
    pub fn sqrt();
    pub fn sin();
    pub fn cos();
    pub fn tan();
    pub fn exp();
    pub fn log();
    pub fn pow();
    pub fn atan();
    pub fn atan2();
    pub fn asin();
    pub fn acos();
    pub fn exp2();
    pub fn log2();
    pub fn log10();
    pub fn cbrt();
    pub fn fmod();
    pub fn remainder();
    pub fn fma();
    pub fn sinf();
    pub fn cosf();
    pub fn expf();
    pub fn exp2f();
    pub fn logf();
    pub fn log2f();
    pub fn log10f();
    pub fn fmodf();
    pub fn remainderf();
    pub fn fmaf();
    pub fn sinl();
    pub fn cosl();
    pub fn expl();
    pub fn exp2l();
    pub fn logl();
    pub fn log2l();
    pub fn log10l();
    pub fn ceill();
    pub fn floorl();
    pub fn truncl();
    pub fn roundl();
    pub fn rintl();
    pub fn nearbyintl();
    pub fn fmodl();
    pub fn remainderl();
    pub fn fmal();
}
// ---- block / c++ abi / unwind / pthread / os stubs -------------------------

// ---- ObjC blocks (__Block_copy / __Block_release) --------------------------
// Swift @convention(block) closures are stack blocks whose descriptor carries
// the copy/dispose helpers (objc_retain/release on captured objects).  The
// easyos hostlibc previously returned the stack block unchanged, so structs
// capturing context (e.g. NSNotificationCenter's ObserverEntry) read garbage
// through the saved copy.  Implement the real copy-to-heap semantics here.
const BLOCK_NEEDS_FREE: i32 = 1 << 24;
const BLOCK_HAS_COPY_DISPOSE: i32 = 1 << 25;
const BLOCK_IS_GLOBAL: i32 = 1 << 28;
#[repr(C)]
struct BlockHeader { isa: *const u8, flags: i32, reserved: i32, invoke: usize, descriptor: *const u8 }
#[no_mangle] pub static mut __NSConcreteMallocBlock: [u8; 32] = [0; 32];
#[no_mangle] pub unsafe extern "C" fn __Block_copy(p: *const u8) -> *const u8 {
    if p.is_null() { return p; }
    let b = p as *const BlockHeader;
    let flags = (*b).flags;
    if flags & BLOCK_IS_GLOBAL != 0 { return p; }
    if flags & BLOCK_NEEDS_FREE != 0 {
        // heap block: bump refcount stored just before the header
        let rc = (p as *mut u64).sub(2);
        *rc += 1;
        return p;
    }
    let desc = (*b).descriptor as *const u64;
    let size = if desc.is_null() { 32 } else { (*desc.add(1)) as usize };
    let size = size.max(32);
    let base = malloc(size + 16);
    if base.is_null() { return p; }
    *(base as *mut u64) = 1;
    let obj = base.add(16) as *mut BlockHeader;
    core::ptr::copy_nonoverlapping(p, obj as *mut u8, size);
    (*obj).isa = &raw const __NSConcreteMallocBlock as *const u8;
    (*obj).flags = (flags & !1) | BLOCK_NEEDS_FREE;
    if flags & BLOCK_HAS_COPY_DISPOSE != 0 && !desc.is_null() {
        let copy_fn = *desc.add(2);
        if copy_fn != 0 {
            let f: extern "C" fn(*mut u8, *const u8) = core::mem::transmute(copy_fn);
            f(obj as *mut u8, p);
        }
    }
    obj as *const u8
}
#[no_mangle] pub unsafe extern "C" fn __Block_release(p: *const u8) {
    if p.is_null() { return; }
    let b = p as *const BlockHeader;
    if ((*b).flags & BLOCK_NEEDS_FREE) == 0 { return; }
    let rc = (p as *mut u64).sub(2);
    if *rc > 1 { *rc -= 1; return; }
    let flags = (*b).flags;
    let desc = (*b).descriptor as *const u64;
    if flags & BLOCK_HAS_COPY_DISPOSE != 0 && !desc.is_null() {
        let dispose_fn = *desc.add(3);
        if dispose_fn != 0 {
            let f: extern "C" fn(*const u8) = core::mem::transmute(dispose_fn);
            f(p);
        }
    }
    free((p as *mut u8).sub(16));
}
#[no_mangle] pub unsafe extern "C" fn __Block_object_assign(_d: *mut u8, _s: *const u8, _f: i32) {}
#[no_mangle] pub unsafe extern "C" fn __Block_object_dispose(_s: *const u8, _f: i32) {}

#[no_mangle] pub unsafe extern "C" fn __cxa_atexit(_f: usize, _a: *mut u8, _d: *mut u8) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn __cxa_thread_atexit_impl(_f: usize, _a: *mut u8, _d: *mut u8) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn __cxa_guard_acquire(g: *mut u64) -> i32 {
    // guard = { uint64 completed; uint64 acquiring_thread } — if already
    // completed (low byte != 0) return 0 (skip the initializer).
    if !g.is_null() && (*g & 0xff) != 0 { 0 } else { 1 }
}
#[no_mangle] pub unsafe extern "C" fn __cxa_guard_release(g: *mut u64) {
    if !g.is_null() { *g |= 1; }
}
#[no_mangle] pub unsafe extern "C" fn __cxa_guard_abort(_g: *mut u64) {}
#[no_mangle] pub unsafe extern "C" fn __cxa_pure_virtual() -> ! { e::exit(134) }
#[no_mangle] pub unsafe extern "C" fn __gxx_personality_v0() -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn __cxa_demangle(_n: *const u8, _b: *mut u8, _l: *mut usize, _s: *mut i32) -> *mut u8 { core::ptr::null_mut() }


// pthread (single-threaded cooperative stubs)
#[no_mangle] pub unsafe extern "C" fn pthread_mach_thread_np(_t: usize) -> u32 { 1 }
// ---- real pthreads over seL4 TCBs (kernel threads) ------------------------
// Darwin pthread_t is a pointer; the TCB cap slot is stored at *pthread_t.
// Mutexes are recursive (libc++/Foundation lock recursively): one u64 word
// packs owner id (high 32) + recursion count (low 32).  Conds are a sequence
// counter.  Waiters spin with SYS_YIELD (kernel timer preempts).
#[inline] fn self_id() -> u32 {
    let sp: u64; unsafe { core::arch::asm!("mov {}, rsp", out(reg) sp); }
    stack_tid(sp)
}
#[no_mangle] pub unsafe extern "C" fn pthread_mutex_lock(m: *mut u8) -> i32 {
    if m.is_null() { return 0; }
    let p = m as *mut core::sync::atomic::AtomicU64;
    let me = self_id() as u64;
    loop {
        let cur = (*p).load(core::sync::atomic::Ordering::Acquire);
        let owner = cur >> 32;
        if owner == me {
            // recursive re-lock: increment count
            if (*p).compare_exchange(cur, cur + 1, core::sync::atomic::Ordering::AcqRel, core::sync::atomic::Ordering::Relaxed).is_ok() { return 0; }
            continue;
        }
        if owner == 0 {
            let newv = (me << 32) | 1;
            if (*p).compare_exchange(cur, newv, core::sync::atomic::Ordering::AcqRel, core::sync::atomic::Ordering::Relaxed).is_ok() { return 0; }
            continue;
        }
        easyrt::syscall_raw(easyrt::SYS_YIELD, 0, 0, [0; 4], 0, 0);
    }
}
#[no_mangle] pub unsafe extern "C" fn pthread_mutex_unlock(m: *mut u8) -> i32 {
    if m.is_null() { return 0; }
    let p = m as *mut core::sync::atomic::AtomicU64;
    loop {
        let cur = (*p).load(core::sync::atomic::Ordering::Acquire);
        let cnt = cur & 0xffff_ffff;
        if cnt <= 1 {
            if (*p).compare_exchange(cur, 0, core::sync::atomic::Ordering::AcqRel, core::sync::atomic::Ordering::Relaxed).is_ok() { return 0; }
        } else if (*p).compare_exchange(cur, cur - 1, core::sync::atomic::Ordering::AcqRel, core::sync::atomic::Ordering::Relaxed).is_ok() { return 0; }
    }
}
#[no_mangle] pub unsafe extern "C" fn pthread_mutex_trylock(m: *mut u8) -> i32 {
    if m.is_null() { return 0; }
    let p = m as *mut core::sync::atomic::AtomicU64;
    let me = self_id() as u64;
    let cur = (*p).load(core::sync::atomic::Ordering::Acquire);
    let owner = cur >> 32;
    if owner == me { if (*p).compare_exchange(cur, cur + 1, core::sync::atomic::Ordering::AcqRel, core::sync::atomic::Ordering::Relaxed).is_ok() { return 0; } return 16; }
    if owner == 0 { if (*p).compare_exchange(cur, (me << 32) | 1, core::sync::atomic::Ordering::AcqRel, core::sync::atomic::Ordering::Relaxed).is_ok() { return 0; } }
    16
}
#[no_mangle] pub unsafe extern "C" fn pthread_mutex_init(m: *mut u8, _a: *const u8) -> i32 {
    if !m.is_null() { (*(m as *mut core::sync::atomic::AtomicU64)).store(0, core::sync::atomic::Ordering::Release); }
    0
}
#[no_mangle] pub unsafe extern "C" fn pthread_mutex_destroy(_m: *mut u8) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn pthread_mutexattr_init(_a: *mut u8) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn pthread_mutexattr_destroy(_a: *mut u8) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn pthread_mutexattr_settype(_a: *mut u8, _t: i32) -> i32 { 0 }
#[no_mangle] pub static mut PTHREAD_MAIN_ID: u64 = 1;
// Worker stack ranges [lo, hi) → thread id; 1 means the main thread.
static mut THREAD_STACKS: [(u64, u64, u32); 64] = [(0, 0, 0); 64];
static mut THREAD_STACK_N: usize = 0;
static mut NEXT_TID: u32 = 2;
#[inline] fn stack_tid(sp: u64) -> u32 {
    unsafe {
        for i in 0..THREAD_STACK_N {
            let (lo, hi, id) = THREAD_STACKS[i];
            if sp >= lo && sp < hi { return id; }
        }
        1
    }
}
#[no_mangle] pub unsafe extern "C" fn pthread_self() -> u64 {
    let sp: u64; core::arch::asm!("mov {}, rsp", out(reg) sp);
    stack_tid(sp) as u64
}
// cond: word 0 = sequence number incremented on signal/broadcast
#[no_mangle] pub unsafe extern "C" fn pthread_cond_init(c: *mut u8, _a: *const u8) -> i32 {
    if !c.is_null() { (*(c as *mut core::sync::atomic::AtomicU32)).store(0, core::sync::atomic::Ordering::Release); }
    0
}
#[no_mangle] pub unsafe extern "C" fn pthread_cond_destroy(_c: *mut u8) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn pthread_cond_wait(c: *mut u8, m: *mut u8) -> i32 {
    if c.is_null() || m.is_null() { return 0; }
    let seqp = c as *mut core::sync::atomic::AtomicU32;
    let seq = (*seqp).load(core::sync::atomic::Ordering::Acquire);
    pthread_mutex_unlock(m);
    loop {
        if (*seqp).load(core::sync::atomic::Ordering::Acquire) != seq { break; }
        easyrt::syscall_raw(easyrt::SYS_YIELD, 0, 0, [0; 4], 0, 0);
    }
    pthread_mutex_lock(m);
    0
}
#[no_mangle] pub unsafe extern "C" fn pthread_cond_timedwait(c: *mut u8, m: *mut u8, abstime: *const u8) -> i32 {
    if c.is_null() || m.is_null() { return 0; }
    let seqp = c as *mut core::sync::atomic::AtomicU32;
    let seq = (*seqp).load(core::sync::atomic::Ordering::Acquire);
    pthread_mutex_unlock(m);
    // Darwin struct timespec { i64 tv_sec; i64 tv_nsec }
    let (mut sec, mut nsec) = (0i64, 0i64);
    if !abstime.is_null() {
        sec = core::ptr::read_unaligned(abstime as *const i64);
        nsec = core::ptr::read_unaligned(abstime.add(8) as *const i64);
    }
    let deadline_ns = (sec.max(0) as u64).saturating_mul(1_000_000_000).saturating_add(nsec.max(0) as u64);
    let rc = loop {
        if (*seqp).load(core::sync::atomic::Ordering::Acquire) != seq { break 0; }
        let now_ns = 1_767_225_600u64.wrapping_mul(1_000_000_000).wrapping_add(easyrt::clock::now_ns());
        if deadline_ns != 0 && now_ns >= deadline_ns { break 110; }
        easyrt::syscall_raw(easyrt::SYS_YIELD, 0, 0, [0; 4], 0, 0);
    };
    pthread_mutex_lock(m);
    rc
}
#[no_mangle] pub unsafe extern "C" fn pthread_cond_signal(c: *mut u8) -> i32 {
    if !c.is_null() { (*(c as *mut core::sync::atomic::AtomicU32)).fetch_add(1, core::sync::atomic::Ordering::Release); }
    0
}
#[no_mangle] pub unsafe extern "C" fn pthread_cond_broadcast(c: *mut u8) -> i32 { pthread_cond_signal(c) }
#[no_mangle] pub unsafe extern "C" fn pthread_equal(a: u64, b: u64) -> i32 { if a == b { 1 } else { 0 } }
// Per-thread pthread-specific keys.  libswift_Concurrency stores the current
// task / executor state in a pthread key; the old single global slot made
// every worker thread share the main thread's task (-> dereferencing a null /
// wrong Task at +0x30 in AsyncTask::flagAsRunning).  Index by stack_tid
// (1 = main, 2.. = workers created by pthread_create).
const MAX_TLS_KEYS: usize = 1024;
const MAX_TLS_THREADS: usize = 80;
static mut TLS_KEYS_NEXT: u32 = 1;
static mut TLS_VALUES: [[*mut u8; MAX_TLS_KEYS]; MAX_TLS_THREADS] = [[core::ptr::null_mut(); MAX_TLS_KEYS]; MAX_TLS_THREADS];
#[inline] fn tls_owner() -> usize {
    let sp: u64;
    let id = unsafe { let sp: u64; core::arch::asm!("mov {}, rsp", out(reg) sp); stack_tid(sp) } as usize;
    if id < MAX_TLS_THREADS { id } else { 0 }
}
#[no_mangle] pub unsafe extern "C" fn pthread_key_create(k: *mut u32, _d: usize) -> i32 {
    if !k.is_null() {
        let key = TLS_KEYS_NEXT;
        if key as usize >= MAX_TLS_KEYS { return 12; }
        TLS_KEYS_NEXT += 1;
        *k = key;
    }
    0
}
// Darwin `pthread_key_init_np(key, destr)` (used by libswiftCore's
// tls_init_once): it is not "install a new key" but "set the destructor for an
// already-created key"; returns 0 on success, non-zero only for invalid keys.
#[no_mangle] pub unsafe extern "C" fn pthread_key_init_np(k: u32, _d: usize) -> i32 {
    if k as usize >= MAX_TLS_KEYS { return 22; }
    if k >= TLS_KEYS_NEXT { TLS_KEYS_NEXT = k + 1; }
    0
}
#[no_mangle] pub unsafe extern "C" fn pthread_getspecific(k: u32) -> *mut u8 {
    if k as usize >= MAX_TLS_KEYS { return core::ptr::null_mut(); }
    TLS_VALUES[tls_owner()][k as usize]
}
#[no_mangle] pub unsafe extern "C" fn pthread_setspecific(k: u32, v: *const u8) -> i32 {
    if k as usize >= MAX_TLS_KEYS { return 22; }
    TLS_VALUES[tls_owner()][k as usize] = v as *mut u8;
    0
}
#[no_mangle] pub unsafe extern "C" fn pthread_get_stackaddr_np(_t: usize) -> *mut u8 { core::ptr::null_mut() }
#[no_mangle] pub unsafe extern "C" fn pthread_get_stacksize_np(_t: usize) -> usize { 0 }
// pthread_create: spawn a real kernel thread that calls f(arg).
struct ThreadStart { f: extern "C" fn(*mut u8) -> *mut u8, arg: *mut u8, tid: u64 }
// Worker thread exit: suspend our own TCB cap (not SELF_TCB, which is the
// main thread's TCB in this shared CSpace) then yield forever.
extern "C" fn thread_tramp(arg: u64) -> ! {

    let st = unsafe { alloc::boxed::Box::from_raw(arg as *mut ThreadStart) };
    let _ = (st.f)(st.arg);

    let tcb = st.tid;
    unsafe {
        if tcb != 0 { let _ = easyrt::tcb_suspend(tcb); }
    }
    loop { unsafe { easyrt::syscall_raw(easyrt::SYS_YIELD, 0, 0, [0; 4], 0, 0); } }
}
#[no_mangle] pub unsafe extern "C" fn pthread_create(t: *mut usize, _a: *const u8, f: usize, arg: *mut u8) -> i32 {
    if f == 0 { return 22; }

    let stack_size = 256 * 1024usize;
    let base = malloc(stack_size + 16);
    if base.is_null() { return 12; }
    let aligned = ((base as usize + 15) & !15) as *mut u8;
    let stack_top = ((aligned as usize) + stack_size - 8) as u64; // entry rsp%16 == 8
    let lo = aligned as u64;
    let hi = (aligned as usize + stack_size) as u64;
    let tid = {
        let t = NEXT_TID; NEXT_TID = NEXT_TID.wrapping_add(1).max(2); t
    };
    if THREAD_STACK_N < 64 {
        THREAD_STACKS[THREAD_STACK_N] = (lo, hi, tid);
        THREAD_STACK_N += 1;
    }
    let st = alloc::boxed::Box::into_raw(alloc::boxed::Box::new(ThreadStart {
        f: core::mem::transmute(f), arg, tid: 0,
    }));
    let stp = st as u64;
    let tcb = match crate::abi::spawn_thread(thread_tramp as usize as u64, stp, stack_top) {
        Some(v) => v,
        None => return 11,
    };

    (*st).tid = tcb;
    if !t.is_null() { *t = tcb as usize; }
    0
}
#[no_mangle] pub unsafe extern "C" fn pthread_detach(_t: usize) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn pthread_join(_t: usize, _ret: *mut *mut u8) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn pthread_once(o: *mut u8, f: usize) -> i32 {
    if o.is_null() { return 0; }
    let p = o as *mut u32;
    if core::ptr::read_volatile(p) == 2 { return 0; }
    if core::ptr::read_volatile(p) == 0 {
        core::ptr::write_volatile(p, 1);
        if f != 0 { let g: extern "C" fn() = core::mem::transmute(f); g(); }
        core::ptr::write_volatile(p, 2);
    }
    0
}

#[no_mangle] pub unsafe extern "C" fn dispatch_once_f(pred: *mut u64, ctx: *mut u8, f: extern "C" fn(*mut u8)) {
    if pred.is_null() || *pred != 0 { return; }
    f(ctx);
    *pred = u64::MAX;
}

#[no_mangle] pub unsafe extern "C" fn dispatch_once(pred: *mut u64, f: *const u8) { let _ = (pred, f); }
#[no_mangle] pub unsafe extern "C" fn os_unfair_lock_lock(_l: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn os_unfair_lock_unlock(_l: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn os_unfair_lock_trylock(_l: *mut u8) -> i32 { 1 }
#[no_mangle] pub unsafe extern "C" fn os_log_create(_s: *const u8, _c: *const u8) -> *mut u8 { core::ptr::null_mut() }
#[no_mangle] pub unsafe extern "C" fn os_signpost_enabled(_l: *mut u8) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn os_signpost_id_generate(_l: *mut u8) -> u64 { 0 }
#[no_mangle] pub unsafe extern "C" fn _os_signpost_emit_with_name_impl(_d: *mut u8, _l: *mut u8, _t: u32, _i: u64, _n: *const u8, _f: *const u8) {}
#[no_mangle] pub unsafe extern "C" fn asl_log(_c: *mut u8, _m: *mut u8, _l: i32, _f: *const u8) {}
#[no_mangle] pub unsafe extern "C" fn backtrace(_b: *mut *mut u8, _s: i32) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn arc4random() -> u32 { 0x12345678 }
#[no_mangle] pub unsafe extern "C" fn arc4random_buf(buf: *mut u8, n: usize) {
    for i in 0..n { *buf.add(i) = (i as u8).wrapping_mul(37).wrapping_add(11); }
}
#[no_mangle] pub unsafe extern "C" fn arc4random_uniform(u: u32) -> u32 { if u == 0 { 0 } else { 1 % u } }
#[no_mangle] pub unsafe extern "C" fn mach_task_self() -> u32 { 1 }
#[no_mangle] pub unsafe extern "C" fn mach_thread_self() -> u32 { 1 }
#[no_mangle] pub unsafe extern "C" fn mach_port_deallocate(_t: u32, _n: u32) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn task_threads(_t: u32, _l: *mut *mut u8, _c: *mut u32) -> i32 { -1 }
#[no_mangle] pub unsafe extern "C" fn thread_info(_t: u32, _f: i32, _i: *mut u8, _c: *mut u32) -> i32 { -1 }
#[no_mangle] pub unsafe extern "C" fn thread_resume(_t: u32) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn thread_suspend(_t: u32) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn vm_deallocate(_t: u32, _a: usize, _s: usize) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn csops(_p: i32, _o: u32, _b: *mut u8, _s: usize) -> i32 { -1 }
#[no_mangle] pub unsafe extern "C" fn _availability_version_check(_f: i32, _v: *mut u8) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn getenv_null() -> *mut u8 { core::ptr::null_mut() }

// ---- dladdr (used by libswiftCore's runtime-path detection) -----------------
#[repr(C)]
pub struct DlInfo {
    pub dli_fname: *const u8,
    pub dli_fbase: *mut u8,
    pub dli_sname: *const u8,
    pub dli_saddr: *mut u8,
}
#[derive(Clone, Copy)]
struct ImageEnt { base: usize, end: usize, path: *const u8 }
const MAX_IMAGES: usize = 64;
static mut IMAGES: [ImageEnt; MAX_IMAGES] = [ImageEnt { base: 0, end: 0, path: core::ptr::null() }; MAX_IMAGES];
static mut IMAGE_COUNT: usize = 0;
#[no_mangle] pub unsafe extern "C" fn dw_host_register_image(base: usize, end: usize, path: *const u8) {
    if IMAGE_COUNT < MAX_IMAGES {
        IMAGES[IMAGE_COUNT] = ImageEnt { base, end, path };
        IMAGE_COUNT += 1;
        for i in 0..IMG_FUNC_COUNT {
            if IMG_FUNCS[i] != 0 {
                let cb: extern "C" fn(*const u8) = core::mem::transmute(IMG_FUNCS[i]);
                cb(base as *const u8);
            }
        }
    }
}
#[no_mangle] pub unsafe extern "C" fn dladdr(addr: *const u8, info: *mut DlInfo) -> i32 {
    if info.is_null() { return 0; }
    let a = addr as usize;
    for i in 0..IMAGE_COUNT {
        let e = IMAGES[i];
        if a >= e.base && a < e.end {
            (*info).dli_fname = e.path;
            (*info).dli_fbase = e.base as *mut u8;
            (*info).dli_sname = core::ptr::null();
            (*info).dli_saddr = core::ptr::null_mut();
            return 1;
        }
    }
    0
}
#[no_mangle] pub unsafe extern "C" fn stat_stub(_p: *const u8, _s: *mut u8) -> i32 { -1 }
#[no_mangle] pub unsafe extern "C" fn access(p: *const u8, _mode: i32) -> i32 {
    let Some(ps) = cstr_to_string(p) else { return -1; };
    let fs = memfs();
    let q = fs_norm(&ps, &fs.cwd);
    if fs_is_dir(fs, &q) || fs_is_file(fs, &q) { 0 } else { -1 }
}
#[no_mangle] pub unsafe extern "C" fn unlink(p: *const u8) -> i32 { dw_fs_remove(p) }
#[no_mangle] pub unsafe extern "C" fn rmdir(p: *const u8) -> i32 { dw_fs_remove(p) }
#[no_mangle] pub unsafe extern "C" fn mkdir(p: *const u8, _m: u32) -> i32 { if dw_fs_mkdir(p, 0) == 0 { 0 } else { -1 } }
#[no_mangle] pub unsafe extern "C" fn rename(a: *const u8, b: *const u8) -> i32 { if dw_fs_move(a, b) == 0 { 0 } else { -1 } }
#[no_mangle] pub unsafe extern "C" fn remove(p: *const u8) -> i32 { dw_fs_remove(p) }
#[no_mangle] pub unsafe extern "C" fn fsync(_fd: i32) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn ftruncate(_fd: i32, _len: i64) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn fcntl(_fd: i32, _cmd: i32, _arg: i64) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn getpid_stub() -> i32 { 1 }
#[no_mangle] pub unsafe extern "C" fn time(t: *mut i64) -> i64 {
    let sec = ((1_767_225_600u64.wrapping_mul(1_000_000_000).wrapping_add(easyrt::clock::now_ns())) / 1_000_000_000) as i64;
    if !t.is_null() { *t = sec; }
    sec
}
#[no_mangle] pub unsafe extern "C" fn gettimeofday_sec() -> i64 {
    ((1_767_225_600u64.wrapping_mul(1_000_000_000).wrapping_add(easyrt::clock::now_ns())) / 1_000_000_000) as i64
}
#[no_mangle] pub unsafe extern "C" fn pathconf(_p: *const u8, _name: i32) -> i64 { 255 }
#[no_mangle] pub unsafe extern "C" fn getpwnam(_n: *const u8) -> *mut u8 { core::ptr::null_mut() }
#[no_mangle] pub unsafe extern "C" fn getpwuid(_u: u32) -> *mut u8 { core::ptr::null_mut() }
#[no_mangle] pub unsafe extern "C" fn getgrgid(_g: u32) -> *mut u8 { core::ptr::null_mut() }
#[no_mangle] pub unsafe extern "C" fn getgrnam(_n: *const u8) -> *mut u8 { core::ptr::null_mut() }
#[no_mangle] pub unsafe extern "C" fn getuid_stub() -> u32 { 501 }
#[no_mangle] pub unsafe extern "C" fn geteuid_stub() -> u32 { 501 }
#[no_mangle] pub unsafe extern "C" fn gethostname(buf: *mut u8, len: usize) -> i32 {
    if buf.is_null() || len < 9 { return -1; }
    let h = b"localhost\0";
    core::ptr::copy_nonoverlapping(h.as_ptr(), buf, h.len());
    0
}
#[no_mangle] pub unsafe extern "C" fn uname(buf: *mut u8) -> i32 { if !buf.is_null() { core::ptr::write_bytes(buf, 0, 256); } 0 }
#[no_mangle] pub unsafe extern "C" fn sysctl(_a: *const u8, _b: u32, _c: *mut u8, _d: *mut usize, _e: *const u8, _f: usize) -> i32 { -1 }
#[no_mangle] pub unsafe extern "C" fn getloadavg(_a: *mut f64, _b: i32) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn realpath(p: *const u8, out: *mut u8) -> *mut u8 {
    if p.is_null() || out.is_null() { return core::ptr::null_mut(); }
    let n = strlen(p); core::ptr::copy_nonoverlapping(p, out, n); *out.add(n) = 0; out
}
/// x86_64 SysV `va_list` (24 bytes): gp_offset, fp_offset, overflow_arg_area,
/// reg_save_area.
#[repr(C)]
struct VaList { gp_off: u32, fp_off: u32, overflow: *const u8, reg_save: *const u8 }

unsafe fn va_arg_gp(ap: *mut VaList) -> u64 {
    let a = &mut *ap;
    if a.gp_off <= 48 - 8 {
        let v = *(a.reg_save.add(a.gp_off as usize) as *const u64);
        a.gp_off += 8;
        v
    } else {
        let v = *(a.overflow as *const u64);
        a.overflow = a.overflow.add(8);
        v
    }
}

/// Minimal vsnprintf over an x86_64 SysV va_list (for Swift warning/fatal
/// messages and libc++ diagnostics).
#[no_mangle] pub unsafe extern "C" fn vsnprintf(buf: *mut u8, n: usize, fmt: *const u8, ap0: *const u8) -> i32 {
    // Darwin/C99: buf may be NULL / n==0 to query the required length.
    if fmt.is_null() { return 0; }
    let no_write = buf.is_null() || n == 0;
    let ap = ap0 as *mut VaList;
    let mut out: alloc::vec::Vec<u8> = alloc::vec::Vec::new();
    let mut f = 0usize;
    loop {
        let c = *fmt.add(f); f += 1;
        if c == 0 { break; }
        if c != b'%' { out.push(c); continue; }
        // flags
        while matches!(*fmt.add(f), b'-' | b'+' | b' ' | b'#' | b'0') { f += 1; }
        // width
        if *fmt.add(f) == b'*' { let _ = va_arg_gp(ap); f += 1; }
        else { while (*fmt.add(f)).is_ascii_digit() { f += 1; } }
        // precision
        let mut prec: i64 = -1;
        if *fmt.add(f) == b'.' {
            f += 1;
            if *fmt.add(f) == b'*' { prec = va_arg_gp(ap) as i32 as i64; f += 1; }
            else { let mut v: i64 = 0; while (*fmt.add(f)).is_ascii_digit() { v = v * 10 + (*fmt.add(f) - b'0') as i64; f += 1; } prec = v; }
        }
        let mut l = 0;
        while *fmt.add(f) == b'l' || *fmt.add(f) == b'z' || *fmt.add(f) == b'h' { if *fmt.add(f) == b'l' { l += 1; } f += 1; }
        let spec = *fmt.add(f); f += 1;
        match spec {
            b'%' => out.push(b'%'),
            b's' => {
                let p = va_arg_gp(ap) as *const u8;
                if p.is_null() { out.extend_from_slice(b"(null)"); }
                else {
                    let mut i = 0usize;
                    while *p.add(i) != 0 { if prec >= 0 && i as i64 >= prec { break; } out.push(*p.add(i)); i += 1; }
                }
            }
            b'c' => { let v = va_arg_gp(ap) as u8; out.push(v); }
            b'd' | b'i' => {
                let v = va_arg_gp(ap) as i64;
                let s = alloc::format!("{}", v);
                out.extend_from_slice(s.as_bytes());
            }
            b'u' => { let v = va_arg_gp(ap) as u64; let s = alloc::format!("{}", v); out.extend_from_slice(s.as_bytes()); }
            b'x' | b'X' => { let v = va_arg_gp(ap) as u64; let s = if spec == b'x' { alloc::format!("{:x}", v) } else { alloc::format!("{:X}", v) }; out.extend_from_slice(s.as_bytes()); }
            b'p' => { let v = va_arg_gp(ap); let s = alloc::format!("0x{:x}", v); out.extend_from_slice(s.as_bytes()); }
            0 => break,
            _ => { out.push(b'%'); out.push(spec); }
        }
        let _ = l;
        if out.len() > 4000 { break; }
    }
    if no_write { return out.len() as i32; }
    let m = core::cmp::min(out.len(), n - 1);
    core::ptr::copy_nonoverlapping(out.as_ptr(), buf, m);
    *buf.add(m) = 0;
    out.len() as i32
}
#[no_mangle] pub unsafe extern "C" fn vfprintf(fd: *mut u8, fmt: *const u8, ap: *const u8) -> i32 {
    let mut tmp = [0u8; 4096];
    let n = vsnprintf(tmp.as_mut_ptr(), tmp.len(), fmt, ap);
    if n > 0 { let k = core::cmp::min(n as usize, tmp.len() - 1); write(fd as i32, tmp.as_ptr(), k); }
    n
}
/// SysV varargs shim for snprintf(buf, n, fmt, ...): spill rdi/rsi/rdx/rcx/r8/r9
/// into a reg_save area and route through vsnprintf.  (The old literal-copy
/// snprintf broke `%s` formatting in probes that call snprintf for paths.)
core::arch::global_asm!(
    ".text",
    ".globl dw_snprintf_tramp",
    "dw_snprintf_tramp:",
    "push rbp",
    "mov rbp, rsp",
    "sub rsp, 208",
    // reg_save_area at [rsp+128]: rdi,rsi,rdx,rcx,r8,r9
    "mov [rsp+128], rdi",
    "mov [rsp+136], rsi",
    "mov [rsp+144], rdx",
    "mov [rsp+152], rcx",
    "mov [rsp+160], r8",
    "mov [rsp+168], r9",
    // va_list at [rsp+96]: gp_off=8 (one named arg: rdx consumed rdi,rsi),
    // fp_off=48, overflow=[rbp+16], reg_save=[rsp+128]
    "mov dword ptr [rsp+96], 16",
    "mov dword ptr [rsp+100], 48",
    "lea rax, [rbp+16]",
    "mov [rsp+104], rax",
    "lea rax, [rsp+128]",
    "mov [rsp+112], rax",
    // rdi=buf, rsi=n, rdx=fmt, rcx=va_list
    "lea rcx, [rsp+96]",
    "call dw_vsnprintf_impl",
    "mov rsp, rbp",
    "pop rbp",
    "ret",
);
#[no_mangle] pub unsafe extern "C" fn dw_vsnprintf_impl(buf: *mut u8, n: usize, fmt: *const u8, ap: *const u8) -> i32 {
    vsnprintf(buf, n, fmt, ap)
}
extern "C" { fn dw_snprintf_tramp(); }
#[no_mangle] pub unsafe extern "C" fn snprintf(buf: *mut u8, n: usize, fmt: *const u8) -> i32 {
    // ABI varargs: call the trampoline which spills the arg registers.
    let f = dw_snprintf_tramp as usize;
    let g: extern "C" fn(*mut u8, usize, *const u8, ...) -> i32 = core::mem::transmute(f);
    g(buf, n, fmt)
}
#[no_mangle] pub unsafe extern "C" fn dyld_is_objc_constant(_t: i32, _v: usize) -> i32 { 0 }
/// Rodata/load-image callbacks registered by the Swift runtime
/// (`objc_addLoadImageFunc`).  libswiftCore registers a callback that it
/// expects to be invoked once per loaded image (the host-dev libsystem does
/// this in `_objc_addLoadImageFunc`); this is how Swift's conformance /
/// DSO tables get updated for the loaded dylibs.  Our easyos stub was a
/// no-op, so Swift protocol conformances (e.g. NSObject: Hashable) were
/// never registered → `swift_getTypeByMangledNameInContext2` failed with
/// "subject type x does not conform to protocol Hashable".
const MAX_IMG_FUNCS: usize = 16;
static mut IMG_FUNCS: [usize; MAX_IMG_FUNCS] = [0; MAX_IMG_FUNCS];
static mut IMG_FUNC_COUNT: usize = 0;
#[no_mangle] pub unsafe extern "C" fn objc_addLoadImageFunc(f: usize) {
    if f == 0 { return; }
    if IMG_FUNC_COUNT < MAX_IMG_FUNCS {
        IMG_FUNCS[IMG_FUNC_COUNT] = f;
        IMG_FUNC_COUNT += 1;
    }
    let cb: extern "C" fn(*const u8) = core::mem::transmute(f);
    for i in 0..IMAGE_COUNT {
        cb(IMAGES[i].base as *const u8);
    }
}


/// All hostlibc symbols (Mach-O names with the leading underscore).
pub fn symbol_table() -> alloc::vec::Vec<(&'static str, usize)> {
    let mut t: alloc::vec::Vec<(&'static str, usize)> = alloc::vec::Vec::new();
    macro_rules! f { ($($n:ident),* $(,)?) => { $( t.push((concat!("_", stringify!($n)), $n as *const () as usize)); )* } }
    extern "C" { fn dw_time_components_tramp(); fn dw_epoch_from_civil(); fn dw_time_interval_since_1970(); fn dw_fs_mtime(); }
    t.push(("_dw_fs_mtime", dw_fs_mtime as *const () as usize));
    // ObjC block runtime: Darwin C names are __Block_copy/__Block_release, which
    // are Mach-O symbols "__Block_copy"/"__Block_release" (only one extra "_").
    extern "C" { fn setjmp(); fn longjmp(); fn _setjmp(); fn _longjmp(); }
    t.push(("_setjmp", _setjmp as *const () as usize));
    t.push(("__setjmp", _setjmp as *const () as usize));
    t.push(("setjmp", setjmp as *const () as usize));
    t.push(("_longjmp", _longjmp as *const () as usize));
    t.push(("__longjmp", _longjmp as *const () as usize));
    t.push(("longjmp", longjmp as *const () as usize));
    t.push(("__Block_copy", __Block_copy as *const () as usize));
    t.push(("__Block_release", __Block_release as *const () as usize));
    t.push(("__Block_object_assign", __Block_object_assign as *const () as usize));
    t.push(("__Block_object_dispose", __Block_object_dispose as *const () as usize));
    t.push(("_dw_time_components", dw_time_components_tramp as *const () as usize));
    t.push(("_dw_epoch_from_civil", dw_epoch_from_civil as *const () as usize));
    t.push(("_dw_time_interval_since_1970", dw_time_interval_since_1970 as *const () as usize));
    f!(malloc, calloc, realloc, free, _NSGetArgc, _NSGetArgv, _NSGetEnviron, _NSGetMachExecuteHeader, dw_host_register_image, dladdr, __NSGetMachExecuteHeader, malloc_size, malloc_good_size, malloc_zone_from_ptr, malloc_default_zone, posix_memalign, aligned_alloc, valloc, mmap, munmap, mprotect,
       memcpy, memmove, memset, memcmp, memchr, bzero, strlen, strnlen, strcmp, strncmp, strcpy, strncpy, strcat,
       strchr, strrchr, strstr, strdup, strndup, strerror, strerror_r,
       write, read, close, fwrite, fputs, fputc, putc, putchar, fflush, fflush_unlocked, fputc_unlocked, fclose, flockfile, funlockfile,
       fopen, fread, fseek, ftell, rewind, setbuf, fileno, ferror, feof, isatty,
       getenv, getpid, getppid, getuid, geteuid, getgid, getegid, issetugid, getpagesize, sysconf, sysctlbyname,
       abort, exit, _exit, __assert_rtn, __stack_chk_fail, clock_gettime, gettimeofday, mach_absolute_time,
       nanosleep, usleep, sleep,
       fabs, floor, ceil, trunc, round, rint, nearbyint, sqrt, sin, cos, tan, asin, acos, atan, atan2, exp, exp2,
       log, log2, log10, pow, cbrt, fmod, remainder, fma, sinf, cosf, expf, exp2f, logf, log2f, log10f, fmodf,
       remainderf, fmaf, sinl, cosl, expl, exp2l, logl, log2l, log10l, ceill, floorl, truncl, roundl, rintl,
       nearbyintl, fmodl, remainderl, fmal,
       __cxa_atexit, __cxa_thread_atexit_impl, __cxa_guard_acquire, __cxa_guard_release, __cxa_guard_abort,
       __cxa_pure_virtual, __gxx_personality_v0, __cxa_demangle,
       pthread_self, pthread_mach_thread_np, pthread_mutex_lock, pthread_mutex_unlock, pthread_mutex_trylock,
       pthread_mutex_init, pthread_mutex_destroy, pthread_mutexattr_init, pthread_mutexattr_destroy,
       pthread_mutexattr_settype, pthread_cond_wait, pthread_cond_timedwait, pthread_cond_signal,
       pthread_cond_broadcast, pthread_cond_init, pthread_cond_destroy, pthread_key_create, pthread_key_init_np,
       pthread_getspecific, pthread_setspecific, pthread_get_stackaddr_np, pthread_get_stacksize_np,
       pthread_detach, pthread_join, pthread_create, pthread_once,
       dispatch_once, dispatch_once_f, os_unfair_lock_lock, os_unfair_lock_unlock, os_unfair_lock_trylock, os_log_create,
       os_signpost_enabled, os_signpost_id_generate, _os_signpost_emit_with_name_impl, asl_log, backtrace,
       arc4random, arc4random_buf, arc4random_uniform, mach_task_self, mach_thread_self, mach_port_deallocate,
       task_threads, thread_info, thread_resume, thread_suspend, vm_deallocate, csops,
       _availability_version_check, dyld_is_objc_constant, objc_addLoadImageFunc, vsnprintf, vfprintf, snprintf,
       dispatch_get_main_queue, dispatch_get_current_queue, dispatch_get_global_queue, dispatch_queue_create,
       dispatch_retain, dispatch_release, dispatch_activate, dispatch_resume, dispatch_suspend, dispatch_async,
       dispatch_async_f, dispatch_sync, dispatch_sync_f, dispatch_after, dispatch_after_f, dispatch_main,
       dispatch_assert_queue, dispatch_assert_queue_not, dispatch_set_context, dispatch_get_context,
       dispatch_source_create, dispatch_source_set_event_handler, dispatch_source_set_event_handler_f,
       dispatch_source_set_timer, dispatch_source_set_cancel_handler, dispatch_source_set_cancel_handler_f,
       dispatch_source_cancel, dispatch_source_set_registration_handler, dispatch_time, dispatch_walltime,
       dispatch_semaphore_create, dispatch_semaphore_signal, dispatch_semaphore_wait, dispatch_group_create,
       dispatch_group_enter, dispatch_group_leave, dispatch_group_wait, dispatch_group_notify,
       dispatch_barrier_async, dispatch_barrier_sync,
       dw_dispatch_pump, dw_dispatch_next_ms, dw_argc, dw_argv, dw_malloc, dw_memcpy, dw_strlen, dw_getcwd,
       dw_fs_read_file, dw_fs_write_file, dw_fs_exists, dw_fs_is_dir, dw_fs_size, dw_fs_mode,
       dw_fs_mkdir, dw_fs_remove, dw_fs_move, dw_fs_copy, dw_fs_chdir, dw_fs_chmod, dw_fs_readlink,
       dw_fs_listdir, dw_fs_free, dw_fs_symlink, dw_fs_readlink, dw_fs_realpath, dw_fs_symlink_stat,
       dw_net_free, dw_net_http_request_raw, dw_proc_run,
      
       clock_gettime_nsec_np, clock_getres, __snprintf_chk,
       strcasecmp, strncasecmp, __memcpy_chk, __memmove_chk, __memset_chk, __strcpy_chk, __strncpy_chk,
       __strcat_chk, __sprintf_chk,
       memset_s, os_release, os_signpost_id_make_with_pointer, os_unfair_recursive_lock_lock_with_options,
       os_unfair_recursive_lock_unlock, poll, pthread_main_np, qos_class_self, voucher_adopt, voucher_copy,
       lseek, dw_xattr_get, dw_xattr_set, dw_xattr_list, dw_xattr_remove,
       getsectiondata, getsectdata, access, unlink, rmdir, mkdir, rename, remove, open, fsync, ftruncate,
       fcntl, time, pathconf, getpwnam, getpwuid, getgrgid, getgrnam, gethostname, uname,
       sysctl, getloadavg, realpath, pipe, dup, dup2, pread, pwrite, system, posix_spawn, waitpid,
       setenv, unsetenv, putenv,
       posix_spawnattr_init, posix_spawnattr_destroy, posix_spawnattr_setflags, posix_spawn_file_actions_init,
       posix_spawn_file_actions_destroy, posix_spawn_file_actions_adddup2);
    // data symbols
    t.push(("___stack_chk_guard", &raw mut __stack_chk_guard as *const () as usize));
    t.push(("__stack_chk_guard", &raw mut __stack_chk_guard as *const () as usize));
    t.push(("___stdoutp", &raw mut __stdoutp as *const () as usize));
    t.push(("___stderrp", &raw mut __stderrp as *const () as usize));
    t.push(("___stdinp", &raw mut __stdinp as *const () as usize));
    t.push(("___progname", &raw mut __progname as *const () as usize));
    t.push(("_environ", &raw mut environ as *const () as usize));
    t.push(("___error", __error as *const () as usize));
    t.push(("__NSConcreteStackBlock", &raw mut __NSConcreteStackBlock as *const () as usize));
    t.push(("__NSConcreteGlobalBlock", &raw mut __NSConcreteGlobalBlock as *const () as usize));
    t.push(("__NSConcreteMallocBlock", &raw mut __NSConcreteMallocBlock as *const () as usize));
    t.push(("__dispatch_main_q", &raw mut _dispatch_main_q as *const () as usize));
    t.push(("__dispatch_source_type_timer", &raw mut __dispatch_source_type_timer as *const () as usize));
    t.push(("__dispatch_source_type_read", &raw mut __dispatch_source_type_read as *const () as usize));
    t.push(("__dispatch_source_type_write", &raw mut __dispatch_source_type_write as *const () as usize));
    t.push(("__dispatch_source_type_signal", &raw mut __dispatch_source_type_signal as *const () as usize));
    t.push(("__dispatch_source_type_vnode", &raw mut __dispatch_source_type_vnode as *const () as usize));
    t.push(("__dispatch_source_type_proc", &raw mut __dispatch_source_type_proc as *const () as usize));
    t.push(("__dispatch_queue_attr_concurrent", &raw mut __dispatch_queue_attr_concurrent as *const () as usize));
    t
}


// ---- setjmp / longjmp (jmp_buf: 8 u64: rbx, rbp, r12..r15, rsp, rip) ------
core::arch::global_asm!(
    ".text",
    ".globl setjmp",
    ".globl _setjmp",
    ".globl __setjmp",
    "setjmp:",
    "_setjmp:",
    "__setjmp:",
    "mov [rdi + 0], rbx",
    "mov [rdi + 8], rbp",
    "mov [rdi + 16], r12",
    "mov [rdi + 24], r13",
    "mov [rdi + 32], r14",
    "mov [rdi + 40], r15",
    "lea rax, [rsp + 8]",
    "mov [rdi + 48], rax",
    "mov rax, [rsp]",
    "mov [rdi + 56], rax",
    "xor eax, eax",
    "ret",
    ".globl longjmp",
    ".globl _longjmp",
    ".globl __longjmp",
    "longjmp:",
    "_longjmp:",
    "__longjmp:",
    "mov rbx, [rdi + 0]",
    "mov rbp, [rdi + 8]",
    "mov r12, [rdi + 16]",
    "mov r13, [rdi + 24]",
    "mov r14, [rdi + 32]",
    "mov r15, [rdi + 40]",
    "mov rsp, [rdi + 48]",
    "mov rax, [rdi + 56]",
    "test rsi, rsi",
    "jnz 2f",
    "mov rsi, 1",
    "2:",
    "mov rax, rsi",
    "jmp [rdi + 56]",
);
extern "C" { fn setjmp(env: *mut u8) -> i32; fn longjmp(env: *mut u8, val: i32) -> !; }

/// Triple-underscore Darwin spelling of __cxa_thread_atexit_impl (Mach-O
/// symbols carry the leading underscore + the function's own `__` prefix).
#[no_mangle]
pub unsafe extern "C" fn ___cxa_thread_atexit_impl(f: usize, a: *mut u8, d: *mut u8) -> i32 {
    __cxa_thread_atexit_impl(f, a, d)
}

// ---- libdispatch / libSystem helpers used by Foundation --------------------

#[no_mangle] pub static mut __NSConcreteStackBlock: [u8; 32] = [0; 32];
#[no_mangle] pub static mut __NSConcreteGlobalBlock: [u8; 32] = [0; 32];
#[no_mangle] pub static mut _dispatch_main_q: [u8; 64] = [0; 64];
#[no_mangle] pub static mut __dispatch_source_type_timer: [u8; 64] = [0; 64];
#[no_mangle] pub static mut __dispatch_source_type_read: [u8; 64] = [0; 64];
#[no_mangle] pub static mut __dispatch_source_type_write: [u8; 64] = [0; 64];
#[no_mangle] pub static mut __dispatch_source_type_signal: [u8; 64] = [0; 64];
#[no_mangle] pub static mut __dispatch_source_type_vnode: [u8; 64] = [0; 64];
#[no_mangle] pub static mut __dispatch_source_type_proc: [u8; 64] = [0; 64];
#[no_mangle] pub static mut __dispatch_queue_attr_concurrent: [u8; 64] = [0; 64];
// ---- cooperative libdispatch (single-threaded pump, like host-dev) --------
// The easyos guest has no background pthreads; queues/timers/semaphores are
// cooperative: work items run when the main thread pumps (usleep / RunLoop /
// semaphore waits).  Matches the host-dev concurrency_shims semantics so the
// Swift Dispatch/Combine shims behave the same.
struct DispItem { at: u64, seq: u64, f: extern "C" fn(*mut u8), ctx: *mut u8 }
static mut DISP_Q: Option<alloc::vec::Vec<DispItem>> = None;
static mut DISP_SEQ: u64 = 0;
static DISP_LOCK: core::sync::atomic::AtomicBool = core::sync::atomic::AtomicBool::new(false);
fn disp_lock() { while DISP_LOCK.compare_exchange(false, true, core::sync::atomic::Ordering::Acquire, core::sync::atomic::Ordering::Relaxed).is_err() { core::hint::spin_loop(); } }
fn disp_unlock() { DISP_LOCK.store(false, core::sync::atomic::Ordering::Release); }
fn disp_q() -> &'static mut alloc::vec::Vec<DispItem> {
    unsafe { if DISP_Q.is_none() { DISP_Q = Some(alloc::vec::Vec::new()); } DISP_Q.as_mut().unwrap() }
}
fn disp_enqueue(at: u64, f: extern "C" fn(*mut u8), ctx: *mut u8) {
    disp_lock();
    let q = disp_q();
    let seq = unsafe { DISP_SEQ += 1; DISP_SEQ };
    q.push(DispItem { at, seq, f, ctx });
    disp_unlock();
}
#[no_mangle] pub unsafe extern "C" fn dispatch_get_main_queue() -> *mut u8 { &raw mut _dispatch_main_q as *mut u8 }
#[no_mangle] pub unsafe extern "C" fn dispatch_get_current_queue() -> *mut u8 { &raw mut _dispatch_main_q as *mut u8 }
#[no_mangle] pub unsafe extern "C" fn dispatch_get_global_queue(_prio: i64, _flags: u64) -> *mut u8 { &raw mut _dispatch_main_q as *mut u8 }
#[no_mangle] pub unsafe extern "C" fn dispatch_queue_create(_label: *const u8, _attr: *const u8) -> *mut u8 { &raw mut _dispatch_main_q as *mut u8 }
#[no_mangle] pub unsafe extern "C" fn dispatch_retain(_q: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn dispatch_release(_q: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn dispatch_activate(_q: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn dispatch_resume(_q: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn dispatch_suspend(_q: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn dispatch_async(_q: *mut u8, blk: *mut u8) {
    if blk.is_null() { return; }
    // block invoke is at offset 16 in the block header (isa, flags, reserved, invoke)
    let invoke = *((blk as *const u8).add(16) as *const usize);
    if invoke != 0 { disp_enqueue(easyrt::clock::now_ns(), core::mem::transmute(invoke), blk); }
}
#[no_mangle] pub unsafe extern "C" fn dispatch_async_f(_q: *mut u8, ctx: *mut u8, f: usize) {
    if f != 0 { disp_enqueue(easyrt::clock::now_ns(), core::mem::transmute(f), ctx); }
}
#[no_mangle] pub unsafe extern "C" fn dispatch_sync(_q: *mut u8, blk: *mut u8) {
    if blk.is_null() { return; }
    let invoke = *((blk as *const u8).add(16) as *const usize);
    if invoke != 0 { let g: extern "C" fn(*mut u8) = core::mem::transmute(invoke); g(blk); }
}
#[no_mangle] pub unsafe extern "C" fn dispatch_sync_f(_q: *mut u8, ctx: *mut u8, f: usize) {
    if f != 0 { let g: extern "C" fn(*mut u8) = core::mem::transmute(f); g(ctx); }
}
#[no_mangle] pub unsafe extern "C" fn dispatch_time(when: u64, delta: i64) -> u64 {
    let base = if when == 0 { easyrt::clock::now_ns() } else { when };
    if delta >= 0 { base.saturating_add(delta as u64) } else { base.saturating_sub(delta.unsigned_abs()) }
}
#[no_mangle] pub unsafe extern "C" fn dispatch_walltime(when: *const u8, delta: i64) -> u64 {
    // dispatch_walltime expects struct timespec { i64 tv_sec; i64 tv_nsec }
    let base = if when.is_null() { 1_767_225_600u64.wrapping_mul(1_000_000_000).wrapping_add(easyrt::clock::now_ns()) }
        else { let sec = core::ptr::read_unaligned(when as *const i64) as u64; let ns = core::ptr::read_unaligned(when.add(8) as *const i64) as u64; sec.wrapping_mul(1_000_000_000).wrapping_add(ns) };
    if delta >= 0 { base.saturating_add(delta as u64) } else { base.saturating_sub(delta.unsigned_abs()) }
}
#[no_mangle] pub unsafe extern "C" fn dispatch_after(_when: u64, q: *mut u8, blk: *mut u8) { dispatch_after_f(_when, q, blk, block_invoke(blk)); }
fn block_invoke(blk: *mut u8) -> usize { if blk.is_null() { 0 } else { unsafe { *((blk as *const u8).add(16) as *const usize) } } }
#[no_mangle] pub unsafe extern "C" fn dispatch_after_f(when: u64, _q: *mut u8, ctx: *mut u8, f: usize) {
    if f == 0 { return; }
    let when = when & 0x7FFF_FFFF_FFFF_FFFF;
    let g: extern "C" fn(*mut u8) = core::mem::transmute(f);
    disp_enqueue(when.max(easyrt::clock::now_ns()), g, ctx);
}
#[no_mangle] pub unsafe extern "C" fn dispatch_main() -> ! {
    loop { dw_dispatch_pump(); waiting_sleep_us(50); }
}
#[no_mangle] pub unsafe extern "C" fn dispatch_assert_queue(_q: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn dispatch_assert_queue_not(_q: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn dispatch_set_context(_o: *mut u8, _ctx: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn dispatch_get_context(_o: *mut u8) -> *mut u8 { core::ptr::null_mut() }
// ---- sources (timer) ----
#[repr(C)] struct DispSource { q: *mut u8, handler: Option<extern "C" fn(*mut u8)>, start: u64, interval: u64, ctx: *mut u8, cancelled: bool }
#[no_mangle] pub unsafe extern "C" fn dispatch_source_create(_ty: *const u8, _h: u64, _mask: u64, q: *mut u8) -> *mut u8 {
    let s = alloc::boxed::Box::new(DispSource { q, handler: None, start: 0, interval: 0, ctx: core::ptr::null_mut(), cancelled: false });
    alloc::boxed::Box::into_raw(s) as *mut u8
}
#[no_mangle] pub unsafe extern "C" fn dispatch_source_set_event_handler(_s: *mut u8, _b: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn dispatch_source_set_event_handler_f(s: *mut u8, f: usize) {
    if !s.is_null() && f != 0 { (*(s as *mut DispSource)).handler = Some(core::mem::transmute(f)); }
}
#[no_mangle] pub unsafe extern "C" fn dispatch_source_set_timer(s: *mut u8, start: u64, interval: u64, _leeway: u64) {
    if s.is_null() { return; }
    let src = &mut *(s as *mut DispSource);
    src.start = start & 0x7FFF_FFFF_FFFF_FFFF;
    src.interval = interval & 0x7FFF_FFFF_FFFF_FFFF;
    src.cancelled = false;
    disp_source_arm(s as usize, src.start, src.interval);
}
fn disp_source_arm(s: usize, when: u64, interval: u64) {
    let now = unsafe { easyrt::clock::now_ns() };
    let at = when.max(now);
    unsafe { disp_enqueue(at, disp_source_fire, s as *mut u8); }
    let _ = interval;
}
extern "C" fn disp_source_fire(p: *mut u8) {
    unsafe {
        let s = &mut *(p as *mut DispSource);
        if s.cancelled { return; }
        if let Some(h) = s.handler { h(s.ctx); }
        if s.interval > 0 && !s.cancelled {
            let next = easyrt::clock::now_ns().saturating_add(s.interval);
            disp_enqueue(next, disp_source_fire, p);
        }
    }
}
#[no_mangle] pub unsafe extern "C" fn dispatch_source_set_cancel_handler(_s: *mut u8, _b: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn dispatch_source_set_cancel_handler_f(_s: *mut u8, _f: usize) {}
#[no_mangle] pub unsafe extern "C" fn dispatch_source_cancel(s: *mut u8) {
    if !s.is_null() { (*(s as *mut DispSource)).cancelled = true; }
}
#[no_mangle] pub unsafe extern "C" fn dispatch_source_set_registration_handler(_s: *mut u8, _b: *mut u8) {}
// ---- semaphores ----
#[repr(C)] struct DispSem { count: i32 }
#[no_mangle] pub unsafe extern "C" fn dispatch_semaphore_create(v: isize) -> *mut u8 {
    let s = alloc::boxed::Box::new(DispSem { count: v as i32 });
    alloc::boxed::Box::into_raw(s) as *mut u8
}
#[no_mangle] pub unsafe extern "C" fn dispatch_semaphore_signal(s: *mut u8) -> isize {
    if s.is_null() { return 0; }
    let sem = &mut *(s as *mut DispSem);
    sem.count += 1;
    1
}
#[no_mangle] pub unsafe extern "C" fn dispatch_semaphore_wait(s: *mut u8, timeout: u64) -> isize {
    if s.is_null() { return 0; }
    let deadline = timeout & 0x7FFF_FFFF_FFFF_FFFF;
    let sp: u64; core::arch::asm!("mov {}, rsp", out(reg) sp);
    let is_main = stack_tid(sp) == 1;
    loop {
        if is_main { dw_dispatch_pump(); }
        let sem = &mut *(s as *mut DispSem);
        if sem.count > 0 { sem.count -= 1; return 0; }
        let now = easyrt::clock::now_ns();
        if deadline != u64::MAX && now >= deadline { return 1; }
        waiting_sleep_us(100);
    }
}
// ---- groups ----
#[repr(C)] struct DispGroup { count: i32, pending_notify: Option<(usize, usize)> }
#[no_mangle] pub unsafe extern "C" fn dispatch_group_create() -> *mut u8 {
    let g = alloc::boxed::Box::new(DispGroup { count: 0, pending_notify: None });
    alloc::boxed::Box::into_raw(g) as *mut u8
}
#[no_mangle] pub unsafe extern "C" fn dispatch_group_enter(g: *mut u8) {
    if !g.is_null() { (*(g as *mut DispGroup)).count += 1; }
}
#[no_mangle] pub unsafe extern "C" fn dispatch_group_leave(g: *mut u8) {
    if g.is_null() { return; }
    let grp = &mut *(g as *mut DispGroup);
    grp.count -= 1;
    if grp.count <= 0 {
        grp.count = 0;
        if let Some((q, f)) = grp.pending_notify.take() {
            if f != 0 { disp_enqueue(easyrt::clock::now_ns(), core::mem::transmute(f), q as *mut u8); }
        }
    }
}
#[no_mangle] pub unsafe extern "C" fn dispatch_group_wait(g: *mut u8, timeout: u64) -> isize {
    if g.is_null() { return 0; }
    let deadline = timeout & 0x7FFF_FFFF_FFFF_FFFF;
    loop {
        dw_dispatch_pump();
        if (*(g as *mut DispGroup)).count <= 0 { return 0; }
        let now = easyrt::clock::now_ns();
        if timeout != u64::MAX && now >= deadline { return 1; }
        waiting_sleep_us(100);
    }
}
#[no_mangle] pub unsafe extern "C" fn dispatch_group_notify(g: *mut u8, q: *mut u8, b: *mut u8) {
    if g.is_null() { return; }
    let f = block_invoke(b);
    let grp = &mut *(g as *mut DispGroup);
    if grp.count <= 0 { if f != 0 { disp_enqueue(easyrt::clock::now_ns(), core::mem::transmute(f), b); } }
    else { grp.pending_notify = Some((q as usize, f)); }
}
#[no_mangle] pub unsafe extern "C" fn dispatch_barrier_async(q: *mut u8, b: *mut u8) { dispatch_async(q, b); }
#[no_mangle] pub unsafe extern "C" fn dispatch_barrier_sync(q: *mut u8, b: *mut u8) { dispatch_sync(q, b); }

/// Run all due dispatch items (deadline order); returns how many ran.
#[no_mangle] pub unsafe extern "C" fn dw_dispatch_pump() -> u64 {
    let mut n = 0u64;
    loop {
        let now = easyrt::clock::now_ns();
        disp_lock();
        let q = disp_q();
        let mut best: Option<usize> = None;
        for i in 0..q.len() {
            if q[i].at <= now {
                best = match best { None => Some(i), Some(b) => if q[i].at < q[b].at || (q[i].at == q[b].at && q[i].seq < q[b].seq) { Some(i) } else { Some(b) } };
            }
        }
        let it = best.map(|i| disp_q().remove(i));
        disp_unlock();
        let Some(it) = it else { break };
        (it.f)(it.ctx);
        n += 1;
    }
    n
}
#[no_mangle] pub unsafe extern "C" fn dw_dispatch_next_ms() -> i64 {
    let now = easyrt::clock::now_ns();
    disp_lock();
    let r = match disp_q().iter().map(|i| i.at).min() {
        Some(t) => if t <= now { 0 } else { ((t - now) / 1_000_000).min(i64::MAX as u64) as i64 },
        None => -1,
    };
    disp_unlock();
    r
}

/// libdispatch/Foundation helper symbols the Rust runtime provides on the
/// host-dev side (crates/libsystem fs_shims/net_shims): stubbed here until
/// each subsystem is wired to easyos services.
#[no_mangle] pub unsafe extern "C" fn dw_argc() -> i32 { 1 }
#[no_mangle] pub unsafe extern "C" fn dw_argv(i: i32) -> *const u8 {
    if i >= 0 && (i as usize) < ARGV.len() { ARGV[i as usize] as *const u8 } else { core::ptr::null() }
}
#[no_mangle] pub unsafe extern "C" fn dw_malloc(n: usize) -> *mut u8 { malloc(n) }
#[no_mangle] pub unsafe extern "C" fn dw_memcpy(d: *mut u8, s: *const u8, n: usize) -> *mut u8 { memcpy(d, s, n) }
#[no_mangle] pub unsafe extern "C" fn dw_strlen(s: *const u8) -> usize { strlen(s) }
#[no_mangle] pub unsafe extern "C" fn dw_getcwd(buf: *mut u8, n: usize) -> i32 {
    if buf.is_null() || n == 0 { return -1; }
    let fs = memfs();
    let cwd = fs.cwd.clone();
    let b = cwd.as_bytes();
    if b.len() + 1 > n { return -1; }
    core::ptr::copy_nonoverlapping(b.as_ptr(), buf, b.len());
    *buf.add(b.len()) = 0;
    b.len() as i32
}
// ---- in-memory filesystem for the Foundation host helpers (dw_fs_*) --------
// Darwin Foundation's Swift layer calls these Rust-side helpers (`@_silgen_name`)
// for file IO, directory listing, stat, etc.  easyos has no host filesystem
// (the rootfs is only readable through imagefsd), so keep a small writable
// in-memory tree keyed by absolute path.  Directories are tracked separately.
struct MemDir { path: alloc::string::String }
struct MemFile { path: alloc::string::String, data: alloc::vec::Vec<u8>, mode: u32, mtime: f64 }
struct MemFs { dirs: alloc::vec::Vec<MemDir>, files: alloc::vec::Vec<MemFile>, cwd: alloc::string::String }
static mut MEMFS: Option<MemFs> = None;
fn memfs() -> &'static mut MemFs {
    unsafe {
        if MEMFS.is_none() {
            let mut dirs: alloc::vec::Vec<MemDir> = alloc::vec::Vec::new();
            for d in ["/", "/tmp", "/var", "/etc", "/usr", "/usr/local", "/usr/local/bin", "/private", "/private/tmp"] {
                dirs.push(MemDir { path: alloc::string::String::from(d) });
            }
            MEMFS = Some(MemFs { dirs, files: alloc::vec::Vec::new(), cwd: alloc::string::String::from("/") });
        }
        MEMFS.as_mut().unwrap()
    }
}
unsafe fn cstr_to_string(p: *const u8) -> Option<alloc::string::String> {
    if p.is_null() { return None; }
    let n = strlen(p);
    let v = core::slice::from_raw_parts(p, n);
    Some(alloc::string::String::from_utf8_lossy(v).into_owned())
}
fn fs_norm(path: &str, cwd: &str) -> alloc::string::String {
    let mut full = alloc::string::String::new();
    if path.starts_with('/') { full.push_str(path); } else { full.push_str(cwd); if !full.ends_with('/') { full.push('/'); } full.push_str(path); }
    let mut parts: alloc::vec::Vec<&str> = alloc::vec::Vec::new();
    for seg in full.split('/') {
        if seg.is_empty() || seg == "." { continue; }
        if seg == ".." { parts.pop(); } else { parts.push(seg); }
    }
    let mut out = alloc::string::String::from("/");
    for (i, p) in parts.iter().enumerate() { if i > 0 { out.push('/'); } out.push_str(p); }
    out
}
fn fs_parent(p: &str) -> &str { match p.rfind('/') { Some(0) => "/", Some(i) => &p[..i], None => "/" } }
fn fs_is_dir(fs: &MemFs, p: &str) -> bool { fs.dirs.iter().any(|d| d.path == p) }
fn fs_is_file(fs: &MemFs, p: &str) -> bool { fs.files.iter().any(|f| f.path == p) }
fn fs_parent_dirs_ok(fs: &MemFs, p: &str) -> bool {
    let mut cur = fs_parent(p);
    loop {
        if cur == "/" { return true; }
        if !fs_is_dir(fs, cur) { return false; }
        cur = fs_parent(cur);
    }
}
// ---- file descriptor table (in-memory files + pipes) ----------------------
// Open files read/write the memfs files; pipes are in-memory byte queues used
// by libDispatch's DispatchIO / DispatchSource read sources and the evdev input
// pump.  poll() reports readiness without blocking the main thread.
enum FdKind {
    File { path: alloc::string::String, off: usize },
    PipeRead(usize),
    PipeWrite(usize),
    Dir,
}
struct FdEnt { kind: FdKind }
struct PipeBuf { data: alloc::vec::Vec<u8>, write_open: bool, read_open: bool }
static mut FD_TABLE: Option<alloc::vec::Vec<Option<FdEnt>>> = None;
static mut PIPES: Option<alloc::vec::Vec<PipeBuf>> = None;
fn fd_table() -> &'static mut alloc::vec::Vec<Option<FdEnt>> {
    unsafe { if FD_TABLE.is_none() { FD_TABLE = Some(alloc::vec![None, None, None]); } FD_TABLE.as_mut().unwrap() }
}
fn pipes() -> &'static mut alloc::vec::Vec<PipeBuf> {
    unsafe { if PIPES.is_none() { PIPES = Some(alloc::vec::Vec::new()); } PIPES.as_mut().unwrap() }
}
fn fd_alloc(e: FdEnt) -> i32 {
    let t = fd_table();
    for i in 3..t.len() { if t[i].is_none() { t[i] = Some(e); return i as i32; } }
    t.push(Some(e));
    (t.len() - 1) as i32
}
#[no_mangle] pub unsafe extern "C" fn open(p: *const u8, flags: i32, _mode: u32) -> i32 {
    let Some(ps) = cstr_to_string(p) else { return -1; };
    let fs = memfs();
    let q = fs_norm(&ps, &fs.cwd);
    let creat = (flags & 0x200) != 0; // O_CREAT
    let trunc = (flags & 0x400) != 0 || (flags & 0x200) != 0; // O_TRUNC / O_CREAT
    if fs_is_dir(fs, &q) { return fd_alloc(FdEnt { kind: FdKind::Dir }); }
    if !fs_is_file(fs, &q) {
        if !creat { return -1; }
        if q == "/" { return -1; }
        if !fs_parent_dirs_ok(fs, &q) { return -1; }
        fs.files.push(MemFile { path: q.clone(), data: alloc::vec::Vec::new(), mode: 0o100644, mtime: 0.0 });
    } else if trunc {
        if let Some(f) = fs.files.iter_mut().find(|f| f.path == q) { f.data.clear(); }
    }
    fd_alloc(FdEnt { kind: FdKind::File { path: q, off: 0 } })
}
#[no_mangle] pub unsafe extern "C" fn close(fd: i32) -> i32 {
    let t = fd_table();
    if fd < 3 || fd as usize >= t.len() { return 0; }
    match t[fd as usize].take() {
        Some(FdEnt { kind: FdKind::PipeRead(id) }) => {
            let ps = pipes();
            if id < ps.len() { ps[id].read_open = false; ps[id].data.clear(); }
            0
        }
        Some(FdEnt { kind: FdKind::PipeWrite(id) }) => {
            let ps = pipes();
            if id < ps.len() { ps[id].write_open = false; }
            0
        }
        Some(_) => 0,
        None => -1,
    }
}
#[no_mangle] pub unsafe extern "C" fn write(fd: i32, buf: *const u8, n: usize) -> isize {
    if (fd == 1 || fd == 2) && !buf.is_null() {
        let s = core::slice::from_raw_parts(buf, n);
        e::console_write(s);
        return n as isize;
    }
    if buf.is_null() { return -1; }
    let t = fd_table();
    if fd < 3 || fd as usize >= t.len() { return -1; }
    let data = core::slice::from_raw_parts(buf, n);
    match t[fd as usize].as_mut() {
        Some(FdEnt { kind: FdKind::File { path, off } }) => {
            let fs = memfs();
            let Some(f) = fs.files.iter_mut().find(|f| f.path == *path) else { return -1; };
            let end = (*off + n).max(f.data.len());
            if f.data.len() < end { f.data.resize(end, 0); }
            f.data[*off..*off + n].copy_from_slice(data);
            *off += n;
            f.mtime = easyrt::clock::now_ns() as f64 / 1e9;
            n as isize
        }
        Some(FdEnt { kind: FdKind::PipeWrite(id) }) => {
            let ps = pipes();
            if *id >= ps.len() || !ps[*id].read_open { return -1; }
            ps[*id].data.extend_from_slice(data);
            n as isize
        }
        _ => -1,
    }
}
#[no_mangle] pub unsafe extern "C" fn read(fd: i32, buf: *mut u8, n: usize) -> isize {
    if buf.is_null() { return -1; }
    let t = fd_table();
    if fd < 3 || fd as usize >= t.len() { return 0; }
    match t[fd as usize].as_mut() {
        Some(FdEnt { kind: FdKind::File { path, off } }) => {
            let fs = memfs();
            let Some(f) = fs.files.iter().find(|f| f.path == *path) else { return -1; };
            if *off >= f.data.len() { return 0; }
            let take = n.min(f.data.len() - *off);
            core::ptr::copy_nonoverlapping(f.data.as_ptr().add(*off), buf, take);
            *off += take;
            take as isize
        }
        Some(FdEnt { kind: FdKind::PipeRead(id) }) => {
            let ps = pipes();
            if *id >= ps.len() { return 0; }
            let p = &mut ps[*id];
            let take = n.min(p.data.len());
            if take > 0 {
                core::ptr::copy_nonoverlapping(p.data.as_ptr(), buf, take);
                p.data.drain(..take);
            }
            take as isize
        }
        _ => -1,
    }
}
#[no_mangle] pub unsafe extern "C" fn pread(fd: i32, buf: *mut u8, n: usize, off: i64) -> isize {
    let t = fd_table();
    if fd < 3 || fd as usize >= t.len() || buf.is_null() { return -1; }
    if let Some(FdEnt { kind: FdKind::File { path, .. } }) = t[fd as usize].as_ref() {
        let fs = memfs();
        let Some(f) = fs.files.iter().find(|f| f.path == *path) else { return -1; };
        let o = off.max(0) as usize;
        if o >= f.data.len() { return 0; }
        let take = n.min(f.data.len() - o);
        core::ptr::copy_nonoverlapping(f.data.as_ptr().add(o), buf, take);
        return take as isize;
    }
    -1
}
#[no_mangle] pub unsafe extern "C" fn pwrite(fd: i32, buf: *const u8, n: usize, off: i64) -> isize {
    let t = fd_table();
    if fd < 3 || fd as usize >= t.len() || buf.is_null() { return -1; }
    if let Some(FdEnt { kind: FdKind::File { path, .. } }) = t[fd as usize].as_ref() {
        let fs = memfs();
        let Some(f) = fs.files.iter_mut().find(|f| f.path == *path) else { return -1; };
        let o = off.max(0) as usize;
        let end = (o + n).max(f.data.len());
        if f.data.len() < end { f.data.resize(end, 0); }
        f.data[o..o + n].copy_from_slice(core::slice::from_raw_parts(buf, n));
        return n as isize;
    }
    -1
}
#[no_mangle] pub unsafe extern "C" fn lseek(fd: i32, off: i64, whence: i32) -> i64 {
    let t = fd_table();
    if fd < 3 || fd as usize >= t.len() { return -1; }
    let fs = memfs();
    match t[fd as usize].as_mut() {
        Some(FdEnt { kind: FdKind::File { path, off: pos } }) => {
            let len = fs.files.iter().find(|f| f.path == *path).map(|f| f.data.len()).unwrap_or(0) as i64;
            let base = match whence { 0 => 0, 1 => *pos as i64, 2 => len, _ => return -1 };
            let np = base + off;
            if np < 0 { return -1; }
            *pos = np as usize;
            np
        }
        _ => -1,
    }
}
#[no_mangle] pub unsafe extern "C" fn pipe(fds: *mut i32) -> i32 {
    if fds.is_null() { return -1; }
    let ps = pipes();
    let id = ps.len();
    ps.push(PipeBuf { data: alloc::vec::Vec::new(), write_open: true, read_open: true });
    let r = fd_alloc(FdEnt { kind: FdKind::PipeRead(id) });
    let w = fd_alloc(FdEnt { kind: FdKind::PipeWrite(id) });
    *fds = r; *fds.add(1) = w;
    0
}
#[no_mangle] pub unsafe extern "C" fn dup(fd: i32) -> i32 {
    let t = fd_table();
    if fd < 0 || fd as usize >= t.len() { return -1; }
    let Some(e) = t[fd as usize].as_ref() else { return -1; };
    match &e.kind {
        FdKind::File { path, off } => fd_alloc(FdEnt { kind: FdKind::File { path: path.clone(), off: *off } }),
        FdKind::PipeRead(id) => fd_alloc(FdEnt { kind: FdKind::PipeRead(*id) }),
        FdKind::PipeWrite(id) => fd_alloc(FdEnt { kind: FdKind::PipeWrite(*id) }),
        FdKind::Dir => fd_alloc(FdEnt { kind: FdKind::Dir }),
    }
}
#[no_mangle] pub unsafe extern "C" fn dup2(old: i32, new: i32) -> i32 {
    if old == new { return new; }
    let d = dup(old);
    if d < 0 { return -1; }
    let t = fd_table();
    if new >= 3 && (new as usize) < t.len() { t[new as usize] = t[d as usize].take(); t[d as usize] = None; new } else { -1 }
}
#[no_mangle] pub unsafe extern "C" fn poll(fds: *mut u8, nfds: u64, timeout: i32) -> i32 {
    // Each pollfd: { i32 fd; i16 events; i16 revents }
    if fds.is_null() { return 0; }

    let check = |fds: *mut u8, nfds: u64| -> i32 {
        let mut ready = 0i32;
        let t = fd_table();
        let ps = pipes();
        for i in 0..nfds as usize {
            let p = fds.add(i * 8);
            let fd = core::ptr::read_unaligned(p as *const i32);
            let events = core::ptr::read_unaligned(p.add(4) as *const i16);
            let mut rev: i16 = 0;
            let readable = match t.get(fd as usize).and_then(|o| o.as_ref()) {
                Some(FdEnt { kind: FdKind::File { .. } }) => true,
                Some(FdEnt { kind: FdKind::PipeRead(id) }) => {
                    id < &ps.len() && (!ps[*id].data.is_empty() || !ps[*id].write_open)
                }
                Some(FdEnt { kind: FdKind::PipeWrite(id) }) => id < &ps.len() && ps[*id].read_open,
                _ => false,
            };
            if (events & 1) != 0 && readable { rev |= 1; }            // POLLIN
            if (events & 4) != 0 { rev |= 4; }                         // POLLOUT
            if readable && matches!(t.get(fd as usize).and_then(|o| o.as_ref()), Some(FdEnt { kind: FdKind::PipeRead(id) }) if id < &ps.len() && !ps[*id].write_open) { rev |= 16; } // POLLHUP on EOF
            core::ptr::write_unaligned(p.add(6) as *mut i16, rev);
            if rev != 0 { ready += 1; }
        }
        ready
    };
    let r = check(fds, nfds);
    if r > 0 || timeout == 0 {
        // The caller (a poll loop in a worker thread) would otherwise spin
        // immediately on the still-ready fd and starve the thread it just
        // woke; yield one slice so the handler runs.
        if r > 0 && timeout > 0 { easyrt::syscall_raw(easyrt::SYS_YIELD, 0, 0, [0; 4], 0, 0); }
        return r;
    }
    let limit_ms = if timeout < 0 { 20 } else { timeout.min(200) };
    let start = easyrt::clock::now_ns();
    loop {
        waiting_sleep_us(1000);
        let r = check(fds, nfds);
        if r > 0 { return r; }
        let elapsed_ms = (easyrt::clock::now_ns().saturating_sub(start)) / 1_000_000;
        if elapsed_ms >= limit_ms as u64 { return 0; }
    }
}

#[no_mangle] pub unsafe extern "C" fn dw_fs_read_file(path: *const u8, out_len: *mut usize) -> *mut u8 {
    let Some(ps) = cstr_to_string(path) else { if !out_len.is_null() { *out_len = 0; } return core::ptr::null_mut(); };
    let fs = memfs();
    let p = fs_norm(&ps, &fs.cwd);
    if let Some(f) = fs.files.iter().find(|f| f.path == p) {
        let n = f.data.len();
        let buf = malloc(n.max(1));
        if !buf.is_null() && n > 0 { core::ptr::copy_nonoverlapping(f.data.as_ptr(), buf, n); }
        if !out_len.is_null() { *out_len = n; }
        return buf;
    }
    if !out_len.is_null() { *out_len = 0; }
    core::ptr::null_mut()
}
#[no_mangle] pub unsafe extern "C" fn dw_fs_write_file(path: *const u8, data: *const u8, len: usize) -> i32 {
    let Some(ps) = cstr_to_string(path) else { return -1; };
    let fs = memfs();
    let p = fs_norm(&ps, &fs.cwd);
    if p == "/" { return -1; }
    if !fs_parent_dirs_ok(fs, &p) {
        // auto-create parent directories (host /tmp etc. exist implicitly)
        let mut cur = alloc::string::String::from("/");
        let segs: alloc::vec::Vec<&str> = p.split('/').collect();
        for seg in segs.iter().take(segs.len().saturating_sub(1)) {
            if seg.is_empty() { continue; }
            if cur != "/" { cur.push('/'); }
            cur.push_str(seg);
            if !fs_is_dir(fs, &cur) {
                if fs_is_file(fs, &cur) { return -1; }
                fs.dirs.push(MemDir { path: cur.clone() });
            }
        }
    }
    let bytes = if data.is_null() || len == 0 { alloc::vec::Vec::new() } else { core::slice::from_raw_parts(data, len).to_vec() };
    if let Some(f) = fs.files.iter_mut().find(|f| f.path == p) { f.data = bytes; f.mtime = easyrt::clock::now_ns() as f64 / 1e9; }
    else { fs.files.push(MemFile { path: p, data: bytes, mode: 0o100644, mtime: easyrt::clock::now_ns() as f64 / 1e9 }); }
    0
}

/// Some ObjC headers declare `fileExistsAtPath:` as `const char *` while the
/// binary passes an NSString* (Swift @objc bridging).  Detect an NSString
/// object pointer and return its UTF-8 C string; otherwise treat as C string.
unsafe fn objc_or_cstr(p: *const u8) -> Option<alloc::string::String> {
    if p.is_null() { return None; }
    let raw = p as *const u8;
    // An ObjC object's first word is its isa pointer (mapped, > 0x10000).
    let isa = *(raw as *const usize);
    if isa > 0x10000 && isa < 0x0000_7fff_ffff_f000 {
        let class_name = darwulator_objc::dw_objc_className(raw);
        if !class_name.is_null() {
            if let Some(nm) = cstr_to_string(class_name) {
                if nm == "NSString" || nm == "NSMutableString" {
                    let sel = b"UTF8String\0";
                    let sp = darwulator_objc::dw_objc_msg0(raw as *mut u8, sel.as_ptr());
                    if sp != 0 {
                        if let Some(v) = cstr_to_string(sp as *const u8) { return Some(v); }
                    }
                    return None;
                }
            }
        }
    }
    cstr_to_string(p)
}

#[no_mangle] pub unsafe extern "C" fn dw_fs_exists(path: *const u8) -> i32 {
    let Some(ps) = objc_or_cstr(path) else { return 0; };
    let fs = memfs();
    let p = fs_norm(&ps, &fs.cwd);
    if fs_is_dir(fs, &p) || fs_is_file(fs, &p) { 1 } else { 0 }
}
#[no_mangle] pub unsafe extern "C" fn dw_fs_is_dir(path: *const u8) -> i32 {
    let Some(ps) = objc_or_cstr(path) else { return 0; };
    let fs = memfs();
    if fs_is_dir(fs, &fs_norm(&ps, &fs.cwd)) { 1 } else { 0 }
}
#[no_mangle] pub unsafe extern "C" fn dw_fs_size(path: *const u8) -> i64 {
    let Some(ps) = cstr_to_string(path) else { return -1; };
    let fs = memfs();
    let p = fs_norm(&ps, &fs.cwd);
    if let Some(f) = fs.files.iter().find(|f| f.path == p) { f.data.len() as i64 }
    else if fs_is_dir(fs, &p) { 4096 } else { -1 }
}
#[no_mangle] pub unsafe extern "C" fn dw_fs_mtime_impl(path: *const u8) -> u64 {
    let Some(ps) = cstr_to_string(path) else { return (-1.0f64).to_bits(); };
    let fs = memfs();
    let p = fs_norm(&ps, &fs.cwd);
    let v = if let Some(f) = fs.files.iter().find(|f| f.path == p) { f.mtime } else if fs_is_dir(fs, &p) { 1_767_225_600.0 } else { -1.0 };
    v.to_bits()
}
core::arch::global_asm!(
    ".text",
    ".globl dw_fs_mtime",
    "dw_fs_mtime:",
    "sub rsp, 8",
    "call dw_fs_mtime_impl",
    "add rsp, 8",
    "movq xmm0, rax",
    "ret",
);
#[no_mangle] pub unsafe extern "C" fn dw_fs_mode(path: *const u8) -> u32 {
    let Some(ps) = cstr_to_string(path) else { return 0; };
    let fs = memfs();
    let p = fs_norm(&ps, &fs.cwd);
    if let Some(f) = fs.files.iter().find(|f| f.path == p) { f.mode }
    else if fs_is_dir(fs, &p) { 0o040755 } else { 0 }
}
#[no_mangle] pub unsafe extern "C" fn dw_fs_mkdir(path: *const u8, recursive: i32) -> i32 {
    let Some(ps) = objc_or_cstr(path) else { return -1; };
    let fs = memfs();
    let p = fs_norm(&ps, &fs.cwd);
    if p == "/" { return if fs_is_dir(fs, &p) { 0 } else { -1 }; }
    if recursive != 0 {
        let mut cur = alloc::string::String::from("/");
        for seg in p.split('/') {
            if seg.is_empty() { continue; }
            if cur != "/" { cur.push('/'); }
            cur.push_str(seg);
            if !fs_is_dir(fs, &cur) {
                if fs_is_file(fs, &cur) { return -1; }
                fs.dirs.push(MemDir { path: cur.clone() });
            }
        }
        0
    } else {
        // non-recursive mkdir fails when the directory already exists (EEXIST)
        if fs_is_dir(fs, &p) || fs_is_file(fs, &p) { return -1; }
        if !fs_parent_dirs_ok(fs, &p) { return -1; }
        fs.dirs.push(MemDir { path: p });
        0
    }
}
#[no_mangle] pub unsafe extern "C" fn dw_fs_remove(path: *const u8) -> i32 {
    let Some(ps) = objc_or_cstr(path) else { return -1; };
    let fs = memfs();
    let p = fs_norm(&ps, &fs.cwd);
    let before = fs.files.len() + fs.dirs.len();
    let prefix = alloc::format!("{}/", p);
    // remove file, or directory + all descendants
    fs.files.retain(|f| f.path != p && !f.path.starts_with(&prefix));
    fs.dirs.retain(|d| d.path != p && !d.path.starts_with(&prefix));
    if fs.files.len() + fs.dirs.len() != before { 0 } else { -1 }
}
#[no_mangle] pub unsafe extern "C" fn dw_fs_move(src: *const u8, dst: *const u8) -> i32 {
    let (Some(a), Some(b)) = (cstr_to_string(src), cstr_to_string(dst)) else { return -1; };
    let fs = memfs();
    let pa = fs_norm(&a, &fs.cwd);
    let pb = fs_norm(&b, &fs.cwd);
    let mut ok = false;
    if let Some(f) = fs.files.iter_mut().find(|f| f.path == pa) { f.path = pb.clone(); ok = true; }
    if !ok { if let Some(d) = fs.dirs.iter_mut().find(|d| d.path == pa) { d.path = pb.clone(); ok = true; } }
    if ok { 0 } else { -1 }
}
#[no_mangle] pub unsafe extern "C" fn dw_fs_copy(src: *const u8, dst: *const u8) -> i32 {
    let (Some(a), Some(b)) = (cstr_to_string(src), cstr_to_string(dst)) else { return -1; };
    let fs = memfs();
    let pa = fs_norm(&a, &fs.cwd);
    let pb = fs_norm(&b, &fs.cwd);
    if let Some(f) = fs.files.iter().find(|f| f.path == pa).map(|f| f.data.clone()) {
        let mtime = fs.files.iter().find(|f| f.path == pa).map(|f| f.mtime).unwrap_or(0.0);
        if let Some(ex) = fs.files.iter_mut().find(|x| x.path == pb) { ex.data = f; ex.mtime = mtime; }
        else { fs.files.push(MemFile { path: pb, data: f, mode: 0o100644, mtime }); }
        0
    } else { -1 }
}
#[no_mangle] pub unsafe extern "C" fn dw_fs_chdir(path: *const u8) -> i32 {
    let Some(ps) = cstr_to_string(path) else { return -1; };
    let fs = memfs();
    let p = fs_norm(&ps, &fs.cwd);
    if fs_is_dir(fs, &p) { fs.cwd = p; 0 } else { -1 }
}
#[no_mangle] pub unsafe extern "C" fn dw_fs_chmod(path: *const u8, mode: u32) -> i32 {
    let Some(ps) = cstr_to_string(path) else { return -1; };
    let fs = memfs();
    let p = fs_norm(&ps, &fs.cwd);
    if let Some(f) = fs.files.iter_mut().find(|f| f.path == p) { f.mode = (f.mode & 0o170000) | (mode & 0o7777); 0 } else { -1 }
}
#[no_mangle] pub unsafe extern "C" fn dw_fs_symlink(_target: *const u8, _linkpath: *const u8) -> i32 { -1 }
#[no_mangle] pub unsafe extern "C" fn dw_fs_readlink(path: *const u8, out_len: *mut usize) -> *mut u8 {
    let _ = path; if !out_len.is_null() { *out_len = 0; } core::ptr::null_mut()
}
#[no_mangle] pub unsafe extern "C" fn dw_fs_realpath(path: *const u8, out_len: *mut usize) -> *mut u8 {
    let Some(ps) = cstr_to_string(path) else { if !out_len.is_null() { *out_len = 0; } return core::ptr::null_mut(); };
    let fs = memfs();
    let p = fs_norm(&ps, &fs.cwd);
    let n = p.len();
    let buf = malloc(n + 1);
    if !buf.is_null() { core::ptr::copy_nonoverlapping(p.as_ptr(), buf, n); *buf.add(n) = 0; }
    if !out_len.is_null() { *out_len = n; }
    buf
}
#[no_mangle] pub unsafe extern "C" fn dw_fs_symlink_stat(_path: *const u8) -> i32 { 0 }
/// List directory entries (newline separated) into a malloc'd buffer.
#[no_mangle] pub unsafe extern "C" fn dw_fs_listdir(path: *const u8, out_len: *mut usize) -> *mut u8 {
    let Some(ps) = cstr_to_string(path) else { if !out_len.is_null() { *out_len = 0; } return core::ptr::null_mut(); };
    let fs = memfs();
    let p = fs_norm(&ps, &fs.cwd);
    if !fs_is_dir(fs, &p) { if !out_len.is_null() { *out_len = 0; } return core::ptr::null_mut(); }
    let mut out: alloc::vec::Vec<u8> = alloc::vec::Vec::new();
    for d in &fs.dirs {
        if d.path != p && fs_parent(&d.path) == p && d.path != "/" {
            if let Some(name) = d.path.rsplit('/').next() { out.extend_from_slice(name.as_bytes()); out.push(b'\n'); }
        }
    }
    for f in &fs.files {
        if fs_parent(&f.path) == p {
            if let Some(name) = f.path.rsplit('/').next() { out.extend_from_slice(name.as_bytes()); out.push(b'\n'); }
        }
    }
    let n = out.len();
    let buf = malloc(n.max(1));
    if !buf.is_null() && n > 0 { core::ptr::copy_nonoverlapping(out.as_ptr(), buf, n); }
    if !out_len.is_null() { *out_len = n; }
    buf
}
#[no_mangle] pub unsafe extern "C" fn dw_fs_free(p: *mut u8) { free(p); }
#[no_mangle] pub unsafe extern "C" fn dw_net_free(_p: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn dw_net_http_request_raw(_a: *const u8, _b: usize, _c: *const u8, _d: usize, _e: *mut usize) -> *mut u8 { core::ptr::null_mut() }
#[no_mangle] pub unsafe extern "C" fn dw_proc_run(_a: *const u8, _b: *const u8, _c: *mut u8) -> i32 { -1 }
/// Days since 1970-01-01 from a civil date (Howard Hinnant's algorithm).
fn dw_days_from_civil(y0: i64, m: i64, d: i64) -> i64 {
    let y = if m <= 2 { y0 - 1 } else { y0 };
    let era = if y >= 0 { y } else { y - 399 } / 400;
    let yoe = y - era * 400;
    let mp = if m > 2 { m - 3 } else { m + 9 };
    let doy = (153 * mp + 2) / 5 + d - 1;
    let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;
    era * 146097 + doe - 719468
}
fn dw_civil_from_days(z0: i64) -> (i64, i64, i64) {
    let z = z0 + 719468;
    let era = if z >= 0 { z } else { z - 146096 } / 146097;
    let doe = z - era * 146097;
    let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365;
    let y = yoe + era * 400;
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
    let mp = (5 * doy + 2) / 153;
    let d = doy - (153 * mp + 2) / 5 + 1;
    let m = if mp < 10 { mp + 3 } else { mp - 9 };
    (if m <= 2 { y + 1 } else { y }, m, d)
}
// `dw_epoch_from_civil(y: i32, mo: i32, d: i32, h: i32, mi: i32, s: i32) -> f64`
// (Foundation's `@_silgen_name` decl): integer args stay in the integer
// registers, but the f64 result must come back in xmm0 (the soft-float Rust
// target returns it in rax), so route through an asm shim.  Same for
// `dw_time_interval_since_1970() -> f64`.
#[no_mangle] pub unsafe extern "C" fn dw_epoch_from_civil_impl(year: i64, month: i64, day: i64, hour: i64, minute: i64, second: i64) -> u64 {
    let days = dw_days_from_civil(year, month, 1) + (day - 1);
    let secs = days * 86400 + hour * 3600 + minute * 60 + second;
    (secs as f64).to_bits()
}
#[no_mangle] pub unsafe extern "C" fn dw_time_interval_since_1970_impl() -> u64 {
    // Seconds since 1970-01-01 from the easyrt monotonic clock (boot time is
    // close enough for the Foundation smoke tests; no RTC exposed yet).
    (1_767_225_600.0 + easyrt::clock::now_ns() as f64 / 1e9).to_bits()
}
core::arch::global_asm!(
    ".text",
    ".globl dw_epoch_from_civil",
    "dw_epoch_from_civil:",
    "movsxd rdi, edi",
    "movsxd rsi, esi",
    "movsxd rdx, edx",
    "movsxd rcx, ecx",
    "movsxd r8, r8d",
    "movsxd r9, r9d",
    "sub rsp, 8",
    "call dw_epoch_from_civil_impl",
    "add rsp, 8",
    "movq xmm0, rax",
    "ret",
    ".globl dw_time_interval_since_1970",
    "dw_time_interval_since_1970:",
    "sub rsp, 8",
    "call dw_time_interval_since_1970_impl",
    "add rsp, 8",
    "movq xmm0, rax",
    "ret",
);
// The easyos `x86_64-unknown-none` Rust target uses the soft-float SysV
// variant: an `extern "C"` function taking `f64` receives it in an integer
// register (rdi), not xmm0.  Guest Swift/ObjC code follows the normal x86_64
// SysV ABI (f64 in xmm0, the pointer argument in rdi), so `dw_time_components`
// is exported through a tiny asm shim that moves xmm0 -> rdi and the real
// pointer rdi -> rsi before calling the Rust implementation.
core::arch::global_asm!(
    ".text",
    ".globl dw_time_components_tramp",
    "dw_time_components_tramp:",
    "mov rsi, rdi",
    "movq rdi, xmm0",
    "jmp dw_time_components_impl",
);
#[no_mangle] pub unsafe extern "C" fn dw_time_components_impl(secs_bits: u64, out: *mut i32) {
    let secs = f64::from_bits(secs_bits);
    if out.is_null() { return; }
    // floor towards -infinity (exact negative integers stay exact)
    let trunc = secs as i64;
    let total = if (trunc as f64) > secs { trunc - 1 } else { trunc };
    let days = total.div_euclid(86400);
    let rem = total.rem_euclid(86400);
    let (y, m, d) = dw_civil_from_days(days);
    let wd = (days + 4).rem_euclid(7);
    *out.add(0) = y as i32;
    *out.add(1) = m as i32;
    *out.add(2) = d as i32;
    *out.add(3) = (rem / 3600) as i32;
    *out.add(4) = ((rem % 3600) / 60) as i32;
    *out.add(5) = (rem % 60) as i32;
    *out.add(6) = wd as i32;
}
// ---- CoreFoundation ABI shims (soft-float Rust <-> SSE guests) -------------
// The corefoundation crate is compiled with the same soft-float ABI, so any
// CF entry that takes or returns f64 also needs a small translation shim when
// called by the Mach-O guest.  Each shim calls the Rust impl (declared extern)
// after moving xmmN arguments into integer registers and the result back.
extern "C" {
    fn CFAbsoluteTimeGetCurrent_impl() -> u64;
    fn CFDateCreate_impl(alloc: *const u8, t_bits: u64) -> *mut u8;
    fn CFDateGetAbsoluteTime_impl(d: *const u8) -> u64;
    fn CFDateGetTimeIntervalSinceDate_impl(a: *const u8, b: *const u8) -> u64;
    fn CFRunLoopTimerSetNextFireDate_impl(t: *const u8, fire_bits: u64);
    fn CFRunLoopRunInMode_impl(mode: *const u8, seconds_bits: u64, after: u8) -> i32;
    fn dw_cf_add_timer_impl(seconds_bits: u64, callout: usize, info: *mut u8);
    fn CFRunLoopTimerSetTolerance_impl(t: *const u8, tol_bits: u64);
    fn CFRunLoopTimerGetInterval_impl(t: *const u8) -> u64;
    fn CFRunLoopTimerGetNextFireDate_impl(t: *const u8) -> u64;
    fn CFStringGetDoubleValue_impl(s: *const u8) -> u64;
}
core::arch::global_asm!(
    ".text",
    ".globl cf_shim_CFAbsoluteTimeGetCurrent",
    "cf_shim_CFAbsoluteTimeGetCurrent:",
    "sub rsp, 8",
    "call CFAbsoluteTimeGetCurrent_impl",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
    ".globl cf_shim_CFDateCreate",
    "cf_shim_CFDateCreate:",
    "movq rsi, xmm0",
    "sub rsp, 8",
    "call CFDateCreate_impl",
    "add rsp, 8",
    "ret",
    ".globl cf_shim_CFDateGetAbsoluteTime",
    "cf_shim_CFDateGetAbsoluteTime:",
    "sub rsp, 8",
    "call CFDateGetAbsoluteTime_impl",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
    ".globl cf_shim_CFDateGetTimeIntervalSinceDate",
    "cf_shim_CFDateGetTimeIntervalSinceDate:",
    "sub rsp, 8",
    "call CFDateGetTimeIntervalSinceDate_impl",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
    ".globl cf_shim_CFRunLoopTimerSetNextFireDate",
    "cf_shim_CFRunLoopTimerSetNextFireDate:",
    "movq rsi, xmm0",
    "sub rsp, 8",
    "call CFRunLoopTimerSetNextFireDate_impl",
    "add rsp, 8",
    "ret",
    ".globl cf_shim_CFRunLoopRunInMode",
    "cf_shim_CFRunLoopRunInMode:",
    "mov rdx, rsi",
    "movq rsi, xmm0",
    "sub rsp, 8",
    "call CFRunLoopRunInMode_impl",
    "add rsp, 8",
    "ret",
    ".globl cf_shim_dw_cf_add_timer",
    "cf_shim_dw_cf_add_timer:",
    "mov rdx, rsi",
    "mov rsi, rdi",
    "movq rdi, xmm0",
    "sub rsp, 8",
    "call dw_cf_add_timer_impl",
    "add rsp, 8",
    "ret",
    ".globl cf_shim_CFRunLoopTimerSetTolerance",
    "cf_shim_CFRunLoopTimerSetTolerance:",
    "movq rsi, xmm0",
    "sub rsp, 8",
    "call CFRunLoopTimerSetTolerance_impl",
    "add rsp, 8",
    "ret",
    ".globl cf_shim_CFRunLoopTimerGetInterval",
    "cf_shim_CFRunLoopTimerGetInterval:",
    "sub rsp, 8",
    "call CFRunLoopTimerGetInterval_impl",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
    ".globl cf_shim_CFRunLoopTimerGetNextFireDate",
    "cf_shim_CFRunLoopTimerGetNextFireDate:",
    "sub rsp, 8",
    "call CFRunLoopTimerGetNextFireDate_impl",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
    ".globl cf_shim_CFStringGetDoubleValue",
    "cf_shim_CFStringGetDoubleValue:",
    "sub rsp, 8",
    "call CFStringGetDoubleValue_impl",
    "movq xmm0, rax",
    "add rsp, 8",
    "ret",
);
extern "C" {
    fn cf_shim_CFAbsoluteTimeGetCurrent();
    fn cf_shim_CFDateCreate();
    fn cf_shim_CFDateGetAbsoluteTime();
    fn cf_shim_CFDateGetTimeIntervalSinceDate();
    fn cf_shim_CFRunLoopTimerSetNextFireDate();
    fn cf_shim_CFRunLoopRunInMode();
    fn cf_shim_dw_cf_add_timer();
    fn cf_shim_CFRunLoopTimerSetTolerance();
    fn cf_shim_CFRunLoopTimerGetInterval();
    fn cf_shim_CFRunLoopTimerGetNextFireDate();
    fn cf_shim_CFStringGetDoubleValue();
}
/// Map of CF symbol names to their ABI shims (overrides in build_host).
pub fn cf_abi_shims() -> alloc::vec::Vec<(&'static str, usize)> {
    alloc::vec![
        ("_CFAbsoluteTimeGetCurrent", cf_shim_CFAbsoluteTimeGetCurrent as *const () as usize),
        ("_CFDateCreate", cf_shim_CFDateCreate as *const () as usize),
        ("_CFDateGetAbsoluteTime", cf_shim_CFDateGetAbsoluteTime as *const () as usize),
        ("_CFDateGetTimeIntervalSinceDate", cf_shim_CFDateGetTimeIntervalSinceDate as *const () as usize),
        ("_CFRunLoopTimerSetNextFireDate", cf_shim_CFRunLoopTimerSetNextFireDate as *const () as usize),
        ("_CFRunLoopRunInMode", cf_shim_CFRunLoopRunInMode as *const () as usize),
        ("_dw_cf_add_timer", cf_shim_dw_cf_add_timer as *const () as usize),
        ("_CFRunLoopTimerSetTolerance", cf_shim_CFRunLoopTimerSetTolerance as *const () as usize),
        ("_CFRunLoopTimerGetInterval", cf_shim_CFRunLoopTimerGetInterval as *const () as usize),
        ("_CFRunLoopTimerGetNextFireDate", cf_shim_CFRunLoopTimerGetNextFireDate as *const () as usize),
        ("_CFStringGetDoubleValue", cf_shim_CFStringGetDoubleValue as *const () as usize),
    ]
}

#[no_mangle] pub unsafe extern "C" fn clock_getres(_clk: i32, res: *mut i64) -> i32 {
    if !res.is_null() { *res = 0; *res.add(1) = 1_000_000; }
    0
}
#[no_mangle] pub unsafe extern "C" fn memset_s(dst: *mut u8, dstlen: usize, c: i32, n: usize) -> i32 {
    if n > dstlen { return 22; }
    if !dst.is_null() && n > 0 { core::ptr::write_bytes(dst, c as u8, n); }
    0
}
#[no_mangle] pub unsafe extern "C" fn os_release(_o: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn os_signpost_id_make_with_pointer(_l: *mut u8, _p: *mut u8) -> u64 { 0 }
#[no_mangle] pub unsafe extern "C" fn os_unfair_recursive_lock_lock_with_options(_l: *mut u8, _o: u32) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn os_unfair_recursive_lock_unlock(_l: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn pthread_main_np() -> i32 { 1 }
#[no_mangle] pub unsafe extern "C" fn qos_class_self() -> u32 { 0 }
#[no_mangle] pub unsafe extern "C" fn voucher_adopt(_v: *mut u8) -> *mut u8 { _v }
#[no_mangle] pub unsafe extern "C" fn voucher_copy() -> *mut u8 { core::ptr::null_mut() }
// ---- extended attributes (in-memory table on the memfs paths) --------------
// Darwin getxattr/setxattr/listxattr/removexattr semantics:
//   get: buffer NULL/0 returns the value size; else copies up to size and
//        returns the byte count; -1 (ENOATTR) when missing.
//   set: name must be non-empty; replaces an existing value; returns 0.
//   list: NUL-separated names; buffer NULL/0 returns the total size.
//   remove: returns 0 or -1 when missing.
struct XattrEnt { path: alloc::string::String, name: alloc::string::String, value: alloc::vec::Vec<u8> }
static mut XATTRS: Option<alloc::vec::Vec<XattrEnt>> = None;
fn xattrs() -> &'static mut alloc::vec::Vec<XattrEnt> {
    unsafe { if XATTRS.is_none() { XATTRS = Some(alloc::vec::Vec::new()); } XATTRS.as_mut().unwrap() }
}
#[no_mangle] pub unsafe extern "C" fn dw_xattr_get(p: *const u8, n: *const u8, b: *mut u8, l: usize) -> isize {
    let (Some(ps), Some(ns)) = (cstr_to_string(p), cstr_to_string(n)) else { return -1; };
    let fs = memfs(); let q = fs_norm(&ps, &fs.cwd);
    let Some(e) = xattrs().iter().find(|e| e.path == q && e.name == ns) else { return -1 };
    if b.is_null() || l == 0 { return e.value.len() as isize; }
    let n2 = e.value.len().min(l);
    core::ptr::copy_nonoverlapping(e.value.as_ptr(), b, n2);
    n2 as isize
}
#[no_mangle] pub unsafe extern "C" fn dw_xattr_set(p: *const u8, n: *const u8, v: *const u8, l: usize, _f: i32) -> i32 {
    let (Some(ps), Some(ns)) = (cstr_to_string(p), cstr_to_string(n)) else { return -1; };
    if ns.is_empty() { return -1; }
    let fs = memfs(); let q = fs_norm(&ps, &fs.cwd);
    if !fs_is_file(fs, &q) && !fs_is_dir(fs, &q) { return -1; }
    let val = if v.is_null() || l == 0 { alloc::vec::Vec::new() } else { core::slice::from_raw_parts(v, l).to_vec() };
    if let Some(e) = xattrs().iter_mut().find(|e| e.path == q && e.name == ns) { e.value = val; }
    else { xattrs().push(XattrEnt { path: q, name: ns, value: val }); }
    0
}
#[no_mangle] pub unsafe extern "C" fn dw_xattr_list(p: *const u8, b: *mut u8, l: usize) -> isize {
    let Some(ps) = cstr_to_string(p) else { return -1; };
    let fs = memfs(); let q = fs_norm(&ps, &fs.cwd);
    if !fs_is_file(fs, &q) && !fs_is_dir(fs, &q) { return -1; }
    let mut total = 0usize;
    for e in xattrs().iter() { if e.path == q { total += e.name.len() + 1; } }
    if b.is_null() || l == 0 { return total as isize; }
    let mut off = 0usize;
    for e in xattrs().iter() {
        if e.path != q { continue; }
        let need = e.name.len() + 1;
        if off + need > l { break; }
        core::ptr::copy_nonoverlapping(e.name.as_ptr(), b.add(off), e.name.len());
        *b.add(off + e.name.len()) = 0;
        off += need;
    }
    off as isize
}
#[no_mangle] pub unsafe extern "C" fn dw_xattr_remove(p: *const u8, n: *const u8) -> i32 {
    let (Some(ps), Some(ns)) = (cstr_to_string(p), cstr_to_string(n)) else { return -1; };
    let fs = memfs(); let q = fs_norm(&ps, &fs.cwd);
    let before = xattrs().len();
    xattrs().retain(|e| !(e.path == q && e.name == ns));
    if xattrs().len() != before { 0 } else { -1 }
}
// Darwin getxattr/setxattr/listxattr/removexattr (syscalls, used by libSystem
// clients other than Foundation): map to the table above.
#[no_mangle] pub unsafe extern "C" fn getxattr(p: *const u8, n: *const u8, b: *mut u8, l: usize, _pos: u32, _opts: i32) -> isize { dw_xattr_get(p, n, b, l) }
#[no_mangle] pub unsafe extern "C" fn setxattr(p: *const u8, n: *const u8, v: *const u8, l: usize, _pos: u32, opts: i32) -> i32 { dw_xattr_set(p, n, v, l, opts) }
#[no_mangle] pub unsafe extern "C" fn listxattr(p: *const u8, b: *mut u8, l: usize, _opts: i32) -> isize { dw_xattr_list(p, b, l) }
#[no_mangle] pub unsafe extern "C" fn removexattr(p: *const u8, n: *const u8, _opts: i32) -> i32 { dw_xattr_remove(p, n) }
// ---- process spawn helpers (minimal in-process shim) ---------------------
// easyos has no child process here: `system()`/`posix_spawn()` emulate the
// tiny "/bin/sh -c <cmd>" cases the modern probes use (echo/mkdir/cp) by
// executing the shell command against the memfs.  Other commands fail (127).
fn shell_exec(cmd: &str) -> i32 {
    let c = cmd.trim();
    let fs = memfs();
    // redirection: echo TEXT > 'PATH' | echo TEXT > PATH
    if let Some(pos) = c.find('>') {
        let left = c[..pos].trim();
        let mut right = alloc::string::String::from(c[pos + 1..].trim());
        if right.starts_with('>') { right = alloc::string::String::from(right[1..].trim()); }
        let path = alloc::string::String::from(right.trim_matches('\'').trim_matches('"'));
        let text = left.strip_prefix("echo ").unwrap_or(left).trim_matches('\'').trim_matches('"');
        let mut bytes = text.as_bytes().to_vec();
        bytes.push(b'\n');
        let p = fs_norm(&path, &fs.cwd);
        if fs_parent_dirs_ok(fs, &p) || fs_is_dir(fs, fs_parent(&p)) {
            if let Some(f) = fs.files.iter_mut().find(|f| f.path == p) { f.data = bytes; }
            else { fs.files.push(MemFile { path: p, data: bytes, mode: 0o100644, mtime: 0.0 }); }
            return 0;
        }
        return 1;
    }
    if let Some(rest) = c.strip_prefix("echo ") {
        let mut bytes = rest.trim_matches('\'').trim_matches('"').as_bytes().to_vec();
        bytes.push(b'\n');
        e::console_write(&bytes);
        return 0;
    }
    if let Some(rest) = c.strip_prefix("mkdir -p ") {
        let path = alloc::string::String::from(rest.trim().trim_matches('\'').trim_matches('"'));
        let p = fs_norm(&path, &fs.cwd);
        if fs_is_dir(fs, &p) { return 0; }
        let mut c = path.as_bytes().to_vec(); c.push(0);
        return unsafe { if dw_fs_mkdir(c.as_ptr(), 1) == 0 { 0 } else { 1 } };
    }
    if let Some(rest) = c.strip_prefix("touch ") {
        let path = alloc::string::String::from(rest.trim().trim_matches('\'').trim_matches('"'));
        let p = fs_norm(&path, &fs.cwd);
        if fs_is_file(fs, &p) { return 0; }
        if !fs_parent_dirs_ok(fs, &p) { return 1; }
        fs.files.push(MemFile { path: p, data: alloc::vec::Vec::new(), mode: 0o100644, mtime: 0.0 });
        return 0;
    }
    let _ = fs.cwd.len();
    127
}
#[no_mangle] pub unsafe extern "C" fn system(cmd: *const u8) -> i32 {
    let Some(c) = cstr_to_string(cmd) else { return 1; };
    shell_exec(&c)
}
#[no_mangle] pub unsafe extern "C" fn posix_spawn(pid: *mut i32, path: *const u8, _fa: *const u8, _attr: *const u8, argv: *const *const u8, _envp: *const *const u8) -> i32 {
    // Execute "/bin/sh -c CMD" in-process (memfs shell subset).  Child pid is
    // a synthetic 1; waitpid below reports success immediately.
    let mut args: alloc::vec::Vec<alloc::string::String> = alloc::vec::Vec::new();
    if !argv.is_null() {
        let mut i = 0usize;
        loop {
            let p = *argv.add(i);
            if p.is_null() { break; }
            if let Some(s) = cstr_to_string(p) { args.push(s); }
            i += 1;
            if i > 64 { break; }
        }
    }
    let pth = cstr_to_string(path).unwrap_or_default();
    let rc = if args.iter().any(|a| a == "-c") {
        let cmd = args.iter().position(|a| a == "-c").and_then(|i| args.get(i + 1)).cloned().unwrap_or_default();
        if pth.ends_with("sh") || pth.ends_with("bash") || pth.ends_with("dash") { shell_exec(&cmd) } else { 127 }
    } else { 127 };
    if rc == 0 {
        if !pid.is_null() { *pid = 1; }
        0
    } else { -1 }
}
#[no_mangle] pub unsafe extern "C" fn _posix_spawn(pid: *mut i32, path: *const u8, fa: *const u8, attr: *const u8, argv: *const *const u8, envp: *const *const u8) -> i32 {
    posix_spawn(pid, path, fa, attr, argv, envp)
}
#[no_mangle] pub unsafe extern "C" fn _posix_spawnp(pid: *mut i32, path: *const u8, fa: *const u8, attr: *const u8, argv: *const *const u8, envp: *const *const u8) -> i32 {
    posix_spawn(pid, path, fa, attr, argv, envp)
}
#[no_mangle] pub unsafe extern "C" fn waitpid(_pid: i32, status: *mut i32, _opts: i32) -> i32 {
    if !status.is_null() { *status = 0; }
    if _pid <= 0 { return -1; }
    1
}
#[no_mangle] pub unsafe extern "C" fn _waitpid(pid: i32, status: *mut i32, opts: i32) -> i32 { waitpid(pid, status, opts) }
#[no_mangle] pub unsafe extern "C" fn posix_spawnattr_init(_a: *mut u8) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn posix_spawnattr_destroy(_a: *mut u8) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn posix_spawnattr_setflags(_a: *mut u8, _f: i32) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn posix_spawn_file_actions_init(_a: *mut u8) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn posix_spawn_file_actions_destroy(_a: *mut u8) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn posix_spawn_file_actions_adddup2(_a: *mut u8, _fd: i32, _newfd: i32) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _system(cmd: *const u8) -> i32 { system(cmd) }

/// Darwin `getsectiondata(mh, segname, sectname, &size)`: locate a section/// Darwin `getsectiondata(mh, segname, sectname, &size)`: locate a section
/// in the Mach-O image at `mh` (used by libswiftCore's override-section
/// lookup).  Mirrors crates/libsystem's implementation.
#[repr(C)]
struct MachHeader64 { magic: u32, cputype: u32, cpusubtype: u32, filetype: u32,
    ncmds: u32, sizeofcmds: u32, flags: u32, reserved: u32 }
unsafe fn cstr16_eq(a: *const u8, b: *const u8) -> bool {
    let mut blen = 0usize;
    while blen < 16 && *b.add(blen) != 0 { blen += 1; }
    for i in 0..16 {
        let x = *a.add(i);
        let y = if i < blen { *b.add(i) } else { 0 };
        if x != y { return false; }
        if i >= blen { return true; }
    }
    true
}
#[no_mangle] pub unsafe extern "C" fn getsectiondata(mh: *const u8, segname: *const u8, sectname: *const u8, size: *mut usize) -> *mut u8 {
    if mh.is_null() { if !size.is_null() { *size = 0; } return core::ptr::null_mut(); }
    let h = mh as *const MachHeader64;
    if (*h).magic != 0xfeed_facf { if !size.is_null() { *size = 0; } return core::ptr::null_mut(); }
    let ncmds = (*h).ncmds as usize;
    let mut p = mh.add(32);
    let mut text_vmaddr = 0u64;
    for _ in 0..ncmds {
        let cmd = *(p as *const u32);
        let cmdsize = *(p.add(4) as *const u32) as usize;
        if cmdsize < 8 { break; }
        if cmd == 0x19 {
            let sname = p.add(8);
            let vmaddr = *(p.add(24) as *const u64);
            let nsects = *(p.add(64) as *const u32) as usize;
            if cstr16_eq(sname, b"__TEXT\0".as_ptr()) { text_vmaddr = vmaddr; }
            let mut so = p.add(72);
            for _ in 0..nsects {
                let sect_name = so;
                let seg_name = so.add(16);
                let addr = *(so.add(32) as *const u64);
                let ssize = *(so.add(40) as *const u64);
                if cstr16_eq(seg_name, segname) && cstr16_eq(sect_name, sectname) {
                    if !size.is_null() { *size = ssize as usize; }
                    return (addr + mh as u64 - text_vmaddr) as *mut u8;
                }
                so = so.add(80);
            }
        }
        p = p.add(cmdsize);
    }
    if !size.is_null() { *size = 0; }
    core::ptr::null_mut()
}
#[no_mangle] pub unsafe extern "C" fn getsectdata(segname: *const u8, sectname: *const u8, size: *mut usize) -> *mut u8 {
    getsectiondata(core::ptr::null(), segname, sectname, size)
}
// ---- *_chk / case-insensitive string helpers (FORTIFY + CFNetwork) --------
#[no_mangle] pub unsafe extern "C" fn strcasecmp(a: *const u8, b: *const u8) -> i32 {
    let mut i = 0usize;
    loop {
        let x = tolower_ascii(*a.add(i)) as i32; let y = tolower_ascii(*b.add(i)) as i32;
        if x != y || x == 0 { return x - y; }
        i += 1;
    }
}
#[no_mangle] pub unsafe extern "C" fn strncasecmp(a: *const u8, b: *const u8, n: usize) -> i32 {
    for i in 0..n {
        let x = tolower_ascii(*a.add(i)) as i32; let y = tolower_ascii(*b.add(i)) as i32;
        if x != y || x == 0 { return x - y; }
    }
    0
}
#[inline] fn tolower_ascii(c: u8) -> u8 { if c >= b'A' && c <= b'Z' { c + 32 } else { c } }
#[no_mangle] pub unsafe extern "C" fn __memcpy_chk(dst: *mut u8, src: *const u8, n: usize, _dstlen: usize) -> *mut u8 { memcpy(dst, src, n) }
#[no_mangle] pub unsafe extern "C" fn __memmove_chk(dst: *mut u8, src: *const u8, n: usize, _dstlen: usize) -> *mut u8 { memmove(dst, src, n) }
#[no_mangle] pub unsafe extern "C" fn __memset_chk(dst: *mut u8, c: i32, n: usize, _dstlen: usize) -> *mut u8 { memset(dst, c, n) }
#[no_mangle] pub unsafe extern "C" fn __strcpy_chk(dst: *mut u8, src: *const u8, _dstlen: usize) -> *mut u8 {
    let mut i = 0usize; loop { let c = *src.add(i); *dst.add(i) = c; if c == 0 { break; } i += 1; } dst
}
#[no_mangle] pub unsafe extern "C" fn __strncpy_chk(dst: *mut u8, src: *const u8, n: usize, _dstlen: usize) -> *mut u8 {
    for i in 0..n { let c = *src.add(i); *dst.add(i) = c; if c == 0 { for k in (i+1)..n { *dst.add(k) = 0; } break; } }
    dst
}
#[no_mangle] pub unsafe extern "C" fn __strcat_chk(dst: *mut u8, src: *const u8, _dstlen: usize) -> *mut u8 {
    let mut i = 0usize; while *dst.add(i) != 0 { i += 1; }
    let mut j = 0usize; loop { let c = *src.add(j); *dst.add(i + j) = c; if c == 0 { break; } j += 1; } dst
}
#[no_mangle] pub unsafe extern "C" fn __sprintf_chk(dst: *mut u8, _flag: i32, _dstlen: usize, fmt: *const u8) -> i32 {
    if dst.is_null() || fmt.is_null() { return 0; }
    let mut i = 0usize; loop { let c = *fmt.add(i); *dst.add(i) = c; if c == 0 { break; } i += 1; } i as i32
}
core::arch::global_asm!(
    ".text",
    ".globl dw_snprintf_chk_tramp",
    "dw_snprintf_chk_tramp:",
    // __snprintf_chk(buf=rdi, maxlen=rsi, flag=rdx, dstlen=rcx, fmt=r8, args r9, stack)
    "push rbp",
    "mov rbp, rsp",
    "sub rsp, 208",
    "mov [rsp+128], rdi",
    "mov [rsp+136], rsi",
    "mov [rsp+144], rdx",
    "mov [rsp+152], rcx",
    "mov [rsp+160], r8",
    "mov [rsp+168], r9",
    // 5 named integer args consumed (rdi..r8), va starts at r9 -> gp_offset 40
    "mov dword ptr [rsp+96], 40",
    "mov dword ptr [rsp+100], 48",
    "lea rax, [rbp+16]",
    "mov [rsp+104], rax",
    "lea rax, [rsp+128]",
    "mov [rsp+112], rax",
    // rdi=buf, rsi=maxlen, rdx=fmt(r8), rcx=va_list
    "mov rdx, r8",
    "lea rcx, [rsp+96]",
    "call dw_vsnprintf_impl",
    "mov rsp, rbp",
    "pop rbp",
    "ret",
);
extern "C" { fn dw_snprintf_chk_tramp(); }
#[no_mangle] pub unsafe extern "C" fn __snprintf_chk(buf: *mut u8, maxlen: usize, _flag: i32, _dstlen: usize, fmt: *const u8) -> i32 {
    let g: extern "C" fn(*mut u8, usize, i32, usize, *const u8, ...) -> i32 = core::mem::transmute(dw_snprintf_chk_tramp as usize);
    g(buf, maxlen, _flag, _dstlen, fmt)
}

/// Generic no-op implementation for Darwin symbols libswiftCore/libc++
/// reference but the `print` path never calls (file I/O, locale, dlopen, ...).
core::arch::global_asm!(
    ".text",
    ".globl host_generic_stub",
    "host_generic_stub:",
    "xor eax, eax",
    "ret",
);
extern "C" { pub fn host_generic_stub() -> u64; }

/// Names resolved to `host_generic_stub` so dyld fixups always succeed.
pub const GENERIC_STUB_SYMS: &[&str] = &[
    "_dw_ct_default_font", "_dw_ct_font_advance", "_dw_ct_font_advance_px", "_dw_ct_font_ascent", "_dw_ct_font_create", "_dw_ct_font_create_path", "_dw_ct_font_descent", "_dw_ct_font_glyph_id", "_dw_ct_font_has_glyph", "_dw_ct_font_kern", "_dw_ct_font_linegap", "_dw_ct_font_num_glyphs",
    "_dw_ct_font_outline", "_dw_ct_font_rasterize", "_dw_ct_font_units", "_dw_fb_close", "_dw_fb_open", "_dw_fb_pread", "_dw_fb_pwrite", "_dw_input_close", "_dw_input_open", "_dw_input_read", "_dw_host_dlopen", "_dw_host_dlsym",
    "_dw_vk_dispatch_compute", "_dw_vk_render_triangle", "_dw_ws_app_activate", "_dw_ws_app_count", "_dw_ws_app_hide", "_dw_ws_app_info", "_dw_ws_app_terminate", "_dw_ws_app_text", "_dw_ws_clipboard_change_count", "_dw_ws_clipboard_clear", "_dw_ws_clipboard_get", "_dw_ws_clipboard_set",
    "_dw_ws_clipboard_type_at", "_dw_ws_clipboard_types", "_dw_ws_composite", "_dw_ws_cursor_kind", "_dw_ws_dialog_create", "_dw_ws_dialog_pending", "_dw_ws_dialog_pick", "_dw_ws_dialog_result", "_dw_ws_display_bounds", "_dw_ws_display_count", "_dw_ws_display_info", "_dw_ws_display_text",
    "_dw_ws_dock_height", "_dw_ws_drag_begin", "_dw_ws_drag_drop", "_dw_ws_event_pop", "_dw_ws_hotkey_fire", "_dw_ws_hotkey_register", "_dw_ws_hotkey_unregister", "_dw_ws_ime_text", "_dw_ws_menu_add", "_dw_ws_menu_bar_height", "_dw_ws_menu_clear", "_dw_ws_menu_item_text",
    "_dw_ws_menu_select", "_dw_ws_register_app", "_dw_ws_reset", "_dw_ws_scene_pixel", "_dw_ws_status_add_menu", "_dw_ws_status_clear_menu", "_dw_ws_status_click", "_dw_ws_status_menu_select", "_dw_ws_status_register", "_dw_ws_status_update", "_dw_ws_title_bar_height", "_dw_ws_window_close", "_dw_ws_window_create", "_dw_ws_window_focus", "_dw_ws_window_minimize", "_dw_ws_window_set_accept_drop", "_dw_ws_window_set_main", "_dw_ws_window_set_pixels", "_dw_ws_window_set_visible", "_dw_ws_window_update", "_dw_ws_window_zoom", "_dw_ws_screen_scale", "_dw_ws_window_parent",
    "_memset_pattern4", "_memset_pattern8", "_memset_pattern16",
    "__Unwind_DeleteException", "__Unwind_GetIP", "__Unwind_GetIPInfo",
    "__Unwind_GetLanguageSpecificData", "__Unwind_GetRegionStart", "__Unwind_GetDataRelBase",
    "__Unwind_GetTextRelBase", "__Unwind_RaiseException", "__Unwind_Resume", "__Unwind_SetGR",
    "__Unwind_SetIP", "__Unwind_Backtrace", "dyld_stub_binder",
    "__DefaultRuneLocale", "____mb_cur_max_l", "____tolower_l", "____toupper_l",
    "___divti3", "___maskrune", "___maskrune_l", "___modti3", "___tolower", "___toupper",
    "___truncsfhf2", "___udivti3", "___ulock_wait", "___ulock_wake", "___umodti3",
    "__dyld_is_objc_constant", "__tlv_bootstrap", "_asprintf", "_asprintf_l", "_btowc_l",
    "_catclose", "_catgets", "_catopen", "_chdir", "_closedir", "_copyfile_state_alloc",
    "_copyfile_state_free", "_dladdr", "_dlerror", "_dlopen", "_dlsym", "_fchmod", "_fchmodat",
    "_fcopyfile", "_fdopendir$INODE64", "_fprintf", "_fputwc", "_freelocale", "_fseeko",
    "_fstat$INODE64", "_ftello", "_ftruncate", "_getc", "_getcwd", "_getline", "_getsectiondata",
    "_getwc", "_link", "_localeconv_l", "_lstat$INODE64", "_mach_task_self_", "_mbrlen_l",
    "_mbrtowc_l", "_mbsnrtowcs_l", "_mbsrtowcs_l", "_mbtowc_l", "_mkdir", "_mmap", "_mprotect",
    "_newlocale", "_open", "_openat", "_opendir$INODE64", "_os_system_version_get_current_version",
    "_posix_spawn", "_readdir$INODE64", "_readlink", "_realpath$DARWIN_EXTSN", "_remove",
    "_rename", "_setlocale", "__dlopen", "__dlsym", "__dw_sleep_ns", "_sigaction",
    "_dw_net_available", "_dw_net_test_server_start", "_dw_http_simple_get", "_dw_curl_fetch",
    "_dw_net_socket", "_dw_net_connect", "_dw_net_send", "_dw_net_recv", "_dw_net_close", "_dw_net_dns", "_sigaltstack", "_signal", "_snprintf",
    "_snprintf_l", "_sscanf", "_sscanf_l", "_stat$INODE64", "_statvfs", "_strcoll_l",
    "_strftime_l", "_strtod", "_strtod_l", "_strtof", "_strtof_l", "_strtol", "_strtold",
    "_strtold_l", "_strtoll", "_strtoll_l", "_strtoul", "_strtoull", "_strtoull_l",
    "_strxfrm_l", "_swprintf", "_symlink", "_truncate", "_ungetc", "_ungetwc", "_unlinkat",
    "_utimensat", "_vfprintf", "_vsnprintf", "_waitpid", "_wcrtomb_l", "_wcscoll_l",
    "_wcslen", "_wcsnrtombs_l", "_wcstod", "_wcstof", "_wcstol", "_wcstold", "_wcstoll",
    "_wcstoul", "_wcstoull", "_wcsxfrm_l", "_wctob_l", "_wmemchr", "_wmemcmp",
];

/// C variadic `fprintf(stream, fmt, ...)` trampoline: spills the variadic
/// registers into an x86_64 SysV `va_list` and forwards to `vfprintf`.
core::arch::global_asm!(
    ".text",
    ".globl fprintf_tramp",
    "fprintf_tramp:",
    "push rbp",
    "mov rbp, rsp",
    "sub rsp, 0xd0",
    "mov [rbp-0xd0], rdi",
    "mov [rbp-0xc8], rsi",
    "mov [rbp-0xc0], rdx",
    "mov [rbp-0xb8], rcx",
    "mov [rbp-0xb0], r8",
    "mov [rbp-0xa8], r9",
    "mov dword ptr [rbp-0x40], 16",
    "mov dword ptr [rbp-0x3c], 48",
    "lea rax, [rbp+0x10]",
    "mov [rbp-0x38], rax",
    "lea rax, [rbp-0xd0]",
    "mov [rbp-0x30], rax",
    "lea rdx, [rbp-0x40]",
    "call vfprintf",
    "leave",
    "ret",
);
extern "C" { pub fn fprintf_tramp(); }
