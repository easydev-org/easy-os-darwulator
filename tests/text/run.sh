#!/usr/bin/env bash
# Phase 16: CoreText + TrueType font pipeline — real DejaVuSans font parsing
# (head/hhea/maxp/hmtx/cmap/loca/glyf/kern), glyph advances + kerning, outline
# rasterization with analytic AA, attributed runs, line breaking, framesetter
# and CTFrameDraw.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/libs}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
font=DejaVuSans size=32.0 glyphs=true asc=true desc=true
adv=true hasA=true hasCJK=false
measure=true true width=81.109375
line=glyphs=5 w=81.109375 asc=true
raster=ink=true
bbox=inrange=true h=true
attr=runs=2 glyphs=4
attrdraw=red=true blue=true
wrap=lines=true lines=["The", "quick", "brown", "fox", "jumps", "over the", "lazy dog"]
frame=lines=7 origins=7 centered=true
framedraw=ink=true
outline=contours=2 pts=true total=true
CORETEXT_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE16_CORETEXT_PASS"; else echo "PHASE16_CORETEXT_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
