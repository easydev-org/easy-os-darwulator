#!/usr/bin/env bash
# Phase 1: NSFileManager URL/options forms + attributes/contentsEqual;
# NSDateFormatter new tokens (quoted literals, Z/z, D, w, G, h/hh/a) + parse;
# vendored swift-foundation value types (ComparisonResult, IndexPath,
# DateInterval); Date/URL arithmetic + Codable round-trip.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
rm -rf /tmp/dw_extra_fm
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
fm1=1 1 eq=1
fm2=1 5 NSFileTypeRegular perms=true
fm3=2 /tmp/dw_extra_fm/sub/a.txt
fm4=1 1
fm5=1 true
df1=2024-05-01T00:00:00+00
df2=2024-04-30T19:00:00-05
df3=1714539600.0
df4=2024-122
df5=AD 2024 week 18
df6=12 AM
cmp=-1 0 true
ip=4 1 3 4 lt=true
di=15.0 true true inter=12.0-15.0
date=105.0 5.0 3.5 ref=978307200.0
url=txt /a/b /a/b/c c.txt.md comps=["a", "b", "c.txt"]
codable=true 1714521600.0 /tmp/x.txt
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE1_EXTRA_PASS"; else echo "PHASE1_EXTRA_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
