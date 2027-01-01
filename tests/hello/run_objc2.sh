#!/usr/bin/env bash
# Phase 0: @objc classes + @objc protocol + NSObject base running on the real
# libswiftCore.dylib and our Rust objc runtime (ObjC dispatch + Swift stdlib).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/objc2.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
expected="$(printf 'ping=7 add=42\nreq=42')"
if [ "$out" = "$expected" ]; then echo "PHASE0_OBJC2_PASS"; else echo "PHASE0_OBJC2_FAIL"; exit 1; fi
