#!/usr/bin/env bash
# P27.7: Foundation Apple-ABI surface behaviour test — 86 generated surface types
# (ByteCountFormatStyle, UnitInformationStorage, PersonNameComponents, FormatStyle
# families, Locale/Calendar/Error/AttributedString nested types) plus real behaviour
# for Date/ISO8601DateFormatter, Locale/LanguageCode, Decimal, URL, Data, NSString,
# NSArray/NSDictionary/NSSet collection conformances, IndexSet, CocoaError.Code,
# NSNotificationCenter and NSNumber.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..:$HERE/../../ui/libs}" timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
types=86
date=0.0 iso=1970-01-01T00:00:00Z
locale=en_US lang=en
decimal=0
url=https://example.com/a/b?x=1 path=/a/b
data=3
str=Hello len=5
arr=2 seq=2 sub=true
dict=1 keys=1
set=2 objects=2
indexset=3
cocoa=4
notify=1
num=42 dbl=2.5
setseq=0
P27I_TEST_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE27_FOUNDATION_SURFACE_PASS"; else echo "PHASE27_FOUNDATION_SURFACE_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
