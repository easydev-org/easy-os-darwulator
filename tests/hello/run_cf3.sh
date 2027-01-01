#!/usr/bin/env bash
# Phase 1: CFRunLoop timer/source delivery, CFAbsoluteTimeGetCurrent,
# CFNotificationCenter local post/observer callbacks.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/cf3.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
expected="$(printf 'time_ok=true\ntimer_fired=1\nnote=1 name=com.example.ping')"
if [ "$out" = "$expected" ]; then echo "PHASE1_CF3_PASS"; else echo "PHASE1_CF3_FAIL"; exit 1; fi
