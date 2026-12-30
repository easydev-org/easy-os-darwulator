//! Mach port IPC: in-process port table with per-port message inboxes,
//! mach_msg (SEND / RCV / SEND|RCV round trip, timeouts, MACH_RCV_LARGE),
//! port right bookkeeping and the bootstrap server (register / look_up /
//! check_in).  Mach ports are process-local identifiers; messages are byte
//! copies of the caller's mach_msg_header_t + inline body, exactly like the
//! kernel copies a message between port queues.

use core::ffi::c_void;
use std::collections::{HashMap, VecDeque};
use std::sync::Mutex;

const MACH_SEND_MSG: u32 = 0x0000_0001;
const MACH_RCV_MSG: u32 = 0x0000_0002;
const MACH_RCV_LARGE: u32 = 0x0000_0004;
const MACH_RCV_TIMEOUT: u32 = 0x0000_0100;
const MACH_SEND_TIMEOUT: u32 = 0x0000_0010;

const MACH_MSG_SUCCESS: i32 = 0;
const MACH_SEND_INVALID_DEST: i32 = 0x1000_0003;
const MACH_RCV_INVALID_NAME: i32 = 0x1000_4002;
const MACH_RCV_TIMED_OUT: i32 = 0x1000_4003;
const MACH_RCV_TOO_LARGE: i32 = 0x1000_4004;

const MACH_PORT_RIGHT_SEND: i32 = 0;
const MACH_PORT_RIGHT_RECEIVE: i32 = 1;

const TM_MAKE_SEND: u32 = 20;
const TM_COPY_SEND: u32 = 19;
const TM_MOVE_SEND: u32 = 17;
const TM_MAKE_SEND_ONCE: u32 = 21;
const TM_MOVE_SEND_ONCE: u32 = 18;

#[derive(Clone, Default)]
struct Port {
    inbox: VecDeque<Vec<u8>>,
    recv_right: bool,
    send_rights: i32,
    send_once_rights: i32,
}

struct PortTable {
    ports: HashMap<u32, Port>,
    services: HashMap<String, u32>,
    next_name: u32,
}

fn table() -> &'static Mutex<PortTable> {
    static T: std::sync::OnceLock<Mutex<PortTable>> = std::sync::OnceLock::new();
    T.get_or_init(|| {
        Mutex::new(PortTable { ports: HashMap::new(), services: HashMap::new(), next_name: 0x1000 })
    })
}

fn alloc_port(t: &mut PortTable, recv: bool) -> u32 {
    let name = t.next_name;
    t.next_name = t.next_name.wrapping_add(1);
    if t.next_name < 0x1000 { t.next_name = 0x1000; }
    t.ports.insert(name, Port { recv_right: recv, send_rights: if recv { 1 } else { 0 }, ..Default::default() });
    name
}

fn cstr(p: *const u8) -> String {
    if p.is_null() { return String::new(); }
    let mut n = 0usize;
    unsafe { while *p.add(n) != 0 { n += 1; } }
    String::from_utf8_lossy(unsafe { core::slice::from_raw_parts(p, n) }).into_owned()
}

#[repr(C)]
#[derive(Clone, Copy)]
struct MachMsgHeader {
    bits: u32,
    size: u32,
    remote: u32,
    local: u32,
    reserved: u32,
    id: i32,
}
const HDR_SIZE: usize = 24;

unsafe fn read_header(msg: *const u8) -> MachMsgHeader {
    core::ptr::read_unaligned(msg as *const MachMsgHeader)
}
unsafe fn write_header(msg: *mut u8, h: MachMsgHeader) {
    core::ptr::write_unaligned(msg as *mut MachMsgHeader, h);
}

#[no_mangle] pub unsafe extern "C" fn _mach_port_allocate(_task: u32, right: i32, namep: *mut u32) -> i32 {
    if namep.is_null() { return 4 /* KERN_INVALID_ARGUMENT */; }
    let mut t = table().lock().unwrap();
    let recv = right == MACH_PORT_RIGHT_RECEIVE;
    let name = alloc_port(&mut t, recv);
    *namep = name;
    MACH_MSG_SUCCESS
}

#[no_mangle] pub unsafe extern "C" fn _mach_port_allocate_name(_task: u32, right: i32, name: u32) -> i32 {
    let mut t = table().lock().unwrap();
    let recv = right == MACH_PORT_RIGHT_RECEIVE;
    if t.ports.contains_key(&name) { return 0x0000_000D /* KERN_NAME_EXISTS */; }
    t.ports.insert(name, Port { recv_right: recv, send_rights: if recv { 1 } else { 0 }, ..Default::default() });
    if name >= t.next_name { t.next_name = name + 1; }
    MACH_MSG_SUCCESS
}

#[no_mangle] pub unsafe extern "C" fn _mach_port_destroy(_task: u32, name: u32) -> i32 {
    table().lock().unwrap().ports.remove(&name);
    MACH_MSG_SUCCESS
}

#[no_mangle] pub unsafe extern "C" fn _mach_port_mod_refs(_task: u32, name: u32, right: i32, delta: i32) -> i32 {
    let mut t = table().lock().unwrap();
    let Some(p) = t.ports.get_mut(&name) else { return 0x0000_000F /* KERN_INVALID_NAME */; };
    match right {
        MACH_PORT_RIGHT_SEND => p.send_rights = (p.send_rights + delta).max(0),
        MACH_PORT_RIGHT_RECEIVE => { if delta < 0 && p.recv_right { p.recv_right = false; } }
        _ => {}
    }
    MACH_MSG_SUCCESS
}

#[no_mangle] pub unsafe extern "C" fn _mach_port_insert_right(_task: u32, name: u32, poly: u32, _poly_poly: i32) -> i32 {
    // Flavor: the right to insert is encoded in the reply-port/type argument by
    // MIG clients (typically MACH_MSG_TYPE_MAKE_SEND = 20 / COPY_SEND = 19).
    let flavor = poly & 0xff00_0000;
    let r#type = if flavor != 0 { (poly >> 24) & 0xff } else { poly & 0xff };
    let mut t = table().lock().unwrap();
    match r#type {
        TM_MAKE_SEND | TM_COPY_SEND | TM_MOVE_SEND => {
            if let Some(p) = t.ports.get_mut(&name) { p.send_rights += 1; }
            else { t.ports.insert(name, Port { send_rights: 1, ..Default::default() }); }
        }
        TM_MAKE_SEND_ONCE | TM_MOVE_SEND_ONCE => {
            if let Some(p) = t.ports.get_mut(&name) { p.send_once_rights += 1; }
            else { t.ports.insert(name, Port { send_once_rights: 1, ..Default::default() }); }
        }
        _ => {}
    }
    MACH_MSG_SUCCESS
}

#[no_mangle] pub extern "C" fn _mach_reply_port() -> u32 {
    let mut t = table().lock().unwrap();
    alloc_port(&mut t, true)
}

#[no_mangle] pub extern "C" fn _mach_host_self() -> u32 {
    // A stable, never-enqueued host port (send right) so port_deallocate works.
    static HOST: std::sync::OnceLock<u32> = std::sync::OnceLock::new();
    *HOST.get_or_init(|| {
        let mut t = table().lock().unwrap();
        let name = alloc_port(&mut t, false);
        if let Some(p) = t.ports.get_mut(&name) { p.send_rights = 64; }
        name
    })
}

/// True if `name` is a live port name in the table.
fn port_alive(t: &PortTable, name: u32) -> bool { t.ports.contains_key(&name) }

unsafe fn do_send(t: &mut PortTable, msg: *const u8, send_size: u32) -> i32 {
    if msg.is_null() || (send_size as usize) < HDR_SIZE { return MACH_SEND_INVALID_DEST; }
    let mut h = read_header(msg);
    if !port_alive(t, h.remote) { return MACH_SEND_INVALID_DEST; }
    let n = send_size as usize;
    let mut bytes = vec![0u8; n];
    core::ptr::copy_nonoverlapping(msg, bytes.as_mut_ptr(), n);
    // Kernel semantics: receiver sees msgh_remote_port = sender's reply port
    // (sender's msgh_local_port), msgh_local_port = destination port.
    let reply = h.local;
    h.local = h.remote;
    h.remote = reply;
    h.size = send_size;
    write_header(bytes.as_mut_ptr(), h);
    if let Some(p) = t.ports.get_mut(&h.local) {
        p.inbox.push_back(bytes);
    } else {
        return MACH_SEND_INVALID_DEST;
    }
    // MOVE_SEND_ONCE consumes the sender's reply-port right on delivery.
    let mtype = h.bits & 0xff;
    if mtype == TM_MOVE_SEND_ONCE && reply != 0 {
        if let Some(p) = t.ports.get_mut(&reply) { p.send_once_rights = (p.send_once_rights - 1).max(0); }
    }
    0
}

unsafe fn try_recv(rcv_name: u32, msg: *mut u8, rcv_size: u32, large_ok: bool) -> Option<i32> {
    let mut t = table().lock().unwrap();
    let p = t.ports.get_mut(&rcv_name)?;
    if !p.recv_right { return Some(MACH_RCV_INVALID_NAME); }
    let Some(bytes) = p.inbox.pop_front() else { return None; };
    let actual = bytes.len();
    if actual > rcv_size as usize {
        let mut h = read_header(bytes.as_ptr());
        h.size = actual as u32;
        if large_ok && (rcv_size as usize) >= HDR_SIZE { write_header(msg, h); }
        return Some(MACH_RCV_TOO_LARGE);
    }
    core::ptr::copy_nonoverlapping(bytes.as_ptr(), msg, actual);
    Some(MACH_MSG_SUCCESS)
}

/// mach_msg(msg, option, send_size, rcv_size, rcv_name, timeout, notify).
#[no_mangle] pub unsafe extern "C" fn _mach_msg(
    msg: *mut u8, option: u32, send_size: u32, rcv_size: u32,
    rcv_name: u32, timeout: u32, _notify: u32,
) -> i32 {
    if option & MACH_SEND_MSG != 0 {
        let mut t = table().lock().unwrap();
        let r = do_send(&mut t, msg, send_size);
        drop(t);
        if r != 0 { return r; }
        if option & MACH_RCV_MSG == 0 {
            // A successful send-only call reports msgh_remote_port invalidated
            // (MACH_MSG_SUCCESS) and leaves the message buffer untouched.
            return MACH_MSG_SUCCESS;
        }
    }
    if option & MACH_RCV_MSG != 0 {
        let has_timeout = option & MACH_RCV_TIMEOUT != 0;
        // Timeout units: Mach timeout is milliseconds; 0 or absent = forever.
        let timeout_ms: i64 = if has_timeout && timeout > 0 { timeout as i64 } else if has_timeout { 0 } else { -1 };
        let deadline = if timeout_ms >= 0 { Some(std::time::Instant::now() + core::time::Duration::from_millis(timeout_ms as u64)) } else { None };
        let large_ok = option & MACH_RCV_LARGE != 0;
        loop {
            if let Some(r) = try_recv(rcv_name, msg, rcv_size, large_ok) { return r; }
            // Not a receive right? try_recv returns Some(MACH_RCV_INVALID_NAME)
            // only when the port exists; a missing port returns None -> check.
            {
                let t = table().lock().unwrap();
                match t.ports.get(&rcv_name) {
                    None => return MACH_RCV_INVALID_NAME,
                    Some(p) if !p.recv_right => return MACH_RCV_INVALID_NAME,
                    _ => {}
                }
            }
            if let Some(dl) = deadline {
                if std::time::Instant::now() >= dl { return MACH_RCV_TIMED_OUT; }
            }
            // Sleeps briefly, releasing the table lock in between.
            darwulator_hostsys::host().sleep_us(200);
        }
    }
    MACH_MSG_SUCCESS
}

#[no_mangle] pub unsafe extern "C" fn _mach_msg_overwrite(
    msg: *mut u8, option: u32, send_size: u32, rcv_size: u32,
    rcv_name: u32, timeout: u32, notify: u32, _rcv_msg: *mut u8, _rcv_limit: u32,
) -> i32 {
    _mach_msg(msg, option, send_size, rcv_size, rcv_name, timeout, notify)
}

#[no_mangle] pub unsafe extern "C" fn _mach_msg_send(msg: *mut u8) -> i32 {
    let h = read_header(msg);
    _mach_msg(msg, MACH_SEND_MSG, h.size, 0, 0, 0, 0)
}

#[no_mangle] pub unsafe extern "C" fn _mach_msg_receive(msg: *mut u8) -> i32 {
    let h = read_header(msg);
    _mach_msg(msg, MACH_RCV_MSG, 0, h.size, h.local, 0, 0)
}

// ---- bootstrap server (launchd-lite) ----

const BOOTSTRAP_SUCCESS: i32 = 0;
const BOOTSTRAP_UNKNOWN_SERVICE: i32 = 1102;
const BOOTSTRAP_NOT_PRIVILEGED: i32 = 1100;
const BOOTSTRAP_SERVICE_ACTIVE: i32 = 1103;

#[no_mangle] pub unsafe extern "C" fn _bootstrap_register(_bp: u32, service_name: *const u8, sp: u32) -> i32 {
    // checkin/register: name must not already map to a live port.
    let name = cstr(service_name);
    if name.is_empty() || sp == 0 { return BOOTSTRAP_NOT_PRIVILEGED; }
    let mut t = table().lock().unwrap();
    if t.services.contains_key(&name) { return BOOTSTRAP_SERVICE_ACTIVE; }
    if !t.ports.contains_key(&sp) { return BOOTSTRAP_NOT_PRIVILEGED; }
    t.services.insert(name, sp);
    BOOTSTRAP_SUCCESS
}

#[no_mangle] pub unsafe extern "C" fn _bootstrap_unregister(_bp: u32, service_name: *const u8) -> i32 {
    let name = cstr(service_name);
    table().lock().unwrap().services.remove(&name);
    BOOTSTRAP_SUCCESS
}

#[no_mangle] pub unsafe extern "C" fn _bootstrap_look_up2(_bp: u32, service_name: *const u8, sp: *mut u32, _flags: u64, _type_: u32) -> i32 {
    if sp.is_null() { return BOOTSTRAP_UNKNOWN_SERVICE; }
    let name = cstr(service_name);
    let mut t = table().lock().unwrap();
    match t.services.get(&name).copied() {
        Some(port) if t.ports.contains_key(&port) => {
            // Lookup hands back a send right to the registered port.
            if let Some(p) = t.ports.get_mut(&port) { p.send_rights += 1; }
            *sp = port;
            BOOTSTRAP_SUCCESS
        }
        _ => BOOTSTRAP_UNKNOWN_SERVICE,
    }
}

#[no_mangle] pub unsafe extern "C" fn _bootstrap_look_up(_bp: u32, service_name: *const u8, sp: *mut u32) -> i32 {
    _bootstrap_look_up2(_bp, service_name, sp, 0, 0)
}

#[no_mangle] pub unsafe extern "C" fn _bootstrap_check_in(_bp: u32, service_name: *const u8, sp: *mut u32) -> i32 {
    if sp.is_null() { return BOOTSTRAP_NOT_PRIVILEGED; }
    let name = cstr(service_name);
    let mut t = table().lock().unwrap();
    if t.services.contains_key(&name) { return BOOTSTRAP_SERVICE_ACTIVE; }
    let port = alloc_port(&mut t, true);
    t.services.insert(name, port);
    *sp = port;
    BOOTSTRAP_SUCCESS
}

#[no_mangle] pub unsafe extern "C" fn _mach_port_is_connection_alive(_task: u32, name: u32) -> i32 {
    if table().lock().unwrap().ports.contains_key(&name) { 0 } else { 0x1000_4009 }
}


/// `bootstrap_port` global (task's bootstrap port).  Treated as the well-known
/// server port name 0; bootstrap_register/look_up ignore the value.
#[no_mangle] pub static mut _bootstrap_port: u32 = 0;
pub fn bootstrap_port_addr() -> *mut u32 { &raw mut _bootstrap_port }

pub fn symbol_table() -> Vec<(&'static str, usize)> {
    vec![
        ("_mach_port_allocate", _mach_port_allocate as *const () as usize),
        ("_mach_port_allocate_name", _mach_port_allocate_name as *const () as usize),
        ("_mach_port_destroy", _mach_port_destroy as *const () as usize),
        ("_mach_port_mod_refs", _mach_port_mod_refs as *const () as usize),
        ("_mach_port_insert_right", _mach_port_insert_right as *const () as usize),
        ("_mach_reply_port", _mach_reply_port as *const () as usize),
        ("_mach_host_self", _mach_host_self as *const () as usize),
        ("_mach_msg", _mach_msg as *const () as usize),
        ("_mach_msg_overwrite", _mach_msg_overwrite as *const () as usize),
        ("_mach_msg_send", _mach_msg_send as *const () as usize),
        ("_mach_msg_receive", _mach_msg_receive as *const () as usize),
        ("_bootstrap_register", _bootstrap_register as *const () as usize),
        ("_bootstrap_check_in", _bootstrap_check_in as *const () as usize),
        ("_bootstrap_look_up", _bootstrap_look_up as *const () as usize),
        ("_bootstrap_look_up2", _bootstrap_look_up2 as *const () as usize),
        ("_bootstrap_unregister", _bootstrap_unregister as *const () as usize),
        ("_mach_port_is_connection_alive", _mach_port_is_connection_alive as *const () as usize),
        ("_bootstrap_port", bootstrap_port_addr as *const () as usize),
    ]
}
