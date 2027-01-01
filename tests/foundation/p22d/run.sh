#!/usr/bin/env bash
# Phase 22d: Combine extra operators (catch/tryCatch/mapError, reduce/tryReduce,
# allSatisfy/tryAllSatisfy, ignoreOutput, first(where:)/last(where:),
# output(at:in:), replaceEmpty, prepend/append, collect(count), drop(while:),
# prefix(while:), replaceNil, min/max, tryMap/tryFilter/tryCompactMap/tryDrop/
# tryPrefix/tryFirst/tryLast/tryRemoveDuplicates/tryScan/tryContains, retry,
# switchToLatest, buffer) + Sequence.publisher.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..:$HERE/../../ui/libs}" timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
errorops=catch=true tryCatch=true mapError=true
agg=reduce=10 allT=1 allF=0 contains=1 min=1 max=3
select=first=3 last=5 lastWhere=3 at=20 range=20,30
other=[5, 1, 2, 3, 1, 2, 3, 3, 7, 5, 3, 1, 2, 2, 4, 6, 1, 0, 3]
ignore=1
retry=ok=[42] attempts=3 exhausted=true attempts2=2
switchToLatest=[1, 2, 3]
buffer=oldest=[3, 4]
tryMap=vals=[10, 20, 40] err=99
tryOps=filter=[2, 4] compact=[2, 4]
tryMore=[5, 6, 2, 2, 1, 2, 1, 3, 6]
tryContains=1 tryAll=true
P22D_TEST_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE22D_COMBINE_OPS_PASS"; else echo "PHASE22D_COMBINE_OPS_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
