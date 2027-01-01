//! darwinserver — ring-3 Darwin ABI server for easyos zones (no_std).
//!
//! Same architecture as unixulator's `linuxserver`:
//!   * `#![no_std] #![no_main]`, built for `x86_64-unknown-none` with the
//!     easyos image base (`0x8000000000`), linked against `easyrt` (seL4 ABI);
//!   * entry via `easyrt::easy_entry!(main)`; console output through
//!     `easyrt::console_write` (coreland `consoled`);
//!   * startup capabilities from `easy_svc::startup::cap_slot(i)` (the
//!     `EASYSVC1` startup page installed by `init` from `service.ncl`);
//!   * control endpoint served with `easy_svc::session::serve` (`IF_DARWIN`:
//!     OP_PING / OP_INFO / OP_SELFTEST / OP_STOP);
//!   * Unix semantics reused from unixulator's shared `ux-unix` crate
//!     (`FdTable`, `SignalState`, `path::norm_path`/`parent`/`join`) — not a
//!     private copy — and Darwin ABI constants from `dw-abi-layout`;
//!   * `alloc` via `easy_alloc` (global allocator backed by easyos Frames).
//!
//! This is the skeleton the Darwin personality (Mach-O loader + dyld + objc +
//! libSystem + CoreFoundation + Swift framework host symbols) plugs into; the
//! host-ABI pieces stay compiled for `x86_64-apple-macosx` as Mach-O dylibs.
#![no_std]
#![no_main]
#![allow(unsafe_code)]

extern crate alloc;
extern crate easy_alloc;

mod service;

use alloc::vec::Vec;
use dw_abi_layout as abi;
use easy_abirt::Outcome;
use easyrt as e;
use easy_svc::{session, startup, Reply, Request, Server};
use ux_unix::fd::FdTable;
use ux_unix::path;
use ux_unix::signal::SignalState;

/// Control-protocol opcodes (IF_DARWIN, kind 40 — see docs/UNIXULATOR_ALIGN.md).
pub const IF_DARWIN: u32 = 40;
const OP_PING: u32 = 1;
const OP_INFO: u32 = 2;
const OP_SELFTEST: u32 = 3;
const OP_STOP: u32 = 4;
const PING_MAGIC: u64 = 0x4457_5352_5652_3031; // "DWSRVR01"

fn puts(s: &[u8]) { e::console_write(s); }
fn putn(mut v: u64) {
    let mut b = [0u8; 20];
    let mut n = 0usize;
    if v == 0 { b[0] = b'0'; n = 1; }
    while v > 0 { b[n] = b'0' + (v % 10) as u8; n += 1; v /= 10; }
    while n > 0 { n -= 1; e::console_put(b[n]); }
}

// ---- Darwin personality over easy-abirt + ux-unix --------------------------

/// One Darwin guest process (the server's own state; `easy-abirt` does not
/// prescribe the layout).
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

/// The Darwin ABI personality (syscall numbers / errno / Mach traps are the
/// Darwin-only policy; fd/signal/path rules come from `ux-unix`).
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

/// Self-test exercising the shared layers: Darwin personality over
/// `easy-abirt` + `ux-unix` (FdTable / SignalState / path) + `dw-abi-layout`.
fn selftest() -> bool {
    let mut procs = Vec::new();
    procs.push(DwProc::new(42));
    let r = <DarwinPersonality as easy_abirt::Personality>::syscall(&mut procs, 42, abi::SYS_GETPID as u64, &[0; 6]);
    if r != Outcome::Done(42) { puts(b"[darwin-lator] pid failed\n"); return false; }
    let fd = <DarwinPersonality as easy_abirt::Personality>::syscall(&mut procs, 42, abi::SYS_OPEN as u64, &[0; 6]);
    if fd != Outcome::Done(3) { puts(b"[darwin-lator] open fd failed\n"); return false; }
    let _ = <DarwinPersonality as easy_abirt::Personality>::syscall(&mut procs, 42, abi::SYS_CLOSE as u64, &[3, 0, 0, 0, 0, 0]);
    // ux-unix FdTable dup/dup2/drain rules.
    let p = &mut procs[0];
    let fd = p.fds.insert_lowest(1, 3);
    if p.fds.dup2(fd, 10).is_none() || p.fds.get(10) != Some(&1) { puts(b"[darwin-lator] dup2 failed\n"); return false; }
    let drained = p.fds.drain();
    if drained.len() != 2 { puts(b"[darwin-lator] drain failed\n"); return false; }
    // ux-unix path normalization.
    let np = path::norm_path(b"/", b"/a/./b/../c//d");
    if np != b"/a/c/d" { puts(b"[darwin-lator] path normalize failed\n"); return false; }
    if path::parent(b"/a/b") != b"/a" { puts(b"[darwin-lator] path parent failed\n"); return false; }
    // ux-unix POSIX signal state.
    let mut sig = SignalState::new();
    sig.push(9);
    sig.set_handler(9, 0x400000);
    if !sig.has_pending_in(1 << 9) || sig.take_in(1 << 9) != Some(9) || !sig.has_handler(9) {
        puts(b"[darwin-lator] signal state failed\n"); return false;
    }
    // Darwin ABI constants/layout data.
    if abi::STAT64_SIZE != 144 || abi::STAT64_SIZE_OFF != 96 || abi::SYS_MMAP != 197 {
        puts(b"[darwin-lator] abi layout failed\n"); return false;
    }
    puts(b"[darwin-lator] selftest ok\n");
    true
}

struct DarwinSrv {
    pings: u64,
}

impl Server for DarwinSrv {
    fn handle(&mut self, req: Request) -> session::Action {
        match req.op {
            OP_PING => {
                self.pings += 1;
                session::Action::Reply(Reply::ok(PING_MAGIC))
            }
            OP_INFO => {
                let mut caps = 0u64;
                for i in 0..8 { if startup::cap_slot(i).is_some() { caps += 1; } }
                let v = (self.pings << 32) | (caps << 16) | 0x4457;
                session::Action::Reply(Reply::ok(v))
            }
            OP_SELFTEST => {
                let ok = selftest();
                session::Action::Reply(Reply::ok(if ok { 1 } else { 0 }))
            }
            OP_STOP => session::Action::Stop,
            _ => session::Action::Reply(Reply::err(easy_svc::errno::ENOSYS)),
        }
    }
}

fn main() -> ! {
    // Startup cap table (order = service.ncl requires list):
    //   0 own request endpoint, 1 own Reply object, 2 IF_FS_OPEN, ...
    let ep = startup::cap_slot(0).unwrap_or(0);
    let reply = startup::cap_slot(1).unwrap_or(0);
    puts(b"[darwinserver] easyos ring-3 Darwin ABI server up\n");
    puts(b"[darwinserver] caps=");
    let mut n = 0u64;
    for i in 0..8 { if startup::cap_slot(i).is_some() { n += 1; } }
    putn(n);
    puts(b" ep="); putn(ep);
    puts(b" reply="); putn(reply);
    puts(b"\n");
    if ep == 0 || reply == 0 {
        puts(b"[darwinserver] missing own endpoint/reply caps\n");
        puts(b"DARWINSERVER_EASYOS_FAIL\n");
        e::exit(1);
    }
    puts(b"[darwinserver] console/timer/caps via easyrt + easy-svc (seL4 ABI)\n");
    puts(b"[darwinserver] personality: darwin-x86_64 over easy-abirt + ux-unix (shared crate)\n");
    if selftest() {
        puts(b"DARWIN_LATOR_OK\n");
    } else {
        puts(b"DARWIN_LATOR_FAIL\n");
        puts(b"DARWINSERVER_EASYOS_FAIL\n");
        e::exit(1);
    }
    puts(b"DARWINSERVER_EASYOS_OK\n");
    session::serve(ep, reply, DarwinSrv { pings: 0 })
}

e::easy_entry!(main);

#[panic_handler]
fn panic(_info: &core::panic::PanicInfo) -> ! {
    puts(b"[darwinserver] panic\n");
    puts(b"DARWINSERVER_EASYOS_FAIL\n");
    e::exit(127)
}
