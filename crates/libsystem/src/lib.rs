//! libsystem — minimal Darwin libc ABI for the base-linux backend.
//!
//! Every symbol here is exported with the Mach-O C name (leading underscore
//! stripped; the loader's resolver adds/tries the underscore). Phase 0 only
//! carries what a `-parse-stdlib` Swift Mach-O needs to prove the pipeline:
//! write/exit/mmap/mprotect/malloc/free/mem*/str* and the test hook
//! `dw_print_hello`.

#![allow(non_snake_case)]

mod varargs;
mod libc_extra;
mod libc_extra2;
mod fb_shims;
mod input_shims;
mod concurrency_shims;
mod pthread_shim;
pub mod dl_shim;
pub mod text_shims;
pub mod ft_shims;
pub mod winsrv;
pub mod net_shims;
mod watch_shims;
mod vulkan_shims;
mod tlv;
mod mach_ports;
mod cxx_shims;
pub mod fs_session;
pub mod fs_shims;
pub mod tmp_redirect;
pub use libc_extra::{init_args, dw_register_image, dw_init_gs_base, dw_unixthread_entry};
pub fn argc() -> i32 { libc_extra::argc() }
pub fn argv_ptr() -> *mut *mut u8 { libc_extra::argv_ptr() }
pub fn environ_ptr() -> *mut *mut u8 { libc_extra::environ_ptr() }
pub use libc_extra::{init_guest_args, guest_argc, guest_argv_ptr};
pub use tlv::dw_tlv_register;
pub use concurrency_shims::dw_run_atexit;
pub use tlv::run_tlv_dtors as dw_run_tlv_dtors;

use core::ffi::c_void;

// (libc primitives go through darwulator_hostsys::host())

// ---- Darwin libc exports (underscore names are matched by the loader) ----

#[no_mangle] pub extern "C" fn _write(fd: i32, buf: *const u8, len: usize) -> isize {
    if buf.is_null() || len == 0 { return 0; }
    darwulator_hostsys::host().file_write(fd, unsafe { core::slice::from_raw_parts(buf, len) })
}
#[no_mangle] pub extern "C" fn _exit(code: i32) -> ! {
    unsafe {
        // exit_group(2) == 231 on x86_64; never returns.
        *(code as *const i32).wrapping_add(0); // keep argument live
        darwulator_hostsys::host().raw_syscall(231, code as i64, 0, 0, 0, 0, 0);
        loop { core::hint::spin_loop(); }
    }
}
/// Darwin `mmap(2)`: translate Darwin MAP_* flags to Linux ones.  Notably
/// MAP_ANON is 0x1000 on Darwin but 0x20 on Linux, and MAP_FIXED differs too;
/// without this Rust's stack-guard allocation (MAP_PRIVATE|MAP_ANON|MAP_FIXED)
/// fails with EBADF.
#[no_mangle] pub extern "C" fn _mmap(addr: *mut c_void, len: usize, prot: i32, flags: i32, fd: i32, off: i64) -> *mut c_void {
    let mut lflags = 0i32;
    if flags & 0x0001 != 0 { lflags |= 0x01; }      // MAP_SHARED
    if flags & 0x0002 != 0 { lflags |= 0x02; }      // MAP_PRIVATE
    if flags & 0x0010 != 0 { lflags |= 0x10; }      // MAP_FIXED
    if flags & 0x0040 != 0 { lflags |= 0x4000; }    // MAP_NORESERVE
    if flags & 0x1000 != 0 { lflags |= 0x20; }      // MAP_ANON
    if flags & 0x8000 != 0 { lflags |= 0x40; }      // MAP_32BIT
    let r = darwulator_hostsys::host().mem_map(addr as usize, len, prot, lflags, fd, off);
    if r == usize::MAX { (-1isize) as *mut c_void } else { r as *mut c_void }
}
#[no_mangle] pub extern "C" fn _mprotect(addr: *mut c_void, len: usize, prot: i32) -> i32 {
    darwulator_hostsys::host().mem_protect(addr as usize, len, prot)
}
// NOTE: heap allocation stays on the host allocator (malloc/free) — it is not
// a syscall and the same glibc heap backs Rust's std in this process.
#[no_mangle] pub extern "C" fn _malloc(size: usize) -> *mut c_void { darwulator_hostsys::host().heap_alloc(size) as *mut c_void }
#[no_mangle] pub extern "C" fn _free(p: *mut c_void) { darwulator_hostsys::host().heap_free(p as *mut u8) }
#[no_mangle] pub extern "C" fn _calloc(n: usize, size: usize) -> *mut c_void { darwulator_hostsys::host().heap_alloc_zeroed(n, size) as *mut c_void }
#[no_mangle] pub extern "C" fn _realloc(p: *mut c_void, size: usize) -> *mut c_void { darwulator_hostsys::host().heap_realloc(p as *mut u8, size) as *mut c_void }
#[no_mangle] pub extern "C" fn _memcpy(dst: *mut c_void, src: *const c_void, n: usize) -> *mut c_void { darwulator_hostsys::host().mem_copy(dst as *mut u8, src as *const u8, n) as *mut c_void }
#[no_mangle] pub extern "C" fn _memmove(dst: *mut c_void, src: *const c_void, n: usize) -> *mut c_void { darwulator_hostsys::host().mem_move(dst as *mut u8, src as *const u8, n) as *mut c_void }
#[no_mangle] pub extern "C" fn _memset(dst: *mut c_void, c: i32, n: usize) -> *mut c_void { darwulator_hostsys::host().mem_set(dst as *mut u8, c, n) as *mut c_void }
#[no_mangle] pub extern "C" fn _memcmp(a: *const c_void, b: *const c_void, n: usize) -> i32 { darwulator_hostsys::host().mem_compare(a as *const u8, b as *const u8, n) }
#[no_mangle] pub extern "C" fn _strlen(s: *const u8) -> usize { darwulator_hostsys::host().cstr_len(s) }
#[no_mangle] pub extern "C" fn _abort() -> ! { darwulator_hostsys::host().proc_abort() }
#[no_mangle] pub extern "C" fn _getpid() -> i32 { darwulator_hostsys::host().proc_id() }
#[no_mangle] pub extern "C" fn _clock_gettime(clk: i32, ts: *mut c_void) -> i32 {
    let ns = darwulator_hostsys::host().clock_now_ns(clk);
    if ns == 0 { return -1; }
    unsafe { *(ts as *mut i64) = (ns / 1_000_000_000) as i64; *((ts as *mut i64).add(1)) = (ns % 1_000_000_000) as i64; }
    0
}
#[no_mangle] pub extern "C" fn _sched_yield() -> i32 { darwulator_hostsys::host().thread_yield(); 0 }
#[no_mangle] pub extern "C" fn _syscall(num: i64, a0: i64, a1: i64, a2: i64, a3: i64, a4: i64, a5: i64) -> i64 {
    darwulator_hostsys::host().raw_syscall(num, a0, a1, a2, a3, a4, a5)
}

/// Phase 0 test hook: the Swift hello Mach-O imports this symbol.
#[no_mangle] pub extern "C" fn dw_print_hello() {
    let msg = b"hello darwin from swift mach-o\n";
    darwulator_hostsys::host().file_write(1, msg);
}

/// Print an integer for Phase 0 tests.
#[no_mangle] pub extern "C" fn dw_report(v: i32) {
    let mut buf = [0u8; 32];
    let n = fmt_i32(v, &mut buf);
    darwulator_hostsys::host().file_write(1, &buf[..n]);
}

fn fmt_i32(v: i32, out: &mut [u8]) -> usize {
    let mut tmp = [0u8; 12];
    let mut n = 0usize;
    let neg = v < 0;
    let mut x = if neg { (-(v as i64)) as u64 } else { v as u64 };
    if x == 0 { tmp[0] = b'0'; n = 1; } else {
        while x > 0 { tmp[n] = b'0' + (x % 10) as u8; x /= 10; n += 1; }
    }
    let mut o = 0usize;
    out[o] = b'd'; o += 1; out[o] = b'w'; o += 1; out[o] = b'_'; o += 1;
    out[o] = b'r'; o += 1; out[o] = b'e'; o += 1; out[o] = b'p'; o += 1;
    out[o] = b'o'; o += 1; out[o] = b'r'; o += 1; out[o] = b't'; o += 1;
    out[o] = b'='; o += 1;
    if neg { out[o] = b'-'; o += 1; }
    for i in (0..n).rev() { out[o] = tmp[i]; o += 1; }
    out[o] = b'\n'; o += 1;
    o
}

/// Table of exported Darwin symbols for the loader's resolver.
// Darwin setjmp/longjmp: jmp_buf is 48 bytes; save callee-saved regs + rsp/rip.
core::arch::global_asm!(
    ".text",
    ".globl __setjmp",
    ".globl _setjmp",
    "__setjmp:",
    "_setjmp:",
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
    ".globl __longjmp",
    ".globl _longjmp",
    "__longjmp:",
    "_longjmp:",
    "mov rbx, [rdi + 0]",
    "mov rbp, [rdi + 8]",
    "mov r12, [rdi + 16]",
    "mov r13, [rdi + 24]",
    "mov r14, [rdi + 32]",
    "mov r15, [rdi + 40]",
    "mov rsp, [rdi + 48]",
    "mov rax, [rdi + 56]",
    "mov rcx, rsi",
    "test rcx, rcx",
    "jnz 2f",
    "mov rcx, 1",
    "2:",
    "mov rdx, rcx",
    "xor eax, eax",
    "mov eax, ecx",
    "jmp [rdi + 56]",
);

extern "C" {
    fn __setjmp(buf: *mut u8) -> i32;
    fn __longjmp(buf: *mut u8, val: i32) -> !;
}
fn dw_setjmp_addr() {}
fn dw_longjmp_addr() {}
#[no_mangle] pub unsafe extern "C" fn _dw_setjmp_wrap(buf: *mut u8) -> i32 { __setjmp(buf) }
#[no_mangle] pub unsafe extern "C" fn _dw_longjmp_wrap(buf: *mut u8, val: i32) -> ! { __longjmp(buf, val) }

pub fn symbol_table() -> Vec<(&'static str, usize)> {
    let mut t: Vec<(&'static str, usize)> = vec![
        ("_write", _write as *const () as usize),
        ("_exit", _exit as *const () as usize),
        ("_mmap", _mmap as *const () as usize),
        ("_mprotect", _mprotect as *const () as usize),
        ("_malloc", _malloc as *const () as usize),
        ("_free", _free as *const () as usize),
        ("_calloc", _calloc as *const () as usize),
        ("_realloc", _realloc as *const () as usize),
        ("_memcpy", _memcpy as *const () as usize),
        ("_memmove", _memmove as *const () as usize),
        ("_memset", _memset as *const () as usize),
        ("_memcmp", _memcmp as *const () as usize),
        ("_strlen", _strlen as *const () as usize),
        ("_abort", _abort as *const () as usize),
        ("_getpid", _getpid as *const () as usize),
        ("_clock_gettime", _clock_gettime as *const () as usize),
        ("_sched_yield", _sched_yield as *const () as usize),
        ("_syscall", _syscall as *const () as usize),
        ("__setjmp", _dw_setjmp_wrap as *const () as usize),
        ("_setjmp", _dw_setjmp_wrap as *const () as usize),
        ("__longjmp", _dw_longjmp_wrap as *const () as usize),
        ("_longjmp", _dw_longjmp_wrap as *const () as usize),
        ("dw_print_hello", dw_print_hello as *const () as usize),
        ("_dw_print_hello", dw_print_hello as *const () as usize),
        ("_dw_report", dw_report as *const () as usize),
        ("dw_report", dw_report as *const () as usize),
    ];
    macro_rules! add { ($($name:expr => $sym:expr),* $(,)?) => { $( t.push(($sym, $name as *const () as usize)); )* } }
    add!(
        libc_extra::_fwrite => "_fwrite", libc_extra::_fread => "_fread", libc_extra::_fflush => "_fflush", libc_extra::_flockfile => "_flockfile",
        libc_extra::_funlockfile => "_funlockfile", libc_extra::_fclose => "_fclose", libc_extra::_fseek => "_fseek", libc_extra::_ftell => "_ftell",
        libc_extra::_rewind => "_rewind", libc_extra::_fopen => "_fopen", libc_extra::_fputs => "_fputs", libc_extra::_putc => "_putc",
        libc_extra::_open => "_open", libc_extra::_close => "_close", libc_extra::_read => "_read",
        libc_extra::_memchr => "_memchr", libc_extra::_strcmp => "_strcmp", libc_extra::_strncmp => "_strncmp", libc_extra::_strchr => "_strchr",
        libc_extra::_strrchr => "_strrchr", libc_extra::_strdup => "_strdup", libc_extra::_strtol => "_strtol", libc_extra::_strtoll => "_strtoll",
        libc_extra::_bzero => "___bzero", libc_extra::_getenv => "_getenv", libc_extra::_isatty => "_isatty", libc_extra::_issetugid => "_issetugid",
        libc_extra::_arc4random_buf => "_arc4random_buf", libc_extra::_csops => "_csops", libc_extra::_mach_port_deallocate => "_mach_port_deallocate",
        libc_extra::_mach_thread_self => "_mach_thread_self", libc_extra::_thread_info => "_thread_info", libc_extra::_task_threads => "_task_threads",
        libc_extra::_vm_deallocate => "_vm_deallocate", libc_extra::_thread_resume => "_thread_resume", libc_extra::_thread_suspend => "_thread_suspend",
        libc_extra::_os_unfair_lock_lock => "_os_unfair_lock_lock", libc_extra::_os_unfair_lock_unlock => "_os_unfair_lock_unlock",
        libc_extra::_os_unfair_lock_trylock => "_os_unfair_lock_trylock",
        libc_extra::_os_unfair_lock_assert_owner => "_os_unfair_lock_assert_owner",
        libc_extra::_os_unfair_lock_assert_not_owner => "_os_unfair_lock_assert_not_owner",
        libc_extra::_os_log_create => "_os_log_create", libc_extra::_os_signpost_enabled => "_os_signpost_enabled",
        libc_extra::_os_signpost_id_generate => "_os_signpost_id_generate", libc_extra::_asl_log => "_asl_log", libc_extra::_backtrace => "_backtrace",
        libc_extra::___error => "___error", libc_extra::_sigaction => "_sigaction", libc_extra::_signal => "_signal", libc_extra::_sigaltstack => "_sigaltstack",
        libc_extra::_waitpid => "_waitpid", libc_extra::___stack_chk_fail => "___stack_chk_fail",
        libc_extra::_dladdr => "_dladdr",
        libc_extra::_getsectiondata => "_getsectiondata", libc_extra::_pthread_self => "_pthread_self",
        libc_extra::_access => "_access",
        libc_extra::_pthread_getspecific => "_pthread_getspecific", libc_extra::_pthread_setspecific => "_pthread_setspecific",
        libc_extra::_pthread_key_init_np => "_pthread_key_init_np", libc_extra::_pthread_get_stackaddr_np => "_pthread_get_stackaddr_np",
        libc_extra::_pthread_get_stacksize_np => "_pthread_get_stacksize_np",
        libc_extra::_sin => "_sin", libc_extra::_sinf => "_sinf", libc_extra::_sinl => "_sinl", libc_extra::_cos => "_cos", libc_extra::_cosf => "_cosf", libc_extra::_cosl => "_cosl",
        libc_extra::_exp => "_exp", libc_extra::_expf => "_expf", libc_extra::_expl => "_expl", libc_extra::_exp2 => "_exp2", libc_extra::_exp2f => "_exp2f", libc_extra::_exp2l => "_exp2l",
        libc_extra::_log => "_log", libc_extra::_logf => "_logf", libc_extra::_logl => "_logl", libc_extra::_log2 => "_log2", libc_extra::_log2f => "_log2f", libc_extra::_log2l => "_log2l",
        libc_extra::_pow => "_pow", libc_extra::_powf => "_powf",
        libc_extra::_sqrt => "_sqrt", libc_extra::_sqrtf => "_sqrtf",
        libc_extra::_cbrt => "_cbrt", libc_extra::_cbrtf => "_cbrtf",
        libc_extra::_tan => "_tan", libc_extra::_tanf => "_tanf",
        libc_extra::_rint => "_rint", libc_extra::_rintf => "_rintf",
        libc_extra::_fabs => "_fabs", libc_extra::_fabsf => "_fabsf",
        libc_extra::_floor => "_floor", libc_extra::_floorf => "_floorf",
        libc_extra::_ceil => "_ceil", libc_extra::_ceilf => "_ceilf",

        libc_extra::_log10 => "_log10", libc_extra::_log10f => "_log10f", libc_extra::_log10l => "_log10l", libc_extra::_ceill => "_ceill", libc_extra::_floorl => "_floorl",
        libc_extra::_truncl => "_truncl", libc_extra::_roundl => "_roundl", libc_extra::_nearbyintl => "_nearbyintl", libc_extra::_rintl => "_rintl",
        libc_extra::_fmod => "_fmod",
        libc_extra::_acosf => "_acosf", libc_extra::_asinf => "_asinf", libc_extra::_atanf => "_atanf", libc_extra::_atan2f => "_atan2f",
        libc_extra::_hypotf => "_hypotf", libc_extra::_sinhf => "_sinhf", libc_extra::_coshf => "_coshf",
        libc_extra::_atan => "_atan", libc_extra::_asin => "_asin", libc_extra::_acos => "_acos", libc_extra::_atan2 => "_atan2",
        libc_extra::_round => "_round", libc_extra::_fmodf => "_fmodf", libc_extra::_fmodl => "_fmodl", libc_extra::_remainder => "_remainder",
        libc_extra::_remainderf => "_remainderf", libc_extra::_remainderl => "_remainderl",
        libc_extra::__Block_copy => "__Block_copy", libc_extra::__Block_release => "__Block_release",
        libc_extra::__Block_object_assign => "__Block_object_assign", libc_extra::__Block_object_dispose => "__Block_object_dispose",
        libc_extra::___udivti3 => "___udivti3", libc_extra::___umodti3 => "___umodti3", libc_extra::___divti3 => "___divti3", libc_extra::___modti3 => "___modti3",    );
    t.push(("__tlv_bootstrap", tlv::bootstrap_addr()));
    t.push(("__tlv_atexit", tlv::__tlv_atexit as *const () as usize));
    t.extend(pthread_shim::symbol_table());
    t.extend(dl_shim::symbol_table());
    t.extend(text_shims::symbol_table());
    t.extend(mach_ports::symbol_table());
    // variadic trampolines
    extern "C" { fn dw_fprintf_tramp(); fn dw_snprintf_tramp(); fn dw_asprintf_tramp(); fn dw_sscanf_tramp(); fn dw_printf_tramp(); fn dw_sprintf_tramp(); fn dw_snprintf_chk_tramp(); }
    t.push(("_fprintf", dw_fprintf_tramp as *const () as usize));
    t.push(("_printf", dw_printf_tramp as *const () as usize));
    t.push(("_snprintf", dw_snprintf_tramp as *const () as usize));
    t.push(("_sprintf", dw_sprintf_tramp as *const () as usize));
    t.push(("___snprintf_chk", dw_snprintf_chk_tramp as *const () as usize));
    t.push(("_gettimeofday", libc_extra::_gettimeofday as *const () as usize));
    t.push(("_localtime_r", libc_extra::_localtime_r as *const () as usize));
    t.push(("_gmtime_r", libc_extra::_gmtime_r as *const () as usize));
    t.push(("_mktime", libc_extra::_mktime as *const () as usize));
    t.push(("_strftime", libc_extra::_strftime as *const () as usize));
    t.push(("_strptime", libc_extra::_strptime as *const () as usize));
    t.push(("_difftime", libc_extra::_difftime as *const () as usize));
    t.push(("___fpclassifyd", libc_extra::___fpclassifyd as *const () as usize));
    t.push(("_asprintf", dw_asprintf_tramp as *const () as usize));
    t.push(("_sscanf", dw_sscanf_tramp as *const () as usize));
    // data symbols
    t.push(("___stdoutp", &raw mut libc_extra::__stdoutp as *const () as usize));
    t.push(("___stderrp", &raw mut libc_extra::__stderrp as *const () as usize));
    t.push(("___stdinp", &raw mut libc_extra::__stdinp as *const () as usize));
    t.push(("___progname", &raw mut libc_extra::___progname as *const () as usize));
    t.push(("_environ", &raw mut libc_extra::_environ as *const () as usize));
    t.push(("__NSGetArgc", libc_extra::nsgetargc as *const () as usize));
    t.push(("__NSGetArgv", libc_extra::nsgetargv as *const () as usize));
    t.push(("_mach_task_self_", libc_extra::mach_task_self_var as *const () as usize));
    t.push(("___stack_chk_guard", &raw mut libc_extra::___stack_chk_guard as *const () as usize));
    t.push(("__DefaultRuneLocale", &raw const libc_extra::__DefaultRuneLocale as *const () as usize));
    t.push(("___DefaultRuneLocale", libc_extra::___DefaultRuneLocale.as_ptr() as usize));
    t.push(("__CurrentRuneLocale", &raw const libc_extra::__CurrentRuneLocale as *const () as usize));
    t.push(("___CurrentRuneLocale", &raw const libc_extra::__CurrentRuneLocale as *const () as usize));
    t.push(("_getenv", libc_extra::_getenv as *const () as usize));
    t.push(("_stat$INODE64", libc_extra::_stat_ino64 as *const () as usize));
    t.push(("___NSDictionary0__", &raw const libc_extra::___NSDictionary0__ as *const () as usize));
    t.push(("_NSDeviceRGBColorSpace", &raw const libc_extra::_NSDeviceRGBColorSpace as *const () as usize));
    t.push(("_NSDeviceWhiteColorSpace", &raw const libc_extra::_NSDeviceWhiteColorSpace as *const () as usize));
    t.push(("_NSCalibratedRGBColorSpace", &raw const libc_extra::_NSCalibratedRGBColorSpace as *const () as usize));
    t.push(("___NSArray0__", &raw const libc_extra::___NSArray0__ as *const () as usize));
    t.push(("_malloc_default_zone", libc_extra::_malloc_default_zone as *const () as usize));
    t.push(("_malloc_good_size", libc_extra::_malloc_good_size as *const () as usize));
    t.push(("_malloc_size", libc_extra::_malloc_size as *const () as usize));
    t.push(("_malloc_zone_from_ptr", libc_extra::_malloc_zone_from_ptr as *const () as usize));
    t.push(("_posix_memalign", libc_extra::_posix_memalign as *const () as usize));
    t.push(("_getline", libc_extra::_getline as *const () as usize));
    t.push(("_strtod_l", libc_extra::_strtod_l as *const () as usize));
    t.push(("_strtof_l", libc_extra::_strtof_l as *const () as usize));
    t.push(("_strtold_l", libc_extra::_strtold_l as *const () as usize));
    t.push(("__NSGetMachExecuteHeader", libc_extra::__NSGetMachExecuteHeader as *const () as usize));
    t.push(("__availability_version_check", libc_extra::__availability_version_check as *const () as usize));
    t.push(("__dyld_is_objc_constant", libc_extra::__dyld_is_objc_constant as *const () as usize));
    t.push(("__os_system_version_get_current_version", libc_extra::__os_system_version_get_current_version as *const () as usize));
    t.push(("___truncsfhf2", libc_extra::___truncsfhf2 as *const () as usize));
    t.push(("_os_system_version_get_current_version", &raw const libc_extra::_os_system_version_get_current_version as *const () as usize));
    t.push(("_dispatch_once_f", libc_extra::_dispatch_once_f as *const () as usize));
    t.push(("_dispatch_once", libc_extra::_dispatch_once as *const () as usize));
    t.push(("__os_activity_initiate", libc_extra::__os_activity_initiate as *const () as usize));
    t.push(("__os_activity_initiate_f", libc_extra::__os_activity_initiate_f as *const () as usize));
    t.push(("_os_trace_debug_enabled", libc_extra::_os_trace_debug_enabled as *const () as usize));
    t.push(("__os_trace_with_buffer", libc_extra::__os_trace_with_buffer as *const () as usize));
    t.push(("__os_trace_with_buffer_f", libc_extra::__os_trace_with_buffer_f as *const () as usize));
    t.push(("_os_log_impl", libc_extra::_os_log_impl as *const () as usize));
    t.push(("__os_log_error_impl", libc_extra::__os_log_error_impl as *const () as usize));
    t.push(("__os_log_impl", libc_extra::__os_log_impl as *const () as usize));
    t.push(("__os_log_debug_impl", libc_extra::__os_log_debug_impl as *const () as usize));
    t.push(("__os_log_fault_impl", libc_extra::__os_log_fault_impl as *const () as usize));
    t.push(("_os_log_type_enabled", libc_extra::_os_log_type_enabled as *const () as usize));
    t.push(("_arc4random_uniform", libc_extra::_arc4random_uniform as *const () as usize));
    t.push(("_pthread_atfork", libc_extra::_pthread_atfork as *const () as usize));
    t.push(("_fsctl", libc_extra::_fsctl as *const () as usize));
    t.push(("_getxattr", libc_extra::_getxattr as *const () as usize));
    t.push(("_removexattr", libc_extra::_removexattr as *const () as usize));
    t.push(("_setxattr", libc_extra::_setxattr as *const () as usize));
    t.push(("_listxattr", libc_extra::_listxattr as *const () as usize));
    t.push(("_mkdtemp", libc_extra::_mkdtemp as *const () as usize));
    t.push(("_statfs", libc_extra::_statfs as *const () as usize));
    t.push(("_statfs$INODE64", libc_extra::_statfs_inode64 as *const () as usize));
    t.push(("_fstatfs", libc_extra::_fstatfs as *const () as usize));
    t.push(("_getgrnam", libc_extra::_getgrnam as *const () as usize));
    t.push(("_gethostuuid", libc_extra::_gethostuuid as *const () as usize));
    t.push(("_host_processor_info", libc_extra::_host_processor_info as *const () as usize));
    t.push(("_login_tty", libc_extra::_login_tty as *const () as usize));
    t.push(("_openpty", libc_extra::_openpty as *const () as usize));
    t.push(("_malloc_create_zone", libc_extra::_malloc_create_zone as *const () as usize));
    t.push(("_malloc_set_zone_name", libc_extra::_malloc_set_zone_name as *const () as usize));
    t.push(("_malloc_zone_free", libc_extra::_malloc_zone_free as *const () as usize));
    t.push(("_malloc_zone_malloc", libc_extra::_malloc_zone_malloc as *const () as usize));
    t.push(("_malloc_zone_realloc", libc_extra::_malloc_zone_realloc as *const () as usize));
    t.push(("_random", libc_extra::_random as *const () as usize));
    t.push(("_srandomdev", libc_extra::_srandomdev as *const () as usize));
    t.push(("_strcspn", libc_extra::_strcspn as *const () as usize));
    t.push(("_symlinkat", libc_extra::_symlinkat as *const () as usize));
    t.push(("_setattrlist", libc_extra::_setattrlist as *const () as usize));
    t.push(("_proc_listallpids", libc_extra::_proc_listallpids as *const () as usize));
    t.push(("_proc_pidpath", libc_extra::_proc_pidpath as *const () as usize));

    t.push(("_futimes", libc_extra::_futimes as *const () as usize));
    t.push(("_tcdrain", libc_extra::_tcdrain as *const () as usize));
    t.push(("_tcflush", libc_extra::_tcflush as *const () as usize));
    t.push(("_tcgetpgrp", libc_extra::_tcgetpgrp as *const () as usize));
    t.push(("_fstatfs$INODE64", libc_extra::_fstatfs_inode64 as *const () as usize));
    t.push(("_SMJobSubmit", libc_extra::_SMJobSubmit as *const () as usize));
    t.push(("_SMJobRemove", libc_extra::_SMJobRemove as *const () as usize));
    t.push(("_kSMDomainSystemLaunchd", &raw const libc_extra::_kSMDomainSystemLaunchd as *const () as usize));
    t.push(("_kSMDomainUserLaunchd", &raw const libc_extra::_kSMDomainUserLaunchd as *const () as usize));
    t.push(("___strlcat_chk", libc_extra::___strlcat_chk as *const () as usize));
    t.push(("___strlcpy_chk", libc_extra::___strlcpy_chk as *const () as usize));
    t.push(("___sincos_stret", libc_extra::___sincos_stret as *const () as usize));
    t.push(("___sincosf_stret", libc_extra::___sincosf_stret as *const () as usize));
    t.push(("__swift_FORCE_LOAD_$_swiftAVFoundation", &raw mut libc_extra::FL_swiftAVFoundation as *mut u8 as usize));
    t.push(("__swift_FORCE_LOAD_$_swiftCoreAudio", &raw mut libc_extra::FL_swiftCoreAudio as *mut u8 as usize));
    t.push(("__swift_FORCE_LOAD_$_swiftCoreFoundation", &raw mut libc_extra::FL_swiftCoreFoundation as *mut u8 as usize));
    t.push(("__swift_FORCE_LOAD_$_swiftCoreImage", &raw mut libc_extra::FL_swiftCoreImage as *mut u8 as usize));
    t.push(("__swift_FORCE_LOAD_$_swiftCoreMIDI", &raw mut libc_extra::FL_swiftCoreMIDI as *mut u8 as usize));
    t.push(("__swift_FORCE_LOAD_$_swiftDispatch", &raw mut libc_extra::FL_swiftDispatch as *mut u8 as usize));
    t.push(("__swift_FORCE_LOAD_$_swiftFoundation", &raw mut libc_extra::FL_swiftFoundation as *mut u8 as usize));
    t.push(("__swift_FORCE_LOAD_$_swiftIOKit", &raw mut libc_extra::FL_swiftIOKit as *mut u8 as usize));
    t.push(("__swift_FORCE_LOAD_$_swiftMetal", &raw mut libc_extra::FL_swiftMetal as *mut u8 as usize));
    t.push(("__swift_FORCE_LOAD_$_swiftOSLog", &raw mut libc_extra::FL_swiftOSLog as *mut u8 as usize));
    t.push(("__swift_FORCE_LOAD_$_swiftObjectiveC", &raw mut libc_extra::FL_swiftObjectiveC as *mut u8 as usize));
    t.push(("__swift_FORCE_LOAD_$_swiftQuartzCore", &raw mut libc_extra::FL_swiftQuartzCore as *mut u8 as usize));
    t.push(("__swift_FORCE_LOAD_$_swiftSpatial", &raw mut libc_extra::FL_swiftSpatial as *mut u8 as usize));
    t.push(("__swift_FORCE_LOAD_$_swiftUniformTypeIdentifiers", &raw mut libc_extra::FL_swiftUniformTypeIdentifiers as *mut u8 as usize));
    t.push(("__swift_FORCE_LOAD_$_swiftXPC", &raw mut libc_extra::FL_swiftXPC as *mut u8 as usize));
    t.push(("__swift_FORCE_LOAD_$_swiftos", &raw mut libc_extra::FL_swiftos as *mut u8 as usize));
    t.push(("__swift_FORCE_LOAD_$_swiftsimd", &raw mut libc_extra::FL_swiftsimd as *mut u8 as usize));
    t.push(("__swift_FORCE_LOAD_$_swiftAppKit", &raw mut libc_extra::FL_swiftAppKit as *mut u8 as usize));
    t.push(("__swift_FORCE_LOAD_$_swiftCoreGraphics", &raw mut libc_extra::FL_swiftCoreGraphics as *mut u8 as usize));
    t.push(("__swift_FORCE_LOAD_$_swiftCoreData", &raw mut libc_extra::FL_swiftCoreData as *mut u8 as usize));
    t.push(("_xpc_dictionary_set_string", libc_extra::_xpc_dictionary_set_string as *const () as usize));
    t.push(("_xpc_dictionary_set_uint64", libc_extra::_xpc_dictionary_set_uint64 as *const () as usize));
    t.push(("_xpc_dictionary_set_int64", libc_extra::_xpc_dictionary_set_int64 as *const () as usize));
    t.push(("_xpc_dictionary_set_bool", libc_extra::_xpc_dictionary_set_bool as *const () as usize));
    t.push(("_xpc_dictionary_create", libc_extra::_xpc_dictionary_create as *const () as usize));
    t.push(("dw_xpc_listen", libc_extra::dw_xpc_listen as *const () as usize));
    t.push(("dw_xpc_accept", libc_extra::dw_xpc_accept as *const () as usize));
    t.push(("dw_xpc_send", libc_extra::dw_xpc_send as *const () as usize));
    t.push(("dw_xpc_recv", libc_extra::dw_xpc_recv as *const () as usize));
    t.push(("dw_xpc_send_fd", libc_extra::dw_xpc_send_fd as *const () as usize));
    t.push(("dw_xpc_call", libc_extra::dw_xpc_call as *const () as usize));
    t.push(("dw_xpc_close", libc_extra::dw_xpc_close as *const () as usize));
    t.push(("_xpc_retain", libc_extra::_xpc_retain as *const () as usize));
    t.push(("_xpc_release", libc_extra::_xpc_release as *const () as usize));
    t.push(("_xpc_connection_create_mach_service", libc_extra::_xpc_connection_create_mach_service as *const () as usize));
    t.push(("_xpc_connection_set_event_handler", libc_extra::_xpc_connection_set_event_handler as *const () as usize));
    t.push(("_xpc_connection_resume", libc_extra::_xpc_connection_resume as *const () as usize));
    t.push(("_xpc_connection_send_message", libc_extra::_xpc_connection_send_message as *const () as usize));
    t.push(("_xpc_connection_cancel", libc_extra::_xpc_connection_cancel as *const () as usize));
    t.push(("_xpc_connection_copy_entitlement_value", libc_extra::_xpc_connection_copy_entitlement_value as *const () as usize));
    t.push(("_xpc_null_create", libc_extra::_xpc_null_create as *const () as usize));
    t.push(("_xpc_string_create", libc_extra::_xpc_string_create as *const () as usize));
    t.push(("_xpc_string_get_string_ptr", libc_extra::_xpc_string_get_string_ptr as *const () as usize));
    t.push(("_xpc_bool_create", libc_extra::_xpc_bool_create as *const () as usize));
    t.push(("_xpc_uint64_create", libc_extra::_xpc_uint64_create as *const () as usize));
    t.push(("_xpc_int64_create", libc_extra::_xpc_int64_create as *const () as usize));
    t.push(("_xpc_array_create", libc_extra::_xpc_array_create as *const () as usize));
    t.push(("_xpc_array_append_value", libc_extra::_xpc_array_append_value as *const () as usize));
    t.push(("_xpc_array_get_count", libc_extra::_xpc_array_get_count as *const () as usize));
    t.push(("_xpc_array_get_value", libc_extra::_xpc_array_get_value as *const () as usize));
    t.push(("_xpc_dictionary_set_value", libc_extra::_xpc_dictionary_set_value as *const () as usize));
    t.push(("_xpc_dictionary_get_value", libc_extra::_xpc_dictionary_get_value as *const () as usize));
    t.push(("_xpc_dictionary_get_string", libc_extra::_xpc_dictionary_get_string as *const () as usize));
    t.push(("_xpc_dictionary_get_uint64", libc_extra::_xpc_dictionary_get_uint64 as *const () as usize));
    t.push(("_xpc_dictionary_get_int64", libc_extra::_xpc_dictionary_get_int64 as *const () as usize));
    t.push(("_xpc_dictionary_get_bool", libc_extra::_xpc_dictionary_get_bool as *const () as usize));
    t.push(("_xpc_dictionary_get_count", libc_extra::_xpc_dictionary_get_count as *const () as usize));
    t.push(("_xpc_get_type", libc_extra::_xpc_get_type as *const () as usize));
    t.push(("_xpc_connection_set_event_handler_f", libc_extra::_xpc_connection_set_event_handler_f as *const () as usize));
    t.push(("_xpc_connection_set_context", libc_extra::_xpc_connection_set_context as *const () as usize));
    t.push(("_xpc_connection_set_finalizer_f", libc_extra::_xpc_connection_set_finalizer_f as *const () as usize));
    t.push(("_xpc_connection_get_context", libc_extra::_xpc_connection_get_context as *const () as usize));
    t.push(("_xpc_connection_suspend", libc_extra::_xpc_connection_suspend as *const () as usize));
    t.push(("_xpc_connection_send_message_with_reply_sync", libc_extra::_xpc_connection_send_message_with_reply_sync as *const () as usize));
    t.push(("_fma", libc_extra::_fma as *const () as usize));
    t.push(("_fmaf", libc_extra::_fmaf as *const () as usize));
    t.push(("_fmal", libc_extra::_fmal as *const () as usize));
    t.push(("_vfprintf", libc_extra::_vfprintf as *const () as usize));
    t.push(("_vsnprintf", libc_extra::_vsnprintf as *const () as usize));
    t.push(("__os_signpost_emit_with_name_impl", libc_extra::__os_signpost_emit_with_name_impl as *const () as usize));
    t.push(("_getsectiondata", libc_extra::_getsectiondata as *const () as usize));
    t.push(("_objc_addLoadImageFunc", libc_extra::_objc_addLoadImageFunc as *const () as usize));
    t.push(("__NSConcreteStackBlock", &raw mut libc_extra::__NSConcreteStackBlock as *const () as usize));
    t.push(("__NSConcreteGlobalBlock", &raw mut libc_extra::__NSConcreteGlobalBlock as *const () as usize));
    t.push(("__NSConcreteMallocBlock", &raw mut libc_extra::__NSConcreteMallocBlock as *const () as usize));
    t.extend(cxx_shims::symbol_table());
    t.extend(fs_shims::symbol_table());
    t.extend(watch_shims::syscall_table());
    t.extend(fb_shims::symbol_table());
    t.extend(input_shims::symbol_table());
    t.extend(concurrency_shims::symbol_table());
    t.extend(libc_extra2::symbol_table());
    t.extend(vulkan_shims::symbol_table());
    t.extend(winsrv::symbol_table());
    t.extend(net_shims::symbol_table());
    t
}
