#!/usr/bin/env bash
# P27.3: dual-run our-SDK (darwulator) build of the two new Apple-ABI clients.
# Compiles each client with our modules at -Onone and -O, links with our libs,
# and runs on darwulator-rt comparing the expected output.
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"
SWIFTC="${SWIFTC:-/root/work/swift-toolchain/usr/bin/swiftc}"
SDK="${MACOSX_SDK:-/root/work/sdk/MacOSX.sdk}"
RES="${SWIFT_RESOURCE_DIR:-/root/work/swift-osx/usr/lib/swift}"
LD="${LD64_LLD:-/usr/bin/ld64.lld}"
RT=$ROOT/crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt
MODS="Foundation ObjectiveC CoreGraphics QuartzCore AppKit SwiftUI Observation Metal Combine OSLog UniformTypeIdentifiers UserNotifications Dispatch"
INC=""
for m in $MODS; do INC="$INC -I $ROOT/swift/$m"; done
INC="$INC -I $ROOT/swift/Foundation/include -I $ROOT/swift/CoreTransferable -I $ROOT/swift/DeveloperToolsSupport"
LIBS=""
for m in $MODS; do LIBS="$LIBS -L $ROOT/swift/$m"; done
for m in $MODS; do LIBS="$LIBS -l$m"; done
LIBS="$LIBS -L $SDK/usr/lib -L $RES/macosx -lSystem -lswiftCore"
TMP=$(mktemp -d)
fail=0
check() {
  name=$1; src=$2; shift 2
  for opt in Onone O; do
    "$SWIFTC" -target x86_64-apple-macosx26.0 -sdk "$SDK" -resource-dir "$RES" \
      -parse-as-library -"$opt" $INC -emit-object -o "$TMP/$name.o" "$src" 2>"$TMP/$name.err" || { echo "dual3 $name/ours/$opt COMPILE_FAIL"; head -3 "$TMP/$name.err"; fail=1; continue; }
    $LD -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup -o "$TMP/$name.macho" "$TMP/$name.o" $LIBS 2>"$TMP/$name.lderr" || { echo "dual3 $name/ours/$opt LINK_FAIL"; head -3 "$TMP/$name.lderr"; fail=1; continue; }
    out=$(TZ=UTC DARWULATOR_LIBDIRS="$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs" timeout 30 "$RT" "$TMP/$name.macho" 2>/dev/null)
    ok=1
    for w in "$@"; do
      printf '%s\n' "$out" | grep -qF -- "$w" || ok=0
    done
    if [ "$ok" = 1 ]; then echo "dual3 $name/ours/$opt PASS"; else echo "dual3 $name/ours/$opt FAIL"; printf '%s\n' "$out" | tail -5; fail=1; fi
  done
}
check swiftui_surface tests/abi/apple_clients/swiftui_surface.swift "SURFACE SurfaceView" "ANGLE 1.5707963267948966" "SPRING 0.4" "PATH 3.0 4.0" "DONE"
check swiftui_conformances tests/abi/apple_clients/swiftui_conformances.swift "CS 2 false true" "AL false" "RAD true" "SHADOW true" "DONE"
if [ "$fail" = 0 ]; then echo PHASE27_SWIFTUI_DUAL3_PASS; else echo PHASE27_SWIFTUI_DUAL3_FAIL; exit 1; fi
