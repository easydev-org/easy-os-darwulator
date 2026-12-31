#!/usr/bin/env bash
# P3.6 CoreImage gate: real RGBA8 pixel pipeline — CIImage from CGImage,
# CIColorMatrix, CIColorControls (saturation/brightness), CIGaussianBlur,
# CISourceOverCompositing, crop, affine transform, CIContext createCGImage:
# fromRect: back to CGImage; unknown filter returns nil.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./target/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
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
CI_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_COREIMAGE_PASS"; else echo "MODERN_COREIMAGE_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
