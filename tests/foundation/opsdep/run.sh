#!/usr/bin/env bash
# Phase 1: NSOperation dependencies (addDependency/removeDependency/isReady/
# dependencyCount, queue defers operations until dependencies finish, cancelled
# ops skipped, waitUntilFinished, QoS/priority/threadPriority) and binary plist
# support (NSPropertyListSerialization format 200 bplist00 roundtrip for strings
# incl. UTF-16, ints/negatives, reals, data, arrays, dicts, format reporting,
# XML<->binary cross conversion, corrupt binary -> nil+error; NSKeyedArchiver
# now emits binary plist).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 15 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
dep1=1 0 0 1
dep2=["A", "B", "C"] ran=3 count=0 fin=1 1 1
dep3=0
dep4=1 0
dep5=["A", "B", "C", "D"]
dep6=["A", "B", "C", "D", "F", "G"] f=1 g=1
dep7=4 17 0.25
dep8=0 ["A", "B", "C", "D", "F", "G"] cancelled=1
bplist1=true bplist00
bplist2=200 darwulator 7 -42 2.5
bplist3=4 1 250 NSArray
bplist4=3 x héllo 9
bplist5=true <?xml true
bplist6=true true
archbin=bplist00 >40=true
archbin2=arch
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE1_OPSDEP_PASS"; else echo "PHASE1_OPSDEP_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
