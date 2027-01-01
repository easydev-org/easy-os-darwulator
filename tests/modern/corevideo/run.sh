#!/usr/bin/env bash
# P2.3 CoreVideo gate: CVDisplayLink — create (active displays / specific
# display), callback-not-set error path, start/stop lifecycle, repeated
# 60 Hz callbacks with CVTimeStamp fields (videoTime/hostTime/flags/
# videoRefreshPeriod/rateScalar), nominal refresh period, display selection.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
create=0 link=1
nominal=1
startNoCb=-6673
setcb=0
start=0 running=1
startAgain=-6671
stop=0 frames=1 valid=1 period=1 scalar=1 runningAfter=0
stopAgain=-6672
setDisplay=0 cur=2
CV_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_COREVIDEO_PASS"; else echo "MODERN_COREVIDEO_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
