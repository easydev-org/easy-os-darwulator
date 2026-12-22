//! concurrency_shims — Swift Concurrency runtime support shims (libswift_Concurrency
//! dependencies): dispatch_* stubs, pthread_main_np, memset_s, strncpy,
//! clock_getres, nanosleep, os_release, qos_class_self, signpost, unfair locks,
//! __cxa_atexit / __cxa_pure_virtual.

#![allow(non_snake_case)]

use core::ffi::c_void;

extern "C" {
    fn write(fd: i32, buf: *const u8, len: usize) -> isize;
    fn usleep(usec: u32) -> i32;
    fn clock_gettime(clk: i32, ts: *mut c_void) -> i32;
}

// ---- dispatch stubs (single-threaded execution: run blocks inline) ----
static mut DISPATCH_MAIN_Q: [u8; 64] = [0; 64];
static mut DISPATCH_TIMER_TYPE: [u8; 64] = [0; 64];

#[no_mangle] pub unsafe extern "C" fn _dispatch_async_f(_q: *mut u8, ctx: *mut u8, f: Option<extern "C" fn(*mut u8)>) {
    if let Some(f) = f { f(ctx); }
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_sync_f(_q: *mut u8, ctx: *mut u8, f: Option<extern "C" fn(*mut u8)>) {
    if let Some(f) = f { f(ctx); }
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_after_f(_when: u64, _q: *mut u8, ctx: *mut u8, f: Option<extern "C" fn(*mut u8)>) {
    if let Some(f) = f { f(ctx); }
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_get_global_queue(_priority: i64, _flags: usize) -> *mut u8 {
    return &raw mut DISPATCH_MAIN_Q as *mut u8;
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_main() {}
#[no_mangle] pub unsafe extern "C" fn _dispatch_activate(_o: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn _dispatch_release(_o: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn _dispatch_set_context(_o: *mut u8, _ctx: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn _dispatch_source_create(_ty: *mut u8, _h: usize, _mask: usize, _q: *mut u8) -> *mut u8 {
    return &raw mut DISPATCH_TIMER_TYPE as *mut u8;
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_source_set_event_handler_f(_s: *mut u8, _h: Option<extern "C" fn(*mut u8)>) {}
#[no_mangle] pub unsafe extern "C" fn _dispatch_source_set_timer(_s: *mut u8, _start: u64, _interval: u64, _leeway: u64) {}
#[no_mangle] pub unsafe extern "C" fn _dispatch_assert_queue_v2(_q: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn _dispatch_walltime(_when: *mut u8, _delta: i64) -> u64 { return 0; }
#[no_mangle] pub unsafe extern "C" fn _dispatch_queue_create(_label: *const u8, _attr: *mut u8) -> *mut u8 {
    return &raw mut DISPATCH_MAIN_Q as *mut u8;
}
#[export_name = "_dispatch_assert_queue$V2"]
pub unsafe extern "C" fn _dispatch_assert_queue_v2_b(_q: *mut u8) {}

// ---- pthread / misc libc ----
#[no_mangle] pub extern "C" fn _pthread_main_np() -> i32 { 1 }
#[no_mangle] pub unsafe extern "C" fn _nanosleep(req: *const u64, rem: *mut u64) -> i32 {
    // struct timespec { i64 tv_sec; i64 tv_nsec; }
    let sec = *req;
    let nsec = *req.add(1);
    let usec = (sec * 1_000_000 + nsec / 1000) as u32;
    let r = usleep(usec.min(1_000_000));
    if !rem.is_null() { *rem = 0; *rem.add(1) = 0; }
    r
}
#[no_mangle] pub unsafe extern "C" fn _clock_getres(_clk: i32, ts: *mut u64) -> i32 {
    if !ts.is_null() { *ts = 0; *ts.add(1) = 1000; }
    0
}
#[no_mangle] pub unsafe extern "C" fn _memset_s(dst: *mut u8, dsz: usize, val: i32, n: usize) -> i32 {
    if n > dsz { return 22; }
    let mut i = 0;
    while i < n { *dst.add(i) = val as u8; i += 1; }
    0
}
#[no_mangle] pub unsafe extern "C" fn _strncpy(dst: *mut u8, src: *const u8, n: usize) -> *mut u8 {
    let mut i = 0;
    while i < n {
        let c = *src.add(i);
        *dst.add(i) = c;
        if c == 0 {
            let mut j = i + 1;
            while j < n { *dst.add(j) = 0; j += 1; }
            break;
        }
        i += 1;
    }
    dst
}
#[no_mangle] pub unsafe extern "C" fn ___cxa_atexit(_f: usize, _a: *mut u8, _d: *mut u8) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn ___cxa_pure_virtual() { loop {} }
#[no_mangle] pub unsafe extern "C" fn _os_release(_o: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn _qos_class_self() -> u32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _os_signpost_id_make_with_pointer(_d: *mut u8, _p: *mut u8) -> u64 { 0 }
#[no_mangle] pub unsafe extern "C" fn _os_unfair_recursive_lock_lock_with_options(_l: *mut u8, _o: u32) -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _os_unfair_recursive_lock_unlock(_l: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn _os_unfair_recursive_lock_trylock(_l: *mut u8) -> i32 { 1 }
#[no_mangle] pub unsafe extern "C" fn _swift_reportToDebugger(_flags: usize, _msg: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn _swift_shouldReportFatalErrorsToDebugger() -> u8 { 0 }
// TSan hooks are imported as function-pointer variables (the runtime checks
// them for null before calling), so export data slots holding 0.
#[no_mangle] pub static mut __swift_tsan_acquire: usize = 0;
#[no_mangle] pub static mut __swift_tsan_release: usize = 0;
#[no_mangle] pub unsafe extern "C" fn _concurrencyEnableCooperativeQueues(_e: u8) {}
#[no_mangle] pub unsafe extern "C" fn _concurrencyEnableTaskSlabAllocator(_e: u8) {}
#[no_mangle] pub unsafe extern "C" fn _concurrencyIsCurrentExecutorLegacyModeOverride() -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _concurrencyValidateUncheckedContinuations() {}

#[no_mangle] pub unsafe extern "C" fn _voucher_adopt(_v: *mut u8) -> *mut u8 { core::ptr::null_mut() }
#[no_mangle] pub unsafe extern "C" fn _voucher_copy(_v: *mut u8) -> *mut u8 { core::ptr::null_mut() }

pub fn symbol_table() -> Vec<(&'static str, usize)> {
    vec![
        ("_dispatch_async_f", _dispatch_async_f as *const () as usize),
        ("_dispatch_sync_f", _dispatch_sync_f as *const () as usize),
        ("_dispatch_after_f", _dispatch_after_f as *const () as usize),
        ("_dispatch_get_global_queue", _dispatch_get_global_queue as *const () as usize),
        ("_dispatch_main", _dispatch_main as *const () as usize),
        ("_dispatch_activate", _dispatch_activate as *const () as usize),
        ("_dispatch_release", _dispatch_release as *const () as usize),
        ("_dispatch_set_context", _dispatch_set_context as *const () as usize),
        ("_dispatch_source_create", _dispatch_source_create as *const () as usize),
        ("_dispatch_source_set_event_handler_f", _dispatch_source_set_event_handler_f as *const () as usize),
        ("_dispatch_source_set_timer", _dispatch_source_set_timer as *const () as usize),
        ("_dispatch_assert_queue$V2", _dispatch_assert_queue_v2 as *const () as usize),
        ("_dispatch_walltime", _dispatch_walltime as *const () as usize),
        ("_dispatch_queue_create", _dispatch_queue_create as *const () as usize),
        ("__dispatch_main_q", &raw mut DISPATCH_MAIN_Q as *const () as usize),
        ("__dispatch_source_type_timer", &raw mut DISPATCH_TIMER_TYPE as *const () as usize),
        ("_pthread_main_np", _pthread_main_np as *const () as usize),
        ("_voucher_adopt", _voucher_adopt as *const () as usize),
        ("_voucher_copy", _voucher_copy as *const () as usize),
        ("_nanosleep", _nanosleep as *const () as usize),
        ("_clock_getres", _clock_getres as *const () as usize),
        ("_memset_s", _memset_s as *const () as usize),
        ("_strncpy", _strncpy as *const () as usize),
        ("___cxa_atexit", ___cxa_atexit as *const () as usize),
        ("___cxa_pure_virtual", ___cxa_pure_virtual as *const () as usize),
        ("_os_release", _os_release as *const () as usize),
        ("_qos_class_self", _qos_class_self as *const () as usize),
        ("_os_signpost_id_make_with_pointer", _os_signpost_id_make_with_pointer as *const () as usize),
        ("_os_unfair_recursive_lock_lock_with_options", _os_unfair_recursive_lock_lock_with_options as *const () as usize),
        ("_os_unfair_recursive_lock_unlock", _os_unfair_recursive_lock_unlock as *const () as usize),
        ("_os_unfair_recursive_lock_trylock", _os_unfair_recursive_lock_trylock as *const () as usize),
        ("__swift_reportToDebugger", _swift_reportToDebugger as *const () as usize),
        ("__swift_shouldReportFatalErrorsToDebugger", _swift_shouldReportFatalErrorsToDebugger as *const () as usize),
        ("__swift_tsan_acquire", &raw mut __swift_tsan_acquire as *const () as usize),
        ("__swift_tsan_release", &raw mut __swift_tsan_release as *const () as usize),
        ("_concurrencyEnableCooperativeQueues", _concurrencyEnableCooperativeQueues as *const () as usize),
        ("_concurrencyEnableTaskSlabAllocator", _concurrencyEnableTaskSlabAllocator as *const () as usize),
        ("_concurrencyIsCurrentExecutorLegacyModeOverride", _concurrencyIsCurrentExecutorLegacyModeOverride as *const () as usize),
        ("_concurrencyValidateUncheckedContinuations", _concurrencyValidateUncheckedContinuations as *const () as usize),
    ]
}
