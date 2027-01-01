#!/usr/bin/env bash
# Phase 1: relative URL resolution (URL(string:relativeTo:), RFC 3986 merge,
# query/fragment, host/port, standardized paths) + localized date/number
# formatting (de/fr/ja/zh date styles, grouped decimal numbers, currency) +
# NSDateComponentsFormatter unit styles / approximation / remaining / spellout.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 15 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
rel1=file:///a/b/c/x.txt | /a/b/c/x.txt
rel2=file:///a/b/y.txt | /a/b/y.txt
rel3=file:///a/b/c/q.txt | /a/b/c/q.txt
rel4=file:///root/file.txt | /root/file.txt
rel5=file:///a/b/c/doc.txt?k=v | /a/b/c/doc.txt
rel6=file:///a/b/c/doc.txt#frag | /a/b/c/doc.txt
rel7=file://host/share/f | host/share/f
rel8=https://example.com/a/x?q=1#f host=example.com port=-1 scheme=https q=q=1 frag=f
rel9=https://other.org:8443/y/z host=other.org port=8443
rel10=file:///base/sub/file.txt /base/sub/file.txt
rel11=a.example 99 -1
std=/a/b/d/ /a/c
dcf1=1h 1m
dcf2=1h 1m 1s
dcf3=1d 1h 1m 1s
dcf4=about 1 hour
dcf5=2 hours remaining
dcf6=twenty-one seconds one hundred five seconds
dcf7= _
dcf8=-5s 0s
dcf9=1 year, 2 months, 3 days, 4 hours, 5 minutes, 6 seconds
loc=de_DE de DE de
locfmt=14.11.2023
locfmt2=14 nov. 2023
locfmt3=2023/11/14
locfmt4=2023年11月14日
nfde=1.234.567,5
nffr=1 234 567,5
nfen=1,234,567.5
ncur=$1,234.5
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE1_RELFMT_PASS"; else echo "PHASE1_RELFMT_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
