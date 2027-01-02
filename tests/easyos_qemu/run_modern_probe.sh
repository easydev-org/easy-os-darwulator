#!/usr/bin/env bash
# Run one tests/modern/<name> probe (probe.macho) inside the easyos QEMU
# darwinserver, with the UI dylib set + any extra tier2 libs, and compare
# against the host run.sh expectation.
#   usage: run_modern_probe.sh <name> [extra-libs...]
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
PROBE="${1:-}"; shift || true
PDIR="$ROOT/tests/modern/$PROBE"
BIN="$PDIR/probe.macho"
[ -f "$BIN" ] || { echo "no probe $PROBE"; exit 1; }
OUT="${QEMU_OUT:-${TMPDIR:-/tmp}/dw_qemu_mp_$PROBE}"
EXTRA="${*:-${DW_EASYOS_EXTRA_LIBS:-}}"
DW_EASYOS_SWIFT=1 DW_EASYOS_FOUNDATION=1 DW_EASYOS_FOUNDATION_UI=1 DW_EASYOS_EXTRA_LIBS="$EXTRA" \
  DW_EASYOS_FOUNDATION_APP=1 DW_EASYOS_PROBE="$BIN" QEMU_OUT="$OUT" QEMU_TIMEOUT="${QEMU_TIMEOUT:-150}" \
  bash "$HERE/run_qemu_darwin.sh" >/dev/null 2>&1 || true
if grep -aq "DARWINSERVER_EASYOS_FAIL" "$OUT/serial.log" || ! grep -aq "DARWINSERVER_EASYOS_OK" "$OUT/serial.log"; then
  echo "PHASE_QEMU_MODERN_${PROBE}_FAIL(serial)"; exit 1
fi
tr -d '\000' < "$OUT/serial.log" | sed -n '/^\[darwin-lator\] swift=inits_done; call_main$/,/^\[darwin-lator\] swift=rc=/p' | sed '1d;$d' | tr -d '\r' | grep -v '^nslog=' > "$OUT/probe.out" || true
exp="$(awk '
  /^(want|expected)="\$\(cat <<.EXP.$/ { inb=1; buf=""; next }
  inb && /^[A-Z0-9_]+\.?$/ { inb=0; if (buf ~ /offline/) off=buf; last=buf; next }
  inb { buf = buf $0 "\n" }
  END { printf "%s", (off != "" ? off : last) }
' "$PDIR/run.sh")"
exp="${exp%$'\n'}"
if [ -n "$exp" ]; then
  if ! printf '%s\n' "$exp" | grep -q '_PROBE_DONE\|_DONE' && [ "$(tail -1 "$OUT/probe.out" | grep -c '_DONE')" = "1" ]; then sed -i '$d' "$OUT/probe.out"; fi
  if [ "$(printf '%s\n' "$exp")" = "$(cat "$OUT/probe.out")" ]; then echo "PHASE_QEMU_MODERN_${PROBE}_PASS"
  else echo "PHASE_QEMU_MODERN_${PROBE}_FAIL"; diff <(printf '%s\n' "$exp") "$OUT/probe.out" | head -12; exit 1; fi
else
  echo "PHASE_QEMU_MODERN_${PROBE}_FAIL(no-expectation)"; exit 1
fi
