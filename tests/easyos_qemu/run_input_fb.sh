#!/usr/bin/env bash
# tests/easyos_qemu/run_input_fb.sh — end-to-end interactive loop on easyos:
#   launcher grants 120x80 fb0-buf SharedPages + an `input-page` ring, spawns
#   an injector task that emits mouse REL moves + left click into the ring;
#   guest runs darwulator-rt tests/ui/input_fb.swift.macho which opens
#   /dev/fb0 + /dev/input/event1, pumps the events into AppKit, clicks the
#   SwiftUI Button (count 0 -> 1), re-renders and presents to /dev/fb0.
#   A static verifier then reads /dev/fb0 back to confirm the "count=1" frame.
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
OUT="${CUBE_OUT:-/tmp/dw_easyos_input_fb}"
TGT=x86_64-unknown-none
W=120
H=80
PAGES=$(( (W * H * 4 + 4095) / 4096 ))
CFLAGS="-C panic=abort -C relocation-model=pic -C opt-level=2 -C debuginfo=0 -C link-arg=-nostdlib -C link-arg=-static -C link-arg=-no-pie -C link-arg=--image-base=0x8000000000 -C link-arg=--build-id=none"

cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null ) || true
[ -f "$KERNEL" ] || { echo "missing kernel: $KERNEL"; exit 1; }
[ -f tests/ui/input_fb.swift.macho ] || { echo "missing tests/ui/input_fb.swift.macho"; exit 1; }

rm -rf "$OUT"; mkdir -p "$OUT/rootfs" "$OUT/embed" "$OUT/w"
python3 "$CUBE_SRC/tests/rootfs_min.py" / "$OUT/rootfs" bin/dash bin/cat >/dev/null
mkdir -p "$OUT/rootfs/dw/tests/foundation" "$OUT/rootfs/dw/tests/swiftlibs" "$OUT/rootfs/dw/tests/ui/libs" "$OUT/rootfs/etc/cube"
cp crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$OUT/rootfs/dw/"
cp tests/foundation/libFoundation.dylib tests/foundation/libObjectiveC.dylib "$OUT/rootfs/dw/tests/foundation/"
cp tests/swiftlibs/*.dylib "$OUT/rootfs/dw/tests/swiftlibs/"
cp tests/ui/libs/*.dylib "$OUT/rootfs/dw/tests/ui/libs/"
cp tests/ui/input_fb.swift.macho "$OUT/rootfs/dw/tests/input_fb.swift.macho"
printf '/dw\0' > "$OUT/rootfs/etc/cube/workdir"
printf 'FB0_W=120\0FB0_H=80\0TZ=UTC\0' > "$OUT/rootfs/etc/cube/env"
python3 "$CUBE_SRC/tools/cubepack.py" "$OUT/rootfs" "$OUT/rootfs.img" >/dev/null

# ---- guest static verifier: reads /dev/fb0 and checks "count=1" frame ----
gcc -static -nostdlib -no-pie -O2 -fno-builtin -fno-stack-protector \
  -Wl,-Ttext-segment=0x8000000000 -Wl,-e,_start -o "$OUT/fb_verify" tests/easyos_qemu/input_fb_verify.c
[ -x "$OUT/fb_verify" ] || { echo "fb_verify build failed"; exit 1; }

( cd "$EASYRT" && RUSTFLAGS="$CFLAGS" cargo build --target $TGT --release --offline >/dev/null 2>&1 || true )
LIB="$EASYRT/target/$TGT/release/libeasyrt.rlib"
[ -f "$LIB" ] || LIB="$EASYRT/target/$TGT/debug/libeasyrt.rlib"
[ -f "$LIB" ] || { echo "easyrt build failed"; exit 1; }
rustc --edition 2021 --target $TGT $CFLAGS --extern easyrt="$LIB" -o "$OUT/imagefs" "$CUBE_SRC/imagefs_rs/src/main.rs" 2>&1 | grep -E "^error" -A6 | head -20 || true
[ -x "$OUT/imagefs" ] || { echo "imagefs build failed"; exit 1; }
cp "$LSRV_SRC/build.rs" "$OUT/w/build.rs"
cp "$LSRV_SRC/src/"*.rs "$OUT/w/"
cp "$LSRV_SRC/src/"*.rs "$OUT/w/" 2>/dev/null || true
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
cp "$LSRV_SRC/src/vfs.rs" "$OUT/w/" 2>/dev/null || true
LSO="$OUT/w/target/$TGT/release/linuxserver"
[ -x "$LSO" ] || { echo "linuxserver build failed"; exit 1; }

# ---- guest injector task (pushes mouse moves + click into input-page) ----
cat > "$OUT/inject.rs" <<'RS'
#![no_std]
#![no_main]
#![allow(unsafe_code)]
use easyrt as e;
const MAGIC: u32 = 0x494E_5054;
const HDR: usize = 128;
const REC: usize = 24;
const EV_SYN: u16 = 0;
const EV_KEY: u16 = 1;
const EV_REL: u16 = 2;
const BTN_LEFT: u16 = 0x110;
fn push(va: usize, cap: usize, base: usize, head_off: usize, tail_off: usize, ty: u16, code: u16, value: i32) -> bool {
    unsafe {
        let head = core::ptr::read_volatile((va + head_off) as *const u32);
        let tail = core::ptr::read_volatile((va + tail_off) as *const u32);
        if head.wrapping_sub(tail) as usize >= cap { return false; }
        let off = base + (head as usize % cap) * REC;
        core::ptr::write_volatile((va + off) as *mut u64, 1704067200u64);
        core::ptr::write_volatile((va + off + 8) as *mut u64, 0u64);
        core::ptr::write_volatile((va + off + 16) as *mut u16, ty);
        core::ptr::write_volatile((va + off + 18) as *mut u16, code);
        core::ptr::write_volatile((va + off + 20) as *mut i32, value);
        core::ptr::write_volatile((va + head_off) as *mut u32, head.wrapping_add(1));
        true
    }
}
fn main() -> ! {
    let slot = match e::cap_slot_named(e::CAP_SHAREDPAGE, b"input-page") { Some(s) => s, None => e::exit(1) };
    let va = match e::map_shared(slot) { Some(v) => v, None => e::exit(1) };
    let rd = |o: usize| unsafe { core::ptr::read_volatile((va + o) as *const u32) };
    if rd(0) != MAGIC { e::console_write(b"[inj] bad magic\n"); e::exit(1); }
    let cap = rd(4) as usize;
    let base = HDR + cap * REC;
    e::console_write(b"[inj] up\n");
    e::sleep(300);
    let mut rounds = 0u32;
    loop {
        if rd(24) != 0 { break; }
        // mouse move toward the Button center (60,55) from (4,4): +56,+51
        let _ = push(va, cap, base, 16, 20, EV_REL, 0, 56);
        let _ = push(va, cap, base, 16, 20, EV_REL, 1, 51);
        let _ = push(va, cap, base, 16, 20, EV_SYN, 0, 0);
        let _ = push(va, cap, base, 16, 20, EV_KEY, BTN_LEFT, 1);
        let _ = push(va, cap, base, 16, 20, EV_SYN, 0, 0);
        let _ = push(va, cap, base, 16, 20, EV_KEY, BTN_LEFT, 0);
        let _ = push(va, cap, base, 16, 20, EV_SYN, 0, 0);
        rounds += 1;
        if rounds > 200 { break; }
        e::sleep(100);
    }
    e::console_write(b"[inj] done\n");
    e::exit(0)
}
e::easy_entry!(main);
RS
rustc --edition 2021 --target $TGT $CFLAGS --extern easyrt="$LIB" -o "$OUT/inject" "$OUT/inject.rs" 2>&1 | grep -E "^error" -A6 | head -20 || true
[ -x "$OUT/inject" ] || { echo "inject build failed"; exit 1; }

# ---- launcher ----
cat > "$OUT/launch.rs" <<RS
#![no_std]
#![no_main]
#![allow(unsafe_code)]
use easyrt as e;
const IMAGEFS_ELF: &[u8] = include_bytes!("embed/imagefs");
const LINUXSERVER_ELF: &[u8] = include_bytes!("embed/linuxserver");
const ROOTFS_IMG: &[u8] = include_bytes!("embed/rootfs.img");
const INJECT: &[u8] = include_bytes!("embed/inject");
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
    // fb pages (120x80x4 = 3 pages)
    let mut fbpages = [usize::MAX; 32];
    for i in 0..(PAGES as usize) {
        let sp = match e::create_shared_page(e::CAP_READ | e::CAP_WRITE | e::CAP_GRANT) { Some(s) => s, None => e::exit(1) };
        if let Some(va) = e::map_shared(sp) { let s = e::slice_at_mut(va, 4096); for b in s.iter_mut() { *b = 0; } }
        fbpages[i] = sp;
    }
    // input ring page
    let ipage = match e::create_shared_page(e::CAP_READ | e::CAP_WRITE | e::CAP_GRANT) { Some(s) => s, None => e::exit(1) };
    if let Some(iva) = e::map_shared(ipage) {
        let p = e::slice_at_mut(iva, 4096);
        p[0..4].copy_from_slice(&0x494E_5054u32.to_le_bytes());
        p[4..8].copy_from_slice(&64u32.to_le_bytes());
    }
    let lpid = match e::spawn_suspended_chunks(LINUXSERVER_ELF, 12) { Some(p) => p, None => e::exit(1) };
    let _ = e::cap_copy_named(fs_open, lpid as usize, e::CAP_SEND, b"fs-open-send");
    let _ = e::cap_copy_named(ipage, lpid as usize, e::CAP_READ | e::CAP_WRITE, b"input-page");
    for i in 0..(PAGES as usize) {
        let mut nm = [0u8; 16]; nm[..7].copy_from_slice(b"fb0-buf");
        let mut nl = 7usize;
        if i > 0 { nm[nl] = b'.'; nl += 1; nm[nl] = b'0' + i as u8; nl += 1; }
        let _ = e::cap_copy_named(fbpages[i], lpid as usize, e::CAP_READ | e::CAP_WRITE | e::CAP_GRANT, &nm[..nl]);
    }
    let wenv = b"FB0_W=120"; let henv = b"FB0_H=80";
    if let Some(sp) = e::build_startup_page(&[b"linuxserver"], &[wenv, henv], &[]) { let _ = e::map_into(lpid as usize, sp, e::STARTUP_VA); }
    let _ = e::start_task(lpid);
    // injector task
    let ipid = match e::spawn_suspended_chunks(INJECT, 1) { Some(p) => p, None => e::exit(1) };
    let _ = e::cap_copy_named(ipage, ipid as usize, e::CAP_READ | e::CAP_WRITE, b"input-page");
    if let Some(sp) = e::build_startup_page(&[b"inject"], &[], &[]) { let _ = e::map_into(ipid as usize, sp, e::STARTUP_VA); }
    let _ = e::start_task(ipid);
    let code = e::wait(lpid);
    if let Some(iva) = e::map_shared(ipage) {
        let p = e::slice_at_mut(iva, 4096);
        p[24..28].copy_from_slice(&1u32.to_le_bytes());
    }
    let _ = e::wait(ipid);
    e::console_write(b"[ifb] guest exit="); putn(code as u64); e::console_write(b"\n");
    e::exit(if code == 0 { 0 } else { 1 })
}
e::easy_entry!(main);
RS
cp "$OUT/imagefs" "$OUT/embed/imagefs"
cp "$LSO" "$OUT/embed/linuxserver"
cp "$OUT/rootfs.img" "$OUT/embed/rootfs.img"
cp "$OUT/inject" "$OUT/embed/inject"
rustc --edition 2021 --target $TGT $CFLAGS --extern easyrt="$LIB" -o "$OUT/launch" "$OUT/launch.rs" 2>&1 | grep -E "^error" -A6 | head -20 || true
[ -x "$OUT/launch" ] || { echo "launcher build failed"; exit 1; }

LOG="$OUT/serial.log"
qemu-system-x86_64 -machine "microvm,accel=$ACCEL" -cpu "$CPU" -smp 1 -m 512M \
  -nographic -no-reboot -global virtio-mmio.force-legacy=false \
  -kernel "$KERNEL" -initrd "$OUT/launch" > "$LOG" 2>&1 &
QPID=$!
deadline=$(( $(date +%s) + ${QEMU_TIMEOUT:-120} ))
while kill -0 "$QPID" 2>/dev/null; do
  if grep -aq "INPUT_FB_DONE\|all guests exited" "$LOG" 2>/dev/null || [ "$(date +%s)" -ge "$deadline" ]; then
    sleep 1
    kill -TERM "$QPID" 2>/dev/null || true
    sleep 0.5
    kill -KILL "$QPID" 2>/dev/null || true
    break
  fi
  sleep 0.3
done
wait "$QPID" 2>/dev/null || true
tr -d '\000\r' < "$LOG" > "$OUT/serial.txt"
grep -vE "^\[mk\]" "$OUT/serial.txt" | tail -30
if grep -q "INPUT_FB_DONE" "$OUT/serial.txt" && grep -q "final=count=1" "$OUT/serial.txt" && grep -q "INPUT_FB_PROBE_OK" "$OUT/serial.txt"; then
  echo "PHASE8_INPUT_FB_EASYOS_PASS"
else
  echo "PHASE8_INPUT_FB_EASYOS_FAIL"; exit 1
fi
