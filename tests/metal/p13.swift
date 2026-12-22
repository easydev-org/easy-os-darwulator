import Foundation
import Metal

@main
struct P13Test {
    static func main() {
        let dev = MTLCreateSystemDefaultDevice()!
        let td = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: 8, height: 8, mipmapped: false)
        td.usage = [.shaderRead, .renderTarget]
        // ---- indexed draw ----
        let rt = dev.makeTexture(descriptor: td)!
        let rp = MTLRenderPassDescriptor.renderPassDescriptor()
        rp.colorAttachments[0].texture = rt
        rp.colorAttachments[0].loadAction = .clear
        rp.colorAttachments[0].storeAction = .store
        rp.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        let msl = """
        vertex float4 vmain(uint vid [[vertex_id]]) { return float4(0.0, 0.0, 0.0, 1.0); }
        fragment float4 fconst() { return float4(0.0, 1.0, 0.0, 1.0); }
        fragment float4 ftex(sampler s [[sampler(0)]], texture2d<float> t [[texture(0)]]) { return t.sample(s, float2(0.5, 0.5)); }
        kernel void noop(device float *out [[buffer(0)]], uint gid [[thread_position_in_grid]]) { out[gid] = out[gid]; }
        """
        let lib = try! dev.makeLibrary(source: msl, options: nil)
        let pd = MTLRenderPipelineDescriptor()
        pd.vertexFunction = lib.makeFunction(name: "vmain")!
        pd.fragmentFunction = lib.makeFunction(name: "fconst")!
        pd.colorAttachments[0].pixelFormat = .rgba8Unorm
        let vd = MTLVertexDescriptor()
        vd.attributes[0].format = .float4; vd.attributes[0].offset = 0; vd.attributes[0].bufferIndex = 0
        vd.layouts[0].stride = 16
        pd.vertexDescriptor = vd
        let pipe = try! dev.makeRenderPipelineState(descriptor: pd)
        print("spirv=\(pipe.spirvSummary)")
        let vf = lib.makeFunction(name: "vmain")!
        let ff = lib.makeFunction(name: "fconst")!
        print("spirv_vertex=\(vf.spirvOpcodes.joined(separator: ","))")
        print("spirv_fragment=\(ff.spirvOpcodes.joined(separator: ","))")
        // Check the fragment constant colour store: last Constant ids carry the RGBA bits.
        let magic = ff.spirv[0]
        let version = ff.spirv[1]
        print("spirv_header=\(String(magic, radix: 16)):\(String(version, radix: 16)) bound=\(ff.spirv[3])")
        let q = dev.makeCommandQueue()
        let cb = q.makeCommandBuffer()
        let enc = cb.renderCommandEncoder(descriptor: rp)
        enc.setRenderPipelineState(pipe)
        enc.setViewport(MTLViewport(originX: 0, originY: 0, width: 8, height: 8, znear: 0, zfar: 1))
        let verts: [Float] = [
            -1, -1, 0, 1,
             1, -1, 0, 1,
             1,  1, 0, 1,
            -1,  1, 0, 1,
        ]
        let vbBytes: [UInt8] = verts.withUnsafeBufferPointer { Array(UnsafeRawBufferPointer($0)) }
        let vbuf = dev.makeBuffer(length: vbBytes.count, options: 0)!
        vbuf.setBytes(vbBytes)
        var idx: [UInt16] = [0, 1, 2, 0, 2, 3]
        let idxBytes: [UInt8] = idx.withUnsafeBufferPointer { Array(UnsafeRawBufferPointer($0)) }
        let ibuf = dev.makeBuffer(length: idxBytes.count, options: 0)!
        ibuf.setBytes(idxBytes)
        enc.setVertexBuffer(vbuf, offset: 0, index: 0)
        enc.drawIndexedPrimitives(type: .triangle, indexCount: 6, indexType: .uint16, indexBuffer: ibuf, indexBufferOffset: 0)
        enc.endEncoding()
        cb.commit()
        let px = rt.getPixel(x: 4, y: 4)
        print("indexed=\(px.r),\(px.g),\(px.b),\(px.a) ops=\(cb.recorder.names.joined(separator: ","))")

        // ---- depth test: near green then far red, depth less keeps green ----
        let rtd = dev.makeTexture(descriptor: td)!
        let dd = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .depth32Float, width: 8, height: 8, mipmapped: false)
        dd.usage = [.shaderRead, .renderTarget]
        let dtex = dev.makeTexture(descriptor: dd)!
        let rp2 = MTLRenderPassDescriptor.renderPassDescriptor()
        rp2.colorAttachments[0].texture = rtd
        rp2.colorAttachments[0].loadAction = .clear
        rp2.colorAttachments[0].storeAction = .store
        rp2.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        rp2.depthAttachment.texture = dtex
        rp2.depthAttachment.loadAction = .clear
        rp2.depthAttachment.clearDepth = 1.0
        let msl2 = """
        vertex float4 vmain(uint vid [[vertex_id]]) { return float4(0.0, 0.0, 0.0, 1.0); }
        fragment float4 fg() { return float4(0.0, 1.0, 0.0, 1.0); }
        fragment float4 fr() { return float4(1.0, 0.0, 0.0, 1.0); }
        """
        let lib2 = try! dev.makeLibrary(source: msl2, options: nil)
        func makePipe(_ frag: String) -> MTLRenderPipelineState {
            let p = MTLRenderPipelineDescriptor()
            p.vertexFunction = lib2.makeFunction(name: "vmain")!
            p.fragmentFunction = lib2.makeFunction(name: frag)!
            p.colorAttachments[0].pixelFormat = .rgba8Unorm
            p.depthAttachmentPixelFormat = .depth32Float
            let v = MTLVertexDescriptor()
            v.attributes[0].format = .float4; v.attributes[0].offset = 0; v.attributes[0].bufferIndex = 0
            v.layouts[0].stride = 16
            p.vertexDescriptor = v
            return try! dev.makeRenderPipelineState(descriptor: p)
        }
        let pipeNear = makePipe("fg")
        let pipeFar = makePipe("fr")
        let dsd = MTLDepthStencilDescriptor()
        dsd.depthCompareFunction = .less
        dsd.isDepthWriteEnabled = true
        let dss = dev.makeDepthStencilState(descriptor: dsd)!
        let cb2 = q.makeCommandBuffer()
        let enc2 = cb2.renderCommandEncoder(descriptor: rp2)
        enc2.setDepthStencilState(dss)
        enc2.setViewport(MTLViewport(originX: 0, originY: 0, width: 8, height: 8, znear: 0, zfar: 1))
        // near triangle at z=0.25 (green)
        let near: [Float] = [-1,-1,0.25,1, 1,-1,0.25,1, 1,1,0.25,1, -1,1,0.25,1]
        let nb: [UInt8] = near.withUnsafeBufferPointer { Array(UnsafeRawBufferPointer($0)) }
        let nbuf = dev.makeBuffer(length: nb.count, options: 0)!
        nbuf.setBytes(nb)
        enc2.setRenderPipelineState(pipeNear)
        enc2.setVertexBuffer(nbuf, offset: 0, index: 0)
        enc2.drawIndexedPrimitives(type: .triangle, indexCount: 6, indexType: .uint16, indexBuffer: ibuf, indexBufferOffset: 0)
        // far triangle at z=0.75 (red) must be rejected
        let far: [Float] = [-1,-1,0.75,1, 1,-1,0.75,1, 1,1,0.75,1, -1,1,0.75,1]
        let fb: [UInt8] = far.withUnsafeBufferPointer { Array(UnsafeRawBufferPointer($0)) }
        let fbuf = dev.makeBuffer(length: fb.count, options: 0)!
        fbuf.setBytes(fb)
        enc2.setRenderPipelineState(pipeFar)
        enc2.setVertexBuffer(fbuf, offset: 0, index: 0)
        enc2.drawIndexedPrimitives(type: .triangle, indexCount: 6, indexType: .uint16, indexBuffer: ibuf, indexBufferOffset: 0)
        enc2.endEncoding()
        cb2.commit()
        let dpx = rtd.getPixel(x: 4, y: 4)
        print("depth=\(dpx.r),\(dpx.g),\(dpx.b),\(dpx.a) z=\(dtex.depth[4*8+4])")

        // ---- blending: red 50% over blue clear with sourceAlpha/oneMinusSourceAlpha ----
        let rtb = dev.makeTexture(descriptor: td)!
        let rpb = MTLRenderPassDescriptor.renderPassDescriptor()
        rpb.colorAttachments[0].texture = rtb
        rpb.colorAttachments[0].loadAction = .clear
        rpb.colorAttachments[0].storeAction = .store
        rpb.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 1, alpha: 1)
        let msl3 = """
        vertex float4 vmain(uint vid [[vertex_id]]) { return float4(0.0, 0.0, 0.0, 1.0); }
        fragment float4 fhalf() { return float4(1.0, 0.0, 0.0, 0.5); }
        """
        let lib3 = try! dev.makeLibrary(source: msl3, options: nil)
        let pdb = MTLRenderPipelineDescriptor()
        pdb.vertexFunction = lib3.makeFunction(name: "vmain")!
        pdb.fragmentFunction = lib3.makeFunction(name: "fhalf")!
        pdb.colorAttachments[0].pixelFormat = .rgba8Unorm
        pdb.colorAttachments[0].isBlendingEnabled = true
        pdb.colorAttachments[0].sourceRGBBlendFactor = .sourceAlpha
        pdb.colorAttachments[0].destinationRGBBlendFactor = .oneMinusSourceAlpha
        pdb.colorAttachments[0].sourceAlphaBlendFactor = .one
        pdb.colorAttachments[0].destinationAlphaBlendFactor = .oneMinusSourceAlpha
        let vdb = MTLVertexDescriptor()
        vdb.attributes[0].format = .float4; vdb.attributes[0].offset = 0; vdb.attributes[0].bufferIndex = 0
        vdb.layouts[0].stride = 16
        pdb.vertexDescriptor = vdb
        let pipeB = try! dev.makeRenderPipelineState(descriptor: pdb)
        let cb3 = q.makeCommandBuffer()
        let enc3 = cb3.renderCommandEncoder(descriptor: rpb)
        enc3.setRenderPipelineState(pipeB)
        enc3.setViewport(MTLViewport(originX: 0, originY: 0, width: 8, height: 8, znear: 0, zfar: 1))
        enc3.setVertexBuffer(vbuf, offset: 0, index: 0)
        enc3.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
        enc3.endEncoding()
        cb3.commit()
        let bpx = rtb.getPixel(x: 4, y: 4)
        print("blend=\(bpx.r),\(bpx.g),\(bpx.b),\(bpx.a)")

        // ---- texture sampling: 2x2 texture sampled across a fullscreen quad ----
        let sd2 = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: 2, height: 2, mipmapped: false)
        sd2.usage = [.shaderRead]
        let src = dev.makeTexture(descriptor: sd2)!
        let pxData: [UInt8] = [
            255,0,0,255,  0,255,0,255,  0,0,255,255,  255,255,0,255,
        ]
        src.replace(region: MTLRegion.make2D(x: 0, y: 0, width: 2, height: 2), mipmapLevel: 0, withBytes: pxData, bytesPerRow: 8)
        let rtt = dev.makeTexture(descriptor: td)!
        let rpt = MTLRenderPassDescriptor.renderPassDescriptor()
        rpt.colorAttachments[0].texture = rtt
        rpt.colorAttachments[0].loadAction = .clear
        rpt.colorAttachments[0].storeAction = .store
        rpt.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        let pdt = MTLRenderPipelineDescriptor()
        pdt.vertexFunction = lib.makeFunction(name: "vmain")!
        pdt.fragmentFunction = lib.makeFunction(name: "ftex")!
        pdt.colorAttachments[0].pixelFormat = .rgba8Unorm
        let vdt = MTLVertexDescriptor()
        vdt.attributes[0].format = .float4; vdt.attributes[0].offset = 0; vdt.attributes[0].bufferIndex = 0
        vdt.layouts[0].stride = 16
        pdt.vertexDescriptor = vdt
        let pipeT = try! dev.makeRenderPipelineState(descriptor: pdt)
        let sd = MTLSamplerDescriptor()
        sd.minFilter = .nearest; sd.magFilter = .nearest
        let ss = dev.makeSamplerState(descriptor: sd)!
        let cb4 = q.makeCommandBuffer()
        let enc4 = cb4.renderCommandEncoder(descriptor: rpt)
        enc4.setRenderPipelineState(pipeT)
        enc4.setViewport(MTLViewport(originX: 0, originY: 0, width: 8, height: 8, znear: 0, zfar: 1))
        enc4.setVertexBuffer(vbuf, offset: 0, index: 0)
        enc4.setFragmentTexture(src, index: 0)
        enc4.setFragmentSamplerState(ss, index: 0)
        enc4.drawIndexedPrimitives(type: .triangle, indexCount: 6, indexType: .uint16, indexBuffer: ibuf, indexBufferOffset: 0)
        enc4.endEncoding()
        cb4.commit()
        let t00 = rtt.getPixel(x: 1, y: 1)
        let t11 = rtt.getPixel(x: 6, y: 6)
        print("texture=tl=\(t00.r),\(t00.g),\(t00.b) br=\(t11.r),\(t11.g),\(t11.b) sample=\(src.sample(u: 0.25, v: 0.25))")


        // ---- compute pipeline spirv ----
        let cd = MTLComputePipelineDescriptor()
        cd.computeFunction = lib.makeFunction(name: "noop")!
        let cp = try! dev.makeComputePipelineState(descriptor: cd)
        print("compute=\(cp.spirvModule):\(cp.spirvWordCount)")
        print("P13_TEST_DONE")
    }
}
