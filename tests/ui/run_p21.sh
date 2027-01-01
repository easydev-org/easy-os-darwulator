#!/usr/bin/env bash
# Phase 21: window server + desktop integration — compositor (desktop,
# menu bar, Dock, windows in z-order with title bars + traffic lights +
# focus ring), windows (create/update/visibility/focus/key/main/minimize/
# zoom/fullscreen/close), global input routing to the focused window with
# window-local coordinates, system clipboard sync (NSPasteboard <-> window
# server), menu bar model + action dispatch, cursor + displays (NSScreen),
# drag-and-drop session (begin/drop target/kind/data), NSWorkspace /
# NSRunningApplication (process table, launch/activate/hide/unhide/terminate),
# NSDistributedNotificationCenter, NSAppleEventManager (open URL/documents),
# and .app bundle layout via NSBundle (Contents/Info.plist, MacOS, Resources).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/p21.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
bundle=bid=com.example.demo name=DemoApp ver=2.1 res=/tmp/dw_p21_Demo.app/Contents/Resources/hello.txt exe=/tmp/dw_p21_Demo.app/Contents/MacOS/Demo
workspace=info=com.example.demo DemoApp exec=true launch=DemoApp
running=count=1 front=DemoApp bid=com.example.demo
running2=count=2 active=Second activate=true hide=true hidden=true unhide=true
windows=count=2 key=Window Two xy=70,80 wh=140x90 id1=1 id2=2
composite=blue=true afterFocus1=true afterFocus2=true
scene=w1=255,0,0 bg=true menubar=237,237,237 dock=true
chrome=titlebar=true closeBtn=true mbh=24 tbh=28 dockh=28
input=hit1=1 tgt1=Window One local=10,70 events=1 hit2=2 tgt2=Window Two keyWin=2 keycode=4
windowops=minimizedPx=true zoomed=1 1024x744 full=1 1024x768 restore=140x90
clipboard=get=window server clip set2=true pull=true value=magic
menu=count=12 first=DemoApp// second=Quit Demo disabled=true select=true action=picked
cursor=123,45 kind=2 ns=2 displays=1 screens=2 main=1024x768 scale=1.0 vis=716
dist=sel=true block=true count=2
appleevent=open=true doc=true url=https://example.com/file docs=true dispatched=2
dragdrop=targetMatch=true kind=public.utf8-plain-text data=payload types=1 session=1
lifecycle=windowsAfterClose=1 appsAfterTerminate=1
P21_TEST_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE21_WINSRV_DESKTOP_PASS"; else echo "PHASE21_WINSRV_DESKTOP_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
