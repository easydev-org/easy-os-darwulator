#!/usr/bin/env bash
# tests/easyos_qemu/matrix.sh — run every Foundation Mach-O test inside one
# real easyos QEMU boot and compare guest output with host expectations.
#
# One rootfs image embeds all test Mach-Os plus a /dw/run_batch.sh script; the
# guest linuxserver runs /bin/dash /dw/run_batch.sh, which invokes
# darwulator-rt for each test between BEGIN/END markers. The host runs each
# test's run.sh for the expected stdout and diffs it against the guest output.
#
# Usage: matrix.sh [test...]   (default: all tests/foundation tests)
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
OUT="${CUBE_OUT:-/tmp/dw_easyos_matrix}"
TGT=x86_64-unknown-none
CFLAGS="-C panic=abort -C relocation-model=pic -C opt-level=2 -C debuginfo=0 -C link-arg=-nostdlib -C link-arg=-static -C link-arg=-no-pie -C link-arg=--image-base=0x8000000000 -C link-arg=--build-id=none"

cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null ) || true
[ -f "$KERNEL" ] || { echo "missing kernel: $KERNEL"; exit 1; }

# ---- collect tests ----
if [ "$#" -gt 0 ]; then
  NAMES=("$@")
else
  NAMES=()
  for d in $(find tests/foundation -name app.swift.macho | sort); do
    if [ "$d" = "tests/foundation/app.swift.macho" ]; then NAMES+=("main"); else NAMES+=("$(basename "$(dirname "$d")")"); fi
  done
  [ -f tests/ui/app.swift.macho ] && NAMES+=("ui")
  [ -f tests/ui/app2.swift.macho ] && NAMES+=("ui2")
  [ -f tests/ui/fb.swift.macho ] && NAMES+=("fb")
  [ -f tests/ui/input.swift.macho ] && NAMES+=("input")
  [ -f tests/ui/vector_text.swift.macho ] && NAMES+=("vector_text")
  [ -f tests/ui/p12.swift.macho ] && NAMES+=("p12")
  [ -f tests/ui/p12_conc.swift.macho ] && NAMES+=("p12_conc")
  [ -f tests/ui/p12_kvo.swift.macho ] && NAMES+=("p12_kvo")
  [ -f tests/ui/p12_blocks.swift.macho ] && NAMES+=("p12_blocks")
  [ -f tests/ui/p17.swift.macho ] && NAMES+=("p17")
  [ -f tests/ui/p18.swift.macho ] && NAMES+=("p18")
  [ -f tests/ui/p19.swift.macho ] && NAMES+=("p19")
  [ -f tests/ui/p21.swift.macho ] && NAMES+=("p21")
  [ -f tests/metal/app.swift.macho ] && NAMES+=("metal")
  [ -f tests/metal/p13.swift.macho ] && NAMES+=("p13")
  [ -f tests/metal/p20.swift.macho ] && NAMES+=("p20")
  [ -f tests/oracle/app.swift.macho ] && NAMES+=("oracle")
  [ -f tests/perf/perf.swift.macho ] && NAMES+=("perf")
  [ -f tests/corpus/counter/ContentView.swift ] && NAMES+=("corpus")
  [ -f tests/abi/objc_exc.macho ] && NAMES+=("abi")
  [ -f tests/text/app.swift.macho ] && NAMES+=("text")
fi

rm -rf "$OUT"; mkdir -p "$OUT/rootfs" "$OUT/embed" "$OUT/w"
python3 "$CUBE_SRC/tests/rootfs_min.py" / "$OUT/rootfs" bin/dash bin/cat >/dev/null
# P21: seed a sample .app bundle for NSBundle/NSWorkspace tests (imagefs is RO)
mkdir -p "$OUT/rootfs/tmp/dw_p21_Demo.app/Contents/MacOS" "$OUT/rootfs/tmp/dw_p21_Demo.app/Contents/Resources"
python3 - "$OUT/rootfs/tmp/dw_p21_Demo.app" <<'PYSEED'
import sys, os
root = sys.argv[1]
open(os.path.join(root, "Contents/Info.plist"), "w").write(
    '<?xml version="1.0" encoding="UTF-8"?>\n'
    '<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">\n'
    '<plist version="1.0"><dict>\n'
    '<key>CFBundleIdentifier</key><string>com.example.demo</string>\n'
    '<key>CFBundleName</key><string>DemoApp</string>\n'
    '<key>CFBundleExecutable</key><string>Demo</string>\n'
    '<key>CFBundleShortVersionString</key><string>2.1</string>\n'
    '</dict></plist>\n')
open(os.path.join(root, "Contents/Resources/hello.txt"), "w").write("hello resource")
open(os.path.join(root, "Contents/MacOS/Demo"), "w").write("bin")
PYSEED
mkdir -p "$OUT/rootfs/dw/tests/machos" "$OUT/rootfs/dw/tests/swiftlibs" "$OUT/rootfs/dw/tests/foundation" "$OUT/rootfs/etc/cube"
if [ -d tests/ui/libs ]; then mkdir -p "$OUT/rootfs/dw/tests/ui/libs"; cp tests/ui/libs/*.dylib "$OUT/rootfs/dw/tests/ui/libs/"; fi
if [ -d tests/metal/libs ]; then mkdir -p "$OUT/rootfs/dw/tests/metal/libs"; cp tests/metal/libs/*.dylib "$OUT/rootfs/dw/tests/metal/libs/"; fi
if [ -d tests/text/libs ]; then mkdir -p "$OUT/rootfs/dw/tests/text/libs"; cp tests/text/libs/*.dylib "$OUT/rootfs/dw/tests/text/libs/"; fi
if [ -f swift/CoreText/DejaVuSans.ttf ]; then mkdir -p "$OUT/rootfs/dw/fonts"; cp swift/CoreText/DejaVuSans.ttf "$OUT/rootfs/dw/fonts/"; fi
cp crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$OUT/rootfs/dw/"
cp tests/foundation/libFoundation.dylib tests/foundation/libObjectiveC.dylib tests/foundation/libCombine.dylib tests/foundation/libDispatch.dylib "$OUT/rootfs/dw/tests/foundation/"
cp tests/swiftlibs/*.dylib "$OUT/rootfs/dw/tests/swiftlibs/"

BATCH="$OUT/rootfs/dw/run_batch.sh"
: > "$BATCH"
for n in "${NAMES[@]}"; do
  if [ "$n" = "main" ]; then src="tests/foundation/app.swift.macho"; elif [ "$n" = "ui" ]; then src="tests/ui/app.swift.macho"; elif [ "$n" = "ui2" ]; then src="tests/ui/app2.swift.macho"; elif [ "$n" = "fb" ]; then src="tests/ui/fb.swift.macho"; elif [ "$n" = "input" ]; then src="tests/ui/input.swift.macho"; elif [ "$n" = "p12" ]; then src="tests/ui/p12.swift.macho"; elif [ "$n" = "vector_text" ]; then src="tests/ui/vector_text.swift.macho"; elif [ "$n" = "p12_conc" ]; then src="tests/ui/p12_conc.swift.macho"; elif [ "$n" = "p12_kvo" ]; then src="tests/ui/p12_kvo.swift.macho"; elif [ "$n" = "p12_blocks" ]; then src="tests/ui/p12_blocks.swift.macho"; elif [ "$n" = "p17" ]; then src="tests/ui/p17.swift.macho"; elif [ "$n" = "p18" ]; then src="tests/ui/p18.swift.macho"; elif [ "$n" = "p19" ]; then src="tests/ui/p19.swift.macho"; elif [ "$n" = "p21" ]; then src="tests/ui/p21.swift.macho"; elif [ "$n" = "metal" ]; then src="tests/metal/app.swift.macho"; elif [ "$n" = "p13" ]; then src="tests/metal/p13.swift.macho"; elif [ "$n" = "p20" ]; then src="tests/metal/p20.swift.macho"; elif [ "$n" = "oracle" ]; then src="tests/oracle/app.swift.macho"; elif [ "$n" = "perf" ]; then src="tests/perf/perf.swift.macho"; elif [ "$n" = "corpus" ]; then src="tests/corpus/counter/ContentView.swift"; elif [ "$n" = "p22d" ]; then src="tests/foundation/p22d/app.swift.macho"; elif [ "$n" = "abi" ]; then src="tests/abi/objc_exc.macho"; elif [ "$n" = "text" ]; then src="tests/text/app.swift.macho"; else src="tests/foundation/$n/app.swift.macho"; fi
  [ -f "$src" ] || { echo "missing $src"; exit 1; }
  if [ "$n" = "text" ]; then
    mkdir -p "$OUT/rootfs/dw/tests/machos" "$OUT/rootfs/dw/tests/text/libs" "$OUT/rootfs/dw/fonts"
    cp tests/text/app.swift.macho "$OUT/rootfs/dw/tests/machos/text.macho"
    cp tests/text/libs/*.dylib "$OUT/rootfs/dw/tests/text/libs/" 2>/dev/null || true
    cp swift/CoreText/DejaVuSans.ttf "$OUT/rootfs/dw/fonts/" 2>/dev/null || true
    cat >> "$BATCH" <<EOF
echo "==BEGIN $n=="
DARWULATOR_LIBDIRS=/dw/tests/swiftlibs:/dw/tests/foundation:/dw/tests/text/libs TZ=UTC /dw/darwulator-rt /dw/tests/machos/text.macho 2>/dev/null
echo "==END $n== rc=\$?"
EOF
  elif [ "$n" = "p22" ]; then
    cp tests/foundation/p22/app.swift.macho "$OUT/rootfs/dw/tests/machos/p22.macho"
    cat >> "$BATCH" <<EOF
echo "==BEGIN $n=="
DW_P22_OFFLINE=1 DARWULATOR_LIBDIRS=/dw/tests/swiftlibs:/dw/tests/foundation TZ=UTC /dw/darwulator-rt /dw/tests/machos/p22.macho 2>/dev/null
echo "==END $n== rc=\$?"
EOF
  elif [ "$n" = "p22b" ]; then
    cp tests/foundation/p22b/app.swift.macho "$OUT/rootfs/dw/tests/machos/p22b.macho"
    cat >> "$BATCH" <<EOF
echo "==BEGIN $n=="
DARWULATOR_LIBDIRS=/dw/tests/swiftlibs:/dw/tests/foundation:/dw/tests/ui/libs TZ=UTC /dw/darwulator-rt /dw/tests/machos/p22b.macho 2>/dev/null
echo "==END $n== rc=\$?"
EOF
  elif [ "$n" = "corpus" ]; then
    mkdir -p "$OUT/rootfs/dw/tests/corpus"
    for cd in tests/corpus/*/; do
      cnm=$(basename "$cd")
      if [ -f "$cd/app.macho" ]; then
        mkdir -p "$OUT/rootfs/dw/tests/corpus/$cnm"
        cp "$cd/app.macho" "$OUT/rootfs/dw/tests/corpus/$cnm/app.macho"
      fi
    done
    cat >> "$BATCH" <<EOF
echo "==BEGIN $n=="
for nm in canvas combine counter form foundation geometry gradient grid groupbox labels list logging menu modifiers nav picker scroll shapes tabs uti; do
  echo "==CORPUS \$nm=="
  DARWULATOR_LIBDIRS=/dw/tests/swiftlibs:/dw/tests/foundation:/dw/tests/ui/libs TZ=UTC /dw/darwulator-rt "/dw/tests/corpus/\$nm/app.macho" 2>/dev/null
done
echo "==END $n== rc=\$?"
EOF
  elif [ "$n" = "perf" ]; then
    cp tests/perf/perf.swift.macho "$OUT/rootfs/dw/tests/machos/perf.macho"
    cat >> "$BATCH" <<EOF
echo "==BEGIN $n=="
DW_FB_PATH=/dw/fb.bin DW_FB_W=200 DW_FB_H=140 DARWULATOR_LIBDIRS=/dw/tests/swiftlibs:/dw/tests/foundation:/dw/tests/ui/libs TZ=UTC /dw/darwulator-rt /dw/tests/machos/perf.macho 2>/dev/null
echo "==END $n== rc=\$?"
EOF
  elif [ "$n" = "oracle" ]; then
    cp tests/oracle/app.swift.macho "$OUT/rootfs/dw/tests/machos/oracle.macho"
    cat >> "$BATCH" <<EOF
echo "==BEGIN $n=="
DARWULATOR_LIBDIRS=/dw/tests/swiftlibs:/dw/tests/foundation:/dw/tests/ui/libs TZ=UTC /dw/darwulator-rt /dw/tests/machos/oracle.macho 2>/dev/null
echo "==END $n== rc=\$?"
EOF
  elif [ "$n" = "p20" ]; then
    cp tests/metal/p20.swift.macho "$OUT/rootfs/dw/tests/machos/p20.macho"
    cat >> "$BATCH" <<EOF
echo "==BEGIN $n=="
DW_P20_NO_VK=1 DARWULATOR_LIBDIRS=/dw/tests/swiftlibs:/dw/tests/foundation:/dw/tests/ui/libs:/dw/tests/metal/libs TZ=UTC /dw/darwulator-rt /dw/tests/machos/p20.macho 2>/dev/null
echo "==END $n== rc=\$?"
EOF
  elif [ "$n" = "p22d" ]; then
    cp tests/foundation/p22d/app.swift.macho "$OUT/rootfs/dw/tests/machos/p22d.macho"
    cat >> "$BATCH" <<EOF
echo "==BEGIN $n=="
DARWULATOR_LIBDIRS=/dw/tests/swiftlibs:/dw/tests/foundation:/dw/tests/ui/libs TZ=UTC /dw/darwulator-rt /dw/tests/machos/p22d.macho 2>/dev/null
echo "==END $n== rc=\$?"
EOF
  elif [ "$n" = "abi" ]; then
    mkdir -p "$OUT/rootfs/dw/tests/abi"
    cp tests/abi/objc_exc.macho tests/abi/pthread.macho tests/abi/abi_probe.macho tests/abi/dl.macho "$OUT/rootfs/dw/tests/abi/"
    cat >> "$BATCH" <<EOF
echo "==BEGIN $n=="
DARWULATOR_LIBDIRS=/dw/tests/swiftlibs:/dw/tests/foundation:/dw/tests/abi TZ=UTC /dw/darwulator-rt /dw/tests/abi/objc_exc.macho 2>/dev/null
DARWULATOR_LIBDIRS=/dw/tests/swiftlibs:/dw/tests/foundation:/dw/tests/abi TZ=UTC /dw/darwulator-rt /dw/tests/abi/pthread.macho 2>/dev/null
DARWULATOR_LIBDIRS=/dw/tests/swiftlibs:/dw/tests/foundation:/dw/tests/abi TZ=UTC /dw/darwulator-rt /dw/tests/abi/abi_probe.macho 2>/dev/null
DARWULATOR_LIBDIRS=/dw/tests/swiftlibs:/dw/tests/foundation:/dw/tests/abi TZ=UTC /dw/darwulator-rt /dw/tests/abi/dl.macho 2>/dev/null
echo "==END $n== rc=\$?"
EOF
  else
  cp "$src" "$OUT/rootfs/dw/tests/machos/$n.macho"
  cat >> "$BATCH" <<EOF
echo "==BEGIN $n=="
DARWULATOR_LIBDIRS=/dw/tests/swiftlibs:/dw/tests/foundation:/dw/tests/ui/libs:/dw/tests/metal/libs:/dw/tests/text/libs TZ=UTC DW_FB_PATH=/dw/fb.bin DW_FB_W=200 DW_FB_H=140 /dw/darwulator-rt /dw/tests/machos/$n.macho 2>/dev/null
echo "==END $n== rc=\$?"
EOF
  fi
done
chmod +x "$BATCH"
# imagefs test: pre-generate the CUBEIMG1 image the Mach-O installs via
# dw_fs_install_image (host run.sh does `python3 mkimg.py /tmp/dw_cubeimg1.img`).
if printf '%s\n' "${NAMES[@]}" | grep -qx imagefs; then
  mkdir -p "$OUT/rootfs/tmp"
  python3 tests/foundation/imagefs/mkimg.py "$OUT/rootfs/tmp/dw_cubeimg1.img" >/dev/null
fi
printf '%s\0' "/bin/dash" "/dw/run_batch.sh" > "$OUT/rootfs/etc/cube/cmd"
printf 'TZ=UTC\0' > "$OUT/rootfs/etc/cube/env"
printf '/dw\0' > "$OUT/rootfs/etc/cube/workdir"
python3 "$CUBE_SRC/tools/cubepack.py" "$OUT/rootfs" "$OUT/rootfs.img" >/dev/null

# ---- build easyos userland pieces ----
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
# reuse launcher source from run.sh
python3 - "$HERE/run.sh" "$OUT/launch.rs" <<'PY'
import sys
s=open(sys.argv[1]).read()
a=s.index("cat > \"$OUT/launch.rs\" <<'RS'\n")+len("cat > \"$OUT/launch.rs\" <<'RS'\n")
b=s.index("\nRS\n", a)
open(sys.argv[2],"w").write(s[a:b]+"\n")
PY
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
qemu-system-x86_64 -machine "microvm,accel=$ACCEL" -cpu "$CPU" -smp 1 -m 1024M \
  -nographic -no-reboot -global virtio-mmio.force-legacy=false \
  -kernel "$KERNEL" -initrd "$OUT/launch" > "$LOG" 2>&1 &
QPID=$!
deadline=$(( $(date +%s) + ${QEMU_TIMEOUT:-1800} ))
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

# ---- compare guest output against host run.sh output ----
pass=0; fail=0
for n in "${NAMES[@]}"; do
  if [ "$n" = "main" ]; then t="tests/foundation/run.sh"; elif [ "$n" = "ui" ]; then t="tests/ui/run.sh"; elif [ "$n" = "ui2" ]; then t="tests/ui/run2.sh"; elif [ "$n" = "fb" ]; then t="tests/ui/run_fb.sh"; elif [ "$n" = "input" ]; then t="tests/ui/run_input.sh"; elif [ "$n" = "p12" ]; then t="tests/ui/run_p12.sh"; elif [ "$n" = "vector_text" ]; then t="tests/ui/run_vector_text.sh"; elif [ "$n" = "p12_conc" ]; then t="tests/ui/run_p12_conc.sh"; elif [ "$n" = "p12_kvo" ]; then t="tests/ui/run_p12_kvo.sh"; elif [ "$n" = "p12_blocks" ]; then t="tests/ui/run_p12_blocks.sh"; elif [ "$n" = "p17" ]; then t="tests/ui/run_p17.sh"; elif [ "$n" = "p18" ]; then t="tests/ui/run_p18.sh"; elif [ "$n" = "p19" ]; then t="tests/ui/run_p19.sh"; elif [ "$n" = "p21" ]; then t="tests/ui/run_p21.sh"; elif [ "$n" = "metal" ]; then t="tests/metal/run.sh"; elif [ "$n" = "p13" ]; then t="tests/metal/run_p13.sh"; elif [ "$n" = "p20" ]; then t="tests/metal/run_p20.sh"; elif [ "$n" = "p22c" ]; then t="tests/foundation/p22c/run.sh"; elif [ "$n" = "p22d" ]; then t="tests/foundation/p22d/run.sh"; elif [ "$n" = "oracle" ]; then t="tests/oracle/run.sh"; elif [ "$n" = "perf" ]; then t="tests/perf/run.sh"; elif [ "$n" = "corpus" ]; then t="tests/corpus/run.sh"; elif [ "$n" = "abi" ]; then t="tests/abi/run.sh"; elif [ "$n" = "text" ]; then t="tests/text/run.sh"; else t="tests/foundation/$n/run.sh"; fi
  if [ "$n" = "corpus" ]; then
    host_out="$(for d in tests/corpus/*/; do nm=$(basename "$d"); echo "==CORPUS $nm=="; cat "$d/golden.txt"; done)"
  elif [ "$n" = "perf" ]; then
    host_out="$(timeout 60 bash "$t" 2>/dev/null | grep -E '^perf_cache_ms|^perf_fb=|^perf_raster_ms=|^P24_PERF_DONE' | sed -e 's/perf_cache_ms=[0-9.]*/perf_cache_ms=X/' -e 's/perf_raster_ms=[0-9.]*/perf_raster_ms=X/' || true)"
  elif [ "$n" = "oracle" ]; then
    host_out="$(timeout 30 bash "$t" 2>/dev/null | sed -n '/^ORACLE\|^date=\|^url=\|^data=\|^str=\|^json=\|^format=\|^regex=\|^pred=\|^archive=\|^combine=\|^uti=\|^oslog=\|^cg=\|^swiftui\|^render_hash=\|^appkit=\|^fmt=\|^ORACLE_DONE/p' || true)"
  elif [ "$n" = "p22" ]; then
    host_out="$(DW_P22_OFFLINE=1 timeout 25 bash "$t" 2>/dev/null | grep -vE '^PHASE.*(PASS|FAIL)$' || true)"
  elif [ "$n" = "p20" ]; then
    host_out="$(DW_P20_NO_VK=1 timeout 25 bash "$t" 2>/dev/null | grep -vE '^PHASE.*(PASS|FAIL)$' || true)"
  else
    host_out="$(timeout 25 bash "$t" 2>/dev/null | grep -vE '^PHASE.*(PASS|FAIL)$' || true)"
  fi
  guest_out="$(awk -v n="$n" '$0=="==BEGIN "n"=="{f=1; next} /^==END /{f=0} f{print}' "$OUT/serial.txt")"
  if [ "$n" = "perf" ]; then
    guest_out="$(printf '%s\n' "$guest_out" | grep -E '^perf_cache_ms|^perf_fb=|^perf_raster_ms=|^P24_PERF_DONE' | sed -e 's/perf_cache_ms=[0-9.]*/perf_cache_ms=X/' -e 's/perf_raster_ms=[0-9.]*/perf_raster_ms=X/' || true)"
  fi
  if [ "$host_out" = "$guest_out" ] && [ -n "$guest_out" ]; then
    printf '%-24s %s\n' "easyos/$n" "PASS"
    pass=$((pass+1))
  else
    printf '%-24s %s\n' "easyos/$n" "FAIL"
    diff <(printf '%s\n' "$host_out") <(printf '%s\n' "$guest_out") | head -12 || true
    fail=$((fail+1))
  fi
done
echo "easyos matrix: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
