#!/usr/bin/env bash
# tests/easyos_qemu/run_sel4_abi.sh — easyos sel4-align ABI smoke E2E.
#
# Proves the easy-os-darwulator#1 migration onto the seL4-aligned kernel:
#   * kernel.elf is built from easy-os-kernel branch sel4-align (seL4 ABI);
#   * easyrt is the shared crate from easy-os-kernel/easyrt (NOT the deleted
#     easy-os-easyrt repo);
#   * a freestanding root task (`tests/easyos_qemu/sel4_smoke.rs`) uses only
#     seL4 invocations (Untyped_Retype, X86_Page_Map, Page_Ident/identify,
#     DebugPutChar/DebugHalt) and is loaded by the kernel as the PVH module.
set -eu
export PATH="/root/work/rust/bin:/root/work/swift-toolchain/usr/bin:${HOME}/.cargo/bin:/root/.cargo/bin:$PATH"
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
EASY_KERNEL="${EASY_KERNEL:-/root/work/easy-os-kernel}"
ACCEL="${QEMU_ACCEL:-kvm}"
CPU="${QEMU_CPU:-host}"
if [ "$ACCEL" != "kvm" ]; then CPU="${QEMU_CPU:-max}"; fi
OUT="${DW_SEL4_ABI_OUT:-/tmp/dw_easyos_sel4_abi}"
TGT=x86_64-unknown-none
CFLAGS="-C panic=abort -C relocation-model=pic -C opt-level=2 -C debuginfo=0 -C link-arg=-nostdlib -C link-arg=-static -C link-arg=-no-pie -C link-arg=--image-base=0x8000000000 -C link-arg=--build-id=none"

cd "$ROOT"
rm -rf "$OUT"; mkdir -p "$OUT"

echo "[sel4_abi] building easyrt + easy-abi from $EASY_KERNEL/easyrt"
ABILIB="$OUT/libeasy_abi.rlib"
LIB="$OUT/libeasyrt.rlib"
rustc --edition 2021 --target $TGT --crate-type rlib --crate-name easy_abi \
  -C panic=abort -O --cfg 'feature="panic-handler"' \
  "$EASY_KERNEL/abi/src/lib.rs" -o "$ABILIB"
rustc --edition 2021 --target $TGT --crate-type rlib --crate-name easyrt \
  -C panic=abort -O --cfg 'feature="panic-handler"' \
  --extern easy_abi="$ABILIB" "$EASY_KERNEL/easyrt/src/lib.rs" -o "$LIB"

echo "[sel4_abi] building sel4_smoke root task"
rustc --edition 2021 --target $TGT $CFLAGS -L dependency="$OUT" \
  --extern easyrt="$LIB" --extern easy_abi="$ABILIB" \
  -o "$OUT/sel4_smoke" tests/easyos_qemu/sel4_smoke.rs

echo "[sel4_abi] building kernel from $EASY_KERNEL"
( cd "$EASY_KERNEL" && bash build.sh >/dev/null )
KERNEL="$EASY_KERNEL/build/kernel.elf"
[ -f "$KERNEL" ] || { echo "missing kernel: $KERNEL"; exit 1; }

LOG="$OUT/serial.log"
timeout "${QEMU_TIMEOUT:-60}" qemu-system-x86_64 -machine "microvm,accel=$ACCEL" -cpu "$CPU" -smp 1 -m 256M \
  -nographic -no-reboot -kernel "$KERNEL" -initrd "$OUT/sel4_smoke" > "$LOG" 2>&1 || true
tr -d '\000\r' < "$LOG" > "$OUT/serial.txt"
cat "$OUT/serial.txt"

if grep -q "seL4 root task boot" "$OUT/serial.txt" \
   && grep -q "\[sel4_smoke\] OK" "$OUT/serial.txt" \
   && grep -q "\[tag\] a00100" "$OUT/serial.txt"; then
  echo "PHASE30_SEL4_ABI_EASYOS_PASS"
else
  echo "PHASE30_SEL4_ABI_EASYOS_FAIL"
  exit 1
fi
