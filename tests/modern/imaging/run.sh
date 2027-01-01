#!/usr/bin/env bash
# P2.1 imaging gate: CoreGraphics rasterization (CGContext fills ->
# makeImage -> RGBA pixels, draw into a second context, raw CGImage) and
# the ImageIO C surface (PNG decode/encode round trip + GIF decode).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
export DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}"
out="$(TZ=UTC timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
ctx=w=8 h=6 bytes=192 left=255,0,0,255 right=0,0,255,255
draw=left=255,0,0,255 right=0,0,255,255
raw=w=2 h=2 px=0,255,0,255
ct=glyphs=5 width=81 asc=29 ink=true bbox=true
ctframe=lines=true origins=7 ink=true
rep=tiff=true magic=1 rt=1 2x2 g=255 png=true jpeg=1 rgb=true
nsimg=tiff=true rt=1 4x4
nsimg2=focus=true 8x6 px=192 data=true reps=1 best=true template=true name=dwtest set=true
cgextra=curve=true cmyk=true fill=2 stroke=true shadow=true rule=true
cgextra2=shading=true font=true glyphs=true segs=2 cp=7,8
IMAGING_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_IMAGING_PASS"; else echo "MODERN_IMAGING_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
out2="$(TZ=UTC timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/imageio.macho" 2>/dev/null)"
printf '%s\n' "$out2"
# libjpeg's encoder output size varies a few bytes run-to-run (internal
# non-determinism); normalise the JPEG byte count before comparing.
out2="$(printf '%s\n' "$out2" | sed -E 's/^(jpeg=encode=ok=1 bytes=)[0-9]+/\1N/; s/^(webp=encode=ok=1 magic=1 vib=1 bytes=)[0-9]+/\1N/; s/^(heic=encode=ok=1 bytes=)[0-9]+/\1N/; s/^(dest=lo=)[0-9]+ hi=[0-9]+/\1N hi=N/')"
want2="$(cat <<'EXP'
src=count=1 status=0
png=decode=1x1 bpp=32 bpr=4
png=encode=ok=1 bytes=73
png=roundtrip=1x1
gif=decode=2x2
png42=decode=4x2
bmp=encode=ok=1 bytes=78 roundtrip=4x2 pixels=1x1->pngok=1
jpeg=encode=ok=1 bytes=N roundtrip=4x2
webp=encode=ok=1 magic=1 vib=1 bytes=N roundtrip=4x2
heic=encode=ok=1 bytes=N ftyp=1 png=0
ico=decode=1x1
props=w=4 h=2
thumb=1 1x1
dest=lo=N hi=N copy=1
props2=fs=1 orient=1 pngdepth=8 alpha=1 types=7 inc=4x2
IMAGING_C_PROBE_DONE
EXP
)"
if [ "$out2" = "$want2" ]; then echo "MODERN_IMAGEIO_PASS"; else echo "MODERN_IMAGEIO_FAIL"; diff <(printf '%s\n' "$want2") <(printf '%s\n' "$out2") || true; exit 1; fi
