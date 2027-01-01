#!/usr/bin/env bash
# Phase 12: ObjC runtime enhancements (associated objects, method lookup/IMP
# roundtrip, selector registry) + public ObjectiveC header surface.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/p12.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
assoc=99 same=true
assoc2=true
method=true name=ping
greet0=base imp0=true
imp_roundtrip=true
responds=true cls=AssocTarget
P12_TEST_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE12_OBJC_PASS"; else echo "PHASE12_OBJC_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
