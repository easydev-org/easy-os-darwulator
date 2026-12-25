// Foundation Apple-ABI surface (P27.7): generated from the macOS 26 recorded symbol surface.

import Combine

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
extension _TimerPublisher: Combine.ConnectablePublisher { public func connect() -> any Cancellable { let box = _RunLoopRepeatBox(); let intervalNs = UInt64(Swift.max(1_000_000.0, interval * 1_000_000_000.0)); var fire: (() -> Void)?; fire = { if box.cancelled { return }; if let f = fire { _dwRunLoopScheduleAfter(intervalNs) { f() } } }; _dwRunLoopScheduleAfter(intervalNs) { fire?() }; return AnyCancellable { box.cancelled = true } } }
public extension NSFormatter { enum Context: Int, Hashable { case beginningOfSentence, dynamic, listItem, middleOfSentence, standalone }; enum UnitStyle: Int, Hashable { case `default`, short, medium, long, full } }
extension NotificationCenter.Publisher: Combine.Publisher { public typealias Output = Notification; public typealias Failure = Never; public func receive<S: Subscriber>(subscriber: S) where S.Input == Notification, S.Failure == Never {} }
extension URLSession.DataTaskPublisher: Combine.Publisher { public typealias Output = (data: Data, response: URLResponse); public typealias Failure = URLError; public func receive<S: Subscriber>(subscriber: S) where S.Input == (data: Data, response: URLResponse), S.Failure == URLError {} }


public extension AttributeScopes {
    public var foundation: AttributeScopes.FoundationAttributes.Type { get { fatalError() } }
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
    // UNPARSED: subscript(bounds: RangeExpression<AttributedString.Index>) -> AttributedSubstring { get set }
    // UNPARSED: subscript<S>(dynamicMember keyPath: KeyPath<AttributeScopes, S.Type>) -> ScopedAttributeContainer<S> where S : AttributeScope { get set }
}

public extension AttributedString.MarkdownParsingOptions.FailurePolicy {
    public var rawValue: Int { get { fatalError() } }
}

public extension AttributedString.MarkdownParsingOptions.InterpretedSyntax {
    public var rawValue: Int { get { fatalError() } }
}

public extension AttributedStringProtocol {
    // UNPARSED: subscript<R>(bounds: R) -> AttributedSubstring where R : RangeExpression, R.Bound == AttributedString.Index { get }
    // UNPARSED: subscript<S>(dynamicMember keyPath: KeyPath<AttributeScopes, S.Type>) -> ScopedAttributeContainer<S> where S : AttributeScope { get set }
}

public extension AttributedSubstring {
    // UNPARSED: subscript<S>(dynamicMember keyPath: KeyPath<AttributeScopes, S.Type>) -> ScopedAttributeContainer<S> where S : AttributeScope { get set }
}

public extension Calendar.RecurrenceRule.Frequency {
    public var rawValue: Int { get { fatalError() } }
}

public extension FileManager {
    // UNPARSED var: unowned(unsafe) var delegate: (any FileManagerDelegate)? { get set }
}

public extension InflectionRule {
    public static func canInflect(language: String) -> Bool { fatalError() }
    public static var canInflectPreferredLocalization: Bool { fatalError() }
}

public extension JSONDecoder.DataDecodingStrategy {
    case custom(@Sendable (any Decoder) throws -> Data)
}

public extension JSONDecoder.DateDecodingStrategy {
    case custom(@Sendable (any Decoder) throws -> Date)
}

public extension JSONDecoder.KeyDecodingStrategy {
    case custom(@Sendable ([any CodingKey]) -> any CodingKey)
}

public extension JSONEncoder.DataEncodingStrategy {
    case custom(@Sendable (Data, any Encoder) throws -> Void)
}

public extension JSONEncoder.DateEncodingStrategy {
    case custom(@Sendable (Date, any Encoder) throws -> Void)
}

public extension JSONEncoder.KeyEncodingStrategy {
    case custom(@Sendable ([any CodingKey]) -> any CodingKey)
}

public extension Locale.HourCycle {
    public var rawValue: String { get { fatalError() } }
}

public extension Locale.LanguageCode {
    // UNPARSED var: static var māori: Locale.LanguageCode { get }
    // UNPARSED var: static var norwegianBokmål: Locale.LanguageCode { get }
}

public extension Locale.Region {
    // UNPARSED var: static var curaçao: Locale.Region { get }
    // UNPARSED var: static var côteDIvoire: Locale.Region { get }
    // UNPARSED var: static var réunion: Locale.Region { get }
    // UNPARSED var: static var saintBarthélemy: Locale.Region { get }
    // UNPARSED var: static var sãoToméPríncipe: Locale.Region { get }
    // UNPARSED var: static var ålandIslands: Locale.Region { get }
}

public extension Locale.Weekday {
    public var rawValue: String { get { fatalError() } }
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

public extension Morphology.PronounType {
    public var rawValue: Int { get { fatalError() } }
}

public extension NSCache {
    // UNPARSED var: unowned(unsafe) var delegate: (NSCacheDelegate)? { get set }
}

public extension NSKeyedArchiver {
    // UNPARSED var: unowned(unsafe) var delegate: (NSKeyedArchiverDelegate)? { get set }
}

public extension NSKeyedUnarchiver {
    // UNPARSED var: unowned(unsafe) var delegate: (NSKeyedUnarchiverDelegate)? { get set }
}

public extension NSMetadataQuery {
    // UNPARSED var: unowned(unsafe) var delegate: (NSMetadataQueryDelegate)? { get set }
}

public extension NSScriptObjectSpecifier {
    // UNPARSED var: unowned(unsafe) var child: NSScriptObjectSpecifier? { get set }
}

public extension NSSpellServer {
    // UNPARSED var: unowned(unsafe) var delegate: (NSSpellServerDelegate)? { get set }
}

public extension NSURLRequest.CachePolicy {
    public static var reloadIgnoringCacheData: NSURLRequest.CachePolicy { fatalError() }
}

public extension NSUserNotificationCenter {
    // UNPARSED var: unowned(unsafe) var delegate: (NSUserNotificationCenterDelegate)? { get set }
}

public extension NetService {
    // UNPARSED var: unowned(unsafe) var delegate: (any NetServiceDelegate)? { get set }
}

public extension NetServiceBrowser {
    // UNPARSED var: unowned(unsafe) var delegate: (any NetServiceBrowserDelegate)? { get set }
}

public extension OperationQueue {
    // UNPARSED var: unowned(unsafe) var underlyingQueue: dispatch_queue_t? { get set }
}

public extension PresentationIntent.TableColumn.Alignment {
    public var rawValue: Int { get { fatalError() } }
}

public extension Stream {
    // UNPARSED var: unowned(unsafe) var delegate: (any StreamDelegate)? { get set }
}

public extension Timer.TimerPublisher {
    public func eraseToAnyPublisher() -> AnyPublisher<Self.Output, Self.Failure> { fatalError() }
    public var options: RunLoop.SchedulerOptions? { fatalError() }
    public var values: AsyncThrowingPublisher<Self> { get { fatalError() } }
}

public extension URLError.BackgroundTaskCancelledReason {
    public var rawValue: Int { get { fatalError() } }
}

public extension URLError.NetworkUnavailableReason {
    public var rawValue: Int { get { fatalError() } }
}

public extension XMLParser {
    // UNPARSED var: unowned(unsafe) var delegate: (any XMLParserDelegate)? { get set }
}

