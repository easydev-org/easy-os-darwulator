//! vmm — guest address-space backend for the dynamic linker in darwinserver
//! (mirrors unixulator's guest-memory plumbing: `easy_abirt::mem` over the
//! `easyrt` seL4 ABI).
//!
//! [`EasyrtVmm`] implements `dyld::Vmm`: every Mach-O segment page becomes a
//! 4 KiB Frame retyped from the boot untyped (`src/abi.rs`), mapped into the
//! guest VSpace at the segment VA (readable/writable during load, then
//! `protect` applies the final Mach-O protection), and mapped a second time
//! into darwinserver's own VSpace (`abi::map_frame`) so `copy` can write the
//! file bytes directly through the alias.
use alloc::vec::Vec;
use crate::abi;

pub const VM_PROT_READ: u32 = 1;
pub const VM_PROT_WRITE: u32 = 2;
pub const VM_PROT_EXECUTE: u32 = 4;

pub fn macho_prot_to_rights(prot: u32) -> u8 {
    let mut r = 0u8;
    if prot & VM_PROT_READ != 0 { r |= abi::CAP_READ; }
    if prot & VM_PROT_WRITE != 0 { r |= abi::CAP_WRITE; }
    if prot & VM_PROT_EXECUTE != 0 { r |= abi::CAP_EXEC; }
    r
}

pub fn rights_to_macho_prot(rights: u8) -> u32 {
    let mut p = 0u32;
    if rights & abi::CAP_READ != 0 { p |= VM_PROT_READ; }
    if rights & abi::CAP_WRITE != 0 { p |= VM_PROT_WRITE; }
    if rights & abi::CAP_EXEC != 0 { p |= VM_PROT_EXECUTE; }
    p
}

/// `dyld::Vmm` over the seL4 VSpace/Frame primitives in `src/abi.rs`.
pub struct EasyrtVmm {
    pub vspace: usize,
    /// (guest va, page count, frame slots, server alias VAs) per mapped region.
    regions: Vec<(u64, u64, Vec<usize>, Vec<usize>)>,
}

impl EasyrtVmm {
    /// Map guest segments into a fresh child VSpace (for a separate guest TCB).
    pub fn new() -> Option<Self> {
        let vspace = abi::vspace_create()?;
        Some(EasyrtVmm { vspace, regions: Vec::new() })
    }
    /// Map guest segments into darwinserver's own VSpace (in-process loading:
    /// the loader's fixup writes go directly to the guest VAs, like the
    /// unixulator Vmm which maps into `SELF_VSPACE`).
    pub fn new_self() -> Option<Self> {
        Some(EasyrtVmm { vspace: easyrt::SELF_VSPACE as usize, regions: Vec::new() })
    }
    /// Dual mapping for a separate guest TCB: every guest page is mapped into
    /// the fresh child VSpace (where the guest runs) *and* into darwinserver's
    /// own VSpace at the same VA (so the loader's fixup writes and the
    /// syscall layer's guest-memory access go straight to the same Frames).
    pub fn new_dual() -> Option<Self> {
        let vspace = abi::vspace_create()?;
        Some(EasyrtVmm { vspace, regions: Vec::new() })
    }
}

impl darwulator_dyld::Vmm for EasyrtVmm {
    fn map(&mut self, va: u64, len: u64) -> bool {
        let pages = ((len + 4095) / 4096) as usize;
        let mut frames = Vec::with_capacity(pages);
        let mut aliases = Vec::with_capacity(pages);
        for i in 0..pages {
            let Some(f) = abi::frame_create() else { return false; };
            let page_va = va + (i as u64) * 4096;
            if !abi::vspace_map_rights(self.vspace, f, page_va, abi::CAP_READ | abi::CAP_WRITE) {
                return false;
            }
            // Also map the same frame into darwinserver's own VSpace at the
            // guest VA when the target VSpace is a child (dual mapping); for
            // SELF_VSPACE the first mapping is already in our address space.
            let alias = if self.vspace != easyrt::SELF_VSPACE as usize {
                if !abi::vspace_map_rights(easyrt::SELF_VSPACE as usize, f, page_va, abi::CAP_READ | abi::CAP_WRITE) {
                    return false;
                }
                page_va
            } else {
                page_va
            };
            unsafe { core::ptr::write_bytes(alias as *mut u8, 0, 4096); }
            frames.push(f);
            aliases.push(alias as usize);
        }
        self.regions.push((va, pages as u64, frames, aliases));
        true
    }

    fn protect(&mut self, va: u64, len: u64, prot: u32) -> bool {
        let rights = macho_prot_to_rights(prot);
        let pages = ((len + 4095) / 4096) as usize;
        let mut ok = true;
        for i in 0..pages {
            ok &= abi::vspace_protect(self.vspace, va + (i as u64) * 4096, rights);
        }
        ok
    }

    fn copy(&mut self, va: u64, data: &[u8]) {
        // Find the server alias for the page containing `va`; regions are
        // page-aligned and `copy` is called with segment-relative offsets
        // that may span multiple pages.
        let mut off = 0usize;
        let mut cur = va;
        while off < data.len() {
            let page = cur & !0xfff;
            let page_off = (cur - page) as usize;
            let mut alias = 0usize;
            for (rva, _pages, _frames, aliases) in &self.regions {
                if page >= *rva && page < *rva + (*_pages) * 4096 {
                    let idx = ((page - *rva) / 4096) as usize;
                    alias = aliases[idx];
                    break;
                }
            }
            if alias == 0 {
                // Region not tracked (shouldn't happen): fall back to the VA.
                let n = core::cmp::min(4096 - page_off, data.len() - off);
                unsafe { core::ptr::copy_nonoverlapping(data[off..].as_ptr(), cur as *mut u8, n); }
                off += n;
                cur += n as u64;
                continue;
            }
            let n = core::cmp::min(4096 - page_off, data.len() - off);
            unsafe { core::ptr::copy_nonoverlapping(data[off..].as_ptr(), (alias + page_off) as *mut u8, n); }
            off += n;
            cur += n as u64;
        }
    }
}
