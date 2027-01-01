#!/usr/bin/env bash
# P1.0 app-assembly gate: NSWindow creation registers with the window server
# immediately (real AppKit semantics), Swift `title` assignment syncs the
# window title, and closing removes the window.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
created=count=1 title=
titled=count=1 title=Rectangle
front=count=1 title=Rectangle
closed=count=0
WINDOW_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_WINDOW_PASS"; else echo "MODERN_WINDOW_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
