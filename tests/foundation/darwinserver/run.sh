#!/usr/bin/env bash
# Phase 1: darwinserver backend — the dyld loader runs over the real easyrt
# VSpace/Frame Vmm (RealEasyrtSys: easyrt::frame_create / vspace_create /
# vspace_map_rights / vspace_protect per Mach-O page; the vendored easyrt crate
# implements them on base-linux over the backing memfd frame store), and the
# easyos FsSession wire protocol client (SOP_SIZE/SOP_READ/SOP_STAT/SOP_READDIR,
# reply envelope bit63=err/bit62=dir, SESS_HDR=256 buffer layout) talks to a
# real easyrt per-client fs session server (serve_server_session) serving a
# CUBEIMG1 image over SharedBuffer + session RPC.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
cargo build --release -q 2>/dev/null
python3 "$HERE/../imagefs/mkimg.py" /tmp/dw_cubeimg1.img >/dev/null
out="$(TZ=UTC ./target/release/darwinserver --selftest /tmp/dw_cubeimg1.img "$HERE/../values/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
grep -q '^fsclient=motd="hello from CUBEIMG1" etc=\["hostname", "motd"\] size=5 dir=true missing=true calls=easyrt$' <<<"$out" \
  && grep -qE '^dyld=base=0x100000000 libs=6 inits=5 mapped_pages=15 frames=([0-9]+) maps=\1 protects=\1$' <<<"$out" \
  && grep -q 'PHASE1_DARWINSERVER_PASS' <<<"$out" && echo "PHASE1_DARWINSERVER_PASS" || { echo "PHASE1_DARWINSERVER_FAIL"; exit 1; }
