#!/usr/bin/env bash
# P27.3z+25: real behaviour for matchedGeometryEffect, sensoryFeedback, swipeActions,
# listRow*/listSection*, gridCell*, hoverEffect, symbolVariant, contentTransition,
# preview*, window*, navigation*, focus values, scroll*, event/command modifiers,
# shader effects, layout/misc modifiers.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/p273e.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
matched=geo=["a", "a", "b"] src=["a"]
sensory=["SensoryFeedback(rawValue: 0)", "SensoryFeedback(rawValue: 1)", "SensoryFeedback(rawValue: 3)"]
list=mods=10 rowBg=1 scbg=1 yellow=false
grid=["gridColumnAlignment:leading", "gridCellColumns:2", "gridCellAnchor", "gridCellUnsizedAxes"]
misc2=preview=4 win=4 nav=3 focus=3 geom=["CGSize"] hover=2 cmd=3
misc2=scroll=4 events=74 effects=2
P273E_TEST_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE27_SWIFTUI_MODIFIERS2_PASS"; else echo "PHASE27_SWIFTUI_MODIFIERS2_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
