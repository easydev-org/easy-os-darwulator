#!/usr/bin/env bash
# Build the minimal Swift CoreFoundation overlay module (libCoreFoundation.dylib)
# from swift/CoreFoundation/*.swift.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
SWIFTC="${SWIFTC:-/root/work/swift-toolchain/usr/bin/swiftc}"
RES="${SWIFT_RESOURCE_DIR:-/root/work/swift-osx/payload/usr/lib/swift}"
LD="${LD64_LLD:-/usr/bin/ld64.lld}"
SDK="${MACOSX_SDK:-/root/work/sdk/MacOSX.sdk}"
"$SWIFTC" -target x86_64-apple-macosx26.0 -sdk "$SDK" -resource-dir "$RES" \
  -parse-as-library -whole-module-optimization -Xfrontend -disable-stack-protector \
  -emit-object -emit-module -emit-module-path "$HERE/CoreFoundation/CoreFoundation.swiftmodule" \
  -module-name CoreFoundation -o "$HERE/CoreFoundation/CoreFoundation.o" "$HERE/CoreFoundation/CoreFoundation.swift"
"$LD" -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup \
  -dylib -install_name /System/Library/Frameworks/CoreFoundation.framework/Versions/A/CoreFoundation \
  -o "$HERE/CoreFoundation/libCoreFoundation.dylib" "$HERE/CoreFoundation/CoreFoundation.o" \
  -L "$SDK/usr/lib" -L "$RES/macosx" -lSystem -lswiftCore
echo "built $HERE/libCoreFoundation.dylib"
