#!/usr/bin/env bash
# GUI application loading matrix (L2): try to load a real macOS .app bundle's
# main executable under darwulator-rt and report the first gap (missing dylib,
# unresolved symbol, or crash).  The .app binaries are NOT stored in the repo
# (they are large GUI apps); pass a directory of unpacked .app bundles or set
# DW_GUI_APPS_DIR.
#
# Usage: tests/gui_apps/run.sh [dir-with-.app-bundles]
#        (default: $DW_GUI_APPS_DIR, or $TMPDIR/gui_apps)
# Exit: 0 always (a matrix tool); prints one summary line per app:
#   <app>: WINDOW_CREATED title=... (window server dw_ws_window_create called)
#        | LOAD_OK | CRASH | <first gap>
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
RT=./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt
DIR="${1:-${DW_GUI_APPS_DIR:-${TMPDIR:-/tmp}/gui_apps}}"
if [ ! -d "$DIR" ]; then
  echo "gui_apps: no app directory at $DIR (unpack .app bundles there, e.g. Rectangle.app)"
  exit 0
fi
BASE="$ROOT/tests/tier2:$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/cxx"
for app in "$DIR"/*.app; do
  [ -d "$app" ] || continue
  name="$(basename "$app" .app)"
  # CFBundleExecutable from Info.plist (fallback: app name)
  exe="$app/Contents/MacOS/$name"
  if [ -f "$app/Contents/Info.plist" ]; then
    e="$(grep -A1 'CFBundleExecutable' "$app/Contents/Info.plist" | sed -n 's/.*<string>\(.*\)<\/string>.*/\1/p' | head -1)"
    [ -n "$e" ] && [ -f "$app/Contents/MacOS/$e" ] && exe="$app/Contents/MacOS/$e"
  fi
  [ -f "$exe" ] || { echo "$name: NO_EXECUTABLE"; continue; }
  libdirs="$BASE:$app/Contents/Frameworks:$app/Contents/MacOS"
  raw="$(DW_WS_TRACE=1 DARWULATOR_LIBDIRS="$libdirs" timeout 15 "$RT" "$exe" 2>&1)"
  rc=$?
  win="$(printf '%s\n' "$raw" | grep -m1 '^WINDOW_CREATE ' || true)"
  out="$(printf '%s\n' "$raw" | grep -vE 'loaded image|initializer\(s\)|^WINDOW_CREATE |^WINDOW_TITLE ' | head -1)"
  if [ -n "$win" ]; then
    echo "$name: WINDOW_CREATED ${win#WINDOW_CREATE }"
  elif [ -n "$out" ]; then
    echo "$name: ${out#\[darwulator\] error: }"
  elif [ "$rc" = 0 ] || [ "$rc" = 124 ]; then
    echo "$name: LOAD_OK (ran, no immediate error; rc=$rc)"
  else
    echo "$name: CRASH (all symbols resolved, runtime signal rc=$rc)"
  fi
done
