#!/usr/bin/env bash
# Phase 20: Metal → Vulkan real rendering + MSL compiler v2:
#   * MSL arithmetic AST parser + evaluator (grad/const fragment expressions)
#   * Real Vulkan (lavapipe) triangle rendering through vkCreateGraphicsPipelines,
#     vkCmdDraw and vkCmdCopyImageToBuffer readback (center = fragment colour,
#     corner = clear colour)
#   * Real Vulkan compute dispatch (vkCreateComputePipelines + vkCmdDispatch)
#   * Software rasterizer fallback (arithmetic fragment evaluated per pixel)
# Row-major, top-left origin RGBA8.
# When DW_P20_NO_VK=1 (no Vulkan device, e.g. easyos QEMU), the Vulkan paths
# report `unavailable` and the software rasterizer still renders.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
# Default to the lavapipe ICD when the environment does not provide one.
if [ -z "${VK_ICD_FILENAMES:-}" ] && [ -f /usr/share/vulkan/icd.d/lvp_icd.json ]; then
  export VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json
fi
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/p20.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
if [ "${DW_P20_NO_VK:-0}" = "1" ]; then
want="$(cat <<'EXP'
ast=fn=3 grad=1 params=in,u
eval=true
const=1.0
vkrender=unavailable
vkcompute=unavailable spirv=true
swraster=pixel=191,128,255,255
P20_TEST_DONE
EXP
)"
else
want="$(cat <<'EXP'
ast=fn=3 grad=1 params=in,u
eval=true
const=1.0
vkrender=center=64,128,255,255 corner=0,0,0,255
vkcompute=dispatch=true spirv=true
swraster=pixel=191,128,255,255
P20_TEST_DONE
EXP
)"
fi
if [ "$out" = "$want" ]; then echo "PHASE20_METAL_VK_PASS"; else echo "PHASE20_METAL_VK_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
