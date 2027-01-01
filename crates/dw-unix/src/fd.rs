//! Unix file-descriptor table semantics over `easy_abirt::HandleTable`.
//!
//! `HandleTable<K>` is the ABI-neutral table (dense reusable ids, dup/close,
//! flags); this module adds the Unix rules on top:
//!   * fds are non-negative `i32` (negative = invalid);
//!   * `dup`/`F_DUPFD` allocate the lowest free fd >= 3;
//!   * `dup2`/`dup3` place a copy at a fixed fd (closing the old one);
//!   * `O_CLOEXEC` lives in the per-fd flags word with a `close_cloexec()`
//!     helper for `execve`.
use alloc::vec::Vec;
use easy_abirt::HandleTable;

/// Darwin `O_NONBLOCK` bit (also the POSIX value).
pub const O_NONBLOCK: u32 = 0x4;
/// Darwin `O_CLOEXEC` / `FD_CLOEXEC` marker in the per-fd flags word.
pub const O_CLOEXEC: u32 = 0x100_0000;

pub struct FdTable<K: Clone> {
    table: HandleTable<K>,
}

impl<K: Clone> FdTable<K> {
    pub const fn new() -> FdTable<K> { FdTable { table: HandleTable::new() } }
    pub fn inner(&self) -> &HandleTable<K> { &self.table }
    pub fn inner_mut(&mut self) -> &mut HandleTable<K> { &mut self.table }

    /// Place `obj` at `fd` (closing whatever was there); negative fds ignored.
    pub fn put(&mut self, fd: i32, obj: K) -> Option<K> {
        if fd < 0 { return None; }
        self.table.insert_at(fd as u64, obj, 0)
    }

    /// Insert at a freshly allocated fd (lowest free >= `min`).
    pub fn insert_lowest(&mut self, obj: K, min: i32) -> i32 {
        let mut fd = min.max(0);
        while self.table.get(fd as u64).is_some() { fd += 1; }
        self.table.insert_at(fd as u64, obj, 0);
        fd
    }

    pub fn get(&self, fd: i32) -> Option<&K> {
        if fd < 0 { None } else { self.table.get(fd as u64) }
    }
    pub fn get_mut(&mut self, fd: i32) -> Option<&mut K> {
        if fd < 0 { None } else { self.table.get_mut(fd as u64) }
    }
    pub fn close(&mut self, fd: i32) -> Option<K> {
        if fd < 0 { None } else { self.table.close(fd as u64) }
    }
    pub fn dup(&mut self, fd: i32, min: i32) -> Option<i32> {
        let obj = self.get(fd)?.clone();
        Some(self.insert_lowest(obj, min))
    }
    pub fn dup2(&mut self, old: i32, new: i32) -> Option<i32> {
        if old < 0 || new < 0 { return None; }
        if old == new { return self.get(old).map(|_| new); }
        let obj = self.get(old)?.clone();
        self.table.insert_at(new as u64, obj, 0);
        Some(new)
    }
    /// Fd numbers that would be closed by `close_cloexec` (no mutation).
    pub fn cloexec_fds(&self) -> Vec<i32> {
        let mut out = Vec::new();
        for (fd, _) in self.table.iter() {
            if self.table.flags(fd).map(|f| f & O_CLOEXEC != 0).unwrap_or(false) { out.push(fd as i32); }
        }
        out
    }
    pub fn close_cloexec(&mut self) -> Vec<(u64, K)> {
        self.table.close_cloexec()
    }
    pub fn iter(&self) -> impl Iterator<Item = (i32, &K)> + '_ {
        self.table.iter().map(|(fd, o)| (fd as i32, o))
    }
}
