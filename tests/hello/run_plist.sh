#!/usr/bin/env bash
# Phase 1: CFPropertyList XML parse + serialize round-trip
# (dict/array/string/integer/real/true/data), plus libswift_StringProcessing
# dylib graph load.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/plist.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
expected="$(printf 'name=darwulator ver=3 ratio=1.5 count=3 item0=a blob=hello enabledIsTrue=true\nroundtrip=true eq=true')"
if [ "$out" = "$expected" ]; then echo "PHASE1_PLIST_PASS"; else echo "PHASE1_PLIST_FAIL"; exit 1; fi
