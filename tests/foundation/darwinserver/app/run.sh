#!/usr/bin/env bash
# Phase 1: Foundation app running under darwinserver with the easyos FsSession
# wire-protocol client installed as the fs backend (backed by a CUBEIMG1 image
# served with the imagefs_rs request/reply layout) and the easyrt-shaped
# VSpace/Frame Vmm.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../../.." && pwd)"
cd "$ROOT"
cargo build --release -q 2>/dev/null
python3 "$HERE/../../imagefs/mkimg.py" /tmp/dw_cubeimg1.img >/dev/null
out="$(TZ=UTC DARWULATOR_LIBDIRS="$HERE/../../../swiftlibs:$HERE/../..:$ROOT/swift/ObjectiveC" ./target/release/darwinserver --fs-image /tmp/dw_cubeimg1.img "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
dsfs=hello from CUBEIMG1 5 250 hostname,motd dir=1 missing=true
dsfs2=NSFileTypeRegular 5 write=0
dsjson=true 9
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE1_DARWINSERVER_APP_PASS"; else echo "PHASE1_DARWINSERVER_APP_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
