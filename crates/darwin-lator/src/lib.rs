//! darwin-lator — Darwin ABI personality over `easy-abirt` + `dw-unix`
//! (mirrors unixulator's `crates/freebsd-lator`: a second lator proving the
//! shared layers are usable outside linuxserver).
//!
//! Shared layers exercised here:
//!   * `easy_abirt::Personality` / `Outcome` / `FaultEvent` — the ABI boundary
//!     (Darwin BSD syscall dispatch, page-fault policy, exit);
//!   * `dw_unix::fd::FdTable` — Unix fd rules (lowest-free, dup2, cloexec);
//!   * `dw_unix::signal::SignalState` — POSIX pending/handler state;
//!   * `dw_unix::path` — Unix path normalization (`/`, `.`, `..`);
//!   * `dw_abi_layout` — Darwin x86_64 syscall numbers, errno, struct stat64
//!     offsets (Darwin-only policy stays in the lator).
//!
//! The binary `darwinserver-selftest` is a ring-3 service built on
//! `easy_svc::session` that runs the personality self-test at startup and
//! prints `DARWIN_LATOR_OK` (the QEMU harness checks it, like freebsd-lator).
#![no_std]
#![allow(unsafe_code)]

extern crate alloc;

use alloc::vec::Vec;
use dw_abi_layout as abi;
use easy_abirt::Outcome;
use dw_unix::fd::FdTable;
use dw_unix::path;
use dw_unix::signal::SignalState;

/// One Darwin guest process (the lator's own state).
pub struct DwProc {
    pub pid: u64,
    pub fds: FdTable<u32>,
    pub sig: SignalState,
    pub cwd: Vec<u8>,
}

impl DwProc {
    pub fn new(pid: u64) -> DwProc {
        DwProc { pid, fds: FdTable::new(), sig: SignalState::new(), cwd: b"/".to_vec() }
    }
}

/// The Darwin personality over `Vec<DwProc>` (the `easy_abirt::Personality`
/// associated state).
pub struct DarwinPersonality;

impl easy_abirt::Personality for DarwinPersonality {
    type State = Vec<DwProc>;

    fn syscall(state: &mut Vec<DwProc>, tid: u64, nr: u64, args: &[u64; 6]) -> Outcome {
        let p = match state.iter_mut().find(|p| p.pid == tid) {
            Some(p) => p,
            None => return Outcome::Exited(0),
        };
        let class = (nr >> 24) as u32;
        if class == (abi::SYS_CLASS_MACH >> 24) {
            // Mach trap class: only the identity traps are handled here.
            match nr as u32 {
                abi::SYS_MACH_ABSOLUTE_TIME => Outcome::Done(0),
                abi::SYS_MACH_TASK_SELF | abi::SYS_MACH_THREAD_SELF | abi::SYS_MACH_REPLY_PORT => Outcome::Done(1),
                _ => Outcome::Done(-abi::ENOSYS as i64),
            }
        } else {
            match nr as u32 {
                abi::SYS_GETPID => Outcome::Done(p.pid as i64),
                abi::SYS_GETPPID => Outcome::Done(0),
                abi::SYS_EXIT => Outcome::Exited(args[0] as i32),
                abi::SYS_OPEN => {
                    let fd = p.fds.insert_lowest(0, 3);
                    Outcome::Done(fd as i64)
                }
                abi::SYS_CLOSE => match p.fds.close(args[0] as i32) {
                    Some(_) => Outcome::Done(0),
                    None => Outcome::Done(-abi::EBADF as i64),
                },
                abi::SYS_WRITE => Outcome::Done(args[2] as i64),
                abi::SYS_READ => Outcome::Done(0),
                abi::SYS_GETUID | abi::SYS_GETEUID => Outcome::Done(501),
                abi::SYS_GETGID | abi::SYS_GETEGID => Outcome::Done(20),
                _ => Outcome::Done(-abi::ENOSYS as i64),
            }
        }
    }

    fn fault(_state: &mut Vec<DwProc>, ev: easy_abirt::FaultEvent) -> easy_abirt::FaultAction {
        easy_abirt::fault::vma_fault_action(0, true, ev.is_write)
    }
}

/// Self-test run by `darwinserver-selftest` at startup (prints via `log`).
pub fn selftest(mut log: impl FnMut(&[u8])) -> bool {
    // 1) Darwin personality + shared fd table through BSD syscalls.
    let mut procs = Vec::new();
    procs.push(DwProc::new(42));
    let r = <DarwinPersonality as easy_abirt::Personality>::syscall(&mut procs, 42, abi::SYS_GETPID as u64, &[0; 6]);
    if r != Outcome::Done(42) { log(b"[darwin-lator] pid failed\n"); return false; }
    let fd = <DarwinPersonality as easy_abirt::Personality>::syscall(&mut procs, 42, abi::SYS_OPEN as u64, &[0; 6]);
    if fd != Outcome::Done(3) { log(b"[darwin-lator] open fd failed\n"); return false; }
    let _ = <DarwinPersonality as easy_abirt::Personality>::syscall(&mut procs, 42, abi::SYS_CLOSE as u64, &[3, 0, 0, 0, 0, 0]);
    // 2) dw-unix dup2 / cloexec rules.
    let p = &mut procs[0];
    let fd = p.fds.insert_lowest(1, 3);
    let _ = p.fds.dup2(fd, 10);
    if p.fds.get(10) != Some(&1) { log(b"[darwin-lator] dup2 failed\n"); return false; }
    p.fds.inner_mut().set_flags(fd as u64, easy_abirt::handle::HANDLE_CLOEXEC);
    let clo = p.fds.close_cloexec();
    if clo.len() != 1 || clo[0].0 != fd as u64 { log(b"[darwin-lator] cloexec failed\n"); return false; }
    // 3) dw-unix path normalization.
    let np = path::normalize(b"/a/./b/../c//d");
    if np != b"/a/c/d" { log(b"[darwin-lator] path normalize failed\n"); return false; }
    let jp = path::join(b"/work", b"sub/../file");
    if jp != b"/work/file" { log(b"[darwin-lator] path join failed\n"); return false; }
    // 4) dw-unix POSIX signal state.
    let mut sig = SignalState::new();
    sig.raise(9);
    sig.set_handler(9, dw_unix::signal::Disposition::Ignore);
    if !sig.is_pending(9) || sig.take_pending() != Some(9) || sig.handler(9) != dw_unix::signal::Disposition::Ignore {
        log(b"[darwin-lator] signal state failed\n"); return false;
    }
    // 5) Darwin ABI constants/layout data.
    if abi::STAT64_SIZE != 144 || abi::STAT64_SIZE_OFF != 96 || abi::SYS_MMAP != 197 {
        log(b"[darwin-lator] abi layout failed\n"); return false;
    }
    log(b"[darwin-lator] selftest ok\n");
    true
}
