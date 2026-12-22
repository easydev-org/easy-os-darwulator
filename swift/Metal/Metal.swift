@_exported import Foundation
@_exported import CoreGraphics

// =====================================================================
// Metal API surface (Swift) backed by a software rasterizer and a
// Metal -> Vulkan command-translation recorder. The public types follow
// Apple's Metal naming and enum raw values so Swift and Objective-C
// callers compile unchanged.
// =====================================================================

public typealias MTLResourceOptions = UInt
public struct MTLResourceOptionsBox {
    public static let storageModeShared: MTLResourceOptions = 0
    public static let storageModePrivate: MTLResourceOptions = 1 << 1
    public static let storageModeManaged: MTLResourceOptions = 1 << 2
    public static let cpuCacheModeWriteCombined: MTLResourceOptions = 1 << 0
}

public struct MTLSize: Equatable {
    public var width: Int
    public var height: Int
    public var depth: Int
    public init(width: Int, height: Int, depth: Int = 1) { self.width = width; self.height = height; self.depth = depth }
}
public struct MTLOrigin: Equatable {
    public var x: Int; public var y: Int; public var z: Int
    public init(x: Int = 0, y: Int = 0, z: Int = 0) { self.x = x; self.y = y; self.z = z }
}
public struct MTLRegion: Equatable {
    public var origin: MTLOrigin
    public var size: MTLSize
    public init(origin: MTLOrigin, size: MTLSize) { self.origin = origin; self.size = size }
    public static func make2D(x: Int, y: Int, width: Int, height: Int) -> MTLRegion {
        return MTLRegion(origin: MTLOrigin(x: x, y: y, z: 0), size: MTLSize(width: width, height: height, depth: 1))
    }
}
public struct MTLViewport: Equatable {
    public var originX: Double, originY: Double, width: Double, height: Double, znear: Double, zfar: Double
    public init(originX: Double = 0, originY: Double = 0, width: Double, height: Double, znear: Double = 0, zfar: Double = 1) {
        self.originX = originX; self.originY = originY; self.width = width; self.height = height; self.znear = znear; self.zfar = zfar
    }
}
public struct MTLScissorRect: Equatable {
    public var x: Int; public var y: Int; public var width: Int; public var height: Int
    public init(x: Int, y: Int, width: Int, height: Int) { self.x = x; self.y = y; self.width = width; self.height = height }
}
public struct MTLClearColor: Equatable {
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
}
public enum MTLVertexStepFunction: UInt { case constant = 0, perVertex = 1, perInstance = 2 }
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
public enum MTLLoadAction: UInt { case dontCare = 0, load = 1, clear = 2 }
public enum MTLStoreAction: UInt { case dontCare = 0, store = 1, multisampleResolve = 2, storeAndMultisampleResolve = 3 }
public enum MTLBlendFactor: UInt {
    case zero = 0, one = 1, sourceColor = 2, oneMinusSourceColor = 3, sourceAlpha = 4, oneMinusSourceAlpha = 5
    case destinationColor = 6, oneMinusDestinationColor = 7, destinationAlpha = 8, oneMinusDestinationAlpha = 9
    case sourceAlphaSaturated = 10, blendColor = 11, oneMinusBlendColor = 12, blendAlpha = 13, oneMinusBlendAlpha = 14
    case source1Color = 15, oneMinusSource1Color = 16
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
public enum MTLFunctionType: UInt { case vertex = 1, fragment = 2, kernel = 3, visible = 4, intersection = 5 }

public struct _DWShaderInfo {
    public var kind: String          // "vertex" | "fragment" | "kernel"
    public var name: String
    public var source: String
    public var returnComponents: [String] = []   // parsed "return float4(...)" constant
    public var usesVertexColor: Bool = false
    public var usesTexcoord: Bool = false
    public var kernelCalls: [String] = []
}

public final class MTLFunction: NSObject {
    public let name: String
    public let functionType: MTLFunctionType
    public let shaderInfo: _DWShaderInfo
    public init(name: String, type: MTLFunctionType, info: _DWShaderInfo) {
        self.name = name; self.functionType = type; self.shaderInfo = info
        super.init()
    }
    public var label: String? = nil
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
    while i < chars.count {
        let id = readIdent(&i)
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
            i += 1
            var depth = 1
            var body = ""
            while i < chars.count && depth > 0 {
                if chars[i] == "{" { depth += 1 }
                if chars[i] == "}" { depth -= 1; if depth == 0 { i += 1; break } }
                body.append(chars[i]); i += 1
            }
            var info = _DWShaderInfo(kind: kind, name: name, source: body)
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
    public init(width: Int, height: Int, pixelFormat: MTLPixelFormat, usage: MTLTextureUsage = [.shaderRead], label: String = "") {
        self.width = width; self.height = height; self.pixelFormat = pixelFormat
        self.textureType = .type2D; self.usage = usage; self.label = label
        self.storage = [UInt8](repeating: 0, count: max(1, width * height * pixelFormat.bytesPerPixel))
        super.init()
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
public enum MTLSamplerAddressMode: UInt { case clampToEdge = 0, mirrorClampToEdge = 1, repeatMode = 2, mirrorRepeat = 3, clampToZero = 4 }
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
    public override init() { super.init() }
}
public final class MTLRenderPipelineState: NSObject {
    public let descriptor: MTLRenderPipelineDescriptor
    public let label: String
    public init(descriptor: MTLRenderPipelineDescriptor, label: String) {
        self.descriptor = descriptor; self.label = label; super.init()
    }
}

public final class MTLComputePipelineDescriptor: NSObject {
    public var label: String? = nil
    public var computeFunction: MTLFunction? = nil
    public override init() { super.init() }
}
public final class MTLComputePipelineState: NSObject {
    public let descriptor: MTLComputePipelineDescriptor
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
public enum MTLCommandBufferError: UInt { case none = 0, timeout = 1, pageFault = 2, outOfMemory = 3, deviceRemoved = 4, `internal` = 5 }

public final class MTLDeviceInfo {
    public var name: String
    public var registryID: UInt64
    public var supportsFamily: Set<String>
    public init(name: String, registryID: UInt64, families: Set<String>) {
        self.name = name; self.registryID = registryID; self.supportsFamily = families
    }
}

public protocol MTLDevice: AnyObject {
    var name: String { get }
    var eventLog: [String] { get }
    var registryID: UInt64 { get }
    func makeCommandQueue() -> MTLCommandQueue
    func makeBuffer(length: Int, options: MTLResourceOptions) -> MTLBuffer?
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
        guard descriptor.vertexFunction != nil else { throw MTLPipelineError.invalidDescriptor("missing vertex function") }
        guard descriptor.colorAttachments[0].pixelFormat != .invalid else { throw MTLPipelineError.invalidDescriptor("missing color attachment pixel format") }
        eventLog.append("vkCreateGraphicsPipelines")
        return MTLRenderPipelineState(descriptor: descriptor, label: descriptor.label ?? "pipeline")
    }
    public func makeComputePipelineState(descriptor: MTLComputePipelineDescriptor) throws -> MTLComputePipelineState {
        guard descriptor.computeFunction != nil else { throw MTLPipelineError.invalidDescriptor("missing compute function") }
        eventLog.append("vkCreateComputePipelines")
        return MTLComputePipelineState(descriptor: descriptor)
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
            }
        }
        recorder.renderPassBegin(width: w, height: h, clear: ca.clearColor, hasDepth: descriptor.depthAttachment.texture != nil)
    }

    public func setRenderPipelineState(_ state: MTLRenderPipelineState) {
        pipeline = state
        recorder.bindPipeline(state.label)
    }
    public func setVertexBuffer(_ buffer: MTLBuffer?, offset: Int, index: Int) {
        if let buffer { vertexBuffers[index] = (buffer, offset) }
        recorder.bindVertexBuffer(index: index, offset: offset)
    }
    public func setFragmentTexture(_ texture: MTLTexture?, index: Int) {
        if let texture { fragmentTextures[index] = texture }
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
    public func setFragmentBytes(_ bytes: UnsafeRawPointer, length: Int, index: Int) {}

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
        for (ia, ib, ic) in tris {
            let fa = strideUse / 4
            let useColor = frag?.usesVertexColor ?? false
            let colorOff = 4
            func vert(_ idx: Int) -> (Float, Float, Float, Float, Float, Float, Float, Float) {
                let o = idx * fa
                let x = floats[o], y = floats[o + 1]
                if useColor && fa >= colorOff + 4 {
                    return (x, y, floats[o + colorOff], floats[o + colorOff + 1], floats[o + colorOff + 2], floats[o + colorOff + 3], 0, 0)
                }
                return (x, y, 1, 1, 1, 1, 0, 0)
            }
            _rasterTriangle(target, vert(ia), vert(ib), vert(ic), vp: vp, fragment: frag, scissor: scissor)
        }
    }

    public func setVertexBytes(_ bytes: UnsafeRawPointer, length: Int, index: Int) {}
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
                if l == "color.r" || l == "color.x" { return vc.0 }
                if l == "color.g" || l == "color.y" { return vc.1 }
                if l == "color.b" || l == "color.z" { return vc.2 }
                if l == "color.a" || l == "color.w" { return vc.3 }
                return fallback
            }
            r = ev(0, fallback: vc.0); g = ev(1, fallback: vc.1); b = ev(2, fallback: vc.2); a = ev(3, fallback: vc.3)
        }
    }
    func q(_ v: Float) -> UInt8 { return UInt8(max(0, min(255, Int((v * 255).rounded())))) }
    return (q(r), q(g), q(b), q(a))
}

private func _rasterTriangle(_ tex: MTLTexture, _ a: (Float, Float, Float, Float, Float, Float, Float, Float),
                             _ b: (Float, Float, Float, Float, Float, Float, Float, Float),
                             _ c: (Float, Float, Float, Float, Float, Float, Float, Float),
                             vp: MTLViewport, fragment: _DWShaderInfo?, scissor: MTLScissorRect?) {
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
                let col = (fi * a.2 + fj * b.2 + fk * c.2,
                           fi * a.3 + fj * b.3 + fk * c.3,
                           fi * a.4 + fj * b.4 + fk * c.4,
                           fi * a.5 + fj * b.5 + fk * c.5)
                let rgba = _evalFragColor(fragment, col)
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
