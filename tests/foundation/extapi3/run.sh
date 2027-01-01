#!/usr/bin/env bash
# Phase 1: percent-encoding (NSString/String + URL CharacterSet kinds),
# NSMutableSet union/minus/intersect/addObjectsFromArray, NSSet allObjects/
# anyObject/isEqualToSet/isSubsetOfSet, NSJSONSerialization isValidJSONObject
# and writeJSONObject:toBuffer:maxLength:.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 15 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
pct1=a%20b/c%3Fd=e&f
pct2=a%20b a%20b
pct3=a b/c bad=true
pct4=hello%20world hello world false
cs=1 0 1 0 1 1
set1=3 3 true 1
set2=1 1 0
set3=0
set4=1 1
set5=2
json=1 1 1
jsonw=true true
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE1_EXTAPI3_PASS"; else echo "PHASE1_EXTAPI3_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
