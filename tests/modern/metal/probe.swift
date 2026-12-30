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

        // ---- device event log ----
        print("eventlog=\(dev.eventLog.joined(separator: ","))")
    }
}
