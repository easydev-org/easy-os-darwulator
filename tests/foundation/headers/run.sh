#!/usr/bin/env bash
# Phase 1: Foundation module headers declare the NS* class interfaces
# (swift/Foundation/include/Foundation/*.h). An Objective-C program importing
# <Foundation/Foundation.h> compiles with clang -fmodules and runs against
# libFoundation.dylib via the darwulator runtime.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
hdrC=hdr-decl len=8 n=42 arr=2
hdrD=2024-05-01
hdrE=hdr-decl
hdrF=https example.com /p 8443
hdrG=1 1
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE1_HEADERS_PASS"; else echo "PHASE1_HEADERS_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
