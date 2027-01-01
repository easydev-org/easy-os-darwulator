#!/usr/bin/env bash
# Phase 4: Metal API surface (device/buffer/texture/sampler/depth-state/MSL
# library + function parser/render+compute pipelines/command buffer/encoders)
# over a software rasterizer + Metal->Vulkan command-translation recorder.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
dev=true true false 1 id=3735928559
devlog=vkCreateInstance,vkCreateDevice
buf=16 [1.0, 2.0, 3.0, 4.0]
bufsrc=[1e-45, 0.0, 1.0, 0.0]
tex=4x4 10,20,30,255 0 fmt=70 bpp=4
states=true true true true
lib=fcolor,fmain,scale,vcolor,vmain true true true true
fn=["1.0", "0.5", "0.25", "1.0"] true vmain
pipeerr=err
pipeerr2=err
render=255,128,64,255 corner=255,128,64 ops=vkCmdBeginRenderPass,vkCmdBindPipeline,vkCmdBindVertexBuffers,vkCmdDraw,vkCmdEndRenderPass,vkQueueSubmit status=4 done=1
vcolor=255,0,0,255 drawcalls=1 verts=3
scissor=255,128,64 0,0,0
compute=[3.0, 6.0, 9.0, 12.0] dispatch=1 ops=vkCmdBindPipeline,vkCmdDispatch,vkQueueSubmit max=512
blit=[5, 4, 3, 2, 1, 0, 11, 12] ops=vkCmdCopyBuffer,vkQueueSubmit
eventlog=vkCreateInstance,vkCreateDevice,vkCreateBuffer,vkCreateBuffer,vkCreateImage,vkCreateImage,vkCreateGraphicsPipelines,vkCreateCommandPool,vkCreateBuffer,vkCreateImage,vkCreateGraphicsPipelines,vkCreateBuffer,vkCreateImage,vkCreateComputePipelines,vkCreateBuffer,vkCreateBuffer,vkCreateBuffer,vkCreateBuffer
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE4_METAL_PASS"; else echo "PHASE4_METAL_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
