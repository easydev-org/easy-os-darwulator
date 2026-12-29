//! net_shims — Darwin-compatible BSD socket entry points for darwulator.
//!
//! Thin wrappers over the host libc sockets (on easyos these go through the
//! linuxserver syscall layer; AF_INET there returns EAFNOSUPPORT and
//! `dw_net_available()` reports 0 so callers degrade cleanly).  Includes
//! Darwin<->Linux `sockaddr_in` layout conversion and a tiny minimal
//! `getaddrinfo`/`gethostbyname` for numeric IPv4 + localhost, plus a loopback
//! HTTP test server helper used by the NSURLSession E2E test.

#![allow(non_snake_case, dead_code)]

use core::ffi::c_void;

#[repr(C)]
struct DarwinSockaddrIn {
    sin_len: u8,
    sin_family: u8,
    sin_port: u16,
    sin_addr: u32,
    sin_zero: [u8; 8],
}

#[repr(C)]
struct LinuxSockaddrIn {
    sin_family: u16,
    sin_port: u16,
    sin_addr: u32,
    sin_zero: [u8; 8],
}

extern "C" {
    fn socket(domain: i32, ty: i32, proto: i32) -> i32;
    fn bind(fd: i32, addr: *const c_void, len: u32) -> i32;
    fn listen(fd: i32, backlog: i32) -> i32;
    fn accept(fd: i32, addr: *mut c_void, len: *mut u32) -> i32;
    fn connect(fd: i32, addr: *const c_void, len: u32) -> i32;
    fn send(fd: i32, buf: *const u8, len: usize, flags: i32) -> isize;
    fn recv(fd: i32, buf: *mut u8, len: usize, flags: i32) -> isize;
    fn shutdown(fd: i32, how: i32) -> i32;
    fn setsockopt(fd: i32, level: i32, name: i32, val: *const c_void, len: u32) -> i32;
    fn getsockopt(fd: i32, level: i32, name: i32, val: *mut c_void, len: *mut u32) -> i32;
    fn getsockname(fd: i32, addr: *mut c_void, len: *mut u32) -> i32;
    fn getpeername(fd: i32, addr: *mut c_void, len: *mut u32) -> i32;
    fn close(fd: i32) -> i32;
    fn poll(fds: *mut c_void, nfds: u64, timeout: i32) -> i32;
    fn __errno_location() -> *mut i32;
}

fn errno() -> i32 { unsafe { *__errno_location() } }
fn set_errno(e: i32) { unsafe { *__errno_location() = e; } }

// Darwin errno -> Linux errno (the small subset that differs meaningfully).
fn linux_to_darwin(e: i32) -> i32 {
    match e {
        11 => 35, // EAGAIN -> EWOULDBLOCK
        17 => 17, // EEXIST same
        22 => 22,
        13 => 13,
        104 => 54, // ECONNRESET -> ECONNRESET(54)
        110 => 60, // ETIMEDOUT -> ETIMEDOUT(60)
        115 => 36, // EINPROGRESS -> EINPROGRESS(36)
        97 => 47, // EAFNOSUPPORT -> EAFNOSUPPORT(47)
        92 => 57, // ENOPROTOOPT -> ENOPROTOOPT(42)? keep 42
        _ => e,
    }
}
fn d_err() -> i32 { linux_to_darwin(errno()) }

fn darwin_to_linux_sockaddr(src: *const u8, len: u32) -> Option<LinuxSockaddrIn> {
    if src.is_null() || len < 16 {
        return None;
    }
    let d = unsafe { core::ptr::read_unaligned(src as *const DarwinSockaddrIn) };
    Some(LinuxSockaddrIn {
        sin_family: d.sin_family as u16,
        sin_port: d.sin_port,
        sin_addr: d.sin_addr,
        sin_zero: [0u8; 8],
    })
}

fn write_darwin_sockaddr(dst: *mut u8, lenp: *mut u32, l: &LinuxSockaddrIn) {
    if !dst.is_null() {
        let d = DarwinSockaddrIn {
            sin_len: 16,
            sin_family: l.sin_family as u8,
            sin_port: l.sin_port,
            sin_addr: l.sin_addr,
            sin_zero: [0u8; 8],
        };
        unsafe { core::ptr::write_unaligned(dst as *mut DarwinSockaddrIn, d); }
    }
    if !lenp.is_null() {
        unsafe { *lenp = 16; }
    }
}

#[no_mangle]
pub unsafe extern "C" fn _socket(domain: i32, ty: i32, proto: i32) -> i32 {
    // Darwin SOCK_STREAM=1, DGRAM=2; Linux same. Darwin SOCK_NONBLOCK=0x20000000,
    // SOCK_CLOEXEC=0x10000000; Linux 0x800 / 0x80000.
    let mut lty = ty & 0xf;
    if ty & 0x2000_0000 != 0 { lty |= 0x800; }
    if ty & 0x1000_0000 != 0 { lty |= 0x80000; }
    let r = socket(domain, lty, proto);
    if r < 0 { set_errno(d_err()); -1 } else { r }
}

#[no_mangle]
pub unsafe extern "C" fn _bind(fd: i32, addr: *const u8, len: u32) -> i32 {
    let la = match darwin_to_linux_sockaddr(addr, len) {
        Some(a) => a,
        None => { set_errno(22); return -1; }
    };
    if bind(fd, &la as *const _ as *const c_void, 16) < 0 { set_errno(d_err()); -1 } else { 0 }
}

#[no_mangle]
pub unsafe extern "C" fn _listen(fd: i32, backlog: i32) -> i32 {
    if listen(fd, backlog) < 0 { set_errno(d_err()); -1 } else { 0 }
}

#[no_mangle]
pub unsafe extern "C" fn _accept(fd: i32, addr: *mut u8, lenp: *mut u32) -> i32 {
    let mut la = LinuxSockaddrIn { sin_family: 0, sin_port: 0, sin_addr: 0, sin_zero: [0u8; 8] };
    let mut ll: u32 = 16;
    let r = accept(fd, &mut la as *mut _ as *mut c_void, &mut ll);
    if r < 0 { set_errno(d_err()); -1 } else {
        write_darwin_sockaddr(addr, lenp, &la);
        r
    }
}

#[no_mangle]
pub unsafe extern "C" fn _connect(fd: i32, addr: *const u8, len: u32) -> i32 {
    let la = match darwin_to_linux_sockaddr(addr, len) {
        Some(a) => a,
        None => { set_errno(22); return -1; }
    };
    if connect(fd, &la as *const _ as *const c_void, 16) < 0 { set_errno(d_err()); -1 } else { 0 }
}

#[no_mangle]
pub unsafe extern "C" fn _send(fd: i32, buf: *const u8, len: usize, flags: i32) -> isize {
    let r = send(fd, buf, len, flags);
    if r < 0 { set_errno(d_err()); -1 } else { r }
}

#[no_mangle]
pub unsafe extern "C" fn _recv(fd: i32, buf: *mut u8, len: usize, flags: i32) -> isize {
    let r = recv(fd, buf, len, flags);
    if r < 0 { set_errno(d_err()); -1 } else { r }
}

#[no_mangle]
pub unsafe extern "C" fn _sendto(fd: i32, buf: *const u8, len: usize, flags: i32, addr: *const u8, alen: u32) -> isize {
    if addr.is_null() { return _send(fd, buf, len, flags); }
    let la = match darwin_to_linux_sockaddr(addr, alen) {
        Some(a) => a,
        None => { set_errno(22); return -1; }
    };
    // Linux sendto has 6 args; call via raw syscall-free wrapper by declaring below.
    extern "C" { fn sendto(fd: i32, buf: *const u8, len: usize, flags: i32, addr: *const c_void, alen: u32) -> isize; }
    let r = sendto(fd, buf, len, flags, &la as *const _ as *const c_void, 16);
    if r < 0 { set_errno(d_err()); -1 } else { r }
}

#[no_mangle]
pub unsafe extern "C" fn _recvfrom(fd: i32, buf: *mut u8, len: usize, flags: i32, addr: *mut u8, alen: *mut u32) -> isize {
    let mut la = LinuxSockaddrIn { sin_family: 0, sin_port: 0, sin_addr: 0, sin_zero: [0u8; 8] };
    let mut ll: u32 = 16;
    extern "C" { fn recvfrom(fd: i32, buf: *mut u8, len: usize, flags: i32, addr: *mut c_void, alen: *mut u32) -> isize; }
    let r = recvfrom(fd, buf, len, flags, &mut la as *mut _ as *mut c_void, &mut ll);
    if r < 0 { set_errno(d_err()); -1 } else {
        write_darwin_sockaddr(addr, alen, &la);
        r
    }
}

#[no_mangle]
pub unsafe extern "C" fn _shutdown(fd: i32, how: i32) -> i32 {
    if shutdown(fd, how) < 0 { set_errno(d_err()); -1 } else { 0 }
}

#[no_mangle]
pub unsafe extern "C" fn _setsockopt(fd: i32, level: i32, name: i32, val: *const c_void, len: u32) -> i32 {
    if setsockopt(fd, level, name, val, len) < 0 { set_errno(d_err()); -1 } else { 0 }
}

#[no_mangle]
pub unsafe extern "C" fn _getsockopt(fd: i32, level: i32, name: i32, val: *mut c_void, len: *mut u32) -> i32 {
    if getsockopt(fd, level, name, val, len) < 0 { set_errno(d_err()); -1 } else { 0 }
}

#[no_mangle]
pub unsafe extern "C" fn _getsockname(fd: i32, addr: *mut u8, lenp: *mut u32) -> i32 {
    let mut la = LinuxSockaddrIn { sin_family: 0, sin_port: 0, sin_addr: 0, sin_zero: [0u8; 8] };
    let mut ll: u32 = 16;
    if getsockname(fd, &mut la as *mut _ as *mut c_void, &mut ll) < 0 { set_errno(d_err()); -1 } else {
        write_darwin_sockaddr(addr, lenp, &la);
        0
    }
}

#[no_mangle]
pub unsafe extern "C" fn _getpeername(fd: i32, addr: *mut u8, lenp: *mut u32) -> i32 {
    let mut la = LinuxSockaddrIn { sin_family: 0, sin_port: 0, sin_addr: 0, sin_zero: [0u8; 8] };
    let mut ll: u32 = 16;
    if getpeername(fd, &mut la as *mut _ as *mut c_void, &mut ll) < 0 { set_errno(d_err()); -1 } else {
        write_darwin_sockaddr(addr, lenp, &la);
        0
    }
}

#[no_mangle]
pub unsafe extern "C" fn _htons(v: u16) -> u16 { v.to_be() }
#[no_mangle]
pub unsafe extern "C" fn _ntohs(v: u16) -> u16 { u16::from_be(v) }
#[no_mangle]
pub unsafe extern "C" fn _htonl(v: u32) -> u32 { v.to_be() }
#[no_mangle]
pub unsafe extern "C" fn _ntohl(v: u32) -> u32 { u32::from_be(v) }

/// Minimal inet_pton for AF_INET (1); AF_INET6 unsupported (returns 0).
#[no_mangle]
pub unsafe extern "C" fn _inet_pton(af: i32, src: *const u8, dst: *mut u8) -> i32 {
    if af != 2 || src.is_null() || dst.is_null() { return 0; }
    let mut n = 0usize;
    while *src.add(n) != 0 && n < 64 { n += 1; }
    let s = core::slice::from_raw_parts(src, n);
    let mut parts = [0u8; 4];
    let mut idx = 0usize;
    let mut i = 0usize;
    let mut cur: u32 = 0;
    let mut digits = 0;
    while i <= s.len() {
        let c = if i < s.len() { s[i] } else { b'.' };
        if c == b'.' {
            if digits == 0 || cur > 255 || idx >= 4 { return 0; }
            parts[idx] = cur as u8;
            idx += 1;
            cur = 0;
            digits = 0;
        } else if c.is_ascii_digit() {
            cur = cur * 10 + (c - b'0') as u32;
            digits += 1;
        } else {
            return 0;
        }
        i += 1;
    }
    if idx != 4 { return 0; }
    core::ptr::copy_nonoverlapping(parts.as_ptr(), dst, 4);
    1
}

#[no_mangle]
pub unsafe extern "C" fn _inet_ntop(af: i32, src: *const u8, dst: *mut u8, size: u32) -> *const u8 {
    if af != 2 || src.is_null() || dst.is_null() || size < 8 { return core::ptr::null(); }
    let b = core::slice::from_raw_parts(src, 4);
    let s = std::format!("{}.{}.{}.{}", b[0], b[1], b[2], b[3]);
    let bytes = s.as_bytes();
    if bytes.len() + 1 > size as usize { return core::ptr::null(); }
    core::ptr::copy_nonoverlapping(bytes.as_ptr(), dst, bytes.len());
    *dst.add(bytes.len()) = 0;
    dst
}

#[repr(C)]
pub struct DarwinAddrinfo {
    ai_flags: i32,
    ai_family: i32,
    ai_socktype: i32,
    ai_protocol: i32,
    ai_addrlen: u32,
    ai_canonname: *mut u8,
    ai_addr: *mut u8,
    ai_next: *mut DarwinAddrinfo,
}

/// Minimal getaddrinfo: numeric IPv4, "localhost", "::1" (mapped to 127.0.0.1).
#[no_mangle]
pub unsafe extern "C" fn _getaddrinfo(
    node: *const u8,
    service: *const u8,
    hints: *const c_void,
    res: *mut *mut DarwinAddrinfo,
) -> i32 {
    if res.is_null() { return 22; }
    *res = core::ptr::null_mut();
    if node.is_null() { return 22; }
    let mut n = 0usize;
    while *node.add(n) != 0 && n < 256 { n += 1; }
    let name = String::from_utf8_lossy(core::slice::from_raw_parts(node, n)).into_owned();
    let mut addr: [u8; 4] = [127, 0, 0, 1];
    if name == "localhost" || name == "::1" {
        addr = [127, 0, 0, 1];
    } else if _inet_pton(2, node, addr.as_mut_ptr()) != 1 {
        return -2; // EAI_NONAME
    }
    let port: u16 = if service.is_null() { 0 } else {
        let mut sn = 0usize;
        while *service.add(sn) != 0 && sn < 16 { sn += 1; }
        let ss = String::from_utf8_lossy(core::slice::from_raw_parts(service, sn)).into_owned();
        ss.parse::<u16>().unwrap_or(0)
    };
    let mut socktype = 1i32;
    let mut family = 2i32;
    if !hints.is_null() {
        // hints layout: flags, family, socktype, protocol
        let h = hints as *const i32;
        if *h.add(1) != 0 { family = *h.add(1); }
        if *h.add(2) != 0 { socktype = *h.add(2); }
    }
    if family != 0 && family != 2 { return -1; }
    let ai = libc_malloc(core::mem::size_of::<DarwinAddrinfo>()) as *mut DarwinAddrinfo;
    let sa = libc_malloc(16) as *mut DarwinSockaddrIn;
    if ai.is_null() || sa.is_null() { return -1; }
    core::ptr::write(sa, DarwinSockaddrIn {
        sin_len: 16,
        sin_family: 2,
        sin_port: port.to_be(),
        sin_addr: u32::from_ne_bytes(addr),
        sin_zero: [0u8; 8],
    });
    core::ptr::write(ai, DarwinAddrinfo {
        ai_flags: 0,
        ai_family: 2,
        ai_socktype: socktype,
        ai_protocol: if socktype == 2 { 17 } else { 6 },
        ai_addrlen: 16,
        ai_canonname: core::ptr::null_mut(),
        ai_addr: sa as *mut u8,
        ai_next: core::ptr::null_mut(),
    });
    *res = ai;
    0
}

#[no_mangle]
pub unsafe extern "C" fn _freeaddrinfo(ai: *mut DarwinAddrinfo) {
    let mut cur = ai;
    while !cur.is_null() {
        let next = (*cur).ai_next;
        if !(*cur).ai_addr.is_null() { libc_free((*cur).ai_addr); }
        libc_free(cur as *mut u8);
        cur = next;
    }
}

#[no_mangle]
pub unsafe extern "C" fn _gethostbyname(name: *const u8) -> *mut c_void {
    // Returns a static hostent with a single IPv4 address; only localhost /
    // numeric IPs are supported.
    static mut HOST: [u8; 64] = [0; 64];
    static mut ADDR: [u8; 4] = [127, 0, 0, 1];
    static mut LIST: [*mut u8; 2] = [core::ptr::null_mut(), core::ptr::null_mut()];
    if name.is_null() { return core::ptr::null_mut(); }
    let mut n = 0usize;
    while *name.add(n) != 0 && n < 256 { n += 1; }
    let s = String::from_utf8_lossy(core::slice::from_raw_parts(name, n)).into_owned();
    if s != "localhost" {
        let mut a = [0u8; 4];
        if _inet_pton(2, name, a.as_mut_ptr()) != 1 { return core::ptr::null_mut(); }
        ADDR = a;
    } else {
        ADDR = [127, 0, 0, 1];
    }
    LIST[0] = ADDR.as_mut_ptr();
    LIST[1] = core::ptr::null_mut();
    // Darwin hostent: h_name, h_aliases, h_addrtype(i32), h_length(i32), h_addr_list
    let p = HOST.as_mut_ptr();
    let namep = core::ptr::addr_of_mut!(HOST) as *mut u8;
    let aliases: *mut *mut u8 = core::ptr::null_mut();
    core::ptr::write_unaligned(p as *mut *mut u8, namep);
    core::ptr::write_unaligned(p.add(8) as *mut *mut *mut u8, aliases as *mut *mut u8);
    core::ptr::write_unaligned(p.add(16) as *mut i32, 2);
    core::ptr::write_unaligned(p.add(20) as *mut i32, 4);
    core::ptr::write_unaligned(p.add(24) as *mut *mut *mut u8, LIST.as_mut_ptr());
    p as *mut c_void
}

#[repr(C)]
struct DarwinPollFd {
    fd: i32,
    events: i16,
    revents: i16,
}

#[no_mangle]
pub unsafe extern "C" fn _poll(fds: *mut DarwinPollFd, nfds: u64, timeout: i32) -> i32 {
    // Darwin/Linux pollfd layout is identical.
    poll(fds as *mut c_void, nfds, timeout)
}

extern "C" {
    #[link_name = "malloc"]
    fn libc_malloc(n: usize) -> *mut u8;
    #[link_name = "free"]
    fn libc_free(p: *mut u8);
}

/// 1 when AF_INET sockets work on this platform, 0 otherwise (easyos: no
/// kernel INET stack in linuxserver).
#[no_mangle]
pub extern "C" fn dw_net_available() -> i32 {
    unsafe {
        let fd = socket(2, 1, 0);
        if fd < 0 { return 0; }
        close(fd);
        1
    }
}

/// Start a one-shot loopback HTTP server on 127.0.0.1 with an ephemeral port
/// that answers `GET <path>` with 200 + a small deterministic body. Returns
/// the port, or negative on failure. Used by the host NSURLSession E2E test.
#[no_mangle]
pub extern "C" fn dw_net_test_server_start() -> i32 {
    use std::io::{Read, Write};
    use std::net::TcpListener;
    let listener = match TcpListener::bind("127.0.0.1:0") {
        Ok(l) => l,
        Err(_) => return -1,
    };
    let port = match listener.local_addr() {
        Ok(a) => a.port() as i32,
        Err(_) => return -1,
    };
    std::thread::spawn(move || {
        for stream in listener.incoming() {
            let mut s = match stream { Ok(s) => s, Err(_) => break };
            let mut buf = [0u8; 2048];
            let _ = s.set_read_timeout(Some(std::time::Duration::from_secs(2)));
            let n = s.read(&mut buf).unwrap_or(0);
            let req = String::from_utf8_lossy(&buf[..n]).into_owned();
            let path = req.split_whitespace().nth(1).unwrap_or("/").to_string();
            let body = if path == "/hello" {
                "hello over http".to_string()
            } else if path == "/json" {
                "{\"ok\":true,\"n\":7}".to_string()
            } else {
                format!("path={}", path)
            };
            let status = if path == "/missing" { "404 Not Found" } else { "200 OK" };
            let resp = format!(
                "HTTP/1.1 {}\r\nContent-Type: text/plain\r\nX-Test: p22\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{}",
                status, body.len(), body
            );
            let _ = s.write_all(resp.as_bytes());
            let _ = s.flush();
        }
    });
    port
}

pub fn symbol_table() -> Vec<(&'static str, usize)> {
    vec![
        ("_socket", _socket as *const () as usize),
        ("_bind", _bind as *const () as usize),
        ("_listen", _listen as *const () as usize),
        ("_accept", _accept as *const () as usize),
        ("_connect", _connect as *const () as usize),
        ("_send", _send as *const () as usize),
        ("_recv", _recv as *const () as usize),
        ("_sendto", _sendto as *const () as usize),
        ("_recvfrom", _recvfrom as *const () as usize),
        ("_shutdown", _shutdown as *const () as usize),
        ("_setsockopt", _setsockopt as *const () as usize),
        ("_getsockopt", _getsockopt as *const () as usize),
        ("_getsockname", _getsockname as *const () as usize),
        ("_getpeername", _getpeername as *const () as usize),
        ("_htons", _htons as *const () as usize),
        ("_ntohs", _ntohs as *const () as usize),
        ("_htonl", _htonl as *const () as usize),
        ("_ntohl", _ntohl as *const () as usize),
        ("_inet_pton", _inet_pton as *const () as usize),
        ("_inet_ntop", _inet_ntop as *const () as usize),
        ("_getaddrinfo", _getaddrinfo as *const () as usize),
        ("_freeaddrinfo", _freeaddrinfo as *const () as usize),
        ("_gethostbyname", _gethostbyname as *const () as usize),
        ("_poll", _poll as *const () as usize),
        ("dw_net_available", dw_net_available as *const () as usize),
        ("dw_net_test_server_start", dw_net_test_server_start as *const () as usize),
        ("dw_net_http_request", dw_net_http_request as *const () as usize),
        ("dw_host_dlopen", dw_host_dlopen as *const () as usize),
        ("dw_host_dlsym", dw_host_dlsym as *const () as usize),
        ("dw_net_http_request_raw", dw_net_http_request_raw as *const () as usize),
        ("dw_net_free", dw_net_free as *const () as usize),
        ("dw_net_parse_headers", dw_net_parse_headers as *const () as usize),
        ("dw_proc_run", dw_proc_run as *const () as usize),
        ("dw_proc_spawn", dw_proc_spawn as *const () as usize),
        ("dw_self_rt_path", dw_self_rt_path as *const () as usize),
    ]
}
// P22 helpers appended to net_shims.rs: real HTTP client over the host socket
// layer (easyos: unavailable -> negative) and a host process-spawn helper for
// Process/NSTask.  Buffers are malloc'd and freed with _free / dw_free_raw.

#[repr(C)]
pub struct NetHttpResult {
    pub status: i32,
    pub body: *mut u8,
    pub body_len: usize,
    pub headers: *mut u8,
    pub headers_len: usize,
    pub error: i32,
}


/// Host-side dlopen/dlsym for guest dylibs that want to call an optional
/// host library (libjpeg, libcurl, ...).  The guest `_dlopen` only searches
/// loaded Mach-O images; this reaches the real host loader.
extern "C" {
    fn dlopen_inner(filename: *const core::ffi::c_char, flags: i32) -> *mut core::ffi::c_void;
}
#[no_mangle]
pub unsafe extern "C" fn dw_host_dlopen(name: *const u8, flags: i32) -> *mut core::ffi::c_void {
    extern "C" {
        fn dlopen(filename: *const core::ffi::c_char, flags: i32) -> *mut core::ffi::c_void;
    }
    if name.is_null() { return core::ptr::null_mut(); }
    dlopen(name as *const core::ffi::c_char, flags)
}
#[no_mangle]
pub unsafe extern "C" fn dw_host_dlsym(handle: *mut core::ffi::c_void, name: *const u8) -> *mut core::ffi::c_void {
    extern "C" {
        fn dlsym(handle: *mut core::ffi::c_void, symbol: *const core::ffi::c_char) -> *mut core::ffi::c_void;
    }
    if handle.is_null() || name.is_null() { return core::ptr::null_mut(); }
    dlsym(handle, name as *const core::ffi::c_char)
}

/// HTTPS support through the host libcurl (dlopen, optional).  Returns
/// Some(0) on success with `out` filled, Some(err) when curl is present but
/// the transfer failed, None when libcurl is unavailable (easyos).
unsafe fn https_via_curl(url: &str, method: &str, body: &[u8], out: *mut NetHttpResult) -> Option<i32> {
    use core::ffi::{c_char, c_int, c_long, c_void};
    extern "C" {
        fn dlopen(filename: *const c_char, flags: c_int) -> *mut c_void;
        fn dlsym(handle: *mut c_void, symbol: *const c_char) -> *mut c_void;
        fn dlerror() -> *const c_char;
    }
    let lib = dlopen(b"libcurl.so.4\0".as_ptr() as *const c_char, 2);
    if lib.is_null() {
        let e = dlerror();
        if !e.is_null() { eprintln!("[https] dlopen failed: {}", std::ffi::CStr::from_ptr(e).to_string_lossy()); }
        else { eprintln!("[https] dlopen failed (no dlerror)"); }
        return None;
    }
    macro_rules! sym { ($n:expr, $t:ty) => {{
        let p = dlsym(lib, concat!($n, "\0").as_ptr() as *const c_char);
        if p.is_null() { eprintln!("[https] dlsym failed: {}", $n); return None; }
        core::mem::transmute::<*mut c_void, $t>(p)
    }}; }
    type EasyInit = unsafe extern "C" fn() -> c_int;
    type EasySetopt = unsafe extern "C" fn(*mut c_void, c_int, ...) -> c_int;
    type EasyPerform = unsafe extern "C" fn(*mut c_void) -> c_int;
    type EasyGetinfo = unsafe extern "C" fn(*mut c_void, c_int, ...) -> c_int;
    type EasyStrerror = unsafe extern "C" fn(c_int) -> *const c_char;
    type EasyCleanup = unsafe extern "C" fn(*mut c_void);
    let init: EasyInit = sym!("curl_easy_init", EasyInit);
    let setopt: EasySetopt = sym!("curl_easy_setopt", EasySetopt);
    let perform: EasyPerform = sym!("curl_easy_perform", EasyPerform);
    let getinfo: EasyGetinfo = sym!("curl_easy_getinfo", EasyGetinfo);
    let strerror: EasyStrerror = sym!("curl_easy_strerror", EasyStrerror);
    let cleanup: EasyCleanup = sym!("curl_easy_cleanup", EasyCleanup);
    // Only need init if libcurl is really loaded; init is a no-op in modern curl.
    let _ = init();
    let h = sym!("curl_easy_init", fn() -> *mut c_void)();
    if h.is_null() { return Some(-1004); }
    const CURLOPT_URL: c_int = 10002;
    const CURLOPT_WRITEFUNCTION: c_int = 20011;
    const CURLOPT_WRITEDATA: c_int = 10001;
    const CURLOPT_HEADERFUNCTION: c_int = 20079;
    const CURLOPT_HEADERDATA: c_int = 10029;
    const CURLOPT_FOLLOWLOCATION: c_int = 52;
    const CURLOPT_TIMEOUT: c_int = 13;
    const CURLOPT_NOSIGNAL: c_int = 99;
    const CURLOPT_POSTFIELDS: c_int = 10015;
    const CURLOPT_POSTFIELDSIZE: c_int = 60;
    const CURLOPT_CUSTOMREQUEST: c_int = 10036;
    const CURLOPT_HTTPHEADER: c_int = 10023;
    const CURLINFO_RESPONSE_CODE: c_int = 0x200002;
    const CURLOPT_SSL_VERIFYPEER: c_int = 64;
    const CURLOPT_SSL_VERIFYHOST: c_int = 81;
    #[repr(C)]
    struct Buf { data: Vec<u8> }
    unsafe extern "C" fn write_cb(ptr: *mut u8, size: usize, nmemb: usize, user: *mut c_void) -> usize {
        let n = size * nmemb;
        let b = &mut *(user as *mut Buf);
        b.data.extend_from_slice(core::slice::from_raw_parts(ptr, n));
        n
    }
    let mut bodybuf = Buf { data: Vec::new() };
    let mut hdrbuf = Buf { data: Vec::new() };
    let url_c = std::ffi::CString::new(url).unwrap_or_default();
    let meth_c = std::ffi::CString::new(method).unwrap_or_default();
    let _ = setopt(h, CURLOPT_URL, url_c.as_ptr());
    let _ = setopt(h, CURLOPT_NOSIGNAL, 1i64);
    let _ = setopt(h, CURLOPT_TIMEOUT, 30i64);
    let _ = setopt(h, CURLOPT_FOLLOWLOCATION, 1i64);
    let _ = setopt(h, CURLOPT_SSL_VERIFYPEER, 0i64);
    let _ = setopt(h, CURLOPT_SSL_VERIFYHOST, 0i64);
    let _ = setopt(h, CURLOPT_WRITEFUNCTION, write_cb as *const () as *mut c_void);
    let _ = setopt(h, CURLOPT_WRITEDATA, &mut bodybuf as *mut Buf as *mut c_void);
    let _ = setopt(h, CURLOPT_HEADERFUNCTION, write_cb as *const () as *mut c_void);
    let _ = setopt(h, CURLOPT_HEADERDATA, &mut hdrbuf as *mut Buf as *mut c_void);
    if method != "GET" {
        let _ = setopt(h, CURLOPT_CUSTOMREQUEST, meth_c.as_ptr());
    }
    if !body.is_empty() {
        let _ = setopt(h, CURLOPT_POSTFIELDSIZE, body.len() as i64);
        let _ = setopt(h, CURLOPT_POSTFIELDS, body.as_ptr() as *const c_void);
    }
    let rc = perform(h);
    if rc != 0 {
        let _ = strerror(rc);
        cleanup(h);
        (*out).error = -1004;
        return Some(-1004);
    }
    let mut code: c_long = 0;
    let _ = getinfo(h, CURLINFO_RESPONSE_CODE, &mut code as *mut c_long);
    cleanup(h);
    (*out).status = code as i32;
    let alloc_copy = |v: &[u8]| -> (*mut u8, usize) {
        if v.is_empty() { return (core::ptr::null_mut(), 0); }
        let p = libc_malloc(v.len());
        if p.is_null() { return (core::ptr::null_mut(), 0); }
        core::ptr::copy_nonoverlapping(v.as_ptr(), p, v.len());
        (p, v.len())
    };
    let (bp, bl) = alloc_copy(&bodybuf.data);
    (*out).body = bp; (*out).body_len = bl;
    // header callback receives all header blocks (redirects included): keep the last block.
    let mut hb = &hdrbuf.data[..];
    if let Some(pos) = hdrbuf.data.windows(2).rposition(|w| w == b"\r\n\r\n") {
        let start = hdrbuf.data[..pos].windows(2).rposition(|w| w == b"\r\n\r\n").map(|p| p + 4).unwrap_or(0);
        hb = &hdrbuf.data[start..pos];
    }
    let (hp, hl) = alloc_copy(hb);
    (*out).headers = hp; (*out).headers_len = hl;
    Some(0)
}

/// Perform a blocking HTTP/1.1 request on the host.  `url` is
/// "http://host[:port]/path?query".  Returns 0 on success (status/body filled),
/// negative error codes otherwise (e.g. -1 when AF_INET is unavailable).
#[no_mangle]
pub unsafe extern "C" fn dw_net_http_request(
    url: *const u8,
    method: *const u8,
    req_body: *const u8,
    req_body_len: usize,
    out: *mut NetHttpResult,
) -> i32 {
    if out.is_null() { return -22; }
    (*out).status = 0;
    (*out).body = core::ptr::null_mut();
    (*out).body_len = 0;
    (*out).headers = core::ptr::null_mut();
    (*out).headers_len = 0;
    (*out).error = 0;
    if url.is_null() { return -22; }
    if dw_net_available() == 0 { return -1; }
    let mut n = 0usize;
    while *url.add(n) != 0 && n < 4096 { n += 1; }
    let u = String::from_utf8_lossy(core::slice::from_raw_parts(url, n)).into_owned();
    let m = if method.is_null() { "GET".to_string() } else {
        let mut mn = 0usize;
        while *method.add(mn) != 0 && mn < 32 { mn += 1; }
        String::from_utf8_lossy(core::slice::from_raw_parts(method, mn)).into_owned()
    };
    let body: Vec<u8> = if req_body.is_null() || req_body_len == 0 {
        Vec::new()
    } else {
        core::slice::from_raw_parts(req_body, req_body_len).to_vec()
    };
    // HTTPS: delegate to the host curl when available (dlopen so easyos without
    // libcurl keeps the plain-HTTP path).  Never used for http://.
    if u.starts_with("https://") {
        if let Some(rc) = https_via_curl(&u, &m, &body, out) { return rc; }
        return -2;
    }
    let rest = if let Some(r) = u.strip_prefix("http://") { r } else { return -2; };
    let (authority, path) = match rest.find('/') {
        Some(i) => (&rest[..i], &rest[i..]),
        None => (rest, "/"),
    };
    let (host, port) = match authority.rfind(':') {
        Some(i) => (&authority[..i], authority[i + 1..].parse::<u16>().unwrap_or(80)),
        None => (authority, 80u16),
    };
    use std::io::{Read, Write};
    use std::net::TcpStream;
    use std::time::Duration;
    let addr = format!("{}:{}", host, port);
    let mut stream = match TcpStream::connect(&addr) {
        Ok(s) => s,
        Err(_) => { (*out).error = -1004; return -1004; } // cannot connect to host
    };
    let _ = stream.set_read_timeout(Some(Duration::from_secs(5)));
    let _ = stream.set_write_timeout(Some(Duration::from_secs(5)));
    let mut req = format!(
        "{} {} HTTP/1.1\r\nHost: {}\r\nConnection: close\r\nContent-Length: {}\r\n",
        m, path, authority, body.len()
    );
    if !body.is_empty() {
        req.push_str("Content-Type: application/octet-stream\r\n");
    }
    req.push_str("\r\n");
    if stream.write_all(req.as_bytes()).is_err() || stream.write_all(&body).is_err() {
        (*out).error = -1005;
        return -1005;
    }
    let _ = stream.flush();
    let mut raw: Vec<u8> = Vec::new();
    let mut chunk = [0u8; 4096];
    loop {
        match stream.read(&mut chunk) {
            Ok(0) => break,
            Ok(k) => raw.extend_from_slice(&chunk[..k]),
            Err(_) => break,
        }
    }
    // Split headers / body.
    let sep = raw.windows(4).position(|w| w == b"\r\n\r\n");
    let (hdr_bytes, body_bytes): (&[u8], &[u8]) = match sep {
        Some(i) => (&raw[..i], &raw[i + 4..]),
        None => (&raw[..], &[]),
    };
    let hdr_str = String::from_utf8_lossy(hdr_bytes).into_owned();
    let status: i32 = hdr_str.lines().next()
        .and_then(|l| l.split_whitespace().nth(1))
        .and_then(|s| s.parse::<i32>().ok())
        .unwrap_or(0);
    // Handle chunked transfer-encoding.
    let mut decoded: Vec<u8> = body_bytes.to_vec();
    if hdr_str.to_lowercase().contains("transfer-encoding: chunked") {
        let mut outv = Vec::new();
        let mut i = 0usize;
        while i < body_bytes.len() {
            let line_end = match body_bytes[i..].windows(2).position(|w| w == b"\r\n") {
                Some(p) => i + p,
                None => break,
            };
            let szline = String::from_utf8_lossy(&body_bytes[i..line_end]);
            let sz = usize::from_str_radix(szline.trim().split(';').next().unwrap_or("0"), 16).unwrap_or(0);
            i = line_end + 2;
            if sz == 0 || i + sz > body_bytes.len() { break; }
            outv.extend_from_slice(&body_bytes[i..i + sz]);
            i += sz + 2;
        }
        decoded = outv;
    }
    let alloc_copy = |v: &[u8]| -> (*mut u8, usize) {
        if v.is_empty() { return (core::ptr::null_mut(), 0); }
        let p = libc_malloc(v.len());
        if p.is_null() { return (core::ptr::null_mut(), 0); }
        core::ptr::copy_nonoverlapping(v.as_ptr(), p, v.len());
        (p, v.len())
    };
    (*out).status = status;
    let (bp, bl) = alloc_copy(&decoded);
    (*out).body = bp;
    (*out).body_len = bl;
    let (hp, hl) = alloc_copy(hdr_bytes);
    (*out).headers = hp;
    (*out).headers_len = hl;
    0
}

/// C-layout-safe wrapper: writes 6 u64 words into `out`:
/// [status, body_ptr, body_len, headers_ptr, headers_len, error].
#[no_mangle]
pub unsafe extern "C" fn dw_net_http_request_raw(
    url: *const u8,
    method: *const u8,
    req_body: *const u8,
    req_body_len: usize,
    out: *mut u64,
) -> i32 {
    if out.is_null() { return -22; }
    let mut r = NetHttpResult { status: 0, body: core::ptr::null_mut(), body_len: 0, headers: core::ptr::null_mut(), headers_len: 0, error: 0 };
    let rc = dw_net_http_request(url, method, req_body, req_body_len, &mut r);
    *out.add(0) = r.status as u64;
    *out.add(1) = r.body as u64;
    *out.add(2) = r.body_len as u64;
    *out.add(3) = r.headers as u64;
    *out.add(4) = r.headers_len as u64;
    *out.add(5) = (r.error as i64) as u64;
    rc
}

#[no_mangle]
pub unsafe extern "C" fn dw_net_free(p: *mut u8) {
    if !p.is_null() { libc_free(p); }
}

/// Parse an HTTP response header block into a malloc'd "k=v\n" list (keys
/// lowercased, values trimmed).  Returns length or -1.
#[no_mangle]
pub unsafe extern "C" fn dw_net_parse_headers(hdr: *const u8, len: usize, out: *mut u8, cap: usize) -> i32 {
    if hdr.is_null() || out.is_null() { return -1; }
    let s = String::from_utf8_lossy(core::slice::from_raw_parts(hdr, len)).into_owned();
    let mut res = String::new();
    for line in s.lines().skip(1) {
        if let Some(i) = line.find(':') {
            let k = line[..i].trim().to_lowercase();
            let v = line[i + 1..].trim();
            res.push_str(&k);
            res.push('=');
            res.push_str(v);
            res.push('\n');
        }
    }
    let b = res.as_bytes();
    let n = b.len().min(cap);
    core::ptr::copy_nonoverlapping(b.as_ptr(), out, n);
    n as i32
}

/// Detached spawn (for LaunchServices / `open`): start `path` with the
/// NUL-separated `argv` vector and do not wait.  Returns 0 on success.
#[no_mangle]
pub unsafe extern "C" fn dw_proc_spawn(path: *const u8, argv: *const u8, argv_len: usize) -> i32 {
    if path.is_null() { return -1; }
    let mut pn = 0usize;
    while *path.add(pn) != 0 && pn < 4096 { pn += 1; }
    let prog = String::from_utf8_lossy(core::slice::from_raw_parts(path, pn)).into_owned();
    let mut args: Vec<String> = Vec::new();
    if !argv.is_null() && argv_len > 0 {
        let raw = core::slice::from_raw_parts(argv, argv_len);
        let mut start = 0usize;
        for i in 0..raw.len() {
            if raw[i] == 0 {
                args.push(String::from_utf8_lossy(&raw[start..i]).into_owned());
                start = i + 1;
            }
        }
    }
    use std::process::{Command, Stdio};
    let mut cmd = Command::new(&prog);
    if args.len() > 1 { cmd.args(&args[1..]); }
    cmd.stdin(Stdio::null()).stdout(Stdio::null()).stderr(Stdio::null());
    match cmd.spawn() {
        Ok(_) => 0,
        Err(_) => -1,
    }
}

/// Path of the darwulator-rt host binary (for launching guest executables).
#[no_mangle]
pub unsafe extern "C" fn dw_self_rt_path() -> *const u8 {
    static P: std::sync::OnceLock<std::ffi::CString> = std::sync::OnceLock::new();
    let c = P.get_or_init(|| {
        let exe = std::env::current_exe().ok()
            .and_then(|p| p.to_str().map(|s| s.to_string()))
            .unwrap_or_else(|| "darwulator-rt".to_string());
        std::ffi::CString::new(exe).unwrap_or_else(|_| std::ffi::CString::new("darwulator-rt").unwrap())
    });
    c.as_ptr() as *const u8
}

/// Run a host process (for Foundation `Process`/`NSTask`).  `argv` is a
/// NUL-separated argument vector; `out`/`err` are malloc'd buffers returned to
/// the caller; returns the exit status (or -1 on spawn failure).
#[no_mangle]
pub unsafe extern "C" fn dw_proc_run(
    path: *const u8,
    argv: *const u8,
    argv_len: usize,
    stdin_data: *const u8,
    stdin_len: usize,
    out_buf: *mut *mut u8,
    out_len: *mut usize,
    err_buf: *mut *mut u8,
    err_len: *mut usize,
) -> i32 {
    if out_buf.is_null() || out_len.is_null() || err_buf.is_null() || err_len.is_null() { return -1; }
    *out_buf = core::ptr::null_mut(); *out_len = 0;
    *err_buf = core::ptr::null_mut(); *err_len = 0;
    if path.is_null() || dw_net_available() == 0 && false { return -1; }
    let mut pn = 0usize;
    while *path.add(pn) != 0 && pn < 4096 { pn += 1; }
    let prog = String::from_utf8_lossy(core::slice::from_raw_parts(path, pn)).into_owned();
    let mut args: Vec<String> = Vec::new();
    if !argv.is_null() && argv_len > 0 {
        let raw = core::slice::from_raw_parts(argv, argv_len);
        let mut start = 0usize;
        for i in 0..raw.len() {
            if raw[i] == 0 {
                args.push(String::from_utf8_lossy(&raw[start..i]).into_owned());
                start = i + 1;
            }
        }
    }
    use std::process::{Command, Stdio};
    let mut cmd = Command::new(&prog);
    if args.len() > 1 { cmd.args(&args[1..]); }
    cmd.stdin(if stdin_data.is_null() { Stdio::null() } else { Stdio::piped() });
    cmd.stdout(Stdio::piped());
    cmd.stderr(Stdio::piped());
    let mut child = match cmd.spawn() {
        Ok(c) => c,
        Err(_) => return -1,
    };
    if !stdin_data.is_null() && stdin_len > 0 {
        if let Some(mut si) = child.stdin.take() {
            use std::io::Write;
            let _ = si.write_all(core::slice::from_raw_parts(stdin_data, stdin_len));
        }
    }
    match child.wait_with_output() {
        Ok(o) => {
            let copy = |v: &[u8]| -> (*mut u8, usize) {
                if v.is_empty() { return (core::ptr::null_mut(), 0); }
                let p = libc_malloc(v.len());
                if p.is_null() { return (core::ptr::null_mut(), 0); }
                core::ptr::copy_nonoverlapping(v.as_ptr(), p, v.len());
                (p, v.len())
            };
            let (op, ol) = copy(&o.stdout);
            let (ep, el) = copy(&o.stderr);
            *out_buf = op; *out_len = ol;
            *err_buf = ep; *err_len = el;
            o.status.code().unwrap_or(-1)
        }
        Err(_) => -1,
    }
}
