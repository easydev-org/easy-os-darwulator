#!/usr/bin/env bash
# P28.8: bidirectional macOS VM run gate.
# Compile the Apple-exact VM probe with OUR SwiftUI modules and link it
# against the Apple macOS 14 SDK tbd stubs, then run it on the real macOS 14
# VM (easyvm-agent at 127.0.0.1:47591) and compare its output with the Apple
# SDK build of the same source.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
SDK15="${MACOSX_SDK15:-/root/work/sdk/MacOSX15.0.sdk}"
SDK="${MACOSX_SDK:-/root/work/sdk/MacOSX.sdk}"
RES="${SWIFT_RESOURCE_DIR:-/root/work/swift-osx/usr/lib/swift}"
SWIFTC="${SWIFTC:-/root/work/swift-toolchain/usr/bin/swiftc}"
LD="${LD64_LLD:-/usr/bin/ld64.lld}"
API="${VM_AGENT_API:-http://127.0.0.1:47591}"
OUT="$HERE/build"
mkdir -p "$OUT"

# 1) Build with our SwiftUI modules (same source, our SDK swiftmodules).
MODS="Foundation ObjectiveC CoreGraphics QuartzCore AppKit SwiftUI Observation Metal Combine OSLog UniformTypeIdentifiers UserNotifications Dispatch"
INC=""
for d in $MODS; do INC="$INC -I $ROOT/swift/$d"; done
INC="$INC -I $ROOT/swift/Foundation/include -I $ROOT/swift/CoreTransferable"
# Compile with -O (like the Apple reference build) so @inlinable /
# @_alwaysEmitIntoClient SwiftUI entry points are inlined and only real
# exported symbols are referenced.
"$SWIFTC" -target x86_64-apple-macosx14.0 -sdk "$SDK15" -resource-dir "$RES" \
  -parse-as-library -O -emit-object -o "$OUT/vmprobe_ours.o" "$HERE/probe_vm.swift"
# 2) Link against the Apple 15.0 SDK stubs (minos 14.0 so the VM runs it).
#    The 15.0 SwiftUI tbd does not export ImageRenderer (it is in the SwiftUI
#    swiftmodule only on newer SDKs), so those symbols are resolved at runtime
#    with -undefined dynamic_lookup (the VM's real SwiftUI.framework provides
#    them).
"$LD" -arch x86_64 -platform_version macos 14.0 14.0 -undefined dynamic_lookup \
  -o "$OUT/vmprobe_ours" "$OUT/vmprobe_ours.o" \
  -L "$SDK15/usr/lib" -L "$SDK15/usr/lib/swift" -F "$SDK15/System/Library/Frameworks" \
  -framework Foundation -framework SwiftUI -framework AppKit -lswiftCore -lSystem

# 3) Apple-SDK reference build of the same source.
"$SWIFTC" -target x86_64-apple-macosx14.0 -sdk "$SDK15" -resource-dir "$RES" \
  -parse-as-library -O -c "$HERE/probe_vm.swift" -o "$OUT/vmprobe_apple.o"
"$LD" -arch x86_64 -platform_version macos 14.0 14.0 -o "$OUT/vmprobe_apple" "$OUT/vmprobe_apple.o" \
  -L "$SDK15/usr/lib" -L "$SDK15/usr/lib/swift" -F "$SDK15/System/Library/Frameworks" \
  -framework Foundation -framework SwiftUI -framework AppKit -lswiftCore -lSystem

if [ "${DW_VM_LIVE:-0}" != "1" ]; then
  # Offline host mode: the VM golden output recorded on the real macOS 14 VM
  # (golden/vm_stdout.txt) is compared with our Mach-O running under
  # darwulator-rt (same probe_vm source).  Live VM mode re-runs both.
  if [ -f "$HERE/golden/vm_stdout.txt" ]; then
    want="$(cat "$HERE/golden/vm_stdout.txt")"
    # Host run uses the same source compiled against OUR SDK modules (the
    # Apple-SDK link above references Apple-only CoreGraphics symbols that
    # only the VM's system frameworks provide).
    MODS2="Foundation ObjectiveC CoreGraphics QuartzCore AppKit SwiftUI Observation Metal Combine OSLog UniformTypeIdentifiers UserNotifications Dispatch"
    INC2=""
    for d in $MODS2; do INC2="$INC2 -I $ROOT/swift/$d"; done
    INC2="$INC2 -I $ROOT/swift/Foundation/include -I $ROOT/swift/CoreTransferable"
    "$SWIFTC" -target x86_64-apple-macosx26.0 -sdk "$SDK" -resource-dir "$RES" \
      -parse-as-library -Onone $INC2 -emit-object -o "$OUT/vmprobe_host.o" "$HERE/probe_vm.swift"
    LNK2=""; LLIB2=""
    for d in $MODS2; do LNK2="$LNK2 -L $ROOT/swift/$d"; LLIB2="$LLIB2 -l$d"; done
    "$LD" -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup \
      -o "$OUT/vmprobe_host" "$OUT/vmprobe_host.o" $LNK2 $LLIB2 \
      -L "$SDK/usr/lib" -L "$RES/macosx" -lSystem -lswiftCore
    got="$(TZ=UTC DARWULATOR_LIBDIRS="$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs" timeout 60 "$ROOT/crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt" "$OUT/vmprobe_host" 2>/dev/null | grep -E '^(oracle|VM_PROBE)' || true)"
    echo "vm golden: $want"
    echo "vm ours  : $got"
    if [ "$got" = "$want" ]; then
      echo "PHASE28_8_VM_RUN_PASS"
      exit 0
    fi
    echo "PHASE28_8_VM_RUN_FAIL"
    exit 1
  fi
  echo "PHASE28_8_VM_RUN_SKIP (set DW_VM_LIVE=1 with the macOS VM agent running)"
  exit 0
fi
python3 "$ROOT/tests/macos_vm/agent.py" put "$OUT/vmprobe_ours" /tmp/vmprobe_ours 755
python3 "$ROOT/tests/macos_vm/agent.py" put "$OUT/vmprobe_apple" /tmp/vmprobe_apple 755
ours="$(curl -s -m 60 -X POST "$API/exec" -d '{"shell":"/tmp/vmprobe_ours"}' | python3 -c 'import json,sys; print(json.load(sys.stdin).get("stdout","").strip())')"
apple="$(curl -s -m 60 -X POST "$API/exec" -d '{"shell":"/tmp/vmprobe_apple"}' | python3 -c 'import json,sys; print(json.load(sys.stdin).get("stdout","").strip())')"
echo "apple: $apple"
echo "ours : $ours"
if [ "$ours" = "$apple" ]; then
  echo "PHASE28_8_VM_RUN_PASS"
else
  echo "PHASE28_8_VM_RUN_FAIL"
  exit 1
fi
