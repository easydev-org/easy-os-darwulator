#!/usr/bin/env bash
# P2.1 CoreText gate: CTFont full surface (metrics, traits, path-for-glyph,
# glyph bounding rects, CTFontDrawGlyphs) and the CGFont bridge.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
font=name=DejaVuSans units=2048 glyphs=true asc=29 desc=7
metrics=box=true matrix=true underline=true slant=0.0
traits=normal=true bold=true italic=false mono=true
path=glyph=true nonnil=true box=true
bounds=union=true rect0=true rect1=true
draw=ink=true
cgfont=name=DejaVuSans upem=2048 glyphs=true asc=1901 desc=-483 adv=true
cgbbox=w=true h=true stem=true italic=0.0
cginit=bold=true missing=true roundtrip=true
attrs=size=32 name=DejaVuSans copy=true
lineinfo=range=0,11 off6=true pen=108
trunc=w=93 end=Hell… mid=H...d
justify=w=400 bounds=true
frameinfo=path=200x300 len=44 lines=5 typesetter=true ver=true
typesetter=n=5 glyphs=5 w=82
run=count=5 g0=true pos=true adv=true tw=82 asc=29 range=5
caret=idx=true count=6
typeids=true
para=align=2 indent=12 break=4 mult=1.5 min=20 max=40 psp=6 psb=3 copy=true
fontdesc=name=DejaVuSans-Bold size=20 copy=DejaVuSansMono family=DejaVuSans
fontcoll=avail=3 fam=1 query=2 spec=true spec2=true
harfbuzz=glyphs=5 width=85 plain=85 kern=true adv=[19, 21, 10, 14, 19] pos=[0, 19, 41, 51, 66]
harfbuzz=fi=1 vs 2 w=20
fallback=has=true missing=true
copyfamily=name=DejaVuSerif size=20
vertical=trans=true carets=1 pos=true
glyphinfo=glyph=true name=true coll=5
texttab=align=2 loc=100 type=true
ruby=text=true none=true
fontmgr=fams=true ps=true urls=true
fontmgr=register=true scope=true unregister=true supported=true
runmore=adv=true origin=true bounds=true
typesetter2=len=16 width=0 lines=9
cparams=line=12 asc=11 desc=2 frameOps=0 ink=true
CORETEXT_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_CORETEXT_PASS"; else echo "MODERN_CORETEXT_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
