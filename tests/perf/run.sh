#!/usr/bin/env bash
# P24: performance + robustness gate.
#   * rendering budget: SwiftUI build+render, rasterization, raster cache hit,
#     window-server composite (1024x768, 2 windows) < 16 ms, framebuffer
#     dirty-rect swap, text draw
#   * robustness: ObjC live-object count / leak hook, NSZombie-style message
#     to deallocated object, Swift assertion diagnostics (Fatal error: ...)
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
export TZ=UTC
export DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs}"
export DW_FB_PATH="${DW_FB_PATH:-${TMPDIR:-/tmp}/dw_p24_fb.bin}" DW_FB_W=200 DW_FB_H=140

out="$(timeout 60 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/perf.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"

# 1) render/layout/raster budgets
python3 - "$out" <<'PY'
import re, sys
out = sys.argv[1]
def val(k):
    m = re.search(r"%s=([0-9.]+)" % k, out)
    return float(m.group(1)) if m else -1.0
checks = [
    ("build", val("perf_build_ms"), 16.0),
    ("render", val("render_ms"), 16.0),
    ("raster", val("perf_raster_ms"), 16.0),
    ("cache", val("perf_cache_ms"), 1.0),
    ("composite", val("perf_composite_ms"), 16.0),
    ("text", val("perf_text_ms"), 1.0),
]
bad = [c for c in checks if c[1] < 0 or c[1] > c[2]]
for n, v, lim in checks:
    print("budget=%-10s %8.2fms (limit %.1fms) %s" % (n, v, lim, "OK" if n not in [b[0] for b in bad] else "OVER"))
sys.exit(1 if bad else 0)
PY
[ $? -eq 0 ] || { echo "PHASE24_PERF_BUDGET_FAIL"; exit 1; }

# 2) framebuffer dirty-rect swap
printf '%s\n' "$out" | grep -q "perf_fb=200x140 dirtySwapBytes=6400 fullBytes=112000 swaps=2" || { echo "PHASE24_FB_DIRTY_FAIL"; exit 1; }
printf '%s\n' "$out" | grep -q "P24_PERF_DONE" || { echo "PHASE24_PERF_FAIL"; exit 1; }

# 3) robustness: ObjC live count, zombie detection, assertion diagnostics
rob="$(timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/robust.macho" 2>/dev/null || true)"
printf '%s\n' "$rob"
[ "$rob" = "leak=before=0 alloc=2 after1=1 after2=0" ] || { echo "PHASE24_LEAK_HOOK_FAIL"; exit 1; }
zout="$(P24_MODE=zombie DW_OBJC_ZOMBIE=1 timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/robust.macho" 2>&1 || true)"
printf '%s\n' "$zout" | grep -q "message sent to deallocated object (zombie): tag" || { echo "PHASE24_ZOMBIE_FAIL"; exit 1; }
aout="$(timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/assert.swift.macho" 2>&1 || true)"
printf '%s\n' "$aout" | grep -q "Fatal error: Index out of range" || { echo "PHASE24_ASSERT_FAIL"; exit 1; }
printf '%s\n' "$aout" | grep -q "in file Swift/ContiguousArrayBuffer.swift:" || { echo "PHASE24_ASSERT_FILE_FAIL"; exit 1; }
echo "PHASE24_PERF_ROBUST_PASS"
