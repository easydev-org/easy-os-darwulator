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

install_name_for() {
  case "$1" in
    Foundation) echo "/usr/lib/swift/libswiftFoundation.dylib" ;;
    ObjectiveC) echo "/usr/lib/swift/libswiftObjectiveC.dylib" ;;
    Combine) echo "/System/Library/Frameworks/Combine.framework/Versions/A/Combine" ;;
    Dispatch) echo "/usr/lib/swift/libswiftDispatch.dylib" ;;
    Observation) echo "/usr/lib/swift/libswiftObservation.dylib" ;;
    CoreGraphics) echo "/System/Library/Frameworks/CoreGraphics.framework/Versions/A/CoreGraphics" ;;
    QuartzCore) echo "/System/Library/Frameworks/QuartzCore.framework/Versions/A/QuartzCore" ;;
    AppKit) echo "/System/Library/Frameworks/AppKit.framework/Versions/C/AppKit" ;;
    SwiftUI) echo "/System/Library/Frameworks/SwiftUI.framework/Versions/A/SwiftUI" ;;
    Metal) echo "/System/Library/Frameworks/Metal.framework/Versions/A/Metal" ;;
    CoreText) echo "/System/Library/Frameworks/CoreText.framework/Versions/A/CoreText" ;;
    OSLog) echo "/System/Library/Frameworks/OSLog.framework/Versions/A/OSLog" ;;
    UniformTypeIdentifiers) echo "/System/Library/Frameworks/UniformTypeIdentifiers.framework/Versions/A/UniformTypeIdentifiers" ;;
    UserNotifications) echo "/System/Library/Frameworks/UserNotifications.framework/Versions/A/UserNotifications" ;;
    *) echo "@rpath/lib$1.dylib" ;;
  esac
}

build_mod() {
  name="$1"; dir="$2"; shift 2
  echo "[ui] building $name"
  IN="$(install_name_for "$name")"
  # -enable-library-evolution: emit protocol requirement descriptors (Tq
  # symbols) and resilient metadata for the Apple-ABI SwiftUI facade
  # (SwiftUICore/SwiftUI are library-evolution modules upstream).
  EVO=""
  if [ "$name" = "SwiftUI" ]; then EVO="-enable-library-evolution -I $ROOT/swift/SwiftUI/include -F $SDK/System/Library/Frameworks"; fi
  # Combine is a resilient (library-evolution) framework upstream: protocol
  # requirement descriptors (Tq) and enum case descriptors (FWC) are part of
  # the Apple ABI surface.
  if [ "$name" = "Combine" ]; then EVO="-enable-library-evolution"; fi
  "$SWIFTC" -target x86_64-apple-macosx26.0 -sdk "$SDK" -resource-dir "$RES" \
    -parse-as-library -whole-module-optimization $EVO -Xfrontend -disable-stack-protector \
    -I "$FND_DIR/include" -I "$OBJ_DIR" -I "$FND_DIR" -I "$ROOT/swift/CoreGraphics" -I "$ROOT/swift/CoreGraphics/CGGeometry" -I "$ROOT/swift/QuartzCore" \
    -I "$ROOT/swift/AppKit" -I "$ROOT/swift/SwiftUI" -I "$ROOT/swift/Metal" -I "$ROOT/swift/Observation" -I "$ROOT/swift/Combine" -I "$ROOT/swift/OSLog" -I "$ROOT/swift/UniformTypeIdentifiers" -I "$ROOT/swift/UserNotifications" -I "$ROOT/swift/Dispatch" -I "$ROOT/swift/CoreTransferable" -I "$ROOT/swift/DeveloperToolsSupport" "$@" \
    -emit-object -emit-module -emit-module-path "$dir/$name.swiftmodule" \
    -module-name "$name" -o "$OUT/$name.o" "$dir"/*.swift
  "$LD" -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup \
    -dylib -install_name "$IN" -o "$dir/lib$name.dylib" \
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
# CoreGraphics C shims (CGPathAddCurveToPoint, CGEventSource*, ...) are part of
# the dylib: relink with CoreGraphicsC.o after the Swift module build.
"${CLANG:-clang}" -target x86_64-apple-macosx26.0 -isysroot "$SDK" -c "$ROOT/swift/CoreGraphics/CoreGraphicsC.c" -o "$OUT/CoreGraphicsC.o"
"$LD" -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup \
  -dylib -install_name "$(install_name_for CoreGraphics)" -o "$ROOT/swift/CoreGraphics/libCoreGraphics.dylib" \
  "$OUT/CoreGraphics.o" "$OUT/CoreGraphicsC.o" -L "$SDK/usr/lib" -L "$RES/macosx" -L "$FND_DIR" -L "$OBJ_DIR" \
  -L "$ROOT/swift/Combine" -L "$ROOT/swift/Observation" -lSystem -lswiftCore -lObjectiveC -lFoundation
build_mod QuartzCore "$ROOT/swift/QuartzCore"
# QuartzCore C shims (CACurrentMediaTime, CATransform3D*, kCA* keys) are part
# of the dylib: relink with QuartzCoreC.o after the Swift module build.
"${CLANG:-clang}" -target x86_64-apple-macosx26.0 -isysroot "$SDK" -c "$ROOT/swift/QuartzCore/QuartzCoreC.c" -o "$OUT/QuartzCoreC.o"
"$LD" -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup \
  -dylib -install_name "$(install_name_for QuartzCore)" -o "$ROOT/swift/QuartzCore/libQuartzCore.dylib" \
  "$OUT/QuartzCore.o" "$OUT/QuartzCoreC.o" -L "$SDK/usr/lib" -L "$RES/macosx" -L "$FND_DIR" -L "$OBJ_DIR" \
  -L "$ROOT/swift/Combine" -L "$ROOT/swift/Observation" \
  -lSystem -lswiftCore -lObjectiveC -lFoundation -needed_library "$ROOT/swift/CoreGraphics/libCoreGraphics.dylib"
LINK_EXTRA="-needed_library $ROOT/swift/CoreGraphics/libCoreGraphics.dylib -needed_library $ROOT/swift/QuartzCore/libQuartzCore.dylib"
# P27.3z+22: DeveloperToolsSupport module (ImageResource/ColorResource)
DTS_DIR="$ROOT/swift/DeveloperToolsSupport"
"$SWIFTC" -target x86_64-apple-macosx26.0 -sdk "$SDK" -resource-dir "$RES" \
  -parse-as-library -whole-module-optimization -enable-library-evolution -Xfrontend -disable-stack-protector \
  -I "$FND_DIR/include" -I "$OBJ_DIR" -I "$FND_DIR" -I "$ROOT/swift/CoreGraphics/CGGeometry" \
  -emit-object -emit-module -emit-module-path "$DTS_DIR/DeveloperToolsSupport.swiftmodule" \
  -module-name DeveloperToolsSupport -o "$OUT/DeveloperToolsSupport.o" "$DTS_DIR/DeveloperToolsSupport.swift"
/usr/bin/ld64.lld -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup \
  -dylib -install_name /System/Library/Frameworks/DeveloperToolsSupport.framework/Versions/A/DeveloperToolsSupport -o "$DTS_DIR/libDeveloperToolsSupport.dylib" \
  "$OUT/DeveloperToolsSupport.o" -L "$SDK/usr/lib" -L "$RES/macosx" -L "$FND_DIR" -L "$OBJ_DIR" -lSystem -lswiftCore -lObjectiveC -lFoundation
build_mod AppKit "$ROOT/swift/AppKit"
# AppKit C shims (NSBeep, AppKitC constants, NSApp) are part of the dylib.
"${CLANG:-clang}" -target x86_64-apple-macosx26.0 -isysroot "$SDK" -c "$ROOT/swift/AppKit/AppKitC.c" -o "$OUT/AppKitC.o"
"${CLANG:-clang}" -target x86_64-apple-macosx26.0 -isysroot "$SDK" -c "$ROOT/swift/AppKit/AppKitNSApp.c" -o "$OUT/AppKitNSApp.o"
"$LD" -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup \
  -dylib -install_name "$(install_name_for AppKit)" -o "$ROOT/swift/AppKit/libAppKit.dylib" \
  "$OUT/AppKit.o" "$OUT/AppKitC.o" "$OUT/AppKitNSApp.o" -L "$SDK/usr/lib" -L "$RES/macosx" -L "$FND_DIR" -L "$OBJ_DIR" \
  -L "$ROOT/swift/Combine" -L "$ROOT/swift/Observation" -L "$ROOT/swift/CoreGraphics" -L "$ROOT/swift/QuartzCore" \
  -lSystem -lswiftCore -lObjectiveC -lFoundation -needed_library "$ROOT/swift/CoreGraphics/libCoreGraphics.dylib" -needed_library "$ROOT/swift/QuartzCore/libQuartzCore.dylib"
LINK_EXTRA=""
build_mod CoreText "$ROOT/swift/CoreText"
LINK_EXTRA="-needed_library $ROOT/swift/Observation/libObservation.dylib -needed_library $ROOT/swift/Combine/libCombine.dylib -needed_library $ROOT/swift/CoreGraphics/libCoreGraphics.dylib -needed_library $ROOT/swift/AppKit/libAppKit.dylib"
# P27.3z+4: minimal CoreTransferable module (object linked into libSwiftUI)
CT_DIR="$ROOT/swift/CoreTransferable"
EVO_CT="-enable-library-evolution"
"$SWIFTC" -target x86_64-apple-macosx26.0 -sdk "$SDK" -resource-dir "$RES" \
  -parse-as-library -whole-module-optimization $EVO_CT -Xfrontend -disable-stack-protector \
  -I "$FND_DIR/include" -I "$OBJ_DIR" -I "$FND_DIR" -I "$ROOT/swift/CoreGraphics/CGGeometry" -I "$ROOT/swift/UniformTypeIdentifiers" \
  -emit-object -emit-module -emit-module-path "$CT_DIR/CoreTransferable.swiftmodule" \
  -module-name CoreTransferable -o "$OUT/CoreTransferable.o" "$CT_DIR/CoreTransferable.swift"
build_mod SwiftUI "$ROOT/swift/SwiftUI"
# P27.3z+4: assemble Apple-ABI alias symbols for Clang-bridged types
CLANG="${CLANG:-/usr/bin/clang}"
"$CLANG" -target x86_64-apple-macosx26.0 -c "$ROOT/swift/SwiftUI/abi_aliases.s" -o "$OUT/SwiftUIAliases.o"
/usr/bin/ld64.lld -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup -dylib -install_name "$(install_name_for SwiftUI)" -o "$ROOT/swift/SwiftUI/libSwiftUI.dylib" "$OUT/SwiftUI.o" "$OUT/SwiftUIAliases.o" "$OUT/CoreTransferable.o" "$OUT/DeveloperToolsSupport.o" -L "$SDK/usr/lib" -L "$RES/macosx" -L "$FND_DIR" -L "$OBJ_DIR" -needed_library "$ROOT/swift/Observation/libObservation.dylib" -needed_library "$ROOT/swift/Combine/libCombine.dylib" -needed_library "$ROOT/swift/CoreGraphics/libCoreGraphics.dylib" -needed_library "$ROOT/swift/AppKit/libAppKit.dylib" -needed_library "$ROOT/swift/UniformTypeIdentifiers/libUniformTypeIdentifiers.dylib" -lSystem -lswiftCore -lObjectiveC -lFoundation
LINK_EXTRA=""
# Metal: Swift module + the real GLES3 backend C shim (MetalGL.c, linked in).
build_mod Metal "$ROOT/swift/Metal"
"${CLANG:-clang}" -target x86_64-apple-macosx26.0 -isysroot "$SDK" -fPIC -O1 -w -c "$ROOT/swift/Metal/MetalGL.c" -o "$OUT/MetalGL.o"
"$LD" -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup \
  -dylib -install_name "$(install_name_for Metal)" -o "$ROOT/swift/Metal/libMetal.dylib" \
  "$OUT/Metal.o" "$OUT/MetalGL.o" -L "$SDK/usr/lib" -L "$RES/macosx" -L "$FND_DIR" -L "$OBJ_DIR" \
  -L "$ROOT/swift/Combine" -L "$ROOT/swift/Observation" -L "$ROOT/swift/CoreGraphics" -L "$ROOT/swift/QuartzCore" -L "$ROOT/swift/AppKit" \
  -lSystem -lswiftCore -lObjectiveC -lFoundation -needed_library "$ROOT/swift/CoreGraphics/libCoreGraphics.dylib" -needed_library "$ROOT/swift/QuartzCore/libQuartzCore.dylib" -needed_library "$ROOT/swift/AppKit/libAppKit.dylib"
echo "[ui] built"
