#!/usr/bin/env bash
# P3.2 async gate: Swift Dispatch — serial FIFO, concurrent DispatchGroup,
# barrier ordering, DispatchWorkItem + semaphore, asyncAfter.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 25 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
serial=order=0,1,2,3,4,5
group=wait=true sum=10
barrier=entries=4 bad=0
workitem=ran=true cancelled=false
asyncAfter=fired=true
data=count=5 sum=15 sub=2,3,4 empty=true
io=w=true r=hello dispatchio rdone=true
readsource=pipe=true byte=true cancelled=true
userdata=seen=7 total=7 merged=true
specific=a=A b=B distinct=true
workitemWait=result=true ran=true cancelledRan=false cancelWait=true
concurrency=group=20 cancelAll=4 asynclet=7 actor=5 main=main stream=0,1,2 local=local/local cont=42 yield=3 throwgroup=6 sleep=1 spins<400=true
ASYNC_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_ASYNC_PASS"; else echo "MODERN_ASYNC_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
