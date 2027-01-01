//! darwinserver — ring-3 Darwin ABI server for easyos zones (no_std).
//!
//! Same architecture as unixulator's `linuxserver`:
//!   * `#![no_std] #![no_main]`, built for `x86_64-unknown-none` with the
//!     easyos image base (`0x8000000000`), linked against `easyrt` (seL4 ABI);
//!   * entry via `easyrt::easy_entry!(main)`; console output through
//!     `easyrt::console_write` (coreland `consoled`);
//!   * startup capabilities from `easy_svc::startup::cap_slot(i)` (the
//!     `EASYSVC1` startup page installed by `init` from `service.ncl`);
//!   * control endpoint served with `easy_svc::session::serve` (small
//!     `IF_DARWIN` protocol: OP_PING / OP_INFO / OP_STOP) so zone managers and
//!     QEMU probes can query the server;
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

use easyrt as e;
use easy_svc::{session, startup, Reply, Request, Server};

/// Control-protocol opcodes (IF_DARWIN, kind 40 — see docs/UNIXULATOR_ALIGN.md).
pub const IF_DARWIN: u32 = 40;
const OP_PING: u32 = 1;
const OP_INFO: u32 = 2;
const OP_STOP: u32 = 3;
const PING_MAGIC: u64 = 0x4457_5352_5652_3031; // "DWSRVR01"

fn puts(s: &[u8]) { e::console_write(s); }
fn putn(mut v: u64) {
    let mut b = [0u8; 20];
    let mut n = 0usize;
    if v == 0 { b[0] = b'0'; n = 1; }
    while v > 0 { b[n] = b'0' + (v % 10) as u8; n += 1; v /= 10; }
    while n > 0 { n -= 1; e::console_put(b[n]); }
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
                // value = (pings << 32) | (startup caps count << 16) | 0x4457 ("DW")
                let mut caps = 0u64;
                for i in 0..8 { if startup::cap_slot(i).is_some() { caps += 1; } }
                let v = (self.pings << 32) | (caps << 16) | 0x4457;
                session::Action::Reply(Reply::ok(v))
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
    puts(b"[darwinserver] personality: darwin-x86_64 (skeleton; loader/dyld/objc/libsystem/corefoundation next)\n");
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
