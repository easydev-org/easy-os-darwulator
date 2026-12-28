// P27.12: Metal Apple-ABI surface stubs (missing types + members).

import Foundation
import CoreGraphics
import QuartzCore

public protocol MTLAccelerationStructure: Foundation.NSObjectProtocol {
}
public class MTLAccelerationStructureBoundingBoxGeometryDescriptor: NSObject {
    public override init() { super.init() }
}
public protocol MTLAccelerationStructureCommandEncoder: Foundation.NSObjectProtocol {
}
public class MTLAccelerationStructureCurveGeometryDescriptor: NSObject {
    public override init() { super.init() }
}
public class MTLAccelerationStructureDescriptor: NSObject {
    public override init() { super.init() }
}
public class MTLAccelerationStructureGeometryDescriptor: NSObject {
    public override init() { super.init() }
}
public struct MTLAccelerationStructureInstanceDescriptor {
    public init() {}
}
public enum MTLAccelerationStructureInstanceDescriptorType: Int, Hashable {
    case `default`
    case indirect
    case indirectMotion
    case motion
    case userID
}
public struct MTLAccelerationStructureInstanceOptions: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public class MTLAccelerationStructureMotionBoundingBoxGeometryDescriptor: NSObject {
    public override init() { super.init() }
}
public class MTLAccelerationStructureMotionCurveGeometryDescriptor: NSObject {
    public override init() { super.init() }
}
public struct MTLAccelerationStructureMotionInstanceDescriptor {
    public init() {}
}
public class MTLAccelerationStructureMotionTriangleGeometryDescriptor: NSObject {
    public override init() { super.init() }
}
public class MTLAccelerationStructurePassDescriptor: NSObject {
    public override init() { super.init() }
}
public class MTLAccelerationStructurePassSampleBufferAttachmentDescriptor: NSObject {
    public override init() { super.init() }
}
public class MTLAccelerationStructurePassSampleBufferAttachmentDescriptorArray: NSObject {
    public override init() { super.init() }
}
public struct MTLAccelerationStructureRefitOptions: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public struct MTLAccelerationStructureSizes {
    public init() {}
}
public class MTLAccelerationStructureTriangleGeometryDescriptor: NSObject {
    public override init() { super.init() }
}
public struct MTLAccelerationStructureUsage: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public struct MTLAccelerationStructureUserIDInstanceDescriptor {
    public init() {}
}
public protocol MTLAllocation: Foundation.NSObjectProtocol {
}
public class MTLArchitecture: NSObject {
    public override init() { super.init() }
}
public class MTLArgument: NSObject {
    public override init() { super.init() }
}
public typealias MTLArgumentAccess = MTLBindingAccess
public enum MTLArgumentBuffersTier: Int, Hashable {
    case tier1
    case tier2
}
public class MTLArgumentDescriptor: NSObject {
    public override init() { super.init() }
}
public protocol MTLArgumentEncoder: Foundation.NSObjectProtocol {
}
public enum MTLArgumentType: Int, Hashable {
    case buffer
    case imageblock
    case imageblockData
    case instanceAccelerationStructure
    case intersectionFunctionTable
    case primitiveAccelerationStructure
    case sampler
    case texture
    case threadgroupMemory
    case visibleFunctionTable
}
public class MTLArrayType: NSObject {
    public override init() { super.init() }
}
public class MTLAttribute: NSObject {
    public override init() { super.init() }
}
public class MTLAttributeDescriptor: NSObject {
    public override init() { super.init() }
}
public class MTLAttributeDescriptorArray: NSObject {
    public override init() { super.init() }
}
public enum MTLAttributeFormat: Int, Hashable {
    case char
    case char2
    case char2Normalized
    case char3
    case char3Normalized
    case char4
    case char4Normalized
    case charNormalized
    case float
    case float2
    case float3
    case float4
    case floatRG11B10
    case floatRGB9E5
    case half
    case half2
    case half3
    case half4
    case int
    case int1010102Normalized
    case int2
    case int3
    case int4
    case invalid
    case short
    case short2
    case short2Normalized
    case short3
    case short3Normalized
    case short4
    case short4Normalized
    case shortNormalized
    case uchar
    case uchar2
    case uchar2Normalized
    case uchar3
    case uchar3Normalized
    case uchar4
    case uchar4Normalized
    case uchar4Normalized_bgra
    case ucharNormalized
    case uint
    case uint1010102Normalized
    case uint2
    case uint3
    case uint4
    case ushort
    case ushort2
    case ushort2Normalized
    case ushort3
    case ushort3Normalized
    case ushort4
    case ushort4Normalized
    case ushortNormalized
}
public var MTLAttributeStrideStatic: Int { fatalError() }
public typealias MTLAutoreleasedArgument = MTLArgument
public typealias MTLAutoreleasedComputePipelineReflection = MTLComputePipelineReflection
public typealias MTLAutoreleasedRenderPipelineReflection = MTLRenderPipelineReflection
public struct MTLAxisAlignedBoundingBox {
    public var min: MTLPackedFloat3 = MTLPackedFloat3()
    public var max: MTLPackedFloat3 = MTLPackedFloat3()
    public init() {}
    public init(min: MTLPackedFloat3, max: MTLPackedFloat3) { self.min = min; self.max = max }
}
public typealias _MTLAxisAlignedBoundingBox = MTLAxisAlignedBoundingBox
public struct MTLBarrierScope: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public protocol MTLBinaryArchive: Foundation.NSObjectProtocol {
}
public class MTLBinaryArchiveDescriptor: NSObject {
    public override init() { super.init() }
}
public var MTLBinaryArchiveDomain: String { fatalError() }
public struct MTLBinaryArchiveError: Error {
    public enum Code: UInt, Hashable {
        case compilationFailure, internalError, invalidFile, none, unexpectedElement
    }
    private var _code: Code
    public var code: Code { return _code }
    public init() { self._code = .compilationFailure }
    public init(_ code: Code, userInfo: [String: Any] = [:]) { self._code = code }
    public var errorCode: Int { return Int(code.rawValue) }
    public static var errorDomain: String { return "MTLBinaryArchiveErrorDomain" }
    public var errorUserInfo: [String: Any] { return [:] }
    public var localizedDescription: String { return "MTLBinaryArchiveError" }
    public var userInfo: [String: Any] { return [:] }
    public var hashValue: Int { return Int(code.rawValue) }
    public static func == (l: MTLBinaryArchiveError, r: MTLBinaryArchiveError) -> Bool { return l.code == r.code }
    public static func != (l: MTLBinaryArchiveError, r: MTLBinaryArchiveError) -> Bool { return l.code != r.code }
    public func hash(into hasher: inout Hasher) { hasher.combine(code.rawValue) }
    public static func ~= (match: Self, error: any Error) -> Bool { return false }
    public static var compilationFailure: Code { .compilationFailure }
    public static var internalError: Code { .internalError }
    public static var invalidFile: Code { .invalidFile }
    public static var none: Code { .none }
    public static var unexpectedElement: Code { .unexpectedElement }
}
public protocol MTLBinding: Foundation.NSObjectProtocol {
}
public enum MTLBindingAccess: Int, Hashable {
    case readOnly
    case readWrite
    case writeOnly
}
public enum MTLBindingType: Int, Hashable {
    case buffer
    case imageblock
    case imageblockData
    case instanceAccelerationStructure
    case intersectionFunctionTable
    case objectPayload
    case primitiveAccelerationStructure
    case sampler
    case texture
    case threadgroupMemory
    case visibleFunctionTable
}
public struct MTLBlitOption: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public class MTLBlitPassDescriptor: NSObject {
    public override init() { super.init() }
}
public class MTLBlitPassSampleBufferAttachmentDescriptor: NSObject {
    public override init() { super.init() }
}
public class MTLBlitPassSampleBufferAttachmentDescriptorArray: NSObject {
    public override init() { super.init() }
}
public protocol MTLBufferBinding: Foundation.NSObjectProtocol {
}
public class MTLBufferLayoutDescriptor: NSObject {
    public override init() { super.init() }
}
public class MTLBufferLayoutDescriptorArray: NSObject {
    public override init() { super.init() }
}
public var MTLBufferLayoutStrideDynamic: Int { fatalError() }
public enum MTLCPUCacheMode: Int, Hashable {
    case defaultCache
    case writeCombined
}
public class MTLCaptureDescriptor: NSObject {
    public override init() { super.init() }
}
public enum MTLCaptureDestination: Int, Hashable {
    case developerTools
    case gpuTraceDocument
}
public enum MTLCaptureError: Int, Hashable {
    case alreadyCapturing
    case invalidDescriptor
    case notSupported
}
public var MTLCaptureErrorDomain: String { fatalError() }
public class MTLCaptureManager: NSObject {
    public override init() { super.init() }
}
public protocol MTLCaptureScope: Foundation.NSObjectProtocol {
}
public func MTLClearColorMake(_ red: Double, _ green: Double, _ blue: Double, _ alpha: Double) -> MTLClearColor { fatalError() }
public protocol MTLCommandBufferEncoderInfo: Foundation.NSObjectProtocol {
}
public var MTLCommandBufferEncoderInfoErrorKey: String { fatalError() }
public var MTLCommandBufferErrorDomain: String { fatalError() }
public struct MTLCommandBufferErrorOption: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public typealias MTLCommandBufferHandler = (MTLCommandBuffer) -> Void
public protocol MTLCommandEncoder: Foundation.NSObjectProtocol {
}
public enum MTLCommandEncoderErrorState: Int, Hashable {
    case affected
    case completed
    case faulted
    case pending
    case unknown
}
public class MTLCommandQueueDescriptor: NSObject {
    public override init() { super.init() }
}
public struct MTLCommonCounter {
    public init() {}
}
public struct MTLCommonCounterSet {
    public init() {}
}
public enum MTLCompileSymbolVisibility: Int, Hashable {
    case `default`
    case hidden
}
public struct MTLComponentTransform {
    public init() {}
}
public class MTLComputePassDescriptor: NSObject {
    public override init() { super.init() }
}
public class MTLComputePassSampleBufferAttachmentDescriptor: NSObject {
    public override init() { super.init() }
}
public class MTLComputePassSampleBufferAttachmentDescriptorArray: NSObject {
    public override init() { super.init() }
}
public class MTLComputePipelineReflection: NSObject {
    public override init() { super.init() }
}
public typealias MTLCoordinate2D = MTLSamplePosition
public func MTLCoordinate2DMake(_ x: Float, _ y: Float) -> MTLCoordinate2D { fatalError() }
public func MTLCopyAllDevicesWithObserver(handler: @escaping MTLDeviceNotificationHandler) -> (devices: [MTLDevice], observer: NSObject) { fatalError() }
public protocol MTLCounter: Foundation.NSObjectProtocol {
}
public var MTLCounterDontSample: Int { fatalError() }
public var MTLCounterErrorDomain: String { fatalError() }
public var MTLCounterErrorValue: UInt64 { fatalError() }
public struct MTLCounterResultStageUtilization {
    public init() {}
}
public struct MTLCounterResultStatistic {
    public init() {}
}
public struct MTLCounterResultTimestamp {
    public init() {}
}
public protocol MTLCounterSampleBuffer: Foundation.NSObjectProtocol {
}
public class MTLCounterSampleBufferDescriptor: NSObject {
    public override init() { super.init() }
}
public struct MTLCounterSampleBufferError: Error {
    public enum Code: UInt, Hashable {
        case `internal`, invalid, outOfMemory
    }
    private var _code: Code
    public var code: Code { return _code }
    public init() { self._code = .invalid }
    public init(_ code: Code, userInfo: [String: Any] = [:]) { self._code = code }
    public var errorCode: Int { return Int(code.rawValue) }
    public static var errorDomain: String { return "MTLCounterSampleBufferErrorDomain" }
    public var errorUserInfo: [String: Any] { return [:] }
    public var localizedDescription: String { return "MTLCounterSampleBufferError" }
    public var userInfo: [String: Any] { return [:] }
    public var hashValue: Int { return Int(code.rawValue) }
    public static func == (l: MTLCounterSampleBufferError, r: MTLCounterSampleBufferError) -> Bool { return l.code == r.code }
    public static func != (l: MTLCounterSampleBufferError, r: MTLCounterSampleBufferError) -> Bool { return l.code != r.code }
    public func hash(into hasher: inout Hasher) { hasher.combine(code.rawValue) }
    public static func ~= (match: Self, error: any Error) -> Bool { return false }
    public static var `internal`: Code { .`internal` }
    public static var invalid: Code { .invalid }
    public static var outOfMemory: Code { .outOfMemory }
}
public enum MTLCounterSamplingPoint: Int, Hashable {
    case atBlitBoundary
    case atDispatchBoundary
    case atDrawBoundary
    case atStageBoundary
    case atTileDispatchBoundary
}
public protocol MTLCounterSet: Foundation.NSObjectProtocol {
}
public enum MTLCurveBasis: Int, Hashable {
    case bSpline
    case bezier
    case catmullRom
    case linear
}
public enum MTLCurveEndCaps: Int, Hashable {
    case disk
    case none
    case sphere
}
public enum MTLCurveType: Int, Hashable {
    case flat
    case round
}
public enum MTLDataType: Int, Hashable {
    case array
    case bfloat
    case bfloat2
    case bfloat3
    case bfloat4
    case bool
    case bool2
    case bool3
    case bool4
    case char
    case char2
    case char3
    case char4
    case computePipeline
    case float
    case float2
    case float2x2
    case float2x3
    case float2x4
    case float3
    case float3x2
    case float3x3
    case float3x4
    case float4
    case float4x2
    case float4x3
    case float4x4
    case half
    case half2
    case half2x2
    case half2x3
    case half2x4
    case half3
    case half3x2
    case half3x3
    case half3x4
    case half4
    case half4x2
    case half4x3
    case half4x4
    case indirectCommandBuffer
    case instanceAccelerationStructure
    case int
    case int2
    case int3
    case int4
    case intersectionFunctionTable
    case long
    case long2
    case long3
    case long4
    case none
    case pointer
    case primitiveAccelerationStructure
    case r16Snorm
    case r16Unorm
    case r8Snorm
    case r8Unorm
    case renderPipeline
    case rg11b10Float
    case rg16Snorm
    case rg16Unorm
    case rg8Snorm
    case rg8Unorm
    case rgb10a2Unorm
    case rgb9e5Float
    case rgba16Snorm
    case rgba16Unorm
    case rgba8Snorm
    case rgba8Unorm
    case rgba8Unorm_srgb
    case sampler
    case short
    case short2
    case short3
    case short4
    case `struct`
    case texture
    case uchar
    case uchar2
    case uchar3
    case uchar4
    case uint
    case uint2
    case uint3
    case uint4
    case ulong
    case ulong2
    case ulong3
    case ulong4
    case ushort
    case ushort2
    case ushort3
    case ushort4
    case visibleFunctionTable
}
public enum MTLDepthClipMode: Int, Hashable {
    case clamp
    case clip
}
public enum MTLDeviceLocation: Int, Hashable {
    case builtIn
    case external
    case slot
    case unspecified
}
public typealias MTLDeviceNotificationHandler = (MTLDevice, MTLDeviceNotificationName) -> Void
public struct MTLDeviceNotificationName {
    public init() {}
}
public struct MTLDispatchThreadgroupsIndirectArguments {
    public init() {}
}
public enum MTLDispatchType: Int, Hashable {
    case concurrent
    case serial
}
public struct MTLDrawIndexedPrimitivesIndirectArguments {
    public init() {}
}
public struct MTLDrawPatchIndirectArguments {
    public init() {}
}
public struct MTLDrawPrimitivesIndirectArguments {
    public init() {}
}
public protocol MTLDrawable: Foundation.NSObjectProtocol {
}
public typealias MTLDrawablePresentedHandler = (MTLDrawable) -> Void
public protocol MTLDynamicLibrary: Foundation.NSObjectProtocol {
}
public var MTLDynamicLibraryDomain: String { fatalError() }
public struct MTLDynamicLibraryError: Error {
    public enum Code: UInt, Hashable {
        case compilationFailure, dependencyLoadFailure, invalidFile, none, unresolvedInstallName, unsupported
    }
    private var _code: Code
    public var code: Code { return _code }
    public init() { self._code = .compilationFailure }
    public init(_ code: Code, userInfo: [String: Any] = [:]) { self._code = code }
    public var errorCode: Int { return Int(code.rawValue) }
    public static var errorDomain: String { return "MTLDynamicLibraryErrorDomain" }
    public var errorUserInfo: [String: Any] { return [:] }
    public var localizedDescription: String { return "MTLDynamicLibraryError" }
    public var userInfo: [String: Any] { return [:] }
    public var hashValue: Int { return Int(code.rawValue) }
    public static func == (l: MTLDynamicLibraryError, r: MTLDynamicLibraryError) -> Bool { return l.code == r.code }
    public static func != (l: MTLDynamicLibraryError, r: MTLDynamicLibraryError) -> Bool { return l.code != r.code }
    public func hash(into hasher: inout Hasher) { hasher.combine(code.rawValue) }
    public static func ~= (match: Self, error: any Error) -> Bool { return false }
    public static var compilationFailure: Code { .compilationFailure }
    public static var dependencyLoadFailure: Code { .dependencyLoadFailure }
    public static var invalidFile: Code { .invalidFile }
    public static var none: Code { .none }
    public static var unresolvedInstallName: Code { .unresolvedInstallName }
    public static var unsupported: Code { .unsupported }
}
public protocol MTLEvent: Foundation.NSObjectProtocol {
}
public enum MTLFeatureSet: Int, Hashable {
    case macOS_GPUFamily1_v1
    case macOS_GPUFamily1_v2
    case macOS_GPUFamily1_v3
    case macOS_GPUFamily1_v4
    case macOS_GPUFamily2_v1
    case macOS_ReadWriteTextureTier2
}
public protocol MTLFence: Foundation.NSObjectProtocol {
}
public class MTLFunctionConstantValues: NSObject {
    public override init() { super.init() }
}
public class MTLFunctionDescriptor: NSObject {
    public override init() { super.init() }
}
public protocol MTLFunctionHandle: Foundation.NSObjectProtocol {
}
public protocol MTLFunctionLog: Foundation.NSObjectProtocol {
}
public protocol MTLFunctionLogDebugLocation: Foundation.NSObjectProtocol {
}
public enum MTLFunctionLogType: Int, Hashable {
    case validation
}
public struct MTLFunctionOptions: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public protocol MTLFunctionStitchingAttribute: Foundation.NSObjectProtocol {
}
public class MTLFunctionStitchingAttributeAlwaysInline: NSObject {
    public override init() { super.init() }
}
public class MTLFunctionStitchingFunctionNode: NSObject {
    public override init() { super.init() }
}
public class MTLFunctionStitchingGraph: NSObject {
    public override init() { super.init() }
}
public class MTLFunctionStitchingInputNode: NSObject {
    public override init() { super.init() }
}
public protocol MTLFunctionStitchingNode: Foundation.NSObjectProtocol {
}
public enum MTLGPUFamily: Int, Hashable {
    case apple1
    case apple2
    case apple3
    case apple4
    case apple5
    case apple6
    case apple7
    case apple8
    case apple9
    case common1
    case common2
    case common3
    case mac1
    case mac2
    case macCatalyst1
    case macCatalyst2
    case metal3
}
public enum MTLHazardTrackingMode: Int, Hashable {
    case `default`
    case tracked
    case untracked
}
public protocol MTLHeap: Foundation.NSObjectProtocol {
}
public class MTLHeapDescriptor: NSObject {
    public override init() { super.init() }
}
public enum MTLHeapType: Int, Hashable {
    case automatic
    case placement
    case sparse
}
public protocol MTLIOCommandBuffer: Foundation.NSObjectProtocol {
}
public typealias MTLIOCommandBufferHandler = (MTLIOCommandBuffer) -> Void
public protocol MTLIOCommandQueue: Foundation.NSObjectProtocol {
}
public class MTLIOCommandQueueDescriptor: NSObject {
    public override init() { super.init() }
}
public enum MTLIOCommandQueueType: Int, Hashable {
    case concurrent
    case serial
}
public typealias MTLIOCompressionContext = UnsafeMutableRawPointer
public func MTLIOCompressionContextAppendData(_ context: MTLIOCompressionContext, _ data: UnsafeRawPointer, _ size: Int) { fatalError() }
public func MTLIOCompressionContextDefaultChunkSize() -> Int { fatalError() }
public enum MTLIOCompressionMethod: Int, Hashable {
    case lz4
    case lzBitmap
    case lzfse
    case lzma
    case zlib
}
public enum MTLIOCompressionStatus: Int, Hashable {
    case complete
    case error
}
public func MTLIOCreateCompressionContext(_ path: String, _ type: MTLIOCompressionMethod, _ chunkSize: Int) -> MTLIOCompressionContext? { fatalError() }
public struct MTLIOError: Error {
    public enum Code: UInt, Hashable {
        case `internal`, urlInvalid
    }
    private var _code: Code
    public var code: Code { return _code }
    public init() { self._code = .urlInvalid }
    public init(_ code: Code, userInfo: [String: Any] = [:]) { self._code = code }
    public var errorCode: Int { return Int(code.rawValue) }
    public static var errorDomain: String { return "MTLIOErrorDomain" }
    public var errorUserInfo: [String: Any] { return [:] }
    public var localizedDescription: String { return "MTLIOError" }
    public var userInfo: [String: Any] { return [:] }
    public var hashValue: Int { return Int(code.rawValue) }
    public static func == (l: MTLIOError, r: MTLIOError) -> Bool { return l.code == r.code }
    public static func != (l: MTLIOError, r: MTLIOError) -> Bool { return l.code != r.code }
    public func hash(into hasher: inout Hasher) { hasher.combine(code.rawValue) }
    public static func ~= (match: Self, error: any Error) -> Bool { return false }
    public static var `internal`: Code { .`internal` }
    public static var urlInvalid: Code { .urlInvalid }
}
public var MTLIOErrorDomain: String { fatalError() }
public protocol MTLIOFileHandle: Foundation.NSObjectProtocol {
}
public func MTLIOFlushAndDestroyCompressionContext(_ context: MTLIOCompressionContext) -> MTLIOCompressionStatus { fatalError() }
public enum MTLIOPriority: Int, Hashable {
    case high
    case low
    case normal
}
public protocol MTLIOScratchBuffer: Foundation.NSObjectProtocol {
}
public protocol MTLIOScratchBufferAllocator: Foundation.NSObjectProtocol {
}
public enum MTLIOStatus: Int, Hashable {
    case cancelled
    case complete
    case error
    case pending
}
public struct MTLIndirectAccelerationStructureInstanceDescriptor {
    public init() {}
}
public struct MTLIndirectAccelerationStructureMotionInstanceDescriptor {
    public init() {}
}
public protocol MTLIndirectCommandBuffer: Foundation.NSObjectProtocol {
}
public class MTLIndirectCommandBufferDescriptor: NSObject {
    public override init() { super.init() }
}
public struct MTLIndirectCommandBufferExecutionRange {
    public init() {}
}
public func MTLIndirectCommandBufferExecutionRangeMake(_ location: UInt32, _ length: UInt32) -> MTLIndirectCommandBufferExecutionRange { fatalError() }
public struct MTLIndirectCommandType: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public protocol MTLIndirectComputeCommand: Foundation.NSObjectProtocol {
}
public class MTLIndirectInstanceAccelerationStructureDescriptor: NSObject {
    public override init() { super.init() }
}
public protocol MTLIndirectRenderCommand: Foundation.NSObjectProtocol {
}
public class MTLInstanceAccelerationStructureDescriptor: NSObject {
    public override init() { super.init() }
}
public class MTLIntersectionFunctionDescriptor: NSObject {
    public override init() { super.init() }
}
public struct MTLIntersectionFunctionSignature: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public protocol MTLIntersectionFunctionTable: Foundation.NSObjectProtocol {
}
public class MTLIntersectionFunctionTableDescriptor: NSObject {
    public override init() { super.init() }
}
public enum MTLLanguageVersion: Int, Hashable {
    case version1_1
    case version1_2
    case version2_0
    case version2_1
    case version2_2
    case version2_3
    case version2_4
    case version3_0
    case version3_1
    case version3_2
}
public struct MTLLibraryError: Error {
    public enum Code: UInt, Hashable {
        case compileFailure, compileWarning, fileNotFound, functionNotFound, `internal`, unsupported
    }
    private var _code: Code
    public var code: Code { return _code }
    public init() { self._code = .compileFailure }
    public init(_ code: Code, userInfo: [String: Any] = [:]) { self._code = code }
    public var errorCode: Int { return Int(code.rawValue) }
    public static var errorDomain: String { return "MTLLibraryErrorDomain" }
    public var errorUserInfo: [String: Any] { return [:] }
    public var localizedDescription: String { return "MTLLibraryError" }
    public var userInfo: [String: Any] { return [:] }
    public var hashValue: Int { return Int(code.rawValue) }
    public static func == (l: MTLLibraryError, r: MTLLibraryError) -> Bool { return l.code == r.code }
    public static func != (l: MTLLibraryError, r: MTLLibraryError) -> Bool { return l.code != r.code }
    public func hash(into hasher: inout Hasher) { hasher.combine(code.rawValue) }
    public static func ~= (match: Self, error: any Error) -> Bool { return false }
    public static var compileFailure: Code { .compileFailure }
    public static var compileWarning: Code { .compileWarning }
    public static var fileNotFound: Code { .fileNotFound }
    public static var functionNotFound: Code { .functionNotFound }
    public static var `internal`: Code { .`internal` }
    public static var unsupported: Code { .unsupported }
}
public var MTLLibraryErrorDomain: String { fatalError() }
public enum MTLLibraryOptimizationLevel: Int, Hashable {
    case `default`
    case size
}
public enum MTLLibraryType: Int, Hashable {
    case dynamic
    case executable
}
public class MTLLinkedFunctions: NSObject {
    public override init() { super.init() }
}
public struct MTLLogContainer: Sequence {
    public struct Iterator: IteratorProtocol {
        public typealias Element = MTLFunctionLog
        public mutating func next() -> MTLFunctionLog? { return nil }
    }
    public init() {}
    public func makeIterator() -> Iterator { return Iterator() }
}
public enum MTLLogLevel: Int, Hashable {
    case debug
    case error
    case fault
    case info
    case notice
    case undefined
}
public protocol MTLLogState: Foundation.NSObjectProtocol {
}
public class MTLLogStateDescriptor: NSObject {
    public override init() { super.init() }
}
public enum MTLLogStateError: Int, Hashable {
    case invalid
    case invalidSize
}
public var MTLLogStateErrorDomain: String { fatalError() }
public struct MTLMapIndirectArguments {
    public init() {}
}
public enum MTLMathFloatingPointFunctions: Int, Hashable {
    case fast
    case precise
}
public enum MTLMathMode: Int, Hashable {
    case fast
    case relaxed
    case safe
}
public enum MTLMatrixLayout: Int, Hashable {
    case columnMajor
    case rowMajor
}
public class MTLMeshRenderPipelineDescriptor: NSObject {
    public override init() { super.init() }
}
public enum MTLMotionBorderMode: Int, Hashable {
    case clamp
    case vanish
}
public class MTLMotionKeyframeData: NSObject {
    public override init() { super.init() }
}
public enum MTLMultisampleDepthResolveFilter: Int, Hashable {
    case max
    case min
    case sample0
}
public enum MTLMultisampleStencilResolveFilter: Int, Hashable {
    case depthResolvedSample
    case sample0
}
public enum MTLMutability: Int, Hashable {
    case `default`
    case immutable
    case mutable
}
public typealias MTLNewComputePipelineStateCompletionHandler = ((MTLComputePipelineState)?, (any Error)?) -> Void
public typealias MTLNewComputePipelineStateWithReflectionCompletionHandler = ((MTLComputePipelineState)?, MTLComputePipelineReflection?, (any Error)?) -> Void
public typealias MTLNewLibraryCompletionHandler = ((MTLLibrary)?, (any Error)?) -> Void
public typealias MTLNewRenderPipelineStateCompletionHandler = ((MTLRenderPipelineState)?, (any Error)?) -> Void
public typealias MTLNewRenderPipelineStateWithReflectionCompletionHandler = ((MTLRenderPipelineState)?, MTLRenderPipelineReflection?, (any Error)?) -> Void
public protocol MTLObjectPayloadBinding: Foundation.NSObjectProtocol {
}
public func MTLOriginMake(_ x: Int, _ y: Int, _ z: Int) -> MTLOrigin { fatalError() }
public struct MTLPackedFloat3 {
    public struct __Unnamed_union___Anonymous_field0 {
        public struct __Unnamed_struct___Anonymous_field0 { public var x: Float = 0; public var y: Float = 0; public var z: Float = 0; public init() {} }
        public var __Anonymous_field0: __Unnamed_struct___Anonymous_field0 = __Unnamed_struct___Anonymous_field0()
        public init() {}
    }
    public var __Anonymous_field0: __Unnamed_union___Anonymous_field0 { get { return __Unnamed_union___Anonymous_field0() } set {} }
    public init(_ __Anonymous_field0: __Unnamed_union___Anonymous_field0) { self.init() }
    public var x: Float = 0
    public var y: Float = 0
    public var z: Float = 0
    public var elements: (Float, Float, Float) { get { (x, y, z) } set { x = newValue.0; y = newValue.1; z = newValue.2 } }
    public init() {}
    public init(x: Float, y: Float, z: Float) { self.x = x; self.y = y; self.z = z }
    public init(elements: (Float, Float, Float)) { self.x = elements.0; self.y = elements.1; self.z = elements.2 }
}
public typealias _MTLPackedFloat3 = MTLPackedFloat3
public func MTLPackedFloat3Make(_ x: Float, _ y: Float, _ z: Float) -> MTLPackedFloat3 { fatalError() }
public struct MTLPackedFloat4x3 {
    public var columns: (MTLPackedFloat3, MTLPackedFloat3, MTLPackedFloat3, MTLPackedFloat3) = (MTLPackedFloat3(), MTLPackedFloat3(), MTLPackedFloat3(), MTLPackedFloat3())
    public init() {}
    public init(columns: (MTLPackedFloat3, MTLPackedFloat3, MTLPackedFloat3, MTLPackedFloat3)) { self.columns = columns }
}
public typealias _MTLPackedFloat4x3 = MTLPackedFloat4x3
public struct MTLPackedFloatQuaternion {
    public init() {}
}
public protocol MTLParallelRenderCommandEncoder: Foundation.NSObjectProtocol {
}
public enum MTLPatchType: Int, Hashable {
    case none
    case quad
    case triangle
}
public class MTLPipelineBufferDescriptor: NSObject {
    public override init() { super.init() }
}
public class MTLPipelineBufferDescriptorArray: NSObject {
    public override init() { super.init() }
}
public struct MTLPipelineOption: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public class MTLPointerType: NSObject {
    public override init() { super.init() }
}
public class MTLPrimitiveAccelerationStructureDescriptor: NSObject {
    public override init() { super.init() }
}
public enum MTLPrimitiveTopologyClass: Int, Hashable {
    case line
    case point
    case triangle
    case unspecified
}
public enum MTLPurgeableState: Int, Hashable {
    case empty
    case keepCurrent
    case nonVolatile
    case volatile
}
public struct MTLQuadTessellationFactorsHalf {
    public init() {}
}
public class MTLRasterizationRateLayerArray: NSObject {
    public override init() { super.init() }
}
public class MTLRasterizationRateLayerDescriptor: NSObject {
    public override init() { super.init() }
}
public protocol MTLRasterizationRateMap: Foundation.NSObjectProtocol {
}
public class MTLRasterizationRateMapDescriptor: NSObject {
    public override init() { super.init() }
}
public class MTLRasterizationRateSampleArray: NSObject {
    public override init() { super.init() }
}
public enum MTLReadWriteTextureTier: Int, Hashable {
    case tier1
    case tier2
    case tierNone
}
public func MTLRegionMake1D(_ x: Int, _ width: Int) -> MTLRegion { fatalError() }
public func MTLRegionMake2D(_ x: Int, _ y: Int, _ width: Int, _ height: Int) -> MTLRegion { fatalError() }
public func MTLRegionMake3D(_ x: Int, _ y: Int, _ z: Int, _ width: Int, _ height: Int, _ depth: Int) -> MTLRegion { fatalError() }
public class MTLRenderPassSampleBufferAttachmentDescriptor: NSObject {
    public override init() { super.init() }
}
public class MTLRenderPassSampleBufferAttachmentDescriptorArray: NSObject {
    public override init() { super.init() }
}
public class MTLRenderPipelineFunctionsDescriptor: NSObject {
    public override init() { super.init() }
}
public class MTLRenderPipelineReflection: NSObject {
    public override init() { super.init() }
}
public struct MTLRenderStages: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public protocol MTLResidencySet: Foundation.NSObjectProtocol {
}
public class MTLResidencySetDescriptor: NSObject {
    public override init() { super.init() }
}
public protocol MTLResource: Foundation.NSObjectProtocol {
}
public var MTLResourceCPUCacheModeMask: UInt { fatalError() }
public var MTLResourceCPUCacheModeShift: Int32 { fatalError() }
public var MTLResourceHazardTrackingModeMask: UInt { fatalError() }
public var MTLResourceHazardTrackingModeShift: Int32 { fatalError() }
public struct MTLResourceID {
    public init() {}
}
public protocol MTLResourceStateCommandEncoder: Foundation.NSObjectProtocol {
}
public class MTLResourceStatePassDescriptor: NSObject {
    public override init() { super.init() }
}
public class MTLResourceStatePassSampleBufferAttachmentDescriptor: NSObject {
    public override init() { super.init() }
}
public class MTLResourceStatePassSampleBufferAttachmentDescriptorArray: NSObject {
    public override init() { super.init() }
}
public var MTLResourceStorageModeMask: UInt { fatalError() }
public var MTLResourceStorageModeShift: Int32 { fatalError() }
public struct MTLResourceUsage: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public struct MTLSamplePosition {
    public init() {}
}
public func MTLSamplePositionMake(_ x: Float, _ y: Float) -> MTLSamplePosition { fatalError() }
public enum MTLSamplerBorderColor: Int, Hashable {
    case opaqueBlack
    case opaqueWhite
    case transparentBlack
}
public enum MTLShaderValidation: Int, Hashable {
    case `default`
    case disabled
    case enabled
}
public protocol MTLSharedEvent: Foundation.NSObjectProtocol {
}
public class MTLSharedEventHandle: NSObject {
    public override init() { super.init() }
    public convenience init?(coder: NSCoder) { self.init() }
}
public class MTLSharedEventListener: NSObject {
    public override init() { super.init() }
}
public typealias MTLSharedEventNotificationBlock = (MTLSharedEvent, UInt64) -> Void
public class MTLSharedTextureHandle: NSObject {
    public override init() { super.init() }
    public convenience init?(coder: NSCoder) { self.init() }
}
public struct MTLSizeAndAlign {
    public init() {}
}
public func MTLSizeMake(_ width: Int, _ height: Int, _ depth: Int) -> MTLSize { fatalError() }
public enum MTLSparsePageSize: Int, Hashable {
    case size16
    case size256
    case size64
}
public enum MTLSparseTextureMappingMode: Int, Hashable {
    case map
    case unmap
}
public enum MTLSparseTextureRegionAlignmentMode: Int, Hashable {
    case inward
    case outward
}
public struct MTLStageInRegionIndirectArguments {
    public init() {}
}
public class MTLStageInputOutputDescriptor: NSObject {
    public override init() { super.init() }
}
public enum MTLStencilOperation: Int, Hashable {
    case decrementClamp
    case decrementWrap
    case incrementClamp
    case incrementWrap
    case invert
    case keep
    case replace
    case zero
}
public enum MTLStepFunction: Int, Hashable {
    case constant
    case perInstance
    case perPatch
    case perPatchControlPoint
    case perVertex
    case threadPositionInGridX
    case threadPositionInGridXIndexed
    case threadPositionInGridY
    case threadPositionInGridYIndexed
}
public class MTLStitchedLibraryDescriptor: NSObject {
    public override init() { super.init() }
}
public struct MTLStitchedLibraryOptions: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public struct MTLStoreActionOptions: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public class MTLStructMember: NSObject {
    public override init() { super.init() }
}
public class MTLStructType: NSObject {
    public override init() { super.init() }
}
public enum MTLTessellationControlPointIndexType: Int, Hashable {
    case none
    case uint16
    case uint32
}
public enum MTLTessellationFactorFormat: Int, Hashable {
    case half
}
public enum MTLTessellationFactorStepFunction: Int, Hashable {
    case constant
    case perInstance
    case perPatch
    case perPatchAndPerInstance
}
public enum MTLTessellationPartitionMode: Int, Hashable {
    case fractionalEven
    case fractionalOdd
    case integer
    case pow2
}
public protocol MTLTextureBinding: Foundation.NSObjectProtocol {
}
public enum MTLTextureCompressionType: Int, Hashable {
    case lossless
    case lossy
}
public class MTLTextureReferenceType: NSObject {
    public override init() { super.init() }
}
public enum MTLTextureSwizzle: Int, Hashable {
    case alpha
    case blue
    case green
    case one
    case red
    case zero
}
public struct MTLTextureSwizzleChannels {
    public init() {}
}
public protocol MTLThreadgroupBinding: Foundation.NSObjectProtocol {
}
public class MTLTileRenderPipelineColorAttachmentDescriptor: NSObject {
    public override init() { super.init() }
}
public class MTLTileRenderPipelineColorAttachmentDescriptorArray: NSObject {
    public override init() { super.init() }
}
public class MTLTileRenderPipelineDescriptor: NSObject {
    public override init() { super.init() }
}
public typealias MTLTimestamp = UInt64
public enum MTLTransformType: Int, Hashable {
    case component
    case packedFloat4x3
}
public enum MTLTriangleFillMode: Int, Hashable {
    case fill
    case lines
}
public struct MTLTriangleTessellationFactorsHalf {
    public init() {}
}
public class MTLType: NSObject {
    public override init() { super.init() }
}
public struct MTLVertexAmplificationViewMapping {
    public init() {}
}
public class MTLVertexAttribute: NSObject {
    public override init() { super.init() }
}
public enum MTLVisibilityResultMode: Int, Hashable {
    case boolean
    case counting
    case disabled
}
public protocol MTLVisibleFunctionTable: Foundation.NSObjectProtocol {
}
public class MTLVisibleFunctionTableDescriptor: NSObject {
    public override init() { super.init() }
}
public struct NSDeviceCertification {
    public init() {}
}
public struct NSProcessPerformanceProfile {
    public init() {}
}
public extension MTLAccelerationStructure {
    var gpuResourceID: MTLResourceID { fatalError() }
}
public extension MTLAccelerationStructure {
    var size: Int { fatalError() }
}
public extension MTLAccelerationStructureBoundingBoxGeometryDescriptor {
    var boundingBoxBuffer: (MTLBuffer)? { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureBoundingBoxGeometryDescriptor {
    var boundingBoxBufferOffset: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureBoundingBoxGeometryDescriptor {
    var boundingBoxCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureBoundingBoxGeometryDescriptor {
    var boundingBoxStride: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureCommandEncoder {
    func build(accelerationStructure: MTLAccelerationStructure, descriptor: MTLAccelerationStructureDescriptor, scratchBuffer: MTLBuffer, scratchBufferOffset: Int) { fatalError() }
}
public extension MTLAccelerationStructureCommandEncoder {
    func copy(sourceAccelerationStructure: MTLAccelerationStructure, destinationAccelerationStructure: MTLAccelerationStructure) { fatalError() }
}
public extension MTLAccelerationStructureCommandEncoder {
    func copyAndCompact(sourceAccelerationStructure: MTLAccelerationStructure, destinationAccelerationStructure: MTLAccelerationStructure) { fatalError() }
}
public extension MTLAccelerationStructureCommandEncoder {
    func refit(sourceAccelerationStructure: MTLAccelerationStructure, descriptor: MTLAccelerationStructureDescriptor, destinationAccelerationStructure: (MTLAccelerationStructure)?, scratchBuffer: (MTLBuffer)?, scratchBufferOffset: Int) { fatalError() }
}
public extension MTLAccelerationStructureCommandEncoder {
    func refit(sourceAccelerationStructure: MTLAccelerationStructure, descriptor: MTLAccelerationStructureDescriptor, destinationAccelerationStructure: (MTLAccelerationStructure)?, scratchBuffer: (MTLBuffer)?, scratchBufferOffset: Int, options: MTLAccelerationStructureRefitOptions ) { fatalError() }
}
public extension MTLAccelerationStructureCommandEncoder {
    func sampleCounters(sampleBuffer: MTLCounterSampleBuffer, sampleIndex: Int, barrier: Bool) { fatalError() }
}
public extension MTLAccelerationStructureCommandEncoder {
    func updateFence(_ fence: MTLFence) { fatalError() }
}
public extension MTLAccelerationStructureCommandEncoder {
    func useHeap(_ heap: MTLHeap) { fatalError() }
}
public extension MTLAccelerationStructureCommandEncoder {
    func useHeaps(_ heaps: [MTLHeap]) { fatalError() }
}
public extension MTLAccelerationStructureCommandEncoder {
    func useResource(_ resource: MTLResource, usage: MTLResourceUsage) { fatalError() }
}
public extension MTLAccelerationStructureCommandEncoder {
    func useResources(_ resources: [MTLResource], usage: MTLResourceUsage) { fatalError() }
}
public extension MTLAccelerationStructureCommandEncoder {
    func waitForFence(_ fence: MTLFence) { fatalError() }
}
public extension MTLAccelerationStructureCommandEncoder {
    func writeCompactedSize(accelerationStructure: MTLAccelerationStructure, buffer: MTLBuffer, offset: Int) { fatalError() }
}
public extension MTLAccelerationStructureCommandEncoder {
    func writeCompactedSize(accelerationStructure: MTLAccelerationStructure, buffer: MTLBuffer, offset: Int, sizeDataType: MTLDataType) { fatalError() }
}
public extension MTLAccelerationStructureCurveGeometryDescriptor {
    var controlPointBuffer: (MTLBuffer)? { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureCurveGeometryDescriptor {
    var controlPointBufferOffset: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureCurveGeometryDescriptor {
    var controlPointCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureCurveGeometryDescriptor {
    var controlPointFormat: MTLAttributeFormat { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureCurveGeometryDescriptor {
    var controlPointStride: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureCurveGeometryDescriptor {
    var curveBasis: MTLCurveBasis { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureCurveGeometryDescriptor {
    var curveEndCaps: MTLCurveEndCaps { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureCurveGeometryDescriptor {
    var curveType: MTLCurveType { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureCurveGeometryDescriptor {
    var indexBuffer: (MTLBuffer)? { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureCurveGeometryDescriptor {
    var indexBufferOffset: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureCurveGeometryDescriptor {
    var indexType: MTLIndexType { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureCurveGeometryDescriptor {
    var radiusBuffer: (MTLBuffer)? { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureCurveGeometryDescriptor {
    var radiusBufferOffset: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureCurveGeometryDescriptor {
    var radiusFormat: MTLAttributeFormat { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureCurveGeometryDescriptor {
    var radiusStride: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureCurveGeometryDescriptor {
    var segmentControlPointCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureCurveGeometryDescriptor {
    var segmentCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureDescriptor {
    var usage: MTLAccelerationStructureUsage { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureGeometryDescriptor {
    var allowDuplicateIntersectionFunctionInvocation: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureGeometryDescriptor {
    var intersectionFunctionTableOffset: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureGeometryDescriptor {
    var label: String? { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureGeometryDescriptor {
    var opaque: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureGeometryDescriptor {
    var primitiveDataBuffer: (MTLBuffer)? { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureGeometryDescriptor {
    var primitiveDataBufferOffset: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureGeometryDescriptor {
    var primitiveDataElementSize: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureGeometryDescriptor {
    var primitiveDataStride: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureInstanceDescriptor {
    var accelerationStructureIndex: UInt32 { fatalError() }
}
public extension MTLAccelerationStructureInstanceDescriptor {
    var intersectionFunctionTableOffset: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureInstanceDescriptor {
    var mask: UInt32 { fatalError() }
}
public extension MTLAccelerationStructureInstanceDescriptor {
    var options: MTLAccelerationStructureInstanceOptions { fatalError() }
}
public extension MTLAccelerationStructureInstanceDescriptor {
    var transformationMatrix: MTLPackedFloat4x3 { fatalError() }
}
public extension MTLAccelerationStructureInstanceDescriptorType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLAccelerationStructureInstanceDescriptorType {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLAccelerationStructureInstanceDescriptorType {
    var hashValue: Int { fatalError() }
}
public extension MTLAccelerationStructureInstanceOptions {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLAccelerationStructureInstanceOptions {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension MTLAccelerationStructureInstanceOptions {
    static var disableTriangleCulling: MTLAccelerationStructureInstanceOptions { fatalError() }
}
public extension MTLAccelerationStructureInstanceOptions {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension MTLAccelerationStructureInstanceOptions {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension MTLAccelerationStructureInstanceOptions {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension MTLAccelerationStructureInstanceOptions {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension MTLAccelerationStructureInstanceOptions {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension MTLAccelerationStructureInstanceOptions {
    var isEmpty: Bool { fatalError() }
}
public extension MTLAccelerationStructureInstanceOptions {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLAccelerationStructureInstanceOptions {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLAccelerationStructureInstanceOptions {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLAccelerationStructureInstanceOptions {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLAccelerationStructureInstanceOptions {
    static var nonOpaque: MTLAccelerationStructureInstanceOptions { fatalError() }
}
public extension MTLAccelerationStructureInstanceOptions {
    static var opaque: MTLAccelerationStructureInstanceOptions { fatalError() }
}
public extension MTLAccelerationStructureInstanceOptions {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension MTLAccelerationStructureInstanceOptions {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension MTLAccelerationStructureInstanceOptions {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension MTLAccelerationStructureInstanceOptions {
    static var triangleFrontFacingWindingCounterClockwise: MTLAccelerationStructureInstanceOptions { fatalError() }
}
public extension MTLAccelerationStructureInstanceOptions {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension MTLAccelerationStructureMotionBoundingBoxGeometryDescriptor {
    var boundingBoxBuffers: [MTLMotionKeyframeData] { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionBoundingBoxGeometryDescriptor {
    var boundingBoxCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionBoundingBoxGeometryDescriptor {
    var boundingBoxStride: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionCurveGeometryDescriptor {
    var controlPointBuffers: [MTLMotionKeyframeData] { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionCurveGeometryDescriptor {
    var controlPointCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionCurveGeometryDescriptor {
    var controlPointFormat: MTLAttributeFormat { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionCurveGeometryDescriptor {
    var controlPointStride: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionCurveGeometryDescriptor {
    var curveBasis: MTLCurveBasis { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionCurveGeometryDescriptor {
    var curveEndCaps: MTLCurveEndCaps { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionCurveGeometryDescriptor {
    var curveType: MTLCurveType { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionCurveGeometryDescriptor {
    var indexBuffer: (MTLBuffer)? { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionCurveGeometryDescriptor {
    var indexBufferOffset: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionCurveGeometryDescriptor {
    var indexType: MTLIndexType { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionCurveGeometryDescriptor {
    var radiusBuffers: [MTLMotionKeyframeData] { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionCurveGeometryDescriptor {
    var radiusFormat: MTLAttributeFormat { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionCurveGeometryDescriptor {
    var radiusStride: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionCurveGeometryDescriptor {
    var segmentControlPointCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionCurveGeometryDescriptor {
    var segmentCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionInstanceDescriptor {
    var accelerationStructureIndex: UInt32 { fatalError() }
}
public extension MTLAccelerationStructureMotionInstanceDescriptor {
    var intersectionFunctionTableOffset: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionInstanceDescriptor {
    var mask: UInt32 { fatalError() }
}
public extension MTLAccelerationStructureMotionInstanceDescriptor {
    var motionEndBorderMode: MTLMotionBorderMode { fatalError() }
}
public extension MTLAccelerationStructureMotionInstanceDescriptor {
    var motionEndTime: Float { fatalError() }
}
public extension MTLAccelerationStructureMotionInstanceDescriptor {
    var motionStartBorderMode: MTLMotionBorderMode { fatalError() }
}
public extension MTLAccelerationStructureMotionInstanceDescriptor {
    var motionStartTime: Float { fatalError() }
}
public extension MTLAccelerationStructureMotionInstanceDescriptor {
    var motionTransformsCount: UInt32 { fatalError() }
}
public extension MTLAccelerationStructureMotionInstanceDescriptor {
    var motionTransformsStartIndex: UInt32 { fatalError() }
}
public extension MTLAccelerationStructureMotionInstanceDescriptor {
    var options: MTLAccelerationStructureInstanceOptions { fatalError() }
}
public extension MTLAccelerationStructureMotionInstanceDescriptor {
    var userID: UInt32 { fatalError() }
}
public extension MTLAccelerationStructureMotionTriangleGeometryDescriptor {
    var indexBuffer: (MTLBuffer)? { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionTriangleGeometryDescriptor {
    var indexBufferOffset: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionTriangleGeometryDescriptor {
    var indexType: MTLIndexType { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionTriangleGeometryDescriptor {
    var transformationMatrixBuffer: (MTLBuffer)? { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionTriangleGeometryDescriptor {
    var transformationMatrixBufferOffset: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionTriangleGeometryDescriptor {
    var transformationMatrixLayout: MTLMatrixLayout { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionTriangleGeometryDescriptor {
    var triangleCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionTriangleGeometryDescriptor {
    var vertexBuffers: [MTLMotionKeyframeData] { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionTriangleGeometryDescriptor {
    var vertexFormat: MTLAttributeFormat { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureMotionTriangleGeometryDescriptor {
    var vertexStride: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructurePassDescriptor {
    var sampleBufferAttachments: MTLAccelerationStructurePassSampleBufferAttachmentDescriptorArray { fatalError() }
}
public extension MTLAccelerationStructurePassSampleBufferAttachmentDescriptor {
    var endOfEncoderSampleIndex: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructurePassSampleBufferAttachmentDescriptor {
    var sampleBuffer: (MTLCounterSampleBuffer)? { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructurePassSampleBufferAttachmentDescriptor {
    var startOfEncoderSampleIndex: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureRefitOptions {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLAccelerationStructureRefitOptions {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension MTLAccelerationStructureRefitOptions {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension MTLAccelerationStructureRefitOptions {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension MTLAccelerationStructureRefitOptions {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension MTLAccelerationStructureRefitOptions {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension MTLAccelerationStructureRefitOptions {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension MTLAccelerationStructureRefitOptions {
    var isEmpty: Bool { fatalError() }
}
public extension MTLAccelerationStructureRefitOptions {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLAccelerationStructureRefitOptions {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLAccelerationStructureRefitOptions {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLAccelerationStructureRefitOptions {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLAccelerationStructureRefitOptions {
    static var perPrimitiveData: MTLAccelerationStructureRefitOptions { fatalError() }
}
public extension MTLAccelerationStructureRefitOptions {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension MTLAccelerationStructureRefitOptions {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension MTLAccelerationStructureRefitOptions {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension MTLAccelerationStructureRefitOptions {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension MTLAccelerationStructureRefitOptions {
    static var vertexData: MTLAccelerationStructureRefitOptions { fatalError() }
}
public extension MTLAccelerationStructureSizes {
    var accelerationStructureSize: Int { fatalError() }
}
public extension MTLAccelerationStructureSizes {
    var buildScratchBufferSize: Int { fatalError() }
}
public extension MTLAccelerationStructureSizes {
    var refitScratchBufferSize: Int { fatalError() }
}
public extension MTLAccelerationStructureTriangleGeometryDescriptor {
    var indexBuffer: (MTLBuffer)? { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureTriangleGeometryDescriptor {
    var indexBufferOffset: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureTriangleGeometryDescriptor {
    var indexType: MTLIndexType { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureTriangleGeometryDescriptor {
    var transformationMatrixBuffer: (MTLBuffer)? { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureTriangleGeometryDescriptor {
    var transformationMatrixBufferOffset: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureTriangleGeometryDescriptor {
    var transformationMatrixLayout: MTLMatrixLayout { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureTriangleGeometryDescriptor {
    var triangleCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureTriangleGeometryDescriptor {
    var vertexBuffer: (MTLBuffer)? { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureTriangleGeometryDescriptor {
    var vertexBufferOffset: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureTriangleGeometryDescriptor {
    var vertexFormat: MTLAttributeFormat { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureTriangleGeometryDescriptor {
    var vertexStride: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureUsage {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLAccelerationStructureUsage {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension MTLAccelerationStructureUsage {
    static var extendedLimits: MTLAccelerationStructureUsage { fatalError() }
}
public extension MTLAccelerationStructureUsage {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension MTLAccelerationStructureUsage {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension MTLAccelerationStructureUsage {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension MTLAccelerationStructureUsage {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension MTLAccelerationStructureUsage {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension MTLAccelerationStructureUsage {
    var isEmpty: Bool { fatalError() }
}
public extension MTLAccelerationStructureUsage {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLAccelerationStructureUsage {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLAccelerationStructureUsage {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLAccelerationStructureUsage {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLAccelerationStructureUsage {
    static var preferFastBuild: MTLAccelerationStructureUsage { fatalError() }
}
public extension MTLAccelerationStructureUsage {
    static var refit: MTLAccelerationStructureUsage { fatalError() }
}
public extension MTLAccelerationStructureUsage {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension MTLAccelerationStructureUsage {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension MTLAccelerationStructureUsage {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension MTLAccelerationStructureUsage {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension MTLAccelerationStructureUserIDInstanceDescriptor {
    var accelerationStructureIndex: UInt32 { fatalError() }
}
public extension MTLAccelerationStructureUserIDInstanceDescriptor {
    var intersectionFunctionTableOffset: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension MTLAccelerationStructureUserIDInstanceDescriptor {
    var mask: UInt32 { fatalError() }
}
public extension MTLAccelerationStructureUserIDInstanceDescriptor {
    var options: MTLAccelerationStructureInstanceOptions { fatalError() }
}
public extension MTLAccelerationStructureUserIDInstanceDescriptor {
    var transformationMatrix: MTLPackedFloat4x3 { fatalError() }
}
public extension MTLAccelerationStructureUserIDInstanceDescriptor {
    var userID: UInt32 { fatalError() }
}
public extension MTLAllocation {
    var allocatedSize: Int { fatalError() }
}
public extension MTLArchitecture {
    var name: String { fatalError() }
}
public extension MTLArgument {
    var access: MTLBindingAccess { fatalError() }
}
public extension MTLArgument {
    var arrayLength: Int { fatalError() }
}
public extension MTLArgument {
    var bufferAlignment: Int { fatalError() }
}
public extension MTLArgument {
    var bufferDataSize: Int { fatalError() }
}
public extension MTLArgument {
    var bufferDataType: MTLDataType { fatalError() }
}
public extension MTLArgument {
    var bufferPointerType: MTLPointerType? { fatalError() }
}
public extension MTLArgument {
    var bufferStructType: MTLStructType? { fatalError() }
}
public extension MTLArgument {
    var index: Int { fatalError() }
}
public extension MTLArgument {
    var isActive: Bool { fatalError() }
}
public extension MTLArgument {
    var isDepthTexture: Bool { fatalError() }
}
public extension MTLArgument {
    var name: String { fatalError() }
}
public extension MTLArgument {
    var textureDataType: MTLDataType { fatalError() }
}
public extension MTLArgument {
    var textureType: MTLTextureType { fatalError() }
}
public extension MTLArgument {
    var threadgroupMemoryAlignment: Int { fatalError() }
}
public extension MTLArgument {
    var threadgroupMemoryDataSize: Int { fatalError() }
}
public extension MTLArgument {
    var type: MTLArgumentType { fatalError() }
}
public extension MTLArgumentBuffersTier {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLArgumentBuffersTier {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLArgumentBuffersTier {
    var hashValue: Int { fatalError() }
}
public extension MTLArgumentDescriptor {
    var access: MTLBindingAccess { get { fatalError() } set { fatalError() } }
}
public extension MTLArgumentDescriptor {
    var arrayLength: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLArgumentDescriptor {
    var constantBlockAlignment: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLArgumentDescriptor {
    var dataType: MTLDataType { get { fatalError() } set { fatalError() } }
}
public extension MTLArgumentDescriptor {
    var index: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLArgumentDescriptor {
    var textureType: MTLTextureType { get { fatalError() } set { fatalError() } }
}
public extension MTLArgumentEncoder {
    var alignment: Int { fatalError() }
}
public extension MTLArgumentEncoder {
    func constantData(at index: Int) -> UnsafeMutableRawPointer { fatalError() }
}
public extension MTLArgumentEncoder {
    var device: MTLDevice { fatalError() }
}
public extension MTLArgumentEncoder {
    var encodedLength: Int { fatalError() }
}
public extension MTLArgumentEncoder {
    var label: String? { get { fatalError() } set { fatalError() } }
}
public extension MTLArgumentEncoder {
    func makeArgumentEncoderForBuffer(atIndex index: Int) -> (MTLArgumentEncoder)? { fatalError() }
}
public extension MTLArgumentEncoder {
    func setAccelerationStructure(_ accelerationStructure: (MTLAccelerationStructure)?, index: Int) { fatalError() }
}
public extension MTLArgumentEncoder {
    func setArgumentBuffer(_ argumentBuffer: (MTLBuffer)?, offset: Int) { fatalError() }
}
public extension MTLArgumentEncoder {
    func setArgumentBuffer(_ argumentBuffer: (MTLBuffer)?, startOffset: Int, arrayElement: Int) { fatalError() }
}
public extension MTLArgumentEncoder {
    func setBuffer(_ buffer: (MTLBuffer)?, offset: Int, index: Int) { fatalError() }
}
public extension MTLArgumentEncoder {
    func setBuffers(_ buffers: [(MTLBuffer)?], offsets: [Int], range: Range<Int>) { fatalError() }
}
public extension MTLArgumentEncoder {
    func setComputePipelineState(_ pipeline: (MTLComputePipelineState)?, index: Int) { fatalError() }
}
public extension MTLArgumentEncoder {
    func setComputePipelineStates(_ pipelines: [(MTLComputePipelineState)?], range: Range<Int>) { fatalError() }
}
public extension MTLArgumentEncoder {
    func setIndirectCommandBuffer(_ indirectCommandBuffer: (MTLIndirectCommandBuffer)?, index: Int) { fatalError() }
}
public extension MTLArgumentEncoder {
    func setIndirectCommandBuffers(_ buffers: [(MTLIndirectCommandBuffer)?], range: Range<Int>) { fatalError() }
}
public extension MTLArgumentEncoder {
    func setIntersectionFunctionTable(_ intersectionFunctionTable: (MTLIntersectionFunctionTable)?, index: Int) { fatalError() }
}
public extension MTLArgumentEncoder {
    func setIntersectionFunctionTables(_ intersectionFunctionTables: [(MTLIntersectionFunctionTable)?], range: Range<Int>) { fatalError() }
}
public extension MTLArgumentEncoder {
    func setRenderPipelineState(_ pipeline: (MTLRenderPipelineState)?, index: Int) { fatalError() }
}
public extension MTLArgumentEncoder {
    func setRenderPipelineStates(_ pipelines: [(MTLRenderPipelineState)?], range: Range<Int>) { fatalError() }
}
public extension MTLArgumentEncoder {
    func setSamplerState(_ sampler: (MTLSamplerState)?, index: Int) { fatalError() }
}
public extension MTLArgumentEncoder {
    func setSamplerStates(_ samplers: [(MTLSamplerState)?], range: Range<Int>) { fatalError() }
}
public extension MTLArgumentEncoder {
    func setTexture(_ texture: (MTLTexture)?, index: Int) { fatalError() }
}
public extension MTLArgumentEncoder {
    func setTextures(_ textures: [(MTLTexture)?], range: Range<Int>) { fatalError() }
}
public extension MTLArgumentEncoder {
    func setVisibleFunctionTable(_ visibleFunctionTable: (MTLVisibleFunctionTable)?, index: Int) { fatalError() }
}
public extension MTLArgumentEncoder {
    func setVisibleFunctionTables(_ visibleFunctionTables: [(MTLVisibleFunctionTable)?], range: Range<Int>) { fatalError() }
}
public extension MTLArgumentType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLArgumentType {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLArgumentType {
    var hashValue: Int { fatalError() }
}
public extension MTLArrayType {
    var argumentIndexStride: Int { fatalError() }
}
public extension MTLArrayType {
    var arrayLength: Int { fatalError() }
}
public extension MTLArrayType {
    func element() -> MTLArrayType? { fatalError() }
}
public extension MTLArrayType {
    func elementPointerType() -> MTLPointerType? { fatalError() }
}
public extension MTLArrayType {
    func elementStructType() -> MTLStructType? { fatalError() }
}
public extension MTLArrayType {
    func elementTextureReferenceType() -> MTLTextureReferenceType? { fatalError() }
}
public extension MTLArrayType {
    var elementType: MTLDataType { fatalError() }
}
public extension MTLArrayType {
    var stride: Int { fatalError() }
}
public extension MTLAttribute {
    var attributeIndex: Int { fatalError() }
}
public extension MTLAttribute {
    var attributeType: MTLDataType { fatalError() }
}
public extension MTLAttribute {
    var isActive: Bool { fatalError() }
}
public extension MTLAttribute {
    var isPatchControlPointData: Bool { fatalError() }
}
public extension MTLAttribute {
    var isPatchData: Bool { fatalError() }
}
public extension MTLAttribute {
    var name: String { fatalError() }
}
public extension MTLAttributeDescriptor {
    var bufferIndex: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAttributeDescriptor {
    var format: MTLAttributeFormat { get { fatalError() } set { fatalError() } }
}
public extension MTLAttributeDescriptor {
    var offset: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLAttributeFormat {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLAttributeFormat {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLAttributeFormat {
    var hashValue: Int { fatalError() }
}
public extension MTLBarrierScope {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLBarrierScope {
    static var buffers: MTLBarrierScope { fatalError() }
}
public extension MTLBarrierScope {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension MTLBarrierScope {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension MTLBarrierScope {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension MTLBarrierScope {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension MTLBarrierScope {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension MTLBarrierScope {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension MTLBarrierScope {
    var isEmpty: Bool { fatalError() }
}
public extension MTLBarrierScope {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLBarrierScope {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLBarrierScope {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLBarrierScope {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLBarrierScope {
    static var renderTargets: MTLBarrierScope { fatalError() }
}
public extension MTLBarrierScope {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension MTLBarrierScope {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension MTLBarrierScope {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension MTLBarrierScope {
    static var textures: MTLBarrierScope { fatalError() }
}
public extension MTLBarrierScope {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension MTLBinaryArchive {
    func addComputePipelineFunctions(descriptor: MTLComputePipelineDescriptor) throws { fatalError() }
}
public extension MTLBinaryArchive {
    func addFunction(descriptor: MTLFunctionDescriptor, library: MTLLibrary) throws { fatalError() }
}
public extension MTLBinaryArchive {
    func addLibrary(descriptor: MTLStitchedLibraryDescriptor) throws { fatalError() }
}
public extension MTLBinaryArchive {
    func addMeshRenderPipelineFunctions(descriptor: MTLMeshRenderPipelineDescriptor) throws { fatalError() }
}
public extension MTLBinaryArchive {
    func addRenderPipelineFunctions(descriptor: MTLRenderPipelineDescriptor) throws { fatalError() }
}
public extension MTLBinaryArchive {
    func addTileRenderPipelineFunctions(descriptor: MTLTileRenderPipelineDescriptor) throws { fatalError() }
}
public extension MTLBinaryArchive {
    var device: MTLDevice { fatalError() }
}
public extension MTLBinaryArchive {
    var label: String? { get { fatalError() } set { fatalError() } }
}
public extension MTLBinaryArchive {
    func serialize(to url: URL) throws { fatalError() }
}
public extension MTLBinaryArchiveDescriptor {
    var url: URL? { get { fatalError() } set { fatalError() } }
}
public extension MTLBinding {
    var access: MTLBindingAccess { fatalError() }
}
public extension MTLBinding {
    var index: Int { fatalError() }
}
public extension MTLBinding {
    var isArgument: Bool { fatalError() }
}
public extension MTLBinding {
    var isUsed: Bool { fatalError() }
}
public extension MTLBinding {
    var name: String { fatalError() }
}
public extension MTLBinding {
    var type: MTLBindingType { fatalError() }
}
public extension MTLBindingAccess {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLBindingAccess {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLBindingAccess {
    var hashValue: Int { fatalError() }
}
public extension MTLBindingType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLBindingType {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLBindingType {
    var hashValue: Int { fatalError() }
}
public extension MTLBlitCommandEncoder {
    func copyIndirectCommandBuffer(_ buffer: MTLIndirectCommandBuffer, sourceRange: Range<Int>, destination: MTLIndirectCommandBuffer, destinationIndex: Int) { fatalError() }
}
public extension MTLBlitCommandEncoder {
    func fill(buffer: MTLBuffer, range: Range<Int>, value: UInt8) { fatalError() }
}
public extension MTLBlitCommandEncoder {
    func generateMipmaps(for texture: MTLTexture) { fatalError() }
}
public extension MTLBlitCommandEncoder {
    func optimizeContentsForCPUAccess(texture: MTLTexture) { fatalError() }
}
public extension MTLBlitCommandEncoder {
    func optimizeContentsForCPUAccess(texture: MTLTexture, slice: Int, level: Int) { fatalError() }
}
public extension MTLBlitCommandEncoder {
    func optimizeContentsForGPUAccess(texture: MTLTexture) { fatalError() }
}
public extension MTLBlitCommandEncoder {
    func optimizeContentsForGPUAccess(texture: MTLTexture, slice: Int, level: Int) { fatalError() }
}
public extension MTLBlitCommandEncoder {
    func optimizeIndirectCommandBuffer(_ buffer: MTLIndirectCommandBuffer, range: Range<Int>) { fatalError() }
}
public extension MTLBlitCommandEncoder {
    func resetCommandsInBuffer(_ buffer: MTLIndirectCommandBuffer, range: Range<Int>) { fatalError() }
}
public extension MTLBlitCommandEncoder {
    func resolveCounters(_ sampleBuffer: MTLCounterSampleBuffer, range: Range<Int>, destinationBuffer: MTLBuffer, destinationOffset: Int) { fatalError() }
}
public extension MTLBlitCommandEncoder {
    func sampleCounters(sampleBuffer: MTLCounterSampleBuffer, sampleIndex: Int, barrier: Bool) { fatalError() }
}
public extension MTLBlitCommandEncoder {
    func updateFence(_ fence: MTLFence) { fatalError() }
}
public extension MTLBlitCommandEncoder {
    func waitForFence(_ fence: MTLFence) { fatalError() }
}
public extension MTLBlitOption {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLBlitOption {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension MTLBlitOption {
    static var depthFromDepthStencil: MTLBlitOption { fatalError() }
}
public extension MTLBlitOption {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension MTLBlitOption {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension MTLBlitOption {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension MTLBlitOption {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension MTLBlitOption {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension MTLBlitOption {
    var isEmpty: Bool { fatalError() }
}
public extension MTLBlitOption {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLBlitOption {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLBlitOption {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLBlitOption {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLBlitOption {
    static var rowLinearPVRTC: MTLBlitOption { fatalError() }
}
public extension MTLBlitOption {
    static var stencilFromDepthStencil: MTLBlitOption { fatalError() }
}
public extension MTLBlitOption {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension MTLBlitOption {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension MTLBlitOption {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension MTLBlitOption {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension MTLBlitPassDescriptor {
    var sampleBufferAttachments: MTLBlitPassSampleBufferAttachmentDescriptorArray { fatalError() }
}
public extension MTLBlitPassSampleBufferAttachmentDescriptor {
    var endOfEncoderSampleIndex: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLBlitPassSampleBufferAttachmentDescriptor {
    var sampleBuffer: (MTLCounterSampleBuffer)? { get { fatalError() } set { fatalError() } }
}
public extension MTLBlitPassSampleBufferAttachmentDescriptor {
    var startOfEncoderSampleIndex: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLBuffer {
    func addDebugMarker(_ marker: String, range: Range<Int>) { fatalError() }
}
public extension MTLBuffer {
    var gpuAddress: UInt64 { fatalError() }
}
public extension MTLBuffer {
    func makeRemoteBufferView(_ device: MTLDevice) -> (MTLBuffer)? { fatalError() }
}
public extension MTLBuffer {
    func makeTexture(descriptor: MTLTextureDescriptor, offset: Int, bytesPerRow: Int) -> (MTLTexture)? { fatalError() }
}
public extension MTLBuffer {
    var remoteStorageBuffer: (MTLBuffer)? { fatalError() }
}
public extension MTLBuffer {
    func removeAllDebugMarkers() { fatalError() }
}
public extension MTLBufferBinding {
    var bufferAlignment: Int { fatalError() }
}
public extension MTLBufferBinding {
    var bufferDataSize: Int { fatalError() }
}
public extension MTLBufferBinding {
    var bufferDataType: MTLDataType { fatalError() }
}
public extension MTLBufferBinding {
    var bufferPointerType: MTLPointerType? { fatalError() }
}
public extension MTLBufferBinding {
    var bufferStructType: MTLStructType? { fatalError() }
}
public extension MTLBufferLayoutDescriptor {
    var stepFunction: MTLStepFunction { get { fatalError() } set { fatalError() } }
}
public extension MTLBufferLayoutDescriptor {
    var stepRate: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLBufferLayoutDescriptor {
    var stride: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLCPUCacheMode {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLCPUCacheMode {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLCPUCacheMode {
    var hashValue: Int { fatalError() }
}
public extension MTLCaptureDescriptor {
    var captureObject: Any? { get { fatalError() } set { fatalError() } }
}
public extension MTLCaptureDescriptor {
    var destination: MTLCaptureDestination { get { fatalError() } set { fatalError() } }
}
public extension MTLCaptureDescriptor {
    var outputURL: URL? { get { fatalError() } set { fatalError() } }
}
public extension MTLCaptureDestination {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLCaptureDestination {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLCaptureDestination {
    var hashValue: Int { fatalError() }
}
public extension MTLCaptureError {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLCaptureError {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLCaptureError {
    var hashValue: Int { fatalError() }
}
public extension MTLCaptureManager {
    var defaultCaptureScope: (MTLCaptureScope)? { get { fatalError() } set { fatalError() } }
}
public extension MTLCaptureManager {
    var isCapturing: Bool { fatalError() }
}
public extension MTLCaptureManager {
    func makeCaptureScope(commandQueue: MTLCommandQueue) -> MTLCaptureScope { fatalError() }
}
public extension MTLCaptureManager {
    func makeCaptureScope(device: MTLDevice) -> MTLCaptureScope { fatalError() }
}
public extension MTLCaptureManager {
    class func shared() -> MTLCaptureManager { fatalError() }
}
public extension MTLCaptureManager {
    func startCapture(commandQueue: MTLCommandQueue) { fatalError() }
}
public extension MTLCaptureManager {
    func startCapture(device: MTLDevice) { fatalError() }
}
public extension MTLCaptureManager {
    func startCapture(scope captureScope: MTLCaptureScope) { fatalError() }
}
public extension MTLCaptureManager {
    func startCapture(with descriptor: MTLCaptureDescriptor) throws { fatalError() }
}
public extension MTLCaptureManager {
    func stopCapture() { fatalError() }
}
public extension MTLCaptureManager {
    func supportsDestination(_ destination: MTLCaptureDestination) -> Bool { fatalError() }
}
public extension MTLCaptureScope {
    func begin() { fatalError() }
}
public extension MTLCaptureScope {
    var commandQueue: (MTLCommandQueue)? { fatalError() }
}
public extension MTLCaptureScope {
    var device: MTLDevice { fatalError() }
}
public extension MTLCaptureScope {
    func end() { fatalError() }
}
public extension MTLCaptureScope {
    var label: String? { get { fatalError() } set { fatalError() } }
}
public extension MTLCommandBuffer {
    func addScheduledHandler(_ block: @escaping MTLCommandBufferHandler) { fatalError() }
}
public extension MTLCommandBuffer {
    var commandQueue: MTLCommandQueue { fatalError() }
}
public extension MTLCommandBuffer {
    var device: MTLDevice { fatalError() }
}
public extension MTLCommandBuffer {
    func encodeSignalEvent(_ event: MTLEvent, value: UInt64) { fatalError() }
}
public extension MTLCommandBuffer {
    func encodeWaitForEvent(_ event: MTLEvent, value: UInt64) { fatalError() }
}
public extension MTLCommandBuffer {
    var errorOptions: MTLCommandBufferErrorOption { fatalError() }
}
public extension MTLCommandBuffer {
    var kernelEndTime: CFTimeInterval { fatalError() }
}
public extension MTLCommandBuffer {
    var kernelStartTime: CFTimeInterval { fatalError() }
}
public extension MTLCommandBuffer {
    var logs: MTLLogContainer { fatalError() }
}
public extension MTLCommandBuffer {
    func makeAccelerationStructureCommandEncoder() -> (MTLAccelerationStructureCommandEncoder)? { fatalError() }
}
public extension MTLCommandBuffer {
    func makeAccelerationStructureCommandEncoder(descriptor: MTLAccelerationStructurePassDescriptor) -> MTLAccelerationStructureCommandEncoder { fatalError() }
}
public extension MTLCommandBuffer {
    func makeBlitCommandEncoder() -> (MTLBlitCommandEncoder)? { fatalError() }
}
public extension MTLCommandBuffer {
    func makeBlitCommandEncoder(descriptor blitPassDescriptor: MTLBlitPassDescriptor) -> (MTLBlitCommandEncoder)? { fatalError() }
}
public extension MTLCommandBuffer {
    func makeComputeCommandEncoder() -> (MTLComputeCommandEncoder)? { fatalError() }
}
public extension MTLCommandBuffer {
    func makeComputeCommandEncoder(descriptor computePassDescriptor: MTLComputePassDescriptor) -> (MTLComputeCommandEncoder)? { fatalError() }
}
public extension MTLCommandBuffer {
    func makeComputeCommandEncoder(dispatchType: MTLDispatchType) -> (MTLComputeCommandEncoder)? { fatalError() }
}
public extension MTLCommandBuffer {
    func makeParallelRenderCommandEncoder(descriptor renderPassDescriptor: MTLRenderPassDescriptor) -> (MTLParallelRenderCommandEncoder)? { fatalError() }
}
public extension MTLCommandBuffer {
    func makeRenderCommandEncoder(descriptor renderPassDescriptor: MTLRenderPassDescriptor) -> (MTLRenderCommandEncoder)? { fatalError() }
}
public extension MTLCommandBuffer {
    func makeResourceStateCommandEncoder() -> (MTLResourceStateCommandEncoder)? { fatalError() }
}
public extension MTLCommandBuffer {
    func popDebugGroup() { fatalError() }
}
public extension MTLCommandBuffer {
    func pushDebugGroup(_ string: String) { fatalError() }
}
public extension MTLCommandBuffer {
    func resourceStateCommandEncoder(with resourceStatePassDescriptor: MTLResourceStatePassDescriptor) -> (MTLResourceStateCommandEncoder)? { fatalError() }
}
public extension MTLCommandBuffer {
    var retainedReferences: Bool { fatalError() }
}
public extension MTLCommandBuffer {
    func useResidencySet(_ residencySet: MTLResidencySet) { fatalError() }
}
public extension MTLCommandBuffer {
    func useResidencySets(_ residencySets: [MTLResidencySet]) { fatalError() }
}
public extension MTLCommandBufferDescriptor {
    var errorOptions: MTLCommandBufferErrorOption { get { fatalError() } set { fatalError() } }
}
public extension MTLCommandBufferDescriptor {
    var logState: (MTLLogState)? { get { fatalError() } set { fatalError() } }
}
public extension MTLCommandBufferEncoderInfo {
    var debugSignposts: [String] { fatalError() }
}
public extension MTLCommandBufferEncoderInfo {
    var errorState: MTLCommandEncoderErrorState { fatalError() }
}
public extension MTLCommandBufferEncoderInfo {
    var label: String { fatalError() }
}
public extension MTLCommandBufferErrorOption {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLCommandBufferErrorOption {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension MTLCommandBufferErrorOption {
    static var encoderExecutionStatus: MTLCommandBufferErrorOption { fatalError() }
}
public extension MTLCommandBufferErrorOption {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension MTLCommandBufferErrorOption {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension MTLCommandBufferErrorOption {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension MTLCommandBufferErrorOption {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension MTLCommandBufferErrorOption {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension MTLCommandBufferErrorOption {
    var isEmpty: Bool { fatalError() }
}
public extension MTLCommandBufferErrorOption {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLCommandBufferErrorOption {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLCommandBufferErrorOption {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLCommandBufferErrorOption {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLCommandBufferErrorOption {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension MTLCommandBufferErrorOption {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension MTLCommandBufferErrorOption {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension MTLCommandBufferErrorOption {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension MTLCommandEncoder {
    var device: MTLDevice { fatalError() }
}
public extension MTLCommandEncoder {
    func endEncoding() { fatalError() }
}
public extension MTLCommandEncoder {
    func insertDebugSignpost(_ string: String) { fatalError() }
}
public extension MTLCommandEncoder {
    var label: String? { get { fatalError() } set { fatalError() } }
}
public extension MTLCommandEncoder {
    func popDebugGroup() { fatalError() }
}
public extension MTLCommandEncoder {
    func pushDebugGroup(_ string: String) { fatalError() }
}
public extension MTLCommandEncoderErrorState {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLCommandEncoderErrorState {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLCommandEncoderErrorState {
    var hashValue: Int { fatalError() }
}
public extension MTLCommandQueue {
    func addResidencySet(_ residencySet: MTLResidencySet) { fatalError() }
}
public extension MTLCommandQueue {
    func addResidencySets(_ residencySets: [MTLResidencySet]) { fatalError() }
}
public extension MTLCommandQueue {
    func insertDebugCaptureBoundary() { fatalError() }
}
public extension MTLCommandQueue {
    func removeResidencySet(_ residencySet: MTLResidencySet) { fatalError() }
}
public extension MTLCommandQueue {
    func removeResidencySets(_ residencySets: [MTLResidencySet]) { fatalError() }
}
public extension MTLCommandQueueDescriptor {
    var logState: (MTLLogState)? { get { fatalError() } set { fatalError() } }
}
public extension MTLCommandQueueDescriptor {
    var maxCommandBufferCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLCommonCounter {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLCommonCounter {
    static var clipperInvocations: MTLCommonCounter { fatalError() }
}
public extension MTLCommonCounter {
    static var clipperPrimitivesOut: MTLCommonCounter { fatalError() }
}
public extension MTLCommonCounter {
    static var computeKernelInvocations: MTLCommonCounter { fatalError() }
}
public extension MTLCommonCounter {
    static var fragmentCycles: MTLCommonCounter { fatalError() }
}
public extension MTLCommonCounter {
    static var fragmentInvocations: MTLCommonCounter { fatalError() }
}
public extension MTLCommonCounter {
    static var fragmentsPassed: MTLCommonCounter { fatalError() }
}
public extension MTLCommonCounter {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLCommonCounter {
    var hashValue: Int { fatalError() }
}
public extension MTLCommonCounter {
    static var postTessellationVertexCycles: MTLCommonCounter { fatalError() }
}
public extension MTLCommonCounter {
    static var postTessellationVertexInvocations: MTLCommonCounter { fatalError() }
}
public extension MTLCommonCounter {
    static var renderTargetWriteCycles: MTLCommonCounter { fatalError() }
}
public extension MTLCommonCounter {
    static var tessellationCycles: MTLCommonCounter { fatalError() }
}
public extension MTLCommonCounter {
    static var tessellationInputPatches: MTLCommonCounter { fatalError() }
}
public extension MTLCommonCounter {
    static var timestamp: MTLCommonCounter { fatalError() }
}
public extension MTLCommonCounter {
    static var totalCycles: MTLCommonCounter { fatalError() }
}
public extension MTLCommonCounter {
    static var vertexCycles: MTLCommonCounter { fatalError() }
}
public extension MTLCommonCounter {
    static var vertexInvocations: MTLCommonCounter { fatalError() }
}
public extension MTLCommonCounterSet {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLCommonCounterSet {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLCommonCounterSet {
    var hashValue: Int { fatalError() }
}
public extension MTLCommonCounterSet {
    static var stageUtilization: MTLCommonCounterSet { fatalError() }
}
public extension MTLCommonCounterSet {
    static var statistic: MTLCommonCounterSet { fatalError() }
}
public extension MTLCommonCounterSet {
    static var timestamp: MTLCommonCounterSet { fatalError() }
}
public extension MTLCompileOptions {
    var allowReferencingUndefinedSymbols: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLCompileOptions {
    var compileSymbolVisibility: MTLCompileSymbolVisibility { get { fatalError() } set { fatalError() } }
}
public extension MTLCompileOptions {
    var enableLogging: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLCompileOptions {
    var installName: String? { get { fatalError() } set { fatalError() } }
}
public extension MTLCompileOptions {
    var libraries: [MTLDynamicLibrary]? { get { fatalError() } set { fatalError() } }
}
public extension MTLCompileOptions {
    var libraryType: MTLLibraryType { get { fatalError() } set { fatalError() } }
}
public extension MTLCompileOptions {
    var mathFloatingPointFunctions: MTLMathFloatingPointFunctions { get { fatalError() } set { fatalError() } }
}
public extension MTLCompileOptions {
    var mathMode: MTLMathMode { get { fatalError() } set { fatalError() } }
}
public extension MTLCompileOptions {
    var maxTotalThreadsPerThreadgroup: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLCompileOptions {
    var optimizationLevel: MTLLibraryOptimizationLevel { get { fatalError() } set { fatalError() } }
}
public extension MTLCompileOptions {
    var preprocessorMacros: [String : NSObject]? { get { fatalError() } set { fatalError() } }
}
public extension MTLCompileOptions {
    var preserveInvariance: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLCompileSymbolVisibility {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLCompileSymbolVisibility {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLCompileSymbolVisibility {
    var hashValue: Int { fatalError() }
}
public extension MTLComponentTransform {
    var pivot: MTLPackedFloat3 { fatalError() }
}
public extension MTLComponentTransform {
    var rotation: MTLPackedFloatQuaternion { fatalError() }
}
public extension MTLComponentTransform {
    var scale: MTLPackedFloat3 { fatalError() }
}
public extension MTLComponentTransform {
    var shear: MTLPackedFloat3 { fatalError() }
}
public extension MTLComponentTransform {
    var translation: MTLPackedFloat3 { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func dispatchThreads(_ threadsPerGrid: MTLSize, threadsPerThreadgroup: MTLSize) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    var dispatchType: MTLDispatchType { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func executeCommandsInBuffer(_ buffer: MTLIndirectCommandBuffer, indirectBuffer indirectRangeBuffer: MTLBuffer, offset: Int) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func executeCommandsInBuffer(_ buffer: MTLIndirectCommandBuffer, range: Range<Int>) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func memoryBarrier(resources: [MTLResource]) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func memoryBarrier(scope: MTLBarrierScope) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func sampleCounters(sampleBuffer: MTLCounterSampleBuffer, sampleIndex: Int, barrier: Bool) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func setAccelerationStructure(_ accelerationStructure: (MTLAccelerationStructure)?, bufferIndex: Int) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func setBufferOffset(_ offset: Int, index: Int) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func setBufferOffset(offset: Int, attributeStride stride: Int, index: Int) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func setBuffers(_ buffers: [(MTLBuffer)?], offsets: [Int], attributeStrides: [Int], range: Range<Int>) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func setBuffers(_ buffers: [(MTLBuffer)?], offsets: [Int], range: Range<Int>) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func setImageblockWidth(_ width: Int, height: Int) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func setIntersectionFunctionTable(_ intersectionFunctionTable: (MTLIntersectionFunctionTable)?, bufferIndex: Int) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func setIntersectionFunctionTables(_ intersectionFunctionTables: [(MTLIntersectionFunctionTable)?], bufferRange: Range<Int>) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func setSamplerState(_ sampler: (MTLSamplerState)?, index: Int) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func setSamplerState(_ sampler: (MTLSamplerState)?, lodMinClamp: Float, lodMaxClamp: Float, index: Int) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func setSamplerStates(_ samplers: [(MTLSamplerState)?], lodMinClamps: [Float], lodMaxClamps: [Float], range: Range<Int>) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func setSamplerStates(_ samplers: [(MTLSamplerState)?], range: Range<Int>) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func setStageInRegion(_ region: MTLRegion) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func setStageInRegionWithIndirectBuffer(_ indirectBuffer: MTLBuffer, indirectBufferOffset: Int) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func setTexture(_ texture: (MTLTexture)?, index: Int) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func setTextures(_ textures: [(MTLTexture)?], range: Range<Int>) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func setThreadgroupMemoryLength(_ length: Int, index: Int) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func setVisibleFunctionTable(_ visibleFunctionTable: (MTLVisibleFunctionTable)?, bufferIndex: Int) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func setVisibleFunctionTables(_ visibleFunctionTables: [(MTLVisibleFunctionTable)?], bufferRange: Range<Int>) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func updateFence(_ fence: MTLFence) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func useHeap(_ heap: MTLHeap) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func useHeaps(_ heaps: [MTLHeap]) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func useResource(_ resource: MTLResource, usage: MTLResourceUsage) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func useResources(_ resources: [MTLResource], usage: MTLResourceUsage) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func waitForFence(_ fence: MTLFence) { fatalError() }
}
public extension MTLComputePassDescriptor {
    var dispatchType: MTLDispatchType { get { fatalError() } set { fatalError() } }
}
public extension MTLComputePassDescriptor {
    var sampleBufferAttachments: MTLComputePassSampleBufferAttachmentDescriptorArray { fatalError() }
}
public extension MTLComputePassSampleBufferAttachmentDescriptor {
    var endOfEncoderSampleIndex: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLComputePassSampleBufferAttachmentDescriptor {
    var sampleBuffer: (MTLCounterSampleBuffer)? { get { fatalError() } set { fatalError() } }
}
public extension MTLComputePassSampleBufferAttachmentDescriptor {
    var startOfEncoderSampleIndex: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLComputePipelineDescriptor {
    var binaryArchives: [MTLBinaryArchive]? { get { fatalError() } set { fatalError() } }
}
public extension MTLComputePipelineDescriptor {
    var buffers: MTLPipelineBufferDescriptorArray { fatalError() }
}
public extension MTLComputePipelineDescriptor {
    var insertLibraries: [MTLDynamicLibrary]? { get { fatalError() } set { fatalError() } }
}
public extension MTLComputePipelineDescriptor {
    var linkedFunctions: MTLLinkedFunctions? { get { fatalError() } set { fatalError() } }
}
public extension MTLComputePipelineDescriptor {
    var maxCallStackDepth: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLComputePipelineDescriptor {
    var maxTotalThreadsPerThreadgroup: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLComputePipelineDescriptor {
    var preloadedLibraries: [MTLDynamicLibrary] { get { fatalError() } set { fatalError() } }
}
public extension MTLComputePipelineDescriptor {
    func reset() { fatalError() }
}
public extension MTLComputePipelineDescriptor {
    var shaderValidation: MTLShaderValidation { get { fatalError() } set { fatalError() } }
}
public extension MTLComputePipelineDescriptor {
    var stageInputDescriptor: MTLStageInputOutputDescriptor? { get { fatalError() } set { fatalError() } }
}
public extension MTLComputePipelineDescriptor {
    var supportAddingBinaryFunctions: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLComputePipelineDescriptor {
    var supportIndirectCommandBuffers: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLComputePipelineDescriptor {
    var threadGroupSizeIsMultipleOfThreadExecutionWidth: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLComputePipelineReflection {
    var arguments: [MTLArgument] { fatalError() }
}
public extension MTLComputePipelineReflection {
    var bindings: [MTLBinding] { fatalError() }
}
public extension MTLComputePipelineState {
    var device: MTLDevice { fatalError() }
}
public extension MTLComputePipelineState {
    func functionHandle(function: MTLFunction) -> (MTLFunctionHandle)? { fatalError() }
}
public extension MTLComputePipelineState {
    var gpuResourceID: MTLResourceID { fatalError() }
}
public extension MTLComputePipelineState {
    func imageblockMemoryLength(forDimensions imageblockDimensions: MTLSize) -> Int { fatalError() }
}
public extension MTLComputePipelineState {
    var label: String? { fatalError() }
}
public extension MTLComputePipelineState {
    func makeComputePipelineStateWithAdditionalBinaryFunctions(functions: [MTLFunction]) throws -> MTLComputePipelineState { fatalError() }
}
public extension MTLComputePipelineState {
    func makeIntersectionFunctionTable(descriptor: MTLIntersectionFunctionTableDescriptor) -> (MTLIntersectionFunctionTable)? { fatalError() }
}
public extension MTLComputePipelineState {
    func makeVisibleFunctionTable(descriptor: MTLVisibleFunctionTableDescriptor) -> (MTLVisibleFunctionTable)? { fatalError() }
}
public extension MTLComputePipelineState {
    var shaderValidation: MTLShaderValidation { fatalError() }
}
public extension MTLComputePipelineState {
    var staticThreadgroupMemoryLength: Int { fatalError() }
}
public extension MTLComputePipelineState {
    var supportIndirectCommandBuffers: Bool { fatalError() }
}
public extension MTLComputePipelineState {
    var threadExecutionWidth: Int { fatalError() }
}
public extension MTLCounter {
    var name: String { fatalError() }
}
public extension MTLCounterResultStageUtilization {
    var fragmentCycles: UInt64 { fatalError() }
}
public extension MTLCounterResultStageUtilization {
    var postTessellationVertexCycles: UInt64 { fatalError() }
}
public extension MTLCounterResultStageUtilization {
    var renderTargetCycles: UInt64 { fatalError() }
}
public extension MTLCounterResultStageUtilization {
    var tessellationCycles: UInt64 { fatalError() }
}
public extension MTLCounterResultStageUtilization {
    var totalCycles: UInt64 { fatalError() }
}
public extension MTLCounterResultStageUtilization {
    var vertexCycles: UInt64 { fatalError() }
}
public extension MTLCounterResultStatistic {
    var clipperInvocations: UInt64 { fatalError() }
}
public extension MTLCounterResultStatistic {
    var clipperPrimitivesOut: UInt64 { fatalError() }
}
public extension MTLCounterResultStatistic {
    var computeKernelInvocations: UInt64 { fatalError() }
}
public extension MTLCounterResultStatistic {
    var fragmentInvocations: UInt64 { fatalError() }
}
public extension MTLCounterResultStatistic {
    var fragmentsPassed: UInt64 { fatalError() }
}
public extension MTLCounterResultStatistic {
    var postTessellationVertexInvocations: UInt64 { fatalError() }
}
public extension MTLCounterResultStatistic {
    var tessellationInputPatches: UInt64 { fatalError() }
}
public extension MTLCounterResultStatistic {
    var vertexInvocations: UInt64 { fatalError() }
}
public extension MTLCounterResultTimestamp {
    var timestamp: UInt64 { fatalError() }
}
public extension MTLCounterSampleBuffer {
    var device: MTLDevice { fatalError() }
}
public extension MTLCounterSampleBuffer {
    var label: String { fatalError() }
}
public extension MTLCounterSampleBuffer {
    func resolveCounterRange(_ range: Range<Int>) throws -> Data? { fatalError() }
}
public extension MTLCounterSampleBuffer {
    var sampleCount: Int { fatalError() }
}
public extension MTLCounterSampleBufferDescriptor {
    var counterSet: (MTLCounterSet)? { get { fatalError() } set { fatalError() } }
}
public extension MTLCounterSampleBufferDescriptor {
    var label: String { get { fatalError() } set { fatalError() } }
}
public extension MTLCounterSampleBufferDescriptor {
    var sampleCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLCounterSampleBufferDescriptor {
    var storageMode: MTLStorageMode { get { fatalError() } set { fatalError() } }
}
public extension MTLCounterSamplingPoint {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLCounterSamplingPoint {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLCounterSamplingPoint {
    var hashValue: Int { fatalError() }
}
public extension MTLCounterSet {
    var counters: [MTLCounter] { fatalError() }
}
public extension MTLCounterSet {
    var name: String { fatalError() }
}
public extension MTLCurveBasis {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLCurveBasis {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLCurveBasis {
    var hashValue: Int { fatalError() }
}
public extension MTLCurveEndCaps {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLCurveEndCaps {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLCurveEndCaps {
    var hashValue: Int { fatalError() }
}
public extension MTLCurveType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLCurveType {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLCurveType {
    var hashValue: Int { fatalError() }
}
public extension MTLDataType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLDataType {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLDataType {
    var hashValue: Int { fatalError() }
}
public extension MTLDepthClipMode {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLDepthClipMode {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLDepthClipMode {
    var hashValue: Int { fatalError() }
}
public extension MTLDepthStencilState {
    var device: MTLDevice { fatalError() }
}
public extension MTLDepthStencilState {
    var label: String? { fatalError() }
}
public extension MTLDevice {
    func accelerationStructureSizes(descriptor: MTLAccelerationStructureDescriptor) -> MTLAccelerationStructureSizes { fatalError() }
}
public extension MTLDevice {
    var architecture: MTLArchitecture { fatalError() }
}
public extension MTLDevice {
    var areBarycentricCoordsSupported: Bool { fatalError() }
}
public extension MTLDevice {
    var areProgrammableSamplePositionsSupported: Bool { fatalError() }
}
public extension MTLDevice {
    var areRasterOrderGroupsSupported: Bool { fatalError() }
}
public extension MTLDevice {
    var argumentBuffersSupport: MTLArgumentBuffersTier { fatalError() }
}
public extension MTLDevice {
    var counterSets: [MTLCounterSet]? { fatalError() }
}
public extension MTLDevice {
    var currentAllocatedSize: Int { fatalError() }
}
public extension MTLDevice {
    func getDefaultSamplePositions(sampleCount: Int) -> [MTLSamplePosition] { fatalError() }
}
public extension MTLDevice {
    var hasUnifiedMemory: Bool { fatalError() }
}
public extension MTLDevice {
    func heapAccelerationStructureSizeAndAlign(descriptor: MTLAccelerationStructureDescriptor) -> MTLSizeAndAlign { fatalError() }
}
public extension MTLDevice {
    func heapAccelerationStructureSizeAndAlign(size: Int) -> MTLSizeAndAlign { fatalError() }
}
public extension MTLDevice {
    func heapBufferSizeAndAlign(length: Int, options: MTLResourceOptions ) -> MTLSizeAndAlign { fatalError() }
}
public extension MTLDevice {
    func heapTextureSizeAndAlign(descriptor desc: MTLTextureDescriptor) -> MTLSizeAndAlign { fatalError() }
}
public extension MTLDevice {
    var isDepth24Stencil8PixelFormatSupported: Bool { fatalError() }
}
public extension MTLDevice {
    var isHeadless: Bool { fatalError() }
}
public extension MTLDevice {
    var isLowPower: Bool { fatalError() }
}
public extension MTLDevice {
    var isRemovable: Bool { fatalError() }
}
public extension MTLDevice {
    var location: MTLDeviceLocation { fatalError() }
}
public extension MTLDevice {
    var locationNumber: Int { fatalError() }
}
public extension MTLDevice {
    func makeAccelerationStructure(descriptor: MTLAccelerationStructureDescriptor) -> (MTLAccelerationStructure)? { fatalError() }
}
public extension MTLDevice {
    func makeAccelerationStructure(size: Int) -> (MTLAccelerationStructure)? { fatalError() }
}
public extension MTLDevice {
    func makeArgumentEncoder(arguments: [MTLArgumentDescriptor]) -> (MTLArgumentEncoder)? { fatalError() }
}
public extension MTLDevice {
    func makeArgumentEncoder(bufferBinding: MTLBufferBinding) -> MTLArgumentEncoder { fatalError() }
}
public extension MTLDevice {
    func makeBinaryArchive(descriptor: MTLBinaryArchiveDescriptor) throws -> MTLBinaryArchive { fatalError() }
}
public extension MTLDevice {
    func makeCounterSampleBuffer(descriptor: MTLCounterSampleBufferDescriptor) throws -> MTLCounterSampleBuffer { fatalError() }
}
public extension MTLDevice {
    func makeDynamicLibrary(library: MTLLibrary) throws -> MTLDynamicLibrary { fatalError() }
}
public extension MTLDevice {
    func makeDynamicLibrary(url: URL) throws -> MTLDynamicLibrary { fatalError() }
}
public extension MTLDevice {
    func makeEvent() -> (MTLEvent)? { fatalError() }
}
public extension MTLDevice {
    func makeFence() -> (MTLFence)? { fatalError() }
}
public extension MTLDevice {
    func makeHeap(descriptor: MTLHeapDescriptor) -> (MTLHeap)? { fatalError() }
}
public extension MTLDevice {
    func makeIOCommandQueue(descriptor: MTLIOCommandQueueDescriptor) throws -> MTLIOCommandQueue { fatalError() }
}
public extension MTLDevice {
    func makeIOFileHandle(url: URL) throws -> MTLIOFileHandle { fatalError() }
}
public extension MTLDevice {
    func makeIOFileHandle(url: URL, compressionMethod: MTLIOCompressionMethod) throws -> MTLIOFileHandle { fatalError() }
}
public extension MTLDevice {
    func makeIOHandle(url: URL) throws -> MTLIOFileHandle { fatalError() }
}
public extension MTLDevice {
    func makeIOHandle(url: URL, compressionMethod: MTLIOCompressionMethod) throws -> MTLIOFileHandle { fatalError() }
}
public extension MTLDevice {
    func makeIndirectCommandBuffer(descriptor: MTLIndirectCommandBufferDescriptor, maxCommandCount maxCount: Int, options: MTLResourceOptions ) -> (MTLIndirectCommandBuffer)? { fatalError() }
}
public extension MTLDevice {
    func makeLogState(descriptor: MTLLogStateDescriptor) throws -> MTLLogState { fatalError() }
}
public extension MTLDevice {
    func makeRasterizationRateMap(descriptor: MTLRasterizationRateMapDescriptor) -> (MTLRasterizationRateMap)? { fatalError() }
}
public extension MTLDevice {
    func makeResidencySet(descriptor desc: MTLResidencySetDescriptor) throws -> MTLResidencySet { fatalError() }
}
public extension MTLDevice {
    func makeSharedEvent() -> (MTLSharedEvent)? { fatalError() }
}
public extension MTLDevice {
    func makeSharedEvent(handle sharedEventHandle: MTLSharedEventHandle) -> (MTLSharedEvent)? { fatalError() }
}
public extension MTLDevice {
    func makeSharedTexture(descriptor: MTLTextureDescriptor) -> (MTLTexture)? { fatalError() }
}
public extension MTLDevice {
    func makeSharedTexture(handle sharedHandle: MTLSharedTextureHandle) -> (MTLTexture)? { fatalError() }
}
public extension MTLDevice {
    var maxArgumentBufferSamplerCount: Int { fatalError() }
}
public extension MTLDevice {
    var maxBufferLength: Int { fatalError() }
}
public extension MTLDevice {
    var maxThreadgroupMemoryLength: Int { fatalError() }
}
public extension MTLDevice {
    var maxThreadsPerThreadgroup: MTLSize { fatalError() }
}
public extension MTLDevice {
    var maxTransferRate: UInt64 { fatalError() }
}
public extension MTLDevice {
    var maximumConcurrentCompilationTaskCount: Int { fatalError() }
}
public extension MTLDevice {
    func minimumLinearTextureAlignment(for format: MTLPixelFormat) -> Int { fatalError() }
}
public extension MTLDevice {
    func minimumTextureBufferAlignment(for format: MTLPixelFormat) -> Int { fatalError() }
}
public extension MTLDevice {
    var peerCount: UInt32 { fatalError() }
}
public extension MTLDevice {
    var peerGroupID: UInt64 { fatalError() }
}
public extension MTLDevice {
    var peerIndex: UInt32 { fatalError() }
}
public extension MTLDevice {
    var readWriteTextureSupport: MTLReadWriteTextureTier { fatalError() }
}
public extension MTLDevice {
    var recommendedMaxWorkingSetSize: UInt64 { fatalError() }
}
public extension MTLDevice {
    func sampleTimestamps() -> (cpu: MTLTimestamp, gpu: MTLTimestamp) { fatalError() }
}
public extension MTLDevice {
    var shouldMaximizeConcurrentCompilation: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLDevice {
    func sparseTileSize(textureType: MTLTextureType, pixelFormat: MTLPixelFormat, sampleCount: Int, sparsePageSize: MTLSparsePageSize) -> MTLSize { fatalError() }
}
public extension MTLDevice {
    func sparseTileSize(with textureType: MTLTextureType, pixelFormat: MTLPixelFormat, sampleCount: Int) -> MTLSize { fatalError() }
}
public extension MTLDevice {
    var sparseTileSizeInBytes: Int { fatalError() }
}
public extension MTLDevice {
    func sparseTileSizeInBytes(sparsePageSize: MTLSparsePageSize) -> Int { fatalError() }
}
public extension MTLDevice {
    var supports32BitFloatFiltering: Bool { fatalError() }
}
public extension MTLDevice {
    var supports32BitMSAA: Bool { fatalError() }
}
public extension MTLDevice {
    var supportsBCTextureCompression: Bool { fatalError() }
}
public extension MTLDevice {
    func supportsCounterSampling(_ samplingPoint: MTLCounterSamplingPoint) -> Bool { fatalError() }
}
public extension MTLDevice {
    var supportsDynamicLibraries: Bool { fatalError() }
}
public extension MTLDevice {
    func supportsFeatureSet(_ featureSet: MTLFeatureSet) -> Bool { fatalError() }
}
public extension MTLDevice {
    var supportsFunctionPointers: Bool { fatalError() }
}
public extension MTLDevice {
    var supportsFunctionPointersFromRender: Bool { fatalError() }
}
public extension MTLDevice {
    var supportsPrimitiveMotionBlur: Bool { fatalError() }
}
public extension MTLDevice {
    var supportsPullModelInterpolation: Bool { fatalError() }
}
public extension MTLDevice {
    var supportsQueryTextureLOD: Bool { fatalError() }
}
public extension MTLDevice {
    func supportsRasterizationRateMap(layerCount: Int) -> Bool { fatalError() }
}
public extension MTLDevice {
    var supportsRaytracing: Bool { fatalError() }
}
public extension MTLDevice {
    var supportsRaytracingFromRender: Bool { fatalError() }
}
public extension MTLDevice {
    var supportsRenderDynamicLibraries: Bool { fatalError() }
}
public extension MTLDevice {
    var supportsShaderBarycentricCoordinates: Bool { fatalError() }
}
public extension MTLDevice {
    func supportsTextureSampleCount(_ sampleCount: Int) -> Bool { fatalError() }
}
public extension MTLDevice {
    func supportsVertexAmplificationCount(_ count: Int) -> Bool { fatalError() }
}
public extension MTLDeviceLocation {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLDeviceLocation {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLDeviceLocation {
    var hashValue: Int { fatalError() }
}
public extension MTLDeviceNotificationName {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLDeviceNotificationName {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLDeviceNotificationName {
    var hashValue: Int { fatalError() }
}
public extension MTLDeviceNotificationName {
    static var removalRequested: MTLDeviceNotificationName { fatalError() }
}
public extension MTLDeviceNotificationName {
    static var wasAdded: MTLDeviceNotificationName { fatalError() }
}
public extension MTLDeviceNotificationName {
    static var wasRemoved: MTLDeviceNotificationName { fatalError() }
}
public extension MTLDispatchThreadgroupsIndirectArguments {
    var threadgroupsPerGrid: (UInt32, UInt32, UInt32) { fatalError() }
}
public extension MTLDispatchType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLDispatchType {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLDispatchType {
    var hashValue: Int { fatalError() }
}
public extension MTLDrawIndexedPrimitivesIndirectArguments {
    var baseInstance: UInt32 { fatalError() }
}
public extension MTLDrawIndexedPrimitivesIndirectArguments {
    var baseVertex: Int32 { fatalError() }
}
public extension MTLDrawIndexedPrimitivesIndirectArguments {
    var indexCount: UInt32 { fatalError() }
}
public extension MTLDrawIndexedPrimitivesIndirectArguments {
    var indexStart: UInt32 { fatalError() }
}
public extension MTLDrawIndexedPrimitivesIndirectArguments {
    var instanceCount: UInt32 { fatalError() }
}
public extension MTLDrawPatchIndirectArguments {
    var baseInstance: UInt32 { fatalError() }
}
public extension MTLDrawPatchIndirectArguments {
    var instanceCount: UInt32 { fatalError() }
}
public extension MTLDrawPatchIndirectArguments {
    var patchCount: UInt32 { fatalError() }
}
public extension MTLDrawPatchIndirectArguments {
    var patchStart: UInt32 { fatalError() }
}
public extension MTLDrawPrimitivesIndirectArguments {
    var baseInstance: UInt32 { fatalError() }
}
public extension MTLDrawPrimitivesIndirectArguments {
    var instanceCount: UInt32 { fatalError() }
}
public extension MTLDrawPrimitivesIndirectArguments {
    var vertexCount: UInt32 { fatalError() }
}
public extension MTLDrawPrimitivesIndirectArguments {
    var vertexStart: UInt32 { fatalError() }
}
public extension MTLDrawable {
    func addPresentedHandler(_ block: @escaping MTLDrawablePresentedHandler) { fatalError() }
}
public extension MTLDrawable {
    var drawableID: Int { fatalError() }
}
public extension MTLDrawable {
    func present() { fatalError() }
}
public extension MTLDrawable {
    func present(afterMinimumDuration duration: CFTimeInterval) { fatalError() }
}
public extension MTLDrawable {
    func present(at presentationTime: CFTimeInterval) { fatalError() }
}
public extension MTLDrawable {
    var presentedTime: CFTimeInterval { fatalError() }
}
public extension MTLDynamicLibrary {
    var device: MTLDevice { fatalError() }
}
public extension MTLDynamicLibrary {
    var installName: String { fatalError() }
}
public extension MTLDynamicLibrary {
    var label: String? { get { fatalError() } set { fatalError() } }
}
public extension MTLDynamicLibrary {
    func serialize(to url: URL) throws { fatalError() }
}
public extension MTLEvent {
    var device: (MTLDevice)? { fatalError() }
}
public extension MTLEvent {
    var label: String? { get { fatalError() } set { fatalError() } }
}
public extension MTLFeatureSet {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLFeatureSet {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLFeatureSet {
    var hashValue: Int { fatalError() }
}
public extension MTLFeatureSet {
    static var osx_GPUFamily1_v1: MTLFeatureSet { fatalError() }
}
public extension MTLFeatureSet {
    static var osx_GPUFamily1_v2: MTLFeatureSet { fatalError() }
}
public extension MTLFeatureSet {
    static var osx_ReadWriteTextureTier2: MTLFeatureSet { fatalError() }
}
public extension MTLFence {
    var device: MTLDevice { fatalError() }
}
public extension MTLFence {
    var label: String? { get { fatalError() } set { fatalError() } }
}
public extension MTLFunction {
    var device: MTLDevice { fatalError() }
}
public extension MTLFunction {
    var functionConstantsDictionary: [String : MTLFunctionConstant] { fatalError() }
}
public extension MTLFunction {
    func makeArgumentEncoder(bufferIndex: Int) -> MTLArgumentEncoder { fatalError() }
}
public extension MTLFunction {
    func makeArgumentEncoder(bufferIndex: Int, reflection: AutoreleasingUnsafeMutablePointer<MTLAutoreleasedArgument?>?) -> MTLArgumentEncoder { fatalError() }
}
public extension MTLFunction {
    var options: MTLFunctionOptions { fatalError() }
}
public extension MTLFunction {
    var patchControlPointCount: Int { fatalError() }
}
public extension MTLFunction {
    var patchType: MTLPatchType { fatalError() }
}
public extension MTLFunction {
    var stageInputAttributes: [MTLAttribute]? { fatalError() }
}
public extension MTLFunction {
    var vertexAttributes: [MTLVertexAttribute]? { fatalError() }
}
public extension MTLFunctionConstantValues {
    func reset() { fatalError() }
}
public extension MTLFunctionConstantValues {
    func setConstantValue(_ value: UnsafeRawPointer, type: MTLDataType, index: Int) { fatalError() }
}
public extension MTLFunctionConstantValues {
    func setConstantValue(_ value: UnsafeRawPointer, type: MTLDataType, withName name: String) { fatalError() }
}
public extension MTLFunctionConstantValues {
    func setConstantValues(_ values: UnsafeRawPointer, type: MTLDataType, range: Range<Int>) { fatalError() }
}
public extension MTLFunctionDescriptor {
    var binaryArchives: [MTLBinaryArchive]? { get { fatalError() } set { fatalError() } }
}
public extension MTLFunctionDescriptor {
    var constantValues: MTLFunctionConstantValues? { get { fatalError() } set { fatalError() } }
}
public extension MTLFunctionDescriptor {
    var name: String? { get { fatalError() } set { fatalError() } }
}
public extension MTLFunctionDescriptor {
    var options: MTLFunctionOptions { get { fatalError() } set { fatalError() } }
}
public extension MTLFunctionDescriptor {
    var specializedName: String? { get { fatalError() } set { fatalError() } }
}
public extension MTLFunctionHandle {
    var device: MTLDevice { fatalError() }
}
public extension MTLFunctionHandle {
    var functionType: MTLFunctionType { fatalError() }
}
public extension MTLFunctionHandle {
    var name: String { fatalError() }
}
public extension MTLFunctionLog {
    var debugLocation: (MTLFunctionLogDebugLocation)? { fatalError() }
}
public extension MTLFunctionLog {
    var encoderLabel: String? { fatalError() }
}
public extension MTLFunctionLog {
    var function: (MTLFunction)? { fatalError() }
}
public extension MTLFunctionLog {
    var type: MTLFunctionLogType { fatalError() }
}
public extension MTLFunctionLogDebugLocation {
    var column: Int { fatalError() }
}
public extension MTLFunctionLogDebugLocation {
    var functionName: String? { fatalError() }
}
public extension MTLFunctionLogDebugLocation {
    var line: Int { fatalError() }
}
public extension MTLFunctionLogDebugLocation {
    var url: URL? { fatalError() }
}
public extension MTLFunctionLogType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLFunctionLogType {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLFunctionLogType {
    var hashValue: Int { fatalError() }
}
public extension MTLFunctionOptions {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLFunctionOptions {
    static var compileToBinary: MTLFunctionOptions { fatalError() }
}
public extension MTLFunctionOptions {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension MTLFunctionOptions {
    static var failOnBinaryArchiveMiss: MTLFunctionOptions { fatalError() }
}
public extension MTLFunctionOptions {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension MTLFunctionOptions {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension MTLFunctionOptions {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension MTLFunctionOptions {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension MTLFunctionOptions {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension MTLFunctionOptions {
    var isEmpty: Bool { fatalError() }
}
public extension MTLFunctionOptions {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLFunctionOptions {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLFunctionOptions {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLFunctionOptions {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLFunctionOptions {
    static var storeFunctionInMetalPipelinesScript: MTLFunctionOptions { fatalError() }
}
public extension MTLFunctionOptions {
    static var storeFunctionInMetalScript: MTLFunctionOptions { fatalError() }
}
public extension MTLFunctionOptions {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension MTLFunctionOptions {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension MTLFunctionOptions {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension MTLFunctionOptions {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension MTLFunctionStitchingFunctionNode {
    var arguments: [MTLFunctionStitchingNode] { get { fatalError() } set { fatalError() } }
}
public extension MTLFunctionStitchingFunctionNode {
    var controlDependencies: [MTLFunctionStitchingFunctionNode] { get { fatalError() } set { fatalError() } }
}
public extension MTLFunctionStitchingFunctionNode {
    var name: String { get { fatalError() } set { fatalError() } }
}
public extension MTLFunctionStitchingGraph {
    var attributes: [MTLFunctionStitchingAttribute] { get { fatalError() } set { fatalError() } }
}
public extension MTLFunctionStitchingGraph {
    var functionName: String { get { fatalError() } set { fatalError() } }
}
public extension MTLFunctionStitchingGraph {
    var nodes: [MTLFunctionStitchingFunctionNode] { get { fatalError() } set { fatalError() } }
}
public extension MTLFunctionStitchingGraph {
    var outputNode: MTLFunctionStitchingFunctionNode? { get { fatalError() } set { fatalError() } }
}
public extension MTLFunctionStitchingInputNode {
    var argumentIndex: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLGPUFamily {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLGPUFamily {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLGPUFamily {
    var hashValue: Int { fatalError() }
}
public extension MTLHazardTrackingMode {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLHazardTrackingMode {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLHazardTrackingMode {
    var hashValue: Int { fatalError() }
}
public extension MTLHeap {
    var cpuCacheMode: MTLCPUCacheMode { fatalError() }
}
public extension MTLHeap {
    var currentAllocatedSize: Int { fatalError() }
}
public extension MTLHeap {
    var device: MTLDevice { fatalError() }
}
public extension MTLHeap {
    var hazardTrackingMode: MTLHazardTrackingMode { fatalError() }
}
public extension MTLHeap {
    var label: String? { get { fatalError() } set { fatalError() } }
}
public extension MTLHeap {
    func makeAccelerationStructure(descriptor: MTLAccelerationStructureDescriptor) -> (MTLAccelerationStructure)? { fatalError() }
}
public extension MTLHeap {
    func makeAccelerationStructure(descriptor: MTLAccelerationStructureDescriptor, offset: Int) -> (MTLAccelerationStructure)? { fatalError() }
}
public extension MTLHeap {
    func makeAccelerationStructure(size: Int) -> (MTLAccelerationStructure)? { fatalError() }
}
public extension MTLHeap {
    func makeAccelerationStructure(size: Int, offset: Int) -> (MTLAccelerationStructure)? { fatalError() }
}
public extension MTLHeap {
    func makeBuffer(length: Int, options: MTLResourceOptions ) -> (MTLBuffer)? { fatalError() }
}
public extension MTLHeap {
    func makeTexture(descriptor: MTLTextureDescriptor) -> (MTLTexture)? { fatalError() }
}
public extension MTLHeap {
    func makeTexture(descriptor: MTLTextureDescriptor, offset: Int) -> (MTLTexture)? { fatalError() }
}
public extension MTLHeap {
    func maxAvailableSize(alignment: Int) -> Int { fatalError() }
}
public extension MTLHeap {
    var resourceOptions: MTLResourceOptions { fatalError() }
}
public extension MTLHeap {
    func setPurgeableState(_ state: MTLPurgeableState) -> MTLPurgeableState { fatalError() }
}
public extension MTLHeap {
    var size: Int { fatalError() }
}
public extension MTLHeap {
    var storageMode: MTLStorageMode { fatalError() }
}
public extension MTLHeap {
    var type: MTLHeapType { fatalError() }
}
public extension MTLHeap {
    var usedSize: Int { fatalError() }
}
public extension MTLHeapDescriptor {
    var cpuCacheMode: MTLCPUCacheMode { get { fatalError() } set { fatalError() } }
}
public extension MTLHeapDescriptor {
    var hazardTrackingMode: MTLHazardTrackingMode { get { fatalError() } set { fatalError() } }
}
public extension MTLHeapDescriptor {
    var resourceOptions: MTLResourceOptions { get { fatalError() } set { fatalError() } }
}
public extension MTLHeapDescriptor {
    var size: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLHeapDescriptor {
    var sparsePageSize: MTLSparsePageSize { get { fatalError() } set { fatalError() } }
}
public extension MTLHeapDescriptor {
    var storageMode: MTLStorageMode { get { fatalError() } set { fatalError() } }
}
public extension MTLHeapDescriptor {
    var type: MTLHeapType { get { fatalError() } set { fatalError() } }
}
public extension MTLHeapType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLHeapType {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLHeapType {
    var hashValue: Int { fatalError() }
}
public extension MTLIOCommandBuffer {
    func addBarrier() { fatalError() }
}
public extension MTLIOCommandBuffer {
    func addCompletedHandler(_ block: @escaping MTLIOCommandBufferHandler) { fatalError() }
}
public extension MTLIOCommandBuffer {
    func commit() { fatalError() }
}
public extension MTLIOCommandBuffer {
    func copyStatus(buffer: MTLBuffer, offset: Int) { fatalError() }
}
public extension MTLIOCommandBuffer {
    func enqueue() { fatalError() }
}
public extension MTLIOCommandBuffer {
    var error: (any Error)? { fatalError() }
}
public extension MTLIOCommandBuffer {
    var label: String? { get { fatalError() } set { fatalError() } }
}
public extension MTLIOCommandBuffer {
    func load(_ buffer: MTLBuffer, offset: Int, size: Int, sourceHandle: MTLIOFileHandle, sourceHandleOffset: Int) { fatalError() }
}
public extension MTLIOCommandBuffer {
    func load(_ texture: MTLTexture, slice: Int, level: Int, size: MTLSize, sourceBytesPerRow: Int, sourceBytesPerImage: Int, destinationOrigin: MTLOrigin, sourceHandle: MTLIOFileHandle, sourceHandleOffset: Int) { fatalError() }
}
public extension MTLIOCommandBuffer {
    func loadBytes(_ pointer: UnsafeMutableRawPointer, size: Int, sourceHandle: MTLIOFileHandle, sourceHandleOffset: Int) { fatalError() }
}
public extension MTLIOCommandBuffer {
    func popDebugGroup() { fatalError() }
}
public extension MTLIOCommandBuffer {
    func pushDebugGroup(_ string: String) { fatalError() }
}
public extension MTLIOCommandBuffer {
    func signalEvent(_ event: MTLSharedEvent, value: UInt64) { fatalError() }
}
public extension MTLIOCommandBuffer {
    var status: MTLIOStatus { fatalError() }
}
public extension MTLIOCommandBuffer {
    func tryCancel() { fatalError() }
}
public extension MTLIOCommandBuffer {
    func waitForEvent(_ event: MTLSharedEvent, value: UInt64) { fatalError() }
}
public extension MTLIOCommandBuffer {
    func waitUntilCompleted() { fatalError() }
}
public extension MTLIOCommandQueue {
    func enqueueBarrier() { fatalError() }
}
public extension MTLIOCommandQueue {
    var label: String? { get { fatalError() } set { fatalError() } }
}
public extension MTLIOCommandQueue {
    func makeCommandBuffer() -> MTLIOCommandBuffer { fatalError() }
}
public extension MTLIOCommandQueue {
    func makeCommandBufferWithUnretainedReferences() -> MTLIOCommandBuffer { fatalError() }
}
public extension MTLIOCommandQueueDescriptor {
    var maxCommandBufferCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLIOCommandQueueDescriptor {
    var maxCommandsInFlight: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLIOCommandQueueDescriptor {
    var priority: MTLIOPriority { get { fatalError() } set { fatalError() } }
}
public extension MTLIOCommandQueueDescriptor {
    var scratchBufferAllocator: (MTLIOScratchBufferAllocator)? { get { fatalError() } set { fatalError() } }
}
public extension MTLIOCommandQueueDescriptor {
    var type: MTLIOCommandQueueType { get { fatalError() } set { fatalError() } }
}
public extension MTLIOCommandQueueType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLIOCommandQueueType {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLIOCommandQueueType {
    var hashValue: Int { fatalError() }
}
public extension MTLIOCompressionMethod {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLIOCompressionMethod {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLIOCompressionMethod {
    var hashValue: Int { fatalError() }
}
public extension MTLIOCompressionStatus {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLIOCompressionStatus {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLIOCompressionStatus {
    var hashValue: Int { fatalError() }
}
public extension MTLIOFileHandle {
    var label: String? { get { fatalError() } set { fatalError() } }
}
public extension MTLIOPriority {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLIOPriority {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLIOPriority {
    var hashValue: Int { fatalError() }
}
public extension MTLIOScratchBuffer {
    var buffer: MTLBuffer { fatalError() }
}
public extension MTLIOScratchBufferAllocator {
    func makeScratchBuffer(minimumSize: Int) -> (MTLIOScratchBuffer)? { fatalError() }
}
public extension MTLIOStatus {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLIOStatus {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLIOStatus {
    var hashValue: Int { fatalError() }
}
public extension MTLIndirectAccelerationStructureInstanceDescriptor {
    var accelerationStructureID: MTLResourceID { fatalError() }
}
public extension MTLIndirectAccelerationStructureInstanceDescriptor {
    var intersectionFunctionTableOffset: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectAccelerationStructureInstanceDescriptor {
    var mask: UInt32 { fatalError() }
}
public extension MTLIndirectAccelerationStructureInstanceDescriptor {
    var options: MTLAccelerationStructureInstanceOptions { fatalError() }
}
public extension MTLIndirectAccelerationStructureInstanceDescriptor {
    var transformationMatrix: MTLPackedFloat4x3 { fatalError() }
}
public extension MTLIndirectAccelerationStructureInstanceDescriptor {
    var userID: UInt32 { fatalError() }
}
public extension MTLIndirectAccelerationStructureMotionInstanceDescriptor {
    var accelerationStructureID: MTLResourceID { fatalError() }
}
public extension MTLIndirectAccelerationStructureMotionInstanceDescriptor {
    var intersectionFunctionTableOffset: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectAccelerationStructureMotionInstanceDescriptor {
    var mask: UInt32 { fatalError() }
}
public extension MTLIndirectAccelerationStructureMotionInstanceDescriptor {
    var motionEndBorderMode: MTLMotionBorderMode { fatalError() }
}
public extension MTLIndirectAccelerationStructureMotionInstanceDescriptor {
    var motionEndTime: Float { fatalError() }
}
public extension MTLIndirectAccelerationStructureMotionInstanceDescriptor {
    var motionStartBorderMode: MTLMotionBorderMode { fatalError() }
}
public extension MTLIndirectAccelerationStructureMotionInstanceDescriptor {
    var motionStartTime: Float { fatalError() }
}
public extension MTLIndirectAccelerationStructureMotionInstanceDescriptor {
    var motionTransformsCount: UInt32 { fatalError() }
}
public extension MTLIndirectAccelerationStructureMotionInstanceDescriptor {
    var motionTransformsStartIndex: UInt32 { fatalError() }
}
public extension MTLIndirectAccelerationStructureMotionInstanceDescriptor {
    var options: MTLAccelerationStructureInstanceOptions { fatalError() }
}
public extension MTLIndirectAccelerationStructureMotionInstanceDescriptor {
    var userID: UInt32 { fatalError() }
}
public extension MTLIndirectCommandBuffer {
    var gpuResourceID: MTLResourceID { fatalError() }
}
public extension MTLIndirectCommandBuffer {
    func indirectComputeCommandAt(_ commandIndex: Int) -> MTLIndirectComputeCommand { fatalError() }
}
public extension MTLIndirectCommandBuffer {
    func indirectRenderCommandAt(_ commandIndex: Int) -> MTLIndirectRenderCommand { fatalError() }
}
public extension MTLIndirectCommandBuffer {
    func reset(_ range: Range<Int>) { fatalError() }
}
public extension MTLIndirectCommandBuffer {
    var size: Int { fatalError() }
}
public extension MTLIndirectCommandBufferDescriptor {
    var commandTypes: MTLIndirectCommandType { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectCommandBufferDescriptor {
    var inheritBuffers: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectCommandBufferDescriptor {
    var inheritPipelineState: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectCommandBufferDescriptor {
    var maxFragmentBufferBindCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectCommandBufferDescriptor {
    var maxKernelBufferBindCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectCommandBufferDescriptor {
    var maxKernelThreadgroupMemoryBindCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectCommandBufferDescriptor {
    var maxMeshBufferBindCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectCommandBufferDescriptor {
    var maxObjectBufferBindCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectCommandBufferDescriptor {
    var maxObjectThreadgroupMemoryBindCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectCommandBufferDescriptor {
    var maxVertexBufferBindCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectCommandBufferDescriptor {
    var supportDynamicAttributeStride: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectCommandBufferDescriptor {
    var supportRayTracing: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectCommandBufferExecutionRange {
    var length: UInt32 { fatalError() }
}
public extension MTLIndirectCommandBufferExecutionRange {
    var location: UInt32 { fatalError() }
}
public extension MTLIndirectCommandType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLIndirectCommandType {
    static var concurrentDispatch: MTLIndirectCommandType { fatalError() }
}
public extension MTLIndirectCommandType {
    static var concurrentDispatchThreads: MTLIndirectCommandType { fatalError() }
}
public extension MTLIndirectCommandType {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension MTLIndirectCommandType {
    static var draw: MTLIndirectCommandType { fatalError() }
}
public extension MTLIndirectCommandType {
    static var drawIndexed: MTLIndirectCommandType { fatalError() }
}
public extension MTLIndirectCommandType {
    static var drawIndexedPatches: MTLIndirectCommandType { fatalError() }
}
public extension MTLIndirectCommandType {
    static var drawMeshThreadgroups: MTLIndirectCommandType { fatalError() }
}
public extension MTLIndirectCommandType {
    static var drawMeshThreads: MTLIndirectCommandType { fatalError() }
}
public extension MTLIndirectCommandType {
    static var drawPatches: MTLIndirectCommandType { fatalError() }
}
public extension MTLIndirectCommandType {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension MTLIndirectCommandType {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension MTLIndirectCommandType {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension MTLIndirectCommandType {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension MTLIndirectCommandType {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension MTLIndirectCommandType {
    var isEmpty: Bool { fatalError() }
}
public extension MTLIndirectCommandType {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLIndirectCommandType {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLIndirectCommandType {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLIndirectCommandType {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLIndirectCommandType {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension MTLIndirectCommandType {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension MTLIndirectCommandType {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension MTLIndirectCommandType {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension MTLIndirectComputeCommand {
    func clearBarrier() { fatalError() }
}
public extension MTLIndirectComputeCommand {
    func concurrentDispatchThreadgroups(_ threadgroupsPerGrid: MTLSize, threadsPerThreadgroup: MTLSize) { fatalError() }
}
public extension MTLIndirectComputeCommand {
    func concurrentDispatchThreads(_ threadsPerGrid: MTLSize, threadsPerThreadgroup: MTLSize) { fatalError() }
}
public extension MTLIndirectComputeCommand {
    func reset() { fatalError() }
}
public extension MTLIndirectComputeCommand {
    func setBarrier() { fatalError() }
}
public extension MTLIndirectComputeCommand {
    func setComputePipelineState(_ pipelineState: MTLComputePipelineState) { fatalError() }
}
public extension MTLIndirectComputeCommand {
    func setImageblockWidth(_ width: Int, height: Int) { fatalError() }
}
public extension MTLIndirectComputeCommand {
    func setKernelBuffer(_ buffer: MTLBuffer, offset: Int, at index: Int) { fatalError() }
}
public extension MTLIndirectComputeCommand {
    func setKernelBuffer(_ buffer: MTLBuffer, offset: Int, attributeStride stride: Int, at index: Int) { fatalError() }
}
public extension MTLIndirectComputeCommand {
    func setStageInRegion(_ region: MTLRegion) { fatalError() }
}
public extension MTLIndirectComputeCommand {
    func setThreadgroupMemoryLength(_ length: Int, index: Int) { fatalError() }
}
public extension MTLIndirectInstanceAccelerationStructureDescriptor {
    var instanceCountBuffer: (MTLBuffer)? { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectInstanceAccelerationStructureDescriptor {
    var instanceCountBufferOffset: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectInstanceAccelerationStructureDescriptor {
    var instanceDescriptorBuffer: (MTLBuffer)? { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectInstanceAccelerationStructureDescriptor {
    var instanceDescriptorBufferOffset: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectInstanceAccelerationStructureDescriptor {
    var instanceDescriptorStride: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectInstanceAccelerationStructureDescriptor {
    var instanceDescriptorType: MTLAccelerationStructureInstanceDescriptorType { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectInstanceAccelerationStructureDescriptor {
    var instanceTransformationMatrixLayout: MTLMatrixLayout { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectInstanceAccelerationStructureDescriptor {
    var maxInstanceCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectInstanceAccelerationStructureDescriptor {
    var maxMotionTransformCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectInstanceAccelerationStructureDescriptor {
    var motionTransformBuffer: (MTLBuffer)? { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectInstanceAccelerationStructureDescriptor {
    var motionTransformBufferOffset: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectInstanceAccelerationStructureDescriptor {
    var motionTransformCountBuffer: (MTLBuffer)? { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectInstanceAccelerationStructureDescriptor {
    var motionTransformCountBufferOffset: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectInstanceAccelerationStructureDescriptor {
    var motionTransformStride: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectInstanceAccelerationStructureDescriptor {
    var motionTransformType: MTLTransformType { get { fatalError() } set { fatalError() } }
}
public extension MTLIndirectRenderCommand {
    func clearBarrier() { fatalError() }
}
public extension MTLIndirectRenderCommand {
    func drawIndexedPatches(_ numberOfPatchControlPoints: Int, patchStart: Int, patchCount: Int, patchIndexBuffer: (MTLBuffer)?, patchIndexBufferOffset: Int, controlPointIndexBuffer: MTLBuffer, controlPointIndexBufferOffset: Int, instanceCount: Int, baseInstance: Int, tessellationFactorBuffer buffer: MTLBuffer, tessellationFactorBufferOffset offset: Int, tessellationFactorBufferInstanceStride instanceStride: Int) { fatalError() }
}
public extension MTLIndirectRenderCommand {
    func drawIndexedPrimitives(_ primitiveType: MTLPrimitiveType, indexCount: Int, indexType: MTLIndexType, indexBuffer: MTLBuffer, indexBufferOffset: Int, instanceCount: Int, baseVertex: Int, baseInstance: Int) { fatalError() }
}
public extension MTLIndirectRenderCommand {
    func drawMeshThreadgroups(_ threadgroupsPerGrid: MTLSize, threadsPerObjectThreadgroup: MTLSize, threadsPerMeshThreadgroup: MTLSize) { fatalError() }
}
public extension MTLIndirectRenderCommand {
    func drawMeshThreads(_ threadsPerGrid: MTLSize, threadsPerObjectThreadgroup: MTLSize, threadsPerMeshThreadgroup: MTLSize) { fatalError() }
}
public extension MTLIndirectRenderCommand {
    func drawPatches(_ numberOfPatchControlPoints: Int, patchStart: Int, patchCount: Int, patchIndexBuffer: (MTLBuffer)?, patchIndexBufferOffset: Int, instanceCount: Int, baseInstance: Int, tessellationFactorBuffer buffer: MTLBuffer, tessellationFactorBufferOffset offset: Int, tessellationFactorBufferInstanceStride instanceStride: Int) { fatalError() }
}
public extension MTLIndirectRenderCommand {
    func drawPrimitives(_ primitiveType: MTLPrimitiveType, vertexStart: Int, vertexCount: Int, instanceCount: Int, baseInstance: Int) { fatalError() }
}
public extension MTLIndirectRenderCommand {
    func reset() { fatalError() }
}
public extension MTLIndirectRenderCommand {
    func setBarrier() { fatalError() }
}
public extension MTLIndirectRenderCommand {
    func setFragmentBuffer(_ buffer: MTLBuffer, offset: Int, at index: Int) { fatalError() }
}
public extension MTLIndirectRenderCommand {
    func setMeshBuffer(_ buffer: MTLBuffer, offset: Int, at index: Int) { fatalError() }
}
public extension MTLIndirectRenderCommand {
    func setObjectBuffer(_ buffer: MTLBuffer, offset: Int, at index: Int) { fatalError() }
}
public extension MTLIndirectRenderCommand {
    func setObjectThreadgroupMemoryLength(_ length: Int, index: Int) { fatalError() }
}
public extension MTLIndirectRenderCommand {
    func setRenderPipelineState(_ pipelineState: MTLRenderPipelineState) { fatalError() }
}
public extension MTLIndirectRenderCommand {
    func setVertexBuffer(_ buffer: MTLBuffer, offset: Int, at index: Int) { fatalError() }
}
public extension MTLIndirectRenderCommand {
    func setVertexBuffer(_ buffer: MTLBuffer, offset: Int, attributeStride stride: Int, at index: Int) { fatalError() }
}
public extension MTLInstanceAccelerationStructureDescriptor {
    var instanceCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLInstanceAccelerationStructureDescriptor {
    var instanceDescriptorBuffer: (MTLBuffer)? { get { fatalError() } set { fatalError() } }
}
public extension MTLInstanceAccelerationStructureDescriptor {
    var instanceDescriptorBufferOffset: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLInstanceAccelerationStructureDescriptor {
    var instanceDescriptorStride: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLInstanceAccelerationStructureDescriptor {
    var instanceDescriptorType: MTLAccelerationStructureInstanceDescriptorType { get { fatalError() } set { fatalError() } }
}
public extension MTLInstanceAccelerationStructureDescriptor {
    var instanceTransformationMatrixLayout: MTLMatrixLayout { get { fatalError() } set { fatalError() } }
}
public extension MTLInstanceAccelerationStructureDescriptor {
    var instancedAccelerationStructures: [MTLAccelerationStructure]? { get { fatalError() } set { fatalError() } }
}
public extension MTLInstanceAccelerationStructureDescriptor {
    var motionTransformBuffer: (MTLBuffer)? { get { fatalError() } set { fatalError() } }
}
public extension MTLInstanceAccelerationStructureDescriptor {
    var motionTransformBufferOffset: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLInstanceAccelerationStructureDescriptor {
    var motionTransformCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLInstanceAccelerationStructureDescriptor {
    var motionTransformStride: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLInstanceAccelerationStructureDescriptor {
    var motionTransformType: MTLTransformType { get { fatalError() } set { fatalError() } }
}
public extension MTLIntersectionFunctionSignature {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLIntersectionFunctionSignature {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension MTLIntersectionFunctionSignature {
    static var curveData: MTLIntersectionFunctionSignature { fatalError() }
}
public extension MTLIntersectionFunctionSignature {
    static var extendedLimits: MTLIntersectionFunctionSignature { fatalError() }
}
public extension MTLIntersectionFunctionSignature {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension MTLIntersectionFunctionSignature {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension MTLIntersectionFunctionSignature {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension MTLIntersectionFunctionSignature {
    static var instanceMotion: MTLIntersectionFunctionSignature { fatalError() }
}
public extension MTLIntersectionFunctionSignature {
    static var instancing: MTLIntersectionFunctionSignature { fatalError() }
}
public extension MTLIntersectionFunctionSignature {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension MTLIntersectionFunctionSignature {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension MTLIntersectionFunctionSignature {
    var isEmpty: Bool { fatalError() }
}
public extension MTLIntersectionFunctionSignature {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLIntersectionFunctionSignature {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLIntersectionFunctionSignature {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLIntersectionFunctionSignature {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLIntersectionFunctionSignature {
    static var maxLevels: MTLIntersectionFunctionSignature { fatalError() }
}
public extension MTLIntersectionFunctionSignature {
    static var primitiveMotion: MTLIntersectionFunctionSignature { fatalError() }
}
public extension MTLIntersectionFunctionSignature {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension MTLIntersectionFunctionSignature {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension MTLIntersectionFunctionSignature {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension MTLIntersectionFunctionSignature {
    static var triangleData: MTLIntersectionFunctionSignature { fatalError() }
}
public extension MTLIntersectionFunctionSignature {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension MTLIntersectionFunctionSignature {
    static var worldSpaceData: MTLIntersectionFunctionSignature { fatalError() }
}
public extension MTLIntersectionFunctionTable {
    var gpuResourceID: MTLResourceID { fatalError() }
}
public extension MTLIntersectionFunctionTable {
    func setBuffer(_ buffer: (MTLBuffer)?, offset: Int, index: Int) { fatalError() }
}
public extension MTLIntersectionFunctionTable {
    func setBuffers(_ buffers: [(MTLBuffer)?], offsets: [Int], range: Range<Int>) { fatalError() }
}
public extension MTLIntersectionFunctionTable {
    func setFunction(_ function: (MTLFunctionHandle)?, index: Int) { fatalError() }
}
public extension MTLIntersectionFunctionTable {
    func setFunctions(_ functions: [(MTLFunctionHandle)?], range: Range<Int>) { fatalError() }
}
public extension MTLIntersectionFunctionTable {
    func setOpaqueCurveIntersectionFunction(signature: MTLIntersectionFunctionSignature, index: Int) { fatalError() }
}
public extension MTLIntersectionFunctionTable {
    func setOpaqueCurveIntersectionFunction(signature: MTLIntersectionFunctionSignature, range: NSRange) { fatalError() }
}
public extension MTLIntersectionFunctionTable {
    func setOpaqueTriangleIntersectionFunction(signature: MTLIntersectionFunctionSignature, index: Int) { fatalError() }
}
public extension MTLIntersectionFunctionTable {
    func setOpaqueTriangleIntersectionFunction(signature: MTLIntersectionFunctionSignature, range: NSRange) { fatalError() }
}
public extension MTLIntersectionFunctionTable {
    func setVisibleFunctionTable(_ functionTable: (MTLVisibleFunctionTable)?, bufferIndex: Int) { fatalError() }
}
public extension MTLIntersectionFunctionTable {
    func setVisibleFunctionTables(_ functionTables: [(MTLVisibleFunctionTable)?], bufferRange: Range<Int>) { fatalError() }
}
public extension MTLIntersectionFunctionTableDescriptor {
    var functionCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLLanguageVersion {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLLanguageVersion {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLLanguageVersion {
    var hashValue: Int { fatalError() }
}
public extension MTLLibrary {
    var device: MTLDevice { fatalError() }
}
public extension MTLLibrary {
    var installName: String? { fatalError() }
}
public extension MTLLibrary {
    var label: String? { get { fatalError() } set { fatalError() } }
}
public extension MTLLibrary {
    func makeIntersectionFunction(descriptor: MTLIntersectionFunctionDescriptor) throws -> MTLFunction { fatalError() }
}
public extension MTLLibrary {
    func makeIntersectionFunction(descriptor: MTLIntersectionFunctionDescriptor, completionHandler: @escaping @Sendable ((MTLFunction)?, (any Error)?) -> Void) { fatalError() }
}
public extension MTLLibrary {
    var type: MTLLibraryType { fatalError() }
}
public extension MTLLibraryOptimizationLevel {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLLibraryOptimizationLevel {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLLibraryOptimizationLevel {
    var hashValue: Int { fatalError() }
}
public extension MTLLibraryType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLLibraryType {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLLibraryType {
    var hashValue: Int { fatalError() }
}
public extension MTLLinkedFunctions {
    var binaryFunctions: [MTLFunction]? { get { fatalError() } set { fatalError() } }
}
public extension MTLLinkedFunctions {
    var functions: [MTLFunction]? { get { fatalError() } set { fatalError() } }
}
public extension MTLLinkedFunctions {
    var groups: [String : [MTLFunction]]? { get { fatalError() } set { fatalError() } }
}
public extension MTLLinkedFunctions {
    var privateFunctions: [MTLFunction]? { get { fatalError() } set { fatalError() } }
}
public extension MTLLogContainer { typealias Element = MTLFunctionLog }
public extension MTLLogContainer {
    func allSatisfy(_ predicate: (Self.Element) throws -> Bool) rethrows -> Bool { fatalError() }
}
public extension MTLLogContainer {
    func compactMap<ElementOfResult>(_ transform: (Self.Element) throws -> ElementOfResult?) rethrows -> [ElementOfResult] { fatalError() }
}
public extension MTLLogContainer {
    func contains(where predicate: (Self.Element) throws -> Bool) rethrows -> Bool { fatalError() }
}
public extension MTLLogContainer {
    func count<E>(where predicate: (Self.Element) throws(E) -> Bool) throws(E) -> Int where E : Error { fatalError() }
}
public extension MTLLogContainer {
    func dropLast(_ k: Int = 1) -> [Self.Element] { fatalError() }
}
public extension MTLLogContainer {
    func elementsEqual<OtherSequence>(_ other: OtherSequence, by areEquivalent: (Self.Element, OtherSequence.Element) throws -> Bool) rethrows -> Bool where OtherSequence : Sequence { fatalError() }
}
public extension MTLLogContainer {
    func filter(_ isIncluded: (Self.Element) throws -> Bool) rethrows -> [Self.Element] { fatalError() }
}
public extension MTLLogContainer {
    func first(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Element? { fatalError() }
}
public extension MTLLogContainer {
    func flatMap<SegmentOfResult>(_ transform: (Self.Element) throws -> SegmentOfResult) rethrows -> [SegmentOfResult.Element] where SegmentOfResult : Sequence { fatalError() }
}
public extension MTLLogContainer {
    func forEach(_ body: (Self.Element) throws -> Void) rethrows { fatalError() }
}
public extension MTLLogContainer {
    func formatted<S>(_ style: S) -> S.FormatOutput where Self == S.FormatInput, S : FormatStyle { fatalError() }
}
public extension MTLLogContainer {
    func lexicographicallyPrecedes<OtherSequence>(_ other: OtherSequence, by areInIncreasingOrder: (Self.Element, Self.Element) throws -> Bool) rethrows -> Bool where OtherSequence : Sequence, Self.Element == OtherSequence.Element { fatalError() }
}
public extension MTLLogContainer {
    func map<T, E>(_ transform: (Self.Element) throws(E) -> T) throws(E) -> [T] where E : Error { fatalError() }
}
public extension MTLLogContainer {
    func prefix(while predicate: (Self.Element) throws -> Bool) rethrows -> [Self.Element] { fatalError() }
}
public extension MTLLogContainer {
    func reduce<Result>(_ initialResult: Result, _ nextPartialResult: (Result, Self.Element) throws -> Result) rethrows -> Result { fatalError() }
}
public extension MTLLogContainer {
    func reduce<Result>(into initialResult: Result, _ updateAccumulatingResult: (inout Result, Self.Element) throws -> ()) rethrows -> Result { fatalError() }
}
public extension MTLLogContainer {
    func reversed() -> [Self.Element] { fatalError() }
}
public extension MTLLogContainer {
    func shuffled() -> [Self.Element] { fatalError() }
}
public extension MTLLogContainer {
    func shuffled<T>(using generator: inout T) -> [Self.Element] where T : RandomNumberGenerator { fatalError() }
}
public extension MTLLogContainer {
    func sorted(by areInIncreasingOrder: (Self.Element, Self.Element) throws -> Bool) rethrows -> [Self.Element] { fatalError() }
}
public extension MTLLogContainer {
    func sorted<S, Comparator>(using comparators: S) -> [Self.Element] where S : Sequence, Comparator : SortComparator, Comparator == S.Element, Self.Element == Comparator.Compared { fatalError() }
}
public extension MTLLogContainer {
    func split(maxSplits: Int = Int.max, omittingEmptySubsequences: Bool = true, whereSeparator isSeparator: (Self.Element) throws -> Bool) rethrows -> [ArraySlice<Self.Element>] { fatalError() }
}
public extension MTLLogContainer {
    func starts<PossiblePrefix>(with possiblePrefix: PossiblePrefix, by areEquivalent: (Self.Element, PossiblePrefix.Element) throws -> Bool) rethrows -> Bool where PossiblePrefix : Sequence { fatalError() }
}
public extension MTLLogContainer {
    func suffix(_ maxLength: Int) -> [Self.Element] { fatalError() }
}
public extension MTLLogContainer {
    var underestimatedCount: Int { fatalError() }
}
public extension MTLLogContainer {
    func withContiguousStorageIfAvailable<R>(_ body: (UnsafeBufferPointer<Self.Element>) throws -> R) rethrows -> R? { fatalError() }
}
public extension MTLLogLevel {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLLogLevel {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLLogLevel {
    var hashValue: Int { fatalError() }
}
public extension MTLLogState {
    func addLogHandler(_ block: @escaping (String?, String?, MTLLogLevel, String) -> Void) { fatalError() }
}
public extension MTLLogStateDescriptor {
    var bufferSize: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLLogStateDescriptor {
    var level: MTLLogLevel { get { fatalError() } set { fatalError() } }
}
public extension MTLLogStateError {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLLogStateError {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLLogStateError {
    var hashValue: Int { fatalError() }
}
public extension MTLMapIndirectArguments {
    var mipMapLevel: UInt32 { fatalError() }
}
public extension MTLMapIndirectArguments {
    var regionOriginX: UInt32 { fatalError() }
}
public extension MTLMapIndirectArguments {
    var regionOriginY: UInt32 { fatalError() }
}
public extension MTLMapIndirectArguments {
    var regionOriginZ: UInt32 { fatalError() }
}
public extension MTLMapIndirectArguments {
    var regionSizeDepth: UInt32 { fatalError() }
}
public extension MTLMapIndirectArguments {
    var regionSizeHeight: UInt32 { fatalError() }
}
public extension MTLMapIndirectArguments {
    var regionSizeWidth: UInt32 { fatalError() }
}
public extension MTLMapIndirectArguments {
    var sliceId: UInt32 { fatalError() }
}
public extension MTLMathFloatingPointFunctions {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLMathFloatingPointFunctions {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLMathFloatingPointFunctions {
    var hashValue: Int { fatalError() }
}
public extension MTLMathMode {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLMathMode {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLMathMode {
    var hashValue: Int { fatalError() }
}
public extension MTLMatrixLayout {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLMatrixLayout {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLMatrixLayout {
    var hashValue: Int { fatalError() }
}
public extension MTLMeshRenderPipelineDescriptor {
    var binaryArchives: [MTLBinaryArchive]? { get { fatalError() } set { fatalError() } }
}
public extension MTLMeshRenderPipelineDescriptor {
    var colorAttachments: MTLRenderPipelineColorAttachmentDescriptorArray { fatalError() }
}
public extension MTLMeshRenderPipelineDescriptor {
    var depthAttachmentPixelFormat: MTLPixelFormat { get { fatalError() } set { fatalError() } }
}
public extension MTLMeshRenderPipelineDescriptor {
    var fragmentBuffers: MTLPipelineBufferDescriptorArray { fatalError() }
}
public extension MTLMeshRenderPipelineDescriptor {
    var fragmentFunction: (MTLFunction)? { get { fatalError() } set { fatalError() } }
}
public extension MTLMeshRenderPipelineDescriptor {
    var fragmentLinkedFunctions: MTLLinkedFunctions! { get { fatalError() } set { fatalError() } }
}
public extension MTLMeshRenderPipelineDescriptor {
    var isAlphaToCoverageEnabled: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLMeshRenderPipelineDescriptor {
    var isAlphaToOneEnabled: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLMeshRenderPipelineDescriptor {
    var isRasterizationEnabled: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLMeshRenderPipelineDescriptor {
    var label: String? { get { fatalError() } set { fatalError() } }
}
public extension MTLMeshRenderPipelineDescriptor {
    var maxTotalThreadgroupsPerMeshGrid: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLMeshRenderPipelineDescriptor {
    var maxTotalThreadsPerMeshThreadgroup: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLMeshRenderPipelineDescriptor {
    var maxTotalThreadsPerObjectThreadgroup: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLMeshRenderPipelineDescriptor {
    var maxVertexAmplificationCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLMeshRenderPipelineDescriptor {
    var meshBuffers: MTLPipelineBufferDescriptorArray { fatalError() }
}
public extension MTLMeshRenderPipelineDescriptor {
    var meshFunction: (MTLFunction)? { get { fatalError() } set { fatalError() } }
}
public extension MTLMeshRenderPipelineDescriptor {
    var meshLinkedFunctions: MTLLinkedFunctions! { get { fatalError() } set { fatalError() } }
}
public extension MTLMeshRenderPipelineDescriptor {
    var meshThreadgroupSizeIsMultipleOfThreadExecutionWidth: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLMeshRenderPipelineDescriptor {
    var objectBuffers: MTLPipelineBufferDescriptorArray { fatalError() }
}
public extension MTLMeshRenderPipelineDescriptor {
    var objectFunction: (MTLFunction)? { get { fatalError() } set { fatalError() } }
}
public extension MTLMeshRenderPipelineDescriptor {
    var objectLinkedFunctions: MTLLinkedFunctions! { get { fatalError() } set { fatalError() } }
}
public extension MTLMeshRenderPipelineDescriptor {
    var objectThreadgroupSizeIsMultipleOfThreadExecutionWidth: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLMeshRenderPipelineDescriptor {
    var payloadMemoryLength: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLMeshRenderPipelineDescriptor {
    var rasterSampleCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLMeshRenderPipelineDescriptor {
    func reset() { fatalError() }
}
public extension MTLMeshRenderPipelineDescriptor {
    var shaderValidation: MTLShaderValidation { get { fatalError() } set { fatalError() } }
}
public extension MTLMeshRenderPipelineDescriptor {
    var stencilAttachmentPixelFormat: MTLPixelFormat { get { fatalError() } set { fatalError() } }
}
public extension MTLMeshRenderPipelineDescriptor {
    var supportIndirectCommandBuffers: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLMotionBorderMode {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLMotionBorderMode {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLMotionBorderMode {
    var hashValue: Int { fatalError() }
}
public extension MTLMotionKeyframeData {
    var buffer: (MTLBuffer)? { get { fatalError() } set { fatalError() } }
}
public extension MTLMotionKeyframeData {
    var offset: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLMultisampleDepthResolveFilter {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLMultisampleDepthResolveFilter {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLMultisampleDepthResolveFilter {
    var hashValue: Int { fatalError() }
}
public extension MTLMultisampleStencilResolveFilter {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLMultisampleStencilResolveFilter {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLMultisampleStencilResolveFilter {
    var hashValue: Int { fatalError() }
}
public extension MTLMutability {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLMutability {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLMutability {
    var hashValue: Int { fatalError() }
}
public extension MTLObjectPayloadBinding {
    var objectPayloadAlignment: Int { fatalError() }
}
public extension MTLObjectPayloadBinding {
    var objectPayloadDataSize: Int { fatalError() }
}
public extension MTLPackedFloatQuaternion {
    var w: Float { fatalError() }
}
public extension MTLPackedFloatQuaternion {
    var x: Float { fatalError() }
}
public extension MTLPackedFloatQuaternion {
    var y: Float { fatalError() }
}
public extension MTLPackedFloatQuaternion {
    var z: Float { fatalError() }
}
public extension MTLParallelRenderCommandEncoder {
    func makeRenderCommandEncoder() -> (MTLRenderCommandEncoder)? { fatalError() }
}
public extension MTLParallelRenderCommandEncoder {
    func setColorStoreAction(_ storeAction: MTLStoreAction, index colorAttachmentIndex: Int) { fatalError() }
}
public extension MTLParallelRenderCommandEncoder {
    func setColorStoreActionOptions(_ storeActionOptions: MTLStoreActionOptions, index colorAttachmentIndex: Int) { fatalError() }
}
public extension MTLParallelRenderCommandEncoder {
    func setDepthStoreAction(_ storeAction: MTLStoreAction) { fatalError() }
}
public extension MTLParallelRenderCommandEncoder {
    func setDepthStoreActionOptions(_ storeActionOptions: MTLStoreActionOptions) { fatalError() }
}
public extension MTLParallelRenderCommandEncoder {
    func setStencilStoreAction(_ storeAction: MTLStoreAction) { fatalError() }
}
public extension MTLParallelRenderCommandEncoder {
    func setStencilStoreActionOptions(_ storeActionOptions: MTLStoreActionOptions) { fatalError() }
}
public extension MTLPatchType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLPatchType {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLPatchType {
    var hashValue: Int { fatalError() }
}
public extension MTLPipelineBufferDescriptor {
    var mutability: MTLMutability { get { fatalError() } set { fatalError() } }
}
public extension MTLPipelineOption {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLPipelineOption {
    static var argumentInfo: MTLPipelineOption { fatalError() }
}
public extension MTLPipelineOption {
    static var bindingInfo: MTLPipelineOption { fatalError() }
}
public extension MTLPipelineOption {
    static var bufferTypeInfo: MTLPipelineOption { fatalError() }
}
public extension MTLPipelineOption {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension MTLPipelineOption {
    static var failOnBinaryArchiveMiss: MTLPipelineOption { fatalError() }
}
public extension MTLPipelineOption {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension MTLPipelineOption {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension MTLPipelineOption {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension MTLPipelineOption {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension MTLPipelineOption {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension MTLPipelineOption {
    var isEmpty: Bool { fatalError() }
}
public extension MTLPipelineOption {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLPipelineOption {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLPipelineOption {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLPipelineOption {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLPipelineOption {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension MTLPipelineOption {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension MTLPipelineOption {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension MTLPipelineOption {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension MTLPointerType {
    var access: MTLBindingAccess { fatalError() }
}
public extension MTLPointerType {
    var alignment: Int { fatalError() }
}
public extension MTLPointerType {
    var dataSize: Int { fatalError() }
}
public extension MTLPointerType {
    func elementArrayType() -> MTLArrayType? { fatalError() }
}
public extension MTLPointerType {
    var elementIsArgumentBuffer: Bool { fatalError() }
}
public extension MTLPointerType {
    func elementStructType() -> MTLStructType? { fatalError() }
}
public extension MTLPointerType {
    var elementType: MTLDataType { fatalError() }
}
public extension MTLPrimitiveAccelerationStructureDescriptor {
    var geometryDescriptors: [MTLAccelerationStructureGeometryDescriptor]? { get { fatalError() } set { fatalError() } }
}
public extension MTLPrimitiveAccelerationStructureDescriptor {
    var motionEndBorderMode: MTLMotionBorderMode { get { fatalError() } set { fatalError() } }
}
public extension MTLPrimitiveAccelerationStructureDescriptor {
    var motionEndTime: Float { get { fatalError() } set { fatalError() } }
}
public extension MTLPrimitiveAccelerationStructureDescriptor {
    var motionKeyframeCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLPrimitiveAccelerationStructureDescriptor {
    var motionStartBorderMode: MTLMotionBorderMode { get { fatalError() } set { fatalError() } }
}
public extension MTLPrimitiveAccelerationStructureDescriptor {
    var motionStartTime: Float { get { fatalError() } set { fatalError() } }
}
public extension MTLPrimitiveTopologyClass {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLPrimitiveTopologyClass {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLPrimitiveTopologyClass {
    var hashValue: Int { fatalError() }
}
public extension MTLPurgeableState {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLPurgeableState {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLPurgeableState {
    var hashValue: Int { fatalError() }
}
public extension MTLQuadTessellationFactorsHalf {
    var edgeTessellationFactor: (UInt16, UInt16, UInt16, UInt16) { fatalError() }
}
public extension MTLQuadTessellationFactorsHalf {
    var insideTessellationFactor: (UInt16, UInt16) { fatalError() }
}
public extension MTLRasterizationRateLayerDescriptor {
    var horizontal: MTLRasterizationRateSampleArray { fatalError() }
}
public extension MTLRasterizationRateLayerDescriptor {
    var maxSampleCount: MTLSize { fatalError() }
}
public extension MTLRasterizationRateLayerDescriptor {
    var sampleCount: MTLSize { get { fatalError() } set { fatalError() } }
}
public extension MTLRasterizationRateLayerDescriptor {
    var vertical: MTLRasterizationRateSampleArray { fatalError() }
}
public extension MTLRasterizationRateMap {
    func copyParameterData(buffer: MTLBuffer, offset: Int) { fatalError() }
}
public extension MTLRasterizationRateMap {
    var device: MTLDevice { fatalError() }
}
public extension MTLRasterizationRateMap {
    var label: String? { fatalError() }
}
public extension MTLRasterizationRateMap {
    var layerCount: Int { fatalError() }
}
public extension MTLRasterizationRateMap {
    var parameterDataSizeAndAlign: MTLSizeAndAlign { fatalError() }
}
public extension MTLRasterizationRateMap {
    func physicalCoordinates(screenCoordinates: MTLCoordinate2D, layer layerIndex: Int) -> MTLCoordinate2D { fatalError() }
}
public extension MTLRasterizationRateMap {
    var physicalGranularity: MTLSize { fatalError() }
}
public extension MTLRasterizationRateMap {
    func physicalSize(layer layerIndex: Int) -> MTLSize { fatalError() }
}
public extension MTLRasterizationRateMap {
    func screenCoordinates(physicalCoordinates: MTLCoordinate2D, layer layerIndex: Int) -> MTLCoordinate2D { fatalError() }
}
public extension MTLRasterizationRateMap {
    var screenSize: MTLSize { fatalError() }
}
public extension MTLRasterizationRateMapDescriptor {
    var label: String? { get { fatalError() } set { fatalError() } }
}
public extension MTLRasterizationRateMapDescriptor {
    func layer(at layerIndex: Int) -> MTLRasterizationRateLayerDescriptor? { fatalError() }
}
public extension MTLRasterizationRateMapDescriptor {
    var layerCount: Int { fatalError() }
}
public extension MTLRasterizationRateMapDescriptor {
    var layers: MTLRasterizationRateLayerArray { fatalError() }
}
public extension MTLRasterizationRateMapDescriptor {
    var screenSize: MTLSize { get { fatalError() } set { fatalError() } }
}
public extension MTLRasterizationRateMapDescriptor {
    func setLayer(_ layer: MTLRasterizationRateLayerDescriptor?, at layerIndex: Int) { fatalError() }
}
public extension MTLReadWriteTextureTier {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLReadWriteTextureTier {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLReadWriteTextureTier {
    var hashValue: Int { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func dispatchThreadsPerTile(_ threadsPerTile: MTLSize) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func drawIndexedPatches(numberOfPatchControlPoints: Int, patchIndexBuffer: (MTLBuffer)?, patchIndexBufferOffset: Int, controlPointIndexBuffer: MTLBuffer, controlPointIndexBufferOffset: Int, indirectBuffer: MTLBuffer, indirectBufferOffset: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func drawIndexedPatches(numberOfPatchControlPoints: Int, patchStart: Int, patchCount: Int, patchIndexBuffer: (MTLBuffer)?, patchIndexBufferOffset: Int, controlPointIndexBuffer: MTLBuffer, controlPointIndexBufferOffset: Int, instanceCount: Int, baseInstance: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func drawMeshThreadgroups(_ threadgroupsPerGrid: MTLSize, threadsPerObjectThreadgroup: MTLSize, threadsPerMeshThreadgroup: MTLSize) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func drawMeshThreadgroups(indirectBuffer: MTLBuffer, indirectBufferOffset: Int, threadsPerObjectThreadgroup: MTLSize, threadsPerMeshThreadgroup: MTLSize) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func drawMeshThreads(_ threadsPerGrid: MTLSize, threadsPerObjectThreadgroup: MTLSize, threadsPerMeshThreadgroup: MTLSize) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func drawPatches(numberOfPatchControlPoints: Int, patchIndexBuffer: (MTLBuffer)?, patchIndexBufferOffset: Int, indirectBuffer: MTLBuffer, indirectBufferOffset: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func drawPatches(numberOfPatchControlPoints: Int, patchStart: Int, patchCount: Int, patchIndexBuffer: (MTLBuffer)?, patchIndexBufferOffset: Int, instanceCount: Int, baseInstance: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func executeCommandsInBuffer(_ buffer: MTLIndirectCommandBuffer, indirectBuffer indirectRangeBuffer: MTLBuffer, offset: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func executeCommandsInBuffer(_ buffer: MTLIndirectCommandBuffer, range: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func memoryBarrier(resources: [MTLResource], after: MTLRenderStages, before: MTLRenderStages) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func memoryBarrier(scope: MTLBarrierScope, after: MTLRenderStages, before: MTLRenderStages) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func sampleCounters(sampleBuffer: MTLCounterSampleBuffer, sampleIndex: Int, barrier: Bool) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setColorStoreAction(_ storeAction: MTLStoreAction, index colorAttachmentIndex: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setColorStoreActionOptions(_ storeActionOptions: MTLStoreActionOptions, index colorAttachmentIndex: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setDepthBias(_ depthBias: Float, slopeScale: Float, clamp: Float) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setDepthClipMode(_ depthClipMode: MTLDepthClipMode) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setDepthStoreAction(_ storeAction: MTLStoreAction) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setDepthStoreActionOptions(_ storeActionOptions: MTLStoreActionOptions) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setFragmentAccelerationStructure(_ accelerationStructure: (MTLAccelerationStructure)?, bufferIndex: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setFragmentBuffer(_ buffer: (MTLBuffer)?, offset: Int, index: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setFragmentBufferOffset(_ offset: Int, index: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setFragmentBuffers(_ buffers: [(MTLBuffer)?], offsets: [Int], range: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setFragmentIntersectionFunctionTable(_ intersectionFunctionTable: (MTLIntersectionFunctionTable)?, bufferIndex: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setFragmentIntersectionFunctionTables(_ functionTables: [(MTLIntersectionFunctionTable)?], bufferRange: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setFragmentSamplerStates(_ samplers: [(MTLSamplerState)?], lodMinClamps: [Float], lodMaxClamps: [Float], range: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setFragmentSamplerStates(_ samplers: [(MTLSamplerState)?], range: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setFragmentTextures(_ textures: [(MTLTexture)?], range: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setFragmentVisibleFunctionTable(_ functionTable: (MTLVisibleFunctionTable)?, bufferIndex: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setFragmentVisibleFunctionTables(_ functionTables: [(MTLVisibleFunctionTable)?], bufferRange: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setMeshBuffer(_ buffer: (MTLBuffer)?, offset: Int, index: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setMeshBufferOffset(_ offset: Int, index: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setMeshBuffers(_ buffers: [(MTLBuffer)?], offsets: [Int], range: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setMeshBytes(_ bytes: UnsafeRawPointer, length: Int, index: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setMeshSamplerState(_ sampler: (MTLSamplerState)?, index: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setMeshSamplerState(_ sampler: (MTLSamplerState)?, lodMinClamp: Float, lodMaxClamp: Float, index: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setMeshSamplerStates(_ samplers: [(MTLSamplerState)?], lodMinClamps: [Float], lodMaxClamps: [Float], range: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setMeshSamplerStates(_ samplers: [(MTLSamplerState)?], range: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setMeshTexture(_ texture: (MTLTexture)?, index: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setMeshTextures(_ textures: [(MTLTexture)?], range: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setObjectBuffer(_ buffer: (MTLBuffer)?, offset: Int, index: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setObjectBufferOffset(_ offset: Int, index: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setObjectBuffers(_ buffers: [(MTLBuffer)?], offsets: [Int], range: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setObjectBytes(_ bytes: UnsafeRawPointer, length: Int, index: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setObjectSamplerState(_ sampler: (MTLSamplerState)?, index: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setObjectSamplerState(_ sampler: (MTLSamplerState)?, lodMinClamp: Float, lodMaxClamp: Float, index: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setObjectSamplerStates(_ samplers: [(MTLSamplerState)?], lodMinClamps: [Float], lodMaxClamps: [Float], range: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setObjectSamplerStates(_ samplers: [(MTLSamplerState)?], range: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setObjectTexture(_ texture: (MTLTexture)?, index: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setObjectTextures(_ textures: [(MTLTexture)?], range: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setObjectThreadgroupMemoryLength(_ length: Int, index: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setScissorRects(_ scissorRects: [MTLScissorRect]) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setStencilReferenceValue(_ referenceValue: UInt32) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setStencilReferenceValues(front frontReferenceValue: UInt32, back backReferenceValue: UInt32) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setStencilStoreAction(_ storeAction: MTLStoreAction) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setStencilStoreActionOptions(_ storeActionOptions: MTLStoreActionOptions) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setTessellationFactorBuffer(_ buffer: (MTLBuffer)?, offset: Int, instanceStride: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setTessellationFactorScale(_ scale: Float) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setThreadgroupMemoryLength(_ length: Int, offset: Int, index: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setTileAccelerationStructure(_ accelerationStructure: (MTLAccelerationStructure)?, bufferIndex: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setTileBuffer(_ buffer: (MTLBuffer)?, offset: Int, index: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setTileBufferOffset(_ offset: Int, index: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setTileBuffers(_ buffers: [(MTLBuffer)?], offsets: [Int], range: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setTileBytes(_ bytes: UnsafeRawPointer, length: Int, index: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setTileIntersectionFunctionTable(_ intersectionFunctionTable: (MTLIntersectionFunctionTable)?, bufferIndex: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setTileIntersectionFunctionTables(_ functionTables: [(MTLIntersectionFunctionTable)?], bufferRange: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setTileSamplerState(_ sampler: (MTLSamplerState)?, index: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setTileSamplerState(_ sampler: (MTLSamplerState)?, lodMinClamp: Float, lodMaxClamp: Float, index: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setTileSamplerStates(_ samplers: [(MTLSamplerState)?], lodMinClamps: [Float], lodMaxClamps: [Float], range: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setTileSamplerStates(_ samplers: [(MTLSamplerState)?], range: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setTileTexture(_ texture: (MTLTexture)?, index: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setTileTextures(_ textures: [(MTLTexture)?], range: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setTileVisibleFunctionTable(_ functionTable: (MTLVisibleFunctionTable)?, bufferIndex: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setTileVisibleFunctionTables(_ functionTables: [(MTLVisibleFunctionTable)?], bufferRange: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setTriangleFillMode(_ fillMode: MTLTriangleFillMode) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setVertexAccelerationStructure(_ accelerationStructure: (MTLAccelerationStructure)?, bufferIndex: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setVertexAmplificationCount(_ count: Int, viewMappings: UnsafePointer<MTLVertexAmplificationViewMapping>?) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setVertexBufferOffset(_ offset: Int, index: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setVertexBufferOffset(offset: Int, attributeStride stride: Int, index: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setVertexBuffers(_ buffers: [(MTLBuffer)?], offsets: [Int], attributeStrides: [Int], range: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setVertexBuffers(_ buffers: [(MTLBuffer)?], offsets: [Int], range: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setVertexIntersectionFunctionTable(_ intersectionFunctionTable: (MTLIntersectionFunctionTable)?, bufferIndex: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setVertexIntersectionFunctionTables(_ functionTables: [(MTLIntersectionFunctionTable)?], bufferRange: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setVertexSamplerState(_ sampler: (MTLSamplerState)?, index: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setVertexSamplerState(_ sampler: (MTLSamplerState)?, lodMinClamp: Float, lodMaxClamp: Float, index: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setVertexSamplerStates(_ samplers: [(MTLSamplerState)?], lodMinClamps: [Float], lodMaxClamps: [Float], range: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setVertexSamplerStates(_ samplers: [(MTLSamplerState)?], range: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setVertexTextures(_ textures: [(MTLTexture)?], range: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setVertexVisibleFunctionTable(_ functionTable: (MTLVisibleFunctionTable)?, bufferIndex: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setVertexVisibleFunctionTables(_ functionTables: [(MTLVisibleFunctionTable)?], bufferRange: Range<Int>) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setViewports(_ viewports: [MTLViewport]) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setVisibilityResultMode(_ mode: MTLVisibilityResultMode, offset: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func textureBarrier() { fatalError() }
}
public extension MTLRenderCommandEncoder {
    var tileHeight: Int { fatalError() }
}
public extension MTLRenderCommandEncoder {
    var tileWidth: Int { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func updateFence(_ fence: MTLFence, after stages: MTLRenderStages) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func use(_ heaps: UnsafePointer<MTLHeap>, count: Int, stages: MTLRenderStages) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func use(_ resources: UnsafePointer<MTLResource>, count: Int, usage: MTLResourceUsage, stages: MTLRenderStages) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func use(_ heap: MTLHeap, stages: MTLRenderStages) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func use(_ resource: MTLResource, usage: MTLResourceUsage, stages: MTLRenderStages) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func useHeap(_ heap: MTLHeap) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func useHeap(_ heap: MTLHeap, stages: MTLRenderStages) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func useHeaps(_ heaps: [MTLHeap]) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func useHeaps(_ heaps: [MTLHeap], stages: MTLRenderStages) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func useResource(_ resource: MTLResource, usage: MTLResourceUsage) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func useResource(_ resource: MTLResource, usage: MTLResourceUsage, stages: MTLRenderStages) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func useResources(_ resources: [MTLResource], usage: MTLResourceUsage) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func useResources(_ resources: [MTLResource], usage: MTLResourceUsage, stages: MTLRenderStages) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func waitForFence(_ fence: MTLFence, before stages: MTLRenderStages) { fatalError() }
}
public extension MTLRenderPassAttachmentDescriptor {
    var resolveDepthPlane: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPassAttachmentDescriptor {
    var resolveLevel: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPassAttachmentDescriptor {
    var resolveSlice: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPassAttachmentDescriptor {
    var storeActionOptions: MTLStoreActionOptions { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPassDepthAttachmentDescriptor {
    var depthResolveFilter: MTLMultisampleDepthResolveFilter { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPassDescriptor {
    var defaultRasterSampleCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPassDescriptor {
    func getSamplePositions() -> [MTLSamplePosition] { fatalError() }
}
public extension MTLRenderPassDescriptor {
    var imageblockSampleLength: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPassDescriptor {
    var rasterizationRateMap: (MTLRasterizationRateMap)? { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPassDescriptor {
    var sampleBufferAttachments: MTLRenderPassSampleBufferAttachmentDescriptorArray { fatalError() }
}
public extension MTLRenderPassDescriptor {
    func setSamplePositions(_ positions: [MTLSamplePosition]) { fatalError() }
}
public extension MTLRenderPassDescriptor {
    var threadgroupMemoryLength: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPassDescriptor {
    var tileHeight: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPassDescriptor {
    var tileWidth: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPassDescriptor {
    var visibilityResultBuffer: (MTLBuffer)? { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPassSampleBufferAttachmentDescriptor {
    var endOfFragmentSampleIndex: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPassSampleBufferAttachmentDescriptor {
    var endOfVertexSampleIndex: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPassSampleBufferAttachmentDescriptor {
    var sampleBuffer: (MTLCounterSampleBuffer)? { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPassSampleBufferAttachmentDescriptor {
    var startOfFragmentSampleIndex: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPassSampleBufferAttachmentDescriptor {
    var startOfVertexSampleIndex: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPassStencilAttachmentDescriptor {
    var stencilResolveFilter: MTLMultisampleStencilResolveFilter { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineDescriptor {
    var binaryArchives: [MTLBinaryArchive]? { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineDescriptor {
    var fragmentBuffers: MTLPipelineBufferDescriptorArray { fatalError() }
}
public extension MTLRenderPipelineDescriptor {
    var fragmentLinkedFunctions: MTLLinkedFunctions! { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineDescriptor {
    var fragmentPreloadedLibraries: [MTLDynamicLibrary] { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineDescriptor {
    var inputPrimitiveTopology: MTLPrimitiveTopologyClass { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineDescriptor {
    var isAlphaToOneEnabled: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineDescriptor {
    var isRasterizationEnabled: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineDescriptor {
    var isTessellationFactorScaleEnabled: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineDescriptor {
    var maxFragmentCallStackDepth: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineDescriptor {
    var maxTessellationFactor: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineDescriptor {
    var maxVertexAmplificationCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineDescriptor {
    var maxVertexCallStackDepth: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineDescriptor {
    var rasterSampleCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineDescriptor {
    func reset() { fatalError() }
}
public extension MTLRenderPipelineDescriptor {
    var shaderValidation: MTLShaderValidation { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineDescriptor {
    var supportAddingFragmentBinaryFunctions: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineDescriptor {
    var supportAddingVertexBinaryFunctions: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineDescriptor {
    var supportIndirectCommandBuffers: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineDescriptor {
    var tessellationControlPointIndexType: MTLTessellationControlPointIndexType { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineDescriptor {
    var tessellationFactorFormat: MTLTessellationFactorFormat { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineDescriptor {
    var tessellationFactorStepFunction: MTLTessellationFactorStepFunction { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineDescriptor {
    var tessellationOutputWindingOrder: MTLWinding { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineDescriptor {
    var tessellationPartitionMode: MTLTessellationPartitionMode { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineDescriptor {
    var vertexBuffers: MTLPipelineBufferDescriptorArray { fatalError() }
}
public extension MTLRenderPipelineDescriptor {
    var vertexLinkedFunctions: MTLLinkedFunctions! { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineDescriptor {
    var vertexPreloadedLibraries: [MTLDynamicLibrary] { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineFunctionsDescriptor {
    var fragmentAdditionalBinaryFunctions: [MTLFunction]? { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineFunctionsDescriptor {
    var tileAdditionalBinaryFunctions: [MTLFunction]? { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineFunctionsDescriptor {
    var vertexAdditionalBinaryFunctions: [MTLFunction]? { get { fatalError() } set { fatalError() } }
}
public extension MTLRenderPipelineReflection {
    var fragmentArguments: [MTLArgument]? { fatalError() }
}
public extension MTLRenderPipelineReflection {
    var fragmentBindings: [MTLBinding] { fatalError() }
}
public extension MTLRenderPipelineReflection {
    var meshBindings: [MTLBinding] { fatalError() }
}
public extension MTLRenderPipelineReflection {
    var objectBindings: [MTLBinding] { fatalError() }
}
public extension MTLRenderPipelineReflection {
    var tileArguments: [MTLArgument]? { fatalError() }
}
public extension MTLRenderPipelineReflection {
    var tileBindings: [MTLBinding] { fatalError() }
}
public extension MTLRenderPipelineReflection {
    var vertexArguments: [MTLArgument]? { fatalError() }
}
public extension MTLRenderPipelineReflection {
    var vertexBindings: [MTLBinding] { fatalError() }
}
public extension MTLRenderPipelineState {
    var device: MTLDevice { fatalError() }
}
public extension MTLRenderPipelineState {
    func functionHandle(function: MTLFunction, stage: MTLRenderStages) -> (MTLFunctionHandle)? { fatalError() }
}
public extension MTLRenderPipelineState {
    var gpuResourceID: MTLResourceID { fatalError() }
}
public extension MTLRenderPipelineState {
    func imageblockMemoryLength(forDimensions imageblockDimensions: MTLSize) -> Int { fatalError() }
}
public extension MTLRenderPipelineState {
    var imageblockSampleLength: Int { fatalError() }
}
public extension MTLRenderPipelineState {
    func makeIntersectionFunctionTable(descriptor: MTLIntersectionFunctionTableDescriptor, stage: MTLRenderStages) -> (MTLIntersectionFunctionTable)? { fatalError() }
}
public extension MTLRenderPipelineState {
    func makeRenderPipelineState(additionalBinaryFunctions: MTLRenderPipelineFunctionsDescriptor) throws -> MTLRenderPipelineState { fatalError() }
}
public extension MTLRenderPipelineState {
    func makeVisibleFunctionTable(descriptor: MTLVisibleFunctionTableDescriptor, stage: MTLRenderStages) -> (MTLVisibleFunctionTable)? { fatalError() }
}
public extension MTLRenderPipelineState {
    var maxTotalThreadgroupsPerMeshGrid: Int { fatalError() }
}
public extension MTLRenderPipelineState {
    var maxTotalThreadsPerMeshThreadgroup: Int { fatalError() }
}
public extension MTLRenderPipelineState {
    var maxTotalThreadsPerObjectThreadgroup: Int { fatalError() }
}
public extension MTLRenderPipelineState {
    var maxTotalThreadsPerThreadgroup: Int { fatalError() }
}
public extension MTLRenderPipelineState {
    var meshThreadExecutionWidth: Int { fatalError() }
}
public extension MTLRenderPipelineState {
    var objectThreadExecutionWidth: Int { fatalError() }
}
public extension MTLRenderPipelineState {
    var shaderValidation: MTLShaderValidation { fatalError() }
}
public extension MTLRenderPipelineState {
    var supportIndirectCommandBuffers: Bool { fatalError() }
}
public extension MTLRenderPipelineState {
    var threadgroupSizeMatchesTileSize: Bool { fatalError() }
}
public extension MTLRenderStages {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLRenderStages {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension MTLRenderStages {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension MTLRenderStages {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension MTLRenderStages {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension MTLRenderStages {
    static var fragment: MTLRenderStages { fatalError() }
}
public extension MTLRenderStages {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension MTLRenderStages {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension MTLRenderStages {
    var isEmpty: Bool { fatalError() }
}
public extension MTLRenderStages {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLRenderStages {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLRenderStages {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLRenderStages {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLRenderStages {
    static var mesh: MTLRenderStages { fatalError() }
}
public extension MTLRenderStages {
    static var object: MTLRenderStages { fatalError() }
}
public extension MTLRenderStages {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension MTLRenderStages {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension MTLRenderStages {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension MTLRenderStages {
    static var tile: MTLRenderStages { fatalError() }
}
public extension MTLRenderStages {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension MTLRenderStages {
    static var vertex: MTLRenderStages { fatalError() }
}
public extension MTLResidencySet {
    func addAllocation(_ allocation: MTLAllocation) { fatalError() }
}
public extension MTLResidencySet {
    func addAllocations(_ allocations: [MTLAllocation]) { fatalError() }
}
public extension MTLResidencySet {
    var allAllocations: [MTLAllocation] { fatalError() }
}
public extension MTLResidencySet {
    var allocatedSize: UInt64 { fatalError() }
}
public extension MTLResidencySet {
    var allocationCount: Int { fatalError() }
}
public extension MTLResidencySet {
    func commit() { fatalError() }
}
public extension MTLResidencySet {
    func containsAllocation(_ anAllocation: MTLAllocation) -> Bool { fatalError() }
}
public extension MTLResidencySet {
    var device: MTLDevice { fatalError() }
}
public extension MTLResidencySet {
    func endResidency() { fatalError() }
}
public extension MTLResidencySet {
    var label: String? { fatalError() }
}
public extension MTLResidencySet {
    func removeAllAllocations() { fatalError() }
}
public extension MTLResidencySet {
    func removeAllocation(_ allocation: MTLAllocation) { fatalError() }
}
public extension MTLResidencySet {
    func removeAllocations(_ allocations: [MTLAllocation]) { fatalError() }
}
public extension MTLResidencySet {
    func requestResidency() { fatalError() }
}
public extension MTLResidencySetDescriptor {
    var initialCapacity: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLResidencySetDescriptor {
    var label: String? { get { fatalError() } set { fatalError() } }
}
public extension MTLResource {
    var allocatedSize: Int { fatalError() }
}
public extension MTLResource {
    var cpuCacheMode: MTLCPUCacheMode { fatalError() }
}
public extension MTLResource {
    var device: MTLDevice { fatalError() }
}
public extension MTLResource {
    var hazardTrackingMode: MTLHazardTrackingMode { fatalError() }
}
public extension MTLResource {
    var heap: (MTLHeap)? { fatalError() }
}
public extension MTLResource {
    var heapOffset: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLResource {
    func isAliasable() -> Bool { fatalError() }
}
public extension MTLResource {
    var label: String? { get { fatalError() } set { fatalError() } }
}
public extension MTLResource {
    func makeAliasable() { fatalError() }
}
public extension MTLResource {
    var resourceOptions: MTLResourceOptions { fatalError() }
}
public extension MTLResource {
    func setPurgeableState(_ state: MTLPurgeableState) -> MTLPurgeableState { fatalError() }
}
public extension MTLResource {
    var storageMode: MTLStorageMode { fatalError() }
}
public extension MTLResourceStatePassDescriptor {
    var sampleBufferAttachments: MTLResourceStatePassSampleBufferAttachmentDescriptorArray { fatalError() }
}
public extension MTLResourceStatePassSampleBufferAttachmentDescriptor {
    var endOfEncoderSampleIndex: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLResourceStatePassSampleBufferAttachmentDescriptor {
    var sampleBuffer: (MTLCounterSampleBuffer)? { get { fatalError() } set { fatalError() } }
}
public extension MTLResourceStatePassSampleBufferAttachmentDescriptor {
    var startOfEncoderSampleIndex: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLResourceUsage {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLResourceUsage {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension MTLResourceUsage {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension MTLResourceUsage {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension MTLResourceUsage {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension MTLResourceUsage {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension MTLResourceUsage {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension MTLResourceUsage {
    var isEmpty: Bool { fatalError() }
}
public extension MTLResourceUsage {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLResourceUsage {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLResourceUsage {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLResourceUsage {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLResourceUsage {
    static var read: MTLResourceUsage { fatalError() }
}
public extension MTLResourceUsage {
    static var sample: MTLResourceUsage { fatalError() }
}
public extension MTLResourceUsage {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension MTLResourceUsage {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension MTLResourceUsage {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension MTLResourceUsage {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension MTLResourceUsage {
    static var write: MTLResourceUsage { fatalError() }
}
public extension MTLSamplePosition {
    var x: Float { fatalError() }
}
public extension MTLSamplePosition {
    var y: Float { fatalError() }
}
public extension MTLSamplerBorderColor {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLSamplerBorderColor {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLSamplerBorderColor {
    var hashValue: Int { fatalError() }
}
public extension MTLSamplerDescriptor {
    var borderColor: MTLSamplerBorderColor { get { fatalError() } set { fatalError() } }
}
public extension MTLSamplerDescriptor {
    var compareFunction: MTLCompareFunction { get { fatalError() } set { fatalError() } }
}
public extension MTLSamplerDescriptor {
    var label: String? { get { fatalError() } set { fatalError() } }
}
public extension MTLSamplerDescriptor {
    var lodAverage: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLSamplerDescriptor {
    var normalizedCoordinates: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLSamplerDescriptor {
    var rAddressMode: MTLSamplerAddressMode { get { fatalError() } set { fatalError() } }
}
public extension MTLSamplerDescriptor {
    var supportArgumentBuffers: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLSamplerState {
    var device: MTLDevice { fatalError() }
}
public extension MTLSamplerState {
    var gpuResourceID: MTLResourceID { fatalError() }
}
public extension MTLSamplerState {
    var label: String? { fatalError() }
}
public extension MTLShaderValidation {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLShaderValidation {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLShaderValidation {
    var hashValue: Int { fatalError() }
}
public extension MTLSharedEvent {
    func makeSharedEventHandle() -> MTLSharedEventHandle { fatalError() }
}
public extension MTLSharedEvent {
    func notify(_ listener: MTLSharedEventListener, atValue value: UInt64, block: @escaping MTLSharedEventNotificationBlock) { fatalError() }
}
public extension MTLSharedEvent {
    var signaledValue: UInt64 { get { fatalError() } set { fatalError() } }
}
public extension MTLSharedEvent {
    func wait(untilSignaledValue value: UInt64, timeoutMS milliseconds: UInt64) -> Bool { fatalError() }
}
public extension MTLSharedEventHandle {
    var label: String? { fatalError() }
}
public extension MTLSharedEventListener {
    var dispatchQueue: dispatch_queue_t { fatalError() }
}
public extension MTLSharedTextureHandle {
    var device: MTLDevice { fatalError() }
}
public extension MTLSharedTextureHandle {
    var label: String? { fatalError() }
}
public extension MTLSizeAndAlign {
    var align: Int { fatalError() }
}
public extension MTLSizeAndAlign {
    var size: Int { fatalError() }
}
public extension MTLSparsePageSize {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLSparsePageSize {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLSparsePageSize {
    var hashValue: Int { fatalError() }
}
public extension MTLSparseTextureMappingMode {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLSparseTextureMappingMode {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLSparseTextureMappingMode {
    var hashValue: Int { fatalError() }
}
public extension MTLSparseTextureRegionAlignmentMode {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLSparseTextureRegionAlignmentMode {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLSparseTextureRegionAlignmentMode {
    var hashValue: Int { fatalError() }
}
public extension MTLStageInRegionIndirectArguments {
    var stageInOrigin: (UInt32, UInt32, UInt32) { fatalError() }
}
public extension MTLStageInRegionIndirectArguments {
    var stageInSize: (UInt32, UInt32, UInt32) { fatalError() }
}
public extension MTLStageInputOutputDescriptor {
    var attributes: MTLAttributeDescriptorArray { fatalError() }
}
public extension MTLStageInputOutputDescriptor {
    var indexBufferIndex: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLStageInputOutputDescriptor {
    var indexType: MTLIndexType { get { fatalError() } set { fatalError() } }
}
public extension MTLStageInputOutputDescriptor {
    var layouts: MTLBufferLayoutDescriptorArray { fatalError() }
}
public extension MTLStageInputOutputDescriptor {
    func reset() { fatalError() }
}
public extension MTLStencilOperation {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLStencilOperation {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLStencilOperation {
    var hashValue: Int { fatalError() }
}
public extension MTLStepFunction {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLStepFunction {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLStepFunction {
    var hashValue: Int { fatalError() }
}
public extension MTLStitchedLibraryDescriptor {
    var binaryArchives: [MTLBinaryArchive] { get { fatalError() } set { fatalError() } }
}
public extension MTLStitchedLibraryDescriptor {
    var functionGraphs: [MTLFunctionStitchingGraph] { get { fatalError() } set { fatalError() } }
}
public extension MTLStitchedLibraryDescriptor {
    var functions: [MTLFunction] { get { fatalError() } set { fatalError() } }
}
public extension MTLStitchedLibraryDescriptor {
    var options: MTLStitchedLibraryOptions { get { fatalError() } set { fatalError() } }
}
public extension MTLStitchedLibraryOptions {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLStitchedLibraryOptions {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension MTLStitchedLibraryOptions {
    static var failOnBinaryArchiveMiss: MTLStitchedLibraryOptions { fatalError() }
}
public extension MTLStitchedLibraryOptions {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension MTLStitchedLibraryOptions {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension MTLStitchedLibraryOptions {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension MTLStitchedLibraryOptions {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension MTLStitchedLibraryOptions {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension MTLStitchedLibraryOptions {
    var isEmpty: Bool { fatalError() }
}
public extension MTLStitchedLibraryOptions {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLStitchedLibraryOptions {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLStitchedLibraryOptions {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLStitchedLibraryOptions {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLStitchedLibraryOptions {
    static var storeLibraryInMetalPipelinesScript: MTLStitchedLibraryOptions { fatalError() }
}
public extension MTLStitchedLibraryOptions {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension MTLStitchedLibraryOptions {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension MTLStitchedLibraryOptions {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension MTLStitchedLibraryOptions {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension MTLStoreActionOptions {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLStoreActionOptions {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension MTLStoreActionOptions {
    static var customSamplePositions: MTLStoreActionOptions { fatalError() }
}
public extension MTLStoreActionOptions {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension MTLStoreActionOptions {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension MTLStoreActionOptions {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension MTLStoreActionOptions {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension MTLStoreActionOptions {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension MTLStoreActionOptions {
    var isEmpty: Bool { fatalError() }
}
public extension MTLStoreActionOptions {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLStoreActionOptions {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLStoreActionOptions {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension MTLStoreActionOptions {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension MTLStoreActionOptions {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension MTLStoreActionOptions {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension MTLStoreActionOptions {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension MTLStoreActionOptions {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension MTLStructMember {
    var argumentIndex: Int { fatalError() }
}
public extension MTLStructMember {
    func arrayType() -> MTLArrayType? { fatalError() }
}
public extension MTLStructMember {
    var dataType: MTLDataType { fatalError() }
}
public extension MTLStructMember {
    var name: String { fatalError() }
}
public extension MTLStructMember {
    var offset: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLStructMember {
    func pointerType() -> MTLPointerType? { fatalError() }
}
public extension MTLStructMember {
    func structType() -> MTLStructType? { fatalError() }
}
public extension MTLStructMember {
    func textureReferenceType() -> MTLTextureReferenceType? { fatalError() }
}
public extension MTLStructType {
    func memberByName(_ name: String) -> MTLStructMember? { fatalError() }
}
public extension MTLStructType {
    var members: [MTLStructMember] { fatalError() }
}
public extension MTLTessellationControlPointIndexType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLTessellationControlPointIndexType {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLTessellationControlPointIndexType {
    var hashValue: Int { fatalError() }
}
public extension MTLTessellationFactorFormat {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLTessellationFactorFormat {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLTessellationFactorFormat {
    var hashValue: Int { fatalError() }
}
public extension MTLTessellationFactorStepFunction {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLTessellationFactorStepFunction {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLTessellationFactorStepFunction {
    var hashValue: Int { fatalError() }
}
public extension MTLTessellationPartitionMode {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLTessellationPartitionMode {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLTessellationPartitionMode {
    var hashValue: Int { fatalError() }
}
public extension MTLTexture {
    var allowGPUOptimizedContents: Bool { fatalError() }
}
public extension MTLTexture {
    var arrayLength: Int { fatalError() }
}
public extension MTLTexture {
    var buffer: (MTLBuffer)? { fatalError() }
}
public extension MTLTexture {
    var bufferBytesPerRow: Int { fatalError() }
}
public extension MTLTexture {
    var bufferOffset: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLTexture {
    var compressionType: MTLTextureCompressionType { fatalError() }
}
public extension MTLTexture {
    var gpuResourceID: MTLResourceID { fatalError() }
}
public extension MTLTexture {
    var iosurfacePlane: Int { fatalError() }
}
public extension MTLTexture {
    var isFramebufferOnly: Bool { fatalError() }
}
public extension MTLTexture {
    var isShareable: Bool { fatalError() }
}
public extension MTLTexture {
    func makeRemoteTextureView(_ device: MTLDevice) -> (MTLTexture)? { fatalError() }
}
public extension MTLTexture {
    func makeSharedTextureHandle() -> MTLSharedTextureHandle? { fatalError() }
}
public extension MTLTexture {
    func makeTextureView(pixelFormat: MTLPixelFormat) -> (MTLTexture)? { fatalError() }
}
public extension MTLTexture {
    func makeTextureView(pixelFormat: MTLPixelFormat, textureType: MTLTextureType, levels levelRange: Range<Int>, slices sliceRange: Range<Int>) -> (MTLTexture)? { fatalError() }
}
public extension MTLTexture {
    func makeTextureView(pixelFormat: MTLPixelFormat, textureType: MTLTextureType, levels levelRange: Range<Int>, slices sliceRange: Range<Int>, swizzle: MTLTextureSwizzleChannels) -> (MTLTexture)? { fatalError() }
}
public extension MTLTexture {
    var mipmapLevelCount: Int { fatalError() }
}
public extension MTLTexture {
    var parent: (MTLTexture)? { fatalError() }
}
public extension MTLTexture {
    var parentRelativeLevel: Int { fatalError() }
}
public extension MTLTexture {
    var parentRelativeSlice: Int { fatalError() }
}
public extension MTLTexture {
    var remoteStorageTexture: (MTLTexture)? { fatalError() }
}
public extension MTLTexture {
    var rootResource: (MTLResource)? { fatalError() }
}
public extension MTLTexture {
    var sampleCount: Int { fatalError() }
}
public extension MTLTexture {
    var swizzle: MTLTextureSwizzleChannels { fatalError() }
}
public extension MTLTextureBinding {
    var arrayLength: Int { fatalError() }
}
public extension MTLTextureBinding {
    var isDepthTexture: Bool { fatalError() }
}
public extension MTLTextureBinding {
    var textureDataType: MTLDataType { fatalError() }
}
public extension MTLTextureBinding {
    var textureType: MTLTextureType { fatalError() }
}
public extension MTLTextureCompressionType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLTextureCompressionType {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLTextureCompressionType {
    var hashValue: Int { fatalError() }
}
public extension MTLTextureDescriptor {
    var allowGPUOptimizedContents: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLTextureDescriptor {
    var compressionType: MTLTextureCompressionType { get { fatalError() } set { fatalError() } }
}
public extension MTLTextureDescriptor {
    var cpuCacheMode: MTLCPUCacheMode { get { fatalError() } set { fatalError() } }
}
public extension MTLTextureDescriptor {
    var hazardTrackingMode: MTLHazardTrackingMode { get { fatalError() } set { fatalError() } }
}
public extension MTLTextureDescriptor {
    var resourceOptions: MTLResourceOptions { get { fatalError() } set { fatalError() } }
}
public extension MTLTextureDescriptor {
    var swizzle: MTLTextureSwizzleChannels { get { fatalError() } set { fatalError() } }
}
public extension MTLTextureDescriptor {
    class func textureCubeDescriptor(pixelFormat: MTLPixelFormat, size: Int, mipmapped: Bool) -> MTLTextureDescriptor { fatalError() }
}
public extension MTLTextureReferenceType {
    var access: MTLBindingAccess { fatalError() }
}
public extension MTLTextureReferenceType {
    var isDepthTexture: Bool { fatalError() }
}
public extension MTLTextureReferenceType {
    var textureDataType: MTLDataType { fatalError() }
}
public extension MTLTextureReferenceType {
    var textureType: MTLTextureType { fatalError() }
}
public extension MTLTextureSwizzle {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLTextureSwizzle {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLTextureSwizzle {
    var hashValue: Int { fatalError() }
}
public extension MTLTextureSwizzleChannels {
    var alpha: MTLTextureSwizzle { fatalError() }
}
public extension MTLTextureSwizzleChannels {
    var blue: MTLTextureSwizzle { fatalError() }
}
public extension MTLTextureSwizzleChannels {
    var green: MTLTextureSwizzle { fatalError() }
}
public extension MTLTextureSwizzleChannels {
    var red: MTLTextureSwizzle { fatalError() }
}
public extension MTLTextureUsage {
    static var shaderAtomic: MTLTextureUsage { fatalError() }
}
public extension MTLThreadgroupBinding {
    var threadgroupMemoryAlignment: Int { fatalError() }
}
public extension MTLThreadgroupBinding {
    var threadgroupMemoryDataSize: Int { fatalError() }
}
public extension MTLTileRenderPipelineColorAttachmentDescriptor {
    var pixelFormat: MTLPixelFormat { get { fatalError() } set { fatalError() } }
}
public extension MTLTileRenderPipelineDescriptor {
    var binaryArchives: [MTLBinaryArchive]? { get { fatalError() } set { fatalError() } }
}
public extension MTLTileRenderPipelineDescriptor {
    var colorAttachments: MTLTileRenderPipelineColorAttachmentDescriptorArray { fatalError() }
}
public extension MTLTileRenderPipelineDescriptor {
    var label: String? { get { fatalError() } set { fatalError() } }
}
public extension MTLTileRenderPipelineDescriptor {
    var linkedFunctions: MTLLinkedFunctions! { get { fatalError() } set { fatalError() } }
}
public extension MTLTileRenderPipelineDescriptor {
    var maxCallStackDepth: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLTileRenderPipelineDescriptor {
    var maxTotalThreadsPerThreadgroup: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLTileRenderPipelineDescriptor {
    var preloadedLibraries: [MTLDynamicLibrary] { get { fatalError() } set { fatalError() } }
}
public extension MTLTileRenderPipelineDescriptor {
    var rasterSampleCount: Int { get { fatalError() } set { fatalError() } }
}
public extension MTLTileRenderPipelineDescriptor {
    func reset() { fatalError() }
}
public extension MTLTileRenderPipelineDescriptor {
    var shaderValidation: MTLShaderValidation { get { fatalError() } set { fatalError() } }
}
public extension MTLTileRenderPipelineDescriptor {
    var supportAddingBinaryFunctions: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLTileRenderPipelineDescriptor {
    var threadgroupSizeMatchesTileSize: Bool { get { fatalError() } set { fatalError() } }
}
public extension MTLTileRenderPipelineDescriptor {
    var tileBuffers: MTLPipelineBufferDescriptorArray { fatalError() }
}
public extension MTLTileRenderPipelineDescriptor {
    var tileFunction: MTLFunction { get { fatalError() } set { fatalError() } }
}
public extension MTLTransformType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLTransformType {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLTransformType {
    var hashValue: Int { fatalError() }
}
public extension MTLTriangleFillMode {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLTriangleFillMode {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLTriangleFillMode {
    var hashValue: Int { fatalError() }
}
public extension MTLTriangleTessellationFactorsHalf {
    var edgeTessellationFactor: (UInt16, UInt16, UInt16) { fatalError() }
}
public extension MTLTriangleTessellationFactorsHalf {
    var insideTessellationFactor: UInt16 { fatalError() }
}
public extension MTLType {
    var dataType: MTLDataType { fatalError() }
}
public extension MTLVertexAmplificationViewMapping {
    var renderTargetArrayIndexOffset: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension MTLVertexAmplificationViewMapping {
    var viewportArrayIndexOffset: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension MTLVertexAttribute {
    var attributeIndex: Int { fatalError() }
}
public extension MTLVertexAttribute {
    var attributeType: MTLDataType { fatalError() }
}
public extension MTLVertexAttribute {
    var isActive: Bool { fatalError() }
}
public extension MTLVertexAttribute {
    var isPatchControlPointData: Bool { fatalError() }
}
public extension MTLVertexAttribute {
    var isPatchData: Bool { fatalError() }
}
public extension MTLVertexAttribute {
    var name: String { fatalError() }
}
public extension MTLVertexDescriptor {
    func reset() { fatalError() }
}
public extension MTLVisibilityResultMode {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension MTLVisibilityResultMode {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension MTLVisibilityResultMode {
    var hashValue: Int { fatalError() }
}
public extension MTLVisibleFunctionTable {
    var gpuResourceID: MTLResourceID { fatalError() }
}
public extension MTLVisibleFunctionTable {
    func setFunction(_ function: (MTLFunctionHandle)?, index: Int) { fatalError() }
}
public extension MTLVisibleFunctionTable {
    func setFunctions(_ functions: [(MTLFunctionHandle)?], range: Range<Int>) { fatalError() }
}
public extension MTLVisibleFunctionTableDescriptor {
    var functionCount: Int { get { fatalError() } set { fatalError() } }
}
public extension NSDeviceCertification {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension NSDeviceCertification {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension NSDeviceCertification {
    var hashValue: Int { fatalError() }
}
public extension NSDeviceCertification {
    static var iPhonePerformanceGaming: NSDeviceCertification { fatalError() }
}
public extension NSProcessPerformanceProfile {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension NSProcessPerformanceProfile {
    static var `default`: NSProcessPerformanceProfile { fatalError() }
}
public extension NSProcessPerformanceProfile {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension NSProcessPerformanceProfile {
    var hashValue: Int { fatalError() }
}
public extension NSProcessPerformanceProfile {
    static var sustained: NSProcessPerformanceProfile { fatalError() }
}
public extension MTLBinaryArchiveError.Code {
    static func ~= (match: Self, error: any Error) -> Bool { return false }
}
public extension MTLCounterSampleBufferError.Code {
    static func ~= (match: Self, error: any Error) -> Bool { return false }
}
public extension MTLDynamicLibraryError.Code {
    static func ~= (match: Self, error: any Error) -> Bool { return false }
}
public extension MTLIOError.Code {
    static func ~= (match: Self, error: any Error) -> Bool { return false }
}
public extension MTLLibraryError.Code {
    static func ~= (match: Self, error: any Error) -> Bool { return false }
}

public func MTLRemoveDeviceObserver(_ observer: any Foundation.NSObjectProtocol) {}
public extension MTLTextureDescriptor {
    class func textureBufferDescriptor(with pixelFormat: MTLPixelFormat, width: Int, resourceOptions: MTLResourceOptions = [], usage: MTLTextureUsage) -> MTLTextureDescriptor {
        let d = MTLTextureDescriptor()
        d.pixelFormat = pixelFormat
        d.width = width
        d.height = 1
        d.depth = 1
        d.usage = usage
        d.resourceOptions = resourceOptions
        return d
    }
}
