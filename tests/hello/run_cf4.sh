#!/usr/bin/env bash
# Phase 1: CFURL file paths / components / file-system representation / appending.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/cf4.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
expected="$(printf 'path=/usr/local/bin/tool.swift last=tool.swift ext=swift\nrepr=true /usr/local/bin/tool.swift\nstr=file:///home/note.txt')"
if [ "$out" = "$expected" ]; then echo "PHASE1_CF4_PASS"; else echo "PHASE1_CF4_FAIL"; exit 1; fi
