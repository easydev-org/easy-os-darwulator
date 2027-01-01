//! darwinserver-selftest — the second lator binary (mirrors unixulator's
//! `crates/freebsd-lator/src/main.rs`): a ring-3 service built on
//! `easy_svc::session` that runs the Darwin personality self-test over
//! `easy-abirt` + `dw-unix` at startup and prints `DARWIN_LATOR_OK`.

#![no_std]
#![no_main]
#![allow(unsafe_code)]

use easyrt as e;
use easy_svc::{session, startup, Request, Server};
mod service;
extern crate easy_alloc;

const OP_PING: u32 = 1;
const OP_SELFTEST: u32 = 2;
const PING_MAGIC: u64 = 0x4457_4c54; // "DWLT"

struct DarwinSrv;

impl Server for DarwinSrv {
    fn handle(&mut self, req: Request) -> session::Action {
        match req.op {
            OP_PING => session::Action::Reply(session::Reply::ok(PING_MAGIC)),
            OP_SELFTEST => {
                let ok = darwin_lator::selftest(|b| e::console_write(b));
                session::Action::Reply(session::Reply::ok(if ok { 1 } else { 0 }))
            }
            _ => session::Action::Reply(session::Reply::err(easy_svc::errno::ENOSYS)),
        }
    }
}

fn main() -> ! {
    unsafe {
        let ep = startup::cap_slot(0).unwrap_or(0);
        let reply = startup::cap_slot(1).unwrap_or(0);
        if ep == 0 || reply == 0 {
            e::console_write(b"[darwinserver-selftest] missing caps\n");
            e::exit(1);
        }
        let ok = darwin_lator::selftest(|b| e::console_write(b));
        if ok {
            e::console_write(b"[darwinserver-selftest] easy-abirt + dw-unix selftest ok\n");
            e::console_write(b"DARWIN_LATOR_OK\n");
        } else {
            e::console_write(b"DARWIN_LATOR_FAIL\n");
            e::exit(1);
        }
        session::serve(ep, reply, DarwinSrv)
    }
}

e::easy_entry!(main);

#[panic_handler]
fn panic(_: &core::panic::PanicInfo) -> ! {
    e::console_write(b"[darwinserver-selftest] panic\n");
    e::exit(127)
}
