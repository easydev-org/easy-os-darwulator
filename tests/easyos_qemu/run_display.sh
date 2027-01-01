#!/usr/bin/env bash
# tests/easyos_qemu/run_display.sh — real display output on easyos virtio-gpu:
#   launcher grants a 200x140 zone framebuffer as `fb-zone-a` pages (+fb0-buf
#   for /dev/fb0), spawns gpud (virtio-gpu device owner), displaysrv (display
#   front-end) and the guest that runs darwulator-rt tests/ui/fb.swift.macho
#   (SwiftUI -> CGFramebuffer -> /dev/fb0 = the same pages), then asks
#   displaysrv to scanout zone a. Passes when virtio-gpu accepts the resource,
#   scanout+flush succeed, and the guest's pixel probe passed.
set -eu
export PATH="/root/work/rust/bin:/root/work/swift-toolchain/usr/bin:${HOME}/.cargo/bin:/root/.cargo/bin:$PATH"
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
EASYRT="${EASYRT:-/root/work/easy-os-easyrt}"
EASY_KERNEL="${EASY_KERNEL:-/root/work/easy-os-kernel}"
CUBE_SRC="${CUBE_SRC:-/root/work/easy-os-cube}"
LSRV_SRC="${LSRV_SRC:-/root/work/unixulator}"
ACCEL="${QEMU_ACCEL:-kvm}"
CPU="${QEMU_CPU:-host}"
if [ "$ACCEL" != "kvm" ]; then CPU="${QEMU_CPU:-max}"; fi
KERNEL="$EASY_KERNEL/build/kernel.elf"
OUT="${CUBE_OUT:-/tmp/dw_easyos_display}"
TGT=x86_64-unknown-none
W=200
H=140
PAGES=$(( (W * H * 4 + 4095) / 4096 ))
CFLAGS="-C panic=abort -C relocation-model=pic -C opt-level=2 -C debuginfo=0 -C link-arg=-nostdlib -C link-arg=-static -C link-arg=-no-pie -C link-arg=--image-base=0x8000000000 -C link-arg=--build-id=none"

cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null ) || true
[ -f "$KERNEL" ] || { echo "missing kernel: $KERNEL"; exit 1; }
[ -f tests/ui/fb.swift.macho ] || { echo "missing tests/ui/fb.swift.macho"; exit 1; }

rm -rf "$OUT"; mkdir -p "$OUT/rootfs" "$OUT/embed" "$OUT/w"
python3 "$CUBE_SRC/tests/rootfs_min.py" / "$OUT/rootfs" bin/dash bin/cat >/dev/null
mkdir -p "$OUT/rootfs/dw/tests/foundation" "$OUT/rootfs/dw/tests/swiftlibs" "$OUT/rootfs/dw/tests/ui/libs" "$OUT/rootfs/etc/cube"
cp crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$OUT/rootfs/dw/"
cp tests/foundation/libFoundation.dylib tests/foundation/libObjectiveC.dylib "$OUT/rootfs/dw/tests/foundation/"
cp tests/swiftlibs/*.dylib "$OUT/rootfs/dw/tests/swiftlibs/"
cp tests/ui/libs/*.dylib "$OUT/rootfs/dw/tests/ui/libs/"
cp tests/ui/fb.swift.macho "$OUT/rootfs/dw/tests/fb.swift.macho"
printf '/dw\0' > "$OUT/rootfs/etc/cube/workdir"
printf 'FB0_W=200\0FB0_H=140\0TZ=UTC\0' > "$OUT/rootfs/etc/cube/env"
python3 "$CUBE_SRC/tools/cubepack.py" "$OUT/rootfs" "$OUT/rootfs.img" >/dev/null

gcc -static -nostdlib -no-pie -O2 -fno-builtin -fno-stack-protector \
  -Wl,-Ttext-segment=0x8000000000 -Wl,-e,_start -o "$OUT/fb_verify" tests/easyos_qemu/fb_verify.c
[ -x "$OUT/fb_verify" ] || { echo "fb_verify build failed"; exit 1; }

( cd "$EASYRT" && RUSTFLAGS="$CFLAGS" cargo build --target $TGT --release --offline >/dev/null 2>&1 || true )
LIB="$EASYRT/target/$TGT/release/libeasyrt.rlib"
[ -f "$LIB" ] || LIB="$EASYRT/target/$TGT/debug/libeasyrt.rlib"
[ -f "$LIB" ] || { echo "easyrt build failed"; exit 1; }
rustc --edition 2021 --target $TGT $CFLAGS --extern easyrt="$LIB" -o "$OUT/imagefs" "$CUBE_SRC/imagefs_rs/src/main.rs" 2>&1 | grep -E "^error" -A6 | head -20 || true
[ -x "$OUT/imagefs" ] || { echo "imagefs build failed"; exit 1; }
for b in gpud displaysrv; do
  rustc --edition 2021 --target $TGT $CFLAGS --extern easyrt="$LIB" -o "$OUT/$b" "$CUBE_SRC/desktop_rs/src/bin/$b.rs" 2>&1 | grep -E "^error" -A6 | head -20 || true
  [ -x "$OUT/$b" ] || { echo "$b build failed"; exit 1; }
done
cp "$LSRV_SRC/build.rs" "$OUT/w/build.rs"
cp "$LSRV_SRC/src/"*.rs "$OUT/w/"
mkdir -p "$OUT/w/vdso" "$OUT/w/fastlib" "$OUT/w/.cargo"
cp "$LSRV_SRC/vdso/"* "$OUT/w/vdso/" 2>/dev/null || true
cp "$LSRV_SRC/fastlib/"* "$OUT/w/fastlib/" 2>/dev/null || true
cat > "$OUT/w/Cargo.toml" <<CEOF
[package]
name = "linuxserver"
version = "0.1.0"
edition = "2021"
build = "build.rs"
[[bin]]
name = "linuxserver"
path = "main.rs"
[dependencies]
easyrt = { path = "$EASYRT" }
[profile.release]
opt-level = 2
CEOF
cat > "$OUT/w/.cargo/config.toml" <<'CEOF'
[build]
target = "x86_64-unknown-none"
[target.x86_64-unknown-none]
rustflags = ["-C","panic=abort","-C","relocation-model=pic","-C","opt-level=2","-C","debuginfo=0","-C","link-arg=-nostdlib","-C","link-arg=-static","-C","link-arg=-no-pie","-C","link-arg=--image-base=0x8000000000","-C","link-arg=--build-id=none"]
CEOF
printf '/dw\0' > "$OUT/workdir"
printf '/bin/sh\0' > "$OUT/w/argv.bin"
( cd "$OUT/w" && LSRV_PROG=/bin/fb_verify LSRV_ARGV="$OUT/w/argv.bin" \
    LSRV_FILES="/bin/fb_verify=$OUT/fb_verify;/etc/cube/workdir=$OUT/workdir" \
    LSRV_DIRS="/;/bin;/etc;/etc/cube;/tmp;/dev" \
    LSRV_GUEST_ELF="$OUT/fb_verify" cargo build --release --offline 2>&1 | grep -E "^error" -A8 | head -20 || true )
LSO="$OUT/w/target/$TGT/release/linuxserver"
[ -x "$LSO" ] || { echo "linuxserver build failed"; exit 1; }

cat > "$OUT/launch.rs" <<RS
#![no_std]
#![no_main]
#![allow(unsafe_code)]
use easyrt as e;
const IMAGEFS_ELF: &[u8] = include_bytes!("embed/imagefs");
const LINUXSERVER_ELF: &[u8] = include_bytes!("embed/linuxserver");
const ROOTFS_IMG: &[u8] = include_bytes!("embed/rootfs.img");
const GPUD: &[u8] = include_bytes!("embed/gpud");
const DISPLAYSRV: &[u8] = include_bytes!("embed/displaysrv");
const PAGES: u64 = $PAGES;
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
    // zone framebuffer pages: fb-zone-a (for virtio-gpu) and fb0-buf (for /dev/fb0)
    let mut fbpages = [usize::MAX; 64];
    for i in 0..(PAGES as usize) {
        let sp = match e::create_shared_page(e::CAP_READ | e::CAP_WRITE | e::CAP_GRANT) { Some(s) => s, None => e::exit(1) };
        if let Some(va) = e::map_shared(sp) { let s = e::slice_at_mut(va, 4096); for b in s.iter_mut() { *b = 0; } }
        fbpages[i] = sp;
    }
    // gpud owns the virtio-gpu device
    let gpu_dev = {
        let mut found = usize::MAX;
        let mut i = 0u64;
        while i < 32 {
            if let Some(dev) = e::platform_device(i) {
                if let Some(v) = e::device_map(dev) {
                    let magic = unsafe { core::ptr::read_volatile(v as *const u32) };
                    let id = unsafe { core::ptr::read_volatile((v + 8) as *const u32) };
                    if magic == 0x7472_6976 && id == 16 { found = dev; break; }
                }
            }
            i += 1;
        }
        found
    };
    if gpu_dev == usize::MAX { e::console_write(b"[disp] no virtio-gpu\n"); e::exit(1); }
    let gpid = match e::spawn_suspended_chunks(GPUD, 1) { Some(p) => p, None => e::exit(1) };
    let _ = e::cap_copy_named(gpu_dev, gpid as usize, e::CAP_READ | e::CAP_WRITE, b"gpu-device");
    if let Some(q) = e::create_shared_page(e::CAP_READ | e::CAP_WRITE | e::CAP_GRANT) {
        let _ = e::cap_copy_named(q, gpid as usize, e::CAP_READ | e::CAP_WRITE, b"gpu-queue");
    }
    let greq = match e::create_endpoint(e::CAP_SEND | e::CAP_RECV | e::CAP_GRANT) { Some(s) => s, None => e::exit(1) };
    let grep = match e::create_endpoint(e::CAP_SEND | e::CAP_RECV | e::CAP_GRANT) { Some(s) => s, None => e::exit(1) };
    let _ = e::cap_copy_named(greq, gpid as usize, e::CAP_RECV, b"gpud-req-recv");
    let _ = e::cap_copy_named(grep, gpid as usize, e::CAP_SEND, b"gpud-rep-send");
    // gpud resolves fb-zone-a[.N] page caps by name; grant them to gpud too.
    for i in 0..(PAGES as usize) {
        let mut nm = [0u8; 24]; nm[..9].copy_from_slice(b"fb-zone-a");
        let mut nl = 9usize;
        if i > 0 {
            nm[nl] = b'.'; nl += 1;
            let mut d = [0u8; 4]; let mut n = 0usize; let mut v = i;
            while v > 0 { d[n] = b'0' + (v % 10) as u8; n += 1; v /= 10; }
            for k in (0..n).rev() { nm[nl] = d[k]; nl += 1; }
        }
        let _ = e::cap_copy_named(fbpages[i], gpid as usize, e::CAP_READ | e::CAP_WRITE, &nm[..nl]);
    }
    if let Some(sp) = e::build_startup_page(&[b"gpud"], &[], &[]) { let _ = e::map_into(gpid as usize, sp, e::STARTUP_VA); }
    let _ = e::start_task(gpid);
    e::sleep(20);
    // displaysrv registers zone a (200x140) with gpud
    let dpid = match e::spawn_suspended_chunks(DISPLAYSRV, 1) { Some(p) => p, None => e::exit(1) };
    let _ = e::cap_copy_named(fbpages[0], dpid as usize, e::CAP_READ | e::CAP_WRITE | e::CAP_GRANT, b"fb-zone-a");
    let _ = e::cap_copy_named(greq, dpid as usize, e::CAP_SEND, b"gpud-req-send");
    let _ = e::cap_copy_named(grep, dpid as usize, e::CAP_RECV, b"gpud-rep-recv");
    let dreq = match e::create_endpoint(e::CAP_SEND | e::CAP_RECV | e::CAP_GRANT) { Some(s) => s, None => e::exit(1) };
    let drep = match e::create_endpoint(e::CAP_SEND | e::CAP_RECV | e::CAP_GRANT) { Some(s) => s, None => e::exit(1) };
    let _ = e::cap_copy_named(dreq, dpid as usize, e::CAP_RECV, b"display-req-recv");
    let _ = e::cap_copy_named(drep, dpid as usize, e::CAP_SEND, b"display-rep-send");
    let bn = b"virtio-gpu"; let wb = b"200"; let hb = b"140"; let la = b"a";
    if let Some(sp) = e::build_startup_page(&[b"displaysrv", bn, wb, hb, la], &[], &[]) { let _ = e::map_into(dpid as usize, sp, e::STARTUP_VA); }
    let _ = e::start_task(dpid);
    // linuxserver: /dev/fb0 = same fbpages
    let lpid = match e::spawn_suspended_chunks(LINUXSERVER_ELF, 12) { Some(p) => p, None => e::exit(1) };
    let _ = e::cap_copy_named(fs_open, lpid as usize, e::CAP_SEND, b"fs-open-send");
    for i in 0..(PAGES as usize) {
        let mut nm = [0u8; 16]; nm[..7].copy_from_slice(b"fb0-buf");
        let mut nl = 7usize;
        if i > 0 { nm[nl] = b'.'; nl += 1; nm[nl] = b'0' + i as u8; nl += 1; }
        let _ = e::cap_copy_named(fbpages[i], lpid as usize, e::CAP_READ | e::CAP_WRITE | e::CAP_GRANT, &nm[..nl]);
    }
    let wenv = b"FB0_W=200"; let henv = b"FB0_H=140";
    if let Some(sp) = e::build_startup_page(&[b"linuxserver"], &[wenv, henv], &[]) { let _ = e::map_into(lpid as usize, sp, e::STARTUP_VA); }
    let _ = e::start_task(lpid);
    let code = e::wait(lpid);
    // switch scanout to zone a via displaysrv and report
    let req_id = match e::cap_objid(dreq) { Some(x) => x, None => e::exit(1) };
    let rep_id = match e::cap_objid(drep) { Some(x) => x, None => e::exit(1) };
    e::send(req_id, 0);
    let res = e::recv(rep_id);
    e::console_write(b"[disp] guest="); putn(code as u64); e::console_write(b" scanout_res="); putn(res); e::console_write(b"\n");
    e::exit(if code == 0 && res == 1 { 0 } else { 1 })
}
e::easy_entry!(main);
RS
cp "$OUT/imagefs" "$OUT/embed/imagefs"
cp "$LSO" "$OUT/embed/linuxserver"
cp "$OUT/rootfs.img" "$OUT/embed/rootfs.img"
cp "$OUT/gpud" "$OUT/embed/gpud"
cp "$OUT/displaysrv" "$OUT/embed/displaysrv"
rustc --edition 2021 --target $TGT $CFLAGS --extern easyrt="$LIB" -o "$OUT/launch" "$OUT/launch.rs" 2>&1 | grep -E "^error" -A6 | head -20 || true
[ -x "$OUT/launch" ] || { echo "launcher build failed"; exit 1; }

LOG="$OUT/serial.log"
qemu-system-x86_64 -machine "microvm,accel=$ACCEL" -cpu "$CPU" -smp 1 -m 512M \
  -nographic -no-reboot -global virtio-mmio.force-legacy=false -device virtio-gpu-device \
  -kernel "$KERNEL" -initrd "$OUT/launch" > "$LOG" 2>&1 &
QPID=$!
deadline=$(( $(date +%s) + ${QEMU_TIMEOUT:-120} ))
while kill -0 "$QPID" 2>/dev/null; do
  if grep -aq "\[disp\] guest=\|all guests exited\|DISPLAY_READY" "$LOG" 2>/dev/null || [ "$(date +%s)" -ge "$deadline" ]; then
    sleep 2
    kill -TERM "$QPID" 2>/dev/null || true
    sleep 0.5
    kill -KILL "$QPID" 2>/dev/null || true
    break
  fi
  sleep 0.3
done
wait "$QPID" 2>/dev/null || true
tr -d '\000\r' < "$LOG" > "$OUT/serial.txt"
grep -vE "^\[mk\]" "$OUT/serial.txt" | tail -35
if grep -q "FB_PROBE_OK" "$OUT/serial.txt" && grep -q "\[disp\] guest=0 scanout_res=1" "$OUT/serial.txt"; then
  echo "PHASE11_DISPLAY_EASYOS_PASS"
else
  echo "PHASE11_DISPLAY_EASYOS_FAIL"; exit 1
fi
