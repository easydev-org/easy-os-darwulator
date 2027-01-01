#!/usr/bin/env bash
# Phase 9b: TrueType text pipeline — real DejaVuSans glyph outlines rendered
# with analytic anti-aliasing, multi-line layout and multilineTextAlignment.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/vector_text.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
glyph_A=ink=true top=true legL=true legR=true hole=true corner=true
slash=partial=true full=true
multiline=band1=true gap=true band2=true
centered=left=0 mid=true right=0
texts=Line1
Line2|Centered
VECTOR_TEXT_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE9_VECTOR_TEXT_PASS"; else echo "PHASE9_VECTOR_TEXT_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
