@_exported import Foundation
@_exported import CoreGraphics
@_exported import QuartzCore
@_exported import AppKit

// =====================================================================
// P2.3 — real OpenGL ES 3 (Mesa llvmpipe) backend for Metal
//
// `MetalGL.c` opens a surfaceless EGL/GLES3 context at runtime and renders a
// triangle batch with arbitrary GLSL ES 3.00 shaders, named uniforms, vertex
// attributes, an optional RGBA8 texture and an optional depth buffer into an
// FBO, reading the pixels back (top-left origin).  The Swift wrappers below
// expose it to Metal callers:
//   - `dwGLInit()/dwGLRenderer()/dwGLVersion()`: context info
//   - `dwGLRender3D(...)`: one draw → RGBA8 pixels
//   - `MTLDevice.renderGL3D(...)` and `MTLTexture.replaceWithGLRender(...)`:
//     convenience wrappers that write the pixels into an MTLTexture
//   - `MTLPipelineGL`: MSL vertex/fragment shader text → GLSL ES 3.00
//
// The 2D software renderer (`_rasterTriangle` / MSL interpreter) stays the
// default; the GL backend is opt-in for real 3D (matrices, depth, shaders).
// =====================================================================

public struct _DWGLUniform {
    public var name: String
    public var type: Int        // 0 mat4, 1 vec4, 2 vec3, 3 float, 4 int
    public var data: [Float]
    public init(name: String, type: Int, data: [Float]) { self.name = name; self.type = type; self.data = data }
    public static func mat4(_ name: String, _ m: [Float]) -> _DWGLUniform { return _DWGLUniform(name: name, type: 0, data: m) }
    public static func vec4(_ name: String, _ x: Float, _ y: Float, _ z: Float, _ w: Float) -> _DWGLUniform { return _DWGLUniform(name: name, type: 1, data: [x, y, z, w]) }
    public static func vec3(_ name: String, _ x: Float, _ y: Float, _ z: Float) -> _DWGLUniform { return _DWGLUniform(name: name, type: 2, data: [x, y, z]) }
    public static func float(_ name: String, _ v: Float) -> _DWGLUniform { return _DWGLUniform(name: name, type: 3, data: [v]) }
    public static func vec2(_ name: String, _ x: Float, _ y: Float) -> _DWGLUniform { return _DWGLUniform(name: name, type: 5, data: [x, y]) }
}

public struct _DWGLAttrib {
    public var size: Int
    public var offsetBytes: Int
    public init(size: Int, offsetBytes: Int) { self.size = size; self.offsetBytes = offsetBytes }
}

public struct _DWGLResult {
    public var ok: Bool
    public var pixels: [UInt8]
    public var error: String
    public init(ok: Bool, pixels: [UInt8], error: String) { self.ok = ok; self.pixels = pixels; self.error = error }
}

@_silgen_name("dw_gl_available")
public func _dwGLAvailable() -> Int32
@_silgen_name("dw_gl_renderer")
public func _dwGLRendererRaw() -> UnsafePointer<CChar>?
@_silgen_name("dw_gl_version")
public func _dwGLVersionRaw() -> UnsafePointer<CChar>?
@_silgen_name("dw_gl_last_error")
public func _dwGLLastErrorRaw() -> UnsafePointer<CChar>?
@_silgen_name("dw_gl_set_clear")
public func _dwGLSetClear(_ r: Float, _ g: Float, _ b: Float, _ a: Float)

/// Initialize the real GLES3 backend; returns true when Mesa/EGL is usable.
public func dwGLInit() -> Bool { return _dwGLAvailable() != 0 }
public func dwGLRenderer() -> String { return _dwGLRendererRaw().map { String(cString: $0) } ?? "" }
public func dwGLVersion() -> String { return _dwGLVersionRaw().map { String(cString: $0) } ?? "" }
public func dwGLLastError() -> String { return _dwGLLastErrorRaw().map { String(cString: $0) } ?? "" }

// C ABI mirror of DWGLUniform / DWGLAttrib in MetalGL.c
private struct _CDWGLUniform {
    var name: UnsafePointer<CChar>?
    var type: Int32
    var data: UnsafePointer<Float>?
}
private struct _CDWGLAttrib {
    var size: Int32
    var offsetBytes: Int32
}
@_silgen_name("dw_gl_draw3d")
private func _dwGLDraw3D(_ w: Int32, _ h: Int32,
                         _ vs: UnsafePointer<CChar>?, _ fs: UnsafePointer<CChar>?,
                         _ verts: UnsafePointer<Float>?, _ nverts: Int32, _ strideFloats: Int32,
                         _ attribs: UnsafePointer<_CDWGLAttrib>?, _ nattribs: Int32,
                         _ uniforms: UnsafePointer<_CDWGLUniform>?, _ nuniforms: Int32,
                         _ texRGBA: UnsafePointer<UInt8>?, _ texW: Int32, _ texH: Int32,
                         _ useDepth: Int32, _ outRGBA: UnsafeMutablePointer<UInt8>?) -> Int32

public struct _DWGLSampler {
    public var minFilter: Int   // 0 nearest, 1 linear
    public var magFilter: Int
    public var wrapS: Int       // 0 clamp, 1 repeat, 2 mirror, 3 clampToZero
    public var wrapT: Int
    public var mip: Bool
    public init(minFilter: Int = 1, magFilter: Int = 1, wrapS: Int = 1, wrapT: Int = 1, mip: Bool = false) {
        self.minFilter = minFilter; self.magFilter = magFilter; self.wrapS = wrapS; self.wrapT = wrapT; self.mip = mip
    }
}

public struct _DWGLState {
    public var blendEnabled: Bool
    public var srcRGB: Int, dstRGB: Int, rgbOp: Int
    public var srcA: Int, dstA: Int, aOp: Int
    public var blendColor: (Float, Float, Float, Float)
    public var cull: Int          // 0 none, 1 front, 2 back
    public var depthFunc: Int     // MTLCompareFunction raw
    public init(blendEnabled: Bool = false, srcRGB: Int = 1, dstRGB: Int = 0, rgbOp: Int = 0,
                srcA: Int = 1, dstA: Int = 0, aOp: Int = 0,
                blendColor: (Float, Float, Float, Float) = (0, 0, 0, 0),
                cull: Int = 0, depthFunc: Int = 3) {
        self.blendEnabled = blendEnabled
        self.srcRGB = srcRGB; self.dstRGB = dstRGB; self.rgbOp = rgbOp
        self.srcA = srcA; self.dstA = dstA; self.aOp = aOp
        self.blendColor = blendColor; self.cull = cull; self.depthFunc = depthFunc
    }
}

@_silgen_name("dw_gl_draw3d_persist")
private func _dwGLDraw3DPersist(_ w: Int32, _ h: Int32,
                                _ vs: UnsafePointer<CChar>?, _ fs: UnsafePointer<CChar>?,
                                _ verts: UnsafePointer<Float>?, _ nverts: Int32, _ strideFloats: Int32,
                                _ attribs: UnsafePointer<_CDWGLAttrib>?, _ nattribs: Int32,
                                _ uniforms: UnsafePointer<_CDWGLUniform>?, _ nuniforms: Int32,
                                _ texRGBA: UnsafePointer<UInt8>?, _ texW: Int32, _ texH: Int32,
                                _ useDepth: Int32, _ outRGBA: UnsafeMutablePointer<UInt8>?,
                                _ indices: UnsafePointer<UInt32>?, _ nindices: Int32, _ instanceCount: Int32,
                                _ minF: Int32, _ magF: Int32, _ wrapS: Int32, _ wrapT: Int32, _ mip: Int32,
                                _ blend: Int32, _ srcRGB: Int32, _ dstRGB: Int32, _ rgbOp: Int32,
                                _ srcA: Int32, _ dstA: Int32, _ aOp: Int32,
                                _ bcR: Float, _ bcG: Float, _ bcB: Float, _ bcA: Float,
                                _ cull: Int32, _ depthFunc: Int32,
                                _ initialRGBA: UnsafePointer<UInt8>?, _ initialDepth: UnsafePointer<Float>?, _ outDepth: UnsafeMutablePointer<Float>?) -> Int32

@_silgen_name("dw_gl_draw3d_state")
private func _dwGLDraw3DState(_ w: Int32, _ h: Int32,
                              _ vs: UnsafePointer<CChar>?, _ fs: UnsafePointer<CChar>?,
                              _ verts: UnsafePointer<Float>?, _ nverts: Int32, _ strideFloats: Int32,
                              _ attribs: UnsafePointer<_CDWGLAttrib>?, _ nattribs: Int32,
                              _ uniforms: UnsafePointer<_CDWGLUniform>?, _ nuniforms: Int32,
                              _ texRGBA: UnsafePointer<UInt8>?, _ texW: Int32, _ texH: Int32,
                              _ useDepth: Int32, _ outRGBA: UnsafeMutablePointer<UInt8>?,
                              _ indices: UnsafePointer<UInt32>?, _ nindices: Int32, _ instanceCount: Int32,
                              _ minF: Int32, _ magF: Int32, _ wrapS: Int32, _ wrapT: Int32, _ mip: Int32,
                              _ blend: Int32, _ srcRGB: Int32, _ dstRGB: Int32, _ rgbOp: Int32,
                              _ srcA: Int32, _ dstA: Int32, _ aOp: Int32,
                              _ bcR: Float, _ bcG: Float, _ bcB: Float, _ bcA: Float,
                              _ cull: Int32, _ depthFunc: Int32) -> Int32

@_silgen_name("dw_gl_draw3d_sampler")
private func _dwGLDraw3DSampler(_ w: Int32, _ h: Int32,
                                _ vs: UnsafePointer<CChar>?, _ fs: UnsafePointer<CChar>?,
                                _ verts: UnsafePointer<Float>?, _ nverts: Int32, _ strideFloats: Int32,
                                _ attribs: UnsafePointer<_CDWGLAttrib>?, _ nattribs: Int32,
                                _ uniforms: UnsafePointer<_CDWGLUniform>?, _ nuniforms: Int32,
                                _ texRGBA: UnsafePointer<UInt8>?, _ texW: Int32, _ texH: Int32,
                                _ useDepth: Int32, _ outRGBA: UnsafeMutablePointer<UInt8>?,
                                _ indices: UnsafePointer<UInt32>?, _ nindices: Int32, _ instanceCount: Int32,
                                _ minF: Int32, _ magF: Int32, _ wrapS: Int32, _ wrapT: Int32, _ mip: Int32) -> Int32

@_silgen_name("dw_gl_draw3d_ex")
private func _dwGLDraw3DEx(_ w: Int32, _ h: Int32,
                           _ vs: UnsafePointer<CChar>?, _ fs: UnsafePointer<CChar>?,
                           _ verts: UnsafePointer<Float>?, _ nverts: Int32, _ strideFloats: Int32,
                           _ attribs: UnsafePointer<_CDWGLAttrib>?, _ nattribs: Int32,
                           _ uniforms: UnsafePointer<_CDWGLUniform>?, _ nuniforms: Int32,
                           _ texRGBA: UnsafePointer<UInt8>?, _ texW: Int32, _ texH: Int32,
                           _ useDepth: Int32, _ outRGBA: UnsafeMutablePointer<UInt8>?,
                           _ indices: UnsafePointer<UInt32>?, _ nindices: Int32, _ instanceCount: Int32) -> Int32

/// Draw one triangle batch through real GLES3 (Mesa llvmpipe) into an RGBA8
/// image (top-left origin).
public func dwGLRender3D(width: Int, height: Int,
                         vertexShader vs: String, fragmentShader fs: String,
                         vertices: [Float], nverts: Int, strideFloats: Int,
                         attribs: [_DWGLAttrib], uniforms: [_DWGLUniform] = [],
                         texture: [UInt8]? = nil, texW: Int = 0, texH: Int = 0,
                         useDepth: Bool = false,
                         indices: [UInt32]? = nil, instanceCount: Int = 1,
                         sampler: _DWGLSampler? = nil, state: _DWGLState? = nil,
                         initialRGBA: [UInt8]? = nil, initialDepth: [Float]? = nil,
                         outDepth: UnsafeMutablePointer<Float>? = nil) -> _DWGLResult {
    if !dwGLInit() { return _DWGLResult(ok: false, pixels: [], error: dwGLLastError()) }
    var out = [UInt8](repeating: 0, count: width * height * 4)
    let ca: [_CDWGLAttrib] = attribs.map { _CDWGLAttrib(size: Int32($0.size), offsetBytes: Int32($0.offsetBytes)) }
    final class NameBox { var ptrs: [UnsafeMutablePointer<CChar>] = []; deinit { for p in ptrs { p.deallocate() } } }
    let nameBox = NameBox()
    for u in uniforms {
        let n = u.name.utf8CString
        let p = UnsafeMutablePointer<CChar>.allocate(capacity: n.count)
        for (i, b) in n.enumerated() { p[i] = CChar(b) }
        nameBox.ptrs.append(p)
    }
    let names: [UnsafeMutablePointer<CChar>] = nameBox.ptrs
    final class DataBox { var arrays: [[Float]]; init(_ a: [[Float]]) { arrays = a } }
    let box = DataBox(uniforms.map { u in
        var d = u.data
        if d.count < 16 { d += [Float](repeating: 0, count: 16 - d.count) }
        return d
    })
    var cUniforms: [_CDWGLUniform] = []
    for (i, u) in uniforms.enumerated() {
        cUniforms.append(_CDWGLUniform(name: UnsafePointer(names[i]), type: Int32(u.type), data: nil))
    }
    func callWith(_ idx: Int, _ ptrs: inout [UnsafePointer<Float>?], _ vsp: UnsafePointer<CChar>?, _ fsp: UnsafePointer<CChar>?, _ vbase: UnsafePointer<Float>?) -> Int32 {
        if idx == box.arrays.count {
            for i in 0..<cUniforms.count { cUniforms[i].data = ptrs[i] }
            return ca.withUnsafeBufferPointer { cap in
                cUniforms.withUnsafeBufferPointer { cup in
                    let ap: UnsafePointer<_CDWGLAttrib>? = cap.isEmpty ? nil : cap.baseAddress
                    let up: UnsafePointer<_CDWGLUniform>? = cup.isEmpty ? nil : cup.baseAddress
                    func go(_ tp: UnsafePointer<UInt8>?, _ ip: UnsafePointer<UInt32>?, _ tw: Int32, _ th: Int32, _ ni: Int32) -> Int32 {
                        if let st = state {
                            let sm = sampler ?? _DWGLSampler()
                            func call(_ initRGBA: UnsafePointer<UInt8>?, _ initDepth: UnsafePointer<Float>?) -> Int32 {
                                return _dwGLDraw3DPersist(Int32(width), Int32(height), vsp, fsp, vbase, Int32(nverts), Int32(strideFloats),
                                                          ap, Int32(ca.count), up, Int32(cUniforms.count),
                                                          tp, tw, th, useDepth ? 1 : 0, &out, ip, ni, Int32(instanceCount),
                                                          Int32(sm.minFilter), Int32(sm.magFilter), Int32(sm.wrapS), Int32(sm.wrapT), sm.mip ? 1 : 0,
                                                          st.blendEnabled ? 1 : 0, Int32(st.srcRGB), Int32(st.dstRGB), Int32(st.rgbOp),
                                                          Int32(st.srcA), Int32(st.dstA), Int32(st.aOp),
                                                          st.blendColor.0, st.blendColor.1, st.blendColor.2, st.blendColor.3,
                                                          Int32(st.cull), Int32(st.depthFunc),
                                                          initRGBA, initDepth, outDepth)
                            }
                            if let ir = initialRGBA, let idp = initialDepth {
                                return ir.withUnsafeBufferPointer { rp in idp.withUnsafeBufferPointer { dp in call(rp.baseAddress, dp.baseAddress) } }
                            }
                            if let ir = initialRGBA { return ir.withUnsafeBufferPointer { rp in call(rp.baseAddress, nil) } }
                            if let idp = initialDepth { return idp.withUnsafeBufferPointer { dp in call(nil, dp.baseAddress) } }
                            return call(nil, nil)
                        }
                        if let sm = sampler {
                            return _dwGLDraw3DSampler(Int32(width), Int32(height), vsp, fsp, vbase, Int32(nverts), Int32(strideFloats),
                                                      ap, Int32(ca.count), up, Int32(cUniforms.count),
                                                      tp, tw, th, useDepth ? 1 : 0, &out, ip, ni, Int32(instanceCount),
                                                      Int32(sm.minFilter), Int32(sm.magFilter), Int32(sm.wrapS), Int32(sm.wrapT), sm.mip ? 1 : 0)
                        }
                        return _dwGLDraw3DEx(Int32(width), Int32(height), vsp, fsp, vbase, Int32(nverts), Int32(strideFloats),
                                             ap, Int32(ca.count), up, Int32(cUniforms.count),
                                             tp, tw, th, useDepth ? 1 : 0, &out, ip, ni, Int32(instanceCount))
                    }
                    if let tex = texture, texW > 0, texH > 0 {
                        return tex.withUnsafeBufferPointer { tp in
                            if let idx = indices, !idx.isEmpty {
                                return idx.withUnsafeBufferPointer { ip in go(tp.baseAddress, ip.baseAddress, Int32(texW), Int32(texH), Int32(idx.count)) }
                            }
                            return go(tp.baseAddress, nil, Int32(texW), Int32(texH), 0)
                        }
                    }
                    if let idx = indices, !idx.isEmpty {
                        return idx.withUnsafeBufferPointer { ip in go(nil, ip.baseAddress, 0, 0, Int32(idx.count)) }
                    }
                    return go(nil, nil, 0, 0, 0)
                }
            }
        }
        return box.arrays[idx].withUnsafeBufferPointer { bp in
            ptrs[idx] = bp.baseAddress
            return callWith(idx + 1, &ptrs, vsp, fsp, vbase)
        }
    }
    let rc: Int32 = vs.withCString { vsp in
        fs.withCString { fsp in
            vertices.withUnsafeBufferPointer { vp in
                var ptrs = [UnsafePointer<Float>?](repeating: nil, count: box.arrays.count)
                return callWith(0, &ptrs, vsp, fsp, vp.baseAddress)
            }
        }
    }
    return _DWGLResult(ok: rc == 0, pixels: out, error: rc == 0 ? "" : dwGLLastError())
}

// ---- MTLDevice / MTLTexture convenience wrappers ---------------------------

extension MTLDevice {
    /// Render a 3D triangle batch with real GLES3 and return RGBA8 pixels.
    public func renderGL3D(width: Int, height: Int,
                           vertexShader vs: String, fragmentShader fs: String,
                           vertices: [Float], nverts: Int, strideFloats: Int,
                           attribs: [_DWGLAttrib], uniforms: [_DWGLUniform] = [],
                           texture: [UInt8]? = nil, texW: Int = 0, texH: Int = 0,
                           useDepth: Bool = false) -> _DWGLResult {
        return dwGLRender3D(width: width, height: height, vertexShader: vs, fragmentShader: fs,
                            vertices: vertices, nverts: nverts, strideFloats: strideFloats,
                            attribs: attribs, uniforms: uniforms, texture: texture, texW: texW, texH: texH,
                            useDepth: useDepth)
    }
}

extension MTLTexture {
    /// Fill this texture's pixels from a real GLES3 render of the given size
    /// (texture size must match width/height).
    @discardableResult
    public func replaceWithGLRender(vertexShader vs: String, fragmentShader fs: String,
                                    vertices: [Float], nverts: Int, strideFloats: Int,
                                    attribs: [_DWGLAttrib], uniforms: [_DWGLUniform] = [],
                                    texture: [UInt8]? = nil, texW: Int = 0, texH: Int = 0,
                                    useDepth: Bool = false) -> Bool {
        let r = dwGLRender3D(width: width, height: height, vertexShader: vs, fragmentShader: fs,
                             vertices: vertices, nverts: nverts, strideFloats: strideFloats,
                             attribs: attribs, uniforms: uniforms, texture: texture, texW: texW, texH: texH,
                             useDepth: useDepth)
        if !r.ok { return false }
        for y in 0..<height {
            for x in 0..<width {
                let i = (y * width + x) * 4
                if i + 3 < r.pixels.count {
                    setPixel(x: x, y: y, r: r.pixels[i], g: r.pixels[i + 1], b: r.pixels[i + 2], a: r.pixels[i + 3])
                }
            }
        }
        return true
    }
}

// ---- MSL → GLSL ES 3.00 (for simple vertex/fragment shaders) ---------------

public enum _MSLToGLSL {
    /// Convert a simple MSL function (`vertex|fragment <ret> name(params) { body }`)
    /// to a GLSL ES 3.00 shader.  Handles `[[stage_in]]` struct attributes
    /// (`a0`, `a1`, ... in declaration order), `[[position]]`, `float4(...)`,
    /// swizzles and arithmetic.  Returns nil when the shader uses features the
    /// converter does not support.
    public static func convert(kind: String, mslBody: String, attributes: [String] = ["position", "color"], outAttrs: [String] = ["position", "color"]) -> String? {
        // The MSL function is expected as a full declaration.
        let chars = Array(mslBody)
        guard let open = chars.firstIndex(of: "{"), let close = chars.lastIndex(of: "}") else { return nil }
        let body = String(chars[(open + 1)..<close])
        var glsl = "#version 300 es\nprecision highp float;\n"
        var bodyOut = body
        // Map `in.<member>` (stage_in) to `a<idx>` for vertex, `v_<member>` for fragment.
        if kind == "vertex" {
            for (i, a) in attributes.enumerated() {
                glsl += "in vec4 a\(i);\n"
                bodyOut = bodyOut.replacingOccurrences(of: "in.\(a)", with: "a\(i)")
                bodyOut = bodyOut.replacingOccurrences(of: "\(a)", with: "a\(i)")
            }
            for a in outAttrs {
                glsl += "out vec4 v_\(a);\n"
                bodyOut = bodyOut.replacingOccurrences(of: "o.\(a)", with: "v_\(a)")
            }
            glsl += "void main() {\n"
            bodyOut = bodyOut.replacingOccurrences(of: "return o;", with: "")
            glsl += bodyOut + "\n}\n"
            return glsl
        } else {
            for a in outAttrs where a != "position" {
                glsl += "in vec4 v_\(a);\n"
                bodyOut = bodyOut.replacingOccurrences(of: "in.\(a)", with: "v_\(a)")
            }
            glsl += "out vec4 fragColor;\n"
            bodyOut = bodyOut.replacingOccurrences(of: "return ", with: "fragColor = ")
            bodyOut = bodyOut.replacingOccurrences(of: ";", with: ";\n")
            glsl += "void main() {\n" + bodyOut + "\n}\n"
            return glsl
        }
    }
}


// ---- MTL pipeline → real GL: MSL vertex/fragment functions → GLSL ES 3.00 ----

/// Convert a Metal render pipeline's vertex/fragment MSL functions into GLSL
/// ES 3.00 shader sources for the real GLES3 backend, then draw.  Supports:
///   - vertex functions returning a struct (VOut with [[position]] + varyings)
///   - `[[stage_in]]` struct input attributes (bound to `a0`, `a1`, ... in
///     declaration order, matching the MTLVertexDescriptor attribute index)
///   - `constant U& u [[buffer(n)]]` uniforms, bound by name from `uniformValues`
///   - `texture2d<float> t [[texture(0)]]` + `sampler s [[sampler(0)]]`
/// Returns nil when the MSL uses features the converter does not cover.
public func dwGLConvertPipeline(vinfo: _DWShaderInfo, finfo: _DWShaderInfo) -> (vs: String, fs: String)? {
    // ---- vertex ----
    var vs = "#version 300 es\nprecision highp float;\n"
    var vbody = vinfo.body
    let inAttrs = vinfo.stageInAttrs
    for (i, m) in inAttrs.enumerated() {
        let ty = vinfo.structFields[vinfo.stageInStruct]?.first(where: { $0.name == m })?.type ?? "float4"
        vs += "in \(_glslType(ty)) a\(i);\n"
    }
    let outAttrs = vinfo.outAttrs
    let posField = vinfo.structPositionField[vinfo.outStruct] ?? "position"
    for m in outAttrs where m != posField {
        let ty = vinfo.structFields[vinfo.outStruct]?.first(where: { $0.name == m })?.type ?? "float4"
        vs += "out \(_glslType(ty)) v_\(m);\n"
    }
    // uniform structs → GLSL uniform members (flattened by field name)
    var declaredUniforms = Set<String>()
    for (name, b) in vinfo.paramBindings where b.kind == "buffer" {
        let ty = vinfo.paramTypes[name] ?? ""
        if let fields = vinfo.structFields[ty] {
            for f in fields where !declaredUniforms.contains(f.name) {
                declaredUniforms.insert(f.name)
                vs += "uniform \(_glslType(f.type)) \(f.name);\n"
            }
        }
    }
    // texture/sampler params in vertex shaders are rare; ignore.
    for (name, b) in vinfo.paramBindings where b.kind == "stage_in" {
        for (i, m) in inAttrs.enumerated() {
            vbody = vbody.replacingOccurrences(of: "\(name).\(m)", with: "a\(i)")
        }
    }
    for (name, b) in vinfo.paramBindings where b.kind == "instance_id" {
        // `uint iid [[instance_id]]` → GLSL gl_InstanceID (int)
        vbody = _dwReplaceIdent(vbody, name, "gl_InstanceID")
    }
    for (name, b) in vinfo.paramBindings where b.kind == "buffer" {
        let ty = vinfo.paramTypes[name] ?? ""
        if let fields = vinfo.structFields[ty] {
            for f in fields {
                vbody = vbody.replacingOccurrences(of: "\(name).\(f.name)", with: f.name)
            }
        }
    }
    // Rewrite the returned struct variable (`VOut o; ... return o;`) using the
    // parser's knowledge of `return o;` (the body may end with `return o;` and
    // contain `o.pos = ...` etc.).  The variable name is the last identifier
    // after the last `return`.
    var outVar = ""
    do {
        let cs = Array(vbody), rw = Array("return")
        var last = -1, i = 0
        while i + rw.count <= cs.count {
            if Array(cs[i..<(i + rw.count)]) == rw { last = i }
            i += 1
        }
        if last >= 0 {
            var j = last + rw.count
            while j < cs.count && (cs[j] == " " || cs[j] == "\t" || cs[j] == "\n" || cs[j] == "\r") { j += 1 }
            var nm = ""
            while j < cs.count && (cs[j].isLetter || cs[j].isNumber || cs[j] == "_") { nm.append(cs[j]); j += 1 }
            outVar = nm
        }
    }
    if !outVar.isEmpty {
        for m in outAttrs {
            let target = (m == posField) ? "gl_Position" : "v_\(m)"
            vbody = vbody.replacingOccurrences(of: "\(outVar).\(m)", with: target)
        }
        vbody = vbody.replacingOccurrences(of: "return \(outVar)", with: "return")
        vbody = vbody.replacingOccurrences(of: "return;", with: "")
    }
    // Drop MSL struct/local declarations (`VOut o;`, `float x = ...;`) that GLSL
    // cannot parse as-is: remove `<Struct> <name>;` declarations and rewrite
    // `<type> <name> =` into a plain assignment.  Must run BEFORE the struct
    // member rewrite above would have needed the declaration, and after the
    // `o.<member>` → `v_<member>` rewrite.
    vbody = _dwStripLocalDecls(vbody, structNames: Set(vinfo.structs))
    // GLSL ES 3.00 has no `float4` type (it is `vec4`); MSL constructors and
    // type names must be mapped in the body too.
    vbody = _dwMslTypesToGLSL(vbody)
    vs += "void main() {\n\(vbody)\n}\n"

    // ---- fragment ----
    var fs = "#version 300 es\nprecision highp float;\n"
    var fbody = finfo.fragBody
    let fIn = finfo.stageInAttrs
    for m in fIn where m != "position" {
        let ty = finfo.structFields[finfo.stageInStruct]?.first(where: { $0.name == m })?.type ?? "float4"
        fs += "in \(_glslType(ty)) v_\(m);\n"
    }
    var fUniforms = Set<String>()
    for (name, b) in finfo.paramBindings {
        if b.kind == "buffer" {
            let ty = finfo.paramTypes[name] ?? ""
            if let fields = finfo.structFields[ty] {
                for f in fields where !fUniforms.contains(f.name) {
                    fUniforms.insert(f.name)
                    fs += "uniform \(_glslType(f.type)) \(f.name);\n"
                }
            }
        }
    }
    for (name, b) in finfo.paramBindings {
        switch b.kind {
        case "stage_in":
            for m in fIn where m != "position" {
                fbody = fbody.replacingOccurrences(of: "\(name).\(m)", with: "v_\(m)")
            }
        case "buffer":
            let ty = finfo.paramTypes[name] ?? ""
            if let fields = finfo.structFields[ty] {
                for f in fields { fbody = fbody.replacingOccurrences(of: "\(name).\(f.name)", with: f.name) }
            }
        case "texture":
            fs += "uniform sampler2D \(name);\n"
            // `t.sample(s, uv)` → `texture(t, uv)`
            fbody = fbody.replacingOccurrences(of: "\(name).sample(", with: "texture(\(name), ")
            fbody = fbody.replacingOccurrences(of: ", \(samplerParamName(finfo)))", with: ")")
            fbody = fbody.replacingOccurrences(of: ",\(samplerParamName(finfo)))", with: ")")
        default: break
        }
    }
    fbody = _dwStripLocalDecls(fbody, structNames: Set(finfo.structs))
    fbody = _dwMslTypesToGLSL(fbody)
    fs += "out vec4 _fragColor;\nvoid main() {\n"
    // rewrite `return expr;` → `_fragColor = expr;`
    if let r = fbody.range(of: "return") {
        let expr = String(fbody[r.upperBound...]).trimmingCharacters(in: CharacterSet(charactersIn: " ;\n\t"))
        fbody = String(fbody[..<r.lowerBound]) + "_fragColor = \(expr);"
    }
    fs += "\(fbody)\n}\n"
    return (vs, fs)
}

private func _glslType(_ t: String) -> String {
    switch t {
    case "float2": return "vec2"
    case "float3": return "vec3"
    case "float4": return "vec4"
    case "int2": return "ivec2"
    case "int3": return "ivec3"
    case "int4": return "ivec4"
    default: return t
    }
}
private func samplerParamName(_ finfo: _DWShaderInfo) -> String {
    for (name, b) in finfo.paramBindings where b.kind == "sampler" { return name }
    return "s"
}


// ---- real GLES 3.1 compute (SSBO based) -----------------------------------

@_silgen_name("dw_gl_compute")
private func _dwGLComputeRaw(_ glsl: UnsafePointer<CChar>?, _ nbufs: Int32,
                             _ bufN: UnsafePointer<Int32>?, _ bufIn: UnsafePointer<UnsafePointer<Float>?>?,
                             _ bufOut: UnsafePointer<UnsafeMutablePointer<Float>?>?,
                             _ nx: Int32, _ ny: Int32, _ nz: Int32, _ lx: Int32, _ ly: Int32, _ lz: Int32) -> Int32

/// Run a real GLES 3.1 compute shader (SSBO `binding = N` → `b<N>[]`) through
/// the Mesa llvmpipe backend.  `buffers` are float arrays (binding order);
/// returns the readback arrays or nil on failure.
public func dwGLCompute(glsl: String, buffers: [[Float]], groups: (Int, Int, Int) = (1, 1, 1),
                        localSize: (Int, Int, Int) = (1, 1, 1)) -> [[Float]]? {
    if !dwGLInit() || buffers.isEmpty || buffers.count > 8 { return nil }
    let n = Int32(buffers.count)
    var counts = buffers.map { Int32($0.count) }
    let inputs: [[Float]] = buffers
    var outArrays = buffers.map { [Float](repeating: 0, count: $0.count) }
    let ok: Int32 = glsl.withCString { gp in
        counts.withUnsafeBufferPointer { cp in
            // pin input arrays
            func recIn(_ idx: Int, _ ptrs: inout [UnsafePointer<Float>?]) -> Int32 {
                if idx == inputs.count { return recOut(0, &ptrs, &outArrays, gp, cp, n) }
                return inputs[idx].withUnsafeBufferPointer { bp in
                    ptrs[idx] = bp.baseAddress
                    return recIn(idx + 1, &ptrs)
                }
            }
            func recOut(_ idx: Int, _ inPtrs: inout [UnsafePointer<Float>?], _ outs: inout [[Float]], _ gp: UnsafePointer<CChar>?, _ cp: UnsafeBufferPointer<Int32>, _ nb: Int32) -> Int32 {
                if idx == outs.count {
                    var outPtrs: [UnsafeMutablePointer<Float>?] = []
                    for i in 0..<outs.count {
                        let p = UnsafeMutablePointer<Float>.allocate(capacity: max(1, outs[i].count))
                        outPtrs.append(p)
                    }
                    let r: Int32 = outPtrs.withUnsafeBufferPointer { op in
                        inPtrs.withUnsafeBufferPointer { ip in
                            _dwGLComputeRaw(gp, nb, cp.baseAddress, ip.baseAddress, op.baseAddress,
                                            Int32(groups.0), Int32(groups.1), Int32(groups.2),
                                            Int32(localSize.0), Int32(localSize.1), Int32(localSize.2))
                        }
                    }
                    for i in 0..<outs.count {
                        if let p = outPtrs[i] {
                            for k in 0..<outs[i].count { outs[i][k] = p[k] }
                            p.deallocate()
                        }
                    }
                    return r
                }
                return recOut(idx + 1, &inPtrs, &outs, gp, cp, nb)
            }
            var ptrs = [UnsafePointer<Float>?](repeating: nil, count: inputs.count)
            return recIn(0, &ptrs)
        }
    }
    return ok == 0 ? outArrays : nil
}


/// Replace whole-word occurrences of `ident` in `src` with `repl`.
private func _dwReplaceIdent(_ src: String, _ ident: String, _ repl: String) -> String {
    let cs = Array(src)
    let idc = Array(ident)
    var out = ""
    var i = 0
    while i < cs.count {
        if i + idc.count <= cs.count && Array(cs[i..<(i + idc.count)]) == idc {
            let beforeOK = i == 0 || !(cs[i - 1].isLetter || cs[i - 1].isNumber || cs[i - 1] == "_")
            let after = i + idc.count
            let afterOK = after >= cs.count || !(cs[after].isLetter || cs[after].isNumber || cs[after] == "_")
            if beforeOK && afterOK { out += repl; i += idc.count; continue }
        }
        out.append(cs[i]); i += 1
    }
    return out
}


/// Remove/rewrite MSL local declarations that are invalid in GLSL:
///  - `VOut o;` (struct type declarations) → removed
///  - `float x = expr;` / `vec4 c = expr;` → `x = expr;` (assignment)
private func _dwStripLocalDecls(_ body: String, structNames: Set<String>) -> String {
    let cs = Array(body)
    let ws: Set<Character> = [" ", "\t", "\n", "\r"]
    let types: Set<String> = ["float", "float2", "float3", "float4", "int", "int2", "int3", "int4", "uint", "uint2", "uint3", "uint4", "bool"]
    var out = ""
    var cur = ""
    var inStmt = true
    var i = 0
    func flush(_ stmt: String) {
        let t = _dwTrimStr(stmt)
        if t.isEmpty { return }
        let toks = t.split(whereSeparator: { ws.contains($0) }).map(String.init)
        if toks.count >= 2 && structNames.contains(toks[0]) && !t.contains("=") {
            return  // `VOut o;` → drop
        }
        // GLSL accepts `float x = expr;` / `vec4 c = expr;` as-is (types are
        // mapped later by _dwMslTypesToGLSL), so keep typed locals untouched.
        out += t + ";"
    }
    while i < cs.count {
        let c = cs[i]
        if c == ";" {
            flush(cur)
            cur = ""
        } else {
            cur.append(c)
        }
        i += 1
    }
    if !_dwTrimStr(cur).isEmpty { flush(cur) }
    return out
}
private func _dwTrimStr(_ s: String) -> String {
    var a = Array(s)
    while let f = a.first, f == " " || f == "\t" || f == "\n" || f == "\r" { a.removeFirst() }
    while let l = a.last, l == " " || l == "\t" || l == "\n" || l == "\r" { a.removeLast() }
    return String(a)
}


/// Find the last occurrence of `needle` in `s` (String indices), scanning
/// manually (Foundation's range(of:range:) needs NSRange here).
private func _dwLastRange(_ s: String, _ needle: String) -> Range<String.Index>? {
    let cs = Array(s), nd = Array(needle)
    if nd.isEmpty || cs.count < nd.count { return nil }
    var foundStart = -1
    var i = 0
    while i + nd.count <= cs.count {
        if Array(cs[i..<(i + nd.count)]) == nd { foundStart = i }
        i += 1
    }
    if foundStart < 0 { return nil }
    let lo = s.index(s.startIndex, offsetBy: foundStart)
    let hi = s.index(lo, offsetBy: nd.count)
    return lo..<hi
}


/// Replace MSL vector type names in an expression/statement body with GLSL
/// equivalents (`float4` → `vec4`, `float3` → `vec3`, …), respecting word
/// boundaries.
private func _dwMslTypesToGLSL(_ src: String) -> String {
    var s = src
    for (a, b) in [("float4", "vec4"), ("float3", "vec3"), ("float2", "vec2"), ("half4", "vec4"), ("half3", "vec3"), ("half2", "vec2")] {
        s = _dwReplaceIdent(s, a, b)
    }
    return s
}


/// Map a Metal sampler descriptor to the GL sampler state (filters / wrap).
public func dwGLSamplerFromMTL(_ d: MTLSamplerDescriptor?) -> _DWGLSampler {
    guard let d = d else { return _DWGLSampler() }
    func filt(_ f: MTLSamplerMinMagFilter) -> Int { return f == .linear ? 1 : 0 }
    func wrap(_ m: MTLSamplerAddressMode) -> Int {
        switch m {
        case .repeatMode, .repeat: return 1
        case .mirrorRepeat, .mirrorClampToEdge: return 2
        case .clampToZero: return 3
        default: return 0
        }
    }
    let mip = d.mipFilter != .notMipmapped
    return _DWGLSampler(minFilter: filt(d.minFilter), magFilter: filt(d.magFilter),
                        wrapS: wrap(d.sAddressMode), wrapT: wrap(d.tAddressMode), mip: mip)
}


// ---- real GLES3 multiple render targets (MRT) ------------------------------

@_silgen_name("dw_gl_draw3d_mrt")
private func _dwGLDraw3DMrt(_ w: Int32, _ h: Int32,
                            _ vs: UnsafePointer<CChar>?, _ fs: UnsafePointer<CChar>?,
                            _ verts: UnsafePointer<Float>?, _ nverts: Int32, _ strideFloats: Int32,
                            _ attribs: UnsafePointer<_CDWGLAttrib>?, _ nattribs: Int32,
                            _ uniforms: UnsafePointer<_CDWGLUniform>?, _ nuniforms: Int32,
                            _ ntargets: Int32, _ outRGBA: UnsafeMutablePointer<UnsafeMutablePointer<UInt8>?>?) -> Int32

/// Draw one triangle batch into N colour attachments (MRT) through real
/// GLES3: the fragment shader writes `layout(location = i) out vec4` for each
/// target; returns one RGBA8 image per target (top-left origin).
public func dwGLRender3DMRT(width: Int, height: Int,
                            vertexShader vs: String, fragmentShader fs: String,
                            vertices: [Float], nverts: Int, strideFloats: Int,
                            attribs: [_DWGLAttrib], uniforms: [_DWGLUniform] = [],
                            targets: Int) -> [_DWGLResult] {
    if !dwGLInit() || targets < 1 || targets > 4 { return [] }
    let plane = width * height * 4
    var flat = [UInt8](repeating: 0, count: plane * targets)
    let ca: [_CDWGLAttrib] = attribs.map { _CDWGLAttrib(size: Int32($0.size), offsetBytes: Int32($0.offsetBytes)) }
    final class NameBox { var ptrs: [UnsafeMutablePointer<CChar>] = []; deinit { for p in ptrs { p.deallocate() } } }
    let nameBox = NameBox()
    for u in uniforms {
        let n = u.name.utf8CString
        let p = UnsafeMutablePointer<CChar>.allocate(capacity: n.count)
        for (i, b) in n.enumerated() { p[i] = CChar(b) }
        nameBox.ptrs.append(p)
    }
    let names = nameBox.ptrs
    final class DataBox { var arrays: [[Float]]; init(_ a: [[Float]]) { arrays = a } }
    let box = DataBox(uniforms.map { u in
        var d = u.data
        if d.count < 16 { d += [Float](repeating: 0, count: 16 - d.count) }
        return d
    })
    var cUniforms: [_CDWGLUniform] = []
    for (i, u) in uniforms.enumerated() {
        cUniforms.append(_CDWGLUniform(name: UnsafePointer(names[i]), type: Int32(u.type), data: nil))
    }
    func run(_ idx: Int, _ ptrs: inout [UnsafePointer<Float>?], _ vsp: UnsafePointer<CChar>?, _ fsp: UnsafePointer<CChar>?, _ vbase: UnsafePointer<Float>?) -> Int32 {
        if idx == box.arrays.count {
            for i in 0..<cUniforms.count { cUniforms[i].data = ptrs[i] }
            return ca.withUnsafeBufferPointer { cap in
                cUniforms.withUnsafeBufferPointer { cup in
                    flat.withUnsafeMutableBufferPointer { fp in
                        let base = fp.baseAddress
                        var outPtrs: [UnsafeMutablePointer<UInt8>?] = []
                        for i in 0..<targets { outPtrs.append(base?.advanced(by: i * plane)) }
                        return outPtrs.withUnsafeMutableBufferPointer { op in
                            _dwGLDraw3DMrt(Int32(width), Int32(height), vsp, fsp, vbase, Int32(nverts), Int32(strideFloats),
                                           cap.isEmpty ? nil : cap.baseAddress, Int32(ca.count),
                                           cup.isEmpty ? nil : cup.baseAddress, Int32(cUniforms.count),
                                           Int32(targets), op.baseAddress)
                        }
                    }
                }
            }
        }
        return box.arrays[idx].withUnsafeBufferPointer { bp in
            ptrs[idx] = bp.baseAddress
            return run(idx + 1, &ptrs, vsp, fsp, vbase)
        }
    }
    let rc: Int32 = vs.withCString { vsp in
        fs.withCString { fsp in
            vertices.withUnsafeBufferPointer { vp in
                var ptrs = [UnsafePointer<Float>?](repeating: nil, count: box.arrays.count)
                return run(0, &ptrs, vsp, fsp, vp.baseAddress)
            }
        }
    }
    var outs: [_DWGLResult] = []
    for i in 0..<targets {
        let px = Array(flat[(i * plane)..<((i + 1) * plane)])
        outs.append(_DWGLResult(ok: rc == 0, pixels: px, error: rc == 0 ? "" : dwGLLastError()))
    }
    return outs
}


// ---- real GLES3 stencil test (mask pass + colour pass) ---------------------

@_silgen_name("dw_gl_draw3d_stencil")
private func _dwGLDraw3DStencil(_ w: Int32, _ h: Int32,
                                _ vsMask: UnsafePointer<CChar>?, _ fsMask: UnsafePointer<CChar>?,
                                _ maskVerts: UnsafePointer<Float>?, _ nmask: Int32, _ maskStride: Int32,
                                _ maskAttribs: UnsafePointer<_CDWGLAttrib>?, _ nmaskAttribs: Int32,
                                _ vsColor: UnsafePointer<CChar>?, _ fsColor: UnsafePointer<CChar>?,
                                _ colorVerts: UnsafePointer<Float>?, _ ncolor: Int32, _ colorStride: Int32,
                                _ colorAttribs: UnsafePointer<_CDWGLAttrib>?, _ ncolorAttribs: Int32,
                                _ outRGBA: UnsafeMutablePointer<UInt8>?) -> Int32

/// Two-pass stencil: pass 1 writes stencil=1 where the mask covers (colour
/// writes off), pass 2 draws colour only where stencil==1 (GL_EQUAL).
/// Returns the final RGBA8 image (top-left origin) or nil on failure.
public func dwGLRender3DStencil(width: Int, height: Int,
                                maskVertexShader vsM: String, maskFragmentShader fsM: String,
                                maskVertices: [Float], maskNverts: Int, maskStride: Int,
                                maskAttribs: [_DWGLAttrib],
                                colorVertexShader vsC: String, colorFragmentShader fsC: String,
                                colorVertices: [Float], colorNverts: Int, colorStride: Int,
                                colorAttribs: [_DWGLAttrib]) -> _DWGLResult {
    if !dwGLInit() { return _DWGLResult(ok: false, pixels: [], error: dwGLLastError()) }
    var out = [UInt8](repeating: 0, count: width * height * 4)
    let ma: [_CDWGLAttrib] = maskAttribs.map { _CDWGLAttrib(size: Int32($0.size), offsetBytes: Int32($0.offsetBytes)) }
    let ca: [_CDWGLAttrib] = colorAttribs.map { _CDWGLAttrib(size: Int32($0.size), offsetBytes: Int32($0.offsetBytes)) }
    let rc: Int32 = vsM.withCString { vmp in
        fsM.withCString { fmp in
            vsC.withCString { vcp in
                fsC.withCString { fcp in
                    maskVertices.withUnsafeBufferPointer { mbp in
                        colorVertices.withUnsafeBufferPointer { cbp in
                            ma.withUnsafeBufferPointer { map in
                                ca.withUnsafeBufferPointer { cap in
                                    _dwGLDraw3DStencil(Int32(width), Int32(height), vmp, fmp, mbp.baseAddress, Int32(maskNverts), Int32(maskStride),
                                                       map.isEmpty ? nil : map.baseAddress, Int32(ma.count),
                                                       vcp, fcp, cbp.baseAddress, Int32(colorNverts), Int32(colorStride),
                                                       cap.isEmpty ? nil : cap.baseAddress, Int32(ca.count), &out)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    return _DWGLResult(ok: rc == 0, pixels: out, error: rc == 0 ? "" : dwGLLastError())
}
