#!/usr/bin/env bash
# Phase 1: NSString utilities (case/prefix/suffix/substring/components/replace/
# range/charAt/integerValue), NSNumber/NSDecimalNumber, NSEnumerator
# (object/reverse/key enumerator), NSSortDescriptor + sortedArrayUsingDescriptors
# / sortedArrayUsingComparator / filteredArrayUsingPredicate.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 15 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
str=HELLO, DARWULATOR hello, darwulator 1 1 Darwulator 2 Darwulator HeLLo, DarwuLator abcdef /tmp/x.txt 7,4 true 0 72
num=-7 2.5 1 1
dec=12.7 8.2 23.6 4.6 10 10.5 1 11
enum=abc cba 1 3
sort=3 3 apple pear 2
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE1_COLLECTIONS_PASS"; else echo "PHASE1_COLLECTIONS_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
