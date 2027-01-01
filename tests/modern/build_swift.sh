#!/usr/bin/env bash
# Build a Swift probe (tests/modern/<stream>/probe.swift) into a Mach-O that
# runs on darwulator-rt against our Swift modules.
# Usage: build_swift.sh <src.swift> <out.macho>
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
SDK="${MACOSX_SDK:-/root/work/sdk/MacOSX.sdk}"
RES="${SWIFT_RESOURCE_DIR:-/root/work/swift-osx/usr/lib/swift}"
SWIFTC="${SWIFTC:-/root/work/swift-toolchain/usr/bin/swiftc}"
LD="${LD64_LLD:-/usr/bin/ld64.lld}"
src="$1"; out="$2"; obj="${out%.macho}.o"
"$SWIFTC" -target x86_64-apple-macosx26.0 -sdk "$SDK" -resource-dir "$RES" \
  -parse-as-library \
  -I swift/ObjectiveC -I swift/Foundation -I swift/Foundation/include \
  -I swift/CoreGraphics -I swift/CoreGraphics/CGGeometry -I swift/AppKit \
  -I swift/Combine -I swift/Observation -I swift/Dispatch -I swift/OSLog \
  -I swift/UniformTypeIdentifiers -I swift/UserNotifications \
  -I swift/CoreTransferable -I swift/DeveloperToolsSupport \
  -I swift/QuartzCore -I swift/Metal -I swift/SwiftUI -I swift/CoreText \
  -I swift/CryptoKit -I swift/ServiceManagement \
  -emit-object -o "$obj" "$src"
"$LD" -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup \
  -o "$out" "$obj" \
  -L "$SDK/usr/lib" -L "$RES/macosx" \
  -L swift/Foundation -L swift/ObjectiveC -L swift/AppKit -L swift/CoreGraphics \
  -L swift/Combine -L swift/Observation -L swift/QuartzCore -L swift/SwiftUI \
  -L swift/Dispatch -L swift/Metal -L swift/CoreText \
  -L swift/CryptoKit -L swift/ServiceManagement \
  -F "$SDK/System/Library/Frameworks" \
  -framework ImageIO -framework Security -framework CoreServices \
  -framework CFNetwork -framework CoreFoundation \
  -lFoundation -lObjectiveC -lAppKit -lDispatch -lSwiftUI -lObservation \
  -lCombine -lCoreGraphics -lQuartzCore -lMetal -lCoreText -lCryptoKit -lServiceManagement -lSystem -lswiftCore
rm -f "$obj"
