#!/usr/bin/env bash
# Generate Swift symbol graphs for each of our modules into
# tests/abi/symbolgraphs/<Module>.symbols.json.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
TOOL="${SWIFTC:-/root/work/swift-toolchain/usr/bin/swiftc}"
SG="$(dirname "$TOOL")/swift-symbolgraph-extract"
SDK="${MACOSX_SDK:-/root/work/sdk/MacOSX.sdk}"
RES="${SWIFT_RESOURCE_DIR:-/root/work/swift-osx/usr/lib/swift}"
OUT="$HERE/symbolgraphs"
mkdir -p "$OUT"
cd "$ROOT"
for m in ObjectiveC Observation Combine OSLog UniformTypeIdentifiers UserNotifications CoreGraphics QuartzCore CoreText Foundation AppKit SwiftUI Metal; do
  d="swift/$m"
  "$SG" -module-name "$m" -I "$d" -I swift/ObjectiveC -I swift/Foundation \
    -I swift/Combine -I swift/OSLog -I swift/UniformTypeIdentifiers -I swift/UserNotifications \
    -I swift/Foundation/include -I swift/CoreGraphics -I swift/QuartzCore \
    -I swift/AppKit -I swift/SwiftUI -I swift/Metal -I swift/Observation -I swift/CoreText \
    -resource-dir "$RES" -sdk "$SDK" -target x86_64-apple-macosx26.0 \
    -output-dir "$OUT" >/dev/null 2>&1 || echo "warn: $m symbolgraph failed"
done
ls "$OUT"
