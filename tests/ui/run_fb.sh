#!/usr/bin/env bash
# Phase 6: SwiftUI/AppKit -> CGContext -> software rasterizer -> framebuffer
# (/dev/fb0 or a regular file) with pixel readback verification.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
FB="${DW_FB_FILE:-${TMPDIR:-/tmp}/dw_fb_test.bin}"
rm -f "$FB"
out="$(DW_FB_PATH="$FB" DW_FB_W=200 DW_FB_H=140 TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/fb.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
render=200x140 ops=17 texts=Hello Framebuffer|count=3|Tap|Second line
raster_bg=26,51,102,255
raster_has_color=true
fb=200x140 bpp=32 line=800
present=true
read_corner=26,51,102
fb_swatches=red:true green:false
fb_appkit=true 0,255,0
dbuf=pending=true unchanged=true dirty=200x140
dbuf2=swap=true magenta=255,0,255 swaps=3 bytes=112000
dbuf3=corner=0,255,255 other=255,0,255 bytes=800 full=112000
FB_TEST_DONE
EXP
)"
if [ "$out" = "$want" ] && [ -s "$FB" ]; then echo "PHASE6_FB_PASS"; else echo "PHASE6_FB_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
