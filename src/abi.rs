//! abi — darwinserver's seL4 mechanism layer (mirrors unixulator's
//! `src/abi.rs`, scoped to what the Darwin personality needs).
//!
//! The server is a Darwin-ABI kernel in ring 3: it owns guest VSpaces, TCBs
//! and Frame caps, receives guest syscalls/faults as fault-endpoint messages,
//! and manages per-process address spaces.  This module is the thin boundary
//! over `easyrt` / `easy-svc::caps` / `easy-abirt` for those seL4 primitives:
//!   * Frame retype (`Untyped_Retype(OT_X86_4K)`) and VSpace creation
//!     (`OT_X64_PML4` + ASID) from the RAM untypeds granted by `init`;
//!   * `Page_Map` with the explicit PageTable path (`Frame_Map` →
//!     `FailedLookup` → retype PageTable → map table → retry), because seL4
//!     never allocates intermediate page tables implicitly;
//!   * per-mapping Frame-cap duplicates (`cnode_copy`) with a VA→dup table so
//!     `vspace_protect` can remap the same frame with new rights;
//!   * the `easy_abirt::GuestBackend` implementation (`DarwinBackend`) that
//!     the shared runtime uses for console/clock/frames/VSpaces.
use alloc::collections::BTreeMap;
use alloc::vec::Vec;
use easyrt as rt;
use easy_svc::{caps, startup};

/// Legacy capability rights bits used by the ABI layer (same as unixulator).
pub const CAP_READ: u8 = 1 << 0;
pub const CAP_WRITE: u8 = 1 << 1;
pub const CAP_GRANT: u8 = 1 << 2;
pub const CAP_SEND: u8 = 1 << 3;
pub const CAP_RECV: u8 = 1 << 4;
pub const CAP_EXEC: u8 = 1 << 5;

pub const VM_PROT_READ: u32 = 1;
pub const VM_PROT_WRITE: u32 = 2;
pub const VM_PROT_EXECUTE: u32 = 4;

/// Server-owned VA window for self-mapping guest frames (`map_frame`).
const SELF_VA_BASE: u64 = 0x7100_0000_0000;

/// Slot allocation/recycling lives in `easy_abirt::slot` (shared with the
/// other lators; free list over `easy_svc::caps::alloc_slot`, keeping the
/// reserved receive slots free).
pub fn slot_alloc() -> u64 { easy_abirt::slot::alloc() }
pub fn slot_free(slot: u64) { easy_abirt::slot::free(slot) }

struct State {
    ut_list: Vec<u64>,
    /// (vspace_slot, va) -> (dup_cap_slot, source_frame_slot)
    vmaps: BTreeMap<(u64, u64), (u64, u64)>,
    /// source frame slot -> (server VA, dup cap)
    self_maps: BTreeMap<u64, (u64, u64)>,
    self_va_next: u64,
    frames_created: u64,
    maps_done: u64,
    protects_done: u64,
}

static mut STATE: Option<State> = None;

fn st() -> &'static mut State {
    unsafe {
        if STATE.is_none() {
            STATE = Some(State {
                ut_list: Vec::new(),
                vmaps: BTreeMap::new(),
                self_maps: BTreeMap::new(),
                self_va_next: SELF_VA_BASE,
                frames_created: 0,
                maps_done: 0,
                protects_done: 0,
            });
        }
        STATE.as_mut().unwrap()
    }
}

/// Discover the RAM untypeds granted by `init` (startup page cap slots whose
/// seL4 kind is 2 = untyped) plus BootInfo's primary untyped.  Must run before
/// any Frame/VSpace creation.
pub fn compat_init() {
    let s = st();
    let kind_at = |sl: u64| -> u64 { unsafe { rt::debug_cap_identify(sl) } };
    let mut list: Vec<u64> = Vec::new();
    let mut push = |u: u64| { if u != 0 && !list.contains(&u) { list.push(u); } };
    push(caps::boot_untyped());
    // init installs each declared requirement at CNode slot 16 + requires
    // index; the startup page lists the granted caps (compacted).  Identify
    // untypeds by cap kind.
    for sl in 16u64..96 {
        if kind_at(sl) == 2 { push(sl); }
    }
    if let Some((_, _, ncaps)) = easy_svc::startup::header() {
        for i in 0..ncaps.min(easy_svc::startup::MAX_CAPS) {
            if let Some(sl) = easy_svc::startup::cap_slot(i) {
                if sl != 0 && kind_at(sl) == 2 { push(sl); }
            }
        }
    }
    let (bl, bn) = caps::untyped_list();
    for i in 0..bn { push(bl[i].0); }
    s.ut_list = list;
    // Keep slot 128 free for easy-alloc's memmgr receive slot.
    unsafe { caps::bump_slot_allocator(129); }
    // Heap growth: hand easy-alloc the memmgr endpoint (IF_MEMMGR, startup
    // slot 5) and one untyped for its explicit PageTables (slot 4).
    let mem_slot = startup::cap_slot(5).unwrap_or(0);
    let pt_slot = startup::cap_slot(4).unwrap_or(0);
    if pt_slot != 0 { st().ut_list.retain(|&u| u != pt_slot); }
    easy_alloc::init_memmgr(mem_slot, pt_slot);
    // Pre-grow the heap so the server starts with a few large arenas (same
    // reasoning as unixulator: memmgr caps leases at 128).
    let target: usize = 8 * 1024 * 1024;
    let mut hold: Vec<Vec<u8>> = Vec::new();
    for _ in 0..8 {
        if easy_alloc::grow_bytes() >= target { break; }
        let mut v: Vec<u8> = Vec::new();
        if v.try_reserve_exact(4 * 1024 * 1024).is_err() { break; }
        hold.push(v);
    }
    drop(hold);
}

fn uts() -> Vec<u64> { st().ut_list.clone() }

fn ty_4k() -> u64 { rt::OT_X86_4K }
fn ty_pml4() -> (u64, u64) { (rt::OT_X64_PML4, 12) }

/// Retype one object from the first granted untyped that has room.
fn create_any(ty: u64, bits: u64) -> Result<u64, rt::Error> {
    let slot = unsafe { slot_alloc() };
    let mut last = rt::Error::NotEnoughMemory;
    for u in uts() {
        if u == 0 { continue; }
        match unsafe { rt::untyped_retype(u, ty, bits, rt::SELF_CNODE, 0, 0, slot, 1) } {
            Ok(()) => return Ok(slot),
            Err(er) => last = er,
        }
    }
    let _ = unsafe { slot_free(slot) };
    Err(last)
}

fn retype_n(ty: u64, bits: u64, dest: u64, n: u64) -> bool {
    for u in uts() {
        if u == 0 { continue; }
        if unsafe { rt::untyped_retype(u, ty, bits, rt::SELF_CNODE, 0, 0, dest, n) }.is_ok() { return true; }
    }
    false
}

fn pt_type_for_level(level: u8) -> u64 {
    match level { 1 => rt::OT_X86_PDPT, 2 => rt::OT_X86_PAGE_DIRECTORY, _ => rt::OT_X86_PAGE_TABLE }
}
fn pt_map_label(level: u8) -> u32 {
    match level {
        1 => rt::arch_labels::INV_X86PDPTMAP,
        2 => rt::arch_labels::INV_X86PAGEDIRECTORYMAP,
        _ => rt::arch_labels::INV_X86PAGETABLEMAP,
    }
}

/// `Page_Map` with the explicit PageTable path (seL4 never allocates
/// intermediate tables implicitly): map first; on `FailedLookup` retype the
/// next level's table and map it, then retry.
fn frame_map_any(frame: u64, vspace: u64, vaddr: u64, rights: u64, attrs: u64) -> Result<(), rt::Error> {
    let mut last = Ok(());
    for attempt in 0..4u8 {
        match unsafe { rt::frame_map(frame, vspace, vaddr, rights, attrs) } {
            Ok(()) => return Ok(()),
            Err(rt::Error::FailedLookup) => {
                last = Err(rt::Error::FailedLookup);
                let level = (attempt + 1).min(3);
                let ty = pt_type_for_level(level);
                match create_any(ty, 12) {
                    Ok(pt) => {
                        let label = pt_map_label(level);
                        if let Err(_er) = unsafe { rt::invoke(pt, label, &[vaddr, 0], &[vspace]) } {
                            let _ = unsafe { slot_free(pt) };
                        }
                    }
                    Err(_) => return last,
                }
            }
            Err(e) => return Err(e),
        }
    }
    last
}

fn dup_frame_cap(frame: u64) -> Option<u64> {
    let dest = unsafe { slot_alloc() };
    unsafe {
        rt::cnode_copy(dest, rt::ROOT_DEPTH as u64, rt::SELF_CNODE, frame, rt::ROOT_DEPTH as u64,
                       rt::CAP_ALL_RIGHTS, rt::SELF_CNODE).ok()?;
    }
    Some(dest)
}

fn rights_word(rights: u8) -> u64 {
    // easyrt legacy rights: P_READ=1, P_WRITE=2, P_USER=4, P_EXEC=8.
    let mut w = 0u64;
    if rights & CAP_READ != 0 { w |= rt::CAP_READ; }
    if rights & CAP_WRITE != 0 { w |= rt::CAP_WRITE; }
    if rights & CAP_EXEC != 0 { w |= rt::CAP_READ; } // x86 exec needs the read right
    w
}

/// Retype one 4 KiB Frame from the granted untypeds.
pub fn frame_create() -> Option<usize> {
    let r = create_any(ty_4k(), 12).ok()?;
    st().frames_created += 1;
    Some(r as usize)
}

/// Retype a child VSpace root (`OT_X64_PML4`) and assign an ASID.
pub fn vspace_create() -> Option<usize> {
    let (ty, bits) = ty_pml4();
    let v = create_any(ty, bits).ok()?;
    if unsafe { caps::assign_asid(v) }.is_err() {
        let _ = unsafe { slot_free(v) };
        return None;
    }
    Some(v as usize)
}

/// Map `frame` at `va` in `vspace` with `rights`; each mapping uses a fresh
/// duplicate Frame cap (seL4 requires one cap per mapping).
pub fn vspace_map_rights(vspace: usize, frame: usize, va: u64, rights: u8) -> bool {
    let vs = vspace as u64;
    let fr = frame as u64;
    let va = va & !0xfff;
    let s = st();
    if let Some(&(dup, src)) = s.vmaps.get(&(vs, va)) {
        if src == fr {
            return unsafe { frame_map_any(dup, vs, va, rights_word(rights), 0).is_ok() };
        }
        unsafe {
            let _ = rt::frame_unmap(dup);
            let _ = slot_free(dup);
        }
        s.vmaps.remove(&(vs, va));
    }
    let dup = match dup_frame_cap(fr) { Some(d) => d, None => return false };
    if unsafe { frame_map_any(dup, vs, va, rights_word(rights), 0) }.is_err() {
        unsafe { let _ = slot_free(dup); }
        return false;
    }
    s.vmaps.insert((vs, va), (dup, fr));
    s.maps_done += 1;
    true
}

/// Change the protection of the mapping at `va` (remaps the same frame cap).
pub fn vspace_protect(vspace: usize, va: u64, rights: u8) -> bool {
    let vs = vspace as u64;
    let va = va & !0xfff;
    if let Some(&(dup, _)) = st().vmaps.get(&(vs, va)) {
        let ok = unsafe { frame_map_any(dup, vs, va, rights_word(rights), 0).is_ok() };
        if ok { st().protects_done += 1; }
        return ok;
    }
    false
}

/// Map a guest Frame into darwinserver's own VSpace (the syscall layer reads
/// and writes guest memory through this alias; the mapping is kept).
pub fn map_frame(slot: usize) -> Option<usize> {
    let frame = slot as u64;
    let s = st();
    if let Some(&(va, _dup)) = s.self_maps.get(&frame) { return Some(va as usize); }
    let dup = dup_frame_cap(frame)?;
    let va = s.self_va_next;
    if unsafe { frame_map_any(dup, rt::SELF_VSPACE, va, rt::CAP_READ_WRITE, 0) }.is_err() {
        unsafe { let _ = slot_free(dup); }
        return None;
    }
    s.self_va_next += 0x1000;
    s.self_maps.insert(frame, (va, dup));
    Some(va as usize)
}

pub fn unmap_frame(slot: usize) -> u64 {
    let frame = slot as u64;
    if let Some((va, dup)) = st().self_maps.remove(&frame) {
        unsafe {
            let _ = rt::frame_unmap(dup);
            let _ = slot_free(dup);
        }
        return va;
    }
    0
}

pub fn stats() -> (u64, u64, u64) {
    let s = st();
    (s.frames_created, s.maps_done, s.protects_done)
}

// ---- easy_abirt::GuestBackend -------------------------------------------------

struct DarwinBackend;

impl easy_abirt::GuestBackend for DarwinBackend {
    fn console_write(&self, s: &[u8]) { rt::console_write(s); }
    fn console_put(&self, c: u8) { rt::console_put(c); }
    fn clock_ns(&self) -> u64 { 0 }

    fn map_frame(&self, slot: usize) -> Option<usize> { map_frame(slot) }
    fn unmap_frame(&self, slot: usize) -> u64 { unmap_frame(slot) }
    fn map_shared(&self, slot: usize) -> Option<usize> { map_frame(slot) }

    fn cap_objid(&self, slot: usize) -> Option<u64> { Some(slot as u64) }
    fn cap_delete(&self, slot: usize) { let _ = unsafe { slot_free(slot as u64) }; }
    fn untyped_create(&self, _pages: u64) -> Option<usize> {
        st().ut_list.first().map(|&u| u as usize)
    }
    fn untyped_retype_frame_sized(&self, _untyped: usize, _off: u64, size: u64) -> Option<usize> {
        if size == 4096 { frame_create() } else { None }
    }
    fn untyped_retype_frames(&self, _untyped: usize, _offset: u64, count: u64) -> Option<usize> {
        let n = count.clamp(1, 256);
        let base = unsafe { caps::alloc_slots(n) };
        if retype_n(ty_4k(), 12, base, n) { Some(base as usize) } else { None }
    }
    fn frame_create(&self) -> Option<usize> { frame_create() }

    fn vspace_create(&self) -> Option<usize> { vspace_create() }
    fn vspace_map_rights(&self, vspace: usize, frame: usize, va: u64, rights: u8) -> bool {
        vspace_map_rights(vspace, frame, va, rights)
    }
    fn vspace_map_range(&self, vspace: usize, frames: &[usize], va: u64, rights: u8) -> u64 {
        let mut ok = 0u64;
        for (i, &f) in frames.iter().enumerate() {
            if vspace_map_rights(vspace, f, va + (i as u64) * 0x1000, rights) { ok += 1; } else { break; }
        }
        ok
    }
    fn vspace_unmap_va(&self, vspace: usize, va: u64) -> bool {
        let vs = vspace as u64;
        let va = va & !0xfff;
        if let Some((dup, _)) = st().vmaps.remove(&(vs, va)) {
            unsafe {
                let _ = rt::frame_unmap(dup);
                let _ = slot_free(dup);
            }
            return true;
        }
        false
    }
    fn vspace_unmap_range(&self, vspace: usize, va: u64, count: u64) -> u64 {
        let mut n = 0u64;
        for i in 0..count { if <Self as easy_abirt::GuestBackend>::vspace_unmap_va(self, vspace, va + i * 0x1000) { n += 1; } }
        n
    }
    fn vspace_protect(&self, vspace: usize, va: u64, rights: u8) -> bool {
        vspace_protect(vspace, va, rights)
    }
}

static DARWIN_BACKEND: DarwinBackend = DarwinBackend;

/// Register darwinserver's mechanism backend with `easy-abirt`.
pub fn init_abirt_backend() { easy_abirt::set_backend(&DARWIN_BACKEND); }
