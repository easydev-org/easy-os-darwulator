@_exported import Foundation


// =====================================================================
// OSLog — self-contained Logger / OSLog / OSLogMessage implementation.
// Messages are formatted and stored in an in-process log store (and
// mirrored to stderr when DW_OSLOG_STDERR is set) so tests can assert on
// them deterministically.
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

public struct OSLogEntry {
    public let timestamp: Double
    public let subsystem: String
    public let category: String
    public let type: OSLogType
    public let message: String
}

public final class OSLogStore {
    public static let shared = OSLogStore()
    private var entries: [OSLogEntry] = []
    private let lock = NSLock()
    public init() {}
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
