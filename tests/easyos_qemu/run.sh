#!/usr/bin/env bash
# tests/easyos_qemu/run.sh — easyos-in-QEMU verification (replaces base-linux
# darwinserver as the easyos validation path).
#
# Boots the real easyos microkernel under QEMU/KVM with imagefs_rs (serving a
# CUBEIMG1 rootfs image built from the host rootfs) + linuxserver (Linux ABI
# server), and runs a darwulator Mach-O test inside the easyos zone.
#
# Requirements (fetched/configured via environment):
#   EASYRT     easyrt crate dir (default /root/work/easy-os-easyrt)
#   EASY_KERNEL easy-os-kernel checkout (kernel.elf under build/)
#   CUBE_SRC   easy-os-cube checkout (imagefs_rs, tools/cubepack.py)
#   LSRV_SRC   unixulator checkout (linuxserver src/main.rs)
#   REALROOT   a Debian-like rootfs source (default /tmp/realroot); if missing,
#              / is used (host Ubuntu binaries are copied with dash+cat).
#   QEMU_ACCEL override accel (kvm|tcg), default kvm
#   QEMU_TIMEOUT seconds to wait for the guest (default 40)
#
# Usage: run.sh [macho] [libdirs]
#   macho    guest Mach-O test (default ../../foundation/app.swift.macho)
#   libdirs  DARWULATOR_LIBDIRS inside the guest
#            (default /dw/tests/swiftlibs:/dw/tests/foundation)
set -eu
export PATH="${HOME}/.cargo/bin:/root/.cargo/bin:$PATH"
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
MACHO="${1:-$HERE/../foundation/app.swift.macho}"
LIBDIRS="${2:-/dw/tests/swiftlibs:/dw/tests/foundation:/dw/tests/ui/libs:/dw/tests/metal/libs}"
EASYRT="${EASYRT:-/root/work/easy-os-easyrt}"
EASY_KERNEL="${EASY_KERNEL:-/root/work/easy-os-kernel}"
CUBE_SRC="${CUBE_SRC:-/root/work/easy-os-cube}"
LSRV_SRC="${LSRV_SRC:-/root/work/unixulator}"
REALROOT="${REALROOT:-/tmp/realroot}"
ACCEL="${QEMU_ACCEL:-kvm}"
CPU="${QEMU_CPU:-host}"
if [ "$ACCEL" != "kvm" ]; then CPU="${QEMU_CPU:-max}"; fi
KERNEL="$EASY_KERNEL/build/kernel.elf"
OUT="${CUBE_OUT:-/tmp/dw_easyos_qemu}"
TGT=x86_64-unknown-none
CFLAGS="-C panic=abort -C relocation-model=pic -C opt-level=2 -C debuginfo=0 -C link-arg=-nostdlib -C link-arg=-static -C link-arg=-no-pie -C link-arg=--image-base=0x8000000000 -C link-arg=--build-id=none"

( cd "$ROOT" && ( cd crates/rt && cargo build --release -q 2>/dev/null ) || true )
[ -f "$KERNEL" ] || { echo "missing kernel: $KERNEL"; exit 1; }
[ -f "$MACHO" ] || { echo "missing macho: $MACHO"; exit 1; }
rm -rf "$OUT"; mkdir -p "$OUT/rootfs" "$OUT/embed" "$OUT/w"

# ---- build guest rootfs ----
if [ -f "$REALROOT/usr/bin/dash" ]; then SRCROOT="$REALROOT"; else SRCROOT="/"; fi
python3 "$CUBE_SRC/tests/rootfs_min.py" "$SRCROOT" "$OUT/rootfs" bin/dash bin/cat >/dev/null
mkdir -p "$OUT/rootfs/dw/tests/foundation" "$OUT/rootfs/dw/tests/swiftlibs" "$OUT/rootfs/etc/cube"
cp "${DW_ROOT:-$ROOT}/crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt" "$OUT/rootfs/dw/"
cp "${DW_ROOT:-$ROOT}/tests/foundation/libFoundation.dylib" "${DW_ROOT:-$ROOT}/tests/foundation/libObjectiveC.dylib" "$OUT/rootfs/dw/tests/foundation/"
cp "${DW_ROOT:-$ROOT}"/tests/swiftlibs/*.dylib "$OUT/rootfs/dw/tests/swiftlibs/"
if [ -d "${DW_ROOT:-$ROOT}/tests/ui/libs" ]; then
  mkdir -p "$OUT/rootfs/dw/tests/ui/libs"
  cp "${DW_ROOT:-$ROOT}"/tests/ui/libs/*.dylib "$OUT/rootfs/dw/tests/ui/libs/"
fi
if [ -d "${DW_ROOT:-$ROOT}/tests/metal/libs" ]; then
  mkdir -p "$OUT/rootfs/dw/tests/metal/libs"
  cp "${DW_ROOT:-$ROOT}"/tests/metal/libs/*.dylib "$OUT/rootfs/dw/tests/metal/libs/"
fi
cp "$MACHO" "$OUT/rootfs/dw/tests/foundation/app.swift.macho"
printf '%s\0' "/dw/darwulator-rt" "/dw/tests/foundation/app.swift.macho" > "$OUT/rootfs/etc/cube/cmd"
printf 'DARWULATOR_LIBDIRS=%s\0TZ=UTC\0' "$LIBDIRS" > "$OUT/rootfs/etc/cube/env"
printf '/dw\0' > "$OUT/rootfs/etc/cube/workdir"
python3 "$CUBE_SRC/tools/cubepack.py" "$OUT/rootfs" "$OUT/rootfs.img" >/dev/null

# ---- build easyos userland pieces (x86_64-unknown-none) ----
( cd "$EASYRT" && RUSTFLAGS="$CFLAGS" cargo build --target $TGT --release --offline >/dev/null 2>&1 || true )
LIB="$EASYRT/target/$TGT/release/libeasyrt.rlib"
[ -f "$LIB" ] || LIB="$EASYRT/target/$TGT/debug/libeasyrt.rlib"
[ -f "$LIB" ] || { echo "easyrt build failed"; exit 1; }
rustc --edition 2021 --target $TGT $CFLAGS --extern easyrt="$LIB" -o "$OUT/imagefs" "$CUBE_SRC/imagefs_rs/src/main.rs" 2>&1 | grep -E "^error" -A6 | head -20 || true
[ -x "$OUT/imagefs" ] || { echo "imagefs build failed"; exit 1; }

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
( cd "$OUT/w" && LSRV_PROG=/bin/sh LSRV_ARGV=/dev/null LSRV_FILES="" LSRV_DIRS="" cargo build --release --offline 2>&1 | grep -E "^error" -A6 | head -20 || true )
LSO="$OUT/w/target/$TGT/release/linuxserver"
[ -x "$LSO" ] || { echo "linuxserver build failed"; exit 1; }

# ---- build launcher (embeds imagefs + linuxserver + rootfs image) ----
cat > "$OUT/launch.rs" <<'RS'
#![no_std]
#![no_main]
#![allow(unsafe_code)]
use easyrt as e;
include!("embed/IMAGEFS_ELF.rs");
include!("embed/LINUXSERVER_ELF.rs");
include!("embed/ROOTFS_IMG.rs");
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
    let lpid = match e::spawn_suspended_chunks(LINUXSERVER_ELF, 12) { Some(p) => p, None => e::exit(1) };
    let _ = e::cap_copy_named(fs_open, lpid as usize, e::CAP_SEND, b"fs-open-send");
    if let Some(sp) = e::build_startup_page(&[b"linuxserver"], &[], &[]) { let _ = e::map_into(lpid as usize, sp, e::STARTUP_VA); }
    let _ = e::start_task(lpid);
    let code = e::wait(lpid);
    e::exit(if code == 0 { 0 } else { 1 })
}
e::easy_entry!(main);
RS
for pair in "$OUT/imagefs IMAGEFS_ELF" "$LSO LINUXSERVER_ELF" "$OUT/rootfs.img ROOTFS_IMG"; do
  set -- $pair
  python3 - "$1" "$OUT/embed/$2.rs" "$2" <<'PY'
import sys; d=open(sys.argv[1],"rb").read()
open(sys.argv[2],"w").write("const %s: &[u8] = &[" % sys.argv[3] + ",".join(str(b) for b in d) + "];\n")
PY
done
rustc --edition 2021 --target $TGT $CFLAGS --extern easyrt="$LIB" -o "$OUT/launch" "$OUT/launch.rs" 2>&1 | grep -E "^error" -A6 | head -20 || true
[ -x "$OUT/launch" ] || { echo "launcher build failed"; exit 1; }

# ---- boot easyos in QEMU ----
LOG="$OUT/serial.log"
qemu-system-x86_64 -machine "microvm,accel=$ACCEL" -cpu "$CPU" -smp 1 -m 512M \
  -nographic -no-reboot -global virtio-mmio.force-legacy=false \
  -kernel "$KERNEL" -initrd "$OUT/launch" > "$LOG" 2>&1 &
QPID=$!
deadline=$(( $(date +%s) + ${QEMU_TIMEOUT:-600} ))
while kill -0 "$QPID" 2>/dev/null; do
  if grep -aq "all guests exited" "$LOG" 2>/dev/null || [ "$(date +%s)" -ge "$deadline" ]; then
    kill -TERM "$QPID" 2>/dev/null || true
    sleep 0.5
    kill -KILL "$QPID" 2>/dev/null || true
    break
  fi
  sleep 0.2
done
wait "$QPID" 2>/dev/null || true
tr -d '\000\r' < "$LOG" > "$OUT/serial.txt"
cat "$OUT/serial.txt"
if [ -n "${EXPECT:-}" ]; then
  if grep -qF "$EXPECT" "$OUT/serial.txt"; then echo "PHASE1_EASYOS_QEMU_PASS"; else echo "PHASE1_EASYOS_QEMU_FAIL"; exit 1; fi
elif grep -q "^app=42$" "$OUT/serial.txt" && grep -q "json=darw 7 3 2.5 nested=1" "$OUT/serial.txt"; then
  echo "PHASE1_EASYOS_QEMU_PASS"
else
  echo "PHASE1_EASYOS_QEMU_FAIL"; exit 1
fi
