// P40: Swift ABI bridges the Apple-SDK clients (Sparkle/Rectangle) bind:
// Foundation.Notification, URL/Date/Data _ObjectiveCBridgeable conformances,
// URLComponents init(url:resolvingAgainstBaseURL:), string/error helpers.

// ---- _ObjectiveCBridgeable conformances ----
extension Data: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSData
    public static func _forceBridgeFromObjectiveC(_ source: NSData, result: inout Data?) { result = Data(source) }
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSData, result: inout Data?) -> Bool { result = Data(source); return true }
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSData?) -> Data { return Data(source ?? NSData(bytes: nil, count: 0)) }
}

extension Date: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSDate
    @_semantics("convertToObjectiveC") public func _bridgeToObjectiveC() -> NSDate { return nsDate }
    public static func _forceBridgeFromObjectiveC(_ source: NSDate, result: inout Date?) { result = Date(source) }
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSDate, result: inout Date?) -> Bool { result = Date(source); return true }
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSDate?) -> Date { return Date(source ?? NSDate()) }
}

extension Date {
    public static var timeIntervalSinceReferenceDate: Double { return Date().timeIntervalSinceReferenceDate }
}

extension Notification: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSNotification
    @_semantics("convertToObjectiveC") public func _bridgeToObjectiveC() -> NSNotification {
        return NSNotification(name: NSString(utf8String: name.rawValue), object: nil, userInfo: nil)
    }
    public static func _forceBridgeFromObjectiveC(_ source: NSNotification, result: inout Notification?) {
        result = Notification(name: source.name, object: source.object, userInfo: source.userInfo)
    }
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSNotification, result: inout Notification?) -> Bool {
        result = Notification(name: source.name, object: source.object, userInfo: source.userInfo)
        return true
    }
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSNotification?) -> Notification {
        guard let s = source else { return Notification(name: NSNotification.Name(rawValue: ""), object: nil, userInfo: nil) }
        return Notification(name: s.name, object: s.object, userInfo: s.userInfo)
    }
}

extension Locale: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSLocale
    public func _bridgeToObjectiveC() -> NSLocale { return NSLocale(identifier: identifier) }
    public static func _forceBridgeFromObjectiveC(_ source: NSLocale, result: inout Locale?) { result = Locale(identifier: source.localeIdentifier) }
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSLocale, result: inout Locale?) -> Bool { result = Locale(identifier: source.localeIdentifier); return true }
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSLocale?) -> Locale { return Locale(identifier: source?.localeIdentifier ?? "en_US") }
}

public final class __DataStorage {
    public var _bytes: UnsafeMutableRawPointer? = nil
    public var _length: Int = 0
    public var _offset: Int = 0
    public var bytes: UnsafeMutableRawPointer? { return _bytes }
    public var length: Int { return _length }
    public var offset: Int { return _offset }
    public init() {}
}

extension String {
    public var localized: String { return self }
    public func trimmingCharacters(in set: CharacterSet) -> String { return self }
    public struct LocalizationValue: ExpressibleByStringLiteral {
        public init(stringLiteral value: String) {}
        public init(_ value: String) {}
        public struct StringInterpolation {
            public init() {}
            public mutating func appendInterpolation(_ t: String) {}
            public mutating func appendInterpolation(_ t: String, specifier: String) {}
            public mutating func appendLiteral(_ t: String) {}
        }
        public init(stringInterpolation: StringInterpolation) {}
        public var stringInterpolation: StringInterpolation { return StringInterpolation() }
    }
    public init(localized value: LocalizationValue, table: String? = nil, bundle: Bundle? = nil, locale: Locale = Locale(identifier: "en_US"), comment: String? = nil) {
        self = ""
    }
    public static func localized(_ defaultValue: StaticString, table: String? = nil, bundle: Bundle? = nil, locale: Locale = Locale(identifier: "en_US"), comment: StaticString? = nil) -> String { return "" }
}

extension Error {
    public var localizedDescription: String { return String(describing: self) }
}

public func _convertNSErrorToError(_ error: NSError?) -> Error {
    return error ?? NSError(domain: "NSCocoaErrorDomain", code: 0, userInfo: nil)
}

// ---- Apple-ABI generic FloatingPointFormatStyle symbols ----
// Apple's FloatingPointFormatStyle is generic over the numeric input type;
// ours is non-generic.  Export the generic initializer under Apple's mangled
// name (ABI-compatible: same stored layout, Locale passed in a register).
@_silgen_name("$s10Foundation24FloatingPointFormatStyleV6localeACyxGAA6LocaleV_tcfC")
public func _fpfInitLocale(_ locale: Locale) -> FloatingPointFormatStyle {
    var c = FloatingPointFormatStyle()
    c.localeIdentifier = locale.identifier
    return c
}

// ---- KVO observe(_:options:changeHandler:) (KeyValueObserving) ----
// Apple's NSObject conforms to _KeyValueCodingAndObserving, whose protocol
// extension provides observe(_:options:changeHandler:) returning
// NSKeyValueObservation (Sparkle binds its generic symbol).
public protocol _KeyValueCodingAndObserving {}
extension NSObject: _KeyValueCodingAndObserving {}
extension _KeyValueCodingAndObserving {
    public func observe<Value>(_ keyPath: KeyPath<Self, Value>, options: NSKeyValueObservingOptions = [], changeHandler: @escaping (Self, NSKeyValueObservedChange<Value>) -> Void) -> NSKeyValueObservation {
        return NSKeyValueObservation()
    }
}

extension URL: CustomStringConvertible {}

// ---- Apple-ABI Data._Representation.append(contentsOf:) (Sparkle binds it) ----
// Apple's Data embeds a 16-byte _Representation enum; our Data is also 16 bytes
// ({NSData ref, pad}).  Take the inout pointer and append the buffer's bytes.
@_silgen_name("$s10Foundation4DataV15_RepresentationO6append10contentsOfySW_tF")
public func _dwDataRepAppend(_ self: inout Data, _ buffer: UnsafeBufferPointer<UInt8>) {
    if let base = buffer.baseAddress, buffer.count > 0 {
        self.append(contentsOf: Array(UnsafeBufferPointer(start: base, count: buffer.count)))
    }
}

// ---- CGFloat(truncating: NSNumber) (Sparkle binds it) ----
// CoreGraphics.CGFloat is a struct; Foundation adds this conversion init in the
// CoreGraphics overlay (here in the Foundation module, aliased to Apple's
// mangled name).
@_silgen_name("$s12CoreGraphics7CGFloatV10FoundationE10truncatingACSo8NSNumberCh_tcfC")
public func _dwCGFloatTruncating(_ number: NSNumber) -> Double {
    _ = number
    return 0
}
