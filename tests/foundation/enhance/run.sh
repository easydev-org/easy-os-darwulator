#!/usr/bin/env bash
# Phase 1: NSAttributedString enumerateAttributes/enumerateAttribute,
# NSDateFormatter setTimeZone/timeZoneName, NSURL userString/passwordString,
# NSSecureCoding-style NSKeyedArchiver/NSKeyedUnarchiver class filtering and
# NSFileManager enumerator(at:includingPropertiesForKeys:options:errorHandler:).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
rm -rf /tmp/dw_enhance_fm
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 15 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
enum1=0:2:red,3:3:blue
enum2=4:2:blue
enum3=1
enum4=0:red,3:blue
df1=1970-01-01 09:00 tz=Asia/Tokyo off=32400
df2=1969-12-31 18:30 tz=GMT-05:30 off=-19800
url1=alice secret example.com 8443
url2=bob nil example.org -1
url3=nil nil
sec1=secure
sec2=true
sec3=secure
sec4=true
sec5=9 1 1
fmerr=true 1 260 /tmp/dw_enhance_fm/nope
fmenum=true f.txt,sub cb=1
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE1_ENHANCE_PASS"; else echo "PHASE1_ENHANCE_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
