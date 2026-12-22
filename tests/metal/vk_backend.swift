import Foundation
import Metal

@main
struct VkBackendTest {
    static func cstr(_ s: String) -> UnsafePointer<UInt8> {
        let p = UnsafeMutablePointer<UInt8>.allocate(capacity: s.utf8.count + 1)
        for (i, b) in Array(s.utf8).enumerated() { p[i] = b }
        p[s.utf8.count] = 0
        return UnsafePointer(p)
    }
    static func main() {
        let dev = MTLCreateSystemDefaultDevice()!
        let msl = """
        struct VIn { float4 pos [[attribute(0)]]; float4 color [[attribute(1)]]; };
        struct VOut { float4 pos [[position]]; float4 color; };
        struct U { float scale; float bias; };
        vertex VOut vmain(VIn in [[stage_in]], constant U &u [[buffer(0)]]) {
            VOut o; o.pos = in.pos; o.color = in.color * u.scale + u.bias; return o;
        }
        fragment float4 fmain(VOut in [[stage_in]]) {
            return in.color;
        }
        fragment float4 fconst() { return float4(0.0, 1.0, 0.0, 1.0); }
        kernel void scale(device float *out [[buffer(0)]], device const float *in [[buffer(1)]], constant float &k [[buffer(2)]], uint gid [[thread_position_in_grid]]) {
            float v = in[gid] * k;
            if (v > 0.0) { out[gid] = v + 1.0; } else { out[gid] = 0.0; }
        }
        """
        let lib = try! dev.makeLibrary(source: msl, options: nil)
        let names = lib.functionNames
        let vf = lib.makeFunction(name: "vmain")!
        let ff = lib.makeFunction(name: "fmain")!
        let kf = lib.makeFunction(name: "scale")!
        // ---- broader MSL subset parsing ----
        print("msl=names=\(names.joined(separator: ",")) vertex=\(vf.functionType == .vertex) fragment=\(ff.functionType == .fragment) kernel=\(kf.functionType == .kernel)")
        print("msl_params=\(vf.shaderInfo.params) kernel_params=\(kf.shaderInfo.params) structs=\(vf.shaderInfo.structs) stagein=\(vf.shaderInfo.usesStageIn) cbuffer=\(kf.shaderInfo.usesConstantBuffer) branch=\(kf.shaderInfo.usesBranch)")
        // ---- real Vulkan (lavapipe) validation of the emitted SPIR-V ----
        let initR = _dwVkInit()
        var nb = [UInt8](repeating: 0, count: 256)
        let n = nb.withUnsafeMutableBufferPointer { _dwVkDeviceName($0.baseAddress, 256) }
        let vkName = String(decoding: nb[0..<max(0, Int(n))], as: UTF8.self)
        print("vulkan=init=\(initR) lavapipe=\(vkName.contains("llvmpipe"))")
        let gfx = vf.spirv.withUnsafeBufferPointer { vp in
            ff.spirv.withUnsafeBufferPointer { fp in
                _dwVkValidateGraphics(vp.baseAddress, vp.count, cstr("vmain"), fp.baseAddress, fp.count, cstr("fmain"))
            }
        }
        let gfx2 = vf.spirv.withUnsafeBufferPointer { vp in
            lib.makeFunction(name: "fconst")!.spirv.withUnsafeBufferPointer { fp in
                _dwVkValidateGraphics(vp.baseAddress, vp.count, cstr("vmain"), fp.baseAddress, fp.count, cstr("fconst"))
            }
        }
        let comp = kf.spirv.withUnsafeBufferPointer { _dwVkValidateCompute($0.baseAddress, $0.count, cstr("scale")) }
        let disp = kf.spirv.withUnsafeBufferPointer { _dwVkDispatchCompute($0.baseAddress, $0.count, cstr("scale")) }
        print("vulkan_pipelines=graphics=\(gfx) graphics_const=\(gfx2) compute=\(comp) dispatch=\(disp)")
        // SPIR-V structural invariants of the emitted modules
        print("spirv=vertex_magic=\(String(vf.spirv[0], radix: 16)) words=\(vf.spirv.count) fragment_words=\(ff.spirv.count) kernel_words=\(kf.spirv.count)")
        print("VK_BACKEND_DONE")
    }
}
