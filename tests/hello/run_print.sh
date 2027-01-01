#!/usr/bin/env bash
# Phase 0: run a real Swift stdlib program (`print`) by loading the actual
# libswiftCore.dylib + libswiftSwiftOnoneSupport.dylib (x86_64 slices) through
# our loader/dyld, libSystem and objc runtime.
#
# The Swift dylibs are not committed; extract the x86_64 slices from
# swift-6.3.3-RELEASE-osx.pkg usr/lib/swift/macosx into tests/swiftlibs/ or
# point DARWULATOR_LIBDIRS at a directory containing them.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/print.swift.macho" 2>/dev/null)"
echo "$out"
test "$out" = "hello swift stdlib" && echo "PHASE0_SWIFTLIB_PASS" || { echo "PHASE0_SWIFTLIB_FAIL"; exit 1; }
