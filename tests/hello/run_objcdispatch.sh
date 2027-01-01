#!/usr/bin/env bash
# Phase 1: call @objc methods by selector name via the ObjC runtime dispatch
# helpers (dw_objc_msg0/msg1) on both NSObject-based and pure ObjC classes.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/objcdispatch.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
expected="$(printf 'inc=[1, 2, 3] add=13\npure=99')"
if [ "$out" = "$expected" ]; then echo "PHASE1_OBJCDISPATCH_PASS"; else echo "PHASE1_OBJCDISPATCH_FAIL"; exit 1; fi
