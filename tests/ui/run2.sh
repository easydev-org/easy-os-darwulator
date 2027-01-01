#!/usr/bin/env bash
# Phase 5: AppKit event loop/responder chain/delegates/controls/Auto Layout/
# NSBezierPath/NSAttributedString + SwiftUI real layout engine (measure+place),
# shapes/gradients, modifiers, ViewModifier, PreferenceKey, NavigationStack,
# Sheet/Alert, @Observable (Observation), Environment, @State-driven AppKit
# tree actions, animations/transitions.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app2.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
color1=00ffff 0.5 1.0 1.0
color2=800080 hl=bfbfbf sh=404040
color3=1.0,0.584,0.0,1.0 count=4 cs=sRGB
font1=15.46875 -3.375 1.6 11.2 8.0 20.44375
font2=36.9765625x20.44375 max=13.71875 mono=.SFNS-Mono
ev1=1 true didBecomeKey true
ev2=down@20,20,up,move,scroll,key:x firstResponder=true
ev3=child parent
ev4=1
ev5=true didBecomeKey,didResignKey,shouldClose,didResize,shouldClose,willClose false
ev6=true menu items=1 title=Save
ev7=1 menu,action,tap switch=1
ev8=ab val=0.0
ctl1=1.0 3 C 40.0 hello
stack=0:50,60:100,170:30
stack2=[50, 50]
autolayout=20.0,30.0,100.0,50.0 175.0,140.0,50.0,20.0
draw1=12 text=true bg=true
draw2=72.90625x20.44375 ops=["drawAttributedText"] label=Attributed
alert=Title 2 1 wc=true
app=didFinish,willTerminate
layout1=root=0,0,300,400
layout2=12,63.5,41.5,33|12,106.5,95,40|12,156.5,100,50|12,216.5,276,120
layout3=12,116.5,20,20|38,106.5,30,40|74,118.5,33,16
layout4=12,156.5,100,50|12,156.5,54.5,24
layout6=139.9,216.5,20.1,16|150,240.5,0,72|128.2,320.5,43.7,16
layout5=8,40,50,20|68,40,30,20|108,50,134,0|252,40,40,20
list=one,#3,two,#3,three,#5 frames=true
geo=w=240,h=120
grid=r1c1,r1c2,r2c1,r2c2 rows=0,17,200,18|0,41,200,22
shapes=5 grad=2 ops=beginPath,moveTo,addLineTo,addLineTo,addLineTo,closePath,setFillColor,fillPath,beginPath,moveTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,closePath,setFillColor,fillPath,beginPath,moveTo,addCurve,addCurve,addCurve,addCurve,closePath,setStrokeColor,setLineWidth,strokePath,beginPath,moveTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,addLineTo,closePath,setFillColor,fillPath,beginPath,moveTo,addCurve,addCurve,addCurve,addCurve,closePath,setFillColor,fillPath,saveGState,clip,linearGradient,restoreGState,saveGState,clip,radialGradient,restoreGState
mods=texts=Box,Shadowed,Moved,Clipped,Opacity,Overlay,!,Z rounded=true stroke=true clip=true alpha=true
pref=PreferenceKeyMax,PreferenceKeyMax value=PreferenceKeyMax=5
nav1=Root,Go buttons=Go path=
nav2=btn=Go path=detail texts=Detail:detail
sheet=SheetContent alert=AlertTitle ops=true
viewmod=texts=Modified ops=1
observable=count=5,name=Model,Inc rerenders=1 ops=true
env=scheme=dark
controls=texts=Toggle,Step,[img:star],Label ops=8 ell=true
state=n=0,none,Bump -> n=1,bumped,Bump btn=Bump
multi=texts=Hello World stroke=true
fancy=Fancy,on,i0,i1,i2,g1,g2
anim=easeInOut:0.25 trans=slide
tap=1
path=101 0.0,0.0,100.0,50.0 contains=true empty=true
path2=6 40.0x40.0
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE5_UI2_PASS"; else echo "PHASE5_UI2_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
