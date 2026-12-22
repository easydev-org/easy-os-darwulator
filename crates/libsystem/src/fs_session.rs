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
}

/// Base-linux backend: the host Linux filesystem via Rust std.
pub struct HostFs;

impl FsSession for HostFs {
    fn read_file(&self, path: &str) -> Option<Vec<u8>> {
        std::fs::read(path).ok()
    }
    fn write_file(&self, path: &str, data: &[u8]) -> bool {
        std::fs::write(path, data).is_ok()
    }
    fn exists(&self, path: &str) -> bool {
        std::path::Path::new(path).exists()
    }
    fn is_dir(&self, path: &str) -> bool {
        std::path::Path::new(path).is_dir()
    }
    fn remove(&self, path: &str) -> bool {
        let p = std::path::Path::new(path);
        let r = if p.is_dir() { std::fs::remove_dir_all(p) } else { std::fs::remove_file(p) };
        r.is_ok()
    }
    fn mkdir(&self, path: &str, recursive: bool) -> bool {
        let p = std::path::Path::new(path);
        let r = if recursive { std::fs::create_dir_all(p) } else { std::fs::create_dir(p) };
        r.is_ok()
    }
    fn listdir(&self, path: &str) -> Option<Vec<String>> {
        let rd = std::fs::read_dir(path).ok()?;
        let mut names: Vec<String> = rd.filter_map(|e| e.ok())
            .map(|e| e.file_name().to_string_lossy().into_owned()).collect();
        names.sort();
        Some(names)
    }
    fn size(&self, path: &str) -> i64 {
        std::fs::metadata(path).map(|m| m.len() as i64).unwrap_or(-1)
    }
    fn mtime(&self, path: &str) -> f64 {
        match std::fs::metadata(path).and_then(|m| m.modified()) {
            Ok(t) => t.duration_since(std::time::UNIX_EPOCH).map(|d| d.as_secs_f64()).unwrap_or(-1.0),
            Err(_) => -1.0,
        }
    }
    fn mode(&self, path: &str) -> u32 {
        use std::os::unix::fs::MetadataExt;
        std::fs::metadata(path).map(|m| m.mode()).unwrap_or(0)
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
        copy_rec(std::path::Path::new(src), std::path::Path::new(dst)).is_ok()
    }
    fn move_path(&self, src: &str, dst: &str) -> bool {
        std::fs::rename(src, dst).is_ok()
    }
    fn current_dir(&self) -> Option<String> {
        std::env::current_dir().ok().map(|p| p.to_string_lossy().into_owned())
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
