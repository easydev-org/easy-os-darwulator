//! dyld — minimal Darwin dynamic linker (dylib graph, fixups, initializers).
//!
//! Platform-independent: guest segment mapping and host symbol resolution are
//! abstracted behind the `Host` trait so the same code serves the base-linux
//! runner and the easyos `darwinserver` (VSPACE_MAP / FRAME_MAP backend).

#![cfg_attr(not(feature = "host-dev"), no_std)]
extern crate alloc;
#[cfg(feature = "host-dev")]
extern crate std;
#[cfg(feature = "host-dev")]
use std::path::{Path, PathBuf};

use alloc::boxed::Box;
use alloc::collections::{BTreeMap, BTreeSet};
use alloc::format;
use alloc::string::{String, ToString};
use alloc::vec;
use alloc::vec::Vec;

/// `no_std` HashMap/HashSet via `hashbrown` (same as std's, no OS entropy).
pub type HashMap<K, V> = hashbrown::HashMap<K, V>;
pub type HashSet<T> = hashbrown::HashSet<T>;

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
    /// Search for a dylib given an explicit ordered list of search directories
    /// (used for @rpath/@loader_path/@executable_path resolution).  The default
    /// implementation falls back to `find_lib`.
    fn find_lib_with_dirs(&self, name: &str, _dirs: &[String]) -> Option<String> { self.find_lib(name) }
}

/// Canonical identity of a dependency for the `seen` set: an Apple framework
/// or Swift-overlay install name maps to the same key as our same-named
/// dylib, so a library reached via a system path and via @rpath is loaded once.
fn dep_key(dep: &str) -> String {
    if let Some(a) = framework_alias(dep) { return a.to_string(); }
    base_name(dep)
}

fn base_name(name: &str) -> String {
    let t = name.trim_end_matches('/');
    match t.rfind('/') {
        Some(i) => t[i + 1..].to_string(),
        None => t.to_string(),
    }
}

fn path_parent(p: &str) -> Option<String> {
    let t = p.trim_end_matches('/');
    match t.rfind('/') {
        Some(0) => Some("/".to_string()),
        Some(i) => Some(t[..i].to_string()),
        None => None,
    }
}

fn path_is_file(p: &str) -> bool {
    // Host-trait check is not available in the pure functions; the Host
    // implementations override resolve/find_lib.  This helper is only used by
    // resolve_lib on absolute candidates: delegate through a probe Host? No —
    // keep it as "looks absolute and non-empty"; the actual existence check
    // happens in Host::find_lib_with_dirs / read_file.
    p.starts_with('/') && p.len() > 1
}

fn path_join(dir: &str, name: &str) -> String {
    if name.starts_with('/') { return name.to_string(); }
    let d = dir.trim_end_matches('/');
    if d.is_empty() { name.to_string() } else { format!("{}/{}", d, name) }
}

/// Directory containing the currently running executable (for @executable_path).
/// The guest executable is the Mach-O being run (not the host darwulator-rt
/// launcher), so the runner exports its path in `DW_GUEST_EXE`.
pub fn executable_dir() -> String {
    #[cfg(feature = "host-env")]
    {
        if let Ok(g) = std::env::var("DW_GUEST_EXE") {
            if !g.is_empty() {
                if let Some(p) = path_parent(&g) { return p; }
            }
        }
        if let Ok(exe) = std::env::current_exe() {
            if let Some(p) = path_parent(&exe.to_string_lossy()) { return p; }
        }
    }
    String::new()
}

/// Expand @executable_path / @loader_path / @rpath in an install name given the
/// loader directory and the ordered rpath list.  Returns candidate paths.
pub fn expand_install_name(name: &str, loader_dir: &str, rpaths: &[String]) -> Vec<String> {
    let exe = executable_dir();
    if let Some(rest) = name.strip_prefix("@executable_path/") {
        return vec![format!("{}/{}", exe.trim_end_matches('/'), rest)];
    }
    if let Some(rest) = name.strip_prefix("@loader_path/") {
        return vec![format!("{}/{}", loader_dir.trim_end_matches('/'), rest)];
    }
    if let Some(rest) = name.strip_prefix("@rpath/") {
        let mut out = Vec::new();
        for rp in rpaths {
            let expanded = if let Some(r) = rp.strip_prefix("@executable_path/") {
                format!("{}/{}", exe.trim_end_matches('/'), r)
            } else if let Some(r) = rp.strip_prefix("@loader_path/") {
                format!("{}/{}", loader_dir.trim_end_matches('/'), r)
            } else if rp == "@executable_path" {
                exe.clone()
            } else if rp == "@loader_path" {
                loader_dir.to_string()
            } else {
                rp.clone()
            };
            out.push(format!("{}/{}", expanded.trim_end_matches('/'), rest));
        }
        return out;
    }
    vec![name.to_string()]
}

fn path_dir(p: &str) -> String { path_parent(p).unwrap_or_default() }

/// Find a library: try expanded candidate paths (absolute), then bare base name
/// in the host lib dirs (via find_lib).
fn resolve_lib(h: &dyn Host, name: &str, loader_dir: &str, rpaths: &[String]) -> Option<String> {
    for cand in expand_install_name(name, loader_dir, rpaths) {
        if cand.starts_with('/') && h.read_file(&cand).is_some() {
            return Some(cand);
        }
        if let Some(found) = h.find_lib_with_dirs(&cand, &[]) {
            return Some(found);
        }
    }
    h.find_lib(name)
}

/// Apple framework install names -> our replacement dylib names (for binaries
/// built against the Apple SDK, e.g. ObjC/Clang-built apps).
pub fn framework_alias(name: &str) -> Option<&'static str> {
    // Apple framework install names (as recorded in LC_LOAD_DYLIB by a client
    // linked against the real macOS SDK) map to our same-named dylibs.
    const ALIASES: &[(&str, &str)] = &[
        ("Foundation.framework", "libFoundation.dylib"),
        ("AppKit.framework", "libAppKit.dylib"),
        ("CoreGraphics.framework", "libCoreGraphics.dylib"),
        ("QuartzCore.framework", "libQuartzCore.dylib"),
        ("SwiftUI.framework", "libSwiftUI.dylib"),
        ("Combine.framework", "libCombine.dylib"),
        ("Dispatch.framework", "libDispatch.dylib"),
        ("Metal.framework", "libMetal.dylib"),
        ("CoreText.framework", "libCoreText.dylib"),
        ("Observation.framework", "libObservation.dylib"),
        ("OSLog.framework", "libOSLog.dylib"),
        ("UniformTypeIdentifiers.framework", "libUniformTypeIdentifiers.dylib"),
        ("UserNotifications.framework", "libUserNotifications.dylib"),
        ("Security.framework", "libSecurity.dylib"),
        ("CFNetwork.framework", "libCFNetwork.dylib"),
        ("ImageIO.framework", "libImageIO.dylib"),
        ("CoreVideo.framework", "libCoreVideo.dylib"),
        ("IOSurface.framework", "libIOSurface.dylib"),
        ("SystemConfiguration.framework", "libSystemConfiguration.dylib"),
        ("IOKit.framework", "libIOKit.dylib"),
        ("CoreServices.framework", "libCoreServices.dylib"),
        ("ApplicationServices.framework", "libApplicationServices.dylib"),
        ("Carbon.framework", "libCarbon.dylib"),
        ("OpenGL.framework", "libOpenGL.dylib"),
        ("CloudKit.framework", "libCloudKit.dylib"),
        ("Cocoa.framework", "libCocoa.dylib"),
        ("Quartz.framework", "libQuartz.dylib"),
        ("ScreenCaptureKit.framework", "libScreenCaptureKit.dylib"),
        ("ServiceManagement.framework", "libServiceManagement.dylib"),
        ("DiskArbitration.framework", "libDiskArbitration.dylib"),
        ("Network.framework", "libNetwork.dylib"),
        ("AVFoundation.framework", "libAVFoundation.dylib"),
        ("AVFAudio.framework", "libAVFAudio.dylib"),
        ("CoreImage.framework", "libCoreImage.dylib"),
        ("CoreData.framework", "libCoreData.dylib"),
        ("CryptoKit.framework", "libCryptoKit.dylib"),
        ("libswiftCryptoKit.dylib", "libCryptoKit.dylib"),
        ("WebKit.framework", "libWebKit.dylib"),
        ("PDFKit.framework", "libPDFKit.dylib"),
        ("Charts.framework", "libCharts.dylib"),
        ("MapKit.framework", "libMapKit.dylib"),
        ("CoreLocation.framework", "libCoreLocation.dylib"),
        ("CoreAudio.framework", "libCoreAudio.dylib"),
        ("AudioToolbox.framework", "libAudioToolbox.dylib"),
        ("MediaPlayer.framework", "libMediaPlayer.dylib"),
        ("SpriteKit.framework", "libSpriteKit.dylib"),
        ("SceneKit.framework", "libSceneKit.dylib"),
        ("MetalKit.framework", "libMetalKit.dylib"),
        ("GameKit.framework", "libGameKit.dylib"),
        ("StoreKit.framework", "libStoreKit.dylib"),
        ("HealthKit.framework", "libHealthKit.dylib"),
        ("MusicKit.framework", "libMusicKit.dylib"),
        ("Contacts.framework", "libContacts.dylib"),
        ("EventKit.framework", "libEventKit.dylib"),
        ("PassKit.framework", "libPassKit.dylib"),
        ("CoreBluetooth.framework", "libCoreBluetooth.dylib"),
        ("CoreML.framework", "libCoreML.dylib"),
        ("Vision.framework", "libVision.dylib"),
        ("CoreMotion.framework", "libCoreMotion.dylib"),
        ("AuthenticationServices.framework", "libAuthenticationServices.dylib"),
    ];
    for (fw, lib) in ALIASES {
        if name.starts_with(&format!("/System/Library/Frameworks/{}/", fw)) { return Some(lib); }
    }
    // Swift overlay dylibs under /usr/lib/swift: the overlay for Foundation is
    // merged into our libFoundation.dylib, and the other overlays map to the
    // matching same-named module.
    if let Some(base) = name.strip_prefix("/usr/lib/swift/") {
        let base = base.strip_prefix("macosx/").unwrap_or(base);
        let map: &[(&str, &str)] = &[
            ("libswiftFoundation.dylib", "libFoundation.dylib"),
            ("libswiftObservation.dylib", "libObservation.dylib"),
            ("libswiftDispatch.dylib", "libDispatch.dylib"),
            ("libswiftObjectiveC.dylib", "libObjectiveC.dylib"),
            ("libswiftMetal.dylib", "libMetal.dylib"),
            ("libswiftQuartzCore.dylib", "libQuartzCore.dylib"),
            ("libswiftOSLog.dylib", "libOSLog.dylib"),
            ("libswiftUniformTypeIdentifiers.dylib", "libUniformTypeIdentifiers.dylib"),
            // Swift overlays for C frameworks: our libCoreGraphics/libIOKit/
            // libCoreData/... already carry the Swift types, so map the
            // overlay install names to them (Rectangle/Sparkle bind these).
            ("libswiftCoreFoundation.dylib", "libFoundation.dylib"),
            ("libswiftCoreGraphics.dylib", "libCoreGraphics.dylib"),
            ("libswiftCoreData.dylib", "libCoreData.dylib"),
            ("libswiftIOKit.dylib", "libIOKit.dylib"),
            ("libswiftAVFoundation.dylib", "libAVFoundation.dylib"),
            ("libswiftCoreAudio.dylib", "libCoreAudio.dylib"),
            ("libswiftCoreImage.dylib", "libCoreImage.dylib"),
            ("libswiftAppKit.dylib", "libAppKit.dylib"),
            ("libswiftXPC.dylib", "libXPC.dylib"),
            ("libswiftCoreMIDI.dylib", "libCoreMIDI.dylib"),
            ("libswiftos.dylib", "libos.dylib"),
            ("libswiftsimd.dylib", "libsimd.dylib"),
            ("libswiftSpatial.dylib", "libSpatial.dylib"),
        ];
        for (from, to) in map {
            if base == *from { return Some(to); }
        }
    }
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

/// base-linux Vmm: host `mmap(MAP_FIXED)` / `mprotect` (host-dev feature).
#[cfg(feature = "host-dev")]
pub struct LinuxVmm;

#[cfg(feature = "host-dev")]
impl Vmm for LinuxVmm {
    fn map(&mut self, va: u64, len: u64) -> bool {
        let r = darwulator_hostsys::host().mem_map(va as usize, len as usize, 3, 2 | 0x20 | 0x10, -1, 0);
        r == va as usize
    }
    fn protect(&mut self, va: u64, len: u64, prot: u32) -> bool {
        let mut p = 0i32;
        if prot & 1 != 0 { p |= 1; }
        if prot & 2 != 0 { p |= 2; }
        if prot & 4 != 0 { p |= 4; }
        darwulator_hostsys::host().mem_protect(va as usize, len as usize, p) == 0
    }
    fn copy(&mut self, va: u64, data: &[u8]) {
        unsafe { core::ptr::copy_nonoverlapping(data.as_ptr(), va as *mut u8, data.len()); }
    }
}

/// A [`Host`] whose memory operations go through a pluggable [`Vmm`].
pub struct VmmHost {
    pub vmm: Box<dyn Vmm>,
    pub host_syms: HashMap<String, u64>,
    pub lib_dirs: Vec<String>,
}

impl VmmHost {
    pub fn new(vmm: Box<dyn Vmm>, host_syms: HashMap<String, u64>) -> Self {
        let mut dirs = Vec::new();
        #[cfg(feature = "host-env")]
        {
            if let Ok(v) = std::env::var("DARWULATOR_LIBDIRS") {
                dirs.extend(v.split(':').filter(|s| !s.is_empty()).map(String::from));
            } else {
                dirs.push("tests/swiftlibs".to_string());
                dirs.push("tests/cxx".to_string());
                dirs.push("tests/tier2".to_string());
                dirs.push("/root/work/swiftlibs".to_string());
            }
        }
        VmmHost { vmm, host_syms, lib_dirs: dirs }
    }
    pub fn with_dirs(vmm: Box<dyn Vmm>, host_syms: HashMap<String, u64>, lib_dirs: Vec<String>) -> Self {
        VmmHost { vmm, host_syms, lib_dirs }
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
        // Darwin symbol-variant suffixes ($DARWIN_EXTSN, $INODE64, $NOCANCEL,
        // $UNIX03 ...): resolve the unsuffixed base when the exact form is absent.
        if let Some(base) = name.split('$').next() {
            if let Some(&a) = self.host_syms.get(base) { return Some(a); }
        }
        // Darwin toolchain host helpers (`_dw_*`, implemented in the host-dev
        // libsystem) that have no easyos implementation yet: resolve to the
        // generic no-op stub so the dylib collection still loads.
        if name.starts_with("_dw_") {
            if let Some(&a) = self.host_syms.get("__dw_generic_fallback") { return Some(a); }
        }
        None
    }
    fn read_file(&self, path: &str) -> Option<Vec<u8>> {
        let _ = path;
        // The ring-3 server installs a reader hook (FsSession / rootfs).
        FS_READER.lock();
        let r = unsafe { FS_READER_FN };
        FS_READER.unlock();
        match r {
            Some(f) => f(path),
            None => None,
        }
    }
    fn is_host_lib(&self, name: &str) -> bool {
        if name.contains("CoreFoundation.framework") { return true; }
        if name.ends_with("libCoreFoundation.dylib") { return false; }
        let b = base_name(name);
        matches!(b.as_str(), "libSystem.B.dylib" | "libsystem.B.dylib" | "libobjc.A.dylib")
    }
    fn find_lib(&self, name: &str) -> Option<String> {
        if let Some(mapped) = framework_alias(name) {
            for d in &self.lib_dirs {
                let p = path_join(d, mapped);
                if self.read_file(&p).is_some() { return Some(p); }
            }
        }
        if let Some(rest) = name.strip_prefix("@rpath/").or_else(|| name.strip_prefix("@loader_path/")) {
            for d in &self.lib_dirs {
                let p = path_join(d, rest);
                if self.read_file(&p).is_some() { return Some(p); }
            }
            return None;
        }
        let b = base_name(name);
        for d in &self.lib_dirs {
            let p = path_join(d, &b);
            if self.read_file(&p).is_some() { return Some(p); }
        }
        if self.read_file(name).is_some() { return Some(name.to_string()); }
        None
    }
}

/// Global file-reader hook for the no_std VmmHost (installed by darwinserver:
/// reads from the easyos FsSession / embedded rootfs).
struct FsReaderLock(core::sync::atomic::AtomicBool);
impl FsReaderLock {
    const fn new() -> FsReaderLock { FsReaderLock(core::sync::atomic::AtomicBool::new(false)) }
    fn lock(&self) { while self.0.compare_exchange(false, true, core::sync::atomic::Ordering::Acquire, core::sync::atomic::Ordering::Relaxed).is_err() { core::hint::spin_loop(); } }
    fn unlock(&self) { self.0.store(false, core::sync::atomic::Ordering::Release); }
}
static FS_READER: FsReaderLock = FsReaderLock::new();
static mut FS_READER_FN: Option<fn(&str) -> Option<Vec<u8>>> = None;

/// Install the host file reader used by `VmmHost::read_file`/`find_lib`.
pub fn set_fs_reader(f: fn(&str) -> Option<Vec<u8>>) {
    FS_READER.lock();
    unsafe { FS_READER_FN = Some(f); }
    FS_READER.unlock();
}

/// Linux in-process host: mmap at absolute addresses, host symbols from tables
/// (host-dev feature; the ring-3 server uses VmmHost + EasyrtVmm).
#[cfg(feature = "host-dev")]
pub struct LinuxHost {
    pub host_syms: HashMap<String, u64>,
    pub lib_dirs: Vec<PathBuf>,
}

#[cfg(feature = "host-dev")]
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
            dirs.push(PathBuf::from("tests/cxx"));
            dirs.push(PathBuf::from("tests/tier2"));
            dirs.push(PathBuf::from("/root/work/swiftlibs"));
        }
        LinuxHost { host_syms, lib_dirs: dirs }
    }
}

#[cfg(feature = "host-dev")]
impl Host for LinuxHost {
    fn map(&mut self, va: u64, len: u64) -> bool {
        let r = darwulator_hostsys::host().mem_map(va as usize, len as usize, 1 | 2, 2 | 0x20 | 0x10, -1, 0);
        r == va as usize
    }
    fn protect(&mut self, va: u64, len: u64, prot: u32) -> bool {
        let mut p = 0i32;
        if prot & 1 != 0 { p |= 1; }
        if prot & 2 != 0 { p |= 2; }
        if prot & 4 != 0 { p |= 4; }
        darwulator_hostsys::host().mem_protect(va as usize, len as usize, p) == 0
    }
    fn copy(&mut self, va: u64, data: &[u8]) {
        unsafe { core::ptr::copy_nonoverlapping(data.as_ptr(), va as *mut u8, data.len()); }
    }
    fn resolve_host(&self, name: &str) -> Option<u64> {
        if let Some(&a) = self.host_syms.get(name) { return Some(a); }
        if let Some(rest) = name.strip_prefix('_') {
            if let Some(&a) = self.host_syms.get(rest) { return Some(a); }
        }
        // Darwin symbol-variant suffixes ($DARWIN_EXTSN, $INODE64, $NOCANCEL,
        // $UNIX03 ...): resolve the unsuffixed base when the exact form is absent.
        if let Some(base) = name.split('$').next() {
            if let Some(&a) = self.host_syms.get(base) { return Some(a); }
        }
        None
    }
    fn read_file(&self, path: &str) -> Option<Vec<u8>> {
        std::fs::read(path).ok()
    }
    fn is_host_lib(&self, name: &str) -> bool {
        if name.contains("CoreFoundation.framework") { return true; }
        // Swift CoreFoundation overlay module dylib (libCoreFoundation.dylib)
        if name.ends_with("libCoreFoundation.dylib") { return false; }
        let b = base_name(name);
        matches!(b.as_str(), "libSystem.B.dylib" | "libsystem.B.dylib" | "libobjc.A.dylib")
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
        // libCoreFoundation.dylib is not a framework alias; find it by base name.
        if name.ends_with("libCoreFoundation.dylib") {
            for d in &self.lib_dirs {
                let p = d.join("libCoreFoundation.dylib");
                if p.is_file() { return Some(p.to_string_lossy().into_owned()); }
            }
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
        if seg.vmsize > 0x8000_0000 || seg.vmaddr.checked_add(seg.vmsize).is_none() {
            return Err(format!("segment {} has unreasonable vmsize {:#x}", seg.name, seg.vmsize));
        }
        if seg.vmaddr % 0x1000 != 0 {
            return Err(format!("segment {} vmaddr {:#x} is not page aligned", seg.name, seg.vmaddr));
        }
        let va = seg.vmaddr + slide;
        if !h.map(va, seg.vmsize) {
            return Err(format!("map {} at {:#x} len {:#x} failed", seg.name, va, seg.vmsize));
        }
        let fsz = seg.filesize.min(seg.vmsize) as usize;
        if fsz > 0 {
            let fo = seg.fileoff as usize;
            if fo > file.len() || fo + fsz > file.len() {
                return Err(format!("segment {} file range exceeds file size", seg.name));
            }
            h.copy(va, &file[fo..fo + fsz]);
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
    load_dylibs_inner(h, main_file, next_base)
}

fn load_dylibs_inner(
    h: &mut dyn Host,
    main_file: &[u8],
    next_base: &mut u64,
) -> Result<Vec<Lib>, String> {
    let mut libs: Vec<Lib> = Vec::new();
    let mut seen: HashSet<String> = HashSet::new();
    let mut all_syms: HashMap<String, u64> = HashMap::new();

    // Per-library search context recorded for the whole load (dependency
    // resolution happens before mapping, so we carry rpaths down the recursion).
    fn load_one(
        h: &mut dyn Host,
        key: &str,
        file: Vec<u8>,
        next_base: &mut u64,
        libs: &mut Vec<Lib>,
        seen: &mut HashSet<String>,
        all_syms: &mut HashMap<String, u64>,
        stack: &mut Vec<String>,
        inherited_rpaths: &[String],
    ) -> Result<(), String> {
        if seen.contains(key) { return Ok(()); }
        if stack.iter().any(|k| k == key) { return Err(format!("dylib cycle at {key}")); }
        let m = darwulator_loader::parse(&file)?;
        if m.filetype != darwulator_loader::MH_DYLIB { return Ok(()); }
        stack.push(key.to_string());
        // This image's search paths: its own LC_RPATH entries followed by the
        // inherited rpaths (dyld semantics: loader's rpaths chain upward).
        let mut my_rpaths: Vec<String> = m.rpaths.iter().filter(|r| !r.starts_with("@loader_path")).cloned().collect();
        my_rpaths.extend(inherited_rpaths.iter().cloned());
        let loader_dir = path_dir(key);
        for (i, dep) in m.dylibs.iter().enumerate() {
            if h.is_host_lib(dep) { continue; }
            let weak = m.dylib_flags.get(i).map(|f| f.0).unwrap_or(false);
            let dkey = dep_key(dep);
            if seen.contains(&dkey) || dkey == key { continue; }
            let dpath = match resolve_lib(h, dep, &loader_dir, &my_rpaths) {
                Some(p) => p,
                None if weak => continue, // weak dylib missing: bind to 0
                None => return Err(format!("dylib not found: {dep} (needed by {key})")),
            };
            let dfile = match h.read_file(&dpath) {
                Some(f) => f,
                None if weak => continue,
                None => return Err(format!("read {dpath} failed")),
            };
            // A dylib's own @loader_path rpaths are relative to its location.
            let mut dep_rpaths: Vec<String> = Vec::new();
            if let Ok(dm) = darwulator_loader::parse(&dfile) {
                let ddir = path_dir(&dpath);
                for rp in &dm.rpaths {
                    if let Some(rest) = rp.strip_prefix("@loader_path/") {
                        dep_rpaths.push(format!("{}/{}", ddir.trim_end_matches('/'), rest));
                    } else if rp == "@loader_path" {
                        dep_rpaths.push(ddir.clone());
                    }
                }
            }
            dep_rpaths.extend(my_rpaths.iter().cloned());
            load_one(h, &dkey, dfile, next_base, libs, seen, all_syms, stack, &dep_rpaths)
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
        // Absolute exports (N_ABS) keep their literal value as the address.
        for (name, value) in darwulator_loader::take_absolute_exports() {
            exports.insert(name, value);
        }
        // Re-exported symbols: forward to the dependency's exports (ordinal is
        // 1-based into m.dylibs).
        let reexports = darwulator_loader::take_reexports();
        for (exported, ordinal, imported) in reexports {
            if ordinal >= 1 && ordinal <= m.dylibs.len() {
                let dep = &m.dylibs[ordinal - 1];
                let dkey = dep_key(dep);
                if let Some(dep_lib) = libs.iter().find(|l| l.path == dkey) {
                    if let Some(&addr) = dep_lib.exports.get(&imported).or_else(|| dep_lib.exports.get(imported.trim_start_matches('_'))) {
                        exports.insert(exported, addr);
                    }
                }
            }
        }
        for (k, v) in &exports { all_syms.insert(k.clone(), *v); }
        libs.push(Lib { path: key.to_string(), file, base, slide, exports, macho: m, mapped });
        seen.insert(key.to_string());
        Ok(())
    }

    let mm = darwulator_loader::parse(main_file)?;
    if mm.filetype == darwulator_loader::MH_EXECUTE {
        let mut stack = Vec::new();
        let mut main_rpaths: Vec<String> = mm.rpaths.iter().filter(|r| !r.starts_with("@loader_path")).cloned().collect();
        let loader_dir = executable_dir();
        for rp in &mm.rpaths {
            if let Some(rest) = rp.strip_prefix("@loader_path/") {
                main_rpaths.push(format!("{}/{}", loader_dir.trim_end_matches('/'), rest));
            } else if rp == "@loader_path" {
                main_rpaths.push(loader_dir.clone());
            }
        }
        for (i, dep) in mm.dylibs.iter().enumerate() {
            if h.is_host_lib(dep) { continue; }
            let weak = mm.dylib_flags.get(i).map(|f| f.0).unwrap_or(false);
            let dkey = dep_key(dep);
            if seen.contains(&dkey) { continue; }
            let dpath = match resolve_lib(h, dep, &loader_dir, &main_rpaths) {
                Some(p) => p,
                None if weak => continue,
                None => return Err(format!("dylib not found: {dep}")),
            };
            let dfile = match h.read_file(&dpath) {
                Some(f) => f,
                None if weak => continue,
                None => return Err(format!("read {dpath} failed")),
            };
            let mut dep_rpaths: Vec<String> = Vec::new();
            if let Ok(dm) = darwulator_loader::parse(&dfile) {
                let ddir = path_dir(&dpath);
                for rp in &dm.rpaths {
                    if let Some(rest) = rp.strip_prefix("@loader_path/") {
                        dep_rpaths.push(format!("{}/{}", ddir.trim_end_matches('/'), rest));
                    } else if rp == "@loader_path" {
                        dep_rpaths.push(ddir.clone());
                    }
                }
            }
            dep_rpaths.extend(main_rpaths.iter().cloned());
            load_one(h, &dkey, dfile, next_base, &mut libs, &mut seen, &mut all_syms, &mut stack, &dep_rpaths)
                .map_err(|e| format!("{e}\n  in {dep}"))?;
        }
    }

    // Fixups: dependencies first.
    {
        let combined: HashMap<String, u64> = {
            let mut c = all_syms.clone();
            for (k, v) in libs.iter().flat_map(|l| l.exports.iter()) { c.entry(k.clone()).or_insert(*v); }
            // main executable's exported symbols are visible to all libraries
            // (flat namespace, e.g. __mh_execute_header).
            let main_m = darwulator_loader::parse(main_file)?;
            if let Ok(exps) = darwulator_loader::parse_exports(main_file, &main_m) {
                for (k, a) in exps { c.entry(k).or_insert(main_m.base + a); }
            }
            c
        };
        for lib in libs.iter_mut() {
            let file = lib.file.clone();
            let macho = lib.macho.clone();
            let slide = lib.slide;
            let host_syms = collect_host_symbols(h, &file, &macho)?;
            let res = |name: &str| -> Option<u64> {
                // Swift dynamic-thunk symbols (`...Tj`) alias the eager function
                // implementation `...F` (same ABI for direct calls).
                let alt = sw_thunk_alias(name);
                let names: [&str; 2] = [name, alt.as_deref().unwrap_or(name)];
                for n in names {
                    if let Some(&a) = host_syms.get(n) { return Some(a); }
                    if let Some(&a) = combined.get(n) { return Some(a); }
                    if let Some(rest) = n.strip_prefix('_') {
                        if let Some(&a) = host_syms.get(rest) { return Some(a); }
                        if let Some(&a) = combined.get(rest) { return Some(a); }
                    }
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

/// Swift dynamic-thunk symbols end in `Tj` (`...FTj`): the eager implementation
/// is the same mangled name with `Tj` replaced by `F` (or just dropped).
fn sw_thunk_alias(name: &str) -> Option<String> {
    let base = name.strip_suffix("Tj")?;
    // `...FTj` strips to `...F` already; `...XTj` becomes `...XF`.
    // Method/property thunks keep the accessor suffix (vg/vs/vM/...).
    if base.ends_with('F') || base.ends_with("vg") || base.ends_with("vs") || base.ends_with("vM")
        || base.ends_with("Ma") || base.ends_with("Mn") || base.ends_with("N") {
        Some(base.to_string())
    } else {
        Some(format!("{base}F"))
    }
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
    load_exec_inner(h, file, libs)
}

fn load_exec_inner(h: &mut dyn Host, file: &[u8], libs: &[Lib]) -> Result<Lib, String> {
    let m = darwulator_loader::parse(file)?;
    let slide = 0u64;
    let mapped = map_segments(h, file, &m, slide)?;
    let mut combined: HashMap<String, u64> = HashMap::new();
    for lib in libs { for (k, v) in &lib.exports { combined.insert(k.clone(), *v); } }
    // The executable's own exports (e.g. main's __mh_execute_header) are also
    // visible to its own binds.
    if let Ok(exps) = darwulator_loader::parse_exports(file, &m) {
        for (name, addr) in exps { combined.entry(name).or_insert(m.base + slide + addr); }
    }
    // Flat namespace: the executable's own exports are visible to its binds
    // (e.g. weak ABI-tagged inline definitions emitted by libc++ headers).
    for (name, addr) in darwulator_loader::parse_exports(file, &m)? {
        combined.insert(name, m.base + slide + addr);
    }
    for (name, value) in darwulator_loader::take_absolute_exports() {
        combined.insert(name, value);
    }
    let host_syms = collect_host_symbols(h, file, &m)?;
    let res = |name: &str| -> Option<u64> {
        let alt = sw_thunk_alias(name);
        let names: [&str; 2] = [name, alt.as_deref().unwrap_or(name)];
        for n in names {
            if let Some(&a) = host_syms.get(n) { return Some(a); }
            if let Some(&a) = combined.get(n) { return Some(a); }
            if let Some(rest) = n.strip_prefix('_') {
                if let Some(&a) = host_syms.get(rest) { return Some(a); }
                if let Some(&a) = combined.get(rest) { return Some(a); }
            }
        }
        None
    };
    let exports = apply_fixups_with(h, file, &m, slide, &res)?;
    Ok(Lib { path: "main".into(), file: file.to_vec(), base: m.base, slide, exports, macho: m, mapped })
}
