#!/usr/bin/env bash
# Phase 1: fuller NSDateFormatter (ICU-style tokens yyyy/yy/MMMM/MMM/MM/M/dd/d/
# EEEE/EEE/HH/H/hh/h/mm/m/ss/s/a, time zone offset, date(from:) parsing) and
# Calendar (component(_:from:), startOfDay, isDate(inSameDayAs:),
# date(byAdding:), dateComponents(in:from:), DateComponents.value(for:)).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
df1=2024-05-01 00:00:00
df2=Wednesday, May 1, 2024 12:00 AM
df3=1714521600.0 round=true
dfbad=true
df4=2024-05-01 08:00:00 back=1714521600.0
df5=May 1, 2024
cal1=2024-5-1 wd=4
cal2=1714521600.0
cal3=true
cal4=1751328000.0 2025-7-1
cal5=2024-6-1
cal6=8
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE1_DATECAL_PASS"; else echo "PHASE1_DATECAL_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
