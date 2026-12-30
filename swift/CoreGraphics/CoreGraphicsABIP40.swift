// P40: Apple-ABI extension symbols on CoreGraphics types (Foundation/AppKit
// clients bind these on CGRect/CGPoint/CGSize).  CGContext.draw / CGMutablePath
// addPath/addRect already exist in the CoreGraphics module; only the extra
// spellings/free functions are needed here.
extension CGRect {
    public var debugDescription: String { return "CGRect(origin: \(origin), size: \(size))" }
    public init?(dictionaryRepresentation dict: CFDictionary?) { self = CGRect(x: 0, y: 0, width: 0, height: 0) }
}
extension CGPoint {
    public var debugDescription: String { return "(\(x), \(y))" }
}
extension CGSize {
    public var debugDescription: String { return "(\(width), \(height))" }
}

// ---- C-ABI CGImage accessors (Apple clients call these C functions) ----
@_cdecl("CGImageGetWidth")
public func _dwCGImageGetWidth(_ img: OpaquePointer?) -> Int {
    guard let img else { return 0 }
    return Unmanaged<CGImage>.fromOpaque(UnsafeRawPointer(img)).takeUnretainedValue().width
}
@_cdecl("CGImageGetHeight")
public func _dwCGImageGetHeight(_ img: OpaquePointer?) -> Int {
    guard let img else { return 0 }
    return Unmanaged<CGImage>.fromOpaque(UnsafeRawPointer(img)).takeUnretainedValue().height
}
@_cdecl("CGImageGetBitsPerComponent")
public func _dwCGImageGetBitsPerComponent(_ img: OpaquePointer?) -> Int {
    guard let img else { return 0 }
    return Unmanaged<CGImage>.fromOpaque(UnsafeRawPointer(img)).takeUnretainedValue().bitsPerComponent
}
@_cdecl("CGImageGetBitsPerPixel")
public func _dwCGImageGetBitsPerPixel(_ img: OpaquePointer?) -> Int {
    guard let img else { return 0 }
    return Unmanaged<CGImage>.fromOpaque(UnsafeRawPointer(img)).takeUnretainedValue().bitsPerPixel
}
@_cdecl("CGImageGetBytesPerRow")
public func _dwCGImageGetBytesPerRow(_ img: OpaquePointer?) -> Int {
    guard let img else { return 0 }
    return Unmanaged<CGImage>.fromOpaque(UnsafeRawPointer(img)).takeUnretainedValue().bytesPerRow
}
