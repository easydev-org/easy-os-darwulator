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

// ---- CGDisplay* C functions (zellij/AppKit display queries) ----
@_cdecl("CGMainDisplayID")
public func _dwCGMainDisplayID() -> UInt32 { return 1 }
@_cdecl("CGDisplayPixelsWide")
public func _dwCGDisplayPixelsWide(_ d: UInt32) -> Int { return _dwDisplayPixels(d).0 }
@_cdecl("CGDisplayPixelsHigh")
public func _dwCGDisplayPixelsHigh(_ d: UInt32) -> Int { return _dwDisplayPixels(d).1 }
@_cdecl("CGDisplayBounds")
public func _dwCGDisplayBounds(_ d: UInt32) -> CGRect { return _dwDisplayBounds(d) }
@_cdecl("CGDisplayModelNumber")
public func _dwCGDisplayModelNumber(_ d: UInt32) -> UInt32 { return 1 }
@_cdecl("CGDisplayModeGetRefreshRate")
public func _dwCGDisplayModeGetRefreshRate(_ m: OpaquePointer?) -> Double { return 60.0 }
@_cdecl("CGDisplayModeRetain")
public func _dwCGDisplayModeRetain(_ m: OpaquePointer?) -> OpaquePointer? { return m }
@_cdecl("CGDisplayModeRelease")
public func _dwCGDisplayModeRelease(_ m: OpaquePointer?) {}
@_cdecl("CGDisplayCreateUUIDFromDisplayID")
public func _dwCGDisplayCreateUUIDFromDisplayID(_ d: UInt32) -> OpaquePointer? { return nil }
@_cdecl("CGDisplayGetDisplayIDFromUUID")
public func _dwCGDisplayGetDisplayIDFromUUID(_ u: OpaquePointer?) -> UInt32 { return 1 }
@_cdecl("CGGetActiveDisplayList")
public func _dwCGGetActiveDisplayList(_ max: UInt32, _ list: UnsafeMutablePointer<UInt32>?, _ count: UnsafeMutablePointer<UInt32>?) -> Int32 {
    return Int32(_dwGetActiveDisplayList(max, list, count).rawValue)
}
@_cdecl("CGDisplayCapture")
public func _dwCGDisplayCapture(_ d: UInt32) -> Int32 { return 0 }
@_cdecl("CGDisplayRelease")
public func _dwCGDisplayRelease(_ d: UInt32) -> Int32 { return 0 }
@_cdecl("CGDisplaySetDisplayMode")
public func _dwCGDisplaySetDisplayMode(_ d: UInt32, _ m: OpaquePointer?, _ o: OpaquePointer?) -> Int32 { return 0 }
@_cdecl("CGAcquireDisplayFadeReservation")
public func _dwCGAcquireDisplayFadeReservation(_ secs: Double, _ token: UnsafeMutablePointer<UInt32>?) -> Int32 {
    if let token { token.pointee = 1 }
    return 0
}
@_cdecl("CGReleaseDisplayFadeReservation")
public func _dwCGReleaseDisplayFadeReservation(_ token: UInt32) -> Int32 { return 0 }
@_cdecl("CGDisplayFade")
public func _dwCGDisplayFade(_ token: UInt32, _ dur: Double, _ mode: UInt32, _ start: Double, _ end: Double, _ sync: UInt32) -> Int32 { return 0 }
@_cdecl("CGSMainConnectionID")
public func _dwCGSMainConnectionID() -> UInt32 { return 1 }
@_cdecl("CGSSetWindowBackgroundBlurRadius")
public func _dwCGSSetWindowBackgroundBlurRadius(_ cid: UInt32, _ win: UInt32, _ r: UInt32) -> Int32 { return 0 }
@_cdecl("CGShieldingWindowLevel")
public func _dwCGShieldingWindowLevel() -> Int32 { return 2147 }
@_cdecl("CGRestorePermanentDisplayConfiguration")
public func _dwCGRestorePermanentDisplayConfiguration() -> Int32 { return 0 }
@_cdecl("CGDisplayCopyDisplayMode")
public func _dwCGDisplayCopyDisplayMode(_ d: UInt32) -> OpaquePointer? { return nil }
@_cdecl("CGDisplayCopyAllDisplayModes")
public func _dwCGDisplayCopyAllDisplayModes(_ d: UInt32, _ o: OpaquePointer?) -> OpaquePointer? { return nil }
@_cdecl("CGDisplayModeGetWidth")
public func _dwCGDisplayModeGetWidth(_ m: OpaquePointer?) -> Int { return 1920 }
@_cdecl("CGDisplayModeGetHeight")
public func _dwCGDisplayModeGetHeight(_ m: OpaquePointer?) -> Int { return 1080 }
@_cdecl("CGDisplayModeGetPixelWidth")
public func _dwCGDisplayModeGetPixelWidth(_ m: OpaquePointer?) -> Int { return 1920 }
@_cdecl("CGDisplayModeGetPixelHeight")
public func _dwCGDisplayModeGetPixelHeight(_ m: OpaquePointer?) -> Int { return 1080 }
@_cdecl("CGDisplayModeGetIOFlags")
public func _dwCGDisplayModeGetIOFlags(_ m: OpaquePointer?) -> UInt32 { return 0 }
@_cdecl("CGDisplayModeGetIODisplayModeID")
public func _dwCGDisplayModeGetIODisplayModeID(_ m: OpaquePointer?) -> Int32 { return 1 }

// ---- CoreImage bridge: raw RGBA8 pixel access on CGImage ----------------
// CoreImage (ObjC) moves pixels in/out of CGImage through these helpers; the
// CGImage class stores `pixels: [UInt8]` (top-left origin, RGBA).
@_cdecl("_dwCGImageCopyPixels")
public func _dwCGImageCopyPixels(_ img: OpaquePointer?, _ outW: UnsafeMutablePointer<Int32>?, _ outH: UnsafeMutablePointer<Int32>?) -> UnsafePointer<UInt8>? {
    guard let img else { return nil }
    let g = Unmanaged<CGImage>.fromOpaque(UnsafeRawPointer(img)).takeUnretainedValue()
    outW?.pointee = Int32(g.width)
    outH?.pointee = Int32(g.height)
    if g.pixels.isEmpty { return nil }
    let buf = UnsafeMutablePointer<UInt8>.allocate(capacity: g.pixels.count)
    g.pixels.withUnsafeBufferPointer { src in
        if let base = src.baseAddress { for i in 0..<g.pixels.count { buf[i] = base[i] } }
    }
    return UnsafePointer(buf)
}
@_cdecl("_dwCGImageCreateRGBA")
public func _dwCGImageCreateRGBA(_ pixels: UnsafePointer<UInt8>?, _ w: Int, _ h: Int) -> OpaquePointer? {
    guard let pixels, w > 0, h > 0 else { return nil }
    var arr = [UInt8](repeating: 0, count: w * h * 4)
    for i in 0..<(w * h * 4) { arr[i] = pixels[i] }
    let img = CGImage(width: w, height: h, rgba: arr)
    return OpaquePointer(Unmanaged.passRetained(img).toOpaque())
}
