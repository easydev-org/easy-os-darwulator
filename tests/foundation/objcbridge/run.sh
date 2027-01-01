#!/usr/bin/env bash
# Phase 1: BOOL/ObjCBool bridging for @objc methods (ObjectiveC module:
# ObjCBool struct + _convertBoolToObjCBool / _convertObjCBoolToBool),
# so @objc methods can take/return Swift Bool.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
if [ "$out" = "true 1" ]; then echo "PHASE1_OBJCBRIDGE_PASS"; else echo "PHASE1_OBJCBRIDGE_FAIL"; exit 1; fi
