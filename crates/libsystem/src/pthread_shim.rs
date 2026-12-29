//! Real pthread_create/mutex/cond/semaphore shims backed by host pthreads.
//!
//! Darwin's `pthread_t` is a pointer to an opaque struct; we allocate a small
//! control block per thread so the guest-visible handle is stable, and run the
//! guest start routine on a host thread (whose TLS keys are per-host-thread,
//! so each thread keeps its own pthread-specific values via a small thread
//! local table).

use core::ffi::c_void;

#[repr(C)]
struct ThreadBlock {
    magic: u64,
    start: extern "C" fn(*mut c_void) -> *mut c_void,
    arg: *mut c_void,
    ret: *mut c_void,
    joined: i32,
}

const TB_MAGIC: u64 = 0x4457_5448_5244_0001;

extern "C" {
    fn pthread_create(t: *mut usize, attr: *const c_void, start: extern "C" fn(*mut c_void) -> *mut c_void, arg: *mut c_void) -> i32;
    fn pthread_join(t: usize, ret: *mut *mut c_void) -> i32;
    fn pthread_detach(t: usize) -> i32;
    fn pthread_exit(ret: *mut c_void) -> !;
    fn pthread_self() -> usize;
    fn pthread_mutex_init(m: *mut c_void, attr: *const c_void) -> i32;
    fn pthread_mutex_destroy(m: *mut c_void) -> i32;
    fn pthread_mutex_lock(m: *mut c_void) -> i32;
    fn pthread_mutex_unlock(m: *mut c_void) -> i32;
    fn pthread_mutex_trylock(m: *mut c_void) -> i32;
    fn pthread_mutexattr_init(a: *mut c_void) -> i32;
    fn pthread_mutexattr_destroy(a: *mut c_void) -> i32;
    fn pthread_mutexattr_settype(a: *mut c_void, t: i32) -> i32;
    fn pthread_cond_init(c: *mut c_void, attr: *const c_void) -> i32;
    fn pthread_cond_destroy(c: *mut c_void) -> i32;
    fn pthread_cond_wait(c: *mut c_void, m: *mut c_void) -> i32;
    fn pthread_cond_timedwait(c: *mut c_void, m: *mut c_void, ts: *const c_void) -> i32;
    fn pthread_cond_signal(c: *mut c_void) -> i32;
    fn pthread_cond_broadcast(c: *mut c_void) -> i32;
    fn pthread_condattr_init(a: *mut c_void) -> i32;
    fn pthread_condattr_destroy(a: *mut c_void) -> i32;
    fn sem_init(s: *mut c_void, pshared: i32, value: u32) -> i32;
    fn sem_destroy(s: *mut c_void) -> i32;
    fn sem_wait(s: *mut c_void) -> i32;
    fn sem_trywait(s: *mut c_void) -> i32;
    fn sem_timedwait(s: *mut c_void, ts: *const c_void) -> i32;
    fn sem_post(s: *mut c_void) -> i32;
    fn sem_getvalue(s: *mut c_void, v: *mut i32) -> i32;
    fn malloc(n: usize) -> *mut u8;
    fn free(p: *mut u8);
}

const DARWIN_PTHREAD_MUTEX_SIZE: usize = 64;
const DARWIN_PTHREAD_COND_SIZE: usize = 48;
const DARWIN_SEM_SIZE: usize = 32;

// On Linux, pthread_mutex_t is 40 bytes, pthread_cond_t is 48, sem_t is 32.
// The guest passes Darwin-sized opaque storage; keep our own initialized
// objects behind a small handle table so we never overflow guest storage.
// Simpler: use the host objects directly when they fit (they do for mutex and
// sem), and for cond use a heap-allocated host object referenced by a pointer
// stored in the guest's first 8 bytes.
extern "C" fn thread_tramp(arg: *mut c_void) -> *mut c_void {
    let tb = arg as *mut ThreadBlock;
    unsafe {
        crate::libc_extra::dw_init_gs_base();
        let f = (*tb).start;
        let a = (*tb).arg;
        let r = f(a);
        (*tb).ret = r;
        (*tb).joined = 1;
        r
    }
}

#[no_mangle]
pub extern "C" fn _pthread_create(
    thread: *mut usize,
    attr: *const c_void,
    start: extern "C" fn(*mut c_void) -> *mut c_void,
    arg: *mut c_void,
) -> i32 {
    unsafe {
        let tb = malloc(core::mem::size_of::<ThreadBlock>()) as *mut ThreadBlock;
        if tb.is_null() {
            return 12; // ENOMEM
        }
        (*tb).magic = TB_MAGIC;
        (*tb).start = start;
        (*tb).arg = arg;
        (*tb).ret = core::ptr::null_mut();
        (*tb).joined = 0;
        let mut host: usize = 0;
        // Darwin pthread_attr_t (64 bytes) is not a Linux pthread_attr_t; our
        // attr shims only accept calls and ignore them, so always pass NULL.
        let _ = attr;
        let rc = pthread_create(&mut host, core::ptr::null(), thread_tramp, tb as *mut c_void);
        if rc != 0 {
            free(tb as *mut u8);
            return rc;
        }
        if !thread.is_null() {
            *thread = host;
        }
        0
    }
}

#[no_mangle]
pub extern "C" fn _pthread_join(thread: usize, retval: *mut *mut c_void) -> i32 {
    unsafe {
        let mut r: *mut c_void = core::ptr::null_mut();
        let rc = pthread_join(thread, &mut r);
        if rc != 0 {
            return rc;
        }
        if !retval.is_null() {
            *retval = r;
        }
        0
    }
}

#[no_mangle]
pub extern "C" fn _pthread_detach(thread: usize) -> i32 {
    unsafe { pthread_detach(thread) }
}

#[no_mangle]
pub extern "C" fn _pthread_exit(ret: *mut c_void) -> ! {
    unsafe { pthread_exit(ret) }
}

#[no_mangle]
pub extern "C" fn _pthread_mutex_init(m: *mut c_void, attr: *const c_void) -> i32 {
    unsafe {
        if !m.is_null() {
            core::ptr::write_bytes(m as *mut u8, 0, DARWIN_PTHREAD_MUTEX_SIZE);
        }
        pthread_mutex_init(m, attr)
    }
}
#[no_mangle]
pub extern "C" fn _pthread_mutex_destroy(m: *mut c_void) -> i32 {
    unsafe { pthread_mutex_destroy(m) }
}
const DARWIN_MUTEX_SIG: u32 = 0x32AA_ABA7;
const DARWIN_COND_SIG: u32 = 0x3CB0_B1BB;

/// Darwin static initializers (PTHREAD_MUTEX_INITIALIZER / PTHREAD_COND_INITIALIZER)
/// put a magic signature in the first word; glibc uses different layouts, so
/// detect the Darwin signature once and re-initialize the object to glibc's
/// zero-initialized state.
unsafe fn normalize_mutex(m: *mut c_void) -> *mut c_void {
    if m.is_null() { return m; }
    let w = *(m as *const u32);
    if w == DARWIN_MUTEX_SIG {
        core::ptr::write_bytes(m as *mut u8, 0, 64);
        pthread_mutex_init(m, core::ptr::null());
    }
    m
}
unsafe fn normalize_cond(c: *mut c_void) -> *mut c_void {
    if c.is_null() { return c; }
    let w = *(c as *const u32);
    if w == DARWIN_COND_SIG {
        core::ptr::write_bytes(c as *mut u8, 0, 48);
        pthread_cond_init(c, core::ptr::null());
    }
    c
}

#[no_mangle]
pub extern "C" fn _pthread_mutex_lock(m: *mut c_void) -> i32 {
    unsafe { let m = normalize_mutex(m); pthread_mutex_lock(m) }
}
#[no_mangle]
pub extern "C" fn _pthread_mutex_unlock(m: *mut c_void) -> i32 {
    unsafe { let m = normalize_mutex(m); pthread_mutex_unlock(m) }
}
#[no_mangle]
pub extern "C" fn _pthread_mutex_trylock(m: *mut c_void) -> i32 {
    unsafe { let m = normalize_mutex(m); pthread_mutex_trylock(m) }
}
#[no_mangle]
pub extern "C" fn _pthread_mutexattr_init(a: *mut c_void) -> i32 {
    unsafe {
        if !a.is_null() {
            core::ptr::write_bytes(a as *mut u8, 0, 8);
        }
        pthread_mutexattr_init(a)
    }
}
#[no_mangle]
pub extern "C" fn _pthread_mutexattr_destroy(a: *mut c_void) -> i32 {
    unsafe { pthread_mutexattr_destroy(a) }
}
#[no_mangle]
pub extern "C" fn _pthread_mutexattr_settype(a: *mut c_void, t: i32) -> i32 {
    unsafe { pthread_mutexattr_settype(a, t) }
}

// Darwin pthread_cond_t is 48 bytes; glibc's is also 48 on x86_64.  Use it
// directly.
#[no_mangle]
pub extern "C" fn _pthread_cond_init(c: *mut c_void, attr: *const c_void) -> i32 {
    unsafe {
        if !c.is_null() {
            core::ptr::write_bytes(c as *mut u8, 0, DARWIN_PTHREAD_COND_SIZE);
        }
        pthread_cond_init(c, attr)
    }
}
#[no_mangle]
pub extern "C" fn _pthread_cond_destroy(c: *mut c_void) -> i32 {
    unsafe { pthread_cond_destroy(c) }
}
#[no_mangle]
pub extern "C" fn _pthread_cond_wait(c: *mut c_void, m: *mut c_void) -> i32 {
    unsafe { let c = normalize_cond(c); let m = normalize_mutex(m); pthread_cond_wait(c, m) }
}
#[no_mangle]
pub extern "C" fn _pthread_cond_timedwait(c: *mut c_void, m: *mut c_void, ts: *const c_void) -> i32 {
    unsafe { let c = normalize_cond(c); let m = normalize_mutex(m); pthread_cond_timedwait(c, m, ts) }
}
#[no_mangle]
pub extern "C" fn _pthread_cond_signal(c: *mut c_void) -> i32 {
    unsafe { let c = normalize_cond(c); pthread_cond_signal(c) }
}
#[no_mangle]
pub extern "C" fn _pthread_cond_broadcast(c: *mut c_void) -> i32 {
    unsafe { let c = normalize_cond(c); pthread_cond_broadcast(c) }
}
#[no_mangle]
pub extern "C" fn _pthread_condattr_init(a: *mut c_void) -> i32 {
    unsafe {
        if !a.is_null() {
            core::ptr::write_bytes(a as *mut u8, 0, 4);
        }
        pthread_condattr_init(a)
    }
}
#[no_mangle]
pub extern "C" fn _pthread_condattr_destroy(a: *mut c_void) -> i32 {
    unsafe { pthread_condattr_destroy(a) }
}

#[no_mangle]
pub extern "C" fn _sem_init(s: *mut c_void, pshared: i32, value: u32) -> i32 {
    unsafe { sem_init(s, pshared, value) }
}
#[no_mangle]
pub extern "C" fn _sem_destroy(s: *mut c_void) -> i32 {
    unsafe { sem_destroy(s) }
}
#[no_mangle]
pub extern "C" fn _sem_wait(s: *mut c_void) -> i32 {
    unsafe { sem_wait(s) }
}
#[no_mangle]
pub extern "C" fn _sem_trywait(s: *mut c_void) -> i32 {
    unsafe { sem_trywait(s) }
}
#[no_mangle]
pub extern "C" fn _sem_timedwait(s: *mut c_void, ts: *const c_void) -> i32 {
    unsafe { sem_timedwait(s, ts) }
}
#[no_mangle]
pub extern "C" fn _sem_post(s: *mut c_void) -> i32 {
    unsafe { sem_post(s) }
}
#[no_mangle]
pub extern "C" fn _sem_getvalue(s: *mut c_void, v: *mut i32) -> i32 {
    unsafe { sem_getvalue(s, v) }
}
/// Darwin `pthread_once_t` is `{ long __sig; char __opaque[8]; }` and statically
/// initialized to `_PTHREAD_ONCE_SIG_init` (0x30B1BCBA) — not zero.  Treating
/// only 0 as "not yet run" skipped every initializer in real binaries (jq's TLS
/// keys were never created, so all `pthread_getspecific` slots aliased key 0
/// and decContext / dtoa_context overwrote each other).  Handle both 0 (zero
/// initialized) and the Darwin signature, under a lock, and remember completion
/// in the signature word itself.
#[no_mangle]
pub extern "C" fn _pthread_once(once: *mut u64, init: extern "C" fn()) -> i32 {
    if once.is_null() { return 22; }
    const INIT_SIG: u64 = 0x30B1_BCBA;
    const DONE_SIG: u64 = 0x8000_0000_30B1_BCBA;
    unsafe {
        if core::ptr::read_volatile(once) == DONE_SIG { return 0; }
    }
    static ONCE_LOCK: std::sync::Mutex<()> = std::sync::Mutex::new(());
    let _g = ONCE_LOCK.lock().unwrap_or_else(|e| e.into_inner());
    unsafe {
        let v = core::ptr::read_volatile(once);
        if v == DONE_SIG { return 0; }
        let _ = INIT_SIG;
        init();
        core::ptr::write_volatile(once, DONE_SIG);
    }
    0
}
#[no_mangle]
pub extern "C" fn _pthread_mutexattr_setpolicy_np(_a: *mut c_void, _p: i32) -> i32 { 0 }
#[no_mangle]
pub extern "C" fn _pthread_rwlock_init(l: *mut c_void, _attr: *const c_void) -> i32 {
    unsafe { if !l.is_null() { core::ptr::write_bytes(l as *mut u8, 0, 64); } 0 }
}
#[no_mangle]
pub extern "C" fn _pthread_rwlock_destroy(_l: *mut c_void) -> i32 { 0 }
#[no_mangle]
pub extern "C" fn _pthread_rwlock_rdlock(_l: *mut c_void) -> i32 { 0 }
#[no_mangle]
pub extern "C" fn _pthread_rwlock_wrlock(_l: *mut c_void) -> i32 { 0 }
#[no_mangle]
pub extern "C" fn _pthread_rwlock_unlock(_l: *mut c_void) -> i32 { 0 }

pub fn symbol_table() -> Vec<(&'static str, usize)> {
    vec![
        ("_pthread_create", _pthread_create as *const () as usize),
        ("_pthread_join", _pthread_join as *const () as usize),
        ("_pthread_detach", _pthread_detach as *const () as usize),
        ("_pthread_exit", _pthread_exit as *const () as usize),
        ("_pthread_mutex_init", _pthread_mutex_init as *const () as usize),
        ("_pthread_mutex_destroy", _pthread_mutex_destroy as *const () as usize),
        ("_pthread_mutex_lock", _pthread_mutex_lock as *const () as usize),
        ("_pthread_mutex_unlock", _pthread_mutex_unlock as *const () as usize),
        ("_pthread_mutex_trylock", _pthread_mutex_trylock as *const () as usize),
        ("_pthread_mutexattr_init", _pthread_mutexattr_init as *const () as usize),
        ("_pthread_mutexattr_destroy", _pthread_mutexattr_destroy as *const () as usize),
        ("_pthread_mutexattr_settype", _pthread_mutexattr_settype as *const () as usize),
        ("_pthread_cond_init", _pthread_cond_init as *const () as usize),
        ("_pthread_cond_destroy", _pthread_cond_destroy as *const () as usize),
        ("_pthread_cond_wait", _pthread_cond_wait as *const () as usize),
        ("_pthread_cond_timedwait", _pthread_cond_timedwait as *const () as usize),
        ("_pthread_cond_signal", _pthread_cond_signal as *const () as usize),
        ("_pthread_cond_broadcast", _pthread_cond_broadcast as *const () as usize),
        ("_pthread_condattr_init", _pthread_condattr_init as *const () as usize),
        ("_pthread_condattr_destroy", _pthread_condattr_destroy as *const () as usize),
        ("_sem_init", _sem_init as *const () as usize),
        ("_sem_destroy", _sem_destroy as *const () as usize),
        ("_sem_wait", _sem_wait as *const () as usize),
        ("_sem_trywait", _sem_trywait as *const () as usize),
        ("_sem_timedwait", _sem_timedwait as *const () as usize),
        ("_sem_post", _sem_post as *const () as usize),
        ("_sem_getvalue", _sem_getvalue as *const () as usize),
        ("_pthread_once", _pthread_once as *const () as usize),
        ("_pthread_mutexattr_setpolicy_np", _pthread_mutexattr_setpolicy_np as *const () as usize),
        ("_pthread_rwlock_init", _pthread_rwlock_init as *const () as usize),
        ("_pthread_rwlock_destroy", _pthread_rwlock_destroy as *const () as usize),
        ("_pthread_rwlock_rdlock", _pthread_rwlock_rdlock as *const () as usize),
        ("_pthread_rwlock_wrlock", _pthread_rwlock_wrlock as *const () as usize),
        ("_pthread_rwlock_unlock", _pthread_rwlock_unlock as *const () as usize),
    ]
}
