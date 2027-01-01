#!/usr/bin/env bash
# Phase 1: block-based NSNotificationCenter.addObserverForName(_:object:queue:usingBlock:)
# over the real block ABI (__Block_copy heap copy + descriptor copy/dispose helpers,
# __NSConcreteStackBlock/__NSConcreteMallocBlock) and NSOperationQueue.mainQueue().
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
if [ "$out" = "$(printf 'blockHits=10\nafterRemove=10\nqueue=main')" ]; then echo "PHASE1_NOTIFYBLOCK_PASS"; else echo "PHASE1_NOTIFYBLOCK_FAIL"; exit 1; fi
