//! guest — run a loaded guest Mach-O in its own TCB (in darwinserver's VSpace)
//! and serve its delegated syscalls from the fault endpoint.  This is the
//! Darwin counterpart of unixulator's fault-endpoint loop in `src/main.rs`:
//!   * `abi::create_task_in_vspace(vspace, entry, stack_top, 0)` creates the
//!     guest TCB (CNode/SC/IPC buffer);
//!   * `abi::set_fault_endpoint` + `set_delegate` + `start_task` deliver every
//!     guest `syscall` as an UnknownSyscall fault (badge = guest tid) with the
//!     18-word SYSCALL_MSG_CTX context;
//!   * we dispatch through `DarwinGuest::syscall` (the `easy_abirt::Personality`
//!     impl) and resume the guest with the 18-word reply.
//!
//! Syscalls implemented for the first guest (`sock_client.macho`): exit,
//! write, read, open, close, getpid, getentropy, gettimeofday, mach traps,
//! bsdthread_self/thread_selfid; the rest return Darwin ENOSYS.
use crate::abi;
use crate::dwabi;
use crate::hostsyms;
use alloc::vec::Vec;
use easy_abirt::{Outcome, Personality};
use easyrt as e;

/// One open guest file (loaded from the easyos FsSession on `open`).
pub struct GuestFile {
    pub data: Vec<u8>,
    pub off: usize,
}

/// Guest process state (the Darwin personality's associated state).
pub struct GuestProc {
    pub pid: u64,
    pub exit_code: i64,
    pub exited: bool,
    pub wrote: usize,
    pub files: Vec<Option<GuestFile>>,
}

pub struct DarwinGuest;

impl Personality for DarwinGuest {
    type State = GuestProc;

    fn syscall(st: &mut GuestProc, _tid: u64, nr: u64, args: &[u64; 6]) -> Outcome {
        let class = (nr >> 24) as u32;
        if class == (dwabi::SYS_CLASS_MACH >> 24) {
            return match nr as u32 {
                dwabi::SYS_MACH_ABSOLUTE_TIME => Outcome::Done(0),
                dwabi::SYS_MACH_TASK_SELF | dwabi::SYS_MACH_THREAD_SELF | dwabi::SYS_MACH_REPLY_PORT => Outcome::Done(1),
                _ => Outcome::Done(-dwabi::ENOSYS as i64),
            };
        }
        // Darwin syscall numbers in RAX carry the class bits (0x2000000 BSD,
        // 0x1000000 Mach); mask them before matching the table.
        let bsd = (nr as u32) & 0x01ff_ffff;
        match bsd {
            dwabi::SYS_GETPID => Outcome::Done(st.pid as i64),
            dwabi::SYS_GETPPID => Outcome::Done(0),
            dwabi::SYS_GETUID | dwabi::SYS_GETEUID => Outcome::Done(501),
            dwabi::SYS_GETGID | dwabi::SYS_GETEGID => Outcome::Done(20),
            dwabi::SYS_EXIT => { st.exit_code = args[0] as i64; st.exited = true; Outcome::Exited(args[0] as i32) }
            dwabi::SYS_WRITE => {
                let (fd, buf, len) = (args[0], args[1], args[2] as usize);
                if fd == 1 || fd == 2 {
                    let mut v = alloc::vec![0u8; len];
                    if read_guest(buf, &mut v) {
                        e::console_write(&v);
                        st.wrote += len;
                        Outcome::Done(len as i64)
                    } else { Outcome::Done(-dwabi::EFAULT as i64) }
                } else { Outcome::Done(-dwabi::EBADF as i64) }
            }
            dwabi::SYS_OPEN => {
                let p = args[0];
                let path = match cstr_at(p) { Some(v) => v, None => return Outcome::Done(-dwabi::EFAULT as i64) };
                match crate::fs_reader(&path) {
                    Some(data) => {
                        // fd 3+ (0..2 are stdin/stdout/stderr)
                        let mut idx = 3usize;
                        while idx < st.files.len() && st.files[idx].is_some() { idx += 1; }
                        while st.files.len() <= idx { st.files.push(None); }
                        st.files[idx] = Some(GuestFile { data, off: 0 });
                        Outcome::Done(idx as i64)
                    }
                    None => Outcome::Done(-dwabi::ENOENT as i64),
                }
            }
            dwabi::SYS_CLOSE => {
                let fd = args[0] as usize;
                if fd >= 3 && fd < st.files.len() && st.files[fd].is_some() {
                    st.files[fd] = None;
                    Outcome::Done(0)
                } else { Outcome::Done(-dwabi::EBADF as i64) }
            }
            dwabi::SYS_READ => {
                let (fd, buf, len) = (args[0] as usize, args[1], args[2] as usize);
                if fd == 0 { return Outcome::Done(0); } // stdin: EOF
                if fd < 3 || fd >= st.files.len() { return Outcome::Done(-dwabi::EBADF as i64); }
                match st.files[fd].as_mut() {
                    Some(f) => {
                        let avail = f.data.len().saturating_sub(f.off);
                        let n = core::cmp::min(len, avail);
                        if n > 0 {
                            if !write_guest(buf, &f.data[f.off..f.off + n]) { return Outcome::Done(-dwabi::EFAULT as i64); }
                            f.off += n;
                        }
                        Outcome::Done(n as i64)
                    }
                    None => Outcome::Done(-dwabi::EBADF as i64),
                }
            }
            dwabi::SYS_GETENTROPY => {
                let (buf, len) = (args[0], args[1] as usize);
                let v = alloc::vec![0x5au8; len];
                Outcome::Done(if write_guest(buf, &v) { 0 } else { -dwabi::EFAULT as i64 })
            }
            dwabi::SYS_GETTIMEOFDAY => {
                let tv = args[0];
                let mut b = [0u8; 16];
                b[0..8].copy_from_slice(&0i64.to_le_bytes());
                b[8..16].copy_from_slice(&0i64.to_le_bytes());
                Outcome::Done(if write_guest(tv, &b) { 0 } else { -dwabi::EFAULT as i64 })
            }
            dwabi::SYS_BSDTHREAD_SELF | dwabi::SYS_THREAD_SELFID => Outcome::Done(1),
            _ => Outcome::Done(-dwabi::ENOSYS as i64),
        }
    }
}

fn read_guest(va: u64, out: &mut [u8]) -> bool {
    // The guest runs in darwinserver's VSpace (same address space), so guest
    // pointers are directly readable.
    if va == 0 { return false; }
    unsafe { core::ptr::copy_nonoverlapping(va as *const u8, out.as_mut_ptr(), out.len()); }
    true
}
fn write_guest(va: u64, data: &[u8]) -> bool {
    if va == 0 { return false; }
    unsafe { core::ptr::copy_nonoverlapping(data.as_ptr(), va as *mut u8, data.len()); }
    true
}

fn cstr_at(va: u64) -> Option<alloc::string::String> {
    if va == 0 { return None; }
    let mut v: Vec<u8> = Vec::new();
    let mut i = 0usize;
    loop {
        let b = unsafe { *((va + i as u64) as *const u8) };
        if b == 0 { break; }
        v.push(b);
        i += 1;
        if i > 4096 { return None; }
    }
    core::str::from_utf8(&v).ok().map(|s| alloc::string::String::from(s))
}

fn putn(v: u64) {
    let mut b = [0u8; 20]; let mut k = 0usize; let mut v = v;
    if v == 0 { b[0] = b'0'; k = 1; }
    while v > 0 { b[k] = b'0' + (v % 10) as u8; k += 1; v /= 10; }
    while k > 0 { k -= 1; e::console_put(b[k]); }
}

/// Run the guest entry in its own TCB (same VSpace) until it exits.
/// Returns `(exit_code, syscalls)`.
/// Map the host-call stub page + canary data page into the guest VSpace (and
/// our own VSpace at the same VA); returns the guest symbol table.
pub fn setup_host_symbols(vspace: usize) -> hostsyms::SymMap {
    let f = match abi::frame_create() { Some(f) => f, None => return hostsyms::SymMap::new() };
    let _ = abi::vspace_map_rights(vspace, f, hostsyms::HOST_STUB_VA, abi::CAP_READ | abi::CAP_WRITE);
    if vspace != e::SELF_VSPACE as usize {
        let _ = abi::vspace_map_rights(e::SELF_VSPACE as usize, f, hostsyms::HOST_STUB_VA, abi::CAP_READ | abi::CAP_WRITE);
    }
    unsafe { core::ptr::write_bytes(hostsyms::HOST_STUB_VA as *mut u8, 0, 4096); }
    let stubs = hostsyms::write_stubs(hostsyms::HOST_STUB_VA as *mut u8);
    let _ = stubs;
    // canary data page
    let f2 = match abi::frame_create() { Some(f) => f, None => return hostsyms::build_guest(&stubs) };
    let _ = abi::vspace_map_rights(vspace, f2, hostsyms::HOST_DATA_VA, abi::CAP_READ | abi::CAP_WRITE);
    if vspace != e::SELF_VSPACE as usize {
        let _ = abi::vspace_map_rights(e::SELF_VSPACE as usize, f2, hostsyms::HOST_DATA_VA, abi::CAP_READ | abi::CAP_WRITE);
    }
    unsafe { core::ptr::write_bytes(hostsyms::HOST_DATA_VA as *mut u8, 0, 4096); }
    unsafe { core::ptr::write_volatile(hostsyms::HOST_DATA_VA as *mut u64, 0x5a5a_5a5a_5a5a_5a5a); }
    hostsyms::build_guest(&stubs)
}

pub fn run_guest(vspace: usize, entry: u64, stack_top: u64, pid: u64) -> (i64, u64) {
    let ep = match abi::create_endpoint((e::CAP_SEND | e::CAP_RECV | e::CAP_GRANT) as u8) {
        Some(ep) => ep,
        None => { e::console_write(b"[guest] endpoint failed\n"); return (-1, 0); }
    };
    let ep_id = abi::cap_objid(ep).unwrap_or(ep as u64);
    let tid = match abi::create_task_in_vspace(vspace, entry, stack_top, 0) {
        Some(t) => t,
        None => { e::console_write(b"[guest] create_task failed\n"); return (-1, 0); }
    };
    if !abi::set_fault_endpoint(tid, Some(ep)) { e::console_write(b"[guest] set_fault_endpoint failed\n"); return (-1, 0); }
    if !abi::set_delegate(tid, true) { e::console_write(b"[guest] set_delegate failed\n"); return (-1, 0); }
    if !abi::start_task(tid) { e::console_write(b"[guest] start_task failed\n"); return (-1, 0); }

    let mut st = GuestProc { pid, exit_code: 0, exited: false, wrote: 0, files: Vec::new() };
    let mut syscalls = 0u64;
    let mut i = 0;
    while i < 4096 && !st.exited {
        let mut w = [0u64; 4];
        let n = abi::recvv(ep_id, &mut w);
        if n == 0 || n == usize::MAX { break; }
        let kind = w[0];
        let badge = abi::msg_badge();
        let cur_tid = if badge != 0 && abi::find_task(badge).is_some() { badge as usize } else { tid };
        if kind == 3 /* FAULT_SYSCALL */ {
            syscalls += 1;
            let ctx = match abi::take_fault_regs() {
                Some(c) => c,
                None => { let mut r = [0u64; 22]; if abi::read_regs(cur_tid, &mut r).is_none() { break; } r[0] = 0; [0u64; 18] }
            };
            // SYSCALL_MSG_CTX order: 0..=15 = RAX,RBX,RCX,RDX,RSI,RDI,RBP,R8..R15,
            // 16=FaultIP, 17=SP.  syscall number = RAX (word 0); args = RDI,RSI,
            // RDX,R10,R8,R9 (words 5,4,3,10,7,6).
            let nr = ctx[0];
            let args = [ctx[5], ctx[4], ctx[3], ctx[10], ctx[7], ctx[6]];
            let out = if nr >= hostsyms::HOST_CALL_BASE && nr < hostsyms::HOST_CALL_BASE + 16 {
                Outcome::Done(hostsyms::dispatch_host_call(nr, &args))
            } else {
                <DarwinGuest as Personality>::syscall(&mut st, cur_tid as u64, nr, &args)
            };
            match out {
                Outcome::Exited(code) => {
                    st.exit_code = code as i64;
                    st.exited = true;
                    abi::reply_regs(&ctx, 0);
                    let _ = abi::task_kill(cur_tid);
                    break;
                }
                Outcome::Done(v) => {
                    let mut c = ctx;
                    c[0] = v as u64; // RAX
                    abi::reply_regs(&c, 0);
                }
                Outcome::Parked | Outcome::Retry => { abi::reply_regs(&ctx, 0); }
            }
        } else {
            e::console_write(b"[guest] fault kind=");
            putn(kind);
            e::console_write(b" tid=");
            putn(cur_tid as u64);
            e::console_write(b" ip=");
            putn(w[2]);
            e::console_write(b" addr=");
            putn(w[1]);
            e::console_write(b"\n");
            let _ = abi::task_kill(cur_tid);
            abi::reply(0);
            break;
        }
        i += 1;
    }
    (st.exit_code, syscalls)
}

/// Guest stack: 16 pages (64 KiB) mapped into the guest VSpace (and into
/// darwinserver's own VSpace at the same VA so we can zero it).
pub const GUEST_STACK_VA: u64 = 0x7000_0000_0000;
pub const GUEST_STACK_PAGES: u64 = 16;

/// Map the guest stack into `vspace`; returns the stack top.
pub fn map_guest_stack(vspace: usize) -> u64 {
    for i in 0..GUEST_STACK_PAGES {
        let va = GUEST_STACK_VA + i * 4096;
        let f = match abi::frame_create() { Some(f) => f, None => return 0 };
        if !abi::vspace_map_rights(vspace, f, va, abi::CAP_READ | abi::CAP_WRITE) { return 0; }
        if vspace != e::SELF_VSPACE as usize {
            let _ = abi::vspace_map_rights(e::SELF_VSPACE as usize, f, va, abi::CAP_READ | abi::CAP_WRITE);
        }
        unsafe { core::ptr::write_bytes(va as *mut u8, 0, 4096); }
    }
    (GUEST_STACK_VA + GUEST_STACK_PAGES * 4096) & !0xfu64
}
