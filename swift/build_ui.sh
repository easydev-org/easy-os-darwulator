#!/usr/bin/env bash
# Build the darwulator UI stack modules: CoreGraphics, QuartzCore, AppKit, SwiftUI.
# Usage: swift/build_ui.sh   (env: SWIFTC, SWIFT_RESOURCE_DIR, MACOSX_SDK, LD64_LLD)
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SWIFTC="${SWIFTC:-/root/work/swift-toolchain/usr/bin/swiftc}"
RES="${SWIFT_RESOURCE_DIR:-/root/work/swift-osx/payload/usr/lib/swift}"
LD="${LD64_LLD:-/usr/bin/ld64.lld}"
SDK="${MACOSX_SDK:-/root/work/sdk/MacOSX.sdk}"
OBJ_DIR="$ROOT/swift/ObjectiveC"
FND_DIR="$ROOT/swift/Foundation"
OUT="$ROOT/swift/build_ui"
mkdir -p "$OUT"

build_mod() {
  name="$1"; dir="$2"; shift 2
  echo "[ui] building $name"
  # -enable-library-evolution: emit protocol requirement descriptors (Tq
  # symbols) and resilient metadata for the Apple-ABI SwiftUI facade
  # (SwiftUICore/SwiftUI are library-evolution modules upstream).
  EVO=""
  if [ "$name" = "SwiftUI" ]; then EVO="-enable-library-evolution"; fi
  "$SWIFTC" -target x86_64-apple-macosx26.0 -sdk "$SDK" -resource-dir "$RES" \
    -parse-as-library -whole-module-optimization $EVO -Xfrontend -disable-stack-protector \
    -I "$FND_DIR/include" -I "$OBJ_DIR" -I "$FND_DIR" -I "$ROOT/swift/CoreGraphics" -I "$ROOT/swift/QuartzCore" \
    -I "$ROOT/swift/AppKit" -I "$ROOT/swift/SwiftUI" -I "$ROOT/swift/Metal" -I "$ROOT/swift/Observation" -I "$ROOT/swift/Combine" -I "$ROOT/swift/OSLog" -I "$ROOT/swift/UniformTypeIdentifiers" -I "$ROOT/swift/UserNotifications" -I "$ROOT/swift/Dispatch" "$@" \
    -emit-object -emit-module -emit-module-path "$dir/$name.swiftmodule" \
    -module-name "$name" -o "$OUT/$name.o" "$dir"/*.swift
  "$LD" -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup \
    -dylib -install_name @rpath/lib$name.dylib -o "$dir/lib$name.dylib" \
    "$OUT/$name.o" -L "$SDK/usr/lib" -L "$RES/macosx" -L "$FND_DIR" -L "$OBJ_DIR" \
    -L "$ROOT/swift/Combine" -L "$ROOT/swift/Observation" \
    -lSystem -lswiftCore -lObjectiveC $FND_LIB $LINK_EXTRA
}
# ensure the dylib records its dependency even when symbols are only referenced
# via Swift metadata / weak linkage

LINK_EXTRA=""
FND_LIB=""
build_mod Combine "$ROOT/swift/Combine"
build_mod Dispatch "$ROOT/swift/Dispatch"
FND_LIB="-lFoundation"
build_mod OSLog "$ROOT/swift/OSLog"
build_mod UniformTypeIdentifiers "$ROOT/swift/UniformTypeIdentifiers"
build_mod UserNotifications "$ROOT/swift/UserNotifications"
build_mod Observation "$ROOT/swift/Observation"
build_mod CoreGraphics "$ROOT/swift/CoreGraphics"
build_mod QuartzCore "$ROOT/swift/QuartzCore"
build_mod AppKit "$ROOT/swift/AppKit"
LINK_EXTRA="-needed_library $ROOT/swift/Observation/libObservation.dylib -needed_library $ROOT/swift/Combine/libCombine.dylib -needed_library $ROOT/swift/CoreGraphics/libCoreGraphics.dylib -needed_library $ROOT/swift/AppKit/libAppKit.dylib"
build_mod SwiftUI "$ROOT/swift/SwiftUI"
/usr/bin/ld64.lld -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup -dylib -install_name @rpath/libSwiftUI.dylib -o "$ROOT/swift/SwiftUI/libSwiftUI.dylib" "$OUT/SwiftUI.o" -L "$SDK/usr/lib" -L "$RES/macosx" -L "$FND_DIR" -L "$OBJ_DIR" -needed_library "$ROOT/swift/Observation/libObservation.dylib" -needed_library "$ROOT/swift/Combine/libCombine.dylib" -needed_library "$ROOT/swift/CoreGraphics/libCoreGraphics.dylib" -needed_library "$ROOT/swift/AppKit/libAppKit.dylib" -lSystem -lswiftCore -lObjectiveC -lFoundation
LINK_EXTRA=""
build_mod Metal "$ROOT/swift/Metal"
echo "[ui] built"
