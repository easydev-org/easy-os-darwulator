#!/usr/bin/env bash
# Run one tests/foundation/<name> probe inside the easyos QEMU darwinserver
# and compare its output with the expectation taken from the host run.sh.
#   usage: run_foundation_probe.sh <name>   (e.g. nscalendar, locale, ...)
# Expectations supported (auto-detected from run.sh):
#   * heredoc block:   want/expected="$(cat <<'EXP' ... EXP )"
#   * single printf:   if [ "$out" = "$(printf 'a\nb')" ]
#   * grep checks:     grep -q "..." <<<"$out" ... (codable style)
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
PROBE="${1:-}"
PDIR="$ROOT/tests/foundation/$PROBE"
[ -f "$PDIR/app.swift.macho" ] || { echo "no probe $PROBE"; exit 1; }
OUT="${QEMU_OUT:-${TMPDIR:-/tmp}/dw_qemu_fp_$PROBE}"
DW_EASYOS_SWIFT=1 DW_EASYOS_FOUNDATION=1 DW_EASYOS_FOUNDATION_APP=1 \
  DW_EASYOS_PROBE="$PDIR/app.swift.macho" QEMU_OUT="$OUT" QEMU_TIMEOUT="${QEMU_TIMEOUT:-150}" \
  bash "$HERE/run_qemu_darwin.sh" >/dev/null 2>&1 || true
if grep -aq "DARWINSERVER_EASYOS_FAIL" "$OUT/serial.log" || ! grep -aq "DARWINSERVER_EASYOS_OK" "$OUT/serial.log"; then
  echo "PHASE_QEMU_PROBE_${PROBE}_FAIL(serial)"; exit 1
fi
# host run.sh captures stdout only (stderr dropped); QEMU serial merges both,
# so drop stderr-only lines (Swift NSLog writes to fd 2).
tr -d '\000' < "$OUT/serial.log" | sed -n '/^\[darwin-lator\] swift=inits_done; call_main$/,/^\[darwin-lator\] swift=rc=/p' | sed '1d;$d' | tr -d '\r' | grep -v '^nslog=' > "$OUT/probe.out" || true

exp="$(awk '
  /^(want|expected)="\$\(cat <<.EXP.$/ { inb=1; next }
  inb && /^EXP$/ { exit }
  inb { print }
' "$PDIR/run.sh")"
if [ -z "$exp" ] && grep -q '$(printf' "$PDIR/run.sh"; then
  exp="$(sed -n "s/.*=\s*\"\$(printf '\([^']*\)')\".*/\1/p" "$PDIR/run.sh" | head -1 | sed 's/\\n/\n/g')"
fi
if [ -n "$exp" ]; then
  if [ "$(printf '%s\n' "$exp")" = "$(cat "$OUT/probe.out")" ]; then
    echo "PHASE_QEMU_PROBE_${PROBE}_PASS"
  else
    echo "PHASE_QEMU_PROBE_${PROBE}_FAIL"
    diff <(printf '%s\n' "$exp") "$OUT/probe.out" | head -12 || true
    exit 1
  fi
else
  # grep-style expectation: evaluate the grep -q "pat" <<<"$out" checks from run.sh
  # against the QEMU output by replaying the check line with out=probe.out.
  chk="$(grep -n 'grep -q' "$PDIR/run.sh" | tail -1 | cut -d: -f2-)"
  if [ -z "$chk" ]; then echo "PHASE_QEMU_PROBE_${PROBE}_FAIL(no-expectation)"; exit 1; fi
  if out="$(cat "$OUT/probe.out")" bash -c "$chk" >/dev/null 2>&1; then
    echo "PHASE_QEMU_PROBE_${PROBE}_PASS"
  else
    echo "PHASE_QEMU_PROBE_${PROBE}_FAIL(grep)"
    exit 1
  fi
fi
