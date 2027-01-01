#!/usr/bin/env bash
# Phase 13: Metal->Vulkan: SPIR-V module emission (real shader modules with
# entry points, output variables, constant stores), indexed draw
# (vkCmdDrawIndexed), depth test (depth32Float), alpha blending, texture
# sampling, compute pipeline shader module.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/p13.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
spirv=vkShaderModule(vertex):vmain=29,vkShaderModule(fragment):fconst=78
spirv_vertex=Capability,MemoryModel,EntryPoint,TypeVoid,TypeFunction,Function,Label,Return,FunctionEnd
spirv_fragment=Capability,MemoryModel,EntryPoint,ExecutionMode,Decorate,TypeVoid,TypeFloat,TypeVector,TypePointer,Constant,Constant,Constant,Constant,ConstantComposite,TypeFunction,Variable,Function,Label,Store,Return,FunctionEnd
spirv_header=7230203:10000 bound=15
indexed=0,255,0,255 ops=vkCmdBeginRenderPass,vkCmdBindPipeline,vkCmdBindVertexBuffers,vkCmdDrawIndexed,vkCmdEndRenderPass,vkQueueSubmit
depth=0,255,0,255 z=0.25
blend=128,0,127,255
texture=tl=255,0,0 br=255,255,0 sample=(1.0, 0.0, 0.0, 1.0)
compute=vkShaderModule(kernel):noop:35
P13_TEST_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE13_METAL_PASS"; else echo "PHASE13_METAL_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
