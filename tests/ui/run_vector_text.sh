#!/usr/bin/env bash
# Phase 9b: vector stroke font (anti-aliased capsule strokes), multi-line text
# layout, and multilineTextAlignment(.center).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
cargo build --release -q 2>/dev/null
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 20 ./target/release/darwulator-rt "$HERE/vector_text.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
glyph_A=apex=255 leg=255 corner=0 hole=0
slash=partial=true full=true
multiline=band1=true gap=true band2=true
centered=left=0 mid=true right=0
texts=Line1
Line2|Centered
VECTOR_TEXT_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE9_VECTOR_TEXT_PASS"; else echo "PHASE9_VECTOR_TEXT_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
