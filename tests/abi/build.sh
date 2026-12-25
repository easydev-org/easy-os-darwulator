#!/usr/bin/env bash
# Build the P15 ABI test Mach-Os with the Apple SDK (clang, Apple headers,
# Apple Foundation.framework tbd) and our Foundation/Swift module.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
SDK="${MACOSX_SDK:-/root/work/sdk/MacOSX.sdk}"
RES="${SWIFT_RESOURCE_DIR:-/root/work/swift-osx/usr/lib/swift}"
SWIFTC="${SWIFTC:-/root/work/swift-toolchain/usr/bin/swiftc}"
CLANG="${CLANG:-/usr/bin/clang}"
LD="${LD64_LLD:-/usr/bin/ld64.lld}"
cd "$ROOT"
build_objc() {
  src="$1"; out="$2"
  "$CLANG" -target x86_64-apple-macosx26.0 -isysroot "$SDK" \
    -F"$SDK/System/Library/Frameworks" -fobjc-arc -fobjc-exceptions \
    -c "$src" -o "$out.o"
  "$LD" -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup \
    -o "$out" "$out.o" -L "$SDK/usr/lib" -L "$RES/macosx" \
    -F"$SDK/System/Library/Frameworks" -framework Foundation -lSystem
}
build_objc "$HERE/objc_exc.m" "$HERE/objc_exc.macho"
build_objc "$HERE/pthread.m" "$HERE/pthread.macho"
build_objc "$HERE/dl.m" "$HERE/dl.macho"
"$SWIFTC" -target x86_64-apple-macosx26.0 -sdk "$SDK" -resource-dir "$RES" \
  -I swift/ObjectiveC -I swift/Foundation -I swift/Foundation/include -I swift/CoreTransferable -I swift/DeveloperToolsSupport \
  -emit-object -o "$HERE/abi_probe.o" "$HERE/abi_probe.swift"
"$LD" -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup \
  -o "$HERE/abi_probe.macho" "$HERE/abi_probe.o" \
  -L "$SDK/usr/lib" -L "$RES/macosx" -L swift/Foundation -L swift/ObjectiveC \
  -lFoundation -lObjectiveC -lSystem -lswiftCore
echo built
