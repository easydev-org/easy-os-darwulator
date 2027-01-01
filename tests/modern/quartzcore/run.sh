#!/usr/bin/env bash
# P2.3 CoreAnimation gate: CGContext affine CTM (scale/translate + gstate
# save/restore), CALayer.transform rendering (scale about anchor point),
# CALayer.mask clipping, CALayer.hitTest.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
ctm=red=255,0,0 green=0,255,0 blue=0,0,255 gap=0 restored=true
scale=in=255,255 edge=0 orig=255,255
mask=left=255,255 right=0 set=true
hit=deep=b mid=a root=true out=true
QUARTZCORE_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_QUARTZCORE_PASS"; else echo "MODERN_QUARTZCORE_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
