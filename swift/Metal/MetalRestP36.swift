// P27.28: Metal remaining surface members (signature-aware).

import Foundation
import CoreGraphics

public extension MTLBinaryArchiveError.Code {
    static func ~= (match: Self, error: any Error) -> Bool { fatalError() }
}
public extension MTLBinaryArchiveError {
    static var compilationFailure: MTLBinaryArchiveError.Code { fatalError() }
}
public extension MTLBinaryArchiveError {
    static var internalError: MTLBinaryArchiveError.Code { fatalError() }
}
public extension MTLBinaryArchiveError {
    static var invalidFile: MTLBinaryArchiveError.Code { fatalError() }
}
public extension MTLBinaryArchiveError {
    static var none: MTLBinaryArchiveError.Code { fatalError() }
}
public extension MTLBinaryArchiveError {
    static var unexpectedElement: MTLBinaryArchiveError.Code { fatalError() }
}
public extension MTLCommandBufferError.Code {
    static func ~= (match: Self, error: any Error) -> Bool { fatalError() }
}
public extension MTLCounterSampleBufferError.Code {
    static func ~= (match: Self, error: any Error) -> Bool { fatalError() }
}
public extension MTLCounterSampleBufferError {
    static var `internal`: MTLCounterSampleBufferError.Code { fatalError() }
}
public extension MTLCounterSampleBufferError {
    static var invalid: MTLCounterSampleBufferError.Code { fatalError() }
}
public extension MTLCounterSampleBufferError {
    static var outOfMemory: MTLCounterSampleBufferError.Code { fatalError() }
}
public extension MTLDevice {
    func makeBuffer(bytes pointer: UnsafeRawPointer, length: Int, options: MTLResourceOptions = []) -> (MTLBuffer)? { fatalError() }
}
public extension MTLDevice {
    func makeBuffer(bytesNoCopy pointer: UnsafeMutableRawPointer, length: Int, options: MTLResourceOptions = [], deallocator: ((UnsafeMutableRawPointer, Int) -> Void)? = nil) -> (MTLBuffer)? { fatalError() }
}
public extension MTLDynamicLibraryError.Code {
    static func ~= (match: Self, error: any Error) -> Bool { fatalError() }
}
public extension MTLDynamicLibraryError {
    static var compilationFailure: MTLDynamicLibraryError.Code { fatalError() }
}
public extension MTLDynamicLibraryError {
    static var dependencyLoadFailure: MTLDynamicLibraryError.Code { fatalError() }
}
public extension MTLDynamicLibraryError {
    static var invalidFile: MTLDynamicLibraryError.Code { fatalError() }
}
public extension MTLDynamicLibraryError {
    static var none: MTLDynamicLibraryError.Code { fatalError() }
}
public extension MTLDynamicLibraryError {
    static var unresolvedInstallName: MTLDynamicLibraryError.Code { fatalError() }
}
public extension MTLDynamicLibraryError {
    static var unsupported: MTLDynamicLibraryError.Code { fatalError() }
}
public extension MTLIOError.Code {
    static func ~= (match: Self, error: any Error) -> Bool { fatalError() }
}
public extension MTLIOError {
    static var `internal`: MTLIOError.Code { fatalError() }
}
public extension MTLIOError {
    static var urlInvalid: MTLIOError.Code { fatalError() }
}
public extension MTLLibraryError.Code {
    static func ~= (match: Self, error: any Error) -> Bool { fatalError() }
}
public extension MTLLibraryError {
    static var compileFailure: MTLLibraryError.Code { fatalError() }
}
public extension MTLLibraryError {
    static var compileWarning: MTLLibraryError.Code { fatalError() }
}
public extension MTLLibraryError {
    static var fileNotFound: MTLLibraryError.Code { fatalError() }
}
public extension MTLLibraryError {
    static var functionNotFound: MTLLibraryError.Code { fatalError() }
}
public extension MTLLibraryError {
    static var `internal`: MTLLibraryError.Code { fatalError() }
}
public extension MTLLibraryError {
    static var unsupported: MTLLibraryError.Code { fatalError() }
}
public extension MTLTextureDescriptor {
    class func textureBufferDescriptor(with pixelFormat: MTLPixelFormat, width: Int, resourceOptions: MTLResourceOptions = [], usage: MTLTextureUsage) -> MTLTextureDescriptor { fatalError() }
}
