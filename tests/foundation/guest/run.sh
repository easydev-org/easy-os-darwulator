#!/usr/bin/env bash
# Phase 1: guest task entry + fault-endpoint dispatch on easyrt: map a guest
# stub page into a VSpace, create a task there (create_task_in_vspace), set its
# fault endpoint + syscall delegation, receive the delegated fault Call with the
# guest tid as badge, read/edit the TCB register context and resume it.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
cargo build --release -q 2>/dev/null
out="$(TZ=UTC timeout 15 ./target/release/darwinserver --selftest-guest 2>/dev/null)"
printf '%s\n' "$out"
grep -q '^guest=tid=[0-9]* handled=[1-9][0-9]* kinds=\[[0-9, ]*\] badge_ok=true pc_ok=true$' <<<"$out" \
  && grep -q 'PHASE1_GUEST_PASS' <<<"$out" && echo "PHASE1_GUEST_PASS" || { echo "PHASE1_GUEST_FAIL"; exit 1; }
