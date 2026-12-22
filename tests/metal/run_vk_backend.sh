#!/usr/bin/env bash
# Phase 13b: real Vulkan (lavapipe) execution of the emitted SPIR-V + broader
# MSL subset parsing (structs, [[stage_in]]/[[buffer(n)]] params, if/else).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
cargo build --release -q 2>/dev/null
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 30 ./target/release/darwulator-rt "$HERE/vk_backend.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
msl=names=fconst,fmain,scale,vmain vertex=true fragment=true kernel=true
msl_params=["in", "u"] kernel_params=["out", "in", "k", "gid"] structs=["VIn", "VOut", "U"] stagein=true cbuffer=true branch=true
vulkan=init=1 lavapipe=true
vulkan_pipelines=graphics=0 graphics_const=0 compute=0 dispatch=0
spirv=vertex_magic=7230203 words=29 fragment_words=52 kernel_words=35
VK_BACKEND_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE13_VK_BACKEND_PASS"; else echo "PHASE13_VK_BACKEND_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
