#!/usr/bin/env bash
# Phase 0: run the prebuilt Swift x86_64 Mach-O through our Rust loader + libSystem.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q )
out="$(timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/hello.swift.macho")"
echo "$out"
echo "$out" | grep -q "hello darwin from swift mach-o" && echo "PHASE0_PASS" || { echo "PHASE0_FAIL"; exit 1; }
