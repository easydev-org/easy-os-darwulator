@_exported import Foundation

// =====================================================================
// UserNotifications — in-process notification model: content, trigger,
// request, center (add/remove/pending/delivered + delegate callbacks),
// categories/actions, settings, authorization, attachments.
// Declarations mirror the Apple macOS 26 SDK surface (enum raw values,
// OptionSets, var properties, typed triggers) where the runtime supports it.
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
    public static let announcement = UNAuthorizationOptions(rawValue: 1 << 7)
    public static let timeSensitive = UNAuthorizationOptions(rawValue: 1 << 8)
}

public enum UNAuthorizationStatus: Int, Equatable {
    case notDetermined = 0
    case denied = 1
    case authorized = 2
    case provisional = 3
    case ephemeral = 4
}

public enum UNNotificationSetting: Int, Equatable {
    case notSupported = 0
    case disabled = 1
    case enabled = 2
}

public enum UNAlertStyle: Int, Equatable {
    case none = 0
    case banner = 1
    case alert = 2
}

public enum UNShowPreviewsSetting: Int, Equatable {
    case always = 0
    case whenAuthenticated = 1
    case never = 2
}

public enum UNNotificationInterruptionLevel: UInt, Equatable {
    case passive = 0
    case active = 1
    case timeSensitive = 2
    case critical = 3
}

public struct UNNotificationActionOptions: OptionSet {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public static let authenticationRequired = UNNotificationActionOptions(rawValue: 1 << 0)
    public static let destructive = UNNotificationActionOptions(rawValue: 1 << 1)
    public static let foreground = UNNotificationActionOptions(rawValue: 1 << 2)
}

public struct UNNotificationCategoryOptions: OptionSet {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public static let customDismissAction = UNNotificationCategoryOptions(rawValue: 1 << 0)
    public static let allowInCarPlay = UNNotificationCategoryOptions(rawValue: 1 << 1)
    public static let hiddenPreviewsShowTitle = UNNotificationCategoryOptions(rawValue: 1 << 2)
    public static let hiddenPreviewsShowSubtitle = UNNotificationCategoryOptions(rawValue: 1 << 3)
    public static let allowAnnouncement = UNNotificationCategoryOptions(rawValue: 1 << 4)
    public static let hiddenPreviewsShowBody = UNNotificationCategoryOptions(rawValue: 1 << 5)
}

public struct UNError: Error, Equatable, Hashable {
    public static func == (lhs: Self, rhs: Self) -> Bool { return lhs.code == rhs.code }
    public func hash(into hasher: inout Hasher) { hasher.combine(code) }
    public enum Code: Int, Equatable, Hashable {
        case notificationsNotAllowed = 1
        case attachmentInvalidURL = 100
        case attachmentUnrecognizedType = 101
        case attachmentInvalidFileSize = 102
        case attachmentNotInDataStore = 103
        case attachmentMoveIntoDataStoreFailed = 104
        case attachmentCorrupt = 105
        case notificationInvalidNoDate = 1400
        case notificationInvalidNoContent = 1401
        case contentProvidingInvalid = 1501
        case contentProvidingObjectNotAllowed = 1502
        case badgeInputInvalid = 1601
        public static func ~= (match: Code, error: Error) -> Bool {
            guard let e = error as? UNError else { return false }
            return e.code == match
        }
    }
    public var code: Self.Code
    public var userInfo: [String: Any]
    public init(_ code: Self.Code, userInfo: [String: Any] = [:]) {
        self.code = code
        self.userInfo = userInfo
    }
    public init(code: Self.Code, userInfo: [String: Any]) {
        self.code = code
        self.userInfo = userInfo
    }
    public static let errorDomain = "UNErrorDomain"
    public var errorCode: Int { return code.rawValue }
    public var errorUserInfo: [String: Any] { return userInfo }
    public var localizedDescription: String { return "The operation could not be completed. (UNErrorDomain error \(code.rawValue).)" }
    public static var notificationsNotAllowed: Code { return .notificationsNotAllowed }
    public static var attachmentInvalidURL: Code { return .attachmentInvalidURL }
    public static var attachmentUnrecognizedType: Code { return .attachmentUnrecognizedType }
    public static var attachmentInvalidFileSize: Code { return .attachmentInvalidFileSize }
    public static var attachmentNotInDataStore: Code { return .attachmentNotInDataStore }
    public static var attachmentMoveIntoDataStoreFailed: Code { return .attachmentMoveIntoDataStoreFailed }
    public static var attachmentCorrupt: Code { return .attachmentCorrupt }
    public static var notificationInvalidNoDate: Code { return .notificationInvalidNoDate }
    public static var notificationInvalidNoContent: Code { return .notificationInvalidNoContent }
    public static var contentProvidingInvalid: Code { return .contentProvidingInvalid }
    public static var contentProvidingObjectNotAllowed: Code { return .contentProvidingObjectNotAllowed }
    public static var badgeInputInvalid: Code { return .badgeInputInvalid }
}
public let UNErrorDomain = "UNErrorDomain"
public let UNNotificationAttachmentOptionsTypeHintKey = "UNNotificationAttachmentOptionsTypeHintKey"
public let UNNotificationAttachmentOptionsThumbnailHiddenKey = "UNNotificationAttachmentOptionsThumbnailHiddenKey"
public let UNNotificationAttachmentOptionsThumbnailTimeKey = "UNNotificationAttachmentOptionsThumbnailTimeKey"
public let UNNotificationAttachmentOptionsThumbnailClippingRectKey = "UNNotificationAttachmentOptionsThumbnailClippingRectKey"

public final class UNNotificationActionIcon: NSObject {
    public let systemImageName: String
    public init(systemImageName: String) { self.systemImageName = systemImageName; super.init() }
    public class func icon(systemImageName: String) -> UNNotificationActionIcon { return UNNotificationActionIcon(systemImageName: systemImageName) }
    public class func icon(templateImageName: String) -> UNNotificationActionIcon { return UNNotificationActionIcon(systemImageName: templateImageName) }
}

public final class UNNotificationSettings: NSObject {
    public var authorizationStatus: UNAuthorizationStatus = .notDetermined
    public var alertSetting: UNNotificationSetting = .enabled
    public var badgeSetting: UNNotificationSetting = .enabled
    public var soundSetting: UNNotificationSetting = .enabled
    public var notificationCenterSetting: UNNotificationSetting = .enabled
    public var lockScreenSetting: UNNotificationSetting = .enabled
    public var criticalAlertSetting: UNNotificationSetting = .disabled
    public var alertStyle: UNAlertStyle = .banner
    public var showPreviewsSetting: UNShowPreviewsSetting = .whenAuthenticated
    public var providesAppNotificationSettings: Bool = false
    public var timeSensitiveSetting: UNNotificationSetting = .enabled
    public var scheduledDeliverySetting: UNNotificationSetting = .disabled
    public var directMessagesSetting: UNNotificationSetting = .enabled
    public override init() { super.init() }
}

public final class UNNotificationSound: NSObject {
    public let name: String
    public init(name: String) { self.name = name; super.init() }
    public class var `default`: UNNotificationSound { return UNNotificationSound(name: "default") }
    public class var defaultCritical: UNNotificationSound { return UNNotificationSound(name: "defaultCritical") }
    public class func named(_ name: String) -> UNNotificationSound { return UNNotificationSound(name: name) }
    public class func defaultCriticalSound(withAudioVolume volume: Float) -> UNNotificationSound {
        return UNNotificationSound(name: "defaultCritical")
    }
}

public final class UNNotificationAttachment: NSObject {
    public var identifier: String
    public var url: URL
    public var type: String
    public init(identifier: String, url: URL, type: String = "public.data") {
        self.identifier = identifier; self.url = url; self.type = type
        super.init()
    }
    public convenience init(identifier: String, URL: URL, options: [AnyHashable: Any]? = nil) throws {
        let hint = (options?[UNNotificationAttachmentOptionsTypeHintKey] as? String) ?? (URL.pathExtension.isEmpty ? "public.data" : "public." + URL.pathExtension.lowercased())
        self.init(identifier: identifier, url: URL, type: hint)
    }
    public convenience init(identifier: String, url URL: URL, options: [AnyHashable: Any]? = nil) throws {
        let hint = (options?[UNNotificationAttachmentOptionsTypeHintKey] as? String) ?? (URL.pathExtension.isEmpty ? "public.data" : "public." + URL.pathExtension.lowercased())
        self.init(identifier: identifier, url: URL, type: hint)
    }
    public class func attachment(identifier: String, url: URL, options: [AnyHashable: Any]? = nil) throws -> UNNotificationAttachment {
        return try UNNotificationAttachment(identifier: identifier, url: url, options: options)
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
    public var summaryArgument: String = ""
    public var summaryArgumentCount: Int = 0
    public var targetContentIdentifier: String? = nil
    public var interruptionLevel: UNNotificationInterruptionLevel = .active
    public var relevanceScore: Double = 0
    public var filterCriteria: String? = nil
    public override init() { super.init() }
    public func mutableCopy() -> UNMutableNotificationContent {
        let m = UNMutableNotificationContent()
        m.title = title; m.subtitle = subtitle; m.body = body; m.badge = badge; m.sound = sound
        m.userInfo = userInfo; m.attachments = attachments; m.categoryIdentifier = categoryIdentifier
        m.threadIdentifier = threadIdentifier; m.summaryArgument = summaryArgument
        m.summaryArgumentCount = summaryArgumentCount
        m.targetContentIdentifier = targetContentIdentifier; m.interruptionLevel = interruptionLevel
        m.relevanceScore = relevanceScore; m.filterCriteria = filterCriteria
        return m
    }
}

public final class UNMutableNotificationContent: UNNotificationContent {
    public override init() { super.init() }
}

public class UNNotificationTrigger: NSObject {
    public var repeats: Bool
    public init(repeats: Bool) { self.repeats = repeats; super.init() }
}

public final class UNTimeIntervalNotificationTrigger: UNNotificationTrigger {
    public var timeInterval: TimeInterval
    public init(timeInterval: TimeInterval, repeats: Bool) { self.timeInterval = timeInterval; super.init(repeats: repeats) }
    public class func trigger(withTimeInterval timeInterval: TimeInterval, repeats: Bool) -> UNTimeIntervalNotificationTrigger {
        return UNTimeIntervalNotificationTrigger(timeInterval: timeInterval, repeats: repeats)
    }
    public var nextTriggerDate: Date? { return Date(timeIntervalSinceNow: timeInterval) }
}

public final class UNCalendarNotificationTrigger: UNNotificationTrigger {
    public var dateComponents: DateComponents
    public init(dateComponents: DateComponents, repeats: Bool) { self.dateComponents = dateComponents; super.init(repeats: repeats) }
    public convenience init(dateMatching dateComponents: DateComponents, repeats: Bool) {
        self.init(dateComponents: dateComponents, repeats: repeats)
    }
    public convenience init(dateMatchingComponents dateComponents: DateComponents, repeats: Bool) {
        self.init(dateComponents: dateComponents, repeats: repeats)
    }
    public class func trigger(with dateComponents: DateComponents, repeats: Bool) -> UNCalendarNotificationTrigger {
        return UNCalendarNotificationTrigger(dateComponents: dateComponents, repeats: repeats)
    }
    public func nextTriggerDate() -> Date? { return nil }
}

public final class UNLocationNotificationTrigger: UNNotificationTrigger {
    public var region: String
    public init(region: String, repeats: Bool) { self.region = region; super.init(repeats: repeats) }
}

public final class UNNotificationRequest: NSObject {
    public var identifier: String
    public var content: UNNotificationContent
    public var trigger: UNNotificationTrigger?
    public init(identifier: String, content: UNNotificationContent, trigger: UNNotificationTrigger?) {
        self.identifier = identifier; self.content = content; self.trigger = trigger
        super.init()
    }
    public class func request(withIdentifier identifier: String, content: UNNotificationContent, trigger: UNNotificationTrigger?) -> UNNotificationRequest {
        return UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
    }
}

public final class UNNotification: NSObject {
    public var request: UNNotificationRequest
    public var date: Date
    public init(request: UNNotificationRequest, date: Date = Date()) {
        self.request = request; self.date = date
        super.init()
    }
    public class func notification(withRequest request: UNNotificationRequest) -> UNNotification {
        return UNNotification(request: request)
    }
}

public class UNNotificationResponse: NSObject {
    public var notification: UNNotification
    public var actionIdentifier: String
    public var userText: String?
    public init(notification: UNNotification, actionIdentifier: String, userText: String? = nil) {
        self.notification = notification; self.actionIdentifier = actionIdentifier; self.userText = userText
        super.init()
    }
    public static let defaultActionIdentifier = "com.apple.UNNotificationDefaultActionIdentifier"
    public static let dismissActionIdentifier = "com.apple.UNNotificationDismissActionIdentifier"
}

public final class UNTextInputNotificationResponse: UNNotificationResponse {
    public var userTextValue: String
    public init(notification: UNNotification, actionIdentifier: String, userText: String) {
        self.userTextValue = userText
        super.init(notification: notification, actionIdentifier: actionIdentifier, userText: userText)
    }
}

public protocol UNUserNotificationCenterDelegate: NSObjectProtocol {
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
    public var identifier: String
    public var title: String
    public var options: UNNotificationActionOptions
    public var icon: UNNotificationActionIcon?
    public init(identifier: String, title: String, options: UNNotificationActionOptions = []) {
        self.identifier = identifier; self.title = title; self.options = options
        super.init()
    }
    public class func action(withIdentifier identifier: String, title: String, options: UNNotificationActionOptions = []) -> UNNotificationAction {
        return UNNotificationAction(identifier: identifier, title: title, options: options)
    }
}

public final class UNTextInputNotificationAction: UNNotificationAction {
    public var textInputButtonTitle: String
    public var textInputPlaceholder: String
    public init(identifier: String, title: String, options: UNNotificationActionOptions = [], textInputButtonTitle: String, textInputPlaceholder: String) {
        self.textInputButtonTitle = textInputButtonTitle
        self.textInputPlaceholder = textInputPlaceholder
        super.init(identifier: identifier, title: title, options: options)
    }
    public class func action(withIdentifier identifier: String, title: String, options: UNNotificationActionOptions = [], textInputButtonTitle: String, textInputPlaceholder: String) -> UNTextInputNotificationAction {
        return UNTextInputNotificationAction(identifier: identifier, title: title, options: options, textInputButtonTitle: textInputButtonTitle, textInputPlaceholder: textInputPlaceholder)
    }
}

public final class UNNotificationCategory: NSObject {
    public var identifier: String
    public var actions: [UNNotificationAction]
    public var minimalActions: [UNNotificationAction]
    public var intentIdentifiers: [String]
    public var options: UNNotificationCategoryOptions
    public init(identifier: String, actions: [UNNotificationAction] = [], intentIdentifiers: [String] = [], options: UNNotificationCategoryOptions = []) {
        self.identifier = identifier; self.actions = actions
        self.minimalActions = actions
        self.intentIdentifiers = intentIdentifiers; self.options = options
        super.init()
    }
    public init(identifier: String, actions: [UNNotificationAction] = [], minimalActions: [UNNotificationAction], intentIdentifiers: [String] = [], options: UNNotificationCategoryOptions = []) {
        self.identifier = identifier; self.actions = actions
        self.minimalActions = minimalActions
        self.intentIdentifiers = intentIdentifiers; self.options = options
        super.init()
    }
    public class func category(withIdentifier identifier: String, actions: [UNNotificationAction] = [], intentIdentifiers: [String] = [], options: UNNotificationCategoryOptions = []) -> UNNotificationCategory {
        return UNNotificationCategory(identifier: identifier, actions: actions, intentIdentifiers: intentIdentifiers, options: options)
    }
}

extension UNNotificationCategory: Equatable, Hashable {
    public static func == (a: UNNotificationCategory, b: UNNotificationCategory) -> Bool {
        return a.identifier == b.identifier
    }
    public func hash(into hasher: inout Hasher) { hasher.combine(identifier) }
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
    public var supportsContentExtensions: Bool = false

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
    public func setBadgeCount(_ newBadgeCount: Int, withCompletionHandler completionHandler: ((Error?) -> Void)? = nil) {
        completionHandler?(nil)
    }
    public func requestAuthorizationWithOptions(_ options: UNAuthorizationOptions, completionHandler: @escaping (Bool, Error?) -> Void) {
        requestAuthorization(options: options, completionHandler: completionHandler)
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
