#!/usr/bin/env bash
# Phase 1: NSDateFormatter style-based formatting (dateStyle/timeStyle
# short/medium/long/full per locale) + dateFormatFromTemplate; NSFileManager
# URL error-out variants; NSIndexSet/NSMutableIndexSet; NSAttributedString /
# NSMutableAttributedString basics.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
rm -rf /tmp/dw_style_url
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
ds1=May 1, 2024
ds2=May 1, 2024
ds3=Wednesday, May 1, 2024
ds4=May 1, 2024 12:00 AM
ds5=1. Mai 2024
ds6=2024年5月1日水曜日
tpl=M/d/yyyy
tpl2=dd.MM.yyyy
ds7=true
url=1 0 NSCocoaErrorDomain:4
url2=1 2 /tmp/dw_style_url/a.txt
iset=1 1 0 mset=2 1-7 at0=1 at1=7
iset2=3 sum=13 ge=5 le=1
iset3=1 5 5
iset4=3 2,4,5
iset5=15
attr=11 6,5 4 abcd bold
attr2=aXYd
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE1_STYLE_PASS"; else echo "PHASE1_STYLE_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
