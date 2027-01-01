#!/usr/bin/env bash
# Phase 1: ObjC class registry (__objc_classlist -> objc_getClass/class_getName/
# class_getSuperclass/class_getInstanceSize) across images, inheritance and
# property/method dispatch.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/objcmap.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
expected="$(printf 'name=Derived super=Base size>=8=true base=Base\nvals=20 22 1 2')"
if [ "$out" = "$expected" ]; then echo "PHASE1_OBJCMAP_PASS"; else echo "PHASE1_OBJCMAP_FAIL"; exit 1; fi
