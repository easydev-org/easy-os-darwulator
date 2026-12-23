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
struct stat { char _pad[144]; };

static long sys6(long nr, long a0, long a1, long a2, long a3, long a4, long a5) {
    long r;
    register long r10 __asm__("r10") = a3;
    register long r8 __asm__("r8") = a4;
    register long r9 __asm__("r9") = a5;
    __asm__ volatile("syscall" : "=a"(r) : "a"(nr), "D"(a0), "S"(a1), "d"(a2), "r"(r10), "r"(r8), "r"(r9) : "rcx", "r11", "memory");
    return r;
}
static long sys_write(long fd, const void *buf, long len) { return sys6(0x2000004, fd, (long)buf, len, 0, 0, 0); }
static long sys_exit(long code) { return sys6(0x2000001, code, 0, 0, 0, 0, 0); }
static long sys_open(const char *p, long fl, long m) { return sys6(0x2000005, (long)p, fl, m, 0, 0, 0); }
static long sys_read(long fd, void *b, long n) { return sys6(0x2000003, fd, (long)b, n, 0, 0, 0); }
static long sys_close(long fd) { return sys6(0x2000006, fd, 0, 0, 0, 0, 0); }
static long sys_stat(const char *p, void *b) { return sys6(0x2000152, (long)p, (long)b, 0, 0, 0, 0); } /* stat64 = 338 */
static long sys_mmap(long a, long l, long p, long fl, long fd, long o) { return sys6(0x20000c5, a, l, p, fl, fd, o); } /* 197 */
static long sys_lseek(long fd, long o, long w) { return sys6(0x20000c7, fd, o, w, 0, 0, 0); } /* 199 */
static long sys_getpid(void) { return sys6(0x2000014, 0, 0, 0, 0, 0, 0); } /* 20 */
static long sys_mprotect(long a, long l, long p) { return sys6(0x200004a, a, l, p, 0, 0, 0); } /* 74 */
static long sys_munmap(long a, long l) { return sys6(0x2000049, a, l, 0, 0, 0, 0); } /* 73 */
static long sys_mach(long trap, long a0, long a1, long a2, long a3, long a4) { return sys6(0x1000000 + trap, a0, a1, a2, a3, a4, 0); }
static long sys_thread_create(long fn, long stack, long arg) { return sys6(0x2000168, fn, stack, arg, 0, 0, 0); } /* 360 */

static const char msg[] = "hello from ring3 guest\n";
static const char path[] = "/etc/motd";
static const char path2[] = "/dw/tests/guest.macho";

static void put(const char *s) { long n = 0; while (s[n]) n++; sys_write(1, s, n); }
static void putn(long v) {
    char b[24]; int n = 0; int neg = 0;
    if (v < 0) { neg = 1; v = -v; }
    if (v == 0) b[n++] = '0';
    while (v > 0) { b[n++] = '0' + (v % 10); v /= 10; }
    if (neg) b[n++] = '-';
    char o[24]; int k = 0;
    while (n > 0) o[k++] = b[--n];
    sys_write(1, o, k);
}

static volatile long thread_ran = 0;
static void thread_fn(long arg) {
    thread_ran = arg + 1;
    sys6(0x2000169, 0, 0, 0, 0, 0, 0); /* bsdthread_terminate */
    for (;;) {}
}

void _start(void) __asm__("__start");
void _start(void) {
    sys_write(1, msg, sizeof(msg) - 1);
    put("guest pid="); putn(sys_getpid()); put("\n");

    /* open + read + lseek + close via ring-3 Darwin syscall layer */
    long fd = sys_open(path, 0, 0);
    put("guest open="); putn(fd); put("\n");
    if (fd >= 0) {
        char buf[64];
        long n = sys_read(fd, buf, 63);
        put("guest read="); putn(n); put(" data="); sys_write(1, buf, n > 0 ? n : 0); put("\n");
        long sk = sys_lseek(fd, 0, 0);
        put("guest lseek="); putn(sk); put("\n");
        sys_close(fd);
    }
    long mfd = sys_open(path2, 0, 0);
    put("guest open_macho="); putn(mfd >= 0 ? 1 : 0); put("\n");
    if (mfd >= 0) sys_close(mfd);

    /* stat64 */
    struct stat st;
    long sr = sys_stat(path, &st);
    unsigned int mode = *(unsigned short *)((char *)&st + 4);
    long long size = *(long long *)((char *)&st + 96);
    put("guest stat="); putn(sr); put(" mode="); putn(mode); put(" size="); putn((long)size); put("\n");

    /* mmap + mprotect + munmap */
    long mem = sys_mmap(0, 8192, 3, 0x1002, -1, 0);
    put("guest mmap_ok="); putn(mem > 0 ? 1 : 0); put("\n");
    if (mem > 0) {
        volatile char *p = (volatile char *)mem;
        p[0] = 42; p[4096] = 43;
        long pr = sys_mprotect(mem, 8192, 1);
        put("guest mprotect="); putn(pr); put(" rw="); putn(p[0] + p[4096]); put("\n");
        long ur = sys_munmap(mem, 8192);
        put("guest munmap="); putn(ur); put("\n");
    }

    /* Mach traps */
    long self = sys_mach(28, 0, 0, 0, 0, 0);
    long th = sys_mach(29, 0, 0, 0, 0, 0);
    long rp = sys_mach(26, 0, 0, 0, 0, 0);
    long at = sys_mach(3, 0, 0, 0, 0, 0);
    put("guest mach_self="); putn(self); put(" thread="); putn(th > 0 ? 1 : 0);
    put(" reply_port="); putn(rp); put(" abs="); putn(at >= 0 ? 1 : 0); put("\n");

    /* bsdthread_create: second thread shares the VSpace and runs ring 3 */
    static char stack[8192] __attribute__((aligned(16)));
    long tr = sys_thread_create((long)thread_fn, (long)(stack + sizeof(stack)), 41);
    put("guest thread_create="); putn(tr);
    for (int i = 0; i < 200000 && thread_ran == 0; i++) { }
    put(" thread_ran="); putn(thread_ran); put("\n");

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
