#!/usr/bin/env bash
# Phase 9/10: rasterizer quality (anti-aliasing, path clip, images/PNG,
# NSImage/NSImageView, List separators, ScrollView clipping, shadow) and
# AppKit/SwiftUI breadth (traffic-light standardWindowButton, NavigationSplitView,
# TabView selection, Canvas, Layout protocol/HStackLayout, Image(CGImage)).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/p9.swift.macho" 2>/dev/null)"
out10="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/p10.swift.macho" 2>/dev/null | grep -v '^layout_dbg')"
printf '%s\n%s\n' "$out" "$out10"
want="$(cat <<'EXP'
aa=edge=128,0,0,128 inner=255,255 out=0
ellipse=center=255,255 edge=255,255 out=0
image=tl=255,0,0 tr=0,255,0 bl=0,0,255 br=255,255,0
png=size=2x2 px0=255,0,0 px3=255,255,0
nsimage_draw=255,0,0,255 ops=["drawPixels"]
list=texts=row0,row1,row2 fills=3
list_bg=164,164,164,255
scroll=255,59,48 40,205,65 ops=true
shadow=alpha=true fills=3
round=corner=0,0 mid=255,255 ops=["saveGState", "beginPath", "moveTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "addLineTo", "closePath", "clip", "setFillColor", "fill", "restoreGState"]
traffic=// frames=8,98 actions=_trafficClose:,_trafficMiniaturize:,_trafficZoom:
P9_TEST_DONE
split=texts=Sidebar,Item 1,Detail sidebar_bg=240,240,240
tab1=Tab1
canvas=left=255,0,0 right=0,0,255
layout=255,59,48 40,205,65 0,122,255
traffic_close=visible=0
imageview=0,255,0,255
P10_TEST_DONE
EXP
)"
if [ "$(printf '%s\n%s\n' "$out" "$out10")" = "$want" ]; then echo "PHASE9_P10_PASS"; else echo "PHASE9_P10_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n%s\n' "$out" "$out10") || true; exit 1; fi
