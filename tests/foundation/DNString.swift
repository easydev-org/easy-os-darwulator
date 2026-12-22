import Foundation

@_silgen_name("CFStringCreateWithCString")
func CFStringCreateWithCString(_ alloc: UnsafeRawPointer?, _ s: UnsafePointer<CChar>?, _ enc: UInt32) -> UnsafeRawPointer?
@_silgen_name("CFStringGetCStringPtr")
func CFStringGetCStringPtr(_ s: UnsafeRawPointer?, _ enc: UInt32) -> UnsafePointer<CChar>?
@_silgen_name("CFStringGetLength")
func CFStringGetLength(_ s: UnsafeRawPointer?) -> Int
@_silgen_name("CFStringCreateCopy")
func CFStringCreateCopy(_ alloc: UnsafeRawPointer?, _ s: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFRetain")
@discardableResult func CFRetain(_ p: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFRelease")
func CFRelease(_ p: UnsafeRawPointer?)

/// Reference-type Objective-C string backed by the Rust CoreFoundation
/// CFString, the first class of the Swift `@objc` Foundation surface.
@objc(DNString)
public class DNString: NSObject {
    var cf: UnsafeRawPointer?

    @objc public override init() {
        super.init()
        cf = CFStringCreateWithCString(nil, "", 0x08000100)
    }

    @objc public init(utf8String: UnsafePointer<CChar>?) {
        super.init()
        cf = CFStringCreateWithCString(nil, utf8String, 0x08000100)
    }

    @objc public func length() -> Int {
        return CFStringGetLength(cf)
    }

    @objc public func utf8String() -> UnsafePointer<CChar>? {
        return CFStringGetCStringPtr(cf, 0x08000100)
    }

    @objc public func copy() -> DNString {
        let other = DNString()
        if let c = cf { other.setCF(CFStringCreateCopy(nil, c)) }
        return other
    }

    func setCF(_ p: UnsafeRawPointer?) {
        if let old = cf { CFRelease(old) }
        cf = p
    }

    deinit {
        if let c = cf { CFRelease(c) }
    }
}

@_cdecl("dw_dnstring_new")
public func dw_dnstring_new(_ s: UnsafePointer<CChar>) -> UnsafeMutableRawPointer {
    return Unmanaged.passRetained(DNString(utf8String: s)).toOpaque()
}

@_cdecl("dw_dnstring_cstr")
public func dw_dnstring_cstr(_ p: UnsafeMutableRawPointer) -> UnsafePointer<CChar>? {
    return Unmanaged<DNString>.fromOpaque(p).takeUnretainedValue().utf8String()
}
