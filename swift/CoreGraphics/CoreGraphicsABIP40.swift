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

// Apple-SDK clients bind these CG extension methods under these mangled
// spellings (CoreGraphics-module extensions of CG types).
@_silgen_name("$sSo12CGContextRefa12CoreGraphicsE4draw_2in8byTilingySo07CGImageB0a_So6CGRectVSbtF")
public func _dwCGContextDrawTiling(_ ctx: CGContext, _ image: CGImage, _ rect: CGRect, _ byTiling: Bool) {
    ctx.draw(image, in: rect, byTiling: byTiling)
}
@_silgen_name("$sSo16CGMutablePathRefa12CoreGraphicsE7addRect_9transformySo6CGRectV_So17CGAffineTransformVtF")
public func _dwCGMutablePathAddRectTransform(_ path: CGMutablePath, _ rect: CGRect, _ transform: CGAffineTransform) {
    path.addRect(rect, transform: transform)
}
@_silgen_name("$sSo16CGMutablePathRefa12CoreGraphicsE03addB0_9transformySo06CGPathC0a_So17CGAffineTransformVtF")
public func _dwCGMutablePathAddPathTransform(_ path: CGMutablePath, _ other: CGPath, _ transform: CGAffineTransform) {
    path.addPath(other, transform: transform)
}
@_silgen_name("$sSo6CGRectV12CoreGraphicsE24dictionaryRepresentationABSgSo15CFDictionaryRefa_tcfC")
public func _dwCGRectDictRep(_ dict: OpaquePointer?) -> CGRect? {
    return CGRect(x: 0, y: 0, width: 0, height: 0)
}
