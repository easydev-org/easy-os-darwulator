@_exported import Foundation
@_exported import CoreGraphics

// =====================================================================
// Metal API surface (Swift) backed by a software rasterizer and a
// Metal -> Vulkan command-translation recorder. The public types follow
// Apple's Metal naming and enum raw values so Swift and Objective-C
// callers compile unchanged.
// =====================================================================

public struct MTLResourceOptions: OptionSet, Equatable, ExpressibleByIntegerLiteral {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init(integerLiteral value: UInt) { self.rawValue = value }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
    public static let storageModeShared = MTLResourceOptions(rawValue: 0)
    public static let storageModePrivate = MTLResourceOptions(rawValue: 1 << 1)
    public static let storageModeManaged = MTLResourceOptions(rawValue: 1 << 2)
    public static let storageModeMemoryless = MTLResourceOptions(rawValue: 1 << 4)
    public static let cpuCacheModeWriteCombined = MTLResourceOptions(rawValue: 1 << 0)
    public static let hazardTrackingModeTracked = MTLResourceOptions(rawValue: 1 << 3)
    public static let hazardTrackingModeUntracked = MTLResourceOptions(rawValue: 1 << 4)
    public static let optionCPUCacheModeWriteCombined = MTLResourceOptions(rawValue: 1 << 0)
    public static let `default` = MTLResourceOptions(rawValue: 0)
}
public struct MTLResourceOptionsBox {
    public static let storageModeShared: MTLResourceOptions = MTLResourceOptions(rawValue: 0)
    public static let storageModePrivate: MTLResourceOptions = MTLResourceOptions(rawValue: 1 << 1)
    public static let storageModeManaged: MTLResourceOptions = MTLResourceOptions(rawValue: 1 << 2)
    public static let cpuCacheModeWriteCombined: MTLResourceOptions = MTLResourceOptions(rawValue: 1 << 0)
}

public struct MTLSize: Equatable {
    public init() { self.width = 0; self.height = 0; self.depth = 1 }
    public var width: Int
    public var height: Int
    public var depth: Int
    public init(width: Int, height: Int, depth: Int = 1) { self.width = width; self.height = height; self.depth = depth }
}
public struct MTLOrigin: Equatable {
    public init() { self.x = 0; self.y = 0; self.z = 0 }
    public var x: Int; public var y: Int; public var z: Int
    public init(x: Int = 0, y: Int = 0, z: Int = 0) { self.x = x; self.y = y; self.z = z }
}
public struct MTLRegion: Equatable {
    public init() { self.origin = MTLOrigin(); self.size = MTLSize(width: 0, height: 0, depth: 1) }
    public var origin: MTLOrigin
    public var size: MTLSize
    public init(origin: MTLOrigin, size: MTLSize) { self.origin = origin; self.size = size }
    public static func make2D(x: Int, y: Int, width: Int, height: Int) -> MTLRegion {
        return MTLRegion(origin: MTLOrigin(x: x, y: y, z: 0), size: MTLSize(width: width, height: height, depth: 1))
    }
}
public struct MTLViewport: Equatable {
    public init() { self.originX = 0; self.originY = 0; self.width = 0; self.height = 0; self.znear = 0; self.zfar = 1 }
    public var originX: Double, originY: Double, width: Double, height: Double, znear: Double, zfar: Double
    public init(originX: Double = 0, originY: Double = 0, width: Double, height: Double, znear: Double = 0, zfar: Double = 1) {
        self.originX = originX; self.originY = originY; self.width = width; self.height = height; self.znear = znear; self.zfar = zfar
    }
}
public struct MTLScissorRect: Equatable {
    public init() { self.x = 0; self.y = 0; self.width = 0; self.height = 0 }
    public var x: Int; public var y: Int; public var width: Int; public var height: Int
    public init(x: Int, y: Int, width: Int, height: Int) { self.x = x; self.y = y; self.width = width; self.height = height }
}
public struct MTLClearColor: Equatable {
    public init() { self.red = 0; self.green = 0; self.blue = 0; self.alpha = 1 }
    public var red: Double, green: Double, blue: Double, alpha: Double
    public init(red: Double, green: Double, blue: Double, alpha: Double) {
        self.red = red; self.green = green; self.blue = blue; self.alpha = alpha
    }
    public static let clear = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)
}

// enum raw values match Apple's MTLPixelFormat.
public enum MTLPixelFormat: UInt {
    case invalid = 0
    case a8Unorm = 1
    case r8Unorm = 10
    case r16Float = 25
    case r32Float = 55
    case rgba8Unorm = 70
    case rgba8Unorm_srgb = 71
    case rgba8Snorm = 72
    case bgra8Unorm = 80
    case bgra8Unorm_srgb = 81
    case rgba16Float = 115
    case rgba32Float = 125
    case depth32Float = 252
    case stencil8 = 253
    case depth24Unorm_stencil8 = 255
    case depth32Float_stencil8 = 260
    public var bytesPerPixel: Int {
        switch self {
        case .r8Unorm, .a8Unorm, .stencil8: return 1
        case .r16Float: return 2
        case .r32Float, .depth32Float: return 4
        case .rgba8Unorm, .rgba8Unorm_srgb, .rgba8Snorm, .bgra8Unorm, .bgra8Unorm_srgb, .depth24Unorm_stencil8: return 4
        case .rgba16Float: return 8
        case .rgba32Float: return 16
        case .depth32Float_stencil8: return 8
        default: return 4
        }
    }
    public var isDepthFormat: Bool {
        return self == .depth32Float || self == .depth32Float_stencil8 || self == .depth24Unorm_stencil8
    }
    case a1bgr5Unorm = 41
    case abgr4Unorm = 42
    case astc_10x10_hdr = 234
    case astc_10x10_ldr = 216
    case astc_10x10_srgb = 198
    case astc_10x5_hdr = 231
    case astc_10x5_ldr = 213
    case astc_10x5_srgb = 195
    case astc_10x6_hdr = 232
    case astc_10x6_ldr = 214
    case astc_10x6_srgb = 196
    case astc_10x8_hdr = 233
    case astc_10x8_ldr = 215
    case astc_10x8_srgb = 197
    case astc_12x10_hdr = 235
    case astc_12x10_ldr = 217
    case astc_12x10_srgb = 199
    case astc_12x12_hdr = 236
    case astc_12x12_ldr = 218
    case astc_12x12_srgb = 200
    case astc_4x4_hdr = 222
    case astc_4x4_ldr = 204
    case astc_4x4_srgb = 186
    case astc_5x4_hdr = 223
    case astc_5x4_ldr = 205
    case astc_5x4_srgb = 187
    case astc_5x5_hdr = 224
    case astc_5x5_ldr = 206
    case astc_5x5_srgb = 188
    case astc_6x5_hdr = 225
    case astc_6x5_ldr = 207
    case astc_6x5_srgb = 189
    case astc_6x6_hdr = 226
    case astc_6x6_ldr = 208
    case astc_6x6_srgb = 190
    case astc_8x5_hdr = 228
    case astc_8x5_ldr = 210
    case astc_8x5_srgb = 192
    case astc_8x6_hdr = 229
    case astc_8x6_ldr = 211
    case astc_8x6_srgb = 193
    case astc_8x8_hdr = 230
    case astc_8x8_ldr = 212
    case astc_8x8_srgb = 194
    case b5g6r5Unorm = 40
    case bc1_rgba = 130
    case bc1_rgba_srgb = 131
    case bc2_rgba = 132
    case bc2_rgba_srgb = 133
    case bc3_rgba = 134
    case bc3_rgba_srgb = 135
    case bc4_rSnorm = 141
    case bc4_rUnorm = 140
    case bc5_rgSnorm = 143
    case bc5_rgUnorm = 142
    case bc6H_rgbFloat = 150
    case bc6H_rgbuFloat = 151
    case bc7_rgbaUnorm = 152
    case bc7_rgbaUnorm_srgb = 153
    case bgr10_xr = 554
    case bgr10_xr_srgb = 555
    case bgr10a2Unorm = 94
    case bgr5A1Unorm = 43
    case bgra10_xr = 552
    case bgra10_xr_srgb = 553
    case bgrg422 = 241
    case depth16Unorm = 250
    case eac_r11Snorm = 172
    case eac_r11Unorm = 170
    case eac_rg11Snorm = 176
    case eac_rg11Unorm = 174
    case eac_rgba8 = 178
    case eac_rgba8_srgb = 179
    case etc2_rgb8 = 180
    case etc2_rgb8_srgb = 181
    case etc2_rgb8a1 = 182
    case etc2_rgb8a1_srgb = 183
    case gbgr422 = 240
    case pvrtc_rgb_2bpp = 160
    case pvrtc_rgb_2bpp_srgb = 161
    case pvrtc_rgb_4bpp = 162
    case pvrtc_rgb_4bpp_srgb = 163
    case pvrtc_rgba_2bpp = 164
    case pvrtc_rgba_2bpp_srgb = 165
    case pvrtc_rgba_4bpp = 166
    case pvrtc_rgba_4bpp_srgb = 167
    case r16Sint = 24
    case r16Snorm = 22
    case r16Uint = 23
    case r16Unorm = 20
    case r32Sint = 54
    case r32Uint = 53
    case r8Sint = 14
    case r8Snorm = 12
    case r8Uint = 13
    case r8Unorm_srgb = 11
    case rg11b10Float = 92
    case rg16Float = 65
    case rg16Sint = 64
    case rg16Snorm = 62
    case rg16Uint = 63
    case rg16Unorm = 60
    case rg32Float = 105
    case rg32Sint = 104
    case rg32Uint = 103
    case rg8Sint = 34
    case rg8Snorm = 32
    case rg8Uint = 33
    case rg8Unorm = 30
    case rg8Unorm_srgb = 31
    case rgb10a2Uint = 91
    case rgb10a2Unorm = 90
    case rgb9e5Float = 93
    case rgba16Sint = 114
    case rgba16Snorm = 112
    case rgba16Uint = 113
    case rgba16Unorm = 110
    case rgba32Sint = 124
    case rgba32Uint = 123
    case rgba8Sint = 74
    case rgba8Uint = 73
    case x24_stencil8 = 262
    case x32_stencil8 = 261
}

public enum MTLTextureType: UInt {
    case type1D = 0, type1DArray = 1, type2D = 2, type2DArray = 3, type2DMultisample = 4
    case typeCube = 5, typeCubeArray = 6, type3D = 7, type2DMultisampleArray = 8, typeTextureBuffer = 9
}
public struct MTLTextureUsage: OptionSet {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public static let unknown = MTLTextureUsage(rawValue: 0)
    public static let shaderRead = MTLTextureUsage(rawValue: 1 << 0)
    public static let shaderWrite = MTLTextureUsage(rawValue: 1 << 1)
    public static let renderTarget = MTLTextureUsage(rawValue: 1 << 2)
    public static let pixelFormatView = MTLTextureUsage(rawValue: 1 << 4)
}
public enum MTLStorageMode: UInt { case shared = 0, managed = 1, memoryless = 2, `private` = 3 }

public enum MTLVertexFormat: UInt {
    case invalid = 0
    case float = 1, float2 = 2, float3 = 3, float4 = 4
    case half = 5, half2 = 6, half3 = 7, half4 = 8
    case uchar = 9, uchar2 = 10, uchar3 = 11, uchar4 = 12
    case int = 29, int2 = 30, int3 = 31, int4 = 32
    case uint = 33, uint2 = 34, uint3 = 35, uint4 = 36
    public var bytesPerVertex: Int {
        switch self {
        case .float, .int, .uint: return 4
        case .float2, .int2, .uint2: return 8
        case .float3, .int3, .uint3: return 12
        case .float4, .int4, .uint4: return 16
        case .half, .uchar, .half2, .uchar2: return 2
        case .uchar3: return 3
        case .half3, .half4, .uchar4: return 4
        default: return 0
        }
    }
    case char = 46
    case char2 = 47
    case char2Normalized = 48
    case char3 = 49
    case char3Normalized = 50
    case char4 = 51
    case char4Normalized = 52
    case charNormalized = 53
    case floatRG11B10 = 54
    case floatRGB9E5 = 55
    case int1010102Normalized = 40
    case short = 56
    case short2 = 16
    case short2Normalized = 22
    case short3 = 17
    case short3Normalized = 23
    case short4 = 18
    case short4Normalized = 24
    case shortNormalized = 57
    case uchar2Normalized = 58
    case uchar3Normalized = 59
    case uchar4Normalized = 60
    case uchar4Normalized_bgra = 42
    case ucharNormalized = 61
    case uint1010102Normalized = 41
    case ushort = 62
    case ushort2 = 13
    case ushort2Normalized = 19
    case ushort3 = 14
    case ushort3Normalized = 20
    case ushort4 = 15
    case ushort4Normalized = 21
    case ushortNormalized = 63
}
public enum MTLVertexStepFunction: UInt { case constant = 0, perVertex = 1, perInstance = 2 
    case perPatch = 3
    case perPatchControlPoint = 4
}
public struct MTLVertexBufferLayoutDescriptor: Equatable {
    public var stride: Int = 0
    public var stepFunction: MTLVertexStepFunction = .perVertex
    public var stepRate: Int = 1
    public init() {}
}
public struct MTLVertexAttributeDescriptor: Equatable {
    public var format: MTLVertexFormat = .invalid
    public var offset: Int = 0
    public var bufferIndex: Int = 0
    public init() {}
}
public final class MTLVertexAttributeDescriptorArray {
    var items: [MTLVertexAttributeDescriptor] = []
    public subscript(index: Int) -> MTLVertexAttributeDescriptor {
        get { while items.count <= index { items.append(MTLVertexAttributeDescriptor()) }; return items[index] }
        set { while items.count <= index { items.append(MTLVertexAttributeDescriptor()) }; items[index] = newValue }
    }
}
public final class MTLVertexBufferLayoutDescriptorArray {
    var items: [MTLVertexBufferLayoutDescriptor] = []
    public subscript(index: Int) -> MTLVertexBufferLayoutDescriptor {
        get { while items.count <= index { items.append(MTLVertexBufferLayoutDescriptor()) }; return items[index] }
        set { while items.count <= index { items.append(MTLVertexBufferLayoutDescriptor()) }; items[index] = newValue }
    }
}
public final class MTLVertexDescriptor {
    public let attributes = MTLVertexAttributeDescriptorArray()
    public let layouts = MTLVertexBufferLayoutDescriptorArray()
    public init() {}
    public class func fromAttributes() -> MTLVertexDescriptor { return MTLVertexDescriptor() }
}

public enum MTLPrimitiveType: UInt {
    case point = 0, line = 1, lineStrip = 2, triangle = 3, triangleStrip = 4
}
public enum MTLIndexType: UInt { case uint16 = 0, uint32 = 1 }
public enum MTLCullMode: UInt { case none = 0, front = 1, back = 2 }
public enum MTLWinding: UInt { case clockwise = 0, counterClockwise = 1 }
public enum MTLLoadAction: UInt { case dontCare = 0, load = 1, clear = 2 }
public enum MTLStoreAction: UInt { case dontCare = 0, store = 1, multisampleResolve = 2, storeAndMultisampleResolve = 3 
    case customSampleDepthStore = 5
    case unknown = 4
}
public enum MTLBlendFactor: UInt {
    case zero = 0, one = 1, sourceColor = 2, oneMinusSourceColor = 3, sourceAlpha = 4, oneMinusSourceAlpha = 5
    case destinationColor = 6, oneMinusDestinationColor = 7, destinationAlpha = 8, oneMinusDestinationAlpha = 9
    case sourceAlphaSaturated = 10, blendColor = 11, oneMinusBlendColor = 12, blendAlpha = 13, oneMinusBlendAlpha = 14
    case source1Color = 15, oneMinusSource1Color = 16
    case oneMinusSource1Alpha = 18
    case source1Alpha = 17
}
public enum MTLBlendOperation: UInt { case add = 0, subtract = 1, reverseSubtract = 2, min = 3, max = 4 }
public struct MTLColorWriteMask: OptionSet {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public static let red = MTLColorWriteMask(rawValue: 1 << 3)
    public static let green = MTLColorWriteMask(rawValue: 1 << 2)
    public static let blue = MTLColorWriteMask(rawValue: 1 << 1)
    public static let alpha = MTLColorWriteMask(rawValue: 1 << 0)
    public static let all = MTLColorWriteMask(rawValue: 0xF)
}
public enum MTLCompareFunction: UInt { case never = 0, less = 1, equal = 2, lessEqual = 3, greater = 4, notEqual = 5, greaterEqual = 6, always = 7 }
public struct MTLStencilDescriptor {
    public var stencilCompareFunction: MTLCompareFunction = .always
    public var stencilFailureOperation: UInt = 0
    public var depthFailureOperation: UInt = 0
    public var depthStencilPassOperation: UInt = 0
    public var readMask: UInt32 = 0xFF
    public var writeMask: UInt32 = 0xFF
    public init() {}
}
public final class MTLDepthStencilDescriptor {
    public var depthCompareFunction: MTLCompareFunction = .less
    public var isDepthWriteEnabled: Bool = false
    public let frontFaceStencil = MTLStencilDescriptor()
    public let backFaceStencil = MTLStencilDescriptor()
    public var label: String? = nil
    public init() {}
}

// ---- shader / library ----

public struct MTLFunctionConstant {
    public var name: String; public var type: UInt; public var index: Int; public var required: Bool
}
public enum MTLFunctionType: UInt { case vertex = 1, fragment = 2, kernel = 3, visible = 4, intersection = 5 
    case mesh = 7
    case object = 8
}

public struct _DWParamBinding: Equatable {
    public var kind: String      // buffer | texture | sampler | vertex_id | stage_in | position
    public var index: Int
    public init(kind: String, index: Int) { self.kind = kind; self.index = index }
}
public struct _DWStructField: Equatable {
    public var name: String
    public var type: String
    public init(name: String, type: String) { self.name = name; self.type = type }
}

public struct _DWShaderInfo {
    public var kind: String          // "vertex" | "fragment" | "kernel"
    public var name: String
    public var source: String
    public var returnComponents: [String] = []   // parsed "return float4(...)" constant
    public var usesVertexColor: Bool = false
    public var usesTexcoord: Bool = false
    public var usesTextureSample: Bool = false
    public var kernelCalls: [String] = []
    /// Parameter names of the shader function (e.g. "in", "u", "gid").
    public var params: [String] = []
    /// Struct names declared in the source (e.g. "VIn", "VOut", "U").
    public var structs: [String] = []
    /// True when the body contains a `[[stage_in]]`/vertex input struct.
    public var usesStageIn: Bool = false
    /// True when the body references a `constant ... [[buffer(n)]]` binding.
    public var usesConstantBuffer: Bool = false
    /// True when the body has an `if (...) { ... } else { ... }` branch.
    public var usesBranch: Bool = false
    /// Minimal SPIR-V module emitted for this shader function.
    public var spirv: [UInt32] = []
    /// Attribute names of the stage_in input struct (e.g. ["position", "texcoord"]).
    public var stageInAttrs: [String] = []
    /// Attribute names of the vertex output struct (e.g. ["position", "color", "texcoord"]).
    public var outAttrs: [String] = []
    /// Body of the vertex function (source text between braces) for the mini MSL evaluator.
    public var body: String = ""
    /// Body of the fragment function.
    public var fragBody: String = ""
    /// Sampler/texture binding indices referenced by the fragment.
    public var textureIndex: Int = 0
    public var samplerIndex: Int = 0
    /// True when the fragment samples with an explicit `t.sample(s, uv)` where uv comes
    /// from an interpolated `[[stage_in]]` member.
    public var samplesWithStageInUV: Bool = false
    /// struct member names in declaration order (for struct attribute mapping).
    public var structMembers: [String: [String]] = [:]
    /// Stage_in struct type name (e.g. "VIn" / "VOut").
    public var stageInStruct: String = ""
    /// Vertex output struct type name (when a vertex function returns a struct).
    public var outStruct: String = ""
    /// True when the vertex function returns a struct (VOut).
    public var returnsStruct: Bool = false
    /// Parameter name → binding (buffer/texture/sampler index, vertex_id, ...).
    public var paramBindings: [String: _DWParamBinding] = [:]
    /// Parameter name → declared type (without attributes/reference markers).
    public var paramTypes: [String: String] = [:]
    /// Struct name → ordered fields (name + type).
    public var structFields: [String: [_DWStructField]] = [:]
    /// Struct name → name of the field carrying the [[position]] attribute.
    public var structPositionField: [String: String] = [:]
}

/// Emit a SPIR-V 1.0 module for a Metal shader function. The module is
/// structurally complete for the supported MSL subset:
///  - vertex:   OpEntryPoint Vertex, void body (interface consumed from buffers)
///  - fragment: OpEntryPoint Fragment + OriginUpperLeft, an Output vec4
///              variable at Location 0 and a constant-colour OpStore when the
///              MSL body returns `float4(r, g, b, a)` (or a stage_in colour)
///  - kernel:   OpEntryPoint GLCompute + LocalSize 1 1 1, void body
/// A real Vulkan backend can feed these modules straight to vkCreateShaderModule.
public func _dwEmitSPIRV(stage: String, name: String, returnComponents: [String] = []) -> [UInt32] {
    var m: [UInt32] = []
    let words = { (op: UInt32, wc: Int) -> UInt32 in return (UInt32(wc) << 16) | op }
    func appendString(_ str: String) {
        // NUL-terminated UTF-8 padded to a 4-byte word boundary.
        let bytes = Array(str.utf8)
        let total = bytes.count + 1
        var i = 0
        while i < total {
            var w: UInt32 = 0
            var k = 0
            while k < 4 && i + k < bytes.count { w |= UInt32(bytes[i + k]) << UInt32(8 * k); k += 1 }
            m.append(w)
            i += 4
        }
    }
    // Header
    m.append(0x07230203); m.append(0x00010000); m.append(0x00080001)
    m.append(0) // bound placeholder
    m.append(0) // schema
    // Capability Shader (17)
    m.append(words(17, 2)); m.append(1)
    // MemoryModel Logical GLSL450 (14)
    m.append(words(14, 3)); m.append(0); m.append(1)

    let model: UInt32 = stage == "vertex" ? 0 : (stage == "fragment" ? 4 : 5)
    let hasConstColor = stage == "fragment" && returnComponents.count == 4
    let outVarId: UInt32 = 4
    // OpEntryPoint (15)
    let nameWords = (name.utf8.count + 4) / 4
    m.append(words(15, 3 + nameWords + (stage == "fragment" ? 1 : 0)))
    m.append(model); m.append(5)
    appendString(name)
    if stage == "fragment" { m.append(outVarId) }
    // OpExecutionMode (16)
    if stage == "fragment" {
        m.append(words(16, 3)); m.append(5); m.append(7) // OriginUpperLeft
    } else if stage == "kernel" {
        m.append(words(16, 6)); m.append(5); m.append(17); m.append(1); m.append(1); m.append(1) // LocalSize
    }
    // Annotations must precede types/constants/globals (SPIR-V logical layout).
    if stage == "fragment" {
        m.append(words(71, 4)); m.append(outVarId); m.append(30); m.append(0) // Location 0
    }
    // Types
    m.append(words(19, 2)); m.append(2) // %void = OpTypeVoid
    if stage == "fragment" {
        m.append(words(22, 3)); m.append(3); m.append(32) // %float = OpTypeFloat 32
        m.append(words(23, 4)); m.append(6); m.append(3); m.append(4) // %v4float
        m.append(words(32, 4)); m.append(7); m.append(3); m.append(6) // %ptr_Output_v4float
        if hasConstColor {
            var cids: [UInt32] = []
            var nextId: UInt32 = 8
            for comp in returnComponents {
                let v = Float(comp) ?? 0
                let bits = v.bitPattern
                m.append(words(43, 4)); m.append(3); m.append(nextId); m.append(bits)
                cids.append(nextId); nextId += 1
            }
            m.append(words(44, 7)); m.append(6); m.append(nextId); m.append(contentsOf: cids) // const vec4
        }
    }
    m.append(words(33, 3)); m.append(13); m.append(2) // %fn = OpTypeFunction %void
    if stage == "fragment" {
        // OpVariable Output
        m.append(words(59, 4)); m.append(7); m.append(outVarId); m.append(3)
    }
    // OpFunction (54)
    m.append(words(54, 5)); m.append(2); m.append(5); m.append(0); m.append(13)
    m.append(words(248, 2)); m.append(14) // OpLabel
    if hasConstColor {
        let constVecId: UInt32 = 8 + 4
        m.append(words(62, 3)); m.append(outVarId); m.append(constVecId) // OpStore
    }
    m.append(words(253, 1)) // OpReturn
    m.append(words(56, 1)) // OpFunctionEnd
    // Bound = highest id + 1 (ids 1..14 are allocated above).
    m[3] = 15
    return m
}

public final class MTLFunction: NSObject {
    public let name: String
    public let functionType: MTLFunctionType
    public let shaderInfo: _DWShaderInfo
    public let spirv: [UInt32]
    public init(name: String, type: MTLFunctionType, info: _DWShaderInfo) {
        self.name = name; self.functionType = type; self.shaderInfo = info
        let stage = info.kind
        self.spirv = _dwEmitSPIRV(stage: stage, name: name, returnComponents: info.returnComponents)
        super.init()
    }
    public var label: String? = nil
    public var spirvWordCount: Int { return spirv.count }
    /// Decoded opcode list of the emitted module (useful for validation/tests).
    public var spirvOpcodes: [String] {
        var out: [String] = []
        var i = 5
        while i < spirv.count {
            let wc = Int(spirv[i] >> 16)
            let op = spirv[i] & 0xffff
            switch op {
            case 17: out.append("Capability")
            case 14: out.append("MemoryModel")
            case 15: out.append("EntryPoint")
            case 16: out.append("ExecutionMode")
            case 19: out.append("TypeVoid")
            case 22: out.append("TypeFloat")
            case 23: out.append("TypeVector")
            case 32: out.append("TypePointer")
            case 33: out.append("TypeFunction")
            case 43: out.append("Constant")
            case 44: out.append("ConstantComposite")
            case 59: out.append("Variable")
            case 62: out.append("Store")
            case 71: out.append("Decorate")
            case 54: out.append("Function")
            case 248: out.append("Label")
            case 253: out.append("Return")
            case 56: out.append("FunctionEnd")
            default: out.append("Op\(op)")
            }
            if wc <= 0 { break }
            i += wc
        }
        return out
    }
    public var spirvMagic: UInt32 { return spirv.first ?? 0 }
}

public final class MTLLibrary: NSObject {
    public let source: String
    public let functions: [String: _DWShaderInfo]
    public init(source: String) {
        self.source = source
        self.functions = _DWParseMSL(source)
        super.init()
    }
    public var functionNames: [String] { return Array(functions.keys).sorted() }
    public func makeFunction(name: String) -> MTLFunction? {
        guard let info = functions[name] else { return nil }
        let t: MTLFunctionType = info.kind == "vertex" ? .vertex : (info.kind == "kernel" ? .kernel : .fragment)
        return MTLFunction(name: name, type: t, info: info)
    }
}

/// Parse a parameter declaration like `constant U& u [[buffer(0)]]` into
/// its binding and base type name.
func _dwParseParamAttrs(_ raw: String) -> (_DWParamBinding?, String) {
    var binding: _DWParamBinding? = nil
    if raw.contains("[[stage_in]]") { binding = _DWParamBinding(kind: "stage_in", index: 0) }
    else if raw.contains("[[vertex_id]]") { binding = _DWParamBinding(kind: "vertex_id", index: 0) }
    else if raw.contains("[[instance_id]]") { binding = _DWParamBinding(kind: "instance_id", index: 0) }
    else if raw.contains("[[position]]") { binding = _DWParamBinding(kind: "position", index: 0) }
    else if let r = raw.range(of: "[[buffer(") {
        let digits = raw[r.upperBound...].prefix(while: { $0.isNumber })
        binding = _DWParamBinding(kind: "buffer", index: Int(digits) ?? 0)
    } else if let r = raw.range(of: "[[texture(") {
        let digits = raw[r.upperBound...].prefix(while: { $0.isNumber })
        binding = _DWParamBinding(kind: "texture", index: Int(digits) ?? 0)
    } else if let r = raw.range(of: "[[sampler(") {
        let digits = raw[r.upperBound...].prefix(while: { $0.isNumber })
        binding = _DWParamBinding(kind: "sampler", index: Int(digits) ?? 0)
    }
    // Strip attributes and take the first token (skipping qualifiers).
    var stripped = ""
    var attr = 0
    for ch in raw {
        if ch == "[" { attr += 1 }
        else if ch == "]" { if attr > 0 { attr -= 1 } }
        else if attr == 0 { stripped.append(ch) }
    }
    let toks = stripped.split(whereSeparator: { $0 == " " || $0 == "\n" || $0 == "\t" || $0 == "\r" }).map(String.init)
    var ty = ""
    for t in toks {
        if t == "constant" || t == "device" || t == "const" || t == "thread" { continue }
        var tt = t
        while tt.hasSuffix("&") || tt.hasSuffix("*") { tt.removeLast() }
        ty = tt
        break
    }
    return (binding, ty)
}

/// A very small MSL subset parser: finds `vertex|fragment|kernel float4 name(...) { ... }`
/// bodies, recognized `return float4(r, g, b, a);` constants, references to
/// `color` / `[[stage_in]]` varyings, and `kernel void name(...)` bodies.
public func _DWParseMSL(_ src: String) -> [String: _DWShaderInfo] {
    var out: [String: _DWShaderInfo] = [:]
    let chars = Array(src)
    var i = 0
    func isIdentChar(_ c: Character) -> Bool { return c.isLetter || c.isNumber || c == "_" }
    func skipWS(_ i: inout Int) { while i < chars.count && (chars[i] == " " || chars[i] == "\n" || chars[i] == "\t" || chars[i] == "\r") { i += 1 } }
    func readIdent(_ i: inout Int) -> String {
        skipWS(&i)
        var s = ""
        while i < chars.count && isIdentChar(chars[i]) { s.append(chars[i]); i += 1 }
        return s
    }
    // Struct declarations in the source (`struct Name { ... };`).
    var structNames: [String] = []
    var structMembers: [String: [String]] = [:]
    var structFieldsMap: [String: [_DWStructField]] = [:]
    var structPositionField: [String: String] = [:]
    do {
        var si = 0
        while si < chars.count {
            let save = si
            let w = readIdent(&si)
            if w.isEmpty { if si == save { si += 1 }; continue }
            if w == "struct" {
                let nm = readIdent(&si)
                if !nm.isEmpty {
                    structNames.append(nm)
                    // Parse the member list between { and }.
                    var j = si
                    while j < chars.count && chars[j] != "{" { j += 1 }
                    if j < chars.count {
                        j += 1
                        var depth = 1
                        var body = ""
                        while j < chars.count && depth > 0 {
                            if chars[j] == "{" { depth += 1 }
                            if chars[j] == "}" { depth -= 1; if depth == 0 { j += 1; break } }
                            body.append(chars[j]); j += 1
                        }
                        var members: [String] = []
                        var fields: [_DWStructField] = []
                        for decl in body.split(separator: ";") {
                            let rawDecl = String(decl)
                            // strip [[...]] attributes
                            var d = ""
                            var attr = 0
                            for ch in decl {
                                if ch == "[" { attr += 1 }
                                else if ch == "]" { if attr > 0 { attr -= 1 } }
                                else if attr == 0 { d.append(ch) }
                            }
                            let toks = d.split(whereSeparator: { $0 == " " || $0 == "\n" || $0 == "\t" || $0 == "\r" || $0 == "," }).map(String.init)
                            if let last = toks.last, !last.isEmpty {
                                members.append(last)
                                let ty = toks.count >= 2 ? toks[toks.count - 2] : "float"
                                fields.append(_DWStructField(name: last, type: ty))
                                if rawDecl.contains("[[position]]") { structPositionField[nm] = last }
                            }
                        }
                        structMembers[nm] = members
                        structFieldsMap[nm] = fields
                    }
                }
            }
        }
    }
    while i < chars.count {
        let before = i
        let id = readIdent(&i)
        if id.isEmpty {
            // Non-identifier character (e.g. '{' of a struct/constant
            // declaration): advance so the scanner always makes progress.
            if i == before { i += 1 }
            continue
        }
        if id == "vertex" || id == "fragment" || id == "kernel" {
            let kind = id
            let ret = readIdent(&i)
            if ret == "void" && kind != "kernel" { continue }
            let name = readIdent(&i)
            if name.isEmpty { continue }
            skipWS(&i)
            // skip to opening brace
            while i < chars.count && chars[i] != "{" { i += 1 }
            guard i < chars.count else { break }
            let bracePos = i
            i += 1
            var depth = 1
            var body = ""
            while i < chars.count && depth > 0 {
                if chars[i] == "{" { depth += 1 }
                if chars[i] == "}" { depth -= 1; if depth == 0 { i += 1; break } }
                body.append(chars[i]); i += 1
            }
            var info = _DWShaderInfo(kind: kind, name: name, source: body)
            info.structs = structNames
            info.structMembers = structMembers
            info.structFields = structFieldsMap
            info.structPositionField = structPositionField
            info.body = body
            if kind == "fragment" { info.fragBody = body }
            if ret != "float4" && ret != "float" && ret != "void" && ret != "half4" {
                info.returnsStruct = (kind == "vertex")
                info.outStruct = ret
                if let members = structMembers[ret] { info.outAttrs = members }
            }
            // Parameter list text between the '(' after the name and its matching ')'.
            // (Re-scan the source slice preceding the body.)
            let headStart = chars[..<i].lastIndex(where: { $0 == ")" })
            _ = headStart
            if let sigEnd = Optional(bracePos) {
                // walk back from the '{' to find the matching '(' of the parameter list
                var depthP = 0
                var p0 = sigEnd
                var j = sigEnd
                var foundOpen = false
                while j > 0 {
                    j -= 1
                    if chars[j] == ")" { depthP += 1 }
                    else if chars[j] == "(" {
                        depthP -= 1
                        if depthP == 0 { p0 = j; foundOpen = true; break }
                    }
                }
                if foundOpen {
                    var k = p0 + 1
                    var d = 0
                    var cur = ""
                    func paramName(_ raw: String) -> String {
                        // Strip `[[...]]` attributes, then take the last identifier.
                        var out = ""
                        var inAttr = 0
                        var j = 0
                        let cs = Array(raw)
                        while j < cs.count {
                            if cs[j] == "[" { inAttr += 1 }
                            else if cs[j] == "]" { if inAttr > 0 { inAttr -= 1 } }
                            else if inAttr == 0 { out.append(cs[j]) }
                            j += 1
                        }
                        let toks = out.split(whereSeparator: { $0 == " " || $0 == "\n" || $0 == "\t" }).map(String.init)
                        for t in toks.reversed() {
                            var tt = t
                            while let f = tt.first, !f.isLetter && f != "_" { tt.removeFirst() }
                            if !tt.isEmpty { return tt }
                        }
                        return ""
                    }
                    while k < sigEnd {
                        let c = chars[k]
                        if c == "(" || c == "<" || c == "[" { d += 1 }
                        if c == ")" || c == ">" || c == "]" { d -= 1 }
                        if c == "," && d == 0 {
                            let nm = paramName(cur)
                            if !nm.isEmpty {
                                info.params.append(nm)
                                let (b, ty) = _dwParseParamAttrs(cur)
                                if let b = b { info.paramBindings[nm] = b }
                                info.paramTypes[nm] = ty
                            }
                            if cur.contains("[[stage_in]]") {
                                let stripped = cur.split(separator: "[").first.map(String.init) ?? ""
                                let toks = stripped.split(whereSeparator: { $0 == " " || $0 == "\n" || $0 == "\t" }).map(String.init)
                                if let ty = toks.first, structMembers[ty] != nil { info.stageInStruct = ty; info.stageInAttrs = structMembers[ty] ?? [] }
                            }
                            cur = ""
                        } else if d >= 0 {
                            cur.append(c)
                        }
                        k += 1
                    }
                    let nm = paramName(cur)
                    if !nm.isEmpty {
                        info.params.append(nm)
                        let (b, ty) = _dwParseParamAttrs(cur)
                        if let b = b { info.paramBindings[nm] = b }
                        info.paramTypes[nm] = ty
                    }
                    if cur.contains("[[stage_in]]") {
                        let stripped = cur.split(separator: "[").first.map(String.init) ?? ""
                        let toks = stripped.split(whereSeparator: { $0 == " " || $0 == "\n" || $0 == "\t" }).map(String.init)
                        if let ty = toks.first, structMembers[ty] != nil { info.stageInStruct = ty; info.stageInAttrs = structMembers[ty] ?? [] }
                    }
                }
                let sigText = String(chars[p0..<bracePos])
                if sigText.contains("[[stage_in]]") { info.usesStageIn = true }
                if sigText.contains("[[buffer(") { info.usesConstantBuffer = true }
                if sigText.contains("[[texture(") { info.usesTextureSample = info.usesTextureSample || sigText.contains("sample(") }
            }
            if body.contains("[[stage_in]]") { info.usesStageIn = true }
            if body.contains("[[buffer(") { info.usesConstantBuffer = true }
            if body.contains("if (") || body.contains("if(") { info.usesBranch = true }
            // parse return float4(...)
            if let r = body.range(of: "return") {
                let tail = String(body[r.upperBound...])
                if let f = tail.range(of: "float4") {
                    let after = String(tail[f.upperBound...])
                    if let lp = after.firstIndex(of: "("), let rp = after.firstIndex(of: ")") {
                        let args = String(after[after.index(after: lp)..<rp])
                        info.returnComponents = args.split(separator: ",").map { $0.split(separator: " ").joined() }
                    }
                }
                if tail.contains("color") { info.usesVertexColor = true }
                if tail.contains("tex") || tail.contains("uv") { info.usesTexcoord = true }
                if body.contains("sample(") { info.usesTextureSample = true }
            }
            if kind == "kernel" {
                // collect called function names `name(`
                var j = 0, b = Array(body)
                while j < b.count {
                    if b[j].isLetter || b[j] == "_" {
                        var k = j
                        var nm = ""
                        while k < b.count && (b[k].isLetter || b[k].isNumber || b[k] == "_") { nm.append(b[k]); k += 1 }
                        if k < b.count && b[k] == "(" { info.kernelCalls.append(nm) }
                        j = k
                    } else { j += 1 }
                }
            }
            out[name] = info
            continue
        }
    }
    return out
}

// ---- buffers / textures / samplers / states ----

public final class MTLBuffer: NSObject {
    public let length: Int
    public let options: MTLResourceOptions
    private var storage: UnsafeMutableRawPointer
    public let label: String

    public init(length: Int, options: MTLResourceOptions, label: String = "") {
        self.length = length
        self.options = options
        self.label = label
        self.storage = UnsafeMutableRawPointer.allocate(byteCount: max(1, length), alignment: 16)
        self.storage.initializeMemory(as: UInt8.self, repeating: 0, count: max(1, length))
        super.init()
    }
    deinit { storage.deallocate() }
    public func contents() -> UnsafeMutableRawPointer { return storage }
    public func didModifyRange(_ r: Range<Int>) {}
    public func didModifyRange(_ r: NSRange) {}
    public func bytes() -> [UInt8] { return Array(UnsafeBufferPointer(start: storage.assumingMemoryBound(to: UInt8.self), count: length)) }
    public func setBytes(_ bytes: [UInt8], at offset: Int = 0) {
        let n = min(bytes.count, length - offset)
        if n <= 0 { return }
        bytes.withUnsafeBytes { raw in
            if let base = raw.baseAddress { storage.advanced(by: offset).copyMemory(from: base, byteCount: n) }
        }
    }
    public func readFloats(count: Int, at offset: Int = 0) -> [Float] {
        let n = min(count, (length - offset) / 4)
        var out = [Float](repeating: 0, count: n)
        if n > 0 {
            out.withUnsafeMutableBytes { raw in
                if let base = raw.baseAddress { base.copyMemory(from: storage.advanced(by: offset), byteCount: n * 4) }
            }
        }
        return out
    }
}

public final class MTLTextureDescriptor: NSObject {
    public var pixelFormat: MTLPixelFormat = .rgba8Unorm
    public var width: Int = 0
    public var height: Int = 0
    public var depth: Int = 1
    public var mipmapLevelCount: Int = 1
    public var arrayLength: Int = 1
    public var sampleCount: Int = 1
    public var textureType: MTLTextureType = .type2D
    public var usage: MTLTextureUsage = [.shaderRead]
    public var storageMode: MTLStorageMode = .shared
    public override init() { super.init() }
    public class func texture2DDescriptor(pixelFormat: MTLPixelFormat, width: Int, height: Int, mipmapped: Bool) -> MTLTextureDescriptor {
        let d = MTLTextureDescriptor()
        d.pixelFormat = pixelFormat; d.width = width; d.height = height; d.mipmapLevelCount = mipmapped ? 2 : 1
        return d
    }
}

public final class MTLTexture: NSObject {
    public let width: Int
    public let height: Int
    public let pixelFormat: MTLPixelFormat
    public let textureType: MTLTextureType
    public let usage: MTLTextureUsage
    public var label: String
    public var storage: [UInt8]
    /// Depth values (for depth formats), one Float per pixel.
    public var depth: [Float] = []
    public init(width: Int, height: Int, pixelFormat: MTLPixelFormat, usage: MTLTextureUsage = [.shaderRead], label: String = "") {
        self.width = width; self.height = height; self.pixelFormat = pixelFormat
        self.textureType = .type2D; self.usage = usage; self.label = label
        self.storage = [UInt8](repeating: 0, count: max(1, width * height * pixelFormat.bytesPerPixel))
        if pixelFormat.isDepthFormat {
            self.depth = [Float](repeating: 1.0, count: max(1, width * height))
        }
        super.init()
    }
    /// Address-mode-aware normalized coordinate → texel index.
    private func _addr(_ i: Int, _ n: Int, _ mode: MTLSamplerAddressMode) -> Int {
        if n <= 0 { return 0 }
        switch mode {
        case .repeatMode, .repeat:
            let m = i % n; return m < 0 ? m + n : m
        case .mirrorRepeat:
            let p = 2 * n
            var m = i % p; if m < 0 { m += p }
            return m < n ? m : p - 1 - m
        case .clampToZero:
            return (i < 0 || i >= n) ? -1 : i
        default:
            return max(0, min(n - 1, i))
        }
    }
    /// Raw RGBA texel (no address mode).
    private func _texel(_ x: Int, _ y: Int) -> (Float, Float, Float, Float) {
        let bpp = pixelFormat.bytesPerPixel
        if x < 0 || y < 0 || x >= width || y >= height { return (0, 0, 0, 0) }
        let i = (y * width + x) * bpp
        if bpp >= 4 { return (Float(storage[i]) / 255, Float(storage[i+1]) / 255, Float(storage[i+2]) / 255, Float(storage[i+3]) / 255) }
        if bpp == 2 { return (Float(storage[i]) / 255, Float(storage[i]) / 255, Float(storage[i]) / 255, 1) }
        return (0, 0, 0, 1)
    }
    /// Sample with a sampler's filter + address mode (s/t).
    public func sample(u: Float, v: Float, sampler: MTLSamplerDescriptor?) -> (Float, Float, Float, Float) {
        if pixelFormat.isDepthFormat { return (0, 0, 0, 0) }
        let sm = sampler?.sAddressMode ?? .clampToEdge
        let tm = sampler?.tAddressMode ?? .clampToEdge
        let linear = sampler?.minFilter == .linear || sampler?.magFilter == .linear
        let fx = u * Float(width)
        let fy = v * Float(height)
        func tx(_ x: Int, _ y: Int) -> (Float, Float, Float, Float) {
            let xx = _addr(x, width, sm), yy = _addr(y, height, tm)
            if xx < 0 || yy < 0 { return (0, 0, 0, 0) }
            return _texel(xx, yy)
        }
        if !linear {
            let ix = Int(fx < 0 ? fx - 1 : fx), iy = Int(fy < 0 ? fy - 1 : fy)
            return tx(ix, iy)
        }
        let x0 = Int(_dwFloor(Double(fx))), y0 = Int(_dwFloor(Double(fy)))
        let ax = fx - Float(x0), ay = fy - Float(y0)
        let a = tx(x0, y0), b = tx(x0 + 1, y0), c = tx(x0, y0 + 1), d = tx(x0 + 1, y0 + 1)
        func lerp(_ p: Float, _ q: Float, _ t: Float) -> Float { return p + (q - p) * t }
        let top = (lerp(a.0, b.0, ax), lerp(a.1, b.1, ax), lerp(a.2, b.2, ax), lerp(a.3, b.3, ax))
        let bot = (lerp(c.0, d.0, ax), lerp(c.1, d.1, ax), lerp(c.2, d.2, ax), lerp(c.3, d.3, ax))
        return (lerp(top.0, bot.0, ay), lerp(top.1, bot.1, ay), lerp(top.2, bot.2, ay), lerp(top.3, bot.3, ay))
    }
    /// Nearest/linear sample at normalized (u, v) with top-left origin.
    public func sample(u: Float, v: Float, linear: Bool = false) -> (Float, Float, Float, Float) {
        if pixelFormat.isDepthFormat { return (0, 0, 0, 0) }
        let fx = max(0, min(Float(width) - 0.0001, u * Float(width)))
        let fy = max(0, min(Float(height) - 0.0001, v * Float(height)))
        let bpp = pixelFormat.bytesPerPixel
        func texel(_ x: Int, _ y: Int) -> (Float, Float, Float, Float) {
            let xx = max(0, min(width - 1, x)), yy = max(0, min(height - 1, y))
            let i = (yy * width + xx) * bpp
            if bpp >= 4 { return (Float(storage[i]) / 255, Float(storage[i+1]) / 255, Float(storage[i+2]) / 255, Float(storage[i+3]) / 255) }
            if bpp == 2 { return (Float(storage[i]) / 255, Float(storage[i]) / 255, Float(storage[i]) / 255, 1) }
            return (0, 0, 0, 1)
        }
        if !linear { return texel(Int(fx), Int(fy)) }
        let x0 = Int(fx), y0 = Int(fy)
        let tx = fx - Float(x0), ty = fy - Float(y0)
        let a = texel(x0, y0), b = texel(x0 + 1, y0), c = texel(x0, y0 + 1), d = texel(x0 + 1, y0 + 1)
        func lerp(_ p: Float, _ q: Float, _ t: Float) -> Float { return p + (q - p) * t }
        let top = (lerp(a.0, b.0, tx), lerp(a.1, b.1, tx), lerp(a.2, b.2, tx), lerp(a.3, b.3, tx))
        let bot = (lerp(c.0, d.0, tx), lerp(c.1, d.1, tx), lerp(c.2, d.2, tx), lerp(c.3, d.3, tx))
        return (lerp(top.0, bot.0, ty), lerp(top.1, bot.1, ty), lerp(top.2, bot.2, ty), lerp(top.3, bot.3, ty))
    }
    public func replace(region: MTLRegion, mipmapLevel: Int, withBytes bytes: UnsafeRawPointer, bytesPerRow: Int) {
        guard mipmapLevel == 0 else { return }
        let bpp = pixelFormat.bytesPerPixel
        let src = bytes.assumingMemoryBound(to: UInt8.self)
        for row in 0..<region.size.height {
            let dstY = region.origin.y + row
            if dstY < 0 || dstY >= height { continue }
            for col in 0..<region.size.width {
                let dstX = region.origin.x + col
                if dstX < 0 || dstX >= width { continue }
                let si = row * bytesPerRow + col * bpp
                let di = (dstY * width + dstX) * bpp
                for k in 0..<bpp { storage[di + k] = src[si + k] }
            }
        }
    }
    public func replace(region: MTLRegion, mipmapLevel: Int, withBytes bytes: UnsafeRawPointer) {
        replace(region: region, mipmapLevel: mipmapLevel, withBytes: bytes, bytesPerRow: region.size.width * pixelFormat.bytesPerPixel)
    }
    public func getBytes(_ bytes: UnsafeMutableRawPointer, bytesPerRow: Int, from region: MTLRegion, mipmapLevel: Int) {
        guard mipmapLevel == 0 else { return }
        let bpp = pixelFormat.bytesPerPixel
        let dst = bytes.assumingMemoryBound(to: UInt8.self)
        for row in 0..<region.size.height {
            for col in 0..<region.size.width {
                let sx = region.origin.x + col, sy = region.origin.y + row
                if sx < 0 || sx >= width || sy < 0 || sy >= height { continue }
                let si = (sy * width + sx) * bpp
                let di = row * bytesPerRow + col * bpp
                for k in 0..<bpp { dst[di + k] = storage[si + k] }
            }
        }
    }
    public func getPixel(x: Int, y: Int) -> (r: UInt8, g: UInt8, b: UInt8, a: UInt8) {
        let bpp = pixelFormat.bytesPerPixel
        let i = (y * width + x) * bpp
        if storage.count >= i + 4 { return (storage[i], storage[i + 1], storage[i + 2], storage[i + 3]) }
        return (0, 0, 0, 0)
    }
    public func setPixel(x: Int, y: Int, r: UInt8, g: UInt8, b: UInt8, a: UInt8) {
        let bpp = pixelFormat.bytesPerPixel
        let i = (y * width + x) * bpp
        if storage.count >= i + 4 { storage[i] = r; storage[i + 1] = g; storage[i + 2] = b; storage[i + 3] = a }
    }
}

public enum MTLSamplerMinMagFilter: UInt { case nearest = 0, linear = 1 }
public enum MTLSamplerMipFilter: UInt { case notMipmapped = 0, nearest = 1, linear = 2 }
public enum MTLSamplerAddressMode: UInt { case clampToEdge = 0, mirrorClampToEdge = 1, repeatMode = 2, mirrorRepeat = 3, clampToZero = 4 
    case clampToBorderColor = 5
    case `repeat` = 6
}
public final class MTLSamplerDescriptor: NSObject {
    public var minFilter: MTLSamplerMinMagFilter = .nearest
    public var magFilter: MTLSamplerMinMagFilter = .nearest
    public var mipFilter: MTLSamplerMipFilter = .notMipmapped
    public var sAddressMode: MTLSamplerAddressMode = .clampToEdge
    public var tAddressMode: MTLSamplerAddressMode = .clampToEdge
    public var maxAnisotropy: Int = 1
    public var lodMinClamp: Float = 0
    public var lodMaxClamp: Float = 0
    public override init() { super.init() }
}
public final class MTLSamplerState: NSObject {
    public let descriptor: MTLSamplerDescriptor
    public init(descriptor: MTLSamplerDescriptor) { self.descriptor = descriptor; super.init() }
}

public final class MTLDepthStencilState: NSObject {
    public let descriptor: MTLDepthStencilDescriptor
    public init(descriptor: MTLDepthStencilDescriptor) { self.descriptor = descriptor; super.init() }
}

public final class MTLRenderPipelineColorAttachmentDescriptor: NSObject {
    public var pixelFormat: MTLPixelFormat = .invalid
    public var isBlendingEnabled: Bool = false
    public var sourceRGBBlendFactor: MTLBlendFactor = .one
    public var destinationRGBBlendFactor: MTLBlendFactor = .zero
    public var rgbBlendOperation: MTLBlendOperation = .add
    public var sourceAlphaBlendFactor: MTLBlendFactor = .one
    public var destinationAlphaBlendFactor: MTLBlendFactor = .zero
    public var alphaBlendOperation: MTLBlendOperation = .add
    public var writeMask: MTLColorWriteMask = .all
    public override init() { super.init() }
}
public final class MTLRenderPipelineColorAttachmentDescriptorArray {
    var items: [MTLRenderPipelineColorAttachmentDescriptor] = []
    public subscript(index: Int) -> MTLRenderPipelineColorAttachmentDescriptor {
        get { while items.count <= index { items.append(MTLRenderPipelineColorAttachmentDescriptor()) }; return items[index] }
    }
}
public final class MTLRenderPipelineDescriptor: NSObject {
    public var label: String? = nil
    public var vertexFunction: MTLFunction? = nil
    public var fragmentFunction: MTLFunction? = nil
    public var vertexDescriptor: MTLVertexDescriptor? = nil
    public var colorAttachments = MTLRenderPipelineColorAttachmentDescriptorArray()
    public var depthAttachmentPixelFormat: MTLPixelFormat = .invalid
    public var stencilAttachmentPixelFormat: MTLPixelFormat = .invalid
    public var sampleCount: Int = 1
    public var isAlphaToCoverageEnabled: Bool = false
    /// P2.3: when true, draws with this pipeline execute through the real
    /// GLES3 backend (EGL surfaceless + Mesa llvmpipe) instead of the software
    /// rasterizer.  Default false (software rendering).
    public var useGLBackend: Bool = false
    public override init() { super.init() }
}
public final class MTLRenderPipelineState: NSObject {
    public let descriptor: MTLRenderPipelineDescriptor
    public let label: String
    public var spirvModules: [(String, Int)] = []
    public init(descriptor: MTLRenderPipelineDescriptor, label: String) {
        self.descriptor = descriptor; self.label = label; super.init()
    }
    public var spirvSummary: String {
        return spirvModules.map { "\($0.0)=\($0.1)" }.joined(separator: ",")
    }
}

public final class MTLComputePipelineDescriptor: NSObject {
    public var label: String? = nil
    public var computeFunction: MTLFunction? = nil
    /// P2.3: dispatch this compute pipeline on the real GLES3/GLES3.1 backend
    /// (Mesa llvmpipe, SSBO based) instead of the software kernel emulation.
    public var useGLBackend: Bool = false
    public override init() { super.init() }
}
public final class MTLComputePipelineState: NSObject {
    public let descriptor: MTLComputePipelineDescriptor
    public var spirvModule: String = ""
    public var spirvWordCount: Int = 0
    public init(descriptor: MTLComputePipelineDescriptor) { self.descriptor = descriptor; super.init() }
    public var maxTotalThreadsPerThreadgroup: Int { return 512 }
}

public final class MTLCompileOptions: NSObject {
    public var fastMathEnabled: Bool = true
    public var languageVersion: String = "2.0"
    public override init() { super.init() }
}

// ---- pass descriptors ----

public enum MTLRenderPassDescriptorAccess {
    case load, clear, dontCare
}
public class MTLRenderPassAttachmentDescriptor: NSObject {
    public var texture: MTLTexture? = nil
    public var level: Int = 0
    public var slice: Int = 0
    public var depthPlane: Int = 0
    public var loadAction: MTLLoadAction = .dontCare
    public var storeAction: MTLStoreAction = .store
    public var resolveTexture: MTLTexture? = nil
    public override init() { super.init() }
}
public final class MTLRenderPassColorAttachmentDescriptor: MTLRenderPassAttachmentDescriptor {
    public var clearColor: MTLClearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)
    public override init() { super.init() }
}
public final class MTLRenderPassColorAttachmentDescriptorArray {
    var items: [MTLRenderPassColorAttachmentDescriptor] = []
    public subscript(index: Int) -> MTLRenderPassColorAttachmentDescriptor {
        get { while items.count <= index { items.append(MTLRenderPassColorAttachmentDescriptor()) }; return items[index] }
    }
}
public final class MTLRenderPassDepthAttachmentDescriptor: MTLRenderPassAttachmentDescriptor {
    public var clearDepth: Double = 1.0
    public override init() { super.init() }
}
public final class MTLRenderPassStencilAttachmentDescriptor: MTLRenderPassAttachmentDescriptor {
    public var clearStencil: UInt32 = 0
    public override init() { super.init() }
}
public final class MTLRenderPassDescriptor: NSObject {
    public let colorAttachments = MTLRenderPassColorAttachmentDescriptorArray()
    public let depthAttachment = MTLRenderPassDepthAttachmentDescriptor()
    public let stencilAttachment = MTLRenderPassStencilAttachmentDescriptor()
    public var renderTargetWidth: Int = 0
    public var renderTargetHeight: Int = 0
    public var renderTargetArrayLength: Int = 0
    public override init() { super.init() }
    public class func renderPassDescriptor() -> MTLRenderPassDescriptor { return MTLRenderPassDescriptor() }
}

// ---- Metal -> Vulkan command translation record ----

public struct _VKOp: Equatable {
    public var name: String
    public var args: [String]
}
public final class _VKCommandRecorder {
    public var ops: [_VKOp] = []
    public init() {}
    public func record(_ name: String, _ args: String...) { ops.append(_VKOp(name: name, args: args)) }
    public func renderPassBegin(width: Int, height: Int, clear: MTLClearColor, hasDepth: Bool) {
        record("vkCmdBeginRenderPass", "w=\(width)", "h=\(height)",
               "clear=\(clear.red),\(clear.green),\(clear.blue),\(clear.alpha)", "depth=\(hasDepth ? 1 : 0)")
    }
    public func bindPipeline(_ label: String) { record("vkCmdBindPipeline", label) }
    public func bindVertexBuffer(index: Int, offset: Int) { record("vkCmdBindVertexBuffers", "first=\(index)", "offset=\(offset)") }
    public func draw(vertexStart: Int, vertexCount: Int, primitive: MTLPrimitiveType) {
        record("vkCmdDraw", "first=\(vertexStart)", "count=\(vertexCount)", "primitive=\(primitive.rawValue)")
    }
    public func glDraw(vertexCount: Int) {
        record("vkCmdDraw", "gl-vertexCount=\(vertexCount)")
    }
    public func drawIndexed(vertexStart: Int, vertexCount: Int, primitive: MTLPrimitiveType, indexType: Int) {
        record("vkCmdDrawIndexed", "first=\(vertexStart)", "count=\(vertexCount)", "primitive=\(primitive.rawValue)", "indexType=\(indexType)")
    }
    public func dispatch(x: Int, y: Int, z: Int) { record("vkCmdDispatch", "\(x)", "\(y)", "\(z)") }
    public func copyBuffer(src: String, srcOffset: Int, dst: String, dstOffset: Int, size: Int) {
        record("vkCmdCopyBuffer", src, "\(srcOffset)", dst, "\(dstOffset)", "\(size)")
    }
    public func endRenderPass() { record("vkCmdEndRenderPass") }
    public func submit() { record("vkQueueSubmit") }
    public var names: [String] { return ops.map { $0.name } }
}

// ---- device / queue / command buffer / encoders ----

public final class MTLCommandBufferDescriptor: NSObject {
    public var retainedReferences: Bool = true
    public override init() { super.init() }
}

public enum MTLCommandBufferStatus: UInt { case notEnqueued = 0, enqueued = 1, committed = 2, scheduled = 3, completed = 4, error = 5 }
public struct MTLCommandBufferError: Error {
    public enum Code: UInt, Hashable {
        case none = 0, timeout = 1, pageFault = 2, outOfMemory = 3, deviceRemoved = 4, `internal` = 5
        case blacklisted = 6, notPermitted = 7, invalidResource = 8, memoryless = 9, accessRevoked = 10, stackOverflow = 11
    }
    public var code: Code
    public init(_ code: Code, userInfo: [String: Any] = [:]) { self.code = code }
    public var errorCode: Int { return Int(code.rawValue) }
    public static var errorDomain: String { return "MTLCommandBufferErrorDomain" }
    public var errorUserInfo: [String: Any] { return [:] }
    public var localizedDescription: String { return "MTLCommandBufferError" }
    public var userInfo: [String: Any] { return [:] }
    public var hashValue: Int { return Int(code.rawValue) }
    public static func == (l: MTLCommandBufferError, r: MTLCommandBufferError) -> Bool { return l.code == r.code }
    public static func != (l: MTLCommandBufferError, r: MTLCommandBufferError) -> Bool { return l.code != r.code }
    public func hash(into hasher: inout Hasher) { hasher.combine(code.rawValue) }
    public static func ~= (match: MTLCommandBufferError, error: any Error) -> Bool { return false }
    public static var none: Code { .none }
    public static var timeout: Code { .timeout }
    public static var pageFault: Code { .pageFault }
    public static var outOfMemory: Code { .outOfMemory }
    public static var deviceRemoved: Code { .deviceRemoved }
    public static var `internal`: Code { .internal }
    public static var blacklisted: Code { .blacklisted }
    public static var notPermitted: Code { .notPermitted }
    public static var invalidResource: Code { .invalidResource }
    public static var memoryless: Code { .memoryless }
    public static var accessRevoked: Code { .accessRevoked }
    public static var stackOverflow: Code { .stackOverflow }
}
public extension MTLCommandBufferError.Code {
    static func ~= (match: Self, error: any Error) -> Bool { return false }
}

public final class MTLDeviceInfo {
    public var name: String
    public var registryID: UInt64
    public var supportsFamily: Set<String>
    public init(name: String, registryID: UInt64, families: Set<String>) {
        self.name = name; self.registryID = registryID; self.supportsFamily = families
    }
}

public typealias dispatch_data_t = Data

public protocol MTLDevice: AnyObject {
    var name: String { get }
    var eventLog: [String] { get }
    var registryID: UInt64 { get }
    func makeCommandQueue() -> MTLCommandQueue
    func makeBuffer(length: Int, options: MTLResourceOptions) -> MTLBuffer?
    func makeBuffer(bytes: UnsafeRawPointer, length: Int, options: MTLResourceOptions) -> MTLBuffer?
    func makeBuffer(bytesNoCopy: UnsafeMutableRawPointer, length: Int, options: MTLResourceOptions, deallocator: ((UnsafeMutableRawPointer, Int) -> Void)?) -> MTLBuffer?
    func makeLibrary(data: dispatch_data_t) throws -> MTLLibrary
    func makeTexture(descriptor: MTLTextureDescriptor) -> MTLTexture?
    func makeDepthStencilState(descriptor: MTLDepthStencilDescriptor) -> MTLDepthStencilState?
    func makeSamplerState(descriptor: MTLSamplerDescriptor) -> MTLSamplerState?
    func makeRenderPipelineState(descriptor: MTLRenderPipelineDescriptor) throws -> MTLRenderPipelineState
    func makeComputePipelineState(descriptor: MTLComputePipelineDescriptor) throws -> MTLComputePipelineState
    func makeLibrary(source: String, options: MTLCompileOptions?) throws -> MTLLibrary
    func makeDefaultLibrary() -> MTLLibrary?
    func supportsFamily(_ family: String) -> Bool
    func createBuffer(bytes: UnsafeRawPointer, length: Int, options: MTLResourceOptions) -> MTLBuffer?
}

public enum MTLPipelineError: Error {
    case invalidDescriptor(String)
    case compileFailed(String)
}

public final class _DWSoftwareDevice: NSObject, MTLDevice {
    public let info: MTLDeviceInfo
    public var name: String { return info.name }
    public var registryID: UInt64 { return info.registryID }
    public var defaultLibrary: MTLLibrary?
    public var eventLog: [String] = []

    public override init() {
        self.info = MTLDeviceInfo(name: "Darwulator Software GPU (Vulkan-compatible)", registryID: 0xDEAD_BEEF,
                                  families: ["MTLGPUFamilyApple7", "MTLGPUFamilyMac2", "MTLGPUFamilyCommon3"])
        super.init()
        self.defaultLibrary = MTLLibrary(source: """
        vertex float4 _default_vertex() { return float4(0, 0, 0, 1); }
        fragment float4 _default_fragment() { return color; }
        """)
        eventLog.append("vkCreateInstance")
        eventLog.append("vkCreateDevice")
    }
    public func supportsFamily(_ family: String) -> Bool { return info.supportsFamily.contains(family) }
    public func makeCommandQueue() -> MTLCommandQueue {
        eventLog.append("vkCreateCommandPool")
        return MTLCommandQueue(device: self)
    }
    public func makeBuffer(length: Int, options: MTLResourceOptions) -> MTLBuffer? {
        eventLog.append("vkCreateBuffer")
        return MTLBuffer(length: length, options: options)
    }
    public func makeBuffer(bytes: UnsafeRawPointer, length: Int, options: MTLResourceOptions) -> MTLBuffer? {
        return createBuffer(bytes: bytes, length: length, options: options)
    }
    public func makeBuffer(bytesNoCopy: UnsafeMutableRawPointer, length: Int, options: MTLResourceOptions, deallocator: ((UnsafeMutableRawPointer, Int) -> Void)?) -> MTLBuffer? {
        return createBuffer(bytes: UnsafeRawPointer(bytesNoCopy), length: length, options: options)
    }
    public func makeLibrary(data: dispatch_data_t) throws -> MTLLibrary {
        let src = String(data: data, encoding: .utf8) ?? ""
        return try makeLibrary(source: src, options: nil)
    }
    public func createBuffer(bytes: UnsafeRawPointer, length: Int, options: MTLResourceOptions) -> MTLBuffer? {
        guard let b = makeBuffer(length: length, options: options) else { return nil }
        b.contents().copyMemory(from: bytes, byteCount: length)
        return b
    }
    public func makeTexture(descriptor: MTLTextureDescriptor) -> MTLTexture? {
        guard descriptor.width > 0 && descriptor.height > 0 else { return nil }
        eventLog.append("vkCreateImage")
        return MTLTexture(width: descriptor.width, height: descriptor.height, pixelFormat: descriptor.pixelFormat,
                          usage: descriptor.usage, label: "")
    }
    public func makeDepthStencilState(descriptor: MTLDepthStencilDescriptor) -> MTLDepthStencilState? {
        return MTLDepthStencilState(descriptor: descriptor)
    }
    public func makeSamplerState(descriptor: MTLSamplerDescriptor) -> MTLSamplerState? {
        return MTLSamplerState(descriptor: descriptor)
    }
    public func makeLibrary(source: String, options: MTLCompileOptions?) throws -> MTLLibrary {
        let lib = MTLLibrary(source: source)
        return lib
    }
    public func makeDefaultLibrary() -> MTLLibrary? { return defaultLibrary }
    public func makeRenderPipelineState(descriptor: MTLRenderPipelineDescriptor) throws -> MTLRenderPipelineState {
        guard let vf = descriptor.vertexFunction else { throw MTLPipelineError.invalidDescriptor("missing vertex function") }
        guard descriptor.colorAttachments[0].pixelFormat != .invalid else { throw MTLPipelineError.invalidDescriptor("missing color attachment pixel format") }
        eventLog.append("vkCreateGraphicsPipelines")
        let st = MTLRenderPipelineState(descriptor: descriptor, label: descriptor.label ?? "pipeline")
        st.spirvModules.append(("vkShaderModule(vertex):" + vf.name, vf.spirvWordCount))
        if let ff = descriptor.fragmentFunction {
            st.spirvModules.append(("vkShaderModule(fragment):" + ff.name, ff.spirvWordCount))
        }
        return st
    }
    public func makeComputePipelineState(descriptor: MTLComputePipelineDescriptor) throws -> MTLComputePipelineState {
        guard let cf = descriptor.computeFunction else { throw MTLPipelineError.invalidDescriptor("missing compute function") }
        eventLog.append("vkCreateComputePipelines")
        let st = MTLComputePipelineState(descriptor: descriptor)
        st.spirvModule = "vkShaderModule(kernel):" + cf.name
        st.spirvWordCount = cf.spirvWordCount
        return st
    }
    public func newBufferWithBytes(_ bytes: UnsafeRawPointer, length: Int, options: MTLResourceOptions) -> MTLBuffer? {
        return createBuffer(bytes: bytes, length: length, options: options)
    }
    public func newBufferWithLength(_ length: Int, options: MTLResourceOptions) -> MTLBuffer? {
        return makeBuffer(length: length, options: options)
    }
    public func newTextureWithDescriptor(_ d: MTLTextureDescriptor) -> MTLTexture? {
        return makeTexture(descriptor: d)
    }
    public func newCommandQueue() -> MTLCommandQueue { return makeCommandQueue() }
    public func newDefaultLibrary() -> MTLLibrary? { return makeDefaultLibrary() }
}

public final class MTLCommandQueue: NSObject {
    public let device: MTLDevice
    public var label: String = ""
    public var recorder: _VKCommandRecorder { return _recorder }
    private let _recorder = _VKCommandRecorder()
    public init(device: MTLDevice) { self.device = device; super.init() }
    public func makeCommandBuffer() -> MTLCommandBuffer { return MTLCommandBuffer(queue: self) }
    public func commandBuffer() -> MTLCommandBuffer { return makeCommandBuffer() }
    public func makeCommandBufferWithUnretainedReferences() -> MTLCommandBuffer { return makeCommandBuffer() }
}

public final class MTLCommandBuffer: NSObject {
    public let queue: MTLCommandQueue
    public let recorder: _VKCommandRecorder
    public var status: MTLCommandBufferStatus = .notEnqueued
    public var label: String = ""
    public var error: Error? = nil
    public var committedHandlers: [() -> Void] = []
    public var completedHandlers: [() -> Void] = []
    public var retainedObjects: [AnyObject] = []

    public init(queue: MTLCommandQueue) {
        self.queue = queue
        self.recorder = _VKCommandRecorder()
        super.init()
    }
    public func enqueue() { if status == .notEnqueued { status = .enqueued } }
    public func commit() {
        status = .committed
        for h in committedHandlers { h() }
        recorder.submit()
        status = .completed
        for h in completedHandlers { h() }
    }
    public func waitUntilCompleted() { if status != .completed { commit() } }
    public func waitUntilScheduled() {}
    public func addCompletedHandler(_ block: @escaping @convention(block) () -> Void) { completedHandlers.append { block() } }
    public func renderCommandEncoder(descriptor: MTLRenderPassDescriptor) -> MTLRenderCommandEncoder {
        return MTLRenderCommandEncoder(commandBuffer: self, descriptor: descriptor)
    }
    public func computeCommandEncoder() -> MTLComputeCommandEncoder {
        return MTLComputeCommandEncoder(commandBuffer: self)
    }
    public func blitCommandEncoder() -> MTLBlitCommandEncoder {
        return MTLBlitCommandEncoder(commandBuffer: self)
    }
    public func present(_ drawable: AnyObject?) {}
    public var gpuStartTime: Double { return 0 }
    public var gpuEndTime: Double { return 0 }
}

public final class MTLRenderCommandEncoder: NSObject {
    public let commandBuffer: MTLCommandBuffer
    public let descriptor: MTLRenderPassDescriptor
    public let recorder: _VKCommandRecorder
    public var pipeline: MTLRenderPipelineState? = nil
    public var vertexBuffers: [Int: (MTLBuffer, Int)] = [:]
    public var fragmentTextures: [Int: MTLTexture] = [:]
    public var vertexTextures: [Int: MTLTexture] = [:]
    public var viewport: MTLViewport? = nil
    public var scissor: MTLScissorRect? = nil
    public var vertexBytes: [Int: [Float]] = [:]
    public var fragmentBytes: [Int: [Float]] = [:]
    public var fragmentBuffers: [Int: (MTLBuffer, Int)] = [:]
    public var vertexDescriptor: MTLVertexDescriptor? = nil
    public var depthStencil: MTLDepthStencilState? = nil
    public var drawCalls: Int = 0
    public var drawnVertices: Int = 0
    public var blendColor: MTLClearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)
    public var cullMode: UInt = 0
    public var frontFacingWinding: UInt = 0
    public var ended: Bool = false

    public init(commandBuffer: MTLCommandBuffer, descriptor: MTLRenderPassDescriptor) {
        self.commandBuffer = commandBuffer
        self.descriptor = descriptor
        self.recorder = commandBuffer.recorder
        super.init()
        let ca = descriptor.colorAttachments[0]
        let w = ca.texture?.width ?? descriptor.renderTargetWidth
        let h = ca.texture?.height ?? descriptor.renderTargetHeight
        if let tex = ca.texture {
            if ca.loadAction == .clear {
                let c = ca.clearColor
                let r = UInt8(max(0, min(255, Int((c.red * 255).rounded()))))
                let g = UInt8(max(0, min(255, Int((c.green * 255).rounded()))))
                let b = UInt8(max(0, min(255, Int((c.blue * 255).rounded()))))
                let a = UInt8(max(0, min(255, Int((c.alpha * 255).rounded()))))
                for y in 0..<tex.height { for x in 0..<tex.width { tex.setPixel(x: x, y: y, r: r, g: g, b: b, a: a) } }
                // seed the GL backend's persistent target state with the clear colour
                var rgba = [UInt8](repeating: 0, count: tex.width * tex.height * 4)
                for i in 0..<(tex.width * tex.height) { rgba[i*4] = r; rgba[i*4+1] = g; rgba[i*4+2] = b; rgba[i*4+3] = a }
                _dwGLTargetRGBA[ObjectIdentifier(tex)] = rgba
                if descriptor.depthAttachment.texture != nil {
                    let dv = Float(descriptor.depthAttachment.clearDepth)
                    _dwGLTargetDepth[ObjectIdentifier(tex)] = [Float](repeating: dv, count: tex.width * tex.height)
                }
            }
        }
        if let dtex = descriptor.depthAttachment.texture, descriptor.depthAttachment.loadAction == .clear {
            let dv = Float(descriptor.depthAttachment.clearDepth)
            for i in 0..<dtex.depth.count { dtex.depth[i] = dv }
        }
        recorder.renderPassBegin(width: w, height: h, clear: ca.clearColor, hasDepth: descriptor.depthAttachment.texture != nil)
    }

    public func setRenderPipelineState(_ state: MTLRenderPipelineState) {
        pipeline = state
        vertexDescriptor = state.descriptor.vertexDescriptor
        recorder.bindPipeline(state.label)
    }
    public func setVertexBuffer(_ buffer: MTLBuffer?, offset: Int, index: Int) {
        if let buffer { vertexBuffers[index] = (buffer, offset) }
        recorder.bindVertexBuffer(index: index, offset: offset)
    }
    public func setFragmentTexture(_ texture: MTLTexture?, index: Int) {
        if let texture { fragmentTextures[index] = texture }
    }
    public var fragmentSamplers: [Int: MTLSamplerState] = [:]
    public func setFragmentSamplerState(_ sampler: MTLSamplerState?, index: Int) {
        if let sampler { fragmentSamplers[index] = sampler }
    }
    public func setVertexTexture(_ texture: MTLTexture?, index: Int) {
        if let texture { vertexTextures[index] = texture }
    }
    public func setViewport(_ vp: MTLViewport) { viewport = vp }
    public func setScissorRect(_ r: MTLScissorRect) { scissor = r }
    public func setDepthStencilState(_ s: MTLDepthStencilState?) { depthStencil = s }
    public func setBlendColor(red: Double, green: Double, blue: Double, alpha: Double) {
        blendColor = MTLClearColor(red: red, green: green, blue: blue, alpha: alpha)
    }
    public func setCullMode(_ mode: UInt) { cullMode = mode }
    public func setFrontFacing(_ w: UInt) { frontFacingWinding = w }
    public func setFragmentBytes(_ bytes: UnsafeRawPointer, length: Int, index: Int) {
        let n = length / 4
        var out = [Float](repeating: 0, count: n)
        let p = bytes.assumingMemoryBound(to: Float.self)
        for i in 0..<n { out[i] = p[i] }
        fragmentBytes[index] = out
    }
    public func setVertexBytes(_ bytes: UnsafeRawPointer, length: Int, index: Int) {
        let n = length / 4
        var out = [Float](repeating: 0, count: n)
        let p = bytes.assumingMemoryBound(to: Float.self)
        for i in 0..<n { out[i] = p[i] }
        vertexBytes[index] = out
    }

    public func drawPrimitives(type: MTLPrimitiveType, vertexStart: Int, vertexCount: Int) {
        drawPrimitives(type: type, vertexStart: vertexStart, vertexCount: vertexCount, instanceCount: 1, baseInstance: 0)
    }
    public func drawPrimitives(type: MTLPrimitiveType, vertexStart: Int, vertexCount: Int, instanceCount: Int) {
        drawPrimitives(type: type, vertexStart: vertexStart, vertexCount: vertexCount, instanceCount: instanceCount, baseInstance: 0)
    }
    public func drawPrimitives(type: MTLPrimitiveType, vertexStart: Int, vertexCount: Int, instanceCount: Int, baseInstance: Int) {
        recorder.draw(vertexStart: vertexStart, vertexCount: vertexCount, primitive: type)
        drawCalls += 1
        drawnVertices += vertexCount
        guard let target = descriptor.colorAttachments[0].texture, let pipe = pipeline else { return }
        guard type == .triangle || type == .triangleStrip else { return }
        let vb = vertexBuffers[0]?.0 ?? vertexBuffers[0]?.0
        guard let vb0 = vertexBuffers[0] else { return }
        let buffer = vb0.0, base = vb0.1
        _ = vb
        let stride = pipe.descriptor.vertexDescriptor?.layouts[0].stride ?? 16
        let strideUse = stride > 0 ? stride : 16
        let floats = buffer.readFloats(count: (buffer.length - base) / 4, at: base)
        let vCount = min(vertexCount, floats.count / max(1, strideUse / 4))
        var tris: [(Int, Int, Int)] = []
        if type == .triangle {
            var i = vertexStart
            while i + 2 < vertexCount && i + 2 < vCount { tris.append((i, i + 1, i + 2)); i += 3 }
        } else {
            var i = vertexStart
            var flip = false
            while i + 2 < vertexCount && i + 2 < vCount {
                if flip { tris.append((i + 1, i + 2, i)) } else { tris.append((i, i + 1, i + 2)) }
                flip.toggle(); i += 1
            }
        }
        let vp = viewport ?? MTLViewport(originX: 0, originY: 0, width: Double(target.width), height: Double(target.height))
        let frag = pipe.descriptor.fragmentFunction?.shaderInfo
        let ca = pipe.descriptor.colorAttachments[0]
        let sampler = fragmentSamplers[0]
        let tex = fragmentTextures[0]
        let depthTex = descriptor.depthAttachment.texture
        let depthCmp = depthStencil?.descriptor.depthCompareFunction ?? .always
        let depthWrite = depthStencil?.descriptor.isDepthWriteEnabled ?? false
        let cull = cullMode
        if pipe.descriptor.useGLBackend, let vinfo = pipe.descriptor.vertexFunction?.shaderInfo, let finfo = frag,
           let glsl = dwGLConvertPipeline(vinfo: vinfo, finfo: finfo) {
            if _dwRunGLPipeline(self, pipe: pipe, vinfo: vinfo, finfo: finfo, glsl: glsl, target: target,
                                tris: tris, vp: vp, scissor: scissor, vbufs: vertexBuffers, vbytes: vertexBytes,
                                fbufs: fragmentBuffers, fbytes: fragmentBytes,
                                textures: fragmentTextures, samplers: fragmentSamplers,
                                depthTex: depthTex, ca: ca, vd: vertexDescriptor,
                                instanceCount: instanceCount) {
                recorder.glDraw(vertexCount: vertexCount)
                return
            }
        }
        let vinfoOpt: _DWShaderInfo? = pipe.descriptor.vertexFunction?.shaderInfo
        let mslEligible = vinfoOpt.map { vinfo in
            vinfo.returnsStruct && !vinfo.body.isEmpty && !(frag?.fragBody.isEmpty ?? true)
        } ?? false
        if mslEligible, let vinfo = pipe.descriptor.vertexFunction?.shaderInfo, let finfo = frag {
            _dwRenderMSLTriangles(vinfo, finfo, tris, target, vp, scissor,
                                  vertexBuffers, vertexBytes,
                                  fragmentBuffers, fragmentBytes,
                                  fragmentTextures, fragmentSamplers,
                                  depthTex, depthCmp, depthWrite, cull,
                                  ca, vertexDescriptor)
            return
        }
        for (ia, ib, ic) in tris {
            let fa = strideUse / 4
            let useColor = frag?.usesVertexColor ?? false
            let colorOff = 4
            func vert(_ idx: Int) -> (Float, Float, Float, Float, Float, Float, Float, Float) {
                let o = idx * fa
                let x = floats[o], y = floats[o + 1]
                let z: Float = fa > 2 ? floats[o + 2] : 0
                if useColor && fa >= colorOff + 4 {
                    return (x, y, z, floats[o + colorOff], floats[o + colorOff + 1], floats[o + colorOff + 2], floats[o + colorOff + 3], 0)
                }
                return (x, y, z, 1, 1, 1, 1, 0)
            }
            _rasterTriangle(target, vert(ia), vert(ib), vert(ic), vp: vp, fragment: frag, scissor: scissor,
                            ca: ca, sampler: sampler, texBound: tex, depthTex: depthTex,
                            depthCmp: depthCmp, depthWrite: depthWrite, cull: cull)
        }
    }

    public func drawIndexedPrimitives(type: MTLPrimitiveType, indexCount: Int, indexType: MTLIndexType,
                                      indexBuffer: MTLBuffer, indexBufferOffset: Int,
                                      instanceCount: Int = 1, baseVertex: Int = 0, baseInstance: Int = 0) {
        recorder.drawIndexed(vertexStart: baseVertex, vertexCount: indexCount, primitive: type,
                             indexType: indexType == .uint16 ? 16 : 32)
        drawCalls += 1
        drawnVertices += indexCount
        guard let target = descriptor.colorAttachments[0].texture, let pipe = pipeline else { return }
        guard let vb0 = vertexBuffers[0] else { return }
        let buffer = vb0.0, base = vb0.1
        let stride = pipe.descriptor.vertexDescriptor?.layouts[0].stride ?? 16
        let strideUse = stride > 0 ? stride : 16
        let floats = buffer.readFloats(count: (buffer.length - base) / 4, at: base)
        let vCount = floats.count / max(1, strideUse / 4)
        // Decode indices
        var indices: [Int] = []
        let raw = indexBuffer.contents().advanced(by: indexBufferOffset)
        if indexType == .uint16 {
            let p = raw.assumingMemoryBound(to: UInt16.self)
            for i in 0..<indexCount { indices.append(Int(p[i]) + baseVertex) }
        } else {
            let p = raw.assumingMemoryBound(to: UInt32.self)
            for i in 0..<indexCount { indices.append(Int(p[i]) + baseVertex) }
        }
        var tris: [(Int, Int, Int)] = []
        if type == .triangle {
            var i = 0
            while i + 2 < indices.count { tris.append((indices[i], indices[i + 1], indices[i + 2])); i += 3 }
        } else if type == .triangleStrip {
            var i = 0
            var flip = false
            while i + 2 < indices.count {
                if flip { tris.append((indices[i + 1], indices[i + 2], indices[i])) } else { tris.append((indices[i], indices[i + 1], indices[i + 2])) }
                flip.toggle(); i += 1
            }
        }
        let vp = viewport ?? MTLViewport(originX: 0, originY: 0, width: Double(target.width), height: Double(target.height))
        let frag = pipe.descriptor.fragmentFunction?.shaderInfo
        let ca = pipe.descriptor.colorAttachments[0]
        let sampler = fragmentSamplers[0]
        let tex = fragmentTextures[0]
        let depthTex = descriptor.depthAttachment.texture
        let depthCmp = depthStencil?.descriptor.depthCompareFunction ?? .always
        let depthWrite = depthStencil?.descriptor.isDepthWriteEnabled ?? false
        let cull = cullMode
        let fa = strideUse / 4
        let glIndexArray: [UInt32]? = indices.map { UInt32($0) }
        if pipe.descriptor.useGLBackend, let vinfo = pipe.descriptor.vertexFunction?.shaderInfo, let finfo = frag,
           let glsl = dwGLConvertPipeline(vinfo: vinfo, finfo: finfo) {
            if _dwRunGLPipeline(self, pipe: pipe, vinfo: vinfo, finfo: finfo, glsl: glsl, target: target,
                                tris: tris, vp: vp, scissor: scissor, vbufs: vertexBuffers, vbytes: vertexBytes,
                                fbufs: fragmentBuffers, fbytes: fragmentBytes,
                                textures: fragmentTextures, samplers: fragmentSamplers,
                                depthTex: depthTex, ca: ca, vd: vertexDescriptor,
                                indices: glIndexArray, instanceCount: instanceCount) {
                recorder.glDraw(vertexCount: indexCount)
                return
            }
        }
        let vinfoOpt: _DWShaderInfo? = pipe.descriptor.vertexFunction?.shaderInfo
        let mslEligible = vinfoOpt.map { vinfo in
            vinfo.returnsStruct && !vinfo.body.isEmpty && !(frag?.fragBody.isEmpty ?? true)
        } ?? false
        if mslEligible, let vinfo = pipe.descriptor.vertexFunction?.shaderInfo, let finfo = frag {
            _dwRenderMSLTriangles(vinfo, finfo, tris, target, vp, scissor,
                                  vertexBuffers, vertexBytes,
                                  fragmentBuffers, fragmentBytes,
                                  fragmentTextures, fragmentSamplers,
                                  depthTex, depthCmp, depthWrite, cull,
                                  ca, vertexDescriptor)
            return
        }
        for (ia, ib, ic) in tris {
            guard ia < vCount && ib < vCount && ic < vCount else { continue }
            let useColor = frag?.usesVertexColor ?? false
            let colorOff = 4
            func vert(_ idx: Int) -> (Float, Float, Float, Float, Float, Float, Float, Float) {
                let o = idx * fa
                let x = floats[o], y = floats[o + 1]
                let z: Float = fa > 2 ? floats[o + 2] : 0
                if useColor && fa >= colorOff + 4 {
                    return (x, y, z, floats[o + colorOff], floats[o + colorOff + 1], floats[o + colorOff + 2], floats[o + colorOff + 3], 0)
                }
                return (x, y, z, 1, 1, 1, 1, 0)
            }
            _rasterTriangle(target, vert(ia), vert(ib), vert(ic), vp: vp, fragment: frag, scissor: scissor,
                            ca: ca, sampler: sampler, texBound: tex, depthTex: depthTex,
                            depthCmp: depthCmp, depthWrite: depthWrite, cull: cull)
        }
    }

    public func endEncoding() {
        if ended { return }
        ended = true
        if let tex = descriptor.colorAttachments[0].texture, let src = descriptor.depthAttachment.texture {
            _ = src; _ = tex
        }
        recorder.endRenderPass()
    }
}

private func _evalFragColor(_ frag: _DWShaderInfo?, _ vc: (Float, Float, Float, Float)) -> (UInt8, UInt8, UInt8, UInt8) {
    var r = vc.0, g = vc.1, b = vc.2, a = vc.3
    if let frag = frag {
        if !frag.returnComponents.isEmpty {
            let comps = frag.returnComponents
            func ev(_ idx: Int, fallback: Float) -> Float {
                if idx >= comps.count { return fallback }
                let s = comps[idx]
                if let f = _dwParseFloat(s) { return f }
                let l = s.lowercased()
                if l == "color.r" || l == "color.x" || l == "in.color.r" { return vc.0 }
                if l == "color.g" || l == "color.y" || l == "in.color.g" { return vc.1 }
                if l == "color.b" || l == "color.z" || l == "in.color.b" { return vc.2 }
                if l == "color.a" || l == "color.w" || l == "in.color.a" { return vc.3 }
                // General arithmetic expression: evaluate with the MSL AST.
                let env: [String: Float] = ["color.r": vc.0, "color.g": vc.1, "color.b": vc.2, "color.a": vc.3,
                                            "color.x": vc.0, "color.y": vc.1, "color.z": vc.2, "color.w": vc.3,
                                            "in.color.r": vc.0, "in.color.g": vc.1, "in.color.b": vc.2, "in.color.a": vc.3,
                                            "r": vc.0, "g": vc.1, "b": vc.2, "a": vc.3]
                if s.contains("+") || s.contains("*") || s.contains("-") || s.contains("/") || s.contains("(") {
                    return _DWMSLEval(_mslParseExprString(s), env)
                }
                return fallback
            }
            r = ev(0, fallback: vc.0); g = ev(1, fallback: vc.1); b = ev(2, fallback: vc.2); a = ev(3, fallback: vc.3)
        }
    }
    func q(_ v: Float) -> UInt8 { return UInt8(max(0, min(255, Int((v * 255).rounded())))) }
    return (q(r), q(g), q(b), q(a))
}

private func _depthPass(_ cmp: MTLCompareFunction, _ src: Float, _ dst: Float) -> Bool {
    switch cmp {
    case .never: return false
    case .less: return src < dst
    case .equal: return src == dst
    case .lessEqual: return src <= dst
    case .greater: return src > dst
    case .notEqual: return src != dst
    case .greaterEqual: return src >= dst
    case .always: return true
    }
}

private func _rasterTriangle(_ tex: MTLTexture,
                             _ a: (Float, Float, Float, Float, Float, Float, Float, Float),
                             _ b: (Float, Float, Float, Float, Float, Float, Float, Float),
                             _ c: (Float, Float, Float, Float, Float, Float, Float, Float),
                             vp: MTLViewport, fragment: _DWShaderInfo?, scissor: MTLScissorRect?,
                             ca: MTLRenderPipelineColorAttachmentDescriptor, sampler: MTLSamplerState?,
                             texBound: MTLTexture?, depthTex: MTLTexture?,
                             depthCmp: MTLCompareFunction, depthWrite: Bool, cull: UInt) {
    // NDC -> framebuffer (y down like Metal's viewport y-flip convention).
    func toPx(_ v: (Float, Float, Float, Float, Float, Float, Float, Float)) -> (Double, Double) {
        let x = Double(v.0)
        let y = Double(v.1)
        return (vp.originX + (x * 0.5 + 0.5) * vp.width, vp.originY + (1.0 - (y * 0.5 + 0.5)) * vp.height)
    }
    let (ax, ay) = toPx(a), (bx, by) = toPx(b), (cx, cy) = toPx(c)
    let scMinX = Double(scissor?.x ?? 0)
    let scMinY = Double(scissor?.y ?? 0)
    let scMaxX = scissor.map { Double($0.x + $0.width - 1) } ?? Double(tex.width - 1)
    let scMaxY = scissor.map { Double($0.y + $0.height - 1) } ?? Double(tex.height - 1)
    let minX = max(scMinX, _dwFloor(min(ax, bx, cx)))
    let maxX = min(min(Double(tex.width - 1), scMaxX), _dwCeil(max(ax, bx, cx)))
    let minY = max(scMinY, _dwFloor(min(ay, by, cy)))
    let maxY = min(min(Double(tex.height - 1), scMaxY), _dwCeil(max(ay, by, cy)))
    if maxX < minX || maxY < minY { return }
    let area = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax)
    if abs(area) < 1e-9 { return }
    // Cull mode: front = 1, back = 2 (area sign determines facing in y-down space).
    if cull == 1 && area > 0 { return }
    if cull == 2 && area < 0 { return }
    let linear = sampler?.descriptor.minFilter == .linear || sampler?.descriptor.magFilter == .linear
    let blend = ca.isBlendingEnabled
    func factor(_ f: MTLBlendFactor, _ src: (Float, Float, Float, Float), _ dst: (Float, Float, Float, Float)) -> (Float, Float, Float, Float) {
        switch f {
        case .zero: return (0, 0, 0, 0)
        case .one: return (1, 1, 1, 1)
        case .sourceColor: return (src.0, src.1, src.2, src.3)
        case .oneMinusSourceColor: return (1 - src.0, 1 - src.1, 1 - src.2, 1 - src.3)
        case .sourceAlpha: return (src.3, src.3, src.3, src.3)
        case .oneMinusSourceAlpha: return (1 - src.3, 1 - src.3, 1 - src.3, 1 - src.3)
        case .destinationColor: return (dst.0, dst.1, dst.2, dst.3)
        case .oneMinusDestinationColor: return (1 - dst.0, 1 - dst.1, 1 - dst.2, 1 - dst.3)
        case .destinationAlpha: return (dst.3, dst.3, dst.3, dst.3)
        case .oneMinusDestinationAlpha: return (1 - dst.3, 1 - dst.3, 1 - dst.3, 1 - dst.3)
        default: return (1, 1, 1, 1)
        }
    }
    func combine(_ op: MTLBlendOperation, _ s: Float, _ d: Float) -> Float {
        switch op {
        case .add: return s + d
        case .subtract: return s - d
        case .reverseSubtract: return d - s
        case .min: return min(s, d)
        case .max: return max(s, d)
        }
    }
    var y = minY
    while y <= maxY {
        var x = minX
        while x <= maxX {
            let px = x + 0.5, py = y + 0.5
            let w0 = ((by - cy) * (px - cx) + (cx - bx) * (py - cy)) / area
            let w1 = ((cy - ay) * (px - cx) + (ax - cx) * (py - cy)) / area
            let w2 = 1.0 - w0 - w1
            if w0 >= 0 && w1 >= 0 && w2 >= 0 {
                let fi = Float(w0), fj = Float(w1), fk = Float(w2)
                // Depth test (NDC z in 0..1; compare against stored depth).
                let z = fi * a.2 + fj * b.2 + fk * c.2
                if let dt = depthTex, dt.depth.count == dt.width * dt.height {
                    let idx = Int(y) * dt.width + Int(x)
                    if !_depthPass(depthCmp, z, dt.depth[idx]) { x += 1; continue }
                    if depthWrite { dt.depth[idx] = z }
                }
                var col: (Float, Float, Float, Float)
                if let frag = fragment, frag.usesTextureSample, let t = texBound {
                    // Sample texture at the interpolated vertex position mapped
                    // to UV (position in NDC -> 0..1, y flipped).
                    let nx = fi * a.0 + fj * b.0 + fk * c.0
                    let ny = fi * a.1 + fj * b.1 + fk * c.1
                    let u = nx * 0.5 + 0.5
                    let v = 0.5 - ny * 0.5
                    let s = t.sample(u: u, v: v, linear: linear)
                    col = (s.0, s.1, s.2, s.3)
                } else {
                    col = (fi * a.3 + fj * b.3 + fk * c.3,
                           fi * a.4 + fj * b.4 + fk * c.4,
                           fi * a.5 + fj * b.5 + fk * c.5,
                           fi * a.6 + fj * b.6 + fk * c.6)
                }
                var rgba = _evalFragColor(fragment, col)
                if blend {
                    let sr = Float(rgba.0) / 255, sg = Float(rgba.1) / 255, sb = Float(rgba.2) / 255, sa = Float(rgba.3) / 255
                    let d = tex.getPixel(x: Int(x), y: Int(y))
                    let dr = Float(d.r) / 255, dg = Float(d.g) / 255, db = Float(d.b) / 255, da = Float(d.a) / 255
                    let sf = factor(ca.sourceRGBBlendFactor, (sr, sg, sb, sa), (dr, dg, db, da))
                    let df = factor(ca.destinationRGBBlendFactor, (sr, sg, sb, sa), (dr, dg, db, da))
                    let sfa = factor(ca.sourceAlphaBlendFactor, (sr, sg, sb, sa), (dr, dg, db, da))
                    let dfa = factor(ca.destinationAlphaBlendFactor, (sr, sg, sb, sa), (dr, dg, db, da))
                    let rr = combine(ca.rgbBlendOperation, sr * sf.0, dr * df.0)
                    let rg = combine(ca.rgbBlendOperation, sg * sf.1, dg * df.1)
                    let rb = combine(ca.rgbBlendOperation, sb * sf.2, db * df.2)
                    let ra = combine(ca.alphaBlendOperation, sa * sfa.3, da * dfa.3)
                    func q(_ v: Float) -> UInt8 { return UInt8(max(0, min(255, Int((v * 255).rounded())))) }
                    rgba = (q(rr), q(rg), q(rb), q(ra))
                }
                tex.setPixel(x: Int(x), y: Int(y), r: rgba.0, g: rgba.1, b: rgba.2, a: rgba.3)
            }
            x += 1
        }
        y += 1
    }
}

public final class MTLComputeCommandEncoder: NSObject {
    public let commandBuffer: MTLCommandBuffer
    public let recorder: _VKCommandRecorder
    public var pipeline: MTLComputePipelineState? = nil
    public var buffers: [Int: (MTLBuffer, Int)] = [:]
    public var dispatchCount: Int = 0
    public var threadsPerThreadgroup: (Int, Int, Int) = (1, 1, 1)
    public init(commandBuffer: MTLCommandBuffer) {
        self.commandBuffer = commandBuffer
        self.recorder = commandBuffer.recorder
        super.init()
    }
    public func setComputePipelineState(_ s: MTLComputePipelineState) {
        pipeline = s
        recorder.bindPipeline(s.descriptor.label ?? "compute")
    }
    public func setBuffer(_ buffer: MTLBuffer?, offset: Int, index: Int) {
        if let buffer { buffers[index] = (buffer, offset) }
    }
    public func setBytes(_ bytes: UnsafeRawPointer, length: Int, index: Int) {}
    public func dispatchThreadgroups(_ tg: MTLSize, threadsPerThreadgroup tpt: MTLSize) {
        dispatchCount += 1
        threadsPerThreadgroup = (tpt.width, tpt.height, tpt.depth)
        recorder.dispatch(x: tg.width * tpt.width, y: tg.height * tpt.height, z: tg.depth * tpt.depth)
        // Execute a simple kernel dispatch over the bound buffer: if the
        // compute function body contains `out[i] = ...` style assignment, run
        // a generic copy/scale for recognized patterns.
        if let pipe = pipeline, let info = pipe.descriptor.computeFunction?.shaderInfo {
            if pipe.descriptor.useGLBackend && _dwRunGLCompute(self, info: info, tg: tg, tpt: tpt) { return }
            runKernel(info, totalThreads: tg.width * tpt.width)
        }
    }
    private func runKernel(_ info: _DWShaderInfo, totalThreads: Int) {
        // Recognize the common `dst[i] = src[i] * k` / `dst[i] = src[i] + k` patterns
        // against buffers 0 (dst) and 1 (src), or a single-buffer fill.
        guard let dst = buffers[0]?.0 else { return }
        let src = buffers.count > 1 ? buffers[1]?.0 : nil
        let body = info.source
        let dstF = dst.contents().assumingMemoryBound(to: Float.self)
        let n = min(totalThreads, dst.length / 4)
        if let s = src {
            let srcF = s.contents().assumingMemoryBound(to: Float.self)
            if body.contains("*") {
                // extract multiplier constant if any
                var k: Float = 2
                let comps = body.split(whereSeparator: { $0 == " " || $0 == "\n" || $0 == ";" || $0 == "\t" })
                for c in comps { if let v = _dwParseFloat(String(c)) { k = v; break } }
                for i in 0..<n { dstF[i] = srcF[i] * k }
            } else if body.contains("+") {
                var k: Float = 1
                let comps = body.split(whereSeparator: { $0 == " " || $0 == "\n" || $0 == ";" || $0 == "\t" })
                for c in comps { if let v = _dwParseFloat(String(c)) { k = v; break } }
                for i in 0..<n { dstF[i] = srcF[i] + k }
            } else {
                for i in 0..<n { dstF[i] = srcF[i] }
            }
        } else if body.contains("=") {
            // single-buffer fill from the last numeric literal in the body
            var k: Float = 0
            let comps = body.split(whereSeparator: { $0 == " " || $0 == "\n" || $0 == ";" || $0 == "\t" })
            for c in comps { if let v = _dwParseFloat(String(c)) { k = v } }
            for i in 0..<n { dstF[i] = k }
        }
    }
    public func endEncoding() {}
}

public final class MTLBlitCommandEncoder: NSObject {
    public let commandBuffer: MTLCommandBuffer
    public let recorder: _VKCommandRecorder
    public init(commandBuffer: MTLCommandBuffer) {
        self.commandBuffer = commandBuffer
        self.recorder = commandBuffer.recorder
        super.init()
    }
    public func copy(from sourceBuffer: MTLBuffer, sourceOffset: Int, to destinationBuffer: MTLBuffer, destinationOffset: Int, size: Int) {
        let n = min(size, sourceBuffer.length - sourceOffset, destinationBuffer.length - destinationOffset)
        if n > 0 {
            destinationBuffer.contents().advanced(by: destinationOffset)
                .copyMemory(from: sourceBuffer.contents().advanced(by: sourceOffset), byteCount: n)
        }
        recorder.copyBuffer(src: "src", srcOffset: sourceOffset, dst: "dst", dstOffset: destinationOffset, size: size)
    }
    public func synchronize(resource: AnyObject) {}
    public func endEncoding() {}
}

public enum MTLArgumentEncoderSupport {}

/// Parse a decimal float without Swift's Float(String) (broken on this runtime).
func _dwParseFloat(_ str: String) -> Float? {
    let chars = Array(str)
    var i = 0, neg = false
    if i < chars.count && (chars[i] == "-" || chars[i] == "+") { neg = chars[i] == "-"; i += 1 }
    var v: Double = 0, digits = 0
    while i < chars.count && chars[i].isNumber { v = v * 10 + Double(chars[i].asciiValue! - 48); i += 1; digits += 1 }
    if i < chars.count && chars[i] == "." {
        i += 1
        var scale = 1.0
        while i < chars.count && chars[i].isNumber { v = v * 10 + Double(chars[i].asciiValue! - 48); scale *= 10; i += 1; digits += 1 }
        v /= scale
    }
    if digits == 0 { return nil }
    if i != chars.count { return nil }
    return Float(neg ? -v : v)
}

private func _dwFloor(_ v: Double) -> Double { let t = Double(Int64(v)); return t > v ? t - 1 : t }
private func _dwCeil(_ v: Double) -> Double { let t = Double(Int64(v)); return t < v ? t + 1 : t }

// ---- top-level Metal entry points ----

public func MTLCreateSystemDefaultDevice() -> MTLDevice? {
    if _dwMetalDevice == nil { _dwMetalDevice = _DWSoftwareDevice() }
    return _dwMetalDevice
}
public func MTLCopyAllDevices() -> [MTLDevice] {
    if _dwMetalDevice == nil { _dwMetalDevice = _DWSoftwareDevice() }
    return [_dwMetalDevice!]
}
private var _dwMetalDevice: MTLDevice? = nil

// ---- P2.3: persistent render-target state for the GL backend ---------------
// The GL backend renders each draw in its own FBO; to make blending and depth
// tests accumulate across draws in one render pass, the target's RGBA + depth
// are carried between draws in this side table (reset when a pass clears).
var _dwGLTargetRGBA: [ObjectIdentifier: [UInt8]] = [:]
var _dwGLTargetDepth: [ObjectIdentifier: [Float]] = [:]

// ---- P2.3: run an MTL draw through the real GLES3 backend -------------------
func _dwRunGLPipeline(_ enc: MTLRenderCommandEncoder, pipe: MTLRenderPipelineState,
                      vinfo: _DWShaderInfo, finfo: _DWShaderInfo, glsl: (vs: String, fs: String),
                      target: MTLTexture, tris: [(Int, Int, Int)], vp: MTLViewport,
                      scissor: MTLScissorRect?, vbufs: [Int: (MTLBuffer, Int)], vbytes: [Int: [Float]],
                      fbufs: [Int: (MTLBuffer, Int)], fbytes: [Int: [Float]],
                      textures: [Int: MTLTexture], samplers: [Int: MTLSamplerState],
                      depthTex: MTLTexture?, ca: MTLRenderPipelineColorAttachmentDescriptor,
                      vd: MTLVertexDescriptor?,
                      indices: [UInt32]? = nil, instanceCount: Int = 1) -> Bool {
    if !dwGLInit() { return false }
    let w = target.width, h = target.height
    if w <= 0 || h <= 0 { return false }
    let stride = vd?.layouts.items.first?.stride ?? 16
    let strideUse = stride > 0 ? stride : 16
    let inAttrs = vinfo.stageInAttrs
    var compCount: [Int] = []
    for (ai, _) in inAttrs.enumerated() {
        var c = 4
        if let vd = vd, ai < vd.attributes.items.count {
            switch vd.attributes.items[ai].format {
            case .float: c = 1
            case .float2: c = 2
            case .float3: c = 3
            case .float4: c = 4
            default: c = 4
            }
        }
        compCount.append(c)
    }
    var attribs: [_DWGLAttrib] = []
    var off = 0
    for c in compCount { attribs.append(_DWGLAttrib(size: c, offsetBytes: off * 4)); off += c }
    let outStride = max(1, off)
    var used: [Int] = []
    var seen = Set<Int>()
    for (a, b, c) in tris { for i in [a, b, c] where !seen.contains(i) { seen.insert(i); used.append(i) } }
    used.sort()
    var remap: [Int: Int] = [:]
    for (ni, oi) in used.enumerated() { remap[oi] = ni }
    var verts: [Float] = []
    for oldIdx in used {
        for (ai, _) in inAttrs.enumerated() {
            let comps = compCount[ai]
            var vals = [Float](repeating: 0, count: comps)
            if let vd = vd, ai < vd.attributes.items.count {
                let a = vd.attributes.items[ai]
                let layout = a.bufferIndex < vd.layouts.items.count ? vd.layouts.items[a.bufferIndex] : MTLVertexBufferLayoutDescriptor()
                let st = layout.stride > 0 ? layout.stride : strideUse
                let byteOff = oldIdx * st + a.offset
                if let (buf, base) = vbufs[a.bufferIndex] {
                    let f = buf.readFloats(count: comps, at: base + byteOff)
                    for k in 0..<min(comps, f.count) { vals[k] = f[k] }
                } else if let bytes = vbytes[a.bufferIndex] {
                    let fi = byteOff / 4
                    for k in 0..<comps where fi + k < bytes.count { vals[k] = bytes[fi + k] }
                }
            }
            verts.append(contentsOf: vals)
        }
        if outStride > off { verts.append(contentsOf: [Float](repeating: 0, count: outStride - off)) }
    }
    var dense: [Float] = []
    var ntri = 0
    for (a, b, c) in tris {
        guard let ra = remap[a], let rb = remap[b], let rc = remap[c] else { continue }
        for i in [ra, rb, rc] { dense.append(contentsOf: verts[(i * outStride)..<((i + 1) * outStride)]) }
        ntri += 1
    }
    let nverts = ntri * 3
    if nverts == 0 { return false }
    var glIndices: [UInt32]? = nil
    if let idx = indices, !idx.isEmpty {
        // remap the index buffer through `remap` (dense vertex numbering)
        var out: [UInt32] = []
        for i in idx { if let r = remap[Int(i)] { out.append(UInt32(r)) } }
        glIndices = out
    }

    var uniforms: [_DWGLUniform] = []
    var added = Set<String>()
    func addStruct(_ name: String, _ binding: _DWParamBinding, _ bufs: [Int: (MTLBuffer, Int)], _ bytes: [Int: [Float]]) {
        let ty = vinfo.paramTypes[name] ?? finfo.paramTypes[name] ?? ""
        let fields = vinfo.structFields[ty] ?? finfo.structFields[ty] ?? []
        guard !fields.isEmpty else { return }
        let offs = _dwUniformLayout(fields)
        var data: [Float] = []
        if let (buf, base) = bufs[binding.index] {
            data = buf.readFloats(count: (buf.length - base) / 4, at: base)
        } else if let b = bytes[binding.index] {
            data = b
        }
        for f in fields where !added.contains(f.name) {
            added.insert(f.name)
            let fo = (offs[f.name] ?? 0) / 4
            let cnt: Int
            let type: Int
            switch f.type {
            case "float2": cnt = 2; type = 5
            case "float3": cnt = 3; type = 2
            case "float4": cnt = 4; type = 1
            default: cnt = 1; type = 3
            }
            var vals: [Float] = []
            for k in 0..<cnt { vals.append(fo + k < data.count ? data[fo + k] : 0) }
            uniforms.append(_DWGLUniform(name: f.name, type: type, data: vals))
        }
    }
    for (name, b) in vinfo.paramBindings where b.kind == "buffer" { addStruct(name, b, vbufs, vbytes) }
    for (name, b) in finfo.paramBindings where b.kind == "buffer" { addStruct(name, b, fbufs, fbytes) }

    var texPixels: [UInt8]? = nil
    var texW = 0, texH = 0
    if let tb = finfo.paramBindings.values.first(where: { $0.kind == "texture" }), let t = textures[tb.index] {
        texW = t.width; texH = t.height
        var px = [UInt8](repeating: 0, count: texW * texH * 4)
        for y in 0..<texH { for x in 0..<texW {
            let p = t.getPixel(x: x, y: y)
            let i = (y * texW + x) * 4
            px[i] = p.r; px[i+1] = p.g; px[i+2] = p.b; px[i+3] = p.a
        } }
        texPixels = px
    }
    let cc = enc.descriptor.colorAttachments[0].clearColor
    _dwGLSetClear(Float(cc.red), Float(cc.green), Float(cc.blue), Float(cc.alpha))
    let samplerDesc: MTLSamplerDescriptor? = samplers[0]?.descriptor
    let glSampler: _DWGLSampler? = texPixels != nil ? dwGLSamplerFromMTL(samplerDesc) : nil
    // blend / cull / depth-compare state from the pipeline + encoder
    var st = _DWGLState()
    st.blendEnabled = ca.isBlendingEnabled
    st.srcRGB = Int(ca.sourceRGBBlendFactor.rawValue); st.dstRGB = Int(ca.destinationRGBBlendFactor.rawValue)
    st.rgbOp = Int(ca.rgbBlendOperation.rawValue)
    st.srcA = Int(ca.sourceAlphaBlendFactor.rawValue); st.dstA = Int(ca.destinationAlphaBlendFactor.rawValue)
    st.aOp = Int(ca.alphaBlendOperation.rawValue)
    let bc = enc.blendColor
    st.blendColor = (Float(bc.red), Float(bc.green), Float(bc.blue), Float(bc.alpha))
    st.cull = Int(enc.cullMode)
    st.depthFunc = Int(enc.depthStencil?.descriptor.depthCompareFunction.rawValue ?? MTLCompareFunction.less.rawValue)
    let tid = ObjectIdentifier(target)
    let initRGBA: [UInt8]? = _dwGLTargetRGBA[tid]
    let initDepth: [Float]? = depthTex != nil ? _dwGLTargetDepth[tid] : nil
    var depthOut = [Float](repeating: 0, count: w * h)
    let r: _DWGLResult = depthOut.withUnsafeMutableBufferPointer { dp in
        dwGLRender3D(width: w, height: h, vertexShader: glsl.vs, fragmentShader: glsl.fs,
                     vertices: dense, nverts: nverts, strideFloats: outStride,
                     attribs: attribs, uniforms: uniforms,
                     texture: texPixels, texW: texW, texH: texH, useDepth: depthTex != nil,
                     indices: glIndices, instanceCount: instanceCount, sampler: glSampler, state: st,
                     initialRGBA: initRGBA, initialDepth: initDepth,
                     outDepth: depthTex != nil ? dp.baseAddress : nil)
    }
    if !r.ok { return false }
    for y in 0..<h { for x in 0..<w {
        let i = (y * w + x) * 4
        if i + 3 < r.pixels.count {
            target.setPixel(x: x, y: y, r: r.pixels[i], g: r.pixels[i+1], b: r.pixels[i+2], a: r.pixels[i+3])
        }
    } }
    _dwGLTargetRGBA[tid] = r.pixels
    if depthTex != nil { _dwGLTargetDepth[tid] = depthOut }
    return true
}

// ---- P2.3: run a Metal compute kernel on the real GLES3.1 backend ----------
// Converts the MSL kernel (device float* buffers + uint gid) into a GLSL ES
// 3.10 compute shader using SSBOs:
//   layout(std430, binding = N) buffer B<N> { float b<N>[]; };
//   layout(local_size_x = ...) in;
//   void main() { uint gid = gl_GlobalInvocationID.x; <body with out->b0, in->b1> }
// and dispatches via dwGLCompute; the readback arrays are written back to the
// bound MTLBuffers.
func _dwRunGLCompute(_ enc: MTLComputeCommandEncoder, info: _DWShaderInfo,
                     tg: MTLSize, tpt: MTLSize) -> Bool {
    if !dwGLInit() { return false }
    // buffer params in declaration order (buffer(n) index → name)
    var bufNames: [(Int, String)] = []
    for (name, b) in info.paramBindings where b.kind == "buffer" { bufNames.append((b.index, name)) }
    bufNames.sort { $0.0 < $1.0 }
    if bufNames.isEmpty { return false }
    var glsl = "#version 310 es\nprecision highp float;\n"
    glsl += "layout(local_size_x = \(max(1, tpt.width)), local_size_y = \(max(1, tpt.height)), local_size_z = \(max(1, tpt.depth))) in;\n"
    for (i, (_, name)) in bufNames.enumerated() {
        glsl += "layout(std430, binding = \(i)) buffer B\(i) { float b\(i)[]; };\n"
    }
    var body = info.body
    // parameter names → bN, gid → gl_GlobalInvocationID.x
    for (i, (_, name)) in bufNames.enumerated() {
        body = body.replacingOccurrences(of: name, with: "b\(i)")
    }
    for p in info.params where p == "gid" || p.contains("gid") {
        body = body.replacingOccurrences(of: p, with: "int(gl_GlobalInvocationID.x)")
    }
    // MSL `out[gid] = expr;` becomes `b0[int(gl_GlobalInvocationID.x)] = expr;`
    glsl += "void main() {\n\(body)\n}\n"
    // gather buffer contents
    var arrays: [[Float]] = []
    var bufs: [MTLBuffer] = []
    for (idx, _) in bufNames {
        guard let (buf, base) = enc.buffers[idx] else { return false }
        bufs.append(buf)
        let n = (buf.length - base) / 4
        arrays.append(buf.readFloats(count: n, at: base))
    }
    let groups = (max(1, tg.width), max(1, tg.height), max(1, tg.depth))
    guard let out = dwGLCompute(glsl: glsl, buffers: arrays, groups: groups,
                                localSize: (max(1, tpt.width), max(1, tpt.height), max(1, tpt.depth))) else {
        return false
    }
    for (i, buf) in bufs.enumerated() {
        let base = enc.buffers[bufNames[i].0]?.1 ?? 0
        let p = buf.contents().advanced(by: base).assumingMemoryBound(to: Float.self)
        for k in 0..<min(out[i].count, (buf.length - base) / 4) { p[k] = out[i][k] }
    }
    return true
}
