#![no_std]
#![no_main]
#![allow(unsafe_code)]
use easyrt as e;
const IMAGEFS_ELF: &[u8] = include_bytes!("embed/imagefs");
const RING3DS_ELF: &[u8] = include_bytes!("embed/ring3ds");
const ROOTFS_IMG: &[u8] = include_bytes!("embed/rootfs.img");
fn putn(mut v: u64) { let mut b = [0u8; 20]; let mut n = 0usize; if v == 0 { b[0] = b'0'; n = 1; } while v > 0 { b[n] = b'0' + (v % 10) as u8; n += 1; v /= 10; } for i in 0..n { e::console_put(b[n - 1 - i]); } }
fn main() -> ! {
    let fs_open = match e::create_endpoint(e::CAP_SEND | e::CAP_RECV | e::CAP_GRANT) { Some(s) => s, None => e::exit(1) };
    let pages = ((ROOTFS_IMG.len() + 4095) / 4096) as u64;
    let rgn = match e::region_create_scatter(pages) { Some(r) => r, None => e::exit(1) };
    let va = match e::region_map(rgn) { Some(v) => v, None => e::exit(1) };
    unsafe { core::ptr::copy_nonoverlapping(ROOTFS_IMG.as_ptr(), va as *mut u8, ROOTFS_IMG.len()); }
    let fpid = match e::spawn_suspended_chunks(IMAGEFS_ELF, 1) { Some(p) => p, None => e::exit(1) };
    let _ = e::cap_copy_named(rgn, fpid as usize, e::CAP_READ | e::CAP_WRITE, b"cube-image");
    let _ = e::cap_copy_named(fs_open, fpid as usize, e::CAP_SEND | e::CAP_RECV | e::CAP_GRANT, b"fs-open");
    if let Some(sp) = e::build_startup_page(&[b"imagefs"], &[], &[]) { let _ = e::map_into(fpid as usize, sp, e::STARTUP_VA); }
    let _ = e::start_task(fpid);
    // native ring-3 darwinserver: receives fs-open (SEND) + the FsSession client
    // creates its own reply endpoint; it reads the Mach-O from imagefs and runs it.
    let dpid = match e::spawn_suspended_chunks(RING3DS_ELF, 4) { Some(p) => p, None => { e::console_write(b"[launch] ring3ds spawn fail\n"); e::exit(1) } };
    let _ = e::cap_copy_named(fs_open, dpid as usize, e::CAP_SEND, b"fs-open");
    if let Some(sp) = e::build_startup_page(&[b"darwinserver"], &[], &[]) { let _ = e::map_into(dpid as usize, sp, e::STARTUP_VA); }
    let _ = e::start_task(dpid);
    let code = e::wait(dpid);
    e::console_write(b"[launch] ring3ds exit="); putn(code as u64); e::console_write(b"\n");
    e::exit(if code == 0 { 0 } else { 1 })
}
e::easy_entry!(main);
