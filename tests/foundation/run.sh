#!/usr/bin/env bash
# Phase 1: Swift `@objc` NS* surface start: DNString (NSObject subclass backed
# by Rust CFString) exposed from libDarwulatorFoundation.dylib; app calls its
# @objc `length` through the ObjC runtime and reads the C string.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
cargo build --release -q 2>/dev/null
out="$(DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE}" ./target/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
expected="$(printf 's=foundation string\nlen=17\nclass=DNString isNSObjectSub=true')"
if [ "$out" = "$expected" ]; then echo "PHASE1_FOUNDATION_PASS"; else echo "PHASE1_FOUNDATION_FAIL"; exit 1; fi
