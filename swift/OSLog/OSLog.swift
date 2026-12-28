@_exported import Foundation

// =====================================================================
// OSLog — self-contained Logger / OSLog / OSLogMessage implementation.
// Messages are formatted and stored in an in-process log store (mirrored to
// stderr when DW_OSLOG_STDERR is set) so tests can assert on them
// deterministically.  Declarations follow the Apple macOS 26 SDK surface.
// =====================================================================

public enum OSLogType: Int, CaseIterable {
    case `default` = 0
    case info = 1
    case debug = 2
    case error = 16
    case fault = 17
}

public struct OSLogPrivacy: Equatable {
    public enum Kind: Equatable { case auto, `public`, `private`, sensitive, hash }
    public let kind: Kind
    public static let auto = OSLogPrivacy(kind: .auto)
    public static let `public` = OSLogPrivacy(kind: .public)
    public static let `private` = OSLogPrivacy(kind: .private)
    public static let sensitive = OSLogPrivacy(kind: .sensitive)
    public static let hash = OSLogPrivacy(kind: .hash)
    public func mask(_ value: String) -> String {
        switch kind {
        case .public, .auto: return value
        case .private, .sensitive: return "<private>"
        case .hash: return "<mask.hash: '\(value.hashValue)'>"
        }
    }
}

public struct OSLogMessage: ExpressibleByStringLiteral, ExpressibleByStringInterpolation, CustomStringConvertible {
    public struct StringInterpolation: StringInterpolationProtocol {
        var out = ""
        public init(literalCapacity: Int, interpolationCount: Int) {}
        public mutating func appendLiteral(_ literal: String) { out += literal }
        public mutating func appendInterpolation(_ s: String, privacy: OSLogPrivacy = .auto) { out += privacy.mask(s) }
        public mutating func appendInterpolation(_ v: Int, privacy: OSLogPrivacy = .auto) { out += privacy.mask(String(v)) }
        public mutating func appendInterpolation(_ v: Int64, privacy: OSLogPrivacy = .auto) { out += privacy.mask(String(v)) }
        public mutating func appendInterpolation(_ v: Double, privacy: OSLogPrivacy = .auto) { out += privacy.mask(String(v)) }
        public mutating func appendInterpolation(_ v: Bool, privacy: OSLogPrivacy = .auto) { out += privacy.mask(v ? "true" : "false") }
        public mutating func appendInterpolation(_ value: Any, privacy: OSLogPrivacy = .auto) { out += privacy.mask(String(describing: value)) }
        public mutating func appendInterpolation(align: Int = 0) { }
    }
    public var message: String
    public init(stringLiteral value: String) { self.message = value }
    public init(stringInterpolation: StringInterpolation) { self.message = stringInterpolation.out }
    public init(_ value: String) { self.message = value }
    public var description: String { return message }
}

public struct OSLog: Equatable, Hashable, Sendable {
    public let subsystem: String
    public let category: String
    public init(subsystem: String, category: String) {
        self.subsystem = subsystem
        self.category = category
    }
    public init(subsystem: String, category: String, backend: AnyObject? = nil) {
        self.subsystem = subsystem; self.category = category
    }
    public static let `default` = OSLog(subsystem: "", category: "")
    public static let disabled = OSLog(subsystem: "", category: "")
}

/// One log entry.  Apple models this as a class hierarchy (OSLogEntry base,
/// OSLogEntryLog for Logger output); here a single class covers both.
public class OSLogEntry: NSObject {
    public enum StoreCategory: Int {
        case undefined = 0
        case metadata = 1
        case loss = 2
        case formation = 3
        case shortTerm = 4
        case longTermAuto = 5
        case longTerm1 = 6
        case longTerm3 = 7
        case longTerm7 = 8
        case longTerm14 = 9
        case longTerm30 = 10
    }
    public var timestamp: Double
    public var subsystem: String
    public var category: String
    public var type: OSLogType
    public var message: String
    public var composedMessage: String { return message }
    public var date: Date { return Date(timeIntervalSince1970: timestamp) }
    public var storeCategory: StoreCategory { return .undefined }
    public init(timestamp: Double, subsystem: String, category: String, type: OSLogType, message: String) {
        self.timestamp = timestamp
        self.subsystem = subsystem
        self.category = category
        self.type = type
        self.message = message
        super.init()
    }
}

public final class OSLogEntryLog: OSLogEntry {
    public enum Level: Int {
        case undefined = 0
        case debug = 1
        case info = 2
        case notice = 3
        case error = 4
        case fault = 5
    }
    public var level: Level {
        switch type {
        case .debug: return .debug
        case .info: return .info
        case .default: return .notice
        case .error: return .error
        case .fault: return .fault
        }
    }
}

public class OSLogPosition: NSObject {
    public var date: Date
    public init(date: Date = Date()) { self.date = date; super.init() }
}

public class OSLogEnumerator: NSObject {
    public struct Options: OptionSet {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public static let reverse = Options(rawValue: 1 << 0)
        public static let includeSignposts = Options(rawValue: 1 << 1)
        public static let includeInfo = Options(rawValue: 1 << 2)
        public static let includeDebug = Options(rawValue: 1 << 3)
    }
}

public final class OSLogStore {
    public enum Scope: Int { case currentProcessIdentifier = 0, system = 1 }
    public typealias Options = OSLogEnumerator.Options
    public static let shared = OSLogStore()
    private var entries: [OSLogEntry] = []
    private let lock = NSLock()
    public init() {}
    public class func local() throws -> Self { return shared as! Self }
    public convenience init(scope: Scope) throws { self.init() }
    public convenience init(url: URL) throws { self.init() }
    public convenience init(URL url: URL) throws { self.init() }
    public func append(_ entry: OSLogEntry) {
        lock.lock(); entries.append(entry); lock.unlock()
    }
    public var allEntries: [OSLogEntry] {
        lock.lock(); defer { lock.unlock() }
        return entries
    }
    public func entries(for log: OSLog) -> [OSLogEntry] {
        return allEntries.filter { $0.subsystem == log.subsystem && $0.category == log.category }
    }
    public func messages(for log: OSLog) -> [String] { return entries(for: log).map { $0.message } }
    public func clear() { lock.lock(); entries.removeAll(); lock.unlock() }
    public func count() -> Int { return allEntries.count }
    public func getEntries(with options: OSLogEnumerator.Options = [], at position: OSLogPosition? = nil, matching predicate: NSPredicate? = nil) throws -> AnySequence<OSLogEntry> {
        var out = allEntries
        if options.contains(.reverse) { out.reverse() }
        return AnySequence(out)
    }
    public func position(date: Date) -> OSLogPosition { return OSLogPosition(date: date) }
    public func position(timeIntervalSinceEnd seconds: TimeInterval) -> OSLogPosition { return OSLogPosition(date: Date(timeIntervalSinceNow: -seconds)) }
    public func position(timeIntervalSinceLatestBoot seconds: TimeInterval) -> OSLogPosition { return OSLogPosition(date: Date(timeIntervalSinceNow: -seconds)) }
}

private let _oslogStart = Date().timeIntervalSince1970

public struct Logger: Equatable, Hashable {
    public let log: OSLog
    public var subsystem: String { return log.subsystem }
    public var category: String { return log.category }
    public init() { self.log = OSLog(subsystem: "", category: "") }
    public init(subsystem: String, category: String) { self.log = OSLog(subsystem: subsystem, category: category) }
    public init(_ log: OSLog) { self.log = log }

    public func log(_ message: OSLogMessage) { _emit(level: .default, message: message.message) }
    public func log(level: OSLogType, _ message: OSLogMessage) { _emit(level: level, message: message.message) }
    public func log(_ message: String) { _emit(level: .default, message: message) }
    public func trace(_ message: OSLogMessage) { _emit(level: .debug, message: message.message) }
    public func debug(_ message: OSLogMessage) { _emit(level: .debug, message: message.message) }
    public func info(_ message: OSLogMessage) { _emit(level: .info, message: message.message) }
    public func notice(_ message: OSLogMessage) { _emit(level: .default, message: message.message) }
    public func warning(_ message: OSLogMessage) { _emit(level: .error, message: message.message) }
    public func error(_ message: OSLogMessage) { _emit(level: .error, message: message.message) }
    public func critical(_ message: OSLogMessage) { _emit(level: .fault, message: message.message) }
    public func fault(_ message: OSLogMessage) { _emit(level: .fault, message: message.message) }
    public func log(_ message: String, type: OSLogType) { _emit(level: type, message: message) }
    public func isEnabled(_ type: OSLogType) -> Bool { return true }

    private func _emit(level: OSLogType, message: String) {
        let e = OSLogEntry(timestamp: Date().timeIntervalSince1970 - _oslogStart,
                           subsystem: log.subsystem, category: log.category, type: level, message: message)
        OSLogStore.shared.append(e)
    }
}
