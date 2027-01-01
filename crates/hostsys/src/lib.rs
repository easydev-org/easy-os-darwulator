//! dw-hostsys — the single host-OS boundary for darwinserver (no_std).
//!
//! Mirrors unixulator's `crates/hostsys` and the old darwulator
//! `crates/hostsys`: every direct contact with the host microkernel/OS is
//! described by a small trait and implemented by exactly one backend.
//!
//! Backends:
//!   * `EasyOsHostSys` (this crate, default) — easyos ring-3: seL4 primitives
//!     via `easyrt`/`easy-svc`; fs through coreland FsSession, time through
//!     `timerd`, console through `consoled` (`easyrt::console_write`), net
//!     through `netd`, display through `displayd`.
//!   * the base-linux development backend lives in the host-side
//!     `crates/hostsys` (the dev workspace only; never used by the server).
//!
//! `tests/abi/host_gate.py` audits the boundary.
#![no_std]
#![allow(unsafe_code)]

pub trait MemOps {
    fn page_size(&self) -> usize;
    fn now_ns(&self) -> u64;
}
pub trait ProcOps {
    fn pid(&self) -> u64;
}
pub trait ConsoleOps {
    fn putchar(&self, c: u8);
}
pub trait HostSys: MemOps + ProcOps + ConsoleOps {}

pub struct EasyOsHostSys;

impl MemOps for EasyOsHostSys {
    fn page_size(&self) -> usize { 4096 }
    fn now_ns(&self) -> u64 { 0 } // implemented through timerd in the server (easy-svc::timer)
}
impl ProcOps for EasyOsHostSys {
    fn pid(&self) -> u64 { 0 }
}
impl ConsoleOps for EasyOsHostSys {
    fn putchar(&self, c: u8) { easyrt::console_put(c) }
}
impl HostSys for EasyOsHostSys {}

pub fn host() -> EasyOsHostSys { EasyOsHostSys }
