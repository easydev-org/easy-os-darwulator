#!/usr/bin/env bash
# Phase 1: Swift `@objc` Foundation surface over Rust CF:
# DNString, DNNumber, DNArray, DNDictionary, DNData in
# libDarwulatorFoundation.dylib, driven through the ObjC runtime + Swift API.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
cargo build --release -q 2>/dev/null
out="$(DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE}" ./target/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
expected="$(printf 's=foundation kit len=14\nnum=-42 dbl=2.5 isf=0\narr=2 s0=foundation kit n1=-42\ndict=2 answer=42 name=foundation kit missing=true\ndata=4 ok=true\ncls=DNDictionary')"
if [ "$out" = "$expected" ]; then echo "PHASE1_FOUNDATION_PASS"; else echo "PHASE1_FOUNDATION_FAIL"; exit 1; fi
