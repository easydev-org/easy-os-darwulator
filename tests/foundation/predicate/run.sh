#!/usr/bin/env bash
# Phase 1: NSPredicate / NSCompoundPredicate (format parser + evaluator:
# comparisons, AND/OR/NOT, BETWEEN/IN/CONTAINS/BEGINSWITH/ENDSWITH/LIKE,
# [c] options, %@ argument substitution, count/length/lowercase functions),
# NSOperation / NSBlockOperation, NSLocale, and localized NSNumberFormatter
# (grouping/decimal separators per locale, currency/percent styles, parse).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
p1=1 0
p2=1 0 0
p3=0 0 1
p4=1 1 0
p5=0 1 1
p6=1 0
p7=1 0
p8=1 0
pc=1 1 1 0
p8b=done
p9=1 0
p10=1 fmt=age == %@
nop=2 [1, 11, 2] 1 1 2
nopc=[1, 11, 2] 1 0
nsloc=fr_FR fr FR
nf1=1,234,567
nf2=1.234.567
nf3=1 234 567
nf4=$1,234
nf5=1.234 €
nf6=12.500%
nf7=3.14
nf8=1234.5
nf9=1234.5
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE1_PREDICATE_PASS"; else echo "PHASE1_PREDICATE_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
