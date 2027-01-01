#!/usr/bin/env bash
# P23 corpus: 20 macOS-style SwiftUI/Foundation apps.
#   * typecheck every app source against the Apple macOS 26 SDK (L1 source
#     portability)
#   * compile + link every app against darwulator's modules and run it on the
#     host; stdout is compared with the recorded golden fixture
#   * `DW_CORPUS_REGEN=1` rewrites the golden fixtures
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
SWIFTC="${SWIFTC:-/root/work/swift-toolchain/usr/bin/swiftc}"
SDK="${MACOSX_SDK:-/root/work/sdk/MacOSX.sdk}"
RES="${SWIFT_RESOURCE_DIR:-/root/work/swift-osx/usr/lib/swift}"
LD="${LD64_LLD:-/usr/bin/ld64.lld}"
INC="-I swift/ObjectiveC -I swift/Foundation -I swift/Foundation/include -I swift/CoreGraphics -I swift/QuartzCore -I swift/AppKit -I swift/SwiftUI -I swift/Observation -I swift/Metal -I swift/Combine -I swift/OSLog -I swift/UniformTypeIdentifiers -I swift/CoreTransferable -I swift/DeveloperToolsSupport -I swift/UserNotifications"
LIBS="-L $SDK/usr/lib -L $RES/macosx -L swift/Foundation -L swift/ObjectiveC -L swift/CoreGraphics -L swift/QuartzCore -L swift/AppKit -L swift/SwiftUI -L swift/Observation -L swift/Combine -L swift/OSLog -L swift/UniformTypeIdentifiers -L swift/UserNotifications -lFoundation -lObjectiveC -lCoreGraphics -lQuartzCore -lAppKit -lSwiftUI -lObservation -lCombine -lOSLog -lUniformTypeIdentifiers -lUserNotifications -lSystem -lswiftCore"
TMP="${CUBE_OUT:-${TMPDIR:-/tmp}/dw_corpus}"; mkdir -p "$TMP"
pass=0; fail=0; l1fail=0
for d in "$HERE"/*/; do
  name="$(basename "$d")"
  [ -f "$d/ContentView.swift" ] || continue
  # 1) Apple SDK typecheck (L1 portability): the portable app source only
  if ! "$SWIFTC" -target x86_64-apple-macosx26.0 -sdk "$SDK" -resource-dir "$RES" -parse-as-library -typecheck "$d/ContentView.swift" >/dev/null 2>&1; then
    echo "corpus/$name  L1_TYPECHECK_FAIL"; l1fail=$((l1fail+1))
  fi
  # 2) build against our modules (portable source + darwulator harness)
  if ! "$SWIFTC" -target x86_64-apple-macosx26.0 -sdk "$SDK" -resource-dir "$RES" -parse-as-library -whole-module-optimization $INC -emit-object -o "$TMP/$name.o" "$d/ContentView.swift" "$d/main.swift" 2>"$TMP/$name.err"; then
    echo "corpus/$name  BUILD_FAIL"; head -3 "$TMP/$name.err"; fail=$((fail+1)); continue
  fi
  if ! "$LD" -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup -o "$TMP/$name.macho" "$TMP/$name.o" $LIBS 2>"$TMP/$name.lderr"; then
    echo "corpus/$name  LINK_FAIL"; head -3 "$TMP/$name.lderr"; fail=$((fail+1)); continue
  fi
  cp "$TMP/$name.macho" "$d/app.macho"
  out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs}" timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$TMP/$name.macho" 2>/dev/null || true)"
  if [ "${DW_CORPUS_REGEN:-0}" = "1" ] || [ ! -f "$d/golden.txt" ]; then
    printf '%s\n' "$out" > "$d/golden.txt"
  fi
  if [ "$out" = "$(cat "$d/golden.txt")" ] && printf '%s\n' "$out" | grep -q "CORPUS_DONE"; then
    pass=$((pass+1))
  else
    echo "corpus/$name  OUTPUT_FAIL"; diff <(cat "$d/golden.txt") <(printf '%s\n' "$out") | head -8 || true
    fail=$((fail+1))
  fi
done
echo "corpus: $pass passed, $fail failed, l1_typecheck_fail=$l1fail"
if [ "$fail" -eq 0 ] && [ "$l1fail" -eq 0 ]; then echo "PHASE23_CORPUS_PASS"; else echo "PHASE23_CORPUS_FAIL"; exit 1; fi
