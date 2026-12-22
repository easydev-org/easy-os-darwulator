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
cargo build --release -q 2>/dev/null
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 30 ./target/release/darwulator-rt "$HERE/app2.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
color1=00ffff 0.5 1.0 1.0
color2=800080 hl=bfbfbf sh=404040
color3=1.0,0.584,0.0,1.0 count=4 cs=sRGB
font1=14.8515625 -3.7734375 1.6 11.2 8.0 20.225
font2=40.5546875x20.225 max=13.8046875 mono=.SFNS-Mono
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
draw2=80.8046875x20.225 ops=["drawAttributedText"] label=Attributed
alert=Title 2 1 wc=true
app=didFinish,willTerminate
layout1=root=0,0,300,400
layout2=12,61.8,60,36.4|12,108.2,107.9,40|12,158.2,100,50|12,218.2,276,120
layout3=12,118.2,20,20|38,108.2,30,40|74,117.2,45.9,22.1
layout4=12,158.2,100,50|12,158.2,74.1,30.1
layout6=136.1,218.2,27.9,22.1|150,248.3,0,59.8|119.3,316.1,61.5,22.1
layout5=8,40,50,20|68,40,30,20|108,50,134,0|252,40,40,20
list=one,#3,two,#3,three,#5 frames=true
geo=w=240,h=120
grid=r1c1,r1c2,r2c1,r2c2 rows=0,17,200,18|0,41,200,22
shapes=5 grad=2 ops=beginPath,moveTo,addLineTo,addLineTo,addLineTo,closePath,setFillColor,fillPath,beginPath,moveTo,addLineTo,addCurve,addLineTo,addCurve,addLineTo,addCurve,addLineTo,addCurve,closePath,setFillColor,fillPath,beginPath,moveTo,addCurve,addCurve,addCurve,addCurve,closePath,setStrokeColor,setLineWidth,strokePath,beginPath,moveTo,addLineTo,addCurve,addLineTo,addCurve,addLineTo,addCurve,addLineTo,addCurve,closePath,setFillColor,fillPath,beginPath,moveTo,addCurve,addCurve,addCurve,addCurve,closePath,setFillColor,fillPath,saveGState,clip,linearGradient,restoreGState,saveGState,clip,radialGradient,restoreGState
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
path=10 0.0,0.0,100.0,50.0 contains=true empty=true
path2=6 40.0x40.0
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE5_UI2_PASS"; else echo "PHASE5_UI2_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
