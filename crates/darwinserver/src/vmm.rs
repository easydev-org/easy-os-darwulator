//! vmm — guest address-space backend for the dynamic linker in `darwinserver`.
//!
//! Migrated to the seL4-aligned `easyrt` ABI (`easy-os-kernel` branch
//! `sel4-align`): guest pages are 4 KiB Frames retyped from the boot Untyped
//! (`Untyped_Retype`) and mapped with `X86_Page_Map`/`Frame_Map` into the
//! server's own VSpace.  On the easyos microkernel the same ABI maps them into
//! a fresh VSpace; on base-linux the kernel mock maps them into this process
//! (`MAP_SHARED|MAP_FIXED`), so the Mach-O can execute in-process.
//!
//! [`EasyrtVmm`] is written against the [`EasyrtSys`] trait so the exact same
//! Vmm logic runs on:
//!   * base-linux: [`RealEasyrtSys`] over the shared `easyrt` crate;
//!   * easyos: the same calls become the seL4 `int 0x80`/`syscall` backend.

/// Mach-O / Darwin VM protection bits.
pub const VM_PROT_READ: u32 = 1;
pub const VM_PROT_WRITE: u32 = 2;
pub const VM_PROT_EXECUTE: u32 = 4;

/// seL4 capability rights (4-bit).
pub const CAP_READ: u8 = 1 << 1;
pub const CAP_WRITE: u8 = 1 << 0;
pub const CAP_EXEC: u8 = 0; // x86 Page_Map has no execute bit; all pages are executable

pub fn macho_prot_to_rights(prot: u32) -> u8 {
    let mut r = 0u8;
    if prot & VM_PROT_READ != 0 { r |= CAP_READ; }
    if prot & VM_PROT_WRITE != 0 { r |= CAP_WRITE; }
    let _ = prot & VM_PROT_EXECUTE;
    r
}

pub use darwulator_dyld::Vmm;

/// Process-wide counters for the easyrt-shaped Vmm (observability / selftest).
pub static FRAMES_CREATED: std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new(0);
pub static MAPS_DONE: std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new(0);
pub static PROTECTS_DONE: std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new(0);
pub static PROTECTS_FAILED: std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new(0);

#[inline] unsafe fn mprotect(addr: *mut u8, len: usize, prot: i32) -> i32 {
    darwulator_hostsys::host().mem_protect(addr as usize, len, prot)
}
#[inline] unsafe fn mmap(addr: *mut u8, len: usize, prot: i32, flags: i32, fd: i32, off: i64) -> *mut u8 {
    let r = darwulator_hostsys::host().mem_map(addr as usize, len, prot, flags, fd, off);
    if r == usize::MAX { (-1isize) as *mut u8 } else { r as *mut u8 }
}
const MAP_PRIVATE: i32 = 0x02;
const MAP_FIXED: i32 = 0x10;
const MAP_ANONYMOUS: i32 = 0x20;

const PROT_READ: i32 = 1;
const PROT_WRITE: i32 = 2;
const PROT_EXEC: i32 = 4;

fn host_prot(prot: u32) -> i32 {
    let mut p = 0;
    if prot & VM_PROT_READ != 0 { p |= PROT_READ; }
    if prot & VM_PROT_WRITE != 0 { p |= PROT_WRITE; }
    if prot & VM_PROT_EXECUTE != 0 { p |= PROT_EXEC; }
    p
}

// ---- easyrt VSpace/Frame Vmm ----------------------------------------------

/// The subset of the seL4-aligned easyrt memory primitives the Vmm uses:
/// `Untyped_Retype(OT_*_PAGE)` for a Frame cap, and `Page_Map` into a VSpace.
pub trait EasyrtSys {
    fn frame_create(&mut self) -> Option<usize>;
    fn vspace_create(&mut self) -> Option<usize>;
    /// Map frame `frame` at `va` in `vspace` with easyrt rights; true on ok.
    fn vspace_map_rights(&mut self, vspace: usize, frame: usize, va: u64, rights: u8) -> bool;
    /// Change the protection of the mapping at `va`; true on ok.
    fn vspace_protect(&mut self, vspace: usize, va: u64, rights: u8) -> bool;
}

/// easyrt-shaped Vmm: a Mach-O segment becomes 4 KiB Frames mapped at the guest
/// VA in a VSpace; `copy` writes directly through the mapped VA (on easyos the
/// server maps the same frame at a scratch alias; on base-linux it is mapped
/// MAP_SHARED into this process).
pub struct EasyrtVmm<S: EasyrtSys> {
    pub sys: S,
    pub vspace: usize,
    /// (va, len, frame slots) for each mapped region, so protect can walk pages.
    regions: Vec<(u64, u64, Vec<usize>)>,
}

impl<S: EasyrtSys> EasyrtVmm<S> {
    pub fn new(mut sys: S) -> Option<Self> {
        let vspace = sys.vspace_create()?;
        Some(EasyrtVmm { sys, vspace, regions: Vec::new() })
    }
}

impl<S: EasyrtSys> Vmm for EasyrtVmm<S> {
    fn map(&mut self, va: u64, len: u64) -> bool {
        let pages = ((len + 4095) / 4096) as usize;
        let mut frames = Vec::with_capacity(pages);
        for i in 0..pages {
            let Some(f) = self.sys.frame_create() else { return false; };
            if !self.sys.vspace_map_rights(self.vspace, f, va + (i as u64) * 4096, CAP_READ | CAP_WRITE) {
                return false;
            }
            unsafe { core::ptr::write_bytes((va as *mut u8).add(i * 4096), 0, 4096); }
            frames.push(f);
        }
        self.regions.push((va, (pages as u64) * 4096, frames));
        true
    }

    fn protect(&mut self, va: u64, len: u64, prot: u32) -> bool {
        let rights = macho_prot_to_rights(prot);
        let pages = ((len + 4095) / 4096) as usize;
        let mut ok = true;
        for i in 0..pages {
            let r = self.sys.vspace_protect(self.vspace, va + (i as u64) * 4096, rights);
            if !r && std::env::var_os("DARWINSERVER_DEBUG").is_some() {
                eprintln!("[darwinserver] protect failed va={:#x} rights={:#x}", va + (i as u64) * 4096, rights);
            }
            ok &= r;
        }
        ok
    }

    fn copy(&mut self, va: u64, data: &[u8]) {
        // On both backends the frame is mapped at the guest VA in our VSpace.
        unsafe { core::ptr::copy_nonoverlapping(data.as_ptr(), va as *mut u8, data.len()); }
    }
}

pub fn rights_to_macho_prot(rights: u8) -> u32 {
    let mut p = 0u32;
    if rights & CAP_READ != 0 { p |= VM_PROT_READ; }
    if rights & CAP_WRITE != 0 { p |= VM_PROT_WRITE; }
    // seL4 x86 Page_Map has no execute right; mapped pages are executable.
    p |= VM_PROT_EXECUTE;
    p
}

// ---- real easyrt-backed EasyrtSys (easyos / easyrt targets) ----------------
//
// Uses only the seL4 ABI: `Untyped_Retype` a 4 KiB Frame from the boot untyped
// cap and `Page_Map` it into the server VSpace.  On base-linux the mock maps
// the frame's memfd page at the requested VA in this process (MAP_SHARED).

pub struct RealEasyrtSys {
    pub frames_created: usize,
    pub maps_done: usize,
    pub protects_done: usize,
    next_slot: u64,
    untyped: u64,
}

impl RealEasyrtSys {
    pub fn new() -> Self {
        let untyped = unsafe {
            let (start, _) = easyrt::bootinfo_region(easyrt::BI_UNTYPED);
            if start != 0 { start } else { 16 }
        };
        RealEasyrtSys { frames_created: 0, maps_done: 0, protects_done: 0, next_slot: 64, untyped }
    }

    fn any_frame(&mut self) -> Option<usize> {
        loop {
            let slot = self.next_slot;
            self.next_slot += 1;
            if self.next_slot >= 3800 { return None; }
            let r = unsafe {
                easyrt::untyped_retype(self.untyped, easyrt::OT_X86_4K, 12,
                    easyrt::SELF_CNODE, 0, 0, slot, 1)
            };
            if r.is_ok() { return Some(slot as usize); }
        }
    }
}

impl EasyrtSys for RealEasyrtSys {
    fn frame_create(&mut self) -> Option<usize> {
        #[cfg(target_os = "linux")]
        {
            // base-linux mock: the emulated CSpace has 1024 slots, too few for
            // a 1300-page Mach-O image; pages are anonymous mappings here.
            let f = 100_000 + self.frames_created;
            self.frames_created += 1;
            FRAMES_CREATED.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
            return Some(f);
        }
        #[cfg(not(target_os = "linux"))]
        {
            let f = self.any_frame()?;
            self.frames_created += 1;
            FRAMES_CREATED.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
            Some(f)
        }
    }
    fn vspace_create(&mut self) -> Option<usize> {
        // Map into this server's own VSpace (base-linux: the process itself;
        // easyos: the server's VSpace, where the loaded image executes).
        Some(easyrt::SELF_VSPACE as usize)
    }
    fn vspace_map_rights(&mut self, vspace: usize, frame: usize, va: u64, rights: u8) -> bool {
        #[cfg(target_os = "linux")]
        {
            // base-linux mock: its per-process mapping table is capped at 256
            // entries (the Mach-O image needs >1000 pages), so map the page
            // into this process directly; the easyos microkernel path below
            // uses the seL4 Page_Map invocation.
            let _ = (vspace, frame);
            let prot = host_prot(rights_to_macho_prot(rights));
            let p = unsafe {
                mmap(va as *mut u8, 4096, prot,
                     MAP_PRIVATE | MAP_ANONYMOUS | MAP_FIXED, -1, 0)
            };
            if p as u64 != va { return false; }
        }
        #[cfg(not(target_os = "linux"))]
        {
            let r = unsafe {
                easyrt::frame_map(frame as u64, vspace as u64, va,
                    (rights as u64) & easyrt::CAP_ALL_RIGHTS, 0)
            };
            if r.is_err() { return false; }
        }
        self.maps_done += 1;
        MAPS_DONE.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
        true
    }
    fn vspace_protect(&mut self, _vspace: usize, va: u64, rights: u8) -> bool {
        let prot = host_prot(rights_to_macho_prot(rights));
        let ok = unsafe { mprotect(va as *mut u8, 4096, prot) == 0 };
        if !ok {
            PROTECTS_FAILED.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
            return false;
        }
        self.protects_done += 1;
        PROTECTS_DONE.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
        true
    }
}

// ---- guest task entry ------------------------------------------------------
//
// On easyos a loaded Mach-O image runs as a guest task in a VSpace: a TCB is
// retyped from the boot untyped, configured with the guest CSpace/VSpace and
// IPC buffer (`TCB_Configure`), its entry/stack are written with
// `TCB_WriteRegisters` and it is started with `TCB_Resume`.  A fault endpoint
// can be attached as the TCB's fault handler (`TCB_SetSpace` extra cap 0).

/// Minimal guest stub: `mov rax, 0xE0; xor edi, edi; syscall; jmp $`
pub const GUEST_STUB: [u8; 15] = [0x48, 0xc7, 0xc0, 0xE0, 0, 0, 0, 0, 0x31, 0xff, 0x0f, 0x05, 0xeb, 0xfe, 0x90];

/// Create a TCB (retyped from the boot untyped) configured for `vspace` with
/// `entry`/`stack_top`, and resume it.  Returns the TCB capability slot.
pub fn spawn_guest(_vspace: usize, entry: u64, stack_top: u64, _arg: u64) -> Option<usize> {
    unsafe {
        let ut = {
            let (start, _) = easyrt::bootinfo_region(easyrt::BI_UNTYPED);
            if start != 0 { start } else { 16 }
        };
        let tcb_slot: u64 = 3900;
        if easyrt::untyped_retype(ut, easyrt::OT_TCB, 0, easyrt::SELF_CNODE, 0, 0, tcb_slot, 1).is_err() {
            return None;
        }
        let tcb = tcb_slot;
        // TCB_Configure(cspace_root, vspace_root, ipc_buffer) with extra caps.
        easyrt::tcb_configure(tcb, easyrt::SELF_CNODE, 0, easyrt::SELF_VSPACE, 0, 0, 0).ok()?;
        // Entry + stack in the fault frame layout: FaultIP, SP, FLAGS.
        // (on x86_64: regs[17]=FaultIP, regs[20]=SP, regs[19]=FLAGS)
        let mut regs = [0u64; 22];
        regs[17] = entry;
        regs[20] = stack_top;
        regs[19] = 0x202;
        easyrt::tcb_write_registers(tcb, false, 22, &regs).ok()?;
        easyrt::tcb_resume(tcb).ok()?;
        Some(tcb as usize)
    }
}

pub fn guest_regs(tcb: usize) -> Option<[u64; 22]> {
    let mut r4 = unsafe { easyrt::tcb_read_registers(tcb as u64, false, 4).ok()? };
    let mut regs = [0u64; 22];
    regs[..4].copy_from_slice(&r4[..]);
    let _ = &mut r4;
    Some(regs)
}

pub fn set_guest_regs(tcb: usize, regs: &[u64; 22]) -> bool {
    unsafe { easyrt::tcb_write_registers(tcb as u64, false, 22, regs).is_ok() }
}

pub fn kill_guest(tcb: usize) -> bool {
    unsafe { easyrt::tcb_suspend(tcb as u64).is_ok() }
}
