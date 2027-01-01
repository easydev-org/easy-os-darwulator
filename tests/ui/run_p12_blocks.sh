#!/usr/bin/env bash
# Phase 12d: block-backed IMPs (imp_implementationWithBlock / imp_getBlock /
# imp_removeBlock) with a register-shifting trampoline: block invoke ABI
# (block, self, _cmd, args...) vs ObjC IMP ABI (self, _cmd, args...).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/p12_blocks.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
imp=true blockRoundtrip=true
trampoline=777
replaced=true
block_result=777 before=1
removed=true after=true
restored=1
P12_BLOCKS_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE12_BLOCKS_PASS"; else echo "PHASE12_BLOCKS_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
