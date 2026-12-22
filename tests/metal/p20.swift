import Foundation
import Metal
import CoreGraphics

@_silgen_name("getenv")
func _p20Getenv(_ name: UnsafePointer<CChar>?) -> UnsafePointer<CChar>?

@main
struct P20Test {
    static func main() {
        guard let dev = MTLCreateSystemDefaultDevice() else { print("nodev"); return }
        // MSL AST: arithmetic fragment
        let src = """
        #include <metal_stdlib>
        using namespace metal;
        fragment float4 gradFrag(VOut in [[stage_in]], constant U &u [[buffer(0)]]) {
            return float4(in.color.r * 0.5 + 0.25, in.color.g * 0.5, in.color.b, 1.0);
        }
        vertex float4 vs(VIn in [[stage_in]]) { return float4(in.pos, 1.0); }
        kernel void scale(device float *out [[buffer(0)]], device const float *in [[buffer(1)]], uint i [[id]]) {
            out[i] = in[i] * 3.0;
        }
        """
        let ast = _DWParseMSLAST(src)
        let grad = ast["gradFrag"]
        print("ast=fn=\(ast.count) grad=\(grad?.statements.count ?? 0) params=\(grad?.params.joined(separator: ",") ?? "")")
        var ret: _MSLExpr? = nil
        if let s = grad?.statements.first, case .returnExpr(let e) = s.kind { ret = e }
        let env: [String: Float] = ["in.color.r": 0.8, "in.color.g": 0.4, "in.color.b": 0.2]
        if let r = ret {
            let val = _DWMSLEval(r, env)
            print("eval=\(val > 0.6 && val < 0.7)")
        } else {
            print("eval=false")
        }
        // AST for a constant fragment still parses.
        let cst = _DWParseMSLAST("fragment float4 c() { return float4(1.0, 0.0, 0.5, 1.0); }")
        if let s = cst["c"]?.statements.first, case .returnExpr(let e) = s.kind {
            print("const=\(_DWMSLEval(e, [:]))")
        }

        let noVk = "DW_P20_NO_VK".withCString { _p20Getenv($0) } != nil
        // Real Vulkan triangle render via pipeline
        let constSrc = """
        #include <metal_stdlib>
        using namespace metal;
        vertex float4 vs(VIn in [[stage_in]]) { return float4(in.pos, 1.0); }
        fragment float4 solidFrag() { return float4(0.25, 0.5, 1.0, 1.0); }
        """
        let lib = try! dev.makeLibrary(source: constSrc, options: nil)
        let vf = lib.makeFunction(name: "vs")!
        let ff = lib.makeFunction(name: "solidFrag")!
        let d = MTLRenderPipelineDescriptor()
        d.vertexFunction = vf
        d.fragmentFunction = ff
        d.colorAttachments[0].pixelFormat = .bgra8Unorm
        let pipe = try! dev.makeRenderPipelineState(descriptor: d)
        if noVk {
            // Degraded path (no Vulkan device, e.g. inside easyos QEMU): the
            // pipeline still works through the software rasterizer.
            print("vkrender=unavailable")
        } else if let px = pipe.renderTriangle(width: 16, height: 16) {
            let c = (px[(8 * 16 + 8) * 4], px[(8 * 16 + 8) * 4 + 1], px[(8 * 16 + 8) * 4 + 2], px[(8 * 16 + 8) * 4 + 3])
            // corner is clear (0,0,0,255)
            let corner = (px[0], px[1], px[2], px[3])
            print("vkrender=center=\(c.0),\(c.1),\(c.2),\(c.3) corner=\(corner.0),\(corner.1),\(corner.2),\(corner.3)")
        } else {
            print("vkrender=nil")
        }

        // Compute dispatch through the real Vulkan device
        let lib2 = try! dev.makeLibrary(source: src, options: nil)
        let gff = lib2.makeFunction(name: "gradFrag")!
        let gd = MTLRenderPipelineDescriptor()
        gd.vertexFunction = lib2.makeFunction(name: "vs")!
        gd.fragmentFunction = gff
        gd.colorAttachments[0].pixelFormat = .bgra8Unorm
        let gpipe = try! dev.makeRenderPipelineState(descriptor: gd)
        let cf = lib2.makeFunction(name: "scale")!
        let cd = MTLComputePipelineDescriptor()
        cd.computeFunction = cf
        let cps = try! dev.makeComputePipelineState(descriptor: cd)
        if noVk {
            print("vkcompute=unavailable spirv=\(cf.spirvOpcodes.contains("EntryPoint"))")
        } else {
            print("vkcompute=dispatch=\(cps.dispatchOnVulkan()) spirv=\(cf.spirvOpcodes.contains("EntryPoint"))")
        }

        // Software rasterizer still works for shaders with arithmetic
        let q = dev.makeCommandQueue()
        let cb = q.makeCommandBuffer()
        let rpd = MTLRenderPassDescriptor.renderPassDescriptor()
        let tex = dev.makeTexture(descriptor: MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: 8, height: 8, mipmapped: false))!
        rpd.colorAttachments[0].texture = tex
        rpd.colorAttachments[0].loadAction = .clear
        rpd.colorAttachments[0].storeAction = .store
        rpd.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        let enc = cb.renderCommandEncoder(descriptor: rpd)
        let vb = dev.makeBuffer(length: 48, options: 0)!
        let verts: [Float] = [-1, -1, 0, 1,  3, -1, 0, 1,  -1, 3, 0, 1]
        verts.withUnsafeBytes { raw in
            vb.contents().copyMemory(from: raw.baseAddress!, byteCount: 48)
        }
        enc.setVertexBuffer(vb, offset: 0, index: 0)
        enc.setRenderPipelineState(gpipe)
        enc.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        enc.endEncoding()
        cb.commit()
        cb.waitUntilCompleted()
        let cp = tex.getPixel(x: 4, y: 4)
        print("swraster=pixel=\(cp.r),\(cp.g),\(cp.b),\(cp.a)")
        print("P20_TEST_DONE")
    }
}
