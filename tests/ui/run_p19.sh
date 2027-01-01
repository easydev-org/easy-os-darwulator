#!/usr/bin/env bash
# Phase 19: SwiftUI v2 — gestures (drag/hover/long-press), context menus,
# toolbar items, searchable, safeAreaInset, popover, ViewThatFits, custom
# Layout protocol (generic sizeThatFits/placeSubviews), Menu, DisclosureGroup,
# OutlineGroup, TimelineView, Table, ShareLink, AsyncImage, redacted/privacy,
# accessibility/shortcut modifiers, preferredColorScheme environment, typed
# NavigationPath, Tab builder selection, and NSHostingView/NSViewRepresentable.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/p19.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
gestures=kinds=drag,hover,longPress drags=true
menus=context=1 items=Copy toolbar=true search=query safe=1 popover=1
viewThatFits=texts=Narrow
viewThatFits2=texts=Wide Label Here
customLayout=red=false green=false
menu=texts=Actions,[menu:One]
disclosure=texts=Details,Inner
outline=texts=A,A1,A2,B
timeline=texts=tick
table=texts=[table:2]
share=texts=Share it,[share]
async=texts=loading
redacted=texts=Secret,Hidden,Clear ax=clear-label shortcut=c
colorscheme=texts=scheme=dark
hosting=ink=true
representable=texts=Host
navpath=count=2 empty=false
navpath2=count=1
tabscene=title=WindowGroup win=Main texts=TabA
P19_TEST_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE19_SWIFTUI_V2_PASS"; else echo "PHASE19_SWIFTUI_V2_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
