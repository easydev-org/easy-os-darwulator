import Foundation
import Metal

@main
struct MetalTest {
    static func main() {
        // ---- device ----
        guard let dev = MTLCreateSystemDefaultDevice() else { print("nodev"); return }
        print("dev=\(dev.name.contains("Software GPU")) \(dev.supportsFamily("MTLGPUFamilyApple7")) \(dev.supportsFamily("Nope")) \(MTLCopyAllDevices().count) id=\(dev.registryID)")
        print("devlog=\(dev.eventLog.joined(separator: ","))")

        // ---- buffer ----
        let buf = dev.makeBuffer(length: 16, options: 0)!
        buf.setBytes([0, 0, 0x80, 0x3f, 0, 0, 0, 0x40, 0, 0, 0x40, 0x40, 0, 0, 0x80, 0x40])
        print("buf=\(buf.length) \(buf.readFloats(count: 4))")
        let src = dev.makeBuffer(length: 16, options: 0)!
        src.setBytes([1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0x80, 0x3f, 0, 0, 0, 0]) // 1.0 and 2.0
        print("bufsrc=\(src.readFloats(count: 4))")

        // ---- texture ----
        let td = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: 4, height: 4, mipmapped: false)
        td.usage = [.shaderRead, .renderTarget]
        let tex = dev.makeTexture(descriptor: td)!
        var px: [UInt8] = [10, 20, 30, 255]
        tex.replace(region: MTLRegion.make2D(x: 1, y: 2, width: 1, height: 1), mipmapLevel: 0, withBytes: &px, bytesPerRow: 4)
        let got = tex.getPixel(x: 1, y: 2)
        let got0 = tex.getPixel(x: 0, y: 0)
        print("tex=\(tex.width)x\(tex.height) \(got.r),\(got.g),\(got.b),\(got.a) \(got0.a) fmt=\(tex.pixelFormat.rawValue) bpp=\(MTLPixelFormat.rgba8Unorm.bytesPerPixel)")

        // ---- sampler / depth state ----
        let sd = MTLSamplerDescriptor()
        sd.minFilter = .linear; sd.magFilter = .nearest; sd.sAddressMode = .repeatMode
        let ss = dev.makeSamplerState(descriptor: sd)!
        let dsd = MTLDepthStencilDescriptor()
        dsd.depthCompareFunction = .lessEqual; dsd.isDepthWriteEnabled = true
        let dss = dev.makeDepthStencilState(descriptor: dsd)!
        print("states=\(ss.descriptor.minFilter == .linear) \(ss.descriptor.sAddressMode == .repeatMode) \(dss.descriptor.depthCompareFunction == .lessEqual) \(dss.descriptor.isDepthWriteEnabled)")

        // ---- MSL library / functions ----
        let msl = """
        vertex float4 vmain(uint vid [[vertex_id]]) {
            return float4(0.0, 0.0, 0.0, 1.0);
        }
        vertex float4 vcolor(uint vid [[vertex_id]]) {
            return float4(0.0, 0.0, 0.0, 1.0);
        }
        fragment float4 fmain() {
            return float4(1.0, 0.5, 0.25, 1.0);
        }
        fragment float4 fcolor() {
            return color;
        }
        kernel void scale(device float *out [[buffer(0)]], device float *in [[buffer(1)]], uint gid [[thread_position_in_grid]]) {
            out[gid] = in[gid] * 3.0;
        }
        """
        let lib = try! dev.makeLibrary(source: msl, options: nil)
        print("lib=\(lib.functionNames.joined(separator: ",")) \(lib.makeFunction(name: "vmain")?.functionType == .vertex) \(lib.makeFunction(name: "fmain")?.functionType == .fragment) \(lib.makeFunction(name: "scale")?.functionType == .kernel) \(lib.makeFunction(name: "nope") == nil)")
        let fmain = lib.makeFunction(name: "fmain")!
        let fcolor = lib.makeFunction(name: "fcolor")!
        let vmain = lib.makeFunction(name: "vmain")!
        print("fn=\(fmain.shaderInfo.returnComponents) \(fcolor.shaderInfo.usesVertexColor) \(vmain.name)")

        // ---- render pipeline errors ----
        let bad = MTLRenderPipelineDescriptor()
        var badMsg = "ok"
        do { _ = try dev.makeRenderPipelineState(descriptor: bad) } catch { badMsg = "err" }
        print("pipeerr=\(badMsg)")
        bad.vertexFunction = vmain
        var badMsg2 = "ok"
        do { _ = try dev.makeRenderPipelineState(descriptor: bad) } catch { badMsg2 = "err" }
        print("pipeerr2=\(badMsg2)")

        // ---- render pass: constant fragment color over clear ----
        let rt = dev.makeTexture(descriptor: td)!
        let rp = MTLRenderPassDescriptor.renderPassDescriptor()
        rp.colorAttachments[0].texture = rt
        rp.colorAttachments[0].loadAction = .clear
        rp.colorAttachments[0].storeAction = .store
        rp.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 1, alpha: 1)

        let pd = MTLRenderPipelineDescriptor()
        pd.vertexFunction = vmain
        pd.fragmentFunction = fmain
        pd.colorAttachments[0].pixelFormat = .rgba8Unorm
        let vd = MTLVertexDescriptor()
        vd.attributes[0].format = .float4; vd.attributes[0].offset = 0; vd.attributes[0].bufferIndex = 0
        vd.layouts[0].stride = 16
        pd.vertexDescriptor = vd
        let pipe = try! dev.makeRenderPipelineState(descriptor: pd)

        let q = dev.makeCommandQueue()
        let cb = q.makeCommandBuffer()
        let enc = cb.renderCommandEncoder(descriptor: rp)
        enc.setRenderPipelineState(pipe)
        enc.setViewport(MTLViewport(originX: 0, originY: 0, width: 4, height: 4, znear: 0, zfar: 1))
        let verts: [Float] = [
            -1, -1, 0, 1,
             1, -1, 0, 1,
             1,  1, 0, 1,
            -1, -1, 0, 1,
             1,  1, 0, 1,
            -1,  1, 0, 1,
        ]
        let vb: [UInt8] = verts.withUnsafeBufferPointer { Array(UnsafeRawBufferPointer($0)) }
        let vbuf = dev.makeBuffer(length: vb.count, options: 0)!
        vbuf.setBytes(vb)
        enc.setVertexBuffer(vbuf, offset: 0, index: 0)
        enc.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
        enc.endEncoding()
        var completed = 0
        cb.addCompletedHandler { completed += 1 }
        cb.commit()
        cb.waitUntilCompleted()
        let c = rt.getPixel(x: 2, y: 2)
        let c0 = rt.getPixel(x: 0, y: 0)
        print("render=\(c.r),\(c.g),\(c.b),\(c.a) corner=\(c0.r),\(c0.g),\(c0.b) ops=\(cb.recorder.names.joined(separator: ",")) status=\(cb.status.rawValue) done=\(completed)")

        // ---- render pass: vertex-colored triangle (per-vertex color in VB + 'return color') ----
        let rt2 = dev.makeTexture(descriptor: td)!
        let rp2 = MTLRenderPassDescriptor()
        rp2.colorAttachments[0].texture = rt2
        rp2.colorAttachments[0].loadAction = .clear
        rp2.colorAttachments[0].storeAction = .store
        rp2.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        let pd2 = MTLRenderPipelineDescriptor()
        pd2.vertexFunction = lib.makeFunction(name: "vcolor")!
        pd2.fragmentFunction = fcolor
        pd2.colorAttachments[0].pixelFormat = .rgba8Unorm
        let vd2 = MTLVertexDescriptor()
        vd2.attributes[0].format = .float4; vd2.attributes[0].offset = 0; vd2.attributes[0].bufferIndex = 0
        vd2.attributes[1].format = .float4; vd2.attributes[1].offset = 16; vd2.attributes[1].bufferIndex = 0
        vd2.layouts[0].stride = 32
        pd2.vertexDescriptor = vd2
        let pipe2 = try! dev.makeRenderPipelineState(descriptor: pd2)
        let verts2: [Float] = [
            -1, -1, 0, 1,  1, 0, 0, 1,
             1, -1, 0, 1,  1, 0, 0, 1,
             1,  1, 0, 1,  1, 0, 0, 1,
        ]
        let vb2: [UInt8] = verts2.withUnsafeBufferPointer { Array(UnsafeRawBufferPointer($0)) }
        let vbuf2 = dev.makeBuffer(length: vb2.count, options: 0)!
        vbuf2.setBytes(vb2)
        let cb2 = q.makeCommandBuffer()
        let enc2 = cb2.renderCommandEncoder(descriptor: rp2)
        enc2.setRenderPipelineState(pipe2)
        enc2.setViewport(MTLViewport(originX: 0, originY: 0, width: 4, height: 4, znear: 0, zfar: 1))
        enc2.setVertexBuffer(vbuf2, offset: 0, index: 0)
        enc2.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        enc2.endEncoding()
        cb2.commit()
        let c2 = rt2.getPixel(x: 2, y: 2)
        print("vcolor=\(c2.r),\(c2.g),\(c2.b),\(c2.a) drawcalls=\(enc2.drawCalls) verts=\(enc2.drawnVertices)")

        // ---- scissor clipping ----
        let rt3 = dev.makeTexture(descriptor: td)!
        let rp3 = MTLRenderPassDescriptor()
        rp3.colorAttachments[0].texture = rt3
        rp3.colorAttachments[0].loadAction = .clear
        rp3.colorAttachments[0].storeAction = .store
        rp3.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        let cb3 = q.makeCommandBuffer()
        let enc3 = cb3.renderCommandEncoder(descriptor: rp3)
        enc3.setRenderPipelineState(pipe)
        enc3.setScissorRect(MTLScissorRect(x: 0, y: 0, width: 2, height: 2))
        enc3.setViewport(MTLViewport(originX: 0, originY: 0, width: 4, height: 4, znear: 0, zfar: 1))
        enc3.setVertexBuffer(vbuf, offset: 0, index: 0)
        enc3.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
        enc3.endEncoding()
        cb3.commit()
        let inS = rt3.getPixel(x: 1, y: 1)
        let outS = rt3.getPixel(x: 3, y: 3)
        print("scissor=\(inS.r),\(inS.g),\(inS.b) \(outS.r),\(outS.g),\(outS.b)")

        // ---- compute ----
        let cd = MTLComputePipelineDescriptor()
        cd.computeFunction = lib.makeFunction(name: "scale")!
        let cpipe = try! dev.makeComputePipelineState(descriptor: cd)
        let inBuf = dev.makeBuffer(length: 16, options: 0)!
        let outBuf = dev.makeBuffer(length: 16, options: 0)!
        inBuf.setBytes([0, 0, 0x80, 0x3f, 0, 0, 0, 0x40, 0, 0, 0x40, 0x40, 0, 0, 0x80, 0x40]) // 1,2,3,4
        let ccb = q.makeCommandBuffer()
        let cenc = ccb.computeCommandEncoder()
        cenc.setComputePipelineState(cpipe)
        cenc.setBuffer(outBuf, offset: 0, index: 0)
        cenc.setBuffer(inBuf, offset: 0, index: 1)
        cenc.dispatchThreadgroups(MTLSize(width: 1, height: 1, depth: 1), threadsPerThreadgroup: MTLSize(width: 4, height: 1, depth: 1))
        cenc.endEncoding()
        ccb.commit()
        print("compute=\(outBuf.readFloats(count: 4)) dispatch=\(cenc.dispatchCount) ops=\(ccb.recorder.names.joined(separator: ",")) max=\(cpipe.maxTotalThreadsPerThreadgroup)")

        // ---- blit ----
        let bsrc = dev.makeBuffer(length: 16, options: 0)!
        let bdst = dev.makeBuffer(length: 16, options: 0)!
        bsrc.setBytes([9, 8, 7, 6, 5, 4, 3, 2, 1, 0, 11, 12, 13, 14, 15, 16])
        let bcb = q.makeCommandBuffer()
        let benc = bcb.blitCommandEncoder()
        benc.copy(from: bsrc, sourceOffset: 4, to: bdst, destinationOffset: 0, size: 8)
        benc.endEncoding()
        bcb.commit()
        print("blit=\(bdst.bytes().prefix(8).map { $0 }) ops=\(bcb.recorder.names.joined(separator: ","))")

        // ---- P2.3 software MSL interpreter: vertex struct varyings + uniform + texture ----
        let mslSw = """
        struct VIn { float4 pos [[attribute(0)]]; float4 color [[attribute(1)]]; };
        struct VOut { float4 pos [[position]]; float4 color; float2 uv; };
        struct U { float4 tint; float scale; };
        vertex VOut vsw(VIn in [[stage_in]], constant U &u [[buffer(1)]]) {
            VOut o;
            o.pos = in.pos;
            o.color = in.color * u.scale + u.tint;
            o.uv = float2(in.pos.x * 0.5 + 0.5, 0.5 - in.pos.y * 0.5);
            return o;
        }
        fragment float4 fsw(VOut in [[stage_in]]) {
            return in.color;
        }
        """
        let libSw = try! dev.makeLibrary(source: mslSw, options: nil)
        let vsw = libSw.makeFunction(name: "vsw")!
        let fsw = libSw.makeFunction(name: "fsw")!
        let rts = dev.makeTexture(descriptor: td)!
        let rps = MTLRenderPassDescriptor.renderPassDescriptor()
        rps.colorAttachments[0].texture = rts
        rps.colorAttachments[0].loadAction = .clear
        rps.colorAttachments[0].storeAction = .store
        rps.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        let pds = MTLRenderPipelineDescriptor()
        pds.vertexFunction = vsw
        pds.fragmentFunction = fsw
        pds.colorAttachments[0].pixelFormat = .rgba8Unorm
        let vds = MTLVertexDescriptor()
        vds.attributes[0].format = .float4; vds.attributes[0].offset = 0; vds.attributes[0].bufferIndex = 0
        vds.attributes[1].format = .float4; vds.attributes[1].offset = 16; vds.attributes[1].bufferIndex = 0
        vds.layouts[0].stride = 32
        pds.vertexDescriptor = vds
        let pipes = try! dev.makeRenderPipelineState(descriptor: pds)
        let vertsSw: [Float] = [
            -1, -1, 0, 1,  1, 0, 0, 1,
             1, -1, 0, 1,  1, 0, 0, 1,
             1,  1, 0, 1,  1, 0, 0, 1,
            -1, -1, 0, 1,  1, 0, 0, 1,
             1,  1, 0, 1,  1, 0, 0, 1,
            -1,  1, 0, 1,  1, 0, 0, 1,
        ]
        let vbsSw: [UInt8] = vertsSw.withUnsafeBufferPointer { Array(UnsafeRawBufferPointer($0)) }
        let vbufSw = dev.makeBuffer(length: vbsSw.count, options: 0)!
        vbufSw.setBytes(vbsSw)
        var uni: [Float] = [0, 0.5, 0, 0, 0.5]   // tint (0,0.5,0,0) + scale 0.5
        let cbs = q.makeCommandBuffer()
        let encs = cbs.renderCommandEncoder(descriptor: rps)
        encs.setRenderPipelineState(pipes)
        encs.setViewport(MTLViewport(originX: 0, originY: 0, width: 4, height: 4, znear: 0, zfar: 1))
        encs.setVertexBuffer(vbufSw, offset: 0, index: 0)
        encs.setVertexBytes(&uni, length: uni.count * 4, index: 1)
        encs.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
        encs.endEncoding()
        cbs.commit()
        let swp = rts.getPixel(x: 2, y: 2)
        print("swmsl=px=\(swp.r),\(swp.g),\(swp.b),\(swp.a) uniforms=1")

        // ---- P2.3: same MTL pipeline through the real GLES3 backend ----
        // `useGLBackend` routes drawPrimitives to the EGL/GLES3 path (MSL→GLSL
        // conversion, uniform structs, texture) and reads back into the target.
        pds.useGLBackend = true
        let pipeGL = try! dev.makeRenderPipelineState(descriptor: pds)
        let rtg = dev.makeTexture(descriptor: td)!
        let rpg = MTLRenderPassDescriptor.renderPassDescriptor()
        rpg.colorAttachments[0].texture = rtg
        rpg.colorAttachments[0].loadAction = .clear
        rpg.colorAttachments[0].storeAction = .store
        rpg.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        let cbg = q.makeCommandBuffer()
        let encg = cbg.renderCommandEncoder(descriptor: rpg)
        encg.setRenderPipelineState(pipeGL)
        encg.setViewport(MTLViewport(originX: 0, originY: 0, width: 4, height: 4, znear: 0, zfar: 1))
        encg.setVertexBuffer(vbufSw, offset: 0, index: 0)
        encg.setVertexBytes(&uni, length: uni.count * 4, index: 1)
        encg.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
        encg.endEncoding()
        cbg.commit()
        let glp = rtg.getPixel(x: 2, y: 2)
        print("glpipeline=px=\(glp.r),\(glp.g),\(glp.b),\(glp.a) same=\(glp.r == swp.r && glp.g == swp.g && glp.b == swp.b && glp.a == swp.a) ops=\(cbg.recorder.names.contains("vkCmdDraw"))")

        // ---- P2.3 real GLES3 backend (Mesa llvmpipe via EGL surfaceless) ----
        let glOK = dwGLInit()
        print("gl=init=\(glOK) renderer=\(dwGLRenderer().contains("llvmpipe")) version=\(dwGLVersion().contains("OpenGL ES 3"))")
        if glOK {
            // 3D: model-view-projection matrix uniform + per-vertex colour
            let vsGL = """
            #version 300 es
            in vec3 a0;
            in vec4 a1;
            uniform mat4 mvp;
            out vec4 v_col;
            void main() { gl_Position = mvp * vec4(a0, 1.0); v_col = a1; }
            """
            let fsGL = """
            #version 300 es
            precision highp float;
            in vec4 v_col;
            out vec4 o;
            void main() { o = vec4(v_col.rgb * 0.5 + 0.5, 1.0); }
            """
            let mvp: [Float] = [0.5, 0, 0, 0,  0, 0.5, 0, 0,  0, 0, 1, 0,  0, 0, -0.5, 1]
            let vertsGL: [Float] = [
                -1, -1, 0,  1, 0, 0, 1,
                 1, -1, 0,  0, 1, 0, 1,
                 0,  1, 0,  0, 0, 1, 1,
            ]
            let rGL = dwGLRender3D(width: 8, height: 8, vertexShader: vsGL, fragmentShader: fsGL,
                                   vertices: vertsGL, nverts: 3, strideFloats: 7,
                                   attribs: [_DWGLAttrib(size: 3, offsetBytes: 0), _DWGLAttrib(size: 4, offsetBytes: 12)],
                                   uniforms: [_DWGLUniform.mat4("mvp", mvp)])
            let ci = (4 * 8 + 4) * 4
            print("gl3d=ok=\(rGL.ok) center=\(rGL.pixels[ci]),\(rGL.pixels[ci+1]),\(rGL.pixels[ci+2]),\(rGL.pixels[ci+3]) corner=\(rGL.pixels[0]),\(rGL.pixels[1]),\(rGL.pixels[2])")

            // depth test: near green quad then far red quad -> green wins
            let vsD = """
            #version 300 es
            in vec3 a0;
            out vec3 vp;
            void main() { gl_Position = vec4(a0, 1.0); vp = a0; }
            """
            let fsD = """
            #version 300 es
            precision highp float;
            in vec3 vp;
            out vec4 o;
            void main() { o = vp.z < 0.5 ? vec4(0.0, 1.0, 0.0, 1.0) : vec4(1.0, 0.0, 0.0, 1.0); }
            """
            let vD: [Float] = [
                -1, -1, 0.0,  1, -1, 0.0,  1, 1, 0.0,  -1, -1, 0.0,  1, 1, 0.0,  -1, 1, 0.0,
                -1, -1, 0.9,  1, -1, 0.9,  1, 1, 0.9,  -1, -1, 0.9,  1, 1, 0.9,  -1, 1, 0.9,
            ]
            let rD = dwGLRender3D(width: 8, height: 8, vertexShader: vsD, fragmentShader: fsD,
                                  vertices: vD, nverts: 12, strideFloats: 3,
                                  attribs: [_DWGLAttrib(size: 3, offsetBytes: 0)], useDepth: true)
            print("gldepth=ok=\(rD.ok) center=\(rD.pixels[ci]),\(rD.pixels[ci+1]),\(rD.pixels[ci+2])")

            // texture sampling
            let fsT = """
            #version 300 es
            precision highp float;
            in vec3 vp;
            uniform sampler2D tex;
            out vec4 o;
            void main() { o = texture(tex, vec2(0.25, 0.25)); }
            """
            let tex: [UInt8] = [255,0,0,255, 0,255,0,255, 0,0,255,255, 255,255,0,255]
            let rT = dwGLRender3D(width: 8, height: 8, vertexShader: vsD, fragmentShader: fsT,
                                  vertices: vD, nverts: 6, strideFloats: 3,
                                  attribs: [_DWGLAttrib(size: 3, offsetBytes: 0)], texture: tex, texW: 2, texH: 2)
            print("gltex=ok=\(rT.ok) center=\(rT.pixels[ci]),\(rT.pixels[ci+1]),\(rT.pixels[ci+2]),\(rT.pixels[ci+3])")

            // ---- real GLES3.1 compute (SSBO based) ----
            let kmsl = """
            kernel void scale(device float *out [[buffer(0)]], device const float *in [[buffer(1)]], uint gid [[thread_position_in_grid]]) {
                out[gid] = in[gid] * 3.0 + 1.0;
            }
            """
            let klib = try! dev.makeLibrary(source: kmsl, options: nil)
            let kfun = klib.makeFunction(name: "scale")!
            let kd = MTLComputePipelineDescriptor()
            kd.computeFunction = kfun
            kd.useGLBackend = true
            let kpipe = try! dev.makeComputePipelineState(descriptor: kd)
            let kin = dev.makeBuffer(length: 16, options: 0)!
            let kout = dev.makeBuffer(length: 16, options: 0)!
            let ksrc: [Float] = [1, 2, 3, 4]
            let kbytes: [UInt8] = ksrc.withUnsafeBufferPointer { Array(UnsafeRawBufferPointer($0)) }
            kin.setBytes(kbytes)
            let kcb = q.makeCommandBuffer()
            let kenc = kcb.computeCommandEncoder()
            kenc.setComputePipelineState(kpipe)
            kenc.setBuffer(kout, offset: 0, index: 0)
            kenc.setBuffer(kin, offset: 0, index: 1)
            kenc.dispatchThreadgroups(MTLSize(width: 1, height: 1, depth: 1), threadsPerThreadgroup: MTLSize(width: 4, height: 1, depth: 1))
            kenc.endEncoding()
            kcb.commit()
            print("glcompute=\(kout.readFloats(count: 4)) ops=\(kcb.recorder.names.contains("vkCmdDispatch"))")

            // ---- GL instanced draw: instance_id built-in + per-instance colour ----
            let tdGL = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: 8, height: 8, mipmapped: false)
            tdGL.usage = [.shaderRead, .renderTarget]
            let mslInst = """
            struct VIn { float4 pos [[attribute(0)]]; };
            struct VOut { float4 pos [[position]]; float4 color; };
            vertex VOut vi(VIn in [[stage_in]], uint iid [[instance_id]]) {
                VOut o;
                float x = in.pos.x * 0.5 + (float(iid) - 0.5);
                o.pos = float4(x, in.pos.y * 0.5, 0.0, 1.0);
                o.color = iid == 0 ? float4(1.0, 0.0, 0.0, 1.0) : float4(0.0, 1.0, 0.0, 1.0);
                return o;
            }
            fragment float4 fi(VOut in [[stage_in]]) { return in.color; }
            """
            let libInst = try! dev.makeLibrary(source: mslInst, options: nil)
            let pdI = MTLRenderPipelineDescriptor()
            pdI.vertexFunction = libInst.makeFunction(name: "vi")!
            pdI.fragmentFunction = libInst.makeFunction(name: "fi")!
            pdI.colorAttachments[0].pixelFormat = .rgba8Unorm
            let vdI = MTLVertexDescriptor()
            vdI.attributes[0].format = .float4; vdI.attributes[0].offset = 0; vdI.attributes[0].bufferIndex = 0
            vdI.layouts[0].stride = 16
            pdI.vertexDescriptor = vdI
            pdI.useGLBackend = true
            let pipeI = try! dev.makeRenderPipelineState(descriptor: pdI)
            let quadV: [Float] = [-1,-1,0,1,  1,-1,0,1,  1,1,0,1,  -1,-1,0,1,  1,1,0,1,  -1,1,0,1]
            let qb: [UInt8] = quadV.withUnsafeBufferPointer { Array(UnsafeRawBufferPointer($0)) }
            let qbuf = dev.makeBuffer(length: qb.count, options: 0)!; qbuf.setBytes(qb)
            let rtI = dev.makeTexture(descriptor: tdGL)!
            let rpI = MTLRenderPassDescriptor.renderPassDescriptor()
            rpI.colorAttachments[0].texture = rtI
            rpI.colorAttachments[0].loadAction = .clear
            rpI.colorAttachments[0].storeAction = .store
            rpI.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
            let cbI = q.makeCommandBuffer()
            let encI = cbI.renderCommandEncoder(descriptor: rpI)
            encI.setRenderPipelineState(pipeI)
            encI.setViewport(MTLViewport(originX: 0, originY: 0, width: 8, height: 8, znear: 0, zfar: 1))
            encI.setVertexBuffer(qbuf, offset: 0, index: 0)
            encI.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6, instanceCount: 2)
            encI.endEncoding()
            cbI.commit()
            let pL = rtI.getPixel(x: 1, y: 4), pR = rtI.getPixel(x: 6, y: 4)
            print("glinstanced=left=\(pL.r),\(pL.g),\(pL.b) right=\(pR.r),\(pR.g),\(pR.b)")

            // ---- GL indexed draw (drawIndexedPrimitives → glDrawElements) ----
            let mslIdx = """
            struct VIn { float4 pos [[attribute(0)]]; };
            struct VOut { float4 pos [[position]]; float4 color; };
            vertex VOut vx(VIn in [[stage_in]]) { VOut o; o.pos = in.pos * 0.5; o.color = float4(0.0, 0.0, 1.0, 1.0); return o; }
            fragment float4 fx(VOut in [[stage_in]]) { return in.color; }
            """
            let libIdx = try! dev.makeLibrary(source: mslIdx, options: nil)
            let pdX = MTLRenderPipelineDescriptor()
            pdX.vertexFunction = libIdx.makeFunction(name: "vx")!
            pdX.fragmentFunction = libIdx.makeFunction(name: "fx")!
            pdX.colorAttachments[0].pixelFormat = .rgba8Unorm
            pdX.vertexDescriptor = vdI
            pdX.useGLBackend = true
            let pipeX = try! dev.makeRenderPipelineState(descriptor: pdX)
            let idxV: [UInt16] = [0, 1, 2, 3, 4, 5]
            let ibytes: [UInt8] = idxV.withUnsafeBufferPointer { Array(UnsafeRawBufferPointer($0)) }
            let ibufX = dev.makeBuffer(length: ibytes.count, options: 0)!; ibufX.setBytes(ibytes)
            let rtX = dev.makeTexture(descriptor: tdGL)!
            let rpX = MTLRenderPassDescriptor.renderPassDescriptor()
            rpX.colorAttachments[0].texture = rtX
            rpX.colorAttachments[0].loadAction = .clear
            rpX.colorAttachments[0].storeAction = .store
            rpX.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
            let cbX = q.makeCommandBuffer()
            let encX = cbX.renderCommandEncoder(descriptor: rpX)
            encX.setRenderPipelineState(pipeX)
            encX.setViewport(MTLViewport(originX: 0, originY: 0, width: 8, height: 8, znear: 0, zfar: 1))
            encX.setVertexBuffer(qbuf, offset: 0, index: 0)
            encX.drawIndexedPrimitives(type: .triangle, indexCount: 6, indexType: .uint16, indexBuffer: ibufX, indexBufferOffset: 0)
            encX.endEncoding()
            cbX.commit()
            let pX = rtX.getPixel(x: 4, y: 4)
            print("glindexed=px=\(pX.r),\(pX.g),\(pX.b),\(pX.a)")

            // ---- GL sampler state: nearest vs linear, repeat vs clamp ----
            let vsS = """
            #version 300 es
            in vec3 a0;
            out vec3 vp;
            void main() { gl_Position = vec4(a0, 1.0); vp = a0; }
            """
            let fsS = """
            #version 300 es
            precision highp float;
            in vec3 vp;
            uniform sampler2D tex;
            out vec4 o;
            void main() { o = texture(tex, vec2(0.5, 0.5)); }
            """
            let quadS: [Float] = [-1,-1,0, 1,-1,0, 1,1,0, -1,-1,0, 1,1,0, -1,1,0]
            let texS: [UInt8] = [255,0,0,255, 0,255,0,255, 0,0,255,255, 255,255,0,255]
            let rN = dwGLRender3D(width: 8, height: 8, vertexShader: vsS, fragmentShader: fsS,
                                  vertices: quadS, nverts: 6, strideFloats: 3,
                                  attribs: [_DWGLAttrib(size: 3, offsetBytes: 0)], texture: texS, texW: 2, texH: 2,
                                  sampler: _DWGLSampler(minFilter: 0, magFilter: 0, wrapS: 0, wrapT: 0))
            let rL = dwGLRender3D(width: 8, height: 8, vertexShader: vsS, fragmentShader: fsS,
                                  vertices: quadS, nverts: 6, strideFloats: 3,
                                  attribs: [_DWGLAttrib(size: 3, offsetBytes: 0)], texture: texS, texW: 2, texH: 2,
                                  sampler: _DWGLSampler(minFilter: 1, magFilter: 1, wrapS: 0, wrapT: 0))
            let fsS2 = fsS.replacingOccurrences(of: "vec2(0.5, 0.5)", with: "vec2(1.25, 0.25)")
            let rR = dwGLRender3D(width: 8, height: 8, vertexShader: vsS, fragmentShader: fsS2,
                                  vertices: quadS, nverts: 6, strideFloats: 3,
                                  attribs: [_DWGLAttrib(size: 3, offsetBytes: 0)], texture: texS, texW: 2, texH: 2,
                                  sampler: _DWGLSampler(minFilter: 0, magFilter: 0, wrapS: 1, wrapT: 1))
            let rC = dwGLRender3D(width: 8, height: 8, vertexShader: vsS, fragmentShader: fsS2,
                                  vertices: quadS, nverts: 6, strideFloats: 3,
                                  attribs: [_DWGLAttrib(size: 3, offsetBytes: 0)], texture: texS, texW: 2, texH: 2,
                                  sampler: _DWGLSampler(minFilter: 0, magFilter: 0, wrapS: 0, wrapT: 0))
            let sc = (4 * 8 + 4) * 4
            print("glsampler=nearest=\(rN.pixels[sc]),\(rN.pixels[sc+1]),\(rN.pixels[sc+2]) linear=\(rL.pixels[sc]),\(rL.pixels[sc+1]),\(rL.pixels[sc+2]) repeat=\(rR.pixels[sc]),\(rR.pixels[sc+1]),\(rR.pixels[sc+2]) clamp=\(rC.pixels[sc]),\(rC.pixels[sc+1]),\(rC.pixels[sc+2])")

            // MTL pipeline: texture + sampler state through useGLBackend
            let mslSampler = """
            struct VIn { float4 pos [[attribute(0)]]; };
            struct VOut { float4 pos [[position]]; float2 uv; };
            vertex VOut vt(VIn in [[stage_in]]) { VOut o; o.pos = in.pos; o.uv = in.pos.xy * 0.5 + 0.5; return o; }
            fragment float4 ft(VOut in [[stage_in]], texture2d<float> t [[texture(0)]], sampler s [[sampler(0)]]) { return t.sample(s, float2(0.5, 0.5)); }
            """
            let libSm = try! dev.makeLibrary(source: mslSampler, options: nil)
            let pdSm = MTLRenderPipelineDescriptor()
            pdSm.vertexFunction = libSm.makeFunction(name: "vt")!
            pdSm.fragmentFunction = libSm.makeFunction(name: "ft")!
            pdSm.colorAttachments[0].pixelFormat = .rgba8Unorm
            let vdSm = MTLVertexDescriptor()
            vdSm.attributes[0].format = .float4; vdSm.attributes[0].offset = 0; vdSm.attributes[0].bufferIndex = 0
            vdSm.layouts[0].stride = 16
            pdSm.vertexDescriptor = vdSm
            pdSm.useGLBackend = true
            let pipeSm = try! dev.makeRenderPipelineState(descriptor: pdSm)
            let srcD = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: 2, height: 2, mipmapped: false)
            let srcT = dev.makeTexture(descriptor: srcD)!
            let srcPx: [UInt8] = [255,0,0,255, 0,255,0,255, 0,0,255,255, 255,255,0,255]
            srcT.replace(region: MTLRegion.make2D(x: 0, y: 0, width: 2, height: 2), mipmapLevel: 0, withBytes: srcPx, bytesPerRow: 8)
            let sdSm = MTLSamplerDescriptor()
            sdSm.minFilter = .nearest; sdSm.magFilter = .nearest
            sdSm.sAddressMode = .clampToEdge; sdSm.tAddressMode = .clampToEdge
            let ssSm = dev.makeSamplerState(descriptor: sdSm)!
            let rtSm = dev.makeTexture(descriptor: tdGL)!
            let rpSm = MTLRenderPassDescriptor.renderPassDescriptor()
            rpSm.colorAttachments[0].texture = rtSm
            rpSm.colorAttachments[0].loadAction = .clear
            rpSm.colorAttachments[0].storeAction = .store
            rpSm.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
            let cbSm = q.makeCommandBuffer()
            let encSm = cbSm.renderCommandEncoder(descriptor: rpSm)
            encSm.setRenderPipelineState(pipeSm)
            encSm.setViewport(MTLViewport(originX: 0, originY: 0, width: 8, height: 8, znear: 0, zfar: 1))
            encSm.setVertexBuffer(qbuf, offset: 0, index: 0)
            encSm.setFragmentTexture(srcT, index: 0)
            encSm.setFragmentSamplerState(ssSm, index: 0)
            encSm.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
            encSm.endEncoding()
            cbSm.commit()
            let pSm = rtSm.getPixel(x: 4, y: 4)
            print("glsamplerpipe=px=\(pSm.r),\(pSm.g),\(pSm.b),\(pSm.a)")

            // ---- GL blend / cull / depth state across draws ----
            let mslBl = """
            struct VIn { float4 pos [[attribute(0)]]; };
            struct VOut { float4 pos [[position]]; float4 color; };
            vertex VOut vb(VIn in [[stage_in]]) { VOut o; o.pos = in.pos; o.color = float4(0.0, 1.0, 0.0, 1.0); return o; }
            fragment float4 fb(VOut in [[stage_in]]) { return in.color; }
            vertex VOut vr(VIn in [[stage_in]]) { VOut o; o.pos = in.pos; o.color = float4(1.0, 0.0, 0.0, 1.0); return o; }
            fragment float4 fr(VOut in [[stage_in]]) { return in.color; }
            """
            let libBl = try! dev.makeLibrary(source: mslBl, options: nil)
            func quadZ(_ z: Float) -> [Float] { return [-1,-1,z,1, 1,-1,z,1, 1,1,z,1, -1,-1,z,1, 1,1,z,1, -1,1,z,1] }
            func mkBlPipe(_ v: String, _ f: String, blend: Bool, depth: Bool) -> MTLRenderPipelineState {
                let pd = MTLRenderPipelineDescriptor()
                pd.vertexFunction = libBl.makeFunction(name: v)!
                pd.fragmentFunction = libBl.makeFunction(name: f)!
                pd.colorAttachments[0].pixelFormat = .rgba8Unorm
                pd.vertexDescriptor = vdI
                pd.useGLBackend = true
                if blend {
                    pd.colorAttachments[0].isBlendingEnabled = true
                    pd.colorAttachments[0].sourceRGBBlendFactor = .one
                    pd.colorAttachments[0].destinationRGBBlendFactor = .one
                    pd.colorAttachments[0].sourceAlphaBlendFactor = .one
                    pd.colorAttachments[0].destinationAlphaBlendFactor = .one
                }
                if depth { pd.depthAttachmentPixelFormat = .depth32Float }
                return try! dev.makeRenderPipelineState(descriptor: pd)
            }
            // additive blend: green quad then red quad over the same target → yellow
            let rtBl = dev.makeTexture(descriptor: tdGL)!
            let rpBl = MTLRenderPassDescriptor.renderPassDescriptor()
            rpBl.colorAttachments[0].texture = rtBl
            rpBl.colorAttachments[0].loadAction = .clear
            rpBl.colorAttachments[0].storeAction = .store
            rpBl.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
            let cbBl = q.makeCommandBuffer()
            let encBl = cbBl.renderCommandEncoder(descriptor: rpBl)
            encBl.setViewport(MTLViewport(originX: 0, originY: 0, width: 8, height: 8, znear: 0, zfar: 1))
            let q0: [UInt8] = quadZ(0).withUnsafeBufferPointer { Array(UnsafeRawBufferPointer($0)) }
            let qbuf0 = dev.makeBuffer(length: q0.count, options: 0)!; qbuf0.setBytes(q0)
            encBl.setRenderPipelineState(mkBlPipe("vb", "fb", blend: true, depth: false))
            encBl.setVertexBuffer(qbuf0, offset: 0, index: 0)
            encBl.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
            encBl.setRenderPipelineState(mkBlPipe("vr", "fr", blend: true, depth: false))
            encBl.setVertexBuffer(qbuf0, offset: 0, index: 0)
            encBl.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
            encBl.endEncoding()
            cbBl.commit()
            let pBl = rtBl.getPixel(x: 4, y: 4)
            print("glblend=px=\(pBl.r),\(pBl.g),\(pBl.b)")

            // cull: CCW triangle; cullBack keeps it, cullFront drops it
            let triBl: [Float] = [-1,-1,0,1, 1,-1,0,1, 1,1,0,1]
            let tb: [UInt8] = triBl.withUnsafeBufferPointer { Array(UnsafeRawBufferPointer($0)) }
            let tbuf = dev.makeBuffer(length: tb.count, options: 0)!; tbuf.setBytes(tb)
            func cullDraw(_ mode: UInt) -> (UInt8, UInt8, UInt8) {
                let rt = dev.makeTexture(descriptor: tdGL)!
                let rp = MTLRenderPassDescriptor.renderPassDescriptor()
                rp.colorAttachments[0].texture = rt
                rp.colorAttachments[0].loadAction = .clear
                rp.colorAttachments[0].storeAction = .store
                rp.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
                let cb = q.makeCommandBuffer()
                let enc = cb.renderCommandEncoder(descriptor: rp)
                enc.setRenderPipelineState(mkBlPipe("vb", "fb", blend: false, depth: false))
                enc.setViewport(MTLViewport(originX: 0, originY: 0, width: 8, height: 8, znear: 0, zfar: 1))
                enc.setVertexBuffer(tbuf, offset: 0, index: 0)
                enc.setCullMode(mode)
                enc.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
                enc.endEncoding(); cb.commit()
                let p = rt.getPixel(x: 4, y: 4)
                return (p.r, p.g, p.b)
            }
            let c0 = cullDraw(0), cbk = cullDraw(2), cfr = cullDraw(1)
            print("glcull=none=\(c0.0),\(c0.1) back=\(cbk.0),\(cbk.1) front=\(cfr.0),\(cfr.1)")

            // multi-draw depth: near green then far red with LESS → green stays
            let ddBl = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .depth32Float, width: 8, height: 8, mipmapped: false)
            ddBl.usage = [.shaderRead, .renderTarget]
            let rtDp = dev.makeTexture(descriptor: tdGL)!
            let dtexDp = dev.makeTexture(descriptor: ddBl)!
            let rpDp = MTLRenderPassDescriptor.renderPassDescriptor()
            rpDp.colorAttachments[0].texture = rtDp
            rpDp.colorAttachments[0].loadAction = .clear
            rpDp.colorAttachments[0].storeAction = .store
            rpDp.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
            rpDp.depthAttachment.texture = dtexDp
            rpDp.depthAttachment.loadAction = .clear
            rpDp.depthAttachment.clearDepth = 1.0
            let cbDp = q.makeCommandBuffer()
            let encDp = cbDp.renderCommandEncoder(descriptor: rpDp)
            let dsdDp = MTLDepthStencilDescriptor()
            dsdDp.depthCompareFunction = .less
            dsdDp.isDepthWriteEnabled = true
            let dssDp = dev.makeDepthStencilState(descriptor: dsdDp)!
            let qn: [UInt8] = quadZ(0.2).withUnsafeBufferPointer { Array(UnsafeRawBufferPointer($0)) }
            let qf: [UInt8] = quadZ(0.8).withUnsafeBufferPointer { Array(UnsafeRawBufferPointer($0)) }
            let vbnDp = dev.makeBuffer(length: qn.count, options: 0)!; vbnDp.setBytes(qn)
            let vbfDp = dev.makeBuffer(length: qf.count, options: 0)!; vbfDp.setBytes(qf)
            encDp.setViewport(MTLViewport(originX: 0, originY: 0, width: 8, height: 8, znear: 0, zfar: 1))
            encDp.setDepthStencilState(dssDp)
            encDp.setRenderPipelineState(mkBlPipe("vb", "fb", blend: false, depth: true))
            encDp.setVertexBuffer(vbnDp, offset: 0, index: 0)
            encDp.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
            encDp.setRenderPipelineState(mkBlPipe("vr", "fr", blend: false, depth: true))
            encDp.setVertexBuffer(vbfDp, offset: 0, index: 0)
            encDp.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
            encDp.endEncoding()
            cbDp.commit()
            let pDp = rtDp.getPixel(x: 4, y: 4)
            print("gldepthmulti=px=\(pDp.r),\(pDp.g),\(pDp.b)")

            // ---- GL MRT: 2 colour attachments via layout(location = 0/1) ----
            let vsMrt = """
            #version 300 es
            in vec3 a0;
            out vec3 vp;
            void main() { gl_Position = vec4(a0, 1.0); vp = a0; }
            """
            let fsMrt = """
            #version 300 es
            precision highp float;
            in vec3 vp;
            layout(location = 0) out vec4 o0;
            layout(location = 1) out vec4 o1;
            void main() { o0 = vec4(1.0, 0.0, 0.0, 1.0); o1 = vec4(0.0, 1.0, 0.0, 1.0); }
            """
            let mrtV: [Float] = [-1,-1,0, 1,-1,0, 1,1,0, -1,-1,0, 1,1,0, -1,1,0]
            let mrtR = dwGLRender3DMRT(width: 8, height: 8, vertexShader: vsMrt, fragmentShader: fsMrt,
                                        vertices: mrtV, nverts: 6, strideFloats: 3,
                                        attribs: [_DWGLAttrib(size: 3, offsetBytes: 0)], targets: 2)
            let mi = (4 * 8 + 4) * 4
            print("glmrt=count=\(mrtR.count) ok=\(mrtR.allSatisfy { $0.ok }) t0=\(mrtR[0].pixels[mi]),\(mrtR[0].pixels[mi+1]),\(mrtR[0].pixels[mi+2]) t1=\(mrtR[1].pixels[mi]),\(mrtR[1].pixels[mi+1]),\(mrtR[1].pixels[mi+2])")

            // ---- GL stencil test: mask pass (left half) + colour pass (full screen blue) ----
            let vsStc = """
            #version 300 es
            in vec3 a0;
            void main() { gl_Position = vec4(a0, 1.0); }
            """
            let fsStcMask = "#version 300 es\nprecision highp float;\nout vec4 o;\nvoid main() { o = vec4(1.0); }\n"
            let fsStcColor = "#version 300 es\nprecision highp float;\nout vec4 o;\nvoid main() { o = vec4(0.0, 0.0, 1.0, 1.0); }\n"
            let stcMask: [Float] = [-1,-1,0,  0,-1,0,  0,1,0,  -1,-1,0,  0,1,0,  -1,1,0]
            let stcFull: [Float] = [-1,-1,0,  1,-1,0,  1,1,0,  -1,-1,0,  1,1,0,  -1,1,0]
            let stcR = dwGLRender3DStencil(width: 8, height: 8,
                                           maskVertexShader: vsStc, maskFragmentShader: fsStcMask,
                                           maskVertices: stcMask, maskNverts: 6, maskStride: 3,
                                           maskAttribs: [_DWGLAttrib(size: 3, offsetBytes: 0)],
                                           colorVertexShader: vsStc, colorFragmentShader: fsStcColor,
                                           colorVertices: stcFull, colorNverts: 6, colorStride: 3,
                                           colorAttribs: [_DWGLAttrib(size: 3, offsetBytes: 0)])
            let sli = (4 * 8 + 2) * 4, sri = (4 * 8 + 6) * 4
            print("glstencil=ok=\(stcR.ok) left=\(stcR.pixels[sli]),\(stcR.pixels[sli+1]),\(stcR.pixels[sli+2]) right=\(stcR.pixels[sri]),\(stcR.pixels[sri+1]),\(stcR.pixels[sri+2])")

            // MTLTexture convenience: render GL into a Metal texture and read back
            let td8 = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: 8, height: 8, mipmapped: false)
            td8.usage = [.shaderRead, .renderTarget]
            let tGL = dev.makeTexture(descriptor: td8)!
            let okT = tGL.replaceWithGLRender(vertexShader: vsD, fragmentShader: fsD, vertices: vD, nverts: 12, strideFloats: 3,
                                              attribs: [_DWGLAttrib(size: 3, offsetBytes: 0)], useDepth: true)
            let pg = tGL.getPixel(x: 4, y: 4)
            print("glmtl=ok=\(okT) px=\(pg.r),\(pg.g),\(pg.b)")
        }

        // ---- device event log ----
        print("eventlog=\(dev.eventLog.joined(separator: ","))")
    }
}
