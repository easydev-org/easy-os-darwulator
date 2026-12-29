//! fs_session — backend abstraction for the Foundation file-system shims.
//!
//! On base-linux the default backend is [`HostFs`] (Rust std over the host
//! Linux filesystem). On easyos the `darwinserver` installs an [`FsSession`]
//! backend (the easyrt `FsSession` VFS protocol: SIZE/READ/STAT/SET_ROOT +
//! READDIR/READLINK) with [`install`], and every `dw_fs_*` symbol routes
//! through it. This keeps the Foundation layer backend-agnostic: the same
//! `NSFileManager`/`NSString(contentsOfFile:)` code works on both.

use std::sync::Mutex;

/// File-system session interface. Implementations return `None`/`-1` on error
/// (matching the C ABI of the `dw_fs_*` shims).
pub trait FsSession: Send + Sync {
    fn read_file(&self, path: &str) -> Option<Vec<u8>>;
    fn write_file(&self, path: &str, data: &[u8]) -> bool;
    fn exists(&self, path: &str) -> bool;
    fn is_dir(&self, path: &str) -> bool;
    fn remove(&self, path: &str) -> bool;
    fn mkdir(&self, path: &str, recursive: bool) -> bool;
    fn listdir(&self, path: &str) -> Option<Vec<String>>;
    fn size(&self, path: &str) -> i64;
    fn mtime(&self, path: &str) -> f64;
    fn mode(&self, path: &str) -> u32;
    fn copy(&self, src: &str, dst: &str) -> bool;
    fn move_path(&self, src: &str, dst: &str) -> bool;
    fn current_dir(&self) -> Option<String>;
    // Optional capabilities (default: unsupported).
    fn symlink(&self, _target: &str, _link: &str) -> bool { false }
    fn read_link(&self, _path: &str) -> Option<String> { None }
    fn realpath(&self, path: &str) -> Option<String> { Some(path.to_owned()) }
    fn change_dir(&self, _path: &str) -> bool { false }
    fn set_mode(&self, _path: &str, _mode: u32) -> bool { false }
}

/// Base-linux backend: the host Linux filesystem via Rust std.
pub struct HostFs;

impl FsSession for HostFs {
    fn read_file(&self, path: &str) -> Option<Vec<u8>> {
        std::fs::read(crate::tmp_redirect::map_str(path)).ok()
    }
    fn write_file(&self, path: &str, data: &[u8]) -> bool {
        std::fs::write(crate::tmp_redirect::map_str(path), data).is_ok()
    }
    fn exists(&self, path: &str) -> bool {
        std::path::Path::new(&crate::tmp_redirect::map_str(path)).exists()
    }
    fn is_dir(&self, path: &str) -> bool {
        std::path::Path::new(&crate::tmp_redirect::map_str(path)).is_dir()
    }
    fn remove(&self, path: &str) -> bool {
        let mapped = crate::tmp_redirect::map_str(path);
        let p = std::path::Path::new(&mapped);
        let r = if p.is_dir() { std::fs::remove_dir_all(p) } else { std::fs::remove_file(p) };
        r.is_ok()
    }
    fn mkdir(&self, path: &str, recursive: bool) -> bool {
        let mapped = crate::tmp_redirect::map_str(path);
        let p = std::path::Path::new(&mapped);
        let r = if recursive { std::fs::create_dir_all(p) } else { std::fs::create_dir(p) };
        r.is_ok()
    }
    fn listdir(&self, path: &str) -> Option<Vec<String>> {
        let mapped = crate::tmp_redirect::map_str(path);
        let rd = std::fs::read_dir(&mapped).ok()?;
        let mut names: Vec<String> = rd.filter_map(|e| e.ok())
            .map(|e| e.file_name().to_string_lossy().into_owned()).collect();
        names.sort();
        Some(names)
    }
    fn size(&self, path: &str) -> i64 {
        std::fs::metadata(crate::tmp_redirect::map_str(path)).map(|m| m.len() as i64).unwrap_or(-1)
    }
    fn mtime(&self, path: &str) -> f64 {
        match std::fs::metadata(crate::tmp_redirect::map_str(path)).and_then(|m| m.modified()) {
            Ok(t) => t.duration_since(std::time::UNIX_EPOCH).map(|d| d.as_secs_f64()).unwrap_or(-1.0),
            Err(_) => -1.0,
        }
    }
    fn mode(&self, path: &str) -> u32 {
        use std::os::unix::fs::MetadataExt;
        std::fs::metadata(crate::tmp_redirect::map_str(path)).map(|m| m.mode()).unwrap_or(0)
    }
    fn copy(&self, src: &str, dst: &str) -> bool {
        fn copy_rec(sp: &std::path::Path, dp: &std::path::Path) -> std::io::Result<()> {
            let md = std::fs::metadata(sp)?;
            if md.is_dir() {
                std::fs::create_dir_all(dp)?;
                for e in std::fs::read_dir(sp)? {
                    let e = e?;
                    copy_rec(&e.path(), &dp.join(e.file_name()))?;
                }
                Ok(())
            } else {
                if let Some(par) = dp.parent() {
                    if !par.as_os_str().is_empty() { let _ = std::fs::create_dir_all(par); }
                }
                std::fs::copy(sp, dp).map(|_| ())
            }
        }
        let ms = crate::tmp_redirect::map_str(src);
        let md = crate::tmp_redirect::map_str(dst);
        copy_rec(std::path::Path::new(&ms), std::path::Path::new(&md)).is_ok()
    }
    fn move_path(&self, src: &str, dst: &str) -> bool {
        let ms = crate::tmp_redirect::map_str(src);
        let md = crate::tmp_redirect::map_str(dst);
        std::fs::rename(ms, md).is_ok()
    }
    fn current_dir(&self) -> Option<String> {
        let p = std::env::current_dir().ok()?.to_string_lossy().into_owned();
        // Present a redirected $TMPDIR back to guests as `/tmp` (host-only).
        if let Ok(pfx) = std::env::var("DW_TMP_REDIR") {
            let pfx = pfx.trim_end_matches('/');
            if !pfx.is_empty() {
                if p == pfx { return Some("/tmp".to_string()); }
                if let Some(rest) = p.strip_prefix(&format!("{}/", pfx)) {
                    return Some(format!("/tmp/{}", rest));
                }
            }
        }
        Some(p)
    }
    fn symlink(&self, target: &str, link: &str) -> bool {
        let ml = crate::tmp_redirect::map_str(link);
        std::os::unix::fs::symlink(target, ml).is_ok()
    }
    fn read_link(&self, path: &str) -> Option<String> {
        std::fs::read_link(crate::tmp_redirect::map_str(path)).ok().map(|p| p.to_string_lossy().into_owned())
    }
    fn realpath(&self, path: &str) -> Option<String> {
        std::fs::canonicalize(crate::tmp_redirect::map_str(path)).ok().map(|p| p.to_string_lossy().into_owned())
    }
    fn change_dir(&self, path: &str) -> bool {
        std::env::set_current_dir(crate::tmp_redirect::map_str(path)).is_ok()
    }
    fn set_mode(&self, path: &str, mode: u32) -> bool {
        use std::os::unix::fs::PermissionsExt;
        std::fs::set_permissions(crate::tmp_redirect::map_str(path), std::fs::Permissions::from_mode(mode)).is_ok()
    }
}

static INSTALLED: Mutex<Option<&'static dyn FsSession>> = Mutex::new(None);
static HOST: HostFs = HostFs;

/// Install a custom FsSession backend (used by `darwinserver` on easyos).
pub fn install(fs: &'static dyn FsSession) {
    if let Ok(mut g) = INSTALLED.lock() { *g = Some(fs); }
}

/// Run `f` with the active backend (installed session, else [`HostFs`]).
pub fn with_fs<R>(f: impl FnOnce(&dyn FsSession) -> R) -> R {
    let custom = INSTALLED.lock().ok().and_then(|g| *g);
    match custom {
        Some(fs) => f(fs),
        None => f(&HOST),
    }
}

// ---- in-memory FsSession (test hook / reference implementation) ----

use std::collections::BTreeMap;

struct MemFs {
    files: Mutex<BTreeMap<String, Vec<u8>>>,
    dirs: Mutex<Vec<String>>,
    cwd: Mutex<String>,
}

impl FsSession for MemFs {
    fn read_file(&self, path: &str) -> Option<Vec<u8>> {
        self.files.lock().ok()?.get(path).cloned()
    }
    fn write_file(&self, path: &str, data: &[u8]) -> bool {
        if let Ok(mut f) = self.files.lock() { f.insert(path.to_owned(), data.to_vec()); true } else { false }
    }
    fn exists(&self, path: &str) -> bool {
        self.files.lock().map(|f| f.contains_key(path)).unwrap_or(false)
            || self.dirs.lock().map(|d| d.iter().any(|x| x == path)).unwrap_or(false)
    }
    fn is_dir(&self, path: &str) -> bool {
        self.dirs.lock().map(|d| d.iter().any(|x| x == path)).unwrap_or(false)
    }
    fn remove(&self, path: &str) -> bool {
        if let Ok(mut f) = self.files.lock() { if f.remove(path).is_some() { return true; } }
        if let Ok(mut d) = self.dirs.lock() { if let Some(i) = d.iter().position(|x| x == path) { d.remove(i); return true; } }
        false
    }
    fn mkdir(&self, path: &str, recursive: bool) -> bool {
        let _ = recursive;
        if let Ok(mut d) = self.dirs.lock() {
            if !d.iter().any(|x| x == path) { d.push(path.to_owned()); }
            true
        } else { false }
    }
    fn listdir(&self, path: &str) -> Option<Vec<String>> {
        let prefix = if path.ends_with('/') { path.to_owned() } else { format!("{}/", path) };
        let mut out = Vec::new();
        if let Ok(f) = self.files.lock() {
            for k in f.keys() {
                if let Some(rest) = k.strip_prefix(&prefix) {
                    if !rest.is_empty() && !rest.contains('/') { out.push(rest.to_owned()); }
                }
            }
        }
        out.sort();
        Some(out)
    }
    fn size(&self, path: &str) -> i64 {
        self.files.lock().ok().and_then(|f| f.get(path).map(|v| v.len() as i64)).unwrap_or(-1)
    }
    fn mtime(&self, _path: &str) -> f64 { 0.0 }
    fn mode(&self, _path: &str) -> u32 { 0o100644 }
    fn copy(&self, src: &str, dst: &str) -> bool {
        let Some(v) = self.read_file(src) else { return false; };
        self.write_file(dst, &v)
    }
    fn move_path(&self, src: &str, dst: &str) -> bool {
        let Some(v) = self.read_file(src) else { return false; };
        self.remove(src);
        self.write_file(dst, &v)
    }
    fn current_dir(&self) -> Option<String> {
        self.cwd.lock().ok().map(|c| c.clone())
    }
    fn change_dir(&self, path: &str) -> bool {
        if self.is_dir(path) { if let Ok(mut c) = self.cwd.lock() { *c = path.to_owned(); return true; } }
        false
    }
}

static MEMFS: std::sync::OnceLock<MemFs> = std::sync::OnceLock::new();

pub fn install_memtest() {
    let fs = MEMFS.get_or_init(|| MemFs {
        files: Mutex::new(BTreeMap::new()),
        dirs: Mutex::new(vec!["/mem".to_owned()]),
        cwd: Mutex::new("/mem".to_owned()),
    });
    install(fs);
}

// ---- read-only CUBEIMG1 image backend (easyos imagefs layout) -------------
//
// The easyos `imagefs_rs` server serves a `CUBEIMG1` rootfs image over the
// FsSession protocol (SOP_SIZE/READ/STAT/READDIR/READLINK). `ImageFs` reads
// the same image bytes directly, so the Foundation layer can be exercised
// against the easyos rootfs image on base-linux. Writes fail (read-only).

struct ImageEnt {
    path: String,
    kind: u8, // 0 file, 1 dir, 2 symlink
    mode: u32,
    size: u32,
    data_off: u32,
}

pub struct ImageFs {
    data: Vec<u8>,
    ents: Vec<ImageEnt>,
}

fn rd32(b: &[u8], o: usize) -> u32 {
    u32::from_le_bytes([b[o], b[o + 1], b[o + 2], b[o + 3]])
}

impl ImageFs {
    /// Parse a CUBEIMG1 image (header: magic[8], n u32, tbl u32, blob u32;
    /// entry: path_off u32, path_len u32, kind u8, pad[3], mode u32,
    /// size u32, data_off u32).
    pub fn parse(data: Vec<u8>) -> Option<ImageFs> {
        if data.len() < 32 || &data[0..8] != b"CUBEIMG1" { return None; }
        let n = rd32(&data, 8) as usize;
        let tbl = rd32(&data, 12) as usize;
        if n > 100_000 || tbl < 32 || tbl + n * 24 > data.len() { return None; }
        let mut ents = Vec::with_capacity(n);
        for i in 0..n {
            let o = tbl + i * 24;
            let po = rd32(&data, o) as usize;
            let pl = rd32(&data, o + 4) as usize;
            if po + pl > data.len() { return None; }
            let path = String::from_utf8_lossy(&data[po..po + pl]).into_owned();
            ents.push(ImageEnt {
                path: if path.is_empty() { "/".to_owned() } else { path },
                kind: data[o + 8],
                mode: rd32(&data, o + 12),
                size: rd32(&data, o + 16),
                data_off: rd32(&data, o + 20),
            });
        }
        Some(ImageFs { data, ents })
    }

    fn norm(path: &str) -> String {
        let mut comps: Vec<&str> = Vec::new();
        for c in path.split('/') {
            if c.is_empty() || c == "." { continue; }
            if c == ".." { comps.pop(); continue; }
            comps.push(c);
        }
        if comps.is_empty() { "/".to_owned() } else { format!("/{}", comps.join("/")) }
    }

    fn find(&self, path: &str) -> Option<&ImageEnt> {
        let want = Self::norm(path);
        self.ents.iter().find(|e| e.path == want)
    }

    /// Stat: `Some((is_dir, size))` when present.
    pub fn stat(&self, path: &str) -> Option<(bool, u64)> {
        self.find(path).map(|e| (e.kind == 1, e.size as u64))
    }

    /// Entry kind of child `name` inside directory `dir` (0 file, 1 dir, 2 link).
    pub fn kind_of(&self, dir: &str, name: &str) -> u8 {
        let d = Self::norm(dir);
        let full = if d == "/" { format!("/{}", name) } else { format!("{}/{}", d, name) };
        self.ents.iter().find(|e| e.path == full).map(|e| e.kind).unwrap_or(0)
    }
}

impl FsSession for ImageFs {
    fn read_file(&self, path: &str) -> Option<Vec<u8>> {
        let e = self.find(path)?;
        if e.kind == 1 { return None; }
        let o = e.data_off as usize;
        let sz = e.size as usize;
        if o + sz > self.data.len() { return None; }
        Some(self.data[o..o + sz].to_vec())
    }
    fn write_file(&self, _path: &str, _data: &[u8]) -> bool { false }
    fn exists(&self, path: &str) -> bool { self.find(path).is_some() }
    fn is_dir(&self, path: &str) -> bool { self.find(path).map(|e| e.kind == 1).unwrap_or(false) }
    fn remove(&self, _path: &str) -> bool { false }
    fn mkdir(&self, _path: &str, _recursive: bool) -> bool { false }
    fn listdir(&self, path: &str) -> Option<Vec<String>> {
        let dir = self.find(path)?;
        if dir.kind != 1 { return None; }
        let base = if dir.path == "/" { "/".to_owned() } else { format!("{}/", dir.path) };
        let mut out = Vec::new();
        for e in &self.ents {
            if e.path == dir.path { continue; }
            if let Some(rest) = e.path.strip_prefix(&base) {
                if !rest.is_empty() && !rest.contains('/') { out.push(rest.to_owned()); }
            }
        }
        out.sort();
        Some(out)
    }
    fn size(&self, path: &str) -> i64 { self.find(path).map(|e| e.size as i64).unwrap_or(-1) }
    fn mtime(&self, _path: &str) -> f64 { 0.0 }
    fn mode(&self, path: &str) -> u32 { self.find(path).map(|e| e.mode).unwrap_or(0) }
    fn copy(&self, _src: &str, _dst: &str) -> bool { false }
    fn move_path(&self, _src: &str, _dst: &str) -> bool { false }
    fn current_dir(&self) -> Option<String> { Some("/".to_owned()) }
}

static IMAGE: std::sync::OnceLock<ImageFs> = std::sync::OnceLock::new();

/// Install the CUBEIMG1 image at `path` as the active FsSession backend.
/// Returns false if the image cannot be read/parsed.
pub fn install_image(path: &str) -> bool {
    let Ok(data) = std::fs::read(crate::tmp_redirect::map_str(path)) else { return false; };
    let Some(fs) = ImageFs::parse(data) else { return false; };
    let fs = IMAGE.get_or_init(|| fs);
    install(fs);
    true
}
