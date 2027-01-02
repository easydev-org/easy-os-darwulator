#!/usr/bin/env bash
# run_qemu_darwin.sh — easyos-in-QEMU gate for the ring-3 darwinserver
# (no_std x86_64-unknown-none, seL4 ABI via easyrt/easy-svc), laid out like
# unixulator/linuxserver (root Cargo.toml = darwinserver + crates/*).
#
# No Linux-host runner is used: it
#   1. builds the root workspace (darwinserver + crates/{abi-layout,hostsys};
#      ux-unix is reused from unixulator; loader/dyld no_std) for
#      x86_64-unknown-none with the easyos Rust toolchain,
#   2. packs a CUBEIMG1 rootfs containing a real guest Mach-O (/dw/guest.macho)
#      and generates an EASYSVM2 manifest/disk with platformd + stored +
#      imagefsd + darwinserver (easy-manifests),
#   3. boots easy-os-kernel/build/kernel.elf under QEMU/KVM (microvm),
#   4. checks the serial log: darwinserver reads the Mach-O through the real
#      FsSession (imagefsd), parses it with darwulator-loader, maps it through
#      EasyrtVmm (seL4 Frames + Page_Map), and the selftest passes.
#
# Env:
#   EASY_KERNEL       easy-os-kernel checkout (kernel.elf under build/)
#   EASY_CORELAND     easy-os-coreland checkout (release ELFs + easy-manifests)
#   EASY_RUST_BIN     rustc/cargo bin dir (default: the toolchain bundled with
#                     the kernel checkout that has x86_64-unknown-none)
#   QEMU_ACCEL        kvm|tcg (default kvm), QEMU_TIMEOUT (default 30)
#   QEMU_OUT          output dir (default $HOME/tmp/dw_qemu_darwin)
#   DW_GUEST_MACHO    guest Mach-O to place at /dw/guest.macho
#                     (default tests/foundation/app.swift.macho if present,
#                      else a tiny static Mach-O generated here)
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

KERNEL="${EASY_KERNEL:-$KERNEL_REPO}/build/kernel.elf"
[ -f "$KERNEL" ] || { echo "missing kernel: $KERNEL (build it with $KERNEL_REPO/build.sh)"; exit 1; }
# The shared kernel checkout may temporarily carry an in-progress kernel build
# (issues #46 high-half work) that does not boot with the current coreland
# init/rootfs (serial stops at "Booting from ROM.." / kernel #PF).  When the
# caller did not pin EASY_KERNEL, prefer a locally built clean kernel HEAD.
if [ -z "${EASY_KERNEL:-}" ]; then
  for alt in "$HOME/work/easy-os-kernel-clean/build/kernel.elf" "$ROOT/tests/easyos_qemu/kernel.elf"; do
    if [ -f "$alt" ]; then
      echo "[qemu] using clean kernel build $alt (shared checkout may be mid-edit)"
      KERNEL="$alt"
      break
    fi
  done
fi
CORE_REL="$CORELAND/target/$TGT/release"
for b in init platformd stored imagefsd memd; do
  [ -x "$CORE_REL/$b" ] || { echo "missing coreland $b: $CORE_REL/$b"; exit 1; }
done
EM="$CORELAND/easy-manifests/target/x86_64-unknown-linux-gnu/debug/easy-manifests"
[ -x "$EM" ] || { echo "missing easy-manifests: $EM"; exit 1; }

rm -rf "$OUT"; mkdir -p "$OUT/elfs" "$OUT/rootfs/dw"
echo "[qemu] building darwinserver (no_std, $TGT; ux-unix shared from unixulator)"
( cd "$ROOT" && \
  PATH="$RUST_BIN:$PATH" cargo build --release --offline >/dev/null 2>"$OUT/build.err" ) || {
  echo "[qemu] darwinserver build failed"; tail -20 "$OUT/build.err"; exit 1; }
DS="$ROOT/target/$TGT/release/darwinserver"
[ -x "$DS" ] || { echo "missing $DS"; exit 1; }
cp "$DS" "$OUT/elfs/darwinserver"
for b in init platformd stored imagefsd memd; do cp "$CORE_REL/$b" "$OUT/elfs/$b"; done
echo "[qemu] darwinserver: $(stat -c%s "$DS") bytes"

# ---- guest Mach-O for /dw/guest.macho ----
GUEST="${DW_GUEST_MACHO:-$ROOT/tests/easyos_qemu/bsd_syscall_probe.macho}"
[ -f "$GUEST" ] || GUEST="$ROOT/tests/modern/xpc/sock_client.macho"
if [ ! -f "$GUEST" ]; then
  GUEST="$OUT/guest.macho"
  python3 - "$GUEST" <<'PYEOF'
import struct, sys
# minimal 64-bit Mach-O header (MH_EXECUTE, x86_64, no load commands)
hdr = struct.pack("<IIIIIIII", 0xfeedfacf, 0x01000007, 3, 2, 0, 0, 0, 0)
open(sys.argv[1], "wb").write(hdr + b"\0" * (4096 - len(hdr)))
PYEOF
fi
cp "$GUEST" "$OUT/rootfs/dw/guest.macho"
echo "[qemu] guest macho: $(stat -c%s "$OUT/rootfs/dw/guest.macho") bytes ($(basename "$GUEST"))"

# ---- optional Swift runtime + print.swift.macho at /swift (in-process path) ----
# With DW_EASYOS_SWIFT=1 the rootfs also carries the Swift runtime dylibs and
# tests/hello/print.swift.macho; darwinserver then loads them in-process
# (SELF_VSPACE) against its no_std hostlibc/objc and prints "hello swift stdlib".
SWIFT_FILES=()
SWIFT_PROBE="print.swift.macho"
if [ "${DW_EASYOS_SWIFT:-0}" = "1" ]; then
  SW="$ROOT/tests/swiftlibs"
  for f in libswiftCore.dylib libswiftSwiftOnoneSupport.dylib libswift_Builtin_float.dylib libc++.1.dylib libc++abi.dylib libswiftDarwin.dylib; do
    [ -f "$SW/$f" ] || { echo "[qemu] missing swift dylib $SW/$f"; exit 1; }
    cp "$SW/$f" "$OUT/rootfs/swift_$f"
    SWIFT_FILES+=("$OUT/rootfs/swift_$f")
  done
  if [ "${DW_EASYOS_FOUNDATION:-0}" = "1" ]; then
    for f in libFoundation.dylib libCombine.dylib libDispatch.dylib libswift_Concurrency.dylib libswift_StringProcessing.dylib libswift_RegexParser.dylib libCoreFoundation.dylib; do
      [ -f "$SW/$f" ] || { echo "[qemu] missing $SW/$f"; exit 1; }
      cp "$SW/$f" "$OUT/rootfs/swift_$f"
      SWIFT_FILES+=("$OUT/rootfs/swift_$f")
    done
    cp "$ROOT/tests/foundation/libObjectiveC.dylib" "$OUT/rootfs/swift_libObjectiveC.dylib"
    SWIFT_FILES+=("$OUT/rootfs/swift_libObjectiveC.dylib")
    if [ "${DW_EASYOS_FOUNDATION_UI:-0}" = "1" ]; then
      for f in libAppKit.dylib libCoreGraphics.dylib libQuartzCore.dylib libMetal.dylib libCoreText.dylib libSwiftUI.dylib libObservation.dylib libOSLog.dylib libUniformTypeIdentifiers.dylib libUserNotifications.dylib libApplicationServices.dylib libCarbon.dylib libCloudKit.dylib libDeveloperToolsSupport.dylib libOpenGL.dylib; do
        [ -f "$ROOT/tests/ui/libs/$f" ] || { echo "[qemu] missing ui lib $f"; exit 1; }
        cp "$ROOT/tests/ui/libs/$f" "$OUT/rootfs/swift_$f"
        SWIFT_FILES+=("$OUT/rootfs/swift_$f")
      done
      # extra dylibs requested by modern-stream probes (looked up in
      # tests/tier2, tests/ui/libs and tests/foundation)
      for f in ${DW_EASYOS_EXTRA_LIBS:-}; do
        src=""
        for dir in "$ROOT/tests/tier2" "$ROOT/tests/ui/libs" "$ROOT/tests/foundation"; do
          [ -f "$dir/$f" ] && { src="$dir/$f"; break; }
        done
        [ -n "$src" ] || { echo "[qemu] missing extra lib $f"; exit 1; }
        cp "$src" "$OUT/rootfs/swift_$f"
        SWIFT_FILES+=("$OUT/rootfs/swift_$f")
      done
    fi
    if [ "${DW_EASYOS_FOUNDATION_APP:-0}" = "1" ]; then
      PROBE="${DW_EASYOS_PROBE:-$ROOT/tests/foundation/app.swift.macho}"
    else
      PROBE="${DW_EASYOS_PROBE:-$ROOT/tests/foundation/headers/app.swift.macho}"
    fi
    cp "$PROBE" "$OUT/rootfs/print.swift.macho"
    SWIFT_FILES+=("$OUT/rootfs/print.swift.macho")
  else
    cp "$ROOT/tests/hello/print.swift.macho" "$OUT/rootfs/print.swift.macho"
    SWIFT_FILES+=("$OUT/rootfs/print.swift.macho")
  fi
fi

# ---- CUBEIMG1 rootfs blob (disk content-store object for imagefsd) ----
python3 - "$OUT/rootfs.img" "$OUT/rootfs/dw/guest.macho" "${SWIFT_FILES[@]}" <<'PYEOF'
import struct, sys, os
data = open(sys.argv[2], "rb").read()
ents = [(b"/", 1, 0o040755, b""), (b"/dw", 1, 0o040755, b""), (b"/dw/guest.macho", 0, 0o100644, data),
        (b"/etc", 1, 0o040755, b""), (b"/etc/motd", 0, 0o100644, b"hello from easyos FsSession\n")]
swift = sys.argv[3:]
if swift:
    ents.append((b"/swift", 1, 0o040755, b""))
    for f in swift:
        base = os.path.basename(f)
        if base.startswith("swift_"): base = base[len("swift_"):]
        ents.append((b"/swift/" + base.encode(), 0, 0o100755, open(f, "rb").read()))
n = len(ents); table_off = 32
path_off = (table_off + n * 24 + 7) & ~7
paths_blob = bytearray(); poffs = []
for (p, k, m, d) in ents:
    poffs.append((path_off + len(paths_blob), len(p))); paths_blob += p
data_off = (path_off + len(paths_blob) + 7) & ~7
blob = bytearray(); doffs = []
for (p, k, m, d) in ents:
    doffs.append(data_off + len(blob)); blob += d
img = bytearray(struct.pack("<8sIIIIQ", b"CUBEIMG1", n, table_off, data_off, 0, 0))
for i, (p, k, m, d) in enumerate(ents):
    img += struct.pack("<IIBBBBIII", poffs[i][0], poffs[i][1], k, 0, 0, 0, m, len(d), doffs[i])
img += b"\0" * (path_off - len(img)); img += paths_blob
img += b"\0" * (data_off - len(img)); img += blob
open(sys.argv[1], "wb").write(img)
PYEOF
echo "[qemu] rootfs: $(stat -c%s "$OUT/rootfs.img") bytes"

DISK_BLOCKS=65536; [ "${DW_EASYOS_SWIFT:-0}" = "1" ] && DISK_BLOCKS=131072
# unixulator-style manifest: memd pool_bits=29 needs >= 2 GiB of guest RAM;
# Swift/Foundation/UI dylibs want 3 GiB.
export QEMU_MEM="${QEMU_MEM:-2G}"
[ "${DW_EASYOS_SWIFT:-0}" = "1" ] && export QEMU_MEM="${QEMU_MEM:-3G}"
echo "[qemu] generating EASYSVM2 manifest + disk"
"$EM" "$OUT/manifest.bin" --nickel "$HERE/qemu_darwin.ncl" --check "$OUT/elfs" 2>&1 | sed 's/^/[qemu] /'
"$EM" "$OUT/manifest.bin" --nickel "$HERE/qemu_darwin.ncl" \
  --disk "$OUT/disk.img" --disk-blocks "${DISK_BLOCKS:-65536}" \
  --rootfs "$OUT/rootfs.img" --rootfs-service imagefsd "$OUT/elfs" 2>&1 | sed 's/^/[qemu] /'
cp "$KERNEL" "$OUT/kernel.elf"

echo "[qemu] booting easyos (timeout ${QEMU_TIMEOUT:-30}s)"
timeout "${QEMU_TIMEOUT:-30}" qemu-system-x86_64 \
  -machine microvm,pcie=on,accel="$ACCEL" -cpu "$CPU" -smp 1 -m "${QEMU_MEM:-1G}" -nographic -no-reboot \
  -global virtio-mmio.force-legacy=false \
  -drive id=hd0,file="$OUT/disk.img",if=none,format=raw -device virtio-blk-device,drive=hd0 \
  -initrd "$OUT/elfs/init" -kernel "$OUT/kernel.elf" > "$OUT/serial.log" 2>&1 &
QPID=$!
# Wait for the run to finish (the server prints its selftest ok line) instead of
# burning the whole timeout in QEMU.
DONE_RE="${QEMU_DONE_RE:-swift selftest ok|BSD_SYSCALL_PROBE_DONE}"
for _ in $(seq 1 $(( ${QEMU_TIMEOUT:-30} * 10 ))); do
  if ! kill -0 "$QPID" 2>/dev/null; then break; fi
  if grep -aqE "$DONE_RE" "$OUT/serial.log" 2>/dev/null; then
    sleep 1
    kill "$QPID" 2>/dev/null || true
    break
  fi
  sleep 0.1
done
wait "$QPID" 2>/dev/null || true

tr -d '\000' < "$OUT/serial.log" | grep -aE "darwinserver|DARWIN|macho|sel4|\[init\]|\[imagefsd\]" | sed 's/^/[serial] /' || true
if [ "${DW_EASYOS_SWIFT:-0}" = "1" ]; then
  tr -d '\000' < "$OUT/serial.log" | grep -aE "swift|darwin-lator|hello|hdr|DARWIN" | sed 's/^/[serial] /' || true
  if [ "${DW_EASYOS_FOUNDATION:-0}" = "1" ] && [ "${DW_EASYOS_FOUNDATION_APP:-0}" = "1" ]; then
    tr -d '\000' < "$OUT/serial.log" | sed -n '/^app=42$/,/^class=NSJSONSerialization$/p' > "$OUT/app_probe.out" || true
    if grep -aq "DARWINSERVER_EASYOS_OK" "$OUT/serial.log" \
       && grep -aq "DARWIN_LATOR_OK" "$OUT/serial.log" \
       && grep -aq "swift selftest ok" "$OUT/serial.log" \
       && grep -aq "^app=42$" "$OUT/app_probe.out" \
       && grep -aq "^fs=1 1 file io works 13 1 second hello.txt dir=1 exists=1$" "$OUT/app_probe.out" \
       && grep -aq "^json=darw 7 3 2.5 nested=1$" "$OUT/app_probe.out" \
       && grep -aq "^ud=1 1 alice 42$" "$OUT/app_probe.out" \
       && grep -aq "^loop=true timer=1 tick=true$" "$OUT/app_probe.out" \
       && grep -aq "^bundle=/ true$" "$OUT/app_probe.out" \
       && grep -aq "^nf=1234 77$" "$OUT/app_probe.out" \
       && grep -aq "^class=NSJSONSerialization$" "$OUT/app_probe.out" \
       && [ "$(wc -l < "$OUT/app_probe.out")" -ge 38 ] \
       && ! grep -aq "DARWINSERVER_EASYOS_FAIL" "$OUT/serial.log" \
       && ! grep -aq "DARWIN_LATOR_FAIL" "$OUT/serial.log"; then
      echo "PHASE_QEMU_FOUNDATION_APP_PASS"; exit 0
    fi
    echo "PHASE_QEMU_FOUNDATION_APP_FAIL"; exit 1
  fi
  if [ "${DW_EASYOS_FOUNDATION:-0}" = "1" ]; then
    if grep -aq "DARWINSERVER_EASYOS_OK" "$OUT/serial.log" \
       && grep -aq "DARWIN_LATOR_OK" "$OUT/serial.log" \
       && grep -aq "hdrC=hdr-decl len=8 n=42 arr=2" "$OUT/serial.log" \
       && grep -aq "hdrF=https example.com /p 8443" "$OUT/serial.log" \
       && grep -aq "swift selftest ok" "$OUT/serial.log" \
       && ! grep -aq "DARWINSERVER_EASYOS_FAIL" "$OUT/serial.log" \
       && ! grep -aq "DARWIN_LATOR_FAIL" "$OUT/serial.log"; then
      echo "PHASE_QEMU_FOUNDATION_PASS"; exit 0
    fi
    echo "PHASE_QEMU_FOUNDATION_FAIL"; exit 1
  fi
  if grep -aq "DARWINSERVER_EASYOS_OK" "$OUT/serial.log" \
     && grep -aq "DARWIN_LATOR_OK" "$OUT/serial.log" \
     && grep -aq "hello swift stdlib" "$OUT/serial.log" \
     && grep -aq "swift selftest ok" "$OUT/serial.log" \
     && ! grep -aq "DARWINSERVER_EASYOS_FAIL" "$OUT/serial.log" \
     && ! grep -aq "DARWIN_LATOR_FAIL" "$OUT/serial.log"; then
    echo "PHASE_QEMU_DARWINSERVER_SWIFT_PASS"; exit 0
  fi
  echo "PHASE_QEMU_DARWINSERVER_SWIFT_FAIL"; exit 1
fi
if grep -aq "DARWINSERVER_EASYOS_OK" "$OUT/serial.log" \
   && grep -aq "DARWIN_LATOR_OK" "$OUT/serial.log" \
   && grep -aq "macho=fsession_ok=1" "$OUT/serial.log" \
   && grep -aq "macho=parsed=1 segs=" "$OUT/serial.log" \
   && grep -aq "macho=mapped=1 libs=" "$OUT/serial.log" \
   && grep -aq "sel4=frames=" "$OUT/serial.log" \
   && grep -aq "BSD_SYSCALL_PROBE_DONE" "$OUT/serial.log" \
   && grep -aq "bsd=pid=1" "$OUT/serial.log" \
   && grep -aq "bsd=open=3" "$OUT/serial.log" \
   && grep -aq "bsd=read=28 data=hello from easyos FsSession" "$OUT/serial.log" \
   && grep -aq "guest_rc=7 syscalls=" "$OUT/serial.log" \
   && ! grep -aq "DARWINSERVER_EASYOS_FAIL" "$OUT/serial.log" \
   && ! grep -aq "DARWIN_LATOR_FAIL" "$OUT/serial.log"; then
  echo "PHASE_QEMU_DARWINSERVER_PASS"; exit 0
fi
echo "PHASE_QEMU_DARWINSERVER_FAIL"; exit 1
