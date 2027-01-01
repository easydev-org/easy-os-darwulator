#!/usr/bin/env bash
# Phase 12b: Swift Concurrency runtime (_Concurrency dylib loads with the
# dispatch/pthread/os shims; async/await Task runs on the cooperative executor).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/p12_conc.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
async=50
done=true spins<400=true
P12_CONCURRENCY_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE12_CONCURRENCY_PASS"; else echo "PHASE12_CONCURRENCY_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
