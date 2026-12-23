//! fsproto — easyos `FsSession` VFS protocol (the wire format `fs-image` /
//! `imagefs_rs` speak) as an [`FsSession`] client.
//!
//! Wire (identical to `easy-svc::fs`, the shared protocol):
//!   * request = one packed word `op << 32 | arg` (+ a data buffer
//!     `[path NUL][payload...]` with `SESS_HDR`=256 bytes reserved at the front
//!     for the path/handle header).
//!   * reply   = one word envelope: bit 63 = error, low 32 bits = errno; else
//!     low 63 bits = value. STAT packs is_dir in bit 62.
//!   * ops: OP_SIZE 0x52, OP_STAT 0x56, OP_READ 0x53, OP_READDIR 0x59,
//!     OP_READLINK 0x5A (mirrors `easy-svc::fs`).
//!
//! The client is written against [`FsTransport`] (one request -> one reply
//! word, plus a buffer) so the same code runs on:
//!   * [`LocalImageTransport`] — in-process CUBEIMG1 `ImageFs` (host selftest);
//!   * [`EasyrtFsTransport`] — a real easy-svc client session over the seL4
//!     ABI endpoint protocol (`easyrt::call` + shared data frame).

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
    fn write_file(&self, _path: &str, _data: &[u8]) -> bool { false }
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

// ---- shared handler: one FsSession op against a CUBEIMG1 ImageFs ----------

fn cstr_of(buf: &[u8]) -> String {
    let end = buf.iter().position(|&c| c == 0).unwrap_or(buf.len());
    String::from_utf8_lossy(&buf[..end]).into_owned()
}

/// Handle one request word for the read-only CUBEIMG1 image.  `buf` carries the
/// path at `[..SESS_HDR]` and the returned data at `[SESS_HDR..]`.
pub fn handle_image_op(
    image: &darwulator_libsystem::fs_session::ImageFs,
    op: u32,
    arg: u32,
    buf: &mut [u8],
) -> u64 {
    let path = cstr_of(&buf[..SESS_HDR.min(buf.len())]);
    match op {
        SOP_SIZE => match image.stat(&path) {
            Some((true, _)) => reply_err(ERR_ISDIR),
            Some((false, sz)) => reply_ok(sz),
            None => reply_err(ERR_NOENT),
        },
        SOP_STAT => match image.stat(&path) {
            Some((is_dir, sz)) => {
                let mut w = reply_ok(sz);
                if is_dir { w |= STAT_DIR; }
                w
            }
            None => reply_err(ERR_NOENT),
        },
        SOP_READ => match image.stat(&path) {
            Some((true, _)) => reply_err(ERR_ISDIR),
            Some((false, _sz)) => match image.read_file(&path) {
                Some(bytes) => {
                    let cap = arg as usize;
                    let want = core::cmp::min(cap, buf.len().saturating_sub(SESS_HDR)).min(bytes.len());
                    buf[SESS_HDR..SESS_HDR + want].copy_from_slice(&bytes[..want]);
                    reply_ok(want as u64)
                }
                None => reply_err(ERR_NOENT),
            },
            None => reply_err(ERR_NOENT),
        },
        SOP_READDIR => match image.stat(&path) {
            Some((true, _)) => {
                let names = image.listdir(&path).unwrap_or_default();
                let cap = core::cmp::min(arg as usize, buf.len().saturating_sub(SESS_HDR));
                let mut off = 0usize;
                for name in names {
                    let nb = name.as_bytes();
                    if nb.is_empty() || nb.len() > 255 { continue; }
                    if off + 2 + nb.len() > cap { break; }
                    buf[SESS_HDR + off] = image.kind_of(&path, &name);
                    buf[SESS_HDR + off + 1] = nb.len() as u8;
                    buf[SESS_HDR + off + 2..SESS_HDR + off + 2 + nb.len()].copy_from_slice(nb);
                    off += 2 + nb.len();
                }
                reply_ok(off as u64)
            }
            Some((false, _)) => reply_err(ERR_NOTDIR),
            None => reply_err(ERR_NOENT),
        },
        _ => reply_err(ERR_INVAL),
    }
}

// ---- in-process transport (host selftest / base-linux) ---------------------

pub struct LocalImageTransport {
    pub image: darwulator_libsystem::fs_session::ImageFs,
}

impl FsTransport for LocalImageTransport {
    fn call(&self, op: u32, arg: u32, buf: &mut [u8]) -> u64 {
        handle_image_op(&self.image, op, arg, buf)
    }
}

// ---- seL4-ABI FsSession server/client (easy-svc wire protocol) -------------
//
// Server side is an `easy_svc::Server` (one-word reply envelope, label =
// opcode, MR0 = arg, extra cap 0 = data frame mapped into the server VSpace).
// Client side is an `easy_svc`-style Call on the OPEN endpoint carrying the
// opcode as the label and the data frame as the extra capability.

/// `easy_svc::Server` implementation serving a CUBEIMG1 image.
pub struct EasyrtImageSrv {
    pub image: darwulator_libsystem::fs_session::ImageFs,
}

impl easy_svc::Server for EasyrtImageSrv {
    fn handle(&mut self, req: easy_svc::Request) -> easy_svc::Action {
        let va = req.cap(0) as *mut u8;
        let r: Result<u64, u32> = if va.is_null() {
            Err(ERR_INVAL)
        } else {
            // Data frame is mapped into the server at `va`; SESS_HDR + arg bytes.
            let len = SESS_HDR + (req.arg as usize).min(1 << 20);
            let buf = unsafe { core::slice::from_raw_parts_mut(va, len) };
            let w = handle_image_op(&self.image, req.op, req.arg, buf);
            if w & REPLY_ERR != 0 { Err((w & 0xffff_ffff) as u32) } else { Ok(w & !REPLY_ERR) }
        };
        easy_svc::Action::Reply(easy_svc::session::reply_result(r))
    }
}

/// Serve an image on `open_ep` forever (easyos microkernel / base-linux).
pub fn serve_image(open_ep: u64, reply_cap: u64, image: darwulator_libsystem::fs_session::ImageFs) -> ! {
    easy_svc::session::serve(open_ep, reply_cap, EasyrtImageSrv { image })
}

/// A seL4-ABI FsTransport that Calls a remote `fs-image` server with a shared
/// data frame (capability attached as extra cap 0).
pub struct EasyrtFsTransport {
    pub ep: u64,
    pub data_frame: u64,
    pub data_va: u64,
    pub reply_cap: u64,
    pub next_reply: u64,
}

impl EasyrtFsTransport {
    /// Create a data frame from the boot untyped and map it at `va`.
    pub unsafe fn new(ep: u64, va: u64) -> Option<Self> {
        let (start, _) = easyrt::bootinfo_region(easyrt::BI_UNTYPED);
        let ut = if start != 0 { start } else { 16 };
        let slot: u64 = 3600;
        let page_bits = 20; // 1 MiB data frame
        easyrt::untyped_retype(ut, easyrt::OT_X64_HUGE_PAGE, page_bits,
            easyrt::SELF_CNODE, 0, 0, slot, 1).ok()?;
        easyrt::frame_map(slot, easyrt::SELF_VSPACE, va, easyrt::CAP_READ_WRITE, 0).ok()?;
        let rslot: u64 = 3601;
        easyrt::untyped_retype(ut, easyrt::OT_REPLY, easyrt::REPLY_BITS as u64,
            easyrt::SELF_CNODE, 0, 0, rslot, 1).ok()?;
        Some(EasyrtFsTransport { ep, data_frame: slot, data_va: va, reply_cap: rslot, next_reply: 1 })
    }
}

impl FsTransport for EasyrtFsTransport {
    fn call(&self, op: u32, arg: u32, buf: &mut [u8]) -> u64 {
        unsafe {
            let len = buf.len().min(1 << 20);
            let va = self.data_va as *mut u8;
            let cap_len = SESS_HDR + (arg as usize).min(1 << 20);
            core::ptr::write_bytes(va, 0, cap_len.min(len));
            core::ptr::copy_nonoverlapping(buf.as_ptr(), va, len);
            let info = easyrt::mi_new(op as u64, 0, 1, 1);
            let _ = easyrt::call(self.ep, info, &[arg as u64], &[self.data_frame]);
            let (ri, n) = easyrt::ipc_get_msg(&mut [0u64; easyrt::MSG_MAX_LENGTH]);
            let _ = ri;
            let mut word = [0u64; 1];
            if n >= 1 { word[0] = easyrt::ipc_buf_get(easyrt::IPC_W_MSG); }
            let out = word[0];
            let rlen = (out & !REPLY_ERR) as usize;
            if out & REPLY_ERR == 0 && rlen > SESS_HDR {
                let n = core::cmp::min(len, rlen);
                core::ptr::copy_nonoverlapping(va, buf.as_mut_ptr(), n);
            }
            out
        }
    }
}
