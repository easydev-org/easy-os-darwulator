#!/usr/bin/env bash
# P2.3 Metal / QuartzCore gate: MTLDevice (software GPU + Vulkan recorder),
# MTLBuffer read/write, MTLTexture replace/getPixel + pixel format, sampler/
# depth-stencil states, MSL library + function parsing, render pipeline
# (vertex/fragment colour), compute dispatch, blit copy, command event log.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx:$ROOT/tests/metal/libs}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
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
swmsl=px=128,128,0,128 uniforms=1
glpipeline=px=128,128,0,128 same=true ops=true
gl=init=true renderer=true version=true
gl3d=ok=true center=151,183,175,255 corner=0,0,0
gldepth=ok=true center=0,255,0
gltex=ok=true center=255,0,0,255
glcompute=[4.0, 7.0, 10.0, 13.0] ops=true
glinstanced=left=255,0,0 right=0,255,0
glindexed=px=0,0,255,255
glsampler=nearest=255,255,0 linear=127,128,64 repeat=255,0,0 clamp=0,255,0
glsamplerpipe=px=255,0,0,255
glblend=px=255,255,0
glcull=none=0,255 back=0,0 front=0,255
gldepthmulti=px=0,255,0
glmrt=count=2 ok=true t0=255,0,0 t1=0,255,0
glstencil=ok=true left=0,0,255 right=0,0,0
glmtl=ok=true px=0,255,0
eventlog=vkCreateInstance,vkCreateDevice,vkCreateBuffer,vkCreateBuffer,vkCreateImage,vkCreateImage,vkCreateGraphicsPipelines,vkCreateCommandPool,vkCreateBuffer,vkCreateImage,vkCreateGraphicsPipelines,vkCreateBuffer,vkCreateImage,vkCreateComputePipelines,vkCreateBuffer,vkCreateBuffer,vkCreateBuffer,vkCreateBuffer,vkCreateImage,vkCreateGraphicsPipelines,vkCreateBuffer,vkCreateGraphicsPipelines,vkCreateImage,vkCreateComputePipelines,vkCreateBuffer,vkCreateBuffer,vkCreateGraphicsPipelines,vkCreateBuffer,vkCreateImage,vkCreateGraphicsPipelines,vkCreateBuffer,vkCreateImage,vkCreateGraphicsPipelines,vkCreateImage,vkCreateImage,vkCreateImage,vkCreateBuffer,vkCreateGraphicsPipelines,vkCreateGraphicsPipelines,vkCreateBuffer,vkCreateImage,vkCreateGraphicsPipelines,vkCreateImage,vkCreateGraphicsPipelines,vkCreateImage,vkCreateGraphicsPipelines,vkCreateImage,vkCreateImage,vkCreateBuffer,vkCreateBuffer,vkCreateGraphicsPipelines,vkCreateGraphicsPipelines,vkCreateImage
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_METAL_PASS"; else echo "MODERN_METAL_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
