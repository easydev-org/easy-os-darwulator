#!/usr/bin/env bash
# Phase 1: darwinserver backend — the dyld loader runs over an easyrt-shaped
# VSpace/Frame Vmm (SimEasyrtSys: backing memfd sliced into 4 KiB frames mapped
# with MAP_SHARED|MAP_FIXED into a VSpace; EasyrtVmm does frame_create /
# vspace_map_rights / vspace_protect per Mach-O page), and the easyos FsSession
# wire protocol client (SOP_SIZE/SOP_READ/SOP_STAT/SOP_READDIR, reply envelope
# bit63=err/bit62=dir, SESS_HDR=256 buffer layout) reads a CUBEIMG1 image
# through an in-process imagefs-protocol server.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
cargo build --release -q 2>/dev/null
python3 "$HERE/../imagefs/mkimg.py" /tmp/dw_cubeimg1.img >/dev/null
out="$(TZ=UTC ./target/release/darwinserver --selftest /tmp/dw_cubeimg1.img "$HERE/../values/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
grep -q '^fsclient=motd="hello from CUBEIMG1" etc=\["hostname", "motd"\] size=5 dir=true missing=true calls=6$' <<<"$out" \
  && grep -qE '^dyld=base=0x100000000 libs=6 inits=5 mapped_pages=15 frames=([0-9]+) maps=\1 protects=\1$' <<<"$out" \
  && grep -q 'PHASE1_DARWINSERVER_PASS' <<<"$out" && echo "PHASE1_DARWINSERVER_PASS" || { echo "PHASE1_DARWINSERVER_FAIL"; exit 1; }
