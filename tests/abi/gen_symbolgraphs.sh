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
    -I swift/AppKit -I swift/SwiftUI -I swift/Metal -I swift/Observation -I swift/CoreText -I swift/CoreTransferable -I swift/DeveloperToolsSupport \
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
    # For SwiftUI only, move protocol-extension synthesized duplicates into a
    # compact gzip sidecar (keeps the checked-in graph small while conformance
    # still sees them); other modules keep the full graph.
    if os.path.basename(p) == "SwiftUI.symbols.json":
        import gzip
        synth = []
        real = []
        for s in d.get("symbols", []):
            if "::SYNTHESIZED::" in s.get("identifier", {}).get("precise", ""):
                synth.append({
                    "identifier": {"precise": s["identifier"]["precise"]},
                    "pathComponents": s.get("pathComponents", []),
                    "declarationFragments": s.get("declarationFragments", []),
                })
            else:
                real.append(s)
        d["symbols"] = real
        d["relationships"] = [r for r in d.get("relationships", []) if "::SYNTHESIZED::" not in str(r)]
        with gzip.open(os.path.join(out, "SwiftUI.synthesized.json.gz"), "wt") as f:
            json.dump({"symbols": synth}, f, separators=(",", ":"))
    json.dump(d, open(p, "w"), separators=(",", ":"))
PY2
