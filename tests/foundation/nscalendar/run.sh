#!/usr/bin/env bash
# Phase 1: NSDateComponents + NSCalendar ObjC surface over the Calendar value
# type (components(_:from:) with unit flags, date(from:), date(byAdding:to:),
# isDate(_:inSameDayAs:), rangeOfUnit(_:inUnit:for:), time zone offset,
# out-of-range field normalization).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
nscomp=2024-5-1 wd=4 week=18
nsdate=1714521600.0
nsadd=2024-7-1
nssame=1
nsrange=31 366
nstz=8 offset=28800
nsround=true
nsnorm=2025-1
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE1_NSCALENDAR_PASS"; else echo "PHASE1_NSCALENDAR_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
