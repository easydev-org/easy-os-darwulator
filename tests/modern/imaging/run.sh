#!/usr/bin/env bash
# P2.1 imaging gate: CoreGraphics rasterization (CGContext fills ->
# makeImage -> RGBA pixels, draw into a second context, raw CGImage) and
# the ImageIO C surface (PNG decode/encode round trip + GIF decode).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
export DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}"
out="$(TZ=UTC timeout 20 ./target/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
ctx=w=8 h=6 bytes=192 left=255,0,0,255 right=0,0,255,255
draw=left=255,0,0,255 right=0,0,255,255
raw=w=2 h=2 px=0,255,0,255
IMAGING_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_IMAGING_PASS"; else echo "MODERN_IMAGING_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
out2="$(TZ=UTC timeout 20 ./target/release/darwulator-rt "$HERE/imageio.macho" 2>/dev/null)"
printf '%s\n' "$out2"
want2="$(cat <<'EXP'
src=count=1 status=0
png=decode=1x1 bpp=32 bpr=4
png=encode=ok=1 bytes=73
png=roundtrip=1x1
gif=decode=2x2
IMAGING_C_PROBE_DONE
EXP
)"
if [ "$out2" = "$want2" ]; then echo "MODERN_IMAGEIO_PASS"; else echo "MODERN_IMAGEIO_FAIL"; diff <(printf '%s\n' "$want2") <(printf '%s\n' "$out2") || true; exit 1; fi
