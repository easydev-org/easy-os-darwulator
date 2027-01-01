#!/usr/bin/env bash
# Phase 1: swift-foundation style value types (URLComponents, Calendar,
# TimeZone, Locale, Date.FormatStyle, ISO8601DateFormatter) and
# NSStream/NSInputStream/NSOutputStream.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
rm -rf /tmp/dw_foundation_test /tmp/dw_foundation_fh.txt /tmp/dw_foundation_defaults.plist /tmp/dw_stream_file.txt
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
urlc=https user pw example.com 8443 /a/b x=1&y=2 frag
urlc2=http://localhost:8080/hello?a=b scheme=http path=/hello
urlc3=file:///tmp/x#top
urlbad=true
cal=1970-1-1 0:0:0 wd=5
calround=0.0
cal2024=2024 5-1
tz=Asia/Shanghai 28800 gmt=GMT
loc=en_US en US
loc2=zh HANS
fmtstyle=1970-01-01 00:00:00
iso=2024-05-01T00:00:00Z
long=May 1, 2024
isof=1970-01-01T00:00:00Z back=0.0
stream=4 AB CD avail=0 status=2
streamfile=true stream file
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE1_VALUES_PASS"; else echo "PHASE1_VALUES_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
