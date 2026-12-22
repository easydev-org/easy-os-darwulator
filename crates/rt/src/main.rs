//! rt — base-linux runner: loads a Mach-O image and its dyld-style dylibs
//! with the loader and runs it against the Rust libSystem + objc runtime.
//! (The easyos backend will be a ring-3 `darwinserver` over easyrt mechanisms,
//! sibling of unixulator's linuxserver.)

use std::collections::{HashMap, HashSet};
use std::path::{Path, PathBuf};

pub struct Lib {
    pub path: String,
    pub file: Vec<u8>,
    pub base: u64,
    pub slide: u64,
    pub exports: HashMap<String, u64>,
    pub macho: darwulator_loader::MachO,
    pub mapped: Vec<(u64, u64)>,
}

fn is_host_lib(name: &str) -> bool {
    let b = Path::new(name).file_name().and_then(|s| s.to_str()).unwrap_or(name);
    matches!(b, "libSystem.B.dylib" | "libsystem.B.dylib" | "libobjc.A.dylib" | "libc++.1.dylib" | "libc++abi.dylib")
}

fn lib_dirs() -> Vec<PathBuf> {
    if let Ok(v) = std::env::var("DARWULATOR_LIBDIRS") {
        return v.split(':').filter(|s| !s.is_empty()).map(PathBuf::from).collect();
    }
    let mut v = Vec::new();
    if let Ok(exe) = std::env::current_exe() {
        if let Some(d) = exe.parent() {
            v.push(d.join("swiftlibs"));
            if let Some(d2) = d.parent() {
                if let Some(d3) = d2.parent() {
                    v.push(d3.join("tests/swiftlibs"));
                    v.push(d3.join("swiftlibs"));
                }
            }
        }
    }
    v.push(PathBuf::from("tests/swiftlibs"));
    v.push(PathBuf::from("/root/work/swiftlibs"));
    v
}

fn find_lib(name: &str) -> Option<PathBuf> {
    if let Some(rest) = name.strip_prefix("@rpath/").or_else(|| name.strip_prefix("@loader_path/")) {
        for d in lib_dirs() {
            let p = d.join(rest);
            if p.is_file() { return Some(p); }
        }
        return None;
    }
    let base = Path::new(name).file_name()?.to_str()?;
    for d in lib_dirs() {
        let p = d.join(base);
        if p.is_file() { return Some(p); }
    }
    // bare relative/absolute path
    let p = PathBuf::from(name);
    if p.is_file() { return Some(p); }
    None
}

/// Load an image and its non-host dylibs (recursively, dependencies first).
fn load_tree(
    file: Vec<u8>,
    key: &str,
    next_base: &mut u64,
    host_resolver: &dyn Fn(&str) -> Option<u64>,
) -> Result<(Vec<Lib>, Option<Lib>, HashMap<String, u64>), String> {
    let mut libs: Vec<Lib> = Vec::new();
    let mut seen: HashSet<String> = HashSet::new();
    let mut all_syms: HashMap<String, u64> = HashMap::new();

    fn load_one(
        key: &str,
        file: Vec<u8>,
        next_base: &mut u64,
        host_resolver: &dyn Fn(&str) -> Option<u64>,
        libs: &mut Vec<Lib>,
        seen: &mut HashSet<String>,
        all_syms: &mut HashMap<String, u64>,
        stack: &mut Vec<String>,
    ) -> Result<(), String> {
        if seen.contains(key) { return Ok(()); }
        if stack.iter().any(|k| k == key) {
            return Err(format!("dylib dependency cycle at {key}"));
        }
        let m = darwulator_loader::parse(&file)?;
        if m.filetype == darwulator_loader::MH_DYLIB {
            stack.push(key.to_string());
            // Load dependencies first.
            for dep in &m.dylibs {
                if is_host_lib(dep) { continue; }
                let dkey = Path::new(dep).file_name().and_then(|s| s.to_str()).unwrap_or(dep).to_string();
                if seen.contains(&dkey) { continue; }
                let dpath = find_lib(dep).ok_or_else(|| format!("dylib not found: {dep} (needed by {key})"))?;
                let dfile = std::fs::read(&dpath).map_err(|e| format!("read {}: {e}", dpath.display()))?;
                load_one(&dkey, dfile, next_base, host_resolver, libs, seen, all_syms, stack)
                    .map_err(|e| format!("{e}\n  in dependency {dep} of {key}"))?;
            }
            stack.pop();
            let base = *next_base;
            *next_base += 0x1_0000_0000; // 4 GiB apart
            let slide = base.wrapping_sub(m.base);
            let (m, mapped) = darwulator_loader::map_image(&file, slide)?;
            let mut exports = HashMap::new();
            for (name, addr) in darwulator_loader::parse_exports(&file, &m)? {
                exports.insert(name, m.base + slide + addr);
            }
            for (k, v) in &exports { all_syms.insert(k.clone(), *v); }
            libs.push(Lib { path: key.to_string(), file, base, slide, exports, macho: m.clone(), mapped });
            seen.insert(key.to_string());
        }
        Ok(())
    }

    let mut stack = Vec::new();
    // Discover and map dependencies of the main image.
    let mm = darwulator_loader::parse(&file)?;
    if mm.filetype == darwulator_loader::MH_EXECUTE {
        for dep in &mm.dylibs {
            if is_host_lib(dep) { continue; }
            let dkey = Path::new(dep).file_name().and_then(|s| s.to_str()).unwrap_or(dep).to_string();
            if seen.contains(&dkey) { continue; }
            let dpath = find_lib(dep).ok_or_else(|| format!("dylib not found: {dep}"))?;
            let dfile = std::fs::read(&dpath).map_err(|e| format!("read {}: {e}", dpath.display()))?;
            load_one(&dkey, dfile, next_base, host_resolver, &mut libs, &mut seen, &mut all_syms, &mut stack)
                .map_err(|e| format!("{e}\n  in {dep}"))?;
        }
    }

    // Now apply fixups for each library (dependencies first in `libs`).
    {
        let combined: HashMap<String, u64> = {
            let mut c = all_syms.clone();
            // host symbols take precedence
            for (k, v) in libs.iter().flat_map(|l| l.exports.iter()) { c.entry(k.clone()).or_insert(*v); }
            c
        };
        let res = |name: &str| -> Option<u64> {
            if let Some(a) = host_resolver(name) { return Some(a); }
            if let Some(&a) = combined.get(name) { return Some(a); }
            if let Some(rest) = name.strip_prefix('_') {
                if let Some(a) = host_resolver(rest) { return Some(a); }
                if let Some(&a) = combined.get(rest) { return Some(a); }
            }
            None
        };
        for lib in libs.iter_mut() {
            let _ = darwulator_loader::apply_fixups(&lib.file, &lib.macho, lib.slide, &res)
                .map_err(|e| format!("fixups {}: {e}", lib.path))?;
        }
    }

    let _ = key;
    Ok((libs, None, all_syms))
}

pub fn run_macho(file: &[u8]) -> Result<i64, String> {
    let mut syms: HashMap<String, u64> = HashMap::new();
    darwulator_objc::objc_init();
    for (name, addr) in darwulator_libsystem::symbol_table() {
        syms.insert(name.to_string(), addr as u64);
    }
    for (name, addr) in darwulator_objc::symbol_table() {
        syms.insert(name.to_string(), addr as u64);
    }
    let host: HashMap<String, u64> = syms.clone();

    let mut next_base: u64 = 0x2_0000_0000;
    let (libs, _unused, _all) = load_tree(file.to_vec(), "main", &mut next_base, &|name: &str| {
        if let Some(&a) = host.get(name) { return Some(a); }
        if let Some(rest) = name.strip_prefix('_') {
            if let Some(&a) = host.get(rest) { return Some(a); }
        }
        None
    })?;

    // Merge dylib exports for the main image.
    for lib in &libs {
        for (k, v) in &lib.exports { syms.insert(k.clone(), *v); }
    }

    let img = darwulator_loader::load_in_process(file, &darwulator_loader::resolver(&syms))?;
    // Register images for dladdr.
    {
        let mut pathbuf = b"main\0".to_vec();
        unsafe { darwulator_libsystem::dw_register_image(img.macho.base as usize, (img.macho.base + 0x1000_0000) as usize, pathbuf.as_mut_ptr()); }
        std::mem::forget(pathbuf);
        for lib in &libs {
            let mut p = lib.path.clone().into_bytes();
            p.push(0);
            let ptr = p.as_ptr();
            std::mem::forget(p);
            let end = lib.base + 0x1000_0000;
            unsafe { darwulator_libsystem::dw_register_image(lib.base as usize, end as usize, ptr); }
        }
    }
    eprintln!(
        "[darwulator] loaded image base={:#x} entry={:#x} segments={} dylibs={:?}",
        img.macho.base,
        img.macho.entry.unwrap_or(0),
        img.macho.segments.len(),
        img.macho.dylibs
    );

    // Run image initializers (C++ static constructors of dylibs, dependency order).
    for lib in &libs {
        let n = darwulator_loader::run_init_offsets(&lib.file, &lib.macho, lib.slide)?;
        if n > 0 { eprintln!("[darwulator] {}: {} initializer(s)", lib.path, n); }
    }
    Ok(darwulator_loader::run_in_process(&img))
}

fn main() {
    let args: Vec<String> = std::env::args().collect();
    if args.len() < 2 {
        eprintln!("usage: darwulator-rt <macho>");
        std::process::exit(2);
    }
    darwulator_libsystem::init_args(&args);
    let data = match std::fs::read(&args[1]) {
        Ok(d) => d,
        Err(e) => { eprintln!("read {}: {e}", args[1]); std::process::exit(1); }
    };
    match run_macho(&data) {
        Ok(rc) => std::process::exit(rc as i32),
        Err(e) => { eprintln!("[darwulator] error: {e}"); std::process::exit(1); }
    }
}
