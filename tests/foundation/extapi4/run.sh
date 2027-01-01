#!/usr/bin/env bash
# Phase 1: String/NSString printf-style formatting, String file I/O with throws,
# NSUUID(string:)/UUIDWithUUIDString, NSIndexPath array + removal/addition,
# NSLocale preferredLanguages/availableLocaleIdentifiers/localizedString,
# NSBundle bundleURL/load/localizedString/executablePath, and NSLog to stderr.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
ETMP="${TMPDIR:-/tmp}"; rm -f "$ETMP/dw_extapi4_str.txt" "$ETMP/dw_extapi4.err"
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 15 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>"$ETMP/dw_extapi4.err")"
printf '%s\n' "$out"
if ! grep -q '^nslog=ok 7$' "$ETMP/dw_extapi4.err"; then echo "missing NSLog stderr line"; cat "$ETMP/dw_extapi4.err"; echo "PHASE1_EXTAPI4_FAIL"; exit 1; fi
want="$(cat <<'EXP'
fmt1=x-7-0042
fmt2=3.14|+5|ff|FF|%
fmt3=   42|   42|
fmt4=n=9 a3
strfile=hello file 10
strfile2=true
uuid=12345678-9abc-def0-1234-56789abcdef0 bad=true true
ip=2 2 5 rm=1 add=9 eq=1
loc=en_US 1 v 5
bundle=/ 1 false k
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE1_EXTAPI4_PASS"; else echo "PHASE1_EXTAPI4_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
