// P27.26: Metal remaining initializers.

import Foundation
import CoreGraphics

public extension MTLAccelerationStructureInstanceDescriptor {
    public init(transformationMatrix: MTLPackedFloat4x3, options: MTLAccelerationStructureInstanceOptions, mask: UInt32, intersectionFunctionTableOffset: UInt32, accelerationStructureIndex: UInt32) { fatalError() }
}
public extension MTLAccelerationStructureInstanceOptions {
    public init(rawValue: UInt32) { fatalError() }
}
public extension MTLAccelerationStructureMotionInstanceDescriptor {
    public init(options: MTLAccelerationStructureInstanceOptions, mask: UInt32, intersectionFunctionTableOffset: UInt32, accelerationStructureIndex: UInt32, userID: UInt32, motionTransformsStartIndex: UInt32, motionTransformsCount: UInt32, motionStartBorderMode: MTLMotionBorderMode, motionEndBorderMode: MTLMotionBorderMode, motionStartTime: Float, motionEndTime: Float) { fatalError() }
}
public extension MTLAccelerationStructureRefitOptions {
    public init(rawValue: UInt) { fatalError() }
}
public extension MTLAccelerationStructureSizes {
    public init(accelerationStructureSize: Int, buildScratchBufferSize: Int, refitScratchBufferSize: Int) { fatalError() }
}
public extension MTLAccelerationStructureUsage {
    public init(rawValue: UInt) { fatalError() }
}
public extension MTLAccelerationStructureUserIDInstanceDescriptor {
    public init(transformationMatrix: MTLPackedFloat4x3, options: MTLAccelerationStructureInstanceOptions, mask: UInt32, intersectionFunctionTableOffset: UInt32, accelerationStructureIndex: UInt32, userID: UInt32) { fatalError() }
}
public extension MTLBarrierScope {
    public init(rawValue: UInt) { fatalError() }
}
public extension MTLBinaryArchiveError {
    public init?(rawValue: UInt) { fatalError() }
}
public extension MTLBlitOption {
    public init(rawValue: UInt) { fatalError() }
}
public extension MTLCommandBufferErrorOption {
    public init(rawValue: UInt) { fatalError() }
}
public extension MTLCommonCounter {
    public init(rawValue: String) { fatalError() }
}
public extension MTLCommonCounterSet {
    public init(rawValue: String) { fatalError() }
}
public extension MTLComponentTransform {
    public init(scale: MTLPackedFloat3, shear: MTLPackedFloat3, pivot: MTLPackedFloat3, rotation: MTLPackedFloatQuaternion, translation: MTLPackedFloat3) { fatalError() }
}
public extension MTLCounterResultStageUtilization {
    public init(totalCycles: UInt64, vertexCycles: UInt64, tessellationCycles: UInt64, postTessellationVertexCycles: UInt64, fragmentCycles: UInt64, renderTargetCycles: UInt64) { fatalError() }
}
public extension MTLCounterResultStatistic {
    public init(tessellationInputPatches: UInt64, vertexInvocations: UInt64, postTessellationVertexInvocations: UInt64, clipperInvocations: UInt64, clipperPrimitivesOut: UInt64, fragmentInvocations: UInt64, fragmentsPassed: UInt64, computeKernelInvocations: UInt64) { fatalError() }
}
public extension MTLCounterResultTimestamp {
    public init(timestamp: UInt64) { fatalError() }
}
public extension MTLCounterSampleBufferError {
    public init?(rawValue: Int) { fatalError() }
}
public extension MTLDeviceNotificationName {
    public init(rawValue: String) { fatalError() }
}
public extension MTLDispatchThreadgroupsIndirectArguments {
    public init(threadgroupsPerGrid: (UInt32, UInt32, UInt32)) { fatalError() }
}
public extension MTLDrawIndexedPrimitivesIndirectArguments {
    public init(indexCount: UInt32, instanceCount: UInt32, indexStart: UInt32, baseVertex: Int32, baseInstance: UInt32) { fatalError() }
}
public extension MTLDrawPatchIndirectArguments {
    public init(patchCount: UInt32, instanceCount: UInt32, patchStart: UInt32, baseInstance: UInt32) { fatalError() }
}
public extension MTLDrawPrimitivesIndirectArguments {
    public init(vertexCount: UInt32, instanceCount: UInt32, vertexStart: UInt32, baseInstance: UInt32) { fatalError() }
}
public extension MTLDynamicLibraryError {
    public init?(rawValue: UInt) { fatalError() }
}
public extension MTLFunctionOptions {
    public init(rawValue: UInt) { fatalError() }
}
public extension MTLFunctionStitchingFunctionNode {
    public convenience init(name: String, arguments: [any MTLFunctionStitchingNode], controlDependencies: [MTLFunctionStitchingFunctionNode]) { fatalError() }
}
public extension MTLFunctionStitchingGraph {
    public convenience init(functionName: String, nodes: [MTLFunctionStitchingFunctionNode], outputNode: MTLFunctionStitchingFunctionNode?, attributes: [any MTLFunctionStitchingAttribute]) { fatalError() }
}
public extension MTLFunctionStitchingInputNode {
    public convenience init(argumentIndex argument: Int) { fatalError() }
}
public extension MTLIOError {
    public init?(rawValue: Int) { fatalError() }
}
public extension MTLIndirectAccelerationStructureInstanceDescriptor {
    public init(transformationMatrix: MTLPackedFloat4x3, options: MTLAccelerationStructureInstanceOptions, mask: UInt32, intersectionFunctionTableOffset: UInt32, userID: UInt32, accelerationStructureID: MTLResourceID) { fatalError() }
}
public extension MTLIndirectAccelerationStructureMotionInstanceDescriptor {
    public init(options: MTLAccelerationStructureInstanceOptions, mask: UInt32, intersectionFunctionTableOffset: UInt32, userID: UInt32, accelerationStructureID: MTLResourceID, motionTransformsStartIndex: UInt32, motionTransformsCount: UInt32, motionStartBorderMode: MTLMotionBorderMode, motionEndBorderMode: MTLMotionBorderMode, motionStartTime: Float, motionEndTime: Float) { fatalError() }
}
public extension MTLIndirectCommandBufferExecutionRange {
    public init(location: UInt32, length: UInt32) { fatalError() }
}
public extension MTLIndirectCommandType {
    public init(rawValue: UInt) { fatalError() }
}
public extension MTLIntersectionFunctionSignature {
    public init(rawValue: UInt) { fatalError() }
}
public extension MTLLibraryError {
    public init?(rawValue: UInt) { fatalError() }
}
public extension MTLMapIndirectArguments {
    public init(regionOriginX: UInt32, regionOriginY: UInt32, regionOriginZ: UInt32, regionSizeWidth: UInt32, regionSizeHeight: UInt32, regionSizeDepth: UInt32, mipMapLevel: UInt32, sliceId: UInt32) { fatalError() }
}
public extension MTLPackedFloatQuaternion {
    public init(x: Float, y: Float, z: Float, w: Float) { fatalError() }
}
public extension MTLPipelineOption {
    public init(rawValue: UInt) { fatalError() }
}
public extension MTLQuadTessellationFactorsHalf {
    public init(edgeTessellationFactor: (UInt16, UInt16, UInt16, UInt16), insideTessellationFactor: (UInt16, UInt16)) { fatalError() }
}
public extension MTLRasterizationRateLayerDescriptor {
    public convenience init(horizontal: [Float], vertical: [Float]) { fatalError() }
}
public extension MTLRasterizationRateLayerDescriptor {
    public convenience init(sampleCount: MTLSize) { fatalError() }
}
public extension MTLRasterizationRateMapDescriptor {
    public convenience init(screenSize: MTLSize, label: String? = nil) { fatalError() }
}
public extension MTLRasterizationRateMapDescriptor {
    public convenience init(screenSize: MTLSize, layer: MTLRasterizationRateLayerDescriptor, label: String? = nil) { fatalError() }
}
public extension MTLRasterizationRateMapDescriptor {
    public convenience init(screenSize: MTLSize, layers: [MTLRasterizationRateLayerDescriptor], label: String? = nil) { fatalError() }
}
public extension MTLRenderStages {
    public init(rawValue: UInt) { fatalError() }
}
public extension MTLResourceUsage {
    public init(rawValue: UInt) { fatalError() }
}
public extension MTLSamplePosition {
    public init(x: Float, y: Float) { fatalError() }
}
public extension MTLSharedEventListener {
    public convenience init(dispatchQueue: dispatch_queue_t) { fatalError() }
}
public extension MTLSizeAndAlign {
    public init(size: Int, align: Int) { fatalError() }
}
public extension MTLStageInRegionIndirectArguments {
    public init(stageInOrigin: (UInt32, UInt32, UInt32), stageInSize: (UInt32, UInt32, UInt32)) { fatalError() }
}
public extension MTLStitchedLibraryOptions {
    public init(rawValue: UInt) { fatalError() }
}
public extension MTLStoreActionOptions {
    public init(rawValue: UInt) { fatalError() }
}
public extension MTLTextureSwizzleChannels {
    public init(red: MTLTextureSwizzle, green: MTLTextureSwizzle, blue: MTLTextureSwizzle, alpha: MTLTextureSwizzle) { fatalError() }
}
public extension MTLTriangleTessellationFactorsHalf {
    public init(edgeTessellationFactor: (UInt16, UInt16, UInt16), insideTessellationFactor: UInt16) { fatalError() }
}
public extension MTLVertexAmplificationViewMapping {
    public init(viewportArrayIndexOffset: UInt32, renderTargetArrayIndexOffset: UInt32) { fatalError() }
}
public extension NSDeviceCertification {
    public init(rawValue: Int) { fatalError() }
}
public extension NSProcessPerformanceProfile {
    public init(rawValue: Int) { fatalError() }
}
