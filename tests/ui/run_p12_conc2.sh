#!/usr/bin/env bash
# Phase 12c: Swift Concurrency on real worker threads — async main, detached
# Task off the main thread, task-group parallelism (~100ms for 8x100ms),
# async let, and actor serialization.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/p12_conc2.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
task=1 offmain=true
group=28 parallel=true
asynclet=42
actor=55
P12_CONC2_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE12_CONCURRENCY_REAL_PASS"; else echo "PHASE12_CONCURRENCY_REAL_FAIL"; diff <(printf "%s\n" "$want") <(printf "%s\n" "$out") || true; exit 1; fi
