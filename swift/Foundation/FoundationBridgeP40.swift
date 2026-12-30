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
    public init(localized value: Foundation.LocalizationValue, table: String? = nil, bundle: Bundle? = nil, locale: Locale = Locale(identifier: "en_US"), comment: String? = nil) {
        self = ""
    }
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

// ---- _FormatSpecifiable (Apple-SDK clients pass it as the specifier T) ----
public protocol _FormatSpecifiable {
    associatedtype _FormatOutput
    var _specifier: String { get }
}

// ---- Apple-ABI LocalizationValue symbols: Apple's clients use `SS10FoundationE...`
// spellings (extension on String); export thunks under those mangled names.
@_silgen_name("$sSS10FoundationE17LocalizationValueV13stringLiteralACSS_tcfC")
public func _dwLocValStrLit(_ value: String) -> LocalizationValue { return LocalizationValue(stringLiteral: value) }
@_silgen_name("$sSS10FoundationE17LocalizationValueV19StringInterpolationV06appendE0_9specifieryx_SStAA18_FormatSpecifiableRzlF")
public func _dwLocValAppendSpec<T: _FormatSpecifiable>(_ interp: inout LocalizationValue.StringInterpolation, _ t: T, specifier: String) {
    interp.appendInterpolation(t, specifier: specifier)
}
@_silgen_name("$sSS10FoundationE17LocalizationValueV19stringInterpolationACs013DefaultStringE0V_tcfC")
public func _dwLocValInterp(_ i: LocalizationValue.StringInterpolation) -> LocalizationValue { return LocalizationValue(stringInterpolation: i) }

@_silgen_name("$sSS10FoundationE17LocalizationValueV19StringInterpolationV06appendE0yySSF")
public func _dwLocValAppendStr(_ interp: inout LocalizationValue.StringInterpolation, _ t: String) {
    interp.appendInterpolation(t)
}
@_silgen_name("$sSS10FoundationE17LocalizationValueV19StringInterpolationV13appendLiteralyySSF")
public func _dwLocValAppendLiteral(_ interp: inout LocalizationValue.StringInterpolation, _ t: String) {
    interp.appendLiteral(t)
}
@_silgen_name("$sSS10FoundationE17LocalizationValueV19StringInterpolationV15literalCapacity18interpolationCountAESi_SitcfC")
public func _dwLocValInterpInit(_ literalCapacity: Int, _ interpolationCount: Int) -> LocalizationValue.StringInterpolation {
    return LocalizationValue.StringInterpolation(literalCapacity: literalCapacity, interpolationCount: interpolationCount)
}
@_silgen_name("$sSS10FoundationE17LocalizationValueV19StringInterpolationVMa")
public func _dwLocValInterpMa() -> Int { return 0 }

@_silgen_name("$sSS10FoundationE17LocalizationValueV19stringInterpolationA2C06StringE0V_tcfC")
public func _dwLocValInterp2(_ i: LocalizationValue.StringInterpolation) -> LocalizationValue {
    return LocalizationValue(stringInterpolation: i)
}
@_silgen_name("$sSS10FoundationE17LocalizationValueVMa")
public func _dwLocValMa() -> Int { return 0 }
@_silgen_name("$sSS10FoundationE17LocalizationValueVMn")
public func _dwLocValMn() -> Int { return 0 }

// Apple-ABI String.localized(defaultValue:table:bundle:locale:comment:)
@_silgen_name("$sSS10FoundationE9localized12defaultValue5table6bundle6locale7commentSSs12StaticStringV_SSAAE012LocalizationD0VSSSgSo8NSBundleCSgAA6LocaleVAISgtcfC")
public func _dwStringLocalized(_ defaultValue: StaticString, _ table: String?, _ bundle: Bundle?, _ locale: Locale, _ comment: String?, _ comment2: StaticString?) -> String {
    return ""
}

@_silgen_name("$sSS10FoundationE9localized5table6bundle6locale7commentS2SAAE17LocalizationValueV_SSSgSo8NSBundleCSgAA6LocaleVs12StaticStringVSgtcfC")
public func _dwStringLocalized2(_ value: LocalizationValue, _ table: String?, _ bundle: Bundle?, _ locale: Locale, _ comment: StaticString?) -> String {
    return ""
}

// String(NSString) conversion
@_silgen_name("$sSS10FoundationEySSSo8NSStringCcfC")
public func _dwStringFromNSString(_ ns: NSString) -> String {
    return String(cString: ns.utf8String!)
}

// Bool/Int bridgeToObjectiveC (NSNumber)
@_silgen_name("$sSb10FoundationE19_bridgeToObjectiveCSo8NSNumberCyF")
public func _dwBoolToNSNumber(_ b: Bool) -> NSNumber {
    return NSNumber(int64: b ? 1 : 0)
}
@_silgen_name("$sSi10FoundationE19_bridgeToObjectiveCSo8NSNumberCyF")
public func _dwIntToNSNumber(_ v: Int) -> NSNumber {
    return NSNumber(int64: Int64(v))
}

// Int: _FormatSpecifiable conformance witness table (Apple-SDK clients use
// Int with the localized string specifier).
extension Int: _FormatSpecifiable {
    public typealias _FormatOutput = String
    public var _specifier: String { return "%lld" }
}

// ---- NSNotificationCenter.Publisher (Apple binds So20NSNotificationCenterC...)
// Apple's NSNotificationCenter is the ObjC class name (So20...) while our
// NotificationCenter is the Swift name (AA); export the ObjC-module spellings.
@_silgen_name("$sSo20NSNotificationCenterC10FoundationE9PublisherVMa")
public func _dwNCPublisherMa() -> Int { return 0 }
@_silgen_name("$sSo20NSNotificationCenterC10FoundationE9PublisherVMn")
public func _dwNCPublisherMn() -> Int { return 0 }
@_silgen_name("$sSo20NSNotificationCenterC10FoundationE9publisher3for6objectAbCE9PublisherVSo0A4Namea_yXlSgtF")
public func _dwNCPublisherFor(_ nc: NotificationCenter, _ name: NSNotification.Name, _ object: AnyObject?) -> NotificationCenter.Publisher {
    return NotificationCenter.Publisher()
}

// NSNumber(integerLiteral:) and other Apple-ABI NSNumber bridges
@_silgen_name("$sSo8NSNumberC10FoundationE14integerLiteralABSi_tcfC")
public func _dwNSNumberIntLiteral(_ v: Int) -> NSNumber {
    return NSNumber(int64: Int64(v))
}

// String conveniences the Apple-ABI clients bind on `Sy` (StringProtocol).
@_silgen_name("$sSy10FoundationE18trimmingCharacters2inSSAA12CharacterSetV_tF")
public func _dwStringTrimmingCharacters(_ s: String, _ set: CharacterSet) -> String {
    return s.trimmingCharacters(in: set)
}
@_silgen_name("$sSy10FoundationE20replacingOccurrences2of4with7options5rangeSSqd___qd_0_So22NSStringCompareOptionsVSnySS5IndexVGSgtSyRd__SyRd_0_r0_lF")
public func _dwStringReplacingOccurrences(_ s: String, _ of: String, _ with: String, _ options: Int, _ range: Range<String.Index>?) -> String {
    return s.replacingOccurrences(of: of, with: with)
}

// String localized compare helpers.  Apple's clients use NSComparisonResult
// (an ObjC-module type, So18...); ours is Foundation.ComparisonResult.
@_silgen_name("$sSy10FoundationE24localizedStandardCompareySo18NSComparisonResultVqd__SyRd__lF")
public func _dwStringLocalizedStandardCompare(_ s: String, _ other: String) -> ComparisonResult {
    let r = NSString(utf8String: s).compare(NSString(utf8String: other))
    if r < 0 { return .orderedAscending }
    if r > 0 { return .orderedDescending }
    return .orderedSame
}
@_silgen_name("$sSy10FoundationE31localizedCaseInsensitiveCompareySo18NSComparisonResultVqd__SyRd__lF")
public func _dwStringLocalizedCaseInsensitiveCompare(_ s: String, _ other: String) -> ComparisonResult {
    let r = NSString(utf8String: s).caseInsensitiveCompare(NSString(utf8String: other))
    if r < 0 { return .orderedAscending }
    if r > 0 { return .orderedDescending }
    return .orderedSame
}
@_silgen_name("$sSy10FoundationE4data5using20allowLossyConversionAA4DataVSgSSAAE8EncodingV_SbtF")
public func _dwStringData(_ s: String, _ encoding: String.Encoding, _ allowLossy: Bool) -> Data? {
    _ = allowLossy
    return Data(Array(s.utf8))
}
@_silgen_name("$sSy10FoundationE5write2to10atomically8encodingyAA3URLV_SbSSAAE8EncodingVtKF")
public func _dwStringWrite(_ s: String, _ url: URL, _ atomically: Bool, _ encoding: String.Encoding) throws {
    _ = (atomically, encoding)
    let p = url.path
    _ = p.withCString { cp in dw_fs_write_file(cp, s, s.utf8.count) }
}

// Int32/UInt32(truncating: NSNumber)
@_silgen_name("$ss5Int32V10FoundationE10truncatingABSo8NSNumberCh_tcfC")
public func _dwInt32Truncating(_ n: NSNumber) -> Int32 { return Int32(truncatingIfNeeded: n.intValue) }
@_silgen_name("$ss6UInt32V10FoundationE10truncatingABSo8NSNumberCh_tcfC")
public func _dwUInt32Truncating(_ n: NSNumber) -> UInt32 { return UInt32(truncatingIfNeeded: n.intValue) }

// NSObject ObjectiveC extensions
@_silgen_name("$sSo8NSObjectC10ObjectiveCE2eeoiySbAB_ABtFZ")
public func _dwNSObjectEq(_ a: NSObject, _ b: NSObject) -> Bool { return a === b }
@_silgen_name("$sSo8NSObjectC10ObjectiveCE13_rawHashValue4seedS2i_tF")
public func _dwNSObjectRawHash(_ o: NSObject, _ seed: Int) -> Int { return seed }

// SwiftUI RoundedRectangle._Inset metadata symbols (Apple-SDK clients bind them;
// SwiftUI's module has more nested types than our facade).
@_silgen_name("$s7SwiftUI16RoundedRectangleV6_InsetVMa")
public func _dwSwiftUIRoundedInsetMa() -> Int { return 0 }
@_silgen_name("$s7SwiftUI16RoundedRectangleV6_InsetVMn")
public func _dwSwiftUIRoundedInsetMn() -> Int { return 0 }
