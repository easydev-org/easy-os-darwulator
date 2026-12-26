// Foundation Apple-ABI surface (P27.7): generated from the macOS 26 recorded symbol surface.

import Combine
import CGGeometry

public typealias NSPoint = CGPoint
public typealias NSRect = CGRect
public typealias NSSize = CGSize
public typealias NSPointArray = UnsafeMutablePointer<NSPoint>
public typealias NSPointPointer = UnsafeMutablePointer<NSPoint>
public typealias NSRectArray = UnsafeMutablePointer<NSRect>
public typealias NSRectPointer = UnsafeMutablePointer<NSRect>
public typealias NSSizeArray = UnsafeMutablePointer<NSSize>
public typealias NSSizePointer = UnsafeMutablePointer<NSSize>
public let NSZeroPoint = CGPoint(x: 0, y: 0)
public let NSZeroSize = CGSize(width: 0, height: 0)
public let NSZeroRect = CGRect(origin: CGPoint(x: 0, y: 0), size: CGSize(width: 0, height: 0))
public func NSMakePoint(_ x: Double, _ y: Double) -> NSPoint { CGPoint(x: x, y: y) }
public func NSMakeSize(_ w: Double, _ h: Double) -> NSSize { CGSize(width: w, height: h) }
public func NSMakeRect(_ x: Double, _ y: Double, _ w: Double, _ h: Double) -> NSRect { CGRect(origin: CGPoint(x: x, y: y), size: CGSize(width: w, height: h)) }
public func NSEqualPoints(_ a: NSPoint, _ b: NSPoint) -> Bool { a.x == b.x && a.y == b.y }
public func NSEqualSizes(_ a: NSSize, _ b: NSSize) -> Bool { a.width == b.width && a.height == b.height }
public func NSEqualRects(_ a: NSRect, _ b: NSRect) -> Bool { a.origin.x == b.origin.x && a.origin.y == b.origin.y && a.size.width == b.size.width && a.size.height == b.size.height }
public func NSWidth(_ r: NSRect) -> Double { Double(r.size.width) }
public func NSHeight(_ r: NSRect) -> Double { Double(r.size.height) }
public func NSMinX(_ r: NSRect) -> Double { Double(r.origin.x) }
public func NSMinY(_ r: NSRect) -> Double { Double(r.origin.y) }
public func NSMaxX(_ r: NSRect) -> Double { Double(r.origin.x + r.size.width) }
public func NSMaxY(_ r: NSRect) -> Double { Double(r.origin.y + r.size.height) }
public func NSMidX(_ r: NSRect) -> Double { Double(r.origin.x + r.size.width / 2) }
public func NSMidY(_ r: NSRect) -> Double { Double(r.origin.y + r.size.height / 2) }
public func NSInsetRect(_ r: NSRect, _ dx: Double, _ dy: Double) -> NSRect { CGRect(origin: CGPoint(x: Double(r.origin.x) + dx, y: Double(r.origin.y) + dy), size: CGSize(width: Double(r.size.width) - 2 * dx, height: Double(r.size.height) - 2 * dy)) }
public func NSOffsetRect(_ r: NSRect, _ dx: Double, _ dy: Double) -> NSRect { CGRect(origin: CGPoint(x: Double(r.origin.x) + dx, y: Double(r.origin.y) + dy), size: CGSize(width: Double(r.size.width), height: Double(r.size.height))) }
public func NSIsEmptyRect(_ r: NSRect) -> Bool { r.size.width <= 0 || r.size.height <= 0 }
public func NSContainsRect(_ a: NSRect, _ b: NSRect) -> Bool { b.size.width >= 0 && b.size.height >= 0 && NSMinX(b) >= NSMinX(a) && NSMaxX(b) <= NSMaxX(a) && NSMinY(b) >= NSMinY(a) && NSMaxY(b) <= NSMaxY(a) }
public func NSIntersectsRect(_ a: NSRect, _ b: NSRect) -> Bool { NSIntersectionRect(a, b).size.width > 0 && NSIntersectionRect(a, b).size.height > 0 }
public func NSIntersectionRect(_ a: NSRect, _ b: NSRect) -> NSRect { let x = Swift.max(NSMinX(a), NSMinX(b)); let y = Swift.max(NSMinY(a), NSMinY(b)); let x2 = Swift.min(NSMaxX(a), NSMaxX(b)); let y2 = Swift.min(NSMaxY(a), NSMaxY(b)); return x2 > x && y2 > y ? CGRect(origin: CGPoint(x: x, y: y), size: CGSize(width: x2 - x, height: y2 - y)) : CGRect(origin: CGPoint(x: 0, y: 0), size: CGSize(width: 0, height: 0)) }
public func NSUnionRect(_ a: NSRect, _ b: NSRect) -> NSRect { if NSIsEmptyRect(a) { return b }; if NSIsEmptyRect(b) { return a }; let x = Swift.min(NSMinX(a), NSMinX(b)); let y = Swift.min(NSMinY(a), NSMinY(b)); let x2 = Swift.max(NSMaxX(a), NSMaxX(b)); let y2 = Swift.max(NSMaxY(a), NSMaxY(b)); return CGRect(origin: CGPoint(x: x, y: y), size: CGSize(width: x2 - x, height: y2 - y)) }
public func NSPointInRect(_ p: NSPoint, _ r: NSRect) -> Bool { Double(p.x) >= NSMinX(r) && Double(p.x) <= NSMaxX(r) && Double(p.y) >= NSMinY(r) && Double(p.y) <= NSMaxY(r) }
public func NSMouseInRect(_ p: NSPoint, _ r: NSRect, _ flipped: Bool) -> Bool { NSPointInRect(p, r) }
public func NSIntegralRect(_ r: NSRect) -> NSRect { if r.size.width <= 0 || r.size.height <= 0 { return CGRect(origin: CGPoint(x: 0, y: 0), size: CGSize(width: 0, height: 0)) }; let x = r.origin.x.rounded(.down); let y = r.origin.y.rounded(.down); let x2 = (r.origin.x + r.size.width).rounded(.up); let y2 = (r.origin.y + r.size.height).rounded(.up); return CGRect(origin: CGPoint(x: x, y: y), size: CGSize(width: x2 - x, height: y2 - y)) }
public func NSIntegralRectWithOptions(_ r: NSRect, _ opts: AlignmentOptions) -> NSRect { NSIntegralRect(r) }
public func NSDivideRect(_ inRect: NSRect, _ slice: UnsafeMutablePointer<NSRect>, _ rem: UnsafeMutablePointer<NSRect>, _ amount: Double, _ edge: NSRectEdge) { let a = Swift.min(amount, Double(inRect.size.width)); slice.pointee = CGRect(origin: CGPoint(x: inRect.origin.x, y: inRect.origin.y), size: CGSize(width: a, height: inRect.size.height)); var r = NSInsetRect(inRect, 0, 0); r.origin.x += a; r.size.width -= a; rem.pointee = r }
public func NSPointFromCGPoint(_ p: CGPoint) -> NSPoint { p }
public func NSPointToCGPoint(_ p: NSPoint) -> CGPoint { p }
public func NSSizeFromCGSize(_ s: CGSize) -> NSSize { s }
public func NSSizeToCGSize(_ s: NSSize) -> CGSize { s }
public func NSRectFromCGRect(_ r: CGRect) -> NSRect { r }
public func NSRectToCGRect(_ r: NSRect) -> CGRect { r }
public func NSStringFromPoint(_ p: NSPoint) -> String { "{\(p.x), \(p.y)}" }
public func NSStringFromSize(_ s: NSSize) -> String { "{\(s.width), \(s.height)}" }
public func NSStringFromRect(_ r: NSRect) -> String { "{{\(r.origin.x), \(r.origin.y)}, {\(r.size.width), \(r.size.height)}}" }
public func NSPointFromString(_ s: String) -> NSPoint { let p = s.trimmingCharacters(in: CharacterSet(charactersIn: "{} ")).split(separator: ","); return CGPoint(x: Double(p.first ?? "0") ?? 0, y: Double(p.last ?? "0") ?? 0) }
public func NSSizeFromString(_ s: String) -> NSSize { let p = s.trimmingCharacters(in: CharacterSet(charactersIn: "{} ")).split(separator: ","); return CGSize(width: Double(p.first ?? "0") ?? 0, height: Double(p.last ?? "0") ?? 0) }
public func NSRectFromString(_ s: String) -> NSRect { CGRect(origin: CGPoint(x: 0, y: 0), size: CGSize(width: 0, height: 0)) }
public func NSMakeRange(_ loc: Int, _ len: Int) -> NSRange { NSRange(location: loc, length: len) }
public func NSEqualRanges(_ a: NSRange, _ b: NSRange) -> Bool { a.location == b.location && a.length == b.length }
public func NSMaxRange(_ r: NSRange) -> Int { r.location + r.length }
public func NSIntersectionRange(_ a: NSRange, _ b: NSRange) -> NSRange { let s = Swift.max(a.location, b.location); let e = Swift.min(a.location + a.length, b.location + b.length); return e > s ? NSRange(location: s, length: e - s) : NSRange(location: 0, length: 0) }
public func NSUnionRange(_ a: NSRange, _ b: NSRange) -> NSRange { if a.length == 0 { return b }; if b.length == 0 { return a }; let s = Swift.min(a.location, b.location); let e = Swift.max(a.location + a.length, b.location + b.length); return NSRange(location: s, length: e - s) }
public func NSStringFromSelector(_ s: Selector) -> String { "" }
public func NSStringFromProtocol(_ p: Protocol) -> String { "" }
public func NSSelectorFromString(_ s: String) -> Selector { Selector(bitPattern: 0) ?? OpaquePointer(bitPattern: 0)! }
public func NSProtocolFromString(_ s: String) -> Protocol? { nil }
public typealias ObservableObject = Combine.ObservableObject
public typealias Published = Combine.Published
public typealias POSIXErrorCode = Int32
public typealias MachErrorCode = Int32
public typealias ObjCBool = Bool
public typealias FourCharCode = UInt32
public typealias OSType = UInt32
public typealias uid_t = UInt32
public typealias gid_t = UInt32
public typealias pid_t = Int32
public typealias au_asid_t = Int32
extension URLError: Error {}
extension URLProtectionSpace: Hashable { public static func == (lhs: URLProtectionSpace, rhs: URLProtectionSpace) -> Bool { lhs === rhs }; public func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) } }
public extension NSFormatter { enum Context: Int, Hashable { case beginningOfSentence, dynamic, listItem, middleOfSentence, standalone }; enum UnitStyle: Int, Hashable { case `default`, short, medium, long, full } }
extension NotificationCenter.Publisher: Combine.Publisher { public typealias Output = Notification; public typealias Failure = Never; public func receive<S: Subscriber>(subscriber: S) where S.Input == Notification, S.Failure == Never {} }
extension URLSession.DataTaskPublisher: Combine.Publisher { public typealias Output = (data: Data, response: URLResponse); public typealias Failure = URLError; public func receive<S: Subscriber>(subscriber: S) where S.Input == (data: Data, response: URLResponse), S.Failure == URLError {} }


public struct AffineTransform: Hashable, Codable {
    public func hash(into hasher: inout Hasher) { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

public struct AlignmentOptions: OptionSet, Equatable {
    public let rawValue: UInt64
    public init(rawValue: UInt64) { self.rawValue = rawValue }
    public init(_ rawValue: UInt64) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
    public init(arrayLiteral elements: Self...) { fatalError() }
    public func union(_ other: Self) -> Self { fatalError() }
    public func intersection(_ other: Self) -> Self { fatalError() }
    public func symmetricDifference(_ other: Self) -> Self { fatalError() }
    public mutating func formUnion(_ other: Self) { fatalError() }
    public mutating func formIntersection(_ other: Self) { fatalError() }
    public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
    public func contains(_ member: Self) -> Bool { fatalError() }
    public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
    public mutating func remove(_ member: Self) -> Self? { fatalError() }
    public mutating func update(with newMember: Self) -> Self? { fatalError() }
    public var isEmpty: Bool { fatalError() }
}

public struct AsyncCharacterSequence<Base> where Base : AsyncSequence, Base.Element == UInt8 {
}

public struct AsyncLineSequence<Base> where Base : AsyncSequence, Base.Element == UInt8 {
}

public struct AsyncUnicodeScalarSequence<Base> where Base : AsyncSequence, Base.Element == UInt8 {
}

public struct AttributeContainer: Hashable {
    public func hash(into hasher: inout Hasher) { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

public enum AttributeDynamicLookup {
}

public protocol AttributeScope: DecodingConfigurationProviding, EncodingConfigurationProviding {
    static var decodingConfiguration: AttributeScopeCodableConfiguration { get }
    static var encodingConfiguration: AttributeScopeCodableConfiguration { get }
}
public extension AttributeScope {
    public static var decodingConfiguration: AttributeScopeCodableConfiguration { fatalError() }
    public static var encodingConfiguration: AttributeScopeCodableConfiguration { fatalError() }
}

public struct AttributeScopeCodableConfiguration {
}

public enum AttributeScopes {
}

public protocol AttributedStringAttributeMutation {
    mutating func mergeAttributes(_ attributes: AttributeContainer, mergePolicy: AttributedString.AttributeMergePolicy)
    mutating func replaceAttributes(_ attributes: AttributeContainer, with others: AttributeContainer)
    mutating func setAttributes(_ attributes: AttributeContainer)
}
public extension AttributedStringAttributeMutation {
    public mutating func mergeAttributes(_ attributes: AttributeContainer, mergePolicy: AttributedString.AttributeMergePolicy) { fatalError() }
    public mutating func replaceAttributes(_ attributes: AttributeContainer, with others: AttributeContainer) { fatalError() }
    public mutating func setAttributes(_ attributes: AttributeContainer) { fatalError() }
}

public protocol AttributedStringKey {
    associatedtype Value : Hashable
    var description: String { get }
    static var inheritedByAddedText: Bool { get }
    static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { get }
    static var name: String { get }
    static var runBoundaries: AttributedString.AttributeRunBoundaries? { get }
}
public extension AttributedStringKey {
    public var description: String { get { fatalError() } }
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var name: String { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
}

public protocol AttributedStringProtocol: AttributedStringAttributeMutation, CustomStringConvertible, Hashable, Sendable {
    static func ==<RHS>(lhs: Self, rhs: RHS) -> Bool where RHS : AttributedStringProtocol
    var characters: AttributedString.CharacterView { get }
    var description: String { get }
    var endIndex: AttributedString.Index { get }
    func hash(into hasher: inout Hasher)
    func index(_ i: AttributedString.Index, offsetByCharacters distance: Int) -> AttributedString.Index
    func index(_ i: AttributedString.Index, offsetByRuns distance: Int) -> AttributedString.Index
    func index(_ i: AttributedString.Index, offsetByUnicodeScalars distance: Int) -> AttributedString.Index
    func index(afterCharacter i: AttributedString.Index) -> AttributedString.Index
    func index(afterRun i: AttributedString.Index) -> AttributedString.Index
    func index(afterUnicodeScalar i: AttributedString.Index) -> AttributedString.Index
    func index(beforeCharacter i: AttributedString.Index) -> AttributedString.Index
    func index(beforeRun i: AttributedString.Index) -> AttributedString.Index
    func index(beforeUnicodeScalar i: AttributedString.Index) -> AttributedString.Index
    func mergingAttributes(_ attributes: AttributeContainer, mergePolicy: AttributedString.AttributeMergePolicy) -> AttributedString
    func replacingAttributes(_ attributes: AttributeContainer, with others: AttributeContainer) -> AttributedString
    var runs: AttributedString.Runs { get }
    func settingAttributes(_ attributes: AttributeContainer) -> AttributedString
    var startIndex: AttributedString.Index { get }
    subscript<R>(bounds: R) -> AttributedSubstring where R : RangeExpression, R.Bound == AttributedString.Index { get }
    subscript<S>(dynamicMember keyPath: KeyPath<AttributeScopes, S.Type>) -> ScopedAttributeContainer<S> where S : AttributeScope { get set }
    var unicodeScalars: AttributedString.UnicodeScalarView { get }
}
public extension AttributedStringProtocol {
    public static func ==<RHS>(lhs: Self, rhs: RHS) -> Bool where RHS : AttributedStringProtocol { fatalError() }
    public var characters: AttributedString.CharacterView { get { fatalError() } }
    public var description: String { get { fatalError() } }
    public var endIndex: AttributedString.Index { get { fatalError() } }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public func index(_ i: AttributedString.Index, offsetByCharacters distance: Int) -> AttributedString.Index { fatalError() }
    public func index(_ i: AttributedString.Index, offsetByRuns distance: Int) -> AttributedString.Index { fatalError() }
    public func index(_ i: AttributedString.Index, offsetByUnicodeScalars distance: Int) -> AttributedString.Index { fatalError() }
    public func index(afterCharacter i: AttributedString.Index) -> AttributedString.Index { fatalError() }
    public func index(afterRun i: AttributedString.Index) -> AttributedString.Index { fatalError() }
    public func index(afterUnicodeScalar i: AttributedString.Index) -> AttributedString.Index { fatalError() }
    public func index(beforeCharacter i: AttributedString.Index) -> AttributedString.Index { fatalError() }
    public func index(beforeRun i: AttributedString.Index) -> AttributedString.Index { fatalError() }
    public func index(beforeUnicodeScalar i: AttributedString.Index) -> AttributedString.Index { fatalError() }
    public func mergingAttributes(_ attributes: AttributeContainer, mergePolicy: AttributedString.AttributeMergePolicy) -> AttributedString { fatalError() }
    public func replacingAttributes(_ attributes: AttributeContainer, with others: AttributeContainer) -> AttributedString { fatalError() }
    public var runs: AttributedString.Runs { get { fatalError() } }
    public func settingAttributes(_ attributes: AttributeContainer) -> AttributedString { fatalError() }
    public var startIndex: AttributedString.Index { get { fatalError() } }
    public subscript<R>(bounds: R) -> AttributedSubstring where R : RangeExpression, R.Bound == AttributedString.Index { get { fatalError() } }
    public subscript<S>(dynamicMember keyPath: KeyPath<AttributeScopes, S.Type>) -> ScopedAttributeContainer<S> where S : AttributeScope { get { fatalError() } set { fatalError() } }
    public var unicodeScalars: AttributedString.UnicodeScalarView { get { fatalError() } }
}

public struct AttributedSubstring: Hashable {
    public func hash(into hasher: inout Hasher) { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

open class BlockOperation: NSObject {
}

public struct ByteCountFormatStyle: Hashable, Codable {
    public func hash(into hasher: inout Hasher) { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

open class ByteCountFormatter: NSObject {
}

public struct CharacterSet: OptionSet, Hashable, Codable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init(_ rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
    public init(arrayLiteral elements: Self...) { fatalError() }
    public func union(_ other: Self) -> Self { fatalError() }
    public func intersection(_ other: Self) -> Self { fatalError() }
    public func symmetricDifference(_ other: Self) -> Self { fatalError() }
    public mutating func formUnion(_ other: Self) { fatalError() }
    public mutating func formIntersection(_ other: Self) { fatalError() }
    public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
    public func contains(_ member: Self) -> Bool { fatalError() }
    public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
    public mutating func remove(_ member: Self) -> Self? { fatalError() }
    public mutating func update(with newMember: Self) -> Self? { fatalError() }
    public var isEmpty: Bool { fatalError() }
}

public typealias CodableAttributedStringKey = DecodableAttributedStringKey & EncodableAttributedStringKey

public typealias CodableWithConfiguration = DecodableWithConfiguration & EncodableWithConfiguration

public struct ComparableComparator<Compared>: Hashable where Compared : Comparable {
    public func hash(into hasher: inout Hasher) { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

public typealias Comparator = (Any, Any) -> ComparisonResult

public protocol ContiguousBytes {
    func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R
}
public extension ContiguousBytes {
    public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R { fatalError() }
}

public enum CurrencyFormatStyleConfiguration {
}

public protocol CustomLocalizedStringResourceConvertible {
    var localizedStringResource: LocalizedStringResource { get }
}
public extension CustomLocalizedStringResourceConvertible {
    public var localizedStringResource: LocalizedStringResource { get { fatalError() } }
}

public protocol CustomNSError: Error {
    var errorCode: Int { get }
    static var errorDomain: String { get }
    var errorUserInfo: [String : Any] { get }
}
public extension CustomNSError {
    public var errorCode: Int { get { fatalError() } }
    public static var errorDomain: String { fatalError() }
    public var errorUserInfo: [String : Any] { get { fatalError() } }
}

open class DateComponentsFormatter: NSObject {
}

open class DateFormatter: NSObject {
}

open class DateIntervalFormatter: NSObject {
}

public protocol DecodableAttributedStringKey: AttributedStringKey {
    static func decode(from decoder: any Decoder) throws -> Self.Value
}
public extension DecodableAttributedStringKey {
    public static func decode(from decoder: any Decoder) throws -> Self.Value { fatalError() }
}

public protocol DecodableWithConfiguration {
    associatedtype DecodingConfiguration
    init(from decoder: any Decoder, configuration: Self.DecodingConfiguration) throws
}
public extension DecodableWithConfiguration {
    public init(from decoder: any Decoder, configuration: Self.DecodingConfiguration) throws { fatalError() }
}

public protocol DecodingConfigurationProviding {
    associatedtype DecodingConfiguration
    static var decodingConfiguration: Self.DecodingConfiguration { get }
}
public extension DecodingConfigurationProviding {
    public static var decodingConfiguration: Self.DecodingConfiguration { fatalError() }
}

public enum DescriptiveNumberFormatConfiguration {
}

open class DistributedNotificationCenter: NSObject {
}

public protocol EncodableAttributedStringKey: AttributedStringKey {
    static func encode(_ value: Self.Value, to encoder: any Encoder) throws
}
public extension EncodableAttributedStringKey {
    public static func encode(_ value: Self.Value, to encoder: any Encoder) throws { fatalError() }
}

public protocol EncodableWithConfiguration {
    associatedtype EncodingConfiguration
    func encode(to encoder: any Encoder, configuration: Self.EncodingConfiguration) throws
}
public extension EncodableWithConfiguration {
    public func encode(to encoder: any Encoder, configuration: Self.EncodingConfiguration) throws { fatalError() }
}

public protocol EncodingConfigurationProviding {
    associatedtype EncodingConfiguration
    static var encodingConfiguration: Self.EncodingConfiguration { get }
}
public extension EncodingConfigurationProviding {
    public static var encodingConfiguration: Self.EncodingConfiguration { fatalError() }
}

open class EnergyFormatter: NSObject {
}

public typealias ErrorPointer = NSErrorPointer

public struct ErrorUserInfoKey: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
}

public struct Expression<each Input, Output>: Codable {
}

public struct FileAttributeKey: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public init(_ rawValue: String) { self.rawValue = rawValue }
}

public struct FileAttributeType: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
}

open class FileHandle: NSObject {
}

open class FileManager: NSObject {
}

public protocol FileManagerDelegate: NSObjectProtocol {
    func fileManager(_ fileManager: FileManager, shouldCopyItemAt srcURL: URL, to dstURL: URL) -> Bool
    func fileManager(_ fileManager: FileManager, shouldCopyItemAtPath srcPath: String, toPath dstPath: String) -> Bool
    func fileManager(_ fileManager: FileManager, shouldLinkItemAt srcURL: URL, to dstURL: URL) -> Bool
    func fileManager(_ fileManager: FileManager, shouldLinkItemAtPath srcPath: String, toPath dstPath: String) -> Bool
    func fileManager(_ fileManager: FileManager, shouldMoveItemAt srcURL: URL, to dstURL: URL) -> Bool
    func fileManager(_ fileManager: FileManager, shouldMoveItemAtPath srcPath: String, toPath dstPath: String) -> Bool
    func fileManager(_ fileManager: FileManager, shouldProceedAfterError error: any Error, copyingItemAt srcURL: URL, to dstURL: URL) -> Bool
    func fileManager(_ fileManager: FileManager, shouldProceedAfterError error: any Error, copyingItemAtPath srcPath: String, toPath dstPath: String) -> Bool
    func fileManager(_ fileManager: FileManager, shouldProceedAfterError error: any Error, linkingItemAt srcURL: URL, to dstURL: URL) -> Bool
    func fileManager(_ fileManager: FileManager, shouldProceedAfterError error: any Error, linkingItemAtPath srcPath: String, toPath dstPath: String) -> Bool
    func fileManager(_ fileManager: FileManager, shouldProceedAfterError error: any Error, movingItemAt srcURL: URL, to dstURL: URL) -> Bool
    func fileManager(_ fileManager: FileManager, shouldProceedAfterError error: any Error, movingItemAtPath srcPath: String, toPath dstPath: String) -> Bool
    func fileManager(_ fileManager: FileManager, shouldProceedAfterError error: any Error, removingItemAt URL: URL) -> Bool
    func fileManager(_ fileManager: FileManager, shouldProceedAfterError error: any Error, removingItemAtPath path: String) -> Bool
    func fileManager(_ fileManager: FileManager, shouldRemoveItemAt URL: URL) -> Bool
    func fileManager(_ fileManager: FileManager, shouldRemoveItemAtPath path: String) -> Bool
}
public extension FileManagerDelegate {
    public func fileManager(_ fileManager: FileManager, shouldCopyItemAt srcURL: URL, to dstURL: URL) -> Bool { fatalError() }
    public func fileManager(_ fileManager: FileManager, shouldCopyItemAtPath srcPath: String, toPath dstPath: String) -> Bool { fatalError() }
    public func fileManager(_ fileManager: FileManager, shouldLinkItemAt srcURL: URL, to dstURL: URL) -> Bool { fatalError() }
    public func fileManager(_ fileManager: FileManager, shouldLinkItemAtPath srcPath: String, toPath dstPath: String) -> Bool { fatalError() }
    public func fileManager(_ fileManager: FileManager, shouldMoveItemAt srcURL: URL, to dstURL: URL) -> Bool { fatalError() }
    public func fileManager(_ fileManager: FileManager, shouldMoveItemAtPath srcPath: String, toPath dstPath: String) -> Bool { fatalError() }
    public func fileManager(_ fileManager: FileManager, shouldProceedAfterError error: any Error, copyingItemAt srcURL: URL, to dstURL: URL) -> Bool { fatalError() }
    public func fileManager(_ fileManager: FileManager, shouldProceedAfterError error: any Error, copyingItemAtPath srcPath: String, toPath dstPath: String) -> Bool { fatalError() }
    public func fileManager(_ fileManager: FileManager, shouldProceedAfterError error: any Error, linkingItemAt srcURL: URL, to dstURL: URL) -> Bool { fatalError() }
    public func fileManager(_ fileManager: FileManager, shouldProceedAfterError error: any Error, linkingItemAtPath srcPath: String, toPath dstPath: String) -> Bool { fatalError() }
    public func fileManager(_ fileManager: FileManager, shouldProceedAfterError error: any Error, movingItemAt srcURL: URL, to dstURL: URL) -> Bool { fatalError() }
    public func fileManager(_ fileManager: FileManager, shouldProceedAfterError error: any Error, movingItemAtPath srcPath: String, toPath dstPath: String) -> Bool { fatalError() }
    public func fileManager(_ fileManager: FileManager, shouldProceedAfterError error: any Error, removingItemAt URL: URL) -> Bool { fatalError() }
    public func fileManager(_ fileManager: FileManager, shouldProceedAfterError error: any Error, removingItemAtPath path: String) -> Bool { fatalError() }
    public func fileManager(_ fileManager: FileManager, shouldRemoveItemAt URL: URL) -> Bool { fatalError() }
    public func fileManager(_ fileManager: FileManager, shouldRemoveItemAtPath path: String) -> Bool { fatalError() }
}

public struct FileProtectionType: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
}

public struct FloatingPointParseStrategy<Format>: Hashable, Codable where Format : FormatStyle, Format.FormatInput : BinaryFloatingPoint {
    public func hash(into hasher: inout Hasher) { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

public struct FormatStyleCapitalizationContext: Hashable, Codable {
    public func hash(into hasher: inout Hasher) { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

open class HTTPCookie: NSObject {
}

public struct HTTPCookiePropertyKey: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public init(_ rawValue: String) { self.rawValue = rawValue }
}

open class HTTPCookieStorage: NSObject {
}

public struct HTTPCookieStringPolicy: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
}

open class HTTPURLResponse: NSObject {
}

open class Host: NSObject {
}

public enum InflectionConcept: Hashable, Codable {
    case localizedPhrase(String)
    case termsOfAddress([TermOfAddress])
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func encode(to encoder: Encoder) throws { fatalError() }
    public init(from decoder: Decoder) throws { fatalError() }
}

public enum InflectionRule: Hashable, Codable {
    case automatic
    case explicit(Morphology)
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func encode(to encoder: Encoder) throws { fatalError() }
    public init(from decoder: Decoder) throws { fatalError() }
}

public struct InlinePresentationIntent: OptionSet, Hashable, Codable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init(_ rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
    public init(arrayLiteral elements: Self...) { fatalError() }
    public func union(_ other: Self) -> Self { fatalError() }
    public func intersection(_ other: Self) -> Self { fatalError() }
    public func symmetricDifference(_ other: Self) -> Self { fatalError() }
    public mutating func formUnion(_ other: Self) { fatalError() }
    public mutating func formIntersection(_ other: Self) { fatalError() }
    public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
    public func contains(_ member: Self) -> Bool { fatalError() }
    public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
    public mutating func remove(_ member: Self) -> Self? { fatalError() }
    public mutating func update(with newMember: Self) -> Self? { fatalError() }
    public var isEmpty: Bool { fatalError() }
}

open class InputStream: NSObject {
}

public struct IntegerParseStrategy<Format>: Hashable, Codable where Format : FormatStyle, Format.FormatInput : BinaryInteger {
    public func hash(into hasher: inout Hasher) { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

open class JSONSerialization: NSObject {
}

public struct KeyPathComparator<Compared>: Hashable {
    public func hash(into hasher: inout Hasher) { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

open class LengthFormatter: NSObject {
}

public struct ListFormatStyle<Style, Base>: Hashable, Codable where Style : FormatStyle, Base : Sequence, Style.FormatInput == Base.Element, Style.FormatOutput == String {
    public func hash(into hasher: inout Hasher) { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

open class ListFormatter: NSObject {
}

public struct LocalizedStringResource: Equatable, Codable {
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

public struct MachError: Hashable {
    public func hash(into hasher: inout Hasher) { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

public protocol MarkdownDecodableAttributedStringKey: AttributedStringKey {
    static func decodeMarkdown(from decoder: any Decoder) throws -> Self.Value
    static var markdownName: String { get }
}
public extension MarkdownDecodableAttributedStringKey {
    public static func decodeMarkdown(from decoder: any Decoder) throws -> Self.Value { fatalError() }
    public static var markdownName: String { fatalError() }
}

open class MassFormatter: NSObject {
}

public struct MeasurementFormatUnitUsage<UnitType>: Hashable, Codable where UnitType : Dimension {
    public func hash(into hasher: inout Hasher) { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

open class MeasurementFormatter: NSObject {
}

open class MessagePort: NSObject {
}

public struct Morphology: Hashable, Codable {
    public func hash(into hasher: inout Hasher) { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

public typealias MutableURLRequest = NSMutableURLRequest

open class NSAffineTransform: NSObject {
}

public struct NSAffineTransformStruct {
}

open class NSArchiver: NSObject {
}

open class NSAssertionHandler: NSObject {
}

public struct NSAttributedStringFormattingContextKey: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public init(_ rawValue: String) { self.rawValue = rawValue }
}

open class NSBackgroundActivityScheduler: NSObject {
}

public struct NSBinarySearchingOptions: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init(_ rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
    public init(arrayLiteral elements: Self...) { fatalError() }
    public func union(_ other: Self) -> Self { fatalError() }
    public func intersection(_ other: Self) -> Self { fatalError() }
    public func symmetricDifference(_ other: Self) -> Self { fatalError() }
    public mutating func formUnion(_ other: Self) { fatalError() }
    public mutating func formIntersection(_ other: Self) { fatalError() }
    public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
    public func contains(_ member: Self) -> Bool { fatalError() }
    public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
    public mutating func remove(_ member: Self) -> Self? { fatalError() }
    public mutating func update(with newMember: Self) -> Self? { fatalError() }
    public var isEmpty: Bool { fatalError() }
}

open class NSCache<KeyType, ObjectType>: NSObject where KeyType : AnyObject, ObjectType : AnyObject {
}

public protocol NSCacheDelegate: NSObjectProtocol {
    func cache(_ cache: NSCache<AnyObject, AnyObject>, willEvictObject obj: Any)
}
public extension NSCacheDelegate {
    public func cache(_ cache: NSCache<AnyObject, AnyObject>, willEvictObject obj: Any) { fatalError() }
}

open class NSClassDescription: NSObject {
}

open class NSCloneCommand: NSObject {
}

open class NSCloseCommand: NSObject {
}

public protocol NSCoding {
    func encode(with coder: NSCoder)
    init?(coder: NSCoder)
}
public extension NSCoding {
    public func encode(with coder: NSCoder) { fatalError() }
    public init?(coder: NSCoder) { fatalError() }
}

public enum NSCollectionChangeType: Int, Hashable {
    case insert
    case remove
}

open class NSConditionLock: NSObject {
}

open class NSCountCommand: NSObject {
}

open class NSCountedSet: NSObject {
}

open class NSCreateCommand: NSObject {
}

open class NSDataDetector: NSObject {
}

open class NSDateInterval: NSObject {
}

public protocol NSDecimalNumberBehaviors {
    func exceptionDuringOperation(_ operation: Selector, error: NSDecimalNumber.CalculationError, leftOperand: NSDecimalNumber, rightOperand: NSDecimalNumber?) -> NSDecimalNumber?
    func roundingMode() -> NSDecimalNumber.RoundingMode
    func scale() -> Int16
}
public extension NSDecimalNumberBehaviors {
    public func exceptionDuringOperation(_ operation: Selector, error: NSDecimalNumber.CalculationError, leftOperand: NSDecimalNumber, rightOperand: NSDecimalNumber?) -> NSDecimalNumber? { fatalError() }
    public func roundingMode() -> NSDecimalNumber.RoundingMode { fatalError() }
    public func scale() -> Int16 { fatalError() }
}

open class NSDecimalNumberHandler: NSObject {
}

open class NSDeleteCommand: NSObject {
}

public protocol NSDiscardableContent {
    func beginContentAccess() -> Bool
    func discardContentIfPossible()
    func endContentAccess()
    func isContentDiscarded() -> Bool
}
public extension NSDiscardableContent {
    public func beginContentAccess() -> Bool { fatalError() }
    public func discardContentIfPossible() { fatalError() }
    public func endContentAccess() { fatalError() }
    public func isContentDiscarded() -> Bool { fatalError() }
}

open class NSDistributedLock: NSObject {
}

public struct NSEdgeInsets {
}

public struct NSEnumerationOptions: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init(_ rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
    public init(arrayLiteral elements: Self...) { fatalError() }
    public func union(_ other: Self) -> Self { fatalError() }
    public func intersection(_ other: Self) -> Self { fatalError() }
    public func symmetricDifference(_ other: Self) -> Self { fatalError() }
    public mutating func formUnion(_ other: Self) { fatalError() }
    public mutating func formIntersection(_ other: Self) { fatalError() }
    public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
    public func contains(_ member: Self) -> Bool { fatalError() }
    public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
    public mutating func remove(_ member: Self) -> Self? { fatalError() }
    public mutating func update(with newMember: Self) -> Self? { fatalError() }
    public var isEmpty: Bool { fatalError() }
}

public typealias NSErrorDomain = NSString

public typealias NSErrorPointer = AutoreleasingUnsafeMutablePointer<NSError?>?

public struct NSExceptionName: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public init(_ rawValue: String) { self.rawValue = rawValue }
}

open class NSExistsCommand: NSObject {
}

open class NSExtensionContext: NSObject {
}

open class NSExtensionItem: NSObject {
}

public protocol NSExtensionRequestHandling: NSObjectProtocol {
    func beginRequest(with context: NSExtensionContext)
}
public extension NSExtensionRequestHandling {
    public func beginRequest(with context: NSExtensionContext) { fatalError() }
}

public protocol NSFastEnumeration {
    func countByEnumerating(with state: UnsafeMutablePointer<NSFastEnumerationState>, objects buffer: AutoreleasingUnsafeMutablePointer<AnyObject?>, count len: Int) -> Int
}
public extension NSFastEnumeration {
    public func countByEnumerating(with state: UnsafeMutablePointer<NSFastEnumerationState>, objects buffer: AutoreleasingUnsafeMutablePointer<AnyObject?>, count len: Int) -> Int { fatalError() }
}

public struct NSFastEnumerationIterator {
}

public struct NSFastEnumerationState {
}

open class NSFileAccessIntent: NSObject {
}

open class NSFileProviderService: NSObject {
}

public struct NSFileProviderServiceName: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public init(_ rawValue: String) { self.rawValue = rawValue }
}

open class NSFileSecurity: NSObject {
}

open class NSFileVersion: NSObject {
}

open class NSGetCommand: NSObject {
}

public enum NSGrammaticalCase: Int, Hashable {
    case ablative
    case accusative
    case adessive
    case allative
    case dative
    case elative
    case essive
    case genitive
    case illative
    case inessive
    case locative
    case nominative
    case notSet
    case prepositional
    case translative
}

public enum NSGrammaticalDefiniteness: Int, Hashable {
    case definite
    case indefinite
    case notSet
}

public enum NSGrammaticalDetermination: Int, Hashable {
    case dependent
    case independent
    case notSet
}

public enum NSGrammaticalGender: Int, Hashable {
    case feminine
    case masculine
    case neuter
    case notSet
}

public enum NSGrammaticalNumber: Int, Hashable {
    case notSet
    case plural
    case pluralFew
    case pluralMany
    case pluralTwo
    case singular
    case zero
}

public enum NSGrammaticalPartOfSpeech: Int, Hashable {
    case abbreviation
    case adjective
    case adposition
    case adverb
    case conjunction
    case determiner
    case interjection
    case letter
    case notSet
    case noun
    case numeral
    case particle
    case preposition
    case pronoun
    case verb
}

public enum NSGrammaticalPerson: Int, Hashable {
    case first
    case notSet
    case second
    case third
}

public enum NSGrammaticalPronounType: Int, Hashable {
    case notSet
    case personal
    case possessive
    case reflexive
}

public struct NSHashEnumerator {
}

open class NSHashTable<ObjectType>: NSObject where ObjectType : AnyObject {
}

public struct NSHashTableCallBacks {
}

public typealias NSHashTableOptions = Int

public struct NSIndexSetIterator {
}

open class NSIndexSpecifier: NSObject {
}

public struct NSItemProviderFileOptions: OptionSet, Equatable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }
    public init(_ rawValue: Int) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
    public init(arrayLiteral elements: Self...) { fatalError() }
    public func union(_ other: Self) -> Self { fatalError() }
    public func intersection(_ other: Self) -> Self { fatalError() }
    public func symmetricDifference(_ other: Self) -> Self { fatalError() }
    public mutating func formUnion(_ other: Self) { fatalError() }
    public mutating func formIntersection(_ other: Self) { fatalError() }
    public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
    public func contains(_ member: Self) -> Bool { fatalError() }
    public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
    public mutating func remove(_ member: Self) -> Self? { fatalError() }
    public mutating func update(with newMember: Self) -> Self? { fatalError() }
    public var isEmpty: Bool { fatalError() }
}

public protocol NSItemProviderReading: NSObjectProtocol {
    static func object(withItemProviderData data: Data, typeIdentifier: String) throws -> Self
    static var readableTypeIdentifiersForItemProvider: [String] { get }
}
public extension NSItemProviderReading {
    public static func object(withItemProviderData data: Data, typeIdentifier: String) throws -> Self { fatalError() }
    public static var readableTypeIdentifiersForItemProvider: [String] { fatalError() }
}

public enum NSItemProviderRepresentationVisibility: Int, Hashable {
    case all
    case group
    case ownProcess
}

public protocol NSItemProviderWriting: NSObjectProtocol {
    func itemProviderVisibilityForRepresentation(withTypeIdentifier typeIdentifier: String) -> NSItemProviderRepresentationVisibility
    func loadData(withTypeIdentifier typeIdentifier: String, forItemProviderCompletionHandler completionHandler: @escaping @Sendable (Data?, (any Error)?) -> Void) -> Progress?
    var writableTypeIdentifiersForItemProvider: [String] { get }
}
public extension NSItemProviderWriting {
    public func itemProviderVisibilityForRepresentation(withTypeIdentifier typeIdentifier: String) -> NSItemProviderRepresentationVisibility { fatalError() }
    public func loadData(withTypeIdentifier typeIdentifier: String, forItemProviderCompletionHandler completionHandler: @escaping @Sendable (Data?, (any Error)?) -> Void) -> Progress? { fatalError() }
    public var writableTypeIdentifiersForItemProvider: [String] { get { fatalError() } }
}

public enum NSKeyValueChange: UInt, Hashable {
    case insertion
    case removal
    case replacement
    case setting
}

public struct NSKeyValueChangeKey: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
}

open class NSKeyValueObservation: NSObject {
}

public struct NSKeyValueObservedChange<Value> {
}

public protocol NSKeyValueObservingCustomization: NSObjectProtocol {
    static func automaticallyNotifiesObservers(for key: AnyKeyPath) -> Bool
    static func keyPathsAffectingValue(for key: AnyKeyPath) -> Set<AnyKeyPath>
}
public extension NSKeyValueObservingCustomization {
    public static func automaticallyNotifiesObservers(for key: AnyKeyPath) -> Bool { fatalError() }
    public static func keyPathsAffectingValue(for key: AnyKeyPath) -> Set<AnyKeyPath> { fatalError() }
}

public struct NSKeyValueObservingOptions: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init(_ rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
    public init(arrayLiteral elements: Self...) { fatalError() }
    public func union(_ other: Self) -> Self { fatalError() }
    public func intersection(_ other: Self) -> Self { fatalError() }
    public func symmetricDifference(_ other: Self) -> Self { fatalError() }
    public mutating func formUnion(_ other: Self) { fatalError() }
    public mutating func formIntersection(_ other: Self) { fatalError() }
    public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
    public func contains(_ member: Self) -> Bool { fatalError() }
    public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
    public mutating func remove(_ member: Self) -> Self? { fatalError() }
    public mutating func update(with newMember: Self) -> Self? { fatalError() }
    public var isEmpty: Bool { fatalError() }
}

public struct NSKeyValueOperator: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
}

public enum NSKeyValueSetMutationKind: UInt, Hashable {
    case intersect
    case minus
    case set
    case union
}

open class NSKeyValueSharedObservers: NSObject {
}

open class NSKeyValueSharedObserversSnapshot: NSObject {
}

public struct NSLinguisticTag: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public init(_ rawValue: String) { self.rawValue = rawValue }
}

public struct NSLinguisticTagScheme: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public init(_ rawValue: String) { self.rawValue = rawValue }
}

open class NSLinguisticTagger: NSObject {
}

public enum NSLinguisticTaggerUnit: Int, Hashable {
    case document
    case paragraph
    case sentence
    case word
}

public protocol NSLocking {
    func lock()
    func unlock()
    func withLock<R>(_ body: () throws -> R) rethrows -> R
}
public extension NSLocking {
    public func lock() { fatalError() }
    public func unlock() { fatalError() }
    public func withLock<R>(_ body: () throws -> R) rethrows -> R { fatalError() }
}

open class NSLogicalTest: NSObject {
}

public protocol NSMachPortDelegate: PortDelegate {
    func handleMachMessage(_ msg: UnsafeMutableRawPointer)
}
public extension NSMachPortDelegate {
    public func handleMachMessage(_ msg: UnsafeMutableRawPointer) { fatalError() }
}

public struct NSMapEnumerator {
}

open class NSMapTable<KeyType, ObjectType>: NSObject where KeyType : AnyObject, ObjectType : AnyObject {
}

public struct NSMapTableKeyCallBacks {
}

public typealias NSMapTableOptions = Int

public struct NSMapTableValueCallBacks {
}

open class NSMetadataItem: NSObject {
}

open class NSMetadataQuery: NSObject {
}

open class NSMetadataQueryAttributeValueTuple: NSObject {
}

public protocol NSMetadataQueryDelegate: NSObjectProtocol {
    func metadataQuery(_ query: NSMetadataQuery, replacementObjectForResultObject result: NSMetadataItem) -> Any
    func metadataQuery(_ query: NSMetadataQuery, replacementValueForAttribute attrName: String, value attrValue: Any) -> Any
}
public extension NSMetadataQueryDelegate {
    public func metadataQuery(_ query: NSMetadataQuery, replacementObjectForResultObject result: NSMetadataItem) -> Any { fatalError() }
    public func metadataQuery(_ query: NSMetadataQuery, replacementValueForAttribute attrName: String, value attrValue: Any) -> Any { fatalError() }
}

open class NSMetadataQueryResultGroup: NSObject {
}

open class NSMiddleSpecifier: NSObject {
}

open class NSMoveCommand: NSObject {
}

open class NSMutableCharacterSet: NSObject {
}

public protocol NSMutableCopying {
    func mutableCopy(with zone: NSZone?) -> Any
}
public extension NSMutableCopying {
    public func mutableCopy(with zone: NSZone?) -> Any { fatalError() }
}

open class NSNameSpecifier: NSObject {
}

open class NSOrderedCollectionChange: NSObject {
}

open class NSOrderedCollectionDifference: NSObject {
}

public struct NSOrderedCollectionDifferenceCalculationOptions: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init(_ rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
    public init(arrayLiteral elements: Self...) { fatalError() }
    public func union(_ other: Self) -> Self { fatalError() }
    public func intersection(_ other: Self) -> Self { fatalError() }
    public func symmetricDifference(_ other: Self) -> Self { fatalError() }
    public mutating func formUnion(_ other: Self) { fatalError() }
    public mutating func formIntersection(_ other: Self) { fatalError() }
    public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
    public func contains(_ member: Self) -> Bool { fatalError() }
    public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
    public mutating func remove(_ member: Self) -> Self? { fatalError() }
    public mutating func update(with newMember: Self) -> Self? { fatalError() }
    public var isEmpty: Bool { fatalError() }
}

open class NSOrthography: NSObject {
}

open class NSPersonNameComponents: NSObject {
}

open class NSPointerArray: NSObject {
}

open class NSPointerFunctions: NSObject {
}

open class NSPositionalSpecifier: NSObject {
}

open class NSPropertySpecifier: NSObject {
}

open class NSProtocolChecker: NSObject {
}

open class NSProxy: NSObject {
}

open class NSPurgeableData: NSObject {
}

open class NSQuitCommand: NSObject {
}

open class NSRandomSpecifier: NSObject {
}

public typealias NSRangePointer = UnsafeMutablePointer<NSRange>

open class NSRangeSpecifier: NSObject {
}

public enum NSRectEdge: UInt, Hashable {
    case maxX
    case maxY
    case minX
    case minY
}

open class NSRelativeSpecifier: NSObject {
}

public enum NSSaveOptions: UInt, Hashable {
    case ask
    case no
    case yes
}

open class NSScriptClassDescription: NSObject {
}

open class NSScriptCoercionHandler: NSObject {
}

open class NSScriptCommand: NSObject {
}

open class NSScriptCommandDescription: NSObject {
}

open class NSScriptExecutionContext: NSObject {
}

open class NSScriptObjectSpecifier: NSObject {
}

open class NSScriptSuiteRegistry: NSObject {
}

open class NSScriptWhoseTest: NSObject {
}

public protocol NSSecureCoding: NSCoding {
    static var supportsSecureCoding: Bool { get }
}
public extension NSSecureCoding {
    public static var supportsSecureCoding: Bool { fatalError() }
}

open class NSSecureUnarchiveFromDataTransformer: NSObject {
}

open class NSSetCommand: NSObject {
}

public struct NSSortOptions: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init(_ rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
    public init(arrayLiteral elements: Self...) { fatalError() }
    public func union(_ other: Self) -> Self { fatalError() }
    public func intersection(_ other: Self) -> Self { fatalError() }
    public func symmetricDifference(_ other: Self) -> Self { fatalError() }
    public mutating func formUnion(_ other: Self) { fatalError() }
    public mutating func formIntersection(_ other: Self) { fatalError() }
    public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
    public func contains(_ member: Self) -> Bool { fatalError() }
    public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
    public mutating func remove(_ member: Self) -> Self? { fatalError() }
    public mutating func update(with newMember: Self) -> Self? { fatalError() }
    public var isEmpty: Bool { fatalError() }
}

open class NSSpecifierTest: NSObject {
}

open class NSSpellServer: NSObject {
}

public protocol NSSpellServerDelegate: NSObjectProtocol {
    func spellServer(_ sender: NSSpellServer, check stringToCheck: String, offset: Int, types checkingTypes: NSTextCheckingTypes, options: [String : Any]?, orthography: NSOrthography?, wordCount: UnsafeMutablePointer<Int>) -> [NSTextCheckingResult]?
    func spellServer(_ sender: NSSpellServer, checkGrammarIn stringToCheck: String, language: String?, details: AutoreleasingUnsafeMutablePointer<NSArray?>?) -> NSRange
    func spellServer(_ sender: NSSpellServer, didForgetWord word: String, inLanguage language: String)
    func spellServer(_ sender: NSSpellServer, didLearnWord word: String, inLanguage language: String)
    func spellServer(_ sender: NSSpellServer, findMisspelledWordIn stringToCheck: String, language: String, wordCount: UnsafeMutablePointer<Int>, countOnly: Bool) -> NSRange
    func spellServer(_ sender: NSSpellServer, recordResponse response: Int, toCorrection correction: String, forWord word: String, language: String)
    func spellServer(_ sender: NSSpellServer, suggestCompletionsForPartialWordRange range: NSRange, in string: String, language: String) -> [String]?
    func spellServer(_ sender: NSSpellServer, suggestGuessesForWord word: String, inLanguage language: String) -> [String]?
}
public extension NSSpellServerDelegate {
    public func spellServer(_ sender: NSSpellServer, check stringToCheck: String, offset: Int, types checkingTypes: NSTextCheckingTypes, options: [String : Any]?, orthography: NSOrthography?, wordCount: UnsafeMutablePointer<Int>) -> [NSTextCheckingResult]? { fatalError() }
    public func spellServer(_ sender: NSSpellServer, checkGrammarIn stringToCheck: String, language: String?, details: AutoreleasingUnsafeMutablePointer<NSArray?>?) -> NSRange { fatalError() }
    public func spellServer(_ sender: NSSpellServer, didForgetWord word: String, inLanguage language: String) { fatalError() }
    public func spellServer(_ sender: NSSpellServer, didLearnWord word: String, inLanguage language: String) { fatalError() }
    public func spellServer(_ sender: NSSpellServer, findMisspelledWordIn stringToCheck: String, language: String, wordCount: UnsafeMutablePointer<Int>, countOnly: Bool) -> NSRange { fatalError() }
    public func spellServer(_ sender: NSSpellServer, recordResponse response: Int, toCorrection correction: String, forWord word: String, language: String) { fatalError() }
    public func spellServer(_ sender: NSSpellServer, suggestCompletionsForPartialWordRange range: NSRange, in string: String, language: String) -> [String]? { fatalError() }
    public func spellServer(_ sender: NSSpellServer, suggestGuessesForWord word: String, inLanguage language: String) -> [String]? { fatalError() }
}

public struct NSSwappedDouble {
}

public struct NSSwappedFloat {
}

public struct NSTextCheckingKey: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public init(_ rawValue: String) { self.rawValue = rawValue }
}

public typealias NSTextCheckingTypes = UInt64

open class NSURLConnection: NSObject {
}

public protocol NSURLConnectionDataDelegate: NSURLConnectionDelegate {
    func connection(_ connection: NSURLConnection, didReceive data: Data)
    func connection(_ connection: NSURLConnection, didSendBodyData bytesWritten: Int, totalBytesWritten: Int, totalBytesExpectedToWrite: Int)
    func connection(_ connection: NSURLConnection, needNewBodyStream request: URLRequest) -> InputStream?
    func connection(_ connection: NSURLConnection, willCacheResponse cachedResponse: CachedURLResponse) -> CachedURLResponse?
    func connection(_ connection: NSURLConnection, willSend request: URLRequest, redirectResponse response: URLResponse?) -> URLRequest?
    func connectionDidFinishLoading(_ connection: NSURLConnection)
}
public extension NSURLConnectionDataDelegate {
    public func connection(_ connection: NSURLConnection, didReceive data: Data) { fatalError() }
    public func connection(_ connection: NSURLConnection, didSendBodyData bytesWritten: Int, totalBytesWritten: Int, totalBytesExpectedToWrite: Int) { fatalError() }
    public func connection(_ connection: NSURLConnection, needNewBodyStream request: URLRequest) -> InputStream? { fatalError() }
    public func connection(_ connection: NSURLConnection, willCacheResponse cachedResponse: CachedURLResponse) -> CachedURLResponse? { fatalError() }
    public func connection(_ connection: NSURLConnection, willSend request: URLRequest, redirectResponse response: URLResponse?) -> URLRequest? { fatalError() }
    public func connectionDidFinishLoading(_ connection: NSURLConnection) { fatalError() }
}

public protocol NSURLConnectionDelegate: NSObjectProtocol {
    func connection(_ connection: NSURLConnection, canAuthenticateAgainstProtectionSpace protectionSpace: URLProtectionSpace) -> Bool
    func connection(_ connection: NSURLConnection, didCancel challenge: URLAuthenticationChallenge)
    func connection(_ connection: NSURLConnection, didFailWithError error: any Error)
    func connection(_ connection: NSURLConnection, didReceive challenge: URLAuthenticationChallenge)
    func connection(_ connection: NSURLConnection, willSendRequestFor challenge: URLAuthenticationChallenge)
    func connectionShouldUseCredentialStorage(_ connection: NSURLConnection) -> Bool
}
public extension NSURLConnectionDelegate {
    public func connection(_ connection: NSURLConnection, canAuthenticateAgainstProtectionSpace protectionSpace: URLProtectionSpace) -> Bool { fatalError() }
    public func connection(_ connection: NSURLConnection, didCancel challenge: URLAuthenticationChallenge) { fatalError() }
    public func connection(_ connection: NSURLConnection, didFailWithError error: any Error) { fatalError() }
    public func connection(_ connection: NSURLConnection, didReceive challenge: URLAuthenticationChallenge) { fatalError() }
    public func connection(_ connection: NSURLConnection, willSendRequestFor challenge: URLAuthenticationChallenge) { fatalError() }
    public func connectionShouldUseCredentialStorage(_ connection: NSURLConnection) -> Bool { fatalError() }
}

public protocol NSURLConnectionDownloadDelegate: NSURLConnectionDelegate {
    func connection(_ connection: NSURLConnection, didWriteData bytesWritten: Int64, totalBytesWritten: Int64, expectedTotalBytes: Int64)
    func connectionDidFinishDownloading(_ connection: NSURLConnection, destinationURL: URL)
    func connectionDidResumeDownloading(_ connection: NSURLConnection, totalBytesWritten: Int64, expectedTotalBytes: Int64)
}
public extension NSURLConnectionDownloadDelegate {
    public func connection(_ connection: NSURLConnection, didWriteData bytesWritten: Int64, totalBytesWritten: Int64, expectedTotalBytes: Int64) { fatalError() }
    public func connectionDidFinishDownloading(_ connection: NSURLConnection, destinationURL: URL) { fatalError() }
    public func connectionDidResumeDownloading(_ connection: NSURLConnection, totalBytesWritten: Int64, expectedTotalBytes: Int64) { fatalError() }
}

open class NSURLDownload: NSObject {
}

public protocol NSURLDownloadDelegate: NSObjectProtocol {
    func download(_ connection: NSURLDownload, canAuthenticateAgainstProtectionSpace protectionSpace: URLProtectionSpace) -> Bool
    func download(_ download: NSURLDownload, decideDestinationWithSuggestedFilename filename: String)
    func download(_ download: NSURLDownload, didCancel challenge: URLAuthenticationChallenge)
    func download(_ download: NSURLDownload, didCreateDestination path: String)
    func download(_ download: NSURLDownload, didFailWithError error: any Error)
    func download(_ download: NSURLDownload, didReceive response: URLResponse)
    func download(_ download: NSURLDownload, didReceiveDataOfLength length: Int)
    func download(_ download: NSURLDownload, shouldDecodeSourceDataOfMIMEType encodingType: String) -> Bool
    func download(_ download: NSURLDownload, willResumeWith response: URLResponse, fromByte startingByte: Int64)
    func download(_ download: NSURLDownload, willSend request: URLRequest, redirectResponse: URLResponse?) -> URLRequest?
    func downloadDidBegin(_ download: NSURLDownload)
    func downloadDidFinish(_ download: NSURLDownload)
    func downloadShouldUseCredentialStorage(_ download: NSURLDownload) -> Bool
}
public extension NSURLDownloadDelegate {
    public func download(_ connection: NSURLDownload, canAuthenticateAgainstProtectionSpace protectionSpace: URLProtectionSpace) -> Bool { fatalError() }
    public func download(_ download: NSURLDownload, decideDestinationWithSuggestedFilename filename: String) { fatalError() }
    public func download(_ download: NSURLDownload, didCancel challenge: URLAuthenticationChallenge) { fatalError() }
    public func download(_ download: NSURLDownload, didCreateDestination path: String) { fatalError() }
    public func download(_ download: NSURLDownload, didFailWithError error: any Error) { fatalError() }
    public func download(_ download: NSURLDownload, didReceive response: URLResponse) { fatalError() }
    public func download(_ download: NSURLDownload, didReceiveDataOfLength length: Int) { fatalError() }
    public func download(_ download: NSURLDownload, shouldDecodeSourceDataOfMIMEType encodingType: String) -> Bool { fatalError() }
    public func download(_ download: NSURLDownload, willResumeWith response: URLResponse, fromByte startingByte: Int64) { fatalError() }
    public func download(_ download: NSURLDownload, willSend request: URLRequest, redirectResponse: URLResponse?) -> URLRequest? { fatalError() }
    public func downloadDidBegin(_ download: NSURLDownload) { fatalError() }
    public func downloadDidFinish(_ download: NSURLDownload) { fatalError() }
    public func downloadShouldUseCredentialStorage(_ download: NSURLDownload) -> Bool { fatalError() }
}

open class NSURLHandle: NSObject {
}

open class NSUbiquitousKeyValueStore: NSObject {
}

open class NSUnarchiver: NSObject {
}

public typealias NSUncaughtExceptionHandler = (NSException) -> Void

open class NSUniqueIDSpecifier: NSObject {
}

public protocol NSUserActivityDelegate: NSObjectProtocol {
    func userActivity(_ userActivity: NSUserActivity, didReceive inputStream: InputStream, outputStream: OutputStream)
    func userActivityWasContinued(_ userActivity: NSUserActivity)
    func userActivityWillSave(_ userActivity: NSUserActivity)
}
public extension NSUserActivityDelegate {
    public func userActivity(_ userActivity: NSUserActivity, didReceive inputStream: InputStream, outputStream: OutputStream) { fatalError() }
    public func userActivityWasContinued(_ userActivity: NSUserActivity) { fatalError() }
    public func userActivityWillSave(_ userActivity: NSUserActivity) { fatalError() }
}

public typealias NSUserActivityPersistentIdentifier = String

open class NSUserAppleScriptTask: NSObject {
}

open class NSUserAutomatorTask: NSObject {
}

open class NSUserNotification: NSObject {
}

open class NSUserNotificationAction: NSObject {
}

open class NSUserNotificationCenter: NSObject {
}

public protocol NSUserNotificationCenterDelegate: NSObjectProtocol {
    func userNotificationCenter(_ center: NSUserNotificationCenter, didActivate notification: NSUserNotification)
    func userNotificationCenter(_ center: NSUserNotificationCenter, didDeliver notification: NSUserNotification)
    func userNotificationCenter(_ center: NSUserNotificationCenter, shouldPresent notification: NSUserNotification) -> Bool
}
public extension NSUserNotificationCenterDelegate {
    public func userNotificationCenter(_ center: NSUserNotificationCenter, didActivate notification: NSUserNotification) { fatalError() }
    public func userNotificationCenter(_ center: NSUserNotificationCenter, didDeliver notification: NSUserNotification) { fatalError() }
    public func userNotificationCenter(_ center: NSUserNotificationCenter, shouldPresent notification: NSUserNotification) -> Bool { fatalError() }
}

open class NSUserScriptTask: NSObject {
}

open class NSUserUnixTask: NSObject {
}

public struct NSValueTransformerName: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public init(_ rawValue: String) { self.rawValue = rawValue }
}

open class NSWhoseSpecifier: NSObject {
}

open class NSXPCCoder: NSObject {
}

open class NSXPCConnection: NSObject {
}

open class NSXPCInterface: NSObject {
}

open class NSXPCListener: NSObject {
}

public protocol NSXPCListenerDelegate: NSObjectProtocol {
    func listener(_ listener: NSXPCListener, shouldAcceptNewConnection newConnection: NSXPCConnection) -> Bool
}
public extension NSXPCListenerDelegate {
    public func listener(_ listener: NSXPCListener, shouldAcceptNewConnection newConnection: NSXPCConnection) -> Bool { fatalError() }
}

open class NSXPCListenerEndpoint: NSObject {
}

public protocol NSXPCProxyCreating {
    func remoteObjectProxy() -> Any
    func remoteObjectProxyWithErrorHandler(_ handler: @escaping @Sendable (any Error) -> Void) -> Any
    func synchronousRemoteObjectProxyWithErrorHandler(_ handler: @escaping (any Error) -> Void) -> Any
}
public extension NSXPCProxyCreating {
    public func remoteObjectProxy() -> Any { fatalError() }
    public func remoteObjectProxyWithErrorHandler(_ handler: @escaping @Sendable (any Error) -> Void) -> Any { fatalError() }
    public func synchronousRemoteObjectProxyWithErrorHandler(_ handler: @escaping (any Error) -> Void) -> Any { fatalError() }
}

open class NetService: NSObject {
}

open class NetServiceBrowser: NSObject {
}

public protocol NetServiceBrowserDelegate: NSObjectProtocol {
    func netServiceBrowser(_ browser: NetServiceBrowser, didFind service: NetService, moreComing: Bool)
    func netServiceBrowser(_ browser: NetServiceBrowser, didFindDomain domainString: String, moreComing: Bool)
    func netServiceBrowser(_ browser: NetServiceBrowser, didNotSearch errorDict: [String : NSNumber])
    func netServiceBrowser(_ browser: NetServiceBrowser, didRemove service: NetService, moreComing: Bool)
    func netServiceBrowser(_ browser: NetServiceBrowser, didRemoveDomain domainString: String, moreComing: Bool)
    func netServiceBrowserDidStopSearch(_ browser: NetServiceBrowser)
    func netServiceBrowserWillSearch(_ browser: NetServiceBrowser)
}
public extension NetServiceBrowserDelegate {
    public func netServiceBrowser(_ browser: NetServiceBrowser, didFind service: NetService, moreComing: Bool) { fatalError() }
    public func netServiceBrowser(_ browser: NetServiceBrowser, didFindDomain domainString: String, moreComing: Bool) { fatalError() }
    public func netServiceBrowser(_ browser: NetServiceBrowser, didNotSearch errorDict: [String : NSNumber]) { fatalError() }
    public func netServiceBrowser(_ browser: NetServiceBrowser, didRemove service: NetService, moreComing: Bool) { fatalError() }
    public func netServiceBrowser(_ browser: NetServiceBrowser, didRemoveDomain domainString: String, moreComing: Bool) { fatalError() }
    public func netServiceBrowserDidStopSearch(_ browser: NetServiceBrowser) { fatalError() }
    public func netServiceBrowserWillSearch(_ browser: NetServiceBrowser) { fatalError() }
}

public protocol NetServiceDelegate: NSObjectProtocol {
    func netService(_ sender: NetService, didAcceptConnectionWith inputStream: InputStream, outputStream: OutputStream)
    func netService(_ sender: NetService, didNotPublish errorDict: [String : NSNumber])
    func netService(_ sender: NetService, didNotResolve errorDict: [String : NSNumber])
    func netService(_ sender: NetService, didUpdateTXTRecord data: Data)
    func netServiceDidPublish(_ sender: NetService)
    func netServiceDidResolveAddress(_ sender: NetService)
    func netServiceDidStop(_ sender: NetService)
    func netServiceWillPublish(_ sender: NetService)
    func netServiceWillResolve(_ sender: NetService)
}
public extension NetServiceDelegate {
    public func netService(_ sender: NetService, didAcceptConnectionWith inputStream: InputStream, outputStream: OutputStream) { fatalError() }
    public func netService(_ sender: NetService, didNotPublish errorDict: [String : NSNumber]) { fatalError() }
    public func netService(_ sender: NetService, didNotResolve errorDict: [String : NSNumber]) { fatalError() }
    public func netService(_ sender: NetService, didUpdateTXTRecord data: Data) { fatalError() }
    public func netServiceDidPublish(_ sender: NetService) { fatalError() }
    public func netServiceDidResolveAddress(_ sender: NetService) { fatalError() }
    public func netServiceDidStop(_ sender: NetService) { fatalError() }
    public func netServiceWillPublish(_ sender: NetService) { fatalError() }
    public func netServiceWillResolve(_ sender: NetService) { fatalError() }
}

public struct Notification: Hashable {
    public func hash(into hasher: inout Hasher) { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

open class NotificationCenter: NSObject {
}

open class NotificationQueue: NSObject {
}

open class NumberFormatter: NSObject {
}

public protocol ObjectiveCConvertibleAttributedStringKey: AttributedStringKey {
    associatedtype ObjectiveCValue : NSObject
    static func objectiveCValue(for value: Self.Value) throws -> Self.ObjectiveCValue
    static func value(for object: Self.ObjectiveCValue) throws -> Self.Value
}
public extension ObjectiveCConvertibleAttributedStringKey {
    public static func objectiveCValue(for value: Self.Value) throws -> Self.ObjectiveCValue { fatalError() }
    public static func value(for object: Self.ObjectiveCValue) throws -> Self.Value { fatalError() }
}

public struct OperatingSystemVersion {
}

open class Operation: NSObject {
}

open class OperationQueue: NSObject {
}

open class OutputStream: NSObject {
}

public struct POSIXError: Hashable {
    public func hash(into hasher: inout Hasher) { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

public struct PersonNameComponents: Hashable, Codable {
    public func hash(into hasher: inout Hasher) { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

open class PersonNameComponentsFormatter: NSObject {
}

open class Pipe: NSObject {
}

open class Port: NSObject {
}

public protocol PortDelegate: NSObjectProtocol {
    func handle(_ message: PortMessage)
}
public extension PortDelegate {
    public func handle(_ message: PortMessage) { fatalError() }
}

open class PortMessage: NSObject {
}

public struct Predicate<each Input>: Codable {
}

public struct PredicateBindings {
}

public struct PredicateCodableConfiguration {
}

public protocol PredicateCodableKeyPathProviding {
    static var predicateCodableKeyPaths: [String : any PartialKeyPath<Self> & Sendable] { get }
}
public extension PredicateCodableKeyPathProviding {
    public static var predicateCodableKeyPaths: [String : any PartialKeyPath<Self> & Sendable] { fatalError() }
}

public struct PredicateError: Hashable {
    public func hash(into hasher: inout Hasher) { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

public protocol PredicateExpression<Output> {
    associatedtype Output
    func evaluate(_ bindings: PredicateBindings) throws -> Self.Output
}
public extension PredicateExpression {
    public func evaluate(_ bindings: PredicateBindings) throws -> Self.Output { fatalError() }
}

public enum PredicateExpressions {
}

public struct PresentationIntent: Hashable, Codable {
    public func hash(into hasher: inout Hasher) { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

open class ProcessInfo: NSObject {
}

open class Progress: NSObject {
}

public struct ProgressKind: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public init(_ rawValue: String) { self.rawValue = rawValue }
}

public protocol ProgressReporting: NSObjectProtocol {
    var progress: Progress { get }
}
public extension ProgressReporting {
    public var progress: Progress { get { fatalError() } }
}

public struct ProgressUserInfoKey: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public init(_ rawValue: String) { self.rawValue = rawValue }
}

open class PropertyListSerialization: NSObject {
}

public enum QualityOfService: Int, Hashable {
    case background
    case `default`
    case userInitiated
    case userInteractive
    case utility
}

public protocol RecoverableError: Error {
    func attemptRecovery(optionIndex recoveryOptionIndex: Int) -> Bool
    func attemptRecovery(optionIndex recoveryOptionIndex: Int, resultHandler handler: @escaping (Bool) -> Void)
    var recoveryOptions: [String] { get }
}
public extension RecoverableError {
    public func attemptRecovery(optionIndex recoveryOptionIndex: Int) -> Bool { fatalError() }
    public func attemptRecovery(optionIndex recoveryOptionIndex: Int, resultHandler handler: @escaping (Bool) -> Void) { fatalError() }
    public var recoveryOptions: [String] { get { fatalError() } }
}

open class RelativeDateTimeFormatter: NSObject {
}

open class Scanner: NSObject {
}

public struct ScopedAttributeContainer<S> where S : AttributeScope {
}

public typealias SocketNativeHandle = Int32

open class SocketPort: NSObject {
}

public protocol StandardPredicateExpression<Output>: PredicateExpression, Decodable, Encodable, Sendable {
}

open class Stream: NSObject {
}

public protocol StreamDelegate: NSObjectProtocol {
    func stream(_ aStream: Stream, handle eventCode: Stream.Event)
}
public extension StreamDelegate {
    public func stream(_ aStream: Stream, handle eventCode: Stream.Event) { fatalError() }
}

public struct StreamNetworkServiceTypeValue: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
}

public struct StreamSOCKSProxyConfiguration: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
}

public struct StreamSOCKSProxyVersion: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
}

public struct StreamSocketSecurityLevel: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
}

public struct StringEncodingDetectionOptionsKey: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
}

public struct StringStyle: Hashable, Codable {
    public func hash(into hasher: inout Hasher) { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

public struct StringTransform: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public init(_ rawValue: String) { self.rawValue = rawValue }
}

public struct TermOfAddress: Hashable, Codable {
    public func hash(into hasher: inout Hasher) { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

open class Thread: NSObject {
}

open class URLAuthenticationChallenge: NSObject {
}

public protocol URLAuthenticationChallengeSender: NSObjectProtocol, Sendable {
    func cancel(_ challenge: URLAuthenticationChallenge)
    func continueWithoutCredential(for challenge: URLAuthenticationChallenge)
    func performDefaultHandling(for challenge: URLAuthenticationChallenge)
    func rejectProtectionSpaceAndContinue(with challenge: URLAuthenticationChallenge)
    func use(_ credential: URLCredential, for challenge: URLAuthenticationChallenge)
}
public extension URLAuthenticationChallengeSender {
    public func cancel(_ challenge: URLAuthenticationChallenge) { fatalError() }
    public func continueWithoutCredential(for challenge: URLAuthenticationChallenge) { fatalError() }
    public func performDefaultHandling(for challenge: URLAuthenticationChallenge) { fatalError() }
    public func rejectProtectionSpaceAndContinue(with challenge: URLAuthenticationChallenge) { fatalError() }
    public func use(_ credential: URLCredential, for challenge: URLAuthenticationChallenge) { fatalError() }
}

open class URLCache: NSObject {
}

open class URLCredential: NSObject {
}

open class URLCredentialStorage: NSObject {
}

public struct URLError: Hashable {
    public func hash(into hasher: inout Hasher) { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

public struct URLFileProtection: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
}

public struct URLFileResourceType: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
}

open class URLProtectionSpace: NSObject {
}

open class URLProtocol: NSObject {
}

public protocol URLProtocolClient: NSObjectProtocol, Sendable {
    func urlProtocol(_ protocol: URLProtocol, cachedResponseIsValid cachedResponse: CachedURLResponse)
    func urlProtocol(_ protocol: URLProtocol, didCancel challenge: URLAuthenticationChallenge)
    func urlProtocol(_ protocol: URLProtocol, didFailWithError error: any Error)
    func urlProtocol(_ protocol: URLProtocol, didLoad data: Data)
    func urlProtocol(_ protocol: URLProtocol, didReceive challenge: URLAuthenticationChallenge)
    func urlProtocol(_ protocol: URLProtocol, didReceive response: URLResponse, cacheStoragePolicy policy: URLCache.StoragePolicy)
    func urlProtocol(_ protocol: URLProtocol, wasRedirectedTo request: URLRequest, redirectResponse: URLResponse)
    func urlProtocolDidFinishLoading(_ protocol: URLProtocol)
}
public extension URLProtocolClient {
    public func urlProtocol(_ protocol: URLProtocol, cachedResponseIsValid cachedResponse: CachedURLResponse) { fatalError() }
    public func urlProtocol(_ protocol: URLProtocol, didCancel challenge: URLAuthenticationChallenge) { fatalError() }
    public func urlProtocol(_ protocol: URLProtocol, didFailWithError error: any Error) { fatalError() }
    public func urlProtocol(_ protocol: URLProtocol, didLoad data: Data) { fatalError() }
    public func urlProtocol(_ protocol: URLProtocol, didReceive challenge: URLAuthenticationChallenge) { fatalError() }
    public func urlProtocol(_ protocol: URLProtocol, didReceive response: URLResponse, cacheStoragePolicy policy: URLCache.StoragePolicy) { fatalError() }
    public func urlProtocol(_ protocol: URLProtocol, wasRedirectedTo request: URLRequest, redirectResponse: URLResponse) { fatalError() }
    public func urlProtocolDidFinishLoading(_ protocol: URLProtocol) { fatalError() }
}

public struct URLRequest: Hashable {
    public func hash(into hasher: inout Hasher) { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

public struct URLResource: Hashable, Codable {
    public func hash(into hasher: inout Hasher) { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

public struct URLResourceKey: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public init(_ rawValue: String) { self.rawValue = rawValue }
}

open class URLResponse: NSObject {
}

open class URLSession: NSObject {
}

open class URLSessionConfiguration: NSObject {
}

public protocol URLSessionDataDelegate: URLSessionTaskDelegate {
    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didBecome streamTask: URLSessionStreamTask)
    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data)
    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse, completionHandler: @escaping @Sendable (URLSession.ResponseDisposition) -> Void)
    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, willCacheResponse proposedResponse: CachedURLResponse) async -> CachedURLResponse?
    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, willCacheResponse proposedResponse: CachedURLResponse, completionHandler: @escaping @Sendable (CachedURLResponse?) -> Void)
}
public extension URLSessionDataDelegate {
    public func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didBecome streamTask: URLSessionStreamTask) { fatalError() }
    public func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) { fatalError() }
    public func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse, completionHandler: @escaping @Sendable (URLSession.ResponseDisposition) -> Void) { fatalError() }
    public func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, willCacheResponse proposedResponse: CachedURLResponse) async -> CachedURLResponse? { fatalError() }
    public func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, willCacheResponse proposedResponse: CachedURLResponse, completionHandler: @escaping @Sendable (CachedURLResponse?) -> Void) { fatalError() }
}

open class URLSessionDataTask: NSObject {
}

public protocol URLSessionDelegate: NSObjectProtocol, Sendable {
    func urlSession(_ session: URLSession, didBecomeInvalidWithError error: (any Error)?)
    func urlSession(_ session: URLSession, didReceive challenge: URLAuthenticationChallenge) async -> (URLSession.AuthChallengeDisposition, URLCredential?)
    func urlSession(_ session: URLSession, didReceive challenge: URLAuthenticationChallenge, completionHandler: @escaping @Sendable (URLSession.AuthChallengeDisposition, URLCredential?) -> Void)
    func urlSessionDidFinishEvents(forBackgroundURLSession session: URLSession)
}
public extension URLSessionDelegate {
    public func urlSession(_ session: URLSession, didBecomeInvalidWithError error: (any Error)?) { fatalError() }
    public func urlSession(_ session: URLSession, didReceive challenge: URLAuthenticationChallenge) async -> (URLSession.AuthChallengeDisposition, URLCredential?) { fatalError() }
    public func urlSession(_ session: URLSession, didReceive challenge: URLAuthenticationChallenge, completionHandler: @escaping @Sendable (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) { fatalError() }
    public func urlSessionDidFinishEvents(forBackgroundURLSession session: URLSession) { fatalError() }
}

public protocol URLSessionDownloadDelegate: URLSessionTaskDelegate {
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL)
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didResumeAtOffset fileOffset: Int64, expectedTotalBytes: Int64)
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didWriteData bytesWritten: Int64, totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64)
}
public extension URLSessionDownloadDelegate {
    public func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) { fatalError() }
    public func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didResumeAtOffset fileOffset: Int64, expectedTotalBytes: Int64) { fatalError() }
    public func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didWriteData bytesWritten: Int64, totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64) { fatalError() }
}

open class URLSessionDownloadTask: NSObject {
}

public protocol URLSessionStreamDelegate: URLSessionTaskDelegate {
    func urlSession(_ session: URLSession, betterRouteDiscoveredFor streamTask: URLSessionStreamTask)
    func urlSession(_ session: URLSession, readClosedFor streamTask: URLSessionStreamTask)
    func urlSession(_ session: URLSession, streamTask: URLSessionStreamTask, didBecome inputStream: InputStream, outputStream: OutputStream)
    func urlSession(_ session: URLSession, writeClosedFor streamTask: URLSessionStreamTask)
}
public extension URLSessionStreamDelegate {
    public func urlSession(_ session: URLSession, betterRouteDiscoveredFor streamTask: URLSessionStreamTask) { fatalError() }
    public func urlSession(_ session: URLSession, readClosedFor streamTask: URLSessionStreamTask) { fatalError() }
    public func urlSession(_ session: URLSession, streamTask: URLSessionStreamTask, didBecome inputStream: InputStream, outputStream: OutputStream) { fatalError() }
    public func urlSession(_ session: URLSession, writeClosedFor streamTask: URLSessionStreamTask) { fatalError() }
}

open class URLSessionStreamTask: NSObject {
}

open class URLSessionTask: NSObject {
}

public protocol URLSessionTaskDelegate: URLSessionDelegate {
    func urlSession(_ session: URLSession, didCreateTask task: URLSessionTask)
    func urlSession(_ session: URLSession, needNewBodyStreamForTask task: URLSessionTask) async -> InputStream?
    func urlSession(_ session: URLSession, needNewBodyStreamForTask task: URLSessionTask, from offset: Int64) async -> InputStream?
    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?)
    func urlSession(_ session: URLSession, task: URLSessionTask, didFinishCollecting metrics: URLSessionTaskMetrics)
    func urlSession(_ session: URLSession, task: URLSessionTask, didReceive challenge: URLAuthenticationChallenge) async -> (URLSession.AuthChallengeDisposition, URLCredential?)
    func urlSession(_ session: URLSession, task: URLSessionTask, didReceive challenge: URLAuthenticationChallenge, completionHandler: @escaping @Sendable (URLSession.AuthChallengeDisposition, URLCredential?) -> Void)
    func urlSession(_ session: URLSession, task: URLSessionTask, didReceiveInformationalResponse response: HTTPURLResponse)
    func urlSession(_ session: URLSession, task: URLSessionTask, didSendBodyData bytesSent: Int64, totalBytesSent: Int64, totalBytesExpectedToSend: Int64)
    func urlSession(_ session: URLSession, task: URLSessionTask, needNewBodyStream completionHandler: @escaping @Sendable (InputStream?) -> Void)
    func urlSession(_ session: URLSession, task: URLSessionTask, needNewBodyStreamFrom offset: Int64, completionHandler: @escaping @Sendable (InputStream?) -> Void)
    func urlSession(_ session: URLSession, task: URLSessionTask, willBeginDelayedRequest request: URLRequest) async -> (URLSession.DelayedRequestDisposition, URLRequest?)
    func urlSession(_ session: URLSession, task: URLSessionTask, willBeginDelayedRequest request: URLRequest, completionHandler: @escaping @Sendable (URLSession.DelayedRequestDisposition, URLRequest?) -> Void)
    func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse, newRequest request: URLRequest) async -> URLRequest?
    func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse, newRequest request: URLRequest, completionHandler: @escaping @Sendable (URLRequest?) -> Void)
    func urlSession(_ session: URLSession, taskIsWaitingForConnectivity task: URLSessionTask)
}
public extension URLSessionTaskDelegate {
    public func urlSession(_ session: URLSession, didCreateTask task: URLSessionTask) { fatalError() }
    public func urlSession(_ session: URLSession, needNewBodyStreamForTask task: URLSessionTask) async -> InputStream? { fatalError() }
    public func urlSession(_ session: URLSession, needNewBodyStreamForTask task: URLSessionTask, from offset: Int64) async -> InputStream? { fatalError() }
    public func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) { fatalError() }
    public func urlSession(_ session: URLSession, task: URLSessionTask, didFinishCollecting metrics: URLSessionTaskMetrics) { fatalError() }
    public func urlSession(_ session: URLSession, task: URLSessionTask, didReceive challenge: URLAuthenticationChallenge) async -> (URLSession.AuthChallengeDisposition, URLCredential?) { fatalError() }
    public func urlSession(_ session: URLSession, task: URLSessionTask, didReceive challenge: URLAuthenticationChallenge, completionHandler: @escaping @Sendable (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) { fatalError() }
    public func urlSession(_ session: URLSession, task: URLSessionTask, didReceiveInformationalResponse response: HTTPURLResponse) { fatalError() }
    public func urlSession(_ session: URLSession, task: URLSessionTask, didSendBodyData bytesSent: Int64, totalBytesSent: Int64, totalBytesExpectedToSend: Int64) { fatalError() }
    public func urlSession(_ session: URLSession, task: URLSessionTask, needNewBodyStream completionHandler: @escaping @Sendable (InputStream?) -> Void) { fatalError() }
    public func urlSession(_ session: URLSession, task: URLSessionTask, needNewBodyStreamFrom offset: Int64, completionHandler: @escaping @Sendable (InputStream?) -> Void) { fatalError() }
    public func urlSession(_ session: URLSession, task: URLSessionTask, willBeginDelayedRequest request: URLRequest) async -> (URLSession.DelayedRequestDisposition, URLRequest?) { fatalError() }
    public func urlSession(_ session: URLSession, task: URLSessionTask, willBeginDelayedRequest request: URLRequest, completionHandler: @escaping @Sendable (URLSession.DelayedRequestDisposition, URLRequest?) -> Void) { fatalError() }
    public func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse, newRequest request: URLRequest) async -> URLRequest? { fatalError() }
    public func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse, newRequest request: URLRequest, completionHandler: @escaping @Sendable (URLRequest?) -> Void) { fatalError() }
    public func urlSession(_ session: URLSession, taskIsWaitingForConnectivity task: URLSessionTask) { fatalError() }
}

open class URLSessionTaskMetrics: NSObject {
}

open class URLSessionTaskTransactionMetrics: NSObject {
}

open class URLSessionUploadTask: NSObject {
}

public protocol URLSessionWebSocketDelegate: URLSessionTaskDelegate {
    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didCloseWith closeCode: URLSessionWebSocketTask.CloseCode, reason: Data?)
    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didOpenWithProtocol protocol: String?)
}
public extension URLSessionWebSocketDelegate {
    public func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didCloseWith closeCode: URLSessionWebSocketTask.CloseCode, reason: Data?) { fatalError() }
    public func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didOpenWithProtocol protocol: String?) { fatalError() }
}

open class URLSessionWebSocketTask: NSObject {
}

public struct URLThumbnailDictionaryItem: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public init(_ rawValue: String) { self.rawValue = rawValue }
}

public struct URLUbiquitousItemDownloadingStatus: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
}

public struct URLUbiquitousSharedItemPermissions: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
}

public struct URLUbiquitousSharedItemRole: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
}

open class UndoManager: NSObject {
}

public class UnitAcceleration: Unit {
}

public class UnitAngle: Unit {
}

public class UnitConcentrationMass: Unit {
}

open class UnitConverterLinear: NSObject {
}

public class UnitDispersion: Unit {
}

open class UnitDuration: NSObject {
}

public class UnitElectricCharge: Unit {
}

public class UnitElectricCurrent: Unit {
}

public class UnitElectricPotentialDifference: Unit {
}

public class UnitElectricResistance: Unit {
}

public class UnitEnergy: Dimension {
}

public class UnitFrequency: Unit {
}

open class UnitFuelEfficiency: NSObject {
}

public class UnitIlluminance: Unit {
}

public class UnitInformationStorage: Dimension {
}

public class UnitPower: Unit {
}

public class UnitPressure: Dimension {
}

public class UnitSpeed: Dimension {
}

open class UserDefaults: NSObject {
}

open class ValueTransformer: NSObject {
}

open class XMLDTD: NSObject {
}

open class XMLDTDNode: NSObject {
}

open class XMLDocument: NSObject {
}

open class XMLElement: NSObject {
}

open class XMLNode: NSObject {
}

open class XMLParser: NSObject {
}

public protocol XMLParserDelegate: NSObjectProtocol {
    func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?)
    func parser(_ parser: XMLParser, didEndMappingPrefix prefix: String)
    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String : String])
    func parser(_ parser: XMLParser, didStartMappingPrefix prefix: String, toURI namespaceURI: String)
    func parser(_ parser: XMLParser, foundAttributeDeclarationWithName attributeName: String, forElement elementName: String, type: String?, defaultValue: String?)
    func parser(_ parser: XMLParser, foundCDATA CDATABlock: Data)
    func parser(_ parser: XMLParser, foundCharacters string: String)
    func parser(_ parser: XMLParser, foundComment comment: String)
    func parser(_ parser: XMLParser, foundElementDeclarationWithName elementName: String, model: String)
    func parser(_ parser: XMLParser, foundExternalEntityDeclarationWithName name: String, publicID: String?, systemID: String?)
    func parser(_ parser: XMLParser, foundIgnorableWhitespace whitespaceString: String)
    func parser(_ parser: XMLParser, foundInternalEntityDeclarationWithName name: String, value: String?)
    func parser(_ parser: XMLParser, foundNotationDeclarationWithName name: String, publicID: String?, systemID: String?)
    func parser(_ parser: XMLParser, foundProcessingInstructionWithTarget target: String, data: String?)
    func parser(_ parser: XMLParser, foundUnparsedEntityDeclarationWithName name: String, publicID: String?, systemID: String?, notationName: String?)
    func parser(_ parser: XMLParser, parseErrorOccurred parseError: any Error)
    func parser(_ parser: XMLParser, resolveExternalEntityName name: String, systemID: String?) -> Data?
    func parser(_ parser: XMLParser, validationErrorOccurred validationError: any Error)
    func parserDidEndDocument(_ parser: XMLParser)
    func parserDidStartDocument(_ parser: XMLParser)
}
public extension XMLParserDelegate {
    public func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) { fatalError() }
    public func parser(_ parser: XMLParser, didEndMappingPrefix prefix: String) { fatalError() }
    public func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String : String]) { fatalError() }
    public func parser(_ parser: XMLParser, didStartMappingPrefix prefix: String, toURI namespaceURI: String) { fatalError() }
    public func parser(_ parser: XMLParser, foundAttributeDeclarationWithName attributeName: String, forElement elementName: String, type: String?, defaultValue: String?) { fatalError() }
    public func parser(_ parser: XMLParser, foundCDATA CDATABlock: Data) { fatalError() }
    public func parser(_ parser: XMLParser, foundCharacters string: String) { fatalError() }
    public func parser(_ parser: XMLParser, foundComment comment: String) { fatalError() }
    public func parser(_ parser: XMLParser, foundElementDeclarationWithName elementName: String, model: String) { fatalError() }
    public func parser(_ parser: XMLParser, foundExternalEntityDeclarationWithName name: String, publicID: String?, systemID: String?) { fatalError() }
    public func parser(_ parser: XMLParser, foundIgnorableWhitespace whitespaceString: String) { fatalError() }
    public func parser(_ parser: XMLParser, foundInternalEntityDeclarationWithName name: String, value: String?) { fatalError() }
    public func parser(_ parser: XMLParser, foundNotationDeclarationWithName name: String, publicID: String?, systemID: String?) { fatalError() }
    public func parser(_ parser: XMLParser, foundProcessingInstructionWithTarget target: String, data: String?) { fatalError() }
    public func parser(_ parser: XMLParser, foundUnparsedEntityDeclarationWithName name: String, publicID: String?, systemID: String?, notationName: String?) { fatalError() }
    public func parser(_ parser: XMLParser, parseErrorOccurred parseError: any Error) { fatalError() }
    public func parser(_ parser: XMLParser, resolveExternalEntityName name: String, systemID: String?) -> Data? { fatalError() }
    public func parser(_ parser: XMLParser, validationErrorOccurred validationError: any Error) { fatalError() }
    public func parserDidEndDocument(_ parser: XMLParser) { fatalError() }
    public func parserDidStartDocument(_ parser: XMLParser) { fatalError() }
}

public typealias unichar = UInt16

public typealias uuid_string_t = (Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8, Int8)

public typealias uuid_t = (UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8)

public extension AffineTransform {
    public typealias ReferenceType = NSAffineTransform

}

public extension AsyncCharacterSequence {
    public struct AsyncIterator {
    }

    public typealias Element = Character

}

public extension AsyncCharacterSequence.AsyncIterator {
    public typealias Element = Character

}

public extension AsyncCharacterSequence.AsyncIterator {
}

public extension AsyncLineSequence {
    public struct AsyncIterator {
    }

    public typealias Element = String

}

public extension AsyncLineSequence.AsyncIterator {
    public typealias Element = String

}

public extension AsyncLineSequence.AsyncIterator {
}

public extension AsyncUnicodeScalarSequence {
    public struct AsyncIterator {
    }

    public typealias Element = UnicodeScalar

}

public extension AsyncUnicodeScalarSequence.AsyncIterator {
    public typealias Element = UnicodeScalar

}

public extension AsyncUnicodeScalarSequence.AsyncIterator {
}

public extension AttributeContainer {
    public struct Builder<T> where T : AttributedStringKey {
    }

    public typealias DecodingConfiguration = AttributeScopeCodableConfiguration

    public typealias EncodingConfiguration = AttributeScopeCodableConfiguration

}

public extension AttributeScopes {
    public struct FoundationAttributes {
    }

}

public extension AttributeScopes.FoundationAttributes {
    public enum AgreementArgumentAttribute {
    }

    public enum AgreementConceptAttribute {
    }

    public enum AlternateDescriptionAttribute {
    }

    public enum ByteCountAttribute {
    }

    public enum DateFieldAttribute {
    }

    public typealias DecodingConfiguration = AttributeScopeCodableConfiguration

    public enum DurationFieldAttribute {
    }

    public typealias EncodingConfiguration = AttributeScopeCodableConfiguration

    public enum ImageURLAttribute {
    }

    public enum InflectionAlternativeAttribute {
    }

    public enum InflectionRuleAttribute {
    }

    public enum InlinePresentationIntentAttribute {
    }

    public enum LanguageIdentifierAttribute {
    }

    public enum LinkAttribute {
    }

    public enum LocalizedNumberFormatAttribute {
    }

    public struct LocalizedStringArgumentAttributes {
    }

    public enum MarkdownSourcePositionAttribute {
    }

    public struct MeasurementAttribute {
    }

    public enum MorphologyAttribute {
    }

    public struct NumberFormatAttributes {
    }

    public enum PersonNameComponentAttribute {
    }

    public enum PresentationIntentAttribute {
    }

    public enum ReferentConceptAttribute {
    }

    public enum ReplacementIndexAttribute {
    }

}

public extension AttributeScopes.FoundationAttributes.AgreementArgumentAttribute {
    public typealias Value = Int

}

public extension AttributeScopes.FoundationAttributes.AgreementConceptAttribute {
    public typealias Value = Int

}

public extension AttributeScopes.FoundationAttributes.AlternateDescriptionAttribute {
    public typealias Value = String

}

public extension AttributeScopes.FoundationAttributes.ByteCountAttribute {
    public enum Component: Hashable, Codable {
        case actualByteCount
        case spelledOutValue
        case unit(AttributeScopes.FoundationAttributes.ByteCountAttribute.Unit)
        case value
        public func hash(into hasher: inout Hasher) { fatalError() }
        public var hashValue: Int { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
        public func encode(to encoder: Encoder) throws { fatalError() }
        public init(from decoder: Decoder) throws { fatalError() }
    }

    public enum Unit: Hashable, Codable {
        case byte
        case eb
        case gb
        case kb
        case mb
        case pb
        case tb
        case yb
        case zb
    }

    public typealias Value = AttributeScopes.FoundationAttributes.ByteCountAttribute.Component

}

public extension AttributeScopes.FoundationAttributes.DateFieldAttribute {
    public enum Field: Hashable, Codable {
        case amPM
        case day
        case dayOfYear
        case era
        case hour
        case minute
        case month
        case quarter
        case relatedGregorianYear
        case second
        case secondFraction
        case timeZone
        case weekOfMonth
        case weekOfYear
        case weekday
        case weekdayOrdinal
        case year
    }

    public typealias Value = AttributeScopes.FoundationAttributes.DateFieldAttribute.Field

}

public extension AttributeScopes.FoundationAttributes.DurationFieldAttribute {
    public enum Field: Int, Hashable, Codable {
        case days
        case hours
        case microseconds
        case milliseconds
        case minutes
        case nanoseconds
        case seconds
        case weeks
    }

    public typealias Value = AttributeScopes.FoundationAttributes.DurationFieldAttribute.Field

}

public extension AttributeScopes.FoundationAttributes.ImageURLAttribute {
    public typealias Value = URL

}

public extension AttributeScopes.FoundationAttributes.InflectionAlternativeAttribute {
    public typealias ObjectiveCValue = NSObject

    public typealias Value = AttributedString

}

public extension AttributeScopes.FoundationAttributes.InflectionRuleAttribute {
    public typealias Value = InflectionRule

}

public extension AttributeScopes.FoundationAttributes.InlinePresentationIntentAttribute {
    public typealias ObjectiveCValue = NSNumber

    public typealias Value = InlinePresentationIntent

}

public extension AttributeScopes.FoundationAttributes.LanguageIdentifierAttribute {
    public typealias Value = String

}

public extension AttributeScopes.FoundationAttributes.LinkAttribute {
    public typealias ObjectiveCValue = NSObject

    public typealias Value = URL

}

public extension AttributeScopes.FoundationAttributes.LocalizedNumberFormatAttribute {
    public struct Value: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

}

public extension AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes {
    public enum LocalizedDateArgumentAttribute {
    }

    public enum LocalizedDateIntervalArgumentAttribute {
    }

    public enum LocalizedNumericArgumentAttribute {
    }

    public enum LocalizedURLArgumentAttribute {
    }

}

public extension AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes.LocalizedDateArgumentAttribute {
    public typealias Value = Date

}

public extension AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes.LocalizedDateIntervalArgumentAttribute {
    public typealias Value = Range<Date>

}

public extension AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes.LocalizedNumericArgumentAttribute {
    public enum Value: Hashable, Codable {
        case decimal(Decimal)
        case double(Double)
        case int(Int64)
        case uint(UInt64)
        public func hash(into hasher: inout Hasher) { fatalError() }
        public var hashValue: Int { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
        public func encode(to encoder: Encoder) throws { fatalError() }
        public init(from decoder: Decoder) throws { fatalError() }
    }

}

public extension AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes.LocalizedURLArgumentAttribute {
    public typealias Value = URL

}

public extension AttributeScopes.FoundationAttributes.MarkdownSourcePositionAttribute {
    public typealias Value = AttributedString.MarkdownSourcePosition

}

public extension AttributeScopes.FoundationAttributes.MeasurementAttribute {
    public enum Component: Int, Hashable, Codable {
        case unit
        case value
    }

    public typealias Value = AttributeScopes.FoundationAttributes.MeasurementAttribute.Component

}

public extension AttributeScopes.FoundationAttributes.MorphologyAttribute {
    public typealias Value = Morphology

}

public extension AttributeScopes.FoundationAttributes.NumberFormatAttributes {
    public typealias DecodingConfiguration = AttributeScopeCodableConfiguration

    public typealias EncodingConfiguration = AttributeScopeCodableConfiguration

    public enum NumberPartAttribute {
    }

    public enum SymbolAttribute {
    }

}

public extension AttributeScopes.FoundationAttributes.NumberFormatAttributes.NumberPartAttribute {
    public enum NumberPart: Int, Hashable, Codable {
        case fraction
        case integer
    }

    public typealias Value = AttributeScopes.FoundationAttributes.NumberFormatAttributes.NumberPartAttribute.NumberPart

}

public extension AttributeScopes.FoundationAttributes.NumberFormatAttributes.SymbolAttribute {
    public enum Symbol: Int, Hashable, Codable {
        case currency
        case decimalSeparator
        case groupingSeparator
        case percent
        case sign
    }

    public typealias Value = AttributeScopes.FoundationAttributes.NumberFormatAttributes.SymbolAttribute.Symbol

}

public extension AttributeScopes.FoundationAttributes.PersonNameComponentAttribute {
    public enum Component: String, Hashable, Codable {
        case delimiter
        case familyName
        case givenName
        case middleName
        case namePrefix
        case nameSuffix
        case nickname
    }

    public typealias ObjectiveCValue = NSString

    public typealias Value = AttributeScopes.FoundationAttributes.PersonNameComponentAttribute.Component

}

public extension AttributeScopes.FoundationAttributes.PresentationIntentAttribute {
    public typealias Value = PresentationIntent

}

public extension AttributeScopes.FoundationAttributes.ReferentConceptAttribute {
    public typealias Value = Int

}

public extension AttributeScopes.FoundationAttributes.ReplacementIndexAttribute {
    public typealias Value = Int

}

public extension AttributeScopes.FoundationAttributes {
}

public extension AttributeScopes.FoundationAttributes.AgreementArgumentAttribute {
}

public extension AttributeScopes.FoundationAttributes.AgreementConceptAttribute {
}

public extension AttributeScopes.FoundationAttributes.AlternateDescriptionAttribute {
}

public extension AttributeScopes.FoundationAttributes.ByteCountAttribute {
}

public extension AttributeScopes.FoundationAttributes.DateFieldAttribute {
}

public extension AttributeScopes.FoundationAttributes.DurationFieldAttribute {
}

public extension AttributeScopes.FoundationAttributes.ImageURLAttribute {
}

public extension AttributeScopes.FoundationAttributes.InflectionAlternativeAttribute {
}

public extension AttributeScopes.FoundationAttributes.InflectionRuleAttribute {
}

public extension AttributeScopes.FoundationAttributes.InlinePresentationIntentAttribute {
}

public extension AttributeScopes.FoundationAttributes.LanguageIdentifierAttribute {
}

public extension AttributeScopes.FoundationAttributes.LinkAttribute {
}

public extension AttributeScopes.FoundationAttributes.LocalizedNumberFormatAttribute {
}

public extension AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes {
}

public extension AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes.LocalizedDateArgumentAttribute {
}

public extension AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes.LocalizedDateIntervalArgumentAttribute {
}

public extension AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes.LocalizedNumericArgumentAttribute {
}

public extension AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes.LocalizedURLArgumentAttribute {
}

public extension AttributeScopes.FoundationAttributes.MarkdownSourcePositionAttribute {
}

public extension AttributeScopes.FoundationAttributes.MeasurementAttribute {
}

public extension AttributeScopes.FoundationAttributes.MorphologyAttribute {
}

public extension AttributeScopes.FoundationAttributes.NumberFormatAttributes {
}

public extension AttributeScopes.FoundationAttributes.NumberFormatAttributes.NumberPartAttribute {
}

public extension AttributeScopes.FoundationAttributes.NumberFormatAttributes.SymbolAttribute {
}

public extension AttributeScopes.FoundationAttributes.PersonNameComponentAttribute {
}

public extension AttributeScopes.FoundationAttributes.PresentationIntentAttribute {
}

public extension AttributeScopes.FoundationAttributes.ReferentConceptAttribute {
}

public extension AttributeScopes.FoundationAttributes.ReplacementIndexAttribute {
}

public extension AttributeScopes.FoundationAttributes.AgreementArgumentAttribute {
}

public extension AttributeScopes.FoundationAttributes.AgreementConceptAttribute {
}

public extension AttributeScopes.FoundationAttributes.AlternateDescriptionAttribute {
}

public extension AttributeScopes.FoundationAttributes.ByteCountAttribute {
}

public extension AttributeScopes.FoundationAttributes.DateFieldAttribute {
}

public extension AttributeScopes.FoundationAttributes.DurationFieldAttribute {
}

public extension AttributeScopes.FoundationAttributes.ImageURLAttribute {
}

public extension AttributeScopes.FoundationAttributes.InflectionAlternativeAttribute {
}

public extension AttributeScopes.FoundationAttributes.InflectionRuleAttribute {
}

public extension AttributeScopes.FoundationAttributes.InlinePresentationIntentAttribute {
}

public extension AttributeScopes.FoundationAttributes.LanguageIdentifierAttribute {
}

public extension AttributeScopes.FoundationAttributes.LinkAttribute {
}

public extension AttributeScopes.FoundationAttributes.LocalizedNumberFormatAttribute {
}

public extension AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes {
}

public extension AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes.LocalizedDateArgumentAttribute {
}

public extension AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes.LocalizedDateIntervalArgumentAttribute {
}

public extension AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes.LocalizedNumericArgumentAttribute {
}

public extension AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes.LocalizedURLArgumentAttribute {
}

public extension AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes.LocalizedDateArgumentAttribute {
}

public extension AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes.LocalizedDateIntervalArgumentAttribute {
}

public extension AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes.LocalizedNumericArgumentAttribute {
}

public extension AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes.LocalizedURLArgumentAttribute {
}

public extension AttributeScopes.FoundationAttributes.MarkdownSourcePositionAttribute {
}

public extension AttributeScopes.FoundationAttributes.MeasurementAttribute {
}

public extension AttributeScopes.FoundationAttributes.MorphologyAttribute {
}

public extension AttributeScopes.FoundationAttributes.NumberFormatAttributes {
}

public extension AttributeScopes.FoundationAttributes.NumberFormatAttributes.NumberPartAttribute {
}

public extension AttributeScopes.FoundationAttributes.NumberFormatAttributes.SymbolAttribute {
}

public extension AttributeScopes.FoundationAttributes.NumberFormatAttributes.NumberPartAttribute {
}

public extension AttributeScopes.FoundationAttributes.NumberFormatAttributes.SymbolAttribute {
}

public extension AttributeScopes.FoundationAttributes.PersonNameComponentAttribute {
}

public extension AttributeScopes.FoundationAttributes.PresentationIntentAttribute {
}

public extension AttributeScopes.FoundationAttributes.ReferentConceptAttribute {
}

public extension AttributeScopes.FoundationAttributes.ReplacementIndexAttribute {
}

public extension AttributedString {
    public struct AttributeInvalidationCondition: Hashable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public enum AttributeMergePolicy: Hashable {
        case keepCurrent
        case keepNew
    }

    public enum AttributeRunBoundaries: Hashable {
        case character(Character)
        case paragraph
        public func hash(into hasher: inout Hasher) { fatalError() }
        public var hashValue: Int { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct CharacterView {
    }

    public typealias DecodingConfiguration = AttributeScopeCodableConfiguration

    public typealias EncodingConfiguration = AttributeScopeCodableConfiguration

    public typealias ExtendedGraphemeClusterLiteralType = String

    public struct FormattingOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public struct Index: Comparable, Hashable {
        public var offset: Int
        public init(_ offset: Int) { self.offset = offset }
        public static func < (lhs: Self, rhs: Self) -> Bool { lhs.offset < rhs.offset }
        public static func == (lhs: Self, rhs: Self) -> Bool { lhs.offset == rhs.offset }
        public func hash(into hasher: inout Hasher) { hasher.combine(offset) }
    }

    public struct InterpolationOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public struct LocalizationOptions {
    }

    public struct MarkdownParsingOptions {
    }

    public struct MarkdownSourcePosition: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct Runs: Equatable {
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct SingleAttributeTransformer<T> where T : AttributedStringKey, T.Value : Sendable {
    }

    public typealias StringLiteralType = String

    public typealias UnicodeScalarLiteralType = String

    public struct UnicodeScalarView {
    }

}

public extension AttributedString.MarkdownParsingOptions {
    public enum FailurePolicy: Int, Hashable {
        case returnPartiallyParsedIfPossible
        case throwError
    }

    public enum InterpretedSyntax: Int, Hashable {
        case full
        case inlineOnly
        case inlineOnlyPreservingWhitespace
    }

}

public extension AttributedString.Runs {
    public struct AttributesSlice1<T> where T : AttributedStringKey, T.Value : Sendable {
    }

    public struct AttributesSlice2<T, U> where T : AttributedStringKey, U : AttributedStringKey, T.Value : Sendable, U.Value : Sendable {
    }

    public struct AttributesSlice3<T, U, V> where T : AttributedStringKey, U : AttributedStringKey, V : AttributedStringKey, T.Value : Sendable, U.Value : Sendable, V.Value : Sendable {
    }

    public struct AttributesSlice4<T, U, V, W> where T : AttributedStringKey, U : AttributedStringKey, V : AttributedStringKey, W : AttributedStringKey, T.Value : Sendable, U.Value : Sendable, V.Value : Sendable, W.Value : Sendable {
    }

    public struct AttributesSlice5<T, U, V, W, X> where T : AttributedStringKey, U : AttributedStringKey, V : AttributedStringKey, W : AttributedStringKey, X : AttributedStringKey, T.Value : Sendable, U.Value : Sendable, V.Value : Sendable, W.Value : Sendable, X.Value : Sendable {
    }

    public typealias Element = AttributedString.Runs.Run

    public struct Index: Comparable, Hashable {
        public var offset: Int
        public init(_ offset: Int) { self.offset = offset }
        public static func < (lhs: Self, rhs: Self) -> Bool { lhs.offset < rhs.offset }
        public static func == (lhs: Self, rhs: Self) -> Bool { lhs.offset == rhs.offset }
        public func hash(into hasher: inout Hasher) { hasher.combine(offset) }
    }

    public typealias Indices = DefaultIndices<AttributedString.Runs>

    public typealias Iterator = IndexingIterator<AttributedString.Runs>

    public struct Run: Equatable {
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public typealias SubSequence = Slice<AttributedString.Runs>

}

public extension AttributedString.Runs.AttributesSlice1 {
    public typealias Element = (T.Value?, Range<AttributedString.Index>)

    public typealias Index = AttributedString.Index

    public typealias Indices = DefaultIndices<AttributedString.Runs.AttributesSlice1<T>>

    public struct Iterator {
    }

    public typealias SubSequence = Slice<AttributedString.Runs.AttributesSlice1<T>>

}

public extension AttributedString.Runs.AttributesSlice1.Iterator {
    public typealias Element = AttributedString.Runs.AttributesSlice1<T>.Element

}

public extension AttributedString.Runs.AttributesSlice2 {
    public typealias Element = (T.Value?, U.Value?, Range<AttributedString.Index>)

    public typealias Index = AttributedString.Index

    public typealias Indices = DefaultIndices<AttributedString.Runs.AttributesSlice2<T, U>>

    public struct Iterator {
    }

    public typealias SubSequence = Slice<AttributedString.Runs.AttributesSlice2<T, U>>

}

public extension AttributedString.Runs.AttributesSlice2.Iterator {
    public typealias Element = AttributedString.Runs.AttributesSlice2<T, U>.Element

}

public extension AttributedString.Runs.AttributesSlice3 {
    public typealias Element = (T.Value?, U.Value?, V.Value?, Range<AttributedString.Index>)

    public typealias Index = AttributedString.Index

    public typealias Indices = DefaultIndices<AttributedString.Runs.AttributesSlice3<T, U, V>>

    public struct Iterator {
    }

    public typealias SubSequence = Slice<AttributedString.Runs.AttributesSlice3<T, U, V>>

}

public extension AttributedString.Runs.AttributesSlice3.Iterator {
    public typealias Element = AttributedString.Runs.AttributesSlice3<T, U, V>.Element

}

public extension AttributedString.Runs.AttributesSlice4 {
    public typealias Element = (T.Value?, U.Value?, V.Value?, W.Value?, Range<AttributedString.Index>)

    public typealias Index = AttributedString.Index

    public typealias Indices = DefaultIndices<AttributedString.Runs.AttributesSlice4<T, U, V, W>>

    public struct Iterator {
    }

    public typealias SubSequence = Slice<AttributedString.Runs.AttributesSlice4<T, U, V, W>>

}

public extension AttributedString.Runs.AttributesSlice4.Iterator {
    public typealias Element = AttributedString.Runs.AttributesSlice4<T, U, V, W>.Element

}

public extension AttributedString.Runs.AttributesSlice5 {
    public typealias Element = (T.Value?, U.Value?, V.Value?, W.Value?, X.Value?, Range<AttributedString.Index>)

    public typealias Index = AttributedString.Index

    public typealias Indices = DefaultIndices<AttributedString.Runs.AttributesSlice5<T, U, V, W, X>>

    public struct Iterator {
    }

    public typealias SubSequence = Slice<AttributedString.Runs.AttributesSlice5<T, U, V, W, X>>

}

public extension AttributedString.Runs.AttributesSlice5.Iterator {
    public typealias Element = AttributedString.Runs.AttributesSlice5<T, U, V, W, X>.Element

}

public extension AttributedString.Runs.Index {
    public typealias Stride = Int

}

public extension AttributedString.MarkdownParsingOptions {
}

public extension AttributedString.Runs {
}

public extension AttributedString.Runs.AttributesSlice1 {
}

public extension AttributedString.Runs.AttributesSlice1.Iterator {
}

public extension AttributedString.Runs.AttributesSlice2 {
}

public extension AttributedString.Runs.AttributesSlice2.Iterator {
}

public extension AttributedString.Runs.AttributesSlice3 {
}

public extension AttributedString.Runs.AttributesSlice3.Iterator {
}

public extension AttributedString.Runs.AttributesSlice4 {
}

public extension AttributedString.Runs.AttributesSlice4.Iterator {
}

public extension AttributedString.Runs.AttributesSlice5 {
}

public extension AttributedString.Runs.AttributesSlice5.Iterator {
}

public extension AttributedString.Runs.Index {
}

public extension AttributedString.Runs.AttributesSlice1 {
}

public extension AttributedString.Runs.AttributesSlice1.Iterator {
}

public extension AttributedString.Runs.AttributesSlice1.Iterator {
}

public extension AttributedString.Runs.AttributesSlice2 {
}

public extension AttributedString.Runs.AttributesSlice2.Iterator {
}

public extension AttributedString.Runs.AttributesSlice2.Iterator {
}

public extension AttributedString.Runs.AttributesSlice3 {
}

public extension AttributedString.Runs.AttributesSlice3.Iterator {
}

public extension AttributedString.Runs.AttributesSlice3.Iterator {
}

public extension AttributedString.Runs.AttributesSlice4 {
}

public extension AttributedString.Runs.AttributesSlice4.Iterator {
}

public extension AttributedString.Runs.AttributesSlice4.Iterator {
}

public extension AttributedString.Runs.AttributesSlice5 {
}

public extension AttributedString.Runs.AttributesSlice5.Iterator {
}

public extension AttributedString.Runs.AttributesSlice5.Iterator {
}

public extension AttributedString.Runs.Index {
}

public extension ByteCountFormatStyle {
    public struct Attributed: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public enum Style: Int, Hashable, Codable {
        case binary
        case decimal
        case file
        case memory
    }

    public struct Units: OptionSet, Hashable, Codable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

}

public extension ByteCountFormatter {
    public enum CountStyle: Int, Hashable {
        case binary
        case decimal
        case file
        case memory
    }

    public struct Units: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

}

public extension Calendar {
    public enum MatchingPolicy: Hashable, Codable {
        case nextTime
        case nextTimePreservingSmallerComponents
        case previousTimePreservingSmallerComponents
        case strict
    }

    public struct RecurrenceRule: Equatable, Codable {
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public typealias ReferenceType = NSCalendar

    public enum RepeatedTimePolicy: Hashable, Codable {
        case first
        case last
    }

    public enum SearchDirection: Hashable {
        case backward
        case forward
    }

}

public extension Calendar.RecurrenceRule {
    public struct End: Equatable, Codable {
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public enum Frequency: Int, Hashable, Codable {
        case daily
        case hourly
        case minutely
        case monthly
        case weekly
        case yearly
    }

    public struct Month: Equatable, Codable {
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public enum Weekday: Equatable, Codable {
        case every(Locale.Weekday)
        case nth(Int, Locale.Weekday)
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
        public func encode(to encoder: Encoder) throws { fatalError() }
        public init(from decoder: Decoder) throws { fatalError() }
    }

}

public extension Calendar.RecurrenceRule.Month {
    public typealias IntegerLiteralType = Int

}

public extension Calendar.RecurrenceRule {
}

public extension Calendar.RecurrenceRule.Month {
}

public extension Calendar.RecurrenceRule.Month {
}

public extension CharacterSet {
    public typealias ReferenceType = NSCharacterSet

}

public extension CurrencyFormatStyleConfiguration {
    public typealias DecimalSeparatorDisplayStrategy = NumberFormatStyleConfiguration.DecimalSeparatorDisplayStrategy

    public typealias Grouping = NumberFormatStyleConfiguration.Grouping

    public typealias Notation = NumberFormatStyleConfiguration.Notation

    public typealias Precision = NumberFormatStyleConfiguration.Precision

    public struct Presentation: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public typealias RoundingRule = NumberFormatStyleConfiguration.RoundingRule

    public struct SignDisplayStrategy: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

}

public extension Data {
    public typealias Base64DecodingOptions = NSData.Base64DecodingOptions

    public typealias Base64EncodingOptions = NSData.Base64EncodingOptions

    public enum Deallocator {
        case custom((UnsafeMutableRawPointer, Int) -> Void)
        case free
        case none
        case unmap
        case virtualMemory
    }

    public typealias ReadingOptions = NSData.ReadingOptions

    public typealias ReferenceType = NSData

    public typealias SearchOptions = NSData.SearchOptions

    public typealias WritingOptions = NSData.WritingOptions

}

public extension Date {
    public struct AnchoredRelativeFormatStyle: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct AttributedStyle: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct FormatString: Hashable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct ISO8601FormatStyle: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct IntervalFormatStyle: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct ParseStrategy: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public typealias ReferenceType = NSDate

    public struct RelativeFormatStyle: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct VerbatimFormatStyle: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

}

public extension Date.AnchoredRelativeFormatStyle {
    public typealias Field = Date.RelativeFormatStyle.Field

    public typealias Presentation = Date.RelativeFormatStyle.Presentation

    public typealias UnitsStyle = Date.RelativeFormatStyle.UnitsStyle

}

public extension Date.FormatString {
    public typealias ExtendedGraphemeClusterLiteralType = String

    public struct StringInterpolation {
    }

    public typealias StringLiteralType = String

    public typealias UnicodeScalarLiteralType = String

}

public extension Date.FormatString.StringInterpolation {
    public typealias StringLiteralType = String

}

public extension Date.ISO8601FormatStyle {
    public enum DateSeparator: String, Hashable, Codable {
        case dash
        case omitted
    }

    public enum DateTimeSeparator: String, Hashable, Codable {
        case space
        case standard
    }

    public typealias ParseInput = String

    public typealias ParseOutput = Date

    public typealias RegexOutput = Date

    public typealias Strategy = Date.ISO8601FormatStyle

    public enum TimeSeparator: String, Hashable, Codable {
        case colon
        case omitted
    }

    public enum TimeZoneSeparator: String, Hashable, Codable {
        case colon
        case omitted
    }

}

public extension Date.IntervalFormatStyle {
    public typealias DateStyle = Date.FormatStyle.DateStyle

    public typealias Symbol = Date.FormatStyle.Symbol

    public typealias TimeStyle = Date.FormatStyle.TimeStyle

}

public extension Date.ParseStrategy {
    public typealias DateStyle = Date.FormatStyle.DateStyle

    public typealias ParseInput = String

    public typealias ParseOutput = Date

    public typealias RegexOutput = Date

    public typealias TimeStyle = Date.FormatStyle.TimeStyle

}

public extension Date.RelativeFormatStyle {
    public typealias Field = Date.ComponentsFormatStyle.Field

    public struct Presentation: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct UnitsStyle: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

}

public extension Date.VerbatimFormatStyle {
    public struct Attributed: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public typealias RegexOutput = Date

    public typealias Strategy = Date.ParseStrategy

}

public extension Date.AnchoredRelativeFormatStyle {
}

public extension Date.FormatString {
}

public extension Date.FormatString.StringInterpolation {
}

public extension Date.FormatString.StringInterpolation {
}

public extension Date.FormatStyle {
    public struct Attributed: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public typealias ParseInput = String

    public typealias ParseOutput = Date

    public typealias RegexOutput = Date

    public typealias Strategy = Date.FormatStyle

    public struct Symbol: Hashable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

}

public extension Date.FormatStyle.Symbol {
    public struct CyclicYear: Hashable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct Day: Hashable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct DayOfYear: Hashable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct DayPeriod: Hashable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct Era: Hashable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct Hour: Hashable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct Minute: Hashable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct Month: Hashable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct Quarter: Hashable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct Second: Hashable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct SecondFraction: Hashable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct StandaloneMonth: Hashable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct StandaloneQuarter: Hashable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct StandaloneWeekday: Hashable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct TimeZone: Hashable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct VerbatimHour: Hashable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct Week: Hashable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct Weekday: Hashable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct Year: Hashable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct YearForWeekOfYear: Hashable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

}

public extension Date.FormatStyle.Symbol.DayPeriod {
    public enum Width: Hashable {
        case abbreviated
        case narrow
        case wide
    }

}

public extension Date.FormatStyle.Symbol.Hour {
    public struct AMPMStyle: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

}

public extension Date.FormatStyle.Symbol.TimeZone {
    public enum Width: Hashable {
        case long
        case short
    }

}

public extension Date.FormatStyle.Symbol.VerbatimHour {
    public struct Clock: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct HourCycle: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

}

public extension Date.FormatStyle.Symbol {
}

public extension Date.FormatStyle.Symbol.DayPeriod {
}

public extension Date.FormatStyle.Symbol.Hour {
}

public extension Date.FormatStyle.Symbol.TimeZone {
}

public extension Date.FormatStyle.Symbol.VerbatimHour {
}

public extension Date.FormatStyle.Symbol.DayPeriod {
}

public extension Date.FormatStyle.Symbol.Hour {
}

public extension Date.FormatStyle.Symbol.TimeZone {
}

public extension Date.FormatStyle.Symbol.VerbatimHour {
}

public extension Date.ISO8601FormatStyle {
}

public extension Date.IntervalFormatStyle {
}

public extension Date.ParseStrategy {
}

public extension Date.RelativeFormatStyle {
}

public extension Date.VerbatimFormatStyle {
}

public extension DateComponentsFormatter {
    public enum UnitsStyle: Int, Hashable {
        case abbreviated
        case brief
        case full
        case positional
        case short
        case spellOut
    }

    public struct ZeroFormattingBehavior: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

}

public extension DateFormatter {
    public enum Behavior: UInt, Hashable {
        case behavior10_0
        case behavior10_4
        case `default`
    }

    public enum Style: UInt, Hashable {
        case full
        case long
        case medium
        case none
        case short
    }

}

public extension DateInterval {
    public typealias ReferenceType = NSDateInterval

}

public extension DateIntervalFormatter {
    public enum Style: UInt, Hashable {
        case full
        case long
        case medium
        case none
        case short
    }

}

public extension Decimal {
    public typealias CalculationError = NSDecimalNumber.CalculationError

    public typealias FloatLiteralType = Double

    public struct FormatStyle: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public typealias IntegerLiteralType = Int

    public typealias RoundingMode = NSDecimalNumber.RoundingMode

}

public extension Decimal.FormatStyle {
    public struct Attributed: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public typealias Configuration = NumberFormatStyleConfiguration

    public struct Currency: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct Percent: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public typealias RegexOutput = Decimal


}

public extension Decimal.FormatStyle.Currency {
    public typealias Configuration = CurrencyFormatStyleConfiguration

    public typealias RegexOutput = Decimal


}

public extension Decimal.FormatStyle.Percent {
    public typealias Configuration = NumberFormatStyleConfiguration

    public typealias RegexOutput = Decimal


}

public extension Decimal.FormatStyle {
}

public extension Decimal.FormatStyle.Currency {
}

public extension Decimal.FormatStyle.Percent {
}

public extension Decimal.FormatStyle.Currency {
}

public extension Decimal.FormatStyle.Percent {
}

public extension DescriptiveNumberFormatConfiguration {
    public typealias CapitalizationContext = FormatStyleCapitalizationContext

    public struct Presentation: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

}

public extension DistributedNotificationCenter {
    public struct CenterType: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ rawValue: String) { self.rawValue = rawValue }
    }

    public struct Options: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public enum SuspensionBehavior: UInt, Hashable {
        case coalesce
        case deliverImmediately
        case drop
        case hold
    }

}

public extension EnergyFormatter {
    public enum Unit: Int, Hashable {
        case calorie
        case joule
        case kilocalorie
        case kilojoule
    }

}

public extension Expression {
    public typealias DecodingConfiguration = PredicateCodableConfiguration

    public typealias EncodingConfiguration = PredicateCodableConfiguration

}

public extension FileHandle {
    public struct AsyncBytes {
    }

}

public extension FileHandle.AsyncBytes {
    public struct Iterator {
    }

}

public extension FileHandle.AsyncBytes {
}

public extension FileManager {
    public struct DirectoryEnumerationOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    open class DirectoryEnumerator: NSObject {
    }

    public struct ItemReplacementOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public enum SearchPathDirectory: UInt, Hashable {
        case adminApplicationDirectory
        case allApplicationsDirectory
        case allLibrariesDirectory
        case applicationDirectory
        case applicationScriptsDirectory
        case applicationSupportDirectory
        case autosavedInformationDirectory
        case cachesDirectory
        case coreServiceDirectory
        case demoApplicationDirectory
        case desktopDirectory
        case developerApplicationDirectory
        case developerDirectory
        case documentDirectory
        case documentationDirectory
        case downloadsDirectory
        case inputMethodsDirectory
        case itemReplacementDirectory
        case libraryDirectory
        case moviesDirectory
        case musicDirectory
        case picturesDirectory
        case preferencePanesDirectory
        case printerDescriptionDirectory
        case sharedPublicDirectory
        case trashDirectory
        case userDirectory
    }

    public struct SearchPathDomainMask: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public enum URLRelationship: Int, Hashable {
        case contains
        case other
        case same
    }

    public struct UnmountOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public struct VolumeEnumerationOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

}

public extension FileWrapper {
    public struct ReadingOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public struct WritingOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

}

public extension FloatingPointFormatStyle {
    public struct Attributed: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct Currency: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct Percent: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }



}

public extension FloatingPointFormatStyle.Currency {
    public typealias Configuration = CurrencyFormatStyleConfiguration



}

public extension FloatingPointFormatStyle.Percent {
    public typealias Configuration = NumberFormatStyleConfiguration



}

public extension FloatingPointFormatStyle.Currency {
}

public extension FloatingPointFormatStyle.Percent {
}

public extension FloatingPointParseStrategy {
    public typealias ParseInput = String

    public typealias ParseOutput = Format.FormatInput

}

public extension HTTPCookie {
    public enum AcceptPolicy: UInt, Hashable {
        case always
        case never
        case onlyFromMainDocumentDomain
    }

}

public extension ISO8601DateFormatter {
    public struct Options: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

}

public extension IndexPath {
    public typealias ReferenceType = NSIndexPath

}

public extension IntegerFormatStyle {
    public struct Attributed: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public typealias Configuration = NumberFormatStyleConfiguration

    public struct Currency: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct Percent: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }



}

public extension IntegerFormatStyle.Currency {
    public typealias Configuration = CurrencyFormatStyleConfiguration



}

public extension IntegerFormatStyle.Percent {
    public typealias Configuration = NumberFormatStyleConfiguration



}

public extension IntegerFormatStyle.Currency {
}

public extension IntegerFormatStyle.Percent {
}

public extension IntegerParseStrategy {
    public typealias ParseInput = String

    public typealias ParseOutput = Format.FormatInput

}

public extension JSONDecoder {
    public enum DataDecodingStrategy {
        case base64
        case custom(@Sendable (any Decoder) throws -> Data)
        case deferredToData
    }

    public enum DateDecodingStrategy {
        case custom(@Sendable (any Decoder) throws -> Date)
        case deferredToDate
        case formatted(DateFormatter)
        case iso8601
        case millisecondsSince1970
        case secondsSince1970
    }

    public enum KeyDecodingStrategy {
        case convertFromSnakeCase
        case custom(@Sendable ([any CodingKey]) -> any CodingKey)
        case useDefaultKeys
    }

    public enum NonConformingFloatDecodingStrategy {
        case convertFromString(positiveInfinity: String, negativeInfinity: String, nan: String)
        case `throw`
    }

}

public extension JSONEncoder {
    public enum DataEncodingStrategy {
        case base64
        case custom(@Sendable (Data, any Encoder) throws -> Void)
        case deferredToData
    }

    public enum DateEncodingStrategy {
        case custom(@Sendable (Date, any Encoder) throws -> Void)
        case deferredToDate
        case formatted(DateFormatter)
        case iso8601
        case millisecondsSince1970
        case secondsSince1970
    }

    public enum KeyEncodingStrategy {
        case convertToSnakeCase
        case custom(@Sendable ([any CodingKey]) -> any CodingKey)
        case useDefaultKeys
    }

    public enum NonConformingFloatEncodingStrategy {
        case convertToString(positiveInfinity: String, negativeInfinity: String, nan: String)
        case `throw`
    }

}

public extension JSONSerialization {
    public struct ReadingOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public struct WritingOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

}

public extension LengthFormatter {
    public enum Unit: Int, Hashable {
        case centimeter
        case foot
        case inch
        case kilometer
        case meter
        case mile
        case millimeter
        case yard
    }

}

public extension ListFormatStyle {
    public enum ListType: Int, Hashable, Codable {
        case and
        case or
    }

    public enum Width: Int, Hashable, Codable {
        case narrow
        case short
        case standard
    }

}

public extension Locale {
    public struct Collation: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct Components: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct Currency: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public enum HourCycle: String, Hashable, Codable {
        case oneToTwelve
        case oneToTwentyFour
        case zeroToEleven
        case zeroToTwentyThree
    }

    public enum IdentifierType: Hashable {
        case bcp47
        case cldr
        case icu
    }

    public typealias LanguageDirection = NSLocale.LanguageDirection

    public struct MeasurementSystem: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct NumberingSystem: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public typealias ReferenceType = NSLocale

    public struct Region: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct Script: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct Subdivision: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct Variant: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public enum Weekday: String, Hashable, Codable {
        case friday
        case monday
        case saturday
        case sunday
        case thursday
        case tuesday
        case wednesday
    }

}

public extension Locale.Collation {
    public typealias ExtendedGraphemeClusterLiteralType = String

    public typealias StringLiteralType = String

    public typealias UnicodeScalarLiteralType = String

}

public extension Locale.Currency {
    public typealias ExtendedGraphemeClusterLiteralType = String

    public typealias StringLiteralType = String

    public typealias UnicodeScalarLiteralType = String

}

public extension Locale.MeasurementSystem {
    public typealias ExtendedGraphemeClusterLiteralType = String

    public typealias StringLiteralType = String

    public typealias UnicodeScalarLiteralType = String

}

public extension Locale.NumberingSystem {
    public typealias ExtendedGraphemeClusterLiteralType = String

    public typealias StringLiteralType = String

    public typealias UnicodeScalarLiteralType = String

}

public extension Locale.Region {
    public typealias ExtendedGraphemeClusterLiteralType = String

    public typealias StringLiteralType = String

    public typealias UnicodeScalarLiteralType = String

}

public extension Locale.Script {
    public typealias ExtendedGraphemeClusterLiteralType = String

    public typealias StringLiteralType = String

    public typealias UnicodeScalarLiteralType = String

}

public extension Locale.Subdivision {
    public typealias ExtendedGraphemeClusterLiteralType = String

    public typealias StringLiteralType = String

    public typealias UnicodeScalarLiteralType = String

}

public extension Locale.Variant {
    public typealias ExtendedGraphemeClusterLiteralType = String

    public typealias StringLiteralType = String

    public typealias UnicodeScalarLiteralType = String

}

public extension Locale.Collation {
}

public extension Locale.Currency {
}

public extension Locale.Language {
    public struct Components: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

}

public extension Locale.LanguageCode {
    public typealias ExtendedGraphemeClusterLiteralType = String

    public enum IdentifierType: Hashable {
        case alpha2
        case alpha3
    }

    public typealias StringLiteralType = String

    public typealias UnicodeScalarLiteralType = String

}

public extension Locale.MeasurementSystem {
}

public extension Locale.NumberingSystem {
}

public extension Locale.Region {
}

public extension Locale.Script {
}

public extension Locale.Subdivision {
}

public extension Locale.Variant {
}

public extension LocalizedStringResource {
    public enum BundleDescription {
        case atURL(URL)
        case forClass(AnyClass)
        case main
    }

    public typealias ExtendedGraphemeClusterLiteralType = String

    public typealias StringLiteralType = String

    public typealias UnicodeScalarLiteralType = String

}

public extension MachError {
    public typealias Code = MachErrorCode

}

public extension MassFormatter {
    public enum Unit: Int, Hashable {
        case gram
        case kilogram
        case ounce
        case pound
        case stone
    }

}

public extension Measurement {
    public struct AttributedStyle: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct FormatStyle: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public typealias ReferenceType = NSMeasurement

}

public extension Measurement.AttributedStyle {
    public struct ByteCount: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

}

public extension Measurement.AttributedStyle.ByteCount {
    public typealias Style = ByteCountFormatStyle.Style

    public typealias Units = ByteCountFormatStyle.Units

}

public extension Measurement.FormatStyle {
    public struct ByteCount: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct UnitWidth: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

}

public extension Measurement.FormatStyle.ByteCount {
    public typealias Style = ByteCountFormatStyle.Style

    public typealias Units = ByteCountFormatStyle.Units

}

public extension Measurement.AttributedStyle {
}

public extension Measurement.AttributedStyle.ByteCount {
}

public extension Measurement.AttributedStyle.ByteCount {
}

public extension Measurement.FormatStyle {
}

public extension Measurement.FormatStyle.ByteCount {
}

public extension Measurement.FormatStyle.ByteCount {
}

public extension MeasurementFormatter {
    public struct UnitOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

}

public extension Morphology {
    public struct CustomPronoun: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public enum Definiteness: Int, Hashable, Codable {
        case definite
        case indefinite
    }

    public enum Determination: Int, Hashable, Codable {
        case dependent
        case independent
    }

    public enum GrammaticalCase: Int, Hashable, Codable {
        case ablative
        case accusative
        case adessive
        case allative
        case dative
        case elative
        case essive
        case genitive
        case illative
        case inessive
        case locative
        case nominative
        case prepositional
        case translative
    }

    public enum GrammaticalGender: Int, Hashable, Codable {
        case feminine
        case masculine
        case neuter
    }

    public enum GrammaticalNumber: Int, Hashable, Codable {
        case plural
        case pluralFew
        case pluralMany
        case pluralTwo
        case singular
        case zero
    }

    public enum GrammaticalPerson: Int, Hashable, Codable {
        case first
        case second
        case third
    }

    public enum PartOfSpeech: Int, Hashable, Codable {
        case abbreviation
        case adjective
        case adposition
        case adverb
        case conjunction
        case determiner
        case interjection
        case letter
        case noun
        case numeral
        case particle
        case preposition
        case pronoun
        case verb
    }

    public struct Pronoun: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public enum PronounType: Int, Hashable, Codable {
        case personal
        case possessive
        case reflexive
    }

}

public extension NSAppleEventDescriptor {
    public struct SendOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

}

public extension NSAppleEventManager {
    public typealias SuspensionID = OpaquePointer

}

public extension NSAttributedString {
    public struct EnumerationOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public struct Key: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ rawValue: String) { self.rawValue = rawValue }
    }

}

public extension NSBackgroundActivityScheduler {
    public typealias CompletionHandler = @Sendable (NSBackgroundActivityScheduler.Result) -> Void

    public enum Result: Int, Hashable {
        case deferred
        case finished
    }

}

public extension NSCalendar {
    public struct Identifier: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ rawValue: String) { self.rawValue = rawValue }
    }

    public struct Options: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public struct Unit: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

}

public extension NSCoder {
    public enum DecodingFailurePolicy: Int, Hashable {
        case raiseException
        case setErrorAndReturn
    }

}

public extension NSComparisonPredicate {
    public enum Modifier: UInt, Hashable {
        case all
        case any
        case direct
    }

    public enum Operator: UInt, Hashable {
        case beginsWith
        case between
        case contains
        case customSelector
        case endsWith
        case equalTo
        case greaterThan
        case greaterThanOrEqualTo
        case `in`
        case lessThan
        case lessThanOrEqualTo
        case like
        case matches
        case notEqualTo
    }

    public struct Options: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

}

public extension NSCompoundPredicate {
    public enum LogicalType: UInt, Hashable {
        case and
        case not
        case or
    }

}

public extension NSData {
    public struct Base64DecodingOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public struct Base64EncodingOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public enum CompressionAlgorithm: Int, Hashable {
        case lz4
        case lzfse
        case lzma
        case zlib
    }

    public struct ReadingOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public struct SearchOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public struct WritingOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

}

public extension NSDecimalNumber {
    public enum CalculationError: UInt, Hashable {
        case divideByZero
        case lossOfPrecision
        case noError
        case overflow
        case underflow
    }

    public enum RoundingMode: UInt, Hashable {
        case bankers
        case down
        case plain
        case up
    }

}

public extension NSDictionary {
    open class Iterator: NSObject {
    }

}

public extension NSError {
    public typealias UserInfoKey = NSString

}

public extension NSExpression {
    public enum ExpressionType: UInt, Hashable {
        case aggregate
        case anyKey
        case block
        case conditional
        case constantValue
        case evaluatedObject
        case function
        case intersectSet
        case keyPath
        case minusSet
        case subquery
        case unionSet
        case variable
    }

}

public extension NSFileCoordinator {
    public struct ReadingOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public struct WritingOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

}

public extension NSFileVersion {
    public struct AddingOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public struct ReplacingOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

}

public extension NSItemProvider {
    public typealias CompletionHandler = @Sendable ((any NSSecureCoding)?, (any Error)?) -> Void

    public enum ErrorCode: Int, Hashable {
        case itemUnavailableError
        case unavailableCoercionError
        case unexpectedValueClassError
        case unknownError
    }

    public typealias LoadHandler = @Sendable (NSItemProvider.CompletionHandler?, AnyClass?, [AnyHashable : Any]?) -> Void

}

public extension NSKeyValueObservedChange {
    public typealias Kind = NSKeyValueChange

}

public extension NSLinguisticTagger {
    public struct Options: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

}

public extension NSLocale {
    public struct Key: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public enum LanguageDirection: UInt, Hashable {
        case bottomToTop
        case leftToRight
        case rightToLeft
        case topToBottom
        case unknown
    }

}

public extension NSMachPort {
    public struct Options: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

}

public extension NSNotification {
    public struct Name: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ rawValue: String) { self.rawValue = rawValue }
    }

}

public extension NSNumber {
    public typealias BooleanLiteralType = Bool

    public typealias FloatLiteralType = Double

    public typealias IntegerLiteralType = Int

}

public extension NSPointerFunctions {
    public struct Options: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

}

public extension NSPositionalSpecifier {
    public enum InsertionPosition: UInt, Hashable {
        case after
        case before
        case beginning
        case end
        case replace
    }

}

public extension NSRegularExpression {
    public struct MatchingFlags: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public struct MatchingOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public struct Options: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

}

public extension NSRelativeSpecifier {
    public enum RelativePosition: UInt, Hashable {
        case after
        case before
    }

}

public extension NSSpecifierTest {
    public enum TestComparisonOperation: UInt, Hashable {
        case beginsWith
        case contains
        case endsWith
        case equal
        case greaterThan
        case greaterThanOrEqual
        case lessThan
        case lessThanOrEqual
    }

}

public extension NSString {
    public struct CompareOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public struct EncodingConversionOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public struct EnumerationOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public typealias ExtendedGraphemeClusterLiteralType = StaticString

    public typealias StringLiteralType = StaticString

    public typealias UnicodeScalarLiteralType = StaticString

}

public extension NSTextCheckingResult {
    public struct CheckingType: OptionSet, Equatable {
        public let rawValue: UInt64
        public init(rawValue: UInt64) { self.rawValue = rawValue }
        public init(_ rawValue: UInt64) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

}

public extension NSTimeZone {
    public enum NameStyle: Int, Hashable {
        case daylightSaving
        case generic
        case shortDaylightSaving
        case shortGeneric
        case shortStandard
        case standard
    }

}

public extension NSURL {
    public struct BookmarkCreationOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public typealias BookmarkFileCreationOptions = Int

    public struct BookmarkResolutionOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

}

public extension NSURLHandle {
    public enum Status: UInt, Hashable {
        case loadFailed
        case loadInProgress
        case loadSucceeded
        case notLoaded
    }

}

public extension NSURLRequest {
    public enum Attribution: UInt, Hashable {
        case developer
        case user
    }

    public enum CachePolicy: UInt, Hashable {
        case reloadIgnoringLocalAndRemoteCacheData
        case reloadIgnoringLocalCacheData
        case reloadRevalidatingCacheData
        case returnCacheDataDontLoad
        case returnCacheDataElseLoad
        case useProtocolCachePolicy
    }

    public enum NetworkServiceType: UInt, Hashable {
        case avStreaming
        case background
        case callSignaling
        case `default`
        case responsiveAV
        case responsiveData
        case video
        case voice
        case voip
    }

}

public extension NSUserAppleScriptTask {
    public typealias CompletionHandler = @Sendable (NSAppleEventDescriptor?, (any Error)?) -> Void

}

public extension NSUserAutomatorTask {
    public typealias CompletionHandler = @Sendable (Any?, (any Error)?) -> Void

}

public extension NSUserNotification {
    public enum ActivationType: Int, Hashable {
        case actionButtonClicked
        case additionalActionClicked
        case contentsClicked
        case none
        case replied
    }

}

public extension NSUserScriptTask {
    public typealias CompletionHandler = @Sendable ((any Error)?) -> Void

}

public extension NSUserUnixTask {
    public typealias CompletionHandler = @Sendable ((any Error)?) -> Void

}

public extension NSWhoseSpecifier {
    public enum SubelementIdentifier: UInt, Hashable {
        case everySubelement
        case indexSubelement
        case middleSubelement
        case noSubelement
        case randomSubelement
    }

}

public extension NSXPCConnection {
    public struct Options: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

}

public extension NetService {
    public enum ErrorCode: Int, Hashable {
        case activityInProgress
        case badArgumentError
        case cancelledError
        case collisionError
        case invalidError
        case missingRequiredConfigurationError
        case notFoundError
        case timeoutError
        case unknownError
    }

    public struct Options: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

}

public extension Notification {
    public typealias Name = NSNotification.Name

    public typealias ReferenceType = NSNotification

}

public extension NotificationCenter {
    open class Notifications: NSObject {
    }

    public struct Publisher: Equatable {
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

}

public extension NotificationCenter.Notifications {
    public struct Iterator {
    }

}

public extension NotificationCenter.Notifications {
}

public extension NotificationQueue {
    public struct NotificationCoalescing: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public enum PostingStyle: UInt, Hashable {
        case asap
        case now
        case whenIdle
    }

}

public extension NumberFormatStyleConfiguration {
    public struct DecimalSeparatorDisplayStrategy: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct Grouping: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct Notation: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct Precision: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public typealias RoundingRule = FloatingPointRoundingRule

}

public extension NumberFormatter {
    public enum Behavior: UInt, Hashable {
        case behavior10_0
        case behavior10_4
        case `default`
    }

    public enum PadPosition: UInt, Hashable {
        case afterPrefix
        case afterSuffix
        case beforePrefix
        case beforeSuffix
    }

    public enum RoundingMode: UInt, Hashable {
        case ceiling
        case down
        case floor
        case halfDown
        case halfEven
        case halfUp
        case up
    }

    public enum Style: UInt, Hashable {
        case currency
        case currencyAccounting
        case currencyISOCode
        case currencyPlural
        case decimal
        case none
        case ordinal
        case percent
        case scientific
        case spellOut
    }

}

public extension Operation {
    public enum QueuePriority: Int, Hashable {
        case high
        case low
        case normal
        case veryHigh
        case veryLow
    }

}

public extension OperationQueue {
    public struct SchedulerOptions {
    }

    public struct SchedulerTimeType: Hashable, Codable, Comparable {
        public static func < (lhs: Self, rhs: Self) -> Bool { fatalError() }
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

}

public extension OperationQueue.SchedulerTimeType {
    public struct Stride: Codable, Comparable {
        public static func < (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

}

public extension OperationQueue.SchedulerTimeType.Stride {
    public typealias FloatLiteralType = TimeInterval

    public typealias IntegerLiteralType = TimeInterval

}

public extension OperationQueue.SchedulerTimeType {
}

public extension OperationQueue.SchedulerTimeType.Stride {
}

public extension OperationQueue.SchedulerTimeType.Stride {
}

public extension POSIXError {
    public typealias Code = POSIXErrorCode

}

public extension PersonNameComponents {
    public struct AttributedStyle: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct FormatStyle: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct ParseStrategy: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public typealias ReferenceType = NSPersonNameComponents

}

public extension PersonNameComponents.FormatStyle {
    public typealias Strategy = PersonNameComponents.ParseStrategy

    public enum Style: Int, Hashable, Codable {
        case abbreviated
        case long
        case medium
        case short
    }

}

public extension PersonNameComponents.ParseStrategy {
    public typealias ParseInput = String

    public typealias ParseOutput = PersonNameComponents

}

public extension PersonNameComponents.FormatStyle {
}

public extension PersonNameComponents.ParseStrategy {
}

public extension PersonNameComponentsFormatter {
    public struct Options: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public enum Style: Int, Hashable {
        case abbreviated
        case `default`
        case long
        case medium
        case short
    }

}

public extension Predicate {
    public typealias DecodingConfiguration = PredicateCodableConfiguration

    public typealias EncodingConfiguration = PredicateCodableConfiguration

}

public extension PredicateExpressions {
    public struct Arithmetic<LHS, RHS>: Codable {
    }

    public enum ArithmeticOperator: Hashable, Codable {
        case add
        case multiply
        case subtract
    }

    public struct ClosedRange<LHS, RHS>: Codable {
    }

    public struct CollectionContainsCollection<Base, Other>: Codable {
    }

    public struct CollectionIndexSubscript<Wrapped, Index>: Codable {
    }

    public struct CollectionRangeSubscript<Wrapped, Range>: Codable {
    }

    public struct Comparison<LHS, RHS>: Codable {
    }

    public enum ComparisonOperator: Hashable, Codable {
        case greaterThan
        case greaterThanOrEqual
        case lessThan
        case lessThanOrEqual
    }

    public struct Conditional<Test, If, Else>: Codable {
    }

    public struct ConditionalCast<Input, Desired>: Codable {
    }

    public struct Conjunction<LHS, RHS>: Codable {
    }

    public struct DictionaryKeyDefaultValueSubscript<Wrapped, Key, Default>: Codable {
    }

    public struct DictionaryKeySubscript<Wrapped, Key, Value>: Codable {
    }

    public struct Disjunction<LHS, RHS>: Codable {
    }

    public struct Equal<LHS, RHS>: Codable {
    }

    public struct ExpressionEvaluate<Transformation, each Input, Output>: Codable {
    }

    public struct Filter<LHS, RHS>: Codable {
    }

    public struct FloatDivision<LHS, RHS>: Codable {
    }

    public struct ForceCast<Input, Desired>: Codable {
    }

    public struct ForcedUnwrap<Inner, Wrapped>: Codable {
    }

    public struct IntDivision<LHS, RHS>: Codable {
    }

    public struct IntRemainder<LHS, RHS>: Codable {
    }

    public struct KeyPath<Root, Output>: Codable {
    }

    public struct Negation<Wrapped>: Codable {
    }

    public struct NilCoalesce<LHS, RHS>: Codable {
    }

    public struct NilLiteral<Wrapped>: Codable {
    }

    public struct NotEqual<LHS, RHS>: Codable {
    }

    public struct OptionalFlatMap<LHS, Wrapped, RHS, Result>: Codable {
    }

    public struct PredicateEvaluate<Condition, each Input>: Codable {
    }

    public struct PredicateRegex: Codable {
    }

    public struct Range<LHS, RHS>: Codable {
    }

    public struct RangeExpressionContains<RangeExpression, Element>: Codable {
    }

    public struct SequenceAllSatisfy<LHS, RHS>: Codable {
    }

    public struct SequenceContains<LHS, RHS>: Codable {
    }

    public struct SequenceContainsWhere<LHS, RHS>: Codable {
    }

    public struct SequenceMaximum<Elements>: Codable {
    }

    public struct SequenceMinimum<Elements>: Codable {
    }

    public struct SequenceStartsWith<Base, Prefix>: Codable {
    }

    public struct StringCaseInsensitiveCompare<Root, Other>: Codable {
    }

    public struct StringContainsRegex<Subject, Regex>: Codable {
    }

    public struct StringLocalizedCompare<Root, Other>: Codable {
    }

    public struct StringLocalizedStandardContains<Root, Other>: Codable {
    }

    public struct TypeCheck<Input, Desired>: Codable {
    }

    public struct UnaryMinus<Wrapped>: Codable {
    }

    public struct Value<Output>: Codable {
    }

    public struct Variable<Output>: Codable {
    }

    public struct VariableID: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

}

public extension PredicateExpressions.KeyPath {
    public enum CommonKeyPathKind: Hashable {
        case bidirectionalCollectionLast
        case collectionCount
        case collectionFirst
        case collectionIsEmpty
    }

}

public extension PredicateExpressions.PredicateRegex {
    public typealias RegexOutput = AnyRegexOutput

}

public extension PredicateExpressions.KeyPath {
}

public extension PredicateExpressions.PredicateRegex {
}

public extension PresentationIntent {
    public struct IntentType: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public enum Kind: Hashable, Codable {
        case blockQuote
        case codeBlock(languageHint: String?)
        case header(level: Int)
        case listItem(ordinal: Int)
        case orderedList
        case paragraph
        case table(columns: [PresentationIntent.TableColumn])
        case tableCell(columnIndex: Int)
        case tableHeaderRow
        case tableRow(rowIndex: Int)
        case thematicBreak
        case unorderedList
        public func hash(into hasher: inout Hasher) { fatalError() }
        public var hashValue: Int { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
        public func encode(to encoder: Encoder) throws { fatalError() }
        public init(from decoder: Decoder) throws { fatalError() }
    }

    public struct TableColumn: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

}

public extension PresentationIntent.TableColumn {
    public enum Alignment: Int, Hashable, Codable {
        case center
        case left
        case right
    }

}

public extension PresentationIntent.TableColumn {
}

public extension ProcessInfo {
    public struct ActivityOptions: OptionSet, Equatable {
        public let rawValue: UInt64
        public init(rawValue: UInt64) { self.rawValue = rawValue }
        public init(_ rawValue: UInt64) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public enum ThermalState: Int, Hashable {
        case critical
        case fair
        case nominal
        case serious
    }

}

public extension Progress {
    public struct FileOperationKind: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ rawValue: String) { self.rawValue = rawValue }
    }

    public typealias PublishingHandler = @Sendable (Progress) -> Progress.UnpublishingHandler?

    public typealias UnpublishingHandler = @Sendable () -> Void

}

public extension PropertyListDecoder {
    public typealias PropertyListFormat = PropertyListSerialization.PropertyListFormat

}

public extension PropertyListSerialization {
    public struct MutabilityOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public enum PropertyListFormat: UInt, Hashable {
        case binary
        case openStep
        case xml
    }

    public typealias ReadOptions = PropertyListSerialization.MutabilityOptions

    public typealias WriteOptions = Int

}

public extension RelativeDateTimeFormatter {
    public enum DateTimeStyle: Int, Hashable {
        case named
        case numeric
    }

    public enum UnitsStyle: Int, Hashable {
        case abbreviated
        case full
        case short
        case spellOut
    }

}

public extension Scanner {
    public enum NumberRepresentation: Hashable {
        case decimal
        case hexadecimal
    }

}

public extension Stream {
    public struct Event: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

    public struct PropertyKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ rawValue: String) { self.rawValue = rawValue }
    }

    public enum Status: UInt, Hashable {
        case atEnd
        case closed
        case error
        case notOpen
        case open
        case opening
        case reading
        case writing
    }

}

public extension TimeZone {
    public typealias NameStyle = NSTimeZone.NameStyle

    public typealias ReferenceType = NSTimeZone

}

public extension URL {
    public struct AsyncBytes {
    }

    public typealias BookmarkCreationOptions = NSURL.BookmarkCreationOptions

    public typealias BookmarkResolutionOptions = NSURL.BookmarkResolutionOptions

    public enum DirectoryHint: Hashable {
        case checkFileSystem
        case inferFromPath
        case isDirectory
        case notDirectory
    }

    public struct FormatStyle: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct ParseStrategy: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public typealias ReferenceType = NSURL

}

public extension URL.AsyncBytes {
    public struct AsyncIterator {
    }

}

public extension URL.FormatStyle {
    public enum Component: Int, Hashable, Codable {
        case fragment
        case host
        case password
        case path
        case port
        case query
        case scheme
        case user
    }

    public struct ComponentDisplayOption: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct HostDisplayOption: Hashable, Codable {
        public func hash(into hasher: inout Hasher) { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public typealias Strategy = URL.ParseStrategy

}

public extension URL.ParseStrategy {
    public enum ComponentParseStrategy<Component>: Hashable, Codable where Component : Decodable, Component : Encodable, Component : Hashable, Component : Sendable {
        case defaultValue(Component)
        case optional
        case required
        public func hash(into hasher: inout Hasher) { fatalError() }
        public var hashValue: Int { fatalError() }
        public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
        public func encode(to encoder: Encoder) throws { fatalError() }
        public init(from decoder: Decoder) throws { fatalError() }
    }

    public typealias ParseInput = String

    public typealias ParseOutput = URL

    public typealias RegexOutput = URL

}

public extension URL.AsyncBytes {
}

public extension URL.FormatStyle {
}

public extension URL.ParseStrategy {
}

public extension URLCache {
    public enum StoragePolicy: UInt, Hashable {
        case allowed
        case allowedInMemoryOnly
        case notAllowed
    }

}

public extension URLComponents {
    public typealias ReferenceType = NSURLComponents

}

public extension URLCredential {
    public enum Persistence: UInt, Hashable {
        case forSession
        case none
        case permanent
        case synchronizable
    }

}

public extension URLError {
    public enum BackgroundTaskCancelledReason: Int, Hashable {
        case backgroundUpdatesDisabled
        case insufficientSystemResources
        case userForceQuitApplication
    }

    public struct Code: RawRepresentable, Hashable {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
    }

    public enum NetworkUnavailableReason: Int, Hashable {
        case cellular
        case constrained
        case expensive
    }

}

public extension URLQueryItem {
    public typealias ReferenceType = NSURLQueryItem

}

public extension URLRequest {
    public typealias Attribution = NSURLRequest.Attribution

    public typealias CachePolicy = NSURLRequest.CachePolicy

    public typealias NetworkServiceType = NSURLRequest.NetworkServiceType

    public typealias ReferenceType = NSURLRequest

}

public extension URLSession {
    public struct AsyncBytes {
    }

    public enum AuthChallengeDisposition: Int, Hashable {
        case cancelAuthenticationChallenge
        case performDefaultHandling
        case rejectProtectionSpace
        case useCredential
    }

    public struct DataTaskPublisher {
    }

    public enum DelayedRequestDisposition: Int, Hashable {
        case cancel
        case continueLoading
        case useNewRequest
    }

    public enum ResponseDisposition: Int, Hashable {
        case allow
        case becomeDownload
        case becomeStream
        case cancel
    }

}

public extension URLSession.AsyncBytes {
    public struct Iterator {
    }

}

public extension URLSession.AsyncBytes {
}

public extension URLSessionTask {
    public enum State: Int, Hashable {
        case canceling
        case completed
        case running
        case suspended
    }

}

public extension URLSessionTaskMetrics {
    public enum DomainResolutionProtocol: Int, Hashable {
        case https
        case tcp
        case tls
        case udp
        case unknown
    }

    public enum ResourceFetchType: Int, Hashable {
        case localCache
        case networkLoad
        case serverPush
        case unknown
    }

}

public extension URLSessionWebSocketTask {
    public enum CloseCode: Int, Hashable {
        case abnormalClosure
        case goingAway
        case internalServerError
        case invalid
        case invalidFramePayloadData
        case mandatoryExtensionMissing
        case messageTooBig
        case noStatusReceived
        case normalClosure
        case policyViolation
        case protocolError
        case tlsHandshakeFailure
        case unsupportedData
    }

    public enum Message {
        case data(Data)
        case string(String)
    }

}

public extension UUID {
    public typealias ReferenceType = NSUUID

}

public extension UndoManager {
    public struct UserInfoKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ rawValue: String) { self.rawValue = rawValue }
    }

}

public extension XMLDTDNode {
    public enum DTDKind: UInt, Hashable {
        case anyDeclaration
        case cdataAttribute
        case elementDeclaration
        case emptyDeclaration
        case entitiesAttribute
        case entityAttribute
        case enumerationAttribute
        case general
        case idAttribute
        case idRefAttribute
        case idRefsAttribute
        case mixedDeclaration
        case nmTokenAttribute
        case nmTokensAttribute
        case notationAttribute
        case parameter
        case parsed
        case predefined
        case undefinedDeclaration
        case unparsed
    }

}

public extension XMLDocument {
    public enum ContentKind: UInt, Hashable {
        case html
        case text
        case xhtml
        case xml
    }

}

public extension XMLNode {
    public enum Kind: UInt, Hashable {
        case DTDKind
        case attribute
        case attributeDeclaration
        case comment
        case document
        case element
        case elementDeclaration
        case entityDeclaration
        case invalid
        case namespace
        case notationDeclaration
        case processingInstruction
        case text
    }

    public struct Options: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { fatalError() }
        public init(arrayLiteral elements: Self...) { fatalError() }
        public func union(_ other: Self) -> Self { fatalError() }
        public func intersection(_ other: Self) -> Self { fatalError() }
        public func symmetricDifference(_ other: Self) -> Self { fatalError() }
        public mutating func formUnion(_ other: Self) { fatalError() }
        public mutating func formIntersection(_ other: Self) { fatalError() }
        public mutating func formSymmetricDifference(_ other: Self) { fatalError() }
        public func contains(_ member: Self) -> Bool { fatalError() }
        public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) { fatalError() }
        public mutating func remove(_ member: Self) -> Self? { fatalError() }
        public mutating func update(with newMember: Self) -> Self? { fatalError() }
        public var isEmpty: Bool { fatalError() }
    }

}

public extension XMLParser {
    public enum ErrorCode: Int, Hashable {
        case attributeHasNoValueError
        case attributeListNotFinishedError
        case attributeListNotStartedError
        case attributeNotFinishedError
        case attributeNotStartedError
        case attributeRedefinedError
        case cdataNotFinishedError
        case characterRefAtEOFError
        case characterRefInDTDError
        case characterRefInEpilogError
        case characterRefInPrologError
        case commentContainsDoubleHyphenError
        case commentNotFinishedError
        case conditionalSectionNotFinishedError
        case conditionalSectionNotStartedError
        case delegateAbortedParseError
        case doctypeDeclNotFinishedError
        case documentStartError
        case elementContentDeclNotFinishedError
        case elementContentDeclNotStartedError
        case emptyDocumentError
        case encodingNotSupportedError
        case entityBoundaryError
        case entityIsExternalError
        case entityIsParameterError
        case entityNotFinishedError
        case entityNotStartedError
        case entityRefAtEOFError
        case entityRefInDTDError
        case entityRefInEpilogError
        case entityRefInPrologError
        case entityRefLoopError
        case entityReferenceMissingSemiError
        case entityReferenceWithoutNameError
        case entityValueRequiredError
        case equalExpectedError
        case externalStandaloneEntityError
        case externalSubsetNotFinishedError
        case extraContentError
        case gtRequiredError
        case internalError
        case invalidCharacterError
        case invalidCharacterInEntityError
        case invalidCharacterRefError
        case invalidConditionalSectionError
        case invalidDecimalCharacterRefError
        case invalidEncodingError
        case invalidEncodingNameError
        case invalidHexCharacterRefError
        case invalidURIError
        case lessThanSymbolInAttributeError
        case literalNotFinishedError
        case literalNotStartedError
        case ltRequiredError
        case ltSlashRequiredError
        case misplacedCDATAEndStringError
        case misplacedXMLDeclarationError
        case mixedContentDeclNotFinishedError
        case mixedContentDeclNotStartedError
        case nameRequiredError
        case namespaceDeclarationError
        case nmtokenRequiredError
        case noDTDError
        case notWellBalancedError
        case notationNotFinishedError
        case notationNotStartedError
        case outOfMemoryError
        case parsedEntityRefAtEOFError
        case parsedEntityRefInEpilogError
        case parsedEntityRefInInternalError
        case parsedEntityRefInInternalSubsetError
        case parsedEntityRefInPrologError
        case parsedEntityRefMissingSemiError
        case parsedEntityRefNoNameError
        case pcdataRequiredError
        case prematureDocumentEndError
        case processingInstructionNotFinishedError
        case processingInstructionNotStartedError
        case publicIdentifierRequiredError
        case separatorRequiredError
        case spaceRequiredError
        case standaloneValueError
        case stringNotClosedError
        case stringNotStartedError
        case tagNameMismatchError
        case undeclaredEntityError
        case unfinishedTagError
        case unknownEncodingError
        case unparsedEntityError
        case uriFragmentError
        case uriRequiredError
        case xmlDeclNotFinishedError
        case xmlDeclNotStartedError
    }

    public enum ExternalEntityResolvingPolicy: UInt, Hashable {
        case always
        case never
        case noNetwork
        case sameOriginOnly
    }

}

public extension AffineTransform {
    public mutating func append(_ transform: AffineTransform) { fatalError() }
    public var debugDescription: String { get { fatalError() } }
    public var description: String { get { fatalError() } }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public static var identity: AffineTransform { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(m11: Double, m12: Double, m21: Double, m22: Double, tX: Double, tY: Double) { fatalError() }
    public init(rotationByDegrees angle: Double) { fatalError() }
    public init(rotationByRadians angle: Double) { fatalError() }
    public init(scale factor: Double) { fatalError() }
    public init(scaleByX x: Double, byY y: Double) { fatalError() }
    public init(translationByX x: Double, byY y: Double) { fatalError() }
    public mutating func invert() { fatalError() }
    public func inverted() -> AffineTransform? { fatalError() }
    public var m11: Double { fatalError() }
    public var m12: Double { fatalError() }
    public var m21: Double { fatalError() }
    public var m22: Double { fatalError() }
    public mutating func prepend(_ transform: AffineTransform) { fatalError() }
    public mutating func rotate(byDegrees angle: Double) { fatalError() }
    public mutating func rotate(byRadians angle: Double) { fatalError() }
    public mutating func scale(_ scale: Double) { fatalError() }
    public mutating func scale(x: Double, y: Double) { fatalError() }
    public var tX: Double { fatalError() }
    public var tY: Double { fatalError() }
    public func transform(_ size: NSSize) -> NSSize { fatalError() }
    public mutating func translate(x: Double, y: Double) { fatalError() }
}

public extension AlignmentOptions {
    public static var alignAllEdgesInward: AlignmentOptions { fatalError() }
    public static var alignAllEdgesNearest: AlignmentOptions { fatalError() }
    public static var alignAllEdgesOutward: AlignmentOptions { fatalError() }
    public static var alignHeightInward: AlignmentOptions { fatalError() }
    public static var alignHeightNearest: AlignmentOptions { fatalError() }
    public static var alignHeightOutward: AlignmentOptions { fatalError() }
    public static var alignMaxXInward: AlignmentOptions { fatalError() }
    public static var alignMaxXNearest: AlignmentOptions { fatalError() }
    public static var alignMaxXOutward: AlignmentOptions { fatalError() }
    public static var alignMaxYInward: AlignmentOptions { fatalError() }
    public static var alignMaxYNearest: AlignmentOptions { fatalError() }
    public static var alignMaxYOutward: AlignmentOptions { fatalError() }
    public static var alignMinXInward: AlignmentOptions { fatalError() }
    public static var alignMinXNearest: AlignmentOptions { fatalError() }
    public static var alignMinXOutward: AlignmentOptions { fatalError() }
    public static var alignMinYInward: AlignmentOptions { fatalError() }
    public static var alignMinYNearest: AlignmentOptions { fatalError() }
    public static var alignMinYOutward: AlignmentOptions { fatalError() }
    public static var alignRectFlipped: AlignmentOptions { fatalError() }
    public static var alignWidthInward: AlignmentOptions { fatalError() }
    public static var alignWidthNearest: AlignmentOptions { fatalError() }
    public static var alignWidthOutward: AlignmentOptions { fatalError() }
}

public extension AsyncCharacterSequence {
    public func allSatisfy(_ predicate: (Self.Element) async throws -> Bool) async rethrows -> Bool { fatalError() }
    public func compactMap<ElementOfResult>(_ transform: @escaping @Sendable (Self.Element) async -> ElementOfResult?) -> AsyncCompactMapSequence<Self, ElementOfResult> { fatalError() }
    public func contains(_ search: Self.Element) async rethrows -> Bool { fatalError() }
    public func contains(where predicate: (Self.Element) async throws -> Bool) async rethrows -> Bool { fatalError() }
    public func filter(_ isIncluded: @escaping @Sendable (Self.Element) async -> Bool) -> AsyncFilterSequence<Self> { fatalError() }
    public func first(where predicate: (Self.Element) async throws -> Bool) async rethrows -> Self.Element? { fatalError() }
    public func makeAsyncIterator() -> AsyncCharacterSequence<Base>.AsyncIterator { fatalError() }
    public func map<Transformed>(_ transform: @escaping @Sendable (Self.Element) async -> Transformed) -> AsyncMapSequence<Self, Transformed> { fatalError() }
    public func prefix(while predicate: @escaping @Sendable (Self.Element) async -> Bool) rethrows -> AsyncPrefixWhileSequence<Self> { fatalError() }
    public func reduce<Result>(_ initialResult: Result, _ nextPartialResult: (Result, Self.Element) async throws -> Result) async rethrows -> Result { fatalError() }
    public func reduce<Result>(into initialResult: Result, _ updateAccumulatingResult: (inout Result, Self.Element) async throws -> Void) async rethrows -> Result { fatalError() }
}

public extension AsyncCharacterSequence.AsyncIterator {
    public mutating func next() async rethrows -> Character? { fatalError() }
}

public extension AsyncLineSequence {
    public func allSatisfy(_ predicate: (Self.Element) async throws -> Bool) async rethrows -> Bool { fatalError() }
    public func compactMap<ElementOfResult>(_ transform: @escaping @Sendable (Self.Element) async -> ElementOfResult?) -> AsyncCompactMapSequence<Self, ElementOfResult> { fatalError() }
    public func contains(_ search: Self.Element) async rethrows -> Bool { fatalError() }
    public func contains(where predicate: (Self.Element) async throws -> Bool) async rethrows -> Bool { fatalError() }
    public func filter(_ isIncluded: @escaping @Sendable (Self.Element) async -> Bool) -> AsyncFilterSequence<Self> { fatalError() }
    public func first(where predicate: (Self.Element) async throws -> Bool) async rethrows -> Self.Element? { fatalError() }
    public func makeAsyncIterator() -> AsyncLineSequence<Base>.AsyncIterator { fatalError() }
    public func map<Transformed>(_ transform: @escaping @Sendable (Self.Element) async -> Transformed) -> AsyncMapSequence<Self, Transformed> { fatalError() }
    public func prefix(while predicate: @escaping @Sendable (Self.Element) async -> Bool) rethrows -> AsyncPrefixWhileSequence<Self> { fatalError() }
    public func reduce<Result>(_ initialResult: Result, _ nextPartialResult: (Result, Self.Element) async throws -> Result) async rethrows -> Result { fatalError() }
    public func reduce<Result>(into initialResult: Result, _ updateAccumulatingResult: (inout Result, Self.Element) async throws -> Void) async rethrows -> Result { fatalError() }
}

public extension AsyncLineSequence.AsyncIterator {
    public mutating func next() async rethrows -> String? { fatalError() }
}

public extension AsyncUnicodeScalarSequence {
    public func allSatisfy(_ predicate: (Self.Element) async throws -> Bool) async rethrows -> Bool { fatalError() }
    public func compactMap<ElementOfResult>(_ transform: @escaping @Sendable (Self.Element) async -> ElementOfResult?) -> AsyncCompactMapSequence<Self, ElementOfResult> { fatalError() }
    public func contains(_ search: Self.Element) async rethrows -> Bool { fatalError() }
    public func contains(where predicate: (Self.Element) async throws -> Bool) async rethrows -> Bool { fatalError() }
    public func filter(_ isIncluded: @escaping @Sendable (Self.Element) async -> Bool) -> AsyncFilterSequence<Self> { fatalError() }
    public func first(where predicate: (Self.Element) async throws -> Bool) async rethrows -> Self.Element? { fatalError() }
    public func makeAsyncIterator() -> AsyncUnicodeScalarSequence<Base>.AsyncIterator { fatalError() }
    public func map<Transformed>(_ transform: @escaping @Sendable (Self.Element) async -> Transformed) -> AsyncMapSequence<Self, Transformed> { fatalError() }
    public func prefix(while predicate: @escaping @Sendable (Self.Element) async -> Bool) rethrows -> AsyncPrefixWhileSequence<Self> { fatalError() }
    public func reduce<Result>(_ initialResult: Result, _ nextPartialResult: (Result, Self.Element) async throws -> Result) async rethrows -> Result { fatalError() }
    public func reduce<Result>(into initialResult: Result, _ updateAccumulatingResult: (inout Result, Self.Element) async throws -> Void) async rethrows -> Result { fatalError() }
}

public extension AsyncUnicodeScalarSequence.AsyncIterator {
    public mutating func next() async rethrows -> UnicodeScalar? { fatalError() }
}

public extension AttributeContainer {
    public var description: String { get { fatalError() } }
    public func encode(to encoder: any Encoder, configuration: AttributeScopeCodableConfiguration) throws { fatalError() }
    public init(_ dictionary: [NSAttributedString.Key : Any]) { fatalError() }
    public init<S>(_ dictionary: [NSAttributedString.Key : Any], including scope: S.Type) throws where S : AttributeScope { fatalError() }
    public init(from decoder: any Decoder, configuration: AttributeScopeCodableConfiguration) throws { fatalError() }
    public mutating func merge(_ other: AttributeContainer, mergePolicy: AttributedString.AttributeMergePolicy) { fatalError() }
    public func merging(_ other: AttributeContainer, mergePolicy: AttributedString.AttributeMergePolicy) -> AttributeContainer { fatalError() }
    public subscript<K>(dynamicMember keyPath: KeyPath<AttributeDynamicLookup, K>) -> AttributeContainer.Builder<K> where K : AttributedStringKey { get { fatalError() } }
}

public extension AttributeDynamicLookup {
    public subscript<T>(_: T.Type) -> T where T : AttributedStringKey { get { fatalError() } }
    public subscript<T>(dynamicMember keyPath: KeyPath<AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes, T>) -> T where T : AttributedStringKey { get { fatalError() } }
}

public extension AttributeScopes {
    public var foundation: AttributeScopes.FoundationAttributes.Type { get { fatalError() } }
}

public extension AttributeScopes.FoundationAttributes {
    public var agreementArgument: AttributeScopes.FoundationAttributes.AgreementArgumentAttribute { fatalError() }
    public var agreementConcept: AttributeScopes.FoundationAttributes.AgreementConceptAttribute { fatalError() }
    public var alternateDescription: AttributeScopes.FoundationAttributes.AlternateDescriptionAttribute { fatalError() }
    public var byteCount: AttributeScopes.FoundationAttributes.ByteCountAttribute { fatalError() }
    public var dateField: AttributeScopes.FoundationAttributes.DateFieldAttribute { fatalError() }
    public static var decodingConfiguration: AttributeScopeCodableConfiguration { fatalError() }
    public var durationField: AttributeScopes.FoundationAttributes.DurationFieldAttribute { fatalError() }
    public static var encodingConfiguration: AttributeScopeCodableConfiguration { fatalError() }
    public var imageURL: AttributeScopes.FoundationAttributes.ImageURLAttribute { fatalError() }
    public var inflect: AttributeScopes.FoundationAttributes.InflectionRuleAttribute { fatalError() }
    public var inflectionAlternative: AttributeScopes.FoundationAttributes.InflectionAlternativeAttribute { fatalError() }
    public var inlinePresentationIntent: AttributeScopes.FoundationAttributes.InlinePresentationIntentAttribute { fatalError() }
    public var languageIdentifier: AttributeScopes.FoundationAttributes.LanguageIdentifierAttribute { fatalError() }
    public var link: AttributeScopes.FoundationAttributes.LinkAttribute { fatalError() }
    public var localizedNumberFormat: AttributeScopes.FoundationAttributes.LocalizedNumberFormatAttribute { fatalError() }
    public var localizedStringArgumentAttributes: AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes { fatalError() }
    public var markdownSourcePosition: AttributeScopes.FoundationAttributes.MarkdownSourcePositionAttribute { fatalError() }
    public var measurement: AttributeScopes.FoundationAttributes.MeasurementAttribute { fatalError() }
    public var morphology: AttributeScopes.FoundationAttributes.MorphologyAttribute { fatalError() }
    public var numberFormat: AttributeScopes.FoundationAttributes.NumberFormatAttributes { fatalError() }
    public var personNameComponent: AttributeScopes.FoundationAttributes.PersonNameComponentAttribute { fatalError() }
    public var presentationIntent: AttributeScopes.FoundationAttributes.PresentationIntentAttribute { fatalError() }
    public var referentConcept: AttributeScopes.FoundationAttributes.ReferentConceptAttribute { fatalError() }
    public var replacementIndex: AttributeScopes.FoundationAttributes.ReplacementIndexAttribute { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.AgreementArgumentAttribute {
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var markdownName: String { fatalError() }
    public static var name: String { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.AgreementConceptAttribute {
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var markdownName: String { fatalError() }
    public static var name: String { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.AlternateDescriptionAttribute {
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var name: String { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.ByteCountAttribute {
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var name: String { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.DateFieldAttribute {
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var name: String { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.DurationFieldAttribute {
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var name: String { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.DurationFieldAttribute.Field {
    public var rawValue: Int { get { fatalError() } }
}

public extension AttributeScopes.FoundationAttributes.ImageURLAttribute {
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var name: String { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.InflectionAlternativeAttribute {
    public static func decodeMarkdown(from decoder: any Decoder) throws -> AttributedString { fatalError() }
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var markdownName: String { fatalError() }
    public static var name: String { fatalError() }
    public static func objectiveCValue(for value: AttributedString) throws -> NSObject { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
    public static func value(for object: NSObject) throws -> AttributedString { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.InflectionRuleAttribute {
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var markdownName: String { fatalError() }
    public static var name: String { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.InlinePresentationIntentAttribute {
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var name: String { fatalError() }
    public static func objectiveCValue(for value: InlinePresentationIntent) throws -> NSNumber { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
    public static func value(for object: NSNumber) throws -> InlinePresentationIntent { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.LanguageIdentifierAttribute {
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var markdownName: String { fatalError() }
    public static var name: String { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.LinkAttribute {
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var name: String { fatalError() }
    public static func objectiveCValue(for value: URL) throws -> NSObject { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
    public static func value(for object: NSObject) throws -> URL { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.LocalizedNumberFormatAttribute {
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var markdownName: String { fatalError() }
    public static var name: String { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.LocalizedNumberFormatAttribute.Value {
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes {
    public var localizedDateArgument: AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes.LocalizedDateArgumentAttribute { fatalError() }
    public var localizedDateIntervalArgument: AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes.LocalizedDateIntervalArgumentAttribute { fatalError() }
    public var localizedNumericArgument: AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes.LocalizedNumericArgumentAttribute { fatalError() }
    public var localizedURLArgument: AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes.LocalizedURLArgumentAttribute { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes.LocalizedDateArgumentAttribute {
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var name: String { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes.LocalizedDateIntervalArgumentAttribute {
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var name: String { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes.LocalizedNumericArgumentAttribute {
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var name: String { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.LocalizedStringArgumentAttributes.LocalizedURLArgumentAttribute {
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var name: String { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.MarkdownSourcePositionAttribute {
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var name: String { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.MeasurementAttribute {
    public var description: String { get { fatalError() } }
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var name: String { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.MeasurementAttribute.Component {
    public var rawValue: Int { get { fatalError() } }
}

public extension AttributeScopes.FoundationAttributes.MorphologyAttribute {
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var markdownName: String { fatalError() }
    public static var name: String { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.NumberFormatAttributes {
    public static var decodingConfiguration: AttributeScopeCodableConfiguration { fatalError() }
    public static var encodingConfiguration: AttributeScopeCodableConfiguration { fatalError() }
    public var numberPart: AttributeScopes.FoundationAttributes.NumberFormatAttributes.NumberPartAttribute { fatalError() }
    public var numberSymbol: AttributeScopes.FoundationAttributes.NumberFormatAttributes.SymbolAttribute { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.NumberFormatAttributes.NumberPartAttribute {
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var name: String { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.NumberFormatAttributes.NumberPartAttribute.NumberPart {
    public var rawValue: Int { get { fatalError() } }
}

public extension AttributeScopes.FoundationAttributes.NumberFormatAttributes.SymbolAttribute {
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var name: String { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.NumberFormatAttributes.SymbolAttribute.Symbol {
    public var rawValue: Int { get { fatalError() } }
}

public extension AttributeScopes.FoundationAttributes.PersonNameComponentAttribute {
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var name: String { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.PersonNameComponentAttribute.Component {
    public var rawValue: String { get { fatalError() } }
}

public extension AttributeScopes.FoundationAttributes.PresentationIntentAttribute {
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var name: String { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.ReferentConceptAttribute {
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var markdownName: String { fatalError() }
    public static var name: String { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
}

public extension AttributeScopes.FoundationAttributes.ReplacementIndexAttribute {
    public static var inheritedByAddedText: Bool { fatalError() }
    public static var invalidationConditions: Set<AttributedString.AttributeInvalidationCondition>? { fatalError() }
    public static var name: String { fatalError() }
    public static var runBoundaries: AttributedString.AttributeRunBoundaries? { fatalError() }
}

public extension AttributedString {
    public mutating func append(_ s: AttributedStringProtocol) { fatalError() }
    public var characters: AttributedString.CharacterView { get { fatalError() } set { fatalError() } }
    public var endIndex: AttributedString.Index { get { fatalError() } }
    public func index(_ i: AttributedString.Index, offsetByCharacters distance: Int) -> AttributedString.Index { fatalError() }
    public func index(_ i: AttributedString.Index, offsetByRuns distance: Int) -> AttributedString.Index { fatalError() }
    public func index(_ i: AttributedString.Index, offsetByUnicodeScalars distance: Int) -> AttributedString.Index { fatalError() }
    public func index(afterCharacter i: AttributedString.Index) -> AttributedString.Index { fatalError() }
    public func index(afterRun i: AttributedString.Index) -> AttributedString.Index { fatalError() }
    public func index(afterUnicodeScalar i: AttributedString.Index) -> AttributedString.Index { fatalError() }
    public func index(beforeCharacter i: AttributedString.Index) -> AttributedString.Index { fatalError() }
    public func index(beforeRun i: AttributedString.Index) -> AttributedString.Index { fatalError() }
    public func index(beforeUnicodeScalar i: AttributedString.Index) -> AttributedString.Index { fatalError() }
    public func inflected() -> AttributedString { fatalError() }
    public func inflected(locale: Locale, userTermOfAddress: TermOfAddress?, inflectionConcepts: [InflectionConcept]) -> AttributedString { fatalError() }
    public init<S>(_ nsStr: NSAttributedString, including scope: S.Type) throws where S : AttributeScope { fatalError() }
    public init<S>(contentsOf url: URL, including scope: S.Type, options: AttributedString.MarkdownParsingOptions, baseURL: URL?) throws where S : AttributeScope { fatalError() }
    public init(contentsOf url: URL, options: AttributedString.MarkdownParsingOptions, baseURL: URL?) throws { fatalError() }
    public init(localized resource: LocalizedStringResource) { fatalError() }
    public init<S>(localized resource: LocalizedStringResource, including scope: S.Type) where S : AttributeScope { fatalError() }
    public init(localized resource: LocalizedStringResource, options: AttributedString.LocalizationOptions) { fatalError() }
    public init<S>(localized resource: LocalizedStringResource, options: AttributedString.LocalizationOptions, including scope: S.Type) where S : AttributeScope { fatalError() }
    public init<S>(markdown: Data, including scope: S.Type, options: AttributedString.MarkdownParsingOptions, baseURL: URL?) throws where S : AttributeScope { fatalError() }
    public init(markdown: Data, options: AttributedString.MarkdownParsingOptions, baseURL: URL?) throws { fatalError() }
    public mutating func insert(_ s: AttributedStringProtocol, at index: AttributedString.Index) { fatalError() }
    public mutating func mergeAttributes(_ attributes: AttributeContainer, mergePolicy: AttributedString.AttributeMergePolicy) { fatalError() }
    public func mergingAttributes(_ attributes: AttributeContainer, mergePolicy: AttributedString.AttributeMergePolicy) -> AttributedString { fatalError() }
    public mutating func removeSubrange(_ range: RangeExpression<AttributedString.Index>) { fatalError() }
    public mutating func replaceAttributes(_ attributes: AttributeContainer, with others: AttributeContainer) { fatalError() }
    public mutating func replaceSubrange(_ range: RangeExpression<AttributedString.Index>, with s: AttributedStringProtocol) { fatalError() }
    public func replacingAttributes(_ attributes: AttributeContainer, with others: AttributeContainer) -> AttributedString { fatalError() }
    public var runs: AttributedString.Runs { get { fatalError() } }
    public mutating func setAttributes(_ attributes: AttributeContainer) { fatalError() }
    public func settingAttributes(_ attributes: AttributeContainer) -> AttributedString { fatalError() }
    public var startIndex: AttributedString.Index { get { fatalError() } }
    public subscript(bounds: RangeExpression<AttributedString.Index>) -> AttributedSubstring { get { fatalError() } set { fatalError() } }
    public subscript<S>(dynamicMember keyPath: KeyPath<AttributeScopes, S.Type>) -> ScopedAttributeContainer<S> where S : AttributeScope { get { fatalError() } set { fatalError() } }
    public var unicodeScalars: AttributedString.UnicodeScalarView { get { fatalError() } set { fatalError() } }
}

public extension AttributedString.AttributeInvalidationCondition {
    public static func attributeChanged<T>(_ key: KeyPath<AttributeDynamicLookup, T>) -> AttributedString.AttributeInvalidationCondition where T : AttributedStringKey { fatalError() }
    public static var textChanged: AttributedString.AttributeInvalidationCondition { fatalError() }
}

public extension AttributedString.CharacterView {
    public func allSatisfy(_ predicate: (Self.Element) throws -> Bool) rethrows -> Bool { fatalError() }
    public mutating func append(_ newElement: Self.Element) { fatalError() }
    public func compactMap<ElementOfResult>(_ transform: (Self.Element) throws -> ElementOfResult?) rethrows -> [ElementOfResult] { fatalError() }
    public func contains(_ element: Self.Element) -> Bool { fatalError() }
    public func contains(where predicate: (Self.Element) throws -> Bool) rethrows -> Bool { fatalError() }
    public var count: Int { get { fatalError() } }
    public func count<E>(where predicate: (Self.Element) throws(E) -> Bool) throws(E) -> Int where E : Error { fatalError() }
    public func distance(from start: AttributedString.Index, to end: AttributedString.Index) -> Int { fatalError() }
    public func drop(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence { fatalError() }
    public func dropFirst(_ k: Int) -> Self.SubSequence { fatalError() }
    public func dropLast(_ k: Int) -> Self.SubSequence { fatalError() }
    public func elementsEqual<OtherSequence>(_ other: OtherSequence, by areEquivalent: (Self.Element, OtherSequence.Element) throws -> Bool) rethrows -> Bool where OtherSequence : Sequence { fatalError() }
    public func enumerated() -> EnumeratedSequence<Self> { fatalError() }
    public func filter(_ isIncluded: (Self.Element) throws -> Bool) rethrows -> Self { fatalError() }
    public var first: Self.Element? { get { fatalError() } }
    public func first(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Element? { fatalError() }
    public func firstIndex(of element: Self.Element) -> Self.Index? { fatalError() }
    public func firstIndex(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Index? { fatalError() }
    public func flatMap<SegmentOfResult>(_ transform: (Self.Element) throws -> SegmentOfResult) rethrows -> [SegmentOfResult.Element] where SegmentOfResult : Sequence { fatalError() }
    public func forEach(_ body: (Self.Element) throws -> Void) rethrows { fatalError() }
    public func formIndex(_ i: inout Self.Index, offsetBy distance: Int) { fatalError() }
    public func formIndex(_ i: inout Self.Index, offsetBy distance: Int, limitedBy limit: Self.Index) -> Bool { fatalError() }
    public func formIndex(after i: inout Self.Index) { fatalError() }
    public func formIndex(before i: inout Self.Index) { fatalError() }
    public var indices: DefaultIndices<Self> { get { fatalError() } }
    public func indices(of element: Self.Element) -> RangeSet<Self.Index> { fatalError() }
    public func indices(where predicate: (Self.Element) throws -> Bool) rethrows -> RangeSet<Self.Index> { fatalError() }
    public init(repeating repeatedValue: Self.Element, count: Int) { fatalError() }
    public mutating func insert(_ newElement: Self.Element, at i: Self.Index) { fatalError() }
    public var isEmpty: Bool { get { fatalError() } }
    public var last: Self.Element? { get { fatalError() } }
    public func last(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Element? { fatalError() }
    public func lastIndex(of element: Self.Element) -> Self.Index? { fatalError() }
    public func lastIndex(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Index? { fatalError() }
    public var lazy: LazySequence<Self> { get { fatalError() } }
    public func makeIterator() -> IndexingIterator<Self> { fatalError() }
    public func map<T, E>(_ transform: (Self.Element) throws(E) -> T) throws(E) -> [T] where E : Error { fatalError() }
    public mutating func popLast() -> Self.Element? { fatalError() }
    public func prefix(_ maxLength: Int) -> Self.SubSequence { fatalError() }
    public func prefix(through position: Self.Index) -> Self.SubSequence { fatalError() }
    public func prefix(upTo end: Self.Index) -> Self.SubSequence { fatalError() }
    public func prefix(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence { fatalError() }
    public func randomElement() -> Self.Element? { fatalError() }
    public func randomElement<T>(using generator: inout T) -> Self.Element? where T : RandomNumberGenerator { fatalError() }
    public func reduce<Result>(_ initialResult: Result, _ nextPartialResult: (Result, Self.Element) throws -> Result) rethrows -> Result { fatalError() }
    public func reduce<Result>(into initialResult: Result, _ updateAccumulatingResult: (inout Result, Self.Element) throws -> ()) rethrows -> Result { fatalError() }
    public mutating func remove(at position: Self.Index) -> Self.Element { fatalError() }
    public mutating func removeAll(keepingCapacity keepCapacity: Bool) { fatalError() }
    public mutating func removeAll(where shouldBeRemoved: (Self.Element) throws -> Bool) rethrows { fatalError() }
    public mutating func removeFirst() -> Self.Element { fatalError() }
    public mutating func removeFirst(_ k: Int) { fatalError() }
    public mutating func removeLast() -> Self.Element { fatalError() }
    public mutating func removeLast(_ k: Int) { fatalError() }
    public mutating func removeSubranges(_ subranges: RangeSet<Self.Index>) { fatalError() }
    public func removingSubranges(_ subranges: RangeSet<Self.Index>) -> DiscontiguousSlice<Self> { fatalError() }
    public mutating func replaceSubrange(_ subrange: Range<AttributedString.CharacterView.Index>, with newElements: Collection<Character>) { fatalError() }
    public mutating func reserveCapacity(_ n: Int) { fatalError() }
    public func reversed() -> ReversedCollection<Self> { fatalError() }
    public func shuffled() -> [Self.Element] { fatalError() }
    public func shuffled<T>(using generator: inout T) -> [Self.Element] where T : RandomNumberGenerator { fatalError() }
    public func sorted() -> [Self.Element] { fatalError() }
    public func sorted(by areInIncreasingOrder: (Self.Element, Self.Element) throws -> Bool) rethrows -> [Self.Element] { fatalError() }
    public func split(maxSplits: Int, omittingEmptySubsequences: Bool, whereSeparator isSeparator: (Self.Element) throws -> Bool) rethrows -> [Self.SubSequence] { fatalError() }
    public func split(separator: Self.Element, maxSplits: Int, omittingEmptySubsequences: Bool) -> [Self.SubSequence] { fatalError() }
    public func starts<PossiblePrefix>(with possiblePrefix: PossiblePrefix, by areEquivalent: (Self.Element, PossiblePrefix.Element) throws -> Bool) rethrows -> Bool where PossiblePrefix : Sequence { fatalError() }
    public func suffix(_ maxLength: Int) -> Self.SubSequence { fatalError() }
    public func suffix(from start: Self.Index) -> Self.SubSequence { fatalError() }
    public mutating func trimPrefix(while predicate: (Self.Element) throws -> Bool) rethrows { fatalError() }
    public func trimmingPrefix(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence { fatalError() }
    public var underestimatedCount: Int { get { fatalError() } }
    public func withContiguousStorageIfAvailable<R>(_ body: (UnsafeBufferPointer<Self.Element>) throws -> R) rethrows -> R? { fatalError() }
}

public extension AttributedString.FormattingOptions {
    public static var applyReplacementIndexAttribute: AttributedString.FormattingOptions { fatalError() }
}

public extension AttributedString.Index {
    public static prefix func ...(minimum: Self) -> PartialRangeFrom<Self> { fatalError() }
    public static func ...(minimum: Self, maximum: Self) -> ClosedRange<Self> { fatalError() }
    public static prefix func ..<(maximum: Self) -> PartialRangeUpTo<Self> { fatalError() }
    public init?<S>(_ sourcePosition: String.Index, within target: S) where S : AttributedStringProtocol { fatalError() }
}

public extension AttributedString.InterpolationOptions {
    public static var insertAttributesWithoutMerging: AttributedString.InterpolationOptions { fatalError() }
}

public extension AttributedString.LocalizationOptions {
    public var applyReplacementIndexAttribute: Bool { fatalError() }
    public var concepts: [InflectionConcept]? { fatalError() }
    public var inflect: Bool { fatalError() }
    public static func localizedPhraseConcept(_ phrase: String) -> AttributedString.LocalizationOptions { fatalError() }
    public var replacements: [any CVarArg]? { fatalError() }
    public static func termsOfAddressConcept(_ termsOfAddress: [TermOfAddress]) -> AttributedString.LocalizationOptions { fatalError() }
}

public extension AttributedString.MarkdownParsingOptions {
    public var allowsExtendedAttributes: Bool { fatalError() }
    public var appliesSourcePositionAttributes: Bool { fatalError() }
    public var failurePolicy: AttributedString.MarkdownParsingOptions.FailurePolicy { fatalError() }
    public init(allowsExtendedAttributes: Bool, interpretedSyntax: AttributedString.MarkdownParsingOptions.InterpretedSyntax, failurePolicy: AttributedString.MarkdownParsingOptions.FailurePolicy, languageCode: String?) { fatalError() }
    public init(allowsExtendedAttributes: Bool, interpretedSyntax: AttributedString.MarkdownParsingOptions.InterpretedSyntax, failurePolicy: AttributedString.MarkdownParsingOptions.FailurePolicy, languageCode: String?, appliesSourcePositionAttributes: Bool) { fatalError() }
    public var interpretedSyntax: AttributedString.MarkdownParsingOptions.InterpretedSyntax { fatalError() }
    public var languageCode: String? { fatalError() }
}

public extension AttributedString.MarkdownParsingOptions.FailurePolicy {
    public var rawValue: Int { get { fatalError() } }
}

public extension AttributedString.MarkdownParsingOptions.InterpretedSyntax {
    public var rawValue: Int { get { fatalError() } }
}

public extension AttributedString.MarkdownSourcePosition {
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public var endColumn: Int { fatalError() }
    public var endLine: Int { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(startLine: Int, startColumn: Int, endLine: Int, endColumn: Int) { fatalError() }
    public var startColumn: Int { fatalError() }
    public var startLine: Int { fatalError() }
}

public extension AttributedString.Runs {
    public func allSatisfy(_ predicate: (Self.Element) throws -> Bool) rethrows -> Bool { fatalError() }
    public func compactMap<ElementOfResult>(_ transform: (Self.Element) throws -> ElementOfResult?) rethrows -> [ElementOfResult] { fatalError() }
    public func contains(_ element: Self.Element) -> Bool { fatalError() }
    public func contains(where predicate: (Self.Element) throws -> Bool) rethrows -> Bool { fatalError() }
    public var count: Int { get { fatalError() } }
    public func count<E>(where predicate: (Self.Element) throws(E) -> Bool) throws(E) -> Int where E : Error { fatalError() }
    public var description: String { get { fatalError() } }
    public func difference<C>(from other: C) -> CollectionDifference<Self.Element> where C : BidirectionalCollection, Self.Element == C.Element { fatalError() }
    public func difference<C>(from other: C, by areEquivalent: (C.Element, Self.Element) -> Bool) -> CollectionDifference<Self.Element> where C : BidirectionalCollection, Self.Element == C.Element { fatalError() }
    public func distance(from start: AttributedString.Runs.Index, to end: AttributedString.Runs.Index) -> Int { fatalError() }
    public func drop(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence { fatalError() }
    public func dropFirst(_ k: Int) -> Self.SubSequence { fatalError() }
    public func dropLast(_ k: Int) -> Self.SubSequence { fatalError() }
    public func elementsEqual<OtherSequence>(_ other: OtherSequence) -> Bool where OtherSequence : Sequence, Self.Element == OtherSequence.Element { fatalError() }
    public func elementsEqual<OtherSequence>(_ other: OtherSequence, by areEquivalent: (Self.Element, OtherSequence.Element) throws -> Bool) rethrows -> Bool where OtherSequence : Sequence { fatalError() }
    public var endIndex: AttributedString.Runs.Index { get { fatalError() } }
    public func filter(_ isIncluded: (Self.Element) throws -> Bool) rethrows -> [Self.Element] { fatalError() }
    public var first: Self.Element? { get { fatalError() } }
    public func first(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Element? { fatalError() }
    public func firstIndex(of element: Self.Element) -> Self.Index? { fatalError() }
    public func firstIndex(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Index? { fatalError() }
    public func firstRange<C>(of other: C) -> Range<Self.Index>? where C : Collection, Self.Element == C.Element { fatalError() }
    public func flatMap<SegmentOfResult>(_ transform: (Self.Element) throws -> SegmentOfResult) rethrows -> [SegmentOfResult.Element] where SegmentOfResult : Sequence { fatalError() }
    public func forEach(_ body: (Self.Element) throws -> Void) rethrows { fatalError() }
    public func formIndex(_ i: inout Self.Index, offsetBy distance: Int) { fatalError() }
    public func formIndex(_ i: inout Self.Index, offsetBy distance: Int, limitedBy limit: Self.Index) -> Bool { fatalError() }
    public func formIndex(after i: inout Self.Index) { fatalError() }
    public func formIndex(before i: inout Self.Index) { fatalError() }
    public func formatted<S>(_ style: S) -> S.FormatOutput where Self == S.FormatInput, S : FormatStyle { fatalError() }
    public func index(_ i: AttributedString.Runs.Index, offsetBy distance: Int) -> AttributedString.Runs.Index { fatalError() }
    public func index(_ i: AttributedString.Runs.Index, offsetBy distance: Int, limitedBy limit: AttributedString.Runs.Index) -> AttributedString.Runs.Index? { fatalError() }
    public func index(after i: AttributedString.Runs.Index) -> AttributedString.Runs.Index { fatalError() }
    public func index(before i: AttributedString.Runs.Index) -> AttributedString.Runs.Index { fatalError() }
    public func index(of element: Self.Element) -> Self.Index? { fatalError() }
    public var indices: DefaultIndices<Self> { get { fatalError() } }
    public func indices(of element: Self.Element) -> RangeSet<Self.Index> { fatalError() }
    public func indices(where predicate: (Self.Element) throws -> Bool) rethrows -> RangeSet<Self.Index> { fatalError() }
    public var isEmpty: Bool { get { fatalError() } }
    public var last: Self.Element? { get { fatalError() } }
    public func last(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Element? { fatalError() }
    public func lastIndex(of element: Self.Element) -> Self.Index? { fatalError() }
    public func lastIndex(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Index? { fatalError() }
    public func lexicographicallyPrecedes<OtherSequence>(_ other: OtherSequence, by areInIncreasingOrder: (Self.Element, Self.Element) throws -> Bool) rethrows -> Bool where OtherSequence : Sequence, Self.Element == OtherSequence.Element { fatalError() }
    public func map<T, E>(_ transform: (Self.Element) throws(E) -> T) throws(E) -> [T] where E : Error { fatalError() }
    public func prefix(_ maxLength: Int) -> Self.SubSequence { fatalError() }
    public func prefix(through position: Self.Index) -> Self.SubSequence { fatalError() }
    public func prefix(upTo end: Self.Index) -> Self.SubSequence { fatalError() }
    public func prefix(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence { fatalError() }
    public func randomElement() -> Self.Element? { fatalError() }
    public func randomElement<T>(using generator: inout T) -> Self.Element? where T : RandomNumberGenerator { fatalError() }
    public func ranges<C>(of other: C) -> [Range<Self.Index>] where C : Collection, Self.Element == C.Element { fatalError() }
    public func reduce<Result>(_ initialResult: Result, _ nextPartialResult: (Result, Self.Element) throws -> Result) rethrows -> Result { fatalError() }
    public func reduce<Result>(into initialResult: Result, _ updateAccumulatingResult: (inout Result, Self.Element) throws -> ()) rethrows -> Result { fatalError() }
    public func removingSubranges(_ subranges: RangeSet<Self.Index>) -> DiscontiguousSlice<Self> { fatalError() }
    public func shuffled() -> [Self.Element] { fatalError() }
    public func shuffled<T>(using generator: inout T) -> [Self.Element] where T : RandomNumberGenerator { fatalError() }
    public func sorted(by areInIncreasingOrder: (Self.Element, Self.Element) throws -> Bool) rethrows -> [Self.Element] { fatalError() }
    public func sorted<S, Comparator>(using comparators: S) -> [Self.Element] where S : Sequence, Comparator : SortComparator, Comparator == S.Element, Self.Element == Comparator.Compared { fatalError() }
    public func split(maxSplits: Int, omittingEmptySubsequences: Bool, whereSeparator isSeparator: (Self.Element) throws -> Bool) rethrows -> [Self.SubSequence] { fatalError() }
    public func split(separator: Self.Element, maxSplits: Int, omittingEmptySubsequences: Bool) -> [Self.SubSequence] { fatalError() }
    public var startIndex: AttributedString.Runs.Index { get { fatalError() } }
    public func starts<PossiblePrefix>(with possiblePrefix: PossiblePrefix) -> Bool where PossiblePrefix : Sequence, Self.Element == PossiblePrefix.Element { fatalError() }
    public func starts<PossiblePrefix>(with possiblePrefix: PossiblePrefix, by areEquivalent: (Self.Element, PossiblePrefix.Element) throws -> Bool) rethrows -> Bool where PossiblePrefix : Sequence { fatalError() }
    public subscript(position: AttributedString.Index) -> AttributedString.Runs.Run { get { fatalError() } }
    public func suffix(_ maxLength: Int) -> Self.SubSequence { fatalError() }
    public func suffix(from start: Self.Index) -> Self.SubSequence { fatalError() }
    public func trimmingPrefix<Prefix>(_ prefix: Prefix) -> Self.SubSequence where Prefix : Sequence, Self.Element == Prefix.Element { fatalError() }
    public func trimmingPrefix(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence { fatalError() }
    public var underestimatedCount: Int { get { fatalError() } }
    public func withContiguousStorageIfAvailable<R>(_ body: (UnsafeBufferPointer<Self.Element>) throws -> R) rethrows -> R? { fatalError() }
}

public extension AttributedString.Runs.AttributesSlice1 {
    public func allSatisfy(_ predicate: (Self.Element) throws -> Bool) rethrows -> Bool { fatalError() }
    public func compactMap<ElementOfResult>(_ transform: (Self.Element) throws -> ElementOfResult?) rethrows -> [ElementOfResult] { fatalError() }
    public func contains(where predicate: (Self.Element) throws -> Bool) rethrows -> Bool { fatalError() }
    public var count: Int { get { fatalError() } }
    public func count<E>(where predicate: (Self.Element) throws(E) -> Bool) throws(E) -> Int where E : Error { fatalError() }
    public func difference<C>(from other: C, by areEquivalent: (C.Element, Self.Element) -> Bool) -> CollectionDifference<Self.Element> where C : BidirectionalCollection, Self.Element == C.Element { fatalError() }
    public func distance(from start: Self.Index, to end: Self.Index) -> Int { fatalError() }
    public func drop(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence { fatalError() }
    public func dropFirst(_ k: Int) -> Self.SubSequence { fatalError() }
    public func dropLast(_ k: Int) -> Self.SubSequence { fatalError() }
    public func elementsEqual<OtherSequence>(_ other: OtherSequence, by areEquivalent: (Self.Element, OtherSequence.Element) throws -> Bool) rethrows -> Bool where OtherSequence : Sequence { fatalError() }
    public var endIndex: AttributedString.Runs.AttributesSlice1<T>.Index { get { fatalError() } }
    public func filter(_ isIncluded: (Self.Element) throws -> Bool) rethrows -> [Self.Element] { fatalError() }
    public var first: Self.Element? { get { fatalError() } }
    public func first(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Element? { fatalError() }
    public func firstIndex(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Index? { fatalError() }
    public func flatMap<SegmentOfResult>(_ transform: (Self.Element) throws -> SegmentOfResult) rethrows -> [SegmentOfResult.Element] where SegmentOfResult : Sequence { fatalError() }
    public func forEach(_ body: (Self.Element) throws -> Void) rethrows { fatalError() }
    public func formIndex(_ i: inout Self.Index, offsetBy distance: Int) { fatalError() }
    public func formIndex(_ i: inout Self.Index, offsetBy distance: Int, limitedBy limit: Self.Index) -> Bool { fatalError() }
    public func formIndex(after i: inout Self.Index) { fatalError() }
    public func formIndex(before i: inout Self.Index) { fatalError() }
    public func formatted<S>(_ style: S) -> S.FormatOutput where Self == S.FormatInput, S : FormatStyle { fatalError() }
    public func index(_ i: Self.Index, offsetBy distance: Int) -> Self.Index { fatalError() }
    public func index(_ i: Self.Index, offsetBy distance: Int, limitedBy limit: Self.Index) -> Self.Index? { fatalError() }
    public func index(after i: AttributedString.Runs.AttributesSlice1<T>.Index) -> AttributedString.Runs.AttributesSlice1<T>.Index { fatalError() }
    public func index(before i: AttributedString.Runs.AttributesSlice1<T>.Index) -> AttributedString.Runs.AttributesSlice1<T>.Index { fatalError() }
    public var indices: DefaultIndices<Self> { get { fatalError() } }
    public func indices(where predicate: (Self.Element) throws -> Bool) rethrows -> RangeSet<Self.Index> { fatalError() }
    public var isEmpty: Bool { get { fatalError() } }
    public var last: Self.Element? { get { fatalError() } }
    public func last(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Element? { fatalError() }
    public func lastIndex(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Index? { fatalError() }
    public func lexicographicallyPrecedes<OtherSequence>(_ other: OtherSequence, by areInIncreasingOrder: (Self.Element, Self.Element) throws -> Bool) rethrows -> Bool where OtherSequence : Sequence, Self.Element == OtherSequence.Element { fatalError() }
    public func makeIterator() -> AttributedString.Runs.AttributesSlice1<T>.Iterator { fatalError() }
    public func map<T, E>(_ transform: (Self.Element) throws(E) -> T) throws(E) -> [T] where E : Error { fatalError() }
    public func prefix(_ maxLength: Int) -> Self.SubSequence { fatalError() }
    public func prefix(through position: Self.Index) -> Self.SubSequence { fatalError() }
    public func prefix(upTo end: Self.Index) -> Self.SubSequence { fatalError() }
    public func prefix(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence { fatalError() }
    public func randomElement() -> Self.Element? { fatalError() }
    public func randomElement<T>(using generator: inout T) -> Self.Element? where T : RandomNumberGenerator { fatalError() }
    public func reduce<Result>(_ initialResult: Result, _ nextPartialResult: (Result, Self.Element) throws -> Result) rethrows -> Result { fatalError() }
    public func reduce<Result>(into initialResult: Result, _ updateAccumulatingResult: (inout Result, Self.Element) throws -> ()) rethrows -> Result { fatalError() }
    public func removingSubranges(_ subranges: RangeSet<Self.Index>) -> DiscontiguousSlice<Self> { fatalError() }
    public func shuffled() -> [Self.Element] { fatalError() }
    public func shuffled<T>(using generator: inout T) -> [Self.Element] where T : RandomNumberGenerator { fatalError() }
    public func sorted(by areInIncreasingOrder: (Self.Element, Self.Element) throws -> Bool) rethrows -> [Self.Element] { fatalError() }
    public func sorted<S, Comparator>(using comparators: S) -> [Self.Element] where S : Sequence, Comparator : SortComparator, Comparator == S.Element, Self.Element == Comparator.Compared { fatalError() }
    public func split(maxSplits: Int, omittingEmptySubsequences: Bool, whereSeparator isSeparator: (Self.Element) throws -> Bool) rethrows -> [Self.SubSequence] { fatalError() }
    public var startIndex: AttributedString.Runs.AttributesSlice1<T>.Index { get { fatalError() } }
    public func starts<PossiblePrefix>(with possiblePrefix: PossiblePrefix, by areEquivalent: (Self.Element, PossiblePrefix.Element) throws -> Bool) rethrows -> Bool where PossiblePrefix : Sequence { fatalError() }
    public subscript(position: AttributedString.Index) -> AttributedString.Runs.AttributesSlice1<T>.Element { get { fatalError() } }
    public func suffix(_ maxLength: Int) -> Self.SubSequence { fatalError() }
    public func suffix(from start: Self.Index) -> Self.SubSequence { fatalError() }
    public func trimmingPrefix(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence { fatalError() }
    public var underestimatedCount: Int { get { fatalError() } }
    public func withContiguousStorageIfAvailable<R>(_ body: (UnsafeBufferPointer<Self.Element>) throws -> R) rethrows -> R? { fatalError() }
}

public extension AttributedString.Runs.AttributesSlice1.Iterator {
    public mutating func next() -> AttributedString.Runs.AttributesSlice1<T>.Iterator.Element? { fatalError() }
}

public extension AttributedString.Runs.AttributesSlice2 {
    public func allSatisfy(_ predicate: (Self.Element) throws -> Bool) rethrows -> Bool { fatalError() }
    public func compactMap<ElementOfResult>(_ transform: (Self.Element) throws -> ElementOfResult?) rethrows -> [ElementOfResult] { fatalError() }
    public func contains(where predicate: (Self.Element) throws -> Bool) rethrows -> Bool { fatalError() }
    public var count: Int { get { fatalError() } }
    public func count<E>(where predicate: (Self.Element) throws(E) -> Bool) throws(E) -> Int where E : Error { fatalError() }
    public func difference<C>(from other: C, by areEquivalent: (C.Element, Self.Element) -> Bool) -> CollectionDifference<Self.Element> where C : BidirectionalCollection, Self.Element == C.Element { fatalError() }
    public func distance(from start: Self.Index, to end: Self.Index) -> Int { fatalError() }
    public func drop(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence { fatalError() }
    public func dropFirst(_ k: Int) -> Self.SubSequence { fatalError() }
    public func dropLast(_ k: Int) -> Self.SubSequence { fatalError() }
    public func elementsEqual<OtherSequence>(_ other: OtherSequence, by areEquivalent: (Self.Element, OtherSequence.Element) throws -> Bool) rethrows -> Bool where OtherSequence : Sequence { fatalError() }
    public var endIndex: AttributedString.Runs.AttributesSlice2<T, U>.Index { get { fatalError() } }
    public func filter(_ isIncluded: (Self.Element) throws -> Bool) rethrows -> [Self.Element] { fatalError() }
    public var first: Self.Element? { get { fatalError() } }
    public func first(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Element? { fatalError() }
    public func firstIndex(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Index? { fatalError() }
    public func flatMap<SegmentOfResult>(_ transform: (Self.Element) throws -> SegmentOfResult) rethrows -> [SegmentOfResult.Element] where SegmentOfResult : Sequence { fatalError() }
    public func forEach(_ body: (Self.Element) throws -> Void) rethrows { fatalError() }
    public func formIndex(_ i: inout Self.Index, offsetBy distance: Int) { fatalError() }
    public func formIndex(_ i: inout Self.Index, offsetBy distance: Int, limitedBy limit: Self.Index) -> Bool { fatalError() }
    public func formIndex(after i: inout Self.Index) { fatalError() }
    public func formIndex(before i: inout Self.Index) { fatalError() }
    public func formatted<S>(_ style: S) -> S.FormatOutput where Self == S.FormatInput, S : FormatStyle { fatalError() }
    public func index(_ i: Self.Index, offsetBy distance: Int) -> Self.Index { fatalError() }
    public func index(_ i: Self.Index, offsetBy distance: Int, limitedBy limit: Self.Index) -> Self.Index? { fatalError() }
    public func index(after i: AttributedString.Runs.AttributesSlice2<T, U>.Index) -> AttributedString.Runs.AttributesSlice2<T, U>.Index { fatalError() }
    public func index(before i: AttributedString.Runs.AttributesSlice2<T, U>.Index) -> AttributedString.Runs.AttributesSlice2<T, U>.Index { fatalError() }
    public var indices: DefaultIndices<Self> { get { fatalError() } }
    public func indices(where predicate: (Self.Element) throws -> Bool) rethrows -> RangeSet<Self.Index> { fatalError() }
    public var isEmpty: Bool { get { fatalError() } }
    public var last: Self.Element? { get { fatalError() } }
    public func last(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Element? { fatalError() }
    public func lastIndex(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Index? { fatalError() }
    public func lexicographicallyPrecedes<OtherSequence>(_ other: OtherSequence, by areInIncreasingOrder: (Self.Element, Self.Element) throws -> Bool) rethrows -> Bool where OtherSequence : Sequence, Self.Element == OtherSequence.Element { fatalError() }
    public func makeIterator() -> AttributedString.Runs.AttributesSlice2<T, U>.Iterator { fatalError() }
    public func map<T, E>(_ transform: (Self.Element) throws(E) -> T) throws(E) -> [T] where E : Error { fatalError() }
    public func prefix(_ maxLength: Int) -> Self.SubSequence { fatalError() }
    public func prefix(through position: Self.Index) -> Self.SubSequence { fatalError() }
    public func prefix(upTo end: Self.Index) -> Self.SubSequence { fatalError() }
    public func prefix(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence { fatalError() }
    public func randomElement() -> Self.Element? { fatalError() }
    public func randomElement<T>(using generator: inout T) -> Self.Element? where T : RandomNumberGenerator { fatalError() }
    public func reduce<Result>(_ initialResult: Result, _ nextPartialResult: (Result, Self.Element) throws -> Result) rethrows -> Result { fatalError() }
    public func reduce<Result>(into initialResult: Result, _ updateAccumulatingResult: (inout Result, Self.Element) throws -> ()) rethrows -> Result { fatalError() }
    public func removingSubranges(_ subranges: RangeSet<Self.Index>) -> DiscontiguousSlice<Self> { fatalError() }
    public func shuffled() -> [Self.Element] { fatalError() }
    public func shuffled<T>(using generator: inout T) -> [Self.Element] where T : RandomNumberGenerator { fatalError() }
    public func sorted(by areInIncreasingOrder: (Self.Element, Self.Element) throws -> Bool) rethrows -> [Self.Element] { fatalError() }
    public func sorted<S, Comparator>(using comparators: S) -> [Self.Element] where S : Sequence, Comparator : SortComparator, Comparator == S.Element, Self.Element == Comparator.Compared { fatalError() }
    public func split(maxSplits: Int, omittingEmptySubsequences: Bool, whereSeparator isSeparator: (Self.Element) throws -> Bool) rethrows -> [Self.SubSequence] { fatalError() }
    public var startIndex: AttributedString.Runs.AttributesSlice2<T, U>.Index { get { fatalError() } }
    public func starts<PossiblePrefix>(with possiblePrefix: PossiblePrefix, by areEquivalent: (Self.Element, PossiblePrefix.Element) throws -> Bool) rethrows -> Bool where PossiblePrefix : Sequence { fatalError() }
    public subscript(position: AttributedString.Index) -> AttributedString.Runs.AttributesSlice2<T, U>.Element { get { fatalError() } }
    public func suffix(_ maxLength: Int) -> Self.SubSequence { fatalError() }
    public func suffix(from start: Self.Index) -> Self.SubSequence { fatalError() }
    public func trimmingPrefix(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence { fatalError() }
    public var underestimatedCount: Int { get { fatalError() } }
    public func withContiguousStorageIfAvailable<R>(_ body: (UnsafeBufferPointer<Self.Element>) throws -> R) rethrows -> R? { fatalError() }
}

public extension AttributedString.Runs.AttributesSlice2.Iterator {
    public mutating func next() -> AttributedString.Runs.AttributesSlice2<T, U>.Iterator.Element? { fatalError() }
}

public extension AttributedString.Runs.AttributesSlice3 {
    public func allSatisfy(_ predicate: (Self.Element) throws -> Bool) rethrows -> Bool { fatalError() }
    public func compactMap<ElementOfResult>(_ transform: (Self.Element) throws -> ElementOfResult?) rethrows -> [ElementOfResult] { fatalError() }
    public func contains(where predicate: (Self.Element) throws -> Bool) rethrows -> Bool { fatalError() }
    public var count: Int { get { fatalError() } }
    public func count<E>(where predicate: (Self.Element) throws(E) -> Bool) throws(E) -> Int where E : Error { fatalError() }
    public func difference<C>(from other: C, by areEquivalent: (C.Element, Self.Element) -> Bool) -> CollectionDifference<Self.Element> where C : BidirectionalCollection, Self.Element == C.Element { fatalError() }
    public func distance(from start: Self.Index, to end: Self.Index) -> Int { fatalError() }
    public func drop(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence { fatalError() }
    public func dropFirst(_ k: Int) -> Self.SubSequence { fatalError() }
    public func dropLast(_ k: Int) -> Self.SubSequence { fatalError() }
    public func elementsEqual<OtherSequence>(_ other: OtherSequence, by areEquivalent: (Self.Element, OtherSequence.Element) throws -> Bool) rethrows -> Bool where OtherSequence : Sequence { fatalError() }
    public var endIndex: AttributedString.Runs.AttributesSlice3<T, U, V>.Index { get { fatalError() } }
    public func filter(_ isIncluded: (Self.Element) throws -> Bool) rethrows -> [Self.Element] { fatalError() }
    public var first: Self.Element? { get { fatalError() } }
    public func first(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Element? { fatalError() }
    public func firstIndex(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Index? { fatalError() }
    public func flatMap<SegmentOfResult>(_ transform: (Self.Element) throws -> SegmentOfResult) rethrows -> [SegmentOfResult.Element] where SegmentOfResult : Sequence { fatalError() }
    public func forEach(_ body: (Self.Element) throws -> Void) rethrows { fatalError() }
    public func formIndex(_ i: inout Self.Index, offsetBy distance: Int) { fatalError() }
    public func formIndex(_ i: inout Self.Index, offsetBy distance: Int, limitedBy limit: Self.Index) -> Bool { fatalError() }
    public func formIndex(after i: inout Self.Index) { fatalError() }
    public func formIndex(before i: inout Self.Index) { fatalError() }
    public func formatted<S>(_ style: S) -> S.FormatOutput where Self == S.FormatInput, S : FormatStyle { fatalError() }
    public func index(_ i: Self.Index, offsetBy distance: Int) -> Self.Index { fatalError() }
    public func index(_ i: Self.Index, offsetBy distance: Int, limitedBy limit: Self.Index) -> Self.Index? { fatalError() }
    public func index(after i: AttributedString.Runs.AttributesSlice3<T, U, V>.Index) -> AttributedString.Runs.AttributesSlice3<T, U, V>.Index { fatalError() }
    public func index(before i: AttributedString.Runs.AttributesSlice3<T, U, V>.Index) -> AttributedString.Runs.AttributesSlice3<T, U, V>.Index { fatalError() }
    public var indices: DefaultIndices<Self> { get { fatalError() } }
    public func indices(where predicate: (Self.Element) throws -> Bool) rethrows -> RangeSet<Self.Index> { fatalError() }
    public var isEmpty: Bool { get { fatalError() } }
    public var last: Self.Element? { get { fatalError() } }
    public func last(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Element? { fatalError() }
    public func lastIndex(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Index? { fatalError() }
    public func lexicographicallyPrecedes<OtherSequence>(_ other: OtherSequence, by areInIncreasingOrder: (Self.Element, Self.Element) throws -> Bool) rethrows -> Bool where OtherSequence : Sequence, Self.Element == OtherSequence.Element { fatalError() }
    public func makeIterator() -> AttributedString.Runs.AttributesSlice3<T, U, V>.Iterator { fatalError() }
    public func map<T, E>(_ transform: (Self.Element) throws(E) -> T) throws(E) -> [T] where E : Error { fatalError() }
    public func prefix(_ maxLength: Int) -> Self.SubSequence { fatalError() }
    public func prefix(through position: Self.Index) -> Self.SubSequence { fatalError() }
    public func prefix(upTo end: Self.Index) -> Self.SubSequence { fatalError() }
    public func prefix(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence { fatalError() }
    public func randomElement() -> Self.Element? { fatalError() }
    public func randomElement<T>(using generator: inout T) -> Self.Element? where T : RandomNumberGenerator { fatalError() }
    public func reduce<Result>(_ initialResult: Result, _ nextPartialResult: (Result, Self.Element) throws -> Result) rethrows -> Result { fatalError() }
    public func reduce<Result>(into initialResult: Result, _ updateAccumulatingResult: (inout Result, Self.Element) throws -> ()) rethrows -> Result { fatalError() }
    public func removingSubranges(_ subranges: RangeSet<Self.Index>) -> DiscontiguousSlice<Self> { fatalError() }
    public func shuffled() -> [Self.Element] { fatalError() }
    public func shuffled<T>(using generator: inout T) -> [Self.Element] where T : RandomNumberGenerator { fatalError() }
    public func sorted(by areInIncreasingOrder: (Self.Element, Self.Element) throws -> Bool) rethrows -> [Self.Element] { fatalError() }
    public func sorted<S, Comparator>(using comparators: S) -> [Self.Element] where S : Sequence, Comparator : SortComparator, Comparator == S.Element, Self.Element == Comparator.Compared { fatalError() }
    public func split(maxSplits: Int, omittingEmptySubsequences: Bool, whereSeparator isSeparator: (Self.Element) throws -> Bool) rethrows -> [Self.SubSequence] { fatalError() }
    public var startIndex: AttributedString.Runs.AttributesSlice3<T, U, V>.Index { get { fatalError() } }
    public func starts<PossiblePrefix>(with possiblePrefix: PossiblePrefix, by areEquivalent: (Self.Element, PossiblePrefix.Element) throws -> Bool) rethrows -> Bool where PossiblePrefix : Sequence { fatalError() }
    public subscript(position: AttributedString.Index) -> AttributedString.Runs.AttributesSlice3<T, U, V>.Element { get { fatalError() } }
    public func suffix(_ maxLength: Int) -> Self.SubSequence { fatalError() }
    public func suffix(from start: Self.Index) -> Self.SubSequence { fatalError() }
    public func trimmingPrefix(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence { fatalError() }
    public var underestimatedCount: Int { get { fatalError() } }
    public func withContiguousStorageIfAvailable<R>(_ body: (UnsafeBufferPointer<Self.Element>) throws -> R) rethrows -> R? { fatalError() }
}

public extension AttributedString.Runs.AttributesSlice3.Iterator {
    public mutating func next() -> AttributedString.Runs.AttributesSlice3<T, U, V>.Iterator.Element? { fatalError() }
}

public extension AttributedString.Runs.AttributesSlice4 {
    public func allSatisfy(_ predicate: (Self.Element) throws -> Bool) rethrows -> Bool { fatalError() }
    public func compactMap<ElementOfResult>(_ transform: (Self.Element) throws -> ElementOfResult?) rethrows -> [ElementOfResult] { fatalError() }
    public func contains(where predicate: (Self.Element) throws -> Bool) rethrows -> Bool { fatalError() }
    public var count: Int { get { fatalError() } }
    public func count<E>(where predicate: (Self.Element) throws(E) -> Bool) throws(E) -> Int where E : Error { fatalError() }
    public func difference<C>(from other: C, by areEquivalent: (C.Element, Self.Element) -> Bool) -> CollectionDifference<Self.Element> where C : BidirectionalCollection, Self.Element == C.Element { fatalError() }
    public func distance(from start: Self.Index, to end: Self.Index) -> Int { fatalError() }
    public func drop(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence { fatalError() }
    public func dropFirst(_ k: Int) -> Self.SubSequence { fatalError() }
    public func dropLast(_ k: Int) -> Self.SubSequence { fatalError() }
    public func elementsEqual<OtherSequence>(_ other: OtherSequence, by areEquivalent: (Self.Element, OtherSequence.Element) throws -> Bool) rethrows -> Bool where OtherSequence : Sequence { fatalError() }
    public var endIndex: AttributedString.Runs.AttributesSlice4<T, U, V, W>.Index { get { fatalError() } }
    public func filter(_ isIncluded: (Self.Element) throws -> Bool) rethrows -> [Self.Element] { fatalError() }
    public var first: Self.Element? { get { fatalError() } }
    public func first(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Element? { fatalError() }
    public func firstIndex(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Index? { fatalError() }
    public func flatMap<SegmentOfResult>(_ transform: (Self.Element) throws -> SegmentOfResult) rethrows -> [SegmentOfResult.Element] where SegmentOfResult : Sequence { fatalError() }
    public func forEach(_ body: (Self.Element) throws -> Void) rethrows { fatalError() }
    public func formIndex(_ i: inout Self.Index, offsetBy distance: Int) { fatalError() }
    public func formIndex(_ i: inout Self.Index, offsetBy distance: Int, limitedBy limit: Self.Index) -> Bool { fatalError() }
    public func formIndex(after i: inout Self.Index) { fatalError() }
    public func formIndex(before i: inout Self.Index) { fatalError() }
    public func formatted<S>(_ style: S) -> S.FormatOutput where Self == S.FormatInput, S : FormatStyle { fatalError() }
    public func index(_ i: Self.Index, offsetBy distance: Int) -> Self.Index { fatalError() }
    public func index(_ i: Self.Index, offsetBy distance: Int, limitedBy limit: Self.Index) -> Self.Index? { fatalError() }
    public func index(after i: AttributedString.Runs.AttributesSlice4<T, U, V, W>.Index) -> AttributedString.Runs.AttributesSlice4<T, U, V, W>.Index { fatalError() }
    public func index(before i: AttributedString.Runs.AttributesSlice4<T, U, V, W>.Index) -> AttributedString.Runs.AttributesSlice4<T, U, V, W>.Index { fatalError() }
    public var indices: DefaultIndices<Self> { get { fatalError() } }
    public func indices(where predicate: (Self.Element) throws -> Bool) rethrows -> RangeSet<Self.Index> { fatalError() }
    public var isEmpty: Bool { get { fatalError() } }
    public var last: Self.Element? { get { fatalError() } }
    public func last(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Element? { fatalError() }
    public func lastIndex(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Index? { fatalError() }
    public func lexicographicallyPrecedes<OtherSequence>(_ other: OtherSequence, by areInIncreasingOrder: (Self.Element, Self.Element) throws -> Bool) rethrows -> Bool where OtherSequence : Sequence, Self.Element == OtherSequence.Element { fatalError() }
    public func makeIterator() -> AttributedString.Runs.AttributesSlice4<T, U, V, W>.Iterator { fatalError() }
    public func map<T, E>(_ transform: (Self.Element) throws(E) -> T) throws(E) -> [T] where E : Error { fatalError() }
    public func prefix(_ maxLength: Int) -> Self.SubSequence { fatalError() }
    public func prefix(through position: Self.Index) -> Self.SubSequence { fatalError() }
    public func prefix(upTo end: Self.Index) -> Self.SubSequence { fatalError() }
    public func prefix(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence { fatalError() }
    public func randomElement() -> Self.Element? { fatalError() }
    public func randomElement<T>(using generator: inout T) -> Self.Element? where T : RandomNumberGenerator { fatalError() }
    public func reduce<Result>(_ initialResult: Result, _ nextPartialResult: (Result, Self.Element) throws -> Result) rethrows -> Result { fatalError() }
    public func reduce<Result>(into initialResult: Result, _ updateAccumulatingResult: (inout Result, Self.Element) throws -> ()) rethrows -> Result { fatalError() }
    public func removingSubranges(_ subranges: RangeSet<Self.Index>) -> DiscontiguousSlice<Self> { fatalError() }
    public func shuffled() -> [Self.Element] { fatalError() }
    public func shuffled<T>(using generator: inout T) -> [Self.Element] where T : RandomNumberGenerator { fatalError() }
    public func sorted(by areInIncreasingOrder: (Self.Element, Self.Element) throws -> Bool) rethrows -> [Self.Element] { fatalError() }
    public func sorted<S, Comparator>(using comparators: S) -> [Self.Element] where S : Sequence, Comparator : SortComparator, Comparator == S.Element, Self.Element == Comparator.Compared { fatalError() }
    public func split(maxSplits: Int, omittingEmptySubsequences: Bool, whereSeparator isSeparator: (Self.Element) throws -> Bool) rethrows -> [Self.SubSequence] { fatalError() }
    public var startIndex: AttributedString.Runs.AttributesSlice4<T, U, V, W>.Index { get { fatalError() } }
    public func starts<PossiblePrefix>(with possiblePrefix: PossiblePrefix, by areEquivalent: (Self.Element, PossiblePrefix.Element) throws -> Bool) rethrows -> Bool where PossiblePrefix : Sequence { fatalError() }
    public subscript(position: AttributedString.Index) -> AttributedString.Runs.AttributesSlice4<T, U, V, W>.Element { get { fatalError() } }
    public func suffix(_ maxLength: Int) -> Self.SubSequence { fatalError() }
    public func suffix(from start: Self.Index) -> Self.SubSequence { fatalError() }
    public func trimmingPrefix(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence { fatalError() }
    public var underestimatedCount: Int { get { fatalError() } }
    public func withContiguousStorageIfAvailable<R>(_ body: (UnsafeBufferPointer<Self.Element>) throws -> R) rethrows -> R? { fatalError() }
}

public extension AttributedString.Runs.AttributesSlice4.Iterator {
    public mutating func next() -> AttributedString.Runs.AttributesSlice4<T, U, V, W>.Iterator.Element? { fatalError() }
}

public extension AttributedString.Runs.AttributesSlice5 {
    public func allSatisfy(_ predicate: (Self.Element) throws -> Bool) rethrows -> Bool { fatalError() }
    public func compactMap<ElementOfResult>(_ transform: (Self.Element) throws -> ElementOfResult?) rethrows -> [ElementOfResult] { fatalError() }
    public func contains(where predicate: (Self.Element) throws -> Bool) rethrows -> Bool { fatalError() }
    public var count: Int { get { fatalError() } }
    public func count<E>(where predicate: (Self.Element) throws(E) -> Bool) throws(E) -> Int where E : Error { fatalError() }
    public func difference<C>(from other: C, by areEquivalent: (C.Element, Self.Element) -> Bool) -> CollectionDifference<Self.Element> where C : BidirectionalCollection, Self.Element == C.Element { fatalError() }
    public func distance(from start: Self.Index, to end: Self.Index) -> Int { fatalError() }
    public func drop(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence { fatalError() }
    public func dropFirst(_ k: Int) -> Self.SubSequence { fatalError() }
    public func dropLast(_ k: Int) -> Self.SubSequence { fatalError() }
    public func elementsEqual<OtherSequence>(_ other: OtherSequence, by areEquivalent: (Self.Element, OtherSequence.Element) throws -> Bool) rethrows -> Bool where OtherSequence : Sequence { fatalError() }
    public var endIndex: AttributedString.Runs.AttributesSlice5<T, U, V, W, X>.Index { get { fatalError() } }
    public func filter(_ isIncluded: (Self.Element) throws -> Bool) rethrows -> [Self.Element] { fatalError() }
    public var first: Self.Element? { get { fatalError() } }
    public func first(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Element? { fatalError() }
    public func firstIndex(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Index? { fatalError() }
    public func flatMap<SegmentOfResult>(_ transform: (Self.Element) throws -> SegmentOfResult) rethrows -> [SegmentOfResult.Element] where SegmentOfResult : Sequence { fatalError() }
    public func forEach(_ body: (Self.Element) throws -> Void) rethrows { fatalError() }
    public func formIndex(_ i: inout Self.Index, offsetBy distance: Int) { fatalError() }
    public func formIndex(_ i: inout Self.Index, offsetBy distance: Int, limitedBy limit: Self.Index) -> Bool { fatalError() }
    public func formIndex(after i: inout Self.Index) { fatalError() }
    public func formIndex(before i: inout Self.Index) { fatalError() }
    public func formatted<S>(_ style: S) -> S.FormatOutput where Self == S.FormatInput, S : FormatStyle { fatalError() }
    public func index(_ i: Self.Index, offsetBy distance: Int) -> Self.Index { fatalError() }
    public func index(_ i: Self.Index, offsetBy distance: Int, limitedBy limit: Self.Index) -> Self.Index? { fatalError() }
    public func index(after i: AttributedString.Runs.AttributesSlice5<T, U, V, W, X>.Index) -> AttributedString.Runs.AttributesSlice5<T, U, V, W, X>.Index { fatalError() }
    public func index(before i: AttributedString.Runs.AttributesSlice5<T, U, V, W, X>.Index) -> AttributedString.Runs.AttributesSlice5<T, U, V, W, X>.Index { fatalError() }
    public var indices: DefaultIndices<Self> { get { fatalError() } }
    public func indices(where predicate: (Self.Element) throws -> Bool) rethrows -> RangeSet<Self.Index> { fatalError() }
    public var isEmpty: Bool { get { fatalError() } }
    public var last: Self.Element? { get { fatalError() } }
    public func last(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Element? { fatalError() }
    public func lastIndex(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Index? { fatalError() }
    public func lexicographicallyPrecedes<OtherSequence>(_ other: OtherSequence, by areInIncreasingOrder: (Self.Element, Self.Element) throws -> Bool) rethrows -> Bool where OtherSequence : Sequence, Self.Element == OtherSequence.Element { fatalError() }
    public func makeIterator() -> AttributedString.Runs.AttributesSlice5<T, U, V, W, X>.Iterator { fatalError() }
    public func map<T, E>(_ transform: (Self.Element) throws(E) -> T) throws(E) -> [T] where E : Error { fatalError() }
    public func prefix(_ maxLength: Int) -> Self.SubSequence { fatalError() }
    public func prefix(through position: Self.Index) -> Self.SubSequence { fatalError() }
    public func prefix(upTo end: Self.Index) -> Self.SubSequence { fatalError() }
    public func prefix(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence { fatalError() }
    public func randomElement() -> Self.Element? { fatalError() }
    public func randomElement<T>(using generator: inout T) -> Self.Element? where T : RandomNumberGenerator { fatalError() }
    public func reduce<Result>(_ initialResult: Result, _ nextPartialResult: (Result, Self.Element) throws -> Result) rethrows -> Result { fatalError() }
    public func reduce<Result>(into initialResult: Result, _ updateAccumulatingResult: (inout Result, Self.Element) throws -> ()) rethrows -> Result { fatalError() }
    public func removingSubranges(_ subranges: RangeSet<Self.Index>) -> DiscontiguousSlice<Self> { fatalError() }
    public func shuffled() -> [Self.Element] { fatalError() }
    public func shuffled<T>(using generator: inout T) -> [Self.Element] where T : RandomNumberGenerator { fatalError() }
    public func sorted(by areInIncreasingOrder: (Self.Element, Self.Element) throws -> Bool) rethrows -> [Self.Element] { fatalError() }
    public func sorted<S, Comparator>(using comparators: S) -> [Self.Element] where S : Sequence, Comparator : SortComparator, Comparator == S.Element, Self.Element == Comparator.Compared { fatalError() }
    public func split(maxSplits: Int, omittingEmptySubsequences: Bool, whereSeparator isSeparator: (Self.Element) throws -> Bool) rethrows -> [Self.SubSequence] { fatalError() }
    public var startIndex: AttributedString.Runs.AttributesSlice5<T, U, V, W, X>.Index { get { fatalError() } }
    public func starts<PossiblePrefix>(with possiblePrefix: PossiblePrefix, by areEquivalent: (Self.Element, PossiblePrefix.Element) throws -> Bool) rethrows -> Bool where PossiblePrefix : Sequence { fatalError() }
    public subscript(position: AttributedString.Index) -> AttributedString.Runs.AttributesSlice5<T, U, V, W, X>.Element { get { fatalError() } }
    public func suffix(_ maxLength: Int) -> Self.SubSequence { fatalError() }
    public func suffix(from start: Self.Index) -> Self.SubSequence { fatalError() }
    public func trimmingPrefix(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence { fatalError() }
    public var underestimatedCount: Int { get { fatalError() } }
    public func withContiguousStorageIfAvailable<R>(_ body: (UnsafeBufferPointer<Self.Element>) throws -> R) rethrows -> R? { fatalError() }
}

public extension AttributedString.Runs.AttributesSlice5.Iterator {
    public mutating func next() -> AttributedString.Runs.AttributesSlice5<T, U, V, W, X>.Iterator.Element? { fatalError() }
}

public extension AttributedString.Runs.Index {
    public static prefix func ...(minimum: Self) -> PartialRangeFrom<Self> { fatalError() }
    public static func ...(minimum: Self, maximum: Self) -> ClosedRange<Self> { fatalError() }
    public static prefix func ..<(maximum: Self) -> PartialRangeUpTo<Self> { fatalError() }
    public func advanced(by n: Int) -> AttributedString.Runs.Index { fatalError() }
    public func distance(to other: AttributedString.Runs.Index) -> Int { fatalError() }
}

public extension AttributedString.Runs.Run {
    public var attributes: AttributeContainer { get { fatalError() } }
    public var description: String { get { fatalError() } }
    public var range: Range<AttributedString.Index> { get { fatalError() } }
    public subscript<S>(dynamicMember keyPath: KeyPath<AttributeScopes, S.Type>) -> ScopedAttributeContainer<S> where S : AttributeScope { get { fatalError() } }
}

public extension AttributedString.SingleAttributeTransformer {
    public var range: Range<AttributedString.Index> { fatalError() }
}

public extension AttributedString.UnicodeScalarView {
    public func allSatisfy(_ predicate: (Self.Element) throws -> Bool) rethrows -> Bool { fatalError() }
    public mutating func append(_ newElement: Self.Element) { fatalError() }
    public func compactMap<ElementOfResult>(_ transform: (Self.Element) throws -> ElementOfResult?) rethrows -> [ElementOfResult] { fatalError() }
    public func contains(_ element: Self.Element) -> Bool { fatalError() }
    public func contains(where predicate: (Self.Element) throws -> Bool) rethrows -> Bool { fatalError() }
    public var count: Int { get { fatalError() } }
    public func count<E>(where predicate: (Self.Element) throws(E) -> Bool) throws(E) -> Int where E : Error { fatalError() }
    public func distance(from start: AttributedString.Index, to end: AttributedString.Index) -> Int { fatalError() }
    public func drop(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence { fatalError() }
    public func dropFirst(_ k: Int) -> Self.SubSequence { fatalError() }
    public func dropLast(_ k: Int) -> Self.SubSequence { fatalError() }
    public func elementsEqual<OtherSequence>(_ other: OtherSequence, by areEquivalent: (Self.Element, OtherSequence.Element) throws -> Bool) rethrows -> Bool where OtherSequence : Sequence { fatalError() }
    public func enumerated() -> EnumeratedSequence<Self> { fatalError() }
    public func filter(_ isIncluded: (Self.Element) throws -> Bool) rethrows -> Self { fatalError() }
    public var first: Self.Element? { get { fatalError() } }
    public func first(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Element? { fatalError() }
    public func firstIndex(of element: Self.Element) -> Self.Index? { fatalError() }
    public func firstIndex(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Index? { fatalError() }
    public func flatMap<SegmentOfResult>(_ transform: (Self.Element) throws -> SegmentOfResult) rethrows -> [SegmentOfResult.Element] where SegmentOfResult : Sequence { fatalError() }
    public func forEach(_ body: (Self.Element) throws -> Void) rethrows { fatalError() }
    public func formIndex(_ i: inout Self.Index, offsetBy distance: Int) { fatalError() }
    public func formIndex(_ i: inout Self.Index, offsetBy distance: Int, limitedBy limit: Self.Index) -> Bool { fatalError() }
    public func formIndex(after i: inout Self.Index) { fatalError() }
    public func formIndex(before i: inout Self.Index) { fatalError() }
    public var indices: DefaultIndices<Self> { get { fatalError() } }
    public func indices(of element: Self.Element) -> RangeSet<Self.Index> { fatalError() }
    public func indices(where predicate: (Self.Element) throws -> Bool) rethrows -> RangeSet<Self.Index> { fatalError() }
    public init(repeating repeatedValue: Self.Element, count: Int) { fatalError() }
    public mutating func insert(_ newElement: Self.Element, at i: Self.Index) { fatalError() }
    public var isEmpty: Bool { get { fatalError() } }
    public var last: Self.Element? { get { fatalError() } }
    public func last(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Element? { fatalError() }
    public func lastIndex(of element: Self.Element) -> Self.Index? { fatalError() }
    public func lastIndex(where predicate: (Self.Element) throws -> Bool) rethrows -> Self.Index? { fatalError() }
    public var lazy: LazySequence<Self> { get { fatalError() } }
    public func makeIterator() -> IndexingIterator<Self> { fatalError() }
    public func map<T, E>(_ transform: (Self.Element) throws(E) -> T) throws(E) -> [T] where E : Error { fatalError() }
    public mutating func popLast() -> Self.Element? { fatalError() }
    public func prefix(_ maxLength: Int) -> Self.SubSequence { fatalError() }
    public func prefix(through position: Self.Index) -> Self.SubSequence { fatalError() }
    public func prefix(upTo end: Self.Index) -> Self.SubSequence { fatalError() }
    public func prefix(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence { fatalError() }
    public func randomElement() -> Self.Element? { fatalError() }
    public func randomElement<T>(using generator: inout T) -> Self.Element? where T : RandomNumberGenerator { fatalError() }
    public func reduce<Result>(_ initialResult: Result, _ nextPartialResult: (Result, Self.Element) throws -> Result) rethrows -> Result { fatalError() }
    public func reduce<Result>(into initialResult: Result, _ updateAccumulatingResult: (inout Result, Self.Element) throws -> ()) rethrows -> Result { fatalError() }
    public mutating func remove(at position: Self.Index) -> Self.Element { fatalError() }
    public mutating func removeAll(keepingCapacity keepCapacity: Bool) { fatalError() }
    public mutating func removeAll(where shouldBeRemoved: (Self.Element) throws -> Bool) rethrows { fatalError() }
    public mutating func removeFirst() -> Self.Element { fatalError() }
    public mutating func removeFirst(_ k: Int) { fatalError() }
    public mutating func removeLast() -> Self.Element { fatalError() }
    public mutating func removeLast(_ k: Int) { fatalError() }
    public mutating func removeSubranges(_ subranges: RangeSet<Self.Index>) { fatalError() }
    public func removingSubranges(_ subranges: RangeSet<Self.Index>) -> DiscontiguousSlice<Self> { fatalError() }
    public mutating func replaceSubrange(_ subrange: Range<AttributedString.UnicodeScalarView.Index>, with newElements: Collection<Unicode.Scalar>) { fatalError() }
    public mutating func reserveCapacity(_ n: Int) { fatalError() }
    public func reversed() -> ReversedCollection<Self> { fatalError() }
    public func shuffled() -> [Self.Element] { fatalError() }
    public func shuffled<T>(using generator: inout T) -> [Self.Element] where T : RandomNumberGenerator { fatalError() }
    public func sorted() -> [Self.Element] { fatalError() }
    public func sorted(by areInIncreasingOrder: (Self.Element, Self.Element) throws -> Bool) rethrows -> [Self.Element] { fatalError() }
    public func split(maxSplits: Int, omittingEmptySubsequences: Bool, whereSeparator isSeparator: (Self.Element) throws -> Bool) rethrows -> [Self.SubSequence] { fatalError() }
    public func split(separator: Self.Element, maxSplits: Int, omittingEmptySubsequences: Bool) -> [Self.SubSequence] { fatalError() }
    public func starts<PossiblePrefix>(with possiblePrefix: PossiblePrefix, by areEquivalent: (Self.Element, PossiblePrefix.Element) throws -> Bool) rethrows -> Bool where PossiblePrefix : Sequence { fatalError() }
    public func suffix(_ maxLength: Int) -> Self.SubSequence { fatalError() }
    public func suffix(from start: Self.Index) -> Self.SubSequence { fatalError() }
    public mutating func trimPrefix(while predicate: (Self.Element) throws -> Bool) rethrows { fatalError() }
    public func trimmingPrefix(while predicate: (Self.Element) throws -> Bool) rethrows -> Self.SubSequence { fatalError() }
    public var underestimatedCount: Int { get { fatalError() } }
    public func withContiguousStorageIfAvailable<R>(_ body: (UnsafeBufferPointer<Self.Element>) throws -> R) rethrows -> R? { fatalError() }
}

public extension AttributedSubstring {
    public var base: AttributedString { get { fatalError() } }
    public var characters: AttributedString.CharacterView { get { fatalError() } }
    public var description: String { get { fatalError() } }
    public var endIndex: AttributedString.Index { get { fatalError() } }
    public func index(_ i: AttributedString.Index, offsetByCharacters distance: Int) -> AttributedString.Index { fatalError() }
    public func index(_ i: AttributedString.Index, offsetByRuns distance: Int) -> AttributedString.Index { fatalError() }
    public func index(_ i: AttributedString.Index, offsetByUnicodeScalars distance: Int) -> AttributedString.Index { fatalError() }
    public func index(afterCharacter i: AttributedString.Index) -> AttributedString.Index { fatalError() }
    public func index(afterRun i: AttributedString.Index) -> AttributedString.Index { fatalError() }
    public func index(afterUnicodeScalar i: AttributedString.Index) -> AttributedString.Index { fatalError() }
    public func index(beforeCharacter i: AttributedString.Index) -> AttributedString.Index { fatalError() }
    public func index(beforeRun i: AttributedString.Index) -> AttributedString.Index { fatalError() }
    public func index(beforeUnicodeScalar i: AttributedString.Index) -> AttributedString.Index { fatalError() }
    public mutating func mergeAttributes(_ attributes: AttributeContainer, mergePolicy: AttributedString.AttributeMergePolicy) { fatalError() }
    public func mergingAttributes(_ attributes: AttributeContainer, mergePolicy: AttributedString.AttributeMergePolicy) -> AttributedString { fatalError() }
    public mutating func replaceAttributes(_ attributes: AttributeContainer, with others: AttributeContainer) { fatalError() }
    public func replacingAttributes(_ attributes: AttributeContainer, with others: AttributeContainer) -> AttributedString { fatalError() }
    public var runs: AttributedString.Runs { get { fatalError() } }
    public mutating func setAttributes(_ attributes: AttributeContainer) { fatalError() }
    public func settingAttributes(_ attributes: AttributeContainer) -> AttributedString { fatalError() }
    public var startIndex: AttributedString.Index { get { fatalError() } }
    public subscript<S>(dynamicMember keyPath: KeyPath<AttributeScopes, S.Type>) -> ScopedAttributeContainer<S> where S : AttributeScope { get { fatalError() } set { fatalError() } }
    public var unicodeScalars: AttributedString.UnicodeScalarView { get { fatalError() } }
}

public extension BlockOperation {
    public func addExecutionBlock(_ block: @escaping @Sendable () -> Void) { fatalError() }
    public var executionBlocks: [@Sendable () -> Void] { get { fatalError() } }
    public convenience init(block: @escaping @Sendable () -> Void) { fatalError() }
}

public extension Bundle {
    public class var allBundles: [Bundle] { fatalError() }
    public class var allFrameworks: [Bundle] { fatalError() }
    public var appStoreReceiptURL: URL? { get { fatalError() } }
    public var builtInPlugInsPath: String? { get { fatalError() } }
    public var builtInPlugInsURL: URL? { get { fatalError() } }
    public func classNamed(_ className: String) -> AnyClass? { fatalError() }
    public var developmentLocalization: String? { get { fatalError() } }
    public class var didLoadNotification: NSNotification.Name { fatalError() }
    public var executableArchitectures: [NSNumber]? { get { fatalError() } }
    public var executableURL: URL? { get { fatalError() } }
    public func loadAndReturnError() throws { fatalError() }
    public var localizations: [String] { get { fatalError() } }
    public var localizedInfoDictionary: [String : Any]? { get { fatalError() } }
    public class var main: Bundle { fatalError() }
    public func object(forInfoDictionaryKey key: String) -> Any? { fatalError() }
    public func path(forAuxiliaryExecutable executableName: String) -> String? { fatalError() }
    public func path(forResource name: String?, ofType ext: String?) -> String? { fatalError() }
    public func path(forResource name: String?, ofType ext: String?, inDirectory subpath: String?) -> String? { fatalError() }
    public func path(forResource name: String?, ofType ext: String?, inDirectory subpath: String?, forLocalization localizationName: String?) -> String? { fatalError() }
    public func paths(forResourcesOfType ext: String?, inDirectory subpath: String?) -> [String] { fatalError() }
    public func paths(forResourcesOfType ext: String?, inDirectory subpath: String?, forLocalization localizationName: String?) -> [String] { fatalError() }
    public var preferredLocalizations: [String] { get { fatalError() } }
    public class func preferredLocalizations(from localizationsArray: [String]) -> [String] { fatalError() }
    public class func preferredLocalizations(from localizationsArray: [String], forPreferences preferencesArray: [String]?) -> [String] { fatalError() }
    public func preflight() throws { fatalError() }
    public var principalClass: AnyClass? { get { fatalError() } }
    public var privateFrameworksPath: String? { get { fatalError() } }
    public var privateFrameworksURL: URL? { get { fatalError() } }
    public var sharedFrameworksPath: String? { get { fatalError() } }
    public var sharedFrameworksURL: URL? { get { fatalError() } }
    public var sharedSupportPath: String? { get { fatalError() } }
    public var sharedSupportURL: URL? { get { fatalError() } }
    public func unload() -> Bool { fatalError() }
    public func url(forAuxiliaryExecutable executableName: String) -> URL? { fatalError() }
    public func url(forResource name: String?, withExtension ext: String?) -> URL? { fatalError() }
    public func url(forResource name: String?, withExtension ext: String?, subdirectory subpath: String?) -> URL? { fatalError() }
    public class func url(forResource name: String?, withExtension ext: String?, subdirectory subpath: String?, in bundleURL: URL) -> URL? { fatalError() }
    public func url(forResource name: String?, withExtension ext: String?, subdirectory subpath: String?, localization localizationName: String?) -> URL? { fatalError() }
    public func urls(forResourcesWithExtension ext: String?, subdirectory subpath: String?) -> [URL]? { fatalError() }
    public class func urls(forResourcesWithExtension ext: String?, subdirectory subpath: String?, in bundleURL: URL) -> [URL]? { fatalError() }
    public func urls(forResourcesWithExtension ext: String?, subdirectory subpath: String?, localization localizationName: String?) -> [URL]? { fatalError() }
}

public extension ByteCountFormatStyle {
    public var allowedUnits: ByteCountFormatStyle.Units { get { fatalError() } set { fatalError() } }
    public var attributed: ByteCountFormatStyle.Attributed { fatalError() }
    public static func byteCount(style: ByteCountFormatStyle.Style, allowedUnits: ByteCountFormatStyle.Units, spellsOutZero: Bool, includesActualByteCount: Bool) -> Self { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func format(_ value: Int64) -> String { fatalError() }
    public var includesActualByteCount: Bool { get { fatalError() } set { fatalError() } }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(style: ByteCountFormatStyle.Style, allowedUnits: ByteCountFormatStyle.Units, spellsOutZero: Bool, includesActualByteCount: Bool, locale: Locale) { fatalError() }
    public var locale: Locale { get { fatalError() } set { fatalError() } }
    public func locale(_ locale: Locale) -> ByteCountFormatStyle { fatalError() }
    public var spellsOutZero: Bool { get { fatalError() } set { fatalError() } }
    public var style: ByteCountFormatStyle.Style { get { fatalError() } set { fatalError() } }
}

public extension ByteCountFormatStyle.Attributed {
    public var allowedUnits: ByteCountFormatStyle.Units { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func format(_ value: Int64) -> AttributedString { fatalError() }
    public var includesActualByteCount: Bool { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public var locale: Locale { fatalError() }
    public func locale(_ locale: Locale) -> ByteCountFormatStyle.Attributed { fatalError() }
    public var spellsOutZero: Bool { fatalError() }
    public var style: ByteCountFormatStyle.Style { fatalError() }
}

public extension ByteCountFormatStyle.Style {
    public var rawValue: Int { get { fatalError() } }
}

public extension ByteCountFormatStyle.Units {
    public static var all: ByteCountFormatStyle.Units { fatalError() }
    public static var bytes: ByteCountFormatStyle.Units { fatalError() }
    public static var `default`: ByteCountFormatStyle.Units { fatalError() }
    public static var eb: ByteCountFormatStyle.Units { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public static var gb: ByteCountFormatStyle.Units { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public static var kb: ByteCountFormatStyle.Units { fatalError() }
    public static var mb: ByteCountFormatStyle.Units { fatalError() }
    public static var pb: ByteCountFormatStyle.Units { fatalError() }
    public static var tb: ByteCountFormatStyle.Units { fatalError() }
    public static var ybOrHigher: ByteCountFormatStyle.Units { fatalError() }
    public static var zb: ByteCountFormatStyle.Units { fatalError() }
}

public extension ByteCountFormatter {
    public var allowedUnits: ByteCountFormatter.Units { get { fatalError() } set { fatalError() } }
    public var allowsNonnumericFormatting: Bool { get { fatalError() } set { fatalError() } }
    public var countStyle: ByteCountFormatter.CountStyle { get { fatalError() } set { fatalError() } }
    public var formattingContext: Formatter.Context { get { fatalError() } set { fatalError() } }
    public var includesActualByteCount: Bool { get { fatalError() } set { fatalError() } }
    public var includesCount: Bool { get { fatalError() } set { fatalError() } }
    public var includesUnit: Bool { get { fatalError() } set { fatalError() } }
    public var isAdaptive: Bool { get { fatalError() } set { fatalError() } }
    public func string(for obj: Any?) -> String? { fatalError() }
    public func string(from measurement: Measurement<UnitInformationStorage>) -> String { fatalError() }
    public class func string(from measurement: Measurement<UnitInformationStorage>, countStyle: ByteCountFormatter.CountStyle) -> String { fatalError() }
    public func string(fromByteCount byteCount: Int64) -> String { fatalError() }
    public class func string(fromByteCount byteCount: Int64, countStyle: ByteCountFormatter.CountStyle) -> String { fatalError() }
    public var zeroPadsFractionDigits: Bool { get { fatalError() } set { fatalError() } }
}

public extension ByteCountFormatter.Units {
    public static var useAll: ByteCountFormatter.Units { fatalError() }
    public static var useBytes: ByteCountFormatter.Units { fatalError() }
    public static var useEB: ByteCountFormatter.Units { fatalError() }
    public static var useGB: ByteCountFormatter.Units { fatalError() }
    public static var useKB: ByteCountFormatter.Units { fatalError() }
    public static var useMB: ByteCountFormatter.Units { fatalError() }
    public static var usePB: ByteCountFormatter.Units { fatalError() }
    public static var useTB: ByteCountFormatter.Units { fatalError() }
    public static var useYBOrHigher: ByteCountFormatter.Units { fatalError() }
    public static var useZB: ByteCountFormatter.Units { fatalError() }
}

public extension Calendar {
    public var amSymbol: String { get { fatalError() } }
    public func compare(_ date1: Date, to date2: Date, toGranularity component: Calendar.Component) -> ComparisonResult { fatalError() }
    public func date(_ date: Date, matchesComponents components: DateComponents) -> Bool { fatalError() }
    public func date(byAdding components: DateComponents, to date: Date, wrappingComponents: Bool) -> Date? { fatalError() }
    public func date(byAdding component: Calendar.Component, value: Int, to date: Date, wrappingComponents: Bool) -> Date? { fatalError() }
    public func date(bySetting component: Calendar.Component, value: Int, of date: Date) -> Date? { fatalError() }
    public func date(bySettingHour hour: Int, minute: Int, second: Int, of date: Date, matchingPolicy: Calendar.MatchingPolicy, repeatedTimePolicy: Calendar.RepeatedTimePolicy, direction: Calendar.SearchDirection) -> Date? { fatalError() }
    public func dateComponents(_ components: Set<Calendar.Component>, from start: DateComponents, to end: DateComponents) -> DateComponents { fatalError() }
    public func dateInterval(of component: Calendar.Component, start: inout Date, interval: inout TimeInterval, for date: Date) -> Bool { fatalError() }
    public func dateIntervalOfWeekend(containing date: Date) -> DateInterval? { fatalError() }
    public func dateIntervalOfWeekend(containing date: Date, start: inout Date, interval: inout TimeInterval) -> Bool { fatalError() }
    public func dates(byAdding components: DateComponents, startingAt start: Date, in range: Range<Date>?, wrappingComponents: Bool) -> Any & Sequence<Date> { fatalError() }
    public func dates(byAdding component: Calendar.Component, value: Int, startingAt start: Date, in range: Range<Date>?, wrappingComponents: Bool) -> Any & Sequence<Date> { fatalError() }
    public func dates(byMatching components: DateComponents, startingAt start: Date, in range: Range<Date>?, matchingPolicy: Calendar.MatchingPolicy, repeatedTimePolicy: Calendar.RepeatedTimePolicy, direction: Calendar.SearchDirection) -> Any & Sequence<Date> { fatalError() }
    public func enumerateDates(startingAfter start: Date, matching components: DateComponents, matchingPolicy: Calendar.MatchingPolicy, repeatedTimePolicy: Calendar.RepeatedTimePolicy, direction: Calendar.SearchDirection, using block: (Date?, Bool, inout Bool) -> Void) { fatalError() }
    public var eraSymbols: [String] { get { fatalError() } }
    public func isDate(_ date1: Date, equalTo date2: Date, toGranularity component: Calendar.Component) -> Bool { fatalError() }
    public func isDateInToday(_ date: Date) -> Bool { fatalError() }
    public func isDateInTomorrow(_ date: Date) -> Bool { fatalError() }
    public func isDateInWeekend(_ date: Date) -> Bool { fatalError() }
    public func isDateInYesterday(_ date: Date) -> Bool { fatalError() }
    public var locale: Locale? { get { fatalError() } set { fatalError() } }
    public var longEraSymbols: [String] { get { fatalError() } }
    public func maximumRange(of component: Calendar.Component) -> Range<Int>? { fatalError() }
    public var minimumDaysInFirstWeek: Int { get { fatalError() } set { fatalError() } }
    public func minimumRange(of component: Calendar.Component) -> Range<Int>? { fatalError() }
    public var monthSymbols: [String] { get { fatalError() } }
    public func nextDate(after date: Date, matching components: DateComponents, matchingPolicy: Calendar.MatchingPolicy, repeatedTimePolicy: Calendar.RepeatedTimePolicy, direction: Calendar.SearchDirection) -> Date? { fatalError() }
    public func nextWeekend(startingAfter date: Date, direction: Calendar.SearchDirection) -> DateInterval? { fatalError() }
    public func nextWeekend(startingAfter date: Date, start: inout Date, interval: inout TimeInterval, direction: Calendar.SearchDirection) -> Bool { fatalError() }
    public func ordinality(of smaller: Calendar.Component, in larger: Calendar.Component, for date: Date) -> Int? { fatalError() }
    public var pmSymbol: String { get { fatalError() } }
    public var quarterSymbols: [String] { get { fatalError() } }
    public func range(of smaller: Calendar.Component, in larger: Calendar.Component, for date: Date) -> Range<Int>? { fatalError() }
    public var shortMonthSymbols: [String] { get { fatalError() } }
    public var shortQuarterSymbols: [String] { get { fatalError() } }
    public var shortStandaloneMonthSymbols: [String] { get { fatalError() } }
    public var shortStandaloneQuarterSymbols: [String] { get { fatalError() } }
    public var shortStandaloneWeekdaySymbols: [String] { get { fatalError() } }
    public var shortWeekdaySymbols: [String] { get { fatalError() } }
    public var standaloneMonthSymbols: [String] { get { fatalError() } }
    public var standaloneQuarterSymbols: [String] { get { fatalError() } }
    public var standaloneWeekdaySymbols: [String] { get { fatalError() } }
    public var veryShortMonthSymbols: [String] { get { fatalError() } }
    public var veryShortStandaloneMonthSymbols: [String] { get { fatalError() } }
    public var veryShortStandaloneWeekdaySymbols: [String] { get { fatalError() } }
    public var veryShortWeekdaySymbols: [String] { get { fatalError() } }
    public var weekdaySymbols: [String] { get { fatalError() } }
}

public extension Calendar.RecurrenceRule {
    public var calendar: Calendar { fatalError() }
    public static func daily(calendar: Calendar, interval: Int, end: Calendar.RecurrenceRule.End, matchingPolicy: Calendar.MatchingPolicy, repeatedTimePolicy: Calendar.RepeatedTimePolicy, months: [Calendar.RecurrenceRule.Month], daysOfTheMonth: [Int], weekdays: [Calendar.RecurrenceRule.Weekday], hours: [Int], minutes: [Int], seconds: [Int], setPositions: [Int]) -> Calendar.RecurrenceRule { fatalError() }
    public var daysOfTheMonth: [Int] { fatalError() }
    public var daysOfTheYear: [Int] { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public var end: Calendar.RecurrenceRule.End { fatalError() }
    public var frequency: Calendar.RecurrenceRule.Frequency { fatalError() }
    public static func hourly(calendar: Calendar, interval: Int, end: Calendar.RecurrenceRule.End, matchingPolicy: Calendar.MatchingPolicy, repeatedTimePolicy: Calendar.RepeatedTimePolicy, months: [Calendar.RecurrenceRule.Month], daysOfTheYear: [Int], daysOfTheMonth: [Int], weekdays: [Calendar.RecurrenceRule.Weekday], hours: [Int], minutes: [Int], seconds: [Int], setPositions: [Int]) -> Calendar.RecurrenceRule { fatalError() }
    public var hours: [Int] { fatalError() }
    public init(calendar: Calendar, frequency: Calendar.RecurrenceRule.Frequency, interval: Int, end: Calendar.RecurrenceRule.End, matchingPolicy: Calendar.MatchingPolicy, repeatedTimePolicy: Calendar.RepeatedTimePolicy, months: [Calendar.RecurrenceRule.Month], daysOfTheYear: [Int], daysOfTheMonth: [Int], weeks: [Int], weekdays: [Calendar.RecurrenceRule.Weekday], hours: [Int], minutes: [Int], seconds: [Int], setPositions: [Int]) { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public var interval: Int { fatalError() }
    public var matchingPolicy: Calendar.MatchingPolicy { fatalError() }
    public static func minutely(calendar: Calendar, interval: Int, end: Calendar.RecurrenceRule.End, matchingPolicy: Calendar.MatchingPolicy, repeatedTimePolicy: Calendar.RepeatedTimePolicy, months: [Calendar.RecurrenceRule.Month], daysOfTheYear: [Int], daysOfTheMonth: [Int], weekdays: [Calendar.RecurrenceRule.Weekday], hours: [Int], minutes: [Int], seconds: [Int], setPositions: [Int]) -> Calendar.RecurrenceRule { fatalError() }
    public var minutes: [Int] { fatalError() }
    public static func monthly(calendar: Calendar, interval: Int, end: Calendar.RecurrenceRule.End, matchingPolicy: Calendar.MatchingPolicy, repeatedTimePolicy: Calendar.RepeatedTimePolicy, months: [Calendar.RecurrenceRule.Month], daysOfTheMonth: [Int], weekdays: [Calendar.RecurrenceRule.Weekday], hours: [Int], minutes: [Int], seconds: [Int], setPositions: [Int]) -> Calendar.RecurrenceRule { fatalError() }
    public var months: [Calendar.RecurrenceRule.Month] { fatalError() }
    public func recurrences(of start: Date, in range: Range<Date>?) -> Any & Sequence<Date> { fatalError() }
    public var repeatedTimePolicy: Calendar.RepeatedTimePolicy { fatalError() }
    public var seconds: [Int] { fatalError() }
    public var setPositions: [Int] { fatalError() }
    public var weekdays: [Calendar.RecurrenceRule.Weekday] { fatalError() }
    public static func weekly(calendar: Calendar, interval: Int, end: Calendar.RecurrenceRule.End, matchingPolicy: Calendar.MatchingPolicy, repeatedTimePolicy: Calendar.RepeatedTimePolicy, months: [Calendar.RecurrenceRule.Month], weekdays: [Calendar.RecurrenceRule.Weekday], hours: [Int], minutes: [Int], seconds: [Int], setPositions: [Int]) -> Calendar.RecurrenceRule { fatalError() }
    public var weeks: [Int] { fatalError() }
    public static func yearly(calendar: Calendar, interval: Int, end: Calendar.RecurrenceRule.End, matchingPolicy: Calendar.MatchingPolicy, repeatedTimePolicy: Calendar.RepeatedTimePolicy, months: [Calendar.RecurrenceRule.Month], daysOfTheYear: [Int], daysOfTheMonth: [Int], weeks: [Int], weekdays: [Calendar.RecurrenceRule.Weekday], hours: [Int], minutes: [Int], seconds: [Int], setPositions: [Int]) -> Calendar.RecurrenceRule { fatalError() }
}

public extension Calendar.RecurrenceRule.End {
    public static func afterDate(_ date: Date) -> Calendar.RecurrenceRule.End { fatalError() }
    public static func afterOccurrences(_ count: Int) -> Calendar.RecurrenceRule.End { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public static var never: Calendar.RecurrenceRule.End { fatalError() }
}

public extension Calendar.RecurrenceRule.Frequency {
    public var rawValue: Int { get { fatalError() } }
}

public extension Calendar.RecurrenceRule.Month {
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public var index: Int { fatalError() }
    public init(_ index: Int, isLeap: Bool) { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(integerLiteral value: Int) { fatalError() }
    public var isLeap: Bool { fatalError() }
}

public extension CharacterSet {
    public static var alphanumerics: CharacterSet { fatalError() }
    public static var capitalizedLetters: CharacterSet { fatalError() }
    public static var controlCharacters: CharacterSet { fatalError() }
    public var debugDescription: String { get { fatalError() } }
    public static var decimalDigits: CharacterSet { fatalError() }
    public static var decomposables: CharacterSet { fatalError() }
    public var description: String { get { fatalError() } }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func hasMember(inPlane plane: UInt8) -> Bool { fatalError() }
    public static var illegalCharacters: CharacterSet { fatalError() }
    public init(bitmapRepresentation data: Data) { fatalError() }
    public init(charactersIn string: String) { fatalError() }
    public init?(contentsOfFile file: String) { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public mutating func insert(charactersIn string: String) { fatalError() }
    public mutating func invert() { fatalError() }
    public static var letters: CharacterSet { fatalError() }
    public static var lowercaseLetters: CharacterSet { fatalError() }
    public static var newlines: CharacterSet { fatalError() }
    public static var nonBaseCharacters: CharacterSet { fatalError() }
    public static var punctuationCharacters: CharacterSet { fatalError() }
    public mutating func remove(charactersIn string: String) { fatalError() }
    public static var symbols: CharacterSet { fatalError() }
    public static var uppercaseLetters: CharacterSet { fatalError() }
    public static var urlFragmentAllowed: CharacterSet { fatalError() }
    public static var urlHostAllowed: CharacterSet { fatalError() }
    public static var urlPasswordAllowed: CharacterSet { fatalError() }
    public static var urlPathAllowed: CharacterSet { fatalError() }
    public static var urlQueryAllowed: CharacterSet { fatalError() }
    public static var urlUserAllowed: CharacterSet { fatalError() }
    public static var whitespaces: CharacterSet { fatalError() }
    public static var whitespacesAndNewlines: CharacterSet { fatalError() }
}

public extension CocoaError {
    public var code: Self.Code { get { fatalError() } }
    public static var coderInvalidValue: CocoaError.Code { fatalError() }
    public static var coderReadCorrupt: CocoaError.Code { fatalError() }
    public static var coderReadCorruptError: CocoaError.Code { fatalError() }
    public static var coderValueNotFound: CocoaError.Code { fatalError() }
    public static var coderValueNotFoundError: CocoaError.Code { fatalError() }
    public static var executableArchitectureMismatch: CocoaError.Code { fatalError() }
    public static var executableArchitectureMismatchError: CocoaError.Code { fatalError() }
    public static var executableLink: CocoaError.Code { fatalError() }
    public static var executableLinkError: CocoaError.Code { fatalError() }
    public static var executableLoad: CocoaError.Code { fatalError() }
    public static var executableLoadError: CocoaError.Code { fatalError() }
    public static var executableNotLoadable: CocoaError.Code { fatalError() }
    public static var executableNotLoadableError: CocoaError.Code { fatalError() }
    public static var executableRuntimeMismatch: CocoaError.Code { fatalError() }
    public static var executableRuntimeMismatchError: CocoaError.Code { fatalError() }
    public static var featureUnsupported: CocoaError.Code { fatalError() }
    public static var featureUnsupportedError: CocoaError.Code { fatalError() }
    public static var fileLocking: CocoaError.Code { fatalError() }
    public static var fileLockingError: CocoaError.Code { fatalError() }
    public static var fileManagerUnmountBusy: CocoaError.Code { fatalError() }
    public static var fileManagerUnmountBusyError: CocoaError.Code { fatalError() }
    public static var fileManagerUnmountUnknown: CocoaError.Code { fatalError() }
    public static var fileManagerUnmountUnknownError: CocoaError.Code { fatalError() }
    public static var fileNoSuchFile: CocoaError.Code { fatalError() }
    public static var fileNoSuchFileError: CocoaError.Code { fatalError() }
    public static var fileReadCorruptFile: CocoaError.Code { fatalError() }
    public static var fileReadCorruptFileError: CocoaError.Code { fatalError() }
    public static var fileReadInapplicableStringEncoding: CocoaError.Code { fatalError() }
    public static var fileReadInapplicableStringEncodingError: CocoaError.Code { fatalError() }
    public static var fileReadInvalidFileName: CocoaError.Code { fatalError() }
    public static var fileReadInvalidFileNameError: CocoaError.Code { fatalError() }
    public static var fileReadNoPermission: CocoaError.Code { fatalError() }
    public static var fileReadNoPermissionError: CocoaError.Code { fatalError() }
    public static var fileReadNoSuchFile: CocoaError.Code { fatalError() }
    public static var fileReadNoSuchFileError: CocoaError.Code { fatalError() }
    public static var fileReadTooLarge: CocoaError.Code { fatalError() }
    public static var fileReadTooLargeError: CocoaError.Code { fatalError() }
    public static var fileReadUnknown: CocoaError.Code { fatalError() }
    public static var fileReadUnknownError: CocoaError.Code { fatalError() }
    public static var fileReadUnknownStringEncoding: CocoaError.Code { fatalError() }
    public static var fileReadUnknownStringEncodingError: CocoaError.Code { fatalError() }
    public static var fileReadUnsupportedScheme: CocoaError.Code { fatalError() }
    public static var fileReadUnsupportedSchemeError: CocoaError.Code { fatalError() }
    public static var fileWriteFileExists: CocoaError.Code { fatalError() }
    public static var fileWriteFileExistsError: CocoaError.Code { fatalError() }
    public static var fileWriteInapplicableStringEncoding: CocoaError.Code { fatalError() }
    public static var fileWriteInapplicableStringEncodingError: CocoaError.Code { fatalError() }
    public static var fileWriteInvalidFileName: CocoaError.Code { fatalError() }
    public static var fileWriteInvalidFileNameError: CocoaError.Code { fatalError() }
    public static var fileWriteNoPermission: CocoaError.Code { fatalError() }
    public static var fileWriteNoPermissionError: CocoaError.Code { fatalError() }
    public static var fileWriteOutOfSpace: CocoaError.Code { fatalError() }
    public static var fileWriteOutOfSpaceError: CocoaError.Code { fatalError() }
    public static var fileWriteUnknown: CocoaError.Code { fatalError() }
    public static var fileWriteUnknownError: CocoaError.Code { fatalError() }
    public static var fileWriteUnsupportedScheme: CocoaError.Code { fatalError() }
    public static var fileWriteUnsupportedSchemeError: CocoaError.Code { fatalError() }
    public static var fileWriteVolumeReadOnly: CocoaError.Code { fatalError() }
    public static var fileWriteVolumeReadOnlyError: CocoaError.Code { fatalError() }
    public static var formatting: CocoaError.Code { fatalError() }
    public static var formattingError: CocoaError.Code { fatalError() }
    public init(_ code: Self.Code, userInfo: [String : Any]) { fatalError() }
    public var isCoderError: Bool { get { fatalError() } }
    public var isExecutableError: Bool { get { fatalError() } }
    public var isFileError: Bool { get { fatalError() } }
    public var isFormattingError: Bool { get { fatalError() } }
    public var isPropertyListError: Bool { get { fatalError() } }
    public var isUbiquitousFileError: Bool { get { fatalError() } }
    public var isUserActivityError: Bool { get { fatalError() } }
    public var isValidationError: Bool { get { fatalError() } }
    public var isXPCConnectionError: Bool { get { fatalError() } }
    public static var keyValueValidation: CocoaError.Code { fatalError() }
    public static var keyValueValidationError: CocoaError.Code { fatalError() }
    public var localizedDescription: String { get { fatalError() } }
    public static var propertyListReadCorrupt: CocoaError.Code { fatalError() }
    public static var propertyListReadCorruptError: CocoaError.Code { fatalError() }
    public static var propertyListReadStream: CocoaError.Code { fatalError() }
    public static var propertyListReadStreamError: CocoaError.Code { fatalError() }
    public static var propertyListReadUnknownVersion: CocoaError.Code { fatalError() }
    public static var propertyListReadUnknownVersionError: CocoaError.Code { fatalError() }
    public static var propertyListWriteInvalid: CocoaError.Code { fatalError() }
    public static var propertyListWriteInvalidError: CocoaError.Code { fatalError() }
    public static var propertyListWriteStream: CocoaError.Code { fatalError() }
    public static var propertyListWriteStreamError: CocoaError.Code { fatalError() }
    public static var ubiquitousFileNotUploadedDueToQuota: CocoaError.Code { fatalError() }
    public static var ubiquitousFileNotUploadedDueToQuotaError: CocoaError.Code { fatalError() }
    public static var ubiquitousFileUbiquityServerNotAvailable: CocoaError.Code { fatalError() }
    public static var ubiquitousFileUnavailable: CocoaError.Code { fatalError() }
    public static var ubiquitousFileUnavailableError: CocoaError.Code { fatalError() }
    public static var userActivityConnectionUnavailable: CocoaError.Code { fatalError() }
    public static var userActivityConnectionUnavailableError: CocoaError.Code { fatalError() }
    public static var userActivityHandoffFailed: CocoaError.Code { fatalError() }
    public static var userActivityHandoffFailedError: CocoaError.Code { fatalError() }
    public static var userActivityHandoffUserInfoTooLarge: CocoaError.Code { fatalError() }
    public static var userActivityHandoffUserInfoTooLargeError: CocoaError.Code { fatalError() }
    public static var userActivityRemoteApplicationTimedOut: CocoaError.Code { fatalError() }
    public static var userActivityRemoteApplicationTimedOutError: CocoaError.Code { fatalError() }
    public static var userCancelled: CocoaError.Code { fatalError() }
    public static var userCancelledError: CocoaError.Code { fatalError() }
    public var userInfo: [String : Any] { get { fatalError() } }
    public static var xpcConnectionInterrupted: CocoaError.Code { fatalError() }
    public static var xpcConnectionInvalid: CocoaError.Code { fatalError() }
    public static var xpcConnectionReplyInvalid: CocoaError.Code { fatalError() }
}

public extension CocoaError.Code {
    public static var coderReadCorruptError: CocoaError.Code { fatalError() }
    public static var coderValueNotFoundError: CocoaError.Code { fatalError() }
    public static var executableArchitectureMismatchError: CocoaError.Code { fatalError() }
    public static var executableLink: CocoaError.Code { fatalError() }
    public static var executableLinkError: CocoaError.Code { fatalError() }
    public static var executableLoad: CocoaError.Code { fatalError() }
    public static var executableLoadError: CocoaError.Code { fatalError() }
    public static var executableNotLoadableError: CocoaError.Code { fatalError() }
    public static var executableRuntimeMismatchError: CocoaError.Code { fatalError() }
    public static var featureUnsupportedError: CocoaError.Code { fatalError() }
    public static var fileLocking: CocoaError.Code { fatalError() }
    public static var fileLockingError: CocoaError.Code { fatalError() }
    public static var fileManagerUnmountBusyError: CocoaError.Code { fatalError() }
    public static var fileManagerUnmountUnknownError: CocoaError.Code { fatalError() }
    public static var fileNoSuchFileError: CocoaError.Code { fatalError() }
    public static var fileReadCorruptFileError: CocoaError.Code { fatalError() }
    public static var fileReadInapplicableStringEncodingError: CocoaError.Code { fatalError() }
    public static var fileReadInvalidFileNameError: CocoaError.Code { fatalError() }
    public static var fileReadNoPermissionError: CocoaError.Code { fatalError() }
    public static var fileReadNoSuchFileError: CocoaError.Code { fatalError() }
    public static var fileReadTooLarge: CocoaError.Code { fatalError() }
    public static var fileReadTooLargeError: CocoaError.Code { fatalError() }
    public static var fileReadUnknownError: CocoaError.Code { fatalError() }
    public static var fileReadUnknownStringEncoding: CocoaError.Code { fatalError() }
    public static var fileReadUnknownStringEncodingError: CocoaError.Code { fatalError() }
    public static var fileReadUnsupportedSchemeError: CocoaError.Code { fatalError() }
    public static var fileWriteFileExistsError: CocoaError.Code { fatalError() }
    public static var fileWriteInapplicableStringEncodingError: CocoaError.Code { fatalError() }
    public static var fileWriteInvalidFileNameError: CocoaError.Code { fatalError() }
    public static var fileWriteNoPermissionError: CocoaError.Code { fatalError() }
    public static var fileWriteOutOfSpaceError: CocoaError.Code { fatalError() }
    public static var fileWriteUnknownError: CocoaError.Code { fatalError() }
    public static var fileWriteUnsupportedSchemeError: CocoaError.Code { fatalError() }
    public static var fileWriteVolumeReadOnlyError: CocoaError.Code { fatalError() }
    public static var formattingError: CocoaError.Code { fatalError() }
    public static var keyValueValidation: CocoaError.Code { fatalError() }
    public static var keyValueValidationError: CocoaError.Code { fatalError() }
    public static var propertyListReadCorruptError: CocoaError.Code { fatalError() }
    public static var propertyListReadStreamError: CocoaError.Code { fatalError() }
    public static var propertyListReadUnknownVersionError: CocoaError.Code { fatalError() }
    public static var propertyListWriteInvalidError: CocoaError.Code { fatalError() }
    public static var propertyListWriteStreamError: CocoaError.Code { fatalError() }
    public static var ubiquitousFileNotUploadedDueToQuota: CocoaError.Code { fatalError() }
    public static var ubiquitousFileNotUploadedDueToQuotaError: CocoaError.Code { fatalError() }
    public static var ubiquitousFileUbiquityServerNotAvailable: CocoaError.Code { fatalError() }
    public static var ubiquitousFileUnavailable: CocoaError.Code { fatalError() }
    public static var ubiquitousFileUnavailableError: CocoaError.Code { fatalError() }
    public static var userActivityConnectionUnavailable: CocoaError.Code { fatalError() }
    public static var userActivityConnectionUnavailableError: CocoaError.Code { fatalError() }
    public static var userActivityHandoffFailed: CocoaError.Code { fatalError() }
    public static var userActivityHandoffFailedError: CocoaError.Code { fatalError() }
    public static var userActivityHandoffUserInfoTooLarge: CocoaError.Code { fatalError() }
    public static var userActivityHandoffUserInfoTooLargeError: CocoaError.Code { fatalError() }
    public static var userActivityRemoteApplicationTimedOut: CocoaError.Code { fatalError() }
    public static var userActivityRemoteApplicationTimedOutError: CocoaError.Code { fatalError() }
    public static var userCancelledError: CocoaError.Code { fatalError() }
    public static var xpcConnectionReplyInvalid: CocoaError.Code { fatalError() }
}

public extension ComparableComparator {
    public func compare(_ lhs: Compared, _ rhs: Compared) -> ComparisonResult { fatalError() }
    public init(order: SortOrder) { fatalError() }
    public var order: SortOrder { fatalError() }
}

public extension CurrencyFormatStyleConfiguration.Presentation {
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public static var fullName: CurrencyFormatStyleConfiguration.Presentation { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public static var isoCode: CurrencyFormatStyleConfiguration.Presentation { fatalError() }
    public static var narrow: CurrencyFormatStyleConfiguration.Presentation { fatalError() }
    public static var standard: CurrencyFormatStyleConfiguration.Presentation { fatalError() }
}

public extension CurrencyFormatStyleConfiguration.SignDisplayStrategy {
    public static var accounting: CurrencyFormatStyleConfiguration.SignDisplayStrategy { fatalError() }
    public static func accountingAlways(showZero: Bool) -> CurrencyFormatStyleConfiguration.SignDisplayStrategy { fatalError() }
    public static func always(showZero: Bool) -> CurrencyFormatStyleConfiguration.SignDisplayStrategy { fatalError() }
    public static var automatic: CurrencyFormatStyleConfiguration.SignDisplayStrategy { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public static var never: CurrencyFormatStyleConfiguration.SignDisplayStrategy { fatalError() }
}

public extension Data {
    public func advanced(by amount: Int) -> Data { fatalError() }
    public mutating func append(_ bytes: UnsafePointer<UInt8>, count: Int) { fatalError() }
    public func base64EncodedData(options: Data.Base64EncodingOptions) -> Data { fatalError() }
    public func copyBytes<DestinationType>(to ptr: UnsafeMutableBufferPointer<DestinationType>) -> Int { fatalError() }
    public func copyBytes(to pointer: UnsafeMutablePointer<UInt8>, count: Int) { fatalError() }
    public func copyBytes<DestinationType>(to buffer: UnsafeMutableBufferPointer<DestinationType>, from range: Range<Data.Index>?) -> Int { fatalError() }
    public func enumerateBytes(_ block: (UnsafeBufferPointer<UInt8>, Data.Index, inout Bool) -> Void) { fatalError() }
    public init<SourceType>(buffer: UnsafeMutableBufferPointer<SourceType>) { fatalError() }
    public init(bytes: ArraySlice<UInt8>) { fatalError() }
    public init(bytes: UnsafeRawPointer, count: Int) { fatalError() }
    public init(bytesNoCopy bytes: UnsafeMutableRawPointer, count: Int, deallocator: Data.Deallocator) { fatalError() }
    public init(capacity: Int) { fatalError() }
    public init(contentsOf url: URL, options: Data.ReadingOptions) throws { fatalError() }
    public init(referencing reference: NSData) { fatalError() }
    public func range(of dataToFind: Data, options: Data.SearchOptions, in range: Range<Data.Index>?) -> Range<Data.Index>? { fatalError() }
    public mutating func replaceSubrange(_ subrange: Range<Data.Index>, with bytes: UnsafeRawPointer, count cnt: Int) { fatalError() }
    public mutating func resetBytes(in range: Range<Data.Index>) { fatalError() }
    public func write(to url: URL, options: Data.WritingOptions) throws { fatalError() }
}

public extension Date {
    public func ISO8601Format(_ style: Date.ISO8601FormatStyle) -> String { fatalError() }
    public func advanced(by n: TimeInterval) -> Date { fatalError() }
    public func compare(_ other: Date) -> ComparisonResult { fatalError() }
    public var customPlaygroundQuickLook: PlaygroundQuickLook { get { fatalError() } }
    public func distance(to other: Date) -> TimeInterval { fatalError() }
    public init(timeInterval: TimeInterval, since date: Date) { fatalError() }
    public static var timeIntervalBetween1970AndReferenceDate: Double { fatalError() }
}

public extension Date.AnchoredRelativeFormatStyle {
    public var allowedFields: Set<Date.AnchoredRelativeFormatStyle.Field> { get { fatalError() } set { fatalError() } }
    public var anchor: Date { fatalError() }
    public var calendar: Calendar { get { fatalError() } set { fatalError() } }
    public var capitalizationContext: FormatStyleCapitalizationContext { get { fatalError() } set { fatalError() } }
    public func discreteInput(after input: Date) -> Date? { fatalError() }
    public func discreteInput(before input: Date) -> Date? { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func format(_ input: Date) -> String { fatalError() }
    public init(anchor: Date, allowedFields: Set<Date.AnchoredRelativeFormatStyle.Field>, presentation: Date.AnchoredRelativeFormatStyle.Presentation, unitsStyle: Date.AnchoredRelativeFormatStyle.UnitsStyle, locale: Locale, calendar: Calendar, capitalizationContext: FormatStyleCapitalizationContext) { fatalError() }
    public init(anchor: Date, presentation: Date.AnchoredRelativeFormatStyle.Presentation, unitsStyle: Date.AnchoredRelativeFormatStyle.UnitsStyle, locale: Locale, calendar: Calendar, capitalizationContext: FormatStyleCapitalizationContext) { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public func input(after input: Date) -> Date? { fatalError() }
    public func input(before input: Date) -> Date? { fatalError() }
    public var locale: Locale { get { fatalError() } set { fatalError() } }
    public func locale(_ locale: Locale) -> Date.AnchoredRelativeFormatStyle { fatalError() }
    public var presentation: Date.AnchoredRelativeFormatStyle.Presentation { get { fatalError() } set { fatalError() } }
    public var unitsStyle: Date.AnchoredRelativeFormatStyle.UnitsStyle { get { fatalError() } set { fatalError() } }
}

public extension Date.AttributedStyle {
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func format(_ value: Date) -> AttributedString { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public func locale(_ locale: Locale) -> Date.AttributedStyle { fatalError() }
}

public extension Date.ComponentsFormatStyle {
    public func discreteInput(after input: Range<Date>) -> Range<Date>? { fatalError() }
    public func discreteInput(before input: Range<Date>) -> Range<Date>? { fatalError() }
    public func input(after input: Range<Date>) -> Range<Date>? { fatalError() }
    public func input(before input: Range<Date>) -> Range<Date>? { fatalError() }
}

public extension Date.FormatString {
    public init(stringInterpolation: Date.FormatString.StringInterpolation) { fatalError() }
    public init(stringLiteral value: String) { fatalError() }
}

public extension Date.FormatString.StringInterpolation {
    public mutating func appendInterpolation(cyclicYear: Date.FormatStyle.Symbol.CyclicYear) { fatalError() }
    public mutating func appendInterpolation(day: Date.FormatStyle.Symbol.Day) { fatalError() }
    public mutating func appendInterpolation(dayOfYear: Date.FormatStyle.Symbol.DayOfYear) { fatalError() }
    public mutating func appendInterpolation(dayPeriod: Date.FormatStyle.Symbol.DayPeriod) { fatalError() }
    public mutating func appendInterpolation(era: Date.FormatStyle.Symbol.Era) { fatalError() }
    public mutating func appendInterpolation(hour: Date.FormatStyle.Symbol.VerbatimHour) { fatalError() }
    public mutating func appendInterpolation(minute: Date.FormatStyle.Symbol.Minute) { fatalError() }
    public mutating func appendInterpolation(month: Date.FormatStyle.Symbol.Month) { fatalError() }
    public mutating func appendInterpolation(quarter: Date.FormatStyle.Symbol.Quarter) { fatalError() }
    public mutating func appendInterpolation(second: Date.FormatStyle.Symbol.Second) { fatalError() }
    public mutating func appendInterpolation(secondFraction: Date.FormatStyle.Symbol.SecondFraction) { fatalError() }
    public mutating func appendInterpolation(standaloneMonth: Date.FormatStyle.Symbol.StandaloneMonth) { fatalError() }
    public mutating func appendInterpolation(standaloneQuarter: Date.FormatStyle.Symbol.StandaloneQuarter) { fatalError() }
    public mutating func appendInterpolation(standaloneWeekday: Date.FormatStyle.Symbol.StandaloneWeekday) { fatalError() }
    public mutating func appendInterpolation(timeZone: Date.FormatStyle.Symbol.TimeZone) { fatalError() }
    public mutating func appendInterpolation(week: Date.FormatStyle.Symbol.Week) { fatalError() }
    public mutating func appendInterpolation(weekday: Date.FormatStyle.Symbol.Weekday) { fatalError() }
    public mutating func appendInterpolation(year: Date.FormatStyle.Symbol.Year) { fatalError() }
    public mutating func appendInterpolation(yearForWeekOfYear: Date.FormatStyle.Symbol.YearForWeekOfYear) { fatalError() }
    public mutating func appendLiteral(_ literal: String) { fatalError() }
    public init(literalCapacity: Int, interpolationCount: Int) { fatalError() }
}

public extension Date.FormatStyle {
    public var attributed: Date.AttributedStyle { get { fatalError() } }
    public var attributedStyle: Date.FormatStyle.Attributed { get { fatalError() } }
    public var calendar: Calendar { fatalError() }
    public var capitalizationContext: FormatStyleCapitalizationContext { fatalError() }
    public func consuming(_ input: String, startingAt index: String.Index, in bounds: Range<String.Index>) throws -> (upperBound: String.Index, output: Date)? { fatalError() }
    public static var dateTime: Date.FormatStyle { fatalError() }
    public func day(_ format: Date.FormatStyle.Symbol.Day) -> Date.FormatStyle { fatalError() }
    public func dayOfYear(_ format: Date.FormatStyle.Symbol.DayOfYear) -> Date.FormatStyle { fatalError() }
    public func discreteInput(after input: Date) -> Date? { fatalError() }
    public func discreteInput(before input: Date) -> Date? { fatalError() }
    public func era(_ format: Date.FormatStyle.Symbol.Era) -> Date.FormatStyle { fatalError() }
    public func hour(_ format: Date.FormatStyle.Symbol.Hour) -> Date.FormatStyle { fatalError() }
    public init(date: Date.FormatStyle.DateStyle?, time: Date.FormatStyle.TimeStyle?, locale: Locale, calendar: Calendar, timeZone: TimeZone, capitalizationContext: FormatStyleCapitalizationContext) { fatalError() }
    public func input(after input: Date) -> Date? { fatalError() }
    public func input(before input: Date) -> Date? { fatalError() }
    public var locale: Locale { fatalError() }
    public func locale(_ locale: Locale) -> Date.FormatStyle { fatalError() }
    public func minute(_ format: Date.FormatStyle.Symbol.Minute) -> Date.FormatStyle { fatalError() }
    public func month(_ format: Date.FormatStyle.Symbol.Month) -> Date.FormatStyle { fatalError() }
    public func parse(_ value: String) throws -> Date { fatalError() }
    public var parseStrategy: Date.FormatStyle { get { fatalError() } }
    public func quarter(_ format: Date.FormatStyle.Symbol.Quarter) -> Date.FormatStyle { fatalError() }
    public func second(_ format: Date.FormatStyle.Symbol.Second) -> Date.FormatStyle { fatalError() }
    public func secondFraction(_ format: Date.FormatStyle.Symbol.SecondFraction) -> Date.FormatStyle { fatalError() }
    public func week(_ format: Date.FormatStyle.Symbol.Week) -> Date.FormatStyle { fatalError() }
    public func weekday(_ format: Date.FormatStyle.Symbol.Weekday) -> Date.FormatStyle { fatalError() }
    public func year(_ format: Date.FormatStyle.Symbol.Year) -> Date.FormatStyle { fatalError() }
}

public extension Date.FormatStyle.Attributed {
    public func day(_ format: Date.FormatStyle.Symbol.Day) -> Date.FormatStyle.Attributed { fatalError() }
    public func dayOfYear(_ format: Date.FormatStyle.Symbol.DayOfYear) -> Date.FormatStyle.Attributed { fatalError() }
    public func discreteInput(after input: Date) -> Date? { fatalError() }
    public func discreteInput(before input: Date) -> Date? { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func era(_ format: Date.FormatStyle.Symbol.Era) -> Date.FormatStyle.Attributed { fatalError() }
    public func format(_ value: Date) -> AttributedString { fatalError() }
    public func hour(_ format: Date.FormatStyle.Symbol.Hour) -> Date.FormatStyle.Attributed { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public func input(after input: Date) -> Date? { fatalError() }
    public func input(before input: Date) -> Date? { fatalError() }
    public func locale(_ locale: Locale) -> Date.FormatStyle.Attributed { fatalError() }
    public func minute(_ format: Date.FormatStyle.Symbol.Minute) -> Date.FormatStyle.Attributed { fatalError() }
    public func month(_ format: Date.FormatStyle.Symbol.Month) -> Date.FormatStyle.Attributed { fatalError() }
    public func quarter(_ format: Date.FormatStyle.Symbol.Quarter) -> Date.FormatStyle.Attributed { fatalError() }
    public func second(_ format: Date.FormatStyle.Symbol.Second) -> Date.FormatStyle.Attributed { fatalError() }
    public func secondFraction(_ format: Date.FormatStyle.Symbol.SecondFraction) -> Date.FormatStyle.Attributed { fatalError() }
    public subscript<T>(dynamicMember key: WritableKeyPath<Date.FormatStyle, T>) -> T { get { fatalError() } set { fatalError() } }
    public func timeZone(_ format: Date.FormatStyle.Symbol.TimeZone) -> Date.FormatStyle.Attributed { fatalError() }
    public func week(_ format: Date.FormatStyle.Symbol.Week) -> Date.FormatStyle.Attributed { fatalError() }
    public func weekday(_ format: Date.FormatStyle.Symbol.Weekday) -> Date.FormatStyle.Attributed { fatalError() }
    public func year(_ format: Date.FormatStyle.Symbol.Year) -> Date.FormatStyle.Attributed { fatalError() }
}

public extension Date.FormatStyle.DateStyle {
    public static var complete: Date.FormatStyle.DateStyle { fatalError() }
    public static var omitted: Date.FormatStyle.DateStyle { fatalError() }
}

public extension Date.FormatStyle.Symbol.CyclicYear {
    public static var abbreviated: Date.FormatStyle.Symbol.CyclicYear { fatalError() }
    public static var narrow: Date.FormatStyle.Symbol.CyclicYear { fatalError() }
    public static var omitted: Date.FormatStyle.Symbol.CyclicYear { fatalError() }
    public static var wide: Date.FormatStyle.Symbol.CyclicYear { fatalError() }
}

public extension Date.FormatStyle.Symbol.Day {
    public static var defaultDigits: Date.FormatStyle.Symbol.Day { fatalError() }
    public static func julianModified(minimumLength: Int) -> Date.FormatStyle.Symbol.Day { fatalError() }
    public static var omitted: Date.FormatStyle.Symbol.Day { fatalError() }
    public static var ordinalOfDayInMonth: Date.FormatStyle.Symbol.Day { fatalError() }
    public static var twoDigits: Date.FormatStyle.Symbol.Day { fatalError() }
}

public extension Date.FormatStyle.Symbol.DayOfYear {
    public static var defaultDigits: Date.FormatStyle.Symbol.DayOfYear { fatalError() }
    public static var omitted: Date.FormatStyle.Symbol.DayOfYear { fatalError() }
    public static var threeDigits: Date.FormatStyle.Symbol.DayOfYear { fatalError() }
    public static var twoDigits: Date.FormatStyle.Symbol.DayOfYear { fatalError() }
}

public extension Date.FormatStyle.Symbol.DayPeriod {
    public static func conversational(_ width: Date.FormatStyle.Symbol.DayPeriod.Width) -> Date.FormatStyle.Symbol.DayPeriod { fatalError() }
    public static var omitted: Date.FormatStyle.Symbol.DayPeriod { fatalError() }
    public static func standard(_ width: Date.FormatStyle.Symbol.DayPeriod.Width) -> Date.FormatStyle.Symbol.DayPeriod { fatalError() }
    public static func with12s(_ width: Date.FormatStyle.Symbol.DayPeriod.Width) -> Date.FormatStyle.Symbol.DayPeriod { fatalError() }
}

public extension Date.FormatStyle.Symbol.Era {
    public static var abbreviated: Date.FormatStyle.Symbol.Era { fatalError() }
    public static var narrow: Date.FormatStyle.Symbol.Era { fatalError() }
    public static var omitted: Date.FormatStyle.Symbol.Era { fatalError() }
    public static var wide: Date.FormatStyle.Symbol.Era { fatalError() }
}

public extension Date.FormatStyle.Symbol.Hour {
    public static func conversationalDefaultDigits(amPM: Date.FormatStyle.Symbol.Hour.AMPMStyle) -> Date.FormatStyle.Symbol.Hour { fatalError() }
    public static func conversationalTwoDigits(amPM: Date.FormatStyle.Symbol.Hour.AMPMStyle) -> Date.FormatStyle.Symbol.Hour { fatalError() }
    public static func defaultDigits(amPM: Date.FormatStyle.Symbol.Hour.AMPMStyle) -> Date.FormatStyle.Symbol.Hour { fatalError() }
    public static var defaultDigitsNoAMPM: Date.FormatStyle.Symbol.Hour { fatalError() }
    public static var omitted: Date.FormatStyle.Symbol.Hour { fatalError() }
    public static func twoDigits(amPM: Date.FormatStyle.Symbol.Hour.AMPMStyle) -> Date.FormatStyle.Symbol.Hour { fatalError() }
    public static var twoDigitsNoAMPM: Date.FormatStyle.Symbol.Hour { fatalError() }
}

public extension Date.FormatStyle.Symbol.Hour.AMPMStyle {
    public static var abbreviated: Date.FormatStyle.Symbol.Hour.AMPMStyle { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public static var narrow: Date.FormatStyle.Symbol.Hour.AMPMStyle { fatalError() }
    public static var omitted: Date.FormatStyle.Symbol.Hour.AMPMStyle { fatalError() }
    public static var wide: Date.FormatStyle.Symbol.Hour.AMPMStyle { fatalError() }
}

public extension Date.FormatStyle.Symbol.Minute {
    public static var defaultDigits: Date.FormatStyle.Symbol.Minute { fatalError() }
    public static var omitted: Date.FormatStyle.Symbol.Minute { fatalError() }
    public static var twoDigits: Date.FormatStyle.Symbol.Minute { fatalError() }
}

public extension Date.FormatStyle.Symbol.Month {
    public static var abbreviated: Date.FormatStyle.Symbol.Month { fatalError() }
    public static var defaultDigits: Date.FormatStyle.Symbol.Month { fatalError() }
    public static var narrow: Date.FormatStyle.Symbol.Month { fatalError() }
    public static var omitted: Date.FormatStyle.Symbol.Month { fatalError() }
    public static var twoDigits: Date.FormatStyle.Symbol.Month { fatalError() }
    public static var wide: Date.FormatStyle.Symbol.Month { fatalError() }
}

public extension Date.FormatStyle.Symbol.Quarter {
    public static var abbreviated: Date.FormatStyle.Symbol.Quarter { fatalError() }
    public static var narrow: Date.FormatStyle.Symbol.Quarter { fatalError() }
    public static var omitted: Date.FormatStyle.Symbol.Quarter { fatalError() }
    public static var oneDigit: Date.FormatStyle.Symbol.Quarter { fatalError() }
    public static var twoDigits: Date.FormatStyle.Symbol.Quarter { fatalError() }
    public static var wide: Date.FormatStyle.Symbol.Quarter { fatalError() }
}

public extension Date.FormatStyle.Symbol.Second {
    public static var defaultDigits: Date.FormatStyle.Symbol.Second { fatalError() }
    public static var omitted: Date.FormatStyle.Symbol.Second { fatalError() }
    public static var twoDigits: Date.FormatStyle.Symbol.Second { fatalError() }
}

public extension Date.FormatStyle.Symbol.SecondFraction {
    public static func fractional(_ val: Int) -> Date.FormatStyle.Symbol.SecondFraction { fatalError() }
    public static func milliseconds(_ val: Int) -> Date.FormatStyle.Symbol.SecondFraction { fatalError() }
    public static var omitted: Date.FormatStyle.Symbol.SecondFraction { fatalError() }
}

public extension Date.FormatStyle.Symbol.StandaloneMonth {
    public static var abbreviated: Date.FormatStyle.Symbol.StandaloneMonth { fatalError() }
    public static var defaultDigits: Date.FormatStyle.Symbol.StandaloneMonth { fatalError() }
    public static var narrow: Date.FormatStyle.Symbol.StandaloneMonth { fatalError() }
    public static var twoDigits: Date.FormatStyle.Symbol.StandaloneMonth { fatalError() }
    public static var wide: Date.FormatStyle.Symbol.StandaloneMonth { fatalError() }
}

public extension Date.FormatStyle.Symbol.StandaloneQuarter {
    public static var abbreviated: Date.FormatStyle.Symbol.StandaloneQuarter { fatalError() }
    public static var narrow: Date.FormatStyle.Symbol.StandaloneQuarter { fatalError() }
    public static var oneDigit: Date.FormatStyle.Symbol.StandaloneQuarter { fatalError() }
    public static var twoDigits: Date.FormatStyle.Symbol.StandaloneQuarter { fatalError() }
    public static var wide: Date.FormatStyle.Symbol.StandaloneQuarter { fatalError() }
}

public extension Date.FormatStyle.Symbol.StandaloneWeekday {
    public static var abbreviated: Date.FormatStyle.Symbol.StandaloneWeekday { fatalError() }
    public static var narrow: Date.FormatStyle.Symbol.StandaloneWeekday { fatalError() }
    public static var oneDigit: Date.FormatStyle.Symbol.StandaloneWeekday { fatalError() }
    public static var short: Date.FormatStyle.Symbol.StandaloneWeekday { fatalError() }
    public static var wide: Date.FormatStyle.Symbol.StandaloneWeekday { fatalError() }
}

public extension Date.FormatStyle.Symbol.TimeZone {
    public static var exemplarLocation: Date.FormatStyle.Symbol.TimeZone { fatalError() }
    public static var genericLocation: Date.FormatStyle.Symbol.TimeZone { fatalError() }
    public static func genericName(_ width: Date.FormatStyle.Symbol.TimeZone.Width) -> Date.FormatStyle.Symbol.TimeZone { fatalError() }
    public static func identifier(_ width: Date.FormatStyle.Symbol.TimeZone.Width) -> Date.FormatStyle.Symbol.TimeZone { fatalError() }
    public static func iso8601(_ width: Date.FormatStyle.Symbol.TimeZone.Width) -> Date.FormatStyle.Symbol.TimeZone { fatalError() }
    public static func localizedGMT(_ width: Date.FormatStyle.Symbol.TimeZone.Width) -> Date.FormatStyle.Symbol.TimeZone { fatalError() }
    public static var omitted: Date.FormatStyle.Symbol.TimeZone { fatalError() }
    public static func specificName(_ width: Date.FormatStyle.Symbol.TimeZone.Width) -> Date.FormatStyle.Symbol.TimeZone { fatalError() }
}

public extension Date.FormatStyle.Symbol.VerbatimHour {
    public static func defaultDigits(clock: Date.FormatStyle.Symbol.VerbatimHour.Clock, hourCycle: Date.FormatStyle.Symbol.VerbatimHour.HourCycle) -> Date.FormatStyle.Symbol.VerbatimHour { fatalError() }
    public static func twoDigits(clock: Date.FormatStyle.Symbol.VerbatimHour.Clock, hourCycle: Date.FormatStyle.Symbol.VerbatimHour.HourCycle) -> Date.FormatStyle.Symbol.VerbatimHour { fatalError() }
}

public extension Date.FormatStyle.Symbol.VerbatimHour.Clock {
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public static var twelveHour: Date.FormatStyle.Symbol.VerbatimHour.Clock { fatalError() }
    public static var twentyFourHour: Date.FormatStyle.Symbol.VerbatimHour.Clock { fatalError() }
}

public extension Date.FormatStyle.Symbol.VerbatimHour.HourCycle {
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public static var oneBased: Date.FormatStyle.Symbol.VerbatimHour.HourCycle { fatalError() }
    public static var zeroBased: Date.FormatStyle.Symbol.VerbatimHour.HourCycle { fatalError() }
}

public extension Date.FormatStyle.Symbol.Week {
    public static var defaultDigits: Date.FormatStyle.Symbol.Week { fatalError() }
    public static var omitted: Date.FormatStyle.Symbol.Week { fatalError() }
    public static var twoDigits: Date.FormatStyle.Symbol.Week { fatalError() }
    public static var weekOfMonth: Date.FormatStyle.Symbol.Week { fatalError() }
}

public extension Date.FormatStyle.Symbol.Weekday {
    public static var abbreviated: Date.FormatStyle.Symbol.Weekday { fatalError() }
    public static var narrow: Date.FormatStyle.Symbol.Weekday { fatalError() }
    public static var omitted: Date.FormatStyle.Symbol.Weekday { fatalError() }
    public static var oneDigit: Date.FormatStyle.Symbol.Weekday { fatalError() }
    public static var short: Date.FormatStyle.Symbol.Weekday { fatalError() }
    public static var twoDigits: Date.FormatStyle.Symbol.Weekday { fatalError() }
    public static var wide: Date.FormatStyle.Symbol.Weekday { fatalError() }
}

public extension Date.FormatStyle.Symbol.Year {
    public static var defaultDigits: Date.FormatStyle.Symbol.Year { fatalError() }
    public static func extended(minimumLength: Int) -> Date.FormatStyle.Symbol.Year { fatalError() }
    public static var omitted: Date.FormatStyle.Symbol.Year { fatalError() }
    public static func padded(_ length: Int) -> Date.FormatStyle.Symbol.Year { fatalError() }
    public static func relatedGregorian(minimumLength: Int) -> Date.FormatStyle.Symbol.Year { fatalError() }
    public static var twoDigits: Date.FormatStyle.Symbol.Year { fatalError() }
}

public extension Date.FormatStyle.Symbol.YearForWeekOfYear {
    public static var defaultDigits: Date.FormatStyle.Symbol.YearForWeekOfYear { fatalError() }
    public static var omitted: Date.FormatStyle.Symbol.YearForWeekOfYear { fatalError() }
    public static func padded(_ length: Int) -> Date.FormatStyle.Symbol.YearForWeekOfYear { fatalError() }
    public static var twoDigits: Date.FormatStyle.Symbol.YearForWeekOfYear { fatalError() }
}

public extension Date.FormatStyle.TimeStyle {
    public static var complete: Date.FormatStyle.TimeStyle { fatalError() }
    public static var omitted: Date.FormatStyle.TimeStyle { fatalError() }
    public static var shortened: Date.FormatStyle.TimeStyle { fatalError() }
    public static var standard: Date.FormatStyle.TimeStyle { fatalError() }
}

public extension Date.ISO8601FormatStyle {
    public func consuming(_ input: String, startingAt index: String.Index, in bounds: Range<String.Index>) throws -> (upperBound: String.Index, output: Date)? { fatalError() }
    public var dateSeparator: Date.ISO8601FormatStyle.DateSeparator { get { fatalError() } }
    public func dateSeparator(_ separator: Date.ISO8601FormatStyle.DateSeparator) -> Date.ISO8601FormatStyle { fatalError() }
    public var dateTimeSeparator: Date.ISO8601FormatStyle.DateTimeSeparator { get { fatalError() } }
    public func dateTimeSeparator(_ separator: Date.ISO8601FormatStyle.DateTimeSeparator) -> Date.ISO8601FormatStyle { fatalError() }
    public func day() -> Date.ISO8601FormatStyle { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func format(_ value: Date) -> String { fatalError() }
    public var includingFractionalSeconds: Bool { get { fatalError() } }
    public init(dateSeparator: Date.ISO8601FormatStyle.DateSeparator, dateTimeSeparator: Date.ISO8601FormatStyle.DateTimeSeparator, timeSeparator: Date.ISO8601FormatStyle.TimeSeparator, timeZoneSeparator: Date.ISO8601FormatStyle.TimeZoneSeparator, includingFractionalSeconds: Bool, timeZone: TimeZone) { fatalError() }
    public init(dateSeparator: Date.ISO8601FormatStyle.DateSeparator, dateTimeSeparator: Date.ISO8601FormatStyle.DateTimeSeparator, timeZone: TimeZone) { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public static var iso8601: Date.ISO8601FormatStyle { fatalError() }
    public static func iso8601(timeZone: TimeZone, includingFractionalSeconds: Bool, dateSeparator: Date.ISO8601FormatStyle.DateSeparator, dateTimeSeparator: Date.ISO8601FormatStyle.DateTimeSeparator, timeSeparator: Date.ISO8601FormatStyle.TimeSeparator) -> Self { fatalError() }
    public static func iso8601Date(timeZone: TimeZone, dateSeparator: Date.ISO8601FormatStyle.DateSeparator) -> Self { fatalError() }
    public static func iso8601WithTimeZone(includingFractionalSeconds: Bool, dateSeparator: Date.ISO8601FormatStyle.DateSeparator, dateTimeSeparator: Date.ISO8601FormatStyle.DateTimeSeparator, timeSeparator: Date.ISO8601FormatStyle.TimeSeparator, timeZoneSeparator: Date.ISO8601FormatStyle.TimeZoneSeparator) -> Self { fatalError() }
    public func locale(_ locale: Locale) -> Self { fatalError() }
    public func month() -> Date.ISO8601FormatStyle { fatalError() }
    public func parse(_ value: String) throws -> Date { fatalError() }
    public var parseStrategy: Date.ISO8601FormatStyle { get { fatalError() } }
    public func time(includingFractionalSeconds: Bool) -> Date.ISO8601FormatStyle { fatalError() }
    public var timeSeparator: Date.ISO8601FormatStyle.TimeSeparator { get { fatalError() } }
    public func timeSeparator(_ separator: Date.ISO8601FormatStyle.TimeSeparator) -> Date.ISO8601FormatStyle { fatalError() }
    public var timeZone: TimeZone { get { fatalError() } set { fatalError() } }
    public func timeZone(separator: Date.ISO8601FormatStyle.TimeZoneSeparator) -> Date.ISO8601FormatStyle { fatalError() }
    public var timeZoneSeparator: Date.ISO8601FormatStyle.TimeZoneSeparator { get { fatalError() } }
    public func timeZoneSeparator(_ separator: Date.ISO8601FormatStyle.TimeZoneSeparator) -> Date.ISO8601FormatStyle { fatalError() }
    public func weekOfYear() -> Date.ISO8601FormatStyle { fatalError() }
    public func year() -> Date.ISO8601FormatStyle { fatalError() }
}

public extension Date.ISO8601FormatStyle.DateSeparator {
    public var rawValue: String { get { fatalError() } }
}

public extension Date.ISO8601FormatStyle.DateTimeSeparator {
    public var rawValue: String { get { fatalError() } }
}

public extension Date.ISO8601FormatStyle.TimeSeparator {
    public var rawValue: String { get { fatalError() } }
}

public extension Date.ISO8601FormatStyle.TimeZoneSeparator {
    public var rawValue: String { get { fatalError() } }
}

public extension Date.IntervalFormatStyle {
    public var calendar: Calendar { fatalError() }
    public func day() -> Date.IntervalFormatStyle { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func format(_ v: Range<Date>) -> String { fatalError() }
    public func hour(_ format: Date.IntervalFormatStyle.Symbol.Hour) -> Date.IntervalFormatStyle { fatalError() }
    public init(date: Date.IntervalFormatStyle.DateStyle?, time: Date.IntervalFormatStyle.TimeStyle?, locale: Locale, calendar: Calendar, timeZone: TimeZone) { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public static var interval: Date.IntervalFormatStyle { fatalError() }
    public var locale: Locale { fatalError() }
    public func locale(_ locale: Locale) -> Date.IntervalFormatStyle { fatalError() }
    public func minute() -> Date.IntervalFormatStyle { fatalError() }
    public func month(_ format: Date.IntervalFormatStyle.Symbol.Month) -> Date.IntervalFormatStyle { fatalError() }
    public func second() -> Date.IntervalFormatStyle { fatalError() }
    public var timeZone: TimeZone { fatalError() }
    public func timeZone(_ format: Date.IntervalFormatStyle.Symbol.TimeZone) -> Date.IntervalFormatStyle { fatalError() }
    public func weekday(_ format: Date.IntervalFormatStyle.Symbol.Weekday) -> Date.IntervalFormatStyle { fatalError() }
    public func year() -> Date.IntervalFormatStyle { fatalError() }
}

public extension Date.ParseStrategy {
    public var calendar: Calendar { fatalError() }
    public func consuming(_ input: String, startingAt index: String.Index, in bounds: Range<String.Index>) throws -> (upperBound: String.Index, output: Date)? { fatalError() }
    public static func date(format: Date.FormatString, locale: Locale, timeZone: TimeZone, calendar: Calendar?, twoDigitStartDate: Date) -> Self { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public var format: String { get { fatalError() } }
    public init(format: Date.FormatString, locale: Locale?, timeZone: TimeZone, calendar: Calendar, isLenient: Bool, twoDigitStartDate: Date) { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public var isLenient: Bool { fatalError() }
    public var locale: Locale? { fatalError() }
    public func parse(_ value: String) throws -> Date { fatalError() }
    public var timeZone: TimeZone { fatalError() }
    public var twoDigitStartDate: Date { fatalError() }
}

public extension Date.RelativeFormatStyle {
    public var allowedFields: Set<Date.RelativeFormatStyle.Field> { get { fatalError() } set { fatalError() } }
    public var calendar: Calendar { fatalError() }
    public var capitalizationContext: FormatStyleCapitalizationContext { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func format(_ destDate: Date) -> String { fatalError() }
    public init(allowedFields: Set<Date.RelativeFormatStyle.Field>, presentation: Date.RelativeFormatStyle.Presentation, unitsStyle: Date.RelativeFormatStyle.UnitsStyle, locale: Locale, calendar: Calendar, capitalizationContext: FormatStyleCapitalizationContext) { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(presentation: Date.RelativeFormatStyle.Presentation, unitsStyle: Date.RelativeFormatStyle.UnitsStyle, locale: Locale, calendar: Calendar, capitalizationContext: FormatStyleCapitalizationContext) { fatalError() }
    public var locale: Locale { fatalError() }
    public func locale(_ locale: Locale) -> Date.RelativeFormatStyle { fatalError() }
    public var presentation: Date.RelativeFormatStyle.Presentation { fatalError() }
    public static func relative(presentation: Date.RelativeFormatStyle.Presentation, unitsStyle: Date.RelativeFormatStyle.UnitsStyle) -> Self { fatalError() }
    public var unitsStyle: Date.RelativeFormatStyle.UnitsStyle { fatalError() }
}

public extension Date.RelativeFormatStyle.Presentation {
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public static var named: Date.RelativeFormatStyle.Presentation { fatalError() }
    public static var numeric: Date.RelativeFormatStyle.Presentation { fatalError() }
}

public extension Date.RelativeFormatStyle.UnitsStyle {
    public static var abbreviated: Date.RelativeFormatStyle.UnitsStyle { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public static var narrow: Date.RelativeFormatStyle.UnitsStyle { fatalError() }
    public static var spellOut: Date.RelativeFormatStyle.UnitsStyle { fatalError() }
    public static var wide: Date.RelativeFormatStyle.UnitsStyle { fatalError() }
}

public extension Date.VerbatimFormatStyle {
    public var attributed: Date.AttributedStyle { get { fatalError() } }
    public var attributedStyle: Date.VerbatimFormatStyle.Attributed { get { fatalError() } }
    public var calendar: Calendar { fatalError() }
    public func consuming(_ input: String, startingAt index: String.Index, in bounds: Range<String.Index>) throws -> (upperBound: String.Index, output: Date)? { fatalError() }
    public func discreteInput(after input: Date) -> Date? { fatalError() }
    public func discreteInput(before input: Date) -> Date? { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func format(_ value: Date) -> String { fatalError() }
    public init(format: Date.FormatString, locale: Locale?, timeZone: TimeZone, calendar: Calendar) { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public func input(after input: Date) -> Date? { fatalError() }
    public func input(before input: Date) -> Date? { fatalError() }
    public var locale: Locale? { fatalError() }
    public func locale(_ locale: Locale) -> Date.VerbatimFormatStyle { fatalError() }
    public var timeZone: TimeZone { fatalError() }
    public static func verbatim(_ format: Date.FormatString, locale: Locale?, timeZone: TimeZone, calendar: Calendar) -> Date.VerbatimFormatStyle { fatalError() }
}

public extension Date.VerbatimFormatStyle.Attributed {
    public func discreteInput(after input: Date) -> Date? { fatalError() }
    public func discreteInput(before input: Date) -> Date? { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func format(_ value: Date) -> AttributedString { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public func input(after input: Date) -> Date? { fatalError() }
    public func input(before input: Date) -> Date? { fatalError() }
    public func locale(_ locale: Locale) -> Date.VerbatimFormatStyle.Attributed { fatalError() }
    public subscript<T>(dynamicMember key: WritableKeyPath<Date.VerbatimFormatStyle, T>) -> T { get { fatalError() } set { fatalError() } }
}

public extension DateComponents {
    public var calendar: Calendar? { get { fatalError() } set { fatalError() } }
    public var date: Date? { get { fatalError() } }
    public var dayOfYear: Int? { get { fatalError() } set { fatalError() } }
    public var era: Int? { get { fatalError() } set { fatalError() } }
    public var isLeapMonth: Bool? { get { fatalError() } set { fatalError() } }
    public var isValidDate: Bool { get { fatalError() } }
    public func isValidDate(in calendar: Calendar) -> Bool { fatalError() }
    public var nanosecond: Int? { get { fatalError() } set { fatalError() } }
    public var quarter: Int? { get { fatalError() } set { fatalError() } }
    public mutating func setValue(_ value: Int?, for component: Calendar.Component) { fatalError() }
    public var timeZone: TimeZone? { get { fatalError() } set { fatalError() } }
    public var weekOfMonth: Int? { get { fatalError() } set { fatalError() } }
    public var weekOfYear: Int? { get { fatalError() } set { fatalError() } }
    public var weekdayOrdinal: Int? { get { fatalError() } set { fatalError() } }
    public var yearForWeekOfYear: Int? { get { fatalError() } set { fatalError() } }
}

public extension DateComponentsFormatter {
    public var allowedUnits: NSCalendar.Unit { get { fatalError() } set { fatalError() } }
    public var allowsFractionalUnits: Bool { get { fatalError() } set { fatalError() } }
    public var calendar: Calendar? { get { fatalError() } set { fatalError() } }
    public var collapsesLargestUnit: Bool { get { fatalError() } set { fatalError() } }
    public var formattingContext: Formatter.Context { get { fatalError() } set { fatalError() } }
    public func getObjectValue(_ obj: AutoreleasingUnsafeMutablePointer<AnyObject?>?, for string: String, errorDescription error: AutoreleasingUnsafeMutablePointer<NSString?>?) -> Bool { fatalError() }
    public var includesApproximationPhrase: Bool { get { fatalError() } set { fatalError() } }
    public var includesTimeRemainingPhrase: Bool { get { fatalError() } set { fatalError() } }
    public class func localizedString(from components: DateComponents, unitsStyle: DateComponentsFormatter.UnitsStyle) -> String? { fatalError() }
    public var maximumUnitCount: Int { get { fatalError() } set { fatalError() } }
    public var referenceDate: Date? { get { fatalError() } set { fatalError() } }
    public func string(for obj: Any?) -> String? { fatalError() }
    public func string(from ti: TimeInterval) -> String? { fatalError() }
    public func string(from startDate: Date, to endDate: Date) -> String? { fatalError() }
    public var unitsStyle: DateComponentsFormatter.UnitsStyle { get { fatalError() } set { fatalError() } }
    public var zeroFormattingBehavior: DateComponentsFormatter.ZeroFormattingBehavior { get { fatalError() } set { fatalError() } }
}

public extension DateComponentsFormatter.ZeroFormattingBehavior {
    public static var `default`: DateComponentsFormatter.ZeroFormattingBehavior { fatalError() }
    public static var dropAll: DateComponentsFormatter.ZeroFormattingBehavior { fatalError() }
    public static var dropLeading: DateComponentsFormatter.ZeroFormattingBehavior { fatalError() }
    public static var dropMiddle: DateComponentsFormatter.ZeroFormattingBehavior { fatalError() }
    public static var dropTrailing: DateComponentsFormatter.ZeroFormattingBehavior { fatalError() }
    public static var pad: DateComponentsFormatter.ZeroFormattingBehavior { fatalError() }
}

public extension DateFormatter {
    public var amSymbol: String! { get { fatalError() } set { fatalError() } }
    public var calendar: Calendar! { get { fatalError() } set { fatalError() } }
    public func date(from string: String) -> Date? { fatalError() }
    public var dateFormat: String! { get { fatalError() } set { fatalError() } }
    public class func dateFormat(fromTemplate tmplate: String, options opts: Int, locale: Locale?) -> String? { fatalError() }
    public var dateStyle: DateFormatter.Style { get { fatalError() } set { fatalError() } }
    public var defaultDate: Date? { get { fatalError() } set { fatalError() } }
    public class var defaultFormatterBehavior: DateFormatter.Behavior { fatalError() }
    public var doesRelativeDateFormatting: Bool { get { fatalError() } set { fatalError() } }
    public var eraSymbols: [String]! { get { fatalError() } set { fatalError() } }
    public var formatterBehavior: DateFormatter.Behavior { get { fatalError() } set { fatalError() } }
    public var formattingContext: Formatter.Context { get { fatalError() } set { fatalError() } }
    public var generatesCalendarDates: Bool { get { fatalError() } set { fatalError() } }
    public func getObjectValue(_ obj: AutoreleasingUnsafeMutablePointer<AnyObject?>?, for string: String, range rangep: UnsafeMutablePointer<NSRange>?) throws { fatalError() }
    public var gregorianStartDate: Date? { get { fatalError() } set { fatalError() } }
    public var isLenient: Bool { get { fatalError() } set { fatalError() } }
    public var locale: Locale! { get { fatalError() } set { fatalError() } }
    public class func localizedString(from date: Date, dateStyle dstyle: DateFormatter.Style, timeStyle tstyle: DateFormatter.Style) -> String { fatalError() }
    public var longEraSymbols: [String]! { get { fatalError() } set { fatalError() } }
    public var monthSymbols: [String]! { get { fatalError() } set { fatalError() } }
    public var pmSymbol: String! { get { fatalError() } set { fatalError() } }
    public var quarterSymbols: [String]! { get { fatalError() } set { fatalError() } }
    public func setLocalizedDateFormatFromTemplate(_ dateFormatTemplate: String) { fatalError() }
    public var shortMonthSymbols: [String]! { get { fatalError() } set { fatalError() } }
    public var shortQuarterSymbols: [String]! { get { fatalError() } set { fatalError() } }
    public var shortStandaloneMonthSymbols: [String]! { get { fatalError() } set { fatalError() } }
    public var shortStandaloneQuarterSymbols: [String]! { get { fatalError() } set { fatalError() } }
    public var shortStandaloneWeekdaySymbols: [String]! { get { fatalError() } set { fatalError() } }
    public var shortWeekdaySymbols: [String]! { get { fatalError() } set { fatalError() } }
    public var standaloneMonthSymbols: [String]! { get { fatalError() } set { fatalError() } }
    public var standaloneQuarterSymbols: [String]! { get { fatalError() } set { fatalError() } }
    public var standaloneWeekdaySymbols: [String]! { get { fatalError() } set { fatalError() } }
    public func string(from date: Date) -> String { fatalError() }
    public var timeStyle: DateFormatter.Style { get { fatalError() } set { fatalError() } }
    public var timeZone: TimeZone! { get { fatalError() } set { fatalError() } }
    public var twoDigitStartDate: Date? { get { fatalError() } set { fatalError() } }
    public var veryShortMonthSymbols: [String]! { get { fatalError() } set { fatalError() } }
    public var veryShortStandaloneMonthSymbols: [String]! { get { fatalError() } set { fatalError() } }
    public var veryShortStandaloneWeekdaySymbols: [String]! { get { fatalError() } set { fatalError() } }
    public var veryShortWeekdaySymbols: [String]! { get { fatalError() } set { fatalError() } }
    public var weekdaySymbols: [String]! { get { fatalError() } set { fatalError() } }
}

public extension DateIntervalFormatter {
    public var calendar: Calendar! { get { fatalError() } set { fatalError() } }
    public var dateStyle: DateIntervalFormatter.Style { get { fatalError() } set { fatalError() } }
    public var dateTemplate: String! { get { fatalError() } set { fatalError() } }
    public var locale: Locale! { get { fatalError() } set { fatalError() } }
    public func string(from dateInterval: DateInterval) -> String? { fatalError() }
    public func string(from fromDate: Date, to toDate: Date) -> String { fatalError() }
    public var timeStyle: DateIntervalFormatter.Style { get { fatalError() } set { fatalError() } }
    public var timeZone: TimeZone! { get { fatalError() } set { fatalError() } }
}

public extension Decimal {
    public mutating func add(_ other: Decimal) { fatalError() }
    public func advanced(by n: Decimal) -> Decimal { fatalError() }
    public func distance(to other: Decimal) -> Decimal { fatalError() }
    public mutating func divide(by other: Decimal) { fatalError() }
    public var exponent: Int { get { fatalError() } }
    public var floatingPointClass: FloatingPointClassification { get { fatalError() } }
    public static var greatestFiniteMagnitude: Decimal { fatalError() }
    public var isCanonical: Bool { get { fatalError() } }
    public var isFinite: Bool { get { fatalError() } }
    public var isInfinite: Bool { get { fatalError() } }
    public var isNaN: Bool { get { fatalError() } }
    public var isNormal: Bool { get { fatalError() } }
    public var isSignMinus: Bool { get { fatalError() } }
    public var isSignaling: Bool { get { fatalError() } }
    public var isSignalingNaN: Bool { get { fatalError() } }
    public var isSubnormal: Bool { get { fatalError() } }
    public var isZero: Bool { get { fatalError() } }
    public static var leastFiniteMagnitude: Decimal { fatalError() }
    public static var leastNonzeroMagnitude: Decimal { fatalError() }
    public static var leastNormalMagnitude: Decimal { fatalError() }
    public var magnitude: Decimal { get { fatalError() } }
    public mutating func multiply(by other: Decimal) { fatalError() }
    public static var nan: Decimal { fatalError() }
    public mutating func negate() { fatalError() }
    public var nextDown: Decimal { get { fatalError() } }
    public var nextUp: Decimal { get { fatalError() } }
    public static var pi: Decimal { fatalError() }
    public static var quietNaN: Decimal { fatalError() }
    public static var radix: Int { fatalError() }
    public var sign: FloatingPointSign { get { fatalError() } }
    public var significand: Decimal { get { fatalError() } }
    public mutating func subtract(_ other: Decimal) { fatalError() }
    public var ulp: Decimal { get { fatalError() } }
    public static var zero: Self { fatalError() }
}

public extension Decimal.FormatStyle {
    public var attributed: Decimal.FormatStyle.Attributed { get { fatalError() } }
    public func consuming(_ input: String, startingAt index: String.Index, in bounds: Range<String.Index>) throws -> (upperBound: String.Index, output: Decimal)? { fatalError() }
    public func decimalSeparator(strategy: Decimal.FormatStyle.Configuration.DecimalSeparatorDisplayStrategy) -> Decimal.FormatStyle { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func format(_ value: Decimal) -> String { fatalError() }
    public func grouping(_ group: Decimal.FormatStyle.Configuration.Grouping) -> Decimal.FormatStyle { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(locale: Locale) { fatalError() }
    public var locale: Locale { fatalError() }
    public func locale(_ locale: Locale) -> Decimal.FormatStyle { fatalError() }
    public static func localizedDecimal(locale: Locale) -> Self { fatalError() }
    public func notation(_ notation: Decimal.FormatStyle.Configuration.Notation) -> Decimal.FormatStyle { fatalError() }
    public static var number: Decimal.FormatStyle { fatalError() }
    public func precision(_ p: Decimal.FormatStyle.Configuration.Precision) -> Decimal.FormatStyle { fatalError() }
    public func rounded(rule: Decimal.FormatStyle.Configuration.RoundingRule, increment: Int?) -> Decimal.FormatStyle { fatalError() }
    public func scale(_ multiplicand: Double) -> Decimal.FormatStyle { fatalError() }
    public func sign(strategy: Decimal.FormatStyle.Configuration.SignDisplayStrategy) -> Decimal.FormatStyle { fatalError() }
}

public extension Decimal.FormatStyle.Attributed {
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func format(_ value: Decimal) -> AttributedString { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public func locale(_ locale: Locale) -> Decimal.FormatStyle.Attributed { fatalError() }
}

public extension Decimal.FormatStyle.Currency {
    public var attributed: Decimal.FormatStyle.Attributed { get { fatalError() } }
    public func consuming(_ input: String, startingAt index: String.Index, in bounds: Range<String.Index>) throws -> (upperBound: String.Index, output: Decimal)? { fatalError() }
    public static func currency(code: String) -> Self { fatalError() }
    public var currencyCode: String { fatalError() }
    public func decimalSeparator(strategy: Decimal.FormatStyle.Currency.Configuration.DecimalSeparatorDisplayStrategy) -> Decimal.FormatStyle.Currency { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func format(_ value: Decimal) -> String { fatalError() }
    public func grouping(_ group: Decimal.FormatStyle.Currency.Configuration.Grouping) -> Decimal.FormatStyle.Currency { fatalError() }
    public init(code: String, locale: Locale) { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public var locale: Locale { fatalError() }
    public func locale(_ locale: Locale) -> Decimal.FormatStyle.Currency { fatalError() }
    public static func localizedCurrency(code: Locale.Currency, locale: Locale) -> Self { fatalError() }
    public func notation(_ notation: Decimal.FormatStyle.Currency.Configuration.Notation) -> Decimal.FormatStyle.Currency { fatalError() }
    public func precision(_ p: Decimal.FormatStyle.Currency.Configuration.Precision) -> Decimal.FormatStyle.Currency { fatalError() }
    public func presentation(_ p: Decimal.FormatStyle.Currency.Configuration.Presentation) -> Decimal.FormatStyle.Currency { fatalError() }
    public func rounded(rule: Decimal.FormatStyle.Currency.Configuration.RoundingRule, increment: Int?) -> Decimal.FormatStyle.Currency { fatalError() }
    public func scale(_ multiplicand: Double) -> Decimal.FormatStyle.Currency { fatalError() }
    public func sign(strategy: Decimal.FormatStyle.Currency.Configuration.SignDisplayStrategy) -> Decimal.FormatStyle.Currency { fatalError() }
}

public extension Decimal.FormatStyle.Percent {
    public var attributed: Decimal.FormatStyle.Attributed { get { fatalError() } }
    public func consuming(_ input: String, startingAt index: String.Index, in bounds: Range<String.Index>) throws -> (upperBound: String.Index, output: Decimal)? { fatalError() }
    public func decimalSeparator(strategy: Decimal.FormatStyle.Percent.Configuration.DecimalSeparatorDisplayStrategy) -> Decimal.FormatStyle.Percent { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func format(_ value: Decimal) -> String { fatalError() }
    public func grouping(_ group: Decimal.FormatStyle.Percent.Configuration.Grouping) -> Decimal.FormatStyle.Percent { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(locale: Locale) { fatalError() }
    public var locale: Locale { fatalError() }
    public func locale(_ locale: Locale) -> Decimal.FormatStyle.Percent { fatalError() }
    public func notation(_ notation: Decimal.FormatStyle.Percent.Configuration.Notation) -> Decimal.FormatStyle.Percent { fatalError() }
    public static var percent: Decimal.FormatStyle.Percent { fatalError() }
    public func precision(_ p: Decimal.FormatStyle.Percent.Configuration.Precision) -> Decimal.FormatStyle.Percent { fatalError() }
    public func rounded(rule: Decimal.FormatStyle.Percent.Configuration.RoundingRule, increment: Int?) -> Decimal.FormatStyle.Percent { fatalError() }
    public func scale(_ multiplicand: Double) -> Decimal.FormatStyle.Percent { fatalError() }
    public func sign(strategy: Decimal.FormatStyle.Percent.Configuration.SignDisplayStrategy) -> Decimal.FormatStyle.Percent { fatalError() }
}

public extension DescriptiveNumberFormatConfiguration.Presentation {
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public static var ordinal: DescriptiveNumberFormatConfiguration.Presentation { fatalError() }
    public static var spellOut: DescriptiveNumberFormatConfiguration.Presentation { fatalError() }
}

public extension Dimension {
    public convenience init(forLocale: Locale) { fatalError() }
}

public extension DistributedNotificationCenter {
    public class func `default`() -> DistributedNotificationCenter { fatalError() }
    public class func forType(_ notificationCenterType: DistributedNotificationCenter.CenterType) -> DistributedNotificationCenter { fatalError() }
    public convenience init(forType notificationCenterType: DistributedNotificationCenter.CenterType) { fatalError() }
    public func post(name aName: NSNotification.Name, object anObject: String?) { fatalError() }
    public func post(name aName: NSNotification.Name, object anObject: String?, userInfo aUserInfo: [AnyHashable : Any]?) { fatalError() }
    public func postNotificationName(_ name: NSNotification.Name, object: String?, userInfo: [AnyHashable : Any]?, deliverImmediately: Bool) { fatalError() }
    public func postNotificationName(_ name: NSNotification.Name, object: String?, userInfo: [AnyHashable : Any]?, options: DistributedNotificationCenter.Options) { fatalError() }
    public func removeObserver(_ observer: Any, name aName: NSNotification.Name?, object anObject: String?) { fatalError() }
    public var suspended: Bool { get { fatalError() } set { fatalError() } }
}

public extension DistributedNotificationCenter.CenterType {
    public static var localNotificationCenterType: DistributedNotificationCenter.CenterType { fatalError() }
}

public extension DistributedNotificationCenter.Options {
    public static var deliverImmediately: DistributedNotificationCenter.Options { fatalError() }
    public static var postToAllSessions: DistributedNotificationCenter.Options { fatalError() }
}

public extension EnergyFormatter {
    public func getObjectValue(_ obj: AutoreleasingUnsafeMutablePointer<AnyObject?>?, for string: String, errorDescription error: AutoreleasingUnsafeMutablePointer<NSString?>?) -> Bool { fatalError() }
    public var isForFoodEnergyUse: Bool { get { fatalError() } set { fatalError() } }
    public var numberFormatter: NumberFormatter! { get { fatalError() } set { fatalError() } }
    public func string(fromJoules numberInJoules: Double) -> String { fatalError() }
    public func string(fromValue value: Double, unit: EnergyFormatter.Unit) -> String { fatalError() }
    public func unitString(fromJoules numberInJoules: Double, usedUnit unitp: UnsafeMutablePointer<EnergyFormatter.Unit>?) -> String { fatalError() }
    public func unitString(fromValue value: Double, unit: EnergyFormatter.Unit) -> String { fatalError() }
    public var unitStyle: Formatter.UnitStyle { get { fatalError() } set { fatalError() } }
}

public extension ErrorUserInfoKey {
    public static var NSURLErrorKey: ErrorUserInfoKey { fatalError() }
    public static var filePathErrorKey: ErrorUserInfoKey { fatalError() }
    public static var helpAnchorErrorKey: ErrorUserInfoKey { fatalError() }
    public static var localizedDescriptionKey: ErrorUserInfoKey { fatalError() }
    public static var localizedFailureReasonErrorKey: ErrorUserInfoKey { fatalError() }
    public static var localizedRecoveryOptionsErrorKey: ErrorUserInfoKey { fatalError() }
    public static var localizedRecoverySuggestionErrorKey: ErrorUserInfoKey { fatalError() }
    public static var recoveryAttempterErrorKey: ErrorUserInfoKey { fatalError() }
    public static var stringEncodingErrorKey: ErrorUserInfoKey { fatalError() }
    public static var underlyingErrorKey: ErrorUserInfoKey { fatalError() }
}

public extension Expression {
    public var debugDescription: String { get { fatalError() } }
    public var description: String { get { fatalError() } }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func evaluate(_ input: repeat each Input) throws -> Output { fatalError() }
    public var expression: any StandardPredicateExpression<Output> { fatalError() }
    public init(_ builder: (repeat PredicateExpressions.Variable<each Input>) -> any StandardPredicateExpression<Output>) { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public var variable: (repeat PredicateExpressions.Variable<each Input>) { fatalError() }
}

public extension FileAttributeKey {
    public static var appendOnly: FileAttributeKey { fatalError() }
    public static var busy: FileAttributeKey { fatalError() }
    public static var creationDate: FileAttributeKey { fatalError() }
    public static var deviceIdentifier: FileAttributeKey { fatalError() }
    public static var extensionHidden: FileAttributeKey { fatalError() }
    public static var groupOwnerAccountID: FileAttributeKey { fatalError() }
    public static var groupOwnerAccountName: FileAttributeKey { fatalError() }
    public static var hfsCreatorCode: FileAttributeKey { fatalError() }
    public static var hfsTypeCode: FileAttributeKey { fatalError() }
    public static var immutable: FileAttributeKey { fatalError() }
    public static var modificationDate: FileAttributeKey { fatalError() }
    public static var ownerAccountID: FileAttributeKey { fatalError() }
    public static var ownerAccountName: FileAttributeKey { fatalError() }
    public static var posixPermissions: FileAttributeKey { fatalError() }
    public static var protectionKey: FileAttributeKey { fatalError() }
    public static var referenceCount: FileAttributeKey { fatalError() }
    public static var size: FileAttributeKey { fatalError() }
    public static var systemFileNumber: FileAttributeKey { fatalError() }
    public static var systemFreeNodes: FileAttributeKey { fatalError() }
    public static var systemFreeSize: FileAttributeKey { fatalError() }
    public static var systemNodes: FileAttributeKey { fatalError() }
    public static var systemNumber: FileAttributeKey { fatalError() }
    public static var systemSize: FileAttributeKey { fatalError() }
    public static var type: FileAttributeKey { fatalError() }
}

public extension FileAttributeType {
    public static var typeBlockSpecial: FileAttributeType { fatalError() }
    public static var typeCharacterSpecial: FileAttributeType { fatalError() }
    public static var typeDirectory: FileAttributeType { fatalError() }
    public static var typeRegular: FileAttributeType { fatalError() }
    public static var typeSocket: FileAttributeType { fatalError() }
    public static var typeSymbolicLink: FileAttributeType { fatalError() }
    public static var typeUnknown: FileAttributeType { fatalError() }
}

public extension FileHandle {
    public func acceptConnectionInBackgroundAndNotify() { fatalError() }
    public func acceptConnectionInBackgroundAndNotify(forModes modes: [RunLoop.Mode]?) { fatalError() }
    public var availableData: Data { get { fatalError() } }
    public var bytes: FileHandle.AsyncBytes { get { fatalError() } }
    public func close() throws { fatalError() }
    public func closeFile() { fatalError() }
    public var fileDescriptor: Int32 { get { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(fileDescriptor fd: Int32) { fatalError() }
    public convenience init(fileDescriptor fd: Int32, closeOnDealloc closeopt: Bool) { fatalError() }
    public convenience init?(forReadingAtPath path: String) { fatalError() }
    public convenience init(forReadingFrom url: URL) throws { fatalError() }
    public convenience init(forReadingFromURL url: URL) throws { fatalError() }
    public convenience init(forUpdating url: URL) throws { fatalError() }
    public convenience init?(forUpdatingAtPath path: String) { fatalError() }
    public convenience init(forUpdatingURL url: URL) throws { fatalError() }
    public convenience init?(forWritingAtPath path: String) { fatalError() }
    public convenience init(forWritingTo url: URL) throws { fatalError() }
    public convenience init(forWritingToURL url: URL) throws { fatalError() }
    public class var nullDevice: FileHandle { fatalError() }
    public func offset() throws -> UInt64 { fatalError() }
    public var offsetInFile: UInt64 { get { fatalError() } }
    public func read(upToCount count: Int) throws -> Data? { fatalError() }
    public class var readCompletionNotification: NSNotification.Name { fatalError() }
    public func readData(ofLength length: Int) -> Data { fatalError() }
    public func readDataToEndOfFile() -> Data { fatalError() }
    public func readInBackgroundAndNotify() { fatalError() }
    public func readInBackgroundAndNotify(forModes modes: [RunLoop.Mode]?) { fatalError() }
    public func readToEnd() throws -> Data? { fatalError() }
    public func readToEndOfFileInBackgroundAndNotify() { fatalError() }
    public func readToEndOfFileInBackgroundAndNotify(forModes modes: [RunLoop.Mode]?) { fatalError() }
    public var readabilityHandler: (@Sendable (FileHandle) -> Void)? { get { fatalError() } set { fatalError() } }
    public func seek(toFileOffset offset: UInt64) { fatalError() }
    public func seek(toOffset offset: UInt64) throws { fatalError() }
    public func seekToEnd() throws -> UInt64 { fatalError() }
    public func seekToEndOfFile() -> UInt64 { fatalError() }
    public class var standardError: FileHandle { fatalError() }
    public class var standardInput: FileHandle { fatalError() }
    public class var standardOutput: FileHandle { fatalError() }
    public func synchronize() throws { fatalError() }
    public func synchronizeFile() { fatalError() }
    public func truncate(atOffset offset: UInt64) throws { fatalError() }
    public func truncateFile(atOffset offset: UInt64) { fatalError() }
    public func waitForDataInBackgroundAndNotify() { fatalError() }
    public func waitForDataInBackgroundAndNotify(forModes modes: [RunLoop.Mode]?) { fatalError() }
    public func write(_ data: Data) { fatalError() }
    public var writeabilityHandler: (@Sendable (FileHandle) -> Void)? { get { fatalError() } set { fatalError() } }
}

public extension FileHandle.AsyncBytes {
    public var characters: AsyncCharacterSequence<Self> { get { fatalError() } }
    public var lines: AsyncLineSequence<Self> { get { fatalError() } }
    public func makeAsyncIterator() -> FileHandle.AsyncBytes.Iterator { fatalError() }
    public var unicodeScalars: AsyncUnicodeScalarSequence<Self> { get { fatalError() } }
}

public extension FileHandle.AsyncBytes.Iterator {
    public mutating func next() async throws -> UInt8? { fatalError() }
}

public extension FileManager {
    public func attributesOfFileSystem(forPath path: String) throws -> [FileAttributeKey : Any] { fatalError() }
    public func attributesOfItem(atPath path: String) throws -> [FileAttributeKey : Any] { fatalError() }
    public func changeCurrentDirectoryPath(_ path: String) -> Bool { fatalError() }
    public func componentsToDisplay(forPath path: String) -> [String]? { fatalError() }
    public func containerURL(forSecurityApplicationGroupIdentifier groupIdentifier: String) -> URL? { fatalError() }
    public func contents(atPath path: String) -> Data? { fatalError() }
    public func contentsEqual(atPath path1: String, andPath path2: String) -> Bool { fatalError() }
    public func contentsOfDirectory(at url: URL, includingPropertiesForKeys keys: [URLResourceKey]?, options mask: FileManager.DirectoryEnumerationOptions) throws -> [URL] { fatalError() }
    public func contentsOfDirectory(atPath path: String) throws -> [String] { fatalError() }
    public func copyItem(at srcURL: URL, to dstURL: URL) throws { fatalError() }
    public func copyItem(atPath srcPath: String, toPath dstPath: String) throws { fatalError() }
    public func createDirectory(at url: URL, withIntermediateDirectories createIntermediates: Bool, attributes: [FileAttributeKey : Any]?) throws { fatalError() }
    public func createDirectory(atPath path: String, withIntermediateDirectories createIntermediates: Bool, attributes: [FileAttributeKey : Any]?) throws { fatalError() }
    public func createFile(atPath path: String, contents data: Data?, attributes attr: [FileAttributeKey : Any]?) -> Bool { fatalError() }
    public func createSymbolicLink(at url: URL, withDestinationURL destURL: URL) throws { fatalError() }
    public func createSymbolicLink(atPath path: String, withDestinationPath destPath: String) throws { fatalError() }
    public var currentDirectoryPath: String { get { fatalError() } }
    public class var `default`: FileManager { fatalError() }
    // UNPARSED var: unowned(unsafe) var delegate: (any FileManagerDelegate)? { get set }
    public func destinationOfSymbolicLink(atPath path: String) throws -> String { fatalError() }
    public func displayName(atPath path: String) -> String { fatalError() }
    public func enumerator(atPath path: String) -> FileManager.DirectoryEnumerator? { fatalError() }
    public func evictUbiquitousItem(at url: URL) throws { fatalError() }
    public func fileExists(atPath path: String) -> Bool { fatalError() }
    public func fileExists(atPath path: String, isDirectory: UnsafeMutablePointer<ObjCBool>?) -> Bool { fatalError() }
    public func fileProviderServicesForItem(at url: URL) async throws -> [NSFileProviderServiceName : NSFileProviderService] { fatalError() }
    public func fileSystemRepresentation(withPath path: String) -> UnsafePointer<CChar> { fatalError() }
    public func getFileProviderServicesForItem(at url: URL, completionHandler: @escaping @Sendable ([NSFileProviderServiceName : NSFileProviderService]?, (any Error)?) -> Void) { fatalError() }
    public func getRelationship(_ outRelationship: UnsafeMutablePointer<FileManager.URLRelationship>, of directory: FileManager.SearchPathDirectory, in domainMask: FileManager.SearchPathDomainMask, toItemAt url: URL) throws { fatalError() }
    public func getRelationship(_ outRelationship: UnsafeMutablePointer<FileManager.URLRelationship>, ofDirectoryAt directoryURL: URL, toItemAt otherURL: URL) throws { fatalError() }
    public func homeDirectory(forUser userName: String) -> URL? { fatalError() }
    public var homeDirectoryForCurrentUser: URL { get { fatalError() } }
    public func isDeletableFile(atPath path: String) -> Bool { fatalError() }
    public func isExecutableFile(atPath path: String) -> Bool { fatalError() }
    public func isReadableFile(atPath path: String) -> Bool { fatalError() }
    public func isUbiquitousItem(at url: URL) -> Bool { fatalError() }
    public func isWritableFile(atPath path: String) -> Bool { fatalError() }
    public func linkItem(at srcURL: URL, to dstURL: URL) throws { fatalError() }
    public func linkItem(atPath srcPath: String, toPath dstPath: String) throws { fatalError() }
    public func mountedVolumeURLs(includingResourceValuesForKeys propertyKeys: [URLResourceKey]?, options: FileManager.VolumeEnumerationOptions) -> [URL]? { fatalError() }
    public func moveItem(at srcURL: URL, to dstURL: URL) throws { fatalError() }
    public func moveItem(atPath srcPath: String, toPath dstPath: String) throws { fatalError() }
    public func removeItem(at URL: URL) throws { fatalError() }
    public func removeItem(atPath path: String) throws { fatalError() }
    public func replaceItem(at originalItemURL: URL, withItemAt newItemURL: URL, backupItemName: String?, options: FileManager.ItemReplacementOptions, resultingItemURL resultingURL: AutoreleasingUnsafeMutablePointer<NSURL?>?) throws { fatalError() }
    public func replaceItemAt(_ originalItemURL: URL, withItemAt newItemURL: URL, backupItemName: String?, options: FileManager.ItemReplacementOptions) throws -> URL? { fatalError() }
    public func replaceItemAtURL(originalItemURL: NSURL, withItemAtURL newItemURL: NSURL, backupItemName: String?, options: FileManager.ItemReplacementOptions) throws -> NSURL? { fatalError() }
    public func setAttributes(_ attributes: [FileAttributeKey : Any], ofItemAtPath path: String) throws { fatalError() }
    public func setUbiquitous(_ flag: Bool, itemAt url: URL, destinationURL: URL) throws { fatalError() }
    public func startDownloadingUbiquitousItem(at url: URL) throws { fatalError() }
    public func string(withFileSystemRepresentation str: UnsafePointer<CChar>, length len: Int) -> String { fatalError() }
    public func subpaths(atPath path: String) -> [String]? { fatalError() }
    public func subpathsOfDirectory(atPath path: String) throws -> [String] { fatalError() }
    public var temporaryDirectory: URL { get { fatalError() } }
    public func trashItem(at url: URL, resultingItemURL outResultingURL: AutoreleasingUnsafeMutablePointer<NSURL?>?) throws { fatalError() }
    public var ubiquityIdentityToken: (NSCoding & NSCopying & NSObjectProtocol)? { get { fatalError() } }
    public func unmountVolume(at url: URL, options mask: FileManager.UnmountOptions) async throws { fatalError() }
    public func unmountVolume(at url: URL, options mask: FileManager.UnmountOptions, completionHandler: @escaping @Sendable ((any Error)?) -> Void) { fatalError() }
    public func url(for directory: FileManager.SearchPathDirectory, in domain: FileManager.SearchPathDomainMask, appropriateFor url: URL?, create shouldCreate: Bool) throws -> URL { fatalError() }
    public func url(forPublishingUbiquitousItemAt url: URL, expiration outDate: AutoreleasingUnsafeMutablePointer<NSDate?>?) throws -> URL { fatalError() }
    public func url(forUbiquityContainerIdentifier containerIdentifier: String?) -> URL? { fatalError() }
    public func urls(for directory: FileManager.SearchPathDirectory, in domainMask: FileManager.SearchPathDomainMask) -> [URL] { fatalError() }
}

public extension FileManager.DirectoryEnumerationOptions {
    public static var includesDirectoriesPostOrder: FileManager.DirectoryEnumerationOptions { fatalError() }
    public static var producesRelativePathURLs: FileManager.DirectoryEnumerationOptions { fatalError() }
    public static var skipsHiddenFiles: FileManager.DirectoryEnumerationOptions { fatalError() }
    public static var skipsPackageDescendants: FileManager.DirectoryEnumerationOptions { fatalError() }
    public static var skipsSubdirectoryDescendants: FileManager.DirectoryEnumerationOptions { fatalError() }
}

public extension FileManager.DirectoryEnumerator {
    public var directoryAttributes: [FileAttributeKey : Any]? { get { fatalError() } }
    public var fileAttributes: [FileAttributeKey : Any]? { get { fatalError() } }
    public var isEnumeratingDirectoryPostOrder: Bool { get { fatalError() } }
    public var level: Int { get { fatalError() } }
    public func skipDescendants() { fatalError() }
    public func skipDescendents() { fatalError() }
}

public extension FileManager.ItemReplacementOptions {
    public static var usingNewMetadataOnly: FileManager.ItemReplacementOptions { fatalError() }
    public static var withoutDeletingBackupItem: FileManager.ItemReplacementOptions { fatalError() }
}

public extension FileManager.SearchPathDomainMask {
    public static var allDomainsMask: FileManager.SearchPathDomainMask { fatalError() }
    public static var localDomainMask: FileManager.SearchPathDomainMask { fatalError() }
    public static var networkDomainMask: FileManager.SearchPathDomainMask { fatalError() }
    public static var systemDomainMask: FileManager.SearchPathDomainMask { fatalError() }
    public static var userDomainMask: FileManager.SearchPathDomainMask { fatalError() }
}

public extension FileManager.UnmountOptions {
    public static var allPartitionsAndEjectDisk: FileManager.UnmountOptions { fatalError() }
    public static var withoutUI: FileManager.UnmountOptions { fatalError() }
}

public extension FileManager.VolumeEnumerationOptions {
    public static var produceFileReferenceURLs: FileManager.VolumeEnumerationOptions { fatalError() }
    public static var skipHiddenVolumes: FileManager.VolumeEnumerationOptions { fatalError() }
}

public extension FileProtectionType {
    public static var complete: FileProtectionType { fatalError() }
    public static var completeUnlessOpen: FileProtectionType { fatalError() }
    public static var completeUntilFirstUserAuthentication: FileProtectionType { fatalError() }
    public static var none: FileProtectionType { fatalError() }
}

public extension FileWrapper {
    public func addFile(withPath path: String) -> String { fatalError() }
    public func addSymbolicLink(withDestination path: String, preferredFilename filename: String) -> String { fatalError() }
    public var fileAttributes: [String : Any] { get { fatalError() } set { fatalError() } }
    public convenience init(URL url: URL, options: FileWrapper.ReadingOptions) throws { fatalError() }
    public convenience init?(path: String) { fatalError() }
    public convenience init?(serializedRepresentation serializeRepresentation: Data) { fatalError() }
    public convenience init(symbolicLinkWithDestination path: String) { fatalError() }
    public convenience init(symbolicLinkWithDestinationURL url: URL) { fatalError() }
    public func keyForChildFileWrapper(_ child: FileWrapper) -> String? { fatalError() }
    public func needsToBeUpdated(fromPath path: String) -> Bool { fatalError() }
    public func symbolicLinkDestination() -> String { fatalError() }
    public func update(fromPath path: String) -> Bool { fatalError() }
    public func write(toFile path: String, atomically atomicFlag: Bool, updateFilenames updateFilenamesFlag: Bool) -> Bool { fatalError() }
}

public extension FileWrapper.ReadingOptions {
    public static var immediate: FileWrapper.ReadingOptions { fatalError() }
    public static var withoutMapping: FileWrapper.ReadingOptions { fatalError() }
}

public extension FileWrapper.WritingOptions {
    public static var atomic: FileWrapper.WritingOptions { fatalError() }
    public static var withNameUpdating: FileWrapper.WritingOptions { fatalError() }
}

public extension FloatingPointFormatStyle {
    public var attributed: FloatingPointFormatStyle.Attributed { get { fatalError() } }
    public func consuming(_ input: String, startingAt index: String.Index, in bounds: Range<String.Index>) throws -> (upperBound: String.Index, output: Double)? { fatalError() }
    public func decimalSeparator(strategy: NumberFormatStyleConfiguration.DecimalSeparatorDisplayStrategy) -> FloatingPointFormatStyle { fatalError() }
    public init(locale: Locale) { fatalError() }
    public static func localizedDouble(locale: Locale) -> Self { fatalError() }
    public func notation(_ notation: NumberFormatStyleConfiguration.Notation) -> FloatingPointFormatStyle { fatalError() }
    public static var number: FloatingPointFormatStyle { fatalError() }
    public func rounded(rule: NumberFormatStyleConfiguration.RoundingRule, increment: Double?) -> FloatingPointFormatStyle { fatalError() }
    public func scale(_ multiplicand: Double) -> FloatingPointFormatStyle { fatalError() }
    public func sign(strategy: NumberFormatStyleConfiguration.SignDisplayStrategy) -> FloatingPointFormatStyle { fatalError() }
}

public extension FloatingPointFormatStyle.Attributed {
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func format(_ value: Double) -> AttributedString { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public func locale(_ locale: Locale) -> FloatingPointFormatStyle.Attributed { fatalError() }
}

public extension FloatingPointFormatStyle.Currency {
    public var attributed: FloatingPointFormatStyle.Attributed { get { fatalError() } }
    public func consuming(_ input: String, startingAt index: String.Index, in bounds: Range<String.Index>) throws -> (upperBound: String.Index, output: Double)? { fatalError() }
    public var currencyCode: String { fatalError() }
    public func decimalSeparator(strategy: CurrencyFormatStyleConfiguration.DecimalSeparatorDisplayStrategy) -> FloatingPointFormatStyle.Currency { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func format(_ value: Double) -> String { fatalError() }
    public func grouping(_ group: CurrencyFormatStyleConfiguration.Grouping) -> FloatingPointFormatStyle.Currency { fatalError() }
    public init(code: String, locale: Locale) { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public var locale: Locale { fatalError() }
    public func locale(_ locale: Locale) -> FloatingPointFormatStyle.Currency { fatalError() }
    public func notation(_ notation: CurrencyFormatStyleConfiguration.Notation) -> FloatingPointFormatStyle.Currency { fatalError() }
    public func precision(_ p: CurrencyFormatStyleConfiguration.Precision) -> FloatingPointFormatStyle.Currency { fatalError() }
    public func presentation(_ p: CurrencyFormatStyleConfiguration.Presentation) -> FloatingPointFormatStyle.Currency { fatalError() }
    public func rounded(rule: CurrencyFormatStyleConfiguration.RoundingRule, increment: Double?) -> FloatingPointFormatStyle.Currency { fatalError() }
    public func scale(_ multiplicand: Double) -> FloatingPointFormatStyle.Currency { fatalError() }
    public func sign(strategy: CurrencyFormatStyleConfiguration.SignDisplayStrategy) -> FloatingPointFormatStyle.Currency { fatalError() }
}

public extension FloatingPointFormatStyle.Percent {
    public var attributed: FloatingPointFormatStyle.Attributed { get { fatalError() } }
    public func consuming(_ input: String, startingAt index: String.Index, in bounds: Range<String.Index>) throws -> (upperBound: String.Index, output: Double)? { fatalError() }
    public func decimalSeparator(strategy: FloatingPointFormatStyle.Percent.Configuration.DecimalSeparatorDisplayStrategy) -> FloatingPointFormatStyle.Percent { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func format(_ value: Double) -> String { fatalError() }
    public func grouping(_ group: FloatingPointFormatStyle.Percent.Configuration.Grouping) -> FloatingPointFormatStyle.Percent { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(locale: Locale) { fatalError() }
    public var locale: Locale { fatalError() }
    public func locale(_ locale: Locale) -> FloatingPointFormatStyle.Percent { fatalError() }
    public static func localizedDoublePercentage(locale: Locale) -> Self { fatalError() }
    public func notation(_ notation: FloatingPointFormatStyle.Percent.Configuration.Notation) -> FloatingPointFormatStyle.Percent { fatalError() }
    public static var percent: FloatingPointFormatStyle.Percent { fatalError() }
    public func precision(_ p: FloatingPointFormatStyle.Percent.Configuration.Precision) -> FloatingPointFormatStyle.Percent { fatalError() }
    public func rounded(rule: FloatingPointFormatStyle.Percent.Configuration.RoundingRule, increment: Double?) -> FloatingPointFormatStyle.Percent { fatalError() }
    public func scale(_ multiplicand: Double) -> FloatingPointFormatStyle.Percent { fatalError() }
    public func sign(strategy: FloatingPointFormatStyle.Percent.Configuration.SignDisplayStrategy) -> FloatingPointFormatStyle.Percent { fatalError() }
}

public extension FloatingPointParseStrategy {
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public var formatStyle: Format { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public var lenient: Bool { fatalError() }
    public func parse(_ value: String) throws -> Format.FormatInput { fatalError() }
}

public extension FormatStyle {
    public static func byteCount(style: ByteCountFormatStyle.Style, allowedUnits: ByteCountFormatStyle.Units, spellsOutZero: Bool, includesActualByteCount: Bool) -> Self { fatalError() }
    public static func components(style: Date.ComponentsFormatStyle.Style, fields: Set<Date.ComponentsFormatStyle.Field>?) -> Self { fatalError() }
    public static var dateTime: Date.FormatStyle { fatalError() }
    public static var interval: Date.IntervalFormatStyle { fatalError() }
    public static var iso8601: Date.ISO8601FormatStyle { fatalError() }
    public static func name(style: PersonNameComponents.FormatStyle.Style) -> Self { fatalError() }
    public static var number: FloatingPointFormatStyle { fatalError() }
    public static var percent: FloatingPointFormatStyle.Percent { fatalError() }
    public static func relative(presentation: Date.RelativeFormatStyle.Presentation, unitsStyle: Date.RelativeFormatStyle.UnitsStyle) -> Self { fatalError() }
    public static var timeDuration: Date.ComponentsFormatStyle { fatalError() }
    public static var url: URL.FormatStyle { fatalError() }
    public static func verbatim(_ format: Date.FormatString, locale: Locale?, timeZone: TimeZone, calendar: Calendar) -> Date.VerbatimFormatStyle { fatalError() }
}

public extension FormatStyleCapitalizationContext {
    public static var beginningOfSentence: FormatStyleCapitalizationContext { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public static var listItem: FormatStyleCapitalizationContext { fatalError() }
    public static var middleOfSentence: FormatStyleCapitalizationContext { fatalError() }
    public static var standalone: FormatStyleCapitalizationContext { fatalError() }
    public static var unknown: FormatStyleCapitalizationContext { fatalError() }
}

public extension Formatter {
    public func editingString(for obj: Any) -> String? { fatalError() }
}

public extension HTTPCookie {
    public var comment: String? { get { fatalError() } }
    public var commentURL: URL? { get { fatalError() } }
    public class func cookies(withResponseHeaderFields headerFields: [String : String], for URL: URL) -> [HTTPCookie] { fatalError() }
    public var domain: String { get { fatalError() } }
    public var expiresDate: Date? { get { fatalError() } }
    public convenience init?(properties: [HTTPCookiePropertyKey : Any]) { fatalError() }
    public var isHTTPOnly: Bool { get { fatalError() } }
    public var isSecure: Bool { get { fatalError() } }
    public var isSessionOnly: Bool { get { fatalError() } }
    public var name: String { get { fatalError() } }
    public var path: String { get { fatalError() } }
    public var portList: [NSNumber]? { get { fatalError() } }
    public var properties: [HTTPCookiePropertyKey : Any]? { get { fatalError() } }
    public class func requestHeaderFields(with cookies: [HTTPCookie]) -> [String : String] { fatalError() }
    public var sameSitePolicy: HTTPCookieStringPolicy? { get { fatalError() } }
    public var value: String { get { fatalError() } }
    public var version: Int { get { fatalError() } }
}

public extension HTTPCookiePropertyKey {
    public static var comment: HTTPCookiePropertyKey { fatalError() }
    public static var commentURL: HTTPCookiePropertyKey { fatalError() }
    public static var discard: HTTPCookiePropertyKey { fatalError() }
    public static var domain: HTTPCookiePropertyKey { fatalError() }
    public static var expires: HTTPCookiePropertyKey { fatalError() }
    public static var maximumAge: HTTPCookiePropertyKey { fatalError() }
    public static var name: HTTPCookiePropertyKey { fatalError() }
    public static var originURL: HTTPCookiePropertyKey { fatalError() }
    public static var path: HTTPCookiePropertyKey { fatalError() }
    public static var port: HTTPCookiePropertyKey { fatalError() }
    public static var sameSitePolicy: HTTPCookiePropertyKey { fatalError() }
    public static var secure: HTTPCookiePropertyKey { fatalError() }
    public static var value: HTTPCookiePropertyKey { fatalError() }
    public static var version: HTTPCookiePropertyKey { fatalError() }
}

public extension HTTPCookieStorage {
    public var cookieAcceptPolicy: HTTPCookie.AcceptPolicy { get { fatalError() } set { fatalError() } }
    public var cookies: [HTTPCookie]? { get { fatalError() } }
    public func cookies(for task: URLSessionTask) async -> [HTTPCookie]? { fatalError() }
    public func deleteCookie(_ cookie: HTTPCookie) { fatalError() }
    public func getCookiesFor(_ task: URLSessionTask, completionHandler: @escaping @Sendable ([HTTPCookie]?) -> Void) { fatalError() }
    public func removeCookies(since date: Date) { fatalError() }
    public func setCookie(_ cookie: HTTPCookie) { fatalError() }
    public func setCookies(_ cookies: [HTTPCookie], for URL: URL?, mainDocumentURL: URL?) { fatalError() }
    public class var shared: HTTPCookieStorage { fatalError() }
    public class func sharedCookieStorage(forGroupContainerIdentifier identifier: String) -> HTTPCookieStorage { fatalError() }
    public func sortedCookies(using sortOrder: [NSSortDescriptor]) -> [HTTPCookie] { fatalError() }
    public func storeCookies(_ cookies: [HTTPCookie], for task: URLSessionTask) { fatalError() }
}

public extension HTTPCookieStringPolicy {
    public static var sameSiteLax: HTTPCookieStringPolicy { fatalError() }
    public static var sameSiteStrict: HTTPCookieStringPolicy { fatalError() }
}

public extension HTTPURLResponse {
    public var allHeaderFields: [AnyHashable : Any] { get { fatalError() } }
    public convenience init?(URL url: URL, statusCode: Int, HTTPVersion: String?, headerFields: [String : String]?) { fatalError() }
    public convenience init?(url: URL, statusCode: Int, httpVersion HTTPVersion: String?, headerFields: [String : String]?) { fatalError() }
    public class func localizedString(forStatusCode statusCode: Int) -> String { fatalError() }
    public var statusCode: Int { get { fatalError() } }
    public func value(forHTTPHeaderField field: String) -> String? { fatalError() }
}

public extension Host {
    public var address: String? { get { fatalError() } }
    public var addresses: [String] { get { fatalError() } }
    public class func current() -> Self { fatalError() }
    public convenience init(address: String) { fatalError() }
    public convenience init(name: String?) { fatalError() }
    public func isEqual(to aHost: Host) -> Bool { fatalError() }
    public var localizedName: String? { get { fatalError() } }
    public var name: String? { get { fatalError() } }
    public var names: [String] { get { fatalError() } }
}

public extension ISO8601DateFormatter {
    public var formatOptions: ISO8601DateFormatter.Options { get { fatalError() } set { fatalError() } }
    public class func string(from date: Date, timeZone: TimeZone, formatOptions: ISO8601DateFormatter.Options) -> String { fatalError() }
    public var timeZone: TimeZone! { get { fatalError() } set { fatalError() } }
}

public extension ISO8601DateFormatter.Options {
    public static var withColonSeparatorInTime: ISO8601DateFormatter.Options { fatalError() }
    public static var withColonSeparatorInTimeZone: ISO8601DateFormatter.Options { fatalError() }
    public static var withDashSeparatorInDate: ISO8601DateFormatter.Options { fatalError() }
    public static var withDay: ISO8601DateFormatter.Options { fatalError() }
    public static var withFractionalSeconds: ISO8601DateFormatter.Options { fatalError() }
    public static var withFullDate: ISO8601DateFormatter.Options { fatalError() }
    public static var withFullTime: ISO8601DateFormatter.Options { fatalError() }
    public static var withInternetDateTime: ISO8601DateFormatter.Options { fatalError() }
    public static var withMonth: ISO8601DateFormatter.Options { fatalError() }
    public static var withSpaceBetweenDateAndTime: ISO8601DateFormatter.Options { fatalError() }
    public static var withTime: ISO8601DateFormatter.Options { fatalError() }
    public static var withTimeZone: ISO8601DateFormatter.Options { fatalError() }
    public static var withWeekOfYear: ISO8601DateFormatter.Options { fatalError() }
    public static var withYear: ISO8601DateFormatter.Options { fatalError() }
}

public extension InflectionRule {
    public static func canInflect(language: String) -> Bool { fatalError() }
    public static var canInflectPreferredLocalization: Bool { fatalError() }
}

public extension InlinePresentationIntent {
    public static var blockHTML: InlinePresentationIntent { fatalError() }
    public static var code: InlinePresentationIntent { fatalError() }
    public static var emphasized: InlinePresentationIntent { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public static var inlineHTML: InlinePresentationIntent { fatalError() }
    public static var lineBreak: InlinePresentationIntent { fatalError() }
    public static var softBreak: InlinePresentationIntent { fatalError() }
    public static var strikethrough: InlinePresentationIntent { fatalError() }
    public static var stronglyEmphasized: InlinePresentationIntent { fatalError() }
}

public extension InputStream {
    public func getBuffer(_ buffer: UnsafeMutablePointer<UnsafeMutablePointer<UInt8>?>, length len: UnsafeMutablePointer<Int>) -> Bool { fatalError() }
    public var hasBytesAvailable: Bool { get { fatalError() } }
    public convenience init?(URL url: URL) { fatalError() }
    public convenience init(data: Data) { fatalError() }
    public convenience init?(fileAtPath path: String) { fatalError() }
    public convenience init?(url: URL) { fatalError() }
    public func read(_ buffer: UnsafeMutablePointer<UInt8>, maxLength len: Int) -> Int { fatalError() }
}

public extension IntegerFormatStyle {
    public var attributed: IntegerFormatStyle.Attributed { get { fatalError() } }
    public func consuming(_ input: String, startingAt index: String.Index, in bounds: Range<String.Index>) throws -> (upperBound: String.Index, output: Int64)? { fatalError() }
    public func decimalSeparator(strategy: NumberFormatStyleConfiguration.DecimalSeparatorDisplayStrategy) -> IntegerFormatStyle { fatalError() }
    public init(locale: Locale) { fatalError() }
    public static func localizedInteger(locale: Locale) -> Self { fatalError() }
    public func notation(_ notation: NumberFormatStyleConfiguration.Notation) -> IntegerFormatStyle { fatalError() }
    public static var number: IntegerFormatStyle { fatalError() }
    public func precision(_ p: NumberFormatStyleConfiguration.Precision) -> IntegerFormatStyle { fatalError() }
    public func rounded(rule: NumberFormatStyleConfiguration.RoundingRule, increment: Int?) -> IntegerFormatStyle { fatalError() }
    public func scale(_ multiplicand: Double) -> IntegerFormatStyle { fatalError() }
    public func sign(strategy: NumberFormatStyleConfiguration.SignDisplayStrategy) -> IntegerFormatStyle { fatalError() }
}

public extension IntegerFormatStyle.Attributed {
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func format(_ value: Int64) -> AttributedString { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public func locale(_ locale: Locale) -> IntegerFormatStyle.Attributed { fatalError() }
}

public extension IntegerFormatStyle.Currency {
    public var attributed: IntegerFormatStyle.Attributed { get { fatalError() } }
    public func consuming(_ input: String, startingAt index: String.Index, in bounds: Range<String.Index>) throws -> (upperBound: String.Index, output: Int64)? { fatalError() }
    public var currencyCode: String { fatalError() }
    public func decimalSeparator(strategy: CurrencyFormatStyleConfiguration.DecimalSeparatorDisplayStrategy) -> IntegerFormatStyle.Currency { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func format(_ value: Int64) -> String { fatalError() }
    public func grouping(_ group: CurrencyFormatStyleConfiguration.Grouping) -> IntegerFormatStyle.Currency { fatalError() }
    public init(code: String, locale: Locale) { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public var locale: Locale { fatalError() }
    public func locale(_ locale: Locale) -> IntegerFormatStyle.Currency { fatalError() }
    public static func localizedIntegerCurrency(code: Locale.Currency, locale: Locale) -> Self { fatalError() }
    public func notation(_ notation: CurrencyFormatStyleConfiguration.Notation) -> IntegerFormatStyle.Currency { fatalError() }
    public func precision(_ p: CurrencyFormatStyleConfiguration.Precision) -> IntegerFormatStyle.Currency { fatalError() }
    public func presentation(_ p: CurrencyFormatStyleConfiguration.Presentation) -> IntegerFormatStyle.Currency { fatalError() }
    public func rounded(rule: CurrencyFormatStyleConfiguration.RoundingRule, increment: Int?) -> IntegerFormatStyle.Currency { fatalError() }
    public func scale(_ multiplicand: Double) -> IntegerFormatStyle.Currency { fatalError() }
    public func sign(strategy: CurrencyFormatStyleConfiguration.SignDisplayStrategy) -> IntegerFormatStyle.Currency { fatalError() }
}

public extension IntegerFormatStyle.Percent {
    public var attributed: IntegerFormatStyle.Attributed { get { fatalError() } }
    public func consuming(_ input: String, startingAt index: String.Index, in bounds: Range<String.Index>) throws -> (upperBound: String.Index, output: Int64)? { fatalError() }
    public func decimalSeparator(strategy: IntegerFormatStyle.Percent.Configuration.DecimalSeparatorDisplayStrategy) -> IntegerFormatStyle.Percent { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func format(_ value: Int64) -> String { fatalError() }
    public func grouping(_ group: IntegerFormatStyle.Percent.Configuration.Grouping) -> IntegerFormatStyle.Percent { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(locale: Locale) { fatalError() }
    public var locale: Locale { fatalError() }
    public func locale(_ locale: Locale) -> IntegerFormatStyle.Percent { fatalError() }
    public static func localizedIntegerPercentage(locale: Locale) -> Self { fatalError() }
    public func notation(_ notation: IntegerFormatStyle.Percent.Configuration.Notation) -> IntegerFormatStyle.Percent { fatalError() }
    public static var percent: IntegerFormatStyle.Percent { fatalError() }
    public func precision(_ p: IntegerFormatStyle.Percent.Configuration.Precision) -> IntegerFormatStyle.Percent { fatalError() }
    public func rounded(rule: IntegerFormatStyle.Percent.Configuration.RoundingRule, increment: Int?) -> IntegerFormatStyle.Percent { fatalError() }
    public func scale(_ multiplicand: Double) -> IntegerFormatStyle.Percent { fatalError() }
    public func sign(strategy: IntegerFormatStyle.Percent.Configuration.SignDisplayStrategy) -> IntegerFormatStyle.Percent { fatalError() }
}

public extension IntegerParseStrategy {
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public var formatStyle: Format { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public var lenient: Bool { fatalError() }
    public func parse(_ value: String) throws -> Format.FormatInput { fatalError() }
}

public extension JSONDecoder {
    public var allowsJSON5: Bool { get { fatalError() } set { fatalError() } }
    public var assumesTopLevelDictionary: Bool { get { fatalError() } set { fatalError() } }
    public var dataDecodingStrategy: JSONDecoder.DataDecodingStrategy { get { fatalError() } set { fatalError() } }
    public var dateDecodingStrategy: JSONDecoder.DateDecodingStrategy { get { fatalError() } set { fatalError() } }
    public var keyDecodingStrategy: JSONDecoder.KeyDecodingStrategy { get { fatalError() } set { fatalError() } }
    public var nonConformingFloatDecodingStrategy: JSONDecoder.NonConformingFloatDecodingStrategy { get { fatalError() } set { fatalError() } }
    public var userInfo: [CodingUserInfoKey : Any] { get { fatalError() } set { fatalError() } }
}

public extension JSONEncoder {
    public var dataEncodingStrategy: JSONEncoder.DataEncodingStrategy { get { fatalError() } set { fatalError() } }
    public var dateEncodingStrategy: JSONEncoder.DateEncodingStrategy { get { fatalError() } set { fatalError() } }
    public var keyEncodingStrategy: JSONEncoder.KeyEncodingStrategy { get { fatalError() } set { fatalError() } }
    public var nonConformingFloatEncodingStrategy: JSONEncoder.NonConformingFloatEncodingStrategy { get { fatalError() } set { fatalError() } }
    public var userInfo: [CodingUserInfoKey : Any] { get { fatalError() } set { fatalError() } }
}

public extension JSONEncoder.OutputFormatting {
    public static var withoutEscapingSlashes: JSONEncoder.OutputFormatting { fatalError() }
}

public extension JSONSerialization {
    public class func data(withJSONObject obj: Any, options opt: JSONSerialization.WritingOptions) throws -> Data { fatalError() }
    public class func isValidJSONObject(_ obj: Any) -> Bool { fatalError() }
    public class func jsonObject(with stream: InputStream, options opt: JSONSerialization.ReadingOptions) throws -> Any { fatalError() }
    public class func writeJSONObject(_ obj: Any, to stream: OutputStream, options opt: JSONSerialization.WritingOptions, error: NSErrorPointer) -> Int { fatalError() }
}

public extension JSONSerialization.ReadingOptions {
    public static var allowFragments: JSONSerialization.ReadingOptions { fatalError() }
    public static var fragmentsAllowed: JSONSerialization.ReadingOptions { fatalError() }
    public static var json5Allowed: JSONSerialization.ReadingOptions { fatalError() }
    public static var mutableContainers: JSONSerialization.ReadingOptions { fatalError() }
    public static var mutableLeaves: JSONSerialization.ReadingOptions { fatalError() }
    public static var topLevelDictionaryAssumed: JSONSerialization.ReadingOptions { fatalError() }
}

public extension JSONSerialization.WritingOptions {
    public static var fragmentsAllowed: JSONSerialization.WritingOptions { fatalError() }
    public static var prettyPrinted: JSONSerialization.WritingOptions { fatalError() }
    public static var sortedKeys: JSONSerialization.WritingOptions { fatalError() }
    public static var withoutEscapingSlashes: JSONSerialization.WritingOptions { fatalError() }
}

public extension KeyPathComparator {
    public func compare(_ lhs: Compared, _ rhs: Compared) -> ComparisonResult { fatalError() }
    public var keyPath: any PartialKeyPath<Compared> & Sendable { fatalError() }
    public var order: SortOrder { get { fatalError() } set { fatalError() } }
}

public extension LengthFormatter {
    public func getObjectValue(_ obj: AutoreleasingUnsafeMutablePointer<AnyObject?>?, for string: String, errorDescription error: AutoreleasingUnsafeMutablePointer<NSString?>?) -> Bool { fatalError() }
    public var isForPersonHeightUse: Bool { get { fatalError() } set { fatalError() } }
    public var numberFormatter: NumberFormatter! { get { fatalError() } set { fatalError() } }
    public func string(fromMeters numberInMeters: Double) -> String { fatalError() }
    public func string(fromValue value: Double, unit: LengthFormatter.Unit) -> String { fatalError() }
    public func unitString(fromMeters numberInMeters: Double, usedUnit unitp: UnsafeMutablePointer<LengthFormatter.Unit>?) -> String { fatalError() }
    public func unitString(fromValue value: Double, unit: LengthFormatter.Unit) -> String { fatalError() }
    public var unitStyle: Formatter.UnitStyle { get { fatalError() } set { fatalError() } }
}

public extension ListFormatStyle {
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func format(_ value: Base) -> String { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(memberStyle: Style) { fatalError() }
    public var listType: ListFormatStyle<Style, Base>.ListType { fatalError() }
    public var locale: Locale { fatalError() }
    public func locale(_ locale: Locale) -> ListFormatStyle<Style, Base> { fatalError() }
    public var width: ListFormatStyle<Style, Base>.Width { fatalError() }
}

public extension ListFormatStyle.ListType {
    public var rawValue: Int { get { fatalError() } }
}

public extension ListFormatStyle.Width {
    public var rawValue: Int { get { fatalError() } }
}

public extension ListFormatter {
    public var itemFormatter: Formatter? { get { fatalError() } set { fatalError() } }
    public var locale: Locale! { get { fatalError() } set { fatalError() } }
    public class func localizedString(byJoining strings: [String]) -> String { fatalError() }
    public func string(for obj: Any?) -> String? { fatalError() }
    public func string(from items: [Any]) -> String? { fatalError() }
}

public extension Locale {
    public var alternateQuotationBeginDelimiter: String? { get { fatalError() } }
    public var alternateQuotationEndDelimiter: String? { get { fatalError() } }
    public static var availableIdentifiers: [String] { fatalError() }
    public var availableNumberingSystems: [Locale.NumberingSystem] { get { fatalError() } }
    public var calendar: Calendar { get { fatalError() } }
    public static func canonicalIdentifier(from string: String) -> String { fatalError() }
    public static func canonicalLanguageIdentifier(from string: String) -> String { fatalError() }
    public static func characterDirection(forLanguage isoLangCode: String) -> Locale.LanguageDirection { fatalError() }
    public var collation: Locale.Collation { get { fatalError() } }
    public var collationIdentifier: String? { get { fatalError() } }
    public var collatorIdentifier: String? { get { fatalError() } }
    public static var commonISOCurrencyCodes: [String] { fatalError() }
    public static func components(fromIdentifier string: String) -> [String : String] { fatalError() }
    public var currency: Locale.Currency? { get { fatalError() } }
    public var currencyCode: String? { get { fatalError() } }
    public var currencySymbol: String? { get { fatalError() } }
    public var decimalSeparator: String? { get { fatalError() } }
    public var exemplarCharacterSet: CharacterSet? { get { fatalError() } }
    public var firstDayOfWeek: Locale.Weekday { get { fatalError() } }
    public var groupingSeparator: String? { get { fatalError() } }
    public var hourCycle: Locale.HourCycle { get { fatalError() } }
    public init(components: Locale.Components) { fatalError() }
    public init(languageCode: Locale.LanguageCode?, script: Locale.Script?, languageRegion: Locale.Region?) { fatalError() }
    public init(languageComponents: Locale.Language.Components) { fatalError() }
    public static var isoCurrencyCodes: [String] { fatalError() }
    public static var isoLanguageCodes: [String] { fatalError() }
    public static var isoRegionCodes: [String] { fatalError() }
    public var language: Locale.Language { get { fatalError() } }
    public static func lineDirection(forLanguage isoLangCode: String) -> Locale.LanguageDirection { fatalError() }
    public func localizedString(for calendarIdentifier: Calendar.Identifier) -> String? { fatalError() }
    public func localizedString(forCollationIdentifier collationIdentifier: String) -> String? { fatalError() }
    public func localizedString(forCollatorIdentifier collatorIdentifier: String) -> String? { fatalError() }
    public func localizedString(forCurrencyCode currencyCode: String) -> String? { fatalError() }
    public func localizedString(forIdentifier identifier: String) -> String? { fatalError() }
    public func localizedString(forLanguageCode languageCode: String) -> String? { fatalError() }
    public func localizedString(forRegionCode regionCode: String) -> String? { fatalError() }
    public func localizedString(forScriptCode scriptCode: String) -> String? { fatalError() }
    public func localizedString(forVariantCode variantCode: String) -> String? { fatalError() }
    public var measurementSystem: Locale.MeasurementSystem { get { fatalError() } }
    public var numberingSystem: Locale.NumberingSystem { get { fatalError() } }
    public static var preferredLanguages: [String] { fatalError() }
    public var quotationBeginDelimiter: String? { get { fatalError() } }
    public var quotationEndDelimiter: String? { get { fatalError() } }
    public var region: Locale.Region? { get { fatalError() } }
    public var scriptCode: String? { get { fatalError() } }
    public var subdivision: Locale.Subdivision? { get { fatalError() } }
    public var timeZone: TimeZone? { get { fatalError() } }
    public var usesMetricSystem: Bool { get { fatalError() } }
    public var variant: Locale.Variant? { get { fatalError() } }
    public var variantCode: String? { get { fatalError() } }
    public static func windowsLocaleCode(fromIdentifier identifier: String) -> Int? { fatalError() }
}

public extension Locale.Collation {
    public static var availableCollations: [Locale.Collation] { fatalError() }
    public static func availableCollations(for language: Locale.Language) -> [Locale.Collation] { fatalError() }
    public var debugDescription: String { get { fatalError() } }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public var identifier: String { get { fatalError() } set { fatalError() } }
    public init(_ identifier: String) { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(stringLiteral value: String) { fatalError() }
    public static var searchRules: Locale.Collation { fatalError() }
    public static var standard: Locale.Collation { fatalError() }
}

public extension Locale.Components {
    public var calendar: Calendar.Identifier? { fatalError() }
    public var collation: Locale.Collation? { fatalError() }
    public var currency: Locale.Currency? { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public var firstDayOfWeek: Locale.Weekday? { fatalError() }
    public var hourCycle: Locale.HourCycle? { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(identifier: String) { fatalError() }
    public init(languageCode: Locale.LanguageCode?, script: Locale.Script?, languageRegion: Locale.Region?) { fatalError() }
    public init(locale: Locale) { fatalError() }
    public var languageComponents: Locale.Language.Components { fatalError() }
    public var measurementSystem: Locale.MeasurementSystem? { fatalError() }
    public var numberingSystem: Locale.NumberingSystem? { fatalError() }
    public var region: Locale.Region? { fatalError() }
    public var subdivision: Locale.Subdivision? { fatalError() }
    public var timeZone: TimeZone? { fatalError() }
    public var variant: Locale.Variant? { fatalError() }
}

public extension Locale.Currency {
    public var debugDescription: String { get { fatalError() } }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public var identifier: String { get { fatalError() } set { fatalError() } }
    public init(_ identifier: String) { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(stringLiteral value: String) { fatalError() }
    public var isISOCurrency: Bool { get { fatalError() } }
    public static var isoCurrencies: [Locale.Currency] { fatalError() }
    public static var unknown: Locale.Currency { fatalError() }
}

public extension Locale.HourCycle {
    public var rawValue: String { get { fatalError() } }
}

public extension Locale.Language {
    public var characterDirection: Locale.LanguageDirection { get { fatalError() } }
    public func hasCommonParent(with language: Locale.Language) -> Bool { fatalError() }
    public init(components: Locale.Language.Components) { fatalError() }
    public init(languageCode: Locale.LanguageCode?, script: Locale.Script?, region: Locale.Region?) { fatalError() }
    public func isEquivalent(to language: Locale.Language) -> Bool { fatalError() }
    public var lineLayoutDirection: Locale.LanguageDirection { get { fatalError() } }
    public var maximalIdentifier: String { get { fatalError() } }
    public var minimalIdentifier: String { get { fatalError() } }
    public var parent: Locale.Language? { get { fatalError() } }
    public var region: Locale.Region? { get { fatalError() } }
    public var script: Locale.Script? { get { fatalError() } }
    public static var systemLanguages: [Locale.Language] { fatalError() }
}

public extension Locale.Language.Components {
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(identifier: String) { fatalError() }
    public init(language: Locale.Language) { fatalError() }
    public init(languageCode: Locale.LanguageCode?, script: Locale.Script?, region: Locale.Region?) { fatalError() }
    public var languageCode: Locale.LanguageCode? { fatalError() }
    public var region: Locale.Region? { fatalError() }
    public var script: Locale.Script? { fatalError() }
}

public extension Locale.LanguageCode {
    public static var ainu: Locale.LanguageCode { fatalError() }
    public static var albanian: Locale.LanguageCode { fatalError() }
    public static var amharic: Locale.LanguageCode { fatalError() }
    public static var apacheWestern: Locale.LanguageCode { fatalError() }
    public static var arabic: Locale.LanguageCode { fatalError() }
    public static var armenian: Locale.LanguageCode { fatalError() }
    public static var assamese: Locale.LanguageCode { fatalError() }
    public static var assyrian: Locale.LanguageCode { fatalError() }
    public static var azerbaijani: Locale.LanguageCode { fatalError() }
    public static var bangla: Locale.LanguageCode { fatalError() }
    public static var belarusian: Locale.LanguageCode { fatalError() }
    public static var bodo: Locale.LanguageCode { fatalError() }
    public static var bulgarian: Locale.LanguageCode { fatalError() }
    public static var burmese: Locale.LanguageCode { fatalError() }
    public static var cantonese: Locale.LanguageCode { fatalError() }
    public static var catalan: Locale.LanguageCode { fatalError() }
    public static var cherokee: Locale.LanguageCode { fatalError() }
    public static var chinese: Locale.LanguageCode { fatalError() }
    public static var croatian: Locale.LanguageCode { fatalError() }
    public static var czech: Locale.LanguageCode { fatalError() }
    public static var danish: Locale.LanguageCode { fatalError() }
    public static var dhivehi: Locale.LanguageCode { fatalError() }
    public static var dogri: Locale.LanguageCode { fatalError() }
    public static var dutch: Locale.LanguageCode { fatalError() }
    public static var dzongkha: Locale.LanguageCode { fatalError() }
    public static var estonian: Locale.LanguageCode { fatalError() }
    public static var faroese: Locale.LanguageCode { fatalError() }
    public static var finnish: Locale.LanguageCode { fatalError() }
    public static var french: Locale.LanguageCode { fatalError() }
    public static var fula: Locale.LanguageCode { fatalError() }
    public static var georgian: Locale.LanguageCode { fatalError() }
    public static var german: Locale.LanguageCode { fatalError() }
    public static var greek: Locale.LanguageCode { fatalError() }
    public static var gujarati: Locale.LanguageCode { fatalError() }
    public static var hawaiian: Locale.LanguageCode { fatalError() }
    public static var hebrew: Locale.LanguageCode { fatalError() }
    public static var hindi: Locale.LanguageCode { fatalError() }
    public static var hungarian: Locale.LanguageCode { fatalError() }
    public static var icelandic: Locale.LanguageCode { fatalError() }
    public static var igbo: Locale.LanguageCode { fatalError() }
    public static var indonesian: Locale.LanguageCode { fatalError() }
    public static var irish: Locale.LanguageCode { fatalError() }
    public var isISOLanguage: Bool { get { fatalError() } }
    public static var isoLanguageCodes: [Locale.LanguageCode] { fatalError() }
    public static var italian: Locale.LanguageCode { fatalError() }
    public static var japanese: Locale.LanguageCode { fatalError() }
    public static var kannada: Locale.LanguageCode { fatalError() }
    public static var kashmiri: Locale.LanguageCode { fatalError() }
    public static var kazakh: Locale.LanguageCode { fatalError() }
    public static var khmer: Locale.LanguageCode { fatalError() }
    public static var konkani: Locale.LanguageCode { fatalError() }
    public static var korean: Locale.LanguageCode { fatalError() }
    public static var kurdish: Locale.LanguageCode { fatalError() }
    public static var kurdishSorani: Locale.LanguageCode { fatalError() }
    public static var kyrgyz: Locale.LanguageCode { fatalError() }
    public static var lao: Locale.LanguageCode { fatalError() }
    public static var latvian: Locale.LanguageCode { fatalError() }
    public static var lithuanian: Locale.LanguageCode { fatalError() }
    public static var macedonian: Locale.LanguageCode { fatalError() }
    public static var maithili: Locale.LanguageCode { fatalError() }
    public static var malay: Locale.LanguageCode { fatalError() }
    public static var malayalam: Locale.LanguageCode { fatalError() }
    public static var maltese: Locale.LanguageCode { fatalError() }
    public static var manipuri: Locale.LanguageCode { fatalError() }
    public static var marathi: Locale.LanguageCode { fatalError() }
    public static var mongolian: Locale.LanguageCode { fatalError() }
    public static var multiple: Locale.LanguageCode { fatalError() }
    // UNPARSED var: static var māori: Locale.LanguageCode { get }
    public static var navajo: Locale.LanguageCode { fatalError() }
    public static var nepali: Locale.LanguageCode { fatalError() }
    public static var norwegian: Locale.LanguageCode { fatalError() }
    // UNPARSED var: static var norwegianBokmål: Locale.LanguageCode { get }
    public static var norwegianNynorsk: Locale.LanguageCode { fatalError() }
    public static var odia: Locale.LanguageCode { fatalError() }
    public static var pashto: Locale.LanguageCode { fatalError() }
    public static var persian: Locale.LanguageCode { fatalError() }
    public static var polish: Locale.LanguageCode { fatalError() }
    public static var portuguese: Locale.LanguageCode { fatalError() }
    public static var punjabi: Locale.LanguageCode { fatalError() }
    public static var rohingya: Locale.LanguageCode { fatalError() }
    public static var romanian: Locale.LanguageCode { fatalError() }
    public static var russian: Locale.LanguageCode { fatalError() }
    public static var samoan: Locale.LanguageCode { fatalError() }
    public static var sanskrit: Locale.LanguageCode { fatalError() }
    public static var santali: Locale.LanguageCode { fatalError() }
    public static var serbian: Locale.LanguageCode { fatalError() }
    public static var sindhi: Locale.LanguageCode { fatalError() }
    public static var sinhala: Locale.LanguageCode { fatalError() }
    public static var slovak: Locale.LanguageCode { fatalError() }
    public static var slovenian: Locale.LanguageCode { fatalError() }
    public static var spanish: Locale.LanguageCode { fatalError() }
    public static var swahili: Locale.LanguageCode { fatalError() }
    public static var swedish: Locale.LanguageCode { fatalError() }
    public static var tagalog: Locale.LanguageCode { fatalError() }
    public static var tajik: Locale.LanguageCode { fatalError() }
    public static var tamil: Locale.LanguageCode { fatalError() }
    public static var telugu: Locale.LanguageCode { fatalError() }
    public static var thai: Locale.LanguageCode { fatalError() }
    public static var tibetan: Locale.LanguageCode { fatalError() }
    public static var tongan: Locale.LanguageCode { fatalError() }
    public static var turkish: Locale.LanguageCode { fatalError() }
    public static var turkmen: Locale.LanguageCode { fatalError() }
    public static var ukrainian: Locale.LanguageCode { fatalError() }
    public static var unavailable: Locale.LanguageCode { fatalError() }
    public static var uncoded: Locale.LanguageCode { fatalError() }
    public static var unidentified: Locale.LanguageCode { fatalError() }
    public static var urdu: Locale.LanguageCode { fatalError() }
    public static var uyghur: Locale.LanguageCode { fatalError() }
    public static var uzbek: Locale.LanguageCode { fatalError() }
    public static var vietnamese: Locale.LanguageCode { fatalError() }
    public static var welsh: Locale.LanguageCode { fatalError() }
    public static var yiddish: Locale.LanguageCode { fatalError() }
}

public extension Locale.MeasurementSystem {
    public var debugDescription: String { get { fatalError() } }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public var identifier: String { get { fatalError() } set { fatalError() } }
    public init(_ identifier: String) { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(stringLiteral value: String) { fatalError() }
    public static var measurementSystems: [Locale.MeasurementSystem] { fatalError() }
    public static var metric: Locale.MeasurementSystem { fatalError() }
    public static var uk: Locale.MeasurementSystem { fatalError() }
    public static var us: Locale.MeasurementSystem { fatalError() }
}

public extension Locale.NumberingSystem {
    public static var availableNumberingSystems: [Locale.NumberingSystem] { fatalError() }
    public var debugDescription: String { get { fatalError() } }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public var identifier: String { get { fatalError() } set { fatalError() } }
    public init(_ identifier: String) { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(stringLiteral value: String) { fatalError() }
}

public extension Locale.Region {
    public static var afghanistan: Locale.Region { fatalError() }
    public static var albania: Locale.Region { fatalError() }
    public static var algeria: Locale.Region { fatalError() }
    public static var americanSamoa: Locale.Region { fatalError() }
    public static var andorra: Locale.Region { fatalError() }
    public static var angola: Locale.Region { fatalError() }
    public static var anguilla: Locale.Region { fatalError() }
    public static var antarctica: Locale.Region { fatalError() }
    public static var antiguaBarbuda: Locale.Region { fatalError() }
    public static var argentina: Locale.Region { fatalError() }
    public static var armenia: Locale.Region { fatalError() }
    public static var aruba: Locale.Region { fatalError() }
    public static var ascensionIsland: Locale.Region { fatalError() }
    public static var australia: Locale.Region { fatalError() }
    public static var austria: Locale.Region { fatalError() }
    public static var azerbaijan: Locale.Region { fatalError() }
    public static var bahamas: Locale.Region { fatalError() }
    public static var bahrain: Locale.Region { fatalError() }
    public static var bangladesh: Locale.Region { fatalError() }
    public static var barbados: Locale.Region { fatalError() }
    public static var belarus: Locale.Region { fatalError() }
    public static var belgium: Locale.Region { fatalError() }
    public static var belize: Locale.Region { fatalError() }
    public static var benin: Locale.Region { fatalError() }
    public static var bermuda: Locale.Region { fatalError() }
    public static var bhutan: Locale.Region { fatalError() }
    public static var bolivia: Locale.Region { fatalError() }
    public static var bosniaHerzegovina: Locale.Region { fatalError() }
    public static var botswana: Locale.Region { fatalError() }
    public static var bouvetIsland: Locale.Region { fatalError() }
    public static var brazil: Locale.Region { fatalError() }
    public static var britishVirginIslands: Locale.Region { fatalError() }
    public static var brunei: Locale.Region { fatalError() }
    public static var bulgaria: Locale.Region { fatalError() }
    public static var burkinaFaso: Locale.Region { fatalError() }
    public static var burundi: Locale.Region { fatalError() }
    public static var cambodia: Locale.Region { fatalError() }
    public static var cameroon: Locale.Region { fatalError() }
    public static var canada: Locale.Region { fatalError() }
    public static var canaryIslands: Locale.Region { fatalError() }
    public static var capeVerde: Locale.Region { fatalError() }
    public static var caribbeanNetherlands: Locale.Region { fatalError() }
    public static var caymanIslands: Locale.Region { fatalError() }
    public static var centralAfricanRepublic: Locale.Region { fatalError() }
    public static var ceutaMelilla: Locale.Region { fatalError() }
    public static var chad: Locale.Region { fatalError() }
    public static var chagosArchipelago: Locale.Region { fatalError() }
    public static var chile: Locale.Region { fatalError() }
    public static var chinaMainland: Locale.Region { fatalError() }
    public static var christmasIsland: Locale.Region { fatalError() }
    public static var clippertonIsland: Locale.Region { fatalError() }
    public static var cocosIslands: Locale.Region { fatalError() }
    public static var colombia: Locale.Region { fatalError() }
    public static var comoros: Locale.Region { fatalError() }
    public static var congoBrazzaville: Locale.Region { fatalError() }
    public static var congoKinshasa: Locale.Region { fatalError() }
    public var containingRegion: Locale.Region? { get { fatalError() } }
    public var continent: Locale.Region? { get { fatalError() } }
    public static var cookIslands: Locale.Region { fatalError() }
    public static var costaRica: Locale.Region { fatalError() }
    public static var croatia: Locale.Region { fatalError() }
    public static var cuba: Locale.Region { fatalError() }
    // UNPARSED var: static var curaçao: Locale.Region { get }
    public static var cyprus: Locale.Region { fatalError() }
    public static var czechia: Locale.Region { fatalError() }
    // UNPARSED var: static var côteDIvoire: Locale.Region { get }
    public var debugDescription: String { get { fatalError() } }
    public static var denmark: Locale.Region { fatalError() }
    public static var diegoGarcia: Locale.Region { fatalError() }
    public static var djibouti: Locale.Region { fatalError() }
    public static var dominica: Locale.Region { fatalError() }
    public static var dominicanRepublic: Locale.Region { fatalError() }
    public static var ecuador: Locale.Region { fatalError() }
    public static var egypt: Locale.Region { fatalError() }
    public static var elSalvador: Locale.Region { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public static var equatorialGuinea: Locale.Region { fatalError() }
    public static var eritrea: Locale.Region { fatalError() }
    public static var estonia: Locale.Region { fatalError() }
    public static var eswatini: Locale.Region { fatalError() }
    public static var ethiopia: Locale.Region { fatalError() }
    public static var falklandIslands: Locale.Region { fatalError() }
    public static var faroeIslands: Locale.Region { fatalError() }
    public static var fiji: Locale.Region { fatalError() }
    public static var finland: Locale.Region { fatalError() }
    public static var france: Locale.Region { fatalError() }
    public static var frenchGuiana: Locale.Region { fatalError() }
    public static var frenchPolynesia: Locale.Region { fatalError() }
    public static var frenchSouthernTerritories: Locale.Region { fatalError() }
    public static var gabon: Locale.Region { fatalError() }
    public static var gambia: Locale.Region { fatalError() }
    public static var georgia: Locale.Region { fatalError() }
    public static var germany: Locale.Region { fatalError() }
    public static var ghana: Locale.Region { fatalError() }
    public static var gibraltar: Locale.Region { fatalError() }
    public static var greece: Locale.Region { fatalError() }
    public static var greenland: Locale.Region { fatalError() }
    public static var grenada: Locale.Region { fatalError() }
    public static var guadeloupe: Locale.Region { fatalError() }
    public static var guam: Locale.Region { fatalError() }
    public static var guatemala: Locale.Region { fatalError() }
    public static var guernsey: Locale.Region { fatalError() }
    public static var guinea: Locale.Region { fatalError() }
    public static var guineaBissau: Locale.Region { fatalError() }
    public static var guyana: Locale.Region { fatalError() }
    public static var haiti: Locale.Region { fatalError() }
    public static var heardMcdonaldIslands: Locale.Region { fatalError() }
    public static var honduras: Locale.Region { fatalError() }
    public static var hongKong: Locale.Region { fatalError() }
    public static var hungary: Locale.Region { fatalError() }
    public static var iceland: Locale.Region { fatalError() }
    public var identifier: String { get { fatalError() } set { fatalError() } }
    public static var india: Locale.Region { fatalError() }
    public static var indonesia: Locale.Region { fatalError() }
    public init(_ identifier: String) { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(stringLiteral value: String) { fatalError() }
    public static var iran: Locale.Region { fatalError() }
    public static var iraq: Locale.Region { fatalError() }
    public static var ireland: Locale.Region { fatalError() }
    public var isISORegion: Bool { get { fatalError() } }
    public static var isleOfMan: Locale.Region { fatalError() }
    public static var isoRegions: [Locale.Region] { fatalError() }
    public static var israel: Locale.Region { fatalError() }
    public static var italy: Locale.Region { fatalError() }
    public static var jamaica: Locale.Region { fatalError() }
    public static var japan: Locale.Region { fatalError() }
    public static var jersey: Locale.Region { fatalError() }
    public static var jordan: Locale.Region { fatalError() }
    public static var kazakhstan: Locale.Region { fatalError() }
    public static var kenya: Locale.Region { fatalError() }
    public static var kiribati: Locale.Region { fatalError() }
    public static var kosovo: Locale.Region { fatalError() }
    public static var kuwait: Locale.Region { fatalError() }
    public static var kyrgyzstan: Locale.Region { fatalError() }
    public static var laos: Locale.Region { fatalError() }
    public static var latinAmerica: Locale.Region { fatalError() }
    public static var latvia: Locale.Region { fatalError() }
    public static var lebanon: Locale.Region { fatalError() }
    public static var lesotho: Locale.Region { fatalError() }
    public static var liberia: Locale.Region { fatalError() }
    public static var libya: Locale.Region { fatalError() }
    public static var liechtenstein: Locale.Region { fatalError() }
    public static var lithuania: Locale.Region { fatalError() }
    public static var luxembourg: Locale.Region { fatalError() }
    public static var macao: Locale.Region { fatalError() }
    public static var madagascar: Locale.Region { fatalError() }
    public static var malawi: Locale.Region { fatalError() }
    public static var malaysia: Locale.Region { fatalError() }
    public static var maldives: Locale.Region { fatalError() }
    public static var mali: Locale.Region { fatalError() }
    public static var malta: Locale.Region { fatalError() }
    public static var marshallIslands: Locale.Region { fatalError() }
    public static var martinique: Locale.Region { fatalError() }
    public static var mauritania: Locale.Region { fatalError() }
    public static var mauritius: Locale.Region { fatalError() }
    public static var mayotte: Locale.Region { fatalError() }
    public static var mexico: Locale.Region { fatalError() }
    public static var micronesia: Locale.Region { fatalError() }
    public static var moldova: Locale.Region { fatalError() }
    public static var monaco: Locale.Region { fatalError() }
    public static var mongolia: Locale.Region { fatalError() }
    public static var montenegro: Locale.Region { fatalError() }
    public static var montserrat: Locale.Region { fatalError() }
    public static var morocco: Locale.Region { fatalError() }
    public static var mozambique: Locale.Region { fatalError() }
    public static var myanmar: Locale.Region { fatalError() }
    public static var namibia: Locale.Region { fatalError() }
    public static var nauru: Locale.Region { fatalError() }
    public static var nepal: Locale.Region { fatalError() }
    public static var netherlands: Locale.Region { fatalError() }
    public static var newCaledonia: Locale.Region { fatalError() }
    public static var newZealand: Locale.Region { fatalError() }
    public static var nicaragua: Locale.Region { fatalError() }
    public static var niger: Locale.Region { fatalError() }
    public static var nigeria: Locale.Region { fatalError() }
    public static var niue: Locale.Region { fatalError() }
    public static var norfolkIsland: Locale.Region { fatalError() }
    public static var northMacedonia: Locale.Region { fatalError() }
    public static var northernMarianaIslands: Locale.Region { fatalError() }
    public static var norway: Locale.Region { fatalError() }
    public static var oman: Locale.Region { fatalError() }
    public static var pakistan: Locale.Region { fatalError() }
    public static var palau: Locale.Region { fatalError() }
    public static var palestinianTerritories: Locale.Region { fatalError() }
    public static var panama: Locale.Region { fatalError() }
    public static var papuaNewGuinea: Locale.Region { fatalError() }
    public static var paraguay: Locale.Region { fatalError() }
    public static var peru: Locale.Region { fatalError() }
    public static var philippines: Locale.Region { fatalError() }
    public static var pitcairnIslands: Locale.Region { fatalError() }
    public static var poland: Locale.Region { fatalError() }
    public static var portugal: Locale.Region { fatalError() }
    public static var puertoRico: Locale.Region { fatalError() }
    public static var qatar: Locale.Region { fatalError() }
    public static var romania: Locale.Region { fatalError() }
    public static var russia: Locale.Region { fatalError() }
    public static var rwanda: Locale.Region { fatalError() }
    // UNPARSED var: static var réunion: Locale.Region { get }
    // UNPARSED var: static var saintBarthélemy: Locale.Region { get }
    public static var saintHelena: Locale.Region { fatalError() }
    public static var saintKittsNevis: Locale.Region { fatalError() }
    public static var saintLucia: Locale.Region { fatalError() }
    public static var saintMartin: Locale.Region { fatalError() }
    public static var saintPierreMiquelon: Locale.Region { fatalError() }
    public static var saintVincentGrenadines: Locale.Region { fatalError() }
    public static var samoa: Locale.Region { fatalError() }
    public static var sanMarino: Locale.Region { fatalError() }
    public static var saudiArabia: Locale.Region { fatalError() }
    public static var senegal: Locale.Region { fatalError() }
    public static var serbia: Locale.Region { fatalError() }
    public static var seychelles: Locale.Region { fatalError() }
    public static var sierraLeone: Locale.Region { fatalError() }
    public static var singapore: Locale.Region { fatalError() }
    public static var sintMaarten: Locale.Region { fatalError() }
    public static var slovakia: Locale.Region { fatalError() }
    public static var slovenia: Locale.Region { fatalError() }
    public static var solomonIslands: Locale.Region { fatalError() }
    public static var somalia: Locale.Region { fatalError() }
    public static var southAfrica: Locale.Region { fatalError() }
    public static var southGeorgiaSouthSandwichIslands: Locale.Region { fatalError() }
    public static var southKorea: Locale.Region { fatalError() }
    public static var southSudan: Locale.Region { fatalError() }
    public static var spain: Locale.Region { fatalError() }
    public static var sriLanka: Locale.Region { fatalError() }
    public var subRegions: [Locale.Region] { get { fatalError() } }
    public static var suriname: Locale.Region { fatalError() }
    public static var svalbardJanMayen: Locale.Region { fatalError() }
    public static var sweden: Locale.Region { fatalError() }
    public static var switzerland: Locale.Region { fatalError() }
    // UNPARSED var: static var sãoToméPríncipe: Locale.Region { get }
    public static var taiwan: Locale.Region { fatalError() }
    public static var tajikistan: Locale.Region { fatalError() }
    public static var tanzania: Locale.Region { fatalError() }
    public static var thailand: Locale.Region { fatalError() }
    public static var timorLeste: Locale.Region { fatalError() }
    public static var togo: Locale.Region { fatalError() }
    public static var tokelau: Locale.Region { fatalError() }
    public static var tonga: Locale.Region { fatalError() }
    public static var trinidadTobago: Locale.Region { fatalError() }
    public static var tristanDaCunha: Locale.Region { fatalError() }
    public static var tunisia: Locale.Region { fatalError() }
    public static var turkey: Locale.Region { fatalError() }
    public static var turkmenistan: Locale.Region { fatalError() }
    public static var turksCaicosIslands: Locale.Region { fatalError() }
    public static var tuvalu: Locale.Region { fatalError() }
    public static var uganda: Locale.Region { fatalError() }
    public static var ukraine: Locale.Region { fatalError() }
    public static var unitedArabEmirates: Locale.Region { fatalError() }
    public static var unitedKingdom: Locale.Region { fatalError() }
    public static var unitedStates: Locale.Region { fatalError() }
    public static var unitedStatesOutlyingIslands: Locale.Region { fatalError() }
    public static var unitedStatesVirginIslands: Locale.Region { fatalError() }
    public static var unknown: Locale.Region { fatalError() }
    public static var uruguay: Locale.Region { fatalError() }
    public static var uzbekistan: Locale.Region { fatalError() }
    public static var vanuatu: Locale.Region { fatalError() }
    public static var vaticanCity: Locale.Region { fatalError() }
    public static var venezuela: Locale.Region { fatalError() }
    public static var vietnam: Locale.Region { fatalError() }
    public static var wallisFutuna: Locale.Region { fatalError() }
    public static var westernSahara: Locale.Region { fatalError() }
    public static var world: Locale.Region { fatalError() }
    public static var yemen: Locale.Region { fatalError() }
    public static var zambia: Locale.Region { fatalError() }
    public static var zimbabwe: Locale.Region { fatalError() }
    // UNPARSED var: static var ålandIslands: Locale.Region { get }
}

public extension Locale.Script {
    public static var adlam: Locale.Script { fatalError() }
    public static var arabic: Locale.Script { fatalError() }
    public static var arabicNastaliq: Locale.Script { fatalError() }
    public static var armenian: Locale.Script { fatalError() }
    public static var bangla: Locale.Script { fatalError() }
    public static var cherokee: Locale.Script { fatalError() }
    public static var cyrillic: Locale.Script { fatalError() }
    public var debugDescription: String { get { fatalError() } }
    public static var devanagari: Locale.Script { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public static var ethiopic: Locale.Script { fatalError() }
    public static var georgian: Locale.Script { fatalError() }
    public static var greek: Locale.Script { fatalError() }
    public static var gujarati: Locale.Script { fatalError() }
    public static var gurmukhi: Locale.Script { fatalError() }
    public static var hanSimplified: Locale.Script { fatalError() }
    public static var hanTraditional: Locale.Script { fatalError() }
    public static var hanifiRohingya: Locale.Script { fatalError() }
    public static var hebrew: Locale.Script { fatalError() }
    public static var hiragana: Locale.Script { fatalError() }
    public var identifier: String { get { fatalError() } set { fatalError() } }
    public init(_ identifier: String) { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(stringLiteral value: String) { fatalError() }
    public var isISOScript: Bool { get { fatalError() } }
    public static var japanese: Locale.Script { fatalError() }
    public static var kannada: Locale.Script { fatalError() }
    public static var katakana: Locale.Script { fatalError() }
    public static var khmer: Locale.Script { fatalError() }
    public static var korean: Locale.Script { fatalError() }
    public static var lao: Locale.Script { fatalError() }
    public static var latin: Locale.Script { fatalError() }
    public static var malayalam: Locale.Script { fatalError() }
    public static var meiteiMayek: Locale.Script { fatalError() }
    public static var myanmar: Locale.Script { fatalError() }
    public static var odia: Locale.Script { fatalError() }
    public static var olChiki: Locale.Script { fatalError() }
    public static var sinhala: Locale.Script { fatalError() }
    public static var syriac: Locale.Script { fatalError() }
    public static var tamil: Locale.Script { fatalError() }
    public static var telugu: Locale.Script { fatalError() }
    public static var thaana: Locale.Script { fatalError() }
    public static var thai: Locale.Script { fatalError() }
    public static var tibetan: Locale.Script { fatalError() }
    public static var unknown: Locale.Script { fatalError() }
}

public extension Locale.Subdivision {
    public var debugDescription: String { get { fatalError() } }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public var identifier: String { get { fatalError() } set { fatalError() } }
    public init(_ identifier: String) { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(stringLiteral value: String) { fatalError() }
    public static func subdivision(for region: Locale.Region) -> Locale.Subdivision { fatalError() }
}

public extension Locale.Variant {
    public var debugDescription: String { get { fatalError() } }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public var identifier: String { get { fatalError() } set { fatalError() } }
    public init(_ identifier: String) { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(stringLiteral value: String) { fatalError() }
    public static var posix: Locale.Variant { fatalError() }
}

public extension Locale.Weekday {
    public var rawValue: String { get { fatalError() } }
}

public extension LocalizedStringResource {
    public var bundle: LocalizedStringResource.BundleDescription { get { fatalError() } }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(stringLiteral value: String) { fatalError() }
    public var key: String { fatalError() }
    public var locale: Locale { fatalError() }
    public var localizedStringResource: LocalizedStringResource { get { fatalError() } }
    public var table: String? { fatalError() }
}

public extension MachError {
    public static var aborted: MachError.Code { fatalError() }
    public static var alreadyInSet: MachError.Code { fatalError() }
    public static var alreadyWaiting: MachError.Code { fatalError() }
    public var code: Self.Code { get { fatalError() } }
    public static var codesignError: MachError.Code { fatalError() }
    public static var defaultSet: MachError.Code { fatalError() }
    public var errorCode: Int { get { fatalError() } }
    public static var errorDomain: String { fatalError() }
    public var errorUserInfo: [String : Any] { get { fatalError() } }
    public static var exceptionProtected: MachError.Code { fatalError() }
    public static var failure: MachError.Code { fatalError() }
    public init(_ code: Self.Code, userInfo: [String : Any]) { fatalError() }
    public static var invalidAddress: MachError.Code { fatalError() }
    public static var invalidArgument: MachError.Code { fatalError() }
    public static var invalidCapability: MachError.Code { fatalError() }
    public static var invalidHost: MachError.Code { fatalError() }
    public static var invalidLedger: MachError.Code { fatalError() }
    public static var invalidMemoryControl: MachError.Code { fatalError() }
    public static var invalidName: MachError.Code { fatalError() }
    public static var invalidObject: MachError.Code { fatalError() }
    public static var invalidPolicy: MachError.Code { fatalError() }
    public static var invalidProcessorSet: MachError.Code { fatalError() }
    public static var invalidRight: MachError.Code { fatalError() }
    public static var invalidSecurity: MachError.Code { fatalError() }
    public static var invalidTask: MachError.Code { fatalError() }
    public static var invalidValue: MachError.Code { fatalError() }
    public var localizedDescription: String { get { fatalError() } }
    public static var lockOwned: MachError.Code { fatalError() }
    public static var lockOwnedSelf: MachError.Code { fatalError() }
    public static var lockSetDestroyed: MachError.Code { fatalError() }
    public static var lockUnstable: MachError.Code { fatalError() }
    public static var memoryDataMoved: MachError.Code { fatalError() }
    public static var memoryError: MachError.Code { fatalError() }
    public static var memoryFailure: MachError.Code { fatalError() }
    public static var memoryPresent: MachError.Code { fatalError() }
    public static var memoryRestartCopy: MachError.Code { fatalError() }
    public static var nameExists: MachError.Code { fatalError() }
    public static var noAccess: MachError.Code { fatalError() }
    public static var noSpace: MachError.Code { fatalError() }
    public static var nodeDown: MachError.Code { fatalError() }
    public static var notDepressed: MachError.Code { fatalError() }
    public static var notInSet: MachError.Code { fatalError() }
    public static var notReceiver: MachError.Code { fatalError() }
    public static var notSupported: MachError.Code { fatalError() }
    public static var notWaiting: MachError.Code { fatalError() }
    public static var operationTimedOut: MachError.Code { fatalError() }
    public static var policyLimit: MachError.Code { fatalError() }
    public static var policyStatic: MachError.Code { fatalError() }
    public static var protectionFailure: MachError.Code { fatalError() }
    public static var resourceShortage: MachError.Code { fatalError() }
    public static var rightExists: MachError.Code { fatalError() }
    public static var rpcContinueOrphan: MachError.Code { fatalError() }
    public static var rpcServerTerminated: MachError.Code { fatalError() }
    public static var rpcTerminateOrphan: MachError.Code { fatalError() }
    public static var semaphoreDestroyed: MachError.Code { fatalError() }
    public static var success: MachError.Code { fatalError() }
    public static var terminated: MachError.Code { fatalError() }
    public var userInfo: [String : Any] { get { fatalError() } }
    public static var userReferencesOverflow: MachError.Code { fatalError() }
}

public extension MassFormatter {
    public func getObjectValue(_ obj: AutoreleasingUnsafeMutablePointer<AnyObject?>?, for string: String, errorDescription error: AutoreleasingUnsafeMutablePointer<NSString?>?) -> Bool { fatalError() }
    public var isForPersonMassUse: Bool { get { fatalError() } set { fatalError() } }
    public var numberFormatter: NumberFormatter! { get { fatalError() } set { fatalError() } }
    public func string(fromKilograms numberInKilograms: Double) -> String { fatalError() }
    public func string(fromValue value: Double, unit: MassFormatter.Unit) -> String { fatalError() }
    public func unitString(fromKilograms numberInKilograms: Double, usedUnit unitp: UnsafeMutablePointer<MassFormatter.Unit>?) -> String { fatalError() }
    public func unitString(fromValue value: Double, unit: MassFormatter.Unit) -> String { fatalError() }
    public var unitStyle: Formatter.UnitStyle { get { fatalError() } set { fatalError() } }
}

public extension Measurement {
    public func formatted() -> String { fatalError() }
}

public extension Measurement.AttributedStyle {
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
}

public extension Measurement.AttributedStyle.ByteCount {
    public var allowedUnits: Measurement.AttributedStyle.ByteCount.Units { get { fatalError() } set { fatalError() } }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func format(_ value: Measurement<UnitInformationStorage>) -> AttributedString { fatalError() }
    public var includesActualByteCount: Bool { get { fatalError() } set { fatalError() } }
    public init(from decoder: any Decoder) throws { fatalError() }
    public var locale: Locale { get { fatalError() } set { fatalError() } }
    public var spellsOutZero: Bool { get { fatalError() } set { fatalError() } }
    public var style: Measurement.AttributedStyle.ByteCount.Style { get { fatalError() } set { fatalError() } }
}

public extension Measurement.FormatStyle {
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public var hidesScaleName: Bool { get { fatalError() } set { fatalError() } }
    public init(from decoder: any Decoder) throws { fatalError() }
    public var locale: Locale { fatalError() }
    public var numberFormatStyle: FloatingPointFormatStyle? { fatalError() }
}

public extension Measurement.FormatStyle.ByteCount {
    public var allowedUnits: Measurement.FormatStyle.ByteCount.Units { fatalError() }
    public var attributed: Measurement.AttributedStyle.ByteCount { get { fatalError() } }
    public static func byteCount(style: Measurement.FormatStyle.ByteCount.Style, allowedUnits: Measurement.FormatStyle.ByteCount.Units, spellsOutZero: Bool, includesActualByteCount: Bool) -> Self { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func format(_ value: Measurement<UnitInformationStorage>) -> String { fatalError() }
    public var includesActualByteCount: Bool { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public var locale: Locale { fatalError() }
    public var spellsOutZero: Bool { fatalError() }
    public var style: Measurement.FormatStyle.ByteCount.Style { fatalError() }
}

public extension Measurement.FormatStyle.UnitWidth {
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
}

public extension MeasurementFormatUnitUsage {
    public static var asProvided: MeasurementFormatUnitUsage<UnitType> { fatalError() }
    public static var barometric: MeasurementFormatUnitUsage<UnitPressure> { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public static var focalLength: MeasurementFormatUnitUsage<UnitLength> { fatalError() }
    public static var food: MeasurementFormatUnitUsage<UnitEnergy> { fatalError() }
    public static var general: MeasurementFormatUnitUsage<UnitType> { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public static var liquid: MeasurementFormatUnitUsage<UnitVolume> { fatalError() }
    public static var person: MeasurementFormatUnitUsage<UnitLength> { fatalError() }
    public static var personHeight: MeasurementFormatUnitUsage<UnitLength> { fatalError() }
    public static var personWeight: MeasurementFormatUnitUsage<UnitMass> { fatalError() }
    public static var rainfall: MeasurementFormatUnitUsage<UnitLength> { fatalError() }
    public static var road: MeasurementFormatUnitUsage<UnitLength> { fatalError() }
    public static var snowfall: MeasurementFormatUnitUsage<UnitLength> { fatalError() }
    public static var visibility: MeasurementFormatUnitUsage<UnitLength> { fatalError() }
    public static var weather: MeasurementFormatUnitUsage<UnitTemperature> { fatalError() }
    public static var wind: MeasurementFormatUnitUsage<UnitSpeed> { fatalError() }
    public static var workout: MeasurementFormatUnitUsage<UnitEnergy> { fatalError() }
}

public extension MeasurementFormatter {
    public var locale: Locale! { get { fatalError() } set { fatalError() } }
    public var numberFormatter: NumberFormatter! { get { fatalError() } set { fatalError() } }
    public func string(from unit: Unit) -> String { fatalError() }
    public var unitOptions: MeasurementFormatter.UnitOptions { get { fatalError() } set { fatalError() } }
    public var unitStyle: Formatter.UnitStyle { get { fatalError() } set { fatalError() } }
}

public extension MeasurementFormatter.UnitOptions {
    public static var naturalScale: MeasurementFormatter.UnitOptions { fatalError() }
    public static var providedUnit: MeasurementFormatter.UnitOptions { fatalError() }
    public static var temperatureWithoutUnit: MeasurementFormatter.UnitOptions { fatalError() }
}

public extension Morphology {
    public func customPronoun(forLanguage language: String) -> Morphology.CustomPronoun? { fatalError() }
    public var definiteness: Morphology.Definiteness? { fatalError() }
    public var determination: Morphology.Determination? { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public var grammaticalCase: Morphology.GrammaticalCase? { fatalError() }
    public var grammaticalGender: Morphology.GrammaticalGender? { fatalError() }
    public var grammaticalPerson: Morphology.GrammaticalPerson? { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public var isUnspecified: Bool { get { fatalError() } }
    public var number: Morphology.GrammaticalNumber? { fatalError() }
    public var partOfSpeech: Morphology.PartOfSpeech? { fatalError() }
    public var pronounType: Morphology.PronounType? { fatalError() }
    public mutating func setCustomPronoun(_ pronoun: Morphology.CustomPronoun?, forLanguage language: String) throws { fatalError() }
    public static var user: Morphology { fatalError() }
}

public extension Morphology.CustomPronoun {
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public static func isSupported(forLanguage language: String) -> Bool { fatalError() }
    public var objectForm: String? { get { fatalError() } set { fatalError() } }
    public var possessiveAdjectiveForm: String? { get { fatalError() } set { fatalError() } }
    public var possessiveForm: String? { get { fatalError() } set { fatalError() } }
    public var reflexiveForm: String? { get { fatalError() } set { fatalError() } }
    public static func requiredKeys(forLanguage language: String) -> [PartialKeyPath<Morphology.CustomPronoun>] { fatalError() }
    public var subjectForm: String? { get { fatalError() } set { fatalError() } }
}

public extension Morphology.Definiteness {
    public var rawValue: Int { get { fatalError() } }
}

public extension Morphology.Determination {
    public var rawValue: Int { get { fatalError() } }
}

public extension Morphology.GrammaticalCase {
    public var rawValue: Int { get { fatalError() } }
}

public extension Morphology.GrammaticalGender {
    public var rawValue: Int { get { fatalError() } }
}

public extension Morphology.GrammaticalNumber {
    public var rawValue: Int { get { fatalError() } }
}

public extension Morphology.GrammaticalPerson {
    public var rawValue: Int { get { fatalError() } }
}

public extension Morphology.PartOfSpeech {
    public var rawValue: Int { get { fatalError() } }
}

public extension Morphology.Pronoun {
    public var dependentMorphology: Morphology? { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(pronoun: String, morphology: Morphology, dependentMorphology: Morphology?) { fatalError() }
    public var morphology: Morphology { fatalError() }
    public var pronoun: String { fatalError() }
}

public extension Morphology.PronounType {
    public var rawValue: Int { get { fatalError() } }
}

public extension NSAffineTransform {
    public func append(_ transform: AffineTransform) { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(transform: AffineTransform) { fatalError() }
    public func invert() { fatalError() }
    public func prepend(_ transform: AffineTransform) { fatalError() }
    public func rotate(byDegrees angle: Double) { fatalError() }
    public func rotate(byRadians angle: Double) { fatalError() }
    public func scale(by scale: Double) { fatalError() }
    public func scaleX(by scaleX: Double, yBy scaleY: Double) { fatalError() }
    public func transform(_ aSize: NSSize) -> NSSize { fatalError() }
    public var transformStruct: NSAffineTransformStruct { get { fatalError() } set { fatalError() } }
    public func translateX(by deltaX: Double, yBy deltaY: Double) { fatalError() }
}

public extension NSAffineTransformStruct {
    public init(m11: Double, m12: Double, m21: Double, m22: Double, tX: Double, tY: Double) { fatalError() }
    public var m11: Double { fatalError() }
    public var m12: Double { fatalError() }
    public var m21: Double { fatalError() }
    public var m22: Double { fatalError() }
    public var tX: Double { fatalError() }
    public var tY: Double { fatalError() }
}

public extension NSAppleEventDescriptor {
    public func attributeDescriptor(forKeyword keyword: AEKeyword) -> NSAppleEventDescriptor? { fatalError() }
    public class func currentProcess() -> NSAppleEventDescriptor { fatalError() }
    public var data: Data { get { fatalError() } }
    public var dateValue: Date? { get { fatalError() } }
    public var doubleValue: Double { get { fatalError() } }
    public var enumCodeValue: OSType { get { fatalError() } }
    public var eventClass: AEEventClass { get { fatalError() } }
    public var eventID: AEEventID { get { fatalError() } }
    public var fileURLValue: URL? { get { fatalError() } }
    public func forKeyword(_ keyword: AEKeyword) -> NSAppleEventDescriptor? { fatalError() }
    public convenience init(applicationURL: URL) { fatalError() }
    public convenience init(boolean: Bool) { fatalError() }
    public convenience init(bundleIdentifier: String) { fatalError() }
    public convenience init(date: Date) { fatalError() }
    public convenience init(double doubleValue: Double) { fatalError() }
    public convenience init(enumCode enumerator: OSType) { fatalError() }
    public convenience init(fileURL: URL) { fatalError() }
    public convenience init(int32 signedInt: Int32) { fatalError() }
    public convenience init(listDescriptor: ()) { fatalError() }
    public convenience init(processIdentifier: pid_t) { fatalError() }
    public convenience init(recordDescriptor: ()) { fatalError() }
    public convenience init(string: String) { fatalError() }
    public convenience init(typeCode: OSType) { fatalError() }
    public func insert(_ descriptor: NSAppleEventDescriptor, at index: Int) { fatalError() }
    public var int32Value: Int32 { get { fatalError() } }
    public var isRecordDescriptor: Bool { get { fatalError() } }
    public func keywordForDescriptor(at index: Int) -> AEKeyword { fatalError() }
    public func paramDescriptor(forKeyword keyword: AEKeyword) -> NSAppleEventDescriptor? { fatalError() }
    public class func record() -> NSAppleEventDescriptor { fatalError() }
    public func remove(at index: Int) { fatalError() }
    public func remove(withKeyword keyword: AEKeyword) { fatalError() }
    public func removeParamDescriptor(withKeyword keyword: AEKeyword) { fatalError() }
    public func sendEvent(options sendOptions: NSAppleEventDescriptor.SendOptions, timeout timeoutInSeconds: TimeInterval) throws -> NSAppleEventDescriptor { fatalError() }
    public func setAttribute(_ descriptor: NSAppleEventDescriptor, forKeyword keyword: AEKeyword) { fatalError() }
    public func setDescriptor(_ descriptor: NSAppleEventDescriptor, forKeyword keyword: AEKeyword) { fatalError() }
    public func setParam(_ descriptor: NSAppleEventDescriptor, forKeyword keyword: AEKeyword) { fatalError() }
    public var typeCodeValue: OSType { get { fatalError() } }
}

public extension NSAppleEventDescriptor.SendOptions {
    public static var alwaysInteract: NSAppleEventDescriptor.SendOptions { fatalError() }
    public static var canInteract: NSAppleEventDescriptor.SendOptions { fatalError() }
    public static var canSwitchLayer: NSAppleEventDescriptor.SendOptions { fatalError() }
    public static var defaultOptions: NSAppleEventDescriptor.SendOptions { fatalError() }
    public static var dontAnnotate: NSAppleEventDescriptor.SendOptions { fatalError() }
    public static var dontExecute: NSAppleEventDescriptor.SendOptions { fatalError() }
    public static var dontRecord: NSAppleEventDescriptor.SendOptions { fatalError() }
    public static var neverInteract: NSAppleEventDescriptor.SendOptions { fatalError() }
    public static var noReply: NSAppleEventDescriptor.SendOptions { fatalError() }
    public static var queueReply: NSAppleEventDescriptor.SendOptions { fatalError() }
    public static var waitForReply: NSAppleEventDescriptor.SendOptions { fatalError() }
}

public extension NSAppleEventManager {
    public func appleEvent(forSuspensionID suspensionID: NSAppleEventManager.SuspensionID) -> NSAppleEventDescriptor { fatalError() }
    public func replyAppleEvent(forSuspensionID suspensionID: NSAppleEventManager.SuspensionID) -> NSAppleEventDescriptor { fatalError() }
    public func resume(withSuspensionID suspensionID: NSAppleEventManager.SuspensionID) { fatalError() }
    public func setCurrentAppleEventAndReplyEventWithSuspensionID(_ suspensionID: NSAppleEventManager.SuspensionID) { fatalError() }
    public class func shared() -> NSAppleEventManager { fatalError() }
    public func suspendCurrentAppleEvent() -> NSAppleEventManager.SuspensionID? { fatalError() }
}

public extension NSAppleScript {
    public func compileAndReturnError(_ errorInfo: AutoreleasingUnsafeMutablePointer<NSDictionary?>?) -> Bool { fatalError() }
    public class var errorAppName: String { fatalError() }
    public class var errorBriefMessage: String { fatalError() }
    public class var errorMessage: String { fatalError() }
    public class var errorNumber: String { fatalError() }
    public class var errorRange: String { fatalError() }
    public func executeAppleEvent(_ event: NSAppleEventDescriptor, error errorInfo: AutoreleasingUnsafeMutablePointer<NSDictionary?>?) -> NSAppleEventDescriptor { fatalError() }
    public convenience init?(contentsOf url: URL, error errorInfo: AutoreleasingUnsafeMutablePointer<NSDictionary?>?) { fatalError() }
    public convenience init?(contentsOfURL url: URL, error errorInfo: AutoreleasingUnsafeMutablePointer<NSDictionary?>?) { fatalError() }
    public var isCompiled: Bool { get { fatalError() } }
}

public extension NSArchiver {
    public class func archiveRootObject(_ rootObject: Any, toFile path: String) -> Bool { fatalError() }
    public class func archivedData(withRootObject rootObject: Any) -> Data { fatalError() }
    public var archiverData: NSMutableData { get { fatalError() } }
    public func classNameEncoded(forTrueClassName trueName: String) -> String? { fatalError() }
    public func encodeClassName(_ trueName: String, intoClassName inArchiveName: String) { fatalError() }
    public func encodeConditionalObject(_ object: Any?) { fatalError() }
    public func encodeRootObject(_ rootObject: Any) { fatalError() }
    public convenience init(forWritingWith mdata: NSMutableData) { fatalError() }
    public convenience init(forWritingWithMutableData mdata: NSMutableData) { fatalError() }
    public func replace(_ object: Any, with newObject: Any) { fatalError() }
}

public extension NSArray {
    public func adding(_ anObject: Any) -> [Any] { fatalError() }
    public func addingObjects(from otherArray: [Any]) -> [Any] { fatalError() }
    public func componentsJoined(by separator: String) -> String { fatalError() }
    public func enumerateObjects(_ block: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func enumerateObjects(at s: IndexSet, options opts: NSEnumerationOptions, using block: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func enumerateObjects(options opts: NSEnumerationOptions, using block: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func filtered(using predicate: NSPredicate) -> [Any] { fatalError() }
    public var firstObject: Any? { get { fatalError() } }
    public func firstObjectCommon(with otherArray: [Any]) -> Any? { fatalError() }
    public func indexOfObject(at s: IndexSet, options opts: NSEnumerationOptions, passingTest predicate: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Int { fatalError() }
    public func indexOfObject(options opts: NSEnumerationOptions, passingTest predicate: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Int { fatalError() }
    public func indexOfObject(passingTest predicate: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Int { fatalError() }
    public func indexOfObjectIdentical(to anObject: Any) -> Int { fatalError() }
    public func indexOfObjectIdentical(to anObject: Any, in range: NSRange) -> Int { fatalError() }
    public func indexesOfObjects(at s: IndexSet, options opts: NSEnumerationOptions, passingTest predicate: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> IndexSet { fatalError() }
    public func indexesOfObjects(options opts: NSEnumerationOptions, passingTest predicate: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> IndexSet { fatalError() }
    public func indexesOfObjects(passingTest predicate: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> IndexSet { fatalError() }
    public func isEqual(to otherArray: [Any]) -> Bool { fatalError() }
    public var lastObject: Any? { get { fatalError() } }
    public func objects(at indexes: IndexSet) -> [Any] { fatalError() }
    public func pathsMatchingExtensions(_ filterTypes: [String]) -> [String] { fatalError() }
    public func setValue(_ value: Any?, forKey key: String) { fatalError() }
    public func sortedArray(_ comparator: (Any, Any, UnsafeMutableRawPointer?) -> Int, context: UnsafeMutableRawPointer?) -> [Any] { fatalError() }
    public func sortedArray(_ comparator: (Any, Any, UnsafeMutableRawPointer?) -> Int, context: UnsafeMutableRawPointer?, hint: Data?) -> [Any] { fatalError() }
    public func sortedArray(comparator cmptr: (Any, Any) -> ComparisonResult) -> [Any] { fatalError() }
    public func sortedArray(options opts: NSSortOptions, usingComparator cmptr: (Any, Any) -> ComparisonResult) -> [Any] { fatalError() }
    public var sortedArrayHint: Data { get { fatalError() } }
    public func subarray(with range: NSRange) -> [Any] { fatalError() }
    public func value(forKey key: String) -> Any { fatalError() }
    public func write(to url: URL) throws { fatalError() }
    public func write(to url: URL, atomically: Bool) -> Bool { fatalError() }
    public func write(toFile path: String, atomically useAuxiliaryFile: Bool) -> Bool { fatalError() }
}

public extension NSAssertionHandler {
    public class var current: NSAssertionHandler { fatalError() }
}

public extension NSAttributedString {
    public func attributedSubstring(from range: NSRange) -> NSAttributedString { fatalError() }
    public func enumerateAttribute(_ attrName: NSAttributedString.Key, in enumerationRange: NSRange, options opts: NSAttributedString.EnumerationOptions, using block: (Any?, NSRange, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func enumerateAttributes(in enumerationRange: NSRange, options opts: NSAttributedString.EnumerationOptions, using block: ([NSAttributedString.Key : Any], NSRange, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func inflecting() -> NSAttributedString { fatalError() }
    public func isEqual(to other: NSAttributedString) -> Bool { fatalError() }
}

public extension NSAttributedString.EnumerationOptions {
    public static var longestEffectiveRangeNotRequired: NSAttributedString.EnumerationOptions { fatalError() }
    public static var reverse: NSAttributedString.EnumerationOptions { fatalError() }
}

public extension NSAttributedString.Key {
    public static var agreeWithArgument: NSAttributedString.Key { fatalError() }
    public static var agreeWithConcept: NSAttributedString.Key { fatalError() }
    public static var alternateDescription: NSAttributedString.Key { fatalError() }
    public static var imageURL: NSAttributedString.Key { fatalError() }
    public static var inflectionAlternative: NSAttributedString.Key { fatalError() }
    public static var inflectionRule: NSAttributedString.Key { fatalError() }
    public static var inlinePresentationIntent: NSAttributedString.Key { fatalError() }
    public static var languageIdentifier: NSAttributedString.Key { fatalError() }
    public static var localizedNumberFormat: NSAttributedString.Key { fatalError() }
    public static var markdownSourcePosition: NSAttributedString.Key { fatalError() }
    public static var morphology: NSAttributedString.Key { fatalError() }
    public static var presentationIntentAttributeName: NSAttributedString.Key { fatalError() }
    public static var referentConcept: NSAttributedString.Key { fatalError() }
    public static var replacementIndex: NSAttributedString.Key { fatalError() }
}

public extension NSAttributedStringFormattingContextKey {
    public static var inflectionConceptsKey: NSAttributedStringFormattingContextKey { fatalError() }
}

public extension NSBackgroundActivityScheduler {
    public var identifier: String { get { fatalError() } }
    public convenience init(identifier: String) { fatalError() }
    public var interval: TimeInterval { get { fatalError() } set { fatalError() } }
    public func invalidate() { fatalError() }
    public var qualityOfService: QualityOfService { get { fatalError() } set { fatalError() } }
    public var repeats: Bool { get { fatalError() } set { fatalError() } }
    public func schedule(_ block: @escaping @Sendable (@escaping NSBackgroundActivityScheduler.CompletionHandler) -> Void) { fatalError() }
    public var shouldDefer: Bool { get { fatalError() } }
    public var tolerance: TimeInterval { get { fatalError() } set { fatalError() } }
}

public extension NSBinarySearchingOptions {
    public static var firstEqual: NSBinarySearchingOptions { fatalError() }
    public static var insertionIndex: NSBinarySearchingOptions { fatalError() }
    public static var lastEqual: NSBinarySearchingOptions { fatalError() }
}

public extension NSCache {
    public var countLimit: Int { get { fatalError() } set { fatalError() } }
    // UNPARSED var: unowned(unsafe) var delegate: (NSCacheDelegate)? { get set }
    public var evictsObjectsWithDiscardedContent: Bool { get { fatalError() } set { fatalError() } }
    public var name: String { get { fatalError() } set { fatalError() } }
    public func object(forKey key: KeyType) -> ObjectType? { fatalError() }
    public func removeAllObjects() { fatalError() }
    public func removeObject(forKey key: KeyType) { fatalError() }
    public func setObject(_ obj: ObjectType, forKey key: KeyType) { fatalError() }
    public func setObject(_ obj: ObjectType, forKey key: KeyType, cost g: Int) { fatalError() }
    public var totalCostLimit: Int { get { fatalError() } set { fatalError() } }
}

public extension NSCalendar {
    public var amSymbol: String { get { fatalError() } }
    public class var autoupdatingCurrent: Calendar { fatalError() }
    public var calendarIdentifier: NSCalendar.Identifier { get { fatalError() } }
    public func compare(_ date1: Date, to date2: Date, toUnitGranularity unit: NSCalendar.Unit) -> ComparisonResult { fatalError() }
    public func component(_ unit: NSCalendar.Unit, from date: Date) -> Int { fatalError() }
    public func components(_ unitFlags: NSCalendar.Unit, from startingDateComp: DateComponents, to resultDateComp: DateComponents, options: NSCalendar.Options) -> DateComponents { fatalError() }
    public func components(in timezone: TimeZone, from date: Date) -> DateComponents { fatalError() }
    public func date(_ date: Date, matchesComponents components: DateComponents) -> Bool { fatalError() }
    public func date(byAdding comps: DateComponents, to date: Date, options opts: NSCalendar.Options) -> Date? { fatalError() }
    public func date(byAdding unit: NSCalendar.Unit, value: Int, to date: Date, options: NSCalendar.Options) -> Date? { fatalError() }
    public func date(bySettingHour h: Int, minute m: Int, second s: Int, of date: Date, options opts: NSCalendar.Options) -> Date? { fatalError() }
    public func date(bySettingUnit unit: NSCalendar.Unit, value v: Int, of date: Date, options opts: NSCalendar.Options) -> Date? { fatalError() }
    public func date(era eraValue: Int, year yearValue: Int, month monthValue: Int, day dayValue: Int, hour hourValue: Int, minute minuteValue: Int, second secondValue: Int, nanosecond nanosecondValue: Int) -> Date? { fatalError() }
    public func date(era eraValue: Int, yearForWeekOfYear yearValue: Int, weekOfYear weekValue: Int, weekday weekdayValue: Int, hour hourValue: Int, minute minuteValue: Int, second secondValue: Int, nanosecond nanosecondValue: Int) -> Date? { fatalError() }
    public func enumerateDates(startingAfter start: Date, matching comps: DateComponents, options opts: NSCalendar.Options, using block: (Date?, Bool, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public var eraSymbols: [String] { get { fatalError() } }
    public func getEra(_ eraValuePointer: UnsafeMutablePointer<Int>?, year yearValuePointer: UnsafeMutablePointer<Int>?, month monthValuePointer: UnsafeMutablePointer<Int>?, day dayValuePointer: UnsafeMutablePointer<Int>?, from date: Date) { fatalError() }
    public func getEra(_ eraValuePointer: UnsafeMutablePointer<Int>?, yearForWeekOfYear yearValuePointer: UnsafeMutablePointer<Int>?, weekOfYear weekValuePointer: UnsafeMutablePointer<Int>?, weekday weekdayValuePointer: UnsafeMutablePointer<Int>?, from date: Date) { fatalError() }
    public func getHour(_ hourValuePointer: UnsafeMutablePointer<Int>?, minute minuteValuePointer: UnsafeMutablePointer<Int>?, second secondValuePointer: UnsafeMutablePointer<Int>?, nanosecond nanosecondValuePointer: UnsafeMutablePointer<Int>?, from date: Date) { fatalError() }
    public convenience init?(calendarIdentifier ident: NSCalendar.Identifier) { fatalError() }
    public func isDate(_ date1: Date, equalTo date2: Date, toUnitGranularity unit: NSCalendar.Unit) -> Bool { fatalError() }
    public func isDateInToday(_ date: Date) -> Bool { fatalError() }
    public func isDateInTomorrow(_ date: Date) -> Bool { fatalError() }
    public func isDateInWeekend(_ date: Date) -> Bool { fatalError() }
    public func isDateInYesterday(_ date: Date) -> Bool { fatalError() }
    public var locale: Locale? { get { fatalError() } set { fatalError() } }
    public var longEraSymbols: [String] { get { fatalError() } }
    public func maximumRange(of unit: NSCalendar.Unit) -> NSRange { fatalError() }
    public var minimumDaysInFirstWeek: Int { get { fatalError() } set { fatalError() } }
    public func minimumRange(of unit: NSCalendar.Unit) -> NSRange { fatalError() }
    public var monthSymbols: [String] { get { fatalError() } }
    public func nextDate(after date: Date, matching comps: DateComponents, options: NSCalendar.Options) -> Date? { fatalError() }
    public func nextDate(after date: Date, matching unit: NSCalendar.Unit, value: Int, options: NSCalendar.Options) -> Date? { fatalError() }
    public func nextDate(after date: Date, matchingHour hourValue: Int, minute minuteValue: Int, second secondValue: Int, options: NSCalendar.Options) -> Date? { fatalError() }
    public func nextWeekendStart(_ datep: AutoreleasingUnsafeMutablePointer<NSDate?>?, interval tip: UnsafeMutablePointer<TimeInterval>?, options: NSCalendar.Options, after date: Date) -> Bool { fatalError() }
    public func ordinality(of smaller: NSCalendar.Unit, in larger: NSCalendar.Unit, for date: Date) -> Int { fatalError() }
    public var pmSymbol: String { get { fatalError() } }
    public var quarterSymbols: [String] { get { fatalError() } }
    public func range(of smaller: NSCalendar.Unit, in larger: NSCalendar.Unit, for date: Date) -> NSRange { fatalError() }
    public func range(of unit: NSCalendar.Unit, start datep: AutoreleasingUnsafeMutablePointer<NSDate?>?, interval tip: UnsafeMutablePointer<TimeInterval>?, for date: Date) -> Bool { fatalError() }
    public func range(ofWeekendStart datep: AutoreleasingUnsafeMutablePointer<NSDate?>?, interval tip: UnsafeMutablePointer<TimeInterval>?, containing date: Date) -> Bool { fatalError() }
    public var shortMonthSymbols: [String] { get { fatalError() } }
    public var shortQuarterSymbols: [String] { get { fatalError() } }
    public var shortStandaloneMonthSymbols: [String] { get { fatalError() } }
    public var shortStandaloneQuarterSymbols: [String] { get { fatalError() } }
    public var shortStandaloneWeekdaySymbols: [String] { get { fatalError() } }
    public var shortWeekdaySymbols: [String] { get { fatalError() } }
    public var standaloneMonthSymbols: [String] { get { fatalError() } }
    public var standaloneQuarterSymbols: [String] { get { fatalError() } }
    public var standaloneWeekdaySymbols: [String] { get { fatalError() } }
    public func startOfDay(for date: Date) -> Date { fatalError() }
    public var timeZone: TimeZone { get { fatalError() } set { fatalError() } }
    public var veryShortMonthSymbols: [String] { get { fatalError() } }
    public var veryShortStandaloneMonthSymbols: [String] { get { fatalError() } }
    public var veryShortStandaloneWeekdaySymbols: [String] { get { fatalError() } }
    public var veryShortWeekdaySymbols: [String] { get { fatalError() } }
    public var weekdaySymbols: [String] { get { fatalError() } }
}

public extension NSCalendar.Identifier {
    public static var ISO8601: NSCalendar.Identifier { fatalError() }
    public static var buddhist: NSCalendar.Identifier { fatalError() }
    public static var chinese: NSCalendar.Identifier { fatalError() }
    public static var coptic: NSCalendar.Identifier { fatalError() }
    public static var ethiopicAmeteAlem: NSCalendar.Identifier { fatalError() }
    public static var ethiopicAmeteMihret: NSCalendar.Identifier { fatalError() }
    public static var gregorian: NSCalendar.Identifier { fatalError() }
    public static var hebrew: NSCalendar.Identifier { fatalError() }
    public static var indian: NSCalendar.Identifier { fatalError() }
    public static var islamic: NSCalendar.Identifier { fatalError() }
    public static var islamicCivil: NSCalendar.Identifier { fatalError() }
    public static var islamicTabular: NSCalendar.Identifier { fatalError() }
    public static var islamicUmmAlQura: NSCalendar.Identifier { fatalError() }
    public static var japanese: NSCalendar.Identifier { fatalError() }
    public static var persian: NSCalendar.Identifier { fatalError() }
    public static var republicOfChina: NSCalendar.Identifier { fatalError() }
}

public extension NSCalendar.Options {
    public static var matchFirst: NSCalendar.Options { fatalError() }
    public static var matchLast: NSCalendar.Options { fatalError() }
    public static var matchNextTime: NSCalendar.Options { fatalError() }
    public static var matchNextTimePreservingSmallerUnits: NSCalendar.Options { fatalError() }
    public static var matchPreviousTimePreservingSmallerUnits: NSCalendar.Options { fatalError() }
    public static var matchStrictly: NSCalendar.Options { fatalError() }
    public static var searchBackwards: NSCalendar.Options { fatalError() }
    public static var wrapComponents: NSCalendar.Options { fatalError() }
}

public extension NSCalendar.Unit {
    public static var NSCalendarCalendarUnit: NSCalendar.Unit { fatalError() }
    public static var NSDayCalendarUnit: NSCalendar.Unit { fatalError() }
    public static var NSEraCalendarUnit: NSCalendar.Unit { fatalError() }
    public static var NSHourCalendarUnit: NSCalendar.Unit { fatalError() }
    public static var NSMinuteCalendarUnit: NSCalendar.Unit { fatalError() }
    public static var NSMonthCalendarUnit: NSCalendar.Unit { fatalError() }
    public static var NSQuarterCalendarUnit: NSCalendar.Unit { fatalError() }
    public static var NSSecondCalendarUnit: NSCalendar.Unit { fatalError() }
    public static var NSTimeZoneCalendarUnit: NSCalendar.Unit { fatalError() }
    public static var NSWeekCalendarUnit: NSCalendar.Unit { fatalError() }
    public static var NSWeekOfMonthCalendarUnit: NSCalendar.Unit { fatalError() }
    public static var NSWeekOfYearCalendarUnit: NSCalendar.Unit { fatalError() }
    public static var NSWeekdayCalendarUnit: NSCalendar.Unit { fatalError() }
    public static var NSWeekdayOrdinalCalendarUnit: NSCalendar.Unit { fatalError() }
    public static var NSYearCalendarUnit: NSCalendar.Unit { fatalError() }
    public static var NSYearForWeekOfYearCalendarUnit: NSCalendar.Unit { fatalError() }
    public static var calendar: NSCalendar.Unit { fatalError() }
    public static var day: NSCalendar.Unit { fatalError() }
    public static var dayOfYear: NSCalendar.Unit { fatalError() }
    public static var era: NSCalendar.Unit { fatalError() }
    public static var hour: NSCalendar.Unit { fatalError() }
    public static var minute: NSCalendar.Unit { fatalError() }
    public static var month: NSCalendar.Unit { fatalError() }
    public static var nanosecond: NSCalendar.Unit { fatalError() }
    public static var quarter: NSCalendar.Unit { fatalError() }
    public static var second: NSCalendar.Unit { fatalError() }
    public static var timeZone: NSCalendar.Unit { fatalError() }
    public static var weekOfMonth: NSCalendar.Unit { fatalError() }
    public static var weekOfYear: NSCalendar.Unit { fatalError() }
    public static var weekday: NSCalendar.Unit { fatalError() }
    public static var weekdayOrdinal: NSCalendar.Unit { fatalError() }
    public static var year: NSCalendar.Unit { fatalError() }
    public static var yearForWeekOfYear: NSCalendar.Unit { fatalError() }
}

public extension NSCharacterSet {
    public class var alphanumerics: CharacterSet { fatalError() }
    public var bitmapRepresentation: Data { get { fatalError() } }
    public class var capitalizedLetters: CharacterSet { fatalError() }
    public func characterIsMember(_ aCharacter: unichar) -> Bool { fatalError() }
    public class var controlCharacters: CharacterSet { fatalError() }
    public class var decimalDigits: CharacterSet { fatalError() }
    public class var decomposables: CharacterSet { fatalError() }
    public func hasMemberInPlane(_ thePlane: UInt8) -> Bool { fatalError() }
    public class var illegalCharacters: CharacterSet { fatalError() }
    public convenience init(bitmapRepresentation data: Data) { fatalError() }
    public convenience init(charactersIn aString: String) { fatalError() }
    public convenience init(charactersInString aString: String) { fatalError() }
    public convenience init?(contentsOfFile fName: String) { fatalError() }
    public convenience init(range aRange: NSRange) { fatalError() }
    public var inverted: CharacterSet { get { fatalError() } }
    public func isSuperset(of theOtherSet: CharacterSet) -> Bool { fatalError() }
    public class var letters: CharacterSet { fatalError() }
    public class var lowercaseLetters: CharacterSet { fatalError() }
    public class var newlines: CharacterSet { fatalError() }
    public class var nonBaseCharacters: CharacterSet { fatalError() }
    public class var punctuationCharacters: CharacterSet { fatalError() }
    public class var symbols: CharacterSet { fatalError() }
    public class var uppercaseLetters: CharacterSet { fatalError() }
    public class var urlFragmentAllowed: CharacterSet { fatalError() }
    public class var urlHostAllowed: CharacterSet { fatalError() }
    public class var urlPasswordAllowed: CharacterSet { fatalError() }
    public class var urlPathAllowed: CharacterSet { fatalError() }
    public class var urlQueryAllowed: CharacterSet { fatalError() }
    public class var urlUserAllowed: CharacterSet { fatalError() }
    public class var whitespaces: CharacterSet { fatalError() }
    public class var whitespacesAndNewlines: CharacterSet { fatalError() }
}

public extension NSClassDescription {
    public var attributeKeys: [String] { get { fatalError() } }
    public convenience init?(for aClass: AnyClass) { fatalError() }
    public convenience init?(forClass aClass: AnyClass) { fatalError() }
    public class func invalidateClassDescriptionCache() { fatalError() }
    public func inverse(forRelationshipKey relationshipKey: String) -> String? { fatalError() }
    public class func register(_ description: NSClassDescription, for aClass: AnyClass) { fatalError() }
    public var toManyRelationshipKeys: [String] { get { fatalError() } }
    public var toOneRelationshipKeys: [String] { get { fatalError() } }
}

public extension NSCloneCommand {
    public var keySpecifier: NSScriptObjectSpecifier { get { fatalError() } }
    public func setReceiversSpecifier(_ receiversRef: NSScriptObjectSpecifier?) { fatalError() }
}

public extension NSCloseCommand {
    public var saveOptions: NSSaveOptions { get { fatalError() } }
}

public extension NSCoder {
    public var allowedClasses: Set<AnyHashable>? { get { fatalError() } }
    public func containsValue(forKey key: String) -> Bool { fatalError() }
    public func decodeArray(ofObjCType itemType: UnsafePointer<CChar>, count: Int, at array: UnsafeMutableRawPointer) { fatalError() }
    public func decodeBool(forKey key: String) -> Bool { fatalError() }
    public func decodeBytes(forKey key: String, returnedLength lengthp: UnsafeMutablePointer<Int>?) -> UnsafePointer<UInt8>? { fatalError() }
    public func decodeBytes(withReturnedLength lengthp: UnsafeMutablePointer<Int>) -> UnsafeMutableRawPointer? { fatalError() }
    public func decodeCInt(forKey key: String) -> Int32 { fatalError() }
    public func decodeData() -> Data? { fatalError() }
    public func decodeDouble(forKey key: String) -> Double { fatalError() }
    public func decodeFloat(forKey key: String) -> Float { fatalError() }
    public func decodeInt32(forKey key: String) -> Int32 { fatalError() }
    public func decodeInt64(forKey key: String) -> Int64 { fatalError() }
    public func decodeInteger(forKey key: String) -> Int { fatalError() }
    public func decodePoint() -> NSPoint { fatalError() }
    public func decodePoint(forKey key: String) -> NSPoint { fatalError() }
    public func decodePropertyList() -> Any? { fatalError() }
    public func decodePropertyList(forKey key: String) -> Any? { fatalError() }
    public func decodeRect() -> NSRect { fatalError() }
    public func decodeRect(forKey key: String) -> NSRect { fatalError() }
    public func decodeSize() -> NSSize { fatalError() }
    public func decodeSize(forKey key: String) -> NSSize { fatalError() }
    public func decodeValue(ofObjCType type: UnsafePointer<CChar>, at data: UnsafeMutableRawPointer) { fatalError() }
    public func decodeValue(ofObjCType type: UnsafePointer<CChar>, at data: UnsafeMutableRawPointer, size: Int) { fatalError() }
    public var decodingFailurePolicy: NSCoder.DecodingFailurePolicy { get { fatalError() } }
    public func encodeArray(ofObjCType type: UnsafePointer<CChar>, count: Int, at array: UnsafeRawPointer) { fatalError() }
    public func encodeBycopyObject(_ anObject: Any?) { fatalError() }
    public func encodeByrefObject(_ anObject: Any?) { fatalError() }
    public func encodeBytes(_ byteaddr: UnsafeRawPointer?, length: Int) { fatalError() }
    public func encodeBytes(_ bytes: UnsafePointer<UInt8>?, length: Int, forKey key: String) { fatalError() }
    public func encodeCInt(_ value: Int32, forKey key: String) { fatalError() }
    public func encodeConditionalObject(_ object: Any?) { fatalError() }
    public func encodeConditionalObject(_ object: Any?, forKey key: String) { fatalError() }
    public func encodePropertyList(_ aPropertyList: Any) { fatalError() }
    public func encodeRootObject(_ rootObject: Any) { fatalError() }
    public func encodeValue(ofObjCType type: UnsafePointer<CChar>, at addr: UnsafeRawPointer) { fatalError() }
    public var error: (any Error)? { get { fatalError() } }
    public func failWithError(_ error: any Error) { fatalError() }
    public var systemVersion: UInt32 { get { fatalError() } }
    public func version(forClassName className: String) -> Int { fatalError() }
}

public extension NSComparisonPredicate {
    public var comparisonPredicateModifier: NSComparisonPredicate.Modifier { get { fatalError() } }
    public convenience init(leftExpression lhs: NSExpression, rightExpression rhs: NSExpression, modifier: NSComparisonPredicate.Modifier, type: NSComparisonPredicate.Operator, options: NSComparisonPredicate.Options) { fatalError() }
    public var predicateOperatorType: NSComparisonPredicate.Operator { get { fatalError() } }
}

public extension NSComparisonPredicate.Options {
    public static var caseInsensitive: NSComparisonPredicate.Options { fatalError() }
    public static var diacriticInsensitive: NSComparisonPredicate.Options { fatalError() }
    public static var normalized: NSComparisonPredicate.Options { fatalError() }
}

public extension NSCompoundPredicate {
    public var compoundPredicateType: NSCompoundPredicate.LogicalType { get { fatalError() } }
    public convenience init(andPredicateWithSubpredicates subpredicates: [NSPredicate]) { fatalError() }
    public convenience init(notPredicateWithSubpredicate predicate: NSPredicate) { fatalError() }
    public convenience init(orPredicateWithSubpredicates subpredicates: [NSPredicate]) { fatalError() }
}

public extension NSCondition {
    public var name: String? { get { fatalError() } set { fatalError() } }
    public func wait(until limit: Date) -> Bool { fatalError() }
    public func withLock<R>(_ body: () throws -> R) rethrows -> R { fatalError() }
}

public extension NSConditionLock {
    public var condition: Int { get { fatalError() } }
    public convenience init(condition: Int) { fatalError() }
    public func lock(before limit: Date) -> Bool { fatalError() }
    public func lock(whenCondition condition: Int) { fatalError() }
    public func lock(whenCondition condition: Int, before limit: Date) -> Bool { fatalError() }
    public var name: String? { get { fatalError() } set { fatalError() } }
    public func `try`() -> Bool { fatalError() }
    public func tryLock(whenCondition condition: Int) -> Bool { fatalError() }
    public func unlock(withCondition condition: Int) { fatalError() }
    public func withLock<R>(_ body: () throws -> R) rethrows -> R { fatalError() }
}

public extension NSCountedSet {
    public func add(_ object: Any) { fatalError() }
    public func count(for object: Any) -> Int { fatalError() }
    public convenience init(array: [Any]) { fatalError() }
    public convenience init(capacity numItems: Int) { fatalError() }
    public convenience init(set: Set<AnyHashable>) { fatalError() }
    public func objectEnumerator() -> NSEnumerator { fatalError() }
    public func remove(_ object: Any) { fatalError() }
}

public extension NSCreateCommand {
    public var createClassDescription: NSScriptClassDescription { get { fatalError() } }
    public var resolvedKeyDictionary: [String : Any] { get { fatalError() } }
}

public extension NSData {
    public func base64EncodedData(options: NSData.Base64EncodingOptions) -> Data { fatalError() }
    public func base64EncodedString(options: NSData.Base64EncodingOptions) -> String { fatalError() }
    public func compressed(using algorithm: NSData.CompressionAlgorithm) throws -> Self { fatalError() }
    public func copyBytes<DestinationType>(to ptr: UnsafeMutableBufferPointer<DestinationType>) -> Int { fatalError() }
    public func copyBytes<DestinationType>(to ptr: UnsafeMutableBufferPointer<DestinationType>, count: Int) -> Int { fatalError() }
    public class func dataWithContentsOfMappedFile(_ path: String) -> Any? { fatalError() }
    public func decompressed(using algorithm: NSData.CompressionAlgorithm) throws -> Self { fatalError() }
    public func enumerateBytes(_ block: (UnsafeRawPointer, NSRange, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func getBytes(_ buffer: UnsafeMutableRawPointer) { fatalError() }
    public func getBytes(_ buffer: UnsafeMutableRawPointer, length: Int) { fatalError() }
    public func getBytes(_ buffer: UnsafeMutableRawPointer, range: NSRange) { fatalError() }
    public func isEqual(to other: Data) -> Bool { fatalError() }
    public func range(of dataToFind: Data, options mask: NSData.SearchOptions, in searchRange: NSRange) -> NSRange { fatalError() }
    public func subdata(with range: NSRange) -> Data { fatalError() }
    public func write(to url: URL, atomically: Bool) -> Bool { fatalError() }
    public func write(to url: URL, options writeOptionsMask: NSData.WritingOptions) throws { fatalError() }
    public func write(toFile path: String, atomically useAuxiliaryFile: Bool) -> Bool { fatalError() }
    public func write(toFile path: String, options writeOptionsMask: NSData.WritingOptions) throws { fatalError() }
}

public extension NSData.Base64DecodingOptions {
    public static var ignoreUnknownCharacters: NSData.Base64DecodingOptions { fatalError() }
}

public extension NSData.Base64EncodingOptions {
    public static var endLineWithCarriageReturn: NSData.Base64EncodingOptions { fatalError() }
    public static var endLineWithLineFeed: NSData.Base64EncodingOptions { fatalError() }
    public static var lineLength64Characters: NSData.Base64EncodingOptions { fatalError() }
    public static var lineLength76Characters: NSData.Base64EncodingOptions { fatalError() }
}

public extension NSData.ReadingOptions {
    public static var alwaysMapped: NSData.ReadingOptions { fatalError() }
    public static var dataReadingMapped: NSData.ReadingOptions { fatalError() }
    public static var mappedIfSafe: NSData.ReadingOptions { fatalError() }
    public static var mappedRead: NSData.ReadingOptions { fatalError() }
    public static var uncached: NSData.ReadingOptions { fatalError() }
    public static var uncachedRead: NSData.ReadingOptions { fatalError() }
}

public extension NSData.SearchOptions {
    public static var anchored: NSData.SearchOptions { fatalError() }
    public static var backwards: NSData.SearchOptions { fatalError() }
}

public extension NSData.WritingOptions {
    public static var atomic: NSData.WritingOptions { fatalError() }
    public static var atomicWrite: NSData.WritingOptions { fatalError() }
    public static var completeFileProtection: NSData.WritingOptions { fatalError() }
    public static var completeFileProtectionUnlessOpen: NSData.WritingOptions { fatalError() }
    public static var completeFileProtectionUntilFirstUserAuthentication: NSData.WritingOptions { fatalError() }
    public static var fileProtectionMask: NSData.WritingOptions { fatalError() }
    public static var noFileProtection: NSData.WritingOptions { fatalError() }
    public static var withoutOverwriting: NSData.WritingOptions { fatalError() }
}

public extension NSDataDetector {
    public var checkingTypes: NSTextCheckingTypes { get { fatalError() } }
    public convenience init(types checkingTypes: NSTextCheckingTypes) throws { fatalError() }
}

public extension NSDate {
    public func addingTimeInterval(_ ti: TimeInterval) -> Self { fatalError() }
    public var customPlaygroundQuickLook: PlaygroundQuickLook { get { fatalError() } }
    public class func date(with aString: String) -> Any { fatalError() }
    public class func date(withNaturalLanguageString string: String) -> Any? { fatalError() }
    public class func date(withNaturalLanguageString string: String, locale: Any?) -> Any? { fatalError() }
    public class var distantFuture: Date { fatalError() }
    public class var distantPast: Date { fatalError() }
    public convenience init?(string description: String) { fatalError() }
    public convenience init(timeInterval secsToBeAdded: TimeInterval, since date: Date) { fatalError() }
    public convenience init(timeInterval secsToBeAdded: TimeInterval, sinceDate date: Date) { fatalError() }
    public convenience init(timeIntervalSinceNow secs: TimeInterval) { fatalError() }
    public convenience init(timeIntervalSinceReferenceDate ti: TimeInterval) { fatalError() }
    public func isEqual(to otherDate: Date) -> Bool { fatalError() }
    public class var now: Date { fatalError() }
    public func timeIntervalSince(_ anotherDate: Date) -> TimeInterval { fatalError() }
}

public extension NSDateComponents {
    public var calendar: Calendar? { get { fatalError() } set { fatalError() } }
    public var date: Date? { get { fatalError() } }
    public var dayOfYear: Int { get { fatalError() } set { fatalError() } }
    public var era: Int { get { fatalError() } set { fatalError() } }
    public var isLeapMonth: Bool { get { fatalError() } set { fatalError() } }
    public var isValidDate: Bool { get { fatalError() } }
    public func isValidDate(in calendar: Calendar) -> Bool { fatalError() }
    public var nanosecond: Int { get { fatalError() } set { fatalError() } }
    public var quarter: Int { get { fatalError() } set { fatalError() } }
    public func setValue(_ value: Int, forComponent unit: NSCalendar.Unit) { fatalError() }
    public var timeZone: TimeZone? { get { fatalError() } set { fatalError() } }
    public func value(forComponent unit: NSCalendar.Unit) -> Int { fatalError() }
    public var weekOfMonth: Int { get { fatalError() } set { fatalError() } }
    public var weekdayOrdinal: Int { get { fatalError() } set { fatalError() } }
    public var yearForWeekOfYear: Int { get { fatalError() } set { fatalError() } }
}

public extension NSDateInterval {
    public func compare(_ dateInterval: DateInterval) -> ComparisonResult { fatalError() }
    public func contains(_ date: Date) -> Bool { fatalError() }
    public var duration: TimeInterval { get { fatalError() } }
    public var endDate: Date { get { fatalError() } }
    public convenience init(coder: NSCoder) { fatalError() }
    public convenience init(start startDate: Date, duration: TimeInterval) { fatalError() }
    public convenience init(start startDate: Date, end endDate: Date) { fatalError() }
    public convenience init(startDate: Date, duration: TimeInterval) { fatalError() }
    public convenience init(startDate: Date, endDate: Date) { fatalError() }
    public func intersection(with dateInterval: DateInterval) -> DateInterval? { fatalError() }
    public func intersects(_ dateInterval: DateInterval) -> Bool { fatalError() }
    public func isEqual(to dateInterval: DateInterval) -> Bool { fatalError() }
    public var startDate: Date { get { fatalError() } }
}

public extension NSDecimalNumber {
    public func adding(_ decimalNumber: NSDecimalNumber) -> NSDecimalNumber { fatalError() }
    public func adding(_ decimalNumber: NSDecimalNumber, withBehavior behavior: (NSDecimalNumberBehaviors)?) -> NSDecimalNumber { fatalError() }
    public func compare(_ decimalNumber: NSNumber) -> ComparisonResult { fatalError() }
    public var decimalValue: Decimal { get { fatalError() } }
    public class var defaultBehavior: NSDecimalNumberBehaviors { fatalError() }
    public func dividing(by decimalNumber: NSDecimalNumber) -> NSDecimalNumber { fatalError() }
    public func dividing(by decimalNumber: NSDecimalNumber, withBehavior behavior: (NSDecimalNumberBehaviors)?) -> NSDecimalNumber { fatalError() }
    public convenience init(decimal dcm: Decimal) { fatalError() }
    public convenience init(mantissa: UInt64, exponent: Int16, isNegative flag: Bool) { fatalError() }
    public convenience init(string numberValue: String?) { fatalError() }
    public convenience init(string numberValue: String?, locale: Any?) { fatalError() }
    public class var maximum: NSDecimalNumber { fatalError() }
    public class var minimum: NSDecimalNumber { fatalError() }
    public func multiplying(by decimalNumber: NSDecimalNumber) -> NSDecimalNumber { fatalError() }
    public func multiplying(by decimalNumber: NSDecimalNumber, withBehavior behavior: (NSDecimalNumberBehaviors)?) -> NSDecimalNumber { fatalError() }
    public func multiplying(byPowerOf10 power: Int16) -> NSDecimalNumber { fatalError() }
    public func multiplying(byPowerOf10 power: Int16, withBehavior behavior: (NSDecimalNumberBehaviors)?) -> NSDecimalNumber { fatalError() }
    public var objCType: UnsafePointer<CChar> { get { fatalError() } }
    public func raising(toPower power: Int) -> NSDecimalNumber { fatalError() }
    public func raising(toPower power: Int, withBehavior behavior: (NSDecimalNumberBehaviors)?) -> NSDecimalNumber { fatalError() }
    public func rounding(accordingToBehavior behavior: (NSDecimalNumberBehaviors)?) -> NSDecimalNumber { fatalError() }
    public func subtracting(_ decimalNumber: NSDecimalNumber) -> NSDecimalNumber { fatalError() }
    public func subtracting(_ decimalNumber: NSDecimalNumber, withBehavior behavior: (NSDecimalNumberBehaviors)?) -> NSDecimalNumber { fatalError() }
}

public extension NSDecimalNumberHandler {
    public class var `default`: NSDecimalNumberHandler { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(roundingMode: NSDecimalNumber.RoundingMode, scale: Int16, raiseOnExactness exact: Bool, raiseOnOverflow overflow: Bool, raiseOnUnderflow underflow: Bool, raiseOnDivideByZero divideByZero: Bool) { fatalError() }
}

public extension NSDeleteCommand {
    public var keySpecifier: NSScriptObjectSpecifier { get { fatalError() } }
    public func setReceiversSpecifier(_ receiversRef: NSScriptObjectSpecifier?) { fatalError() }
}

public extension NSDictionary {
    public func allKeys(for anObject: Any) -> [Any] { fatalError() }
    public var descriptionInStringsFileFormat: String { get { fatalError() } }
    public func enumerateKeysAndObjects(_ block: (Any, Any, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func enumerateKeysAndObjects(options opts: NSEnumerationOptions, using block: (Any, Any, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func fileCreationDate() -> Date? { fatalError() }
    public func fileExtensionHidden() -> Bool { fatalError() }
    public func fileGroupOwnerAccountID() -> NSNumber? { fatalError() }
    public func fileGroupOwnerAccountName() -> String? { fatalError() }
    public func fileHFSCreatorCode() -> OSType { fatalError() }
    public func fileHFSTypeCode() -> OSType { fatalError() }
    public func fileIsAppendOnly() -> Bool { fatalError() }
    public func fileIsImmutable() -> Bool { fatalError() }
    public func fileModificationDate() -> Date? { fatalError() }
    public func fileOwnerAccountID() -> NSNumber? { fatalError() }
    public func fileOwnerAccountName() -> String? { fatalError() }
    public func filePosixPermissions() -> Int { fatalError() }
    public func fileSize() -> UInt64 { fatalError() }
    public func fileSystemFileNumber() -> Int { fatalError() }
    public func fileSystemNumber() -> Int { fatalError() }
    public func fileType() -> String? { fatalError() }
    public func isEqual(to otherDictionary: [AnyHashable : Any]) -> Bool { fatalError() }
    public func keysOfEntries(options opts: NSEnumerationOptions, passingTest predicate: (Any, Any, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Set<AnyHashable> { fatalError() }
    public func keysOfEntries(passingTest predicate: (Any, Any, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Set<AnyHashable> { fatalError() }
    public func keysSortedByValue(comparator cmptr: (Any, Any) -> ComparisonResult) -> [Any] { fatalError() }
    public func keysSortedByValue(options opts: NSSortOptions, usingComparator cmptr: (Any, Any) -> ComparisonResult) -> [Any] { fatalError() }
    public func objectEnumerator() -> NSEnumerator { fatalError() }
    public func objects(forKeys keys: [Any], notFoundMarker marker: Any) -> [Any] { fatalError() }
    public class func sharedKeySet(forKeys keys: [NSCopying]) -> Any { fatalError() }
    public func value(forKey key: String) -> Any? { fatalError() }
    public func write(to url: URL) throws { fatalError() }
    public func write(to url: URL, atomically: Bool) -> Bool { fatalError() }
    public func write(toFile path: String, atomically useAuxiliaryFile: Bool) -> Bool { fatalError() }
}

public extension NSDictionary.Iterator {
    public func next() -> (key: Any, value: Any)? { fatalError() }
}

public extension NSDistributedLock {
    public func `break`() { fatalError() }
    public convenience init?(path: String) { fatalError() }
    public var lockDate: Date { get { fatalError() } }
    public func `try`() -> Bool { fatalError() }
    public func unlock() { fatalError() }
}

public extension NSEdgeInsets {
    public var bottom: Double { fatalError() }
    public init(top: Double, left: Double, bottom: Double, right: Double) { fatalError() }
    public var left: Double { fatalError() }
    public var right: Double { fatalError() }
    public var top: Double { fatalError() }
}

public extension NSEnumerationOptions {
    public static var concurrent: NSEnumerationOptions { fatalError() }
    public static var reverse: NSEnumerationOptions { fatalError() }
}

public extension NSEnumerator {
    public var allObjects: [Any] { get { fatalError() } }
}

public extension NSException {
    public var callStackReturnAddresses: [NSNumber] { get { fatalError() } }
    public var callStackSymbols: [String] { get { fatalError() } }
    public convenience init(name aName: NSExceptionName, reason aReason: String?, userInfo aUserInfo: [AnyHashable : Any]?) { fatalError() }
    public func raise() { fatalError() }
    public class func raise(_ name: NSExceptionName, format: String, arguments argList: CVaListPointer) { fatalError() }
    public var userInfo: [AnyHashable : Any]? { get { fatalError() } }
}

public extension NSExceptionName {
    public static var characterConversionException: NSExceptionName { fatalError() }
    public static var decimalNumberDivideByZeroException: NSExceptionName { fatalError() }
    public static var decimalNumberExactnessException: NSExceptionName { fatalError() }
    public static var decimalNumberOverflowException: NSExceptionName { fatalError() }
    public static var decimalNumberUnderflowException: NSExceptionName { fatalError() }
    public static var destinationInvalidException: NSExceptionName { fatalError() }
    public static var fileHandleOperationException: NSExceptionName { fatalError() }
    public static var genericException: NSExceptionName { fatalError() }
    public static var inconsistentArchiveException: NSExceptionName { fatalError() }
    public static var internalInconsistencyException: NSExceptionName { fatalError() }
    public static var invalidArchiveOperationException: NSExceptionName { fatalError() }
    public static var invalidArgumentException: NSExceptionName { fatalError() }
    public static var invalidReceivePortException: NSExceptionName { fatalError() }
    public static var invalidSendPortException: NSExceptionName { fatalError() }
    public static var invalidUnarchiveOperationException: NSExceptionName { fatalError() }
    public static var invocationOperationCancelledException: NSExceptionName { fatalError() }
    public static var invocationOperationVoidResultException: NSExceptionName { fatalError() }
    public static var mallocException: NSExceptionName { fatalError() }
    public static var objectInaccessibleException: NSExceptionName { fatalError() }
    public static var objectNotAvailableException: NSExceptionName { fatalError() }
    public static var oldStyleException: NSExceptionName { fatalError() }
    public static var parseErrorException: NSExceptionName { fatalError() }
    public static var portReceiveException: NSExceptionName { fatalError() }
    public static var portSendException: NSExceptionName { fatalError() }
    public static var portTimeoutException: NSExceptionName { fatalError() }
    public static var rangeException: NSExceptionName { fatalError() }
    public static var undefinedKeyException: NSExceptionName { fatalError() }
}

public extension NSExpression {
    public func allowEvaluation() { fatalError() }
    public var collection: Any { get { fatalError() } }
    public var expressionBlock: (Any?, [NSExpression], NSMutableDictionary?) -> Any { get { fatalError() } }
    public class func expressionForAnyKey() -> NSExpression { fatalError() }
    public class func expressionForEvaluatedObject() -> NSExpression { fatalError() }
    public func expressionValue(with object: Any?, context: NSMutableDictionary?) -> Any? { fatalError() }
    public var `false`: NSExpression { get { fatalError() } }
    public var function: String { get { fatalError() } }
    public convenience init?<Input, Output>(_ expression: Expression<Input, Output>) where Input : NSObject { fatalError() }
    public convenience init(block: @escaping (Any?, [NSExpression], NSMutableDictionary?) -> Any, arguments: [NSExpression]?) { fatalError() }
    public convenience init(expressionType type: NSExpression.ExpressionType) { fatalError() }
    public convenience init(forAggregate subexpressions: [NSExpression]) { fatalError() }
    public convenience init(forBlock block: @escaping (Any?, [NSExpression], NSMutableDictionary?) -> Any, arguments: [NSExpression]?) { fatalError() }
    public convenience init(forConditional predicate: NSPredicate, trueExpression: NSExpression, falseExpression: NSExpression) { fatalError() }
    public convenience init(forConstantValue obj: Any?) { fatalError() }
    public convenience init(forFunction name: String, arguments parameters: [Any]) { fatalError() }
    public convenience init(forFunction target: NSExpression, selectorName name: String, arguments parameters: [Any]?) { fatalError() }
    public convenience init(forIntersectSet left: NSExpression, with right: NSExpression) { fatalError() }
    public convenience init(forKeyPath keyPath: String) { fatalError() }
    public convenience init(forMinusSet left: NSExpression, with right: NSExpression) { fatalError() }
    public convenience init(forSubquery expression: NSExpression, usingIteratorVariable variable: String, predicate: NSPredicate) { fatalError() }
    public convenience init(forUnionSet left: NSExpression, with right: NSExpression) { fatalError() }
    public convenience init(forVariable string: String) { fatalError() }
    public convenience init(format expressionFormat: String, _ args: any CVarArg...) { fatalError() }
    public convenience init(format expressionFormat: String, argumentArray arguments: [Any]) { fatalError() }
    public convenience init(format expressionFormat: String, arguments argList: CVaListPointer) { fatalError() }
    public var keyPath: String { get { fatalError() } }
    public var left: NSExpression { get { fatalError() } }
    public var operand: NSExpression { get { fatalError() } }
    public var predicate: NSPredicate { get { fatalError() } }
    public var right: NSExpression { get { fatalError() } }
    public var `true`: NSExpression { get { fatalError() } }
    public var variable: String { get { fatalError() } }
}

public extension NSExtensionContext {
    public func cancelRequest(withError error: any Error) { fatalError() }
    public func completeRequest(returningItems items: [Any]?, completionHandler: (@Sendable (Bool) -> Void)?) { fatalError() }
    public var inputItems: [Any] { get { fatalError() } }
    public func open(_ URL: URL) async -> Bool { fatalError() }
    public func open(_ URL: URL, completionHandler: (@Sendable (Bool) -> Void)?) { fatalError() }
}

public extension NSExtensionItem {
    public var attachments: [NSItemProvider]? { get { fatalError() } set { fatalError() } }
    public var attributedContentText: NSAttributedString? { get { fatalError() } set { fatalError() } }
    public var attributedTitle: NSAttributedString? { get { fatalError() } set { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public var userInfo: [AnyHashable : Any]? { get { fatalError() } set { fatalError() } }
}

public extension NSFastEnumerationIterator {
    public init(_ enumerable: NSFastEnumeration) { fatalError() }
    public mutating func next() -> Any? { fatalError() }
}

public extension NSFastEnumerationState {
    public var extra: (UInt, UInt, UInt, UInt, UInt) { fatalError() }
    public init(state: UInt, itemsPtr: AutoreleasingUnsafeMutablePointer<AnyObject?>?, mutationsPtr: UnsafeMutablePointer<UInt>?, extra: (UInt, UInt, UInt, UInt, UInt)) { fatalError() }
    public var itemsPtr: AutoreleasingUnsafeMutablePointer<AnyObject?>? { fatalError() }
    public var mutationsPtr: UnsafeMutablePointer<UInt>? { fatalError() }
    public var state: UInt { fatalError() }
}

public extension NSFileAccessIntent {
    public class func readingIntent(with url: URL, options: NSFileCoordinator.ReadingOptions) -> Self { fatalError() }
    public var url: URL { get { fatalError() } }
    public class func writingIntent(with url: URL, options: NSFileCoordinator.WritingOptions) -> Self { fatalError() }
}

public extension NSFileCoordinator {
    public class func addFilePresenter(_ filePresenter: NSFilePresenter) { fatalError() }
    public func coordinate(readingItemAt url: URL, options: NSFileCoordinator.ReadingOptions, error outError: NSErrorPointer, byAccessor reader: (URL) -> Void) { fatalError() }
    public func coordinate(readingItemAt readingURL: URL, options readingOptions: NSFileCoordinator.ReadingOptions, writingItemAt writingURL: URL, options writingOptions: NSFileCoordinator.WritingOptions, error outError: NSErrorPointer, byAccessor readerWriter: (URL, URL) -> Void) { fatalError() }
    public func coordinate(with intents: [NSFileAccessIntent], queue: OperationQueue, byAccessor accessor: @escaping @Sendable ((any Error)?) -> Void) { fatalError() }
    public func coordinate(writingItemAt url: URL, options: NSFileCoordinator.WritingOptions, error outError: NSErrorPointer, byAccessor writer: (URL) -> Void) { fatalError() }
    public func coordinate(writingItemAt url1: URL, options options1: NSFileCoordinator.WritingOptions, writingItemAt url2: URL, options options2: NSFileCoordinator.WritingOptions, error outError: NSErrorPointer, byAccessor writer: (URL, URL) -> Void) { fatalError() }
    public class var filePresenters: [NSFilePresenter] { fatalError() }
    public func item(at url: URL, didChangeUbiquityAttributes attributes: Set<URLResourceKey>) { fatalError() }
    public func item(at oldURL: URL, didMoveTo newURL: URL) { fatalError() }
    public func item(at oldURL: URL, willMoveTo newURL: URL) { fatalError() }
    public func prepare(forReadingItemsAt readingURLs: [URL], options readingOptions: NSFileCoordinator.ReadingOptions, writingItemsAt writingURLs: [URL], options writingOptions: NSFileCoordinator.WritingOptions, error outError: NSErrorPointer, byAccessor batchAccessor: (@escaping @Sendable () -> Void) -> Void) { fatalError() }
    public var purposeIdentifier: String { get { fatalError() } set { fatalError() } }
    public class func removeFilePresenter(_ filePresenter: NSFilePresenter) { fatalError() }
}

public extension NSFileCoordinator.ReadingOptions {
    public static var forUploading: NSFileCoordinator.ReadingOptions { fatalError() }
    public static var immediatelyAvailableMetadataOnly: NSFileCoordinator.ReadingOptions { fatalError() }
    public static var resolvesSymbolicLink: NSFileCoordinator.ReadingOptions { fatalError() }
    public static var withoutChanges: NSFileCoordinator.ReadingOptions { fatalError() }
}

public extension NSFileCoordinator.WritingOptions {
    public static var contentIndependentMetadataOnly: NSFileCoordinator.WritingOptions { fatalError() }
    public static var forDeleting: NSFileCoordinator.WritingOptions { fatalError() }
    public static var forMerging: NSFileCoordinator.WritingOptions { fatalError() }
    public static var forMoving: NSFileCoordinator.WritingOptions { fatalError() }
    public static var forReplacing: NSFileCoordinator.WritingOptions { fatalError() }
}

public extension NSFilePresenter {
    public func accommodatePresentedItemDeletion() async throws { fatalError() }
    public func accommodatePresentedItemDeletion(completionHandler: @escaping @Sendable ((any Error)?) -> Void) { fatalError() }
    public func accommodatePresentedItemEviction() async throws { fatalError() }
    public func accommodatePresentedItemEviction(completionHandler: @escaping @Sendable ((any Error)?) -> Void) { fatalError() }
    public func accommodatePresentedSubitemDeletion(at url: URL) async throws { fatalError() }
    public func accommodatePresentedSubitemDeletion(at url: URL, completionHandler: @escaping @Sendable ((any Error)?) -> Void) { fatalError() }
    public var observedPresentedItemUbiquityAttributes: Set<URLResourceKey> { get { fatalError() } }
    public func presentedItemDidChange() { fatalError() }
    public func presentedItemDidChangeUbiquityAttributes(_ attributes: Set<URLResourceKey>) { fatalError() }
    public func presentedItemDidGain(_ version: NSFileVersion) { fatalError() }
    public func presentedItemDidLose(_ version: NSFileVersion) { fatalError() }
    public func presentedItemDidMove(to newURL: URL) { fatalError() }
    public func presentedItemDidResolveConflict(_ version: NSFileVersion) { fatalError() }
    public var presentedItemOperationQueue: OperationQueue { get { fatalError() } }
    public func presentedSubitem(at url: URL, didGain version: NSFileVersion) { fatalError() }
    public func presentedSubitem(at url: URL, didLose version: NSFileVersion) { fatalError() }
    public func presentedSubitem(at oldURL: URL, didMoveTo newURL: URL) { fatalError() }
    public func presentedSubitem(at url: URL, didResolve version: NSFileVersion) { fatalError() }
    public func presentedSubitemDidAppear(at url: URL) { fatalError() }
    public func presentedSubitemDidChange(at url: URL) { fatalError() }
    public var primaryPresentedItemURL: URL? { get { fatalError() } }
    public func relinquishPresentedItem(toReader reader: @escaping @Sendable ((@Sendable () -> Void)?) -> Void) { fatalError() }
    public func relinquishPresentedItem(toWriter writer: @escaping @Sendable ((@Sendable () -> Void)?) -> Void) { fatalError() }
    public func savePresentedItemChanges() async throws { fatalError() }
    public func savePresentedItemChanges(completionHandler: @escaping @Sendable ((any Error)?) -> Void) { fatalError() }
}

public extension NSFileProviderService {
    public func fileProviderConnection() async throws -> NSXPCConnection { fatalError() }
    public func getFileProviderConnection(completionHandler: @escaping @Sendable (NSXPCConnection?, (any Error)?) -> Void) { fatalError() }
    public var name: NSFileProviderServiceName { get { fatalError() } }
}

public extension NSFileSecurity {
    public convenience init?(coder: NSCoder) { fatalError() }
}

public extension NSFileVersion {
    public class func addOfItem(at url: URL, withContentsOf contentsURL: URL, options: NSFileVersion.AddingOptions) throws -> NSFileVersion { fatalError() }
    public class func currentVersionOfItem(at url: URL) -> NSFileVersion? { fatalError() }
    public class func getNonlocalVersionsOfItem(at url: URL, completionHandler: @escaping @Sendable ([NSFileVersion]?, (any Error)?) -> Void) { fatalError() }
    public var hasLocalContents: Bool { get { fatalError() } }
    public var hasThumbnail: Bool { get { fatalError() } }
    public convenience init?(ofItemAtURL url: URL, forPersistentIdentifier persistentIdentifier: Any) { fatalError() }
    public var isConflict: Bool { get { fatalError() } }
    public var isDiscardable: Bool { get { fatalError() } set { fatalError() } }
    public var isResolved: Bool { get { fatalError() } set { fatalError() } }
    public var localizedName: String? { get { fatalError() } }
    public var localizedNameOfSavingComputer: String? { get { fatalError() } }
    public var modificationDate: Date? { get { fatalError() } }
    public class func nonlocalVersionsOfItem(at url: URL) async throws -> [NSFileVersion] { fatalError() }
    public var originatorNameComponents: PersonNameComponents? { get { fatalError() } }
    public class func otherVersionsOfItem(at url: URL) -> [NSFileVersion]? { fatalError() }
    public var persistentIdentifier: NSCoding { get { fatalError() } }
    public func remove() throws { fatalError() }
    public class func removeOtherVersionsOfItem(at url: URL) throws { fatalError() }
    public func replaceItem(at url: URL, options: NSFileVersion.ReplacingOptions) throws -> URL { fatalError() }
    public class func temporaryDirectoryURLForNewVersionOfItem(at url: URL) -> URL { fatalError() }
    public class func unresolvedConflictVersionsOfItem(at url: URL) -> [NSFileVersion]? { fatalError() }
    public var url: URL { get { fatalError() } }
    public class func version(itemAt url: URL, forPersistentIdentifier persistentIdentifier: Any) -> NSFileVersion? { fatalError() }
}

public extension NSFileVersion.AddingOptions {
    public static var byMoving: NSFileVersion.AddingOptions { fatalError() }
}

public extension NSFileVersion.ReplacingOptions {
    public static var byMoving: NSFileVersion.ReplacingOptions { fatalError() }
}

public extension NSHashTable {
    public func add(_ object: ObjectType?) { fatalError() }
    public var allObjects: [ObjectType] { get { fatalError() } }
    public var anyObject: ObjectType? { get { fatalError() } }
    public func contains(_ anObject: ObjectType?) -> Bool { fatalError() }
    public var count: Int { get { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(options: NSPointerFunctions.Options) { fatalError() }
    public convenience init(options: NSPointerFunctions.Options, capacity initialCapacity: Int) { fatalError() }
    public convenience init(pointerFunctions functions: NSPointerFunctions, capacity initialCapacity: Int) { fatalError() }
    public func intersect(_ other: NSHashTable<ObjectType>) { fatalError() }
    public func intersects(_ other: NSHashTable<ObjectType>) -> Bool { fatalError() }
    public func isEqual(to other: NSHashTable<ObjectType>) -> Bool { fatalError() }
    public func isSubset(of other: NSHashTable<ObjectType>) -> Bool { fatalError() }
    public func member(_ object: ObjectType?) -> ObjectType? { fatalError() }
    public func minus(_ other: NSHashTable<ObjectType>) { fatalError() }
    public func objectEnumerator() -> NSEnumerator { fatalError() }
    public var pointerFunctions: NSPointerFunctions { get { fatalError() } }
    public func remove(_ object: ObjectType?) { fatalError() }
    public func removeAllObjects() { fatalError() }
    public var setRepresentation: Set<AnyHashable> { get { fatalError() } }
    public func union(_ other: NSHashTable<ObjectType>) { fatalError() }
    public class func weakObjects() -> NSHashTable<ObjectType> { fatalError() }
}

public extension NSHashTableCallBacks {
    public var describe: ((NSHashTable<AnyObject>, UnsafeRawPointer) -> String?)? { fatalError() }
    public var hash: ((NSHashTable<AnyObject>, UnsafeRawPointer) -> Int)? { fatalError() }
    public init(hash: ((NSHashTable<AnyObject>, UnsafeRawPointer) -> Int)?, isEqual: ((NSHashTable<AnyObject>, UnsafeRawPointer, UnsafeRawPointer) -> ObjCBool)?, retain: ((NSHashTable<AnyObject>, UnsafeRawPointer) -> Void)?, release: ((NSHashTable<AnyObject>, UnsafeMutableRawPointer) -> Void)?, describe: ((NSHashTable<AnyObject>, UnsafeRawPointer) -> String?)?) { fatalError() }
    public var isEqual: ((NSHashTable<AnyObject>, UnsafeRawPointer, UnsafeRawPointer) -> ObjCBool)? { fatalError() }
    public var release: ((NSHashTable<AnyObject>, UnsafeMutableRawPointer) -> Void)? { fatalError() }
    public var retain: ((NSHashTable<AnyObject>, UnsafeRawPointer) -> Void)? { fatalError() }
}

public extension NSIndexPath {
    public func adding(_ index: Int) -> IndexPath { fatalError() }
    public func compare(_ otherObject: IndexPath) -> ComparisonResult { fatalError() }
    public func getIndexes(_ indexes: UnsafeMutablePointer<Int>) { fatalError() }
    public func getIndexes(_ indexes: UnsafeMutablePointer<Int>, range positionRange: NSRange) { fatalError() }
    public func index(atPosition position: Int) -> Int { fatalError() }
    public convenience init(indexes: UnsafePointer<Int>?, length: Int) { fatalError() }
    public func removingLastIndex() -> IndexPath { fatalError() }
}

public extension NSIndexSet {
    public func countOfIndexes(in range: NSRange) -> Int { fatalError() }
    public func enumerate(_ block: (Int, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func enumerate(in range: NSRange, options opts: NSEnumerationOptions, using block: (Int, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func enumerate(options opts: NSEnumerationOptions, using block: (Int, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func enumerateRanges(_ block: (NSRange, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func enumerateRanges(in range: NSRange, options opts: NSEnumerationOptions, using block: (NSRange, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func enumerateRanges(options opts: NSEnumerationOptions, using block: (NSRange, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func indexGreaterThanIndex(_ value: Int) -> Int { fatalError() }
    public func indexGreaterThanOrEqual(to value: Int) -> Int { fatalError() }
    public func indexLessThanIndex(_ value: Int) -> Int { fatalError() }
    public func indexLessThanOrEqual(to value: Int) -> Int { fatalError() }
    public func intersects(in range: NSRange) -> Bool { fatalError() }
    public func isEqual(to indexSet: IndexSet) -> Bool { fatalError() }
}

public extension NSIndexSetIterator {
    public mutating func next() -> Int? { fatalError() }
}

public extension NSIndexSpecifier {
    public var index: Int { get { fatalError() } set { fatalError() } }
    public convenience init(containerClassDescription classDesc: NSScriptClassDescription, containerSpecifier container: NSScriptObjectSpecifier?, key property: String, index: Int) { fatalError() }
}

public extension NSItemProvider {
    public class var errorDomain: String { fatalError() }
    public func hasRepresentationConforming(toTypeIdentifier typeIdentifier: String, fileOptions: NSItemProviderFileOptions) -> Bool { fatalError() }
    public convenience init?(contentsOf fileURL: URL!) { fatalError() }
    public convenience init?(contentsOfURL fileURL: URL!) { fatalError() }
    public convenience init(item: (NSSecureCoding)?, typeIdentifier: String?) { fatalError() }
    public convenience init(object: NSItemProviderWriting) { fatalError() }
    public func loadFileRepresentation(forTypeIdentifier typeIdentifier: String, completionHandler: @escaping @Sendable (URL?, (any Error)?) -> Void) -> Progress { fatalError() }
    public func loadInPlaceFileRepresentation(forTypeIdentifier typeIdentifier: String, completionHandler: @escaping @Sendable (URL?, Bool, (any Error)?) -> Void) -> Progress { fatalError() }
    public func loadItem(forTypeIdentifier typeIdentifier: String, options: [AnyHashable : Any]?) async throws -> NSSecureCoding { fatalError() }
    public func loadItem(forTypeIdentifier typeIdentifier: String, options: [AnyHashable : Any]?, completionHandler: NSItemProvider.CompletionHandler?) { fatalError() }
    public func loadPreviewImage(options: [AnyHashable : Any]!) async throws -> NSSecureCoding { fatalError() }
    public func loadPreviewImage(options: [AnyHashable : Any]!, completionHandler: NSItemProvider.CompletionHandler!) { fatalError() }
    public var previewImageHandler: NSItemProvider.LoadHandler? { get { fatalError() } set { fatalError() } }
    public func registerDataRepresentation(forTypeIdentifier typeIdentifier: String, visibility: NSItemProviderRepresentationVisibility, loadHandler: @escaping @Sendable (@escaping @Sendable (Data?, (any Error)?) -> Void) -> Progress?) { fatalError() }
    public func registerFileRepresentation(forTypeIdentifier typeIdentifier: String, fileOptions: NSItemProviderFileOptions, visibility: NSItemProviderRepresentationVisibility, loadHandler: @escaping @Sendable (@escaping @Sendable (URL?, Bool, (any Error)?) -> Void) -> Progress?) { fatalError() }
    public func registerItem(forTypeIdentifier typeIdentifier: String, loadHandler: @escaping NSItemProvider.LoadHandler) { fatalError() }
    public func registerObject(_ object: NSItemProviderWriting, visibility: NSItemProviderRepresentationVisibility) { fatalError() }
    public func registerObject(ofClass aClass: NSItemProviderWriting.Type, visibility: NSItemProviderRepresentationVisibility, loadHandler: @escaping @Sendable (@escaping @Sendable ((NSItemProviderWriting)?, (any Error)?) -> Void) -> Progress?) { fatalError() }
    public var registeredTypeIdentifiers: [String] { get { fatalError() } }
    public func registeredTypeIdentifiers(fileOptions: NSItemProviderFileOptions) -> [String] { fatalError() }
}

public extension NSItemProviderFileOptions {
    public static var openInPlace: NSItemProviderFileOptions { fatalError() }
}

public extension NSKeyValueChangeKey {
    public static var indexesKey: NSKeyValueChangeKey { fatalError() }
    public static var kindKey: NSKeyValueChangeKey { fatalError() }
    public static var newKey: NSKeyValueChangeKey { fatalError() }
    public static var notificationIsPriorKey: NSKeyValueChangeKey { fatalError() }
    public static var oldKey: NSKeyValueChangeKey { fatalError() }
}

public extension NSKeyValueObservation {
    public func invalidate() { fatalError() }
}

public extension NSKeyValueObservedChange {
    public var indexes: IndexSet? { fatalError() }
    public var isPrior: Bool { fatalError() }
}

public extension NSKeyValueObservingOptions {
    public static var initial: NSKeyValueObservingOptions { fatalError() }
    public static var new: NSKeyValueObservingOptions { fatalError() }
    public static var old: NSKeyValueObservingOptions { fatalError() }
    public static var prior: NSKeyValueObservingOptions { fatalError() }
}

public extension NSKeyValueOperator {
    public static var averageKeyValueOperator: NSKeyValueOperator { fatalError() }
    public static var countKeyValueOperator: NSKeyValueOperator { fatalError() }
    public static var distinctUnionOfArraysKeyValueOperator: NSKeyValueOperator { fatalError() }
    public static var distinctUnionOfObjectsKeyValueOperator: NSKeyValueOperator { fatalError() }
    public static var distinctUnionOfSetsKeyValueOperator: NSKeyValueOperator { fatalError() }
    public static var maximumKeyValueOperator: NSKeyValueOperator { fatalError() }
    public static var minimumKeyValueOperator: NSKeyValueOperator { fatalError() }
    public static var sumKeyValueOperator: NSKeyValueOperator { fatalError() }
    public static var unionOfArraysKeyValueOperator: NSKeyValueOperator { fatalError() }
    public static var unionOfObjectsKeyValueOperator: NSKeyValueOperator { fatalError() }
    public static var unionOfSetsKeyValueOperator: NSKeyValueOperator { fatalError() }
}

public extension NSKeyValueSharedObservers {
    public func addSharedObserver(_ observer: NSObject, forKey key: String, options: NSKeyValueObservingOptions, context: UnsafeMutableRawPointer?) { fatalError() }
    public convenience init(observableClass: AnyClass) { fatalError() }
    public func snapshot() -> NSKeyValueSharedObserversSnapshot { fatalError() }
}

public extension NSKeyedArchiver {
    public class func archiveRootObject(_ rootObject: Any, toFile path: String) -> Bool { fatalError() }
    public func className(for cls: AnyClass) -> String? { fatalError() }
    // UNPARSED var: unowned(unsafe) var delegate: (NSKeyedArchiverDelegate)? { get set }
    public func encodeBytes(_ bytes: UnsafePointer<UInt8>?, length: Int, forKey key: String) { fatalError() }
    public func encodeConditionalObject(_ object: Any?, forKey key: String) { fatalError() }
    public var encodedData: Data { get { fatalError() } }
    public convenience init(forWritingWithMutableData data: NSMutableData) { fatalError() }
    public convenience init(requiringSecureCoding requiresSecureCoding: Bool) { fatalError() }
    public var outputFormat: PropertyListSerialization.PropertyListFormat { get { fatalError() } set { fatalError() } }
    public func setClassName(_ codedName: String?, for cls: AnyClass) { fatalError() }
}

public extension NSKeyedArchiverDelegate {
    public func archiver(_ archiver: NSKeyedArchiver, willReplace object: Any?, with newObject: Any?) { fatalError() }
}

public extension NSKeyedUnarchiver {
    public func decodeBool(forKey key: String) -> Bool { fatalError() }
    public func decodeBytes(forKey key: String, returnedLength lengthp: UnsafeMutablePointer<Int>?) -> UnsafePointer<UInt8>? { fatalError() }
    public func decodeDouble(forKey key: String) -> Double { fatalError() }
    public func decodeFloat(forKey key: String) -> Float { fatalError() }
    public func decodeInt32(forKey key: String) -> Int32 { fatalError() }
    public func decodeInt64(forKey key: String) -> Int64 { fatalError() }
    public var decodingFailurePolicy: NSCoder.DecodingFailurePolicy { get { fatalError() } set { fatalError() } }
    // UNPARSED var: unowned(unsafe) var delegate: (NSKeyedUnarchiverDelegate)? { get set }
    public func finishDecoding() { fatalError() }
    public convenience init(forReadingFrom data: Data) throws { fatalError() }
    public convenience init(forReadingFromData data: Data) throws { fatalError() }
    public func setClass(_ cls: AnyClass?, forClassName codedName: String) { fatalError() }
    public class func unarchiveObject(withFile path: String) -> Any? { fatalError() }
    public class func unarchivedObject(ofClasses classes: Set<AnyHashable>, from data: Data) throws -> Any { fatalError() }
}

public extension NSKeyedUnarchiverDelegate {
    public func unarchiver(_ unarchiver: NSKeyedUnarchiver, willReplace object: Any, with newObject: Any) { fatalError() }
    public func unarchiverWillFinish(_ unarchiver: NSKeyedUnarchiver) { fatalError() }
}

public extension NSLinguisticTag {
    public static var adjective: NSLinguisticTag { fatalError() }
    public static var adverb: NSLinguisticTag { fatalError() }
    public static var classifier: NSLinguisticTag { fatalError() }
    public static var closeParenthesis: NSLinguisticTag { fatalError() }
    public static var closeQuote: NSLinguisticTag { fatalError() }
    public static var conjunction: NSLinguisticTag { fatalError() }
    public static var dash: NSLinguisticTag { fatalError() }
    public static var determiner: NSLinguisticTag { fatalError() }
    public static var idiom: NSLinguisticTag { fatalError() }
    public static var interjection: NSLinguisticTag { fatalError() }
    public static var noun: NSLinguisticTag { fatalError() }
    public static var number: NSLinguisticTag { fatalError() }
    public static var openParenthesis: NSLinguisticTag { fatalError() }
    public static var openQuote: NSLinguisticTag { fatalError() }
    public static var organizationName: NSLinguisticTag { fatalError() }
    public static var other: NSLinguisticTag { fatalError() }
    public static var otherPunctuation: NSLinguisticTag { fatalError() }
    public static var otherWhitespace: NSLinguisticTag { fatalError() }
    public static var otherWord: NSLinguisticTag { fatalError() }
    public static var paragraphBreak: NSLinguisticTag { fatalError() }
    public static var particle: NSLinguisticTag { fatalError() }
    public static var personalName: NSLinguisticTag { fatalError() }
    public static var placeName: NSLinguisticTag { fatalError() }
    public static var preposition: NSLinguisticTag { fatalError() }
    public static var pronoun: NSLinguisticTag { fatalError() }
    public static var punctuation: NSLinguisticTag { fatalError() }
    public static var sentenceTerminator: NSLinguisticTag { fatalError() }
    public static var verb: NSLinguisticTag { fatalError() }
    public static var whitespace: NSLinguisticTag { fatalError() }
    public static var word: NSLinguisticTag { fatalError() }
    public static var wordJoiner: NSLinguisticTag { fatalError() }
}

public extension NSLinguisticTagScheme {
    public static var language: NSLinguisticTagScheme { fatalError() }
    public static var lemma: NSLinguisticTagScheme { fatalError() }
    public static var lexicalClass: NSLinguisticTagScheme { fatalError() }
    public static var nameType: NSLinguisticTagScheme { fatalError() }
    public static var nameTypeOrLexicalClass: NSLinguisticTagScheme { fatalError() }
    public static var script: NSLinguisticTagScheme { fatalError() }
    public static var tokenType: NSLinguisticTagScheme { fatalError() }
}

public extension NSLinguisticTagger {
    public class func availableTagSchemes(for unit: NSLinguisticTaggerUnit, language: String) -> [NSLinguisticTagScheme] { fatalError() }
    public class func availableTagSchemes(forLanguage language: String) -> [NSLinguisticTagScheme] { fatalError() }
    public var dominantLanguage: String? { get { fatalError() } }
    public class func dominantLanguage(for string: String) -> String? { fatalError() }
    public class func enumerateTags(for string: String, range: NSRange, unit: NSLinguisticTaggerUnit, scheme: NSLinguisticTagScheme, options: NSLinguisticTagger.Options, orthography: NSOrthography?, using block: (NSLinguisticTag?, NSRange, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func enumerateTags(in range: NSRange, scheme tagScheme: NSLinguisticTagScheme, options opts: NSLinguisticTagger.Options, using block: (NSLinguisticTag?, NSRange, NSRange, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func enumerateTags(in range: NSRange, unit: NSLinguisticTaggerUnit, scheme: NSLinguisticTagScheme, options: NSLinguisticTagger.Options, using block: (NSLinguisticTag?, NSRange, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public convenience init(tagSchemes: [NSLinguisticTagScheme], options opts: Int) { fatalError() }
    public func sentenceRange(for range: NSRange) -> NSRange { fatalError() }
    public func setOrthography(_ orthography: NSOrthography?, range: NSRange) { fatalError() }
    public var string: String? { get { fatalError() } set { fatalError() } }
    public func stringEdited(in newRange: NSRange, changeInLength delta: Int) { fatalError() }
    public var tagSchemes: [NSLinguisticTagScheme] { get { fatalError() } }
    public class func tags(for string: String, range: NSRange, unit: NSLinguisticTaggerUnit, scheme: NSLinguisticTagScheme, options: NSLinguisticTagger.Options, orthography: NSOrthography?, tokenRanges: AutoreleasingUnsafeMutablePointer<NSArray?>?) -> [NSLinguisticTag] { fatalError() }
    public func tags(in range: NSRange, scheme tagScheme: String, options opts: NSLinguisticTagger.Options, tokenRanges: AutoreleasingUnsafeMutablePointer<NSArray?>?) -> [String] { fatalError() }
    public func tags(in range: NSRange, unit: NSLinguisticTaggerUnit, scheme: NSLinguisticTagScheme, options: NSLinguisticTagger.Options, tokenRanges: AutoreleasingUnsafeMutablePointer<NSArray?>?) -> [NSLinguisticTag] { fatalError() }
    public func tokenRange(at charIndex: Int, unit: NSLinguisticTaggerUnit) -> NSRange { fatalError() }
}

public extension NSLinguisticTagger.Options {
    public static var joinNames: NSLinguisticTagger.Options { fatalError() }
    public static var omitOther: NSLinguisticTagger.Options { fatalError() }
    public static var omitPunctuation: NSLinguisticTagger.Options { fatalError() }
    public static var omitWhitespace: NSLinguisticTagger.Options { fatalError() }
    public static var omitWords: NSLinguisticTagger.Options { fatalError() }
}

public extension NSLocale {
    public var alternateQuotationBeginDelimiter: String { get { fatalError() } }
    public var alternateQuotationEndDelimiter: String { get { fatalError() } }
    public class var autoupdatingCurrent: Locale { fatalError() }
    public var calendarIdentifier: String { get { fatalError() } }
    public class func canonicalLanguageIdentifier(from string: String) -> String { fatalError() }
    public class func canonicalLocaleIdentifier(from string: String) -> String { fatalError() }
    public class func characterDirection(forLanguage isoLangCode: String) -> NSLocale.LanguageDirection { fatalError() }
    public var collationIdentifier: String? { get { fatalError() } }
    public var collatorIdentifier: String { get { fatalError() } }
    public class var commonISOCurrencyCodes: [String] { fatalError() }
    public class func components(fromLocaleIdentifier string: String) -> [String : String] { fatalError() }
    public var countryCode: String? { get { fatalError() } }
    public var currencyCode: String? { get { fatalError() } }
    public var currencySymbol: String { get { fatalError() } }
    public class var currentLocaleDidChangeNotification: NSNotification.Name { fatalError() }
    public var decimalSeparator: String { get { fatalError() } }
    public var exemplarCharacterSet: CharacterSet { get { fatalError() } }
    public var groupingSeparator: String { get { fatalError() } }
    public class var isoCountryCodes: [String] { fatalError() }
    public class var isoCurrencyCodes: [String] { fatalError() }
    public class var isoLanguageCodes: [String] { fatalError() }
    public var languageIdentifier: String { get { fatalError() } }
    public class func lineDirection(forLanguage isoLangCode: String) -> NSLocale.LanguageDirection { fatalError() }
    public class func localeIdentifier(fromComponents dict: [String : String]) -> String { fatalError() }
    public class func localeIdentifier(fromWindowsLocaleCode lcid: UInt32) -> String? { fatalError() }
    public func localizedString(forCalendarIdentifier calendarIdentifier: String) -> String? { fatalError() }
    public func localizedString(forCollationIdentifier collationIdentifier: String) -> String? { fatalError() }
    public func localizedString(forCollatorIdentifier collatorIdentifier: String) -> String? { fatalError() }
    public func localizedString(forCountryCode countryCode: String) -> String? { fatalError() }
    public func localizedString(forCurrencyCode currencyCode: String) -> String? { fatalError() }
    public func localizedString(forLanguageCode languageCode: String) -> String? { fatalError() }
    public func localizedString(forLocaleIdentifier localeIdentifier: String) -> String { fatalError() }
    public func localizedString(forScriptCode scriptCode: String) -> String? { fatalError() }
    public func localizedString(forVariantCode variantCode: String) -> String? { fatalError() }
    public func object(forKey key: NSLocale.Key) -> Any? { fatalError() }
    public var quotationBeginDelimiter: String { get { fatalError() } }
    public var quotationEndDelimiter: String { get { fatalError() } }
    public var scriptCode: String? { get { fatalError() } }
    public class var system: Locale { fatalError() }
    public var usesMetricSystem: Bool { get { fatalError() } }
    public var variantCode: String? { get { fatalError() } }
    public class func windowsLocaleCode(fromLocaleIdentifier localeIdentifier: String) -> UInt32 { fatalError() }
}

public extension NSLocale.Key {
    public static var alternateQuotationBeginDelimiterKey: NSLocale.Key { fatalError() }
    public static var alternateQuotationEndDelimiterKey: NSLocale.Key { fatalError() }
    public static var calendar: NSLocale.Key { fatalError() }
    public static var collationIdentifier: NSLocale.Key { fatalError() }
    public static var collatorIdentifier: NSLocale.Key { fatalError() }
    public static var countryCode: NSLocale.Key { fatalError() }
    public static var currencyCode: NSLocale.Key { fatalError() }
    public static var currencySymbol: NSLocale.Key { fatalError() }
    public static var decimalSeparator: NSLocale.Key { fatalError() }
    public static var exemplarCharacterSet: NSLocale.Key { fatalError() }
    public static var groupingSeparator: NSLocale.Key { fatalError() }
    public static var identifier: NSLocale.Key { fatalError() }
    public static var languageCode: NSLocale.Key { fatalError() }
    public static var measurementSystem: NSLocale.Key { fatalError() }
    public static var quotationBeginDelimiterKey: NSLocale.Key { fatalError() }
    public static var quotationEndDelimiterKey: NSLocale.Key { fatalError() }
    public static var scriptCode: NSLocale.Key { fatalError() }
    public static var usesMetricSystem: NSLocale.Key { fatalError() }
    public static var variantCode: NSLocale.Key { fatalError() }
}

public extension NSLock {
    public func lock(before limit: Date) -> Bool { fatalError() }
    public func withLock<R>(_ body: () throws -> R) rethrows -> R { fatalError() }
}

public extension NSLogicalTest {
    public convenience init(andTestWith subTests: [NSSpecifierTest]) { fatalError() }
    public convenience init(andTestWithTests subTests: [NSSpecifierTest]) { fatalError() }
    public convenience init(notTestWith subTest: NSScriptWhoseTest) { fatalError() }
    public convenience init(notTestWithTest subTest: NSScriptWhoseTest) { fatalError() }
    public convenience init(orTestWith subTests: [NSSpecifierTest]) { fatalError() }
    public convenience init(orTestWithTests subTests: [NSSpecifierTest]) { fatalError() }
}

public extension NSMachPort {
    public func delegate() -> (NSMachPortDelegate)? { fatalError() }
    public convenience init(machPort: UInt32, options f: NSMachPort.Options) { fatalError() }
    public class func port(withMachPort machPort: UInt32) -> Port { fatalError() }
    public class func port(withMachPort machPort: UInt32, options f: NSMachPort.Options) -> Port { fatalError() }
    public func remove(from runLoop: RunLoop, forMode mode: RunLoop.Mode) { fatalError() }
    public func schedule(in runLoop: RunLoop, forMode mode: RunLoop.Mode) { fatalError() }
    public func setDelegate(_ anObject: (NSMachPortDelegate)?) { fatalError() }
}

public extension NSMachPort.Options {
    public static var deallocateReceiveRight: NSMachPort.Options { fatalError() }
    public static var deallocateSendRight: NSMachPort.Options { fatalError() }
}

public extension NSMapTable {
    public var count: Int { get { fatalError() } }
    public func dictionaryRepresentation() -> [AnyHashable : ObjectType] { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(keyOptions: NSPointerFunctions.Options, valueOptions: NSPointerFunctions.Options) { fatalError() }
    public convenience init(keyOptions: NSPointerFunctions.Options, valueOptions: NSPointerFunctions.Options, capacity initialCapacity: Int) { fatalError() }
    public convenience init(keyPointerFunctions keyFunctions: NSPointerFunctions, valuePointerFunctions valueFunctions: NSPointerFunctions, capacity initialCapacity: Int) { fatalError() }
    public func keyEnumerator() -> NSEnumerator { fatalError() }
    public var keyPointerFunctions: NSPointerFunctions { get { fatalError() } }
    public func object(forKey aKey: KeyType?) -> ObjectType? { fatalError() }
    public func objectEnumerator() -> NSEnumerator? { fatalError() }
    public func removeAllObjects() { fatalError() }
    public func removeObject(forKey aKey: KeyType?) { fatalError() }
    public func setObject(_ anObject: ObjectType?, forKey aKey: KeyType?) { fatalError() }
    public class func strongToStrongObjects() -> NSMapTable<KeyType, ObjectType> { fatalError() }
    public class func strongToWeakObjects() -> NSMapTable<KeyType, ObjectType> { fatalError() }
    public var valuePointerFunctions: NSPointerFunctions { get { fatalError() } }
    public class func weakToStrongObjects() -> NSMapTable<KeyType, ObjectType> { fatalError() }
    public class func weakToWeakObjects() -> NSMapTable<KeyType, ObjectType> { fatalError() }
}

public extension NSMapTableKeyCallBacks {
    public var describe: ((NSMapTable<AnyObject, AnyObject>, UnsafeRawPointer) -> String?)? { fatalError() }
    public var hash: ((NSMapTable<AnyObject, AnyObject>, UnsafeRawPointer) -> Int)? { fatalError() }
    public init(hash: ((NSMapTable<AnyObject, AnyObject>, UnsafeRawPointer) -> Int)?, isEqual: ((NSMapTable<AnyObject, AnyObject>, UnsafeRawPointer, UnsafeRawPointer) -> ObjCBool)?, retain: ((NSMapTable<AnyObject, AnyObject>, UnsafeRawPointer) -> Void)?, release: ((NSMapTable<AnyObject, AnyObject>, UnsafeMutableRawPointer) -> Void)?, describe: ((NSMapTable<AnyObject, AnyObject>, UnsafeRawPointer) -> String?)?, notAKeyMarker: UnsafeRawPointer?) { fatalError() }
    public var isEqual: ((NSMapTable<AnyObject, AnyObject>, UnsafeRawPointer, UnsafeRawPointer) -> ObjCBool)? { fatalError() }
    public var notAKeyMarker: UnsafeRawPointer? { fatalError() }
    public var release: ((NSMapTable<AnyObject, AnyObject>, UnsafeMutableRawPointer) -> Void)? { fatalError() }
    public var retain: ((NSMapTable<AnyObject, AnyObject>, UnsafeRawPointer) -> Void)? { fatalError() }
}

public extension NSMapTableValueCallBacks {
    public var describe: ((NSMapTable<AnyObject, AnyObject>, UnsafeRawPointer) -> String?)? { fatalError() }
    public init(retain: ((NSMapTable<AnyObject, AnyObject>, UnsafeRawPointer) -> Void)?, release: ((NSMapTable<AnyObject, AnyObject>, UnsafeMutableRawPointer) -> Void)?, describe: ((NSMapTable<AnyObject, AnyObject>, UnsafeRawPointer) -> String?)?) { fatalError() }
    public var release: ((NSMapTable<AnyObject, AnyObject>, UnsafeMutableRawPointer) -> Void)? { fatalError() }
    public var retain: ((NSMapTable<AnyObject, AnyObject>, UnsafeRawPointer) -> Void)? { fatalError() }
}

public extension NSMeasurement {
    public func canBeConverted(to unit: Unit) -> Bool { fatalError() }
}

public extension NSMetadataItem {
    public var attributes: [String] { get { fatalError() } }
    public convenience init?(URL url: URL) { fatalError() }
    public convenience init?(url: URL) { fatalError() }
    public func value(forAttribute key: String) -> Any? { fatalError() }
    public func values(forAttributes keys: [String]) -> [String : Any]? { fatalError() }
}

public extension NSMetadataQuery {
    // UNPARSED var: unowned(unsafe) var delegate: (NSMetadataQueryDelegate)? { get set }
    public func disableUpdates() { fatalError() }
    public func enableUpdates() { fatalError() }
    public func enumerateResults(_ block: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func enumerateResults(options opts: NSEnumerationOptions, using block: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public var groupedResults: [NSMetadataQueryResultGroup] { get { fatalError() } }
    public var groupingAttributes: [String]? { get { fatalError() } set { fatalError() } }
    public func index(ofResult result: Any) -> Int { fatalError() }
    public var isGathering: Bool { get { fatalError() } }
    public var isStarted: Bool { get { fatalError() } }
    public var isStopped: Bool { get { fatalError() } }
    public var notificationBatchingInterval: TimeInterval { get { fatalError() } set { fatalError() } }
    public var operationQueue: OperationQueue? { get { fatalError() } set { fatalError() } }
    public var predicate: NSPredicate? { get { fatalError() } set { fatalError() } }
    public func result(at idx: Int) -> Any { fatalError() }
    public var resultCount: Int { get { fatalError() } }
    public var results: [Any] { get { fatalError() } }
    public var searchItems: [Any]? { get { fatalError() } set { fatalError() } }
    public var searchScopes: [Any] { get { fatalError() } set { fatalError() } }
    public var sortDescriptors: [NSSortDescriptor] { get { fatalError() } set { fatalError() } }
    public func start() -> Bool { fatalError() }
    public func stop() { fatalError() }
    public func value(ofAttribute attrName: String, forResultAt idx: Int) -> Any? { fatalError() }
    public var valueListAttributes: [String] { get { fatalError() } set { fatalError() } }
    public var valueLists: [String : [NSMetadataQueryAttributeValueTuple]] { get { fatalError() } }
}

public extension NSMetadataQueryAttributeValueTuple {
    public var attribute: String { get { fatalError() } }
    public var count: Int { get { fatalError() } }
    public var value: Any? { get { fatalError() } }
}

public extension NSMetadataQueryResultGroup {
    public var attribute: String { get { fatalError() } }
    public func result(at idx: Int) -> Any { fatalError() }
    public var resultCount: Int { get { fatalError() } }
    public var results: [Any] { get { fatalError() } }
    public var subgroups: [NSMetadataQueryResultGroup]? { get { fatalError() } }
    public var value: Any { get { fatalError() } }
}

public extension NSMoveCommand {
    public var keySpecifier: NSScriptObjectSpecifier { get { fatalError() } }
    public func setReceiversSpecifier(_ receiversRef: NSScriptObjectSpecifier?) { fatalError() }
}

public extension NSMutableArray {
    public func addObjects(from otherArray: [Any]) { fatalError() }
    public func exchangeObject(at idx1: Int, withObjectAt idx2: Int) { fatalError() }
    public func insert(_ objects: [Any], at indexes: IndexSet) { fatalError() }
    public func remove(_ anObject: Any) { fatalError() }
    public func remove(_ anObject: Any, in range: NSRange) { fatalError() }
    public func removeObject(at index: Int) { fatalError() }
    public func removeObject(identicalTo anObject: Any) { fatalError() }
    public func removeObject(identicalTo anObject: Any, in range: NSRange) { fatalError() }
    public func removeObjects(at indexes: IndexSet) { fatalError() }
    public func removeObjects(in range: NSRange) { fatalError() }
    public func replaceObject(at index: Int, with anObject: Any) { fatalError() }
    public func replaceObjects(at indexes: IndexSet, with objects: [Any]) { fatalError() }
    public func replaceObjects(in range: NSRange, withObjectsFrom otherArray: [Any]) { fatalError() }
    public func replaceObjects(in range: NSRange, withObjectsFrom otherArray: [Any], range otherRange: NSRange) { fatalError() }
    public func sort(_ compare: (Any, Any, UnsafeMutableRawPointer?) -> Int, context: UnsafeMutableRawPointer?) { fatalError() }
    public func sort(comparator cmptr: (Any, Any) -> ComparisonResult) { fatalError() }
    public func sort(options opts: NSSortOptions, usingComparator cmptr: (Any, Any) -> ComparisonResult) { fatalError() }
}

public extension NSMutableAttributedString {
    public func beginEditing() { fatalError() }
    public func endEditing() { fatalError() }
    public func insert(_ attrString: NSAttributedString, at loc: Int) { fatalError() }
    public var mutableString: NSMutableString { get { fatalError() } }
    public func setAttributedString(_ attrString: NSAttributedString) { fatalError() }
}

public extension NSMutableCharacterSet {
    public func addCharacters(in aString: String) { fatalError() }
    public class func alphanumeric() -> NSMutableCharacterSet { fatalError() }
    public class func capitalizedLetter() -> NSMutableCharacterSet { fatalError() }
    public class func control() -> NSMutableCharacterSet { fatalError() }
    public class func decimalDigit() -> NSMutableCharacterSet { fatalError() }
    public class func decomposable() -> NSMutableCharacterSet { fatalError() }
    public func formIntersection(with otherSet: CharacterSet) { fatalError() }
    public func formUnion(with otherSet: CharacterSet) { fatalError() }
    public class func illegal() -> NSMutableCharacterSet { fatalError() }
    public convenience init(bitmapRepresentation data: Data) { fatalError() }
    public convenience init(charactersIn aString: String) { fatalError() }
    public convenience init?(contentsOfFile fName: String) { fatalError() }
    public convenience init(range aRange: NSRange) { fatalError() }
    public func invert() { fatalError() }
    public class func letter() -> NSMutableCharacterSet { fatalError() }
    public class func lowercaseLetter() -> NSMutableCharacterSet { fatalError() }
    public class func newline() -> NSMutableCharacterSet { fatalError() }
    public class func nonBase() -> NSMutableCharacterSet { fatalError() }
    public class func punctuation() -> NSMutableCharacterSet { fatalError() }
    public func removeCharacters(in aString: String) { fatalError() }
    public class func symbol() -> NSMutableCharacterSet { fatalError() }
    public class func uppercaseLetter() -> NSMutableCharacterSet { fatalError() }
    public class func whitespace() -> NSMutableCharacterSet { fatalError() }
    public class func whitespaceAndNewline() -> NSMutableCharacterSet { fatalError() }
}

public extension NSMutableData {
    public func append(_ other: Data) { fatalError() }
    public func append(_ bytes: UnsafeRawPointer, length: Int) { fatalError() }
    public func compress(using algorithm: NSData.CompressionAlgorithm) throws { fatalError() }
    public func decompress(using algorithm: NSData.CompressionAlgorithm) throws { fatalError() }
    public func increaseLength(by extraLength: Int) { fatalError() }
    public var mutableBytes: UnsafeMutableRawPointer { get { fatalError() } }
    public func replaceBytes(in range: NSRange, withBytes bytes: UnsafeRawPointer) { fatalError() }
    public func replaceBytes(in range: NSRange, withBytes replacementBytes: UnsafeRawPointer?, length replacementLength: Int) { fatalError() }
    public func resetBytes(in range: NSRange) { fatalError() }
}

public extension NSMutableDictionary {
    public func addEntries(from otherDictionary: [AnyHashable : Any]) { fatalError() }
    public func removeObjects(forKeys keyArray: [Any]) { fatalError() }
    public func setValue(_ value: Any?, forKey key: String) { fatalError() }
}

public extension NSMutableIndexSet {
    public func add(in range: NSRange) { fatalError() }
    public func remove(in range: NSRange) { fatalError() }
    public func shiftIndexesStarting(at index: Int, by delta: Int) { fatalError() }
}

public extension NSMutableOrderedSet {
    public func add(_ objects: UnsafePointer<AnyObject>?, count: Int) { fatalError() }
    public func addObjects(from array: [Any]) { fatalError() }
    public func exchangeObject(at idx1: Int, withObjectAt idx2: Int) { fatalError() }
    public func intersect(_ other: NSOrderedSet) { fatalError() }
    public func intersectSet(_ other: Set<AnyHashable>) { fatalError() }
    public func minus(_ other: NSOrderedSet) { fatalError() }
    public func minusSet(_ other: Set<AnyHashable>) { fatalError() }
    public func moveObjects(at indexes: IndexSet, to idx: Int) { fatalError() }
    public func removeObject(at idx: Int) { fatalError() }
    public func removeObjects(at indexes: IndexSet) { fatalError() }
    public func removeObjects(in array: [Any]) { fatalError() }
    public func replaceObject(at idx: Int, with object: Any) { fatalError() }
    public func replaceObjects(at indexes: IndexSet, with objects: [Any]) { fatalError() }
    public func replaceObjects(in range: NSRange, with objects: UnsafePointer<AnyObject>?, count: Int) { fatalError() }
    public func setObject(_ obj: Any, at idx: Int) { fatalError() }
    public func sort(comparator cmptr: (Any, Any) -> ComparisonResult) { fatalError() }
    public func sort(options opts: NSSortOptions, usingComparator cmptr: (Any, Any) -> ComparisonResult) { fatalError() }
    public func sort(using sortDescriptors: [NSSortDescriptor]) { fatalError() }
    public func sortRange(_ range: NSRange, options opts: NSSortOptions, usingComparator cmptr: (Any, Any) -> ComparisonResult) { fatalError() }
    public func union(_ other: NSOrderedSet) { fatalError() }
    public func unionSet(_ other: Set<AnyHashable>) { fatalError() }
}

public extension NSMutableSet {
    public func addObjects(from array: [Any]) { fatalError() }
    public func intersect(_ otherSet: Set<AnyHashable>) { fatalError() }
    public func minus(_ otherSet: Set<AnyHashable>) { fatalError() }
    public func remove(_ object: Any) { fatalError() }
    public func union(_ otherSet: Set<AnyHashable>) { fatalError() }
}

public extension NSMutableString {
    public func appendFormat(_ format: NSString, _ args: any CVarArg...) { fatalError() }
    public func deleteCharacters(in range: NSRange) { fatalError() }
    public func insert(_ aString: String, at loc: Int) { fatalError() }
    public func replaceCharacters(in range: NSRange, with aString: String) { fatalError() }
}

public extension NSNameSpecifier {
    public convenience init?(coder inCoder: NSCoder) { fatalError() }
    public convenience init(containerClassDescription classDesc: NSScriptClassDescription, containerSpecifier container: NSScriptObjectSpecifier?, key property: String, name: String) { fatalError() }
    public var name: String { get { fatalError() } set { fatalError() } }
}

public extension NSNotification {
    public convenience init(name aName: NSNotification.Name, object anObject: Any?) { fatalError() }
}

public extension NSNotification.Name {
    public static var NSAppleEventManagerWillProcessFirstEvent: NSNotification.Name { fatalError() }
    public static var NSCalendarDayChanged: NSNotification.Name { fatalError() }
    public static var NSClassDescriptionNeededForClass: NSNotification.Name { fatalError() }
    public static var NSDidBecomeSingleThreaded: NSNotification.Name { fatalError() }
    public static var NSFileHandleConnectionAccepted: NSNotification.Name { fatalError() }
    public static var NSFileHandleDataAvailable: NSNotification.Name { fatalError() }
    public static var NSFileHandleReadToEndOfFileCompletion: NSNotification.Name { fatalError() }
    public static var NSHTTPCookieManagerAcceptPolicyChanged: NSNotification.Name { fatalError() }
    public static var NSHTTPCookieManagerCookiesChanged: NSNotification.Name { fatalError() }
    public static var NSMetadataQueryDidFinishGathering: NSNotification.Name { fatalError() }
    public static var NSMetadataQueryDidStartGathering: NSNotification.Name { fatalError() }
    public static var NSMetadataQueryDidUpdate: NSNotification.Name { fatalError() }
    public static var NSMetadataQueryGatheringProgress: NSNotification.Name { fatalError() }
    public static var NSProcessInfoPowerStateDidChange: NSNotification.Name { fatalError() }
    public static var NSSystemClockDidChange: NSNotification.Name { fatalError() }
    public static var NSSystemTimeZoneDidChange: NSNotification.Name { fatalError() }
    public static var NSThreadWillExit: NSNotification.Name { fatalError() }
    public static var NSURLCredentialStorageChanged: NSNotification.Name { fatalError() }
    public static var NSUbiquityIdentityDidChange: NSNotification.Name { fatalError() }
    public static var NSUndoManagerCheckpoint: NSNotification.Name { fatalError() }
    public static var NSUndoManagerDidCloseUndoGroup: NSNotification.Name { fatalError() }
    public static var NSUndoManagerDidOpenUndoGroup: NSNotification.Name { fatalError() }
    public static var NSUndoManagerDidRedoChange: NSNotification.Name { fatalError() }
    public static var NSUndoManagerDidUndoChange: NSNotification.Name { fatalError() }
    public static var NSUndoManagerWillCloseUndoGroup: NSNotification.Name { fatalError() }
    public static var NSUndoManagerWillRedoChange: NSNotification.Name { fatalError() }
    public static var NSUndoManagerWillUndoChange: NSNotification.Name { fatalError() }
    public static var NSWillBecomeMultiThreaded: NSNotification.Name { fatalError() }
}

public extension NSNumber {
    public convenience init(char value: CChar) { fatalError() }
    public convenience init(float value: Float) { fatalError() }
    public convenience init(int value: Int32) { fatalError() }
    public convenience init(integer value: Int) { fatalError() }
    public convenience init(longLong value: Int64) { fatalError() }
    public convenience init(short value: Int16) { fatalError() }
    public convenience init(unsignedChar value: UInt8) { fatalError() }
    public convenience init(unsignedInt value: UInt32) { fatalError() }
    public convenience init(unsignedInteger value: UInt) { fatalError() }
    public convenience init(unsignedLongLong value: UInt64) { fatalError() }
    public convenience init(unsignedShort value: UInt16) { fatalError() }
    public convenience init(value: UInt) { fatalError() }
    public var int16Value: Int16 { get { fatalError() } }
    public var int32Value: Int32 { get { fatalError() } }
    public var int64Value: Int64 { get { fatalError() } }
    public var int8Value: CChar { get { fatalError() } }
    public func isEqual(to number: NSNumber) -> Bool { fatalError() }
    public var uint16Value: UInt16 { get { fatalError() } }
    public var uint32Value: UInt32 { get { fatalError() } }
    public var uint64Value: UInt64 { get { fatalError() } }
    public var uint8Value: UInt8 { get { fatalError() } }
    public var uintValue: UInt { get { fatalError() } }
}

public extension NSOrderedCollectionChange {
    public var associatedIndex: Int { get { fatalError() } }
    public var changeType: NSCollectionChangeType { get { fatalError() } }
    public var index: Int { get { fatalError() } }
    public convenience init(object anObject: Any?, type: NSCollectionChangeType, index: Int) { fatalError() }
    public convenience init(object anObject: Any?, type: NSCollectionChangeType, index: Int, associatedIndex: Int) { fatalError() }
    public var object: Any? { get { fatalError() } }
}

public extension NSOrderedCollectionDifference {
    public var hasChanges: Bool { get { fatalError() } }
    public convenience init(changes: [NSOrderedCollectionChange]) { fatalError() }
    public convenience init(insert inserts: IndexSet, insertedObjects: [Any]?, remove removes: IndexSet, removedObjects: [Any]?) { fatalError() }
    public convenience init(insert inserts: IndexSet, insertedObjects: [Any]?, remove removes: IndexSet, removedObjects: [Any]?, additionalChanges changes: [NSOrderedCollectionChange]) { fatalError() }
    public convenience init(insertIndexes inserts: IndexSet, insertedObjects: [Any]?, removeIndexes removes: IndexSet, removedObjects: [Any]?) { fatalError() }
    public convenience init(insertIndexes inserts: IndexSet, insertedObjects: [Any]?, removeIndexes removes: IndexSet, removedObjects: [Any]?, additionalChanges changes: [NSOrderedCollectionChange]) { fatalError() }
    public var insertions: [NSOrderedCollectionChange] { get { fatalError() } }
    public func inverse() -> Self { fatalError() }
    public var removals: [NSOrderedCollectionChange] { get { fatalError() } }
    public func transformingChanges(_ block: (NSOrderedCollectionChange) -> NSOrderedCollectionChange) -> CollectionDifference<Any> { fatalError() }
}

public extension NSOrderedCollectionDifferenceCalculationOptions {
    public static var inferMoves: NSOrderedCollectionDifferenceCalculationOptions { fatalError() }
    public static var omitInsertedObjects: NSOrderedCollectionDifferenceCalculationOptions { fatalError() }
    public static var omitRemovedObjects: NSOrderedCollectionDifferenceCalculationOptions { fatalError() }
}

public extension NSOrderedSet {
    public func enumerateObjects(_ block: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func enumerateObjects(at s: IndexSet, options opts: NSEnumerationOptions, using block: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func enumerateObjects(options opts: NSEnumerationOptions, using block: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func filtered(using p: NSPredicate) -> NSOrderedSet { fatalError() }
    public func indexes(ofObjectsAt s: IndexSet, options opts: NSEnumerationOptions, passingTest predicate: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> IndexSet { fatalError() }
    public func indexes(ofObjectsPassingTest predicate: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> IndexSet { fatalError() }
    public func indexes(options opts: NSEnumerationOptions, ofObjectsPassingTest predicate: (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> IndexSet { fatalError() }
    public func intersects(_ other: NSOrderedSet) -> Bool { fatalError() }
    public func intersectsSet(_ set: Set<AnyHashable>) -> Bool { fatalError() }
    public func isEqual(to other: NSOrderedSet) -> Bool { fatalError() }
    public func isSubset(of set: Set<AnyHashable>) -> Bool { fatalError() }
    public func objectEnumerator() -> NSEnumerator { fatalError() }
    public func objects(at indexes: IndexSet) -> [Any] { fatalError() }
    public func reverseObjectEnumerator() -> NSEnumerator { fatalError() }
    public func setValue(_ value: Any?, forKey key: String) { fatalError() }
    public func sortedArray(comparator cmptr: (Any, Any) -> ComparisonResult) -> [Any] { fatalError() }
    public func sortedArray(options opts: NSSortOptions, usingComparator cmptr: (Any, Any) -> ComparisonResult) -> [Any] { fatalError() }
    public func sortedArray(using sortDescriptors: [NSSortDescriptor]) -> [Any] { fatalError() }
    public func value(forKey key: String) -> Any { fatalError() }
}

public extension NSOrthography {
    public var allLanguages: [String] { get { fatalError() } }
    public var allScripts: [String] { get { fatalError() } }
    public class func defaultOrthography(forLanguage language: String) -> Self { fatalError() }
    public var dominantLanguage: String { get { fatalError() } }
    public func dominantLanguage(forScript script: String) -> String? { fatalError() }
    public var dominantScript: String { get { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(dominantScript script: String, languageMap map: [String : [String]]) { fatalError() }
    public var languageMap: [String : [String]] { get { fatalError() } }
    public func languages(forScript script: String) -> [String]? { fatalError() }
}

public extension NSPersonNameComponents {
    public var familyName: String? { get { fatalError() } set { fatalError() } }
    public var givenName: String? { get { fatalError() } set { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public var middleName: String? { get { fatalError() } set { fatalError() } }
    public var namePrefix: String? { get { fatalError() } set { fatalError() } }
    public var nameSuffix: String? { get { fatalError() } set { fatalError() } }
    public var nickname: String? { get { fatalError() } set { fatalError() } }
    public var phoneticRepresentation: PersonNameComponents? { get { fatalError() } set { fatalError() } }
}

public extension NSPointerArray {
    public func addPointer(_ pointer: UnsafeMutableRawPointer?) { fatalError() }
    public var allObjects: [Any] { get { fatalError() } }
    public func compact() { fatalError() }
    public var count: Int { get { fatalError() } set { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(options: NSPointerFunctions.Options) { fatalError() }
    public convenience init(pointerFunctions functions: NSPointerFunctions) { fatalError() }
    public func insertPointer(_ item: UnsafeMutableRawPointer?, at index: Int) { fatalError() }
    public func pointer(at index: Int) -> UnsafeMutableRawPointer? { fatalError() }
    public var pointerFunctions: NSPointerFunctions { get { fatalError() } }
    public func removePointer(at index: Int) { fatalError() }
    public func replacePointer(at index: Int, withPointer item: UnsafeMutableRawPointer?) { fatalError() }
    public class func strongObjects() -> NSPointerArray { fatalError() }
    public class func weakObjects() -> NSPointerArray { fatalError() }
}

public extension NSPointerFunctions {
    public var acquireFunction: ((UnsafeRawPointer, ((UnsafeRawPointer) -> Int)?, ObjCBool) -> UnsafeMutableRawPointer)? { get { fatalError() } set { fatalError() } }
    public var descriptionFunction: ((UnsafeRawPointer) -> String?)? { get { fatalError() } set { fatalError() } }
    public var hashFunction: ((UnsafeRawPointer, ((UnsafeRawPointer) -> Int)?) -> Int)? { get { fatalError() } set { fatalError() } }
    public convenience init(options: NSPointerFunctions.Options) { fatalError() }
    public var isEqualFunction: ((UnsafeRawPointer, UnsafeRawPointer, ((UnsafeRawPointer) -> Int)?) -> ObjCBool)? { get { fatalError() } set { fatalError() } }
    public var relinquishFunction: ((UnsafeRawPointer, ((UnsafeRawPointer) -> Int)?) -> Void)? { get { fatalError() } set { fatalError() } }
    public var sizeFunction: ((UnsafeRawPointer) -> Int)? { get { fatalError() } set { fatalError() } }
    public var usesStrongWriteBarrier: Bool { get { fatalError() } set { fatalError() } }
    public var usesWeakReadAndWriteBarriers: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSPointerFunctions.Options {
    public static var cStringPersonality: NSPointerFunctions.Options { fatalError() }
    public static var copyIn: NSPointerFunctions.Options { fatalError() }
    public static var integerPersonality: NSPointerFunctions.Options { fatalError() }
    public static var machVirtualMemory: NSPointerFunctions.Options { fatalError() }
    public static var mallocMemory: NSPointerFunctions.Options { fatalError() }
    public static var objectPersonality: NSPointerFunctions.Options { fatalError() }
    public static var objectPointerPersonality: NSPointerFunctions.Options { fatalError() }
    public static var opaqueMemory: NSPointerFunctions.Options { fatalError() }
    public static var opaquePersonality: NSPointerFunctions.Options { fatalError() }
    public static var strongMemory: NSPointerFunctions.Options { fatalError() }
    public static var structPersonality: NSPointerFunctions.Options { fatalError() }
    public static var weakMemory: NSPointerFunctions.Options { fatalError() }
}

public extension NSPositionalSpecifier {
    public func evaluate() { fatalError() }
    public convenience init(position: NSPositionalSpecifier.InsertionPosition, objectSpecifier specifier: NSScriptObjectSpecifier) { fatalError() }
    public var insertionContainer: Any? { get { fatalError() } }
    public var insertionIndex: Int { get { fatalError() } }
    public var insertionKey: String? { get { fatalError() } }
    public var insertionReplaces: Bool { get { fatalError() } }
    public var objectSpecifier: NSScriptObjectSpecifier { get { fatalError() } }
    public var position: NSPositionalSpecifier.InsertionPosition { get { fatalError() } }
    public func setInsertionClassDescription(_ classDescription: NSScriptClassDescription) { fatalError() }
}

public extension NSPredicate {
    public func allowEvaluation() { fatalError() }
    public func evaluate(with object: Any?, substitutionVariables bindings: [String : Any]?) -> Bool { fatalError() }
    public convenience init?<Input>(_ predicate: Predicate<Input>) where Input : NSObject { fatalError() }
    public convenience init(block: @escaping (Any?, [String : Any]?) -> Bool) { fatalError() }
    public convenience init(format predicateFormat: String, _ args: any CVarArg...) { fatalError() }
    public convenience init(format predicateFormat: String, argumentArray arguments: [Any]?) { fatalError() }
    public convenience init(format predicateFormat: String, arguments argList: CVaListPointer) { fatalError() }
    public convenience init?(fromMetadataQueryString queryString: String) { fatalError() }
    public convenience init(value: Bool) { fatalError() }
    public func withSubstitutionVariables(_ variables: [String : Any]) -> Self { fatalError() }
}

public extension NSProtocolChecker {
    public var target: NSObject? { get { fatalError() } }
}

public extension NSProxy {
    public var debugDescription: String { get { fatalError() } }
}

public extension NSQuitCommand {
    public var saveOptions: NSSaveOptions { get { fatalError() } }
}

public extension NSRangeSpecifier {
    public var endSpecifier: NSScriptObjectSpecifier? { get { fatalError() } set { fatalError() } }
    public convenience init?(coder inCoder: NSCoder) { fatalError() }
    public convenience init(containerClassDescription classDesc: NSScriptClassDescription, containerSpecifier container: NSScriptObjectSpecifier?, key property: String, start startSpec: NSScriptObjectSpecifier?, end endSpec: NSScriptObjectSpecifier?) { fatalError() }
    public convenience init(containerClassDescription classDesc: NSScriptClassDescription, containerSpecifier container: NSScriptObjectSpecifier?, key property: String, startSpecifier startSpec: NSScriptObjectSpecifier?, endSpecifier endSpec: NSScriptObjectSpecifier?) { fatalError() }
    public var startSpecifier: NSScriptObjectSpecifier? { get { fatalError() } set { fatalError() } }
}

public extension NSRecursiveLock {
    public func lock(before limit: Date) -> Bool { fatalError() }
    public func withLock<R>(_ body: () throws -> R) rethrows -> R { fatalError() }
}

public extension NSRegularExpression {
    public func enumerateMatches(in string: String, options: NSRegularExpression.MatchingOptions, range: NSRange, using block: (NSTextCheckingResult?, NSRegularExpression.MatchingFlags, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public class func escapedTemplate(for string: String) -> String { fatalError() }
    public var numberOfCaptureGroups: Int { get { fatalError() } }
    public var pattern: String { get { fatalError() } }
    public func rangeOfFirstMatch(in string: String, options: NSRegularExpression.MatchingOptions, range: NSRange) -> NSRange { fatalError() }
    public func replaceMatches(in string: NSMutableString, options: NSRegularExpression.MatchingOptions, range: NSRange, withTemplate templ: String) -> Int { fatalError() }
}

public extension NSRegularExpression.MatchingFlags {
    public static var completed: NSRegularExpression.MatchingFlags { fatalError() }
    public static var hitEnd: NSRegularExpression.MatchingFlags { fatalError() }
    public static var internalError: NSRegularExpression.MatchingFlags { fatalError() }
    public static var progress: NSRegularExpression.MatchingFlags { fatalError() }
    public static var requiredEnd: NSRegularExpression.MatchingFlags { fatalError() }
}

public extension NSRegularExpression.MatchingOptions {
    public static var anchored: NSRegularExpression.MatchingOptions { fatalError() }
    public static var reportCompletion: NSRegularExpression.MatchingOptions { fatalError() }
    public static var reportProgress: NSRegularExpression.MatchingOptions { fatalError() }
    public static var withTransparentBounds: NSRegularExpression.MatchingOptions { fatalError() }
    public static var withoutAnchoringBounds: NSRegularExpression.MatchingOptions { fatalError() }
}

public extension NSRegularExpression.Options {
    public static var allowCommentsAndWhitespace: NSRegularExpression.Options { fatalError() }
    public static var anchorsMatchLines: NSRegularExpression.Options { fatalError() }
    public static var caseInsensitive: NSRegularExpression.Options { fatalError() }
    public static var dotMatchesLineSeparators: NSRegularExpression.Options { fatalError() }
    public static var ignoreMetacharacters: NSRegularExpression.Options { fatalError() }
    public static var useUnicodeWordBoundaries: NSRegularExpression.Options { fatalError() }
    public static var useUnixLineSeparators: NSRegularExpression.Options { fatalError() }
}

public extension NSRelativeSpecifier {
    public var baseSpecifier: NSScriptObjectSpecifier? { get { fatalError() } set { fatalError() } }
    public convenience init?(coder inCoder: NSCoder) { fatalError() }
    public convenience init(containerClassDescription classDesc: NSScriptClassDescription, containerSpecifier container: NSScriptObjectSpecifier?, key property: String, relativePosition relPos: NSRelativeSpecifier.RelativePosition, baseSpecifier: NSScriptObjectSpecifier?) { fatalError() }
    public var relativePosition: NSRelativeSpecifier.RelativePosition { get { fatalError() } set { fatalError() } }
}

public extension NSScriptClassDescription {
    public var appleEventCode: FourCharCode { get { fatalError() } }
    public func appleEventCode(forKey key: String) -> FourCharCode { fatalError() }
    public var className: String? { get { fatalError() } }
    public var defaultSubcontainerAttributeKey: String? { get { fatalError() } }
    public func forKey(_ key: String) -> NSScriptClassDescription? { fatalError() }
    public func hasOrderedToManyRelationship(forKey key: String) -> Bool { fatalError() }
    public func hasProperty(forKey key: String) -> Bool { fatalError() }
    public func hasReadableProperty(forKey key: String) -> Bool { fatalError() }
    public func hasWritableProperty(forKey key: String) -> Bool { fatalError() }
    public var implementationClassName: String? { get { fatalError() } }
    public convenience init?(for aClass: AnyClass) { fatalError() }
    public convenience init?(suiteName: String, className: String, dictionary classDeclaration: [AnyHashable : Any]?) { fatalError() }
    public func isLocationRequiredToCreate(forKey toManyRelationshipKey: String) -> Bool { fatalError() }
    public func key(withAppleEventCode appleEventCode: FourCharCode) -> String? { fatalError() }
    public func matchesAppleEventCode(_ appleEventCode: FourCharCode) -> Bool { fatalError() }
    public var suiteName: String? { get { fatalError() } }
    public var superclass: NSScriptClassDescription? { get { fatalError() } }
    public func supportsCommand(_ commandDescription: NSScriptCommandDescription) -> Bool { fatalError() }
    public func type(forKey key: String) -> String? { fatalError() }
}

public extension NSScriptCoercionHandler {
    public func coerceValue(_ value: Any, to toClass: AnyClass) -> Any? { fatalError() }
    public class func shared() -> NSScriptCoercionHandler { fatalError() }
}

public extension NSScriptCommand {
    public var appleEvent: NSAppleEventDescriptor? { get { fatalError() } }
    public var arguments: [String : Any]? { get { fatalError() } set { fatalError() } }
    public var commandDescription: NSScriptCommandDescription { get { fatalError() } }
    public class func current() -> NSScriptCommand? { fatalError() }
    public var directParameter: Any? { get { fatalError() } set { fatalError() } }
    public var evaluatedArguments: [String : Any]? { get { fatalError() } }
    public var evaluatedReceivers: Any? { get { fatalError() } }
    public func execute() -> Any? { fatalError() }
    public convenience init?(coder inCoder: NSCoder) { fatalError() }
    public convenience init(commandDescription commandDef: NSScriptCommandDescription) { fatalError() }
    public var isWellFormed: Bool { get { fatalError() } }
    public func performDefaultImplementation() -> Any? { fatalError() }
    public var receiversSpecifier: NSScriptObjectSpecifier? { get { fatalError() } set { fatalError() } }
    public func resumeExecution(withResult result: Any?) { fatalError() }
    public var scriptErrorExpectedTypeDescriptor: NSAppleEventDescriptor? { get { fatalError() } set { fatalError() } }
    public var scriptErrorNumber: Int { get { fatalError() } set { fatalError() } }
    public var scriptErrorOffendingObjectDescriptor: NSAppleEventDescriptor? { get { fatalError() } set { fatalError() } }
    public var scriptErrorString: String? { get { fatalError() } set { fatalError() } }
    public func suspendExecution() { fatalError() }
}

public extension NSScriptCommandDescription {
    public var appleEventClassCode: FourCharCode { get { fatalError() } }
    public var appleEventCode: FourCharCode { get { fatalError() } }
    public func appleEventCodeForArgument(withName argumentName: String) -> FourCharCode { fatalError() }
    public var appleEventCodeForReturnType: FourCharCode { get { fatalError() } }
    public var argumentNames: [String] { get { fatalError() } }
    public var commandClassName: String { get { fatalError() } }
    public var commandName: String { get { fatalError() } }
    public func createCommandInstance() -> NSScriptCommand { fatalError() }
    public convenience init?(coder inCoder: NSCoder) { fatalError() }
    public convenience init?(suiteName: String, commandName: String, dictionary commandDeclaration: [AnyHashable : Any]?) { fatalError() }
    public func isOptionalArgument(withName argumentName: String) -> Bool { fatalError() }
    public var returnType: String? { get { fatalError() } }
    public var suiteName: String { get { fatalError() } }
    public func typeForArgument(withName argumentName: String) -> String? { fatalError() }
}

public extension NSScriptExecutionContext {
    public var objectBeingTested: Any? { get { fatalError() } set { fatalError() } }
    public var rangeContainerObject: Any? { get { fatalError() } set { fatalError() } }
    public class func shared() -> NSScriptExecutionContext { fatalError() }
    public var topLevelObject: Any? { get { fatalError() } set { fatalError() } }
}

public extension NSScriptObjectSpecifier {
    // UNPARSED var: unowned(unsafe) var child: NSScriptObjectSpecifier? { get set }
    public var container: NSScriptObjectSpecifier? { get { fatalError() } set { fatalError() } }
    public var containerClassDescription: NSScriptClassDescription? { get { fatalError() } set { fatalError() } }
    public var containerIsObjectBeingTested: Bool { get { fatalError() } set { fatalError() } }
    public var containerIsRangeContainerObject: Bool { get { fatalError() } set { fatalError() } }
    public var descriptor: NSAppleEventDescriptor? { get { fatalError() } }
    public var evaluationError: NSScriptObjectSpecifier? { get { fatalError() } }
    public var evaluationErrorNumber: Int { get { fatalError() } set { fatalError() } }
    public func indicesOfObjectsByEvaluating(withContainer container: Any, count: UnsafeMutablePointer<Int>) -> UnsafeMutablePointer<Int>? { fatalError() }
    public convenience init?(coder inCoder: NSCoder) { fatalError() }
    public convenience init(containerClassDescription classDesc: NSScriptClassDescription, containerSpecifier container: NSScriptObjectSpecifier?, key property: String) { fatalError() }
    public convenience init(containerSpecifier container: NSScriptObjectSpecifier, key property: String) { fatalError() }
    public convenience init?(descriptor: NSAppleEventDescriptor) { fatalError() }
    public var key: String { get { fatalError() } set { fatalError() } }
    public var keyClassDescription: NSScriptClassDescription? { get { fatalError() } }
    public func objectsByEvaluating(withContainers containers: Any) -> Any? { fatalError() }
    public var objectsByEvaluatingSpecifier: Any? { get { fatalError() } }
}

public extension NSScriptSuiteRegistry {
    public func aeteResource(_ languageName: String) -> Data? { fatalError() }
    public func appleEventCode(forSuite suiteName: String) -> FourCharCode { fatalError() }
    public func bundle(forSuite suiteName: String) -> Bundle? { fatalError() }
    public func classDescription(withAppleEventCode appleEventCode: FourCharCode) -> NSScriptClassDescription? { fatalError() }
    public func classDescriptions(inSuite suiteName: String) -> [String : NSScriptClassDescription]? { fatalError() }
    public func commandDescription(withAppleEventClass appleEventClassCode: FourCharCode, andAppleEventCode appleEventIDCode: FourCharCode) -> NSScriptCommandDescription? { fatalError() }
    public func commandDescriptions(inSuite suiteName: String) -> [String : NSScriptCommandDescription]? { fatalError() }
    public func loadSuite(with suiteDeclaration: [AnyHashable : Any], from bundle: Bundle) { fatalError() }
    public func loadSuites(from bundle: Bundle) { fatalError() }
    public func register(_ commandDescription: NSScriptCommandDescription) { fatalError() }
    public class func setShared(_ registry: NSScriptSuiteRegistry) { fatalError() }
    public class func shared() -> NSScriptSuiteRegistry { fatalError() }
    public func suite(forAppleEventCode appleEventCode: FourCharCode) -> String? { fatalError() }
    public var suiteNames: [String] { get { fatalError() } }
}

public extension NSScriptWhoseTest {
    public convenience init?(coder inCoder: NSCoder) { fatalError() }
    public func isTrue() -> Bool { fatalError() }
}

public extension NSSecureUnarchiveFromDataTransformer {
    public class var allowedTopLevelClasses: [AnyClass] { fatalError() }
}

public extension NSSet {
    public func adding(_ anObject: Any) -> Set<AnyHashable> { fatalError() }
    public func addingObjects(from other: [Any]) -> Set<AnyHashable> { fatalError() }
    public func enumerateObjects(_ block: (Any, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func enumerateObjects(options opts: NSEnumerationOptions, using block: (Any, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func filtered(using predicate: NSPredicate) -> Set<AnyHashable> { fatalError() }
    public func intersects(_ otherSet: Set<AnyHashable>) -> Bool { fatalError() }
    public func isEqual(to otherSet: Set<AnyHashable>) -> Bool { fatalError() }
    public func isSubset(of otherSet: Set<AnyHashable>) -> Bool { fatalError() }
    public func member(_ object: Any) -> Any? { fatalError() }
    public func objects(options opts: NSEnumerationOptions, passingTest predicate: (Any, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Set<AnyHashable> { fatalError() }
    public func objects(passingTest predicate: (Any, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Set<AnyHashable> { fatalError() }
    public func setValue(_ value: Any?, forKey key: String) { fatalError() }
    public func sortedArray(using sortDescriptors: [NSSortDescriptor]) -> [Any] { fatalError() }
    public func value(forKey key: String) -> Any { fatalError() }
}

public extension NSSetCommand {
    public var keySpecifier: NSScriptObjectSpecifier { get { fatalError() } }
    public func setReceiversSpecifier(_ receiversRef: NSScriptObjectSpecifier?) { fatalError() }
}

public extension NSSortDescriptor {
    public func allowEvaluation() { fatalError() }
    public var comparator: Comparator { get { fatalError() } }
    public func compare(_ object1: Any, to object2: Any) -> ComparisonResult { fatalError() }
    public convenience init(key: String?, ascending: Bool, comparator cmptr: @escaping Comparator) { fatalError() }
    public var keyPath: AnyKeyPath? { get { fatalError() } }
    public var reversedSortDescriptor: Any { get { fatalError() } }
}

public extension NSSortOptions {
    public static var concurrent: NSSortOptions { fatalError() }
    public static var stable: NSSortOptions { fatalError() }
}

public extension NSSpecifierTest {
    public convenience init?(coder inCoder: NSCoder) { fatalError() }
    public convenience init(objectSpecifier obj1: NSScriptObjectSpecifier?, comparisonOperator compOp: NSSpecifierTest.TestComparisonOperation, test obj2: Any?) { fatalError() }
    public convenience init(objectSpecifier obj1: NSScriptObjectSpecifier?, comparisonOperator compOp: NSSpecifierTest.TestComparisonOperation, testObject obj2: Any?) { fatalError() }
}

public extension NSSpellServer {
    // UNPARSED var: unowned(unsafe) var delegate: (NSSpellServerDelegate)? { get set }
    public func isWord(inUserDictionaries word: String, caseSensitive flag: Bool) -> Bool { fatalError() }
    public func registerLanguage(_ language: String?, byVendor vendor: String?) -> Bool { fatalError() }
    public func run() { fatalError() }
}

public extension NSString {
    public var abbreviatingWithTildeInPath: String { get { fatalError() } }
    public func addingPercentEncoding(withAllowedCharacters allowedCharacters: CharacterSet) -> String? { fatalError() }
    public func addingPercentEscapes(using enc: UInt) -> String? { fatalError() }
    public func appending(_ aString: String) -> String { fatalError() }
    public func appendingFormat(_ format: NSString, _ args: any CVarArg...) -> NSString { fatalError() }
    public func appendingPathComponent(_ str: String) -> String { fatalError() }
    public func appendingPathExtension(_ str: String) -> String? { fatalError() }
    public func applyingTransform(_ transform: StringTransform, reverse: Bool) -> String? { fatalError() }
    public class var availableStringEncodings: UnsafePointer<UInt> { fatalError() }
    public func cString(using encoding: UInt) -> UnsafePointer<CChar>? { fatalError() }
    public func canBeConverted(to encoding: UInt) -> Bool { fatalError() }
    public var capitalized: String { get { fatalError() } }
    public func capitalized(with locale: Locale?) -> String { fatalError() }
    public func character(at index: Int) -> unichar { fatalError() }
    public func completePath(into outputName: AutoreleasingUnsafeMutablePointer<NSString?>?, caseSensitive flag: Bool, matchesInto outputArray: AutoreleasingUnsafeMutablePointer<NSArray?>?, filterTypes: [String]?) -> Int { fatalError() }
    public func components(separatedBy separator: CharacterSet) -> [String] { fatalError() }
    public var customPlaygroundQuickLook: PlaygroundQuickLook { get { fatalError() } }
    public func data(using encoding: UInt) -> Data? { fatalError() }
    public func data(using encoding: UInt, allowLossyConversion lossy: Bool) -> Data? { fatalError() }
    public var decomposedStringWithCanonicalMapping: String { get { fatalError() } }
    public var decomposedStringWithCompatibilityMapping: String { get { fatalError() } }
    public class var defaultCStringEncoding: UInt { fatalError() }
    public var deletingLastPathComponent: String { get { fatalError() } }
    public var deletingPathExtension: String { get { fatalError() } }
    public func enumerateLines(_ block: @escaping (String, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func enumerateLinguisticTags(in range: NSRange, scheme: NSLinguisticTagScheme, options: NSLinguisticTagger.Options, orthography: NSOrthography?, using block: (NSLinguisticTag?, NSRange, NSRange, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func enumerateSubstrings(in range: NSRange, options opts: NSString.EnumerationOptions, using block: @escaping (String?, NSRange, NSRange, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public var expandingTildeInPath: String { get { fatalError() } }
    public var fastestEncoding: UInt { get { fatalError() } }
    public var fileSystemRepresentation: UnsafePointer<CChar> { get { fatalError() } }
    public func getCString(_ buffer: UnsafeMutablePointer<CChar>, maxLength maxBufferCount: Int, encoding: UInt) -> Bool { fatalError() }
    public func getCharacters(_ buffer: UnsafeMutablePointer<unichar>) { fatalError() }
    public func getCharacters(_ buffer: UnsafeMutablePointer<unichar>, range: NSRange) { fatalError() }
    public func getFileSystemRepresentation(_ cname: UnsafeMutablePointer<CChar>, maxLength max: Int) -> Bool { fatalError() }
    public func getLineStart(_ startPtr: UnsafeMutablePointer<Int>?, end lineEndPtr: UnsafeMutablePointer<Int>?, contentsEnd contentsEndPtr: UnsafeMutablePointer<Int>?, for range: NSRange) { fatalError() }
    public func getParagraphStart(_ startPtr: UnsafeMutablePointer<Int>?, end parEndPtr: UnsafeMutablePointer<Int>?, contentsEnd contentsEndPtr: UnsafeMutablePointer<Int>?, for range: NSRange) { fatalError() }
    public var isAbsolutePath: Bool { get { fatalError() } }
    public func isEqual(to aString: String) -> Bool { fatalError() }
    public var lastPathComponent: String { get { fatalError() } }
    public func lengthOfBytes(using enc: UInt) -> Int { fatalError() }
    public func lineRange(for range: NSRange) -> NSRange { fatalError() }
    public func linguisticTags(in range: NSRange, scheme: NSLinguisticTagScheme, options: NSLinguisticTagger.Options, orthography: NSOrthography?, tokenRanges: AutoreleasingUnsafeMutablePointer<NSArray?>?) -> [NSLinguisticTag] { fatalError() }
    public var localizedCapitalized: String { get { fatalError() } }
    public func localizedCaseInsensitiveContains(_ str: String) -> Bool { fatalError() }
    public var localizedLowercase: String { get { fatalError() } }
    public class func localizedName(of encoding: UInt) -> String { fatalError() }
    public func localizedStandardCompare(_ string: String) -> ComparisonResult { fatalError() }
    public func localizedStandardContains(_ str: String) -> Bool { fatalError() }
    public func localizedStandardRange(of str: String) -> NSRange { fatalError() }
    public class func localizedStringWithFormat(_ format: NSString, _ args: any CVarArg...) -> Self { fatalError() }
    public var localizedUppercase: String { get { fatalError() } }
    public var longLongValue: Int64 { get { fatalError() } }
    public func maximumLengthOfBytes(using enc: UInt) -> Int { fatalError() }
    public func padding(toLength newLength: Int, withPad padString: String, startingAt padIndex: Int) -> String { fatalError() }
    public func paragraphRange(for range: NSRange) -> NSRange { fatalError() }
    public class func path(withComponents components: [String]) -> String { fatalError() }
    public var pathComponents: [String] { get { fatalError() } }
    public var pathExtension: String { get { fatalError() } }
    public var precomposedStringWithCanonicalMapping: String { get { fatalError() } }
    public var precomposedStringWithCompatibilityMapping: String { get { fatalError() } }
    public func propertyList() -> Any { fatalError() }
    public func propertyListFromStringsFileFormat() -> [AnyHashable : Any]? { fatalError() }
    public func range(of searchString: String) -> NSRange { fatalError() }
    public func rangeOfCharacter(from searchSet: CharacterSet) -> NSRange { fatalError() }
    public func rangeOfComposedCharacterSequence(at index: Int) -> NSRange { fatalError() }
    public func rangeOfComposedCharacterSequences(for range: NSRange) -> NSRange { fatalError() }
    public var removingPercentEncoding: String? { get { fatalError() } }
    public func replacingCharacters(in range: NSRange, with replacement: String) -> String { fatalError() }
    public func replacingPercentEscapes(using enc: UInt) -> String? { fatalError() }
    public var resolvingSymlinksInPath: String { get { fatalError() } }
    public var smallestEncoding: UInt { get { fatalError() } }
    public var standardizingPath: String { get { fatalError() } }
    public class func stringEncoding(for data: Data, encodingOptions opts: [StringEncodingDetectionOptionsKey : Any]?, convertedString string: AutoreleasingUnsafeMutablePointer<NSString?>?, usedLossyConversion: UnsafeMutablePointer<ObjCBool>?) -> UInt { fatalError() }
    public func strings(byAppendingPaths paths: [String]) -> [String] { fatalError() }
    public func substring(from: Int) -> String { fatalError() }
    public func substring(to: Int) -> String { fatalError() }
    public func substring(with range: NSRange) -> String { fatalError() }
    public func trimmingCharacters(in set: CharacterSet) -> String { fatalError() }
    public func variantFittingPresentationWidth(_ width: Int) -> String { fatalError() }
    public func write(to url: URL, atomically useAuxiliaryFile: Bool, encoding enc: UInt) throws { fatalError() }
    public func write(toFile path: String, atomically useAuxiliaryFile: Bool, encoding enc: UInt) throws { fatalError() }
}

public extension NSString.EncodingConversionOptions {
    public static var allowLossy: NSString.EncodingConversionOptions { fatalError() }
    public static var externalRepresentation: NSString.EncodingConversionOptions { fatalError() }
}

public extension NSString.EnumerationOptions {
    public static var byCaretPositions: NSString.EnumerationOptions { fatalError() }
    public static var byComposedCharacterSequences: NSString.EnumerationOptions { fatalError() }
    public static var byDeletionClusters: NSString.EnumerationOptions { fatalError() }
    public static var byLines: NSString.EnumerationOptions { fatalError() }
    public static var byParagraphs: NSString.EnumerationOptions { fatalError() }
    public static var bySentences: NSString.EnumerationOptions { fatalError() }
    public static var byWords: NSString.EnumerationOptions { fatalError() }
    public static var localized: NSString.EnumerationOptions { fatalError() }
    public static var reverse: NSString.EnumerationOptions { fatalError() }
    public static var substringNotRequired: NSString.EnumerationOptions { fatalError() }
}

public extension NSSwappedDouble {
    public init(v: UInt64) { fatalError() }
    public var v: UInt64 { fatalError() }
}

public extension NSSwappedFloat {
    public init(v: UInt32) { fatalError() }
    public var v: UInt32 { fatalError() }
}

public extension NSTextCheckingKey {
    public static var airline: NSTextCheckingKey { fatalError() }
    public static var city: NSTextCheckingKey { fatalError() }
    public static var country: NSTextCheckingKey { fatalError() }
    public static var flight: NSTextCheckingKey { fatalError() }
    public static var jobTitle: NSTextCheckingKey { fatalError() }
    public static var name: NSTextCheckingKey { fatalError() }
    public static var organization: NSTextCheckingKey { fatalError() }
    public static var phone: NSTextCheckingKey { fatalError() }
    public static var state: NSTextCheckingKey { fatalError() }
    public static var street: NSTextCheckingKey { fatalError() }
    public static var zip: NSTextCheckingKey { fatalError() }
}

public extension NSTextCheckingResult {
    public class func addressCheckingResult(range: NSRange, components: [NSTextCheckingKey : String]) -> NSTextCheckingResult { fatalError() }
    public var addressComponents: [NSTextCheckingKey : String]? { get { fatalError() } }
    public func adjustingRanges(offset: Int) -> NSTextCheckingResult { fatalError() }
    public var alternativeStrings: [String]? { get { fatalError() } }
    public var components: [NSTextCheckingKey : String]? { get { fatalError() } }
    public class func correctionCheckingResult(range: NSRange, replacementString: String) -> NSTextCheckingResult { fatalError() }
    public class func correctionCheckingResult(range: NSRange, replacementString: String, alternativeStrings: [String]) -> NSTextCheckingResult { fatalError() }
    public class func dashCheckingResult(range: NSRange, replacementString: String) -> NSTextCheckingResult { fatalError() }
    public var date: Date? { get { fatalError() } }
    public class func dateCheckingResult(range: NSRange, date: Date) -> NSTextCheckingResult { fatalError() }
    public class func dateCheckingResult(range: NSRange, date: Date, timeZone: TimeZone, duration: TimeInterval) -> NSTextCheckingResult { fatalError() }
    public var duration: TimeInterval { get { fatalError() } }
    public class func grammarCheckingResult(range: NSRange, details: [[String : Any]]) -> NSTextCheckingResult { fatalError() }
    public var grammarDetails: [[String : Any]]? { get { fatalError() } }
    public class func linkCheckingResult(range: NSRange, url: URL) -> NSTextCheckingResult { fatalError() }
    public var orthography: NSOrthography? { get { fatalError() } }
    public class func orthographyCheckingResult(range: NSRange, orthography: NSOrthography) -> NSTextCheckingResult { fatalError() }
    public var phoneNumber: String? { get { fatalError() } }
    public class func phoneNumberCheckingResult(range: NSRange, phoneNumber: String) -> NSTextCheckingResult { fatalError() }
    public class func quoteCheckingResult(range: NSRange, replacementString: String) -> NSTextCheckingResult { fatalError() }
    public var regularExpression: NSRegularExpression? { get { fatalError() } }
    public class func replacementCheckingResult(range: NSRange, replacementString: String) -> NSTextCheckingResult { fatalError() }
    public var resultType: NSTextCheckingResult.CheckingType { get { fatalError() } }
    public class func spellCheckingResult(range: NSRange) -> NSTextCheckingResult { fatalError() }
    public var timeZone: TimeZone? { get { fatalError() } }
    public class func transitInformationCheckingResult(range: NSRange, components: [NSTextCheckingKey : String]) -> NSTextCheckingResult { fatalError() }
    public var url: URL? { get { fatalError() } }
}

public extension NSTextCheckingResult.CheckingType {
    public static var address: NSTextCheckingResult.CheckingType { fatalError() }
    public static var allCustomTypes: NSTextCheckingResult.CheckingType { fatalError() }
    public static var allSystemTypes: NSTextCheckingResult.CheckingType { fatalError() }
    public static var allTypes: NSTextCheckingResult.CheckingType { fatalError() }
    public static var correction: NSTextCheckingResult.CheckingType { fatalError() }
    public static var dash: NSTextCheckingResult.CheckingType { fatalError() }
    public static var date: NSTextCheckingResult.CheckingType { fatalError() }
    public static var grammar: NSTextCheckingResult.CheckingType { fatalError() }
    public static var link: NSTextCheckingResult.CheckingType { fatalError() }
    public static var orthography: NSTextCheckingResult.CheckingType { fatalError() }
    public static var phoneNumber: NSTextCheckingResult.CheckingType { fatalError() }
    public static var quote: NSTextCheckingResult.CheckingType { fatalError() }
    public static var regularExpression: NSTextCheckingResult.CheckingType { fatalError() }
    public static var replacement: NSTextCheckingResult.CheckingType { fatalError() }
    public static var spelling: NSTextCheckingResult.CheckingType { fatalError() }
    public static var transitInformation: NSTextCheckingResult.CheckingType { fatalError() }
}

public extension NSTimeZone {
    public class var abbreviationDictionary: [String : String] { fatalError() }
    public var data: Data { get { fatalError() } }
    public var daylightSavingTimeOffset: TimeInterval { get { fatalError() } }
    public func daylightSavingTimeOffset(for aDate: Date) -> TimeInterval { fatalError() }
    public class var `default`: TimeZone { fatalError() }
    public convenience init?(abbreviation: String) { fatalError() }
    public convenience init(forSecondsFromGMT seconds: Int) { fatalError() }
    public convenience init?(name tzName: String, data aData: Data?) { fatalError() }
    public func isDaylightSavingTime(for aDate: Date) -> Bool { fatalError() }
    public func isEqual(to aTimeZone: TimeZone) -> Bool { fatalError() }
    public class var local: TimeZone { fatalError() }
    public func localizedName(_ style: NSTimeZone.NameStyle, locale: Locale?) -> String? { fatalError() }
    public func nextDaylightSavingTimeTransition(after aDate: Date) -> Date? { fatalError() }
    public class func resetSystemTimeZone() { fatalError() }
    public class var system: TimeZone { fatalError() }
    public class var timeZoneDataVersion: String { fatalError() }
}

public extension NSURL {
    public class func absoluteURL(withDataRepresentation data: Data, relativeTo baseURL: URL?) -> URL { fatalError() }
    public func appendingPathComponent(_ pathComponent: String, isDirectory: Bool) -> URL? { fatalError() }
    public func appendingPathExtension(_ pathExtension: String) -> URL? { fatalError() }
    public func bookmarkData(options: NSURL.BookmarkCreationOptions, includingResourceValuesForKeys keys: [URLResourceKey]?, relativeTo relativeURL: URL?) throws -> Data { fatalError() }
    public class func bookmarkData(withContentsOf bookmarkFileURL: URL) throws -> Data { fatalError() }
    public func checkPromisedItemIsReachableAndReturnError(_ error: NSErrorPointer) -> Bool { fatalError() }
    public func checkResourceIsReachableAndReturnError(_ error: NSErrorPointer) -> Bool { fatalError() }
    public var customPlaygroundQuickLook: PlaygroundQuickLook { get { fatalError() } }
    public var dataRepresentation: Data { get { fatalError() } }
    public var deletingLastPathComponent: URL? { get { fatalError() } }
    public var deletingPathExtension: URL? { get { fatalError() } }
    public var filePathURL: URL? { get { fatalError() } }
    public func fileReferenceURL() -> URL? { fatalError() }
    public var fileSystemRepresentation: UnsafePointer<CChar> { get { fatalError() } }
    public class func fileURL(withFileSystemRepresentation path: UnsafePointer<CChar>, isDirectory isDir: Bool, relativeTo baseURL: URL?) -> URL { fatalError() }
    public class func fileURL(withPath path: String) -> URL { fatalError() }
    public class func fileURL(withPath path: String, isDirectory isDir: Bool) -> URL { fatalError() }
    public class func fileURL(withPath path: String, isDirectory isDir: Bool, relativeTo baseURL: URL?) -> URL { fatalError() }
    public class func fileURL(withPath path: String, relativeTo baseURL: URL?) -> URL { fatalError() }
    public class func fileURL(withPathComponents components: [String]) -> URL? { fatalError() }
    public func getFileSystemRepresentation(_ buffer: UnsafeMutablePointer<CChar>, maxLength maxBufferLength: Int) -> Bool { fatalError() }
    public func getPromisedItemResourceValue(_ value: AutoreleasingUnsafeMutablePointer<AnyObject?>, forKey key: URLResourceKey) throws { fatalError() }
    public func getResourceValue(_ value: AutoreleasingUnsafeMutablePointer<AnyObject?>, forKey key: URLResourceKey) throws { fatalError() }
    public var hasDirectoryPath: Bool { get { fatalError() } }
    public var host: String? { get { fatalError() } }
    public convenience init(absoluteURLWithDataRepresentation data: Data, relativeTo baseURL: URL?) { fatalError() }
    public convenience init(absoluteURLWithDataRepresentation data: Data, relativeToURL baseURL: URL?) { fatalError() }
    public convenience init(byResolvingAliasFileAtURL url: URL, options: NSURL.BookmarkResolutionOptions) throws { fatalError() }
    public convenience init(byResolvingBookmarkData bookmarkData: Data, options: NSURL.BookmarkResolutionOptions, relativeToURL relativeURL: URL?, bookmarkDataIsStale isStale: UnsafeMutablePointer<ObjCBool>?) throws { fatalError() }
    public convenience init(dataRepresentation data: Data, relativeTo baseURL: URL?) { fatalError() }
    public convenience init(dataRepresentation data: Data, relativeToURL baseURL: URL?) { fatalError() }
    public convenience init(fileURLWithFileSystemRepresentation path: UnsafePointer<CChar>, isDirectory isDir: Bool, relativeTo baseURL: URL?) { fatalError() }
    public convenience init(fileURLWithFileSystemRepresentation path: UnsafePointer<CChar>, isDirectory isDir: Bool, relativeToURL baseURL: URL?) { fatalError() }
    public convenience init(fileURLWithPath path: String) { fatalError() }
    public convenience init(fileURLWithPath path: String, isDirectory isDir: Bool) { fatalError() }
    public convenience init(fileURLWithPath path: String, isDirectory isDir: Bool, relativeTo baseURL: URL?) { fatalError() }
    public convenience init(fileURLWithPath path: String, isDirectory isDir: Bool, relativeToURL baseURL: URL?) { fatalError() }
    public convenience init(fileURLWithPath path: String, relativeTo baseURL: URL?) { fatalError() }
    public convenience init(fileURLWithPath path: String, relativeToURL baseURL: URL?) { fatalError() }
    public convenience init(resolvingAliasFileAt url: URL, options: NSURL.BookmarkResolutionOptions) throws { fatalError() }
    public convenience init(resolvingBookmarkData bookmarkData: Data, options: NSURL.BookmarkResolutionOptions, relativeTo relativeURL: URL?, bookmarkDataIsStale isStale: UnsafeMutablePointer<ObjCBool>?) throws { fatalError() }
    public convenience init?(scheme: String, host: String?, path: String) { fatalError() }
    public convenience init?(string URLString: String, encodingInvalidCharacters: Bool) { fatalError() }
    public convenience init?(string URLString: String, relativeToURL baseURL: URL?) { fatalError() }
    public func isFileReferenceURL() -> Bool { fatalError() }
    public var isFileURL: Bool { get { fatalError() } }
    public var parameterString: String? { get { fatalError() } }
    public var password: String? { get { fatalError() } }
    public var port: NSNumber? { get { fatalError() } }
    public func promisedItemResourceValues(forKeys keys: [URLResourceKey]) throws -> [URLResourceKey : Any] { fatalError() }
    public var relativePath: String? { get { fatalError() } }
    public var relativeString: String { get { fatalError() } }
    public func removeAllCachedResourceValues() { fatalError() }
    public func removeCachedResourceValue(forKey key: URLResourceKey) { fatalError() }
    public var resolvingSymlinksInPath: URL? { get { fatalError() } }
    public var resourceSpecifier: String? { get { fatalError() } }
    public func resourceValues(forKeys keys: [URLResourceKey]) throws -> [URLResourceKey : Any] { fatalError() }
    public class func resourceValues(forKeys keys: [URLResourceKey], fromBookmarkData bookmarkData: Data) -> [URLResourceKey : Any]? { fatalError() }
    public var scheme: String? { get { fatalError() } }
    public func setResourceValue(_ value: Any?, forKey key: URLResourceKey) throws { fatalError() }
    public func setResourceValues(_ keyedValues: [URLResourceKey : Any]) throws { fatalError() }
    public func setTemporaryResourceValue(_ value: (any Sendable)?, forKey key: URLResourceKey) { fatalError() }
    public var standardizingPath: URL? { get { fatalError() } }
    public func startAccessingSecurityScopedResource() -> Bool { fatalError() }
    public func stopAccessingSecurityScopedResource() { fatalError() }
    public var user: String? { get { fatalError() } }
    public class func writeBookmarkData(_ bookmarkData: Data, to bookmarkFileURL: URL, options: NSURL.BookmarkFileCreationOptions) throws { fatalError() }
}

public extension NSURL.BookmarkCreationOptions {
    public static var minimalBookmark: NSURL.BookmarkCreationOptions { fatalError() }
    public static var securityScopeAllowOnlyReadAccess: NSURL.BookmarkCreationOptions { fatalError() }
    public static var suitableForBookmarkFile: NSURL.BookmarkCreationOptions { fatalError() }
    public static var withSecurityScope: NSURL.BookmarkCreationOptions { fatalError() }
    public static var withoutImplicitSecurityScope: NSURL.BookmarkCreationOptions { fatalError() }
}

public extension NSURL.BookmarkResolutionOptions {
    public static var withSecurityScope: NSURL.BookmarkResolutionOptions { fatalError() }
    public static var withoutImplicitStartAccessing: NSURL.BookmarkResolutionOptions { fatalError() }
    public static var withoutMounting: NSURL.BookmarkResolutionOptions { fatalError() }
    public static var withoutUI: NSURL.BookmarkResolutionOptions { fatalError() }
}

public extension NSURLComponents {
    public var encodedHost: String? { get { fatalError() } set { fatalError() } }
    public convenience init?(URL url: URL, resolvingAgainstBaseURL resolve: Bool) { fatalError() }
    public convenience init?(string URLString: String, encodingInvalidCharacters: Bool) { fatalError() }
    public convenience init?(url: URL, resolvingAgainstBaseURL resolve: Bool) { fatalError() }
    public var password: String? { get { fatalError() } set { fatalError() } }
    public var percentEncodedFragment: String? { get { fatalError() } set { fatalError() } }
    public var percentEncodedHost: String? { get { fatalError() } set { fatalError() } }
    public var percentEncodedPassword: String? { get { fatalError() } set { fatalError() } }
    public var percentEncodedPath: String? { get { fatalError() } set { fatalError() } }
    public var percentEncodedQuery: String? { get { fatalError() } set { fatalError() } }
    public var percentEncodedQueryItems: [URLQueryItem]? { get { fatalError() } set { fatalError() } }
    public var percentEncodedUser: String? { get { fatalError() } set { fatalError() } }
    public var rangeOfFragment: NSRange { get { fatalError() } }
    public var rangeOfHost: NSRange { get { fatalError() } }
    public var rangeOfPassword: NSRange { get { fatalError() } }
    public var rangeOfPath: NSRange { get { fatalError() } }
    public var rangeOfPort: NSRange { get { fatalError() } }
    public var rangeOfQuery: NSRange { get { fatalError() } }
    public var rangeOfScheme: NSRange { get { fatalError() } }
    public var rangeOfUser: NSRange { get { fatalError() } }
    public func url(relativeTo baseURL: URL?) -> URL? { fatalError() }
    public var user: String? { get { fatalError() } set { fatalError() } }
}

public extension NSURLConnection {
    public class func canHandle(_ request: URLRequest) -> Bool { fatalError() }
    public func cancel() { fatalError() }
    public var currentRequest: URLRequest { get { fatalError() } }
    public convenience init?(request: URLRequest, delegate: Any?) { fatalError() }
    public convenience init?(request: URLRequest, delegate: Any?, startImmediately: Bool) { fatalError() }
    public var originalRequest: URLRequest { get { fatalError() } }
    public func schedule(in aRunLoop: RunLoop, forMode mode: RunLoop.Mode) { fatalError() }
    public class func sendAsynchronousRequest(_ request: URLRequest, queue: OperationQueue, completionHandler handler: @escaping @Sendable (URLResponse?, Data?, (any Error)?) -> Void) { fatalError() }
    public class func sendSynchronousRequest(_ request: URLRequest, returning response: AutoreleasingUnsafeMutablePointer<URLResponse?>?) throws -> Data { fatalError() }
    public func setDelegateQueue(_ queue: OperationQueue?) { fatalError() }
    public func start() { fatalError() }
    public func unschedule(from aRunLoop: RunLoop, forMode mode: RunLoop.Mode) { fatalError() }
}

public extension NSURLDownload {
    public class func canResumeDownloadDecoded(withEncodingMIMEType MIMEType: String) -> Bool { fatalError() }
    public func cancel() { fatalError() }
    public var deletesFileUponFailure: Bool { get { fatalError() } set { fatalError() } }
    public convenience init(request: URLRequest, delegate: (NSURLDownloadDelegate)?) { fatalError() }
    public convenience init(resumeData: Data, delegate: (NSURLDownloadDelegate)?, path: String) { fatalError() }
    public var request: URLRequest { get { fatalError() } }
    public var resumeData: Data? { get { fatalError() } }
    public func setDestination(_ path: String, allowOverwrite: Bool) { fatalError() }
}

public extension NSURLRequest {
    public var allowsCellularAccess: Bool { get { fatalError() } }
    public var allowsConstrainedNetworkAccess: Bool { get { fatalError() } }
    public var allowsExpensiveNetworkAccess: Bool { get { fatalError() } }
    public var allowsPersistentDNS: Bool { get { fatalError() } }
    public var assumesHTTP3Capable: Bool { get { fatalError() } }
    public var attribution: NSURLRequest.Attribution { get { fatalError() } }
    public var cachePolicy: NSURLRequest.CachePolicy { get { fatalError() } }
    public var httpBody: Data? { get { fatalError() } }
    public var httpBodyStream: InputStream? { get { fatalError() } }
    public var httpShouldHandleCookies: Bool { get { fatalError() } }
    public var httpShouldUsePipelining: Bool { get { fatalError() } }
    public var mainDocumentURL: URL? { get { fatalError() } }
    public var networkServiceType: NSURLRequest.NetworkServiceType { get { fatalError() } }
    public var requiresDNSSECValidation: Bool { get { fatalError() } }
    public class var supportsSecureCoding: Bool { fatalError() }
    public func value(forHTTPHeaderField field: String) -> String? { fatalError() }
}

public extension NSURLRequest.CachePolicy {
    public static var reloadIgnoringCacheData: NSURLRequest.CachePolicy { fatalError() }
}

public extension NSUUID {
    public func compare(_ otherUUID: UUID) -> ComparisonResult { fatalError() }
    public convenience init(UUIDBytes bytes: UnsafePointer<UInt8>?) { fatalError() }
    public convenience init?(UUIDString string: String) { fatalError() }
}

public extension NSUbiquitousKeyValueStore {
    public func array(forKey aKey: String) -> [Any]? { fatalError() }
    public func bool(forKey aKey: String) -> Bool { fatalError() }
    public func data(forKey aKey: String) -> Data? { fatalError() }
    public class var `default`: NSUbiquitousKeyValueStore { fatalError() }
    public func dictionary(forKey aKey: String) -> [String : Any]? { fatalError() }
    public var dictionaryRepresentation: [String : Any] { get { fatalError() } }
    public class var didChangeExternallyNotification: NSNotification.Name { fatalError() }
    public func double(forKey aKey: String) -> Double { fatalError() }
    public func longLong(forKey aKey: String) -> Int64 { fatalError() }
    public func object(forKey aKey: String) -> Any? { fatalError() }
    public func removeObject(forKey aKey: String) { fatalError() }
    public func set(_ value: Bool, forKey aKey: String) { fatalError() }
    public func string(forKey aKey: String) -> String? { fatalError() }
    public func synchronize() -> Bool { fatalError() }
}

public extension NSUnarchiver {
    public func classNameDecoded(forArchiveClassName inArchiveName: String) -> String { fatalError() }
    public func decodeClassName(_ inArchiveName: String, asClassName trueName: String) { fatalError() }
    public convenience init?(forReadingWith data: Data) { fatalError() }
    public convenience init?(forReadingWithData data: Data) { fatalError() }
    public var isAtEnd: Bool { get { fatalError() } }
    public func replace(_ object: Any, with newObject: Any) { fatalError() }
    public var systemVersion: UInt32 { get { fatalError() } }
    public class func unarchiveObject(with data: Data) -> Any? { fatalError() }
    public class func unarchiveObject(withFile path: String) -> Any? { fatalError() }
}

public extension NSUniqueIDSpecifier {
    public convenience init?(coder inCoder: NSCoder) { fatalError() }
    public convenience init(containerClassDescription classDesc: NSScriptClassDescription, containerSpecifier container: NSScriptObjectSpecifier?, key property: String, uniqueID: Any) { fatalError() }
    public var uniqueID: Any { get { fatalError() } set { fatalError() } }
}

public extension NSUserActivity {
    public func continuationStreams() async throws -> (InputStream, OutputStream) { fatalError() }
    public class func deleteAllSavedUserActivities() async { fatalError() }
    public class func deleteAllSavedUserActivities(completionHandler handler: @escaping @Sendable () -> Void) { fatalError() }
    public class func deleteSavedUserActivities(withPersistentIdentifiers persistentIdentifiers: [NSUserActivityPersistentIdentifier]) async { fatalError() }
    public class func deleteSavedUserActivities(withPersistentIdentifiers persistentIdentifiers: [NSUserActivityPersistentIdentifier], completionHandler handler: @escaping @Sendable () -> Void) { fatalError() }
    public var expirationDate: Date? { get { fatalError() } set { fatalError() } }
    public func getContinuationStreams(completionHandler: @escaping @Sendable (InputStream?, OutputStream?, (any Error)?) -> Void) { fatalError() }
    public var isEligibleForHandoff: Bool { get { fatalError() } set { fatalError() } }
    public var isEligibleForPublicIndexing: Bool { get { fatalError() } set { fatalError() } }
    public var isEligibleForSearch: Bool { get { fatalError() } set { fatalError() } }
    public var referrerURL: URL? { get { fatalError() } set { fatalError() } }
    public func resignCurrent() { fatalError() }
    public var supportsContinuationStreams: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSUserAppleScriptTask {
    public func execute(withAppleEvent event: NSAppleEventDescriptor?) async throws -> NSAppleEventDescriptor { fatalError() }
    public func execute(withAppleEvent event: NSAppleEventDescriptor?, completionHandler handler: NSUserAppleScriptTask.CompletionHandler?) { fatalError() }
}

public extension NSUserAutomatorTask {
    public func execute(withInput input: (NSSecureCoding)?) async throws -> Any { fatalError() }
    public func execute(withInput input: (NSSecureCoding)?, completionHandler handler: NSUserAutomatorTask.CompletionHandler?) { fatalError() }
    public var variables: [String : Any]? { get { fatalError() } set { fatalError() } }
}

public extension NSUserNotification {
    public var actionButtonTitle: String { get { fatalError() } set { fatalError() } }
    public var activationType: NSUserNotification.ActivationType { get { fatalError() } }
    public var actualDeliveryDate: Date? { get { fatalError() } }
    public var additionalActions: [NSUserNotificationAction]? { get { fatalError() } set { fatalError() } }
    public var additionalActivationAction: NSUserNotificationAction? { get { fatalError() } }
    public var deliveryDate: Date? { get { fatalError() } set { fatalError() } }
    public var deliveryRepeatInterval: DateComponents? { get { fatalError() } set { fatalError() } }
    public var deliveryTimeZone: TimeZone? { get { fatalError() } set { fatalError() } }
    public var hasActionButton: Bool { get { fatalError() } set { fatalError() } }
    public var hasReplyButton: Bool { get { fatalError() } set { fatalError() } }
    public var identifier: String? { get { fatalError() } set { fatalError() } }
    public var informativeText: String? { get { fatalError() } set { fatalError() } }
    public var isPresented: Bool { get { fatalError() } }
    public var isRemote: Bool { get { fatalError() } }
    public var otherButtonTitle: String { get { fatalError() } set { fatalError() } }
    public var response: NSAttributedString? { get { fatalError() } }
    public var responsePlaceholder: String? { get { fatalError() } set { fatalError() } }
    public var soundName: String? { get { fatalError() } set { fatalError() } }
    public var subtitle: String? { get { fatalError() } set { fatalError() } }
    public var title: String? { get { fatalError() } set { fatalError() } }
    public var userInfo: [String : Any]? { get { fatalError() } set { fatalError() } }
}

public extension NSUserNotificationAction {
    public var identifier: String? { get { fatalError() } }
    public convenience init(identifier: String?, title: String?) { fatalError() }
    public var title: String? { get { fatalError() } }
}

public extension NSUserNotificationCenter {
    public class var `default`: NSUserNotificationCenter { fatalError() }
    // UNPARSED var: unowned(unsafe) var delegate: (NSUserNotificationCenterDelegate)? { get set }
    public func deliver(_ notification: NSUserNotification) { fatalError() }
    public var deliveredNotifications: [NSUserNotification] { get { fatalError() } }
    public func removeAllDeliveredNotifications() { fatalError() }
    public func removeDeliveredNotification(_ notification: NSUserNotification) { fatalError() }
    public func removeScheduledNotification(_ notification: NSUserNotification) { fatalError() }
    public func scheduleNotification(_ notification: NSUserNotification) { fatalError() }
    public var scheduledNotifications: [NSUserNotification] { get { fatalError() } set { fatalError() } }
}

public extension NSUserScriptTask {
    public func execute() async throws { fatalError() }
    public func execute(completionHandler handler: NSUserScriptTask.CompletionHandler?) { fatalError() }
    public convenience init(URL url: URL) throws { fatalError() }
    public convenience init(url: URL) throws { fatalError() }
    public var scriptURL: URL { get { fatalError() } }
}

public extension NSUserUnixTask {
    public func execute(withArguments arguments: [String]?) async throws { fatalError() }
    public func execute(withArguments arguments: [String]?, completionHandler handler: NSUserUnixTask.CompletionHandler?) { fatalError() }
    public var standardError: FileHandle? { get { fatalError() } set { fatalError() } }
    public var standardInput: FileHandle? { get { fatalError() } set { fatalError() } }
    public var standardOutput: FileHandle? { get { fatalError() } set { fatalError() } }
}

public extension NSValue {
    public var edgeInsetsValue: NSEdgeInsets { get { fatalError() } }
    public func getValue(_ value: UnsafeMutableRawPointer) { fatalError() }
    public func getValue(_ value: UnsafeMutableRawPointer, size: Int) { fatalError() }
    public convenience init(_ value: UnsafeRawPointer, withObjCType type: UnsafePointer<CChar>) { fatalError() }
    public convenience init(bytes value: UnsafeRawPointer, objCType type: UnsafePointer<CChar>) { fatalError() }
    public convenience init(edgeInsets insets: NSEdgeInsets) { fatalError() }
    public convenience init(nonretainedObject anObject: Any?) { fatalError() }
    public convenience init(point: NSPoint) { fatalError() }
    public convenience init(pointer: UnsafeRawPointer?) { fatalError() }
    public convenience init(range: NSRange) { fatalError() }
    public convenience init(rect: NSRect) { fatalError() }
    public convenience init(size: NSSize) { fatalError() }
    public func isEqual(to value: NSValue) -> Bool { fatalError() }
    public var nonretainedObjectValue: Any? { get { fatalError() } }
    public var objCType: UnsafePointer<CChar> { get { fatalError() } }
    public var pointValue: NSPoint { get { fatalError() } }
    public var pointerValue: UnsafeMutableRawPointer? { get { fatalError() } }
    public var rangeValue: NSRange { get { fatalError() } }
    public var rectValue: NSRect { get { fatalError() } }
    public var sizeValue: NSSize { get { fatalError() } }
    public func value<StoredType>(of type: StoredType.Type) -> StoredType? { fatalError() }
}

public extension NSValueTransformerName {
    public static var isNilTransformerName: NSValueTransformerName { fatalError() }
    public static var isNotNilTransformerName: NSValueTransformerName { fatalError() }
    public static var keyedUnarchiveFromDataTransformerName: NSValueTransformerName { fatalError() }
    public static var negateBooleanTransformerName: NSValueTransformerName { fatalError() }
    public static var secureUnarchiveFromDataTransformerName: NSValueTransformerName { fatalError() }
    public static var unarchiveFromDataTransformerName: NSValueTransformerName { fatalError() }
}

public extension NSWhoseSpecifier {
    public var endSubelementIdentifier: NSWhoseSpecifier.SubelementIdentifier { get { fatalError() } set { fatalError() } }
    public var endSubelementIndex: Int { get { fatalError() } set { fatalError() } }
    public convenience init?(coder inCoder: NSCoder) { fatalError() }
    public convenience init(containerClassDescription classDesc: NSScriptClassDescription, containerSpecifier container: NSScriptObjectSpecifier?, key property: String, test: NSScriptWhoseTest) { fatalError() }
    public var startSubelementIdentifier: NSWhoseSpecifier.SubelementIdentifier { get { fatalError() } set { fatalError() } }
    public var startSubelementIndex: Int { get { fatalError() } set { fatalError() } }
    public var test: NSScriptWhoseTest { get { fatalError() } set { fatalError() } }
}

public extension NSXPCCoder {
    public var connection: NSXPCConnection? { get { fatalError() } }
    public var userInfo: (NSObjectProtocol)? { get { fatalError() } set { fatalError() } }
}

public extension NSXPCConnection {
    public func activate() { fatalError() }
    public var auditSessionIdentifier: au_asid_t { get { fatalError() } }
    public class func current() -> NSXPCConnection? { fatalError() }
    public var effectiveGroupIdentifier: gid_t { get { fatalError() } }
    public var effectiveUserIdentifier: uid_t { get { fatalError() } }
    public var endpoint: NSXPCListenerEndpoint { get { fatalError() } }
    public var exportedInterface: NSXPCInterface? { get { fatalError() } set { fatalError() } }
    public var exportedObject: Any? { get { fatalError() } set { fatalError() } }
    public convenience init(listenerEndpoint endpoint: NSXPCListenerEndpoint) { fatalError() }
    public convenience init(machServiceName name: String, options: NSXPCConnection.Options) { fatalError() }
    public convenience init(serviceName: String) { fatalError() }
    public var interruptionHandler: (() -> Void)? { get { fatalError() } set { fatalError() } }
    public func invalidate() { fatalError() }
    public var invalidationHandler: (() -> Void)? { get { fatalError() } set { fatalError() } }
    public var processIdentifier: pid_t { get { fatalError() } }
    public var remoteObjectInterface: NSXPCInterface? { get { fatalError() } set { fatalError() } }
    public var remoteObjectProxy: Any { get { fatalError() } }
    public func remoteObjectProxyWithErrorHandler(_ handler: @escaping (any Error) -> Void) -> Any { fatalError() }
    public func resume() { fatalError() }
    public func scheduleSendBarrierBlock(_ block: @escaping () -> Void) { fatalError() }
    public var serviceName: String? { get { fatalError() } }
    public func setCodeSigningRequirement(_ requirement: String) { fatalError() }
    public func suspend() { fatalError() }
    public func synchronousRemoteObjectProxyWithErrorHandler(_ handler: @escaping (any Error) -> Void) -> Any { fatalError() }
}

public extension NSXPCConnection.Options {
    public static var privileged: NSXPCConnection.Options { fatalError() }
}

public extension NSXPCListener {
    public func activate() { fatalError() }
    public class func anonymous() -> NSXPCListener { fatalError() }
    public var delegate: (NSXPCListenerDelegate)? { get { fatalError() } set { fatalError() } }
    public var endpoint: NSXPCListenerEndpoint { get { fatalError() } }
    public convenience init(machServiceName name: String) { fatalError() }
    public func invalidate() { fatalError() }
    public func resume() { fatalError() }
    public class func service() -> NSXPCListener { fatalError() }
    public func setConnectionCodeSigningRequirement(_ requirement: String) { fatalError() }
    public func suspend() { fatalError() }
}

public extension NSXPCListenerEndpoint {
    public convenience init?(coder: NSCoder) { fatalError() }
}

public extension NetService {
    public var addresses: [Data]? { get { fatalError() } }
    public class func data(fromTXTRecord txtDictionary: [String : Data]) -> Data { fatalError() }
    // UNPARSED var: unowned(unsafe) var delegate: (any NetServiceDelegate)? { get set }
    public class func dictionary(fromTXTRecord txtData: Data) -> [String : Data] { fatalError() }
    public var domain: String { get { fatalError() } }
    public class var errorCode: String { fatalError() }
    public class var errorDomain: String { fatalError() }
    public func getInputStream(_ inputStream: UnsafeMutablePointer<InputStream?>?, outputStream: UnsafeMutablePointer<OutputStream?>?) -> Bool { fatalError() }
    public var hostName: String? { get { fatalError() } }
    public var includesPeerToPeer: Bool { get { fatalError() } set { fatalError() } }
    public convenience init(domain: String, type: String, name: String) { fatalError() }
    public convenience init(domain: String, type: String, name: String, port: Int32) { fatalError() }
    public var name: String { get { fatalError() } }
    public var port: Int { get { fatalError() } }
    public func publish() { fatalError() }
    public func publish(options: NetService.Options) { fatalError() }
    public func remove(from aRunLoop: RunLoop, forMode mode: RunLoop.Mode) { fatalError() }
    public func resolve(withTimeout timeout: TimeInterval) { fatalError() }
    public func schedule(in aRunLoop: RunLoop, forMode mode: RunLoop.Mode) { fatalError() }
    public func setTXTRecord(_ recordData: Data?) -> Bool { fatalError() }
    public func startMonitoring() { fatalError() }
    public func stop() { fatalError() }
    public func stopMonitoring() { fatalError() }
    public func txtRecordData() -> Data? { fatalError() }
    public var type: String { get { fatalError() } }
}

public extension NetService.Options {
    public static var listenForConnections: NetService.Options { fatalError() }
    public static var noAutoRename: NetService.Options { fatalError() }
}

public extension NetServiceBrowser {
    // UNPARSED var: unowned(unsafe) var delegate: (any NetServiceBrowserDelegate)? { get set }
    public var includesPeerToPeer: Bool { get { fatalError() } set { fatalError() } }
    public func remove(from aRunLoop: RunLoop, forMode mode: RunLoop.Mode) { fatalError() }
    public func schedule(in aRunLoop: RunLoop, forMode mode: RunLoop.Mode) { fatalError() }
    public func searchForBrowsableDomains() { fatalError() }
    public func searchForRegistrationDomains() { fatalError() }
    public func searchForServices(ofType type: String, inDomain domainString: String) { fatalError() }
    public func stop() { fatalError() }
}

public extension Notification {
    public var customMirror: Mirror { get { fatalError() } }
    public var debugDescription: String { get { fatalError() } }
    public var description: String { get { fatalError() } }
    public init(name: Notification.Name, object: Any?, userInfo: [AnyHashable : Any]?) { fatalError() }
    public var name: Notification.Name { fatalError() }
    public var object: Any? { fatalError() }
    public var userInfo: [AnyHashable : Any]? { fatalError() }
}

public extension NotificationCenter {
    public func addObserver(forName name: NSNotification.Name?, object obj: Any?, queue: OperationQueue?, using block: @escaping @Sendable (Notification) -> Void) -> NSObjectProtocol { fatalError() }
    public class var `default`: NotificationCenter { fatalError() }
    public func notifications(named name: Notification.Name, object: (any AnyObject & Sendable)?) -> NotificationCenter.Notifications { fatalError() }
    public func post(_ notification: Notification) { fatalError() }
    public func post(name aName: NSNotification.Name, object anObject: Any?) { fatalError() }
    public func post(name aName: NSNotification.Name, object anObject: Any?, userInfo aUserInfo: [AnyHashable : Any]?) { fatalError() }
    public func removeObserver(_ observer: Any) { fatalError() }
    public func removeObserver(_ observer: Any, name aName: NSNotification.Name?, object anObject: Any?) { fatalError() }
}

public extension NotificationCenter.Notifications {
    public func makeAsyncIterator() -> NotificationCenter.Notifications.Iterator { fatalError() }
}

public extension NotificationCenter.Notifications.Iterator {
    public func next() async -> Notification? { fatalError() }
}

public extension NotificationCenter.Publisher {
    public func allSatisfy(_ predicate: @escaping (NotificationCenter.Publisher.Output) -> Bool) -> Publishers.AllSatisfy<NotificationCenter.Publisher> { fatalError() }
    public func append(_ elements: NotificationCenter.Publisher.Output...) -> Publishers.Concatenate<NotificationCenter.Publisher, Publishers.Sequence<[NotificationCenter.Publisher.Output], NotificationCenter.Publisher.Failure>> { fatalError() }
    public func assertNoFailure(_ prefix: String, file: StaticString, line: UInt) -> Publishers.AssertNoFailure<NotificationCenter.Publisher> { fatalError() }
    public func assign<Root>(to keyPath: ReferenceWritableKeyPath<Root, NotificationCenter.Publisher.Output>, on object: Root) -> AnyCancellable { fatalError() }
    public func breakpoint(receiveSubscription: ((any Subscription) -> Bool)?, receiveOutput: ((NotificationCenter.Publisher.Output) -> Bool)?, receiveCompletion: ((Subscribers.Completion<NotificationCenter.Publisher.Failure>) -> Bool)?) -> Publishers.Breakpoint<NotificationCenter.Publisher> { fatalError() }
    public func breakpointOnError() -> Publishers.Breakpoint<NotificationCenter.Publisher> { fatalError() }
    public func buffer(size: Int, prefetch: Publishers.PrefetchStrategy, whenFull: Publishers.BufferingStrategy<NotificationCenter.Publisher.Failure>) -> Publishers.Buffer<NotificationCenter.Publisher> { fatalError() }
    public var center: NotificationCenter { fatalError() }
    public func collect() -> Publishers.Collect<NotificationCenter.Publisher> { fatalError() }
    public func collect(_ count: Int) -> Publishers.CollectByCount<NotificationCenter.Publisher> { fatalError() }
    public func collect<S>(_ strategy: Publishers.TimeGroupingStrategy<S>, options: S.SchedulerOptions?) -> Publishers.CollectByTime<NotificationCenter.Publisher, S> where S : Scheduler { fatalError() }
    public func compactMap<T>(_ transform: @escaping (NotificationCenter.Publisher.Output) -> T?) -> Publishers.CompactMap<NotificationCenter.Publisher, T> { fatalError() }
    public func contains(_ output: NotificationCenter.Publisher.Output) -> Publishers.Contains<NotificationCenter.Publisher> { fatalError() }
    public func contains(where predicate: @escaping (NotificationCenter.Publisher.Output) -> Bool) -> Publishers.ContainsWhere<NotificationCenter.Publisher> { fatalError() }
    public func count() -> Publishers.Count<NotificationCenter.Publisher> { fatalError() }
    public func debounce<S>(for dueTime: S.SchedulerTimeType.Stride, scheduler: S, options: S.SchedulerOptions?) -> Publishers.Debounce<NotificationCenter.Publisher, S> where S : Scheduler { fatalError() }
    public func delay<S>(for interval: S.SchedulerTimeType.Stride, tolerance: S.SchedulerTimeType.Stride?, scheduler: S, options: S.SchedulerOptions?) -> Publishers.Delay<NotificationCenter.Publisher, S> where S : Scheduler { fatalError() }
    public func drop(while predicate: @escaping (NotificationCenter.Publisher.Output) -> Bool) -> Publishers.DropWhile<NotificationCenter.Publisher> { fatalError() }
    public func dropFirst(_ count: Int) -> Publishers.Drop<NotificationCenter.Publisher> { fatalError() }
    public func eraseToAnyPublisher() -> AnyPublisher<NotificationCenter.Publisher.Output, NotificationCenter.Publisher.Failure> { fatalError() }
    public func filter(_ isIncluded: @escaping (NotificationCenter.Publisher.Output) -> Bool) -> Publishers.Filter<NotificationCenter.Publisher> { fatalError() }
    public func first() -> Publishers.First<NotificationCenter.Publisher> { fatalError() }
    public func first(where predicate: @escaping (NotificationCenter.Publisher.Output) -> Bool) -> Publishers.FirstWhere<NotificationCenter.Publisher> { fatalError() }
    public func handleEvents(receiveSubscription: ((any Subscription) -> Void)?, receiveOutput: ((NotificationCenter.Publisher.Output) -> Void)?, receiveCompletion: ((Subscribers.Completion<NotificationCenter.Publisher.Failure>) -> Void)?, receiveCancel: (() -> Void)?, receiveRequest: ((Subscribers.Demand) -> Void)?) -> Publishers.HandleEvents<NotificationCenter.Publisher> { fatalError() }
    public func ignoreOutput() -> Publishers.IgnoreOutput<NotificationCenter.Publisher> { fatalError() }
    public init(center: NotificationCenter, name: Notification.Name, object: AnyObject?) { fatalError() }
    public func last() -> Publishers.Last<NotificationCenter.Publisher> { fatalError() }
    public func last(where predicate: @escaping (NotificationCenter.Publisher.Output) -> Bool) -> Publishers.LastWhere<NotificationCenter.Publisher> { fatalError() }
    public func makeConnectable() -> Publishers.MakeConnectable<NotificationCenter.Publisher> { fatalError() }
    public func map<T>(_ keyPath: KeyPath<NotificationCenter.Publisher.Output, T>) -> Publishers.MapKeyPath<NotificationCenter.Publisher, T> { fatalError() }
    public func map<T0, T1>(_ keyPath0: KeyPath<NotificationCenter.Publisher.Output, T0>, _ keyPath1: KeyPath<NotificationCenter.Publisher.Output, T1>) -> Publishers.MapKeyPath2<NotificationCenter.Publisher, T0, T1> { fatalError() }
    public func map<T0, T1, T2>(_ keyPath0: KeyPath<NotificationCenter.Publisher.Output, T0>, _ keyPath1: KeyPath<NotificationCenter.Publisher.Output, T1>, _ keyPath2: KeyPath<NotificationCenter.Publisher.Output, T2>) -> Publishers.MapKeyPath3<NotificationCenter.Publisher, T0, T1, T2> { fatalError() }
    public func mapError<E>(_ transform: @escaping (NotificationCenter.Publisher.Failure) -> E) -> Publishers.MapError<NotificationCenter.Publisher, E> where E : Error { fatalError() }
    public func max(by areInIncreasingOrder: @escaping (NotificationCenter.Publisher.Output, NotificationCenter.Publisher.Output) -> Bool) -> Publishers.Comparison<NotificationCenter.Publisher> { fatalError() }
    public func measureInterval<S>(using scheduler: S, options: S.SchedulerOptions?) -> Publishers.MeasureInterval<NotificationCenter.Publisher, S> where S : Scheduler { fatalError() }
    public func merge(with other: NotificationCenter.Publisher) -> Publishers.MergeMany<NotificationCenter.Publisher> { fatalError() }
    public func min(by areInIncreasingOrder: @escaping (NotificationCenter.Publisher.Output, NotificationCenter.Publisher.Output) -> Bool) -> Publishers.Comparison<NotificationCenter.Publisher> { fatalError() }
    public var name: Notification.Name { fatalError() }
    public var object: AnyObject? { fatalError() }
    public func output(at index: Int) -> Publishers.Output<NotificationCenter.Publisher> { fatalError() }
    public func prefix(_ maxLength: Int) -> Publishers.Output<NotificationCenter.Publisher> { fatalError() }
    public func prefix<P>(untilOutputFrom publisher: P) -> Publishers.PrefixUntilOutput<NotificationCenter.Publisher, P> where P : Publisher { fatalError() }
    public func prefix(while predicate: @escaping (NotificationCenter.Publisher.Output) -> Bool) -> Publishers.PrefixWhile<NotificationCenter.Publisher> { fatalError() }
    public func prepend(_ elements: NotificationCenter.Publisher.Output...) -> Publishers.Concatenate<Publishers.Sequence<[NotificationCenter.Publisher.Output], NotificationCenter.Publisher.Failure>, NotificationCenter.Publisher> { fatalError() }
    public func print(_ prefix: String, to stream: (any TextOutputStream)?) -> Publishers.Print<NotificationCenter.Publisher> { fatalError() }
    public func receive<S>(on scheduler: S, options: S.SchedulerOptions?) -> Publishers.ReceiveOn<NotificationCenter.Publisher, S> where S : Scheduler { fatalError() }
    public func reduce<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, NotificationCenter.Publisher.Output) -> T) -> Publishers.Reduce<NotificationCenter.Publisher, T> { fatalError() }
    public func removeDuplicates() -> Publishers.RemoveDuplicates<NotificationCenter.Publisher> { fatalError() }
    public func removeDuplicates(by predicate: @escaping (NotificationCenter.Publisher.Output, NotificationCenter.Publisher.Output) -> Bool) -> Publishers.RemoveDuplicates<NotificationCenter.Publisher> { fatalError() }
    public func replaceEmpty(with output: NotificationCenter.Publisher.Output) -> Publishers.ReplaceEmpty<NotificationCenter.Publisher> { fatalError() }
    public func replaceError(with output: NotificationCenter.Publisher.Output) -> Publishers.ReplaceError<NotificationCenter.Publisher> { fatalError() }
    public func retry(_ retries: Int) -> Publishers.Retry<NotificationCenter.Publisher> { fatalError() }
    public func scan<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, NotificationCenter.Publisher.Output) -> T) -> Publishers.Scan<NotificationCenter.Publisher, T> { fatalError() }
    public func setFailureType<E>(to failureType: E.Type) -> Publishers.SetFailureType<NotificationCenter.Publisher, E> where E : Error { fatalError() }
    public func share() -> Publishers.Share<NotificationCenter.Publisher> { fatalError() }
    public func sink(receiveCompletion: @escaping (Subscribers.Completion<NotificationCenter.Publisher.Failure>) -> Void, receiveValue: @escaping (NotificationCenter.Publisher.Output) -> Void) -> AnyCancellable { fatalError() }
    public func sink(receiveValue: @escaping (NotificationCenter.Publisher.Output) -> Void) -> AnyCancellable { fatalError() }
    public func subscribe<S>(on scheduler: S, options: S.SchedulerOptions?) -> Publishers.SubscribeOn<NotificationCenter.Publisher, S> where S : Scheduler { fatalError() }
    public func throttle<S>(for interval: S.SchedulerTimeType.Stride, scheduler: S, latest: Bool) -> Publishers.Throttle<NotificationCenter.Publisher, S> where S : Scheduler { fatalError() }
    public func timeout<S>(_ interval: S.SchedulerTimeType.Stride, scheduler: S, options: S.SchedulerOptions?, customError: (() -> NotificationCenter.Publisher.Failure)?) -> Publishers.Timeout<NotificationCenter.Publisher, S> where S : Scheduler { fatalError() }
    public func tryAllSatisfy(_ predicate: @escaping (NotificationCenter.Publisher.Output) throws -> Bool) -> Publishers.TryAllSatisfy<NotificationCenter.Publisher> { fatalError() }
    public func tryCompactMap<T>(_ transform: @escaping (NotificationCenter.Publisher.Output) throws -> T?) -> Publishers.TryCompactMap<NotificationCenter.Publisher, T> { fatalError() }
    public func tryContains(where predicate: @escaping (NotificationCenter.Publisher.Output) throws -> Bool) -> Publishers.TryContainsWhere<NotificationCenter.Publisher> { fatalError() }
    public func tryDrop(while predicate: @escaping (NotificationCenter.Publisher.Output) throws -> Bool) -> Publishers.TryDropWhile<NotificationCenter.Publisher> { fatalError() }
    public func tryFilter(_ isIncluded: @escaping (NotificationCenter.Publisher.Output) throws -> Bool) -> Publishers.TryFilter<NotificationCenter.Publisher> { fatalError() }
    public func tryFirst(where predicate: @escaping (NotificationCenter.Publisher.Output) throws -> Bool) -> Publishers.TryFirstWhere<NotificationCenter.Publisher> { fatalError() }
    public func tryLast(where predicate: @escaping (NotificationCenter.Publisher.Output) throws -> Bool) -> Publishers.TryLastWhere<NotificationCenter.Publisher> { fatalError() }
    public func tryMap<T>(_ transform: @escaping (NotificationCenter.Publisher.Output) throws -> T) -> Publishers.TryMap<NotificationCenter.Publisher, T> { fatalError() }
    public func tryMax(by areInIncreasingOrder: @escaping (NotificationCenter.Publisher.Output, NotificationCenter.Publisher.Output) throws -> Bool) -> Publishers.TryComparison<NotificationCenter.Publisher> { fatalError() }
    public func tryMin(by areInIncreasingOrder: @escaping (NotificationCenter.Publisher.Output, NotificationCenter.Publisher.Output) throws -> Bool) -> Publishers.TryComparison<NotificationCenter.Publisher> { fatalError() }
    public func tryPrefix(while predicate: @escaping (NotificationCenter.Publisher.Output) throws -> Bool) -> Publishers.TryPrefixWhile<NotificationCenter.Publisher> { fatalError() }
    public func tryReduce<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, NotificationCenter.Publisher.Output) throws -> T) -> Publishers.TryReduce<NotificationCenter.Publisher, T> { fatalError() }
    public func tryRemoveDuplicates(by predicate: @escaping (NotificationCenter.Publisher.Output, NotificationCenter.Publisher.Output) throws -> Bool) -> Publishers.TryRemoveDuplicates<NotificationCenter.Publisher> { fatalError() }
    public func tryScan<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, NotificationCenter.Publisher.Output) throws -> T) -> Publishers.TryScan<NotificationCenter.Publisher, T> { fatalError() }
    public var values: AsyncPublisher<NotificationCenter.Publisher> { get { fatalError() } }
}

public extension NotificationQueue {
    public class var `default`: NotificationQueue { fatalError() }
    public func dequeueNotifications(matching notification: Notification, coalesceMask: Int) { fatalError() }
    public func enqueue(_ notification: Notification, postingStyle: NotificationQueue.PostingStyle) { fatalError() }
    public func enqueue(_ notification: Notification, postingStyle: NotificationQueue.PostingStyle, coalesceMask: NotificationQueue.NotificationCoalescing, forModes modes: [RunLoop.Mode]?) { fatalError() }
    public convenience init(notificationCenter: NotificationCenter) { fatalError() }
}

public extension NotificationQueue.NotificationCoalescing {
    public static var none: NotificationQueue.NotificationCoalescing { fatalError() }
    public static var onName: NotificationQueue.NotificationCoalescing { fatalError() }
    public static var onSender: NotificationQueue.NotificationCoalescing { fatalError() }
}

public extension NumberFormatStyleConfiguration.DecimalSeparatorDisplayStrategy {
    public static var always: NumberFormatStyleConfiguration.DecimalSeparatorDisplayStrategy { fatalError() }
    public static var automatic: NumberFormatStyleConfiguration.DecimalSeparatorDisplayStrategy { fatalError() }
    public var description: String { get { fatalError() } }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
}

public extension NumberFormatStyleConfiguration.Grouping {
    public static var automatic: NumberFormatStyleConfiguration.Grouping { fatalError() }
    public var description: String { get { fatalError() } }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public static var never: NumberFormatStyleConfiguration.Grouping { fatalError() }
}

public extension NumberFormatStyleConfiguration.Notation {
    public static var automatic: NumberFormatStyleConfiguration.Notation { fatalError() }
    public static var compactName: NumberFormatStyleConfiguration.Notation { fatalError() }
    public var description: String { get { fatalError() } }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public static var scientific: NumberFormatStyleConfiguration.Notation { fatalError() }
}

public extension NumberFormatStyleConfiguration.Precision {
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public static func fractionLength(_ length: Int) -> NumberFormatStyleConfiguration.Precision { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public static func integerAndFractionLength(integer: Int, fraction: Int) -> NumberFormatStyleConfiguration.Precision { fatalError() }
    public static func integerLength(_ length: Int) -> NumberFormatStyleConfiguration.Precision { fatalError() }
    public static func significantDigits(_ digits: Int) -> NumberFormatStyleConfiguration.Precision { fatalError() }
}

public extension NumberFormatter {
    public var allowsFloats: Bool { get { fatalError() } set { fatalError() } }
    public var alwaysShowsDecimalSeparator: Bool { get { fatalError() } set { fatalError() } }
    public var attributedStringForNil: NSAttributedString { get { fatalError() } set { fatalError() } }
    public var attributedStringForNotANumber: NSAttributedString { get { fatalError() } set { fatalError() } }
    public var attributedStringForZero: NSAttributedString { get { fatalError() } set { fatalError() } }
    public var currencyCode: String! { get { fatalError() } set { fatalError() } }
    public var currencyDecimalSeparator: String! { get { fatalError() } set { fatalError() } }
    public var currencyGroupingSeparator: String! { get { fatalError() } set { fatalError() } }
    public var currencySymbol: String! { get { fatalError() } set { fatalError() } }
    public var decimalSeparator: String! { get { fatalError() } set { fatalError() } }
    public class func defaultFormatterBehavior() -> NumberFormatter.Behavior { fatalError() }
    public var exponentSymbol: String! { get { fatalError() } set { fatalError() } }
    public var format: String { get { fatalError() } set { fatalError() } }
    public var formatWidth: Int { get { fatalError() } set { fatalError() } }
    public var formatterBehavior: NumberFormatter.Behavior { get { fatalError() } set { fatalError() } }
    public var formattingContext: Formatter.Context { get { fatalError() } set { fatalError() } }
    public var generatesDecimalNumbers: Bool { get { fatalError() } set { fatalError() } }
    public func getObjectValue(_ obj: AutoreleasingUnsafeMutablePointer<AnyObject?>?, for string: String, range rangep: UnsafeMutablePointer<NSRange>?) throws { fatalError() }
    public var groupingSeparator: String! { get { fatalError() } set { fatalError() } }
    public var groupingSize: Int { get { fatalError() } set { fatalError() } }
    public var hasThousandSeparators: Bool { get { fatalError() } set { fatalError() } }
    public var internationalCurrencySymbol: String! { get { fatalError() } set { fatalError() } }
    public var isLenient: Bool { get { fatalError() } set { fatalError() } }
    public var isPartialStringValidationEnabled: Bool { get { fatalError() } set { fatalError() } }
    public var locale: Locale! { get { fatalError() } set { fatalError() } }
    public class func localizedString(from num: NSNumber, number nstyle: NumberFormatter.Style) -> String { fatalError() }
    public var localizesFormat: Bool { get { fatalError() } set { fatalError() } }
    public var maximum: NSNumber? { get { fatalError() } set { fatalError() } }
    public var maximumFractionDigits: Int { get { fatalError() } set { fatalError() } }
    public var maximumIntegerDigits: Int { get { fatalError() } set { fatalError() } }
    public var maximumSignificantDigits: Int { get { fatalError() } set { fatalError() } }
    public var minimum: NSNumber? { get { fatalError() } set { fatalError() } }
    public var minimumFractionDigits: Int { get { fatalError() } set { fatalError() } }
    public var minimumGroupingDigits: Int { get { fatalError() } set { fatalError() } }
    public var minimumIntegerDigits: Int { get { fatalError() } set { fatalError() } }
    public var minimumSignificantDigits: Int { get { fatalError() } set { fatalError() } }
    public var minusSign: String! { get { fatalError() } set { fatalError() } }
    public var multiplier: NSNumber? { get { fatalError() } set { fatalError() } }
    public var negativeFormat: String! { get { fatalError() } set { fatalError() } }
    public var negativeInfinitySymbol: String { get { fatalError() } set { fatalError() } }
    public var negativePrefix: String! { get { fatalError() } set { fatalError() } }
    public var negativeSuffix: String! { get { fatalError() } set { fatalError() } }
    public var nilSymbol: String { get { fatalError() } set { fatalError() } }
    public var notANumberSymbol: String! { get { fatalError() } set { fatalError() } }
    public func number(from string: String) -> NSNumber? { fatalError() }
    public var numberStyle: NumberFormatter.Style { get { fatalError() } set { fatalError() } }
    public var paddingCharacter: String! { get { fatalError() } set { fatalError() } }
    public var paddingPosition: NumberFormatter.PadPosition { get { fatalError() } set { fatalError() } }
    public var perMillSymbol: String! { get { fatalError() } set { fatalError() } }
    public var percentSymbol: String! { get { fatalError() } set { fatalError() } }
    public var plusSign: String! { get { fatalError() } set { fatalError() } }
    public var positiveFormat: String! { get { fatalError() } set { fatalError() } }
    public var positiveInfinitySymbol: String { get { fatalError() } set { fatalError() } }
    public var positivePrefix: String! { get { fatalError() } set { fatalError() } }
    public var positiveSuffix: String! { get { fatalError() } set { fatalError() } }
    public var roundingBehavior: NSDecimalNumberHandler { get { fatalError() } set { fatalError() } }
    public var roundingIncrement: NSNumber! { get { fatalError() } set { fatalError() } }
    public var roundingMode: NumberFormatter.RoundingMode { get { fatalError() } set { fatalError() } }
    public var secondaryGroupingSize: Int { get { fatalError() } set { fatalError() } }
    public class func setDefaultFormatterBehavior(_ behavior: NumberFormatter.Behavior) { fatalError() }
    public func string(from number: NSNumber) -> String? { fatalError() }
    public var textAttributesForNegativeInfinity: [String : Any]? { get { fatalError() } set { fatalError() } }
    public var textAttributesForNegativeValues: [String : Any]? { get { fatalError() } set { fatalError() } }
    public var textAttributesForNil: [String : Any]? { get { fatalError() } set { fatalError() } }
    public var textAttributesForNotANumber: [String : Any]? { get { fatalError() } set { fatalError() } }
    public var textAttributesForPositiveInfinity: [String : Any]? { get { fatalError() } set { fatalError() } }
    public var textAttributesForPositiveValues: [String : Any]? { get { fatalError() } set { fatalError() } }
    public var textAttributesForZero: [String : Any]? { get { fatalError() } set { fatalError() } }
    public var thousandSeparator: String! { get { fatalError() } set { fatalError() } }
    public var usesGroupingSeparator: Bool { get { fatalError() } set { fatalError() } }
    public var usesSignificantDigits: Bool { get { fatalError() } set { fatalError() } }
    public var zeroSymbol: String? { get { fatalError() } set { fatalError() } }
}

public extension OperatingSystemVersion {
    public init(majorVersion: Int, minorVersion: Int, patchVersion: Int) { fatalError() }
    public var majorVersion: Int { fatalError() }
    public var minorVersion: Int { fatalError() }
    public var patchVersion: Int { fatalError() }
}

public extension Operation {
    public func addDependency(_ op: Operation) { fatalError() }
    public func cancel() { fatalError() }
    public var completionBlock: (@Sendable () -> Void)? { get { fatalError() } set { fatalError() } }
    public var dependencies: [Operation] { get { fatalError() } }
    public var isAsynchronous: Bool { get { fatalError() } }
    public var isCancelled: Bool { get { fatalError() } }
    public var isConcurrent: Bool { get { fatalError() } }
    public var isExecuting: Bool { get { fatalError() } }
    public var isFinished: Bool { get { fatalError() } }
    public var isReady: Bool { get { fatalError() } }
    public func main() { fatalError() }
    public var name: String? { get { fatalError() } set { fatalError() } }
    public var qualityOfService: QualityOfService { get { fatalError() } set { fatalError() } }
    public var queuePriority: Operation.QueuePriority { get { fatalError() } set { fatalError() } }
    public func removeDependency(_ op: Operation) { fatalError() }
    public func start() { fatalError() }
    public var threadPriority: Double { get { fatalError() } set { fatalError() } }
    public func waitUntilFinished() { fatalError() }
}

public extension OperationQueue {
    public func addBarrierBlock(_ barrier: @escaping @Sendable () -> Void) { fatalError() }
    public func addOperation(_ block: @escaping @Sendable () -> Void) { fatalError() }
    public func addOperations(_ ops: [Operation], waitUntilFinished wait: Bool) { fatalError() }
    public func cancelAllOperations() { fatalError() }
    public class var current: OperationQueue? { fatalError() }
    public class var defaultMaxConcurrentOperationCount: Int { fatalError() }
    public var isSuspended: Bool { get { fatalError() } set { fatalError() } }
    public class var main: OperationQueue { fatalError() }
    public var maxConcurrentOperationCount: Int { get { fatalError() } set { fatalError() } }
    public var minimumTolerance: OperationQueue.SchedulerTimeType.Stride { get { fatalError() } }
    public var name: String? { get { fatalError() } set { fatalError() } }
    public var now: OperationQueue.SchedulerTimeType { get { fatalError() } }
    public var operationCount: Int { get { fatalError() } }
    public var operations: [Operation] { get { fatalError() } }
    public var progress: Progress { get { fatalError() } }
    public var qualityOfService: QualityOfService { get { fatalError() } set { fatalError() } }
    public func schedule(_ action: @escaping () -> Void) { fatalError() }
    public func schedule(after date: OperationQueue.SchedulerTimeType, _ action: @escaping () -> Void) { fatalError() }
    public func schedule(after date: OperationQueue.SchedulerTimeType, tolerance: OperationQueue.SchedulerTimeType.Stride, _ action: @escaping () -> Void) { fatalError() }
    public func schedule(after date: OperationQueue.SchedulerTimeType, tolerance: OperationQueue.SchedulerTimeType.Stride, options: OperationQueue.SchedulerOptions?, _ action: @escaping () -> Void) { fatalError() }
    public func schedule(options: OperationQueue.SchedulerOptions?, _ action: @escaping () -> Void) { fatalError() }
    // UNPARSED var: unowned(unsafe) var underlyingQueue: dispatch_queue_t? { get set }
    public func waitUntilAllOperationsAreFinished() { fatalError() }
}

public extension OperationQueue.SchedulerTimeType {
    public static prefix func ...(minimum: Self) -> PartialRangeFrom<Self> { fatalError() }
    public static func ...(minimum: Self, maximum: Self) -> ClosedRange<Self> { fatalError() }
    public static prefix func ..<(maximum: Self) -> PartialRangeUpTo<Self> { fatalError() }
    public func advanced(by n: OperationQueue.SchedulerTimeType.Stride) -> OperationQueue.SchedulerTimeType { fatalError() }
    public var date: Date { fatalError() }
    public func distance(to other: OperationQueue.SchedulerTimeType) -> OperationQueue.SchedulerTimeType.Stride { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(_ date: Date) { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
}

public extension OperationQueue.SchedulerTimeType.Stride {
    public static func *(lhs: OperationQueue.SchedulerTimeType.Stride, rhs: OperationQueue.SchedulerTimeType.Stride) -> OperationQueue.SchedulerTimeType.Stride { fatalError() }
    public static func *=(lhs: inout OperationQueue.SchedulerTimeType.Stride, rhs: OperationQueue.SchedulerTimeType.Stride) { fatalError() }
    public static prefix func +(x: Self) -> Self { fatalError() }
    public static func +(lhs: OperationQueue.SchedulerTimeType.Stride, rhs: OperationQueue.SchedulerTimeType.Stride) -> OperationQueue.SchedulerTimeType.Stride { fatalError() }
    public static func +=(lhs: inout OperationQueue.SchedulerTimeType.Stride, rhs: OperationQueue.SchedulerTimeType.Stride) { fatalError() }
    public static prefix func -(operand: Self) -> Self { fatalError() }
    public static func -(lhs: OperationQueue.SchedulerTimeType.Stride, rhs: OperationQueue.SchedulerTimeType.Stride) -> OperationQueue.SchedulerTimeType.Stride { fatalError() }
    public static func -=(lhs: inout OperationQueue.SchedulerTimeType.Stride, rhs: OperationQueue.SchedulerTimeType.Stride) { fatalError() }
    public static prefix func ...(minimum: Self) -> PartialRangeFrom<Self> { fatalError() }
    public static func ...(minimum: Self, maximum: Self) -> ClosedRange<Self> { fatalError() }
    public static prefix func ..<(maximum: Self) -> PartialRangeUpTo<Self> { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(_ timeInterval: TimeInterval) { fatalError() }
    public init?<T>(exactly source: T) where T : BinaryInteger { fatalError() }
    public init(floatLiteral value: TimeInterval) { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(integerLiteral value: TimeInterval) { fatalError() }
    public var magnitude: TimeInterval { fatalError() }
    public static func microseconds(_ us: Int) -> OperationQueue.SchedulerTimeType.Stride { fatalError() }
    public static func milliseconds(_ ms: Int) -> OperationQueue.SchedulerTimeType.Stride { fatalError() }
    public static func nanoseconds(_ ns: Int) -> OperationQueue.SchedulerTimeType.Stride { fatalError() }
    public mutating func negate() { fatalError() }
    public static func seconds(_ s: Double) -> OperationQueue.SchedulerTimeType.Stride { fatalError() }
    public var timeInterval: TimeInterval { get { fatalError() } }
    public static var zero: Self { fatalError() }
}

public extension OutputStream {
    public var hasSpaceAvailable: Bool { get { fatalError() } }
    public convenience init?(URL url: URL, append shouldAppend: Bool) { fatalError() }
    public convenience init(toBuffer buffer: UnsafeMutablePointer<UInt8>, capacity: Int) { fatalError() }
    public convenience init?(toFileAtPath path: String, append shouldAppend: Bool) { fatalError() }
    public convenience init(toMemory: ()) { fatalError() }
    public convenience init?(url: URL, append shouldAppend: Bool) { fatalError() }
    public class func toMemory() -> Self { fatalError() }
    public func write(_ buffer: UnsafePointer<UInt8>, maxLength len: Int) -> Int { fatalError() }
}

public extension POSIXError {
    public static var E2BIG: POSIXErrorCode { fatalError() }
    public static var EACCES: POSIXErrorCode { fatalError() }
    public static var EADDRINUSE: POSIXErrorCode { fatalError() }
    public static var EADDRNOTAVAIL: POSIXErrorCode { fatalError() }
    public static var EAFNOSUPPORT: POSIXErrorCode { fatalError() }
    public static var EAGAIN: POSIXErrorCode { fatalError() }
    public static var EALREADY: POSIXErrorCode { fatalError() }
    public static var EAUTH: POSIXErrorCode { fatalError() }
    public static var EBADARCH: POSIXErrorCode { fatalError() }
    public static var EBADEXEC: POSIXErrorCode { fatalError() }
    public static var EBADF: POSIXErrorCode { fatalError() }
    public static var EBADMACHO: POSIXErrorCode { fatalError() }
    public static var EBADMSG: POSIXErrorCode { fatalError() }
    public static var EBADRPC: POSIXErrorCode { fatalError() }
    public static var EBUSY: POSIXErrorCode { fatalError() }
    public static var ECANCELED: POSIXErrorCode { fatalError() }
    public static var ECHILD: POSIXErrorCode { fatalError() }
    public static var ECONNABORTED: POSIXErrorCode { fatalError() }
    public static var ECONNREFUSED: POSIXErrorCode { fatalError() }
    public static var ECONNRESET: POSIXErrorCode { fatalError() }
    public static var EDEADLK: POSIXErrorCode { fatalError() }
    public static var EDESTADDRREQ: POSIXErrorCode { fatalError() }
    public static var EDEVERR: POSIXErrorCode { fatalError() }
    public static var EDOM: POSIXErrorCode { fatalError() }
    public static var EDQUOT: POSIXErrorCode { fatalError() }
    public static var EEXIST: POSIXErrorCode { fatalError() }
    public static var EFAULT: POSIXErrorCode { fatalError() }
    public static var EFBIG: POSIXErrorCode { fatalError() }
    public static var EFTYPE: POSIXErrorCode { fatalError() }
    public static var EHOSTDOWN: POSIXErrorCode { fatalError() }
    public static var EHOSTUNREACH: POSIXErrorCode { fatalError() }
    public static var EIDRM: POSIXErrorCode { fatalError() }
    public static var EILSEQ: POSIXErrorCode { fatalError() }
    public static var EINPROGRESS: POSIXErrorCode { fatalError() }
    public static var EINTR: POSIXErrorCode { fatalError() }
    public static var EINVAL: POSIXErrorCode { fatalError() }
    public static var EIO: POSIXErrorCode { fatalError() }
    public static var EISCONN: POSIXErrorCode { fatalError() }
    public static var EISDIR: POSIXErrorCode { fatalError() }
    public static var ELOOP: POSIXErrorCode { fatalError() }
    public static var EMFILE: POSIXErrorCode { fatalError() }
    public static var EMLINK: POSIXErrorCode { fatalError() }
    public static var EMSGSIZE: POSIXErrorCode { fatalError() }
    public static var EMULTIHOP: POSIXErrorCode { fatalError() }
    public static var ENAMETOOLONG: POSIXErrorCode { fatalError() }
    public static var ENEEDAUTH: POSIXErrorCode { fatalError() }
    public static var ENETDOWN: POSIXErrorCode { fatalError() }
    public static var ENETRESET: POSIXErrorCode { fatalError() }
    public static var ENETUNREACH: POSIXErrorCode { fatalError() }
    public static var ENFILE: POSIXErrorCode { fatalError() }
    public static var ENOATTR: POSIXErrorCode { fatalError() }
    public static var ENOBUFS: POSIXErrorCode { fatalError() }
    public static var ENODATA: POSIXErrorCode { fatalError() }
    public static var ENODEV: POSIXErrorCode { fatalError() }
    public static var ENOENT: POSIXErrorCode { fatalError() }
    public static var ENOEXEC: POSIXErrorCode { fatalError() }
    public static var ENOLCK: POSIXErrorCode { fatalError() }
    public static var ENOLINK: POSIXErrorCode { fatalError() }
    public static var ENOMEM: POSIXErrorCode { fatalError() }
    public static var ENOMSG: POSIXErrorCode { fatalError() }
    public static var ENOPOLICY: POSIXErrorCode { fatalError() }
    public static var ENOPROTOOPT: POSIXErrorCode { fatalError() }
    public static var ENOSPC: POSIXErrorCode { fatalError() }
    public static var ENOSR: POSIXErrorCode { fatalError() }
    public static var ENOSTR: POSIXErrorCode { fatalError() }
    public static var ENOSYS: POSIXErrorCode { fatalError() }
    public static var ENOTBLK: POSIXErrorCode { fatalError() }
    public static var ENOTCONN: POSIXErrorCode { fatalError() }
    public static var ENOTDIR: POSIXErrorCode { fatalError() }
    public static var ENOTEMPTY: POSIXErrorCode { fatalError() }
    public static var ENOTRECOVERABLE: POSIXErrorCode { fatalError() }
    public static var ENOTSOCK: POSIXErrorCode { fatalError() }
    public static var ENOTSUP: POSIXErrorCode { fatalError() }
    public static var ENOTTY: POSIXErrorCode { fatalError() }
    public static var ENXIO: POSIXErrorCode { fatalError() }
    public static var EOVERFLOW: POSIXErrorCode { fatalError() }
    public static var EOWNERDEAD: POSIXErrorCode { fatalError() }
    public static var EPERM: POSIXErrorCode { fatalError() }
    public static var EPFNOSUPPORT: POSIXErrorCode { fatalError() }
    public static var EPIPE: POSIXErrorCode { fatalError() }
    public static var EPROCLIM: POSIXErrorCode { fatalError() }
    public static var EPROCUNAVAIL: POSIXErrorCode { fatalError() }
    public static var EPROGMISMATCH: POSIXErrorCode { fatalError() }
    public static var EPROGUNAVAIL: POSIXErrorCode { fatalError() }
    public static var EPROTO: POSIXErrorCode { fatalError() }
    public static var EPROTONOSUPPORT: POSIXErrorCode { fatalError() }
    public static var EPROTOTYPE: POSIXErrorCode { fatalError() }
    public static var EPWROFF: POSIXErrorCode { fatalError() }
    public static var EQFULL: POSIXErrorCode { fatalError() }
    public static var ERANGE: POSIXErrorCode { fatalError() }
    public static var EREMOTE: POSIXErrorCode { fatalError() }
    public static var EROFS: POSIXErrorCode { fatalError() }
    public static var ERPCMISMATCH: POSIXErrorCode { fatalError() }
    public static var ESHLIBVERS: POSIXErrorCode { fatalError() }
    public static var ESHUTDOWN: POSIXErrorCode { fatalError() }
    public static var ESOCKTNOSUPPORT: POSIXErrorCode { fatalError() }
    public static var ESPIPE: POSIXErrorCode { fatalError() }
    public static var ESRCH: POSIXErrorCode { fatalError() }
    public static var ESTALE: POSIXErrorCode { fatalError() }
    public static var ETIME: POSIXErrorCode { fatalError() }
    public static var ETIMEDOUT: POSIXErrorCode { fatalError() }
    public static var ETOOMANYREFS: POSIXErrorCode { fatalError() }
    public static var ETXTBSY: POSIXErrorCode { fatalError() }
    public static var EUSERS: POSIXErrorCode { fatalError() }
    public static var EWOULDBLOCK: POSIXErrorCode { fatalError() }
    public static var EXDEV: POSIXErrorCode { fatalError() }
    public var code: Self.Code { get { fatalError() } }
    public var errorCode: Int { get { fatalError() } }
    public static var errorDomain: String { fatalError() }
    public var errorUserInfo: [String : Any] { get { fatalError() } }
    public init(_ code: Self.Code, userInfo: [String : Any]) { fatalError() }
    public var localizedDescription: String { get { fatalError() } }
    public var userInfo: [String : Any] { get { fatalError() } }
}

public extension ParseStrategy {
    public static var dateTime: Date.FormatStyle { fatalError() }
    public static var iso8601: Date.ISO8601FormatStyle { fatalError() }
    public static var url: URL.ParseStrategy { fatalError() }
}

public extension ParseableFormatStyle {
    public static func currency(code: String) -> Self { fatalError() }
    public static var dateTime: Date.FormatStyle { fatalError() }
    public static var iso8601: Date.ISO8601FormatStyle { fatalError() }
    public static func name(style: PersonNameComponents.FormatStyle.Style) -> Self { fatalError() }
    public static var number: Decimal.FormatStyle { fatalError() }
    public static var percent: Decimal.FormatStyle.Percent { fatalError() }
    public static var url: URL.FormatStyle { fatalError() }
}

public extension PersonNameComponents {
    public var customMirror: Mirror { get { fatalError() } }
    public var debugDescription: String { get { fatalError() } }
    public var description: String { get { fatalError() } }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public var familyName: String? { get { fatalError() } set { fatalError() } }
    public func formatted() -> String { fatalError() }
    public var givenName: String? { get { fatalError() } set { fatalError() } }
    public init(_ value: String) throws { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(namePrefix: String?, givenName: String?, middleName: String?, familyName: String?, nameSuffix: String?, nickname: String?, phoneticRepresentation: PersonNameComponents?) { fatalError() }
    public var middleName: String? { get { fatalError() } set { fatalError() } }
    public var namePrefix: String? { get { fatalError() } set { fatalError() } }
    public var nameSuffix: String? { get { fatalError() } set { fatalError() } }
    public var nickname: String? { get { fatalError() } set { fatalError() } }
    public var phoneticRepresentation: PersonNameComponents? { get { fatalError() } set { fatalError() } }
}

public extension PersonNameComponents.AttributedStyle {
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func format(_ value: PersonNameComponents) -> AttributedString { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(style: PersonNameComponents.FormatStyle.Style, locale: Locale) { fatalError() }
    public var locale: Locale { fatalError() }
    public func locale(_ locale: Locale) -> PersonNameComponents.AttributedStyle { fatalError() }
    public var style: PersonNameComponents.FormatStyle.Style { fatalError() }
}

public extension PersonNameComponents.FormatStyle {
    public var attributed: PersonNameComponents.AttributedStyle { get { fatalError() } }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func format(_ value: PersonNameComponents) -> String { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(style: PersonNameComponents.FormatStyle.Style, locale: Locale) { fatalError() }
    public var locale: Locale { fatalError() }
    public func locale(_ locale: Locale) -> PersonNameComponents.FormatStyle { fatalError() }
    public static func name(style: PersonNameComponents.FormatStyle.Style) -> Self { fatalError() }
    public var style: PersonNameComponents.FormatStyle.Style { fatalError() }
}

public extension PersonNameComponents.FormatStyle.Style {
    public var rawValue: Int { get { fatalError() } }
}

public extension PersonNameComponents.ParseStrategy {
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public func parse(_ value: String) throws -> PersonNameComponents { fatalError() }
}

public extension PersonNameComponentsFormatter {
    public func annotatedString(from components: PersonNameComponents) -> NSAttributedString { fatalError() }
    public func getObjectValue(_ obj: AutoreleasingUnsafeMutablePointer<AnyObject?>?, for string: String, errorDescription error: AutoreleasingUnsafeMutablePointer<NSString?>?) -> Bool { fatalError() }
    public var isPhonetic: Bool { get { fatalError() } set { fatalError() } }
    public var locale: Locale! { get { fatalError() } set { fatalError() } }
    public class func localizedString(from components: PersonNameComponents, style nameFormatStyle: PersonNameComponentsFormatter.Style, options nameOptions: PersonNameComponentsFormatter.Options) -> String { fatalError() }
    public func personNameComponents(from string: String) -> PersonNameComponents? { fatalError() }
    public func string(from components: PersonNameComponents) -> String { fatalError() }
    public var style: PersonNameComponentsFormatter.Style { get { fatalError() } set { fatalError() } }
}

public extension PersonNameComponentsFormatter.Options {
    public static var phonetic: PersonNameComponentsFormatter.Options { fatalError() }
}

public extension Pipe {
    public var fileHandleForReading: FileHandle { get { fatalError() } }
    public var fileHandleForWriting: FileHandle { get { fatalError() } }
}

public extension Port {
    public func delegate() -> (any PortDelegate)? { fatalError() }
    public class var didBecomeInvalidNotification: NSNotification.Name { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public func invalidate() { fatalError() }
    public var isValid: Bool { get { fatalError() } }
    public func remove(from runLoop: RunLoop, forMode mode: RunLoop.Mode) { fatalError() }
    public var reservedSpaceLength: Int { get { fatalError() } }
    public func schedule(in runLoop: RunLoop, forMode mode: RunLoop.Mode) { fatalError() }
    public func send(before limitDate: Date, components: NSMutableArray?, from receivePort: Port?, reserved headerSpaceReserved: Int) -> Bool { fatalError() }
    public func send(before limitDate: Date, msgid msgID: Int, components: NSMutableArray?, from receivePort: Port?, reserved headerSpaceReserved: Int) -> Bool { fatalError() }
    public func setDelegate(_ anObject: (any PortDelegate)?) { fatalError() }
}

public extension PortMessage {
    public var components: [Any]? { get { fatalError() } }
    public convenience init(send sendPort: Port?, receive replyPort: Port?, components: [Any]?) { fatalError() }
    public convenience init(sendPort: Port?, receivePort replyPort: Port?, components: [Any]?) { fatalError() }
    public var msgid: UInt32 { get { fatalError() } set { fatalError() } }
    public var receivePort: Port? { get { fatalError() } }
    public func send(before date: Date) -> Bool { fatalError() }
    public var sendPort: Port? { get { fatalError() } }
}

public extension Predicate {
    public var debugDescription: String { get { fatalError() } }
    public var description: String { get { fatalError() } }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func evaluate(_ input: repeat each Input) throws -> Bool { fatalError() }
    public var expression: any StandardPredicateExpression<Bool> { fatalError() }
    public static var `false`: Predicate<repeat each Input> { fatalError() }
    public init(_ builder: (repeat PredicateExpressions.Variable<each Input>) -> any StandardPredicateExpression<Bool>) { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public static var `true`: Predicate<repeat each Input> { fatalError() }
    public var variable: (repeat PredicateExpressions.Variable<each Input>) { fatalError() }
}

public extension PredicateBindings {
    public func binding<T>(_ variable: PredicateExpressions.Variable<T>, to value: T) -> PredicateBindings { fatalError() }
    public init<each T>(_ value: repeat (PredicateExpressions.Variable<each T>, each T)) { fatalError() }
    public subscript<T>(variable: PredicateExpressions.Variable<T>) -> T? { get { fatalError() } set { fatalError() } }
}

public extension PredicateCodableConfiguration {
    public mutating func allow(_ other: PredicateCodableConfiguration) { fatalError() }
    public mutating func allowKeyPath(_ keyPath: any AnyKeyPath & Sendable, identifier: String) { fatalError() }
    public mutating func allowKeyPathsForPropertiesProvided<T>(by type: T.Type, recursive: Bool) where T : PredicateCodableKeyPathProviding { fatalError() }
    public mutating func allowPartialType(_ type: any Any.Type, identifier: String) { fatalError() }
    public mutating func allowType(_ type: any Any.Type, identifier: String?) { fatalError() }
    public var debugDescription: String { get { fatalError() } }
    public mutating func disallowKeyPath(_ keyPath: any AnyKeyPath & Sendable) { fatalError() }
    public mutating func disallowKeyPathsForPropertiesProvided<T>(by type: T.Type, recursive: Bool) where T : PredicateCodableKeyPathProviding { fatalError() }
    public mutating func disallowPartialType(_ type: any Any.Type) { fatalError() }
    public mutating func disallowType(_ type: any Any.Type) { fatalError() }
    public static var standardConfiguration: PredicateCodableConfiguration { fatalError() }
}

public extension PredicateError {
    public var debugDescription: String { get { fatalError() } }
    public static var forceCastFailure: PredicateError { fatalError() }
    public static var forceUnwrapFailure: PredicateError { fatalError() }
    public static var invalidInput: PredicateError { fatalError() }
    public var localizedDescription: String { get { fatalError() } }
    public static var undefinedVariable: PredicateError { fatalError() }
}

public extension PredicateExpressions {
    public static func build_NilLiteral<Wrapped>() -> PredicateExpressions.NilLiteral<Wrapped> { fatalError() }
    public static func build_UnaryMinus<T>(_ inner: T) -> PredicateExpressions.UnaryMinus<T> where T : PredicateExpression, T.Output : SignedNumeric { fatalError() }
}

public extension PredicateExpressions.Arithmetic {
    public var lhs: LHS { fatalError() }
    public var op: PredicateExpressions.ArithmeticOperator { fatalError() }
    public var rhs: RHS { fatalError() }
}

public extension PredicateExpressions.ClosedRange {
    public var lower: LHS { fatalError() }
    public var upper: RHS { fatalError() }
}

public extension PredicateExpressions.CollectionContainsCollection {
    public var base: Base { fatalError() }
    public var other: Other { fatalError() }
}

public extension PredicateExpressions.CollectionIndexSubscript {
    public var index: Index { fatalError() }
    public var wrapped: Wrapped { fatalError() }
}

public extension PredicateExpressions.CollectionRangeSubscript {
    public var range: Range { fatalError() }
    public var wrapped: Wrapped { fatalError() }
}

public extension PredicateExpressions.Comparison {
    public var lhs: LHS { fatalError() }
    public var op: PredicateExpressions.ComparisonOperator { fatalError() }
    public var rhs: RHS { fatalError() }
}

public extension PredicateExpressions.Conditional {
    public var falseBranch: Else { fatalError() }
    public var test: Test { fatalError() }
    public var trueBranch: If { fatalError() }
}

public extension PredicateExpressions.ConditionalCast {
    public var input: Input { fatalError() }
}

public extension PredicateExpressions.Conjunction {
    public var lhs: LHS { fatalError() }
    public var rhs: RHS { fatalError() }
}

public extension PredicateExpressions.DictionaryKeyDefaultValueSubscript {
    public var `default`: Default { fatalError() }
    public var key: Key { fatalError() }
    public var wrapped: Wrapped { fatalError() }
}

public extension PredicateExpressions.DictionaryKeySubscript {
    public var key: Key { fatalError() }
    public var wrapped: Wrapped { fatalError() }
}

public extension PredicateExpressions.Disjunction {
    public var lhs: LHS { fatalError() }
    public var rhs: RHS { fatalError() }
}

public extension PredicateExpressions.Equal {
    public var lhs: LHS { fatalError() }
    public var rhs: RHS { fatalError() }
}

public extension PredicateExpressions.ExpressionEvaluate {
    public var expression: Transformation { fatalError() }
}

public extension PredicateExpressions.Filter {
    public var filter: RHS { fatalError() }
    public var sequence: LHS { fatalError() }
}

public extension PredicateExpressions.FloatDivision {
    public var lhs: LHS { fatalError() }
    public var rhs: RHS { fatalError() }
}

public extension PredicateExpressions.ForceCast {
    public var input: Input { fatalError() }
}

public extension PredicateExpressions.ForcedUnwrap {
    public var inner: Inner { fatalError() }
}

public extension PredicateExpressions.IntDivision {
    public var lhs: LHS { fatalError() }
    public var rhs: RHS { fatalError() }
}

public extension PredicateExpressions.IntRemainder {
    public var lhs: LHS { fatalError() }
    public var rhs: RHS { fatalError() }
}

public extension PredicateExpressions.KeyPath {
    public var kind: PredicateExpressions.KeyPath<Root, Output>.CommonKeyPathKind? { get { fatalError() } }
    public var root: Root { fatalError() }
}

public extension PredicateExpressions.Negation {
    public var wrapped: Wrapped { fatalError() }
}

public extension PredicateExpressions.NilCoalesce {
    public var lhs: LHS { fatalError() }
    public var rhs: RHS { fatalError() }
}

public extension PredicateExpressions.NotEqual {
    public var lhs: LHS { fatalError() }
    public var rhs: RHS { fatalError() }
}

public extension PredicateExpressions.OptionalFlatMap {
    public var transform: RHS { fatalError() }
    public var variable: PredicateExpressions.Variable<Wrapped> { fatalError() }
    public var wrapped: LHS { fatalError() }
}

public extension PredicateExpressions.PredicateEvaluate {
    public var predicate: Condition { fatalError() }
}

public extension PredicateExpressions.PredicateRegex {
    public var regex: Regex<AnyRegexOutput> { get { fatalError() } }
    public var stringRepresentation: String { fatalError() }
}

public extension PredicateExpressions.Range {
    public var lower: LHS { fatalError() }
    public var upper: RHS { fatalError() }
}

public extension PredicateExpressions.RangeExpressionContains {
    public var element: Element { fatalError() }
    public var range: RangeExpression { fatalError() }
}

public extension PredicateExpressions.SequenceAllSatisfy {
    public var sequence: LHS { fatalError() }
    public var test: RHS { fatalError() }
}

public extension PredicateExpressions.SequenceContains {
    public var element: RHS { fatalError() }
    public var sequence: LHS { fatalError() }
}

public extension PredicateExpressions.SequenceContainsWhere {
    public var sequence: LHS { fatalError() }
    public var test: RHS { fatalError() }
}

public extension PredicateExpressions.SequenceMaximum {
    public var elements: Elements { fatalError() }
}

public extension PredicateExpressions.SequenceMinimum {
    public var elements: Elements { fatalError() }
}

public extension PredicateExpressions.SequenceStartsWith {
    public var base: Base { fatalError() }
    public var prefix: Prefix { fatalError() }
}

public extension PredicateExpressions.StringCaseInsensitiveCompare {
    public var other: Other { fatalError() }
    public var root: Root { fatalError() }
}

public extension PredicateExpressions.StringContainsRegex {
    public var regex: Regex { fatalError() }
}

public extension PredicateExpressions.StringLocalizedCompare {
    public var other: Other { fatalError() }
    public var root: Root { fatalError() }
}

public extension PredicateExpressions.StringLocalizedStandardContains {
    public var other: Other { fatalError() }
    public var root: Root { fatalError() }
}

public extension PredicateExpressions.TypeCheck {
    public var input: Input { fatalError() }
}

public extension PredicateExpressions.UnaryMinus {
    public var wrapped: Wrapped { fatalError() }
}

public extension PredicateExpressions.Value {
    public var value: Output { fatalError() }
}

public extension PredicateExpressions.Variable {
    public var key: PredicateExpressions.VariableID { fatalError() }
}

public extension PresentationIntent {
    public var components: [PresentationIntent.IntentType] { fatalError() }
    public var count: Int { get { fatalError() } }
    public var debugDescription: String { get { fatalError() } }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public var indentationLevel: Int { get { fatalError() } }
    public init(_ kind: PresentationIntent.Kind, identity: Int, parent: PresentationIntent?) { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(types: [PresentationIntent.IntentType]) { fatalError() }
    public var isValid: Bool { get { fatalError() } }
}

public extension PresentationIntent.IntentType {
    public var debugDescription: String { get { fatalError() } }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public var identity: Int { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public var kind: PresentationIntent.Kind { fatalError() }
}

public extension PresentationIntent.TableColumn {
    public var alignment: PresentationIntent.TableColumn.Alignment { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(alignment: PresentationIntent.TableColumn.Alignment) { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
}

public extension PresentationIntent.TableColumn.Alignment {
    public var rawValue: Int { get { fatalError() } }
}

public extension Process {
    public var currentDirectoryURL: URL? { get { fatalError() } set { fatalError() } }
    public class var didTerminateNotification: NSNotification.Name { fatalError() }
    public var executableURL: URL? { get { fatalError() } set { fatalError() } }
    public var launchRequirementData: Data? { get { fatalError() } set { fatalError() } }
    public var qualityOfService: QualityOfService { get { fatalError() } set { fatalError() } }
    public func resume() -> Bool { fatalError() }
    public func run() throws { fatalError() }
    public class func run(_ url: URL, arguments: [String], terminationHandler: (@Sendable (Process) -> Void)?) throws -> Process { fatalError() }
    public func suspend() -> Bool { fatalError() }
}

public extension ProcessInfo {
    public var activeProcessorCount: Int { get { fatalError() } }
    public var arguments: [String] { get { fatalError() } }
    public var automaticTerminationSupportEnabled: Bool { get { fatalError() } set { fatalError() } }
    public func beginActivity(options: ProcessInfo.ActivityOptions, reason: String) -> NSObjectProtocol { fatalError() }
    public func disableAutomaticTermination(_ reason: String) { fatalError() }
    public func disableSuddenTermination() { fatalError() }
    public func enableAutomaticTermination(_ reason: String) { fatalError() }
    public func enableSuddenTermination() { fatalError() }
    public func endActivity(_ activity: NSObjectProtocol) { fatalError() }
    public var environment: [String : String] { get { fatalError() } }
    public var fullUserName: String { get { fatalError() } }
    public var globallyUniqueString: String { get { fatalError() } }
    public var hostName: String { get { fatalError() } }
    public var isLowPowerModeEnabled: Bool { get { fatalError() } }
    public var isMacCatalystApp: Bool { get { fatalError() } }
    public func isOperatingSystemAtLeast(_ version: OperatingSystemVersion) -> Bool { fatalError() }
    public var isiOSAppOnMac: Bool { get { fatalError() } }
    public func operatingSystem() -> Int { fatalError() }
    public func operatingSystemName() -> String { fatalError() }
    public var operatingSystemVersion: OperatingSystemVersion { get { fatalError() } }
    public var operatingSystemVersionString: String { get { fatalError() } }
    public func performActivity(options: ProcessInfo.ActivityOptions, reason: String, using block: @escaping () -> Void) { fatalError() }
    public var physicalMemory: UInt64 { get { fatalError() } }
    public var processIdentifier: Int32 { get { fatalError() } }
    public class var processInfo: ProcessInfo { fatalError() }
    public var processName: String { get { fatalError() } set { fatalError() } }
    public var processorCount: Int { get { fatalError() } }
    public var systemUptime: TimeInterval { get { fatalError() } }
    public var thermalState: ProcessInfo.ThermalState { get { fatalError() } }
    public class var thermalStateDidChangeNotification: NSNotification.Name { fatalError() }
    public var userName: String { get { fatalError() } }
}

public extension ProcessInfo.ActivityOptions {
    public static var animationTrackingEnabled: ProcessInfo.ActivityOptions { fatalError() }
    public static var automaticTerminationDisabled: ProcessInfo.ActivityOptions { fatalError() }
    public static var background: ProcessInfo.ActivityOptions { fatalError() }
    public static var idleDisplaySleepDisabled: ProcessInfo.ActivityOptions { fatalError() }
    public static var idleSystemSleepDisabled: ProcessInfo.ActivityOptions { fatalError() }
    public static var latencyCritical: ProcessInfo.ActivityOptions { fatalError() }
    public static var suddenTerminationDisabled: ProcessInfo.ActivityOptions { fatalError() }
    public static var trackingEnabled: ProcessInfo.ActivityOptions { fatalError() }
    public static var userInitiated: ProcessInfo.ActivityOptions { fatalError() }
    public static var userInitiatedAllowingIdleSystemSleep: ProcessInfo.ActivityOptions { fatalError() }
    public static var userInteractive: ProcessInfo.ActivityOptions { fatalError() }
}

public extension Progress {
    public func addChild(_ child: Progress, withPendingUnitCount inUnitCount: Int64) { fatalError() }
    public class func addSubscriber(forFileURL url: URL, withPublishingHandler publishingHandler: @escaping Progress.PublishingHandler) -> Any { fatalError() }
    public func becomeCurrent(withPendingUnitCount unitCount: Int64) { fatalError() }
    public func cancel() { fatalError() }
    public var cancellationHandler: (@Sendable () -> Void)? { get { fatalError() } set { fatalError() } }
    public var completedUnitCount: Int64 { get { fatalError() } set { fatalError() } }
    public class func current() -> Progress? { fatalError() }
    public class func discreteProgress(totalUnitCount unitCount: Int64) -> Progress { fatalError() }
    public var estimatedTimeRemaining: TimeInterval? { get { fatalError() } set { fatalError() } }
    public var fileCompletedCount: Int? { get { fatalError() } set { fatalError() } }
    public var fileOperationKind: Progress.FileOperationKind? { get { fatalError() } set { fatalError() } }
    public var fileTotalCount: Int? { get { fatalError() } set { fatalError() } }
    public var fileURL: URL? { get { fatalError() } set { fatalError() } }
    public var fractionCompleted: Double { get { fatalError() } }
    public convenience init(parent parentProgressOrNil: Progress?, userInfo userInfoOrNil: [ProgressUserInfoKey : Any]?) { fatalError() }
    public convenience init(totalUnitCount unitCount: Int64) { fatalError() }
    public convenience init(totalUnitCount unitCount: Int64, parent: Progress, pendingUnitCount portionOfParentTotalUnitCount: Int64) { fatalError() }
    public var isCancellable: Bool { get { fatalError() } set { fatalError() } }
    public var isCancelled: Bool { get { fatalError() } }
    public var isFinished: Bool { get { fatalError() } }
    public var isIndeterminate: Bool { get { fatalError() } }
    public var isOld: Bool { get { fatalError() } }
    public var isPausable: Bool { get { fatalError() } set { fatalError() } }
    public var isPaused: Bool { get { fatalError() } }
    public var kind: ProgressKind? { get { fatalError() } set { fatalError() } }
    public var localizedAdditionalDescription: String! { get { fatalError() } set { fatalError() } }
    public var localizedDescription: String! { get { fatalError() } set { fatalError() } }
    public func pause() { fatalError() }
    public var pausingHandler: (@Sendable () -> Void)? { get { fatalError() } set { fatalError() } }
    public func performAsCurrent<ReturnType>(withPendingUnitCount unitCount: Int64, using work: () throws -> ReturnType) rethrows -> ReturnType { fatalError() }
    public func publish() { fatalError() }
    public class func removeSubscriber(_ subscriber: Any) { fatalError() }
    public func resignCurrent() { fatalError() }
    public func resume() { fatalError() }
    public var resumingHandler: (@Sendable () -> Void)? { get { fatalError() } set { fatalError() } }
    public func setUserInfoObject(_ objectOrNil: Any?, forKey key: ProgressUserInfoKey) { fatalError() }
    public var throughput: Int? { get { fatalError() } set { fatalError() } }
    public var totalUnitCount: Int64 { get { fatalError() } set { fatalError() } }
    public func unpublish() { fatalError() }
    public var userInfo: [ProgressUserInfoKey : Any] { get { fatalError() } }
}

public extension Progress.FileOperationKind {
    public static var copying: Progress.FileOperationKind { fatalError() }
    public static var decompressingAfterDownloading: Progress.FileOperationKind { fatalError() }
    public static var downloading: Progress.FileOperationKind { fatalError() }
    public static var duplicating: Progress.FileOperationKind { fatalError() }
    public static var receiving: Progress.FileOperationKind { fatalError() }
    public static var uploading: Progress.FileOperationKind { fatalError() }
}

public extension ProgressKind {
    public static var file: ProgressKind { fatalError() }
}

public extension ProgressUserInfoKey {
    public static var estimatedTimeRemainingKey: ProgressUserInfoKey { fatalError() }
    public static var fileAnimationImageKey: ProgressUserInfoKey { fatalError() }
    public static var fileAnimationImageOriginalRectKey: ProgressUserInfoKey { fatalError() }
    public static var fileCompletedCountKey: ProgressUserInfoKey { fatalError() }
    public static var fileIconKey: ProgressUserInfoKey { fatalError() }
    public static var fileOperationKindKey: ProgressUserInfoKey { fatalError() }
    public static var fileTotalCountKey: ProgressUserInfoKey { fatalError() }
    public static var fileURLKey: ProgressUserInfoKey { fatalError() }
    public static var throughputKey: ProgressUserInfoKey { fatalError() }
}

public extension PropertyListDecoder {
    public func decode<T>(_ type: T.Type, from data: Data, format: inout PropertyListDecoder.PropertyListFormat) throws -> T where T : Decodable { fatalError() }
}

public extension PropertyListSerialization {
    public class func data(fromPropertyList plist: Any, format: PropertyListSerialization.PropertyListFormat, options opt: PropertyListSerialization.WriteOptions) throws -> Data { fatalError() }
    public class func dataFromPropertyList(_ plist: Any, format: PropertyListSerialization.PropertyListFormat, errorDescription errorString: UnsafeMutablePointer<NSString?>?) -> Data? { fatalError() }
    public class func propertyList(_ plist: Any, isValidFor format: PropertyListSerialization.PropertyListFormat) -> Bool { fatalError() }
    public class func propertyList(from data: Data, options opt: PropertyListSerialization.ReadOptions, format: UnsafeMutablePointer<PropertyListSerialization.PropertyListFormat>?) throws -> Any { fatalError() }
    public class func propertyList(with stream: InputStream, options opt: PropertyListSerialization.ReadOptions, format: UnsafeMutablePointer<PropertyListSerialization.PropertyListFormat>?) throws -> Any { fatalError() }
    public class func propertyListFromData(_ data: Data, mutabilityOption opt: PropertyListSerialization.MutabilityOptions, format: UnsafeMutablePointer<PropertyListSerialization.PropertyListFormat>?, errorDescription errorString: UnsafeMutablePointer<NSString?>?) -> Any? { fatalError() }
    public class func writePropertyList(_ plist: Any, to stream: OutputStream, format: PropertyListSerialization.PropertyListFormat, options opt: PropertyListSerialization.WriteOptions, error: NSErrorPointer) -> Int { fatalError() }
}

public extension PropertyListSerialization.MutabilityOptions {
    public static var mutableContainers: PropertyListSerialization.MutabilityOptions { fatalError() }
    public static var mutableContainersAndLeaves: PropertyListSerialization.MutabilityOptions { fatalError() }
}

public extension RelativeDateTimeFormatter {
    public var calendar: Calendar! { get { fatalError() } set { fatalError() } }
    public var dateTimeStyle: RelativeDateTimeFormatter.DateTimeStyle { get { fatalError() } set { fatalError() } }
    public var formattingContext: Formatter.Context { get { fatalError() } set { fatalError() } }
    public var locale: Locale! { get { fatalError() } set { fatalError() } }
    public func localizedString(for date: Date, relativeTo referenceDate: Date) -> String { fatalError() }
    public func localizedString(from dateComponents: DateComponents) -> String { fatalError() }
    public func localizedString(fromTimeInterval timeInterval: TimeInterval) -> String { fatalError() }
    public func string(for obj: Any?) -> String? { fatalError() }
    public var unitsStyle: RelativeDateTimeFormatter.UnitsStyle { get { fatalError() } set { fatalError() } }
}

public extension RunLoop {
    public func cancelPerformSelectors(withTarget target: Any) { fatalError() }
}

public extension RunLoop.SchedulerTimeType.Stride {
    public var timeInterval: TimeInterval { get { fatalError() } }
}

public extension Scanner {
    public var caseSensitive: Bool { get { fatalError() } set { fatalError() } }
    public var charactersToBeSkipped: CharacterSet? { get { fatalError() } set { fatalError() } }
    public var currentIndex: String.Index { get { fatalError() } set { fatalError() } }
    public convenience init(string: String) { fatalError() }
    public var isAtEnd: Bool { get { fatalError() } }
    public var locale: Any? { get { fatalError() } set { fatalError() } }
    public class func localizedScanner(with string: String) -> Any { fatalError() }
    public func scanCharacter() -> Character? { fatalError() }
    public func scanCharacters(from set: CharacterSet) -> String? { fatalError() }
    public func scanCharacters(from set: CharacterSet, into result: AutoreleasingUnsafeMutablePointer<NSString?>?) -> Bool { fatalError() }
    public func scanDecimal() -> Decimal? { fatalError() }
    public func scanDecimal(_ dcm: UnsafeMutablePointer<Decimal>?) -> Bool { fatalError() }
    public func scanDouble(_ result: UnsafeMutablePointer<Double>?) -> Bool { fatalError() }
    public func scanDouble(representation: Scanner.NumberRepresentation) -> Double? { fatalError() }
    public func scanFloat(_ result: UnsafeMutablePointer<Float>?) -> Bool { fatalError() }
    public func scanFloat(representation: Scanner.NumberRepresentation) -> Float? { fatalError() }
    public func scanHexDouble(_ result: UnsafeMutablePointer<Double>?) -> Bool { fatalError() }
    public func scanHexFloat(_ result: UnsafeMutablePointer<Float>?) -> Bool { fatalError() }
    public func scanHexInt32(_ result: UnsafeMutablePointer<UInt32>?) -> Bool { fatalError() }
    public func scanHexInt64(_ result: UnsafeMutablePointer<UInt64>?) -> Bool { fatalError() }
    public func scanInt(_ result: UnsafeMutablePointer<Int>?) -> Bool { fatalError() }
    public func scanInt(representation: Scanner.NumberRepresentation) -> Int? { fatalError() }
    public func scanInt32(_ result: UnsafeMutablePointer<Int32>?) -> Bool { fatalError() }
    public func scanInt32(representation: Scanner.NumberRepresentation) -> Int32? { fatalError() }
    public func scanInt64(_ result: UnsafeMutablePointer<Int64>?) -> Bool { fatalError() }
    public func scanInt64(representation: Scanner.NumberRepresentation) -> Int64? { fatalError() }
    public var scanLocation: Int { get { fatalError() } set { fatalError() } }
    public func scanString(_ searchString: String) -> String? { fatalError() }
    public func scanString(_ string: String, into result: AutoreleasingUnsafeMutablePointer<NSString?>?) -> Bool { fatalError() }
    public func scanUInt64(representation: Scanner.NumberRepresentation) -> UInt64? { fatalError() }
    public func scanUnsignedLongLong(_ result: UnsafeMutablePointer<UInt64>?) -> Bool { fatalError() }
    public func scanUpTo(_ string: String, into result: AutoreleasingUnsafeMutablePointer<NSString?>?) -> Bool { fatalError() }
    public func scanUpToCharacters(from set: CharacterSet) -> String? { fatalError() }
    public func scanUpToCharacters(from set: CharacterSet, into result: AutoreleasingUnsafeMutablePointer<NSString?>?) -> Bool { fatalError() }
    public func scanUpToString(_ substring: String) -> String? { fatalError() }
    public var string: String { get { fatalError() } }
}

public extension SocketPort {
    public var address: Data { get { fatalError() } }
    public convenience init?(TCPPort port: UInt16) { fatalError() }
    public convenience init?(protocolFamily family: Int32, socketType type: Int32, protocol: Int32, address: Data) { fatalError() }
    public convenience init?(protocolFamily family: Int32, socketType type: Int32, protocol: Int32, socket sock: SocketNativeHandle) { fatalError() }
    public convenience init(remoteWithProtocolFamily family: Int32, socketType type: Int32, protocol: Int32, address: Data) { fatalError() }
    public convenience init?(remoteWithTCPPort port: UInt16, host hostName: String?) { fatalError() }
    public convenience init?(tcpPort port: UInt16) { fatalError() }
    public var `protocol`: Int32 { get { fatalError() } }
    public var protocolFamily: Int32 { get { fatalError() } }
    public var socket: SocketNativeHandle { get { fatalError() } }
    public var socketType: Int32 { get { fatalError() } }
}

public extension Stream {
    public func close() { fatalError() }
    // UNPARSED var: unowned(unsafe) var delegate: (any StreamDelegate)? { get set }
    public class func getBoundStreams(withBufferSize bufferSize: Int, inputStream: AutoreleasingUnsafeMutablePointer<InputStream?>?, outputStream: AutoreleasingUnsafeMutablePointer<OutputStream?>?) { fatalError() }
    public class func getStreamsTo(_ host: Host, port: Int, inputStream: AutoreleasingUnsafeMutablePointer<InputStream?>?, outputStream: AutoreleasingUnsafeMutablePointer<OutputStream?>?) { fatalError() }
    public class func getStreamsToHost(withName hostname: String, port: Int, inputStream: AutoreleasingUnsafeMutablePointer<InputStream?>?, outputStream: AutoreleasingUnsafeMutablePointer<OutputStream?>?) { fatalError() }
    public func open() { fatalError() }
    public func property(forKey key: Stream.PropertyKey) -> Any? { fatalError() }
    public func remove(from aRunLoop: RunLoop, forMode mode: RunLoop.Mode) { fatalError() }
    public func schedule(in aRunLoop: RunLoop, forMode mode: RunLoop.Mode) { fatalError() }
    public func setProperty(_ property: Any?, forKey key: Stream.PropertyKey) -> Bool { fatalError() }
    public var streamError: (any Error)? { get { fatalError() } }
    public var streamStatus: Stream.Status { get { fatalError() } }
}

public extension Stream.Event {
    public static var endEncountered: Stream.Event { fatalError() }
    public static var errorOccurred: Stream.Event { fatalError() }
    public static var hasBytesAvailable: Stream.Event { fatalError() }
    public static var hasSpaceAvailable: Stream.Event { fatalError() }
    public static var openCompleted: Stream.Event { fatalError() }
}

public extension Stream.PropertyKey {
    public static var dataWrittenToMemoryStreamKey: Stream.PropertyKey { fatalError() }
    public static var fileCurrentOffsetKey: Stream.PropertyKey { fatalError() }
    public static var networkServiceType: Stream.PropertyKey { fatalError() }
    public static var socketSecurityLevelKey: Stream.PropertyKey { fatalError() }
    public static var socksProxyConfigurationKey: Stream.PropertyKey { fatalError() }
}

public extension StreamNetworkServiceTypeValue {
    public static var background: StreamNetworkServiceTypeValue { fatalError() }
    public static var callSignaling: StreamNetworkServiceTypeValue { fatalError() }
    public static var video: StreamNetworkServiceTypeValue { fatalError() }
    public static var voIP: StreamNetworkServiceTypeValue { fatalError() }
    public static var voice: StreamNetworkServiceTypeValue { fatalError() }
}

public extension StreamSOCKSProxyConfiguration {
    public static var hostKey: StreamSOCKSProxyConfiguration { fatalError() }
    public static var passwordKey: StreamSOCKSProxyConfiguration { fatalError() }
    public static var portKey: StreamSOCKSProxyConfiguration { fatalError() }
    public static var userKey: StreamSOCKSProxyConfiguration { fatalError() }
    public static var versionKey: StreamSOCKSProxyConfiguration { fatalError() }
}

public extension StreamSOCKSProxyVersion {
    public static var version4: StreamSOCKSProxyVersion { fatalError() }
    public static var version5: StreamSOCKSProxyVersion { fatalError() }
}

public extension StreamSocketSecurityLevel {
    public static var negotiatedSSL: StreamSocketSecurityLevel { fatalError() }
    public static var none: StreamSocketSecurityLevel { fatalError() }
    public static var ssLv2: StreamSocketSecurityLevel { fatalError() }
    public static var ssLv3: StreamSocketSecurityLevel { fatalError() }
    public static var tlSv1: StreamSocketSecurityLevel { fatalError() }
}

public extension StringEncodingDetectionOptionsKey {
    public static var allowLossyKey: StringEncodingDetectionOptionsKey { fatalError() }
    public static var disallowedEncodingsKey: StringEncodingDetectionOptionsKey { fatalError() }
    public static var fromWindowsKey: StringEncodingDetectionOptionsKey { fatalError() }
    public static var likelyLanguageKey: StringEncodingDetectionOptionsKey { fatalError() }
    public static var lossySubstitutionKey: StringEncodingDetectionOptionsKey { fatalError() }
    public static var suggestedEncodingsKey: StringEncodingDetectionOptionsKey { fatalError() }
    public static var useOnlySuggestedEncodingsKey: StringEncodingDetectionOptionsKey { fatalError() }
}

public extension StringStyle {
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func format(_ value: String) -> String { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public func locale(_ locale: Locale) -> Self { fatalError() }
}

public extension StringTransform {
    public static var fullwidthToHalfwidth: StringTransform { fatalError() }
    public static var hiraganaToKatakana: StringTransform { fatalError() }
    public static var latinToArabic: StringTransform { fatalError() }
    public static var latinToCyrillic: StringTransform { fatalError() }
    public static var latinToGreek: StringTransform { fatalError() }
    public static var latinToHangul: StringTransform { fatalError() }
    public static var latinToHebrew: StringTransform { fatalError() }
    public static var latinToHiragana: StringTransform { fatalError() }
    public static var latinToKatakana: StringTransform { fatalError() }
    public static var latinToThai: StringTransform { fatalError() }
    public static var mandarinToLatin: StringTransform { fatalError() }
    public static var stripCombiningMarks: StringTransform { fatalError() }
    public static var stripDiacritics: StringTransform { fatalError() }
    public static var toLatin: StringTransform { fatalError() }
    public static var toUnicodeName: StringTransform { fatalError() }
    public static var toXMLHex: StringTransform { fatalError() }
}

public extension TermOfAddress {
    public static var currentUser: TermOfAddress { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public static var feminine: TermOfAddress { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public var language: Locale.Language? { get { fatalError() } }
    public static func localized(language: Locale.Language, pronouns: [Morphology.Pronoun]) -> TermOfAddress { fatalError() }
    public static var masculine: TermOfAddress { fatalError() }
    public static var neutral: TermOfAddress { fatalError() }
    public var pronouns: [Morphology.Pronoun] { get { fatalError() } }
}

public extension Thread {
    public class var callStackReturnAddresses: [NSNumber] { fatalError() }
    public class var callStackSymbols: [String] { fatalError() }
    public func cancel() { fatalError() }
    public class var current: Thread { fatalError() }
    public class func detachNewThread(_ block: @escaping @Sendable () -> Void) { fatalError() }
    public class func exit() { fatalError() }
    public convenience init(block: @escaping @Sendable () -> Void) { fatalError() }
    public var isCancelled: Bool { get { fatalError() } }
    public var isExecuting: Bool { get { fatalError() } }
    public var isFinished: Bool { get { fatalError() } }
    public class var isMainThread: Bool { fatalError() }
    public class func isMultiThreaded() -> Bool { fatalError() }
    public class var main: Thread { fatalError() }
    public func main() { fatalError() }
    public var name: String? { get { fatalError() } set { fatalError() } }
    public var qualityOfService: QualityOfService { get { fatalError() } set { fatalError() } }
    public class func setThreadPriority(_ p: Double) -> Bool { fatalError() }
    public class func sleep(forTimeInterval ti: TimeInterval) { fatalError() }
    public class func sleep(until date: Date) { fatalError() }
    public var stackSize: Int { get { fatalError() } set { fatalError() } }
    public func start() { fatalError() }
    public var threadDictionary: NSMutableDictionary { get { fatalError() } }
    public var threadPriority: Double { get { fatalError() } set { fatalError() } }
    public class func threadPriority() -> Double { fatalError() }
}

public extension TimeZone {
    public func abbreviation(for date: Date) -> String? { fatalError() }
    public static var abbreviationDictionary: [String : String] { fatalError() }
    public static var autoupdatingCurrent: TimeZone { fatalError() }
    public func daylightSavingTimeOffset(for date: Date) -> TimeInterval { fatalError() }
    public init?(abbreviation: String) { fatalError() }
    public func isDaylightSavingTime(for date: Date) -> Bool { fatalError() }
    public static var knownTimeZoneIdentifiers: [String] { fatalError() }
    public func localizedName(for style: TimeZone.NameStyle, locale: Locale?) -> String? { fatalError() }
    public var nextDaylightSavingTimeTransition: Date? { get { fatalError() } }
    public func nextDaylightSavingTimeTransition(after date: Date) -> Date? { fatalError() }
    public static var timeZoneDataVersion: String { fatalError() }
}

public extension Timer.TimerPublisher {
    public func allSatisfy(_ predicate: @escaping (Timer.TimerPublisher.Output) -> Bool) -> Publishers.AllSatisfy<Timer.TimerPublisher> { fatalError() }
    public func append(_ elements: Timer.TimerPublisher.Output...) -> Publishers.Concatenate<Timer.TimerPublisher, Publishers.Sequence<[Timer.TimerPublisher.Output], Timer.TimerPublisher.Failure>> { fatalError() }
    public func assertNoFailure(_ prefix: String, file: StaticString, line: UInt) -> Publishers.AssertNoFailure<Timer.TimerPublisher> { fatalError() }
    public func assign<Root>(to keyPath: ReferenceWritableKeyPath<Root, Timer.TimerPublisher.Output>, on object: Root) -> AnyCancellable { fatalError() }
    public func autoconnect() -> Publishers.Autoconnect<Timer.TimerPublisher> { fatalError() }
    public func breakpoint(receiveSubscription: ((any Subscription) -> Bool)?, receiveOutput: ((Timer.TimerPublisher.Output) -> Bool)?, receiveCompletion: ((Subscribers.Completion<Timer.TimerPublisher.Failure>) -> Bool)?) -> Publishers.Breakpoint<Timer.TimerPublisher> { fatalError() }
    public func breakpointOnError() -> Publishers.Breakpoint<Timer.TimerPublisher> { fatalError() }
    public func buffer(size: Int, prefetch: Publishers.PrefetchStrategy, whenFull: Publishers.BufferingStrategy<Timer.TimerPublisher.Failure>) -> Publishers.Buffer<Timer.TimerPublisher> { fatalError() }
    public func collect() -> Publishers.Collect<Timer.TimerPublisher> { fatalError() }
    public func collect(_ count: Int) -> Publishers.CollectByCount<Timer.TimerPublisher> { fatalError() }
    public func collect<S>(_ strategy: Publishers.TimeGroupingStrategy<S>, options: S.SchedulerOptions?) -> Publishers.CollectByTime<Timer.TimerPublisher, S> where S : Scheduler { fatalError() }
    public func compactMap<T>(_ transform: @escaping (Timer.TimerPublisher.Output) -> T?) -> Publishers.CompactMap<Timer.TimerPublisher, T> { fatalError() }
    public func contains(_ output: Timer.TimerPublisher.Output) -> Publishers.Contains<Timer.TimerPublisher> { fatalError() }
    public func contains(where predicate: @escaping (Timer.TimerPublisher.Output) -> Bool) -> Publishers.ContainsWhere<Timer.TimerPublisher> { fatalError() }
    public func count() -> Publishers.Count<Timer.TimerPublisher> { fatalError() }
    public func debounce<S>(for dueTime: S.SchedulerTimeType.Stride, scheduler: S, options: S.SchedulerOptions?) -> Publishers.Debounce<Timer.TimerPublisher, S> where S : Scheduler { fatalError() }
    public func delay<S>(for interval: S.SchedulerTimeType.Stride, tolerance: S.SchedulerTimeType.Stride?, scheduler: S, options: S.SchedulerOptions?) -> Publishers.Delay<Timer.TimerPublisher, S> where S : Scheduler { fatalError() }
    public func drop(while predicate: @escaping (Timer.TimerPublisher.Output) -> Bool) -> Publishers.DropWhile<Timer.TimerPublisher> { fatalError() }
    public func dropFirst(_ count: Int) -> Publishers.Drop<Timer.TimerPublisher> { fatalError() }
    public func eraseToAnyPublisher() -> AnyPublisher<Timer.TimerPublisher.Output, Timer.TimerPublisher.Failure> { fatalError() }
    public func filter(_ isIncluded: @escaping (Timer.TimerPublisher.Output) -> Bool) -> Publishers.Filter<Timer.TimerPublisher> { fatalError() }
    public func first() -> Publishers.First<Timer.TimerPublisher> { fatalError() }
    public func first(where predicate: @escaping (Timer.TimerPublisher.Output) -> Bool) -> Publishers.FirstWhere<Timer.TimerPublisher> { fatalError() }
    public func handleEvents(receiveSubscription: ((any Subscription) -> Void)?, receiveOutput: ((Timer.TimerPublisher.Output) -> Void)?, receiveCompletion: ((Subscribers.Completion<Timer.TimerPublisher.Failure>) -> Void)?, receiveCancel: (() -> Void)?, receiveRequest: ((Subscribers.Demand) -> Void)?) -> Publishers.HandleEvents<Timer.TimerPublisher> { fatalError() }
    public func ignoreOutput() -> Publishers.IgnoreOutput<Timer.TimerPublisher> { fatalError() }
    public convenience init(interval: TimeInterval, tolerance: TimeInterval?, runLoop: RunLoop, mode: RunLoop.Mode, options: RunLoop.SchedulerOptions?) { fatalError() }
    public func last() -> Publishers.Last<Timer.TimerPublisher> { fatalError() }
    public func last(where predicate: @escaping (Timer.TimerPublisher.Output) -> Bool) -> Publishers.LastWhere<Timer.TimerPublisher> { fatalError() }
    public func makeConnectable() -> Publishers.MakeConnectable<Timer.TimerPublisher> { fatalError() }
    public func map<T>(_ keyPath: KeyPath<Timer.TimerPublisher.Output, T>) -> Publishers.MapKeyPath<Timer.TimerPublisher, T> { fatalError() }
    public func map<T0, T1>(_ keyPath0: KeyPath<Timer.TimerPublisher.Output, T0>, _ keyPath1: KeyPath<Timer.TimerPublisher.Output, T1>) -> Publishers.MapKeyPath2<Timer.TimerPublisher, T0, T1> { fatalError() }
    public func map<T0, T1, T2>(_ keyPath0: KeyPath<Timer.TimerPublisher.Output, T0>, _ keyPath1: KeyPath<Timer.TimerPublisher.Output, T1>, _ keyPath2: KeyPath<Timer.TimerPublisher.Output, T2>) -> Publishers.MapKeyPath3<Timer.TimerPublisher, T0, T1, T2> { fatalError() }
    public func mapError<E>(_ transform: @escaping (Timer.TimerPublisher.Failure) -> E) -> Publishers.MapError<Timer.TimerPublisher, E> where E : Error { fatalError() }
    public func max() -> Publishers.Comparison<Timer.TimerPublisher> { fatalError() }
    public func max(by areInIncreasingOrder: @escaping (Timer.TimerPublisher.Output, Timer.TimerPublisher.Output) -> Bool) -> Publishers.Comparison<Timer.TimerPublisher> { fatalError() }
    public func measureInterval<S>(using scheduler: S, options: S.SchedulerOptions?) -> Publishers.MeasureInterval<Timer.TimerPublisher, S> where S : Scheduler { fatalError() }
    public func merge(with other: Timer.TimerPublisher) -> Publishers.MergeMany<Timer.TimerPublisher> { fatalError() }
    public func min() -> Publishers.Comparison<Timer.TimerPublisher> { fatalError() }
    public func min(by areInIncreasingOrder: @escaping (Timer.TimerPublisher.Output, Timer.TimerPublisher.Output) -> Bool) -> Publishers.Comparison<Timer.TimerPublisher> { fatalError() }
    public var options: RunLoop.SchedulerOptions? { fatalError() }
    public func output(at index: Int) -> Publishers.Output<Timer.TimerPublisher> { fatalError() }
    public func prefix(_ maxLength: Int) -> Publishers.Output<Timer.TimerPublisher> { fatalError() }
    public func prefix<P>(untilOutputFrom publisher: P) -> Publishers.PrefixUntilOutput<Timer.TimerPublisher, P> where P : Publisher { fatalError() }
    public func prefix(while predicate: @escaping (Timer.TimerPublisher.Output) -> Bool) -> Publishers.PrefixWhile<Timer.TimerPublisher> { fatalError() }
    public func prepend(_ elements: Timer.TimerPublisher.Output...) -> Publishers.Concatenate<Publishers.Sequence<[Timer.TimerPublisher.Output], Timer.TimerPublisher.Failure>, Timer.TimerPublisher> { fatalError() }
    public func print(_ prefix: String, to stream: (any TextOutputStream)?) -> Publishers.Print<Timer.TimerPublisher> { fatalError() }
    public func receive<S>(on scheduler: S, options: S.SchedulerOptions?) -> Publishers.ReceiveOn<Timer.TimerPublisher, S> where S : Scheduler { fatalError() }
    public func reduce<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Timer.TimerPublisher.Output) -> T) -> Publishers.Reduce<Timer.TimerPublisher, T> { fatalError() }
    public func removeDuplicates() -> Publishers.RemoveDuplicates<Timer.TimerPublisher> { fatalError() }
    public func removeDuplicates(by predicate: @escaping (Timer.TimerPublisher.Output, Timer.TimerPublisher.Output) -> Bool) -> Publishers.RemoveDuplicates<Timer.TimerPublisher> { fatalError() }
    public func replaceEmpty(with output: Timer.TimerPublisher.Output) -> Publishers.ReplaceEmpty<Timer.TimerPublisher> { fatalError() }
    public func replaceError(with output: Timer.TimerPublisher.Output) -> Publishers.ReplaceError<Timer.TimerPublisher> { fatalError() }
    public func retry(_ retries: Int) -> Publishers.Retry<Timer.TimerPublisher> { fatalError() }
    public func scan<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Timer.TimerPublisher.Output) -> T) -> Publishers.Scan<Timer.TimerPublisher, T> { fatalError() }
    public func setFailureType<E>(to failureType: E.Type) -> Publishers.SetFailureType<Timer.TimerPublisher, E> where E : Error { fatalError() }
    public func share() -> Publishers.Share<Timer.TimerPublisher> { fatalError() }
    public func sink(receiveCompletion: @escaping (Subscribers.Completion<Timer.TimerPublisher.Failure>) -> Void, receiveValue: @escaping (Timer.TimerPublisher.Output) -> Void) -> AnyCancellable { fatalError() }
    public func sink(receiveValue: @escaping (Timer.TimerPublisher.Output) -> Void) -> AnyCancellable { fatalError() }
    public func subscribe<S>(on scheduler: S, options: S.SchedulerOptions?) -> Publishers.SubscribeOn<Timer.TimerPublisher, S> where S : Scheduler { fatalError() }
    public func throttle<S>(for interval: S.SchedulerTimeType.Stride, scheduler: S, latest: Bool) -> Publishers.Throttle<Timer.TimerPublisher, S> where S : Scheduler { fatalError() }
    public func timeout<S>(_ interval: S.SchedulerTimeType.Stride, scheduler: S, options: S.SchedulerOptions?, customError: (() -> Timer.TimerPublisher.Failure)?) -> Publishers.Timeout<Timer.TimerPublisher, S> where S : Scheduler { fatalError() }
    public func tryAllSatisfy(_ predicate: @escaping (Timer.TimerPublisher.Output) throws -> Bool) -> Publishers.TryAllSatisfy<Timer.TimerPublisher> { fatalError() }
    public func tryCompactMap<T>(_ transform: @escaping (Timer.TimerPublisher.Output) throws -> T?) -> Publishers.TryCompactMap<Timer.TimerPublisher, T> { fatalError() }
    public func tryContains(where predicate: @escaping (Timer.TimerPublisher.Output) throws -> Bool) -> Publishers.TryContainsWhere<Timer.TimerPublisher> { fatalError() }
    public func tryDrop(while predicate: @escaping (Timer.TimerPublisher.Output) throws -> Bool) -> Publishers.TryDropWhile<Timer.TimerPublisher> { fatalError() }
    public func tryFilter(_ isIncluded: @escaping (Timer.TimerPublisher.Output) throws -> Bool) -> Publishers.TryFilter<Timer.TimerPublisher> { fatalError() }
    public func tryFirst(where predicate: @escaping (Timer.TimerPublisher.Output) throws -> Bool) -> Publishers.TryFirstWhere<Timer.TimerPublisher> { fatalError() }
    public func tryLast(where predicate: @escaping (Timer.TimerPublisher.Output) throws -> Bool) -> Publishers.TryLastWhere<Timer.TimerPublisher> { fatalError() }
    public func tryMap<T>(_ transform: @escaping (Timer.TimerPublisher.Output) throws -> T) -> Publishers.TryMap<Timer.TimerPublisher, T> { fatalError() }
    public func tryMax(by areInIncreasingOrder: @escaping (Timer.TimerPublisher.Output, Timer.TimerPublisher.Output) throws -> Bool) -> Publishers.TryComparison<Timer.TimerPublisher> { fatalError() }
    public func tryMin(by areInIncreasingOrder: @escaping (Timer.TimerPublisher.Output, Timer.TimerPublisher.Output) throws -> Bool) -> Publishers.TryComparison<Timer.TimerPublisher> { fatalError() }
    public func tryPrefix(while predicate: @escaping (Timer.TimerPublisher.Output) throws -> Bool) -> Publishers.TryPrefixWhile<Timer.TimerPublisher> { fatalError() }
    public func tryReduce<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Timer.TimerPublisher.Output) throws -> T) -> Publishers.TryReduce<Timer.TimerPublisher, T> { fatalError() }
    public func tryRemoveDuplicates(by predicate: @escaping (Timer.TimerPublisher.Output, Timer.TimerPublisher.Output) throws -> Bool) -> Publishers.TryRemoveDuplicates<Timer.TimerPublisher> { fatalError() }
    public func tryScan<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Timer.TimerPublisher.Output) throws -> T) -> Publishers.TryScan<Timer.TimerPublisher, T> { fatalError() }
    public var values: AsyncThrowingPublisher<Timer.TimerPublisher> { get { fatalError() } }
}

public extension URL {
    public var absoluteURL: URL { get { fatalError() } }
    public mutating func append<S>(component: S, directoryHint: URL.DirectoryHint) where S : StringProtocol { fatalError() }
    public mutating func append<S>(components: S..., directoryHint: URL.DirectoryHint) where S : StringProtocol { fatalError() }
    public mutating func append<S>(path: S, directoryHint: URL.DirectoryHint) where S : StringProtocol { fatalError() }
    public mutating func append(queryItems: [URLQueryItem]) { fatalError() }
    public mutating func appendPathComponent(_ pathComponent: String) { fatalError() }
    public mutating func appendPathComponent(_ pathComponent: String, isDirectory: Bool) { fatalError() }
    public mutating func appendPathExtension(_ pathExtension: String) { fatalError() }
    public func appending<S>(component: S, directoryHint: URL.DirectoryHint) -> URL where S : StringProtocol { fatalError() }
    public func appending<S>(components: S..., directoryHint: URL.DirectoryHint) -> URL where S : StringProtocol { fatalError() }
    public func appending<S>(path: S, directoryHint: URL.DirectoryHint) -> URL where S : StringProtocol { fatalError() }
    public func appending(queryItems: [URLQueryItem]) -> URL { fatalError() }
    public static var applicationDirectory: URL { fatalError() }
    public static var applicationSupportDirectory: URL { fatalError() }
    public var baseURL: URL? { get { fatalError() } }
    public func bookmarkData(options: URL.BookmarkCreationOptions, includingResourceValuesForKeys keys: Set<URLResourceKey>?, relativeTo url: URL?) throws -> Data { fatalError() }
    public static func bookmarkData(withContentsOf url: URL) throws -> Data { fatalError() }
    public static var cachesDirectory: URL { fatalError() }
    public func checkPromisedItemIsReachable() throws -> Bool { fatalError() }
    public static func currentDirectory() -> URL { fatalError() }
    public var customPlaygroundQuickLook: PlaygroundQuickLook { get { fatalError() } }
    public var dataRepresentation: Data { get { fatalError() } }
    public mutating func deleteLastPathComponent() { fatalError() }
    public mutating func deletePathExtension() { fatalError() }
    public static var desktopDirectory: URL { fatalError() }
    public static var documentsDirectory: URL { fatalError() }
    public static var downloadsDirectory: URL { fatalError() }
    public func formatted() -> String { fatalError() }
    public static var homeDirectory: URL { fatalError() }
    public static func homeDirectory(forUser user: String) -> URL? { fatalError() }
    public init?(dataRepresentation: Data, relativeTo url: URL?, isAbsolute: Bool) { fatalError() }
    public init(filePath path: String, directoryHint: URL.DirectoryHint, relativeTo base: URL?) { fatalError() }
    public init(fileReferenceLiteralResourceName name: String) { fatalError() }
    public init(fileURLWithFileSystemRepresentation path: UnsafePointer<Int8>, isDirectory: Bool, relativeTo baseURL: URL?) { fatalError() }
    public init(fileURLWithPath path: String, isDirectory: Bool, relativeTo base: URL?) { fatalError() }
    public init(fileURLWithPath path: String, relativeTo base: URL?) { fatalError() }
    public init(for directory: FileManager.SearchPathDirectory, in domain: FileManager.SearchPathDomainMask, appropriateFor url: URL?, create shouldCreate: Bool) throws { fatalError() }
    public init(resolvingAliasFileAt url: URL, options: URL.BookmarkResolutionOptions) throws { fatalError() }
    public init(resolvingBookmarkData data: Data, options: URL.BookmarkResolutionOptions, relativeTo url: URL?, bookmarkDataIsStale: inout Bool) throws { fatalError() }
    public init?(resource: URLResource) { fatalError() }
    public init?(string: String, encodingInvalidCharacters: Bool) { fatalError() }
    public static var libraryDirectory: URL { fatalError() }
    public var lines: AsyncLineSequence<URL.AsyncBytes> { get { fatalError() } }
    public static var moviesDirectory: URL { fatalError() }
    public static var musicDirectory: URL { fatalError() }
    public static var picturesDirectory: URL { fatalError() }
    public func promisedItemResourceValues(forKeys keys: Set<URLResourceKey>) throws -> URLResourceValues { fatalError() }
    public var relativeString: String { get { fatalError() } }
    public mutating func removeAllCachedResourceValues() { fatalError() }
    public mutating func removeCachedResourceValue(forKey key: URLResourceKey) { fatalError() }
    public mutating func resolveSymlinksInPath() { fatalError() }
    public var resourceBytes: URL.AsyncBytes { get { fatalError() } }
    public mutating func setResourceValues(_ values: URLResourceValues) throws { fatalError() }
    public mutating func setTemporaryResourceValue(_ value: any Sendable, forKey key: URLResourceKey) { fatalError() }
    public static var sharedPublicDirectory: URL { fatalError() }
    public mutating func standardize() { fatalError() }
    public func startAccessingSecurityScopedResource() -> Bool { fatalError() }
    public func stopAccessingSecurityScopedResource() { fatalError() }
    public static var temporaryDirectory: URL { fatalError() }
    public static var trashDirectory: URL { fatalError() }
    public static var userDirectory: URL { fatalError() }
    public func withUnsafeFileSystemRepresentation<ResultType>(_ block: (UnsafePointer<Int8>?) throws -> ResultType) rethrows -> ResultType { fatalError() }
    public static func writeBookmarkData(_ data: Data, to url: URL) throws { fatalError() }
}

public extension URL.AsyncBytes {
    public var characters: AsyncCharacterSequence<Self> { get { fatalError() } }
    public var lines: AsyncLineSequence<Self> { get { fatalError() } }
    public func makeAsyncIterator() -> URL.AsyncBytes.AsyncIterator { fatalError() }
    public var unicodeScalars: AsyncUnicodeScalarSequence<Self> { get { fatalError() } }
}

public extension URL.AsyncBytes.AsyncIterator {
    public mutating func next() async throws -> UInt8? { fatalError() }
}

public extension URL.FormatStyle {
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func format(_ value: URL) -> String { fatalError() }
    public func fragment(_ strategy: URL.FormatStyle.ComponentDisplayOption) -> URL.FormatStyle { fatalError() }
    public func host(_ strategy: URL.FormatStyle.HostDisplayOption) -> URL.FormatStyle { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(scheme: URL.FormatStyle.ComponentDisplayOption, user: URL.FormatStyle.ComponentDisplayOption, password: URL.FormatStyle.ComponentDisplayOption, host: URL.FormatStyle.HostDisplayOption, port: URL.FormatStyle.ComponentDisplayOption, path: URL.FormatStyle.ComponentDisplayOption, query: URL.FormatStyle.ComponentDisplayOption, fragment: URL.FormatStyle.ComponentDisplayOption) { fatalError() }
    public func locale(_ locale: Locale) -> Self { fatalError() }
    public var parseStrategy: URL.ParseStrategy { get { fatalError() } }
    public func password(_ strategy: URL.FormatStyle.ComponentDisplayOption) -> URL.FormatStyle { fatalError() }
    public func path(_ strategy: URL.FormatStyle.ComponentDisplayOption) -> URL.FormatStyle { fatalError() }
    public func port(_ strategy: URL.FormatStyle.ComponentDisplayOption) -> URL.FormatStyle { fatalError() }
    public func query(_ strategy: URL.FormatStyle.ComponentDisplayOption) -> URL.FormatStyle { fatalError() }
    public func scheme(_ strategy: URL.FormatStyle.ComponentDisplayOption) -> URL.FormatStyle { fatalError() }
    public static var url: URL.FormatStyle { fatalError() }
    public func user(_ strategy: URL.FormatStyle.ComponentDisplayOption) -> URL.FormatStyle { fatalError() }
}

public extension URL.FormatStyle.Component {
    public var rawValue: Int { get { fatalError() } }
}

public extension URL.FormatStyle.ComponentDisplayOption {
    public static var always: URL.FormatStyle.ComponentDisplayOption { fatalError() }
    public var description: String { get { fatalError() } }
    public static func displayWhen(_ component: URL.FormatStyle.Component, matches requirements: Set<String>) -> URL.FormatStyle.ComponentDisplayOption { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public static var never: URL.FormatStyle.ComponentDisplayOption { fatalError() }
    public static var omitIfHTTPFamily: URL.FormatStyle.ComponentDisplayOption { fatalError() }
    public static func omitWhen(_ component: URL.FormatStyle.Component, matches requirements: Set<String>) -> URL.FormatStyle.ComponentDisplayOption { fatalError() }
}

public extension URL.FormatStyle.HostDisplayOption {
    public static var always: URL.FormatStyle.HostDisplayOption { fatalError() }
    public var description: String { get { fatalError() } }
    public static func displayWhen(_ component: URL.FormatStyle.Component, matches requirements: Set<String>) -> URL.FormatStyle.HostDisplayOption { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public static var never: URL.FormatStyle.HostDisplayOption { fatalError() }
    public static var omitIfHTTPFamily: URL.FormatStyle.HostDisplayOption { fatalError() }
    public static func omitSpecificSubdomains(_ subdomainsToOmit: Set<String>, includeMultiLevelSubdomains omitMultiLevelSubdomains: Bool) -> URL.FormatStyle.HostDisplayOption { fatalError() }
    public static func omitSpecificSubdomains(_ subdomainsToOmit: Set<String>, includeMultiLevelSubdomains omitMultiLevelSubdomains: Bool, when component: URL.FormatStyle.Component, matches requirements: Set<String>) -> URL.FormatStyle.HostDisplayOption { fatalError() }
    public static func omitWhen(_ component: URL.FormatStyle.Component, matches requirements: Set<String>) -> URL.FormatStyle.HostDisplayOption { fatalError() }
}

public extension URL.ParseStrategy {
    public func consuming(_ input: String, startingAt index: String.Index, in bounds: Range<String.Index>) throws -> (upperBound: String.Index, output: URL)? { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func fragment(_ strategy: URL.ParseStrategy.ComponentParseStrategy<String>) -> URL.ParseStrategy { fatalError() }
    public func host(_ strategy: URL.ParseStrategy.ComponentParseStrategy<String>) -> URL.ParseStrategy { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(scheme: URL.ParseStrategy.ComponentParseStrategy<String>, user: URL.ParseStrategy.ComponentParseStrategy<String>, password: URL.ParseStrategy.ComponentParseStrategy<String>, host: URL.ParseStrategy.ComponentParseStrategy<String>, port: URL.ParseStrategy.ComponentParseStrategy<Int>, path: URL.ParseStrategy.ComponentParseStrategy<String>, query: URL.ParseStrategy.ComponentParseStrategy<String>, fragment: URL.ParseStrategy.ComponentParseStrategy<String>) { fatalError() }
    public func parse(_ value: String) throws -> URL { fatalError() }
    public func password(_ strategy: URL.ParseStrategy.ComponentParseStrategy<String>) -> URL.ParseStrategy { fatalError() }
    public func path(_ strategy: URL.ParseStrategy.ComponentParseStrategy<String>) -> URL.ParseStrategy { fatalError() }
    public func port(_ strategy: URL.ParseStrategy.ComponentParseStrategy<Int>) -> URL.ParseStrategy { fatalError() }
    public func query(_ strategy: URL.ParseStrategy.ComponentParseStrategy<String>) -> URL.ParseStrategy { fatalError() }
    public func scheme(_ strategy: URL.ParseStrategy.ComponentParseStrategy<String>) -> URL.ParseStrategy { fatalError() }
    public static var url: URL.ParseStrategy { fatalError() }
    public static func url(scheme: URL.ParseStrategy.ComponentParseStrategy<String>, user: URL.ParseStrategy.ComponentParseStrategy<String>, password: URL.ParseStrategy.ComponentParseStrategy<String>, host: URL.ParseStrategy.ComponentParseStrategy<String>, port: URL.ParseStrategy.ComponentParseStrategy<Int>, path: URL.ParseStrategy.ComponentParseStrategy<String>, query: URL.ParseStrategy.ComponentParseStrategy<String>, fragment: URL.ParseStrategy.ComponentParseStrategy<String>) -> Self { fatalError() }
    public func user(_ strategy: URL.ParseStrategy.ComponentParseStrategy<String>) -> URL.ParseStrategy { fatalError() }
}

public extension URLAuthenticationChallenge {
    public var error: (any Error)? { get { fatalError() } }
    public var failureResponse: URLResponse? { get { fatalError() } }
    public convenience init(authenticationChallenge challenge: URLAuthenticationChallenge, sender: any URLAuthenticationChallengeSender) { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(protectionSpace space: URLProtectionSpace, proposedCredential credential: URLCredential?, previousFailureCount: Int, failureResponse response: URLResponse?, error: (any Error)?, sender: any URLAuthenticationChallengeSender) { fatalError() }
    public var previousFailureCount: Int { get { fatalError() } }
    public var proposedCredential: URLCredential? { get { fatalError() } }
    public var protectionSpace: URLProtectionSpace { get { fatalError() } }
    public var sender: (any URLAuthenticationChallengeSender)? { get { fatalError() } }
}

public extension URLCache {
    public func cachedResponse(for dataTask: URLSessionDataTask) async -> CachedURLResponse? { fatalError() }
    public var currentDiskUsage: Int { get { fatalError() } }
    public var currentMemoryUsage: Int { get { fatalError() } }
    public var diskCapacity: Int { get { fatalError() } set { fatalError() } }
    public func getCachedResponse(for dataTask: URLSessionDataTask, completionHandler: @escaping @Sendable (CachedURLResponse?) -> Void) { fatalError() }
    public convenience init(memoryCapacity: Int, diskCapacity: Int, directory: URL?) { fatalError() }
    public convenience init(memoryCapacity: Int, diskCapacity: Int, diskPath path: String?) { fatalError() }
    public var memoryCapacity: Int { get { fatalError() } set { fatalError() } }
    public func removeAllCachedResponses() { fatalError() }
    public func removeCachedResponse(for dataTask: URLSessionDataTask) { fatalError() }
    public func removeCachedResponses(since date: Date) { fatalError() }
    public class var shared: URLCache { fatalError() }
    public func storeCachedResponse(_ cachedResponse: CachedURLResponse, for dataTask: URLSessionDataTask) { fatalError() }
}

public extension URLComponents {
    public var encodedHost: String? { get { fatalError() } set { fatalError() } }
    public init?(string: String, encodingInvalidCharacters: Bool) { fatalError() }
    public init?(url: URL, resolvingAgainstBaseURL resolve: Bool) { fatalError() }
    public var percentEncodedFragment: String? { get { fatalError() } set { fatalError() } }
    public var percentEncodedHost: String? { get { fatalError() } set { fatalError() } }
    public var percentEncodedPassword: String? { get { fatalError() } set { fatalError() } }
    public var percentEncodedPath: String { get { fatalError() } set { fatalError() } }
    public var percentEncodedQuery: String? { get { fatalError() } set { fatalError() } }
    public var percentEncodedQueryItems: [URLQueryItem]? { get { fatalError() } set { fatalError() } }
    public var percentEncodedUser: String? { get { fatalError() } set { fatalError() } }
    public var rangeOfFragment: Range<String.Index>? { get { fatalError() } }
    public var rangeOfHost: Range<String.Index>? { get { fatalError() } }
    public var rangeOfPassword: Range<String.Index>? { get { fatalError() } }
    public var rangeOfPath: Range<String.Index>? { get { fatalError() } }
    public var rangeOfPort: Range<String.Index>? { get { fatalError() } }
    public var rangeOfQuery: Range<String.Index>? { get { fatalError() } }
    public var rangeOfScheme: Range<String.Index>? { get { fatalError() } }
    public var rangeOfUser: Range<String.Index>? { get { fatalError() } }
}

public extension URLCredential {
    public var certificates: [Any] { get { fatalError() } }
    public var hasPassword: Bool { get { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(user: String, password: String, persistence: URLCredential.Persistence) { fatalError() }
    public var password: String? { get { fatalError() } }
    public var persistence: URLCredential.Persistence { get { fatalError() } }
    public var user: String? { get { fatalError() } }
}

public extension URLCredentialStorage {
    public var allCredentials: [URLProtectionSpace : [String : URLCredential]] { get { fatalError() } }
    public func credentials(for space: URLProtectionSpace) -> [String : URLCredential]? { fatalError() }
    public func credentials(for protectionSpace: URLProtectionSpace, task: URLSessionTask) async -> [String : URLCredential]? { fatalError() }
    public func defaultCredential(for space: URLProtectionSpace) -> URLCredential? { fatalError() }
    public func defaultCredential(for space: URLProtectionSpace, task: URLSessionTask) async -> URLCredential? { fatalError() }
    public func getCredentials(for protectionSpace: URLProtectionSpace, task: URLSessionTask, completionHandler: @escaping @Sendable ([String : URLCredential]?) -> Void) { fatalError() }
    public func getDefaultCredential(for space: URLProtectionSpace, task: URLSessionTask, completionHandler: @escaping @Sendable (URLCredential?) -> Void) { fatalError() }
    public func remove(_ credential: URLCredential, for space: URLProtectionSpace) { fatalError() }
    public func remove(_ credential: URLCredential, for space: URLProtectionSpace, options: [String : Any]?) { fatalError() }
    public func remove(_ credential: URLCredential, for protectionSpace: URLProtectionSpace, options: [String : Any]?, task: URLSessionTask) { fatalError() }
    public func set(_ credential: URLCredential, for space: URLProtectionSpace) { fatalError() }
    public func set(_ credential: URLCredential, for protectionSpace: URLProtectionSpace, task: URLSessionTask) { fatalError() }
    public func setDefaultCredential(_ credential: URLCredential, for space: URLProtectionSpace) { fatalError() }
    public func setDefaultCredential(_ credential: URLCredential, for protectionSpace: URLProtectionSpace, task: URLSessionTask) { fatalError() }
    public class var shared: URLCredentialStorage { fatalError() }
}

public extension URLError {
    public static var appTransportSecurityRequiresSecureConnection: URLError.Code { fatalError() }
    public static var backgroundSessionInUseByAnotherProcess: URLError.Code { fatalError() }
    public static var backgroundSessionRequiresSharedContainer: URLError.Code { fatalError() }
    public static var backgroundSessionWasDisconnected: URLError.Code { fatalError() }
    public var backgroundTaskCancelledReason: URLError.BackgroundTaskCancelledReason? { get { fatalError() } }
    public static var badServerResponse: URLError.Code { fatalError() }
    public static var badURL: URLError.Code { fatalError() }
    public static var callIsActive: URLError.Code { fatalError() }
    public static var cancelled: URLError.Code { fatalError() }
    public static var cannotCloseFile: URLError.Code { fatalError() }
    public static var cannotConnectToHost: URLError.Code { fatalError() }
    public static var cannotCreateFile: URLError.Code { fatalError() }
    public static var cannotDecodeContentData: URLError.Code { fatalError() }
    public static var cannotDecodeRawData: URLError.Code { fatalError() }
    public static var cannotFindHost: URLError.Code { fatalError() }
    public static var cannotLoadFromNetwork: URLError.Code { fatalError() }
    public static var cannotMoveFile: URLError.Code { fatalError() }
    public static var cannotOpenFile: URLError.Code { fatalError() }
    public static var cannotParseResponse: URLError.Code { fatalError() }
    public static var cannotRemoveFile: URLError.Code { fatalError() }
    public static var cannotWriteToFile: URLError.Code { fatalError() }
    public static var clientCertificateRejected: URLError.Code { fatalError() }
    public static var clientCertificateRequired: URLError.Code { fatalError() }
    public var code: Self.Code { get { fatalError() } }
    public static var dataLengthExceedsMaximum: URLError.Code { fatalError() }
    public static var dataNotAllowed: URLError.Code { fatalError() }
    public static var dnsLookupFailed: URLError.Code { fatalError() }
    public static var downloadDecodingFailedMidStream: URLError.Code { fatalError() }
    public static var downloadDecodingFailedToComplete: URLError.Code { fatalError() }
    public var downloadTaskResumeData: Data? { get { fatalError() } }
    public var errorCode: Int { get { fatalError() } }
    public static var errorDomain: String { fatalError() }
    public var errorUserInfo: [String : Any] { get { fatalError() } }
    public var failingURL: URL? { get { fatalError() } }
    public var failureURLString: String? { get { fatalError() } }
    public static var fileDoesNotExist: URLError.Code { fatalError() }
    public static var fileIsDirectory: URLError.Code { fatalError() }
    public static var httpTooManyRedirects: URLError.Code { fatalError() }
    public init(_ code: Self.Code, userInfo: [String : Any]) { fatalError() }
    public static var internationalRoamingOff: URLError.Code { fatalError() }
    public var localizedDescription: String { get { fatalError() } }
    public static var networkConnectionLost: URLError.Code { fatalError() }
    public var networkUnavailableReason: URLError.NetworkUnavailableReason? { get { fatalError() } }
    public static var noPermissionsToReadFile: URLError.Code { fatalError() }
    public static var notConnectedToInternet: URLError.Code { fatalError() }
    public static var redirectToNonExistentLocation: URLError.Code { fatalError() }
    public static var requestBodyStreamExhausted: URLError.Code { fatalError() }
    public static var resourceUnavailable: URLError.Code { fatalError() }
    public static var secureConnectionFailed: URLError.Code { fatalError() }
    public static var serverCertificateHasBadDate: URLError.Code { fatalError() }
    public static var serverCertificateHasUnknownRoot: URLError.Code { fatalError() }
    public static var serverCertificateNotYetValid: URLError.Code { fatalError() }
    public static var serverCertificateUntrusted: URLError.Code { fatalError() }
    public static var timedOut: URLError.Code { fatalError() }
    public static var unknown: URLError.Code { fatalError() }
    public static var unsupportedURL: URLError.Code { fatalError() }
    public var uploadTaskResumeData: Data? { get { fatalError() } }
    public static var userAuthenticationRequired: URLError.Code { fatalError() }
    public static var userCancelledAuthentication: URLError.Code { fatalError() }
    public var userInfo: [String : Any] { get { fatalError() } }
    public static var zeroByteResource: URLError.Code { fatalError() }
}

public extension URLError.BackgroundTaskCancelledReason {
    public var rawValue: Int { get { fatalError() } }
}

public extension URLError.Code {
    public static var appTransportSecurityRequiresSecureConnection: URLError.Code { fatalError() }
    public static var backgroundSessionInUseByAnotherProcess: URLError.Code { fatalError() }
    public static var backgroundSessionRequiresSharedContainer: URLError.Code { fatalError() }
    public static var backgroundSessionWasDisconnected: URLError.Code { fatalError() }
    public static var badServerResponse: URLError.Code { fatalError() }
    public static var badURL: URLError.Code { fatalError() }
    public static var callIsActive: URLError.Code { fatalError() }
    public static var cancelled: URLError.Code { fatalError() }
    public static var cannotCloseFile: URLError.Code { fatalError() }
    public static var cannotConnectToHost: URLError.Code { fatalError() }
    public static var cannotCreateFile: URLError.Code { fatalError() }
    public static var cannotDecodeContentData: URLError.Code { fatalError() }
    public static var cannotDecodeRawData: URLError.Code { fatalError() }
    public static var cannotFindHost: URLError.Code { fatalError() }
    public static var cannotLoadFromNetwork: URLError.Code { fatalError() }
    public static var cannotMoveFile: URLError.Code { fatalError() }
    public static var cannotOpenFile: URLError.Code { fatalError() }
    public static var cannotParseResponse: URLError.Code { fatalError() }
    public static var cannotRemoveFile: URLError.Code { fatalError() }
    public static var cannotWriteToFile: URLError.Code { fatalError() }
    public static var clientCertificateRejected: URLError.Code { fatalError() }
    public static var clientCertificateRequired: URLError.Code { fatalError() }
    public static var dataLengthExceedsMaximum: URLError.Code { fatalError() }
    public static var dataNotAllowed: URLError.Code { fatalError() }
    public static var dnsLookupFailed: URLError.Code { fatalError() }
    public static var downloadDecodingFailedMidStream: URLError.Code { fatalError() }
    public static var downloadDecodingFailedToComplete: URLError.Code { fatalError() }
    public static var fileDoesNotExist: URLError.Code { fatalError() }
    public static var fileIsDirectory: URLError.Code { fatalError() }
    public static var httpTooManyRedirects: URLError.Code { fatalError() }
    public static var internationalRoamingOff: URLError.Code { fatalError() }
    public static var networkConnectionLost: URLError.Code { fatalError() }
    public static var noPermissionsToReadFile: URLError.Code { fatalError() }
    public static var notConnectedToInternet: URLError.Code { fatalError() }
    public static var redirectToNonExistentLocation: URLError.Code { fatalError() }
    public static var requestBodyStreamExhausted: URLError.Code { fatalError() }
    public static var resourceUnavailable: URLError.Code { fatalError() }
    public static var secureConnectionFailed: URLError.Code { fatalError() }
    public static var serverCertificateHasBadDate: URLError.Code { fatalError() }
    public static var serverCertificateHasUnknownRoot: URLError.Code { fatalError() }
    public static var serverCertificateNotYetValid: URLError.Code { fatalError() }
    public static var serverCertificateUntrusted: URLError.Code { fatalError() }
    public static var timedOut: URLError.Code { fatalError() }
    public static var unknown: URLError.Code { fatalError() }
    public static var unsupportedURL: URLError.Code { fatalError() }
    public static var userAuthenticationRequired: URLError.Code { fatalError() }
    public static var userCancelledAuthentication: URLError.Code { fatalError() }
    public static var zeroByteResource: URLError.Code { fatalError() }
    // UNPARSED func: static func ~= (match: Self, error: any Error) -> Bool
}

public extension URLError.NetworkUnavailableReason {
    public var rawValue: Int { get { fatalError() } }
}

public extension URLFileProtection {
    public static var complete: URLFileProtection { fatalError() }
    public static var completeUnlessOpen: URLFileProtection { fatalError() }
    public static var completeUntilFirstUserAuthentication: URLFileProtection { fatalError() }
    public static var none: URLFileProtection { fatalError() }
}

public extension URLFileResourceType {
    public static var blockSpecial: URLFileResourceType { fatalError() }
    public static var characterSpecial: URLFileResourceType { fatalError() }
    public static var directory: URLFileResourceType { fatalError() }
    public static var namedPipe: URLFileResourceType { fatalError() }
    public static var regular: URLFileResourceType { fatalError() }
    public static var socket: URLFileResourceType { fatalError() }
    public static var symbolicLink: URLFileResourceType { fatalError() }
    public static var unknown: URLFileResourceType { fatalError() }
}

public extension URLProtectionSpace {
    public var authenticationMethod: String { get { fatalError() } }
    public var distinguishedNames: [Data]? { get { fatalError() } }
    public var host: String { get { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(host: String, port: Int, protocol: String?, realm: String?, authenticationMethod: String?) { fatalError() }
    public convenience init(proxyHost host: String, port: Int, type: String?, realm: String?, authenticationMethod: String?) { fatalError() }
    public func isProxy() -> Bool { fatalError() }
    public var port: Int { get { fatalError() } }
    public var `protocol`: String? { get { fatalError() } }
    public var proxyType: String? { get { fatalError() } }
    public var realm: String? { get { fatalError() } }
    public var receivesCredentialSecurely: Bool { get { fatalError() } }
}

public extension URLProtocol {
    public var cachedResponse: CachedURLResponse? { get { fatalError() } }
    public class func canInit(with task: URLSessionTask) -> Bool { fatalError() }
    public class func canonicalRequest(for request: URLRequest) -> URLRequest { fatalError() }
    public var client: (any URLProtocolClient)? { get { fatalError() } }
    public convenience init(request: URLRequest, cachedResponse: CachedURLResponse?, client: (any URLProtocolClient)?) { fatalError() }
    public convenience init(task: URLSessionTask, cachedResponse: CachedURLResponse?, client: (any URLProtocolClient)?) { fatalError() }
    public class func property(forKey key: String, in request: URLRequest) -> Any? { fatalError() }
    public class func registerClass(_ protocolClass: AnyClass) -> Bool { fatalError() }
    public class func removeProperty(forKey key: String, in request: NSMutableURLRequest) { fatalError() }
    public var request: URLRequest { get { fatalError() } }
    public class func requestIsCacheEquivalent(_ a: URLRequest, to b: URLRequest) -> Bool { fatalError() }
    public class func setProperty(_ value: Any, forKey key: String, in request: NSMutableURLRequest) { fatalError() }
    public func startLoading() { fatalError() }
    public func stopLoading() { fatalError() }
    public var task: URLSessionTask? { get { fatalError() } }
    public class func unregisterClass(_ protocolClass: AnyClass) { fatalError() }
}

public extension URLRequest {
    public mutating func addValue(_ value: String, forHTTPHeaderField field: String) { fatalError() }
    public var allHTTPHeaderFields: [String : String]? { get { fatalError() } set { fatalError() } }
    public var allowsCellularAccess: Bool { get { fatalError() } set { fatalError() } }
    public var allowsConstrainedNetworkAccess: Bool { get { fatalError() } set { fatalError() } }
    public var allowsExpensiveNetworkAccess: Bool { get { fatalError() } set { fatalError() } }
    public var allowsPersistentDNS: Bool { get { fatalError() } set { fatalError() } }
    public var assumesHTTP3Capable: Bool { get { fatalError() } set { fatalError() } }
    public var attribution: URLRequest.Attribution { get { fatalError() } set { fatalError() } }
    public var cachePolicy: URLRequest.CachePolicy { get { fatalError() } set { fatalError() } }
    public var customMirror: Mirror { get { fatalError() } }
    public var debugDescription: String { get { fatalError() } }
    public var description: String { get { fatalError() } }
    public var httpBody: Data? { get { fatalError() } set { fatalError() } }
    public var httpBodyStream: InputStream? { get { fatalError() } set { fatalError() } }
    public var httpMethod: String? { get { fatalError() } set { fatalError() } }
    public var httpShouldHandleCookies: Bool { get { fatalError() } set { fatalError() } }
    public var httpShouldUsePipelining: Bool { get { fatalError() } set { fatalError() } }
    public init(url: URL, cachePolicy: URLRequest.CachePolicy, timeoutInterval: TimeInterval) { fatalError() }
    public var mainDocumentURL: URL? { get { fatalError() } set { fatalError() } }
    public var networkServiceType: URLRequest.NetworkServiceType { get { fatalError() } set { fatalError() } }
    public var requiresDNSSECValidation: Bool { get { fatalError() } set { fatalError() } }
    public mutating func setValue(_ value: String?, forHTTPHeaderField field: String) { fatalError() }
    public var timeoutInterval: TimeInterval { get { fatalError() } set { fatalError() } }
    public var url: URL? { get { fatalError() } set { fatalError() } }
    public func value(forHTTPHeaderField field: String) -> String? { fatalError() }
}

public extension URLResource {
    public var bundle: Bundle { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init(name: String, subdirectory: String?, locale: Locale, bundle: Bundle) { fatalError() }
    public var locale: Locale { fatalError() }
    public var name: String { fatalError() }
    public var subdirectory: String? { fatalError() }
}

public extension URLResourceKey {
    public static var addedToDirectoryDateKey: URLResourceKey { fatalError() }
    public static var applicationIsScriptableKey: URLResourceKey { fatalError() }
    public static var attributeModificationDateKey: URLResourceKey { fatalError() }
    public static var canonicalPathKey: URLResourceKey { fatalError() }
    public static var contentAccessDateKey: URLResourceKey { fatalError() }
    public static var contentModificationDateKey: URLResourceKey { fatalError() }
    public static var contentTypeKey: URLResourceKey { fatalError() }
    public static var creationDateKey: URLResourceKey { fatalError() }
    public static var customIconKey: URLResourceKey { fatalError() }
    public static var directoryEntryCountKey: URLResourceKey { fatalError() }
    public static var documentIdentifierKey: URLResourceKey { fatalError() }
    public static var effectiveIconKey: URLResourceKey { fatalError() }
    public static var fileAllocatedSizeKey: URLResourceKey { fatalError() }
    public static var fileContentIdentifierKey: URLResourceKey { fatalError() }
    public static var fileIdentifierKey: URLResourceKey { fatalError() }
    public static var fileProtectionKey: URLResourceKey { fatalError() }
    public static var fileResourceIdentifierKey: URLResourceKey { fatalError() }
    public static var fileResourceTypeKey: URLResourceKey { fatalError() }
    public static var fileSecurityKey: URLResourceKey { fatalError() }
    public static var fileSizeKey: URLResourceKey { fatalError() }
    public static var generationIdentifierKey: URLResourceKey { fatalError() }
    public static var hasHiddenExtensionKey: URLResourceKey { fatalError() }
    public static var isAliasFileKey: URLResourceKey { fatalError() }
    public static var isApplicationKey: URLResourceKey { fatalError() }
    public static var isDirectoryKey: URLResourceKey { fatalError() }
    public static var isExcludedFromBackupKey: URLResourceKey { fatalError() }
    public static var isExecutableKey: URLResourceKey { fatalError() }
    public static var isHiddenKey: URLResourceKey { fatalError() }
    public static var isMountTriggerKey: URLResourceKey { fatalError() }
    public static var isPackageKey: URLResourceKey { fatalError() }
    public static var isPurgeableKey: URLResourceKey { fatalError() }
    public static var isReadableKey: URLResourceKey { fatalError() }
    public static var isRegularFileKey: URLResourceKey { fatalError() }
    public static var isSparseKey: URLResourceKey { fatalError() }
    public static var isSymbolicLinkKey: URLResourceKey { fatalError() }
    public static var isSystemImmutableKey: URLResourceKey { fatalError() }
    public static var isUbiquitousItemKey: URLResourceKey { fatalError() }
    public static var isUserImmutableKey: URLResourceKey { fatalError() }
    public static var isVolumeKey: URLResourceKey { fatalError() }
    public static var isWritableKey: URLResourceKey { fatalError() }
    public static var keysOfUnsetValuesKey: URLResourceKey { fatalError() }
    public static var labelColorKey: URLResourceKey { fatalError() }
    public static var labelNumberKey: URLResourceKey { fatalError() }
    public static var linkCountKey: URLResourceKey { fatalError() }
    public static var localizedLabelKey: URLResourceKey { fatalError() }
    public static var localizedNameKey: URLResourceKey { fatalError() }
    public static var localizedTypeDescriptionKey: URLResourceKey { fatalError() }
    public static var mayHaveExtendedAttributesKey: URLResourceKey { fatalError() }
    public static var mayShareFileContentKey: URLResourceKey { fatalError() }
    public static var nameKey: URLResourceKey { fatalError() }
    public static var parentDirectoryURLKey: URLResourceKey { fatalError() }
    public static var pathKey: URLResourceKey { fatalError() }
    public static var preferredIOBlockSizeKey: URLResourceKey { fatalError() }
    public static var quarantinePropertiesKey: URLResourceKey { fatalError() }
    public static var tagNamesKey: URLResourceKey { fatalError() }
    public static var thumbnailDictionaryKey: URLResourceKey { fatalError() }
    public static var thumbnailKey: URLResourceKey { fatalError() }
    public static var totalFileAllocatedSizeKey: URLResourceKey { fatalError() }
    public static var totalFileSizeKey: URLResourceKey { fatalError() }
    public static var typeIdentifierKey: URLResourceKey { fatalError() }
    public static var ubiquitousItemContainerDisplayNameKey: URLResourceKey { fatalError() }
    public static var ubiquitousItemDownloadRequestedKey: URLResourceKey { fatalError() }
    public static var ubiquitousItemDownloadingErrorKey: URLResourceKey { fatalError() }
    public static var ubiquitousItemDownloadingStatusKey: URLResourceKey { fatalError() }
    public static var ubiquitousItemHasUnresolvedConflictsKey: URLResourceKey { fatalError() }
    public static var ubiquitousItemIsDownloadingKey: URLResourceKey { fatalError() }
    public static var ubiquitousItemIsExcludedFromSyncKey: URLResourceKey { fatalError() }
    public static var ubiquitousItemIsSharedKey: URLResourceKey { fatalError() }
    public static var ubiquitousItemIsUploadedKey: URLResourceKey { fatalError() }
    public static var ubiquitousItemIsUploadingKey: URLResourceKey { fatalError() }
    public static var ubiquitousItemUploadingErrorKey: URLResourceKey { fatalError() }
    public static var ubiquitousSharedItemCurrentUserPermissionsKey: URLResourceKey { fatalError() }
    public static var ubiquitousSharedItemCurrentUserRoleKey: URLResourceKey { fatalError() }
    public static var ubiquitousSharedItemMostRecentEditorNameComponentsKey: URLResourceKey { fatalError() }
    public static var ubiquitousSharedItemOwnerNameComponentsKey: URLResourceKey { fatalError() }
    public static var volumeAvailableCapacityForImportantUsageKey: URLResourceKey { fatalError() }
    public static var volumeAvailableCapacityForOpportunisticUsageKey: URLResourceKey { fatalError() }
    public static var volumeAvailableCapacityKey: URLResourceKey { fatalError() }
    public static var volumeCreationDateKey: URLResourceKey { fatalError() }
    public static var volumeIdentifierKey: URLResourceKey { fatalError() }
    public static var volumeIsAutomountedKey: URLResourceKey { fatalError() }
    public static var volumeIsBrowsableKey: URLResourceKey { fatalError() }
    public static var volumeIsEjectableKey: URLResourceKey { fatalError() }
    public static var volumeIsEncryptedKey: URLResourceKey { fatalError() }
    public static var volumeIsInternalKey: URLResourceKey { fatalError() }
    public static var volumeIsJournalingKey: URLResourceKey { fatalError() }
    public static var volumeIsLocalKey: URLResourceKey { fatalError() }
    public static var volumeIsReadOnlyKey: URLResourceKey { fatalError() }
    public static var volumeIsRemovableKey: URLResourceKey { fatalError() }
    public static var volumeIsRootFileSystemKey: URLResourceKey { fatalError() }
    public static var volumeLocalizedFormatDescriptionKey: URLResourceKey { fatalError() }
    public static var volumeLocalizedNameKey: URLResourceKey { fatalError() }
    public static var volumeMaximumFileSizeKey: URLResourceKey { fatalError() }
    public static var volumeMountFromLocationKey: URLResourceKey { fatalError() }
    public static var volumeNameKey: URLResourceKey { fatalError() }
    public static var volumeResourceCountKey: URLResourceKey { fatalError() }
    public static var volumeSubtypeKey: URLResourceKey { fatalError() }
    public static var volumeSupportsAccessPermissionsKey: URLResourceKey { fatalError() }
    public static var volumeSupportsAdvisoryFileLockingKey: URLResourceKey { fatalError() }
    public static var volumeSupportsCasePreservedNamesKey: URLResourceKey { fatalError() }
    public static var volumeSupportsCaseSensitiveNamesKey: URLResourceKey { fatalError() }
    public static var volumeSupportsCompressionKey: URLResourceKey { fatalError() }
    public static var volumeSupportsExclusiveRenamingKey: URLResourceKey { fatalError() }
    public static var volumeSupportsExtendedSecurityKey: URLResourceKey { fatalError() }
    public static var volumeSupportsFileCloningKey: URLResourceKey { fatalError() }
    public static var volumeSupportsFileProtectionKey: URLResourceKey { fatalError() }
    public static var volumeSupportsHardLinksKey: URLResourceKey { fatalError() }
    public static var volumeSupportsImmutableFilesKey: URLResourceKey { fatalError() }
    public static var volumeSupportsJournalingKey: URLResourceKey { fatalError() }
    public static var volumeSupportsPersistentIDsKey: URLResourceKey { fatalError() }
    public static var volumeSupportsRenamingKey: URLResourceKey { fatalError() }
    public static var volumeSupportsRootDirectoryDatesKey: URLResourceKey { fatalError() }
    public static var volumeSupportsSparseFilesKey: URLResourceKey { fatalError() }
    public static var volumeSupportsSwapRenamingKey: URLResourceKey { fatalError() }
    public static var volumeSupportsSymbolicLinksKey: URLResourceKey { fatalError() }
    public static var volumeSupportsVolumeSizesKey: URLResourceKey { fatalError() }
    public static var volumeSupportsZeroRunsKey: URLResourceKey { fatalError() }
    public static var volumeTotalCapacityKey: URLResourceKey { fatalError() }
    public static var volumeTypeNameKey: URLResourceKey { fatalError() }
    public static var volumeURLForRemountingKey: URLResourceKey { fatalError() }
    public static var volumeURLKey: URLResourceKey { fatalError() }
    public static var volumeUUIDStringKey: URLResourceKey { fatalError() }
}

public extension URLResourceValues {
    public var addedToDirectoryDate: Date? { get { fatalError() } }
    public var allValues: [URLResourceKey : Any] { get { fatalError() } }
    public var applicationIsScriptable: Bool? { get { fatalError() } }
    public var attributeModificationDate: Date? { get { fatalError() } }
    public var canonicalPath: String? { get { fatalError() } }
    public var contentAccessDate: Date? { get { fatalError() } set { fatalError() } }
    public var creationDate: Date? { get { fatalError() } set { fatalError() } }
    public var directoryEntryCount: Int? { get { fatalError() } }
    public var documentIdentifier: Int? { get { fatalError() } }
    public var fileAllocatedSize: Int? { get { fatalError() } }
    public var fileContentIdentifier: Int64? { get { fatalError() } }
    public var fileIdentifier: UInt64? { get { fatalError() } }
    public var fileProtection: URLFileProtection? { get { fatalError() } }
    public var fileResourceIdentifier: (NSCopying & NSSecureCoding & NSObjectProtocol)? { get { fatalError() } }
    public var fileResourceType: URLFileResourceType? { get { fatalError() } }
    public var fileSecurity: NSFileSecurity? { get { fatalError() } set { fatalError() } }
    public var generationIdentifier: (NSCopying & NSSecureCoding & NSObjectProtocol)? { get { fatalError() } }
    public var hasHiddenExtension: Bool? { get { fatalError() } set { fatalError() } }
    public var isAliasFile: Bool? { get { fatalError() } }
    public var isApplication: Bool? { get { fatalError() } }
    public var isExcludedFromBackup: Bool? { get { fatalError() } set { fatalError() } }
    public var isExecutable: Bool? { get { fatalError() } }
    public var isHidden: Bool? { get { fatalError() } set { fatalError() } }
    public var isMountTrigger: Bool? { get { fatalError() } }
    public var isPackage: Bool? { get { fatalError() } set { fatalError() } }
    public var isPurgeable: Bool? { get { fatalError() } }
    public var isReadable: Bool? { get { fatalError() } }
    public var isRegularFile: Bool? { get { fatalError() } }
    public var isSparse: Bool? { get { fatalError() } }
    public var isSymbolicLink: Bool? { get { fatalError() } }
    public var isSystemImmutable: Bool? { get { fatalError() } }
    public var isUbiquitousItem: Bool? { get { fatalError() } }
    public var isUserImmutable: Bool? { get { fatalError() } set { fatalError() } }
    public var isVolume: Bool? { get { fatalError() } }
    public var isWritable: Bool? { get { fatalError() } }
    public var labelNumber: Int? { get { fatalError() } set { fatalError() } }
    public var linkCount: Int? { get { fatalError() } }
    public var localizedLabel: String? { get { fatalError() } }
    public var localizedName: String? { get { fatalError() } }
    public var localizedTypeDescription: String? { get { fatalError() } }
    public var mayHaveExtendedAttributes: Bool? { get { fatalError() } }
    public var mayShareFileContent: Bool? { get { fatalError() } }
    public var parentDirectory: URL? { get { fatalError() } }
    public var preferredIOBlockSize: Int? { get { fatalError() } }
    public var quarantineProperties: [String : Any]? { get { fatalError() } set { fatalError() } }
    public var tagNames: [String]? { get { fatalError() } }
    public var totalFileAllocatedSize: Int? { get { fatalError() } }
    public var totalFileSize: Int? { get { fatalError() } }
    public var typeIdentifier: String? { get { fatalError() } }
    public var ubiquitousItemContainerDisplayName: String? { get { fatalError() } }
    public var ubiquitousItemDownloadRequested: Bool? { get { fatalError() } }
    public var ubiquitousItemDownloadingError: NSError? { get { fatalError() } }
    public var ubiquitousItemDownloadingStatus: URLUbiquitousItemDownloadingStatus? { get { fatalError() } }
    public var ubiquitousItemHasUnresolvedConflicts: Bool? { get { fatalError() } }
    public var ubiquitousItemIsDownloading: Bool? { get { fatalError() } }
    public var ubiquitousItemIsExcludedFromSync: Bool? { get { fatalError() } set { fatalError() } }
    public var ubiquitousItemIsShared: Bool? { get { fatalError() } }
    public var ubiquitousItemIsUploaded: Bool? { get { fatalError() } }
    public var ubiquitousItemIsUploading: Bool? { get { fatalError() } }
    public var ubiquitousItemUploadingError: NSError? { get { fatalError() } }
    public var ubiquitousSharedItemCurrentUserPermissions: URLUbiquitousSharedItemPermissions? { get { fatalError() } }
    public var ubiquitousSharedItemCurrentUserRole: URLUbiquitousSharedItemRole? { get { fatalError() } }
    public var ubiquitousSharedItemMostRecentEditorNameComponents: PersonNameComponents? { get { fatalError() } }
    public var ubiquitousSharedItemOwnerNameComponents: PersonNameComponents? { get { fatalError() } }
    public var volume: URL? { get { fatalError() } }
    public var volumeAvailableCapacity: Int? { get { fatalError() } }
    public var volumeAvailableCapacityForImportantUsage: Int64? { get { fatalError() } }
    public var volumeAvailableCapacityForOpportunisticUsage: Int64? { get { fatalError() } }
    public var volumeCreationDate: Date? { get { fatalError() } }
    public var volumeIdentifier: (NSCopying & NSSecureCoding & NSObjectProtocol)? { get { fatalError() } }
    public var volumeIsAutomounted: Bool? { get { fatalError() } }
    public var volumeIsBrowsable: Bool? { get { fatalError() } }
    public var volumeIsEjectable: Bool? { get { fatalError() } }
    public var volumeIsEncrypted: Bool? { get { fatalError() } }
    public var volumeIsInternal: Bool? { get { fatalError() } }
    public var volumeIsJournaling: Bool? { get { fatalError() } }
    public var volumeIsLocal: Bool? { get { fatalError() } }
    public var volumeIsReadOnly: Bool? { get { fatalError() } }
    public var volumeIsRemovable: Bool? { get { fatalError() } }
    public var volumeIsRootFileSystem: Bool? { get { fatalError() } }
    public var volumeLocalizedFormatDescription: String? { get { fatalError() } }
    public var volumeLocalizedName: String? { get { fatalError() } }
    public var volumeMaximumFileSize: Int? { get { fatalError() } }
    public var volumeMountFromLocation: String? { get { fatalError() } }
    public var volumeName: String? { get { fatalError() } set { fatalError() } }
    public var volumeResourceCount: Int? { get { fatalError() } }
    public var volumeSubtype: Int? { get { fatalError() } }
    public var volumeSupportsAccessPermissions: Bool? { get { fatalError() } }
    public var volumeSupportsAdvisoryFileLocking: Bool? { get { fatalError() } }
    public var volumeSupportsCasePreservedNames: Bool? { get { fatalError() } }
    public var volumeSupportsCaseSensitiveNames: Bool? { get { fatalError() } }
    public var volumeSupportsCompression: Bool? { get { fatalError() } }
    public var volumeSupportsExclusiveRenaming: Bool? { get { fatalError() } }
    public var volumeSupportsExtendedSecurity: Bool? { get { fatalError() } }
    public var volumeSupportsFileCloning: Bool? { get { fatalError() } }
    public var volumeSupportsHardLinks: Bool? { get { fatalError() } }
    public var volumeSupportsImmutableFiles: Bool? { get { fatalError() } }
    public var volumeSupportsJournaling: Bool? { get { fatalError() } }
    public var volumeSupportsPersistentIDs: Bool? { get { fatalError() } }
    public var volumeSupportsRenaming: Bool? { get { fatalError() } }
    public var volumeSupportsRootDirectoryDates: Bool? { get { fatalError() } }
    public var volumeSupportsSparseFiles: Bool? { get { fatalError() } }
    public var volumeSupportsSwapRenaming: Bool? { get { fatalError() } }
    public var volumeSupportsSymbolicLinks: Bool? { get { fatalError() } }
    public var volumeSupportsVolumeSizes: Bool? { get { fatalError() } }
    public var volumeSupportsZeroRuns: Bool? { get { fatalError() } }
    public var volumeTotalCapacity: Int? { get { fatalError() } }
    public var volumeTypeName: String? { get { fatalError() } }
    public var volumeURLForRemounting: URL? { get { fatalError() } }
    public var volumeUUIDString: String? { get { fatalError() } }
}

public extension URLResponse {
    public var expectedContentLength: Int64 { get { fatalError() } }
    public convenience init(URL: URL, MIMEType: String?, expectedContentLength length: Int, textEncodingName name: String?) { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(url URL: URL, mimeType MIMEType: String?, expectedContentLength length: Int, textEncodingName name: String?) { fatalError() }
    public var mimeType: String? { get { fatalError() } }
    public var suggestedFilename: String? { get { fatalError() } }
    public var textEncodingName: String? { get { fatalError() } }
    public var url: URL? { get { fatalError() } }
}

public extension URLSession {
    public var allTasks: [URLSessionTask] { get { fatalError() } }
    public func bytes(for request: URLRequest, delegate: (any URLSessionTaskDelegate)?) async throws -> (URLSession.AsyncBytes, URLResponse) { fatalError() }
    public func bytes(from url: URL, delegate: (any URLSessionTaskDelegate)?) async throws -> (URLSession.AsyncBytes, URLResponse) { fatalError() }
    public var configuration: URLSessionConfiguration { get { fatalError() } }
    public func data(for request: URLRequest) async throws -> (Data, URLResponse) { fatalError() }
    public func data(for request: URLRequest, delegate: (any URLSessionTaskDelegate)?) async throws -> (Data, URLResponse) { fatalError() }
    public func data(from url: URL) async throws -> (Data, URLResponse) { fatalError() }
    public func data(from url: URL, delegate: (any URLSessionTaskDelegate)?) async throws -> (Data, URLResponse) { fatalError() }
    public func dataTask(with url: URL) -> URLSessionDataTask { fatalError() }
    public func dataTask(with url: URL, completionHandler: @escaping @Sendable (Data?, URLResponse?, (any Error)?) -> Void) -> URLSessionDataTask { fatalError() }
    public func dataTaskPublisher(for request: URLRequest) -> URLSession.DataTaskPublisher { fatalError() }
    public var delegate: (any URLSessionDelegate)? { get { fatalError() } }
    public var delegateQueue: OperationQueue { get { fatalError() } }
    public func download(for request: URLRequest, delegate: (any URLSessionTaskDelegate)?) async throws -> (URL, URLResponse) { fatalError() }
    public func download(from url: URL, delegate: (any URLSessionTaskDelegate)?) async throws -> (URL, URLResponse) { fatalError() }
    public func download(resumeFrom resumeData: Data, delegate: (any URLSessionTaskDelegate)?) async throws -> (URL, URLResponse) { fatalError() }
    public func downloadTask(with url: URL) -> URLSessionDownloadTask { fatalError() }
    public func downloadTask(with url: URL, completionHandler: @escaping @Sendable (URL?, URLResponse?, (any Error)?) -> Void) -> URLSessionDownloadTask { fatalError() }
    public func downloadTask(withResumeData resumeData: Data) -> URLSessionDownloadTask { fatalError() }
    public func downloadTask(withResumeData resumeData: Data, completionHandler: @escaping @Sendable (URL?, URLResponse?, (any Error)?) -> Void) -> URLSessionDownloadTask { fatalError() }
    public func finishTasksAndInvalidate() { fatalError() }
    public func flush() async { fatalError() }
    public func flush(completionHandler: @escaping @Sendable () -> Void) { fatalError() }
    public func getAllTasks(completionHandler: @escaping @Sendable ([URLSessionTask]) -> Void) { fatalError() }
    public func getTasksWithCompletionHandler(_ completionHandler: @escaping @Sendable ([URLSessionDataTask], [URLSessionUploadTask], [URLSessionDownloadTask]) -> Void) { fatalError() }
    public convenience init(configuration: URLSessionConfiguration) { fatalError() }
    public convenience init(configuration: URLSessionConfiguration, delegate: (any URLSessionDelegate)?, delegateQueue queue: OperationQueue?) { fatalError() }
    public func invalidateAndCancel() { fatalError() }
    public class func new() -> Self { fatalError() }
    public func reset() async { fatalError() }
    public func reset(completionHandler: @escaping @Sendable () -> Void) { fatalError() }
    public var sessionDescription: String? { get { fatalError() } set { fatalError() } }
    public class var shared: URLSession { fatalError() }
    public func streamTask(with service: NetService) -> URLSessionStreamTask { fatalError() }
    public func streamTask(withHostName hostname: String, port: Int) -> URLSessionStreamTask { fatalError() }
    public var tasks: ([URLSessionDataTask], [URLSessionUploadTask], [URLSessionDownloadTask]) { get { fatalError() } }
    public func upload(for request: URLRequest, from bodyData: Data) async throws -> (Data, URLResponse) { fatalError() }
    public func upload(for request: URLRequest, from bodyData: Data, delegate: (any URLSessionTaskDelegate)?) async throws -> (Data, URLResponse) { fatalError() }
    public func upload(for request: URLRequest, fromFile fileURL: URL) async throws -> (Data, URLResponse) { fatalError() }
    public func upload(for request: URLRequest, fromFile fileURL: URL, delegate: (any URLSessionTaskDelegate)?) async throws -> (Data, URLResponse) { fatalError() }
    public func uploadTask(with request: URLRequest, from bodyData: Data) -> URLSessionUploadTask { fatalError() }
    public func uploadTask(with request: URLRequest, from bodyData: Data?, completionHandler: @escaping @Sendable (Data?, URLResponse?, (any Error)?) -> Void) -> URLSessionUploadTask { fatalError() }
    public func uploadTask(with request: URLRequest, fromFile fileURL: URL) -> URLSessionUploadTask { fatalError() }
    public func uploadTask(with request: URLRequest, fromFile fileURL: URL, completionHandler: @escaping @Sendable (Data?, URLResponse?, (any Error)?) -> Void) -> URLSessionUploadTask { fatalError() }
    public func uploadTask(withResumeData resumeData: Data) -> URLSessionUploadTask { fatalError() }
    public func uploadTask(withResumeData resumeData: Data, completionHandler: @escaping @Sendable (Data?, URLResponse?, (any Error)?) -> Void) -> URLSessionUploadTask { fatalError() }
    public func uploadTask(withStreamedRequest request: URLRequest) -> URLSessionUploadTask { fatalError() }
    public func webSocketTask(with request: URLRequest) -> URLSessionWebSocketTask { fatalError() }
    public func webSocketTask(with url: URL, protocols: [String]) -> URLSessionWebSocketTask { fatalError() }
}

public extension URLSession.AsyncBytes {
    public var characters: AsyncCharacterSequence<Self> { get { fatalError() } }
    public var lines: AsyncLineSequence<Self> { get { fatalError() } }
    public func makeAsyncIterator() -> URLSession.AsyncBytes.Iterator { fatalError() }
    public var task: URLSessionDataTask { get { fatalError() } }
    public var unicodeScalars: AsyncUnicodeScalarSequence<Self> { get { fatalError() } }
}

public extension URLSession.AsyncBytes.Iterator {
    public mutating func next() async throws -> UInt8? { fatalError() }
}

public extension URLSession.DataTaskPublisher {
    public func allSatisfy(_ predicate: @escaping (URLSession.DataTaskPublisher.Output) -> Bool) -> Publishers.AllSatisfy<URLSession.DataTaskPublisher> { fatalError() }
    public func append(_ elements: URLSession.DataTaskPublisher.Output...) -> Publishers.Concatenate<URLSession.DataTaskPublisher, Publishers.Sequence<[URLSession.DataTaskPublisher.Output], URLSession.DataTaskPublisher.Failure>> { fatalError() }
    public func assertNoFailure(_ prefix: String, file: StaticString, line: UInt) -> Publishers.AssertNoFailure<URLSession.DataTaskPublisher> { fatalError() }
    public func breakpoint(receiveSubscription: ((any Subscription) -> Bool)?, receiveOutput: ((URLSession.DataTaskPublisher.Output) -> Bool)?, receiveCompletion: ((Subscribers.Completion<URLSession.DataTaskPublisher.Failure>) -> Bool)?) -> Publishers.Breakpoint<URLSession.DataTaskPublisher> { fatalError() }
    public func breakpointOnError() -> Publishers.Breakpoint<URLSession.DataTaskPublisher> { fatalError() }
    public func buffer(size: Int, prefetch: Publishers.PrefetchStrategy, whenFull: Publishers.BufferingStrategy<URLSession.DataTaskPublisher.Failure>) -> Publishers.Buffer<URLSession.DataTaskPublisher> { fatalError() }
    public func collect() -> Publishers.Collect<URLSession.DataTaskPublisher> { fatalError() }
    public func collect(_ count: Int) -> Publishers.CollectByCount<URLSession.DataTaskPublisher> { fatalError() }
    public func collect<S>(_ strategy: Publishers.TimeGroupingStrategy<S>, options: S.SchedulerOptions?) -> Publishers.CollectByTime<URLSession.DataTaskPublisher, S> where S : Scheduler { fatalError() }
    public func compactMap<T>(_ transform: @escaping (URLSession.DataTaskPublisher.Output) -> T?) -> Publishers.CompactMap<URLSession.DataTaskPublisher, T> { fatalError() }
    public func contains(where predicate: @escaping (URLSession.DataTaskPublisher.Output) -> Bool) -> Publishers.ContainsWhere<URLSession.DataTaskPublisher> { fatalError() }
    public func count() -> Publishers.Count<URLSession.DataTaskPublisher> { fatalError() }
    public func debounce<S>(for dueTime: S.SchedulerTimeType.Stride, scheduler: S, options: S.SchedulerOptions?) -> Publishers.Debounce<URLSession.DataTaskPublisher, S> where S : Scheduler { fatalError() }
    public func delay<S>(for interval: S.SchedulerTimeType.Stride, tolerance: S.SchedulerTimeType.Stride?, scheduler: S, options: S.SchedulerOptions?) -> Publishers.Delay<URLSession.DataTaskPublisher, S> where S : Scheduler { fatalError() }
    public func drop(while predicate: @escaping (URLSession.DataTaskPublisher.Output) -> Bool) -> Publishers.DropWhile<URLSession.DataTaskPublisher> { fatalError() }
    public func dropFirst(_ count: Int) -> Publishers.Drop<URLSession.DataTaskPublisher> { fatalError() }
    public func eraseToAnyPublisher() -> AnyPublisher<URLSession.DataTaskPublisher.Output, URLSession.DataTaskPublisher.Failure> { fatalError() }
    public func filter(_ isIncluded: @escaping (URLSession.DataTaskPublisher.Output) -> Bool) -> Publishers.Filter<URLSession.DataTaskPublisher> { fatalError() }
    public func first() -> Publishers.First<URLSession.DataTaskPublisher> { fatalError() }
    public func first(where predicate: @escaping (URLSession.DataTaskPublisher.Output) -> Bool) -> Publishers.FirstWhere<URLSession.DataTaskPublisher> { fatalError() }
    public func handleEvents(receiveSubscription: ((any Subscription) -> Void)?, receiveOutput: ((URLSession.DataTaskPublisher.Output) -> Void)?, receiveCompletion: ((Subscribers.Completion<URLSession.DataTaskPublisher.Failure>) -> Void)?, receiveCancel: (() -> Void)?, receiveRequest: ((Subscribers.Demand) -> Void)?) -> Publishers.HandleEvents<URLSession.DataTaskPublisher> { fatalError() }
    public func ignoreOutput() -> Publishers.IgnoreOutput<URLSession.DataTaskPublisher> { fatalError() }
    public init(request: URLRequest, session: URLSession) { fatalError() }
    public func last() -> Publishers.Last<URLSession.DataTaskPublisher> { fatalError() }
    public func last(where predicate: @escaping (URLSession.DataTaskPublisher.Output) -> Bool) -> Publishers.LastWhere<URLSession.DataTaskPublisher> { fatalError() }
    public func map<T>(_ keyPath: KeyPath<URLSession.DataTaskPublisher.Output, T>) -> Publishers.MapKeyPath<URLSession.DataTaskPublisher, T> { fatalError() }
    public func map<T0, T1>(_ keyPath0: KeyPath<URLSession.DataTaskPublisher.Output, T0>, _ keyPath1: KeyPath<URLSession.DataTaskPublisher.Output, T1>) -> Publishers.MapKeyPath2<URLSession.DataTaskPublisher, T0, T1> { fatalError() }
    public func map<T0, T1, T2>(_ keyPath0: KeyPath<URLSession.DataTaskPublisher.Output, T0>, _ keyPath1: KeyPath<URLSession.DataTaskPublisher.Output, T1>, _ keyPath2: KeyPath<URLSession.DataTaskPublisher.Output, T2>) -> Publishers.MapKeyPath3<URLSession.DataTaskPublisher, T0, T1, T2> { fatalError() }
    public func mapError<E>(_ transform: @escaping (URLSession.DataTaskPublisher.Failure) -> E) -> Publishers.MapError<URLSession.DataTaskPublisher, E> where E : Error { fatalError() }
    public func max(by areInIncreasingOrder: @escaping (URLSession.DataTaskPublisher.Output, URLSession.DataTaskPublisher.Output) -> Bool) -> Publishers.Comparison<URLSession.DataTaskPublisher> { fatalError() }
    public func measureInterval<S>(using scheduler: S, options: S.SchedulerOptions?) -> Publishers.MeasureInterval<URLSession.DataTaskPublisher, S> where S : Scheduler { fatalError() }
    public func merge(with other: URLSession.DataTaskPublisher) -> Publishers.MergeMany<URLSession.DataTaskPublisher> { fatalError() }
    public func min(by areInIncreasingOrder: @escaping (URLSession.DataTaskPublisher.Output, URLSession.DataTaskPublisher.Output) -> Bool) -> Publishers.Comparison<URLSession.DataTaskPublisher> { fatalError() }
    public func output(at index: Int) -> Publishers.Output<URLSession.DataTaskPublisher> { fatalError() }
    public func prefix(_ maxLength: Int) -> Publishers.Output<URLSession.DataTaskPublisher> { fatalError() }
    public func prefix<P>(untilOutputFrom publisher: P) -> Publishers.PrefixUntilOutput<URLSession.DataTaskPublisher, P> where P : Publisher { fatalError() }
    public func prefix(while predicate: @escaping (URLSession.DataTaskPublisher.Output) -> Bool) -> Publishers.PrefixWhile<URLSession.DataTaskPublisher> { fatalError() }
    public func prepend(_ elements: URLSession.DataTaskPublisher.Output...) -> Publishers.Concatenate<Publishers.Sequence<[URLSession.DataTaskPublisher.Output], URLSession.DataTaskPublisher.Failure>, URLSession.DataTaskPublisher> { fatalError() }
    public func print(_ prefix: String, to stream: (any TextOutputStream)?) -> Publishers.Print<URLSession.DataTaskPublisher> { fatalError() }
    public func receive<S>(on scheduler: S, options: S.SchedulerOptions?) -> Publishers.ReceiveOn<URLSession.DataTaskPublisher, S> where S : Scheduler { fatalError() }
    public func reduce<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, URLSession.DataTaskPublisher.Output) -> T) -> Publishers.Reduce<URLSession.DataTaskPublisher, T> { fatalError() }
    public func removeDuplicates(by predicate: @escaping (URLSession.DataTaskPublisher.Output, URLSession.DataTaskPublisher.Output) -> Bool) -> Publishers.RemoveDuplicates<URLSession.DataTaskPublisher> { fatalError() }
    public func replaceEmpty(with output: URLSession.DataTaskPublisher.Output) -> Publishers.ReplaceEmpty<URLSession.DataTaskPublisher> { fatalError() }
    public func replaceError(with output: URLSession.DataTaskPublisher.Output) -> Publishers.ReplaceError<URLSession.DataTaskPublisher> { fatalError() }
    public var request: URLRequest { fatalError() }
    public func retry(_ retries: Int) -> Publishers.Retry<URLSession.DataTaskPublisher> { fatalError() }
    public func scan<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, URLSession.DataTaskPublisher.Output) -> T) -> Publishers.Scan<URLSession.DataTaskPublisher, T> { fatalError() }
    public var session: URLSession { fatalError() }
    public func share() -> Publishers.Share<URLSession.DataTaskPublisher> { fatalError() }
    public func sink(receiveCompletion: @escaping (Subscribers.Completion<URLSession.DataTaskPublisher.Failure>) -> Void, receiveValue: @escaping (URLSession.DataTaskPublisher.Output) -> Void) -> AnyCancellable { fatalError() }
    public func subscribe<S>(on scheduler: S, options: S.SchedulerOptions?) -> Publishers.SubscribeOn<URLSession.DataTaskPublisher, S> where S : Scheduler { fatalError() }
    public func throttle<S>(for interval: S.SchedulerTimeType.Stride, scheduler: S, latest: Bool) -> Publishers.Throttle<URLSession.DataTaskPublisher, S> where S : Scheduler { fatalError() }
    public func timeout<S>(_ interval: S.SchedulerTimeType.Stride, scheduler: S, options: S.SchedulerOptions?, customError: (() -> URLSession.DataTaskPublisher.Failure)?) -> Publishers.Timeout<URLSession.DataTaskPublisher, S> where S : Scheduler { fatalError() }
    public func tryAllSatisfy(_ predicate: @escaping (URLSession.DataTaskPublisher.Output) throws -> Bool) -> Publishers.TryAllSatisfy<URLSession.DataTaskPublisher> { fatalError() }
    public func tryCompactMap<T>(_ transform: @escaping (URLSession.DataTaskPublisher.Output) throws -> T?) -> Publishers.TryCompactMap<URLSession.DataTaskPublisher, T> { fatalError() }
    public func tryContains(where predicate: @escaping (URLSession.DataTaskPublisher.Output) throws -> Bool) -> Publishers.TryContainsWhere<URLSession.DataTaskPublisher> { fatalError() }
    public func tryDrop(while predicate: @escaping (URLSession.DataTaskPublisher.Output) throws -> Bool) -> Publishers.TryDropWhile<URLSession.DataTaskPublisher> { fatalError() }
    public func tryFilter(_ isIncluded: @escaping (URLSession.DataTaskPublisher.Output) throws -> Bool) -> Publishers.TryFilter<URLSession.DataTaskPublisher> { fatalError() }
    public func tryFirst(where predicate: @escaping (URLSession.DataTaskPublisher.Output) throws -> Bool) -> Publishers.TryFirstWhere<URLSession.DataTaskPublisher> { fatalError() }
    public func tryLast(where predicate: @escaping (URLSession.DataTaskPublisher.Output) throws -> Bool) -> Publishers.TryLastWhere<URLSession.DataTaskPublisher> { fatalError() }
    public func tryMap<T>(_ transform: @escaping (URLSession.DataTaskPublisher.Output) throws -> T) -> Publishers.TryMap<URLSession.DataTaskPublisher, T> { fatalError() }
    public func tryMax(by areInIncreasingOrder: @escaping (URLSession.DataTaskPublisher.Output, URLSession.DataTaskPublisher.Output) throws -> Bool) -> Publishers.TryComparison<URLSession.DataTaskPublisher> { fatalError() }
    public func tryMin(by areInIncreasingOrder: @escaping (URLSession.DataTaskPublisher.Output, URLSession.DataTaskPublisher.Output) throws -> Bool) -> Publishers.TryComparison<URLSession.DataTaskPublisher> { fatalError() }
    public func tryPrefix(while predicate: @escaping (URLSession.DataTaskPublisher.Output) throws -> Bool) -> Publishers.TryPrefixWhile<URLSession.DataTaskPublisher> { fatalError() }
    public func tryReduce<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, URLSession.DataTaskPublisher.Output) throws -> T) -> Publishers.TryReduce<URLSession.DataTaskPublisher, T> { fatalError() }
    public func tryRemoveDuplicates(by predicate: @escaping (URLSession.DataTaskPublisher.Output, URLSession.DataTaskPublisher.Output) throws -> Bool) -> Publishers.TryRemoveDuplicates<URLSession.DataTaskPublisher> { fatalError() }
    public func tryScan<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, URLSession.DataTaskPublisher.Output) throws -> T) -> Publishers.TryScan<URLSession.DataTaskPublisher, T> { fatalError() }
    public var values: AsyncThrowingPublisher<URLSession.DataTaskPublisher> { get { fatalError() } }
}

public extension URLSessionConfiguration {
    public var allowsCellularAccess: Bool { get { fatalError() } set { fatalError() } }
    public var allowsConstrainedNetworkAccess: Bool { get { fatalError() } set { fatalError() } }
    public var allowsExpensiveNetworkAccess: Bool { get { fatalError() } set { fatalError() } }
    public class func background(withIdentifier identifier: String) -> URLSessionConfiguration { fatalError() }
    public class func backgroundSessionConfiguration(_ identifier: String) -> URLSessionConfiguration { fatalError() }
    public var connectionProxyDictionary: [AnyHashable : Any]? { get { fatalError() } set { fatalError() } }
    public class var `default`: URLSessionConfiguration { fatalError() }
    public class var ephemeral: URLSessionConfiguration { fatalError() }
    public var httpAdditionalHeaders: [AnyHashable : Any]? { get { fatalError() } set { fatalError() } }
    public var httpCookieAcceptPolicy: HTTPCookie.AcceptPolicy { get { fatalError() } set { fatalError() } }
    public var httpCookieStorage: HTTPCookieStorage? { get { fatalError() } set { fatalError() } }
    public var httpMaximumConnectionsPerHost: Int { get { fatalError() } set { fatalError() } }
    public var httpShouldSetCookies: Bool { get { fatalError() } set { fatalError() } }
    public var httpShouldUsePipelining: Bool { get { fatalError() } set { fatalError() } }
    public var identifier: String? { get { fatalError() } }
    public var isDiscretionary: Bool { get { fatalError() } set { fatalError() } }
    public var networkServiceType: NSURLRequest.NetworkServiceType { get { fatalError() } set { fatalError() } }
    public class func new() -> Self { fatalError() }
    public var protocolClasses: [AnyClass]? { get { fatalError() } set { fatalError() } }
    public var requestCachePolicy: NSURLRequest.CachePolicy { get { fatalError() } set { fatalError() } }
    public var requiresDNSSECValidation: Bool { get { fatalError() } set { fatalError() } }
    public var sessionSendsLaunchEvents: Bool { get { fatalError() } set { fatalError() } }
    public var sharedContainerIdentifier: String? { get { fatalError() } set { fatalError() } }
    public var shouldUseExtendedBackgroundIdleMode: Bool { get { fatalError() } set { fatalError() } }
    public var timeoutIntervalForRequest: TimeInterval { get { fatalError() } set { fatalError() } }
    public var timeoutIntervalForResource: TimeInterval { get { fatalError() } set { fatalError() } }
    public var urlCache: URLCache? { get { fatalError() } set { fatalError() } }
    public var urlCredentialStorage: URLCredentialStorage? { get { fatalError() } set { fatalError() } }
    public var waitsForConnectivity: Bool { get { fatalError() } set { fatalError() } }
}

public extension URLSessionDataTask {
    public class func new() -> Self { fatalError() }
}

public extension URLSessionDownloadTask {
    public func cancel(byProducingResumeData completionHandler: @escaping @Sendable (Data?) -> Void) { fatalError() }
    public func cancelByProducingResumeData() async -> Data? { fatalError() }
    public class func new() -> Self { fatalError() }
}

public extension URLSessionStreamTask {
    public func captureStreams() { fatalError() }
    public func closeRead() { fatalError() }
    public func closeWrite() { fatalError() }
    public class func new() -> Self { fatalError() }
    public func readData(ofMinLength minBytes: Int, maxLength maxBytes: Int, timeout: TimeInterval) async throws -> (Data?, Bool) { fatalError() }
    public func readData(ofMinLength minBytes: Int, maxLength maxBytes: Int, timeout: TimeInterval, completionHandler: @escaping @Sendable (Data?, Bool, (any Error)?) -> Void) { fatalError() }
    public func startSecureConnection() { fatalError() }
    public func stopSecureConnection() { fatalError() }
    public func write(_ data: Data, timeout: TimeInterval) async throws { fatalError() }
    public func write(_ data: Data, timeout: TimeInterval, completionHandler: @escaping @Sendable ((any Error)?) -> Void) { fatalError() }
}

public extension URLSessionTask {
    public func cancel() { fatalError() }
    public var countOfBytesClientExpectsToReceive: Int64 { get { fatalError() } set { fatalError() } }
    public var countOfBytesClientExpectsToSend: Int64 { get { fatalError() } set { fatalError() } }
    public var countOfBytesExpectedToReceive: Int64 { get { fatalError() } }
    public var countOfBytesExpectedToSend: Int64 { get { fatalError() } }
    public var countOfBytesReceived: Int64 { get { fatalError() } }
    public var countOfBytesSent: Int64 { get { fatalError() } }
    public var currentRequest: URLRequest? { get { fatalError() } }
    public class var defaultPriority: Float { fatalError() }
    public var delegate: (any URLSessionTaskDelegate)? { get { fatalError() } set { fatalError() } }
    public var earliestBeginDate: Date? { get { fatalError() } set { fatalError() } }
    public var error: (any Error)? { get { fatalError() } }
    public class var highPriority: Float { fatalError() }
    public class var lowPriority: Float { fatalError() }
    public class func new() -> Self { fatalError() }
    public var originalRequest: URLRequest? { get { fatalError() } }
    public var prefersIncrementalDelivery: Bool { get { fatalError() } set { fatalError() } }
    public var priority: Float { get { fatalError() } set { fatalError() } }
    public var progress: Progress { get { fatalError() } }
    public var response: URLResponse? { get { fatalError() } }
    public func resume() { fatalError() }
    public var state: URLSessionTask.State { get { fatalError() } }
    public func suspend() { fatalError() }
    public var taskDescription: String? { get { fatalError() } set { fatalError() } }
    public var taskIdentifier: Int { get { fatalError() } }
}

public extension URLSessionTaskMetrics {
    public class func new() -> Self { fatalError() }
    public var redirectCount: Int { get { fatalError() } }
    public var taskInterval: DateInterval { get { fatalError() } }
    public var transactionMetrics: [URLSessionTaskTransactionMetrics] { get { fatalError() } }
}

public extension URLSessionTaskTransactionMetrics {
    public var connectEndDate: Date? { get { fatalError() } }
    public var connectStartDate: Date? { get { fatalError() } }
    public var countOfRequestBodyBytesBeforeEncoding: Int64 { get { fatalError() } }
    public var countOfRequestBodyBytesSent: Int64 { get { fatalError() } }
    public var countOfRequestHeaderBytesSent: Int64 { get { fatalError() } }
    public var countOfResponseBodyBytesAfterDecoding: Int64 { get { fatalError() } }
    public var countOfResponseBodyBytesReceived: Int64 { get { fatalError() } }
    public var countOfResponseHeaderBytesReceived: Int64 { get { fatalError() } }
    public var domainLookupEndDate: Date? { get { fatalError() } }
    public var domainLookupStartDate: Date? { get { fatalError() } }
    public var domainResolutionProtocol: URLSessionTaskMetrics.DomainResolutionProtocol { get { fatalError() } }
    public var fetchStartDate: Date? { get { fatalError() } }
    public var isCellular: Bool { get { fatalError() } }
    public var isConstrained: Bool { get { fatalError() } }
    public var isExpensive: Bool { get { fatalError() } }
    public var isMultipath: Bool { get { fatalError() } }
    public var isProxyConnection: Bool { get { fatalError() } }
    public var isReusedConnection: Bool { get { fatalError() } }
    public var localAddress: String? { get { fatalError() } }
    public var localPort: Int? { get { fatalError() } }
    public var networkProtocolName: String? { get { fatalError() } }
    public class func new() -> Self { fatalError() }
    public var remoteAddress: String? { get { fatalError() } }
    public var remotePort: Int? { get { fatalError() } }
    public var request: URLRequest { get { fatalError() } }
    public var requestEndDate: Date? { get { fatalError() } }
    public var requestStartDate: Date? { get { fatalError() } }
    public var resourceFetchType: URLSessionTaskMetrics.ResourceFetchType { get { fatalError() } }
    public var response: URLResponse? { get { fatalError() } }
    public var responseEndDate: Date? { get { fatalError() } }
    public var responseStartDate: Date? { get { fatalError() } }
    public var secureConnectionEndDate: Date? { get { fatalError() } }
    public var secureConnectionStartDate: Date? { get { fatalError() } }
}

public extension URLSessionUploadTask {
    public func cancel(byProducingResumeData completionHandler: @escaping @Sendable (Data?) -> Void) { fatalError() }
    public func cancelByProducingResumeData() async -> Data? { fatalError() }
    public class func new() -> Self { fatalError() }
}

public extension URLSessionWebSocketTask {
    public func cancel(with closeCode: URLSessionWebSocketTask.CloseCode, reason: Data?) { fatalError() }
    public var closeCode: URLSessionWebSocketTask.CloseCode { get { fatalError() } }
    public var closeReason: Data? { get { fatalError() } }
    public var maximumMessageSize: Int { get { fatalError() } set { fatalError() } }
    public func receive() async throws -> URLSessionWebSocketTask.Message { fatalError() }
    public func receive(completionHandler: @escaping @Sendable (Result<URLSessionWebSocketTask.Message, any Error>) -> Void) { fatalError() }
    public func send(_ message: URLSessionWebSocketTask.Message) async throws { fatalError() }
    public func send(_ message: URLSessionWebSocketTask.Message, completionHandler: @escaping @Sendable ((any Error)?) -> Void) { fatalError() }
    public func sendPing(pongReceiveHandler: @escaping @Sendable ((any Error)?) -> Void) { fatalError() }
}

public extension URLThumbnailDictionaryItem {
    public static var NSThumbnail1024x1024SizeKey: URLThumbnailDictionaryItem { fatalError() }
}

public extension URLUbiquitousItemDownloadingStatus {
    public static var current: URLUbiquitousItemDownloadingStatus { fatalError() }
    public static var downloaded: URLUbiquitousItemDownloadingStatus { fatalError() }
    public static var notDownloaded: URLUbiquitousItemDownloadingStatus { fatalError() }
}

public extension URLUbiquitousSharedItemPermissions {
    public static var readOnly: URLUbiquitousSharedItemPermissions { fatalError() }
    public static var readWrite: URLUbiquitousSharedItemPermissions { fatalError() }
}

public extension URLUbiquitousSharedItemRole {
    public static var owner: URLUbiquitousSharedItemRole { fatalError() }
    public static var participant: URLUbiquitousSharedItemRole { fatalError() }
}

public extension UndoManager {
    public func beginUndoGrouping() { fatalError() }
    public var canRedo: Bool { get { fatalError() } }
    public var canUndo: Bool { get { fatalError() } }
    public func disableUndoRegistration() { fatalError() }
    public func enableUndoRegistration() { fatalError() }
    public func endUndoGrouping() { fatalError() }
    public var groupingLevel: Int { get { fatalError() } }
    public var groupsByEvent: Bool { get { fatalError() } set { fatalError() } }
    public var isRedoing: Bool { get { fatalError() } }
    public var isUndoRegistrationEnabled: Bool { get { fatalError() } }
    public var isUndoing: Bool { get { fatalError() } }
    public var levelsOfUndo: Int { get { fatalError() } set { fatalError() } }
    public func prepare(withInvocationTarget target: Any) -> Any { fatalError() }
    public func redo() { fatalError() }
    public var redoActionIsDiscardable: Bool { get { fatalError() } }
    public var redoActionName: String { get { fatalError() } }
    public func redoActionUserInfoValue(forKey key: UndoManager.UserInfoKey) -> Any? { fatalError() }
    public var redoCount: Int { get { fatalError() } }
    public var redoMenuItemTitle: String { get { fatalError() } }
    public func redoMenuTitle(forUndoActionName actionName: String) -> String { fatalError() }
    public func registerUndo<TargetType>(withTarget target: TargetType, handler: @escaping @Sendable (TargetType) -> Void) where TargetType : AnyObject { fatalError() }
    public func removeAllActions() { fatalError() }
    public func removeAllActions(withTarget target: Any) { fatalError() }
    public var runLoopModes: [RunLoop.Mode] { get { fatalError() } set { fatalError() } }
    public func setActionIsDiscardable(_ discardable: Bool) { fatalError() }
    public func setActionName(_ actionName: String) { fatalError() }
    public func setActionUserInfoValue(_ info: Any?, forKey key: UndoManager.UserInfoKey) { fatalError() }
    public func undo() { fatalError() }
    public var undoActionIsDiscardable: Bool { get { fatalError() } }
    public var undoActionName: String { get { fatalError() } }
    public func undoActionUserInfoValue(forKey key: UndoManager.UserInfoKey) -> Any? { fatalError() }
    public var undoCount: Int { get { fatalError() } }
    public var undoMenuItemTitle: String { get { fatalError() } }
    public func undoMenuTitle(forUndoActionName actionName: String) -> String { fatalError() }
    public func undoNestedGroup() { fatalError() }
}

public extension UnitAcceleration {
    public class var gravity: UnitAcceleration { fatalError() }
    public class var metersPerSecondSquared: UnitAcceleration { fatalError() }
}

public extension UnitAngle {
    public class var arcMinutes: UnitAngle { fatalError() }
    public class var arcSeconds: UnitAngle { fatalError() }
    public class var degrees: UnitAngle { fatalError() }
    public class var gradians: UnitAngle { fatalError() }
    public class var radians: UnitAngle { fatalError() }
    public class var revolutions: UnitAngle { fatalError() }
}

public extension UnitArea {
    public class var ares: UnitArea { fatalError() }
    public class var squareCentimeters: UnitArea { fatalError() }
    public class var squareFeet: UnitArea { fatalError() }
    public class var squareInches: UnitArea { fatalError() }
    public class var squareMegameters: UnitArea { fatalError() }
    public class var squareMicrometers: UnitArea { fatalError() }
    public class var squareMiles: UnitArea { fatalError() }
    public class var squareMillimeters: UnitArea { fatalError() }
    public class var squareNanometers: UnitArea { fatalError() }
    public class var squareYards: UnitArea { fatalError() }
}

public extension UnitConcentrationMass {
    public class var gramsPerLiter: UnitConcentrationMass { fatalError() }
    public class var milligramsPerDeciliter: UnitConcentrationMass { fatalError() }
    public class func millimolesPerLiter(withGramsPerMole gramsPerMole: Double) -> UnitConcentrationMass { fatalError() }
}

public extension UnitConverter {
    public func baseUnitValue(fromValue value: Double) -> Double { fatalError() }
    public func value(fromBaseUnitValue baseUnitValue: Double) -> Double { fatalError() }
}

public extension UnitConverterLinear {
    public var coefficient: Double { get { fatalError() } }
    public var constant: Double { get { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(coefficient: Double) { fatalError() }
    public convenience init(coefficient: Double, constant: Double) { fatalError() }
}

public extension UnitDispersion {
    public class var partsPerMillion: UnitDispersion { fatalError() }
}

public extension UnitDuration {
    public class var hours: UnitDuration { fatalError() }
    public class var microseconds: UnitDuration { fatalError() }
    public class var milliseconds: UnitDuration { fatalError() }
    public class var minutes: UnitDuration { fatalError() }
    public class var nanoseconds: UnitDuration { fatalError() }
    public class var picoseconds: UnitDuration { fatalError() }
    public class var seconds: UnitDuration { fatalError() }
}

public extension UnitElectricCharge {
    public class var ampereHours: UnitElectricCharge { fatalError() }
    public class var coulombs: UnitElectricCharge { fatalError() }
    public class var kiloampereHours: UnitElectricCharge { fatalError() }
    public class var megaampereHours: UnitElectricCharge { fatalError() }
    public class var microampereHours: UnitElectricCharge { fatalError() }
    public class var milliampereHours: UnitElectricCharge { fatalError() }
}

public extension UnitElectricCurrent {
    public class var amperes: UnitElectricCurrent { fatalError() }
    public class var kiloamperes: UnitElectricCurrent { fatalError() }
    public class var megaamperes: UnitElectricCurrent { fatalError() }
    public class var microamperes: UnitElectricCurrent { fatalError() }
    public class var milliamperes: UnitElectricCurrent { fatalError() }
}

public extension UnitElectricPotentialDifference {
    public class var kilovolts: UnitElectricPotentialDifference { fatalError() }
    public class var megavolts: UnitElectricPotentialDifference { fatalError() }
    public class var microvolts: UnitElectricPotentialDifference { fatalError() }
    public class var millivolts: UnitElectricPotentialDifference { fatalError() }
    public class var volts: UnitElectricPotentialDifference { fatalError() }
}

public extension UnitElectricResistance {
    public class var kiloohms: UnitElectricResistance { fatalError() }
    public class var megaohms: UnitElectricResistance { fatalError() }
    public class var microohms: UnitElectricResistance { fatalError() }
    public class var milliohms: UnitElectricResistance { fatalError() }
    public class var ohms: UnitElectricResistance { fatalError() }
}

public extension UnitEnergy {
    public class var calories: UnitEnergy { fatalError() }
    public convenience init(forLocale: Locale, usage: MeasurementFormatUnitUsage<UnitEnergy>) { fatalError() }
    public class var joules: UnitEnergy { fatalError() }
    public class var kilocalories: UnitEnergy { fatalError() }
    public class var kilojoules: UnitEnergy { fatalError() }
    public class var kilowattHours: UnitEnergy { fatalError() }
}

public extension UnitFrequency {
    public class var framesPerSecond: UnitFrequency { fatalError() }
    public class var gigahertz: UnitFrequency { fatalError() }
    public class var hertz: UnitFrequency { fatalError() }
    public class var kilohertz: UnitFrequency { fatalError() }
    public class var megahertz: UnitFrequency { fatalError() }
    public class var microhertz: UnitFrequency { fatalError() }
    public class var millihertz: UnitFrequency { fatalError() }
    public class var nanohertz: UnitFrequency { fatalError() }
    public class var terahertz: UnitFrequency { fatalError() }
}

public extension UnitFuelEfficiency {
    public class var litersPer100Kilometers: UnitFuelEfficiency { fatalError() }
    public class var milesPerGallon: UnitFuelEfficiency { fatalError() }
    public class var milesPerImperialGallon: UnitFuelEfficiency { fatalError() }
}

public extension UnitIlluminance {
    public class var lux: UnitIlluminance { fatalError() }
}

public extension UnitInformationStorage {
    public class var bits: UnitInformationStorage { fatalError() }
    public class var bytes: UnitInformationStorage { fatalError() }
    public class var exabits: UnitInformationStorage { fatalError() }
    public class var exabytes: UnitInformationStorage { fatalError() }
    public class var exbibits: UnitInformationStorage { fatalError() }
    public class var exbibytes: UnitInformationStorage { fatalError() }
    public class var gibibits: UnitInformationStorage { fatalError() }
    public class var gibibytes: UnitInformationStorage { fatalError() }
    public class var gigabits: UnitInformationStorage { fatalError() }
    public class var gigabytes: UnitInformationStorage { fatalError() }
    public class var kibibits: UnitInformationStorage { fatalError() }
    public class var kibibytes: UnitInformationStorage { fatalError() }
    public class var kilobits: UnitInformationStorage { fatalError() }
    public class var kilobytes: UnitInformationStorage { fatalError() }
    public class var mebibits: UnitInformationStorage { fatalError() }
    public class var mebibytes: UnitInformationStorage { fatalError() }
    public class var megabits: UnitInformationStorage { fatalError() }
    public class var megabytes: UnitInformationStorage { fatalError() }
    public class var nibbles: UnitInformationStorage { fatalError() }
    public class var pebibits: UnitInformationStorage { fatalError() }
    public class var pebibytes: UnitInformationStorage { fatalError() }
    public class var petabits: UnitInformationStorage { fatalError() }
    public class var petabytes: UnitInformationStorage { fatalError() }
    public class var tebibits: UnitInformationStorage { fatalError() }
    public class var tebibytes: UnitInformationStorage { fatalError() }
    public class var terabits: UnitInformationStorage { fatalError() }
    public class var terabytes: UnitInformationStorage { fatalError() }
    public class var yobibits: UnitInformationStorage { fatalError() }
    public class var yobibytes: UnitInformationStorage { fatalError() }
    public class var yottabits: UnitInformationStorage { fatalError() }
    public class var yottabytes: UnitInformationStorage { fatalError() }
    public class var zebibits: UnitInformationStorage { fatalError() }
    public class var zebibytes: UnitInformationStorage { fatalError() }
    public class var zettabits: UnitInformationStorage { fatalError() }
    public class var zettabytes: UnitInformationStorage { fatalError() }
}

public extension UnitLength {
    public convenience init(forLocale: Locale, usage: MeasurementFormatUnitUsage<UnitLength>) { fatalError() }
    public class var scandinavianMiles: UnitLength { fatalError() }
}

public extension UnitMass {
    public class var centigrams: UnitMass { fatalError() }
    public class var decigrams: UnitMass { fatalError() }
    public convenience init(forLocale: Locale, usage: MeasurementFormatUnitUsage<UnitMass>) { fatalError() }
    public class var picograms: UnitMass { fatalError() }
}

public extension UnitPower {
    public class var femtowatts: UnitPower { fatalError() }
    public class var gigawatts: UnitPower { fatalError() }
    public class var horsepower: UnitPower { fatalError() }
    public class var kilowatts: UnitPower { fatalError() }
    public class var megawatts: UnitPower { fatalError() }
    public class var microwatts: UnitPower { fatalError() }
    public class var milliwatts: UnitPower { fatalError() }
    public class var nanowatts: UnitPower { fatalError() }
    public class var picowatts: UnitPower { fatalError() }
    public class var terawatts: UnitPower { fatalError() }
    public class var watts: UnitPower { fatalError() }
}

public extension UnitPressure {
    public class var bars: UnitPressure { fatalError() }
    public class var gigapascals: UnitPressure { fatalError() }
    public class var hectopascals: UnitPressure { fatalError() }
    public class var inchesOfMercury: UnitPressure { fatalError() }
    public convenience init(forLocale: Locale, usage: MeasurementFormatUnitUsage<UnitPressure>) { fatalError() }
    public class var kilopascals: UnitPressure { fatalError() }
    public class var megapascals: UnitPressure { fatalError() }
    public class var millibars: UnitPressure { fatalError() }
    public class var millimetersOfMercury: UnitPressure { fatalError() }
    public class var newtonsPerMetersSquared: UnitPressure { fatalError() }
    public class var poundsForcePerSquareInch: UnitPressure { fatalError() }
}

public extension UnitSpeed {
    public convenience init(forLocale: Locale, usage: MeasurementFormatUnitUsage<UnitSpeed>) { fatalError() }
    public class var kilometersPerHour: UnitSpeed { fatalError() }
    public class var knots: UnitSpeed { fatalError() }
    public class var metersPerSecond: UnitSpeed { fatalError() }
    public class var milesPerHour: UnitSpeed { fatalError() }
}

public extension UnitTemperature {
    public convenience init(forLocale: Locale, usage: MeasurementFormatUnitUsage<UnitTemperature>) { fatalError() }
}

public extension UnitVolume {
    public class var acreFeet: UnitVolume { fatalError() }
    public class var bushels: UnitVolume { fatalError() }
    public class var centiliters: UnitVolume { fatalError() }
    public class var cubicCentimeters: UnitVolume { fatalError() }
    public class var cubicDecimeters: UnitVolume { fatalError() }
    public class var cubicFeet: UnitVolume { fatalError() }
    public class var cubicInches: UnitVolume { fatalError() }
    public class var cubicKilometers: UnitVolume { fatalError() }
    public class var cubicMeters: UnitVolume { fatalError() }
    public class var cubicMiles: UnitVolume { fatalError() }
    public class var cubicMillimeters: UnitVolume { fatalError() }
    public class var cubicYards: UnitVolume { fatalError() }
    public class var cups: UnitVolume { fatalError() }
    public class var deciliters: UnitVolume { fatalError() }
    public class var fluidOunces: UnitVolume { fatalError() }
    public class var imperialFluidOunces: UnitVolume { fatalError() }
    public class var imperialGallons: UnitVolume { fatalError() }
    public class var imperialPints: UnitVolume { fatalError() }
    public class var imperialQuarts: UnitVolume { fatalError() }
    public class var imperialTablespoons: UnitVolume { fatalError() }
    public class var imperialTeaspoons: UnitVolume { fatalError() }
    public convenience init(forLocale: Locale, usage: MeasurementFormatUnitUsage<UnitVolume>) { fatalError() }
    public class var kiloliters: UnitVolume { fatalError() }
    public class var megaliters: UnitVolume { fatalError() }
    public class var metricCups: UnitVolume { fatalError() }
    public class var pints: UnitVolume { fatalError() }
    public class var quarts: UnitVolume { fatalError() }
    public class var tablespoons: UnitVolume { fatalError() }
    public class var teaspoons: UnitVolume { fatalError() }
}

public extension UserDefaults {
    public func addSuite(named suiteName: String) { fatalError() }
    public class var argumentDomain: String { fatalError() }
    public func array(forKey defaultName: String) -> [Any]? { fatalError() }
    public func bool(forKey defaultName: String) -> Bool { fatalError() }
    public func data(forKey defaultName: String) -> Data? { fatalError() }
    public func dictionary(forKey defaultName: String) -> [String : Any]? { fatalError() }
    public func dictionaryRepresentation() -> [String : Any] { fatalError() }
    public class var didChangeNotification: NSNotification.Name { fatalError() }
    public func double(forKey defaultName: String) -> Double { fatalError() }
    public func float(forKey defaultName: String) -> Float { fatalError() }
    public class var globalDomain: String { fatalError() }
    public convenience init?(suiteName suitename: String?) { fatalError() }
    public func integer(forKey defaultName: String) -> Int { fatalError() }
    public func object(forKey defaultName: String) -> Any? { fatalError() }
    public func objectIsForced(forKey key: String) -> Bool { fatalError() }
    public func objectIsForced(forKey key: String, inDomain domain: String) -> Bool { fatalError() }
    public func persistentDomain(forName domainName: String) -> [String : Any]? { fatalError() }
    public func register(defaults registrationDictionary: [String : Any]) { fatalError() }
    public class var registrationDomain: String { fatalError() }
    public func removeObject(forKey defaultName: String) { fatalError() }
    public func removePersistentDomain(forName domainName: String) { fatalError() }
    public func removeSuite(named suiteName: String) { fatalError() }
    public func removeVolatileDomain(forName domainName: String) { fatalError() }
    public class func resetStandardUserDefaults() { fatalError() }
    public func set(_ url: URL?, forKey defaultName: String) { fatalError() }
    public func setPersistentDomain(_ domain: [String : Any], forName domainName: String) { fatalError() }
    public func setVolatileDomain(_ domain: [String : Any], forName domainName: String) { fatalError() }
    public class var standard: UserDefaults { fatalError() }
    public func string(forKey defaultName: String) -> String? { fatalError() }
    public func stringArray(forKey defaultName: String) -> [String]? { fatalError() }
    public func synchronize() -> Bool { fatalError() }
    public func url(forKey defaultName: String) -> URL? { fatalError() }
    public func volatileDomain(forName domainName: String) -> [String : Any] { fatalError() }
    public var volatileDomainNames: [String] { get { fatalError() } }
}

public extension ValueTransformer {
    public class func allowsReverseTransformation() -> Bool { fatalError() }
    public convenience init?(forName name: NSValueTransformerName) { fatalError() }
    public func reverseTransformedValue(_ value: Any?) -> Any? { fatalError() }
    public class func setValueTransformer(_ transformer: ValueTransformer?, forName name: NSValueTransformerName) { fatalError() }
    public func transformedValue(_ value: Any?) -> Any? { fatalError() }
    public class func transformedValueClass() -> AnyClass { fatalError() }
    public class func valueTransformerNames() -> [NSValueTransformerName] { fatalError() }
}

public extension XMLDTD {
    public func addChild(_ child: XMLNode) { fatalError() }
    public func attributeDeclaration(forName name: String, elementName: String) -> XMLDTDNode? { fatalError() }
    public func elementDeclaration(forName name: String) -> XMLDTDNode? { fatalError() }
    public func entityDeclaration(forName name: String) -> XMLDTDNode? { fatalError() }
    public convenience init(contentsOf url: URL, options mask: XMLNode.Options) throws { fatalError() }
    public convenience init(contentsOfURL url: URL, options mask: XMLNode.Options) throws { fatalError() }
    public convenience init(data: Data, options mask: XMLNode.Options) throws { fatalError() }
    public func insertChild(_ child: XMLNode, at index: Int) { fatalError() }
    public func insertChildren(_ children: [XMLNode], at index: Int) { fatalError() }
    public func notationDeclaration(forName name: String) -> XMLDTDNode? { fatalError() }
    public class func predefinedEntityDeclaration(forName name: String) -> XMLDTDNode? { fatalError() }
    public var publicID: String? { get { fatalError() } set { fatalError() } }
    public func removeChild(at index: Int) { fatalError() }
    public func replaceChild(at index: Int, with node: XMLNode) { fatalError() }
    public func setChildren(_ children: [XMLNode]?) { fatalError() }
    public var systemID: String? { get { fatalError() } set { fatalError() } }
}

public extension XMLDTDNode {
    public var dtdKind: XMLDTDNode.DTDKind { get { fatalError() } set { fatalError() } }
    public convenience init?(XMLString string: String) { fatalError() }
    public convenience init(kind: XMLNode.Kind, options: XMLNode.Options) { fatalError() }
    public convenience init?(xmlString string: String) { fatalError() }
    public var isExternal: Bool { get { fatalError() } }
    public var notationName: String? { get { fatalError() } set { fatalError() } }
    public var publicID: String? { get { fatalError() } set { fatalError() } }
    public var systemID: String? { get { fatalError() } set { fatalError() } }
}

public extension XMLDocument {
    public func addChild(_ child: XMLNode) { fatalError() }
    public var characterEncoding: String? { get { fatalError() } set { fatalError() } }
    public var documentContentKind: XMLDocument.ContentKind { get { fatalError() } set { fatalError() } }
    public var dtd: XMLDTD? { get { fatalError() } set { fatalError() } }
    public convenience init(XMLString string: String, options mask: XMLNode.Options) throws { fatalError() }
    public convenience init(contentsOf url: URL, options mask: XMLNode.Options) throws { fatalError() }
    public convenience init(contentsOfURL url: URL, options mask: XMLNode.Options) throws { fatalError() }
    public convenience init(data: Data, options mask: XMLNode.Options) throws { fatalError() }
    public convenience init(rootElement element: XMLElement?) { fatalError() }
    public convenience init(xmlString string: String, options mask: XMLNode.Options) throws { fatalError() }
    public func insertChild(_ child: XMLNode, at index: Int) { fatalError() }
    public func insertChildren(_ children: [XMLNode], at index: Int) { fatalError() }
    public var isStandalone: Bool { get { fatalError() } set { fatalError() } }
    public var mimeType: String? { get { fatalError() } set { fatalError() } }
    public func object(byApplyingXSLT xslt: Data, arguments: [String : String]?) throws -> Any { fatalError() }
    public func object(byApplyingXSLTString xslt: String, arguments: [String : String]?) throws -> Any { fatalError() }
    public func objectByApplyingXSLT(at xsltURL: URL, arguments argument: [String : String]?) throws -> Any { fatalError() }
    public func removeChild(at index: Int) { fatalError() }
    public func replaceChild(at index: Int, with node: XMLNode) { fatalError() }
    public class func replacementClass(for cls: AnyClass) -> AnyClass { fatalError() }
    public func rootElement() -> XMLElement? { fatalError() }
    public func setChildren(_ children: [XMLNode]?) { fatalError() }
    public func setRootElement(_ root: XMLElement) { fatalError() }
    public func validate() throws { fatalError() }
    public var version: String? { get { fatalError() } set { fatalError() } }
    public var xmlData: Data { get { fatalError() } }
    public func xmlData(options: XMLNode.Options) -> Data { fatalError() }
}

public extension XMLElement {
    public func addAttribute(_ attribute: XMLNode) { fatalError() }
    public func addChild(_ child: XMLNode) { fatalError() }
    public func addNamespace(_ aNamespace: XMLNode) { fatalError() }
    public func attribute(forLocalName localName: String, uri URI: String?) -> XMLNode? { fatalError() }
    public func attribute(forName name: String) -> XMLNode? { fatalError() }
    public var attributes: [XMLNode]? { get { fatalError() } set { fatalError() } }
    public func elements(forLocalName localName: String, uri URI: String?) -> [XMLElement] { fatalError() }
    public func elements(forName name: String) -> [XMLElement] { fatalError() }
    public convenience init(XMLString string: String) throws { fatalError() }
    public convenience init(kind: XMLNode.Kind, options: XMLNode.Options) { fatalError() }
    public convenience init(name: String) { fatalError() }
    public convenience init(name: String, URI: String?) { fatalError() }
    public convenience init(name: String, stringValue string: String?) { fatalError() }
    public convenience init(name: String, uri URI: String?) { fatalError() }
    public convenience init(xmlString string: String) throws { fatalError() }
    public func insertChild(_ child: XMLNode, at index: Int) { fatalError() }
    public func insertChildren(_ children: [XMLNode], at index: Int) { fatalError() }
    public func namespace(forPrefix name: String) -> XMLNode? { fatalError() }
    public var namespaces: [XMLNode]? { get { fatalError() } set { fatalError() } }
    public func normalizeAdjacentTextNodesPreservingCDATA(_ preserve: Bool) { fatalError() }
    public func removeAttribute(forName name: String) { fatalError() }
    public func removeChild(at index: Int) { fatalError() }
    public func removeNamespace(forPrefix name: String) { fatalError() }
    public func replaceChild(at index: Int, with node: XMLNode) { fatalError() }
    public func resolveNamespace(forName name: String) -> XMLNode? { fatalError() }
    public func resolvePrefix(forNamespaceURI namespaceURI: String) -> String? { fatalError() }
    public func setAttributesAs(_ attributes: [AnyHashable : Any]) { fatalError() }
    public func setAttributesWith(_ attributes: [String : String]) { fatalError() }
    public func setChildren(_ children: [XMLNode]?) { fatalError() }
}

public extension XMLNode {
    public class func attribute(withName name: String, stringValue: String) -> Any { fatalError() }
    public class func attribute(withName name: String, uri URI: String, stringValue: String) -> Any { fatalError() }
    public func canonicalXMLStringPreservingComments(_ comments: Bool) -> String { fatalError() }
    public func child(at index: Int) -> XMLNode? { fatalError() }
    public var childCount: Int { get { fatalError() } }
    public var children: [XMLNode]? { get { fatalError() } }
    public class func comment(withStringValue stringValue: String) -> Any { fatalError() }
    public var description: String { get { fatalError() } }
    public func detach() { fatalError() }
    public class func document() -> Any { fatalError() }
    public class func document(withRootElement element: XMLElement) -> Any { fatalError() }
    public class func dtdNode(withXMLString string: String) -> Any? { fatalError() }
    public class func element(withName name: String) -> Any { fatalError() }
    public class func element(withName name: String, children: [XMLNode]?, attributes: [XMLNode]?) -> Any { fatalError() }
    public class func element(withName name: String, stringValue string: String) -> Any { fatalError() }
    public class func element(withName name: String, uri URI: String) -> Any { fatalError() }
    public var index: Int { get { fatalError() } }
    public convenience init(kind: XMLNode.Kind) { fatalError() }
    public convenience init(kind: XMLNode.Kind, options: XMLNode.Options) { fatalError() }
    public var kind: XMLNode.Kind { get { fatalError() } }
    public var level: Int { get { fatalError() } }
    public var localName: String? { get { fatalError() } }
    public class func localName(forName name: String) -> String { fatalError() }
    public var name: String? { get { fatalError() } set { fatalError() } }
    public class func namespace(withName name: String, stringValue: String) -> Any { fatalError() }
    public var next: XMLNode? { get { fatalError() } }
    public var nextSibling: XMLNode? { get { fatalError() } }
    public func nodes(forXPath xpath: String) throws -> [XMLNode] { fatalError() }
    public var objectValue: Any? { get { fatalError() } set { fatalError() } }
    public func objects(forXQuery xquery: String) throws -> [Any] { fatalError() }
    public func objects(forXQuery xquery: String, constants: [String : Any]?) throws -> [Any] { fatalError() }
    public var parent: XMLNode? { get { fatalError() } }
    public class func predefinedNamespace(forPrefix name: String) -> XMLNode? { fatalError() }
    public var prefix: String? { get { fatalError() } }
    public class func prefix(forName name: String) -> String? { fatalError() }
    public var previous: XMLNode? { get { fatalError() } }
    public var previousSibling: XMLNode? { get { fatalError() } }
    public class func processingInstruction(withName name: String, stringValue: String) -> Any { fatalError() }
    public var rootDocument: XMLDocument? { get { fatalError() } }
    public func setStringValue(_ string: String, resolvingEntities resolve: Bool) { fatalError() }
    public var stringValue: String? { get { fatalError() } set { fatalError() } }
    public class func text(withStringValue stringValue: String) -> Any { fatalError() }
    public var uri: String? { get { fatalError() } set { fatalError() } }
    public var xPath: String? { get { fatalError() } }
    public var xmlString: String { get { fatalError() } }
    public func xmlString(options: XMLNode.Options) -> String { fatalError() }
}

public extension XMLNode.Options {
    public static var documentIncludeContentTypeDeclaration: XMLNode.Options { fatalError() }
    public static var documentTidyHTML: XMLNode.Options { fatalError() }
    public static var documentTidyXML: XMLNode.Options { fatalError() }
    public static var documentValidate: XMLNode.Options { fatalError() }
    public static var documentXInclude: XMLNode.Options { fatalError() }
    public static var nodeCompactEmptyElement: XMLNode.Options { fatalError() }
    public static var nodeExpandEmptyElement: XMLNode.Options { fatalError() }
    public static var nodeIsCDATA: XMLNode.Options { fatalError() }
    public static var nodeLoadExternalEntitiesAlways: XMLNode.Options { fatalError() }
    public static var nodeLoadExternalEntitiesNever: XMLNode.Options { fatalError() }
    public static var nodeLoadExternalEntitiesSameOriginOnly: XMLNode.Options { fatalError() }
    public static var nodeNeverEscapeContents: XMLNode.Options { fatalError() }
    public static var nodePreserveAll: XMLNode.Options { fatalError() }
    public static var nodePreserveAttributeOrder: XMLNode.Options { fatalError() }
    public static var nodePreserveCDATA: XMLNode.Options { fatalError() }
    public static var nodePreserveCharacterReferences: XMLNode.Options { fatalError() }
    public static var nodePreserveDTD: XMLNode.Options { fatalError() }
    public static var nodePreserveEmptyElements: XMLNode.Options { fatalError() }
    public static var nodePreserveEntities: XMLNode.Options { fatalError() }
    public static var nodePreserveNamespaceOrder: XMLNode.Options { fatalError() }
    public static var nodePreservePrefixes: XMLNode.Options { fatalError() }
    public static var nodePreserveQuotes: XMLNode.Options { fatalError() }
    public static var nodePreserveWhitespace: XMLNode.Options { fatalError() }
    public static var nodePrettyPrint: XMLNode.Options { fatalError() }
    public static var nodePromoteSignificantWhitespace: XMLNode.Options { fatalError() }
    public static var nodeUseDoubleQuotes: XMLNode.Options { fatalError() }
    public static var nodeUseSingleQuotes: XMLNode.Options { fatalError() }
}

public extension XMLParser {
    public func abortParsing() { fatalError() }
    public var allowedExternalEntityURLs: Set<URL>? { get { fatalError() } set { fatalError() } }
    public var columnNumber: Int { get { fatalError() } }
    // UNPARSED var: unowned(unsafe) var delegate: (any XMLParserDelegate)? { get set }
    public class var errorDomain: String { fatalError() }
    public var externalEntityResolvingPolicy: XMLParser.ExternalEntityResolvingPolicy { get { fatalError() } set { fatalError() } }
    public convenience init?(contentsOf url: URL) { fatalError() }
    public convenience init?(contentsOfURL url: URL) { fatalError() }
    public convenience init(data: Data) { fatalError() }
    public convenience init(stream: InputStream) { fatalError() }
    public var lineNumber: Int { get { fatalError() } }
    public func parse() -> Bool { fatalError() }
    public var parserError: (any Error)? { get { fatalError() } }
    public var publicID: String? { get { fatalError() } }
    public var shouldProcessNamespaces: Bool { get { fatalError() } set { fatalError() } }
    public var shouldReportNamespacePrefixes: Bool { get { fatalError() } set { fatalError() } }
    public var shouldResolveExternalEntities: Bool { get { fatalError() } set { fatalError() } }
    public var systemID: String? { get { fatalError() } }
}

public func CFBridgingRetain(_ X: Any?) -> CFTypeRef? { fatalError() }
// UNPARSED top: @freestanding(expression) macro Expression<each Input, Output>(_ body: (repeat each Input) -> Output) -> Expression<repeat each Input, Output>
public var NSASCIIStringEncoding: UInt { fatalError() }
public func NSAllHashTableObjects(_ table: NSHashTable<AnyObject>) -> [Any] { fatalError() }
public func NSAllMapTableKeys(_ table: NSMapTable<AnyObject, AnyObject>) -> [Any] { fatalError() }
public func NSAllMapTableValues(_ table: NSMapTable<AnyObject, AnyObject>) -> [Any] { fatalError() }
public func NSAllocateMemoryPages(_ bytes: Int) -> UnsafeMutableRawPointer { fatalError() }
public let NSAppleEventTimeOutDefault: Double = { fatalError() }()
public let NSAppleEventTimeOutNone: Double = { fatalError() }()
public var NSArgumentEvaluationScriptError: Int { fatalError() }
public var NSArgumentsWrongScriptError: Int { fatalError() }
public let NSAssertionHandlerKey: String = { fatalError() }()
public let NSBuddhistCalendar: String = { fatalError() }()
public var NSBundleErrorMaximum: Int { fatalError() }
public var NSBundleErrorMinimum: Int { fatalError() }
public var NSBundleExecutableArchitectureARM64: Int { fatalError() }
public var NSBundleExecutableArchitectureI386: Int { fatalError() }
public var NSBundleExecutableArchitecturePPC: Int { fatalError() }
public var NSBundleExecutableArchitecturePPC64: Int { fatalError() }
public var NSBundleExecutableArchitectureX86_64: Int { fatalError() }
public var NSBundleOnDemandResourceExceededMaximumSizeError: Int { fatalError() }
public var NSBundleOnDemandResourceInvalidTagError: Int { fatalError() }
public var NSBundleOnDemandResourceOutOfSpaceError: Int { fatalError() }
public var NSCannotCreateScriptCommandError: Int { fatalError() }
public let NSChineseCalendar: String = { fatalError() }()
public func NSClassFromString(_ aClassName: String) -> AnyClass? { fatalError() }
public var NSCloudSharingConflictError: Int { fatalError() }
public var NSCloudSharingErrorMaximum: Int { fatalError() }
public var NSCloudSharingErrorMinimum: Int { fatalError() }
public var NSCloudSharingNetworkFailureError: Int { fatalError() }
public var NSCloudSharingNoPermissionError: Int { fatalError() }
public var NSCloudSharingOtherError: Int { fatalError() }
public var NSCloudSharingQuotaExceededError: Int { fatalError() }
public var NSCloudSharingTooManyParticipantsError: Int { fatalError() }
public let NSCocoaErrorDomain: String = { fatalError() }()
public var NSCoderErrorMaximum: Int { fatalError() }
public var NSCoderErrorMinimum: Int { fatalError() }
public var NSCoderInvalidValueError: Int { fatalError() }
public var NSCoderReadCorruptError: Int { fatalError() }
public var NSCoderValueNotFoundError: Int { fatalError() }
public var NSCollectorDisabledOption: Int { fatalError() }
public func NSCompareHashTables(_ table1: NSHashTable<AnyObject>, _ table2: NSHashTable<AnyObject>) -> Bool { fatalError() }
public func NSCompareMapTables(_ table1: NSMapTable<AnyObject, AnyObject>, _ table2: NSMapTable<AnyObject, AnyObject>) -> Bool { fatalError() }
public var NSCompressionErrorMaximum: Int { fatalError() }
public var NSCompressionErrorMinimum: Int { fatalError() }
public var NSCompressionFailedError: Int { fatalError() }
public var NSContainerSpecifierError: Int { fatalError() }
public func NSConvertHostDoubleToSwapped(_ x: Double) -> NSSwappedDouble { fatalError() }
public func NSConvertHostFloatToSwapped(_ x: Float) -> NSSwappedFloat { fatalError() }
public func NSConvertSwappedDoubleToHost(_ x: NSSwappedDouble) -> Double { fatalError() }
public func NSConvertSwappedFloatToHost(_ x: NSSwappedFloat) -> Float { fatalError() }
public func NSCopyHashTableWithZone(_ table: NSHashTable<AnyObject>, _ zone: NSZone?) -> NSHashTable<AnyObject> { fatalError() }
public func NSCopyMapTableWithZone(_ table: NSMapTable<AnyObject, AnyObject>, _ zone: NSZone?) -> NSMapTable<AnyObject, AnyObject> { fatalError() }
public func NSCopyMemoryPages(_ source: UnsafeRawPointer, _ dest: UnsafeMutableRawPointer, _ bytes: Int) { fatalError() }
public func NSCountHashTable(_ table: NSHashTable<AnyObject>) -> Int { fatalError() }
public func NSCountMapTable(_ table: NSMapTable<AnyObject, AnyObject>) -> Int { fatalError() }
public func NSCreateHashTable(_ callBacks: NSHashTableCallBacks, _ capacity: Int) -> NSHashTable<AnyObject> { fatalError() }
public func NSCreateHashTableWithZone(_ callBacks: NSHashTableCallBacks, _ capacity: Int, _ zone: NSZone?) -> NSHashTable<AnyObject> { fatalError() }
public func NSCreateMapTable(_ keyCallBacks: NSMapTableKeyCallBacks, _ valueCallBacks: NSMapTableValueCallBacks, _ capacity: Int) -> NSMapTable<AnyObject, AnyObject> { fatalError() }
public func NSCreateMapTableWithZone(_ keyCallBacks: NSMapTableKeyCallBacks, _ valueCallBacks: NSMapTableValueCallBacks, _ capacity: Int, _ zone: NSZone?) -> NSMapTable<AnyObject, AnyObject> { fatalError() }
public var NSDateComponentUndefined: Int { fatalError() }
public func NSDeallocateMemoryPages(_ ptr: UnsafeMutableRawPointer, _ bytes: Int) { fatalError() }
public let NSDebugDescriptionErrorKey: String = { fatalError() }()
public func NSDecimalAdd(_ result: UnsafeMutablePointer<Decimal>, _ leftOperand: UnsafePointer<Decimal>, _ rightOperand: UnsafePointer<Decimal>, _ roundingMode: NSDecimalNumber.RoundingMode) -> NSDecimalNumber.CalculationError { fatalError() }
public func NSDecimalCompact(_ number: UnsafeMutablePointer<Decimal>) { fatalError() }
public func NSDecimalCompare(_ leftOperand: UnsafePointer<Decimal>, _ rightOperand: UnsafePointer<Decimal>) -> ComparisonResult { fatalError() }
public func NSDecimalCopy(_ destination: UnsafeMutablePointer<Decimal>, _ source: UnsafePointer<Decimal>) { fatalError() }
public func NSDecimalDivide(_ result: UnsafeMutablePointer<Decimal>, _ leftOperand: UnsafePointer<Decimal>, _ rightOperand: UnsafePointer<Decimal>, _ roundingMode: NSDecimalNumber.RoundingMode) -> NSDecimalNumber.CalculationError { fatalError() }
public func NSDecimalIsNotANumber(_ dcm: UnsafePointer<Decimal>) -> Bool { fatalError() }
public var NSDecimalMaxSize: Int32 { fatalError() }
public func NSDecimalMultiply(_ result: UnsafeMutablePointer<Decimal>, _ leftOperand: UnsafePointer<Decimal>, _ rightOperand: UnsafePointer<Decimal>, _ roundingMode: NSDecimalNumber.RoundingMode) -> NSDecimalNumber.CalculationError { fatalError() }
public func NSDecimalMultiplyByPowerOf10(_ result: UnsafeMutablePointer<Decimal>, _ number: UnsafePointer<Decimal>, _ power: Int16, _ roundingMode: NSDecimalNumber.RoundingMode) -> NSDecimalNumber.CalculationError { fatalError() }
public var NSDecimalNoScale: Int32 { fatalError() }
public func NSDecimalNormalize(_ number1: UnsafeMutablePointer<Decimal>, _ number2: UnsafeMutablePointer<Decimal>, _ roundingMode: NSDecimalNumber.RoundingMode) -> NSDecimalNumber.CalculationError { fatalError() }
public func NSDecimalPower(_ result: UnsafeMutablePointer<Decimal>, _ number: UnsafePointer<Decimal>, _ power: Int, _ roundingMode: NSDecimalNumber.RoundingMode) -> NSDecimalNumber.CalculationError { fatalError() }
public func NSDecimalRound(_ result: UnsafeMutablePointer<Decimal>, _ number: UnsafePointer<Decimal>, _ scale: Int, _ roundingMode: NSDecimalNumber.RoundingMode) { fatalError() }
public func NSDecimalString(_ dcm: UnsafePointer<Decimal>, _ locale: Any?) -> String { fatalError() }
public func NSDecimalSubtract(_ result: UnsafeMutablePointer<Decimal>, _ leftOperand: UnsafePointer<Decimal>, _ rightOperand: UnsafePointer<Decimal>, _ roundingMode: NSDecimalNumber.RoundingMode) -> NSDecimalNumber.CalculationError { fatalError() }
public var NSDecompressionFailedError: Int { fatalError() }
public func NSEdgeInsetsEqual(_ aInsets: NSEdgeInsets, _ bInsets: NSEdgeInsets) -> Bool { fatalError() }
public func NSEdgeInsetsMake(_ top: Double, _ left: Double, _ bottom: Double, _ right: Double) -> NSEdgeInsets { fatalError() }
public let NSEdgeInsetsZero: NSEdgeInsets = { fatalError() }()
public func NSEndHashTableEnumeration(_ enumerator: UnsafeMutablePointer<NSHashEnumerator>) { fatalError() }
public func NSEndMapTableEnumeration(_ enumerator: UnsafeMutablePointer<NSMapEnumerator>) { fatalError() }
public func NSEnumerateHashTable(_ table: NSHashTable<AnyObject>) -> NSHashEnumerator { fatalError() }
public func NSEnumerateMapTable(_ table: NSMapTable<AnyObject, AnyObject>) -> NSMapEnumerator { fatalError() }
public var NSExecutableArchitectureMismatchError: Int { fatalError() }
public var NSExecutableErrorMaximum: Int { fatalError() }
public var NSExecutableErrorMinimum: Int { fatalError() }
public var NSExecutableLinkError: Int { fatalError() }
public var NSExecutableLoadError: Int { fatalError() }
public var NSExecutableNotLoadableError: Int { fatalError() }
public var NSExecutableRuntimeMismatchError: Int { fatalError() }
public let NSExtensionItemAttachmentsKey: String = { fatalError() }()
public let NSExtensionItemAttributedContentTextKey: String = { fatalError() }()
public let NSExtensionItemAttributedTitleKey: String = { fatalError() }()
public let NSExtensionItemsAndErrorsKey: String = { fatalError() }()
public let NSExtensionJavaScriptPreprocessingResultsKey: String = { fatalError() }()
public var NSFeatureUnsupportedError: Int { fatalError() }
public var NSFileErrorMaximum: Int { fatalError() }
public var NSFileErrorMinimum: Int { fatalError() }
public let NSFileHandleNotificationDataItem: String = { fatalError() }()
public let NSFileHandleNotificationFileHandleItem: String = { fatalError() }()
public var NSFileLockingError: Int { fatalError() }
public var NSFileManagerUnmountBusyError: Int { fatalError() }
public let NSFileManagerUnmountDissentingProcessIdentifierErrorKey: String = { fatalError() }()
public var NSFileManagerUnmountUnknownError: Int { fatalError() }
public var NSFileNoSuchFileError: Int { fatalError() }
public let NSFilePathErrorKey: String = { fatalError() }()
public var NSFileReadCorruptFileError: Int { fatalError() }
public var NSFileReadInapplicableStringEncodingError: Int { fatalError() }
public var NSFileReadInvalidFileNameError: Int { fatalError() }
public var NSFileReadNoPermissionError: Int { fatalError() }
public var NSFileReadNoSuchFileError: Int { fatalError() }
public var NSFileReadTooLargeError: Int { fatalError() }
public var NSFileReadUnknownError: Int { fatalError() }
public var NSFileReadUnknownStringEncodingError: Int { fatalError() }
public var NSFileReadUnsupportedSchemeError: Int { fatalError() }
public func NSFileTypeForHFSTypeCode(_ hfsFileTypeCode: OSType) -> String! { fatalError() }
public var NSFileWriteFileExistsError: Int { fatalError() }
public var NSFileWriteInapplicableStringEncodingError: Int { fatalError() }
public var NSFileWriteInvalidFileNameError: Int { fatalError() }
public var NSFileWriteNoPermissionError: Int { fatalError() }
public var NSFileWriteOutOfSpaceError: Int { fatalError() }
public var NSFileWriteUnknownError: Int { fatalError() }
public var NSFileWriteUnsupportedSchemeError: Int { fatalError() }
public var NSFileWriteVolumeReadOnlyError: Int { fatalError() }
public var NSFormattingError: Int { fatalError() }
public var NSFormattingErrorMaximum: Int { fatalError() }
public var NSFormattingErrorMinimum: Int { fatalError() }
public var NSFoundationVersionNumber: Double { fatalError() }
public var NSFoundationVersionNumber10_0: Double { fatalError() }
public var NSFoundationVersionNumber10_1: Double { fatalError() }
public var NSFoundationVersionNumber10_10: Double { fatalError() }
public var NSFoundationVersionNumber10_10_1: Double { fatalError() }
public var NSFoundationVersionNumber10_10_2: Double { fatalError() }
public var NSFoundationVersionNumber10_10_3: Double { fatalError() }
public var NSFoundationVersionNumber10_10_4: Double { fatalError() }
public var NSFoundationVersionNumber10_10_5: Int32 { fatalError() }
public var NSFoundationVersionNumber10_10_Max: Int32 { fatalError() }
public var NSFoundationVersionNumber10_11: Int32 { fatalError() }
public var NSFoundationVersionNumber10_11_1: Double { fatalError() }
public var NSFoundationVersionNumber10_11_2: Double { fatalError() }
public var NSFoundationVersionNumber10_11_3: Double { fatalError() }
public var NSFoundationVersionNumber10_11_4: Int32 { fatalError() }
public var NSFoundationVersionNumber10_11_Max: Int32 { fatalError() }
public var NSFoundationVersionNumber10_1_1: Double { fatalError() }
public var NSFoundationVersionNumber10_1_2: Double { fatalError() }
public var NSFoundationVersionNumber10_1_3: Double { fatalError() }
public var NSFoundationVersionNumber10_1_4: Double { fatalError() }
public var NSFoundationVersionNumber10_2: Double { fatalError() }
public var NSFoundationVersionNumber10_2_1: Double { fatalError() }
public var NSFoundationVersionNumber10_2_2: Double { fatalError() }
public var NSFoundationVersionNumber10_2_3: Double { fatalError() }
public var NSFoundationVersionNumber10_2_4: Double { fatalError() }
public var NSFoundationVersionNumber10_2_5: Double { fatalError() }
public var NSFoundationVersionNumber10_2_6: Double { fatalError() }
public var NSFoundationVersionNumber10_2_7: Double { fatalError() }
public var NSFoundationVersionNumber10_2_8: Double { fatalError() }
public var NSFoundationVersionNumber10_3: Double { fatalError() }
public var NSFoundationVersionNumber10_3_1: Double { fatalError() }
public var NSFoundationVersionNumber10_3_2: Double { fatalError() }
public var NSFoundationVersionNumber10_3_3: Double { fatalError() }
public var NSFoundationVersionNumber10_3_4: Double { fatalError() }
public var NSFoundationVersionNumber10_3_5: Double { fatalError() }
public var NSFoundationVersionNumber10_3_6: Double { fatalError() }
public var NSFoundationVersionNumber10_3_7: Double { fatalError() }
public var NSFoundationVersionNumber10_3_8: Double { fatalError() }
public var NSFoundationVersionNumber10_3_9: Double { fatalError() }
public var NSFoundationVersionNumber10_4: Double { fatalError() }
public var NSFoundationVersionNumber10_4_1: Double { fatalError() }
public var NSFoundationVersionNumber10_4_10: Double { fatalError() }
public var NSFoundationVersionNumber10_4_11: Double { fatalError() }
public var NSFoundationVersionNumber10_4_2: Double { fatalError() }
public var NSFoundationVersionNumber10_4_3: Double { fatalError() }
public var NSFoundationVersionNumber10_4_4_Intel: Double { fatalError() }
public var NSFoundationVersionNumber10_4_4_PowerPC: Double { fatalError() }
public var NSFoundationVersionNumber10_4_5: Double { fatalError() }
public var NSFoundationVersionNumber10_4_6: Double { fatalError() }
public var NSFoundationVersionNumber10_4_7: Double { fatalError() }
public var NSFoundationVersionNumber10_4_8: Double { fatalError() }
public var NSFoundationVersionNumber10_4_9: Double { fatalError() }
public var NSFoundationVersionNumber10_5: Double { fatalError() }
public var NSFoundationVersionNumber10_5_1: Double { fatalError() }
public var NSFoundationVersionNumber10_5_2: Double { fatalError() }
public var NSFoundationVersionNumber10_5_3: Double { fatalError() }
public var NSFoundationVersionNumber10_5_4: Double { fatalError() }
public var NSFoundationVersionNumber10_5_5: Double { fatalError() }
public var NSFoundationVersionNumber10_5_6: Double { fatalError() }
public var NSFoundationVersionNumber10_5_7: Double { fatalError() }
public var NSFoundationVersionNumber10_5_8: Double { fatalError() }
public var NSFoundationVersionNumber10_6: Double { fatalError() }
public var NSFoundationVersionNumber10_6_1: Double { fatalError() }
public var NSFoundationVersionNumber10_6_2: Double { fatalError() }
public var NSFoundationVersionNumber10_6_3: Double { fatalError() }
public var NSFoundationVersionNumber10_6_4: Double { fatalError() }
public var NSFoundationVersionNumber10_6_5: Double { fatalError() }
public var NSFoundationVersionNumber10_6_6: Double { fatalError() }
public var NSFoundationVersionNumber10_6_7: Double { fatalError() }
public var NSFoundationVersionNumber10_6_8: Double { fatalError() }
public var NSFoundationVersionNumber10_7: Double { fatalError() }
public var NSFoundationVersionNumber10_7_1: Double { fatalError() }
public var NSFoundationVersionNumber10_7_2: Double { fatalError() }
public var NSFoundationVersionNumber10_7_3: Double { fatalError() }
public var NSFoundationVersionNumber10_7_4: Double { fatalError() }
public var NSFoundationVersionNumber10_8: Double { fatalError() }
public var NSFoundationVersionNumber10_8_1: Double { fatalError() }
public var NSFoundationVersionNumber10_8_2: Double { fatalError() }
public var NSFoundationVersionNumber10_8_3: Double { fatalError() }
public var NSFoundationVersionNumber10_8_4: Double { fatalError() }
public var NSFoundationVersionNumber10_9: Int32 { fatalError() }
public var NSFoundationVersionNumber10_9_1: Int32 { fatalError() }
public var NSFoundationVersionNumber10_9_2: Double { fatalError() }
public var NSFoundationVersionWithFileManagerResourceForkSupport: Int32 { fatalError() }
public func NSFreeHashTable(_ table: NSHashTable<AnyObject>) { fatalError() }
public func NSFreeMapTable(_ table: NSMapTable<AnyObject, AnyObject>) { fatalError() }
public func NSGetSizeAndAlignment(_ typePtr: UnsafePointer<CChar>, _ sizep: UnsafeMutablePointer<Int>?, _ alignp: UnsafeMutablePointer<Int>?) -> UnsafePointer<CChar> { fatalError() }
public func NSGetUncaughtExceptionHandler() -> ((NSException) -> Void)? { fatalError() }
public let NSGrammarCorrections: String = { fatalError() }()
public let NSGrammarRange: String = { fatalError() }()
public let NSGrammarUserDescription: String = { fatalError() }()
public let NSGregorianCalendar: String = { fatalError() }()
public func NSHFSTypeCodeFromFileType(_ fileTypeString: String!) -> OSType { fatalError() }
public func NSHFSTypeOfFile(_ fullFilePath: String!) -> String! { fatalError() }
public var NSHPUXOperatingSystem: Int { fatalError() }
public func NSHashGet(_ table: NSHashTable<AnyObject>, _ pointer: UnsafeRawPointer?) -> UnsafeMutableRawPointer { fatalError() }
public func NSHashInsert(_ table: NSHashTable<AnyObject>, _ pointer: UnsafeRawPointer?) { fatalError() }
public func NSHashInsertIfAbsent(_ table: NSHashTable<AnyObject>, _ pointer: UnsafeRawPointer?) -> UnsafeMutableRawPointer? { fatalError() }
public func NSHashInsertKnownAbsent(_ table: NSHashTable<AnyObject>, _ pointer: UnsafeRawPointer?) { fatalError() }
public func NSHashRemove(_ table: NSHashTable<AnyObject>, _ pointer: UnsafeRawPointer?) { fatalError() }
public var NSHashTableCopyIn: NSPointerFunctions.Options { fatalError() }
public var NSHashTableObjectPointerPersonality: NSPointerFunctions.Options { fatalError() }
public var NSHashTableStrongMemory: NSPointerFunctions.Options { fatalError() }
public var NSHashTableWeakMemory: NSPointerFunctions.Options { fatalError() }
public let NSHebrewCalendar: String = { fatalError() }()
public let NSHelpAnchorErrorKey: String = { fatalError() }()
public func NSHomeDirectoryForUser(_ userName: String?) -> String? { fatalError() }
public func NSHostByteOrder() -> Int { fatalError() }
public var NSISO2022JPStringEncoding: UInt { fatalError() }
public let NSISO8601Calendar: String = { fatalError() }()
public var NSISOLatin1StringEncoding: UInt { fatalError() }
public var NSISOLatin2StringEncoding: UInt { fatalError() }
public let NSIndianCalendar: String = { fatalError() }()
public let NSIntegerHashCallBacks: NSHashTableCallBacks = { fatalError() }()
public let NSIntegerMapKeyCallBacks: NSMapTableKeyCallBacks = { fatalError() }()
public let NSIntegerMapValueCallBacks: NSMapTableValueCallBacks = { fatalError() }()
public var NSInternalScriptError: Int { fatalError() }
public var NSInternalSpecifierError: Int { fatalError() }
public var NSInvalidIndexSpecifierError: Int { fatalError() }
public let NSIslamicCalendar: String = { fatalError() }()
public let NSIslamicCivilCalendar: String = { fatalError() }()
public let NSItemProviderPreferredImageSizeKey: String = { fatalError() }()
public let NSJapaneseCalendar: String = { fatalError() }()
public var NSJapaneseEUCStringEncoding: UInt { fatalError() }
public var NSKeySpecifierEvaluationScriptError: Int { fatalError() }
public var NSKeyValueValidationError: Int { fatalError() }
public let NSKeyedArchiveRootObjectKey: String = { fatalError() }()
public let NSLoadedClasses: String = { fatalError() }()
public let NSLocalizedDescriptionKey: String = { fatalError() }()
public let NSLocalizedFailureErrorKey: String = { fatalError() }()
public let NSLocalizedFailureReasonErrorKey: String = { fatalError() }()
public let NSLocalizedRecoveryOptionsErrorKey: String = { fatalError() }()
public let NSLocalizedRecoverySuggestionErrorKey: String = { fatalError() }()
public func NSLocalizedString(_ key: String, tableName: String?, bundle: Bundle, value: String, comment: String) -> String { fatalError() }
public func NSLocationInRange(_ loc: Int, _ range: NSRange) -> Bool { fatalError() }
public func NSLogPageSize() -> Int { fatalError() }
public func NSLogv(_ format: String, _ args: CVaListPointer) { fatalError() }
public var NSMACHOperatingSystem: Int { fatalError() }
public var NSMacOSRomanStringEncoding: UInt { fatalError() }
public let NSMachErrorDomain: String = { fatalError() }()
public func NSMapGet(_ table: NSMapTable<AnyObject, AnyObject>, _ key: UnsafeRawPointer?) -> UnsafeMutableRawPointer? { fatalError() }
public func NSMapInsert(_ table: NSMapTable<AnyObject, AnyObject>, _ key: UnsafeRawPointer?, _ value: UnsafeRawPointer?) { fatalError() }
public func NSMapInsertIfAbsent(_ table: NSMapTable<AnyObject, AnyObject>, _ key: UnsafeRawPointer?, _ value: UnsafeRawPointer?) -> UnsafeMutableRawPointer? { fatalError() }
public func NSMapInsertKnownAbsent(_ table: NSMapTable<AnyObject, AnyObject>, _ key: UnsafeRawPointer?, _ value: UnsafeRawPointer?) { fatalError() }
public func NSMapMember(_ table: NSMapTable<AnyObject, AnyObject>, _ key: UnsafeRawPointer, _ originalKey: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ value: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Bool { fatalError() }
public func NSMapRemove(_ table: NSMapTable<AnyObject, AnyObject>, _ key: UnsafeRawPointer?) { fatalError() }
public var NSMapTableCopyIn: NSPointerFunctions.Options { fatalError() }
public var NSMapTableObjectPointerPersonality: NSPointerFunctions.Options { fatalError() }
public var NSMapTableStrongMemory: NSPointerFunctions.Options { fatalError() }
public var NSMapTableWeakMemory: NSPointerFunctions.Options { fatalError() }
public let NSMetadataItemAcquisitionMakeKey: String = { fatalError() }()
public let NSMetadataItemAcquisitionModelKey: String = { fatalError() }()
public let NSMetadataItemAlbumKey: String = { fatalError() }()
public let NSMetadataItemAltitudeKey: String = { fatalError() }()
public let NSMetadataItemApertureKey: String = { fatalError() }()
public let NSMetadataItemAppleLoopDescriptorsKey: String = { fatalError() }()
public let NSMetadataItemAppleLoopsKeyFilterTypeKey: String = { fatalError() }()
public let NSMetadataItemAppleLoopsLoopModeKey: String = { fatalError() }()
public let NSMetadataItemAppleLoopsRootKeyKey: String = { fatalError() }()
public let NSMetadataItemApplicationCategoriesKey: String = { fatalError() }()
public let NSMetadataItemAttributeChangeDateKey: String = { fatalError() }()
public let NSMetadataItemAudiencesKey: String = { fatalError() }()
public let NSMetadataItemAudioBitRateKey: String = { fatalError() }()
public let NSMetadataItemAudioChannelCountKey: String = { fatalError() }()
public let NSMetadataItemAudioEncodingApplicationKey: String = { fatalError() }()
public let NSMetadataItemAudioSampleRateKey: String = { fatalError() }()
public let NSMetadataItemAudioTrackNumberKey: String = { fatalError() }()
public let NSMetadataItemAuthorAddressesKey: String = { fatalError() }()
public let NSMetadataItemAuthorEmailAddressesKey: String = { fatalError() }()
public let NSMetadataItemAuthorsKey: String = { fatalError() }()
public let NSMetadataItemBitsPerSampleKey: String = { fatalError() }()
public let NSMetadataItemCFBundleIdentifierKey: String = { fatalError() }()
public let NSMetadataItemCameraOwnerKey: String = { fatalError() }()
public let NSMetadataItemCityKey: String = { fatalError() }()
public let NSMetadataItemCodecsKey: String = { fatalError() }()
public let NSMetadataItemColorSpaceKey: String = { fatalError() }()
public let NSMetadataItemCommentKey: String = { fatalError() }()
public let NSMetadataItemComposerKey: String = { fatalError() }()
public let NSMetadataItemContactKeywordsKey: String = { fatalError() }()
public let NSMetadataItemContentCreationDateKey: String = { fatalError() }()
public let NSMetadataItemContentModificationDateKey: String = { fatalError() }()
public let NSMetadataItemContentTypeKey: String = { fatalError() }()
public let NSMetadataItemContentTypeTreeKey: String = { fatalError() }()
public let NSMetadataItemContributorsKey: String = { fatalError() }()
public let NSMetadataItemCopyrightKey: String = { fatalError() }()
public let NSMetadataItemCountryKey: String = { fatalError() }()
public let NSMetadataItemCoverageKey: String = { fatalError() }()
public let NSMetadataItemCreatorKey: String = { fatalError() }()
public let NSMetadataItemDateAddedKey: String = { fatalError() }()
public let NSMetadataItemDeliveryTypeKey: String = { fatalError() }()
public let NSMetadataItemDescriptionKey: String = { fatalError() }()
public let NSMetadataItemDirectorKey: String = { fatalError() }()
public let NSMetadataItemDisplayNameKey: String = { fatalError() }()
public let NSMetadataItemDownloadedDateKey: String = { fatalError() }()
public let NSMetadataItemDueDateKey: String = { fatalError() }()
public let NSMetadataItemDurationSecondsKey: String = { fatalError() }()
public let NSMetadataItemEXIFGPSVersionKey: String = { fatalError() }()
public let NSMetadataItemEXIFVersionKey: String = { fatalError() }()
public let NSMetadataItemEditorsKey: String = { fatalError() }()
public let NSMetadataItemEmailAddressesKey: String = { fatalError() }()
public let NSMetadataItemEncodingApplicationsKey: String = { fatalError() }()
public let NSMetadataItemExecutableArchitecturesKey: String = { fatalError() }()
public let NSMetadataItemExecutablePlatformKey: String = { fatalError() }()
public let NSMetadataItemExposureModeKey: String = { fatalError() }()
public let NSMetadataItemExposureProgramKey: String = { fatalError() }()
public let NSMetadataItemExposureTimeSecondsKey: String = { fatalError() }()
public let NSMetadataItemExposureTimeStringKey: String = { fatalError() }()
public let NSMetadataItemFNumberKey: String = { fatalError() }()
public let NSMetadataItemFSContentChangeDateKey: String = { fatalError() }()
public let NSMetadataItemFSCreationDateKey: String = { fatalError() }()
public let NSMetadataItemFSNameKey: String = { fatalError() }()
public let NSMetadataItemFSSizeKey: String = { fatalError() }()
public let NSMetadataItemFinderCommentKey: String = { fatalError() }()
public let NSMetadataItemFlashOnOffKey: String = { fatalError() }()
public let NSMetadataItemFocalLength35mmKey: String = { fatalError() }()
public let NSMetadataItemFocalLengthKey: String = { fatalError() }()
public let NSMetadataItemFontsKey: String = { fatalError() }()
public let NSMetadataItemGPSAreaInformationKey: String = { fatalError() }()
public let NSMetadataItemGPSDOPKey: String = { fatalError() }()
public let NSMetadataItemGPSDateStampKey: String = { fatalError() }()
public let NSMetadataItemGPSDestBearingKey: String = { fatalError() }()
public let NSMetadataItemGPSDestDistanceKey: String = { fatalError() }()
public let NSMetadataItemGPSDestLatitudeKey: String = { fatalError() }()
public let NSMetadataItemGPSDestLongitudeKey: String = { fatalError() }()
public let NSMetadataItemGPSDifferentalKey: String = { fatalError() }()
public let NSMetadataItemGPSMapDatumKey: String = { fatalError() }()
public let NSMetadataItemGPSMeasureModeKey: String = { fatalError() }()
public let NSMetadataItemGPSProcessingMethodKey: String = { fatalError() }()
public let NSMetadataItemGPSStatusKey: String = { fatalError() }()
public let NSMetadataItemGPSTrackKey: String = { fatalError() }()
public let NSMetadataItemGenreKey: String = { fatalError() }()
public let NSMetadataItemHasAlphaChannelKey: String = { fatalError() }()
public let NSMetadataItemHeadlineKey: String = { fatalError() }()
public let NSMetadataItemISOSpeedKey: String = { fatalError() }()
public let NSMetadataItemIdentifierKey: String = { fatalError() }()
public let NSMetadataItemImageDirectionKey: String = { fatalError() }()
public let NSMetadataItemInformationKey: String = { fatalError() }()
public let NSMetadataItemInstantMessageAddressesKey: String = { fatalError() }()
public let NSMetadataItemInstructionsKey: String = { fatalError() }()
public let NSMetadataItemIsApplicationManagedKey: String = { fatalError() }()
public let NSMetadataItemIsGeneralMIDISequenceKey: String = { fatalError() }()
public let NSMetadataItemIsLikelyJunkKey: String = { fatalError() }()
public let NSMetadataItemIsUbiquitousKey: String = { fatalError() }()
public let NSMetadataItemKeySignatureKey: String = { fatalError() }()
public let NSMetadataItemKeywordsKey: String = { fatalError() }()
public let NSMetadataItemKindKey: String = { fatalError() }()
public let NSMetadataItemLanguagesKey: String = { fatalError() }()
public let NSMetadataItemLastUsedDateKey: String = { fatalError() }()
public let NSMetadataItemLatitudeKey: String = { fatalError() }()
public let NSMetadataItemLayerNamesKey: String = { fatalError() }()
public let NSMetadataItemLensModelKey: String = { fatalError() }()
public let NSMetadataItemLongitudeKey: String = { fatalError() }()
public let NSMetadataItemLyricistKey: String = { fatalError() }()
public let NSMetadataItemMaxApertureKey: String = { fatalError() }()
public let NSMetadataItemMediaTypesKey: String = { fatalError() }()
public let NSMetadataItemMeteringModeKey: String = { fatalError() }()
public let NSMetadataItemMusicalGenreKey: String = { fatalError() }()
public let NSMetadataItemMusicalInstrumentCategoryKey: String = { fatalError() }()
public let NSMetadataItemMusicalInstrumentNameKey: String = { fatalError() }()
public let NSMetadataItemNamedLocationKey: String = { fatalError() }()
public let NSMetadataItemNumberOfPagesKey: String = { fatalError() }()
public let NSMetadataItemOrganizationsKey: String = { fatalError() }()
public let NSMetadataItemOrientationKey: String = { fatalError() }()
public let NSMetadataItemOriginalFormatKey: String = { fatalError() }()
public let NSMetadataItemOriginalSourceKey: String = { fatalError() }()
public let NSMetadataItemPageHeightKey: String = { fatalError() }()
public let NSMetadataItemPageWidthKey: String = { fatalError() }()
public let NSMetadataItemParticipantsKey: String = { fatalError() }()
public let NSMetadataItemPathKey: String = { fatalError() }()
public let NSMetadataItemPerformersKey: String = { fatalError() }()
public let NSMetadataItemPhoneNumbersKey: String = { fatalError() }()
public let NSMetadataItemPixelCountKey: String = { fatalError() }()
public let NSMetadataItemPixelHeightKey: String = { fatalError() }()
public let NSMetadataItemPixelWidthKey: String = { fatalError() }()
public let NSMetadataItemProducerKey: String = { fatalError() }()
public let NSMetadataItemProfileNameKey: String = { fatalError() }()
public let NSMetadataItemProjectsKey: String = { fatalError() }()
public let NSMetadataItemPublishersKey: String = { fatalError() }()
public let NSMetadataItemRecipientAddressesKey: String = { fatalError() }()
public let NSMetadataItemRecipientEmailAddressesKey: String = { fatalError() }()
public let NSMetadataItemRecipientsKey: String = { fatalError() }()
public let NSMetadataItemRecordingDateKey: String = { fatalError() }()
public let NSMetadataItemRecordingYearKey: String = { fatalError() }()
public let NSMetadataItemRedEyeOnOffKey: String = { fatalError() }()
public let NSMetadataItemResolutionHeightDPIKey: String = { fatalError() }()
public let NSMetadataItemResolutionWidthDPIKey: String = { fatalError() }()
public let NSMetadataItemRightsKey: String = { fatalError() }()
public let NSMetadataItemSecurityMethodKey: String = { fatalError() }()
public let NSMetadataItemSpeedKey: String = { fatalError() }()
public let NSMetadataItemStarRatingKey: String = { fatalError() }()
public let NSMetadataItemStateOrProvinceKey: String = { fatalError() }()
public let NSMetadataItemStreamableKey: String = { fatalError() }()
public let NSMetadataItemSubjectKey: String = { fatalError() }()
public let NSMetadataItemTempoKey: String = { fatalError() }()
public let NSMetadataItemTextContentKey: String = { fatalError() }()
public let NSMetadataItemThemeKey: String = { fatalError() }()
public let NSMetadataItemTimeSignatureKey: String = { fatalError() }()
public let NSMetadataItemTimestampKey: String = { fatalError() }()
public let NSMetadataItemTitleKey: String = { fatalError() }()
public let NSMetadataItemTotalBitRateKey: String = { fatalError() }()
public let NSMetadataItemURLKey: String = { fatalError() }()
public let NSMetadataItemVersionKey: String = { fatalError() }()
public let NSMetadataItemVideoBitRateKey: String = { fatalError() }()
public let NSMetadataItemWhereFromsKey: String = { fatalError() }()
public let NSMetadataItemWhiteBalanceKey: String = { fatalError() }()
public let NSMetadataQueryAccessibleUbiquitousExternalDocumentsScope: String = { fatalError() }()
public let NSMetadataQueryIndexedLocalComputerScope: String = { fatalError() }()
public let NSMetadataQueryIndexedNetworkScope: String = { fatalError() }()
public let NSMetadataQueryLocalComputerScope: String = { fatalError() }()
public let NSMetadataQueryNetworkScope: String = { fatalError() }()
public let NSMetadataQueryResultContentRelevanceAttribute: String = { fatalError() }()
public let NSMetadataQueryUbiquitousDataScope: String = { fatalError() }()
public let NSMetadataQueryUbiquitousDocumentsScope: String = { fatalError() }()
public let NSMetadataQueryUpdateAddedItemsKey: String = { fatalError() }()
public let NSMetadataQueryUpdateChangedItemsKey: String = { fatalError() }()
public let NSMetadataQueryUpdateRemovedItemsKey: String = { fatalError() }()
public let NSMetadataQueryUserHomeScope: String = { fatalError() }()
public let NSMetadataUbiquitousItemContainerDisplayNameKey: String = { fatalError() }()
public let NSMetadataUbiquitousItemDownloadRequestedKey: String = { fatalError() }()
public let NSMetadataUbiquitousItemDownloadingErrorKey: String = { fatalError() }()
public let NSMetadataUbiquitousItemDownloadingStatusCurrent: String = { fatalError() }()
public let NSMetadataUbiquitousItemDownloadingStatusDownloaded: String = { fatalError() }()
public let NSMetadataUbiquitousItemDownloadingStatusKey: String = { fatalError() }()
public let NSMetadataUbiquitousItemDownloadingStatusNotDownloaded: String = { fatalError() }()
public let NSMetadataUbiquitousItemHasUnresolvedConflictsKey: String = { fatalError() }()
public let NSMetadataUbiquitousItemIsDownloadingKey: String = { fatalError() }()
public let NSMetadataUbiquitousItemIsExternalDocumentKey: String = { fatalError() }()
public let NSMetadataUbiquitousItemIsSharedKey: String = { fatalError() }()
public let NSMetadataUbiquitousItemIsUploadedKey: String = { fatalError() }()
public let NSMetadataUbiquitousItemIsUploadingKey: String = { fatalError() }()
public let NSMetadataUbiquitousItemPercentDownloadedKey: String = { fatalError() }()
public let NSMetadataUbiquitousItemPercentUploadedKey: String = { fatalError() }()
public let NSMetadataUbiquitousItemURLInLocalContainerKey: String = { fatalError() }()
public let NSMetadataUbiquitousItemUploadingErrorKey: String = { fatalError() }()
public let NSMetadataUbiquitousSharedItemCurrentUserPermissionsKey: String = { fatalError() }()
public let NSMetadataUbiquitousSharedItemCurrentUserRoleKey: String = { fatalError() }()
public let NSMetadataUbiquitousSharedItemMostRecentEditorNameComponentsKey: String = { fatalError() }()
public let NSMetadataUbiquitousSharedItemOwnerNameComponentsKey: String = { fatalError() }()
public let NSMetadataUbiquitousSharedItemPermissionsReadOnly: String = { fatalError() }()
public let NSMetadataUbiquitousSharedItemPermissionsReadWrite: String = { fatalError() }()
public let NSMetadataUbiquitousSharedItemRoleOwner: String = { fatalError() }()
public let NSMetadataUbiquitousSharedItemRoleParticipant: String = { fatalError() }()
public let NSMultipleUnderlyingErrorsKey: String = { fatalError() }()
public var NSNEXTSTEPStringEncoding: UInt { fatalError() }
public func NSNextHashEnumeratorItem(_ enumerator: UnsafeMutablePointer<NSHashEnumerator>) -> UnsafeMutableRawPointer? { fatalError() }
public func NSNextMapEnumeratorPair(_ enumerator: UnsafeMutablePointer<NSMapEnumerator>, _ key: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ value: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Bool { fatalError() }
public var NSNoScriptError: Int { fatalError() }
public var NSNoSpecifierError: Int { fatalError() }
public var NSNoTopLevelContainersSpecifierError: Int { fatalError() }
public var NSNonLossyASCIIStringEncoding: UInt { fatalError() }
public let NSNonOwnedPointerHashCallBacks: NSHashTableCallBacks = { fatalError() }()
public let NSNonOwnedPointerMapKeyCallBacks: NSMapTableKeyCallBacks = { fatalError() }()
public let NSNonOwnedPointerMapValueCallBacks: NSMapTableValueCallBacks = { fatalError() }()
public let NSNonOwnedPointerOrNullMapKeyCallBacks: NSMapTableKeyCallBacks = { fatalError() }()
public let NSNonRetainedObjectHashCallBacks: NSHashTableCallBacks = { fatalError() }()
public let NSNonRetainedObjectMapKeyCallBacks: NSMapTableKeyCallBacks = { fatalError() }()
public let NSNonRetainedObjectMapValueCallBacks: NSMapTableValueCallBacks = { fatalError() }()
public var NSNotificationDeliverImmediately: DistributedNotificationCenter.Options { fatalError() }
public var NSNotificationPostToAllSessions: DistributedNotificationCenter.Options { fatalError() }
public var NSOSF1OperatingSystem: Int { fatalError() }
public let NSOSStatusErrorDomain: String = { fatalError() }()
public let NSObjectHashCallBacks: NSHashTableCallBacks = { fatalError() }()
public let NSObjectMapKeyCallBacks: NSMapTableKeyCallBacks = { fatalError() }()
public let NSObjectMapValueCallBacks: NSMapTableValueCallBacks = { fatalError() }()
public func NSOpenStepRootDirectory() -> String { fatalError() }
public var NSOpenStepUnicodeReservedBase: Int { fatalError() }
public let NSOperationNotSupportedForKeyException: String = { fatalError() }()
public var NSOperationNotSupportedForKeyScriptError: Int { fatalError() }
public var NSOperationNotSupportedForKeySpecifierError: Int { fatalError() }
public let NSOwnedObjectIdentityHashCallBacks: NSHashTableCallBacks = { fatalError() }()
public let NSOwnedPointerHashCallBacks: NSHashTableCallBacks = { fatalError() }()
public let NSOwnedPointerMapKeyCallBacks: NSMapTableKeyCallBacks = { fatalError() }()
public let NSOwnedPointerMapValueCallBacks: NSMapTableValueCallBacks = { fatalError() }()
public let NSPOSIXErrorDomain: String = { fatalError() }()
public func NSPageSize() -> Int { fatalError() }
public let NSPersianCalendar: String = { fatalError() }()
public let NSPersonNameComponentDelimiter: String = { fatalError() }()
public let NSPersonNameComponentFamilyName: String = { fatalError() }()
public let NSPersonNameComponentGivenName: String = { fatalError() }()
public let NSPersonNameComponentKey: String = { fatalError() }()
public let NSPersonNameComponentMiddleName: String = { fatalError() }()
public let NSPersonNameComponentNickname: String = { fatalError() }()
public let NSPersonNameComponentPrefix: String = { fatalError() }()
public let NSPersonNameComponentSuffix: String = { fatalError() }()
public let NSPointerToStructHashCallBacks: NSHashTableCallBacks = { fatalError() }()
public var NSPropertyListErrorMaximum: Int { fatalError() }
public var NSPropertyListErrorMinimum: Int { fatalError() }
public var NSPropertyListReadCorruptError: Int { fatalError() }
public var NSPropertyListReadStreamError: Int { fatalError() }
public var NSPropertyListReadUnknownVersionError: Int { fatalError() }
public var NSPropertyListWriteInvalidError: Int { fatalError() }
public var NSPropertyListWriteStreamError: Int { fatalError() }
public var NSProprietaryStringEncoding: UInt { fatalError() }
public func NSRangeFromString(_ aString: String) -> NSRange { fatalError() }
public var NSReceiverEvaluationScriptError: Int { fatalError() }
public var NSReceiversCantHandleCommandScriptError: Int { fatalError() }
public let NSRecoveryAttempterErrorKey: String = { fatalError() }()
public let NSRepublicOfChinaCalendar: String = { fatalError() }()
public var NSRequiredArgumentsMissingScriptError: Int { fatalError() }
public func NSResetHashTable(_ table: NSHashTable<AnyObject>) { fatalError() }
public func NSResetMapTable(_ table: NSMapTable<AnyObject, AnyObject>) { fatalError() }
public func NSRoundDownToMultipleOfPageSize(_ bytes: Int) -> Int { fatalError() }
public func NSRoundUpToMultipleOfPageSize(_ bytes: Int) -> Int { fatalError() }
public var NSScannedOption: Int { fatalError() }
public func NSSearchPathForDirectoriesInDomains(_ directory: FileManager.SearchPathDirectory, _ domainMask: FileManager.SearchPathDomainMask, _ expandTilde: Bool) -> [String] { fatalError() }
public func NSSetUncaughtExceptionHandler(_: ((NSException) -> Void)?) { fatalError() }
public var NSShiftJISStringEncoding: UInt { fatalError() }
public var NSSolarisOperatingSystem: Int { fatalError() }
public let NSStreamSOCKSErrorDomain: String = { fatalError() }()
public let NSStreamSocketSSLErrorDomain: String = { fatalError() }()
public let NSStringEncodingErrorKey: String = { fatalError() }()
public func NSStringFromClass(_ aClass: AnyClass) -> String { fatalError() }
public func NSStringFromHashTable(_ table: NSHashTable<AnyObject>) -> String { fatalError() }
public func NSStringFromMapTable(_ table: NSMapTable<AnyObject, AnyObject>) -> String { fatalError() }
public func NSStringFromRange(_ range: NSRange) -> String { fatalError() }
public var NSSunOSOperatingSystem: Int { fatalError() }
public func NSSwapBigDoubleToHost(_ x: NSSwappedDouble) -> Double { fatalError() }
public func NSSwapBigFloatToHost(_ x: NSSwappedFloat) -> Float { fatalError() }
public func NSSwapBigIntToHost(_ x: UInt32) -> UInt32 { fatalError() }
public func NSSwapBigLongLongToHost(_ x: UInt64) -> UInt64 { fatalError() }
public func NSSwapBigLongToHost(_ x: UInt) -> UInt { fatalError() }
public func NSSwapBigShortToHost(_ x: UInt16) -> UInt16 { fatalError() }
public func NSSwapDouble(_ x: NSSwappedDouble) -> NSSwappedDouble { fatalError() }
public func NSSwapFloat(_ x: NSSwappedFloat) -> NSSwappedFloat { fatalError() }
public func NSSwapHostDoubleToBig(_ x: Double) -> NSSwappedDouble { fatalError() }
public func NSSwapHostDoubleToLittle(_ x: Double) -> NSSwappedDouble { fatalError() }
public func NSSwapHostFloatToBig(_ x: Float) -> NSSwappedFloat { fatalError() }
public func NSSwapHostFloatToLittle(_ x: Float) -> NSSwappedFloat { fatalError() }
public func NSSwapHostIntToBig(_ x: UInt32) -> UInt32 { fatalError() }
public func NSSwapHostIntToLittle(_ x: UInt32) -> UInt32 { fatalError() }
public func NSSwapHostLongLongToBig(_ x: UInt64) -> UInt64 { fatalError() }
public func NSSwapHostLongLongToLittle(_ x: UInt64) -> UInt64 { fatalError() }
public func NSSwapHostLongToBig(_ x: UInt) -> UInt { fatalError() }
public func NSSwapHostLongToLittle(_ x: UInt) -> UInt { fatalError() }
public func NSSwapHostShortToBig(_ x: UInt16) -> UInt16 { fatalError() }
public func NSSwapHostShortToLittle(_ x: UInt16) -> UInt16 { fatalError() }
public func NSSwapInt(_ inv: UInt32) -> UInt32 { fatalError() }
public func NSSwapLittleDoubleToHost(_ x: NSSwappedDouble) -> Double { fatalError() }
public func NSSwapLittleFloatToHost(_ x: NSSwappedFloat) -> Float { fatalError() }
public func NSSwapLittleIntToHost(_ x: UInt32) -> UInt32 { fatalError() }
public func NSSwapLittleLongLongToHost(_ x: UInt64) -> UInt64 { fatalError() }
public func NSSwapLittleLongToHost(_ x: UInt) -> UInt { fatalError() }
public func NSSwapLittleShortToHost(_ x: UInt16) -> UInt16 { fatalError() }
public func NSSwapLong(_ inv: UInt) -> UInt { fatalError() }
public func NSSwapLongLong(_ inv: UInt64) -> UInt64 { fatalError() }
public func NSSwapShort(_ inv: UInt16) -> UInt16 { fatalError() }
public var NSSymbolStringEncoding: UInt { fatalError() }
public var NSTextCheckingAllCustomTypes: NSTextCheckingTypes { fatalError() }
public var NSTextCheckingAllSystemTypes: NSTextCheckingTypes { fatalError() }
public var NSTextCheckingAllTypes: NSTextCheckingTypes { fatalError() }
public var NSTimeIntervalSince1970: Double { fatalError() }
public let NSURLAuthenticationMethodClientCertificate: String = { fatalError() }()
public let NSURLAuthenticationMethodDefault: String = { fatalError() }()
public let NSURLAuthenticationMethodHTMLForm: String = { fatalError() }()
public let NSURLAuthenticationMethodHTTPBasic: String = { fatalError() }()
public let NSURLAuthenticationMethodHTTPDigest: String = { fatalError() }()
public let NSURLAuthenticationMethodNTLM: String = { fatalError() }()
public let NSURLAuthenticationMethodNegotiate: String = { fatalError() }()
public let NSURLAuthenticationMethodServerTrust: String = { fatalError() }()
public let NSURLCredentialStorageRemoveSynchronizableCredentials: String = { fatalError() }()
public var NSURLErrorAppTransportSecurityRequiresSecureConnection: Int { fatalError() }
public var NSURLErrorBackgroundSessionInUseByAnotherProcess: Int { fatalError() }
public var NSURLErrorBackgroundSessionRequiresSharedContainer: Int { fatalError() }
public var NSURLErrorBackgroundSessionWasDisconnected: Int { fatalError() }
public let NSURLErrorBackgroundTaskCancelledReasonKey: String = { fatalError() }()
public var NSURLErrorBadServerResponse: Int { fatalError() }
public var NSURLErrorBadURL: Int { fatalError() }
public var NSURLErrorCallIsActive: Int { fatalError() }
public var NSURLErrorCancelled: Int { fatalError() }
public var NSURLErrorCancelledReasonBackgroundUpdatesDisabled: Int { fatalError() }
public var NSURLErrorCancelledReasonInsufficientSystemResources: Int { fatalError() }
public var NSURLErrorCancelledReasonUserForceQuitApplication: Int { fatalError() }
public var NSURLErrorCannotCloseFile: Int { fatalError() }
public var NSURLErrorCannotConnectToHost: Int { fatalError() }
public var NSURLErrorCannotCreateFile: Int { fatalError() }
public var NSURLErrorCannotDecodeContentData: Int { fatalError() }
public var NSURLErrorCannotDecodeRawData: Int { fatalError() }
public var NSURLErrorCannotFindHost: Int { fatalError() }
public var NSURLErrorCannotLoadFromNetwork: Int { fatalError() }
public var NSURLErrorCannotMoveFile: Int { fatalError() }
public var NSURLErrorCannotOpenFile: Int { fatalError() }
public var NSURLErrorCannotParseResponse: Int { fatalError() }
public var NSURLErrorCannotRemoveFile: Int { fatalError() }
public var NSURLErrorCannotWriteToFile: Int { fatalError() }
public var NSURLErrorClientCertificateRejected: Int { fatalError() }
public var NSURLErrorClientCertificateRequired: Int { fatalError() }
public var NSURLErrorDNSLookupFailed: Int { fatalError() }
public var NSURLErrorDataLengthExceedsMaximum: Int { fatalError() }
public var NSURLErrorDataNotAllowed: Int { fatalError() }
public let NSURLErrorDomain: String = { fatalError() }()
public var NSURLErrorDownloadDecodingFailedMidStream: Int { fatalError() }
public var NSURLErrorDownloadDecodingFailedToComplete: Int { fatalError() }
public let NSURLErrorFailingURLErrorKey: String = { fatalError() }()
public let NSURLErrorFailingURLPeerTrustErrorKey: String = { fatalError() }()
public let NSURLErrorFailingURLStringErrorKey: String = { fatalError() }()
public var NSURLErrorFileDoesNotExist: Int { fatalError() }
public var NSURLErrorFileIsDirectory: Int { fatalError() }
public var NSURLErrorFileOutsideSafeArea: Int { fatalError() }
public var NSURLErrorHTTPTooManyRedirects: Int { fatalError() }
public var NSURLErrorInternationalRoamingOff: Int { fatalError() }
public let NSURLErrorKey: String = { fatalError() }()
public var NSURLErrorNetworkConnectionLost: Int { fatalError() }
public let NSURLErrorNetworkUnavailableReasonKey: String = { fatalError() }()
public var NSURLErrorNoPermissionsToReadFile: Int { fatalError() }
public var NSURLErrorNotConnectedToInternet: Int { fatalError() }
public var NSURLErrorRedirectToNonExistentLocation: Int { fatalError() }
public var NSURLErrorRequestBodyStreamExhausted: Int { fatalError() }
public var NSURLErrorResourceUnavailable: Int { fatalError() }
public var NSURLErrorSecureConnectionFailed: Int { fatalError() }
public var NSURLErrorServerCertificateHasBadDate: Int { fatalError() }
public var NSURLErrorServerCertificateHasUnknownRoot: Int { fatalError() }
public var NSURLErrorServerCertificateNotYetValid: Int { fatalError() }
public var NSURLErrorServerCertificateUntrusted: Int { fatalError() }
public var NSURLErrorTimedOut: Int { fatalError() }
public var NSURLErrorUnknown: Int { fatalError() }
public var NSURLErrorUnsupportedURL: Int { fatalError() }
public var NSURLErrorUserAuthenticationRequired: Int { fatalError() }
public var NSURLErrorUserCancelledAuthentication: Int { fatalError() }
public var NSURLErrorZeroByteResource: Int { fatalError() }
public let NSURLFileScheme: String = { fatalError() }()
public let NSURLProtectionSpaceFTP: String = { fatalError() }()
public let NSURLProtectionSpaceFTPProxy: String = { fatalError() }()
public let NSURLProtectionSpaceHTTP: String = { fatalError() }()
public let NSURLProtectionSpaceHTTPProxy: String = { fatalError() }()
public let NSURLProtectionSpaceHTTPS: String = { fatalError() }()
public let NSURLProtectionSpaceHTTPSProxy: String = { fatalError() }()
public let NSURLProtectionSpaceSOCKSProxy: String = { fatalError() }()
public let NSURLSessionDownloadTaskResumeData: String = { fatalError() }()
public let NSURLSessionTransferSizeUnknown: Int64 = { fatalError() }()
public let NSURLSessionUploadTaskResumeData: String = { fatalError() }()
public var NSUTF16BigEndianStringEncoding: UInt { fatalError() }
public var NSUTF16LittleEndianStringEncoding: UInt { fatalError() }
public var NSUTF16StringEncoding: UInt { fatalError() }
public var NSUTF32BigEndianStringEncoding: UInt { fatalError() }
public var NSUTF32LittleEndianStringEncoding: UInt { fatalError() }
public var NSUTF32StringEncoding: UInt { fatalError() }
public var NSUTF8StringEncoding: UInt { fatalError() }
public var NSUbiquitousFileErrorMaximum: Int { fatalError() }
public var NSUbiquitousFileErrorMinimum: Int { fatalError() }
public var NSUbiquitousFileNotUploadedDueToQuotaError: Int { fatalError() }
public var NSUbiquitousFileUbiquityServerNotAvailable: Int { fatalError() }
public var NSUbiquitousFileUnavailableError: Int { fatalError() }
public var NSUbiquitousKeyValueStoreAccountChange: Int { fatalError() }
public let NSUbiquitousKeyValueStoreChangeReasonKey: String = { fatalError() }()
public let NSUbiquitousKeyValueStoreChangedKeysKey: String = { fatalError() }()
public var NSUbiquitousKeyValueStoreInitialSyncChange: Int { fatalError() }
public var NSUbiquitousKeyValueStoreQuotaViolationChange: Int { fatalError() }
public var NSUbiquitousKeyValueStoreServerChange: Int { fatalError() }
public var NSUndefinedDateComponent: Int { fatalError() }
public let NSUnderlyingErrorKey: String = { fatalError() }()
public var NSUndoCloseGroupingRunLoopOrdering: Int { fatalError() }
public let NSUndoManagerGroupIsDiscardableKey: String = { fatalError() }()
public var NSUnicodeStringEncoding: UInt { fatalError() }
public var NSUnknownKeyScriptError: Int { fatalError() }
public var NSUnknownKeySpecifierError: Int { fatalError() }
public var NSUserActivityConnectionUnavailableError: Int { fatalError() }
public var NSUserActivityErrorMaximum: Int { fatalError() }
public var NSUserActivityErrorMinimum: Int { fatalError() }
public var NSUserActivityHandoffFailedError: Int { fatalError() }
public var NSUserActivityHandoffUserInfoTooLargeError: Int { fatalError() }
public var NSUserActivityRemoteApplicationTimedOutError: Int { fatalError() }
public let NSUserActivityTypeBrowsingWeb: String = { fatalError() }()
public var NSUserCancelledError: Int { fatalError() }
public let NSUserNotificationDefaultSoundName: String = { fatalError() }()
public var NSValidationErrorMaximum: Int { fatalError() }
public var NSValidationErrorMinimum: Int { fatalError() }
public var NSWindows95OperatingSystem: Int { fatalError() }
public var NSWindowsCP1250StringEncoding: UInt { fatalError() }
public var NSWindowsCP1251StringEncoding: UInt { fatalError() }
public var NSWindowsCP1252StringEncoding: UInt { fatalError() }
public var NSWindowsCP1253StringEncoding: UInt { fatalError() }
public var NSWindowsCP1254StringEncoding: UInt { fatalError() }
public var NSWindowsNTOperatingSystem: Int { fatalError() }
public var NSWrapCalendarComponents: Int { fatalError() }
public var NSXPCConnectionCodeSigningRequirementFailure: Int { fatalError() }
public var NSXPCConnectionErrorMaximum: Int { fatalError() }
public var NSXPCConnectionErrorMinimum: Int { fatalError() }
public var NSXPCConnectionInterrupted: Int { fatalError() }
public var NSXPCConnectionInvalid: Int { fatalError() }
public var NSXPCConnectionReplyInvalid: Int { fatalError() }
public var NS_BigEndian: Int { fatalError() }
public var NS_LittleEndian: Int { fatalError() }
public var NS_UnknownByteOrder: Int { fatalError() }
// UNPARSED top: @freestanding(expression) macro Predicate<each Input>(_ body: (repeat each Input) -> Bool) -> Predicate<repeat each Input>
public func pow(_ x: Decimal, _ y: Int) -> Decimal { fatalError() }

// AsyncSequence conformances for the Async* sequence types and AsyncBytes.
extension AsyncCharacterSequence.AsyncIterator: AsyncIteratorProtocol {}
extension AsyncLineSequence.AsyncIterator: AsyncIteratorProtocol {}
extension AsyncUnicodeScalarSequence.AsyncIterator: AsyncIteratorProtocol {}
extension FileHandle.AsyncBytes.Iterator: AsyncIteratorProtocol {}
extension URL.AsyncBytes.AsyncIterator: AsyncIteratorProtocol {}
extension URLSession.AsyncBytes.Iterator: AsyncIteratorProtocol {}
extension NotificationCenter.Notifications.Iterator: AsyncIteratorProtocol {}
extension AsyncCharacterSequence: AsyncSequence {}
extension AsyncLineSequence: AsyncSequence {}
extension AsyncUnicodeScalarSequence: AsyncSequence {}
extension FileHandle.AsyncBytes: AsyncSequence {}
extension URL.AsyncBytes: AsyncSequence {}
extension URLSession.AsyncBytes: AsyncSequence {}
extension NotificationCenter.Notifications: AsyncSequence {}
