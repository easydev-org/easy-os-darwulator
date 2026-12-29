#!/usr/bin/env bash
# Build the SwiftUI render probe twice:
#   build/apple/probe  — Apple SDK Mach-O (x86_64-apple-macosx14.0)
#   build/ours/probe   — our-SDK Mach-O (runs on darwulator-rt)
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
SDK="${MACOSX_SDK:-/root/work/sdk/MacOSX.sdk}"
SDK15="${MACOSX_SDK15:-/root/work/sdk/MacOSX15.0.sdk}"
RES="${SWIFT_RESOURCE_DIR:-/root/work/swift-osx/usr/lib/swift}"
SWIFTC="${SWIFTC:-/root/work/swift-toolchain/usr/bin/swiftc}"
CLANG="${CLANG:-/root/work/swift-toolchain/usr/bin/clang}"
LD="${LD64_LLD:-/usr/bin/ld64.lld}"
mkdir -p "$HERE/build/apple" "$HERE/build/ours"

# Apple build: compile against the 15.0 SDK swiftmodules; link against the
# 15.0 SDK tbds so it runs against real macOS system frameworks.
"$SWIFTC" -target x86_64-apple-macosx14.0 -sdk "$SDK15" -resource-dir "$RES" \
  -parse-as-library -O -c "$HERE/probe.swift" -o "$HERE/build/apple/probe.o"
"$CLANG" -target x86_64-apple-macosx14.0 -isysroot "$SDK15" -c "$HERE/probe_io.c" -o "$HERE/build/apple/probe_io.o"
"$LD" -arch x86_64 -platform_version macos 14.0 14.0 \
  -o "$HERE/build/apple/probe" "$HERE/build/apple/probe.o" "$HERE/build/apple/probe_io.o" \
  -L "$SDK15/usr/lib" -L "$SDK15/usr/lib/swift" \
  -F "$SDK15/System/Library/Frameworks" \
  -framework Foundation -framework SwiftUI -framework AppKit -lswiftCore -lSystem

# Our build: compile against our SwiftUI / Foundation modules.
MODS="Foundation ObjectiveC CoreGraphics QuartzCore AppKit SwiftUI Observation Metal Combine OSLog UniformTypeIdentifiers UserNotifications Dispatch"
INC=""
for d in $MODS; do INC="$INC -I $ROOT/swift/$d"; done
INC="$INC -I $ROOT/swift/Foundation/include -I $ROOT/swift/CoreTransferable -I $ROOT/swift/DeveloperToolsSupport"
"$SWIFTC" -target x86_64-apple-macosx26.0 -sdk "$SDK" -resource-dir "$RES" \
  -parse-as-library -Onone $INC -emit-object -o "$HERE/build/ours/probe.o" "$HERE/probe.swift"
"$CLANG" -target x86_64-apple-macosx26.0 -isysroot "$SDK" -c "$HERE/probe_io.c" -o "$HERE/build/ours/probe_io.o"
LNK=""
for d in $MODS; do LNK="$LNK -L $ROOT/swift/$d"; done
LLIB=""
for d in $MODS; do LLIB="$LLIB -l$d"; done
"$LD" -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup \
  -o "$HERE/build/ours/probe" "$HERE/build/ours/probe.o" "$HERE/build/ours/probe_io.o" \
  $LNK $LLIB -L "$SDK/usr/lib" -L "$RES/macosx" -lSystem -lswiftCore
echo "swiftui_vm build ok"
