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


// P27.22: remaining UserNotifications inits / async APIs.
public extension UNNotification {
    public convenience init?(coder: NSCoder) { fatalError() }
}
public extension UNNotificationAction {
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(identifier: String, title: String, options: UNNotificationActionOptions = [], icon: UNNotificationActionIcon?) { fatalError() }
}
public extension UNNotificationActionIcon {
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(templateImageName: String) { fatalError() }
}
public extension UNNotificationAttachment {
    public convenience init?(coder: NSCoder) { fatalError() }
}
public extension UNNotificationCategory {
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(identifier: String, actions: [UNNotificationAction], intentIdentifiers: [String], hiddenPreviewsBodyPlaceholder: String, options: UNNotificationCategoryOptions) { fatalError() }
    public convenience init(identifier: String, actions: [UNNotificationAction], intentIdentifiers: [String], hiddenPreviewsBodyPlaceholder: String, categorySummaryFormat: String, options: UNNotificationCategoryOptions) { fatalError() }
}
public extension UNNotificationContent {
    public convenience init?(coder: NSCoder) { fatalError() }
}
public extension UNNotificationRequest {
    public convenience init?(coder: NSCoder) { fatalError() }
}
public extension UNNotificationResponse {
    public convenience init?(coder: NSCoder) { fatalError() }
}
public extension UNNotificationSettings {
    public convenience init?(coder: NSCoder) { fatalError() }
}
public extension UNNotificationSound {
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(named name: UNNotificationSoundName) { fatalError() }
}
public extension UNNotificationTrigger {
    public convenience init?(coder: NSCoder) { fatalError() }
}
public extension UNTextInputNotificationAction {
    public convenience init(identifier: String, title: String, options: UNNotificationActionOptions = [], icon: UNNotificationActionIcon?, textInputButtonTitle: String, textInputPlaceholder: String) { fatalError() }
}
public extension UNUserNotificationCenter {
    public func add(_ request: UNNotificationRequest) async throws { fatalError() }
    public func deliveredNotifications() async -> [UNNotification] { fatalError() }
    public func requestAuthorization(options: UNAuthorizationOptions = []) async throws -> Bool { fatalError() }
    public func setBadgeCount(_ newBadgeCount: Int) async throws { fatalError() }
}

public class INSendMessageIntent: NSObject {
    public override init() { super.init() }
}
public extension UNNotificationAttributedMessageContext {
    public convenience init(sendMessageIntent: INSendMessageIntent, attributedContent: NSAttributedString) { self.init() }
}
public extension UNUserNotificationCenterDelegate {
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {}
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions { return [] }
}
