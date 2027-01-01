#!/usr/bin/env bash
# Phase 1: Data(contentsOf:)/write(to:) URL I/O with thrown NSError,
# NSArray sortUsingSelector("compare:"), NSString compare/options/contains,
# NSMutableString set/insert/delete/replace, NSURLComponents ObjC bridge,
# NSArray mutable identity semantics (objectAt returns inserted object).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
rm -f /tmp/dw_extapi2_data.bin
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 15 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
data1=4 1 4 0 4
data2=true
data3=3 [9, 8, 7]
sortsel=apple,orange,pear
cmp=true false true true
rng=1 1 2 5
mstr=Hllo, world
uc=https example.com 8443 /a/b x=1&y=2 frag
ucq=2 true https://u:p@example.com:8443/a/b?x=1&y=2#frag
ident2=true id
uc2=https://example.org/new?k=v
uc3=a.test /p 2 q
ident=1 a
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE1_EXTAPI2_PASS"; else echo "PHASE1_EXTAPI2_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
