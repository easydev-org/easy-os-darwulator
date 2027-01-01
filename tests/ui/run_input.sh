#!/usr/bin/env bash
# Phase 8: evdev input pump (/dev/input/event0/event1) -> NSEvent -> AppKit
# responder chain / SwiftUI state update -> re-render.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
rm -f /tmp/dw_kbd.evdev /tmp/dw_mouse.evdev
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/input.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
input1=6 events=keyDown,keyUp,mouseMoved,mouseMoved,leftMouseDown,leftMouseUp keys=click:70,55 btnHits=0 pos=70,55
input2=4 btnHits=1 pos=150,35
sui0=count=0,Bump
sui1=btn=Bump frame=0,24,80,32
sui2=events=4 pos=40,40
sui3=count=1,Bump
INPUT_TEST_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE8_INPUT_PASS"; else echo "PHASE8_INPUT_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
