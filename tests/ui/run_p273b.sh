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
filter=blurEdge=true blurCenter=true invert=false gray=false mul=false bri=true
filter=stats=[3.0] effects=["brightness", "colorInvert", "colorMultiply", "contrast", "grayscale", "hueRotation", "saturation"] filters=8
group=draw=1 comp=1 masks=0 ops=true
mask=in=true out=true
textfit=labels=["Hello…", "…orld", "He…rld", "WWWW", "It"]
textfit=tail=true head=true mid=true
textfit=scale=true italic=1 skew=true
contain=frames=A:35,14,8,15|B:36,38,7,15
sysfmt=−1m 1:05.00 0:01:05
sysfmt=in=60 -1 1
spatial=count=0 empty=true gesture=true
binddiff=1
imgrender=4x4 px=false
align=overlay=true red=false bg=false bgclear=true z=false
aspect=fit=true scaled=true
P273B_TEST_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE27_SWIFTUI_BEHAVIOR_PASS"; else echo "PHASE27_SWIFTUI_BEHAVIOR_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
