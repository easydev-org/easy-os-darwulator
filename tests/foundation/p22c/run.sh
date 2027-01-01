#!/usr/bin/env bash
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..:$HERE/../../ui/libs}" timeout 40 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf "%s\n" "$out"
want="$(cat <<EXP
dq_async=10 ordered=true
dq_main=true global=true labels=true com.apple.root.default-qos
dq_group=4 wait=true
dq_notify=true
dq_sem=42 wait=true timeout=true
dq_after=1 delay_ok=true
dq_workitem=true cancel=true
dq_timer=true stopped=true
sched_dispatch=ran=true
receive_on=["rx1", "rx2"]
subscribe_on=true
delay=["d"] elapsed_ok=true
debounce=["db3", "db4"]
throttle=first=["t1"] latest=["t1", "t3"]
share=subs=1 first=["s10", "s20"] second=["s10", "s20"]
measure=count=2 positive=true
timeout=finished=true value=9
immediate=1 stride=true
runloop=perform=true schedule=true after=true timer=1 valid=true
threads=serialOffMain=true concurrent=true finished=true
P22C_TEST_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE22C_DISPATCH_COMBINE_PASS"; else echo "PHASE22C_DISPATCH_COMBINE_FAIL"; diff <(printf "%s\n" "$want") <(printf "%s\n" "$out") || true; exit 1; fi
