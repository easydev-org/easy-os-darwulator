#!/usr/bin/env bash
# P3.6 WebKit gate: WKWebView navigation history (loadHTMLString/goBack/goForward/
# goToBackForwardListItem, backForwardList), WKNavigationDelegate lifecycle,
# WKUserScript injection (documentStart/documentEnd), script message handlers
# (window.webkit.messageHandlers), findString, navigation policy cancel.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
out="$(printf '%s\n' "$out" | sed -E 's/^(pdf=ok=1 len=)[0-9]+/\1N/')"
printf '%s\n' "$out"
want="$(cat <<'EXP'
userscript=count=2 src=1 time=0/1
msghandler=added=1
nav=start=2 commit=2 finish=2 title=Page B canBack=1 canFwd=0
bfl=back=1 fwd=0 cur=Page B backTitle=Page A itemMinus1=Page A
back=title=Page A url=https://example.com/a canBack=0 canFwd=1 js=Page A|Page Aalpha hello
fwd=title=Page B url=https://example.com/b canBack=1 canFwd=0
goto=title=Page A canFwd=1
userscript=js=start:end
message=count=1 name=native body=ping-42
find=hit=1 miss=0
cancel=nav=1 title=Page A policy=0
world=1 name=1
snapshot=1 size=64x32 ok=1
pdf=ok=1 len=N magic=1
csslayout=red=255,0,0 green=0,255,0 white=255,255,255
WEBKIT_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_WEBKIT_PASS"; else echo "MODERN_WEBKIT_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi

# ---- P3.6: CSS box model depth (margin/padding/border/nested, flex row, inline spans + wrap, display:none) ----
out2="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/css2.macho" 2>/dev/null)"
printf '%s\n' "$out2"
want2="$(cat <<'EXP'
box=border=0,0,255 outside=255,255,255 pad=255,0,0 nested=0,255,0 at=(160,120)
box2=border=1 pad=1 nested=1 outside=1
flex=red=1 green=1 white=1
inline=red=1 green=1 text=1 blue=1 wrap=1 none=1
CSS2_PROBE_DONE
EXP
)"
if [ "$out2" = "$want2" ]; then echo "MODERN_WEBKIT_CSS2_PASS"; else echo "MODERN_WEBKIT_CSS2_FAIL"; diff <(printf '%s\n' "$want2") <(printf '%s\n' "$out2") || true; exit 1; fi
