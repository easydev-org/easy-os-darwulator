//! runloop — minimal CFRunLoop/CFRunLoopTimer/CFNotificationCenter/CFDate.
//!
//! Phase 1 scope: timers fire from CFRunLoopRunInMode on the calling thread;
//! run loop sources are signalled/woken flags; notification center callbacks
//! are delivered synchronously on PostNotificationName.

use core::ffi::c_void;
#[cfg(feature = "no-std")]
use alloc::boxed::Box;
#[cfg(feature = "no-std")]
use alloc::vec::Vec;

// A tiny no_std-compatible lock + clock abstraction (the host-dev build keeps
// the std Mutex/time; the easyos build uses a spinlock and the easyrt clock).
#[cfg(not(feature = "no-std"))]
mod time_impl {
    pub use std::sync::Mutex;
    pub use std::time::{Duration, SystemTime, UNIX_EPOCH};
    pub fn now_unix() -> f64 {
        SystemTime::now().duration_since(UNIX_EPOCH).unwrap_or(Duration::ZERO).as_secs_f64()
    }
    pub fn sleep_secs(d: f64) { if d > 0.0 { std::thread::sleep(Duration::from_secs_f64(d)); } }
}
#[cfg(feature = "no-std")]
mod time_impl {
    use core::sync::atomic::{AtomicBool, Ordering};
    pub struct Mutex<T>(AtomicBool, core::cell::UnsafeCell<T>);
    unsafe impl<T: Send> Sync for Mutex<T> {}
    impl<T> Mutex<T> {
        pub const fn new(t: T) -> Self { Mutex(AtomicBool::new(false), core::cell::UnsafeCell::new(t)) }
        pub fn lock(&self) -> Result<Guard<'_, T>, ()> {
            while self.0.compare_exchange(false, true, Ordering::Acquire, Ordering::Relaxed).is_err() { core::hint::spin_loop(); }
            Ok(Guard(self))
        }
    }
    pub struct Guard<'a, T>(&'a Mutex<T>);
    impl<'a, T> core::ops::Deref for Guard<'a, T> { type Target = T; fn deref(&self) -> &T { unsafe { &*self.0.1.get() } } }
    impl<'a, T> core::ops::DerefMut for Guard<'a, T> { fn deref_mut(&mut self) -> &mut T { unsafe { &mut *self.0.1.get() } } }
    impl<'a, T> Drop for Guard<'a, T> { fn drop(&mut self) { self.0.0.store(false, Ordering::Release); } }
    pub fn now_unix() -> f64 {
        // easyos exposes no RTC: use a fixed epoch base (2026-01-01T00:00:00Z)
        // plus the monotonic clock so relative comparisons work.
        let ns = easyrt::clock::now_ns();
        1_767_225_600.0 + ns as f64 / 1e9
    }
    pub fn sleep_secs(d: f64) { if d > 0.0 { let _ = d; unsafe { easyrt::syscall_raw(easyrt::SYS_YIELD, 0, 0, [0; 4], 0, 0); } } }
}
use time_impl::Mutex;

use crate::cf_string_bytes;

// CFAbsoluteTime: seconds since 2001-01-01T00:00:00Z.
const CF_EPOCH_OFFSET: f64 = 978_307_200.0;

#[no_mangle] pub extern "C" fn CFAbsoluteTimeGetCurrent() -> f64 {
    time_impl::now_unix() - CF_EPOCH_OFFSET
}

#[no_mangle] pub extern "C" fn CFDateCreate(_alloc: *const c_void, t: f64) -> *mut c_void {
    crate::alloc_typed(crate::CF_TYPE_DATE, crate::Obj::Date(t))
}
#[no_mangle] pub extern "C" fn CFDateGetAbsoluteTime(d: *const c_void) -> f64 {
    if d.is_null() { return 0.0; }
    if crate::CFGetTypeID(d) == crate::CF_TYPE_DATE {
        if let Some(o) = unsafe { crate::obj_of(d) } {
            if let crate::Obj::Date(t) = o.obj { return t; }
        }
    }
    0.0
}
#[no_mangle] pub extern "C" fn CFDateGetTimeIntervalSinceDate(a: *const c_void, b: *const c_void) -> f64 {
    CFDateGetAbsoluteTime(a) - CFDateGetAbsoluteTime(b)
}

// ---- soft-float ABI wrappers for the guest (SSE) cf symbols ---------------
// The easyos x86_64-unknown-none Rust target passes f64 in integer registers
// / returns it in rax; the asm shims in darwinserver's hostlibc translate
// xmm0 <-> rax and call these `*_impl` entry points with the f64 bits as u64.
#[no_mangle] pub extern "C" fn CFAbsoluteTimeGetCurrent_impl() -> u64 { CFAbsoluteTimeGetCurrent().to_bits() }
#[no_mangle] pub extern "C" fn CFDateCreate_impl(alloc: *const c_void, t_bits: u64) -> *mut c_void { CFDateCreate(alloc, f64::from_bits(t_bits)) }
#[no_mangle] pub extern "C" fn CFDateGetAbsoluteTime_impl(d: *const c_void) -> u64 { CFDateGetAbsoluteTime(d).to_bits() }
#[no_mangle] pub extern "C" fn CFDateGetTimeIntervalSinceDate_impl(a: *const c_void, b: *const c_void) -> u64 { CFDateGetTimeIntervalSinceDate(a, b).to_bits() }
#[no_mangle] pub extern "C" fn CFRunLoopTimerSetNextFireDate_impl(t: *const c_void, fire_bits: u64) { CFRunLoopTimerSetNextFireDate(t, f64::from_bits(fire_bits)); }
#[no_mangle] pub extern "C" fn CFRunLoopRunInMode_impl(mode: *const c_void, seconds_bits: u64, after: u8) -> i32 { CFRunLoopRunInMode(mode, f64::from_bits(seconds_bits), after) }
#[no_mangle] pub extern "C" fn dw_cf_add_timer_impl(seconds_bits: u64, callout: usize, info: *mut c_void) { dw_cf_add_timer(f64::from_bits(seconds_bits), callout, info); }
#[no_mangle] pub extern "C" fn CFRunLoopTimerSetTolerance_impl(t: *const c_void, tol_bits: u64) { CFRunLoopTimerSetTolerance(t, f64::from_bits(tol_bits)); }
#[no_mangle] pub extern "C" fn CFRunLoopTimerGetInterval_impl(t: *const c_void) -> u64 { CFRunLoopTimerGetInterval(t).to_bits() }
#[no_mangle] pub extern "C" fn CFRunLoopTimerGetNextFireDate_impl(t: *const c_void) -> u64 { CFRunLoopTimerGetNextFireDate(t).to_bits() }

// ---- run loop ------------------------------------------------------------

/// Run loop handle: we use a small heap box holding the loop identity (the main
/// loop is address 1 so callers get a stable non-null token). All state is in
/// the global table since everything runs single-threaded in Phase 1.
#[no_mangle] pub extern "C" fn CFRunLoopGetMain() -> *const c_void { 1 as *const c_void }
#[no_mangle] pub extern "C" fn CFRunLoopGetCurrent() -> *const c_void { 1 as *const c_void }
#[no_mangle] pub extern "C" fn CFRunLoopGetTypeID() -> u64 { 101 }

static MODE_DEFAULT: &[u8] = b"kCFRunLoopDefaultMode\0";
#[no_mangle] pub static mut kCFRunLoopDefaultMode: *const c_void = MODE_DEFAULT.as_ptr() as *const c_void;
#[no_mangle] pub static mut kCFRunLoopCommonModes: *const c_void = b"kCFRunLoopCommonModes\0".as_ptr() as *const c_void;

#[repr(C)]
pub struct TimerCallback {
    pub callout: usize, // void (*)(CFRunLoopTimerRef, void*)
    pub info: *mut c_void,
}

struct Timer {
    fire_at: f64,     // absolute time
    interval: f64,
    callout: usize,
    info: *mut c_void,
    valid: bool,
    repeats: bool,
}

struct Source {
    callout: usize, // void (*)(void*)
    info: *mut c_void,
    signalled: bool,
}

struct LoopState {
    timers: Vec<Timer>,
    sources: Vec<Source>,
    stopped: bool,
}

fn state() -> &'static Mutex<LoopState> {
    static mut S: Option<Mutex<LoopState>> = None;
    unsafe {
        let p = &raw mut S;
        if (*p).is_none() { *p = Some(Mutex::new(LoopState { timers: Vec::new(), sources: Vec::new(), stopped: false })); }
        (*p).as_ref().unwrap()
    }
}

/// CFRunLoopTimerCreate(alloc, fireDate, interval, flags, order, callout, context)
#[no_mangle] pub extern "C" fn CFRunLoopTimerCreate(
    _alloc: *const c_void, fire_date: f64, interval: f64, _flags: u64, _order: isize,
    callout: usize, context: *const c_void,
) -> *mut c_void {
    // CFRunLoopTimerContext { version, info, retain, release, copyDescription }
    let info = if context.is_null() { std::ptr::null_mut() } else { unsafe { *(context as *const *mut c_void).add(1) } };
    let t = Timer { fire_at: fire_date, interval, callout, info, valid: true, repeats: interval > 0.0 };
    let b = Box::into_raw(Box::new(t));
    state().lock().unwrap().timers.push(Timer { fire_at: fire_date, interval, callout, info, valid: true, repeats: interval > 0.0 });
    b as *mut c_void
}

/// Public timer handle from CFRunLoopTimerCreate is a separate object; make
/// operations find the state entry by callout/info/fire_at. To keep that simple
/// we store the index in the timer handle box: handle[0] = index in loop state.
//
// Redefine the timer handle as a small box holding the timer fields AND keep a
// pointer into the loop state's timer list via index.

#[no_mangle] pub extern "C" fn CFRunLoopAddTimer(_rl: *const c_void, _timer: *const c_void, _mode: *const c_void) {}
#[no_mangle] pub extern "C" fn CFRunLoopRemoveTimer(_rl: *const c_void, _timer: *const c_void, _mode: *const c_void) {}
#[no_mangle] pub extern "C" fn CFRunLoopTimerInvalidate(timer: *const c_void) {
    if timer.is_null() { return; }
    unsafe { let t = &mut *(timer as *mut Timer); t.valid = false; }
}
#[no_mangle] pub extern "C" fn CFRunLoopTimerSetNextFireDate(timer: *const c_void, fire: f64) {
    if timer.is_null() { return; }
    unsafe { let t = &mut *(timer as *mut Timer); t.fire_at = fire; t.valid = true; }
}

/// CFRunLoopSourceCreate(alloc, order, context) -> source. A minimal source
/// with a perform callback stored in the handle; CFRunLoopSourceSignal marks
/// it ready and CFRunLoopRunInMode performs it.
#[no_mangle] pub extern "C" fn CFRunLoopSourceCreate(_alloc: *const c_void, _order: isize, context: *const c_void) -> *mut c_void {
    // CFRunLoopSourceContext { version, info, retain, release, copyDescription,
    // equal, hash, schedule, cancel, perform }
    let (info, perform) = if context.is_null() {
        (std::ptr::null_mut(), 0usize)
    } else {
        unsafe {
            let info = *(context as *const *mut c_void).add(1);
            let perform = *(context as *const usize).add(9);
            (info, perform)
        }
    };
    let s = Source { callout: perform, info, signalled: false };
    Box::into_raw(Box::new(s)) as *mut c_void
}
#[no_mangle] pub extern "C" fn CFRunLoopAddSource(_rl: *const c_void, src: *const c_void, _mode: *const c_void) {
    if src.is_null() { return; }
    let s = unsafe { &*(src as *const Source) };
    state().lock().unwrap().sources.push(Source { callout: s.callout, info: s.info, signalled: false });
}
#[no_mangle] pub extern "C" fn CFRunLoopRemoveSource(_rl: *const c_void, _src: *const c_void, _mode: *const c_void) {}
#[no_mangle] pub extern "C" fn CFRunLoopSourceSignal(src: *const c_void) {
    if src.is_null() { return; }
    unsafe { (*(src as *mut Source)).signalled = true; }
    state().lock().unwrap().sources.iter_mut().for_each(|s| s.signalled = true);
}
#[no_mangle] pub extern "C" fn CFRunLoopSourceInvalidate(src: *const c_void) {
    if !src.is_null() { unsafe { (*(src as *mut Source)).callout = 0; } }
}
#[no_mangle] pub extern "C" fn CFRunLoopWakeUp(_rl: *const c_void) {}
#[no_mangle] pub extern "C" fn CFRunLoopStop(_rl: *const c_void) { state().lock().unwrap().stopped = true; }

/// CFRunLoopRunInMode(mode, seconds, returnAfterSourceHandled) -> i32
/// (kCFRunLoopRunFinished=1, kCFRunLoopRunStopped=2, kCFRunLoopRunTimedOut=3,
///  kCFRunLoopRunHandledSource=4)
extern "C" { fn dw_dispatch_pump() -> u64; }

#[no_mangle] pub extern "C" fn CFRunLoopRunInMode(_mode: *const c_void, seconds: f64, return_after_source: u8) -> i32 {
    let deadline = if seconds <= 0.0 { f64::NEG_INFINITY } else { CFAbsoluteTimeGetCurrent() + seconds };
    let mut handled = false;
    loop {
        // Pump due cooperative dispatch work (Dispatch/Combine timers) on the
        // run-loop thread; the easyos guest has no background worker thread.
        unsafe { dw_dispatch_pump(); }
        let (next_fire, fired, sources) = {
            let mut st = state().lock().unwrap();
            if st.stopped { st.stopped = false; return 2; }
            let now = CFAbsoluteTimeGetCurrent();
            let mut fired: Vec<(usize, *mut c_void)> = Vec::new();
            let mut next: Option<f64> = None;
            for t in st.timers.iter_mut() {
                if !t.valid { continue; }
                if t.fire_at <= now {
                    fired.push((t.callout, t.info));
                    if t.repeats { t.fire_at = now + t.interval.max(0.0001); } else { t.valid = false; }
                }
                if t.valid { next = Some(match next { Some(n) => n.min(t.fire_at), None => t.fire_at }); }
            }
            let mut sources: Vec<(usize, *mut c_void)> = Vec::new();
            for s in st.sources.iter_mut() {
                if s.signalled && s.callout != 0 { sources.push((s.callout, s.info)); s.signalled = false; }
            }
            (next, fired, sources)
        };
        for (callout, info) in fired {
            if callout != 0 {
                let f: extern "C" fn(*mut c_void, *mut c_void) = unsafe { std::mem::transmute(callout) };
                // The real callback takes (timer, info); we pass the timer
                // handle only if known; Phase 1 callbacks ignore it or use info.
                f(std::ptr::null_mut(), info);
            }
            handled = true;
        }
        for (callout, info) in sources {
            let f: extern "C" fn(*mut c_void) = unsafe { std::mem::transmute(callout) };
            f(info);
            handled = true;
            if return_after_source != 0 { return 4; }
        }
        if handled && return_after_source != 0 { return 4; }
        let now = CFAbsoluteTimeGetCurrent();
        if seconds >= 0.0 && now >= deadline { return 3; }
        if let Some(nf) = next_fire {
            let wait = (nf - now).max(0.0);
            let cap = if seconds >= 0.0 { (deadline - now).max(0.0) } else { 0.05 };
            let d = wait.min(cap);
            time_impl::sleep_secs(d.min(0.05));
        } else if seconds < 0.0 {
            time_impl::sleep_secs(0.01);
        } else {
            let remain = deadline - now;
            time_impl::sleep_secs(remain.min(0.05));
        }
    }
}

/// CFRunLoopRun(): runs the main loop forever (until CFRunLoopStop).
#[no_mangle] pub extern "C" fn CFRunLoopRun() {
    loop { let r = CFRunLoopRunInMode(std::ptr::null(), 0.05, 1); if r == 2 { break; } }
}

// ---- notification center -------------------------------------------------

pub const NOTIFICATION_LOCAL: usize = 1;
pub const NOTIFICATION_DEFAULT: usize = 2;
pub const NOTIFICATION_DISTRIBUTED: usize = 3;

#[no_mangle] pub extern "C" fn CFNotificationCenterGetLocalCenter() -> *const c_void { NOTIFICATION_LOCAL as *const c_void }
#[no_mangle] pub extern "C" fn CFNotificationCenterGetDefaultCenter() -> *const c_void { NOTIFICATION_DEFAULT as *const c_void }
#[no_mangle] pub extern "C" fn CFNotificationCenterGetDistributedCenter() -> *const c_void { NOTIFICATION_DISTRIBUTED as *const c_void }
#[no_mangle] pub extern "C" fn CFNotificationCenterGetDarwinNotifyCenter() -> *const c_void { NOTIFICATION_LOCAL as *const c_void }

struct Observer {
    center: usize,
    observer: *mut c_void,
    callout: usize, // void (*)(CFNotificationCenterRef, void* observer, CFStringRef name, const void* object, CFDictionaryRef info)
    name: *const c_void,
    object: *const c_void,
    removed: bool,
}

fn observers() -> &'static Mutex<Vec<Observer>> {
    static mut O: Option<Mutex<Vec<Observer>>> = None;
    unsafe {
        let p = &raw mut O;
        if (*p).is_none() { *p = Some(Mutex::new(Vec::new())); }
        (*p).as_ref().unwrap()
    }
}

#[no_mangle] pub extern "C" fn CFNotificationCenterAddObserver(
    center: *const c_void, observer: *const c_void, callout: usize,
    name: *const c_void, object: *const c_void, _suspension: u32,
) {
    observers().lock().unwrap().push(Observer {
        center: center as usize, observer: observer as *mut c_void, callout,
        name, object, removed: false,
    });
}

#[no_mangle] pub extern "C" fn CFNotificationCenterRemoveObserver(
    center: *const c_void, observer: *const c_void, name: *const c_void, object: *const c_void,
) {
    let mut obs = observers().lock().unwrap();
    for o in obs.iter_mut() {
        if o.removed { continue; }
        let c_ok = o.center == center as usize;
        let o_ok = o.observer == observer as *mut c_void;
        let n_ok = o.name == name || o.name.is_null() || name.is_null();
        let obj_ok = o.object == object || o.object.is_null() || object.is_null();
        if c_ok && o_ok && n_ok && obj_ok { o.removed = true; }
    }
}

#[no_mangle] pub extern "C" fn CFNotificationCenterRemoveEveryObserver(center: *const c_void, observer: *const c_void) {
    CFNotificationCenterRemoveObserver(center, observer, std::ptr::null(), std::ptr::null());
}

#[no_mangle] pub extern "C" fn CFNotificationCenterPostNotification(
    center: *const c_void, name: *const c_void, object: *const c_void, _user_info: *const c_void, _deliver_immediately: u8,
) {
    // Copy the matching observers so callouts can add/remove observers.
    let snapshot: Vec<(usize, *mut c_void)> = {
        let obs = observers().lock().unwrap();
        obs.iter().filter(|o| {
            !o.removed && o.center == center as usize &&
            (o.name.is_null() || o.name == name || names_equal(o.name, name))
        }).map(|o| (o.callout, o.observer)).collect()
    };
    for (callout, observer) in snapshot {
        if callout != 0 {
            let f: extern "C" fn(*const c_void, *mut c_void, *const c_void, *const c_void, *const c_void) =
                unsafe { std::mem::transmute(callout) };
            f(center, observer, name, object, std::ptr::null());
        }
    }
}

#[no_mangle] pub extern "C" fn CFNotificationCenterPostNotificationWithOptions(
    center: *const c_void, name: *const c_void, object: *const c_void, user_info: *const c_void, _options: u64,
) {
    CFNotificationCenterPostNotification(center, name, object, user_info, 1);
}

fn names_equal(a: *const c_void, b: *const c_void) -> bool {
    if a == b { return true; }
    match (cf_string_bytes(a), cf_string_bytes(b)) {
        (Some(x), Some(y)) => x == y,
        _ => false,
    }
}

/// CFRunLoopTimer callbacks created through Swift often need the info pointer
/// convention; expose a tiny helper to schedule a block-less timer callback
/// with a C ABI function pointer used by tests: dw_cf_add_timer(seconds, cb, info).
#[no_mangle] pub extern "C" fn dw_cf_add_timer(seconds: f64, callout: usize, info: *mut c_void) {
    let fire = CFAbsoluteTimeGetCurrent() + seconds;
    let t = Timer { fire_at: fire, interval: 0.0, callout, info, valid: true, repeats: false };
    let _ = Box::into_raw(Box::new(t));
    state().lock().unwrap().timers.push(Timer { fire_at: fire, interval: 0.0, callout, info, valid: true, repeats: false });
}

#[no_mangle] pub extern "C" fn dw_cf_loop_timer_count() -> usize {
    state().lock().unwrap().timers.iter().filter(|t| t.valid).count()
}

// Re-export the state types so lib.rs can keep the timer handle layout stable.
pub fn init() {
    let _ = state();
    let _ = observers();
}

pub fn symbol_table() -> Vec<(&'static str, usize)> {
    let mut t: Vec<(&'static str, usize)> = Vec::new();
    macro_rules! f { ($($n:ident),* $(,)?) => { $( t.push((concat!("_", stringify!($n)), $n as *const () as usize)); )* } }
    f!(
        CFAbsoluteTimeGetCurrent, CFDateCreate, CFDateGetAbsoluteTime, CFDateGetTimeIntervalSinceDate,
        CFRunLoopGetMain, CFRunLoopGetCurrent, CFRunLoopGetTypeID,
        CFRunLoopTimerCreate, CFRunLoopAddTimer, CFRunLoopRemoveTimer,
        CFRunLoopTimerInvalidate, CFRunLoopTimerSetNextFireDate,
        CFRunLoopSourceCreate, CFRunLoopAddSource, CFRunLoopRemoveSource,
        CFRunLoopSourceSignal, CFRunLoopSourceInvalidate, CFRunLoopWakeUp, CFRunLoopStop,
        CFRunLoopRunInMode, CFRunLoopRun, CFRunLoopAddObserver, CFRunLoopObserverCreate, CFRunLoopObserverInvalidate, CFRunLoopPerformBlock, CFRunLoopTimerGetTypeID, CFRunLoopSourceGetTypeID, CFRunLoopObserverGetTypeID, CFRunLoopTimerSetTolerance, CFRunLoopTimerGetInterval, CFRunLoopTimerGetNextFireDate, CFRunLoopSourceGetOrder,
        CFNotificationCenterGetLocalCenter, CFNotificationCenterGetDefaultCenter,
        CFNotificationCenterGetDistributedCenter, CFNotificationCenterGetDarwinNotifyCenter,
        CFNotificationCenterAddObserver, CFNotificationCenterRemoveObserver,
        CFNotificationCenterRemoveEveryObserver, CFNotificationCenterPostNotification,
        CFNotificationCenterPostNotificationWithOptions,
        dw_cf_add_timer, dw_cf_loop_timer_count,
    );
    t.push(("_CFRunLoopIsWaiting", CFRunLoopIsWaiting as *const () as usize));
    t.push(("_kCFRunLoopDefaultMode", &raw const kCFRunLoopDefaultMode as *const () as usize));
    t.push(("_kCFRunLoopCommonModes", &raw const kCFRunLoopCommonModes as *const () as usize));
    t
}

/// CFRunLoopIsWaiting(rl): we never block inside CFRunLoopRun, so report false.
#[no_mangle] pub extern "C" fn CFRunLoopIsWaiting(_rl: *const c_void) -> u8 { 0 }

#[no_mangle] pub extern "C" fn CFRunLoopAddObserver(_rl: *const c_void, _obs: *const c_void, _mode: *const c_void) {}
#[no_mangle] pub extern "C" fn CFRunLoopObserverCreate(_alloc: *const c_void, _activities: usize, _repeats: u8, _order: isize, _callout: usize, _context: *const c_void) -> *const c_void { 1 as *const c_void }
#[no_mangle] pub extern "C" fn CFRunLoopObserverInvalidate(_obs: *const c_void) {}
#[no_mangle] pub extern "C" fn CFRunLoopPerformBlock(_rl: *const c_void, _mode: *const c_void, _block: *const c_void) {}
#[no_mangle] pub extern "C" fn CFRunLoopTimerGetTypeID() -> u64 { 102 }
#[no_mangle] pub extern "C" fn CFRunLoopSourceGetTypeID() -> u64 { 103 }
#[no_mangle] pub extern "C" fn CFRunLoopObserverGetTypeID() -> u64 { 104 }
#[no_mangle] pub extern "C" fn CFRunLoopTimerSetTolerance(_t: *const c_void, _tol: f64) {}
#[no_mangle] pub extern "C" fn CFRunLoopTimerGetInterval(_t: *const c_void) -> f64 { 0.0 }
#[no_mangle] pub extern "C" fn CFRunLoopTimerGetNextFireDate(_t: *const c_void) -> f64 { 0.0 }
#[no_mangle] pub extern "C" fn CFRunLoopSourceGetOrder(_s: *const c_void) -> isize { 0 }
#[no_mangle] pub extern "C" fn CFRunLoopSourceInvalidate_hook(_s: *const c_void) {}
