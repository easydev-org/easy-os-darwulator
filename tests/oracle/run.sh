#!/usr/bin/env bash
# P23: oracle conformance runner.
#   * runs the cross-framework oracle app (tests/oracle/app.swift.macho) and
#     compares its stdout with the recorded golden fixture (golden.txt)
#   * renders the reference SwiftUI + window-chrome screenshot and compares
#     its pixels with the golden RGBA fixture with tolerance (<= 1% pixels may
#     differ by more than 8/255 per channel; image dimensions must match)
#   * runs the ABI conformance gate (Apple SDK surface vs our modules)
#   * runs the symbol-leak gate (our dylibs must export only Apple/documented
#     symbols)
#   * runs the dyld feature matrix and the Mach-O fuzz corpus
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
pass=0; fail=0
report() { printf '%-28s %s\n' "$1" "$2"; case "$2" in *_PASS) pass=$((pass+1));; *) fail=$((fail+1));; esac; }

# ---- 1. oracle stdout vs golden ----
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs}" timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
if [ "${DW_ORACLE_REGEN:-0}" = "1" ] || [ ! -f "$HERE/golden.txt" ]; then
  printf '%s\n' "$out" > "$HERE/golden.txt"
fi
if [ "$out" = "$(cat "$HERE/golden.txt")" ]; then report "oracle/output" "PHASE23_ORACLE_OUTPUT_PASS"; else
  report "oracle/output" "PHASE23_ORACLE_OUTPUT_FAIL"
  diff <(cat "$HERE/golden.txt") <(printf '%s\n' "$out") | head -20 || true
fi

# ---- 2. screenshot tolerance ----
shot_out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs}" timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/../ui/shot.swift.macho" 2>/dev/null || true)"
cp "${TMPDIR:-/tmp}/shot.rgba" "$HERE/shot.rgba" 2>/dev/null || true
if [ "${DW_ORACLE_REGEN:-0}" = "1" ] || [ ! -f "$HERE/golden_shot.rgba" ]; then
  cp "$HERE/shot.rgba" "$HERE/golden_shot.rgba"
fi
shot_res="$(python3 - "$HERE/golden_shot.rgba" "$HERE/shot.rgba" <<'PY'
import sys
a = open(sys.argv[1], "rb").read()
b = open(sys.argv[2], "rb").read()
if len(a) != len(b):
    print("PHASE23_ORACLE_SHOT_FAIL dims %d vs %d" % (len(a), len(b))); sys.exit(1)
n = len(a) // 4
bad = 0
for i in range(0, len(a), 4):
    if abs(a[i]-b[i]) > 8 or abs(a[i+1]-b[i+1]) > 8 or abs(a[i+2]-b[i+2]) > 8 or abs(a[i+3]-b[i+3]) > 8:
        bad += 1
ratio = bad / n if n else 0.0
print("PHASE23_ORACLE_SHOT_%s diff=%.4f%% pixels=%d" % ("PASS" if ratio <= 0.01 else "FAIL", ratio * 100.0, n))
sys.exit(0 if ratio <= 0.01 else 1)
PY
)" || true
report "oracle/screenshot" "$(printf '%s' "$shot_res" | awk '{print $1}')"

# ---- 3. ABI conformance (Apple SDK surface) ----
if bash "$HERE/../abi/gen_symbolgraphs.sh" >/dev/null 2>&1; then :; fi
conf="$(python3 "$HERE/conformance.py" 2>/dev/null | tail -1)"
report "oracle/conformance" "$conf"

# ---- 4. symbol leak gate ----
leak="$(python3 "$HERE/symleak.py" 2>/dev/null | tail -1)"
report "oracle/symleak" "$leak"

# ---- 5. dyld feature matrix ----
dyld="$(bash "$HERE/run_dyld_matrix.sh" 2>/dev/null | tail -1)"
report "oracle/dyld_matrix" "$dyld"

# ---- 6. Mach-O fuzz corpus ----
fuzz="$(python3 "$HERE/fuzz.py" 2>/dev/null | tail -1)"
report "oracle/fuzz" "$fuzz"

# ---- 7. Apple ABI facade + Apple-SDK client symbol-resolution gate (P25) ----
fac="$(python3 "$HERE/../abi/apple_facade.py" 2>/dev/null | tail -1)"
report "oracle/apple_facade" "$fac"
symg="$(python3 "$HERE/../abi/apple_symbol_gate.py" 2>/dev/null | tail -1)"
report "oracle/apple_symbols" "$symg"
lay="$(python3 "$HERE/../abi/apple_layout_gate.py" 2>/dev/null | tail -1)"
report "oracle/apple_layouts" "$lay"
dual="$(python3 "$HERE/../abi/dual_run_gate.py" 2>/dev/null | tail -1)"
report "oracle/apple_dual" "$dual"
dual3="$(bash "$HERE/../abi/run_dual_our.sh" 2>/dev/null | tail -1)"
report "oracle/apple_dual3" "$dual3"
surf="$(bash "$HERE/../ui/run_p273.sh" 2>/dev/null | tail -1)"
report "oracle/swiftui_surface" "$surf"

echo "oracle: $pass passed, $fail failed"
if [ "$fail" -eq 0 ]; then echo "PHASE23_ORACLE_PASS"; else echo "PHASE23_ORACLE_FAIL"; exit 1; fi
