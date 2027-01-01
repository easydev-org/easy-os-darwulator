#!/usr/bin/env bash
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 15 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
any1=true true false NSNumber
any2=true true true true
any3=9 hi true
any4=9
opt1=2.5 true true
cont1=true 1 true
cont2=val true
cls1=true true false true false
cls2=7 true true true
cls3=true 7 true
round=true true 9
nil=true
nil2=true 4
fmt=12 7 1.5 ff
fmt2=obj=z
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE1_SWIFTCAST_PASS"; else echo "PHASE1_SWIFTCAST_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
