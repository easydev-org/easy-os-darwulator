#!/usr/bin/env bash
# Build the darwulator Foundation module (libFoundation.dylib + Foundation.swiftmodule)
# from swift/Foundation/*.swift.
#
# Requires: a Swift 6.x cross-compiler targeting x86_64-apple-macosx26.0
#           (SWIFTC, default /root/work/swift-toolchain/usr/bin/swiftc),
#           the macOS stdlib resource dir (SWIFT_RESOURCE_DIR),
#           the ld64.lld linker (LD64_LLD, default /usr/bin/ld64.lld) and
#           the Foundation module include dir (swift/Foundation/include, which
#           has Foundation/Foundation.h + module.modulemap with the ObjC root
#           class declaration)
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
SWIFTC="${SWIFTC:-/root/work/swift-toolchain/usr/bin/swiftc}"
RES="${SWIFT_RESOURCE_DIR:-/root/work/swift-osx/payload/usr/lib/swift}"
LD="${LD64_LLD:-/usr/bin/ld64.lld}"
INC="$HERE/include"
OBJ_DIR="$(cd "$HERE/../ObjectiveC" && pwd)"
SDK="${MACOSX_SDK:-/root/work/sdk/MacOSX.sdk}"
# NOTE: -disable-stack-protector works around a Swift 6.3.3 x86_64 cross-compile
# issue where the stack canary slot (-0x10(%rbp)) overlaps an
# Optional<(NSRange, NSDictionary)> temporary in NSAttributedString
# enumerateAttributes/enumerateAttribute, causing a spurious ___stack_chk_fail.
OUT="$HERE/build"
mkdir -p "$OUT"
"$SWIFTC" -target x86_64-apple-macosx26.0 -sdk "$SDK" -resource-dir "$RES" \
  -parse-as-library -I "$OBJ_DIR" \
  -emit-object -emit-module -emit-module-path "$OBJ_DIR/ObjectiveC.swiftmodule" \
  -module-name ObjectiveC -o "$OUT/ObjectiveC.o" "$OBJ_DIR/ObjectiveC.swift"
"$LD" -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup \
  -dylib -install_name /usr/lib/swift/libswiftObjectiveC.dylib -o "$OBJ_DIR/libObjectiveC.dylib" \
  "$OUT/ObjectiveC.o" -L "$SDK/usr/lib" -L "$RES/macosx" -lSystem -lswiftCore
cp "$OBJ_DIR/ObjectiveC.swiftmodule" "$HERE/../ObjectiveC/ObjectiveC.swiftmodule" 2>/dev/null || true
"$SWIFTC" -target x86_64-apple-macosx26.0 -sdk "$SDK" -resource-dir "$RES" \
  -parse-as-library -whole-module-optimization -enable-library-evolution -Xfrontend -disable-stack-protector -I "$INC" -I "$HERE" -I "$OBJ_DIR" -I "$HERE/../Combine" -I "$HERE/../CoreGraphics/CGGeometry" \
  -emit-object -emit-module -emit-module-path "$OUT/Foundation.swiftmodule" \
  -module-name Foundation -o "$OUT/Foundation.o" "$HERE/Foundation.swift" "$HERE/FoundationP21.swift" "$HERE/FoundationP22.swift" "$HERE/FoundationP22RunLoop.swift" "$HERE/FoundationSurfaceP28.swift" "$HERE/FoundationCollectionsP28.swift" "$HERE/FoundationP34.swift" "$HERE/FoundationXPC.swift" "$HERE/FoundationFileCoord.swift" \
  "$HERE"/vendor/*.swift "$HERE/FoundationBridgeP40.swift"
# Foundation global string constants (NSKeyValueChangeNewKey, ...) as real
# ObjC-visible data symbols.
CLANG="${CLANG:-/usr/bin/clang}"
"$CLANG" -target x86_64-apple-macosx26.0 -isysroot "$SDK" -c "$HERE/FoundationConstC.c" -o "$OUT/FoundationConstC.o"
"$CLANG" -target x86_64-apple-macosx26.0 -isysroot "$SDK" -c "$HERE/FoundationC.c" -o "$OUT/FoundationC.o"
"$CLANG" -target x86_64-apple-macosx26.0 -isysroot "$SDK" -c "$HERE/FoundationAppleStubs.c" -o "$OUT/FoundationAppleStubs.o"
"$LD" -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup \
  -dylib -install_name /usr/lib/swift/libswiftFoundation.dylib -o "$HERE/libFoundation.dylib" \
  "$OUT/Foundation.o" "$HERE/../CoreFoundation/CoreFoundation.o" "$OUT/FoundationConstC.o" "$OUT/FoundationC.o" "$OUT/FoundationAppleStubs.o" -L "$SDK/usr/lib" -L "$RES/macosx" -L "$OBJ_DIR" -L "$HERE/../Combine" -needed_library "$HERE/../Combine/libCombine.dylib" -lSystem -lswiftCore -lObjectiveC
cp "$OUT/Foundation.swiftmodule" "$HERE/Foundation.swiftmodule"
# P27.3z+4: Apple-ABI name aliases (Clang-bridged type names)
if [ -f "$HERE/abi_aliases.s" ]; then
  CLANG="${CLANG:-/usr/bin/clang}"
  "$CLANG" -target x86_64-apple-macosx26.0 -c "$HERE/abi_aliases.s" -o "$OUT/FoundationAliases.o"
  "$LD" -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup \
    -dylib -install_name /usr/lib/swift/libswiftFoundation.dylib -o "$HERE/libFoundation.dylib" \
    "$OUT/Foundation.o" "$HERE/../CoreFoundation/CoreFoundation.o" "$OUT/FoundationAliases.o" "$OUT/FoundationConstC.o" "$OUT/FoundationC.o" "$OUT/FoundationAppleStubs.o" -L "$SDK/usr/lib" -L "$RES/macosx" -L "$OBJ_DIR" -L "$HERE/../Combine" -needed_library "$HERE/../Combine/libCombine.dylib" -lSystem -lswiftCore -lObjectiveC
fi
echo "built $HERE/libFoundation.dylib"
