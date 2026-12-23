//! sel4_smoke — tiny seL4-ABI root task proving the sel4-align kernel + easyrt
//! on qemu -machine microvm: read bootinfo, retype a 4 KiB frame from the boot
//! untyped, map it into our VSpace at a scratch VA, write/read it, log a tag.
#![no_std]
#![no_main]
#![allow(unsafe_code)]
use easyrt as e;

const PASS: u64 = 0xA0_0100;
const FAIL: u64 = 0xA0_01FF;

fn fail(b: u64) -> ! { e::log(FAIL | (b << 16)); e::exit(1) }

fn main() -> ! {
    unsafe {
        let (start, end) = e::bootinfo_region(e::BI_UNTYPED);
        if start == 0 || start == end { fail(1); }
        let ut = start;
        let slot = 64u64;
        if e::untyped_retype(ut, e::OT_X86_4K, 12, e::SELF_CNODE, 0, 0, slot, 1).is_err() { fail(2); }
        if e::debug_cap_identify(slot) != 6 { fail(3); }
        let va: u64 = 0x7000_0000_0000;
        if e::frame_map(slot, e::SELF_VSPACE, va, e::CAP_READ_WRITE, 0).is_err() { fail(4); }
        let p = va as *mut u64;
        core::ptr::write_volatile(p, 0xDEAD_BEEF_1234_5678);
        if core::ptr::read_volatile(p) != 0xDEAD_BEEF_1234_5678 { fail(5); }
    }
    e::console_write(b"[sel4_smoke] OK\n");
    e::log(PASS);
    e::exit(0);
}
e::easy_entry!(main);
