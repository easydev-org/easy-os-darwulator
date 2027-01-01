#!/usr/bin/env bash
# Phase 1: NSKeyedArchiver/NSKeyedUnarchiver (cyclic graphs, all core types),
# NSPropertyListSerialization, NSURLSession/NSURLRequest/NSURLResponse (local
# file-backed data tasks + errors), NSFileCoordinator.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
rm -f /tmp/dw_arch_net.txt /tmp/dw_arch_coord.txt /tmp/dw_arch_missing_file
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 15 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
arch=true
unarch=4 hello archive 123456 2.5 hello archive 3
unarch2=4 1 250 1700000000.0 2 2 second
manual=manual exists=1 0
plist=darwulator 7 2 bad=1 roundtrip=true
session=3 200 hi
sessionErr=260
resp=404 dw_arch_net.txt
coord=hi ok
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE1_ARCHIVES_PASS"; else echo "PHASE1_ARCHIVES_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
