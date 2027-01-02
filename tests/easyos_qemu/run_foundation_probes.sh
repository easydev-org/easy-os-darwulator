#!/usr/bin/env bash
# Batch QEMU gate: run the Foundation probes that pass inside the easyos
# darwinserver (each compared against the host run.sh expectation).
set -u
# UI-dependent probes need a longer per-probe timeout (22 dylibs in QEMU)
DEFAULT_TIMEOUT=150
HERE="$(cd "$(dirname "$0")" && pwd)"
PROBES="${*:-nscalendar locale datecal extapi2 extapi3 extapi4 urlattr notify swiftcast values codable notifyblock predicate collections relfmt extra enhance attach opsdep objects ops p22 p22b p22c p22d p27g p27h plcodable archives}"
pass=0; fail=0
for p in $PROBES; do
  out="$(QEMU_TIMEOUT="${PROBE_TIMEOUT:-$DEFAULT_TIMEOUT}" bash "$HERE/run_foundation_probe.sh" "$p" 2>&1 | tail -1)"
  printf '  %-14s %s\n' "$p" "$out"
  case "$out" in *PASS) pass=$((pass+1));; *) fail=$((fail+1));; esac
done
echo "foundation_qemu_probes: $pass passed, $fail failed"
[ "$fail" -eq 0 ] && echo "PHASE_QEMU_FOUNDATION_PROBES_PASS" || echo "PHASE_QEMU_FOUNDATION_PROBES_FAIL"
[ "$fail" -eq 0 ]
