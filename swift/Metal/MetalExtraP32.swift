// P27.32: Metal optional protocol members (requirements + defaults).
import Foundation
import CoreGraphics

public extension MTLBlitCommandEncoder {
    func getTextureAccessCounters(_ texture: MTLTexture, region: MTLRegion, mipLevel: Int, slice: Int, resetCounters: Bool, countersBuffer: MTLBuffer, countersBufferOffset: Int) {}
    func resetTextureAccessCounters(_ texture: MTLTexture, region: MTLRegion, mipLevel: Int, slice: Int) {}
}
public extension MTLDevice {
    func convertSparsePixelRegions(_ pixelRegions: UnsafePointer<MTLRegion>, toTileRegions tileRegions: UnsafeMutablePointer<MTLRegion>, withTileSize tileSize: MTLSize, alignmentMode mode: MTLSparseTextureRegionAlignmentMode, numRegions: Int) {}
    func convertSparseTileRegions(_ tileRegions: UnsafePointer<MTLRegion>, toPixelRegions pixelRegions: UnsafeMutablePointer<MTLRegion>, withTileSize tileSize: MTLSize, numRegions: Int) {}
}
public extension MTLResourceStateCommandEncoder {
    func moveTextureMappings(sourceTexture: MTLTexture, sourceSlice: Int, sourceLevel: Int, sourceOrigin: MTLOrigin, sourceSize: MTLSize, destinationTexture: MTLTexture, destinationSlice: Int, destinationLevel: Int, destinationOrigin: MTLOrigin) {}
    func update(_ fence: MTLFence) {}
    func updateTextureMapping(_ texture: MTLTexture, mode: MTLSparseTextureMappingMode, indirectBuffer: MTLBuffer, indirectBufferOffset: Int) {}
    func updateTextureMapping(_ texture: MTLTexture, mode: MTLSparseTextureMappingMode, region: MTLRegion, mipLevel: Int, slice: Int) {}
    func updateTextureMappings(_ texture: MTLTexture, mode: MTLSparseTextureMappingMode, regions: UnsafePointer<MTLRegion>, mipLevels: UnsafePointer<Int>, slices: UnsafePointer<Int>, numRegions: Int) {}
    func wait(for fence: MTLFence) {}
}
public extension MTLTexture {
    var firstMipmapInTail: Int { return 0 }
    var isSparse: Bool { return false }
    var tailSizeInBytes: Int { return 0 }
}
