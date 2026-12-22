#!/usr/bin/env bash
# Phase 1: official-named Foundation module (libFoundation.dylib):
#   NSString / NSNumber / NSArray / NSDictionary / NSData / NSURL as Swift
#   `@objc` NSObject subclasses backed by Rust CoreFoundation, imported with
#   plain `import Foundation` and called via Swift API + ObjC runtime.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
cargo build --release -q 2>/dev/null
out="$(DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE}" ./target/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
expected="$(printf 'app=42\ns=via Foundation module len=21\nnum=-42 dbl=2.5 isf=0\narr=2 s0=via Foundation module n1=-42\ndict=2 answer=42 name=via Foundation module missing=true\ndata=4 ok=true\nurl=/usr/local/bin/tool.swift last=tool.swift ext=swift app=file:///usr/local/bin/tool.swift/data.bin\nclass=NSString')"
if [ "$out" = "$expected" ]; then echo "PHASE1_FOUNDATION_PASS"; else echo "PHASE1_FOUNDATION_FAIL"; exit 1; fi
