#!/usr/bin/env bash
# Phase 1: Swift `@objc` library (DarwulatorKit.dylib, built with swiftc against
# the Foundation shim) loaded from @rpath via our dyld, bridging a Swift class to
# the Rust CoreFoundation; app uses the module via .swiftmodule + @objc dispatch.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
expected="$(printf 'text=bridge works len=12 value=12\ncls=true name=DWBox')"
if [ "$out" = "$expected" ]; then echo "PHASE1_KIT_PASS"; else echo "PHASE1_KIT_FAIL"; exit 1; fi
