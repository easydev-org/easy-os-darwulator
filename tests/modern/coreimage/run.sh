#!/usr/bin/env bash
# P3.6 CoreImage gate: real RGBA8 pixel pipeline — CIImage from CGImage,
# CIColorMatrix, CIColorControls (saturation/brightness), CIGaussianBlur,
# CISourceOverCompositing, crop, affine transform, CIContext createCGImage:
# fromRect: back to CGImage; unknown filter returns nil.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
out="$(TZ=UTC DW_CI_OUT="${TMPDIR:-/tmp}/dw_ci_probe" DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
rm -f "${TMPDIR:-/tmp}/dw_ci_probe.png" "${TMPDIR:-/tmp}/dw_ci_probe.jpg"
printf '%s\n' "$out"
want="$(cat <<'EXP'
image=extent=4x2
matrix=red=128,0,0,255 blue=0,0,255,255
controls=gray=1 red=76 blue=29
bright=blue=128,128,255
blur=edge=red179 blue179
crop=size=2x2 red=255
transform=size=8x4
composite=red=127,64,0,255
unknown=nil
invert=red=0,255,255
sepia=red=100,89,69
exposure=red=255,0,0
hue=red=254,254,254
posterize=red=0,0,0
mono=red=111,84,139
write=png=1 magic=1 bytes=102 jpeg=1 magicj=1
init=4x2
orient=2x4
alpha=4x2
clampblur=4x2
initcolor=1x1
CI_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_COREIMAGE_PASS"; else echo "MODERN_COREIMAGE_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
