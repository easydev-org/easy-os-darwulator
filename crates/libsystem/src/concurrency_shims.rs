//! concurrency_shims — Swift Concurrency runtime support shims (libswift_Concurrency
//! dependencies): dispatch_* stubs, pthread_main_np, memset_s, strncpy,
//! clock_getres, nanosleep, os_release, qos_class_self, signpost, unfair locks,
//! __cxa_atexit / __cxa_pure_virtual.

#![allow(non_snake_case)]

use core::ffi::c_void;
use std::sync::atomic::{AtomicU64, Ordering};
use std::sync::Mutex;
use darwulator_hostsys::hostlibc3::*;



// ---- libdispatch C ABI with real worker threads -------------------------
// dispatch_queue_create returns a real queue object (serial: one worker thread;
// concurrent: one thread per async item).  The global queue and the main queue
// keep the cooperative pump (dw_dispatch_async/dw_dispatch_pump) so the
// existing single-threaded main loop and easyos guest keep working.
static mut DISPATCH_MAIN_Q: [u8; 64] = [0; 64];
static mut DISPATCH_TIMER_TYPE: [u8; 64] = [0; 64];
#[export_name = "_dispatch_queue_attr_concurrent"]
pub static mut DISPATCH_QUEUE_ATTR_CONCURRENT: [u8; 8] = [0; 8];

type DispFn = extern "C" fn(*mut u8);
struct DwCQueue {
    serial: bool,
    items: Mutex<Vec<(DispFn, *mut u8)>>,
    cond: std::sync::Condvar,
    started: std::sync::atomic::AtomicBool,
}
unsafe impl Send for DwCQueue {}
unsafe impl Sync for DwCQueue {}


unsafe fn dw_spawn(f: extern "C" fn(*mut c_void) -> *mut c_void, arg: *mut c_void) {
    let mut t: usize = 0;
    if pthread_create(&mut t, core::ptr::null(), f, arg) == 0 {
        pthread_detach(t);
    }
}
extern "C" fn dw_cqueue_worker(p: *mut c_void) -> *mut c_void {
    let q = unsafe { &*(p as *const DwCQueue) };
    loop {
        let mut g = q.items.lock().unwrap();
        loop {
            if !g.is_empty() {
                let (f, ctx) = g.remove(0);
                drop(g);
                f(ctx);
                g = q.items.lock().unwrap();
            } else {
                break;
            }
        }
        g = q.cond.wait(g).unwrap();
        drop(g);
    }
}
struct DwOneShot { f: DispFn, ctx: *mut u8 }
extern "C" fn dw_oneshot(p: *mut c_void) -> *mut c_void {
    let b = unsafe { Box::from_raw(p as *mut DwOneShot) };
    (b.f)(b.ctx);
    core::ptr::null_mut()
}

fn dw_is_global_like(q: *mut u8) -> bool {
    let base = &raw mut DISPATCH_MAIN_Q as *mut u8;
    q.is_null() || q == base
}

#[no_mangle] pub unsafe extern "C" fn _dispatch_queue_create(_label: *const u8, attr: *mut u8) -> *mut u8 {
    let concurrent = !attr.is_null();
    let q = Box::new(DwCQueue {
        serial: !concurrent,
        items: Mutex::new(Vec::new()),
        cond: std::sync::Condvar::new(),
        started: std::sync::atomic::AtomicBool::new(false),
    });
    Box::into_raw(q) as *mut u8
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_async_f(q: *mut u8, ctx: *mut u8, f: Option<DispFn>) {
    let Some(f) = f else { return };
    if dw_is_global_like(q) { dw_enqueue(std::time::Instant::now(), f, ctx); return; }
    let q = &*(q as *const DwCQueue);
    if !q.serial {
        let b = Box::into_raw(Box::new(DwOneShot { f, ctx }));
        dw_spawn(dw_oneshot, b as *mut c_void);
        return;
    }
    {
        let mut g = q.items.lock().unwrap();
        g.push((f, ctx));
        if !q.started.swap(true, Ordering::SeqCst) {
            drop(g);
            dw_spawn(dw_cqueue_worker, q as *const DwCQueue as *mut c_void);
            return;
        }
    }
    q.cond.notify_one();
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_sync_f(_q: *mut u8, ctx: *mut u8, f: Option<DispFn>) {
    if let Some(f) = f { f(ctx); }
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_after_f(when: u64, q: *mut u8, ctx: *mut u8, f: Option<DispFn>) {
    let Some(f) = f else { return };
    // libswift_Concurrency's `_swift_dispatchEnqueueWithDeadline` passes a
    // dispatch_time_t with the top bit (0x8000_0000_0000_0000) set as a
    // clock/flags marker on top of an absolute monotonic deadline in ns
    // (e.g. 0x802eb599a2b78bae).  Treat it as a plain monotonic timestamp by
    // stripping the flag; otherwise the delay is ~2^63 ns and timers never
    // fire (this is what made Task.sleep hang).
    let when = when & 0x7FFF_FFFF_FFFF_FFFF;
    let delay = if when == 0x7FFF_FFFF_FFFF_FFFF { u64::MAX / 2 } else { when.saturating_sub(dw_mono_ns()) };
    let fire_at = std::time::Instant::now() + std::time::Duration::from_nanos(delay.min(u64::MAX / 4));
    if dw_is_global_like(q) { dw_enqueue(fire_at, f, ctx); return; }
    // Non-global queue: a detached thread sleeps then posts to the queue.
    struct Timed { q: *mut u8, at: std::time::Instant, f: DispFn, ctx: *mut u8 }
    unsafe impl Send for Timed {}
    extern "C" fn timed_tramp(p: *mut c_void) -> *mut c_void {
        let t = unsafe { Box::from_raw(p as *mut Timed) };
        let now = std::time::Instant::now();
        if t.at > now { std::thread::sleep(t.at - now); }
        unsafe { _dispatch_async_f(t.q, t.ctx, Some(t.f)); }
        core::ptr::null_mut()
    }
    let b = Box::into_raw(Box::new(Timed { q, at: fire_at, f, ctx }));
    dw_spawn(timed_tramp, b as *mut c_void);
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_time(when: u64, delta: i64) -> u64 {
    let base = if when == 0 { dw_mono_ns() } else { when };
    if delta >= 0 { base.saturating_add(delta as u64) } else { base.saturating_sub(delta.unsigned_abs()) }
}
// libswift_Concurrency requests the global queue with flags = 4
// (DISPATCH_QUEUE_OVERCOMMIT | ...) and expects a real concurrent queue it can
// run jobs on from any thread; our Swift `Dispatch` calls with flags = 0 and
// wants the cooperative pump queue.  Return a real concurrent DwCQueue for
// flags != 0 so async/await tasks run on worker threads.
static mut DISPATCH_GLOBAL_REAL: *mut u8 = core::ptr::null_mut();
#[no_mangle] pub unsafe extern "C" fn _dispatch_get_global_queue(_priority: i64, flags: usize) -> *mut u8 {
    if flags == 4 || flags == 2 {
        if DISPATCH_GLOBAL_REAL.is_null() {
            let q = Box::new(DwCQueue {
                serial: false,
                items: Mutex::new(Vec::new()),
                cond: std::sync::Condvar::new(),
                started: std::sync::atomic::AtomicBool::new(false),
            });
            DISPATCH_GLOBAL_REAL = Box::into_raw(q) as *mut u8;
        }
        return DISPATCH_GLOBAL_REAL;
    }
    return &raw mut DISPATCH_MAIN_Q as *mut u8;
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_main() {
    // `dispatch_main()` never returns on Darwin: the Swift runtime's async-main
    // drain path (`_swift_dispatchMain`) has no `ret` after calling it.  Pump
    // the cooperative queue forever; the process terminates via `_exit` from
    // the runtime once the top-level task and its children finish.
    loop {
        dw_dispatch_pump();
        usleep(500);
    }
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_activate(_o: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn _dispatch_release(_o: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn _dispatch_assert_queue_v2(_q: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn _dispatch_walltime(_when: *mut u8, _delta: i64) -> u64 { return dw_wall_ns(); }
#[export_name = "_dispatch_assert_queue$V2"]
pub unsafe extern "C" fn _dispatch_assert_queue_v2_b(_q: *mut u8) {}

// ---- dispatch_source (timer) ------------------------------------------
struct DwSource {
    q: *mut u8,
    handler: Option<DispFn>,
    start: u64,       // monotonic ns
    interval: u64,    // ns; 0 = one-shot
    cancelled: std::sync::atomic::AtomicBool,
    context: *mut u8,
}
unsafe impl Send for DwSource {}
unsafe impl Sync for DwSource {}

extern "C" fn dw_source_timer_thread(p: *mut c_void) -> *mut c_void {
    let s = unsafe { &*(p as *const DwSource) };
    let mut next = s.start;
    loop {
        let now = unsafe { dw_mono_ns() };
        if s.cancelled.load(Ordering::SeqCst) { break; }
        if next > now { std::thread::sleep(std::time::Duration::from_nanos((next - now).min(1_000_000_000))); continue; }
        if let Some(h) = s.handler { unsafe { _dispatch_async_f(s.q, s.context, Some(h)); } }
        if s.interval == 0 { break; }
        next = next.saturating_add(s.interval);
    }
    core::ptr::null_mut()
}

#[no_mangle] pub unsafe extern "C" fn _dispatch_source_create(_ty: *mut u8, _h: usize, _mask: usize, q: *mut u8) -> *mut u8 {
    let s = Box::new(DwSource {
        q,
        handler: None,
        start: 0,
        interval: 0,
        cancelled: std::sync::atomic::AtomicBool::new(false),
        context: core::ptr::null_mut(),
    });
    Box::into_raw(s) as *mut u8
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_source_set_event_handler_f(s: *mut u8, h: Option<DispFn>) {
    if s.is_null() { return; }
    (*(s as *mut DwSource)).handler = h;
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_source_set_timer(s: *mut u8, start: u64, interval: u64, _leeway: u64) {
    if s.is_null() { return; }
    let src = &mut *(s as *mut DwSource);
    src.start = start;
    src.interval = interval;
    dw_spawn(dw_source_timer_thread, s as *mut c_void);
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_source_cancel(s: *mut u8) {
    if s.is_null() { return; }
    (*(s as *mut DwSource)).cancelled.store(true, Ordering::SeqCst);
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_set_context(o: *mut u8, ctx: *mut u8) {
    if o.is_null() { return; }
    let _ = ctx;
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_source_set_timer_context(s: *mut u8, ctx: *mut u8) {
    if s.is_null() { return; }
    (*(s as *mut DwSource)).context = ctx;
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_source_set_event_handler_context(s: *mut u8, ctx: *mut u8) {
    if s.is_null() { return; }
    (*(s as *mut DwSource)).context = ctx;
}

// ---- cooperative dispatch queue + monotonic/wall clock (swift/Dispatch) ----
// A single-threaded, deterministic scheduler shared by the host backend and
// the easyos guest: enqueued work items run in deadline order when the main
// thread pumps the queue (from semaphore waits, sleeps, RunLoop runs and
// Combine timers). This avoids relying on background pthreads/futex timeouts
// inside the easyos guest while keeping real wall-clock delays.
type DwDispFn = extern "C" fn(*mut u8);

struct DwQueueItem {
    at: std::time::Instant,
    seq: u64,
    f: DwDispFn,
    ctx: *mut u8,
}
unsafe impl Send for DwQueueItem {}

static DW_Q_MTX: Mutex<Vec<DwQueueItem>> = Mutex::new(Vec::new());
static DW_Q_SEQ: AtomicU64 = AtomicU64::new(0);

fn dw_queue_due(now: std::time::Instant) -> Option<DwQueueItem> {
    let mut q = DW_Q_MTX.lock().unwrap();
    let mut best: Option<usize> = None;
    for (i, it) in q.iter().enumerate() {
        if it.at <= now {
            best = match best {
                None => Some(i),
                Some(b) => {
                    if it.at < q[b].at || (it.at == q[b].at && it.seq < q[b].seq) { Some(i) } else { Some(b) }
                }
            };
        }
    }
    best.map(|i| q.remove(i))
}

fn dw_queue_next_due() -> Option<std::time::Instant> {
    let q = DW_Q_MTX.lock().unwrap();
    q.iter().map(|i| i.at).min()
}

/// Run all currently-due work items; returns how many ran.
#[no_mangle] pub unsafe extern "C" fn dw_dispatch_pump() -> u64 {
    let mut n = 0u64;
    loop {
        match dw_queue_due(std::time::Instant::now()) {
            Some(it) => { (it.f)(it.ctx); n += 1; }
            None => break,
        }
    }
    n
}

/// Milliseconds until the next queued item is due (-1 if the queue is empty).
#[no_mangle] pub unsafe extern "C" fn dw_dispatch_next_ms() -> i64 {
    match dw_queue_next_due() {
        Some(t) => {
            let now = std::time::Instant::now();
            if t <= now { 0 } else { t.duration_since(now).as_millis().min(i64::MAX as u128) as i64 }
        }
        None => -1,
    }
}

fn dw_enqueue(at: std::time::Instant, f: DwDispFn, ctx: *mut u8) {
    let mut q = DW_Q_MTX.lock().unwrap();
    let seq = DW_Q_SEQ.fetch_add(1, Ordering::Relaxed);
    q.push(DwQueueItem { at, seq, f, ctx });
}

/// Enqueue `f(ctx)` to run at the next pump.
#[no_mangle] pub unsafe extern "C" fn dw_dispatch_async(f: DwDispFn, ctx: *mut u8) {
    dw_enqueue(std::time::Instant::now(), f, ctx);
}

/// Enqueue `f(ctx)` to run no earlier than `delay_ns` nanoseconds from now.
#[no_mangle] pub unsafe extern "C" fn dw_dispatch_after(delay_ns: u64, f: DwDispFn, ctx: *mut u8) {
    let at = std::time::Instant::now() + std::time::Duration::from_nanos(delay_ns);
    dw_enqueue(at, f, ctx);
}

/// Monotonic clock in nanoseconds (for DispatchTime).
#[no_mangle] pub unsafe extern "C" fn dw_mono_ns() -> u64 {
    let mut ts = [0i64; 2];
    if clock_gettime(1, ts.as_mut_ptr() as *mut c_void) != 0 { return 0; }
    (ts[0] as u64).wrapping_mul(1_000_000_000).wrapping_add(ts[1] as u64)
}

/// Wall clock in nanoseconds since the Unix epoch (for DispatchWallTime).
#[no_mangle] pub unsafe extern "C" fn dw_wall_ns() -> u64 {
    let mut ts = [0i64; 2];
    if clock_gettime(0, ts.as_mut_ptr() as *mut c_void) != 0 { return 0; }
    (ts[0] as u64).wrapping_mul(1_000_000_000).wrapping_add(ts[1] as u64)
}

/// Sleep for `ns` nanoseconds, pumping due dispatch work while sleeping.
#[no_mangle] pub unsafe extern "C" fn dw_sleep_ns(ns: u64) {
    let deadline = std::time::Instant::now() + std::time::Duration::from_nanos(ns);
    loop {
        dw_dispatch_pump();
        let now = std::time::Instant::now();
        if now >= deadline { break; }
        let remain = deadline - now;
        let slice = remain.as_micros().min(500) as u32;
        if slice == 0 { break; }
        usleep(slice.max(1));
    }
    dw_dispatch_pump();
}

/// Darwin `usleep` (standard libSystem): sleeps and pumps due dispatch work.
/// This is what lets a client that only uses standard POSIX/libdispatch ABI
/// (no dw_* symbols) drive the cooperative queue on the easyos guest.
#[no_mangle] pub unsafe extern "C" fn _usleep(usec: u32) -> i32 {
    if usec == 0 { dw_dispatch_pump(); return 0; }
    let deadline = std::time::Instant::now() + std::time::Duration::from_micros(usec as u64);
    loop {
        dw_dispatch_pump();
        let now = std::time::Instant::now();
        if now >= deadline { break; }
        let remain = deadline - now;
        let slice = remain.as_micros().min(500) as u32;
        if slice == 0 { break; }
        usleep(slice.max(1));
    }
    dw_dispatch_pump();
    0
}

/// Darwin `clock_gettime_nsec_np(clock_id)` -> nanoseconds.
/// Darwin ids: 0 realtime, 4 monotonic_raw, 6 monotonic, 8 uptime_raw,
/// 9 uptime_raw_approx, 12 process cputime, 16 thread cputime.
#[no_mangle] pub unsafe extern "C" fn _clock_gettime_nsec_np(clk: u32) -> u64 {
    let linux_clk: i32 = match clk {
        0 => 0,
        4 => 4,
        6 | 8 | 9 => 1,
        12 => 2,
        16 => 3,
        _ => 1,
    };
    let mut ts = [0i64; 2];
    if clock_gettime(linux_clk, ts.as_mut_ptr() as *mut c_void) != 0 { return 0; }
    (ts[0] as u64).wrapping_mul(1_000_000_000).wrapping_add(ts[1] as u64)
}

/// Standard libdispatch semaphore ABI (dispatch_semaphore_create/signal/wait),
/// backed by the same cooperative pumping primitive as dw_sem_*.
#[no_mangle] pub unsafe extern "C" fn _dispatch_semaphore_create(value: i64) -> *mut c_void {
    Box::into_raw(Box::new(DwSem { count: Mutex::new(value) })) as *mut c_void
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_semaphore_signal(p: *mut c_void) -> i64 {
    dw_sem_signal(p)
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_semaphore_wait(p: *mut c_void, timeout: u64) -> i64 {
    if timeout == u64::MAX { return if dw_sem_wait(p, -1) != 0 { 0 } else { 1 }; }
    let now = dw_mono_ns();
    let ns: i64 = if timeout > now { (timeout - now).min(i64::MAX as u64) as i64 } else { 0 };
    if dw_sem_wait(p, ns) != 0 { 0 } else { 1 }
}

// ---- synchronization primitives (swift/Dispatch + Combine schedulers) ----
// Single-threaded cooperative model: locks are always immediately acquired,
// and semaphore waits pump the dispatch queue while polling for a signal.
pub struct DwSem {
    count: Mutex<i64>,
}
pub struct DwMutex {
    m: Mutex<()>,
}

#[no_mangle] pub unsafe extern "C" fn dw_mutex_new() -> *mut c_void {
    Box::into_raw(Box::new(DwMutex { m: Mutex::new(()) })) as *mut c_void
}
#[no_mangle] pub unsafe extern "C" fn dw_mutex_free(p: *mut c_void) {
    if !p.is_null() { drop(Box::from_raw(p as *mut DwMutex)); }
}
#[no_mangle] pub unsafe extern "C" fn dw_mutex_lock(p: *mut c_void) -> *mut c_void {
    if p.is_null() { return core::ptr::null_mut(); }
    p
}
#[no_mangle] pub unsafe extern "C" fn dw_mutex_unlock(_p: *mut c_void, _guard: *mut c_void) {}

pub struct DwRecMutex {
    owner: Mutex<usize>,
}
#[no_mangle] pub unsafe extern "C" fn dw_rec_mutex_new() -> *mut c_void {
    Box::into_raw(Box::new(DwRecMutex { owner: Mutex::new(0) })) as *mut c_void
}
#[no_mangle] pub unsafe extern "C" fn dw_rec_mutex_free(p: *mut c_void) {
    if !p.is_null() { drop(Box::from_raw(p as *mut DwRecMutex)); }
}
#[no_mangle] pub unsafe extern "C" fn dw_rec_mutex_lock(_p: *mut c_void) {}
#[no_mangle] pub unsafe extern "C" fn dw_rec_mutex_trylock(_p: *mut c_void) -> i32 { 1 }
#[no_mangle] pub unsafe extern "C" fn dw_rec_mutex_unlock(_p: *mut c_void) {}

#[no_mangle] pub unsafe extern "C" fn dw_sem_new(initial: i64) -> *mut c_void {
    Box::into_raw(Box::new(DwSem { count: Mutex::new(initial) })) as *mut c_void
}
#[no_mangle] pub unsafe extern "C" fn dw_sem_free(p: *mut c_void) {
    if !p.is_null() { drop(Box::from_raw(p as *mut DwSem)); }
}
#[no_mangle] pub unsafe extern "C" fn dw_sem_signal(p: *mut c_void) -> i64 {
    if p.is_null() { return 0; }
    let s = &*(p as *const DwSem);
    let mut v = s.count.lock().unwrap();
    *v += 1;
    *v
}
/// Wait for a signal. timeout_ns < 0 waits forever. Returns 1 when acquired,
/// 0 on timeout. Pumps due dispatch work while waiting.
#[no_mangle] pub unsafe extern "C" fn dw_sem_wait(p: *mut c_void, timeout_ns: i64) -> i32 {
    if p.is_null() { return 0; }
    let s = &*(p as *const DwSem);
    let deadline = if timeout_ns < 0 { None } else { Some(std::time::Instant::now() + std::time::Duration::from_nanos(timeout_ns as u64)) };
    loop {
        dw_dispatch_pump();
        {
            let mut v = s.count.lock().unwrap();
            if *v > 0 { *v -= 1; return 1; }
        }
        if let Some(d) = deadline {
            if std::time::Instant::now() >= d { return 0; }
        }
        let slice = match dw_queue_next_due() {
            Some(t) => {
                let now = std::time::Instant::now();
                if t <= now { 0 } else { t.duration_since(now).as_micros().min(500) as u32 }
            }
            None => 500,
        };
        if slice == 0 { continue; }
        usleep(slice.max(1));
    }
}
#[no_mangle] pub unsafe extern "C" fn dw_is_worker_thread() -> i32 { 0 }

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
static ATEXIT: std::sync::Mutex<Vec<(usize, usize)>> = std::sync::Mutex::new(Vec::new());
#[no_mangle] pub unsafe extern "C" fn ___cxa_atexit(f: usize, a: *mut u8, _d: *mut u8) -> i32 {
    ATEXIT.lock().unwrap().push((f, a as usize));
    0
}
#[no_mangle] pub extern "C" fn dw_run_atexit() {
    loop {
        let item = ATEXIT.lock().unwrap().pop();
        match item {
            Some((f, a)) if f != 0 => unsafe {
                let cb: extern "C" fn(*mut u8) = core::mem::transmute(f);
                cb(a as *mut u8);
            },
            _ => break,
        }
    }
}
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
/// libswift_Concurrency calls this with a bool and branches on the return
/// (`testb %al,%al`): nonzero selects `_dispatch_get_global_queue(priority, 4)`.
/// Return 1 so the global executor uses our real concurrent queue.
#[no_mangle] pub unsafe extern "C" fn _concurrencyEnableCooperativeQueues(_e: u8) -> i32 { 1 }
#[no_mangle] pub unsafe extern "C" fn _concurrencyEnableTaskSlabAllocator(_e: u8) {}
#[no_mangle] pub unsafe extern "C" fn _concurrencyIsCurrentExecutorLegacyModeOverride() -> i32 { 0 }
#[no_mangle] pub unsafe extern "C" fn _concurrencyValidateUncheckedContinuations() {}

#[no_mangle] pub unsafe extern "C" fn _voucher_adopt(_v: *mut u8) -> *mut u8 { core::ptr::null_mut() }
#[no_mangle] pub unsafe extern "C" fn _voucher_copy(_v: *mut u8) -> *mut u8 { core::ptr::null_mut() }

pub fn symbol_table() -> Vec<(&'static str, usize)> {
    vec![
        ("_dispatch_async_f", _dispatch_async_f as *const () as usize),
        ("_dispatch_async", _dispatch_async as *const () as usize),
        ("_dispatch_sync", _dispatch_sync as *const () as usize),
        ("_dispatch_after", _dispatch_after as *const () as usize),
        ("_dispatch_source_set_event_handler", _dispatch_source_set_event_handler as *const () as usize),
        ("_dispatch_source_set_cancel_handler", _dispatch_source_set_cancel_handler as *const () as usize),
        ("_dispatch_queue_attr_make_with_qos_class", _dispatch_queue_attr_make_with_qos_class as *const () as usize),
        ("_dispatch_queue_attr_make_with_autorelease_frequency", _dispatch_queue_attr_make_with_autorelease_frequency as *const () as usize),
        ("_dispatch_resume", _dispatch_resume as *const () as usize),
        ("_dispatch_suspend", _dispatch_suspend as *const () as usize),
        ("_dispatch_group_enter", _dispatch_group_enter as *const () as usize),
        ("_dispatch_group_leave", _dispatch_group_leave as *const () as usize),
        ("_dispatch_group_async", _dispatch_group_async as *const () as usize),
        ("_dispatch_group_notify", _dispatch_group_notify as *const () as usize),
        ("_dispatch_block_create", _dispatch_block_create as *const () as usize),
        ("_dispatch_block_cancel", _dispatch_block_cancel as *const () as usize),
        ("_dispatch_sync_f", _dispatch_sync_f as *const () as usize),
        ("_dispatch_after_f", _dispatch_after_f as *const () as usize),
        ("_dispatch_time", _dispatch_time as *const () as usize),
        ("_dispatch_semaphore_create", _dispatch_semaphore_create as *const () as usize),
        ("_dispatch_semaphore_signal", _dispatch_semaphore_signal as *const () as usize),
        ("_dispatch_semaphore_wait", _dispatch_semaphore_wait as *const () as usize),
        ("_clock_gettime_nsec_np", _clock_gettime_nsec_np as *const () as usize),
        ("_usleep", _usleep as *const () as usize),
        ("_dispatch_get_global_queue", _dispatch_get_global_queue as *const () as usize),
        ("_dispatch_main", _dispatch_main as *const () as usize),
        ("_dispatch_activate", _dispatch_activate as *const () as usize),
        ("_dispatch_release", _dispatch_release as *const () as usize),
        ("_dispatch_retain", _dispatch_retain as *const () as usize),
        ("_dispatch_set_context", _dispatch_set_context as *const () as usize),
        ("_dispatch_source_create", _dispatch_source_create as *const () as usize),
        ("_dispatch_source_set_event_handler_f", _dispatch_source_set_event_handler_f as *const () as usize),
        ("_dispatch_source_set_timer", _dispatch_source_set_timer as *const () as usize),
        ("_dispatch_assert_queue$V2", _dispatch_assert_queue_v2 as *const () as usize),
        ("_dispatch_walltime", _dispatch_walltime as *const () as usize),
        ("_dispatch_queue_create", _dispatch_queue_create as *const () as usize),
        ("__dispatch_main_q", &raw mut DISPATCH_MAIN_Q as *const () as usize),
        ("__dispatch_source_type_timer", &raw mut DISPATCH_TIMER_TYPE as *const () as usize),
        ("__dispatch_queue_attr_concurrent", &raw mut DISPATCH_QUEUE_ATTR_CONCURRENT as *const () as usize),
        ("_dispatch_source_cancel", _dispatch_source_cancel as *const () as usize),
        ("_dispatch_set_context", _dispatch_set_context as *const () as usize),
        ("_dispatch_source_set_timer_context", _dispatch_source_set_timer_context as *const () as usize),
        ("_dispatch_source_set_event_handler_context", _dispatch_source_set_event_handler_context as *const () as usize),
        ("_pthread_main_np", _pthread_main_np as *const () as usize),
        ("_voucher_adopt", _voucher_adopt as *const () as usize),
        ("_voucher_copy", _voucher_copy as *const () as usize),
        ("_nanosleep", _nanosleep as *const () as usize),
        ("_clock_getres", _clock_getres as *const () as usize),
        ("_memset_s", _memset_s as *const () as usize),
        ("_strncpy", _strncpy as *const () as usize),
        ("___cxa_atexit", ___cxa_atexit as *const () as usize),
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
        ("_dw_dispatch_async", dw_dispatch_async as *const () as usize),
        ("_dw_dispatch_after", dw_dispatch_after as *const () as usize),
        ("_dw_dispatch_pump", dw_dispatch_pump as *const () as usize),
        ("_dw_dispatch_next_ms", dw_dispatch_next_ms as *const () as usize),
        ("_dw_mono_ns", dw_mono_ns as *const () as usize),
        ("_dw_wall_ns", dw_wall_ns as *const () as usize),
        ("_dw_sleep_ns", dw_sleep_ns as *const () as usize),
        ("_dw_mutex_new", dw_mutex_new as *const () as usize),
        ("_dw_mutex_free", dw_mutex_free as *const () as usize),
        ("_dw_mutex_lock", dw_mutex_lock as *const () as usize),
        ("_dw_mutex_unlock", dw_mutex_unlock as *const () as usize),
        ("_dw_rec_mutex_new", dw_rec_mutex_new as *const () as usize),
        ("_dw_rec_mutex_free", dw_rec_mutex_free as *const () as usize),
        ("_dw_rec_mutex_lock", dw_rec_mutex_lock as *const () as usize),
        ("_dw_rec_mutex_trylock", dw_rec_mutex_trylock as *const () as usize),
        ("_dw_rec_mutex_unlock", dw_rec_mutex_unlock as *const () as usize),
        ("_dw_sem_new", dw_sem_new as *const () as usize),
        ("_dw_sem_free", dw_sem_free as *const () as usize),
        ("_dw_sem_signal", dw_sem_signal as *const () as usize),
        ("_dw_sem_wait", dw_sem_wait as *const () as usize),
        ("_dw_is_worker_thread", dw_is_worker_thread as *const () as usize),
    ]
}

// ---- block-taking libdispatch entry points (dispatch_async(q, ^{...})) ----
// A block's invoke pointer sits at +16 (BlockHeader: isa, flags, reserved,
// invoke, descriptor).
#[inline] unsafe fn dw_block_invoke(block: *mut u8) -> Option<extern "C" fn(*mut u8)> {
    if block.is_null() { return None; }
    let inv = *(block.add(16) as *const usize);
    if inv == 0 { return None; }
    Some(core::mem::transmute(inv))
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_async(q: *mut u8, block: *mut u8) {
    if let Some(f) = dw_block_invoke(block) { _dispatch_async_f(q, block, Some(f)); }
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_sync(q: *mut u8, block: *mut u8) {
    let _ = q;
    if let Some(f) = dw_block_invoke(block) { f(block); }
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_after(when: u64, q: *mut u8, block: *mut u8) {
    if let Some(f) = dw_block_invoke(block) { _dispatch_after_f(when, q, block, Some(f)); }
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_source_set_event_handler(s: *mut u8, block: *mut u8) {
    if let Some(f) = dw_block_invoke(block) { _dispatch_source_set_event_handler_f(s, Some(f)); _dispatch_source_set_event_handler_context(s, block); }
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_source_set_cancel_handler(s: *mut u8, block: *mut u8) {
    if let Some(f) = dw_block_invoke(block) { _dispatch_source_set_event_handler_f(s, Some(f)); }
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_queue_attr_make_with_qos_class(_attr: *mut u8, _qos: i32, _rel: i32) -> *mut u8 {
    core::ptr::null_mut()
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_queue_attr_make_with_autorelease_frequency(_attr: *mut u8, _f: u64) -> *mut u8 {
    core::ptr::null_mut()
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_resume(_q: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn _dispatch_suspend(_q: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn _dispatch_group_enter(_g: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn _dispatch_group_leave(_g: *mut u8) {}
#[no_mangle] pub unsafe extern "C" fn _dispatch_group_async(_g: *mut u8, q: *mut u8, block: *mut u8) {
    _dispatch_async(q, block);
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_group_notify(_g: *mut u8, q: *mut u8, block: *mut u8) {
    _dispatch_async(q, block);
}
#[no_mangle] pub unsafe extern "C" fn _dispatch_block_create(_flags: u64, _block: *mut u8) -> *mut u8 { core::ptr::null_mut() }
#[no_mangle] pub unsafe extern "C" fn _dispatch_block_cancel(_b: *mut u8) {}

#[no_mangle] pub unsafe extern "C" fn _dispatch_retain(o: *mut u8) -> *mut u8 { o }
