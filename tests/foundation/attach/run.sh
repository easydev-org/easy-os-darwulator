#!/usr/bin/env bash
# Phase 1: NSTextAttachment + NSAttributedString attribute keys/attachment
# helpers, NSKeyedArchiver $classes inheritance chains (NSString/NSNumber>,
# NSValue), CF wrapper identity reuse (same CF pointer -> same wrapper; keyed
# archive dedup), NSFileManager enumeration options (descendants/hidden) and
# directory attributes edge cases.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
rm -rf /tmp/dw_attr2_fm
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 15 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
att1=￼ 1 1 true 4 public.png
att2=1 true true true
att3=NSFont NSColor NSLink
archcls=NSString=NSString>NSObject
archcls2=NSNumber=NSNumber>NSValue>NSObject
ident1=true 1 z
ident2=true 1 q
ident3=true same same
fmenum=5 .hidden,.hidden/h.txt,a.txt,sub,sub/b.txt | 3 .hidden,a.txt,sub | 3 a.txt,sub,sub/b.txt
fmattr=true true NSFileTypeDirectory true true
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE1_ATTACH_PASS"; else echo "PHASE1_ATTACH_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
