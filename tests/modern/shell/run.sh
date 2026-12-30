#!/usr/bin/env bash
# P1.1 shell gate: main menu (NSMenu -> winsrv), status item, clipboard,
# open/save panels, NSWorkspace.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./target/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
menu=items=2 app=3 ws=12 mbh=24
status=items=1 len=24 menu=true
clipboard=hello-shell types=1
panels=open=Open save=Save
workspace=front=nil
SHELL_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_SHELL_PASS"; else echo "MODERN_SHELL_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
