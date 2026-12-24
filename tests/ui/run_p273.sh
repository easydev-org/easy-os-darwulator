#!/usr/bin/env bash
# P27.3q: SwiftUI Apple-surface behavior/render tests (effects, new types, layout,
# transactions, bindings, graphics context, generic containers).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
cargo build --release -q 2>/dev/null
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 30 ./target/release/darwulator-rt "$HERE/p273.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
effects=texts=Base,Blur,Gray,Rot,Scale,Z,Track,Hit,Fix,Overlay
effects=blur=[6.0] gray=["grayscale"] hidden=1 hit=1
effects=z=[3.0] prio=[2.0] kern=[1.5] track=[2.0] line=[3.0] base=[1.0]
effects=shapes=1 ops=71
effects=rects=Base:49,-38|Blur:52,-8|Gray:49,17|Rot:55,43|Scale:47,69|Hidden:-1,-1|Z:64,122|Track:47,148|Hit:57,174|Fix:58,200|Overlay:36,226
angle=3.141592653589793 spring=0.19999999999999996
curve=0.24999999999999822
path=20x20 moved=5,5 elements=6
spacing=12 12
radii=1.0,1.0,3.0,4.0 anim=1.0
tx=7
binding=3 trans=true
env=light leading true automatic
key=x mods=24 kc=true
gradient=2
color=800080
zstack=CGSize(width: 10.0, height: 20.0)
layoutprops=CGSize(width: 0.0, height: 0.0)
alert=false
gctx=ops=true
types=texts=A,B
api=texts=row1,row2
transition=true anim=true
a11y=labels=["lbl"] hints=["hnt"] values=["val"] ids=["aid"]
a11y=traits=["4"] headings=["2"] prio=[4.0] inputs=["one"] actions=["accessibilityAction", "accessibilityCustomContent"]
focus=["focusEffectDisabled", "focusable"] scroll=["scrollClipDisabled", "scrollIndicators", "scrollTargetBehavior"] pres=["presentationDetents"] search=q toolbar=0
styles=["badge", "controlSize", "buttonStyle:BorderedProminentButtonStyle", "toolbarBackground", "searchable"]
styles2=["controlSize", "buttonStyle:BorderedProminentButtonStyle", "labelStyle:TitleAndIconLabelStyle", "toggleStyle:SwitchToggleStyle", "progressViewStyle:LinearProgressViewStyle", "textFieldStyle:RoundedBorderTextFieldStyle", "pickerStyle:SegmentedPickerStyle"] texts=Go,L,T
custom=tagged,Go,L:,[img:star],Item styles=["buttonStyle:TagButtonStyle", "labelStyle:TagLabelStyle"]
side=dis=1 focus=["focused=true"] scroll=["3.0,7.0"]
side=pres=["presentationCornerRadius", "presentationBackground"] presBg=1 radii=[16.0] toolbarBg=1
side=ringPixels=true disabledAlpha=true
anim=phase=1 phases=[0, 1] kf=2 vals=["0.0", "1.0"]
anim=texts=phase,p1,kf,k,K1,k2
cfg=texts=LC,Name,Ada,GAUGE,G,CG,c1,c2,c1,c2,DG,Det,Det styles=["labeledContentStyle:MyLC", "gaugeStyle:MyGauge", "controlGroupStyle:MyCG", "disclosureGroupStyle:MyDG"]
enumcheck=true true true false true
enumcheck2=orient=4 menu=true sym=true win=true wl=true
enumcheck3=true true true true true
renderSide=texts=HI,lo eoFill=1 blend=true
sectionCanvas=texts=head,body,foot canvasOps=true colResolved=1.0
gestureTab=texts=G,TabOne kinds=drag drags=true insert=true resolved=1.0
P273_TEST_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE27_SWIFTUI_SURFACE_PASS"; else echo "PHASE27_SWIFTUI_SURFACE_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
