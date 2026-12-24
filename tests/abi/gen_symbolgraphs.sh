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

# Minify symbol graph JSON to keep repository size manageable (SwiftUI has >50k symbols).
python3 - "$OUT" <<"PY2"
import json, glob, os, sys
out = sys.argv[1]
for p in glob.glob(os.path.join(out, "*.json")):
    d = json.load(open(p))
    # For SwiftUI only, drop protocol-extension synthesized duplicates (keeps the
    # large graph small); other modules keep the full graph for conformance.
    if os.path.basename(p) == "SwiftUI.symbols.json":
        d["symbols"] = [s for s in d.get("symbols", []) if "::SYNTHESIZED::" not in s.get("identifier", {}).get("precise", "")]
        d["relationships"] = [r for r in d.get("relationships", []) if "::SYNTHESIZED::" not in str(r)]
    json.dump(d, open(p, "w"), separators=(",", ":"))
PY2
