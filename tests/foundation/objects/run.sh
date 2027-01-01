#!/usr/bin/env bash
# Phase 1: NSOrderedSet/NSMutableOrderedSet, NSByteCountFormatter,
# NSDateComponentsFormatter, and NSError userInfo/underlying-error semantics.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
oset=3 b a 1 2 true
moset=3 zero three one
moset2=abc arr=3 set=3 eq=1
bc1=0 bytes 1 byte 999 bytes
bc2=1.5 KB 1.5 KB
bc3=1 KB 1.5 KB 1 MB
bc4=1.5 MB 1.5 GB
bc5=1.5
bc6=1.5 KB (1500 bytes)
bc7=2 KB
dc1=1h 1m 1s
dc2=1 hour, 1 minute, 1 second
dc3=one hour, one minute, one second
dc4=1d 1h 1m 1s
dc5=2h 30m 5s
dc6=1h 2m 5s
dc7=1h
err=outer failed reason=because inner under=Inner:9 help=help
err2=val keys=5 desc=Error Domain=Outer Code=3 "outer failed"
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE1_OBJECTS_PASS"; else echo "PHASE1_OBJECTS_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
