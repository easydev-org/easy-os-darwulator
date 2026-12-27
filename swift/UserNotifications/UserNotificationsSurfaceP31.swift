// P27.11: UserNotifications Apple-ABI surface stubs (missing types + members).

import Foundation

public typealias os_activity_id_t = UInt64
public typealias os_signpost_id_t = UInt64
public typealias os_log_t = OpaquePointer

public class UNNotificationAttributedMessageContext {
}
public protocol UNNotificationContentProviding : NSObjectProtocol {
}
public let UNNotificationDefaultActionIdentifier: String = "com.apple.UserNotifications.defaultActionIdentifier"
public let UNNotificationDismissActionIdentifier: String = "com.apple.UserNotifications.dismissActionIdentifier"
public struct UNNotificationPresentationOptions: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public static let badge = UNNotificationPresentationOptions(rawValue: 1)
    public static let sound = UNNotificationPresentationOptions(rawValue: 2)
    public static let alert = UNNotificationPresentationOptions(rawValue: 4)
    public static let list = UNNotificationPresentationOptions(rawValue: 8)
    public static let banner = UNNotificationPresentationOptions(rawValue: 16)
}
public class UNNotificationServiceExtension {
}
public extension UNNotificationSound {
    public class func criticalSoundNamed(_ name: UNNotificationSoundName) -> Self { fatalError() }
}
public extension UNNotificationSound {
    public class func criticalSoundNamed(_ name: UNNotificationSoundName, withAudioVolume volume: Float) -> Self { fatalError() }
}
public struct UNNotificationSoundName: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public init(_ rawValue: String) { self.rawValue = rawValue }
}
public class UNPushNotificationTrigger {
}
public extension UNError {
    var hashValue: Int { fatalError() }
}
public extension UNNotificationCategory {
    var categorySummaryFormat: String { fatalError() }
}
public extension UNNotificationCategory {
    var hiddenPreviewsBodyPlaceholder: String { fatalError() }
}
public extension UNNotificationContent {
    func updating(from provider: any UNNotificationContentProviding) throws -> UNNotificationContent { fatalError() }
}
public extension UNNotificationServiceExtension {
    func didReceive(_ request: UNNotificationRequest, withContentHandler contentHandler: @escaping (UNNotificationContent) -> Void) { fatalError() }
}
public extension UNNotificationServiceExtension {
    func serviceExtensionTimeWillExpire() { fatalError() }
}
public extension UNUserNotificationCenter {
    func notificationCategories() async -> Set<UNNotificationCategory> { fatalError() }
}
public extension UNUserNotificationCenter {
    func notificationSettings() async -> UNNotificationSettings { fatalError() }
}
public extension UNUserNotificationCenter {
    func pendingNotificationRequests() async -> [UNNotificationRequest] { fatalError() }
}
