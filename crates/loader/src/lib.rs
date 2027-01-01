//! loader — Mach-O 64-bit (x86_64) parser and in-process mapper for base-linux.
//!
//! Phase 0 scope: parse the Mach-O header, LC_SEGMENT_64 / LC_MAIN /
//! LC_DYLD_CHAINED_FIXUPS / LC_LOAD_DYLIB, map the segments at their vmaddr,
//! apply chained-fixup rebases, bind imports through a caller-provided symbol
//! resolver, and return the entry point address.

#![no_std]
extern crate alloc;

use alloc::collections::BTreeMap;
use alloc::vec;
use alloc::format;
use alloc::string::{String, ToString};
use alloc::vec::Vec;

/// Minimal string-keyed map (replaces `std::collections::HashMap`; the loader
/// only needs lookup/insert/iteration, so a BTreeMap keeps it no_std).
pub type HashMap<K, V> = BTreeMap<K, V>;


pub const MH_MAGIC_64: u32 = 0xfeed_facf;
pub const CPU_TYPE_X86_64: u32 = 0x0100_0007;

pub const LC_SEGMENT_64: u32 = 0x19;
pub const LC_MAIN: u32 = 0x8000_0028;
pub const LC_DYLD_CHAINED_FIXUPS: u32 = 0x8000_0034;
pub const LC_LOAD_DYLIB: u32 = 0x0c;
pub const LC_LOAD_WEAK_DYLIB: u32 = 0x8000_0018;
pub const LC_REEXPORT_DYLIB: u32 = 0x8000_001f;
pub const LC_RPATH: u32 = 0x8000_001c;
pub const LC_DYLD_EXPORTS_TRIE: u32 = 0x8000_0033;
pub const LC_DYLD_INFO: u32 = 0x22;
pub const LC_DYLD_INFO_ONLY: u32 = 0x8000_0022;
pub const MH_EXECUTE: u32 = 2;
pub const MH_DYLIB: u32 = 6;

pub const DYLD_CHAINED_PTR_64: u16 = 2;
pub const DYLD_CHAINED_PTR_64_OFFSET: u16 = 6;
pub const DYLD_CHAINED_PTR_START_NONE: u16 = 0xffff;
pub const DYLD_CHAINED_PTR_START_MULTI: u16 = 0x8000;

#[derive(Debug, Clone)]
pub struct Segment {
    pub name: String,
    pub vmaddr: u64,
    pub vmsize: u64,
    pub fileoff: u64,
    pub filesize: u64,
    pub initprot: u32,
}

#[derive(Debug, Clone)]
pub struct Section {
    pub segname: String,
    pub sectname: String,
    pub addr: u64,
    pub size: u64,
    pub offset: u64,
}

#[derive(Debug, Clone)]
pub struct MachO {
    pub filetype: u32,
    pub segments: Vec<Segment>,
    pub sections: Vec<Section>,
    pub entryoff: u64,
    pub entry: Option<u64>,
    pub chained_fixups: Option<(u64, u64)>, // (dataoff, datasize) file offsets
    pub exports_trie: Option<(u64, u64)>,   // (dataoff, datasize) file offsets
    /// LC_DYLD_INFO[_ONLY]: (rebase_off, rebase_size, bind_off, bind_size,
    /// weak_bind_off, weak_bind_size, lazy_bind_off, lazy_bind_size, export_off, export_size)
    pub dyld_info: Option<[u64; 10]>,
    /// LC_UNIXTHREAD entry (Go/Rust static binaries): entry expects the raw
    /// Darwin process stack layout (argc at 0(%rsp), argv at 8(%rsp)), not
    /// `main(argc, argv, envp)`.
    pub unixthread: bool,
    pub dylibs: Vec<String>,
    /// Per-dylib flags: (weak, reexport) parallel to `dylibs`.
    pub dylib_flags: Vec<(bool, bool)>,
    /// LC_RPATH entries in load-command order.
    pub rpaths: Vec<String>,
    pub id_dylib: Option<String>,
    pub base: u64,
}

impl MachO {
    pub fn section(&self, seg: &str, sect: &str) -> Option<&Section> {
        self.sections.iter().find(|s| s.segname == seg && s.sectname == sect)
    }
}

fn rd32(b: &[u8], o: usize) -> u32 { u32::from_le_bytes([b[o], b[o+1], b[o+2], b[o+3]]) }
fn rd64(b: &[u8], o: usize) -> u64 {
    let mut a = [0u8; 8];
    a.copy_from_slice(&b[o..o+8]);
    u64::from_le_bytes(a)
}
fn rd16(b: &[u8], o: usize) -> u16 { u16::from_le_bytes([b[o], b[o+1]]) }

fn cstr(b: &[u8], o: usize) -> String {
    let end = b[o..].iter().position(|&c| c == 0).map(|n| o + n).unwrap_or(b.len());
    String::from_utf8_lossy(&b[o..end]).into_owned()
}

/// If `file` is a universal (fat) Mach-O, return the x86_64 slice. Otherwise
/// return `file` unchanged.
pub fn x86_64_slice(file: &[u8]) -> Result<&[u8], String> {
    if file.len() >= 8 && u32::from_be_bytes([file[0], file[1], file[2], file[3]]) == 0xcafe_babe {
        let n = u32::from_be_bytes([file[4], file[5], file[6], file[7]]) as usize;
        for i in 0..n {
            let o = 8 + i * 20;
            if o + 20 > file.len() { break; }
            let cpu = u32::from_be_bytes([file[o], file[o+1], file[o+2], file[o+3]]);
            if cpu == CPU_TYPE_X86_64 {
                let off = u32::from_be_bytes([file[o+8], file[o+9], file[o+10], file[o+11]]) as usize;
                let size = u32::from_be_bytes([file[o+12], file[o+13], file[o+14], file[o+15]]) as usize;
                if off + size <= file.len() { return Ok(&file[off..off + size]); }
            }
        }
        return Err("fat Mach-O has no x86_64 slice".into());
    }
    if file.len() >= 8 && u32::from_be_bytes([file[0], file[1], file[2], file[3]]) == 0xcafe_babf {
        return Err("64-bit fat Mach-O not supported".into());
    }
    Ok(file)
}

pub fn parse(file0: &[u8]) -> Result<MachO, String> {
    let file = x86_64_slice(file0)?;
    if file.len() < 32 { return Err("file too small".into()); }
    let magic = rd32(file, 0);
    if magic != MH_MAGIC_64 { return Err(format!("bad magic {magic:#x} (want MH_MAGIC_64)")); }
    let cputype = rd32(file, 4);
    if cputype != CPU_TYPE_X86_64 { return Err(format!("unsupported cputype {cputype:#x}")); }
    let filetype = rd32(file, 12);
    let ncmds = rd32(file, 16) as usize;
    let sizeofcmds = rd32(file, 20) as usize;
    let mut off = 32usize;
    let end = (32 + sizeofcmds).min(file.len());
    let mut segments = Vec::new();
    let mut sections = Vec::new();
    let mut entryoff = 0u64;
    let mut entry = None;
    let mut chained_fixups = None;
    let mut exports_trie = None;
    let mut dyld_info: Option<[u64; 10]> = None;
    let mut unixthread = false;
    let mut dylibs = Vec::new();
    let mut dylib_flags: Vec<(bool, bool)> = Vec::new();
    let mut rpaths: Vec<String> = Vec::new();
    let mut id_dylib = None;
    let mut base = u64::MAX;

    for _ in 0..ncmds {
        if off + 8 > end { break; }
        let cmd = rd32(file, off);
        let cmdsize = rd32(file, off + 4) as usize;
        if cmdsize < 8 || off + cmdsize > file.len() { return Err("bad load command".into()); }
        match cmd {
            LC_SEGMENT_64 => {
                if cmdsize < 72 { return Err("short segment".into()); }
                let name = cstr(&file[off + 8..off + 24], 0);
                let vmaddr = rd64(file, off + 24);
                let vmsize = rd64(file, off + 32);
                let fileoff = rd64(file, off + 40);
                let filesize = rd64(file, off + 48);
                let initprot = rd32(file, off + 60);
                let nsects = rd32(file, off + 64) as usize;
                if name != "__PAGEZERO" && vmaddr < base { base = vmaddr; }
                let mut so = off + 72;
                for _ in 0..nsects {
                    if so + 80 > off + cmdsize { break; }
                    let sectname = cstr(&file[so..so + 16], 0);
                    let segname = cstr(&file[so + 16..so + 32], 0);
                    let addr = rd64(file, so + 32);
                    let size = rd64(file, so + 40);
                    let offset = rd32(file, so + 48) as u64;
                    sections.push(Section { segname, sectname, addr, size, offset });
                    so += 80;
                }
                segments.push(Segment { name, vmaddr, vmsize, fileoff, filesize, initprot });
            }
            LC_MAIN => {
                entryoff = rd64(file, off + 8);
            }
            LC_DYLD_CHAINED_FIXUPS => {
                chained_fixups = Some((rd32(file, off + 8) as u64, rd32(file, off + 12) as u64));
            }
            LC_LOAD_DYLIB | LC_LOAD_WEAK_DYLIB | LC_REEXPORT_DYLIB => {
                let name_off = rd32(file, off + 8) as usize;
                if off + name_off < file.len() {
                    dylibs.push(cstr(file, off + name_off));
                    dylib_flags.push((cmd == LC_LOAD_WEAK_DYLIB, cmd == LC_REEXPORT_DYLIB));
                }
            }
            LC_RPATH => {
                let name_off = rd32(file, off + 8) as usize;
                if off + name_off < file.len() { rpaths.push(cstr(file, off + name_off)); }
            }
            LC_DYLD_EXPORTS_TRIE => {
                exports_trie = Some((rd32(file, off + 8) as u64, rd32(file, off + 12) as u64));
            }
            LC_DYLD_INFO | LC_DYLD_INFO_ONLY => {
                if off + 48 <= file.len() {
                    let mut a = [0u64; 10];
                    for i in 0..10 { a[i] = rd32(file, off + 8 + i * 4) as u64; }
                    dyld_info = Some(a);
                }
            }
            0x05 => { // LC_UNIXTHREAD (Go/Rust static binaries): x86_THREAD_STATE64 rip
                if cmdsize >= 16 + 136 && rd32(file, off + 8) == 4 /* x86_THREAD_STATE64 */ {
                    // flavor@8, count@12, then 21 u64 registers; rip is the 17th (index 16).
                    let rip = rd64(file, off + 16 + 16 * 8);
                    if rip != 0 { entry = Some(rip); unixthread = true; }
                }
            }
            0x0d => { // LC_ID_DYLIB
                let name_off = rd32(file, off + 8) as usize;
                if off + name_off < file.len() { id_dylib = Some(cstr(file, off + name_off)); }
            }
            _ => {}
        }
        off += cmdsize;
    }
    if base == u64::MAX { base = 0; }
    if entry.is_none() && entryoff != 0 {
        // LC_MAIN entryoff is relative to the image base (__TEXT vmaddr).
        if let Some(text) = segments.iter().find(|s| s.name == "__TEXT") {
            entry = Some(text.vmaddr + entryoff);
        }
    }
    Ok(MachO { filetype, segments, sections, entryoff, entry, chained_fixups, exports_trie, dyld_info, unixthread, dylibs, dylib_flags, rpaths, id_dylib, base })
}

#[cfg(feature = "host-mem")]
#[inline] unsafe fn mmap(addr: *mut u8, len: usize, prot: i32, flags: i32, fd: i32, off: i64) -> *mut u8 {
    let r = darwulator_hostsys::host().mem_map(addr as usize, len, prot, flags, fd, off);
    if r == usize::MAX { (-1isize) as *mut u8 } else { r as *mut u8 }
}
#[cfg(not(feature = "host-mem"))]
#[inline] unsafe fn mmap(_addr: *mut u8, _len: usize, _prot: i32, _flags: i32, _fd: i32, _off: i64) -> *mut u8 {
    // no_std / easyos: the ring-3 server maps guest segments via easy_abirt
    // (VmmHost), never through the in-process `map_image` helper.
    (-1isize) as *mut u8
}
#[cfg(feature = "host-mem")]
#[inline] unsafe fn mprotect(addr: *mut u8, len: usize, prot: i32) -> i32 {
    darwulator_hostsys::host().mem_protect(addr as usize, len, prot)
}
#[cfg(not(feature = "host-mem"))]
#[inline] unsafe fn mprotect(_addr: *mut u8, _len: usize, _prot: i32) -> i32 { 0 }
#[cfg(feature = "host-mem")]
#[inline] unsafe fn memcpy(dst: *mut u8, src: *const u8, n: usize) -> *mut u8 {
    darwulator_hostsys::host().mem_copy(dst, src, n)
}
#[cfg(not(feature = "host-mem"))]
#[inline] unsafe fn memcpy(dst: *mut u8, src: *const u8, n: usize) -> *mut u8 {
    core::ptr::copy_nonoverlapping(src, dst, n);
    dst
}
const PROT_READ: i32 = 1;
const PROT_WRITE: i32 = 2;
const PROT_EXEC: i32 = 4;
const MAP_PRIVATE: i32 = 2;
const MAP_ANONYMOUS: i32 = 0x20;
const MAP_FIXED: i32 = 0x10;

/// Parse chained imports: returns (lib_ordinal, weak_import, symbol name).
fn chained_imports(file: &[u8], dataoff: usize, datasize: usize) -> Result<Vec<(i32, bool, String)>, String> {
    if dataoff > file.len() || dataoff.checked_add(datasize).map_or(true, |e| e > file.len()) {
        return Err("chained imports range exceeds file size".into());
    }
    let d = &file[dataoff..dataoff + datasize];
    if d.len() < 28 { return Err("fixups too small".into()); }
    let imports_offset = rd32(d, 8) as usize;
    let imports_count = rd32(d, 12) as usize;
    let imports_format = rd32(d, 16) as usize;
    let symbols_offset = rd32(d, 20) as usize;
    let symbols_offset = rd32(d, 12) as usize;
    let imports_count = rd32(d, 16) as usize;
    let imports_format = rd32(d, 20);
    let mut out = Vec::new();
    for i in 0..imports_count {
        let (lib_ordinal, weak, name_offset) = match imports_format {
            1 => { // DYLD_CHAINED_IMPORT
                let v = rd32(d, imports_offset + i * 4);
                (((v & 0xff) as i32) as i8 as i32, (v >> 8) & 1 != 0, ((v >> 9) & 0x7f_ffff) as usize)
            }
            2 => { // DYLD_CHAINED_IMPORT_ADDEND
                let v = rd32(d, imports_offset + i * 8);
                (((v & 0xff) as i32) as i8 as i32, (v >> 8) & 1 != 0, ((v >> 9) & 0x7f_ffff) as usize)
            }
            3 => { // DYLD_CHAINED_IMPORT_ADDEND64
                let v = rd64(d, imports_offset + i * 16);
                (((v & 0xffff) as i32) as i16 as i32, (v >> 16) & 1 != 0, ((v >> 17) & 0x7fff_ffff) as usize)
            }
            other => return Err(format!("unsupported imports_format {other}")),
        };
        if symbols_offset + name_offset >= d.len() {
            return Err("import symbol name out of range".into());
        }
        let name = cstr(d, symbols_offset + name_offset);
        out.push((lib_ordinal, weak, name));
    }
    Ok(out)
}

fn prot_of(initprot: u32) -> i32 {
    let mut p = 0;
    if initprot & 1 != 0 { p |= PROT_READ; }
    if initprot & 2 != 0 { p |= PROT_WRITE; }
    if initprot & 4 != 0 { p |= PROT_EXEC; }
    p
}

fn read_uleb(d: &[u8], pos: &mut usize) -> u64 {
    let mut result = 0u64;
    let mut shift = 0u32;
    loop {
        if *pos >= d.len() { break; }
        let b = d[*pos];
        *pos += 1;
        result |= ((b & 0x7f) as u64) << shift;
        if b & 0x80 == 0 { break; }
        shift += 7;
        if shift >= 64 { break; }
    }
    result
}

fn read_sleb(d: &[u8], pos: &mut usize) -> i64 {
    let mut result = 0i64;
    let mut shift = 0u32;
    let mut byte = 0u8;
    loop {
        if *pos >= d.len() { break; }
        byte = d[*pos];
        *pos += 1;
        result |= ((byte & 0x7f) as i64) << shift;
        shift += 7;
        if byte & 0x80 == 0 || shift >= 64 { break; }
    }
    if shift < 64 && (byte & 0x40) != 0 {
        result |= -1i64 << shift;
    }
    result
}

/// Classic `LC_DYLD_INFO[_ONLY]` bind opcode stream (non-chained fixups, used
/// by older linkers / Rust-built macOS binaries such as ripgrep and fd).
fn run_bind_opcodes(
    file: &[u8],
    m: &MachO,
    slide: u64,
    off: u64,
    size: u64,
    resolve: &dyn Fn(&str) -> Option<u64>,
    lazy: bool,
) -> Result<(), String> {
    let start = off as usize;
    let end = (off + size) as usize;
    if size == 0 || end > file.len() || start >= end { return Ok(()); }
    let d = &file[start..end];
    let mut p = 0usize;
    let mut seg_idx: usize = 0;
    let mut seg_off: u64 = 0;
    let mut sym: String = String::new();
    let mut lib_ordinal: i64 = 0;
    let mut addend: i64 = 0;
    let mut guard = 0usize;
    while p < d.len() {
        guard += 1;
        if guard > 4_000_000 { break; }
        let op = d[p] & 0xF0;
        let imm = (d[p] & 0x0F) as u64;
        p += 1;
        match op {
            0x00 => { // DONE
                if lazy { continue; } else { break; }
            }
            0x10 => { lib_ordinal = imm as i64; }
            0x20 => { lib_ordinal = read_uleb(d, &mut p) as i64; }
            0x30 => {
                lib_ordinal = if imm == 0 { 0 } else { (imm as i64) | -16 }; // special imm sign-extended
            }
            0x40 => { // SET_SYMBOL_TRAILING_FLAGS_IMM
                let s0 = p;
                while p < d.len() && d[p] != 0 { p += 1; }
                sym = String::from_utf8_lossy(&d[s0..p]).into_owned();
                if p < d.len() { p += 1; }
            }
            0x50 => {} // SET_TYPE_IMM
            0x60 => { addend = read_sleb(d, &mut p); }
            0x70 => { // SET_SEGMENT_AND_OFFSET_ULEB
                seg_idx = imm as usize;
                seg_off = read_uleb(d, &mut p);
            }
            0x80 => { // ADD_ADDR_ULEB
                let v = read_uleb(d, &mut p);
                seg_off = seg_off.wrapping_add(v);
            }
            0x90 | 0xA0 | 0xB0 | 0xC0 => { // DO_BIND variants
                let mut do_bind = |m: &MachO, seg_idx: usize, seg_off: u64, sym: &str, lib_ordinal: i64, addend: i64| -> Result<(), String> {
                    let seg = m.segments.get(seg_idx).ok_or_else(|| format!("bind: bad segment index {seg_idx}"))?;
                    let loc = (seg.vmaddr + slide + seg_off) as *mut u64;
                    let is_weak = lib_ordinal == -3 || lib_ordinal == -4;
                    let addr = match resolve(sym) {
                        Some(a) => a,
                        None if is_weak => 0,
                        None => return Err(format!("unresolved symbol {sym}")),
                    };
                    unsafe { loc.write((addr as i64 + addend) as u64); }
                    Ok(())
                };
                match op {
                    0x90 => {
                        do_bind(m, seg_idx, seg_off, &sym, lib_ordinal, addend)?;
                        seg_off = seg_off.wrapping_add(8);
                    }
                    0xA0 => {
                        do_bind(m, seg_idx, seg_off, &sym, lib_ordinal, addend)?;
                        let v = read_uleb(d, &mut p);
                        seg_off = seg_off.wrapping_add(8).wrapping_add(v);
                    }
                    0xB0 => {
                        do_bind(m, seg_idx, seg_off, &sym, lib_ordinal, addend)?;
                        seg_off = seg_off.wrapping_add(8 + imm * 8);
                    }
                    0xC0 => {
                        let count = read_uleb(d, &mut p);
                        let skip = read_uleb(d, &mut p);
                        for _ in 0..count.min(1_000_000) {
                            do_bind(m, seg_idx, seg_off, &sym, lib_ordinal, addend)?;
                            seg_off = seg_off.wrapping_add(8 + skip);
                        }
                    }
                    _ => {}
                }
            }
            _ => {}
        }
    }
    Ok(())
}

/// Classic rebase opcode stream: slide internal pointers.
fn run_rebase_opcodes(file: &[u8], m: &MachO, slide: u64, off: u64, size: u64) -> Result<(), String> {
    let start = off as usize;
    let end = (off + size) as usize;
    if size == 0 || end > file.len() || start >= end { return Ok(()); }
    let d = &file[start..end];
    let mut p = 0usize;
    let mut seg_idx: usize = 0;
    let mut seg_off: u64 = 0;
    let mut guard = 0usize;
    let mut do_rebase = |m: &MachO, seg_idx: usize, seg_off: u64| -> Result<(), String> {
        let seg = m.segments.get(seg_idx).ok_or_else(|| format!("rebase: bad segment index {seg_idx}"))?;
        let loc = (seg.vmaddr + slide + seg_off) as *mut u64;
        let raw = unsafe { loc.read() };
        unsafe { loc.write(raw.wrapping_add(slide)); }
        Ok(())
    };
    while p < d.len() {
        guard += 1;
        if guard > 4_000_000 { break; }
        let op = d[p] & 0xF0;
        let imm = (d[p] & 0x0F) as u64;
        p += 1;
        match op {
            0x00 => break,
            0x10 => {}
            0x20 => { seg_idx = imm as usize; seg_off = read_uleb(d, &mut p); }
            0x30 => { seg_off = seg_off.wrapping_add(read_uleb(d, &mut p)); }
            0x40 => { seg_off = seg_off.wrapping_add(imm * 8); }
            0x50 => {
                for _ in 0..imm { do_rebase(m, seg_idx, seg_off)?; seg_off = seg_off.wrapping_add(8); }
            }
            0x60 => {
                let count = read_uleb(d, &mut p);
                for _ in 0..count.min(1_000_000) { do_rebase(m, seg_idx, seg_off)?; seg_off = seg_off.wrapping_add(8); }
            }
            0x70 => {
                do_rebase(m, seg_idx, seg_off)?;
                seg_off = seg_off.wrapping_add(8).wrapping_add(read_uleb(d, &mut p));
            }
            0x80 => {
                let count = read_uleb(d, &mut p);
                let skip = read_uleb(d, &mut p);
                for _ in 0..count.min(1_000_000) { do_rebase(m, seg_idx, seg_off)?; seg_off = seg_off.wrapping_add(8 + skip); }
            }
            _ => {}
        }
    }
    Ok(())
}

/// Parse the LC_DYLD_EXPORTS_TRIE and return symbol name -> vmaddr (relative to
/// the image base, i.e. before adding slide/base).
// no_std replacement for `thread_local!` (the server is single-threaded per
// loader call; a tiny spinlock keeps the statics sound across reentrancy).
static REEXPORT_LOCK: SpinLock = SpinLock::new();
static mut REEXPORT_LAST: Vec<(String, usize, String)> = Vec::new();
static ABS_LOCK: SpinLock = SpinLock::new();
static mut ABS_LAST: Vec<(String, u64)> = Vec::new();

struct SpinLock(core::sync::atomic::AtomicBool);
impl SpinLock {
    const fn new() -> SpinLock { SpinLock(core::sync::atomic::AtomicBool::new(false)) }
    fn lock(&self) { while self.0.compare_exchange(false, true, core::sync::atomic::Ordering::Acquire, core::sync::atomic::Ordering::Relaxed).is_err() { core::hint::spin_loop(); } }
    fn unlock(&self) { self.0.store(false, core::sync::atomic::Ordering::Release); }
}

/// Re-exports discovered by the most recent `parse_exports` call:
/// (exported name, library ordinal, imported name).
pub fn take_reexports() -> Vec<(String, usize, String)> {
    REEXPORT_LOCK.lock();
    let r = unsafe { REEXPORT_LAST.clone() };
    REEXPORT_LOCK.unlock();
    r
}

/// Absolute symbols discovered by the most recent `parse_exports` call.
pub fn take_absolute_exports() -> Vec<(String, u64)> {
    ABS_LOCK.lock();
    let r = unsafe { ABS_LAST.clone() };
    ABS_LOCK.unlock();
    r
}

/// Parse `LC_SYMTAB` for external absolute (`N_ABS`) symbols.
fn parse_absolute_symbols(file: &[u8]) -> Vec<(String, u64)> {
    let mut out = Vec::new();
    let ncmds = rd32(file, 16) as usize;
    let end = (32 + rd32(file, 20) as usize).min(file.len());
    let mut off = 32usize;
    let mut symoff = 0usize;
    let mut nsyms = 0usize;
    let mut stroff = 0usize;
    let mut strsize = 0usize;
    for _ in 0..ncmds {
        if off + 8 > end { break; }
        let cmd = rd32(file, off);
        let cmdsize = rd32(file, off + 4) as usize;
        if cmdsize < 8 || off + cmdsize > file.len() { break; }
        if cmd == 0x2 { // LC_SYMTAB
            symoff = rd32(file, off + 8) as usize;
            nsyms = rd32(file, off + 12) as usize;
            stroff = rd32(file, off + 16) as usize;
            strsize = rd32(file, off + 20) as usize;
        }
        off += cmdsize;
    }
    if symoff == 0 || nsyms == 0 || stroff == 0 || strsize == 0 { return out; }
    if symoff + nsyms * 16 > file.len() || stroff + strsize > file.len() { return out; }
    for i in 0..nsyms.min(1_000_000) {
        let e = symoff + i * 16;
        let n_strx = rd32(file, e) as usize;
        let n_type = file[e + 4];
        let n_sect = file[e + 5];
        let n_value = rd64(file, e + 8);
        // N_ABS (0x02) and N_EXT (0x01), not a stab (N_STAB 0xe0).
        if (n_type & 0x0e) == 0x02 && (n_type & 0x01) != 0 && (n_type & 0xe0) == 0 && n_sect == 0 {
            if n_strx < strsize {
                let p = stroff + n_strx;
                let mut q = p;
                while q < stroff + strsize && file[q] != 0 { q += 1; }
                let name = String::from_utf8_lossy(&file[p..q]).into_owned();
                if !name.is_empty() { out.push((name, n_value)); }
            }
        }
    }
    out
}

pub fn parse_exports(file0: &[u8], m: &MachO) -> Result<HashMap<String, u64>, String> {
    let file = x86_64_slice(file0)?;
    let mut out = HashMap::new();
    let mut reexports: Vec<(String, usize, String)> = Vec::new();
    let abs_syms = parse_absolute_symbols(file);
    ABS_LOCK.lock();
    unsafe { ABS_LAST = abs_syms; }
    ABS_LOCK.unlock();
    let (off, size) = match m.exports_trie {
        Some(x) => x,
        None => match m.dyld_info {
            Some(di) if di[9] > 0 => (di[8], di[9]),
            _ => return Ok(out),
        },
    };
    let start = off as usize;
    let end = (off + size) as usize;
    if start >= file.len() || start >= end { return Ok(out); }
    let end = end.min(file.len());
    let d = &file[start..end];
    if d.is_empty() { return Ok(out); }
    let mut stack: Vec<(usize, String)> = vec![(0, String::new())];
    let mut visited = 0usize;
    while let Some((node_off, prefix)) = stack.pop() {
        visited += 1;
        if visited > 200_000 || node_off >= d.len() { continue; }
        let mut p = node_off;
        let terminal_size = read_uleb(d, &mut p) as usize;
        if terminal_size != 0 {
            let end = (p + terminal_size).min(d.len());
            let mut q = p;
            let flags = read_uleb(d, &mut q);
            let kind = flags & 0x3;
            if kind == 0 { // regular export: address is an offset from the base
                let addr = read_uleb(d, &mut q);
                out.insert(prefix.clone(), addr);
            } else if kind == 1 { // re-export: ordinal + import name
                let ordinal = read_uleb(d, &mut q);
                let import_name = cstr(d, q as usize);
                out.insert(prefix.clone(), 0);
                reexports.push((prefix.clone(), ordinal as usize, import_name));
            } else if kind == 2 { // stub resolver; skip
            }
            let _ = end;
            p = end;
        }
        if p >= d.len() { continue; }
        let child_count = d[p] as usize;
        p += 1;
        for _ in 0..child_count {
            let mut e = p;
            while e < d.len() && d[e] != 0 { e += 1; }
            if e >= d.len() { break; }
            let edge = String::from_utf8_lossy(&d[p..e]).into_owned();
            p = e + 1;
            let child_off = read_uleb(d, &mut p) as usize;
            let mut name = prefix.clone();
            name.push_str(&edge);
            stack.push((child_off, name));
        }
    }
    REEXPORT_LOCK.lock();
    unsafe { REEXPORT_LAST = reexports; }
    REEXPORT_LOCK.unlock();
    Ok(out)
}

/// A loaded image in the current process (base-linux backend).
pub struct Image {
    pub macho: MachO,
    pub mapped: Vec<(u64, u64)>, // (addr, len)
    pub slide: u64,
    pub exports: HashMap<String, u64>,
}

/// Map the image's segments at `vmaddr + slide` (zero-filled, file bytes
/// copied) with RW permissions and return the parsed MachO. Fixups and final
/// protections are applied later by `apply_fixups`.
pub fn map_image(file0: &[u8], slide: u64) -> Result<(MachO, Vec<(u64, u64)>), String> {
    let file = x86_64_slice(file0)?;
    let m = parse(file)?;
    let mut mapped = Vec::new();
    for seg in &m.segments {
        if seg.name == "__PAGEZERO" || seg.vmsize == 0 { continue; }
        if seg.vmsize > 0x8000_0000 || seg.vmaddr.checked_add(seg.vmsize).is_none() {
            return Err(format!("segment {} has unreasonable vmsize {:#x}", seg.name, seg.vmsize));
        }
        let len = seg.vmsize as usize;
        let va = seg.vmaddr + slide;
        let p = unsafe {
            mmap(va as *mut u8, len, PROT_READ | PROT_WRITE,
                 MAP_PRIVATE | MAP_ANONYMOUS | MAP_FIXED, -1, 0)
        };
        if p == usize::MAX as *mut u8 || p as u64 != va {
            return Err(format!("mmap {} at {:#x} len {:#x} failed", seg.name, va, len));
        }
        let fsz = seg.filesize.min(seg.vmsize) as usize;
        if fsz > 0 {
            let fo = seg.fileoff as usize;
            if fo > file.len() || fo + fsz > file.len() {
                return Err(format!("segment {} file range exceeds file size", seg.name));
            }
            unsafe {
                memcpy(va as *mut u8, file[fo..].as_ptr(), fsz);
            }
        }
        mapped.push((va, len as u64));
    }
    Ok((m, mapped))
}

/// Names of all symbols imported by an image (from the chained fixups import
/// table), for pre-resolving host symbols without holding a borrow on the host.
pub fn import_names(file0: &[u8], m: &MachO) -> Result<Vec<String>, String> {
    let file = x86_64_slice(file0)?;
    if let Some((dataoff, datasize)) = m.chained_fixups {
        Ok(chained_imports(file, dataoff as usize, datasize as usize)?.into_iter().map(|x| x.2).collect())
    } else if let Some(di) = m.dyld_info {
        // Classic LC_DYLD_INFO[_ONLY]: collect every SET_SYMBOL_TRAILING_FLAGS_IMM
        // name from the bind, weak_bind and lazy_bind opcode streams.
        let mut names: Vec<String> = Vec::new();
        for &(off, size) in &[(di[2], di[3]), (di[4], di[5]), (di[6], di[7])] {
            let start = off as usize;
            let end = (off + size) as usize;
            if size == 0 || end > file.len() || start >= end { continue; }
            let d = &file[start..end];
            let mut p = 0usize;
            while p < d.len() {
                let op = d[p] & 0xF0;
                let imm = d[p] & 0x0F;
                p += 1;
                match op {
                    0x00 => { if off == di[2] || off == di[4] { break; } }
                    0x10 | 0x30 | 0x50 => {}
                    0x20 => { let _ = read_uleb(d, &mut p); }
                    0x40 => {
                        let s0 = p;
                        while p < d.len() && d[p] != 0 { p += 1; }
                        names.push(String::from_utf8_lossy(&d[s0..p]).into_owned());
                        if p < d.len() { p += 1; }
                    }
                    0x60 => { let _ = read_sleb(d, &mut p); }
                    0x70 => { let _ = read_uleb(d, &mut p); }
                    0x80 => { let _ = read_uleb(d, &mut p); }
                    0x90 => {}
                    0xA0 => { let _ = read_uleb(d, &mut p); }
                    0xB0 => { let _ = imm; }
                    0xC0 => { let _ = read_uleb(d, &mut p); let _ = read_uleb(d, &mut p); }
                    _ => {}
                }
            }
        }
        names.sort(); names.dedup();
        Ok(names)
    } else {
        Ok(Vec::new())
    }
}

/// Apply chained fixups (rebase + bind) and final segment protections for an
/// image already mapped by `map_image`, and collect its exports.
pub fn apply_fixups(
    file0: &[u8],
    m: &MachO,
    slide: u64,
    resolve: &dyn Fn(&str) -> Option<u64>,
) -> Result<HashMap<String, u64>, String> {
    let exports = apply_fixups_no_protect(file0, m, slide, resolve)?;
    for seg in &m.segments {
        if seg.name == "__PAGEZERO" || seg.vmsize == 0 { continue; }
        let p = prot_of(seg.initprot);
        unsafe { mprotect((seg.vmaddr + slide) as *mut u8, seg.vmsize as usize, p); }
    }
    Ok(exports)
}

/// Like `apply_fixups` but leaves segment protections to the caller (used when
/// mappings live in a guest address space managed by a Host).
pub fn apply_fixups_no_protect(
    file0: &[u8],
    m: &MachO,
    slide: u64,
    resolve: &dyn Fn(&str) -> Option<u64>,
) -> Result<HashMap<String, u64>, String> {
    let file = x86_64_slice(file0)?;
    // Apply chained fixups: rebase internal pointers and bind imports.
    if let Some((dataoff, datasize)) = m.chained_fixups {
        let (doff, dsize) = (dataoff as usize, datasize as usize);
        if doff > file.len() || doff.checked_add(dsize).map_or(true, |e| e > file.len()) {
            return Err("chained fixups range exceeds file size".into());
        }
        let d = &file[doff..doff + dsize];
        if d.len() < 28 { return Err("chained fixups too small".into()); }
        let starts_offset = rd32(d, 4) as usize;
        if starts_offset + 4 > d.len() { return Err("bad chained starts offset".into()); }
        let imports = chained_imports(file, doff, dsize)?;
        let seg_count = rd32(d, starts_offset) as usize;
        for si in 0..seg_count {
            // seg_offset[] entries are offsets from the start of the
            // dyld_chained_starts_in_image struct (starts_offset).
            let seg_info_rel = rd32(d, starts_offset + 4 + si * 4) as usize;
            if seg_info_rel == 0 { continue; }
            let seg_info_off = starts_offset + seg_info_rel;
            let s = &d[seg_info_off..];
            let size = rd32(s, 0);
            let page_size = rd16(s, 4) as u64;
            let pointer_format = rd16(s, 6);
            let segment_offset = rd64(s, 8);
            // struct dyld_chained_starts_in_segment: size@0, page_size@4,
            // pointer_format@6, segment_offset@8, max_valid_pointer@16,
            // page_count@20, page_start[]@22.
            let page_count = rd16(s, 20) as usize;
            if size == 0 { continue; }
            if pointer_format != DYLD_CHAINED_PTR_64 && pointer_format != DYLD_CHAINED_PTR_64_OFFSET {
                return Err(format!("unsupported chained pointer_format {pointer_format}"));
            }
            for pi in 0..page_count {
                let page_start = rd16(s, 22 + pi * 2);
                if page_start == DYLD_CHAINED_PTR_START_NONE { continue; }
                // MULTI: a list of chained starts at the end of the page_start array.
                let mut starts = Vec::new();
                if page_start & DYLD_CHAINED_PTR_START_MULTI != 0 {
                    let idx = (page_start & !DYLD_CHAINED_PTR_START_MULTI) as usize;
                    loop {
                        let v = rd16(s, 22 + idx * 2);
                        if v == DYLD_CHAINED_PTR_START_NONE { break; }
                        starts.push(v);
                        if starts.len() > 1024 { break; }
                    }
                } else {
                    starts.push(page_start);
                }
                for st in starts {
                    let mut offset = st as u64;
                    let page_va = m.base + slide + segment_offset + pi as u64 * page_size;
                    loop {
                        if offset + 8 > page_size { break; }
                        let loc = (page_va + offset) as *mut u64;
                        let raw = unsafe { loc.read() };
                        let next = (raw >> 51) & 0xfff;
                        if raw >> 63 != 0 {
                            // bind
                            let ordinal = (raw & 0x00ff_ffff) as usize;
                            let addend = (((raw >> 24) & 0xff) as i64) << 56 >> 56;
                            let (lib_ord, weak, name) = imports.get(ordinal).ok_or_else(|| format!("bad import ordinal {ordinal}"))?;
                            // Only weak imports (and weak/weak-lookup ordinals)
                            // may bind to 0; flat-namespace (-2) / main-executable
                            // (-1) ordinal bindings are NOT weak and must resolve.
                            let is_weak_bind = *weak || *lib_ord == -3 || *lib_ord == -4;
                            let addr = match resolve(name) {
                                Some(a) => a,
                                None if is_weak_bind => 0,
                                None => return Err(format!("unresolved symbol {name}")),
                            };
                            unsafe { loc.write((addr as i64 + addend) as u64); }
                        } else {
                            // rebase
                            let target = raw & 0x0000_0fff_ffff_ffff;
                            let new = if pointer_format == DYLD_CHAINED_PTR_64_OFFSET {
                                m.base + slide + target
                            } else {
                                slide + target
                            };
                            unsafe { loc.write(new); }
                        }
                        if next == 0 { break; }
                        offset += next * 4;
                    }
                }
            }
        }
    }

    if m.chained_fixups.is_none() {
        if let Some(di) = m.dyld_info {
            // [rebase_off, rebase_size, bind_off, bind_size, weak_bind_off,
            //  weak_bind_size, lazy_bind_off, lazy_bind_size, export_off, export_size]
            run_rebase_opcodes(file, m, slide, di[0], di[1])?;
            run_bind_opcodes(file, m, slide, di[2], di[3], resolve, false)?;
            run_bind_opcodes(file, m, slide, di[4], di[5], resolve, false)?;
            run_bind_opcodes(file, m, slide, di[6], di[7], resolve, true)?;
        }
    }

    let mut exports = HashMap::new();
    for (name, addr) in parse_exports(file, m)? {
        exports.insert(name, m.base + slide + addr);
    }
    for (name, value) in take_absolute_exports() {
        exports.insert(name, value);
    }
    Ok(exports)
}

/// Map the image at `base + slide` and bind imports using `resolve`.
/// `resolve(symbol)` returns the address of the symbol, or None.
pub fn load_image(
    file: &[u8],
    slide: u64,
    resolve: &dyn Fn(&str) -> Option<u64>,
) -> Result<Image, String> {
    let (m, mapped) = map_image(file, slide)?;
    let exports = apply_fixups(file, &m, slide, resolve)?;
    Ok(Image { macho: m, mapped, slide, exports })
}

/// Map the image at its preferred vmaddr (slide 0) and bind imports using `resolve`.
pub fn load_in_process(
    file: &[u8],
    resolve: &dyn Fn(&str) -> Option<u64>,
) -> Result<Image, String> {
    load_image(file, 0, resolve)
}

/// Run an image's initializers (`__TEXT,__init_offsets`: an array of 32-bit
/// offsets from __TEXT, each pointing at a void(void) initializer). The
/// section lives in __TEXT and may be non-zero-init in the file, so read the
/// offsets from the mapped image.
pub fn run_init_offsets(file: &[u8], m: &MachO, slide: u64) -> Result<usize, String> {
    let _ = file;
    let mut count = 0usize;
    if let Some(sec) = m.section("__TEXT", "__init_offsets") {
        if sec.size > 0 {
            let n = (sec.size / 4) as usize;
            for i in 0..n {
                let off = unsafe { *((sec.addr + slide + (i as u64) * 4) as *const u32) } as u64;
                if off == 0 { continue; }
                let f: extern "C" fn() = unsafe { core::mem::transmute((m.base + slide + off) as *const ()) };
                f();
                count += 1;
            }
        }
    }
    // C/C++ static constructors live in __DATA,__mod_init_func (array of
    // function pointers). Darwin's dyld runs them before dylib initializers.
    for seg in ["__DATA", "__DATA_CONST"] {
        if let Some(sec) = m.section(seg, "__mod_init_func") {
            if sec.size == 0 { continue; }
            let n = (sec.size / 8) as usize;
            for i in 0..n {
                let fp = unsafe { *((sec.addr + slide + (i as u64) * 8) as *const u64) };
                if fp == 0 { continue; }
                let f: extern "C" fn() = unsafe { core::mem::transmute(fp as *const ()) };
                f();
                count += 1;
            }
        }
    }
    Ok(count)
}

/// Run the image: call its entry point (LC_MAIN) and return its return value.
pub fn run_in_process(img: &Image) -> i64 {
    let entry = img.macho.entry.expect("no entry point");
    let f: extern "C" fn() -> i64 = unsafe { core::mem::transmute(entry as *const ()) };
    f()
}

/// Symbol table helper for building a resolver from a name->addr map.
pub fn resolver<'a>(syms: &'a HashMap<String, u64>) -> impl Fn(&str) -> Option<u64> + 'a {
    move |name: &str| {
        if let Some(&a) = syms.get(name) { return Some(a); }
        // Mach-O C symbols have a leading underscore; also try without it.
        if let Some(rest) = name.strip_prefix('_') {
            if let Some(&a) = syms.get(rest) { return Some(a); }
        } else {
            let with = format!("_{name}");
            if let Some(&a) = syms.get(&with) { return Some(a); }
        }
        None
    }
}
