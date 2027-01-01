#!/usr/bin/env bash
# Phase 1: easyos rootfs image (CUBEIMG1) served as an FsSession backend.
# Builds a CUBEIMG1 image, installs it via dw_fs_install_image (the same image
# format the easyos imagefs_rs server serves over the FsSession protocol), and
# exercises NSFileManager / NSString / NSData against it: read files, list
# dirs, stat, attributes, read-only write failure, host fs hidden.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
IMG="${TMPDIR:-/tmp}/dw_cubeimg1.img"
python3 "$HERE/mkimg.py" "$IMG" >/dev/null
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
install=1
img=hello from CUBEIMG1 5 250 hostname,motd
img2=dir=1 file=1 missing=true size=5
img3=NSFileTypeRegular 5
img4=write=0 hostHidden=true
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE1_IMAGEFS_PASS"; else echo "PHASE1_IMAGEFS_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
