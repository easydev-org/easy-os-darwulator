#!/usr/bin/env bash
# Phase 1 start: Rust CoreFoundation (CFString/CFArray/CFDictionary/CFNumber/
# CFEqual/CFHash/CFRelease) driven from a Swift stdlib program.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/cf.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
expected="$(printf 'str=hello corefoundation len=20 eq=true ne=false\narr=2 first=hello corefoundation\ndict=1 val=other\nnum=42 hash=true')"
if [ "$out" = "$expected" ]; then echo "PHASE1_CF_PASS"; else echo "PHASE1_CF_FAIL"; exit 1; fi
