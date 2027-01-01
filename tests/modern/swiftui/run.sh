#!/usr/bin/env bash
# P2.2 SwiftUI depth gate: _SwiftUIRenderer view tree (VStack/HStack/Text/
# Image/Button + padding/background/foregroundColor), Binding round trip,
# ObservableObject + @Published.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
render=root=true frames=1 kind=Modified
frame=w=100 h=117
binding=value=5 count=5
observed=name=updated
repr=made=1 updated=1 view=Native cls=NSTextField calls=1
reprwin=title=RepWin hosted=true kinds=WindowGroup
scenes=kinds=Tuple+WindowGroup+Settings+MenuBarExtra titles=Main,,Tray
observable=tracked=true rerenders=1 text=c=1,inc ctx=true count=1 ctx2=true before=2
mods=help=true element=true popover=true popText=true
mods3=rel=true trans=true group=true overlay=true
mods4=private=true count=15 statusBar=1 safe=1 tight=1 menu=true
mods5=styles=true count=9 text=true other=true
mods6=phase=true all=true kf=true trail=true tl=0.0/5.0/10.0 dur=2.0
anim2=curve=0.25/0.75/0.5/1.0 desc=easeInOut:dur=0.25 val=0.25
anim3=frame=true label=easeInOut:0.25 p=0.5 t0=true t5=true t1=true text=true
trans2=names=move(edge:leading)+opacity|asymmetric(scale&opacity)|push(from:bottom) details=3 move=true asym=true push=true p0=0.75
trans3=move=0.75,-0.25,0.0 scale=0.5 slide=0.5 asym=1.0,0.5 ident=true
SWIFTUI_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_SWIFTUI_PASS"; else echo "MODERN_SWIFTUI_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
