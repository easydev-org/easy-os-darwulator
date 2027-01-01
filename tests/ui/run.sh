#!/usr/bin/env bash
# Phase 2: CoreGraphics geometry/context recording, QuartzCore CALayer tree,
# AppKit NSColor/NSFont/NSWindow/NSView hit-testing/NSButton target-action/
# NSAlert, SwiftUI Views + @State/@Binding/Font/Color + ViewBuilder/ForEach/
# conditional rendering + App/Scene -> NSWindow rendering (headless).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
cg1=10.0,110.0,45.0,100.0x50.0 empty=false
cg2=true 50.0,60.0 true false
cg3=10.0,0.0,140.0,100.0 inset=90.0x40.0
cg4=2.0,2.0,5.0,7.0 false true
cgctx=setFillColor,fill,setStrokeColor,setLineWidth,stroke,saveGState,translate,restoreGState w=200 lw=3.0
cgcolor=[0.5,1.0] a=1.0
layer=1 true 8 saveGState,setFillColor,fill,saveGState,setFillColor,fill,restoreGState,restoreGState
layer2=0 true
nscolor=8040ff 0.5 0.5
nsfont=20.0 41.552734375 bold=true
nswin=Test 1 1 10 hit=true
nsbtn=Go 2
nsalert=Hi 1 1
sui1=ab ff3b30 1a334d
sui2=42 42 22.0 bold
sui3=nodes>0=true texts=Hello SwiftUI|count=0|Increment|zero works=Increment ops=17
sui4=true frames=16
sui5=true true ops2=true
sui6=WindowGroup Demo root=VStack texts=Root
sui7=Demo 2 Root,Tap
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE2_UI_PASS"; else echo "PHASE2_UI_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
