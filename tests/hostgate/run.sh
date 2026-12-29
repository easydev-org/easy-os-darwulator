#!/usr/bin/env bash
# Host-OS boundary gate: direct host API usage outside crates/hostsys must
# never grow (see tools/host_gate.py; baseline tests/abi/host_baseline.json).
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
if python3 tools/host_gate.py > "$ROOT/tmp_host_gate.out" 2>&1; then
  rm -f "$ROOT/tmp_host_gate.out"
  echo "HOST_GATE_PASS"
else
  cat "$ROOT/tmp_host_gate.out"
  rm -f "$ROOT/tmp_host_gate.out"
  echo "HOST_GATE_FAIL"
  exit 1
fi
