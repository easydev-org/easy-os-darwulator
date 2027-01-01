#!/usr/bin/env bash
# Phase 1: NSNotification object API + NSNotificationCenter observer/selector
# delivery (add/post/remove), layered over Rust CFNotificationCenter.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
if [ "$out" = "$(printf 'hits=1\nnote=com.test.note obj=true\nafter=1')" ]; then echo "PHASE1_NOTIFY_PASS"; else echo "PHASE1_NOTIFY_FAIL"; exit 1; fi
