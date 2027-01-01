#!/usr/bin/env bash
# Phase 18: AppKit completeness — NSViewController lifecycle + sheet/modal
# presentation, NSTableView (data source/delegate/selection/sort/render/
# double-click), NSOutlineView (expand/collapse/levels), NSCollectionView
# (grid layout/selection), Auto Layout v2 (priorities + intrinsic sizes +
# fitting size), NSPasteboard, NSUndoManager, NSBitmapImageRep PNG encode +
# decode, NSOpenPanel/NSSavePanel, NSStatusBar/NSToolbar, NSDocument/
# NSDocumentController, NSTrackingArea/NSLayoutGuide/accessibility, window
# sheets and zoom.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/p18.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
vc=loaded=true appeared=will,did, sheet=1
vc2=presented=true
table=rows=3 cols=2 cell=two
table2=selected=2 n=1
table3=sort=sorted first=one
table4=renderInk=true
table5=action=1
outline=collapsed=2 first=Fruits
outline2=expanded=4 levels=[0, 1, 1, 0] lvl1=1
outline3=collapsed=2
collection=items=5 visible=5 frames=70.0,0.0
collection2=sel=1 itemSel=true
autolayout=label=10.0,10.0,true,true btn=true,true
autolayout2=fit=true
pasteboard=hello paste count=true types=true
pasteboard2=objs=1
undo=can=true count=1 name=Increment
undo2=val=2 redo=true
undo3=val=4 canUndo=true
bitmap=png=true px00=255,0 px11=255,255
savepanel=rc=1 url=/tmp/out.txt
openpanel=urls=1 multi=true
statusbar=items=1 title=S menu=1 toolbar=1
document=count=1 name=Doc edited=false
view2=tracking=1 guides=1 ax=button role=AXButton
sheet=open=1 visible=true parent=true
sheet2=closed=0 rc=2
zoom=zoomed=true size=1000.0x800.0
zoom2=restored=200.0x100.0
P18_TEST_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE18_APPKIT_PASS"; else echo "PHASE18_APPKIT_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
