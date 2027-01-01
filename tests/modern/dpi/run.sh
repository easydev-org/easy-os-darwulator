#!/usr/bin/env bash
# P1.2 DPI / multi-monitor gate: winsrv display table, NSScreen,
# CGDisplay* C ABI (bounds/pixels/active list), NSWindow.backingScaleFactor.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
displays=count=3 idx=1,2
display0=1024x768@1.0 display1=1440x900@2.0 display2=3840x2160@1.0
screens=count=3 main=1024x768 scale=1.0
cg=main=1 bounds=1024x768 pixels=1024x768 active=3 err=9 d2=3840x2160
window=scale=2.0 frame=320x200 screen=1440x900@2.0
multimon=scr1=1024,0 1440x900 scr2=100,200 bounds1=1024,0 cgB1=1024,1440x900 px1=2880x1800 px2=3840x2160
winscreen=name=Built-in Retina scale=2.0 toB=20,40,60x80 fromB=10,20,30x40
DPI_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_DPI_PASS"; else echo "MODERN_DPI_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
