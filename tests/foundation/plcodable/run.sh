#!/usr/bin/env bash
# Phase 1: PropertyListEncoder/PropertyListDecoder (Codable via XML and binary
# plist, primitives/containers/enums/bad input), NSExpression +
# NSComparisonPredicate + NSBlockPredicate + NSCompoundPredicate, and Swift
# IntegerFormatStyle / FloatingPointFormatStyle grouping/precision/locale.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
plex=xml true true true true true
pldec=true widget 7 2.5 true ["x", "y"] in 3 opt=true
plbin=bplist00 true
plprim=42 hello [1, 2, 3] 1 2
plenum=b
plbad=true
cmp1=0 1 1 3
cmp2=1 0
func1=1 true
blk=0 1
comp=0 0
ifmt=1,234,567 -42 0 9.876.543
ifmt2=1,234 1234567
ffmt=1,234.5 12.35 -0.5 1,000
ffmt2=1.234,5 2.5
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE1_PLCODABLE_PASS"; else echo "PHASE1_PLCODABLE_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
