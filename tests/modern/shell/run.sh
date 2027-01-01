#!/usr/bin/env bash
# P1.1 shell gate: main menu (NSMenu -> winsrv), status item, clipboard,
# open/save panels, NSWorkspace.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
menu=items=2 app=3 ws=12 mbh=24
status=items=1 len=24 menu=true
tray=count=1 title=RS rect=992,4,24x16 px=219,219,224 click=1 open=1 select=1 hit=true
tray2=count=2 title=A click=1 picked=tray-pick
clipboard=hello-shell types=1
panels=open=Open save=Save
open1=rc=1 url=/tmp/from-modern-shell.txt urls=1 pending=0
open2=rc=0 url=nil urls=0
open3=rc=1 urls=/tmp/a.txt,/tmp/b.txt
save1=rc=1 url=/tmp/out-modern-shell.txt name=out-modern-shell.txt
workspace=front=nil
webloc=wrote=true opened=true handler=https://example.com/from-webloc dispatched=1
doc=wrote=true before=0 after=1 url=/tmp/dw-modern-shell-doc.txt name=dw-modern-shell-doc.txt
sharing=svc=true title=com.apple.share.AirDrop.send can=true
sheet=resp=1 url=/tmp/sheet-out.txt win=true pending=0
begin=resp=1 urls=/tmp/s1.txt,/tmp/s2.txt
SHELL_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_SHELL_PASS"; else echo "MODERN_SHELL_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
