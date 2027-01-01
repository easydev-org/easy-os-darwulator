#!/usr/bin/env bash
# P1.3 input gate: evdev input pump (keyboard+mouse -> NSEvent -> responder
# chain / button hit), menu key equivalent (Cmd+Q), NSTrackingArea, cursor,
# key window / first responder.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
pump1=n=6 events=keyDown,keyUp,mouseMoved,mouseMoved,leftMouseDown,leftMouseUp keys=click:70,55 btn=0 pos=70,55
pump2=n=4 btn=1 pos=150,35
keyequiv=handled=true menu=1
tracking=areas=1 entered=true
cursor=kind=2
window=key=true count=2 firstResponder=true
ime=marked1=にほ marked2=にほん text=日本 markedAfter= committed=1 last=日本 pendingMarked=true
hotkey=id=true count=1 fire=true fired=1 none=true unreg=true countAfter=0
altf4=before=3 after=2 closed=true
hover=enter=enter move=move exit=exit log=enter,exit
keymask=shiftcmd=true cmdonly=false fired=1
panel=resp=1 url=/tmp/dw-input-panel.txt pending=0
INPUT_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_INPUT_PASS"; else echo "MODERN_INPUT_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
