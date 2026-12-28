// P27.28: Metal remaining surface members (signature-aware).

import Foundation
import CoreGraphics

public extension MTLBlitCommandEncoder {
    func copy(from sourceBuffer: MTLBuffer, sourceOffset: Int, sourceBytesPerRow: Int, sourceBytesPerImage: Int, sourceSize: MTLSize, to destinationTexture: MTLTexture, destinationSlice: Int, destinationLevel: Int, destinationOrigin: MTLOrigin) { fatalError() }
}
public extension MTLBlitCommandEncoder {
    func copy(from sourceBuffer: MTLBuffer, sourceOffset: Int, sourceBytesPerRow: Int, sourceBytesPerImage: Int, sourceSize: MTLSize, to destinationTexture: MTLTexture, destinationSlice: Int, destinationLevel: Int, destinationOrigin: MTLOrigin, options: MTLBlitOption) { fatalError() }
}
public extension MTLBlitCommandEncoder {
    func copy(from sourceTexture: MTLTexture, sourceSlice: Int, sourceLevel: Int, sourceOrigin: MTLOrigin, sourceSize: MTLSize, to destinationBuffer: MTLBuffer, destinationOffset: Int, destinationBytesPerRow: Int, destinationBytesPerImage: Int) { fatalError() }
}
public extension MTLBlitCommandEncoder {
    func copy(from sourceTexture: MTLTexture, sourceSlice: Int, sourceLevel: Int, sourceOrigin: MTLOrigin, sourceSize: MTLSize, to destinationBuffer: MTLBuffer, destinationOffset: Int, destinationBytesPerRow: Int, destinationBytesPerImage: Int, options: MTLBlitOption) { fatalError() }
}
public extension MTLBlitCommandEncoder {
    func copy(from sourceTexture: MTLTexture, sourceSlice: Int, sourceLevel: Int, sourceOrigin: MTLOrigin, sourceSize: MTLSize, to destinationTexture: MTLTexture, destinationSlice: Int, destinationLevel: Int, destinationOrigin: MTLOrigin) { fatalError() }
}
public extension MTLBlitCommandEncoder {
    func copy(from sourceTexture: MTLTexture, sourceSlice: Int, sourceLevel: Int, to destinationTexture: MTLTexture, destinationSlice: Int, destinationLevel: Int, sliceCount: Int, levelCount: Int) { fatalError() }
}
public extension MTLBlitCommandEncoder {
    func copy(from sourceTexture: MTLTexture, to destinationTexture: MTLTexture) { fatalError() }
}
public extension MTLBlitCommandEncoder {
    func synchronize(texture: MTLTexture, slice: Int, level: Int) { fatalError() }
}
public extension MTLCommandBuffer {
    func present(_ drawable: MTLDrawable, afterMinimumDuration duration: CFTimeInterval) { fatalError() }
}
public extension MTLCommandBuffer {
    func present(_ drawable: MTLDrawable, atTime presentationTime: CFTimeInterval) { fatalError() }
}
public extension MTLCommandQueue {
    func makeCommandBuffer(descriptor: MTLCommandBufferDescriptor) -> (MTLCommandBuffer)? { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func dispatchThreadgroups(indirectBuffer: MTLBuffer, indirectBufferOffset: Int, threadsPerThreadgroup: MTLSize) { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func setBuffer(_ buffer: MTLBuffer, offset: Int, attributeStride stride: Int, index: Int) { setBuffer(buffer, offset: offset, index: index) }
}
public extension MTLComputeCommandEncoder {
    func setBytes(_ bytes: UnsafeRawPointer, length: Int, attributeStride stride: Int, index: Int) { setBytes(bytes, length: length, index: index) }
}
public extension MTLDevice {
    func makeCommandQueue(descriptor: MTLCommandQueueDescriptor) -> (MTLCommandQueue)? { fatalError() }
}
public extension MTLDevice {
    func makeCommandQueue(maxCommandBufferCount: Int) -> (MTLCommandQueue)? { fatalError() }
}
public extension MTLDevice {
    func makeComputePipelineState(descriptor: MTLComputePipelineDescriptor, options: MTLPipelineOption) async throws -> (MTLComputePipelineState, MTLComputePipelineReflection?) { fatalError() }
}
public extension MTLDevice {
    func makeComputePipelineState(descriptor: MTLComputePipelineDescriptor, options: MTLPipelineOption, completionHandler: @escaping @Sendable ((MTLComputePipelineState)?, MTLComputePipelineReflection?, (any Error)?) -> Void) { fatalError() }
}
public extension MTLDevice {
    func makeComputePipelineState(descriptor: MTLComputePipelineDescriptor, options: MTLPipelineOption, reflection: AutoreleasingUnsafeMutablePointer<MTLAutoreleasedComputePipelineReflection?>?) throws -> MTLComputePipelineState { fatalError() }
}
public extension MTLDevice {
    func makeComputePipelineState(function computeFunction: MTLFunction) async throws -> MTLComputePipelineState {
        let d = MTLComputePipelineDescriptor()
        d.computeFunction = computeFunction
        return try makeComputePipelineState(descriptor: d)
    }
}
public extension MTLDevice {
    func makeComputePipelineState(function computeFunction: MTLFunction, completionHandler: @escaping @Sendable ((MTLComputePipelineState)?, (any Error)?) -> Void) { fatalError() }
}
public extension MTLDevice {
    func makeComputePipelineState(function computeFunction: MTLFunction, options: MTLPipelineOption) async throws -> (MTLComputePipelineState, MTLComputePipelineReflection?) { fatalError() }
}
public extension MTLDevice {
    func makeComputePipelineState(function computeFunction: MTLFunction, options: MTLPipelineOption, completionHandler: @escaping @Sendable ((MTLComputePipelineState)?, MTLComputePipelineReflection?, (any Error)?) -> Void) { fatalError() }
}
public extension MTLDevice {
    func makeComputePipelineState(function computeFunction: MTLFunction, options: MTLPipelineOption, reflection: AutoreleasingUnsafeMutablePointer<MTLAutoreleasedComputePipelineReflection?>?) throws -> MTLComputePipelineState { fatalError() }
}
public extension MTLDevice {
    func makeDefaultLibrary(bundle: Bundle) throws -> MTLLibrary { fatalError() }
}
public extension MTLDevice {
    func makeLibrary(URL url: URL) throws -> MTLLibrary { fatalError() }
}
public extension MTLDevice {
    func makeLibrary(filepath: String) throws -> MTLLibrary { fatalError() }
}
public extension MTLDevice {
    func makeLibrary(source: String, options: MTLCompileOptions?, completionHandler: @escaping @Sendable ((MTLLibrary)?, (any Error)?) -> Void) { fatalError() }
}
public extension MTLDevice {
    func makeLibrary(stitchedDescriptor descriptor: MTLStitchedLibraryDescriptor) async throws -> MTLLibrary { fatalError() }
}
public extension MTLDevice {
    func makeLibrary(stitchedDescriptor descriptor: MTLStitchedLibraryDescriptor, completionHandler: @escaping @Sendable ((MTLLibrary)?, (any Error)?) -> Void) { fatalError() }
}
public extension MTLDevice {
    func makeRenderPipelineState(descriptor: MTLRenderPipelineDescriptor, completionHandler: @escaping @Sendable ((MTLRenderPipelineState)?, (any Error)?) -> Void) { fatalError() }
}
public extension MTLDevice {
    func makeRenderPipelineState(descriptor: MTLMeshRenderPipelineDescriptor, options: MTLPipelineOption) async throws -> (MTLRenderPipelineState, MTLRenderPipelineReflection?) { fatalError() }
}
public extension MTLDevice {
    func makeRenderPipelineState(descriptor: MTLMeshRenderPipelineDescriptor, options: MTLPipelineOption, completionHandler: @escaping @Sendable ((MTLRenderPipelineState)?, MTLRenderPipelineReflection?, (any Error)?) -> Void) { fatalError() }
}
public extension MTLDevice {
    func makeRenderPipelineState(descriptor: MTLRenderPipelineDescriptor, options: MTLPipelineOption, reflection: AutoreleasingUnsafeMutablePointer<MTLAutoreleasedRenderPipelineReflection?>?) throws -> MTLRenderPipelineState { fatalError() }
}
public extension MTLDevice {
    func makeRenderPipelineState(tileDescriptor descriptor: MTLTileRenderPipelineDescriptor, options: MTLPipelineOption) async throws -> (MTLRenderPipelineState, MTLRenderPipelineReflection?) { fatalError() }
}
public extension MTLDevice {
    func makeRenderPipelineState(tileDescriptor descriptor: MTLTileRenderPipelineDescriptor, options: MTLPipelineOption, completionHandler: @escaping @Sendable ((MTLRenderPipelineState)?, MTLRenderPipelineReflection?, (any Error)?) -> Void) { fatalError() }
}
public extension MTLDevice {
    func makeRenderPipelineState(tileDescriptor descriptor: MTLTileRenderPipelineDescriptor, options: MTLPipelineOption, reflection: AutoreleasingUnsafeMutablePointer<MTLAutoreleasedRenderPipelineReflection?>?) throws -> MTLRenderPipelineState { fatalError() }
}
public extension MTLDevice {
    func makeTexture(descriptor: MTLTextureDescriptor, iosurface: IOSurfaceRef, plane: Int) -> (MTLTexture)? { fatalError() }
}
public extension MTLHeap {
    func makeBuffer(length: Int, options: MTLResourceOptions = [], offset: Int) -> (MTLBuffer)? { fatalError() }
}
public extension MTLLibrary {
    func makeFunction(descriptor: MTLFunctionDescriptor) throws -> MTLFunction { fatalError() }
}
public extension MTLLibrary {
    func makeFunction(descriptor: MTLFunctionDescriptor, completionHandler: @escaping @Sendable ((MTLFunction)?, (any Error)?) -> Void) { fatalError() }
}
public extension MTLLibrary {
    func makeFunction(name: String, constantValues: MTLFunctionConstantValues) async throws -> MTLFunction {
        if let f = makeFunction(name: name) { return f }
        throw NSError(domain: "MTLLibraryErrorDomain", code: 3, userInfo: nil)
    }
}
public extension MTLLibrary {
    func makeFunction(name: String, constantValues: MTLFunctionConstantValues, completionHandler: @escaping @Sendable ((MTLFunction)?, (any Error)?) -> Void) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func drawIndexedPrimitives(type primitiveType: MTLPrimitiveType, indexCount: Int, indexType: MTLIndexType, indexBuffer: MTLBuffer, indexBufferOffset: Int) {
        drawIndexedPrimitives(type: primitiveType, indexCount: indexCount, indexType: indexType, indexBuffer: indexBuffer, indexBufferOffset: indexBufferOffset, instanceCount: 1, baseVertex: 0, baseInstance: 0)
    }
}
public extension MTLRenderCommandEncoder {
    func drawIndexedPrimitives(type primitiveType: MTLPrimitiveType, indexCount: Int, indexType: MTLIndexType, indexBuffer: MTLBuffer, indexBufferOffset: Int, instanceCount: Int) {
        drawIndexedPrimitives(type: primitiveType, indexCount: indexCount, indexType: indexType, indexBuffer: indexBuffer, indexBufferOffset: indexBufferOffset, instanceCount: instanceCount, baseVertex: 0, baseInstance: 0)
    }
}
public extension MTLRenderCommandEncoder {
    func drawIndexedPrimitives(type primitiveType: MTLPrimitiveType, indexType: MTLIndexType, indexBuffer: MTLBuffer, indexBufferOffset: Int, indirectBuffer: MTLBuffer, indirectBufferOffset: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func drawPrimitives(type primitiveType: MTLPrimitiveType, indirectBuffer: MTLBuffer, indirectBufferOffset: Int) { fatalError() }
}
public extension MTLRenderCommandEncoder {
    func setFragmentSamplerState(_ sampler: (MTLSamplerState)?, lodMinClamp: Float, lodMaxClamp: Float, index: Int) { setFragmentSamplerState(sampler, index: index) }
}
public extension MTLRenderCommandEncoder {
    func setVertexBuffer(_ buffer: (MTLBuffer)?, offset: Int, attributeStride stride: Int, index: Int) { setVertexBuffer(buffer, offset: offset, index: index) }
}
public extension MTLRenderCommandEncoder {
    func setVertexBytes(_ bytes: UnsafeRawPointer, length: Int, attributeStride stride: Int, index: Int) { setVertexBytes(bytes, length: length, index: index) }
}
public extension MTLTexture {
    func getBytes(_ pixelBytes: UnsafeMutableRawPointer, bytesPerRow: Int, bytesPerImage: Int, from region: MTLRegion, mipmapLevel level: Int, slice: Int) { fatalError() }
}
public extension MTLTexture {
    func replace(region: MTLRegion, mipmapLevel level: Int, slice: Int, withBytes pixelBytes: UnsafeRawPointer, bytesPerRow: Int, bytesPerImage: Int) { fatalError() }
}
