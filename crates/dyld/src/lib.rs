//! dyld — minimal Darwin dynamic linker (dylib graph, fixups, initializers).
//!
//! Platform-independent: guest segment mapping and host symbol resolution are
//! abstracted behind the `Host` trait so the same code serves the base-linux
//! runner and the easyos `darwinserver` (VSPACE_MAP / FRAME_MAP backend).

use std::collections::{HashMap, HashSet};
use std::path::{Path, PathBuf};

use darwulator_loader::{MachO, Segment};

/// A loaded image (main executable or dylib).
pub struct Lib {
    pub path: String,
    pub file: Vec<u8>,
    pub base: u64,
    pub slide: u64,
    pub exports: HashMap<String, u64>,
    pub macho: MachO,
    pub mapped: Vec<(u64, u64)>,
}

/// Platform services the dynamic linker needs.
pub trait Host {
    /// Map `len` bytes at `va` (page aligned, zero-filled, RW).
    fn map(&mut self, va: u64, len: u64) -> bool;
    /// Apply the segment's final protection.
    fn protect(&mut self, va: u64, len: u64, prot: u32) -> bool;
    /// Copy file bytes into the mapping.
    fn copy(&mut self, va: u64, data: &[u8]);
    /// Resolve a host (libSystem/objc) symbol by Mach-O name.
    fn resolve_host(&self, name: &str) -> Option<u64>;
    /// Read a file's bytes (rootfs / FsSession / local fs).
    fn read_file(&self, path: &str) -> Option<Vec<u8>>;
    /// Whether the library is part of our host runtime (not loaded from disk).
    fn is_host_lib(&self, name: &str) -> bool;
    /// Search path for a dylib install name.
    fn find_lib(&self, name: &str) -> Option<String>;
}

fn base_name(name: &str) -> String {
    Path::new(name).file_name().and_then(|s| s.to_str()).unwrap_or(name).to_string()
}

/// Apple framework install names -> our replacement dylib names (for binaries
/// built against the Apple SDK, e.g. ObjC/Clang-built apps).
pub fn framework_alias(name: &str) -> Option<&'static str> {
    if name.starts_with("/System/Library/Frameworks/Foundation.framework/") { return Some("libFoundation.dylib"); }
    if name.starts_with("/System/Library/Frameworks/AppKit.framework/") { return Some("libAppKit.dylib"); }
    if name.starts_with("/System/Library/Frameworks/CoreGraphics.framework/") { return Some("libCoreGraphics.dylib"); }
    if name.starts_with("/System/Library/Frameworks/QuartzCore.framework/") { return Some("libQuartzCore.dylib"); }
    if name.starts_with("/System/Library/Frameworks/SwiftUI.framework/") { return Some("libSwiftUI.dylib"); }
    if name.starts_with("/System/Library/Frameworks/Metal.framework/") { return Some("libMetal.dylib"); }
    if name.starts_with("/System/Library/Frameworks/Foundation.framework/") { return Some("libFoundation.dylib"); }
    if name.starts_with("/System/Library/Frameworks/Observation.framework/") { return Some("libObservation.dylib"); }
    None
}

/// Guest address-space backend (segment mapping / protection / copy).
///
/// Separate from [`Host`] so the same loader/dyld runs over different memory
/// implementations: host mmap on base-linux, or the easyos VSpace/Frame
/// primitives in `darwinserver`.
pub trait Vmm {
    /// Map `len` bytes at `va` (page aligned, zero-filled, RW).
    fn map(&mut self, va: u64, len: u64) -> bool;
    /// Apply the segment's final protection (Mach-O VM_PROT bits: 1=R 2=W 4=X).
    fn protect(&mut self, va: u64, len: u64, prot: u32) -> bool;
    /// Copy file bytes into the mapping.
    fn copy(&mut self, va: u64, data: &[u8]);
}

/// base-linux Vmm: host `mmap(MAP_FIXED)` / `mprotect`.
pub struct LinuxVmm;

impl Vmm for LinuxVmm {
    fn map(&mut self, va: u64, len: u64) -> bool {
        extern "C" {
            fn mmap(addr: *mut u8, len: usize, prot: i32, flags: i32, fd: i32, off: i64) -> *mut u8;
        }
        let p = unsafe { mmap(va as *mut u8, len as usize, 3, 2 | 0x20 | 0x10, -1, 0) };
        p as u64 == va
    }
    fn protect(&mut self, va: u64, len: u64, prot: u32) -> bool {
        extern "C" { fn mprotect(addr: *mut u8, len: usize, prot: i32) -> i32; }
        let mut p = 0i32;
        if prot & 1 != 0 { p |= 1; }
        if prot & 2 != 0 { p |= 2; }
        if prot & 4 != 0 { p |= 4; }
        unsafe { mprotect(va as *mut u8, len as usize, p) == 0 }
    }
    fn copy(&mut self, va: u64, data: &[u8]) {
        unsafe { core::ptr::copy_nonoverlapping(data.as_ptr(), va as *mut u8, data.len()); }
    }
}

/// A [`Host`] whose memory operations go through a pluggable [`Vmm`].
pub struct VmmHost {
    pub vmm: Box<dyn Vmm>,
    pub host_syms: HashMap<String, u64>,
    pub lib_dirs: Vec<PathBuf>,
}

impl VmmHost {
    pub fn new(vmm: Box<dyn Vmm>, host_syms: HashMap<String, u64>) -> Self {
        let mut dirs = Vec::new();
        if let Ok(v) = std::env::var("DARWULATOR_LIBDIRS") {
            dirs.extend(v.split(':').filter(|s| !s.is_empty()).map(PathBuf::from));
        } else {
            dirs.push(PathBuf::from("tests/swiftlibs"));
            dirs.push(PathBuf::from("/root/work/swiftlibs"));
        }
        VmmHost { vmm, host_syms, lib_dirs: dirs }
    }
}

impl Host for VmmHost {
    fn map(&mut self, va: u64, len: u64) -> bool { self.vmm.map(va, len) }
    fn protect(&mut self, va: u64, len: u64, prot: u32) -> bool { self.vmm.protect(va, len, prot) }
    fn copy(&mut self, va: u64, data: &[u8]) { self.vmm.copy(va, data); }
    fn resolve_host(&self, name: &str) -> Option<u64> {
        if let Some(&a) = self.host_syms.get(name) { return Some(a); }
        if let Some(rest) = name.strip_prefix('_') {
            if let Some(&a) = self.host_syms.get(rest) { return Some(a); }
        }
        None
    }
    fn read_file(&self, path: &str) -> Option<Vec<u8>> {
        std::fs::read(path).ok()
    }
    fn is_host_lib(&self, name: &str) -> bool {
        if name.contains("CoreFoundation.framework") { return true; }
        let b = base_name(name);
        matches!(b.as_str(), "libSystem.B.dylib" | "libsystem.B.dylib" | "libobjc.A.dylib" | "libc++.1.dylib" | "libc++abi.dylib")
    }
    fn find_lib(&self, name: &str) -> Option<String> {
        if let Some(mapped) = framework_alias(name) {
            for d in &self.lib_dirs {
                let p = d.join(mapped);
                if p.is_file() { return Some(p.to_string_lossy().into_owned()); }
            }
        }
        if let Some(rest) = name.strip_prefix("@rpath/").or_else(|| name.strip_prefix("@loader_path/")) {
            for d in &self.lib_dirs {
                let p = d.join(rest);
                if p.is_file() { return Some(p.to_string_lossy().into_owned()); }
            }
            return None;
        }
        let b = base_name(name);
        for d in &self.lib_dirs {
            let p = d.join(&b);
            if p.is_file() { return Some(p.to_string_lossy().into_owned()); }
        }
        if Path::new(name).is_file() { return Some(name.to_string()); }
        None
    }
}

/// Linux in-process host: mmap at absolute addresses, host symbols from tables.
pub struct LinuxHost {
    pub host_syms: HashMap<String, u64>,
    pub lib_dirs: Vec<PathBuf>,
}

impl LinuxHost {
    pub fn new(host_syms: HashMap<String, u64>) -> Self {
        let mut dirs = Vec::new();
        if let Ok(v) = std::env::var("DARWULATOR_LIBDIRS") {
            dirs.extend(v.split(':').filter(|s| !s.is_empty()).map(PathBuf::from));
        } else {
            if let Ok(exe) = std::env::current_exe() {
                if let Some(d) = exe.parent() {
                    dirs.push(d.join("swiftlibs"));
                    if let Some(d2) = d.parent() {
                        if let Some(d3) = d2.parent() {
                            dirs.push(d3.join("tests/swiftlibs"));
                            dirs.push(d3.join("swiftlibs"));
                        }
                    }
                }
            }
            dirs.push(PathBuf::from("tests/swiftlibs"));
            dirs.push(PathBuf::from("/root/work/swiftlibs"));
        }
        LinuxHost { host_syms, lib_dirs: dirs }
    }
}

impl Host for LinuxHost {
    fn map(&mut self, va: u64, len: u64) -> bool {
        extern "C" {
            fn mmap(addr: *mut u8, len: usize, prot: i32, flags: i32, fd: i32, off: i64) -> *mut u8;
        }
        const PROT_READ: i32 = 1;
        const PROT_WRITE: i32 = 2;
        const MAP_PRIVATE: i32 = 2;
        const MAP_ANONYMOUS: i32 = 0x20;
        const MAP_FIXED: i32 = 0x10;
        let p = unsafe { mmap(va as *mut u8, len as usize, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS | MAP_FIXED, -1, 0) };
        p as u64 == va
    }
    fn protect(&mut self, va: u64, len: u64, prot: u32) -> bool {
        extern "C" { fn mprotect(addr: *mut u8, len: usize, prot: i32) -> i32; }
        let mut p = 0i32;
        if prot & 1 != 0 { p |= 1; }
        if prot & 2 != 0 { p |= 2; }
        if prot & 4 != 0 { p |= 4; }
        unsafe { mprotect(va as *mut u8, len as usize, p) == 0 }
    }
    fn copy(&mut self, va: u64, data: &[u8]) {
        unsafe { core::ptr::copy_nonoverlapping(data.as_ptr(), va as *mut u8, data.len()); }
    }
    fn resolve_host(&self, name: &str) -> Option<u64> {
        if let Some(&a) = self.host_syms.get(name) { return Some(a); }
        if let Some(rest) = name.strip_prefix('_') {
            if let Some(&a) = self.host_syms.get(rest) { return Some(a); }
        }
        None
    }
    fn read_file(&self, path: &str) -> Option<Vec<u8>> {
        std::fs::read(path).ok()
    }
    fn is_host_lib(&self, name: &str) -> bool {
        if name.contains("CoreFoundation.framework") { return true; }
        let b = base_name(name);
        matches!(b.as_str(), "libSystem.B.dylib" | "libsystem.B.dylib" | "libobjc.A.dylib" | "libc++.1.dylib" | "libc++abi.dylib")
    }
    fn find_lib(&self, name: &str) -> Option<String> {
        if let Some(mapped) = framework_alias(name) {
            for d in &self.lib_dirs {
                let p = d.join(mapped);
                if p.is_file() { return Some(p.to_string_lossy().into_owned()); }
            }
        }
        if let Some(rest) = name.strip_prefix("@rpath/").or_else(|| name.strip_prefix("@loader_path/")) {
            for d in &self.lib_dirs {
                let p = d.join(rest);
                if p.is_file() { return Some(p.to_string_lossy().into_owned()); }
            }
            return None;
        }
        let b = base_name(name);
        for d in &self.lib_dirs {
            let p = d.join(&b);
            if p.is_file() { return Some(p.to_string_lossy().into_owned()); }
        }
        if Path::new(name).is_file() { return Some(name.to_string()); }
        None
    }
}

fn map_segments(h: &mut dyn Host, file0: &[u8], m: &MachO, slide: u64) -> Result<Vec<(u64, u64)>, String> {
    // Segment file offsets are relative to the selected architecture slice;
    // fat (universal) dylibs must be sliced before copying bytes.
    let file = darwulator_loader::x86_64_slice(file0)?;
    let mut mapped = Vec::new();
    for seg in &m.segments {
        if seg.name == "__PAGEZERO" || seg.vmsize == 0 { continue; }
        let va = seg.vmaddr + slide;
        if !h.map(va, seg.vmsize) {
            return Err(format!("map {} at {:#x} len {:#x} failed", seg.name, va, seg.vmsize));
        }
        let fsz = seg.filesize.min(seg.vmsize) as usize;
        if fsz > 0 {
            h.copy(va, &file[seg.fileoff as usize..seg.fileoff as usize + fsz]);
        }
        mapped.push((va, seg.vmsize));
    }
    Ok(mapped)
}

fn apply_fixups_with(h: &mut dyn Host, file: &[u8], m: &MachO, slide: u64, resolve: &dyn Fn(&str) -> Option<u64>) -> Result<HashMap<String, u64>, String> {
    let exports = darwulator_loader::apply_fixups_no_protect(file, m, slide, resolve)?;
    for seg in &m.segments {
        if seg.name == "__PAGEZERO" || seg.vmsize == 0 { continue; }
        h.protect(seg.vmaddr + slide, seg.vmsize, seg.initprot);
    }
    Ok(exports)
}

/// Load `file` and its non-host dylibs, map everything, apply fixups and run
/// initializers. Returns the library list (dependencies first); the main image
/// stays mapped at its preferred vmaddr (slide 0) and is returned separately by
/// the caller via `load_exec`.
pub fn load_dylibs(
    h: &mut dyn Host,
    main_file: &[u8],
    next_base: &mut u64,
) -> Result<Vec<Lib>, String> {
    let mut libs: Vec<Lib> = Vec::new();
    let mut seen: HashSet<String> = HashSet::new();
    let mut all_syms: HashMap<String, u64> = HashMap::new();

    fn load_one(
        h: &mut dyn Host,
        key: &str,
        file: Vec<u8>,
        next_base: &mut u64,
        libs: &mut Vec<Lib>,
        seen: &mut HashSet<String>,
        all_syms: &mut HashMap<String, u64>,
        stack: &mut Vec<String>,
    ) -> Result<(), String> {
        if seen.contains(key) { return Ok(()); }
        if stack.iter().any(|k| k == key) { return Err(format!("dylib cycle at {key}")); }
        let m = darwulator_loader::parse(&file)?;
        if m.filetype != darwulator_loader::MH_DYLIB { return Ok(()); }
        stack.push(key.to_string());
        for dep in &m.dylibs {
            if h.is_host_lib(dep) { continue; }
            let dkey = base_name(dep);
            if seen.contains(&dkey) { continue; }
            let dpath = h.find_lib(dep).ok_or_else(|| format!("dylib not found: {dep} (needed by {key})"))?;
            let dfile = h.read_file(&dpath).ok_or_else(|| format!("read {dpath} failed"))?;
            load_one(h, &dkey, dfile, next_base, libs, seen, all_syms, stack)
                .map_err(|e| format!("{e}\n  in dependency {dep} of {key}"))?;
        }
        stack.pop();
        let base = *next_base;
        *next_base += 0x1_0000_0000;
        let slide = base.wrapping_sub(m.base);
        let mapped = map_segments(h, &file, &m, slide)?;
        let mut exports = HashMap::new();
        for (name, addr) in darwulator_loader::parse_exports(&file, &m)? {
            exports.insert(name, m.base + slide + addr);
        }
        for (k, v) in &exports { all_syms.insert(k.clone(), *v); }
        libs.push(Lib { path: key.to_string(), file, base, slide, exports, macho: m, mapped });
        seen.insert(key.to_string());
        Ok(())
    }

    let mm = darwulator_loader::parse(main_file)?;
    if mm.filetype == darwulator_loader::MH_EXECUTE {
        let mut stack = Vec::new();
        for dep in &mm.dylibs {
            if h.is_host_lib(dep) { continue; }
            let dkey = base_name(dep);
            if seen.contains(&dkey) { continue; }
            let dpath = h.find_lib(dep).ok_or_else(|| format!("dylib not found: {dep}"))?;
            let dfile = h.read_file(&dpath).ok_or_else(|| format!("read {dpath} failed"))?;
            load_one(h, &dkey, dfile, next_base, &mut libs, &mut seen, &mut all_syms, &mut stack)
                .map_err(|e| format!("{e}\n  in {dep}"))?;
        }
    }

    // Fixups: dependencies first.
    {
        let combined: HashMap<String, u64> = {
            let mut c = all_syms.clone();
            for (k, v) in libs.iter().flat_map(|l| l.exports.iter()) { c.entry(k.clone()).or_insert(*v); }
            c
        };
        for lib in libs.iter_mut() {
            let file = lib.file.clone();
            let macho = lib.macho.clone();
            let slide = lib.slide;
            let host_syms = collect_host_symbols(h, &file, &macho)?;
            let res = |name: &str| -> Option<u64> {
                if let Some(&a) = host_syms.get(name) { return Some(a); }
                if let Some(&a) = combined.get(name) { return Some(a); }
                if let Some(rest) = name.strip_prefix('_') {
                    if let Some(&a) = host_syms.get(rest) { return Some(a); }
                    if let Some(&a) = combined.get(rest) { return Some(a); }
                }
                None
            };
            let ex = apply_fixups_with(h, &file, &macho, slide, &res)
                .map_err(|e| format!("fixups {}: {e}", lib.path))?;
            lib.exports = ex.clone();
            for (k, v) in ex { all_syms.entry(k).or_insert(v); }
        }
    }
    Ok(libs)
}

/// Pre-resolve every imported symbol name of an image against the host so we
/// don't need to borrow `Host` during fixups.
fn collect_host_symbols(h: &dyn Host, file: &[u8], m: &MachO) -> Result<HashMap<String, u64>, String> {
    let mut out = HashMap::new();
    for name in darwulator_loader::import_names(file, m)? {
        if let Some(a) = h.resolve_host(&name) { out.insert(name, a); }
    }
    Ok(out)
}

/// Map and fix up the main executable (at its preferred vmaddr).
pub fn load_exec(h: &mut dyn Host, file: &[u8], libs: &[Lib]) -> Result<Lib, String> {
    let m = darwulator_loader::parse(file)?;
    let slide = 0u64;
    let mapped = map_segments(h, file, &m, slide)?;
    let mut combined: HashMap<String, u64> = HashMap::new();
    for lib in libs { for (k, v) in &lib.exports { combined.insert(k.clone(), *v); } }
    let host_syms = collect_host_symbols(h, file, &m)?;
    let res = |name: &str| -> Option<u64> {
        if let Some(&a) = host_syms.get(name) { return Some(a); }
        if let Some(&a) = combined.get(name) { return Some(a); }
        if let Some(rest) = name.strip_prefix('_') {
            if let Some(&a) = host_syms.get(rest) { return Some(a); }
            if let Some(&a) = combined.get(rest) { return Some(a); }
        }
        None
    };
    let exports = apply_fixups_with(h, file, &m, slide, &res)?;
    Ok(Lib { path: "main".into(), file: file.to_vec(), base: m.base, slide, exports, macho: m, mapped })
}
