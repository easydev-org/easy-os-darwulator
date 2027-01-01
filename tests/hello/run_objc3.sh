#!/usr/bin/env bash
# Phase 0: @objc property accessors (ivar get/set) + method on real stdlib.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/objc3.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
if [ "$out" = "v=5 code=3" ]; then echo "PHASE0_OBJC3_PASS"; else echo "PHASE0_OBJC3_FAIL"; exit 1; fi
