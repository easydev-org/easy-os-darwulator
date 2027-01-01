#!/usr/bin/env bash
# Phase 1: Foundation fs shims routed through the FsSession abstraction
# (crates/libsystem/src/fs_session.rs). Installs the in-memory FsSession and
# verifies NSFileManager/NSString/NSData all read/write/list/remove via it and
# do NOT touch the host filesystem.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(printf 'memfs=1 1 via FsSession 13 hello.txt 13 1 dir=1\nhostHidden=true\nremoved=1 gone=true')"
if [ "$out" = "$want" ]; then echo "PHASE1_FSSESSION_PASS"; else echo "PHASE1_FSSESSION_FAIL"; exit 1; fi
