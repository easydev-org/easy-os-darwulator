#!/usr/bin/env bash
# run_qemu_darwin.sh — easyos-in-QEMU gate for the ring-3 darwinserver
# (no_std x86_64-unknown-none, seL4 ABI via easyrt/easy-svc), laid out like
# unixulator/linuxserver (root Cargo.toml = darwinserver + crates/*).
#
# No Linux-host runner is used: it
#   1. builds the root workspace (darwinserver + crates/{abi-layout,hostsys,
#      dw-unix,darwin-lator}) for x86_64-unknown-none with the easyos Rust
#      toolchain (bare-metal core/alloc),
#   2. assembles a boot disk with coreland `init` + the server ELFs using
#      `easy-manifests` from tests/easyos_qemu/qemu_darwin.ncl (EASYSVM2),
#   3. boots easy-os-kernel/build/kernel.elf under QEMU/KVM (microvm),
#   4. checks the serial log for DARWINSERVER_EASYOS_OK + DARWIN_LATOR_OK.
#
# Env:
#   EASY_KERNEL       easy-os-kernel checkout (kernel.elf under build/)
#   EASY_CORELAND     easy-os-coreland checkout (release ELFs + easy-manifests)
#   EASY_RUST_BIN     rustc/cargo bin dir (default: the toolchain bundled with
#                     the kernel checkout that has x86_64-unknown-none)
#   QEMU_ACCEL        kvm|tcg (default kvm), QEMU_TIMEOUT (default 25)
#   QEMU_OUT          output dir (default $HOME/tmp/dw_qemu_darwin)
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
KERNEL_REPO="${EASY_KERNEL:-/home/easy-os-kernel/easy-os-kernel}"
CORELAND="${EASY_CORELAND:-/home/easy-os-kernel/easy-os-coreland}"
TGT=x86_64-unknown-none
OUT="${QEMU_OUT:-$HOME/tmp/dw_qemu_darwin}"
RUST_BIN="${EASY_RUST_BIN:-/home/easy-os-kernel/.rustup/toolchains/stable-x86_64-unknown-linux-gnu/bin}"
ACCEL="${QEMU_ACCEL:-kvm}"
CPU="${QEMU_CPU:-host}"; [ "$ACCEL" = "kvm" ] || CPU="${QEMU_CPU:-max}"

KERNEL="$KERNEL_REPO/build/kernel.elf"
[ -f "$KERNEL" ] || { echo "missing kernel: $KERNEL (build it with $KERNEL_REPO/build.sh)"; exit 1; }
CORE_REL="$CORELAND/target/$TGT/release"
[ -x "$CORE_REL/init" ] || { echo "missing coreland init: $CORE_REL/init"; exit 1; }
EM="$CORELAND/easy-manifests/target/x86_64-unknown-linux-gnu/debug/easy-manifests"
[ -x "$EM" ] || { echo "missing easy-manifests: $EM"; exit 1; }

rm -rf "$OUT"; mkdir -p "$OUT/elfs"
echo "[qemu] building darwinserver + lator (no_std, $TGT)"
( cd "$ROOT" && \
  PATH="$RUST_BIN:$PATH" cargo build --release --offline >/dev/null 2>"$OUT/build.err" ) || {
  echo "[qemu] darwinserver build failed"; tail -20 "$OUT/build.err"; exit 1; }
DS="$ROOT/target/$TGT/release/darwinserver"
LT="$ROOT/target/$TGT/release/darwinserver-selftest"
[ -x "$DS" ] || { echo "missing $DS"; exit 1; }
[ -x "$LT" ] || { echo "missing $LT"; exit 1; }
cp "$DS" "$OUT/elfs/darwinserver"
cp "$LT" "$OUT/elfs/darwinserver-selftest"
cp "$CORE_REL/init" "$OUT/elfs/init"
echo "[qemu] darwinserver: $(stat -c%s "$DS") bytes; selftest: $(stat -c%s "$LT") bytes"

echo "[qemu] generating EASYSVM2 manifest + disk"
"$EM" "$OUT/manifest.bin" --nickel "$HERE/qemu_darwin.ncl" --check "$OUT/elfs" 2>&1 | sed 's/^/[qemu] /'
"$EM" "$OUT/manifest.bin" --nickel "$HERE/qemu_darwin.ncl" \
  --disk "$OUT/disk.img" --disk-blocks 8192 "$OUT/elfs" 2>&1 | sed 's/^/[qemu] /'
cp "$KERNEL" "$OUT/kernel.elf"

echo "[qemu] booting easyos (timeout ${QEMU_TIMEOUT:-25}s)"
timeout "${QEMU_TIMEOUT:-25}" qemu-system-x86_64 \
  -machine microvm,pcie=on,accel="$ACCEL" -cpu "$CPU" -smp 1 -m 512M -nographic -no-reboot \
  -global virtio-mmio.force-legacy=false \
  -drive id=hd0,file="$OUT/disk.img",if=none,format=raw -device virtio-blk-device,drive=hd0 \
  -initrd "$OUT/elfs/init" -kernel "$OUT/kernel.elf" > "$OUT/serial.log" 2>&1 || true

tr -d '\000' < "$OUT/serial.log" | grep -aE "darwinserver|DARWIN|\[init\]" | sed 's/^/[serial] /' || true
if grep -aq "DARWINSERVER_EASYOS_OK" "$OUT/serial.log" \
   && grep -aq "DARWIN_LATOR_OK" "$OUT/serial.log" \
   && ! grep -aq "DARWINSERVER_EASYOS_FAIL" "$OUT/serial.log" \
   && ! grep -aq "DARWIN_LATOR_FAIL" "$OUT/serial.log"; then
  echo "PHASE_QEMU_DARWINSERVER_PASS"; exit 0
fi
echo "PHASE_QEMU_DARWINSERVER_FAIL"; exit 1
