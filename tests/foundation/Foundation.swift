@_exported import DarwulatorObjC

// Rust CoreFoundation C ABI (symbols provided by the host runtime).
@_silgen_name("CFStringCreateWithCString")
func CFStringCreateWithCString(_ alloc: UnsafeRawPointer?, _ s: UnsafePointer<CChar>?, _ enc: UInt32) -> UnsafeRawPointer?
@_silgen_name("CFStringGetCStringPtr")
func CFStringGetCStringPtr(_ s: UnsafeRawPointer?, _ enc: UInt32) -> UnsafePointer<CChar>?
@_silgen_name("CFStringGetLength")
func CFStringGetLength(_ s: UnsafeRawPointer?) -> Int
@_silgen_name("CFStringCreateCopy")
func CFStringCreateCopy(_ alloc: UnsafeRawPointer?, _ s: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFNumberCreate")
func CFNumberCreate(_ alloc: UnsafeRawPointer?, _ kind: Int32, _ value: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFNumberGetValue")
func CFNumberGetValue(_ n: UnsafeRawPointer?, _ kind: Int32, _ out: UnsafeMutableRawPointer?) -> Bool
@_silgen_name("CFNumberIsFloatType")
func CFNumberIsFloatType(_ n: UnsafeRawPointer?) -> Bool
@_silgen_name("CFArrayCreateMutable")
func CFArrayCreateMutable(_ alloc: UnsafeRawPointer?, _ cap: Int, _ cb: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFArrayAppendValue")
func CFArrayAppendValue(_ a: UnsafeRawPointer?, _ v: UnsafeRawPointer?)
@_silgen_name("CFArrayGetCount")
func CFArrayGetCount(_ a: UnsafeRawPointer?) -> Int
@_silgen_name("CFArrayGetValueAtIndex")
func CFArrayGetValueAtIndex(_ a: UnsafeRawPointer?, _ i: Int) -> UnsafeRawPointer?
@_silgen_name("CFDictionaryCreateMutable")
func CFDictionaryCreateMutable(_ alloc: UnsafeRawPointer?, _ cap: Int, _ kcb: UnsafeRawPointer?, _ vcb: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFDictionarySetValue")
func CFDictionarySetValue(_ d: UnsafeRawPointer?, _ k: UnsafeRawPointer?, _ v: UnsafeRawPointer?)
@_silgen_name("CFDictionaryGetValue")
func CFDictionaryGetValue(_ d: UnsafeRawPointer?, _ k: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFDictionaryGetCount")
func CFDictionaryGetCount(_ d: UnsafeRawPointer?) -> Int
@_silgen_name("CFDataCreate")
func CFDataCreate(_ alloc: UnsafeRawPointer?, _ bytes: UnsafePointer<UInt8>?, _ len: Int) -> UnsafeRawPointer?
@_silgen_name("CFDataGetLength")
func CFDataGetLength(_ d: UnsafeRawPointer?) -> Int
@_silgen_name("CFDataGetBytePtr")
func CFDataGetBytePtr(_ d: UnsafeRawPointer?) -> UnsafePointer<UInt8>?
@_silgen_name("CFEqual")
func CFEqual(_ a: UnsafeRawPointer?, _ b: UnsafeRawPointer?) -> Bool
@_silgen_name("CFURLCreateWithFileSystemPath")
func CFURLCreateWithFileSystemPath(_ alloc: UnsafeRawPointer?, _ path: UnsafeRawPointer?, _ style: Int32, _ isDir: UInt8) -> UnsafeRawPointer?
@_silgen_name("CFURLCopyFileSystemPath")
func CFURLCopyFileSystemPath(_ url: UnsafeRawPointer?, _ style: Int32) -> UnsafeRawPointer?
@_silgen_name("CFURLCopyLastPathComponent")
func CFURLCopyLastPathComponent(_ url: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFURLCopyPathExtension")
func CFURLCopyPathExtension(_ url: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFURLGetString")
func CFURLGetString(_ url: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFURLCreateCopyAppendingPathComponent")
func CFURLCreateCopyAppendingPathComponent(_ alloc: UnsafeRawPointer?, _ url: UnsafeRawPointer?, _ comp: UnsafeRawPointer?, _ isDir: UInt8) -> UnsafeRawPointer?
@_silgen_name("strdup")
func dw_strdup(_ s: UnsafePointer<CChar>) -> UnsafeMutablePointer<CChar>?
@_silgen_name("CFRetain")
@discardableResult func CFRetain(_ p: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFRelease")
func CFRelease(_ p: UnsafeRawPointer?)

private func dupCString(_ cfString: UnsafeRawPointer?) -> UnsafePointer<CChar>? {
    guard let cfString, let p = CFStringGetCStringPtr(cfString, 0x08000100) else { return nil }
    return UnsafePointer(dw_strdup(p))
}

/// `NSString` — Swift `@objc` reference-type string backed by Rust CFString.
@objc(NSString)
public class NSString: NSObject {
    var cf: UnsafeRawPointer?

    @objc public override init() {
        super.init()
        cf = CFStringCreateWithCString(nil, "", 0x08000100)
    }

    @objc public init(utf8String: UnsafePointer<CChar>?) {
        super.init()
        cf = CFStringCreateWithCString(nil, utf8String, 0x08000100)
    }

    @objc public func length() -> Int { CFStringGetLength(cf) }
    @objc public func utf8String() -> UnsafePointer<CChar>? { CFStringGetCStringPtr(cf, 0x08000100) }
    @objc public func isEqual(_ other: UnsafeRawPointer?) -> Int32 { CFEqual(cf, other) ? 1 : 0 }
    @objc public func copy() -> NSString {
        let o = NSString()
        if let c = cf { o.setCF(CFStringCreateCopy(nil, c)) }
        return o
    }

    func setCF(_ p: UnsafeRawPointer?) {
        if let old = cf { CFRelease(old) }
        cf = p
    }
    func cfValue() -> UnsafeRawPointer? { cf }
    deinit { if let c = cf { CFRelease(c) } }
}

/// `NSNumber` — reference-type number backed by Rust CFNumber.
@objc(NSNumber)
public class NSNumber: NSObject {
    var cf: UnsafeRawPointer?

    @objc public init(int64 value: Int64) {
        super.init()
        var v = value
        cf = CFNumberCreate(nil, 4, &v)
    }

    @objc public init(double value: Double) {
        super.init()
        var v = value
        cf = CFNumberCreate(nil, 6, &v)
    }

    @objc public func intValue() -> Int64 {
        var v: Int64 = 0
        _ = CFNumberGetValue(cf, 4, &v)
        return v
    }

    @objc public func doubleValue() -> Double {
        var v: Double = 0
        _ = CFNumberGetValue(cf, 6, &v)
        return v
    }

    @objc public func isFloat() -> Int32 { CFNumberIsFloatType(cf) ? 1 : 0 }
    func cfValue() -> UnsafeRawPointer? { cf }
    deinit { if let c = cf { CFRelease(c) } }
}

extension NSNumber {
    /// Wrap an existing CF object (retained).
    func adopt(_ p: UnsafeRawPointer) -> NSNumber {
        let n = NSNumber(int64: 0)
        if let old = n.cf { CFRelease(old) }
        n.cf = CFRetain(p)
        return n
    }
}

/// `NSArray` — reference-type mutable array backed by Rust CFArray.
@objc(NSArray)
public class NSArray: NSObject {
    var cf: UnsafeRawPointer?

    @objc public override init() {
        super.init()
        cf = CFArrayCreateMutable(nil, 0, nil)
    }

    @objc public func count() -> Int { CFArrayGetCount(cf) }
    @objc public func addString(_ s: NSString) { CFArrayAppendValue(cf, s.cfValue()) }
    @objc public func addNumber(_ n: NSNumber) { CFArrayAppendValue(cf, n.cfValue()) }

    @objc public func stringAt(_ i: Int) -> NSString? {
        guard let p = CFArrayGetValueAtIndex(cf, i) else { return nil }
        let s = NSString()
        s.setCF(CFRetain(p))
        return s
    }

    @objc public func numberAt(_ i: Int) -> NSNumber? {
        guard let p = CFArrayGetValueAtIndex(cf, i) else { return nil }
        return NSNumber(int64: 0).adopt(p)
    }

    func cfValue() -> UnsafeRawPointer? { cf }
    deinit { if let c = cf { CFRelease(c) } }
}

/// `NSDictionary` — reference-type dictionary backed by Rust CFDictionary.
@objc(NSDictionary)
public class NSDictionary: NSObject {
    var cf: UnsafeRawPointer?

    @objc public override init() {
        super.init()
        cf = CFDictionaryCreateMutable(nil, 0, nil, nil)
    }

    @objc public func count() -> Int { CFDictionaryGetCount(cf) }
    @objc public func setString(_ key: NSString, _ value: NSString) { CFDictionarySetValue(cf, key.cfValue(), value.cfValue()) }
    @objc public func setNumber(_ key: NSString, _ value: NSNumber) { CFDictionarySetValue(cf, key.cfValue(), value.cfValue()) }

    @objc public func stringForKey(_ key: NSString) -> NSString? {
        guard let p = CFDictionaryGetValue(cf, key.cfValue()) else { return nil }
        let s = NSString()
        s.setCF(CFRetain(p))
        return s
    }

    @objc public func numberForKey(_ key: NSString) -> NSNumber? {
        guard let p = CFDictionaryGetValue(cf, key.cfValue()) else { return nil }
        return NSNumber(int64: 0).adopt(p)
    }

    func cfValue() -> UnsafeRawPointer? { cf }
    deinit { if let c = cf { CFRelease(c) } }
}

/// `NSData` — reference-type byte buffer backed by Rust CFData.
@objc(NSData)
public class NSData: NSObject {
    var cf: UnsafeRawPointer?

    @objc public init(bytes: UnsafePointer<UInt8>?, count: Int) {
        super.init()
        cf = CFDataCreate(nil, bytes, count)
    }

    @objc public func length() -> Int { CFDataGetLength(cf) }
    @objc public func bytes() -> UnsafePointer<UInt8>? { CFDataGetBytePtr(cf) }
    func cfValue() -> UnsafeRawPointer? { cf }
    deinit { if let c = cf { CFRelease(c) } }
}

/// `NSURL` — reference-type file URL backed by Rust CFURL.
@objc(NSURL)
public class NSURL: NSObject {
    var cf: UnsafeRawPointer?

    @objc public init(filePath: UnsafePointer<CChar>?) {
        super.init()
        let s = CFStringCreateWithCString(nil, filePath, 0x08000100)
        cf = CFURLCreateWithFileSystemPath(nil, s, 0, 0)
        if let s { CFRelease(s) }
    }

    init(appending url: UnsafeRawPointer?, comp: UnsafePointer<CChar>?) {
        super.init()
        let s = CFStringCreateWithCString(nil, comp, 0x08000100)
        cf = CFURLCreateCopyAppendingPathComponent(nil, url, s, 0)
        if let s { CFRelease(s) }
    }

    @objc public func path() -> UnsafePointer<CChar>? { dupCString(CFURLCopyFileSystemPath(cf, 0)) }
    @objc public func lastPathComponent() -> UnsafePointer<CChar>? { dupCString(CFURLCopyLastPathComponent(cf)) }
    @objc public func pathExtension() -> UnsafePointer<CChar>? { dupCString(CFURLCopyPathExtension(cf)) }
    @objc public func absoluteString() -> UnsafePointer<CChar>? { dupCString(CFURLGetString(cf)) }

    @objc public func appendingPathComponent(_ comp: UnsafePointer<CChar>?) -> NSURL {
        return NSURL(appending: cf, comp: comp)
    }

    func cfValue() -> UnsafeRawPointer? { cf }
    deinit { if let c = cf { CFRelease(c) } }
}

// ---- C entry points ----

@_cdecl("dw_nsstring_new")
public func dw_nsstring_new(_ s: UnsafePointer<CChar>) -> UnsafeMutableRawPointer {
    return Unmanaged.passRetained(NSString(utf8String: s)).toOpaque()
}

@_cdecl("dw_nsstring_cstr")
public func dw_nsstring_cstr(_ p: UnsafeMutableRawPointer) -> UnsafePointer<CChar>? {
    return Unmanaged<NSString>.fromOpaque(p).takeUnretainedValue().utf8String()
}

@_cdecl("dw_nsurl_new")
public func dw_nsurl_new(_ path: UnsafePointer<CChar>) -> UnsafeMutableRawPointer {
    return Unmanaged.passRetained(NSURL(filePath: path)).toOpaque()
}
