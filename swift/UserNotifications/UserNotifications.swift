@_exported import Foundation


// =====================================================================
// UserNotifications — in-process notification model: content, trigger,
// request, center (add/remove/pending/delivered + delegate callbacks),
// categories/actions, settings, authorization, attachments.
// =====================================================================

public struct UNAuthorizationOptions: OptionSet {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public static let badge = UNAuthorizationOptions(rawValue: 1 << 0)
    public static let sound = UNAuthorizationOptions(rawValue: 1 << 1)
    public static let alert = UNAuthorizationOptions(rawValue: 1 << 2)
    public static let carPlay = UNAuthorizationOptions(rawValue: 1 << 3)
    public static let criticalAlert = UNAuthorizationOptions(rawValue: 1 << 4)
    public static let providesAppNotificationSettings = UNAuthorizationOptions(rawValue: 1 << 5)
    public static let provisional = UNAuthorizationOptions(rawValue: 1 << 6)
}

public struct UNAuthorizationStatus: RawRepresentable, Equatable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }
    public static let notDetermined = UNAuthorizationStatus(rawValue: 0)
    public static let denied = UNAuthorizationStatus(rawValue: 1)
    public static let authorized = UNAuthorizationStatus(rawValue: 2)
    public static let provisional = UNAuthorizationStatus(rawValue: 3)
    public static let ephemeral = UNAuthorizationStatus(rawValue: 4)
}

public struct UNNotificationSetting: RawRepresentable, Equatable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }
    public static let notSupported = UNNotificationSetting(rawValue: 0)
    public static let disabled = UNNotificationSetting(rawValue: 1)
    public static let enabled = UNNotificationSetting(rawValue: 2)
}

public final class UNNotificationSettings: NSObject {
    public var authorizationStatus: UNAuthorizationStatus = .notDetermined
    public var alertSetting: UNNotificationSetting = .enabled
    public var badgeSetting: UNNotificationSetting = .enabled
    public var soundSetting: UNNotificationSetting = .enabled
    public var notificationCenterSetting: UNNotificationSetting = .enabled
    public var lockScreenSetting: UNNotificationSetting = .enabled
    public var criticalAlertSetting: UNNotificationSetting = .disabled
    public var alertStyle: Int = 1
    public var showPreviewsSetting: Int = 1
    public var providesAppNotificationSettings: Bool = false
    public override init() { super.init() }
}

public final class UNNotificationSound: NSObject {
    public let name: String
    public init(name: String) { self.name = name; super.init() }
    public class var `default`: UNNotificationSound { return UNNotificationSound(name: "default") }
    public class func named(_ name: String) -> UNNotificationSound { return UNNotificationSound(name: name) }
    public class func defaultCriticalSound(withAudioVolume volume: Float) -> UNNotificationSound {
        return UNNotificationSound(name: "defaultCritical")
    }
}

public final class UNNotificationAttachment: NSObject {
    public let identifier: String
    public let url: URL
    public let type: String?
    public init(identifier: String, url: URL, type: String? = nil) {
        self.identifier = identifier; self.url = url; self.type = type
        super.init()
    }
    public class func attachment(identifier: String, url: URL, options: [AnyHashable: Any]? = nil) throws -> UNNotificationAttachment {
        return UNNotificationAttachment(identifier: identifier, url: url, type: options?["UNNotificationAttachmentOptionsTypeHintKey"] as? String)
    }
}

public class UNNotificationContent: NSObject {
    public var title: String = ""
    public var subtitle: String = ""
    public var body: String = ""
    public var badge: NSNumber? = nil
    public var sound: UNNotificationSound? = nil
    public var userInfo: [AnyHashable: Any] = [:]
    public var attachments: [UNNotificationAttachment] = []
    public var categoryIdentifier: String = ""
    public var threadIdentifier: String = ""
    public var summaryArgument: String? = nil
    public var targetContentIdentifier: String? = nil
    public var interruptionLevel: Int = 1
    public var relevanceScore: Double = 0
    public override init() { super.init() }
    public func mutableCopy() -> UNMutableNotificationContent {
        let m = UNMutableNotificationContent()
        m.title = title; m.subtitle = subtitle; m.body = body; m.badge = badge; m.sound = sound
        m.userInfo = userInfo; m.attachments = attachments; m.categoryIdentifier = categoryIdentifier
        m.threadIdentifier = threadIdentifier; m.summaryArgument = summaryArgument
        m.targetContentIdentifier = targetContentIdentifier; m.interruptionLevel = interruptionLevel
        m.relevanceScore = relevanceScore
        return m
    }
}

public final class UNMutableNotificationContent: UNNotificationContent {
    public override init() { super.init() }
}

public final class UNNotificationRequest: NSObject {
    public let identifier: String
    public let content: UNNotificationContent
    public let trigger: AnyObject?
    public init(identifier: String, content: UNNotificationContent, trigger: AnyObject?) {
        self.identifier = identifier; self.content = content; self.trigger = trigger
        super.init()
    }
    public class func request(withIdentifier identifier: String, content: UNNotificationContent, trigger: AnyObject?) -> UNNotificationRequest {
        return UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
    }
}

public final class UNTimeIntervalNotificationTrigger: NSObject {
    public let timeInterval: Double
    public let repeats: Bool
    public init(timeInterval: Double, repeats: Bool) { self.timeInterval = timeInterval; self.repeats = repeats; super.init() }
    public class func trigger(withTimeInterval timeInterval: Double, repeats: Bool) -> UNTimeIntervalNotificationTrigger {
        return UNTimeIntervalNotificationTrigger(timeInterval: timeInterval, repeats: repeats)
    }
    public var nextTriggerDate: Date? { return Date(timeIntervalSinceNow: timeInterval) }
}

public final class UNCalendarNotificationTrigger: NSObject {
    public let dateComponents: NSDateComponents
    public let repeats: Bool
    public init(dateComponents: NSDateComponents, repeats: Bool) { self.dateComponents = dateComponents; self.repeats = repeats; super.init() }
    public class func trigger(with dateComponents: NSDateComponents, repeats: Bool) -> UNCalendarNotificationTrigger {
        return UNCalendarNotificationTrigger(dateComponents: dateComponents, repeats: repeats)
    }
}

public final class UNNotificationTrigger: NSObject {
    public let repeats: Bool
    public init(repeats: Bool) { self.repeats = repeats; super.init() }
}

public final class UNNotification: NSObject {
    public let request: UNNotificationRequest
    public let date: Date
    public init(request: UNNotificationRequest, date: Date = Date()) {
        self.request = request; self.date = date
        super.init()
    }
    public class func notification(withRequest request: UNNotificationRequest) -> UNNotification {
        return UNNotification(request: request)
    }
}

public final class UNNotificationResponse: NSObject {
    public let notification: UNNotification
    public let actionIdentifier: String
    public let userText: String?
    public init(notification: UNNotification, actionIdentifier: String, userText: String? = nil) {
        self.notification = notification; self.actionIdentifier = actionIdentifier; self.userText = userText
        super.init()
    }
    public static let defaultActionIdentifier = "com.apple.UNNotificationDefaultActionIdentifier"
    public static let dismissActionIdentifier = "com.apple.UNNotificationDismissActionIdentifier"
}

public protocol UNUserNotificationCenterDelegate: AnyObject {
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (Int) -> Void)
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void)
    func userNotificationCenter(_ center: UNUserNotificationCenter, openSettingsFor notification: UNNotification?)
}
public extension UNUserNotificationCenterDelegate {
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (Int) -> Void) {
        completionHandler(1)
    }
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        completionHandler()
    }
    func userNotificationCenter(_ center: UNUserNotificationCenter, openSettingsFor notification: UNNotification?) {}
}

public class UNNotificationAction: NSObject {
    public let identifier: String
    public let title: String
    public let options: UInt
    public init(identifier: String, title: String, options: UInt = 0) {
        self.identifier = identifier; self.title = title; self.options = options
        super.init()
    }
    public class func action(withIdentifier identifier: String, title: String, options: UInt = 0) -> UNNotificationAction {
        return UNNotificationAction(identifier: identifier, title: title, options: options)
    }
}

public final class UNTextInputNotificationAction: UNNotificationAction {
    public let textInputButtonTitle: String
    public let textInputPlaceholder: String
    public init(identifier: String, title: String, options: UInt = 0, textInputButtonTitle: String, textInputPlaceholder: String) {
        self.textInputButtonTitle = textInputButtonTitle
        self.textInputPlaceholder = textInputPlaceholder
        super.init(identifier: identifier, title: title, options: options)
    }
    public class func action(withIdentifier identifier: String, title: String, options: UInt = 0, textInputButtonTitle: String, textInputPlaceholder: String) -> UNTextInputNotificationAction {
        return UNTextInputNotificationAction(identifier: identifier, title: title, options: options, textInputButtonTitle: textInputButtonTitle, textInputPlaceholder: textInputPlaceholder)
    }
}

public final class UNNotificationCategory: NSObject {
    public let identifier: String
    public let actions: [UNNotificationAction]
    public let intentIdentifiers: [String]
    public let options: UInt
    public init(identifier: String, actions: [UNNotificationAction] = [], intentIdentifiers: [String] = [], options: UInt = 0) {
        self.identifier = identifier; self.actions = actions
        self.intentIdentifiers = intentIdentifiers; self.options = options
        super.init()
    }
    public class func category(withIdentifier identifier: String, actions: [UNNotificationAction] = [], intentIdentifiers: [String] = [], options: UInt = 0) -> UNNotificationCategory {
        return UNNotificationCategory(identifier: identifier, actions: actions, intentIdentifiers: intentIdentifiers, options: options)
    }
}

extension UNNotificationCategory: Equatable, Hashable {
    public static func == (a: UNNotificationCategory, b: UNNotificationCategory) -> Bool {
        return a.identifier == b.identifier
    }
    public func hash(into hasher: inout Hasher) { hasher.combine(identifier) }
}

public final class UNNotificationCategorySet {
    public var categories: [UNNotificationCategory] = []
}

public final class UNUserNotificationCenter: NSObject {
    private static let _current: UNUserNotificationCenter? = UNUserNotificationCenter()
    public weak var delegate: UNUserNotificationCenterDelegate? = nil
    public var pendingRequests: [UNNotificationRequest] = []
    public var deliveredNotifications: [UNNotification] = []
    public var categories: [UNNotificationCategory] = []
    public var authorizationStatus: UNAuthorizationStatus = .notDetermined
    public var settings = UNNotificationSettings()
    public var lastPresentationOptions: Int? = nil
    public var responses: [UNNotificationResponse] = []

    public class func current() -> UNUserNotificationCenter { return _current! }
    public override init() { super.init() }

    public func requestAuthorization(options: UNAuthorizationOptions = [.alert, .sound, .badge], completionHandler: @escaping (Bool, Error?) -> Void) {
        authorizationStatus = .authorized
        settings.authorizationStatus = .authorized
        completionHandler(true, nil)
    }
    public func getNotificationSettings(completionHandler: @escaping (UNNotificationSettings) -> Void) {
        settings.authorizationStatus = authorizationStatus
        completionHandler(settings)
    }
    public func setNotificationCategories(_ categories: Set<UNNotificationCategory>) {
        self.categories = Array(categories)
    }
    public func setNotificationCategoriesList(_ categories: [UNNotificationCategory]) {
        self.categories = categories
    }
    public func getNotificationCategories(completionHandler: @escaping (Set<UNNotificationCategory>) -> Void) {
        completionHandler(Set(categories))
    }
    public func add(_ request: UNNotificationRequest, withCompletionHandler completionHandler: ((Error?) -> Void)? = nil) {
        pendingRequests.removeAll { $0.identifier == request.identifier }
        pendingRequests.append(request)
        completionHandler?(nil)
    }
    public func removePendingNotificationRequests(withIdentifiers identifiers: [String]) {
        pendingRequests.removeAll { identifiers.contains($0.identifier) }
    }
    public func removeAllPendingNotificationRequests() { pendingRequests.removeAll() }
    public func getPendingNotificationRequests(completionHandler: @escaping ([UNNotificationRequest]) -> Void) {
        completionHandler(pendingRequests)
    }
    public func removeDeliveredNotifications(withIdentifiers identifiers: [String]) {
        deliveredNotifications.removeAll { identifiers.contains($0.request.identifier) }
    }
    public func removeAllDeliveredNotifications() { deliveredNotifications.removeAll() }
    public func getDeliveredNotifications(completionHandler: @escaping ([UNNotification]) -> Void) {
        completionHandler(deliveredNotifications)
    }
    /// Deliver a pending request now (in-process trigger firing).
    @discardableResult
    public func deliver(identifier: String) -> UNNotification? {
        guard let idx = pendingRequests.firstIndex(where: { $0.identifier == identifier }) else { return nil }
        let req = pendingRequests.remove(at: idx)
        let note = UNNotification(request: req)
        var opts = 1
        delegate?.userNotificationCenter(self, willPresent: note, withCompletionHandler: { opts = $0 })
        lastPresentationOptions = opts
        if opts != 0 {
            deliveredNotifications.append(note)
            return note
        }
        return nil
    }
    /// Simulate the user tapping a delivered notification (optionally with an action).
    public func respond(to notification: UNNotification, actionIdentifier: String = UNNotificationResponse.defaultActionIdentifier, userText: String? = nil) {
        let resp = UNNotificationResponse(notification: notification, actionIdentifier: actionIdentifier, userText: userText)
        responses.append(resp)
        delegate?.userNotificationCenter(self, didReceive: resp, withCompletionHandler: {})
    }
    public func resetForTests() {
        pendingRequests.removeAll(); deliveredNotifications.removeAll(); categories.removeAll()
        responses.removeAll(); authorizationStatus = .notDetermined
        settings = UNNotificationSettings(); lastPresentationOptions = nil
    }
}
