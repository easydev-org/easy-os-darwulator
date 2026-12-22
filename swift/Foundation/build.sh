#!/usr/bin/env bash
# Build the darwulator Foundation module (libFoundation.dylib + Foundation.swiftmodule)
# from swift/Foundation/*.swift.
#
# Requires: a Swift 6.x cross-compiler targeting x86_64-apple-macosx26.0
#           (SWIFTC, default /root/work/swift-toolchain/usr/bin/swiftc),
#           the macOS stdlib resource dir (SWIFT_RESOURCE_DIR),
#           the ld64.lld linker (LD64_LLD, default /usr/bin/ld64.lld) and
#           the ObjC root-class header shim directory (OBJC_SHIM, default
#           /root/work/t/fnd) used by `import Foundation`'s C module.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
SWIFTC="${SWIFTC:-/root/work/swift-toolchain/usr/bin/swiftc}"
RES="${SWIFT_RESOURCE_DIR:-/root/work/swift-osx/payload/usr/lib/swift}"
LD="${LD64_LLD:-/usr/bin/ld64.lld}"
OBJC_SHIM="${OBJC_SHIM:-/root/work/t/fnd}"
SDK="${MACOSX_SDK:-/root/work/sdk/MacOSX.sdk}"
OUT="$HERE/build"
mkdir -p "$OUT"
"$SWIFTC" -target x86_64-apple-macosx26.0 -sdk "$SDK" -resource-dir "$RES" \
  -parse-as-library -I "$OBJC_SHIM" -I "$HERE" \
  -emit-object -emit-module -emit-module-path "$OUT/Foundation.swiftmodule" \
  -module-name Foundation -o "$OUT/Foundation.o" "$HERE/Foundation.swift"
"$LD" -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup \
  -dylib -install_name @rpath/libFoundation.dylib -o "$HERE/libFoundation.dylib" \
  "$OUT/Foundation.o" -L "$SDK/usr/lib" -L "$RES/macosx" -lSystem -lswiftCore
cp "$OUT/Foundation.swiftmodule" "$HERE/Foundation.swiftmodule"
echo "built $HERE/libFoundation.dylib"
