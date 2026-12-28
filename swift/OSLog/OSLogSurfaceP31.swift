// P27.11: OSLog Apple-ABI surface stubs (missing types + members).

import Foundation

public typealias os_activity_id_t = UInt64
public typealias os_signpost_id_t = UInt64
public typealias os_log_t = OpaquePointer

public class OSLogEntryActivity {
}
public class OSLogEntryBoundary {
}
public protocol OSLogEntryFromProcess {
}
public class OSLogEntrySignpost {
}
public extension OSLogEntrySignpost {
    public enum SignpostType: Int {
        case event
        case intervalBegin
        case intervalEnd
        case undefined
    }
}
public protocol OSLogEntryWithPayload {
}
public class OSLogMessageComponent {
}
public extension OSLogMessageComponent {
    public enum Argument {
        case data(Data)
        case double(Double)
        case signed(Int64)
        case string(String)
        case undefined
        case unsigned(UInt64)
    }
}
public extension OSLogMessageComponent {
    public enum ArgumentCategory: Int {
        case data
        case double
        case int64
        case string
        case uInt64
        case undefined
    }
}
public extension OSLogEntryActivity {
    var parentActivityIdentifier: os_activity_id_t { fatalError() }
}
public extension OSLogEntryFromProcess {
    var activityIdentifier: os_activity_id_t { fatalError() }
}
public extension OSLogEntryFromProcess {
    var process: String { fatalError() }
}
public extension OSLogEntryFromProcess {
    var processIdentifier: pid_t { fatalError() }
}
public extension OSLogEntryFromProcess {
    var sender: String { fatalError() }
}
public extension OSLogEntryFromProcess {
    var threadIdentifier: UInt64 { fatalError() }
}
public extension OSLogEntrySignpost.SignpostType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension OSLogEntrySignpost.SignpostType {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension OSLogEntrySignpost.SignpostType {
    var hashValue: Int { fatalError() }
}
public extension OSLogEntrySignpost {
    var signpostIdentifier: os_signpost_id_t { fatalError() }
}
public extension OSLogEntrySignpost {
    var signpostName: String { fatalError() }
}
public extension OSLogEntrySignpost {
    var signpostType: OSLogEntrySignpost.SignpostType { fatalError() }
}
public extension OSLogEntryWithPayload {
    var category: String { fatalError() }
}
public extension OSLogEntryWithPayload {
    var components: [OSLogMessageComponent] { fatalError() }
}
public extension OSLogEntryWithPayload {
    var formatString: String { fatalError() }
}
public extension OSLogEntryWithPayload {
    var subsystem: String { fatalError() }
}
public extension OSLogMessageComponent.ArgumentCategory {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension OSLogMessageComponent.ArgumentCategory {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension OSLogMessageComponent.ArgumentCategory {
    var hashValue: Int { fatalError() }
}
public extension OSLogMessageComponent {
    var argument: OSLogMessageComponent.Argument { fatalError() }
}
public extension OSLogMessageComponent {
    var argumentCategory: OSLogMessageComponent.ArgumentCategory { fatalError() }
}
public extension OSLogMessageComponent {
    var argumentDataValue: Data? { fatalError() }
}
public extension OSLogMessageComponent {
    var argumentDoubleValue: Double { fatalError() }
}
public extension OSLogMessageComponent {
    var argumentInt64Value: Int64 { fatalError() }
}
public extension OSLogMessageComponent {
    var argumentNumberValue: NSNumber? { fatalError() }
}
public extension OSLogMessageComponent {
    var argumentStringValue: String? { fatalError() }
}
public extension OSLogMessageComponent {
    var argumentUInt64Value: UInt64 { fatalError() }
}
public extension OSLogMessageComponent {
    var formatSubstring: String { fatalError() }
}
public extension OSLogMessageComponent {
    var placeholder: String { fatalError() }
}
