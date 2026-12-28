// P27.28: Metal remaining surface members (signature-aware).

import Foundation
import CoreGraphics

public extension MTLBlitCommandEncoder {
    func synchronize(texture: MTLTexture, slice: Int, level: Int) { fatalError() }
}
public extension MTLCommandQueue {
    func makeCommandBuffer(descriptor: MTLCommandBufferDescriptor) -> (MTLCommandBuffer)? { fatalError() }
}
public extension MTLComputeCommandEncoder {
    func dispatchThreadgroups(indirectBuffer: MTLBuffer, indirectBufferOffset: Int, threadsPerThreadgroup: MTLSize) { fatalError() }
}
public extension MTLDevice {
    func makeCommandQueue(descriptor: MTLCommandQueueDescriptor) -> (MTLCommandQueue)? { fatalError() }
}
public extension MTLDevice {
    func makeCommandQueue(maxCommandBufferCount: Int) -> (MTLCommandQueue)? { fatalError() }
}
public extension MTLDevice {
    func makeComputePipelineState(function computeFunction: MTLFunction) async throws -> MTLComputePipelineState { fatalError() }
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
    func makeLibrary(stitchedDescriptor descriptor: MTLStitchedLibraryDescriptor) async throws -> MTLLibrary { fatalError() }
}
public extension MTLDevice {
    func makeLibrary(stitchedDescriptor descriptor: MTLStitchedLibraryDescriptor, completionHandler: @escaping @Sendable ((MTLLibrary)?, (any Error)?) -> Void) { fatalError() }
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
public extension MTLLibrary {
    func makeFunction(descriptor: MTLFunctionDescriptor) throws -> MTLFunction { fatalError() }
}
public extension MTLLibrary {
    func makeFunction(descriptor: MTLFunctionDescriptor, completionHandler: @escaping @Sendable ((MTLFunction)?, (any Error)?) -> Void) { fatalError() }
}
