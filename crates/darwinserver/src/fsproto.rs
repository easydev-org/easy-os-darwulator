//! fsproto — easyos `FsSession` VFS protocol (the wire format `imagefs_rs`
//! speaks) as an [`FsSession`] client.
//!
//! Wire (from easyrt's `fs` module):
//!   * request = one packed word `op << 32 | arg` (+ a SharedBuffer for data
//!     ops; the buffer is `[path NUL][payload...]` with `SESS_HDR`=256 bytes
//!     reserved at the front for the path/handle header).
//!   * reply   = one word envelope: bit 63 = error, low 32 bits = errno; else
//!     low 63 bits = value. STAT packs is_dir in bit 62.
//!   * ops: SOP_SIZE 0x52, SOP_READ 0x53, SOP_STAT 0x56, plus the imagefs
//!     extensions SOP_READDIR 0x59 and SOP_READLINK 0x5A.
//!
//! The client is written against [`FsTransport`] (one request -> one reply
//! word, plus a buffer) so the same code runs on:
//!   * [`EasyrtFsTransport`] — a real easyrt per-client fs session
//!     (`create_endpoint` + `ClientSession::open` + SharedBuffer RPC).

use darwulator_libsystem::fs_session::FsSession;

pub const SOP_SIZE: u32 = 0x52;
pub const SOP_READ: u32 = 0x53;
pub const SOP_STAT: u32 = 0x56;
pub const SOP_READDIR: u32 = 0x59;
pub const SOP_READLINK: u32 = 0x5A;
pub const SESS_HDR: usize = 256;

pub const REPLY_ERR: u64 = 1 << 63;
pub const STAT_DIR: u64 = 1 << 62;

pub const ERR_NOENT: u32 = 2;
pub const ERR_ISDIR: u32 = 21;
pub const ERR_INVAL: u32 = 22;
pub const ERR_NOTDIR: u32 = 20;

pub fn reply_ok(v: u64) -> u64 { v & !REPLY_ERR }
pub fn reply_err(e: u32) -> u64 { REPLY_ERR | (e as u64) }
pub fn decode_reply(w: u64) -> Result<u64, u32> {
    if w & REPLY_ERR != 0 { Err((w & 0xffff_ffff) as u32) } else { Ok(w) }
}

/// One FsSession request/reply transport.
pub trait FsTransport: Send + Sync {
    /// Send `op` with path at buf[0..] and optional payload (data ops), buffer
    /// capacity `cap`. Returns the raw reply envelope word; `buf` receives any
    /// returned bytes at `SESS_HDR..`.
    fn call(&self, op: u32, arg: u32, buf: &mut [u8]) -> u64;
}

/// Client: implements [`FsSession`] over the easyos fs wire protocol.
pub struct EasyosFsClient<T: FsTransport> {
    pub transport: T,
}

impl<T: FsTransport> EasyosFsClient<T> {
    pub fn new(transport: T) -> Self { EasyosFsClient { transport } }

    fn stat(&self, path: &str) -> Option<(bool, u64)> {
        let mut buf = vec![0u8; SESS_HDR];
        if path.len() + 1 > SESS_HDR { return None; }
        buf[..path.len()].copy_from_slice(path.as_bytes());
        let w = decode_reply(self.transport.call(SOP_STAT, SESS_HDR as u32, &mut buf)).ok()?;
        Some((w & STAT_DIR != 0, w & !STAT_DIR & !REPLY_ERR))
    }

    fn readdir(&self, path: &str) -> Option<Vec<(u8, String)>> {
        let mut buf = vec![0u8; SESS_HDR + 4096];
        if path.len() + 1 > SESS_HDR { return None; }
        buf[..path.len()].copy_from_slice(path.as_bytes());
        let n = decode_reply(self.transport.call(SOP_READDIR, 4096, &mut buf)).ok()? as usize;
        let mut out = Vec::new();
        let mut off = 0usize;
        while off + 2 <= n && off + 2 <= 4096 {
            let kind = buf[SESS_HDR + off];
            let nl = buf[SESS_HDR + off + 1] as usize;
            if off + 2 + nl > n { break; }
            let name = String::from_utf8_lossy(&buf[SESS_HDR + off + 2..SESS_HDR + off + 2 + nl]).into_owned();
            out.push((kind, name));
            off += 2 + nl;
        }
        Some(out)
    }
}

impl<T: FsTransport> FsSession for EasyosFsClient<T> {
    fn read_file(&self, path: &str) -> Option<Vec<u8>> {
        // SOP_SIZE first (distinguishes missing from empty), then SOP_READ.
        let mut sbuf = vec![0u8; SESS_HDR];
        if path.len() + 1 > SESS_HDR { return None; }
        sbuf[..path.len()].copy_from_slice(path.as_bytes());
        let size = decode_reply(self.transport.call(SOP_SIZE, SESS_HDR as u32, &mut sbuf)).ok()? as usize;
        if size == 0 { return Some(Vec::new()); }
        let mut buf = vec![0u8; SESS_HDR + size];
        buf[..path.len()].copy_from_slice(path.as_bytes());
        let got = decode_reply(self.transport.call(SOP_READ, size as u32, &mut buf)).ok()? as usize;
        if got != size { return None; }
        Some(buf[SESS_HDR..SESS_HDR + size].to_vec())
    }
    fn write_file(&self, _path: &str, _data: &[u8]) -> bool { false } // imagefs is read-only
    fn exists(&self, path: &str) -> bool { self.stat(path).is_some() }
    fn is_dir(&self, path: &str) -> bool { self.stat(path).map(|(d, _)| d).unwrap_or(false) }
    fn remove(&self, _path: &str) -> bool { false }
    fn mkdir(&self, _path: &str, _recursive: bool) -> bool { false }
    fn listdir(&self, path: &str) -> Option<Vec<String>> {
        let ents = self.readdir(path)?;
        let mut names: Vec<String> = ents.into_iter().map(|(_, n)| n).collect();
        names.sort();
        Some(names)
    }
    fn size(&self, path: &str) -> i64 {
        match self.stat(path) {
            Some((true, _)) => -1,
            Some((false, sz)) => sz as i64,
            None => -1,
        }
    }
    fn mtime(&self, _path: &str) -> f64 { 0.0 }
    fn mode(&self, _path: &str) -> u32 { 0 }
    fn copy(&self, _src: &str, _dst: &str) -> bool { false }
    fn move_path(&self, _src: &str, _dst: &str) -> bool { false }
    fn current_dir(&self) -> Option<String> { Some("/".to_owned()) }
}

// ---- real easyrt FsSession transport --------------------------------------
//
// A per-client easyos fs session: OPEN the server's fs-open endpoint
// (ClientSession::open), then issue the imagefs_rs protocol ops with a
// SharedBuffer carrying `[path NUL][payload]` and the reply envelope word
// (bit63=err / low32=errno / bit62=dir), exactly as imagefs_rs expects.

pub struct EasyrtFsTransport {
    pub sess: easyrt::ClientSession,
}

impl EasyrtFsTransport {
    /// Open a per-client session on the fs server's OPEN endpoint `open_ep`.
    pub fn open(open_ep: u64) -> Option<Self> {
        let rep = easyrt::create_endpoint(easyrt::CAP_RECV | easyrt::CAP_SEND | easyrt::CAP_GRANT)?;
        let rep_ep = easyrt::cap_objid(rep)?;
        let sess = easyrt::ClientSession::open(open_ep, rep_ep)?;
        Some(EasyrtFsTransport { sess })
    }
}

impl FsTransport for EasyrtFsTransport {
    fn call(&self, op: u32, arg: u32, buf: &mut [u8]) -> u64 {
        let len = buf.len().max(SESS_HDR);
        let Some(mut sb) = easyrt::SharedBuffer::create(len) else { return reply_err(ERR_INVAL); };
        sb.as_mut_slice()[..buf.len()].copy_from_slice(buf);
        let r = self.sess.call_buffer(op, &[arg as u64], &sb);
        let out = sb.as_slice();
        let n = buf.len().min(out.len());
        buf[..n].copy_from_slice(&out[..n]);
        r
    }
}
