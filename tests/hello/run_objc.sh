#!/usr/bin/env bash
# Phase 0: run a Swift `@objc` x86_64 Mach-O through our Rust loader, libSystem
# and objc4 runtime; MyThing().ping() must return 7 via ObjC message dispatch.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q )
out="$(timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/objc.swift.macho" 2>/dev/null)"
echo "$out"
test "$out" = "dw_report=7" && echo "PHASE0_OBJC_PASS" || { echo "PHASE0_OBJC_FAIL"; exit 1; }
