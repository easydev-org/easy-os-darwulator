#!/usr/bin/env bash
# Phase 17: CoreGraphics/QuartzCore completeness — public CGPath/CGMutablePath
# (contains, boundingBox, apply, dashing, stroking), CGGradient/CGShading,
# CGContext addPath/drawPath/clip/gradient/blend modes/shadow blur, and the
# QuartzCore animation engine (timing functions, basic/keyframe/group/spring
# animations, layer animation clock + delegate callbacks, CAShapeLayer/
# CAGradientLayer/CATextLayer/CAMetalLayer/CAReplicatorLayer render,
# CATransform3D, CATransaction).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/p17.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
path=empty=false bbox=100.0x50.0 contains=true outside=false
pathcopy=same=true box=100.0
apply=5
rounded=containsCenter=true cornerOut=false
ellipse=center=true out=false
dash=elements=true empty=false
stroke=elements=true
fillpath=255 255 outside=0
gradient=left=true right=true
blend=multiply=0 0 0
shadow=outside=true inside=true
timing=linear=true easeMid=true ends=true
anim=mid=0.5 start=0.0 end=1.0
keyframe=mid=10.0 quarter=5.0
group=1 val=0.5
spring=settle=true
transform3d=t=20.0 s=2.0 affine=20.0
layer=keys=1 atHalf=0.5 started=1
layer2=keys=0 stopped=1 finished=true
shapelayer=px=255
gradientlayer=left=true right=true
textlayer=ink=true
transaction=dur=0.25
P17_TEST_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE17_CG_CA_PASS"; else echo "PHASE17_CG_CA_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
