//! Exception unwinding (Itanium C++ ABI level 1) + Objective-C exceptions for
//! x86_64 Darwin Mach-O images.
//!
//! Unwind information comes from the Mach-O `__TEXT,__unwind_info` compact
//! unwind tables (with a frame-pointer fallback); language-specific data is
//! read from `__TEXT,__gcc_except_tab` (LSDA).  The Objective-C personality
//! (`___objc_personality_v0`) matches `_OBJC_EHTYPE_$_*` type infos against the
//! thrown object's class chain.

#![allow(dead_code)]

#![allow(non_snake_case)]
#[cfg(feature = "no-std")]
extern crate alloc;
#[cfg(feature = "no-std")]
use alloc::{format, vec, vec::Vec};

use core::ffi::c_void;

#[repr(C)]
#[derive(Clone, Copy, Default)]
pub struct DwRegs {
    pub rip: u64,
    pub rsp: u64,
    pub rbp: u64,
    pub rbx: u64,
    pub r12: u64,
    pub r13: u64,
    pub r14: u64,
    pub r15: u64,
}

#[repr(C)]
pub struct UnwindContext {
    pub regs: DwRegs,
    pub rax: u64, // EH data register 0 (exception pointer)
    pub rdx: u64, // EH data register 1 (selector / type index)
    pub rdi: u64,
    pub func_start: u64,
    pub func_end: u64,
    pub lsda: u64,
    pub personality: u64,
    pub encoding: u32,
    pub dso_base: u64,
    pub ip_before: i32,
}

impl UnwindContext {
    fn new(regs: DwRegs) -> Self {
        UnwindContext {
            regs,
            rax: 0,
            rdx: 0,
            rdi: 0,
            func_start: 0,
            func_end: 0,
            lsda: 0,
            personality: 0,
            encoding: 0,
            dso_base: 0,
            ip_before: 1,
        }
    }
}

#[repr(C)]
#[derive(Clone, Copy)]
pub struct UnwindImage {
    pub base: u64,
    pub end: u64,
    pub unwind_info: u64,
    pub unwind_info_len: u64,
    pub eh_frame: u64,
    pub eh_frame_len: u64,
}

const MAX_IMAGES: usize = 256;
static mut IMAGES: [UnwindImage; MAX_IMAGES] = [UnwindImage {
    base: 0,
    end: 0,
    unwind_info: 0,
    unwind_info_len: 0,
    eh_frame: 0,
    eh_frame_len: 0,
}; MAX_IMAGES];
static mut IMAGE_COUNT: usize = 0;

#[no_mangle]
pub extern "C" fn dw_register_unwind_image(
    base: usize,
    end: usize,
    unwind_info: *const u8,
    unwind_info_len: usize,
    eh_frame: *const u8,
    eh_frame_len: usize,
) {
    unsafe {
        if IMAGE_COUNT >= MAX_IMAGES {
            return;
        }
        IMAGES[IMAGE_COUNT] = UnwindImage {
            base: base as u64,
            end: end as u64,
            unwind_info: unwind_info as u64,
            unwind_info_len: unwind_info_len as u64,
            eh_frame: eh_frame as u64,
            eh_frame_len: eh_frame_len as u64,
        };
        IMAGE_COUNT += 1;
    }
}

fn find_image(pc: u64) -> Option<UnwindImage> {
    unsafe {
        for i in 0..IMAGE_COUNT {
            let im = IMAGES[i];
            if pc >= im.base && pc < im.end {
                return Some(im);
            }
        }
    }
    None
}

#[inline]
unsafe fn rd16(p: *const u8, off: usize) -> u16 {
    (p.add(off) as *const u16).read_unaligned()
}
#[inline]
unsafe fn rd32(p: *const u8, off: usize) -> u32 {
    (p.add(off) as *const u32).read_unaligned()
}
#[inline]
unsafe fn rd64(p: *const u8, off: usize) -> u64 {
    (p.add(off) as *const u64).read_unaligned()
}

struct FrameInfo {
    func_start: u64,
    func_end: u64,
    encoding: u32,
    lsda: u64,
    personality: u64,
    dso_base: u64,
}

/// Find compact unwind info for `pc` (the actual instruction address, not a
/// return address minus one) in `img`.
fn lookup_compact(img: &UnwindImage, pc: u64) -> Option<FrameInfo> {
    if img.unwind_info == 0 || img.unwind_info_len < 28 {
        return None;
    }
    let dso = img.base;
    if pc < dso {
        return None;
    }
    let target = (pc - dso) as u32;
    unsafe {
        let u = img.unwind_info as *const u8;
        if rd32(u, 0) != 1 {
            return None;
        }
        let common_off = rd32(u, 4) as usize;
        let common_cnt = rd32(u, 8) as usize;
        let pers_off = rd32(u, 12) as usize;
        let pers_cnt = rd32(u, 16) as usize;
        let index_off = rd32(u, 20) as usize;
        let index_cnt = rd32(u, 24) as usize;
        if index_cnt == 0 {
            return None;
        }
        let mut low = 0usize;
        let mut high = index_cnt;
        let mut idx = 0usize;
        while low < high {
            let mid = (low + high) / 2;
            let fo = rd32(u, index_off + mid * 12);
            if fo <= target {
                if mid + 1 == index_cnt || rd32(u, index_off + (mid + 1) * 12) > target {
                    idx = mid;
                    break;
                }
                low = mid + 1;
            } else {
                high = mid;
            }
        }
        let first_fo = rd32(u, index_off + idx * 12);
        let next_fo = if idx + 1 < index_cnt {
            rd32(u, index_off + (idx + 1) * 12)
        } else {
            0xffff_ffff
        };
        let second_off = rd32(u, index_off + idx * 12 + 4) as usize;
        let lsda_start = rd32(u, index_off + idx * 12 + 8) as usize;
        let lsda_end = if idx + 1 < index_cnt {
            rd32(u, index_off + (idx + 1) * 12 + 8) as usize
        } else {
            img.unwind_info_len as usize
        };
        if second_off == 0 {
            return None;
        }
        let kind = rd32(u, second_off);
        let (func_off, encoding) = if kind == 2 {
            let epo = rd16(u, second_off + 4) as usize;
            let ec = rd16(u, second_off + 6) as usize;
            if ec == 0 {
                return None;
            }
            let mut lo = 0usize;
            let mut hi = ec;
            let mut found = 0usize;
            while lo < hi {
                let mid = (lo + hi) / 2;
                let fo = rd32(u, second_off + epo + mid * 8);
                if fo <= target {
                    if mid + 1 == ec || rd32(u, second_off + epo + (mid + 1) * 8) > target {
                        found = mid;
                        break;
                    }
                    lo = mid + 1;
                } else {
                    hi = mid;
                }
            }
            let fo = rd32(u, second_off + epo + found * 8);
            let enc = rd32(u, second_off + epo + found * 8 + 4);
            (fo, enc)
        } else if kind == 3 {
            let epo = rd16(u, second_off + 4) as usize;
            let ec = rd16(u, second_off + 6) as usize;
            let enc_off = rd16(u, second_off + 8) as usize;
            if ec == 0 {
                return None;
            }
            let page_target = target.wrapping_sub(first_fo);
            let mut lo = 0usize;
            let mut hi = ec;
            let mut found = 0usize;
            while lo < hi {
                let mid = (lo + hi) / 2;
                let ent = rd32(u, second_off + epo + mid * 4);
                let fo = ent & 0x00ff_ffff;
                if fo <= page_target {
                    if mid + 1 == ec
                        || (rd32(u, second_off + epo + (mid + 1) * 4) & 0x00ff_ffff) > page_target
                    {
                        found = mid;
                        break;
                    }
                    lo = mid + 1;
                } else {
                    hi = mid;
                }
            }
            let ent = rd32(u, second_off + epo + found * 4);
            let fo = ent & 0x00ff_ffff;
            let enc_idx = (ent >> 24) as usize;
            let enc = if enc_idx < common_cnt {
                rd32(u, common_off + enc_idx * 4)
            } else {
                let pi = enc_idx - common_cnt;
                rd32(u, second_off + enc_off + pi * 4)
            };
            (fo, enc)
        } else {
            return None;
        };
        let func_start = dso + first_fo as u64 + func_off as u64;
        let func_end = dso + next_fo as u64;
        if target < first_fo {
            return None;
        }
        let mut lsda = 0u64;
        if encoding & 0x4000_0000 != 0 {
            let mut p = lsda_start;
            while p + 8 <= lsda_end && p + 8 <= img.unwind_info_len as usize {
                let fo = rd32(u, p);
                let lo = rd32(u, p + 4);
                if fo == first_fo + func_off {
                    lsda = dso + lo as u64;
                    break;
                }
                p += 8;
            }
        }
        let mut personality = 0u64;
        let pidx = ((encoding & 0x3000_0000) >> 28) as usize;
        if pidx != 0 {
            let pi = pidx - 1;
            if pi < pers_cnt {
                let delta = rd32(u, pers_off + pi * 4) as i32 as i64;
                let slot = (dso as i64 + delta) as u64;
                personality = *(slot as *const u64);
            }
        }
        Some(FrameInfo {
            func_start,
            func_end,
            encoding,
            lsda,
            personality,
            dso_base: dso,
        })
    }
}

/// Compute the caller frame from `ctx`.  Returns false at the end of stack.
fn step_frame(ctx: &mut UnwindContext) -> bool {
    let ip = ctx.regs.rip;
    if ip == 0 {
        return false;
    }
    let lookup_pc = ip.wrapping_sub(1);
    let img = match find_image(lookup_pc) {
        Some(i) => i,
        None => return false,
    };
    let info = match lookup_compact(&img, lookup_pc) {
        Some(i) => i,
        None => return fp_step(ctx),
    };
    let enc = info.encoding;
    let mode = enc & 0x0f00_0000;
    match mode {
        0x0100_0000 => {
            let offset = ((enc & 0x00ff_0000) >> 16) as u64;
            let mut locs = enc & 0x7fff;
            let mut saved = ctx.regs.rbp.wrapping_sub(8 * offset);
            for _ in 0..5 {
                let reg = locs & 7;
                if reg != 0 {
                    let v = unsafe { *(saved as *const u64) };
                    match reg {
                        1 => ctx.regs.rbx = v,
                        2 => ctx.regs.r12 = v,
                        3 => ctx.regs.r13 = v,
                        4 => ctx.regs.r14 = v,
                        5 => ctx.regs.r15 = v,
                        _ => return false,
                    }
                }
                saved = saved.wrapping_add(8);
                locs >>= 3;
            }
            let rbp = ctx.regs.rbp;
            if rbp == 0 || rbp < 0x1000 {
                return false;
            }
            let new_rbp = unsafe { *(rbp as *const u64) };
            let new_rip = unsafe { *((rbp + 8) as *const u64) };
            if new_rip == 0 {
                return false;
            }
            ctx.regs.rbp = new_rbp;
            ctx.regs.rsp = rbp + 16;
            ctx.regs.rip = new_rip;
            true
        }
        0x0200_0000 | 0x0300_0000 => {
            let indirect = mode == 0x0300_0000;
            let size_enc = ((enc & 0x00ff_0000) >> 16) as u64;
            let adjust = ((enc & 0x0000_e000) >> 13) as u64;
            let reg_count = ((enc & 0x0000_1c00) >> 10) as usize;
            let mut perm = enc & 0x3ff;
            let mut stack_size = size_enc * 8;
            if indirect {
                let subl = unsafe { *((info.func_start + size_enc) as *const u32) } as u64;
                stack_size = subl + 8 * adjust;
            }
            let mut permunreg = [0u32; 6];
            match reg_count {
                6 => {
                    permunreg[0] = perm / 120; perm -= permunreg[0] * 120;
                    permunreg[1] = perm / 24; perm -= permunreg[1] * 24;
                    permunreg[2] = perm / 6; perm -= permunreg[2] * 6;
                    permunreg[3] = perm / 2; perm -= permunreg[3] * 2;
                    permunreg[4] = perm;
                    permunreg[5] = 0;
                }
                5 => {
                    permunreg[0] = perm / 120; perm -= permunreg[0] * 120;
                    permunreg[1] = perm / 24; perm -= permunreg[1] * 24;
                    permunreg[2] = perm / 6; perm -= permunreg[2] * 6;
                    permunreg[3] = perm / 2; perm -= permunreg[3] * 2;
                    permunreg[4] = perm;
                }
                4 => {
                    permunreg[0] = perm / 60; perm -= permunreg[0] * 60;
                    permunreg[1] = perm / 12; perm -= permunreg[1] * 12;
                    permunreg[2] = perm / 3; perm -= permunreg[2] * 3;
                    permunreg[3] = perm;
                }
                3 => {
                    permunreg[0] = perm / 20; perm -= permunreg[0] * 20;
                    permunreg[1] = perm / 4; perm -= permunreg[1] * 4;
                    permunreg[2] = perm;
                }
                2 => {
                    permunreg[0] = perm / 5; perm -= permunreg[0] * 5;
                    permunreg[1] = perm;
                }
                1 => {
                    permunreg[0] = perm;
                }
                _ => {}
            }
            let mut regs_saved = [0usize; 6];
            let mut used = [false; 7];
            for i in 0..reg_count {
                let mut renum = 0u32;
                for u in 1..7 {
                    if !used[u] {
                        if renum == permunreg[i] {
                            regs_saved[i] = u;
                            used[u] = true;
                            break;
                        }
                        renum += 1;
                    }
                }
            }
            let mut saved = ctx
                .regs
                .rsp
                .wrapping_add(stack_size)
                .wrapping_sub(8 + 8 * reg_count as u64);
            for i in 0..reg_count {
                let v = unsafe { *(saved as *const u64) };
                match regs_saved[i] {
                    1 => ctx.regs.rbx = v,
                    2 => ctx.regs.r12 = v,
                    3 => ctx.regs.r13 = v,
                    4 => ctx.regs.r14 = v,
                    5 => ctx.regs.r15 = v,
                    6 => ctx.regs.rbp = v,
                    _ => return false,
                }
                saved = saved.wrapping_add(8);
            }
            let new_rip = unsafe { *(saved as *const u64) };
            if new_rip == 0 {
                return false;
            }
            ctx.regs.rip = new_rip;
            ctx.regs.rsp = saved + 8;
            true
        }
        _ => fp_step(ctx),
    }
}

fn fp_step(ctx: &mut UnwindContext) -> bool {
    let rbp = ctx.regs.rbp;
    if rbp == 0 || rbp < 0x1000 {
        return false;
    }
    let new_rbp = unsafe { *(rbp as *const u64) };
    let new_rip = unsafe { *((rbp + 8) as *const u64) };
    if new_rip == 0 {
        return false;
    }
    ctx.regs.rbp = new_rbp;
    ctx.regs.rsp = rbp + 16;
    ctx.regs.rip = new_rip;
    true
}

fn fill_info(ctx: &mut UnwindContext) -> bool {
    let pc = ctx.regs.rip;
    if pc == 0 {
        return false;
    }
    let lookup_pc = pc.wrapping_sub(1);
    let img = match find_image(lookup_pc) {
        Some(i) => i,
        None => return false,
    };
    match lookup_compact(&img, lookup_pc) {
        Some(info) => {
            ctx.func_start = info.func_start;
            ctx.func_end = info.func_end;
            ctx.lsda = info.lsda;
            ctx.personality = info.personality;
            ctx.encoding = info.encoding;
            ctx.dso_base = info.dso_base;
            true
        }
        None => {
            ctx.func_start = 0;
            ctx.func_end = 0;
            ctx.lsda = 0;
            ctx.personality = 0;
            ctx.encoding = 0;
            ctx.dso_base = img.base;
            false
        }
    }
}

// ---- LSDA parsing --------------------------------------------------------

#[inline]
unsafe fn read_uleb(p: *const u8, pos: &mut usize) -> u64 {
    let mut r = 0u64;
    let mut shift = 0u32;
    loop {
        let b = *p.add(*pos);
        *pos += 1;
        r |= ((b & 0x7f) as u64) << shift;
        if b & 0x80 == 0 {
            break;
        }
        shift += 7;
        if shift > 63 {
            break;
        }
    }
    r
}
#[inline]
unsafe fn read_sleb(p: *const u8, pos: &mut usize) -> i64 {
    let mut r = 0i64;
    let mut shift = 0u32;
    let mut b;
    loop {
        b = *p.add(*pos);
        *pos += 1;
        r |= ((b & 0x7f) as i64) << shift;
        shift += 7;
        if b & 0x80 == 0 {
            break;
        }
        if shift > 63 {
            break;
        }
    }
    if shift < 64 && (b & 0x40) != 0 {
        r |= !0i64 << shift;
    }
    r
}

unsafe fn read_encoded(p: *const u8, pos: &mut usize, enc: u8, base: u64) -> u64 {
    if enc == 0xff {
        return 0;
    }
    let fmt = enc & 0x0f;
    let app = enc & 0x70;
    let start = *pos;
    let val: i64;
    match fmt {
        0x01 => val = read_uleb(p, pos) as i64,
        0x02 => {
            let v = read_uleb(p, pos) as u8 as i8 as i64;
            val = v;
        }
        0x03 => {
            val = rd32(p, *pos) as i32 as i64;
            *pos += 4;
        }
        0x04 => {
            val = rd64(p, *pos) as i64;
            *pos += 8;
        }
        0x0a => {
            val = rd16(p, *pos) as i16 as i64;
            *pos += 2;
        }
        0x0b => {
            val = rd32(p, *pos) as i32 as i64;
            *pos += 4;
        }
        0x0c => {
            val = rd64(p, *pos) as i64;
            *pos += 8;
        }
        _ => {
            val = rd64(p, *pos) as i64;
            *pos += 8;
        }
    }
    let mut result: u64 = match app {
        0x00 => val as u64,
        0x10 => (start as i64 + val) as u64,
        0x20 | 0x30 | 0x40 => (base as i64 + val) as u64,
        _ => val as u64,
    };
    if enc & 0x80 != 0 {
        result = *(result as *const u64);
    }
    result
}

struct Lsda {
    lpstart: u64,
    ttype_base: u64,
    ttype_enc: u8,
    cs_enc: u8,
    cs_start: usize,
    cs_len: usize,
    action_table: usize,
    ptr: *const u8,
}

unsafe fn parse_lsda(lsda: u64, func_start: u64) -> Option<Lsda> {
    if lsda == 0 {
        return None;
    }
    let p = lsda as *const u8;
    let mut pos = 0usize;
    let lp_enc = *p.add(pos);
    pos += 1;
    let lpstart = if lp_enc == 0xff {
        func_start
    } else {
        read_encoded(p, &mut pos, lp_enc, func_start)
    };
    let ttype_enc = *p.add(pos);
    pos += 1;
    let mut ttype_base = 0u64;
    if ttype_enc != 0x80 {
        let off = read_uleb(p, &mut pos);
        ttype_base = lsda + pos as u64 + off;
    }
    let cs_enc = *p.add(pos);
    pos += 1;
    let cs_len = read_uleb(p, &mut pos) as usize;
    let cs_start = pos;
    let action_table = pos + cs_len;
    Some(Lsda {
        lpstart,
        ttype_base,
        ttype_enc,
        cs_enc,
        cs_start,
        cs_len,
        action_table,
        ptr: p,
    })
}

unsafe fn type_info_ptr(l: &Lsda, idx: u64) -> u64 {
    if idx == 0 || l.ttype_base == 0 {
        return 0;
    }
    let entry = l.ttype_base.wrapping_sub(idx * 4);
    let delta = rd32(entry as *const u8, 0) as i32 as i64;
    let addr = (entry as i64 + delta) as u64;
    if l.ttype_enc & 0x80 != 0 {
        rd64(addr as *const u8, 0)
    } else {
        addr
    }
}

unsafe fn objc_type_matches(obj: *const u8, typeinfo: u64) -> bool {
    if typeinfo == 0 {
        return true;
    }
    if obj.is_null() {
        return false;
    }
    let catch_cls = rd64(typeinfo as *const u8, 16) as *const u8;
    if catch_cls.is_null() {
        return false;
    }
    let obj_cls = *(obj as *const *const u8);
    let mut c = (obj_cls as usize & !7usize) as *const u8;
    let want = catch_cls as usize & !7usize;
    let mut depth = 0;
    while !c.is_null() && depth < 64 {
        if (c as usize & !7usize) == want {
            return true;
        }
        let next = rd64(c, 8) as *const u8;
        if next == c {
            break;
        }
        c = next;
        depth += 1;
    }
    false
}

const OBJC_EXCEPTION_CLASS: u64 = 0x4f42_4a43; // 'OBJC'

#[repr(C)]
struct UnwindException {
    exception_class: u64,
    exception_cleanup: usize,
    private_1: u64,
    private_2: u64,
    object: *mut u8,
}

fn dbg(args: core::fmt::Arguments) {
    use core::fmt::Write;
    struct W;
    impl Write for W {
        fn write_str(&mut self, s: &str) -> core::fmt::Result {
            unsafe { write(2, s.as_ptr(), s.len()); }
            Ok(())
        }
    }
    let _ = W.write_fmt(args);
}
static mut DEBUG: i32 = -1;
fn unwind_debug() -> bool {
    unsafe {
        if DEBUG < 0 {
            #[cfg(not(feature = "no-std"))]
            { DEBUG = if std::env::var_os("DW_UNWIND_DEBUG").is_some() { 1 } else { 0 }; }
            #[cfg(feature = "no-std")]
            { DEBUG = 0; }
        }
        DEBUG != 0
    }
}
macro_rules! udbg { ($($t:tt)*) => { if unwind_debug() { dbg(format_args!($($t)*)); } }; }

#[cfg(not(feature = "no-std"))]
use darwulator_hostsys::hostlibc5::{abort, calloc, write};
#[cfg(feature = "no-std")]
use crate::no_std_host::{abort, calloc, write};

static mut CURRENT_EXCEPTION: *mut UnwindException = core::ptr::null_mut();

#[no_mangle]
pub extern "C" fn dw_objc_current_exception() -> *mut u8 {
    unsafe { CURRENT_EXCEPTION as *mut u8 }
}

/// Allocate an ObjC exception wrapper and store `obj` in it.
#[no_mangle]
pub extern "C" fn dw_objc_exception_alloc(obj: *mut u8) -> *mut UnwindException {
    unsafe {
        let e = calloc(1, core::mem::size_of::<UnwindException>()) as *mut UnwindException;
        if e.is_null() {
            abort();
        }
        (*e).exception_class = OBJC_EXCEPTION_CLASS;
        (*e).object = obj;
        CURRENT_EXCEPTION = e;
        e
    }
}

// ---- personality routine -------------------------------------------------

/// ObjC personality routine (Mach-O symbol `___objc_personality_v0`).
/// C ABI `_Unwind_RaiseException` (Itanium): captures caller register state,
/// runs phase 1 + phase 2 via the personality routines.
#[no_mangle]
pub extern "C" fn _Unwind_RaiseException_c(exception: *mut c_void) -> i32 {
    unsafe {
        let mut regs = DwRegs::default();
        let rbp: u64;
        core::arch::asm!("mov {}, rbp", out(reg) rbp);
        regs.rbp = rbp;
        regs.rsp = (rbp + 16) as u64;
        regs.rip = *((rbp + 8) as *const u64);
        let r = dw_unwind_raise(exception, &regs);
        r
    }
}

/// C ABI `_Unwind_Resume`: continue phase 2 from the caller's frame.
#[no_mangle]
pub extern "C" fn _Unwind_Resume_c(exception: *mut c_void) -> ! {
    unsafe {
        let mut regs = DwRegs::default();
        let rbp: u64;
        core::arch::asm!("mov {}, rbp", out(reg) rbp);
        regs.rbp = rbp;
        regs.rsp = (rbp + 16) as u64;
        regs.rip = *((rbp + 8) as *const u64);
        let _ = dw_unwind_resume_impl(exception, &regs, true);
        _objc_terminate();
    }
}

#[no_mangle]
pub extern "C" fn ___objc_personality_v0(
    version: i32,
    actions: i32,
    exception_class: u64,
    exception: *mut c_void,
    context: *mut UnwindContext,
) -> i32 {
    if version != 1 || context.is_null() || exception.is_null() {
        return 3;
    }
    unsafe {
        let ctx = &mut *context;
        let exc = exception as *mut UnwindException;
        if exception_class != OBJC_EXCEPTION_CLASS && (*exc).exception_class != OBJC_EXCEPTION_CLASS {
            return 8;
        }
        let l = match parse_lsda(ctx.lsda, ctx.func_start) {
            Some(l) => l,
            None => return 8,
        };
        let ip = ctx.regs.rip;
        if ip < l.lpstart {
            return 8;
        }
        let ip_off = ip - l.lpstart;
        let mut pos = l.cs_start;
        let cs_end = l.cs_start + l.cs_len;
        let mut found: Option<(u64, u64)> = None;
        while pos < cs_end {
            let start = read_encoded(l.ptr, &mut pos, l.cs_enc, l.lpstart);
            let len = read_encoded(l.ptr, &mut pos, l.cs_enc, 0);
            let lp = read_encoded(l.ptr, &mut pos, l.cs_enc, l.lpstart);
            let action = read_encoded(l.ptr, &mut pos, l.cs_enc, 0);
            if ip_off > start && ip_off <= start.wrapping_add(len) {
                found = Some((lp, action));
                break;
            }
        }
        udbg!("[pers] ip_off={:#x} cs_start={:#x} cs_len={} found={:?}\n", ip_off, l.cs_start, l.cs_len, found);
        let (lp_off, action_off) = match found {
            Some(f) => f,
            None => return 8,
        };
        if lp_off == 0 {
            return 8;
        }
        let landing_pad = l.lpstart.wrapping_add(lp_off);
        let search_phase = actions & 1 != 0;
        let handler_frame = actions & 4 != 0;

        if action_off == 0 {
            if search_phase {
                return 8;
            }
            if actions & 2 != 0 {
                ctx.rax = exception as u64;
                ctx.rdx = 0;
                ctx.regs.rip = landing_pad;
                return 7;
            }
            return 8;
        }
        let mut ap = l.action_table + (action_off as usize) - 1;
        let mut matched: Option<u64> = None;
        let mut guard = 0;
        while guard < 64 {
            guard += 1;
            let type_filter = read_sleb(l.ptr, &mut ap);
            let next_off = read_sleb(l.ptr, &mut ap);
            if type_filter > 0 {
                let ti = type_info_ptr(&l, type_filter as u64);
                let obj = (*exc).object;
                udbg!("[pers] filter={} ti={:#x} obj={:p} match={}\n", type_filter, ti, obj, objc_type_matches(obj, ti) as i32);
                if objc_type_matches(obj, ti) {
                    matched = Some(type_filter as u64);
                    break;
                }
            }
            if next_off == 0 {
                break;
            }
            let base = l.ptr as usize;
            let field_addr = base + ap - 1;
            let next_abs = (field_addr as i64 + next_off) as usize;
            if next_abs == field_addr || next_abs <= base || next_abs >= base + 65536 {
                break;
            }
            ap = next_abs - base;
        }
        if let Some(sel) = matched {
            if search_phase {
                return 6;
            }
            if actions & 2 != 0 {
                ctx.rax = exception as u64;
                ctx.rdx = sel;
                ctx.regs.rip = landing_pad;
                return 7;
            }
            return 8;
        }
        if handler_frame {
            return 3;
        }
        8
    }
}

// ---- level-1 unwind API --------------------------------------------------

#[no_mangle]
pub extern "C" fn dw_unwind_raise(exception: *mut c_void, regs: *const DwRegs) -> i32 {
    unsafe {
        let exc = exception as *mut UnwindException;
        if exc.is_null() || regs.is_null() {
            return 3;
        }
        (*exc).private_1 = 0;
        (*exc).private_2 = 0;
        let mut ctx = UnwindContext::new(*regs);
        let mut found = false;
        for _ in 0..512 {
            let has_info = fill_info(&mut ctx);
            udbg!("[unwind] frame ip={:#x} info={} pers={:#x} lsda={:#x} start={:#x} enc={:#x}\n", ctx.regs.rip, has_info as i32, ctx.personality, ctx.lsda, ctx.func_start, ctx.encoding);
            if has_info && ctx.personality != 0 {
                let p: extern "C" fn(i32, i32, u64, *mut c_void, *mut UnwindContext) -> i32 =
                    core::mem::transmute(ctx.personality);
                let r = p(1, 1, (*exc).exception_class, exception, &mut ctx);
                udbg!("[unwind] phase1 pers -> {}\n", r);
                if r == 6 {
                    (*exc).private_2 = ctx.regs.rsp;
                    found = true;
                    break;
                } else if r != 8 {
                    return 3;
                }
            }
            if !step_frame(&mut ctx) {
                break;
            }
        }
        if !found {
            return 5;
        }
        dw_unwind_phase2(exception, regs, false)
    }
}

pub extern "C" fn dw_unwind_resume_impl(
    exception: *mut c_void,
    regs: *const DwRegs,
    skip_current: bool,
) -> i32 {
    if exception.is_null() || regs.is_null() {
        return 3;
    }
    dw_unwind_phase2(exception, regs, skip_current)
}

fn dw_unwind_phase2(exception: *mut c_void, regs: *const DwRegs, skip_current: bool) -> i32 {
    unsafe {
        let exc = exception as *mut UnwindException;
        let mut ctx = UnwindContext::new(*regs);
        if skip_current && !step_frame(&mut ctx) {
            return 5;
        }
        for _ in 0..512 {
            let has_info = fill_info(&mut ctx);
            if has_info && ctx.personality != 0 {
                let p: extern "C" fn(i32, i32, u64, *mut c_void, *mut UnwindContext) -> i32 =
                    core::mem::transmute(ctx.personality);
                let mut actions = 2;
                if ctx.regs.rsp == (*exc).private_2 {
                    actions |= 4;
                }
                udbg!("[unwind] phase2 frame ip={:#x} actions={} pers={:#x} lsda={:#x} start={:#x}\n", ctx.regs.rip, actions, ctx.personality, ctx.lsda, ctx.func_start);
                let r = p(1, actions, (*exc).exception_class, exception, &mut ctx);
                udbg!("[unwind] phase2 pers -> {}\n", r);
                if r == 7 {
                    install_context(&ctx);
                } else if r != 8 {
                    return 2;
                }
            }
            if !step_frame(&mut ctx) {
                return 5;
            }
        }
        2
    }
}

extern "C" {
    fn dw_unwind_install(ctx: *const UnwindContext) -> !;
}

fn install_context(ctx: &UnwindContext) -> ! {
    unsafe { dw_unwind_install(ctx as *const UnwindContext) }
}

#[no_mangle]
pub extern "C" fn dw_unwind_resume_stub(exception: *mut c_void, regs: *const DwRegs) -> ! {
    let _ = dw_unwind_resume_impl(exception, regs, false);
    _objc_terminate();
}

#[no_mangle]
pub extern "C" fn dw_unwind_rethrow_stub(exception: *mut c_void, regs: *const DwRegs) -> ! {
    let _ = dw_unwind_resume_impl(exception, regs, true);
    _objc_terminate();
}

// ---- exported _Unwind_* entry points ------------------------------------

#[no_mangle]
pub extern "C" fn _Unwind_GetIP(context: *mut UnwindContext) -> u64 {
    if context.is_null() { 0 } else { unsafe { (*context).regs.rip } }
}
#[no_mangle]
pub extern "C" fn _Unwind_GetIPInfo(context: *mut UnwindContext, ip_before: *mut i32) -> u64 {
    if context.is_null() { return 0; }
    unsafe {
        if !ip_before.is_null() {
            *ip_before = 1;
        }
        (*context).regs.rip
    }
}
#[no_mangle]
pub extern "C" fn _Unwind_SetIP(context: *mut UnwindContext, ip: u64) {
    if !context.is_null() { unsafe { (*context).regs.rip = ip; } }
}
#[no_mangle]
pub extern "C" fn _Unwind_GetRegionStart(context: *mut UnwindContext) -> u64 {
    if context.is_null() { 0 } else { unsafe { (*context).func_start } }
}
#[no_mangle]
pub extern "C" fn _Unwind_GetLanguageSpecificData(context: *mut UnwindContext) -> u64 {
    if context.is_null() { 0 } else { unsafe { (*context).lsda } }
}
#[no_mangle]
pub extern "C" fn _Unwind_GetGR(context: *mut UnwindContext, reg: i32) -> u64 {
    if context.is_null() { return 0; }
    unsafe {
        let c = &*context;
        match reg {
            0 => c.rax,
            1 => c.rdx,
            3 => c.regs.rbx,
            6 => c.regs.rbp,
            7 => c.regs.rsp,
            12 => c.regs.r12,
            13 => c.regs.r13,
            14 => c.regs.r14,
            15 => c.regs.r15,
            16 => c.regs.rip,
            _ => 0,
        }
    }
}
#[no_mangle]
pub extern "C" fn _Unwind_SetGR(context: *mut UnwindContext, reg: i32, val: u64) {
    if context.is_null() { return; }
    unsafe {
        let c = &mut *context;
        match reg {
            0 => c.rax = val,
            1 => c.rdx = val,
            3 => c.regs.rbx = val,
            6 => c.regs.rbp = val,
            7 => c.regs.rsp = val,
            12 => c.regs.r12 = val,
            13 => c.regs.r13 = val,
            14 => c.regs.r14 = val,
            15 => c.regs.r15 = val,
            16 => c.regs.rip = val,
            _ => {}
        }
    }
}
#[no_mangle]
pub extern "C" fn _Unwind_GetCFA(context: *mut UnwindContext) -> u64 {
    if context.is_null() { 0 } else { unsafe { (*context).regs.rsp } }
}
#[no_mangle]
pub extern "C" fn _Unwind_GetDataRelBase(_context: *mut UnwindContext) -> u64 { 0 }
#[no_mangle]
pub extern "C" fn _Unwind_GetTextRelBase(_context: *mut UnwindContext) -> u64 { 0 }
#[no_mangle]
pub extern "C" fn _Unwind_DeleteException(exception: *mut c_void) {
    if exception.is_null() { return; }
    unsafe {
        let exc = exception as *mut UnwindException;
        if (*exc).exception_cleanup != 0 {
            let f: extern "C" fn(i32, *mut c_void) = core::mem::transmute((*exc).exception_cleanup);
            f(1, exception);
        }
    }
}
#[no_mangle]
pub extern "C" fn _Unwind_Resume_or_Rethrow(exception: *mut c_void) -> i32 {
    unsafe {
        let exc = exception as *mut UnwindException;
        if (*exc).private_1 == 0 {
            return 5;
        }
        5
    }
}

// ---- Objective-C runtime exception entry points --------------------------

#[no_mangle]
pub extern "C" fn _objc_begin_catch(exc: *mut u8) -> *mut u8 {
    if exc.is_null() { return core::ptr::null_mut(); }
    unsafe { *((exc as *const u8).add(32) as *const *mut u8) }
}

#[no_mangle]
pub extern "C" fn _objc_end_catch() {}

#[no_mangle]
pub extern "C" fn _objc_terminate() -> ! {
    let msg = b"objc: terminating due to uncaught exception\n";
    unsafe {
        write(2, msg.as_ptr(), msg.len());
    }
    unsafe { abort() }
}

extern "C" {
    fn objc_retain(o: *mut u8) -> *mut u8;
}

#[no_mangle]
pub extern "C" fn _objc_retainAutorelease(o: *mut u8) -> *mut u8 {
    unsafe { objc_retain(o) }
}

// ---- raise:format: trampoline --------------------------------------------
//
// +[NSException raise:format:] is installed on the NSException metaclass by
// `install_objc_exceptions`.  This asm trampoline captures the SysV va_list
// (varargs start at r8) and calls `dw_objc_raise_format_impl`.

core::arch::global_asm!(
    ".text",
    // The ObjC IMP ABI enters here from objc_msgSend's tail jump, so the
    // caller's return address is at [rbp+8] after push rbp and rbp/callee-saved
    // regs still hold the caller's values.  Build the exception object, then
    // raise it with the caller's register state as the throw context.
    ".globl _objc_raise_format_tramp",
    "_objc_raise_format_tramp:",
    "push rbp",
    "mov rbp, rsp",
    "sub rsp, 256",
    "mov rax, [rbp+8]",
    "mov [rsp+0], rax",
    "lea rax, [rbp+16]",
    "mov [rsp+8], rax",
    "mov rax, [rbp]",
    "mov [rsp+16], rax",
    "mov [rsp+24], rbx",
    "mov [rsp+32], r12",
    "mov [rsp+40], r13",
    "mov [rsp+48], r14",
    "mov [rsp+56], r15",
    "mov [rsp+96], rdi",
    "mov [rsp+104], rsi",
    "mov [rsp+112], rdx",
    "mov [rsp+120], rcx",
    "mov [rsp+128], r8",
    "mov [rsp+136], r9",
    "test al, al",
    "jz 9f",
    "movaps [rsp+144], xmm0",
    "movaps [rsp+160], xmm1",
    "movaps [rsp+176], xmm2",
    "movaps [rsp+192], xmm3",
    "movaps [rsp+208], xmm4",
    "movaps [rsp+224], xmm5",
    "9:",
    "mov dword ptr [rsp+64], 32",
    "mov dword ptr [rsp+68], 48",
    "lea rax, [rbp+16]",
    "mov [rsp+72], rax",
    "lea rax, [rsp+96]",
    "mov [rsp+80], rax",
    "mov rdi, [rsp+112]",
    "mov rsi, [rsp+120]",
    "lea rdx, [rsp+64]",
    "call dw_objc_make_exception",
    "mov rdi, rax",
    "mov rsi, rsp",
    "call dw_unwind_raise",
    "call _objc_terminate",
    "ud2",

"movaps [rsp+240], xmm5",
    "9:",
    "mov dword ptr [rsp], 32",
    "mov dword ptr [rsp+4], 48",
    "lea rax, [rbp+16]",
    "mov [rsp+8], rax",
    "lea rax, [rsp+32]",
    "mov [rsp+16], rax",
    "mov rdi, [rsp+32]",
    "mov rsi, [rsp+40]",
    "mov rdx, rsp",
    "call dw_objc_make_exception",
    "mov rdi, rax",
    "lea rsi, [rsp+96]",
    "call dw_unwind_raise",
    "call _objc_terminate",
    "ud2",

    ".globl _objc_exception_throw",
    "_objc_exception_throw:",
    "sub rsp, 88",
    "mov rax, [rsp+88]",
    "mov [rsp+0], rax",
    "lea rax, [rsp+96]",
    "mov [rsp+8], rax",
    "mov [rsp+16], rbp",
    "mov [rsp+24], rbx",
    "mov [rsp+32], r12",
    "mov [rsp+40], r13",
    "mov [rsp+48], r14",
    "mov [rsp+56], r15",
    "call dw_objc_exception_alloc",
    "mov rdi, rax",
    "mov rsi, rsp",
    "call dw_unwind_raise",
    "add rsp, 88",
    "call _objc_terminate",
    "ud2",

    ".globl _objc_exception_rethrow",
    "_objc_exception_rethrow:",
    "sub rsp, 88",
    "mov rax, [rsp+88]",
    "mov [rsp+0], rax",
    "lea rax, [rsp+96]",
    "mov [rsp+8], rax",
    "mov [rsp+16], rbp",
    "mov [rsp+24], rbx",
    "mov [rsp+32], r12",
    "mov [rsp+40], r13",
    "mov [rsp+48], r14",
    "mov [rsp+56], r15",
    "call dw_objc_current_exception",
    "mov rdi, rax",
    "mov rsi, rsp",
    "call dw_unwind_raise",
    "add rsp, 88",
    "call _objc_terminate",
    "ud2",

    ".globl __Unwind_Resume",
    "__Unwind_Resume:",
    "sub rsp, 88",
    "mov rax, [rsp+88]",
    "mov [rsp+0], rax",
    "lea rax, [rsp+96]",
    "mov [rsp+8], rax",
    "mov [rsp+16], rbp",
    "mov [rsp+24], rbx",
    "mov [rsp+32], r12",
    "mov [rsp+40], r13",
    "mov [rsp+48], r14",
    "mov [rsp+56], r15",
    "mov rsi, rsp",
    "call dw_unwind_resume_stub",
    "ud2",

    ".globl __Unwind_RaiseException",
    "__Unwind_RaiseException:",
    "sub rsp, 88",
    "mov rax, [rsp+88]",
    "mov [rsp+0], rax",
    "lea rax, [rsp+96]",
    "mov [rsp+8], rax",
    "mov [rsp+16], rbp",
    "mov [rsp+24], rbx",
    "mov [rsp+32], r12",
    "mov [rsp+40], r13",
    "mov [rsp+48], r14",
    "mov [rsp+56], r15",
    "mov rsi, rsp",
    "call dw_unwind_raise",
    "add rsp, 88",
    "ret",

    ".globl dw_unwind_install",
    "dw_unwind_install:",
    "mov r11, rdi",
    "mov rax, [r11+64]",
    "mov rdx, [r11+72]",
    "mov rbx, [r11+24]",
    "mov rbp, [r11+16]",
    "mov r12, [r11+32]",
    "mov r13, [r11+40]",
    "mov r14, [r11+48]",
    "mov r15, [r11+56]",
    "mov rsp, [r11+8]",
    "mov rdi, [r11+80]",
    "jmp qword ptr [r11]",
);

extern "C" {
    fn _objc_raise_format_tramp();
}

// ---- +[NSException raise:format:] implementation -------------------------

#[repr(C)]
struct VaList {
    gp_offset: u32,
    fp_offset: u32,
    overflow_arg_area: *mut u8,
    reg_save_area: *mut u8,
}

unsafe fn va_next_gp(va: &mut VaList) -> u64 {
    if va.gp_offset <= 40 {
        let p = va.reg_save_area.add(va.gp_offset as usize);
        va.gp_offset += 8;
        *(p as *const u64)
    } else {
        let p = va.overflow_arg_area;
        va.overflow_arg_area = va.overflow_arg_area.add(8);
        *(p as *const u64)
    }
}

extern "C" {
    #[link_name = "objc_msgSend"]
    fn dw_msgsend(receiver: *mut u8, sel: *const u8) -> *mut u8;
    fn objc_getClass(name: *const u8) -> *const u8;
}

unsafe fn msgsend0(recv: *mut u8, sel: &[u8]) -> *mut u8 {
    dw_msgsend(recv, sel.as_ptr())
}
unsafe fn msgsend1(recv: *mut u8, sel: &[u8], a: *mut u8) -> *mut u8 {
    let f: extern "C" fn(*mut u8, *const u8, *mut u8) -> *mut u8 = core::mem::transmute(dw_msgsend as usize);
    f(recv, sel.as_ptr(), a)
}
unsafe fn msgsend2(recv: *mut u8, sel: &[u8], a: *mut u8, b: *mut u8) -> *mut u8 {
    let f: extern "C" fn(*mut u8, *const u8, *mut u8, *mut u8) -> *mut u8 =
        core::mem::transmute(dw_msgsend as usize);
    f(recv, sel.as_ptr(), a, b)
}
unsafe fn msgsend3(recv: *mut u8, sel: &[u8], a: *mut u8, b: *mut u8, c: *mut u8) -> *mut u8 {
    let f: extern "C" fn(*mut u8, *const u8, *mut u8, *mut u8, *mut u8) -> *mut u8 =
        core::mem::transmute(dw_msgsend as usize);
    f(recv, sel.as_ptr(), a, b, c)
}

unsafe fn cstr_of_nsstring(s: *mut u8) -> *const u8 {
    if s.is_null() {
        return b"(null)\0".as_ptr();
    }
    let p = msgsend0(s, b"UTF8String\0");
    if p.is_null() {
        b"(null)\0".as_ptr()
    } else {
        p
    }
}

unsafe fn append_fmt(out: &mut Vec<u8>, fmt: *const u8, va: &mut VaList) {
    let mut i = 0usize;
    while *fmt.add(i) != 0 {
        let c = *fmt.add(i);
        if c != b'%' {
            out.push(c);
            i += 1;
            continue;
        }
        i += 1;
        if *fmt.add(i) == 0 {
            break;
        }
        if *fmt.add(i) == b'%' {
            out.push(b'%');
            i += 1;
            continue;
        }
        // flags / width / precision (consume, ignore for now)
        while matches!(*fmt.add(i), b'-' | b'+' | b' ' | b'#' | b'0' | b'.' | b'*') {
            i += 1;
        }
        while (*fmt.add(i)).is_ascii_digit() {
            i += 1;
        }
        let mut long = 0;
        while *fmt.add(i) == b'l' {
            long += 1;
            i += 1;
        }
        let conv = *fmt.add(i);
        i += 1;
        match conv {
            b'd' | b'i' => {
                let v = if long >= 1 { va_next_gp(va) as i64 } else { va_next_gp(va) as i32 as i64 };
                let s = format!("{}", v);
                out.extend_from_slice(s.as_bytes());
            }
            b'u' => {
                let v = if long >= 1 { va_next_gp(va) } else { va_next_gp(va) as u32 as u64 };
                let s = format!("{}", v);
                out.extend_from_slice(s.as_bytes());
            }
            b'x' => {
                let v = va_next_gp(va);
                let s = format!("{:x}", v);
                out.extend_from_slice(s.as_bytes());
            }
            b'c' => {
                let v = va_next_gp(va) as u8;
                out.push(v);
            }
            b's' => {
                let p = va_next_gp(va) as *const u8;
                if p.is_null() {
                    out.extend_from_slice(b"(null)");
                } else {
                    let mut j = 0usize;
                    while *p.add(j) != 0 {
                        out.push(*p.add(j));
                        j += 1;
                    }
                }
            }
            b'@' => {
                let obj = va_next_gp(va) as *mut u8;
                let p = cstr_of_nsstring(obj);
                let mut j = 0usize;
                while *p.add(j) != 0 {
                    out.push(*p.add(j));
                    j += 1;
                }
            }
            _ => {
                out.push(b'%');
                out.push(conv);
            }
        }
    }
}

#[no_mangle]
pub extern "C" fn dw_objc_raise_format_impl(
    name: *mut u8,
    format: *mut u8,
    va: *mut VaList,
) {
    unsafe {
        let e = dw_objc_make_exception(name, format, va);
        dw_objc_throw(e as *mut u8);
    }
}

#[no_mangle]
pub extern "C" fn dw_objc_make_exception(
    name: *mut u8,
    format: *mut u8,
    va: *mut VaList,
) -> *mut u8 {
    unsafe {
        let fmt = cstr_of_nsstring(format);
        let mut out: Vec<u8> = Vec::new();
        if !va.is_null() {
            append_fmt(&mut out, fmt, &mut *va);
        }
        out.push(0);
        let nsstr_cls = objc_getClass(b"NSString\0".as_ptr());
        let reason = if !nsstr_cls.is_null() {
            msgsend1(nsstr_cls as *mut u8, b"stringWithUTF8String:\0", out.as_ptr() as *mut u8)
        } else {
            core::ptr::null_mut()
        };
        let exc_cls = objc_getClass(b"NSException\0".as_ptr());
        if exc_cls.is_null() {
            _objc_terminate();
        }
        let exc = msgsend3(
            exc_cls as *mut u8,
            b"exceptionWithName:reason:userInfo:\0",
            name,
            reason,
            core::ptr::null_mut(),
        );
        dw_objc_exception_alloc(exc) as *mut u8
    }
}

extern "C" {
    #[link_name = "_objc_exception_throw"]
    fn dw_objc_throw(exc: *mut u8) -> !;
}

/// Install +[NSException raise:format:] on the NSException metaclass.
#[no_mangle]
pub extern "C" fn install_objc_exceptions() {
    unsafe {
        let cls = objc_getClass(b"NSException\0".as_ptr());
        if cls.is_null() {
            return;
        }
        let meta = *(cls as *const *const u8);
        if meta.is_null() {
            return;
        }
        extern "C" {
            fn dw_objc_add_method(cls: *const u8, sel: *const u8, imp: usize) -> i32;
        }
        let imp = _objc_raise_format_tramp as *const () as usize;
        dw_objc_add_method(meta, b"raise:format:\0".as_ptr(), imp);
        dw_objc_add_method(meta, b"exceptionWithName:reason:userInfo:\0".as_ptr(), exc_with_name as *const () as usize);
        dw_objc_add_method(cls, b"raise\0".as_ptr(), exc_raise as *const () as usize);
        // ObjC semantics: -name/-reason return NSString*.
        dw_objc_add_method(cls, b"name\0".as_ptr(), exc_name as *const () as usize);
        dw_objc_add_method(cls, b"reason\0".as_ptr(), exc_reason as *const () as usize);
    }
}

unsafe fn exc_cstr(arg: *mut u8) -> *const u8 {
    if arg.is_null() { return core::ptr::null(); }
    let p = msgsend0(arg, b"UTF8String\0");
    p as *const u8
}

extern "C" fn exc_with_name(
    cls: *mut u8,
    _sel: *const u8,
    name: *mut u8,
    reason: *mut u8,
    _userinfo: *mut u8,
) -> *mut u8 {
    unsafe {
        let alloc = msgsend0(cls, b"alloc\0");
        if alloc.is_null() { return alloc; }
        let cname = exc_cstr(name);
        let creason = exc_cstr(reason);
        let f: extern "C" fn(*mut u8, *const u8, *mut u8, *mut u8) -> *mut u8 =
            core::mem::transmute(dw_msgsend as usize);
        f(alloc, b"initWithName:reason:\0".as_ptr(), cname as *mut u8, creason as *mut u8)
    }
}

extern "C" fn exc_name(self_: *mut u8, _sel: *const u8) -> *mut u8 {
    unsafe {
        let p = *(self_.add(8) as *const *const u8);
        if p.is_null() { return core::ptr::null_mut(); }
        let cls = objc_getClass(b"NSString\0".as_ptr());
        if cls.is_null() { return core::ptr::null_mut(); }
        msgsend1(cls as *mut u8, b"stringWithUTF8String:\0", p as *mut u8)
    }
}

extern "C" fn exc_reason(self_: *mut u8, _sel: *const u8) -> *mut u8 {
    unsafe {
        let p = *(self_.add(16) as *const *const u8);
        if p.is_null() { return core::ptr::null_mut(); }
        let cls = objc_getClass(b"NSString\0".as_ptr());
        if cls.is_null() { return core::ptr::null_mut(); }
        msgsend1(cls as *mut u8, b"stringWithUTF8String:\0", p as *mut u8)
    }
}

extern "C" fn exc_raise(self_: *mut u8, _sel: *const u8) {
    unsafe {
        let e = dw_objc_exception_alloc(self_);
        dw_objc_throw(e as *mut u8);
    }
}



// ---- ObjC ABI support objects -------------------------------------------

#[no_mangle]
pub static mut objc_ehtype_vtable: [u64; 4] = [0; 4];

#[repr(C)]
pub struct ObjCEHType {
    pub vtable: usize,
    pub name: *const u8,
    pub cls: *const u8,
}

#[no_mangle]
pub static mut OBJC_EHTYPE_NSEXCEPTION: ObjCEHType = ObjCEHType {
    vtable: 0,
    name: b"NSException\0".as_ptr(),
    cls: core::ptr::null(),
};

#[no_mangle]
pub extern "C" fn dw_objc_set_ehtype_class(cls: *const u8) {
    unsafe {
        OBJC_EHTYPE_NSEXCEPTION.cls = cls;
    }
}

// ---- NSConstantString (@"...") -------------------------------------------

const CS_METHOD_CAP: usize = 12;
const CS_LIST_SIZE: usize = 8 + CS_METHOD_CAP * 24;

#[repr(C)]
struct ConstStringStorage {
    class: crate::Class,
    meta: crate::Class,
    ro: crate::RawClassRO,
    meta_ro: crate::RawClassRO,
    method_list: [u8; CS_LIST_SIZE],
    meta_method_list: [u8; CS_LIST_SIZE],
    name: [u8; 20],
    sel_names: [[u8; 24]; CS_METHOD_CAP],
}

static mut CS: ConstStringStorage = ConstStringStorage {
    class: crate::Class {
        isa: core::ptr::null(),
        superclass: core::ptr::null(),
        cache: core::ptr::null_mut(),
        vtable: core::ptr::null_mut(),
        data: core::ptr::null(),
        flags: 0,
        instance_address_point: 0,
        instance_size: 0,
        instance_align_mask: 0,
        runtime_reserved: 0,
        class_object_size: 0,
        class_object_align_mask: 0,
        class_type: core::ptr::null(),
    },
    meta: crate::Class {
        isa: core::ptr::null(),
        superclass: core::ptr::null(),
        cache: core::ptr::null_mut(),
        vtable: core::ptr::null_mut(),
        data: core::ptr::null(),
        flags: 0,
        instance_address_point: 0,
        instance_size: 0,
        instance_align_mask: 0,
        runtime_reserved: 0,
        class_object_size: 0,
        class_object_align_mask: 0,
        class_type: core::ptr::null(),
    },
    ro: crate::RawClassRO::zeroed(),
    meta_ro: crate::RawClassRO::zeroed(),
    method_list: [0; CS_LIST_SIZE],
    meta_method_list: [0; CS_LIST_SIZE],
    name: [0; 20],
    sel_names: [[0; 24]; CS_METHOD_CAP],
};

extern "C" fn cs_length(self_: *mut u8, _sel: *const u8) -> u64 {
    unsafe { *(self_.add(24) as *const u64) }
}
extern "C" fn cs_utf8(self_: *mut u8, _sel: *const u8) -> *const u8 {
    unsafe { *(self_.add(16) as *const *const u8) }
}
extern "C" fn cs_class(self_: *mut u8, _sel: *const u8) -> *const u8 {
    unsafe { *(self_ as *const *const u8) }
}
extern "C" fn cs_retain(self_: *mut u8, _sel: *const u8) -> *mut u8 { self_ }
extern "C" fn cs_autorelease(self_: *mut u8, _sel: *const u8) -> *mut u8 { self_ }
extern "C" fn cs_release(_self: *mut u8, _sel: *const u8) {}
extern "C" fn cs_description(self_: *mut u8, _sel: *const u8) -> *mut u8 { self_ }
extern "C" fn cs_copy(self_: *mut u8, _sel: *const u8) -> *mut u8 { self_ }
extern "C" fn cs_isEqual(self_: *mut u8, _sel: *const u8, other: *mut u8) -> i8 {
    if other.is_null() { return 0; }
    unsafe {
        let a = *(self_.add(16) as *const *const u8);
        let b = *(other.add(16) as *const *const u8);
        if a.is_null() || b.is_null() { return 0; }
        let mut i = 0usize;
        loop {
            let x = *a.add(i);
            let y = *b.add(i);
            if x != y { return 0; }
            if x == 0 { return 1; }
            i += 1;
            if i > 1 << 20 { return 0; }
        }
    }
}
extern "C" fn cs_isEqualToString(self_: *mut u8, _sel: *const u8, other: *mut u8) -> i8 {
    if other.is_null() { return 0; }
    unsafe {
        let a = *(self_.add(16) as *const *const u8);
        if a.is_null() { return 0; }
        // other may be an NSConstantString or an NSString (whose UTF8String
        // accessor is dispatched via the selector).
        let isa = *(other as *const *const u8);
        let _ = isa;
        // Try other's UTF8String via direct call of its class's method.
        let sel = b"UTF8String\0".as_ptr();
        let imp = crate::dw_objc_lookup(*(other as *const *const crate::Class), sel);
        if imp == 0 { return 0; }
        let f: extern "C" fn(*mut u8, *const u8) -> *const u8 = core::mem::transmute(imp);
        let b = f(other, sel);
        if b.is_null() { return 0; }
        let mut i = 0usize;
        loop {
            let x = *a.add(i);
            let y = *b.add(i);
            if x != y { return 0; }
            if x == 0 { return 1; }
            i += 1;
            if i > 1 << 20 { return 0; }
        }
    }
}
extern "C" fn cs_new(_self: *const u8, _sel: *const u8) -> *mut u8 { core::ptr::null_mut() }

fn cs_write_method(list: &mut [u8; CS_LIST_SIZE], i: usize, name: *const u8, types: *const u8, imp: usize) {
    let off = 8 + i * 24;
    list[off..off + 8].copy_from_slice(&(name as usize as u64).to_le_bytes());
    list[off + 8..off + 16].copy_from_slice(&(types as usize as u64).to_le_bytes());
    list[off + 16..off + 24].copy_from_slice(&(imp as u64).to_le_bytes());
}

pub fn init_constant_string() {
    unsafe {
        let cs = &raw mut CS as *mut ConstStringStorage;
        (*cs).name = *b"NSConstantString\0\0\0\0";
        let base = crate::objc_getClass(b"NSObject\0".as_ptr()) as *const crate::Class;
        let cls = &mut (*cs).class as *mut crate::Class;
        let meta = &mut (*cs).meta as *mut crate::Class;
        (*cs).ro.flags = 0;
        (*cs).ro.instance_size = 32;
        (*cs).ro.instance_start = 8;
        (*cs).ro.name = (*cs).name.as_ptr();
        (*cs).meta_ro.flags = 1;
        (*cs).meta_ro.instance_size = 40;
        (*cs).meta_ro.instance_start = 40;
        (*cs).meta_ro.name = (*cs).name.as_ptr();
        let methods: [(&[u8], &[u8], usize); 10] = [
            (b"length\0", b"Q16@0:8\0", cs_length as *const () as usize),
            (b"UTF8String\0", b"*16@0:8\0", cs_utf8 as *const () as usize),
            (b"class\0", b"#16@0:8\0", cs_class as *const () as usize),
            (b"retain\0", b"@16@0:8\0", cs_retain as *const () as usize),
            (b"release\0", b"v16@0:8\0", cs_release as *const () as usize),
            (b"autorelease\0", b"@16@0:8\0", cs_autorelease as *const () as usize),
            (b"description\0", b"@16@0:8\0", cs_description as *const () as usize),
            (b"copy\0", b"@16@0:8\0", cs_copy as *const () as usize),
            (b"isEqual:\0", b"c24@0:8@16\0", cs_isEqual as *const () as usize),
            (b"isEqualToString:\0", b"c24@0:8@16\0", cs_isEqualToString as *const () as usize),
        ];
        for (i, (n, t, imp)) in methods.iter().enumerate() {
            let dst = &mut (*cs).sel_names[i];
            let l = n.len().min(23);
            dst[..l].copy_from_slice(&n[..l]);
            dst[l] = 0;
            cs_write_method(&mut (*cs).method_list, i, dst.as_ptr(), t.as_ptr(), *imp);
        }
        { let ml = &mut (*cs).method_list; ml[0..4].copy_from_slice(&24u32.to_le_bytes()); ml[4..8].copy_from_slice(&(methods.len() as u32).to_le_bytes()); }
        (*cs).ro.base_methods = (*cs).method_list.as_ptr() as *const crate::MethodList;
        (*cs).meta_ro.base_methods = core::ptr::null();
        (*cls).isa = meta;
        (*cls).superclass = base;
        (*cls).cache = core::ptr::null_mut();
        (*cls).data = &(*cs).ro as *const crate::RawClassRO as *const u8;
        // Register NSConstantString in the ObjC class registry so
        // objc_getClass("NSConstantString") / objc_lookUpClass finds it (the
        // literal-string checks in Foundation/AppKit go through isKindOf).
        crate::dw_objc_register_class((*cs).name.as_ptr(), cls as *const crate::Class);
        (*meta).isa = meta;
        (*meta).superclass = base;
        (*meta).cache = core::ptr::null_mut();
        (*meta).data = &(*cs).meta_ro as *const crate::RawClassRO as *const u8;
    }
    // objc_init() can run more than once; keep NSConstantString's superclass
    // pointed at the real NSString class whenever it is already registered.
    fix_constant_string_super();
}

/// Point NSConstantString's superclass at the registered NSString class so
/// ObjC literal strings (@"...") respond to isKindOfClass:[NSString class]
/// and inherit all Foundation string methods.
pub fn fix_constant_string_super() {
    unsafe {
        let nsstring = crate::objc_getClass(b"NSString\0".as_ptr()) as *const crate::Class;
        if nsstring.is_null() { return; }
        let cs = &raw mut CS as *mut ConstStringStorage;
        (*cs).class.superclass = nsstring;
        let nmeta = (*(nsstring as *const usize) as *const crate::Class);
        // NSString's isa is its metaclass.
        if !nmeta.is_null() {
            (*cs).meta.superclass = nmeta;
        }
    }
}

#[no_mangle]
pub extern "C" fn dw_objc_constant_string_class() -> *const u8 {
    unsafe { &raw const CS.class as *const u8 }
}

/// List of symbols exported by the unwinder.
pub fn symbol_table() -> Vec<(&'static str, usize)> {
    extern "C" {
        fn _Unwind_Resume();
        fn _Unwind_RaiseException();
    }
    vec![
        ("__Unwind_Resume", _Unwind_Resume_c as *const () as usize),
        ("__Unwind_RaiseException", _Unwind_RaiseException_c as *const () as usize),
        ("___objc_personality_v0", ___objc_personality_v0 as *const () as usize),
        ("_objc_exception_throw", dw_objc_throw_addr() as usize),
        ("_objc_exception_rethrow", objc_exception_rethrow_addr() as usize),
        ("_objc_begin_catch", _objc_begin_catch as *const () as usize),
        ("_objc_end_catch", _objc_end_catch as *const () as usize),
        ("_objc_terminate", _objc_terminate as *const () as usize),
        ("_objc_retainAutorelease", _objc_retainAutorelease as *const () as usize),
        ("__Unwind_GetIP", _Unwind_GetIP as *const () as usize),
        ("__Unwind_GetIPInfo", _Unwind_GetIPInfo as *const () as usize),
        ("__Unwind_SetIP", _Unwind_SetIP as *const () as usize),
        ("__Unwind_GetRegionStart", _Unwind_GetRegionStart as *const () as usize),
        ("__Unwind_GetLanguageSpecificData", _Unwind_GetLanguageSpecificData as *const () as usize),
        ("__Unwind_GetGR", _Unwind_GetGR as *const () as usize),
        ("__Unwind_SetGR", _Unwind_SetGR as *const () as usize),
        ("__Unwind_GetCFA", _Unwind_GetCFA as *const () as usize),
        ("__Unwind_GetDataRelBase", _Unwind_GetDataRelBase as *const () as usize),
        ("__Unwind_GetTextRelBase", _Unwind_GetTextRelBase as *const () as usize),
        ("__Unwind_DeleteException", _Unwind_DeleteException as *const () as usize),
        ("__Unwind_Resume_or_Rethrow", _Unwind_Resume_or_Rethrow as *const () as usize),
        ("dw_register_unwind_image", dw_register_unwind_image as *const () as usize),
        ("dw_objc_raise_format_impl", dw_objc_raise_format_impl as *const () as usize),
        ("dw_objc_make_exception", dw_objc_make_exception as *const () as usize),
        ("dw_objc_current_exception", dw_objc_current_exception as *const () as usize),
        ("dw_objc_exception_alloc", dw_objc_exception_alloc as *const () as usize),
        ("dw_objc_add_method", {
            extern "C" { fn dw_objc_add_method(cls: *const u8, sel: *const u8, imp: usize) -> i32; }
            dw_objc_add_method as *const () as usize
        }),
        ("install_objc_exceptions", install_objc_exceptions as *const () as usize),
        ("_objc_ehtype_vtable", unsafe { objc_ehtype_vtable.as_ptr() as usize }),
        ("___CFConstantStringClassReference", dw_objc_constant_string_class() as usize),
        ("_OBJC_EHTYPE_$_NSException", &raw const OBJC_EHTYPE_NSEXCEPTION as *const () as usize),
        ("_OBJC_CLASS_$_NSConstantString", dw_objc_constant_string_class() as usize),
        ("dw_objc_set_ehtype_class", dw_objc_set_ehtype_class as *const () as usize),
        ("dw_objc_constant_string_class", dw_objc_constant_string_class as *const () as usize),
    ]
}

extern "C" {
    fn _objc_exception_throw();
    fn _objc_exception_rethrow();
}
fn dw_objc_throw_addr() -> *const () { _objc_exception_throw as *const () }
fn objc_exception_rethrow_addr() -> *const () { _objc_exception_rethrow as *const () }
