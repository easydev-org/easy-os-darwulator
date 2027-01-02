#!/usr/bin/env bash
# Batch QEMU gate: run the Foundation probes that pass inside the easyos
# darwinserver (each compared against the host run.sh expectation).
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
PROBES="${*:-nscalendar locale datecal extapi2 extapi3 extapi4 urlattr notify swiftcast values codable notifyblock predicate collections relfmt extra enhance attach opsdep objects ops}"
pass=0; fail=0
for p in $PROBES; do
  out="$(QEMU_TIMEOUT="${PROBE_TIMEOUT:-120}" bash "$HERE/run_foundation_probe.sh" "$p" 2>&1 | tail -1)"
  printf '  %-14s %s\n' "$p" "$out"
  case "$out" in *PASS) pass=$((pass+1));; *) fail=$((fail+1));; esac
done
echo "foundation_qemu_probes: $pass passed, $fail failed"
[ "$fail" -eq 0 ] && echo "PHASE_QEMU_FOUNDATION_PROBES_PASS" || echo "PHASE_QEMU_FOUNDATION_PROBES_FAIL"
[ "$fail" -eq 0 ]
