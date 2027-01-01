#!/usr/bin/env bash
# P27.3z+23: real behaviour for containerBackground, contentMargins, scenePadding,
# colorScheme, textScale, strikethrough, transformEffect, projectionEffect,
# rotation3DEffect, visualEffect, help, symbolEffect.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/p273c.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
cbg=red=false count=1 bgs=1
margins=frames=M:34,8,11,16|S:35,50,8,16
textfx=bigger=false scales=["default"] strike=1 stroke=true
transform=shifted=false origin=true
projection=shifted=false origin=true
rot3d=rotate=true ops=1
visual=effect=1 help=["hint"] sym=["effect"]
P273C_TEST_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE27_SWIFTUI_EFFECTS_PASS"; else echo "PHASE27_SWIFTUI_EFFECTS_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
