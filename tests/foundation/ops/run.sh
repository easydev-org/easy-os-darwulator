#!/usr/bin/env bash
# Phase 1: NSOperationQueue (queued blocks, runPending, suspended, name) and
# NSError extras (localizedRecoverySuggestion, underlyingError) + NSFileManager
# error-out variants (removeItem/createDirectory/copyItem/moveItem/
# contentsOfDirectory with NSError** and NSCocoaErrorDomain codes).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
rm -rf /tmp/dw_ops_err
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
opq=3 3 [1, 2, 3] 0 name=main
opq2=0 1 [1, 2, 3, 9] worker
err=boom rec=try again under=Inner:7
fmrm=0 NSCocoaErrorDomain:4
fmmk=1 again=0 NSCocoaErrorDomain:516
fmcp=1 missing=0 NSCocoaErrorDomain:4
fmmv=1 list=2 a.txt
fmnotdir=true NSCocoaErrorDomain:256
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE1_OPS_PASS"; else echo "PHASE1_OPS_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
