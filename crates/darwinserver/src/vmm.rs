//! vmm — guest address-space backend for the dynamic linker in `darwinserver`.
//!
//! The easyos production backend is easyrt's VSpace/Frame primitives
//! (frame_create / vspace_create / vspace_map_rights / vspace_protect), the
//! same call sequence easyrt's base-linux emulation implements over a backing
//! memfd. [`EasyrtVmm`] is written against the [`EasyrtSys`] trait so the exact
//! same Vmm logic runs on:
//!   * base-linux: [`RealEasyrtSys`] over the vendored `easyrt` crate (its
//!     linux backend keeps one backing memfd sliced into 4 KiB frames).
//!   * easyos: the same `RealEasyrtSys` calls the microkernel `int 0x80`
//!     bodies of `easyrt::frame_create` / `vspace_create` / `vspace_map_rights`
//!     / `vspace_protect`.
//!
//! [`LinuxVmm`] is the plain host-mmap Vmm used by the base-linux runner.

/// Mach-O / Darwin VM protection bits.
pub const VM_PROT_READ: u32 = 1;
pub const VM_PROT_WRITE: u32 = 2;
pub const VM_PROT_EXECUTE: u32 = 4;

/// easyrt capability rights.
pub const CAP_READ: u8 = 1 << 0;
pub const CAP_WRITE: u8 = 1 << 1;
pub const CAP_EXEC: u8 = 1 << 5;

pub fn macho_prot_to_rights(prot: u32) -> u8 {
    let mut r = 0u8;
    if prot & VM_PROT_READ != 0 { r |= CAP_READ; }
    if prot & VM_PROT_WRITE != 0 { r |= CAP_WRITE; }
    if prot & VM_PROT_EXECUTE != 0 { r |= CAP_EXEC; }
    r
}

pub use darwulator_dyld::Vmm;

/// Process-wide counters for the easyrt-shaped Vmm (observability / selftest).
pub static FRAMES_CREATED: std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new(0);
pub static MAPS_DONE: std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new(0);
pub static PROTECTS_DONE: std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new(0);
pub static PROTECTS_FAILED: std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new(0);

extern "C" {
    fn mmap(addr: *mut u8, len: usize, prot: i32, flags: i32, fd: i32, off: i64) -> *mut u8;
    fn mprotect(addr: *mut u8, len: usize, prot: i32) -> i32;
    fn munmap(addr: *mut u8, len: usize) -> i32;
    fn memfd_create(name: *const u8, flags: u32) -> i32;
    fn ftruncate(fd: i32, len: i64) -> i32;
    fn close(fd: i32) -> i32;
}

const PROT_READ: i32 = 1;
const PROT_WRITE: i32 = 2;
const PROT_EXEC: i32 = 4;
const MAP_SHARED: i32 = 0x01;
const MAP_PRIVATE: i32 = 0x02;
const MAP_FIXED: i32 = 0x10;
const MAP_ANONYMOUS: i32 = 0x20;

fn host_prot(prot: u32) -> i32 {
    let mut p = 0;
    if prot & VM_PROT_READ != 0 { p |= PROT_READ; }
    if prot & VM_PROT_WRITE != 0 { p |= PROT_WRITE; }
    if prot & VM_PROT_EXECUTE != 0 { p |= PROT_EXEC; }
    p
}

// ---- easyrt VSpace/Frame Vmm ----------------------------------------------

/// The subset of easyrt's memory primitives the Vmm uses. On easyos these are
/// `easyrt::frame_create`, `easyrt::vspace_create`, `easyrt::vspace_map_rights`,
/// `easyrt::vspace_protect` and `easyrt::linux::frame_view` (the server's view
/// of a frame's backing page).
pub trait EasyrtSys {
    fn frame_create(&mut self) -> Option<usize>;
    fn vspace_create(&mut self) -> Option<usize>;
    /// Map frame `frame` at `va` in `vspace` with easyrt rights; true on ok.
    fn vspace_map_rights(&mut self, vspace: usize, frame: usize, va: u64, rights: u8) -> bool;
    /// Change the rights of the mapping at `va`; true on ok.
    fn vspace_protect(&mut self, vspace: usize, va: u64, rights: u8) -> bool;
    /// The server's own writable view of frame `frame` (easyrt::linux::frame_view).
    fn frame_view(&mut self, frame: usize) -> u64;
    /// Unmap a page from the server's own VSpace (used to drop stale mappings).
    fn frame_unmap(&mut self, frame: usize) {}
}

/// easyrt-shaped Vmm: a Mach-O segment becomes 4 KiB Frames mapped at the guest
/// VA in a VSpace; `copy` writes through the server's frame view.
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

    fn find_region(&self, va: u64) -> Option<&(u64, u64, Vec<usize>)> {
        self.regions.iter().find(|(rva, rlen, _)| va >= *rva && va < *rva + *rlen)
    }
}

impl<S: EasyrtSys> Vmm for EasyrtVmm<S> {
    fn map(&mut self, va: u64, len: u64) -> bool {
        let pages = ((len + 4095) / 4096) as usize;
        let mut frames = Vec::with_capacity(pages);
        for i in 0..pages {
            let Some(f) = self.sys.frame_create() else { return false; };
            // zero the frame page (fresh frames are zeroed, but re-maps may not be)
            let view = self.sys.frame_view(f);
            if view == 0 { return false; }
            unsafe { core::ptr::write_bytes(view as *mut u8, 0, 4096); }
            if !self.sys.vspace_map_rights(self.vspace, f, va + (i as u64) * 4096, CAP_READ | CAP_WRITE) {
                return false;
            }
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
        let mut off = 0usize;
        while off < data.len() {
            let cur = va + off as u64;
            let page = cur & !4095u64;
            let in_page = (cur - page) as usize;
            let n = core::cmp::min(4096 - in_page, data.len() - off);
            // Find the frame mapped at `page` in this VSpace.
            if let Some((rva, rlen, frames)) = self.regions.iter().find(|(rva, rlen, _)| page >= *rva && page < *rva + *rlen).cloned() {
                let idx = ((page - rva) / 4096) as usize;
                if let Some(&f) = frames.get(idx) {
                    let view = self.sys.frame_view(f);
                    if view != 0 {
                        unsafe { core::ptr::copy_nonoverlapping(data.as_ptr().add(off), (view + in_page as u64) as *mut u8, n); }
                    }
                }
            }
            off += n;
        }
    }
}

pub fn rights_to_macho_prot(rights: u8) -> u32 {
    let mut p = 0u32;
    if rights & CAP_READ != 0 { p |= VM_PROT_READ; }
    if rights & CAP_WRITE != 0 { p |= VM_PROT_WRITE; }
    if rights & CAP_EXEC != 0 { p |= VM_PROT_EXECUTE; }
    p
}


// ---- real easyrt-backed EasyrtSys (easyos / easyrt targets) ----------------
//
// The same EasyrtVmm drives the vendored `easyrt` crate's real VSpace/Frame
// syscalls. On base-linux, `easyrt::linux` implements them over the backing
// memfd + MAP_SHARED|MAP_FIXED (the exact mechanism the production microkernel
// uses via VSPACE_MAP/FRAME_MAP). `RealEasyrtSys` is therefore the production
// Vmm: frame_create / vspace_create / vspace_map_rights / vspace_protect and
// the server's writable frame view (easyrt::linux::frame_view).

pub struct RealEasyrtSys {
    pub frames_created: usize,
    pub maps_done: usize,
    pub protects_done: usize,
    /// base-linux: each Frame mapped into the VSpace is also mapped into the
    /// server's own address space at the guest VA (MAP_FIXED) so the loaded
    /// image can execute in-process; frame -> guest VA.
    host_va: Vec<(usize, u64)>,
}

impl RealEasyrtSys {
    pub fn new() -> Self {
        RealEasyrtSys { frames_created: 0, maps_done: 0, protects_done: 0, host_va: Vec::new() }
    }
}

impl EasyrtSys for RealEasyrtSys {
    fn frame_create(&mut self) -> Option<usize> {
        let f = easyrt::frame_create()?;
        self.frames_created += 1;
        FRAMES_CREATED.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
        Some(f)
    }
    fn vspace_create(&mut self) -> Option<usize> {
        easyrt::vspace_create()
    }
    fn vspace_map_rights(&mut self, vspace: usize, frame: usize, va: u64, rights: u8) -> bool {
        let ok = easyrt::vspace_map_rights(vspace, frame, va, rights);
        if !ok { return false; }
        self.maps_done += 1;
        MAPS_DONE.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
        // base-linux: the easyrt VSpace table records the mapping; to execute
        // the image in this process we also map a page at the guest VA and
        // make frame_view() point at it so `copy` writes through it.
        let p = unsafe { mmap(va as *mut u8, 4096, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS | MAP_FIXED, -1, 0) };
        if p as u64 == va {
            self.host_va.push((frame, va));
        }
        true
    }
    fn vspace_protect(&mut self, vspace: usize, va: u64, rights: u8) -> bool {
        let ok = easyrt::vspace_protect(vspace, va, rights);
        if !ok {
            PROTECTS_FAILED.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
            return false;
        }
        self.protects_done += 1;
        PROTECTS_DONE.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
        let prot = host_prot(rights_to_macho_prot(rights));
        unsafe { mprotect(va as *mut u8, 4096, prot); }
        true
    }
    fn frame_view(&mut self, frame: usize) -> u64 {
        if let Some(&(_, va)) = self.host_va.iter().find(|&&(f, _)| f == frame) {
            return va;
        }
        unsafe { easyrt::linux::frame_view(frame) }
    }
}

// ---- guest task entry + fault-endpoint dispatch ----------------------------
//
// On easyos a loaded Mach-O image runs as a guest task in a VSpace: the TCB is
// created with `create_task_in_vspace`, its fault endpoint is set with
// `set_fault_endpoint`, syscall delegation is enabled with `set_delegate`, and
// every delegated syscall / fault arrives as a Call message on the fault
// endpoint with the guest tid as badge. The server reads the TCB register
// context (`read_regs`), handles the fault, writes registers back
// (`write_regs`) and resumes the guest with `reply`.
//
// This dispatch loop is compiled for both backends: on base-linux the same
// easyrt API is emulated over the v2 trap monitor (Syscall User Dispatch), on
// the microkernel it is the `int 0x80` path.

/// One fault-endpoint message delivered for a guest task.
#[derive(Clone, Copy, Debug)]
pub struct GuestFault {
    pub kind: u64,      // 1=VM fault, 2=user fault, 3=delegated syscall
    pub tid: usize,
    pub words: [u64; 4],
}

/// What the dispatcher does with a guest fault.
pub enum FaultAction {
    /// Resume the guest after editing registers (caller already wrote regs).
    Resume,
    /// Kill the guest task.
    Kill,
}

/// Minimal guest stub: `mov rax, 0xE0; xor edi, edi; syscall; jmp $`
/// (issues syscall 0xE0, which the kernel delegates to the fault endpoint).
pub const GUEST_STUB: [u8; 15] = [0x48, 0xc7, 0xc0, 0xE0, 0, 0, 0, 0x31, 0xff, 0x0f, 0x05, 0xeb, 0xfe, 0x90, 0x90];

/// Spawn `entry` in `vspace` with a fresh stack and delegate its faults to a
/// new endpoint; returns `(tid, fault_endpoint_objid, endpoint_slot)`.
pub fn spawn_guest(vspace: usize, entry: u64, stack_top: u64, arg: u64) -> Option<(usize, u64, usize)> {
    let ep = easyrt::create_endpoint(easyrt::CAP_SEND | easyrt::CAP_RECV | easyrt::CAP_GRANT)?;
    let ep_id = easyrt::cap_objid(ep)?;
    let tid = easyrt::create_task_in_vspace(vspace, entry, stack_top, arg)?;
    if !easyrt::set_fault_endpoint(tid, Some(ep)) { return None; }
    if !easyrt::set_delegate(tid, true) { return None; }
    if !easyrt::start_task(tid) { return None; }
    Some((tid, ep_id, ep))
}

/// Receive one delegated fault for `ep_id` (blocking). Returns the fault.
pub fn recv_fault(ep_id: u64) -> Option<GuestFault> {
    let mut w = [0u64; 4];
    let n = easyrt::recvv(ep_id, &mut w);
    if n == 0 { return None; }
    let tid = easyrt::msg_badge() as usize;
    Some(GuestFault { kind: w[0], tid, words: w })
}

/// Read the guest's TCB register context (x86_64: 22 words).
pub fn guest_regs(tid: usize) -> Option<[u64; 22]> {
    let mut regs = [0u64; 22];
    let n = easyrt::read_regs(tid, &mut regs)?;
    if n < 22 { return None; }
    Some(regs)
}

/// Write the guest's TCB register context back.
pub fn set_guest_regs(tid: usize, regs: &[u64; 22]) -> bool {
    easyrt::write_regs(tid, regs).is_some()
}

/// Resume a parked guest (consumes the one-shot reply cap of the fault Call).
pub fn resume_guest() -> bool {
    easyrt::reply(0)
}

/// Run the fault-dispatch loop for one guest until it faults `max_faults` times
/// or exits. `handler` edits `regs` and returns what to do.
pub fn dispatch_guest_faults<F: FnMut(&GuestFault, &mut [u64; 22]) -> FaultAction>(
    tid: usize, ep_id: u64, max_faults: usize, mut handler: F,
) -> usize {
    let mut handled = 0usize;
    while handled < max_faults {
        let Some(f) = recv_fault(ep_id) else { break; };
        let mut regs = match guest_regs(tid) { Some(r) => r, None => break };
        match handler(&f, &mut regs) {
            FaultAction::Resume => {
                let _ = set_guest_regs(tid, &regs);
                let _ = resume_guest();
                handled += 1;
            }
            FaultAction::Kill => {
                let _ = resume_guest();
                let _ = easyrt::task_kill(tid);
                handled += 1;
                break;
            }
        }
    }
    handled
}
