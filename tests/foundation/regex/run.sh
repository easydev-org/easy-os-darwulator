#!/usr/bin/env bash
# Phase 1: NSRegularExpression (backtracking engine: classes, anchors, groups,
# alternation, quantifiers, lazy, replacement templates), NSTextCheckingResult,
# and NSNotificationQueue (enqueue/coalesce/dequeue/postNow/postOne).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 15 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
re1=2 0,6 abc 34 n=2
re2=0,6 ranges=3
re3=12:abc 34:xyz5
re4=a#b#c#
re5=1 0
re6=4
re7=3
re8=xbb y
re9=true a\.b\*c
nq1=1 0
nq2=0 1
nq3=1 0 2
nq4=3
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE1_REGEX_PASS"; else echo "PHASE1_REGEX_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
