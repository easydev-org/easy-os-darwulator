// P27.3z+15: AppKit supporting types for the NSHostingView/NSHostingController
// AppKit override surface (NSUserInterfaceItemIdentifier, NSDragOperation,
// NSAccessibility.Role/Subrole, NSTouchBar, NSUserInterfaceValidations, ...).

// ---- NSUserInterfaceItemIdentifier -----------------------------------------

public struct NSUserInterfaceItemIdentifier: RawRepresentable, Hashable, Sendable {
    public var rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public init(_ rawValue: String) { self.rawValue = rawValue }
    public func hash(into hasher: inout Hasher) { hasher.combine(rawValue) }
    public var hashValue: Int { return rawValue.hashValue }
    public static func == (a: NSUserInterfaceItemIdentifier, b: NSUserInterfaceItemIdentifier) -> Bool {
        return a.rawValue == b.rawValue
    }
    public static func == (a: NSUserInterfaceItemIdentifier, b: String) -> Bool { return a.rawValue == b }
    public static func == (a: String, b: NSUserInterfaceItemIdentifier) -> Bool { return a == b.rawValue }
}
extension NSUserInterfaceItemIdentifier: ExpressibleByStringLiteral {
    public init(stringLiteral value: String) { self.rawValue = value }
}

// ---- NSUserInterfaceLayoutDirection ----------------------------------------

public enum NSUserInterfaceLayoutDirection: Int, CaseIterable, Codable, Hashable, Sendable {
    case leftToRight = 0
    case rightToLeft = 1
    public func hash(into hasher: inout Hasher) { hasher.combine(rawValue) }
    public var hashValue: Int { return rawValue.hashValue }
}

// ---- NSDragOperation / NSDraggingContext -----------------------------------

public struct NSDragOperation: OptionSet, Hashable, Sendable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public static let copy = NSDragOperation(rawValue: 1 << 0)
    public static let link = NSDragOperation(rawValue: 1 << 1)
    public static let generic = NSDragOperation(rawValue: 1 << 2)
    public static let `private` = NSDragOperation(rawValue: 1 << 3)
    public static let move = NSDragOperation(rawValue: 1 << 4)
    public static let delete = NSDragOperation(rawValue: 1 << 5)
    public static let every = NSDragOperation(rawValue: UInt.max)
    public static let all = NSDragOperation(rawValue: UInt.max)
    public static let all_Obsolete = NSDragOperation(rawValue: 0xFFFF)
    public func hash(into hasher: inout Hasher) { hasher.combine(rawValue) }
    public var hashValue: Int { return rawValue.hashValue }
}

public enum NSDraggingContext: Int, CaseIterable, Codable, Hashable, Sendable {
    case outsideApplication = 0
    case withinApplication = 1
    public func hash(into hasher: inout Hasher) { hasher.combine(rawValue) }
    public var hashValue: Int { return rawValue.hashValue }
}

// ---- NSAccessibility -------------------------------------------------------

public struct NSAccessibility {
    public struct Role: RawRepresentable, Hashable, Sendable, ExpressibleByStringLiteral, CustomStringConvertible {
        public var rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ rawValue: String) { self.rawValue = rawValue }
        public init(stringLiteral value: String) { self.rawValue = value }
        public var description: String { return rawValue }
        public func hash(into hasher: inout Hasher) { hasher.combine(rawValue) }
        public var hashValue: Int { return rawValue.hashValue }
        public static func == (a: Role, b: Role) -> Bool { return a.rawValue == b.rawValue }
        public static let unknown = Role(rawValue: "AXUnknown")
        public static let button = Role(rawValue: "AXButton")
        public static let radioButton = Role(rawValue: "AXRadioButton")
        public static let checkBox = Role(rawValue: "AXCheckBox")
        public static let slider = Role(rawValue: "AXSlider")
        public static let tabGroup = Role(rawValue: "AXTabGroup")
        public static let textField = Role(rawValue: "AXTextField")
        public static let staticText = Role(rawValue: "AXStaticText")
        public static let textArea = Role(rawValue: "AXTextArea")
        public static let scrollArea = Role(rawValue: "AXScrollArea")
        public static let popUpButton = Role(rawValue: "AXPopUpButton")
        public static let menuButton = Role(rawValue: "AXMenuButton")
        public static let table = Role(rawValue: "AXTable")
        public static let application = Role(rawValue: "AXApplication")
        public static let group = Role(rawValue: "AXGroup")
        public static let radioGroup = Role(rawValue: "AXRadioGroup")
        public static let list = Role(rawValue: "AXList")
        public static let scrollBar = Role(rawValue: "AXScrollBar")
        public static let valueIndicator = Role(rawValue: "AXValueIndicator")
        public static let image = Role(rawValue: "AXImage")
        public static let menuBar = Role(rawValue: "AXMenuBar")
        public static let menu = Role(rawValue: "AXMenu")
        public static let menuItem = Role(rawValue: "AXMenuItem")
        public static let column = Role(rawValue: "AXColumn")
        public static let row = Role(rawValue: "AXRow")
        public static let toolbar = Role(rawValue: "AXToolbar")
        public static let window = Role(rawValue: "AXWindow")
        public static let sheet = Role(rawValue: "AXSheet")
        public static let drawer = Role(rawValue: "AXDrawer")
        public static let systemWide = Role(rawValue: "AXSystemWide")
        public static let outline = Role(rawValue: "AXOutline")
        public static let incrementor = Role(rawValue: "AXIncrementor")
        public static let browser = Role(rawValue: "AXBrowser")
        public static let comboBox = Role(rawValue: "AXComboBox")
        public static let splitGroup = Role(rawValue: "AXSplitGroup")
        public static let splitter = Role(rawValue: "AXSplitter")
        public static let colorWell = Role(rawValue: "AXColorWell")
        public static let growArea = Role(rawValue: "AXGrowArea")
        public static let pageRole = Role(rawValue: "AXPage")
        public static let progressIndicator = Role(rawValue: "AXProgressIndicator")
        public static let relevanceIndicator = Role(rawValue: "AXRelevanceIndicator")
        public static let ruler = Role(rawValue: "AXRuler")
        public static let rulerMarker = Role(rawValue: "AXRulerMarker")
        public static let popover = Role(rawValue: "AXPopover")
        public static let link = Role(rawValue: "AXLink")
        public static let heading = Role(rawValue: "AXHeading")
        public static let divider = Role(rawValue: "AXDivider")
        public static let layoutArea = Role(rawValue: "AXLayoutArea")
        public static let layoutItem = Role(rawValue: "AXLayoutItem")
        public static let handle = Role(rawValue: "AXHandle")
        public static let helpTag = Role(rawValue: "AXHelpTag")
        public static let matte = Role(rawValue: "AXMatte")
        public static let dockItem = Role(rawValue: "AXDockItem")
        public static let grid = Role(rawValue: "AXGrid")
        public static let timeField = Role(rawValue: "AXTimeField")
        public static let dateField = Role(rawValue: "AXDateField")
    }
    public struct Subrole: RawRepresentable, Hashable, Sendable, ExpressibleByStringLiteral, CustomStringConvertible {
        public var rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ rawValue: String) { self.rawValue = rawValue }
        public init(stringLiteral value: String) { self.rawValue = value }
        public var description: String { return rawValue }
        public func hash(into hasher: inout Hasher) { hasher.combine(rawValue) }
        public var hashValue: Int { return rawValue.hashValue }
        public static func == (a: Subrole, b: Subrole) -> Bool { return a.rawValue == b.rawValue }
        public static let unknown = Subrole(rawValue: "AXUnknown")
        public static let closeButton = Subrole(rawValue: "AXCloseButton")
        public static let minimizeButton = Subrole(rawValue: "AXMinimizeButton")
        public static let zoomButton = Subrole(rawValue: "AXZoomButton")
        public static let fullScreenButton = Subrole(rawValue: "AXFullScreenButton")
        public static let toolbarButton = Subrole(rawValue: "AXToolbarButton")
        public static let sortButton = Subrole(rawValue: "AXSortButton")
        public static let searchField = Subrole(rawValue: "AXSearchField")
        public static let secureTextField = Subrole(rawValue: "AXSecureTextField")
        public static let textLink = Subrole(rawValue: "AXTextLink")
        public static let textAttachment = Subrole(rawValue: "AXTextAttachment")
        public static let outlineRow = Subrole(rawValue: "AXOutlineRow")
        public static let tableRow = Subrole(rawValue: "AXTableRow")
        public static let standardWindow = Subrole(rawValue: "AXStandardWindow")
        public static let dialog = Subrole(rawValue: "AXDialog")
        public static let systemDialog = Subrole(rawValue: "AXSystemDialog")
        public static let floatingWindow = Subrole(rawValue: "AXFloatingWindow")
        public static let systemFloatingWindow = Subrole(rawValue: "AXSystemFloatingWindow")
        public static let contentList = Subrole(rawValue: "AXContentList")
        public static let definitionList = Subrole(rawValue: "AXDefinitionList")
        public static let descriptionList = Subrole(rawValue: "AXDescriptionList")
        public static let collectionListSubrole = Subrole(rawValue: "AXCollectionList")
        public static let sectionListSubrole = Subrole(rawValue: "AXSectionList")
        public static let tabButtonSubrole = Subrole(rawValue: "AXTabButton")
        public static let decrementArrow = Subrole(rawValue: "AXDecrementArrow")
        public static let incrementArrow = Subrole(rawValue: "AXIncrementArrow")
        public static let decrementPage = Subrole(rawValue: "AXDecrementPage")
        public static let incrementPage = Subrole(rawValue: "AXIncrementPage")
        public static let timeline = Subrole(rawValue: "AXTimeline")
        public static let ratingIndicator = Subrole(rawValue: "AXRatingIndicator")
        public static let toggle = Subrole(rawValue: "AXToggle")
        public static let `switch` = Subrole(rawValue: "AXSwitch")
    }
}

public protocol NSAccessibilityElementProtocol: NSObjectProtocol {
    func accessibilityFrame() -> NSRect
    func accessibilityParent() -> Any?
    func isAccessibilityFocused() -> Bool
    func accessibilityIdentifier() -> String
}
public extension NSAccessibilityElementProtocol {
    func isAccessibilityFocused() -> Bool { return false }
    func accessibilityIdentifier() -> String { return "" }
}

public protocol NSValidatedUserInterfaceItem {
    var action: Selector? { get }
    var tag: Int { get }
}

public protocol NSUserInterfaceValidations {
    func validateUserInterfaceItem(_ item: any NSValidatedUserInterfaceItem) -> Bool
}

// ---- NSTouchBar ------------------------------------------------------------

open class NSTouchBarItem: NSObject {
    public struct Identifier: RawRepresentable, Hashable, Sendable {
        public var rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ rawValue: String) { self.rawValue = rawValue }
        public func hash(into hasher: inout Hasher) { hasher.combine(rawValue) }
        public var hashValue: Int { return rawValue.hashValue }
        public static func == (a: Identifier, b: Identifier) -> Bool { return a.rawValue == b.rawValue }
        public static let fixedSpaceSmall = Identifier("NSTouchBarItemIdentifierFixedSpaceSmall")
        public static let fixedSpaceLarge = Identifier("NSTouchBarItemIdentifierFixedSpaceLarge")
        public static let flexibleSpace = Identifier("NSTouchBarItemIdentifierFlexibleSpace")
        public static let otherItemsProxy = Identifier("NSTouchBarItemIdentifierOtherItemsProxy")
        public static let candidateList = Identifier("NSTouchBarItemIdentifierCandidateList")
        public static let characterPicker = Identifier("NSTouchBarItemIdentifierCharacterPicker")
        public static let textAlignment = Identifier("NSTouchBarItemIdentifierTextAlignment")
        public static let textColorPicker = Identifier("NSTouchBarItemIdentifierTextColorPicker")
        public static let textFormat = Identifier("NSTouchBarItemIdentifierTextFormat")
        public static let textList = Identifier("NSTouchBarItemIdentifierTextList")
        public static let textStyle = Identifier("NSTouchBarItemIdentifierTextStyle")
    }
    public struct Priority: RawRepresentable, Comparable, Hashable, Sendable {
        public var rawValue: Float
        public init(rawValue: Float) { self.rawValue = rawValue }
        public init(_ rawValue: Float) { self.rawValue = rawValue }
        public static let low = Priority(-1.0)
        public static let normal = Priority(0.0)
        public static let high = Priority(1.0)
        public func hash(into hasher: inout Hasher) { hasher.combine(rawValue) }
        public var hashValue: Int { return rawValue.hashValue }
        public static func == (a: Priority, b: Priority) -> Bool { return a.rawValue == b.rawValue }
        public static func < (lhs: Priority, rhs: Priority) -> Bool { return lhs.rawValue < rhs.rawValue }
        public static func + (lhs: Priority.RawValue, rhs: Priority) -> Priority { return Priority(lhs + rhs.rawValue) }
        public static func += (lhs: inout Priority, rhs: Priority.RawValue) { lhs.rawValue += rhs }
        public static func - (lhs: Priority, rhs: Priority) -> Self.RawValue { return lhs.rawValue - rhs.rawValue }
        public static func -= (lhs: inout Priority, rhs: Priority.RawValue) { lhs.rawValue -= rhs }
        public static prefix func ... (minimum: Priority) -> PartialRangeFrom<Priority> { return PartialRangeFrom(minimum) }
        public static func ... (minimum: Priority, maximum: Priority) -> ClosedRange<Priority> { return ClosedRange(uncheckedBounds: (minimum, maximum)) }
        public static prefix func ..< (maximum: Priority) -> PartialRangeUpTo<Priority> { return PartialRangeUpTo(maximum) }
        public static func ..< (minimum: Priority, maximum: Priority) -> Range<Priority> { return Range(uncheckedBounds: (minimum, maximum)) }
    }
    public var identifier: NSTouchBarItem.Identifier
    public var view: NSView?
    public var viewController: NSViewController?
    public var visibilityPriority: NSTouchBarItem.Priority = .normal
    public var customizationLabel: String = ""
    public var isVisible: Bool = true
    public init(identifier: NSTouchBarItem.Identifier) { self.identifier = identifier; super.init() }
    public override init() { self.identifier = NSTouchBarItem.Identifier(""); super.init() }
    public init?(coder: NSCoder) { self.identifier = NSTouchBarItem.Identifier(""); super.init() }
}
extension NSTouchBarItem: Hashable {
    public static func == (a: NSTouchBarItem, b: NSTouchBarItem) -> Bool { return a === b }
    public func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }
}

public protocol NSTouchBarDelegate: NSObjectProtocol {
    func touchBar(_ touchBar: NSTouchBar, makeItemForIdentifier identifier: NSTouchBarItem.Identifier) -> NSTouchBarItem?
}
public extension NSTouchBarDelegate {
    func touchBar(_ touchBar: NSTouchBar, makeItemForIdentifier identifier: NSTouchBarItem.Identifier) -> NSTouchBarItem? { return nil }
}

@objc(NSTouchBar)
open class NSTouchBar: NSObject {
    public typealias CustomizationIdentifier = String
    public var customizationIdentifier: NSTouchBar.CustomizationIdentifier?
    public var customizationAllowedItemIdentifiers: [NSTouchBarItem.Identifier] = []
    public var customizationRequiredItemIdentifiers: [NSTouchBarItem.Identifier] = []
    public var defaultItemIdentifiers: [NSTouchBarItem.Identifier] = []
    public weak var delegate: (any NSTouchBarDelegate)?
    public var escapeKeyReplacementItemIdentifier: NSTouchBarItem.Identifier?
    public var itemIdentifiers: [NSTouchBarItem.Identifier] = []
    public var principalItemIdentifier: NSTouchBarItem.Identifier?
    public var templateItems: Set<NSTouchBarItem> = []
    public var isVisible: Bool = true
    public class var isAutomaticCustomizeTouchBarMenuItemEnabled: Bool { get { return false } set {} }
    public override init() { super.init() }
    public init?(coder: NSCoder) { super.init() }
    public func item(forIdentifier identifier: NSTouchBarItem.Identifier) -> NSTouchBarItem? { return nil }
}

public protocol NSTouchBarProvider: NSObjectProtocol {
    var touchBar: NSTouchBar? { get }
}

// ---- NSView.LayerContentsRedrawPolicy --------------------------------------

extension NSView {
    public enum LayerContentsRedrawPolicy: Int, CaseIterable, Codable, Hashable, Sendable {
        case never = 0
        case onSetNeedsDisplay = 1
        case duringViewResize = 2
        case beforeViewResize = 3
        case crossfade = 4
        public func hash(into hasher: inout Hasher) { hasher.combine(rawValue) }
        public var hashValue: Int { return rawValue.hashValue }
    }
}
