import ObjectiveC
@_exported import Foundation

// ---- Objective-C runtime entry points (C ABI, exported by darwulator-objc) ----
// Declared here with @_silgen_name rather than in ObjectiveCClang's header
// because introducing ObjC `id`/`SEL` typedefs into the Clang module makes
// Swift's ClangImporter reinterpret SwiftShims' ObjCShims.h placeholders.
public typealias SEL = UnsafeRawPointer
public typealias IMP = UnsafeRawPointer
public typealias Method = UnsafeRawPointer
public typealias Class = UnsafeRawPointer
public typealias objc_AssociationPolicy = Int32
public let OBJC_ASSOCIATION_ASSIGN: Int32 = 0
public let OBJC_ASSOCIATION_RETAIN_NONATOMIC: Int32 = 1
public let OBJC_ASSOCIATION_COPY_NONATOMIC: Int32 = 3
public let OBJC_ASSOCIATION_RETAIN: Int32 = 0x301
public let OBJC_ASSOCIATION_COPY: Int32 = 0x303

@_silgen_name("objc_setAssociatedObject")
public func objc_setAssociatedObject(_ object: AnyObject?, _ key: UnsafeRawPointer?, _ value: AnyObject?, _ policy: Int32)
@_silgen_name("objc_getAssociatedObject")
public func objc_getAssociatedObject(_ object: AnyObject?, _ key: UnsafeRawPointer?) -> AnyObject?
@_silgen_name("objc_removeAssociatedObjects")
public func objc_removeAssociatedObjects(_ object: AnyObject?)
@_silgen_name("class_getInstanceMethod")
public func class_getInstanceMethod(_ cls: UnsafeRawPointer?, _ name: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("method_getImplementation")
public func method_getImplementation(_ m: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("method_setImplementation")
public func method_setImplementation(_ m: UnsafeRawPointer?, _ imp: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("method_exchangeImplementations")
public func method_exchangeImplementations(_ m1: UnsafeRawPointer?, _ m2: UnsafeRawPointer?)
@_silgen_name("method_getName")
public func method_getName(_ m: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("class_addMethod")
public func class_addMethod(_ cls: UnsafeRawPointer?, _ name: UnsafeRawPointer?, _ imp: UnsafeRawPointer?, _ types: UnsafePointer<CChar>?) -> Bool
@_silgen_name("class_replaceMethod")
public func class_replaceMethod(_ cls: UnsafeRawPointer?, _ name: UnsafeRawPointer?, _ imp: UnsafeRawPointer?, _ types: UnsafePointer<CChar>?) -> UnsafeRawPointer?
@_silgen_name("sel_registerName")
public func sel_registerName(_ name: UnsafePointer<CChar>?) -> UnsafeRawPointer?
@_silgen_name("sel_getName")
public func sel_getName(_ sel: UnsafeRawPointer?) -> UnsafePointer<CChar>?
@_silgen_name("object_getClass")
public func object_getClass(_ obj: AnyObject?) -> UnsafeRawPointer?
@_silgen_name("class_getName")
public func class_getName(_ cls: UnsafeRawPointer?) -> UnsafePointer<CChar>?
@_silgen_name("class_respondsToSelector")
public func class_respondsToSelector(_ cls: UnsafeRawPointer?, _ sel: UnsafeRawPointer?) -> Bool
@_silgen_name("imp_implementationWithBlock")
public func imp_implementationWithBlock(_ block: UnsafeRawPointer?) -> IMP?
@_silgen_name("imp_getBlock")
public func imp_getBlock(_ imp: IMP?) -> UnsafeRawPointer?
@_silgen_name("imp_removeBlock")
public func imp_removeBlock(_ imp: IMP?) -> Bool
@_silgen_name("objc_getClass")
public func objc_getClass(_ name: UnsafePointer<CChar>?) -> UnsafeRawPointer?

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
@_silgen_name("CFDateGetAbsoluteTime")
func CFDateGetAbsoluteTime(_ d: UnsafeRawPointer?) -> Double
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
@_silgen_name("CFURLCreateWithString")
func CFURLCreateWithString(_ alloc: UnsafeRawPointer?, _ s: UnsafeRawPointer?, _ base: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFURLCreateCopyAppendingPathComponent")
func CFURLCreateCopyAppendingPathComponent(_ alloc: UnsafeRawPointer?, _ url: UnsafeRawPointer?, _ comp: UnsafeRawPointer?, _ isDir: UInt8) -> UnsafeRawPointer?
@_silgen_name("CFURLCopyStandardizedURL")
func CFURLCopyStandardizedURL(_ url: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFURLCopyScheme")
func CFURLCopyScheme(_ url: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFURLCopyPath")
func CFURLCopyPath(_ url: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFURLCopyQueryString")
func CFURLCopyQueryString(_ url: UnsafeRawPointer?, _ delim: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFURLCopyFragment")
func CFURLCopyFragment(_ url: UnsafeRawPointer?, _ delim: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFURLCreateCopyDeletingLastPathComponent")
func CFURLCreateCopyDeletingLastPathComponent(_ alloc: UnsafeRawPointer?, _ url: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFURLCreateCopyAppendingPathExtension")
func CFURLCreateCopyAppendingPathExtension(_ alloc: UnsafeRawPointer?, _ url: UnsafeRawPointer?, _ ext: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFURLCreateCopyDeletingPathExtension")
func CFURLCreateCopyDeletingPathExtension(_ alloc: UnsafeRawPointer?, _ url: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFURLCopyPathComponents")
func CFURLCopyPathComponents(_ url: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFURLCopyResolvedFileSystemPath")
func CFURLCopyResolvedFileSystemPath(_ url: UnsafeRawPointer?) -> UnsafeRawPointer?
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


// ---- ObjC class-name check (avoids Swift `as?` dynamic casts on @objc classes) ----
@_silgen_name("dw_objc_isKindOf")
func dw_objc_isKindOf_c(_ obj: UnsafeRawPointer?, _ name: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_objc_className")
func dw_objc_className(_ obj: UnsafeRawPointer?) -> UnsafePointer<CChar>?

func dw_objc_isKindOf(_ obj: UnsafeRawPointer?, _ name: String) -> Bool {
    return name.withCString { n in dw_objc_isKindOf_c(obj, n) != 0 }
}

/// Extract a C string from an ObjC argument that may be an NSString, an
/// NSConstantString literal (@"..."), or a raw C-string pointer.  ObjC callers
/// pass NSString* for APIs whose SDK signature is (NSString *), while our
/// Swift-side shims often pass UnsafePointer<CChar>.
func dwCStringFromAnyObject(_ obj: AnyObject?) -> UnsafePointer<CChar>? {
    guard let obj else { return nil }
    let raw = UnsafeRawPointer(Unmanaged.passUnretained(obj).toOpaque())
    if dw_objc_isKindOf(raw, "NSConstantString") {
        let p = raw.assumingMemoryBound(to: UInt8.self).advanced(by: 16)
        return p.withMemoryRebound(to: UnsafePointer<CChar>?.self, capacity: 1) { $0.pointee }
    }
    if dw_objc_isKindOf(raw, "NSString") {
        if let ns = obj as? NSString { return ns.utf8String }
        return nil
    }
    return UnsafePointer<CChar>(bitPattern: UInt(bitPattern: raw))
}

/// `NSString` — Swift `@objc` reference-type string backed by Rust CFString.
@_silgen_name("strlen") private func _dwStrlen(_ p: UnsafePointer<CChar>) -> Int
@_silgen_name("strcmp") private func _dwStrcmp(_ a: UnsafePointer<CChar>, _ b: UnsafePointer<CChar>) -> Int32
@objc(NSString)
public class NSString: NSObject {
    var cf: UnsafeRawPointer?

    @objc public override init() {
        super.init()
        cf = CFStringCreateWithCString(nil, "", 0x08000100)
    }
    public required convenience init(extendedGraphemeClusterLiteral value: String) {
        self.init()
        self.setCF(CFStringCreateWithCString(nil, value, 0x08000100))
    }
    public required convenience init(unicodeScalarLiteral value: String) {
        self.init()
        self.setCF(CFStringCreateWithCString(nil, value, 0x08000100))
    }

    @objc(initWithUTF8String:) public init(utf8String: UnsafePointer<CChar>?) {
        super.init()
        cf = CFStringCreateWithCString(nil, utf8String, 0x08000100)
    }

    /// Constant string literals (`@"..."`, NSConstantString) have a different
    /// layout: { isa, flags, char* data, uint32 length }.
    var isConstantString: Bool {
        let raw = UnsafeRawPointer(Unmanaged.passUnretained(self).toOpaque())
        return dw_objc_isKindOf(raw, "NSConstantString")
    }
    @objc public var length: Int {
        if isConstantString { return utf8String.map { Int(_dwStrlen($0)) } ?? 0 }
        return CFStringGetLength(cf)
    }
    @objc(UTF8String) public var utf8String: UnsafePointer<CChar>? {
        if isConstantString {
            let p = UnsafeRawPointer(Unmanaged.passUnretained(self).toOpaque()).assumingMemoryBound(to: UInt8.self)
            return p.advanced(by: 16).withMemoryRebound(to: UnsafePointer<CChar>?.self, capacity: 1) { $0.pointee }
        }
        // Guard: `cf` is an UnsafeRawPointer? that may hold a non-CF value if
        // the object was constructed through an unusual ObjC/bridge path;
        // CFStringGetCStringPtr returns NULL for those (we never force-unwrap).
        return CFStringGetCStringPtr(cf, 0x08000100)
    }
    @objc public func isEqual(_ other: UnsafeRawPointer?) -> Int32 {
        if isConstantString {
            guard let other else { return 0 }
            let o = Unmanaged<NSObject>.fromOpaque(other).takeUnretainedValue()
            if let s = o as? NSString, let a = utf8String, let b = s.utf8String {
                return _dwStrcmp(a, b) == 0 ? 1 : 0
            }
            return 0
        }
        return CFEqual(cf, other) ? 1 : 0
    }
    @objc public func copy() -> NSString {
        let o = NSString()
        if let c = cf { o.setCF(CFStringCreateCopy(nil, c)) }
        return o
    }

    /// `NSString(contentsOfFile:)` — nil when the file cannot be read.
    @objc(initWithContentsOfFile:) public convenience init?(contentsOfFileObj obj: AnyObject?) {
        self.init(contentsOfFile: dwCStringFromAnyObject(obj))
    }
    public convenience init?(contentsOfFile path: UnsafePointer<CChar>?) {
        var len = 0
        guard let p = dw_fs_read_file(path, &len) else { return nil }
        let buf = p.assumingMemoryBound(to: CChar.self)
        let tmp = dw_malloc(len + 1)!.assumingMemoryBound(to: CChar.self)
        _ = dw_memcpy(UnsafeMutableRawPointer(tmp), UnsafeRawPointer(buf), len)
        tmp[len] = 0
        self.init(utf8String: tmp)
        dw_free_raw(UnsafeMutableRawPointer(tmp))
        dw_fs_free(p)
    }
    @objc(stringWithContentsOfFile:)
    public class func stringWithContentsOfFile(_ obj: AnyObject?) -> NSString? {
        return NSString(contentsOfFile: dwCStringFromAnyObject(obj))
    }
    @objc(stringWithContentsOfFile:encoding:error:)
    public class func stringWithContentsOfFileEncoding(_ obj: AnyObject?, encoding: UInt, error: UnsafeMutableRawPointer?) -> NSString? {
        return NSString(contentsOfFile: dwCStringFromAnyObject(obj))
    }

    @objc public func writeToFile(_ path: UnsafePointer<CChar>?) -> Int32 {
        guard let s = utf8String else { return 0 }
        return dw_fs_write_file(path, s, dw_strlen_c(s)) == 0 ? 1 : 0
    }
    @objc(stringWithFormat:) public class func stringWithFormatC(_ fmt: UnsafePointer<CChar>?) -> NSString {
        return NSString(utf8String: fmt)
    }
    // Used by +[NSString localizedStringWithFormat:] / NSBundle localized
    // format lookups.  Our runtime does not implement full printf varargs
    // here; return the format string as-is when no arguments are supplied.
    @objc(initWithFormat:arguments:) public convenience init(format: NSString?, arguments: UnsafeMutableRawPointer?) {
        self.init(utf8String: format?.utf8String)
    }
    @objc(initWithFormat:) public convenience init(format: NSString?) {
        self.init(utf8String: format?.utf8String)
    }
    @objc(stringWithFormat:arguments:) public class func stringWithFormatArgs(_ fmt: NSString?, arguments: UnsafeMutableRawPointer?) -> NSString {
        return NSString(utf8String: fmt?.utf8String)
    }
    @objc(stringWithCString:encoding:) public class func stringWithCStringC(_ s: UnsafePointer<CChar>?, _ enc: UInt) -> NSString? {
        return NSString(utf8String: s)
    }
    @objc public class func stringWithUTF8String(_ p: UnsafePointer<CChar>?) -> NSString {
        return NSString(utf8String: p)
    }
    func setCF(_ p: UnsafeRawPointer?) {
        if let old = cf { CFRelease(old) }
        cf = p
    }
    func cfValue() -> UnsafeRawPointer? {
        if isConstantString { return CFStringCreateWithCString(nil, utf8String, 0x08000100) }
        return cf
    }
    deinit { if let c = cf { CFRelease(c) } }
}

/// `NSNumber` — reference-type number backed by Rust CFNumber.
@objc(NSNumber)
public class NSNumber: NSObject {
    var cf: UnsafeRawPointer?

    @objc(numberWithBool:) public class func numberWithBoolC(_ v: Bool) -> NSNumber { return NSNumber(int64: v ? 1 : 0) }
    @objc(numberWithInt:) public class func numberWithIntC(_ v: Int32) -> NSNumber { return NSNumber(int64: Int64(v)) }
    @objc(numberWithInteger:) public class func numberWithIntegerC(_ v: Int) -> NSNumber { return NSNumber(int64: Int64(v)) }
    @objc(numberWithLong:) public class func numberWithLongC(_ v: Int) -> NSNumber { return NSNumber(int64: Int64(v)) }
    @objc(numberWithLongLong:) public class func numberWithLongLongC(_ v: Int64) -> NSNumber { return NSNumber(int64: v) }
    @objc(numberWithFloat:) public class func numberWithFloatC(_ v: Float) -> NSNumber { return NSNumber(double: Double(v)) }
    @objc(numberWithDouble:) public class func numberWithDoubleC(_ v: Double) -> NSNumber { return NSNumber(double: v) }
    @objc(numberWithUnsignedInt:) public class func numberWithUnsignedIntC(_ v: UInt32) -> NSNumber { return NSNumber(int64: Int64(v)) }
    @objc(numberWithUnsignedInteger:) public class func numberWithUnsignedIntegerC(_ v: UInt) -> NSNumber { return NSNumber(int64: Int64(v)) }
    @objc public init(int64 value: Int64) {
        super.init()
        var v = value
        cf = CFNumberCreate(nil, 4, &v)
    }
    public func description(withLocale locale: Any?) -> String { return stringValue }

    @objc public init(double value: Double) {
        super.init()
        var v = value
        cf = CFNumberCreate(nil, 6, &v)
    }

    @objc public var intValue: Int {
        if CFGetTypeID(cf) == CF_TYPE_BOOLEAN { return CFBooleanGetValue(cf) != 0 ? 1 : 0 }
        var v: Int64 = 0
        _ = CFNumberGetValue(cf, 4, &v)
        return Int(v)
    }

    @objc public var doubleValue: Double {
        var v: Double = 0
        _ = CFNumberGetValue(cf, 6, &v)
        return v
    }

    @objc public var longLongValue: Int64 {
        if CFGetTypeID(cf) == CF_TYPE_BOOLEAN { return CFBooleanGetValue(cf) != 0 ? 1 : 0 }
        var v: Int64 = 0
        _ = CFNumberGetValue(cf, 4, &v)
        return v
    }
    @objc public var unsignedLongLongValue: UInt64 { return UInt64(bitPattern: longLongValue) }
    @objc public var integerValue: Int { return intValue }
    @objc public var boolValue: Bool { return intValue != 0 }
    @objc public var floatValue: Float { return Float(doubleValue) }
    @objc public var stringValue: String {
        if isFloat() != 0 {
            let v = doubleValue
            if v == v.rounded() && abs(v) < 1e15 { return String(Int64(v)) }
            return String(v)
        }
        return String(intValue)
    }
    @objc public var decimalValue: Decimal { return Decimal(intValue) }

    @objc public func isFloat() -> Int32 { CFNumberIsFloatType(cf) ? 1 : 0 }
    @objc public init(bool value: Int32) {
        super.init()
        var v = Int64(value != 0 ? 1 : 0)
        cf = CFNumberCreate(nil, 4, &v)
    }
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
    public subscript(idx: Int) -> Any {
        get { return objectAt(idx) as Any }
        set { }
    }
    @objc public init?(coder: NSCoder) { super.init(); return nil }
    public convenience init(objects: UnsafePointer<AnyObject>, count cnt: Int) { self.init() }
    public convenience init?(contentsOfURL url: URL) { self.init() }

    @objc public override init() {
        super.init()
        cf = CFArrayCreateMutable(nil, 0, nil)
    }

    @objc(array) public class func arrayC() -> NSArray { return NSArray() }
    @objc(arrayWithCapacity:) public class func arrayWithCapacityC(_ n: Int) -> NSArray { return NSArray() }
    @objc(arrayWithArray:) public class func arrayWithArrayC(_ a: NSArray) -> NSArray {
        let out = NSArray()
        for i in 0..<a.count() { if let o = a.objectAt(i) { out.addObject(o) } }
        return out
    }
    @objc(arrayWithObject:) public class func arrayWithObjectC(_ o: NSObject) -> NSArray { let a = NSArray(); a.addObject(o); return a }
    @objc(arrayWithObjects:count:) public class func arrayWithObjectsC(_ objs: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ count: Int) -> NSArray {
        let a = NSArray()
        if let objs {
            for i in 0..<count {
                if let p = objs[i] {
                    let o = Unmanaged<NSObject>.fromOpaque(p).takeUnretainedValue()
                    a.addObject(o)
                }
            }
        }
        return a
    }
    @objc public func count() -> Int { CFArrayGetCount(cf) + extras.count }
    @objc public func addString(_ s: NSString) {
        registerCFWrapper(s.cfValue(), s)
        CFArrayAppendValue(cf, s.cfValue())
    }
    @objc public func addNumber(_ n: NSNumber) {
        registerCFWrapper(n.cfValue(), n)
        CFArrayAppendValue(cf, n.cfValue())
    }
    var extras: [NSObject] = []
    @objc public func addObject(_ obj: NSObject) {
        let raw = Unmanaged.passUnretained(obj).toOpaque()
        if dw_objc_isKindOf(UnsafeRawPointer(raw), "NSString") {
            let v = obj as! NSString; registerCFWrapper(v.cfValue(), v); CFArrayAppendValue(cf, v.cfValue())
        }
        else if dw_objc_isKindOf(UnsafeRawPointer(raw), "NSNumber") {
            let v = obj as! NSNumber; registerCFWrapper(v.cfValue(), v); CFArrayAppendValue(cf, v.cfValue())
        }
        else if dw_objc_isKindOf(UnsafeRawPointer(raw), "NSArray") {
            let v = obj as! NSArray; registerCFWrapper(v.cfValue(), v); CFArrayAppendValue(cf, v.cfValue())
        }
        else if dw_objc_isKindOf(UnsafeRawPointer(raw), "NSDictionary") {
            let v = obj as! NSDictionary; registerCFWrapper(v.cfValue(), v); CFArrayAppendValue(cf, v.cfValue())
        }
        else if dw_objc_isKindOf(UnsafeRawPointer(raw), "NSData") {
            let v = obj as! NSData; registerCFWrapper(v.cfValue(), v); CFArrayAppendValue(cf, v.cfValue())
        }
        else { extras.append(obj) }
    }
    @objc public func objectAtIndexedSubscript(_ i: Int) -> NSObject? { return objectAt(i) }
    @objc public func objectAt(_ i: Int) -> NSObject? {
        let cfCount = CFArrayGetCount(cf)
        if i >= cfCount {
            let j = i - cfCount
            return j >= 0 && j < extras.count ? extras[j] : nil
        }
        guard let p = CFArrayGetValueAtIndex(cf, i) else { return nil }
        return wrapCF(p)
    }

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
    func setCF(_ p: UnsafeRawPointer?) {
        if let old = cf { CFRelease(old) }
        cf = p
    }
    deinit { if let c = cf { CFRelease(c) } }
}

/// `NSDictionary` — reference-type dictionary backed by Rust CFDictionary.
@objc(NSDictionary)
public class NSDictionary: NSObject {
    var cf: UnsafeRawPointer?
    @objc public init?(coder: NSCoder) { super.init(); return nil }
    public convenience init?(contentsOfURL url: URL) { self.init() }
    /// Non-CF NSObjects (NSError, NSPredicate, ...) stored by key string.
    var extras: [String: NSObject] = [:]

    @objc public override init() {
        super.init()
        cf = CFDictionaryCreateMutable(nil, 0, nil, nil)
    }

    @objc public func count() -> Int { CFDictionaryGetCount(cf) + extras.count }
    @objc(dictionaryWithObjects:forKeys:count:) public class func dictionaryWithObjectsForKeysCount(_ objects: UnsafeMutablePointer<UnsafeRawPointer?>?, _ keys: UnsafeMutablePointer<UnsafeRawPointer?>?, _ count: Int) -> NSDictionary {
        let d = NSDictionary()
        if let objects, let keys {
            for i in 0..<count {
                guard let ko = keys[i], let vo = objects[i] else { continue }
                // These are raw `id` slots.  Inspect the isa word directly and
                // avoid Swift object casts/retains on non-object entries.
                if !dw_objc_isKindOf(ko, "NSString") { continue }
                let ks = unsafeBitCast(ko, to: NSString.self)
                if dw_objc_isKindOf(vo, "NSString") {
                    d.setString(ks, unsafeBitCast(vo, to: NSString.self))
                } else if dw_objc_isKindOf(vo, "NSNumber") {
                    d.setNumber(ks, unsafeBitCast(vo, to: NSNumber.self))
                } else if dw_objc_isKindOf(vo, "NSArray") {
                    d.setObject(unsafeBitCast(vo, to: NSObject.self), forKey: ks)
                } else if dw_objc_isKindOf(vo, "NSDictionary") {
                    d.setObject(unsafeBitCast(vo, to: NSObject.self), forKey: ks)
                } else if dw_objc_isKindOf(vo, "NSData") {
                    d.setObject(unsafeBitCast(vo, to: NSObject.self), forKey: ks)
                } else if dw_objc_isKindOf(vo, "NSObject") {
                    d.setObject(unsafeBitCast(vo, to: NSObject.self), forKey: ks)
                }
            }
        }
        return d
    }
    @objc(dictionaryWithObject:forKey:) public class func dictionaryWithObjectForKey(_ obj: NSObject, _ key: NSString) -> NSDictionary {
        let d = NSDictionary(); d.setObject(obj, forKey: key); return d
    }
    @objc(dictionaryWithDictionary:) public class func dictionaryWithDictionary(_ other: NSDictionary) -> NSDictionary {
        let d = NSDictionary()
        for k in other.allKeys { if let ks = k as? NSString, let v = other.objectForKey(ks) { d.setObject(v, forKey: ks) } }
        return d
    }
    @objc public func setString(_ key: NSString, _ value: NSString) {
        registerCFWrapper(value.cfValue(), value)
        CFDictionarySetValue(cf, key.cfValue(), value.cfValue())
    }
    @objc public func setNumber(_ key: NSString, _ value: NSNumber) {
        registerCFWrapper(value.cfValue(), value)
        CFDictionarySetValue(cf, key.cfValue(), value.cfValue())
    }
    @objc public func setObject(_ obj: NSObject, forKey key: NSString) {
        let raw = UnsafeRawPointer(Unmanaged.passUnretained(obj).toOpaque())
        if dw_objc_isKindOf(raw, "NSString") {
            let v = obj as! NSString; registerCFWrapper(v.cfValue(), v); CFDictionarySetValue(cf, key.cfValue(), v.cfValue())
        }
        else if dw_objc_isKindOf(raw, "NSNumber") {
            let v = obj as! NSNumber; registerCFWrapper(v.cfValue(), v); CFDictionarySetValue(cf, key.cfValue(), v.cfValue())
        }
        else if dw_objc_isKindOf(raw, "NSArray") {
            let v = obj as! NSArray; registerCFWrapper(v.cfValue(), v); CFDictionarySetValue(cf, key.cfValue(), v.cfValue())
        }
        else if dw_objc_isKindOf(raw, "NSDictionary") {
            let v = obj as! NSDictionary; registerCFWrapper(v.cfValue(), v); CFDictionarySetValue(cf, key.cfValue(), v.cfValue())
        }
        else if dw_objc_isKindOf(raw, "NSData") {
            let v = obj as! NSData; registerCFWrapper(v.cfValue(), v); CFDictionarySetValue(cf, key.cfValue(), v.cfValue())
        }
        else if let k = key.utf8String { extras[String(cString: k)] = obj }
    }
    @objc public func objectForKeyedSubscript(_ key: NSString) -> NSObject? { return objectForKey(key) }
    @objc public func setObject(_ obj: NSObject?, forKeyedSubscript key: NSString) {
        if let obj { setObject(obj, forKey: key) }
    }
    @objc public func objectForKey(_ key: NSString) -> NSObject? {
        if let p = CFDictionaryGetValue(cf, key.cfValue()) { return wrapCF(p) }
        if let k = key.utf8String { return extras[String(cString: k)] }
        return nil
    }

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

    /// All keys (CF keys + extras keys) as an NSArray of NSString.
    @objc public var allKeys: [Any] {
        let a = allKeysArray()
        var out: [Any] = []
        for i in 0..<a.count() { if let o = a.objectAt(i) { out.append(o) } }
        return out
    }
    @objc public func allKeysArray() -> NSArray {
        let arr = NSArray()
        let n = CFDictionaryGetCount(cf)
        if n > 0 {
            var keys = [UnsafeRawPointer?](repeating: nil, count: n)
            var vals = [UnsafeRawPointer?](repeating: nil, count: n)
            CFDictionaryGetKeysAndValues(cf, &keys, &vals)
            for k in keys { if let k { arr.addObject(wrapCF(k)) } }
        }
        for (k, _) in extras { arr.addObject(NSString(utf8String: k)) }
        return arr
    }

    func cfValue() -> UnsafeRawPointer? { cf }
    func setCF(_ p: UnsafeRawPointer?) {
        if let old = cf { CFRelease(old) }
        cf = p
    }
    deinit { if let c = cf { CFRelease(c) } }
}

/// `NSData` — reference-type byte buffer backed by Rust CFData.
@objc(NSData)
public class NSData: NSObject {
    var cf: UnsafeRawPointer?
    @objc public init?(coder: NSCoder) { super.init(); return nil }

    @objc(initWithBytes:length:) public init(bytes: UnsafePointer<UInt8>?, count: Int) {
        super.init()
        cf = CFDataCreate(nil, bytes, count)
    }

    @objc public var length: Int { CFDataGetLength(cf) }
    @objc public func bytes() -> UnsafePointer<UInt8>? { CFDataGetBytePtr(cf) }

    /// `NSData(contentsOfFile:)` — nil when the file cannot be read.
    @objc(initWithContentsOfFile:) public convenience init?(contentsOfFileObj obj: AnyObject?) {
        self.init(contentsOfFile: dwCStringFromAnyObject(obj))
    }
    public convenience init?(contentsOfFile path: UnsafePointer<CChar>?) {
        var len = 0
        guard let p = dw_fs_read_file(path, &len) else { return nil }
        self.init(bytes: p.assumingMemoryBound(to: UInt8.self), count: len)
        dw_fs_free(p)
    }

    /// `data.writeToFile(path)` — 1 on success, 0 on failure.
    @objc public func writeToFile(_ path: UnsafePointer<CChar>?) -> Int32 {
        let n = length
        let r = dw_fs_write_file(path, bytes(), n)
        return r == 0 ? 1 : 0
    }
    @objc(dataWithContentsOfFile:)
    public class func dataWithContentsOfFile(_ obj: AnyObject?) -> NSData? {
        return NSData(contentsOfFile: dwCStringFromAnyObject(obj))
    }
    @objc(dataWithBase64EncodedString:options:)
    public class func dataWithBase64EncodedString(_ s: NSString, options: Int) -> NSData? {
        return NSData(base64EncodedString: s, options: options)
    }
    func cfValue() -> UnsafeRawPointer? { cf }
    func setCF(_ p: UnsafeRawPointer?) {
        if let old = cf { CFRelease(old) }
        cf = p
    }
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

    @objc public var path: String? { dupCString(CFURLCopyFileSystemPath(cf, 0)).map { String(cString: $0) } }
    @objc public var lastPathComponent: String? { dupCString(CFURLCopyLastPathComponent(cf)).map { String(cString: $0) } }
    @objc public var pathExtension: String? { dupCString(CFURLCopyPathExtension(cf)).map { String(cString: $0) } }
    @objc public var absoluteString: String? { dupCString(CFURLGetString(cf)).map { String(cString: $0) } }
    @objc public func pathCString() -> UnsafePointer<CChar>? { dupCString(CFURLCopyFileSystemPath(cf, 0)) }
    @objc public func lastPathComponentCString() -> UnsafePointer<CChar>? { dupCString(CFURLCopyLastPathComponent(cf)) }
    @objc public func pathExtensionCString() -> UnsafePointer<CChar>? { dupCString(CFURLCopyPathExtension(cf)) }
    @objc public func absoluteStringCString() -> UnsafePointer<CChar>? { dupCString(CFURLGetString(cf)) }

    @objc public func appendingPathComponent(_ comp: UnsafePointer<CChar>?) -> NSURL {
        return NSURL(appending: cf, comp: comp)
    }

    // ---- URL string / component helpers ----
    init(rawCF: UnsafeRawPointer?) {
        super.init()
        cf = rawCF
    }
    // ObjC callers pass an NSString* for fileURLWithPath: (the SDK signature is
    // + (NSURL *)fileURLWithPath:(NSString *)path); accept both NSString and
    // C-string pointers (the Swift shim used by our own code passes C strings).
    @objc(fileURLWithPath:)
    public class func fileURLWithPath(_ obj: AnyObject?) -> NSURL {
        return NSURL(filePath: filePathCString(obj))
    }
    @objc(fileURLWithPath:isDirectory:)
    public class func fileURLWithPath(_ obj: AnyObject?, isDirectory: Bool) -> NSURL {
        return NSURL(filePath: filePathCString(obj))
    }
    private class func filePathCString(_ obj: AnyObject?) -> UnsafePointer<CChar>? {
        guard let obj else { return nil }
        let raw = UnsafeRawPointer(Unmanaged.passUnretained(obj).toOpaque())
        // ObjC string literals (@"...") are NSConstantString: layout
        // { isa, ?, cstr*, length } — cstr lives at offset 16.
        if dw_objc_isKindOf(raw, "NSConstantString") {
            let p = raw.assumingMemoryBound(to: UInt8.self).advanced(by: 16)
            return p.withMemoryRebound(to: UnsafePointer<CChar>?.self, capacity: 1) { $0.pointee }
        }
        if dw_objc_isKindOf(raw, "NSString") {
            if let ns = obj as? NSString { return ns.utf8String }
            return nil
        }
        // Raw C-string pointer (Swift-side callers).  A C string is not an
        // object, so only use this path when the pointer is not an NSString.
        return UnsafePointer<CChar>(bitPattern: UInt(bitPattern: raw))
    }
    @objc(initWithFileURL:)
    public convenience init(fileURL: NSURL) {
        self.init(rawCF: fileURL.cf)
    }
    @objc(initWithString:)
    public convenience init?(stringC: UnsafePointer<CChar>?) {
        guard let stringC else { return nil }
        self.init(string: String(cString: stringC))
    }
    @objc public class func URLWithString(_ s: NSString?) -> NSURL? {
        guard let s, let p = s.utf8String else { return nil }
        return NSURL(string: String(cString: p))
    }
    @objc public class func URLWithStringRelative(_ s: NSString?, relativeTo base: NSURL?) -> NSURL? {
        guard let s, let p = s.utf8String else { return nil }
        return NSURL(string: String(cString: p), relativeTo: base)
    }
    @objc(urlWithString:)
    public class func urlWithString(_ s: UnsafePointer<CChar>?) -> NSURL? {
        guard let s else { return nil }
        let cfs = CFStringCreateWithCString(nil, s, 0x08000100)
        let u = CFURLCreateWithString(nil, cfs, nil)
        if let cfs { CFRelease(cfs) }
        guard let u else { return nil }
        return NSURL(rawCF: u)
    }
    public convenience init?(string: String) {
        let s = string.withCString { p in CFStringCreateWithCString(nil, p, 0x08000100) }
        let u = CFURLCreateWithString(nil, s, nil)
        if let s { CFRelease(s) }
        guard let u else { return nil }
        self.init(rawCF: u)
    }
    public convenience init?(string: String, relativeTo base: NSURL?) {
        let s = string.withCString { p in CFStringCreateWithCString(nil, p, 0x08000100) }
        let u = CFURLCreateWithString(nil, s, base?.cf)
        if let s { CFRelease(s) }
        guard let u else { return nil }
        self.init(rawCF: u)
    }
    @objc public class func URLWithString(_ s: UnsafePointer<CChar>?, relativeTo base: NSURL?) -> NSURL? {
        guard let s else { return nil }
        let cfs = CFStringCreateWithCString(nil, s, 0x08000100)
        let u = CFURLCreateWithString(nil, cfs, base?.cf)
        if let cfs { CFRelease(cfs) }
        guard let u else { return nil }
        return NSURL(rawCF: u)
    }
    public var absoluteURL: URL? { return URL(self) }
    @objc public func absoluteURLValue() -> NSURL { return self }
    @objc public func hostString() -> NSString? {
        let u = URL(self)
        if let h = u.host { return NSString(utf8String: h) }
        return nil
    }
    @objc public func portNumber() -> Int { return URL(self).port ?? -1 }
    @objc public func userString() -> NSString? {
        if let u = URL(self).user { return NSString(utf8String: u) }
        return nil
    }
    @objc public func passwordString() -> NSString? {
        if let p = URL(self).password { return NSString(utf8String: p) }
        return nil
    }
    public var baseURL: URL? { return nil }
    @objc public func standardizedURL() -> NSURL {
        return NSURL(rawCF: CFURLCopyStandardizedURL(cf))
    }
    public var standardized: URL? { return URL(standardizedURL()) }
    @objc public func schemeString() -> NSString? {
        guard let p = dupCString(CFURLCopyScheme(cf)) else { return nil }
        let r = NSString(utf8String: p)
        dw_free_raw(UnsafeMutableRawPointer(mutating: p))
        return r
    }
    @objc public func pathCF() -> NSString? {
        guard let p = dupCString(CFURLCopyPath(cf)) else { return nil }
        let r = NSString(utf8String: p)
        dw_free_raw(UnsafeMutableRawPointer(mutating: p))
        return r
    }
    public var query: String? {
        guard let p = dupCString(CFURLCopyQueryString(cf, nil)) else { return nil }
        let r = String(cString: p)
        dw_free_raw(UnsafeMutableRawPointer(mutating: p))
        return r
    }
    public var fragment: String? {
        guard let p = dupCString(CFURLCopyFragment(cf, nil)) else { return nil }
        let r = String(cString: p)
        dw_free_raw(UnsafeMutableRawPointer(mutating: p))
        return r
    }
    @objc public func URLByDeletingLastPathComponent() -> NSURL {
        return NSURL(rawCF: CFURLCreateCopyDeletingLastPathComponent(nil, cf))
    }
    @objc public func URLByAppendingPathExtension(_ ext: UnsafePointer<CChar>?) -> NSURL? {
        let s = CFStringCreateWithCString(nil, ext, 0x08000100)
        let u = CFURLCreateCopyAppendingPathExtension(nil, cf, s)
        if let s { CFRelease(s) }
        return u == nil ? nil : NSURL(rawCF: u)
    }
    @objc public func URLByDeletingPathExtension() -> NSURL {
        return NSURL(rawCF: CFURLCreateCopyDeletingPathExtension(nil, cf))
    }
    public var pathComponents: [String]? {
        let arr = pathComponentsArray()
        var out: [String] = []
        for i in 0..<arr.count() { if let s = arr.stringAt(i), let p = s.utf8String { out.append(String(cString: p)) } }
        return out
    }
    @objc public func pathComponentsArray() -> NSArray {
        let arr = NSArray()
        guard let p = CFURLCopyPathComponents(cf) else { return arr }
        let n = CFArrayGetCount(p)
        for i in 0..<n {
            if let v = CFArrayGetValueAtIndex(p, i) {
                let s = NSString()
                s.setCF(CFRetain(v))
                arr.addObject(s)
            }
        }
        CFRelease(p)
        return arr
    }
    @objc public func resolvingSymlinksInPathURL() -> NSURL {
        guard let p = dupCString(CFURLCopyResolvedFileSystemPath(cf)) else { return self }
        let r = NSString(utf8String: p)
        dw_free_raw(UnsafeMutableRawPointer(mutating: p))
        let s = CFStringCreateWithCString(nil, r.utf8String, 0x08000100)
        let u = CFURLCreateWithFileSystemPath(nil, s, 0, 0)
        if let s { CFRelease(s) }
        return u == nil ? self : NSURL(rawCF: u)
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
    return Unmanaged<NSString>.fromOpaque(p).takeUnretainedValue().utf8String
}

@_cdecl("dw_nsurl_new")
public func dw_nsurl_new(_ path: UnsafePointer<CChar>) -> UnsafeMutableRawPointer {
    return Unmanaged.passRetained(NSURL(filePath: path)).toOpaque()
}
// ---- file system / process / time symbols ----
@_silgen_name("dw_malloc")
func dw_malloc(_ n: Int) -> UnsafeMutableRawPointer?
@_silgen_name("dw_memcpy")
func dw_memcpy(_ d: UnsafeMutableRawPointer?, _ s: UnsafeRawPointer?, _ n: Int) -> UnsafeMutableRawPointer?
@_silgen_name("dw_strlen")
func dw_strlen_c(_ s: UnsafePointer<CChar>?) -> Int

@_silgen_name("dw_fs_read_file")
func dw_fs_read_file(_ path: UnsafePointer<CChar>?, _ outLen: UnsafeMutablePointer<Int>?) -> UnsafeMutableRawPointer?
@_silgen_name("dw_fs_write_file")
func dw_fs_write_file(_ path: UnsafePointer<CChar>?, _ data: UnsafeRawPointer?, _ len: Int) -> Int32
@_silgen_name("dw_fs_exists")
func dw_fs_exists(_ path: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_fs_is_dir")
func dw_fs_is_dir(_ path: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_fs_remove")
func dw_fs_remove(_ path: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_fs_symlink")
func dw_fs_symlink(_ target: UnsafePointer<CChar>?, _ link: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_fs_readlink")
func dw_fs_readlink(_ path: UnsafePointer<CChar>?, _ outLen: UnsafeMutablePointer<Int>?) -> UnsafeMutableRawPointer?
@_silgen_name("dw_fs_realpath")
func dw_fs_realpath(_ path: UnsafePointer<CChar>?, _ outLen: UnsafeMutablePointer<Int>?) -> UnsafeMutableRawPointer?
@_silgen_name("dw_fs_chdir")
func dw_fs_chdir(_ path: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_fs_chmod")
func dw_fs_chmod(_ path: UnsafePointer<CChar>?, _ mode: UInt32) -> Int32
@_silgen_name("dw_fs_symlink_stat")
func dw_fs_symlink_stat(_ path: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_fs_mkdir")
func dw_fs_mkdir(_ path: UnsafePointer<CChar>?, _ recursive: Int32) -> Int32
@_silgen_name("dw_fs_listdir")
func dw_fs_listdir(_ path: UnsafePointer<CChar>?, _ outLen: UnsafeMutablePointer<Int>?) -> UnsafeMutableRawPointer?
@_silgen_name("dw_fs_size")
func dw_fs_size(_ path: UnsafePointer<CChar>?) -> Int64
@_silgen_name("dw_fs_free")
func dw_fs_free(_ p: UnsafeMutableRawPointer?)
@_silgen_name("dw_argc")
func dw_argc() -> Int32
@_silgen_name("dw_argv")
func dw_argv(_ i: Int32) -> UnsafePointer<CChar>?
@_silgen_name("dw_time_interval_since_1970")
func dw_time_interval_since_1970() -> Double
@_silgen_name("dw_getcwd")
func dw_getcwd(_ buf: UnsafeMutablePointer<CChar>?, _ len: Int) -> Int32
@_silgen_name("dw_fs_free")
func dw_free_raw(_ p: UnsafeMutableRawPointer?)
@_silgen_name("dw_fs_copy")
func dw_fs_copy(_ src: UnsafePointer<CChar>?, _ dst: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_fs_move")
func dw_fs_move(_ src: UnsafePointer<CChar>?, _ dst: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_fs_mtime")
func dw_fs_mtime(_ path: UnsafePointer<CChar>?) -> Double
@_silgen_name("dw_fs_mode")
func dw_fs_mode(_ path: UnsafePointer<CChar>?) -> UInt32
@_silgen_name("dw_time_components")
func dw_time_components(_ secs: Double, _ out: UnsafeMutablePointer<Int32>?)
@_silgen_name("dw_epoch_from_civil")
func dw_epoch_from_civil(_ y: Int32, _ mo: Int32, _ d: Int32, _ h: Int32, _ mi: Int32, _ s: Int32) -> Double

// ---- NSFileManager ----

@objc(NSFileManager)
public class NSFileManager: NSObject {
    private static var _shared: NSFileManager?
    @objc public class func defaultManager() -> NSFileManager {
        if let s = _shared { return s }
        let s = NSFileManager()!
        _shared = s
        return s
    }

    @objc public func fileExists(atPath path: UnsafePointer<CChar>?) -> Int32 { dw_fs_exists(path) }
    @objc(displayNameAtPath:) public func displayNameAtPath(_ path: NSString?) -> NSString {
        guard let s = path?.utf8String else { return NSString(utf8String: "") }
        let str = String(cString: s)
        let base = str.split(separator: "/").last.map(String.init) ?? str
        return NSString(utf8String: base)
    }
    @objc public func isReadableFile(atPath path: UnsafePointer<CChar>?) -> Bool { return dw_fs_exists(path) != 0 }
    @objc public func isWritableFile(atPath path: UnsafePointer<CChar>?) -> Bool { return dw_fs_exists(path) != 0 }
    @objc public func isExecutableFile(atPath path: UnsafePointer<CChar>?) -> Bool { return dw_fs_exists(path) != 0 }
    @objc public func isDirectory(atPath path: UnsafePointer<CChar>?) -> Int32 { dw_fs_is_dir(path) }

    @objc public func createDirectory(atPath path: UnsafePointer<CChar>?, withIntermediateDirectories flag: Int32) -> Int32 {
        return dw_fs_mkdir(path, flag) == 0 ? 1 : 0
    }

    @objc public func removeItem(atPath path: UnsafePointer<CChar>?) -> Int32 {
        return dw_fs_remove(path) == 0 ? 1 : 0
    }

    @objc public func copyItem(atPath src: UnsafePointer<CChar>?, toPath dst: UnsafePointer<CChar>?) -> Int32 {
        return dw_fs_copy(src, dst) == 0 ? 1 : 0
    }
    @objc public func moveItem(atPath src: UnsafePointer<CChar>?, toPath dst: UnsafePointer<CChar>?) -> Int32 {
        return dw_fs_move(src, dst) == 0 ? 1 : 0
    }
    @objc public func fileSize(atPath path: UnsafePointer<CChar>?) -> Int64 { return dw_fs_size(path) }
    @objc public func modificationDate(atPath path: UnsafePointer<CChar>?) -> NSDate? {
        let t = dw_fs_mtime(path)
        if t < 0 { return nil }
        return NSDate(timeIntervalSince1970: t)
    }
    @objc public func fileAttributes(atPath path: UnsafePointer<CChar>?) -> NSDictionary? {
        guard dw_fs_exists(path) != 0 else { return nil }
        let d = NSDictionary()
        let kSize = NSString(utf8String: "NSFileSize")
        let kType = NSString(utf8String: "NSFileType")
        let kMod = NSString(utf8String: "NSFileModificationDate")
        d.setNumber(kSize, NSNumber(int64: dw_fs_size(path)))
        d.setString(kType, NSString(utf8String: dw_fs_is_dir(path) != 0 ? "NSFileTypeDirectory" : "NSFileTypeRegular"))
        let t = dw_fs_mtime(path)
        if t >= 0 {
            let str = NSDate(timeIntervalSince1970: t)
            _ = str
            d.setNumber(kMod, NSNumber(double: t))
        }
        return d
    }
    // ---- URL-based and options forms ----
    @objc public func fileExists(atPath path: UnsafePointer<CChar>?, isDirectory isDir: UnsafeMutablePointer<Int32>?) -> Int32 {
        let e = dw_fs_exists(path)
        if let isDir { isDir.pointee = dw_fs_is_dir(path) }
        return e
    }
    public func createDirectory(at url: URL, withIntermediateDirectories flag: Int32, attributes attrs: NSDictionary?) -> Int32 {
        return createDirectory(atPath: UnsafePointer(dw_strdup(url.path)!), withIntermediateDirectories: flag)
    }
    public func removeItem(at url: URL) -> Int32 {
        return removeItem(atPath: UnsafePointer(dw_strdup(url.path)!))
    }
    public func copyItem(at src: URL, to dst: URL) -> Int32 {
        return copyItem(atPath: UnsafePointer(dw_strdup(src.path)!), toPath: UnsafePointer(dw_strdup(dst.path)!))
    }
    public func moveItem(at src: URL, to dst: URL) -> Int32 {
        return moveItem(atPath: UnsafePointer(dw_strdup(src.path)!), toPath: UnsafePointer(dw_strdup(dst.path)!))
    }
    public func contentsOfDirectory(at url: URL, includingPropertiesForKeys keys: NSArray?, options: Int) -> NSArray? {
        let names = contentsOfDirectory(atPath: UnsafePointer(dw_strdup(url.path)!))
        guard let names else { return nil }
        let urls = NSArray()
        let n = names.count()
        for i in 0..<n {
            if let name = names.stringAt(i)?.utf8String {
                let full = url.path + "/" + String(cString: name)
                urls.addString(NSString(utf8String: full))
            }
        }
        return urls
    }
    @objc public func attributesOfItem(atPath path: UnsafePointer<CChar>?) -> NSDictionary? {
        guard dw_fs_exists(path) != 0 else { return nil }
        let d = NSDictionary()
        d.setNumber(NSString(utf8String: "NSFileSize"), NSNumber(int64: dw_fs_size(path)))
        d.setString(NSString(utf8String: "NSFileType"), NSString(utf8String: dw_fs_is_dir(path) != 0 ? "NSFileTypeDirectory" : "NSFileTypeRegular"))
        let t = dw_fs_mtime(path)
        if t >= 0 { d.setNumber(NSString(utf8String: "NSFileModificationDate"), NSNumber(double: t)) }
        let m = dw_fs_mode(path)
        d.setNumber(NSString(utf8String: "NSFilePosixPermissions"), NSNumber(int64: Int64(m & 0o7777)))
        return d
    }
    @objc public func contentsEqual(atPath p1: UnsafePointer<CChar>?, andPath p2: UnsafePointer<CChar>?) -> Int32 {
        guard let a = NSData(contentsOfFile: p1), let b = NSData(contentsOfFile: p2) else { return 0 }
        if a.length != b.length { return 0 }
        let pa = a.bytes()!, pb = b.bytes()!
        for i in 0..<a.length { if pa[i] != pb[i] { return 0 } }
        return 1
    }
    // ---- error-out variants (NSError** semantics; NSCocoaErrorDomain codes) ----

    private func setError(_ out: UnsafeMutablePointer<UnsafeRawPointer?>?, _ code: Int64, _ desc: String) {
        guard let out else { return }
        let ui = NSDictionary()
        ui.setString(NSString(utf8String: "NSLocalizedDescription"), NSString(utf8String: desc))
        let e = NSError(domain: "NSCocoaErrorDomain", code: code, userInfo: ui)
        out.pointee = UnsafeRawPointer(Unmanaged.passRetained(e).toOpaque())
    }

    @objc(removeItemAtPath:error:)
    public func removeItem(atPath path: UnsafePointer<CChar>?, error: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
        if dw_fs_remove(path) == 0 { return 1 }
        if dw_fs_exists(path) == 0 {
            setError(error, 4, "The file \"\(path.map { String(cString: $0) } ?? "")\" doesn\'t exist.") // NSFileNoSuchFileError
        } else {
            setError(error, 513, "You don\'t have permission to save the file.") // NSFileWriteNoPermissionError
        }
        return 0
    }

    @objc(createDirectoryAtPath:withIntermediateDirectories:attributes:error:)
    public func createDirectory(atPath path: UnsafePointer<CChar>?, withIntermediateDirectories flag: Int32,
                                attributes attrs: NSDictionary?, error: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
        if dw_fs_mkdir(path, flag) == 0 { return 1 }
        if dw_fs_exists(path) != 0 {
            setError(error, 516, "The file already exists.") // NSFileWriteFileExistsError
        } else {
            setError(error, 513, "You don\'t have permission to create the directory.")
        }
        return 0
    }

    @objc(copyItemAtPath:toPath:error:)
    public func copyItem(atPath src: UnsafePointer<CChar>?, toPath dst: UnsafePointer<CChar>?,
                         error: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
        if dw_fs_exists(src) == 0 {
            setError(error, 4, "The file doesn\'t exist.")
            return 0
        }
        if dw_fs_copy(src, dst) == 0 { return 1 }
        setError(error, 513, "The file couldn\'t be copied.")
        return 0
    }

    @objc(moveItemAtPath:toPath:error:)
    public func moveItem(atPath src: UnsafePointer<CChar>?, toPath dst: UnsafePointer<CChar>?,
                         error: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
        if dw_fs_exists(src) == 0 {
            setError(error, 4, "The file doesn\'t exist.")
            return 0
        }
        if dw_fs_move(src, dst) == 0 { return 1 }
        setError(error, 513, "The file couldn\'t be moved.")
        return 0
    }

    @objc(contentsOfDirectoryAtPath:error:)
    public func contentsOfDirectory(atPath path: UnsafePointer<CChar>?,
                                    error: UnsafeMutablePointer<UnsafeRawPointer?>?) -> NSArray? {
        if dw_fs_exists(path) == 0 {
            setError(error, 4, "The file doesn\'t exist.")
            return nil
        }
        if dw_fs_is_dir(path) == 0 {
            setError(error, 256, "The file couldn\'t be opened because it isn\'t in the correct format.") // NSFileReadUnknownError
            return nil
        }
        return contentsOfDirectory(atPath: path)
    }

    // Swift URL variant: removeItemAtURL:error:
    public func removeItem(at url: URL, error: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
        return removeItem(atPath: UnsafePointer(dw_strdup(url.path)!), error: error)
    }
    // Swift URL variant: createDirectoryAtURL:withIntermediateDirectories:attributes:error:
    public func createDirectory(at url: URL, withIntermediateDirectories flag: Int32, attributes attrs: NSDictionary?,
                                error: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
        return createDirectory(atPath: UnsafePointer(dw_strdup(url.path)!), withIntermediateDirectories: flag, attributes: attrs, error: error)
    }
    // Swift URL variant: copyItemAtURL:toURL:error:
    public func copyItem(at src: URL, to dst: URL, error: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
        return copyItem(atPath: UnsafePointer(dw_strdup(src.path)!), toPath: UnsafePointer(dw_strdup(dst.path)!), error: error)
    }
    // Swift URL variant: moveItemAtURL:toURL:error:
    public func moveItem(at src: URL, to dst: URL, error: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
        return moveItem(atPath: UnsafePointer(dw_strdup(src.path)!), toPath: UnsafePointer(dw_strdup(dst.path)!), error: error)
    }
    // Swift URL variant: contentsOfDirectoryAtURL:includingPropertiesForKeys:options:error:
    public func contentsOfDirectory(at url: URL, includingPropertiesForKeys keys: NSArray?, options: Int,
                                    error: UnsafeMutablePointer<UnsafeRawPointer?>?) -> NSArray? {
        let names = contentsOfDirectory(atPath: UnsafePointer(dw_strdup(url.path)!), error: error)
        guard let names else { return nil }
        let urls = NSArray()
        for i in 0..<names.count() {
            if let n = names.stringAt(i)?.utf8String {
                urls.addString(NSString(utf8String: url.path + "/" + String(cString: n)))
            }
        }
        return urls
    }
    @objc public func currentDirectoryPath() -> UnsafePointer<CChar>? {
        var buf = [CChar](repeating: 0, count: 4096)
        if dw_getcwd(&buf, buf.count) < 0 { return nil }
        return UnsafePointer(dw_strdup(buf))
    }

    /// `contentsOfDirectory(atPath:)` — NSArray of NSString names, or nil on error.
    @objc public func contentsOfDirectory(atPath path: UnsafePointer<CChar>?) -> NSArray? {
        var len = 0
        guard let p = dw_fs_listdir(path, &len) else { return nil }
        let arr = NSArray()
        let bytes = p.assumingMemoryBound(to: UInt8.self)
        var start = 0
        for i in 0..<len {
            if bytes[i] == 10 { // '\n'
                let n = i - start
                let tmp = dw_malloc(n + 1)!.assumingMemoryBound(to: CChar.self)
                _ = dw_memcpy(UnsafeMutableRawPointer(tmp), UnsafeRawPointer(bytes + start), n)
                tmp[n] = 0
                arr.addString(NSString(utf8String: tmp))
                dw_free_raw(UnsafeMutableRawPointer(tmp))
                start = i + 1
            }
        }
        dw_fs_free(p)
        return arr
    }
}

// ---- NSDate ----

@objc(NSDate)
public class NSDate: NSObject {
    var t: Double = 0

    @objc public override init() {
        super.init()
        t = dw_time_interval_since_1970()
    }

    @objc public init(timeIntervalSince1970 v: Double) {
        super.init()
        t = v
    }

    @objc public class func date() -> NSDate { return NSDate() }

    @objc public var timeIntervalSince1970: Double { return t }

    @objc public func compare(_ other: NSDate) -> Int32 {
        if t < other.t { return -1 }
        if t > other.t { return 1 }
        return 0
    }
    @objc public class func dateWithTimeIntervalSince1970(_ t: Double) -> NSDate {
        return NSDate(timeIntervalSince1970: t)
    }
    @objc(distantPast) public class func distantPastDate() -> NSDate { return NSDate(timeIntervalSince1970: -63114076800.0) }
    @objc(distantFuture) public class func distantFutureDate() -> NSDate { return NSDate(timeIntervalSince1970: 63114076800.0) }
}

// ---- NSProcessInfo ----

@objc(NSProcessInfo)
public class NSProcessInfo: NSObject {
    private static let shared: NSProcessInfo? = NSProcessInfo()

    @objc public class func processInfo() -> NSProcessInfo { return shared! }

    @objc public func processName() -> NSString {
        let a0 = dw_argv(0)
        if let a0 { return NSString(utf8String: a0) }
        return NSString(utf8String: "darwulator")
    }

    @objc public func argumentCount() -> Int { return Int(dw_argc()) }

    @objc public func arguments() -> NSArray {
        let arr = NSArray()
        let n = dw_argc()
        var i: Int32 = 0
        while i < n {
            if let a = dw_argv(i) { arr.addString(NSString(utf8String: a)) }
            i += 1
        }
        return arr
    }
}

// ---- JSON / plist helpers (C entry points) ----

@_silgen_name("CFPropertyListCreateWithData")
func CFPropertyListCreateWithData(_ alloc: UnsafeRawPointer?, _ data: UnsafeRawPointer?, _ options: UInt64, _ format: UnsafeMutablePointer<UInt64>?, _ error: UnsafeMutableRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFPropertyListCreateData")
func CFPropertyListCreateData(_ alloc: UnsafeRawPointer?, _ plist: UnsafeRawPointer?, _ format: UInt64, _ options: UInt64, _ error: UnsafeMutableRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFArrayRemoveAllValues")
func CFArrayRemoveAllValues(_ a: UnsafeRawPointer?)
@_silgen_name("CFDictionaryRemoveValue")
func CFDictionaryRemoveValue(_ d: UnsafeRawPointer?, _ k: UnsafeRawPointer?)
@_silgen_name("CFStringAppend")
func CFStringAppend(_ s: UnsafeRawPointer?, _ other: UnsafeRawPointer?)
@_silgen_name("CFStringCreateMutable")
func CFStringCreateMutable(_ alloc: UnsafeRawPointer?, _ cap: Int) -> UnsafeRawPointer?
@_silgen_name("CFStringAppendCString")
func CFStringAppendCString(_ s: UnsafeRawPointer?, _ c: UnsafePointer<CChar>?, _ enc: UInt32)
@_silgen_name("CFStringGetIntValue")
func CFStringGetIntValue(_ s: UnsafeRawPointer?) -> Int32
@_silgen_name("CFStringGetDoubleValue")
func CFStringGetDoubleValue(_ s: UnsafeRawPointer?) -> Double

extension NSData {
    @objc public static func dataWithBytes(_ bytes: UnsafePointer<UInt8>?, length: Int) -> NSData {
        return NSData(bytes: bytes, count: length)
    }
}

extension NSString {
    @objc public var lowercased: String { return String(cString: utf8String!).lowercased() }
    @objc public var uppercased: String { return String(cString: utf8String!).uppercased() }
    public func lowercased(with locale: Locale?) -> String { return lowercased }
    public func uppercased(with locale: Locale?) -> String { return uppercased }
    public func contains(_ str: String) -> Bool {
        let hay = _dwStringBytes(self)
        let needle = Array(str.utf8)
        if needle.isEmpty { return true }
        if needle.count > hay.count { return false }
        var i = 0
        while i + needle.count <= hay.count {
            var ok = true
            for j in 0..<needle.count where hay[i + j] != needle[j] { ok = false; break }
            if ok { return true }
            i += 1
        }
        return false
    }
    @objc public func appendString(_ other: NSString) {
        CFStringAppend(cfValue(), other.cfValue())
    }
    @objc public var intValue: Int32 { CFStringGetIntValue(cfValue()) }
    @objc public var doubleValue: Double { CFStringGetDoubleValue(cfValue()) }
    @objc public var floatValue: Float { Float(CFStringGetDoubleValue(cfValue())) }
    @objc public var integerValue: Int { Int(CFStringGetIntValue(cfValue())) }
    @objc public var boolValue: Bool {
        let s = String(cString: utf8String!).lowercased()
        if s == "yes" || s == "true" { return true }
        return (Int64(_dwParseDouble(s) ?? 0) != 0)
    }
}

extension NSArray {
    @objc public func removeAll() { CFArrayRemoveAllValues(cfValue()) }
}

extension NSDictionary {
    @objc public func removeObjectForKey(_ key: NSString) { CFDictionaryRemoveValue(cfValue(), key.cfValue()) }
}

extension NSObject {
    @objc public func className() -> NSString {
        let raw = UnsafeRawPointer(Unmanaged.passUnretained(self).toOpaque())
        return NSString(utf8String: dw_objc_className(raw))
    }
    @objc public func isKindOfClassNamed(_ name: NSString) -> Int32 {
        let raw = UnsafeRawPointer(Unmanaged.passUnretained(self).toOpaque())
        return dw_objc_isKindOf(raw, name.utf8String.map { String(cString: $0) } ?? "") ? 1 : 0
    }
    // ---- Key-Value Coding / Observing (minimal) ----
    private static var _kvoStore: [String: [(NSObject, String, UnsafeMutableRawPointer?)]] = [:]
    private static var _kvcValues: [String: [String: NSObject]] = [:]
    private func _kvoID() -> String { return "\(UInt(bitPattern: Unmanaged.passUnretained(self).toOpaque()))" }
    public func addObserver(_ observer: NSObject, forKeyPath keyPath: String, options: Int = 0, context: UnsafeMutableRawPointer? = nil) {
        let id = _kvoID()
        var list = NSObject._kvoStore[id] ?? []
        list.append((observer, keyPath, context))
        NSObject._kvoStore[id] = list
    }
    @objc public func removeObserver(_ observer: NSObject, forKeyPath keyPath: String) {
        let id = _kvoID()
        var list = NSObject._kvoStore[id] ?? []
        list.removeAll { $0.0 === observer && $0.1 == keyPath }
        NSObject._kvoStore[id] = list
    }
    public func setValue(_ value: NSObject?, forKey key: String) {
        let cap = key.prefix(1).uppercased() + key.dropFirst()
        let sel = "set" + cap + ":"
        var stored = false
        if let v = value, _responds(self, sel) {
            _ = _sendSelector(self, sel, v)
            stored = true
        }
        if !stored {
            let id = _kvoID()
            var d = NSObject._kvcValues[id] ?? [:]
            d[key] = value
            NSObject._kvcValues[id] = d
        }
        let id = _kvoID()
        if let list = NSObject._kvoStore[id] {
            for (obs, path, ctx) in list where path == key {
                let kp = NSString(utf8String: key)
                let change = NSDictionary()
                change.setObject(NSNumber(int64: 0), forKey: NSString(utf8String: "kind"))
                if _responds(obs, "observeValueForKeyPath:ofObject:change:context:") {
                    _ = _sendSelector4Raw(obs, "observeValueForKeyPath:ofObject:change:context:", kp, self, change, ctx)
                }
            }
        }
    }
    public func value(forKey key: String) -> NSObject? {
        let cap = key.prefix(1).uppercased() + key.dropFirst()
        let sel = "get" + cap
        if _responds(self, sel) {
            let r = _sendSelector(self, sel, nil)
            if let r = r { return Unmanaged<NSObject>.fromOpaque(r).takeUnretainedValue() }
        }
        if _responds(self, key) {
            let r = _sendSelector(self, key, nil)
            if let r = r { return Unmanaged<NSObject>.fromOpaque(r).takeUnretainedValue() }
        }
        return NSObject._kvcValues[_kvoID()]?[key]
    }
    // ObjC-visible entry points (NSString selectors) for KVC/KVO.
    @objc(addObserver:forKeyPath:options:context:)
    public func _objcAddObserver(_ observer: NSObject, forKeyPath keyPath: NSString, options: Int, context: UnsafeMutableRawPointer?) {
        addObserver(observer, forKeyPath: _dwNSStringString(keyPath), options: options, context: context)
    }
    @objc(setValue:forKey:)
    public func _objcSetValue(_ value: NSObject?, forKey key: NSString) {
        setValue(value, forKey: _dwNSStringString(key))
    }
    @objc(valueForKey:)
    public func _objcValueForKey(_ key: NSString) -> NSObject? {
        return value(forKey: _dwNSStringString(key))
    }
    public func observeValue(forKeyPath keyPath: NSString?, of object: NSObject?, change: NSDictionary?, context: UnsafeMutableRawPointer?) {
        // Default no-op; subclasses may define an @objc observeValueForKeyPath:... method.
    }

}

func _dwNSStringString(_ s: NSString) -> String { return String(cString: s.utf8String!) }

// ---- NSMutableString / NSMutableArray / NSMutableDictionary / NSMutableData ----

@objc(NSMutableString)
public class NSMutableString: NSString {
    @objc public override init() {
        super.init()
    }
    public required convenience init(extendedGraphemeClusterLiteral value: String) {
        self.init()
        self.setCF(CFStringCreateWithCString(nil, value, 0x08000100))
    }
    public required convenience init(unicodeScalarLiteral value: String) {
        self.init()
        self.setCF(CFStringCreateWithCString(nil, value, 0x08000100))
    }
}

// ---- C helpers for JSON/plist round-trip from the app ----

@_cdecl("dw_foundation_plist_roundtrip")
public func dw_foundation_plist_roundtrip(_ xml: UnsafePointer<CChar>, _ outLen: UnsafeMutablePointer<Int>) -> UnsafeMutableRawPointer? {
    let len = dw_strlen_c(xml)
    let data = CFDataCreate(nil, UnsafeRawPointer(xml).assumingMemoryBound(to: UInt8.self), len)
    let root = CFPropertyListCreateWithData(nil, data, 0, nil, nil)
    if let data { CFRelease(data) }
    guard let root else { outLen.pointee = 0; return nil }
    let out = CFPropertyListCreateData(nil, root, 0, 0, nil)
    CFRelease(root)
    guard let out else { outLen.pointee = 0; return nil }
    let n = CFDataGetLength(out)
    let p = dw_malloc(n)
    if let p { _ = dw_memcpy(p, UnsafeRawPointer(CFDataGetBytePtr(out)), n) }
    dw_fs_free(UnsafeMutableRawPointer(p))
    outLen.pointee = n
    CFRelease(out)
    return p
}

// ---- JSON (via Rust CF JSON codec) ----

@_silgen_name("dw_cf_json_parse")
func dw_cf_json_parse(_ ptr: UnsafePointer<UInt8>?, _ len: Int) -> UnsafeRawPointer?
@_silgen_name("dw_cf_json_serialize")
func dw_cf_json_serialize(_ obj: UnsafeRawPointer?, _ outLen: UnsafeMutablePointer<Int>?) -> UnsafeMutableRawPointer?
@_silgen_name("CFGetTypeID")
func CFGetTypeID(_ p: UnsafeRawPointer?) -> UInt64
@_silgen_name("CFBooleanGetValue")
func CFBooleanGetValue(_ b: UnsafeRawPointer?) -> Int32
@_silgen_name("CFDictionaryGetKeysAndValues")
func CFDictionaryGetKeysAndValues(_ d: UnsafeRawPointer?, _ keys: UnsafeMutablePointer<UnsafeRawPointer?>?, _ vals: UnsafeMutablePointer<UnsafeRawPointer?>?)

let CF_TYPE_STRING: UInt64 = 1
let CF_TYPE_ARRAY: UInt64 = 2
let CF_TYPE_DICTIONARY: UInt64 = 3
let CF_TYPE_NUMBER: UInt64 = 4
let CF_TYPE_BOOLEAN: UInt64 = 5
let CF_TYPE_NULL: UInt64 = 6
let CF_TYPE_DATA: UInt64 = 7
let CF_TYPE_URL: UInt64 = 8
let CF_TYPE_DATE: UInt64 = 9

/// Wrapper identity cache: the same CF pointer always returns the same
/// Foundation wrapper object (Apple toll-free bridging identity semantics).
/// Entries are retained so a wrapper stays alive while the mapping exists.
final class CFWrapTable {
    static var map: [UInt: NSObject] = [:]
}

/// Remember `obj` as the canonical Foundation wrapper for CF pointer `cf`.
/// Collections call this when inserting so `objectAtIndex:`/`objectForKey:`
/// return the very same Foundation object that was inserted (Apple identity
/// semantics for toll-free-bridged CF objects).
func registerCFWrapper(_ cf: UnsafeRawPointer?, _ obj: NSObject) {
    guard let cf else { return }
    let key = UInt(bitPattern: cf)
    if CFWrapTable.map[key] == nil { CFWrapTable.map[key] = obj }
}

func wrapCF(_ p: UnsafeRawPointer) -> NSObject {
    let key = UInt(bitPattern: p)
    if let existing = CFWrapTable.map[key] { return existing }
    // Keep the CF object alive for as long as its wrapper is cached so the
    // same CF pointer maps to the same wrapper and address reuse cannot alias.
    CFRetain(p)
    let w = wrapCFNew(p)
    CFWrapTable.map[key] = w
    return w
}

private func wrapCFNew(_ p: UnsafeRawPointer) -> NSObject {
    switch CFGetTypeID(p) {
    case CF_TYPE_STRING:
        let s = NSString()
        s.setCF(CFRetain(p))
        return s
    case CF_TYPE_NUMBER:
        return NSNumber(int64: 0).adopt(p)
    case CF_TYPE_BOOLEAN:
        return NSNumber(int64: Int64(CFBooleanGetValue(p)))
    case CF_TYPE_NULL:
        return NSNumber(int64: 0)
    case CF_TYPE_DATA:
        let d = NSData(bytes: nil, count: 0)
        d.setCF(CFRetain(p))
        return d
    case CF_TYPE_ARRAY:
        // Keep the CF pointer: preserves object identity across wraps (cycles
        // and back-references) and avoids copying large containers.
        let a = NSArray()
        a.setCF(CFRetain(p))
        return a
    case CF_TYPE_DICTIONARY:
        let d = NSDictionary()
        d.setCF(CFRetain(p))
        return d
    default:
        let s = NSString()
        s.setCF(CFRetain(p))
        return s
    }
}

func unwrapCF(_ obj: NSObject) -> UnsafeRawPointer? {
    let raw = UnsafeRawPointer(Unmanaged.passUnretained(obj).toOpaque())
    if dw_objc_isKindOf(raw, "NSString") { return (obj as! NSString).cfValue() }
    if dw_objc_isKindOf(raw, "NSNumber") { return (obj as! NSNumber).cfValue() }
    if dw_objc_isKindOf(raw, "NSArray") { return (obj as! NSArray).cfValue() }
    if dw_objc_isKindOf(raw, "NSDictionary") { return (obj as! NSDictionary).cfValue() }
    if dw_objc_isKindOf(raw, "NSData") { return (obj as! NSData).cfValue() }
    if dw_objc_isKindOf(raw, "NSURL") { return (obj as! NSURL).cfValue() }
    return nil
}

@objc(NSJSONSerialization)
public class NSJSONSerialization: NSObject {
    @objc(JSONObjectWithData:options:) public class func JSONObject(with data: NSData, options: Int) -> NSObject? {
        guard let bytes = data.bytes(), data.length > 0 else { return nil }
        guard let root = dw_cf_json_parse(bytes, data.length) else { return nil }
        let wrapped = wrapCF(root)
        CFRelease(root)
        return wrapped
    }

    @objc(dataWithJSONObject:options:) public class func data(withJSONObject obj: NSObject, options: Int) -> NSData? {
        guard let cf = unwrapCF(obj) else { return nil }
        var len = 0
        guard let p = dw_cf_json_serialize(cf, &len) else { return nil }
        let d = NSData(bytes: p.assumingMemoryBound(to: UInt8.self), count: len)
        dw_fs_free(p)
        return d
    }
    @objc public class func isValidJSONObject(_ obj: NSObject) -> Int32 {
        let raw = UnsafeRawPointer(Unmanaged.passUnretained(obj).toOpaque())
        if dw_objc_isKindOf(raw, "NSString") || dw_objc_isKindOf(raw, "NSNumber") || dw_objc_isKindOf(raw, "NSNull") { return 1 }
        if dw_objc_isKindOf(raw, "NSArray") {
            let a = obj as! NSArray
            for i in 0..<a.count() {
                if let o = a.objectAt(i), isValidJSONObject(o) == 0 { return 0 }
            }
            return 1
        }
        if dw_objc_isKindOf(raw, "NSDictionary") {
            let d = obj as! NSDictionary
            let keys = d.allKeysArray()
            for i in 0..<keys.count() {
                guard let k = keys.objectAt(i), dw_objc_isKindOf(UnsafeRawPointer(Unmanaged.passUnretained(k).toOpaque()), "NSString") else { return 0 }
                let ks = k as! NSString
                guard let v = d.objectForKey(ks) else { return 0 }
                if isValidJSONObject(v) == 0 { return 0 }
            }
            return 1
        }
        return 0
    }
    @objc public class func writeJSONObject(_ obj: NSObject, toBuffer buffer: UnsafeMutablePointer<UInt8>?, maxLength: Int) -> Int {
        guard let d = data(withJSONObject: obj, options: 0), let p = d.bytes() else { return -1 }
        let n = d.length
        if n > maxLength { return -1 }
        if let buffer { for i in 0..<n { buffer[i] = p[i] } }
        return n
    }
}

// ---- C-callable JSON accessors (key = C string) ----

@_cdecl("dw_foundation_json_parse")
public func dw_foundation_json_parse(_ ptr: UnsafePointer<UInt8>?, _ len: Int) -> UnsafeRawPointer? {
    return dw_cf_json_parse(ptr, len)
}

@_cdecl("dw_foundation_json_serialize")
public func dw_foundation_json_serialize(_ obj: UnsafeRawPointer?, _ outLen: UnsafeMutablePointer<Int>?) -> UnsafeMutableRawPointer? {
    return dw_cf_json_serialize(obj, outLen)
}

@_cdecl("dw_foundation_json_free")
public func dw_foundation_json_free(_ p: UnsafeRawPointer?) { if let p { CFRelease(p) } }

private func jsonKey(_ key: UnsafePointer<CChar>?) -> UnsafeRawPointer? {
    return CFStringCreateWithCString(nil, key, 0x08000100)
}

@_cdecl("dw_foundation_json_dict_str")
public func dw_foundation_json_dict_str(_ d: UnsafeRawPointer?, _ key: UnsafePointer<CChar>?) -> UnsafePointer<CChar>? {
    let k = jsonKey(key)
    let v = CFDictionaryGetValue(d, k)
    if let k { CFRelease(k) }
    return dupCString(v)
}

@_cdecl("dw_foundation_json_dict_int")
public func dw_foundation_json_dict_int(_ d: UnsafeRawPointer?, _ key: UnsafePointer<CChar>?) -> Int64 {
    let k = jsonKey(key)
    let v = CFDictionaryGetValue(d, k)
    if let k { CFRelease(k) }
    guard let v else { return 0 }
    return Int64(NSNumber(int64: 0).adopt(v).intValue)
}

@_cdecl("dw_foundation_json_dict_get")
public func dw_foundation_json_dict_get(_ d: UnsafeRawPointer?, _ key: UnsafePointer<CChar>?) -> UnsafeRawPointer? {
    let k = jsonKey(key)
    let v = CFDictionaryGetValue(d, k)
    if let k { CFRelease(k) }
    return v
}

@_cdecl("dw_foundation_json_dict_count")
public func dw_foundation_json_dict_count(_ d: UnsafeRawPointer?) -> Int { return CFDictionaryGetCount(d) }

@_cdecl("dw_foundation_json_set_int")
public func dw_foundation_json_set_int(_ d: UnsafeRawPointer?, _ key: UnsafePointer<CChar>?, _ v: Int64) -> UnsafeRawPointer? {
    let k = jsonKey(key)
    let n = NSNumber(int64: v)
    CFDictionarySetValue(d, k, n.cfValue())
    if let k { CFRelease(k) }
    return d
}

@_cdecl("dw_foundation_json_arr_count")
public func dw_foundation_json_arr_count(_ a: UnsafeRawPointer?) -> Int { return CFArrayGetCount(a) }

@_cdecl("dw_foundation_json_arr_num")
public func dw_foundation_json_arr_num(_ a: UnsafeRawPointer?, _ i: Int) -> Double {
    guard let v = CFArrayGetValueAtIndex(a, i) else { return 0 }
    return NSNumber(int64: 0).adopt(v).doubleValue
}

// ---- Additional Foundation classes: NSNull, NSValue, NSError, NSNotificationCenter,
//      NSRunLoop, NSTimer, NSUserDefaults, NSFileHandle, NSDateFormatter ----

@_silgen_name("dw_objc_msg0")
func dw_objc_msg0(_ obj: UnsafeRawPointer?, _ sel: UnsafePointer<CChar>?) -> UnsafeRawPointer?
@_silgen_name("dw_objc_msg4")
func dw_objc_msg4(_ obj: UnsafeRawPointer?, _ sel: UnsafePointer<CChar>?, _ a0: UnsafeRawPointer?, _ a1: UnsafeRawPointer?, _ a2: UnsafeRawPointer?, _ a3: UnsafeRawPointer?) -> UnsafeRawPointer?

func _sendSelector4Raw(_ target: AnyObject, _ name: String, _ a0: AnyObject?, _ a1: AnyObject?, _ a2: AnyObject?, _ a3: UnsafeMutableRawPointer?) -> UnsafeRawPointer? {
    let raw = UnsafeRawPointer(Unmanaged.passUnretained(target).toOpaque())
    let sel = name + "\0"
    let p0 = a0.map { UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque()) }
    let p1 = a1.map { UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque()) }
    let p2 = a2.map { UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque()) }
    return sel.withCString { p in dw_objc_msg4(raw, p, p0, p1, p2, a3) }
}

func _sendSelector4(_ target: AnyObject, _ name: String, _ a0: AnyObject?, _ a1: AnyObject?, _ a2: AnyObject?, _ a3: AnyObject?) -> UnsafeRawPointer? {
    let raw = UnsafeRawPointer(Unmanaged.passUnretained(target).toOpaque())
    let sel = name + "\0"
    let p0 = a0.map { UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque()) }
    let p1 = a1.map { UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque()) }
    let p2 = a2.map { UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque()) }
    let p3 = a3.map { UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque()) }
    return sel.withCString { p in dw_objc_msg4(raw, p, p0, p1, p2, p3) }
}

@_silgen_name("dw_objc_msg1")
func dw_objc_msg1(_ obj: UnsafeRawPointer?, _ sel: UnsafePointer<CChar>?, _ arg: UnsafeRawPointer?) -> UnsafeRawPointer?

func _responds(_ target: AnyObject, _ name: String) -> Bool {
    let raw = UnsafeRawPointer(Unmanaged.passUnretained(target).toOpaque())
    let sel = name + "\0"
    let rs = "respondsToSelector:\0"
    let r = sel.withCString { sp in rs.withCString { rp in dw_objc_msg1(raw, rp, UnsafeRawPointer(sp)) } }
    return r != nil
}

func _sendSelector(_ target: AnyObject, _ name: String, _ arg: AnyObject? = nil) -> UnsafeRawPointer? {
    let raw = UnsafeRawPointer(Unmanaged.passUnretained(target).toOpaque())
    let sel = name + "\0"
    let a = arg.map { UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque()) }
    return sel.withCString { p in dw_objc_msg1(raw, p, a) }
}
@_silgen_name("dw_format_time")
func dw_format_time(_ secs: Double, _ fmt: UnsafePointer<CChar>?, _ out: UnsafeMutablePointer<CChar>?, _ outlen: Int) -> Int32
@_silgen_name("CFNotificationCenterGetLocalCenter")
func CFNotificationCenterGetLocalCenter() -> UnsafeRawPointer?
@_silgen_name("CFNotificationCenterGetDefaultCenter")
func CFNotificationCenterGetDefaultCenter() -> UnsafeRawPointer?
@_silgen_name("CFNotificationCenterAddObserver")
func CFNotificationCenterAddObserver(_ c: UnsafeRawPointer?, _ o: UnsafeRawPointer?, _ cb: UnsafeRawPointer?, _ n: UnsafeRawPointer?, _ obj: UnsafeRawPointer?, _ susp: UInt32)
@_silgen_name("CFNotificationCenterRemoveObserver")
func CFNotificationCenterRemoveObserver(_ c: UnsafeRawPointer?, _ o: UnsafeRawPointer?, _ n: UnsafeRawPointer?, _ obj: UnsafeRawPointer?)
@_silgen_name("CFNotificationCenterPostNotification")
func CFNotificationCenterPostNotification(_ c: UnsafeRawPointer?, _ n: UnsafeRawPointer?, _ obj: UnsafeRawPointer?, _ info: UnsafeRawPointer?, _ deliver: UInt8)
@_silgen_name("dw_cf_add_timer")
func dw_cf_add_timer(_ secs: Double, _ callout: UnsafeRawPointer?, _ info: UnsafeMutableRawPointer?)
@_silgen_name("CFRunLoopRunInMode")
func CFRunLoopRunInMode(_ mode: UnsafeRawPointer?, _ seconds: Double, _ after: UInt8) -> Int32
@_silgen_name("dw_cf_loop_timer_count")
func dw_cf_loop_timer_count() -> Int
@_silgen_name("CFAbsoluteTimeGetCurrent")
func CFAbsoluteTimeGetCurrent() -> Double
@_silgen_name("dw_fs_listdir")
func dw_fs_listdir2(_ path: UnsafePointer<CChar>?, _ outLen: UnsafeMutablePointer<Int>?) -> UnsafeMutableRawPointer?

@objc(NSNull)
public class NSNull: NSObject {
    private static let _shared: NSNull? = NSNull()
    @objc public class func null() -> NSNull { return _shared! }
}

@objc(NSValue)
public class NSValue: NSObject {
    // Simple generic box for pointer/byte payloads; NSNumber handles numbers.
    @objc public func isEqualValue(_ other: UnsafeRawPointer?) -> Int32 { return other == nil ? 0 : 1 }
}

@objc(NSError)
public class NSError: NSObject {
    var _code: Int64 = 0
    var _domain: UnsafeRawPointer?
    var _userInfo: NSDictionary?

    @objc public init(domain: UnsafePointer<CChar>?, code: Int64, userInfo: NSDictionary?) {
        super.init()
        self._domain = CFStringCreateWithCString(nil, domain, 0x08000100)
        self._code = code
        self._userInfo = userInfo
    }

    @objc public var code: Int { return Int(_code) }
    @objc public var domain: String { return _domain.map { String(cString: dupCString($0)!) } ?? "" }
    @objc public var userInfo: [String : Any] {
        var out: [String : Any] = [:]
        if let ui = _userInfo {
            for k in ui.allKeysArray().allObjectsSwift() {
                if let ks = k as? NSString, let s = ks.utf8String { out[String(cString: s)] = ui.objectForKey(ks) as Any }
            }
        }
        return out
    }
    @objc public var localizedDescription: String {
        if let ui = _userInfo {
            let k = NSString(utf8String: "NSLocalizedDescription")
            if let s = ui.stringForKey(k), let p = s.utf8String { return String(cString: p) }
        }
        return "The operation could not be completed"
    }
    @objc public var localizedFailureReason: String? {
        if let ui = _userInfo {
            let k = NSString(utf8String: "NSLocalizedFailureReason")
            if let s = ui.stringForKey(k), let p = s.utf8String { return String(cString: p) }
        }
        return nil
    }
    @objc public var localizedRecoverySuggestion: String? {
        if let ui = _userInfo {
            let k = NSString(utf8String: "NSLocalizedRecoverySuggestion")
            if let s = ui.stringForKey(k), let p = s.utf8String { return String(cString: p) }
        }
        return nil
    }
    @objc public var helpAnchor: String? {
        if let ui = _userInfo {
            if let s = ui.stringForKey(NSString(utf8String: "NSHelpAnchor")), let p = s.utf8String { return String(cString: p) }
        }
        return nil
    }
    @objc public var recoveryAttempter: Any? {
        return _userInfo?.objectForKey(NSString(utf8String: "NSRecoveryAttempter"))
    }
    @objc public var underlyingErrors: [any Error] {
        if let e = _userInfo?.objectForKey(NSString(utf8String: "NSUnderlyingErrorKey")) as? Error { return [e] }
        return []
    }
    @objc public var localizedRecoveryOptions: [String]? { return nil }
    @objc public func errorCode() -> Int64 { return _code }
    @objc public func errorDomain() -> UnsafePointer<CChar>? { return dupCString(_domain) }
    @objc public func userInfoDict() -> NSDictionary? { return _userInfo }
    @objc public func localizedDescriptionValue() -> NSString { return NSString(utf8String: localizedDescription) }
    /// `NSUnderlyingErrorKey` — the wrapped error. Prefers a real NSError stored
    /// under NSUnderlyingErrorKey, falling back to NSUnderlyingErrorDomain/Code.
    @objc public func underlyingError() -> NSError? {
        guard let ui = _userInfo else { return nil }
        if let e = ui.objectForKey(NSString(utf8String: "NSUnderlyingErrorKey")) as? NSError { return e }
        let k = NSString(utf8String: "NSUnderlyingErrorDomain")
        let ck = NSString(utf8String: "NSUnderlyingErrorCode")
        if let d = ui.stringForKey(k), let c = ui.numberForKey(ck) {
            return NSError(domain: d.utf8String, code: Int64(c.intValue), userInfo: nil)
        }
        return nil
    }
    @objc public func userInfoValue(_ key: NSString) -> NSObject? {
        return _userInfo?.objectForKey(key)
    }
    @objc public func descriptionString() -> NSString {
        let dom: String = errorDomain().map { String(cString: $0) } ?? ""
        let desc = localizedDescription
        return NSString(utf8String: "Error Domain=\(dom) Code=\(_code) \"\(desc)\"")
    }
    @objc public class func errorWithDomain(_ domain: UnsafePointer<CChar>?, code: Int64, userInfo: NSDictionary?) -> NSError {
        return NSError(domain: domain, code: code, userInfo: userInfo)
    }
    deinit { if let d = _domain { CFRelease(d) } }
}

extension NSError: Error {}

// NSNotification object + NSNotificationCenter (observer/target-selector API
// layered over Rust CFNotificationCenter).
@objc(NSNotification)
public class NSNotification: NSObject {
    var nameStr: NSString
    var objectRef: UnsafeRawPointer?
    var userInfoDict: NSDictionary?

    @objc public init(name: NSString, object: NSObject?, userInfo: NSDictionary?) {
        self.nameStr = name
        self.objectRef = object.map { UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque()) }
        self.userInfoDict = userInfo
        super.init()
    }
    public var name: NSNotification.Name { return NSNotification.Name(rawValue: nameStr.utf8String.map { String(cString: $0) } ?? "") }
    @objc public func nameValue() -> NSString { return nameStr }
    public var object: Any? {
        guard let o = objectRef else { return nil }
        return Unmanaged<NSObject>.fromOpaque(o).takeUnretainedValue()
    }
    public var userInfo: [AnyHashable : Any]? {
        guard let ui = userInfoDict else { return nil }
        var out: [AnyHashable : Any] = [:]
        for k in ui.allKeysArray().allObjectsSwift() {
            if let ks = k as? NSString, let s = ks.utf8String { out[AnyHashable(s)] = ui.objectForKey(ks) as Any }
        }
        return out
    }
    @objc public func objectValue() -> NSObject? {
        guard let o = objectRef else { return nil }
        return Unmanaged<NSObject>.fromOpaque(o).takeUnretainedValue()
    }
    @objc public func userInfoValue() -> NSDictionary? { return userInfoDict }
}

@objc(NSNotificationCenter)
public class NSNotificationCenter: NSObject {
    private static let _default: NSNotificationCenter? = NSNotificationCenter(useDefault: 0)
    private static let _local: NSNotificationCenter? = NSNotificationCenter(useDefault: 1)
    var cf: UnsafeRawPointer?

    init(useDefault: Int32) {
        super.init()
        cf = useDefault != 0 ? CFNotificationCenterGetDefaultCenter() : CFNotificationCenterGetLocalCenter()
    }
    @objc public override init() { super.init(); cf = CFNotificationCenterGetLocalCenter() }

    @objc public class func defaultCenter() -> NSNotificationCenter { return _default! }
    @objc public class func localCenter() -> NSNotificationCenter { return _local! }

    private static func deliver(_ note: NSNotification, name: String, object: NSObject?) {
        let snapshot = NSNotificationCenter.entries
        for e in snapshot {
            if let nm = e.name, nm != name { continue }
            if let sel = e.selector, let owner = e.owner {
                _ = sel.withCString { sp in
                    let op = UnsafeRawPointer(Unmanaged.passUnretained(owner).toOpaque())
                    _ = dw_objc_msg1(op, sp, UnsafeRawPointer(Unmanaged.passUnretained(note).toOpaque()))
                }
            }
            if let block = e.block {
                block(note)
            }
        }
    }

    @objc public func postNotificationName(_ name: NSString) {
        let note = NSNotification(name: name, object: nil, userInfo: nil)
        CFNotificationCenterPostNotification(cf, name.cfValue(), nil, nil, 1)
        NSNotificationCenter.deliver(note, name: String(cString: name.utf8String!), object: nil)
    }
    @objc public func postNotificationName(_ name: NSString, object: NSObject?) {
        let note = NSNotification(name: name, object: object, userInfo: nil)
        CFNotificationCenterPostNotification(cf, name.cfValue(), nil, nil, 1)
        NSNotificationCenter.deliver(note, name: String(cString: name.utf8String!), object: object)
    }
    @objc(postNotificationName:object:userInfo:) public func postNotificationNameUserInfo(_ name: NSString, object: NSObject?, userInfo: NSDictionary?) {
        let note = NSNotification(name: name, object: object, userInfo: userInfo)
        CFNotificationCenterPostNotification(cf, name.cfValue(), nil, nil, 1)
        NSNotificationCenter.deliver(note, name: String(cString: name.utf8String!), object: object)
    }
    @objc public func postNotification(_ note: NSNotification) {
        let n = note.nameValue()
        CFNotificationCenterPostNotification(cf, n.cfValue(), nil, nil, 1)
        NSNotificationCenter.deliver(note, name: String(cString: n.utf8String!), object: note.objectValue())
    }
    @objc public func addObserverRaw(_ observer: UnsafeRawPointer?, _ callback: UnsafeRawPointer?, _ name: NSString?) {
        CFNotificationCenterAddObserver(cf, observer, callback, name?.cfValue(), nil, 0)
    }
    @objc public func removeObserverRaw(_ observer: UnsafeRawPointer?) {
        CFNotificationCenterRemoveObserver(cf, observer, nil, nil)
    }

    // ---- observer registry (Swift-side) ----

    private struct ObserverEntry {
        weak var owner: AnyObject?
        unowned(unsafe) var ownerRaw: AnyObject
        let name: String?
        let selector: String?
        let block: ((NSNotification) -> Void)?
    }
    private static var entries: [ObserverEntry] = []

    @objc public func addObserver(_ observer: NSObject, selector: UnsafePointer<CChar>?, name: NSString?, object: NSObject?) {
        let sel = selector.map { String(cString: $0) }
        let nm: String? = name.flatMap { $0.utf8String }.map { String(cString: $0) }
        let raw: AnyObject = observer
        NSNotificationCenter.entries.append(ObserverEntry(owner: observer, ownerRaw: raw, name: nm, selector: sel, block: nil))
        // Also wire the Rust CFNotificationCenter so native posts are delivered.
        CFNotificationCenterAddObserver(cf, UnsafeRawPointer(Unmanaged.passUnretained(observer).toOpaque()), nil, name?.cfValue(), nil, 0)
    }

    /// Block-based observer API. Returns a token that can be passed to
    /// `removeObserver(_:)`; the block receives the posted NSNotification.
    @objc public func addObserverForName(_ name: NSString?, object: NSObject?, queue: NSOperationQueue?, usingBlock block: @escaping @convention(block) (NSNotification) -> Void) -> NSObject {
        let nm = name.map { String(cString: $0.utf8String!) }
        let owner = NSObject()!
        NSNotificationCenter.entries.append(ObserverEntry(owner: owner, ownerRaw: owner, name: nm, selector: nil, block: { note in block(note) }))
        return owner
    }

    @objc public func removeObserver(_ observer: NSObject) {
        NSNotificationCenter.entries.removeAll { $0.owner === observer }
        CFNotificationCenterRemoveObserver(cf, UnsafeRawPointer(Unmanaged.passUnretained(observer).toOpaque()), nil, nil)
    }
    @objc(removeObserver:name:object:) public func removeObserverNameObject(_ observer: NSObject, name: NSString?, object: NSObject?) {
        let nm: String? = name.flatMap { $0.utf8String }.map { String(cString: $0) }
        NSNotificationCenter.entries.removeAll { $0.owner === observer && (nm == nil || $0.name == nm) }
        CFNotificationCenterRemoveObserver(cf, UnsafeRawPointer(Unmanaged.passUnretained(observer).toOpaque()), name?.cfValue(), nil)
    }


    @objc public static func resetForTests() { entries.removeAll() }
}

// NSOperation / NSBlockOperation (single-threaded cooperative operations).
@objc(NSOperation)
public class NSOperation: NSObject {
    public var cancelled: Bool = false
    public var finishedFlag: Bool = false
    public var startedFlag: Bool = false
    public var completion: (() -> Void)? = nil
    public var queuePriority: Int = 0
    public var qualityOfService: Int = 0
    public var threadPriority: Double = 0.5

    public var dependencies: [NSOperation] = []

    @objc public override init() { super.init() }
    @objc public func start() {
        if cancelled || finishedFlag { return }
        // A dependent operation must not start before its dependencies finish.
        if isReady() == 0 { return }
        startedFlag = true
        main()
        finishedFlag = true
        if let c = completion { c() }
    }
    @objc public func main() {}
    @objc public func cancel() { cancelled = true }
    @objc public func isCancelled() -> Int32 { return cancelled ? 1 : 0 }
    @objc public func isFinished() -> Int32 { return finishedFlag ? 1 : 0 }
    @objc public func isExecuting() -> Int32 { return (startedFlag && !finishedFlag) ? 1 : 0 }

    @objc public func isReady() -> Int32 {
        if cancelled { return 0 }
        if dependencies.count == 0 { return 1 }
        var i = 0
        while i < dependencies.count {
            if !dependencies[i].finishedFlag { return 0 }
            i += 1
        }
        return 1
    }
    @objc(addDependency:) public func addDependency(_ op: NSOperation) {
        dependencies.append(op)
    }
    @objc(removeDependency:) public func removeDependency(_ op: NSOperation) {
        dependencies.removeAll { $0 === op }
    }
    @objc public func dependencyCount() -> Int { return dependencies.count }
    @objc public func setCompletionBlock(_ b: @escaping @convention(block) () -> Void) { completion = { b() } }
    @objc public func waitUntilFinished() -> Int32 {
        // single-threaded: run dependencies (in declaration order) then self
        var i = 0
        while i < dependencies.count {
            let d = dependencies[i]
            if !d.finishedFlag { d.start() }
            i += 1
        }
        if !finishedFlag { start() }
        return 1
    }
    @objc public func setQueuePriority(_ p: Int) { queuePriority = p }
    @objc public func queuePriorityValue() -> Int { return queuePriority }
    @objc public func setQualityOfService(_ q: Int) { qualityOfService = q }
    @objc public func qualityOfServiceValue() -> Int { return qualityOfService }
    @objc public func setThreadPriority(_ p: Double) { threadPriority = p }
    @objc public func threadPriorityValue() -> Double { return threadPriority }
}

@objc(NSBlockOperation)
public class NSBlockOperation: NSOperation {
    public var blocks: [() -> Void] = []
    @objc public class func blockOperationWithBlock(_ b: @escaping @convention(block) () -> Void) -> NSBlockOperation {
        let o = NSBlockOperation()
        o.blocks.append { b() }
        return o
    }
    @objc public func addExecutionBlock(_ b: @escaping @convention(block) () -> Void) {
        blocks.append { b() }
    }
    @objc public override func main() {
        for b in blocks { if cancelled { break }; b() }
    }
    @objc public func executionBlockCount() -> Int { return blocks.count }
}

// NSOperationQueue (single-threaded: drain on runPending; operation items whose
// dependencies are not finished yet are deferred to the next pass).
@objc(NSOperationQueue)
public class NSOperationQueue: NSObject {
    private static let _main: NSOperationQueue? = NSOperationQueue()
    private static let _current: NSOperationQueue? = NSOperationQueue()
    public var label: String = "main"
    public var maxConcurrentOperationCount: Int = 1
    public var pending: [() -> Void] = []
    /// Parallel readiness predicates for items added via addOperationObjC.
    var readyFns: [(() -> Bool)?] = []
    public var suspended: Bool = false
    public var ranCount: Int = 0
    public var operations: [NSOperation] = []

    @objc public class func mainQueue() -> NSOperationQueue { return _main! }
    @objc public class func currentQueue() -> NSOperationQueue { return _current! }
    @objc public override init() { super.init() }
    @objc public func name() -> UnsafePointer<CChar>? { return UnsafePointer(dw_strdup(label)!) }
    @objc public func setName(_ n: UnsafePointer<CChar>?) { if let n { label = String(cString: n) } }
    @objc public func setSuspended(_ s: Int32) { suspended = s != 0 }
    @objc public func isSuspended() -> Int32 { return suspended ? 1 : 0 }
    @objc public func setMaxConcurrentOperationCount(_ n: Int) { maxConcurrentOperationCount = n }
    @objc public func operationCount() -> Int { return pending.count }
    @objc public func addOperation(_ block: @escaping @convention(block) () -> Void) {
        pending.append { block() }
        readyFns.append(nil)
    }
    @objc(addOperationWithOperation:)
    public func addOperationObjC(_ op: NSOperation) {
        operations.append(op)
        pending.append { op.start() }
        readyFns.append({ op.isCancelled() == 0 && op.isFinished() == 0 && op.isReady() != 0 })
    }
    @objc public func addBarrierBlock(_ block: @escaping @convention(block) () -> Void) {
        pending.append { block() }
        readyFns.append(nil)
    }
    @objc public func addOperations(_ ops: NSArray, waitUntilFinished wait: Int32) {
        let n = ops.count()
        for i in 0..<n {
            if let o = ops.objectAt(i) as? NSOperation { addOperationObjC(o) }
        }
        if wait != 0 { _ = runPending() }
    }
    @objc public func cancelAllOperations() {
        for op in operations { op.cancel() }
    }
    /// Run queued items; operations blocked on unfinished dependencies are
    /// deferred. Returns the number of items that actually ran this call.
    @objc public func runPending() -> Int {
        var ran = 0
        var passes = 0
        while !suspended && !pending.isEmpty && passes < 64 {
            passes += 1
            let batch = pending
            let batchReady = readyFns
            pending = []
            readyFns = []
            var deferred: [() -> Void] = []
            var deferredReady: [(() -> Bool)?] = []
            var ranThisPass = false
            for i in 0..<batch.count {
                let fn = batch[i]
                let rf = i < batchReady.count ? batchReady[i] : nil
                if let rf, !rf() { deferred.append(fn); deferredReady.append(rf); continue }
                fn()
                ran += 1
                ranCount += 1
                ranThisPass = true
            }
            if !deferred.isEmpty {
                pending = deferred + pending
                readyFns = deferredReady + readyFns
            }
            if !ranThisPass { break }
        }
        return ran
    }
    @objc public func waitUntilAllOperationsAreFinished() -> Int32 {
        _ = runPending()
        return 1
    }
}

// Run loop wrapper.
@objc(NSRunLoop)
public class NSRunLoop: NSObject {
    private static let _main: NSRunLoop? = NSRunLoop()
    @objc public class func current() -> NSRunLoop { return _main! }
    @objc public class func mainRunLoop() -> NSRunLoop { return _main! }
    @objc public func runOnce(_ seconds: Double) -> Int32 {
        return CFRunLoopRunInMode(nil, seconds, 1)
    }
    @objc public func run(until seconds: Double) -> Int32 {
        return CFRunLoopRunInMode(nil, seconds, 0)
    }
}

// Timer wrapper: invokes `target`'s `selector` on the CFRunLoop timer callback.
@objc(NSTimer)
public class NSTimer: NSObject {
    var target: UnsafeRawPointer?
    var sel: UnsafePointer<CChar>?
    var interval: Double = 0
    var firedCount: Int = 0
    var repeats: Bool = false
    var invalidated: Bool = false
    var block: AnyObject? = nil

    @objc public init(interval: Double, target: AnyObject, selector: UnsafePointer<CChar>?) {
        super.init()
        self.interval = interval
        self.target = UnsafeRawPointer(Unmanaged.passUnretained(target).toOpaque())
        self.sel = selector == nil ? nil : UnsafePointer(dw_strdup(selector!)!)
    }

    @objc public func schedule() {
        let selfPtr = UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())
        let cb = unsafeBitCast(dw_foundation_timer_fire as @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Void, to: UnsafeRawPointer.self)
        dw_cf_add_timer(interval, cb, selfPtr)
    }

    @objc public func fire() {
        if let blk = block {
            firedCount += 1
            // block is a heap block (^void(void)): call its invoke at +24.
            let raw = UnsafeRawPointer(Unmanaged.passUnretained(blk).toOpaque())
            let invoke = raw.assumingMemoryBound(to: UnsafeRawPointer?.self).advanced(by: 3).pointee
            if let invoke {
                typealias Fn = @convention(c) (UnsafeRawPointer?) -> Void
                let f = unsafeBitCast(invoke, to: Fn.self)
                f(raw)
            }
            return
        }
        guard let target, let sel else { return }
        firedCount += 1
        var buf = [CChar](repeating: 0, count: 64)
        _ = dw_memcpy(UnsafeMutableRawPointer(mutating: buf), UnsafeRawPointer(sel), dw_strlen_c(sel) + 1)
        _ = dw_objc_msg0(target, buf)
    }

    @objc public func fired() -> Int { return firedCount }

    // Block-based timers (used by AppKit/SwiftUI): schedule a one-shot /
    // repeating timer that invokes a heap-copied block.  The block is stored
    // in a side table keyed by the NSTimer object; the CFRunLoop timer
    // callback runs it (repeats>0 re-arms).
    @objc(scheduledTimerWithTimeInterval:repeats:block:)
    public class func scheduledTimerWithTimeInterval(_ interval: Double, repeats: Bool, block: AnyObject?) -> NSTimer {
        let t = NSTimer(interval: interval, target: NSNull(), selector: nil)
        t.repeats = repeats
        t.block = block
        t.schedule()
        return t
    }
    @objc(timerWithTimeInterval:repeats:block:)
    public class func timerWithTimeInterval(_ interval: Double, repeats: Bool, block: AnyObject?) -> NSTimer {
        return scheduledTimerWithTimeInterval(interval, repeats: repeats, block: block)
    }
    @objc(scheduledTimerWithTimeInterval:target:selector:userInfo:repeats:)
    public class func scheduledTimerWithTimeInterval(_ interval: Double, target: AnyObject, selector: UnsafePointer<CChar>?, userInfo: AnyObject?, repeats: Bool) -> NSTimer {
        let t = NSTimer(interval: interval, target: target, selector: selector)
        t.repeats = repeats
        t.schedule()
        return t
    }
    @objc public func invalidate() { invalidated = true }
    @objc public var isValid: Bool { return !invalidated }
}

@_cdecl("dw_foundation_timer_fire")
public func dw_foundation_timer_fire(_ timer: UnsafeMutableRawPointer?, _ info: UnsafeMutableRawPointer?) {
    if let info {
        let t = Unmanaged<NSTimer>.fromOpaque(info).takeUnretainedValue()
        t.fire()
    }
}

// UserDefaults: XML-plist backed key/value store (persisted to a file).
@objc(NSUserDefaults)
public class NSUserDefaults: NSObject {
    private static let _standard: NSUserDefaults? = NSUserDefaults(persistent: true)
    var values: NSDictionary = NSDictionary()
    /// Only the standard defaults are backed by the on-disk plist; a bare
    /// `NSUserDefaults()` is an empty instance for tests that construct one.
    var persistent: Bool = false

    @objc public override init() {
        super.init()
        values = NSDictionary()
    }
    init(persistent: Bool) {
        super.init()
        values = NSDictionary()
        self.persistent = persistent
        if persistent { _loadPersisted() }
    }

    @objc public class func standardUserDefaults() -> NSUserDefaults { return _standard! }
    @objc public class func standard() -> NSUserDefaults { return _standard! }
    @objc public class func resetStandardUserDefaults() {
        let d = _standard!
        d.values = NSDictionary()
        let _ = d.synchronize()   // rewrite the file empty
    }
    /// Persistent defaults file: $DW_DEFAULTS_PATH or ~/Library/Preferences/darwulator.plist.
    @objc public func _defaultsPath() -> String {
        if let p = dw_getenv_c("DW_DEFAULTS_PATH") { return String(cString: p) }
        if let h = dw_getenv_c("HOME") {
            let dir = String(cString: h) + "/Library/Preferences"
            _ = dir.withCString { dw_fs_mkdir($0, 1) }
            return dir + "/darwulator.plist"
        }
        return "/tmp/darwulator.plist"
    }
    @objc public func _loadPersisted() {
        if !persistent { return }
        let p = _defaultsPath()
        if dw_fs_exists(p) != 0 { _ = loadFromPath(p) }
    }
    @objc public func _persist() {
        if !persistent { return }
        let p = _defaultsPath()
        let _ = synchronizeToPath(p)
    }

    @objc public func setString(_ key: NSString, _ value: NSString) { values.setObject(value, forKey: key); _persist() }
    @objc public func setInteger(_ key: NSString, _ value: Int64) {
        var buf = [CChar](repeating: 0, count: 32)
        let s = String(value)
        _ = s.withCString { cs in dw_memcpy(UnsafeMutableRawPointer(mutating: buf), cs, s.utf8.count + 1) }
        values.setObject(NSString(utf8String: buf), forKey: key)
        _persist()
    }
    @objc public func string(_ key: NSString) -> NSString? {
        // Only return NSString values (never other object types).
        guard let v = CFDictionaryGetValue(values.cfValue(), key.cfValue()) else { return nil }
        if CFGetTypeID(v) == CF_TYPE_STRING { return values.stringForKey(key) }
        return nil
    }
    @objc public func integer(_ key: NSString) -> Int64 {
        return dw_foundation_json_dict_strfield(values.cfValue(), key.utf8String)
    }
    @objc public func removeObject(_ key: NSString) { values.removeObjectForKey(key); _persist() }

    /// Persist the defaults dictionary as an XML property list at `path`.
    @objc public func synchronizeToPath(_ path: UnsafePointer<CChar>?) -> Int32 {
        guard let root = values.cfValue() else { return 0 }
        guard let data = CFPropertyListCreateData(nil, root, 0, 0, nil) else { return 0 }
        let len = CFDataGetLength(data)
        let ok: Int32 = dw_fs_write_file(path, CFDataGetBytePtr(data), len) == 0 ? 1 : 0
        CFRelease(data)
        return ok
    }

    /// Load a previously saved XML property-list defaults file.
    @objc public func loadFromPath(_ path: UnsafePointer<CChar>?) -> Int32 {
        var len = 0
        guard let p = dw_fs_read_file(path, &len) else { return 0 }
        let data = CFDataCreate(nil, p.assumingMemoryBound(to: UInt8.self), len)
        dw_fs_free(p)
        guard let data else { return 0 }
        let root = CFPropertyListCreateWithData(nil, data, 0, nil, nil)
        CFRelease(data)
        guard let root else { return 0 }
        if CFGetTypeID(root) == CF_TYPE_DICTIONARY {
            values = wrapCF(root) as! NSDictionary
            CFRelease(root)
            return 1
        }
        CFRelease(root)
        return 0
    }

    @objc public func synchronize() -> Int32 { _persist(); return 1 }
}

// File handle: simple slice over an in-memory NSData (base-linux: host fs).
@objc(NSFileHandle)
public class NSFileHandle: NSObject {
    var data: NSData = NSData(bytes: nil, count: 0)
    var offset: Int = 0
    var path: UnsafePointer<CChar>?

    @objc public init(contentsOfFile p: UnsafePointer<CChar>?) {
        super.init()
        path = UnsafePointer(dw_strdup(p!)!)
        if let d = NSData(contentsOfFile: p) { data = d }
    }
    @objc public class func fileHandleForReading(atPath p: UnsafePointer<CChar>?) -> NSFileHandle? {
        return NSFileHandle(contentsOfFile: p)
    }
    @objc(fileHandleForWritingAtPath:) public class func fileHandleForWriting(atPath p: UnsafePointer<CChar>?) -> NSFileHandle? {
        guard let p else { return nil }
        let h = NSFileHandle(contentsOfFile: p)
        if dw_fs_exists(p) == 0 { _ = NSData(bytes: nil, count: 0).writeToFile(p) }
        h.offset = h.data.length
        return h
    }
    @objc(fileHandleForUpdatingAtPath:) public class func fileHandleForUpdating(atPath p: UnsafePointer<CChar>?) -> NSFileHandle? {
        guard let p, dw_fs_exists(p) != 0 else { return nil }
        return NSFileHandle(contentsOfFile: p)
    }
    @objc public func readDataOfLength(_ n: Int) -> NSData? {
        let total = data.length
        if offset >= total { return NSData(bytes: nil, count: 0) }
        let k = min(n, total - offset)
        let d = NSData(bytes: data.bytes()! + offset, count: k)
        offset += k
        return d
    }
    @objc public func readDataToEndOfFile() -> NSData? {
        return readDataOfLength(data.length - offset)
    }
    @objc public func seekToOffset(_ o: Int) -> Int32 { offset = o; return 1 }
    @objc public func offsetInFile() -> Int { return offset }
    @objc public func closeFile() {}
}

// Date formatter over the host strftime.
@objc(NSDateFormatter)
public class NSDateFormatter: NSObject {
    var fmt: String = "yyyy-MM-dd"
    var tzOffset: Int = 0
    var localeIdentifier: String = "en_US"

    // NSDateFormatterStyle raw values: 0 none, 1 short, 2 medium, 3 long, 4 full
    public var dateStyle: Int = 0
    public var timeStyle: Int = 0

    @objc public override init() { super.init() }

    @objc public func setDateStyle(_ s: Int) { dateStyle = s }
    @objc public func dateStyleValue() -> Int { return dateStyle }
    @objc public func setTimeStyle(_ s: Int) { timeStyle = s }
    @objc public func timeStyleValue() -> Int { return timeStyle }

    /// Style-driven format: dateStyle/timeStyle pick an ICU pattern for the
    /// locale (short/medium/long/full), used when no explicit dateFormat was set.
    private func styleFormat() -> String {
        let lang = localeIdentifier.split(whereSeparator: { $0 == "_" || $0 == "-" }).first.map(String.init)?.lowercased() ?? "en"
        var datePat = ""
        switch dateStyle {
        case 1:
            switch lang {
            case "de": datePat = "dd.MM.yy"
            case "fr": datePat = "dd/MM/yy"
            case "ja": datePat = "yy/MM/dd"
            case "zh": datePat = "yy/M/d"
            default: datePat = "M/d/yy"
            }
        case 2:
            switch lang {
            case "de": datePat = "dd.MM.yyyy"
            case "fr": datePat = "d MMM yyyy"
            case "ja": datePat = "yyyy/MM/dd"
            case "zh": datePat = "yyyy年M月d日"
            default: datePat = "MMM d, yyyy"
            }
        case 3:
            switch lang {
            case "de": datePat = "d. MMMM yyyy"
            case "fr": datePat = "d MMMM yyyy"
            case "ja": datePat = "yyyy年M月d日"
            case "zh": datePat = "yyyy年M月d日"
            default: datePat = "MMMM d, yyyy"
            }
        case 4:
            switch lang {
            case "de": datePat = "EEEE, d. MMMM yyyy"
            case "fr": datePat = "EEEE d MMMM yyyy"
            case "ja": datePat = "yyyy年M月d日EEEE"
            case "zh": datePat = "yyyy年M月d日EEEE"
            default: datePat = "EEEE, MMMM d, yyyy"
            }
        default:
            datePat = ""
        }
        var timePat = ""
        switch timeStyle {
        case 1:
            switch lang {
            case "de": timePat = "HH:mm"
            case "fr": timePat = "HH:mm"
            case "ja": timePat = "H:mm"
            default: timePat = "h:mm a"
            }
        case 2:
            switch lang {
            case "de": timePat = "HH:mm:ss"
            case "fr": timePat = "HH:mm:ss"
            case "ja": timePat = "H:mm:ss"
            default: timePat = "h:mm:ss a"
            }
        case 3:
            timePat = "HH:mm:ss z"
        case 4:
            timePat = "HH:mm:ss zzzz"
        default:
            timePat = ""
        }
        if !datePat.isEmpty && !timePat.isEmpty { return datePat + " " + timePat }
        return datePat + timePat
    }

    /// `dateFormatFromTemplate:options:locale:` — reorders the requested fields
    /// into the locale's conventional order.
    @objc public class func dateFormatFromTemplate(_ template: UnsafePointer<CChar>?, options: UInt, locale: UnsafePointer<CChar>?) -> NSString? {
        let t = template == nil ? "" : String(cString: template!)
        let lang = locale == nil ? "en" : (String(cString: locale!).split(whereSeparator: { $0 == "_" || $0 == "-" }).first.map(String.init)?.lowercased() ?? "en")
        let up = t.uppercased()
        // Build from the template's fields, ordered by locale conventions.
        let hasY = up.contains("Y"), hasM = up.contains("M"), hasD = up.contains("D")
        let hasH = up.contains("H"), hasMin = up.contains("M") && (up.contains("MM") || up.contains("HH"))
        let hasS = up.contains("S")
        var datePart = ""
        if hasY || hasM || hasD {
            switch lang {
            case "de": datePart = "dd.MM.yyyy"
            case "fr": datePart = "dd/MM/yyyy"
            case "ja": datePart = "yyyy/MM/dd"
            case "zh": datePart = "yyyy/M/d"
            default: datePart = "M/d/yyyy"
            }
        }
        var timePart = ""
        if hasH || hasS {
            timePart = hasS ? "HH:mm:ss" : "HH:mm"
        }
        _ = hasMin
        if datePart.isEmpty { return NSString(utf8String: timePart) }
        if timePart.isEmpty { return NSString(utf8String: datePart) }
        return NSString(utf8String: datePart + " " + timePart)
    }

    @objc public func setDateFormat(_ f: UnsafePointer<CChar>?) {
        if let f { fmt = String(cString: f); explicitFormat = true }
    }
    private var explicitFormat: Bool = false
    @objc public func dateFormat() -> NSString { return NSString(utf8String: fmt) }

    @objc public func setTimeZoneOffset(_ seconds: Int) { tzOffset = seconds }
    @objc public func timeZoneOffset() -> Int { return tzOffset }
    /// `setTimeZone:` / `timeZoneName` (NSTimeZone-like: identifier + offset).
    private var tzName: String = "GMT"
    @objc public func setTimeZone(_ id: UnsafePointer<CChar>?) {
        guard let id else { return }
        let s = String(cString: id)
        tzName = s
        if s == "UTC" || s == "GMT" { tzOffset = 0; return }
        if s == "America/New_York" { tzOffset = -5 * 3600; return }
        if s == "America/Los_Angeles" { tzOffset = -8 * 3600; return }
        if s == "Europe/Berlin" || s == "Europe/Paris" { tzOffset = 3600; return }
        if s == "Asia/Tokyo" { tzOffset = 9 * 3600; return }
        if s == "Asia/Shanghai" { tzOffset = 8 * 3600; return }
        if s.hasPrefix("GMT+") || s.hasPrefix("GMT-") {
            let neg = s.hasPrefix("GMT-")
            let rest = String(s.dropFirst(4))
            let parts = rest.split(separator: ":")
            let hh = Int(parts[0]) ?? 0
            let mm = parts.count > 1 ? (Int(parts[1]) ?? 0) : 0
            let off = hh * 3600 + mm * 60
            tzOffset = neg ? -off : off
        }
    }
    @objc public func timeZoneName() -> NSString { return NSString(utf8String: tzName) }
    @objc public func setTimeZoneName(_ id: UnsafePointer<CChar>?) { setTimeZone(id) }

    @objc public func setLocaleIdentifier(_ id: UnsafePointer<CChar>?) {
        if let id { localeIdentifier = String(cString: id) }
    }
    @objc public func localeIdentifierString() -> NSString { return NSString(utf8String: localeIdentifier) }

    // Locale tables: language -> (shortMonths, longMonths, shortWeekdays, longWeekdays).
    // Fallback is English; supported locales: en, de, fr, es, ja, zh (zh_CN).
    private static let localeData: [String: ([String], [String], [String], [String])] = [
        "en": (["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
               ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"],
               ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"],
               ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]),
        "de": (["Jan", "Feb", "Mär", "Apr", "Mai", "Jun", "Jul", "Aug", "Sep", "Okt", "Nov", "Dez"],
               ["Januar", "Februar", "März", "April", "Mai", "Juni", "Juli", "August", "September", "Oktober", "November", "Dezember"],
               ["So", "Mo", "Di", "Mi", "Do", "Fr", "Sa"],
               ["Sonntag", "Montag", "Dienstag", "Mittwoch", "Donnerstag", "Freitag", "Samstag"]),
        "fr": (["janv.", "févr.", "mars", "avr.", "mai", "juin", "juil.", "août", "sept.", "oct.", "nov.", "déc."],
               ["janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre"],
               ["dim.", "lun.", "mar.", "mer.", "jeu.", "ven.", "sam."],
               ["dimanche", "lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi"]),
        "es": (["ene", "feb", "mar", "abr", "may", "jun", "jul", "ago", "sep", "oct", "nov", "dic"],
               ["enero", "febrero", "marzo", "abril", "mayo", "junio", "julio", "agosto", "septiembre", "octubre", "noviembre", "diciembre"],
               ["dom", "lun", "mar", "mié", "jue", "vie", "sáb"],
               ["domingo", "lunes", "martes", "miércoles", "jueves", "viernes", "sábado"]),
        "ja": (["1月", "2月", "3月", "4月", "5月", "6月", "7月", "8月", "9月", "10月", "11月", "12月"],
               ["1月", "2月", "3月", "4月", "5月", "6月", "7月", "8月", "9月", "10月", "11月", "12月"],
               ["日", "月", "火", "水", "木", "金", "土"],
               ["日曜日", "月曜日", "火曜日", "水曜日", "木曜日", "金曜日", "土曜日"]),
        "zh": (["1月", "2月", "3月", "4月", "5月", "6月", "7月", "8月", "9月", "10月", "11月", "12月"],
               ["一月", "二月", "三月", "四月", "五月", "六月", "七月", "八月", "九月", "十月", "十一月", "十二月"],
               ["周日", "周一", "周二", "周三", "周四", "周五", "周六"],
               ["星期日", "星期一", "星期二", "星期三", "星期四", "星期五", "星期六"]),
    ]

    private func localeNames() -> ([String], [String], [String], [String]) {
        let lang = localeIdentifier.split(whereSeparator: { $0 == "_" || $0 == "-" }).first.map(String.init)?.lowercased() ?? "en"
        return Self.localeData[lang] ?? Self.localeData["en"]!
    }

    private static func pad(_ v: Int, _ n: Int) -> String {
        var s = String(v)
        while s.count < n { s = "0" + s }
        return s
    }

    /// `stringFromDate:` — formats according to the ICU-style `dateFormat`
    /// (yyyy, yy, MMMM, MMM, MM, M, dd, d, EEEE, EEE, HH, H, mm, m, ss, s,
    /// SSS, a) in the formatter's time zone.
    @objc public func stringFromDate(_ d: NSDate) -> NSString? {
        var raw = [Int32](repeating: 0, count: 7)
        dw_time_components(d.timeIntervalSince1970 + Double(tzOffset), &raw)
        let year = Int(raw[0]), month = Int(raw[1]), day = Int(raw[2])
        let hour = Int(raw[3]), minute = Int(raw[4]), second = Int(raw[5]), wd = Int(raw[6])
        let effective = explicitFormat ? fmt : ((dateStyle != 0 || timeStyle != 0) ? styleFormat() : fmt)
        let chars = Array(effective)
        var out = ""
        var i = 0
        func runLen(_ c: Character) -> Int { var n = 0; while i + n < chars.count && chars[i + n] == c { n += 1 }; return n }
        while i < chars.count {
            let c = chars[i]
            if c == "'" {
                // ICU literal: 'text' ('' = single quote)
                i += 1
                while i < chars.count {
                    if chars[i] == "'" {
                        if i + 1 < chars.count && chars[i + 1] == "'" { out += "'"; i += 2; continue }
                        i += 1; break
                    }
                    out.append(chars[i]); i += 1
                }
                continue
            }
            let n = runLen(c)
            switch c {
            case "y":
                out += n >= 4 ? Self.pad(year, 4) : Self.pad(year % 100, 2)
            case "M":
                let names = self.localeNames()
                if n >= 4 { out += names.1[max(0, min(11, month - 1))] }
                else if n == 3 { out += names.0[max(0, min(11, month - 1))] }
                else if n >= 2 { out += Self.pad(month, 2) }
                else { out += String(month) }
            case "d":
                out += n >= 2 ? Self.pad(day, 2) : String(day)
            case "E":
                let names = self.localeNames()
                out += n >= 4 ? names.3[wd] : names.2[wd]
            case "H":
                out += n >= 2 ? Self.pad(hour, 2) : String(hour)
            case "h":
                let h12 = hour % 12 == 0 ? 12 : hour % 12
                out += n >= 2 ? Self.pad(h12, 2) : String(h12)
            case "m":
                out += n >= 2 ? Self.pad(minute, 2) : String(minute)
            case "s":
                out += n >= 2 ? Self.pad(second, 2) : String(second)
            case "S":
                let frac = Int((d.timeIntervalSince1970 - d.timeIntervalSince1970.rounded(.down)) * 1000.0)
                out += Self.pad(frac, max(3, n))
            case "a":
                out += hour < 12 ? "AM" : "PM"
            case "Z":
                let sign = tzOffset < 0 ? "-" : "+"
                let abs = tzOffset < 0 ? -tzOffset : tzOffset
                let hh = abs / 3600, mm = (abs % 3600) / 60
                if n >= 5 { out += sign + Self.pad(hh, 2) + ":" + Self.pad(mm, 2) }
                else if n >= 3 { out += sign + Self.pad(hh, 2) + Self.pad(mm, 2) }
                else { out += sign + Self.pad(hh, 2) }
            case "z":
                if n >= 4 { out += tzOffset == 0 ? "GMT" : (tzOffset > 0 ? "GMT+" : "GMT-") + String(abs(tzOffset) / 3600) }
                else { out += tzOffset == 0 ? "UTC" : "GMT" }
            case "G":
                out += year < 1 ? "BC" : "AD"
            case "D":
                // day of year (1-based)
                let yStart = dw_epoch_from_civil(Int32(year), 1, 1, 0, 0, 0)
                let doy = Int((d.timeIntervalSince1970 + Double(self.tzOffset) - yStart) / 86400) + 1
                out += Self.pad(doy, max(1, n))
            case "w":
                // week of year (US: week containing Jan 1 is week 1)
                let yStart = dw_epoch_from_civil(Int32(year), 1, 1, 0, 0, 0)
                let doy = Int((d.timeIntervalSince1970 + Double(self.tzOffset) - yStart) / 86400)
                var raw2 = [Int32](repeating: 0, count: 7)
                dw_time_components(yStart, &raw2)
                let jan1wd = Int(raw2[6])
                let week = (doy + jan1wd) / 7 + 1
                out += Self.pad(week, max(1, n))
            case "K":
                let hk = hour % 12
                out += n >= 2 ? Self.pad(hk, 2) : String(hk)
            case "k":
                let hk = hour == 0 ? 24 : hour
                out += n >= 2 ? Self.pad(hk, 2) : String(hk)
            default:
                out += String(repeating: String(c), count: n)
            }
            i += n
        }
        return NSString(utf8String: out)
    }

    /// `date(from:)` — parses a string according to `dateFormat` (numeric
    /// fields yyyy/yy/MM/M/dd/d/HH/H/mm/m/ss/s, plus MMM/MMMM and EEE/EEEE
    /// which are matched and skipped). Returns nil on mismatch.
    @objc(dateFromString:) public func date(from string: NSString) -> NSDate? {
        guard let sp = string.utf8String else { return nil }
        let src = Array(String(cString: sp))
        let effective = explicitFormat ? fmt : ((dateStyle != 0 || timeStyle != 0) ? styleFormat() : fmt)
        let pat = Array(effective)
        var si = 0, pi = 0
        var year = 1970, month = 1, day = 1, hour = 0, minute = 0, second = 0
        func readInt(_ maxDigits: Int) -> Int? {
            var v = 0, got = 0
            while si < src.count && got < maxDigits && src[si].isNumber {
                v = v * 10 + Int(String(src[si]))!; si += 1; got += 1
            }
            return got > 0 ? v : nil
        }
        while pi < pat.count {
            let c = pat[pi]
            if c == "'" {
                pi += 1
                while pi < pat.count {
                    if pat[pi] == "'" {
                        if pi + 1 < pat.count && pat[pi + 1] == "'" {
                            guard si < src.count && src[si] == "'" else { return nil }
                            si += 1; pi += 2; continue
                        }
                        pi += 1; break
                    }
                    guard si < src.count && src[si] == pat[pi] else { return nil }
                    si += 1; pi += 1
                }
                continue
            }
            var n = 0
            while pi + n < pat.count && pat[pi + n] == c { n += 1 }
            switch c {
            case "y":
                guard let v = readInt(n >= 4 ? 4 : 2) else { return nil }
                year = n >= 4 ? v : (v < 70 ? 2000 + v : 1900 + v)
            case "M":
                if n >= 3 {
                    let loc = self.localeNames()
                    let names = n >= 4 ? loc.1 : loc.0
                    var found = 0
                    for (idx, nm) in names.enumerated() {
                        let nc = Array(nm)
                        if si + nc.count <= src.count && Array(src[si..<si + nc.count]) == nc {
                            found = idx + 1; si += nc.count; break
                        }
                    }
                    if found == 0 { return nil }
                    month = found
                } else {
                    guard let v = readInt(2), v >= 1 && v <= 12 else { return nil }
                    month = v
                }
            case "d":
                guard let v = readInt(2), v >= 1 && v <= 31 else { return nil }
                day = v
            case "E":
                let loc = self.localeNames()
                let names = n >= 4 ? loc.3 : loc.2
                var matched = false
                for nm in names {
                    let nc = Array(nm)
                    if si + nc.count <= src.count && Array(src[si..<si + nc.count]) == nc { si += nc.count; matched = true; break }
                }
                if !matched { return nil }
            case "H", "h":
                guard let v = readInt(2) else { return nil }
                hour = v
            case "m":
                guard let v = readInt(2) else { return nil }
                minute = v
            case "s":
                guard let v = readInt(2) else { return nil }
                second = v
            case "Z", "z":
                // timezone designator: Z, +HH, +HHMM, +HH:MM, UTC/GMT
                if si < src.count && (src[si] == "Z" || src[si] == "z") {
                    si += 1
                } else if si + 1 < src.count && (src[si] == "+" || src[si] == "-") {
                    let sign = src[si] == "-" ? -1 : 1
                    si += 1
                    var digits = ""
                    while si < src.count && (src[si].isNumber || src[si] == ":") && digits.filter({ $0 != ":" }).count < 4 {
                        if src[si] != ":" { digits.append(src[si]) }
                        si += 1
                    }
                    if digits.count >= 2 {
                        let hh = Int(digits.prefix(2)) ?? 0
                        let mm = digits.count >= 4 ? (Int(digits.dropFirst(2).prefix(2)) ?? 0) : 0
                        tzOffset = sign * (hh * 3600 + mm * 60)
                    }
                } else if si + 3 <= src.count {
                    let t = String(src[si..<si + 3]).uppercased()
                    if t == "UTC" || t == "GMT" { si += 3; tzOffset = 0 } else { return nil }
                } else { return nil }
            case "G":
                if si + 2 <= src.count {
                    let g = String(src[si..<si + 2]).uppercased()
                    if g == "AD" || g == "BC" { si += 2 } else { return nil }
                } else { return nil }
            case "D":
                guard let _ = readInt(3) else { return nil }
            case "w":
                guard let _ = readInt(2) else { return nil }
            case "K", "k":
                guard let v = readInt(2) else { return nil }
                hour = (c == "k" && v == 24) ? 0 : v
            case "a":
                if si + 2 <= src.count {
                    let ap = String(src[si..<si + 2]).uppercased()
                    if ap == "PM" && hour < 12 { hour += 12 }
                    if ap == "AM" && hour == 12 { hour = 0 }
                    si += 2
                }
            default:
                // literal separator: must match input (allow whitespace runs)
                if c == " " {
                    while si < src.count && src[si] == " " { si += 1 }
                } else {
                    guard si < src.count && src[si] == c else { return nil }
                    si += 1
                }
            }
            pi += n
        }
        guard si == src.count else { return nil }
        let t = dw_epoch_from_civil(Int32(year), Int32(month), Int32(day), Int32(hour), Int32(minute), Int32(second))
        return NSDate(timeIntervalSince1970: t - Double(tzOffset))
    }
}

// Parse an integer from the NSString value stored under `key` in a CFDictionary.
@_cdecl("dw_foundation_json_dict_strfield")
public func dw_foundation_json_dict_strfield(_ d: UnsafeRawPointer?, _ key: UnsafePointer<CChar>?) -> Int64 {
    let s = dw_foundation_json_dict_str(d, key)
    if let s { return Int64(NSString(utf8String: s).intValue) }
    return 0
}

// ---- Mutable collections, set, enumerator, UUID, index path, bundle ----

@objc(NSMutableArray)
public class NSMutableArray: NSArray {
    @objc public override init() { super.init() }
    @objc public override class func arrayC() -> NSArray { return NSMutableArray() }
    @objc public override class func arrayWithCapacityC(_ n: Int) -> NSArray { return NSMutableArray() }
    @objc public override init?(coder: NSCoder) { super.init(coder: coder) }
    public override subscript(idx: Int) -> Any {
        get { return objectAt(idx) as Any }
        set { }
    }
    public convenience init(objects: UnsafePointer<AnyObject>, count cnt: Int) { self.init(coder: NSCoder())! }
    public convenience init?(contentsOfURL url: URL) { self.init(coder: NSCoder()) }
}

@objc(NSMutableDictionary)
public class NSMutableDictionary: NSDictionary {
    @objc public override init() { super.init() }
    @objc(dictionary) public class func dictionaryC() -> NSMutableDictionary { return NSMutableDictionary() }
    @objc(dictionaryWithCapacity:) public class func dictionaryWithCapacityC(_ n: Int) -> NSMutableDictionary { return NSMutableDictionary() }
    @objc public override init?(coder: NSCoder) { super.init(coder: coder) }
    public convenience init?(contentsOfURL url: URL) { self.init(coder: NSCoder()) }
}

@objc(NSMutableData)
public class NSMutableData: NSData {
    @objc public init() {
        super.init(bytes: nil, count: 0)
    }
    @objc public override var length: Int {
        get { CFDataGetLength(cf) }
        set {
            let oldLen = CFDataGetLength(cf)
            if newValue <= oldLen {
                if newValue == 0 { setCF(CFDataCreate(nil, nil, 0)); return }
                setCF(CFDataCreate(nil, CFDataGetBytePtr(cf), newValue))
                return
            }
            let buf = dw_malloc(newValue)
            if oldLen > 0 { _ = dw_memcpy(buf, UnsafeRawPointer(CFDataGetBytePtr(cf)), oldLen) }
            if newValue > oldLen {
                let p = buf!.assumingMemoryBound(to: UInt8.self)
                for i in oldLen..<newValue { p[i] = 0 }
            }
            setCF(CFDataCreate(nil, buf?.assumingMemoryBound(to: UInt8.self), newValue))
            dw_free_raw(buf)
        }
    }
    @objc public func appendBytes(_ bytes: UnsafePointer<UInt8>?, length: Int) {
        let oldLen = CFDataGetLength(cf)
        let newLen = oldLen + length
        let buf = dw_malloc(newLen)
        if oldLen > 0 { _ = dw_memcpy(buf, UnsafeRawPointer(CFDataGetBytePtr(cf)), oldLen) }
        if length > 0 { _ = dw_memcpy(buf?.advanced(by: oldLen), UnsafeRawPointer(bytes), length) }
        let ncf = CFDataCreate(nil, buf?.assumingMemoryBound(to: UInt8.self), newLen)
        dw_free_raw(buf)
        setCF(ncf)
    }
    override func setCF(_ p: UnsafeRawPointer?) {
        if let old = cf { CFRelease(old) }
        cf = p
    }
}

@objc(NSSet)
public class NSSet: NSObject {
    var items: [NSObject] = []
    @objc public init?(coder: NSCoder) { super.init(); return nil }
    public convenience init(objects: UnsafePointer<AnyObject>, count cnt: Int) { self.init() }
    @objc public override init() { super.init() }
    @objc public class func setWithArray(_ a: NSArray) -> NSSet {
        let s = NSSet()
        let n = a.count()
        for i in 0..<n { if let o = a.objectAt(i) { s.add(o) } }
        return s
    }
    @objc(setWithObject:) public class func setWithObject(_ o: NSObject) -> NSSet {
        let s = NSSet()
        s.add(o)
        return s
    }
    @objc(set) public class func setC() -> NSSet { return NSSet() }
    @objc(setWithObjects:) public class func setWithObjects(_ first: NSObject) -> NSSet {
        let s = NSSet(); s.add(first); return s
    }
    @objc public func add(_ o: NSObject) {
        let key = NSSet.keyOf(o)
        for x in items { if NSSet.keyOf(x) == key { return } }
        items.append(o)
    }
    @objc(addObject:) public func addObject(_ o: NSObject) { add(o) }
    @objc(removeObject:) public func removeObject(_ o: NSObject) {
        let key = NSSet.keyOf(o)
        items.removeAll { NSSet.keyOf($0) == key }
    }
    static func keyOf(_ o: NSObject) -> String {
        let raw = UnsafeRawPointer(Unmanaged.passUnretained(o).toOpaque())
        if dw_objc_isKindOf(raw, "NSString") { return "s:" + String(cString: (o as! NSString).utf8String!) }
        if dw_objc_isKindOf(raw, "NSNumber") { return "n:" + String((o as! NSNumber).intValue) }
        return "p:\(Unmanaged.passUnretained(o).toOpaque())"
    }
    @objc public func count() -> Int { return items.count }
    @objc public func contains(_ o: NSObject) -> Int32 {
        let key = NSSet.keyOf(o)
        for x in items { if NSSet.keyOf(x) == key { return 1 } }
        return 0
    }
    @objc public func objectAt(_ i: Int) -> NSObject? {
        if i >= 0 && i < items.count { return items[i] }
        return nil
    }
}

@objc(NSMutableSet)
public class NSMutableSet: NSSet {
    @objc public override init() { super.init() }
    @objc public override init?(coder: NSCoder) { super.init(coder: coder) }
    public convenience init(objects: UnsafePointer<AnyObject>, count cnt: Int) { self.init(coder: NSCoder())! }
}

@objc(NSEnumerator)
public class NSEnumerator: NSObject {
    var items: [NSObject] = []
    var idx = 0
    @objc public override init() { super.init() }
    @objc public func nextObject() -> NSObject? {
        if idx < items.count { let o = items[idx]; idx += 1; return o }
        return nil
    }
}

@objc(NSUUID)
public class NSUUID: NSObject {
    var bytes: [UInt8] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
    @objc public override init() {
        super.init()
        // Deterministic-but-unique bytes from the clock and a counter.
        let t = UInt64(CFAbsoluteTimeGetCurrent() * 1_000_000.0)
        var x = t ^ 0x9e3779b97f4a7c15
        for i in 0..<16 {
            x = x &* 6364136223846793005 &+ 1442695040888963407
            bytes[i] = UInt8(truncatingIfNeeded: x >> 33)
        }
        bytes[6] = (bytes[6] & 0x0f) | 0x40
        bytes[8] = (bytes[8] & 0x3f) | 0x80
    }
    @objc public var uuidString: String {
        var s = ""
        for i in 0..<16 {
            if i == 4 || i == 6 || i == 8 || i == 10 { s += "-" }
            let hex = Array("0123456789abcdef".utf8)
            s.append(Character(UnicodeScalar(hex[Int(bytes[i] >> 4)])))
            s.append(Character(UnicodeScalar(hex[Int(bytes[i] & 0x0f)])))
        }
        return s
    }
    public func getBytes(_ out: UnsafeMutablePointer<UInt8>) {
        for i in 0..<16 { out[i] = bytes[i] }
    }
    @objc(getBytes:length:) public func getBytesObjC(_ out: UnsafeMutablePointer<UInt8>?, _ len: Int) -> Int32 {
        if let out { for i in 0..<min(16, len) { out[i] = bytes[i] } }
        return 16
    }
    public init(uuidBytes: [UInt8]) {
        super.init()
        if uuidBytes.count == 16 { bytes = uuidBytes }
    }
    @objc public class func UUIDWithUUIDString(_ s: NSString?) -> NSUUID? {
        return NSUUID(uuidString: s)
    }
}

@objc(NSIndexPath)
public class NSIndexPath: NSObject {
    var indexes: [Int] = []
    @objc public override init() { super.init() }
    @objc public class func indexPathWithIndex(_ i: Int) -> NSIndexPath {
        let p = NSIndexPath(); p.indexes = [i]; return p
    }
    @objc public class func indexPathWithIndexes(_ i: Int, _ j: Int) -> NSIndexPath {
        let p = NSIndexPath(); p.indexes = [i, j]; return p
    }
    @objc public class func indexPathWithIndexes2(_ indexes: NSArray) -> NSIndexPath {
        let p = NSIndexPath()
        var out: [Int] = []
        for i in 0..<indexes.count() {
            if let n = indexes.objectAt(i), dw_objc_isKindOf(UnsafeRawPointer(Unmanaged.passUnretained(n).toOpaque()), "NSNumber") {
                out.append(Int((n as! NSNumber).intValue))
            }
        }
        p.indexes = out
        return p
    }
    @objc public func indexAt(_ pos: Int) -> Int { return pos < indexes.count ? indexes[pos] : 0 }
    @objc public var length: Int { return indexes.count }
    @objc public func appendingIndex(_ i: Int) -> NSIndexPath {
        let p = NSIndexPath(); p.indexes = indexes + [i]; return p
    }
}

// NSBundle is declared as an ObjC class in the Clang Foundation module
// (mangling So8NSBundleC, matching Apple ABI); the runtime provides the class
// object and these extensions compile to categories on it. Stored paths are
// kept in a side table keyed by the object pointer (categories cannot add
// ivars).
nonisolated(unsafe) private var _nsbPaths: [UInt: String] = [:]
nonisolated(unsafe) private var _nsbMain: NSBundle? = nil

@inline(__always) private func _nsbKey(_ b: NSBundle) -> UInt {
    return UInt(bitPattern: UnsafeRawPointer(Unmanaged.passUnretained(b).toOpaque()))
}

// P21: .app bundle layout helpers (kept in extensions so the NSBundle class
// layout stays ABI-compatible with prebuilt binaries).
extension NSBundle {
    @objc(mainBundle) public class func mainBundle() -> NSBundle {
        if let m = _nsbMain { return m }
        let m = NSBundle(path: "/")
        _nsbMain = m
        return m
    }
    @objc(bundleForClass:) public class func bundleForClass(_ cls: AnyClass) -> NSBundle {
        return mainBundle()
    }
    @objc(bundleWithPath:) public class func bundleWithPath(_ path: NSString) -> NSBundle? {
        return NSBundle(path: String(cString: path.utf8String!))
    }
    @objc(bundleWithURL:) public class func bundleWithURL(_ url: NSURL) -> NSBundle? {
        return NSBundle(path: url.path ?? "/")
    }
    @objc public var bundlePath: String { return _rootPath }
    @objc public var resourcePath: String? { return _resourcesPath }
    @objc(bundlePathCString) public func bundlePathCString() -> UnsafePointer<CChar>? { return UnsafePointer(dw_strdup(_rootPath)!) }
    @objc(resourcePathCString) public func resourcePathCString() -> UnsafePointer<CChar>? { return UnsafePointer(dw_strdup(_resourcesPath)!) }
    @objc(pathForResource:) public func pathForResource(_ name: NSString) -> UnsafePointer<CChar>? {
        let p = _resourcesPath + "/" + String(cString: name.utf8String!)
        return UnsafePointer(dw_strdup(p)!)
    }
    @objc(pathForResource:ofType:)
    public func pathForResource(_ name: NSString, ofType ext: NSString?) -> UnsafePointer<CChar>? {
        let nm = String(cString: name.utf8String!)
        var suffix = nm
        if let ext, let e = ext.utf8String { suffix += "." + String(cString: e) }
        for base in [_resourcesPath, _rootPath, _contentsPath] {
            let full = base + "/" + suffix
            if full.withCString({ dw_fs_exists($0) }) != 0 { return UnsafePointer(dw_strdup(full)!) }
        }
        return nil
    }
    public convenience init(path: String) {
        self.init()
        _nsbPaths[_nsbKey(self)] = path
    }
    public convenience init(path: UnsafePointer<CChar>) {
        self.init()
        _nsbPaths[_nsbKey(self)] = String(cString: path)
    }
    /// Bundle root: `.../Foo.app` for an app-bundle executable
    /// (`.../Foo.app/Contents/MacOS/Foo`), else the configured path.
    public var _rootPath: String {
        let stored = _nsbPaths[_nsbKey(self)] ?? "/"
        if stored != "/" { return stored }
        // App-bundle executable: the runner exports the guest executable path
        // in DW_GUEST_EXE (argv[0] is the runner itself).
        var exe = ""
        if let g = dw_getenv_c("DW_GUEST_EXE") { exe = String(cString: g) }
        if exe.isEmpty { exe = dw_argv(0).map { String(cString: $0) } ?? "" }
        if let r = exe.range(of: "/Contents/MacOS/") {
            return String(exe[..<r.lowerBound])
        }
        return stored
    }
    public var _contentsPath: String { return _rootPath + "/Contents" }
    public var _resourcesPath: String {
        let r = _contentsPath + "/Resources"
        if r.withCString({ dw_fs_exists($0) }) != 0 { return r }
        return _rootPath
    }
    /// Path to the bundle Info.plist (Contents/Info.plist), if present.
    public var _infoPlistPath: String? {
        let p = _contentsPath + "/Info.plist"
        return p.withCString({ dw_fs_exists($0) }) != 0 ? p : nil
    }
    public func _loadInfoPlist() -> NSDictionary? {
        guard let p = _infoPlistPath, let d = NSData(contentsOfFile: p) else { return nil }
        return NSPropertyListSerialization.propertyList(with: d, options: 0, format: nil, error: nil) as? NSDictionary
    }
}

// ---- Swift value-type Foundation equivalents (swift-foundation style) ----

/// `Date` — value type wrapping a Unix time interval (like swift-foundation's
/// `Date` value). Bridges to NSDate for ObjC interop.
public struct Date: Comparable, Equatable, Hashable, Codable, Sendable {
    public var timeIntervalSince1970: Double
    public init(timeIntervalSince1970: Double) { self.timeIntervalSince1970 = timeIntervalSince1970 }
    public init() { self.timeIntervalSince1970 = dw_time_interval_since_1970() }
    public init(timeIntervalSinceReferenceDate ti: TimeInterval) { self.timeIntervalSince1970 = ti + 978307200.0 }
    public init(timeIntervalSinceNow: Double) { self.timeIntervalSince1970 = dw_time_interval_since_1970() + timeIntervalSinceNow }
    public var timeIntervalSinceReferenceDate: Double { timeIntervalSince1970 - 978307200.0 }
    public var timeIntervalSinceNow: Double { timeIntervalSince1970 - dw_time_interval_since_1970() }
    public static let distantPast = Date(timeIntervalSince1970: -63114076800.0)
    public static let distantFuture = Date(timeIntervalSince1970: 63114076800.0)
    public static var now: Date { Date() }
    public static func < (a: Date, b: Date) -> Bool { a.timeIntervalSince1970 < b.timeIntervalSince1970 }
    public static func == (a: Date, b: Date) -> Bool { a.timeIntervalSince1970 == b.timeIntervalSince1970 }
    public static func + (a: Date, b: Double) -> Date { Date(timeIntervalSince1970: a.timeIntervalSince1970 + b) }
    public static func - (a: Date, b: Double) -> Date { Date(timeIntervalSince1970: a.timeIntervalSince1970 - b) }
    public static func - (a: Date, b: Date) -> Double { a.timeIntervalSince1970 - b.timeIntervalSince1970 }
    public func addingTimeInterval(_ timeInterval: TimeInterval) -> Date { Date(timeIntervalSince1970: timeIntervalSince1970 + timeInterval) }
    public mutating func addTimeInterval(_ timeInterval: TimeInterval) { timeIntervalSince1970 += timeInterval }
    public func timeIntervalSince(_ date: Date) -> TimeInterval { timeIntervalSince1970 - date.timeIntervalSince1970 }
    public var nsDate: NSDate { NSDate(timeIntervalSince1970: timeIntervalSince1970) }
    public init(_ ns: NSDate) { self.timeIntervalSince1970 = ns.timeIntervalSince1970 }
    public func hash(into hasher: inout Hasher) { hasher.combine(timeIntervalSince1970) }
    public init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        self.timeIntervalSince1970 = try c.decode(Double.self)
    }
    public func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        try c.encode(timeIntervalSince1970)
    }
}

/// `UUID` — value type wrapping 16 bytes (bridges to NSUUID).
public struct UUID: Hashable, Equatable, CustomStringConvertible, Sendable {
    public var uuid: (UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8)
    public init() {
        let n = NSUUID()
        var b = [UInt8](repeating: 0, count: 16)
        _ = n.getBytes(&b)
        self.uuid = (b[0], b[1], b[2], b[3], b[4], b[5], b[6], b[7], b[8], b[9], b[10], b[11], b[12], b[13], b[14], b[15])
    }
    public init?(uuidString string: __shared String) {
        let raw = Array(string.utf8).filter { $0 != 45 }
        if raw.count != 32 { return nil }
        var out: [UInt8] = []
        var i = 0
        func hv(_ c: UInt8) -> UInt8? {
            if c >= 48 && c <= 57 { return c - 48 }
            if c >= 97 && c <= 102 { return c - 97 + 10 }
            if c >= 65 && c <= 70 { return c - 65 + 10 }
            return nil
        }
        while i < 32 {
            guard let a = hv(raw[i]), let b = hv(raw[i + 1]) else { return nil }
            out.append(a << 4 | b); i += 2
        }
        self.uuid = (out[0], out[1], out[2], out[3], out[4], out[5], out[6], out[7], out[8], out[9], out[10], out[11], out[12], out[13], out[14], out[15])
    }
    public var uuidString: String {
        return NSUUID().uuidString
    }
    public var description: String { return uuidString }
    public var debugDescription: String { return uuidString }
    public func hash(into hasher: inout Hasher) {
        withUnsafeBytes(of: uuid) { hasher.combine(bytes: $0) }
    }
    public static func == (a: UUID, b: UUID) -> Bool {
        withUnsafeBytes(of: a.uuid) { ab in
            withUnsafeBytes(of: b.uuid) { bb in
                for i in 0..<16 where ab[i] != bb[i] { return false }
                return true
            }
        }
    }
}

/// `Data` — value type byte buffer wrapping NSData.
public struct Data: Equatable, RandomAccessCollection, MutableCollection, RangeReplaceableCollection {
    public typealias Index = Int
    public typealias Indices = Range<Int>
    public typealias Element = UInt8
    public typealias Regions = CollectionOfOne<Data>
    public typealias SubSequence = Data
    public var ns: NSData
    /// Apple's `@frozen Data` occupies 2 words in the arm64/x86_64 ABI
    /// (its internal `_Representation` enum).  Our first word is the NSData
    /// reference; keep the second word so callers compiled against Apple's
    /// module (size 16) pass values with the same calling convention.
    @usableFromInline internal var _abiPad: UInt64 = 0
    public init() { self.ns = NSData(bytes: nil, count: 0) }
    public init(_ ns: NSData) { self.ns = ns }
    public init(count: Int) {
        let b = [UInt8](repeating: 0, count: count)
        self.ns = NSData(bytes: b, count: count)
    }
    public init<S: Sequence>(_ elements: S) where S.Element == UInt8 {
        let b = Array(elements)
        self.ns = NSData(bytes: b, count: b.count)
    }
    public init(repeating repeatedValue: UInt8, count: Int) {
        let b = [UInt8](repeating: repeatedValue, count: count)
        self.ns = NSData(bytes: b, count: b.count)
    }
    public struct Iterator: IteratorProtocol, Sendable {
        public typealias Element = UInt8
        private var data: Data
        private var idx: Int
        internal init(_ data: Data, at loc: Int) {
            self.data = data
            self.idx = loc
        }
        public mutating func next() -> UInt8? {
            if idx >= data.endIndex { return nil }
            let v = data[idx]
            idx += 1
            return v
        }
    }
    public func makeIterator() -> Data.Iterator {
        return Iterator(self, at: startIndex)
    }
    public var count: Int { ns.length }
    public var startIndex: Int { 0 }
    public var endIndex: Int { ns.length }
    public var bytes: [UInt8] {
        let n = ns.length
        if n == 0 { return [] }
        let p = ns.bytes()!
        return (0..<n).map { p[$0] }
    }
    public subscript(position: Int) -> UInt8 {
        get {
            let p = ns.bytes()!
            return p[position]
        }
        set {
            var b = bytes
            b[position] = newValue
            ns = NSData(bytes: b, count: b.count)
        }
    }
    public subscript(bounds: Range<Int>) -> Data {
        get { return subdata(in: bounds) }
        set {
            var b = bytes
            b.replaceSubrange(bounds, with: newValue.bytes)
            ns = NSData(bytes: b, count: b.count)
        }
    }
    public subscript<R>(rangeExpression: R) -> Data where R : RangeExpression, R.Bound : FixedWidthInteger {
        get { fatalError() }
        set { fatalError() }
    }
    public mutating func replaceSubrange<ByteCollection: Collection>(_ subrange: Range<Data.Index>, with newElements: ByteCollection) where ByteCollection.Element == UInt8 {
        var b = bytes
        b.replaceSubrange(subrange, with: newElements)
        ns = NSData(bytes: b, count: b.count)
    }
    public mutating func append(_ other: Data) {
        let old = ns
        let nd = NSMutableData()
        nd.appendBytes(old.bytes(), length: old.length)
        nd.appendBytes(other.ns.bytes(), length: other.ns.length)
        ns = nd
    }
    public mutating func append(contentsOf bytes: [UInt8]) {
        let nd = NSMutableData()
        nd.appendBytes(ns.bytes(), length: ns.length)
        nd.appendBytes(bytes, length: bytes.count)
        ns = nd
    }
    public mutating func append<S: Sequence>(contentsOf elements: S) where S.Element == UInt8 {
        let nd = NSMutableData()
        nd.appendBytes(ns.bytes(), length: ns.length)
        let arr = Array(elements)
        nd.appendBytes(arr, length: arr.count)
        ns = nd
    }
    public static func == (a: Data, b: Data) -> Bool {
        if a.count != b.count { return false }
        if a.count == 0 { return true }
        let pa = a.ns.bytes()!, pb = b.ns.bytes()!
        for i in 0..<a.count { if pa[i] != pb[i] { return false } }
        return true
    }
    public func hash(into hasher: inout Hasher) {
        for b in bytes { hasher.combine(b) }
    }
    public var hashValue: Int {
        var h = Hasher()
        hash(into: &h)
        return h.finalize()
    }
}

/// `URL` — value type wrapper over NSURL.
public struct URL: Equatable, Hashable, Codable {
    public var ns: NSURL
    public init(fileURLWithPath path: __shared String) {
        self.ns = path.withCString { p in NSURL(filePath: p) }
    }
    public init(fileURLWithPath path: __shared String, isDirectory: Bool) {
        var p = path
        if isDirectory && !p.hasSuffix("/") { p += "/" }
        self.ns = p.withCString { c in NSURL(filePath: c) }
    }
    public init(_ ns: NSURL) { self.ns = ns }
    public init?(string: __shared String) {
        let s = string.withCString { p in CFStringCreateWithCString(nil, p, 0x08000100) }
        let u = CFURLCreateWithString(nil, s, nil)
        if let s { CFRelease(s) }
        guard let u else { return nil }
        self.ns = NSURL(rawCF: u)
    }
    public init?(string: __shared String, relativeTo url: URL?) {
        let s = string.withCString { p in CFStringCreateWithCString(nil, p, 0x08000100) }
        let u = CFURLCreateWithString(nil, s, url?.ns.cf)
        if let s { CFRelease(s) }
        guard let u else { return nil }
        self.ns = NSURL(rawCF: u)
    }
    public var path: String { ns.path ?? "" }
    public var lastPathComponent: String { ns.lastPathComponent ?? "" }
    public var pathExtension: String { ns.pathExtension ?? "" }
    public var absoluteString: String { ns.absoluteString ?? "" }
    public var relativePath: String { return path }
    public var isFileURL: Bool { return scheme == nil || scheme == "file" }
    private func authorityPart() -> String? {
        let s = absoluteString
        let chars = Array(s)
        var i = 0
        while i + 2 < chars.count {
            if chars[i] == ":" && chars[i + 1] == "/" && chars[i + 2] == "/" {
                i += 3
                var out = ""
                while i < chars.count && chars[i] != "/" && chars[i] != "?" && chars[i] != "#" {
                    out.append(chars[i]); i += 1
                }
                return out
            }
            i += 1
        }
        return nil
    }
    public var host: String? {
        guard let auth0 = authorityPart() else { return nil }
        var auth = auth0
        if let at = auth.lastIndex(of: "@") { auth = String(auth[auth.index(after: at)...]) }
        if let c = auth.lastIndex(of: ":") { return String(auth[..<c]) }
        return auth.isEmpty ? nil : auth
    }
    public var port: Int? {
        guard let auth0 = authorityPart() else { return nil }
        var auth = auth0
        if let at = auth.lastIndex(of: "@") { auth = String(auth[auth.index(after: at)...]) }
        if let c = auth.lastIndex(of: ":") { return Int(String(auth[auth.index(after: c)...])) }
        return nil
    }
    private func userinfoPart() -> String? {
        guard let auth0 = authorityPart() else { return nil }
        guard let at = auth0.lastIndex(of: "@") else { return nil }
        return String(auth0[auth0.startIndex..<at])
    }
    public var user: String? {
        guard let ui = userinfoPart() else { return nil }
        if let c = ui.firstIndex(of: ":") { return String(ui[ui.startIndex..<c]) }
        return ui
    }
    public var password: String? {
        guard let ui = userinfoPart() else { return nil }
        guard let c = ui.firstIndex(of: ":") else { return nil }
        return String(ui[ui.index(after: c)...])
    }
    public var hasDirectoryPath: Bool { return path.hasSuffix("/") }
    public func appendingPathComponent(_ pathComponent: String) -> URL {
        return URL(pathComponent.withCString { p in ns.appendingPathComponent(p) })
    }
    public func appendingPathComponent(_ pathComponent: String, isDirectory: Bool) -> URL {
        let base = appendingPathComponent(pathComponent)
        if isDirectory && !base.path.hasSuffix("/") {
            return URL(fileURLWithPath: base.path + "/")
        }
        return base
    }
    public func appendingPathExtension(_ pathExtension: String) -> URL {
        return URL(fileURLWithPath: path + "." + pathExtension)
    }
    public func deletingLastPathComponent() -> URL {
        return URL(ns.URLByDeletingLastPathComponent())
    }
    public func deletingPathExtension() -> URL {
        var p = path
        if let dot = p.lastIndex(of: "."), let slash = p.lastIndex(of: "/"), dot > slash {
            p = String(p[..<dot])
        }
        return URL(fileURLWithPath: p)
    }
    public var pathComponents: [String] {
        let arr = ns.pathComponentsArray()
        var out: [String] = []
        for i in 0..<arr.count() { if let s = arr.stringAt(i)?.utf8String { out.append(String(cString: s)) } }
        return out
    }
    public var standardizedFileURL: URL { return URL(ns.standardizedURL()) }
    public var standardized: URL { return URL(ns.standardizedURL()) }
    public func resolvingSymlinksInPath() -> URL { return URL(ns.resolvingSymlinksInPathURL()) }
    public var query: String? { return ns.query }
    public var fragment: String? { return ns.fragment }
    public var scheme: String? { return ns.schemeString().flatMap { $0.utf8String.map { String(cString: $0) } } }
    public func checkResourceIsReachable() throws -> Bool { return true }
    public var resourceValues: URLResourceValues { return URLResourceValues() }
    public static func == (a: URL, b: URL) -> Bool { a.absoluteString == b.absoluteString }
    public func hash(into hasher: inout Hasher) { hasher.combine(absoluteString) }
    public init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        let s = try c.decode(String.self)
        self = URL(fileURLWithPath: s)
    }
    public func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        try c.encode(path)
    }
}

public struct URLResourceValues {
    public init() {}
    public var isDirectory: Bool? { return nil }
    public var fileSize: Int? { return nil }
    public var contentModificationDate: Date? { return nil }
    public var name: String? { return nil }
    public var path: String? { return nil }
}

// ---- NSThread / NSException / NSCharacterSet (minimal) ----

@objc(NSThread)
public class NSThread: NSObject {
    @objc public class func isMainThread() -> Int32 { return 1 }
    @objc public class func currentThread() -> NSThread { return NSThread() }
    @objc public func isMain() -> Int32 { return 1 }
    @objc public class func sleepForTimeInterval(_ s: Double) {
        // Busy-wait via the run loop (single-threaded Phase 1).
        _ = CFRunLoopRunInMode(nil, s, 0)
    }
}

@objc(NSException)
public class NSException: NSObject {
    var nameStr: UnsafePointer<CChar>
    var reasonStr: UnsafePointer<CChar>
    @objc public init(name: UnsafePointer<CChar>?, reason: UnsafePointer<CChar>?) {
        let defName = "NSException".withCString { dw_strdup($0)! }
        let defReason = "".withCString { dw_strdup($0)! }
        nameStr = name == nil ? UnsafePointer(defName) : name!
        reasonStr = reason == nil ? UnsafePointer(defReason) : reason!
        super.init()
    }
    public var name: NSExceptionName { return NSExceptionName(rawValue: String(cString: nameStr)) }
    @objc public var reason: String? { return reasonStr == nil ? nil : String(cString: reasonStr) }
    @objc public func nameCString() -> UnsafePointer<CChar>? { return nameStr }
    @objc public func reasonCString() -> UnsafePointer<CChar>? { return reasonStr }
}

@objc(NSCharacterSet)
public class NSCharacterSet: NSObject {
    private static let _digits: NSCharacterSet? = NSCharacterSet(kind: 1)
    private static let _letters: NSCharacterSet? = NSCharacterSet(kind: 2)
    private static let _alphanumerics: NSCharacterSet? = NSCharacterSet(kind: 3)
    private static let _whitespace: NSCharacterSet? = NSCharacterSet(kind: 4)
    var kind: Int32 = 0
    init(kind: Int32) { self.kind = kind; super.init() }
    @objc public class func decimalDigitCharacterSet() -> NSCharacterSet { return _digits! }
    @objc public class func letterCharacterSet() -> NSCharacterSet { return _letters! }
    @objc public class func alphanumericCharacterSet() -> NSCharacterSet { return _alphanumerics! }
    @objc public class func whitespaceCharacterSet() -> NSCharacterSet { return _whitespace! }
    @objc public class func urlHostAllowedCharacterSet() -> NSCharacterSet { return NSCharacterSet(kind: 5) }
    @objc public class func urlPathAllowedCharacterSet() -> NSCharacterSet { return NSCharacterSet(kind: 6) }
    @objc public class func urlQueryAllowedCharacterSet() -> NSCharacterSet { return NSCharacterSet(kind: 7) }
    @objc public class func urlFragmentAllowedCharacterSet() -> NSCharacterSet { return NSCharacterSet(kind: 7) }
    @objc public class func newlineCharacterSet() -> NSCharacterSet { return NSCharacterSet(kind: 8) }
    @objc public class func punctuationCharacterSet() -> NSCharacterSet { return NSCharacterSet(kind: 9) }
    @objc public class func uppercaseLetterCharacterSet() -> NSCharacterSet { return NSCharacterSet(kind: 10) }
    @objc public class func lowercaseLetterCharacterSet() -> NSCharacterSet { return NSCharacterSet(kind: 11) }
    @objc public func contains(_ c: UInt8) -> Int32 {
        switch kind {
        case 1: return (c >= 48 && c <= 57) ? 1 : 0
        case 2: return ((c >= 65 && c <= 90) || (c >= 97 && c <= 122)) ? 1 : 0
        case 3: return ((c >= 48 && c <= 57) || (c >= 65 && c <= 90) || (c >= 97 && c <= 122)) ? 1 : 0
        case 4: return (c == 32 || c == 9 || c == 10 || c == 13) ? 1 : 0
        case 5: // host: alnum + - . _ ~
            return ((c >= 48 && c <= 57) || (c >= 65 && c <= 90) || (c >= 97 && c <= 122) || c == 45 || c == 46 || c == 95 || c == 126) ? 1 : 0
        case 6: // path: unreserved + sub-delims + : @ / % + - . _ ~
            if (c >= 48 && c <= 57) || (c >= 65 && c <= 90) || (c >= 97 && c <= 122) { return 1 }
            let extra: [UInt8] = [45, 46, 95, 126, 33, 36, 38, 39, 40, 41, 42, 43, 44, 59, 61, 58, 64, 47, 37]
            return extra.contains(c) ? 1 : 0
        case 7: // query/fragment: unreserved + sub-delims + : @ / ? %
            if (c >= 48 && c <= 57) || (c >= 65 && c <= 90) || (c >= 97 && c <= 122) { return 1 }
            let extra: [UInt8] = [45, 46, 95, 126, 33, 36, 38, 39, 40, 41, 42, 43, 44, 59, 61, 58, 64, 47, 63, 37]
            return extra.contains(c) ? 1 : 0
        case 8: return (c == 10 || c == 13) ? 1 : 0
        case 9: return ((c >= 33 && c <= 47) || (c >= 58 && c <= 64) || (c >= 91 && c <= 96) || (c >= 123 && c <= 126)) ? 1 : 0
        case 10: return (c >= 65 && c <= 90) ? 1 : 0
        case 11: return (c >= 97 && c <= 122) ? 1 : 0
        default: return 0
        }
    }
}

// ---- NSNumberFormatter / NSDecimalNumber (minimal) ----


/// Parse a decimal number string ("-123.45", "1e-3") without relying on
/// Double(String) (which needs locale-aware runtime support).
func _dwParseDouble(_ str: String) -> Double? {
    let chars = Array(str)
    var i = 0
    var neg = false
    if i < chars.count && (chars[i] == "-" || chars[i] == "+") { neg = chars[i] == "-"; i += 1 }
    var intPart: Double = 0
    var digits = 0
    while i < chars.count && chars[i].isNumber {
        intPart = intPart * 10 + Double(Int(String(chars[i]))!)
        i += 1; digits += 1
    }
    var frac: Double = 0
    var scale: Double = 1
    if i < chars.count && chars[i] == "." {
        i += 1
        while i < chars.count && chars[i].isNumber {
            frac = frac * 10 + Double(Int(String(chars[i]))!)
            scale *= 10
            i += 1; digits += 1
        }
    }
    if digits == 0 { return nil }
    var v = intPart + frac / scale
    if i < chars.count && (chars[i] == "e" || chars[i] == "E") {
        i += 1
        var eneg = false
        if i < chars.count && (chars[i] == "-" || chars[i] == "+") { eneg = chars[i] == "-"; i += 1 }
        var exp = 0
        var ed = 0
        while i < chars.count && chars[i].isNumber { exp = exp * 10 + Int(String(chars[i]))!; i += 1; ed += 1 }
        if ed == 0 { return nil }
        var mult = 1.0
        for _ in 0..<exp { mult *= 10 }
        v = eneg ? v / mult : v * mult
    }
    if i != chars.count { return nil }
    return neg ? -v : v
}

@objc(NSNumberFormatter)
public class NSNumberFormatter: NSObject {
    // NumberStyle raw values match Foundation's NSNumberFormatterStyle.
    // 0 none, 1 decimal, 2 currency, 3 percent, 4 scientific, 5 spellOut, 6 ordinal, 7 currencyISOCode, 8 currencyPlural, 9 currencyAccounting
    public var style: Int = 1
    public var grouping: Bool = false
    public var minFraction: Int = 0
    public var maxFraction: Int = 3
    public var localeIdentifier: String = "en_US"
    public var currencyCode: String = "USD"
    public var minusSign: String = "-"
    public var groupingSeparator: String? = nil
    public var decimalSeparator: String? = nil

    @objc public override init() { super.init() }

    @objc public func setNumberStyle(_ s: Int) { style = s }
    @objc public func numberStyle() -> Int { return style }
    @objc public func setUsesGroupingSeparator(_ v: Int32) { grouping = v != 0 }
    @objc public func usesGroupingSeparator() -> Int32 { return grouping ? 1 : 0 }
    @objc public func setMinimumFractionDigits(_ n: Int) { minFraction = n }
    @objc public func setMaximumFractionDigits(_ n: Int) { maxFraction = n }
    @objc public func minimumFractionDigits() -> Int { return minFraction }
    @objc public func maximumFractionDigits() -> Int { return maxFraction }
    @objc public func setLocaleIdentifier(_ id: UnsafePointer<CChar>?) { if let id { localeIdentifier = String(cString: id) } }
    @objc public func localeIdentifierString() -> NSString { return NSString(utf8String: localeIdentifier) }
    @objc public func setCurrencyCode(_ c: UnsafePointer<CChar>?) { if let c { currencyCode = String(cString: c) } }
    @objc public func currencyCodeString() -> NSString { return NSString(utf8String: currencyCode) }

    private func lang() -> String {
        return localeIdentifier.split(whereSeparator: { $0 == "_" || $0 == "-" }).first.map(String.init)?.lowercased() ?? "en"
    }
    private func symbols() -> (group: String, decimal: String) {
        if let g = groupingSeparator, let d = decimalSeparator { return (g, d) }
        switch lang() {
        case "de", "es": return (".", ",")
        case "fr": return (" ", ",")
        case "ja", "zh": return (",", ".")
        default: return (",", ".")
        }
    }
    private func currencySymbol() -> String {
        if currencyCode == "EUR" { return "€" }
        if currencyCode == "JPY" { return "¥" }
        if currencyCode == "GBP" { return "£" }
        if currencyCode == "CNY" { return "¥" }
        return "$"
    }
    private func pad(_ v: Int, _ n: Int) -> String {
        var s = String(v); while s.count < n { s = "0" + s }; return s
    }

    /// Formats an integer/double value according to style/locale.
    private func format(_ value: Double, isFloat: Bool) -> String {
        let (groupSep, decSep) = symbols()
        let neg = value < 0
        let av = abs(value)
        var intPart: Int64
        var frac: Int
        let fracDigits = max(minFraction, min(maxFraction, 3))
        if isFloat && fracDigits > 0 {
            let scale = pow10(fracDigits)
            let scaled = (av * Double(scale)).rounded()
            intPart = Int64(scaled) / Int64(scale)
            frac = Int(scaled) % scale
        } else {
            intPart = Int64(av.rounded())
            frac = 0
        }
        var intStr = String(intPart)
        if grouping && intStr.count > 3 {
            var out = ""
            let chars = Array(intStr)
            for (i, ch) in chars.enumerated() {
                if i > 0 && (chars.count - i) % 3 == 0 { out += groupSep }
                out.append(ch)
            }
            intStr = out
        }
        var numStr = intStr
        if fracDigits > 0 && (frac != 0 || minFraction > 0) {
            let f = pad(frac, fracDigits)
            // trim trailing zeros beyond minFraction
            var trimmed = f
            while trimmed.count > minFraction && trimmed.hasSuffix("0") { trimmed.removeLast() }
            numStr += decSep + trimmed
        }
        switch style {
        case 2, 7, 9: // currency
            if lang() == "de" || lang() == "fr" { return (neg ? "-" : "") + numStr + " " + currencySymbol() }
            if lang() == "ja" || lang() == "zh" { return (neg ? "-" : "") + currencySymbol() + numStr }
            return (neg ? "-" : "") + currencySymbol() + numStr
        case 3: // percent
            let pv = av * 100.0
            var ps: String
            if fracDigits > 0 && isFloat {
                let scale = pow10(fracDigits)
                let scaled = (pv * Double(scale)).rounded()
                ps = String(Int64(scaled) / Int64(scale))
                let fr = Int(scaled) % scale
                if fr != 0 || minFraction > 0 { ps += decSep + pad(fr, fracDigits) }
            } else { ps = String(Int64(pv.rounded())) }
            if lang() == "de" || lang() == "fr" { return (neg ? "-" : "") + ps + " %" }
            return (neg ? "-" : "") + ps + "%"
        default:
            return (neg ? minusSign : "") + numStr
        }
    }

    private func pow10(_ n: Int) -> Int { var r = 1; for _ in 0..<n { r *= 10 }; return r }

    @objc public func stringFromNumber(_ n: NSNumber) -> NSString {
        let isFloat = n.isFloat() != 0
        let v = isFloat ? n.doubleValue : Double(n.intValue)
        return NSString(utf8String: format(v, isFloat: isFloat))
    }

    @objc public func stringFromInt(_ v: Int64) -> NSString {
        return NSString(utf8String: format(Double(v), isFloat: false))
    }
    @objc public func stringFromDouble(_ v: Double) -> NSString {
        return NSString(utf8String: format(v, isFloat: true))
    }

    @objc public func numberFromString(_ s: NSString) -> NSNumber? {
        guard let sp = s.utf8String else { return nil }
        let raw = String(cString: sp)
        let (groupSep, decSep) = symbols()
        let cur = currencySymbol()
        var t = ""
        for ch in raw {
            let cs = String(ch)
            if cs == " " || cs == "\t" || cs == "\n" { continue }
            if cs == "%" { continue }
            if cs == cur { continue }
            if cs == groupSep { continue }
            if cs == decSep { t += "."; continue }
            t.append(ch)
        }
        if style == 3 { // percent: divide by 100
            if let v = _dwParseDouble(t) { return NSNumber(double: v / 100.0) }
            return nil
        }
        if t.contains(".") { if let v = _dwParseDouble(t) { return NSNumber(double: v) }; return nil }
        if let v = Int64(t) { return NSNumber(int64: v) }
        if let v = _dwParseDouble(t) { return NSNumber(double: v) }
        return nil
    }
}

// =====================================================================
// Codable: JSONEncoder / JSONDecoder over the Rust CF JSON codec
// =====================================================================

@_silgen_name("kCFNull")
var kCFNullRef: UnsafeRawPointer?
@_silgen_name("kCFBooleanTrue")
var kCFBooleanTrueRef: UnsafeRawPointer?
@_silgen_name("kCFBooleanFalse")
var kCFBooleanFalseRef: UnsafeRawPointer?

/// Internal JSON value tree used by both directions of Codable support.
public indirect enum _JSONValue {
    case null
    case bool(Bool)
    case int(Int64)
    case double(Double)
    case string(String)
    case array([_JSONValue])
    case object([String: _JSONValue])
}

// Uses Swift stdlib `EncodingError` / `DecodingError` (Codable).
private func decErr(_ m: String) -> DecodingError {
    return DecodingError.dataCorrupted(DecodingError.Context(codingPath: [], debugDescription: m))
}

private func cfToJSONValue(_ cf: UnsafeRawPointer) -> _JSONValue {
    switch CFGetTypeID(cf) {
    case CF_TYPE_STRING:
        if let p = CFStringGetCStringPtr(cf, 0x08000100) { return .string(String(cString: p)) }
        return .string("")
    case CF_TYPE_NUMBER:
        if CFNumberIsFloatType(cf) {
            var d = 0.0
            _ = CFNumberGetValue(cf, 6, &d)
            return .double(d)
        }
        var i: Int64 = 0
        _ = CFNumberGetValue(cf, 4, &i)
        return .int(i)
    case CF_TYPE_BOOLEAN:
        return .bool(CFBooleanGetValue(cf) != 0)
    case CF_TYPE_NULL:
        return .null
    case CF_TYPE_DATE:
        return .double(CFDateGetAbsoluteTime(cf))
    case CF_TYPE_ARRAY:
        let n = CFArrayGetCount(cf)
        var out: [_JSONValue] = []
        out.reserveCapacity(n)
        for i in 0..<n {
            if let v = CFArrayGetValueAtIndex(cf, i) { out.append(cfToJSONValue(v)) }
        }
        return .array(out)
    case CF_TYPE_DICTIONARY:
        let n = CFDictionaryGetCount(cf)
        var keys = [UnsafeRawPointer?](repeating: nil, count: n)
        var vals = [UnsafeRawPointer?](repeating: nil, count: n)
        CFDictionaryGetKeysAndValues(cf, &keys, &vals)
        var out: [String: _JSONValue] = [:]
        for i in 0..<n {
            guard let k = keys[i], let v = vals[i] else { continue }
            let ks: String
            if let p = CFStringGetCStringPtr(k, 0x08000100) { ks = String(cString: p) } else { ks = "" }
            out[ks] = cfToJSONValue(v)
        }
        return .object(out)
    default:
        return .null
    }
}

/// Convert a `_JSONValue` tree into CF objects (owned by the returned retained
/// container; caller must CFRelease the returned container root).
private func jsonValueToCF(_ v: _JSONValue) -> UnsafeRawPointer {
    switch v {
    case .null:
        return CFRetain(kCFNullRef)!
    case .bool(let b):
        return CFRetain(b ? kCFBooleanTrueRef! : kCFBooleanFalseRef!)!
    case .int(let i):
        return NSNumber(int64: i).cfValue()!
    case .double(let d):
        return NSNumber(double: d).cfValue()!
    case .string(let s):
        return NSString(utf8String: s.withCString { p in dw_strdup(p)! }).cfValue()!
    case .array(let a):
        let arr = NSMutableArray()
        for e in a {
            let cf = jsonValueToCF(e)
            CFArrayAppendValue(arr.cfValue(), cf)
            CFRelease(cf)
        }
        return arr.cfValue()!
    case .object(let o):
        let d = NSMutableDictionary()
        for (k, val) in o.sorted(by: { $0.key < $1.key }) {
            let key = NSString(utf8String: k.withCString { p in dw_strdup(p)! })
            let cf = jsonValueToCF(val)
            CFDictionarySetValue(d.cfValue(), key.cfValue(), cf)
            CFRelease(cf)
        }
        return d.cfValue()!
    }
}

private func escapeJSONString(_ s: String) -> String {
    var out = "\""
    for u in s.utf8 {
        switch u {
        case 34: out += "\\\""
        case 92: out += "\\\\"
        case 8: out += "\\b"
        case 12: out += "\\f"
        case 10: out += "\\n"
        case 13: out += "\\r"
        case 9: out += "\\t"
        case 0..<32: out += "\\u00" + String(u >> 4 < 10 ? 48 + (u >> 4) : 87 + (u >> 4)).unicodeScalars.first!.escaped(asASCII: false) + String(u & 15 < 10 ? 48 + (u & 15) : 87 + (u & 15)).unicodeScalars.first!.escaped(asASCII: false)
        default: out.append(Character(UnicodeScalar(u)))
        }
    }
    out += "\""
    return out
}

private func prettyJSON(_ v: _JSONValue, _ depth: Int, _ sorted: Bool) -> String {
    let pad = String(repeating: "  ", count: depth)
    let padIn = String(repeating: "  ", count: depth + 1)
    switch v {
    case .null: return "null"
    case .bool(let b): return b ? "true" : "false"
    case .int(let i): return String(i)
    case .double(let d):
        if d == d.rounded() && abs(d) < 1e15 { return String(Int64(d)) }
        return String(d)
    case .string(let s): return escapeJSONString(s)
    case .array(let a):
        if a.isEmpty { return "[]" }
        let items = a.map { padIn + prettyJSON($0, depth + 1, sorted) }.joined(separator: ",\n")
        return "[\n" + items + "\n" + pad + "]"
    case .object(let o):
        if o.isEmpty { return "{}" }
        let ks = sorted ? o.keys.sorted() : Array(o.keys)
        let items = ks.map { k in padIn + escapeJSONString(k) + ": " + prettyJSON(o[k]!, depth + 1, sorted) }.joined(separator: ",\n")
        return "{\n" + items + "\n" + pad + "}"
    }
}

// ---------- Encoder ----------

private final class _EncBox {
    var value: _JSONValue = .null
}

public final class JSONEncoder {
    public struct OutputFormatting: OptionSet {
        public typealias Element = JSONEncoder.OutputFormatting
        public typealias ArrayLiteralElement = JSONEncoder.OutputFormatting
        public typealias RawValue = UInt
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public static let prettyPrinted = OutputFormatting(rawValue: 1)
        public static let sortedKeys = OutputFormatting(rawValue: 2)
    }
    public var outputFormatting: OutputFormatting = []

    public init() {}

    public func encode<T: Encodable>(_ value: T) throws -> Data {
        let enc = _Encoder()
        try value.encode(to: enc)
        let tree = enc.box.value
        if outputFormatting.contains(.prettyPrinted) {
            let s = prettyJSON(tree, 0, outputFormatting.contains(.sortedKeys)) + "\n"
            return Data(Array(s.utf8))
        }
        let cf = jsonValueToCF(tree)
        defer { CFRelease(cf) }
        var len = 0
        guard let p = dw_cf_json_serialize(cf, &len) else { throw EncodingError.invalidValue(tree, EncodingError.Context(codingPath: [], debugDescription: "serialize failed")) }
        let d = NSData(bytes: p.assumingMemoryBound(to: UInt8.self), count: len)
        dw_fs_free(p)
        return Data(d)
    }
}

private final class _Encoder: Encoder {
    let box = _EncBox()
    var codingPath: [CodingKey] = []
    var userInfo: [CodingUserInfoKey: Any] = [:]

    func container<Key: CodingKey>(keyedBy type: Key.Type) -> KeyedEncodingContainer<Key> {
        box.value = .object([:])
        return KeyedEncodingContainer(_KeyedEncoder<Key>(box))
    }
    func unkeyedContainer() -> UnkeyedEncodingContainer {
        box.value = .array([])
        return _UnkeyedEncoder(box)
    }
    func singleValueContainer() -> SingleValueEncodingContainer { _SingleEncoder(box) }
}

private struct _KeyedEncoder<Key: CodingKey>: KeyedEncodingContainerProtocol {
    let box: _EncBox
    var codingPath: [CodingKey] = []
    init(_ b: _EncBox) { box = b }

    private func set(_ key: Key, _ v: _JSONValue) {
        if case .object(var o) = box.value { o[key.stringValue] = v; box.value = .object(o) }
    }
    mutating func encodeNil(forKey key: Key) throws { set(key, .null) }
    mutating func encode(_ value: Bool, forKey key: Key) throws { set(key, .bool(value)) }
    mutating func encode(_ value: String, forKey key: Key) throws { set(key, .string(value)) }
    mutating func encode(_ value: Double, forKey key: Key) throws { set(key, .double(value)) }
    mutating func encode(_ value: Float, forKey key: Key) throws { set(key, .double(Double(value))) }
    mutating func encode(_ value: Int, forKey key: Key) throws { set(key, .int(Int64(value))) }
    mutating func encode(_ value: Int8, forKey key: Key) throws { set(key, .int(Int64(value))) }
    mutating func encode(_ value: Int16, forKey key: Key) throws { set(key, .int(Int64(value))) }
    mutating func encode(_ value: Int32, forKey key: Key) throws { set(key, .int(Int64(value))) }
    mutating func encode(_ value: Int64, forKey key: Key) throws { set(key, .int(value)) }
    mutating func encode(_ value: UInt, forKey key: Key) throws { set(key, .int(Int64(value))) }
    mutating func encode(_ value: UInt8, forKey key: Key) throws { set(key, .int(Int64(value))) }
    mutating func encode(_ value: UInt16, forKey key: Key) throws { set(key, .int(Int64(value))) }
    mutating func encode(_ value: UInt32, forKey key: Key) throws { set(key, .int(Int64(value))) }
    mutating func encode(_ value: UInt64, forKey key: Key) throws { set(key, .int(Int64(value))) }
    mutating func encode<T: Encodable>(_ value: T, forKey key: Key) throws {
        let sub = _Encoder(); try value.encode(to: sub); set(key, sub.box.value)
    }
    mutating func encodeIfPresent<T: Encodable>(_ value: T?, forKey key: Key) throws {
        if let v = value { try encode(v, forKey: key) }
    }
    mutating func nestedContainer<NestedKey: CodingKey>(keyedBy keyType: NestedKey.Type, forKey key: Key) -> KeyedEncodingContainer<NestedKey> {
        set(key, .object([:]))
        return KeyedEncodingContainer(_KeyedEncoder<NestedKey>(box))
    }
    mutating func nestedUnkeyedContainer(forKey key: Key) -> UnkeyedEncodingContainer {
        set(key, .array([]))
        return _UnkeyedEncoder(box)
    }
    mutating func superEncoder() -> Encoder { _Encoder() }
    mutating func superEncoder(forKey key: Key) -> Encoder { _Encoder() }
}

private struct _UnkeyedEncoder: UnkeyedEncodingContainer {
    let box: _EncBox
    var codingPath: [CodingKey] = []
    var count: Int = 0
    init(_ b: _EncBox) { box = b }

    private mutating func push(_ v: _JSONValue) {
        if case .array(var a) = box.value { a.append(v); box.value = .array(a) }
        count += 1
    }
    mutating func encodeNil() throws { push(.null) }
    mutating func encode(_ value: Bool) throws { push(.bool(value)) }
    mutating func encode(_ value: String) throws { push(.string(value)) }
    mutating func encode(_ value: Double) throws { push(.double(value)) }
    mutating func encode(_ value: Float) throws { push(.double(Double(value))) }
    mutating func encode(_ value: Int) throws { push(.int(Int64(value))) }
    mutating func encode(_ value: Int8) throws { push(.int(Int64(value))) }
    mutating func encode(_ value: Int16) throws { push(.int(Int64(value))) }
    mutating func encode(_ value: Int32) throws { push(.int(Int64(value))) }
    mutating func encode(_ value: Int64) throws { push(.int(value)) }
    mutating func encode(_ value: UInt) throws { push(.int(Int64(value))) }
    mutating func encode(_ value: UInt8) throws { push(.int(Int64(value))) }
    mutating func encode(_ value: UInt16) throws { push(.int(Int64(value))) }
    mutating func encode(_ value: UInt32) throws { push(.int(Int64(value))) }
    mutating func encode(_ value: UInt64) throws { push(.int(Int64(value))) }
    mutating func encode<T: Encodable>(_ value: T) throws {
        let sub = _Encoder(); try value.encode(to: sub); push(sub.box.value)
    }
    mutating func nestedContainer<NestedKey: CodingKey>(keyedBy keyType: NestedKey.Type) -> KeyedEncodingContainer<NestedKey> {
        return KeyedEncodingContainer(_KeyedEncoder<NestedKey>(box))
    }
    mutating func nestedUnkeyedContainer() -> UnkeyedEncodingContainer { _UnkeyedEncoder(box) }
    mutating func superEncoder() -> Encoder { _Encoder() }
}

private struct _SingleEncoder: SingleValueEncodingContainer {
    let box: _EncBox
    var codingPath: [CodingKey] = []
    init(_ b: _EncBox) { box = b }
    mutating func encodeNil() throws { box.value = .null }
    mutating func encode(_ value: Bool) throws { box.value = .bool(value) }
    mutating func encode(_ value: String) throws { box.value = .string(value) }
    mutating func encode(_ value: Double) throws { box.value = .double(value) }
    mutating func encode(_ value: Float) throws { box.value = .double(Double(value)) }
    mutating func encode(_ value: Int) throws { box.value = .int(Int64(value)) }
    mutating func encode(_ value: Int8) throws { box.value = .int(Int64(value)) }
    mutating func encode(_ value: Int16) throws { box.value = .int(Int64(value)) }
    mutating func encode(_ value: Int32) throws { box.value = .int(Int64(value)) }
    mutating func encode(_ value: Int64) throws { box.value = .int(value) }
    mutating func encode(_ value: UInt) throws { box.value = .int(Int64(value)) }
    mutating func encode(_ value: UInt8) throws { box.value = .int(Int64(value)) }
    mutating func encode(_ value: UInt16) throws { box.value = .int(Int64(value)) }
    mutating func encode(_ value: UInt32) throws { box.value = .int(Int64(value)) }
    mutating func encode(_ value: UInt64) throws { box.value = .int(Int64(value)) }
    mutating func encode<T: Encodable>(_ value: T) throws {
        let sub = _Encoder(); try value.encode(to: sub); box.value = sub.box.value
    }
}

// ---------- Decoder ----------

public final class JSONDecoder {
    public init() {}
    public func decode<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
        guard data.count > 0, let bytes = data.ns.bytes() else { throw decErr("empty data") }
        guard let root = dw_cf_json_parse(bytes, data.count) else { throw decErr("invalid JSON") }
        let tree = cfToJSONValue(root)
        CFRelease(root)
        let dec = _Decoder(tree)
        return try T(from: dec)
    }
}

private final class _DecBox {
    let value: _JSONValue
    init(_ v: _JSONValue) { value = v }
}

private final class _Decoder: Decoder {
    let box: _DecBox
    var codingPath: [CodingKey] = []
    var userInfo: [CodingUserInfoKey: Any] = [:]
    init(_ v: _JSONValue) { box = _DecBox(v) }

    func container<Key: CodingKey>(keyedBy type: Key.Type) throws -> KeyedDecodingContainer<Key> {
        if case .object(let o) = box.value { return KeyedDecodingContainer(_KeyedDecoder<Key>(o)) }
        throw decErr("not an object")
    }
    func unkeyedContainer() throws -> UnkeyedDecodingContainer {
        if case .array(let a) = box.value { return _UnkeyedDecoder(a) }
        throw decErr("not an array")
    }
    func singleValueContainer() throws -> SingleValueDecodingContainer { _SingleDecoder(box.value) }
}

private struct _DKey: CodingKey {
    var stringValue: String
    var intValue: Int? { nil }
    init(_ s: String) { stringValue = s }
    init?(stringValue s: String) { stringValue = s }
    init?(intValue: Int) { return nil }
}

private struct _KeyedDecoder<Key: CodingKey>: KeyedDecodingContainerProtocol {
    let object: [String: _JSONValue]
    var codingPath: [CodingKey] = []
    init(_ o: [String: _JSONValue]) { object = o }

    var allKeys: [Key] { return object.keys.compactMap { Key(stringValue: $0) } }
    func contains(_ key: Key) -> Bool { return object[key.stringValue] != nil }
    func decodeNil(forKey key: Key) throws -> Bool {
        guard let v = object[key.stringValue] else { return true }
        if case .null = v { return true }
        return false
    }
    private func get(_ key: Key) throws -> _JSONValue {
        guard let v = object[key.stringValue] else { throw decErr("missing key \(key.stringValue)") }
        return v
    }
    func decode(_ type: Bool.Type, forKey key: Key) throws -> Bool {
        let v = try get(key); if case .bool(let b) = v { return b }; throw decErr("type mismatch")
    }
    func decode(_ type: String.Type, forKey key: Key) throws -> String {
        let v = try get(key); if case .string(let s) = v { return s }; throw decErr("type mismatch")
    }
    func decode(_ type: Double.Type, forKey key: Key) throws -> Double {
        let v = try get(key)
        switch v { case .double(let d): return d; case .int(let i): return Double(i); default: throw decErr("type mismatch") }
    }
    func decode(_ type: Float.Type, forKey key: Key) throws -> Float { return Float(try decode(Double.self, forKey: key)) }
    private func intValue(_ key: Key) throws -> Int64 {
        let v = try get(key)
        switch v { case .int(let i): return i; case .double(let d): return Int64(d); default: throw decErr("type mismatch") }
    }
    func decode(_ type: Int.Type, forKey key: Key) throws -> Int { return Int(try intValue(key)) }
    func decode(_ type: Int8.Type, forKey key: Key) throws -> Int8 { return Int8(try intValue(key)) }
    func decode(_ type: Int16.Type, forKey key: Key) throws -> Int16 { return Int16(try intValue(key)) }
    func decode(_ type: Int32.Type, forKey key: Key) throws -> Int32 { return Int32(try intValue(key)) }
    func decode(_ type: Int64.Type, forKey key: Key) throws -> Int64 { return try intValue(key) }
    func decode(_ type: UInt.Type, forKey key: Key) throws -> UInt { return UInt(try intValue(key)) }
    func decode(_ type: UInt8.Type, forKey key: Key) throws -> UInt8 { return UInt8(try intValue(key)) }
    func decode(_ type: UInt16.Type, forKey key: Key) throws -> UInt16 { return UInt16(try intValue(key)) }
    func decode(_ type: UInt32.Type, forKey key: Key) throws -> UInt32 { return UInt32(try intValue(key)) }
    func decode(_ type: UInt64.Type, forKey key: Key) throws -> UInt64 { return UInt64(try intValue(key)) }
    func decode<T: Decodable>(_ type: T.Type, forKey key: Key) throws -> T {
        let v = try get(key)
        let dec = _Decoder(v)
        return try T(from: dec)
    }
    func decodeIfPresent<T: Decodable>(_ type: T.Type, forKey key: Key) throws -> T? {
        if try decodeNil(forKey: key) { return nil }
        return try decode(type, forKey: key)
    }
    func decodeIfPresent(_ type: String.Type, forKey key: Key) throws -> String? {
        if try decodeNil(forKey: key) { return nil }
        return try decode(type, forKey: key)
    }
    func decodeIfPresent(_ type: Int.Type, forKey key: Key) throws -> Int? {
        if try decodeNil(forKey: key) { return nil }
        return try decode(type, forKey: key)
    }
    func decodeIfPresent(_ type: Bool.Type, forKey key: Key) throws -> Bool? {
        if try decodeNil(forKey: key) { return nil }
        return try decode(type, forKey: key)
    }
    func decodeIfPresent(_ type: Double.Type, forKey key: Key) throws -> Double? {
        if try decodeNil(forKey: key) { return nil }
        return try decode(type, forKey: key)
    }
    func nestedContainer<NestedKey: CodingKey>(keyedBy keyType: NestedKey.Type, forKey key: Key) throws -> KeyedDecodingContainer<NestedKey> {
        let v = try get(key)
        if case .object(let o) = v { return KeyedDecodingContainer(_KeyedDecoder<NestedKey>(o)) }
        throw decErr("not an object")
    }
    func nestedUnkeyedContainer(forKey key: Key) throws -> UnkeyedDecodingContainer {
        let v = try get(key)
        if case .array(let a) = v { return _UnkeyedDecoder(a) }
        throw decErr("not an array")
    }
    func superDecoder() throws -> Decoder { _Decoder(.null) }
    func superDecoder(forKey key: Key) throws -> Decoder { _Decoder(try get(key)) }
}

private struct _UnkeyedDecoder: UnkeyedDecodingContainer {
    let array: [_JSONValue]
    var codingPath: [CodingKey] = []
    var currentIndex: Int = 0
    init(_ a: [_JSONValue]) { array = a }
    var count: Int? { return array.count }
    var isAtEnd: Bool { return currentIndex >= array.count }
    mutating func next() throws -> _JSONValue {
        guard currentIndex < array.count else { throw decErr("out of bounds") }
        let v = array[currentIndex]; currentIndex += 1; return v
    }
    mutating func decodeNil() throws -> Bool {
        guard currentIndex < array.count else { return true }
        if case .null = array[currentIndex] { currentIndex += 1; return true }
        return false
    }
    mutating func decode(_ type: Bool.Type) throws -> Bool {
        let v = try next(); if case .bool(let b) = v { return b }; throw decErr("type mismatch")
    }
    mutating func decode(_ type: String.Type) throws -> String {
        let v = try next(); if case .string(let s) = v { return s }; throw decErr("type mismatch")
    }
    mutating func decode(_ type: Double.Type) throws -> Double {
        let v = try next()
        switch v { case .double(let d): return d; case .int(let i): return Double(i); default: throw decErr("type mismatch") }
    }
    mutating func decode(_ type: Float.Type) throws -> Float { return Float(try decode(Double.self)) }
    private mutating func intValue() throws -> Int64 {
        let v = try next()
        switch v { case .int(let i): return i; case .double(let d): return Int64(d); default: throw decErr("type mismatch") }
    }
    mutating func decode(_ type: Int.Type) throws -> Int { return Int(try intValue()) }
    mutating func decode(_ type: Int8.Type) throws -> Int8 { return Int8(try intValue()) }
    mutating func decode(_ type: Int16.Type) throws -> Int16 { return Int16(try intValue()) }
    mutating func decode(_ type: Int32.Type) throws -> Int32 { return Int32(try intValue()) }
    mutating func decode(_ type: Int64.Type) throws -> Int64 { return try intValue() }
    mutating func decode(_ type: UInt.Type) throws -> UInt { return UInt(try intValue()) }
    mutating func decode(_ type: UInt8.Type) throws -> UInt8 { return UInt8(try intValue()) }
    mutating func decode(_ type: UInt16.Type) throws -> UInt16 { return UInt16(try intValue()) }
    mutating func decode(_ type: UInt32.Type) throws -> UInt32 { return UInt32(try intValue()) }
    mutating func decode(_ type: UInt64.Type) throws -> UInt64 { return UInt64(try intValue()) }
    mutating func decode<T: Decodable>(_ type: T.Type) throws -> T {
        let v = try next(); return try T(from: _Decoder(v))
    }
    mutating func nestedContainer<NestedKey: CodingKey>(keyedBy keyType: NestedKey.Type) throws -> KeyedDecodingContainer<NestedKey> {
        let v = try next()
        if case .object(let o) = v { return KeyedDecodingContainer(_KeyedDecoder<NestedKey>(o)) }
        throw decErr("not an object")
    }
    mutating func nestedUnkeyedContainer() throws -> UnkeyedDecodingContainer {
        let v = try next()
        if case .array(let a) = v { return _UnkeyedDecoder(a) }
        throw decErr("not an array")
    }
    mutating func superDecoder() throws -> Decoder { _Decoder(try next()) }
}

private struct _SingleDecoder: SingleValueDecodingContainer {
    let value: _JSONValue
    var codingPath: [CodingKey] = []
    init(_ v: _JSONValue) { value = v }
    func decodeNil() -> Bool { if case .null = value { return true }; return false }
    func decode(_ type: Bool.Type) throws -> Bool {
        if case .bool(let b) = value { return b }; throw decErr("type mismatch")
    }
    func decode(_ type: String.Type) throws -> String {
        if case .string(let s) = value { return s }; throw decErr("type mismatch")
    }
    func decode(_ type: Double.Type) throws -> Double {
        switch value { case .double(let d): return d; case .int(let i): return Double(i); default: throw decErr("type mismatch") }
    }
    func decode(_ type: Float.Type) throws -> Float { return Float(try decode(Double.self)) }
    private func intValue() throws -> Int64 {
        switch value { case .int(let i): return i; case .double(let d): return Int64(d); default: throw decErr("type mismatch") }
    }
    func decode(_ type: Int.Type) throws -> Int { return Int(try intValue()) }
    func decode(_ type: Int8.Type) throws -> Int8 { return Int8(try intValue()) }
    func decode(_ type: Int16.Type) throws -> Int16 { return Int16(try intValue()) }
    func decode(_ type: Int32.Type) throws -> Int32 { return Int32(try intValue()) }
    func decode(_ type: Int64.Type) throws -> Int64 { return try intValue() }
    func decode(_ type: UInt.Type) throws -> UInt { return UInt(try intValue()) }
    func decode(_ type: UInt8.Type) throws -> UInt8 { return UInt8(try intValue()) }
    func decode(_ type: UInt16.Type) throws -> UInt16 { return UInt16(try intValue()) }
    func decode(_ type: UInt32.Type) throws -> UInt32 { return UInt32(try intValue()) }
    func decode(_ type: UInt64.Type) throws -> UInt64 { return UInt64(try intValue()) }
    func decode<T: Decodable>(_ type: T.Type) throws -> T { return try T(from: _Decoder(value)) }
}

// =====================================================================
// swift-foundation style value types: URLComponents, Calendar, TimeZone,
// Locale, Date.FormatStyle
// =====================================================================

/// `URLComponents` — RFC 3986 components of a URL string (value type).
public struct URLComponents: Equatable {
    public var scheme: String?
    public var host: String?
    public var port: Int?
    public var path: String
    public var query: String?
    public var fragment: String?
    public var user: String?
    public var password: String?

    public init() { self.path = "" }

    public init?(string: __shared String) {
        guard let parts = URLComponents.parse(string) else { return nil }
        self = parts
    }

    public init?(url: URL) { self.init(string: url.absoluteString) }

    private static func findSep(_ s: String, _ sep: String) -> (String, String)? {
        let b = Array(s.utf8)
        let p = Array(sep.utf8)
        if p.isEmpty || b.count < p.count { return nil }
        var i = 0
        while i + p.count <= b.count {
            var ok = true
            for j in 0..<p.count { if b[i + j] != p[j] { ok = false; break } }
            if ok { return (String(decoding: b[0..<i], as: UTF8.self), String(decoding: b[i + p.count..<b.count], as: UTF8.self)) }
            i += 1
        }
        return nil
    }

    private static func parse(_ s: String) -> URLComponents? {
        if s.contains(" ") { return nil }
        var rest = s
        var comp = URLComponents()
        if let (schemePart, after) = findSep(rest, "://") {
            if schemePart.isEmpty { return nil }
            comp.scheme = schemePart
            rest = after
            // authority ends at '/', '?' or '#'
            let end = rest.firstIndex(where: { $0 == "/" || $0 == "?" || $0 == "#" }) ?? rest.endIndex
            var authority = String(rest[rest.startIndex..<end])
            rest = String(rest[end...])
            if let at = authority.lastIndex(of: "@") {
                let userinfo = String(authority[authority.startIndex..<at])
                authority = String(authority[authority.index(after: at)...])
                if let c = userinfo.firstIndex(of: ":") {
                    comp.user = String(userinfo[..<c])
                    comp.password = String(userinfo[userinfo.index(after: c)...])
                } else { comp.user = userinfo }
            }
            if let colon = authority.lastIndex(of: ":") {
                comp.host = String(authority[..<colon])
                comp.port = Int(authority[authority.index(after: colon)...])
            } else if !authority.isEmpty { comp.host = authority }
        }
        if let hash = rest.firstIndex(of: "#") {
            comp.fragment = String(rest[rest.index(after: hash)...])
            rest = String(rest[..<hash])
        }
        if let q = rest.firstIndex(of: "?") {
            comp.query = String(rest[rest.index(after: q)...])
            rest = String(rest[..<q])
        }
        comp.path = rest
        if comp.scheme == nil && rest.isEmpty && !s.isEmpty { return nil }
        return comp
    }

    public var string: String? {
        var out = ""
        if let s = scheme { out += s + "://" }
        if let u = user {
            out += u
            if let p = password { out += ":" + p }
            out += "@"
        }
        if let h = host { out += h }
        if let p = port { out += ":\(p)" }
        if !path.isEmpty {
            out += path.hasPrefix("/") || scheme == nil ? path : "/" + path
        }
        if let q = query { out += "?" + q }
        if let f = fragment { out += "#" + f }
        return out
    }
}

/// `TimeZone` — seconds from GMT and identifier (value type).
public struct TimeZone: Hashable, Equatable, Sendable {
    public var secondsFromGMT: Int
    public var identifier: String
    public init(secondsFromGMT: Int) {
        self.secondsFromGMT = secondsFromGMT
        if secondsFromGMT == 0 { identifier = "GMT" } else { identifier = "GMT\(secondsFromGMT >= 0 ? "+" : "")\(secondsFromGMT / 3600)" }
    }
    public init?(identifier: __shared String) {
        self.identifier = identifier
        switch identifier {
        case "UTC", "GMT", "Etc/UTC", "Etc/GMT": secondsFromGMT = 0
        case "America/New_York": secondsFromGMT = -5 * 3600
        case "America/Los_Angeles": secondsFromGMT = -8 * 3600
        case "Europe/London": secondsFromGMT = 0
        case "Europe/Berlin": secondsFromGMT = 3600
        case "Asia/Shanghai", "Asia/Tokyo": secondsFromGMT = 8 * 3600
        case "Asia/Kolkata": secondsFromGMT = 5 * 3600 + 1800
        default:
            if identifier.hasPrefix("GMT+") || identifier.hasPrefix("UTC+") {
                secondsFromGMT = (Int(identifier.dropFirst(4)) ?? 0) * 3600
            } else if identifier.hasPrefix("GMT-") || identifier.hasPrefix("UTC-") {
                secondsFromGMT = -(Int(identifier.dropFirst(4)) ?? 0) * 3600
            } else { return nil }
        }
    }
    public static var current: TimeZone { TimeZone(secondsFromGMT: 0) }
    public static var gmt: TimeZone { TimeZone(secondsFromGMT: 0) }
    public func secondsFromGMT(for date: Date = Date()) -> Int { return secondsFromGMT }
    public func identifier0() -> String { return identifier }
}

/// `NSLocale` — ObjC wrapper over the `Locale` value type.
@objc(NSLocale)
public class NSLocale: NSObject {
    private static let _current: NSLocale? = NSLocale(identifier: "en_US")
    public var locale: Locale
    public init(identifier: String) { self.locale = Locale(identifier: identifier); super.init() }
    @objc public override init() { self.locale = Locale(identifier: "en_US"); super.init() }
    @objc public class var currentLocale: NSLocale { return _current! }
    public class var current: Locale { return Locale(identifier: "en_US") }
    @objc public class func localeWithLocaleIdentifier(_ id: UnsafePointer<CChar>?) -> NSLocale {
        return NSLocale(identifier: id == nil ? "en_US" : String(cString: id!))
    }
    @objc public class var preferredLanguages: [String] { return ["en-US"] }
    @objc public class var availableLocaleIdentifiers: [String] { return ["en_US", "de_DE", "fr_FR", "ja_JP", "zh_CN"] }
    @objc public var localeIdentifier: String { return locale.identifier }
    @objc public var languageCode: String { return locale.languageCode ?? "en" }
    @objc public var regionCode: String? { return locale.regionCode ?? "US" }
    @objc public func objectForKey(_ key: NSString) -> NSString? {
        let k = String(cString: key.utf8String!)
        if k == "NSLocaleLanguageCode" { return NSString(utf8String: languageCode) }
        if k == "NSLocaleCountryCode" { return NSString(utf8String: regionCode ?? "US") }
        return nil
    }
}

/// `Locale` — language / region / identifier (value type).
extension Locale {
    public struct LanguageCode: Hashable, Sendable, ExpressibleByStringLiteral {
        public var identifier: String
        public init(_ identifier: String) { self.identifier = identifier }
        public init(identifier: String) { self.identifier = identifier }
        public init(stringLiteral value: String) { self.identifier = value }
        public static var english: LanguageCode { return LanguageCode("en") }
        public func hash(into hasher: inout Hasher) { hasher.combine(identifier) }
        public static func == (a: LanguageCode, b: LanguageCode) -> Bool { return a.identifier == b.identifier }
    }
    public struct Language: Hashable, Sendable {
        public var identifier: String
        public var languageCode: LanguageCode?
        public init(identifier: String) {
            self.identifier = identifier
            let parts = identifier.split(whereSeparator: { $0 == "_" || $0 == "-" }).map(String.init)
            languageCode = parts.first.map { LanguageCode($0.lowercased()) }
        }
        public static var current: Language { return Language(identifier: "en") }
    }
}
public struct Locale: Equatable {
    public var identifier: String
    public var languageCode: String?
    public var regionCode: String?
    public init(identifier: String) {
        self.identifier = identifier
        let parts = identifier.split(whereSeparator: { $0 == "_" || $0 == "-" }).map(String.init)
        languageCode = parts.first?.lowercased()
        regionCode = parts.count > 1 ? parts[1].uppercased() : nil
    }
    public static var current: Locale { Locale(identifier: "en_US") }
    public static var autoupdatingCurrent: Locale { return Locale(identifier: "en_US") }
    public static var currentLanguage: Locale { Locale(identifier: "en") }
}

public struct Calendar: Hashable, Equatable, Sendable {
    public enum Identifier: Sendable, Hashable, CustomDebugStringConvertible {
        case gregorian, buddhist, chinese, coptic, ethiopicAmeteMihret, ethiopicAmeteAlem, hebrew
        case iso8601, indian, islamic, islamicCivil, japanese, persian, republicOfChina
        case islamicTabular, islamicUmmAlQura
        public var debugDescription: String {
            switch self {
            case .gregorian: return "gregorian"
            case .buddhist: return "buddhist"
            case .chinese: return "chinese"
            case .coptic: return "coptic"
            case .ethiopicAmeteMihret: return "ethiopicAmeteMihret"
            case .ethiopicAmeteAlem: return "ethiopicAmeteAlem"
            case .hebrew: return "hebrew"
            case .iso8601: return "iso8601"
            case .indian: return "indian"
            case .islamic: return "islamic"
            case .islamicCivil: return "islamicCivil"
            case .japanese: return "japanese"
            case .persian: return "persian"
            case .republicOfChina: return "republicOfChina"
            case .islamicTabular: return "islamicTabular"
            case .islamicUmmAlQura: return "islamicUmmAlQura"
            }
        }
    }
    public var identifier: Identifier
    public var timeZone: TimeZone = .gmt
    public var firstWeekday: Int = 1
    public init(identifier: __shared Identifier) { self.identifier = identifier }
    public init(identifier: String) {
        switch identifier {
        case "gregorian": self.identifier = .gregorian
        case "buddhist": self.identifier = .buddhist
        case "chinese": self.identifier = .chinese
        case "coptic": self.identifier = .coptic
        case "hebrew": self.identifier = .hebrew
        case "iso8601": self.identifier = .iso8601
        case "indian": self.identifier = .indian
        case "islamic": self.identifier = .islamic
        case "islamicCivil": self.identifier = .islamicCivil
        case "japanese": self.identifier = .japanese
        case "persian": self.identifier = .persian
        case "republicOfChina": self.identifier = .republicOfChina
        default: self.identifier = .gregorian
        }
    }
    public static var current: Calendar { Calendar(identifier: .gregorian) }
    public static var autoupdatingCurrent: Calendar { return Calendar(identifier: .gregorian) }
    public static var gregorian: Calendar { Calendar(identifier: .gregorian) }

    public struct DateComponents: Equatable {
        public var year: Int?
        public var month: Int?
        public var day: Int?
        public var hour: Int?
        public var minute: Int?
        public var second: Int?
        public var weekday: Int?
        public init() {}
        public init(year: Int? = nil, month: Int? = nil, day: Int? = nil, hour: Int? = nil, minute: Int? = nil, second: Int? = nil, weekday: Int? = nil) {
            self.year = year; self.month = month; self.day = day
            self.hour = hour; self.minute = minute; self.second = second; self.weekday = weekday
        }
        public func value(for comp: Component) -> Int? {
            switch comp {
            case .year: return year
            case .month: return month
            case .day: return day
            case .hour: return hour
            case .minute: return minute
            case .second: return second
            case .weekday: return weekday
            default: return nil
            }
        }
    }

    /// Components of a date converted to this calendar's time zone (UTC-based
    /// in the current implementation).
    public func dateComponents(_ comps: Set<Component>, from date: Date) -> DateComponents {
        var raw = [Int32](repeating: 0, count: 7)
        dw_time_components(date.timeIntervalSince1970 + Double(timeZone.secondsFromGMT), &raw)
        var out = DateComponents()
        if comps.contains(.year) { out.year = Int(raw[0]) }
        if comps.contains(.month) { out.month = Int(raw[1]) }
        if comps.contains(.day) { out.day = Int(raw[2]) }
        if comps.contains(.hour) { out.hour = Int(raw[3]) }
        if comps.contains(.minute) { out.minute = Int(raw[4]) }
        if comps.contains(.second) { out.second = Int(raw[5]) }
        if comps.contains(.weekday) { out.weekday = Int(raw[6]) + 1 } // 1 = Sunday
        return out
    }

    public func date(from comps: DateComponents) -> Date? {
        let y = comps.year ?? 1970, m = comps.month ?? 1, d = comps.day ?? 1
        let h = comps.hour ?? 0, mi = comps.minute ?? 0, s = comps.second ?? 0
        let t = dw_epoch_from_civil(Int32(y), Int32(m), Int32(d), Int32(h), Int32(mi), Int32(s))
        return Date(timeIntervalSince1970: t - Double(timeZone.secondsFromGMT))
    }

    public func dateInterval(of component: Component, for date: Date) -> DateInterval? {
        return nil
    }

    public func component(_ comp: Component, from date: Date) -> Int {
        return dateComponents([comp], from: date).value(for: comp) ?? 0
    }

    public func startOfDay(for date: Date) -> Date {
        var raw = [Int32](repeating: 0, count: 7)
        dw_time_components(date.timeIntervalSince1970 + Double(timeZone.secondsFromGMT), &raw)
        let t = dw_epoch_from_civil(raw[0], raw[1], raw[2], 0, 0, 0)
        return Date(timeIntervalSince1970: t - Double(timeZone.secondsFromGMT))
    }

    public func isDate(_ a: Date, inSameDayAs b: Date) -> Bool {
        return startOfDay(for: a).timeIntervalSince1970 == startOfDay(for: b).timeIntervalSince1970
    }

    public func date(byAdding comps: DateComponents, to date: Date) -> Date? {
        var raw = [Int32](repeating: 0, count: 7)
        dw_time_components(date.timeIntervalSince1970 + Double(timeZone.secondsFromGMT), &raw)
        let y = Int(raw[0]) + (comps.year ?? 0)
        let mo = Int(raw[1]) + (comps.month ?? 0)
        let d = Int(raw[2]) + (comps.day ?? 0)
        let h = Int(raw[3]) + (comps.hour ?? 0)
        let mi = Int(raw[4]) + (comps.minute ?? 0)
        let se = Int(raw[5]) + (comps.second ?? 0)
        let t = dw_epoch_from_civil(Int32(y), Int32(mo), Int32(d), Int32(h), Int32(mi), Int32(se))
        return Date(timeIntervalSince1970: t - Double(timeZone.secondsFromGMT))
    }

    public func dateComponents(in timeZone: TimeZone, from date: Date) -> DateComponents {
        var cal = self
        cal.timeZone = timeZone
        return cal.dateComponents([.year, .month, .day, .hour, .minute, .second, .weekday], from: date)
    }

    public enum Component: Sendable, Hashable {
        case era, year, month, day, hour, minute, second, weekday, weekdayOrdinal, quarter
        case weekOfMonth, weekOfYear, yearForWeekOfYear, nanosecond, calendar, timeZone
        case dayOfYear, isLeapMonth
    }
}

/// `Date.FormatStyle` — simple date formatting with configuration (value type).
extension Date {
    public struct FormatStyle: Equatable {
        public var dateStyle: DateStyle = .numeric
        public var timeStyle: TimeStyle = .short
        public var timeZone: TimeZone = .gmt
        public var separator = " "

        public enum DateStyle: String { case numeric, abbreviated, long, iso8601 }
        public enum TimeStyle: String { case none, short, medium, long, full }

        public init() {}
        public init(date: DateStyle = .numeric, time: TimeStyle = .short) {
            dateStyle = date; timeStyle = time
        }

        public func format(_ d: Date) -> String {
            var raw = [Int32](repeating: 0, count: 7)
            dw_time_components(d.timeIntervalSince1970 + Double(timeZone.secondsFromGMT), &raw)
            let y = Int(raw[0]), mo = Int(raw[1]), da = Int(raw[2])
            let h = Int(raw[3]), mi = Int(raw[4]), se = Int(raw[5])
            let pad2: (Int) -> String = { $0 < 10 ? "0\($0)" : "\($0)" }
            var datePart: String
            switch dateStyle {
            case .numeric: datePart = "\(y)-\(pad2(mo))-\(pad2(da))"
            case .abbreviated: datePart = "\(y)-\(pad2(mo))-\(pad2(da))"
            case .long:
                let months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
                datePart = "\(months[max(0, min(11, mo - 1))]) \(da), \(y)"
            case .iso8601: datePart = "\(y)-\(pad2(mo))-\(pad2(da))"
            }
            if timeStyle == .none { return datePart }
            let timePart = "\(pad2(h)):\(pad2(mi)):\(pad2(se))"
            if dateStyle == .iso8601 { return datePart + "T" + timePart + "Z" }
            return datePart + separator + timePart
        }
    }

    public func formatted(_ style: FormatStyle) -> String { return style.format(self) }
    public func formatted() -> String { return FormatStyle(date: .numeric, time: .short).format(self) }
    public func formatted(date: FormatStyle.DateStyle, time: FormatStyle.TimeStyle) -> String {
        return FormatStyle(date: date, time: time).format(self)
    }
    public func formatted(_ style: ISO8601DateFormatter) -> String { return style.string(from: self) }
}

/// `ISO8601DateFormatter` (minimal)
@objc(ISO8601DateFormatter)
public class ISO8601DateFormatter: NSObject {
    @objc public override init() { super.init() }
    public func string(from date: Date) -> String {
        return date.formatted(date: .iso8601, time: .short)
    }
    public func date(from string: NSString) -> Date? {
        // Accepts "YYYY-MM-DDTHH:MM:SSZ" or "YYYY-MM-DD"
        guard let p = string.utf8String else { return nil }
        let s = String(cString: p)
        var parts: [Int] = []
        var cur = ""
        for ch in s {
            if ch == "-" || ch == "T" || ch == ":" || ch == "Z" {
                if !cur.isEmpty { parts.append(Int(cur) ?? 0); cur = "" }
            } else { cur.append(ch) }
        }
        if !cur.isEmpty { parts.append(Int(cur) ?? 0) }
        if parts.count >= 3 {
            let h = parts.count > 3 ? parts[3] : 0, mi = parts.count > 4 ? parts[4] : 0, se = parts.count > 5 ? parts[5] : 0
            return Date(timeIntervalSince1970: dw_epoch_from_civil(Int32(parts[0]), Int32(parts[1]), Int32(parts[2]), Int32(h), Int32(mi), Int32(se)))
        }
        return nil
    }
    @objc public func stringFromDate(_ date: NSDate) -> NSString {
        return NSString(utf8String: Date(date).formatted(date: .iso8601, time: .short))
    }
}

// =====================================================================
// NSStream / InputStream / OutputStream (minimal memory + file-backed)
// =====================================================================

@objc(NSStream)
public class NSStream: NSObject {
    var data: NSMutableData = NSMutableData()
    var readPos = 0
    var status: Int32 = 0

    @objc public override init() { super.init() }
    @objc public func open() { status = 2 } // NSStreamStatusOpen
    @objc public func close() { status = 0 }
    @objc public func streamStatus() -> Int32 { return status }
    @objc public func streamError() -> NSError? { return nil }
    @objc public func writeBytes(_ bytes: UnsafePointer<UInt8>?, length: Int) -> Int64 {
        if let bytes, length > 0 { data.appendBytes(bytes, length: length) }
        return Int64(length)
    }
    @objc public func readInto(_ buf: UnsafeMutablePointer<UInt8>?, maxLength: Int) -> Int64 {
        let total = data.length
        if readPos >= total { return 0 }
        let n = min(maxLength, total - readPos)
        if let buf { for i in 0..<n { buf[i] = data.bytes()![readPos + i] } }
        readPos += n
        return Int64(n)
    }
    @objc public func propertyForKey(_ key: NSString) -> NSObject? {
        if key.utf8String.map { String(cString: $0) } == "NSStreamData" { return data }
        return nil
    }
}

@objc(NSInputStream)
public class NSInputStream: NSStream {
    @objc public class func inputStreamWithData(_ d: NSData) -> NSInputStream {
        let s = NSInputStream()
        s.data.appendBytes(d.bytes(), length: d.length)
        return s
    }
    @objc public class func inputStreamWithFileAtPath(_ p: UnsafePointer<CChar>?) -> NSInputStream? {
        guard let d = NSData(contentsOfFile: p) else { return nil }
        return inputStreamWithData(d)
    }
    @objc public class func inputStreamWithBytes(_ bytes: UnsafePointer<UInt8>?, length: Int) -> NSInputStream {
        let s = NSInputStream()
        if let bytes { s.data.appendBytes(bytes, length: length) }
        return s
    }
    @objc public func hasBytesAvailable() -> Int32 {
        return readPos < data.length ? 1 : 0
    }
}

@objc(NSOutputStream)
public class NSOutputStream: NSStream {
    @objc public class func outputStreamToMemory() -> NSOutputStream {
        return NSOutputStream()
    }
    @objc public class func outputStreamToFileAtPath(_ p: UnsafePointer<CChar>?) -> NSOutputStream {
        let s = NSOutputStream()
        _ = p
        return s
    }
    @objc public func hasSpaceAvailable() -> Int32 { return 1 }
}

// =====================================================================
// Vendored swift-foundation value types: ComparisonResult, IndexPath,
// DateInterval (from swift-foundation Sources/FoundationEssentials)
// =====================================================================

// ComparisonResult is vendored from swift-foundation's ComparisonResult.swift
// (trimmed to the non-FOUNDATION_FRAMEWORK enum + Codable conformance).

/// `DateInterval` — closed interval [start, end] (swift-foundation style).
public typealias TimeInterval = Double

public struct DateInterval: Comparable, Hashable, Codable, Sendable {
    public var start: Date
    public var duration: TimeInterval
    public var end: Date { return start + duration }
    public init(start: Date, end: Date) {
        self.start = start
        self.duration = end.timeIntervalSince(start)
    }
    public init(start: Date, duration: TimeInterval) {
        self.start = start
        self.duration = duration
    }
    public init() {
        self.start = Date()
        self.duration = 0
    }
    public func compare(_ other: DateInterval) -> ComparisonResult {
        if start < other.start { return .orderedAscending }
        if start > other.start { return .orderedDescending }
        return .orderedSame
    }
    public func intersects(_ other: DateInterval) -> Bool {
        return start <= other.end && other.start <= end
    }
    public func intersection(with other: DateInterval) -> DateInterval? {
        let s = start > other.start ? start : other.start
        let e = end < other.end ? end : other.end
        if s > e { return nil }
        return DateInterval(start: s, end: e)
    }
    public func contains(_ date: Date) -> Bool {
        return date >= start && date <= end
    }
    public static func == (a: DateInterval, b: DateInterval) -> Bool {
        return a.start == b.start && a.duration == b.duration
    }
    public static func < (a: DateInterval, b: DateInterval) -> Bool {
        return a.start < b.start || (a.start == b.start && a.duration < b.duration)
    }
    public func hash(into hasher: inout Hasher) {
        hasher.combine(start); hasher.combine(duration)
    }
}

// ---- NSDateComponents / NSCalendar (ObjC surface over the value types) ----

@objc(NSDateComponents)
public class NSDateComponents: NSObject {
    public var year: Int = 0
    public var month: Int = 0
    public var day: Int = 0
    public var hour: Int = 0
    public var minute: Int = 0
    public var second: Int = 0
    public var weekday: Int = 0
    public var weekOfYear: Int = 0

    @objc public override init() { super.init() }

    @objc public func setYear(_ v: Int) { year = v }
    @objc public func setMonth(_ v: Int) { month = v }
    @objc public func setDay(_ v: Int) { day = v }
    @objc public func setHour(_ v: Int) { hour = v }
    @objc public func setMinute(_ v: Int) { minute = v }
    @objc public func setSecond(_ v: Int) { second = v }
    @objc public func setWeekday(_ v: Int) { weekday = v }
    @objc public func setWeekOfYear(_ v: Int) { weekOfYear = v }

    @objc public func getYear() -> Int { return year }
    @objc public func getMonth() -> Int { return month }
    @objc public func getDay() -> Int { return day }
    @objc public func getHour() -> Int { return hour }
    @objc public func getMinute() -> Int { return minute }
    @objc public func getSecond() -> Int { return second }
    @objc public func getWeekday() -> Int { return weekday }
    @objc public func getWeekOfYear() -> Int { return weekOfYear }

    public func toValue() -> Calendar.DateComponents {
        return Calendar.DateComponents(year: year == 0 ? nil : year, month: month == 0 ? nil : month, day: day == 0 ? nil : day, hour: hour == 0 ? nil : hour,
                                       minute: minute == 0 ? nil : minute, second: second == 0 ? nil : second, weekday: weekday == 0 ? nil : weekday)
    }
    public init(from v: Calendar.DateComponents) {
        super.init()
        year = v.year ?? 0; month = v.month ?? 0; day = v.day ?? 0
        hour = v.hour ?? 0; minute = v.minute ?? 0; second = v.second ?? 0; weekday = v.weekday ?? 0
    }
}

@objc(NSCalendar)
public class NSCalendar: NSObject {
    private static let _current: NSCalendar? = NSCalendar(identifier: "gregorian")
    public var calendar: Calendar

    public init(identifier: String) {
        self.calendar = Calendar(identifier: identifier)
        super.init()
    }
    @objc public override init() {
        self.calendar = Calendar(identifier: "gregorian")
        super.init()
    }
    @objc public class func currentCalendar() -> NSCalendar { return _current! }
    @objc public class func calendarWithIdentifier(_ id: UnsafePointer<CChar>?) -> NSCalendar {
        return NSCalendar(identifier: id == nil ? "gregorian" : String(cString: id!))
    }
    @objc public func setTimeZoneOffset(_ seconds: Int) {
        calendar.timeZone = TimeZone(secondsFromGMT: seconds)
    }
    @objc public func timeZoneOffset() -> Int { return calendar.timeZone.secondsFromGMT }
    @objc public var firstWeekday: Int { get { return calendar.firstWeekday } set { calendar.firstWeekday = newValue } }
    @objc public func firstWeekdayValue() -> Int { return calendar.firstWeekday }

    /// `components(_:from:)` — unit mask bits: 0x02 era, 0x04 year, 0x08 month,
    /// 0x10 day, 0x20 hour, 0x40 minute, 0x80 second, 0x200 weekday, 0x1000 weekOfYear.
    @objc public func components(_ unitFlags: UInt, from date: NSDate) -> NSDateComponents {
        var set: Set<Calendar.Component> = []
        if unitFlags & 0x04 != 0 { set.insert(.year) }
        if unitFlags & 0x08 != 0 { set.insert(.month) }
        if unitFlags & 0x10 != 0 { set.insert(.day) }
        if unitFlags & 0x20 != 0 { set.insert(.hour) }
        if unitFlags & 0x40 != 0 { set.insert(.minute) }
        if unitFlags & 0x80 != 0 { set.insert(.second) }
        if unitFlags & 0x200 != 0 { set.insert(.weekday) }
        let v = calendar.dateComponents(set, from: Date(date))
        let c = NSDateComponents(from: v)
        if unitFlags & 0x1000 != 0 {
            // week of year (US: week containing Jan 1 is week 1)
            let yStart = dw_epoch_from_civil(Int32(v.year ?? 1970), 1, 1, 0, 0, 0)
            let doy = Int((date.timeIntervalSince1970 + Double(calendar.timeZone.secondsFromGMT) - yStart) / 86400)
            var raw = [Int32](repeating: 0, count: 7)
            dw_time_components(yStart, &raw)
            c.weekOfYear = (doy + Int(raw[6])) / 7 + 1
        }
        return c
    }

    @objc public func date(from components: NSDateComponents) -> NSDate? {
        guard let d = calendar.date(from: components.toValue()) else { return nil }
        return NSDate(timeIntervalSince1970: d.timeIntervalSince1970)
    }

    @objc public func date(byAdding components: NSDateComponents, to date: NSDate) -> NSDate? {
        guard let d = calendar.date(byAdding: components.toValue(), to: Date(date)) else { return nil }
        return NSDate(timeIntervalSince1970: d.timeIntervalSince1970)
    }

    @objc public func isDate(_ a: NSDate, inSameDayAs b: NSDate) -> Int32 {
        return calendar.isDate(Date(a), inSameDayAs: Date(b)) ? 1 : 0
    }

    @objc public func rangeOfUnit(_ unit: UInt, inUnit larger: UInt, for date: NSDate) -> Int32 {
        // Only day-in-month / day-in-year supported.
        let d = Date(date)
        let comps = calendar.dateComponents([.year, .month, .day], from: d)
        if unit == 0x10 && larger == 0x08 { // NSDayCalendarUnit in NSMonthCalendarUnit
            return Int32(daysInMonth(year: comps.year ?? 1970, month: comps.month ?? 1))
        }
        if unit == 0x10 && larger == 0x04 { // day in year
            let y = comps.year ?? 1970
            let leap = (y % 4 == 0 && y % 100 != 0) || y % 400 == 0
            return leap ? 366 : 365
        }
        return 0
    }

    private func daysInMonth(year: Int, month: Int) -> Int {
        switch month {
        case 1, 3, 5, 7, 8, 10, 12: return 31
        case 4, 6, 9, 11: return 30
        case 2:
            let leap = (year % 4 == 0 && year % 100 != 0) || year % 400 == 0
            return leap ? 29 : 28
        default: return 0
        }
    }
}

// =====================================================================
// NSPredicate — format parser + evaluator (subset of Cocoa NSPredicate)
// =====================================================================
//
// Supported format syntax:
//   comparisons: ==, =, !=, <>, <, <=, >, >=, BETWEEN, IN, CONTAINS,
//                BEGINSWITH, ENDSWITH, LIKE, MATCHES
//   logic:       AND, OR, NOT, parentheses
//   literals:    numbers (int/float), "strings" / 'strings', YES/NO/TRUE/FALSE,
//                nil/NULL, arrays (a, b), {a, b} for BETWEEN
//   key paths:   identifier(.identifier)* ; %@ %d %f %K argument substitution
//   functions:   count(x), length(x), lowercase(x), uppercase(x), abs(x),
//                now(), floor(x), ceiling(x)
//   options:     [c] case-insensitive, [d] diacritic-insensitive
//   constants:   TRUEPREDICATE, FALSEPREDICATE
// Evaluation resolves keys against NSDictionary (objectForKey:) or, for other
// NSObjects, via a KVC-style lookup of common accessors.

public indirect enum _PVal {
    case null
    case bool(Bool)
    case int(Int64)
    case double(Double)
    case string(String)
    case array([_PVal])
    case key([String])
    case funcCall(String, [_PVal])
}

struct _PredArg {
    var key: [String]
    var value: _PVal
}

final class _PredContext {
    var args: [_PVal] = []
}

// ---- tokenizer ----

enum _PTok {
    case ident(String)
    case num(String)
    case str(String)
    case op(String)
    case lparen, rparen, comma, lbrace, rbrace, lbracket, rbracket, percent
}

func _pTokenize(_ s: String) -> [_PTok] {
    var out: [_PTok] = []
    let chars = Array(s)
    var i = 0
    while i < chars.count {
        let c = chars[i]
        if c == " " || c == "\t" || c == "\n" || c == "\r" { i += 1; continue }
        switch c {
        case "(": out.append(.lparen); i += 1
        case ")": out.append(.rparen); i += 1
        case ",": out.append(.comma); i += 1
        case "{": out.append(.lbrace); i += 1
        case "}": out.append(.rbrace); i += 1
        case "[": out.append(.lbracket); i += 1
        case "]": out.append(.rbracket); i += 1
        case "%":
            i += 1
            var spec = "%"
            while i < chars.count && chars[i].isNumber { spec.append(chars[i]); i += 1 }
            if i < chars.count { spec.append(chars[i]); i += 1 }
            out.append(.ident(spec))
        case "=":
            if i + 1 < chars.count && chars[i + 1] == "=" { out.append(.op("==")); i += 2 }
            else { out.append(.op("==")); i += 1 }
        case "!":
            if i + 1 < chars.count && chars[i + 1] == "=" { out.append(.op("!=")); i += 2 }
            else { out.append(.op("!")); i += 1 }
        case "<":
            if i + 1 < chars.count && chars[i + 1] == "=" { out.append(.op("<=")); i += 2 }
            else if i + 1 < chars.count && chars[i + 1] == ">" { out.append(.op("!=")); i += 2 }
            else { out.append(.op("<")); i += 1 }
        case ">":
            if i + 1 < chars.count && chars[i + 1] == "=" { out.append(.op(">=")); i += 2 }
            else { out.append(.op(">")); i += 1 }
        case "\"", "'":
            let q = c
            i += 1
            var str = ""
            while i < chars.count && chars[i] != q {
                if chars[i] == "\\" && i + 1 < chars.count {
                    i += 1
                    switch chars[i] {
                    case "n": str.append("\n")
                    case "t": str.append("\t")
                    case "r": str.append("\r")
                    case "\\": str.append("\\")
                    case "\"": str.append("\"")
                    case "'": str.append("'")
                    default: str.append(chars[i])
                    }
                    i += 1
                } else { str.append(chars[i]); i += 1 }
            }
            if i < chars.count { i += 1 }
            out.append(.str(str))
        case "-", "+":
            if i + 1 < chars.count && (chars[i + 1].isNumber || chars[i + 1] == ".") {
                var t = String(c); i += 1
                while i < chars.count && (chars[i].isNumber || chars[i] == "." || chars[i] == "e" || chars[i] == "E") { t.append(chars[i]); i += 1 }
                out.append(.num(t))
            } else { out.append(.op(String(c))); i += 1 }
        default:
            if c.isNumber {
                var t = ""
                while i < chars.count && (chars[i].isNumber || chars[i] == "." || chars[i] == "e" || chars[i] == "E" || ((chars[i] == "+" || chars[i] == "-") && i > 0 && (chars[i - 1] == "e" || chars[i - 1] == "E"))) { t.append(chars[i]); i += 1 }
                out.append(.num(t))
            } else if c.isLetter || c == "_" || c == "@" || c == "$" || c == "#" {
                var t = ""
                while i < chars.count && (chars[i].isLetter || chars[i].isNumber || chars[i] == "_" || chars[i] == "." || chars[i] == "@" || chars[i] == "$" || chars[i] == "#") {
                    // stop at dot followed by non-letter (e.g. "1.5" handled as num)
                    t.append(chars[i]); i += 1
                }
                out.append(.ident(t))
            } else {
                out.append(.op(String(c))); i += 1
            }
        }
    }
    return out
}

// ---- parser ----

struct _PParser {
    let toks: [_PTok]
    var pos: Int = 0
    var args: [_PVal] = []
    var argCursor: Int = 0

    init(_ fmt: String, args: [_PVal]) {
        self.toks = _pTokenize(fmt)
        self.args = args
    }

    mutating func peek() -> _PTok? { return pos < toks.count ? toks[pos] : nil }
    mutating func next() -> _PTok? { defer { pos += 1 }; return pos < toks.count ? toks[pos] : nil }
    mutating func isIdent(_ s: String) -> Bool {
        if let t = peek(), case .ident(let id) = t, id.uppercased() == s { return true }
        return false
    }
    mutating func isOp(_ s: String) -> Bool {
        if let t = peek(), case .op(let o) = t, o == s { return true }
        return false
    }

    mutating func parseExpr() -> _PVal? { return parseOr() }

    mutating func parseOr() -> _PVal? {
        guard var left = parseAnd() else { return nil }
        while isIdent("OR") {
            _ = next()
            guard let right = parseAnd() else { return nil }
            left = .funcCall("__or", [left, right])
        }
        return left
    }
    mutating func parseAnd() -> _PVal? {
        guard var left = parseNot() else { return nil }
        while isIdent("AND") {
            _ = next()
            guard let right = parseNot() else { return nil }
            left = .funcCall("__and", [left, right])
        }
        return left
    }
    mutating func parseNot() -> _PVal? {
        if isIdent("NOT") { _ = next(); guard let e = parseNot() else { return nil }; return .funcCall("__not", [e]) }
        if isOp("!") { _ = next(); guard let e = parseNot() else { return nil }; return .funcCall("__not", [e]) }
        if let t = peek(), case .lparen = t {
            _ = next()
            guard let e = parseOr() else { return nil }
            if let t2 = peek(), case .rparen = t2 { _ = next() }
            return e
        }
        return parseComparison()
    }

    mutating func parseValue() -> _PVal? {
        guard let t = peek() else { return nil }
        switch t {
        case .num(let s):
            _ = next()
            if let i = Int64(s) { return .int(i) }
            if let d = _dwParseDouble(s) { return .double(d) }
            return .null
        case .str(let s):
            _ = next()
            return .string(s)
        case .lparen:
            _ = next()
            // parenthesised expression OR array literal
            var items: [_PVal] = []
            var isExpr = false
            if let first = parseOr() {
                if let p = peek(), case .comma = p {
                    items.append(first)
                    while let p2 = peek(), case .comma = p2 {
                        _ = next()
                        if let v = parseOr() { items.append(v) }
                    }
                } else { isExpr = true; items.append(first) }
            }
            if let p3 = peek(), case .rparen = p3 { _ = next() }
            return isExpr ? items[0] : .array(items)
        case .lbrace:
            _ = next()
            var items: [_PVal] = []
            while let p = peek(), !(isRbrace(p)) {
                if let v = parseValue() { items.append(v) }
                if let p2 = peek(), case .comma = p2 { _ = next() }
            }
            if let p3 = peek(), case .rbrace = p3 { _ = next() }
            return .array(items)
        case .percent:
            _ = next()
            guard let n = next(), case .ident(let spec) = n else { return .null }
            let s = spec.uppercased()
            let idx: Int
            if let v = Int(s.dropFirst()) { idx = v - 1 } else { idx = 0 }
            if idx >= 0 && idx < args.count { return args[idx] }
            return .null
        case .ident(let id):
            if id.hasPrefix("%") && id.count >= 2 {
                _ = next()
                let spec = id.dropFirst()
                let last = spec.last!
                let numPart = String(spec.dropLast())
                let idx: Int
                if let n = Int(numPart) { idx = n - 1 }
                else { idx = argCursor; argCursor += 1 }
                let v: _PVal = (idx >= 0 && idx < args.count) ? args[idx] : .null
                return v
            }
            let up = id.uppercased()
            if up == "YES" || up == "TRUE" { _ = next(); return .bool(true) }
            if up == "NO" || up == "FALSE" { _ = next(); return .bool(false) }
            if up == "AND" || up == "OR" || up == "NOT" { return nil }
            if up == "NIL" || up == "NULL" { _ = next(); return .null }
            if up == "TRUEPREDICATE" { _ = next(); return .bool(true) }
            if up == "FALSEPREDICATE" { _ = next(); return .bool(false) }
            _ = next()
            // function call?
            if let p = peek(), case .lparen = p {
                _ = next()
                var args2: [_PVal] = []
                if let p2 = peek(), case .rparen = p2 {
                    _ = next()
                } else {
                    while let v = parseValue() {
                        args2.append(v)
                        if let p3 = peek(), case .comma = p3 { _ = next(); continue }
                        break
                    }
                    if let p4 = peek(), case .rparen = p4 { _ = next() }
                }
                return .funcCall(id.lowercased(), args2)
            }
            if id.hasPrefix("@") { return .key([String(id.dropFirst())]) }
            if id.hasPrefix("$") { return .key([String(id.dropFirst())]) }
            return .key(id.split(separator: ".").map(String.init))
        default:
            return nil
        }
    }
    func isRbrace(_ t: _PTok) -> Bool { if case .rbrace = t { return true }; return false }

    mutating func parseComparison() -> _PVal? {
        guard let lhs = parseValue() else { return nil }
        guard let t = peek() else { return lhs }
        var op = ""
        if case .op(let o) = t { op = o }
        else if case .ident(let id) = t { op = id.uppercased() }
        let known: Set<String> = ["==", "!=", "<", "<=", ">", ">=", "BETWEEN", "IN", "CONTAINS", "BEGINSWITH", "ENDSWITH", "LIKE", "MATCHES"]
        if !known.contains(op) { return lhs }
        _ = next()
        var options = ""
        // Cocoa allows OP[c] rhs (options immediately after the operator).
        if let p = peek(), case .lbracket = p {
            _ = next()
            while let q = peek(), !isRBracket(q) {
                if case .ident(let o) = q { options += o.lowercased() + " " }
                _ = next()
            }
            if let p2 = peek(), isRBracket(p2) { _ = next() }
        }
        var rhs = parseValue() ?? .null
        if op == "BETWEEN" {
            // BETWEEN expects {a, b}; parseValue already returns .array
        }
        if isIdent("OPTIONS") {
            _ = next()
            if let p = peek(), case .lbracket = p {
                _ = next()
                while let q = peek(), !isRBracket(q) {
                    if case .ident(let o) = q { options += o.lowercased() + " " }
                    _ = next()
                }
                if let p2 = peek(), isRBracket(p2) { _ = next() }
            }
        }
        return .funcCall("__cmp", [.string(op), .string(options), lhs, rhs])
    }
    func isRBracket(_ t: _PTok) -> Bool { if case .rbracket = t { return true }; return false }
}

// ---- evaluation ----

func _pResolveKey(_ path: [String], _ obj: AnyObject?) -> _PVal {
    guard let obj else { return .null }
    if let d = obj as? NSDictionary {
        var cur: NSObject? = d
        for comp in path {
            guard let c = cur else { return .null }
            if let dd = c as? NSDictionary {
                cur = dd.objectForKey(NSString(utf8String: comp))
            } else { return .null }
        }
        return _pFromObj(cur)
    }
    // Generic NSObject: try accessors (intValue, doubleValue, length, utf8String)
    if path.count == 1 {
        let key = path[0]
        let sel = key + "\0"
        let p = Unmanaged.passUnretained(obj).toOpaque()
        // Try the KVC `valueForKey:` first (covers NSManagedObject attributes
        // and declared properties); fall back to a zero-arg getter.
        if _responds(obj, "valueForKey:") {
            let keyObj = NSString(utf8String: key + "\0")
            if let v = _sendSelector(obj, "valueForKey:", keyObj) {
                let val = Unmanaged<AnyObject>.fromOpaque(v).takeUnretainedValue()
                let pv = _pFromObj(val)
                if case .null = pv {} else { return pv }
            }
        }
        if _responds(obj, key) {
            let r = sel.withCString { s in dw_objc_msg0(UnsafeRawPointer(p), s) }
            if r != nil { return _pFromObj(Unmanaged<AnyObject>.fromOpaque(UnsafeRawPointer(r)!).takeUnretainedValue()) }
        }
        if _responds(obj, "valueForKey:") {
            let keyObj = NSString(utf8String: key + "\0")
            if let v = _sendSelector(obj, "valueForKey:", keyObj) {
                return _pFromObj(Unmanaged<AnyObject>.fromOpaque(v).takeUnretainedValue())
            }
        }
    }
    return .null
}

func _pFromObj(_ o: AnyObject?) -> _PVal {
    guard let o else { return .null }
    let rawO = UnsafeRawPointer(Unmanaged.passUnretained(o).toOpaque())
    if dw_objc_isKindOf(rawO, "NSConstantString") {
        let p = rawO.assumingMemoryBound(to: UInt8.self).advanced(by: 16)
        let cstr = p.withMemoryRebound(to: UnsafePointer<CChar>?.self, capacity: 1) { $0.pointee }
        if let cstr { return .string(String(cString: cstr)) }
        return .null
    }
    if let s = o as? NSString { return .string(String(cString: s.utf8String!)) }
    if let n = o as? NSNumber {
        if n.isFloat() != 0 { return .double(n.doubleValue) }
        return .int(Int64(n.intValue))
    }
    if let a = o as? NSArray {
        var items: [_PVal] = []
        for i in 0..<a.count() { if let v = a.objectAt(i) { items.append(_pFromObj(v)) } }
        return .array(items)
    }
    if o is NSNull { return .null }
    if let s = o as? NSString { return .string(String(cString: s.utf8String!)) }
    return .null
}

func _pNum(_ v: _PVal) -> Double? {
    switch v {
    case .int(let i): return Double(i)
    case .double(let d): return d
    case .string(let s): return _dwParseDouble(s)
    case .bool(let b): return b ? 1 : 0
    default: return nil
    }
}

func _pStr(_ v: _PVal) -> String? {
    switch v {
    case .string(let s): return s
    case .int(let i): return String(i)
    case .double(let d): return String(d)
    case .bool(let b): return b ? "1" : "0"
    default: return nil
    }
}

func _pTruth(_ v: _PVal) -> Bool {
    switch v {
    case .bool(let b): return b
    case .int(let i): return i != 0
    case .double(let d): return d != 0
    case .string(let s): return !s.isEmpty
    case .array(let a): return !a.isEmpty
    case .null: return false
    default: return true
    }
}

func _pWildcard(_ pattern: String, _ s: String, caseInsensitive: Bool) -> Bool {
    let p = Array(pattern), t = Array(s)
    var dp = [Bool](repeating: false, count: t.count + 1)
    dp[0] = true
    for pc in p {
        var ndp = [Bool](repeating: false, count: t.count + 1)
        if pc == "*" {
            var seen = false
            for j in 0...t.count { if dp[j] { seen = true }; ndp[j] = seen }
        } else if pc == "?" {
            for j in 1...t.count { ndp[j] = dp[j - 1] }
        } else {
            for j in 1...t.count {
                let a = caseInsensitive ? String(pc).lowercased() : String(pc)
                let b = caseInsensitive ? String(t[j - 1]).lowercased() : String(t[j - 1])
                ndp[j] = dp[j - 1] && a == b
            }
        }
        dp = ndp
    }
    return dp[t.count]
}

func _pEval(_ e: _PVal, _ obj: AnyObject?, _ ctx: _PredContext) -> _PVal {
    switch e {
    case .key(let path):
        if path.count == 1 && path[0] == "SELF" { return _pFromObj(obj) }
        if path.count == 1 && path[0] == "self" { return _pFromObj(obj) }
        return _pResolveKey(path, obj)
    case .funcCall(let name, let args):
        switch name {
        case "__or":
            if args.count == 2 { return .bool(_pTruth(_pEval(args[0], obj, ctx)) || _pTruth(_pEval(args[1], obj, ctx))) }
            return .bool(false)
        case "__and":
            if args.count == 2 { return .bool(_pTruth(_pEval(args[0], obj, ctx)) && _pTruth(_pEval(args[1], obj, ctx))) }
            return .bool(false)
        case "__not":
            if args.count == 1 { return .bool(!_pTruth(_pEval(args[0], obj, ctx))) }
            return .bool(false)
        case "__cmp":
            guard args.count == 4, case .string(let op) = args[0], case .string(let opts) = args[1] else { return .bool(false) }
            let ci = opts.contains("c")
            let l = _pEval(args[2], obj, ctx)
            let r = _pEval(args[3], obj, ctx)
            return .bool(_pCompare(op, ci, l, r))
        case "count":
            let v = args.count > 0 ? _pEval(args[0], obj, ctx) : .null
            switch v {
            case .array(let a): return .int(Int64(a.count))
            case .string(let s): return .int(Int64(s.count))
            case .null: return .int(0)
            default: return .int(1)
            }
        case "length":
            if case .string(let s) = _pEval(args[0], obj, ctx) { return .int(Int64(s.count)) }
            return .int(0)
        case "lowercase":
            if case .string(let s) = _pEval(args[0], obj, ctx) { return .string(s.lowercased()) }
            return .null
        case "uppercase":
            if case .string(let s) = _pEval(args[0], obj, ctx) { return .string(s.uppercased()) }
            return .null
        case "abs":
            if let d = _pNum(_pEval(args[0], obj, ctx)) { return .double(Swift.abs(d)) }
            return .null
        case "floor":
            if let d = _pNum(_pEval(args[0], obj, ctx)) { return .double(d.rounded(.down)) }
            return .null
        case "ceiling":
            if let d = _pNum(_pEval(args[0], obj, ctx)) { return .double(d.rounded(.up)) }
            return .null
        case "now":
            return .double(dw_time_interval_since_1970())
        default:
            return .null
        }
    default:
        return e
    }
}

func _pCompare(_ op: String, _ ci: Bool, _ l: _PVal, _ r: _PVal) -> Bool {
    switch op {
    case "==": return _pEqual(l, r, ci)
    case "!=": return !_pEqual(l, r, ci)
    case "<", "<=", ">", ">=":
        if let a = _pNum(l), let b = _pNum(r) {
            switch op {
            case "<": return a < b
            case "<=": return a <= b
            case ">": return a > b
            default: return a >= b
            }
        }
        let a = _pStr(l) ?? "", b = _pStr(r) ?? ""
        let x = ci ? a.lowercased() : a, y = ci ? b.lowercased() : b
        switch op {
        case "<": return x < y
        case "<=": return x <= y
        case ">": return x > y
        default: return x >= y
        }
    case "BETWEEN":
        if case .array(let a) = r, a.count == 2, let v = _pNum(l), let lo = _pNum(a[0]), let hi = _pNum(a[1]) {
            return v >= lo && v <= hi
        }
        return false
    case "IN":
        if case .array(let a) = r {
            for item in a { if _pEqual(l, item, ci) { return true } }
            return false
        }
        if let ls = _pStr(l), let rs = _pStr(r) {
            let x = ci ? ls.lowercased() : ls, y = ci ? rs.lowercased() : rs
            return y.contains(x)
        }
        return false
    case "CONTAINS":
        if let ls = _pStr(l), let rs = _pStr(r) {
            let x = ci ? ls.lowercased() : ls, y = ci ? rs.lowercased() : rs
            return x.contains(y)
        }
        if case .array(let a) = l, let rs = _pStr(r) {
            for item in a { if let s = _pStr(item), (ci ? s.lowercased() == rs.lowercased() : s == rs) { return true } }
        }
        return false
    case "BEGINSWITH":
        guard let ls = _pStr(l), let rs = _pStr(r) else { return false }
        return ci ? ls.lowercased().hasPrefix(rs.lowercased()) : ls.hasPrefix(rs)
    case "ENDSWITH":
        guard let ls = _pStr(l), let rs = _pStr(r) else { return false }
        return ci ? ls.lowercased().hasSuffix(rs.lowercased()) : ls.hasSuffix(rs)
    case "LIKE":
        guard let ls = _pStr(l), let rs = _pStr(r) else { return false }
        return _pWildcard(rs, ls, caseInsensitive: ci)
    case "MATCHES":
        guard let ls = _pStr(l), let rs = _pStr(r) else { return false }
        // Full-string match; supports regex-ish ^...$ and .* as a subset.
        var pat = rs
        if pat.hasPrefix("^") { pat.removeFirst() }
        if pat.hasSuffix("$") { pat.removeLast() }
        // translate simple regex to wildcard form when it only uses .* and .+
        var w = ""
        var i = pat.startIndex
        while i < pat.endIndex {
            let c = pat[i]
            if c == "." && pat.index(after: i) < pat.endIndex {
                let n = pat[pat.index(after: i)]
                if n == "*" { w += "*"; i = pat.index(i, offsetBy: 2); continue }
                if n == "+" { w += "?"; w += "*"; i = pat.index(i, offsetBy: 2); continue }
                if n == "?" { w += "?"; i = pat.index(i, offsetBy: 2); continue }
            }
            if c == "\\" && pat.index(after: i) < pat.endIndex { i = pat.index(after: i); w.append(pat[i]); i = pat.index(after: i); continue }
            w.append(c); i = pat.index(after: i)
        }
        return _pWildcard(w, ls, caseInsensitive: ci)
    default:
        return false
    }
}

func _pEqual(_ l: _PVal, _ r: _PVal, _ ci: Bool) -> Bool {
    switch (l, r) {
    case (.null, .null): return true
    case (.null, _), (_, .null): return false
    case (.int(let a), .int(let b)): return a == b
    case (.double(let a), .double(let b)): return a == b
    case (.int(let a), .double(let b)): return Double(a) == b
    case (.double(let a), .int(let b)): return a == Double(b)
    case (.bool(let a), .bool(let b)): return a == b
    case (.string(let a), .string(let b)): return ci ? a.lowercased() == b.lowercased() : a == b
    default:
        if let a = _pNum(l), let b = _pNum(r) { return a == b }
        if let a = _pStr(l), let b = _pStr(r) { return ci ? a.lowercased() == b.lowercased() : a == b }
        return false
    }
}

// ---- public NSPredicate / NSCompoundPredicate ----

@objc(NSPredicate)
public class NSPredicate: NSObject {
    @objc public init?(coder: NSCoder) { super.init(); return nil }
    var root: _PVal = .bool(true)
    var ctx: _PredContext = _PredContext()
    var formatString: String = ""

    @objc public override init() { super.init() }

    public class func predicateWithFormat(_ fmt: String, args: [_PVal]) -> NSPredicate {
        let p = NSPredicate()
        p.formatString = fmt
        let c = _PredContext()
        c.args = args
        p.ctx = c
        var parser = _PParser(fmt, args: args)
        p.root = parser.parseExpr() ?? .bool(false)
        return p
    }

    @objc public class func predicateWithValue(_ v: Int32) -> NSPredicate {
        let p = NSPredicate()
        p.root = .bool(v != 0)
        return p
    }

    /// `predicateWithFormat:` with an NSString format and no arguments.
    @objc(predicateWithFormat:)
    public class func predicateWithFormatC(_ fmt: UnsafePointer<CChar>?) -> NSPredicate {
        // ObjC callers pass an NSString*; constant strings have a different
        // layout, so read the UTF8 pointer out of the object directly.
        if let fmt {
            let raw = UnsafeRawPointer(fmt)
            if dw_objc_isKindOf(raw, "NSConstantString") {
                let cstr = raw.advanced(by: 16).assumingMemoryBound(to: UnsafePointer<CChar>?.self).pointee
                return predicateWithFormat(cstr.map { String(cString: $0) } ?? "TRUEPREDICATE", args: [])
            }
            if dw_objc_isKindOf(raw, "NSString") {
                let o = Unmanaged<NSObject>.fromOpaque(raw).takeUnretainedValue()
                if let s = o as? NSString, let c = s.utf8String {
                    return predicateWithFormat(String(cString: c), args: [])
                }
            }
            return predicateWithFormat(String(cString: fmt), args: [])
        }
        return predicateWithFormat("TRUEPREDICATE", args: [])
    }

    /// `predicateWithFormat:argumentArray:` — ObjC callers pass varargs as an array.
    @objc(predicateWithFormat:argumentArray:)
    public class func predicateWithFormatArgs(_ fmt: UnsafePointer<CChar>?, _ args: NSArray?) -> NSPredicate {
        var fmtStr = "TRUEPREDICATE"
        if let fmt {
            let raw = UnsafeRawPointer(fmt)
            if dw_objc_isKindOf(raw, "NSConstantString") {
                let cstr = raw.advanced(by: 16).assumingMemoryBound(to: UnsafePointer<CChar>?.self).pointee
                fmtStr = cstr.map { String(cString: $0) } ?? fmtStr
            } else if dw_objc_isKindOf(raw, "NSString") {
                let o = Unmanaged<NSObject>.fromOpaque(raw).takeUnretainedValue()
                if let os = o as? NSString, let c = os.utf8String { fmtStr = String(cString: c) }
            } else {
                fmtStr = String(cString: fmt)
            }
        }
        let s = fmtStr
        var vals: [_PVal] = []
        if let args {
            for i in 0..<args.count() {
                if let o = args.objectAt(i) { vals.append(_pFromObj(o)) }
            }
        }
        var out = ""
        var vi = 0
        var idx = s.startIndex
        while idx < s.endIndex {
            if s[idx] == "%" {
                let next = s.index(after: idx)
                if next < s.endIndex {
                    let c = s[next]
                    if c == "@" || c == "d" || c == "i" || c == "f" || c == "s" {
                        if vi < vals.count {
                            switch vals[vi] {
                            case .string(let x): out += "\"\(x)\""
                            case .double(let x): out += "\(x)"
                            case .int(let x): out += "\(x)"
                            default: out += "nil"
                            }
                        } else { out += "nil" }
                        vi += 1
                        idx = s.index(after: next)
                        continue
                    }
                }
            }
            out.append(s[idx])
            idx = s.index(after: idx)
        }
        return predicateWithFormat(out, args: vals)
    }

    @objc public func evaluateWithObject(_ obj: NSObject?) -> Int32 {
        let v = _pEval(root, obj, ctx)
        return _pTruth(v) ? 1 : 0
    }

    @objc public var predicateFormat: String { return formatString }
    @objc public func predicateFormatValue() -> NSString { return NSString(utf8String: formatString) }

    @objc public func compoundPredicateType() -> Int { return 0 }
}

@objc(NSCompoundPredicate)
public class NSCompoundPredicate: NSPredicate {
    @objc public override init?(coder: NSCoder) { super.init(coder: coder) }
    // 0 = And, 1 = Or, 2 = Not
    public var kind: Int = 0
    public var subpredicates: [NSPredicate] = []

    public init(type: Int, subpredicates: [NSPredicate]) {
        super.init()
        self.kind = type
        self.subpredicates = subpredicates
    }
    @objc public class func andPredicateWithSubpredicates(_ ps: NSArray) -> NSCompoundPredicate {
        return NSCompoundPredicate(type: 0, subpredicates: NSPredicate.list(ps))
    }
    @objc public class func orPredicateWithSubpredicates(_ ps: NSArray) -> NSCompoundPredicate {
        return NSCompoundPredicate(type: 1, subpredicates: NSPredicate.list(ps))
    }
    @objc public class func notPredicateWithSubpredicate(_ p: NSPredicate) -> NSCompoundPredicate {
        return NSCompoundPredicate(type: 2, subpredicates: [p])
    }
    @objc public override func evaluateWithObject(_ obj: NSObject?) -> Int32 {
        switch kind {
        case 0:
            for p in subpredicates { if p.evaluateWithObject(obj) == 0 { return 0 } }
            return 1
        case 1:
            for p in subpredicates { if p.evaluateWithObject(obj) != 0 { return 1 } }
            return 0
        default:
            return subpredicates.first?.evaluateWithObject(obj) == 0 ? 1 : 0
        }
    }
}

extension NSPredicate {
    static func list(_ a: NSArray) -> [NSPredicate] {
        var out: [NSPredicate] = []
        for i in 0..<a.count() { if let p = a.objectAt(i) as? NSPredicate { out.append(p) } }
        return out
    }
    /// Helper for Swift callers: builds a predicate with typed args.
    public class func predicate(_ fmt: String, _ args: [Any]) -> NSPredicate {
        var vals: [_PVal] = []
        for a in args {
            if let s = a as? String { vals.append(.string(s)) }
            else if let i = a as? Int { vals.append(.int(Int64(i))) }
            else if let i = a as? Int64 { vals.append(.int(i)) }
            else if let d = a as? Double { vals.append(.double(d)) }
            else if let b = a as? Bool { vals.append(.bool(b)) }
            else { vals.append(.null) }
        }
        return predicateWithFormat(fmt, args: vals)
    }
}

// =====================================================================
// NSIndexSet / NSMutableIndexSet
// =====================================================================

@objc(NSIndexSet)
public class NSIndexSet: NSObject {
    public var indexes: [Int] = []

    @objc public override init() { super.init() }
    public init(indexes: [Int]) {
        super.init()
        self.indexes = indexes
    }
    @objc public class func indexSetWithIndex(_ i: Int) -> NSIndexSet {
        return NSIndexSet(indexes: [i])
    }
    public class func indexSetWithIndexesInRange(_ r: NSRange) -> NSIndexSet {
        return NSIndexSet(indexes: Array(r.location..<(r.location + r.length)))
    }
    @objc public func count() -> Int { return indexes.count }
    @objc public var firstIndex: Int { return indexes.first ?? NSNotFound }
    @objc public func firstIndexValue() -> Int { return firstIndex }
    @objc public var lastIndex: Int { return indexes.last ?? NSNotFound }
    @objc public func lastIndexValue() -> Int { return lastIndex }
    @objc public func containsIndex(_ i: Int) -> Int32 { return indexes.contains(i) ? 1 : 0 }
    @objc public func indexAt(_ pos: Int) -> Int { return pos >= 0 && pos < indexes.count ? indexes[pos] : NSNotFound }
    @objc public func indexGreaterThanOrEqualToIndex(_ i: Int) -> Int {
        return indexes.first(where: { $0 >= i }) ?? NSNotFound
    }
    @objc public func indexLessThanOrEqualToIndex(_ i: Int) -> Int {
        return indexes.last(where: { $0 <= i }) ?? NSNotFound
    }
    @objc public func enumerateIndexes(_ block: @escaping @convention(block) (Int) -> Void) {
        for i in indexes { block(i) }
    }
    @objc public func isEqualToIndexSet(_ other: NSIndexSet) -> Int32 {
        return indexes == other.indexes ? 1 : 0
    }
}

@objc(NSMutableIndexSet)
public class NSMutableIndexSet: NSIndexSet {
    @objc public override init() { super.init() }
    @objc public func addIndex(_ i: Int) {
        if !indexes.contains(i) { indexes.append(i); indexes.sort() }
    }
    @objc public func addIndexes(_ other: NSIndexSet) {
        for i in other.indexes { if !indexes.contains(i) { indexes.append(i) } }
        indexes.sort()
    }
    @objc public func removeIndex(_ i: Int) {
        indexes.removeAll { $0 == i }
    }
    @objc public func removeAllIndexes() { indexes.removeAll() }
    public func addIndexesInRange(_ r: NSRange) {
        for i in r.location..<(r.location + r.length) { if !indexes.contains(i) { indexes.append(i) } }
        indexes.sort()
    }
    public func removeIndexesInRange(_ r: NSRange) {
        indexes.removeAll { $0 >= r.location && $0 < r.location + r.length }
    }
    @objc public func shiftIndexesStartingAtIndex(_ start: Int, by delta: Int) {
        indexes = indexes.map { $0 >= start ? $0 + delta : $0 }
    }
}

/// `NSRange`-like struct for the ObjC surface (Foundation's NSRange is a C struct;
/// Swift's Foundation re-exports it; our module defines it for Swift callers).
public struct NSRange: Equatable {
    public var location: Int
    public var length: Int
    public init() { self.location = 0; self.length = 0 }
    public init(location: Int, length: Int) { self.location = location; self.length = length }
    public static let notFound = NSRange(location: 0x7fffffff, length: 0)
}
public let NSNotFound: Int = 0x7fffffff

// =====================================================================
// NSAttributedString (basic: string + attributes per range)
// =====================================================================

/// NSTextAttachment — attachment wrapper used with NSAttachmentAttributeName.
@objc(NSTextAttachment)
public class NSTextAttachment: NSObject {
    public var contents: NSData? = nil
    public var fileName: String? = nil
    public var bounds: NSRange = NSRange(location: 0, length: 0)

    @objc public override init() { super.init() }
    @objc(initWithData:ofType:) public init(data: NSData?, ofType type: NSString?) {
        super.init()
        contents = data
        if let t = type?.utf8String { fileName = String(cString: t) }
    }
    @objc public func contentsData() -> NSData? { return contents }
    @objc public func fileType() -> NSString? {
        if let f = fileName { return NSString(utf8String: f) }
        return nil
    }
    @objc public func setBounds(_ loc: Int, _ len: Int) { bounds = NSRange(location: loc, length: len) }
    @objc public func boundsLocation() -> Int { return bounds.location }
    @objc public func boundsLength() -> Int { return bounds.length }
    @objc public class func textAttachment(with data: NSData?, ofType type: NSString?) -> NSTextAttachment {
        return NSTextAttachment(data: data, ofType: type)
    }
}

/// Attributed-string attribute name constants (Apple NSString values).
public enum NSAttributedStringKey {
    public static let font = "NSFont"
    public static let foregroundColor = "NSColor"
    public static let backgroundColor = "NSBackgroundColor"
    public static let attachment = "NSAttachment"
    public static let link = "NSLink"
    public static let paragraphStyle = "NSParagraphStyle"
    public static let underlineStyle = "NSUnderline"
    public static let kern = "NSKern"
    public static let baselineOffset = "NSBaselineOffset"
}

@objc(NSAttributedString)
public class NSAttributedString: NSObject {
    public var stringValue: String = ""
    /// Attribute runs, sorted by location, non-overlapping.
    public var runs: [(NSRange, NSDictionary)] = []

    @objc public override init() { super.init() }
    public init(string: String) {
        super.init()
        self.stringValue = string
    }
    public init(string: String, attributes: NSDictionary?) {
        super.init()
        self.stringValue = string
        if let attributes, string.count > 0 {
            self.runs = [(NSRange(location: 0, length: string.count), attributes)]
        }
    }
    @objc(initWithString:)
    public convenience init(stringPtr: UnsafePointer<CChar>?) {
        self.init(string: stringPtr == nil ? "" : String(cString: stringPtr!))
    }
    @objc(initWithString:attributes:)
    public convenience init(stringPtr: UnsafePointer<CChar>?, attributes: NSDictionary?) {
        self.init(string: stringPtr == nil ? "" : String(cString: stringPtr!), attributes: attributes)
    }
    @objc public var string: String { return stringValue }
    @objc public var length: Int { return stringValue.count }
    /// `attributedStringWithAttachment:` class helper.
    @objc(attributedStringWithAttachment:)
    public class func attributedString(with attachment: NSTextAttachment) -> NSAttributedString {
        let d = NSDictionary()
        d.setObject(attachment, forKey: NSString(utf8String: "NSAttachment"))
        let s = NSAttributedString(string: "\u{FFFC}", attributes: d)
        return s
    }
    @objc public func attachmentAt(_ i: Int) -> NSTextAttachment? {
        if let v = attribute(NSString(utf8String: "NSAttachment"), atIndex: i) {
            return dwAs(v, "NSTextAttachment", NSTextAttachment.self)
        }
        return nil
    }
    @objc public func containsAttachments() -> Int32 {
        for (_, d) in runs { if d.objectForKey(NSString(utf8String: "NSAttachment")) != nil { return 1 } }
        return 0
    }
    @objc public func lengthInUTF16() -> Int { return stringValue.utf16.count }
    /// `enumerateAttributesInRange:options:usingBlock:` — invokes the block for
    /// each run intersecting `range` (clipped to the range).
    public func enumerateAttributes(in range: NSRange, options: Int, usingBlock block: @escaping (NSDictionary, NSRange, UnsafeMutablePointer<Int32>) -> Void) {
        let end = min(stringValue.count, range.location + range.length)
        var stop: Int32 = 0
        for (r, d) in runs {
            if stop != 0 { break }
            let lo = max(r.location, range.location)
            let hi = min(r.location + r.length, end)
            if lo < hi {
                var s: Int32 = 0
                block(d, NSRange(location: lo, length: hi - lo), &s)
                stop = s
            }
        }
    }
    /// `enumerateAttribute:inRange:options:usingBlock:`
    public func enumerateAttribute(_ name: NSString, in range: NSRange, options: Int, usingBlock block: @escaping (NSObject?, NSRange, UnsafeMutablePointer<Int32>) -> Void) {
        enumerateAttributes(in: range, options: options) { d, r, stop in
            block(d.objectForKey(name), r, stop)
        }
    }

    /// Attribute dictionary covering `i` (nil when no attributes at that index).
    @objc public func attributesAtIndex(_ i: Int) -> NSDictionary? {
        for (r, d) in runs {
            if i >= r.location && i < r.location + r.length { return d }
        }
        return nil
    }
    /// Swift API: attributes(at:effectiveRange:)
    public func attributes(at i: Int, effectiveRange range: UnsafeMutablePointer<NSRange>?) -> NSDictionary? {
        for (r, d) in runs {
            if i >= r.location && i < r.location + r.length {
                if let range { range.pointee = r }
                return d
            }
        }
        if let range {
            let end = i < stringValue.count ? i + 1 : stringValue.count
            range.pointee = NSRange(location: i, length: max(0, end - i))
        }
        return nil
    }
    @objc public func attribute(_ name: NSString, atIndex i: Int) -> NSObject? {
        guard let d = attributesAtIndex(i) else { return nil }
        return d.objectForKey(name)
    }
    public func attribute(_ name: NSString, at i: Int, effectiveRange range: UnsafeMutablePointer<NSRange>?) -> NSObject? {
        guard let d = attributes(at: i, effectiveRange: range) else { return nil }
        return d.objectForKey(name)
    }
    /// Run dictionary list as (range, attrs) pairs (Swift callers / tests).
    public func enumerateAttributeRuns(_ body: (NSRange, NSDictionary) -> Void) {
        for (r, d) in runs where r.length > 0 { body(r, d) }
    }
    public func rangeOfString(_ s: NSString) -> NSRange {
        guard let p = s.utf8String else { return NSRange(location: NSNotFound, length: 0) }
        let needle = String(cString: p)
        let hay = Array(stringValue), nd = Array(needle)
        if nd.isEmpty { return NSRange(location: 0, length: 0) }
        if hay.count >= nd.count {
            for i in 0...(hay.count - nd.count) {
                if Array(hay[i..<i + nd.count]) == nd { return NSRange(location: i, length: nd.count) }
            }
        }
        return NSRange(location: NSNotFound, length: 0)
    }
}

private func copyAttrs(_ d: NSDictionary) -> NSDictionary {
    let out = NSDictionary()
    let keys = d.allKeysArray()
    for i in 0..<keys.count() {
        if let ko = keys.objectAt(i), let k = dwAs(ko, "NSString", NSString.self), let v = d.objectForKey(k) {
            out.setObject(v, forKey: k)
        }
    }
    return out
}

private func attrsEqual(_ a: NSDictionary, _ b: NSDictionary) -> Bool {
    if a.count() != b.count() { return false }
    let keys = a.allKeysArray()
    for i in 0..<keys.count() {
        guard let ko = keys.objectAt(i), let k = dwAs(ko, "NSString", NSString.self), let va = a.objectForKey(k), let vb = b.objectForKey(k) else { return false }
        let ra = UnsafeRawPointer(Unmanaged.passUnretained(va).toOpaque())
        let rb = UnsafeRawPointer(Unmanaged.passUnretained(vb).toOpaque())
        if dw_objc_isKindOf(ra, "NSString") && dw_objc_isKindOf(rb, "NSString") {
            if (va as! NSString).isEqualToString(vb as! NSString) == 0 { return false }
        } else if dw_objc_isKindOf(ra, "NSNumber") && dw_objc_isKindOf(rb, "NSNumber") {
            if (va as! NSNumber).isEqualToNumber(vb as! NSNumber) == 0 { return false }
        } else if va !== vb { return false }
    }
    return true
}

@objc(NSMutableAttributedString)
public class NSMutableAttributedString: NSAttributedString {
    public override init() { super.init() }
    public override init(string: String) { super.init(string: string) }
    public override init(string: String, attributes: NSDictionary?) { super.init(string: string, attributes: attributes) }

    /// Split runs so that `range` is covered by whole runs.
    private func split(at loc: Int) {
        if loc <= 0 { return }
        var out: [(NSRange, NSDictionary)] = []
        for (r, d) in runs {
            let end = r.location + r.length
            if loc > r.location && loc < end {
                out.append((NSRange(location: r.location, length: loc - r.location), d))
                out.append((NSRange(location: loc, length: end - loc), d))
            } else {
                out.append((r, d))
            }
        }
        runs = out
    }
    private func normalize() {
        let total = stringValue.count
        var filtered: [(NSRange, NSDictionary)] = []
        for (r, d) in runs {
            let loc = max(0, r.location)
            let end = min(total, r.location + r.length)
            if loc < end { filtered.append((NSRange(location: loc, length: end - loc), d)) }
        }
        filtered.sort { $0.0.location < $1.0.location }
        var merged: [(NSRange, NSDictionary)] = []
        for (r, d) in filtered {
            if let last = merged.last, last.0.location + last.0.length >= r.location, attrsEqual(last.1, d) {
                let loc = min(last.0.location, r.location)
                let end = max(last.0.location + last.0.length, r.location + r.length)
                merged[merged.count - 1] = (NSRange(location: loc, length: end - loc), last.1)
            } else {
                merged.append((r, d))
            }
        }
        runs = merged
    }

    public func setAttributes(_ attrs: NSDictionary?, range: NSRange) {
        split(at: range.location)
        split(at: range.location + range.length)
        let newAttrs = attrs.map { copyAttrs($0) } ?? NSDictionary()
        var out: [(NSRange, NSDictionary)] = []
        for (r, d) in runs {
            if r.location >= range.location && r.location + r.length <= range.location + range.length {
                out.append((r, newAttrs))
            } else {
                out.append((r, d))
            }
        }
        // range might not be covered by existing runs: add explicit runs for gaps
        if range.location + range.length <= stringValue.count && range.length > 0 {
            var covered = [Bool](repeating: false, count: range.length)
            for (r, _) in out {
                let lo = max(r.location, range.location)
                let hi = min(r.location + r.length, range.location + range.length)
                if lo < hi {
                    for i in lo..<hi {
                        if i - range.location < covered.count { covered[i - range.location] = true }
                    }
                }
            }
            var i = 0
            while i < range.length {
                if !covered[i] {
                    var j = i
                    while j < range.length && !covered[j] { j += 1 }
                    out.append((NSRange(location: range.location + i, length: j - i), newAttrs))
                    i = j
                } else { i += 1 }
            }
        }
        runs = out
        normalize()
    }

    public func addAttribute(_ name: NSString, value: NSObject, range: NSRange) {
        addAttributes(NSDictionary(), range: range, extraKey: name, extraValue: value)
    }
    private func addAttributes(_ attrs: NSDictionary?, range: NSRange, extraKey: NSString? = nil, extraValue: NSObject? = nil) {
        split(at: range.location)
        split(at: range.location + range.length)
        let end = range.location + range.length
        var out: [(NSRange, NSDictionary)] = []
        var covered = [Bool](repeating: false, count: max(0, range.length))
        for (r, d) in runs {
            if range.length > 0 && r.location >= range.location && r.location + r.length <= end {
                let nd = copyAttrs(d)
                if let attrs {
                    let keys = attrs.allKeysArray()
                    for i in 0..<keys.count() {
                        if let ko = keys.objectAt(i), let k = dwAs(ko, "NSString", NSString.self), let v = attrs.objectForKey(k) { nd.setObject(v, forKey: k) }
                    }
                }
                if let extraKey, let extraValue { nd.setObject(extraValue, forKey: extraKey) }
                out.append((r, nd))
                let lo = max(r.location, range.location)
                let hi = min(r.location + r.length, end)
                if lo < hi {
                    for i in lo..<hi { covered[i - range.location] = true }
                }
            } else {
                out.append((r, d))
            }
        }
        if range.length > 0 && end <= stringValue.count {
            let nd = NSDictionary()
            if let attrs {
                let keys = attrs.allKeysArray()
                for i in 0..<keys.count() {
                    if let ko = keys.objectAt(i), let k = dwAs(ko, "NSString", NSString.self), let v = attrs.objectForKey(k) { nd.setObject(v, forKey: k) }
                }
            }
            if let extraKey, let extraValue { nd.setObject(extraValue, forKey: extraKey) }
            var i = 0
            while i < range.length {
                if !covered[i] {
                    var j = i
                    while j < range.length && !covered[j] { j += 1 }
                    out.append((NSRange(location: range.location + i, length: j - i), nd))
                    i = j
                } else { i += 1 }
            }
        }
        runs = out
        normalize()
    }
    public func addAttributes(_ attrs: NSDictionary, range: NSRange) {
        addAttributes(attrs, range: range, extraKey: nil, extraValue: nil)
    }
    public func removeAttribute(_ name: NSString, range: NSRange) {
        let end = range.location + range.length
        split(at: range.location)
        split(at: end)
        var out: [(NSRange, NSDictionary)] = []
        for (r, d) in runs {
            if r.location >= range.location && r.location + r.length <= end {
                let nd = copyAttrs(d)
                nd.removeObjectForKey(name)
                out.append((r, nd))
            } else {
                out.append((r, d))
            }
        }
        runs = out
        normalize()
    }
    public func replaceCharacters(in range: NSRange, with string: NSString) {
        let chars = Array(stringValue)
        let s = range.location, l = range.length
        guard s >= 0, l >= 0, s + l <= chars.count, let p = string.utf8String else { return }
        let replLen = string.length
        stringValue = String(chars[0..<s]) + String(cString: p) + String(chars[(s + l)...])
        let delta = replLen - l
        var out: [(NSRange, NSDictionary)] = []
        // runs before the edit keep location; runs overlapping are clamped;
        // runs after shift by delta. Runs completely inside the edit shrink to 0.
        for (r, d) in runs {
            let rStart = r.location, rEnd = r.location + r.length
            let eStart = s, eEnd = s + l
            if rEnd <= eStart {
                out.append((r, d))
            } else if rStart >= eEnd {
                out.append((NSRange(location: rStart + delta, length: r.length), d))
            } else {
                // overlapping: keep attributes on the replacement portion and
                // any unchanged prefix/suffix.
                if rStart < eStart {
                    out.append((NSRange(location: rStart, length: eStart - rStart), d))
                }
                if rEnd > eEnd {
                    out.append((NSRange(location: s + replLen, length: rEnd - eEnd), d))
                }
                if replLen > 0 {
                    out.append((NSRange(location: s, length: replLen), d))
                }
            }
        }
        runs = out
        normalize()
    }
    @objc public func appendAttributedString(_ other: NSAttributedString) {
        insertAttributedString(other, at: stringValue.count)
    }
    @objc public func insertAttributedString(_ other: NSAttributedString, at index: Int) {
        let oldLen = stringValue.count
        let pos = max(0, min(index, oldLen))
        let insLen = other.stringValue.count
        // Clamp runs at the insertion point; shift runs after it.
        var out: [(NSRange, NSDictionary)] = []
        for (r, d) in runs {
            let rEnd = r.location + r.length
            if rEnd <= pos {
                out.append((r, d))
            } else if r.location >= pos {
                out.append((NSRange(location: r.location + insLen, length: r.length), d))
            } else {
                // run spans pos: prefix stays before, suffix moves after inserted
                out.append((NSRange(location: r.location, length: pos - r.location), d))
                out.append((NSRange(location: pos + insLen, length: rEnd - pos), d))
            }
        }
        for (r, d) in other.runs {
            out.append((NSRange(location: pos + r.location, length: r.length), copyAttrs(d)))
        }
        let chars = Array(stringValue)
        let prefix = pos > 0 ? String(chars[0..<pos]) : ""
        let suffix = pos < oldLen ? String(chars[pos...]) : ""
        stringValue = prefix + other.stringValue + suffix
        runs = out
        normalize()
    }
    public func deleteCharacters(in range: NSRange) {
        replaceCharacters(in: range, with: NSString(utf8String: ""))
    }
    @objc public func mutableStringValue() -> NSMutableString {
        let m = NSMutableString()
        CFStringAppend(m.cfValue(), stringValue.withCString { CFStringCreateWithCString(nil, $0, 0x08000100) })
        return m
    }
}

// =====================================================================
// NSOrderedSet / NSMutableOrderedSet
// =====================================================================

@objc(NSOrderedSet)
public class NSOrderedSet: NSObject {
    public var items: [NSObject] = []
    public subscript(idx: Int) -> Any {
        get { return objectAtIndex(idx) as Any }
        set { }
    }
    @objc public init?(coder: NSCoder) { super.init(); return nil }
    public convenience init(objects: UnsafePointer<AnyObject>, count cnt: Int) { self.init() }

    @objc public override init() { super.init() }
    public init(array: [NSObject]) {
        super.init()
        for o in array { appendUnique(o) }
    }
    @objc public class func orderedSetWithArray(_ a: NSArray) -> NSOrderedSet {
        let set = NSOrderedSet()
        for i in 0..<a.count() { if let o = a.objectAt(i) { set.appendUnique(o) } }
        return set
    }
    @objc public class func orderedSetWithObjects(_ a: NSArray) -> NSOrderedSet {
        return orderedSetWithArray(a)
    }
    func appendUnique(_ o: NSObject) {
        let key = NSSet.keyOf(o)
        for x in items { if NSSet.keyOf(x) == key { return } }
        items.append(o)
    }
    @objc public func count() -> Int { return items.count }
    @objc public func objectAtIndex(_ i: Int) -> NSObject? {
        return i >= 0 && i < items.count ? items[i] : nil
    }
    @objc public func containsObject(_ o: NSObject) -> Int32 {
        let key = NSSet.keyOf(o)
        for x in items { if NSSet.keyOf(x) == key { return 1 } }
        return 0
    }
    @objc public func indexOfObject(_ o: NSObject) -> Int {
        let key = NSSet.keyOf(o)
        for (i, x) in items.enumerated() { if NSSet.keyOf(x) == key { return i } }
        return NSNotFound
    }
    public var firstObject: Any? { return items.first }
    @objc public func firstObjectValue() -> NSObject? { return items.first }
    public var lastObject: Any? { return items.last }
    @objc public func lastObjectValue() -> NSObject? { return items.last }
    public var array: [Any] {
        let a = arrayValue()
        var out: [Any] = []
        for i in 0..<a.count() { if let o = a.objectAt(i) { out.append(o) } }
        return out
    }
    @objc public func arrayValue() -> NSArray {
        let a = NSArray()
        for o in items { a.addObject(o) }
        return a
    }
    public var set: Set<AnyHashable> { return Set(items.map { AnyHashable(Unmanaged.passUnretained($0).toOpaque()) }) }
    @objc public func setValue() -> NSSet {
        let s = NSSet()
        for o in items { s.add(o) }
        return s
    }
    @objc public func isEqualToOrderedSet(_ other: NSOrderedSet) -> Int32 {
        if items.count != other.items.count { return 0 }
        for i in 0..<items.count { if NSSet.keyOf(items[i]) != NSSet.keyOf(other.items[i]) { return 0 } }
        return 1
    }
}

@objc(NSMutableOrderedSet)
public class NSMutableOrderedSet: NSOrderedSet {
    @objc public override init() { super.init() }
    @objc public override init?(coder: NSCoder) { super.init(coder: coder) }
    public override subscript(idx: Int) -> Any {
        get { return objectAtIndex(idx) as Any }
        set { }
    }
    public convenience init(objects: UnsafePointer<AnyObject>, count cnt: Int) { self.init(coder: NSCoder())! }
    @objc public func addObject(_ o: NSObject) { appendUnique(o) }
    @objc public func addObjects(_ a: NSArray) {
        for i in 0..<a.count() { if let o = a.objectAt(i) { appendUnique(o) } }
    }
    @objc public func removeObject(_ o: NSObject) {
        let key = NSSet.keyOf(o)
        items.removeAll { NSSet.keyOf($0) == key }
    }
    @objc public func removeObjectAtIndex(_ i: Int) {
        if i >= 0 && i < items.count { items.remove(at: i) }
    }
    @objc public func removeAllObjects() { items.removeAll() }
    @objc public func insertObject(_ o: NSObject, atIndex i: Int) {
        let key = NSSet.keyOf(o)
        for (idx, x) in items.enumerated() where NSSet.keyOf(x) == key {
            items.remove(at: idx)
            break
        }
        let pos = Swift.max(0, Swift.min(i, items.count))
        items.insert(o, at: pos)
    }
    @objc public func replaceObjectAtIndex(_ i: Int, withObject o: NSObject) {
        if i >= 0 && i < items.count {
            let key = NSSet.keyOf(o)
            for (idx, x) in items.enumerated() where idx != i && NSSet.keyOf(x) == key {
                items.remove(at: idx)
                break
            }
            if i < items.count { items[i] = o }
        }
    }
    @objc public func setObject(_ o: NSObject, atIndexedSubscript i: Int) {
        if i == items.count { items.append(o) }
        else if i >= 0 && i < items.count { items[i] = o }
    }
    @objc public func exchangeObjectAtIndex(_ i: Int, withObjectAtIndex j: Int) {
        if i >= 0 && i < items.count && j >= 0 && j < items.count {
            items.swapAt(i, j)
        }
    }
    @objc public func sortUsingComparator(_ cmp: @escaping @convention(block) (NSObject, NSObject) -> Int32) {
        // insertion sort (stable, small sets)
        var out: [NSObject] = []
        for o in items {
            var pos = out.count
            for i in 0..<out.count {
                if cmp(o, out[i]) < 0 { pos = i; break }
            }
            out.insert(o, at: pos)
        }
        items = out
    }
}

// =====================================================================
// NSByteCountFormatter
// =====================================================================

@objc(NSByteCountFormatter)
public class NSByteCountFormatter: NSObject {
    // CountStyle raw values: 0 = file (1000), 1 = memory (1024)
    public var countStyle: Int = 0
    // Formatting options bitmask
    public var allowedUnits: Int = 0xFFFF
    public var includesUnit: Bool = true
    public var includesCount: Bool = true
    public var allowsNonnumericFormatting: Bool = true
    public var includesActualByteCount: Bool = false
    public var adaptive: Bool = false
    public var zeroPadsFractionDigits: Bool = false

    @objc public override init() { super.init() }

    @objc public func setCountStyle(_ s: Int) { countStyle = s }
    @objc public func countStyleValue() -> Int { return countStyle }
    @objc public func setIncludesUnit(_ v: Int32) { includesUnit = v != 0 }
    @objc public func setIncludesCount(_ v: Int32) { includesCount = v != 0 }
    @objc public func setIncludesActualByteCount(_ v: Int32) { includesActualByteCount = v != 0 }

    private static let units = ["bytes", "KB", "MB", "GB", "TB", "PB", "EB", "ZB", "YB"]

    private func format(_ bytes: Int64, style: Int) -> String {
        let neg = bytes < 0
        var v = Double(neg ? -bytes : bytes)
        if v == 0 { return neg ? "-0 bytes" : "0 bytes" }
        if v == 1 { return "1 byte" }
        let base: Double = style == 1 ? 1024.0 : 1000.0
        var unit = 0
        while v >= base && unit < Self.units.count - 1 {
            v /= base
            unit += 1
        }
        var numStr: String
        if unit == 0 {
            numStr = String(Int64(v.rounded()))
        } else {
            // one decimal place if < 10, else integer (Foundation's default)
            let rounded: Double
            let scaled = (v * 10).rounded() / 10
            if scaled < 10 {
                let whole = Int64(scaled)
                let frac = Int((scaled * 10).rounded()) % 10
                if frac == 0 { numStr = String(whole) }
                else { numStr = "\(whole).\(frac)" }
            } else {
                rounded = v.rounded()
                numStr = String(Int64(rounded))
            }
        }
        let name = Self.units[unit]
        let unitName = unit == 0 ? (numStr == "1" ? "byte" : "bytes") : name
        var out = ""
        if includesCount { out += numStr }
        if includesUnit { out += (includesCount ? " " : "") + unitName }
        if includesActualByteCount {
            out += " (\(Int64(neg ? -bytes : bytes)) bytes)"
        }
        return neg ? "-" + out : out
    }

    @objc public func stringFromByteCount(_ bytes: Int64) -> NSString {
        return NSString(utf8String: format(bytes, style: countStyle))
    }
    @objc public func stringFromByteCount(_ bytes: Int64, countStyle style: Int) -> NSString {
        return NSString(utf8String: format(bytes, style: style))
    }
    @objc public class func stringFromByteCount(_ bytes: Int64, countStyle style: Int) -> NSString {
        return NSByteCountFormatter().stringFromByteCount(bytes, countStyle: style)
    }
    @objc public class func stringFromByteCount(_ bytes: Int64) -> NSString {
        return NSByteCountFormatter().stringFromByteCount(bytes)
    }
}

// =====================================================================
// NSDateComponentsFormatter
// =====================================================================

@objc(NSDateComponentsFormatter)
public class NSDateComponentsFormatter: NSObject {
    // UnitsStyle raw values: 0 positional, 1 abbreviated, 2 short, 3 full, 4 spellOut
    public var unitsStyle: Int = 1
    // Allowed units bitmask (NSCalendarUnit): year 0x04, month 0x08, day 0x10,
    // hour 0x20, minute 0x40, second 0x80, week 0x100
    public var allowedUnits: Int = 0x80
    // ZeroFormattingBehavior: 0 none, 1 pad, 2 dropTrailing, 4 dropLeading, 8 dropMiddle, 16 dropAll
    public var zeroFormattingBehavior: Int = 0
    public var maximumUnitCount: Int = 0
    public var allowsFractionalUnits: Bool = false
    public var includesApproximationPhrase: Bool = false
    public var includesTimeRemainingPhrase: Bool = false
    public var collapsingSeparateDay: Bool = false

    @objc public override init() { super.init() }

    @objc public func setUnitsStyle(_ s: Int) { unitsStyle = s }
    @objc public func unitsStyleValue() -> Int { return unitsStyle }
    @objc public func setAllowedUnits(_ u: Int) { allowedUnits = u }
    @objc public func allowedUnitsValue() -> Int { return allowedUnits }
    @objc public func setZeroFormattingBehavior(_ b: Int) { zeroFormattingBehavior = b }
    @objc public func setMaximumUnitCount(_ n: Int) { maximumUnitCount = n }
    @objc public func setIncludesApproximationPhrase(_ v: Int32) { includesApproximationPhrase = v != 0 }
    @objc public func setIncludesTimeRemainingPhrase(_ v: Int32) { includesTimeRemainingPhrase = v != 0 }
    @objc public func setAllowsFractionalUnits(_ v: Int32) { allowsFractionalUnits = v != 0 }

    private struct Unit {
        let bit: Int
        let short: String
        let full: String
        let spell: String
        let seconds: Int64
    }
    private static let allUnits: [Unit] = [
        Unit(bit: 0x04, short: "y", full: "years", spell: "years", seconds: 365 * 86400),
        Unit(bit: 0x08, short: "mo", full: "months", spell: "months", seconds: 30 * 86400),
        Unit(bit: 0x100, short: "w", full: "weeks", spell: "weeks", seconds: 7 * 86400),
        Unit(bit: 0x10, short: "d", full: "days", spell: "days", seconds: 86400),
        Unit(bit: 0x20, short: "h", full: "hours", spell: "hours", seconds: 3600),
        Unit(bit: 0x40, short: "m", full: "minutes", spell: "minutes", seconds: 60),
        Unit(bit: 0x80, short: "s", full: "seconds", spell: "seconds", seconds: 1),
    ]
    private static let spellOnes = ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine",
                                    "ten", "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen",
                                    "seventeen", "eighteen", "nineteen"]
    private static let spellTens = ["", "", "twenty", "thirty", "forty", "fifty", "sixty", "seventy", "eighty", "ninety"]

    private func spell(_ n: Int) -> String {
        if n < 0 { return "-" + spell(-n) }
        if n < 20 { return Self.spellOnes[max(0, n)] }
        if n < 100 {
            let t = n / 10, o = n % 10
            return Self.spellTens[t] + (o == 0 ? "" : "-" + Self.spellOnes[o])
        }
        if n < 1000 {
            let h = n / 100, r = n % 100
            return Self.spellOnes[h] + " hundred" + (r == 0 ? "" : " " + spell(r))
        }
        return String(n)
    }

    private func format(seconds: Int64) -> String {
        let neg = seconds < 0
        var rem = neg ? -seconds : seconds
        var parts: [(String, String, Int64)] = [] // (num, unitName, value)
        for u in Self.allUnits {
            if allowedUnits & u.bit == 0 { continue }
            let n = rem / u.seconds
            if n == 0 { continue }
            rem -= n * u.seconds
            parts.append((String(n), u.full, n))
        }
        // drop trailing zero units / handle zero
        if parts.isEmpty {
            if zeroFormattingBehavior & 16 != 0 { return "" }
            // choose smallest allowed unit for zero display
            let u = Self.allUnits.last(where: { allowedUnits & $0.bit != 0 }) ?? Self.allUnits.last!
            parts.append(("0", u.full, 0))
        }
        if maximumUnitCount > 0 && parts.count > maximumUnitCount {
            parts = Array(parts.prefix(maximumUnitCount))
        }
        var pieces: [String] = []
        switch unitsStyle {
        case 0: // positional: "1y 2mo 3d 4h 5m 6s"
            for (i, p) in parts.enumerated() {
                let u = Self.allUnits.first(where: { $0.full == p.1 })!
                pieces.append((i == 0 ? "" : " ") + p.0 + u.short)
            }
        case 1, 2: // abbreviated / short: "1y 2mo 3d" / "1y 2mo 3d"
            for p in parts {
                let u = Self.allUnits.first(where: { $0.full == p.1 })!
                pieces.append(p.0 + u.short)
            }
        case 3: // full: "1 year, 2 months, 3 days"
            for p in parts {
                let u = Self.allUnits.first(where: { $0.full == p.1 })!
                pieces.append(p.0 + " " + (p.2 == 1 ? String(u.full.dropLast()) : u.full))
            }
        case 4: // spellOut: "one year, two months"
            for p in parts {
                let u = Self.allUnits.first(where: { $0.full == p.1 })!
                pieces.append(spell(Int(p.2)) + " " + (p.2 == 1 ? String(u.full.dropLast()) : u.full))
            }
        default:
            for p in parts { pieces.append(p.0 + " " + p.1) }
        }
        var out: String
        if unitsStyle >= 3 { out = pieces.joined(separator: ", ") }
        else if unitsStyle == 0 { out = pieces.joined(separator: "") }
        else { out = pieces.joined(separator: " ") }
        if includesApproximationPhrase { out = "about " + out }
        if includesTimeRemainingPhrase { out += " remaining" }
        return (neg ? "-" : "") + out
    }

    @objc public func stringFromTimeInterval(_ ti: Double) -> NSString? {
        return NSString(utf8String: format(seconds: Int64(ti.rounded())))
    }
    @objc public func stringFromTimeInterval(_ ti: Double, unitsStyle style: Int) -> NSString? {
        let old = unitsStyle
        unitsStyle = style
        let s = format(seconds: Int64(ti.rounded()))
        unitsStyle = old
        return NSString(utf8String: s)
    }
    @objc public func stringFromDateComponents(_ c: NSDateComponents) -> NSString? {
        var secs: Int64 = 0
        secs += Int64(c.year ?? 0) * 365 * 86400
        secs += Int64(c.month ?? 0) * 30 * 86400
        secs += Int64(c.day ?? 0) * 86400
        secs += Int64(c.hour ?? 0) * 3600
        secs += Int64(c.minute ?? 0) * 60
        secs += Int64(c.second ?? 0)
        return NSString(utf8String: format(seconds: secs))
    }
    @objc public func stringFromDate(_ from: NSDate, to to: NSDate) -> NSString? {
        return stringFromTimeInterval(to.timeIntervalSince1970 - from.timeIntervalSince1970)
    }
    @objc public class func localizedStringFromTimeInterval(_ ti: Double, unitsStyle style: Int) -> NSString? {
        let f = NSDateComponentsFormatter()
        f.unitsStyle = style
        return f.stringFromTimeInterval(ti)
    }
}

// =====================================================================
// NSRegularExpression — small backtracking regex engine (subset of ICU)
// =====================================================================
//
// Supported syntax: literals, `.` (any except newline), `^` `$` anchors,
// character classes `[abc]` / `[a-z]` / `[^...]`, escapes `\d \w \s \D \W \S`
// and `\n \t \r \\ \. \* \+ \? \( \) \[ \] \{ \} \|`, quantifiers `* + ? {n}`
// `{n,}` `{n,m}` (greedy and lazy with a trailing `?`), alternation `|`,
// groups `(...)` (capturing) and `(?:...)` (non-capturing).
// API: matches(in:options:range:), firstMatch(in:options:range:),
// numberOfMatches(in:options:range:), stringByReplacingMatches(in:options:
// range:withTemplate:), replacementString(for:in:offset:template:).

@objc(NSTextCheckingResult)
public class NSTextCheckingResult: NSObject {
    var _range: NSRange = NSRange(location: 0, length: 0)
    var _numberOfRanges: Int = 0
    var _captured: [NSRange] = []
    // Computed accessors (stored-property field offsets are not used for
    // @objc Swift classes in our runtime).
    public var range: NSRange { return _range }
    public var numberOfRanges: Int { return _numberOfRanges }
    public var captured: [NSRange] { return _captured }
    public init(range: NSRange, captured: [NSRange]) {
        self._range = range
        self._numberOfRanges = captured.count + 1
        self._captured = captured
        super.init()
    }
    public func range(at i: Int) -> NSRange {
        if i == 0 { return range }
        return i - 1 < captured.count ? captured[i - 1] : NSRange(location: NSNotFound, length: 0)
    }
    public func numberOfRangesValue() -> Int { return numberOfRanges }
}

final class _RegexNode {
    enum Kind {
        case empty
        case literal(Character)
        case any
        case classSet([(Character, Character)], Bool) // ranges, negated
        case anchorStart, anchorEnd
        case concat([_RegexNode])
        case alt([_RegexNode])
        case group(_RegexNode, Int?) // capture index (nil = non-capturing)
        case repeatNode(_RegexNode, Int, Int?, Bool) // min, max (nil=inf), lazy
    }
    let kind: Kind
    init(_ k: Kind) { kind = k }
}

struct _RegexParser {
    let chars: [Character]
    var pos = 0
    var captureCount = 0

    init(_ pattern: String) { chars = Array(pattern) }

    mutating func parse() -> _RegexNode? {
        let n = parseAlt()
        if pos != chars.count { return nil }
        return n
    }
    mutating func parseAlt() -> _RegexNode? {
        var alts: [_RegexNode] = []
        guard let first = parseConcat() else { return nil }
        alts.append(first)
        while pos < chars.count && chars[pos] == "|" {
            pos += 1
            guard let n = parseConcat() else { return nil }
            alts.append(n)
        }
        return alts.count == 1 ? alts[0] : _RegexNode(.alt(alts))
    }
    mutating func parseConcat() -> _RegexNode? {
        var nodes: [_RegexNode] = []
        while pos < chars.count {
            let c = chars[pos]
            if c == "|" || c == ")" { break }
            guard let atom = parseAtom() else { return nil }
            nodes.append(atom)
        }
        if nodes.isEmpty { return _RegexNode(.empty) }
        return nodes.count == 1 ? nodes[0] : _RegexNode(.concat(nodes))
    }
    mutating func parseAtom() -> _RegexNode? {
        let c = chars[pos]
        var node: _RegexNode
        switch c {
        case "(":
            pos += 1
            var capture: Int? = nil
            if pos + 1 < chars.count && chars[pos] == "?" && chars[pos + 1] == ":" {
                pos += 2
            } else {
                captureCount += 1
                capture = captureCount
            }
            guard let inner = parseAlt() else { return nil }
            guard pos < chars.count && chars[pos] == ")" else { return nil }
            pos += 1
            node = _RegexNode(.group(inner, capture))
        case "[":
            guard let cls = parseClass() else { return nil }
            node = cls
        case ".":
            pos += 1
            node = _RegexNode(.any)
        case "^":
            pos += 1
            node = _RegexNode(.anchorStart)
        case "$":
            pos += 1
            node = _RegexNode(.anchorEnd)
        case "\\":
            pos += 1
            guard pos < chars.count else { return nil }
            let e = chars[pos]; pos += 1
            switch e {
            case "d": node = _RegexNode(.classSet([("0", "9")], false))
            case "D": node = _RegexNode(.classSet([("0", "9")], true))
            case "w": node = _RegexNode(.classSet([("a", "z"), ("A", "Z"), ("0", "9"), ("_", "_")], false))
            case "W": node = _RegexNode(.classSet([("a", "z"), ("A", "Z"), ("0", "9"), ("_", "_")], true))
            case "s": node = _RegexNode(.classSet([(" ", " "), ("\t", "\t"), ("\n", "\n"), ("\r", "\r")], false))
            case "S": node = _RegexNode(.classSet([(" ", " "), ("\t", "\t"), ("\n", "\n"), ("\r", "\r")], true))
            case "n": node = _RegexNode(.literal("\n"))
            case "t": node = _RegexNode(.literal("\t"))
            case "r": node = _RegexNode(.literal("\r"))
            default: node = _RegexNode(.literal(e))
            }
        default:
            pos += 1
            node = _RegexNode(.literal(c))
        }
        // quantifier
        if pos < chars.count {
            let q = chars[pos]
            var minN = 0, maxN: Int? = nil
            var hasQ = true
            switch q {
            case "*": minN = 0; maxN = nil; pos += 1
            case "+": minN = 1; maxN = nil; pos += 1
            case "?": minN = 0; maxN = 1; pos += 1
            case "{":
                let save = pos
                pos += 1
                var numStr = ""
                while pos < chars.count && chars[pos].isNumber { numStr.append(chars[pos]); pos += 1 }
                if let n = Int(numStr) {
                    minN = n
                    if pos < chars.count && chars[pos] == "," {
                        pos += 1
                        var mStr = ""
                        while pos < chars.count && chars[pos].isNumber { mStr.append(chars[pos]); pos += 1 }
                        maxN = mStr.isEmpty ? nil : Int(mStr)
                    } else { maxN = n }
                    if pos < chars.count && chars[pos] == "}" { pos += 1 }
                } else { pos = save; hasQ = false }
            default: hasQ = false
            }
            if hasQ {
                var lazy = false
                if pos < chars.count && chars[pos] == "?" { lazy = true; pos += 1 }
                node = _RegexNode(.repeatNode(node, minN, maxN, lazy))
            }
        }
        return node
    }
    mutating func parseClass() -> _RegexNode? {
        pos += 1 // [
        var neg = false
        if pos < chars.count && chars[pos] == "^" { neg = true; pos += 1 }
        var ranges: [(Character, Character)] = []
        while pos < chars.count && chars[pos] != "]" {
            var lo = chars[pos]
            pos += 1
            if lo == "\\" && pos < chars.count {
                let e = chars[pos]; pos += 1
                switch e {
                case "d": ranges.append(("0", "9")); continue
                case "w": ranges.append(("a", "z")); ranges.append(("A", "Z")); ranges.append(("0", "9")); ranges.append(("_", "_")); continue
                case "s": ranges.append((" ", " ")); ranges.append(("\t", "\t")); ranges.append(("\n", "\n")); continue
                case "n": lo = "\n"
                case "t": lo = "\t"
                default: lo = e
                }
            }
            if pos + 1 < chars.count && chars[pos] == "-" && chars[pos + 1] != "]" {
                pos += 1
                var hi = chars[pos]; pos += 1
                if hi == "\\" && pos < chars.count { hi = chars[pos]; pos += 1 }
                ranges.append((lo, hi))
            } else {
                ranges.append((lo, lo))
            }
        }
        guard pos < chars.count && chars[pos] == "]" else { return nil }
        pos += 1
        return _RegexNode(.classSet(ranges, neg))
    }
}

final class _RegexMatcher {
    let text: [Character]
    let caps: Int
    var groups: [NSRange]

    init(text: [Character], captures: Int) {
        self.text = text
        self.caps = captures
        self.groups = [NSRange](repeating: NSRange(location: NSNotFound, length: 0), count: captures)
    }

    func match(_ node: _RegexNode, _ pos: Int, _ cont: (Int) -> Int?) -> Int? {
        switch node.kind {
        case .empty:
            return cont(pos)
        case .literal(let c):
            if pos < text.count && text[pos] == c { return cont(pos + 1) }
            return nil
        case .any:
            if pos < text.count && text[pos] != "\n" { return cont(pos + 1) }
            return nil
        case .classSet(let ranges, let neg):
            if pos >= text.count { return nil }
            let c = text[pos]
            var inSet = false
            for (lo, hi) in ranges where c >= lo && c <= hi { inSet = true; break }
            if inSet != neg { return cont(pos + 1) }
            return nil
        case .anchorStart:
            return pos == 0 ? cont(pos) : nil
        case .anchorEnd:
            return pos == text.count ? cont(pos) : nil
        case .concat(let nodes):
            return matchSeq(nodes, 0, pos, cont)
        case .alt(let alts):
            for a in alts {
                if let r = match(a, pos, cont) { return r }
            }
            return nil
        case .group(let inner, let cap):
            if let ci = cap {
                let saved = groups[ci - 1]
                if let r = match(inner, pos) { endPos in
                    groups[ci - 1] = NSRange(location: pos, length: endPos - pos)
                    if let out = cont(endPos) { return out }
                    groups[ci - 1] = saved
                    return nil
                } { return r }
                return nil
            }
            return match(inner, pos, cont)
        case .repeatNode(let inner, let minN, let maxN, let lazy):
            return matchRepeat(inner, minN, maxN, lazy, pos, 0, cont)
        }
    }

    func matchSeq(_ nodes: [_RegexNode], _ idx: Int, _ pos: Int, _ cont: (Int) -> Int?) -> Int? {
        if idx >= nodes.count { return cont(pos) }
        return match(nodes[idx], pos) { next in
            self.matchSeq(nodes, idx + 1, next, cont)
        }
    }

    func matchRepeat(_ inner: _RegexNode, _ minN: Int, _ maxN: Int?, _ lazy: Bool, _ pos: Int, _ count: Int, _ cont: (Int) -> Int?) -> Int? {
        if count < minN {
            return match(inner, pos) { next in
                if next == pos && count >= minN { return cont(pos) }
                return self.matchRepeat(inner, minN, maxN, lazy, next, count + 1, cont)
            }
        }
        if let mx = maxN, count >= mx { return cont(pos) }
        if lazy {
            if let r = cont(pos) { return r }
            return match(inner, pos) { next in
                if next == pos { return nil }
                return self.matchRepeat(inner, minN, maxN, lazy, next, count + 1, cont)
            }
        } else {
            if let r = match(inner, pos, { next in
                if next == pos { return nil }
                return self.matchRepeat(inner, minN, maxN, lazy, next, count + 1, cont)
            }) { return r }
            return cont(pos)
        }
    }
}

@objc(NSRegularExpression)
public class NSRegularExpression: NSObject {
    // NSRegularExpressionOptions
    public var options: UInt = 0
    public var patternString: String = ""
    var root: _RegexNode? = nil
    var captureCount: Int = 0

    @objc public override init() { super.init() }

    public init(pattern: String, options: UInt) {
        super.init()
        self.patternString = pattern
        self.options = options
        var p = _RegexParser(pattern)
        self.root = p.parse()
        self.captureCount = p.captureCount
    }

    @objc(initWithPattern:options:error:)
    public convenience init(patternPtr: UnsafePointer<CChar>?, options: UInt, error: UnsafeMutablePointer<UnsafeRawPointer?>?) {
        self.init(pattern: patternPtr == nil ? "" : String(cString: patternPtr!), options: options)
        if self.root == nil {
            let ui = NSDictionary()
            ui.setString(NSString(utf8String: "NSLocalizedDescription"), NSString(utf8String: "invalid regular expression"))
            let e = NSError(domain: "NSCocoaErrorDomain", code: 2048, userInfo: ui)
            if let error { error.pointee = UnsafeRawPointer(Unmanaged.passRetained(e).toOpaque()) }
        }
    }

    @objc public class func regularExpressionWithPattern(_ p: UnsafePointer<CChar>?, options: UInt) -> NSRegularExpression? {
        let r = NSRegularExpression(pattern: p == nil ? "" : String(cString: p!), options: options)
        return r.root == nil ? nil : r
    }
    @objc public class func escapedPattern(for string: NSString) -> NSString {
        var out = ""
        let specials: Set<Character> = ["\\", ".", "*", "+", "?", "[", "]", "(", ")", "{", "}", "^", "$", "|", "-"]
        let s = String(cString: string.utf8String!)
        for c in s { if specials.contains(c) { out.append("\\") }; out.append(c) }
        return NSString(utf8String: out)
    }

    private func findAll(_ text: [Character], _ range: NSRange, limit: Int?) -> [NSTextCheckingResult] {
        guard let root else { return [] }
        let start = max(0, range.location)
        let end = min(text.count, range.location + range.length)
        var out: [NSTextCheckingResult] = []
        var i = start
        while i <= end {
            let matcher = _RegexMatcher(text: text, captures: captureCount)
            var foundEnd: Int? = nil
            _ = matcher.match(root, i) { p in
                if p <= end { foundEnd = p; return p }
                return nil
            }
            if let fe = foundEnd {
                let r = NSRange(location: i, length: fe - i)
                out.append(NSTextCheckingResult(range: r, captured: matcher.groups))
                if let lim = limit, out.count >= lim { break }
                i = fe > i ? fe : i + 1
            } else {
                i += 1
            }
        }
        return out
    }

    private func textArray(_ s: NSString) -> [Character] {
        guard let p = s.utf8String else { return [] }
        return Array(String(cString: p))
    }

    public func numberOfMatches(in s: NSString, options: UInt, range: NSRange) -> Int {
        return findAll(textArray(s), range, limit: nil).count
    }
    public func firstMatch(in s: NSString, options: UInt, range: NSRange) -> NSTextCheckingResult? {
        return findAll(textArray(s), range, limit: 1).first
    }
    public func matches(in s: NSString, options: UInt, range: NSRange) -> NSArray {
        let arr = NSArray()
        let res = findAll(textArray(s), range, limit: nil)
        var i = 0
        while i < res.count {
            arr.addObject(res[i])
            i += 1
        }
        return arr
    }

    public func replacementString(for result: NSTextCheckingResult, in s: NSString, offset: Int, template: NSString) -> NSString {
        let text = textArray(s)
        let tpl = template.utf8String.map { String(cString: $0) } ?? ""
        var out = ""
        var i = tpl.startIndex
        while i < tpl.endIndex {
            let c = tpl[i]
            if c == "$" {
                i = tpl.index(after: i)
                var num = ""
                while i < tpl.endIndex && tpl[i].isNumber { num.append(tpl[i]); i = tpl.index(after: i) }
                if let n = Int(num) {
                    let r = result.range(at: n)
                    if r.location != NSNotFound && r.location + r.length <= text.count {
                        out += String(text[r.location..<(r.location + r.length)])
                    }
                } else { out += "$" }
                continue
            }
            if c == "\\" && tpl.index(after: i) < tpl.endIndex {
                i = tpl.index(after: i)
                out.append(tpl[i])
                i = tpl.index(after: i)
                continue
            }
            out.append(c)
            i = tpl.index(after: i)
        }
        return NSString(utf8String: out)
    }

    public func stringByReplacingMatches(in s: NSString, options: UInt, range: NSRange, withTemplate template: NSString) -> NSString {
        let text = textArray(s)
        let res = findAll(text, range, limit: nil)
        var out = ""
        var cursor = 0
        var ri = 0
        while ri < res.count {
            let r = res[ri]
            ri += 1
            if r.range.location < cursor { continue }
            if r.range.location > cursor { out += String(text[cursor..<r.range.location]) }
            out += String(cString: replacementString(for: r, in: s, offset: 0, template: template).utf8String!)
            cursor = r.range.location + r.range.length
        }
        if cursor < text.count { out += String(text[cursor...]) }
        return NSString(utf8String: out)
    }
}

// =====================================================================
// NSNotificationQueue
// =====================================================================

@objc(NSNotificationQueue)
public class NSNotificationQueue: NSObject {
    public var center: NSNotificationCenter
    public var queue: [NSNotification] = []
    // PostingStyle: 0 = asap, 1 = whenIdle, 2 = now
    // CoalescingMask: 0 none, 1 onName, 2 onNameAndObject, 4 onNameAndSenderAndReceiver

    public init(notificationCenter: NSNotificationCenter) {
        self.center = notificationCenter
        super.init()
    }
    @objc public override init() {
        self.center = NSNotificationCenter.defaultCenter()
        super.init()
    }
    @objc public class func defaultQueue() -> NSNotificationQueue {
        if let q = _defaultQueue { return q }
        let q = NSNotificationQueue(notificationCenter: NSNotificationCenter.defaultCenter())
        _defaultQueue = q
        return q
    }
    private static var _defaultQueue: NSNotificationQueue? = nil

    @objc public func enqueueNotification(_ note: NSNotification, postingStyle: Int) {
        enqueue(note, style: postingStyle, coalesceMask: 0)
    }
    @objc public func enqueueNotification(_ note: NSNotification, postingStyle: Int, coalesceMask: Int) {
        enqueue(note, style: postingStyle, coalesceMask: coalesceMask)
    }
    private func enqueue(_ note: NSNotification, style: Int, coalesceMask: Int) {
        let name = String(cString: note.nameValue().utf8String!)
        if coalesceMask != 0 {
            queue.removeAll { existing in
                let en = String(cString: existing.nameValue().utf8String!)
                if en != name { return false }
                if coalesceMask & 2 != 0 {
                    let a = existing.objectValue()
                    let b = note.objectValue()
                    if (a == nil) != (b == nil) { return false }
                    if let a, let b, a !== b { return false }
                }
                return true
            }
        }
        queue.append(note)
        if style == 2 { dequeueNotifications(matching: note, coalesceMask: 0); postNow() }
    }
    @objc public func enqueueNotification(_ note: NSNotification, postingStyle: Int, coalesceMask: Int, forModes modes: NSArray?) {
        enqueue(note, style: postingStyle, coalesceMask: coalesceMask)
    }
    @objc public func dequeueNotifications(matching note: NSNotification, coalesceMask: Int) {
        queue.removeAll { existing in
            let a = existing.nameValue(), b = note.nameValue()
            if String(cString: a.utf8String!) != String(cString: b.utf8String!) { return false }
            if coalesceMask & 2 != 0 { return existing.objectValue() === note.objectValue() }
            return true
        }
    }
    /// Post all queued notifications in FIFO order.
    @objc public func postNow() {
        while !queue.isEmpty {
            let n = queue.removeFirst()
            center.postNotification(n)
        }
    }
    /// Post the first queued notification (asap style).
    @objc public func postOne() -> Int {
        if queue.isEmpty { return 0 }
        let n = queue.removeFirst()
        center.postNotification(n)
        return 1
    }
    @objc public func pendingCount() -> Int { return queue.count }
}

// =====================================================================
// NSPropertyListSerialization
// =====================================================================

@objc(NSPropertyListSerialization)
public class NSPropertyListSerialization: NSObject {
    @objc public class func data(withPropertyList plist: NSObject, format: Int, options: Int, error: UnsafeMutablePointer<UnsafeRawPointer?>?) -> NSData? {
        guard let cf = unwrapCF(plist) else {
            if let error {
                let ui = NSDictionary()
                ui.setString(NSString(utf8String: "NSLocalizedDescription"), NSString(utf8String: "property list object not serializable"))
                let e = NSError(domain: "NSCocoaErrorDomain", code: 3851, userInfo: ui)
                error.pointee = UnsafeRawPointer(Unmanaged.passRetained(e).toOpaque())
            }
            return nil
        }
        // NSPropertyListFormat: 100 = XML, 200 = binary (bplist00)
        let fmt: UInt64 = format == 200 ? 200 : 0
        guard let out = CFPropertyListCreateData(nil, cf, fmt, UInt64(options), nil) else { return nil }
        let n = CFDataGetLength(out)
        let d = NSData(bytes: CFDataGetBytePtr(out), count: n)
        CFRelease(out)
        return d
    }
    public class func dataWithPropertyList(_ plist: NSObject, format: Int, options: Int) -> NSData? {
        return data(withPropertyList: plist, format: format, options: options, error: nil)
    }
    @objc public class func propertyList(with data: NSData, options: Int, format: UnsafeMutablePointer<Int>?, error: UnsafeMutablePointer<UnsafeRawPointer?>?) -> NSObject? {
        var fmt: UInt64 = 100
        guard let root = CFPropertyListCreateWithData(nil, data.cfValue(), UInt64(options), &fmt, nil) else {
            if let format { format.pointee = 100 }
            if let error {
                let ui = NSDictionary()
                ui.setString(NSString(utf8String: "NSLocalizedDescription"), NSString(utf8String: "property list data is corrupt"))
                let e = NSError(domain: "NSCocoaErrorDomain", code: 3840, userInfo: ui)
                error.pointee = UnsafeRawPointer(Unmanaged.passRetained(e).toOpaque())
            }
            return nil
        }
        if let format { format.pointee = Int(fmt) }
        let wrapped = wrapCF(root)
        CFRelease(root)
        return wrapped
    }
    public class func propertyListWithData(_ data: NSData, options: Int) -> NSObject? {
        return propertyList(with: data, options: options, format: nil, error: nil)
    }
    @objc public class func propertyListFromData(_ data: NSData) -> NSObject? {
        return propertyList(with: data, options: 0, format: nil, error: nil)
    }
}

// =====================================================================
// NSKeyedArchiver / NSKeyedUnarchiver
// =====================================================================
//
// Apple-compatible keyed-archive property list structure:
//   { "$version": 100000, "$archiver": "NSKeyedArchiver",
//     "$top": { "root": { "CF$UID": N } },
//     "$objects": [ "$null", <object>, <class>, ... ] }
// UIDs are encoded as { "CF$UID": N } dictionaries (as on Apple platforms).

private func keyedKey(_ s: String) -> NSString { return NSString(utf8String: s) }

/// Map an archived class name to its Apple-style superclass chain (leaf first,
/// NSObject last), used for the `$classes` array in keyed archives.
private func keyedSuperclassChain(_ name: String) -> [String] {
    var chain: [String] = []
    var cur: String? = name
    var guardCount = 0
    while let c = cur, guardCount < 16 {
        chain.append(c)
        guardCount += 1
        switch c {
        case "NSMutableString", "NSString": cur = "NSObject"
        case "NSMutableArray", "NSArray": cur = "NSObject"
        case "NSMutableDictionary", "NSDictionary": cur = "NSObject"
        case "NSMutableData", "NSData": cur = "NSObject"
        case "NSMutableSet", "NSSet": cur = "NSObject"
        case "NSMutableOrderedSet", "NSOrderedSet": cur = "NSObject"
        case "NSMutableAttributedString", "NSAttributedString": cur = "NSObject"
        case "NSHTTPURLResponse", "NSURLResponse": cur = "NSObject"
        case "NSBlockOperation": cur = "NSOperation"
        case "NSOperation": cur = "NSObject"
        case "NSDecimalNumber": cur = "NSNumber"
        case "NSNumber": cur = "NSValue"
        case "NSValue": cur = "NSObject"
        case "NSDate": cur = "NSObject"
        case "NSURL": cur = "NSObject"
        case "NSTextAttachment": cur = "NSObject"
        default: cur = "NSObject"
        }
        if c == "NSObject" { cur = nil }
    }
    if chain.last != "NSObject" { chain.append("NSObject") }
    return chain
}

private func keyedClassEntry(_ name: String) -> NSDictionary {
    let d = NSDictionary()
    d.setObject(keyedKey(name), forKey: keyedKey("$classname"))
    let arr = NSArray()
    for c in keyedSuperclassChain(name) { arr.addObject(keyedKey(c)) }
    d.setObject(arr, forKey: keyedKey("$classes"))
    return d
}

private func keyedUID(_ uid: Int) -> NSDictionary {
    let d = NSDictionary()
    d.setNumber(keyedKey("CF$UID"), NSNumber(int64: Int64(uid)))
    return d
}

private func keyedUIDValue(_ obj: NSObject?) -> Int? {
    guard let d = obj else { return nil }
    if !dw_objc_isKindOf(UnsafeRawPointer(Unmanaged.passUnretained(d).toOpaque()), "NSDictionary") { return nil }
    let dict = d as! NSDictionary
    guard let n = dict.numberForKey(keyedKey("CF$UID")) else { return nil }
    return Int(n.intValue)
}

/// Kind-checked cast helper for @objc Foundation classes (Swift `as?` dynamic
/// casts on @objc classes are unreliable in this runtime).
func dwAs<T: NSObject>(_ obj: NSObject?, _ name: String, _ type: T.Type) -> T? {
    guard let obj else { return nil }
    let raw = UnsafeRawPointer(Unmanaged.passUnretained(obj).toOpaque())
    if !dw_objc_isKindOf(raw, name) { return nil }
    return obj as? T
}


/// Stable identity for archiving: CF pointer for CF-backed classes, otherwise
/// the NSObject pointer. Keeps back-references/cycles to a single UID.
private func objectIdentity(_ obj: NSObject) -> UInt {
    let raw = UnsafeRawPointer(Unmanaged.passUnretained(obj).toOpaque())
    if dw_objc_isKindOf(raw, "NSString") { return UInt(bitPattern: (obj as! NSString).cfValue()) }
    if dw_objc_isKindOf(raw, "NSNumber") { return UInt(bitPattern: (obj as! NSNumber).cfValue()) }
    if dw_objc_isKindOf(raw, "NSArray") { return UInt(bitPattern: (obj as! NSArray).cfValue()) }
    if dw_objc_isKindOf(raw, "NSDictionary") { return UInt(bitPattern: (obj as! NSDictionary).cfValue()) }
    if dw_objc_isKindOf(raw, "NSData") { return UInt(bitPattern: (obj as! NSData).cfValue()) }
    if dw_objc_isKindOf(raw, "NSURL") { return UInt(bitPattern: (obj as! NSURL).cfValue()) }
    return UInt(bitPattern: raw)
}

@objc(NSKeyedArchiver)
public class NSKeyedArchiver: NSObject {
    var objects: NSArray = NSArray()
    var classUIDs: [String: Int] = [:]
    var objectUIDs: [UInt: Int] = [:]
    var top: NSDictionary = NSDictionary()
    var data: NSData? = nil

    @objc public override init() {
        super.init()
        reset()
    }
    @objc(initForWritingWithMutableData:) public init(forWritingWith data: NSData?) {
        super.init()
        reset()
    }
    private func reset() {
        objects = NSArray()
        objects.addObject(keyedKey("$null"))
        classUIDs = [:]
        objectUIDs = [:]
        top = NSDictionary()
    }

    private func classUID(_ name: String) -> Int {
        if let u = classUIDs[name] { return u }
        let uid = objects.count()
        objects.addObject(keyedClassEntry(name))
        classUIDs[name] = uid
        return uid
    }

    /// Append `entry` (a dictionary) and set its `$class`; returns its UID.
    private func addEntry(_ entry: NSObject, class name: String) -> Int {
        let uid = objects.count()
        objects.addObject(entry)
        let e = entry as! NSDictionary
        e.setObject(keyedUID(classUID(name)), forKey: keyedKey("$class"))
        return uid
    }

    private func addObject(_ obj: NSObject) -> Int {
        return addObjectInner(obj, depth: 0)
    }
    private func addObjectInner(_ obj: NSObject, depth: Int) -> Int {
        let raw = UnsafeRawPointer(Unmanaged.passUnretained(obj).toOpaque())
        if dw_objc_isKindOf(raw, "NSNull") { return 0 }
        // Identity key: CF-backed classes are wrapped lazily (the same CF
        // object can produce different NS* wrapper instances), so key those by
        // their CF pointer; this is what makes cyclic graphs terminate.
        let ptr = objectIdentity(obj)
        if let existing = objectUIDs[ptr] { return existing }
        if dw_objc_isKindOf(raw, "NSString") {
            let s = obj as! NSString
            let e = NSDictionary()
            e.setObject(s, forKey: keyedKey("NS.string"))
            let uid = addEntry(e, class: "NSString")
            objectUIDs[ptr] = uid
            return uid
        }
        if dw_objc_isKindOf(raw, "NSNumber") {
            let n = obj as! NSNumber
            let e = NSDictionary()
            if n.isFloat() != 0 {
                let d = NSNumber(double: n.doubleValue)
                e.setObject(d, forKey: keyedKey("NS.double"))
            } else {
                e.setObject(n, forKey: keyedKey("NS.int"))
            }
            let uid = addEntry(e, class: "NSNumber")
            objectUIDs[ptr] = uid
            return uid
        }
        if dw_objc_isKindOf(raw, "NSData") {
            let d = obj as! NSData
            let e = NSDictionary()
            e.setObject(d, forKey: keyedKey("NS.data"))
            let uid = addEntry(e, class: "NSData")
            objectUIDs[ptr] = uid
            return uid
        }
        if dw_objc_isKindOf(raw, "NSDate") {
            let d = obj as! NSDate
            let e = NSDictionary()
            e.setObject(NSNumber(double: d.timeIntervalSince1970), forKey: keyedKey("NS.time"))
            let uid = addEntry(e, class: "NSDate")
            objectUIDs[ptr] = uid
            return uid
        }
        if dw_objc_isKindOf(raw, "NSURL") {
            let u = obj as! NSURL
            let e = NSDictionary()
            if let p = u.pathCString() { e.setObject(NSString(utf8String: p), forKey: keyedKey("NS.relative")) }
            else { e.setObject(keyedKey(""), forKey: keyedKey("NS.relative")) }
            let uid = addEntry(e, class: "NSURL")
            objectUIDs[ptr] = uid
            return uid
        }
        // Containers: register the UID first so cycles/back-references work.
        if dw_objc_isKindOf(raw, "NSOrderedSet") {
            let os = obj as! NSOrderedSet
            let e = NSDictionary()
            let arr = NSArray()
            e.setObject(arr, forKey: keyedKey("NS.objects"))
            let uid = addEntry(e, class: "NSOrderedSet")
            objectUIDs[ptr] = uid
            for i in 0..<os.count() {
                if let o = os.objectAtIndex(i) { arr.addNumber(NSNumber(int64: Int64(addObjectInner(o, depth: depth + 1)))) }
            }
            return uid
        }
        if dw_objc_isKindOf(raw, "NSSet") {
            let set = obj as! NSSet
            let e = NSDictionary()
            let arr = NSArray()
            e.setObject(arr, forKey: keyedKey("NS.objects"))
            let uid = addEntry(e, class: "NSSet")
            objectUIDs[ptr] = uid
            for i in 0..<set.count() {
                if let o = set.objectAt(i) { arr.addNumber(NSNumber(int64: Int64(addObjectInner(o, depth: depth + 1)))) }
            }
            return uid
        }
        if dw_objc_isKindOf(raw, "NSArray") {
            let a = obj as! NSArray
            let e = NSDictionary()
            let arr = NSArray()
            e.setObject(arr, forKey: keyedKey("NS.objects"))
            let uid = addEntry(e, class: "NSArray")
            objectUIDs[ptr] = uid
            for i in 0..<a.count() {
                if let o = a.objectAt(i) { arr.addNumber(NSNumber(int64: Int64(addObjectInner(o, depth: depth + 1)))) }
                else { arr.addNumber(NSNumber(int64: 0)) }
            }
            return uid
        }
        if dw_objc_isKindOf(raw, "NSDictionary") {
            let d = obj as! NSDictionary
            let e = NSDictionary()
            let keys = NSArray()
            let vals = NSArray()
            e.setObject(keys, forKey: keyedKey("NS.keys"))
            e.setObject(vals, forKey: keyedKey("NS.objects"))
            let uid = addEntry(e, class: "NSDictionary")
            objectUIDs[ptr] = uid
            let all = d.allKeysArray()
            for i in 0..<all.count() {
                if let k = all.objectAt(i) {
                    keys.addNumber(NSNumber(int64: Int64(addObjectInner(k, depth: depth + 1))))
                    if let v = d.objectForKey(k as! NSString) {
                        vals.addNumber(NSNumber(int64: Int64(addObjectInner(v, depth: depth + 1))))
                    } else {
                        vals.addNumber(NSNumber(int64: 0))
                    }
                }
            }
            return uid
        }
        // Fallback: archive as a string.
        let e = NSDictionary()
        e.setObject(keyedKey(""), forKey: keyedKey("NS.string"))
        let uid = addEntry(e, class: "NSString")
        objectUIDs[ptr] = uid
        return uid
    }

    @objc public func encodeObject(_ obj: NSObject?, forKey key: NSString) {
        if let obj {
            _p22ArchiverNotifyWillEncode(self, obj)
            let uid = addObject(obj)
            top.setObject(keyedUID(uid), forKey: key)
        }
    }
    @objc public func finishEncoding() {
        _p22ArchiverNotifyDidFinish(self)
        let root = NSDictionary()
        root.setNumber(keyedKey("$version"), NSNumber(int64: 100000))
        root.setString(keyedKey("$archiver"), keyedKey("NSKeyedArchiver"))
        root.setObject(top, forKey: keyedKey("$top"))
        root.setObject(objects, forKey: keyedKey("$objects"))
        data = NSPropertyListSerialization.data(withPropertyList: root, format: 200, options: 0, error: nil)
    }
    @objc public func archivedData() -> NSData? { return data }

    public class func archivedData(withRootObject root: NSObject) -> NSData {
        let a = NSKeyedArchiver()
        a.encodeObject(root, forKey: keyedKey("root"))
        a.finishEncoding()
        return a.data ?? NSData(bytes: nil, count: 0)
    }
    @objc public class func archivedDataWithRootObject(_ root: NSObject) -> NSData {
        return archivedData(withRootObject: root)
    }
    /// `requiresSecureCoding` / `setRequiresSecureCoding:` / `encodeObject:forKey:requiringSecureCoding:`
    public var requiresSecureCoding: Int32 = 0
    @objc public func setRequiresSecureCoding(_ v: Int32) { requiresSecureCoding = v }
    @objc public func requiresSecureCodingValue() -> Int32 { return requiresSecureCoding }
    @objc public func encodeObject(_ obj: NSObject?, forKey key: NSString, requiringSecureCoding: Int32) {
        encodeObject(obj, forKey: key)
    }
    @objc public class func archivedData(withRootObject root: NSObject, requiringSecureCoding: Int32) -> NSData {
        let a = NSKeyedArchiver()
        a.setRequiresSecureCoding(requiringSecureCoding)
        a.encodeObject(root, forKey: keyedKey("root"))
        a.finishEncoding()
        return a.data ?? NSData(bytes: nil, count: 0)
    }
}

@objc(NSKeyedUnarchiver)
public class NSKeyedUnarchiver: NSObject {
    var objects: NSArray = NSArray()
    var top: NSDictionary = NSDictionary()
    var decoded: [Int: NSObject] = [:]
    public override init() { super.init() }

    @objc(initForReadingWithData:) public init(forReadingWith data: NSData) {
        super.init()
        if let root = NSPropertyListSerialization.propertyList(with: data, options: 0, format: nil, error: nil),
           dw_objc_isKindOf(UnsafeRawPointer(Unmanaged.passUnretained(root).toOpaque()), "NSDictionary") {
            let d = root as! NSDictionary
            if let obs = dwAs(d.objectForKey(keyedKey("$objects")), "NSArray", NSArray.self) { objects = obs }
            if let t = dwAs(d.objectForKey(keyedKey("$top")), "NSDictionary", NSDictionary.self) { top = t }
        }
    }
    public class func unarchiveTopLevelObjectWithData(_ data: NSData) -> NSObject? {
        let u = NSKeyedUnarchiver(forReadingWith: data)
        return u.decodeTopLevelObject()
    }
    public class func unarchiveObject(with data: NSData) -> NSObject? {
        return unarchiveTopLevelObjectWithData(data)
    }
    /// `requiresSecureCoding`, `decodeObjectOfClass:forKey:`, `unarchiveObject(ofClasses:from:)`
    public var requiresSecureCoding: Int32 = 0
    @objc public func setRequiresSecureCoding(_ v: Int32) { requiresSecureCoding = v }
    @objc public func requiresSecureCodingValue() -> Int32 { return requiresSecureCoding }
    public class func unarchiveTopLevelObjectWithData(_ data: NSData, error: UnsafeMutablePointer<UnsafeRawPointer?>?) -> NSObject? {
        let u = NSKeyedUnarchiver(forReadingWith: data)
        return u.decodeTopLevelObject()
    }
    public class func unarchiveObject(ofClasses classes: NSArray, from data: NSData) -> NSObject? {
        let u = NSKeyedUnarchiver(forReadingWith: data)
        guard let obj = u.decodeTopLevelObject() else { return nil }
        if u.allowedClasses(classes, object: obj) { return obj }
        return nil
    }
    public func decodeObject(of classNames: NSArray, forKey key: NSString) -> NSObject? {
        guard let obj = decodeObject(forKey: key) else { return nil }
        return allowedClasses(classNames, object: obj) ? obj : nil
    }
    public func decodeObject(ofClass clsName: NSString, forKey key: NSString) -> NSObject? {
        let arr = NSArray()
        arr.addString(clsName)
        return decodeObject(of: arr, forKey: key)
    }
    func allowedClasses(_ classes: NSArray, object: NSObject) -> Bool {
        let raw = UnsafeRawPointer(Unmanaged.passUnretained(object).toOpaque())
        let n = classes.count()
        if n == 0 { return true }
        for i in 0..<n {
            if let name = classes.stringAt(i), let p = name.utf8String {
                if dw_objc_isKindOf(raw, String(cString: p)) { return true }
            }
        }
        return false
    }
    @objc public func decodeTopLevelObject() -> NSObject? {
        if let r = top.objectForKey(keyedKey("root")) {
            if let uid = keyedUIDValue(r) { return decodeUID(uid) }
            return decodeValue(r)
        }
        // No $top (archive produced by encodeObject+finishEncoding directly):
        // find first non-class object.
        return nil
    }
    public func decodeObject(forKey key: NSString) -> NSObject? {
        guard let r = top.objectForKey(key) else { return nil }
        if let uid = keyedUIDValue(r) { return decodeUID(uid) }
        return decodeValue(r)
    }
    public func containsValue(forKey key: NSString) -> Int32 {
        return top.objectForKey(key) != nil ? 1 : 0
    }

    private func decodeValue(_ obj: NSObject?) -> NSObject? {
        guard let obj else { return nil }
        let raw = UnsafeRawPointer(Unmanaged.passUnretained(obj).toOpaque())
        if dw_objc_isKindOf(raw, "NSString") {
            let s = (obj as! NSString).utf8String.map { String(cString: $0) } ?? ""
            if s == "$null" { return NSNull() }
            return obj
        }
        if dw_objc_isKindOf(raw, "NSDictionary") {
            if let uid = keyedUIDValue(obj) { return decodeUID(uid) }
        }
        return obj
    }

    private func entryClass(_ uid: Int) -> String {
        guard uid > 0 && uid < objects.count(), let e = objects.objectAt(uid) else { return "-" }
        let raw = UnsafeRawPointer(Unmanaged.passUnretained(e).toOpaque())
        if dw_objc_isKindOf(raw, "NSDictionary") { return classEntry(e as! NSDictionary) }
        return "?"
    }
    private func classEntry(_ entry: NSDictionary) -> String {
        let clsObj = entry.objectForKey(keyedKey("$class"))
        guard let cu = keyedUIDValue(clsObj), cu < objects.count() else { return "" }
        guard let cdo = objects.objectAt(cu) else { return "" }
        let craw = UnsafeRawPointer(Unmanaged.passUnretained(cdo).toOpaque())
        guard dw_objc_isKindOf(craw, "NSDictionary") else { return "" }
        let cd = cdo as! NSDictionary
        guard let no = cd.objectForKey(keyedKey("$classname")) else { return "" }
        let nraw = UnsafeRawPointer(Unmanaged.passUnretained(no).toOpaque())
        guard dw_objc_isKindOf(nraw, "NSString") else { return "" }
        let n = no as! NSString
        guard let p = n.utf8String else { return "" }
        return String(cString: p)
    }

    private func decodeUID(_ uid: Int) -> NSObject? {
        return decodeUIDD(uid, depth: 0)
    }
    private func decodeUIDD(_ uid: Int, depth: Int) -> NSObject? {
        if depth > 60 { return nil }
        if let cached = decoded[uid] { return cached }
        if uid <= 0 || uid >= objects.count() { return nil }
        guard let entry = objects.objectAt(uid) else { return nil }
        let raw = UnsafeRawPointer(Unmanaged.passUnretained(entry).toOpaque())
        if !dw_objc_isKindOf(raw, "NSDictionary") { return decodeValue(entry) }
        let d = entry as! NSDictionary
        let cn = classEntry(d)
        switch cn {
        case "NSString":
            return d.objectForKey(keyedKey("NS.string")) ?? keyedKey("")
        case "NSNumber":
            if let v = d.numberForKey(keyedKey("NS.int")) { return v }
            if let v = d.numberForKey(keyedKey("NS.double")) { return NSNumber(double: v.doubleValue) }
            return NSNumber(int64: 0)
        case "NSData":
            if let data = dwAs(d.objectForKey(keyedKey("NS.data")), "NSData", NSData.self) { return data }
            return NSData(bytes: nil, count: 0)
        case "NSDate":
            let t = d.numberForKey(keyedKey("NS.time"))?.doubleValue ?? 0
            let date = NSDate(timeIntervalSince1970: t)
            decoded[uid] = date
            return date
        case "NSURL":
            let raws = dwAs(d.objectForKey(keyedKey("NS.relative")), "NSString", NSString.self)
            let rel = raws?.utf8String.map { String(cString: $0) } ?? ""
            let u = rel.withCString { p in NSURL(filePath: p) }
            decoded[uid] = u
            return u
        case "NSArray":
            let arr = NSArray()
            decoded[uid] = arr
            if let items = dwAs(d.objectForKey(keyedKey("NS.objects")), "NSArray", NSArray.self) {
                for i in 0..<items.count() {
                    if let uidn = items.numberAt(i), let o = decodeUIDD(Int(uidn.intValue), depth: depth + 1) { arr.addObject(o) }
                }
            }
            return arr
        case "NSOrderedSet":
            let os = NSMutableOrderedSet()
            decoded[uid] = os
            if let items = dwAs(d.objectForKey(keyedKey("NS.objects")), "NSArray", NSArray.self) {
                for i in 0..<items.count() {
                    if let uidn = items.numberAt(i), let o = decodeUIDD(Int(uidn.intValue), depth: depth + 1) { os.addObject(o) }
                }
            }
            return os
        case "NSSet":
            let set = NSSet()
            decoded[uid] = set
            if let items = dwAs(d.objectForKey(keyedKey("NS.objects")), "NSArray", NSArray.self) {
                for i in 0..<items.count() {
                    if let uidn = items.numberAt(i), let o = decodeUIDD(Int(uidn.intValue), depth: depth + 1) { set.add(o) }
                }
            }
            return set
        case "NSDictionary":
            let out = NSDictionary()
            decoded[uid] = out
            if let keys = dwAs(d.objectForKey(keyedKey("NS.keys")), "NSArray", NSArray.self),
               let vals = dwAs(d.objectForKey(keyedKey("NS.objects")), "NSArray", NSArray.self) {
                let n = min(keys.count(), vals.count())
                for i in 0..<n {
                    guard let ku = keys.numberAt(i), let vu = vals.numberAt(i) else { continue }
                    if let ko = decodeUIDD(Int(ku.intValue), depth: depth + 1),
                       let k = dwAs(ko, "NSString", NSString.self),
                       let v = decodeUIDD(Int(vu.intValue), depth: depth + 1) {
                        out.setObject(v, forKey: k)
                    }
                }
            }
            return out
        default:
            return decodeValue(entry)
        }
    }
}

// =====================================================================
// NSURLRequest / NSURLResponse / NSURLSession (minimal, synchronous)
// =====================================================================

@objc(NSURLRequest)
public class NSURLRequest: NSObject {
    var _url: NSURL? = nil
    var _method: String = "GET"
    var _timeout: Double = 60.0
    var _body: NSData? = nil
    var _headers: NSDictionary? = nil
    var _cachePolicy: NSURLRequest.CachePolicy = .useProtocolCachePolicy
    var _allowsCellularAccess: Bool = true
    var _allowsConstrainedNetworkAccess: Bool = true
    var _allowsExpensiveNetworkAccess: Bool = true
    var _allowsPersistentDNS: Bool = true
    var _assumesHTTP3Capable: Bool = false
    var _attribution: NSURLRequest.Attribution = .developer
    var _mainDocumentURL: Foundation.URL? = nil
    var _networkServiceType: NSURLRequest.NetworkServiceType = .default
    var _requiresDNSSECValidation: Bool = false
    var _httpShouldHandleCookies: Bool = true
    var _httpShouldUsePipelining: Bool = false
    var _httpBodyStream: InputStream? = nil

    @objc public override init() {
        super.init()
    }
    @objc(initWithURL:) public init(url: NSURL?) {
        super.init()
        self._url = url
    }
    @objc(initWithURL:cachePolicy:timeoutInterval:) public init(url: NSURL?, cachePolicy: Int, timeoutInterval: Double) {
        super.init()
        self._url = url
        self._timeout = timeoutInterval
    }
    public var url: Foundation.URL? {
        get { return _url.map { Foundation.URL($0) } }
        set { _url = newValue.map { $0.ns } }
    }
    @objc public var httpMethod: String? {
        get { return _method }
        set { _method = newValue ?? "GET" }
    }
    @objc public var timeoutInterval: TimeInterval {
        get { return _timeout }
        set { _timeout = newValue }
    }
    public var httpBody: Data? {
        get { return _body.map { Data($0) } }
        set { _body = newValue.map { $0.ns } }
    }
    public var httpBodyStream: InputStream? {
        get { return _httpBodyStream }
        set { _httpBodyStream = newValue }
    }
    @objc public var allHTTPHeaderFields: [String : String]? {
        get {
            guard let h = _headers else { return nil }
            var out: [String: String] = [:]
            for k in h.allKeysArray().allObjectsSwift() {
                if let ks = k as? NSString, let s = ks.utf8String, let v = h.stringForKey(ks), let p = v.utf8String { out[String(cString: s)] = String(cString: p) }
            }
            return out
        }
        set {
            let d = NSMutableDictionary()
            if let n = newValue { for (k, v) in n { d.setObject(NSString(utf8String: v), forKey: NSString(utf8String: k)) } }
            _headers = d
        }
    }
    public var cachePolicy: NSURLRequest.CachePolicy { get { return _cachePolicy } set { _cachePolicy = newValue } }
    @objc public var allowsCellularAccess: Bool { get { return _allowsCellularAccess } set { _allowsCellularAccess = newValue } }
    @objc public var allowsExpensiveNetworkAccess: Bool { get { return _allowsExpensiveNetworkAccess } set { _allowsExpensiveNetworkAccess = newValue } }
    @objc public var allowsConstrainedNetworkAccess: Bool { get { return _allowsConstrainedNetworkAccess } set { _allowsConstrainedNetworkAccess = newValue } }
    @objc public var allowsPersistentDNS: Bool { get { return _allowsPersistentDNS } set { _allowsPersistentDNS = newValue } }
    @objc public var assumesHTTP3Capable: Bool { get { return _assumesHTTP3Capable } set { _assumesHTTP3Capable = newValue } }
    public var attribution: NSURLRequest.Attribution { get { return _attribution } set { _attribution = newValue } }
    public var mainDocumentURL: Foundation.URL? { get { return _mainDocumentURL } set { _mainDocumentURL = newValue } }
    public var networkServiceType: NSURLRequest.NetworkServiceType { get { return _networkServiceType } set { _networkServiceType = newValue } }
    @objc public var requiresDNSSECValidation: Bool { get { return _requiresDNSSECValidation } set { _requiresDNSSECValidation = newValue } }
    @objc public var httpShouldHandleCookies: Bool { get { return _httpShouldHandleCookies } set { _httpShouldHandleCookies = newValue } }
    @objc public var httpShouldUsePipelining: Bool { get { return _httpShouldUsePipelining } set { _httpShouldUsePipelining = newValue } }
    @objc public func URL() -> NSURL? { return _url }
    @objc public func httpMethodValue() -> NSString { return NSString(utf8String: _method) }
    @objc public func setHTTPMethod(_ m: NSString) { _method = m.utf8String.map { String(cString: $0) } ?? "GET" }
    @objc public func timeoutIntervalValue() -> Double { return _timeout }
    @objc public func HTTPBody() -> NSData? { return _body }
    @objc public func setHTTPBody(_ d: NSData?) { _body = d }
    @objc(HTTPBodyData) public func httpBodyData() -> NSData? { return _body }
    @objc public func allHTTPHeaderFieldsValue() -> NSDictionary? { return _headers }
    public func valueForHTTPHeaderField(_ f: NSString) -> NSString? { return _headers?.stringForKey(f) }
    public func setValue(_ v: NSString?, forHTTPHeaderField f: NSString) {
        if _headers == nil { _headers = NSDictionary() }
        if let v { _headers!.setObject(v, forKey: f) }
    }
    @objc(requestWithURL:) public class func requestObjC(_ url: NSURL?) -> NSURLRequest { return NSURLRequest(url: url) }
    public class func request(with url: NSURL?) -> NSURLRequest { return NSURLRequest(url: url) }
    @objc public func mutableCopy() -> NSMutableURLRequest {
        let m = NSMutableURLRequest(url: _url)
        m._method = _method
        m._timeout = _timeout
        m._body = _body
        m._headers = _headers
        return m
    }
}

@objc(NSMutableURLRequest)
public class NSMutableURLRequest: NSURLRequest {
    @objc public override init() { super.init() }
    @objc public override init(url: NSURL?) { super.init(url: url) }
    @objc public override init(url: NSURL?, cachePolicy: Int, timeoutInterval: Double) {
        super.init(url: url, cachePolicy: cachePolicy, timeoutInterval: timeoutInterval)
    }
    public override var url: Foundation.URL? { get { return super.url } set { super.url = newValue } }
    @objc public override var httpMethod: String? { get { return super.httpMethod } set { super.httpMethod = newValue } }
    @objc public override var timeoutInterval: TimeInterval { get { return super.timeoutInterval } set { super.timeoutInterval = newValue } }
    public override var httpBody: Data? { get { return super.httpBody } set { super.httpBody = newValue } }
    public override var httpBodyStream: InputStream? { get { return super.httpBodyStream } set { super.httpBodyStream = newValue } }
    @objc public override var allHTTPHeaderFields: [String : String]? { get { return super.allHTTPHeaderFields } set { super.allHTTPHeaderFields = newValue } }
    public override var cachePolicy: NSURLRequest.CachePolicy { get { return super.cachePolicy } set { super.cachePolicy = newValue } }
    @objc public override var allowsCellularAccess: Bool { get { return super.allowsCellularAccess } set { super.allowsCellularAccess = newValue } }
    @objc public override var allowsExpensiveNetworkAccess: Bool { get { return super.allowsExpensiveNetworkAccess } set { super.allowsExpensiveNetworkAccess = newValue } }
    @objc public override var allowsConstrainedNetworkAccess: Bool { get { return super.allowsConstrainedNetworkAccess } set { super.allowsConstrainedNetworkAccess = newValue } }
    @objc public override var allowsPersistentDNS: Bool { get { return super.allowsPersistentDNS } set { super.allowsPersistentDNS = newValue } }
    @objc public override var assumesHTTP3Capable: Bool { get { return super.assumesHTTP3Capable } set { super.assumesHTTP3Capable = newValue } }
    public override var attribution: NSURLRequest.Attribution { get { return super.attribution } set { super.attribution = newValue } }
    public override var mainDocumentURL: Foundation.URL? { get { return super.mainDocumentURL } set { super.mainDocumentURL = newValue } }
    public override var networkServiceType: NSURLRequest.NetworkServiceType { get { return super.networkServiceType } set { super.networkServiceType = newValue } }
    @objc public override var requiresDNSSECValidation: Bool { get { return super.requiresDNSSECValidation } set { super.requiresDNSSECValidation = newValue } }
    @objc public override var httpShouldHandleCookies: Bool { get { return super.httpShouldHandleCookies } set { super.httpShouldHandleCookies = newValue } }
    @objc public override var httpShouldUsePipelining: Bool { get { return super.httpShouldUsePipelining } set { super.httpShouldUsePipelining = newValue } }
}

@objc(NSURLResponse)
public class NSURLResponse: URLResponse {
    var nsURL: NSURL? = nil
    var mime: String = "application/octet-stream"
    var encodingName: String? = nil

    @objc(initWithURL:MIMEType:expectedContentLength:textEncodingName:)
    public init(url: NSURL?, mimeType: NSString?, expectedContentLength: Int64, textEncodingName: NSString?) {
        super.init()
        self.nsURL = url
        if let m = mimeType?.utf8String { self.mime = String(cString: m) }
        self.expectedLen = expectedContentLength
        self.encodingName = textEncodingName?.utf8String.map { String(cString: $0) }
    }
    var expectedLen: Int64 {
        get { return _expectedContentLength }
        set { _expectedContentLength = newValue }
    }
    @objc public override init() { super.init() }
    open override var url: Foundation.URL? { get { return nsURL.map { Foundation.URL($0) } } }
    open override var mimeType: String? { get { return mime } }
    open override var expectedContentLength: Int64 { get { return _expectedContentLength } }
    open override var textEncodingName: String? { get { return encodingName } }
    open override var suggestedFilename: String? {
        guard let u = nsURL, let p = u.lastPathComponentCString() else { return nil }
        return String(cString: p)
    }
    @objc public func URL() -> NSURL? { return nsURL }
    @objc public func MIMEType() -> NSString { return NSString(utf8String: mime) }
    @objc public func expectedContentLengthValue() -> Int64 { return _expectedContentLength }
    @objc public func textEncodingNameValue() -> NSString? {
        if let e = encodingName { return NSString(utf8String: e) }
        return nil
    }
}

@objc(NSHTTPURLResponse)
public class NSHTTPURLResponse: NSURLResponse {
    var status: Int = 200
    var headerFields: NSDictionary? = nil

    @objc(initWithURL:statusCode:HTTPVersion:headerFields:)
    public init(url: NSURL?, statusCode: Int, httpVersion: NSString?, headerFields: NSDictionary?) {
        super.init(url: url, mimeType: NSString(utf8String: "text/plain"), expectedContentLength: -1, textEncodingName: NSString(utf8String: "utf-8"))
        self.status = statusCode
        self.headerFields = headerFields
    }
    @objc public override init() { super.init() }
    @objc public func statusCode() -> Int { return status }
    @objc public func allHeaderFields() -> NSDictionary? { return headerFields }
}

private func nsurlSessionPerform(_ req: NSURLRequest) -> (NSData?, NSURLResponse?, NSError?) {
    guard let u = req._url else {
        let ui = NSDictionary()
        ui.setString(NSString(utf8String: "NSLocalizedDescription"), NSString(utf8String: "unsupported URL"))
        return (nil, nil, NSError(domain: "NSURLErrorDomain", code: -1002, userInfo: ui))
    }
    // Real HTTP(S) path over the host socket layer (net_shims).
    if let absP = u.absoluteStringCString(), let absStr = String(validatingUTF8: absP),
       absStr.hasPrefix("http://") || absStr.hasPrefix("https://") {
        let method = req._method
        let body: Data? = req._body.map { Data($0) }
        let res = _dwNetHTTP(absStr, method: method, body: body)
        if res.error != 0 {
            let ui = NSDictionary()
            ui.setString(NSString(utf8String: "NSLocalizedDescription"), NSString(utf8String: "The Internet connection appears to be offline."))
            return (nil, nil, NSError(domain: "NSURLErrorDomain", code: Int64(res.error), userInfo: ui))
        }
        let hdrs = NSDictionary()
        for (k, v) in res.headers { hdrs.setString(NSString(utf8String: k), NSString(utf8String: v)) }
        let resp = NSHTTPURLResponse(url: u, statusCode: res.status, httpVersion: NSString(utf8String: "HTTP/1.1"), headerFields: hdrs)
        resp.expectedLen = Int64(res.body.count)
        return (res.body.ns, resp, nil)
    }
    guard let p = u.pathCString() else {
        let ui = NSDictionary()
        ui.setString(NSString(utf8String: "NSLocalizedDescription"), NSString(utf8String: "unsupported URL"))
        return (nil, nil, NSError(domain: "NSURLErrorDomain", code: -1002, userInfo: ui))
    }
    let path = String(cString: p)
    if let d = NSData(contentsOfFile: p) {
        let resp = NSHTTPURLResponse(url: u, statusCode: 200, httpVersion: NSString(utf8String: "HTTP/1.1"), headerFields: NSDictionary())
        resp.expectedLen = Int64(d.length)
        return (d, resp, nil)
    }
    let ui = NSDictionary()
    ui.setString(NSString(utf8String: "NSLocalizedDescription"), NSString(utf8String: "The file doesn't exist."))
    ui.setString(NSString(utf8String: "NSFilePath"), NSString(utf8String: path))
    return (nil, nil, NSError(domain: "NSCocoaErrorDomain", code: 260, userInfo: ui))
}

@objc(NSURLSessionDataTask)
public class NSURLSessionDataTask: NSObject {
    var request: NSURLRequest
    var completion: (@convention(block) (NSData?, NSURLResponse?, NSError?) -> Void)? = nil
    var state: Int = 0 // 0 suspended, 1 running, 2 completed
    var response: NSURLResponse? = nil
    var err: NSError? = nil
    var resultData: NSData? = nil

    init(request: NSURLRequest) {
        self.request = request
        super.init()
    }
    @objc public func resume() {
        if state == 2 { return }
        state = 1
        // Run the blocking HTTP(S) transfer on a real worker thread so async
        // callers are not stalled (completion still fires on that thread, as
        // with Apple's default delegate queue semantics for this minimal shim).
        let req = self.request
        let job: @convention(block) () -> Void = { [weak self] in
            let (d, r, e) = nsurlSessionPerform(req)
            guard let self else { return }
            self.resultData = d
            self.response = r
            self.err = e
            self.state = 2
            if let c = self.completion { c(d, r, e) }
        }
        let arg = Unmanaged.passRetained(job as AnyObject).toOpaque()
        var th: UInt = 0
        let rc = _nsPthreadCreate(&th, nil, { p in
            guard let p = p else { return nil }
            let obj = Unmanaged<AnyObject>.fromOpaque(p).takeRetainedValue()
            let fn = unsafeBitCast(obj, to: (@convention(block) () -> Void).self)
            fn()
            return nil
        }, arg)
        if rc != 0 {
            // Fallback: inline.
            let (d, r, e) = nsurlSessionPerform(req)
            resultData = d; response = r; err = e; state = 2
            if let c = completion { c(d, r, e) }
            Unmanaged<AnyObject>.fromOpaque(arg).release()
        } else {
            _ = _nsPthreadDetach(th)
        }
    }
    @objc public func cancel() { state = 2 }
    @objc public func suspend() { if state == 0 { state = 0 } }
    @objc public func stateValue() -> Int { return state }
    @objc public func responseObject() -> NSURLResponse? { return response }
    @objc public func errorObject() -> NSError? { return err }
    @objc public func dataObject() -> NSData? { return resultData }
    @objc public func originalRequest() -> NSURLRequest { return request }
}

@objc(NSURLSession)
public class NSURLSession: NSObject {
    private static let _shared: NSURLSession? = NSURLSession()
    @objc public class func sharedSession() -> NSURLSession { return _shared! }
    @objc public override init() { super.init() }

    public func dataTask(with request: NSURLRequest, completionHandler: @escaping @convention(block) (NSData?, NSURLResponse?, NSError?) -> Void) -> NSURLSessionDataTask {
        let t = NSURLSessionDataTask(request: request)
        t.completion = completionHandler
        return t
    }
    @objc(dataTaskWithURL:completionHandler:)
    public func dataTask(with url: NSURL, completionHandler: @escaping @convention(block) (NSData?, NSURLResponse?, NSError?) -> Void) -> NSURLSessionDataTask {
        return dataTask(with: NSURLRequest(url: url), completionHandler: completionHandler)
    }
    @objc(dataTaskWithURL:) public func dataTaskWithUrl(_ url: NSURL) -> NSURLSessionDataTask {
        return NSURLSessionDataTask(request: NSURLRequest(url: url))
    }
    public func dataTask(with url: NSURL) -> NSURLSessionDataTask {
        return NSURLSessionDataTask(request: NSURLRequest(url: url))
    }
    @objc public func finishTasksAndInvalidate() {}
    @objc public func invalidateAndCancel() {}
}

// =====================================================================
// NSFileCoordinator / NSFilePresenter (minimal, synchronous)
// =====================================================================

@objc public protocol NSFilePresenter: AnyObject {
    var presentedItemURL: NSURL? { get }
}

@objc(NSFileCoordinator)
public class NSFileCoordinator: NSObject {
    public var presenter: NSObject? = nil

    @objc public override init() { super.init() }
    @objc public init(filePresenter presenter: NSObject?) {
        super.init()
        self.presenter = presenter
    }
    @objc(filePresenter:) public convenience init(filePresenterObj: NSObject?) {
        self.init(filePresenter: filePresenterObj)
    }

    public func coordinateReadingItem(at url: NSURL, options: Int, error: UnsafeMutablePointer<UnsafeRawPointer?>?, byAccessor reader: @escaping @convention(block) (NSURL) -> Void) {
        reader(url)
    }
    public func coordinateWritingItem(at url: NSURL, options: Int, error: UnsafeMutablePointer<UnsafeRawPointer?>?, byAccessor writer: @escaping @convention(block) (NSURL) -> Void) {
        writer(url)
    }
    @objc(coordinateReadingItemAtURL:options:error:byAccessor:)
    public func coordinateReadingItemObjC(_ url: NSURL, options: Int, error: UnsafeMutablePointer<UnsafeRawPointer?>?, byAccessor reader: @escaping @convention(block) (NSURL) -> Void) {
        reader(url)
    }
    @objc(coordinateWritingItemAtURL:options:error:byAccessor:)
    public func coordinateWritingItemObjC(_ url: NSURL, options: Int, error: UnsafeMutablePointer<UnsafeRawPointer?>?, byAccessor writer: @escaping @convention(block) (NSURL) -> Void) {
        writer(url)
    }
    @objc(coordinateReadingItemAtURL:options:writingItemAtURL:options:error:byAccessor:)
    public func coordinateReadingWriting(_ readURL: NSURL, options readOptions: Int, writingItemAtURL writeURL: NSURL, options writeOptions: Int, error: UnsafeMutablePointer<UnsafeRawPointer?>?, byAccessor accessor: @escaping @convention(block) (NSURL, NSURL) -> Void) {
        accessor(readURL, writeURL)
    }
    @objc public func cancel() {}
}

// =====================================================================
// NSEnumerator / NSSortDescriptor / NSDecimalNumber / NSString utilities
// =====================================================================

extension NSArray {
    /// Snapshot the array contents (CF-backed + extras) as a Swift array.
    func allObjectsSwift() -> [NSObject] {
        var out: [NSObject] = []
        let n = count()
        for i in 0..<n { if let o = objectAt(i) { out.append(o) } }
        return out
    }
}

extension NSSet {
    /// Snapshot the set contents as a Swift array.
    func allObjectsSwift() -> [NSObject] {
        var out: [NSObject] = []
        for i in 0..<count() { if let o = objectAt(i) { out.append(o) } }
        return out
    }
}

extension NSEnumerator {
    class func with(_ items: [NSObject]) -> NSEnumerator {
        let e = NSEnumerator()
        e.items = items
        e.idx = 0
        return e
    }
}

extension NSArray {
    @objc public func objectEnumerator() -> NSEnumerator {
        return NSEnumerator.with(allObjectsSwift())
    }
    @objc public func reverseObjectEnumerator() -> NSEnumerator {
        return NSEnumerator.with(allObjectsSwift().reversed())
    }
}

extension NSDictionary {
    @objc public func keyEnumerator() -> NSEnumerator {
        return NSEnumerator.with(allKeysArray().allObjectsSwift())
    }
}

extension NSSet {
    @objc public func objectEnumerator() -> NSEnumerator {
        return NSEnumerator.with(allObjectsSwift())
    }
}

/// Sort descriptor used by sortedArrayUsingDescriptors / sortedArrayUsingComparator.
@objc(NSSortDescriptor)
public class NSSortDescriptor: NSObject {
    var keyStorage: String = ""
    var ascendingOrder: Bool = true
    @objc public var key: String? { return keyStorage }
    @objc public var ascending: Bool { return ascendingOrder }

    @objc(initWithKey:ascending:) public init(key: NSString, ascending: Bool) {
        super.init()
        self.keyStorage = key.utf8String.map { String(cString: $0) } ?? ""
        self.ascendingOrder = ascending
    }
    @objc public func keyString() -> NSString { return NSString(utf8String: keyStorage) }
    @objc public func ascendingValue() -> Int32 { return ascendingOrder ? 1 : 0 }
    @objc public class func sortDescriptorWithKey(_ k: NSString, ascending: Bool) -> NSSortDescriptor {
        return NSSortDescriptor(key: k, ascending: ascending)
    }
    @objc public func compareObject(_ a: NSObject, withObject b: NSObject) -> Int32 {
        return NSSortDescriptor.compareValues(sortValue(of: a), sortValue(of: b), ascending: ascendingOrder)
    }
    private func sortValue(of obj: NSObject) -> NSObject {
        let raw = UnsafeRawPointer(Unmanaged.passUnretained(obj).toOpaque())
        if dw_objc_isKindOf(raw, "NSDictionary") {
            let d = obj as! NSDictionary
            if let v = d.objectForKey(NSString(utf8String: keyStorage)) { return v }
        }
        return obj
    }
    static func compareValues(_ a: NSObject, _ b: NSObject, ascending: Bool) -> Int32 {
        let araw = UnsafeRawPointer(Unmanaged.passUnretained(a).toOpaque())
        let braw = UnsafeRawPointer(Unmanaged.passUnretained(b).toOpaque())
        var r: Int32 = 0
        if dw_objc_isKindOf(araw, "NSString") && dw_objc_isKindOf(braw, "NSString") {
            let as_ = String(cString: (a as! NSString).utf8String!)
            let bs = String(cString: (b as! NSString).utf8String!)
            r = as_ < bs ? -1 : (as_ > bs ? 1 : 0)
        } else if dw_objc_isKindOf(araw, "NSNumber") && dw_objc_isKindOf(braw, "NSNumber") {
            let av = (a as! NSNumber).doubleValue
            let bv = (b as! NSNumber).doubleValue
            r = av < bv ? -1 : (av > bv ? 1 : 0)
        } else {
            r = (a === b) ? 0 : (UInt(bitPattern: Unmanaged.passUnretained(a).toOpaque()) < UInt(bitPattern: Unmanaged.passUnretained(b).toOpaque()) ? -1 : 1)
        }
        return ascending ? r : -r
    }
}

extension NSArray {
    @objc public func sortedArrayUsingDescriptors(_ descriptors: NSArray) -> NSArray {
        var items = allObjectsSwift()
        let descs = descriptors.allObjectsSwift()
        // stable insertion sort applying descriptors in order
        var out: [NSObject] = []
        for item in items {
            var pos = out.count
            for i in 0..<out.count {
                var cmp: Int32 = 0
                for d in descs {
                    if let sd = d as? NSSortDescriptor {
                        let c = sd.compareObject(item, withObject: out[i])
                        if c != 0 { cmp = c; break }
                    }
                }
                if cmp < 0 { pos = i; break }
            }
            out.insert(item, at: pos)
        }
        items = out
        let arr = NSArray()
        for o in items { arr.addObject(o) }
        return arr
    }
    @objc public func sortedArrayUsingComparator(_ cmp: @escaping @convention(block) (NSObject, NSObject) -> Int32) -> NSArray {
        let items = allObjectsSwift()
        var out: [NSObject] = []
        for item in items {
            var pos = out.count
            for i in 0..<out.count where cmp(item, out[i]) < 0 { pos = i; break }
            out.insert(item, at: pos)
        }
        let arr = NSArray()
        for o in out { arr.addObject(o) }
        return arr
    }
    @objc public func filteredArrayUsingPredicate(_ pred: NSPredicate) -> NSArray {
        let arr = NSArray()
        for o in allObjectsSwift() where pred.evaluateWithObject(o) != 0 {
            arr.addObject(o)
        }
        return arr
    }
}

@objc(NSDecimalNumber)
public class NSDecimalNumber: NSNumber {
    var text: String = "0"
    @objc public class func decimalNumberWithString(_ s: NSString?) -> NSDecimalNumber {
        let t = s?.utf8String.map { String(cString: $0) } ?? "0"
        return NSDecimalNumber(decimalString: t)
    }
    public init(decimalString: String) {
        super.init(int64: 0)
        self.text = decimalString
    }
    @objc public class var notANumber: NSDecimalNumber { return NSDecimalNumber(decimalString: "NaN") }
    @objc public class var zero: NSDecimalNumber { return NSDecimalNumber(decimalString: "0") }
    @objc public class var one: NSDecimalNumber { return NSDecimalNumber(decimalString: "1") }
    @objc public func decimalString() -> NSString { return NSString(utf8String: text) }
    public override func description(withLocale locale: Any?) -> String { return text }
    public override var doubleValue: Double { return _dwParseDouble(text) ?? 0.0 }
    public override var intValue: Int { return Int(doubleValue) }
    public override var decimalValue: Decimal { return Decimal(doubleValue) }
    @objc public func decimalNumberByAdding(_ other: NSDecimalNumber) -> NSDecimalNumber {
        return NSDecimalNumber(decimalString: formatDecimal(doubleValue + other.doubleValue))
    }
    @objc public func decimalNumberBySubtracting(_ other: NSDecimalNumber) -> NSDecimalNumber {
        return NSDecimalNumber(decimalString: formatDecimal(doubleValue - other.doubleValue))
    }
    @objc public func decimalNumberByMultiplying(by other: NSDecimalNumber) -> NSDecimalNumber {
        return NSDecimalNumber(decimalString: formatDecimal(doubleValue * other.doubleValue))
    }
    @objc public func decimalNumberByDividing(by other: NSDecimalNumber) -> NSDecimalNumber {
        let d = other.doubleValue
        if d == 0 { return NSDecimalNumber.notANumber }
        return NSDecimalNumber(decimalString: formatDecimal(doubleValue / d))
    }
    @objc public func roundedString(_ scale: Int) -> NSString {
        let v = doubleValue
        var mult = 1.0
        for _ in 0..<max(0, scale) { mult *= 10 }
        let r = (v * mult).rounded() / mult
        return NSString(utf8String: formatDecimal(r))
    }
    @objc public func decimalNumberByRoundingAccordingToBehavior(_ scale: Int) -> NSDecimalNumber {
        return NSDecimalNumber(decimalString: String(cString: roundedString(scale).utf8String!))
    }
    private func formatDecimal(_ v: Double) -> String {
        if v.isNaN { return "NaN" }
        if v.isInfinite { return v < 0 ? "-Infinity" : "Infinity" }
        // trim trailing zeros while keeping at least one fractional digit for non-integers
        if v == v.rounded() && abs(v) < 1e15 { return String(Int64(v)) }
        let neg = v < 0
        var x = abs(v)
        let scaled = (x * 100000000.0).rounded()
        let whole = Int64(scaled / 100000000.0)
        var frac = Int64(scaled) - whole * 100000000
        var fs = ""
        var digits = 8
        while digits > 0 { fs.append(Character(UnicodeScalar(UInt8(48 + (frac / 10000000) % 10)))); frac %= 10000000; digits -= 1 }
        while fs.hasSuffix("0") { fs.removeLast() }
        let out = fs.isEmpty ? String(whole) : "\(whole).\(fs)"
        return (neg ? "-" : "") + out
    }
}

extension NSString {
    @objc public func stringByAppendingString(_ other: NSString) -> NSString {
        let a = String(cString: utf8String!)
        let b = String(cString: other.utf8String!)
        return NSString(utf8String: a + b)
    }
    @objc(stringByDeletingPathExtension) public func stringByDeletingPathExtensionC() -> NSString {
        let a = String(cString: utf8String!)
        let slash = a.lastIndex(of: "/")
        let base = slash.map { String(a[a.index(after: $0)...]) } ?? a
        let dir = slash.map { String(a[...$0]) } ?? ""
        if let dot = base.lastIndex(of: ".") {
            return NSString(utf8String: dir + String(base[..<dot]))
        }
        return NSString(utf8String: a)
    }
    @objc(stringByDeletingLastPathComponent) public func stringByDeletingLastPathComponentC() -> NSString {
        let a = String(cString: utf8String!)
        guard let slash = a.lastIndex(of: "/") else { return NSString(utf8String: a) }
        if slash == a.startIndex { return NSString(utf8String: "/") }
        return NSString(utf8String: String(a[..<slash]))
    }
    @objc(lastPathComponent) public func lastPathComponentC() -> NSString {
        let a = String(cString: utf8String!)
        let base = a.split(separator: "/").last.map(String.init) ?? a
        return NSString(utf8String: base)
    }
    @objc(pathExtension) public func pathExtensionC() -> NSString {
        let a = String(cString: utf8String!)
        let base = a.split(separator: "/").last.map(String.init) ?? a
        if let dot = base.lastIndex(of: ".") { return NSString(utf8String: String(base[base.index(after: dot)...])) }
        return NSString(utf8String: "")
    }
    @objc(stringByAppendingPathExtension:) public func stringByAppendingPathExtensionC(_ ext: NSString) -> NSString {
        let a = String(cString: utf8String!)
        let e = String(cString: ext.utf8String!)
        return NSString(utf8String: a + "." + e)
    }
    @objc public func stringByAppendingPathComponent(_ comp: NSString) -> NSString {
        let a = String(cString: utf8String!)
        let b = String(cString: comp.utf8String!)
        if a.hasSuffix("/") { return NSString(utf8String: a + b) }
        return NSString(utf8String: a + "/" + b)
    }
    @objc public func hasPrefix(_ p: NSString) -> Int32 {
        let a = Array(String(cString: utf8String!))
        let pr = Array(String(cString: p.utf8String!))
        if pr.count > a.count { return 0 }
        for i in 0..<pr.count where a[i] != pr[i] { return 0 }
        return 1
    }
    @objc public func hasSuffix(_ p: NSString) -> Int32 {
        let a = Array(String(cString: utf8String!))
        let sf = Array(String(cString: p.utf8String!))
        if sf.count > a.count { return 0 }
        let off = a.count - sf.count
        for i in 0..<sf.count where a[off + i] != sf[i] { return 0 }
        return 1
    }
    @objc public func substring(_ start: Int) -> NSString {
        let a = Array(String(cString: utf8String!))
        if start < 0 || start > a.count { return NSString(utf8String: "") }
        return NSString(utf8String: String(a[start...]))
    }
    @objc public func substringWithRange(_ location: Int, _ length: Int) -> NSString {
        let a = Array(String(cString: utf8String!))
        if location < 0 || location > a.count { return NSString(utf8String: "") }
        let end = min(a.count, location + length)
        return NSString(utf8String: String(a[location..<end]))
    }
    @objc public func componentsSeparatedByString(_ sep: NSString) -> NSArray {
        let s = String(cString: utf8String!)
        let d = String(cString: sep.utf8String!)
        let arr = NSArray()
        var cur = ""
        let sc = Array(s), dc = Array(d)
        var i = 0
        while i < sc.count {
            if dc.count > 0 && i + dc.count <= sc.count {
                var match = true
                for j in 0..<dc.count where sc[i + j] != dc[j] { match = false; break }
                if match {
                    arr.addString(NSString(utf8String: cur))
                    cur = ""
                    i += dc.count
                    continue
                }
            }
            cur.append(sc[i])
            i += 1
        }
        arr.addString(NSString(utf8String: cur))
        return arr
    }
    @objc public func uppercaseString() -> NSString {
        let s = String(cString: utf8String!)
        var out = ""
        for c in s {
            let u = c.asciiValue.map { $0 >= 97 && $0 <= 122 ? Character(UnicodeScalar($0 - 32)) : c } ?? c
            out.append(u)
        }
        return NSString(utf8String: out)
    }
    @objc public func lowercaseString() -> NSString {
        let s = String(cString: utf8String!)
        var out = ""
        for c in s {
            let l = c.asciiValue.map { $0 >= 65 && $0 <= 90 ? Character(UnicodeScalar($0 + 32)) : c } ?? c
            out.append(l)
        }
        return NSString(utf8String: out)
    }
    @objc public func characterAtIndex(_ i: Int) -> UInt16 {
        let a = Array(String(cString: utf8String!))
        if i < 0 || i >= a.count { return 0 }
        let scalar = a[i].unicodeScalars.first?.value ?? 0
        return UInt16(truncatingIfNeeded: scalar)
    }
    @objc public func replacingOccurrences(of target: NSString, with replacement: NSString) -> NSString {
        let s = Array(String(cString: utf8String!))
        let t = Array(String(cString: target.utf8String!))
        let r = String(cString: replacement.utf8String!)
        if t.isEmpty { return self }
        var out = ""
        var i = 0
        while i < s.count {
            if i + t.count <= s.count {
                var match = true
                for j in 0..<t.count where s[i + j] != t[j] { match = false; break }
                if match { out += r; i += t.count; continue }
            }
            out.append(s[i])
            i += 1
        }
        return NSString(utf8String: out)
    }
    public func rangeOfString(_ needle: NSString) -> NSRange {
        let s = Array(String(cString: utf8String!))
        let t = Array(String(cString: needle.utf8String!))
        if t.isEmpty { return NSRange(location: 0, length: 0) }
        if t.count <= s.count {
            for i in 0...(s.count - t.count) {
                var match = true
                for j in 0..<t.count where s[i + j] != t[j] { match = false; break }
                if match { return NSRange(location: i, length: t.count) }
            }
        }
        return NSRange(location: NSNotFound, length: 0)
    }
    @objc public func isEqualToString(_ other: NSString) -> Int32 {
        let a = utf8String.map { String(cString: $0) } ?? ""
        let b = other.utf8String.map { String(cString: $0) } ?? ""
        return a == b ? 1 : 0
    }
}

extension NSNumber {
    @objc public func compare(_ other: NSNumber) -> Int32 {
        let a = doubleValue, b = other.doubleValue
        return a < b ? -1 : (a > b ? 1 : 0)
    }
    @objc public func isEqualToNumber(_ other: NSNumber) -> Int32 {
        return doubleValue == other.doubleValue ? 1 : 0
    }
}

// =====================================================================
// NSFileManager: richer attributes, enumeration, NSError variants, cwd/chdir
// =====================================================================

extension NSFileManager {

    private func pathString(_ p: UnsafePointer<CChar>?) -> String {
        return p == nil ? "" : String(cString: p!)
    }

    private func makeFileError(_ out: UnsafeMutablePointer<UnsafeRawPointer?>?, _ code: Int64, _ desc: String, path: String? = nil) {
        guard let out else { return }
        let ui = NSDictionary()
        ui.setString(NSString(utf8String: "NSLocalizedDescription"), NSString(utf8String: desc))
        if let path {
            ui.setString(NSString(utf8String: "NSFilePath"), NSString(utf8String: path))
            var url = "file://" + path
            if !url.hasPrefix("file:///") { url = "file:///" + path.trimmingPrefixSlashes() }
            ui.setString(NSString(utf8String: "NSURL"), NSString(utf8String: url))
        }
        let e = NSError(domain: "NSCocoaErrorDomain", code: code, userInfo: ui)
        out.pointee = UnsafeRawPointer(Unmanaged.passRetained(e).toOpaque())
    }

    private func errCodeFor(_ path: String, write: Bool) -> (Int64, String) {
        if !self.fileExistsInternal(path) {
            return (write ? 4 : 260, "The file \"\(path)\" doesn't exist.") // NSFileWriteNoSuchFileError / NSFileReadNoSuchFileError
        }
        if write { return (513, "You don't have permission to save the file.") }
        return (257, "You don't have permission to open the file.")
    }

    func fileExistsInternal(_ path: String) -> Bool {
        return path.withCString { dw_fs_exists($0) } != 0
    }

    /// `attributesOfItemAtPath:error:` — full NSFileManager attribute dictionary
    /// with NSFileSize, NSFileType, NSFileModificationDate (NSDate), posix
    /// permissions, owner/group ids and NSFileSystemFileNumber (st_ino fallback 0).
    @objc(attributesOfItemAtPath:error:)
    public func attributesOfItem(atPath path: UnsafePointer<CChar>?, error: UnsafeMutablePointer<UnsafeRawPointer?>?) -> NSDictionary? {
        let p = pathString(path)
        if dw_fs_exists(path) == 0 {
            makeFileError(error, 260, "The file \"\(p)\" doesn't exist.", path: p)
            return nil
        }
        let attrs = attributesOfItem(atPath: path) ?? NSDictionary()
        let m = dw_fs_mode(path)
        attrs.setNumber(NSString(utf8String: "NSFilePosixPermissions"), NSNumber(int64: Int64(m & 0o7777)))
        attrs.setNumber(NSString(utf8String: "NSFileOwnerAccountID"), NSNumber(int64: 0))
        attrs.setNumber(NSString(utf8String: "NSFileGroupOwnerAccountID"), NSNumber(int64: 0))
        attrs.setNumber(NSString(utf8String: "NSFileSystemFileNumber"), NSNumber(int64: 0))
        attrs.setNumber(NSString(utf8String: "NSFileSystemNumber"), NSNumber(int64: 0))
        let t = dw_fs_mtime(path)
        if t >= 0 { attrs.setNumber(NSString(utf8String: "NSFileModificationDate"), NSNumber(double: t)) }
        return attrs
    }

    /// `contentsOfDirectoryAtPath:error:` already exists; add URL NSError variant
    /// with path-keyed errors via the existing Swift URL function.

    /// `createFileAtPath:contents:attributes:` — create/overwrite a regular file.
    @objc public func createFile(atPath path: UnsafePointer<CChar>?, contents data: NSData?, attributes attr: NSDictionary?) -> Int32 {
        if let data {
            let n = data.length
            let b = data.bytes()
            if dw_fs_write_file(path, b, n) != 0 { return 0 }
            if let attr {
                if let perm = attr.numberForKey(NSString(utf8String: "NSFilePosixPermissions")) {
                    let mode = UInt32(perm.intValue)
                    _ = dw_fs_chmod(path, mode)
                }
            }
            return 1
        }
        let empty: [UInt8] = []
        return empty.withUnsafeBufferPointer { buf in
            dw_fs_write_file(path, buf.baseAddress, 0) == 0 ? 1 : 0
        }
    }

    /// `changeCurrentDirectoryPath:` / `setCurrentDirectoryPath:`.
    @objc public func changeCurrentDirectoryPath(_ path: UnsafePointer<CChar>?) -> Int32 {
        return dw_fs_chdir(path) == 0 ? 1 : 0
    }

    /// `destinationOfSymbolicLinkAtPath:error:`.
    @objc(destinationOfSymbolicLinkAtPath:error:)
    public func destinationOfSymbolicLink(atPath path: UnsafePointer<CChar>?, error: UnsafeMutablePointer<UnsafeRawPointer?>?) -> NSString? {
        var len = 0
        guard let p = dw_fs_readlink(path, &len) else {
            makeFileError(error, 260, "The file \"\(pathString(path))\" doesn't exist.", path: pathString(path))
            return nil
        }
        let s = NSString(utf8String: p.assumingMemoryBound(to: CChar.self))
        dw_fs_free(p)
        return s
    }

    @objc public func destinationOfSymbolicLink(atPath path: UnsafePointer<CChar>?) -> NSString? {
        return destinationOfSymbolicLink(atPath: path, error: nil)
    }

    /// `attributesOfItemAtPath:` URL variant (NSDictionary? with NSError**).
    public func attributesOfItem(at url: URL, error: UnsafeMutablePointer<UnsafeRawPointer?>?) -> NSDictionary? {
        return attributesOfItem(atPath: UnsafePointer(dw_strdup(url.path)!), error: error)
    }

    /// `enumeratorAtURL:includingPropertiesForKeys:options:errorHandler:` minimal:
    /// same recursive listing as enumeratorAtPath, with options bit 0x1 = skip
    /// subdirectory descendants, 0x4 = skip hidden names; missing path -> nil.
    public func enumerator(at url: URL, includingPropertiesForKeys keys: NSArray?, options: Int,
                           errorHandler handler: (@convention(block) (NSURL, NSError) -> Int32)?) -> NSEnumerator? {
        let p = UnsafePointer(dw_strdup(url.path)!)
        if dw_fs_exists(p) == 0 {
            if let handler {
                let d = NSDictionary()
                d.setString(NSString(utf8String: "NSLocalizedDescription"), NSString(utf8String: "The file \"\(url.path)\" doesn't exist."))
                d.setString(NSString(utf8String: "NSFilePath"), NSString(utf8String: url.path))
                let e = NSError(domain: "NSCocoaErrorDomain", code: 260, userInfo: d)
                _ = handler(url.ns, e)
            }
            return nil
        }
        return enumerator(atPath: p, options: options)
    }
    @objc public func enumerator(atPath path: UnsafePointer<CChar>?, options: Int) -> NSEnumerator? {
        guard dw_fs_exists(path) != 0 else { return nil }
        var out: [NSObject] = []
        let root = pathString(path)
        func walk(_ rel: String) {
            let full = rel.isEmpty ? root : (root.hasSuffix("/") ? root + rel : root + "/" + rel)
            var len = 0
            guard let p = full.withCString({ dw_fs_listdir($0, &len) }) else { return }
            let bytes = p.assumingMemoryBound(to: UInt8.self)
            var names: [String] = []
            var start = 0
            for i in 0..<len where bytes[i] == 10 {
                if i > start {
                    var tmp = [CChar](repeating: 0, count: i - start + 1)
                    for j in start..<i { tmp[j - start] = CChar(bitPattern: bytes[j]) }
                    names.append(String(cString: tmp))
                }
                start = i + 1
            }
            dw_fs_free(p)
            for n in names {
                if options & 0x4 != 0 && n.hasPrefix(".") { continue }
                let childRel = rel.isEmpty ? n : rel + "/" + n
                out.append(NSString(utf8String: childRel))
                if options & 0x1 != 0 { continue }
                let childFull = full.hasSuffix("/") ? full + n : full + "/" + n
                if childFull.withCString({ dw_fs_is_dir($0) }) != 0 { walk(childRel) }
            }
        }
        walk("")
        return NSEnumerator.with(out)
    }
    @objc public func subpaths(atPath path: UnsafePointer<CChar>?, options: Int) -> NSArray? {
        guard let e = enumerator(atPath: path, options: options) else { return nil }
        let arr = NSArray()
        while let o = e.nextObject() { arr.addObject(o) }
        return arr
    }

    /// `enumeratorAtPath:` — recursive depth-first enumerator of relative paths
    /// (files and subdirectories, like Apple's NSDirectoryEnumerator for files).
    @objc(enumeratorAtPath:) public func enumerator(atPath path: UnsafePointer<CChar>?) -> NSEnumerator? {
        guard dw_fs_exists(path) != 0 else { return nil }
        var out: [NSObject] = []
        let root = pathString(path)
        func walk(_ rel: String) {
            let full = rel.isEmpty ? root : (root.hasSuffix("/") ? root + rel : root + "/" + rel)
            var len = 0
            guard let p = full.withCString({ dw_fs_listdir($0, &len) }) else { return }
            let bytes = p.assumingMemoryBound(to: UInt8.self)
            var names: [String] = []
            var start = 0
            for i in 0..<len where bytes[i] == 10 {
                if i > start {
                    var tmp = [CChar](repeating: 0, count: i - start + 1)
                    for j in start..<i { tmp[j - start] = CChar(bitPattern: bytes[j]) }
                    names.append(String(cString: tmp))
                }
                start = i + 1
            }
            dw_fs_free(p)
            for n in names {
                let childRel = rel.isEmpty ? n : rel + "/" + n
                out.append(NSString(utf8String: childRel))
                let childFull = full.hasSuffix("/") ? full + n : full + "/" + n
                if childFull.withCString({ dw_fs_is_dir($0) }) != 0 { walk(childRel) }
            }
        }
        walk("")
        return NSEnumerator.with(out)
    }

    /// `subpathsAtPath:` — all enumerated relative paths as an NSArray.
    @objc public func subpaths(atPath path: UnsafePointer<CChar>?) -> NSArray? {
        guard let e = enumerator(atPath: path) else { return nil }
        let arr = NSArray()
        while let o = e.nextObject() { arr.addObject(o) }
        return arr
    }

    /// `replaceItemAtURL:withItemAtURL:backupItemName:options:resultingItemURL:error:` minimal:
    /// moves the new item into place, optionally keeping a backup copy.
    public func replaceItem(at originalURL: URL, withItemAt newURL: URL, backupItemName: String?, options: Int) -> URL? {
        let dst = UnsafePointer(dw_strdup(originalURL.path)!)
        let src = UnsafePointer(dw_strdup(newURL.path)!)
        if let backup = backupItemName {
            let bakPath = originalURL.deletingLastPathComponent().path + "/" + backup
            _ = bakPath.withCString { b in dw_fs_copy(dst, b) }
        }
        _ = dw_fs_remove(dst)
        if dw_fs_move(src, dst) == 0 { return originalURL }
        return nil
    }
}

extension String {
    func trimmingPrefixSlashes() -> String {
        var s = self
        while s.hasPrefix("/") { s.removeFirst() }
        return s
    }
}

// =====================================================================
// Extended Foundation APIs: string encodings/trimming, base64, collection
// editing, NSUserDefaults/NSBundle/NSFileManager helpers, URLComponents
// query items, NSFileHandle writing, locks, NSScanner, NSDate helpers.
// =====================================================================

@_silgen_name("getenv")
func dw_getenv_c(_ name: UnsafePointer<CChar>?) -> UnsafePointer<CChar>?

private func _dwStringBytes(_ s: NSString) -> [UInt8] {
    guard let p = s.utf8String else { return [] }
    let n = dw_strlen_c(p)
    let bp = UnsafeRawPointer(p).assumingMemoryBound(to: UInt8.self)
    return (0..<n).map { bp[$0] }
}

// ---- NSString / NSData encoding + base64 ----

extension NSString {
    @objc public func dataUsingEncoding(_ encoding: Int) -> NSData? {
        let bytes = _dwStringBytes(self)
        return NSData(bytes: bytes, count: bytes.count)
    }
    @objc(dataUsingEncoding:allowLossyConversion:) public func dataUsingEncodingLossy(_ encoding: Int, allowLossyConversion: Bool) -> NSData? {
        let bytes = _dwStringBytes(self)
        return NSData(bytes: bytes, count: bytes.count)
    }
    @objc(initWithData:encoding:) public convenience init?(data: NSData, encoding: Int) {
        let n = data.length
        let p = data.bytes()
        let buf = dw_malloc(n + 1)!.assumingMemoryBound(to: CChar.self)
        if n > 0, let p { _ = dw_memcpy(buf, UnsafeRawPointer(p), n) }
        buf[n] = 0
        self.init(utf8String: buf)
        dw_free_raw(UnsafeMutableRawPointer(buf))
    }
    @objc public func stringByTrimmingCharactersInSet(_ set: NSCharacterSet) -> NSString {
        let chars = Array(String(cString: utf8String!))
        var lo = 0, hi = chars.count
        func inSet(_ c: Character) -> Bool {
            let sc = c.unicodeScalars.first!.value
            return set.contains(UInt8(truncatingIfNeeded: sc)) != 0
        }
        while lo < hi && inSet(chars[lo]) { lo += 1 }
        while hi > lo && inSet(chars[hi - 1]) { hi -= 1 }
        return NSString(utf8String: String(chars[lo..<hi]))
    }
    @objc public func capitalizedString() -> NSString {
        let chars = Array(String(cString: utf8String!))
        var out = ""
        var newWord = true
        for c in chars {
            if c == " " || c == "\t" || c == "\n" {
                newWord = true; out.append(c); continue
            }
            if newWord, let a = c.asciiValue, a >= 97 && a <= 122 {
                out.append(Character(UnicodeScalar(a - 32)))
            } else { out.append(c) }
            newWord = false
        }
        return NSString(utf8String: out)
    }
    @objc public func commonPrefix(with other: NSString) -> NSString {
        let a = Array(String(cString: utf8String!)), b = Array(String(cString: other.utf8String!))
        var i = 0
        while i < a.count && i < b.count && a[i] == b[i] { i += 1 }
        return NSString(utf8String: String(a[0..<i]))
    }
    @objc public func caseInsensitiveCompare(_ other: NSString) -> Int32 {
        let a = String(cString: utf8String!).lowercased()
        let b = String(cString: other.utf8String!).lowercased()
        if a < b { return -1 }
        if a > b { return 1 }
        return 0
    }
    @objc public func substringFromIndex(_ i: Int) -> NSString { return substring(i) }
    @objc public func substringToIndex(_ i: Int) -> NSString { return substringWithRange(0, i) }
    @objc(stringByReplacingOccurrencesOfString:withString:)
    public func stringByReplacingOccurrencesOfString(_ t: NSString, withString r: NSString) -> NSString {
        return replacingOccurrences(of: t, with: r)
    }
}

private let _b64Alphabet: [UInt8] = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/".utf8)

private func _dwBase64Encode(_ src: [UInt8]) -> String {
    var out: [UInt8] = []
    out.reserveCapacity((src.count + 2) / 3 * 4)
    var i = 0
    while i < src.count {
        let b0 = Int(src[i])
        let b1 = i + 1 < src.count ? Int(src[i + 1]) : 0
        let b2 = i + 2 < src.count ? Int(src[i + 2]) : 0
        out.append(_b64Alphabet[(b0 >> 2) & 0x3f])
        out.append(_b64Alphabet[((b0 & 3) << 4) | (b1 >> 4)])
        if i + 1 < src.count { out.append(_b64Alphabet[((b1 & 0x0f) << 2) | (b2 >> 6)]) } else { out.append(61) }
        if i + 2 < src.count { out.append(_b64Alphabet[b2 & 0x3f]) } else { out.append(61) }
        i += 3
    }
    return String(decoding: out, as: UTF8.self)
}

private func _dwBase64Decode(_ str: String, ignoreUnknown: Bool) -> [UInt8]? {
    var table = [Int](repeating: -1, count: 256)
    for (i, c) in _b64Alphabet.enumerated() { table[Int(c)] = i }
    let bytes = Array(str.utf8)
    var out: [UInt8] = []
    var buf = 0, bits = 0
    var pad = 0
    for b in bytes {
        if b == 61 { pad += 1; continue }
        if b == 32 || b == 9 || b == 10 || b == 13 {
            if ignoreUnknown { continue }
            return nil
        }
        let v = table[Int(b)]
        if v < 0 {
            if ignoreUnknown { continue }
            return nil
        }
        buf = (buf << 6) | v
        bits += 6
        if bits >= 8 {
            bits -= 8
            out.append(UInt8((buf >> bits) & 0xff))
        }
    }
    if !ignoreUnknown && bits >= 6 { return nil }
    _ = pad
    return out
}

extension NSData {
    public func subdataWithRange(_ r: NSRange) -> NSData {
        let total = length
        let loc = Swift.max(0, Swift.min(r.location, total))
        let len = Swift.max(0, Swift.min(r.length, total - loc))
        if len == 0 { return NSData(bytes: nil, count: 0) }
        return NSData(bytes: bytes()! + loc, count: len)
    }
    @objc public func base64EncodedStringWithOptions(_ options: Int) -> NSString {
        let p = bytes()
        let n = length
        let src: [UInt8] = (p != nil && n > 0) ? (0..<n).map { p![$0] } : []
        return NSString(utf8String: _dwBase64Encode(src))
    }
    @objc public func base64EncodedDataWithOptions(_ options: Int) -> NSData {
        let s = base64EncodedStringWithOptions(options)
        let bytes = _dwStringBytes(s)
        return NSData(bytes: bytes, count: bytes.count)
    }
    @objc(initWithBase64EncodedString:options:)
    public convenience init?(base64EncodedString s: NSString, options: Int) {
        guard let dec = _dwBase64Decode(String(cString: s.utf8String!), ignoreUnknown: options & 1 != 0) else { return nil }
        self.init(bytes: dec, count: dec.count)
    }
    @objc public func isEqualToData(_ other: NSData) -> Int32 {
        if length != other.length { return 0 }
        let n = length
        let a = bytes(), b = other.bytes()
        for i in 0..<n where a![i] != b![i] { return 0 }
        return 1
    }
}

extension NSMutableData {
    @objc public func appendData(_ other: NSData) {
        appendBytes(other.bytes(), length: other.length)
    }
    @objc public func setData(_ other: NSData) {
        appendBytes(other.bytes(), length: other.length)
    }
    public func setLength(_ n: Int) {
        length = n
    }
}

extension Data {
    @_semantics("convertToObjectiveC") public func _bridgeToObjectiveC() -> NSData {
        return self.ns
    }
    public init?(base64Encoded string: String, options: Int = 0) {
        guard let dec = _dwBase64Decode(string, ignoreUnknown: options & 1 != 0) else { return nil }
        self.ns = NSData(bytes: dec, count: dec.count)
    }
    public func base64EncodedString(options: Int = 0) -> String {
        let p = ns.bytes()
        let n = ns.length
        let src: [UInt8] = (p != nil && n > 0) ? (0..<n).map { p![$0] } : []
        return _dwBase64Encode(src)
    }
    public func subdata(in range: Range<Int>) -> Data {
        let lo = Swift.max(0, Swift.min(range.lowerBound, count))
        let hi = Swift.max(lo, Swift.min(range.upperBound, count))
        if hi == lo { return Data() }
        return Data(ns.subdataWithRange(NSRange(location: lo, length: hi - lo)))
    }
    public func withUnsafeBytes<Result>(_ body: (UnsafeRawBufferPointer) throws -> Result) rethrows -> Result {
        let b = bytes
        return try b.withUnsafeBytes { try body($0) }
    }
}

// ---- NSArray / NSMutableArray / NSDictionary editing ----

extension NSArray {
    @objc public func componentsJoinedByString(_ sep: NSString) -> NSString {
        let items = allObjectsSwift()
        var out = ""
        let s = String(cString: sep.utf8String!)
        for (i, o) in items.enumerated() {
            if i > 0 { out += s }
            let raw = UnsafeRawPointer(Unmanaged.passUnretained(o).toOpaque())
            if dw_objc_isKindOf(raw, "NSString") {
                out += String(cString: (o as! NSString).utf8String!)
            } else {
                out += String(cString: o.className().utf8String!)
            }
        }
        return NSString(utf8String: out)
    }
    public func subarrayWithRange(_ r: NSRange) -> NSArray {
        let items = allObjectsSwift()
        let loc = Swift.max(0, Swift.min(r.location, items.count))
        let end = Swift.max(loc, Swift.min(loc + r.length, items.count))
        let arr = NSArray()
        if loc < end { for o in items[loc..<end] { arr.addObject(o) } }
        return arr
    }
    @objc public func arrayByAddingObject(_ o: NSObject) -> NSArray {
        let arr = NSArray()
        for x in allObjectsSwift() { arr.addObject(x) }
        arr.addObject(o)
        return arr
    }
    @objc public func arrayByAddingObjectsFromArray(_ other: NSArray) -> NSArray {
        let arr = NSArray()
        for x in allObjectsSwift() { arr.addObject(x) }
        for x in other.allObjectsSwift() { arr.addObject(x) }
        return arr
    }
    @objc public func indexOfObjectIdenticalTo(_ o: NSObject) -> Int {
        for (i, x) in allObjectsSwift().enumerated() where x === o { return i }
        return NSNotFound
    }
    @objc public func isEqualToArray(_ other: NSArray) -> Int32 {
        let a = allObjectsSwift(), b = other.allObjectsSwift()
        if a.count != b.count { return 0 }
        for i in 0..<a.count { if NSSet.keyOf(a[i]) != NSSet.keyOf(b[i]) { return 0 } }
        return 1
    }
    @objc public func enumerateObjectsUsingBlock(_ block: @escaping @convention(block) (NSObject, Int, UnsafeMutablePointer<Int32>) -> Void) {
        let items = allObjectsSwift()
        var stop: Int32 = 0
        for (i, o) in items.enumerated() {
            if stop != 0 { break }
            var s: Int32 = 0
            block(o, i, &s)
            stop = s
        }
    }
    @objc public func firstObjectCommonWithArray(_ other: NSArray) -> NSObject? {
        let b = other.allObjectsSwift().map { NSSet.keyOf($0) }
        for x in allObjectsSwift() { if b.contains(NSSet.keyOf(x)) { return x } }
        return nil
    }
}

extension NSMutableArray {
    private func rebuildArray(_ objs: [NSObject]) {
        CFArrayRemoveAllValues(cfValue())
        extras.removeAll()
        for o in objs { addObject(o) }
    }
    @objc public func removeObjectAtIndex(_ i: Int) {
        var items = allObjectsSwift()
        if i >= 0 && i < items.count { items.remove(at: i); rebuildArray(items) }
    }
    @objc public func removeLastObject() {
        var items = allObjectsSwift()
        if !items.isEmpty { items.removeLast(); rebuildArray(items) }
    }
    @objc public func removeObject(_ o: NSObject) {
        let k = NSSet.keyOf(o)
        rebuildArray(allObjectsSwift().filter { NSSet.keyOf($0) != k })
    }
    @objc public func removeObjectIdenticalTo(_ o: NSObject) {
        rebuildArray(allObjectsSwift().filter { $0 !== o })
    }
    @objc public func addObjectsFromArray(_ a: NSArray) {
        for o in a.allObjectsSwift() { addObject(o) }
    }
    @objc public func insertObject(_ o: NSObject, atIndex i: Int) {
        var items = allObjectsSwift()
        let pos = Swift.max(0, Swift.min(i, items.count))
        items.insert(o, at: pos)
        rebuildArray(items)
    }
    @objc public func replaceObjectAtIndex(_ i: Int, withObject o: NSObject) {
        var items = allObjectsSwift()
        if i >= 0 && i < items.count { items[i] = o; rebuildArray(items) }
    }
    @objc public func exchangeObjectAtIndex(_ i: Int, withObjectAtIndex j: Int) {
        var items = allObjectsSwift()
        if i >= 0 && i < items.count && j >= 0 && j < items.count {
            items.swapAt(i, j); rebuildArray(items)
        }
    }
    @objc public func setArray(_ a: NSArray) {
        rebuildArray(a.allObjectsSwift())
    }
    @objc public func removeAllObjects() {
        CFArrayRemoveAllValues(cfValue())
        extras.removeAll()
    }
    @objc public func sortUsingComparator(_ cmp: @escaping @convention(block) (NSObject, NSObject) -> Int32) {
        let src = allObjectsSwift()
        var out: [NSObject] = []
        for o in src {
            var pos = out.count
            for i in 0..<out.count where cmp(o, out[i]) < 0 { pos = i; break }
            out.insert(o, at: pos)
        }
        rebuildArray(out)
    }
}

@_silgen_name("CFDictionaryRemoveAllValues")
func CFDictionaryRemoveAllValues(_ d: UnsafeRawPointer?)

extension NSDictionary {
    public var allValues: [Any] {
        let a = allValuesArray()
        var out: [Any] = []
        for i in 0..<a.count() { if let o = a.objectAt(i) { out.append(o) } }
        return out
    }
    @objc public func allValuesArray() -> NSArray {
        let arr = NSArray()
        let keys = allKeysArray()
        for i in 0..<keys.count() {
            guard let k = keys.objectAt(i), dw_objc_isKindOf(UnsafeRawPointer(Unmanaged.passUnretained(k).toOpaque()), "NSString") else { continue }
            if let v = objectForKey(k as! NSString) { arr.addObject(v) }
        }
        return arr
    }
    @objc public func isEqualToDictionary(_ other: NSDictionary) -> Int32 {
        if count() != other.count() { return 0 }
        let keys = allKeysArray()
        for i in 0..<keys.count() {
            guard let k = keys.objectAt(i) as? NSString, let a = objectForKey(k), let b = other.objectForKey(k) else { return 0 }
            if NSSet.keyOf(a) != NSSet.keyOf(b) { return 0 }
        }
        return 1
    }
    @objc public func objectsForKeys(_ keys: NSArray, notFoundMarker marker: NSObject) -> NSArray {
        let arr = NSArray()
        for i in 0..<keys.count() {
            if let k = keys.objectAt(i), dw_objc_isKindOf(UnsafeRawPointer(Unmanaged.passUnretained(k).toOpaque()), "NSString"), let v = objectForKey(k as! NSString) { arr.addObject(v) }
            else { arr.addObject(marker) }
        }
        return arr
    }
    @objc public func enumerateKeysAndObjectsUsingBlock(_ block: @escaping @convention(block) (NSObject, NSObject, UnsafeMutablePointer<Int32>) -> Void) {
        let keys = allKeysArray()
        var stop: Int32 = 0
        for i in 0..<keys.count() {
            if stop != 0 { break }
            guard let k = keys.objectAt(i), dw_objc_isKindOf(UnsafeRawPointer(Unmanaged.passUnretained(k).toOpaque()), "NSString"), let v = objectForKey(k as! NSString) else { continue }
            var s: Int32 = 0
            block(k, v, &s)
            stop = s
        }
    }
}

extension NSMutableDictionary {
    @objc public func removeAllObjects() {
        CFDictionaryRemoveAllValues(cfValue())
        extras.removeAll()
    }
    @objc public func addEntriesFromDictionary(_ other: NSDictionary) {
        let keys = other.allKeysArray()
        for i in 0..<keys.count() {
            guard let k = keys.objectAt(i), dw_objc_isKindOf(UnsafeRawPointer(Unmanaged.passUnretained(k).toOpaque()), "NSString") else { continue }
            if let v = other.objectForKey(k as! NSString) {
                setObject(v, forKey: k as! NSString)
            }
        }
    }
    @objc public func setDictionary(_ other: NSDictionary) {
        removeAllObjects()
        addEntriesFromDictionary(other)
    }
    @objc public func removeObjectsForKeys(_ keys: NSArray) {
        for i in 0..<keys.count() {
            guard let k = keys.objectAt(i), dw_objc_isKindOf(UnsafeRawPointer(Unmanaged.passUnretained(k).toOpaque()), "NSString") else { continue }
            removeObjectForKey(k as! NSString)
        }
    }
}

// ---- NSUserDefaults extra accessors ----

extension NSUserDefaults {
    @objc public func objectForKey(_ key: NSString) -> NSObject? { return values.objectForKey(key) }
    @objc public func setObject(_ v: NSObject?, forKey key: NSString) {
        if let v { values.setObject(v, forKey: key) } else { values.removeObjectForKey(key) }
        _persist()
    }
    @objc public func registerDefaults(_ d: NSDictionary) {
        let keys = d.allKeysArray()
        for i in 0..<keys.count() {
            guard let k = keys.objectAt(i), dw_objc_isKindOf(UnsafeRawPointer(Unmanaged.passUnretained(k).toOpaque()), "NSString") else { continue }
            let ks = k as! NSString
            if values.objectForKey(ks) == nil, let v = d.objectForKey(ks) { values.setObject(v, forKey: ks) }
        }
    }
    @objc public func stringForKey(_ key: NSString) -> NSString? { return string(key) }
    @objc public func boolForKey(_ key: NSString) -> Int32 {
        if let n = values.numberForKey(key) { return n.intValue != 0 ? 1 : 0 }
        if let s = string(key)?.utf8String.map({ String(cString: $0) }) {
            let l = s.lowercased()
            if l == "yes" || l == "true" { return 1 }
            return (Int64(_dwParseDouble(l) ?? 0) != 0) ? 1 : 0
        }
        return 0
    }
    @objc public func setBool(_ v: Int32, forKey key: NSString) {
        values.setNumber(key, NSNumber(int64: v != 0 ? 1 : 0))
        _persist()
    }
    @objc public func doubleForKey(_ key: NSString) -> Double {
        if let n = values.numberForKey(key) { return n.doubleValue }
        if let s = string(key)?.utf8String.map({ String(cString: $0) }) { return _dwParseDouble(s) ?? 0 }
        return 0
    }
    @objc public func setDouble(_ v: Double, forKey key: NSString) {
        values.setNumber(key, NSNumber(double: v))
        _persist()
    }
    @objc public func dictionaryRepresentation() -> NSDictionary {
        let d = NSMutableDictionary()
        d.addEntriesFromDictionary(values)
        return d
    }
    // ObjC-selector-named setters (SDK signatures: setInteger:forKey: etc.)
    @objc(setInteger:forKey:) public func setIntegerObjC(_ v: Int, forKey key: NSString) {
        values.setNumber(key, NSNumber(int64: Int64(v))); _persist()
    }
    @objc(setFloat:forKey:) public func setFloatObjC(_ v: Float, forKey key: NSString) {
        values.setNumber(key, NSNumber(double: Double(v))); _persist()
    }
    @objc(removeObjectForKey:) public func removeObjectForKeyObjC(_ key: NSString) {
        values.removeObjectForKey(key); _persist()
    }
}

// NSUserDefaults.integer must also read NSNumber values written via setObject/setBool.
extension NSUserDefaults {
    @objc public func integerForKey(_ key: NSString) -> Int64 {
        if let n = values.numberForKey(key) { return Int64(n.intValue) }
        return integer(key)
    }
}

// ---- NSBundle helpers ----

extension NSBundle {
    @objc public var bundleIdentifier: String? {
        if let b = _loadInfoPlist()?.objectForKey(NSString(utf8String: "CFBundleIdentifier")) as? NSString {
            if let p = b.utf8String { return String(cString: p) }
        }
        return "org.darwulator.bundle"
    }
    @objc public var infoDictionary: [String : Any]? {
        let d = NSMutableDictionary()
        if let pl = _loadInfoPlist() {
            for k in pl.allKeysArray().allObjectsSwift() {
                if let ks = k as? NSString, let s = ks.utf8String, let v = pl.objectForKey(ks) { d.setObject(v, forKey: ks) }
            }
        } else {
            d.setObject(NSString(utf8String: "darwulator"), forKey: NSString(utf8String: "CFBundleName"))
            d.setObject(NSString(utf8String: "1.0"), forKey: NSString(utf8String: "CFBundleShortVersionString"))
            d.setObject(NSString(utf8String: "org.darwulator.bundle"), forKey: NSString(utf8String: "CFBundleIdentifier"))
        }
        var out: [String: Any] = [:]
        for k in d.allKeysArray().allObjectsSwift() {
            if let ks = k as? NSString, let s = ks.utf8String { out[String(cString: s)] = d.objectForKey(ks) as Any }
        }
        return out
    }
    @objc public func infoDictionaryValue() -> NSDictionary? {
        if let pl = _loadInfoPlist() { return pl }
        let d = NSMutableDictionary()
        d.setObject(NSString(utf8String: "darwulator"), forKey: NSString(utf8String: "CFBundleName"))
        d.setObject(NSString(utf8String: "1.0"), forKey: NSString(utf8String: "CFBundleShortVersionString"))
        d.setObject(NSString(utf8String: "org.darwulator.bundle"), forKey: NSString(utf8String: "CFBundleIdentifier"))
        return d
    }
    @objc public func objectForInfoDictionaryKey(_ key: NSString) -> NSObject? {
        return infoDictionaryValue()?.objectForKey(key)
    }
    @objc public func URLForResource(_ name: NSString, withExtension ext: NSString?) -> NSURL? {
        guard let p = pathForResource(name, ofType: ext) else { return nil }
        let u = NSURL(filePath: p)
        dw_free_raw(UnsafeMutableRawPointer(mutating: p))
        return u
    }
}

// ---- NSFileManager URL helpers ----

extension NSFileManager {
    @objc public func temporaryDirectory() -> NSURL {
        return NSURL(filePath: "/tmp")
    }
    public func urls(for directory: Int, in domain: Int) -> [URL] {
        return [URL(fileURLWithPath: _dwSearchPath(directory, domain, appID: _dwBundleIdentifierPath()))]
    }
    public func url(for directory: Int, in domain: Int, appropriateFor url: URL?, create: Bool) -> URL? {
        let p = _dwSearchPath(directory, domain, appID: _dwBundleIdentifierPath())
        if create { _ = p.withCString { dw_fs_mkdir($0, 1) } }
        return URL(fileURLWithPath: p)
    }
    @objc(URLForDirectory:inDomain:appropriateForURL:create:error:)
    public func URLForDirectory(_ directory: Int, inDomain domain: Int, appropriateForURL url: NSURL?, create: Bool, error: UnsafeMutablePointer<UnsafeRawPointer?>?) -> NSURL? {
        let p = _dwSearchPath(directory, domain, appID: _dwBundleIdentifierPath())
        if create { _ = p.withCString { dw_fs_mkdir($0, 1) } }
        return NSURL(filePath: p)
    }
    @objc public func URLsForDirectory(_ directory: Int, inDomains domain: Int) -> NSArray {
        let a = NSArray()
        a.addString(NSString(utf8String: _dwSearchPath(directory, domain, appID: _dwBundleIdentifierPath())))
        return a
    }
    @objc public func contentsOfDirectoryAtURL(_ url: NSURL, includingPropertiesForKeys keys: NSArray?, options: Int, error: UnsafeMutablePointer<UnsafeRawPointer?>?) -> NSArray? {
        let names = contentsOfDirectory(atPath: url.pathCString())
        guard let names else {
            makeFileError(error, 260, "The folder doesn't exist.", path: url.path)
            return nil
        }
        let urls = NSArray()
        let base = url.path ?? ""
        for i in 0..<names.count() {
            if let n = names.stringAt(i)?.utf8String {
                urls.addString(NSString(utf8String: base + "/" + String(cString: n)))
            }
        }
        return urls
    }
}

// ---- URLQueryItem / URLComponents.queryItems ----

public struct URLQueryItem: Equatable {
    public var name: String
    public var value: String?
    public init(name: String, value: String? = nil) {
        self.name = name
        self.value = value
    }
}

extension URLComponents {
    public var queryItems: [URLQueryItem]? {
        get {
            guard let q = query else { return nil }
            if q.isEmpty { return [] }
            var items: [URLQueryItem] = []
            for part in q.split(separator: "&", omittingEmptySubsequences: false) {
                let s = String(part)
                if let eq = s.firstIndex(of: "=") {
                    items.append(URLQueryItem(name: String(s[..<eq]), value: String(s[s.index(after: eq)...])))
                } else {
                    items.append(URLQueryItem(name: s, value: nil))
                }
            }
            return items
        }
        set {
            guard let items = newValue else { query = nil; return }
            var parts: [String] = []
            for it in items {
                if let v = it.value { parts.append(it.name + "=" + v) } else { parts.append(it.name) }
            }
            query = parts.joined(separator: "&")
        }
    }
    public var url: URL? {
        guard let s = string else { return nil }
        return URL(string: s)
    }
}

// ---- NSFileHandle writing / positioning ----

extension NSFileHandle {
    @objc public func seekToFileOffset(_ o: Int) { offset = max(0, o) }
    @objc public func seekToEndOfFile() -> Int { offset = data.length; return offset }
    @objc public func readDataUpToLength(_ n: Int) -> NSData? { return readDataOfLength(n) }
    @objc public func truncateFileAtOffset(_ o: Int) {
        let n = max(0, min(o, data.length))
        data = n == 0 ? NSData(bytes: nil, count: 0) : NSData(bytes: data.bytes(), count: n)
        offset = min(offset, n)
    }
    @objc public func synchronizeFile() {
        guard let p = path else { return }
        _ = data.writeToFile(p)
    }
    @objc public func writeData(_ d: NSData) {
        let nd = NSMutableData()
        if offset > 0 && data.length > 0 {
            let keep = min(offset, data.length)
            nd.appendBytes(data.bytes(), length: keep)
        }
        while nd.length < offset { nd.appendBytes([0], length: 1) }
        nd.appendBytes(d.bytes(), length: d.length)
        if offset + d.length < data.length {
            nd.appendBytes(data.bytes()! + offset + d.length, length: data.length - offset - d.length)
        }
        data = nd
        offset += d.length
        synchronizeFile()
    }
}

// ---- Locks (single-threaded cooperative: lock/unlock are no-ops) ----

// Real pthread-backed locks: with worker threads (URLSession async tasks,
// Dispatch global queues) NSLock must actually block.
@_silgen_name("pthread_mutex_init")
private func _nsPthreadMutexInit(_ m: UnsafeMutableRawPointer?, _ a: UnsafeRawPointer?) -> Int32
@_silgen_name("pthread_mutex_destroy")
private func _nsPthreadMutexDestroy(_ m: UnsafeMutableRawPointer?) -> Int32
@_silgen_name("pthread_mutex_lock")
private func _nsPthreadMutexLock(_ m: UnsafeMutableRawPointer?) -> Int32
@_silgen_name("pthread_mutex_unlock")
private func _nsPthreadMutexUnlock(_ m: UnsafeMutableRawPointer?) -> Int32
@_silgen_name("pthread_mutex_trylock")
private func _nsPthreadMutexTrylock(_ m: UnsafeMutableRawPointer?) -> Int32
@_silgen_name("pthread_mutexattr_init")
private func _nsPthreadMutexattrInit(_ a: UnsafeMutableRawPointer?) -> Int32
@_silgen_name("pthread_mutexattr_destroy")
private func _nsPthreadMutexattrDestroy(_ a: UnsafeMutableRawPointer?) -> Int32
@_silgen_name("pthread_mutexattr_settype")
private func _nsPthreadMutexattrSettype(_ a: UnsafeMutableRawPointer?, _ t: Int32) -> Int32
@_silgen_name("pthread_cond_init")
private func _nsPthreadCondInit(_ c: UnsafeMutableRawPointer?, _ a: UnsafeRawPointer?) -> Int32
@_silgen_name("pthread_cond_destroy")
private func _nsPthreadCondDestroy(_ c: UnsafeMutableRawPointer?) -> Int32
@_silgen_name("pthread_cond_wait")
private func _nsPthreadCondWait(_ c: UnsafeMutableRawPointer?, _ m: UnsafeMutableRawPointer?) -> Int32
@_silgen_name("pthread_cond_signal")
private func _nsPthreadCondSignal(_ c: UnsafeMutableRawPointer?) -> Int32
@_silgen_name("pthread_cond_broadcast")
private func _nsPthreadCondBroadcast(_ c: UnsafeMutableRawPointer?) -> Int32
@_silgen_name("pthread_self")
private func _nsPthreadSelf() -> UInt
@_silgen_name("pthread_create")
private func _nsPthreadCreate(_ t: UnsafeMutablePointer<UInt>?, _ a: UnsafeRawPointer?, _ f: @convention(c) (UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?, _ arg: UnsafeMutableRawPointer?) -> Int32
@_silgen_name("pthread_detach")
private func _nsPthreadDetach(_ t: UInt) -> Int32

@objc(NSLock)
public class NSLock: NSObject {
    var lockName: String = ""
    var mutex: [UInt8] = [UInt8](repeating: 0, count: 64)
    @objc public override init() { super.init(); mutex.withUnsafeMutableBytes { _ = _nsPthreadMutexInit($0.baseAddress, nil) } }
    deinit { mutex.withUnsafeMutableBytes { _ = _nsPthreadMutexDestroy($0.baseAddress) } }
    @objc public func lock() { mutex.withUnsafeMutableBytes { _ = _nsPthreadMutexLock($0.baseAddress) } }
    @objc public func unlock() { mutex.withUnsafeMutableBytes { _ = _nsPthreadMutexUnlock($0.baseAddress) } }
    @objc public func tryLock() -> Int32 { return mutex.withUnsafeMutableBytes { _nsPthreadMutexTrylock($0.baseAddress) == 0 ? 1 : 0 } }
    @objc public var name: String? {
        get { return lockName.isEmpty ? nil : lockName }
        set { lockName = newValue ?? "" }
    }
    @objc public func nameValue() -> NSString? { return lockName.isEmpty ? nil : NSString(utf8String: lockName) }
}

@objc(NSRecursiveLock)
public class NSRecursiveLock: NSObject {
    var lockName: String = ""
    var mutex: [UInt8] = [UInt8](repeating: 0, count: 64)
    var owner: UInt = 0
    var depth: Int = 0
    @objc public override init() {
        super.init()
        var attr = [UInt8](repeating: 0, count: 16)
        attr.withUnsafeMutableBytes { _ = _nsPthreadMutexattrInit($0.baseAddress) }
        // PTHREAD_MUTEX_RECURSIVE on Linux is 1.
        attr.withUnsafeMutableBytes { _ = _nsPthreadMutexattrSettype($0.baseAddress, 1) }
        mutex.withUnsafeMutableBytes { _ = _nsPthreadMutexInit($0.baseAddress, attr.withUnsafeBytes { $0.baseAddress }) }
        attr.withUnsafeMutableBytes { _ = _nsPthreadMutexattrDestroy($0.baseAddress) }
    }
    deinit { mutex.withUnsafeMutableBytes { _ = _nsPthreadMutexDestroy($0.baseAddress) } }
    @objc public func lock() { mutex.withUnsafeMutableBytes { _ = _nsPthreadMutexLock($0.baseAddress) } }
    @objc public func unlock() { mutex.withUnsafeMutableBytes { _ = _nsPthreadMutexUnlock($0.baseAddress) } }
    @objc public func tryLock() -> Int32 { return mutex.withUnsafeMutableBytes { _nsPthreadMutexTrylock($0.baseAddress) == 0 ? 1 : 0 } }
    @objc public var name: String? {
        get { return lockName.isEmpty ? nil : lockName }
        set { lockName = newValue ?? "" }
    }
    @objc public func nameValue() -> NSString? { return lockName.isEmpty ? nil : NSString(utf8String: lockName) }
}

@objc(NSCondition)
public class NSCondition: NSObject {
    var mutex: [UInt8] = [UInt8](repeating: 0, count: 64)
    var cond: [UInt8] = [UInt8](repeating: 0, count: 48)
    var owner: UInt = 0
    var depth: Int = 0
    @objc public override init() {
        super.init()
        mutex.withUnsafeMutableBytes { _ = _nsPthreadMutexInit($0.baseAddress, nil) }
        cond.withUnsafeMutableBytes { _ = _nsPthreadCondInit($0.baseAddress, nil) }
    }
    deinit {
        cond.withUnsafeMutableBytes { _ = _nsPthreadCondDestroy($0.baseAddress) }
        mutex.withUnsafeMutableBytes { _ = _nsPthreadMutexDestroy($0.baseAddress) }
    }
    @objc public func lock() {
        mutex.withUnsafeMutableBytes { _ = _nsPthreadMutexLock($0.baseAddress) }
        if owner == _nsPthreadSelf() { depth += 1 } else { owner = _nsPthreadSelf(); depth = 1 }
    }
    @objc public func unlock() {
        if owner == _nsPthreadSelf() { depth -= 1; if depth <= 0 { owner = 0; depth = 0 } }
        mutex.withUnsafeMutableBytes { _ = _nsPthreadMutexUnlock($0.baseAddress) }
    }
    @objc public func wait() -> Int32 {
        // Apple requires the lock to be held; when it is not (misuse, or the
        // old stubbed tests) behave as a non-blocking no-op instead of hanging.
        if owner != _nsPthreadSelf() { return 1 }
        return cond.withUnsafeMutableBytes { c in mutex.withUnsafeMutableBytes { m in _nsPthreadCondWait(c.baseAddress, m.baseAddress) } }
    }
    @objc public func signal() { cond.withUnsafeMutableBytes { _ = _nsPthreadCondSignal($0.baseAddress) } }
    @objc public func broadcast() { cond.withUnsafeMutableBytes { _ = _nsPthreadCondBroadcast($0.baseAddress) } }
}

// ---- NSScanner (minimal numeric/string scanning) ----

@objc(NSScanner)
public class NSScanner: NSObject {
    var src: NSString
    var loc: Int = 0
    var caseSensitiveFlag: Bool = true

    @objc public init(string: NSString) {
        self.src = string
        super.init()
    }
    @objc public class func scannerWithString(_ s: NSString) -> NSScanner {
        return NSScanner(string: s)
    }
    @objc public func string() -> NSString { return src }
    @objc public func setScanLocation(_ i: Int) { loc = max(0, min(i, src.length)) }
    @objc public func scanLocation() -> Int { return loc }
    @objc public func setCaseSensitive(_ b: Int32) { caseSensitiveFlag = b != 0 }
    @objc public func caseSensitive() -> Int32 { return caseSensitiveFlag ? 1 : 0 }
    private func chars() -> [Character] { return Array(String(cString: src.utf8String!)) }
    private func skipWS(_ c: [Character], _ i: inout Int) {
        while i < c.count && (c[i] == " " || c[i] == "\t" || c[i] == "\n" || c[i] == "\r") { i += 1 }
    }
    private func package(_ s: String) -> UnsafeRawPointer {
        return UnsafeRawPointer(Unmanaged.passRetained(NSString(utf8String: s)).toOpaque())
    }
    @objc public func isAtEnd() -> Int32 {
        let c = chars(); var i = loc; skipWS(c, &i)
        return i >= c.count ? 1 : 0
    }
    private func scanNumberText() -> String? {
        let c = chars()
        var i = loc
        skipWS(c, &i)
        var out = ""
        if i < c.count && (c[i] == "-" || c[i] == "+") { out.append(c[i]); i += 1 }
        var digits = 0
        while i < c.count && c[i].isNumber { out.append(c[i]); i += 1; digits += 1 }
        if i < c.count && c[i] == "." {
            out.append(c[i]); i += 1
            while i < c.count && c[i].isNumber { out.append(c[i]); i += 1; digits += 1 }
        }
        if digits == 0 { return nil }
        loc = i
        return out
    }
    @objc public func scanInt(_ out: UnsafeMutablePointer<Int32>?) -> Int32 {
        guard let s = scanNumberText(), let v = _dwParseDouble(s) else { return 0 }
        if let out { out.pointee = Int32(v) }
        return 1
    }
    @objc public func scanInteger(_ out: UnsafeMutablePointer<Int64>?) -> Int32 {
        guard let s = scanNumberText(), let v = _dwParseDouble(s) else { return 0 }
        if let out { out.pointee = Int64(v) }
        return 1
    }
    @objc public func scanDouble(_ out: UnsafeMutablePointer<Double>?) -> Int32 {
        guard let s = scanNumberText(), let v = _dwParseDouble(s) else { return 0 }
        if let out { out.pointee = v }
        return 1
    }
    @objc public func scanString(_ s: NSString, into out: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
        let c = chars(), t = Array(String(cString: s.utf8String!))
        var i = loc
        if caseSensitiveFlag == false {
            let lowerC = String(c[i...]).lowercased()
            let lowerT = String(t).lowercased()
            if lowerC.hasPrefix(lowerT) { i += t.count } else { return 0 }
        } else {
            if i + t.count > c.count { return 0 }
            for j in 0..<t.count where c[i + j] != t[j] { return 0 }
            i += t.count
        }
        loc = i
        if let out { out.pointee = package(String(t)) }
        return 1
    }
    @objc public func scanUpToString(_ s: NSString, into out: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
        let c = chars(), t = Array(String(cString: s.utf8String!))
        var i = loc
        skipWS(c, &i)
        var end = c.count
        if !t.isEmpty && i + t.count <= c.count {
            for k in i...(c.count - t.count) {
                var ok = true
                for j in 0..<t.count where c[k + j] != t[j] { ok = false; break }
                if ok { end = k; break }
            }
        } else if t.isEmpty { end = i }
        if end <= i { return 0 }
        let text = String(c[i..<end])
        loc = end
        if let out { out.pointee = package(text) }
        return 1
    }
    @objc public func scanCharactersFromSet(_ set: NSCharacterSet, into out: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
        let c = chars()
        var i = loc
        let start = i
        while i < c.count {
            let sc = c[i].unicodeScalars.first!.value
            if set.contains(UInt8(truncatingIfNeeded: sc)) != 0 { i += 1 } else { break }
        }
        if i == start { return 0 }
        let text = String(c[start..<i])
        loc = i
        if let out { out.pointee = package(text) }
        return 1
    }
}

// ---- NSProcessInfo / NSDate helpers ----

extension NSProcessInfo {
    @objc public func processorCount() -> Int { return 1 }
    @objc public func activeProcessorCount() -> Int { return 1 }
    @objc public func systemUptime() -> Double { return dw_time_interval_since_1970() }
    @objc public func hostName() -> NSString { return NSString(utf8String: "localhost") }
    @objc public func operatingSystemVersionString() -> NSString { return NSString(utf8String: "Version 26.0 (darwulator)") }
    @objc public func globallyUniqueString() -> NSString { return NSString(utf8String: NSUUID().uuidString) }
    @objc public func environment() -> NSDictionary {
        let d = NSMutableDictionary()
        if let p = dw_getenv_c("HOME") { d.setObject(NSString(utf8String: p), forKey: NSString(utf8String: "HOME")) }
        if let p = dw_getenv_c("PATH") { d.setObject(NSString(utf8String: p), forKey: NSString(utf8String: "PATH")) }
        if let p = dw_getenv_c("TZ") { d.setObject(NSString(utf8String: p), forKey: NSString(utf8String: "TZ")) }
        return d
    }
}

extension NSDate {
    @objc public func dateByAddingTimeInterval(_ t: Double) -> NSDate {
        return NSDate(timeIntervalSince1970: self.t + t)
    }
    @objc public var timeIntervalSinceNow: Double {
        return t - dw_time_interval_since_1970()
    }
    @objc public class var timeIntervalSinceReferenceDate: Double {
        return dw_time_interval_since_1970() - 978307200.0
    }
    @objc public func timeIntervalSinceDate(_ other: NSDate) -> Double {
        return t - other.t
    }
    @objc public func earlierDate(_ other: NSDate) -> NSDate {
        return t <= other.t ? self : other
    }
    @objc public func laterDate(_ other: NSDate) -> NSDate {
        return t >= other.t ? self : other
    }
    @objc public func isEqualToDate(_ other: NSDate) -> Int32 {
        return t == other.t ? 1 : 0
    }
}

// ---- Swift String / URL helpers (Foundation-style) ----

public func NSHomeDirectory() -> String {
    if let p = dw_getenv_c("HOME") { return String(cString: p) }
    return "/root"
}
public func NSTemporaryDirectory() -> String { return "/tmp/" }
public func NSUserName() -> String { return "root" }
public func NSFullUserName() -> String { return "root" }

@_cdecl("NSHomeDirectory")
public func NSHomeDirectoryC() -> UnsafeMutableRawPointer {
    return Unmanaged.passRetained(NSString(utf8String: NSHomeDirectory())).toOpaque()
}
@_cdecl("NSTemporaryDirectory")
public func NSTemporaryDirectoryC() -> UnsafeMutableRawPointer {
    return Unmanaged.passRetained(NSString(utf8String: NSTemporaryDirectory())).toOpaque()
}

extension String {
    public struct Encoding: RawRepresentable, Sendable, Hashable, ExpressibleByIntegerLiteral {
        public var rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(integerLiteral value: UInt) { self.rawValue = value }
        public static let ascii = Encoding(rawValue: 1)
        public static let nextstep = Encoding(rawValue: 2)
        public static let japaneseEUC = Encoding(rawValue: 3)
        public static let utf8 = Encoding(rawValue: 4)
        public static let isoLatin1 = Encoding(rawValue: 5)
        public static let symbol = Encoding(rawValue: 6)
        public static let nonLossyASCII = Encoding(rawValue: 7)
        public static let shiftJIS = Encoding(rawValue: 8)
        public static let isoLatin2 = Encoding(rawValue: 9)
        public static let unicode = Encoding(rawValue: 10)
        public static let windowsCP1251 = Encoding(rawValue: 11)
        public static let windowsCP1252 = Encoding(rawValue: 12)
        public static let windowsCP1253 = Encoding(rawValue: 13)
        public static let windowsCP1254 = Encoding(rawValue: 14)
        public static let windowsCP1250 = Encoding(rawValue: 15)
        public static let iso2022JP = Encoding(rawValue: 21)
        public static let macOSRoman = Encoding(rawValue: 30)
        public static let utf16 = Encoding(rawValue: 0x90000100)
        public static let utf16BigEndian = Encoding(rawValue: 0x90000100 | 0x00010000)
        public static let utf16LittleEndian = Encoding(rawValue: 0x90000100 | 0x00020000)
        public static let utf32 = Encoding(rawValue: 0x8c000100)
        public static let utf32BigEndian = Encoding(rawValue: 0x8c000100 | 0x00010000)
        public static let utf32LittleEndian = Encoding(rawValue: 0x8c000100 | 0x00020000)
    }
    public func data(using encoding: Encoding, allowLossyConversion: Bool = false) -> Data? {
        let bytes = Array(self.utf8)
        return Data(NSData(bytes: bytes, count: bytes.count))
    }
    public func data(using encoding: UInt) -> Data? {
        return data(using: Encoding(rawValue: encoding))
    }
    public init?(data: __shared Data, encoding: Encoding) {
        let bytes = data.bytes
        // strict UTF-8 validation
        var i = 0
        while i < bytes.count {
            let b = bytes[i]
            if b < 0x80 { i += 1; continue }
            var need = 0
            if b & 0xE0 == 0xC0 { need = 1 }
            else if b & 0xF0 == 0xE0 { need = 2 }
            else if b & 0xF8 == 0xF0 { need = 3 }
            else { return nil }
            if i + need >= bytes.count + 0 && i + need > bytes.count - 1 { return nil }
            var cp: UInt32 = UInt32(b & (need == 1 ? 0x1F : (need == 2 ? 0x0F : 0x07)))
            for j in 1...need {
                let c = bytes[i + j]
                if c & 0xC0 != 0x80 { return nil }
                cp = (cp << 6) | UInt32(c & 0x3F)
            }
            if (need == 1 && cp < 0x80) || (need == 2 && cp < 0x800) || (need == 3 && cp < 0x10000) || cp > 0x10FFFF || (cp >= 0xD800 && cp <= 0xDFFF) { return nil }
            i += need + 1
        }
        self = String(decoding: bytes, as: UTF8.self)
    }
    public func replacingOccurrences(of target: String, with replacement: String) -> String {
        if target.isEmpty { return self }
        let s = Array(self), t = Array(target)
        var out = ""
        var i = 0
        while i < s.count {
            if i + t.count <= s.count {
                var ok = true
                for j in 0..<t.count where s[i + j] != t[j] { ok = false; break }
                if ok { out += replacement; i += t.count; continue }
            }
            out.append(s[i])
            i += 1
        }
        return out
    }
    public func components(separatedBy separator: String) -> [String] {
        if separator.isEmpty { return Array(self).map { String($0) } }
        let s = Array(self), t = Array(separator)
        var out: [String] = []
        var cur = ""
        var i = 0
        while i < s.count {
            if i + t.count <= s.count {
                var ok = true
                for j in 0..<t.count where s[i + j] != t[j] { ok = false; break }
                if ok { out.append(cur); cur = ""; i += t.count; continue }
            }
            cur.append(s[i])
            i += 1
        }
        out.append(cur)
        return out
    }
    public func trimmingCharacters(in set: NSCharacterSet) -> String {
        let chars = Array(self)
        var lo = 0, hi = chars.count
        func inSet(_ c: Character) -> Bool {
            let sc = c.unicodeScalars.first!.value
            return set.contains(UInt8(truncatingIfNeeded: sc)) != 0
        }
        while lo < hi && inSet(chars[lo]) { lo += 1 }
        while hi > lo && inSet(chars[hi - 1]) { hi -= 1 }
        return String(chars[lo..<hi])
    }
    public var capitalized: String {
        let chars = Array(self)
        var out = ""
        var newWord = true
        for c in chars {
            if c == " " || c == "\t" || c == "\n" { newWord = true; out.append(c); continue }
            if newWord, let a = c.asciiValue, a >= 97 && a <= 122 {
                out.append(Character(UnicodeScalar(a - 32)))
            } else { out.append(c) }
            newWord = false
        }
        return out
    }
    public func commonPrefix(with other: String) -> String {
        let a = Array(self), b = Array(other)
        var i = 0
        while i < a.count && i < b.count && a[i] == b[i] { i += 1 }
        return String(a[0..<i])
    }
    public func range(of needle: String) -> Range<String.Index>? {
        let s = Array(self), t = Array(needle)
        if t.isEmpty { return startIndex..<startIndex }
        if t.count > s.count { return nil }
        for i in 0...(s.count - t.count) {
            var ok = true
            for j in 0..<t.count where s[i + j] != t[j] { ok = false; break }
            if ok {
                let lo = index(startIndex, offsetBy: i)
                let hi = index(lo, offsetBy: t.count)
                return lo..<hi
            }
        }
        return nil
    }
}

// =====================================================================
// Further Foundation conveniences: Data(contentsOf:)/write(to:), selector
// sorting, NSString compare/range helpers, NSURLComponents ObjC bridge,
// NSMutableString capacity helpers.
// =====================================================================

extension Data {
    public init(contentsOf url: URL) throws {
        let p = UnsafePointer(dw_strdup(url.path)!)
        guard let d = NSData(contentsOfFile: p) else {
            let ui = NSDictionary()
            ui.setString(NSString(utf8String: "NSLocalizedDescription"), NSString(utf8String: "The file doesn't exist."))
            throw NSError(domain: "NSCocoaErrorDomain", code: 260, userInfo: ui)
        }
        dw_free_raw(UnsafeMutableRawPointer(mutating: p))
        self.ns = d
    }
    public init(contentsOfFile path: String) throws {
        let p = UnsafePointer(dw_strdup(path)!)
        guard let d = NSData(contentsOfFile: p) else {
            let ui = NSDictionary()
            ui.setString(NSString(utf8String: "NSLocalizedDescription"), NSString(utf8String: "The file doesn't exist."))
            throw NSError(domain: "NSCocoaErrorDomain", code: 260, userInfo: ui)
        }
        dw_free_raw(UnsafeMutableRawPointer(mutating: p))
        self.ns = d
    }
    public func write(to url: URL) throws {
        let p = UnsafePointer(dw_strdup(url.path)!)
        let ok = ns.writeToFile(p)
        dw_free_raw(UnsafeMutableRawPointer(mutating: p))
        if ok == 0 {
            let ui = NSDictionary()
            ui.setString(NSString(utf8String: "NSLocalizedDescription"), NSString(utf8String: "The file couldn't be saved."))
            throw NSError(domain: "NSCocoaErrorDomain", code: 513, userInfo: ui)
        }
    }
    public func write(toFile path: String) throws {
        try write(to: URL(fileURLWithPath: path))
    }
}

extension NSArray {
    @objc public func containsObject(_ o: NSObject) -> Int32 {
        let raw = UnsafeRawPointer(Unmanaged.passUnretained(o).toOpaque())
        for i in 0..<count() {
            guard let x = objectAt(i) else { continue }
            if x === o { return 1 }
            if dw_objc_isKindOf(UnsafeRawPointer(Unmanaged.passUnretained(x).toOpaque()), "NSString") && dw_objc_isKindOf(raw, "NSString") {
                if (x as! NSString).isEqual(raw) != 0 { return 1 }
            }
        }
        return 0
    }
}

private var _dwEnumMutations: UInt = 0
extension NSArray {
    @objc(countByEnumeratingWithState:objects:count:)
    public func countByEnumeratingWithState(_ state: UnsafeMutablePointer<UInt>, objects buffer: UnsafeMutablePointer<UnsafeMutableRawPointer?>, count len: Int) -> Int {
        let n = count()
        var off = Int(state.pointee)
        if off >= n { return 0 }
        var k = 0
        while off < n && k < len {
            if let o = objectAt(off) {
                buffer[k] = Unmanaged.passUnretained(o).toOpaque()
            } else {
                buffer[k] = nil
            }
            k += 1; off += 1
        }
        state.pointee = UInt(off)
        let raw = UnsafeMutableRawPointer(state).assumingMemoryBound(to: UInt.self)
        raw[1] = UInt(bitPattern: UnsafeMutableRawPointer(buffer))
        raw[2] = UInt(bitPattern: UnsafeMutableRawPointer(&_dwEnumMutations))
        return k
    }
}

extension NSDictionary {
    @objc(countByEnumeratingWithState:objects:count:)
    public func countByEnumeratingWithState(_ state: UnsafeMutablePointer<UInt>, objects buffer: UnsafeMutablePointer<UnsafeMutableRawPointer?>, count len: Int) -> Int {
        let keys = allKeysArray()
        return keys.countByEnumeratingWithState(state, objects: buffer, count: len)
    }
}

extension NSArray {
    @objc(firstObject) public func firstObjectC() -> NSObject? { return objectAt(0) }
    @objc(lastObject) public func lastObjectC() -> NSObject? { let n = count(); return n > 0 ? objectAt(n - 1) : nil }
    @objc public func objectAtIndexC(_ i: Int) -> NSObject? { return objectAt(i) }
}

extension NSArray {
    @objc public func sortedArrayUsingSelector(_ selector: UnsafePointer<CChar>?) -> NSArray {
        guard let selector else { return self }
        let items = allObjectsSwift()
        var out: [NSObject] = []
        let selStr = String(cString: selector)
        for item in items {
            var pos = out.count
            for i in 0..<out.count {
                let a = UnsafeRawPointer(Unmanaged.passUnretained(item).toOpaque())
                let b = UnsafeRawPointer(Unmanaged.passUnretained(out[i]).toOpaque())
                let r = dw_objc_msg1(a, selector, b)
                let cmp = Int(bitPattern: r)
                var signed = Int32(truncatingIfNeeded: cmp)
                if selStr == "compare:" && cmp > 0x7fffffff && cmp <= 0xffffffff {
                    signed = -1
                }
                if signed < 0 { pos = i; break }
            }
            out.insert(item, at: pos)
        }
        let arr = NSArray()
        for o in out { arr.addObject(o) }
        return arr
    }
}

extension NSMutableArray {
    @objc public func sortUsingDescriptors(_ descriptors: NSArray) {
        let sorted = sortedArrayUsingDescriptors(descriptors)
        setArray(sorted)
    }
    @objc public func sortUsingSelector(_ selector: UnsafePointer<CChar>?) {
        setArray(sortedArrayUsingSelector(selector))
    }
}

extension NSString {
    @objc public func lengthOfBytesUsingEncoding(_ encoding: Int) -> Int {
        return _dwStringBytes(self).count
    }
    @objc public func compare(_ other: NSString) -> Int32 {
        let a = String(cString: utf8String!), b = String(cString: other.utf8String!)
        if a < b { return -1 }
        if a > b { return 1 }
        return 0
    }
    @objc(compare:options:) public func compare(_ other: NSString, options: Int) -> Int32 {
        var a = String(cString: utf8String!), b = String(cString: other.utf8String!)
        if options & 1 != 0 { a = a.lowercased(); b = b.lowercased() }
        if a < b { return -1 }
        if a > b { return 1 }
        return 0
    }
    @objc public func localizedCompare(_ other: NSString) -> Int32 { return compare(other) }
    @objc public func localizedCaseInsensitiveCompare(_ other: NSString) -> Int32 { return compare(other, options: 1) }
    public func rangeOfStringOptions(_ needle: NSString, options: Int) -> NSRange {
        var hay = Array(String(cString: utf8String!)), nd = Array(String(cString: needle.utf8String!))
        if options & 1 != 0 {
            hay = hay.map { c in c.asciiValue.map { $0 >= 65 && $0 <= 90 ? Character(UnicodeScalar($0 + 32)) : c } ?? c }
            nd = nd.map { c in c.asciiValue.map { $0 >= 65 && $0 <= 90 ? Character(UnicodeScalar($0 + 32)) : c } ?? c }
        }
        if nd.isEmpty { return NSRange(location: 0, length: 0) }
        if nd.count <= hay.count {
            for i in 0...(hay.count - nd.count) {
                var ok = true
                for j in 0..<nd.count where hay[i + j] != nd[j] { ok = false; break }
                if ok { return NSRange(location: i, length: nd.count) }
            }
        }
        return NSRange(location: NSNotFound, length: 0)
    }
    @objc public func containsString(_ s: NSString) -> Int32 {
        return rangeOfString(s).location != NSNotFound ? 1 : 0
    }
    @objc public func localizedCaseInsensitiveContainsString(_ s: NSString) -> Int32 {
        return rangeOfStringOptions(s, options: 1).location != NSNotFound ? 1 : 0
    }
}

extension NSMutableString {
    @objc public func setString(_ s: NSString) {
        if let c = cf { CFRelease(c) }
        cf = CFStringCreateWithCString(nil, s.utf8String, 0x08000100)
    }
    @objc public func insertString(_ s: NSString, at index: Int) {
        let cur = String(cString: utf8String!)
        let ins = String(cString: s.utf8String!)
        let chars = Array(cur)
        let pos = max(0, min(index, chars.count))
        let out = String(chars[0..<pos]) + ins + String(chars[pos...])
        if let c = cf { CFRelease(c) }
        cf = CFStringCreateWithCString(nil, out, 0x08000100)
    }
    public func deleteCharactersInRangeObjC(_ range: NSRange) {
        let chars = Array(String(cString: utf8String!))
        let lo = max(0, min(range.location, chars.count))
        let hi = max(lo, min(lo + range.length, chars.count))
        let out = String(chars[0..<lo]) + String(chars[hi...])
        if let c = cf { CFRelease(c) }
        cf = CFStringCreateWithCString(nil, out, 0x08000100)
    }
    public func replaceCharactersInRangeObjC(_ range: NSRange, with string: NSString) {
        let chars = Array(String(cString: utf8String!))
        let lo = max(0, min(range.location, chars.count))
        let hi = max(lo, min(lo + range.length, chars.count))
        let out = String(chars[0..<lo]) + String(cString: string.utf8String!) + String(chars[hi...])
        if let c = cf { CFRelease(c) }
        cf = CFStringCreateWithCString(nil, out, 0x08000100)
    }
}

// ---- NSURLComponents / NSURLQueryItem ObjC bridge ----

@objc(NSURLQueryItem)
public class NSURLQueryItemObjC: NSObject {
    var qName: String = ""
    var qValue: String? = nil
    @objc public override init() { super.init() }
    @objc(initWithName:value:) public init(name: NSString, value: NSString?) {
        self.qName = name.utf8String.map { String(cString: $0) } ?? ""
        self.qValue = value?.utf8String.map { String(cString: $0) }
        super.init()
    }
    @objc public func name() -> NSString { return NSString(utf8String: qName) }
    @objc public func value() -> NSString? {
        if let v = qValue { return NSString(utf8String: v) }
        return nil
    }
}

@objc(NSURLComponents)
public class NSURLComponentsObjC: NSObject {
    var comp: URLComponents = URLComponents()
    @objc public override init() { super.init() }
    @objc(initWithString:) public init?(string: NSString?) {
        guard let s = string?.utf8String.map({ String(cString: $0) }), let c = URLComponents(string: s) else { return nil }
        self.comp = c
        super.init()
    }
    @objc public class func componentsWithString(_ s: NSString?) -> NSURLComponentsObjC? {
        return NSURLComponentsObjC(string: s)
    }
    public class func components(with url: URL, resolvingAgainstBaseURL resolve: Bool) -> NSURLComponentsObjC? {
        guard let c = URLComponents(url: url) else { return nil }
        let o = NSURLComponentsObjC()
        o.comp = c
        return o
    }
    @objc public func scheme() -> NSString? { return comp.scheme.map { NSString(utf8String: $0) } }
    @objc public func setScheme(_ s: NSString?) { comp.scheme = s?.utf8String.map { String(cString: $0) } }
    @objc public func host() -> NSString? { return comp.host.map { NSString(utf8String: $0) } }
    @objc public func setHost(_ s: NSString?) { comp.host = s?.utf8String.map { String(cString: $0) } }
    @objc public func port() -> NSNumber? { return comp.port.map { NSNumber(int64: Int64($0)) } }
    @objc public func setPort(_ n: NSNumber?) { comp.port = n.map { Int($0.intValue) } }
    @objc public func path() -> NSString { return NSString(utf8String: comp.path) }
    @objc public func setPath(_ s: NSString?) { comp.path = s?.utf8String.map { String(cString: $0) } ?? "" }
    @objc public func query() -> NSString? { return comp.query.map { NSString(utf8String: $0) } }
    @objc public func setQuery(_ s: NSString?) { comp.query = s?.utf8String.map { String(cString: $0) } }
    @objc public func fragment() -> NSString? { return comp.fragment.map { NSString(utf8String: $0) } }
    @objc public func setFragment(_ s: NSString?) { comp.fragment = s?.utf8String.map { String(cString: $0) } }
    @objc public func string() -> NSString? { return comp.string.map { NSString(utf8String: $0) } }
    @objc public func URL() -> NSURL? {
        guard let u = comp.url else { return nil }
        return u.ns
    }
    @objc public func queryItems() -> NSArray? {
        guard let items = comp.queryItems else { return nil }
        let arr = NSArray()
        for it in items {
            let o = NSURLQueryItemObjC()
            o.qName = it.name
            o.qValue = it.value
            arr.addObject(o)
        }
        return arr
    }
    @objc public func setQueryItems(_ items: NSArray?) {
        guard let items else { comp.queryItems = nil; return }
        var out: [URLQueryItem] = []
        for i in 0..<items.count() {
            if let o = items.objectAt(i) as? NSURLQueryItemObjC {
                out.append(URLQueryItem(name: o.qName, value: o.qValue))
            }
        }
        comp.queryItems = out
    }
}

// =====================================================================
// Percent-encoding, NSMutableSet operations, JSON validation
// =====================================================================

private func _dwPercentEncode(_ s: String, allowed: (UInt8) -> Bool) -> String {
    let hex = Array("0123456789ABCDEF".utf8)
    var out: [UInt8] = []
    for b in Array(s.utf8) {
        if allowed(b) { out.append(b) }
        else {
            out.append(37)
            out.append(hex[Int(b >> 4)])
            out.append(hex[Int(b & 0x0f)])
        }
    }
    return String(decoding: out, as: UTF8.self)
}

private func _dwPercentDecode(_ s: String) -> String? {
    let b = Array(s.utf8)
    var out: [UInt8] = []
    var i = 0
    func hv(_ c: UInt8) -> UInt8? {
        if c >= 48 && c <= 57 { return c - 48 }
        if c >= 65 && c <= 70 { return c - 55 }
        if c >= 97 && c <= 102 { return c - 87 }
        return nil
    }
    while i < b.count {
        if b[i] == 37 {
            guard i + 2 < b.count, let h = hv(b[i + 1]), let l = hv(b[i + 2]) else { return nil }
            out.append((h << 4) | l)
            i += 3
        } else { out.append(b[i]); i += 1 }
    }
    return String(decoding: out, as: UTF8.self)
}

extension NSString {
    @objc public func stringByAddingPercentEncodingWithAllowedCharacters(_ set: NSCharacterSet) -> NSString? {
        let s = String(cString: utf8String!)
        return NSString(utf8String: _dwPercentEncode(s) { set.contains($0) != 0 })
    }
    @objc public func stringByRemovingPercentEncoding() -> NSString? {
        guard let d = _dwPercentDecode(String(cString: utf8String!)) else { return nil }
        return NSString(utf8String: d)
    }
    @objc public func stringByAddingPercentEscapesUsingEncoding(_ enc: Int) -> NSString? {
        let s = String(cString: utf8String!)
        return NSString(utf8String: _dwPercentEncode(s) { b in
            (b >= 65 && b <= 90) || (b >= 97 && b <= 122) || (b >= 48 && b <= 57) || b == 45 || b == 46 || b == 95 || b == 126 || b == 47 || b == 58 || b == 63 || b == 38 || b == 61
        })
    }
}

extension String {
    public func addingPercentEncoding(withAllowedCharacters set: NSCharacterSet) -> String? {
        return _dwPercentEncode(self) { set.contains($0) != 0 }
    }
    public func removingPercentEncoding() -> String? {
        return _dwPercentDecode(self)
    }
    public var isPercentEncoded: Bool { return false }
}


extension NSMutableSet {
    @objc public func removeAllObjects() { items.removeAll() }
    @objc public func addObjectsFromArray(_ a: NSArray) {
        for i in 0..<a.count() { if let o = a.objectAt(i) { add(o) } }
    }
    @objc public func setSet(_ other: NSSet) {
        items = other.items
    }
    @objc public func unionSet(_ other: NSSet) {
        for o in other.items { add(o) }
    }
    @objc public func minusSet(_ other: NSSet) {
        let keys = other.items.map { NSSet.keyOf($0) }
        items.removeAll { keys.contains(NSSet.keyOf($0)) }
    }
    @objc public func intersectSet(_ other: NSSet) {
        let keys = other.items.map { NSSet.keyOf($0) }
        items.removeAll { !keys.contains(NSSet.keyOf($0)) }
    }
}

extension NSSet {
    public var allObjects: [Any] {
        let a = allObjectsArray()
        var out: [Any] = []
        for i in 0..<a.count() { if let o = a.objectAt(i) { out.append(o) } }
        return out
    }
    @objc public func allObjectsArray() -> NSArray {
        let a = NSArray()
        for o in items { a.addObject(o) }
        return a
    }
    @objc public func anyObject() -> Any? { return items.first }
    @objc public func isEqualToSet(_ other: NSSet) -> Int32 {
        if items.count != other.items.count { return 0 }
        for o in items { if contains(o) == 0 { return 0 } }
        return 1
    }
    @objc public func isSubsetOfSet(_ other: NSSet) -> Int32 {
        for o in items { if other.contains(o) == 0 { return 0 } }
        return 1
    }
}


// =====================================================================
// printf-style formatting, NSUUID(string:), NSIndexPath extras, NSLocale
// localized strings, NSBundle localizedString, NSLog for Swift callers.
// =====================================================================

private func _dwCStringFromObject(_ o: Any) -> String {
    if let s = o as? String { return s }
    if let n = o as? NSNumber {
        if n.isFloat() != 0 { return String(n.doubleValue) }
        return String(n.intValue)
    }
    if let s = o as? NSString { return s.utf8String.map { String(cString: $0) } ?? "" }
    return "\(o)"
}

private func _dwParseWidth(_ spec: String) -> Int? {
    var beforeDot = spec
    if let d = spec.firstIndex(of: ".") { beforeDot = String(spec[..<d]) }
    var digits = ""
    for c in beforeDot where c.isNumber { digits.append(c) }
    return digits.isEmpty ? nil : Int(digits)
}

private func _dwFormatInt(_ v: Int64, _ spec: String) -> String {
    let neg = v < 0
    var mag: UInt64 = neg ? UInt64(bitPattern: -v) : UInt64(v)
    var digits = ""
    repeat { digits = String(mag % 10) + digits; mag /= 10 } while mag > 0
    if let dot = spec.firstIndex(of: ".") {
        var p = ""
        for c in spec[spec.index(after: dot)...] where c.isNumber { p.append(c) }
        if let prec = Int(p) { while digits.count < prec { digits = "0" + digits } }
    }
    var prefix = neg ? "-" : ""
    if spec.contains("+") && !neg { prefix = "+" }
    let body = prefix + digits
    if let w = _dwParseWidth(spec), w > body.count {
        let pad = w - body.count
        if spec.contains("0") { return prefix + String(repeating: "0", count: pad) + digits }
        return String(repeating: " ", count: pad) + body
    }
    return body
}

private func _dwFormatDoubleScale(_ n: Int) -> Double {
    var r = 1.0
    if n > 0 { for _ in 0..<n { r *= 10 } }
    return r
}

private func _dwFormatOne(_ spec: String, _ arg: Any) -> String {
    let conv = spec.last ?? "@"
    switch conv {
    case "@": return _dwCStringFromObject(arg)
    case "d", "i", "u", "D", "U":
        if let n = arg as? NSNumber { return _dwFormatInt(Int64(n.intValue), spec) }
        if let i = arg as? Int { return _dwFormatInt(Int64(i), spec) }
        if let i = arg as? Int32 { return _dwFormatInt(Int64(i), spec) }
        if let i = arg as? Int64 { return _dwFormatInt(i, spec) }
        if let i = arg as? UInt64 { return _dwFormatInt(Int64(bitPattern: i), spec) }
        return _dwFormatInt(Int64(_dwParseDouble(_dwCStringFromObject(arg)) ?? 0), spec)
    case "f", "F", "e", "E", "g", "G":
        let d: Double
        if let n = arg as? NSNumber { d = n.doubleValue }
        else if let x = arg as? Double { d = x }
        else if let x = arg as? Float { d = Double(x) }
        else if let x = arg as? Int { d = Double(x) }
        else { d = _dwParseDouble(_dwCStringFromObject(arg)) ?? 0 }
        var prec = 6
        if let dot = spec.firstIndex(of: ".") {
            var p = ""
            for c in spec[spec.index(after: dot)...] where c.isNumber { p.append(c) }
            if let v = Int(p) { prec = v }
        }
        let neg = d < 0
        let a = abs(d)
        let scale = _dwFormatDoubleScale(prec)
        let rounded = (a * scale).rounded()
        let whole = Int64(rounded / scale)
        let frac = Int64(rounded - Double(whole) * scale)
        var fracStr = String(frac)
        while fracStr.count < prec { fracStr = "0" + fracStr }
        let out = prec > 0 ? "\(whole).\(fracStr)" : "\(whole)"
        let body = (neg ? "-" : "") + out
        if let w = _dwParseWidth(spec), w > body.count {
            let pad = w - body.count
            if spec.contains("0") { return (neg ? "-" : "") + String(repeating: "0", count: pad) + out }
            return String(repeating: " ", count: pad) + body
        }
        return body
    case "s":
        return _dwCStringFromObject(arg)
    case "c":
        if let n = arg as? NSNumber { return String(UnicodeScalar(UInt8(n.intValue & 0xff))) }
        if let i = arg as? Int { return String(UnicodeScalar(UInt8(i & 0xff))) }
        return _dwCStringFromObject(arg)
    case "x", "X":
        var v: Int64 = 0
        if let n = arg as? NSNumber { v = Int64(n.intValue) }
        else if let i = arg as? Int { v = Int64(i) }
        else if let i = arg as? Int64 { v = i }
        else { v = Int64(_dwCStringFromObject(arg)) ?? 0 }
        var out = String(UInt64(bitPattern: v), radix: 16, uppercase: conv == "X")
        if let w = _dwParseWidth(spec), w > out.count {
            let pad = w - out.count
            if spec.contains("0") { out = String(repeating: "0", count: pad) + out }
            else { out = String(repeating: " ", count: pad) + out }
        }
        return out
    default:
        return spec
    }
}

func _dwFormatString(_ fmt: String, _ args: [Any]) -> String {
    var out = ""
    let chars = Array(fmt)
    var i = 0
    var ai = 0
    while i < chars.count {
        if chars[i] != "%" { out.append(chars[i]); i += 1; continue }
        i += 1
        if i < chars.count && chars[i] == "%" { out.append("%"); i += 1; continue }
        var spec = ""
        while i < chars.count && "-+ 0#".contains(chars[i]) { spec.append(chars[i]); i += 1 }
        while i < chars.count && chars[i].isNumber { spec.append(chars[i]); i += 1 }
        if i < chars.count && chars[i] == "." {
            spec.append("."); i += 1
            while i < chars.count && chars[i].isNumber { spec.append(chars[i]); i += 1 }
        }
        while i < chars.count && "hlqztjL".contains(chars[i]) { i += 1 }
        if i < chars.count {
            let conv = chars[i]; i += 1
            let arg: Any = ai < args.count ? args[ai] : ""
            ai += 1
            out += _dwFormatOne(spec + String(conv), arg)
        }
    }
    return out
}

extension NSString {
    public convenience init(format: String, _ args: Any...) {
        self.init(utf8String: _dwFormatString(format, args))
    }
    public func stringByAppendingFormat(_ fmt: String, _ args: Any...) -> NSString {
        let s = utf8String.map { String(cString: $0) } ?? ""
        return NSString(utf8String: s + _dwFormatString(fmt, args))
    }
}

extension String {
    public init(format: String, _ args: Any...) {
        self = _dwFormatString(format, args)
    }
    public func write(toFile path: String, atomically: Bool = true, encoding: Encoding = .utf8) throws {
        let ok = path.withCString { p in NSString(utf8String: self).writeToFile(p) }
        if ok == 0 {
            let ui = NSDictionary()
            ui.setString(NSString(utf8String: "NSLocalizedDescription"), NSString(utf8String: "The file couldn't be saved."))
            throw NSError(domain: "NSCocoaErrorDomain", code: 513, userInfo: ui)
        }
    }
    public init(contentsOfFile path: String, encoding: Encoding = .utf8) throws {
        guard let s = path.withCString({ p in NSString(contentsOfFile: p) }),
              let sp = s.utf8String else {
            let ui = NSDictionary()
            ui.setString(NSString(utf8String: "NSLocalizedDescription"), NSString(utf8String: "The file doesn't exist."))
            throw NSError(domain: "NSCocoaErrorDomain", code: 260, userInfo: ui)
        }
        self = String(cString: sp)
    }
    public init(contentsOf url: URL, encoding: Encoding = .utf8) throws {
        try self.init(contentsOfFile: url.path, encoding: encoding)
    }
}

/// `String` <-> `NSString` bridging (Apple Foundation overlay ABI).
/// Apple-ABI `Decimal` (Clang-imported `NSDecimal` struct) string initializer.
extension Decimal: CustomStringConvertible {
    public var description: String {
        if self._length == 0 { return self._isNegative != 0 ? "NaN" : "0" }
        var limbs = [UInt16](repeating: 0, count: 8)
        withUnsafeBytes(of: self._mantissa) { raw in
            for i in 0..<8 { limbs[i] = raw.load(fromByteOffset: i * 2, as: UInt16.self) }
        }
        // Convert base-65536 limbs to a decimal digit string.
        var digits: [UInt8] = []
        var work = limbs
        while work.contains(where: { $0 != 0 }) {
            var rem: UInt32 = 0
            for i in stride(from: 7, through: 0, by: -1) {
                let cur = (rem << 16) | UInt32(work[i])
                work[i] = UInt16(cur / 10)
                rem = cur % 10
            }
            digits.append(UInt8(rem) + 48)
        }
        if digits.isEmpty { digits = [48] }
        digits.reverse()
        var out = String(decoding: digits, as: UTF8.self)
        let exp = Int(self._exponent)
        if exp < 0 {
            let frac = -exp
            if frac >= out.count {
                out = "0." + String(repeating: "0", count: frac - out.count) + out
            } else {
                out.insert(".", at: out.index(out.startIndex, offsetBy: out.count - frac))
            }
        } else if exp > 0 {
            out += String(repeating: "0", count: exp)
        }
        return self._isNegative != 0 ? "-" + out : out
    }
    public init?(string: __shared String, locale: __shared Locale? = nil) {
        // Parse a plain decimal string (sign, digits, optional fraction and
        // decimal exponent) directly into the NSDecimal bit fields.
        let bytes = Array(string.utf8)
        if bytes.isEmpty { return nil }
        var i = 0
        var neg = false
        if bytes[i] == 45 || bytes[i] == 43 { neg = bytes[i] == 45; i += 1 }
        var digits: [UInt8] = []
        var fracDigits = 0
        var seenDot = false
        var seenDigit = false
        while i < bytes.count {
            let c = bytes[i]
            if c == 46 && !seenDot { seenDot = true; i += 1; continue }
            if c >= 48 && c <= 57 {
                digits.append(c - 48)
                if seenDot { fracDigits += 1 }
                seenDigit = true
                i += 1
                continue
            }
            break
        }
        if !seenDigit { return nil }
        var explicitExp = 0
        if i < bytes.count && (bytes[i] == 101 || bytes[i] == 69) {
            i += 1
            var eneg = false
            if i < bytes.count && (bytes[i] == 45 || bytes[i] == 43) { eneg = bytes[i] == 45; i += 1 }
            var ev = 0
            var any = false
            while i < bytes.count && bytes[i] >= 48 && bytes[i] <= 57 {
                ev = ev * 10 + Int(bytes[i] - 48); any = true; i += 1
            }
            if !any { return nil }
            explicitExp = eneg ? -ev : ev
        }
        if i != bytes.count { return nil }
        // Strip leading zeros.
        var start = 0
        while start < digits.count - 1 && digits[start] == 0 { start += 1 }
        let sig = Array(digits[start...])
        // 128-bit integer as 8 base-65536 limbs.
        var limbs = [UInt16](repeating: 0, count: 8)
        var overflow = false
        for d in sig {
            var carry = UInt32(d)
            for j in 0..<8 {
                let cur = UInt32(limbs[j]) * 10 + carry
                limbs[j] = UInt16(cur & 0xffff)
                carry = cur >> 16
            }
            if carry != 0 { overflow = true }
        }
        if overflow { return nil }
        var length = 8
        while length > 0 && limbs[length - 1] == 0 { length -= 1 }
        var exp = explicitExp - fracDigits
        if exp < -128 { exp = -128 }
        if exp > 127 { exp = 127 }
        self.init()
        self._exponent = Int32(exp)
        self._length = UInt32(min(length, 8))
        self._isNegative = neg ? 1 : 0
        self._isCompact = 1
        self._reserved = 0
        withUnsafeMutableBytes(of: &self._mantissa) { raw in
            for j in 0..<8 { raw.storeBytes(of: limbs[j], toByteOffset: j * 2, as: UInt16.self) }
        }
    }
}

extension String: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSString
    @_semantics("convertToObjectiveC") public func _bridgeToObjectiveC() -> NSString {
        return NSString(utf8String: self)
    }
    public static func _forceBridgeFromObjectiveC(_ x: NSString, result: inout String?) {
        result = String(cString: x.utf8String!)
    }
    public static func _conditionallyBridgeFromObjectiveC(_ x: NSString, result: inout String?) -> Bool {
        result = String(cString: x.utf8String!)
        return true
    }
    @_effects(readonly) public static func _unconditionallyBridgeFromObjectiveC(_ source: NSString?) -> String {
        guard let source else { return "" }
        // Defensive: callers sometimes pass a raw C string (e.g. a selector
        // name produced by NSStringFromSelector / sel_getName) where the ABI
        // expects an NSString.  Detect a non-object pointer and treat it as
        // a UTF-8 C string instead of sending -utf8String to it.
        let raw = UnsafeRawPointer(Unmanaged.passUnretained(source).toOpaque())
        let first = raw.loadUnaligned(as: UInt64.self)
        if first < 0x100000000 || first > 0x7fff_ffff_ffff {
            return String(cString: raw.assumingMemoryBound(to: CChar.self))
        }
        guard let p = source.utf8String else { return "" }
        return String(cString: p)
    }
}
extension Array: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSArray
    @_semantics("convertToObjectiveC") public func _bridgeToObjectiveC() -> NSArray {
        let a = NSArray()
        for e in self {
            if let s = e as? String { a.addString(NSString(utf8String: s)) }
            else if let n = e as? NSObject { a.addObject(n) }
        }
        return a
    }
    public static func _forceBridgeFromObjectiveC(_ a: NSArray, result: inout Array<Element>?) {
        result = Array<Element>()
    }
    public static func _conditionallyBridgeFromObjectiveC(_ a: NSArray, result: inout Array<Element>?) -> Bool {
        result = Array<Element>()
        return true
    }
    @_effects(readonly) public static func _unconditionallyBridgeFromObjectiveC(_ a: NSArray?) -> Array<Element> {
        return Array<Element>()
    }
}
extension Dictionary: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSDictionary
    @_semantics("convertToObjectiveC") public func _bridgeToObjectiveC() -> NSDictionary {
        let d = NSMutableDictionary()
        for (k, v) in self {
            if let ks = k as? String {
                if let vs = v as? String {
                    d.setString(NSString(utf8String: ks), NSString(utf8String: vs))
                }
            }
        }
        return d
    }
    public static func _forceBridgeFromObjectiveC(_ d: NSDictionary, result: inout Dictionary<Key, Value>?) {
        result = Dictionary<Key, Value>()
    }
    public static func _conditionallyBridgeFromObjectiveC(_ x: NSDictionary, result: inout Dictionary<Key, Value>?) -> Bool {
        result = Dictionary<Key, Value>()
        return true
    }
    @_effects(readonly) public static func _unconditionallyBridgeFromObjectiveC(_ d: NSDictionary?) -> Dictionary<Key, Value> {
        return Dictionary<Key, Value>()
    }
}

@_silgen_name("write")
func _dwWrite(_ fd: Int32, _ buf: UnsafeRawPointer?, _ n: Int) -> Int

/// Swift-callable NSLog (writes the formatted message to stderr).
public func NSLog(_ format: String, _ args: Any...) {
    let msg = _dwFormatString(format, args) + "\n"
    msg.withCString { p in
        _ = _dwWrite(2, p, dw_strlen_c(p))
    }
}

extension NSUUID {
    @objc(initWithUUIDString:) public convenience init?(uuidString s: NSString?) {
        guard let sp = s?.utf8String else { return nil }
        let raw = Array(String(cString: sp).utf8).filter { $0 != 45 }
        if raw.count != 32 { return nil }
        var out: [UInt8] = []
        var i = 0
        func hv(_ c: UInt8) -> UInt8? {
            if c >= 48 && c <= 57 { return c - 48 }
            if c >= 65 && c <= 70 { return c - 55 }
            if c >= 97 && c <= 102 { return c - 87 }
            return nil
        }
        while i < 32 {
            guard let h = hv(raw[i]), let l = hv(raw[i + 1]) else { return nil }
            out.append((h << 4) | l)
            i += 2
        }
        self.init(uuidBytes: out)
    }
}

extension NSIndexPath {
    @objc public func indexPathByAddingIndex(_ i: Int) -> NSIndexPath {
        return appendingIndex(i)
    }
    @objc public func indexPathByRemovingLastIndex() -> NSIndexPath {
        let p = NSIndexPath()
        p.indexes = indexes.count > 0 ? Array(indexes.dropLast()) : []
        return p
    }
    @objc public func isEqualToIndexPath(_ other: NSIndexPath) -> Int32 {
        return indexes == other.indexes ? 1 : 0
    }
}

extension NSLocale {
    @objc public func localizedString(forKey key: NSString, value: NSString?, table: NSString?) -> NSString {
        _ = table
        if let v = value { return v }
        return key
    }
    @objc public func displayName(forKey key: NSString, value: NSString) -> NSString? {
        _ = key
        return value
    }
}

extension NSBundle {
    @objc public func localizedString(forKey key: NSString, value: NSString?, table: NSString?) -> NSString {
        let k = String(cString: key.utf8String!)
        let tbl = table?.utf8String.map { String(cString: $0) } ?? "Localizable"
        let v = value?.utf8String.map { String(cString: $0) }
        let out = localizedStringFromTable(k, table: tbl, value: v, language: nil)
        return NSString(utf8String: out)
    }
    public var bundleURL: URL { return URL(fileURLWithPath: _rootPath) }
    public var resourceURL: URL? { return URL(fileURLWithPath: _resourcesPath) }
    @objc(bundleURL) public func bundleURLValue2() -> NSURL { return NSURL(filePath: _rootPath) }
    @objc(resourceURL) public func resourceURLValue2() -> NSURL? { return NSURL(filePath: _resourcesPath) }
    @objc public func load() -> Int32 { return 1 }
    @objc public var isLoaded: Bool { return false }
    @objc public var executablePath: String? {
        if let pl = _loadInfoPlist(), let e = pl.objectForKey(NSString(utf8String: "CFBundleExecutable")) as? NSString {
            let p = _contentsPath + "/MacOS/" + String(cString: e.utf8String!)
            if p.withCString({ dw_fs_exists($0) }) != 0 { return p }
        }
        return dw_argv(0).map { String(cString: $0) }
    }
    @objc public func executablePathCString() -> UnsafePointer<CChar>? {
        if let pl = _loadInfoPlist(), let e = pl.objectForKey(NSString(utf8String: "CFBundleExecutable")) as? NSString {
            let p = _contentsPath + "/MacOS/" + String(cString: e.utf8String!)
            if p.withCString({ dw_fs_exists($0) }) != 0 { return UnsafePointer(dw_strdup(p)!) }
        }
        return dw_argv(0)
    }
}

// =====================================================================
// PropertyListEncoder / PropertyListDecoder (Codable over property lists)
// =====================================================================

public final class PropertyListEncoder {
    public var outputFormat: PropertyListDecoder.PropertyListFormat = .xml
    public var userInfo: [CodingUserInfoKey: Any] = [:]

    public init() {}

    public func encode<T: Encodable>(_ value: T) throws -> Data {
        let enc = _Encoder()
        try value.encode(to: enc)
        let tree = enc.box.value
        let cf = jsonValueToCF(tree)
        defer { CFRelease(cf) }
        let fmt: UInt64 = outputFormat == .binary ? 200 : 0
        guard let out = CFPropertyListCreateData(nil, cf, fmt, 0, nil) else {
            throw EncodingError.invalidValue(tree, EncodingError.Context(codingPath: [], debugDescription: "property list serialize failed"))
        }
        let n = CFDataGetLength(out)
        let d = NSData(bytes: CFDataGetBytePtr(out), count: n)
        CFRelease(out)
        return Data(d)
    }
}

public final class PropertyListDecoder {
    public var userInfo: [CodingUserInfoKey: Any] = [:]

    public init() {}

    public func decode<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
        guard data.count > 0 else { throw decErr("empty data") }
        guard let root = CFPropertyListCreateWithData(nil, data.ns.cfValue(), 0, nil, nil) else {
            throw decErr("invalid property list")
        }
        let tree = cfToJSONValue(root)
        CFRelease(root)
        let dec = _Decoder(tree)
        return try T(from: dec)
    }
}

// =====================================================================
// NSExpression / NSComparisonPredicate / NSBlockPredicate
// =====================================================================

public enum NSExpressionType: Int {
    case constantValue = 0
    case evaluatedObject = 1
    case variable = 2
    case keyPath = 3
    case function = 4
    case aggregate = 6
    case subquery = 7
    case unionSet = 8
    case intersectSet = 9
    case minusSet = 10
    case block = 11
    case customSelector = 13
}

@objc(NSExpression)
public class NSExpression: NSObject {
    public var expressionType: NSExpressionType = .constantValue
    public var constant: NSObject? = nil
    public var keyPathString: String? = nil
    public var functionName: String? = nil
    public var functionArgs: [NSExpression] = []
    public var variableName: String? = nil

    @objc public override init() { super.init() }

    @objc(expressionForConstantValue:)
    public class func expressionForConstantValue(_ v: NSObject?) -> NSExpression {
        let e = NSExpression()
        e.expressionType = .constantValue
        e.constant = v
        return e
    }

    @objc(expressionForKeyPath:)
    public class func expressionForKeyPath(_ p: NSString?) -> NSExpression {
        let e = NSExpression()
        e.expressionType = .keyPath
        e.keyPathString = p.flatMap { $0.utf8String.map { String(cString: $0) } }
        return e
    }

    @objc(expressionForVariable:)
    public class func expressionForVariable(_ p: NSString?) -> NSExpression {
        let e = NSExpression()
        e.expressionType = .variable
        e.variableName = p.flatMap { $0.utf8String.map { String(cString: $0) } }
        return e
    }

    @objc(expressionForFunction:arguments:)
    public class func expressionForFunction(_ name: NSString?, arguments args: NSArray?) -> NSExpression {
        let e = NSExpression()
        e.expressionType = .function
        e.functionName = name.flatMap { $0.utf8String.map { String(cString: $0) } }
        if let args {
            for i in 0..<args.count() {
                if let o = args.objectAt(i), let ex = o as? NSExpression { e.functionArgs.append(ex) }
            }
        }
        return e
    }

    @objc public func expressionTypeValue() -> Int { return expressionType.rawValue }
    @objc public var constantValue: Any? { return constant }
    @objc public func keyPathToEvaluate() -> NSString? {
        guard let k = keyPathString else { return nil }
        return NSString(utf8String: k)
    }
    @objc public func functionNameString() -> NSString? {
        guard let f = functionName else { return nil }
        return NSString(utf8String: f)
    }
    @objc public var arguments: [NSExpression]? { return functionArgs }

    /// Evaluate this expression against `obj` (used by NSComparisonPredicate).
    public func evaluate(with object: NSObject?, variables: [String: Any] = [:]) -> NSObject? {
        switch expressionType {
        case .constantValue:
            return constant
        case .variable:
            if let n = variableName, let v = variables[n] as? NSObject { return v }
            return nil
        case .keyPath:
            guard let path = keyPathString, let object else { return nil }
            var cur: NSObject? = object
            for comp in path.split(separator: ".").map(String.init) {
                guard let c = cur else { return nil }
                if let d = c as? NSDictionary {
                    cur = d.objectForKey(NSString(utf8String: comp))
                } else {
                    cur = _pFromEvalObject(comp, c)
                }
            }
            return cur
        case .function:
            let name = (functionName ?? "").lowercased()
            func argVal(_ i: Int) -> NSObject? {
                return i < functionArgs.count ? functionArgs[i].evaluate(with: object, variables: variables) : nil
            }
            switch name {
            case "now":
                return NSDate()
            case "count:":
                if let a = argVal(0), let aa = a as? NSArray { return NSNumber(int64: Int64(aa.count())) }
                if let s = argVal(0) as? NSString { return NSNumber(int64: Int64(s.length)) }
                return NSNumber(int64: 0)
            case "abs:":
                if let n = argVal(0) as? NSNumber { return NSNumber(double: Swift.abs(n.doubleValue)) }
                return nil
            case "lowercase:":
                if let s = argVal(0) as? NSString { return s.lowercaseString() }
                return nil
            case "uppercase:":
                if let s = argVal(0) as? NSString { return s.uppercaseString() }
                return nil
            case "add:to:", "sum:":
                let vals = name == "sum:" ? (argVal(0) as? NSArray)?.allObjectsSwift() ?? [] : [argVal(0), argVal(1)].compactMap { $0 }
                var sum = 0.0
                for v in vals { if let n = v as? NSNumber { sum += n.doubleValue } }
                return NSNumber(double: sum)
            case "from:subtract:":
                if let a = argVal(0) as? NSNumber, let b = argVal(1) as? NSNumber {
                    return NSNumber(double: a.doubleValue - b.doubleValue)
                }
                return nil
            case "multiply:by:":
                if let a = argVal(0) as? NSNumber, let b = argVal(1) as? NSNumber {
                    return NSNumber(double: a.doubleValue * b.doubleValue)
                }
                return nil
            case "divide:by:":
                if let a = argVal(0) as? NSNumber, let b = argVal(1) as? NSNumber {
                    return NSNumber(double: a.doubleValue / b.doubleValue)
                }
                return nil
            default:
                return nil
            }
        default:
            return nil
        }
    }
}

/// Convert a single key access into an NSObject via the predicate evaluator's
/// helper (keeps NSComparisonPredicate consistent with _pResolveKey).
private func _pFromEvalObject(_ key: String, _ obj: NSObject) -> NSObject? {
    let val = _pEval(.key([key]), obj, _PredContext())
    switch val {
    case .null: return nil
    case .bool(let b): return NSNumber(int64: b ? 1 : 0)
    case .int(let i): return NSNumber(int64: i)
    case .double(let d): return NSNumber(double: d)
    case .string(let s): return NSString(utf8String: s)
    case .array(let items):
        let a = NSArray()
        for it in items { if let o = _pValToObj(it) { a.addObject(o) } }
        return a
    default: return nil
    }
}

private func _pValToObj(_ v: _PVal) -> NSObject? {
    switch v {
    case .null: return nil
    case .bool(let b): return NSNumber(int64: b ? 1 : 0)
    case .int(let i): return NSNumber(int64: i)
    case .double(let d): return NSNumber(double: d)
    case .string(let s): return NSString(utf8String: s)
    case .array(let a):
        let arr = NSArray()
        for it in a { if let o = _pValToObj(it) { arr.addObject(o) } }
        return arr
    default: return nil
    }
}

public enum NSComparisonPredicateOperator: Int {
    case lessThan = 0
    case lessThanOrEqualTo = 1
    case greaterThan = 2
    case greaterThanOrEqualTo = 3
    case equalTo = 4
    case notEqualTo = 5
    case matches = 6
    case like = 7
    case beginsWith = 8
    case endsWith = 9
    case `in` = 10
    case customSelector = 11
    case contains = 99
    case between = 100
}

@objc(NSComparisonPredicate)
public class NSComparisonPredicate: NSPredicate {
    @objc public override init?(coder: NSCoder) { super.init(coder: coder) }
    public var leftExpression: NSExpression = NSExpression()
    public var rightExpression: NSExpression = NSExpression()
    public var op: Int = 4 // NSComparisonPredicateOperator raw value
    public var options: Int = 0

    public init(left: NSExpression, right: NSExpression, modifier: Int, type: Int, options: Int) {
        self.leftExpression = left
        self.rightExpression = right
        self.op = type
        self.options = options
        super.init()
    }

    @objc(comparisonPredicateModifier)
    public var modifierValue: Int = 0

    public class func predicate(left: NSExpression, right: NSExpression, type: NSComparisonPredicateOperator) -> NSComparisonPredicate {
        return NSComparisonPredicate(left: left, right: right, modifier: 0, type: type.rawValue, options: 0)
    }

    @objc public func leftExpressionValue() -> NSExpression { return leftExpression }
    @objc public func rightExpressionValue() -> NSExpression { return rightExpression }
    @objc public func comparisonPredicateOperatorType() -> Int { return op }

    private func opName() -> String {
        switch op {
        case 0: return "<"
        case 1: return "<="
        case 2: return ">"
        case 3: return ">="
        case 4: return "=="
        case 5: return "!="
        case 6: return "MATCHES"
        case 7: return "LIKE"
        case 8: return "BEGINSWITH"
        case 9: return "ENDSWITH"
        case 10: return "IN"
        case 99: return "CONTAINS"
        case 100: return "BETWEEN"
        default: return "=="
        }
    }

    private func toPVal(_ o: NSObject?) -> _PVal {
        guard let o else { return .null }
        return _pFromObj(o)
    }

    @objc public override func evaluateWithObject(_ obj: NSObject?) -> Int32 {
        let l = toPVal(leftExpression.evaluate(with: obj))
        let r = toPVal(rightExpression.evaluate(with: obj))
        let opts = (options & 1 != 0 ? "c" : "") + (options & 8 != 0 ? "d" : "")
        let res = _pCompare(opName(), opts.contains("c"), l, r)
        return res ? 1 : 0
    }
}

@objc(NSBlockPredicate)
public class NSBlockPredicate: NSPredicate {
    public var block: (@convention(block) (NSObject?) -> Int32)? = nil

    public init(block: @escaping @convention(block) (NSObject?) -> Int32) {
        self.block = block
        super.init()
    }

    @objc(blockPredicateWithBlock:)
    public class func blockPredicateWithBlock(_ b: @escaping @convention(block) (NSObject?) -> Int32) -> NSBlockPredicate {
        return NSBlockPredicate(block: b)
    }

    @objc public override func evaluateWithObject(_ obj: NSObject?) -> Int32 {
        return block?(obj) ?? 0
    }
}

// =====================================================================
// Number FormatStyle (Swift): integer / floating point grouping & decimals
// =====================================================================

public struct IntegerFormatStyle: Equatable {
    public var grouping: Bool = false
    public var groupingSeparator: String? = nil
    public var signDisplay: Bool = false
    public var localeIdentifier: String = "en_US"

    public init() {}

    private func sep() -> String {
        if let g = groupingSeparator { return g }
        let lang = localeIdentifier.split(whereSeparator: { $0 == "_" || $0 == "-" }).first.map(String.init)?.lowercased() ?? "en"
        switch lang {
        case "de", "es": return "."
        case "fr": return " "
        default: return ","
        }
    }

    public func format(_ value: Int64) -> String {
        let neg = value < 0
        var digits = String(neg ? -value : value)
        if grouping {
            let s = sep()
            var out = ""
            var count = 0
            for ch in digits.reversed() {
                if count > 0 && count % 3 == 0 { out.append(contentsOf: s.reversed()) }
                out.append(ch)
                count += 1
            }
            digits = String(out.reversed())
        }
        return (neg ? "-" : (signDisplay ? "+" : "")) + digits
    }

    public func grouping(_ g: Bool) -> IntegerFormatStyle { var c = self; c.grouping = g; return c }
    public func locale(_ l: Locale) -> IntegerFormatStyle { var c = self; c.localeIdentifier = l.identifier; return c }
}

public struct FloatingPointFormatStyle: Equatable {
    public var grouping: Bool = false
    public var groupingSeparator: String? = nil
    public var minFractionDigits: Int = 0
    public var maxFractionDigits: Int = 3
    public var localeIdentifier: String = "en_US"

    public init() {}

    private func seps() -> (String, String) {
        let lang = localeIdentifier.split(whereSeparator: { $0 == "_" || $0 == "-" }).first.map(String.init)?.lowercased() ?? "en"
        let g = groupingSeparator ?? (lang == "de" || lang == "es" ? "." : (lang == "fr" ? " " : ","))
        let d = lang == "de" || lang == "es" || lang == "fr" ? "," : "."
        return (g, d)
    }

    public func format(_ value: Double) -> String {
        if value.isNaN { return "NaN" }
        if value.isInfinite { return value < 0 ? "-Infinity" : "Infinity" }
        let neg = value < 0
        var x = Swift.abs(value)
        var scale = 1.0
        for _ in 0..<maxFractionDigits { scale *= 10 }
        let scaled = (x * scale).rounded()
        let whole = Int64(scaled / scale)
        var frac = Int64(scaled - Double(whole) * scale)
        var fs = String(frac)
        while fs.count < maxFractionDigits { fs = "0" + fs }
        while fs.count > minFractionDigits && fs.hasSuffix("0") { fs.removeLast() }
        var wholeStr = String(whole)
        let (g, d) = seps()
        if grouping {
            var out = ""
            var count = 0
            for ch in wholeStr.reversed() {
                if count > 0 && count % 3 == 0 { out.append(contentsOf: g.reversed()) }
                out.append(ch)
                count += 1
            }
            wholeStr = String(out.reversed())
        }
        let body = fs.isEmpty ? wholeStr : wholeStr + d + fs
        return (neg ? "-" : "") + body
    }

    public func grouping(_ g: Bool) -> FloatingPointFormatStyle { var c = self; c.grouping = g; return c }
    public func locale(_ l: Locale) -> FloatingPointFormatStyle { var c = self; c.localeIdentifier = l.identifier; return c }
    public func precision(_ p: FloatingPointFormatStyle.Configuration.Precision) -> FloatingPointFormatStyle {
        var c = self
        c.minFractionDigits = p.min
        c.maxFractionDigits = p.max
        return c
    }
}

extension FloatingPointFormatStyle {
    public typealias Configuration = NumberFormatStyleConfiguration
}

extension Int64 {
    public func formatted(_ style: IntegerFormatStyle) -> String { return style.format(self) }
    public func formatted() -> String { return IntegerFormatStyle().format(self) }
    public func formatted(_ style: IntegerFormatStyle, locale: Locale) -> String {
        var c = style; c.localeIdentifier = locale.identifier; return c.format(self)
    }
}

extension Int {
    public func formatted(_ style: IntegerFormatStyle) -> String { return style.format(Int64(self)) }
    public func formatted() -> String { return IntegerFormatStyle().format(Int64(self)) }
}

extension Double {
    public func formatted(_ style: FloatingPointFormatStyle) -> String { return style.format(self) }
    public func formatted() -> String { return FloatingPointFormatStyle().format(self) }
}

@objc(FileWrapper)
open class FileWrapper: NSObject {
    public var preferredFilename: String?
    public var filename: String?
    public var isDirectory: Bool = false
    public var isRegularFile: Bool = false
    public var isSymbolicLink: Bool = false
    public var fileWrappers: [String: FileWrapper]? = nil
    public var regularFileContents: Data? = nil
    public var symbolicLinkDestinationURL: URL? = nil
    private var contents: Data = Data()
    public override init() { super.init() }
    public init(regularFileWithContents contents: Data) {
        super.init()
        self.contents = contents
        self.regularFileContents = contents
        self.isRegularFile = true
    }
    public init(directoryWithFileWrappers children: [String: FileWrapper]) {
        super.init()
        self.fileWrappers = children
        self.isDirectory = true
    }
    public init(url: URL, options: Int = 0) throws {
        super.init()
        if let d = try? Data(contentsOf: url) { self.contents = d; self.regularFileContents = d; self.isRegularFile = true }
        self.filename = url.lastPathComponent
    }
    open func read(from url: URL, options: Int = 0) throws { if let d = try? Data(contentsOf: url) { self.contents = d; self.regularFileContents = d } }
    open func write(to url: URL, options: Int = 0, originalContentsURL: URL? = nil) throws { try? contents.write(to: url) }
    open func matchesContents(of url: URL) -> Bool { return false }
    open func addFileWrapper(_ child: FileWrapper) -> String { self.fileWrappers = self.fileWrappers ?? [:]; self.fileWrappers?[child.filename ?? "child"] = child; return child.filename ?? "child" }
    open func addRegularFile(withContents data: Data, preferredFilename: String) -> String { let f = FileWrapper(regularFileWithContents: data); f.preferredFilename = preferredFilename; f.filename = preferredFilename; self.fileWrappers = self.fileWrappers ?? [:]; self.fileWrappers?[preferredFilename] = f; return preferredFilename }
    open func removeFileWrapper(_ child: FileWrapper) { if let n = child.filename { self.fileWrappers?.removeValue(forKey: n) } }
    open func keyForFileWrapper(_ child: FileWrapper) -> String? { return child.filename }
    open func childFileWrappers() -> [String: FileWrapper]? { return fileWrappers }
    open var serializedRepresentation: Data? { return contents }
}

// ---- SortOrder / SortComparator (Foundation ABI) ----
@frozen public enum SortOrder: String, Hashable, Codable, Sendable {
    case forward
    case reverse
}
public protocol SortComparator<Compared>: Hashable, Sendable {
    associatedtype Compared
    func compare(_ lhs: Self.Compared, _ rhs: Self.Compared) -> ComparisonResult
    var order: SortOrder { get set }
}

extension Never: SortComparator {
    public typealias Compared = Never
    public func compare(_ lhs: Never, _ rhs: Never) -> ComparisonResult { return .orderedSame }
    public var order: SortOrder {
        get { return .forward }
        set {}
    }
}

// ---- SortDescriptor / String.StandardComparator (Foundation ABI) ----

extension String {
    public struct StandardComparator: Foundation.SortComparator, Codable, Sendable {
        public typealias Compared = String
        public var order: SortOrder
        var kind: Int
        public static let localizedStandard = StandardComparator(kind: 0)
        public static let localized = StandardComparator(kind: 1)
        public static let lexical = StandardComparator(kind: 2)
        public init(_ base: String.StandardComparator, order: SortOrder = .forward) { self.kind = base.kind; self.order = order }
        init(kind: Int, order: SortOrder = .forward) { self.kind = kind; self.order = order }
        public func compare(_ lhs: String, _ rhs: String) -> ComparisonResult {
            if lhs < rhs { return .orderedAscending }
            if lhs > rhs { return .orderedDescending }
            return .orderedSame
        }
        public static func == (a: StandardComparator, b: StandardComparator) -> Bool { return a.kind == b.kind && a.order == b.order }
        public func hash(into hasher: inout Hasher) { hasher.combine(kind); hasher.combine(order) }
        public var hashValue: Int { return kind }
    }
}

public struct SortDescriptor<Compared>: Foundation.SortComparator, Codable, Sendable {
    public var keyPath: PartialKeyPath<Compared>?
    public var stringComparator: String.StandardComparator?
    public var order: SortOrder
    public init<Value: Comparable>(_ keyPath: KeyPath<Compared, Value>, order: SortOrder = .forward) {
        self.keyPath = keyPath; self.order = order; self.stringComparator = nil
    }
    public init<Value: Comparable>(_ keyPath: KeyPath<Compared, Value?>, order: SortOrder = .forward) {
        self.keyPath = keyPath; self.order = order; self.stringComparator = nil
    }
    public init(_ keyPath: KeyPath<Compared, String>, comparator: String.StandardComparator = .localizedStandard) {
        self.keyPath = keyPath; self.stringComparator = comparator; self.order = comparator.order
    }
    public init(_ keyPath: KeyPath<Compared, String?>, comparator: String.StandardComparator = .localizedStandard) {
        self.keyPath = keyPath; self.stringComparator = comparator; self.order = comparator.order
    }
    public init(_ keyPath: KeyPath<Compared, String>, comparator: String.StandardComparator = .localizedStandard, order: SortOrder) {
        self.keyPath = keyPath; self.stringComparator = comparator; self.order = order
    }
    public init(_ keyPath: KeyPath<Compared, String?>, comparator: String.StandardComparator = .localizedStandard, order: SortOrder) {
        self.keyPath = keyPath; self.stringComparator = comparator; self.order = order
    }
    public init<Value, Comparator: Foundation.SortComparator>(_ keyPath: KeyPath<Compared, Value>, comparator: Comparator) where Value == Comparator.Compared {
        self.keyPath = keyPath; self.stringComparator = nil; self.order = comparator.order
    }
    public init<Value, Comparator: Foundation.SortComparator>(_ keyPath: KeyPath<Compared, Value?>, comparator: Comparator) where Value == Comparator.Compared {
        self.keyPath = keyPath; self.stringComparator = nil; self.order = comparator.order
    }
    public init<Value, Comparator: Foundation.SortComparator>(_ keyPath: KeyPath<Compared, Value>, comparator: Comparator, order: SortOrder) where Value == Comparator.Compared {
        self.keyPath = keyPath; self.stringComparator = nil; self.order = order
    }
    public init<Value, Comparator: Foundation.SortComparator>(_ keyPath: KeyPath<Compared, Value?>, comparator: Comparator, order: SortOrder) where Value == Comparator.Compared {
        self.keyPath = keyPath; self.stringComparator = nil; self.order = order
    }
    public init?(_ descriptor: NSSortDescriptor, comparing comparedType: Compared.Type) { self.keyPath = nil; self.stringComparator = nil; self.order = .forward }
    public func compare(_ lhs: Compared, _ rhs: Compared) -> ComparisonResult { return .orderedSame }
    public static func == (a: SortDescriptor<Compared>, b: SortDescriptor<Compared>) -> Bool { return a.order == b.order }
    public func hash(into hasher: inout Hasher) { hasher.combine(order) }
    public var hashValue: Int { return 0 }
    public init(from decoder: Decoder) throws { self.order = .forward }
    public func encode(to encoder: Encoder) throws {}
}

extension NSSortDescriptor {
    public convenience init<Compared>(_ sortDescriptor: SortDescriptor<Compared>) {
        self.init(key: NSString(utf8String: ""), ascending: sortDescriptor.order == .forward)
    }
}

// ---- LocalizedError (Foundation ABI) ----
public protocol LocalizedError: Error {
    var errorDescription: String? { get }
    var failureReason: String? { get }
    var helpAnchor: String? { get }
    var recoverySuggestion: String? { get }
}
extension LocalizedError {
    public var errorDescription: String? { return nil }
    public var failureReason: String? { return nil }
    public var helpAnchor: String? { return nil }
    public var recoverySuggestion: String? { return nil }
}

// ---- FormatStyle protocol + Sequence extensions (Foundation ABI) ----

public protocol FormatStyle: Decodable, Encodable, Hashable {
    associatedtype FormatInput
    associatedtype FormatOutput
    func format(_ value: Self.FormatInput) -> Self.FormatOutput
    func locale(_ locale: Locale) -> Self
}
public extension FormatStyle {
    func locale(_ locale: Locale) -> Self { return self }
}

extension Sequence {
    public func sorted<Comparator: SortComparator>(using comparator: Comparator) -> [Self.Element] where Self.Element == Comparator.Compared {
        return Array(self).sorted { comparator.compare($0, $1) == .orderedAscending }
    }
    public func sorted<S: Sequence, Comparator: SortComparator>(using comparators: S) -> [Self.Element] where S.Element == Comparator, Self.Element == Comparator.Compared {
        return Array(self).sorted { a, b in
            for c in comparators {
                let r = c.compare(a, b)
                if r != .orderedSame { return r == .orderedAscending }
            }
            return false
        }
    }
    public func compare<Comparator: SortComparator>(_ lhs: Comparator.Compared, _ rhs: Comparator.Compared) -> ComparisonResult where Comparator == Self.Element {
        guard let c = self.first(where: { _ in true }) else { return .orderedSame }
        return c.compare(lhs, rhs)
    }
    public func formatted<S: FormatStyle>(_ style: S) -> S.FormatOutput where Self == S.FormatInput {
        return style.format(self)
    }
}

// ---- ABI names + format protocols used by SwiftUI ----
public typealias Bundle = NSBundle
public typealias Formatter = NSFormatter

public protocol ParseStrategy: Decodable, Encodable, Hashable {
    associatedtype ParseInput
    associatedtype ParseOutput
    func parse(_ value: Self.ParseInput) throws -> Self.ParseOutput
}

public protocol ParseableFormatStyle: FormatStyle {
    associatedtype Strategy: ParseStrategy where Self.FormatInput == Self.Strategy.ParseOutput, Self.FormatOutput == Self.Strategy.ParseInput
    var parseStrategy: Self.Strategy { get }
}

public typealias NSZone = OpaquePointer
public protocol NSCopying {
    func copy(with zone: NSZone?) -> Any
}
public protocol ReferenceConvertible: CustomDebugStringConvertible, CustomStringConvertible, Hashable, _ObjectiveCBridgeable {
    associatedtype ReferenceType: NSObject, NSCopying
}
extension ReferenceConvertible {
    public func _bridgeToObjectiveC() -> Self.ReferenceType { fatalError() }
    public static func _forceBridgeFromObjectiveC(_ source: Self.ReferenceType, result: inout Self?) { result = nil }
    public static func _conditionallyBridgeFromObjectiveC(_ source: Self.ReferenceType, result: inout Self?) -> Bool { return false }
    public static func _unconditionallyBridgeFromObjectiveC(_ source: Self.ReferenceType?) -> Self { fatalError() }
}

// ---- P27.3z+20: Apple Foundation ABI surface for SwiftUI format styles ----

public protocol DiscreteFormatStyle<FormatInput, FormatOutput>: FormatStyle {
    func discreteInput(before input: Self.FormatInput) -> Self.FormatInput?
    func discreteInput(after input: Self.FormatInput) -> Self.FormatInput?
    func input(before input: Self.FormatInput) -> Self.FormatInput?
    func input(after input: Self.FormatInput) -> Self.FormatInput?
}
extension DiscreteFormatStyle where Self.FormatInput == Date {
    public func input(before input: Self.FormatInput) -> Self.FormatInput? { return discreteInput(before: input) }
    public func input(after input: Self.FormatInput) -> Self.FormatInput? { return discreteInput(after: input) }
}

extension Date {
    public struct ComponentsFormatStyle: Foundation.FormatStyle, Codable, Hashable, Sendable {
        public struct Field: Codable, Hashable, Sendable {
            public var rawValue: String
            public init(rawValue: String) { self.rawValue = rawValue }
            public static var year: Field { return Field(rawValue: "year") }
            public static var month: Field { return Field(rawValue: "month") }
            public static var week: Field { return Field(rawValue: "week") }
            public static var day: Field { return Field(rawValue: "day") }
            public static var hour: Field { return Field(rawValue: "hour") }
            public static var minute: Field { return Field(rawValue: "minute") }
            public static var second: Field { return Field(rawValue: "second") }
            public func hash(into hasher: inout Hasher) { hasher.combine(rawValue) }
            public var hashValue: Int { return rawValue.hashValue }
            public static func == (a: Field, b: Field) -> Bool { return a.rawValue == b.rawValue }
            public init(from decoder: Decoder) throws { self.rawValue = "year" }
            public func encode(to encoder: Encoder) throws {}
        }
        public struct Style: Codable, Hashable, Sendable {
            public var rawValue: String
            public init(rawValue: String) { self.rawValue = rawValue }
            public static var wide: Style { return Style(rawValue: "wide") }
            public static var abbreviated: Style { return Style(rawValue: "abbreviated") }
            public static var condensedAbbreviated: Style { return Style(rawValue: "condensedAbbreviated") }
            public static var narrow: Style { return Style(rawValue: "narrow") }
            public static var spellOut: Style { return Style(rawValue: "spellOut") }
            public func hash(into hasher: inout Hasher) { hasher.combine(rawValue) }
            public var hashValue: Int { return rawValue.hashValue }
            public static func == (a: Style, b: Style) -> Bool { return a.rawValue == b.rawValue }
            public init(from decoder: Decoder) throws { self.rawValue = "wide" }
            public func encode(to encoder: Encoder) throws {}
        }
        public var style: Style = .wide
        public var locale: Locale = .autoupdatingCurrent
        public var calendar: Calendar = .autoupdatingCurrent
        public var fields: Set<Field>? = nil
        public init(style: Style, locale: Locale = .autoupdatingCurrent, calendar: Calendar = .autoupdatingCurrent, fields: Set<Field>? = nil) {
            self.style = style; self.locale = locale; self.calendar = calendar; self.fields = fields
        }
        public static var timeDuration: ComponentsFormatStyle { return ComponentsFormatStyle(style: .abbreviated) }
        public static func components(style: Style, fields: Set<Field>? = nil) -> Self {
            return ComponentsFormatStyle(style: style, fields: fields)
        }
        public func format(_ v: Range<Date>) -> String {
            let secs = Int(v.upperBound.timeIntervalSince(v.lowerBound))
            let h = secs / 3600, m = (secs % 3600) / 60, s = secs % 60
            return h > 0 ? "\(h):\(m < 10 ? "0" : "")\(m):\(s < 10 ? "0" : "")\(s)" : "\(m):\(s < 10 ? "0" : "")\(s)"
        }
        public func locale(_ locale: Locale) -> ComponentsFormatStyle { var c = self; c.locale = locale; return c }
        public func calendar(_ calendar: Calendar) -> ComponentsFormatStyle { var c = self; c.calendar = calendar; return c }
        public func hash(into hasher: inout Hasher) { hasher.combine(style.rawValue); hasher.combine(fields?.count ?? 0) }
        public var hashValue: Int { return style.rawValue.hashValue }
        public static func == (a: ComponentsFormatStyle, b: ComponentsFormatStyle) -> Bool {
            return a.style == b.style && a.locale == b.locale && a.calendar == b.calendar && a.fields == b.fields
        }
        public func encode(to encoder: Encoder) throws {}
        public init(from decoder: Decoder) throws { self.init(style: .wide) }
        public var isPositive: Bool { return true }
        public typealias FormatInput = Range<Date>
        public typealias FormatOutput = String
    }
}

public enum NumberFormatStyleConfiguration {
    public struct Precision: Hashable, Codable {
        public var min: Int = 0
        public var max: Int = 0
        public init(min: Int = 0, max: Int = 0) { self.min = min; self.max = max }
        public static func fractionLength(min: Int = 0, max: Int) -> Precision {
            return Precision(min: min, max: max)
        }
        public static func fractionLength(_ length: Int) -> Precision {
            return Precision(min: 0, max: length)
        }
        public static func integerAndFractionLength(integer: Int, fraction: Int) -> Precision { return Precision(min: 0, max: fraction) }
        public static func integerLength(_ length: Int) -> Precision { return Precision(min: 0, max: 0) }
        public static func significantDigits(_ digits: Int) -> Precision { return Precision(min: 0, max: digits) }
        public static func integerAndFractionLength<R1, R2>(integerLimits: R1, fractionLimits: R2) -> Precision where R1 : RangeExpression, R2 : RangeExpression, R1.Bound == Int, R2.Bound == Int { return Precision() }
        public func hash(into hasher: inout Hasher) { hasher.combine(min); hasher.combine(max) }
        public var hashValue: Int { return min.hashValue ^ max.hashValue }
        public static func == (a: Precision, b: Precision) -> Bool { return a.min == b.min && a.max == b.max }
        public func encode(to encoder: Encoder) throws {}
        public init(from decoder: Decoder) throws {}
    }
    public struct SignDisplayStrategy: Codable, Hashable, CustomStringConvertible, Sendable {
        public var rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public static var automatic: SignDisplayStrategy { return SignDisplayStrategy(rawValue: "automatic") }
        public static var never: SignDisplayStrategy { return SignDisplayStrategy(rawValue: "never") }
        public static func always(includingZero: Bool = true) -> SignDisplayStrategy {
            return SignDisplayStrategy(rawValue: includingZero ? "always(includingZero: true)" : "always(includingZero: false)")
        }
        public var description: String { return rawValue }
        public func hash(into hasher: inout Hasher) { hasher.combine(rawValue) }
        public var hashValue: Int { return rawValue.hashValue }
        public static func == (a: SignDisplayStrategy, b: SignDisplayStrategy) -> Bool { return a.rawValue == b.rawValue }
        public func encode(to encoder: Encoder) throws {}
        public init(from decoder: Decoder) throws { self.rawValue = "automatic" }
    }
}

public struct AttributedString: Hashable, Codable, Sendable {
    public var stringValue: String
    public init() { self.stringValue = "" }
    public init(_ nsStr: NSAttributedString) { self.stringValue = nsStr.stringValue }
    public init(stringValue: String) { self.stringValue = stringValue }
    public init(stringLiteral value: String) { self.stringValue = value }
    public func hash(into hasher: inout Hasher) { hasher.combine(stringValue) }
    public var hashValue: Int { return stringValue.hashValue }
    public static func == (a: AttributedString, b: AttributedString) -> Bool { return a.stringValue == b.stringValue }
    public func encode(to encoder: Encoder) throws {}
    public init(from decoder: Decoder) throws { self.stringValue = "" }
}
