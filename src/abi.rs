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

#[derive(Clone, Copy)]
pub struct TaskRec {
    pub tid: u64,
    pub tcb: u64,
    pub sc: u64,
    pub cnode: u64,
    pub ipc_frame: u64,
    pub vspace: u64,
    pub fault_cap: u64,
    pub tls: u64,
}

/// Guest IPC buffer VA (same convention as unixulator's GUEST_IPC_BUF_VA).
pub const GUEST_IPC_BUF_VA: u64 = 0x80_3000_0000;
pub const TASK_PRIO: u64 = 100;

struct State {
    ut_list: Vec<u64>,
    tasks: Vec<TaskRec>,
    next_tid: u64,
    cur_reply: u64,
    reply_pool: Vec<u64>,
    cur_badge: u64,
    cur_is_fault: bool,
    has_fault_regs: bool,
    fault_regs: [u64; 18],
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
                tasks: Vec::new(),
                next_tid: 0,
                cur_reply: 0,
                reply_pool: Vec::new(),
                cur_badge: 0,
                cur_is_fault: false,
                has_fault_regs: false,
                fault_regs: [0; 18],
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
    // Heap growth: hand easy-alloc the memmgr endpoint (IF_MEMMGR) and one
    // untyped for its explicit PageTables.  Requirements order in
    // qemu_darwin.ncl: own_ep, own_reply, IF_FS_OPEN, untyped27, untyped26,
    // untyped24(pt), IF_MEMMGR -> startup indices 3,4,5,6.
    let mem_slot = startup::cap_slot(7).unwrap_or(0);
    let pt_slot = startup::cap_slot(6).unwrap_or(0);
    if pt_slot != 0 { st().ut_list.retain(|&u| u != pt_slot); }
    easy_alloc::init_memmgr(mem_slot, pt_slot);
    // Pre-grow the heap so the server starts with a few large arenas (same
    // reasoning as unixulator: memmgr caps leases at 128).
    // The child root CNode has 65536 slots; each 4 KiB heap frame consumes
    // one slot (easy-alloc reserves contiguous raw slots for its chunks).
    // Pre-grow only ~96 MiB (24k slots) and let on-demand growth cover the
    // rest so the large Swift/Foundation dylib mappings still have slots.
    let target: usize = 160 * 1024 * 1024;
    let mut hold: Vec<Vec<u8>> = Vec::new();
    for _ in 0..64 {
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
    // When mapping into our own VSpace (the in-process Swift/Foundation path)
    // the Frame cap itself can be mapped directly: seL4 only requires a
    // separate cap per *mapping*, and we never map the same frame twice into
    // SELF_VSPACE.  This halves the CNode slot usage for large dylib sets
    // (the 65536-slot root CNode otherwise runs out for UI frameworks).
    let direct = vs == rt::SELF_VSPACE as u64;
    let dup = if direct { fr } else {
        match dup_frame_cap(fr) { Some(d) => d, None => return false }
    };
    if unsafe { frame_map_any(dup, vs, va, rights_word(rights), 0) }.is_err() {
        if !direct { unsafe { let _ = slot_free(dup); } }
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

/// Spawn a real kernel thread (seL4 root-task style: TCB + SchedContext +
/// IPC buffer frame retyped from the server's RAM untypeds) that runs
/// `entry(arg)` on its own 128 KiB stack and shares our CSpace and VSpace.
/// Used by hostlibc's `pthread_create` (libDispatch workers, libswift's
/// pthread-based concurrency).
pub fn spawn_thread(entry: u64, arg: u64, stack_top: u64, ipb_va: u64) -> Option<u64> {
    unsafe {
        let tcb = match create_any(rt::OT_TCB, 0) { Ok(v) => v, Err(e) => { crate::puts(b"[thr] tcb fail "); crate::putn(e as u64); crate::puts(b"\n"); return None; } };
        let sc = match create_any(rt::OT_SCHED_CONTEXT, 7) { Ok(v) => v, Err(e) => { crate::puts(b"[thr] sc fail "); crate::putn(e as u64); crate::puts(b"\n"); let _ = slot_free(tcb); return None; } };
        let ipb = match create_any(ty_4k(), 12) { Ok(v) => v, Err(e) => { crate::puts(b"[thr] ipb fail "); crate::putn(e as u64); crate::puts(b"\n"); let _ = slot_free(tcb); let _ = slot_free(sc); return None; } };
        if !vspace_map_rights(rt::SELF_VSPACE as usize, ipb as usize, ipb_va, CAP_READ | CAP_WRITE) {
            crate::puts(b"[thr] map ipb fail\n");
            let _ = slot_free(tcb); let _ = slot_free(sc); let _ = slot_free(ipb);
            return None;
        }
        unsafe { core::ptr::write_bytes(ipb_va as *mut u8, 0, 4096); }
        if let Err(e) = rt::tcb_configure(tcb, rt::SELF_CNODE, 0, rt::SELF_VSPACE, 0, ipb_va, ipb) {
            crate::puts(b"[thr] tcb_configure fail "); crate::putn(e as u64); crate::puts(b"\n");
            let _ = slot_free(tcb); let _ = slot_free(sc); let _ = slot_free(ipb); return None;
        }
        if let Err(e) = rt::tcb_set_sched_params(tcb, rt::SELF_TCB, 100, 100, sc, 0) {
            crate::puts(b"[thr] sched_params fail "); crate::putn(e as u64); crate::puts(b"\n");
            let _ = slot_free(tcb); let _ = slot_free(sc); let _ = slot_free(ipb); return None;
        }
        // x86_64 UserContext order: [FaultIP, RSP, RFLAGS, ..., RDI] (9 words)
        #[cfg(target_arch = "x86_64")]
        let regs: [u64; 9] = [entry, stack_top, 0x202, 0, 0, 0, 0, 0, arg];
        #[cfg(target_arch = "aarch64")]
        let regs: [u64; 4] = [entry, stack_top, 0, arg];
        #[cfg(target_arch = "riscv64")]
        let regs: [u64; 17] = { let mut r = [0u64; 17]; r[0] = entry; r[2] = stack_top; r[16] = arg; r };
        if rt::tcb_write_registers(tcb, false, regs.len() as u64, &regs).is_err() {
            let _ = slot_free(tcb); let _ = slot_free(sc); let _ = slot_free(ipb); return None;
        }
        if rt::tcb_resume(tcb).is_err() {
            let _ = slot_free(tcb); let _ = slot_free(sc); let _ = slot_free(ipb); return None;
        }
        Some(tcb)
    }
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


// ---- tasks / TCBs / fault endpoint (mirrors unixulator's src/abi.rs) --------

pub fn create_endpoint(_rights: u8) -> Option<usize> {
    create_any(rt::OT_ENDPOINT, 4).ok().map(|s| s as usize)
}
pub fn cap_objid(slot: usize) -> Option<u64> { Some(slot as u64) }

pub fn find_task(tid: u64) -> Option<TaskRec> { st().tasks.iter().find(|t| t.tid == tid).copied() }

/// Create a guest TCB in `vspace_slot` with its own CNode/SC/IPC buffer frame
/// and the initial register context (entry, stack_top, arg).
pub fn create_task_in_vspace(vspace_slot: usize, entry: u64, stack_top: u64, arg: u64) -> Option<usize> {
    unsafe {
        let tcb = match create_any(rt::OT_TCB, 0) { Ok(v) => v, Err(_) => { crate::puts(b"[abi] tcb retype failed\n"); return None; } };
        let sc = match create_any(rt::OT_SCHED_CONTEXT, 7) { Ok(v) => v, Err(_) => { crate::puts(b"[abi] sc retype failed\n"); return None; } };
        let cnode = match create_any(rt::OT_CAP_TABLE, 12) { Ok(v) => v, Err(_) => { crate::puts(b"[abi] cnode retype failed\n"); return None; } };
        let ipc_frame = match create_any(rt::OT_X86_4K, 12) { Ok(v) => v, Err(_) => { crate::puts(b"[abi] ipcframe retype failed\n"); return None; } };
        let _ = caps::configure_sc(sc, 100, 100);
        if let Some(dup) = dup_frame_cap(ipc_frame) {
            if frame_map_any(dup, vspace_slot as u64, GUEST_IPC_BUF_VA, rt::CAP_READ_WRITE, 0).is_err() {
                let _ = slot_free(dup);
                return None;
            }
        }
        // Guest CSpace: our own root CNode cap (SELF_CNODE, slot 2, the
        // guarded root installed by init).  Passing SELF_CNODE hands the child
        // the full CSpace so it can reach hostlibc/objc caps (and depth-64
        // CNode lookups resolve exactly like the server's own CPtrs).
        if rt::tcb_configure(tcb, rt::SELF_CNODE, 0, vspace_slot as u64, 0, GUEST_IPC_BUF_VA, ipc_frame).is_err() {
            crate::puts(b"[abi] tcb_configure failed\n"); return None;
        }
        if rt::tcb_set_sched_params(tcb, rt::SELF_TCB, TASK_PRIO, TASK_PRIO, sc, 0).is_err() {
            crate::puts(b"[abi] tcb_set_sched_params failed\n"); return None;
        }
        // Logical context: 0=FaultIP(entry), 1=SP, 2=FLAGS, 6=RDX, 8=RDI.
        let mut l = [0u64; 18];
        l[0] = entry; l[1] = stack_top; l[2] = 0x202;
        l[6] = arg; l[8] = arg;
        if rt::tcb_write_registers(tcb, false, 18, &l).is_err() { return None; }
        let s = st();
        s.next_tid += 1;
        let tid = s.next_tid;
        s.tasks.push(TaskRec { tid, tcb, sc, cnode, ipc_frame, vspace: vspace_slot as u64, fault_cap: 0, tls: 0 });
        Some(tid as usize)
    }
}

pub fn set_fault_endpoint(child: usize, ep_slot: Option<usize>) -> bool {
    let idx = match st().tasks.iter().position(|t| t.tid == child as u64) { Some(i) => i, None => return false };
    let rec = st().tasks[idx];
    let Ok(tcb) = rt::safe::Tcb::from_slot_borrowed(rec.tcb) else { return false; };
    let Ok(sc) = rt::safe::SchedContext::from_slot_borrowed(rec.sc) else { return false; };
    let auth = rt::safe::Tcb::self_tcb();
    let mut minted = 0u64;
    if let Some(ep) = ep_slot {
        let dest = unsafe { slot_alloc() };
        let root = rt::safe::CNode::root_borrowed();
        if root.mint_into(dest, ep as u64, rt::safe::Rights::ALL, rec.tid).is_err() { return false; }
        minted = dest;
    }
    let fault_ep = if minted != 0 {
        match rt::safe::Endpoint::borrow_slot(minted) {
            Ok(e) => Some(e),
            Err(_) => { let _ = unsafe { slot_free(minted) }; return false; }
        }
    } else { None };
    if tcb.set_fault_endpoint(&auth, &sc, TASK_PRIO, TASK_PRIO, fault_ep.as_ref()).is_err() {
        if minted != 0 { let _ = unsafe { slot_free(minted) }; }
        return false;
    }
    if rec.fault_cap != 0 { let _ = unsafe { slot_free(rec.fault_cap) }; }
    st().tasks[idx].fault_cap = minted;
    true
}

pub fn set_delegate(tid: usize, on: bool) -> bool {
    let rec = match find_task(tid as u64) { Some(r) => r, None => return false };
    unsafe { rt::tcb_set_syscall_delegate(rec.tcb, on).is_ok() }
}

pub fn start_task(tid: usize) -> bool {
    match find_task(tid as u64) { Some(r) => unsafe { rt::tcb_resume(r.tcb).is_ok() }, None => false }
}

pub fn task_kill(tid: usize) -> bool {
    let idx = match st().tasks.iter().position(|t| t.tid == tid as u64) { Some(i) => i, None => return false };
    let rec = st().tasks.remove(idx);
    unsafe {
        let _ = rt::tcb_suspend(rec.tcb);
        let _ = slot_free(rec.tcb);
        let _ = slot_free(rec.cnode);
        let _ = slot_free(rec.ipc_frame);
        let _ = slot_free(rec.sc);
        if rec.fault_cap != 0 { let _ = slot_free(rec.fault_cap); }
    }
    true
}

// ---- fault-endpoint IPC loop ------------------------------------------------

const FAULT_SYSCALL: u64 = 3;
const FAULT_VM: u64 = 1;
const FAULT_USER: u64 = 2;

fn take_reply() -> u64 {
    let s = st();
    if let Some(c) = s.reply_pool.pop() { c } else { unsafe { create_any(rt::OT_REPLY, 5).unwrap_or(0) } }
}
fn put_reply(c: u64) { if c != 0 { st().reply_pool.push(c); } }

unsafe fn decode_msg(info: u64, badge: u64, mr: [u64; 4], out: &mut [u64]) -> usize {
    let label = rt::mi_label(info);
    let len = rt::mi_length(info) as usize;
    let mut w = [0u64; 32];
    let n = len.min(32);
    for i in 0..n { w[i] = if i < 4 { mr[i] } else { rt::ipc_buf_get(rt::IPC_W_MSG + i) }; }
    let s = st();
    s.cur_badge = badge;
    if label == rt::FAULT_UNKNOWN_SYSCALL && n >= 19 {
        s.cur_is_fault = true;
        s.fault_regs.copy_from_slice(&w[..18]);
        s.has_fault_regs = true;
        out[0] = FAULT_SYSCALL;
        out[1] = 0;
        out[2] = w[15]; // saved RIP
        out[3] = 0;
        return 4.min(out.len());
    }
    s.has_fault_regs = false;
    if label == rt::FAULT_VM && n >= 4 {
        s.cur_is_fault = true;
        out[0] = FAULT_VM;
        out[1] = w[1]; // addr
        out[2] = w[0]; // ip
        out[3] = w[3]; // fsr (x86 error code)
        return 4.min(out.len());
    }
    if label == rt::FAULT_USER_EXCEPTION && n >= 5 {
        s.cur_is_fault = true;
        out[0] = FAULT_USER;
        out[1] = w[3]; // exception vector
        out[2] = w[0]; // ip
        out[3] = w[4]; // code
        return 4.min(out.len());
    }
    if label == rt::FAULT_CAP && n >= 4 {
        s.cur_is_fault = true;
        out[0] = FAULT_SYSCALL;
        out[1] = 0;
        out[2] = w[0];
        out[3] = 0;
        return 4.min(out.len());
    }
    s.cur_is_fault = false;
    let m = out.len().min(n);
    out[..m].copy_from_slice(&w[..m]);
    m
}

pub fn recvv(ep: u64, out: &mut [u64]) -> usize {
    let rc = take_reply();
    if rc == 0 { return usize::MAX; }
    let o = unsafe { rt::syscall_raw(rt::SYS_RECV, ep, 0, [0; 4], rc, 0) };
    st().cur_reply = rc;
    unsafe { decode_msg(o.info, o.cap, o.mr, out) }
}

pub fn msg_badge() -> u64 { st().cur_badge }

pub fn reply(word: u64) -> bool {
    st().has_fault_regs = false;
    let rc = match { let s = st(); let c = s.cur_reply; s.cur_reply = 0; c } {
        c if c != 0 => c, _ => return false,
    };
    let is_fault = st().cur_is_fault;
    unsafe {
        if is_fault { rt::reply_send(rc, rt::mi_new(0, 0, 0, 0), &[], &[]); }
        else { rt::reply_send(rc, rt::mi_new(0, 0, 0, 1), &[word], &[]); }
    }
    put_reply(rc);
    true
}

pub fn read_regs(tid: usize, out: &mut [u64]) -> Option<usize> {
    let rec = find_task(tid as u64)?;
    let Ok(t) = rt::safe::Tcb::from_slot_borrowed(rec.tcb) else { return None; };
    let mut ctx = [0u64; 36];
    let n = out.len().min(18);
    match t.read_registers(&mut ctx[..n.max(20)]) {
        Ok(cnt) if cnt > 0 => {
            let mut l = [0u64; 18];
            for i in 0..n.min(18) { l[i] = ctx[i]; }
            let o = easy_abirt::ctx::logical_to_old(&l);
            let m = out.len().min(o.len());
            out[..m].copy_from_slice(&o[..m]);
            Some(m)
        }
        _ => None,
    }
}

pub fn write_regs(tid: usize, words: &[u64]) -> Option<usize> {
    let rec = find_task(tid as u64)?;
    let l = easy_abirt::ctx::old_to_logical(words);
    let t = rt::safe::Tcb::from_slot_borrowed(rec.tcb).ok()?;
    t.write_registers(&l, false).ok()?;
    Some(words.len().min(22))
}

/// Take the register context captured from the last UnknownSyscall fault.
pub fn take_fault_regs() -> Option<[u64; 18]> {
    let s = st();
    if !s.has_fault_regs { return None; }
    Some(s.fault_regs)
}


/// Reply with the full 18-word SYSCALL_MSG_CTX register context (delegated
/// syscall path): `SYS_REPLY_RECV` with MRs = ctx[0..4] and the rest in the
/// IPC buffer (`IPC_W_MSG + 4..18`), matching the kernel's handleFaultReply.
/// `ctx` is in SYSCALL_MSG_CTX order (see easy_abirt::ctx::old_to_sysctx).
pub fn reply_regs(ctx: &[u64; 18], word: u64) -> bool {
    let s = st();
    let is_fault = s.cur_is_fault;
    s.has_fault_regs = false;
    let rc = match { let c = s.cur_reply; s.cur_reply = 0; c } { c if c != 0 => c, _ => return false };
    unsafe {
        if is_fault {
            let info = rt::mi_new(0, 0, 0, 18);
            rt::ipc_buf_set(rt::IPC_W_TAG, info);
            for i in 0..18 { rt::ipc_buf_set(rt::IPC_W_MSG + i, ctx[i]); }
            rt::reply_send(rc, info, &[ctx[0], ctx[1], ctx[2], ctx[3]], &[]);
        } else {
            let info = rt::mi_new(0, 0, 0, 1);
            rt::ipc_buf_set(rt::IPC_W_TAG, info);
            rt::ipc_buf_set(rt::IPC_W_MSG, word);
            rt::reply_send(rc, info, &[word, 0, 0, 0], &[]);
        }
    }
    put_reply(rc);
    true
}
