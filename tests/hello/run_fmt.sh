#!/usr/bin/env bash
# Phase 1: CFStringCreateWithFormatAndArguments / CFStringAppendFormatAndArguments
# (va_list form, Darwin ABI) driven from Swift with withVaList.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/fmt3.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
expected="$(printf 'fmt=int=42 hex=ff\napp=int=7 hex=10')"
if [ "$out" = "$expected" ]; then echo "PHASE1_FMT_PASS"; else echo "PHASE1_FMT_FAIL"; exit 1; fi
