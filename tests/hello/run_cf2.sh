#!/usr/bin/env bash
# Phase 1: mutable CFString (CreateMutable/MutableCopy/Append/AppendCString),
# prefix/suffix, int parse, Compare.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/cf2.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
expected="$(printf 'm=hello world! len=12\nprefix=true suffix=false cmp=1\nint=12345\nmut=abcdef')"
if [ "$out" = "$expected" ]; then echo "PHASE1_CF2_PASS"; else echo "PHASE1_CF2_FAIL"; exit 1; fi
