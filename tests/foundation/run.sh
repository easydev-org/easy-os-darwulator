#!/usr/bin/env bash
# Phase 1: Foundation module usable from app Swift code:
#   `import Foundation` (shim: DarwulatorObjC/NSObject header + swiftmodule)
#   `import DarwulatorFoundation` (DNString/DNNumber/DNArray/DNDictionary/DNData)
# plus app-defined @objc classes and ObjC runtime dispatch.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
cargo build --release -q 2>/dev/null
out="$(DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE}" ./target/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
expected="$(printf 'app=42\ns=via foundation module len=21\nclass=AppThing')"
if [ "$out" = "$expected" ]; then echo "PHASE1_FOUNDATION_PASS"; else echo "PHASE1_FOUNDATION_FAIL"; exit 1; fi
