import Foundation

// Rust CoreFoundation C ABI (symbols provided by the host runtime).
@_silgen_name("CFStringCreateWithCString")
func CFStringCreateWithCString(_ alloc: UnsafeRawPointer?, _ s: UnsafePointer<CChar>?, _ enc: UInt32) -> UnsafeRawPointer?
@_silgen_name("CFStringGetCStringPtr")
func CFStringGetCStringPtr(_ s: UnsafeRawPointer?, _ enc: UInt32) -> UnsafePointer<CChar>?
@_silgen_name("CFStringGetLength")
func CFStringGetLength(_ s: UnsafeRawPointer?) -> Int
@_silgen_name("CFRetain")
@discardableResult func CFRetain(_ p: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFRelease")
func CFRelease(_ p: UnsafeRawPointer?)

/// A tiny Swift `@objc` API surface over the Rust CoreFoundation: the kind of
/// class a Foundation/AppKit implementation in this project exposes to apps.
@objc(DWBox)
public class DWBox: NSObject {
    @objc public var value: Int32 = 0
    var cf: UnsafeRawPointer?

    @objc public init(text: UnsafePointer<CChar>) {
        super.init()
        cf = CFStringCreateWithCString(nil, text, 0x08000100)
        value = Int32(CFStringGetLength(cf))
    }

    @objc public func text() -> UnsafePointer<CChar>? {
        return CFStringGetCStringPtr(cf, 0x08000100)
    }

    @objc public func length() -> Int32 {
        return Int32(CFStringGetLength(cf))
    }

    deinit {
        if let c = cf { CFRelease(c) }
    }
}

@_cdecl("dwkit_make_box")
public func dwkit_make_box(_ s: UnsafePointer<CChar>) -> UnsafeMutableRawPointer {
    let b = DWBox(text: s)
    return Unmanaged.passRetained(b).toOpaque()
}

@_cdecl("dwkit_box_text")
public func dwkit_box_text(_ p: UnsafeMutableRawPointer) -> UnsafePointer<CChar>? {
    let b = Unmanaged<DWBox>.fromOpaque(p).takeUnretainedValue()
    return b.text()
}
