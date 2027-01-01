#!/usr/bin/env bash
# P27.6: AppKit Apple-ABI surface behaviour test — 162 generated surface types
# (NSATSTypesetter/NSAccessibilityCustomAction/NSBrowser/NSMatrix/NSScrubber/
# NSText*/NSWindow/NSCollectionLayout*/...), plus real behaviour for NSColor,
# NSFont, NSBezierPath, views/controls/window, NSLayoutConstraint/NSLayoutGuide,
# NSAlert, NSMenu, NSPasteboard and NSNotificationCenter.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..:$HERE/../../ui/libs}" timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
types=162
color=true true true true true 1.0 ff8000
font=13 13 .SFNS-Mono false true true true
path=2 0 0 5
view=100x80 sub=3 label=hello btn=OK state=1 scroll=true
window=P27H 300x200 style=3 visible=true
layout=1 20 true
alert=hi info 1
menu=Main 1 Open
pasteboard=hello true
notify=1
controls=1 80 0 0 true 0 0 true
P27H_TEST_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE27_APPKIT_SURFACE_PASS"; else echo "PHASE27_APPKIT_SURFACE_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
