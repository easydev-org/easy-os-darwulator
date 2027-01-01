#!/usr/bin/env bash
# Phase 1: Codable JSONEncoder/JSONDecoder over the Rust CF JSON codec:
# encode/decode structs (nested, optionals, arrays, ints/doubles/bools),
# pretty-printed output, and error on invalid JSON.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
grep -q "dec=true widget 3 1.5 true \[\"a\", \"b\"\] opt=true" <<<"$out" && grep -q "^bad=error$" <<<"$out" && grep -q "\"ratio\": 0.5" <<<"$out" && echo "PHASE1_CODABLE_PASS" || { echo "PHASE1_CODABLE_FAIL"; exit 1; }
