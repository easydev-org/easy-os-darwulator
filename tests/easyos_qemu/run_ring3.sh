#!/usr/bin/env bash
# tests/easyos_qemu/run_ring3.sh — native easyos ring-3 darwinserver E2E.
#   * launcher packs a CUBEIMG1 image (rootfs with /etc/motd + a small static
#     Mach-O guest at /dw/tests/guest.macho), spawns imagefs and a native
#     ring-3 `darwinserver` task (`ring3_darwinserver.rs`).
#   * darwinserver opens a real FsSession against imagefs, stats/reads files
#     through it, parses the Mach-O and maps its segments into a fresh VSpace
#     built from Frame caps, creates a TCB in that VSpace with syscall
#     delegation, runs the guest, and answers its delegated syscalls from
#     ring 3 until it exits.
#   Passes on `PHASE12_RING3_DARWINSERVER_PASS`.
set -eu
export PATH="/root/work/rust/bin:/root/work/swift-toolchain/usr/bin:${HOME}/.cargo/bin:/root/.cargo/bin:$PATH"
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
EASYRT="${EASYRT:-/root/work/easy-os-easyrt}"
EASY_KERNEL="${EASY_KERNEL:-/root/work/easy-os-kernel}"
CUBE_SRC="${CUBE_SRC:-/root/work/easy-os-cube}"
ACCEL="${QEMU_ACCEL:-kvm}"
CPU="${QEMU_CPU:-host}"
if [ "$ACCEL" != "kvm" ]; then CPU="${QEMU_CPU:-max}"; fi
KERNEL="$EASY_KERNEL/build/kernel.elf"
OUT="${CUBE_OUT:-/tmp/dw_easyos_ring3}"
TGT=x86_64-unknown-none
CFLAGS="-C panic=abort -C relocation-model=pic -C opt-level=2 -C debuginfo=0 -C link-arg=-nostdlib -C link-arg=-static -C link-arg=-no-pie -C link-arg=--image-base=0x8000000000 -C link-arg=--build-id=none"

cd "$ROOT"
[ -f "$KERNEL" ] || { echo "missing kernel: $KERNEL"; exit 1; }
[ -f tests/easyos_qemu/ring3_darwinserver.rs ] || { echo "missing ring3_darwinserver.rs"; exit 1; }

rm -rf "$OUT"; mkdir -p "$OUT/rootfs/etc" "$OUT/rootfs/dw/tests" "$OUT/embed"

# ---- build the ring-3 darwinserver and a tiny static Mach-O guest ----
( cd "$EASYRT" && RUSTFLAGS="$CFLAGS" cargo build --target $TGT --release --offline >/dev/null 2>&1 || true )
LIB="$EASYRT/target/$TGT/release/libeasyrt.rlib"
[ -f "$LIB" ] || { echo "easyrt build failed"; exit 1; }
rustc --edition 2021 --target $TGT $CFLAGS --extern easyrt="$LIB" -o "$OUT/ring3ds" tests/easyos_qemu/ring3_darwinserver.rs 2>&1 | grep -E "^error" -A6 | head -20 || true
[ -x "$OUT/ring3ds" ] || { echo "ring3 darwinserver build failed"; exit 1; }

cat > "$OUT/guest.c" <<'EOF'
static long sys_write(long fd, const void *buf, long len) {
    long r;
    __asm__ volatile("syscall" : "=a"(r) : "a"(0x2000004), "D"(fd), "S"(buf), "d"(len) : "rcx", "r11", "memory");
    return r;
}
static long sys_exit(long code) {
    long r;
    __asm__ volatile("syscall" : "=a"(r) : "a"(0x2000001), "D"(code) : "rcx", "r11", "memory");
    return r;
}
static const char msg[] = "hello from ring3 guest\n";
void _start(void) __asm__("__start");
void _start(void) {
    sys_write(1, msg, sizeof(msg) - 1);
    sys_exit(7);
    for (;;) {}
}
EOF
/usr/bin/clang -target x86_64-apple-macosx26.0 -O1 -nostdlib -fno-stack-protector -c "$OUT/guest.c" -o "$OUT/guest.o"
/usr/bin/ld64.lld -arch x86_64 -platform_version macos 26.0 26.0 -e __start -o "$OUT/guest.macho" "$OUT/guest.o" 2>&1 | head -3
[ -f "$OUT/guest.macho" ] || { echo "guest macho build failed"; exit 1; }

# ---- CUBEIMG1 rootfs: /etc/motd + the guest Mach-O ----
python3 - "$OUT/rootfs.img" "$OUT/guest.macho" <<'PY'
import struct, sys
out, guest = sys.argv[1], sys.argv[2]
entries = [
    ('/', 1, 0o40755, None),
    ('/etc', 1, 0o40755, None),
    ('/etc/motd', 0, 0o100644, b'hello from ring3 imagefs'),
    ('/dw', 1, 0o40755, None),
    ('/dw/tests', 1, 0o40755, None),
    ('/dw/tests/guest.macho', 0, 0o100755, open(guest, 'rb').read()),
]
n = len(entries)
tbl_off = 32
blob_off = tbl_off + n * 24
blob = bytearray()
meta = []
for path, kind, mode, data in entries:
    pb = path.encode()
    po = blob_off + len(blob)
    blob += pb
    if data is None:
        data_off, size = 0, 0
    else:
        while (blob_off + len(blob)) % 8: blob += b'\0'
        data_off = blob_off + len(blob)
        size = len(data)
        blob += data
    meta.append((po, len(pb), kind, mode, size, data_off))
hdr = (b'CUBEIMG1' + struct.pack('<III', n, tbl_off, blob_off)).ljust(32, b'\0')
table = b''.join(struct.pack('<IIB3xIII', *m) for m in meta)
open(out, 'wb').write(hdr + table + bytes(blob))
PY

# ---- imagefs (no_std) + launcher ----
rustc --edition 2021 --target $TGT $CFLAGS --extern easyrt="$LIB" -o "$OUT/imagefs" "$CUBE_SRC/imagefs_rs/src/main.rs" 2>&1 | grep -E "^error" -A6 | head -20 || true
[ -x "$OUT/imagefs" ] || { echo "imagefs build failed"; exit 1; }
cp "$OUT/imagefs" "$OUT/embed/imagefs"
cp "$OUT/ring3ds" "$OUT/embed/ring3ds"
cp "$OUT/rootfs.img" "$OUT/embed/rootfs.img"
cp tests/easyos_qemu/ring3_launch.rs "$OUT/launch.rs"
rustc --edition 2021 --target $TGT $CFLAGS --extern easyrt="$LIB" -o "$OUT/launch" "$OUT/launch.rs" 2>&1 | grep -E "^error" -A6 | head -20 || true
[ -x "$OUT/launch" ] || { echo "launcher build failed"; exit 1; }

LOG="$OUT/serial.log"
qemu-system-x86_64 -machine "microvm,accel=$ACCEL" -cpu "$CPU" -smp 1 -m 512M \
  -nographic -no-reboot -global virtio-mmio.force-legacy=false \
  -kernel "$KERNEL" -initrd "$OUT/launch" > "$LOG" 2>&1 &
QPID=$!
deadline=$(( $(date +%s) + ${QEMU_TIMEOUT:-180} ))
while kill -0 "$QPID" 2>/dev/null; do
  if grep -aq "PHASE12_RING3_DARWINSERVER_\|all guests exited" "$LOG" 2>/dev/null || [ "$(date +%s)" -ge "$deadline" ]; then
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
if grep -q "PHASE12_RING3_DARWINSERVER_PASS" "$OUT/serial.txt"; then
  echo "PHASE12_RING3_DARWINSERVER_EASYOS_PASS"
else
  echo "PHASE12_RING3_DARWINSERVER_EASYOS_FAIL"; exit 1
fi
