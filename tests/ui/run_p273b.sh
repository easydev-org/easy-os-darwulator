#!/usr/bin/env bash
# P27.3z+19: real modifier/rendering behaviour (filters/blur/mask/groups,
# truncation & minimumScaleFactor & italic, container/safe-area layout,
# SystemFormatStyle algorithms, Image(size:renderer:)).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
cargo build --release -q 2>/dev/null
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 30 ./target/release/darwulator-rt "$HERE/p273b.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
filter=blurEdge=true blurCenter=true invert=true gray=true mul=true bri=true
filter=stats=[3.0] effects=["brightness", "colorInvert", "colorMultiply", "contrast", "grayscale", "hueRotation", "saturation"] filters=8
group=draw=1 comp=1 masks=0 ops=true
mask=in=true out=true
textfit=labels=["Hell…", "…orld", "H…ld", "WWWW", "It"]
textfit=tail=true head=true mid=true
textfit=scale=true italic=1 skew=true
contain=frames=A:34,7,11,22|B:34,38,11,22
sysfmt=−1m 1:05.00 0:01:05
sysfmt=in=60 -1 1
spatial=count=0 empty=true gesture=true
binddiff=1
imgrender=4x4 px=true
align=overlay=true red=true bg=true bgclear=true z=true
aspect=fit=true scaled=true
P273B_TEST_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE27_SWIFTUI_BEHAVIOR_PASS"; else echo "PHASE27_SWIFTUI_BEHAVIOR_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
