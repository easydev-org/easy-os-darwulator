// P27.5: AppKit Apple-ABI surface stubs generated from the macOS 26 recorded
// symbol surface (types, nested types, protocol requirements, members).

@_exported import Foundation
@_exported import CoreGraphics
@_exported import QuartzCore
@_exported import ObjectiveC
import UniformTypeIdentifiers
@_exported import DeveloperToolsSupport
@_exported import CoreTransferable

// External framework types referenced by the AppKit surface.
public typealias AffineTransform = CGAffineTransform
public struct CIColor { public init() {} }
public struct CIImage { public init() {} }
public class CKShare: NSObject { public override init() { super.init() } }
public class CKShareMetadata: NSObject { public override init() { super.init() } }
public class CGEvent: NSObject { public override init() { super.init() } }
public typealias IconRef = OpaquePointer
public typealias pid_t = Int32
public protocol NSSecureCoding {}
public protocol NSObjectProtocol: AnyObject {}
public protocol NSFastEnumeration {}
public protocol NSCopying {}
public protocol NSMutableCopying {}
public struct NSZone { public init() {} }
public typealias Notification = NSNotification
public typealias CGGlyph = UInt16
public typealias ObjCBool = Bool
public class INIntent: NSObject { public override init() { super.init() } }
public protocol Hashable2 {}
public protocol QLPreviewItem {}
public class NSExtensionContext: NSObject { public override init() { super.init() } }
public struct AlignmentOptions { public init() {} }
public struct IndefiniteSymbolEffect { public init() {} }
public struct SymbolEffect { public init() {} }
public struct SymbolEffectOptions { public init() {} }
public struct DiscreteSymbolEffect { public init() {} }
public struct ContentTransitionSymbolEffect { public init() {} }
public class NSScriptCommand: NSObject { public override init() { super.init() } }
public class NSCloseCommand: NSScriptCommand {}
public class NSScriptObjectSpecifier: NSObject { public override init() { super.init() } }
public typealias URLResourceKey = String
public class NSFileVersion: NSObject { public override init() { super.init() } }
public typealias NSSizeArray = UnsafeMutablePointer<NSSize>
public class CIContext: NSObject { public override init() { super.init() } }
public class CIFilter: NSObject { public override init() { super.init() } }
public class UserDefaults: NSObject { public override init() { super.init() } }
public typealias cpu_type_t = Int32
public typealias NSRectArray = UnsafeMutablePointer<NSRect>
public typealias NSPointArray = UnsafeMutablePointer<NSPoint>
public class Progress: NSObject { public override init() { super.init() } }
public class NSFetchRequest<ResultType>: NSObject { public override init() { super.init() } }
public typealias CGLContextObj = OpaquePointer
public typealias CGLPixelFormatObj = OpaquePointer
public typealias GLint = Int32
public typealias CFTimeInterval = Double
public struct CVTimeStamp { public init() {} }
public protocol NSFetchRequestResult {}
public class NSManagedObjectModel: NSObject { public override init() { super.init() } }
public class NSEntityDescription: NSObject { public override init() { super.init() } }
public typealias NSAttributeType = UInt
public typealias NSLineSweepDirection = UInt
public typealias NSLineMovementDirection = UInt
public struct CharacterSet: Equatable { public init() {} }
public class NSManagedObjectContext: NSObject { public override init() { super.init() } }
public class NSPersistentContainer: NSObject { public override init() { super.init() } }
public typealias UTF32Char = UInt32
public typealias NSGlyphInscription = UInt32
public typealias NSTextCheckingTypes = UInt64
public class UndoManager: NSObject { public override init() { super.init() } }
public class NSOrthography: NSObject {}
public protocol NSTextCheckingResult {}
public class NSTextCheckingResult2: NSObject {}
public struct NSRectEdge: RawRepresentable, Hashable { public var rawValue: UInt; public init(rawValue: UInt) { self.rawValue = rawValue }; public init(_ rawValue: UInt) { self.rawValue = rawValue } }
public class OperationQueue: NSObject { public override init() { super.init() } }
public class Operation: NSObject { public override init() { super.init() } }
public struct NSRangePointer { public init() {} }
public struct NSPointPointer { public init() {} }
public struct NSRectPointer { public init() {} }
public struct NSSizePointer { public init() {} }


@objc(NSATSTypesetter) open class NSATSTypesetter: NSTypesetter {
}

public enum NSAccessibilityAnnotationPosition: Int, Hashable {
    case end
    case fullRange
    case start
}

public protocol NSAccessibilityButton: NSAccessibilityElementProtocol {
    func accessibilityLabel() -> String?
    func accessibilityPerformPress() -> Bool
}
public extension NSAccessibilityButton {
    public func accessibilityLabel() -> String? { fatalError() }
    public func accessibilityPerformPress() -> Bool { fatalError() }
}

public protocol NSAccessibilityCheckBox: NSAccessibilityButton {
    func accessibilityValue() -> NSNumber?
}
public extension NSAccessibilityCheckBox {
    public func accessibilityValue() -> NSNumber? { fatalError() }
}

public protocol NSAccessibilityColor {
    var accessibilityName: String { get }
}
public extension NSAccessibilityColor {
    public var accessibilityName: String { get { fatalError() } }
}

public protocol NSAccessibilityContainsTransientUI: NSAccessibilityElementProtocol {
    func accessibilityPerformShowAlternateUI() -> Bool
    func accessibilityPerformShowDefaultUI() -> Bool
    func isAccessibilityAlternateUIVisible() -> Bool
}
public extension NSAccessibilityContainsTransientUI {
    public func accessibilityPerformShowAlternateUI() -> Bool { fatalError() }
    public func accessibilityPerformShowDefaultUI() -> Bool { fatalError() }
    public func isAccessibilityAlternateUIVisible() -> Bool { fatalError() }
}

@objc(NSAccessibilityCustomAction) open class NSAccessibilityCustomAction: NSObject {
}

@objc(NSAccessibilityCustomRotor) open class NSAccessibilityCustomRotor: NSObject {
}

public protocol NSAccessibilityCustomRotorItemSearchDelegate: NSObjectProtocol {
    func rotor(_ rotor: NSAccessibilityCustomRotor, resultFor searchParameters: NSAccessibilityCustomRotor.SearchParameters) -> NSAccessibilityCustomRotor.ItemResult?
}
public extension NSAccessibilityCustomRotorItemSearchDelegate {
    public func rotor(_ rotor: NSAccessibilityCustomRotor, resultFor searchParameters: NSAccessibilityCustomRotor.SearchParameters) -> NSAccessibilityCustomRotor.ItemResult? { fatalError() }
}

@objc(NSAccessibilityElement) open class NSAccessibilityElement: NSObject {
}

public protocol NSAccessibilityElementLoading: NSObjectProtocol {
    func accessibilityElement(withToken token: NSAccessibilityLoadingToken) -> (NSAccessibilityElementProtocol)?
    func accessibilityRangeInTargetElement(withToken token: NSAccessibilityLoadingToken) -> NSRange
}
public extension NSAccessibilityElementLoading {
    public func accessibilityElement(withToken token: NSAccessibilityLoadingToken) -> (NSAccessibilityElementProtocol)? { fatalError() }
    public func accessibilityRangeInTargetElement(withToken token: NSAccessibilityLoadingToken) -> NSRange { fatalError() }
}

public protocol NSAccessibilityGroup: NSAccessibilityElementProtocol {
}

public protocol NSAccessibilityImage: NSAccessibilityElementProtocol {
    func accessibilityLabel() -> String?
}
public extension NSAccessibilityImage {
    public func accessibilityLabel() -> String? { fatalError() }
}

public protocol NSAccessibilityLayoutArea: NSAccessibilityGroup {
    func accessibilityChildren() -> [Any]?
    var accessibilityFocusedUIElement: Any { get }
    func accessibilityLabel() -> String
    func accessibilitySelectedChildren() -> [Any]?
}
public extension NSAccessibilityLayoutArea {
    public func accessibilityChildren() -> [Any]? { fatalError() }
    public var accessibilityFocusedUIElement: Any { get { fatalError() } }
    public func accessibilityLabel() -> String { fatalError() }
    public func accessibilitySelectedChildren() -> [Any]? { fatalError() }
}

public protocol NSAccessibilityLayoutItem: NSAccessibilityGroup {
    func setAccessibilityFrame(_ frame: NSRect)
}
public extension NSAccessibilityLayoutItem {
    public func setAccessibilityFrame(_ frame: NSRect) { fatalError() }
}

public protocol NSAccessibilityList: NSAccessibilityTable {
}

public typealias NSAccessibilityLoadingToken = any NSSecureCoding & NSObjectProtocol

public protocol NSAccessibilityNavigableStaticText: NSAccessibilityStaticText {
    func accessibilityFrame(for range: NSRange) -> NSRect
    func accessibilityLine(for index: Int) -> Int
    func accessibilityRange(forLine lineNumber: Int) -> NSRange
    func accessibilityString(for range: NSRange) -> String?
}
public extension NSAccessibilityNavigableStaticText {
    public func accessibilityFrame(for range: NSRange) -> NSRect { fatalError() }
    public func accessibilityLine(for index: Int) -> Int { fatalError() }
    public func accessibilityRange(forLine lineNumber: Int) -> NSRange { fatalError() }
    public func accessibilityString(for range: NSRange) -> String? { fatalError() }
}

public enum NSAccessibilityOrientation: Int, Hashable {
    case horizontal
    case unknown
    case vertical
}

public protocol NSAccessibilityOutline: NSAccessibilityTable {
}

public enum NSAccessibilityPriorityLevel: Int, Hashable {
    case high
    case low
    case medium
}

public protocol NSAccessibilityProgressIndicator: NSAccessibilityGroup {
    func accessibilityValue() -> NSNumber?
}
public extension NSAccessibilityProgressIndicator {
    public func accessibilityValue() -> NSNumber? { fatalError() }
}

public protocol NSAccessibilityProtocol: NSObjectProtocol {
    func accessibilityActivationPoint() -> NSPoint
    func accessibilityAllowedValues() -> [NSNumber]?
    func accessibilityApplicationFocusedUIElement() -> Any?
    func accessibilityAttributedString(for range: NSRange) -> NSAttributedString?
    func accessibilityAttributedUserInputLabels() -> [NSAttributedString]?
    func accessibilityCancelButton() -> Any?
    func accessibilityCell(forColumn column: Int, row: Int) -> Any?
    func accessibilityChildren() -> [Any]?
    func accessibilityChildrenInNavigationOrder() -> [NSAccessibilityElementProtocol]?
    func accessibilityClearButton() -> Any?
    func accessibilityCloseButton() -> Any?
    func accessibilityColumnCount() -> Int
    func accessibilityColumnHeaderUIElements() -> [Any]?
    func accessibilityColumnIndexRange() -> NSRange
    func accessibilityColumnTitles() -> [Any]?
    func accessibilityColumns() -> [Any]?
    func accessibilityContents() -> [Any]?
    func accessibilityCriticalValue() -> Any?
    func accessibilityCustomActions() -> [NSAccessibilityCustomAction]?
    func accessibilityCustomRotors() -> [NSAccessibilityCustomRotor]
    func accessibilityDecrementButton() -> Any?
    func accessibilityDefaultButton() -> Any?
    func accessibilityDisclosedByRow() -> Any?
    func accessibilityDisclosedRows() -> Any?
    func accessibilityDisclosureLevel() -> Int
    func accessibilityDocument() -> String?
    func accessibilityExtrasMenuBar() -> Any?
    func accessibilityFilename() -> String?
    func accessibilityFocusedWindow() -> Any?
    func accessibilityFrame() -> NSRect
    func accessibilityFrame(for range: NSRange) -> NSRect
    func accessibilityFullScreenButton() -> Any?
    func accessibilityGrowArea() -> Any?
    func accessibilityHandles() -> [Any]?
    func accessibilityHeader() -> Any?
    func accessibilityHelp() -> String?
    func accessibilityHorizontalScrollBar() -> Any?
    func accessibilityHorizontalUnitDescription() -> String?
    func accessibilityHorizontalUnits() -> NSAccessibilityUnits
    func accessibilityIdentifier() -> String?
    func accessibilityIncrementButton() -> Any?
    func accessibilityIndex() -> Int
    func accessibilityInsertionPointLineNumber() -> Int
    func accessibilityLabel() -> String?
    func accessibilityLabelUIElements() -> [Any]?
    func accessibilityLabelValue() -> Float
    func accessibilityLayoutPoint(forScreenPoint point: NSPoint) -> NSPoint
    func accessibilityLayoutSize(forScreenSize size: NSSize) -> NSSize
    func accessibilityLine(for index: Int) -> Int
    func accessibilityLinkedUIElements() -> [Any]?
    func accessibilityMainWindow() -> Any?
    func accessibilityMarkerGroupUIElement() -> Any?
    func accessibilityMarkerTypeDescription() -> String?
    func accessibilityMarkerUIElements() -> [Any]?
    func accessibilityMarkerValues() -> Any?
    func accessibilityMaxValue() -> Any?
    func accessibilityMenuBar() -> Any?
    func accessibilityMinValue() -> Any?
    func accessibilityMinimizeButton() -> Any?
    func accessibilityNextContents() -> [Any]?
    func accessibilityNumberOfCharacters() -> Int
    func accessibilityOrientation() -> NSAccessibilityOrientation
    func accessibilityOverflowButton() -> Any?
    func accessibilityParent() -> Any?
    func accessibilityPerformCancel() -> Bool
    func accessibilityPerformConfirm() -> Bool
    func accessibilityPerformDecrement() -> Bool
    func accessibilityPerformDelete() -> Bool
    func accessibilityPerformIncrement() -> Bool
    func accessibilityPerformPick() -> Bool
    func accessibilityPerformPress() -> Bool
    func accessibilityPerformRaise() -> Bool
    func accessibilityPerformShowAlternateUI() -> Bool
    func accessibilityPerformShowDefaultUI() -> Bool
    func accessibilityPerformShowMenu() -> Bool
    func accessibilityPlaceholderValue() -> String?
    func accessibilityPreviousContents() -> [Any]?
    func accessibilityProxy() -> Any?
    func accessibilityRTF(for range: NSRange) -> Data?
    func accessibilityRange(for index: Int) -> NSRange
    func accessibilityRange(forLine line: Int) -> NSRange
    func accessibilityRole() -> NSAccessibility.Role?
    func accessibilityRoleDescription() -> String?
    func accessibilityRowCount() -> Int
    func accessibilityRowHeaderUIElements() -> [Any]?
    func accessibilityRowIndexRange() -> NSRange
    func accessibilityRows() -> [Any]?
    func accessibilityRulerMarkerType() -> NSAccessibilityRulerMarkerType
    func accessibilityScreenPoint(forLayoutPoint point: NSPoint) -> NSPoint
    func accessibilityScreenSize(forLayoutSize size: NSSize) -> NSSize
    func accessibilitySearchButton() -> Any?
    func accessibilitySearchMenu() -> Any?
    func accessibilitySelectedCells() -> [Any]?
    func accessibilitySelectedChildren() -> [Any]?
    func accessibilitySelectedColumns() -> [Any]?
    func accessibilitySelectedRows() -> [Any]?
    func accessibilitySelectedText() -> String?
    func accessibilitySelectedTextRange() -> NSRange
    func accessibilitySelectedTextRanges() -> [NSValue]?
    func accessibilityServesAsTitleForUIElements() -> [Any]?
    func accessibilitySharedCharacterRange() -> NSRange
    func accessibilitySharedFocusElements() -> [Any]?
    func accessibilitySharedTextUIElements() -> [Any]?
    func accessibilityShownMenu() -> Any?
    func accessibilitySortDirection() -> NSAccessibilitySortDirection
    func accessibilitySplitters() -> [Any]?
    func accessibilityString(for range: NSRange) -> String?
    func accessibilityStyleRange(for index: Int) -> NSRange
    func accessibilitySubrole() -> NSAccessibility.Subrole?
    func accessibilityTabs() -> [Any]?
    func accessibilityTitle() -> String?
    func accessibilityTitleUIElement() -> Any?
    func accessibilityToolbarButton() -> Any?
    func accessibilityTopLevelUIElement() -> Any?
    func accessibilityURL() -> URL?
    func accessibilityUnitDescription() -> String?
    func accessibilityUnits() -> NSAccessibilityUnits
    func accessibilityUserInputLabels() -> [String]?
    func accessibilityValue() -> Any?
    func accessibilityValueDescription() -> String?
    func accessibilityVerticalScrollBar() -> Any?
    func accessibilityVerticalUnitDescription() -> String?
    func accessibilityVerticalUnits() -> NSAccessibilityUnits
    func accessibilityVisibleCells() -> [Any]?
    func accessibilityVisibleCharacterRange() -> NSRange
    func accessibilityVisibleChildren() -> [Any]?
    func accessibilityVisibleColumns() -> [Any]?
    func accessibilityVisibleRows() -> [Any]?
    func accessibilityWarningValue() -> Any?
    func accessibilityWindow() -> Any?
    func accessibilityWindows() -> [Any]?
    func accessibilityZoomButton() -> Any?
    func isAccessibilityAlternateUIVisible() -> Bool
    func isAccessibilityDisclosed() -> Bool
    func isAccessibilityEdited() -> Bool
    func isAccessibilityElement() -> Bool
    func isAccessibilityEnabled() -> Bool
    func isAccessibilityExpanded() -> Bool
    func isAccessibilityFocused() -> Bool
    func isAccessibilityFrontmost() -> Bool
    func isAccessibilityHidden() -> Bool
    func isAccessibilityMain() -> Bool
    func isAccessibilityMinimized() -> Bool
    func isAccessibilityModal() -> Bool
    func isAccessibilityOrderedByRow() -> Bool
    func isAccessibilityProtectedContent() -> Bool
    func isAccessibilityRequired() -> Bool
    func isAccessibilitySelected() -> Bool
    func isAccessibilitySelectorAllowed(_ selector: Selector) -> Bool
    func setAccessibilityActivationPoint(_ accessibilityActivationPoint: NSPoint)
    func setAccessibilityAllowedValues(_ accessibilityAllowedValues: [NSNumber]?)
    func setAccessibilityAlternateUIVisible(_ accessibilityAlternateUIVisible: Bool)
    func setAccessibilityApplicationFocusedUIElement(_ accessibilityApplicationFocusedUIElement: Any?)
    func setAccessibilityAttributedUserInputLabels(_ accessibilityAttributedUserInputLabels: [NSAttributedString]?)
    func setAccessibilityCancelButton(_ accessibilityCancelButton: Any?)
    func setAccessibilityChildren(_ accessibilityChildren: [Any]?)
    func setAccessibilityChildrenInNavigationOrder(_ accessibilityChildrenInNavigationOrder: [NSAccessibilityElementProtocol]?)
    func setAccessibilityClearButton(_ accessibilityClearButton: Any?)
    func setAccessibilityCloseButton(_ accessibilityCloseButton: Any?)
    func setAccessibilityColumnCount(_ accessibilityColumnCount: Int)
    func setAccessibilityColumnHeaderUIElements(_ accessibilityColumnHeaderUIElements: [Any]?)
    func setAccessibilityColumnIndexRange(_ accessibilityColumnIndexRange: NSRange)
    func setAccessibilityColumnTitles(_ accessibilityColumnTitles: [Any]?)
    func setAccessibilityColumns(_ accessibilityColumns: [Any]?)
    func setAccessibilityContents(_ accessibilityContents: [Any]?)
    func setAccessibilityCriticalValue(_ accessibilityCriticalValue: Any?)
    func setAccessibilityCustomActions(_ accessibilityCustomActions: [NSAccessibilityCustomAction]?)
    func setAccessibilityCustomRotors(_ accessibilityCustomRotors: [NSAccessibilityCustomRotor])
    func setAccessibilityDecrementButton(_ accessibilityDecrementButton: Any?)
    func setAccessibilityDefaultButton(_ accessibilityDefaultButton: Any?)
    func setAccessibilityDisclosed(_ accessibilityDisclosed: Bool)
    func setAccessibilityDisclosedByRow(_ accessibilityDisclosedByRow: Any?)
    func setAccessibilityDisclosedRows(_ accessibilityDisclosedRows: Any?)
    func setAccessibilityDisclosureLevel(_ accessibilityDisclosureLevel: Int)
    func setAccessibilityDocument(_ accessibilityDocument: String?)
    func setAccessibilityEdited(_ accessibilityEdited: Bool)
    func setAccessibilityElement(_ accessibilityElement: Bool)
    func setAccessibilityEnabled(_ accessibilityEnabled: Bool)
    func setAccessibilityExpanded(_ accessibilityExpanded: Bool)
    func setAccessibilityExtrasMenuBar(_ accessibilityExtrasMenuBar: Any?)
    func setAccessibilityFilename(_ accessibilityFilename: String?)
    func setAccessibilityFocused(_ accessibilityFocused: Bool)
    func setAccessibilityFocusedWindow(_ accessibilityFocusedWindow: Any?)
    func setAccessibilityFrame(_ accessibilityFrame: NSRect)
    func setAccessibilityFrontmost(_ accessibilityFrontmost: Bool)
    func setAccessibilityFullScreenButton(_ accessibilityFullScreenButton: Any?)
    func setAccessibilityGrowArea(_ accessibilityGrowArea: Any?)
    func setAccessibilityHandles(_ accessibilityHandles: [Any]?)
    func setAccessibilityHeader(_ accessibilityHeader: Any?)
    func setAccessibilityHelp(_ accessibilityHelp: String?)
    func setAccessibilityHidden(_ accessibilityHidden: Bool)
    func setAccessibilityHorizontalScrollBar(_ accessibilityHorizontalScrollBar: Any?)
    func setAccessibilityHorizontalUnitDescription(_ accessibilityHorizontalUnitDescription: String?)
    func setAccessibilityHorizontalUnits(_ accessibilityHorizontalUnits: NSAccessibilityUnits)
    func setAccessibilityIdentifier(_ accessibilityIdentifier: String?)
    func setAccessibilityIncrementButton(_ accessibilityIncrementButton: Any?)
    func setAccessibilityIndex(_ accessibilityIndex: Int)
    func setAccessibilityInsertionPointLineNumber(_ accessibilityInsertionPointLineNumber: Int)
    func setAccessibilityLabel(_ accessibilityLabel: String?)
    func setAccessibilityLabelUIElements(_ accessibilityLabelUIElements: [Any]?)
    func setAccessibilityLabelValue(_ accessibilityLabelValue: Float)
    func setAccessibilityLinkedUIElements(_ accessibilityLinkedUIElements: [Any]?)
    func setAccessibilityMain(_ accessibilityMain: Bool)
    func setAccessibilityMainWindow(_ accessibilityMainWindow: Any?)
    func setAccessibilityMarkerGroupUIElement(_ accessibilityMarkerGroupUIElement: Any?)
    func setAccessibilityMarkerTypeDescription(_ accessibilityMarkerTypeDescription: String?)
    func setAccessibilityMarkerUIElements(_ accessibilityMarkerUIElements: [Any]?)
    func setAccessibilityMarkerValues(_ accessibilityMarkerValues: Any?)
    func setAccessibilityMaxValue(_ accessibilityMaxValue: Any?)
    func setAccessibilityMenuBar(_ accessibilityMenuBar: Any?)
    func setAccessibilityMinValue(_ accessibilityMinValue: Any?)
    func setAccessibilityMinimizeButton(_ accessibilityMinimizeButton: Any?)
    func setAccessibilityMinimized(_ accessibilityMinimized: Bool)
    func setAccessibilityModal(_ accessibilityModal: Bool)
    func setAccessibilityNextContents(_ accessibilityNextContents: [Any]?)
    func setAccessibilityNumberOfCharacters(_ accessibilityNumberOfCharacters: Int)
    func setAccessibilityOrderedByRow(_ accessibilityOrderedByRow: Bool)
    func setAccessibilityOrientation(_ accessibilityOrientation: NSAccessibilityOrientation)
    func setAccessibilityOverflowButton(_ accessibilityOverflowButton: Any?)
    func setAccessibilityParent(_ accessibilityParent: Any?)
    func setAccessibilityPlaceholderValue(_ accessibilityPlaceholderValue: String?)
    func setAccessibilityPreviousContents(_ accessibilityPreviousContents: [Any]?)
    func setAccessibilityProtectedContent(_ accessibilityProtectedContent: Bool)
    func setAccessibilityProxy(_ accessibilityProxy: Any?)
    func setAccessibilityRequired(_ accessibilityRequired: Bool)
    func setAccessibilityRole(_ accessibilityRole: NSAccessibility.Role?)
    func setAccessibilityRoleDescription(_ accessibilityRoleDescription: String?)
    func setAccessibilityRowCount(_ accessibilityRowCount: Int)
    func setAccessibilityRowHeaderUIElements(_ accessibilityRowHeaderUIElements: [Any]?)
    func setAccessibilityRowIndexRange(_ accessibilityRowIndexRange: NSRange)
    func setAccessibilityRows(_ accessibilityRows: [Any]?)
    func setAccessibilityRulerMarkerType(_ accessibilityRulerMarkerType: NSAccessibilityRulerMarkerType)
    func setAccessibilitySearchButton(_ accessibilitySearchButton: Any?)
    func setAccessibilitySearchMenu(_ accessibilitySearchMenu: Any?)
    func setAccessibilitySelected(_ accessibilitySelected: Bool)
    func setAccessibilitySelectedCells(_ accessibilitySelectedCells: [Any]?)
    func setAccessibilitySelectedChildren(_ accessibilitySelectedChildren: [Any]?)
    func setAccessibilitySelectedColumns(_ accessibilitySelectedColumns: [Any]?)
    func setAccessibilitySelectedRows(_ accessibilitySelectedRows: [Any]?)
    func setAccessibilitySelectedText(_ accessibilitySelectedText: String?)
    func setAccessibilitySelectedTextRange(_ accessibilitySelectedTextRange: NSRange)
    func setAccessibilitySelectedTextRanges(_ accessibilitySelectedTextRanges: [NSValue]?)
    func setAccessibilityServesAsTitleForUIElements(_ accessibilityServesAsTitleForUIElements: [Any]?)
    func setAccessibilitySharedCharacterRange(_ accessibilitySharedCharacterRange: NSRange)
    func setAccessibilitySharedFocusElements(_ accessibilitySharedFocusElements: [Any]?)
    func setAccessibilitySharedTextUIElements(_ accessibilitySharedTextUIElements: [Any]?)
    func setAccessibilityShownMenu(_ accessibilityShownMenu: Any?)
    func setAccessibilitySortDirection(_ accessibilitySortDirection: NSAccessibilitySortDirection)
    func setAccessibilitySplitters(_ accessibilitySplitters: [Any]?)
    func setAccessibilitySubrole(_ accessibilitySubrole: NSAccessibility.Subrole?)
    func setAccessibilityTabs(_ accessibilityTabs: [Any]?)
    func setAccessibilityTitle(_ accessibilityTitle: String?)
    func setAccessibilityTitleUIElement(_ accessibilityTitleUIElement: Any?)
    func setAccessibilityToolbarButton(_ accessibilityToolbarButton: Any?)
    func setAccessibilityTopLevelUIElement(_ accessibilityTopLevelUIElement: Any?)
    func setAccessibilityURL(_ accessibilityURL: URL?)
    func setAccessibilityUnitDescription(_ accessibilityUnitDescription: String?)
    func setAccessibilityUnits(_ accessibilityUnits: NSAccessibilityUnits)
    func setAccessibilityUserInputLabels(_ accessibilityUserInputLabels: [String]?)
    func setAccessibilityValue(_ accessibilityValue: Any?)
    func setAccessibilityValueDescription(_ accessibilityValueDescription: String?)
    func setAccessibilityVerticalScrollBar(_ accessibilityVerticalScrollBar: Any?)
    func setAccessibilityVerticalUnitDescription(_ accessibilityVerticalUnitDescription: String?)
    func setAccessibilityVerticalUnits(_ accessibilityVerticalUnits: NSAccessibilityUnits)
    func setAccessibilityVisibleCells(_ accessibilityVisibleCells: [Any]?)
    func setAccessibilityVisibleCharacterRange(_ accessibilityVisibleCharacterRange: NSRange)
    func setAccessibilityVisibleChildren(_ accessibilityVisibleChildren: [Any]?)
    func setAccessibilityVisibleColumns(_ accessibilityVisibleColumns: [Any]?)
    func setAccessibilityVisibleRows(_ accessibilityVisibleRows: [Any]?)
    func setAccessibilityWarningValue(_ accessibilityWarningValue: Any?)
    func setAccessibilityWindow(_ accessibilityWindow: Any?)
    func setAccessibilityWindows(_ accessibilityWindows: [Any]?)
    func setAccessibilityZoomButton(_ accessibilityZoomButton: Any?)
}
public extension NSAccessibilityProtocol {
    public func accessibilityActivationPoint() -> NSPoint { fatalError() }
    public func accessibilityAllowedValues() -> [NSNumber]? { fatalError() }
    public func accessibilityApplicationFocusedUIElement() -> Any? { fatalError() }
    public func accessibilityAttributedString(for range: NSRange) -> NSAttributedString? { fatalError() }
    public func accessibilityAttributedUserInputLabels() -> [NSAttributedString]? { fatalError() }
    public func accessibilityCancelButton() -> Any? { fatalError() }
    public func accessibilityCell(forColumn column: Int, row: Int) -> Any? { fatalError() }
    public func accessibilityChildren() -> [Any]? { fatalError() }
    public func accessibilityChildrenInNavigationOrder() -> [NSAccessibilityElementProtocol]? { fatalError() }
    public func accessibilityClearButton() -> Any? { fatalError() }
    public func accessibilityCloseButton() -> Any? { fatalError() }
    public func accessibilityColumnCount() -> Int { fatalError() }
    public func accessibilityColumnHeaderUIElements() -> [Any]? { fatalError() }
    public func accessibilityColumnIndexRange() -> NSRange { fatalError() }
    public func accessibilityColumnTitles() -> [Any]? { fatalError() }
    public func accessibilityColumns() -> [Any]? { fatalError() }
    public func accessibilityContents() -> [Any]? { fatalError() }
    public func accessibilityCriticalValue() -> Any? { fatalError() }
    public func accessibilityCustomActions() -> [NSAccessibilityCustomAction]? { fatalError() }
    public func accessibilityCustomRotors() -> [NSAccessibilityCustomRotor] { fatalError() }
    public func accessibilityDecrementButton() -> Any? { fatalError() }
    public func accessibilityDefaultButton() -> Any? { fatalError() }
    public func accessibilityDisclosedByRow() -> Any? { fatalError() }
    public func accessibilityDisclosedRows() -> Any? { fatalError() }
    public func accessibilityDisclosureLevel() -> Int { fatalError() }
    public func accessibilityDocument() -> String? { fatalError() }
    public func accessibilityExtrasMenuBar() -> Any? { fatalError() }
    public func accessibilityFilename() -> String? { fatalError() }
    public func accessibilityFocusedWindow() -> Any? { fatalError() }
    public func accessibilityFrame() -> NSRect { fatalError() }
    public func accessibilityFrame(for range: NSRange) -> NSRect { fatalError() }
    public func accessibilityFullScreenButton() -> Any? { fatalError() }
    public func accessibilityGrowArea() -> Any? { fatalError() }
    public func accessibilityHandles() -> [Any]? { fatalError() }
    public func accessibilityHeader() -> Any? { fatalError() }
    public func accessibilityHelp() -> String? { fatalError() }
    public func accessibilityHorizontalScrollBar() -> Any? { fatalError() }
    public func accessibilityHorizontalUnitDescription() -> String? { fatalError() }
    public func accessibilityHorizontalUnits() -> NSAccessibilityUnits { fatalError() }
    public func accessibilityIdentifier() -> String? { fatalError() }
    public func accessibilityIncrementButton() -> Any? { fatalError() }
    public func accessibilityIndex() -> Int { fatalError() }
    public func accessibilityInsertionPointLineNumber() -> Int { fatalError() }
    public func accessibilityLabel() -> String? { fatalError() }
    public func accessibilityLabelUIElements() -> [Any]? { fatalError() }
    public func accessibilityLabelValue() -> Float { fatalError() }
    public func accessibilityLayoutPoint(forScreenPoint point: NSPoint) -> NSPoint { fatalError() }
    public func accessibilityLayoutSize(forScreenSize size: NSSize) -> NSSize { fatalError() }
    public func accessibilityLine(for index: Int) -> Int { fatalError() }
    public func accessibilityLinkedUIElements() -> [Any]? { fatalError() }
    public func accessibilityMainWindow() -> Any? { fatalError() }
    public func accessibilityMarkerGroupUIElement() -> Any? { fatalError() }
    public func accessibilityMarkerTypeDescription() -> String? { fatalError() }
    public func accessibilityMarkerUIElements() -> [Any]? { fatalError() }
    public func accessibilityMarkerValues() -> Any? { fatalError() }
    public func accessibilityMaxValue() -> Any? { fatalError() }
    public func accessibilityMenuBar() -> Any? { fatalError() }
    public func accessibilityMinValue() -> Any? { fatalError() }
    public func accessibilityMinimizeButton() -> Any? { fatalError() }
    public func accessibilityNextContents() -> [Any]? { fatalError() }
    public func accessibilityNumberOfCharacters() -> Int { fatalError() }
    public func accessibilityOrientation() -> NSAccessibilityOrientation { fatalError() }
    public func accessibilityOverflowButton() -> Any? { fatalError() }
    public func accessibilityParent() -> Any? { fatalError() }
    public func accessibilityPerformCancel() -> Bool { fatalError() }
    public func accessibilityPerformConfirm() -> Bool { fatalError() }
    public func accessibilityPerformDecrement() -> Bool { fatalError() }
    public func accessibilityPerformDelete() -> Bool { fatalError() }
    public func accessibilityPerformIncrement() -> Bool { fatalError() }
    public func accessibilityPerformPick() -> Bool { fatalError() }
    public func accessibilityPerformPress() -> Bool { fatalError() }
    public func accessibilityPerformRaise() -> Bool { fatalError() }
    public func accessibilityPerformShowAlternateUI() -> Bool { fatalError() }
    public func accessibilityPerformShowDefaultUI() -> Bool { fatalError() }
    public func accessibilityPerformShowMenu() -> Bool { fatalError() }
    public func accessibilityPlaceholderValue() -> String? { fatalError() }
    public func accessibilityPreviousContents() -> [Any]? { fatalError() }
    public func accessibilityProxy() -> Any? { fatalError() }
    public func accessibilityRTF(for range: NSRange) -> Data? { fatalError() }
    public func accessibilityRange(for index: Int) -> NSRange { fatalError() }
    public func accessibilityRange(forLine line: Int) -> NSRange { fatalError() }
    public func accessibilityRole() -> NSAccessibility.Role? { fatalError() }
    public func accessibilityRoleDescription() -> String? { fatalError() }
    public func accessibilityRowCount() -> Int { fatalError() }
    public func accessibilityRowHeaderUIElements() -> [Any]? { fatalError() }
    public func accessibilityRowIndexRange() -> NSRange { fatalError() }
    public func accessibilityRows() -> [Any]? { fatalError() }
    public func accessibilityRulerMarkerType() -> NSAccessibilityRulerMarkerType { fatalError() }
    public func accessibilityScreenPoint(forLayoutPoint point: NSPoint) -> NSPoint { fatalError() }
    public func accessibilityScreenSize(forLayoutSize size: NSSize) -> NSSize { fatalError() }
    public func accessibilitySearchButton() -> Any? { fatalError() }
    public func accessibilitySearchMenu() -> Any? { fatalError() }
    public func accessibilitySelectedCells() -> [Any]? { fatalError() }
    public func accessibilitySelectedChildren() -> [Any]? { fatalError() }
    public func accessibilitySelectedColumns() -> [Any]? { fatalError() }
    public func accessibilitySelectedRows() -> [Any]? { fatalError() }
    public func accessibilitySelectedText() -> String? { fatalError() }
    public func accessibilitySelectedTextRange() -> NSRange { fatalError() }
    public func accessibilitySelectedTextRanges() -> [NSValue]? { fatalError() }
    public func accessibilityServesAsTitleForUIElements() -> [Any]? { fatalError() }
    public func accessibilitySharedCharacterRange() -> NSRange { fatalError() }
    public func accessibilitySharedFocusElements() -> [Any]? { fatalError() }
    public func accessibilitySharedTextUIElements() -> [Any]? { fatalError() }
    public func accessibilityShownMenu() -> Any? { fatalError() }
    public func accessibilitySortDirection() -> NSAccessibilitySortDirection { fatalError() }
    public func accessibilitySplitters() -> [Any]? { fatalError() }
    public func accessibilityString(for range: NSRange) -> String? { fatalError() }
    public func accessibilityStyleRange(for index: Int) -> NSRange { fatalError() }
    public func accessibilitySubrole() -> NSAccessibility.Subrole? { fatalError() }
    public func accessibilityTabs() -> [Any]? { fatalError() }
    public func accessibilityTitle() -> String? { fatalError() }
    public func accessibilityTitleUIElement() -> Any? { fatalError() }
    public func accessibilityToolbarButton() -> Any? { fatalError() }
    public func accessibilityTopLevelUIElement() -> Any? { fatalError() }
    public func accessibilityURL() -> URL? { fatalError() }
    public func accessibilityUnitDescription() -> String? { fatalError() }
    public func accessibilityUnits() -> NSAccessibilityUnits { fatalError() }
    public func accessibilityUserInputLabels() -> [String]? { fatalError() }
    public func accessibilityValue() -> Any? { fatalError() }
    public func accessibilityValueDescription() -> String? { fatalError() }
    public func accessibilityVerticalScrollBar() -> Any? { fatalError() }
    public func accessibilityVerticalUnitDescription() -> String? { fatalError() }
    public func accessibilityVerticalUnits() -> NSAccessibilityUnits { fatalError() }
    public func accessibilityVisibleCells() -> [Any]? { fatalError() }
    public func accessibilityVisibleCharacterRange() -> NSRange { fatalError() }
    public func accessibilityVisibleChildren() -> [Any]? { fatalError() }
    public func accessibilityVisibleColumns() -> [Any]? { fatalError() }
    public func accessibilityVisibleRows() -> [Any]? { fatalError() }
    public func accessibilityWarningValue() -> Any? { fatalError() }
    public func accessibilityWindow() -> Any? { fatalError() }
    public func accessibilityWindows() -> [Any]? { fatalError() }
    public func accessibilityZoomButton() -> Any? { fatalError() }
    public func isAccessibilityAlternateUIVisible() -> Bool { fatalError() }
    public func isAccessibilityDisclosed() -> Bool { fatalError() }
    public func isAccessibilityEdited() -> Bool { fatalError() }
    public func isAccessibilityElement() -> Bool { fatalError() }
    public func isAccessibilityEnabled() -> Bool { fatalError() }
    public func isAccessibilityExpanded() -> Bool { fatalError() }
    public func isAccessibilityFocused() -> Bool { fatalError() }
    public func isAccessibilityFrontmost() -> Bool { fatalError() }
    public func isAccessibilityHidden() -> Bool { fatalError() }
    public func isAccessibilityMain() -> Bool { fatalError() }
    public func isAccessibilityMinimized() -> Bool { fatalError() }
    public func isAccessibilityModal() -> Bool { fatalError() }
    public func isAccessibilityOrderedByRow() -> Bool { fatalError() }
    public func isAccessibilityProtectedContent() -> Bool { fatalError() }
    public func isAccessibilityRequired() -> Bool { fatalError() }
    public func isAccessibilitySelected() -> Bool { fatalError() }
    public func isAccessibilitySelectorAllowed(_ selector: Selector) -> Bool { fatalError() }
    public func setAccessibilityActivationPoint(_ accessibilityActivationPoint: NSPoint) { fatalError() }
    public func setAccessibilityAllowedValues(_ accessibilityAllowedValues: [NSNumber]?) { fatalError() }
    public func setAccessibilityAlternateUIVisible(_ accessibilityAlternateUIVisible: Bool) { fatalError() }
    public func setAccessibilityApplicationFocusedUIElement(_ accessibilityApplicationFocusedUIElement: Any?) { fatalError() }
    public func setAccessibilityAttributedUserInputLabels(_ accessibilityAttributedUserInputLabels: [NSAttributedString]?) { fatalError() }
    public func setAccessibilityCancelButton(_ accessibilityCancelButton: Any?) { fatalError() }
    public func setAccessibilityChildren(_ accessibilityChildren: [Any]?) { fatalError() }
    public func setAccessibilityChildrenInNavigationOrder(_ accessibilityChildrenInNavigationOrder: [NSAccessibilityElementProtocol]?) { fatalError() }
    public func setAccessibilityClearButton(_ accessibilityClearButton: Any?) { fatalError() }
    public func setAccessibilityCloseButton(_ accessibilityCloseButton: Any?) { fatalError() }
    public func setAccessibilityColumnCount(_ accessibilityColumnCount: Int) { fatalError() }
    public func setAccessibilityColumnHeaderUIElements(_ accessibilityColumnHeaderUIElements: [Any]?) { fatalError() }
    public func setAccessibilityColumnIndexRange(_ accessibilityColumnIndexRange: NSRange) { fatalError() }
    public func setAccessibilityColumnTitles(_ accessibilityColumnTitles: [Any]?) { fatalError() }
    public func setAccessibilityColumns(_ accessibilityColumns: [Any]?) { fatalError() }
    public func setAccessibilityContents(_ accessibilityContents: [Any]?) { fatalError() }
    public func setAccessibilityCriticalValue(_ accessibilityCriticalValue: Any?) { fatalError() }
    public func setAccessibilityCustomActions(_ accessibilityCustomActions: [NSAccessibilityCustomAction]?) { fatalError() }
    public func setAccessibilityCustomRotors(_ accessibilityCustomRotors: [NSAccessibilityCustomRotor]) { fatalError() }
    public func setAccessibilityDecrementButton(_ accessibilityDecrementButton: Any?) { fatalError() }
    public func setAccessibilityDefaultButton(_ accessibilityDefaultButton: Any?) { fatalError() }
    public func setAccessibilityDisclosed(_ accessibilityDisclosed: Bool) { fatalError() }
    public func setAccessibilityDisclosedByRow(_ accessibilityDisclosedByRow: Any?) { fatalError() }
    public func setAccessibilityDisclosedRows(_ accessibilityDisclosedRows: Any?) { fatalError() }
    public func setAccessibilityDisclosureLevel(_ accessibilityDisclosureLevel: Int) { fatalError() }
    public func setAccessibilityDocument(_ accessibilityDocument: String?) { fatalError() }
    public func setAccessibilityEdited(_ accessibilityEdited: Bool) { fatalError() }
    public func setAccessibilityElement(_ accessibilityElement: Bool) { fatalError() }
    public func setAccessibilityEnabled(_ accessibilityEnabled: Bool) { fatalError() }
    public func setAccessibilityExpanded(_ accessibilityExpanded: Bool) { fatalError() }
    public func setAccessibilityExtrasMenuBar(_ accessibilityExtrasMenuBar: Any?) { fatalError() }
    public func setAccessibilityFilename(_ accessibilityFilename: String?) { fatalError() }
    public func setAccessibilityFocused(_ accessibilityFocused: Bool) { fatalError() }
    public func setAccessibilityFocusedWindow(_ accessibilityFocusedWindow: Any?) { fatalError() }
    public func setAccessibilityFrame(_ accessibilityFrame: NSRect) { fatalError() }
    public func setAccessibilityFrontmost(_ accessibilityFrontmost: Bool) { fatalError() }
    public func setAccessibilityFullScreenButton(_ accessibilityFullScreenButton: Any?) { fatalError() }
    public func setAccessibilityGrowArea(_ accessibilityGrowArea: Any?) { fatalError() }
    public func setAccessibilityHandles(_ accessibilityHandles: [Any]?) { fatalError() }
    public func setAccessibilityHeader(_ accessibilityHeader: Any?) { fatalError() }
    public func setAccessibilityHelp(_ accessibilityHelp: String?) { fatalError() }
    public func setAccessibilityHidden(_ accessibilityHidden: Bool) { fatalError() }
    public func setAccessibilityHorizontalScrollBar(_ accessibilityHorizontalScrollBar: Any?) { fatalError() }
    public func setAccessibilityHorizontalUnitDescription(_ accessibilityHorizontalUnitDescription: String?) { fatalError() }
    public func setAccessibilityHorizontalUnits(_ accessibilityHorizontalUnits: NSAccessibilityUnits) { fatalError() }
    public func setAccessibilityIdentifier(_ accessibilityIdentifier: String?) { fatalError() }
    public func setAccessibilityIncrementButton(_ accessibilityIncrementButton: Any?) { fatalError() }
    public func setAccessibilityIndex(_ accessibilityIndex: Int) { fatalError() }
    public func setAccessibilityInsertionPointLineNumber(_ accessibilityInsertionPointLineNumber: Int) { fatalError() }
    public func setAccessibilityLabel(_ accessibilityLabel: String?) { fatalError() }
    public func setAccessibilityLabelUIElements(_ accessibilityLabelUIElements: [Any]?) { fatalError() }
    public func setAccessibilityLabelValue(_ accessibilityLabelValue: Float) { fatalError() }
    public func setAccessibilityLinkedUIElements(_ accessibilityLinkedUIElements: [Any]?) { fatalError() }
    public func setAccessibilityMain(_ accessibilityMain: Bool) { fatalError() }
    public func setAccessibilityMainWindow(_ accessibilityMainWindow: Any?) { fatalError() }
    public func setAccessibilityMarkerGroupUIElement(_ accessibilityMarkerGroupUIElement: Any?) { fatalError() }
    public func setAccessibilityMarkerTypeDescription(_ accessibilityMarkerTypeDescription: String?) { fatalError() }
    public func setAccessibilityMarkerUIElements(_ accessibilityMarkerUIElements: [Any]?) { fatalError() }
    public func setAccessibilityMarkerValues(_ accessibilityMarkerValues: Any?) { fatalError() }
    public func setAccessibilityMaxValue(_ accessibilityMaxValue: Any?) { fatalError() }
    public func setAccessibilityMenuBar(_ accessibilityMenuBar: Any?) { fatalError() }
    public func setAccessibilityMinValue(_ accessibilityMinValue: Any?) { fatalError() }
    public func setAccessibilityMinimizeButton(_ accessibilityMinimizeButton: Any?) { fatalError() }
    public func setAccessibilityMinimized(_ accessibilityMinimized: Bool) { fatalError() }
    public func setAccessibilityModal(_ accessibilityModal: Bool) { fatalError() }
    public func setAccessibilityNextContents(_ accessibilityNextContents: [Any]?) { fatalError() }
    public func setAccessibilityNumberOfCharacters(_ accessibilityNumberOfCharacters: Int) { fatalError() }
    public func setAccessibilityOrderedByRow(_ accessibilityOrderedByRow: Bool) { fatalError() }
    public func setAccessibilityOrientation(_ accessibilityOrientation: NSAccessibilityOrientation) { fatalError() }
    public func setAccessibilityOverflowButton(_ accessibilityOverflowButton: Any?) { fatalError() }
    public func setAccessibilityParent(_ accessibilityParent: Any?) { fatalError() }
    public func setAccessibilityPlaceholderValue(_ accessibilityPlaceholderValue: String?) { fatalError() }
    public func setAccessibilityPreviousContents(_ accessibilityPreviousContents: [Any]?) { fatalError() }
    public func setAccessibilityProtectedContent(_ accessibilityProtectedContent: Bool) { fatalError() }
    public func setAccessibilityProxy(_ accessibilityProxy: Any?) { fatalError() }
    public func setAccessibilityRequired(_ accessibilityRequired: Bool) { fatalError() }
    public func setAccessibilityRole(_ accessibilityRole: NSAccessibility.Role?) { fatalError() }
    public func setAccessibilityRoleDescription(_ accessibilityRoleDescription: String?) { fatalError() }
    public func setAccessibilityRowCount(_ accessibilityRowCount: Int) { fatalError() }
    public func setAccessibilityRowHeaderUIElements(_ accessibilityRowHeaderUIElements: [Any]?) { fatalError() }
    public func setAccessibilityRowIndexRange(_ accessibilityRowIndexRange: NSRange) { fatalError() }
    public func setAccessibilityRows(_ accessibilityRows: [Any]?) { fatalError() }
    public func setAccessibilityRulerMarkerType(_ accessibilityRulerMarkerType: NSAccessibilityRulerMarkerType) { fatalError() }
    public func setAccessibilitySearchButton(_ accessibilitySearchButton: Any?) { fatalError() }
    public func setAccessibilitySearchMenu(_ accessibilitySearchMenu: Any?) { fatalError() }
    public func setAccessibilitySelected(_ accessibilitySelected: Bool) { fatalError() }
    public func setAccessibilitySelectedCells(_ accessibilitySelectedCells: [Any]?) { fatalError() }
    public func setAccessibilitySelectedChildren(_ accessibilitySelectedChildren: [Any]?) { fatalError() }
    public func setAccessibilitySelectedColumns(_ accessibilitySelectedColumns: [Any]?) { fatalError() }
    public func setAccessibilitySelectedRows(_ accessibilitySelectedRows: [Any]?) { fatalError() }
    public func setAccessibilitySelectedText(_ accessibilitySelectedText: String?) { fatalError() }
    public func setAccessibilitySelectedTextRange(_ accessibilitySelectedTextRange: NSRange) { fatalError() }
    public func setAccessibilitySelectedTextRanges(_ accessibilitySelectedTextRanges: [NSValue]?) { fatalError() }
    public func setAccessibilityServesAsTitleForUIElements(_ accessibilityServesAsTitleForUIElements: [Any]?) { fatalError() }
    public func setAccessibilitySharedCharacterRange(_ accessibilitySharedCharacterRange: NSRange) { fatalError() }
    public func setAccessibilitySharedFocusElements(_ accessibilitySharedFocusElements: [Any]?) { fatalError() }
    public func setAccessibilitySharedTextUIElements(_ accessibilitySharedTextUIElements: [Any]?) { fatalError() }
    public func setAccessibilityShownMenu(_ accessibilityShownMenu: Any?) { fatalError() }
    public func setAccessibilitySortDirection(_ accessibilitySortDirection: NSAccessibilitySortDirection) { fatalError() }
    public func setAccessibilitySplitters(_ accessibilitySplitters: [Any]?) { fatalError() }
    public func setAccessibilitySubrole(_ accessibilitySubrole: NSAccessibility.Subrole?) { fatalError() }
    public func setAccessibilityTabs(_ accessibilityTabs: [Any]?) { fatalError() }
    public func setAccessibilityTitle(_ accessibilityTitle: String?) { fatalError() }
    public func setAccessibilityTitleUIElement(_ accessibilityTitleUIElement: Any?) { fatalError() }
    public func setAccessibilityToolbarButton(_ accessibilityToolbarButton: Any?) { fatalError() }
    public func setAccessibilityTopLevelUIElement(_ accessibilityTopLevelUIElement: Any?) { fatalError() }
    public func setAccessibilityURL(_ accessibilityURL: URL?) { fatalError() }
    public func setAccessibilityUnitDescription(_ accessibilityUnitDescription: String?) { fatalError() }
    public func setAccessibilityUnits(_ accessibilityUnits: NSAccessibilityUnits) { fatalError() }
    public func setAccessibilityUserInputLabels(_ accessibilityUserInputLabels: [String]?) { fatalError() }
    public func setAccessibilityValue(_ accessibilityValue: Any?) { fatalError() }
    public func setAccessibilityValueDescription(_ accessibilityValueDescription: String?) { fatalError() }
    public func setAccessibilityVerticalScrollBar(_ accessibilityVerticalScrollBar: Any?) { fatalError() }
    public func setAccessibilityVerticalUnitDescription(_ accessibilityVerticalUnitDescription: String?) { fatalError() }
    public func setAccessibilityVerticalUnits(_ accessibilityVerticalUnits: NSAccessibilityUnits) { fatalError() }
    public func setAccessibilityVisibleCells(_ accessibilityVisibleCells: [Any]?) { fatalError() }
    public func setAccessibilityVisibleCharacterRange(_ accessibilityVisibleCharacterRange: NSRange) { fatalError() }
    public func setAccessibilityVisibleChildren(_ accessibilityVisibleChildren: [Any]?) { fatalError() }
    public func setAccessibilityVisibleColumns(_ accessibilityVisibleColumns: [Any]?) { fatalError() }
    public func setAccessibilityVisibleRows(_ accessibilityVisibleRows: [Any]?) { fatalError() }
    public func setAccessibilityWarningValue(_ accessibilityWarningValue: Any?) { fatalError() }
    public func setAccessibilityWindow(_ accessibilityWindow: Any?) { fatalError() }
    public func setAccessibilityWindows(_ accessibilityWindows: [Any]?) { fatalError() }
    public func setAccessibilityZoomButton(_ accessibilityZoomButton: Any?) { fatalError() }
}

public protocol NSAccessibilityRadioButton: NSAccessibilityButton {
    func accessibilityValue() -> NSNumber?
}
public extension NSAccessibilityRadioButton {
    public func accessibilityValue() -> NSNumber? { fatalError() }
}

public protocol NSAccessibilityRow: NSAccessibilityGroup {
    func accessibilityDisclosureLevel() -> Int
    func accessibilityIndex() -> Int
}
public extension NSAccessibilityRow {
    public func accessibilityDisclosureLevel() -> Int { fatalError() }
    public func accessibilityIndex() -> Int { fatalError() }
}

public enum NSAccessibilityRulerMarkerType: Int, Hashable {
    case indentFirstLine
    case indentHead
    case indentTail
    case tabStopCenter
    case tabStopDecimal
    case tabStopLeft
    case tabStopRight
    case unknown
}

public protocol NSAccessibilitySlider: NSAccessibilityElementProtocol {
    func accessibilityLabel() -> String?
    func accessibilityPerformDecrement() -> Bool
    func accessibilityPerformIncrement() -> Bool
    func accessibilityValue() -> Any?
}
public extension NSAccessibilitySlider {
    public func accessibilityLabel() -> String? { fatalError() }
    public func accessibilityPerformDecrement() -> Bool { fatalError() }
    public func accessibilityPerformIncrement() -> Bool { fatalError() }
    public func accessibilityValue() -> Any? { fatalError() }
}

public enum NSAccessibilitySortDirection: Int, Hashable {
    case ascending
    case descending
    case unknown
}

public protocol NSAccessibilityStaticText: NSAccessibilityElementProtocol {
    func accessibilityAttributedString(for range: NSRange) -> NSAttributedString?
    func accessibilityValue() -> String?
    func accessibilityVisibleCharacterRange() -> NSRange
}
public extension NSAccessibilityStaticText {
    public func accessibilityAttributedString(for range: NSRange) -> NSAttributedString? { fatalError() }
    public func accessibilityValue() -> String? { fatalError() }
    public func accessibilityVisibleCharacterRange() -> NSRange { fatalError() }
}

public protocol NSAccessibilityStepper: NSAccessibilityElementProtocol {
    func accessibilityLabel() -> String?
    func accessibilityPerformDecrement() -> Bool
    func accessibilityPerformIncrement() -> Bool
    func accessibilityValue() -> Any?
}
public extension NSAccessibilityStepper {
    public func accessibilityLabel() -> String? { fatalError() }
    public func accessibilityPerformDecrement() -> Bool { fatalError() }
    public func accessibilityPerformIncrement() -> Bool { fatalError() }
    public func accessibilityValue() -> Any? { fatalError() }
}

public protocol NSAccessibilitySwitch: NSAccessibilityButton {
    func accessibilityPerformDecrement() -> Bool
    func accessibilityPerformIncrement() -> Bool
    func accessibilityValue() -> String?
}
public extension NSAccessibilitySwitch {
    public func accessibilityPerformDecrement() -> Bool { fatalError() }
    public func accessibilityPerformIncrement() -> Bool { fatalError() }
    public func accessibilityValue() -> String? { fatalError() }
}

public protocol NSAccessibilityTable: NSAccessibilityGroup {
    func accessibilityColumnHeaderUIElements() -> [Any]?
    func accessibilityColumns() -> [Any]?
    func accessibilityHeaderGroup() -> String?
    func accessibilityLabel() -> String?
    func accessibilityRowHeaderUIElements() -> [Any]?
    func accessibilityRows() -> [NSAccessibilityRow]?
    func accessibilitySelectedCells() -> [Any]?
    func accessibilitySelectedColumns() -> [Any]?
    func accessibilitySelectedRows() -> [NSAccessibilityRow]?
    func accessibilityVisibleCells() -> [Any]?
    func accessibilityVisibleColumns() -> [Any]?
    func accessibilityVisibleRows() -> [NSAccessibilityRow]?
    func setAccessibilitySelectedRows(_ selectedRows: [NSAccessibilityRow])
}
public extension NSAccessibilityTable {
    public func accessibilityColumnHeaderUIElements() -> [Any]? { fatalError() }
    public func accessibilityColumns() -> [Any]? { fatalError() }
    public func accessibilityHeaderGroup() -> String? { fatalError() }
    public func accessibilityLabel() -> String? { fatalError() }
    public func accessibilityRowHeaderUIElements() -> [Any]? { fatalError() }
    public func accessibilityRows() -> [NSAccessibilityRow]? { fatalError() }
    public func accessibilitySelectedCells() -> [Any]? { fatalError() }
    public func accessibilitySelectedColumns() -> [Any]? { fatalError() }
    public func accessibilitySelectedRows() -> [NSAccessibilityRow]? { fatalError() }
    public func accessibilityVisibleCells() -> [Any]? { fatalError() }
    public func accessibilityVisibleColumns() -> [Any]? { fatalError() }
    public func accessibilityVisibleRows() -> [NSAccessibilityRow]? { fatalError() }
    public func setAccessibilitySelectedRows(_ selectedRows: [NSAccessibilityRow]) { fatalError() }
}

public enum NSAccessibilityUnits: Int, Hashable {
    case centimeters
    case inches
    case picas
    case points
    case unknown
}

@objc(NSActionCell) open class NSActionCell: NSCell {
}

@objc(NSAdaptiveImageGlyph) open class NSAdaptiveImageGlyph: NSObject {
}

public protocol NSAlertDelegate: NSObjectProtocol {
    func alertShowHelp(_ alert: NSAlert) -> Bool
}
public extension NSAlertDelegate {
    public func alertShowHelp(_ alert: NSAlert) -> Bool { fatalError() }
}

@objc(NSAlignmentFeedbackFilter) open class NSAlignmentFeedbackFilter: NSObject {
}

public protocol NSAlignmentFeedbackToken: NSObjectProtocol {
}

public protocol NSAnimatablePropertyContainer {
    func animation(forKey key: NSAnimatablePropertyKey) -> Any?
    var animations: [NSAnimatablePropertyKey : Any] { get set }
    func animator() -> Self
    static func defaultAnimation(forKey key: NSAnimatablePropertyKey) -> Any?
}
public extension NSAnimatablePropertyContainer {
    public func animation(forKey key: NSAnimatablePropertyKey) -> Any? { fatalError() }
    public var animations: [NSAnimatablePropertyKey : Any] { get { fatalError() } set { fatalError() } }
    public func animator() -> Self { fatalError() }
    public static func defaultAnimation(forKey key: NSAnimatablePropertyKey) -> Any? { fatalError() }
}

public typealias NSAnimatablePropertyKey = String

@objc(NSAnimation) open class NSAnimation: NSObject {
}

@objc(NSAnimationContext) open class NSAnimationContext: NSObject {
}

public protocol NSAnimationDelegate: NSObjectProtocol {
    func animation(_ animation: NSAnimation, didReachProgressMark progress: NSAnimation.Progress)
    func animation(_ animation: NSAnimation, valueForProgress progress: NSAnimation.Progress) -> Float
    func animationDidEnd(_ animation: NSAnimation)
    func animationDidStop(_ animation: NSAnimation)
    func animationShouldStart(_ animation: NSAnimation) -> Bool
}
public extension NSAnimationDelegate {
    public func animation(_ animation: NSAnimation, didReachProgressMark progress: NSAnimation.Progress) { fatalError() }
    public func animation(_ animation: NSAnimation, valueForProgress progress: NSAnimation.Progress) -> Float { fatalError() }
    public func animationDidEnd(_ animation: NSAnimation) { fatalError() }
    public func animationDidStop(_ animation: NSAnimation) { fatalError() }
    public func animationShouldStart(_ animation: NSAnimation) -> Bool { fatalError() }
}

public enum NSAnimationEffect: UInt, Hashable {
    case disappearingItemDefault
    case poof
}

public struct NSAppKitVersion: RawRepresentable, Hashable, Comparable {
    public let rawValue: Double
    public init(rawValue: Double) { self.rawValue = rawValue }
    public init(_ rawValue: Double) { self.rawValue = rawValue }
    public static func < (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

@objc(NSAppearance) open class NSAppearance: NSObject {
}

public protocol NSAppearanceCustomization: NSObjectProtocol {
    var appearance: NSAppearance? { get set }
    var effectiveAppearance: NSAppearance { get }
}
public extension NSAppearanceCustomization {
    public var appearance: NSAppearance? { get { fatalError() } set { fatalError() } }
    public var effectiveAppearance: NSAppearance { get { fatalError() } }
}

@objc(NSArrayController) open class NSArrayController: NSObjectController {
}

public struct NSBindingInfoKey: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
}

public struct NSBindingName: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public init(_ rawValue: String) { self.rawValue = rawValue }
}

public struct NSBindingOption: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
}

@objc(NSBindingSelectionMarker) open class NSBindingSelectionMarker: NSObject {
}

public enum NSBorderType: UInt, Hashable {
    case bezelBorder
    case grooveBorder
    case lineBorder
    case noBorder
}

@objc(NSBox) open class NSBox: NSView {
}

@objc(NSBrowser) open class NSBrowser: NSControl {
}

@objc(NSBrowserCell) open class NSBrowserCell: NSCell {
}

public protocol NSBrowserDelegate: NSObjectProtocol {
    func browser(_ browser: NSBrowser, acceptDrop info: NSDraggingInfo, atRow row: Int, column: Int, dropOperation: NSBrowser.DropOperation) -> Bool
    func browser(_ browser: NSBrowser, canDragRowsWith rowIndexes: IndexSet, inColumn column: Int, with event: NSEvent) -> Bool
    func browser(_ browser: NSBrowser, child index: Int, ofItem item: Any?) -> Any
    func browser(_ sender: NSBrowser, createRowsForColumn column: Int, in matrix: NSMatrix)
    func browser(_ browser: NSBrowser, didChangeLastColumn oldLastColumn: Int, toColumn column: Int)
    func browser(_ browser: NSBrowser, draggingImageForRowsWith rowIndexes: IndexSet, inColumn column: Int, with event: NSEvent, offset dragImageOffset: NSPointPointer) -> NSImage?
    func browser(_ browser: NSBrowser, headerViewControllerForItem item: Any?) -> NSViewController?
    func browser(_ browser: NSBrowser, heightOfRow row: Int, inColumn columnIndex: Int) -> CGFloat
    func browser(_ sender: NSBrowser, isColumnValid column: Int) -> Bool
    func browser(_ browser: NSBrowser, isLeafItem item: Any?) -> Bool
    func browser(_ browser: NSBrowser, namesOfPromisedFilesDroppedAtDestination dropDestination: URL, forDraggedRowsWith rowIndexes: IndexSet, inColumn column: Int) -> [String]
    func browser(_ browser: NSBrowser, nextTypeSelectMatchFromRow startRow: Int, toRow endRow: Int, inColumn column: Int, for searchString: String?) -> Int
    func browser(_ browser: NSBrowser, numberOfChildrenOfItem item: Any?) -> Int
    func browser(_ sender: NSBrowser, numberOfRowsInColumn column: Int) -> Int
    func browser(_ browser: NSBrowser, objectValueForItem item: Any?) -> Any?
    func browser(_ browser: NSBrowser, previewViewControllerForLeafItem item: Any) -> NSViewController?
    func browser(_ sender: NSBrowser, selectCellWith title: String, inColumn column: Int) -> Bool
    func browser(_ sender: NSBrowser, selectRow row: Int, inColumn column: Int) -> Bool
    func browser(_ browser: NSBrowser, selectionIndexesForProposedSelection proposedSelectionIndexes: IndexSet, inColumn column: Int) -> IndexSet
    func browser(_ browser: NSBrowser, setObjectValue object: Any?, forItem item: Any?)
    func browser(_ browser: NSBrowser, shouldEditItem item: Any?) -> Bool
    func browser(_ browser: NSBrowser, shouldShowCellExpansionForRow row: Int, column: Int) -> Bool
    func browser(_ browser: NSBrowser, shouldSizeColumn columnIndex: Int, forUserResize: Bool, toWidth suggestedWidth: CGFloat) -> CGFloat
    func browser(_ browser: NSBrowser, shouldTypeSelectFor event: NSEvent, withCurrentSearch searchString: String?) -> Bool
    func browser(_ browser: NSBrowser, sizeToFitWidthOfColumn columnIndex: Int) -> CGFloat
    func browser(_ sender: NSBrowser, titleOfColumn column: Int) -> String?
    func browser(_ browser: NSBrowser, typeSelectStringForRow row: Int, inColumn column: Int) -> String?
    func browser(_ browser: NSBrowser, validateDrop info: NSDraggingInfo, proposedRow row: UnsafeMutablePointer<Int>, column: UnsafeMutablePointer<Int>, dropOperation: UnsafeMutablePointer<NSBrowser.DropOperation>) -> NSDragOperation
    func browser(_ sender: NSBrowser, willDisplayCell cell: Any, atRow row: Int, column: Int)
    func browser(_ browser: NSBrowser, writeRowsWith rowIndexes: IndexSet, inColumn column: Int, to pasteboard: NSPasteboard) -> Bool
    func browserColumnConfigurationDidChange(_ notification: Notification)
    func browserDidScroll(_ sender: NSBrowser)
    func browserWillScroll(_ sender: NSBrowser)
    func rootItem(for browser: NSBrowser) -> Any?
}
public extension NSBrowserDelegate {
    public func browser(_ browser: NSBrowser, acceptDrop info: NSDraggingInfo, atRow row: Int, column: Int, dropOperation: NSBrowser.DropOperation) -> Bool { fatalError() }
    public func browser(_ browser: NSBrowser, canDragRowsWith rowIndexes: IndexSet, inColumn column: Int, with event: NSEvent) -> Bool { fatalError() }
    public func browser(_ browser: NSBrowser, child index: Int, ofItem item: Any?) -> Any { fatalError() }
    public func browser(_ sender: NSBrowser, createRowsForColumn column: Int, in matrix: NSMatrix) { fatalError() }
    public func browser(_ browser: NSBrowser, didChangeLastColumn oldLastColumn: Int, toColumn column: Int) { fatalError() }
    public func browser(_ browser: NSBrowser, draggingImageForRowsWith rowIndexes: IndexSet, inColumn column: Int, with event: NSEvent, offset dragImageOffset: NSPointPointer) -> NSImage? { fatalError() }
    public func browser(_ browser: NSBrowser, headerViewControllerForItem item: Any?) -> NSViewController? { fatalError() }
    public func browser(_ browser: NSBrowser, heightOfRow row: Int, inColumn columnIndex: Int) -> CGFloat { fatalError() }
    public func browser(_ sender: NSBrowser, isColumnValid column: Int) -> Bool { fatalError() }
    public func browser(_ browser: NSBrowser, isLeafItem item: Any?) -> Bool { fatalError() }
    public func browser(_ browser: NSBrowser, namesOfPromisedFilesDroppedAtDestination dropDestination: URL, forDraggedRowsWith rowIndexes: IndexSet, inColumn column: Int) -> [String] { fatalError() }
    public func browser(_ browser: NSBrowser, nextTypeSelectMatchFromRow startRow: Int, toRow endRow: Int, inColumn column: Int, for searchString: String?) -> Int { fatalError() }
    public func browser(_ browser: NSBrowser, numberOfChildrenOfItem item: Any?) -> Int { fatalError() }
    public func browser(_ sender: NSBrowser, numberOfRowsInColumn column: Int) -> Int { fatalError() }
    public func browser(_ browser: NSBrowser, objectValueForItem item: Any?) -> Any? { fatalError() }
    public func browser(_ browser: NSBrowser, previewViewControllerForLeafItem item: Any) -> NSViewController? { fatalError() }
    public func browser(_ sender: NSBrowser, selectCellWith title: String, inColumn column: Int) -> Bool { fatalError() }
    public func browser(_ sender: NSBrowser, selectRow row: Int, inColumn column: Int) -> Bool { fatalError() }
    public func browser(_ browser: NSBrowser, selectionIndexesForProposedSelection proposedSelectionIndexes: IndexSet, inColumn column: Int) -> IndexSet { fatalError() }
    public func browser(_ browser: NSBrowser, setObjectValue object: Any?, forItem item: Any?) { fatalError() }
    public func browser(_ browser: NSBrowser, shouldEditItem item: Any?) -> Bool { fatalError() }
    public func browser(_ browser: NSBrowser, shouldShowCellExpansionForRow row: Int, column: Int) -> Bool { fatalError() }
    public func browser(_ browser: NSBrowser, shouldSizeColumn columnIndex: Int, forUserResize: Bool, toWidth suggestedWidth: CGFloat) -> CGFloat { fatalError() }
    public func browser(_ browser: NSBrowser, shouldTypeSelectFor event: NSEvent, withCurrentSearch searchString: String?) -> Bool { fatalError() }
    public func browser(_ browser: NSBrowser, sizeToFitWidthOfColumn columnIndex: Int) -> CGFloat { fatalError() }
    public func browser(_ sender: NSBrowser, titleOfColumn column: Int) -> String? { fatalError() }
    public func browser(_ browser: NSBrowser, typeSelectStringForRow row: Int, inColumn column: Int) -> String? { fatalError() }
    public func browser(_ browser: NSBrowser, validateDrop info: NSDraggingInfo, proposedRow row: UnsafeMutablePointer<Int>, column: UnsafeMutablePointer<Int>, dropOperation: UnsafeMutablePointer<NSBrowser.DropOperation>) -> NSDragOperation { fatalError() }
    public func browser(_ sender: NSBrowser, willDisplayCell cell: Any, atRow row: Int, column: Int) { fatalError() }
    public func browser(_ browser: NSBrowser, writeRowsWith rowIndexes: IndexSet, inColumn column: Int, to pasteboard: NSPasteboard) -> Bool { fatalError() }
    public func browserColumnConfigurationDidChange(_ notification: Notification) { fatalError() }
    public func browserDidScroll(_ sender: NSBrowser) { fatalError() }
    public func browserWillScroll(_ sender: NSBrowser) { fatalError() }
    public func rootItem(for browser: NSBrowser) -> Any? { fatalError() }
}

@objc(NSButtonCell) open class NSButtonCell: NSActionCell {
}

@objc(NSButtonTouchBarItem) open class NSButtonTouchBarItem: NSTouchBarItem {
}

@objc(NSCIImageRep) open class NSCIImageRep: NSImageRep {
}

open class NSCandidateListTouchBarItem<CandidateType>: NSObject where CandidateType : AnyObject {
}

public protocol NSCandidateListTouchBarItemDelegate: NSObjectProtocol {
    func candidateListTouchBarItem(_ anItem: NSCandidateListTouchBarItem<AnyObject>, beginSelectingCandidateAt index: Int)
    func candidateListTouchBarItem(_ anItem: NSCandidateListTouchBarItem<AnyObject>, changeSelectionFromCandidateAt previousIndex: Int, to index: Int)
    func candidateListTouchBarItem(_ anItem: NSCandidateListTouchBarItem<AnyObject>, changedCandidateListVisibility isVisible: Bool)
    func candidateListTouchBarItem(_ anItem: NSCandidateListTouchBarItem<AnyObject>, endSelectingCandidateAt index: Int)
}
public extension NSCandidateListTouchBarItemDelegate {
    public func candidateListTouchBarItem(_ anItem: NSCandidateListTouchBarItem<AnyObject>, beginSelectingCandidateAt index: Int) { fatalError() }
    public func candidateListTouchBarItem(_ anItem: NSCandidateListTouchBarItem<AnyObject>, changeSelectionFromCandidateAt previousIndex: Int, to index: Int) { fatalError() }
    public func candidateListTouchBarItem(_ anItem: NSCandidateListTouchBarItem<AnyObject>, changedCandidateListVisibility isVisible: Bool) { fatalError() }
    public func candidateListTouchBarItem(_ anItem: NSCandidateListTouchBarItem<AnyObject>, endSelectingCandidateAt index: Int) { fatalError() }
}

@objc(NSCell) open class NSCell: NSObject {
}

public protocol NSChangeSpelling {
    func changeSpelling(_ sender: Any?)
}
public extension NSChangeSpelling {
    public func changeSpelling(_ sender: Any?) { fatalError() }
}

public enum NSCharacterCollection: UInt, Hashable {
    case adobeCNS1CharacterCollection
    case adobeGB1CharacterCollection
    case adobeJapan1CharacterCollection
    case adobeJapan2CharacterCollection
    case adobeKorea1CharacterCollection
    case identityMappingCharacterCollection
}

@objc(NSClickGestureRecognizer) open class NSClickGestureRecognizer: NSGestureRecognizer {
}

public protocol NSCloudSharingServiceDelegate: NSSharingServiceDelegate {
    func options(for cloudKitSharingService: NSSharingService, share provider: NSItemProvider) -> NSSharingService.CloudKitOptions
    func sharingService(_ sharingService: NSSharingService, didCompleteForItems items: [Any], error: (any Error)?)
    func sharingService(_ sharingService: NSSharingService, didSave share: CKShare)
    func sharingService(_ sharingService: NSSharingService, didStopSharing share: CKShare)
}
public extension NSCloudSharingServiceDelegate {
    public func options(for cloudKitSharingService: NSSharingService, share provider: NSItemProvider) -> NSSharingService.CloudKitOptions { fatalError() }
    public func sharingService(_ sharingService: NSSharingService, didCompleteForItems items: [Any], error: (any Error)?) { fatalError() }
    public func sharingService(_ sharingService: NSSharingService, didSave share: CKShare) { fatalError() }
    public func sharingService(_ sharingService: NSSharingService, didStopSharing share: CKShare) { fatalError() }
}

public protocol NSCloudSharingValidation: NSObjectProtocol {
    func cloudShare(for item: NSValidatedUserInterfaceItem) -> CKShare?
}
public extension NSCloudSharingValidation {
    public func cloudShare(for item: NSValidatedUserInterfaceItem) -> CKShare? { fatalError() }
}

public enum NSCollectionElementCategory: Int, Hashable {
    case decorationView
    case interItemGap
    case item
    case supplementaryView
}

@objc(NSCollectionLayoutAnchor) open class NSCollectionLayoutAnchor: NSObject {
}

@objc(NSCollectionLayoutBoundarySupplementaryItem) open class NSCollectionLayoutBoundarySupplementaryItem: NSCollectionLayoutSupplementaryItem {
}

public protocol NSCollectionLayoutContainer: NSObjectProtocol {
    var contentInsets: NSDirectionalEdgeInsets { get }
    var contentSize: NSSize { get }
    var effectiveContentInsets: NSDirectionalEdgeInsets { get }
    var effectiveContentSize: NSSize { get }
}
public extension NSCollectionLayoutContainer {
    public var contentInsets: NSDirectionalEdgeInsets { get { fatalError() } }
    public var contentSize: NSSize { get { fatalError() } }
    public var effectiveContentInsets: NSDirectionalEdgeInsets { get { fatalError() } }
    public var effectiveContentSize: NSSize { get { fatalError() } }
}

@objc(NSCollectionLayoutDecorationItem) open class NSCollectionLayoutDecorationItem: NSCollectionLayoutItem {
}

@objc(NSCollectionLayoutDimension) open class NSCollectionLayoutDimension: NSObject {
}

@objc(NSCollectionLayoutEdgeSpacing) open class NSCollectionLayoutEdgeSpacing: NSObject {
}

public protocol NSCollectionLayoutEnvironment: NSObjectProtocol {
    var container: NSCollectionLayoutContainer { get }
}
public extension NSCollectionLayoutEnvironment {
    public var container: NSCollectionLayoutContainer { get { fatalError() } }
}

@objc(NSCollectionLayoutGroup) open class NSCollectionLayoutGroup: NSCollectionLayoutItem {
}

@objc(NSCollectionLayoutGroupCustomItem) open class NSCollectionLayoutGroupCustomItem: NSObject {
}

public typealias NSCollectionLayoutGroupCustomItemProvider = (any NSCollectionLayoutEnvironment) -> [NSCollectionLayoutGroupCustomItem]

@objc(NSCollectionLayoutItem) open class NSCollectionLayoutItem: NSObject {
}

@objc(NSCollectionLayoutSection) open class NSCollectionLayoutSection: NSObject {
}

public enum NSCollectionLayoutSectionOrthogonalScrollingBehavior: Int, Hashable {
    case continuous
    case continuousGroupLeadingBoundary
    case groupPaging
    case groupPagingCentered
    case none
    case paging
}

public typealias NSCollectionLayoutSectionVisibleItemsInvalidationHandler = ([any NSCollectionLayoutVisibleItem], NSPoint, any NSCollectionLayoutEnvironment) -> Void

@objc(NSCollectionLayoutSize) open class NSCollectionLayoutSize: NSObject {
}

@objc(NSCollectionLayoutSpacing) open class NSCollectionLayoutSpacing: NSObject {
}

@objc(NSCollectionLayoutSupplementaryItem) open class NSCollectionLayoutSupplementaryItem: NSCollectionLayoutItem {
}

public protocol NSCollectionLayoutVisibleItem: NSObjectProtocol {
    var alpha: CGFloat { get set }
    var bounds: NSRect { get }
    var center: NSPoint { get set }
    var frame: NSRect { get }
    var indexPath: IndexPath { get }
    var isHidden: Bool { get set }
    var name: String { get }
    var representedElementCategory: NSCollectionElementCategory { get }
    var representedElementKind: String? { get }
    var zIndex: Int { get set }
}
public extension NSCollectionLayoutVisibleItem {
    public var alpha: CGFloat { get { fatalError() } set { fatalError() } }
    public var bounds: NSRect { get { fatalError() } }
    public var center: NSPoint { get { fatalError() } set { fatalError() } }
    public var frame: NSRect { get { fatalError() } }
    public var indexPath: IndexPath { get { fatalError() } }
    public var isHidden: Bool { get { fatalError() } set { fatalError() } }
    public var name: String { get { fatalError() } }
    public var representedElementCategory: NSCollectionElementCategory { get { fatalError() } }
    public var representedElementKind: String? { get { fatalError() } }
    public var zIndex: Int { get { fatalError() } set { fatalError() } }
}

@objc(NSCollectionViewCompositionalLayout) open class NSCollectionViewCompositionalLayout: NSCollectionViewLayout {
}

@objc(NSCollectionViewCompositionalLayoutConfiguration) open class NSCollectionViewCompositionalLayoutConfiguration: NSObject {
}

public typealias NSCollectionViewCompositionalLayoutSectionProvider = (Int, any NSCollectionLayoutEnvironment) -> NSCollectionLayoutSection?

public protocol NSCollectionViewDelegateFlowLayout: NSCollectionViewDelegate {
    func collectionView(_ collectionView: NSCollectionView, layout collectionViewLayout: NSCollectionViewLayout, insetForSectionAt section: Int) -> NSEdgeInsets
    func collectionView(_ collectionView: NSCollectionView, layout collectionViewLayout: NSCollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat
    func collectionView(_ collectionView: NSCollectionView, layout collectionViewLayout: NSCollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat
    func collectionView(_ collectionView: NSCollectionView, layout collectionViewLayout: NSCollectionViewLayout, referenceSizeForFooterInSection section: Int) -> NSSize
    func collectionView(_ collectionView: NSCollectionView, layout collectionViewLayout: NSCollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> NSSize
    func collectionView(_ collectionView: NSCollectionView, layout collectionViewLayout: NSCollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> NSSize
}
public extension NSCollectionViewDelegateFlowLayout {
    public func collectionView(_ collectionView: NSCollectionView, layout collectionViewLayout: NSCollectionViewLayout, insetForSectionAt section: Int) -> NSEdgeInsets { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, layout collectionViewLayout: NSCollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, layout collectionViewLayout: NSCollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, layout collectionViewLayout: NSCollectionViewLayout, referenceSizeForFooterInSection section: Int) -> NSSize { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, layout collectionViewLayout: NSCollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> NSSize { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, layout collectionViewLayout: NSCollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> NSSize { fatalError() }
}

open class NSCollectionViewDiffableDataSource<SectionIdentifierType, ItemIdentifierType>: NSObject where SectionIdentifierType : Hashable, ItemIdentifierType : Hashable {
}

@objc(NSCollectionViewDiffableDataSourceReference) open class NSCollectionViewDiffableDataSourceReference: NSObject {
}

public typealias NSCollectionViewDiffableDataSourceReferenceItemProvider = (NSCollectionView, IndexPath, Any) -> NSCollectionViewItem?

public typealias NSCollectionViewDiffableDataSourceReferenceSupplementaryViewProvider = (NSCollectionView, String, IndexPath) -> NSView?

public protocol NSCollectionViewElement: NSUserInterfaceItemIdentification, NSObjectProtocol {
    func apply(_ layoutAttributes: NSCollectionViewLayoutAttributes)
    func didTransition(from oldLayout: NSCollectionViewLayout, to newLayout: NSCollectionViewLayout)
    func preferredLayoutAttributesFitting(_ layoutAttributes: NSCollectionViewLayoutAttributes) -> NSCollectionViewLayoutAttributes
    func prepareForReuse()
    func willTransition(from oldLayout: NSCollectionViewLayout, to newLayout: NSCollectionViewLayout)
}
public extension NSCollectionViewElement {
    public func apply(_ layoutAttributes: NSCollectionViewLayoutAttributes) { fatalError() }
    public func didTransition(from oldLayout: NSCollectionViewLayout, to newLayout: NSCollectionViewLayout) { fatalError() }
    public func preferredLayoutAttributesFitting(_ layoutAttributes: NSCollectionViewLayoutAttributes) -> NSCollectionViewLayoutAttributes { fatalError() }
    public func prepareForReuse() { fatalError() }
    public func willTransition(from oldLayout: NSCollectionViewLayout, to newLayout: NSCollectionViewLayout) { fatalError() }
}

@objc(NSCollectionViewFlowLayout) open class NSCollectionViewFlowLayout: NSCollectionViewLayout {
}

@objc(NSCollectionViewFlowLayoutInvalidationContext) open class NSCollectionViewFlowLayoutInvalidationContext: NSCollectionViewLayoutInvalidationContext {
}

@objc(NSCollectionViewGridLayout) open class NSCollectionViewGridLayout: NSCollectionViewLayout {
}

@objc(NSCollectionViewLayout) open class NSCollectionViewLayout: NSObject {
}

@objc(NSCollectionViewLayoutAttributes) open class NSCollectionViewLayoutAttributes: NSObject {
}

@objc(NSCollectionViewLayoutInvalidationContext) open class NSCollectionViewLayoutInvalidationContext: NSObject {
}

public protocol NSCollectionViewPrefetching: NSObjectProtocol {
    func collectionView(_ collectionView: NSCollectionView, cancelPrefetchingForItemsAt indexPaths: [IndexPath])
    func collectionView(_ collectionView: NSCollectionView, prefetchItemsAt indexPaths: [IndexPath])
}
public extension NSCollectionViewPrefetching {
    public func collectionView(_ collectionView: NSCollectionView, cancelPrefetchingForItemsAt indexPaths: [IndexPath]) { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, prefetchItemsAt indexPaths: [IndexPath]) { fatalError() }
}

public protocol NSCollectionViewSectionHeaderView: NSCollectionViewElement {
    var sectionCollapseButton: NSButton? { get set }
}
public extension NSCollectionViewSectionHeaderView {
    public var sectionCollapseButton: NSButton? { get { fatalError() } set { fatalError() } }
}

@objc(NSCollectionViewTransitionLayout) open class NSCollectionViewTransitionLayout: NSCollectionViewLayout {
}

@objc(NSCollectionViewUpdateItem) open class NSCollectionViewUpdateItem: NSObject {
}

public protocol NSColorChanging: NSObjectProtocol {
    func changeColor(_ sender: NSColorPanel?)
}
public extension NSColorChanging {
    public func changeColor(_ sender: NSColorPanel?) { fatalError() }
}

@objc(NSColorList) open class NSColorList: NSObject {
}

@objc(NSColorPanel) open class NSColorPanel: NSPanel {
}

@objc(NSColorPicker) open class NSColorPicker: NSObject {
}

@objc(NSColorPickerTouchBarItem) open class NSColorPickerTouchBarItem: NSTouchBarItem {
}

public protocol NSColorPickingCustom: NSColorPickingDefault {
    func currentMode() -> NSColorPanel.Mode
    func provideNewView(_ initialRequest: Bool) -> NSView
    func setColor(_ newColor: NSColor)
    func supportsMode(_ mode: NSColorPanel.Mode) -> Bool
}
public extension NSColorPickingCustom {
    public func currentMode() -> NSColorPanel.Mode { fatalError() }
    public func provideNewView(_ initialRequest: Bool) -> NSView { fatalError() }
    public func setColor(_ newColor: NSColor) { fatalError() }
    public func supportsMode(_ mode: NSColorPanel.Mode) -> Bool { fatalError() }
}

public protocol NSColorPickingDefault {
    func alphaControlAddedOrRemoved(_ sender: Any?)
    func attachColorList(_ colorList: NSColorList)
    func buttonToolTip() -> String
    func detachColorList(_ colorList: NSColorList)
    init?(pickerMask mask: Int, colorPanel owningColorPanel: NSColorPanel)
    func insertNewButtonImage(_ newButtonImage: NSImage, in buttonCell: NSButtonCell)
    func minContentSize() -> NSSize
    func provideNewButtonImage() -> NSImage
    func setMode(_ mode: NSColorPanel.Mode)
    func viewSizeChanged(_ sender: Any?)
}
public extension NSColorPickingDefault {
    public func alphaControlAddedOrRemoved(_ sender: Any?) { fatalError() }
    public func attachColorList(_ colorList: NSColorList) { fatalError() }
    public func buttonToolTip() -> String { fatalError() }
    public func detachColorList(_ colorList: NSColorList) { fatalError() }
    public init?(pickerMask mask: Int, colorPanel owningColorPanel: NSColorPanel) { fatalError() }
    public func insertNewButtonImage(_ newButtonImage: NSImage, in buttonCell: NSButtonCell) { fatalError() }
    public func minContentSize() -> NSSize { fatalError() }
    public func provideNewButtonImage() -> NSImage { fatalError() }
    public func setMode(_ mode: NSColorPanel.Mode) { fatalError() }
    public func viewSizeChanged(_ sender: Any?) { fatalError() }
}

public enum NSColorRenderingIntent: Int, Hashable {
    case absoluteColorimetric
    case `default`
    case perceptual
    case relativeColorimetric
    case saturation
}

@objc(NSColorSampler) open class NSColorSampler: NSObject {
}

@objc(NSColorSpace) open class NSColorSpace: NSObject {
}

public struct NSColorSpaceName: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
}

@objc(NSColorWell) open class NSColorWell: NSControl {
}

@objc(NSComboBox) open class NSComboBox: NSTextField {
}

@objc(NSComboBoxCell) open class NSComboBoxCell: NSTextFieldCell {
}

public protocol NSComboBoxCellDataSource: NSObjectProtocol {
    func comboBoxCell(_ comboBoxCell: NSComboBoxCell, completedString uncompletedString: String) -> String?
    func comboBoxCell(_ comboBoxCell: NSComboBoxCell, indexOfItemWithStringValue string: String) -> Int
    func comboBoxCell(_ comboBoxCell: NSComboBoxCell, objectValueForItemAt index: Int) -> Any
    func numberOfItems(in comboBoxCell: NSComboBoxCell) -> Int
}
public extension NSComboBoxCellDataSource {
    public func comboBoxCell(_ comboBoxCell: NSComboBoxCell, completedString uncompletedString: String) -> String? { fatalError() }
    public func comboBoxCell(_ comboBoxCell: NSComboBoxCell, indexOfItemWithStringValue string: String) -> Int { fatalError() }
    public func comboBoxCell(_ comboBoxCell: NSComboBoxCell, objectValueForItemAt index: Int) -> Any { fatalError() }
    public func numberOfItems(in comboBoxCell: NSComboBoxCell) -> Int { fatalError() }
}

public protocol NSComboBoxDataSource: NSObjectProtocol {
    func comboBox(_ comboBox: NSComboBox, completedString string: String) -> String?
    func comboBox(_ comboBox: NSComboBox, indexOfItemWithStringValue string: String) -> Int
    func comboBox(_ comboBox: NSComboBox, objectValueForItemAt index: Int) -> Any?
    func numberOfItems(in comboBox: NSComboBox) -> Int
}
public extension NSComboBoxDataSource {
    public func comboBox(_ comboBox: NSComboBox, completedString string: String) -> String? { fatalError() }
    public func comboBox(_ comboBox: NSComboBox, indexOfItemWithStringValue string: String) -> Int { fatalError() }
    public func comboBox(_ comboBox: NSComboBox, objectValueForItemAt index: Int) -> Any? { fatalError() }
    public func numberOfItems(in comboBox: NSComboBox) -> Int { fatalError() }
}

public protocol NSComboBoxDelegate: NSTextFieldDelegate {
    func comboBoxSelectionDidChange(_ notification: Notification)
    func comboBoxSelectionIsChanging(_ notification: Notification)
    func comboBoxWillDismiss(_ notification: Notification)
    func comboBoxWillPopUp(_ notification: Notification)
}
public extension NSComboBoxDelegate {
    public func comboBoxSelectionDidChange(_ notification: Notification) { fatalError() }
    public func comboBoxSelectionIsChanging(_ notification: Notification) { fatalError() }
    public func comboBoxWillDismiss(_ notification: Notification) { fatalError() }
    public func comboBoxWillPopUp(_ notification: Notification) { fatalError() }
}

@objc(NSComboButton) open class NSComboButton: NSControl {
}

public enum NSCompositingOperation: UInt, Hashable {
    case clear
    case color
    case colorBurn
    case colorDodge
    case copy
    case darken
    case destinationAtop
    case destinationIn
    case destinationOut
    case destinationOver
    case difference
    case exclusion
    case hardLight
    case hue
    case lighten
    case luminosity
    case multiply
    case overlay
    case plusDarker
    case plusLighter
    case saturation
    case screen
    case softLight
    case sourceAtop
    case sourceIn
    case sourceOut
    case sourceOver
    case xor
}

public protocol NSControlTextEditingDelegate: NSObjectProtocol {
    func control(_ control: NSControl, didFailToFormatString string: String, errorDescription error: String?) -> Bool
    func control(_ control: NSControl, didFailToValidatePartialString string: String, errorDescription error: String?)
    func control(_ control: NSControl, isValidObject obj: Any?) -> Bool
    func control(_ control: NSControl, textShouldBeginEditing fieldEditor: NSText) -> Bool
    func control(_ control: NSControl, textShouldEndEditing fieldEditor: NSText) -> Bool
    func control(_ control: NSControl, textView: NSTextView, completions words: [String], forPartialWordRange charRange: NSRange, indexOfSelectedItem index: UnsafeMutablePointer<Int>) -> [String]
    func control(_ control: NSControl, textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool
    func controlTextDidBeginEditing(_ obj: Notification)
    func controlTextDidChange(_ obj: Notification)
    func controlTextDidEndEditing(_ obj: Notification)
}
public extension NSControlTextEditingDelegate {
    public func control(_ control: NSControl, didFailToFormatString string: String, errorDescription error: String?) -> Bool { fatalError() }
    public func control(_ control: NSControl, didFailToValidatePartialString string: String, errorDescription error: String?) { fatalError() }
    public func control(_ control: NSControl, isValidObject obj: Any?) -> Bool { fatalError() }
    public func control(_ control: NSControl, textShouldBeginEditing fieldEditor: NSText) -> Bool { fatalError() }
    public func control(_ control: NSControl, textShouldEndEditing fieldEditor: NSText) -> Bool { fatalError() }
    public func control(_ control: NSControl, textView: NSTextView, completions words: [String], forPartialWordRange charRange: NSRange, indexOfSelectedItem index: UnsafeMutablePointer<Int>) -> [String] { fatalError() }
    public func control(_ control: NSControl, textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool { fatalError() }
    public func controlTextDidBeginEditing(_ obj: Notification) { fatalError() }
    public func controlTextDidChange(_ obj: Notification) { fatalError() }
    public func controlTextDidEndEditing(_ obj: Notification) { fatalError() }
}

public enum NSControlTint: UInt, Hashable {
    case blueControlTint
    case clearControlTint
    case defaultControlTint
    case graphiteControlTint
}

@objc(NSController) open class NSController: NSObject {
}

@objc(NSCustomImageRep) open class NSCustomImageRep: NSImageRep {
}

@objc(NSCustomTouchBarItem) open class NSCustomTouchBarItem: NSTouchBarItem {
}

@objc(NSDataAsset) open class NSDataAsset: NSObject {
}

@objc(NSDatePicker) open class NSDatePicker: NSControl {
}

@objc(NSDatePickerCell) open class NSDatePickerCell: NSActionCell {
}

public protocol NSDatePickerCellDelegate: NSObjectProtocol {
    func datePickerCell(_ datePickerCell: NSDatePickerCell, validateProposedDateValue proposedDateValue: AutoreleasingUnsafeMutablePointer<NSDate>, timeInterval proposedTimeInterval: UnsafeMutablePointer<TimeInterval>?)
}
public extension NSDatePickerCellDelegate {
    public func datePickerCell(_ datePickerCell: NSDatePickerCell, validateProposedDateValue proposedDateValue: AutoreleasingUnsafeMutablePointer<NSDate>, timeInterval proposedTimeInterval: UnsafeMutablePointer<TimeInterval>?) { fatalError() }
}

public struct NSDeviceDescriptionKey: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public init(_ rawValue: String) { self.rawValue = rawValue }
}

@objc(NSDictionaryController) open class NSDictionaryController: NSArrayController {
}

@objc(NSDictionaryControllerKeyValuePair) open class NSDictionaryControllerKeyValuePair: NSObject {
}

public struct NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType> where SectionIdentifierType : Hashable, ItemIdentifierType : Hashable {
    public init() {}
}

@objc(NSDiffableDataSourceSnapshotReference) open class NSDiffableDataSourceSnapshotReference: NSObject {
}

public struct NSDirectionalEdgeInsets {
    public var top: CGFloat = 0
    public var leading: CGFloat = 0
    public var bottom: CGFloat = 0
    public var trailing: CGFloat = 0
    public init() {}
}

public struct NSDirectionalRectEdge: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init(_ rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
}

public enum NSDisplayGamut: Int, Hashable {
    case p3
    case sRGB
}

@objc(NSDockTile) open class NSDockTile: NSObject {
}

public protocol NSDockTilePlugIn: NSObjectProtocol {
    func dockMenu() -> NSMenu?
    func setDockTile(_ dockTile: NSDockTile?)
}
public extension NSDockTilePlugIn {
    public func dockMenu() -> NSMenu? { fatalError() }
    public func setDockTile(_ dockTile: NSDockTile?) { fatalError() }
}

public enum NSDraggingFormation: Int, Hashable {
    case `default`
    case list
    case none
    case pile
    case stack
}

@objc(NSDraggingImageComponent) open class NSDraggingImageComponent: NSObject {
}

public struct NSDraggingItemEnumerationOptions: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init(_ rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
}

@objc(NSDrawer) open class NSDrawer: NSResponder {
}

public protocol NSDrawerDelegate: NSObjectProtocol {
    func drawerDidClose(_ notification: Notification)
    func drawerDidOpen(_ notification: Notification)
    func drawerShouldClose(_ sender: NSDrawer) -> Bool
    func drawerShouldOpen(_ sender: NSDrawer) -> Bool
    func drawerWillClose(_ notification: Notification)
    func drawerWillOpen(_ notification: Notification)
    func drawerWillResizeContents(_ sender: NSDrawer, to contentSize: NSSize) -> NSSize
}
public extension NSDrawerDelegate {
    public func drawerDidClose(_ notification: Notification) { fatalError() }
    public func drawerDidOpen(_ notification: Notification) { fatalError() }
    public func drawerShouldClose(_ sender: NSDrawer) -> Bool { fatalError() }
    public func drawerShouldOpen(_ sender: NSDrawer) -> Bool { fatalError() }
    public func drawerWillClose(_ notification: Notification) { fatalError() }
    public func drawerWillOpen(_ notification: Notification) { fatalError() }
    public func drawerWillResizeContents(_ sender: NSDrawer, to contentSize: NSSize) -> NSSize { fatalError() }
}

@objc(NSEPSImageRep) open class NSEPSImageRep: NSImageRep {
}

public protocol NSEditor: NSObjectProtocol {
    func commitEditing() -> Bool
    func commitEditing(withDelegate delegate: Any?, didCommit didCommitSelector: Selector?, contextInfo: UnsafeMutableRawPointer?)
    func commitEditingWithoutPresentingError() throws
    func discardEditing()
}
public extension NSEditor {
    public func commitEditing() -> Bool { fatalError() }
    public func commitEditing(withDelegate delegate: Any?, didCommit didCommitSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) { fatalError() }
    public func commitEditingWithoutPresentingError() throws { fatalError() }
    public func discardEditing() { fatalError() }
}

public protocol NSEditorRegistration: NSObjectProtocol {
    func objectDidBeginEditing(_ editor: NSEditor)
    func objectDidEndEditing(_ editor: NSEditor)
}
public extension NSEditorRegistration {
    public func objectDidBeginEditing(_ editor: NSEditor) { fatalError() }
    public func objectDidEndEditing(_ editor: NSEditor) { fatalError() }
}

@objc(NSFilePromiseProvider) open class NSFilePromiseProvider: NSObject {
}

public protocol NSFilePromiseProviderDelegate: NSObjectProtocol {
    func filePromiseProvider(_ filePromiseProvider: NSFilePromiseProvider, fileNameForType fileType: String) -> String
    func filePromiseProvider(_ filePromiseProvider: NSFilePromiseProvider, writePromiseTo url: URL) async throws
    func filePromiseProvider(_ filePromiseProvider: NSFilePromiseProvider, writePromiseTo url: URL, completionHandler: @escaping @Sendable ((any Error)?) -> Void)
    func operationQueue(for filePromiseProvider: NSFilePromiseProvider) -> OperationQueue
}
public extension NSFilePromiseProviderDelegate {
    public func filePromiseProvider(_ filePromiseProvider: NSFilePromiseProvider, fileNameForType fileType: String) -> String { fatalError() }
    public func filePromiseProvider(_ filePromiseProvider: NSFilePromiseProvider, writePromiseTo url: URL) async throws { fatalError() }
    public func filePromiseProvider(_ filePromiseProvider: NSFilePromiseProvider, writePromiseTo url: URL, completionHandler: @escaping @Sendable ((any Error)?) -> Void) { fatalError() }
    public func operationQueue(for filePromiseProvider: NSFilePromiseProvider) -> OperationQueue { fatalError() }
}

@objc(NSFilePromiseReceiver) open class NSFilePromiseReceiver: NSObject {
}

public enum NSFindPanelAction: UInt, Hashable {
    case next
    case previous
    case replace
    case replaceAll
    case replaceAllInSelection
    case replaceAndFind
    case selectAll
    case selectAllInSelection
    case setFindString
    case showFindPanel
}

public enum NSFindPanelSubstringMatchType: UInt, Hashable {
    case contains
    case endsWith
    case fullWord
    case startsWith
}

public enum NSFocusRingPlacement: UInt, Hashable {
    case above
    case below
    case only
}

public enum NSFocusRingType: UInt, Hashable {
    case `default`
    case exterior
    case none
}

public enum NSFontAction: UInt, Hashable {
    case addTraitFontAction
    case heavierFontAction
    case lighterFontAction
    case noFontChangeAction
    case removeTraitFontAction
    case sizeDownFontAction
    case sizeUpFontAction
    case viaPanelFontAction
}

@objc(NSFontAssetRequest) open class NSFontAssetRequest: NSObject {
}

public protocol NSFontChanging: NSObjectProtocol {
    func changeFont(_ sender: NSFontManager?)
    func validModesForFontPanel(_ fontPanel: NSFontPanel) -> NSFontPanel.ModeMask
}
public extension NSFontChanging {
    public func changeFont(_ sender: NSFontManager?) { fatalError() }
    public func validModesForFontPanel(_ fontPanel: NSFontPanel) -> NSFontPanel.ModeMask { fatalError() }
}

@objc(NSFontCollection) open class NSFontCollection: NSObject {
}

public struct NSFontCollectionMatchingOptionKey: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
}

public struct NSFontCollectionOptions: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init(_ rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
}

@objc(NSFontDescriptor) open class NSFontDescriptor: NSObject {
}

public typealias NSFontFamilyClass = UInt32

@objc(NSFontManager) open class NSFontManager: NSObject {
}

@objc(NSFontPanel) open class NSFontPanel: NSPanel {
}

public enum NSFontRenderingMode: UInt, Hashable {
    case antialiasedIntegerAdvancementsRenderingMode
    case antialiasedRenderingMode
    case defaultRenderingMode
    case integerAdvancementsRenderingMode
}

public typealias NSFontSymbolicTraits = UInt32

public struct NSFontTraitMask: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init(_ rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
}

@objc(NSForm) open class NSForm: NSMatrix {
}

@objc(NSFormCell) open class NSFormCell: NSActionCell {
}

@objc(NSGestureRecognizer) open class NSGestureRecognizer: NSObject {
}

public protocol NSGestureRecognizerDelegate: NSObjectProtocol {
    func gestureRecognizer(_ gestureRecognizer: NSGestureRecognizer, shouldAttemptToRecognizeWith event: NSEvent) -> Bool
    func gestureRecognizer(_ gestureRecognizer: NSGestureRecognizer, shouldBeRequiredToFailBy otherGestureRecognizer: NSGestureRecognizer) -> Bool
    func gestureRecognizer(_ gestureRecognizer: NSGestureRecognizer, shouldReceive touch: NSTouch) -> Bool
    func gestureRecognizer(_ gestureRecognizer: NSGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: NSGestureRecognizer) -> Bool
    func gestureRecognizer(_ gestureRecognizer: NSGestureRecognizer, shouldRequireFailureOf otherGestureRecognizer: NSGestureRecognizer) -> Bool
    func gestureRecognizerShouldBegin(_ gestureRecognizer: NSGestureRecognizer) -> Bool
}
public extension NSGestureRecognizerDelegate {
    public func gestureRecognizer(_ gestureRecognizer: NSGestureRecognizer, shouldAttemptToRecognizeWith event: NSEvent) -> Bool { fatalError() }
    public func gestureRecognizer(_ gestureRecognizer: NSGestureRecognizer, shouldBeRequiredToFailBy otherGestureRecognizer: NSGestureRecognizer) -> Bool { fatalError() }
    public func gestureRecognizer(_ gestureRecognizer: NSGestureRecognizer, shouldReceive touch: NSTouch) -> Bool { fatalError() }
    public func gestureRecognizer(_ gestureRecognizer: NSGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: NSGestureRecognizer) -> Bool { fatalError() }
    public func gestureRecognizer(_ gestureRecognizer: NSGestureRecognizer, shouldRequireFailureOf otherGestureRecognizer: NSGestureRecognizer) -> Bool { fatalError() }
    public func gestureRecognizerShouldBegin(_ gestureRecognizer: NSGestureRecognizer) -> Bool { fatalError() }
}

public typealias NSGlyph = UInt32

@objc(NSGlyphGenerator) open class NSGlyphGenerator: NSObject {
}

@objc(NSGlyphInfo) open class NSGlyphInfo: NSObject {
}

public protocol NSGlyphStorage {
    func attributedString() -> NSAttributedString
    func insertGlyphs(_ glyphs: UnsafePointer<NSGlyph>, length: Int, forStartingGlyphAt glyphIndex: Int, characterIndex charIndex: Int)
    func layoutOptions() -> Int
    func setIntAttribute(_ attributeTag: Int, value val: Int, forGlyphAt glyphIndex: Int)
}
public extension NSGlyphStorage {
    public func attributedString() -> NSAttributedString { fatalError() }
    public func insertGlyphs(_ glyphs: UnsafePointer<NSGlyph>, length: Int, forStartingGlyphAt glyphIndex: Int, characterIndex charIndex: Int) { fatalError() }
    public func layoutOptions() -> Int { fatalError() }
    public func setIntAttribute(_ attributeTag: Int, value val: Int, forGlyphAt glyphIndex: Int) { fatalError() }
}

@objc(NSGradient) open class NSGradient: NSObject {
}

@objc(NSGridCell) open class NSGridCell: NSObject {
}

@objc(NSGridColumn) open class NSGridColumn: NSObject {
}

@objc(NSGridRow) open class NSGridRow: NSObject {
}

@objc(NSGroupTouchBarItem) open class NSGroupTouchBarItem: NSTouchBarItem {
}

@objc(NSHapticFeedbackManager) open class NSHapticFeedbackManager: NSObject {
}

public protocol NSHapticFeedbackPerformer: NSObjectProtocol {
    func perform(_ pattern: NSHapticFeedbackManager.FeedbackPattern, performanceTime: NSHapticFeedbackManager.PerformanceTime)
}
public extension NSHapticFeedbackPerformer {
    public func perform(_ pattern: NSHapticFeedbackManager.FeedbackPattern, performanceTime: NSHapticFeedbackManager.PerformanceTime) { fatalError() }
}

@objc(NSHelpManager) open class NSHelpManager: NSObject {
}

public enum NSHorizontalDirection: Int8, Hashable, CaseIterable, Codable {
    case left
    case right
}

public protocol NSIgnoreMisspelledWords {
    func ignoreSpelling(_ sender: Any?)
}
public extension NSIgnoreMisspelledWords {
    public func ignoreSpelling(_ sender: Any?) { fatalError() }
}

public enum NSImageAlignment: UInt, Hashable {
    case alignBottom
    case alignBottomLeft
    case alignBottomRight
    case alignCenter
    case alignLeft
    case alignRight
    case alignTop
    case alignTopLeft
    case alignTopRight
}

@objc(NSImageCell) open class NSImageCell: NSCell {
}

public protocol NSImageDelegate: NSObjectProtocol {
    func imageDidNotDraw(_ sender: NSImage, in rect: NSRect) -> NSImage?
}
public extension NSImageDelegate {
    public func imageDidNotDraw(_ sender: NSImage, in rect: NSRect) -> NSImage? { fatalError() }
}

public enum NSImageInterpolation: UInt, Hashable {
    case `default`
    case high
    case low
    case medium
    case none
}

public enum NSImageScaling: UInt, Hashable {
    case scaleAxesIndependently
    case scaleNone
    case scaleProportionallyDown
    case scaleProportionallyUpOrDown
}

public protocol NSInputServerMouseTracker {
}

public protocol NSInputServiceProvider {
}

@objc(NSLayoutManager) open class NSLayoutManager: NSObject {
}

public protocol NSLayoutManagerDelegate: NSObjectProtocol {
    func layoutManager(_ layoutManager: NSLayoutManager, boundingBoxForControlGlyphAt glyphIndex: Int, for textContainer: NSTextContainer, proposedLineFragment proposedRect: NSRect, glyphPosition: NSPoint, characterIndex charIndex: Int) -> NSRect
    func layoutManager(_ layoutManager: NSLayoutManager, didCompleteLayoutFor textContainer: NSTextContainer?, atEnd layoutFinishedFlag: Bool)
    func layoutManager(_ layoutManager: NSLayoutManager, lineSpacingAfterGlyphAt glyphIndex: Int, withProposedLineFragmentRect rect: NSRect) -> CGFloat
    func layoutManager(_ layoutManager: NSLayoutManager, paragraphSpacingAfterGlyphAt glyphIndex: Int, withProposedLineFragmentRect rect: NSRect) -> CGFloat
    func layoutManager(_ layoutManager: NSLayoutManager, paragraphSpacingBeforeGlyphAt glyphIndex: Int, withProposedLineFragmentRect rect: NSRect) -> CGFloat
    func layoutManager(_ layoutManager: NSLayoutManager, shouldBreakLineByHyphenatingBeforeCharacterAt charIndex: Int) -> Bool
    func layoutManager(_ layoutManager: NSLayoutManager, shouldBreakLineByWordBeforeCharacterAt charIndex: Int) -> Bool
    func layoutManager(_ layoutManager: NSLayoutManager, shouldGenerateGlyphs glyphs: UnsafePointer<CGGlyph>, properties props: UnsafePointer<NSLayoutManager.GlyphProperty>, characterIndexes charIndexes: UnsafePointer<Int>, font aFont: NSFont, forGlyphRange glyphRange: NSRange) -> Int
    func layoutManager(_ layoutManager: NSLayoutManager, shouldSetLineFragmentRect lineFragmentRect: UnsafeMutablePointer<NSRect>, lineFragmentUsedRect: UnsafeMutablePointer<NSRect>, baselineOffset: UnsafeMutablePointer<CGFloat>, in textContainer: NSTextContainer, forGlyphRange glyphRange: NSRange) -> Bool
    func layoutManager(_ layoutManager: NSLayoutManager, shouldUse action: NSLayoutManager.ControlCharacterAction, forControlCharacterAt charIndex: Int) -> NSLayoutManager.ControlCharacterAction
    func layoutManager(_ layoutManager: NSLayoutManager, shouldUseTemporaryAttributes attrs: [NSAttributedString.Key : Any], forDrawingToScreen toScreen: Bool, atCharacterIndex charIndex: Int, effectiveRange effectiveCharRange: NSRangePointer?) -> [NSAttributedString.Key : Any]?
    func layoutManager(_ layoutManager: NSLayoutManager, textContainer: NSTextContainer, didChangeGeometryFrom oldSize: NSSize)
    func layoutManagerDidInvalidateLayout(_ sender: NSLayoutManager)
}
public extension NSLayoutManagerDelegate {
    public func layoutManager(_ layoutManager: NSLayoutManager, boundingBoxForControlGlyphAt glyphIndex: Int, for textContainer: NSTextContainer, proposedLineFragment proposedRect: NSRect, glyphPosition: NSPoint, characterIndex charIndex: Int) -> NSRect { fatalError() }
    public func layoutManager(_ layoutManager: NSLayoutManager, didCompleteLayoutFor textContainer: NSTextContainer?, atEnd layoutFinishedFlag: Bool) { fatalError() }
    public func layoutManager(_ layoutManager: NSLayoutManager, lineSpacingAfterGlyphAt glyphIndex: Int, withProposedLineFragmentRect rect: NSRect) -> CGFloat { fatalError() }
    public func layoutManager(_ layoutManager: NSLayoutManager, paragraphSpacingAfterGlyphAt glyphIndex: Int, withProposedLineFragmentRect rect: NSRect) -> CGFloat { fatalError() }
    public func layoutManager(_ layoutManager: NSLayoutManager, paragraphSpacingBeforeGlyphAt glyphIndex: Int, withProposedLineFragmentRect rect: NSRect) -> CGFloat { fatalError() }
    public func layoutManager(_ layoutManager: NSLayoutManager, shouldBreakLineByHyphenatingBeforeCharacterAt charIndex: Int) -> Bool { fatalError() }
    public func layoutManager(_ layoutManager: NSLayoutManager, shouldBreakLineByWordBeforeCharacterAt charIndex: Int) -> Bool { fatalError() }
    public func layoutManager(_ layoutManager: NSLayoutManager, shouldGenerateGlyphs glyphs: UnsafePointer<CGGlyph>, properties props: UnsafePointer<NSLayoutManager.GlyphProperty>, characterIndexes charIndexes: UnsafePointer<Int>, font aFont: NSFont, forGlyphRange glyphRange: NSRange) -> Int { fatalError() }
    public func layoutManager(_ layoutManager: NSLayoutManager, shouldSetLineFragmentRect lineFragmentRect: UnsafeMutablePointer<NSRect>, lineFragmentUsedRect: UnsafeMutablePointer<NSRect>, baselineOffset: UnsafeMutablePointer<CGFloat>, in textContainer: NSTextContainer, forGlyphRange glyphRange: NSRange) -> Bool { fatalError() }
    public func layoutManager(_ layoutManager: NSLayoutManager, shouldUse action: NSLayoutManager.ControlCharacterAction, forControlCharacterAt charIndex: Int) -> NSLayoutManager.ControlCharacterAction { fatalError() }
    public func layoutManager(_ layoutManager: NSLayoutManager, shouldUseTemporaryAttributes attrs: [NSAttributedString.Key : Any], forDrawingToScreen toScreen: Bool, atCharacterIndex charIndex: Int, effectiveRange effectiveCharRange: NSRangePointer?) -> [NSAttributedString.Key : Any]? { fatalError() }
    public func layoutManager(_ layoutManager: NSLayoutManager, textContainer: NSTextContainer, didChangeGeometryFrom oldSize: NSSize) { fatalError() }
    public func layoutManagerDidInvalidateLayout(_ sender: NSLayoutManager) { fatalError() }
}

@objc(NSLevelIndicator) open class NSLevelIndicator: NSControl {
}

@objc(NSLevelIndicatorCell) open class NSLevelIndicatorCell: NSActionCell {
}

public enum NSLineBreakMode: UInt, Hashable {
    case byCharWrapping
    case byClipping
    case byTruncatingHead
    case byTruncatingMiddle
    case byTruncatingTail
    case byWordWrapping
}

@objc(NSMagnificationGestureRecognizer) open class NSMagnificationGestureRecognizer: NSGestureRecognizer {
}

@objc(NSMatrix) open class NSMatrix: NSControl {
}

public protocol NSMatrixDelegate: NSControlTextEditingDelegate {
}

@objc(NSMediaLibraryBrowserController) open class NSMediaLibraryBrowserController: NSObject {
}

public protocol NSMenuDelegate: NSObjectProtocol {
    func confinementRect(for menu: NSMenu, on screen: NSScreen?) -> NSRect
    func menu(_ menu: NSMenu, update item: NSMenuItem, at index: Int, shouldCancel: Bool) -> Bool
    func menu(_ menu: NSMenu, willHighlight item: NSMenuItem?)
    func menuDidClose(_ menu: NSMenu)
    func menuHasKeyEquivalent(_ menu: NSMenu, for event: NSEvent, target: AutoreleasingUnsafeMutablePointer<AnyObject?>, action: UnsafeMutablePointer<Selector?>) -> Bool
    func menuNeedsUpdate(_ menu: NSMenu)
    func menuWillOpen(_ menu: NSMenu)
    func numberOfItems(in menu: NSMenu) -> Int
}
public extension NSMenuDelegate {
    public func confinementRect(for menu: NSMenu, on screen: NSScreen?) -> NSRect { fatalError() }
    public func menu(_ menu: NSMenu, update item: NSMenuItem, at index: Int, shouldCancel: Bool) -> Bool { fatalError() }
    public func menu(_ menu: NSMenu, willHighlight item: NSMenuItem?) { fatalError() }
    public func menuDidClose(_ menu: NSMenu) { fatalError() }
    public func menuHasKeyEquivalent(_ menu: NSMenu, for event: NSEvent, target: AutoreleasingUnsafeMutablePointer<AnyObject?>, action: UnsafeMutablePointer<Selector?>) -> Bool { fatalError() }
    public func menuNeedsUpdate(_ menu: NSMenu) { fatalError() }
    public func menuWillOpen(_ menu: NSMenu) { fatalError() }
    public func numberOfItems(in menu: NSMenu) -> Int { fatalError() }
}

@objc(NSMenuItemBadge) open class NSMenuItemBadge: NSObject {
}

@objc(NSMenuItemCell) open class NSMenuItemCell: NSButtonCell {
}

public protocol NSMenuItemValidation: NSObjectProtocol {
    func validateMenuItem(_ menuItem: NSMenuItem) -> Bool
}
public extension NSMenuItemValidation {
    public func validateMenuItem(_ menuItem: NSMenuItem) -> Bool { fatalError() }
}

@objc(NSMenuToolbarItem) open class NSMenuToolbarItem: NSToolbarItem {
}

public enum NSMultibyteGlyphPacking: UInt, Hashable {
    case nativeShortGlyphPacking
}

@objc(NSMutableFontCollection) open class NSMutableFontCollection: NSFontCollection {
}

@objc(NSMutableParagraphStyle) open class NSMutableParagraphStyle: NSParagraphStyle {
}

@objc(NSNib) open class NSNib: NSObject {
}

@objc(NSObjectController) open class NSObjectController: NSController {
}

@objc(NSOpenGLContext) open class NSOpenGLContext: NSObject {
}

public enum NSOpenGLGlobalOption: UInt32, Hashable {
    case clearFormatCache
    case formatCacheSize
    case retainRenderers
    case useBuildCache
}

@objc(NSOpenGLLayer) open class NSOpenGLLayer: NSObject {
}

@objc(NSOpenGLPixelFormat) open class NSOpenGLPixelFormat: NSObject {
}

public typealias NSOpenGLPixelFormatAttribute = UInt32

@objc(NSOpenGLView) open class NSOpenGLView: NSView {
}

public protocol NSOpenSavePanelDelegate: NSObjectProtocol {
    func panel(_ sender: Any, didChangeToDirectoryURL url: URL?)
    func panel(_ sender: Any, didSelect type: UTType?)
    func panel(_ sender: Any, displayNameFor type: UTType) -> String?
    func panel(_ sender: Any, shouldEnable url: URL) -> Bool
    func panel(_ sender: Any, userEnteredFilename filename: String, confirmed okFlag: Bool) -> String?
    func panel(_ sender: Any, validate url: URL) throws
    func panel(_ sender: Any, willExpand expanding: Bool)
    func panelSelectionDidChange(_ sender: Any?)
}
public extension NSOpenSavePanelDelegate {
    public func panel(_ sender: Any, didChangeToDirectoryURL url: URL?) { fatalError() }
    public func panel(_ sender: Any, didSelect type: UTType?) { fatalError() }
    public func panel(_ sender: Any, displayNameFor type: UTType) -> String? { fatalError() }
    public func panel(_ sender: Any, shouldEnable url: URL) -> Bool { fatalError() }
    public func panel(_ sender: Any, userEnteredFilename filename: String, confirmed okFlag: Bool) -> String? { fatalError() }
    public func panel(_ sender: Any, validate url: URL) throws { fatalError() }
    public func panel(_ sender: Any, willExpand expanding: Bool) { fatalError() }
    public func panelSelectionDidChange(_ sender: Any?) { fatalError() }
}

@objc(NSPDFImageRep) open class NSPDFImageRep: NSImageRep {
}

@objc(NSPDFInfo) open class NSPDFInfo: NSObject {
}

@objc(NSPDFPanel) open class NSPDFPanel: NSObject {
}

@objc(NSPICTImageRep) open class NSPICTImageRep: NSImageRep {
}

@objc(NSPageController) open class NSPageController: NSViewController {
}

public protocol NSPageControllerDelegate: NSObjectProtocol {
    func pageController(_ pageController: NSPageController, didTransitionTo object: Any)
    func pageController(_ pageController: NSPageController, frameFor object: Any?) -> NSRect
    func pageController(_ pageController: NSPageController, identifierFor object: Any) -> NSPageController.ObjectIdentifier
    func pageController(_ pageController: NSPageController, prepare viewController: NSViewController, with object: Any?)
    func pageController(_ pageController: NSPageController, viewControllerForIdentifier identifier: NSPageController.ObjectIdentifier) -> NSViewController
    func pageControllerDidEndLiveTransition(_ pageController: NSPageController)
    func pageControllerWillStartLiveTransition(_ pageController: NSPageController)
}
public extension NSPageControllerDelegate {
    public func pageController(_ pageController: NSPageController, didTransitionTo object: Any) { fatalError() }
    public func pageController(_ pageController: NSPageController, frameFor object: Any?) -> NSRect { fatalError() }
    public func pageController(_ pageController: NSPageController, identifierFor object: Any) -> NSPageController.ObjectIdentifier { fatalError() }
    public func pageController(_ pageController: NSPageController, prepare viewController: NSViewController, with object: Any?) { fatalError() }
    public func pageController(_ pageController: NSPageController, viewControllerForIdentifier identifier: NSPageController.ObjectIdentifier) -> NSViewController { fatalError() }
    public func pageControllerDidEndLiveTransition(_ pageController: NSPageController) { fatalError() }
    public func pageControllerWillStartLiveTransition(_ pageController: NSPageController) { fatalError() }
}

@objc(NSPageLayout) open class NSPageLayout: NSObject {
}

@objc(NSPanGestureRecognizer) open class NSPanGestureRecognizer: NSGestureRecognizer {
}

@objc(NSPanel) open class NSPanel: NSWindow {
}

@objc(NSParagraphStyle) open class NSParagraphStyle: NSObject {
}

public protocol NSPasteboardItemDataProvider: NSObjectProtocol {
    func pasteboard(_ pasteboard: NSPasteboard?, item: NSPasteboardItem, provideDataForType type: NSPasteboard.PasteboardType)
    func pasteboardFinishedWithDataProvider(_ pasteboard: NSPasteboard)
}
public extension NSPasteboardItemDataProvider {
    public func pasteboard(_ pasteboard: NSPasteboard?, item: NSPasteboardItem, provideDataForType type: NSPasteboard.PasteboardType) { fatalError() }
    public func pasteboardFinishedWithDataProvider(_ pasteboard: NSPasteboard) { fatalError() }
}

public protocol NSPasteboardTypeOwner: NSObjectProtocol {
    func pasteboard(_ sender: NSPasteboard, provideDataForType type: NSPasteboard.PasteboardType)
    func pasteboardChangedOwner(_ sender: NSPasteboard)
}
public extension NSPasteboardTypeOwner {
    public func pasteboard(_ sender: NSPasteboard, provideDataForType type: NSPasteboard.PasteboardType) { fatalError() }
    public func pasteboardChangedOwner(_ sender: NSPasteboard) { fatalError() }
}

@objc(NSPathCell) open class NSPathCell: NSActionCell {
}

public protocol NSPathCellDelegate: NSObjectProtocol {
    func pathCell(_ pathCell: NSPathCell, willDisplay openPanel: NSOpenPanel)
    func pathCell(_ pathCell: NSPathCell, willPopUp menu: NSMenu)
}
public extension NSPathCellDelegate {
    public func pathCell(_ pathCell: NSPathCell, willDisplay openPanel: NSOpenPanel) { fatalError() }
    public func pathCell(_ pathCell: NSPathCell, willPopUp menu: NSMenu) { fatalError() }
}

@objc(NSPathComponentCell) open class NSPathComponentCell: NSTextFieldCell {
}

@objc(NSPathControl) open class NSPathControl: NSControl {
}

public protocol NSPathControlDelegate: NSObjectProtocol {
    func pathControl(_ pathControl: NSPathControl, acceptDrop info: NSDraggingInfo) -> Bool
    func pathControl(_ pathControl: NSPathControl, shouldDrag pathComponentCell: NSPathComponentCell, with pasteboard: NSPasteboard) -> Bool
    func pathControl(_ pathControl: NSPathControl, validateDrop info: NSDraggingInfo) -> NSDragOperation
    func pathControl(_ pathControl: NSPathControl, willDisplay openPanel: NSOpenPanel)
    func pathControl(_ pathControl: NSPathControl, willPopUp menu: NSMenu)
}
public extension NSPathControlDelegate {
    public func pathControl(_ pathControl: NSPathControl, acceptDrop info: NSDraggingInfo) -> Bool { fatalError() }
    public func pathControl(_ pathControl: NSPathControl, shouldDrag pathComponentCell: NSPathComponentCell, with pasteboard: NSPasteboard) -> Bool { fatalError() }
    public func pathControl(_ pathControl: NSPathControl, validateDrop info: NSDraggingInfo) -> NSDragOperation { fatalError() }
    public func pathControl(_ pathControl: NSPathControl, willDisplay openPanel: NSOpenPanel) { fatalError() }
    public func pathControl(_ pathControl: NSPathControl, willPopUp menu: NSMenu) { fatalError() }
}

@objc(NSPathControlItem) open class NSPathControlItem: NSObject {
}

@objc(NSPersistentDocument) open class NSPersistentDocument: NSDocument {
}

@objc(NSPickerTouchBarItem) open class NSPickerTouchBarItem: NSTouchBarItem {
}

@objc(NSPopUpButtonCell) open class NSPopUpButtonCell: NSMenuItemCell {
}

@objc(NSPopover) open class NSPopover: NSResponder {
}

public protocol NSPopoverDelegate: NSObjectProtocol {
    func detachableWindow(for popover: NSPopover) -> NSWindow?
    func popoverDidClose(_ notification: Notification)
    func popoverDidDetach(_ popover: NSPopover)
    func popoverDidShow(_ notification: Notification)
    func popoverShouldClose(_ popover: NSPopover) -> Bool
    func popoverShouldDetach(_ popover: NSPopover) -> Bool
    func popoverWillClose(_ notification: Notification)
    func popoverWillShow(_ notification: Notification)
}
public extension NSPopoverDelegate {
    public func detachableWindow(for popover: NSPopover) -> NSWindow? { fatalError() }
    public func popoverDidClose(_ notification: Notification) { fatalError() }
    public func popoverDidDetach(_ popover: NSPopover) { fatalError() }
    public func popoverDidShow(_ notification: Notification) { fatalError() }
    public func popoverShouldClose(_ popover: NSPopover) -> Bool { fatalError() }
    public func popoverShouldDetach(_ popover: NSPopover) -> Bool { fatalError() }
    public func popoverWillClose(_ notification: Notification) { fatalError() }
    public func popoverWillShow(_ notification: Notification) { fatalError() }
}

@objc(NSPopoverTouchBarItem) open class NSPopoverTouchBarItem: NSTouchBarItem {
}

@objc(NSPredicateEditor) open class NSPredicateEditor: NSRuleEditor {
}

@objc(NSPredicateEditorRowTemplate) open class NSPredicateEditorRowTemplate: NSObject {
}

@objc(NSPressGestureRecognizer) open class NSPressGestureRecognizer: NSGestureRecognizer {
}

@objc(NSPressureConfiguration) open class NSPressureConfiguration: NSObject {
}

public protocol NSPreviewRepresentableActivityItem: NSObjectProtocol {
    var iconProvider: NSItemProvider? { get }
    var imageProvider: NSItemProvider? { get }
    var item: Any { get }
    var title: String? { get }
}
public extension NSPreviewRepresentableActivityItem {
    public var iconProvider: NSItemProvider? { get { fatalError() } }
    public var imageProvider: NSItemProvider? { get { fatalError() } }
    public var item: Any { get { fatalError() } }
    public var title: String? { get { fatalError() } }
}

@objc(NSPreviewRepresentingActivityItem) open class NSPreviewRepresentingActivityItem: NSObject {
}

@objc(NSPrintInfo) open class NSPrintInfo: NSObject {
}

@objc(NSPrintOperation) open class NSPrintOperation: NSObject {
}

@objc(NSPrintPanel) open class NSPrintPanel: NSObject {
}

public protocol NSPrintPanelAccessorizing {
    func keyPathsForValuesAffectingPreview() -> Set<String>
    func localizedSummaryItems() -> [[NSPrintPanel.AccessorySummaryKey : String]]
}
public extension NSPrintPanelAccessorizing {
    public func keyPathsForValuesAffectingPreview() -> Set<String> { fatalError() }
    public func localizedSummaryItems() -> [[NSPrintPanel.AccessorySummaryKey : String]] { fatalError() }
}

@objc(NSPrinter) open class NSPrinter: NSObject {
}

public enum NSRectAlignment: Int, Hashable {
    case bottom
    case bottomLeading
    case bottomTrailing
    case leading
    case none
    case top
    case topLeading
    case topTrailing
    case trailing
}

@objc(NSRotationGestureRecognizer) open class NSRotationGestureRecognizer: NSGestureRecognizer {
}

@objc(NSRuleEditor) open class NSRuleEditor: NSControl {
}

public protocol NSRuleEditorDelegate: NSObjectProtocol {
    func ruleEditor(_ editor: NSRuleEditor, child index: Int, forCriterion criterion: Any?, with rowType: NSRuleEditor.RowType) -> Any
    func ruleEditor(_ editor: NSRuleEditor, displayValueForCriterion criterion: Any, inRow row: Int) -> Any
    func ruleEditor(_ editor: NSRuleEditor, numberOfChildrenForCriterion criterion: Any?, with rowType: NSRuleEditor.RowType) -> Int
    func ruleEditor(_ editor: NSRuleEditor, predicatePartsForCriterion criterion: Any, withDisplayValue value: Any, inRow row: Int) -> [NSRuleEditor.PredicatePartKey : Any]?
    func ruleEditorRowsDidChange(_ notification: Notification)
}
public extension NSRuleEditorDelegate {
    public func ruleEditor(_ editor: NSRuleEditor, child index: Int, forCriterion criterion: Any?, with rowType: NSRuleEditor.RowType) -> Any { fatalError() }
    public func ruleEditor(_ editor: NSRuleEditor, displayValueForCriterion criterion: Any, inRow row: Int) -> Any { fatalError() }
    public func ruleEditor(_ editor: NSRuleEditor, numberOfChildrenForCriterion criterion: Any?, with rowType: NSRuleEditor.RowType) -> Int { fatalError() }
    public func ruleEditor(_ editor: NSRuleEditor, predicatePartsForCriterion criterion: Any, withDisplayValue value: Any, inRow row: Int) -> [NSRuleEditor.PredicatePartKey : Any]? { fatalError() }
    public func ruleEditorRowsDidChange(_ notification: Notification) { fatalError() }
}

@objc(NSRulerMarker) open class NSRulerMarker: NSObject {
}

@objc(NSRulerView) open class NSRulerView: NSView {
}

@objc(NSScroller) open class NSScroller: NSControl {
}

@objc(NSScrubber) open class NSScrubber: NSView {
}

@objc(NSScrubberArrangedView) open class NSScrubberArrangedView: NSView {
}

public protocol NSScrubberDataSource: NSObjectProtocol {
    func numberOfItems(for scrubber: NSScrubber) -> Int
    func scrubber(_ scrubber: NSScrubber, viewForItemAt index: Int) -> NSScrubberItemView
}
public extension NSScrubberDataSource {
    public func numberOfItems(for scrubber: NSScrubber) -> Int { fatalError() }
    public func scrubber(_ scrubber: NSScrubber, viewForItemAt index: Int) -> NSScrubberItemView { fatalError() }
}

public protocol NSScrubberDelegate: NSObjectProtocol {
    func didBeginInteracting(with scrubber: NSScrubber)
    func didCancelInteracting(with scrubber: NSScrubber)
    func didFinishInteracting(with scrubber: NSScrubber)
    func scrubber(_ scrubber: NSScrubber, didChangeVisibleRange visibleRange: NSRange)
    func scrubber(_ scrubber: NSScrubber, didHighlightItemAt highlightedIndex: Int)
    func scrubber(_ scrubber: NSScrubber, didSelectItemAt selectedIndex: Int)
}
public extension NSScrubberDelegate {
    public func didBeginInteracting(with scrubber: NSScrubber) { fatalError() }
    public func didCancelInteracting(with scrubber: NSScrubber) { fatalError() }
    public func didFinishInteracting(with scrubber: NSScrubber) { fatalError() }
    public func scrubber(_ scrubber: NSScrubber, didChangeVisibleRange visibleRange: NSRange) { fatalError() }
    public func scrubber(_ scrubber: NSScrubber, didHighlightItemAt highlightedIndex: Int) { fatalError() }
    public func scrubber(_ scrubber: NSScrubber, didSelectItemAt selectedIndex: Int) { fatalError() }
}

@objc(NSScrubberFlowLayout) open class NSScrubberFlowLayout: NSScrubberLayout {
}

public protocol NSScrubberFlowLayoutDelegate: NSScrubberDelegate {
    func scrubber(_ scrubber: NSScrubber, layout: NSScrubberFlowLayout, sizeForItemAt itemIndex: Int) -> NSSize
}
public extension NSScrubberFlowLayoutDelegate {
    public func scrubber(_ scrubber: NSScrubber, layout: NSScrubberFlowLayout, sizeForItemAt itemIndex: Int) -> NSSize { fatalError() }
}

@objc(NSScrubberImageItemView) open class NSScrubberImageItemView: NSScrubberItemView {
}

@objc(NSScrubberItemView) open class NSScrubberItemView: NSScrubberArrangedView {
}

@objc(NSScrubberLayout) open class NSScrubberLayout: NSObject {
}

@objc(NSScrubberLayoutAttributes) open class NSScrubberLayoutAttributes: NSObject, Hashable {
    public static func == (lhs: NSScrubberLayoutAttributes, rhs: NSScrubberLayoutAttributes) -> Bool { return lhs === rhs }
    public func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }
}

@objc(NSScrubberProportionalLayout) open class NSScrubberProportionalLayout: NSScrubberLayout {
}

@objc(NSScrubberSelectionStyle) open class NSScrubberSelectionStyle: NSObject {
}

@objc(NSScrubberSelectionView) open class NSScrubberSelectionView: NSScrubberArrangedView {
}

@objc(NSScrubberTextItemView) open class NSScrubberTextItemView: NSScrubberItemView {
}

@objc(NSSearchField) open class NSSearchField: NSTextField {
}

@objc(NSSearchFieldCell) open class NSSearchFieldCell: NSTextFieldCell {
}

public protocol NSSearchFieldDelegate: NSTextFieldDelegate {
    func searchFieldDidEndSearching(_ sender: NSSearchField)
    func searchFieldDidStartSearching(_ sender: NSSearchField)
}
public extension NSSearchFieldDelegate {
    public func searchFieldDidEndSearching(_ sender: NSSearchField) { fatalError() }
    public func searchFieldDidStartSearching(_ sender: NSSearchField) { fatalError() }
}

@objc(NSSearchToolbarItem) open class NSSearchToolbarItem: NSToolbarItem {
}

@objc(NSSecureTextField) open class NSSecureTextField: NSTextField {
}

@objc(NSSecureTextFieldCell) open class NSSecureTextFieldCell: NSTextFieldCell {
}

@objc(NSSegmentedCell) open class NSSegmentedCell: NSActionCell {
}

@objc(NSSegmentedControl) open class NSSegmentedControl: NSControl {
}

public protocol NSSeguePerforming: NSObjectProtocol {
    func performSegue(withIdentifier identifier: NSStoryboardSegue.Identifier, sender: Any?)
    func prepare(for segue: NSStoryboardSegue, sender: Any?)
    func shouldPerformSegue(withIdentifier identifier: NSStoryboardSegue.Identifier, sender: Any?) -> Bool
}
public extension NSSeguePerforming {
    public func performSegue(withIdentifier identifier: NSStoryboardSegue.Identifier, sender: Any?) { fatalError() }
    public func prepare(for segue: NSStoryboardSegue, sender: Any?) { fatalError() }
    public func shouldPerformSegue(withIdentifier identifier: NSStoryboardSegue.Identifier, sender: Any?) -> Bool { fatalError() }
}

public enum NSSelectionAffinity: UInt, Hashable {
    case downstream
    case upstream
}

public enum NSSelectionGranularity: UInt, Hashable {
    case selectByCharacter
    case selectByParagraph
    case selectByWord
}

public typealias NSServiceProviderName = String

public protocol NSServicesMenuRequestor: NSObjectProtocol {
    func readSelection(from pboard: NSPasteboard) -> Bool
    func writeSelection(to pboard: NSPasteboard, types: [NSPasteboard.PasteboardType]) -> Bool
}
public extension NSServicesMenuRequestor {
    public func readSelection(from pboard: NSPasteboard) -> Bool { fatalError() }
    public func writeSelection(to pboard: NSPasteboard, types: [NSPasteboard.PasteboardType]) -> Bool { fatalError() }
}

@objc(NSShadow) open class NSShadow: NSObject {
}

public enum NSSharingCollaborationMode: Int, Hashable {
    case collaborate
    case sendCopy
}

@objc(NSSharingService) open class NSSharingService: NSObject {
    // P1.1: minimal headless sharing service; storage is a side table keyed
    // by object address so the class layout stays ABI-compatible.
}

public protocol NSSharingServiceDelegate: NSObjectProtocol {
    func anchoringView(for sharingService: NSSharingService, showRelativeTo positioningRect: UnsafeMutablePointer<NSRect>, preferredEdge: UnsafeMutablePointer<NSRectEdge>) -> NSView?
    func sharingService(_ sharingService: NSSharingService, didFailToShareItems items: [Any], error: any Error)
    func sharingService(_ sharingService: NSSharingService, didShareItems items: [Any])
    func sharingService(_ sharingService: NSSharingService, sourceFrameOnScreenForShareItem item: Any) -> NSRect
    func sharingService(_ sharingService: NSSharingService, sourceWindowForShareItems items: [Any], sharingContentScope: UnsafeMutablePointer<NSSharingService.SharingContentScope>) -> NSWindow?
    func sharingService(_ sharingService: NSSharingService, transitionImageForShareItem item: Any, contentRect: UnsafeMutablePointer<NSRect>) -> NSImage?
    func sharingService(_ sharingService: NSSharingService, willShareItems items: [Any])
}
public extension NSSharingServiceDelegate {
    public func anchoringView(for sharingService: NSSharingService, showRelativeTo positioningRect: UnsafeMutablePointer<NSRect>, preferredEdge: UnsafeMutablePointer<NSRectEdge>) -> NSView? { fatalError() }
    public func sharingService(_ sharingService: NSSharingService, didFailToShareItems items: [Any], error: any Error) { fatalError() }
    public func sharingService(_ sharingService: NSSharingService, didShareItems items: [Any]) { fatalError() }
    public func sharingService(_ sharingService: NSSharingService, sourceFrameOnScreenForShareItem item: Any) -> NSRect { fatalError() }
    public func sharingService(_ sharingService: NSSharingService, sourceWindowForShareItems items: [Any], sharingContentScope: UnsafeMutablePointer<NSSharingService.SharingContentScope>) -> NSWindow? { fatalError() }
    public func sharingService(_ sharingService: NSSharingService, transitionImageForShareItem item: Any, contentRect: UnsafeMutablePointer<NSRect>) -> NSImage? { fatalError() }
    public func sharingService(_ sharingService: NSSharingService, willShareItems items: [Any]) { fatalError() }
}

@objc(NSSharingServicePicker) open class NSSharingServicePicker: NSObject {
}

public protocol NSSharingServicePickerDelegate: NSObjectProtocol {
    func sharingServicePicker(_ sharingServicePicker: NSSharingServicePicker, delegateFor sharingService: NSSharingService) -> (NSSharingServiceDelegate)?
    func sharingServicePicker(_ sharingServicePicker: NSSharingServicePicker, didChoose service: NSSharingService?)
    func sharingServicePicker(_ sharingServicePicker: NSSharingServicePicker, sharingServicesForItems items: [Any], proposedSharingServices proposedServices: [NSSharingService]) -> [NSSharingService]
    func sharingServicePickerCollaborationModeRestrictions(_ sharingServicePicker: NSSharingServicePicker) -> [NSSharingServicePicker.CollaborationModeRestriction]?
}
public extension NSSharingServicePickerDelegate {
    public func sharingServicePicker(_ sharingServicePicker: NSSharingServicePicker, delegateFor sharingService: NSSharingService) -> (NSSharingServiceDelegate)? { fatalError() }
    public func sharingServicePicker(_ sharingServicePicker: NSSharingServicePicker, didChoose service: NSSharingService?) { fatalError() }
    public func sharingServicePicker(_ sharingServicePicker: NSSharingServicePicker, sharingServicesForItems items: [Any], proposedSharingServices proposedServices: [NSSharingService]) -> [NSSharingService] { fatalError() }
    public func sharingServicePickerCollaborationModeRestrictions(_ sharingServicePicker: NSSharingServicePicker) -> [NSSharingServicePicker.CollaborationModeRestriction]? { fatalError() }
}

@objc(NSSharingServicePickerToolbarItem) open class NSSharingServicePickerToolbarItem: NSToolbarItem {
}

public protocol NSSharingServicePickerToolbarItemDelegate: NSSharingServicePickerDelegate {
    func items(for pickerToolbarItem: NSSharingServicePickerToolbarItem) -> [Any]
}
public extension NSSharingServicePickerToolbarItemDelegate {
    public func items(for pickerToolbarItem: NSSharingServicePickerToolbarItem) -> [Any] { fatalError() }
}

@objc(NSSharingServicePickerTouchBarItem) open class NSSharingServicePickerTouchBarItem: NSTouchBarItem {
}

public protocol NSSharingServicePickerTouchBarItemDelegate: NSSharingServicePickerDelegate {
    func items(for pickerTouchBarItem: NSSharingServicePickerTouchBarItem) -> [Any]
}
public extension NSSharingServicePickerTouchBarItemDelegate {
    public func items(for pickerTouchBarItem: NSSharingServicePickerTouchBarItem) -> [Any] { fatalError() }
}

@objc(NSSliderAccessory) open class NSSliderAccessory: NSObject {
}

@objc(NSSliderAccessoryBehavior) open class NSSliderAccessoryBehavior: NSObject {
}

@objc(NSSliderCell) open class NSSliderCell: NSActionCell {
}

@objc(NSSliderTouchBarItem) open class NSSliderTouchBarItem: NSTouchBarItem {
}

@objc(NSSound) open class NSSound: NSObject {
}

public protocol NSSoundDelegate: NSObjectProtocol {
    func sound(_ sound: NSSound, didFinishPlaying flag: Bool)
}
public extension NSSoundDelegate {
    public func sound(_ sound: NSSound, didFinishPlaying flag: Bool) { fatalError() }
}

@objc(NSSpeechRecognizer) open class NSSpeechRecognizer: NSObject {
}

public protocol NSSpeechRecognizerDelegate: NSObjectProtocol {
    func speechRecognizer(_ sender: NSSpeechRecognizer, didRecognizeCommand command: String)
}
public extension NSSpeechRecognizerDelegate {
    public func speechRecognizer(_ sender: NSSpeechRecognizer, didRecognizeCommand command: String) { fatalError() }
}

@objc(NSSpeechSynthesizer) open class NSSpeechSynthesizer: NSObject {
}

public protocol NSSpeechSynthesizerDelegate: NSObjectProtocol {
    func speechSynthesizer(_ sender: NSSpeechSynthesizer, didEncounterErrorAt characterIndex: Int, of string: String, message: String)
    func speechSynthesizer(_ sender: NSSpeechSynthesizer, didEncounterSyncMessage message: String)
    func speechSynthesizer(_ sender: NSSpeechSynthesizer, didFinishSpeaking finishedSpeaking: Bool)
    func speechSynthesizer(_ sender: NSSpeechSynthesizer, willSpeakPhoneme phonemeOpcode: Int16)
    func speechSynthesizer(_ sender: NSSpeechSynthesizer, willSpeakWord characterRange: NSRange, of string: String)
}
public extension NSSpeechSynthesizerDelegate {
    public func speechSynthesizer(_ sender: NSSpeechSynthesizer, didEncounterErrorAt characterIndex: Int, of string: String, message: String) { fatalError() }
    public func speechSynthesizer(_ sender: NSSpeechSynthesizer, didEncounterSyncMessage message: String) { fatalError() }
    public func speechSynthesizer(_ sender: NSSpeechSynthesizer, didFinishSpeaking finishedSpeaking: Bool) { fatalError() }
    public func speechSynthesizer(_ sender: NSSpeechSynthesizer, willSpeakPhoneme phonemeOpcode: Int16) { fatalError() }
    public func speechSynthesizer(_ sender: NSSpeechSynthesizer, willSpeakWord characterRange: NSRange, of string: String) { fatalError() }
}

@objc(NSSpellChecker) open class NSSpellChecker: NSObject {
}

public protocol NSSplitViewDelegate: NSObjectProtocol {
    func splitView(_ splitView: NSSplitView, additionalEffectiveRectOfDividerAt dividerIndex: Int) -> NSRect
    func splitView(_ splitView: NSSplitView, canCollapseSubview subview: NSView) -> Bool
    func splitView(_ splitView: NSSplitView, constrainMaxCoordinate proposedMaximumPosition: CGFloat, ofSubviewAt dividerIndex: Int) -> CGFloat
    func splitView(_ splitView: NSSplitView, constrainMinCoordinate proposedMinimumPosition: CGFloat, ofSubviewAt dividerIndex: Int) -> CGFloat
    func splitView(_ splitView: NSSplitView, constrainSplitPosition proposedPosition: CGFloat, ofSubviewAt dividerIndex: Int) -> CGFloat
    func splitView(_ splitView: NSSplitView, effectiveRect proposedEffectiveRect: NSRect, forDrawnRect drawnRect: NSRect, ofDividerAt dividerIndex: Int) -> NSRect
    func splitView(_ splitView: NSSplitView, resizeSubviewsWithOldSize oldSize: NSSize)
    func splitView(_ splitView: NSSplitView, shouldAdjustSizeOfSubview view: NSView) -> Bool
    func splitView(_ splitView: NSSplitView, shouldCollapseSubview subview: NSView, forDoubleClickOnDividerAt dividerIndex: Int) -> Bool
    func splitView(_ splitView: NSSplitView, shouldHideDividerAt dividerIndex: Int) -> Bool
    func splitViewDidResizeSubviews(_ notification: Notification)
    func splitViewWillResizeSubviews(_ notification: Notification)
}
public extension NSSplitViewDelegate {
    public func splitView(_ splitView: NSSplitView, additionalEffectiveRectOfDividerAt dividerIndex: Int) -> NSRect { fatalError() }
    public func splitView(_ splitView: NSSplitView, canCollapseSubview subview: NSView) -> Bool { fatalError() }
    public func splitView(_ splitView: NSSplitView, constrainMaxCoordinate proposedMaximumPosition: CGFloat, ofSubviewAt dividerIndex: Int) -> CGFloat { fatalError() }
    public func splitView(_ splitView: NSSplitView, constrainMinCoordinate proposedMinimumPosition: CGFloat, ofSubviewAt dividerIndex: Int) -> CGFloat { fatalError() }
    public func splitView(_ splitView: NSSplitView, constrainSplitPosition proposedPosition: CGFloat, ofSubviewAt dividerIndex: Int) -> CGFloat { fatalError() }
    public func splitView(_ splitView: NSSplitView, effectiveRect proposedEffectiveRect: NSRect, forDrawnRect drawnRect: NSRect, ofDividerAt dividerIndex: Int) -> NSRect { fatalError() }
    public func splitView(_ splitView: NSSplitView, resizeSubviewsWithOldSize oldSize: NSSize) { fatalError() }
    public func splitView(_ splitView: NSSplitView, shouldAdjustSizeOfSubview view: NSView) -> Bool { fatalError() }
    public func splitView(_ splitView: NSSplitView, shouldCollapseSubview subview: NSView, forDoubleClickOnDividerAt dividerIndex: Int) -> Bool { fatalError() }
    public func splitView(_ splitView: NSSplitView, shouldHideDividerAt dividerIndex: Int) -> Bool { fatalError() }
    public func splitViewDidResizeSubviews(_ notification: Notification) { fatalError() }
    public func splitViewWillResizeSubviews(_ notification: Notification) { fatalError() }
}

public protocol NSSpringLoadingDestination: NSObjectProtocol {
    func draggingEnded(_ draggingInfo: NSDraggingInfo)
    func springLoadingActivated(_ activated: Bool, draggingInfo: NSDraggingInfo)
    func springLoadingEntered(_ draggingInfo: NSDraggingInfo) -> NSSpringLoadingOptions
    func springLoadingExited(_ draggingInfo: NSDraggingInfo)
    func springLoadingHighlightChanged(_ draggingInfo: NSDraggingInfo)
    func springLoadingUpdated(_ draggingInfo: NSDraggingInfo) -> NSSpringLoadingOptions
}
public extension NSSpringLoadingDestination {
    public func draggingEnded(_ draggingInfo: NSDraggingInfo) { fatalError() }
    public func springLoadingActivated(_ activated: Bool, draggingInfo: NSDraggingInfo) { fatalError() }
    public func springLoadingEntered(_ draggingInfo: NSDraggingInfo) -> NSSpringLoadingOptions { fatalError() }
    public func springLoadingExited(_ draggingInfo: NSDraggingInfo) { fatalError() }
    public func springLoadingHighlightChanged(_ draggingInfo: NSDraggingInfo) { fatalError() }
    public func springLoadingUpdated(_ draggingInfo: NSDraggingInfo) -> NSSpringLoadingOptions { fatalError() }
}

public enum NSSpringLoadingHighlight: Int, Hashable {
    case emphasized
    case none
    case standard
}

public struct NSSpringLoadingOptions: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init(_ rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
}

public protocol NSStackViewDelegate: NSObjectProtocol {
    func stackView(_ stackView: NSStackView, didReattach views: [NSView])
    func stackView(_ stackView: NSStackView, willDetach views: [NSView])
}
public extension NSStackViewDelegate {
    public func stackView(_ stackView: NSStackView, didReattach views: [NSView]) { fatalError() }
    public func stackView(_ stackView: NSStackView, willDetach views: [NSView]) { fatalError() }
}

public protocol NSStandardKeyBindingResponding: NSObjectProtocol {
    func cancelOperation(_ sender: Any?)
    func capitalizeWord(_ sender: Any?)
    func centerSelectionInVisibleArea(_ sender: Any?)
    func changeCaseOfLetter(_ sender: Any?)
    func complete(_ sender: Any?)
    func deleteBackward(_ sender: Any?)
    func deleteBackwardByDecomposingPreviousCharacter(_ sender: Any?)
    func deleteForward(_ sender: Any?)
    func deleteToBeginningOfLine(_ sender: Any?)
    func deleteToBeginningOfParagraph(_ sender: Any?)
    func deleteToEndOfLine(_ sender: Any?)
    func deleteToEndOfParagraph(_ sender: Any?)
    func deleteToMark(_ sender: Any?)
    func deleteWordBackward(_ sender: Any?)
    func deleteWordForward(_ sender: Any?)
    func doCommand(by selector: Selector)
    func indent(_ sender: Any?)
    func insertBacktab(_ sender: Any?)
    func insertContainerBreak(_ sender: Any?)
    func insertDoubleQuoteIgnoringSubstitution(_ sender: Any?)
    func insertLineBreak(_ sender: Any?)
    func insertNewline(_ sender: Any?)
    func insertNewlineIgnoringFieldEditor(_ sender: Any?)
    func insertParagraphSeparator(_ sender: Any?)
    func insertSingleQuoteIgnoringSubstitution(_ sender: Any?)
    func insertTab(_ sender: Any?)
    func insertTabIgnoringFieldEditor(_ sender: Any?)
    func insertText(_ insertString: Any)
    func lowercaseWord(_ sender: Any?)
    func makeBaseWritingDirectionLeftToRight(_ sender: Any?)
    func makeBaseWritingDirectionNatural(_ sender: Any?)
    func makeBaseWritingDirectionRightToLeft(_ sender: Any?)
    func makeTextWritingDirectionLeftToRight(_ sender: Any?)
    func makeTextWritingDirectionNatural(_ sender: Any?)
    func makeTextWritingDirectionRightToLeft(_ sender: Any?)
    func moveBackward(_ sender: Any?)
    func moveBackwardAndModifySelection(_ sender: Any?)
    func moveDown(_ sender: Any?)
    func moveDownAndModifySelection(_ sender: Any?)
    func moveForward(_ sender: Any?)
    func moveForwardAndModifySelection(_ sender: Any?)
    func moveLeft(_ sender: Any?)
    func moveLeftAndModifySelection(_ sender: Any?)
    func moveParagraphBackwardAndModifySelection(_ sender: Any?)
    func moveParagraphForwardAndModifySelection(_ sender: Any?)
    func moveRight(_ sender: Any?)
    func moveRightAndModifySelection(_ sender: Any?)
    func moveToBeginningOfDocument(_ sender: Any?)
    func moveToBeginningOfDocumentAndModifySelection(_ sender: Any?)
    func moveToBeginningOfLine(_ sender: Any?)
    func moveToBeginningOfLineAndModifySelection(_ sender: Any?)
    func moveToBeginningOfParagraph(_ sender: Any?)
    func moveToBeginningOfParagraphAndModifySelection(_ sender: Any?)
    func moveToEndOfDocument(_ sender: Any?)
    func moveToEndOfDocumentAndModifySelection(_ sender: Any?)
    func moveToEndOfLine(_ sender: Any?)
    func moveToEndOfLineAndModifySelection(_ sender: Any?)
    func moveToEndOfParagraph(_ sender: Any?)
    func moveToEndOfParagraphAndModifySelection(_ sender: Any?)
    func moveToLeftEndOfLine(_ sender: Any?)
    func moveToLeftEndOfLineAndModifySelection(_ sender: Any?)
    func moveToRightEndOfLine(_ sender: Any?)
    func moveToRightEndOfLineAndModifySelection(_ sender: Any?)
    func moveUp(_ sender: Any?)
    func moveUpAndModifySelection(_ sender: Any?)
    func moveWordBackward(_ sender: Any?)
    func moveWordBackwardAndModifySelection(_ sender: Any?)
    func moveWordForward(_ sender: Any?)
    func moveWordForwardAndModifySelection(_ sender: Any?)
    func moveWordLeft(_ sender: Any?)
    func moveWordLeftAndModifySelection(_ sender: Any?)
    func moveWordRight(_ sender: Any?)
    func moveWordRightAndModifySelection(_ sender: Any?)
    func pageDown(_ sender: Any?)
    func pageDownAndModifySelection(_ sender: Any?)
    func pageUp(_ sender: Any?)
    func pageUpAndModifySelection(_ sender: Any?)
    func quickLookPreviewItems(_ sender: Any?)
    func scrollLineDown(_ sender: Any?)
    func scrollLineUp(_ sender: Any?)
    func scrollPageDown(_ sender: Any?)
    func scrollPageUp(_ sender: Any?)
    func scrollToBeginningOfDocument(_ sender: Any?)
    func scrollToEndOfDocument(_ sender: Any?)
    func selectAll(_ sender: Any?)
    func selectLine(_ sender: Any?)
    func selectParagraph(_ sender: Any?)
    func selectToMark(_ sender: Any?)
    func selectWord(_ sender: Any?)
    func setMark(_ sender: Any?)
    func showContextMenuForSelection(_ sender: Any?)
    func swapWithMark(_ sender: Any?)
    func transpose(_ sender: Any?)
    func transposeWords(_ sender: Any?)
    func uppercaseWord(_ sender: Any?)
    func yank(_ sender: Any?)
}
public extension NSStandardKeyBindingResponding {
    public func cancelOperation(_ sender: Any?) { fatalError() }
    public func capitalizeWord(_ sender: Any?) { fatalError() }
    public func centerSelectionInVisibleArea(_ sender: Any?) { fatalError() }
    public func changeCaseOfLetter(_ sender: Any?) { fatalError() }
    public func complete(_ sender: Any?) { fatalError() }
    public func deleteBackward(_ sender: Any?) { fatalError() }
    public func deleteBackwardByDecomposingPreviousCharacter(_ sender: Any?) { fatalError() }
    public func deleteForward(_ sender: Any?) { fatalError() }
    public func deleteToBeginningOfLine(_ sender: Any?) { fatalError() }
    public func deleteToBeginningOfParagraph(_ sender: Any?) { fatalError() }
    public func deleteToEndOfLine(_ sender: Any?) { fatalError() }
    public func deleteToEndOfParagraph(_ sender: Any?) { fatalError() }
    public func deleteToMark(_ sender: Any?) { fatalError() }
    public func deleteWordBackward(_ sender: Any?) { fatalError() }
    public func deleteWordForward(_ sender: Any?) { fatalError() }
    public func doCommand(by selector: Selector) { fatalError() }
    public func indent(_ sender: Any?) { fatalError() }
    public func insertBacktab(_ sender: Any?) { fatalError() }
    public func insertContainerBreak(_ sender: Any?) { fatalError() }
    public func insertDoubleQuoteIgnoringSubstitution(_ sender: Any?) { fatalError() }
    public func insertLineBreak(_ sender: Any?) { fatalError() }
    public func insertNewline(_ sender: Any?) { fatalError() }
    public func insertNewlineIgnoringFieldEditor(_ sender: Any?) { fatalError() }
    public func insertParagraphSeparator(_ sender: Any?) { fatalError() }
    public func insertSingleQuoteIgnoringSubstitution(_ sender: Any?) { fatalError() }
    public func insertTab(_ sender: Any?) { fatalError() }
    public func insertTabIgnoringFieldEditor(_ sender: Any?) { fatalError() }
    public func insertText(_ insertString: Any) { fatalError() }
    public func lowercaseWord(_ sender: Any?) { fatalError() }
    public func makeBaseWritingDirectionLeftToRight(_ sender: Any?) { fatalError() }
    public func makeBaseWritingDirectionNatural(_ sender: Any?) { fatalError() }
    public func makeBaseWritingDirectionRightToLeft(_ sender: Any?) { fatalError() }
    public func makeTextWritingDirectionLeftToRight(_ sender: Any?) { fatalError() }
    public func makeTextWritingDirectionNatural(_ sender: Any?) { fatalError() }
    public func makeTextWritingDirectionRightToLeft(_ sender: Any?) { fatalError() }
    public func moveBackward(_ sender: Any?) { fatalError() }
    public func moveBackwardAndModifySelection(_ sender: Any?) { fatalError() }
    public func moveDown(_ sender: Any?) { fatalError() }
    public func moveDownAndModifySelection(_ sender: Any?) { fatalError() }
    public func moveForward(_ sender: Any?) { fatalError() }
    public func moveForwardAndModifySelection(_ sender: Any?) { fatalError() }
    public func moveLeft(_ sender: Any?) { fatalError() }
    public func moveLeftAndModifySelection(_ sender: Any?) { fatalError() }
    public func moveParagraphBackwardAndModifySelection(_ sender: Any?) { fatalError() }
    public func moveParagraphForwardAndModifySelection(_ sender: Any?) { fatalError() }
    public func moveRight(_ sender: Any?) { fatalError() }
    public func moveRightAndModifySelection(_ sender: Any?) { fatalError() }
    public func moveToBeginningOfDocument(_ sender: Any?) { fatalError() }
    public func moveToBeginningOfDocumentAndModifySelection(_ sender: Any?) { fatalError() }
    public func moveToBeginningOfLine(_ sender: Any?) { fatalError() }
    public func moveToBeginningOfLineAndModifySelection(_ sender: Any?) { fatalError() }
    public func moveToBeginningOfParagraph(_ sender: Any?) { fatalError() }
    public func moveToBeginningOfParagraphAndModifySelection(_ sender: Any?) { fatalError() }
    public func moveToEndOfDocument(_ sender: Any?) { fatalError() }
    public func moveToEndOfDocumentAndModifySelection(_ sender: Any?) { fatalError() }
    public func moveToEndOfLine(_ sender: Any?) { fatalError() }
    public func moveToEndOfLineAndModifySelection(_ sender: Any?) { fatalError() }
    public func moveToEndOfParagraph(_ sender: Any?) { fatalError() }
    public func moveToEndOfParagraphAndModifySelection(_ sender: Any?) { fatalError() }
    public func moveToLeftEndOfLine(_ sender: Any?) { fatalError() }
    public func moveToLeftEndOfLineAndModifySelection(_ sender: Any?) { fatalError() }
    public func moveToRightEndOfLine(_ sender: Any?) { fatalError() }
    public func moveToRightEndOfLineAndModifySelection(_ sender: Any?) { fatalError() }
    public func moveUp(_ sender: Any?) { fatalError() }
    public func moveUpAndModifySelection(_ sender: Any?) { fatalError() }
    public func moveWordBackward(_ sender: Any?) { fatalError() }
    public func moveWordBackwardAndModifySelection(_ sender: Any?) { fatalError() }
    public func moveWordForward(_ sender: Any?) { fatalError() }
    public func moveWordForwardAndModifySelection(_ sender: Any?) { fatalError() }
    public func moveWordLeft(_ sender: Any?) { fatalError() }
    public func moveWordLeftAndModifySelection(_ sender: Any?) { fatalError() }
    public func moveWordRight(_ sender: Any?) { fatalError() }
    public func moveWordRightAndModifySelection(_ sender: Any?) { fatalError() }
    public func pageDown(_ sender: Any?) { fatalError() }
    public func pageDownAndModifySelection(_ sender: Any?) { fatalError() }
    public func pageUp(_ sender: Any?) { fatalError() }
    public func pageUpAndModifySelection(_ sender: Any?) { fatalError() }
    public func quickLookPreviewItems(_ sender: Any?) { fatalError() }
    public func scrollLineDown(_ sender: Any?) { fatalError() }
    public func scrollLineUp(_ sender: Any?) { fatalError() }
    public func scrollPageDown(_ sender: Any?) { fatalError() }
    public func scrollPageUp(_ sender: Any?) { fatalError() }
    public func scrollToBeginningOfDocument(_ sender: Any?) { fatalError() }
    public func scrollToEndOfDocument(_ sender: Any?) { fatalError() }
    public func selectAll(_ sender: Any?) { fatalError() }
    public func selectLine(_ sender: Any?) { fatalError() }
    public func selectParagraph(_ sender: Any?) { fatalError() }
    public func selectToMark(_ sender: Any?) { fatalError() }
    public func selectWord(_ sender: Any?) { fatalError() }
    public func setMark(_ sender: Any?) { fatalError() }
    public func showContextMenuForSelection(_ sender: Any?) { fatalError() }
    public func swapWithMark(_ sender: Any?) { fatalError() }
    public func transpose(_ sender: Any?) { fatalError() }
    public func transposeWords(_ sender: Any?) { fatalError() }
    public func uppercaseWord(_ sender: Any?) { fatalError() }
    public func yank(_ sender: Any?) { fatalError() }
}

@objc(NSStepper) open class NSStepper: NSControl {
}

@objc(NSStepperCell) open class NSStepperCell: NSActionCell {
}

@objc(NSStepperTouchBarItem) open class NSStepperTouchBarItem: NSTouchBarItem {
}

@objc(NSStoryboard) open class NSStoryboard: NSObject {
}

@objc(NSStoryboardSegue) open class NSStoryboardSegue: NSObject {
}

@objc(NSStringDrawingContext) open class NSStringDrawingContext: NSObject {
}

public struct NSSuggestionItem<SuggestionItemType>: Hashable {
    public func hash(into hasher: inout Hasher) { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

public struct NSSuggestionItemResponse<SuggestionItemType>: Hashable {
    public init() {}
    public func hash(into hasher: inout Hasher) { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

public struct NSSuggestionItemSection<SuggestionItemType>: Hashable {
    public func hash(into hasher: inout Hasher) { fatalError() }
    public static func == (lhs: Self, rhs: Self) -> Bool { fatalError() }
}

@objc(NSTabView) open class NSTabView: NSView {
}

public protocol NSTabViewDelegate: NSObjectProtocol {
    func tabView(_ tabView: NSTabView, didSelect tabViewItem: NSTabViewItem?)
    func tabView(_ tabView: NSTabView, shouldSelect tabViewItem: NSTabViewItem?) -> Bool
    func tabView(_ tabView: NSTabView, willSelect tabViewItem: NSTabViewItem?)
    func tabViewDidChangeNumberOfTabViewItems(_ tabView: NSTabView)
}
public extension NSTabViewDelegate {
    public func tabView(_ tabView: NSTabView, didSelect tabViewItem: NSTabViewItem?) { fatalError() }
    public func tabView(_ tabView: NSTabView, shouldSelect tabViewItem: NSTabViewItem?) -> Bool { fatalError() }
    public func tabView(_ tabView: NSTabView, willSelect tabViewItem: NSTabViewItem?) { fatalError() }
    public func tabViewDidChangeNumberOfTabViewItems(_ tabView: NSTabView) { fatalError() }
}

open class NSTableViewDiffableDataSource<SectionIdentifierType, ItemIdentifierType>: NSObject where SectionIdentifierType : Hashable, ItemIdentifierType : Hashable {
}

open class NSTableViewDiffableDataSourceReference<SectionIdentifierType, ItemIdentifierType>: NSObject where SectionIdentifierType : AnyObject, ItemIdentifierType : AnyObject {
}

public typealias NSTableViewDiffableDataSourceReferenceCellProvider = (NSTableView, NSTableColumn, Int, Any) -> NSView

public typealias NSTableViewDiffableDataSourceReferenceRowProvider = (NSTableView, Int, Any) -> NSTableRowView

public typealias NSTableViewDiffableDataSourceReferenceSectionHeaderViewProvider = (NSTableView, Int, Any) -> NSView

@objc(NSTableViewRowAction) open class NSTableViewRowAction: NSObject {
}

@objc(NSText) open class NSText: NSView {
}

public enum NSTextAlignment: Int, Hashable {
    case center
    case justified
    case left
    case natural
    case right
}

@objc(NSTextAlternatives) open class NSTextAlternatives: NSObject {
}

@objc(NSTextAttachment) open class NSTextAttachment: NSObject {
}

@objc(NSTextAttachmentCell) open class NSTextAttachmentCell: NSCell {
}

public protocol NSTextAttachmentCellProtocol: NSObjectProtocol {
    // UNPARSED var: unowned(unsafe) var attachment: NSTextAttachment? { get set }
    func cellBaselineOffset() -> NSPoint
    func cellFrame(for textContainer: NSTextContainer, proposedLineFragment lineFrag: NSRect, glyphPosition position: NSPoint, characterIndex charIndex: Int) -> NSRect
    func cellSize() -> NSSize
    func draw(withFrame cellFrame: NSRect, in controlView: NSView?)
    func draw(withFrame cellFrame: NSRect, in controlView: NSView?, characterIndex charIndex: Int)
    func draw(withFrame cellFrame: NSRect, in controlView: NSView?, characterIndex charIndex: Int, layoutManager: NSLayoutManager)
    func highlight(_ flag: Bool, withFrame cellFrame: NSRect, in controlView: NSView?)
    func trackMouse(with theEvent: NSEvent, in cellFrame: NSRect, of controlView: NSView?, atCharacterIndex charIndex: Int, untilMouseUp flag: Bool) -> Bool
    func trackMouse(with theEvent: NSEvent, in cellFrame: NSRect, of controlView: NSView?, untilMouseUp flag: Bool) -> Bool
    func wantsToTrackMouse() -> Bool
    func wantsToTrackMouse(for theEvent: NSEvent, in cellFrame: NSRect, of controlView: NSView?, atCharacterIndex charIndex: Int) -> Bool
}
public extension NSTextAttachmentCellProtocol {
    // UNPARSED var: unowned(unsafe) var attachment: NSTextAttachment? { get set }
    public func cellBaselineOffset() -> NSPoint { fatalError() }
    public func cellFrame(for textContainer: NSTextContainer, proposedLineFragment lineFrag: NSRect, glyphPosition position: NSPoint, characterIndex charIndex: Int) -> NSRect { fatalError() }
    public func cellSize() -> NSSize { fatalError() }
    public func draw(withFrame cellFrame: NSRect, in controlView: NSView?) { fatalError() }
    public func draw(withFrame cellFrame: NSRect, in controlView: NSView?, characterIndex charIndex: Int) { fatalError() }
    public func draw(withFrame cellFrame: NSRect, in controlView: NSView?, characterIndex charIndex: Int, layoutManager: NSLayoutManager) { fatalError() }
    public func highlight(_ flag: Bool, withFrame cellFrame: NSRect, in controlView: NSView?) { fatalError() }
    public func trackMouse(with theEvent: NSEvent, in cellFrame: NSRect, of controlView: NSView?, atCharacterIndex charIndex: Int, untilMouseUp flag: Bool) -> Bool { fatalError() }
    public func trackMouse(with theEvent: NSEvent, in cellFrame: NSRect, of controlView: NSView?, untilMouseUp flag: Bool) -> Bool { fatalError() }
    public func wantsToTrackMouse() -> Bool { fatalError() }
    public func wantsToTrackMouse(for theEvent: NSEvent, in cellFrame: NSRect, of controlView: NSView?, atCharacterIndex charIndex: Int) -> Bool { fatalError() }
}

public protocol NSTextAttachmentContainer: NSObjectProtocol {
    func attachmentBounds(for textContainer: NSTextContainer?, proposedLineFragment lineFrag: CGRect, glyphPosition position: CGPoint, characterIndex charIndex: Int) -> CGRect
    func image(forBounds imageBounds: CGRect, textContainer: NSTextContainer?, characterIndex charIndex: Int) -> NSImage?
}
public extension NSTextAttachmentContainer {
    public func attachmentBounds(for textContainer: NSTextContainer?, proposedLineFragment lineFrag: CGRect, glyphPosition position: CGPoint, characterIndex charIndex: Int) -> CGRect { fatalError() }
    public func image(forBounds imageBounds: CGRect, textContainer: NSTextContainer?, characterIndex charIndex: Int) -> NSImage? { fatalError() }
}

public protocol NSTextAttachmentLayout: NSObjectProtocol {
    func attachmentBounds(for attributes: [NSAttributedString.Key : Any], location: NSTextLocation, textContainer: NSTextContainer?, proposedLineFragment: CGRect, position: CGPoint) -> CGRect
    func image(for bounds: CGRect, attributes: [NSAttributedString.Key : Any], location: NSTextLocation, textContainer: NSTextContainer?) -> NSImage?
    func viewProvider(for parentView: NSView?, location: NSTextLocation, textContainer: NSTextContainer?) -> NSTextAttachmentViewProvider?
}
public extension NSTextAttachmentLayout {
    public func attachmentBounds(for attributes: [NSAttributedString.Key : Any], location: NSTextLocation, textContainer: NSTextContainer?, proposedLineFragment: CGRect, position: CGPoint) -> CGRect { fatalError() }
    public func image(for bounds: CGRect, attributes: [NSAttributedString.Key : Any], location: NSTextLocation, textContainer: NSTextContainer?) -> NSImage? { fatalError() }
    public func viewProvider(for parentView: NSView?, location: NSTextLocation, textContainer: NSTextContainer?) -> NSTextAttachmentViewProvider? { fatalError() }
}

@objc(NSTextAttachmentViewProvider) open class NSTextAttachmentViewProvider: NSObject {
}

@objc(NSTextBlock) open class NSTextBlock: NSObject {
}

public protocol NSTextCheckingClient: NSTextInputClient, NSTextInputTraits {
    func addAnnotations(_ annotations: [NSAttributedString.Key : String], range: NSRange)
    func annotatedSubstring(forProposedRange range: NSRange, actualRange: NSRangePointer?) -> NSAttributedString?
    func candidateListTouchBarItem() -> NSCandidateListTouchBarItem<AnyObject>?
    func removeAnnotation(_ annotationName: NSAttributedString.Key, range: NSRange)
    func replaceCharacters(in range: NSRange, withAnnotatedString annotatedString: NSAttributedString)
    func selectAndShow(_ range: NSRange)
    func setAnnotations(_ annotations: [NSAttributedString.Key : String], range: NSRange)
    func view(for range: NSRange, firstRect: NSRectPointer?, actualRange: NSRangePointer?) -> NSView?
}
public extension NSTextCheckingClient {
    public func addAnnotations(_ annotations: [NSAttributedString.Key : String], range: NSRange) { fatalError() }
    public func annotatedSubstring(forProposedRange range: NSRange, actualRange: NSRangePointer?) -> NSAttributedString? { fatalError() }
    public func candidateListTouchBarItem() -> NSCandidateListTouchBarItem<AnyObject>? { fatalError() }
    public func removeAnnotation(_ annotationName: NSAttributedString.Key, range: NSRange) { fatalError() }
    public func replaceCharacters(in range: NSRange, withAnnotatedString annotatedString: NSAttributedString) { fatalError() }
    public func selectAndShow(_ range: NSRange) { fatalError() }
    public func setAnnotations(_ annotations: [NSAttributedString.Key : String], range: NSRange) { fatalError() }
    public func view(for range: NSRange, firstRect: NSRectPointer?, actualRange: NSRangePointer?) -> NSView? { fatalError() }
}

@objc(NSTextCheckingController) open class NSTextCheckingController: NSObject {
}

@objc(NSTextContainer) open class NSTextContainer: NSObject {
}

public protocol NSTextContent {
    var contentType: String? { get set }
}
public extension NSTextContent {
    public var contentType: String? { get { fatalError() } set { fatalError() } }
}

@objc(NSTextContentManager) open class NSTextContentManager: NSObject {
}

public protocol NSTextContentManagerDelegate: NSObjectProtocol {
    func textContentManager(_ textContentManager: NSTextContentManager, shouldEnumerate textElement: NSTextElement, options: NSTextContentManager.EnumerationOptions) -> Bool
    func textContentManager(_ textContentManager: NSTextContentManager, textElementAt location: NSTextLocation) -> NSTextElement?
}
public extension NSTextContentManagerDelegate {
    public func textContentManager(_ textContentManager: NSTextContentManager, shouldEnumerate textElement: NSTextElement, options: NSTextContentManager.EnumerationOptions) -> Bool { fatalError() }
    public func textContentManager(_ textContentManager: NSTextContentManager, textElementAt location: NSTextLocation) -> NSTextElement? { fatalError() }
}

@objc(NSTextContentStorage) open class NSTextContentStorage: NSTextContentManager {
}

public protocol NSTextContentStorageDelegate: NSTextContentManagerDelegate {
    func textContentStorage(_ textContentStorage: NSTextContentStorage, textParagraphWith range: NSRange) -> NSTextParagraph?
}
public extension NSTextContentStorageDelegate {
    public func textContentStorage(_ textContentStorage: NSTextContentStorage, textParagraphWith range: NSRange) -> NSTextParagraph? { fatalError() }
}

public enum NSTextCursorAccessoryPlacement: Int, Hashable {
    case backward
    case center
    case forward
    case invisible
    case offscreenBottom
    case offscreenLeft
    case offscreenRight
    case offscreenTop
    case unspecified
}

public protocol NSTextDelegate: NSObjectProtocol {
    func textDidBeginEditing(_ notification: Notification)
    func textDidChange(_ notification: Notification)
    func textDidEndEditing(_ notification: Notification)
    func textShouldBeginEditing(_ textObject: NSText) -> Bool
    func textShouldEndEditing(_ textObject: NSText) -> Bool
}
public extension NSTextDelegate {
    public func textDidBeginEditing(_ notification: Notification) { fatalError() }
    public func textDidChange(_ notification: Notification) { fatalError() }
    public func textDidEndEditing(_ notification: Notification) { fatalError() }
    public func textShouldBeginEditing(_ textObject: NSText) -> Bool { fatalError() }
    public func textShouldEndEditing(_ textObject: NSText) -> Bool { fatalError() }
}

@objc(NSTextElement) open class NSTextElement: NSObject {
}

public protocol NSTextElementProvider: NSObjectProtocol {
    func adjustedRange(from textRange: NSTextRange, forEditingTextSelection: Bool) -> NSTextRange?
    var documentRange: NSTextRange { get }
    func enumerateTextElements(from textLocation: (NSTextLocation)?, options: NSTextContentManager.EnumerationOptions, using block: (NSTextElement) -> Bool) -> (NSTextLocation)?
    func location(_ location: NSTextLocation, offsetBy offset: Int) -> (NSTextLocation)?
    func offset(from: NSTextLocation, to: NSTextLocation) -> Int
    func replaceContents(in range: NSTextRange, with textElements: [NSTextElement]?)
    func synchronizeToBackingStore() async throws
    func synchronizeToBackingStore(_ completionHandler: (@Sendable ((any Error)?) -> Void)?)
}
public extension NSTextElementProvider {
    public func adjustedRange(from textRange: NSTextRange, forEditingTextSelection: Bool) -> NSTextRange? { fatalError() }
    public var documentRange: NSTextRange { get { fatalError() } }
    public func enumerateTextElements(from textLocation: (NSTextLocation)?, options: NSTextContentManager.EnumerationOptions, using block: (NSTextElement) -> Bool) -> (NSTextLocation)? { fatalError() }
    public func location(_ location: NSTextLocation, offsetBy offset: Int) -> (NSTextLocation)? { fatalError() }
    public func offset(from: NSTextLocation, to: NSTextLocation) -> Int { fatalError() }
    public func replaceContents(in range: NSTextRange, with textElements: [NSTextElement]?) { fatalError() }
    public func synchronizeToBackingStore() async throws { fatalError() }
    public func synchronizeToBackingStore(_ completionHandler: (@Sendable ((any Error)?) -> Void)?) { fatalError() }
}

@objc(NSTextFieldCell) open class NSTextFieldCell: NSActionCell {
}

public protocol NSTextFieldDelegate: NSControlTextEditingDelegate {
    func textField(_ textField: NSTextField, textView: NSTextView, candidates: [NSTextCheckingResult], forSelectedRange selectedRange: NSRange) -> [NSTextCheckingResult]
    func textField(_ textField: NSTextField, textView: NSTextView, candidatesForSelectedRange selectedRange: NSRange) -> [Any]?
    func textField(_ textField: NSTextField, textView: NSTextView, shouldSelectCandidateAt index: Int) -> Bool
}
public extension NSTextFieldDelegate {
    public func textField(_ textField: NSTextField, textView: NSTextView, candidates: [NSTextCheckingResult], forSelectedRange selectedRange: NSRange) -> [NSTextCheckingResult] { fatalError() }
    public func textField(_ textField: NSTextField, textView: NSTextView, candidatesForSelectedRange selectedRange: NSRange) -> [Any]? { fatalError() }
    public func textField(_ textField: NSTextField, textView: NSTextView, shouldSelectCandidateAt index: Int) -> Bool { fatalError() }
}

@objc(NSTextFinder) open class NSTextFinder: NSObject {
}

public protocol NSTextFinderBarContainer: NSObjectProtocol {
    func contentView() -> NSView?
    var findBarView: NSView? { get set }
    func findBarViewDidChangeHeight()
    var isFindBarVisible: Bool { get set }
}
public extension NSTextFinderBarContainer {
    public func contentView() -> NSView? { fatalError() }
    public var findBarView: NSView? { get { fatalError() } set { fatalError() } }
    public func findBarViewDidChangeHeight() { fatalError() }
    public var isFindBarVisible: Bool { get { fatalError() } set { fatalError() } }
}

public protocol NSTextFinderClient: NSObjectProtocol {
    var allowsMultipleSelection: Bool { get }
    func contentView(at index: Int, effectiveCharacterRange outRange: NSRangePointer) -> NSView
    func didReplaceCharacters()
    func drawCharacters(in range: NSRange, forContentView view: NSView)
    var firstSelectedRange: NSRange { get }
    var isEditable: Bool { get }
    var isSelectable: Bool { get }
    func rects(forCharacterRange range: NSRange) -> [NSValue]?
    func replaceCharacters(in range: NSRange, with string: String)
    func scrollRangeToVisible(_ range: NSRange)
    var selectedRanges: [NSValue] { get set }
    func shouldReplaceCharacters(inRanges ranges: [NSValue], with strings: [String]) -> Bool
    var string: String { get }
    func string(at characterIndex: Int, effectiveRange outRange: NSRangePointer, endsWithSearchBoundary outFlag: UnsafeMutablePointer<ObjCBool>) -> String
    func stringLength() -> Int
    var visibleCharacterRanges: [NSValue] { get }
}
public extension NSTextFinderClient {
    public var allowsMultipleSelection: Bool { get { fatalError() } }
    public func contentView(at index: Int, effectiveCharacterRange outRange: NSRangePointer) -> NSView { fatalError() }
    public func didReplaceCharacters() { fatalError() }
    public func drawCharacters(in range: NSRange, forContentView view: NSView) { fatalError() }
    public var firstSelectedRange: NSRange { get { fatalError() } }
    public var isEditable: Bool { get { fatalError() } }
    public var isSelectable: Bool { get { fatalError() } }
    public func rects(forCharacterRange range: NSRange) -> [NSValue]? { fatalError() }
    public func replaceCharacters(in range: NSRange, with string: String) { fatalError() }
    public func scrollRangeToVisible(_ range: NSRange) { fatalError() }
    public var selectedRanges: [NSValue] { get { fatalError() } set { fatalError() } }
    public func shouldReplaceCharacters(inRanges ranges: [NSValue], with strings: [String]) -> Bool { fatalError() }
    public var string: String { get { fatalError() } }
    public func string(at characterIndex: Int, effectiveRange outRange: NSRangePointer, endsWithSearchBoundary outFlag: UnsafeMutablePointer<ObjCBool>) -> String { fatalError() }
    public func stringLength() -> Int { fatalError() }
    public var visibleCharacterRanges: [NSValue] { get { fatalError() } }
}

public protocol NSTextInput {
}

public protocol NSTextInputClient {
    func attributedString() -> NSAttributedString
    func attributedSubstring(forProposedRange range: NSRange, actualRange: NSRangePointer?) -> NSAttributedString?
    func baselineDeltaForCharacter(at anIndex: Int) -> CGFloat
    func characterIndex(for point: NSPoint) -> Int
    func doCommand(by selector: Selector)
    var documentVisibleRect: NSRect { get }
    func drawsVerticallyForCharacter(at charIndex: Int) -> Bool
    func firstRect(forCharacterRange range: NSRange, actualRange: NSRangePointer?) -> NSRect
    func fractionOfDistanceThroughGlyph(for point: NSPoint) -> CGFloat
    func hasMarkedText() -> Bool
    func insert(_ adaptiveImageGlyph: NSAdaptiveImageGlyph, replacementRange: NSRange)
    func insertText(_ string: Any, replacementRange: NSRange)
    func markedRange() -> NSRange
    func preferredTextAccessoryPlacement() -> NSTextCursorAccessoryPlacement
    func selectedRange() -> NSRange
    func setMarkedText(_ string: Any, selectedRange: NSRange, replacementRange: NSRange)
    var supportsAdaptiveImageGlyph: Bool { get }
    var unionRectInVisibleSelectedRange: NSRect { get }
    func unmarkText()
    func validAttributesForMarkedText() -> [NSAttributedString.Key]
    func windowLevel() -> Int
}
public extension NSTextInputClient {
    public func attributedString() -> NSAttributedString { fatalError() }
    public func attributedSubstring(forProposedRange range: NSRange, actualRange: NSRangePointer?) -> NSAttributedString? { fatalError() }
    public func baselineDeltaForCharacter(at anIndex: Int) -> CGFloat { fatalError() }
    public func characterIndex(for point: NSPoint) -> Int { fatalError() }
    public func doCommand(by selector: Selector) { fatalError() }
    public var documentVisibleRect: NSRect { get { fatalError() } }
    public func drawsVerticallyForCharacter(at charIndex: Int) -> Bool { fatalError() }
    public func firstRect(forCharacterRange range: NSRange, actualRange: NSRangePointer?) -> NSRect { fatalError() }
    public func fractionOfDistanceThroughGlyph(for point: NSPoint) -> CGFloat { fatalError() }
    public func hasMarkedText() -> Bool { fatalError() }
    public func insert(_ adaptiveImageGlyph: NSAdaptiveImageGlyph, replacementRange: NSRange) { fatalError() }
    public func insertText(_ string: Any, replacementRange: NSRange) { fatalError() }
    public func markedRange() -> NSRange { fatalError() }
    public func preferredTextAccessoryPlacement() -> NSTextCursorAccessoryPlacement { fatalError() }
    public func selectedRange() -> NSRange { fatalError() }
    public func setMarkedText(_ string: Any, selectedRange: NSRange, replacementRange: NSRange) { fatalError() }
    public var supportsAdaptiveImageGlyph: Bool { get { fatalError() } }
    public var unionRectInVisibleSelectedRange: NSRect { get { fatalError() } }
    public func unmarkText() { fatalError() }
    public func validAttributesForMarkedText() -> [NSAttributedString.Key] { fatalError() }
    public func windowLevel() -> Int { fatalError() }
}

@objc(NSTextInputContext) open class NSTextInputContext: NSObject {
}

public typealias NSTextInputSourceIdentifier = String

public enum NSTextInputTraitType: Int, Hashable {
    case `default`
    case no
    case yes
}

public protocol NSTextInputTraits {
    var allowedWritingToolsResultOptions: NSWritingToolsResultOptions { get set }
    var autocorrectionType: NSTextInputTraitType { get set }
    var dataDetectionType: NSTextInputTraitType { get set }
    var grammarCheckingType: NSTextInputTraitType { get set }
    var inlinePredictionType: NSTextInputTraitType { get set }
    var linkDetectionType: NSTextInputTraitType { get set }
    var mathExpressionCompletionType: NSTextInputTraitType { get set }
    var smartDashesType: NSTextInputTraitType { get set }
    var smartInsertDeleteType: NSTextInputTraitType { get set }
    var smartQuotesType: NSTextInputTraitType { get set }
    var spellCheckingType: NSTextInputTraitType { get set }
    var textCompletionType: NSTextInputTraitType { get set }
    var textReplacementType: NSTextInputTraitType { get set }
    var writingToolsAllowedInputOptions: NSWritingToolsAllowedInputOptions { get set }
    var writingToolsBehavior: NSWritingToolsBehavior { get set }
}
public extension NSTextInputTraits {
    public var allowedWritingToolsResultOptions: NSWritingToolsResultOptions { get { fatalError() } set { fatalError() } }
    public var autocorrectionType: NSTextInputTraitType { get { fatalError() } set { fatalError() } }
    public var dataDetectionType: NSTextInputTraitType { get { fatalError() } set { fatalError() } }
    public var grammarCheckingType: NSTextInputTraitType { get { fatalError() } set { fatalError() } }
    public var inlinePredictionType: NSTextInputTraitType { get { fatalError() } set { fatalError() } }
    public var linkDetectionType: NSTextInputTraitType { get { fatalError() } set { fatalError() } }
    public var mathExpressionCompletionType: NSTextInputTraitType { get { fatalError() } set { fatalError() } }
    public var smartDashesType: NSTextInputTraitType { get { fatalError() } set { fatalError() } }
    public var smartInsertDeleteType: NSTextInputTraitType { get { fatalError() } set { fatalError() } }
    public var smartQuotesType: NSTextInputTraitType { get { fatalError() } set { fatalError() } }
    public var spellCheckingType: NSTextInputTraitType { get { fatalError() } set { fatalError() } }
    public var textCompletionType: NSTextInputTraitType { get { fatalError() } set { fatalError() } }
    public var textReplacementType: NSTextInputTraitType { get { fatalError() } set { fatalError() } }
    public var writingToolsAllowedInputOptions: NSWritingToolsAllowedInputOptions { get { fatalError() } set { fatalError() } }
    public var writingToolsBehavior: NSWritingToolsBehavior { get { fatalError() } set { fatalError() } }
}

@objc(NSTextInsertionIndicator) open class NSTextInsertionIndicator: NSView {
}

@objc(NSTextLayoutFragment) open class NSTextLayoutFragment: NSObject {
}

@objc(NSTextLayoutManager) open class NSTextLayoutManager: NSObject {
}

public protocol NSTextLayoutManagerDelegate: NSObjectProtocol {
    func textLayoutManager(_ textLayoutManager: NSTextLayoutManager, renderingAttributesForLink link: Any, at location: NSTextLocation, defaultAttributes renderingAttributes: [NSAttributedString.Key : Any]) -> [NSAttributedString.Key : Any]?
    func textLayoutManager(_ textLayoutManager: NSTextLayoutManager, shouldBreakLineBefore location: NSTextLocation, hyphenating: Bool) -> Bool
    func textLayoutManager(_ textLayoutManager: NSTextLayoutManager, textLayoutFragmentFor location: NSTextLocation, in textElement: NSTextElement) -> NSTextLayoutFragment
}
public extension NSTextLayoutManagerDelegate {
    public func textLayoutManager(_ textLayoutManager: NSTextLayoutManager, renderingAttributesForLink link: Any, at location: NSTextLocation, defaultAttributes renderingAttributes: [NSAttributedString.Key : Any]) -> [NSAttributedString.Key : Any]? { fatalError() }
    public func textLayoutManager(_ textLayoutManager: NSTextLayoutManager, shouldBreakLineBefore location: NSTextLocation, hyphenating: Bool) -> Bool { fatalError() }
    public func textLayoutManager(_ textLayoutManager: NSTextLayoutManager, textLayoutFragmentFor location: NSTextLocation, in textElement: NSTextElement) -> NSTextLayoutFragment { fatalError() }
}

public protocol NSTextLayoutOrientationProvider {
    var layoutOrientation: NSLayoutManager.TextLayoutOrientation { get }
}
public extension NSTextLayoutOrientationProvider {
    public var layoutOrientation: NSLayoutManager.TextLayoutOrientation { get { fatalError() } }
}

@objc(NSTextLineFragment) open class NSTextLineFragment: NSObject {
}

@objc(NSTextList) open class NSTextList: NSObject {
}

@objc(NSTextListElement) open class NSTextListElement: NSTextParagraph {
}

public protocol NSTextLocation: NSObjectProtocol {
    func compare(_ location: NSTextLocation) -> ComparisonResult
}
public extension NSTextLocation {
    public func compare(_ location: NSTextLocation) -> ComparisonResult { fatalError() }
}

public enum NSTextMovement: Int, Hashable {
    case backtab
    case cancel
    case down
    case left
    case other
    case `return`
    case right
    case tab
    case up
}

@objc(NSTextParagraph) open class NSTextParagraph: NSTextElement {
}

@objc(NSTextRange) open class NSTextRange: NSObject {
}

public enum NSTextScalingType: Int, Hashable {
    case iOS
    case standard
}

@objc(NSTextSelection) open class NSTextSelection: NSObject {
}

public protocol NSTextSelectionDataSource: NSObjectProtocol {
    func baseWritingDirection(at location: NSTextLocation) -> NSTextSelectionNavigation.WritingDirection
    var documentRange: NSTextRange { get }
    func enumerateCaretOffsetsInLineFragment(at location: NSTextLocation, using block: (CGFloat, NSTextLocation, Bool, UnsafeMutablePointer<ObjCBool>) -> Void)
    func enumerateContainerBoundaries(from location: NSTextLocation, reverse: Bool, using block: (NSTextLocation, UnsafeMutablePointer<ObjCBool>) -> Void)
    func enumerateSubstrings(from location: NSTextLocation, options: NSString.EnumerationOptions, using block: (String?, NSTextRange, NSTextRange?, UnsafeMutablePointer<ObjCBool>) -> Void)
    func lineFragmentRange(for point: CGPoint, inContainerAt location: NSTextLocation) -> NSTextRange?
    func location(_ location: NSTextLocation, offsetBy offset: Int) -> (NSTextLocation)?
    func offset(from: NSTextLocation, to: NSTextLocation) -> Int
    func textLayoutOrientation(at location: NSTextLocation) -> NSTextSelectionNavigation.LayoutOrientation
    func textRange(for selectionGranularity: NSTextSelection.Granularity, enclosing location: NSTextLocation) -> NSTextRange?
}
public extension NSTextSelectionDataSource {
    public func baseWritingDirection(at location: NSTextLocation) -> NSTextSelectionNavigation.WritingDirection { fatalError() }
    public var documentRange: NSTextRange { get { fatalError() } }
    public func enumerateCaretOffsetsInLineFragment(at location: NSTextLocation, using block: (CGFloat, NSTextLocation, Bool, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func enumerateContainerBoundaries(from location: NSTextLocation, reverse: Bool, using block: (NSTextLocation, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func enumerateSubstrings(from location: NSTextLocation, options: NSString.EnumerationOptions, using block: (String?, NSTextRange, NSTextRange?, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func lineFragmentRange(for point: CGPoint, inContainerAt location: NSTextLocation) -> NSTextRange? { fatalError() }
    public func location(_ location: NSTextLocation, offsetBy offset: Int) -> (NSTextLocation)? { fatalError() }
    public func offset(from: NSTextLocation, to: NSTextLocation) -> Int { fatalError() }
    public func textLayoutOrientation(at location: NSTextLocation) -> NSTextSelectionNavigation.LayoutOrientation { fatalError() }
    public func textRange(for selectionGranularity: NSTextSelection.Granularity, enclosing location: NSTextLocation) -> NSTextRange? { fatalError() }
}

@objc(NSTextSelectionNavigation) open class NSTextSelectionNavigation: NSObject {
}

@objc(NSTextStorage) open class NSTextStorage: NSObject {
}

public protocol NSTextStorageDelegate: NSObjectProtocol {
    func textStorage(_ textStorage: NSTextStorage, didProcessEditing editedMask: NSTextStorageEditActions, range editedRange: NSRange, changeInLength delta: Int)
    func textStorage(_ textStorage: NSTextStorage, willProcessEditing editedMask: NSTextStorageEditActions, range editedRange: NSRange, changeInLength delta: Int)
}
public extension NSTextStorageDelegate {
    public func textStorage(_ textStorage: NSTextStorage, didProcessEditing editedMask: NSTextStorageEditActions, range editedRange: NSRange, changeInLength delta: Int) { fatalError() }
    public func textStorage(_ textStorage: NSTextStorage, willProcessEditing editedMask: NSTextStorageEditActions, range editedRange: NSRange, changeInLength delta: Int) { fatalError() }
}

public struct NSTextStorageEditActions: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init(_ rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
}

public protocol NSTextStorageObserving: NSObjectProtocol {
    func performEditingTransaction(for textStorage: NSTextStorage, using transaction: () -> Void)
    func processEditing(for textStorage: NSTextStorage, edited editMask: NSTextStorageEditActions, range newCharRange: NSRange, changeInLength delta: Int, invalidatedRange invalidatedCharRange: NSRange)
    var textStorage: NSTextStorage? { get set }
}
public extension NSTextStorageObserving {
    public func performEditingTransaction(for textStorage: NSTextStorage, using transaction: () -> Void) { fatalError() }
    public func processEditing(for textStorage: NSTextStorage, edited editMask: NSTextStorageEditActions, range newCharRange: NSRange, changeInLength delta: Int, invalidatedRange invalidatedCharRange: NSRange) { fatalError() }
    public var textStorage: NSTextStorage? { get { fatalError() } set { fatalError() } }
}

public protocol NSTextSuggestionsDelegate<SuggestionItemType>: AnyObject {
    associatedtype SuggestionItemType
    func appending(_ other: NSTextSuggestionsDelegate) -> Any
    func textField(_ textField: NSTextField, didSelect item: Self.Item)
    func textField(_ textField: NSTextField, provideUpdatedSuggestions responseHandler: @escaping (Self.ItemResponse) -> Void)
    func textField(_ textField: NSTextField, textCompletionFor item: Self.Item) -> String?
}
public extension NSTextSuggestionsDelegate {
    public func appending(_ other: NSTextSuggestionsDelegate) -> Any { fatalError() }
    public func textField(_ textField: NSTextField, didSelect item: Self.Item) { fatalError() }
    public func textField(_ textField: NSTextField, provideUpdatedSuggestions responseHandler: @escaping (Self.ItemResponse) -> Void) { fatalError() }
    public func textField(_ textField: NSTextField, textCompletionFor item: Self.Item) -> String? { fatalError() }
}

@objc(NSTextTab) open class NSTextTab: NSObject {
}

@objc(NSTextTable) open class NSTextTable: NSTextBlock {
}

@objc(NSTextTableBlock) open class NSTextTableBlock: NSTextBlock {
}

public protocol NSTextViewDelegate: NSTextDelegate {
    func textView(_ textView: NSTextView, candidates: [NSTextCheckingResult], forSelectedRange selectedRange: NSRange) -> [NSTextCheckingResult]
    func textView(_ textView: NSTextView, candidatesForSelectedRange selectedRange: NSRange) -> [Any]?
    func textView(_ textView: NSTextView, clickedOn cell: NSTextAttachmentCellProtocol, in cellFrame: NSRect, at charIndex: Int)
    func textView(_ textView: NSTextView, clickedOnLink link: Any, at charIndex: Int) -> Bool
    func textView(_ textView: NSTextView, completions words: [String], forPartialWordRange charRange: NSRange, indexOfSelectedItem index: UnsafeMutablePointer<Int>?) -> [String]
    func textView(_ view: NSTextView, didCheckTextIn range: NSRange, types checkingTypes: NSTextCheckingTypes, options: [NSSpellChecker.OptionKey : Any], results: [NSTextCheckingResult], orthography: NSOrthography, wordCount: Int) -> [NSTextCheckingResult]
    func textView(_ textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool
    func textView(_ textView: NSTextView, doubleClickedOn cell: NSTextAttachmentCellProtocol, in cellFrame: NSRect, at charIndex: Int)
    func textView(_ view: NSTextView, draggedCell cell: NSTextAttachmentCellProtocol, in rect: NSRect, event: NSEvent, at charIndex: Int)
    func textView(_ view: NSTextView, menu: NSMenu, for event: NSEvent, at charIndex: Int) -> NSMenu?
    func textView(_ textView: NSTextView, shouldChangeTextIn affectedCharRange: NSRange, replacementString: String?) -> Bool
    func textView(_ textView: NSTextView, shouldChangeTextInRanges affectedRanges: [NSValue], replacementStrings: [String]?) -> Bool
    func textView(_ textView: NSTextView, shouldChangeTypingAttributes oldTypingAttributes: [String : Any], toAttributes newTypingAttributes: [NSAttributedString.Key : Any]) -> [NSAttributedString.Key : Any]
    func textView(_ textView: NSTextView, shouldSelectCandidateAt index: Int) -> Bool
    func textView(_ textView: NSTextView, shouldSetSpellingState value: Int, range affectedCharRange: NSRange) -> Int
    func textView(_ textView: NSTextView, shouldUpdateTouchBarItemIdentifiers identifiers: [NSTouchBarItem.Identifier]) -> [NSTouchBarItem.Identifier]
    func textView(_ textView: NSTextView, urlForContentsOf textAttachment: NSTextAttachment, at charIndex: Int) -> URL?
    func textView(_ textView: NSTextView, willChangeSelectionFromCharacterRange oldSelectedCharRange: NSRange, toCharacterRange newSelectedCharRange: NSRange) -> NSRange
    func textView(_ textView: NSTextView, willChangeSelectionFromCharacterRanges oldSelectedCharRanges: [NSValue], toCharacterRanges newSelectedCharRanges: [NSValue]) -> [NSValue]
    func textView(_ view: NSTextView, willCheckTextIn range: NSRange, options: [NSSpellChecker.OptionKey : Any], types checkingTypes: UnsafeMutablePointer<NSTextCheckingTypes>) -> [NSSpellChecker.OptionKey : Any]
    func textView(_ textView: NSTextView, willDisplayToolTip tooltip: String, forCharacterAt characterIndex: Int) -> String?
    func textView(_ textView: NSTextView, willShow servicePicker: NSSharingServicePicker, forItems items: [Any]) -> NSSharingServicePicker?
    func textView(_ view: NSTextView, writablePasteboardTypesFor cell: NSTextAttachmentCellProtocol, at charIndex: Int) -> [NSPasteboard.PasteboardType]
    func textView(_ view: NSTextView, write cell: NSTextAttachmentCellProtocol, at charIndex: Int, to pboard: NSPasteboard, type: NSPasteboard.PasteboardType) -> Bool
    func textView(_ textView: NSTextView, writingToolsIgnoredRangesInEnclosingRange enclosingRange: NSRange) -> [NSValue]
    func textViewDidChangeSelection(_ notification: Notification)
    func textViewDidChangeTypingAttributes(_ notification: Notification)
    func textViewWritingToolsDidEnd(_ textView: NSTextView)
    func textViewWritingToolsWillBegin(_ textView: NSTextView)
    func undoManager(for view: NSTextView) -> UndoManager?
}
public extension NSTextViewDelegate {
    public func textView(_ textView: NSTextView, candidates: [NSTextCheckingResult], forSelectedRange selectedRange: NSRange) -> [NSTextCheckingResult] { fatalError() }
    public func textView(_ textView: NSTextView, candidatesForSelectedRange selectedRange: NSRange) -> [Any]? { fatalError() }
    public func textView(_ textView: NSTextView, clickedOn cell: NSTextAttachmentCellProtocol, in cellFrame: NSRect, at charIndex: Int) { fatalError() }
    public func textView(_ textView: NSTextView, clickedOnLink link: Any, at charIndex: Int) -> Bool { fatalError() }
    public func textView(_ textView: NSTextView, completions words: [String], forPartialWordRange charRange: NSRange, indexOfSelectedItem index: UnsafeMutablePointer<Int>?) -> [String] { fatalError() }
    public func textView(_ view: NSTextView, didCheckTextIn range: NSRange, types checkingTypes: NSTextCheckingTypes, options: [NSSpellChecker.OptionKey : Any], results: [NSTextCheckingResult], orthography: NSOrthography, wordCount: Int) -> [NSTextCheckingResult] { fatalError() }
    public func textView(_ textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool { fatalError() }
    public func textView(_ textView: NSTextView, doubleClickedOn cell: NSTextAttachmentCellProtocol, in cellFrame: NSRect, at charIndex: Int) { fatalError() }
    public func textView(_ view: NSTextView, draggedCell cell: NSTextAttachmentCellProtocol, in rect: NSRect, event: NSEvent, at charIndex: Int) { fatalError() }
    public func textView(_ view: NSTextView, menu: NSMenu, for event: NSEvent, at charIndex: Int) -> NSMenu? { fatalError() }
    public func textView(_ textView: NSTextView, shouldChangeTextIn affectedCharRange: NSRange, replacementString: String?) -> Bool { fatalError() }
    public func textView(_ textView: NSTextView, shouldChangeTextInRanges affectedRanges: [NSValue], replacementStrings: [String]?) -> Bool { fatalError() }
    public func textView(_ textView: NSTextView, shouldChangeTypingAttributes oldTypingAttributes: [String : Any], toAttributes newTypingAttributes: [NSAttributedString.Key : Any]) -> [NSAttributedString.Key : Any] { fatalError() }
    public func textView(_ textView: NSTextView, shouldSelectCandidateAt index: Int) -> Bool { fatalError() }
    public func textView(_ textView: NSTextView, shouldSetSpellingState value: Int, range affectedCharRange: NSRange) -> Int { fatalError() }
    public func textView(_ textView: NSTextView, shouldUpdateTouchBarItemIdentifiers identifiers: [NSTouchBarItem.Identifier]) -> [NSTouchBarItem.Identifier] { fatalError() }
    public func textView(_ textView: NSTextView, urlForContentsOf textAttachment: NSTextAttachment, at charIndex: Int) -> URL? { fatalError() }
    public func textView(_ textView: NSTextView, willChangeSelectionFromCharacterRange oldSelectedCharRange: NSRange, toCharacterRange newSelectedCharRange: NSRange) -> NSRange { fatalError() }
    public func textView(_ textView: NSTextView, willChangeSelectionFromCharacterRanges oldSelectedCharRanges: [NSValue], toCharacterRanges newSelectedCharRanges: [NSValue]) -> [NSValue] { fatalError() }
    public func textView(_ view: NSTextView, willCheckTextIn range: NSRange, options: [NSSpellChecker.OptionKey : Any], types checkingTypes: UnsafeMutablePointer<NSTextCheckingTypes>) -> [NSSpellChecker.OptionKey : Any] { fatalError() }
    public func textView(_ textView: NSTextView, willDisplayToolTip tooltip: String, forCharacterAt characterIndex: Int) -> String? { fatalError() }
    public func textView(_ textView: NSTextView, willShow servicePicker: NSSharingServicePicker, forItems items: [Any]) -> NSSharingServicePicker? { fatalError() }
    public func textView(_ view: NSTextView, writablePasteboardTypesFor cell: NSTextAttachmentCellProtocol, at charIndex: Int) -> [NSPasteboard.PasteboardType] { fatalError() }
    public func textView(_ view: NSTextView, write cell: NSTextAttachmentCellProtocol, at charIndex: Int, to pboard: NSPasteboard, type: NSPasteboard.PasteboardType) -> Bool { fatalError() }
    public func textView(_ textView: NSTextView, writingToolsIgnoredRangesInEnclosingRange enclosingRange: NSRange) -> [NSValue] { fatalError() }
    public func textViewDidChangeSelection(_ notification: Notification) { fatalError() }
    public func textViewDidChangeTypingAttributes(_ notification: Notification) { fatalError() }
    public func textViewWritingToolsDidEnd(_ textView: NSTextView) { fatalError() }
    public func textViewWritingToolsWillBegin(_ textView: NSTextView) { fatalError() }
    public func undoManager(for view: NSTextView) -> UndoManager? { fatalError() }
}

@objc(NSTextViewportLayoutController) open class NSTextViewportLayoutController: NSObject {
}

public protocol NSTextViewportLayoutControllerDelegate: NSObjectProtocol {
    func textViewportLayoutController(_ textViewportLayoutController: NSTextViewportLayoutController, configureRenderingSurfaceFor textLayoutFragment: NSTextLayoutFragment)
    func textViewportLayoutControllerDidLayout(_ textViewportLayoutController: NSTextViewportLayoutController)
    func textViewportLayoutControllerWillLayout(_ textViewportLayoutController: NSTextViewportLayoutController)
    func viewportBounds(for textViewportLayoutController: NSTextViewportLayoutController) -> CGRect
}
public extension NSTextViewportLayoutControllerDelegate {
    public func textViewportLayoutController(_ textViewportLayoutController: NSTextViewportLayoutController, configureRenderingSurfaceFor textLayoutFragment: NSTextLayoutFragment) { fatalError() }
    public func textViewportLayoutControllerDidLayout(_ textViewportLayoutController: NSTextViewportLayoutController) { fatalError() }
    public func textViewportLayoutControllerWillLayout(_ textViewportLayoutController: NSTextViewportLayoutController) { fatalError() }
    public func viewportBounds(for textViewportLayoutController: NSTextViewportLayoutController) -> CGRect { fatalError() }
}

@objc(NSTintConfiguration) open class NSTintConfiguration: NSObject {
}

@objc(NSTitlebarAccessoryViewController) open class NSTitlebarAccessoryViewController: NSViewController {
}

public enum NSTitlebarSeparatorStyle: Int, Hashable {
    case automatic
    case line
    case none
    case shadow
}

@objc(NSTokenField) open class NSTokenField: NSTextField {
}

@objc(NSTokenFieldCell) open class NSTokenFieldCell: NSTextFieldCell {
}

public protocol NSTokenFieldCellDelegate: NSObjectProtocol {
    func tokenFieldCell(_ tokenFieldCell: NSTokenFieldCell, completionsForSubstring substring: String, indexOfToken tokenIndex: Int, indexOfSelectedItem selectedIndex: UnsafeMutablePointer<Int>) -> [Any]
    func tokenFieldCell(_ tokenFieldCell: NSTokenFieldCell, displayStringForRepresentedObject representedObject: Any) -> String?
    func tokenFieldCell(_ tokenFieldCell: NSTokenFieldCell, editingStringForRepresentedObject representedObject: Any) -> String?
    func tokenFieldCell(_ tokenFieldCell: NSTokenFieldCell, hasMenuForRepresentedObject representedObject: Any) -> Bool
    func tokenFieldCell(_ tokenFieldCell: NSTokenFieldCell, menuForRepresentedObject representedObject: Any) -> NSMenu?
    func tokenFieldCell(_ tokenFieldCell: NSTokenFieldCell, readFrom pboard: NSPasteboard) -> [Any]?
    func tokenFieldCell(_ tokenFieldCell: NSTokenFieldCell, representedObjectForEditing editingString: String) -> Any?
    func tokenFieldCell(_ tokenFieldCell: NSTokenFieldCell, shouldAdd tokens: [Any], at index: Int) -> [Any]
    func tokenFieldCell(_ tokenFieldCell: NSTokenFieldCell, styleForRepresentedObject representedObject: Any) -> NSTokenField.TokenStyle
    func tokenFieldCell(_ tokenFieldCell: NSTokenFieldCell, writeRepresentedObjects objects: [Any], to pboard: NSPasteboard) -> Bool
}
public extension NSTokenFieldCellDelegate {
    public func tokenFieldCell(_ tokenFieldCell: NSTokenFieldCell, completionsForSubstring substring: String, indexOfToken tokenIndex: Int, indexOfSelectedItem selectedIndex: UnsafeMutablePointer<Int>) -> [Any] { fatalError() }
    public func tokenFieldCell(_ tokenFieldCell: NSTokenFieldCell, displayStringForRepresentedObject representedObject: Any) -> String? { fatalError() }
    public func tokenFieldCell(_ tokenFieldCell: NSTokenFieldCell, editingStringForRepresentedObject representedObject: Any) -> String? { fatalError() }
    public func tokenFieldCell(_ tokenFieldCell: NSTokenFieldCell, hasMenuForRepresentedObject representedObject: Any) -> Bool { fatalError() }
    public func tokenFieldCell(_ tokenFieldCell: NSTokenFieldCell, menuForRepresentedObject representedObject: Any) -> NSMenu? { fatalError() }
    public func tokenFieldCell(_ tokenFieldCell: NSTokenFieldCell, readFrom pboard: NSPasteboard) -> [Any]? { fatalError() }
    public func tokenFieldCell(_ tokenFieldCell: NSTokenFieldCell, representedObjectForEditing editingString: String) -> Any? { fatalError() }
    public func tokenFieldCell(_ tokenFieldCell: NSTokenFieldCell, shouldAdd tokens: [Any], at index: Int) -> [Any] { fatalError() }
    public func tokenFieldCell(_ tokenFieldCell: NSTokenFieldCell, styleForRepresentedObject representedObject: Any) -> NSTokenField.TokenStyle { fatalError() }
    public func tokenFieldCell(_ tokenFieldCell: NSTokenFieldCell, writeRepresentedObjects objects: [Any], to pboard: NSPasteboard) -> Bool { fatalError() }
}

public protocol NSTokenFieldDelegate: NSTextFieldDelegate {
    func tokenField(_ tokenField: NSTokenField, completionsForSubstring substring: String, indexOfToken tokenIndex: Int, indexOfSelectedItem selectedIndex: UnsafeMutablePointer<Int>?) -> [Any]?
    func tokenField(_ tokenField: NSTokenField, displayStringForRepresentedObject representedObject: Any) -> String?
    func tokenField(_ tokenField: NSTokenField, editingStringForRepresentedObject representedObject: Any) -> String?
    func tokenField(_ tokenField: NSTokenField, hasMenuForRepresentedObject representedObject: Any) -> Bool
    func tokenField(_ tokenField: NSTokenField, menuForRepresentedObject representedObject: Any) -> NSMenu?
    func tokenField(_ tokenField: NSTokenField, readFrom pboard: NSPasteboard) -> [Any]?
    func tokenField(_ tokenField: NSTokenField, representedObjectForEditing editingString: String) -> Any?
    func tokenField(_ tokenField: NSTokenField, shouldAdd tokens: [Any], at index: Int) -> [Any]
    func tokenField(_ tokenField: NSTokenField, styleForRepresentedObject representedObject: Any) -> NSTokenField.TokenStyle
    func tokenField(_ tokenField: NSTokenField, writeRepresentedObjects objects: [Any], to pboard: NSPasteboard) -> Bool
}
public extension NSTokenFieldDelegate {
    public func tokenField(_ tokenField: NSTokenField, completionsForSubstring substring: String, indexOfToken tokenIndex: Int, indexOfSelectedItem selectedIndex: UnsafeMutablePointer<Int>?) -> [Any]? { fatalError() }
    public func tokenField(_ tokenField: NSTokenField, displayStringForRepresentedObject representedObject: Any) -> String? { fatalError() }
    public func tokenField(_ tokenField: NSTokenField, editingStringForRepresentedObject representedObject: Any) -> String? { fatalError() }
    public func tokenField(_ tokenField: NSTokenField, hasMenuForRepresentedObject representedObject: Any) -> Bool { fatalError() }
    public func tokenField(_ tokenField: NSTokenField, menuForRepresentedObject representedObject: Any) -> NSMenu? { fatalError() }
    public func tokenField(_ tokenField: NSTokenField, readFrom pboard: NSPasteboard) -> [Any]? { fatalError() }
    public func tokenField(_ tokenField: NSTokenField, representedObjectForEditing editingString: String) -> Any? { fatalError() }
    public func tokenField(_ tokenField: NSTokenField, shouldAdd tokens: [Any], at index: Int) -> [Any] { fatalError() }
    public func tokenField(_ tokenField: NSTokenField, styleForRepresentedObject representedObject: Any) -> NSTokenField.TokenStyle { fatalError() }
    public func tokenField(_ tokenField: NSTokenField, writeRepresentedObjects objects: [Any], to pboard: NSPasteboard) -> Bool { fatalError() }
}

public protocol NSToolbarDelegate: NSObjectProtocol {
    func toolbar(_ toolbar: NSToolbar, itemForItemIdentifier itemIdentifier: NSToolbarItem.Identifier, willBeInsertedIntoToolbar flag: Bool) -> NSToolbarItem?
    func toolbar(_ toolbar: NSToolbar, itemIdentifier: NSToolbarItem.Identifier, canBeInsertedAt index: Int) -> Bool
    func toolbarAllowedItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier]
    func toolbarDefaultItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier]
    func toolbarDidRemoveItem(_ notification: Notification)
    func toolbarImmovableItemIdentifiers(_ toolbar: NSToolbar) -> Set<NSToolbarItem.Identifier>
    func toolbarSelectableItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier]
    func toolbarWillAddItem(_ notification: Notification)
}
public extension NSToolbarDelegate {
    public func toolbar(_ toolbar: NSToolbar, itemForItemIdentifier itemIdentifier: NSToolbarItem.Identifier, willBeInsertedIntoToolbar flag: Bool) -> NSToolbarItem? { fatalError() }
    public func toolbar(_ toolbar: NSToolbar, itemIdentifier: NSToolbarItem.Identifier, canBeInsertedAt index: Int) -> Bool { fatalError() }
    public func toolbarAllowedItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] { fatalError() }
    public func toolbarDefaultItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] { fatalError() }
    public func toolbarDidRemoveItem(_ notification: Notification) { fatalError() }
    public func toolbarImmovableItemIdentifiers(_ toolbar: NSToolbar) -> Set<NSToolbarItem.Identifier> { fatalError() }
    public func toolbarSelectableItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] { fatalError() }
    public func toolbarWillAddItem(_ notification: Notification) { fatalError() }
}

public protocol NSToolbarItemValidation: NSObjectProtocol {
    func validateToolbarItem(_ item: NSToolbarItem) -> Bool
}
public extension NSToolbarItemValidation {
    public func validateToolbarItem(_ item: NSToolbarItem) -> Bool { fatalError() }
}

public struct NSToolbarUserInfoKey: RawRepresentable, Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
}

@objc(NSTouch) open class NSTouch: NSObject, Hashable {
    public static func == (lhs: NSTouch, rhs: NSTouch) -> Bool { return lhs === rhs }
    public func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }
}

@objc(NSTrackingSeparatorToolbarItem) open class NSTrackingSeparatorToolbarItem: NSToolbarItem {
}

@objc(NSTreeController) open class NSTreeController: NSObjectController {
}

@objc(NSTreeNode) open class NSTreeNode: NSObject {
}

@objc(NSTypesetter) open class NSTypesetter: NSObject {
}

public struct NSTypesetterControlCharacterAction: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init(_ rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
}

public struct NSUnderlineStyle: OptionSet, Hashable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }
    public init(_ rawValue: Int) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
}

public protocol NSUserActivityRestoring: NSObjectProtocol {
    func restoreUserActivityState(_ userActivity: NSUserActivity)
}
public extension NSUserActivityRestoring {
    public func restoreUserActivityState(_ userActivity: NSUserActivity) { fatalError() }
}

@objc(NSUserDefaultsController) open class NSUserDefaultsController: NSController {
}

public protocol NSUserInterfaceCompression {
    var activeCompressionOptions: NSUserInterfaceCompressionOptions { get }
    func compress(withPrioritizedCompressionOptions prioritizedOptions: [NSUserInterfaceCompressionOptions])
    func minimumSize(withPrioritizedCompressionOptions prioritizedOptions: [NSUserInterfaceCompressionOptions]) -> NSSize
}
public extension NSUserInterfaceCompression {
    public var activeCompressionOptions: NSUserInterfaceCompressionOptions { get { fatalError() } }
    public func compress(withPrioritizedCompressionOptions prioritizedOptions: [NSUserInterfaceCompressionOptions]) { fatalError() }
    public func minimumSize(withPrioritizedCompressionOptions prioritizedOptions: [NSUserInterfaceCompressionOptions]) -> NSSize { fatalError() }
}

@objc(NSUserInterfaceCompressionOptions) open class NSUserInterfaceCompressionOptions: NSObject, Hashable {
    public static func == (lhs: NSUserInterfaceCompressionOptions, rhs: NSUserInterfaceCompressionOptions) -> Bool { return lhs === rhs }
    public func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }
}

public protocol NSUserInterfaceItemIdentification {
    var identifier: NSUserInterfaceItemIdentifier? { get set }
}
public extension NSUserInterfaceItemIdentification {
    public var identifier: NSUserInterfaceItemIdentifier? { get { fatalError() } set { fatalError() } }
}

public protocol NSUserInterfaceItemSearching: NSObjectProtocol {
    func localizedTitles(forItem item: Any) -> [String]
    func performAction(forItem item: Any)
    func searchForItems(withSearch searchString: String, resultLimit: Int, matchedItemHandler handleMatchedItems: @escaping ([Any]) -> Void)
    func showAllHelpTopics(forSearch searchString: String)
}
public extension NSUserInterfaceItemSearching {
    public func localizedTitles(forItem item: Any) -> [String] { fatalError() }
    public func performAction(forItem item: Any) { fatalError() }
    public func searchForItems(withSearch searchString: String, resultLimit: Int, matchedItemHandler handleMatchedItems: @escaping ([Any]) -> Void) { fatalError() }
    public func showAllHelpTopics(forSearch searchString: String) { fatalError() }
}

public enum NSUserInterfaceLayoutOrientation: Int, Hashable {
    case horizontal
    case vertical
}

public enum NSVerticalDirection: Int8, Hashable, CaseIterable, Codable {
    case down
    case up
}

@objc(NSViewAnimation) open class NSViewAnimation: NSAnimation {
}

public protocol NSViewContentSelectionInfo: NSObjectProtocol {
    var selectionAnchorRect: NSRect { get }
}
public extension NSViewContentSelectionInfo {
    public var selectionAnchorRect: NSRect { get { fatalError() } }
}

public protocol NSViewControllerPresentationAnimator: NSObjectProtocol {
    func animateDismissal(of viewController: NSViewController, from fromViewController: NSViewController)
    func animatePresentation(of viewController: NSViewController, from fromViewController: NSViewController)
}
public extension NSViewControllerPresentationAnimator {
    public func animateDismissal(of viewController: NSViewController, from fromViewController: NSViewController) { fatalError() }
    public func animatePresentation(of viewController: NSViewController, from fromViewController: NSViewController) { fatalError() }
}

public protocol NSViewInvalidating {
    static var constraints: NSView.Invalidations.Constraints { get }
    static var display: NSView.Invalidations.Display { get }
    static var intrinsicContentSize: NSView.Invalidations.IntrinsicContentSize { get }
    func invalidate(view: NSView)
    static var layout: NSView.Invalidations.Layout { get }
    static var restorableState: NSView.Invalidations.RestorableState { get }
}
public extension NSViewInvalidating {
    public static var constraints: NSView.Invalidations.Constraints { fatalError() }
    public static var display: NSView.Invalidations.Display { fatalError() }
    public static var intrinsicContentSize: NSView.Invalidations.IntrinsicContentSize { fatalError() }
    public func invalidate(view: NSView) { fatalError() }
    public static var layout: NSView.Invalidations.Layout { fatalError() }
    public static var restorableState: NSView.Invalidations.RestorableState { fatalError() }
}

public protocol NSViewLayerContentScaleDelegate: NSObjectProtocol {
    func layer(_ layer: CALayer, shouldInheritContentsScale newScale: CGFloat, from window: NSWindow) -> Bool
}
public extension NSViewLayerContentScaleDelegate {
    public func layer(_ layer: CALayer, shouldInheritContentsScale newScale: CGFloat, from window: NSWindow) -> Bool { fatalError() }
}

public protocol NSViewToolTipOwner: NSObjectProtocol {
    func view(_ view: NSView, stringForToolTip tag: NSView.ToolTipTag, point: NSPoint, userData data: UnsafeMutableRawPointer?) -> String
}
public extension NSViewToolTipOwner {
    public func view(_ view: NSView, stringForToolTip tag: NSView.ToolTipTag, point: NSPoint, userData data: UnsafeMutableRawPointer?) -> String { fatalError() }
}

@objc(NSVisualEffectView) open class NSVisualEffectView: NSView {
}

public protocol NSWindowRestoration: NSObjectProtocol {
    static func restoreWindow(withIdentifier identifier: NSUserInterfaceItemIdentifier, state: NSCoder) async throws -> NSWindow
    static func restoreWindow(withIdentifier identifier: NSUserInterfaceItemIdentifier, state: NSCoder, completionHandler: @escaping (NSWindow?, (any Error)?) -> Void)
}
public extension NSWindowRestoration {
    public static func restoreWindow(withIdentifier identifier: NSUserInterfaceItemIdentifier, state: NSCoder) async throws -> NSWindow { fatalError() }
    public static func restoreWindow(withIdentifier identifier: NSUserInterfaceItemIdentifier, state: NSCoder, completionHandler: @escaping (NSWindow?, (any Error)?) -> Void) { fatalError() }
}

@objc(NSWindowTab) open class NSWindowTab: NSObject {
}

@objc(NSWindowTabGroup) open class NSWindowTabGroup: NSObject {
}

public enum NSWritingDirection: Int, Hashable {
    case leftToRight
    case natural
    case rightToLeft
}

public enum NSWritingDirectionFormatType: Int, Hashable {
    case embedding
    case override
}

public struct NSWritingToolsAllowedInputOptions: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init(_ rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
}

public enum NSWritingToolsBehavior: Int, Hashable {
    case complete
    case `default`
    case limited
    case none
}

public struct NSWritingToolsResultOptions: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init(_ rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
}

public extension NSAccessibility {
    public struct Action: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ rawValue: String) { self.rawValue = rawValue }
    }

    public struct AnnotationAttributeKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct Attribute: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct FontAttributeKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct Notification: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct NotificationUserInfoKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct OrientationValue: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct ParameterizedAttribute: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct RulerMarkerTypeValue: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct RulerUnitValue: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct SortDirectionValue: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

}

public extension NSAccessibilityCustomRotor {
    @objc(NSAccessibilityCustomRotorItemResult) open class ItemResult: NSObject {
    }

    public enum RotorType: Int, Hashable {
        case annotation
        case any
        case audiograph
        case boldText
        case custom
        case heading
        case headingLevel1
        case headingLevel2
        case headingLevel3
        case headingLevel4
        case headingLevel5
        case headingLevel6
        case image
        case italicText
        case landmark
        case link
        case list
        case misspelledWord
        case table
        case textField
        case underlinedText
        case visitedLink
    }

    public enum SearchDirection: Int, Hashable {
        case next
        case previous
    }

    @objc(NSAccessibilityCustomRotorSearchParameters) open class SearchParameters: NSObject {
    }

}

public extension NSAlert {
    public enum Style: UInt, Hashable {
        case critical
        case informational
        case warning
    }

}

public extension NSAnimation {
    public enum BlockingMode: UInt, Hashable {
        case blocking
        case nonblocking
        case nonblockingThreaded
    }

    public enum Curve: UInt, Hashable {
        case easeIn
        case easeInOut
        case easeOut
        case linear
    }

    public typealias Progress = Float

}

public extension NSAppearance {
    public struct Name: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ rawValue: String) { self.rawValue = rawValue }
    }

}

public extension NSApplication {
    public struct AboutPanelOptionKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct ActivationOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public enum ActivationPolicy: Int, Hashable {
        case accessory
        case prohibited
        case regular
    }

    public enum DelegateReply: UInt, Hashable {
        case cancel
        case failure
        case success
    }

    public struct ModalResponse: RawRepresentable, Hashable {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
        public init(_ rawValue: Int) { self.rawValue = rawValue }
    }

    public typealias ModalSession = OpaquePointer

    public struct OcclusionState: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public struct PresentationOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public enum PrintReply: UInt, Hashable {
        case printingCancelled
        case printingFailure
        case printingReplyLater
        case printingSuccess
    }

    public struct RemoteNotificationType: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public enum RequestUserAttentionType: UInt, Hashable {
        case criticalRequest
        case informationalRequest
    }

    public enum TerminateReply: UInt, Hashable {
        case terminateCancel
        case terminateLater
        case terminateNow
    }

    public struct WindowListOptions: OptionSet, Equatable {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
        public init(_ rawValue: Int) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

}

public extension NSBezierPath {
    public enum ElementType: UInt, Hashable {
        case closePath
        case cubicCurveTo
        case lineTo
        case moveTo
        case quadraticCurveTo
    }

    public enum LineCapStyle: UInt, Hashable {
        case butt
        case round
        case square
    }

    public enum LineJoinStyle: UInt, Hashable {
        case bevel
        case miter
        case round
    }

    public enum WindingRule: UInt, Hashable {
        case evenOdd
        case nonZero
    }

}

public extension NSBitmapImageRep {
    public enum FileType: UInt, Hashable {
        case bmp
        case gif
        case jpeg
        case jpeg2000
        case png
        case tiff
    }

    public struct Format: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public enum LoadStatus: Int, Hashable {
        case completed
        case invalidData
        case readingHeader
        case unexpectedEOF
        case unknownType
        case willNeedAllData
    }

    public struct PropertyKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ rawValue: String) { self.rawValue = rawValue }
    }

    public enum TIFFCompression: UInt, Hashable {
        case ccittfax3
        case ccittfax4
        case jpeg
        case lzw
        case next
        case none
        case oldJPEG
        case packBits
    }

}

public extension NSBox {
    public enum BoxType: UInt, Hashable {
        case custom
        case primary
        case separator
    }

    public enum TitlePosition: UInt, Hashable {
        case aboveBottom
        case aboveTop
        case atBottom
        case atTop
        case belowBottom
        case belowTop
        case noTitle
    }

}

public extension NSBrowser {
    public enum ColumnResizingType: UInt, Hashable {
        case autoColumnResizing
        case noColumnResizing
        case userColumnResizing
    }

    public typealias ColumnsAutosaveName = String

    public enum DropOperation: UInt, Hashable {
        case above
        case on
    }

}

public extension NSButton {
    public enum BezelStyle: UInt, Hashable {
        case accessoryBar
        case accessoryBarAction
        case automatic
        case badge
        case circular
        case disclosure
        case flexiblePush
        case helpButton
        case push
        case pushDisclosure
        case shadowlessSquare
        case smallSquare
        case texturedSquare
        case toolbar
    }

    public enum ButtonType: UInt, Hashable {
        case accelerator
        case momentaryChange
        case momentaryLight
        case momentaryPushIn
        case multiLevelAccelerator
        case onOff
        case pushOnPushOff
        case radio
        case `switch`
        case toggle
    }

    public enum GradientType: UInt, Hashable {
        case concaveStrong
        case concaveWeak
        case convexStrong
        case convexWeak
        case none
    }

}

public extension NSCell {
    public enum Attribute: UInt, Hashable {
        case cellAllowsMixedState
        case cellChangesContents
        case cellDisabled
        case cellEditable
        case cellHasImageHorizontal
        case cellHasImageOnLeftOrBottom
        case cellHasOverlappingImage
        case cellHighlighted
        case cellIsBordered
        case cellIsInsetButton
        case cellLightsByBackground
        case cellLightsByContents
        case cellLightsByGray
        case cellState
        case changeBackgroundCell
        case changeGrayCell
        case pushInCell
    }

    public enum CellType: UInt, Hashable {
        case imageCellType
        case nullCellType
        case textCellType
    }

    public struct HitResult: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public typealias StateValue = NSControl.StateValue

    public struct StyleMask: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

}

public extension NSCollectionView {
    public typealias DecorationElementKind = String

    public enum DropOperation: Int, Hashable {
        case before
        case on
    }

    public enum ScrollDirection: Int, Hashable {
        case horizontal
        case vertical
    }

    public struct ScrollPosition: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public typealias SupplementaryElementKind = String

    public enum UpdateAction: Int, Hashable {
        case delete
        case insert
        case move
        case none
        case reload
    }

}

public extension NSCollectionViewDiffableDataSource {
    public typealias ItemProvider = (NSCollectionView, IndexPath, ItemIdentifierType) -> NSCollectionViewItem?

    public typealias SupplementaryViewProvider = (NSCollectionView, String, IndexPath) -> (any NSView & NSCollectionViewElement)?

}

public extension NSCollectionViewItem {
    public enum HighlightState: Int, Hashable {
        case asDropTarget
        case forDeselection
        case forSelection
        case none
    }

}

public extension NSCollectionViewTransitionLayout {
    public typealias AnimatedKey = String

}

public extension NSColor {
    public enum ColorType: Int, Hashable {
        case catalog
        case componentBased
        case pattern
    }

    public typealias Name = String


    public enum SystemEffect: Int, Hashable {
        case deepPressed
        case disabled
        case none
        case pressed
        case rollover
    }

}

public extension NSColorList {
    public typealias Name = String

}

public extension NSColorPanel {
    public enum Mode: Int, Hashable {
        case CMYK
        case HSB
        case RGB
        case colorList
        case crayon
        case customPalette
        case gray
        case none
        case wheel
    }

    public struct Options: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

}

public extension NSColorSpace {
    public enum Model: Int, Hashable {
        case cmyk
        case deviceN
        case gray
        case indexed
        case lab
        case patterned
        case rgb
        case unknown
    }

}

public extension NSColorWell {
    public enum Style: Int, Hashable {
        case `default`
        case expanded
        case minimal
    }

}

public extension NSComboButton {
    public enum Style: Int, Hashable {
        case split
        case unified
    }

}

public extension NSControl {
    public enum ControlSize: UInt, Hashable {
        case large
        case mini
        case regular
        case small
    }

    public enum ImagePosition: UInt, Hashable {
        case imageAbove
        case imageBelow
        case imageLeading
        case imageLeft
        case imageOnly
        case imageOverlaps
        case imageRight
        case imageTrailing
        case noImage
    }

    public struct StateValue: RawRepresentable, Hashable {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
        public init(_ rawValue: Int) { self.rawValue = rawValue }
    }

}

public extension NSCursor {
    public enum FrameResizeDirection: Int8, Hashable, CaseIterable {
        case inward
        case outward
    }

    public enum FrameResizePosition: UInt, Hashable, CaseIterable {
        case bottom
        case bottomLeft
        case bottomRight
        case left
        case right
        case top
        case topLeft
        case topRight
    }

}

public extension NSCursor.FrameResizeDirection {
    public typealias AllCases = [NSCursor.FrameResizeDirection]

    public typealias RawValue = Int8

    public struct Set: OptionSet, Hashable {
        public let rawValue: Int8
        public init(rawValue: Int8) { self.rawValue = rawValue }
        public init(_ rawValue: Int8) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

}

public extension NSCursor.FrameResizeDirection.Set {
    public typealias ArrayLiteralElement = NSCursor.FrameResizeDirection.Set.Element

    public typealias Element = NSCursor.FrameResizeDirection.Set

    public typealias RawValue = Int8

}

public extension NSCursor.FrameResizePosition {
    public typealias AllCases = [NSCursor.FrameResizePosition]

}

public extension NSCursor.FrameResizeDirection {
}

public extension NSCursor.FrameResizeDirection.Set {
}

public extension NSCursor.FrameResizeDirection.Set {
}

public extension NSCursor.FrameResizePosition {
}

public extension NSDataAsset {
    public typealias Name = String

}

public extension NSDatePicker {
    public struct ElementFlags: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public enum Mode: UInt, Hashable {
        case range
        case single
    }

    public enum Style: UInt, Hashable {
        case clockAndCalendar
        case textField
        case textFieldAndStepper
    }

}

public extension NSDocument {
    public enum ChangeType: UInt, Hashable {
        case changeAutosaved
        case changeCleared
        case changeDiscardable
        case changeDone
        case changeReadOtherContents
        case changeRedone
        case changeUndone
    }

    public enum SaveOperationType: UInt, Hashable {
        case autosaveAsOperation
        case autosaveElsewhereOperation
        case autosaveInPlaceOperation
        case saveAsOperation
        case saveOperation
        case saveToOperation
    }

}

public extension NSDraggingItem {
    public struct ImageComponentKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ rawValue: String) { self.rawValue = rawValue }
    }

}

public extension NSDrawer {
    public enum State: UInt, Hashable {
        case closedState
        case closingState
        case openState
        case openingState
    }

}

public extension NSEvent {
    public struct ButtonMask: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public enum EventSubtype: Int16, Hashable {
        case applicationActivated
        case applicationDeactivated
        case screenChanged
        case touch
        case windowExposed
        case windowMoved
    }

    public struct EventTypeMask: OptionSet, Equatable {
        public let rawValue: UInt64
        public init(rawValue: UInt64) { self.rawValue = rawValue }
        public init(_ rawValue: UInt64) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public enum GestureAxis: Int, Hashable {
        case horizontal
        case none
        case vertical
    }

    public struct Phase: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public enum PointingDeviceType: UInt, Hashable {
        case cursor
        case eraser
        case pen
        case unknown
    }

    public enum PressureBehavior: Int, Hashable {
        case primaryAccelerator
        case primaryClick
        case primaryDeepClick
        case primaryDeepDrag
        case primaryDefault
        case primaryGeneric
        case unknown
    }

    public struct SpecialKey: RawRepresentable, Hashable {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
    }

    public struct SwipeTrackingOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

}

public extension NSEvent.SpecialKey {
    public typealias RawValue = Int

}

public extension NSEvent.SpecialKey {
}

public extension NSFont {
    public struct TextStyle: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct TextStyleOptionKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct Weight: RawRepresentable, Hashable, Comparable {
        public let rawValue: CGFloat
        public init(rawValue: CGFloat) { self.rawValue = rawValue }
        public init(_ rawValue: CGFloat) { self.rawValue = rawValue }
        public static func < (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct Width: RawRepresentable, Hashable, Comparable {
        public let rawValue: CGFloat
        public init(rawValue: CGFloat) { self.rawValue = rawValue }
        public init(_ rawValue: CGFloat) { self.rawValue = rawValue }
        public static func < (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

}

public extension NSFontAssetRequest {
    public struct Options: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

}

public extension NSFontCollection {
    public struct ActionTypeKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct Name: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ rawValue: String) { self.rawValue = rawValue }
    }

    public struct UserInfoKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct Visibility: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

}

public extension NSFontDescriptor {
    public struct AttributeName: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ rawValue: String) { self.rawValue = rawValue }
    }

    public struct FeatureKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ rawValue: String) { self.rawValue = rawValue }
    }

    public struct SymbolicTraits: OptionSet, Equatable {
        public let rawValue: UInt32
        public init(rawValue: UInt32) { self.rawValue = rawValue }
        public init(_ rawValue: UInt32) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public struct SystemDesign: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct TraitKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct VariationKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

}

public extension NSFontPanel {
    public struct ModeMask: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

}

public extension NSGestureRecognizer {
    public enum State: Int, Hashable {
        case began
        case cancelled
        case changed
        case ended
        case failed
        case possible
    }

}

public extension NSGradient {
    public struct DrawingOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

}

public extension NSGraphicsContext {
    public struct AttributeKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct RepresentationFormatName: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

}

public extension NSGridCell {
    public enum Placement: Int, Hashable {
        case center
        case fill
        case inherited
        case leading
        case none
        case trailing
    }

}

public extension NSGridRow {
    public enum Alignment: Int, Hashable {
        case firstBaseline
        case inherited
        case lastBaseline
        case none
    }

}

public extension NSHapticFeedbackManager {
    public enum FeedbackPattern: Int, Hashable {
        case alignment
        case generic
        case levelChange
    }

    public enum PerformanceTime: UInt, Hashable {
        case `default`
        case drawCompleted
        case now
    }

}

public extension NSHelpManager {
    public typealias AnchorName = String

    public typealias BookName = String

    public typealias ContextHelpKey = String

}

public extension NSHorizontalDirection {
    public typealias AllCases = [NSHorizontalDirection]

    public typealias RawValue = Int8

    public struct Set: OptionSet, Hashable {
        public let rawValue: Int8
        public init(rawValue: Int8) { self.rawValue = rawValue }
        public init(_ rawValue: Int8) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

}

public extension NSHorizontalDirection.Set {
    public typealias ArrayLiteralElement = NSHorizontalDirection.Set.Element

    public typealias Element = NSHorizontalDirection.Set

    public typealias RawValue = Int8

}

public extension NSHorizontalDirection.Set {
}

public extension NSImage {
    public enum CacheMode: UInt, Hashable {
        case always
        case bySize
        case `default`
        case never
    }

    public enum DynamicRange: Int, Hashable {
        case constrainedHigh
        case high
        case standard
        case unspecified
    }

    public enum LayoutDirection: Int, Hashable {
        case leftToRight
        case rightToLeft
        case unspecified
    }

    public enum LoadStatus: UInt, Hashable {
        case cancelled
        case completed
        case invalidData
        case readError
        case unexpectedEOF
    }

    public typealias Name = String


    public enum ResizingMode: Int, Hashable {
        case stretch
        case tile
    }

    @objc(NSImageSymbolConfiguration) open class SymbolConfiguration: NSObject {
    }

    public enum SymbolScale: Int, Hashable {
        case large
        case medium
        case small
    }

}

public extension NSImageRep {
    public struct HintKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

}

public extension NSImageView {
    public enum FrameStyle: UInt, Hashable {
        case button
        case grayBezel
        case groove
        case none
        case photo
    }

}

public extension NSLayoutConstraint {
    public struct FormatOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public enum Orientation: Int, Hashable {
        case horizontal
        case vertical
    }

}

public extension NSLayoutManager {
    public struct ControlCharacterAction: OptionSet, Equatable {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
        public init(_ rawValue: Int) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public struct GlyphProperty: OptionSet, Equatable {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
        public init(_ rawValue: Int) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public enum TextLayoutOrientation: Int, Hashable {
        case horizontal
        case vertical
    }

    public enum TypesetterBehavior: Int, Hashable {
        case behavior_10_2
        case behavior_10_2_WithCompatibility
        case behavior_10_3
        case behavior_10_4
        case latestBehavior
        case originalBehavior
    }

}

public extension NSLevelIndicator {
    public enum PlaceholderVisibility: Int, Hashable {
        case always
        case automatic
        case whileEditing
    }

    public enum Style: UInt, Hashable {
        case continuousCapacity
        case discreteCapacity
        case rating
        case relevancy
    }

}

public extension NSMatrix {
    public enum Mode: UInt, Hashable {
        case highlightModeMatrix
        case listModeMatrix
        case radioModeMatrix
        case trackModeMatrix
    }

}

public extension NSMediaLibraryBrowserController {
    public struct Library: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

}

public extension NSMenu {
    public enum PresentationStyle: Int, Hashable {
        case palette
        case regular
    }

    public struct Properties: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public enum SelectionMode: Int, Hashable {
        case automatic
        case selectAny
        case selectOne
    }

}

public extension NSMenuItemBadge {
    public enum BadgeType: Int, Hashable {
        case alerts
        case newItems
        case none
        case updates
    }

}

public extension NSNib {
    public typealias Name = String

}

public extension NSOpenGLContext {
    public enum Parameter: Int, Hashable {
        case currentRendererID
        case gpuFragmentProcessing
        case gpuVertexProcessing
        case hasDrawable
        case mpSwapsInFlight
        case rasterizationEnable
        case reclaimResources
        case stateValidation
        case surfaceBackingSize
        case surfaceOpacity
        case surfaceOrder
        case surfaceSurfaceVolatile
        case swapInterval
        case swapRectangle
        case swapRectangleEnable
    }

}

public extension NSPDFPanel {
    public struct Options: OptionSet, Equatable {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
        public init(_ rawValue: Int) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

}

public extension NSPageController {
    public typealias ObjectIdentifier = String

    public enum TransitionStyle: Int, Hashable {
        case horizontalStrip
        case stackBook
        case stackHistory
    }

}

public extension NSPageLayout {
    public enum Result: Int, Hashable {
        case cancelled
        case changed
    }

}

public extension NSParagraphStyle {
    public struct LineBreakStrategy: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public enum TextTabType: UInt, Hashable {
        case centerTabStopType
        case decimalTabStopType
        case leftTabStopType
        case rightTabStopType
    }

}

public extension NSPasteboard {
    public struct ContentsOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public struct Name: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ rawValue: String) { self.rawValue = rawValue }
    }

    public struct ReadingOptionKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct ReadingOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public struct WritingOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

}

public extension NSPasteboard.PasteboardType {
    public struct FindPanelSearchOptionKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct TextFinderOptionKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

}

public extension NSPathControl {
    public enum Style: Int, Hashable {
        case popUp
        case standard
    }

}

public extension NSPickerTouchBarItem {
    public enum ControlRepresentation: Int, Hashable {
        case automatic
        case collapsed
        case expanded
    }

    public enum SelectionMode: Int, Hashable {
        case momentary
        case selectAny
        case selectOne
    }

}

public extension NSPopUpButton {
    public enum ArrowPosition: UInt, Hashable {
        case arrowAtBottom
        case arrowAtCenter
        case noArrow
    }

}

public extension NSPopover {
    public enum Appearance: Int, Hashable {
        case hud
        case minimal
    }

    public enum Behavior: Int, Hashable {
        case applicationDefined
        case semitransient
        case transient
    }

    public struct CloseReason: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

}

public extension NSPrintInfo {
    public struct AttributeKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ rawValue: String) { self.rawValue = rawValue }
    }

    public struct JobDisposition: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public enum Orientation: UInt, Hashable {
        case landscapeOrientation
        case portraitOrientation
    }

    public enum PaginationMode: UInt, Hashable {
        case automatic
        case clip
        case fit
    }

    public enum PaperOrientation: Int, Hashable {
        case landscape
        case portrait
    }

    public typealias SettingKey = String

}

public extension NSPrintOperation {
    public enum PageOrder: Int, Hashable {
        case ascendingPageOrder
        case descendingPageOrder
        case specialPageOrder
        case unknownPageOrder
    }

    public enum RenderingQuality: Int, Hashable {
        case best
        case responsive
    }

}

public extension NSPrintPanel {
    public struct AccessorySummaryKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct JobStyleHint: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct Options: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public enum Result: Int, Hashable {
        case cancelled
        case printed
    }

}

public extension NSPrinter {
    public struct PaperName: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ rawValue: String) { self.rawValue = rawValue }
    }

    public enum TableStatus: UInt, Hashable {
        case error
        case notFound
        case ok
    }

    public struct TypeName: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ rawValue: String) { self.rawValue = rawValue }
    }

}

public extension NSProgressIndicator {
    public enum Style: UInt, Hashable {
        case bar
        case spinning
    }

}

public extension NSRuleEditor {
    public enum NestingMode: UInt, Hashable {
        case compound
        case list
        case simple
        case single
    }

    public struct PredicatePartKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public enum RowType: UInt, Hashable {
        case compound
        case simple
    }

}

public extension NSRulerView {
    public enum Orientation: UInt, Hashable {
        case horizontalRuler
        case verticalRuler
    }

    public struct UnitName: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ rawValue: String) { self.rawValue = rawValue }
    }

}

public extension NSScrollView {
    public enum Elasticity: Int, Hashable {
        case allowed
        case automatic
        case none
    }

    public enum FindBarPosition: Int, Hashable {
        case aboveContent
        case aboveHorizontalRuler
        case belowContent
    }

}

public extension NSScroller {
    public enum Arrow: UInt, Hashable {
        case decrementArrow
        case incrementArrow
    }

    public enum ArrowPosition: UInt, Hashable {
        case scrollerArrowsMaxEnd
        case scrollerArrowsMinEnd
        case scrollerArrowsNone
    }

    public enum KnobStyle: Int, Hashable {
        case dark
        case `default`
        case light
    }

    public enum Part: UInt, Hashable {
        case decrementLine
        case decrementPage
        case incrementLine
        case incrementPage
        case knob
        case knobSlot
        case noPart
    }

    public enum Style: Int, Hashable {
        case legacy
        case overlay
    }

    public enum UsableParts: UInt, Hashable {
        case allScrollerParts
        case noScrollerParts
        case onlyScrollerArrows
    }

}

public extension NSScrubber {
    public enum Alignment: Int, Hashable {
        case center
        case leading
        case none
        case trailing
    }

    public enum Mode: Int, Hashable {
        case fixed
        case free
    }

}

public extension NSSearchField {
    public typealias RecentsAutosaveName = String

}

public extension NSSegmentedControl {
    public enum Distribution: Int, Hashable {
        case fill
        case fillEqually
        case fillProportionally
        case fit
    }

    public enum Style: Int, Hashable {
        case automatic
        case capsule
        case roundRect
        case rounded
        case separated
        case smallSquare
        case texturedRounded
        case texturedSquare
    }

    public enum SwitchTracking: UInt, Hashable {
        case momentary
        case momentaryAccelerator
        case selectAny
        case selectOne
    }

}

public extension NSSharingService {
    public struct CloudKitOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public struct Name: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ rawValue: String) { self.rawValue = rawValue }
    }

    public enum SharingContentScope: Int, Hashable {
        case full
        case item
        case partial
    }

}

public extension NSSharingServicePicker {
    @objc(NSSharingServicePickerCollaborationModeRestriction) open class CollaborationModeRestriction: NSObject {
    }

}

public extension NSSlider {
    public enum SliderType: UInt, Hashable {
        case circular
        case linear
    }

    public enum TickMarkPosition: UInt, Hashable {
        case above
        case below
    }

}

public extension NSSliderAccessory {
    public struct Width: RawRepresentable, Hashable {
        public let rawValue: CGFloat
        public init(rawValue: CGFloat) { self.rawValue = rawValue }
        public init(_ rawValue: CGFloat) { self.rawValue = rawValue }
    }

}

public extension NSSound {
    public typealias Name = String

    public typealias PlaybackDeviceIdentifier = String


}

public extension NSSpeechSynthesizer {
    public enum Boundary: UInt, Hashable {
        case immediateBoundary
        case sentenceBoundary
        case wordBoundary
    }

    public struct DictionaryKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct SpeechPropertyKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct VoiceAttributeKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct VoiceGender: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct VoiceName: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

}

public extension NSSpeechSynthesizer.SpeechPropertyKey {
    public struct CommandDelimiterKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct ErrorKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct Mode: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct PhonemeInfoKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct StatusKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct SynthesizerInfoKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

}

public extension NSSpeechSynthesizer.SpeechPropertyKey {
}

public extension NSSpellChecker {
    public enum CorrectionIndicatorType: Int, Hashable {
        case `default`
        case guesses
        case reversion
    }

    public enum CorrectionResponse: Int, Hashable {
        case accepted
        case edited
        case ignored
        case none
        case rejected
        case reverted
    }

    public struct OptionKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

}

public extension NSSplitView {
    public typealias AutosaveName = String

    public enum DividerStyle: Int, Hashable {
        case paneSplitter
        case thick
        case thin
    }

}

public extension NSSplitViewItem {
    public enum Behavior: Int, Hashable {
        case contentList
        case `default`
        case inspector
        case sidebar
    }

    public enum CollapseBehavior: Int, Hashable {
        case `default`
        case preferResizingSiblingsWithFixedSplitView
        case preferResizingSplitViewWithFixedSiblings
        case useConstraints
    }

}

public extension NSStackView {
    public enum Distribution: Int, Hashable {
        case equalCentering
        case equalSpacing
        case fill
        case fillEqually
        case fillProportionally
        case gravityAreas
    }

    public enum Gravity: Int, Hashable {
        case bottom
        case center
        case top
    }

    public struct VisibilityPriority: RawRepresentable, Hashable, Comparable {
        public let rawValue: Float
        public init(rawValue: Float) { self.rawValue = rawValue }
        public init(_ rawValue: Float) { self.rawValue = rawValue }
        public static func < (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

}

public extension NSStatusItem {
    public typealias AutosaveName = String

    public struct Behavior: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

}

public extension NSStoryboard {
    public typealias Name = String

    public typealias SceneIdentifier = String

}

public extension NSStoryboardSegue {
    public typealias Identifier = String

}

public extension NSSuggestionItemResponse {
    public enum Highlight: Hashable {
        case automatic
        case firstSelectableItem
    }

    public typealias Item = NSSuggestionItem<SuggestionItemType>

    public typealias ItemSection = NSSuggestionItemSection<SuggestionItemType>

    public enum Phase: Hashable {
        case final
        case intermediate
    }

}

public extension NSSuggestionItemSection {
    public typealias Item = NSSuggestionItem<SuggestionItemType>

}

public extension NSTabView {
    public enum TabPosition: UInt, Hashable {
        case bottom
        case left
        case none
        case right
        case top
    }

    public enum TabType: UInt, Hashable {
        case bottomTabsBezelBorder
        case leftTabsBezelBorder
        case noTabsBezelBorder
        case noTabsLineBorder
        case noTabsNoBorder
        case rightTabsBezelBorder
        case topTabsBezelBorder
    }

    public enum TabViewBorderType: UInt, Hashable {
        case bezel
        case line
        case none
    }

}

public extension NSTabViewController {
    public enum TabStyle: Int, Hashable {
        case segmentedControlOnBottom
        case segmentedControlOnTop
        case toolbar
        case unspecified
    }

}

public extension NSTabViewItem {
    public enum State: UInt, Hashable {
        case backgroundTab
        case pressedTab
        case selectedTab
    }

}

public extension NSTableColumn {
    public struct ResizingOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

}

public extension NSTableView {
    public struct AnimationOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public typealias AutosaveName = String

    public enum ColumnAutoresizingStyle: UInt, Hashable {
        case firstColumnOnlyAutoresizingStyle
        case lastColumnOnlyAutoresizingStyle
        case noColumnAutoresizing
        case reverseSequentialColumnAutoresizingStyle
        case sequentialColumnAutoresizingStyle
        case uniformColumnAutoresizingStyle
    }

    public enum DraggingDestinationFeedbackStyle: Int, Hashable {
        case gap
        case none
        case regular
        case sourceList
    }

    public enum DropOperation: UInt, Hashable {
        case above
        case on
    }

    public struct GridLineStyle: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public enum RowActionEdge: Int, Hashable {
        case leading
        case trailing
    }

    public enum RowSizeStyle: Int, Hashable {
        case custom
        case `default`
        case large
        case medium
        case small
    }

    public enum SelectionHighlightStyle: Int, Hashable {
        case none
        case regular
        case sourceList
    }

    public enum Style: Int, Hashable {
        case automatic
        case fullWidth
        case inset
        case plain
        case sourceList
    }

}

public extension NSTableViewDiffableDataSource {
    public typealias CellProvider = (NSTableView, NSTableColumn, Int, ItemIdentifierType) -> NSView

    public typealias RowProvider = (NSTableView, Int, AnyHashable) -> NSTableRowView

    public typealias SectionHeaderViewProvider = (NSTableView, Int, SectionIdentifierType) -> NSView

}

public extension NSTableViewRowAction {
    public enum Style: Int, Hashable {
        case destructive
        case regular
    }

}

public extension NSTextBlock {
    public enum Dimension: UInt, Hashable {
        case height
        case maximumHeight
        case maximumWidth
        case minimumHeight
        case minimumWidth
        case width
    }

    public enum Layer: Int, Hashable {
        case border
        case margin
        case padding
    }

    public enum ValueType: UInt, Hashable {
        case absoluteValueType
        case percentageValueType
    }

    public enum VerticalAlignment: UInt, Hashable {
        case baselineAlignment
        case bottomAlignment
        case middleAlignment
        case topAlignment
    }

}

public extension NSTextContentManager {
    public struct EnumerationOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

}

public extension NSTextField {
    public enum BezelStyle: UInt, Hashable {
        case roundedBezel
        case squareBezel
    }

}

public extension NSTextFinder {
    public enum Action: Int, Hashable {
        case hideFindInterface
        case hideReplaceInterface
        case nextMatch
        case previousMatch
        case replace
        case replaceAll
        case replaceAllInSelection
        case replaceAndFind
        case selectAll
        case selectAllInSelection
        case setSearchString
        case showFindInterface
        case showReplaceInterface
    }

    public enum MatchingType: Int, Hashable {
        case contains
        case endsWith
        case fullWord
        case startsWith
    }

}

public extension NSTextInsertionIndicator {
    public struct AutomaticModeOptions: OptionSet, Equatable {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
        public init(_ rawValue: Int) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public enum DisplayMode: Int, Hashable {
        case automatic
        case hidden
        case visible
    }

}

public extension NSTextLayoutFragment {
    public struct EnumerationOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public enum State: UInt, Hashable {
        case calculatedUsageBounds
        case estimatedUsageBounds
        case layoutAvailable
        case none
    }

}

public extension NSTextLayoutManager {
    public struct SegmentOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public enum SegmentType: Int, Hashable {
        case highlight
        case selection
        case standard
    }

}

public extension NSTextList {
    public struct MarkerFormat: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ rawValue: String) { self.rawValue = rawValue }
    }

    public struct Options: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

}

public extension NSTextSelection {
    public enum Affinity: Int, Hashable {
        case downstream
        case upstream
    }

    public enum Granularity: Int, Hashable {
        case character
        case line
        case paragraph
        case sentence
        case word
    }

}

public extension NSTextSelectionNavigation {
    public enum Destination: Int, Hashable {
        case character
        case container
        case document
        case line
        case paragraph
        case sentence
        case word
    }

    public enum Direction: Int, Hashable {
        case backward
        case down
        case forward
        case left
        case right
        case up
    }

    public enum LayoutOrientation: Int, Hashable {
        case horizontal
        case vertical
    }

    public struct Modifier: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public enum WritingDirection: Int, Hashable {
        case leftToRight
        case rightToLeft
    }

}

public extension NSTextSuggestionsDelegate {
    public typealias Item = NSSuggestionItem<Self.SuggestionItemType>

    public typealias ItemResponse = NSSuggestionItemResponse<Self.SuggestionItemType>

    public typealias ItemSection = NSSuggestionItemSection<Self.SuggestionItemType>

}

public extension NSTextTab {
    public struct OptionKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

}

public extension NSTextTable {
    public enum LayoutAlgorithm: UInt, Hashable {
        case automaticLayoutAlgorithm
        case fixedLayoutAlgorithm
    }

}

public extension NSTokenField {
    public enum TokenStyle: UInt, Hashable {
        case `default`
        case none
        case plainSquared
        case rounded
        case squared
    }

}

public extension NSToolbar {
    public enum DisplayMode: UInt, Hashable {
        case `default`
        case iconAndLabel
        case iconOnly
        case labelOnly
    }

    public typealias Identifier = String

    public enum SizeMode: UInt, Hashable {
        case `default`
        case regular
        case small
    }

}

public extension NSToolbarItem {
    public struct Identifier: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(_ rawValue: String) { self.rawValue = rawValue }
    }

    public struct VisibilityPriority: RawRepresentable, Hashable, Comparable {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
        public init(_ rawValue: Int) { self.rawValue = rawValue }
        public static func < (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

}

public extension NSToolbarItemGroup {
    public enum ControlRepresentation: Int, Hashable {
        case automatic
        case collapsed
        case expanded
    }

    public enum SelectionMode: Int, Hashable {
        case momentary
        case selectAny
        case selectOne
    }

}

public extension NSTouch {
    public struct Phase: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public enum TouchType: Int, Hashable {
        case direct
        case indirect
    }

    public struct TouchTypeMask: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

}

public extension NSTrackingArea {
    struct Options: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
        public static let mouseEnteredAndExited = Options(rawValue: 1)
        public static let mouseMoved = Options(rawValue: 2)
        public static let cursorUpdate = Options(rawValue: 4)
        public static let activeWhenFirstResponder = Options(rawValue: 16)
        public static let activeInKeyWindow = Options(rawValue: 32)
        public static let activeInActiveApp = Options(rawValue: 64)
        public static let activeAlways = Options(rawValue: 128)
        public static let assumeInside = Options(rawValue: 256)
        public static let inVisibleRect = Options(rawValue: 512)
        public static let enabledDuringMouseDrag = Options(rawValue: 1024)
    }

}

public extension NSVerticalDirection {
    public typealias AllCases = [NSVerticalDirection]

    public typealias RawValue = Int8

    public struct Set: OptionSet, Hashable {
        public let rawValue: Int8
        public init(rawValue: Int8) { self.rawValue = rawValue }
        public init(_ rawValue: Int8) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

}

public extension NSVerticalDirection.Set {
    public typealias ArrayLiteralElement = NSVerticalDirection.Set.Element

    public typealias Element = NSVerticalDirection.Set

    public typealias RawValue = Int8

}

public extension NSVerticalDirection.Set {
}

public extension NSView {
    public struct AutoresizingMask: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public enum BackgroundStyle: Int, Hashable {
        case emphasized
        case lowered
        case normal
        case raised
    }

    public struct DefinitionOptionKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct DefinitionPresentationType: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct FullScreenModeOptionKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct Invalidating<Value, InvalidationType> where Value : Equatable, InvalidationType : NSViewInvalidating {
    }

    public enum Invalidations {
    }

    public enum LayerContentsPlacement: Int, Hashable {
        case bottom
        case bottomLeft
        case bottomRight
        case center
        case left
        case right
        case scaleAxesIndependently
        case scaleProportionallyToFill
        case scaleProportionallyToFit
        case top
        case topLeft
        case topRight
    }

    public typealias ToolTipTag = Int

    public typealias TrackingRectTag = Int

}

public extension NSView.Invalidations {
    public struct Constraints {
        public init() {}
    }

    public struct Display {
        public init() {}
    }

    public struct IntrinsicContentSize {
        public init() {}
    }

    public struct Layout {
        public init() {}
    }

    public struct RestorableState {
        public init() {}
    }

    public struct Tuple<Invalidation1, Invalidation2>: NSViewInvalidating where Invalidation1 : NSViewInvalidating, Invalidation2 : NSViewInvalidating {
    }

}

public extension NSView.Invalidations {
}

public extension NSViewAnimation {
    public struct EffectName: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct Key: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

}

public extension NSViewController {
    public struct TransitionOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public struct ViewLoading<Value> {
        public init() {}
    }

}

public extension NSVisualEffectView {
    public enum BlendingMode: Int, Hashable {
        case behindWindow
        case withinWindow
    }

    public enum Material: Int, Hashable {
        case appearanceBased
        case contentBackground
        case dark
        case fullScreenUI
        case headerView
        case hudWindow
        case light
        case mediumLight
        case menu
        case popover
        case selection
        case sheet
        case sidebar
        case titlebar
        case toolTip
        case ultraDark
        case underPageBackground
        case underWindowBackground
        case windowBackground
    }

    public enum State: Int, Hashable {
        case active
        case followsWindowActiveState
        case inactive
    }

}

public extension NSWindow {
    public enum AnimationBehavior: Int, Hashable {
        case alertPanel
        case `default`
        case documentWindow
        case none
        case utilityWindow
    }

    public enum BackingLocation: UInt, Hashable {
        case `default`
        case mainMemory
        case videoMemory
    }

    public enum BackingStoreType: UInt, Hashable {
        case buffered
        case nonretained
        case retained
    }

    public enum ButtonType: UInt, Hashable {
        case closeButton
        case documentIconButton
        case documentVersionsButton
        case miniaturizeButton
        case toolbarButton
        case zoomButton
    }

    public struct CollectionBehavior: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public enum Depth: Int32, Hashable {
        case onehundredtwentyeightBitRGB
        case sixtyfourBitRGB
        case twentyfourBitRGB
    }

    public typealias FrameAutosaveName = String

    public struct Level: RawRepresentable, Hashable, Comparable {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
        public init(_ rawValue: Int) { self.rawValue = rawValue }
        public static func < (lhs: Self, rhs: Self) -> Bool { fatalError() }
    }

    public struct NumberListOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public struct OcclusionState: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public enum OrderingMode: Int, Hashable {
        case above
        case below
        case out
    }

    public typealias PersistableFrameDescriptor = String

    public enum SelectionDirection: UInt, Hashable {
        case directSelection
        case selectingNext
        case selectingPrevious
    }

    public enum SharingType: UInt, Hashable {
        case none
        case readOnly
    }

    public struct StyleMask: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public typealias TabbingIdentifier = String

    public enum TabbingMode: Int, Hashable {
        case automatic
        case disallowed
        case preferred
    }

    public enum TitleVisibility: Int, Hashable {
        case hidden
        case visible
    }

    public enum ToolbarStyle: Int, Hashable {
        case automatic
        case expanded
        case preference
        case unified
        case unifiedCompact
    }

    public enum UserTabbingPreference: Int, Hashable {
        case always
        case inFullScreen
        case manual
    }

}

public extension NSWindowController {
    public struct WindowLoading<Value> {
        public init() {}
    }

}

public extension NSWorkspace {
    @objc(NSWorkspaceAuthorization) open class Authorization: NSObject {
    }

    public enum AuthorizationType: Int, Hashable {
        case createSymbolicLink
        case replaceFile
        case setAttributes
    }

    public struct DesktopImageOptionKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct FileOperationName: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct IconCreationOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    public struct LaunchConfigurationKey: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
    }

    public struct LaunchOptions: OptionSet, Equatable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init(_ rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.rawValue = 0 }
        public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v = Self().rawValue; for e in sequence { v |= e.rawValue }; self.init(rawValue: v) }
    }

    @objc(NSWorkspaceOpenConfiguration) open class OpenConfiguration: NSObject {
    }

}

public extension NSATSTypesetter {
    public class var shared: NSATSTypesetter { fatalError() }
}

public extension NSAccessibility.Action {
    public static var cancel: NSAccessibility.Action { fatalError() }
    public static var confirm: NSAccessibility.Action { fatalError() }
    public static var decrement: NSAccessibility.Action { fatalError() }
    public static var delete: NSAccessibility.Action { fatalError() }
    public var description: String? { get { fatalError() } }
    public static var increment: NSAccessibility.Action { fatalError() }
    public static var pick: NSAccessibility.Action { fatalError() }
    public static var press: NSAccessibility.Action { fatalError() }
    public static var raise: NSAccessibility.Action { fatalError() }
    public static var showAlternateUI: NSAccessibility.Action { fatalError() }
    public static var showDefaultUI: NSAccessibility.Action { fatalError() }
    public static var showMenu: NSAccessibility.Action { fatalError() }
}

public extension NSAccessibility.AnnotationAttributeKey {
    public static var element: NSAccessibility.AnnotationAttributeKey { fatalError() }
    public static var label: NSAccessibility.AnnotationAttributeKey { fatalError() }
    public static var location: NSAccessibility.AnnotationAttributeKey { fatalError() }
}

public extension NSAccessibility.Attribute {
    public static var activationPoint: NSAccessibility.Attribute { fatalError() }
    public static var allowedValues: NSAccessibility.Attribute { fatalError() }
    public static var alternateUIVisible: NSAccessibility.Attribute { fatalError() }
    public static var cancelButton: NSAccessibility.Attribute { fatalError() }
    public static var children: NSAccessibility.Attribute { fatalError() }
    public static var clearButton: NSAccessibility.Attribute { fatalError() }
    public static var closeButton: NSAccessibility.Attribute { fatalError() }
    public static var columnCount: NSAccessibility.Attribute { fatalError() }
    public static var columnHeaderUIElements: NSAccessibility.Attribute { fatalError() }
    public static var columnIndexRange: NSAccessibility.Attribute { fatalError() }
    public static var columnTitles: NSAccessibility.Attribute { fatalError() }
    public static var columns: NSAccessibility.Attribute { fatalError() }
    public static var containsProtectedContent: NSAccessibility.Attribute { fatalError() }
    public static var contents: NSAccessibility.Attribute { fatalError() }
    public static var criticalValue: NSAccessibility.Attribute { fatalError() }
    public static var decrementButton: NSAccessibility.Attribute { fatalError() }
    public static var defaultButton: NSAccessibility.Attribute { fatalError() }
    public static var description: NSAccessibility.Attribute { fatalError() }
    public static var disclosedByRow: NSAccessibility.Attribute { fatalError() }
    public static var disclosedRows: NSAccessibility.Attribute { fatalError() }
    public static var disclosing: NSAccessibility.Attribute { fatalError() }
    public static var disclosureLevel: NSAccessibility.Attribute { fatalError() }
    public static var document: NSAccessibility.Attribute { fatalError() }
    public static var edited: NSAccessibility.Attribute { fatalError() }
    public static var enabled: NSAccessibility.Attribute { fatalError() }
    public static var expanded: NSAccessibility.Attribute { fatalError() }
    public static var extrasMenuBar: NSAccessibility.Attribute { fatalError() }
    public static var filename: NSAccessibility.Attribute { fatalError() }
    public static var focused: NSAccessibility.Attribute { fatalError() }
    public static var focusedUIElement: NSAccessibility.Attribute { fatalError() }
    public static var focusedWindow: NSAccessibility.Attribute { fatalError() }
    public static var frontmost: NSAccessibility.Attribute { fatalError() }
    public static var fullScreenButton: NSAccessibility.Attribute { fatalError() }
    public static var growArea: NSAccessibility.Attribute { fatalError() }
    public static var handles: NSAccessibility.Attribute { fatalError() }
    public static var header: NSAccessibility.Attribute { fatalError() }
    public static var help: NSAccessibility.Attribute { fatalError() }
    public static var hidden: NSAccessibility.Attribute { fatalError() }
    public static var horizontalScrollBar: NSAccessibility.Attribute { fatalError() }
    public static var horizontalUnitDescription: NSAccessibility.Attribute { fatalError() }
    public static var horizontalUnits: NSAccessibility.Attribute { fatalError() }
    public static var identifier: NSAccessibility.Attribute { fatalError() }
    public static var incrementButton: NSAccessibility.Attribute { fatalError() }
    public static var index: NSAccessibility.Attribute { fatalError() }
    public static var insertionPointLineNumber: NSAccessibility.Attribute { fatalError() }
    public static var labelUIElements: NSAccessibility.Attribute { fatalError() }
    public static var labelValue: NSAccessibility.Attribute { fatalError() }
    public static var linkedUIElements: NSAccessibility.Attribute { fatalError() }
    public static var main: NSAccessibility.Attribute { fatalError() }
    public static var mainWindow: NSAccessibility.Attribute { fatalError() }
    public static var markerGroupUIElement: NSAccessibility.Attribute { fatalError() }
    public static var markerType: NSAccessibility.Attribute { fatalError() }
    public static var markerTypeDescription: NSAccessibility.Attribute { fatalError() }
    public static var markerUIElements: NSAccessibility.Attribute { fatalError() }
    public static var markerValues: NSAccessibility.Attribute { fatalError() }
    public static var matteContentUIElement: NSAccessibility.Attribute { fatalError() }
    public static var matteHole: NSAccessibility.Attribute { fatalError() }
    public static var maxValue: NSAccessibility.Attribute { fatalError() }
    public static var menuBar: NSAccessibility.Attribute { fatalError() }
    public static var minValue: NSAccessibility.Attribute { fatalError() }
    public static var minimizeButton: NSAccessibility.Attribute { fatalError() }
    public static var minimized: NSAccessibility.Attribute { fatalError() }
    public static var modal: NSAccessibility.Attribute { fatalError() }
    public static var nextContents: NSAccessibility.Attribute { fatalError() }
    public static var numberOfCharacters: NSAccessibility.Attribute { fatalError() }
    public static var orderedByRow: NSAccessibility.Attribute { fatalError() }
    public static var orientation: NSAccessibility.Attribute { fatalError() }
    public static var overflowButton: NSAccessibility.Attribute { fatalError() }
    public static var parent: NSAccessibility.Attribute { fatalError() }
    public static var placeholderValue: NSAccessibility.Attribute { fatalError() }
    public static var position: NSAccessibility.Attribute { fatalError() }
    public static var previousContents: NSAccessibility.Attribute { fatalError() }
    public static var proxy: NSAccessibility.Attribute { fatalError() }
    public static var required: NSAccessibility.Attribute { fatalError() }
    public static var role: NSAccessibility.Attribute { fatalError() }
    public static var roleDescription: NSAccessibility.Attribute { fatalError() }
    public static var rowCount: NSAccessibility.Attribute { fatalError() }
    public static var rowHeaderUIElements: NSAccessibility.Attribute { fatalError() }
    public static var rowIndexRange: NSAccessibility.Attribute { fatalError() }
    public static var rows: NSAccessibility.Attribute { fatalError() }
    public static var searchButton: NSAccessibility.Attribute { fatalError() }
    public static var searchMenu: NSAccessibility.Attribute { fatalError() }
    public static var selected: NSAccessibility.Attribute { fatalError() }
    public static var selectedCells: NSAccessibility.Attribute { fatalError() }
    public static var selectedChildren: NSAccessibility.Attribute { fatalError() }
    public static var selectedColumns: NSAccessibility.Attribute { fatalError() }
    public static var selectedRows: NSAccessibility.Attribute { fatalError() }
    public static var selectedText: NSAccessibility.Attribute { fatalError() }
    public static var selectedTextRange: NSAccessibility.Attribute { fatalError() }
    public static var selectedTextRanges: NSAccessibility.Attribute { fatalError() }
    public static var servesAsTitleForUIElements: NSAccessibility.Attribute { fatalError() }
    public static var sharedCharacterRange: NSAccessibility.Attribute { fatalError() }
    public static var sharedFocusElements: NSAccessibility.Attribute { fatalError() }
    public static var sharedTextUIElements: NSAccessibility.Attribute { fatalError() }
    public static var shownMenu: NSAccessibility.Attribute { fatalError() }
    public static var size: NSAccessibility.Attribute { fatalError() }
    public static var sortDirection: NSAccessibility.Attribute { fatalError() }
    public static var splitters: NSAccessibility.Attribute { fatalError() }
    public static var subrole: NSAccessibility.Attribute { fatalError() }
    public static var tabs: NSAccessibility.Attribute { fatalError() }
    public static var title: NSAccessibility.Attribute { fatalError() }
    public static var titleUIElement: NSAccessibility.Attribute { fatalError() }
    public static var toolbarButton: NSAccessibility.Attribute { fatalError() }
    public static var topLevelUIElement: NSAccessibility.Attribute { fatalError() }
    public static var unitDescription: NSAccessibility.Attribute { fatalError() }
    public static var units: NSAccessibility.Attribute { fatalError() }
    public static var url: NSAccessibility.Attribute { fatalError() }
    public static var value: NSAccessibility.Attribute { fatalError() }
    public static var valueDescription: NSAccessibility.Attribute { fatalError() }
    public static var verticalScrollBar: NSAccessibility.Attribute { fatalError() }
    public static var verticalUnitDescription: NSAccessibility.Attribute { fatalError() }
    public static var verticalUnits: NSAccessibility.Attribute { fatalError() }
    public static var visibleCells: NSAccessibility.Attribute { fatalError() }
    public static var visibleCharacterRange: NSAccessibility.Attribute { fatalError() }
    public static var visibleChildren: NSAccessibility.Attribute { fatalError() }
    public static var visibleColumns: NSAccessibility.Attribute { fatalError() }
    public static var visibleRows: NSAccessibility.Attribute { fatalError() }
    public static var warningValue: NSAccessibility.Attribute { fatalError() }
    public static var window: NSAccessibility.Attribute { fatalError() }
    public static var windows: NSAccessibility.Attribute { fatalError() }
    public static var zoomButton: NSAccessibility.Attribute { fatalError() }
}

public extension NSAccessibility.FontAttributeKey {
    public static var fontFamily: NSAccessibility.FontAttributeKey { fatalError() }
    public static var fontName: NSAccessibility.FontAttributeKey { fatalError() }
    public static var fontSize: NSAccessibility.FontAttributeKey { fatalError() }
    public static var visibleName: NSAccessibility.FontAttributeKey { fatalError() }
}

public extension NSAccessibility.Notification {
    public static var announcementRequested: NSAccessibility.Notification { fatalError() }
    public static var applicationActivated: NSAccessibility.Notification { fatalError() }
    public static var applicationDeactivated: NSAccessibility.Notification { fatalError() }
    public static var applicationHidden: NSAccessibility.Notification { fatalError() }
    public static var applicationShown: NSAccessibility.Notification { fatalError() }
    public static var created: NSAccessibility.Notification { fatalError() }
    public static var drawerCreated: NSAccessibility.Notification { fatalError() }
    public static var focusedUIElementChanged: NSAccessibility.Notification { fatalError() }
    public static var focusedWindowChanged: NSAccessibility.Notification { fatalError() }
    public static var helpTagCreated: NSAccessibility.Notification { fatalError() }
    public static var layoutChanged: NSAccessibility.Notification { fatalError() }
    public static var mainWindowChanged: NSAccessibility.Notification { fatalError() }
    public static var moved: NSAccessibility.Notification { fatalError() }
    public static var resized: NSAccessibility.Notification { fatalError() }
    public static var rowCollapsed: NSAccessibility.Notification { fatalError() }
    public static var rowCountChanged: NSAccessibility.Notification { fatalError() }
    public static var rowExpanded: NSAccessibility.Notification { fatalError() }
    public static var selectedCellsChanged: NSAccessibility.Notification { fatalError() }
    public static var selectedChildrenChanged: NSAccessibility.Notification { fatalError() }
    public static var selectedChildrenMoved: NSAccessibility.Notification { fatalError() }
    public static var selectedColumnsChanged: NSAccessibility.Notification { fatalError() }
    public static var selectedRowsChanged: NSAccessibility.Notification { fatalError() }
    public static var selectedTextChanged: NSAccessibility.Notification { fatalError() }
    public static var sheetCreated: NSAccessibility.Notification { fatalError() }
    public static var titleChanged: NSAccessibility.Notification { fatalError() }
    public static var uiElementDestroyed: NSAccessibility.Notification { fatalError() }
    public static var unitsChanged: NSAccessibility.Notification { fatalError() }
    public static var valueChanged: NSAccessibility.Notification { fatalError() }
    public static var windowCreated: NSAccessibility.Notification { fatalError() }
    public static var windowDeminiaturized: NSAccessibility.Notification { fatalError() }
    public static var windowMiniaturized: NSAccessibility.Notification { fatalError() }
    public static var windowMoved: NSAccessibility.Notification { fatalError() }
    public static var windowResized: NSAccessibility.Notification { fatalError() }
}

public extension NSAccessibility.NotificationUserInfoKey {
    public static var announcement: NSAccessibility.NotificationUserInfoKey { fatalError() }
    public static var priority: NSAccessibility.NotificationUserInfoKey { fatalError() }
    public static var uiElements: NSAccessibility.NotificationUserInfoKey { fatalError() }
}

public extension NSAccessibility.OrientationValue {
    public static var horizontal: NSAccessibility.OrientationValue { fatalError() }
    public static var unknown: NSAccessibility.OrientationValue { fatalError() }
    public static var vertical: NSAccessibility.OrientationValue { fatalError() }
}

public extension NSAccessibility.ParameterizedAttribute {
    public static var attributedStringForRange: NSAccessibility.ParameterizedAttribute { fatalError() }
    public static var boundsForRange: NSAccessibility.ParameterizedAttribute { fatalError() }
    public static var cellForColumnAndRow: NSAccessibility.ParameterizedAttribute { fatalError() }
    public static var layoutPointForScreenPoint: NSAccessibility.ParameterizedAttribute { fatalError() }
    public static var layoutSizeForScreenSize: NSAccessibility.ParameterizedAttribute { fatalError() }
    public static var lineForIndex: NSAccessibility.ParameterizedAttribute { fatalError() }
    public static var rangeForIndex: NSAccessibility.ParameterizedAttribute { fatalError() }
    public static var rangeForLine: NSAccessibility.ParameterizedAttribute { fatalError() }
    public static var rangeForPosition: NSAccessibility.ParameterizedAttribute { fatalError() }
    public static var rtfForRange: NSAccessibility.ParameterizedAttribute { fatalError() }
    public static var screenPointForLayoutPoint: NSAccessibility.ParameterizedAttribute { fatalError() }
    public static var screenSizeForLayoutSize: NSAccessibility.ParameterizedAttribute { fatalError() }
    public static var stringForRange: NSAccessibility.ParameterizedAttribute { fatalError() }
    public static var styleRangeForIndex: NSAccessibility.ParameterizedAttribute { fatalError() }
}

public extension NSAccessibility.RulerMarkerTypeValue {
    public static var centerTabStop: NSAccessibility.RulerMarkerTypeValue { fatalError() }
    public static var decimalTabStop: NSAccessibility.RulerMarkerTypeValue { fatalError() }
    public static var firstLineIndent: NSAccessibility.RulerMarkerTypeValue { fatalError() }
    public static var headIndent: NSAccessibility.RulerMarkerTypeValue { fatalError() }
    public static var leftTabStop: NSAccessibility.RulerMarkerTypeValue { fatalError() }
    public static var rightTabStop: NSAccessibility.RulerMarkerTypeValue { fatalError() }
    public static var tailIndent: NSAccessibility.RulerMarkerTypeValue { fatalError() }
    public static var unknown: NSAccessibility.RulerMarkerTypeValue { fatalError() }
}

public extension NSAccessibility.RulerUnitValue {
    public static var centimeters: NSAccessibility.RulerUnitValue { fatalError() }
    public static var inches: NSAccessibility.RulerUnitValue { fatalError() }
    public static var picas: NSAccessibility.RulerUnitValue { fatalError() }
    public static var points: NSAccessibility.RulerUnitValue { fatalError() }
    public static var unknown: NSAccessibility.RulerUnitValue { fatalError() }
}

public extension NSAccessibility.SortDirectionValue {
    public static var ascending: NSAccessibility.SortDirectionValue { fatalError() }
    public static var descending: NSAccessibility.SortDirectionValue { fatalError() }
    public static var unknown: NSAccessibility.SortDirectionValue { fatalError() }
}

public extension NSAccessibilityAnnotationPosition {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSAccessibilityCustomAction {
    public var handler: (() -> Bool)? { get { fatalError() } set { fatalError() } }
    public convenience init(name: String, handler: (() -> Bool)?) { fatalError() }
    public convenience init(name: String, target: NSObjectProtocol, selector: Selector) { fatalError() }
    public var name: String { get { fatalError() } set { fatalError() } }
    public var selector: Selector? { get { fatalError() } set { fatalError() } }
    public var target: (NSObjectProtocol)? { get { fatalError() } set { fatalError() } }
}

public extension NSAccessibilityCustomRotor {
    public convenience init(label: String, itemSearchDelegate: NSAccessibilityCustomRotorItemSearchDelegate) { fatalError() }
    public convenience init(rotorType: NSAccessibilityCustomRotor.RotorType, itemSearchDelegate: NSAccessibilityCustomRotorItemSearchDelegate) { fatalError() }
    public var itemLoadingDelegate: (NSAccessibilityElementLoading)? { get { fatalError() } set { fatalError() } }
    public var itemSearchDelegate: (NSAccessibilityCustomRotorItemSearchDelegate)? { get { fatalError() } set { fatalError() } }
    public var label: String { get { fatalError() } set { fatalError() } }
    public var type: NSAccessibilityCustomRotor.RotorType { get { fatalError() } set { fatalError() } }
}

public extension NSAccessibilityCustomRotor.ItemResult {
    public var customLabel: String? { get { fatalError() } set { fatalError() } }
    public convenience init(itemLoadingToken: NSAccessibilityLoadingToken, customLabel: String) { fatalError() }
    public convenience init(targetElement: NSAccessibilityElementProtocol) { fatalError() }
    public var itemLoadingToken: NSAccessibilityLoadingToken? { get { fatalError() } }
    public var targetElement: (NSAccessibilityElementProtocol)? { get { fatalError() } }
    public var targetRange: NSRange { get { fatalError() } set { fatalError() } }
}

public extension NSAccessibilityCustomRotor.RotorType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSAccessibilityCustomRotor.SearchDirection {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSAccessibilityCustomRotor.SearchParameters {
    public var currentItem: NSAccessibilityCustomRotor.ItemResult? { get { fatalError() } set { fatalError() } }
    public var filterString: String { get { fatalError() } set { fatalError() } }
    public var searchDirection: NSAccessibilityCustomRotor.SearchDirection { get { fatalError() } set { fatalError() } }
}

public extension NSAccessibilityElement {
    public func accessibilityAddChildElement(_ childElement: NSAccessibilityElement) { fatalError() }
    public func accessibilityFrameInParentSpace() -> NSRect { fatalError() }
    public class func element(withRole role: NSAccessibility.Role, frame: NSRect, label: String?, parent: Any?) -> Any { fatalError() }
    public func setAccessibilityFrameInParentSpace(_ accessibilityFrameInParentSpace: NSRect) { fatalError() }
}

public extension NSAccessibilityOrientation {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSAccessibilityPriorityLevel {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSAccessibilityRulerMarkerType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSAccessibilitySortDirection {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSAccessibilityUnits {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSAdaptiveImageGlyph {
    public var contentDescription: String { get { fatalError() } }
    public var contentIdentifier: String { get { fatalError() } }
    public class var contentType: UTType { fatalError() }
    public var imageContent: Data { get { fatalError() } }
    public convenience init(_ adaptiveImageGlypth: Any) { fatalError() }
    public convenience init(coder: NSCoder) { fatalError() }
    public convenience init(imageContent: Data) { fatalError() }
}

public extension NSAlert {
    public func beginSheetModal(for sheetWindow: NSWindow) async -> NSApplication.ModalResponse { fatalError() }
    public func beginSheetModal(for window: NSWindow, modalDelegate delegate: Any?, didEnd didEndSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) { fatalError() }
    public var delegate: (NSAlertDelegate)? { get { fatalError() } set { fatalError() } }
    public var helpAnchor: NSHelpManager.AnchorName? { get { fatalError() } set { fatalError() } }
    public var icon: NSImage! { get { fatalError() } set { fatalError() } }
    public convenience init(error: any Error) { fatalError() }
    public var showsHelp: Bool { get { fatalError() } set { fatalError() } }
    public var window: NSWindow { get { fatalError() } }
}

public extension NSAlert.Style {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSAlignmentFeedbackFilter {
    public func alignmentFeedbackTokenForHorizontalMovement(in view: NSView?, previousX: CGFloat, alignedX: CGFloat, defaultX: CGFloat) -> (NSAlignmentFeedbackToken)? { fatalError() }
    public func alignmentFeedbackTokenForMovement(in view: NSView?, previousPoint: NSPoint, alignedPoint: NSPoint, defaultPoint: NSPoint) -> (NSAlignmentFeedbackToken)? { fatalError() }
    public func alignmentFeedbackTokenForVerticalMovement(in view: NSView?, previousY: CGFloat, alignedY: CGFloat, defaultY: CGFloat) -> (NSAlignmentFeedbackToken)? { fatalError() }
    public class var inputEventMask: NSEvent.EventTypeMask { fatalError() }
    public func performFeedback(_ alignmentFeedbackTokens: [NSAlignmentFeedbackToken], performanceTime: NSHapticFeedbackManager.PerformanceTime) { fatalError() }
    public func update(with event: NSEvent) { fatalError() }
    public func update(withPanRecognizer panRecognizer: NSPanGestureRecognizer) { fatalError() }
}

public extension NSAnimation {
    public func addProgressMark(_ progressMark: NSAnimation.Progress) { fatalError() }
    public var animationBlockingMode: NSAnimation.BlockingMode { get { fatalError() } set { fatalError() } }
    public var animationCurve: NSAnimation.Curve { get { fatalError() } set { fatalError() } }
    public func clearStart() { fatalError() }
    public func clearStop() { fatalError() }
    public var currentProgress: NSAnimation.Progress { get { fatalError() } set { fatalError() } }
    public var currentValue: Float { get { fatalError() } }
    public var delegate: (NSAnimationDelegate)? { get { fatalError() } set { fatalError() } }
    public var duration: TimeInterval { get { fatalError() } set { fatalError() } }
    public var frameRate: Float { get { fatalError() } set { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(duration: TimeInterval, animationCurve: NSAnimation.Curve) { fatalError() }
    public var isAnimating: Bool { get { fatalError() } }
    public class var progressMarkNotification: NSNotification.Name { fatalError() }
    public class var progressMarkUserInfoKey: String { fatalError() }
    public var progressMarks: [NSNumber] { get { fatalError() } set { fatalError() } }
    public func removeProgressMark(_ progressMark: NSAnimation.Progress) { fatalError() }
    public var runLoopModesForAnimating: [RunLoop.Mode]? { get { fatalError() } }
    public func start() { fatalError() }
    public func start(when animation: NSAnimation, reachesProgress startProgress: NSAnimation.Progress) { fatalError() }
    public func stop() { fatalError() }
    public func stop(when animation: NSAnimation, reachesProgress stopProgress: NSAnimation.Progress) { fatalError() }
}

public extension NSAnimation.BlockingMode {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSAnimation.Curve {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSAnimationContext {
    public var allowsImplicitAnimation: Bool { get { fatalError() } set { fatalError() } }
    public class func beginGrouping() { fatalError() }
    public var completionHandler: (() -> Void)? { get { fatalError() } set { fatalError() } }
    public class var current: NSAnimationContext { fatalError() }
    public var duration: TimeInterval { get { fatalError() } set { fatalError() } }
    public class func endGrouping() { fatalError() }
    public class func runAnimationGroup(_ changes: (NSAnimationContext) -> Void) { fatalError() }
    public class func runAnimationGroup(_ changes: (NSAnimationContext) -> Void, completionHandler: (@Sendable () -> Void)?) { fatalError() }
    public var timingFunction: CAMediaTimingFunction? { get { fatalError() } set { fatalError() } }
}

public extension NSAnimationEffect {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
    public func show(centeredAt centerLocation: NSPoint, size: NSSize, completionHandler: @escaping () -> Void) { fatalError() }
}

public extension NSAppKitVersion {
    public static func +(lhs: Self.RawValue, rhs: Self) -> Self { fatalError() }
    public static func +=(lhs: inout Self, rhs: Self.RawValue) { fatalError() }
    public static func -(lhs: Self, rhs: Self) -> Self.RawValue { fatalError() }
    public static func -=(lhs: inout Self, rhs: Self.RawValue) { fatalError() }
    public static prefix func ...(minimum: Self) -> PartialRangeFrom<Self> { fatalError() }
    public static func ...(minimum: Self, maximum: Self) -> ClosedRange<Self> { fatalError() }
    public static prefix func ..<(maximum: Self) -> PartialRangeUpTo<Self> { fatalError() }
    public static var current: NSAppKitVersion { fatalError() }
    public static var macOS10_0: NSAppKitVersion { fatalError() }
    public static var macOS10_1: NSAppKitVersion { fatalError() }
    public static var macOS10_10: NSAppKitVersion { fatalError() }
    public static var macOS10_10_2: NSAppKitVersion { fatalError() }
    public static var macOS10_10_3: NSAppKitVersion { fatalError() }
    public static var macOS10_10_4: NSAppKitVersion { fatalError() }
    public static var macOS10_10_5: NSAppKitVersion { fatalError() }
    public static var macOS10_10_Max: NSAppKitVersion { fatalError() }
    public static var macOS10_11: NSAppKitVersion { fatalError() }
    public static var macOS10_11_1: NSAppKitVersion { fatalError() }
    public static var macOS10_11_2: NSAppKitVersion { fatalError() }
    public static var macOS10_11_3: NSAppKitVersion { fatalError() }
    public static var macOS10_12: NSAppKitVersion { fatalError() }
    public static var macOS10_12_1: NSAppKitVersion { fatalError() }
    public static var macOS10_12_2: NSAppKitVersion { fatalError() }
    public static var macOS10_13: NSAppKitVersion { fatalError() }
    public static var macOS10_13_1: NSAppKitVersion { fatalError() }
    public static var macOS10_13_2: NSAppKitVersion { fatalError() }
    public static var macOS10_13_4: NSAppKitVersion { fatalError() }
    public static var macOS10_14: NSAppKitVersion { fatalError() }
    public static var macOS10_14_1: NSAppKitVersion { fatalError() }
    public static var macOS10_14_2: NSAppKitVersion { fatalError() }
    public static var macOS10_14_3: NSAppKitVersion { fatalError() }
    public static var macOS10_14_4: NSAppKitVersion { fatalError() }
    public static var macOS10_14_5: NSAppKitVersion { fatalError() }
    public static var macOS10_15: NSAppKitVersion { fatalError() }
    public static var macOS10_15_1: NSAppKitVersion { fatalError() }
    public static var macOS10_15_2: NSAppKitVersion { fatalError() }
    public static var macOS10_15_3: NSAppKitVersion { fatalError() }
    public static var macOS10_15_4: NSAppKitVersion { fatalError() }
    public static var macOS10_15_5: NSAppKitVersion { fatalError() }
    public static var macOS10_15_6: NSAppKitVersion { fatalError() }
    public static var macOS10_2: NSAppKitVersion { fatalError() }
    public static var macOS10_2_3: NSAppKitVersion { fatalError() }
    public static var macOS10_3: NSAppKitVersion { fatalError() }
    public static var macOS10_3_2: NSAppKitVersion { fatalError() }
    public static var macOS10_3_3: NSAppKitVersion { fatalError() }
    public static var macOS10_3_5: NSAppKitVersion { fatalError() }
    public static var macOS10_3_7: NSAppKitVersion { fatalError() }
    public static var macOS10_3_9: NSAppKitVersion { fatalError() }
    public static var macOS10_4: NSAppKitVersion { fatalError() }
    public static var macOS10_4_1: NSAppKitVersion { fatalError() }
    public static var macOS10_4_3: NSAppKitVersion { fatalError() }
    public static var macOS10_4_4: NSAppKitVersion { fatalError() }
    public static var macOS10_4_7: NSAppKitVersion { fatalError() }
    public static var macOS10_5: NSAppKitVersion { fatalError() }
    public static var macOS10_5_2: NSAppKitVersion { fatalError() }
    public static var macOS10_5_3: NSAppKitVersion { fatalError() }
    public static var macOS10_6: NSAppKitVersion { fatalError() }
    public static var macOS10_7: NSAppKitVersion { fatalError() }
    public static var macOS10_7_2: NSAppKitVersion { fatalError() }
    public static var macOS10_7_3: NSAppKitVersion { fatalError() }
    public static var macOS10_7_4: NSAppKitVersion { fatalError() }
    public static var macOS10_8: NSAppKitVersion { fatalError() }
    public static var macOS10_9: NSAppKitVersion { fatalError() }
    public static var macOS11_0: NSAppKitVersion { fatalError() }
    public static var macOS11_1: NSAppKitVersion { fatalError() }
    public static var macOS11_2: NSAppKitVersion { fatalError() }
    public static var macOS11_3: NSAppKitVersion { fatalError() }
    public static var macOS11_4: NSAppKitVersion { fatalError() }
    public static var macOS11_5: NSAppKitVersion { fatalError() }
    public static var macOS12_0: NSAppKitVersion { fatalError() }
    public static var macOS12_1: NSAppKitVersion { fatalError() }
    public static var macOS12_2: NSAppKitVersion { fatalError() }
    public static var macOS12_3: NSAppKitVersion { fatalError() }
    public static var macOS12_4: NSAppKitVersion { fatalError() }
    public static var macOS12_5: NSAppKitVersion { fatalError() }
    public static var macOS13_0: NSAppKitVersion { fatalError() }
    public static var macOS13_1: NSAppKitVersion { fatalError() }
    public static var macOS13_2: NSAppKitVersion { fatalError() }
    public static var macOS13_3: NSAppKitVersion { fatalError() }
    public static var macOS13_4: NSAppKitVersion { fatalError() }
    public static var macOS13_5: NSAppKitVersion { fatalError() }
    public static var macOS13_6: NSAppKitVersion { fatalError() }
    public static var macOS14_0: NSAppKitVersion { fatalError() }
    public static var macOS14_1: NSAppKitVersion { fatalError() }
    public static var number10_14: NSAppKitVersion { fatalError() }
    public static var number10_14_1: NSAppKitVersion { fatalError() }
    public static var number10_14_2: NSAppKitVersion { fatalError() }
    public static var number10_14_3: NSAppKitVersion { fatalError() }
    public static var number10_14_4: NSAppKitVersion { fatalError() }
    public static var number10_14_5: NSAppKitVersion { fatalError() }
    public static var number10_15: NSAppKitVersion { fatalError() }
}

public extension NSAppearance {
    public var allowsVibrancy: Bool { get { fatalError() } }
    public func bestMatch(from appearances: [NSAppearance.Name]) -> NSAppearance.Name? { fatalError() }
    public class var current: NSAppearance! { fatalError() }
    public class func currentDrawing() -> NSAppearance { fatalError() }
    public convenience init?(appearanceNamed name: NSAppearance.Name, bundle: Bundle?) { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init?(named name: NSAppearance.Name) { fatalError() }
    public var name: NSAppearance.Name { get { fatalError() } }
    public func performAsCurrentDrawingAppearance(_ block: () -> Void) { fatalError() }
}

public extension NSAppearance.Name {
    public static var accessibilityHighContrastAqua: NSAppearance.Name { fatalError() }
    public static var accessibilityHighContrastDarkAqua: NSAppearance.Name { fatalError() }
    public static var accessibilityHighContrastVibrantDark: NSAppearance.Name { fatalError() }
    public static var accessibilityHighContrastVibrantLight: NSAppearance.Name { fatalError() }
    public static var aqua: NSAppearance.Name { fatalError() }
    public static var darkAqua: NSAppearance.Name { fatalError() }
    public static var lightContent: NSAppearance.Name { fatalError() }
    public static var vibrantDark: NSAppearance.Name { fatalError() }
    public static var vibrantLight: NSAppearance.Name { fatalError() }
}

public extension NSApplication {
    public func abortModal() { fatalError() }
    public func activate() { fatalError() }
    public func activate(ignoringOtherApps ignoreOtherApps: Bool) { fatalError() }
    public func activateContextHelpMode(_ sender: Any?) { fatalError() }
    public func addWindowsItem(_ win: NSWindow, title string: String, filename isFilename: Bool) { fatalError() }
    public var appearance: NSAppearance? { get { fatalError() } set { fatalError() } }
    public var applicationIconImage: NSImage! { get { fatalError() } set { fatalError() } }
    public func arrangeInFront(_ sender: Any?) { fatalError() }
    public func beginModalSession(for window: NSWindow) -> NSApplication.ModalSession { fatalError() }
    public func beginSheet(_ sheet: NSWindow, modalFor docWindow: NSWindow, modalDelegate: Any?, didEnd didEndSelector: Selector?, contextInfo: UnsafeMutableRawPointer!) { fatalError() }
    public func cancelUserAttentionRequest(_ request: Int) { fatalError() }
    public func changeWindowsItem(_ win: NSWindow, title string: String, filename isFilename: Bool) { fatalError() }
    public func completeStateRestoration() { fatalError() }
    public var context: NSGraphicsContext? { get { fatalError() } }
    public var currentEvent: NSEvent? { get { fatalError() } }
    public var currentSystemPresentationOptions: NSApplication.PresentationOptions { get { fatalError() } }
    public func deactivate() { fatalError() }
    public class func detachDrawingThread(_ selector: Selector, toTarget target: Any, with argument: Any?) { fatalError() }
    public class var didBecomeActiveNotification: NSNotification.Name { fatalError() }
    public class var didChangeOcclusionStateNotification: NSNotification.Name { fatalError() }
    public class var didChangeScreenParametersNotification: NSNotification.Name { fatalError() }
    public class var didFinishLaunchingNotification: NSNotification.Name { fatalError() }
    public class var didFinishRestoringWindowsNotification: NSNotification.Name { fatalError() }
    public class var didHideNotification: NSNotification.Name { fatalError() }
    public class var didResignActiveNotification: NSNotification.Name { fatalError() }
    public class var didUnhideNotification: NSNotification.Name { fatalError() }
    public class var didUpdateNotification: NSNotification.Name { fatalError() }
    public func disableRelaunchOnLogin() { fatalError() }
    public func discardEvents(matching mask: NSEvent.EventTypeMask, before lastEvent: NSEvent?) { fatalError() }
    public class var displayWindowRunLoopOrdering: Int { fatalError() }
    public var dockTile: NSDockTile { get { fatalError() } }
    public var effectiveAppearance: NSAppearance { get { fatalError() } }
    public func enableRelaunchOnLogin() { fatalError() }
    public var enabledRemoteNotificationTypes: NSApplication.RemoteNotificationType { get { fatalError() } }
    public func endModalSession(_ session: NSApplication.ModalSession) { fatalError() }
    public func endSheet(_ sheet: NSWindow) { fatalError() }
    public func endSheet(_ sheet: NSWindow, returnCode: Int) { fatalError() }
    public func enumerateWindows(options: NSApplication.WindowListOptions, using block: (NSWindow, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func extendStateRestoration() { fatalError() }
    public var helpMenu: NSMenu? { get { fatalError() } set { fatalError() } }
    public func hideOtherApplications(_ sender: Any?) { fatalError() }
    public var isActive: Bool { get { fatalError() } }
    public var isAutomaticCustomizeTouchBarMenuItemEnabled: Bool { get { fatalError() } set { fatalError() } }
    public var isFullKeyboardAccessEnabled: Bool { get { fatalError() } }
    public var isHidden: Bool { get { fatalError() } }
    public var isProtectedDataAvailable: Bool { get { fatalError() } }
    public var isRegisteredForRemoteNotifications: Bool { get { fatalError() } }
    public class var launchIsDefaultUserInfoKey: String { fatalError() }
    public class var launchUserNotificationUserInfoKey: String { fatalError() }
    public static func loadApplication() { fatalError() }
    public func makeWindowsPerform(_ selector: Selector, inOrder: Bool) -> NSWindow? { fatalError() }
    public func miniaturizeAll(_ sender: Any?) { fatalError() }
    public var modalWindow: NSWindow? { get { fatalError() } }
    public func nextEvent(matching mask: NSEvent.EventTypeMask, until expiration: Date?, inMode mode: RunLoop.Mode, dequeue deqFlag: Bool) -> NSEvent? { fatalError() }
    public var occlusionState: NSApplication.OcclusionState { get { fatalError() } }
    public func orderFrontCharacterPalette(_ sender: Any?) { fatalError() }
    public func orderFrontColorPanel(_ sender: Any?) { fatalError() }
    public func orderFrontStandardAboutPanel(options optionsDictionary: [NSApplication.AboutPanelOptionKey : Any]) { fatalError() }
    public var orderedDocuments: [NSDocument] { get { fatalError() } }
    public var orderedWindows: [NSWindow] { get { fatalError() } }
    public func postEvent(_ event: NSEvent, atStart: Bool) { fatalError() }
    public var presentationOptions: NSApplication.PresentationOptions { get { fatalError() } set { fatalError() } }
    public func preventWindowOrdering() { fatalError() }
    public func registerForRemoteNotifications() { fatalError() }
    public func registerForRemoteNotifications(matching types: NSApplication.RemoteNotificationType) { fatalError() }
    public func registerServicesMenuSendTypes(_ sendTypes: [NSPasteboard.PasteboardType], returnTypes: [NSPasteboard.PasteboardType]) { fatalError() }
    public func registerUserInterfaceItemSearchHandler(_ handler: NSUserInterfaceItemSearching) { fatalError() }
    public func removeWindowsItem(_ win: NSWindow) { fatalError() }
    public func reply(toApplicationShouldTerminate shouldTerminate: Bool) { fatalError() }
    public func reply(toOpenOrPrint reply: NSApplication.DelegateReply) { fatalError() }
    public func reportException(_ exception: NSException) { fatalError() }
    public func requestUserAttention(_ requestType: NSApplication.RequestUserAttentionType) -> Int { fatalError() }
    public class var resetCursorRectsRunLoopOrdering: Int { fatalError() }
    public func restoreWindow(withIdentifier identifier: NSUserInterfaceItemIdentifier, state: NSCoder, completionHandler: @escaping (NSWindow?, (any Error)?) -> Void) -> Bool { fatalError() }
    public func runModal(for window: NSWindow) -> NSApplication.ModalResponse { fatalError() }
    public func runModalSession(_ session: NSApplication.ModalSession) -> NSApplication.ModalResponse { fatalError() }
    public func runPageLayout(_ sender: Any?) { fatalError() }
    public func searchString(_ searchString: String, inUserInterfaceItemString stringToSearch: String, range searchRange: NSRange, found foundRange: UnsafeMutablePointer<NSRange>?) -> Bool { fatalError() }
    public var servicesMenu: NSMenu? { get { fatalError() } set { fatalError() } }
    public var servicesProvider: Any? { get { fatalError() } set { fatalError() } }
    public func setWindowsNeedUpdate(_ needUpdate: Bool) { fatalError() }
    public class var shared: NSApplication { fatalError() }
    public func showHelp(_ sender: Any?) { fatalError() }
    public func stop(_ sender: Any?) { fatalError() }
    public func stopModal() { fatalError() }
    public func stopModal(withCode returnCode: NSApplication.ModalResponse) { fatalError() }
    public func target(forAction action: Selector) -> Any? { fatalError() }
    public func target(forAction action: Selector, to target: Any?, from sender: Any?) -> Any? { fatalError() }
    public func unhideAllApplications(_ sender: Any?) { fatalError() }
    public func unhideWithoutActivation() { fatalError() }
    public func unregisterForRemoteNotifications() { fatalError() }
    public func unregisterUserInterfaceItemSearchHandler(_ handler: NSUserInterfaceItemSearching) { fatalError() }
    public func updateWindows() { fatalError() }
    public func updateWindowsItem(_ win: NSWindow) { fatalError() }
    public class var updateWindowsRunLoopOrdering: Int { fatalError() }
    public var userInterfaceLayoutDirection: NSUserInterfaceLayoutDirection { get { fatalError() } }
    public class var willBecomeActiveNotification: NSNotification.Name { fatalError() }
    public class var willFinishLaunchingNotification: NSNotification.Name { fatalError() }
    public class var willHideNotification: NSNotification.Name { fatalError() }
    public class var willResignActiveNotification: NSNotification.Name { fatalError() }
    public class var willTerminateNotification: NSNotification.Name { fatalError() }
    public class var willUnhideNotification: NSNotification.Name { fatalError() }
    public class var willUpdateNotification: NSNotification.Name { fatalError() }
    public func window(withWindowNumber windowNum: Int) -> NSWindow? { fatalError() }
    public var windowsMenu: NSMenu? { get { fatalError() } set { fatalError() } }
    public func yieldActivation(to application: NSRunningApplication) { fatalError() }
    public func yieldActivation(toApplicationWithBundleIdentifier bundleIdentifier: String) { fatalError() }
}

public extension NSApplication.AboutPanelOptionKey {
    public static var applicationIcon: NSApplication.AboutPanelOptionKey { fatalError() }
    public static var applicationName: NSApplication.AboutPanelOptionKey { fatalError() }
    public static var applicationVersion: NSApplication.AboutPanelOptionKey { fatalError() }
    public static var credits: NSApplication.AboutPanelOptionKey { fatalError() }
    public static var version: NSApplication.AboutPanelOptionKey { fatalError() }
}

public extension NSApplication.ActivationOptions {
    public static var activateAllWindows: NSApplication.ActivationOptions { fatalError() }
    public static var activateIgnoringOtherApps: NSApplication.ActivationOptions { fatalError() }
}

public extension NSApplication.ActivationPolicy {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSApplication.DelegateReply {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSApplication.ModalResponse {
    public static var OK: NSApplication.ModalResponse { fatalError() }
    public static var abort: NSApplication.ModalResponse { fatalError() }
    public static var alertFirstButtonReturn: NSApplication.ModalResponse { fatalError() }
    public static var alertSecondButtonReturn: NSApplication.ModalResponse { fatalError() }
    public static var alertThirdButtonReturn: NSApplication.ModalResponse { fatalError() }
    public static var cancel: NSApplication.ModalResponse { fatalError() }
    public static var `continue`: NSApplication.ModalResponse { fatalError() }
    public static var stop: NSApplication.ModalResponse { fatalError() }
}

public extension NSApplication.OcclusionState {
    public static var visible: NSApplication.OcclusionState { fatalError() }
}

public extension NSApplication.PresentationOptions {
    public static var autoHideDock: NSApplication.PresentationOptions { fatalError() }
    public static var autoHideMenuBar: NSApplication.PresentationOptions { fatalError() }
    public static var autoHideToolbar: NSApplication.PresentationOptions { fatalError() }
    public static var disableAppleMenu: NSApplication.PresentationOptions { fatalError() }
    public static var disableCursorLocationAssistance: NSApplication.PresentationOptions { fatalError() }
    public static var disableForceQuit: NSApplication.PresentationOptions { fatalError() }
    public static var disableHideApplication: NSApplication.PresentationOptions { fatalError() }
    public static var disableMenuBarTransparency: NSApplication.PresentationOptions { fatalError() }
    public static var disableProcessSwitching: NSApplication.PresentationOptions { fatalError() }
    public static var disableSessionTermination: NSApplication.PresentationOptions { fatalError() }
    public static var fullScreen: NSApplication.PresentationOptions { fatalError() }
    public static var hideDock: NSApplication.PresentationOptions { fatalError() }
    public static var hideMenuBar: NSApplication.PresentationOptions { fatalError() }
}

public extension NSApplication.PrintReply {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSApplication.RemoteNotificationType {
    public static var alert: NSApplication.RemoteNotificationType { fatalError() }
    public static var badge: NSApplication.RemoteNotificationType { fatalError() }
    public static var sound: NSApplication.RemoteNotificationType { fatalError() }
}

public extension NSApplication.RequestUserAttentionType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSApplication.TerminateReply {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSApplication.WindowListOptions {
    public static var orderedFrontToBack: NSApplication.WindowListOptions { fatalError() }
}

public extension NSApplicationDelegate {
    public func application(_ application: NSApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([NSUserActivityRestoring]) -> Void) -> Bool { fatalError() }
    public func application(_ sender: NSApplication, delegateHandlesKey key: String) -> Bool { fatalError() }
    public func application(_ app: NSApplication, didDecodeRestorableState coder: NSCoder) { fatalError() }
    public func application(_ application: NSApplication, didFailToContinueUserActivityWithType userActivityType: String, error: any Error) { fatalError() }
    public func application(_ application: NSApplication, didFailToRegisterForRemoteNotificationsWithError error: any Error) { fatalError() }
    public func application(_ application: NSApplication, didReceiveRemoteNotification userInfo: [String : Any]) { fatalError() }
    public func application(_ application: NSApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) { fatalError() }
    public func application(_ application: NSApplication, didUpdate userActivity: NSUserActivity) { fatalError() }
    public func application(_ application: NSApplication, handlerFor intent: INIntent) -> Any? { fatalError() }
    public func application(_ application: NSApplication, open urls: [URL]) { fatalError() }
    public func application(_ sender: NSApplication, openFile filename: String) -> Bool { fatalError() }
    public func application(_ sender: Any, openFileWithoutUI filename: String) -> Bool { fatalError() }
    public func application(_ sender: NSApplication, openFiles filenames: [String]) { fatalError() }
    public func application(_ sender: NSApplication, openTempFile filename: String) -> Bool { fatalError() }
    public func application(_ sender: NSApplication, printFile filename: String) -> Bool { fatalError() }
    public func application(_ application: NSApplication, printFiles fileNames: [String], withSettings printSettings: [NSPrintInfo.AttributeKey : Any], showPrintPanels: Bool) -> NSApplication.PrintReply { fatalError() }
    public func application(_ application: NSApplication, userDidAcceptCloudKitShareWith metadata: CKShareMetadata) { fatalError() }
    public func application(_ application: NSApplication, willContinueUserActivityWithType userActivityType: String) -> Bool { fatalError() }
    public func application(_ app: NSApplication, willEncodeRestorableState coder: NSCoder) { fatalError() }
    public func application(_ application: NSApplication, willPresentError error: any Error) -> any Error { fatalError() }
    public func applicationDidChangeOcclusionState(_ notification: Notification) { fatalError() }
    public func applicationDidChangeScreenParameters(_ notification: Notification) { fatalError() }
    public func applicationDidUnhide(_ notification: Notification) { fatalError() }
    public func applicationDidUpdate(_ notification: Notification) { fatalError() }
    public func applicationDockMenu(_ sender: NSApplication) -> NSMenu? { fatalError() }
    public func applicationOpenUntitledFile(_ sender: NSApplication) -> Bool { fatalError() }
    public func applicationProtectedDataDidBecomeAvailable(_ notification: Notification) { fatalError() }
    public func applicationProtectedDataWillBecomeUnavailable(_ notification: Notification) { fatalError() }
    public func applicationShouldAutomaticallyLocalizeKeyEquivalents(_ application: NSApplication) -> Bool { fatalError() }
    public func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool { fatalError() }
    public func applicationShouldOpenUntitledFile(_ sender: NSApplication) -> Bool { fatalError() }
    public func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool { fatalError() }
    public func applicationWillBecomeActive(_ notification: Notification) { fatalError() }
    public func applicationWillResignActive(_ notification: Notification) { fatalError() }
    public func applicationWillUnhide(_ notification: Notification) { fatalError() }
    public func applicationWillUpdate(_ notification: Notification) { fatalError() }
    public static func main() { fatalError() }
}

public extension NSArrayController {
    public func addSelectedObjects(_ objects: [Any]) -> Bool { fatalError() }
    public func addSelectionIndexes(_ indexes: IndexSet) -> Bool { fatalError() }
    public var alwaysUsesMultipleValuesMarker: Bool { get { fatalError() } set { fatalError() } }
    public func arrange(_ objects: [Any]) -> [Any] { fatalError() }
    public var arrangedObjects: Any { get { fatalError() } }
    public var automaticRearrangementKeyPaths: [String]? { get { fatalError() } }
    public var automaticallyRearrangesObjects: Bool { get { fatalError() } set { fatalError() } }
    public var avoidsEmptySelection: Bool { get { fatalError() } set { fatalError() } }
    public var canInsert: Bool { get { fatalError() } }
    public var canSelectNext: Bool { get { fatalError() } }
    public var canSelectPrevious: Bool { get { fatalError() } }
    public var clearsFilterPredicateOnInsertion: Bool { get { fatalError() } set { fatalError() } }
    public func didChangeArrangementCriteria() { fatalError() }
    public var filterPredicate: NSPredicate? { get { fatalError() } set { fatalError() } }
    public func insert(_ object: Any, atArrangedObjectIndex index: Int) { fatalError() }
    public func insert(contentsOf objects: [Any], atArrangedObjectIndexes indexes: IndexSet) { fatalError() }
    public var preservesSelection: Bool { get { fatalError() } set { fatalError() } }
    public func rearrangeObjects() { fatalError() }
    public func removeSelectedObjects(_ objects: [Any]) -> Bool { fatalError() }
    public func removeSelectionIndexes(_ indexes: IndexSet) -> Bool { fatalError() }
    public var selectionIndex: Int { get { fatalError() } }
    public var selectionIndexes: IndexSet { get { fatalError() } }
    public var selectsInsertedObjects: Bool { get { fatalError() } set { fatalError() } }
    public func setSelectedObjects(_ objects: [Any]) -> Bool { fatalError() }
    public func setSelectionIndex(_ index: Int) -> Bool { fatalError() }
    public func setSelectionIndexes(_ indexes: IndexSet) -> Bool { fatalError() }
    public var sortDescriptors: [NSSortDescriptor] { get { fatalError() } set { fatalError() } }
}

public extension NSBezierPath {
    public func addClip() { fatalError() }
    public func append(_ path: NSBezierPath) { fatalError() }
    public func append(withCGGlyph glyph: CGGlyph, in font: NSFont) { fatalError() }
    public func append(withCGGlyphs glyphs: UnsafePointer<CGGlyph>, count: Int, in font: NSFont) { fatalError() }
    public func appendArc(from point1: NSPoint, to point2: NSPoint, radius: CGFloat) { fatalError() }
    public func appendArc(withCenter center: NSPoint, radius: CGFloat, startAngle: CGFloat, endAngle: CGFloat) { fatalError() }
    public func appendArc(withCenter center: NSPoint, radius: CGFloat, startAngle: CGFloat, endAngle: CGFloat, clockwise: Bool) { fatalError() }
    public func appendGlyph(_ glyph: NSGlyph, in font: NSFont) { fatalError() }
    public func appendGlyphs(_ glyphs: UnsafeMutablePointer<NSGlyph>, count: Int, in font: NSFont) { fatalError() }
    public func appendPackedGlyphs(_ packedGlyphs: UnsafePointer<CChar>) { fatalError() }
    public func appendPoints(_ points: NSPointArray, count: Int) { fatalError() }
    public class func clip(_ rect: NSRect) { fatalError() }
    public func contains(_ point: NSPoint) -> Bool { fatalError() }
    public var controlPointBounds: NSRect { get { fatalError() } }
    public func curve(to endPoint: NSPoint, controlPoint: NSPoint) { fatalError() }
    public class var defaultFlatness: CGFloat { fatalError() }
    public class var defaultLineCapStyle: NSBezierPath.LineCapStyle { fatalError() }
    public class var defaultLineJoinStyle: NSBezierPath.LineJoinStyle { fatalError() }
    public class var defaultLineWidth: CGFloat { fatalError() }
    public class var defaultMiterLimit: CGFloat { fatalError() }
    public class var defaultWindingRule: NSBezierPath.WindingRule { fatalError() }
    public class func drawPackedGlyphs(_ packedGlyphs: UnsafePointer<CChar>, at point: NSPoint) { fatalError() }
    public func element(at index: Int) -> NSBezierPath.ElementType { fatalError() }
    public func element(at index: Int, associatedPoints points: NSPointArray?) -> NSBezierPath.ElementType { fatalError() }
    public var elementCount: Int { get { fatalError() } }
    public class func fill(_ rect: NSRect) { fatalError() }
    public var flatness: CGFloat { get { fatalError() } set { fatalError() } }
    public var flattened: NSBezierPath { get { fatalError() } }
    public func getLineDash(_ pattern: UnsafeMutablePointer<CGFloat>?, count: UnsafeMutablePointer<Int>?, phase: UnsafeMutablePointer<CGFloat>?) { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public var isEmpty: Bool { get { fatalError() } }
    public var lineCapStyle: NSBezierPath.LineCapStyle { get { fatalError() } set { fatalError() } }
    public var lineJoinStyle: NSBezierPath.LineJoinStyle { get { fatalError() } set { fatalError() } }
    public var miterLimit: CGFloat { get { fatalError() } set { fatalError() } }
    public func relativeCurve(to endPoint: NSPoint, controlPoint1: NSPoint, controlPoint2: NSPoint) { fatalError() }
    public func relativeCurve(to endPoint: NSPoint, controlPoint: NSPoint) { fatalError() }
    public func relativeLine(to point: NSPoint) { fatalError() }
    public func relativeMove(to point: NSPoint) { fatalError() }
    public var reversed: NSBezierPath { get { fatalError() } }
    public func setAssociatedPoints(_ points: NSPointArray?, at index: Int) { fatalError() }
    public func setClip() { fatalError() }
    public func setLineDash(_ pattern: UnsafePointer<CGFloat>?, count: Int, phase: CGFloat) { fatalError() }
    public class func stroke(_ rect: NSRect) { fatalError() }
    public class func strokeLine(from point1: NSPoint, to point2: NSPoint) { fatalError() }
    public func transform(using transform: AffineTransform) { fatalError() }
    public var windingRule: NSBezierPath.WindingRule { get { fatalError() } set { fatalError() } }
}

public extension NSBezierPath.ElementType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public static var curveTo: NSBezierPath.ElementType { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSBezierPath.LineCapStyle {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSBezierPath.LineJoinStyle {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSBezierPath.WindingRule {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSBindingInfoKey {
    public static var observedKeyPath: NSBindingInfoKey { fatalError() }
    public static var observedObject: NSBindingInfoKey { fatalError() }
    public static var options: NSBindingInfoKey { fatalError() }
}

public extension NSBindingName {
    public static var alignment: NSBindingName { fatalError() }
    public static var alternateImage: NSBindingName { fatalError() }
    public static var alternateTitle: NSBindingName { fatalError() }
    public static var animate: NSBindingName { fatalError() }
    public static var animationDelay: NSBindingName { fatalError() }
    public static var argument: NSBindingName { fatalError() }
    public static var attributedString: NSBindingName { fatalError() }
    public static var content: NSBindingName { fatalError() }
    public static var contentArray: NSBindingName { fatalError() }
    public static var contentArrayForMultipleSelection: NSBindingName { fatalError() }
    public static var contentDictionary: NSBindingName { fatalError() }
    public static var contentHeight: NSBindingName { fatalError() }
    public static var contentObject: NSBindingName { fatalError() }
    public static var contentObjects: NSBindingName { fatalError() }
    public static var contentSet: NSBindingName { fatalError() }
    public static var contentValues: NSBindingName { fatalError() }
    public static var contentWidth: NSBindingName { fatalError() }
    public static var criticalValue: NSBindingName { fatalError() }
    public static var data: NSBindingName { fatalError() }
    public static var displayPatternTitle: NSBindingName { fatalError() }
    public static var displayPatternValue: NSBindingName { fatalError() }
    public static var documentEdited: NSBindingName { fatalError() }
    public static var doubleClickArgument: NSBindingName { fatalError() }
    public static var doubleClickTarget: NSBindingName { fatalError() }
    public static var editable: NSBindingName { fatalError() }
    public static var enabled: NSBindingName { fatalError() }
    public static var excludedKeys: NSBindingName { fatalError() }
    public static var filterPredicate: NSBindingName { fatalError() }
    public static var font: NSBindingName { fatalError() }
    public static var fontBold: NSBindingName { fatalError() }
    public static var fontFamilyName: NSBindingName { fatalError() }
    public static var fontItalic: NSBindingName { fatalError() }
    public static var fontName: NSBindingName { fatalError() }
    public static var fontSize: NSBindingName { fatalError() }
    public static var headerTitle: NSBindingName { fatalError() }
    public static var hidden: NSBindingName { fatalError() }
    public static var image: NSBindingName { fatalError() }
    public static var includedKeys: NSBindingName { fatalError() }
    public static var initialKey: NSBindingName { fatalError() }
    public static var initialValue: NSBindingName { fatalError() }
    public static var isIndeterminate: NSBindingName { fatalError() }
    public static var label: NSBindingName { fatalError() }
    public static var localizedKeyDictionary: NSBindingName { fatalError() }
    public static var managedObjectContext: NSBindingName { fatalError() }
    public static var maxValue: NSBindingName { fatalError() }
    public static var maxWidth: NSBindingName { fatalError() }
    public static var maximumRecents: NSBindingName { fatalError() }
    public static var minValue: NSBindingName { fatalError() }
    public static var minWidth: NSBindingName { fatalError() }
    public static var mixedStateImage: NSBindingName { fatalError() }
    public static var offStateImage: NSBindingName { fatalError() }
    public static var onStateImage: NSBindingName { fatalError() }
    public static var positioningRect: NSBindingName { fatalError() }
    public static var predicate: NSBindingName { fatalError() }
    public static var recentSearches: NSBindingName { fatalError() }
    public static var representedFilename: NSBindingName { fatalError() }
    public static var rowHeight: NSBindingName { fatalError() }
    public static var selectedIdentifier: NSBindingName { fatalError() }
    public static var selectedIndex: NSBindingName { fatalError() }
    public static var selectedLabel: NSBindingName { fatalError() }
    public static var selectedObject: NSBindingName { fatalError() }
    public static var selectedObjects: NSBindingName { fatalError() }
    public static var selectedTag: NSBindingName { fatalError() }
    public static var selectedValue: NSBindingName { fatalError() }
    public static var selectedValues: NSBindingName { fatalError() }
    public static var selectionIndexPaths: NSBindingName { fatalError() }
    public static var selectionIndexes: NSBindingName { fatalError() }
    public static var sortDescriptors: NSBindingName { fatalError() }
    public static var target: NSBindingName { fatalError() }
    public static var textColor: NSBindingName { fatalError() }
    public static var title: NSBindingName { fatalError() }
    public static var toolTip: NSBindingName { fatalError() }
    public static var transparent: NSBindingName { fatalError() }
    public static var value: NSBindingName { fatalError() }
    public static var valuePath: NSBindingName { fatalError() }
    public static var valueURL: NSBindingName { fatalError() }
    public static var visible: NSBindingName { fatalError() }
    public static var warningValue: NSBindingName { fatalError() }
    public static var width: NSBindingName { fatalError() }
}

public extension NSBindingOption {
    public static var allowsEditingMultipleValuesSelection: NSBindingOption { fatalError() }
    public static var allowsNullArgument: NSBindingOption { fatalError() }
    public static var alwaysPresentsApplicationModalAlerts: NSBindingOption { fatalError() }
    public static var conditionallySetsEditable: NSBindingOption { fatalError() }
    public static var conditionallySetsEnabled: NSBindingOption { fatalError() }
    public static var conditionallySetsHidden: NSBindingOption { fatalError() }
    public static var contentPlacementTag: NSBindingOption { fatalError() }
    public static var continuouslyUpdatesValue: NSBindingOption { fatalError() }
    public static var createsSortDescriptor: NSBindingOption { fatalError() }
    public static var deletesObjectsOnRemove: NSBindingOption { fatalError() }
    public static var displayName: NSBindingOption { fatalError() }
    public static var displayPattern: NSBindingOption { fatalError() }
    public static var handlesContentAsCompoundValue: NSBindingOption { fatalError() }
    public static var insertsNullPlaceholder: NSBindingOption { fatalError() }
    public static var invokesSeparatelyWithArrayObjects: NSBindingOption { fatalError() }
    public static var multipleValuesPlaceholder: NSBindingOption { fatalError() }
    public static var noSelectionPlaceholder: NSBindingOption { fatalError() }
    public static var notApplicablePlaceholder: NSBindingOption { fatalError() }
    public static var nullPlaceholder: NSBindingOption { fatalError() }
    public static var predicateFormat: NSBindingOption { fatalError() }
    public static var raisesForNotApplicableKeys: NSBindingOption { fatalError() }
    public static var selectorName: NSBindingOption { fatalError() }
    public static var selectsAllWhenSettingContent: NSBindingOption { fatalError() }
    public static var validatesImmediately: NSBindingOption { fatalError() }
    public static var valueTransformer: NSBindingOption { fatalError() }
    public static var valueTransformerName: NSBindingOption { fatalError() }
}

public extension NSBindingSelectionMarker {
    public class func defaultPlaceholder(for marker: NSBindingSelectionMarker?, on objectClass: AnyClass, withBinding binding: NSBindingName) -> Any? { fatalError() }
    public class var multipleValues: NSBindingSelectionMarker { fatalError() }
    public class var noSelection: NSBindingSelectionMarker { fatalError() }
    public class var notApplicable: NSBindingSelectionMarker { fatalError() }
    public class func setDefaultPlaceholder(_ placeholder: Any?, for marker: NSBindingSelectionMarker?, on objectClass: AnyClass, withBinding binding: NSBindingName) { fatalError() }
}

public extension NSBitmapImageRep {
    public var bitmapFormat: NSBitmapImageRep.Format { get { fatalError() } }
    public var bitsPerPixel: Int { get { fatalError() } }
    public var bytesPerPlane: Int { get { fatalError() } }
    public func canBeCompressed(using compression: NSBitmapImageRep.TIFFCompression) -> Bool { fatalError() }
    public var colorSpace: NSColorSpace { get { fatalError() } }
    public func colorize(byMappingGray midPoint: CGFloat, to midPointColor: NSColor?, blackMapping shadowColor: NSColor?, whiteMapping lightColor: NSColor?) { fatalError() }
    public func converting(to targetSpace: NSColorSpace, renderingIntent: NSColorRenderingIntent) -> NSBitmapImageRep? { fatalError() }
    public func getBitmapDataPlanes(_ data: UnsafeMutablePointer<UnsafeMutablePointer<UInt8>?>) { fatalError() }
    public func getCompression(_ compression: UnsafeMutablePointer<NSBitmapImageRep.TIFFCompression>?, factor: UnsafeMutablePointer<Float>?) { fatalError() }
    public func getPixel(_ p: UnsafeMutablePointer<Int>, atX x: Int, y: Int) { fatalError() }
    public class func getTIFFCompressionTypes(_ list: UnsafeMutablePointer<UnsafePointer<NSBitmapImageRep.TIFFCompression>?>, count numTypes: UnsafeMutablePointer<Int>) { fatalError() }
    public func incrementalLoad(from data: Data, complete: Bool) -> Int { fatalError() }
    public class func localizedName(forTIFFCompressionType compression: NSBitmapImageRep.TIFFCompression) -> String? { fatalError() }
    public var numberOfPlanes: Int { get { fatalError() } }
    public class func representationOfImageReps(in imageReps: [NSImageRep], using storageType: NSBitmapImageRep.FileType, properties: [NSBitmapImageRep.PropertyKey : Any]) -> Data? { fatalError() }
    public func retagging(with newSpace: NSColorSpace) -> NSBitmapImageRep? { fatalError() }
    public func setCompression(_ compression: NSBitmapImageRep.TIFFCompression, factor: Float) { fatalError() }
    public func setPixel(_ p: UnsafeMutablePointer<Int>, atX x: Int, y: Int) { fatalError() }
    public func tiffRepresentation(using comp: NSBitmapImageRep.TIFFCompression, factor: Float) -> Data? { return tiffRepresentation }
    public class func tiffRepresentationOfImageReps(in array: [NSImageRep]) -> Data? {
        if let r = array.first as? NSBitmapImageRep { return r.tiffRepresentation }
        return nil
    }
    public class func tiffRepresentationOfImageReps(in array: [NSImageRep], using comp: NSBitmapImageRep.TIFFCompression, factor: Float) -> Data? { fatalError() }
    public func value(forProperty property: NSBitmapImageRep.PropertyKey) -> Any? { fatalError() }
}

public extension NSBitmapImageRep.FileType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSBitmapImageRep.Format {
    public static var alphaFirst: NSBitmapImageRep.Format { fatalError() }
    public static var alphaNonpremultiplied: NSBitmapImageRep.Format { fatalError() }
    public static var floatingPointSamples: NSBitmapImageRep.Format { fatalError() }
    public static var sixteenBitBigEndian: NSBitmapImageRep.Format { fatalError() }
    public static var sixteenBitLittleEndian: NSBitmapImageRep.Format { fatalError() }
    public static var thirtyTwoBitBigEndian: NSBitmapImageRep.Format { fatalError() }
    public static var thirtyTwoBitLittleEndian: NSBitmapImageRep.Format { fatalError() }
}

public extension NSBitmapImageRep.LoadStatus {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSBitmapImageRep.PropertyKey {
    public static var colorSyncProfileData: NSBitmapImageRep.PropertyKey { fatalError() }
    public static var compressionFactor: NSBitmapImageRep.PropertyKey { fatalError() }
    public static var compressionMethod: NSBitmapImageRep.PropertyKey { fatalError() }
    public static var currentFrame: NSBitmapImageRep.PropertyKey { fatalError() }
    public static var currentFrameDuration: NSBitmapImageRep.PropertyKey { fatalError() }
    public static var ditherTransparency: NSBitmapImageRep.PropertyKey { fatalError() }
    public static var exifData: NSBitmapImageRep.PropertyKey { fatalError() }
    public static var fallbackBackgroundColor: NSBitmapImageRep.PropertyKey { fatalError() }
    public static var frameCount: NSBitmapImageRep.PropertyKey { fatalError() }
    public static var gamma: NSBitmapImageRep.PropertyKey { fatalError() }
    public static var imageIPTCData: NSBitmapImageRep.PropertyKey { fatalError() }
    public static var interlaced: NSBitmapImageRep.PropertyKey { fatalError() }
    public static var loopCount: NSBitmapImageRep.PropertyKey { fatalError() }
    public static var progressive: NSBitmapImageRep.PropertyKey { fatalError() }
    public static var rgbColorTable: NSBitmapImageRep.PropertyKey { fatalError() }
}

public extension NSBitmapImageRep.TIFFCompression {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSBorderType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSBox {
    public var borderColor: NSColor { get { fatalError() } set { fatalError() } }
    public var borderRect: NSRect { get { fatalError() } }
    public var borderType: NSBorderType { get { fatalError() } set { fatalError() } }
    public var borderWidth: CGFloat { get { fatalError() } set { fatalError() } }
    public var boxType: NSBox.BoxType { get { fatalError() } set { fatalError() } }
    public var contentView: NSView? { get { fatalError() } set { fatalError() } }
    public var contentViewMargins: NSSize { get { fatalError() } set { fatalError() } }
    public var cornerRadius: CGFloat { get { fatalError() } set { fatalError() } }
    public var fillColor: NSColor { get { fatalError() } set { fatalError() } }
    public func setFrameFromContentFrame(_ contentFrame: NSRect) { fatalError() }
    public func sizeToFit() { fatalError() }
    public var title: String { get { fatalError() } set { fatalError() } }
    public var titleCell: Any { get { fatalError() } }
    public var titleFont: NSFont { get { fatalError() } set { fatalError() } }
    public var titlePosition: NSBox.TitlePosition { get { fatalError() } set { fatalError() } }
    public var titleRect: NSRect { get { fatalError() } }
}

public extension NSBox.BoxType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
    public static var oldStyle: NSBox.BoxType { fatalError() }
    public static var secondary: NSBox.BoxType { fatalError() }
}

public extension NSBox.TitlePosition {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSBrowser {
    public func addColumn() { fatalError() }
    public var allowsBranchSelection: Bool { get { fatalError() } set { fatalError() } }
    public var allowsEmptySelection: Bool { get { fatalError() } set { fatalError() } }
    public var allowsMultipleSelection: Bool { get { fatalError() } set { fatalError() } }
    public var allowsTypeSelect: Bool { get { fatalError() } set { fatalError() } }
    public var autohidesScroller: Bool { get { fatalError() } set { fatalError() } }
    public func canDragRows(with rowIndexes: IndexSet, inColumn column: Int, with event: NSEvent) -> Bool { fatalError() }
    public var cellPrototype: Any! { get { fatalError() } set { fatalError() } }
    public var clickedColumn: Int { get { fatalError() } }
    public var clickedRow: Int { get { fatalError() } }
    public func column(of matrix: NSMatrix) -> Int { fatalError() }
    public class var columnConfigurationDidChangeNotification: NSNotification.Name { fatalError() }
    public func columnContentWidth(forColumnWidth columnWidth: CGFloat) -> CGFloat { fatalError() }
    public var columnResizingType: NSBrowser.ColumnResizingType { get { fatalError() } set { fatalError() } }
    public func columnWidth(forColumnContentWidth columnContentWidth: CGFloat) -> CGFloat { fatalError() }
    public var columnsAutosaveName: NSBrowser.ColumnsAutosaveName { get { fatalError() } set { fatalError() } }
    public func defaultColumnWidth() -> CGFloat { fatalError() }
    public var delegate: (NSBrowserDelegate)? { get { fatalError() } set { fatalError() } }
    public func doClick(_ sender: Any?) { fatalError() }
    public func doDoubleClick(_ sender: Any?) { fatalError() }
    public var doubleAction: Selector? { get { fatalError() } set { fatalError() } }
    public func draggingImageForRows(with rowIndexes: IndexSet, inColumn column: Int, with event: NSEvent, offset dragImageOffset: NSPointPointer?) -> NSImage? { fatalError() }
    public func drawTitle(ofColumn column: Int, in rect: NSRect) { fatalError() }
    public func editItem(at indexPath: IndexPath, with event: NSEvent?, select: Bool) { fatalError() }
    public var firstVisibleColumn: Int { get { fatalError() } }
    public func getRow(_ row: UnsafeMutablePointer<Int>?, column: UnsafeMutablePointer<Int>?, for point: NSPoint) -> Bool { fatalError() }
    public var hasHorizontalScroller: Bool { get { fatalError() } set { fatalError() } }
    public func indexPath(forColumn column: Int) -> IndexPath { fatalError() }
    public func isLeafItem(_ item: Any?) -> Bool { fatalError() }
    public var isLoaded: Bool { get { fatalError() } }
    public var isTitled: Bool { get { fatalError() } set { fatalError() } }
    public func item(at indexPath: IndexPath) -> Any? { fatalError() }
    public func item(atRow row: Int, inColumn column: Int) -> Any? { fatalError() }
    public var lastColumn: Int { get { fatalError() } set { fatalError() } }
    public var lastVisibleColumn: Int { get { fatalError() } }
    public func loadColumnZero() { fatalError() }
    public func loadedCell(atRow row: Int, column col: Int) -> Any? { fatalError() }
    public func matrix(inColumn column: Int) -> NSMatrix? { fatalError() }
    public func matrixClass() -> AnyClass { fatalError() }
    public var maxVisibleColumns: Int { get { fatalError() } set { fatalError() } }
    public var minColumnWidth: CGFloat { get { fatalError() } set { fatalError() } }
    public func noteHeightOfRowsWithIndexesChanged(_ indexSet: IndexSet, inColumn columnIndex: Int) { fatalError() }
    public var numberOfVisibleColumns: Int { get { fatalError() } }
    public func parentForItems(inColumn column: Int) -> Any? { fatalError() }
    public func path() -> String { fatalError() }
    public func path(toColumn column: Int) -> String { fatalError() }
    public var pathSeparator: String { get { fatalError() } set { fatalError() } }
    public var prefersAllColumnUserResizing: Bool { get { fatalError() } set { fatalError() } }
    public func reloadColumn(_ column: Int) { fatalError() }
    public func reloadData(forRowIndexes rowIndexes: IndexSet, inColumn column: Int) { fatalError() }
    public class func removeSavedColumns(withAutosaveName name: NSBrowser.ColumnsAutosaveName) { fatalError() }
    public var reusesColumns: Bool { get { fatalError() } set { fatalError() } }
    public var rowHeight: CGFloat { get { fatalError() } set { fatalError() } }
    public func scrollColumnToVisible(_ column: Int) { fatalError() }
    public func scrollColumnsLeft(by shiftAmount: Int) { fatalError() }
    public func scrollColumnsRight(by shiftAmount: Int) { fatalError() }
    public func scrollRowToVisible(_ row: Int, inColumn column: Int) { fatalError() }
    public func selectAll(_ sender: Any?) { fatalError() }
    public func selectRow(_ row: Int, inColumn column: Int) { fatalError() }
    public func selectRowIndexes(_ indexes: IndexSet, inColumn column: Int) { fatalError() }
    public var selectedCells: [NSCell]? { get { fatalError() } }
    public var selectedColumn: Int { get { fatalError() } }
    public func selectedRow(inColumn column: Int) -> Int { fatalError() }
    public func selectedRowIndexes(inColumn column: Int) -> IndexSet? { fatalError() }
    public var selectionIndexPath: IndexPath? { get { fatalError() } set { fatalError() } }
    public var selectionIndexPaths: [IndexPath] { get { fatalError() } set { fatalError() } }
    public var sendsActionOnArrowKeys: Bool { get { fatalError() } set { fatalError() } }
    public var separatesColumns: Bool { get { fatalError() } set { fatalError() } }
    public func setCellClass(_ factoryId: AnyClass) { fatalError() }
    public func setDefaultColumnWidth(_ columnWidth: CGFloat) { fatalError() }
    public func setDraggingSourceOperationMask(_ mask: NSDragOperation, forLocal isLocal: Bool) { fatalError() }
    public func setMatrixClass(_ factoryId: AnyClass) { fatalError() }
    public func setPath(_ path: String) -> Bool { fatalError() }
    public func setTitle(_ string: String, ofColumn column: Int) { fatalError() }
    public func setWidth(_ columnWidth: CGFloat, ofColumn columnIndex: Int) { fatalError() }
    public var takesTitleFromPreviousColumn: Bool { get { fatalError() } set { fatalError() } }
    public func tile() { fatalError() }
    public func title(ofColumn column: Int) -> String? { fatalError() }
    public func titleFrame(ofColumn column: Int) -> NSRect { fatalError() }
    public var titleHeight: CGFloat { get { fatalError() } }
    public func validateVisibleColumns() { fatalError() }
    public func width(ofColumn column: Int) -> CGFloat { fatalError() }
}

public extension NSBrowser.ColumnResizingType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSBrowser.DropOperation {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSBrowserCell {
    public class var branchImage: NSImage? { fatalError() }
    public class var highlightedBranchImage: NSImage? { fatalError() }
    public var isLeaf: Bool { get { fatalError() } set { fatalError() } }
    public var isLoaded: Bool { get { fatalError() } set { fatalError() } }
    public func reset() { fatalError() }
    public func set() { fatalError() }
}

public extension NSButton {
    public var activeCompressionOptions: NSUserInterfaceCompressionOptions { get { fatalError() } }
    public var allowsMixedState: Bool { get { fatalError() } set { fatalError() } }
    public var attributedAlternateTitle: NSAttributedString { get { fatalError() } set { fatalError() } }
    public var attributedTitle: NSAttributedString { get { fatalError() } set { fatalError() } }
    public var bezelColor: NSColor? { get { fatalError() } set { fatalError() } }
    public func compress(withPrioritizedCompressionOptions prioritizedOptions: [NSUserInterfaceCompressionOptions]) { fatalError() }
    public var contentTintColor: NSColor? { get { fatalError() } set { fatalError() } }
    public func getPeriodicDelay(_ delay: UnsafeMutablePointer<Float>, interval: UnsafeMutablePointer<Float>) { fatalError() }
    public var hasDestructiveAction: Bool { get { fatalError() } set { fatalError() } }
    public func highlight(_ flag: Bool) { fatalError() }
    public var isTransparent: Bool { get { fatalError() } set { fatalError() } }
    public var maxAcceleratorLevel: Int { get { fatalError() } set { fatalError() } }
    public func minimumSize(withPrioritizedCompressionOptions prioritizedOptions: [NSUserInterfaceCompressionOptions]) -> NSSize { fatalError() }
    public func setNextState() { fatalError() }
    public func setPeriodicDelay(_ delay: Float, interval: Float) { fatalError() }
    public var showsBorderOnlyWhileMouseInside: Bool { get { fatalError() } set { fatalError() } }
    public var symbolConfiguration: NSImage.SymbolConfiguration? { get { fatalError() } set { fatalError() } }
}

public extension NSButton.BezelStyle {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
    public static var inline: NSButton.BezelStyle { fatalError() }
    public static var recessed: NSButton.BezelStyle { fatalError() }
    public static var regularSquare: NSButton.BezelStyle { fatalError() }
    public static var roundRect: NSButton.BezelStyle { fatalError() }
    public static var rounded: NSButton.BezelStyle { fatalError() }
    public static var roundedDisclosure: NSButton.BezelStyle { fatalError() }
    public static var texturedRounded: NSButton.BezelStyle { fatalError() }
}

public extension NSButton.ButtonType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSButton.GradientType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSButtonCell {
    public var alternateImage: NSImage? { get { fatalError() } set { fatalError() } }
    public var alternateTitle: String { get { fatalError() } set { fatalError() } }
    public var attributedAlternateTitle: NSAttributedString { get { fatalError() } set { fatalError() } }
    public var attributedTitle: NSAttributedString { get { fatalError() } set { fatalError() } }
    public var backgroundColor: NSColor? { get { fatalError() } set { fatalError() } }
    public var bezelStyle: NSButton.BezelStyle { get { fatalError() } set { fatalError() } }
    public func drawBezel(withFrame frame: NSRect, in controlView: NSView) { fatalError() }
    public func drawImage(_ image: NSImage, withFrame frame: NSRect, in controlView: NSView) { fatalError() }
    public func drawTitle(_ title: NSAttributedString, withFrame frame: NSRect, in controlView: NSView) -> NSRect { fatalError() }
    public var gradientType: NSButton.GradientType { get { fatalError() } set { fatalError() } }
    public var highlightsBy: NSCell.StyleMask { get { fatalError() } set { fatalError() } }
    public var imageDimsWhenDisabled: Bool { get { fatalError() } set { fatalError() } }
    public var imagePosition: NSControl.ImagePosition { get { fatalError() } set { fatalError() } }
    public var imageScaling: NSImageScaling { get { fatalError() } set { fatalError() } }
    public var isTransparent: Bool { get { fatalError() } set { fatalError() } }
    public var keyEquivalentFont: NSFont? { get { fatalError() } set { fatalError() } }
    public var keyEquivalentModifierMask: NSEvent.ModifierFlags { get { fatalError() } set { fatalError() } }
    public func mouseEntered(with event: NSEvent) { fatalError() }
    public func mouseExited(with event: NSEvent) { fatalError() }
    public func setButtonType(_ type: NSButton.ButtonType) { fatalError() }
    public func setKeyEquivalentFont(_ fontName: String, size fontSize: CGFloat) { fatalError() }
    public func setPeriodicDelay(_ delay: Float, interval: Float) { fatalError() }
    public var showsBorderOnlyWhileMouseInside: Bool { get { fatalError() } set { fatalError() } }
    public var showsStateBy: NSCell.StyleMask { get { fatalError() } set { fatalError() } }
    public var sound: NSSound? { get { fatalError() } set { fatalError() } }
}

public extension NSButtonTouchBarItem {
    public var action: Selector? { get { fatalError() } set { fatalError() } }
    public var bezelColor: NSColor? { get { fatalError() } set { fatalError() } }
    public var image: NSImage? { get { fatalError() } set { fatalError() } }
    public var isEnabled: Bool { get { fatalError() } set { fatalError() } }
    public var target: AnyObject? { get { fatalError() } set { fatalError() } }
    public var title: String { get { fatalError() } set { fatalError() } }
}

public extension NSCIImageRep {
    public var ciImage: CIImage { get { fatalError() } }
}

public extension NSCandidateListTouchBarItem {
    public var allowsCollapsing: Bool { get { fatalError() } set { fatalError() } }
    public var allowsTextInputContextCandidates: Bool { get { fatalError() } set { fatalError() } }
    public var attributedStringForCandidate: ((CandidateType, Int) -> NSAttributedString)? { get { fatalError() } set { fatalError() } }
    public var candidates: [CandidateType] { get { fatalError() } }
    public var client: (NSView & NSTextInputClient)? { get { fatalError() } set { fatalError() } }
    public var customizationLabel: String! { get { fatalError() } set { fatalError() } }
    public var delegate: (NSCandidateListTouchBarItemDelegate)? { get { fatalError() } set { fatalError() } }
    public var isCandidateListVisible: Bool { get { fatalError() } }
    public var isCollapsed: Bool { get { fatalError() } set { fatalError() } }
    public func setCandidates(_ candidates: [CandidateType], forSelectedRange selectedRange: NSRange, in originalString: String?) { fatalError() }
    public func update(withInsertionPointVisibility isVisible: Bool) { fatalError() }
}

public extension NSCell {
    public var acceptsFirstResponder: Bool { get { fatalError() } }
    public var action: Selector? { get { fatalError() } set { fatalError() } }
    public var alignment: NSTextAlignment { get { fatalError() } set { fatalError() } }
    public var allowsEditingTextAttributes: Bool { get { fatalError() } set { fatalError() } }
    public var allowsMixedState: Bool { get { fatalError() } set { fatalError() } }
    public var allowsUndo: Bool { get { fatalError() } set { fatalError() } }
    public var attributedStringValue: NSAttributedString { get { fatalError() } set { fatalError() } }
    public var backgroundStyle: NSView.BackgroundStyle { get { fatalError() } set { fatalError() } }
    public var baseWritingDirection: NSWritingDirection { get { fatalError() } set { fatalError() } }
    public func calcDrawInfo(_ rect: NSRect) { fatalError() }
    public func cellAttribute(_ parameter: NSCell.Attribute) -> Int { fatalError() }
    public var cellSize: NSSize { get { fatalError() } }
    public func cellSize(forBounds rect: NSRect) -> NSSize { fatalError() }
    public func compare(_ otherCell: Any) -> ComparisonResult { fatalError() }
    public func continueTracking(last lastPoint: NSPoint, current currentPoint: NSPoint, in controlView: NSView) -> Bool { fatalError() }
    public var controlSize: NSControl.ControlSize { get { fatalError() } set { fatalError() } }
    public var controlTint: NSControlTint { get { fatalError() } set { fatalError() } }
    // UNPARSED var: unowned(unsafe) var controlView: NSView? { get set }
    public class var defaultFocusRingType: NSFocusRingType { fatalError() }
    public class var defaultMenu: NSMenu? { fatalError() }
    public var doubleValue: Double { get { fatalError() } set { fatalError() } }
    public func draggingImageComponents(withFrame frame: NSRect, in view: NSView) -> [NSDraggingImageComponent] { fatalError() }
    public func draw(withExpansionFrame cellFrame: NSRect, in view: NSView) { fatalError() }
    public func draw(withFrame cellFrame: NSRect, in controlView: NSView) { fatalError() }
    public func drawFocusRingMask(withFrame cellFrame: NSRect, in controlView: NSView) { fatalError() }
    public func drawInterior(withFrame cellFrame: NSRect, in controlView: NSView) { fatalError() }
    public func drawingRect(forBounds rect: NSRect) -> NSRect { fatalError() }
    public func edit(withFrame rect: NSRect, in controlView: NSView, editor textObj: NSText, delegate: Any?, event: NSEvent?) { fatalError() }
    public func endEditing(_ textObj: NSText) { fatalError() }
    public func expansionFrame(withFrame cellFrame: NSRect, in view: NSView) -> NSRect { fatalError() }
    public func fieldEditor(for controlView: NSView) -> NSTextView? { fatalError() }
    public var floatValue: Float { get { fatalError() } set { fatalError() } }
    public func focusRingMaskBounds(forFrame cellFrame: NSRect, in controlView: NSView) -> NSRect { fatalError() }
    public var focusRingType: NSFocusRingType { get { fatalError() } set { fatalError() } }
    public var font: NSFont? { get { fatalError() } set { fatalError() } }
    public var formatter: Formatter? { get { fatalError() } set { fatalError() } }
    public func getPeriodicDelay(_ delay: UnsafeMutablePointer<Float>, interval: UnsafeMutablePointer<Float>) { fatalError() }
    public var hasValidObjectValue: Bool { get { fatalError() } }
    public func highlight(_ flag: Bool, withFrame cellFrame: NSRect, in controlView: NSView) { fatalError() }
    public func highlightColor(withFrame cellFrame: NSRect, in controlView: NSView) -> NSColor? { fatalError() }
    public func hitTest(for event: NSEvent, in cellFrame: NSRect, of controlView: NSView) -> NSCell.HitResult { fatalError() }
    public var image: NSImage? { get { fatalError() } set { fatalError() } }
    public func imageRect(forBounds rect: NSRect) -> NSRect { fatalError() }
    public var importsGraphics: Bool { get { fatalError() } set { fatalError() } }
    public convenience init(coder: NSCoder) { fatalError() }
    public convenience init(imageCell image: NSImage?) { fatalError() }
    public convenience init(textCell string: String) { fatalError() }
    public var intValue: Int32 { get { fatalError() } set { fatalError() } }
    public var integerValue: Int { get { fatalError() } set { fatalError() } }
    public var interiorBackgroundStyle: NSView.BackgroundStyle { get { fatalError() } }
    public var isBezeled: Bool { get { fatalError() } set { fatalError() } }
    public var isBordered: Bool { get { fatalError() } set { fatalError() } }
    public var isContinuous: Bool { get { fatalError() } set { fatalError() } }
    public var isEditable: Bool { get { fatalError() } set { fatalError() } }
    public var isEnabled: Bool { get { fatalError() } set { fatalError() } }
    public var isHighlighted: Bool { get { fatalError() } set { fatalError() } }
    public var isOpaque: Bool { get { fatalError() } }
    public var isScrollable: Bool { get { fatalError() } set { fatalError() } }
    public var isSelectable: Bool { get { fatalError() } set { fatalError() } }
    public var keyEquivalent: String { get { fatalError() } }
    public var lineBreakMode: NSLineBreakMode { get { fatalError() } set { fatalError() } }
    public var menu: NSMenu? { get { fatalError() } set { fatalError() } }
    public func menu(for event: NSEvent, in cellFrame: NSRect, of view: NSView) -> NSMenu? { fatalError() }
    public var mouseDownFlags: Int { get { fatalError() } }
    public var nextState: Int { get { fatalError() } }
    public var objectValue: Any? { get { fatalError() } set { fatalError() } }
    public func performClick(_ sender: Any?) { fatalError() }
    public class var prefersTrackingUntilMouseUp: Bool { fatalError() }
    public var refusesFirstResponder: Bool { get { fatalError() } set { fatalError() } }
    public var representedObject: Any? { get { fatalError() } set { fatalError() } }
    public func resetCursorRect(_ cellFrame: NSRect, in controlView: NSView) { fatalError() }
    public func select(withFrame rect: NSRect, in controlView: NSView, editor textObj: NSText, delegate: Any?, start selStart: Int, length selLength: Int) { fatalError() }
    public func sendAction(on mask: NSEvent.EventTypeMask) -> Int { fatalError() }
    public var sendsActionOnEndEditing: Bool { get { fatalError() } set { fatalError() } }
    public func setCellAttribute(_ parameter: NSCell.Attribute, to value: Int) { fatalError() }
    public func setNextState() { fatalError() }
    public func setUpFieldEditorAttributes(_ textObj: NSText) -> NSText { fatalError() }
    public var showsFirstResponder: Bool { get { fatalError() } set { fatalError() } }
    public func startTracking(at startPoint: NSPoint, in controlView: NSView) -> Bool { fatalError() }
    public var state: NSControl.StateValue { get { fatalError() } set { fatalError() } }
    public func stopTracking(last lastPoint: NSPoint, current stopPoint: NSPoint, in controlView: NSView, mouseIsUp flag: Bool) { fatalError() }
    public var stringValue: String { get { fatalError() } set { fatalError() } }
    public var tag: Int { get { fatalError() } set { fatalError() } }
    public func takeDoubleValueFrom(_ sender: Any?) { fatalError() }
    public func takeFloatValueFrom(_ sender: Any?) { fatalError() }
    public func takeIntValueFrom(_ sender: Any?) { fatalError() }
    public func takeIntegerValueFrom(_ sender: Any?) { fatalError() }
    public func takeObjectValueFrom(_ sender: Any?) { fatalError() }
    public func takeStringValueFrom(_ sender: Any?) { fatalError() }
    public var target: AnyObject? { get { fatalError() } set { fatalError() } }
    public var title: String { get { fatalError() } set { fatalError() } }
    public func titleRect(forBounds rect: NSRect) -> NSRect { fatalError() }
    public func trackMouse(with event: NSEvent, in cellFrame: NSRect, of controlView: NSView, untilMouseUp flag: Bool) -> Bool { fatalError() }
    public var truncatesLastVisibleLine: Bool { get { fatalError() } set { fatalError() } }
    public var type: NSCell.CellType { get { fatalError() } set { fatalError() } }
    public var userInterfaceLayoutDirection: NSUserInterfaceLayoutDirection { get { fatalError() } set { fatalError() } }
    public var usesSingleLineMode: Bool { get { fatalError() } set { fatalError() } }
    public var wantsNotificationForMarkedText: Bool { get { fatalError() } }
    public var wraps: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSCell.Attribute {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSCell.CellType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSCell.HitResult {
    public static var contentArea: NSCell.HitResult { fatalError() }
    public static var editableTextArea: NSCell.HitResult { fatalError() }
    public static var trackableArea: NSCell.HitResult { fatalError() }
}

public extension NSCell.StyleMask {
    public static var changeBackgroundCellMask: NSCell.StyleMask { fatalError() }
    public static var changeGrayCellMask: NSCell.StyleMask { fatalError() }
    public static var contentsCellMask: NSCell.StyleMask { fatalError() }
    public static var pushInCellMask: NSCell.StyleMask { fatalError() }
}

public extension NSCharacterCollection {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSClickGestureRecognizer {
    public var buttonMask: Int { get { fatalError() } set { fatalError() } }
    public var numberOfClicksRequired: Int { get { fatalError() } set { fatalError() } }
    public var numberOfTouchesRequired: Int { get { fatalError() } set { fatalError() } }
}

public extension NSClipView {
    public var automaticallyAdjustsContentInsets: Bool { get { fatalError() } set { fatalError() } }
    public func constrainBoundsRect(_ proposedBounds: NSRect) -> NSRect { fatalError() }
    public func constrainScroll(_ newOrigin: NSPoint) -> NSPoint { fatalError() }
    public var contentInsets: NSEdgeInsets { get { fatalError() } set { fatalError() } }
    public var copiesOnScroll: Bool { get { fatalError() } set { fatalError() } }
    public var documentCursor: NSCursor? { get { fatalError() } set { fatalError() } }
    public var documentRect: NSRect { get { fatalError() } }
    public var documentVisibleRect: NSRect { get { fatalError() } }
    public var drawsBackground: Bool { get { fatalError() } set { fatalError() } }
    public func viewBoundsChanged(_ notification: Notification) { fatalError() }
    public func viewFrameChanged(_ notification: Notification) { fatalError() }
}

public extension NSCollectionElementCategory {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSCollectionLayoutAnchor {
    public var edges: NSDirectionalRectEdge { get { fatalError() } }
    public convenience init(edges: NSDirectionalRectEdge) { fatalError() }
    public convenience init(edges: NSDirectionalRectEdge, absoluteOffset: NSPoint) { fatalError() }
    public convenience init(edges: NSDirectionalRectEdge, fractionalOffset: NSPoint) { fatalError() }
    public var isAbsoluteOffset: Bool { get { fatalError() } }
    public var isFractionalOffset: Bool { get { fatalError() } }
    public var offset: NSPoint { get { fatalError() } }
}

public extension NSCollectionLayoutBoundarySupplementaryItem {
    public var alignment: NSRectAlignment { get { fatalError() } }
    public var extendsBoundary: Bool { get { fatalError() } set { fatalError() } }
    public convenience init(layoutSize: NSCollectionLayoutSize, elementKind: String, alignment: NSRectAlignment) { fatalError() }
    public convenience init(layoutSize: NSCollectionLayoutSize, elementKind: String, alignment: NSRectAlignment, absoluteOffset: NSPoint) { fatalError() }
    public var offset: NSPoint { get { fatalError() } }
    public var pinToVisibleBounds: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSCollectionLayoutDecorationItem {
    public class func background(elementKind: String) -> Self { fatalError() }
    public var elementKind: String { get { fatalError() } }
    public var zIndex: Int { get { fatalError() } set { fatalError() } }
}

public extension NSCollectionLayoutDimension {
    public class func absolute(_ absoluteDimension: CGFloat) -> Self { fatalError() }
    public var dimension: CGFloat { get { fatalError() } }
    public class func estimated(_ estimatedDimension: CGFloat) -> Self { fatalError() }
    public class func fractionalHeight(_ fractionalHeight: CGFloat) -> Self { fatalError() }
    public class func fractionalWidth(_ fractionalWidth: CGFloat) -> Self { fatalError() }
    public var isAbsolute: Bool { get { fatalError() } }
    public var isEstimated: Bool { get { fatalError() } }
    public var isFractionalHeight: Bool { get { fatalError() } }
    public var isFractionalWidth: Bool { get { fatalError() } }
}

public extension NSCollectionLayoutEdgeSpacing {
    public var bottom: NSCollectionLayoutSpacing? { get { fatalError() } }
    public convenience init(forLeading leading: NSCollectionLayoutSpacing?, top: NSCollectionLayoutSpacing?, trailing: NSCollectionLayoutSpacing?, bottom: NSCollectionLayoutSpacing?) { fatalError() }
    public convenience init(leading: NSCollectionLayoutSpacing?, top: NSCollectionLayoutSpacing?, trailing: NSCollectionLayoutSpacing?, bottom: NSCollectionLayoutSpacing?) { fatalError() }
    public var leading: NSCollectionLayoutSpacing? { get { fatalError() } }
    public var top: NSCollectionLayoutSpacing? { get { fatalError() } }
    public var trailing: NSCollectionLayoutSpacing? { get { fatalError() } }
}

public extension NSCollectionLayoutGroup {
    public class func custom(layoutSize: NSCollectionLayoutSize, itemProvider: @escaping NSCollectionLayoutGroupCustomItemProvider) -> Self { fatalError() }
    public class func horizontal(layoutSize: NSCollectionLayoutSize, subitem: NSCollectionLayoutItem, count: Int) -> Self { fatalError() }
    public class func horizontal(layoutSize: NSCollectionLayoutSize, subitems: [NSCollectionLayoutItem]) -> Self { fatalError() }
    public var interItemSpacing: NSCollectionLayoutSpacing? { get { fatalError() } set { fatalError() } }
    public var subitems: [NSCollectionLayoutItem] { get { fatalError() } }
    public class func vertical(layoutSize: NSCollectionLayoutSize, subitem: NSCollectionLayoutItem, count: Int) -> Self { fatalError() }
    public class func vertical(layoutSize: NSCollectionLayoutSize, subitems: [NSCollectionLayoutItem]) -> Self { fatalError() }
    public func visualDescription() -> String { fatalError() }
}

public extension NSCollectionLayoutGroupCustomItem {
    public var frame: NSRect { get { fatalError() } }
    public convenience init(frame: NSRect) { fatalError() }
    public convenience init(frame: NSRect, zIndex: Int) { fatalError() }
    public var zIndex: Int { get { fatalError() } }
}

public extension NSCollectionLayoutItem {
    public var contentInsets: NSDirectionalEdgeInsets { get { fatalError() } set { fatalError() } }
    public var edgeSpacing: NSCollectionLayoutEdgeSpacing? { get { fatalError() } set { fatalError() } }
    public convenience init(layoutSize: NSCollectionLayoutSize) { fatalError() }
    public convenience init(layoutSize: NSCollectionLayoutSize, supplementaryItems: [NSCollectionLayoutSupplementaryItem]) { fatalError() }
    public var layoutSize: NSCollectionLayoutSize { get { fatalError() } }
    public var supplementaryItems: [NSCollectionLayoutSupplementaryItem] { get { fatalError() } }
}

public extension NSCollectionLayoutSection {
    public var boundarySupplementaryItems: [NSCollectionLayoutBoundarySupplementaryItem] { get { fatalError() } set { fatalError() } }
    public var contentInsets: NSDirectionalEdgeInsets { get { fatalError() } set { fatalError() } }
    public var decorationItems: [NSCollectionLayoutDecorationItem] { get { fatalError() } set { fatalError() } }
    public convenience init(group: NSCollectionLayoutGroup) { fatalError() }
    public var interGroupSpacing: CGFloat { get { fatalError() } set { fatalError() } }
    public var orthogonalScrollingBehavior: NSCollectionLayoutSectionOrthogonalScrollingBehavior { get { fatalError() } set { fatalError() } }
    public var supplementariesFollowContentInsets: Bool { get { fatalError() } set { fatalError() } }
    public var visibleItemsInvalidationHandler: NSCollectionLayoutSectionVisibleItemsInvalidationHandler? { get { fatalError() } set { fatalError() } }
}

public extension NSCollectionLayoutSectionOrthogonalScrollingBehavior {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSCollectionLayoutSize {
    public var heightDimension: NSCollectionLayoutDimension { get { fatalError() } }
    public convenience init(widthDimension width: NSCollectionLayoutDimension, heightDimension height: NSCollectionLayoutDimension) { fatalError() }
    public var widthDimension: NSCollectionLayoutDimension { get { fatalError() } }
}

public extension NSCollectionLayoutSpacing {
    public class func fixed(_ fixedSpacing: CGFloat) -> Self { fatalError() }
    public class func flexible(_ flexibleSpacing: CGFloat) -> Self { fatalError() }
    public var isFixed: Bool { get { fatalError() } }
    public var isFlexible: Bool { get { fatalError() } }
    public var spacing: CGFloat { get { fatalError() } }
}

public extension NSCollectionLayoutSupplementaryItem {
    public var containerAnchor: NSCollectionLayoutAnchor { get { fatalError() } }
    public var elementKind: String { get { fatalError() } }
    public convenience init(layoutSize: NSCollectionLayoutSize, elementKind: String, containerAnchor: NSCollectionLayoutAnchor) { fatalError() }
    public convenience init(layoutSize: NSCollectionLayoutSize, elementKind: String, containerAnchor: NSCollectionLayoutAnchor, itemAnchor: NSCollectionLayoutAnchor) { fatalError() }
    public var itemAnchor: NSCollectionLayoutAnchor? { get { fatalError() } }
    public var zIndex: Int { get { fatalError() } set { fatalError() } }
}

public extension NSCollectionView {
    public var allowsEmptySelection: Bool { get { fatalError() } set { fatalError() } }
    public var backgroundView: NSView? { get { fatalError() } set { fatalError() } }
    public var backgroundViewScrollsWithContent: Bool { get { fatalError() } set { fatalError() } }
    public var content: [Any] { get { fatalError() } set { fatalError() } }
    public func deleteItems(at indexPaths: Set<IndexPath>) { fatalError() }
    public func deleteSections(_ sections: IndexSet) { fatalError() }
    public func draggingImageForItems(at indexes: IndexSet, with event: NSEvent, offset dragImageOffset: NSPointPointer) -> NSImage { fatalError() }
    public class var elementKindInterItemGapIndicator: String { fatalError() }
    public class var elementKindSectionFooter: String { fatalError() }
    public class var elementKindSectionHeader: String { fatalError() }
    public func frameForItem(at index: Int) -> NSRect { fatalError() }
    public func frameForItem(at index: Int, withNumberOfItems numberOfItems: Int) -> NSRect { fatalError() }
    public func indexPathForItem(at point: NSPoint) -> IndexPath? { fatalError() }
    public func indexPathsForVisibleItems() -> Set<IndexPath> { fatalError() }
    public func indexPathsForVisibleSupplementaryElements(ofKind elementKind: NSCollectionView.SupplementaryElementKind) -> Set<IndexPath> { fatalError() }
    public func insertItems(at indexPaths: Set<IndexPath>) { fatalError() }
    public func insertSections(_ sections: IndexSet) { fatalError() }
    public func layoutAttributesForItem(at indexPath: IndexPath) -> NSCollectionViewLayoutAttributes? { fatalError() }
    public func layoutAttributesForSupplementaryElement(ofKind kind: NSCollectionView.SupplementaryElementKind, at indexPath: IndexPath) -> NSCollectionViewLayoutAttributes? { fatalError() }
    public func makeItem(withIdentifier identifier: NSUserInterfaceItemIdentifier, for indexPath: IndexPath) -> NSCollectionViewItem { fatalError() }
    public func makeSupplementaryView(ofKind elementKind: NSCollectionView.SupplementaryElementKind, withIdentifier identifier: NSUserInterfaceItemIdentifier, for indexPath: IndexPath) -> NSView { fatalError() }
    public var maxItemSize: NSSize { get { fatalError() } set { fatalError() } }
    public var maxNumberOfRows: Int { get { fatalError() } set { fatalError() } }
    public var minItemSize: NSSize { get { fatalError() } set { fatalError() } }
    public func moveItem(at indexPath: IndexPath, to newIndexPath: IndexPath) { fatalError() }
    public func moveSection(_ section: Int, toSection newSection: Int) { fatalError() }
    public func newItem(forRepresentedObject object: Any) -> NSCollectionViewItem { fatalError() }
    public func performBatchUpdates(_ updates: (() -> Void)?) async -> Bool { fatalError() }
    public func performBatchUpdates(_ updates: (() -> Void)?, completionHandler: ((Bool) -> Void)?) { fatalError() }
    public var prefetchDataSource: (NSCollectionViewPrefetching)? { get { fatalError() } set { fatalError() } }
    public func register(_ nib: NSNib?, forSupplementaryViewOfKind kind: NSCollectionView.SupplementaryElementKind, withIdentifier identifier: NSUserInterfaceItemIdentifier) { fatalError() }
    public func reloadItems(at indexPaths: Set<IndexPath>) { fatalError() }
    public func reloadSections(_ sections: IndexSet) { fatalError() }
    public func scrollToItems(at indexPaths: Set<IndexPath>, scrollPosition: NSCollectionView.ScrollPosition) { fatalError() }
    public var selectionIndexes: IndexSet { get { fatalError() } set { fatalError() } }
    public func setDraggingSourceOperationMask(_ dragOperationMask: NSDragOperation, forLocal localDestination: Bool) { fatalError() }
    public func supplementaryView(forElementKind elementKind: NSCollectionView.SupplementaryElementKind, at indexPath: IndexPath) -> (NSView & NSCollectionViewElement)? { fatalError() }
    public func visibleSupplementaryViews(ofKind elementKind: NSCollectionView.SupplementaryElementKind) -> [NSView & NSCollectionViewElement] { fatalError() }
}

public extension NSCollectionView.DropOperation {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSCollectionView.ScrollDirection {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSCollectionView.ScrollPosition {
    public static var bottom: NSCollectionView.ScrollPosition { fatalError() }
    public static var centeredHorizontally: NSCollectionView.ScrollPosition { fatalError() }
    public static var centeredVertically: NSCollectionView.ScrollPosition { fatalError() }
    public static var leadingEdge: NSCollectionView.ScrollPosition { fatalError() }
    public static var left: NSCollectionView.ScrollPosition { fatalError() }
    public static var nearestHorizontalEdge: NSCollectionView.ScrollPosition { fatalError() }
    public static var nearestVerticalEdge: NSCollectionView.ScrollPosition { fatalError() }
    public static var right: NSCollectionView.ScrollPosition { fatalError() }
    public static var top: NSCollectionView.ScrollPosition { fatalError() }
    public static var trailingEdge: NSCollectionView.ScrollPosition { fatalError() }
}

public extension NSCollectionView.UpdateAction {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSCollectionViewCompositionalLayout {
    public var configuration: NSCollectionViewCompositionalLayoutConfiguration { get { fatalError() } set { fatalError() } }
    public convenience init(section: NSCollectionLayoutSection) { fatalError() }
    public convenience init(section: NSCollectionLayoutSection, configuration: NSCollectionViewCompositionalLayoutConfiguration) { fatalError() }
    public convenience init(sectionProvider: @escaping NSCollectionViewCompositionalLayoutSectionProvider) { fatalError() }
    public convenience init(sectionProvider: @escaping NSCollectionViewCompositionalLayoutSectionProvider, configuration: NSCollectionViewCompositionalLayoutConfiguration) { fatalError() }
}

public extension NSCollectionViewCompositionalLayoutConfiguration {
    public var boundarySupplementaryItems: [NSCollectionLayoutBoundarySupplementaryItem] { get { fatalError() } set { fatalError() } }
    public var interSectionSpacing: CGFloat { get { fatalError() } set { fatalError() } }
    public var scrollDirection: NSCollectionView.ScrollDirection { get { fatalError() } set { fatalError() } }
}

public extension NSCollectionViewDelegate {
    public func collectionView(_ collectionView: NSCollectionView, acceptDrop draggingInfo: NSDraggingInfo, index: Int, dropOperation: NSCollectionView.DropOperation) -> Bool { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, acceptDrop draggingInfo: NSDraggingInfo, indexPath: IndexPath, dropOperation: NSCollectionView.DropOperation) -> Bool { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, canDragItemsAt indexes: IndexSet, with event: NSEvent) -> Bool { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, didChangeItemsAt indexPaths: Set<IndexPath>, to highlightState: NSCollectionViewItem.HighlightState) { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, didEndDisplaying item: NSCollectionViewItem, forRepresentedObjectAt indexPath: IndexPath) { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, didEndDisplayingSupplementaryView view: NSView, forElementOfKind elementKind: NSCollectionView.SupplementaryElementKind, at indexPath: IndexPath) { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, draggingImageForItemsAt indexes: IndexSet, with event: NSEvent, offset dragImageOffset: NSPointPointer) -> NSImage { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, draggingSession session: NSDraggingSession, endedAt screenPoint: NSPoint, dragOperation operation: NSDragOperation) { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, draggingSession session: NSDraggingSession, willBeginAt screenPoint: NSPoint, forItemsAt indexes: IndexSet) { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, namesOfPromisedFilesDroppedAtDestination dropURL: URL, forDraggedItemsAt indexes: IndexSet) -> [String] { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, pasteboardWriterForItemAt index: Int) -> (NSPasteboardWriting)? { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, shouldChangeItemsAt indexPaths: Set<IndexPath>, to highlightState: NSCollectionViewItem.HighlightState) -> Set<IndexPath> { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, shouldDeselectItemsAt indexPaths: Set<IndexPath>) -> Set<IndexPath> { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, shouldSelectItemsAt indexPaths: Set<IndexPath>) -> Set<IndexPath> { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, transitionLayoutForOldLayout fromLayout: NSCollectionViewLayout, newLayout toLayout: NSCollectionViewLayout) -> NSCollectionViewTransitionLayout { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, updateDraggingItemsForDrag draggingInfo: NSDraggingInfo) { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, validateDrop draggingInfo: NSDraggingInfo, proposedIndex proposedDropIndex: UnsafeMutablePointer<Int>, dropOperation proposedDropOperation: UnsafeMutablePointer<NSCollectionView.DropOperation>) -> NSDragOperation { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, validateDrop draggingInfo: NSDraggingInfo, proposedIndexPath proposedDropIndexPath: AutoreleasingUnsafeMutablePointer<NSIndexPath>, dropOperation proposedDropOperation: UnsafeMutablePointer<NSCollectionView.DropOperation>) -> NSDragOperation { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, willDisplay item: NSCollectionViewItem, forRepresentedObjectAt indexPath: IndexPath) { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, willDisplaySupplementaryView view: NSView, forElementKind elementKind: NSCollectionView.SupplementaryElementKind, at indexPath: IndexPath) { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, writeItemsAt indexes: IndexSet, to pasteboard: NSPasteboard) -> Bool { fatalError() }
}

public extension NSCollectionViewDiffableDataSource {
    public func apply(_ snapshot: NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>, animatingDifferences: Bool, completion: (() -> Void)?) { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, itemForRepresentedObjectAt indexPath: IndexPath) -> NSCollectionViewItem { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, numberOfItemsInSection section: Int) -> Int { fatalError() }
    public func collectionView(_ collectionView: NSCollectionView, viewForSupplementaryElementOfKind kind: NSCollectionView.SupplementaryElementKind, at indexPath: IndexPath) -> NSView { fatalError() }
    public func description() -> String { fatalError() }
    public func indexPath(for itemIdentifier: ItemIdentifierType) -> IndexPath? { fatalError() }
    public convenience init(collectionView: NSCollectionView, itemProvider: @escaping NSCollectionViewDiffableDataSource<SectionIdentifierType, ItemIdentifierType>.ItemProvider) { fatalError() }
    public func itemIdentifier(for indexPath: IndexPath) -> ItemIdentifierType? { fatalError() }
    public func numberOfSections(in collectionView: NSCollectionView) -> Int { fatalError() }
    public func snapshot() -> NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType> { fatalError() }
    public var supplementaryViewProvider: NSCollectionViewDiffableDataSource<SectionIdentifierType, ItemIdentifierType>.SupplementaryViewProvider? { get { fatalError() } set { fatalError() } }
}

public extension NSCollectionViewDiffableDataSourceReference {
    public func applySnapshot(_ snapshot: NSDiffableDataSourceSnapshotReference, animatingDifferences: Bool) { fatalError() }
    public func indexPath(forItemIdentifier identifier: Any) -> IndexPath? { fatalError() }
    public convenience init(collectionView: NSCollectionView, itemProvider: @escaping NSCollectionViewDiffableDataSourceReferenceItemProvider) { fatalError() }
    public func itemIdentifier(for indexPath: IndexPath) -> Any? { fatalError() }
    public func snapshot() -> NSDiffableDataSourceSnapshotReference { fatalError() }
    public var supplementaryViewProvider: NSCollectionViewDiffableDataSourceReferenceSupplementaryViewProvider? { get { fatalError() } set { fatalError() } }
}

public extension NSCollectionViewFlowLayout {
    public func collapseSection(at sectionIndex: Int) { fatalError() }
    public var estimatedItemSize: NSSize { get { fatalError() } set { fatalError() } }
    public func expandSection(at sectionIndex: Int) { fatalError() }
    public var footerReferenceSize: NSSize { get { fatalError() } set { fatalError() } }
    public var headerReferenceSize: NSSize { get { fatalError() } set { fatalError() } }
    public var itemSize: NSSize { get { fatalError() } set { fatalError() } }
    public var minimumInteritemSpacing: CGFloat { get { fatalError() } set { fatalError() } }
    public var minimumLineSpacing: CGFloat { get { fatalError() } set { fatalError() } }
    public var scrollDirection: NSCollectionView.ScrollDirection { get { fatalError() } set { fatalError() } }
    public func section(atIndexIsCollapsed sectionIndex: Int) -> Bool { fatalError() }
    public var sectionFootersPinToVisibleBounds: Bool { get { fatalError() } set { fatalError() } }
    public var sectionHeadersPinToVisibleBounds: Bool { get { fatalError() } set { fatalError() } }
    public var sectionInset: NSEdgeInsets { get { fatalError() } set { fatalError() } }
}

public extension NSCollectionViewFlowLayoutInvalidationContext {
    public var invalidateFlowLayoutAttributes: Bool { get { fatalError() } set { fatalError() } }
    public var invalidateFlowLayoutDelegateMetrics: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSCollectionViewGridLayout {
    public var backgroundColors: [NSColor]! { get { fatalError() } set { fatalError() } }
    public var margins: NSEdgeInsets { get { fatalError() } set { fatalError() } }
    public var maximumItemSize: NSSize { get { fatalError() } set { fatalError() } }
    public var maximumNumberOfColumns: Int { get { fatalError() } set { fatalError() } }
    public var maximumNumberOfRows: Int { get { fatalError() } set { fatalError() } }
    public var minimumInteritemSpacing: CGFloat { get { fatalError() } set { fatalError() } }
    public var minimumItemSize: NSSize { get { fatalError() } set { fatalError() } }
    public var minimumLineSpacing: CGFloat { get { fatalError() } set { fatalError() } }
}

public extension NSCollectionViewItem {
    public var collectionView: NSCollectionView? { get { fatalError() } }
    public var draggingImageComponents: [NSDraggingImageComponent] { get { fatalError() } }
    public var highlightState: NSCollectionViewItem.HighlightState { get { fatalError() } set { fatalError() } }
}

public extension NSCollectionViewItem.HighlightState {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSCollectionViewLayout {
    public var collectionView: NSCollectionView? { get { fatalError() } }
    public var collectionViewContentSize: NSSize { get { fatalError() } }
    public func finalLayoutAttributesForDisappearingDecorationElement(ofKind elementKind: NSCollectionView.DecorationElementKind, at decorationIndexPath: IndexPath) -> NSCollectionViewLayoutAttributes? { fatalError() }
    public func finalLayoutAttributesForDisappearingItem(at itemIndexPath: IndexPath) -> NSCollectionViewLayoutAttributes? { fatalError() }
    public func finalLayoutAttributesForDisappearingSupplementaryElement(ofKind elementKind: NSCollectionView.SupplementaryElementKind, at elementIndexPath: IndexPath) -> NSCollectionViewLayoutAttributes? { fatalError() }
    public func finalizeAnimatedBoundsChange() { fatalError() }
    public func finalizeCollectionViewUpdates() { fatalError() }
    public func finalizeLayoutTransition() { fatalError() }
    public func indexPathsToDeleteForDecorationView(ofKind elementKind: NSCollectionView.DecorationElementKind) -> Set<IndexPath> { fatalError() }
    public func indexPathsToDeleteForSupplementaryView(ofKind elementKind: NSCollectionView.SupplementaryElementKind) -> Set<IndexPath> { fatalError() }
    public func indexPathsToInsertForDecorationView(ofKind elementKind: NSCollectionView.DecorationElementKind) -> Set<IndexPath> { fatalError() }
    public func indexPathsToInsertForSupplementaryView(ofKind elementKind: NSCollectionView.SupplementaryElementKind) -> Set<IndexPath> { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public func initialLayoutAttributesForAppearingDecorationElement(ofKind elementKind: NSCollectionView.DecorationElementKind, at decorationIndexPath: IndexPath) -> NSCollectionViewLayoutAttributes? { fatalError() }
    public func initialLayoutAttributesForAppearingItem(at itemIndexPath: IndexPath) -> NSCollectionViewLayoutAttributes? { fatalError() }
    public func initialLayoutAttributesForAppearingSupplementaryElement(ofKind elementKind: NSCollectionView.SupplementaryElementKind, at elementIndexPath: IndexPath) -> NSCollectionViewLayoutAttributes? { fatalError() }
    public func invalidateLayout() { fatalError() }
    public func invalidateLayout(with context: NSCollectionViewLayoutInvalidationContext) { fatalError() }
    public func invalidationContext(forBoundsChange newBounds: NSRect) -> NSCollectionViewLayoutInvalidationContext { fatalError() }
    public func invalidationContext(forPreferredLayoutAttributes preferredAttributes: NSCollectionViewLayoutAttributes, withOriginalAttributes originalAttributes: NSCollectionViewLayoutAttributes) -> NSCollectionViewLayoutInvalidationContext { fatalError() }
    public class var invalidationContextClass: AnyClass { fatalError() }
    public class var layoutAttributesClass: AnyClass { fatalError() }
    public func layoutAttributesForDecorationView(ofKind elementKind: NSCollectionView.DecorationElementKind, at indexPath: IndexPath) -> NSCollectionViewLayoutAttributes? { fatalError() }
    public func layoutAttributesForDropTarget(at pointInCollectionView: NSPoint) -> NSCollectionViewLayoutAttributes? { fatalError() }
    public func layoutAttributesForElements(in rect: NSRect) -> [NSCollectionViewLayoutAttributes] { fatalError() }
    public func layoutAttributesForInterItemGap(before indexPath: IndexPath) -> NSCollectionViewLayoutAttributes? { fatalError() }
    public func layoutAttributesForItem(at indexPath: IndexPath) -> NSCollectionViewLayoutAttributes? { fatalError() }
    public func layoutAttributesForSupplementaryView(ofKind elementKind: NSCollectionView.SupplementaryElementKind, at indexPath: IndexPath) -> NSCollectionViewLayoutAttributes? { fatalError() }
    public func prepare() { fatalError() }
    public func prepare(forAnimatedBoundsChange oldBounds: NSRect) { fatalError() }
    public func prepare(forCollectionViewUpdates updateItems: [NSCollectionViewUpdateItem]) { fatalError() }
    public func prepareForTransition(from oldLayout: NSCollectionViewLayout) { fatalError() }
    public func prepareForTransition(to newLayout: NSCollectionViewLayout) { fatalError() }
    public func register(_ nib: NSNib?, forDecorationViewOfKind elementKind: NSCollectionView.DecorationElementKind) { fatalError() }
    public func shouldInvalidateLayout(forBoundsChange newBounds: NSRect) -> Bool { fatalError() }
    public func shouldInvalidateLayout(forPreferredLayoutAttributes preferredAttributes: NSCollectionViewLayoutAttributes, withOriginalAttributes originalAttributes: NSCollectionViewLayoutAttributes) -> Bool { fatalError() }
    public func targetContentOffset(forProposedContentOffset proposedContentOffset: NSPoint) -> NSPoint { fatalError() }
    public func targetContentOffset(forProposedContentOffset proposedContentOffset: NSPoint, withScrollingVelocity velocity: NSPoint) -> NSPoint { fatalError() }
}

public extension NSCollectionViewLayoutAttributes {
    public var alpha: CGFloat { get { fatalError() } set { fatalError() } }
    public var frame: NSRect { get { fatalError() } set { fatalError() } }
    public var indexPath: IndexPath? { get { fatalError() } set { fatalError() } }
    public convenience init(forDecorationViewOfKind decorationViewKind: NSCollectionView.DecorationElementKind, with indexPath: IndexPath) { fatalError() }
    public convenience init(forDecorationViewOfKind decorationViewKind: NSCollectionView.DecorationElementKind, withIndexPath indexPath: IndexPath) { fatalError() }
    public convenience init(forInterItemGapBefore indexPath: IndexPath) { fatalError() }
    public convenience init(forInterItemGapBeforeIndexPath indexPath: IndexPath) { fatalError() }
    public convenience init(forItemWith indexPath: IndexPath) { fatalError() }
    public convenience init(forItemWithIndexPath indexPath: IndexPath) { fatalError() }
    public convenience init(forSupplementaryViewOfKind elementKind: NSCollectionView.SupplementaryElementKind, with indexPath: IndexPath) { fatalError() }
    public convenience init(forSupplementaryViewOfKind elementKind: NSCollectionView.SupplementaryElementKind, withIndexPath indexPath: IndexPath) { fatalError() }
    public var isHidden: Bool { get { fatalError() } set { fatalError() } }
    public var representedElementCategory: NSCollectionElementCategory { get { fatalError() } }
    public var representedElementKind: String? { get { fatalError() } }
    public var size: NSSize { get { fatalError() } set { fatalError() } }
    public var zIndex: Int { get { fatalError() } set { fatalError() } }
}

public extension NSCollectionViewLayoutInvalidationContext {
    public var contentOffsetAdjustment: NSPoint { get { fatalError() } set { fatalError() } }
    public var contentSizeAdjustment: NSSize { get { fatalError() } set { fatalError() } }
    public var invalidateDataSourceCounts: Bool { get { fatalError() } }
    public func invalidateDecorationElements(ofKind elementKind: NSCollectionView.DecorationElementKind, at indexPaths: Set<IndexPath>) { fatalError() }
    public var invalidateEverything: Bool { get { fatalError() } }
    public func invalidateItems(at indexPaths: Set<IndexPath>) { fatalError() }
    public func invalidateSupplementaryElements(ofKind elementKind: NSCollectionView.SupplementaryElementKind, at indexPaths: Set<IndexPath>) { fatalError() }
    public var invalidatedDecorationIndexPaths: [NSCollectionView.DecorationElementKind : Set<IndexPath>]? { get { fatalError() } }
    public var invalidatedItemIndexPaths: Set<IndexPath>? { get { fatalError() } }
    public var invalidatedSupplementaryIndexPaths: [NSCollectionView.SupplementaryElementKind : Set<IndexPath>]? { get { fatalError() } }
}

public extension NSCollectionViewTransitionLayout {
    public var currentLayout: NSCollectionViewLayout { get { fatalError() } }
    public convenience init(currentLayout: NSCollectionViewLayout, nextLayout newLayout: NSCollectionViewLayout) { fatalError() }
    public var nextLayout: NSCollectionViewLayout { get { fatalError() } }
    public var transitionProgress: CGFloat { get { fatalError() } set { fatalError() } }
    public func updateValue(_ value: CGFloat, forAnimatedKey key: NSCollectionViewTransitionLayout.AnimatedKey) { fatalError() }
    public func value(forAnimatedKey key: NSCollectionViewTransitionLayout.AnimatedKey) -> CGFloat { fatalError() }
}

public extension NSCollectionViewUpdateItem {
    public var indexPathAfterUpdate: IndexPath? { get { fatalError() } }
    public var indexPathBeforeUpdate: IndexPath? { get { fatalError() } }
    public var updateAction: NSCollectionView.UpdateAction { get { fatalError() } }
}

public extension NSColor {
    public class var alternateSelectedControlColor: NSColor { fatalError() }
    public class var alternateSelectedControlTextColor: NSColor { fatalError() }
    public class var alternatingContentBackgroundColors: [NSColor] { fatalError() }
    public var blackComponent: CGFloat { get { fatalError() } }
    public var catalogNameComponent: NSColorList.Name { get { fatalError() } }
    public var cgColor: CGColor { get { fatalError() } }
    public var colorNameComponent: NSColor.Name { get { fatalError() } }
    public var colorSpace: NSColorSpace { get { fatalError() } }
    public class var controlAlternatingRowBackgroundColors: [NSColor] { fatalError() }
    public class var controlColor: NSColor { fatalError() }
    public class var controlDarkShadowColor: NSColor { fatalError() }
    public class var controlHighlightColor: NSColor { fatalError() }
    public class var controlLightHighlightColor: NSColor { fatalError() }
    public class var controlShadowColor: NSColor { fatalError() }
    public class var controlTextColor: NSColor { fatalError() }
    public class var currentControlTint: NSControlTint { fatalError() }
    public class var currentControlTintDidChangeNotification: NSNotification.Name { fatalError() }
    public class var cyan: NSColor { fatalError() }
    public var cyanComponent: CGFloat { get { fatalError() } }
    public class var disabledControlTextColor: NSColor { fatalError() }
    public func drawSwatch(in rect: NSRect) { fatalError() }
    public class var findHighlightColor: NSColor { fatalError() }
    public func getComponents(_ components: UnsafeMutablePointer<CGFloat>) { fatalError() }
    public func getCyan(_ cyan: UnsafeMutablePointer<CGFloat>?, magenta: UnsafeMutablePointer<CGFloat>?, yellow: UnsafeMutablePointer<CGFloat>?, black: UnsafeMutablePointer<CGFloat>?, alpha: UnsafeMutablePointer<CGFloat>?) { fatalError() }
    public func getWhite(_ white: UnsafeMutablePointer<CGFloat>?, alpha: UnsafeMutablePointer<CGFloat>?) { fatalError() }
    public class var gridColor: NSColor { fatalError() }
    public class var headerColor: NSColor { fatalError() }
    public class var headerTextColor: NSColor { fatalError() }
    public class var highlightColor: NSColor { fatalError() }
    public class var ignoresAlpha: Bool { fatalError() }
    public convenience init?(CGColor cgColor: CGColor) { fatalError() }
    public convenience init(CIColor color: CIColor) { fatalError() }
    public convenience init(SRGBRed red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) { fatalError() }
    public convenience init(calibratedHue hue: CGFloat, saturation: CGFloat, brightness: CGFloat, alpha: CGFloat) { fatalError() }
    public convenience init(calibratedRed red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) { fatalError() }
    public convenience init(calibratedWhite white: CGFloat, alpha: CGFloat) { fatalError() }
    public convenience init?(catalogName listName: NSColorList.Name, colorName: NSColor.Name) { fatalError() }
    public convenience init?(cgColor: CGColor) { fatalError() }
    public convenience init(ciColor color: CIColor) { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(colorSpace space: NSColorSpace, components: UnsafePointer<CGFloat>, count numberOfComponents: Int) { fatalError() }
    public convenience init(colorSpace space: NSColorSpace, hue: CGFloat, saturation: CGFloat, brightness: CGFloat, alpha: CGFloat) { fatalError() }
    public convenience init(deviceCyan cyan: CGFloat, magenta: CGFloat, yellow: CGFloat, black: CGFloat, alpha: CGFloat) { fatalError() }
    public convenience init(deviceHue hue: CGFloat, saturation: CGFloat, brightness: CGFloat, alpha: CGFloat) { fatalError() }
    public convenience init(deviceRed red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) { fatalError() }
    public convenience init(deviceWhite white: CGFloat, alpha: CGFloat) { fatalError() }
    public convenience init(displayP3Red red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) { fatalError() }
    public convenience init(for controlTint: NSControlTint) { fatalError() }
    public convenience init(forControlTint controlTint: NSControlTint) { fatalError() }
    public convenience init?(from pasteBoard: NSPasteboard) { fatalError() }
    public convenience init?(fromPasteboard pasteBoard: NSPasteboard) { fatalError() }
    public convenience init(genericGamma22White white: CGFloat, alpha: CGFloat) { fatalError() }
    public convenience init(hue: CGFloat, saturation: CGFloat, brightness: CGFloat, alpha: CGFloat) { fatalError() }
    public convenience init(name colorName: NSColor.Name?, dynamicProvider: @escaping (NSAppearance) -> NSColor) { fatalError() }
    public convenience init?(named name: NSColor.Name) { fatalError() }
    public convenience init?(named name: NSColor.Name, bundle: Bundle?) { fatalError() }
    public convenience init?(pasteboardPropertyList propertyList: Any, ofType type: NSPasteboard.PasteboardType) { fatalError() }
    public convenience init(patternImage image: NSImage) { fatalError() }
    public convenience init(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) { fatalError() }
    public convenience init(resource: ColorResource) { fatalError() }
    public convenience init(srgbRed red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) { fatalError() }
    public convenience init(white: CGFloat, alpha: CGFloat) { fatalError() }
    public class var keyboardFocusIndicatorColor: NSColor { fatalError() }
    public class var knobColor: NSColor { fatalError() }
    public class var linkColor: NSColor { fatalError() }
    public var localizedCatalogNameComponent: String { get { fatalError() } }
    public var localizedColorNameComponent: String { get { fatalError() } }
    public class var magenta: NSColor { fatalError() }
    public var magentaComponent: CGFloat { get { fatalError() } }
    public var patternImage: NSImage { get { fatalError() } }
    public class var placeholderTextColor: NSColor { fatalError() }
    public class var quaternarySystemFill: NSColor { fatalError() }
    public class var quinaryLabel: NSColor { fatalError() }
    public class var quinarySystemFill: NSColor { fatalError() }
    public class var scrollBarColor: NSColor { fatalError() }
    public class var scrubberTexturedBackground: NSColor { fatalError() }
    public class var secondarySelectedControlColor: NSColor { fatalError() }
    public class var secondarySystemFill: NSColor { fatalError() }
    public class var selectedControlColor: NSColor { fatalError() }
    public class var selectedControlTextColor: NSColor { fatalError() }
    public class var selectedKnobColor: NSColor { fatalError() }
    public class var selectedMenuItemColor: NSColor { fatalError() }
    public class var selectedMenuItemTextColor: NSColor { fatalError() }
    public class var shadowColor: NSColor { fatalError() }
    public class var systemColorsDidChangeNotification: NSNotification.Name { fatalError() }
    public class var systemFill: NSColor { fatalError() }
    public class var systemGray: NSColor { fatalError() }
    public class var tertiarySystemFill: NSColor { fatalError() }
    public class var textColor: NSColor { fatalError() }
    public class var textInsertionPointColor: NSColor { fatalError() }
    public static var transferRepresentation: TransferRepresentation { fatalError() }
    public var type: NSColor.ColorType { get { fatalError() } }
    public class var underPageBackgroundColor: NSColor { fatalError() }
    public class var unemphasizedSelectedContentBackgroundColor: NSColor { fatalError() }
    public class var unemphasizedSelectedTextBackgroundColor: NSColor { fatalError() }
    public class var unemphasizedSelectedTextColor: NSColor { fatalError() }
    public func usingColorSpace(_ space: NSColorSpace) -> NSColor? { fatalError() }
    public func usingColorSpaceName(_ name: NSColorSpaceName) -> NSColor? { fatalError() }
    public func usingColorSpaceName(_ name: NSColorSpaceName?, device deviceDescription: [NSDeviceDescriptionKey : Any]?) -> NSColor? { fatalError() }
    public func usingType(_ type: NSColor.ColorType) -> NSColor? { fatalError() }
    public class var windowFrameColor: NSColor { fatalError() }
    public class var windowFrameTextColor: NSColor { fatalError() }
    public func withSystemEffect(_ systemEffect: NSColor.SystemEffect) -> NSColor { fatalError() }
    public func write(to pasteBoard: NSPasteboard) { fatalError() }
    public var yellowComponent: CGFloat { get { fatalError() } }
}

public extension NSColor.ColorType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSColor.SystemEffect {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSColorList {
    public var allKeys: [NSColor.Name] { get { fatalError() } }
    public class var availableColorLists: [NSColorList] { fatalError() }
    public func color(withKey key: NSColor.Name) -> NSColor? { fatalError() }
    public class var didChangeNotification: NSNotification.Name { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(name: NSColorList.Name) { fatalError() }
    public convenience init?(name: NSColorList.Name, fromFile path: String?) { fatalError() }
    public convenience init?(named name: NSColorList.Name) { fatalError() }
    public func insertColor(_ color: NSColor, key: NSColor.Name, at loc: Int) { fatalError() }
    public var isEditable: Bool { get { fatalError() } }
    public var name: NSColorList.Name? { get { fatalError() } }
    public func removeColor(withKey key: NSColor.Name) { fatalError() }
    public func removeFile() { fatalError() }
    public func setColor(_ color: NSColor, forKey key: NSColor.Name) { fatalError() }
    public func write(to url: URL?) throws { fatalError() }
    public func write(toFile path: String?) -> Bool { fatalError() }
}

public extension NSColorPanel {
    public var accessoryView: NSView? { get { fatalError() } set { fatalError() } }
    public var alpha: CGFloat { get { fatalError() } }
    public func attachColorList(_ colorList: NSColorList) { fatalError() }
    public var color: NSColor { get { fatalError() } set { fatalError() } }
    public class var colorDidChangeNotification: NSNotification.Name { fatalError() }
    public func detachColorList(_ colorList: NSColorList) { fatalError() }
    public class func dragColor(_ color: NSColor, with event: NSEvent, from sourceView: NSView) -> Bool { fatalError() }
    public var isContinuous: Bool { get { fatalError() } set { fatalError() } }
    public var mode: NSColorPanel.Mode { get { fatalError() } set { fatalError() } }
    public func setAction(_ selector: Selector?) { fatalError() }
    public class func setPickerMask(_ mask: NSColorPanel.Options) { fatalError() }
    public class func setPickerMode(_ mode: NSColorPanel.Mode) { fatalError() }
    public func setTarget(_ target: Any?) { fatalError() }
    public class var shared: NSColorPanel { fatalError() }
    public class var sharedColorPanelExists: Bool { fatalError() }
    public var showsAlpha: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSColorPanel.Mode {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSColorPanel.Options {
    public static var allModesMask: NSColorPanel.Options { fatalError() }
    public static var cmykModeMask: NSColorPanel.Options { fatalError() }
    public static var colorListModeMask: NSColorPanel.Options { fatalError() }
    public static var crayonModeMask: NSColorPanel.Options { fatalError() }
    public static var customPaletteModeMask: NSColorPanel.Options { fatalError() }
    public static var grayModeMask: NSColorPanel.Options { fatalError() }
    public static var hsbModeMask: NSColorPanel.Options { fatalError() }
    public static var rgbModeMask: NSColorPanel.Options { fatalError() }
    public static var wheelModeMask: NSColorPanel.Options { fatalError() }
}

public extension NSColorPicker {
    public func attachColorList(_ colorList: NSColorList) { fatalError() }
    public var buttonToolTip: String { get { fatalError() } }
    public var colorPanel: NSColorPanel { get { fatalError() } }
    public func detachColorList(_ colorList: NSColorList) { fatalError() }
    public convenience init?(pickerMask mask: Int, colorPanel owningColorPanel: NSColorPanel) { fatalError() }
    public func insertNewButtonImage(_ newButtonImage: NSImage, in buttonCell: NSButtonCell) { fatalError() }
    public var minContentSize: NSSize { get { fatalError() } }
    public var provideNewButtonImage: NSImage { get { fatalError() } }
    public func setMode(_ mode: NSColorPanel.Mode) { fatalError() }
    public func viewSizeChanged(_ sender: Any?) { fatalError() }
}

public extension NSColorPickerTouchBarItem {
    public var action: Selector? { get { fatalError() } set { fatalError() } }
    public var allowedColorSpaces: [NSColorSpace]? { get { fatalError() } set { fatalError() } }
    public var color: NSColor { get { fatalError() } set { fatalError() } }
    public var colorList: NSColorList! { get { fatalError() } set { fatalError() } }
    public class func colorPicker(withIdentifier identifier: NSTouchBarItem.Identifier) -> Self { fatalError() }
    public class func colorPicker(withIdentifier identifier: NSTouchBarItem.Identifier, buttonImage image: NSImage) -> Self { fatalError() }
    public var isEnabled: Bool { get { fatalError() } set { fatalError() } }
    public var showsAlpha: Bool { get { fatalError() } set { fatalError() } }
    public class func strokeColorPicker(withIdentifier identifier: NSTouchBarItem.Identifier) -> Self { fatalError() }
    public var target: AnyObject? { get { fatalError() } set { fatalError() } }
    public class func textColorPicker(withIdentifier identifier: NSTouchBarItem.Identifier) -> Self { fatalError() }
}

public extension NSColorRenderingIntent {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSColorSampler {
    public func sample() async -> NSColor? { fatalError() }
    public func show(selectionHandler: @escaping @Sendable (NSColor?) -> Void) { fatalError() }
}

public extension NSColorSpace {
    public class var adobeRGB1998: NSColorSpace { fatalError() }
    public class func availableColorSpaces(with model: NSColorSpace.Model) -> [NSColorSpace] { fatalError() }
    public var cgColorSpace: CGColorSpace? { get { fatalError() } }
    public var colorSpaceModel: NSColorSpace.Model { get { fatalError() } }
    public var colorSyncProfile: UnsafeMutableRawPointer? { get { fatalError() } }
    public class var deviceCMYK: NSColorSpace { fatalError() }
    public class var deviceGray: NSColorSpace { fatalError() }
    public class var deviceRGB: NSColorSpace { fatalError() }
    public class var displayP3: NSColorSpace { fatalError() }
    public class var extendedGenericGamma22Gray: NSColorSpace { fatalError() }
    public class var extendedSRGB: NSColorSpace { fatalError() }
    public class var genericCMYK: NSColorSpace { fatalError() }
    public class var genericGamma22Gray: NSColorSpace { fatalError() }
    public class var genericGray: NSColorSpace { fatalError() }
    public class var genericRGB: NSColorSpace { fatalError() }
    public var iccProfileData: Data? { get { fatalError() } }
    public convenience init?(CGColorSpace cgColorSpace: CGColorSpace) { fatalError() }
    public convenience init?(ICCProfileData iccData: Data) { fatalError() }
    public convenience init?(cgColorSpace: CGColorSpace) { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init?(colorSyncProfile prof: UnsafeMutableRawPointer) { fatalError() }
    public convenience init?(iccProfileData iccData: Data) { fatalError() }
    public var localizedName: String? { get { fatalError() } }
    public var numberOfColorComponents: Int { get { fatalError() } }
    public class var sRGB: NSColorSpace { fatalError() }
}

public extension NSColorSpace.Model {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSColorSpaceName {
    public static var calibratedRGB: NSColorSpaceName { fatalError() }
    public static var calibratedWhite: NSColorSpaceName { fatalError() }
    public static var custom: NSColorSpaceName { fatalError() }
    public static var deviceCMYK: NSColorSpaceName { fatalError() }
    public static var deviceRGB: NSColorSpaceName { fatalError() }
    public static var deviceWhite: NSColorSpaceName { fatalError() }
    public static var named: NSColorSpaceName { fatalError() }
    public var numberOfColorComponents: Int { get { fatalError() } }
    public static var pattern: NSColorSpaceName { fatalError() }
}

public extension NSColorWell {
    public func activate(_ exclusive: Bool) { fatalError() }
    public var color: NSColor { get { fatalError() } set { fatalError() } }
    public var colorWellStyle: NSColorWell.Style { get { fatalError() } set { fatalError() } }
    public func deactivate() { fatalError() }
    public func drawWell(inside insideRect: NSRect) { fatalError() }
    public var image: NSImage? { get { fatalError() } set { fatalError() } }
    public var isActive: Bool { get { fatalError() } }
    public var isBordered: Bool { get { fatalError() } set { fatalError() } }
    public var pulldownAction: Selector? { get { fatalError() } set { fatalError() } }
    public var pulldownTarget: AnyObject? { get { fatalError() } set { fatalError() } }
    public var supportsAlpha: Bool { get { fatalError() } set { fatalError() } }
    public func takeColorFrom(_ sender: Any?) { fatalError() }
}

public extension NSColorWell.Style {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSComboBox {
    public func addItem(withObjectValue object: Any) { fatalError() }
    public func addItems(withObjectValues objects: [Any]) { fatalError() }
    public var completes: Bool { get { fatalError() } set { fatalError() } }
    // UNPARSED var: unowned(unsafe) var dataSource: (NSComboBoxDataSource)? { get set }
    public func deselectItem(at index: Int) { fatalError() }
    public var hasVerticalScroller: Bool { get { fatalError() } set { fatalError() } }
    public func indexOfItem(withObjectValue object: Any) -> Int { fatalError() }
    public var indexOfSelectedItem: Int { get { fatalError() } }
    public func insertItem(withObjectValue object: Any, at index: Int) { fatalError() }
    public var intercellSpacing: NSSize { get { fatalError() } set { fatalError() } }
    public var isButtonBordered: Bool { get { fatalError() } set { fatalError() } }
    public var itemHeight: CGFloat { get { fatalError() } set { fatalError() } }
    public func itemObjectValue(at index: Int) -> Any { fatalError() }
    public func noteNumberOfItemsChanged() { fatalError() }
    public var numberOfItems: Int { get { fatalError() } }
    public var numberOfVisibleItems: Int { get { fatalError() } set { fatalError() } }
    public var objectValueOfSelectedItem: Any? { get { fatalError() } }
    public var objectValues: [Any] { get { fatalError() } }
    public func reloadData() { fatalError() }
    public func removeAllItems() { fatalError() }
    public func removeItem(at index: Int) { fatalError() }
    public func removeItem(withObjectValue object: Any) { fatalError() }
    public func scrollItemAtIndexToTop(_ index: Int) { fatalError() }
    public func scrollItemAtIndexToVisible(_ index: Int) { fatalError() }
    public func selectItem(at index: Int) { fatalError() }
    public func selectItem(withObjectValue object: Any?) { fatalError() }
    public class var selectionDidChangeNotification: NSNotification.Name { fatalError() }
    public class var selectionIsChangingNotification: NSNotification.Name { fatalError() }
    public var usesDataSource: Bool { get { fatalError() } set { fatalError() } }
    public class var willDismissNotification: NSNotification.Name { fatalError() }
    public class var willPopUpNotification: NSNotification.Name { fatalError() }
}

public extension NSComboBoxCell {
    public func addItem(withObjectValue object: Any) { fatalError() }
    public func addItems(withObjectValues objects: [Any]) { fatalError() }
    public func completedString(_ string: String) -> String? { fatalError() }
    public var completes: Bool { get { fatalError() } set { fatalError() } }
    // UNPARSED var: unowned(unsafe) var dataSource: (NSComboBoxCellDataSource)? { get set }
    public func deselectItem(at index: Int) { fatalError() }
    public var hasVerticalScroller: Bool { get { fatalError() } set { fatalError() } }
    public func indexOfItem(withObjectValue object: Any) -> Int { fatalError() }
    public var indexOfSelectedItem: Int { get { fatalError() } }
    public func insertItem(withObjectValue object: Any, at index: Int) { fatalError() }
    public var intercellSpacing: NSSize { get { fatalError() } set { fatalError() } }
    public var isButtonBordered: Bool { get { fatalError() } set { fatalError() } }
    public var itemHeight: CGFloat { get { fatalError() } set { fatalError() } }
    public func itemObjectValue(at index: Int) -> Any { fatalError() }
    public func noteNumberOfItemsChanged() { fatalError() }
    public var numberOfItems: Int { get { fatalError() } }
    public var numberOfVisibleItems: Int { get { fatalError() } set { fatalError() } }
    public var objectValueOfSelectedItem: Any? { get { fatalError() } }
    public var objectValues: [Any] { get { fatalError() } }
    public func reloadData() { fatalError() }
    public func removeAllItems() { fatalError() }
    public func removeItem(at index: Int) { fatalError() }
    public func removeItem(withObjectValue object: Any) { fatalError() }
    public func scrollItemAtIndexToTop(_ index: Int) { fatalError() }
    public func scrollItemAtIndexToVisible(_ index: Int) { fatalError() }
    public func selectItem(at index: Int) { fatalError() }
    public func selectItem(withObjectValue object: Any?) { fatalError() }
    public var usesDataSource: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSComboButton {
    public var image: NSImage? { get { fatalError() } set { fatalError() } }
    public var imageScaling: NSImageScaling { get { fatalError() } set { fatalError() } }
    public var style: NSComboButton.Style { get { fatalError() } set { fatalError() } }
    public var title: String { get { fatalError() } set { fatalError() } }
}

public extension NSComboButton.Style {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSCompositingOperation {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSControl {
    public func abortEditing() -> Bool { fatalError() }
    public var allowsExpansionToolTips: Bool { get { fatalError() } set { fatalError() } }
    public var attributedStringValue: NSAttributedString { get { fatalError() } set { fatalError() } }
    public var baseWritingDirection: NSWritingDirection { get { fatalError() } set { fatalError() } }
    public func calcSize() { fatalError() }
    public var cell: NSCell? { get { fatalError() } set { fatalError() } }
    public class var cellClass: AnyClass? { fatalError() }
    public var controlSize: NSControl.ControlSize { get { fatalError() } set { fatalError() } }
    public func currentEditor() -> NSText? { fatalError() }
    public func drawCell(_ cell: NSCell) { fatalError() }
    public func drawCellInside(_ cell: NSCell) { fatalError() }
    public func edit(withFrame rect: NSRect, editor textObj: NSText, delegate: Any?, event: NSEvent) { fatalError() }
    public func endEditing(_ textObj: NSText) { fatalError() }
    public func expansionFrame(withFrame contentFrame: NSRect) -> NSRect { fatalError() }
    public var formatter: Formatter? { get { fatalError() } set { fatalError() } }
    public var ignoresMultiClick: Bool { get { fatalError() } set { fatalError() } }
    public var isHighlighted: Bool { get { fatalError() } set { fatalError() } }
    public var lineBreakMode: NSLineBreakMode { get { fatalError() } set { fatalError() } }
    public var objectValue: Any? { get { fatalError() } set { fatalError() } }
    public var refusesFirstResponder: Bool { get { fatalError() } set { fatalError() } }
    public func select(withFrame rect: NSRect, editor textObj: NSText, delegate: Any?, start selStart: Int, length selLength: Int) { fatalError() }
    public func selectCell(_ cell: NSCell) { fatalError() }
    public func selectedCell() -> NSCell? { fatalError() }
    public func selectedTag() -> Int { fatalError() }
    public func sendAction(on mask: NSEvent.EventTypeMask) -> Int { fatalError() }
    public func sizeThatFits(_ size: NSSize) -> NSSize { fatalError() }
    public func sizeToFit() { fatalError() }
    public func takeDoubleValueFrom(_ sender: Any?) { fatalError() }
    public func takeFloatValueFrom(_ sender: Any?) { fatalError() }
    public func takeIntValueFrom(_ sender: Any?) { fatalError() }
    public func takeIntegerValueFrom(_ sender: Any?) { fatalError() }
    public func takeObjectValueFrom(_ sender: Any?) { fatalError() }
    public func takeStringValueFrom(_ sender: Any?) { fatalError() }
    public class var textDidBeginEditingNotification: NSNotification.Name { fatalError() }
    public class var textDidChangeNotification: NSNotification.Name { fatalError() }
    public class var textDidEndEditingNotification: NSNotification.Name { fatalError() }
    public func updateCell(_ cell: NSCell) { fatalError() }
    public func updateCellInside(_ cell: NSCell) { fatalError() }
    public var usesSingleLineMode: Bool { get { fatalError() } set { fatalError() } }
    public func validateEditing() { fatalError() }
}

public extension NSControl.ControlSize {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSControl.ImagePosition {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSControl.StateValue {
    public static var mixed: NSControl.StateValue { fatalError() }
    public static var off: NSControl.StateValue { fatalError() }
    public static var on: NSControl.StateValue { fatalError() }
}

public extension NSControlTint {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSController {
    public func commitEditing() -> Bool { fatalError() }
    public func commitEditing(withDelegate delegate: Any?, didCommit didCommitSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) { fatalError() }
    public func discardEditing() { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public var isEditing: Bool { get { fatalError() } }
    public func objectDidBeginEditing(_ editor: NSEditor) { fatalError() }
    public func objectDidEndEditing(_ editor: NSEditor) { fatalError() }
}

public extension NSCursor {
    public class var columnResize: NSCursor { fatalError() }
    public class func columnResize(directions: NSHorizontalDirection.Set) -> NSCursor { fatalError() }
    public class var contextualMenu: NSCursor { fatalError() }
    public class var currentSystem: NSCursor? { fatalError() }
    public class var dragCopy: NSCursor { fatalError() }
    public class var dragLink: NSCursor { fatalError() }
    public class func frameResize(position: NSCursor.FrameResizePosition, directions: NSCursor.FrameResizeDirection.Set) -> NSCursor { fatalError() }
    public class var iBeamCursorForVerticalLayout: NSCursor { fatalError() }
    public var image: NSImage { get { fatalError() } }
    public convenience init(coder: NSCoder) { fatalError() }
    public convenience init(image newImage: NSImage, foregroundColorHint fg: NSColor?, backgroundColorHint bg: NSColor?, hotSpot: NSPoint) { fatalError() }
    public convenience init(image newImage: NSImage, hotSpot point: NSPoint) { fatalError() }
    public var isSetOnMouseEntered: Bool { get { fatalError() } }
    public var isSetOnMouseExited: Bool { get { fatalError() } }
    public func mouseEntered(with event: NSEvent) { fatalError() }
    public func mouseExited(with event: NSEvent) { fatalError() }
    public class var resizeDown: NSCursor { fatalError() }
    public class var resizeLeft: NSCursor { fatalError() }
    public class var resizeRight: NSCursor { fatalError() }
    public class var resizeUp: NSCursor { fatalError() }
    public class var rowResize: NSCursor { fatalError() }
    public class func rowResize(directions: NSVerticalDirection.Set) -> NSCursor { fatalError() }
    public func setOnMouseEntered(_ flag: Bool) { fatalError() }
    public func setOnMouseExited(_ flag: Bool) { fatalError() }
    public class var zoomIn: NSCursor { fatalError() }
    public class var zoomOut: NSCursor { fatalError() }
}

public extension NSCursor.FrameResizeDirection {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public static var allCases: [NSCursor.FrameResizeDirection] { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int8) { fatalError() }
    public var rawValue: Int8 { get { fatalError() } }
}

public extension NSCursor.FrameResizeDirection.Set {
    public static var all: NSCursor.FrameResizeDirection.Set { fatalError() }
    public static var inward: NSCursor.FrameResizeDirection.Set { fatalError() }
    public static var outward: NSCursor.FrameResizeDirection.Set { fatalError() }
}

public extension NSCursor.FrameResizePosition {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public static var allCases: [NSCursor.FrameResizePosition] { fatalError() }
    public static func bottomLeading(relativeTo layoutDirection: NSUserInterfaceLayoutDirection) -> NSCursor.FrameResizePosition { fatalError() }
    public static func bottomTrailing(relativeTo layoutDirection: NSUserInterfaceLayoutDirection) -> NSCursor.FrameResizePosition { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
    public static func leading(relativeTo layoutDirection: NSUserInterfaceLayoutDirection) -> NSCursor.FrameResizePosition { fatalError() }
    public static func topLeading(relativeTo layoutDirection: NSUserInterfaceLayoutDirection) -> NSCursor.FrameResizePosition { fatalError() }
    public static func topTrailing(relativeTo layoutDirection: NSUserInterfaceLayoutDirection) -> NSCursor.FrameResizePosition { fatalError() }
    public static func trailing(relativeTo layoutDirection: NSUserInterfaceLayoutDirection) -> NSCursor.FrameResizePosition { fatalError() }
}

public extension NSCustomImageRep {
    public var delegate: AnyObject? { get { fatalError() } }
    public var drawSelector: Selector? { get { fatalError() } }
    public var drawingHandler: ((NSRect) -> Bool)? { get { fatalError() } }
}

public extension NSDataAsset {
    public var data: Data { get { fatalError() } }
    public convenience init?(name: NSDataAsset.Name) { fatalError() }
    public convenience init?(name: NSDataAsset.Name, bundle: Bundle) { fatalError() }
    public var name: NSDataAsset.Name { get { fatalError() } }
    public var typeIdentifier: String { get { fatalError() } }
}

public extension NSDatePicker {
    public var calendar: Calendar? { get { fatalError() } set { fatalError() } }
    public var datePickerElements: NSDatePicker.ElementFlags { get { fatalError() } set { fatalError() } }
    public var datePickerMode: NSDatePicker.Mode { get { fatalError() } set { fatalError() } }
    public var datePickerStyle: NSDatePicker.Style { get { fatalError() } set { fatalError() } }
    public var dateValue: Date { get { fatalError() } set { fatalError() } }
    public var delegate: (NSDatePickerCellDelegate)? { get { fatalError() } set { fatalError() } }
    public var drawsBackground: Bool { get { fatalError() } set { fatalError() } }
    public var isBezeled: Bool { get { fatalError() } set { fatalError() } }
    public var isBordered: Bool { get { fatalError() } set { fatalError() } }
    public var locale: Locale? { get { fatalError() } set { fatalError() } }
    public var maxDate: Date? { get { fatalError() } set { fatalError() } }
    public var minDate: Date? { get { fatalError() } set { fatalError() } }
    public var presentsCalendarOverlay: Bool { get { fatalError() } set { fatalError() } }
    public var timeInterval: TimeInterval { get { fatalError() } set { fatalError() } }
    public var timeZone: TimeZone? { get { fatalError() } set { fatalError() } }
}

public extension NSDatePicker.ElementFlags {
    public static var era: NSDatePicker.ElementFlags { fatalError() }
    public static var hourMinute: NSDatePicker.ElementFlags { fatalError() }
    public static var hourMinuteSecond: NSDatePicker.ElementFlags { fatalError() }
    public static var timeZone: NSDatePicker.ElementFlags { fatalError() }
    public static var yearMonth: NSDatePicker.ElementFlags { fatalError() }
    public static var yearMonthDay: NSDatePicker.ElementFlags { fatalError() }
}

public extension NSDatePicker.Mode {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSDatePicker.Style {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSDatePickerCell {
    public var backgroundColor: NSColor { get { fatalError() } set { fatalError() } }
    public var calendar: Calendar? { get { fatalError() } set { fatalError() } }
    public var datePickerElements: NSDatePicker.ElementFlags { get { fatalError() } set { fatalError() } }
    public var datePickerMode: NSDatePicker.Mode { get { fatalError() } set { fatalError() } }
    public var datePickerStyle: NSDatePicker.Style { get { fatalError() } set { fatalError() } }
    public var dateValue: Date { get { fatalError() } set { fatalError() } }
    public var delegate: (NSDatePickerCellDelegate)? { get { fatalError() } set { fatalError() } }
    public var drawsBackground: Bool { get { fatalError() } set { fatalError() } }
    public var locale: Locale? { get { fatalError() } set { fatalError() } }
    public var maxDate: Date? { get { fatalError() } set { fatalError() } }
    public var minDate: Date? { get { fatalError() } set { fatalError() } }
    public var textColor: NSColor { get { fatalError() } set { fatalError() } }
    public var timeInterval: TimeInterval { get { fatalError() } set { fatalError() } }
    public var timeZone: TimeZone? { get { fatalError() } set { fatalError() } }
}

public extension NSDeviceDescriptionKey {
    public static var bitsPerSample: NSDeviceDescriptionKey { fatalError() }
    public static var colorSpaceName: NSDeviceDescriptionKey { fatalError() }
    public static var isPrinter: NSDeviceDescriptionKey { fatalError() }
    public static var isScreen: NSDeviceDescriptionKey { fatalError() }
    public static var resolution: NSDeviceDescriptionKey { fatalError() }
    public static var size: NSDeviceDescriptionKey { fatalError() }
}

public extension NSDictionaryController {
    public var excludedKeys: [String] { get { fatalError() } set { fatalError() } }
    public var includedKeys: [String] { get { fatalError() } set { fatalError() } }
    public var initialKey: String { get { fatalError() } set { fatalError() } }
    public var initialValue: Any { get { fatalError() } set { fatalError() } }
    public var localizedKeyDictionary: [String : String] { get { fatalError() } set { fatalError() } }
    public var localizedKeyTable: String? { get { fatalError() } set { fatalError() } }
}

public extension NSDictionaryControllerKeyValuePair {
    public var isExplicitlyIncluded: Bool { get { fatalError() } }
    public var key: String? { get { fatalError() } set { fatalError() } }
    public var localizedKey: String? { get { fatalError() } set { fatalError() } }
    public var value: Any? { get { fatalError() } set { fatalError() } }
}

public extension NSDiffableDataSourceSnapshot {
    public mutating func appendItems(_ identifiers: [ItemIdentifierType], toSection sectionIdentifier: SectionIdentifierType?) { fatalError() }
    public mutating func appendSections(_ identifiers: [SectionIdentifierType]) { fatalError() }
    public mutating func deleteAllItems() { fatalError() }
    public mutating func deleteItems(_ identifiers: [ItemIdentifierType]) { fatalError() }
    public mutating func deleteSections(_ identifiers: [SectionIdentifierType]) { fatalError() }
    public func indexOfItem(_ identifier: ItemIdentifierType) -> Int? { fatalError() }
    public func indexOfSection(_ identifier: SectionIdentifierType) -> Int? { fatalError() }
    public mutating func insertItems(_ identifiers: [ItemIdentifierType], afterItem afterIdentifier: ItemIdentifierType) { fatalError() }
    public mutating func insertItems(_ identifiers: [ItemIdentifierType], beforeItem beforeIdentifier: ItemIdentifierType) { fatalError() }
    public mutating func insertSections(_ identifiers: [SectionIdentifierType], afterSection toIdentifier: SectionIdentifierType) { fatalError() }
    public mutating func insertSections(_ identifiers: [SectionIdentifierType], beforeSection toIdentifier: SectionIdentifierType) { fatalError() }
    public var itemIdentifiers: [ItemIdentifierType] { get { fatalError() } }
    public func itemIdentifiers(inSection identifier: SectionIdentifierType) -> [ItemIdentifierType] { fatalError() }
    public mutating func moveItem(_ identifier: ItemIdentifierType, afterItem toIdentifier: ItemIdentifierType) { fatalError() }
    public mutating func moveItem(_ identifier: ItemIdentifierType, beforeItem toIdentifier: ItemIdentifierType) { fatalError() }
    public mutating func moveSection(_ identifier: SectionIdentifierType, afterSection toIdentifier: SectionIdentifierType) { fatalError() }
    public mutating func moveSection(_ identifier: SectionIdentifierType, beforeSection toIdentifier: SectionIdentifierType) { fatalError() }
    public var numberOfItems: Int { get { fatalError() } }
    public func numberOfItems(inSection identifier: SectionIdentifierType) -> Int { fatalError() }
    public var numberOfSections: Int { get { fatalError() } }
    public mutating func reloadItems(_ identifiers: [ItemIdentifierType]) { fatalError() }
    public mutating func reloadSections(_ identifiers: [SectionIdentifierType]) { fatalError() }
    public func sectionIdentifier(containingItem identifier: ItemIdentifierType) -> SectionIdentifierType? { fatalError() }
    public var sectionIdentifiers: [SectionIdentifierType] { get { fatalError() } }
}

public extension NSDiffableDataSourceSnapshotReference {
    public func appendItems(withIdentifiers identifiers: [Any]) { fatalError() }
    public func appendItems(withIdentifiers identifiers: [Any], intoSectionWithIdentifier sectionIdentifier: Any) { fatalError() }
    public func appendSections(withIdentifiers sectionIdentifiers: [Any]) { fatalError() }
    public func deleteAllItems() { fatalError() }
    public func deleteItems(withIdentifiers identifiers: [Any]) { fatalError() }
    public func deleteSections(withIdentifiers sectionIdentifiers: [Any]) { fatalError() }
    public func index(ofItemIdentifier itemIdentifier: Any) -> Int { fatalError() }
    public func index(ofSectionIdentifier sectionIdentifier: Any) -> Int { fatalError() }
    public func insertItems(withIdentifiers identifiers: [Any], afterItemWithIdentifier itemIdentifier: Any) { fatalError() }
    public func insertItems(withIdentifiers identifiers: [Any], beforeItemWithIdentifier itemIdentifier: Any) { fatalError() }
    public func insertSections(withIdentifiers sectionIdentifiers: [Any], afterSectionWithIdentifier toSectionIdentifier: Any) { fatalError() }
    public func insertSections(withIdentifiers sectionIdentifiers: [Any], beforeSectionWithIdentifier toSectionIdentifier: Any) { fatalError() }
    public var itemIdentifiers: [Any] { get { fatalError() } }
    public func itemIdentifiersInSection(withIdentifier sectionIdentifier: Any) -> [Any] { fatalError() }
    public func moveItem(withIdentifier fromIdentifier: Any, afterItemWithIdentifier toIdentifier: Any) { fatalError() }
    public func moveItem(withIdentifier fromIdentifier: Any, beforeItemWithIdentifier toIdentifier: Any) { fatalError() }
    public func moveSection(withIdentifier fromSectionIdentifier: Any, afterSectionWithIdentifier toSectionIdentifier: Any) { fatalError() }
    public func moveSection(withIdentifier fromSectionIdentifier: Any, beforeSectionWithIdentifier toSectionIdentifier: Any) { fatalError() }
    public var numberOfItems: Int { get { fatalError() } }
    public func numberOfItems(inSection sectionIdentifier: Any) -> Int { fatalError() }
    public var numberOfSections: Int { get { fatalError() } }
    public func reloadItems(withIdentifiers identifiers: [Any]) { fatalError() }
    public func reloadSections(withIdentifiers sectionIdentifiers: [Any]) { fatalError() }
    public func sectionIdentifier(forSectionContainingItemIdentifier itemIdentifier: Any) -> Any? { fatalError() }
    public var sectionIdentifiers: [Any] { get { fatalError() } }
}

public extension NSDirectionalEdgeInsets {
    public init(top: CGFloat, leading: CGFloat, bottom: CGFloat, trailing: CGFloat) { self.init(); self.top = top; self.leading = leading; self.bottom = bottom; self.trailing = trailing }
}

public extension NSDirectionalRectEdge {
    public static var all: NSDirectionalRectEdge { fatalError() }
    public static var bottom: NSDirectionalRectEdge { fatalError() }
    public static var leading: NSDirectionalRectEdge { fatalError() }
    public static var top: NSDirectionalRectEdge { fatalError() }
    public static var trailing: NSDirectionalRectEdge { fatalError() }
}

public extension NSDisplayGamut {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSDockTile {
    public var badgeLabel: String? { get { fatalError() } set { fatalError() } }
    public var contentView: NSView? { get { fatalError() } set { fatalError() } }
    public func display() { fatalError() }
    public var owner: AnyObject? { get { fatalError() } }
    public var showsApplicationBadge: Bool { get { fatalError() } set { fatalError() } }
    public var size: NSSize { get { fatalError() } }
}

public extension NSDocument {
    public func accommodatePresentedItemDeletion() async throws { fatalError() }
    public func accommodatePresentedItemDeletion(completionHandler: @escaping @Sendable ((any Error)?) -> Void) { fatalError() }
    public class func allowedClasses(forRestorableStateKeyPath keyPath: String) -> [AnyClass] { fatalError() }
    public var allowsDocumentSharing: Bool { get { fatalError() } }
    public func autosave(withDelegate delegate: Any?, didAutosave didAutosaveSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) { fatalError() }
    public func autosave(withImplicitCancellability autosavingIsImplicitlyCancellable: Bool) async throws { fatalError() }
    public func autosave(withImplicitCancellability autosavingIsImplicitlyCancellable: Bool, completionHandler: @escaping ((any Error)?) -> Void) { fatalError() }
    public var autosavedContentsFileURL: URL? { get { fatalError() } set { fatalError() } }
    public class var autosavesDrafts: Bool { fatalError() }
    public class var autosavesInPlace: Bool { fatalError() }
    public var autosavingFileType: String? { get { fatalError() } }
    public var autosavingIsImplicitlyCancellable: Bool { get { fatalError() } }
    public var backupFileURL: URL? { get { fatalError() } }
    public func canAsynchronouslyWrite(to url: URL, ofType typeName: String, for saveOperation: NSDocument.SaveOperationType) -> Bool { fatalError() }
    public func canClose(withDelegate delegate: Any, shouldClose shouldCloseSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) { fatalError() }
    public class func canConcurrentlyReadDocuments(ofType typeName: String) -> Bool { fatalError() }
    public func changeCountToken(for saveOperation: NSDocument.SaveOperationType) -> Any { fatalError() }
    public func checkAutosavingSafety() throws { fatalError() }
    public func continueActivity(_ block: () -> Void) { fatalError() }
    public func continueAsynchronousWorkOnMainThread(_ block: @escaping () -> Void) { fatalError() }
    public func defaultDraftName() -> String { fatalError() }
    public func duplicate() throws -> NSDocument { fatalError() }
    public func duplicate(withDelegate delegate: Any?, didDuplicate didDuplicateSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) { fatalError() }
    public func encodeRestorableState(with coder: NSCoder) { fatalError() }
    public func encodeRestorableState(with coder: NSCoder, backgroundQueue queue: OperationQueue) { fatalError() }
    public func fileAttributesToWrite(to url: URL, ofType typeName: String, for saveOperation: NSDocument.SaveOperationType, originalContentsURL absoluteOriginalContentsURL: URL?) throws -> [String : Any] { fatalError() }
    public func fileNameExtension(forType typeName: String, saveOperation: NSDocument.SaveOperationType) -> String? { fatalError() }
    public var fileNameExtensionWasHiddenInLastRunSavePanel: Bool { get { fatalError() } }
    public var fileTypeFromLastRunSavePanel: String? { get { fatalError() } }
    public func fileWrapper(ofType typeName: String) throws -> FileWrapper { fatalError() }
    public func handleClose(_ command: NSCloseCommand) -> Any? { fatalError() }
    public func handlePrint(_ command: NSScriptCommand) -> Any? { fatalError() }
    public func handleSave(_ command: NSScriptCommand) -> Any? { fatalError() }
    public var hasUnautosavedChanges: Bool { get { fatalError() } }
    public var hasUndoManager: Bool { get { fatalError() } set { fatalError() } }
    public convenience init(contentsOf url: URL, ofType typeName: String) throws { fatalError() }
    public convenience init(contentsOfURL url: URL, ofType typeName: String) throws { fatalError() }
    public convenience init(for urlOrNil: URL?, withContentsOf contentsURL: URL, ofType typeName: String) throws { fatalError() }
    public convenience init(forURL urlOrNil: URL?, withContentsOfURL contentsURL: URL, ofType typeName: String) throws { fatalError() }
    public convenience init(type typeName: String) throws { fatalError() }
    public func invalidateRestorableState() { fatalError() }
    public var isBrowsingVersions: Bool { get { fatalError() } }
    public var isDraft: Bool { get { fatalError() } set { fatalError() } }
    public var isEntireFileLoaded: Bool { get { fatalError() } }
    public var isInViewingMode: Bool { get { fatalError() } }
    public var isLocked: Bool { get { fatalError() } }
    public class func isNativeType(_ type: String) -> Bool { fatalError() }
    public var keepBackupFile: Bool { get { fatalError() } }
    public var lastComponentOfFileName: String { get { fatalError() } set { fatalError() } }
    public func lock() async throws { fatalError() }
    public func lock(completionHandler: (((any Error)?) -> Void)?) { fatalError() }
    public func move() async -> Bool { fatalError() }
    public func move(completionHandler: ((Bool) -> Void)?) { fatalError() }
    public func move(to url: URL) async throws { fatalError() }
    public func move(to url: URL, completionHandler: (((any Error)?) -> Void)?) { fatalError() }
    public var objectSpecifier: NSScriptObjectSpecifier { get { fatalError() } }
    public var observedPresentedItemUbiquityAttributes: Set<URLResourceKey> { get { fatalError() } }
    public var pdfPrintOperation: NSPrintOperation { get { fatalError() } }
    public func performActivity(withSynchronousWaiting waitSynchronously: Bool, using block: @escaping (@escaping () -> Void) -> Void) { fatalError() }
    public func performAsynchronousFileAccess(_ block: @escaping (@escaping () -> Void) -> Void) { fatalError() }
    public func performSynchronousFileAccess(_ block: () -> Void) { fatalError() }
    public func prepare(_ sharingServicePicker: NSSharingServicePicker) { fatalError() }
    public func preparePageLayout(_ pageLayout: NSPageLayout) -> Bool { fatalError() }
    public func prepareSavePanel(_ savePanel: NSSavePanel) -> Bool { fatalError() }
    public func presentError(_ error: any Error) -> Bool { fatalError() }
    public func presentError(_ error: any Error, modalFor window: NSWindow, delegate: Any?, didPresent didPresentSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) { fatalError() }
    public func presentedItemDidChange() { fatalError() }
    public func presentedItemDidChangeUbiquityAttributes(_ attributes: Set<URLResourceKey>) { fatalError() }
    public func presentedItemDidGain(_ version: NSFileVersion) { fatalError() }
    public func presentedItemDidLose(_ version: NSFileVersion) { fatalError() }
    public func presentedItemDidMove(to newURL: URL) { fatalError() }
    public func presentedItemDidResolveConflict(_ version: NSFileVersion) { fatalError() }
    public var presentedItemURL: URL? { get { fatalError() } }
    public class var preservesVersions: Bool { fatalError() }
    public var previewRepresentableActivityItems: [NSPreviewRepresentableActivityItem]? { get { fatalError() } set { fatalError() } }
    public func print(withSettings printSettings: [NSPrintInfo.AttributeKey : Any], showPrintPanel: Bool, delegate: Any?, didPrint didPrintSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) { fatalError() }
    public var printInfo: NSPrintInfo { get { fatalError() } set { fatalError() } }
    public func printOperation(withSettings printSettings: [NSPrintInfo.AttributeKey : Any]) throws -> NSPrintOperation { fatalError() }
    public class var readableTypes: [String] { fatalError() }
    public func relinquishPresentedItem(toReader reader: @escaping @Sendable ((@Sendable () -> Void)?) -> Void) { fatalError() }
    public func relinquishPresentedItem(toWriter writer: @escaping @Sendable ((@Sendable () -> Void)?) -> Void) { fatalError() }
    public class var restorableStateKeyPaths: [String] { fatalError() }
    public func restoreState(with coder: NSCoder) { fatalError() }
    public func restoreWindow(withIdentifier identifier: NSUserInterfaceItemIdentifier, state: NSCoder) async throws -> NSWindow { fatalError() }
    public func restoreWindow(withIdentifier identifier: NSUserInterfaceItemIdentifier, state: NSCoder, completionHandler: @escaping @Sendable (NSWindow?, (any Error)?) -> Void) { fatalError() }
    public func revert(toContentsOf url: URL, ofType typeName: String) throws { fatalError() }
    public func runModalPageLayout(with printInfo: NSPrintInfo, delegate: Any?, didRun didRunSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) { fatalError() }
    public func runModalPrintOperation(_ printOperation: NSPrintOperation, delegate: Any?, didRun didRunSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) { fatalError() }
    public func runModalSavePanel(for saveOperation: NSDocument.SaveOperationType, delegate: Any?, didSave didSaveSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) { fatalError() }
    public func save(to url: URL, ofType typeName: String, for saveOperation: NSDocument.SaveOperationType) async throws { fatalError() }
    public func save(to url: URL, ofType typeName: String, for saveOperation: NSDocument.SaveOperationType, completionHandler: @escaping ((any Error)?) -> Void) { fatalError() }
    public func save(to url: URL, ofType typeName: String, for saveOperation: NSDocument.SaveOperationType, delegate: Any?, didSave didSaveSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) { fatalError() }
    public func save(withDelegate delegate: Any?, didSave didSaveSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) { fatalError() }
    public var savePanelShowsFileFormatsControl: Bool { get { fatalError() } }
    public func savePresentedItemChanges() async throws { fatalError() }
    public func savePresentedItemChanges(completionHandler: @escaping @Sendable ((any Error)?) -> Void) { fatalError() }
    public func scheduleAutosaving() { fatalError() }
    public func setWindow(_ window: NSWindow?) { fatalError() }
    public func share(with sharingService: NSSharingService) async -> Bool { fatalError() }
    public func share(with sharingService: NSSharingService, completionHandler: ((Bool) -> Void)?) { fatalError() }
    public func shouldChangePrintInfo(_ newPrintInfo: NSPrintInfo) -> Bool { fatalError() }
    public func shouldCloseWindowController(_ windowController: NSWindowController, delegate: Any?, shouldClose shouldCloseSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) { fatalError() }
    public var shouldRunSavePanelWithAccessoryView: Bool { get { fatalError() } }
    public func stopBrowsingVersions() async { fatalError() }
    public func stopBrowsingVersions(completionHandler: (() -> Void)?) { fatalError() }
    public func unblockUserInteraction() { fatalError() }
    public func unlock() async throws { fatalError() }
    public func unlock(completionHandler: (((any Error)?) -> Void)?) { fatalError() }
    public func updateChangeCount(withToken changeCountToken: Any, for saveOperation: NSDocument.SaveOperationType) { fatalError() }
    public func updateUserActivityState(_ activity: NSUserActivity) { fatalError() }
    public var userActivity: NSUserActivity? { get { fatalError() } set { fatalError() } }
    public class var usesUbiquitousStorage: Bool { fatalError() }
    public func validateUserInterfaceItem(_ item: NSValidatedUserInterfaceItem) -> Bool { fatalError() }
    public func willNotPresentError(_ error: any Error) { fatalError() }
    public func willPresentError(_ error: any Error) -> any Error { fatalError() }
    public func windowControllerDidLoadNib(_ windowController: NSWindowController) { fatalError() }
    public func windowControllerWillLoadNib(_ windowController: NSWindowController) { fatalError() }
    public var windowNibName: NSNib.Name? { get { fatalError() } }
    public class var writableTypes: [String] { fatalError() }
    public func writableTypes(for saveOperation: NSDocument.SaveOperationType) -> [String] { fatalError() }
    public func write(to url: URL, ofType typeName: String, for saveOperation: NSDocument.SaveOperationType, originalContentsURL absoluteOriginalContentsURL: URL?) throws { fatalError() }
    public func writeSafely(to url: URL, ofType typeName: String, for saveOperation: NSDocument.SaveOperationType) throws { fatalError() }
}

public extension NSDocument.ChangeType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSDocument.SaveOperationType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSDocumentController {
    public var allowsAutomaticShareMenu: Bool { get { fatalError() } }
    public var autosavingDelay: TimeInterval { get { fatalError() } set { fatalError() } }
    public func beginOpenPanel() async -> [URL]? { fatalError() }
    public func beginOpenPanel(_ openPanel: NSOpenPanel, forTypes inTypes: [String]?) async -> Int { fatalError() }
    public func beginOpenPanel(_ openPanel: NSOpenPanel, forTypes inTypes: [String]?, completionHandler: @escaping (Int) -> Void) { fatalError() }
    public func beginOpenPanel(completionHandler: @escaping ([URL]?) -> Void) { fatalError() }
    public func closeAllDocuments(withDelegate delegate: Any?, didCloseAllSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) { fatalError() }
    public var currentDirectory: String? { get { fatalError() } }
    public var defaultType: String? { get { fatalError() } }
    public func displayName(forType typeName: String) -> String? { fatalError() }
    public var documentClassNames: [String] { get { fatalError() } }
    public func duplicateDocument(withContentsOf url: URL, copying duplicateByCopying: Bool, displayName displayNameOrNil: String?) throws -> NSDocument { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public func makeDocument(for urlOrNil: URL?, withContentsOf contentsURL: URL, ofType typeName: String) throws -> NSDocument { fatalError() }
    public func makeDocument(withContentsOf url: URL, ofType typeName: String) throws -> NSDocument { fatalError() }
    public func makeUntitledDocument(ofType typeName: String) throws -> NSDocument { fatalError() }
    public var maximumRecentDocumentCount: Int { get { fatalError() } }
    public func noteNewRecentDocument(_ document: NSDocument) { fatalError() }
    public func noteNewRecentDocumentURL(_ url: URL) { fatalError() }
    public func openDocument(withContentsOf url: URL, display displayDocument: Bool) async throws -> (NSDocument, Bool) { fatalError() }
    public func openDocument(withContentsOf url: URL, display displayDocument: Bool, completionHandler: @escaping (NSDocument?, Bool, (any Error)?) -> Void) { fatalError() }
    public func openUntitledDocumentAndDisplay(_ displayDocument: Bool) throws -> NSDocument { fatalError() }
    public func presentError(_ error: any Error) -> Bool { fatalError() }
    public func presentError(_ error: any Error, modalFor window: NSWindow, delegate: Any?, didPresent didPresentSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) { fatalError() }
    public func reopenDocument(for urlOrNil: URL?, withContentsOf contentsURL: URL, display displayDocument: Bool) async throws -> (NSDocument, Bool) { fatalError() }
    public func reopenDocument(for urlOrNil: URL?, withContentsOf contentsURL: URL, display displayDocument: Bool, completionHandler: @escaping (NSDocument?, Bool, (any Error)?) -> Void) { fatalError() }
    public func reviewUnsavedDocuments(withAlertTitle title: String?, cancellable: Bool, delegate: Any?, didReviewAllSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) { fatalError() }
    public func runModalOpenPanel(_ openPanel: NSOpenPanel, forTypes types: [String]?) -> Int { fatalError() }
    public class var shared: NSDocumentController { fatalError() }
    public func standardShareMenuItem() -> NSMenuItem { fatalError() }
    public func typeForContents(of url: URL) throws -> String { fatalError() }
    public func urlsFromRunningOpenPanel() -> [URL]? { fatalError() }
    public func validateUserInterfaceItem(_ item: NSValidatedUserInterfaceItem) -> Bool { fatalError() }
    public func willPresentError(_ error: any Error) -> any Error { fatalError() }
}

public extension NSDraggingDestination {
    public func updateDraggingItemsForDrag(_ sender: (NSDraggingInfo)?) { fatalError() }
    public func wantsPeriodicDraggingUpdates() -> Bool { fatalError() }
}

public extension NSDraggingFormation {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSDraggingImageComponent {
    public var contents: Any? { get { fatalError() } set { fatalError() } }
    public var frame: NSRect { get { fatalError() } set { fatalError() } }
    public convenience init(key: NSDraggingItem.ImageComponentKey) { fatalError() }
    public var key: NSDraggingItem.ImageComponentKey { get { fatalError() } set { fatalError() } }
}

public extension NSDraggingInfo {
    public var draggedImage: NSImage? { get { fatalError() } }
    public var draggedImageLocation: NSPoint { get { fatalError() } }
    public var draggingDestinationWindow: NSWindow? { get { fatalError() } }
    public func namesOfPromisedFilesDropped(atDestination dropDestination: URL) -> [String]? { fatalError() }
    public func resetSpringLoading() { fatalError() }
    public func slideDraggedImage(to screenPoint: NSPoint) { fatalError() }
    public var springLoadingHighlight: NSSpringLoadingHighlight { get { fatalError() } }
}

public extension NSDraggingItem {
    public var imageComponents: [NSDraggingImageComponent]? { get { fatalError() } }
}

public extension NSDraggingItem.ImageComponentKey {
    public static var icon: NSDraggingItem.ImageComponentKey { fatalError() }
    public static var label: NSDraggingItem.ImageComponentKey { fatalError() }
}

public extension NSDraggingItemEnumerationOptions {
    public static var clearNonenumeratedImages: NSDraggingItemEnumerationOptions { fatalError() }
    public static var concurrent: NSDraggingItemEnumerationOptions { fatalError() }
}

public extension NSDraggingSession {
    public var draggingLeaderIndex: Int { get { fatalError() } set { fatalError() } }
    public var draggingSequenceNumber: Int { get { fatalError() } }
    public func enumerateDraggingItems(options enumOpts: NSDraggingItemEnumerationOptions, for view: NSView?, classes classArray: [AnyClass], searchOptions: [NSPasteboard.ReadingOptionKey : Any], using block: (NSDraggingItem, Int, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
}

public extension NSDrawer {
    public func close() { fatalError() }
    public func close(_ sender: Any?) { fatalError() }
    public var contentSize: NSSize { get { fatalError() } set { fatalError() } }
    public var contentView: NSView? { get { fatalError() } set { fatalError() } }
    // UNPARSED var: unowned(unsafe) var delegate: (NSDrawerDelegate)? { get set }
    public class var didCloseNotification: NSNotification.Name { fatalError() }
    public class var didOpenNotification: NSNotification.Name { fatalError() }
    public var edge: NSRectEdge { get { fatalError() } }
    public var leadingOffset: CGFloat { get { fatalError() } set { fatalError() } }
    public var maxContentSize: NSSize { get { fatalError() } set { fatalError() } }
    public var minContentSize: NSSize { get { fatalError() } set { fatalError() } }
    public func open() { fatalError() }
    public func open(_ sender: Any?) { fatalError() }
    public func open(on edge: NSRectEdge) { fatalError() }
    // UNPARSED var: unowned(unsafe) var parentWindow: NSWindow? { get set }
    public var preferredEdge: NSRectEdge { get { fatalError() } set { fatalError() } }
    public var state: Int { get { fatalError() } }
    public func toggle(_ sender: Any?) { fatalError() }
    public var trailingOffset: CGFloat { get { fatalError() } set { fatalError() } }
    public class var willCloseNotification: NSNotification.Name { fatalError() }
    public class var willOpenNotification: NSNotification.Name { fatalError() }
}

public extension NSDrawer.State {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSEPSImageRep {
    public var boundingBox: NSRect { get { fatalError() } }
    public var epsRepresentation: Data { get { fatalError() } }
    public func prepareGState() { fatalError() }
}

public extension NSEvent {
    public var absoluteX: Int { get { fatalError() } }
    public var absoluteY: Int { get { fatalError() } }
    public var absoluteZ: Int { get { fatalError() } }
    public class func addGlobalMonitorForEvents(matching mask: NSEvent.EventTypeMask, handler block: @escaping (NSEvent) -> Void) -> Any? { fatalError() }
    public class func addLocalMonitorForEvents(matching mask: NSEvent.EventTypeMask, handler block: @escaping (NSEvent) -> NSEvent?) -> Any? { fatalError() }
    public func allTouches() -> Set<NSTouch> { fatalError() }
    public var associatedEventsMask: NSEvent.EventTypeMask { get { fatalError() } }
    public var buttonMask: NSEvent.ButtonMask { get { fatalError() } }
    public var capabilityMask: Int { get { fatalError() } }
    public var cgEvent: CGEvent? { get { fatalError() } }
    public func coalescedTouches(for touch: NSTouch) -> [NSTouch] { fatalError() }
    public var context: NSGraphicsContext? { get { fatalError() } }
    public var data1: Int { get { fatalError() } }
    public var data2: Int { get { fatalError() } }
    public var deltaZ: CGFloat { get { fatalError() } }
    public var deviceID: Int { get { fatalError() } }
    public class var doubleClickInterval: TimeInterval { fatalError() }
    public class func enterExitEvent(with type: NSEvent.EventType, location: NSPoint, modifierFlags flags: NSEvent.ModifierFlags, timestamp time: TimeInterval, windowNumber wNum: Int, context unusedPassNil: NSGraphicsContext?, eventNumber eNum: Int, trackingNumber tNum: Int, userData data: UnsafeMutableRawPointer?) -> NSEvent? { fatalError() }
    public var eventRef: UnsafeRawPointer? { get { fatalError() } }
    public class var foreverDuration: TimeInterval { fatalError() }
    public convenience init?(CGEvent cgEvent: CGEvent) { fatalError() }
    public convenience init?(cgEvent: CGEvent) { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init?(eventRef: UnsafeRawPointer) { fatalError() }
    public var isDirectionInvertedFromDevice: Bool { get { fatalError() } }
    public var isEnteringProximity: Bool { get { fatalError() } }
    public class var isMouseCoalescingEnabled: Bool { fatalError() }
    public class var isSwipeTrackingFromScrollEventsEnabled: Bool { fatalError() }
    public class var keyRepeatDelay: TimeInterval { fatalError() }
    public class var keyRepeatInterval: TimeInterval { fatalError() }
    public var magnification: CGFloat { get { fatalError() } }
    public var momentumPhase: NSEvent.Phase { get { fatalError() } }
    public class var mouseLocation: NSPoint { fatalError() }
    public var phase: NSEvent.Phase { get { fatalError() } }
    public var pointingDeviceID: Int { get { fatalError() } }
    public var pointingDeviceSerialNumber: Int { get { fatalError() } }
    public var pointingDeviceType: NSEvent.PointingDeviceType { get { fatalError() } }
    public class var pressedMouseButtons: Int { fatalError() }
    public var pressureBehavior: NSEvent.PressureBehavior { get { fatalError() } }
    public class func removeMonitor(_ eventMonitor: Any) { fatalError() }
    public var rotation: Float { get { fatalError() } }
    public var specialKey: NSEvent.SpecialKey? { get { fatalError() } }
    public var stage: Int { get { fatalError() } }
    public var stageTransition: CGFloat { get { fatalError() } }
    public class func startPeriodicEvents(afterDelay delay: TimeInterval, withPeriod period: TimeInterval) { fatalError() }
    public class func stopPeriodicEvents() { fatalError() }
    public var subtype: NSEvent.EventSubtype { get { fatalError() } }
    public var systemTabletID: Int { get { fatalError() } }
    public var tabletID: Int { get { fatalError() } }
    public var tangentialPressure: Float { get { fatalError() } }
    public var tilt: NSPoint { get { fatalError() } }
    public func touches(for view: NSView) -> Set<NSTouch> { fatalError() }
    public func touches(matching phase: NSTouch.Phase, in view: NSView?) -> Set<NSTouch> { fatalError() }
    public func trackSwipeEvent(options: NSEvent.SwipeTrackingOptions, dampenAmountThresholdMin minDampenThreshold: CGFloat, max maxDampenThreshold: CGFloat, usingHandler trackingHandler: @escaping (CGFloat, NSEvent.Phase, Bool, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public var trackingArea: NSTrackingArea? { get { fatalError() } }
    public var trackingNumber: Int { get { fatalError() } }
    public var uniqueID: UInt64 { get { fatalError() } }
    public var userData: UnsafeMutableRawPointer? { get { fatalError() } }
    public var vendorDefined: Any { get { fatalError() } }
    public var vendorID: Int { get { fatalError() } }
    public var vendorPointingDeviceType: Int { get { fatalError() } }
}

public extension NSEvent.ButtonMask {
    public static var penLowerSide: NSEvent.ButtonMask { fatalError() }
    public static var penTip: NSEvent.ButtonMask { fatalError() }
    public static var penUpperSide: NSEvent.ButtonMask { fatalError() }
}

public extension NSEvent.EventSubtype {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int16) { fatalError() }
    public static var mouseEvent: NSEvent.EventSubtype { fatalError() }
    public static var powerOff: NSEvent.EventSubtype { fatalError() }
    public static var tabletPoint: NSEvent.EventSubtype { fatalError() }
    public static var tabletProximity: NSEvent.EventSubtype { fatalError() }
}

public extension NSEvent.EventTypeMask {
    public static var any: NSEvent.EventTypeMask { fatalError() }
    public static var appKitDefined: NSEvent.EventTypeMask { fatalError() }
    public static var applicationDefined: NSEvent.EventTypeMask { fatalError() }
    public static var beginGesture: NSEvent.EventTypeMask { fatalError() }
    public static var changeMode: NSEvent.EventTypeMask { fatalError() }
    public static var cursorUpdate: NSEvent.EventTypeMask { fatalError() }
    public static var directTouch: NSEvent.EventTypeMask { fatalError() }
    public static var endGesture: NSEvent.EventTypeMask { fatalError() }
    public static var flagsChanged: NSEvent.EventTypeMask { fatalError() }
    public static var gesture: NSEvent.EventTypeMask { fatalError() }
    public init(type: NSEvent.EventType) { fatalError() }
    public static var keyDown: NSEvent.EventTypeMask { fatalError() }
    public static var keyUp: NSEvent.EventTypeMask { fatalError() }
    public static var leftMouseDown: NSEvent.EventTypeMask { fatalError() }
    public static var leftMouseDragged: NSEvent.EventTypeMask { fatalError() }
    public static var leftMouseUp: NSEvent.EventTypeMask { fatalError() }
    public static var magnify: NSEvent.EventTypeMask { fatalError() }
    public static var mouseEntered: NSEvent.EventTypeMask { fatalError() }
    public static var mouseExited: NSEvent.EventTypeMask { fatalError() }
    public static var mouseMoved: NSEvent.EventTypeMask { fatalError() }
    public static var otherMouseDown: NSEvent.EventTypeMask { fatalError() }
    public static var otherMouseDragged: NSEvent.EventTypeMask { fatalError() }
    public static var otherMouseUp: NSEvent.EventTypeMask { fatalError() }
    public static var periodic: NSEvent.EventTypeMask { fatalError() }
    public static var pressure: NSEvent.EventTypeMask { fatalError() }
    public static var rightMouseDown: NSEvent.EventTypeMask { fatalError() }
    public static var rightMouseDragged: NSEvent.EventTypeMask { fatalError() }
    public static var rightMouseUp: NSEvent.EventTypeMask { fatalError() }
    public static var rotate: NSEvent.EventTypeMask { fatalError() }
    public static var scrollWheel: NSEvent.EventTypeMask { fatalError() }
    public static var smartMagnify: NSEvent.EventTypeMask { fatalError() }
    public static var swipe: NSEvent.EventTypeMask { fatalError() }
    public static var systemDefined: NSEvent.EventTypeMask { fatalError() }
    public static var tabletPoint: NSEvent.EventTypeMask { fatalError() }
    public static var tabletProximity: NSEvent.EventTypeMask { fatalError() }
}

public extension NSEvent.GestureAxis {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSEvent.Phase {
    public static var began: NSEvent.Phase { fatalError() }
    public static var cancelled: NSEvent.Phase { fatalError() }
    public static var changed: NSEvent.Phase { fatalError() }
    public static var ended: NSEvent.Phase { fatalError() }
    public static var mayBegin: NSEvent.Phase { fatalError() }
    public static var stationary: NSEvent.Phase { fatalError() }
}

public extension NSEvent.PointingDeviceType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSEvent.PressureBehavior {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSEvent.SpecialKey {
    public static var backTab: NSEvent.SpecialKey { fatalError() }
    public static var backspace: NSEvent.SpecialKey { fatalError() }
    public static var begin: NSEvent.SpecialKey { fatalError() }
    public static var `break`: NSEvent.SpecialKey { fatalError() }
    public static var carriageReturn: NSEvent.SpecialKey { fatalError() }
    public static var clearDisplay: NSEvent.SpecialKey { fatalError() }
    public static var clearLine: NSEvent.SpecialKey { fatalError() }
    public static var delete: NSEvent.SpecialKey { fatalError() }
    public static var deleteCharacter: NSEvent.SpecialKey { fatalError() }
    public static var deleteForward: NSEvent.SpecialKey { fatalError() }
    public static var deleteLine: NSEvent.SpecialKey { fatalError() }
    public static var downArrow: NSEvent.SpecialKey { fatalError() }
    public static var end: NSEvent.SpecialKey { fatalError() }
    public static var enter: NSEvent.SpecialKey { fatalError() }
    public static var execute: NSEvent.SpecialKey { fatalError() }
    public static var f1: NSEvent.SpecialKey { fatalError() }
    public static var f10: NSEvent.SpecialKey { fatalError() }
    public static var f11: NSEvent.SpecialKey { fatalError() }
    public static var f12: NSEvent.SpecialKey { fatalError() }
    public static var f13: NSEvent.SpecialKey { fatalError() }
    public static var f14: NSEvent.SpecialKey { fatalError() }
    public static var f15: NSEvent.SpecialKey { fatalError() }
    public static var f16: NSEvent.SpecialKey { fatalError() }
    public static var f17: NSEvent.SpecialKey { fatalError() }
    public static var f18: NSEvent.SpecialKey { fatalError() }
    public static var f19: NSEvent.SpecialKey { fatalError() }
    public static var f2: NSEvent.SpecialKey { fatalError() }
    public static var f20: NSEvent.SpecialKey { fatalError() }
    public static var f21: NSEvent.SpecialKey { fatalError() }
    public static var f22: NSEvent.SpecialKey { fatalError() }
    public static var f23: NSEvent.SpecialKey { fatalError() }
    public static var f24: NSEvent.SpecialKey { fatalError() }
    public static var f25: NSEvent.SpecialKey { fatalError() }
    public static var f26: NSEvent.SpecialKey { fatalError() }
    public static var f27: NSEvent.SpecialKey { fatalError() }
    public static var f28: NSEvent.SpecialKey { fatalError() }
    public static var f29: NSEvent.SpecialKey { fatalError() }
    public static var f3: NSEvent.SpecialKey { fatalError() }
    public static var f30: NSEvent.SpecialKey { fatalError() }
    public static var f31: NSEvent.SpecialKey { fatalError() }
    public static var f32: NSEvent.SpecialKey { fatalError() }
    public static var f33: NSEvent.SpecialKey { fatalError() }
    public static var f34: NSEvent.SpecialKey { fatalError() }
    public static var f35: NSEvent.SpecialKey { fatalError() }
    public static var f4: NSEvent.SpecialKey { fatalError() }
    public static var f5: NSEvent.SpecialKey { fatalError() }
    public static var f6: NSEvent.SpecialKey { fatalError() }
    public static var f7: NSEvent.SpecialKey { fatalError() }
    public static var f8: NSEvent.SpecialKey { fatalError() }
    public static var f9: NSEvent.SpecialKey { fatalError() }
    public static var find: NSEvent.SpecialKey { fatalError() }
    public static var formFeed: NSEvent.SpecialKey { fatalError() }
    public static var help: NSEvent.SpecialKey { fatalError() }
    public static var home: NSEvent.SpecialKey { fatalError() }
    public static var insert: NSEvent.SpecialKey { fatalError() }
    public static var insertCharacter: NSEvent.SpecialKey { fatalError() }
    public static var insertLine: NSEvent.SpecialKey { fatalError() }
    public static var leftArrow: NSEvent.SpecialKey { fatalError() }
    public static var lineSeparator: NSEvent.SpecialKey { fatalError() }
    public static var menu: NSEvent.SpecialKey { fatalError() }
    public static var modeSwitch: NSEvent.SpecialKey { fatalError() }
    public static var newline: NSEvent.SpecialKey { fatalError() }
    public static var next: NSEvent.SpecialKey { fatalError() }
    public static var pageDown: NSEvent.SpecialKey { fatalError() }
    public static var pageUp: NSEvent.SpecialKey { fatalError() }
    public static var paragraphSeparator: NSEvent.SpecialKey { fatalError() }
    public static var pause: NSEvent.SpecialKey { fatalError() }
    public static var prev: NSEvent.SpecialKey { fatalError() }
    public static var print: NSEvent.SpecialKey { fatalError() }
    public static var printScreen: NSEvent.SpecialKey { fatalError() }
    public static var redo: NSEvent.SpecialKey { fatalError() }
    public static var reset: NSEvent.SpecialKey { fatalError() }
    public static var rightArrow: NSEvent.SpecialKey { fatalError() }
    public static var scrollLock: NSEvent.SpecialKey { fatalError() }
    public static var select: NSEvent.SpecialKey { fatalError() }
    public static var stop: NSEvent.SpecialKey { fatalError() }
    public static var sysReq: NSEvent.SpecialKey { fatalError() }
    public static var system: NSEvent.SpecialKey { fatalError() }
    public static var tab: NSEvent.SpecialKey { fatalError() }
    public static var undo: NSEvent.SpecialKey { fatalError() }
    public var unicodeScalar: Unicode.Scalar { get { fatalError() } }
    public static var upArrow: NSEvent.SpecialKey { fatalError() }
    public static var user: NSEvent.SpecialKey { fatalError() }
}

public extension NSEvent.SwipeTrackingOptions {
    public static var clampGestureAmount: NSEvent.SwipeTrackingOptions { fatalError() }
    public static var lockDirection: NSEvent.SwipeTrackingOptions { fatalError() }
}

public extension NSFilePromiseProvider {
    public var delegate: (NSFilePromiseProviderDelegate)? { get { fatalError() } set { fatalError() } }
    public var fileType: String { get { fatalError() } set { fatalError() } }
    public convenience init(fileType: String, delegate: NSFilePromiseProviderDelegate) { fatalError() }
    public var userInfo: Any? { get { fatalError() } set { fatalError() } }
}

public extension NSFilePromiseReceiver {
    public var fileNames: [String] { get { fatalError() } }
    public var fileTypes: [String] { get { fatalError() } }
    public convenience init?(pasteboardPropertyList propertyList: Any, ofType type: NSPasteboard.PasteboardType) { fatalError() }
    public class var readableDraggedTypes: [String] { fatalError() }
    public func receivePromisedFiles(atDestination destinationDir: URL, options: [AnyHashable : Any], operationQueue: OperationQueue, reader: @escaping (URL, (any Error)?) -> Void) { fatalError() }
}

public extension NSFindPanelAction {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSFindPanelSubstringMatchType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSFocusRingPlacement {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
    public func set() { fatalError() }
}

public extension NSFocusRingType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSFont {
    public func advancement(forCGGlyph glyph: CGGlyph) -> NSSize { fatalError() }
    public func advancement(forGlyph glyph: NSGlyph) -> NSSize { fatalError() }
    public class var antialiasThresholdChangedNotification: NSNotification.Name { fatalError() }
    public func boundingRect(forCGGlyph glyph: CGGlyph) -> NSRect { fatalError() }
    public func boundingRect(forGlyph glyph: NSGlyph) -> NSRect { fatalError() }
    public class func controlContentFont(ofSize fontSize: CGFloat) -> NSFont { fatalError() }
    public var coveredCharacterSet: CharacterSet { get { fatalError() } }
    public var displayName: String? { get { fatalError() } }
    public var familyName: String? { get { fatalError() } }
    public var fontDescriptor: NSFontDescriptor { get { fatalError() } }
    public class var fontSetChangedNotification: NSNotification.Name { fatalError() }
    public func getAdvancements(_ advancements: NSSizeArray, forCGGlyphs glyphs: UnsafePointer<CGGlyph>, count glyphCount: Int) { fatalError() }
    public func getAdvancements(_ advancements: NSSizeArray, forGlyphs glyphs: UnsafePointer<NSGlyph>, count glyphCount: Int) { fatalError() }
    public func getAdvancements(_ advancements: NSSizeArray, forPackedGlyphs packedGlyphs: UnsafeRawPointer, length: Int) { fatalError() }
    public func getBoundingRects(_ bounds: NSRectArray, forCGGlyphs glyphs: UnsafePointer<CGGlyph>, count glyphCount: Int) { fatalError() }
    public func getBoundingRects(_ bounds: NSRectArray, forGlyphs glyphs: UnsafePointer<NSGlyph>, count glyphCount: Int) { fatalError() }
    public func glyph(withName name: String) -> NSGlyph { fatalError() }
    public class var identityMatrix: UnsafePointer<CGFloat> { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init?(descriptor fontDescriptor: NSFontDescriptor, size fontSize: CGFloat) { fatalError() }
    public convenience init?(descriptor fontDescriptor: NSFontDescriptor, textTransform: AffineTransform?) { fatalError() }
    public convenience init?(name fontName: String, matrix fontMatrix: UnsafePointer<CGFloat>) { fatalError() }
    public convenience init?(name fontName: String, size fontSize: CGFloat) { fatalError() }
    public var isFixedPitch: Bool { get { fatalError() } }
    public var isVertical: Bool { get { fatalError() } }
    public var italicAngle: CGFloat { get { fatalError() } }
    public class var labelFontSize: CGFloat { fatalError() }
    public var matrix: UnsafePointer<CGFloat> { get { fatalError() } }
    public class func menuBarFont(ofSize fontSize: CGFloat) -> NSFont { fatalError() }
    public class func menuFont(ofSize fontSize: CGFloat) -> NSFont { fatalError() }
    public class func messageFont(ofSize fontSize: CGFloat) -> NSFont { fatalError() }
    public class func monospacedDigitSystemFont(ofSize fontSize: CGFloat, weight: NSFont.Weight) -> NSFont { fatalError() }
    public var mostCompatibleStringEncoding: UInt { get { fatalError() } }
    public var numberOfGlyphs: Int { get { fatalError() } }
    public class func paletteFont(ofSize fontSize: CGFloat) -> NSFont { fatalError() }
    public class func preferredFont(forTextStyle style: NSFont.TextStyle, options: [NSFont.TextStyleOptionKey : Any]) -> NSFont { fatalError() }
    public var printer: NSFont { get { fatalError() } }
    public var renderingMode: NSFontRenderingMode { get { fatalError() } }
    public var screen: NSFont { get { fatalError() } }
    public func screenFont(with renderingMode: NSFontRenderingMode) -> NSFont { fatalError() }
    public func set() { fatalError() }
    public func set(in graphicsContext: NSGraphicsContext) { fatalError() }
    public class func setUser(_ font: NSFont?) { fatalError() }
    public class func setUserFixedPitch(_ font: NSFont?) { fatalError() }
    public var textTransform: AffineTransform { get { fatalError() } }
    public class func titleBarFont(ofSize fontSize: CGFloat) -> NSFont { fatalError() }
    public class func toolTipsFont(ofSize fontSize: CGFloat) -> NSFont { fatalError() }
    public var underlinePosition: CGFloat { get { fatalError() } }
    public var underlineThickness: CGFloat { get { fatalError() } }
    public class func userFixedPitchFont(ofSize fontSize: CGFloat) -> NSFont? { fatalError() }
    public class func userFont(ofSize fontSize: CGFloat) -> NSFont? { fatalError() }
    public var vertical: NSFont { get { fatalError() } }
    public func withSize(_ fontSize: CGFloat) -> NSFont { fatalError() }
}

public extension NSFont.TextStyle {
    public static var body: NSFont.TextStyle { fatalError() }
    public static var callout: NSFont.TextStyle { fatalError() }
    public static var caption1: NSFont.TextStyle { fatalError() }
    public static var caption2: NSFont.TextStyle { fatalError() }
    public static var footnote: NSFont.TextStyle { fatalError() }
    public static var headline: NSFont.TextStyle { fatalError() }
    public static var largeTitle: NSFont.TextStyle { fatalError() }
    public static var subheadline: NSFont.TextStyle { fatalError() }
    public static var title1: NSFont.TextStyle { fatalError() }
    public static var title2: NSFont.TextStyle { fatalError() }
    public static var title3: NSFont.TextStyle { fatalError() }
}

public extension NSFont.Weight {
    public static func +(lhs: Self.RawValue, rhs: Self) -> Self { fatalError() }
    public static func +=(lhs: inout Self, rhs: Self.RawValue) { fatalError() }
    public static func -(lhs: Self, rhs: Self) -> Self.RawValue { fatalError() }
    public static func -=(lhs: inout Self, rhs: Self.RawValue) { fatalError() }
    public static prefix func ...(minimum: Self) -> PartialRangeFrom<Self> { fatalError() }
    public static func ...(minimum: Self, maximum: Self) -> ClosedRange<Self> { fatalError() }
    public static prefix func ..<(maximum: Self) -> PartialRangeUpTo<Self> { fatalError() }
    public static var black: NSFont.Weight { fatalError() }
    public static var bold: NSFont.Weight { fatalError() }
    public static var heavy: NSFont.Weight { fatalError() }
    public static var light: NSFont.Weight { fatalError() }
    public static var medium: NSFont.Weight { fatalError() }
    public static var regular: NSFont.Weight { fatalError() }
    public static var semibold: NSFont.Weight { fatalError() }
    public static var thin: NSFont.Weight { fatalError() }
    public static var ultraLight: NSFont.Weight { fatalError() }
}

public extension NSFont.Width {
    public static func +(lhs: Self.RawValue, rhs: Self) -> Self { fatalError() }
    public static func +=(lhs: inout Self, rhs: Self.RawValue) { fatalError() }
    public static func -(lhs: Self, rhs: Self) -> Self.RawValue { fatalError() }
    public static func -=(lhs: inout Self, rhs: Self.RawValue) { fatalError() }
    public static prefix func ...(minimum: Self) -> PartialRangeFrom<Self> { fatalError() }
    public static func ...(minimum: Self, maximum: Self) -> ClosedRange<Self> { fatalError() }
    public static prefix func ..<(maximum: Self) -> PartialRangeUpTo<Self> { fatalError() }
    public static var compressed: NSFont.Width { fatalError() }
    public static var condensed: NSFont.Width { fatalError() }
    public static var expanded: NSFont.Width { fatalError() }
    public static var standard: NSFont.Width { fatalError() }
}

public extension NSFontAction {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSFontAssetRequest {
    public func download(withCompletionHandler completionHandler: @escaping ((any Error)?) -> Bool) { fatalError() }
    public var downloadedFontDescriptors: [NSFontDescriptor] { get { fatalError() } }
    public convenience init(fontDescriptors: [NSFontDescriptor], options: NSFontAssetRequest.Options) { fatalError() }
    public var progress: Progress { get { fatalError() } }
}

public extension NSFontAssetRequest.Options {
    public static var usesStandardUI: NSFontAssetRequest.Options { fatalError() }
}

public extension NSFontCollection {
    public class var actionUserInfoKey: NSFontCollection.UserInfoKey { fatalError() }
    public class var allFontCollectionNames: [NSFontCollection.Name] { fatalError() }
    public class var didChangeNotification: NSNotification.Name { fatalError() }
    public var exclusionDescriptors: [NSFontDescriptor]? { get { fatalError() } }
    public class func hide(withName name: NSFontCollection.Name, visibility: NSFontCollection.Visibility) throws { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(descriptors queryDescriptors: [NSFontDescriptor]) { fatalError() }
    public convenience init?(locale: Locale) { fatalError() }
    public convenience init?(name: NSFontCollection.Name) { fatalError() }
    public convenience init?(name: NSFontCollection.Name, visibility: NSFontCollection.Visibility) { fatalError() }
    public var matchingDescriptors: [NSFontDescriptor]? { get { fatalError() } }
    public func matchingDescriptors(forFamily family: String) -> [NSFontDescriptor]? { fatalError() }
    public func matchingDescriptors(forFamily family: String, options: [NSFontCollectionMatchingOptionKey : NSNumber]?) -> [NSFontDescriptor]? { fatalError() }
    public func matchingDescriptors(options: [NSFontCollectionMatchingOptionKey : NSNumber]?) -> [NSFontDescriptor]? { fatalError() }
    public class var nameUserInfoKey: NSFontCollection.UserInfoKey { fatalError() }
    public class var oldNameUserInfoKey: NSFontCollection.UserInfoKey { fatalError() }
    public var queryDescriptors: [NSFontDescriptor]? { get { fatalError() } }
    public class func rename(fromName oldName: NSFontCollection.Name, visibility: NSFontCollection.Visibility, toName newName: NSFontCollection.Name) throws { fatalError() }
    public class func show(_ collection: NSFontCollection, withName name: NSFontCollection.Name, visibility: NSFontCollection.Visibility) throws { fatalError() }
    public class var visibilityUserInfoKey: NSFontCollection.UserInfoKey { fatalError() }
    public class var withAllAvailableDescriptors: NSFontCollection { fatalError() }
}

public extension NSFontCollection.ActionTypeKey {
    public static var hidden: NSFontCollection.ActionTypeKey { fatalError() }
    public static var renamed: NSFontCollection.ActionTypeKey { fatalError() }
    public static var shown: NSFontCollection.ActionTypeKey { fatalError() }
}

public extension NSFontCollection.Name {
    public static var allFonts: NSFontCollection.Name { fatalError() }
    public static var favorites: NSFontCollection.Name { fatalError() }
    public static var recentlyUsed: NSFontCollection.Name { fatalError() }
    public static var user: NSFontCollection.Name { fatalError() }
}

public extension NSFontCollection.Visibility {
    public static var computer: NSFontCollection.Visibility { fatalError() }
    public static var process: NSFontCollection.Visibility { fatalError() }
    public static var user: NSFontCollection.Visibility { fatalError() }
}

public extension NSFontCollectionMatchingOptionKey {
    public static var disallowAutoActivationOption: NSFontCollectionMatchingOptionKey { fatalError() }
    public static var includeDisabledFontsOption: NSFontCollectionMatchingOptionKey { fatalError() }
    public static var removeDuplicatesOption: NSFontCollectionMatchingOptionKey { fatalError() }
}

public extension NSFontCollectionOptions {
    public static var applicationOnlyMask: NSFontCollectionOptions { fatalError() }
}

public extension NSFontDescriptor {
    public func addingAttributes(_ attributes: [NSFontDescriptor.AttributeName : Any]) -> NSFontDescriptor { fatalError() }
    public var fontAttributes: [NSFontDescriptor.AttributeName : Any] { get { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(fontAttributes attributes: [NSFontDescriptor.AttributeName : Any]?) { fatalError() }
    public convenience init(name fontName: String, matrix: AffineTransform) { fatalError() }
    public convenience init(name fontName: String, size: CGFloat) { fatalError() }
    public func matchingFontDescriptor(withMandatoryKeys mandatoryKeys: Set<NSFontDescriptor.AttributeName>?) -> NSFontDescriptor? { fatalError() }
    public func matchingFontDescriptors(withMandatoryKeys mandatoryKeys: Set<NSFontDescriptor.AttributeName>?) -> [NSFontDescriptor] { fatalError() }
    public var matrix: AffineTransform? { get { fatalError() } }
    public func object(forKey attribute: NSFontDescriptor.AttributeName) -> Any? { fatalError() }
    public var pointSize: CGFloat { get { fatalError() } }
    public var postscriptName: String? { get { fatalError() } }
    public class func preferredFontDescriptor(forTextStyle style: NSFont.TextStyle, options: [NSFont.TextStyleOptionKey : Any]) -> NSFontDescriptor { fatalError() }
    public var requiresFontAssetRequest: Bool { get { fatalError() } }
    public var symbolicTraits: NSFontDescriptor.SymbolicTraits { get { fatalError() } }
    public func withDesign(_ design: NSFontDescriptor.SystemDesign) -> Self? { fatalError() }
    public func withFace(_ newFace: String) -> NSFontDescriptor { fatalError() }
    public func withFamily(_ newFamily: String) -> NSFontDescriptor { fatalError() }
    public func withMatrix(_ matrix: AffineTransform) -> NSFontDescriptor { fatalError() }
    public func withSize(_ newPointSize: CGFloat) -> NSFontDescriptor { fatalError() }
    public func withSymbolicTraits(_ symbolicTraits: NSFontDescriptor.SymbolicTraits) -> NSFontDescriptor { fatalError() }
}

public extension NSFontDescriptor.AttributeName {
    public static var cascadeList: NSFontDescriptor.AttributeName { fatalError() }
    public static var characterSet: NSFontDescriptor.AttributeName { fatalError() }
    public static var face: NSFontDescriptor.AttributeName { fatalError() }
    public static var family: NSFontDescriptor.AttributeName { fatalError() }
    public static var featureSettings: NSFontDescriptor.AttributeName { fatalError() }
    public static var fixedAdvance: NSFontDescriptor.AttributeName { fatalError() }
    public static var matrix: NSFontDescriptor.AttributeName { fatalError() }
    public static var name: NSFontDescriptor.AttributeName { fatalError() }
    public static var size: NSFontDescriptor.AttributeName { fatalError() }
    public static var traits: NSFontDescriptor.AttributeName { fatalError() }
    public static var variation: NSFontDescriptor.AttributeName { fatalError() }
    public static var visibleName: NSFontDescriptor.AttributeName { fatalError() }
}

public extension NSFontDescriptor.FeatureKey {
    public static var selectorIdentifier: NSFontDescriptor.FeatureKey { fatalError() }
    public static var typeIdentifier: NSFontDescriptor.FeatureKey { fatalError() }
}

public extension NSFontDescriptor.SymbolicTraits {
    public static var UIOptimized: NSFontDescriptor.SymbolicTraits { fatalError() }
    public static var bold: NSFontDescriptor.SymbolicTraits { fatalError() }
    public static var classClarendonSerifs: NSFontDescriptor.SymbolicTraits { fatalError() }
    public static var classFreeformSerifs: NSFontDescriptor.SymbolicTraits { fatalError() }
    public static var classMask: NSFontDescriptor.SymbolicTraits { fatalError() }
    public static var classModernSerifs: NSFontDescriptor.SymbolicTraits { fatalError() }
    public static var classOldStyleSerifs: NSFontDescriptor.SymbolicTraits { fatalError() }
    public static var classOrnamentals: NSFontDescriptor.SymbolicTraits { fatalError() }
    public static var classSansSerif: NSFontDescriptor.SymbolicTraits { fatalError() }
    public static var classScripts: NSFontDescriptor.SymbolicTraits { fatalError() }
    public static var classSlabSerifs: NSFontDescriptor.SymbolicTraits { fatalError() }
    public static var classSymbolic: NSFontDescriptor.SymbolicTraits { fatalError() }
    public static var classTransitionalSerifs: NSFontDescriptor.SymbolicTraits { fatalError() }
    public static var condensed: NSFontDescriptor.SymbolicTraits { fatalError() }
    public static var expanded: NSFontDescriptor.SymbolicTraits { fatalError() }
    public static var italic: NSFontDescriptor.SymbolicTraits { fatalError() }
    public static var looseLeading: NSFontDescriptor.SymbolicTraits { fatalError() }
    public static var monoSpace: NSFontDescriptor.SymbolicTraits { fatalError() }
    public static var tightLeading: NSFontDescriptor.SymbolicTraits { fatalError() }
    public static var vertical: NSFontDescriptor.SymbolicTraits { fatalError() }
}

public extension NSFontDescriptor.SystemDesign {
    public static var `default`: NSFontDescriptor.SystemDesign { fatalError() }
    public static var monospaced: NSFontDescriptor.SystemDesign { fatalError() }
    public static var rounded: NSFontDescriptor.SystemDesign { fatalError() }
    public static var serif: NSFontDescriptor.SystemDesign { fatalError() }
}

public extension NSFontDescriptor.TraitKey {
    public static var slant: NSFontDescriptor.TraitKey { fatalError() }
    public static var symbolic: NSFontDescriptor.TraitKey { fatalError() }
    public static var weight: NSFontDescriptor.TraitKey { fatalError() }
    public static var width: NSFontDescriptor.TraitKey { fatalError() }
}

public extension NSFontDescriptor.VariationKey {
    public static var defaultValue: NSFontDescriptor.VariationKey { fatalError() }
    public static var identifier: NSFontDescriptor.VariationKey { fatalError() }
    public static var maximumValue: NSFontDescriptor.VariationKey { fatalError() }
    public static var minimumValue: NSFontDescriptor.VariationKey { fatalError() }
    public static var name: NSFontDescriptor.VariationKey { fatalError() }
}

public extension NSFontManager {
    public var action: Selector { get { fatalError() } set { fatalError() } }
    public func addCollection(_ collectionName: String, options collectionOptions: NSFontCollectionOptions) -> Bool { fatalError() }
    public func addFontDescriptors(_ descriptors: [Any], toCollection collectionName: String) { fatalError() }
    public func addFontTrait(_ sender: Any?) { fatalError() }
    public var availableFontFamilies: [String] { get { fatalError() } }
    public func availableFontNames(matching descriptor: NSFontDescriptor) -> [Any]? { fatalError() }
    public func availableFontNames(with someTraits: NSFontTraitMask) -> [String]? { fatalError() }
    public var availableFonts: [String] { get { fatalError() } }
    public func availableMembers(ofFontFamily fam: String) -> [[Any]]? { fatalError() }
    public var collectionNames: [Any] { get { fatalError() } }
    public func convert(_ fontObj: NSFont) -> NSFont { fatalError() }
    public func convert(_ fontObj: NSFont, toFace typeface: String) -> NSFont? { fatalError() }
    public func convert(_ fontObj: NSFont, toFamily family: String) -> NSFont { fatalError() }
    public func convert(_ fontObj: NSFont, toHaveTrait trait: NSFontTraitMask) -> NSFont { fatalError() }
    public func convert(_ fontObj: NSFont, toNotHaveTrait trait: NSFontTraitMask) -> NSFont { fatalError() }
    public func convert(_ fontObj: NSFont, toSize size: CGFloat) -> NSFont { fatalError() }
    public func convertAttributes(_ attributes: [String : Any]) -> [String : Any] { fatalError() }
    public func convertFontTraits(_ traits: NSFontTraitMask) -> NSFontTraitMask { fatalError() }
    public func convertWeight(_ upFlag: Bool, of fontObj: NSFont) -> NSFont { fatalError() }
    public var currentFontAction: NSFontAction { get { fatalError() } }
    // UNPARSED var: unowned(unsafe) var delegate: AnyObject? { get set }
    public func font(withFamily family: String, traits: NSFontTraitMask, weight: Int, size: CGFloat) -> NSFont? { fatalError() }
    public func fontDescriptors(inCollection collectionNames: String) -> [Any]? { fatalError() }
    public func fontMenu(_ create: Bool) -> NSMenu? { fatalError() }
    public func fontNamed(_ fName: String, hasTraits someTraits: NSFontTraitMask) -> Bool { fatalError() }
    public func fontPanel(_ create: Bool) -> NSFontPanel? { fatalError() }
    public var isEnabled: Bool { get { fatalError() } set { fatalError() } }
    public var isMultiple: Bool { get { fatalError() } }
    public func localizedName(forFamily family: String, face faceKey: String?) -> String { fatalError() }
    public func modifyFont(_ sender: Any?) { fatalError() }
    public func modifyFontViaPanel(_ sender: Any?) { fatalError() }
    public func orderFrontFontPanel(_ sender: Any?) { fatalError() }
    public func orderFrontStylesPanel(_ sender: Any?) { fatalError() }
    public func removeCollection(_ collectionName: String) -> Bool { fatalError() }
    public func removeFontDescriptor(_ descriptor: NSFontDescriptor, fromCollection collection: String) { fatalError() }
    public func removeFontTrait(_ sender: Any?) { fatalError() }
    public var selectedFont: NSFont? { get { fatalError() } }
    public func sendAction() -> Bool { fatalError() }
    public class func setFontManagerFactory(_ factoryId: AnyClass?) { fatalError() }
    public func setFontMenu(_ newMenu: NSMenu) { fatalError() }
    public class func setFontPanelFactory(_ factoryId: AnyClass?) { fatalError() }
    public func setSelectedAttributes(_ attributes: [String : Any], isMultiple flag: Bool) { fatalError() }
    public func setSelectedFont(_ fontObj: NSFont, isMultiple flag: Bool) { fatalError() }
    public class var shared: NSFontManager { fatalError() }
    public var target: AnyObject? { get { fatalError() } set { fatalError() } }
    public func traits(of fontObj: NSFont) -> NSFontTraitMask { fatalError() }
    public func weight(of fontObj: NSFont) -> Int { fatalError() }
}

public extension NSFontPanel {
    public var accessoryView: NSView? { get { fatalError() } set { fatalError() } }
    public func convert(_ fontObj: NSFont) -> NSFont { fatalError() }
    public var isEnabled: Bool { get { fatalError() } set { fatalError() } }
    public func reloadDefaultFontFamilies() { fatalError() }
    public func setPanelFont(_ fontObj: NSFont, isMultiple flag: Bool) { fatalError() }
    public class var shared: NSFontPanel { fatalError() }
    public class var sharedFontPanelExists: Bool { fatalError() }
}

public extension NSFontPanel.ModeMask {
    public static var allEffects: NSFontPanel.ModeMask { fatalError() }
    public static var allModes: NSFontPanel.ModeMask { fatalError() }
    public static var collection: NSFontPanel.ModeMask { fatalError() }
    public static var documentColorEffect: NSFontPanel.ModeMask { fatalError() }
    public static var face: NSFontPanel.ModeMask { fatalError() }
    public static var shadowEffect: NSFontPanel.ModeMask { fatalError() }
    public static var size: NSFontPanel.ModeMask { fatalError() }
    public static var standardModes: NSFontPanel.ModeMask { fatalError() }
    public static var strikethroughEffect: NSFontPanel.ModeMask { fatalError() }
    public static var textColorEffect: NSFontPanel.ModeMask { fatalError() }
    public static var underlineEffect: NSFontPanel.ModeMask { fatalError() }
}

public extension NSFontRenderingMode {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSFontTraitMask {
    public static var boldFontMask: NSFontTraitMask { fatalError() }
    public static var compressedFontMask: NSFontTraitMask { fatalError() }
    public static var condensedFontMask: NSFontTraitMask { fatalError() }
    public static var expandedFontMask: NSFontTraitMask { fatalError() }
    public static var fixedPitchFontMask: NSFontTraitMask { fatalError() }
    public static var italicFontMask: NSFontTraitMask { fatalError() }
    public static var narrowFontMask: NSFontTraitMask { fatalError() }
    public static var nonStandardCharacterSetFontMask: NSFontTraitMask { fatalError() }
    public static var posterFontMask: NSFontTraitMask { fatalError() }
    public static var smallCapsFontMask: NSFontTraitMask { fatalError() }
    public static var unboldFontMask: NSFontTraitMask { fatalError() }
    public static var unitalicFontMask: NSFontTraitMask { fatalError() }
}

public extension NSForm {
    public func addEntry(_ title: String) -> NSFormCell { fatalError() }
    public func indexOfCell(withTag tag: Int) -> Int { fatalError() }
    public func indexOfSelectedItem() -> Int { fatalError() }
    public func insertEntry(_ title: String, at index: Int) -> NSFormCell! { fatalError() }
    public func preferredTextFieldWidth() -> CGFloat { fatalError() }
    public func removeEntry(at index: Int) { fatalError() }
    public func setBezeled(_ flag: Bool) { fatalError() }
    public func setBordered(_ flag: Bool) { fatalError() }
    public func setEntryWidth(_ width: CGFloat) { fatalError() }
    public func setInterlineSpacing(_ spacing: CGFloat) { fatalError() }
    public func setPreferredTextFieldWidth(_ preferredWidth: CGFloat) { fatalError() }
    public func setTextAlignment(_ mode: NSTextAlignment) { fatalError() }
    public func setTextBaseWritingDirection(_ writingDirection: NSWritingDirection) { fatalError() }
    public func setTextFont(_ fontObj: NSFont) { fatalError() }
    public func setTitleAlignment(_ mode: NSTextAlignment) { fatalError() }
    public func setTitleBaseWritingDirection(_ writingDirection: NSWritingDirection) { fatalError() }
    public func setTitleFont(_ fontObj: NSFont) { fatalError() }
}

public extension NSFormCell {
    public var attributedTitle: NSAttributedString { get { fatalError() } set { fatalError() } }
    public var placeholderAttributedString: NSAttributedString? { get { fatalError() } set { fatalError() } }
    public var placeholderString: String? { get { fatalError() } set { fatalError() } }
    public var preferredTextFieldWidth: CGFloat { get { fatalError() } set { fatalError() } }
    public var titleAlignment: NSTextAlignment { get { fatalError() } set { fatalError() } }
    public var titleBaseWritingDirection: NSWritingDirection { get { fatalError() } set { fatalError() } }
    public var titleFont: NSFont { get { fatalError() } set { fatalError() } }
    public var titleWidth: CGFloat { get { fatalError() } set { fatalError() } }
    public func titleWidth(_ size: NSSize) -> CGFloat { fatalError() }
}

public extension NSGestureRecognizer {
    public var action: Selector? { get { fatalError() } set { fatalError() } }
    public var allowedTouchTypes: NSTouch.TouchTypeMask { get { fatalError() } set { fatalError() } }
    public func canBePrevented(by preventingGestureRecognizer: NSGestureRecognizer) -> Bool { fatalError() }
    public func canPrevent(_ preventedGestureRecognizer: NSGestureRecognizer) -> Bool { fatalError() }
    public var delaysKeyEvents: Bool { get { fatalError() } set { fatalError() } }
    public var delaysMagnificationEvents: Bool { get { fatalError() } set { fatalError() } }
    public var delaysOtherMouseButtonEvents: Bool { get { fatalError() } set { fatalError() } }
    public var delaysPrimaryMouseButtonEvents: Bool { get { fatalError() } set { fatalError() } }
    public var delaysRotationEvents: Bool { get { fatalError() } set { fatalError() } }
    public var delaysSecondaryMouseButtonEvents: Bool { get { fatalError() } set { fatalError() } }
    public var delegate: (NSGestureRecognizerDelegate)? { get { fatalError() } set { fatalError() } }
    public func flagsChanged(with event: NSEvent) { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(target: Any?, action: Selector?) { fatalError() }
    public var isEnabled: Bool { get { fatalError() } set { fatalError() } }
    public func keyDown(with event: NSEvent) { fatalError() }
    public func keyUp(with event: NSEvent) { fatalError() }
    public func location(in view: NSView?) -> NSPoint { fatalError() }
    public func magnify(with event: NSEvent) { fatalError() }
    public func mouseDown(with event: NSEvent) { fatalError() }
    public func mouseDragged(with event: NSEvent) { fatalError() }
    public func mouseUp(with event: NSEvent) { fatalError() }
    public func otherMouseDown(with event: NSEvent) { fatalError() }
    public func otherMouseDragged(with event: NSEvent) { fatalError() }
    public func otherMouseUp(with event: NSEvent) { fatalError() }
    public func pressureChange(with event: NSEvent) { fatalError() }
    public var pressureConfiguration: NSPressureConfiguration { get { fatalError() } set { fatalError() } }
    public func reset() { fatalError() }
    public func rightMouseDown(with event: NSEvent) { fatalError() }
    public func rightMouseDragged(with event: NSEvent) { fatalError() }
    public func rightMouseUp(with event: NSEvent) { fatalError() }
    public func rotate(with event: NSEvent) { fatalError() }
    public func shouldBeRequiredToFail(by otherGestureRecognizer: NSGestureRecognizer) -> Bool { fatalError() }
    public func shouldRequireFailure(of otherGestureRecognizer: NSGestureRecognizer) -> Bool { fatalError() }
    public var state: NSGestureRecognizer.State { get { fatalError() } set { fatalError() } }
    public func tabletPoint(with event: NSEvent) { fatalError() }
    public var target: AnyObject? { get { fatalError() } set { fatalError() } }
    public func touchesBegan(with event: NSEvent) { fatalError() }
    public func touchesCancelled(with event: NSEvent) { fatalError() }
    public func touchesEnded(with event: NSEvent) { fatalError() }
    public func touchesMoved(with event: NSEvent) { fatalError() }
    public var view: NSView? { get { fatalError() } }
}

public extension NSGestureRecognizer.State {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
    public static var recognized: NSGestureRecognizer.State { fatalError() }
}

public extension NSGlyphGenerator {
    public func generateGlyphs(for glyphStorage: NSGlyphStorage, desiredNumberOfCharacters nChars: Int, glyphIndex: UnsafeMutablePointer<Int>?, characterIndex charIndex: UnsafeMutablePointer<Int>?) { fatalError() }
    public class var shared: NSGlyphGenerator { fatalError() }
}

public extension NSGlyphInfo {
    public var baseString: String { get { fatalError() } }
    public var characterCollection: NSCharacterCollection { get { fatalError() } }
    public var characterIdentifier: Int { get { fatalError() } }
    public var glyphID: CGGlyph { get { fatalError() } }
    public var glyphName: String? { get { fatalError() } }
    public convenience init?(CGGlyph glyph: CGGlyph, forFont font: NSFont, baseString string: String) { fatalError() }
    public convenience init?(cgGlyph glyph: CGGlyph, for font: NSFont, baseString string: String) { fatalError() }
    public convenience init?(characterIdentifier cid: Int, collection characterCollection: NSCharacterCollection, baseString string: String) { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init?(glyph: NSGlyph, for font: NSFont, baseString string: String) { fatalError() }
    public convenience init?(glyph: NSGlyph, forFont font: NSFont, baseString string: String) { fatalError() }
    public convenience init?(glyphName: String, for font: NSFont, baseString string: String) { fatalError() }
    public convenience init?(glyphName: String, forFont font: NSFont, baseString string: String) { fatalError() }
}

public extension NSGradient {
    public var colorSpace: NSColorSpace { get { fatalError() } }
    public func draw(from startingPoint: NSPoint, to endingPoint: NSPoint, options: NSGradient.DrawingOptions) { fatalError() }
    public func draw(fromCenter startCenter: NSPoint, radius startRadius: CGFloat, toCenter endCenter: NSPoint, radius endRadius: CGFloat, options: NSGradient.DrawingOptions) { fatalError() }
    public func draw(in path: NSBezierPath, angle: CGFloat) { fatalError() }
    public func draw(in path: NSBezierPath, relativeCenterPosition: NSPoint) { fatalError() }
    public func getColor(_ color: AutoreleasingUnsafeMutablePointer<NSColor>?, location: UnsafeMutablePointer<CGFloat>?, at index: Int) { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init?(colors colorArray: [NSColor]) { fatalError() }
    public convenience init?(colors colorArray: [NSColor], atLocations locations: UnsafePointer<CGFloat>?, colorSpace: NSColorSpace) { fatalError() }
    public convenience init?(colorsAndLocations objects: (NSColor, CGFloat)...) { fatalError() }
    public convenience init?(starting startingColor: NSColor, ending endingColor: NSColor) { fatalError() }
    public convenience init?(startingColor: NSColor, endingColor: NSColor) { fatalError() }
    public func interpolatedColor(atLocation location: CGFloat) -> NSColor { fatalError() }
    public var numberOfColorStops: Int { get { fatalError() } }
}

public extension NSGradient.DrawingOptions {
    public static var drawsAfterEndingLocation: NSGradient.DrawingOptions { fatalError() }
    public static var drawsBeforeStartingLocation: NSGradient.DrawingOptions { fatalError() }
}

public extension NSGraphicsContext {
    public var attributes: [NSGraphicsContext.AttributeKey : Any]? { get { fatalError() } }
    public var ciContext: CIContext? { get { fatalError() } }
    public var colorRenderingIntent: NSColorRenderingIntent { get { fatalError() } set { fatalError() } }
    public var compositingOperation: NSCompositingOperation { get { fatalError() } set { fatalError() } }
    public class func currentContextDrawingToScreen() -> Bool { fatalError() }
    public var graphicsPort: UnsafeMutableRawPointer { get { fatalError() } }
    public var imageInterpolation: NSImageInterpolation { get { fatalError() } set { fatalError() } }
    public convenience init(CGContext graphicsPort: CGContext, flipped initialFlippedState: Bool) { fatalError() }
    public convenience init?(attributes: [NSGraphicsContext.AttributeKey : Any]) { fatalError() }
    public convenience init(cgContext graphicsPort: CGContext, flipped initialFlippedState: Bool) { fatalError() }
    public convenience init(graphicsPort: UnsafeMutableRawPointer, flipped initialFlippedState: Bool) { fatalError() }
    public convenience init(window: NSWindow) { fatalError() }
    public var isDrawingToScreen: Bool { get { fatalError() } }
    public var isFlipped: Bool { get { fatalError() } }
    public var patternPhase: NSPoint { get { fatalError() } set { fatalError() } }
    public class func setGraphicsState(_ gState: Int) { fatalError() }
    public var shouldAntialias: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSGraphicsContext.AttributeKey {
    public static var destination: NSGraphicsContext.AttributeKey { fatalError() }
    public static var representationFormat: NSGraphicsContext.AttributeKey { fatalError() }
}

public extension NSGraphicsContext.RepresentationFormatName {
    public static var pdf: NSGraphicsContext.RepresentationFormatName { fatalError() }
    public static var postScript: NSGraphicsContext.RepresentationFormatName { fatalError() }
}

public extension NSGridCell {
    public var column: NSGridColumn? { get { fatalError() } }
    public var contentView: NSView? { get { fatalError() } set { fatalError() } }
    public var customPlacementConstraints: [NSLayoutConstraint] { get { fatalError() } set { fatalError() } }
    public class var emptyContentView: NSView { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public var row: NSGridRow? { get { fatalError() } }
    public var rowAlignment: NSGridRow.Alignment { get { fatalError() } set { fatalError() } }
    public var xPlacement: NSGridCell.Placement { get { fatalError() } set { fatalError() } }
    public var yPlacement: NSGridCell.Placement { get { fatalError() } set { fatalError() } }
}

public extension NSGridCell.Placement {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public static var bottom: NSGridCell.Placement { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
    public static var top: NSGridCell.Placement { fatalError() }
}

public extension NSGridColumn {
    public func cell(at index: Int) -> NSGridCell { fatalError() }
    public var gridView: NSGridView? { get { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public var isHidden: Bool { get { fatalError() } set { fatalError() } }
    public var leadingPadding: CGFloat { get { fatalError() } set { fatalError() } }
    public func mergeCells(in range: NSRange) { fatalError() }
    public var numberOfCells: Int { get { fatalError() } }
    public var trailingPadding: CGFloat { get { fatalError() } set { fatalError() } }
    public var width: CGFloat { get { fatalError() } set { fatalError() } }
    public var xPlacement: NSGridCell.Placement { get { fatalError() } set { fatalError() } }
}

public extension NSGridRow {
    public var bottomPadding: CGFloat { get { fatalError() } set { fatalError() } }
    public func cell(at index: Int) -> NSGridCell { fatalError() }
    public var gridView: NSGridView? { get { fatalError() } }
    public var height: CGFloat { get { fatalError() } set { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public var isHidden: Bool { get { fatalError() } set { fatalError() } }
    public func mergeCells(in range: NSRange) { fatalError() }
    public var numberOfCells: Int { get { fatalError() } }
    public var rowAlignment: NSGridRow.Alignment { get { fatalError() } set { fatalError() } }
    public var topPadding: CGFloat { get { fatalError() } set { fatalError() } }
    public var yPlacement: NSGridCell.Placement { get { fatalError() } set { fatalError() } }
}

public extension NSGridRow.Alignment {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSGridView {
    public func addColumn(with views: [NSView]) -> NSGridColumn { fatalError() }
    public func addRow(with views: [NSView]) -> NSGridRow { fatalError() }
    public func cell(atColumnIndex columnIndex: Int, rowIndex: Int) -> NSGridCell { fatalError() }
    public func cell(for view: NSView) -> NSGridCell? { fatalError() }
    public func column(at index: Int) -> NSGridColumn { fatalError() }
    public func index(of column: NSGridColumn) -> Int { fatalError() }
    public func insertColumn(at index: Int, with views: [NSView]) -> NSGridColumn { fatalError() }
    public func insertRow(at index: Int, with views: [NSView]) -> NSGridRow { fatalError() }
    public func mergeCells(inHorizontalRange hRange: NSRange, verticalRange vRange: NSRange) { fatalError() }
    public func moveColumn(at fromIndex: Int, to toIndex: Int) { fatalError() }
    public func moveRow(at fromIndex: Int, to toIndex: Int) { fatalError() }
    public var numberOfColumns: Int { get { fatalError() } }
    public var numberOfRows: Int { get { fatalError() } }
    public func removeColumn(at index: Int) { fatalError() }
    public func removeRow(at index: Int) { fatalError() }
    public func row(at index: Int) -> NSGridRow { fatalError() }
    public var rowAlignment: NSGridRow.Alignment { get { fatalError() } set { fatalError() } }
    public class var sizedForContent: CGFloat { fatalError() }
    public var xPlacement: NSGridCell.Placement { get { fatalError() } set { fatalError() } }
    public var yPlacement: NSGridCell.Placement { get { fatalError() } set { fatalError() } }
}

public extension NSGroupTouchBarItem {
    public var effectiveCompressionOptions: NSUserInterfaceCompressionOptions { get { fatalError() } }
    public var groupTouchBar: NSTouchBar { get { fatalError() } set { fatalError() } }
    public var groupUserInterfaceLayoutDirection: NSUserInterfaceLayoutDirection { get { fatalError() } set { fatalError() } }
    public var preferredItemWidth: CGFloat { get { fatalError() } set { fatalError() } }
    public var prefersEqualWidths: Bool { get { fatalError() } set { fatalError() } }
    public var prioritizedCompressionOptions: [NSUserInterfaceCompressionOptions] { get { fatalError() } set { fatalError() } }
}

public extension NSHapticFeedbackManager {
    public class var defaultPerformer: NSHapticFeedbackPerformer { fatalError() }
}

public extension NSHapticFeedbackManager.FeedbackPattern {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSHapticFeedbackManager.PerformanceTime {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSHelpManager {
    public func contextHelp(for object: Any) -> NSAttributedString? { fatalError() }
    public class var contextHelpModeDidActivateNotification: NSNotification.Name { fatalError() }
    public class var contextHelpModeDidDeactivateNotification: NSNotification.Name { fatalError() }
    public func find(_ query: String, inBook book: NSHelpManager.BookName?) { fatalError() }
    public class var isContextHelpModeActive: Bool { fatalError() }
    public func openHelpAnchor(_ anchor: NSHelpManager.AnchorName, inBook book: NSHelpManager.BookName?) { fatalError() }
    public func registerBooks(in bundle: Bundle) -> Bool { fatalError() }
    public func removeContextHelp(for object: Any) { fatalError() }
    public func setContextHelp(_ attrString: NSAttributedString, for object: Any) { fatalError() }
    public class var shared: NSHelpManager { fatalError() }
    public func showContextHelp(for object: Any, locationHint pt: NSPoint) -> Bool { fatalError() }
}

public extension NSHorizontalDirection {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public static var allCases: [NSHorizontalDirection] { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init?(rawValue: Int8) { fatalError() }
    public static func leading(relativeTo layoutDirection: NSUserInterfaceLayoutDirection) -> NSHorizontalDirection { fatalError() }
    public var rawValue: Int8 { get { fatalError() } }
    public static func trailing(relativeTo layoutDirection: NSUserInterfaceLayoutDirection) -> NSHorizontalDirection { fatalError() }
}

public extension NSHorizontalDirection.Set {
    public static var all: NSHorizontalDirection.Set { fatalError() }
    public static var left: NSHorizontalDirection.Set { fatalError() }
    public static var right: NSHorizontalDirection.Set { fatalError() }
}

public extension NSImage {
    public var accessibilityDescription: String? { get { fatalError() } set { fatalError() } }
    public class var actionTemplateName: String { fatalError() }
    public func addRepresentation(_ imageRep: NSImageRep) { _nsImgSetReps(self, _nsImgReps(self) + [imageRep]) }
    public func addRepresentations(_ imageReps: [NSImageRep]) { _nsImgSetReps(self, _nsImgReps(self) + imageReps) }
    public class var addTemplateName: String { fatalError() }
    public class var advancedName: String { fatalError() }
    public var alignmentRect: NSRect { get { fatalError() } set { fatalError() } }
    public class var applicationIconName: String { fatalError() }
    public var backgroundColor: NSColor { get { fatalError() } set { fatalError() } }
    public func bestRepresentation(for rect: NSRect, context referenceContext: NSGraphicsContext?, hints: [NSImageRep.HintKey : Any]?) -> NSImageRep? { return _nsImgReps(self).last }
    public class var bluetoothTemplateName: String { fatalError() }
    public class var bonjourName: String { fatalError() }
    public class var bookmarksTemplateName: String { fatalError() }
    public var cacheMode: NSImage.CacheMode { get { fatalError() } set { fatalError() } }
    public class func canInit(with pasteboard: NSPasteboard) -> Bool { fatalError() }
    public var capInsets: NSEdgeInsets { get { fatalError() } set { fatalError() } }
    public class var cautionName: String { fatalError() }
    public class var colorPanelName: String { fatalError() }
    public class var columnViewTemplateName: String { fatalError() }
    public class var computerName: String { fatalError() }
    public var delegate: (NSImageDelegate)? { get { fatalError() } set { fatalError() } }
    public func draw(at point: NSPoint, from fromRect: NSRect, operation op: NSCompositingOperation, fraction delta: CGFloat) { fatalError() }
    public func draw(in rect: NSRect, from fromRect: NSRect, operation op: NSCompositingOperation, fraction delta: CGFloat) { fatalError() }
    public func draw(in dstSpacePortionRect: NSRect, from srcSpacePortionRect: NSRect, operation op: NSCompositingOperation, fraction requestedAlpha: CGFloat, respectFlipped respectContextIsFlipped: Bool, hints: [NSImageRep.HintKey : Any]?) { draw(in: dstSpacePortionRect) }
    public func drawRepresentation(_ imageRep: NSImageRep, in rect: NSRect) -> Bool { return false }
    public class var enterFullScreenTemplateName: String { fatalError() }
    public class var everyoneName: String { fatalError() }
    public class var exitFullScreenTemplateName: String { fatalError() }
    public class var flowViewTemplateName: String { fatalError() }
    public class var folderBurnableName: String { fatalError() }
    public class var folderName: String { fatalError() }
    public class var folderSmartName: String { fatalError() }
    public class var followLinkFreestandingTemplateName: String { fatalError() }
    public class var fontPanelName: String { fatalError() }
    public class var goBackTemplateName: String { fatalError() }
    public class var goForwardTemplateName: String { fatalError() }
    public class var goLeftTemplateName: String { fatalError() }
    public class var goRightTemplateName: String { fatalError() }
    public func hitTest(_ testRectDestSpace: NSRect, withDestinationRect imageRectDestSpace: NSRect, context: NSGraphicsContext?, hints: [NSImageRep.HintKey : Any]?, flipped: Bool) -> Bool { fatalError() }
    public class var homeTemplateName: String { fatalError() }
    public class var iChatTheaterTemplateName: String { fatalError() }
    public class var iconViewTemplateName: String { fatalError() }
    public class func imageFileTypes() -> [String] { fatalError() }
    public class func imagePasteboardTypes() -> [NSPasteboard.PasteboardType] { fatalError() }
    public class var imageTypes: [String] { fatalError() }
    public class func imageUnfilteredFileTypes() -> [String] { fatalError() }
    public class func imageUnfilteredPasteboardTypes() -> [NSPasteboard.PasteboardType] { fatalError() }
    public class var imageUnfilteredTypes: [String] { fatalError() }
    public class var infoName: String { fatalError() }
    public convenience init(CGImage cgImage: CGImage, size: NSSize) { fatalError() }
    public convenience init(byReferencing url: URL) { fatalError() }
    public convenience init?(byReferencingFile fileName: String) { fatalError() }
    public convenience init(byReferencingURL url: URL) { fatalError() }
    public convenience init(cgImage: CGImage, size: NSSize) {
        self.init(cgImage: cgImage)
        self.size = size
    }
    public convenience init(coder: NSCoder) { fatalError() }
    public convenience init?(contentsOf url: URL) {
        self.init(contentsOfFile: url.path)
    }
    public convenience init?(contentsOfURL url: URL) {
        self.init(contentsOfFile: url.path)
    }
    public convenience init?(data: Data) {
        guard let rep = NSBitmapImageRep(data: data), rep.pixelsWide > 0, rep.pixelsHigh > 0 else { return nil }
        let cg = CGImage(width: rep.pixelsWide, height: rep.pixelsHigh, rgba: rep.bitmapData.bytes)
        self.init(cgImage: cg)
        _nsImgSetReps(self, [rep])
    }
    public convenience init?(dataIgnoringOrientation data: Data) { fatalError() }
    public convenience init(iconRef: IconRef) { fatalError() }
    public convenience init?(pasteboard: NSPasteboard) { fatalError() }
    public convenience init?(pasteboardPropertyList propertyList: Any, ofType type: NSPasteboard.PasteboardType) { fatalError() }
    public convenience init(resource: ImageResource) { fatalError() }
    public convenience init(size: NSSize, flipped drawingHandlerShouldBeCalledWithFlippedContext: Bool, drawingHandler: @escaping (NSRect) -> Bool) { fatalError() }
    public convenience init?(symbolName name: String, bundle: Bundle?, variableValue value: Double) { fatalError() }
    public convenience init?(symbolName name: String, variableValue value: Double) { fatalError() }
    public convenience init?(systemSymbolName name: String, accessibilityDescription description: String?) { fatalError() }
    public convenience init?(systemSymbolName name: String, variableValue value: Double, accessibilityDescription description: String?) { fatalError() }
    public class var invalidDataFreestandingTemplateName: String { fatalError() }
    public var isTemplate: Bool { get { _dwNSImageTemplate[ObjectIdentifier(self)] ?? false } set { _dwNSImageTemplate[ObjectIdentifier(self)] = newValue } }
    public func layerContents(forContentsScale layerContentsScale: CGFloat) -> Any { fatalError() }
    public class var leftFacingTriangleTemplateName: String { fatalError() }
    public class var listViewTemplateName: String { fatalError() }
    public var locale: Locale? { get { fatalError() } }
    public func lockFocus() {
        let w = max(1, Int(size.width)), h = max(1, Int(size.height))
        let prev = NSGraphicsContext.current()
        let ctx = CGContext(width: w, height: h)
        _dwNSImageFocus[ObjectIdentifier(self)] = (ctx, prev)
        NSGraphicsContext.setCurrent(NSGraphicsContext(cg: ctx))
    }
    public func lockFocusFlipped(_ flipped: Bool) { lockFocus() }
    public class var lockLockedTemplateName: String { fatalError() }
    public class var lockUnlockedTemplateName: String { fatalError() }
    public var matchesOnMultipleResolution: Bool { get { fatalError() } set { fatalError() } }
    public var matchesOnlyOnBestFittingAxis: Bool { get { fatalError() } set { fatalError() } }
    public class var menuMixedStateTemplateName: String { fatalError() }
    public class var menuOnStateTemplateName: String { fatalError() }
    public class var mobileMeName: String { fatalError() }
    public class var multipleDocumentsName: String { fatalError() }
    public class var networkName: String { fatalError() }
    public class var pathTemplateName: String { fatalError() }
    public class var preferencesGeneralName: String { fatalError() }
    public var prefersColorMatch: Bool { get { fatalError() } set { fatalError() } }
    public class var quickLookTemplateName: String { fatalError() }
    public func recache() { }
    public func recommendedLayerContentsScale(_ preferredContentsScale: CGFloat) -> CGFloat { fatalError() }
    public class var refreshFreestandingTemplateName: String { fatalError() }
    public class var refreshTemplateName: String { fatalError() }
    public func removeRepresentation(_ imageRep: NSImageRep) { _nsImgSetReps(self, _nsImgReps(self).filter { $0 !== imageRep }) }
    public class var removeTemplateName: String { fatalError() }
    public var representations: [NSImageRep] { get { return _nsImgReps(self) } }
    public var resizingMode: NSImage.ResizingMode { get { fatalError() } set { fatalError() } }
    public class var revealFreestandingTemplateName: String { fatalError() }
    public class var rightFacingTriangleTemplateName: String { fatalError() }
    public func setName(_ string: NSImage.Name?) -> Bool {
        _dwNSImageNames[ObjectIdentifier(self)] = string ?? ""
        return true
    }
    public class var shareTemplateName: String { fatalError() }
    public class var slideshowTemplateName: String { fatalError() }
    public class var smartBadgeTemplateName: String { fatalError() }
    public class var statusAvailableName: String { fatalError() }
    public class var statusNoneName: String { fatalError() }
    public class var statusPartiallyAvailableName: String { fatalError() }
    public class var statusUnavailableName: String { fatalError() }
    public class var stopProgressFreestandingTemplateName: String { fatalError() }
    public class var stopProgressTemplateName: String { fatalError() }
    public var symbolConfiguration: NSImage.SymbolConfiguration { get { fatalError() } }
    public var tiffRepresentation: Data? {
        guard let cg = cgImage, cg.width > 0, cg.height > 0 else { return nil }
        let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: cg.width, pixelsHigh: cg.height, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: "NSCalibratedRGBColorSpace", bytesPerRow: cg.width * 4, bitsPerPixel: 32)
        rep.bitmapData = Data(cg.pixels)
        return rep.tiffRepresentation
    }
    public func tiffRepresentation(using comp: NSBitmapImageRep.TIFFCompression, factor: Float) -> Data? { return tiffRepresentation }
    public class var touchBarAddDetailTemplateName: String { fatalError() }
    public class var touchBarAddTemplateName: String { fatalError() }
    public class var touchBarAlarmTemplateName: String { fatalError() }
    public class var touchBarAudioInputMuteTemplateName: String { fatalError() }
    public class var touchBarAudioInputTemplateName: String { fatalError() }
    public class var touchBarAudioOutputMuteTemplateName: String { fatalError() }
    public class var touchBarAudioOutputVolumeHighTemplateName: String { fatalError() }
    public class var touchBarAudioOutputVolumeLowTemplateName: String { fatalError() }
    public class var touchBarAudioOutputVolumeMediumTemplateName: String { fatalError() }
    public class var touchBarAudioOutputVolumeOffTemplateName: String { fatalError() }
    public class var touchBarBookmarksTemplateName: String { fatalError() }
    public class var touchBarColorPickerFillName: String { fatalError() }
    public class var touchBarColorPickerFontName: String { fatalError() }
    public class var touchBarColorPickerStrokeName: String { fatalError() }
    public class var touchBarCommunicationAudioTemplateName: String { fatalError() }
    public class var touchBarCommunicationVideoTemplateName: String { fatalError() }
    public class var touchBarComposeTemplateName: String { fatalError() }
    public class var touchBarDeleteTemplateName: String { fatalError() }
    public class var touchBarDownloadTemplateName: String { fatalError() }
    public class var touchBarEnterFullScreenTemplateName: String { fatalError() }
    public class var touchBarExitFullScreenTemplateName: String { fatalError() }
    public class var touchBarFastForwardTemplateName: String { fatalError() }
    public class var touchBarFolderCopyToTemplateName: String { fatalError() }
    public class var touchBarFolderMoveToTemplateName: String { fatalError() }
    public class var touchBarFolderTemplateName: String { fatalError() }
    public class var touchBarGetInfoTemplateName: String { fatalError() }
    public class var touchBarGoBackTemplateName: String { fatalError() }
    public class var touchBarGoDownTemplateName: String { fatalError() }
    public class var touchBarGoForwardTemplateName: String { fatalError() }
    public class var touchBarGoUpTemplateName: String { fatalError() }
    public class var touchBarHistoryTemplateName: String { fatalError() }
    public class var touchBarIconViewTemplateName: String { fatalError() }
    public class var touchBarListViewTemplateName: String { fatalError() }
    public class var touchBarMailTemplateName: String { fatalError() }
    public class var touchBarNewFolderTemplateName: String { fatalError() }
    public class var touchBarNewMessageTemplateName: String { fatalError() }
    public class var touchBarOpenInBrowserTemplateName: String { fatalError() }
    public class var touchBarPauseTemplateName: String { fatalError() }
    public class var touchBarPlayPauseTemplateName: String { fatalError() }
    public class var touchBarPlayTemplateName: String { fatalError() }
    public class var touchBarPlayheadTemplateName: String { fatalError() }
    public class var touchBarQuickLookTemplateName: String { fatalError() }
    public class var touchBarRecordStartTemplateName: String { fatalError() }
    public class var touchBarRecordStopTemplateName: String { fatalError() }
    public class var touchBarRefreshTemplateName: String { fatalError() }
    public class var touchBarRemoveTemplateName: String { fatalError() }
    public class var touchBarRewindTemplateName: String { fatalError() }
    public class var touchBarRotateLeftTemplateName: String { fatalError() }
    public class var touchBarRotateRightTemplateName: String { fatalError() }
    public class var touchBarSearchTemplateName: String { fatalError() }
    public class var touchBarShareTemplateName: String { fatalError() }
    public class var touchBarSidebarTemplateName: String { fatalError() }
    public class var touchBarSkipAhead15SecondsTemplateName: String { fatalError() }
    public class var touchBarSkipAhead30SecondsTemplateName: String { fatalError() }
    public class var touchBarSkipAheadTemplateName: String { fatalError() }
    public class var touchBarSkipBack15SecondsTemplateName: String { fatalError() }
    public class var touchBarSkipBack30SecondsTemplateName: String { fatalError() }
    public class var touchBarSkipBackTemplateName: String { fatalError() }
    public class var touchBarSkipToEndTemplateName: String { fatalError() }
    public class var touchBarSkipToStartTemplateName: String { fatalError() }
    public class var touchBarSlideshowTemplateName: String { fatalError() }
    public class var touchBarTagIconTemplateName: String { fatalError() }
    public class var touchBarTextBoldTemplateName: String { fatalError() }
    public class var touchBarTextBoxTemplateName: String { fatalError() }
    public class var touchBarTextCenterAlignTemplateName: String { fatalError() }
    public class var touchBarTextItalicTemplateName: String { fatalError() }
    public class var touchBarTextJustifiedAlignTemplateName: String { fatalError() }
    public class var touchBarTextLeftAlignTemplateName: String { fatalError() }
    public class var touchBarTextListTemplateName: String { fatalError() }
    public class var touchBarTextRightAlignTemplateName: String { fatalError() }
    public class var touchBarTextStrikethroughTemplateName: String { fatalError() }
    public class var touchBarTextUnderlineTemplateName: String { fatalError() }
    public class var touchBarUserAddTemplateName: String { fatalError() }
    public class var touchBarUserGroupTemplateName: String { fatalError() }
    public class var touchBarUserTemplateName: String { fatalError() }
    public class var touchBarVolumeDownTemplateName: String { fatalError() }
    public class var touchBarVolumeUpTemplateName: String { fatalError() }
    public static var transferRepresentation: TransferRepresentation { fatalError() }
    public class var trashEmptyName: String { fatalError() }
    public class var trashFullName: String { fatalError() }
    public func unlockFocus() {
        if let f = _dwNSImageFocus[ObjectIdentifier(self)] {
            let b = f.0._rasterBuffer()
            cgImage = CGImage(width: f.0.width, height: f.0.height, rgba: b)
        }
        _dwNSImageFocus.removeValue(forKey: ObjectIdentifier(self))
        NSGraphicsContext.setCurrent(nil)
    }
    public class var userAccountsName: String { fatalError() }
    public class var userGroupName: String { fatalError() }
    public class var userGuestName: String { fatalError() }
    public class var userName: String { fatalError() }
    public var usesEPSOnResolutionMismatch: Bool { get { fatalError() } set { fatalError() } }
    public func withLocale(_ locale: Locale?) -> NSImage { fatalError() }
    public func withSymbolConfiguration(_ configuration: NSImage.SymbolConfiguration) -> NSImage? { fatalError() }
}

public extension NSImage.CacheMode {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSImage.DynamicRange {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSImage.LayoutDirection {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSImage.LoadStatus {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSImage.ResizingMode {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSImage.SymbolConfiguration {
    public func applying(_ configuration: NSImage.SymbolConfiguration) -> Self { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(hierarchicalColor: NSColor) { fatalError() }
    public convenience init(paletteColors: [NSColor]) { fatalError() }
    public convenience init(pointSize: CGFloat, weight: NSFont.Weight) { fatalError() }
    public convenience init(pointSize: CGFloat, weight: NSFont.Weight, scale: NSImage.SymbolScale) { fatalError() }
    public convenience init(scale: NSImage.SymbolScale) { fatalError() }
    public convenience init(textStyle style: NSFont.TextStyle) { fatalError() }
    public convenience init(textStyle style: NSFont.TextStyle, scale: NSImage.SymbolScale) { fatalError() }
    public class func preferringHierarchical() -> Self { fatalError() }
    public class func preferringMonochrome() -> Self { fatalError() }
    public class func preferringMulticolor() -> Self { fatalError() }
}

public extension NSImage.SymbolScale {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSImageAlignment {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSImageCell {
    public var imageAlignment: NSImageAlignment { get { fatalError() } set { fatalError() } }
    public var imageFrameStyle: NSImageView.FrameStyle { get { fatalError() } set { fatalError() } }
    public var imageScaling: NSImageScaling { get { fatalError() } set { fatalError() } }
}

public extension NSImageInterpolation {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSImageRep {
    public class func canInit(with pasteboard: NSPasteboard) -> Bool { fatalError() }
    public func cgImage(forProposedRect proposedDestRect: UnsafeMutablePointer<NSRect>?, context: NSGraphicsContext?, hints: [NSImageRep.HintKey : Any]?) -> CGImage? { return nil }
    public class func `class`(for data: Data) -> AnyClass? { fatalError() }
    public class func `class`(forFileType type: String) -> AnyClass? { fatalError() }
    public class func `class`(forPasteboardType type: NSPasteboard.PasteboardType) -> AnyClass? { fatalError() }
    public class func `class`(forType type: String) -> AnyClass? { fatalError() }
    public func draw(in dstSpacePortionRect: NSRect, from srcSpacePortionRect: NSRect, operation op: NSCompositingOperation, fraction requestedAlpha: CGFloat, respectFlipped respectContextIsFlipped: Bool, hints: [NSImageRep.HintKey : Any]?) -> Bool { draw(in: dstSpacePortionRect); return true }
    public class func imageFileTypes() -> [String] { fatalError() }
    public class func imagePasteboardTypes() -> [NSPasteboard.PasteboardType] { fatalError() }
    public class func imageReps(with pasteboard: NSPasteboard) -> [NSImageRep]? { fatalError() }
    public class func imageReps(withContentsOf url: URL) -> [NSImageRep]? { fatalError() }
    public class func imageReps(withContentsOfFile filename: String) -> [NSImageRep]? { fatalError() }
    public class var imageTypes: [String] { fatalError() }
    public class func imageUnfilteredFileTypes() -> [String] { fatalError() }
    public class func imageUnfilteredPasteboardTypes() -> [NSPasteboard.PasteboardType] { fatalError() }
    public class var imageUnfilteredTypes: [String] { fatalError() }
    public var isOpaque: Bool { get { fatalError() } set { fatalError() } }
    public var layoutDirection: NSImage.LayoutDirection { get { fatalError() } set { fatalError() } }
    public class func registerClass(_ imageRepClass: AnyClass) { fatalError() }
    public class var registeredClasses: [AnyClass] { fatalError() }
    public class var registryDidChangeNotification: NSNotification.Name { fatalError() }
    public class func unregisterClass(_ imageRepClass: AnyClass) { fatalError() }
}

public extension NSImageRep.HintKey {
    public static var ctm: NSImageRep.HintKey { fatalError() }
    public static var interpolation: NSImageRep.HintKey { fatalError() }
    public static var userInterfaceLayoutDirection: NSImageRep.HintKey { fatalError() }
}

public extension NSImageScaling {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public static var NSScaleNone: NSImageScaling { fatalError() }
    public static var NSScaleProportionally: NSImageScaling { fatalError() }
    public static var NSScaleToFit: NSImageScaling { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSImageView {
    public func addSymbolEffect(_ effect: Any, options: SymbolEffectOptions, animated: Bool) { fatalError() }
    public var allowsCutCopyPaste: Bool { get { fatalError() } set { fatalError() } }
    public var animates: Bool { get { fatalError() } set { fatalError() } }
    public var contentTintColor: NSColor? { get { fatalError() } set { fatalError() } }
    public class var defaultPreferredImageDynamicRange: NSImage.DynamicRange { fatalError() }
    public var imageAlignment: NSImageAlignment { get { fatalError() } set { fatalError() } }
    public var imageDynamicRange: NSImage.DynamicRange { get { fatalError() } }
    public var imageFrameStyle: NSImageView.FrameStyle { get { fatalError() } set { fatalError() } }
    public var preferredImageDynamicRange: NSImage.DynamicRange { get { fatalError() } set { fatalError() } }
    public func removeAllSymbolEffects(options: SymbolEffectOptions, animated: Bool) { fatalError() }
    public func removeSymbolEffect(ofType effect: Any, options: SymbolEffectOptions, animated: Bool) { fatalError() }
    public func setSymbolImage(_ image: NSImage, contentTransition: Any, options: SymbolEffectOptions) { fatalError() }
    public var symbolConfiguration: NSImage.SymbolConfiguration? { get { fatalError() } set { fatalError() } }
}

public extension NSImageView.FrameStyle {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSLayoutAnchor {
    public var constraintsAffectingLayout: [NSLayoutConstraint] { get { fatalError() } }
    public var hasAmbiguousLayout: Bool { get { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public var item: AnyObject? { get { fatalError() } }
    public var name: String { get { fatalError() } }
}

public extension NSLayoutConstraint {
    public class func constraints(withVisualFormat format: String, options opts: NSLayoutConstraint.FormatOptions, metrics: [String : Any]?, views: [String : Any]) -> [NSLayoutConstraint] { fatalError() }
    public var firstAnchor: NSLayoutAnchor<AnyObject> { get { fatalError() } }
    public var secondAnchor: NSLayoutAnchor<AnyObject>? { get { fatalError() } }
}

public extension NSLayoutConstraint.FormatOptions {
    public static var alignAllBottom: NSLayoutConstraint.FormatOptions { fatalError() }
    public static var alignAllCenterX: NSLayoutConstraint.FormatOptions { fatalError() }
    public static var alignAllCenterY: NSLayoutConstraint.FormatOptions { fatalError() }
    public static var alignAllFirstBaseline: NSLayoutConstraint.FormatOptions { fatalError() }
    public static var alignAllLastBaseline: NSLayoutConstraint.FormatOptions { fatalError() }
    public static var alignAllLeading: NSLayoutConstraint.FormatOptions { fatalError() }
    public static var alignAllLeft: NSLayoutConstraint.FormatOptions { fatalError() }
    public static var alignAllRight: NSLayoutConstraint.FormatOptions { fatalError() }
    public static var alignAllTop: NSLayoutConstraint.FormatOptions { fatalError() }
    public static var alignAllTrailing: NSLayoutConstraint.FormatOptions { fatalError() }
    public static var alignmentMask: NSLayoutConstraint.FormatOptions { fatalError() }
    public static var directionLeadingToTrailing: NSLayoutConstraint.FormatOptions { fatalError() }
    public static var directionLeftToRight: NSLayoutConstraint.FormatOptions { fatalError() }
    public static var directionMask: NSLayoutConstraint.FormatOptions { fatalError() }
    public static var directionRightToLeft: NSLayoutConstraint.FormatOptions { fatalError() }
}

public extension NSLayoutConstraint.Orientation {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSLayoutManager {
    public func addTemporaryAttribute(_ attrName: NSAttributedString.Key, value: Any, forCharacterRange charRange: NSRange) { fatalError() }
    public func addTemporaryAttributes(_ attrs: [NSAttributedString.Key : Any], forCharacterRange charRange: NSRange) { fatalError() }
    public func addTextContainer(_ container: NSTextContainer) { fatalError() }
    public var allowsNonContiguousLayout: Bool { get { fatalError() } set { fatalError() } }
    public func attachmentSize(forGlyphAt glyphIndex: Int) -> NSSize { fatalError() }
    public var backgroundLayoutEnabled: Bool { get { fatalError() } set { fatalError() } }
    public func boundingRect(forGlyphRange glyphRange: NSRange, in container: NSTextContainer) -> NSRect { fatalError() }
    public func boundsRect(for block: NSTextBlock, at glyphIndex: Int, effectiveRange effectiveGlyphRange: NSRangePointer?) -> NSRect { fatalError() }
    public func boundsRect(for block: NSTextBlock, glyphRange: NSRange) -> NSRect { fatalError() }
    public func cgGlyph(at glyphIndex: Int) -> CGGlyph { fatalError() }
    public func cgGlyph(at glyphIndex: Int, isValidIndex: UnsafeMutablePointer<ObjCBool>?) -> CGGlyph { fatalError() }
    public func characterIndex(for point: NSPoint, in container: NSTextContainer, fractionOfDistanceBetweenInsertionPoints partialFraction: UnsafeMutablePointer<CGFloat>?) -> Int { fatalError() }
    public func characterIndexForGlyph(at glyphIndex: Int) -> Int { fatalError() }
    public func characterRange(forGlyphRange glyphRange: NSRange, actualGlyphRange: NSRangePointer?) -> NSRange { fatalError() }
    public var defaultAttachmentScaling: NSImageScaling { get { fatalError() } set { fatalError() } }
    public func defaultBaselineOffset(for theFont: NSFont) -> CGFloat { fatalError() }
    public func defaultLineHeight(for theFont: NSFont) -> CGFloat { fatalError() }
    public var delegate: (NSLayoutManagerDelegate)? { get { fatalError() } set { fatalError() } }
    public func deleteGlyphs(in glyphRange: NSRange) { fatalError() }
    public func drawBackground(forGlyphRange glyphsToShow: NSRange, at origin: NSPoint) { fatalError() }
    public func drawGlyphs(forGlyphRange glyphsToShow: NSRange, at origin: NSPoint) { fatalError() }
    public func drawStrikethrough(forGlyphRange glyphRange: NSRange, strikethroughType strikethroughVal: NSUnderlineStyle, baselineOffset: CGFloat, lineFragmentRect lineRect: NSRect, lineFragmentGlyphRange lineGlyphRange: NSRange, containerOrigin: NSPoint) { fatalError() }
    public func drawUnderline(forGlyphRange glyphRange: NSRange, underlineType underlineVal: NSUnderlineStyle, baselineOffset: CGFloat, lineFragmentRect lineRect: NSRect, lineFragmentGlyphRange lineGlyphRange: NSRange, containerOrigin: NSPoint) { fatalError() }
    public func drawsOutsideLineFragment(forGlyphAt glyphIndex: Int) -> Bool { fatalError() }
    public func ensureGlyphs(forCharacterRange charRange: NSRange) { fatalError() }
    public func ensureGlyphs(forGlyphRange glyphRange: NSRange) { fatalError() }
    public func ensureLayout(for container: NSTextContainer) { fatalError() }
    public func ensureLayout(forBoundingRect bounds: NSRect, in container: NSTextContainer) { fatalError() }
    public func ensureLayout(forCharacterRange charRange: NSRange) { fatalError() }
    public func ensureLayout(forGlyphRange glyphRange: NSRange) { fatalError() }
    public func enumerateEnclosingRects(forGlyphRange glyphRange: NSRange, withinSelectedGlyphRange selectedRange: NSRange, in textContainer: NSTextContainer, using block: @escaping (NSRect, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func enumerateLineFragments(forGlyphRange glyphRange: NSRange, using block: @escaping (NSRect, NSRect, NSTextContainer, NSRange, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public var extraLineFragmentRect: NSRect { get { fatalError() } }
    public var extraLineFragmentTextContainer: NSTextContainer? { get { fatalError() } }
    public var extraLineFragmentUsedRect: NSRect { get { fatalError() } }
    public func fillBackgroundRectArray(_ rectArray: UnsafePointer<NSRect>, count rectCount: Int, forCharacterRange charRange: NSRange, color: NSColor) { fatalError() }
    // UNPARSED var: unowned(unsafe) var firstTextView: NSTextView? { get }
    public func firstUnlaidCharacterIndex() -> Int { fatalError() }
    public func firstUnlaidGlyphIndex() -> Int { fatalError() }
    public func fractionOfDistanceThroughGlyph(for point: NSPoint, in container: NSTextContainer) -> CGFloat { fatalError() }
    public func getFirstUnlaidCharacterIndex(_ charIndex: UnsafeMutablePointer<Int>?, glyphIndex: UnsafeMutablePointer<Int>?) { fatalError() }
    public func getGlyphs(_ glyphArray: UnsafeMutablePointer<NSGlyph>?, range glyphRange: NSRange) -> Int { fatalError() }
    public func getGlyphs(in glyphRange: NSRange, glyphs glyphBuffer: UnsafeMutablePointer<NSGlyph>?, characterIndexes charIndexBuffer: UnsafeMutablePointer<Int>?, glyphInscriptions inscribeBuffer: UnsafeMutablePointer<NSGlyphInscription>?, elasticBits elasticBuffer: UnsafeMutablePointer<ObjCBool>?) -> Int { fatalError() }
    public func getGlyphs(in glyphRange: NSRange, glyphs glyphBuffer: UnsafeMutablePointer<NSGlyph>?, characterIndexes charIndexBuffer: UnsafeMutablePointer<Int>?, glyphInscriptions inscribeBuffer: UnsafeMutablePointer<NSGlyphInscription>?, elasticBits elasticBuffer: UnsafeMutablePointer<ObjCBool>?, bidiLevels bidiLevelBuffer: UnsafeMutablePointer<UInt8>?) -> Int { fatalError() }
    public func getGlyphs(in glyphRange: NSRange, glyphs glyphBuffer: UnsafeMutablePointer<CGGlyph>?, properties props: UnsafeMutablePointer<NSLayoutManager.GlyphProperty>?, characterIndexes charIndexBuffer: UnsafeMutablePointer<Int>?, bidiLevels bidiLevelBuffer: UnsafeMutablePointer<UInt8>?) -> Int { fatalError() }
    public func getLineFragmentInsertionPoints(forCharacterAt charIndex: Int, alternatePositions aFlag: Bool, inDisplayOrder dFlag: Bool, positions: UnsafeMutablePointer<CGFloat>?, characterIndexes charIndexes: UnsafeMutablePointer<Int>?) -> Int { fatalError() }
    public func glyph(at glyphIndex: Int) -> NSGlyph { fatalError() }
    public func glyph(at glyphIndex: Int, isValidIndex: UnsafeMutablePointer<ObjCBool>?) -> NSGlyph { fatalError() }
    public var glyphGenerator: NSGlyphGenerator { get { fatalError() } set { fatalError() } }
    public func glyphIndex(for point: NSPoint, in container: NSTextContainer) -> Int { fatalError() }
    public func glyphIndex(for point: NSPoint, in container: NSTextContainer, fractionOfDistanceThroughGlyph partialFraction: UnsafeMutablePointer<CGFloat>?) -> Int { fatalError() }
    public func glyphIndexForCharacter(at charIndex: Int) -> Int { fatalError() }
    public func glyphRange(for container: NSTextContainer) -> NSRange { fatalError() }
    public func glyphRange(forBoundingRect bounds: NSRect, in container: NSTextContainer) -> NSRange { fatalError() }
    public func glyphRange(forBoundingRectWithoutAdditionalLayout bounds: NSRect, in container: NSTextContainer) -> NSRange { fatalError() }
    public func glyphRange(forCharacterRange charRange: NSRange, actualCharacterRange actualCharRange: NSRangePointer?) -> NSRange { fatalError() }
    public var hasNonContiguousLayout: Bool { get { fatalError() } }
    public var hyphenationFactor: Float { get { fatalError() } set { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public func insertGlyph(_ glyph: NSGlyph, atGlyphIndex glyphIndex: Int, characterIndex charIndex: Int) { fatalError() }
    public func insertGlyphs(_ glyphs: UnsafePointer<NSGlyph>, length: Int, forStartingGlyphAt glyphIndex: Int, characterIndex charIndex: Int) { fatalError() }
    public func insertTextContainer(_ container: NSTextContainer, at index: Int) { fatalError() }
    public func intAttribute(_ attributeTag: Int, forGlyphAt glyphIndex: Int) -> Int { fatalError() }
    public func invalidateDisplay(forCharacterRange charRange: NSRange) { fatalError() }
    public func invalidateDisplay(forGlyphRange glyphRange: NSRange) { fatalError() }
    public func invalidateGlyphs(forCharacterRange charRange: NSRange, changeInLength delta: Int, actualCharacterRange actualCharRange: NSRangePointer?) { fatalError() }
    public func invalidateGlyphs(onLayoutInvalidationForGlyphRange glyphRange: NSRange) { fatalError() }
    public func invalidateLayout(forCharacterRange charRange: NSRange, actualCharacterRange actualCharRange: NSRangePointer?) { fatalError() }
    public func invalidateLayout(forCharacterRange charRange: NSRange, isSoft flag: Bool, actualCharacterRange actualCharRange: NSRangePointer?) { fatalError() }
    public func isValidGlyphIndex(_ glyphIndex: Int) -> Bool { fatalError() }
    public func layoutManagerOwnsFirstResponder(in window: NSWindow) -> Bool { fatalError() }
    public func layoutRect(for block: NSTextBlock, at glyphIndex: Int, effectiveRange effectiveGlyphRange: NSRangePointer?) -> NSRect { fatalError() }
    public func layoutRect(for block: NSTextBlock, glyphRange: NSRange) -> NSRect { fatalError() }
    public var limitsLayoutForSuspiciousContents: Bool { get { fatalError() } set { fatalError() } }
    public func lineFragmentRect(forGlyphAt glyphIndex: Int, effectiveRange effectiveGlyphRange: NSRangePointer?) -> NSRect { fatalError() }
    public func lineFragmentRect(forGlyphAt glyphIndex: Int, effectiveRange effectiveGlyphRange: NSRangePointer?, withoutAdditionalLayout flag: Bool) -> NSRect { fatalError() }
    public func lineFragmentUsedRect(forGlyphAt glyphIndex: Int, effectiveRange effectiveGlyphRange: NSRangePointer?) -> NSRect { fatalError() }
    public func lineFragmentUsedRect(forGlyphAt glyphIndex: Int, effectiveRange effectiveGlyphRange: NSRangePointer?, withoutAdditionalLayout flag: Bool) -> NSRect { fatalError() }
    public func location(forGlyphAt glyphIndex: Int) -> NSPoint { fatalError() }
    public func notShownAttribute(forGlyphAt glyphIndex: Int) -> Bool { fatalError() }
    public var numberOfGlyphs: Int { get { fatalError() } }
    public func processEditing(for textStorage: NSTextStorage, edited editMask: NSTextStorageEditActions, range newCharRange: NSRange, changeInLength delta: Int, invalidatedRange invalidatedCharRange: NSRange) { fatalError() }
    public func propertyForGlyph(at glyphIndex: Int) -> NSLayoutManager.GlyphProperty { fatalError() }
    public func range(ofNominallySpacedGlyphsContaining glyphIndex: Int) -> NSRange { fatalError() }
    public func rectArray(forCharacterRange charRange: NSRange, withinSelectedCharacterRange selCharRange: NSRange, in container: NSTextContainer, rectCount: UnsafeMutablePointer<Int>) -> NSRectArray? { fatalError() }
    public func rectArray(forGlyphRange glyphRange: NSRange, withinSelectedGlyphRange selGlyphRange: NSRange, in container: NSTextContainer, rectCount: UnsafeMutablePointer<Int>) -> NSRectArray? { fatalError() }
    public func removeTemporaryAttribute(_ attrName: NSAttributedString.Key, forCharacterRange charRange: NSRange) { fatalError() }
    public func removeTextContainer(at index: Int) { fatalError() }
    public func replaceGlyph(at glyphIndex: Int, withGlyph newGlyph: NSGlyph) { fatalError() }
    public func replaceTextStorage(_ newTextStorage: NSTextStorage) { fatalError() }
    public func rulerAccessoryView(for view: NSTextView, paragraphStyle style: NSParagraphStyle, ruler: NSRulerView, enabled isEnabled: Bool) -> NSView? { fatalError() }
    public func rulerMarkers(for view: NSTextView, paragraphStyle style: NSParagraphStyle, ruler: NSRulerView) -> [NSRulerMarker] { fatalError() }
    public func setAttachmentSize(_ attachmentSize: NSSize, forGlyphRange glyphRange: NSRange) { fatalError() }
    public func setBoundsRect(_ rect: NSRect, for block: NSTextBlock, glyphRange: NSRange) { fatalError() }
    public func setCharacterIndex(_ charIndex: Int, forGlyphAt glyphIndex: Int) { fatalError() }
    public func setDrawsOutsideLineFragment(_ flag: Bool, forGlyphAt glyphIndex: Int) { fatalError() }
    public func setExtraLineFragmentRect(_ fragmentRect: NSRect, usedRect: NSRect, textContainer container: NSTextContainer) { fatalError() }
    public func setGlyphs(_ glyphs: UnsafePointer<CGGlyph>, properties props: UnsafePointer<NSLayoutManager.GlyphProperty>, characterIndexes charIndexes: UnsafePointer<Int>, font aFont: NSFont, forGlyphRange glyphRange: NSRange) { fatalError() }
    public func setIntAttribute(_ attributeTag: Int, value val: Int, forGlyphAt glyphIndex: Int) { fatalError() }
    public func setLayoutRect(_ rect: NSRect, for block: NSTextBlock, glyphRange: NSRange) { fatalError() }
    public func setLineFragmentRect(_ fragmentRect: NSRect, forGlyphRange glyphRange: NSRange, usedRect: NSRect) { fatalError() }
    public func setLocation(_ location: NSPoint, forStartOfGlyphRange glyphRange: NSRange) { fatalError() }
    public func setLocations(_ locations: NSPointArray, startingGlyphIndexes glyphIndexes: UnsafeMutablePointer<Int>, count: Int, forGlyphRange glyphRange: NSRange) { fatalError() }
    public func setNotShownAttribute(_ flag: Bool, forGlyphAt glyphIndex: Int) { fatalError() }
    public func setTemporaryAttributes(_ attrs: [NSAttributedString.Key : Any], forCharacterRange charRange: NSRange) { fatalError() }
    public func setTextContainer(_ container: NSTextContainer, forGlyphRange glyphRange: NSRange) { fatalError() }
    public func showAttachmentCell(_ cell: NSCell, in rect: NSRect, characterIndex attachmentIndex: Int) { fatalError() }
    public func showCGGlyphs(_ glyphs: UnsafePointer<CGGlyph>, positions: UnsafePointer<NSPoint>, count glyphCount: Int, font: NSFont, matrix textMatrix: AffineTransform, attributes: [NSAttributedString.Key : Any], in graphicsContext: NSGraphicsContext) { fatalError() }
    public func showCGGlyphs(_ glyphs: UnsafePointer<CGGlyph>, positions: UnsafePointer<CGPoint>, count glyphCount: Int, font: NSFont, textMatrix: CGAffineTransform, attributes: [NSAttributedString.Key : Any], in CGContext: CGContext) { fatalError() }
    public var showsControlCharacters: Bool { get { fatalError() } set { fatalError() } }
    public var showsInvisibleCharacters: Bool { get { fatalError() } set { fatalError() } }
    public func strikethroughGlyphRange(_ glyphRange: NSRange, strikethroughType strikethroughVal: NSUnderlineStyle, lineFragmentRect lineRect: NSRect, lineFragmentGlyphRange lineGlyphRange: NSRange, containerOrigin: NSPoint) { fatalError() }
    public func substituteFont(for originalFont: NSFont) -> NSFont { fatalError() }
    public func temporaryAttribute(_ attrName: NSAttributedString.Key, atCharacterIndex location: Int, effectiveRange range: NSRangePointer?) -> Any? { fatalError() }
    public func temporaryAttribute(_ attrName: NSAttributedString.Key, atCharacterIndex location: Int, longestEffectiveRange range: NSRangePointer?, in rangeLimit: NSRange) -> Any? { fatalError() }
    public func temporaryAttributes(atCharacterIndex charIndex: Int, effectiveRange effectiveCharRange: NSRangePointer?) -> [NSAttributedString.Key : Any] { fatalError() }
    public func temporaryAttributes(atCharacterIndex location: Int, longestEffectiveRange range: NSRangePointer?, in rangeLimit: NSRange) -> [NSAttributedString.Key : Any] { fatalError() }
    public func textContainer(forGlyphAt glyphIndex: Int, effectiveRange effectiveGlyphRange: NSRangePointer?) -> NSTextContainer? { fatalError() }
    public func textContainer(forGlyphAt glyphIndex: Int, effectiveRange effectiveGlyphRange: NSRangePointer?, withoutAdditionalLayout flag: Bool) -> NSTextContainer? { fatalError() }
    public func textContainerChangedGeometry(_ container: NSTextContainer) { fatalError() }
    public func textContainerChangedTextView(_ container: NSTextContainer) { fatalError() }
    public var textContainers: [NSTextContainer] { get { fatalError() } }
    public var textStorage: NSTextStorage? { get { nil } set {} }
    public func textStorage(_ str: NSTextStorage, edited editedMask: Int, range newCharRange: NSRange, changeInLength delta: Int, invalidatedRange invalidatedCharRange: NSRange) { fatalError() }
    // UNPARSED var: unowned(unsafe) var textViewForBeginningOfSelection: NSTextView? { get }
    public func truncatedGlyphRange(inLineFragmentForGlyphAt glyphIndex: Int) -> NSRange { fatalError() }
    public var typesetter: NSTypesetter { get { fatalError() } set { fatalError() } }
    public var typesetterBehavior: NSLayoutManager.TypesetterBehavior { get { fatalError() } set { fatalError() } }
    public func underlineGlyphRange(_ glyphRange: NSRange, underlineType underlineVal: NSUnderlineStyle, lineFragmentRect lineRect: NSRect, lineFragmentGlyphRange lineGlyphRange: NSRange, containerOrigin: NSPoint) { fatalError() }
    public func usedRect(for container: NSTextContainer) -> NSRect { fatalError() }
    public var usesDefaultHyphenation: Bool { get { fatalError() } set { fatalError() } }
    public var usesFontLeading: Bool { get { fatalError() } set { fatalError() } }
    public var usesScreenFonts: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSLayoutManager.ControlCharacterAction {
    public static var containerBreak: NSLayoutManager.ControlCharacterAction { fatalError() }
    public static var horizontalTab: NSLayoutManager.ControlCharacterAction { fatalError() }
    public static var lineBreak: NSLayoutManager.ControlCharacterAction { fatalError() }
    public static var paragraphBreak: NSLayoutManager.ControlCharacterAction { fatalError() }
    public static var whitespace: NSLayoutManager.ControlCharacterAction { fatalError() }
    public static var zeroAdvancement: NSLayoutManager.ControlCharacterAction { fatalError() }
}

public extension NSLayoutManager.GlyphProperty {
    public static var controlCharacter: NSLayoutManager.GlyphProperty { fatalError() }
    public static var elastic: NSLayoutManager.GlyphProperty { fatalError() }
    public static var nonBaseCharacter: NSLayoutManager.GlyphProperty { fatalError() }
    public static var null: NSLayoutManager.GlyphProperty { fatalError() }
}

public extension NSLayoutManager.TextLayoutOrientation {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSLayoutManager.TypesetterBehavior {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSLayoutXAxisAnchor {
    public func anchorWithOffset(to otherAnchor: NSLayoutXAxisAnchor) -> NSLayoutDimension { fatalError() }
}

public extension NSLayoutYAxisAnchor {
    public func anchorWithOffset(to otherAnchor: NSLayoutYAxisAnchor) -> NSLayoutDimension { fatalError() }
}

public extension NSLevelIndicator {
    public var criticalFillColor: NSColor! { get { fatalError() } set { fatalError() } }
    public var criticalValue: Double { get { fatalError() } set { fatalError() } }
    public var drawsTieredCapacityLevels: Bool { get { fatalError() } set { fatalError() } }
    public var fillColor: NSColor! { get { fatalError() } set { fatalError() } }
    public var isEditable: Bool { get { fatalError() } set { fatalError() } }
    public var levelIndicatorStyle: NSLevelIndicator.Style { get { fatalError() } set { fatalError() } }
    public var maxValue: Double { get { fatalError() } set { fatalError() } }
    public var minValue: Double { get { fatalError() } set { fatalError() } }
    public var numberOfMajorTickMarks: Int { get { fatalError() } set { fatalError() } }
    public var numberOfTickMarks: Int { get { fatalError() } set { fatalError() } }
    public var placeholderVisibility: NSLevelIndicator.PlaceholderVisibility { get { fatalError() } set { fatalError() } }
    public var ratingImage: NSImage? { get { fatalError() } set { fatalError() } }
    public var ratingPlaceholderImage: NSImage? { get { fatalError() } set { fatalError() } }
    public func rectOfTickMark(at index: Int) -> NSRect { fatalError() }
    public var tickMarkPosition: NSSlider.TickMarkPosition { get { fatalError() } set { fatalError() } }
    public func tickMarkValue(at index: Int) -> Double { fatalError() }
    public var warningFillColor: NSColor! { get { fatalError() } set { fatalError() } }
    public var warningValue: Double { get { fatalError() } set { fatalError() } }
}

public extension NSLevelIndicator.PlaceholderVisibility {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSLevelIndicator.Style {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSLevelIndicatorCell {
    public var criticalValue: Double { get { fatalError() } set { fatalError() } }
    public convenience init(levelIndicatorStyle: NSLevelIndicator.Style) { fatalError() }
    public var levelIndicatorStyle: NSLevelIndicator.Style { get { fatalError() } set { fatalError() } }
    public var maxValue: Double { get { fatalError() } set { fatalError() } }
    public var minValue: Double { get { fatalError() } set { fatalError() } }
    public var numberOfMajorTickMarks: Int { get { fatalError() } set { fatalError() } }
    public var numberOfTickMarks: Int { get { fatalError() } set { fatalError() } }
    public func rectOfTickMark(at index: Int) -> NSRect { fatalError() }
    public var tickMarkPosition: NSSlider.TickMarkPosition { get { fatalError() } set { fatalError() } }
    public func tickMarkValue(at index: Int) -> Double { fatalError() }
    public var warningValue: Double { get { fatalError() } set { fatalError() } }
}

public extension NSLineBreakMode {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSMagnificationGestureRecognizer {
    public var magnification: CGFloat { get { fatalError() } set { fatalError() } }
}

public extension NSMatrix {
    public func addColumn() { fatalError() }
    public func addColumn(with newCells: [NSCell]) { fatalError() }
    public func addRow() { fatalError() }
    public func addRow(with newCells: [NSCell]) { fatalError() }
    public var allowsEmptySelection: Bool { get { fatalError() } set { fatalError() } }
    public var autorecalculatesCellSize: Bool { get { fatalError() } set { fatalError() } }
    public var autosizesCells: Bool { get { fatalError() } set { fatalError() } }
    public var cellBackgroundColor: NSColor? { get { fatalError() } set { fatalError() } }
    public func cellFrame(atRow row: Int, column col: Int) -> NSRect { fatalError() }
    public var cellSize: NSSize { get { fatalError() } set { fatalError() } }
    public var cells: [NSCell] { get { fatalError() } }
    public var delegate: (NSMatrixDelegate)? { get { fatalError() } set { fatalError() } }
    public func deselectAllCells() { fatalError() }
    public func deselectSelectedCell() { fatalError() }
    public var doubleAction: Selector? { get { fatalError() } set { fatalError() } }
    public var drawsBackground: Bool { get { fatalError() } set { fatalError() } }
    public var drawsCellBackground: Bool { get { fatalError() } set { fatalError() } }
    public func getNumberOfRows(_ rowCount: UnsafeMutablePointer<Int>?, columns colCount: UnsafeMutablePointer<Int>?) { fatalError() }
    public func getRow(_ row: UnsafeMutablePointer<Int>, column col: UnsafeMutablePointer<Int>, for point: NSPoint) -> Bool { fatalError() }
    public func getRow(_ row: UnsafeMutablePointer<Int>, column col: UnsafeMutablePointer<Int>, of cell: NSCell) -> Bool { fatalError() }
    public func highlightCell(_ flag: Bool, atRow row: Int, column col: Int) { fatalError() }
    public func insertColumn(_ column: Int) { fatalError() }
    public func insertColumn(_ column: Int, with newCells: [NSCell]?) { fatalError() }
    public func insertRow(_ row: Int) { fatalError() }
    public func insertRow(_ row: Int, with newCells: [NSCell]?) { fatalError() }
    public var intercellSpacing: NSSize { get { fatalError() } set { fatalError() } }
    public var isAutoscroll: Bool { get { fatalError() } set { fatalError() } }
    public var isSelectionByRect: Bool { get { fatalError() } set { fatalError() } }
    public var keyCell: NSCell? { get { fatalError() } set { fatalError() } }
    public func makeCell(atRow row: Int, column col: Int) -> NSCell { fatalError() }
    public var mode: NSMatrix.Mode { get { fatalError() } set { fatalError() } }
    public var mouseDownFlags: Int { get { fatalError() } }
    public var numberOfColumns: Int { get { fatalError() } }
    public var numberOfRows: Int { get { fatalError() } }
    public var prototype: NSCell? { get { fatalError() } set { fatalError() } }
    public func putCell(_ newCell: NSCell, atRow row: Int, column col: Int) { fatalError() }
    public func removeColumn(_ col: Int) { fatalError() }
    public func removeRow(_ row: Int) { fatalError() }
    public func renewRows(_ newRows: Int, columns newCols: Int) { fatalError() }
    public func scrollCellToVisible(atRow row: Int, column col: Int) { fatalError() }
    public func selectAll(_ sender: Any?) { fatalError() }
    public func selectText(_ sender: Any?) { fatalError() }
    public func selectText(atRow row: Int, column col: Int) -> NSCell? { fatalError() }
    public var selectedCells: [NSCell] { get { fatalError() } }
    public var selectedColumn: Int { get { fatalError() } }
    public var selectedRow: Int { get { fatalError() } }
    public func sendDoubleAction() { fatalError() }
    public func setScrollable(_ flag: Bool) { fatalError() }
    public func setSelectionFrom(_ startPos: Int, to endPos: Int, anchor anchorPos: Int, highlight lit: Bool) { fatalError() }
    public func setState(_ value: Int, atRow row: Int, column col: Int) { fatalError() }
    public func setValidateSize(_ flag: Bool) { fatalError() }
    public func sizeToCells() { fatalError() }
    public func sort(using comparator: Selector) { fatalError() }
    public func sort(using compare: (Any, Any, UnsafeMutableRawPointer?) -> Int, context: UnsafeMutableRawPointer?) { fatalError() }
    public var tabKeyTraversesCells: Bool { get { fatalError() } set { fatalError() } }
    public func textDidBeginEditing(_ notification: Notification) { fatalError() }
    public func textDidChange(_ notification: Notification) { fatalError() }
    public func textDidEndEditing(_ notification: Notification) { fatalError() }
    public func textShouldBeginEditing(_ textObject: NSText) -> Bool { fatalError() }
    public func textShouldEndEditing(_ textObject: NSText) -> Bool { fatalError() }
}

public extension NSMatrix.Mode {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSMediaLibraryBrowserController {
    public var frame: NSRect { get { fatalError() } set { fatalError() } }
    public var isVisible: Bool { get { fatalError() } set { fatalError() } }
    public var mediaLibraries: NSMediaLibraryBrowserController.Library { get { fatalError() } set { fatalError() } }
    public class var shared: NSMediaLibraryBrowserController { fatalError() }
}

public extension NSMediaLibraryBrowserController.Library {
    public static var audio: NSMediaLibraryBrowserController.Library { fatalError() }
    public static var image: NSMediaLibraryBrowserController.Library { fatalError() }
    public static var movie: NSMediaLibraryBrowserController.Library { fatalError() }
}

public extension NSMenu {
    public func addItem(withTitle string: String, action selector: Selector?, keyEquivalent charCode: String) -> NSMenuItem { fatalError() }
    public var allowsContextMenuPlugIns: Bool { get { fatalError() } set { fatalError() } }
    public func cancelTracking() { fatalError() }
    public func cancelTrackingWithoutAnimation() { fatalError() }
    public class var didAddItemNotification: NSNotification.Name { fatalError() }
    public class var didBeginTrackingNotification: NSNotification.Name { fatalError() }
    public class var didChangeItemNotification: NSNotification.Name { fatalError() }
    public class var didEndTrackingNotification: NSNotification.Name { fatalError() }
    public class var didRemoveItemNotification: NSNotification.Name { fatalError() }
    public class var didSendActionNotification: NSNotification.Name { fatalError() }
    public var font: NSFont! { get { fatalError() } set { fatalError() } }
    public func helpRequested(with eventPtr: NSEvent) { fatalError() }
    public var highlightedItem: NSMenuItem? { get { fatalError() } }
    public func index(of item: NSMenuItem) -> Int { fatalError() }
    public func indexOfItem(withRepresentedObject object: Any?) -> Int { fatalError() }
    public func indexOfItem(withSubmenu submenu: NSMenu?) -> Int { fatalError() }
    public func indexOfItem(withTag tag: Int) -> Int { fatalError() }
    public func indexOfItem(withTarget target: Any?, andAction actionSelector: Selector?) -> Int { fatalError() }
    public func indexOfItem(withTitle title: String) -> Int { fatalError() }
    public convenience init(coder: NSCoder) { fatalError() }
    public func insertItem(withTitle string: String, action selector: Selector?, keyEquivalent charCode: String, at index: Int) -> NSMenuItem { fatalError() }
    public var isTornOff: Bool { get { fatalError() } }
    public func item(at index: Int) -> NSMenuItem? { fatalError() }
    public func item(withTag tag: Int) -> NSMenuItem? { fatalError() }
    public func itemChanged(_ item: NSMenuItem) { fatalError() }
    public var menuBarHeight: CGFloat { get { fatalError() } }
    public class func menuBarVisible() -> Bool { fatalError() }
    public var menuChangedMessagesEnabled: Bool { get { fatalError() } set { fatalError() } }
    public class func menuZone() -> NSZone! { fatalError() }
    public var minimumWidth: CGFloat { get { fatalError() } set { fatalError() } }
    public static func palette(colors: [NSColor], titles: [String], template: NSImage?, onSelectionChange: ((NSMenu) -> Void)?) -> NSMenu { fatalError() }
    public func performActionForItem(at index: Int) { fatalError() }
    public func performKeyEquivalent(with event: NSEvent) -> Bool { fatalError() }
    public func popUp(positioning item: NSMenuItem?, at location: NSPoint, in view: NSView?) -> Bool { fatalError() }
    public class func popUpContextMenu(_ menu: NSMenu, with event: NSEvent, for view: NSView) { fatalError() }
    public class func popUpContextMenu(_ menu: NSMenu, with event: NSEvent, for view: NSView, with font: NSFont?) { fatalError() }
    public var presentationStyle: NSMenu.PresentationStyle { get { fatalError() } set { fatalError() } }
    public var propertiesToUpdate: NSMenu.Properties { get { fatalError() } }
    public var selectedItems: [NSMenuItem] { get { fatalError() } set { fatalError() } }
    public var selectionMode: NSMenu.SelectionMode { get { fatalError() } set { fatalError() } }
    public class func setMenuBarVisible(_ visible: Bool) { fatalError() }
    public func setSubmenu(_ menu: NSMenu?, for item: NSMenuItem) { fatalError() }
    public var showsStateColumn: Bool { get { fatalError() } set { fatalError() } }
    public var size: NSSize { get { fatalError() } }
    public func submenuAction(_ sender: Any?) { fatalError() }
    // UNPARSED var: unowned(unsafe) var supermenu: NSMenu? { get set }
    public var userInterfaceLayoutDirection: NSUserInterfaceLayoutDirection { get { fatalError() } set { fatalError() } }
    public class var willSendActionNotification: NSNotification.Name { fatalError() }
}

public extension NSMenu.PresentationStyle {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSMenu.Properties {
    public static var propertyItemAccessibilityDescription: NSMenu.Properties { fatalError() }
    public static var propertyItemAttributedTitle: NSMenu.Properties { fatalError() }
    public static var propertyItemEnabled: NSMenu.Properties { fatalError() }
    public static var propertyItemImage: NSMenu.Properties { fatalError() }
    public static var propertyItemKeyEquivalent: NSMenu.Properties { fatalError() }
    public static var propertyItemTitle: NSMenu.Properties { fatalError() }
}

public extension NSMenu.SelectionMode {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSMenuItem {
    public var allowsAutomaticKeyEquivalentLocalization: Bool { get { fatalError() } set { fatalError() } }
    public var allowsAutomaticKeyEquivalentMirroring: Bool { get { fatalError() } set { fatalError() } }
    public var allowsKeyEquivalentWhenHidden: Bool { get { fatalError() } set { fatalError() } }
    public var attributedTitle: NSAttributedString? { get { fatalError() } set { fatalError() } }
    public var badge: NSMenuItemBadge? { get { fatalError() } set { fatalError() } }
    public var hasSubmenu: Bool { get { fatalError() } }
    public var image: NSImage? { get { fatalError() } set { fatalError() } }
    public class var importFromDeviceIdentifier: NSUserInterfaceItemIdentifier { fatalError() }
    public var indentationLevel: Int { get { fatalError() } set { fatalError() } }
    public convenience init(coder: NSCoder) { fatalError() }
    public var isAlternate: Bool { get { fatalError() } set { fatalError() } }
    public var isHidden: Bool { get { fatalError() } set { fatalError() } }
    public var isHiddenOrHasHiddenAncestor: Bool { get { fatalError() } }
    public var isHighlighted: Bool { get { fatalError() } }
    public var isSectionHeader: Bool { get { fatalError() } }
    // UNPARSED var: unowned(unsafe) var menu: NSMenu? { get set }
    public var mixedStateImage: NSImage! { get { fatalError() } set { fatalError() } }
    public var offStateImage: NSImage? { get { fatalError() } set { fatalError() } }
    public var onStateImage: NSImage! { get { fatalError() } set { fatalError() } }
    // UNPARSED var: unowned(unsafe) var parent: NSMenuItem? { get }
    public static func sectionHeader(title: String) -> NSMenuItem { fatalError() }
    public static func sectionHeader(withTitle title: String) -> NSMenuItem { fatalError() }
    public func setTitleWithMnemonic(_ stringWithAmpersand: String) { fatalError() }
    public var subtitle: String? { get { fatalError() } set { fatalError() } }
    public var toolTip: String? { get { fatalError() } set { fatalError() } }
    public var userKeyEquivalent: String { get { fatalError() } }
    public class var usesUserKeyEquivalents: Bool { fatalError() }
    public var view: NSView? { get { fatalError() } set { fatalError() } }
}

public extension NSMenuItemBadge {
    public class func alerts(count itemCount: Int) -> Self { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public convenience init(count itemCount: Int) { fatalError() }
    public convenience init(from decoder: any Decoder) throws { fatalError() }
    public convenience init(string: String) { fatalError() }
    public var itemCount: Int { get { fatalError() } }
    public class func newItems(count itemCount: Int) -> Self { fatalError() }
    public var stringValue: String? { get { fatalError() } }
    public var type: NSMenuItemBadge.BadgeType { get { fatalError() } }
    public class func updates(count itemCount: Int) -> Self { fatalError() }
}

public extension NSMenuItemBadge.BadgeType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSMenuItemCell {
    public func calcSize() { fatalError() }
    public func drawBorderAndBackground(withFrame cellFrame: NSRect, in controlView: NSView) { fatalError() }
    public func drawKeyEquivalent(withFrame cellFrame: NSRect, in controlView: NSView) { fatalError() }
    public func drawSeparatorItem(withFrame cellFrame: NSRect, in controlView: NSView) { fatalError() }
    public func drawStateImage(withFrame cellFrame: NSRect, in controlView: NSView) { fatalError() }
    public var imageWidth: CGFloat { get { fatalError() } }
    public func keyEquivalentRect(forBounds cellFrame: NSRect) -> NSRect { fatalError() }
    public var keyEquivalentWidth: CGFloat { get { fatalError() } }
    public var menuItem: NSMenuItem? { get { fatalError() } set { fatalError() } }
    public var needsDisplay: Bool { get { fatalError() } set { fatalError() } }
    public var needsSizing: Bool { get { fatalError() } set { fatalError() } }
    public func stateImageRect(forBounds cellFrame: NSRect) -> NSRect { fatalError() }
    public var stateImageWidth: CGFloat { get { fatalError() } }
    public var titleWidth: CGFloat { get { fatalError() } }
}

public extension NSMenuToolbarItem {
    public var menu: NSMenu { get { fatalError() } set { fatalError() } }
    public var showsIndicator: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSMultibyteGlyphPacking {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSMutableFontCollection {
    public func addQuery(for descriptors: [NSFontDescriptor]) { fatalError() }
    public func removeQuery(for descriptors: [NSFontDescriptor]) { fatalError() }
}

public extension NSMutableParagraphStyle {
    public func addTabStop(_ anObject: NSTextTab) { fatalError() }
    public func removeTabStop(_ anObject: NSTextTab) { fatalError() }
    public func setParagraphStyle(_ obj: NSParagraphStyle) { fatalError() }
}

public extension NSNib {
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(nibData: Data, bundle: Bundle?) { fatalError() }
    public convenience init?(nibNamed nibName: NSNib.Name, bundle: Bundle?) { fatalError() }
    public func instantiate(withOwner owner: Any?, topLevelObjects: AutoreleasingUnsafeMutablePointer<NSArray?>?) -> Bool { fatalError() }
}

public extension NSObjectController {
    public func addObject(_ object: Any) { fatalError() }
    public var automaticallyPreparesContent: Bool { get { fatalError() } set { fatalError() } }
    public var canAdd: Bool { get { fatalError() } }
    public var canRemove: Bool { get { fatalError() } }
    public var content: Any? { get { fatalError() } set { fatalError() } }
    public func defaultFetchRequest() -> NSFetchRequest<NSFetchRequestResult> { fatalError() }
    public var entityName: String? { get { fatalError() } set { fatalError() } }
    public func fetch(with fetchRequest: NSFetchRequest<NSFetchRequestResult>?, merge: Bool) throws { fatalError() }
    public var fetchPredicate: NSPredicate? { get { fatalError() } set { fatalError() } }
    public convenience init(content: Any?) { fatalError() }
    public var isEditable: Bool { get { fatalError() } set { fatalError() } }
    public var managedObjectContext: NSManagedObjectContext? { get { fatalError() } set { fatalError() } }
    public func newObject() -> Any { fatalError() }
    public var objectClass: AnyClass! { get { fatalError() } set { fatalError() } }
    public func prepareContent() { fatalError() }
    public func removeObject(_ object: Any) { fatalError() }
    public var selectedObjects: [Any] { get { fatalError() } }
    public var selection: Any { get { fatalError() } }
    public var usesLazyFetching: Bool { get { fatalError() } set { fatalError() } }
    public func validateUserInterfaceItem(_ item: NSValidatedUserInterfaceItem) -> Bool { fatalError() }
}

public extension NSOpenGLContext {
    public var cglContextObj: CGLContextObj? { get { fatalError() } }
    public class func clearCurrentContext() { fatalError() }
    public func clearDrawable() { fatalError() }
    public class var current: NSOpenGLContext? { fatalError() }
    public var currentVirtualScreen: GLint { get { fatalError() } set { fatalError() } }
    public func flushBuffer() { fatalError() }
    public func getValues(_ vals: UnsafeMutablePointer<GLint>, for param: NSOpenGLContext.Parameter) { fatalError() }
    public convenience init?(CGLContextObj context: CGLContextObj) { fatalError() }
    public convenience init?(cglContextObj context: CGLContextObj) { fatalError() }
    public convenience init?(format: NSOpenGLPixelFormat, share: NSOpenGLContext?) { fatalError() }
    public convenience init?(format: NSOpenGLPixelFormat, shareContext share: NSOpenGLContext?) { fatalError() }
    public func makeCurrentContext() { fatalError() }
    public static var openGLVersion: (major: GLint, minor: GLint) { fatalError() }
    public var pixelFormat: NSOpenGLPixelFormat { get { fatalError() } }
    public func setValues(_ vals: UnsafePointer<GLint>, for param: NSOpenGLContext.Parameter) { fatalError() }
    public func update() { fatalError() }
    public var view: NSView? { get { fatalError() } set { fatalError() } }
    public func withLock<R>(_ body: () throws -> R) rethrows -> R { fatalError() }
}

public extension NSOpenGLContext.Parameter {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSOpenGLGlobalOption {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public var globalValue: GLint { get { fatalError() } set { fatalError() } }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt32) { fatalError() }
}

public extension NSOpenGLLayer {
    public func canDraw(in context: NSOpenGLContext, pixelFormat: NSOpenGLPixelFormat, forLayerTime t: CFTimeInterval, displayTime ts: UnsafePointer<CVTimeStamp>) -> Bool { fatalError() }
    public func draw(in context: NSOpenGLContext, pixelFormat: NSOpenGLPixelFormat, forLayerTime t: CFTimeInterval, displayTime ts: UnsafePointer<CVTimeStamp>) { fatalError() }
    public var openGLContext: NSOpenGLContext? { get { fatalError() } set { fatalError() } }
    public func openGLContext(for pixelFormat: NSOpenGLPixelFormat) -> NSOpenGLContext { fatalError() }
    public var openGLPixelFormat: NSOpenGLPixelFormat? { get { fatalError() } set { fatalError() } }
    public func openGLPixelFormat(forDisplayMask mask: UInt32) -> NSOpenGLPixelFormat { fatalError() }
    public var view: NSView? { get { fatalError() } set { fatalError() } }
}

public extension NSOpenGLPixelFormat {
    public var cglPixelFormatObj: CGLPixelFormatObj? { get { fatalError() } }
    public func getValues(_ vals: UnsafeMutablePointer<GLint>, forAttribute attrib: NSOpenGLPixelFormatAttribute, forVirtualScreen screen: GLint) { fatalError() }
    public convenience init?(CGLPixelFormatObj format: CGLPixelFormatObj) { fatalError() }
    public convenience init?(attributes attribs: UnsafePointer<NSOpenGLPixelFormatAttribute>) { fatalError() }
    public convenience init?(cglPixelFormatObj format: CGLPixelFormatObj) { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public var numberOfVirtualScreens: GLint { get { fatalError() } }
}

public extension NSOpenGLView {
    public func clearGLContext() { fatalError() }
    public class func defaultPixelFormat() -> NSOpenGLPixelFormat { fatalError() }
    public var openGLContext: NSOpenGLContext? { get { fatalError() } set { fatalError() } }
    public var pixelFormat: NSOpenGLPixelFormat? { get { fatalError() } set { fatalError() } }
    public func prepareOpenGL() { fatalError() }
    public func reshape() { fatalError() }
    public func update() { fatalError() }
}

public extension NSOpenPanel {
    public var canDownloadUbiquitousContents: Bool { get { fatalError() } set { fatalError() } }
    public var canResolveUbiquitousConflicts: Bool { get { fatalError() } set { fatalError() } }
    public var isAccessoryViewDisclosed: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSOutlineView {
    public var autoresizesOutlineColumn: Bool { get { fatalError() } set { fatalError() } }
    public var autosaveExpandedItems: Bool { get { fatalError() } set { fatalError() } }
    public func childIndex(forItem item: Any) -> Int { fatalError() }
    public func collapseItem(_ item: Any?, collapseChildren: Bool) { fatalError() }
    public class var disclosureButtonIdentifier: NSUserInterfaceItemIdentifier { fatalError() }
    public func expandItem(_ item: Any?, expandChildren: Bool) { fatalError() }
    public func frameOfOutlineCell(atRow row: Int) -> NSRect { fatalError() }
    public var indentationMarkerFollowsCell: Bool { get { fatalError() } set { fatalError() } }
    public var indentationPerLevel: CGFloat { get { fatalError() } set { fatalError() } }
    public func insertItems(at indexes: IndexSet, inParent parent: Any?, withAnimation animationOptions: NSTableView.AnimationOptions) { fatalError() }
    public func isExpandable(_ item: Any?) -> Bool { fatalError() }
    public class var itemDidCollapseNotification: NSNotification.Name { fatalError() }
    public class var itemDidExpandNotification: NSNotification.Name { fatalError() }
    public class var itemWillCollapseNotification: NSNotification.Name { fatalError() }
    public class var itemWillExpandNotification: NSNotification.Name { fatalError() }
    public func level(forItem item: Any?) -> Int { fatalError() }
    public func level(forRow row: Int) -> Int { fatalError() }
    public func moveItem(at fromIndex: Int, inParent oldParent: Any?, to toIndex: Int, inParent newParent: Any?) { fatalError() }
    // UNPARSED var: unowned(unsafe) var outlineTableColumn: NSTableColumn? { get set }
    public func parent(forItem item: Any?) -> Any? { fatalError() }
    public func reloadItem(_ item: Any?) { fatalError() }
    public func removeItems(at indexes: IndexSet, inParent parent: Any?, withAnimation animationOptions: NSTableView.AnimationOptions) { fatalError() }
    public func setDropItem(_ item: Any?, dropChildIndex index: Int) { fatalError() }
    public func shouldCollapseAutoExpandedItems(forDeposited deposited: Bool) -> Bool { fatalError() }
    public class var showHideButtonIdentifier: NSUserInterfaceItemIdentifier { fatalError() }
    public var stronglyReferencesItems: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSOutlineViewDataSource {
    public func outlineView(_ outlineView: NSOutlineView, acceptDrop info: NSDraggingInfo, item: Any?, childIndex index: Int) -> Bool { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, draggingSession session: NSDraggingSession, endedAt screenPoint: NSPoint, operation: NSDragOperation) { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, draggingSession session: NSDraggingSession, willBeginAt screenPoint: NSPoint, forItems draggedItems: [Any]) { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, itemForPersistentObject object: Any) -> Any? { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, namesOfPromisedFilesDroppedAtDestination dropDestination: URL, forDraggedItems items: [Any]) -> [String] { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, pasteboardWriterForItem item: Any) -> (NSPasteboardWriting)? { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, persistentObjectForItem item: Any?) -> Any? { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, sortDescriptorsDidChange oldDescriptors: [NSSortDescriptor]) { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, updateDraggingItemsForDrag draggingInfo: NSDraggingInfo) { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, validateDrop info: NSDraggingInfo, proposedItem item: Any?, proposedChildIndex index: Int) -> NSDragOperation { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, writeItems items: [Any], to pasteboard: NSPasteboard) -> Bool { fatalError() }
}

public extension NSOutlineViewDelegate {
    public func outlineView(_ outlineView: NSOutlineView, dataCellFor tableColumn: NSTableColumn?, item: Any) -> NSCell? { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, didAdd rowView: NSTableRowView, forRow row: Int) { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, didClick tableColumn: NSTableColumn) { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, didDrag tableColumn: NSTableColumn) { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, didRemove rowView: NSTableRowView, forRow row: Int) { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, mouseDownInHeaderOf tableColumn: NSTableColumn) { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, nextTypeSelectMatchFromItem startItem: Any, toItem endItem: Any, for searchString: String) -> Any? { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, rowViewForItem item: Any) -> NSTableRowView? { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, selectionIndexesForProposedSelection proposedSelectionIndexes: IndexSet) -> IndexSet { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, shouldCollapseItem item: Any) -> Bool { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, shouldEdit tableColumn: NSTableColumn?, item: Any) -> Bool { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, shouldExpandItem item: Any) -> Bool { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, shouldReorderColumn columnIndex: Int, toColumn newColumnIndex: Int) -> Bool { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, shouldSelect tableColumn: NSTableColumn?) -> Bool { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, shouldShowCellExpansionFor tableColumn: NSTableColumn?, item: Any) -> Bool { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, shouldShowOutlineCellForItem item: Any) -> Bool { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, shouldTrackCell cell: NSCell, for tableColumn: NSTableColumn?, item: Any) -> Bool { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, shouldTypeSelectFor event: NSEvent, withCurrentSearch searchString: String?) -> Bool { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, sizeToFitWidthOfColumn column: Int) -> CGFloat { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, tintConfigurationForItem item: Any) -> NSTintConfiguration? { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, toolTipFor cell: NSCell, rect: NSRectPointer, tableColumn: NSTableColumn?, item: Any, mouseLocation: NSPoint) -> String { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, typeSelectStringFor tableColumn: NSTableColumn?, item: Any) -> String? { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, userCanChangeVisibilityOf column: NSTableColumn) -> Bool { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, userDidChangeVisibilityOf columns: [NSTableColumn]) { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, willDisplayCell cell: Any, for tableColumn: NSTableColumn?, item: Any) { fatalError() }
    public func outlineView(_ outlineView: NSOutlineView, willDisplayOutlineCell cell: Any, for tableColumn: NSTableColumn?, item: Any) { fatalError() }
    public func outlineViewColumnDidMove(_ notification: Notification) { fatalError() }
    public func outlineViewColumnDidResize(_ notification: Notification) { fatalError() }
    public func outlineViewItemDidCollapse(_ notification: Notification) { fatalError() }
    public func outlineViewItemDidExpand(_ notification: Notification) { fatalError() }
    public func outlineViewItemWillCollapse(_ notification: Notification) { fatalError() }
    public func outlineViewItemWillExpand(_ notification: Notification) { fatalError() }
    public func outlineViewSelectionIsChanging(_ notification: Notification) { fatalError() }
    public func selectionShouldChange(in outlineView: NSOutlineView) -> Bool { fatalError() }
}

public extension NSPDFImageRep {
    public var bounds: NSRect { get { fatalError() } }
    public var currentPage: Int { get { fatalError() } set { fatalError() } }
    public var pageCount: Int { get { fatalError() } }
    public var pdfRepresentation: Data { get { fatalError() } }
}

public extension NSPDFInfo {
    public var attributes: NSMutableDictionary { get { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public var isFileExtensionHidden: Bool { get { fatalError() } set { fatalError() } }
    public var orientation: NSPrintInfo.PaperOrientation { get { fatalError() } set { fatalError() } }
    public var paperSize: NSSize { get { fatalError() } set { fatalError() } }
    public var tagNames: [String] { get { fatalError() } set { fatalError() } }
    public var url: URL? { get { fatalError() } set { fatalError() } }
}

public extension NSPDFPanel {
    public var accessoryController: NSViewController? { get { fatalError() } set { fatalError() } }
    public func beginSheet(with pdfInfo: NSPDFInfo, modalFor docWindow: NSWindow?) async -> Int { fatalError() }
    public func beginSheet(with pdfInfo: NSPDFInfo, modalFor docWindow: NSWindow?, completionHandler: @escaping (Int) -> Void) { fatalError() }
    public var defaultFileName: String { get { fatalError() } set { fatalError() } }
    public var options: NSPDFPanel.Options { get { fatalError() } set { fatalError() } }
}

public extension NSPDFPanel.Options {
    public static var requestsParentDirectory: NSPDFPanel.Options { fatalError() }
    public static var showsOrientation: NSPDFPanel.Options { fatalError() }
    public static var showsPaperSize: NSPDFPanel.Options { fatalError() }
}

public extension NSPICTImageRep {
    public var boundingBox: NSRect { get { fatalError() } }
    public var pictRepresentation: Data { get { fatalError() } }
}

public extension NSPageController {
    public var arrangedObjects: [Any] { get { fatalError() } set { fatalError() } }
    public func completeTransition() { fatalError() }
    public var delegate: (NSPageControllerDelegate)? { get { fatalError() } set { fatalError() } }
    public func navigateForward(to object: Any) { fatalError() }
    public var selectedIndex: Int { get { fatalError() } set { fatalError() } }
    public var selectedViewController: NSViewController? { get { fatalError() } }
    public var transitionStyle: NSPageController.TransitionStyle { get { fatalError() } set { fatalError() } }
}

public extension NSPageController.TransitionStyle {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSPageLayout {
    public var accessoryControllers: [NSViewController] { get { fatalError() } }
    public func addAccessoryController(_ accessoryController: NSViewController) { fatalError() }
    public func beginSheet(using printInfo: NSPrintInfo, on parentWindow: NSWindow) async -> NSPageLayout.Result { fatalError() }
    public func beginSheet(using printInfo: NSPrintInfo, on parentWindow: NSWindow, completionHandler handler: ((NSPageLayout.Result) -> Void)?) { fatalError() }
    public func beginSheet(with printInfo: NSPrintInfo, modalFor docWindow: NSWindow, delegate: Any?, didEnd didEndSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) { fatalError() }
    public var printInfo: NSPrintInfo? { get { fatalError() } }
    public func removeAccessoryController(_ accessoryController: NSViewController) { fatalError() }
    public func runModal() -> Int { fatalError() }
    public func runModal(with printInfo: NSPrintInfo) -> Int { fatalError() }
}

public extension NSPageLayout.Result {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSPanGestureRecognizer {
    public var buttonMask: Int { get { fatalError() } set { fatalError() } }
    public var numberOfTouchesRequired: Int { get { fatalError() } set { fatalError() } }
    public func setTranslation(_ translation: NSPoint, in view: NSView?) { fatalError() }
    public func translation(in view: NSView?) -> NSPoint { fatalError() }
    public func velocity(in view: NSView?) -> NSPoint { fatalError() }
}

public extension NSPanel {
    public var becomesKeyOnlyIfNeeded: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSParagraphStyle {
    public var alignment: NSTextAlignment { get { fatalError() } }
    public var allowsDefaultTighteningForTruncation: Bool { get { fatalError() } }
    public var baseWritingDirection: NSWritingDirection { get { fatalError() } }
    public class var `default`: NSParagraphStyle { fatalError() }
    public var defaultTabInterval: CGFloat { get { fatalError() } }
    public class func defaultWritingDirection(forLanguage languageName: String?) -> NSWritingDirection { fatalError() }
    public var firstLineHeadIndent: CGFloat { get { fatalError() } }
    public var headIndent: CGFloat { get { fatalError() } }
    public var headerLevel: Int { get { fatalError() } }
    public var hyphenationFactor: Float { get { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public var lineBreakMode: NSLineBreakMode { get { fatalError() } }
    public var lineBreakStrategy: NSParagraphStyle.LineBreakStrategy { get { fatalError() } }
    public var lineHeightMultiple: CGFloat { get { fatalError() } }
    public var lineSpacing: CGFloat { get { fatalError() } }
    public var maximumLineHeight: CGFloat { get { fatalError() } }
    public var minimumLineHeight: CGFloat { get { fatalError() } }
    public var paragraphSpacing: CGFloat { get { fatalError() } }
    public var paragraphSpacingBefore: CGFloat { get { fatalError() } }
    public var tabStops: [NSTextTab] { get { fatalError() } }
    public var tailIndent: CGFloat { get { fatalError() } }
    public var textBlocks: [NSTextBlock] { get { fatalError() } }
    public var textLists: [NSTextList] { get { fatalError() } }
    public var tighteningFactorForTruncation: Float { get { fatalError() } }
    public var usesDefaultHyphenation: Bool { get { fatalError() } }
}

public extension NSParagraphStyle.LineBreakStrategy {
    public static var hangulWordPriority: NSParagraphStyle.LineBreakStrategy { fatalError() }
    public static var pushOut: NSParagraphStyle.LineBreakStrategy { fatalError() }
    public static var standard: NSParagraphStyle.LineBreakStrategy { fatalError() }
}

public extension NSParagraphStyle.TextTabType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSPasteboard {
    public func availableType(from types: [NSPasteboard.PasteboardType]) -> NSPasteboard.PasteboardType? { fatalError() }
    public func canReadItem(withDataConformingToTypes types: [String]) -> Bool { fatalError() }
    public func index(of pasteboardItem: NSPasteboardItem) -> Int { fatalError() }
    public convenience init(byFilteringData data: Data, ofType type: NSPasteboard.PasteboardType) { fatalError() }
    public convenience init(byFilteringFile filename: String) { fatalError() }
    public convenience init(byFilteringTypesIn pboard: NSPasteboard) { fatalError() }
    public convenience init(byFilteringTypesInPasteboard pboard: NSPasteboard) { fatalError() }
    public func prepareForNewContents(with options: NSPasteboard.ContentsOptions) -> Int { fatalError() }
    public func readFileContentsType(_ type: NSPasteboard.PasteboardType?, toFile filename: String) -> String? { fatalError() }
    public func readFileWrapper() -> FileWrapper? { fatalError() }
    public class func withUniqueName() -> NSPasteboard { fatalError() }
    public func write(_ wrapper: FileWrapper) -> Bool { fatalError() }
    public func writeFileContents(_ filename: String) -> Bool { fatalError() }
}

public extension NSPasteboard.ContentsOptions {
    public static var currentHostOnly: NSPasteboard.ContentsOptions { fatalError() }
}

public extension NSPasteboard.Name {
    public static var drag: NSPasteboard.Name { fatalError() }
    public static var dragPboard: NSPasteboard.Name { fatalError() }
    public static var find: NSPasteboard.Name { fatalError() }
    public static var findPboard: NSPasteboard.Name { fatalError() }
    public static var font: NSPasteboard.Name { fatalError() }
    public static var fontPboard: NSPasteboard.Name { fatalError() }
    public static var general: NSPasteboard.Name { fatalError() }
    public static var generalPboard: NSPasteboard.Name { fatalError() }
    public static var ruler: NSPasteboard.Name { fatalError() }
    public static var rulerPboard: NSPasteboard.Name { fatalError() }
}

public extension NSPasteboard.PasteboardType.FindPanelSearchOptionKey {
    public static var findPanelCaseInsensitiveSearch: NSPasteboard.PasteboardType.FindPanelSearchOptionKey { fatalError() }
    public static var findPanelSubstringMatch: NSPasteboard.PasteboardType.FindPanelSearchOptionKey { fatalError() }
}

public extension NSPasteboard.PasteboardType.TextFinderOptionKey {
    public static var textFinderCaseInsensitiveKey: NSPasteboard.PasteboardType.TextFinderOptionKey { fatalError() }
    public static var textFinderMatchingTypeKey: NSPasteboard.PasteboardType.TextFinderOptionKey { fatalError() }
}

public extension NSPasteboard.ReadingOptionKey {
    public static var urlReadingContentsConformToTypes: NSPasteboard.ReadingOptionKey { fatalError() }
    public static var urlReadingFileURLsOnly: NSPasteboard.ReadingOptionKey { fatalError() }
}

public extension NSPasteboard.ReadingOptions {
    public static var asData: NSPasteboard.ReadingOptions { fatalError() }
    public static var asKeyedArchive: NSPasteboard.ReadingOptions { fatalError() }
    public static var asPropertyList: NSPasteboard.ReadingOptions { fatalError() }
    public static var asString: NSPasteboard.ReadingOptions { fatalError() }
}

public extension NSPasteboard.WritingOptions {
    public static var promised: NSPasteboard.WritingOptions { fatalError() }
}

public extension NSPasteboardItem {
    public func availableType(from types: [NSPasteboard.PasteboardType]) -> NSPasteboard.PasteboardType? { fatalError() }
    public convenience init?(pasteboardPropertyList propertyList: Any, ofType type: NSPasteboard.PasteboardType) { fatalError() }
    public func propertyList(forType type: NSPasteboard.PasteboardType) -> Any? { fatalError() }
    public func setDataProvider(_ dataProvider: NSPasteboardItemDataProvider, forTypes types: [NSPasteboard.PasteboardType]) -> Bool { fatalError() }
    public func setPropertyList(_ propertyList: Any, forType type: NSPasteboard.PasteboardType) -> Bool { fatalError() }
}

public extension NSPasteboardReading {
    public init?(pasteboardPropertyList propertyList: Any, ofType type: NSPasteboard.PasteboardType) { fatalError() }
    public static func readableTypes(for pasteboard: NSPasteboard) -> [NSPasteboard.PasteboardType] { fatalError() }
    public static func readingOptions(forType type: NSPasteboard.PasteboardType, pasteboard: NSPasteboard) -> NSPasteboard.ReadingOptions { fatalError() }
}

public extension NSPasteboardWriting {
    public func pasteboardPropertyList(forType type: NSPasteboard.PasteboardType) -> Any? { fatalError() }
    public func writableTypes(for pasteboard: NSPasteboard) -> [NSPasteboard.PasteboardType] { fatalError() }
    public func writingOptions(forType type: NSPasteboard.PasteboardType, pasteboard: NSPasteboard) -> NSPasteboard.WritingOptions { fatalError() }
}

public extension NSPathCell {
    public var allowedTypes: [String]? { get { fatalError() } set { fatalError() } }
    public var backgroundColor: NSColor? { get { fatalError() } set { fatalError() } }
    public var clickedPathComponentCell: NSPathComponentCell? { get { fatalError() } }
    public var delegate: (NSPathCellDelegate)? { get { fatalError() } set { fatalError() } }
    public var doubleAction: Selector? { get { fatalError() } set { fatalError() } }
    public func mouseEntered(with event: NSEvent, frame: NSRect, in view: NSView) { fatalError() }
    public func mouseExited(with event: NSEvent, frame: NSRect, in view: NSView) { fatalError() }
    public func pathComponentCell(at point: NSPoint, withFrame frame: NSRect, in view: NSView) -> NSPathComponentCell? { fatalError() }
    public class var pathComponentCellClass: AnyClass { fatalError() }
    public var pathComponentCells: [NSPathComponentCell] { get { fatalError() } set { fatalError() } }
    public var pathStyle: NSPathControl.Style { get { fatalError() } set { fatalError() } }
    public var placeholderAttributedString: NSAttributedString? { get { fatalError() } set { fatalError() } }
    public var placeholderString: String? { get { fatalError() } set { fatalError() } }
    public func rect(of cell: NSPathComponentCell, withFrame frame: NSRect, in view: NSView) -> NSRect { fatalError() }
    public func setObjectValue(_ obj: (NSCopying)?) { fatalError() }
    public var url: URL? { get { fatalError() } set { fatalError() } }
}

public extension NSPathComponentCell {
    public var url: URL? { get { fatalError() } set { fatalError() } }
}

public extension NSPathControl {
    public var allowedTypes: [String]? { get { fatalError() } set { fatalError() } }
    public func clickedPathComponentCell() -> NSPathComponentCell? { fatalError() }
    public var clickedPathItem: NSPathControlItem? { get { fatalError() } }
    public var delegate: (NSPathControlDelegate)? { get { fatalError() } set { fatalError() } }
    public var doubleAction: Selector? { get { fatalError() } set { fatalError() } }
    public var isEditable: Bool { get { fatalError() } set { fatalError() } }
    public func pathComponentCells() -> [NSPathComponentCell] { fatalError() }
    public var pathItems: [NSPathControlItem] { get { fatalError() } set { fatalError() } }
    public var pathStyle: NSPathControl.Style { get { fatalError() } set { fatalError() } }
    public var placeholderAttributedString: NSAttributedString? { get { fatalError() } set { fatalError() } }
    public var placeholderString: String? { get { fatalError() } set { fatalError() } }
    public func setDraggingSourceOperationMask(_ mask: NSDragOperation, forLocal isLocal: Bool) { fatalError() }
    public func setPathComponentCells(_ cells: [NSPathComponentCell]) { fatalError() }
    public var url: URL? { get { fatalError() } set { fatalError() } }
}

public extension NSPathControl.Style {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSPathControlItem {
    public var attributedTitle: NSAttributedString { get { fatalError() } set { fatalError() } }
    public var image: NSImage? { get { fatalError() } set { fatalError() } }
    public var title: String { get { fatalError() } set { fatalError() } }
    public var url: URL? { get { fatalError() } }
}

public extension NSPersistentDocument {
    public func configurePersistentStoreCoordinator(for url: URL, ofType fileType: String, modelConfiguration configuration: String?, storeOptions: [String : Any]?) throws { fatalError() }
    public var managedObjectContext: NSManagedObjectContext? { get { fatalError() } set { fatalError() } }
    public var managedObjectModel: NSManagedObjectModel? { get { fatalError() } }
    public func persistentStoreType(forFileType fileType: String) -> String { fatalError() }
}

public extension NSPickerTouchBarItem {
    public var action: Selector? { get { fatalError() } set { fatalError() } }
    public var collapsedRepresentationImage: NSImage? { get { fatalError() } set { fatalError() } }
    public var collapsedRepresentationLabel: String { get { fatalError() } set { fatalError() } }
    public var controlRepresentation: NSPickerTouchBarItem.ControlRepresentation { get { fatalError() } set { fatalError() } }
    public func image(at index: Int) -> NSImage? { fatalError() }
    public var isEnabled: Bool { get { fatalError() } set { fatalError() } }
    public func isEnabled(at index: Int) -> Bool { fatalError() }
    public func label(at index: Int) -> String? { fatalError() }
    public var numberOfOptions: Int { get { fatalError() } set { fatalError() } }
    public var selectedIndex: Int { get { fatalError() } set { fatalError() } }
    public var selectionColor: NSColor? { get { fatalError() } set { fatalError() } }
    public var selectionMode: NSPickerTouchBarItem.SelectionMode { get { fatalError() } set { fatalError() } }
    public func setEnabled(_ enabled: Bool, at index: Int) { fatalError() }
    public func setImage(_ image: NSImage?, at index: Int) { fatalError() }
    public func setLabel(_ label: String, at index: Int) { fatalError() }
    public var target: AnyObject? { get { fatalError() } set { fatalError() } }
}

public extension NSPickerTouchBarItem.ControlRepresentation {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSPickerTouchBarItem.SelectionMode {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSPopUpButton {
    public func addItem(withTitle title: String) { fatalError() }
    public var altersStateOfSelectedItem: Bool { get { fatalError() } set { fatalError() } }
    public var autoenablesItems: Bool { get { fatalError() } set { fatalError() } }
    public func index(of item: NSMenuItem) -> Int { fatalError() }
    public func indexOfItem(withRepresentedObject obj: Any?) -> Int { fatalError() }
    public func indexOfItem(withTag tag: Int) -> Int { fatalError() }
    public func indexOfItem(withTarget target: Any?, andAction actionSelector: Selector?) -> Int { fatalError() }
    public func indexOfItem(withTitle title: String) -> Int { fatalError() }
    public func insertItem(withTitle title: String, at index: Int) { fatalError() }
    public func item(at index: Int) -> NSMenuItem? { fatalError() }
    public func item(withTitle title: String) -> NSMenuItem? { fatalError() }
    public var itemArray: [NSMenuItem] { get { fatalError() } }
    public var itemTitles: [String] { get { fatalError() } }
    public var lastItem: NSMenuItem? { get { fatalError() } }
    public var preferredEdge: NSRectEdge { get { fatalError() } set { fatalError() } }
    public func removeItem(at index: Int) { fatalError() }
    public func removeItem(withTitle title: String) { fatalError() }
    public func selectItem(withTag tag: Int) -> Bool { fatalError() }
    public var selectedItem: NSMenuItem? { get { fatalError() } }
    public func setTitle(_ string: String) { fatalError() }
    public func synchronizeTitleAndSelectedItem() { fatalError() }
    public var usesItemFromMenu: Bool { get { fatalError() } set { fatalError() } }
    public class var willPopUpNotification: NSNotification.Name { fatalError() }
}

public extension NSPopUpButton.ArrowPosition {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSPopUpButtonCell {
    public func addItem(withTitle title: String) { fatalError() }
    public func addItems(withTitles itemTitles: [String]) { fatalError() }
    public var altersStateOfSelectedItem: Bool { get { fatalError() } set { fatalError() } }
    public var arrowPosition: NSPopUpButton.ArrowPosition { get { fatalError() } set { fatalError() } }
    public func attachPopUp(withFrame cellFrame: NSRect, in controlView: NSView) { fatalError() }
    public var autoenablesItems: Bool { get { fatalError() } set { fatalError() } }
    public func dismissPopUp() { fatalError() }
    public func index(of item: NSMenuItem) -> Int { fatalError() }
    public func indexOfItem(withRepresentedObject obj: Any?) -> Int { fatalError() }
    public func indexOfItem(withTag tag: Int) -> Int { fatalError() }
    public func indexOfItem(withTarget target: Any?, andAction actionSelector: Selector?) -> Int { fatalError() }
    public func indexOfItem(withTitle title: String) -> Int { fatalError() }
    public var indexOfSelectedItem: Int { get { fatalError() } }
    public convenience init(textCell stringValue: String, pullsDown pullDown: Bool) { fatalError() }
    public func insertItem(withTitle title: String, at index: Int) { fatalError() }
    public func item(at index: Int) -> NSMenuItem? { fatalError() }
    public func item(withTitle title: String) -> NSMenuItem? { fatalError() }
    public var itemArray: [NSMenuItem] { get { fatalError() } }
    public func itemTitle(at index: Int) -> String { fatalError() }
    public var itemTitles: [String] { get { fatalError() } }
    public var lastItem: NSMenuItem? { get { fatalError() } }
    public var numberOfItems: Int { get { fatalError() } }
    public var preferredEdge: NSRectEdge { get { fatalError() } set { fatalError() } }
    public var pullsDown: Bool { get { fatalError() } set { fatalError() } }
    public func removeAllItems() { fatalError() }
    public func removeItem(at index: Int) { fatalError() }
    public func removeItem(withTitle title: String) { fatalError() }
    public func selectItem(at index: Int) { fatalError() }
    public func selectItem(withTag tag: Int) -> Bool { fatalError() }
    public func selectItem(withTitle title: String) { fatalError() }
    public var selectedItem: NSMenuItem? { get { fatalError() } }
    public func setTitle(_ string: String?) { fatalError() }
    public func synchronizeTitleAndSelectedItem() { fatalError() }
    public var titleOfSelectedItem: String? { get { fatalError() } }
    public var usesItemFromMenu: Bool { get { fatalError() } set { fatalError() } }
    public class var willPopUpNotification: NSNotification.Name { fatalError() }
}

public extension NSPopover {
    public var animates: Bool { get { fatalError() } set { fatalError() } }
    public var appearance: NSAppearance? { get { fatalError() } set { fatalError() } }
    public var behavior: NSPopover.Behavior { get { fatalError() } set { fatalError() } }
    public func close() { fatalError() }
    public class var closeReasonUserInfoKey: String { fatalError() }
    public var contentSize: NSSize { get { fatalError() } set { fatalError() } }
    public var contentViewController: NSViewController? { get { fatalError() } set { fatalError() } }
    public var delegate: (NSPopoverDelegate)? { get { fatalError() } set { fatalError() } }
    public class var didCloseNotification: NSNotification.Name { fatalError() }
    public class var didShowNotification: NSNotification.Name { fatalError() }
    public var effectiveAppearance: NSAppearance { get { fatalError() } }
    public var hasFullSizeContent: Bool { get { fatalError() } set { fatalError() } }
    public var isDetached: Bool { get { fatalError() } }
    public var isShown: Bool { get { fatalError() } }
    public var positioningRect: NSRect { get { fatalError() } set { fatalError() } }
    public func show(relativeTo toolbarItem: NSToolbarItem) { fatalError() }
    public func show(relativeTo positioningRect: NSRect, of positioningView: NSView, preferredEdge: NSRectEdge) { fatalError() }
    public class var willCloseNotification: NSNotification.Name { fatalError() }
    public class var willShowNotification: NSNotification.Name { fatalError() }
}

public extension NSPopover.Appearance {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSPopover.Behavior {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSPopover.CloseReason {
    public static var detachToWindow: NSPopover.CloseReason { fatalError() }
    public static var standard: NSPopover.CloseReason { fatalError() }
}

public extension NSPopoverTouchBarItem {
    public var collapsedRepresentation: NSView { get { fatalError() } set { fatalError() } }
    public var collapsedRepresentationImage: NSImage? { get { fatalError() } set { fatalError() } }
    public var collapsedRepresentationLabel: String { get { fatalError() } set { fatalError() } }
    public func dismissPopover(_ sender: Any?) { fatalError() }
    public func makeStandardActivatePopoverGestureRecognizer() -> NSGestureRecognizer { fatalError() }
    public var popoverTouchBar: NSTouchBar { get { fatalError() } set { fatalError() } }
    public var pressAndHoldTouchBar: NSTouchBar? { get { fatalError() } set { fatalError() } }
    public func showPopover(_ sender: Any?) { fatalError() }
    public var showsCloseButton: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSPredicateEditor {
    public var rowTemplates: [NSPredicateEditorRowTemplate] { get { fatalError() } set { fatalError() } }
}

public extension NSPredicateEditorRowTemplate {
    public var compoundTypes: [NSNumber]? { get { fatalError() } }
    public func displayableSubpredicates(of predicate: NSPredicate) -> [NSPredicate]? { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(compoundTypes: [NSNumber]) { fatalError() }
    public convenience init(leftExpressions: [NSExpression], rightExpressionAttributeType attributeType: NSAttributeType, modifier: NSComparisonPredicate.Modifier, operators: [NSNumber], options: Int) { fatalError() }
    public convenience init(leftExpressions: [NSExpression], rightExpressions: [NSExpression], modifier: NSComparisonPredicate.Modifier, operators: [NSNumber], options: Int) { fatalError() }
    public var leftExpressions: [NSExpression]? { get { fatalError() } }
    public func match(for predicate: NSPredicate) -> Double { fatalError() }
    public var modifier: NSComparisonPredicate.Modifier { get { fatalError() } }
    public var operators: [NSNumber]? { get { fatalError() } }
    public var options: Int { get { fatalError() } }
    public func predicate(withSubpredicates subpredicates: [NSPredicate]?) -> NSPredicate { fatalError() }
    public var rightExpressionAttributeType: NSAttributeType { get { fatalError() } }
    public var rightExpressions: [NSExpression]? { get { fatalError() } }
    public func setPredicate(_ predicate: NSPredicate) { fatalError() }
    public var templateViews: [NSView] { get { fatalError() } }
    public class func templates(withAttributeKeyPaths keyPaths: [String], in entityDescription: NSEntityDescription) -> [NSPredicateEditorRowTemplate] { fatalError() }
}

public extension NSPressGestureRecognizer {
    public var allowableMovement: CGFloat { get { fatalError() } set { fatalError() } }
    public var buttonMask: Int { get { fatalError() } set { fatalError() } }
    public var minimumPressDuration: TimeInterval { get { fatalError() } set { fatalError() } }
    public var numberOfTouchesRequired: Int { get { fatalError() } set { fatalError() } }
}

public extension NSPressureConfiguration {
    public convenience init(pressureBehavior: NSEvent.PressureBehavior) { fatalError() }
    public var pressureBehavior: NSEvent.PressureBehavior { get { fatalError() } }
    public func set() { fatalError() }
}

public extension NSPreviewRepresentingActivityItem {
    public convenience init(item: Any, title: String?, image: NSImage?, icon: NSImage?) { fatalError() }
    public convenience init(item: Any, title: String?, imageProvider: NSItemProvider?, iconProvider: NSItemProvider?) { fatalError() }
}

public extension NSPrintInfo {
    public var bottomMargin: CGFloat { get { fatalError() } set { fatalError() } }
    public class var defaultPrinter: NSPrinter? { fatalError() }
    public func dictionary() -> NSMutableDictionary { fatalError() }
    public var horizontalPagination: NSPrintInfo.PaginationMode { get { fatalError() } set { fatalError() } }
    public var imageablePageBounds: NSRect { get { fatalError() } }
    public convenience init(coder: NSCoder) { fatalError() }
    public convenience init(dictionary attributes: [NSPrintInfo.AttributeKey : Any]) { fatalError() }
    public var isHorizontallyCentered: Bool { get { fatalError() } set { fatalError() } }
    public var isSelectionOnly: Bool { get { fatalError() } set { fatalError() } }
    public var isVerticallyCentered: Bool { get { fatalError() } set { fatalError() } }
    public var jobDisposition: NSPrintInfo.JobDisposition { get { fatalError() } set { fatalError() } }
    public var leftMargin: CGFloat { get { fatalError() } set { fatalError() } }
    public var localizedPaperName: String? { get { fatalError() } }
    public var orientation: NSPrintInfo.PaperOrientation { get { fatalError() } set { fatalError() } }
    public var paperName: NSPrinter.PaperName? { get { fatalError() } set { fatalError() } }
    public var paperSize: NSSize { get { fatalError() } set { fatalError() } }
    public func pmPageFormat() -> UnsafeMutableRawPointer { fatalError() }
    public func pmPrintSession() -> UnsafeMutableRawPointer { fatalError() }
    public func pmPrintSettings() -> UnsafeMutableRawPointer { fatalError() }
    public var printSettings: NSMutableDictionary { get { fatalError() } }
    public var printer: NSPrinter { get { fatalError() } set { fatalError() } }
    public var rightMargin: CGFloat { get { fatalError() } set { fatalError() } }
    public var scalingFactor: CGFloat { get { fatalError() } set { fatalError() } }
    public func setUpPrintOperationDefaultValues() { fatalError() }
    public class var shared: NSPrintInfo { fatalError() }
    public func takeSettings(from inPDFInfo: NSPDFInfo) { fatalError() }
    public var topMargin: CGFloat { get { fatalError() } set { fatalError() } }
    public func updateFromPMPageFormat() { fatalError() }
    public func updateFromPMPrintSettings() { fatalError() }
    public var verticalPagination: NSPrintInfo.PaginationMode { get { fatalError() } set { fatalError() } }
}

public extension NSPrintInfo.AttributeKey {
    public static var allPages: NSPrintInfo.AttributeKey { fatalError() }
    public static var bottomMargin: NSPrintInfo.AttributeKey { fatalError() }
    public static var copies: NSPrintInfo.AttributeKey { fatalError() }
    public static var detailedErrorReporting: NSPrintInfo.AttributeKey { fatalError() }
    public static var faxNumber: NSPrintInfo.AttributeKey { fatalError() }
    public static var firstPage: NSPrintInfo.AttributeKey { fatalError() }
    public static var headerAndFooter: NSPrintInfo.AttributeKey { fatalError() }
    public static var horizontalPagination: NSPrintInfo.AttributeKey { fatalError() }
    public static var horizontallyCentered: NSPrintInfo.AttributeKey { fatalError() }
    public static var jobDisposition: NSPrintInfo.AttributeKey { fatalError() }
    public static var jobSavingFileNameExtensionHidden: NSPrintInfo.AttributeKey { fatalError() }
    public static var jobSavingURL: NSPrintInfo.AttributeKey { fatalError() }
    public static var lastPage: NSPrintInfo.AttributeKey { fatalError() }
    public static var leftMargin: NSPrintInfo.AttributeKey { fatalError() }
    public static var mustCollate: NSPrintInfo.AttributeKey { fatalError() }
    public static var orientation: NSPrintInfo.AttributeKey { fatalError() }
    public static var pagesAcross: NSPrintInfo.AttributeKey { fatalError() }
    public static var pagesDown: NSPrintInfo.AttributeKey { fatalError() }
    public static var paperName: NSPrintInfo.AttributeKey { fatalError() }
    public static var paperSize: NSPrintInfo.AttributeKey { fatalError() }
    public static var printer: NSPrintInfo.AttributeKey { fatalError() }
    public static var printerName: NSPrintInfo.AttributeKey { fatalError() }
    public static var reversePageOrder: NSPrintInfo.AttributeKey { fatalError() }
    public static var rightMargin: NSPrintInfo.AttributeKey { fatalError() }
    public static var scalingFactor: NSPrintInfo.AttributeKey { fatalError() }
    public static var selectionOnly: NSPrintInfo.AttributeKey { fatalError() }
    public static var time: NSPrintInfo.AttributeKey { fatalError() }
    public static var topMargin: NSPrintInfo.AttributeKey { fatalError() }
    public static var verticalPagination: NSPrintInfo.AttributeKey { fatalError() }
    public static var verticallyCentered: NSPrintInfo.AttributeKey { fatalError() }
}

public extension NSPrintInfo.JobDisposition {
    public static var cancel: NSPrintInfo.JobDisposition { fatalError() }
    public static var preview: NSPrintInfo.JobDisposition { fatalError() }
    public static var save: NSPrintInfo.JobDisposition { fatalError() }
    public static var spool: NSPrintInfo.JobDisposition { fatalError() }
}

public extension NSPrintInfo.Orientation {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSPrintInfo.PaginationMode {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSPrintInfo.PaperOrientation {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSPrintOperation {
    public var canSpawnSeparateThread: Bool { get { fatalError() } set { fatalError() } }
    public func cleanUp() { fatalError() }
    public var context: NSGraphicsContext? { get { fatalError() } }
    public func createContext() -> NSGraphicsContext? { fatalError() }
    public class var current: NSPrintOperation? { fatalError() }
    public var currentPage: Int { get { fatalError() } }
    public func deliverResult() -> Bool { fatalError() }
    public func destroyContext() { fatalError() }
    public class func epsOperation(with view: NSView, inside rect: NSRect, to data: NSMutableData?) -> NSPrintOperation { fatalError() }
    public class func epsOperation(with view: NSView, inside rect: NSRect, to data: NSMutableData, printInfo: NSPrintInfo) -> NSPrintOperation { fatalError() }
    public class func epsOperation(with view: NSView, inside rect: NSRect, toPath path: String, printInfo: NSPrintInfo) -> NSPrintOperation { fatalError() }
    public convenience init(view: NSView) { fatalError() }
    public convenience init(view: NSView, printInfo: NSPrintInfo) { fatalError() }
    public var isCopyingOperation: Bool { get { fatalError() } }
    public var jobTitle: String? { get { fatalError() } set { fatalError() } }
    public var pageOrder: NSPrintOperation.PageOrder { get { fatalError() } set { fatalError() } }
    public var pageRange: NSRange { get { fatalError() } }
    public class func pdfOperation(with view: NSView, inside rect: NSRect, to data: NSMutableData) -> NSPrintOperation { fatalError() }
    public class func pdfOperation(with view: NSView, inside rect: NSRect, to data: NSMutableData, printInfo: NSPrintInfo) -> NSPrintOperation { fatalError() }
    public class func pdfOperation(with view: NSView, inside rect: NSRect, toPath path: String, printInfo: NSPrintInfo) -> NSPrintOperation { fatalError() }
    public var pdfPanel: NSPDFPanel { get { fatalError() } set { fatalError() } }
    public var preferredRenderingQuality: NSPrintOperation.RenderingQuality { get { fatalError() } }
    public var printInfo: NSPrintInfo { get { fatalError() } set { fatalError() } }
    public var printPanel: NSPrintPanel { get { fatalError() } set { fatalError() } }
    public func run() -> Bool { fatalError() }
    public func runModal(for docWindow: NSWindow, delegate: Any?, didRun didRunSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) { fatalError() }
    public var showsPrintPanel: Bool { get { fatalError() } set { fatalError() } }
    public var showsProgressPanel: Bool { get { fatalError() } set { fatalError() } }
    public var view: NSView? { get { fatalError() } }
}

public extension NSPrintOperation.PageOrder {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSPrintOperation.RenderingQuality {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSPrintPanel {
    public var accessoryControllers: [NSViewController] { get { fatalError() } }
    public func addAccessoryController(_ accessoryController: NSViewController & NSPrintPanelAccessorizing) { fatalError() }
    public func beginSheet(using printInfo: NSPrintInfo, on parentWindow: NSWindow) async -> NSPrintPanel.Result { fatalError() }
    public func beginSheet(using printInfo: NSPrintInfo, on parentWindow: NSWindow, completionHandler handler: ((NSPrintPanel.Result) -> Void)?) { fatalError() }
    public func beginSheet(with printInfo: NSPrintInfo, modalFor docWindow: NSWindow, delegate: Any?, didEnd didEndSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) { fatalError() }
    public func defaultButtonTitle() -> String? { fatalError() }
    public var helpAnchor: NSHelpManager.AnchorName? { get { fatalError() } set { fatalError() } }
    public var jobStyleHint: NSPrintPanel.JobStyleHint? { get { fatalError() } set { fatalError() } }
    public var options: NSPrintPanel.Options { get { fatalError() } set { fatalError() } }
    public var printInfo: NSPrintInfo { get { fatalError() } }
    public func removeAccessoryController(_ accessoryController: NSViewController & NSPrintPanelAccessorizing) { fatalError() }
    public func runModal() -> Int { fatalError() }
    public func runModal(with printInfo: NSPrintInfo) -> Int { fatalError() }
    public func setDefaultButtonTitle(_ defaultButtonTitle: String?) { fatalError() }
}

public extension NSPrintPanel.AccessorySummaryKey {
    public static var itemDescription: NSPrintPanel.AccessorySummaryKey { fatalError() }
    public static var itemName: NSPrintPanel.AccessorySummaryKey { fatalError() }
}

public extension NSPrintPanel.JobStyleHint {
    public static var allPresets: NSPrintPanel.JobStyleHint { fatalError() }
    public static var noPresets: NSPrintPanel.JobStyleHint { fatalError() }
    public static var photo: NSPrintPanel.JobStyleHint { fatalError() }
}

public extension NSPrintPanel.Options {
    public static var showsCopies: NSPrintPanel.Options { fatalError() }
    public static var showsOrientation: NSPrintPanel.Options { fatalError() }
    public static var showsPageRange: NSPrintPanel.Options { fatalError() }
    public static var showsPageSetupAccessory: NSPrintPanel.Options { fatalError() }
    public static var showsPaperSize: NSPrintPanel.Options { fatalError() }
    public static var showsPreview: NSPrintPanel.Options { fatalError() }
    public static var showsPrintSelection: NSPrintPanel.Options { fatalError() }
    public static var showsScaling: NSPrintPanel.Options { fatalError() }
}

public extension NSPrintPanel.Result {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSPrinter {
    public var deviceDescription: [NSDeviceDescriptionKey : Any] { get { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init?(name: String) { fatalError() }
    public convenience init?(type: NSPrinter.TypeName) { fatalError() }
    public var languageLevel: Int { get { fatalError() } }
    public var name: String { get { fatalError() } }
    public func pageSize(forPaper paperName: NSPrinter.PaperName) -> NSSize { fatalError() }
    public class var printerNames: [String] { fatalError() }
    public class var printerTypes: [NSPrinter.TypeName] { fatalError() }
    public var type: NSPrinter.TypeName { get { fatalError() } }
}

public extension NSPrinter.TableStatus {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSProgressIndicator {
    public var controlTint: NSControlTint { get { fatalError() } set { fatalError() } }
    public func increment(by delta: Double) { fatalError() }
    public var isBezeled: Bool { get { fatalError() } set { fatalError() } }
    public var observedProgress: Progress? { get { fatalError() } set { fatalError() } }
    public func sizeToFit() { fatalError() }
    public var style: NSProgressIndicator.Style { get { fatalError() } set { fatalError() } }
    public var usesThreadedAnimation: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSProgressIndicator.Style {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSRectAlignment {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSResponder {
    public class func allowedClasses(forRestorableStateKeyPath keyPath: String) -> [AnyClass] { fatalError() }
    public func beginGesture(with event: NSEvent) { fatalError() }
    public func changeMode(with event: NSEvent) { fatalError() }
    public func contextMenuKeyDown(_ event: NSEvent) { fatalError() }
    public func encodeRestorableState(with coder: NSCoder) { fatalError() }
    public func encodeRestorableState(with coder: NSCoder, backgroundQueue queue: OperationQueue) { fatalError() }
    public func endGesture(with event: NSEvent) { fatalError() }
    public func flushBufferedKeyEvents() { fatalError() }
    public func helpRequested(_ eventPtr: NSEvent) { fatalError() }
    public func invalidateRestorableState() { fatalError() }
    public func performTextFinderAction(_ sender: Any?) { fatalError() }
    public func presentError(_ error: any Error) -> Bool { fatalError() }
    public func presentError(_ error: any Error, modalFor window: NSWindow, delegate: Any?, didPresent didPresentSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) { fatalError() }
    public func pressureChange(with event: NSEvent) { fatalError() }
    public func quickLook(with event: NSEvent) { fatalError() }
    public class var restorableStateKeyPaths: [String] { fatalError() }
    public func restoreState(with coder: NSCoder) { fatalError() }
    public func shouldBeTreatedAsInkEvent(_ event: NSEvent) -> Bool { fatalError() }
    public func showContextHelp(_ sender: Any?) { fatalError() }
    public func smartMagnify(with event: NSEvent) { fatalError() }
    public func supplementalTarget(forAction action: Selector, sender: Any?) -> Any? { fatalError() }
    public func swipe(with event: NSEvent) { fatalError() }
    public func tabletPoint(with event: NSEvent) { fatalError() }
    public func tabletProximity(with event: NSEvent) { fatalError() }
    public var touchBar: NSTouchBar? { get { fatalError() } set { fatalError() } }
    public var undoManager: UndoManager? { get { fatalError() } }
    public func updateUserActivityState(_ userActivity: NSUserActivity) { fatalError() }
    public var userActivity: NSUserActivity? { get { fatalError() } set { fatalError() } }
    public func validateProposedFirstResponder(_ responder: NSResponder, for event: NSEvent?) -> Bool { fatalError() }
    public func wantsForwardedScrollEvents(for axis: NSEvent.GestureAxis) -> Bool { fatalError() }
    public func wantsScrollEventsForSwipeTracking(on axis: NSEvent.GestureAxis) -> Bool { fatalError() }
    public func willPresentError(_ error: any Error) -> any Error { fatalError() }
}

public extension NSRotationGestureRecognizer {
    public var rotation: CGFloat { get { fatalError() } set { fatalError() } }
    public var rotationInDegrees: CGFloat { get { fatalError() } set { fatalError() } }
}

public extension NSRuleEditor {
    public func addRow(_ sender: Any?) { fatalError() }
    public var canRemoveAllRows: Bool { get { fatalError() } set { fatalError() } }
    public func criteria(forRow row: Int) -> [Any] { fatalError() }
    public var criteriaKeyPath: String { get { fatalError() } set { fatalError() } }
    public var delegate: (NSRuleEditorDelegate)? { get { fatalError() } set { fatalError() } }
    public func displayValues(forRow row: Int) -> [Any] { fatalError() }
    public var displayValuesKeyPath: String { get { fatalError() } set { fatalError() } }
    public var formattingDictionary: [String : String]? { get { fatalError() } set { fatalError() } }
    public var formattingStringsFilename: String? { get { fatalError() } set { fatalError() } }
    public func insertRow(at rowIndex: Int, with rowType: NSRuleEditor.RowType, asSubrowOfRow parentRow: Int, animate shouldAnimate: Bool) { fatalError() }
    public var isEditable: Bool { get { fatalError() } set { fatalError() } }
    public var nestingMode: NSRuleEditor.NestingMode { get { fatalError() } set { fatalError() } }
    public var numberOfRows: Int { get { fatalError() } }
    public func parentRow(forRow rowIndex: Int) -> Int { fatalError() }
    public var predicate: NSPredicate? { get { fatalError() } }
    public func predicate(forRow row: Int) -> NSPredicate? { fatalError() }
    public func reloadCriteria() { fatalError() }
    public func reloadPredicate() { fatalError() }
    public func removeRow(at rowIndex: Int) { fatalError() }
    public func removeRows(at rowIndexes: IndexSet, includeSubrows: Bool) { fatalError() }
    public func row(forDisplayValue displayValue: Any) -> Int { fatalError() }
    public var rowClass: AnyClass { get { fatalError() } set { fatalError() } }
    public var rowHeight: CGFloat { get { fatalError() } set { fatalError() } }
    public func rowType(forRow rowIndex: Int) -> NSRuleEditor.RowType { fatalError() }
    public var rowTypeKeyPath: String { get { fatalError() } set { fatalError() } }
    public class var rowsDidChangeNotification: NSNotification.Name { fatalError() }
    public func selectRowIndexes(_ indexes: IndexSet, byExtendingSelection extend: Bool) { fatalError() }
    public var selectedRowIndexes: IndexSet { get { fatalError() } }
    public func setCriteria(_ criteria: [Any], andDisplayValues values: [Any], forRowAt rowIndex: Int) { fatalError() }
    public func subrowIndexes(forRow rowIndex: Int) -> IndexSet { fatalError() }
    public var subrowsKeyPath: String { get { fatalError() } set { fatalError() } }
}

public extension NSRuleEditor.NestingMode {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSRuleEditor.PredicatePartKey {
    public static var comparisonModifier: NSRuleEditor.PredicatePartKey { fatalError() }
    public static var compoundType: NSRuleEditor.PredicatePartKey { fatalError() }
    public static var customSelector: NSRuleEditor.PredicatePartKey { fatalError() }
    public static var leftExpression: NSRuleEditor.PredicatePartKey { fatalError() }
    public static var operatorType: NSRuleEditor.PredicatePartKey { fatalError() }
    public static var options: NSRuleEditor.PredicatePartKey { fatalError() }
    public static var rightExpression: NSRuleEditor.PredicatePartKey { fatalError() }
}

public extension NSRuleEditor.RowType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSRulerMarker {
    public func draw(_ rect: NSRect) { fatalError() }
    public var image: NSImage { get { fatalError() } set { fatalError() } }
    public var imageOrigin: NSPoint { get { fatalError() } set { fatalError() } }
    public var imageRectInRuler: NSRect { get { fatalError() } }
    public convenience init(coder: NSCoder) { fatalError() }
    public convenience init(rulerView ruler: NSRulerView, markerLocation location: CGFloat, image: NSImage, imageOrigin: NSPoint) { fatalError() }
    public var isDragging: Bool { get { fatalError() } }
    public var isMovable: Bool { get { fatalError() } set { fatalError() } }
    public var isRemovable: Bool { get { fatalError() } set { fatalError() } }
    public var markerLocation: CGFloat { get { fatalError() } set { fatalError() } }
    public var representedObject: (NSCopying)? { get { fatalError() } set { fatalError() } }
    public var ruler: NSRulerView? { get { fatalError() } }
    public var thicknessRequiredInRuler: CGFloat { get { fatalError() } }
    public func trackMouse(with mouseDownEvent: NSEvent, adding isAdding: Bool) -> Bool { fatalError() }
}

public extension NSRulerView {
    public var accessoryView: NSView? { get { fatalError() } set { fatalError() } }
    public func addMarker(_ marker: NSRulerMarker) { fatalError() }
    public var baselineLocation: CGFloat { get { fatalError() } }
    public var clientView: NSView? { get { fatalError() } set { fatalError() } }
    public func drawHashMarksAndLabels(in rect: NSRect) { fatalError() }
    public func drawMarkers(in rect: NSRect) { fatalError() }
    public func invalidateHashMarks() { fatalError() }
    public var markers: [NSRulerMarker]? { get { fatalError() } set { fatalError() } }
    public var measurementUnits: NSRulerView.UnitName { get { fatalError() } set { fatalError() } }
    public func moveRulerline(fromLocation oldLocation: CGFloat, toLocation newLocation: CGFloat) { fatalError() }
    public var orientation: NSRulerView.Orientation { get { fatalError() } set { fatalError() } }
    public var originOffset: CGFloat { get { fatalError() } set { fatalError() } }
    public class func registerUnit(withName unitName: NSRulerView.UnitName, abbreviation: String, unitToPointsConversionFactor conversionFactor: CGFloat, stepUpCycle: [NSNumber], stepDownCycle: [NSNumber]) { fatalError() }
    public func removeMarker(_ marker: NSRulerMarker) { fatalError() }
    public var requiredThickness: CGFloat { get { fatalError() } }
    public var reservedThicknessForAccessoryView: CGFloat { get { fatalError() } set { fatalError() } }
    public var reservedThicknessForMarkers: CGFloat { get { fatalError() } set { fatalError() } }
    public var ruleThickness: CGFloat { get { fatalError() } set { fatalError() } }
    public var scrollView: NSScrollView? { get { fatalError() } set { fatalError() } }
    public func trackMarker(_ marker: NSRulerMarker, withMouseEvent event: NSEvent) -> Bool { fatalError() }
}

public extension NSRulerView.Orientation {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSRulerView.UnitName {
    public static var centimeters: NSRulerView.UnitName { fatalError() }
    public static var inches: NSRulerView.UnitName { fatalError() }
    public static var picas: NSRulerView.UnitName { fatalError() }
    public static var points: NSRulerView.UnitName { fatalError() }
}

public extension NSRunningApplication {
    public func activate(from application: NSRunningApplication, options: NSApplication.ActivationOptions) -> Bool { fatalError() }
    public class var current: NSRunningApplication { fatalError() }
    public var executableArchitecture: Int { get { fatalError() } }
    public var icon: NSImage? { get { fatalError() } }
    public convenience init?(processIdentifier pid: pid_t) { fatalError() }
    public var launchDate: Date? { get { fatalError() } }
    public var ownsMenuBar: Bool { get { fatalError() } }
    public class func terminateAutomaticallyTerminableApplications() { fatalError() }
}

public extension NSSavePanel {
    public func begin() async -> NSApplication.ModalResponse { fatalError() }
    public func begin(completionHandler handler: @escaping (NSApplication.ModalResponse) -> Void) { fatalError() }
    public func beginSheetModal(for window: NSWindow) async -> NSApplication.ModalResponse { fatalError() }
    public var canSelectHiddenExtension: Bool { get { fatalError() } set { fatalError() } }
    public var currentContentType: UTType? { get { fatalError() } set { fatalError() } }
    public var delegate: (NSOpenSavePanelDelegate)? { get { fatalError() } set { fatalError() } }
    public var identifier: NSUserInterfaceItemIdentifier? { get { fatalError() } set { fatalError() } }
    public var isExpanded: Bool { get { fatalError() } }
    public var nameFieldLabel: String! { get { fatalError() } set { fatalError() } }
    public var prompt: String! { get { fatalError() } set { fatalError() } }
    public var showsContentTypes: Bool { get { fatalError() } set { fatalError() } }
    public var showsTagField: Bool { get { fatalError() } set { fatalError() } }
    public var tagNames: [String]? { get { fatalError() } set { fatalError() } }
    public var treatsFilePackagesAsDirectories: Bool { get { fatalError() } set { fatalError() } }
    public func validateVisibleColumns() { fatalError() }
}

public extension NSScreen {
    public var auxiliaryTopLeftArea: NSRect? { get { fatalError() } }
    public var auxiliaryTopRightArea: NSRect? { get { fatalError() } }
    public func backingAlignedRect(_ rect: NSRect, options: AlignmentOptions) -> NSRect { fatalError() }
    public func canRepresent(_ displayGamut: NSDisplayGamut) -> Bool { fatalError() }
    public var colorSpace: NSColorSpace? { get { fatalError() } }
    public class var colorSpaceDidChangeNotification: NSNotification.Name { fatalError() }
    public func convertRectFromBacking(_ rect: NSRect) -> NSRect { fatalError() }
    public func convertRectToBacking(_ rect: NSRect) -> NSRect { fatalError() }
    public class var deepest: NSScreen? { fatalError() }
    public var depth: NSWindow.Depth { get { fatalError() } }
    public func displayLink(target: Any, selector: Selector) -> CADisplayLink { fatalError() }
    public var displayUpdateGranularity: TimeInterval { get { fatalError() } }
    public var lastDisplayUpdateTimestamp: TimeInterval { get { fatalError() } }
    public class var main: NSScreen? { fatalError() }
    public var maximumExtendedDynamicRangeColorComponentValue: CGFloat { get { fatalError() } }
    public var maximumFramesPerSecond: Int { get { fatalError() } }
    public var maximumPotentialExtendedDynamicRangeColorComponentValue: CGFloat { get { fatalError() } }
    public var maximumReferenceExtendedDynamicRangeColorComponentValue: CGFloat { get { fatalError() } }
    public var maximumRefreshInterval: TimeInterval { get { fatalError() } }
    public var minimumRefreshInterval: TimeInterval { get { fatalError() } }
    public var safeAreaInsets: NSEdgeInsets { get { fatalError() } }
    public class var screensHaveSeparateSpaces: Bool { fatalError() }
    public var supportedWindowDepths: UnsafePointer<NSWindow.Depth> { get { fatalError() } }
}

public extension NSScrollView {
    public func addFloatingSubview(_ view: NSView, for axis: NSEvent.GestureAxis) { fatalError() }
    public var allowsMagnification: Bool { get { fatalError() } set { fatalError() } }
    public var autohidesScrollers: Bool { get { fatalError() } set { fatalError() } }
    public var automaticallyAdjustsContentInsets: Bool { get { fatalError() } set { fatalError() } }
    public var contentInsets: NSEdgeInsets { get { fatalError() } set { fatalError() } }
    public var contentSize: NSSize { get { fatalError() } }
    public class func contentSize(forFrameSize fSize: NSSize, horizontalScrollerClass: AnyClass?, verticalScrollerClass: AnyClass?, borderType type: NSBorderType, controlSize: NSControl.ControlSize, scrollerStyle: NSScroller.Style) -> NSSize { fatalError() }
    public class var didEndLiveMagnifyNotification: NSNotification.Name { fatalError() }
    public class var didEndLiveScrollNotification: NSNotification.Name { fatalError() }
    public class var didLiveScrollNotification: NSNotification.Name { fatalError() }
    public var documentCursor: NSCursor? { get { fatalError() } set { fatalError() } }
    public var documentVisibleRect: NSRect { get { fatalError() } }
    public var findBarPosition: NSScrollView.FindBarPosition { get { fatalError() } set { fatalError() } }
    public func flashScrollers() { fatalError() }
    public class func frameSize(forContentSize cSize: NSSize, horizontalScrollerClass: AnyClass?, verticalScrollerClass: AnyClass?, borderType type: NSBorderType, controlSize: NSControl.ControlSize, scrollerStyle: NSScroller.Style) -> NSSize { fatalError() }
    public var hasHorizontalRuler: Bool { get { fatalError() } set { fatalError() } }
    public var hasVerticalRuler: Bool { get { fatalError() } set { fatalError() } }
    public var horizontalLineScroll: CGFloat { get { fatalError() } set { fatalError() } }
    public var horizontalPageScroll: CGFloat { get { fatalError() } set { fatalError() } }
    public var horizontalRulerView: NSRulerView? { get { fatalError() } set { fatalError() } }
    public var horizontalScrollElasticity: NSScrollView.Elasticity { get { fatalError() } set { fatalError() } }
    public var horizontalScroller: NSScroller? { get { fatalError() } set { fatalError() } }
    public var lineScroll: CGFloat { get { fatalError() } set { fatalError() } }
    public var magnification: CGFloat { get { fatalError() } set { fatalError() } }
    public var maxMagnification: CGFloat { get { fatalError() } set { fatalError() } }
    public var minMagnification: CGFloat { get { fatalError() } set { fatalError() } }
    public var pageScroll: CGFloat { get { fatalError() } set { fatalError() } }
    public class var rulerViewClass: AnyClass! { fatalError() }
    public var rulersVisible: Bool { get { fatalError() } set { fatalError() } }
    public var scrollerInsets: NSEdgeInsets { get { fatalError() } set { fatalError() } }
    public var scrollerKnobStyle: NSScroller.KnobStyle { get { fatalError() } set { fatalError() } }
    public var scrollerStyle: NSScroller.Style { get { fatalError() } set { fatalError() } }
    public var scrollsDynamically: Bool { get { fatalError() } set { fatalError() } }
    public func setMagnification(_ magnification: CGFloat, centeredAt point: NSPoint) { fatalError() }
    public func tile() { fatalError() }
    public var usesPredominantAxisScrolling: Bool { get { fatalError() } set { fatalError() } }
    public var verticalLineScroll: CGFloat { get { fatalError() } set { fatalError() } }
    public var verticalPageScroll: CGFloat { get { fatalError() } set { fatalError() } }
    public var verticalRulerView: NSRulerView? { get { fatalError() } set { fatalError() } }
    public var verticalScrollElasticity: NSScrollView.Elasticity { get { fatalError() } set { fatalError() } }
    public var verticalScroller: NSScroller? { get { fatalError() } set { fatalError() } }
    public class var willStartLiveMagnifyNotification: NSNotification.Name { fatalError() }
    public class var willStartLiveScrollNotification: NSNotification.Name { fatalError() }
}

public extension NSScrollView.Elasticity {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSScrollView.FindBarPosition {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSScroller {
    public var arrowsPosition: NSScroller.ArrowPosition { get { fatalError() } set { fatalError() } }
    public func checkSpaceForParts() { fatalError() }
    public var controlTint: NSControlTint { get { fatalError() } set { fatalError() } }
    public func drawArrow(_ whichArrow: NSScroller.Arrow, highlight flag: Bool) { fatalError() }
    public func drawKnob() { fatalError() }
    public func drawKnobSlot(in slotRect: NSRect, highlight flag: Bool) { fatalError() }
    public func highlight(_ flag: Bool) { fatalError() }
    public var hitPart: NSScroller.Part { get { fatalError() } }
    public class var isCompatibleWithOverlayScrollers: Bool { fatalError() }
    public var knobProportion: CGFloat { get { fatalError() } set { fatalError() } }
    public var knobStyle: NSScroller.KnobStyle { get { fatalError() } set { fatalError() } }
    public class var preferredScrollerStyle: NSScroller.Style { fatalError() }
    public class var preferredScrollerStyleDidChangeNotification: NSNotification.Name { fatalError() }
    public func rect(for partCode: NSScroller.Part) -> NSRect { fatalError() }
    public var scrollerStyle: NSScroller.Style { get { fatalError() } set { fatalError() } }
    public class func scrollerWidth(for controlSize: NSControl.ControlSize, scrollerStyle: NSScroller.Style) -> CGFloat { fatalError() }
    public func testPart(_ point: NSPoint) -> NSScroller.Part { fatalError() }
    public func trackKnob(with event: NSEvent) { fatalError() }
    public func trackScrollButtons(with event: NSEvent) { fatalError() }
    public var usableParts: NSScroller.UsableParts { get { fatalError() } }
}

public extension NSScroller.Arrow {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSScroller.ArrowPosition {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
    public static var scrollerArrowsDefaultSetting: NSScroller.ArrowPosition { fatalError() }
}

public extension NSScroller.KnobStyle {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSScroller.Part {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSScroller.Style {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSScroller.UsableParts {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSScrubber {
    public var backgroundView: NSView? { get { fatalError() } set { fatalError() } }
    public var dataSource: (NSScrubberDataSource)? { get { fatalError() } set { fatalError() } }
    public var delegate: (NSScrubberDelegate)? { get { fatalError() } set { fatalError() } }
    public var floatsSelectionViews: Bool { get { fatalError() } set { fatalError() } }
    public var highlightedIndex: Int { get { fatalError() } }
    public func insertItems(at indexes: IndexSet) { fatalError() }
    public var isContinuous: Bool { get { fatalError() } set { fatalError() } }
    public var itemAlignment: NSScrubber.Alignment { get { fatalError() } set { fatalError() } }
    public func itemViewForItem(at index: Int) -> NSScrubberItemView? { fatalError() }
    public func makeItem(withIdentifier itemIdentifier: NSUserInterfaceItemIdentifier, owner: Any?) -> NSScrubberItemView? { fatalError() }
    public var mode: NSScrubber.Mode { get { fatalError() } set { fatalError() } }
    public func moveItem(at oldIndex: Int, to newIndex: Int) { fatalError() }
    public var numberOfItems: Int { get { fatalError() } }
    public func performSequentialBatchUpdates(_ updateBlock: () -> Void) { fatalError() }
    public func register(_ nib: NSNib?, forItemIdentifier itemIdentifier: NSUserInterfaceItemIdentifier) { fatalError() }
    public func reloadData() { fatalError() }
    public func reloadItems(at indexes: IndexSet) { fatalError() }
    public func removeItems(at indexes: IndexSet) { fatalError() }
    public func scrollItem(at index: Int, to alignment: NSScrubber.Alignment) { fatalError() }
    public var scrubberLayout: NSScrubberLayout { get { fatalError() } set { fatalError() } }
    public var selectedIndex: Int { get { fatalError() } set { fatalError() } }
    public var selectionBackgroundStyle: NSScrubberSelectionStyle? { get { fatalError() } set { fatalError() } }
    public var selectionOverlayStyle: NSScrubberSelectionStyle? { get { fatalError() } set { fatalError() } }
    public var showsAdditionalContentIndicators: Bool { get { fatalError() } set { fatalError() } }
    public var showsArrowButtons: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSScrubber.Alignment {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSScrubber.Mode {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSScrubberArrangedView {
    public func apply(_ layoutAttributes: NSScrubberLayoutAttributes) { fatalError() }
    public var isHighlighted: Bool { get { fatalError() } set { fatalError() } }
    public var isSelected: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSScrubberFlowLayout {
    public func invalidateLayoutForItems(at invalidItemIndexes: IndexSet) { fatalError() }
    public var itemSize: NSSize { get { fatalError() } set { fatalError() } }
    public var itemSpacing: CGFloat { get { fatalError() } set { fatalError() } }
}

public extension NSScrubberImageItemView {
    public var image: NSImage { get { fatalError() } set { fatalError() } }
    public var imageAlignment: NSImageAlignment { get { fatalError() } set { fatalError() } }
    public var imageView: NSImageView { get { fatalError() } }
}

public extension NSScrubberLayout {
    public var automaticallyMirrorsInRightToLeftLayout: Bool { get { fatalError() } }
    public convenience init(coder: NSCoder) { fatalError() }
    public func invalidateLayout() { fatalError() }
    public class var layoutAttributesClass: AnyClass { fatalError() }
    public func layoutAttributesForItem(at index: Int) -> NSScrubberLayoutAttributes? { fatalError() }
    public func layoutAttributesForItems(in rect: NSRect) -> Set<NSScrubberLayoutAttributes> { fatalError() }
    public func prepare() { fatalError() }
    public var scrubber: NSScrubber? { get { fatalError() } }
    public var scrubberContentSize: NSSize { get { fatalError() } }
    public func shouldInvalidateLayoutForChange(fromVisibleRect: NSRect, toVisibleRect: NSRect) -> Bool { fatalError() }
    public var shouldInvalidateLayoutForHighlightChange: Bool { get { fatalError() } }
    public var shouldInvalidateLayoutForSelectionChange: Bool { get { fatalError() } }
    public var visibleRect: NSRect { get { fatalError() } }
}

public extension NSScrubberLayoutAttributes {
    public var alpha: CGFloat { get { fatalError() } set { fatalError() } }
    public var frame: NSRect { get { fatalError() } set { fatalError() } }
    public convenience init(forItemAt index: Int) { fatalError() }
    public convenience init(forItemAtIndex index: Int) { fatalError() }
    public var itemIndex: Int { get { fatalError() } set { fatalError() } }
}

public extension NSScrubberProportionalLayout {
    public convenience init(numberOfVisibleItems: Int) { fatalError() }
    public var numberOfVisibleItems: Int { get { fatalError() } set { fatalError() } }
}

public extension NSScrubberSelectionStyle {
    public convenience init(coder: NSCoder) { fatalError() }
    public func makeSelectionView() -> NSScrubberSelectionView? { fatalError() }
    public class var outlineOverlay: NSScrubberSelectionStyle { fatalError() }
    public class var roundedBackground: NSScrubberSelectionStyle { fatalError() }
}

public extension NSScrubberTextItemView {
    public var textField: NSTextField { get { fatalError() } }
    public var title: String { get { fatalError() } set { fatalError() } }
}

public extension NSSearchField {
    public var cancelButtonBounds: NSRect { get { fatalError() } }
    public var centersPlaceholder: Bool { get { fatalError() } set { fatalError() } }
    public class var clearRecentsMenuItemTag: Int { fatalError() }
    public var maximumRecents: Int { get { fatalError() } set { fatalError() } }
    public class var noRecentsMenuItemTag: Int { fatalError() }
    public var recentSearches: [String] { get { fatalError() } set { fatalError() } }
    public var recentsAutosaveName: NSSearchField.RecentsAutosaveName? { get { fatalError() } set { fatalError() } }
    public class var recentsMenuItemTag: Int { fatalError() }
    public class var recentsTitleMenuItemTag: Int { fatalError() }
    public func rectForCancelButton(whenCentered isCentered: Bool) -> NSRect { fatalError() }
    public func rectForSearchButton(whenCentered isCentered: Bool) -> NSRect { fatalError() }
    public func rectForSearchText(whenCentered isCentered: Bool) -> NSRect { fatalError() }
    public var searchButtonBounds: NSRect { get { fatalError() } }
    public var searchMenuTemplate: NSMenu? { get { fatalError() } set { fatalError() } }
    public var searchTextBounds: NSRect { get { fatalError() } }
    public var sendsSearchStringImmediately: Bool { get { fatalError() } set { fatalError() } }
    public var sendsWholeSearchString: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSSearchFieldCell {
    public var cancelButtonCell: NSButtonCell? { get { fatalError() } set { fatalError() } }
    public func cancelButtonRect(forBounds rect: NSRect) -> NSRect { fatalError() }
    public var maximumRecents: Int { get { fatalError() } set { fatalError() } }
    public var recentSearches: [String]! { get { fatalError() } set { fatalError() } }
    public var recentsAutosaveName: NSSearchField.RecentsAutosaveName? { get { fatalError() } set { fatalError() } }
    public func resetCancelButtonCell() { fatalError() }
    public func resetSearchButtonCell() { fatalError() }
    public var searchButtonCell: NSButtonCell? { get { fatalError() } set { fatalError() } }
    public func searchButtonRect(forBounds rect: NSRect) -> NSRect { fatalError() }
    public var searchMenuTemplate: NSMenu? { get { fatalError() } set { fatalError() } }
    public func searchTextRect(forBounds rect: NSRect) -> NSRect { fatalError() }
    public var sendsSearchStringImmediately: Bool { get { fatalError() } set { fatalError() } }
    public var sendsWholeSearchString: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSSearchToolbarItem {
    public func beginSearchInteraction() { fatalError() }
    public func endSearchInteraction() { fatalError() }
    public var preferredWidthForSearchField: CGFloat { get { fatalError() } set { fatalError() } }
    public var resignsFirstResponderWithCancel: Bool { get { fatalError() } set { fatalError() } }
    public var searchField: NSSearchField { get { fatalError() } set { fatalError() } }
}

public extension NSSecureTextFieldCell {
    public var echosBullets: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSSegmentedCell {
    public func drawSegment(_ segment: Int, inFrame frame: NSRect, with controlView: NSView) { fatalError() }
    public func imageScaling(forSegment segment: Int) -> NSImageScaling { fatalError() }
    public func isSelected(forSegment segment: Int) -> Bool { fatalError() }
    public func label(forSegment segment: Int) -> String? { fatalError() }
    public func makeNextSegmentKey() { fatalError() }
    public func makePreviousSegmentKey() { fatalError() }
    public var segmentCount: Int { get { fatalError() } set { fatalError() } }
    public var segmentStyle: NSSegmentedControl.Style { get { fatalError() } set { fatalError() } }
    public func selectSegment(withTag tag: Int) -> Bool { fatalError() }
    public var selectedSegment: Int { get { fatalError() } set { fatalError() } }
    public func setEnabled(_ enabled: Bool, forSegment segment: Int) { fatalError() }
    public func setImage(_ image: NSImage?, forSegment segment: Int) { fatalError() }
    public func setImageScaling(_ scaling: NSImageScaling, forSegment segment: Int) { fatalError() }
    public func setLabel(_ label: String, forSegment segment: Int) { fatalError() }
    public func setMenu(_ menu: NSMenu?, forSegment segment: Int) { fatalError() }
    public func setSelected(_ selected: Bool, forSegment segment: Int) { fatalError() }
    public func setTag(_ tag: Int, forSegment segment: Int) { fatalError() }
    public func setToolTip(_ toolTip: String?, forSegment segment: Int) { fatalError() }
    public func setWidth(_ width: CGFloat, forSegment segment: Int) { fatalError() }
    public func toolTip(forSegment segment: Int) -> String? { fatalError() }
    public var trackingMode: NSSegmentedControl.SwitchTracking { get { fatalError() } set { fatalError() } }
    public func width(forSegment segment: Int) -> CGFloat { fatalError() }
}

public extension NSSegmentedControl {
    public var activeCompressionOptions: NSUserInterfaceCompressionOptions { get { fatalError() } }
    public func compress(withPrioritizedCompressionOptions prioritizedOptions: [NSUserInterfaceCompressionOptions]) { fatalError() }
    public var doubleValueForSelectedSegment: Double { get { fatalError() } }
    public func image(forSegment segment: Int) -> NSImage? { fatalError() }
    public func imageScaling(forSegment segment: Int) -> NSImageScaling { fatalError() }
    public var indexOfSelectedItem: Int { get { fatalError() } }
    public func isSelected(forSegment segment: Int) -> Bool { fatalError() }
    public var isSpringLoaded: Bool { get { fatalError() } set { fatalError() } }
    public func label(forSegment segment: Int) -> String? { fatalError() }
    public func minimumSize(withPrioritizedCompressionOptions prioritizedOptions: [NSUserInterfaceCompressionOptions]) -> NSSize { fatalError() }
    public var segmentCount: Int { get { fatalError() } set { fatalError() } }
    public var segmentDistribution: NSSegmentedControl.Distribution { get { fatalError() } set { fatalError() } }
    public var segmentStyle: NSSegmentedControl.Style { get { fatalError() } set { fatalError() } }
    public func selectSegment(withTag tag: Int) -> Bool { fatalError() }
    public var selectedSegment: Int { get { fatalError() } set { fatalError() } }
    public var selectedSegmentBezelColor: NSColor? { get { fatalError() } set { fatalError() } }
    public func setImage(_ image: NSImage?, forSegment segment: Int) { fatalError() }
    public func setImageScaling(_ scaling: NSImageScaling, forSegment segment: Int) { fatalError() }
    public func setLabel(_ label: String, forSegment segment: Int) { fatalError() }
    public func setMenu(_ menu: NSMenu?, forSegment segment: Int) { fatalError() }
    public func setSelected(_ selected: Bool, forSegment segment: Int) { fatalError() }
    public func setShowsMenuIndicator(_ showsMenuIndicator: Bool, forSegment segment: Int) { fatalError() }
    public func setWidth(_ width: CGFloat, forSegment segment: Int) { fatalError() }
    public func showsMenuIndicator(forSegment segment: Int) -> Bool { fatalError() }
    public var trackingMode: NSSegmentedControl.SwitchTracking { get { fatalError() } set { fatalError() } }
    public func width(forSegment segment: Int) -> CGFloat { fatalError() }
}

public extension NSSegmentedControl.Distribution {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSSegmentedControl.Style {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSSegmentedControl.SwitchTracking {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSSelectionAffinity {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSSelectionGranularity {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSShadow {
    public convenience init?(coder: NSCoder) { fatalError() }
    public func set() { fatalError() }
    public var shadowBlurRadius: CGFloat { get { fatalError() } set { fatalError() } }
    public var shadowColor: NSColor? { get { fatalError() } set { fatalError() } }
    public var shadowOffset: NSSize { get { fatalError() } set { fatalError() } }
}

public extension NSSharingCollaborationMode {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

nonisolated(unsafe) private var _dwSharingMeta: [UInt: (title: String, handler: (() -> Void)?)] = [:]
private func _dwSharingKey(_ s: NSSharingService) -> UInt {
    UInt(bitPattern: UnsafeRawPointer(Unmanaged.passUnretained(s).toOpaque()))
}

public extension NSSharingService {
    public var accountName: String? { get { nil } }
    public var alternateImage: NSImage? { get { nil } }
    public var attachmentFileURLs: [URL]? { get { nil } }
    public func canPerform(withItems items: [Any]?) -> Bool { return true }
    public var delegate: (NSSharingServiceDelegate)? { get { nil } set { } }
    public var image: NSImage { get { NSImage() } }
    public convenience init?(named serviceName: NSSharingService.Name) {
        self.init()
        _dwSharingMeta[_dwSharingKey(self)] = (serviceName.rawValue, nil)
    }
    public convenience init(title: String, image: NSImage, alternateImage: NSImage?, handler block: @escaping () -> Void) {
        self.init()
        _dwSharingMeta[_dwSharingKey(self)] = (title, block)
    }
    public var menuItemTitle: String { get { _dwSharingMeta[_dwSharingKey(self)]?.title ?? "" } set { _dwSharingMeta[_dwSharingKey(self)]?.title = newValue } }
    public var messageBody: String? { get { nil } }
    public func perform(withItems items: [Any]) {
        if let h = _dwSharingMeta[_dwSharingKey(self)]?.handler { h() }
    }
    public var permanentLink: URL? { get { nil } }
    public var recipients: [String]? { get { nil } set { } }
    public class func sharingServices(forItems items: [Any]) -> [NSSharingService] { return [] }
    public var subject: String? { get { nil } set { } }
    public var title: String { get { _dwSharingMeta[_dwSharingKey(self)]?.title ?? "" } }
}

public extension NSSharingService.CloudKitOptions {
    public static var allowPrivate: NSSharingService.CloudKitOptions { fatalError() }
    public static var allowPublic: NSSharingService.CloudKitOptions { fatalError() }
    public static var allowReadOnly: NSSharingService.CloudKitOptions { fatalError() }
    public static var allowReadWrite: NSSharingService.CloudKitOptions { fatalError() }
    public static var standard: NSSharingService.CloudKitOptions { fatalError() }
}

public extension NSSharingService.Name {
    public static var addToAperture: NSSharingService.Name { NSSharingService.Name("com.apple.share.Aperture.add") }
    public static var addToIPhoto: NSSharingService.Name { NSSharingService.Name("com.apple.share.iPhoto.add") }
    public static var addToSafariReadingList: NSSharingService.Name { NSSharingService.Name("com.apple.share.Safari.ReadingList") }
    public static var cloudSharing: NSSharingService.Name { NSSharingService.Name("com.apple.CloudSharing") }
    public static var composeEmail: NSSharingService.Name { NSSharingService.Name("com.apple.share.Mail.compose") }
    public static var composeMessage: NSSharingService.Name { NSSharingService.Name("com.apple.share.Messages.compose") }
    public static var postImageOnFlickr: NSSharingService.Name { NSSharingService.Name("com.apple.share.Flickr.post") }
    public static var postOnFacebook: NSSharingService.Name { NSSharingService.Name("com.apple.share.Facebook.post") }
    public static var postOnLinkedIn: NSSharingService.Name { NSSharingService.Name("com.apple.share.LinkedIn.post") }
    public static var postOnSinaWeibo: NSSharingService.Name { NSSharingService.Name("com.apple.share.SinaWeibo.post") }
    public static var postOnTencentWeibo: NSSharingService.Name { NSSharingService.Name("com.apple.share.TencentWeibo.post") }
    public static var postOnTwitter: NSSharingService.Name { NSSharingService.Name("com.apple.share.Twitter.post") }
    public static var postVideoOnTudou: NSSharingService.Name { NSSharingService.Name("com.apple.share.Tudou.video") }
    public static var postVideoOnVimeo: NSSharingService.Name { NSSharingService.Name("com.apple.share.Vimeo.post") }
    public static var postVideoOnYouku: NSSharingService.Name { NSSharingService.Name("com.apple.share.Youku.video") }
    public static var sendViaAirDrop: NSSharingService.Name { NSSharingService.Name("com.apple.share.AirDrop.send") }
    public static var useAsDesktopPicture: NSSharingService.Name { NSSharingService.Name("com.apple.share.DesktopPicture") }
    public static var useAsFacebookProfileImage: NSSharingService.Name { NSSharingService.Name("com.apple.share.Facebook.setProfileImage") }
    public static var useAsLinkedInProfileImage: NSSharingService.Name { NSSharingService.Name("com.apple.share.LinkedIn.setProfileImage") }
    public static var useAsTwitterProfileImage: NSSharingService.Name { NSSharingService.Name("com.apple.share.Twitter.setProfileImage") }
}

public extension NSSharingService.SharingContentScope {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSSharingServicePicker {
    public func close() { fatalError() }
    public var delegate: (NSSharingServicePickerDelegate)? { get { fatalError() } set { fatalError() } }
    public convenience init(items: [Any]) { fatalError() }
    public func show(relativeTo rect: NSRect, of view: NSView, preferredEdge: NSRectEdge) { fatalError() }
    public var standardShareMenuItem: NSMenuItem { get { fatalError() } }
}

public extension NSSharingServicePicker.CollaborationModeRestriction {
    public var alertDismissButtonTitle: String? { get { fatalError() } }
    public var alertMessage: String? { get { fatalError() } }
    public var alertRecoverySuggestionButtonLaunchURL: URL? { get { fatalError() } }
    public var alertRecoverySuggestionButtonTitle: String? { get { fatalError() } }
    public var alertTitle: String? { get { fatalError() } }
    public var disabledMode: NSSharingCollaborationMode { get { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(disabledMode: NSSharingCollaborationMode) { fatalError() }
    public convenience init(disabledMode: NSSharingCollaborationMode, alertTitle: String, alertMessage: String) { fatalError() }
    public convenience init(disabledMode: NSSharingCollaborationMode, alertTitle: String, alertMessage: String, alertDismissButtonTitle: String) { fatalError() }
    public convenience init(disabledMode: NSSharingCollaborationMode, alertTitle: String, alertMessage: String, alertDismissButtonTitle: String, alertRecoverySuggestionButtonTitle: String, alertRecoverySuggestionButtonLaunch alertRecoverySuggestionButtonLaunchURL: URL) { fatalError() }
    public convenience init(disabledMode: NSSharingCollaborationMode, alertTitle: String, alertMessage: String, alertDismissButtonTitle: String, alertRecoverySuggestionButtonTitle: String, alertRecoverySuggestionButtonLaunchURL: URL) { fatalError() }
}

public extension NSSharingServicePickerToolbarItem {
    public var delegate: (NSSharingServicePickerToolbarItemDelegate)? { get { fatalError() } set { fatalError() } }
}

public extension NSSharingServicePickerTouchBarItem {
    public var buttonImage: NSImage? { get { fatalError() } set { fatalError() } }
    public var buttonTitle: String { get { fatalError() } set { fatalError() } }
    public var delegate: (NSSharingServicePickerTouchBarItemDelegate)? { get { fatalError() } set { fatalError() } }
    public var isEnabled: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSSlider {
    public var altIncrementValue: Double { get { fatalError() } set { fatalError() } }
    public func closestTickMarkValue(toValue value: Double) -> Double { fatalError() }
    public func indexOfTickMark(at point: NSPoint) -> Int { fatalError() }
    public var knobThickness: CGFloat { get { fatalError() } }
    public func rectOfTickMark(at index: Int) -> NSRect { fatalError() }
    public var sliderType: NSSlider.SliderType { get { fatalError() } set { fatalError() } }
    public var tickMarkPosition: NSSlider.TickMarkPosition { get { fatalError() } set { fatalError() } }
    public func tickMarkValue(at index: Int) -> Double { fatalError() }
    public var trackFillColor: NSColor? { get { fatalError() } set { fatalError() } }
    public var vertical: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSSlider.SliderType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSSlider.TickMarkPosition {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
    public static var leading: NSSlider.TickMarkPosition { fatalError() }
    public static var trailing: NSSlider.TickMarkPosition { fatalError() }
}

public extension NSSliderAccessory {
    public var behavior: NSSliderAccessoryBehavior { get { fatalError() } set { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(image: NSImage) { fatalError() }
    public var isEnabled: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSSliderAccessory.Width {
    public static var `default`: NSSliderAccessory.Width { fatalError() }
    public static var wide: NSSliderAccessory.Width { fatalError() }
}

public extension NSSliderAccessoryBehavior {
    public class var automatic: NSSliderAccessoryBehavior { fatalError() }
    public func handleAction(_ sender: NSSliderAccessory) { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(handler: @escaping (NSSliderAccessory) -> Void) { fatalError() }
    public convenience init(target: Any?, action: Selector) { fatalError() }
    public class var valueReset: NSSliderAccessoryBehavior { fatalError() }
    public class var valueStep: NSSliderAccessoryBehavior { fatalError() }
}

public extension NSSliderCell {
    public var allowsTickMarkValuesOnly: Bool { get { fatalError() } set { fatalError() } }
    public var altIncrementValue: Double { get { fatalError() } set { fatalError() } }
    public func barRect(flipped: Bool) -> NSRect { fatalError() }
    public func closestTickMarkValue(toValue value: Double) -> Double { fatalError() }
    public func drawBar(inside rect: NSRect, flipped: Bool) { fatalError() }
    public func drawKnob() { fatalError() }
    public func drawKnob(_ knobRect: NSRect) { fatalError() }
    public func drawTickMarks() { fatalError() }
    public func indexOfTickMark(at point: NSPoint) -> Int { fatalError() }
    public var isVertical: Bool { get { fatalError() } set { fatalError() } }
    public func knobRect(flipped: Bool) -> NSRect { fatalError() }
    public var knobThickness: CGFloat { get { fatalError() } }
    public var maxValue: Double { get { fatalError() } set { fatalError() } }
    public var minValue: Double { get { fatalError() } set { fatalError() } }
    public var numberOfTickMarks: Int { get { fatalError() } set { fatalError() } }
    public func rectOfTickMark(at index: Int) -> NSRect { fatalError() }
    public var sliderType: NSSlider.SliderType { get { fatalError() } set { fatalError() } }
    public var tickMarkPosition: NSSlider.TickMarkPosition { get { fatalError() } set { fatalError() } }
    public func tickMarkValue(at index: Int) -> Double { fatalError() }
    public var trackRect: NSRect { get { fatalError() } }
    public var vertical: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSSliderTouchBarItem {
    public var action: Selector? { get { fatalError() } set { fatalError() } }
    public var doubleValue: Double { get { fatalError() } set { fatalError() } }
    public var label: String? { get { fatalError() } set { fatalError() } }
    public var maximumSliderWidth: CGFloat { get { fatalError() } set { fatalError() } }
    public var maximumValueAccessory: NSSliderAccessory? { get { fatalError() } set { fatalError() } }
    public var minimumSliderWidth: CGFloat { get { fatalError() } set { fatalError() } }
    public var minimumValueAccessory: NSSliderAccessory? { get { fatalError() } set { fatalError() } }
    public var slider: NSSlider { get { fatalError() } set { fatalError() } }
    public var target: AnyObject? { get { fatalError() } set { fatalError() } }
    public var valueAccessoryWidth: NSSliderAccessory.Width { get { fatalError() } set { fatalError() } }
}

public extension NSSound {
    public static func beep() { fatalError() }
    public class func canInit(with pasteboard: NSPasteboard) -> Bool { fatalError() }
    public var currentTime: TimeInterval { get { fatalError() } set { fatalError() } }
    public var delegate: (NSSoundDelegate)? { get { fatalError() } set { fatalError() } }
    public var duration: TimeInterval { get { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init?(contentsOf url: URL, byReference byRef: Bool) { fatalError() }
    public convenience init?(contentsOfFile path: String, byReference byRef: Bool) { fatalError() }
    public convenience init?(contentsOfURL url: URL, byReference byRef: Bool) { fatalError() }
    public convenience init?(data: Data) { fatalError() }
    public convenience init?(named name: NSSound.Name) { fatalError() }
    public convenience init?(pasteboard: NSPasteboard) { fatalError() }
    public convenience init?(pasteboardPropertyList propertyList: Any, ofType type: NSPasteboard.PasteboardType) { fatalError() }
    public var isPlaying: Bool { get { fatalError() } }
    public var loops: Bool { get { fatalError() } set { fatalError() } }
    public var name: NSSound.Name? { get { fatalError() } }
    public func pause() -> Bool { fatalError() }
    public func play() -> Bool { fatalError() }
    public var playbackDeviceIdentifier: NSSound.PlaybackDeviceIdentifier? { get { fatalError() } set { fatalError() } }
    public func resume() -> Bool { fatalError() }
    public func setName(_ string: NSSound.Name?) -> Bool { fatalError() }
    public class var soundUnfilteredTypes: [String] { fatalError() }
    public func stop() -> Bool { fatalError() }
    public static var transferRepresentation: TransferRepresentation { fatalError() }
    public var volume: Float { get { fatalError() } set { fatalError() } }
    public func write(to pasteboard: NSPasteboard) { fatalError() }
}

public extension NSSpeechRecognizer {
    public var blocksOtherRecognizers: Bool { get { fatalError() } set { fatalError() } }
    public var commands: [String]? { get { fatalError() } set { fatalError() } }
    public var delegate: (NSSpeechRecognizerDelegate)? { get { fatalError() } set { fatalError() } }
    public var displayedCommandsTitle: String? { get { fatalError() } set { fatalError() } }
    public var listensInForegroundOnly: Bool { get { fatalError() } set { fatalError() } }
    public func startListening() { fatalError() }
    public func stopListening() { fatalError() }
}

public extension NSSpeechSynthesizer {
    public func addSpeechDictionary(_ speechDictionary: [NSSpeechSynthesizer.DictionaryKey : Any]) { fatalError() }
    public class func attributes(forVoice voice: NSSpeechSynthesizer.VoiceName) -> [NSSpeechSynthesizer.VoiceAttributeKey : Any] { fatalError() }
    public class var availableVoices: [NSSpeechSynthesizer.VoiceName] { fatalError() }
    public func continueSpeaking() { fatalError() }
    public class var defaultVoice: NSSpeechSynthesizer.VoiceName { fatalError() }
    public var delegate: (NSSpeechSynthesizerDelegate)? { get { fatalError() } set { fatalError() } }
    public convenience init?(voice: NSSpeechSynthesizer.VoiceName?) { fatalError() }
    public class var isAnyApplicationSpeaking: Bool { fatalError() }
    public var isSpeaking: Bool { get { fatalError() } }
    public func object(forProperty property: NSSpeechSynthesizer.SpeechPropertyKey) throws -> Any { fatalError() }
    public func pauseSpeaking(at boundary: NSSpeechSynthesizer.Boundary) { fatalError() }
    public func phonemes(from text: String) -> String { fatalError() }
    public var rate: Float { get { fatalError() } set { fatalError() } }
    public func setObject(_ object: Any?, forProperty property: NSSpeechSynthesizer.SpeechPropertyKey) throws { fatalError() }
    public func setVoice(_ voice: NSSpeechSynthesizer.VoiceName?) -> Bool { fatalError() }
    public func startSpeaking(_ string: String) -> Bool { fatalError() }
    public func startSpeaking(_ string: String, to url: URL) -> Bool { fatalError() }
    public func stopSpeaking() { fatalError() }
    public func stopSpeaking(at boundary: NSSpeechSynthesizer.Boundary) { fatalError() }
    public var usesFeedbackWindow: Bool { get { fatalError() } set { fatalError() } }
    public func voice() -> NSSpeechSynthesizer.VoiceName? { fatalError() }
    public var volume: Float { get { fatalError() } set { fatalError() } }
}

public extension NSSpeechSynthesizer.Boundary {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSSpeechSynthesizer.DictionaryKey {
    public static var abbreviations: NSSpeechSynthesizer.DictionaryKey { fatalError() }
    public static var entryPhonemes: NSSpeechSynthesizer.DictionaryKey { fatalError() }
    public static var entrySpelling: NSSpeechSynthesizer.DictionaryKey { fatalError() }
    public static var localeIdentifier: NSSpeechSynthesizer.DictionaryKey { fatalError() }
    public static var modificationDate: NSSpeechSynthesizer.DictionaryKey { fatalError() }
    public static var pronunciations: NSSpeechSynthesizer.DictionaryKey { fatalError() }
}

public extension NSSpeechSynthesizer.SpeechPropertyKey {
    public static var characterMode: NSSpeechSynthesizer.SpeechPropertyKey { fatalError() }
    public static var commandDelimiter: NSSpeechSynthesizer.SpeechPropertyKey { fatalError() }
    public static var currentVoice: NSSpeechSynthesizer.SpeechPropertyKey { fatalError() }
    public static var errors: NSSpeechSynthesizer.SpeechPropertyKey { fatalError() }
    public static var inputMode: NSSpeechSynthesizer.SpeechPropertyKey { fatalError() }
    public static var numberMode: NSSpeechSynthesizer.SpeechPropertyKey { fatalError() }
    public static var outputToFileURL: NSSpeechSynthesizer.SpeechPropertyKey { fatalError() }
    public static var phonemeSymbols: NSSpeechSynthesizer.SpeechPropertyKey { fatalError() }
    public static var pitchBase: NSSpeechSynthesizer.SpeechPropertyKey { fatalError() }
    public static var pitchMod: NSSpeechSynthesizer.SpeechPropertyKey { fatalError() }
    public static var rate: NSSpeechSynthesizer.SpeechPropertyKey { fatalError() }
    public static var recentSync: NSSpeechSynthesizer.SpeechPropertyKey { fatalError() }
    public static var reset: NSSpeechSynthesizer.SpeechPropertyKey { fatalError() }
    public static var status: NSSpeechSynthesizer.SpeechPropertyKey { fatalError() }
    public static var synthesizerInfo: NSSpeechSynthesizer.SpeechPropertyKey { fatalError() }
    public static var volume: NSSpeechSynthesizer.SpeechPropertyKey { fatalError() }
}

public extension NSSpeechSynthesizer.SpeechPropertyKey.CommandDelimiterKey {
    public static var prefix: NSSpeechSynthesizer.SpeechPropertyKey.CommandDelimiterKey { fatalError() }
    public static var suffix: NSSpeechSynthesizer.SpeechPropertyKey.CommandDelimiterKey { fatalError() }
}

public extension NSSpeechSynthesizer.SpeechPropertyKey.ErrorKey {
    public static var count: NSSpeechSynthesizer.SpeechPropertyKey.ErrorKey { fatalError() }
    public static var newestCharacterOffset: NSSpeechSynthesizer.SpeechPropertyKey.ErrorKey { fatalError() }
    public static var newestCode: NSSpeechSynthesizer.SpeechPropertyKey.ErrorKey { fatalError() }
    public static var oldestCharacterOffset: NSSpeechSynthesizer.SpeechPropertyKey.ErrorKey { fatalError() }
    public static var oldestCode: NSSpeechSynthesizer.SpeechPropertyKey.ErrorKey { fatalError() }
}

public extension NSSpeechSynthesizer.SpeechPropertyKey.Mode {
    public static var literal: NSSpeechSynthesizer.SpeechPropertyKey.Mode { fatalError() }
    public static var normal: NSSpeechSynthesizer.SpeechPropertyKey.Mode { fatalError() }
    public static var phoneme: NSSpeechSynthesizer.SpeechPropertyKey.Mode { fatalError() }
    public static var text: NSSpeechSynthesizer.SpeechPropertyKey.Mode { fatalError() }
}

public extension NSSpeechSynthesizer.SpeechPropertyKey.PhonemeInfoKey {
    public static var example: NSSpeechSynthesizer.SpeechPropertyKey.PhonemeInfoKey { fatalError() }
    public static var hiliteEnd: NSSpeechSynthesizer.SpeechPropertyKey.PhonemeInfoKey { fatalError() }
    public static var hiliteStart: NSSpeechSynthesizer.SpeechPropertyKey.PhonemeInfoKey { fatalError() }
    public static var opcode: NSSpeechSynthesizer.SpeechPropertyKey.PhonemeInfoKey { fatalError() }
    public static var symbol: NSSpeechSynthesizer.SpeechPropertyKey.PhonemeInfoKey { fatalError() }
}

public extension NSSpeechSynthesizer.SpeechPropertyKey.StatusKey {
    public static var numberOfCharactersLeft: NSSpeechSynthesizer.SpeechPropertyKey.StatusKey { fatalError() }
    public static var outputBusy: NSSpeechSynthesizer.SpeechPropertyKey.StatusKey { fatalError() }
    public static var outputPaused: NSSpeechSynthesizer.SpeechPropertyKey.StatusKey { fatalError() }
    public static var phonemeCode: NSSpeechSynthesizer.SpeechPropertyKey.StatusKey { fatalError() }
}

public extension NSSpeechSynthesizer.SpeechPropertyKey.SynthesizerInfoKey {
    public static var identifier: NSSpeechSynthesizer.SpeechPropertyKey.SynthesizerInfoKey { fatalError() }
    public static var version: NSSpeechSynthesizer.SpeechPropertyKey.SynthesizerInfoKey { fatalError() }
}

public extension NSSpeechSynthesizer.VoiceAttributeKey {
    public static var age: NSSpeechSynthesizer.VoiceAttributeKey { fatalError() }
    public static var demoText: NSSpeechSynthesizer.VoiceAttributeKey { fatalError() }
    public static var gender: NSSpeechSynthesizer.VoiceAttributeKey { fatalError() }
    public static var identifier: NSSpeechSynthesizer.VoiceAttributeKey { fatalError() }
    public static var individuallySpokenCharacters: NSSpeechSynthesizer.VoiceAttributeKey { fatalError() }
    public static var localeIdentifier: NSSpeechSynthesizer.VoiceAttributeKey { fatalError() }
    public static var name: NSSpeechSynthesizer.VoiceAttributeKey { fatalError() }
    public static var supportedCharacters: NSSpeechSynthesizer.VoiceAttributeKey { fatalError() }
}

public extension NSSpeechSynthesizer.VoiceGender {
    public static var female: NSSpeechSynthesizer.VoiceGender { fatalError() }
    public static var male: NSSpeechSynthesizer.VoiceGender { fatalError() }
    public static var neuter: NSSpeechSynthesizer.VoiceGender { fatalError() }
    public static var neutral: NSSpeechSynthesizer.VoiceGender { fatalError() }
}

public extension NSSpellChecker {
    public var accessoryView: NSView? { get { fatalError() } set { fatalError() } }
    public var automaticallyIdentifiesLanguages: Bool { get { fatalError() } set { fatalError() } }
    public var availableLanguages: [String] { get { fatalError() } }
    public func check(_ stringToCheck: String, range: NSRange, types checkingTypes: NSTextCheckingTypes, options: [NSSpellChecker.OptionKey : Any]?, inSpellDocumentWithTag tag: Int, orthography: AutoreleasingUnsafeMutablePointer<NSOrthography?>?, wordCount: UnsafeMutablePointer<Int>?) -> [NSTextCheckingResult] { fatalError() }
    public func checkGrammar(of stringToCheck: String, startingAt startingOffset: Int, language: String?, wrap wrapFlag: Bool, inSpellDocumentWithTag tag: Int, details: AutoreleasingUnsafeMutablePointer<NSArray?>?) -> NSRange { fatalError() }
    public func checkSpelling(of stringToCheck: String, startingAt startingOffset: Int) -> NSRange { fatalError() }
    public func checkSpelling(of stringToCheck: String, startingAt startingOffset: Int, language: String?, wrap wrapFlag: Bool, inSpellDocumentWithTag tag: Int, wordCount: UnsafeMutablePointer<Int>?) -> NSRange { fatalError() }
    public func closeSpellDocument(withTag tag: Int) { fatalError() }
    public func completions(forPartialWordRange range: NSRange, in string: String, language: String?, inSpellDocumentWithTag tag: Int) -> [String]? { fatalError() }
    public func correction(forWordRange range: NSRange, in string: String, language: String, inSpellDocumentWithTag tag: Int) -> String? { fatalError() }
    public func countWords(in stringToCount: String, language: String?) -> Int { fatalError() }
    public func deletesAutospaceBetweenString(_ precedingString: String, andString followingString: String, language: String?) -> Bool { fatalError() }
    public class var didChangeAutomaticCapitalizationNotification: NSNotification.Name { fatalError() }
    public class var didChangeAutomaticDashSubstitutionNotification: NSNotification.Name { fatalError() }
    public class var didChangeAutomaticPeriodSubstitutionNotification: NSNotification.Name { fatalError() }
    public class var didChangeAutomaticQuoteSubstitutionNotification: NSNotification.Name { fatalError() }
    public class var didChangeAutomaticSpellingCorrectionNotification: NSNotification.Name { fatalError() }
    public class var didChangeAutomaticTextCompletionNotification: NSNotification.Name { fatalError() }
    public class var didChangeAutomaticTextReplacementNotification: NSNotification.Name { fatalError() }
    public func dismissCorrectionIndicator(for view: NSView) { fatalError() }
    public func guesses(forWordRange range: NSRange, in string: String, language: String?, inSpellDocumentWithTag tag: Int) -> [String]? { fatalError() }
    public func hasLearnedWord(_ word: String) -> Bool { fatalError() }
    public func ignoreWord(_ wordToIgnore: String, inSpellDocumentWithTag tag: Int) { fatalError() }
    public func ignoredWords(inSpellDocumentWithTag tag: Int) -> [String]? { fatalError() }
    public class var isAutomaticCapitalizationEnabled: Bool { fatalError() }
    public class var isAutomaticDashSubstitutionEnabled: Bool { fatalError() }
    public class var isAutomaticInlinePredictionEnabled: Bool { fatalError() }
    public class var isAutomaticPeriodSubstitutionEnabled: Bool { fatalError() }
    public class var isAutomaticQuoteSubstitutionEnabled: Bool { fatalError() }
    public class var isAutomaticSpellingCorrectionEnabled: Bool { fatalError() }
    public class var isAutomaticTextCompletionEnabled: Bool { fatalError() }
    public class var isAutomaticTextReplacementEnabled: Bool { fatalError() }
    public func language() -> String { fatalError() }
    public func language(forWordRange range: NSRange, in string: String, orthography: NSOrthography?) -> String? { fatalError() }
    public func learnWord(_ word: String) { fatalError() }
    public func menu(for result: NSTextCheckingResult, string checkedString: String, options: [NSSpellChecker.OptionKey : Any]?, atLocation location: NSPoint, in view: NSView) -> NSMenu? { fatalError() }
    public func preventsAutocorrection(before string: String, language: String?) -> Bool { fatalError() }
    public func record(_ response: NSSpellChecker.CorrectionResponse, toCorrection correction: String, forWord word: String, language: String?, inSpellDocumentWithTag tag: Int) { fatalError() }
    public func requestCandidates(forSelectedRange selectedRange: NSRange, in stringToCheck: String, types checkingTypes: NSTextCheckingTypes, options: [NSSpellChecker.OptionKey : Any]?, inSpellDocumentWithTag tag: Int, completionHandler: ((Int, [NSTextCheckingResult]) -> Void)?) -> Int { fatalError() }
    public func requestChecking(of stringToCheck: String, range: NSRange, types checkingTypes: NSTextCheckingTypes, options: [NSSpellChecker.OptionKey : Any]?, inSpellDocumentWithTag tag: Int, completionHandler: ((Int, [NSTextCheckingResult], NSOrthography, Int) -> Void)?) -> Int { fatalError() }
    public func setIgnoredWords(_ words: [String], inSpellDocumentWithTag tag: Int) { fatalError() }
    public func setLanguage(_ language: String) -> Bool { fatalError() }
    public func setWordFieldStringValue(_ string: String) { fatalError() }
    public class var shared: NSSpellChecker { fatalError() }
    public class var sharedSpellCheckerExists: Bool { fatalError() }
    public func showCorrectionIndicator(of type: NSSpellChecker.CorrectionIndicatorType, primaryString: String, alternativeStrings: [String], forStringIn rectOfTypedString: NSRect, view: NSView) async -> String? { fatalError() }
    public func showCorrectionIndicator(of type: NSSpellChecker.CorrectionIndicatorType, primaryString: String, alternativeStrings: [String], forStringIn rectOfTypedString: NSRect, view: NSView, completionHandler completionBlock: (@Sendable (String?) -> Void)?) { fatalError() }
    public func showInlinePrediction(forCandidates candidates: [NSTextCheckingResult], client: NSTextInputClient) { fatalError() }
    public var spellingPanel: NSPanel { get { fatalError() } }
    public var substitutionsPanel: NSPanel { get { fatalError() } }
    public var substitutionsPanelAccessoryViewController: NSViewController? { get { fatalError() } set { fatalError() } }
    public class func uniqueSpellDocumentTag() -> Int { fatalError() }
    public func unlearnWord(_ word: String) { fatalError() }
    public func updatePanels() { fatalError() }
    public func updateSpellingPanel(withGrammarString string: String, detail: [String : Any]) { fatalError() }
    public func updateSpellingPanel(withMisspelledWord word: String) { fatalError() }
    public var userPreferredLanguages: [String] { get { fatalError() } }
    public func userQuotesArray(forLanguage language: String) -> [String] { fatalError() }
    public var userReplacementsDictionary: [String : String] { get { fatalError() } }
}

public extension NSSpellChecker.CorrectionIndicatorType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSSpellChecker.CorrectionResponse {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSSpellChecker.OptionKey {
    public static var documentAuthor: NSSpellChecker.OptionKey { fatalError() }
    public static var documentTitle: NSSpellChecker.OptionKey { fatalError() }
    public static var documentURL: NSSpellChecker.OptionKey { fatalError() }
    public static var generateInlinePredictionsKey: NSSpellChecker.OptionKey { fatalError() }
    public static var orthography: NSSpellChecker.OptionKey { fatalError() }
    public static var quotes: NSSpellChecker.OptionKey { fatalError() }
    public static var referenceDate: NSSpellChecker.OptionKey { fatalError() }
    public static var referenceTimeZone: NSSpellChecker.OptionKey { fatalError() }
    public static var regularExpressions: NSSpellChecker.OptionKey { fatalError() }
    public static var replacements: NSSpellChecker.OptionKey { fatalError() }
    public static var selectedRange: NSSpellChecker.OptionKey { fatalError() }
}

public extension NSSplitView {
    public func adjustSubviews() { fatalError() }
    public var arrangesAllSubviews: Bool { get { fatalError() } set { fatalError() } }
    public var autosaveName: NSSplitView.AutosaveName? { get { fatalError() } set { fatalError() } }
    public var delegate: (NSSplitViewDelegate)? { get { fatalError() } set { fatalError() } }
    public class var didResizeSubviewsNotification: NSNotification.Name { fatalError() }
    public var dividerColor: NSColor { get { fatalError() } }
    public func drawDivider(in rect: NSRect) { fatalError() }
    public func holdingPriorityForSubview(at subviewIndex: Int) -> NSLayoutConstraint.Priority { fatalError() }
    public func insertArrangedSubview(_ view: NSView, at index: Int) { fatalError() }
    public func isSubviewCollapsed(_ subview: NSView) -> Bool { fatalError() }
    public func maxPossiblePositionOfDivider(at dividerIndex: Int) -> CGFloat { fatalError() }
    public func minPossiblePositionOfDivider(at dividerIndex: Int) -> CGFloat { fatalError() }
    public func removeArrangedSubview(_ view: NSView) { fatalError() }
    public func setHoldingPriority(_ priority: NSLayoutConstraint.Priority, forSubviewAt subviewIndex: Int) { fatalError() }
    public func setPosition(_ position: CGFloat, ofDividerAt dividerIndex: Int) { fatalError() }
    public class var willResizeSubviewsNotification: NSNotification.Name { fatalError() }
}

public extension NSSplitView.DividerStyle {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSSplitViewController {
    public class var automaticDimension: CGFloat { fatalError() }
    public func insertSplitViewItem(_ splitViewItem: NSSplitViewItem, at index: Int) { fatalError() }
    public var minimumThicknessForInlineSidebars: CGFloat { get { fatalError() } set { fatalError() } }
    public func splitViewItem(for viewController: NSViewController) -> NSSplitViewItem? { fatalError() }
    public func validateUserInterfaceItem(_ item: NSValidatedUserInterfaceItem) -> Bool { fatalError() }
}

public extension NSSplitViewItem {
    public var allowsFullHeightLayout: Bool { get { fatalError() } set { fatalError() } }
    public var automaticMaximumThickness: CGFloat { get { fatalError() } set { fatalError() } }
    public var behavior: NSSplitViewItem.Behavior { get { fatalError() } }
    public var canCollapseFromWindowResize: Bool { get { fatalError() } set { fatalError() } }
    public var collapseBehavior: NSSplitViewItem.CollapseBehavior { get { fatalError() } set { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(contentListWithViewController viewController: NSViewController) { fatalError() }
    public convenience init(inspectorWithViewController viewController: NSViewController) { fatalError() }
    public convenience init(sidebarWithViewController viewController: NSViewController) { fatalError() }
    public convenience init(viewController: NSViewController) { fatalError() }
    public var isSpringLoaded: Bool { get { fatalError() } set { fatalError() } }
    public var preferredThicknessFraction: CGFloat { get { fatalError() } set { fatalError() } }
    public var titlebarSeparatorStyle: NSTitlebarSeparatorStyle { get { fatalError() } set { fatalError() } }
    public class var unspecifiedDimension: CGFloat { fatalError() }
}

public extension NSSplitViewItem.Behavior {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSSplitViewItem.CollapseBehavior {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSSpringLoadingHighlight {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSSpringLoadingOptions {
    public static var continuousActivation: NSSpringLoadingOptions { fatalError() }
    public static var disabled: NSSpringLoadingOptions { fatalError() }
    public static var enabled: NSSpringLoadingOptions { fatalError() }
    public static var noHover: NSSpringLoadingOptions { fatalError() }
}

public extension NSStackView {
    public func addView(_ view: NSView, in gravity: NSStackView.Gravity) { fatalError() }
    public func clippingResistancePriority(for orientation: NSLayoutConstraint.Orientation) -> NSLayoutConstraint.Priority { fatalError() }
    public func customSpacing(after view: NSView) -> CGFloat { fatalError() }
    public var delegate: (NSStackViewDelegate)? { get { fatalError() } set { fatalError() } }
    public var detachedViews: [NSView] { get { fatalError() } }
    public var detachesHiddenViews: Bool { get { fatalError() } set { fatalError() } }
    public var hasEqualSpacing: Bool { get { fatalError() } set { fatalError() } }
    public func huggingPriority(for orientation: NSLayoutConstraint.Orientation) -> NSLayoutConstraint.Priority { fatalError() }
    public func insertView(_ view: NSView, at index: Int, in gravity: NSStackView.Gravity) { fatalError() }
    public func removeView(_ view: NSView) { fatalError() }
    public func setClippingResistancePriority(_ clippingResistancePriority: NSLayoutConstraint.Priority, for orientation: NSLayoutConstraint.Orientation) { fatalError() }
    public func setCustomSpacing(_ spacing: CGFloat, after view: NSView) { fatalError() }
    public func setHuggingPriority(_ huggingPriority: NSLayoutConstraint.Priority, for orientation: NSLayoutConstraint.Orientation) { fatalError() }
    public func setViews(_ views: [NSView], in gravity: NSStackView.Gravity) { fatalError() }
    public func setVisibilityPriority(_ priority: NSStackView.VisibilityPriority, for view: NSView) { fatalError() }
    public class var useDefaultSpacing: CGFloat { fatalError() }
    public var views: [NSView] { get { fatalError() } }
    public func views(in gravity: NSStackView.Gravity) -> [NSView] { fatalError() }
    public func visibilityPriority(for view: NSView) -> NSStackView.VisibilityPriority { fatalError() }
}

public extension NSStackView.Distribution {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSStackView.Gravity {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
    public static var leading: NSStackView.Gravity { fatalError() }
    public static var trailing: NSStackView.Gravity { fatalError() }
}

public extension NSStackView.VisibilityPriority {
    public static func +(lhs: Self.RawValue, rhs: Self) -> Self { fatalError() }
    public static func +=(lhs: inout Self, rhs: Self.RawValue) { fatalError() }
    public static func -(lhs: Self, rhs: Self) -> Self.RawValue { fatalError() }
    public static func -=(lhs: inout Self, rhs: Self.RawValue) { fatalError() }
    public static prefix func ...(minimum: Self) -> PartialRangeFrom<Self> { fatalError() }
    public static func ...(minimum: Self, maximum: Self) -> ClosedRange<Self> { fatalError() }
    public static prefix func ..<(maximum: Self) -> PartialRangeUpTo<Self> { fatalError() }
    public static var detachOnlyIfNecessary: NSStackView.VisibilityPriority { fatalError() }
    public static var mustHold: NSStackView.VisibilityPriority { fatalError() }
    public static var notVisible: NSStackView.VisibilityPriority { fatalError() }
}

public extension NSStatusBar {
    public var isVertical: Bool { get { fatalError() } }
}

public extension NSStatusBarButton {
    public var appearsDisabled: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSStatusItem {
    public var alternateImage: NSImage? { get { fatalError() } set { fatalError() } }
    public var attributedTitle: NSAttributedString? { get { fatalError() } set { fatalError() } }
    public var autosaveName: NSStatusItem.AutosaveName! { get { fatalError() } set { fatalError() } }
    public var behavior: NSStatusItem.Behavior { get { fatalError() } set { fatalError() } }
    public func drawStatusBarBackground(in rect: NSRect, withHighlight highlight: Bool) { fatalError() }
    public var highlightMode: Bool { get { fatalError() } set { fatalError() } }
    public var image: NSImage? { get { fatalError() } set { fatalError() } }
    public var isVisible: Bool { get { fatalError() } set { fatalError() } }
    public class var squareLength: CGFloat { fatalError() }
    public var title: String? { get { fatalError() } set { fatalError() } }
    public class var variableLength: CGFloat { fatalError() }
    public var view: NSView? { get { fatalError() } set { fatalError() } }
}

public extension NSStatusItem.Behavior {
    public static var removalAllowed: NSStatusItem.Behavior { fatalError() }
    public static var terminationOnRemoval: NSStatusItem.Behavior { fatalError() }
}

public extension NSStepper {
    public var autorepeat: Bool { get { fatalError() } set { fatalError() } }
    public var increment: Double { get { fatalError() } set { fatalError() } }
    public var maxValue: Double { get { fatalError() } set { fatalError() } }
    public var minValue: Double { get { fatalError() } set { fatalError() } }
    public var valueWraps: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSStepperCell {
    public var autorepeat: Bool { get { fatalError() } set { fatalError() } }
    public var increment: Double { get { fatalError() } set { fatalError() } }
    public var maxValue: Double { get { fatalError() } set { fatalError() } }
    public var minValue: Double { get { fatalError() } set { fatalError() } }
    public var valueWraps: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSStepperTouchBarItem {
    public var action: Selector? { get { fatalError() } set { fatalError() } }
    public var increment: Double { get { fatalError() } set { fatalError() } }
    public var maxValue: Double { get { fatalError() } set { fatalError() } }
    public var minValue: Double { get { fatalError() } set { fatalError() } }
    public var target: AnyObject? { get { fatalError() } set { fatalError() } }
    public var value: Double { get { fatalError() } set { fatalError() } }
}

public extension NSStoryboard {
    public convenience init(name: NSStoryboard.Name, bundle storyboardBundleOrNil: Bundle?) { fatalError() }
    public func instantiateController<Controller>(identifier: NSStoryboard.SceneIdentifier, creator: ((NSCoder) -> Controller?)?) -> Controller where Controller : NSWindowController { fatalError() }
    public func instantiateController(withIdentifier identifier: NSStoryboard.SceneIdentifier) -> Any { fatalError() }
    public func instantiateInitialController() -> Any? { fatalError() }
    public func instantiateInitialController<Controller>(creator: ((NSCoder) -> Controller?)?) -> Controller? where Controller : NSWindowController { fatalError() }
    public class var main: NSStoryboard? { fatalError() }
}

public extension NSStoryboardSegue {
    public var destinationController: Any { get { fatalError() } }
    public var identifier: NSStoryboardSegue.Identifier? { get { fatalError() } }
    public convenience init(identifier: NSStoryboardSegue.Identifier, source sourceController: Any, destination destinationController: Any) { fatalError() }
    public convenience init(identifier: NSStoryboardSegue.Identifier, source sourceController: Any, destination destinationController: Any, performHandler: @escaping () -> Void) { fatalError() }
    public func perform() { fatalError() }
    public var sourceController: Any { get { fatalError() } }
}

public extension NSStringDrawingContext {
    public var actualScaleFactor: CGFloat { get { fatalError() } }
    public var minimumScaleFactor: CGFloat { get { fatalError() } set { fatalError() } }
    public var totalBounds: CGRect { get { fatalError() } }
}

public extension NSSuggestionItem {
    public var attributedSecondaryTitle: AttributedString? { get { fatalError() } set { fatalError() } }
    public var attributedTitle: AttributedString { get { fatalError() } set { fatalError() } }
    public var image: NSImage? { fatalError() }
    public init(representedValue: SuggestionItemType, attributedTitle: AttributedString) { fatalError() }
    public init(representedValue: SuggestionItemType, title: String) { fatalError() }
    public var representedValue: SuggestionItemType { fatalError() }
    public var secondaryTitle: String? { get { fatalError() } set { fatalError() } }
    public var title: String { get { fatalError() } set { fatalError() } }
    public var toolTip: String? { fatalError() }
}

public extension NSSuggestionItemResponse {
    public init(itemSections: [NSSuggestionItemResponse<SuggestionItemType>.ItemSection]) { fatalError() }
    public init(items: [NSSuggestionItemResponse<SuggestionItemType>.Item]) { fatalError() }
    public var itemSections: [NSSuggestionItemResponse<SuggestionItemType>.ItemSection] { fatalError() }
    public var phase: NSSuggestionItemResponse<SuggestionItemType>.Phase { fatalError() }
    public var preferredHighlight: NSSuggestionItemResponse<SuggestionItemType>.Highlight { fatalError() }
}

public extension NSSuggestionItemResponse.Highlight {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public static func ==(a: NSSuggestionItemResponse<SuggestionItemType>.Highlight, b: NSSuggestionItemResponse<SuggestionItemType>.Highlight) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
}

public extension NSSuggestionItemResponse.Phase {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public static func ==(a: NSSuggestionItemResponse<SuggestionItemType>.Phase, b: NSSuggestionItemResponse<SuggestionItemType>.Phase) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
}

public extension NSSuggestionItemSection {
    public init(items: [NSSuggestionItemSection<SuggestionItemType>.Item]) { fatalError() }
    public init(title: String?, items: [NSSuggestionItemSection<SuggestionItemType>.Item]) { fatalError() }
    public var items: [NSSuggestionItemSection<SuggestionItemType>.Item] { fatalError() }
    public var title: String? { fatalError() }
}

public extension NSTabView {
    public func addTabViewItem(_ tabViewItem: NSTabViewItem) { fatalError() }
    public var allowsTruncatedLabels: Bool { get { fatalError() } set { fatalError() } }
    public var contentRect: NSRect { get { fatalError() } }
    public var controlSize: NSControl.ControlSize { get { fatalError() } set { fatalError() } }
    public var controlTint: NSControlTint { get { fatalError() } set { fatalError() } }
    public var delegate: (NSTabViewDelegate)? { get { fatalError() } set { fatalError() } }
    public var drawsBackground: Bool { get { fatalError() } set { fatalError() } }
    public var font: NSFont { get { fatalError() } set { fatalError() } }
    public func indexOfTabViewItem(_ tabViewItem: NSTabViewItem) -> Int { fatalError() }
    public func indexOfTabViewItem(withIdentifier identifier: Any) -> Int { fatalError() }
    public func insertTabViewItem(_ tabViewItem: NSTabViewItem, at index: Int) { fatalError() }
    public var minimumSize: NSSize { get { fatalError() } }
    public var numberOfTabViewItems: Int { get { fatalError() } }
    public func removeTabViewItem(_ tabViewItem: NSTabViewItem) { fatalError() }
    public func selectFirstTabViewItem(_ sender: Any?) { fatalError() }
    public func selectLastTabViewItem(_ sender: Any?) { fatalError() }
    public func selectNextTabViewItem(_ sender: Any?) { fatalError() }
    public func selectPreviousTabViewItem(_ sender: Any?) { fatalError() }
    public func selectTabViewItem(_ tabViewItem: NSTabViewItem?) { fatalError() }
    public func selectTabViewItem(at index: Int) { fatalError() }
    public func selectTabViewItem(withIdentifier identifier: Any) { fatalError() }
    public var selectedTabViewItem: NSTabViewItem? { get { fatalError() } }
    public var tabPosition: NSTabView.TabPosition { get { fatalError() } set { fatalError() } }
    public var tabViewBorderType: NSTabView.TabViewBorderType { get { fatalError() } set { fatalError() } }
    public func tabViewItem(at index: Int) -> NSTabViewItem { fatalError() }
    public var tabViewItems: [NSTabViewItem] { get { fatalError() } set { fatalError() } }
    public var tabViewType: NSTabView.TabType { get { fatalError() } set { fatalError() } }
    public func takeSelectedTabViewItemFromSender(_ sender: Any?) { fatalError() }
}

public extension NSTabView.TabPosition {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSTabView.TabType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSTabView.TabViewBorderType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSTabViewController {
    public var canPropagateSelectedChildViewControllerTitle: Bool { get { fatalError() } set { fatalError() } }
    public func insertTabViewItem(_ tabViewItem: NSTabViewItem, at index: Int) { fatalError() }
    public var tabView: NSTabView { get { fatalError() } set { fatalError() } }
    public func tabView(_ tabView: NSTabView, didSelect tabViewItem: NSTabViewItem?) { fatalError() }
    public func tabView(_ tabView: NSTabView, shouldSelect tabViewItem: NSTabViewItem?) -> Bool { fatalError() }
    public func tabView(_ tabView: NSTabView, willSelect tabViewItem: NSTabViewItem?) { fatalError() }
    public func tabViewItem(for viewController: NSViewController) -> NSTabViewItem? { fatalError() }
    public func toolbar(_ toolbar: NSToolbar, itemForItemIdentifier itemIdentifier: NSToolbarItem.Identifier, willBeInsertedIntoToolbar flag: Bool) -> NSToolbarItem? { fatalError() }
    public func toolbarAllowedItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] { fatalError() }
    public func toolbarDefaultItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] { fatalError() }
    public func toolbarSelectableItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] { fatalError() }
    public var transitionOptions: NSViewController.TransitionOptions { get { fatalError() } set { fatalError() } }
}

public extension NSTabViewController.TabStyle {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSTabViewItem {
    public func drawLabel(_ shouldTruncateLabel: Bool, in labelRect: NSRect) { fatalError() }
    public var image: NSImage? { get { fatalError() } set { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(identifier: Any?) { fatalError() }
    public var initialFirstResponder: NSView? { get { fatalError() } set { fatalError() } }
    public func sizeOfLabel(_ computeMin: Bool) -> NSSize { fatalError() }
    public var tabState: NSTabViewItem.State { get { fatalError() } }
    public var tabView: NSTabView? { get { fatalError() } }
    public var toolTip: String? { get { fatalError() } set { fatalError() } }
    public var view: NSView? { get { fatalError() } set { fatalError() } }
}

public extension NSTabViewItem.State {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSTableCellView {
    public var backgroundStyle: NSView.BackgroundStyle { get { fatalError() } set { fatalError() } }
    public var draggingImageComponents: [NSDraggingImageComponent] { get { fatalError() } }
    public var rowSizeStyle: NSTableView.RowSizeStyle { get { fatalError() } set { fatalError() } }
}

public extension NSTableColumn {
    public var dataCell: Any { get { fatalError() } set { fatalError() } }
    public func dataCell(forRow row: Int) -> Any { fatalError() }
    public var headerToolTip: String? { get { fatalError() } set { fatalError() } }
    public convenience init(coder: NSCoder) { fatalError() }
    public var isHidden: Bool { get { fatalError() } set { fatalError() } }
    public func sizeToFit() { fatalError() }
}

public extension NSTableColumn.ResizingOptions {
    public static var autoresizingMask: NSTableColumn.ResizingOptions { fatalError() }
    public static var userResizingMask: NSTableColumn.ResizingOptions { fatalError() }
}

public extension NSTableHeaderCell {
    public func drawSortIndicator(withFrame cellFrame: NSRect, in controlView: NSView, ascending: Bool, priority: Int) { fatalError() }
    public func sortIndicatorRect(forBounds rect: NSRect) -> NSRect { fatalError() }
}

public extension NSTableHeaderView {
    public func column(at point: NSPoint) -> Int { fatalError() }
    public var draggedColumn: Int { get { fatalError() } }
    public var draggedDistance: CGFloat { get { fatalError() } }
    public func headerRect(ofColumn column: Int) -> NSRect { fatalError() }
    public var resizedColumn: Int { get { fatalError() } }
}

public extension NSTableRowView {
    public var draggingDestinationFeedbackStyle: NSTableView.DraggingDestinationFeedbackStyle { get { fatalError() } set { fatalError() } }
    public func drawBackground(in dirtyRect: NSRect) { fatalError() }
    public func drawDraggingDestinationFeedback(in dirtyRect: NSRect) { fatalError() }
    public func drawSelection(in dirtyRect: NSRect) { fatalError() }
    public func drawSeparator(in dirtyRect: NSRect) { fatalError() }
    public var indentationForDropOperation: CGFloat { get { fatalError() } set { fatalError() } }
    public var interiorBackgroundStyle: NSView.BackgroundStyle { get { fatalError() } }
    public var isEmphasized: Bool { get { fatalError() } set { fatalError() } }
    public var isFloating: Bool { get { fatalError() } set { fatalError() } }
    public var isNextRowSelected: Bool { get { fatalError() } set { fatalError() } }
    public var isPreviousRowSelected: Bool { get { fatalError() } set { fatalError() } }
    public var isTargetForDropOperation: Bool { get { fatalError() } set { fatalError() } }
    public var numberOfColumns: Int { get { fatalError() } }
    public var selectionHighlightStyle: NSTableView.SelectionHighlightStyle { get { fatalError() } set { fatalError() } }
    public func view(atColumn column: Int) -> Any? { fatalError() }
}

public extension NSTableView {
    public var allowsColumnReordering: Bool { get { fatalError() } set { fatalError() } }
    public var allowsColumnResizing: Bool { get { fatalError() } set { fatalError() } }
    public var allowsColumnSelection: Bool { get { fatalError() } set { fatalError() } }
    public var allowsTypeSelect: Bool { get { fatalError() } set { fatalError() } }
    public var autosaveName: NSTableView.AutosaveName? { get { fatalError() } set { fatalError() } }
    public var autosaveTableColumns: Bool { get { fatalError() } set { fatalError() } }
    public func canDragRows(with rowIndexes: IndexSet, at mouseDownPoint: NSPoint) -> Bool { fatalError() }
    public var clickedColumn: Int { get { fatalError() } }
    public var clickedRow: Int { get { fatalError() } }
    public func column(at point: NSPoint) -> Int { fatalError() }
    public func column(for view: NSView) -> Int { fatalError() }
    public class var columnDidMoveNotification: NSNotification.Name { fatalError() }
    public class var columnDidResizeNotification: NSNotification.Name { fatalError() }
    public func columnIndexes(in rect: NSRect) -> IndexSet { fatalError() }
    public var cornerView: NSView? { get { fatalError() } set { fatalError() } }
    public func deselectColumn(_ column: Int) { fatalError() }
    public func didAdd(_ rowView: NSTableRowView, forRow row: Int) { fatalError() }
    public func didRemove(_ rowView: NSTableRowView, forRow row: Int) { fatalError() }
    public func dragImageForRows(with dragRows: IndexSet, tableColumns: [NSTableColumn], event dragEvent: NSEvent, offset dragImageOffset: NSPointPointer) -> NSImage { fatalError() }
    public var draggingDestinationFeedbackStyle: NSTableView.DraggingDestinationFeedbackStyle { get { fatalError() } set { fatalError() } }
    public func drawBackground(inClipRect clipRect: NSRect) { fatalError() }
    public func drawGrid(inClipRect clipRect: NSRect) { fatalError() }
    public func drawRow(_ row: Int, clipRect: NSRect) { fatalError() }
    public var editedColumn: Int { get { fatalError() } }
    public var editedRow: Int { get { fatalError() } }
    public var effectiveRowSizeStyle: NSTableView.RowSizeStyle { get { fatalError() } }
    public var effectiveStyle: NSTableView.Style { get { fatalError() } }
    public func enumerateAvailableRowViews(_ handler: (NSTableRowView, Int) -> Void) { fatalError() }
    public var floatsGroupRows: Bool { get { fatalError() } set { fatalError() } }
    public func focusedColumn() -> Int { fatalError() }
    public func frameOfCell(atColumn column: Int, row: Int) -> NSRect { fatalError() }
    public var gridColor: NSColor { get { fatalError() } set { fatalError() } }
    public var hiddenRowIndexes: IndexSet { get { fatalError() } }
    public func hideRows(at indexes: IndexSet, withAnimation rowAnimation: NSTableView.AnimationOptions) { fatalError() }
    public func highlightSelection(inClipRect clipRect: NSRect) { fatalError() }
    public var highlightedTableColumn: NSTableColumn? { get { fatalError() } set { fatalError() } }
    public func indicatorImage(in tableColumn: NSTableColumn) -> NSImage? { fatalError() }
    public func isColumnSelected(_ column: Int) -> Bool { fatalError() }
    public func isRowSelected(_ row: Int) -> Bool { fatalError() }
    public func moveColumn(_ oldIndex: Int, toColumn newIndex: Int) { fatalError() }
    public func noteHeightOfRows(withIndexesChanged indexSet: IndexSet) { fatalError() }
    public var numberOfSelectedColumns: Int { get { fatalError() } }
    public func performClickOnCell(atColumn column: Int, row: Int) { fatalError() }
    public func preparedCell(atColumn column: Int, row: Int) -> NSCell? { fatalError() }
    public func register(_ nib: NSNib?, forIdentifier identifier: NSUserInterfaceItemIdentifier) { fatalError() }
    public var registeredNibsByIdentifier: [NSUserInterfaceItemIdentifier : NSNib]? { get { fatalError() } }
    public var rowActionsVisible: Bool { get { fatalError() } set { fatalError() } }
    public var rowSizeStyle: NSTableView.RowSizeStyle { get { fatalError() } set { fatalError() } }
    public class var rowViewIdentifier: NSUserInterfaceItemIdentifier { fatalError() }
    public func rows(in rect: NSRect) -> NSRange { fatalError() }
    public func selectAll(_ sender: Any?) { fatalError() }
    public func selectColumnIndexes(_ indexes: IndexSet, byExtendingSelection extend: Bool) { fatalError() }
    public var selectedColumn: Int { get { fatalError() } }
    public var selectedColumnIndexes: IndexSet { get { fatalError() } }
    public class var selectionDidChangeNotification: NSNotification.Name { fatalError() }
    public var selectionHighlightStyle: NSTableView.SelectionHighlightStyle { get { fatalError() } set { fatalError() } }
    public class var selectionIsChangingNotification: NSNotification.Name { fatalError() }
    public func setDraggingSourceOperationMask(_ mask: NSDragOperation, forLocal isLocal: Bool) { fatalError() }
    public func setDropRow(_ row: Int, dropOperation: NSTableView.DropOperation) { fatalError() }
    public func setFocusedColumn(_ focusedColumn: Int) { fatalError() }
    public func shouldFocusCell(_ cell: NSCell, atColumn column: Int, row: Int) -> Bool { fatalError() }
    public func sizeLastColumnToFit() { fatalError() }
    public func sizeToFit() { fatalError() }
    public func tile() { fatalError() }
    public func unhideRows(at indexes: IndexSet, withAnimation rowAnimation: NSTableView.AnimationOptions) { fatalError() }
    public var usesStaticContents: Bool { get { fatalError() } set { fatalError() } }
    public var verticalMotionCanBeginDrag: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSTableView.AnimationOptions {
    public static var effectFade: NSTableView.AnimationOptions { fatalError() }
    public static var effectGap: NSTableView.AnimationOptions { fatalError() }
    public static var slideDown: NSTableView.AnimationOptions { fatalError() }
    public static var slideLeft: NSTableView.AnimationOptions { fatalError() }
    public static var slideRight: NSTableView.AnimationOptions { fatalError() }
    public static var slideUp: NSTableView.AnimationOptions { fatalError() }
}

public extension NSTableView.ColumnAutoresizingStyle {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSTableView.DraggingDestinationFeedbackStyle {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSTableView.DropOperation {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSTableView.GridLineStyle {
    public static var dashedHorizontalGridLineMask: NSTableView.GridLineStyle { fatalError() }
    public static var solidHorizontalGridLineMask: NSTableView.GridLineStyle { fatalError() }
    public static var solidVerticalGridLineMask: NSTableView.GridLineStyle { fatalError() }
}

public extension NSTableView.RowActionEdge {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSTableView.RowSizeStyle {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSTableView.SelectionHighlightStyle {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSTableView.Style {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSTableViewDataSource {
    public func tableView(_ tableView: NSTableView, acceptDrop info: NSDraggingInfo, row: Int, dropOperation: NSTableView.DropOperation) -> Bool { fatalError() }
    public func tableView(_ tableView: NSTableView, draggingSession session: NSDraggingSession, endedAt screenPoint: NSPoint, operation: NSDragOperation) { fatalError() }
    public func tableView(_ tableView: NSTableView, draggingSession session: NSDraggingSession, willBeginAt screenPoint: NSPoint, forRowIndexes rowIndexes: IndexSet) { fatalError() }
    public func tableView(_ tableView: NSTableView, namesOfPromisedFilesDroppedAtDestination dropDestination: URL, forDraggedRowsWith indexSet: IndexSet) -> [String] { fatalError() }
    public func tableView(_ tableView: NSTableView, pasteboardWriterForRow row: Int) -> (NSPasteboardWriting)? { fatalError() }
    public func tableView(_ tableView: NSTableView, updateDraggingItemsForDrag draggingInfo: NSDraggingInfo) { fatalError() }
    public func tableView(_ tableView: NSTableView, validateDrop info: NSDraggingInfo, proposedRow row: Int, proposedDropOperation dropOperation: NSTableView.DropOperation) -> NSDragOperation { fatalError() }
    public func tableView(_ tableView: NSTableView, writeRowsWith rowIndexes: IndexSet, to pboard: NSPasteboard) -> Bool { fatalError() }
}

public extension NSTableViewDelegate {
    public func selectionShouldChange(in tableView: NSTableView) -> Bool { fatalError() }
    public func tableView(_ tableView: NSTableView, dataCellFor tableColumn: NSTableColumn?, row: Int) -> NSCell? { fatalError() }
    public func tableView(_ tableView: NSTableView, didClick tableColumn: NSTableColumn) { fatalError() }
    public func tableView(_ tableView: NSTableView, didDrag tableColumn: NSTableColumn) { fatalError() }
    public func tableView(_ tableView: NSTableView, didRemove rowView: NSTableRowView, forRow row: Int) { fatalError() }
    public func tableView(_ tableView: NSTableView, isGroupRow row: Int) -> Bool { fatalError() }
    public func tableView(_ tableView: NSTableView, mouseDownInHeaderOf tableColumn: NSTableColumn) { fatalError() }
    public func tableView(_ tableView: NSTableView, nextTypeSelectMatchFromRow startRow: Int, toRow endRow: Int, for searchString: String) -> Int { fatalError() }
    public func tableView(_ tableView: NSTableView, rowActionsForRow row: Int, edge: NSTableView.RowActionEdge) -> [NSTableViewRowAction] { fatalError() }
    public func tableView(_ tableView: NSTableView, rowViewForRow row: Int) -> NSTableRowView? { fatalError() }
    public func tableView(_ tableView: NSTableView, selectionIndexesForProposedSelection proposedSelectionIndexes: IndexSet) -> IndexSet { fatalError() }
    public func tableView(_ tableView: NSTableView, shouldEdit tableColumn: NSTableColumn?, row: Int) -> Bool { fatalError() }
    public func tableView(_ tableView: NSTableView, shouldReorderColumn columnIndex: Int, toColumn newColumnIndex: Int) -> Bool { fatalError() }
    public func tableView(_ tableView: NSTableView, shouldSelect tableColumn: NSTableColumn?) -> Bool { fatalError() }
    public func tableView(_ tableView: NSTableView, shouldShowCellExpansionFor tableColumn: NSTableColumn?, row: Int) -> Bool { fatalError() }
    public func tableView(_ tableView: NSTableView, shouldTrackCell cell: NSCell, for tableColumn: NSTableColumn?, row: Int) -> Bool { fatalError() }
    public func tableView(_ tableView: NSTableView, shouldTypeSelectFor event: NSEvent, withCurrentSearch searchString: String?) -> Bool { fatalError() }
    public func tableView(_ tableView: NSTableView, sizeToFitWidthOfColumn column: Int) -> CGFloat { fatalError() }
    public func tableView(_ tableView: NSTableView, toolTipFor cell: NSCell, rect: NSRectPointer, tableColumn: NSTableColumn?, row: Int, mouseLocation: NSPoint) -> String { fatalError() }
    public func tableView(_ tableView: NSTableView, typeSelectStringFor tableColumn: NSTableColumn?, row: Int) -> String? { fatalError() }
    public func tableView(_ tableView: NSTableView, userCanChangeVisibilityOf column: NSTableColumn) -> Bool { fatalError() }
    public func tableView(_ tableView: NSTableView, userDidChangeVisibilityOf columns: [NSTableColumn]) { fatalError() }
    public func tableViewColumnDidMove(_ notification: Notification) { fatalError() }
    public func tableViewColumnDidResize(_ notification: Notification) { fatalError() }
    public func tableViewSelectionIsChanging(_ notification: Notification) { fatalError() }
}

public extension NSTableViewDiffableDataSource {
    public func apply(_ snapshot: NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>, animatingDifferences: Bool, completion: (() -> Void)?) { fatalError() }
    public var defaultRowAnimation: NSTableView.AnimationOptions { fatalError() }
    public convenience init(tableView: NSTableView, cellProvider: @escaping NSTableViewDiffableDataSource<SectionIdentifierType, ItemIdentifierType>.CellProvider) { fatalError() }
    public func itemIdentifier(forRow row: Int) -> ItemIdentifierType? { fatalError() }
    public func numberOfRows(in tableView: NSTableView) -> Int { fatalError() }
    public func row(forItemIdentifier identifier: ItemIdentifierType) -> Int? { fatalError() }
    public func row(forSectionIdentifier identifier: SectionIdentifierType) -> Int? { fatalError() }
    public var rowViewProvider: NSTableViewDiffableDataSource<SectionIdentifierType, ItemIdentifierType>.RowProvider? { fatalError() }
    public var sectionHeaderViewProvider: NSTableViewDiffableDataSource<SectionIdentifierType, ItemIdentifierType>.SectionHeaderViewProvider? { fatalError() }
    public func sectionIdentifier(forRow row: Int) -> SectionIdentifierType? { fatalError() }
    public func snapshot() -> NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType> { fatalError() }
}

public extension NSTableViewDiffableDataSourceReference {
    public func applySnapshot(_ snapshot: NSDiffableDataSourceSnapshotReference, animatingDifferences: Bool) async { fatalError() }
    public func applySnapshot(_ snapshot: NSDiffableDataSourceSnapshotReference, animatingDifferences: Bool, completion: (@Sendable () -> Void)?) { fatalError() }
    public var defaultRowAnimation: NSTableView.AnimationOptions { get { fatalError() } set { fatalError() } }
    public convenience init(tableView: NSTableView, cellProvider: @escaping NSTableViewDiffableDataSourceReferenceCellProvider) { fatalError() }
    public func itemIdentifier(forRow row: Int) -> ItemIdentifierType? { fatalError() }
    public func row(forItemIdentifier identifier: ItemIdentifierType) -> Int { fatalError() }
    public func row(forSectionIdentifier identifier: SectionIdentifierType) -> Int { fatalError() }
    public var rowViewProvider: NSTableViewDiffableDataSourceReferenceRowProvider? { get { fatalError() } set { fatalError() } }
    public var sectionHeaderViewProvider: NSTableViewDiffableDataSourceReferenceSectionHeaderViewProvider? { get { fatalError() } set { fatalError() } }
    public func sectionIdentifier(forRow row: Int) -> SectionIdentifierType? { fatalError() }
    public func snapshot() -> NSDiffableDataSourceSnapshotReference { fatalError() }
}

public extension NSTableViewRowAction {
    public var backgroundColor: NSColor! { get { fatalError() } set { fatalError() } }
    public var image: NSImage? { get { fatalError() } set { fatalError() } }
    public convenience init(style: NSTableViewRowAction.Style, title: String, handler: @escaping (NSTableViewRowAction, Int) -> Void) { fatalError() }
    public var style: NSTableViewRowAction.Style { get { fatalError() } }
    public var title: String { get { fatalError() } set { fatalError() } }
}

public extension NSTableViewRowAction.Style {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSText {
    public func alignCenter(_ sender: Any?) { fatalError() }
    public func alignLeft(_ sender: Any?) { fatalError() }
    public func alignRight(_ sender: Any?) { fatalError() }
    public var alignment: NSTextAlignment { get { fatalError() } set { fatalError() } }
    public var baseWritingDirection: NSWritingDirection { get { fatalError() } set { fatalError() } }
    public func changeFont(_ sender: Any?) { fatalError() }
    public func checkSpelling(_ sender: Any?) { fatalError() }
    public func copy(_ sender: Any?) { fatalError() }
    public func copyFont(_ sender: Any?) { fatalError() }
    public func copyRuler(_ sender: Any?) { fatalError() }
    public func cut(_ sender: Any?) { fatalError() }
    // UNPARSED var: unowned(unsafe) var delegate: (NSTextDelegate)? { get set }
    public func delete(_ sender: Any?) { fatalError() }
    public class var didBeginEditingNotification: NSNotification.Name { fatalError() }
    public class var didChangeNotification: NSNotification.Name { fatalError() }
    public class var didEndEditingNotification: NSNotification.Name { fatalError() }
    public var drawsBackground: Bool { get { fatalError() } set { fatalError() } }
    public var font: NSFont? { get { fatalError() } set { fatalError() } }
    public var importsGraphics: Bool { get { fatalError() } set { fatalError() } }
    public var isEditable: Bool { get { fatalError() } set { fatalError() } }
    public var isFieldEditor: Bool { get { fatalError() } set { fatalError() } }
    public var isHorizontallyResizable: Bool { get { fatalError() } set { fatalError() } }
    public var isRichText: Bool { get { fatalError() } set { fatalError() } }
    public var isRulerVisible: Bool { get { fatalError() } }
    public var isSelectable: Bool { get { fatalError() } set { fatalError() } }
    public var isVerticallyResizable: Bool { get { fatalError() } set { fatalError() } }
    public var maxSize: NSSize { get { fatalError() } set { fatalError() } }
    public var minSize: NSSize { get { fatalError() } set { fatalError() } }
    public class var movementUserInfoKey: String { fatalError() }
    public func paste(_ sender: Any?) { fatalError() }
    public func pasteFont(_ sender: Any?) { fatalError() }
    public func pasteRuler(_ sender: Any?) { fatalError() }
    public func readRTFD(fromFile path: String) -> Bool { fatalError() }
    public func replaceCharacters(in range: NSRange, with string: String) { fatalError() }
    public func replaceCharacters(in range: NSRange, withRTF rtfData: Data) { fatalError() }
    public func replaceCharacters(in range: NSRange, withRTFD rtfdData: Data) { fatalError() }
    public func rtf(from range: NSRange) -> Data? { fatalError() }
    public func rtfd(from range: NSRange) -> Data? { fatalError() }
    public func scrollRangeToVisible(_ range: NSRange) { fatalError() }
    public func selectAll(_ sender: Any?) { fatalError() }
    public var selectedRange: NSRange { get { fatalError() } set { fatalError() } }
    public func setFont(_ font: NSFont, range: NSRange) { fatalError() }
    public func setTextColor(_ color: NSColor?, range: NSRange) { fatalError() }
    public func showGuessPanel(_ sender: Any?) { fatalError() }
    public func sizeToFit() { fatalError() }
    public var string: String { get { fatalError() } set { fatalError() } }
    public func `subscript`(_ sender: Any?) { fatalError() }
    public func superscript(_ sender: Any?) { fatalError() }
    public var textColor: NSColor? { get { fatalError() } set { fatalError() } }
    public func toggleRuler(_ sender: Any?) { fatalError() }
    public func underline(_ sender: Any?) { fatalError() }
    public func unscript(_ sender: Any?) { fatalError() }
    public var usesFontPanel: Bool { get { fatalError() } set { fatalError() } }
    public func writeRTFD(toFile path: String, atomically flag: Bool) -> Bool { fatalError() }
}

public extension NSTextAlignment {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSTextAlternatives {
    public var alternativeStrings: [String] { get { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(primaryString: String, alternativeStrings: [String]) { fatalError() }
    public func noteSelectedAlternativeString(_ alternativeString: String) { fatalError() }
    public var primaryString: String { get { fatalError() } }
    public class var selectedAlternativeStringNotification: NSNotification.Name { fatalError() }
}

public extension NSTextAttachment {
    public var allowsTextAttachmentView: Bool { get { fatalError() } set { fatalError() } }
    public var attachmentCell: (NSTextAttachmentCellProtocol)? { get { fatalError() } set { fatalError() } }
    public var bounds: CGRect { get { fatalError() } set { fatalError() } }
    public class var character: Int { fatalError() }
    public var contents: Data? { get { fatalError() } set { fatalError() } }
    public var fileType: String? { get { fatalError() } set { fatalError() } }
    public var fileWrapper: FileWrapper? { get { fatalError() } set { fatalError() } }
    public var image: NSImage? { get { fatalError() } set { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(data contentData: Data?, ofType uti: String?) { fatalError() }
    public convenience init(fileWrapper: FileWrapper?) { fatalError() }
    public var lineLayoutPadding: CGFloat { get { fatalError() } set { fatalError() } }
    public class func registerViewProviderClass(_ textAttachmentViewProviderClass: AnyClass, forFileType fileType: String) { fatalError() }
    public class func textAttachmentViewProviderClass(forFileType fileType: String) -> AnyClass? { fatalError() }
    public var usesTextAttachmentView: Bool { get { fatalError() } }
}

public extension NSTextAttachmentViewProvider {
    public func attachmentBounds(for attributes: [NSAttributedString.Key : Any], location: NSTextLocation, textContainer: NSTextContainer?, proposedLineFragment: CGRect, position: CGPoint) -> CGRect { fatalError() }
    public convenience init(textAttachment: NSTextAttachment, parentView: NSView?, textLayoutManager: NSTextLayoutManager?, location: NSTextLocation) { fatalError() }
    public func loadView() { fatalError() }
    public var location: NSTextLocation { get { fatalError() } }
    public var textAttachment: NSTextAttachment? { get { fatalError() } }
    public var textLayoutManager: NSTextLayoutManager? { get { fatalError() } }
    public var tracksTextAttachmentViewBounds: Bool { get { fatalError() } set { fatalError() } }
    public var view: NSView? { get { fatalError() } set { fatalError() } }
}

public extension NSTextBlock {
    public var backgroundColor: NSColor? { get { fatalError() } set { fatalError() } }
    public func borderColor(for edge: NSRectEdge) -> NSColor? { fatalError() }
    public func boundsRect(forContentRect contentRect: NSRect, in rect: NSRect, textContainer: NSTextContainer, characterRange charRange: NSRange) -> NSRect { fatalError() }
    public var contentWidth: CGFloat { get { fatalError() } }
    public var contentWidthValueType: NSTextBlock.ValueType { get { fatalError() } }
    public func drawBackground(withFrame frameRect: NSRect, in controlView: NSView, characterRange charRange: NSRange, layoutManager: NSLayoutManager) { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public func rectForLayout(at startingPoint: NSPoint, in rect: NSRect, textContainer: NSTextContainer, characterRange charRange: NSRange) -> NSRect { fatalError() }
    public func setBorderColor(_ color: NSColor?) { fatalError() }
    public func setBorderColor(_ color: NSColor?, for edge: NSRectEdge) { fatalError() }
    public func setContentWidth(_ val: CGFloat, type: NSTextBlock.ValueType) { fatalError() }
    public func setValue(_ val: CGFloat, type: NSTextBlock.ValueType, for dimension: NSTextBlock.Dimension) { fatalError() }
    public func setWidth(_ val: CGFloat, type: NSTextBlock.ValueType, for layer: NSTextBlock.Layer) { fatalError() }
    public func setWidth(_ val: CGFloat, type: NSTextBlock.ValueType, for layer: NSTextBlock.Layer, edge: NSRectEdge) { fatalError() }
    public func value(for dimension: NSTextBlock.Dimension) -> CGFloat { fatalError() }
    public func valueType(for dimension: NSTextBlock.Dimension) -> NSTextBlock.ValueType { fatalError() }
    public var verticalAlignment: NSTextBlock.VerticalAlignment { get { fatalError() } set { fatalError() } }
    public func width(for layer: NSTextBlock.Layer, edge: NSRectEdge) -> CGFloat { fatalError() }
    public func widthValueType(for layer: NSTextBlock.Layer, edge: NSRectEdge) -> NSTextBlock.ValueType { fatalError() }
}

public extension NSTextBlock.Dimension {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSTextBlock.Layer {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSTextBlock.ValueType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSTextBlock.VerticalAlignment {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSTextCheckingController {
    public func changeSpelling(_ sender: Any?) { fatalError() }
    public func checkSpelling(_ sender: Any?) { fatalError() }
    public func checkText(in range: NSRange, types checkingTypes: NSTextCheckingTypes, options: [NSSpellChecker.OptionKey : Any]) { fatalError() }
    public func checkTextInDocument(_ sender: Any?) { fatalError() }
    public func checkTextInSelection(_ sender: Any?) { fatalError() }
    public var client: NSTextCheckingClient { get { fatalError() } }
    public func considerTextChecking(for range: NSRange) { fatalError() }
    public func didChangeSelectedRange() { fatalError() }
    public func didChangeText(in range: NSRange) { fatalError() }
    public func ignoreSpelling(_ sender: Any?) { fatalError() }
    public convenience init(client: NSTextCheckingClient) { fatalError() }
    public func insertedText(in range: NSRange) { fatalError() }
    public func invalidate() { fatalError() }
    public func menu(at location: Int, clickedOnSelection: Bool, effectiveRange: NSRangePointer) -> NSMenu? { fatalError() }
    public func orderFrontSubstitutionsPanel(_ sender: Any?) { fatalError() }
    public func showGuessPanel(_ sender: Any?) { fatalError() }
    public var spellCheckerDocumentTag: Int { get { fatalError() } set { fatalError() } }
    public func updateCandidates() { fatalError() }
    public func validAnnotations() -> [NSAttributedString.Key] { fatalError() }
}

public extension NSTextContainer {
    public var containerSize: NSSize { get { fatalError() } set { fatalError() } }
    public func contains(_ point: NSPoint) -> Bool { fatalError() }
    public var exclusionPaths: [NSBezierPath] { get { fatalError() } set { fatalError() } }
    public var heightTracksTextView: Bool { get { fatalError() } set { fatalError() } }
    public convenience init(coder: NSCoder) { fatalError() }
    public convenience init(containerSize aContainerSize: NSSize) { fatalError() }
    public convenience init(size: CGSize) { fatalError() }
    public var isSimpleRectangularTextContainer: Bool { get { fatalError() } }
    // UNPARSED var: unowned(unsafe) var layoutManager: NSLayoutManager? { get set }
    public var lineBreakMode: NSLineBreakMode { get { fatalError() } set { fatalError() } }
    public var lineFragmentPadding: CGFloat { get { fatalError() } set { fatalError() } }
    public func lineFragmentRect(forProposedRect proposedRect: CGRect, at characterIndex: Int, writingDirection baseWritingDirection: NSWritingDirection, remaining remainingRect: UnsafeMutablePointer<CGRect>?) -> CGRect { fatalError() }
    public func lineFragmentRect(forProposedRect proposedRect: NSRect, sweepDirection: NSLineSweepDirection, movementDirection: NSLineMovementDirection, remaining remainingRect: NSRectPointer?) -> NSRect { fatalError() }
    public var maximumNumberOfLines: Int { get { fatalError() } set { fatalError() } }
    public func replaceLayoutManager(_ newLayoutManager: NSLayoutManager) { fatalError() }
    public var size: CGSize { get { fatalError() } set { fatalError() } }
    public var textLayoutManager: NSTextLayoutManager? { get { fatalError() } }
    public var textView: NSTextView? { get { fatalError() } set { fatalError() } }
    public var widthTracksTextView: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSTextContentManager {
    public func addTextLayoutManager(_ textLayoutManager: NSTextLayoutManager) { fatalError() }
    public var automaticallySynchronizesTextLayoutManagers: Bool { get { fatalError() } set { fatalError() } }
    public var automaticallySynchronizesToBackingStore: Bool { get { fatalError() } set { fatalError() } }
    public var delegate: (NSTextContentManagerDelegate)? { get { fatalError() } set { fatalError() } }
    public var hasEditingTransaction: Bool { get { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public func performEditingTransaction(_ transaction: () -> Void) { fatalError() }
    public var primaryTextLayoutManager: NSTextLayoutManager? { get { fatalError() } set { fatalError() } }
    public func recordEditAction(in originalTextRange: NSTextRange, newTextRange: NSTextRange) { fatalError() }
    public func removeTextLayoutManager(_ textLayoutManager: NSTextLayoutManager) { fatalError() }
    public func synchronizeTextLayoutManagers() async throws { fatalError() }
    public func synchronizeTextLayoutManagers(_ completionHandler: (@Sendable ((any Error)?) -> Void)?) { fatalError() }
    public func textElements(for range: NSTextRange) -> [NSTextElement] { fatalError() }
    public var textLayoutManagers: [NSTextLayoutManager] { get { fatalError() } }
}

public extension NSTextContentManager.EnumerationOptions {
    public static var reverse: NSTextContentManager.EnumerationOptions { fatalError() }
}

public extension NSTextContentStorage {
    public func adjustedRange(from textRange: NSTextRange, forEditingTextSelection: Bool) -> NSTextRange? { fatalError() }
    public var attributedString: NSAttributedString? { get { fatalError() } set { fatalError() } }
    public func attributedString(for textElement: NSTextElement) -> NSAttributedString? { fatalError() }
    public func location(_ location: NSTextLocation, offsetBy offset: Int) -> (NSTextLocation)? { fatalError() }
    public func offset(from: NSTextLocation, to: NSTextLocation) -> Int { fatalError() }
    public func textElement(for attributedString: NSAttributedString) -> NSTextElement? { fatalError() }
}

public extension NSTextCursorAccessoryPlacement {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSTextElement {
    public var childElements: [NSTextElement] { get { fatalError() } }
    public var elementRange: NSTextRange? { get { fatalError() } set { fatalError() } }
    public convenience init(textContentManager: NSTextContentManager?) { fatalError() }
    public var isRepresentedElement: Bool { get { fatalError() } }
    public var parent: NSTextElement? { get { fatalError() } }
    public var textContentManager: NSTextContentManager? { get { fatalError() } set { fatalError() } }
}

public extension NSTextField {
    public var allowsCharacterPickerTouchBarItem: Bool { get { fatalError() } set { fatalError() } }
    public var allowsDefaultTighteningForTruncation: Bool { get { fatalError() } set { fatalError() } }
    public var allowsEditingTextAttributes: Bool { get { fatalError() } set { fatalError() } }
    public var bezelStyle: NSTextField.BezelStyle { get { fatalError() } set { fatalError() } }
    public var delegate: (NSTextFieldDelegate)? { get { fatalError() } set { fatalError() } }
    public var importsGraphics: Bool { get { fatalError() } set { fatalError() } }
    public var isAutomaticTextCompletionEnabled: Bool { get { fatalError() } set { fatalError() } }
    public var isBordered: Bool { get { fatalError() } set { fatalError() } }
    public var isSelectable: Bool { get { fatalError() } set { fatalError() } }
    public var lineBreakStrategy: NSParagraphStyle.LineBreakStrategy { get { fatalError() } set { fatalError() } }
    public var maximumNumberOfLines: Int { get { fatalError() } set { fatalError() } }
    public var placeholderAttributedString: NSAttributedString? { get { fatalError() } set { fatalError() } }
    public var placeholderString: String? { get { fatalError() } set { fatalError() } }
    public var preferredMaxLayoutWidth: CGFloat { get { fatalError() } set { fatalError() } }
    public func selectText(_ sender: Any?) { fatalError() }
    public var suggestionsDelegate: (NSTextSuggestionsDelegate)? { get { fatalError() } set { fatalError() } }
    public func textDidBeginEditing(_ notification: Notification) { fatalError() }
    public func textDidChange(_ notification: Notification) { fatalError() }
    public func textDidEndEditing(_ notification: Notification) { fatalError() }
    public func textShouldBeginEditing(_ textObject: NSText) -> Bool { fatalError() }
    public func textShouldEndEditing(_ textObject: NSText) -> Bool { fatalError() }
}

public extension NSTextField.BezelStyle {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSTextFieldCell {
    public var allowedInputSourceLocales: [String]? { get { fatalError() } set { fatalError() } }
    public var backgroundColor: NSColor? { get { fatalError() } set { fatalError() } }
    public var bezelStyle: NSTextField.BezelStyle { get { fatalError() } set { fatalError() } }
    public var drawsBackground: Bool { get { fatalError() } set { fatalError() } }
    public var placeholderAttributedString: NSAttributedString? { get { fatalError() } set { fatalError() } }
    public var placeholderString: String? { get { fatalError() } set { fatalError() } }
    public func setWantsNotificationForMarkedText(_ flag: Bool) { fatalError() }
    public var textColor: NSColor? { get { fatalError() } set { fatalError() } }
}

public extension NSTextFinder {
    public func cancelFindIndicator() { fatalError() }
    // UNPARSED var: unowned(unsafe) var client: (NSTextFinderClient)? { get set }
    public class func drawIncrementalMatchHighlight(in rect: NSRect) { fatalError() }
    // UNPARSED var: unowned(unsafe) var findBarContainer: (NSTextFinderBarContainer)? { get set }
    public var findIndicatorNeedsUpdate: Bool { get { fatalError() } set { fatalError() } }
    public var incrementalMatchRanges: [NSValue] { get { fatalError() } }
    public var incrementalSearchingShouldDimContentView: Bool { get { fatalError() } set { fatalError() } }
    public convenience init(coder: NSCoder) { fatalError() }
    public var isIncrementalSearchingEnabled: Bool { get { fatalError() } set { fatalError() } }
    public func noteClientStringWillChange() { fatalError() }
    public func performAction(_ op: NSTextFinder.Action) { fatalError() }
    public func validateAction(_ op: NSTextFinder.Action) -> Bool { fatalError() }
}

public extension NSTextFinder.Action {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSTextFinder.MatchingType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSTextInputContext {
    public var acceptsGlyphInfo: Bool { get { fatalError() } set { fatalError() } }
    public func activate() { fatalError() }
    public var allowedInputSourceLocales: [String]? { get { fatalError() } set { fatalError() } }
    public var client: NSTextInputClient { get { fatalError() } }
    public class var current: NSTextInputContext? { fatalError() }
    public func deactivate() { fatalError() }
    public func discardMarkedText() { fatalError() }
    public func handleEvent(_ event: NSEvent) -> Bool { fatalError() }
    public convenience init(client: NSTextInputClient) { fatalError() }
    public func invalidateCharacterCoordinates() { fatalError() }
    public var keyboardInputSources: [NSTextInputSourceIdentifier]? { get { fatalError() } }
    public class var keyboardSelectionDidChangeNotification: NSNotification.Name { fatalError() }
    public class func localizedName(forInputSource inputSourceIdentifier: NSTextInputSourceIdentifier) -> String? { fatalError() }
    public var selectedKeyboardInputSource: NSTextInputSourceIdentifier? { get { fatalError() } set { fatalError() } }
    public func textInputClientDidEndScrollingOrZooming() { fatalError() }
    public func textInputClientWillStartScrollingOrZooming() { fatalError() }
}

public extension NSTextInputTraitType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSTextInsertionIndicator {
    public var automaticModeOptions: NSTextInsertionIndicator.AutomaticModeOptions { get { fatalError() } set { fatalError() } }
    public var color: NSColor! { get { fatalError() } set { fatalError() } }
    public var displayMode: NSTextInsertionIndicator.DisplayMode { get { fatalError() } set { fatalError() } }
    public var effectsViewInserter: ((NSView) -> Void)? { get { fatalError() } set { fatalError() } }
}

public extension NSTextInsertionIndicator.AutomaticModeOptions {
    public static var showEffectsView: NSTextInsertionIndicator.AutomaticModeOptions { fatalError() }
    public static var showWhileTracking: NSTextInsertionIndicator.AutomaticModeOptions { fatalError() }
}

public extension NSTextInsertionIndicator.DisplayMode {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSTextLayoutFragment {
    public var bottomMargin: CGFloat { get { fatalError() } }
    public func draw(at point: CGPoint, in context: CGContext) { fatalError() }
    public func frameForTextAttachment(at location: NSTextLocation) -> CGRect { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(textElement: NSTextElement, range rangeInElement: NSTextRange?) { fatalError() }
    public func invalidateLayout() { fatalError() }
    public var layoutFragmentFrame: CGRect { get { fatalError() } }
    public var layoutQueue: OperationQueue? { get { fatalError() } set { fatalError() } }
    public var leadingPadding: CGFloat { get { fatalError() } }
    public var rangeInElement: NSTextRange { get { fatalError() } }
    public var renderingSurfaceBounds: CGRect { get { fatalError() } }
    public var state: NSTextLayoutFragment.State { get { fatalError() } }
    public var textAttachmentViewProviders: [NSTextAttachmentViewProvider] { get { fatalError() } }
    public var textElement: NSTextElement? { get { fatalError() } }
    public var textLayoutManager: NSTextLayoutManager? { get { fatalError() } }
    public func textLineFragment(for textLocation: NSTextLocation, isUpstreamAffinity: Bool) -> NSTextLineFragment? { fatalError() }
    public func textLineFragment(forVerticalOffset verticalOffset: CGFloat, requiresExactMatch: Bool) -> NSTextLineFragment? { fatalError() }
    public var textLineFragments: [NSTextLineFragment] { get { fatalError() } }
    public var topMargin: CGFloat { get { fatalError() } }
    public var trailingPadding: CGFloat { get { fatalError() } }
}

public extension NSTextLayoutFragment.EnumerationOptions {
    public static var ensuresExtraLineFragment: NSTextLayoutFragment.EnumerationOptions { fatalError() }
    public static var ensuresLayout: NSTextLayoutFragment.EnumerationOptions { fatalError() }
    public static var estimatesSize: NSTextLayoutFragment.EnumerationOptions { fatalError() }
    public static var reverse: NSTextLayoutFragment.EnumerationOptions { fatalError() }
}

public extension NSTextLayoutFragment.State {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSTextLayoutManager {
    public func addRenderingAttribute(_ renderingAttribute: NSAttributedString.Key, value: Any?, for textRange: NSTextRange) { fatalError() }
    public var delegate: (NSTextLayoutManagerDelegate)? { get { fatalError() } set { fatalError() } }
    public func ensureLayout(for bounds: CGRect) { fatalError() }
    public func enumerateRenderingAttributes(from location: NSTextLocation, reverse: Bool, using block: (NSTextLayoutManager, [NSAttributedString.Key : Any], NSTextRange) -> Bool) { fatalError() }
    public func enumerateTextLayoutFragments(from location: (NSTextLocation)?, options: NSTextLayoutFragment.EnumerationOptions, using block: (NSTextLayoutFragment) -> Bool) -> (NSTextLocation)? { fatalError() }
    public func enumerateTextSegments(in textRange: NSTextRange, type: NSTextLayoutManager.SegmentType, options: NSTextLayoutManager.SegmentOptions, using block: (NSTextRange?, CGRect, CGFloat, NSTextContainer) -> Bool) { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public func invalidateLayout(for range: NSTextRange) { fatalError() }
    public func invalidateRenderingAttributes(for textRange: NSTextRange) { fatalError() }
    public var layoutQueue: OperationQueue? { get { fatalError() } set { fatalError() } }
    public var limitsLayoutForSuspiciousContents: Bool { get { fatalError() } set { fatalError() } }
    public class var linkRenderingAttributes: [NSAttributedString.Key : Any] { fatalError() }
    public func removeRenderingAttribute(_ renderingAttribute: NSAttributedString.Key, for textRange: NSTextRange) { fatalError() }
    public func renderingAttributes(forLink link: Any, at location: NSTextLocation) -> [NSAttributedString.Key : Any] { fatalError() }
    public var renderingAttributesValidator: ((NSTextLayoutManager, NSTextLayoutFragment) -> Void)? { get { fatalError() } set { fatalError() } }
    public func replace(_ textContentManager: NSTextContentManager) { fatalError() }
    public func replaceContents(in range: NSTextRange, with attributedString: NSAttributedString) { fatalError() }
    public func setRenderingAttributes(_ renderingAttributes: [NSAttributedString.Key : Any], for textRange: NSTextRange) { fatalError() }
    public var textContainer: NSTextContainer? { get { fatalError() } set { fatalError() } }
    public var textContentManager: NSTextContentManager? { get { fatalError() } }
    public func textLayoutFragment(for location: NSTextLocation) -> NSTextLayoutFragment? { fatalError() }
    public var textSelectionNavigation: NSTextSelectionNavigation { get { fatalError() } set { fatalError() } }
    public var textSelections: [NSTextSelection] { get { fatalError() } set { fatalError() } }
    public var textViewportLayoutController: NSTextViewportLayoutController { get { fatalError() } }
    public var usageBoundsForTextContainer: CGRect { get { fatalError() } }
    public var usesFontLeading: Bool { get { fatalError() } set { fatalError() } }
    public var usesHyphenation: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSTextLayoutManager.SegmentOptions {
    public static var headSegmentExtended: NSTextLayoutManager.SegmentOptions { fatalError() }
    public static var middleFragmentsExcluded: NSTextLayoutManager.SegmentOptions { fatalError() }
    public static var rangeNotRequired: NSTextLayoutManager.SegmentOptions { fatalError() }
    public static var tailSegmentExtended: NSTextLayoutManager.SegmentOptions { fatalError() }
    public static var upstreamAffinity: NSTextLayoutManager.SegmentOptions { fatalError() }
}

public extension NSTextLayoutManager.SegmentType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSTextLineFragment {
    public var attributedString: NSAttributedString { get { fatalError() } }
    public func characterIndex(for point: CGPoint) -> Int { fatalError() }
    public var characterRange: NSRange { get { fatalError() } }
    public func draw(at point: CGPoint, in context: CGContext) { fatalError() }
    public func fractionOfDistanceThroughGlyph(for point: CGPoint) -> CGFloat { fatalError() }
    public var glyphOrigin: CGPoint { get { fatalError() } }
    public convenience init(attributedString: NSAttributedString, range: NSRange) { fatalError() }
    public convenience init?(coder aDecoder: NSCoder) { fatalError() }
    public convenience init(string: String, attributes: [NSAttributedString.Key : Any], range: NSRange) { fatalError() }
    public func locationForCharacter(at index: Int) -> CGPoint { fatalError() }
    public var typographicBounds: CGRect { get { fatalError() } }
}

public extension NSTextList {
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(markerFormat: NSTextList.MarkerFormat, options: Int) { fatalError() }
    public convenience init(markerFormat: NSTextList.MarkerFormat, options: NSTextList.Options, startingItemNumber: Int) { fatalError() }
    public var isOrdered: Bool { get { fatalError() } }
    public var listOptions: NSTextList.Options { get { fatalError() } }
    public func marker(forItemNumber itemNumber: Int) -> String { fatalError() }
    public var markerFormat: NSTextList.MarkerFormat { get { fatalError() } }
    public var startingItemNumber: Int { get { fatalError() } set { fatalError() } }
}

public extension NSTextList.MarkerFormat {
    public static var box: NSTextList.MarkerFormat { fatalError() }
    public static var check: NSTextList.MarkerFormat { fatalError() }
    public static var circle: NSTextList.MarkerFormat { fatalError() }
    public static var decimal: NSTextList.MarkerFormat { fatalError() }
    public static var diamond: NSTextList.MarkerFormat { fatalError() }
    public static var disc: NSTextList.MarkerFormat { fatalError() }
    public static var hyphen: NSTextList.MarkerFormat { fatalError() }
    public static var lowercaseAlpha: NSTextList.MarkerFormat { fatalError() }
    public static var lowercaseHexadecimal: NSTextList.MarkerFormat { fatalError() }
    public static var lowercaseLatin: NSTextList.MarkerFormat { fatalError() }
    public static var lowercaseRoman: NSTextList.MarkerFormat { fatalError() }
    public static var octal: NSTextList.MarkerFormat { fatalError() }
    public static var square: NSTextList.MarkerFormat { fatalError() }
    public static var uppercaseAlpha: NSTextList.MarkerFormat { fatalError() }
    public static var uppercaseHexadecimal: NSTextList.MarkerFormat { fatalError() }
    public static var uppercaseLatin: NSTextList.MarkerFormat { fatalError() }
    public static var uppercaseRoman: NSTextList.MarkerFormat { fatalError() }
}

public extension NSTextList.Options {
    public static var prependEnclosingMarker: NSTextList.Options { fatalError() }
}

public extension NSTextListElement {
    public var contents: NSAttributedString? { get { fatalError() } }
    public convenience init?(childElements children: [NSTextListElement], textList: NSTextList, nestingLevel: Int) { fatalError() }
    public convenience init?(children: [NSTextListElement], textList: NSTextList, nestingLevel: Int) { fatalError() }
    public convenience init(contents: NSAttributedString, markerAttributes: [NSAttributedString.Key : Any]?, textList: NSTextList, childElements children: [NSTextListElement]?) { fatalError() }
    public convenience init(contents: NSAttributedString, markerAttributes: [NSAttributedString.Key : Any]?, textList: NSTextList, children: [NSTextListElement]?) { fatalError() }
    public convenience init(parent: NSTextListElement?, textList: NSTextList, contents: NSAttributedString?, markerAttributes: [NSAttributedString.Key : Any]?, children: [NSTextListElement]?) { fatalError() }
    public convenience init(parentElement parent: NSTextListElement?, textList: NSTextList, contents: NSAttributedString?, markerAttributes: [NSAttributedString.Key : Any]?, childElements children: [NSTextListElement]?) { fatalError() }
    public var markerAttributes: [NSAttributedString.Key : Any]? { get { fatalError() } }
    public var textList: NSTextList { get { fatalError() } }
}

public extension NSTextMovement {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSTextParagraph {
    public var attributedString: NSAttributedString { get { fatalError() } }
    public convenience init(attributedString: NSAttributedString?) { fatalError() }
    public var paragraphContentRange: NSTextRange? { get { fatalError() } }
    public var paragraphSeparatorRange: NSTextRange? { get { fatalError() } }
}

public extension NSTextRange {
    public func contains(_ textRange: NSTextRange) -> Bool { fatalError() }
    public var endLocation: NSTextLocation { get { fatalError() } }
    public convenience init(location: NSTextLocation) { fatalError() }
    public convenience init?(location: NSTextLocation, end endLocation: (NSTextLocation)?) { fatalError() }
    public convenience init?(location: NSTextLocation, endLocation: (NSTextLocation)?) { fatalError() }
    public func intersection(_ textRange: NSTextRange) -> Self? { fatalError() }
    public func intersects(_ textRange: NSTextRange) -> Bool { fatalError() }
    public var isEmpty: Bool { get { fatalError() } }
    public func isEqual(to textRange: NSTextRange) -> Bool { fatalError() }
    public var location: NSTextLocation { get { fatalError() } }
    public func union(_ textRange: NSTextRange) -> Self { fatalError() }
}

public extension NSTextScalingType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSTextSelection {
    public var affinity: NSTextSelection.Affinity { get { fatalError() } }
    public var anchorPositionOffset: CGFloat { get { fatalError() } set { fatalError() } }
    public var granularity: NSTextSelection.Granularity { get { fatalError() } }
    public convenience init(_ location: NSTextLocation, affinity: NSTextSelection.Affinity) { fatalError() }
    public convenience init(_ textRanges: [NSTextRange], affinity: NSTextSelection.Affinity, granularity: NSTextSelection.Granularity) { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(location: NSTextLocation, affinity: NSTextSelection.Affinity) { fatalError() }
    public convenience init(range: NSTextRange, affinity: NSTextSelection.Affinity, granularity: NSTextSelection.Granularity) { fatalError() }
    public convenience init(ranges textRanges: [NSTextRange], affinity: NSTextSelection.Affinity, granularity: NSTextSelection.Granularity) { fatalError() }
    public var isLogical: Bool { get { fatalError() } set { fatalError() } }
    public var isTransient: Bool { get { fatalError() } }
    public var secondarySelectionLocation: (NSTextLocation)? { get { fatalError() } set { fatalError() } }
    public var textRanges: [NSTextRange] { get { fatalError() } }
    public func textSelection(_ textRanges: [NSTextRange]) -> NSTextSelection { fatalError() }
    public var typingAttributes: [NSAttributedString.Key : Any] { get { fatalError() } set { fatalError() } }
}

public extension NSTextSelection.Affinity {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSTextSelection.Granularity {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSTextSelectionNavigation {
    public var allowsNonContiguousRanges: Bool { get { fatalError() } set { fatalError() } }
    public func deletionRanges(for textSelection: NSTextSelection, direction: NSTextSelectionNavigation.Direction, destination: NSTextSelectionNavigation.Destination, allowsDecomposition: Bool) -> [NSTextRange] { fatalError() }
    public func destinationSelection(for textSelection: NSTextSelection, direction: NSTextSelectionNavigation.Direction, destination: NSTextSelectionNavigation.Destination, extending: Bool, confined: Bool) -> NSTextSelection? { fatalError() }
    public func flushLayoutCache() { fatalError() }
    public convenience init(dataSource: NSTextSelectionDataSource) { fatalError() }
    public func resolvedInsertionLocation(for textSelection: NSTextSelection, writingDirection: NSTextSelectionNavigation.WritingDirection) -> (NSTextLocation)? { fatalError() }
    public var rotatesCoordinateSystemForLayoutOrientation: Bool { get { fatalError() } set { fatalError() } }
    public func textSelection(for selectionGranularity: NSTextSelection.Granularity, enclosing textSelection: NSTextSelection) -> NSTextSelection { fatalError() }
    public func textSelection(for selectionGranularity: NSTextSelection.Granularity, enclosing point: CGPoint, inContainerAt location: NSTextLocation) -> NSTextSelection? { fatalError() }
    public var textSelectionDataSource: (NSTextSelectionDataSource)? { get { fatalError() } }
    public func textSelections(interactingAt point: CGPoint, inContainerAt containerLocation: NSTextLocation, anchors: [NSTextSelection], modifiers: NSTextSelectionNavigation.Modifier, selecting: Bool, bounds: CGRect) -> [NSTextSelection] { fatalError() }
}

public extension NSTextSelectionNavigation.Destination {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSTextSelectionNavigation.Direction {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSTextSelectionNavigation.LayoutOrientation {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSTextSelectionNavigation.Modifier {
    public static var extend: NSTextSelectionNavigation.Modifier { fatalError() }
    public static var multiple: NSTextSelectionNavigation.Modifier { fatalError() }
    public static var visual: NSTextSelectionNavigation.Modifier { fatalError() }
}

public extension NSTextSelectionNavigation.WritingDirection {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSTextStorage {
    public func addLayoutManager(_ aLayoutManager: NSLayoutManager) { fatalError() }
    public var attributeRuns: [NSTextStorage] { get { fatalError() } set { fatalError() } }
    public var changeInLength: Int { get { fatalError() } }
    public var characters: [NSTextStorage] { get { fatalError() } set { fatalError() } }
    public var delegate: (NSTextStorageDelegate)? { get { fatalError() } set { fatalError() } }
    public class var didProcessEditingNotification: NSNotification.Name { fatalError() }
    public func edited(_ editedMask: NSTextStorageEditActions, range editedRange: NSRange, changeInLength delta: Int) { fatalError() }
    public var editedMask: NSTextStorageEditActions { get { fatalError() } }
    public var editedRange: NSRange { get { fatalError() } }
    public func ensureAttributesAreFixed(in range: NSRange) { fatalError() }
    public var fixesAttributesLazily: Bool { get { fatalError() } }
    public var font: NSFont? { get { fatalError() } set { fatalError() } }
    public var foregroundColor: NSColor? { get { fatalError() } set { fatalError() } }
    public func invalidateAttributes(in range: NSRange) { fatalError() }
    public var layoutManagers: [NSLayoutManager] { get { fatalError() } }
    public var paragraphs: [NSTextStorage] { get { fatalError() } set { fatalError() } }
    public func processEditing() { fatalError() }
    public func removeLayoutManager(_ aLayoutManager: NSLayoutManager) { fatalError() }
    public var textStorageObserver: (NSTextStorageObserving)? { get { fatalError() } set { fatalError() } }
    public class var willProcessEditingNotification: NSNotification.Name { fatalError() }
    public var words: [NSTextStorage] { get { fatalError() } set { fatalError() } }
}

public extension NSTextStorageEditActions {
    public static var editedAttributes: NSTextStorageEditActions { fatalError() }
    public static var editedCharacters: NSTextStorageEditActions { fatalError() }
}

public extension NSTextTab {
    public var alignment: NSTextAlignment { get { fatalError() } }
    public class func columnTerminators(for aLocale: Locale?) -> CharacterSet { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(textAlignment alignment: NSTextAlignment, location loc: CGFloat, options: [NSTextTab.OptionKey : Any]) { fatalError() }
    public convenience init(type: NSParagraphStyle.TextTabType, location loc: CGFloat) { fatalError() }
    public var location: CGFloat { get { fatalError() } }
    public var options: [NSTextTab.OptionKey : Any] { get { fatalError() } }
    public var tabStopType: NSParagraphStyle.TextTabType { get { fatalError() } }
}

public extension NSTextTab.OptionKey {
    public static var columnTerminators: NSTextTab.OptionKey { fatalError() }
}

public extension NSTextTable {
    public var collapsesBorders: Bool { get { fatalError() } set { fatalError() } }
    public var hidesEmptyCells: Bool { get { fatalError() } set { fatalError() } }
    public var layoutAlgorithm: NSTextTable.LayoutAlgorithm { get { fatalError() } set { fatalError() } }
    public var numberOfColumns: Int { get { fatalError() } set { fatalError() } }
    public func rect(for block: NSTextTableBlock, layoutAt startingPoint: NSPoint, in rect: NSRect, textContainer: NSTextContainer, characterRange charRange: NSRange) -> NSRect { fatalError() }
}

public extension NSTextTable.LayoutAlgorithm {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSTextTableBlock {
    public var columnSpan: Int { get { fatalError() } }
    public convenience init(table: NSTextTable, startingRow row: Int, rowSpan: Int, startingColumn col: Int, columnSpan colSpan: Int) { fatalError() }
    public var rowSpan: Int { get { fatalError() } }
    public var startingColumn: Int { get { fatalError() } }
    public var startingRow: Int { get { fatalError() } }
    public var table: NSTextTable { get { fatalError() } }
}

public extension NSTextView {
    public var acceptableDragTypes: [NSPasteboard.PasteboardType] { get { fatalError() } }
    public var acceptsGlyphInfo: Bool { get { fatalError() } set { fatalError() } }
    public func alignJustified(_ sender: Any?) { fatalError() }
    public var allowedInputSourceLocales: [String]? { get { fatalError() } set { fatalError() } }
    public var allowedWritingToolsResultOptions: NSWritingToolsResultOptions { get { fatalError() } set { fatalError() } }
    public var allowsCharacterPickerTouchBarItem: Bool { get { fatalError() } set { fatalError() } }
    public var allowsDocumentBackgroundColorChange: Bool { get { fatalError() } set { fatalError() } }
    public var allowsImageEditing: Bool { get { fatalError() } set { fatalError() } }
    public var allowsUndo: Bool { get { fatalError() } set { fatalError() } }
    public func breakUndoCoalescing() { fatalError() }
    public func changeAttributes(_ sender: Any?) { fatalError() }
    public func changeColor(_ sender: Any?) { fatalError() }
    public func changeDocumentBackgroundColor(_ sender: Any?) { fatalError() }
    public func changeLayoutOrientation(_ sender: Any?) { fatalError() }
    public func characterIndexForInsertion(at point: NSPoint) -> Int { fatalError() }
    public func checkText(in range: NSRange, types checkingTypes: NSTextCheckingTypes, options: [NSSpellChecker.OptionKey : Any]) { fatalError() }
    public func checkTextInDocument(_ sender: Any?) { fatalError() }
    public func checkTextInSelection(_ sender: Any?) { fatalError() }
    public func cleanUpAfterDragOperation() { fatalError() }
    public func clicked(onLink link: Any, at charIndex: Int) { fatalError() }
    public func complete(_ sender: Any?) { fatalError() }
    public func completions(forPartialWordRange charRange: NSRange, indexOfSelectedItem index: UnsafeMutablePointer<Int>) -> [String]? { fatalError() }
    public var defaultParagraphStyle: NSParagraphStyle? { get { fatalError() } set { fatalError() } }
    public var delegate: (NSTextViewDelegate)? { get { fatalError() } set { fatalError() } }
    public class var didChangeSelectionNotification: NSNotification.Name { fatalError() }
    public func didChangeText() { fatalError() }
    public class var didChangeTypingAttributesNotification: NSNotification.Name { fatalError() }
    public class var didSwitchToNSLayoutManagerNotification: NSNotification.Name { fatalError() }
    public var displaysLinkToolTips: Bool { get { fatalError() } set { fatalError() } }
    public func dragImageForSelection(with event: NSEvent, origin: NSPointPointer?) -> NSImage? { fatalError() }
    public func dragOperation(for dragInfo: NSDraggingInfo, type: NSPasteboard.PasteboardType) -> NSDragOperation { fatalError() }
    public func dragSelection(with event: NSEvent, offset mouseOffset: NSSize, slideBack: Bool) -> Bool { fatalError() }
    public func drawBackground(in rect: NSRect) { fatalError() }
    public func drawInsertionPoint(in rect: NSRect, color: NSColor, turnedOn flag: Bool) { fatalError() }
    public func drawTextHighlightBackground(for textRange: NSTextRange, origin: NSPoint) { fatalError() }
    public var drawsBackground: Bool { get { fatalError() } set { fatalError() } }
    public var enabledTextCheckingTypes: NSTextCheckingTypes { get { fatalError() } set { fatalError() } }
    public class func fieldEditor() -> Self { fatalError() }
    public func handleTextCheckingResults(_ results: [NSTextCheckingResult], forRange range: NSRange, types checkingTypes: NSTextCheckingTypes, options: [NSSpellChecker.OptionKey : Any], orthography: NSOrthography, wordCount: Int) { fatalError() }
    public var importsGraphics: Bool { get { fatalError() } set { fatalError() } }
    public var inlinePredictionType: NSTextInputTraitType { get { fatalError() } set { fatalError() } }
    public func insertCompletion(_ word: String, forPartialWordRange charRange: NSRange, movement: Int, isFinal flag: Bool) { fatalError() }
    public var insertionPointColor: NSColor! { get { fatalError() } set { fatalError() } }
    public func invalidateTextContainerOrigin() { fatalError() }
    public var isAutomaticDashSubstitutionEnabled: Bool { get { fatalError() } set { fatalError() } }
    public var isAutomaticDataDetectionEnabled: Bool { get { fatalError() } set { fatalError() } }
    public var isAutomaticLinkDetectionEnabled: Bool { get { fatalError() } set { fatalError() } }
    public var isAutomaticQuoteSubstitutionEnabled: Bool { get { fatalError() } set { fatalError() } }
    public var isAutomaticSpellingCorrectionEnabled: Bool { get { fatalError() } set { fatalError() } }
    public var isAutomaticTextCompletionEnabled: Bool { get { fatalError() } set { fatalError() } }
    public var isAutomaticTextReplacementEnabled: Bool { get { fatalError() } set { fatalError() } }
    public var isCoalescingUndo: Bool { get { fatalError() } }
    public var isContinuousSpellCheckingEnabled: Bool { get { fatalError() } set { fatalError() } }
    public var isFieldEditor: Bool { get { fatalError() } set { fatalError() } }
    public var isGrammarCheckingEnabled: Bool { get { fatalError() } set { fatalError() } }
    public var isIncrementalSearchingEnabled: Bool { get { fatalError() } set { fatalError() } }
    public var isRulerVisible: Bool { get { fatalError() } set { fatalError() } }
    public var isSelectable: Bool { get { fatalError() } set { fatalError() } }
    public var isWritingToolsActive: Bool { get { fatalError() } }
    // UNPARSED var: unowned(unsafe) var layoutManager: NSLayoutManager? { get }
    public var linkTextAttributes: [NSAttributedString.Key : Any]? { get { fatalError() } set { fatalError() } }
    public func loosenKerning(_ sender: Any?) { fatalError() }
    public func lowerBaseline(_ sender: Any?) { fatalError() }
    public var markedTextAttributes: [NSAttributedString.Key : Any]? { get { fatalError() } set { fatalError() } }
    public var mathExpressionCompletionType: NSTextInputTraitType { get { fatalError() } set { fatalError() } }
    public func orderFrontLinkPanel(_ sender: Any?) { fatalError() }
    public func orderFrontListPanel(_ sender: Any?) { fatalError() }
    public func orderFrontSpacingPanel(_ sender: Any?) { fatalError() }
    public func orderFrontSubstitutionsPanel(_ sender: Any?) { fatalError() }
    public func orderFrontTablePanel(_ sender: Any?) { fatalError() }
    public func outline(_ sender: Any?) { fatalError() }
    public func pasteAsPlainText(_ sender: Any?) { fatalError() }
    public func pasteAsRichText(_ sender: Any?) { fatalError() }
    public func performFindPanelAction(_ sender: Any?) { fatalError() }
    public func performValidatedReplacement(in range: NSRange, with attributedString: NSAttributedString) -> Bool { fatalError() }
    public func preferredPasteboardType(from availableTypes: [NSPasteboard.PasteboardType], restrictedToTypesFrom allowedTypes: [NSPasteboard.PasteboardType]?) -> NSPasteboard.PasteboardType? { fatalError() }
    public func quickLookPreviewableItems(inRanges ranges: [NSValue]) -> [any QLPreviewItem] { fatalError() }
    public func raiseBaseline(_ sender: Any?) { fatalError() }
    public var rangeForUserCharacterAttributeChange: NSRange { get { fatalError() } }
    public var rangeForUserCompletion: NSRange { get { fatalError() } }
    public var rangeForUserParagraphAttributeChange: NSRange { get { fatalError() } }
    public var rangeForUserTextChange: NSRange { get { fatalError() } }
    public var rangesForUserCharacterAttributeChange: [NSValue]? { get { fatalError() } }
    public var rangesForUserParagraphAttributeChange: [NSValue]? { get { fatalError() } }
    public var rangesForUserTextChange: [NSValue]? { get { fatalError() } }
    public func readSelection(from pboard: NSPasteboard) -> Bool { fatalError() }
    public func readSelection(from pboard: NSPasteboard, type: NSPasteboard.PasteboardType) -> Bool { fatalError() }
    public var readablePasteboardTypes: [NSPasteboard.PasteboardType] { get { fatalError() } }
    public class func registerForServices() { fatalError() }
    public func replaceTextContainer(_ newContainer: NSTextContainer) { fatalError() }
    public class func scrollableDocumentContentTextView() -> NSScrollView { fatalError() }
    public class func scrollablePlainDocumentContentTextView() -> NSScrollView { fatalError() }
    public class func scrollableTextView() -> NSScrollView { fatalError() }
    public var selectedRanges: [NSValue] { get { fatalError() } set { fatalError() } }
    public var selectedTextAttributes: [NSAttributedString.Key : Any] { get { fatalError() } set { fatalError() } }
    public var selectionAffinity: NSSelectionAffinity { get { fatalError() } }
    public var selectionGranularity: NSSelectionGranularity { get { fatalError() } set { fatalError() } }
    public func selectionRange(forProposedRange proposedCharRange: NSRange, granularity: NSSelectionGranularity) -> NSRange { fatalError() }
    public func setAlignment(_ alignment: NSTextAlignment, range: NSRange) { fatalError() }
    public func setBaseWritingDirection(_ writingDirection: NSWritingDirection, range: NSRange) { fatalError() }
    public func setConstrainedFrameSize(_ desiredSize: NSSize) { fatalError() }
    public func setLayoutOrientation(_ orientation: NSLayoutManager.TextLayoutOrientation) { fatalError() }
    public func setSelectedRange(_ charRange: NSRange) { fatalError() }
    public func setSelectedRange(_ charRange: NSRange, affinity: NSSelectionAffinity, stillSelecting stillSelectingFlag: Bool) { fatalError() }
    public func setSelectedRanges(_ ranges: [NSValue], affinity: NSSelectionAffinity, stillSelecting stillSelectingFlag: Bool) { fatalError() }
    public func setSpellingState(_ value: Int, range charRange: NSRange) { fatalError() }
    public func shouldChangeText(in affectedCharRange: NSRange, replacementString: String?) -> Bool { fatalError() }
    public func shouldChangeText(inRanges affectedRanges: [NSValue], replacementStrings: [String]?) -> Bool { fatalError() }
    public var shouldDrawInsertionPoint: Bool { get { fatalError() } }
    public func showFindIndicator(for charRange: NSRange) { fatalError() }
    public func smartDeleteRange(forProposedRange proposedCharRange: NSRange) -> NSRange { fatalError() }
    public func smartInsert(afterStringFor pasteString: String, replacing charRangeToReplace: NSRange) -> String? { fatalError() }
    public func smartInsert(beforeStringFor pasteString: String, replacing charRangeToReplace: NSRange) -> String? { fatalError() }
    public func smartInsert(for pasteString: String, replacing charRangeToReplace: NSRange, before beforeString: AutoreleasingUnsafeMutablePointer<NSString?>?, after afterString: AutoreleasingUnsafeMutablePointer<NSString?>?) { fatalError() }
    public var smartInsertDeleteEnabled: Bool { get { fatalError() } set { fatalError() } }
    public var spellCheckerDocumentTag: Int { get { fatalError() } }
    public func startSpeaking(_ sender: Any?) { fatalError() }
    public func stopSpeaking(_ sender: Any?) { fatalError() }
    public class var stronglyReferencesTextStorage: Bool { fatalError() }
    // UNPARSED var: unowned(unsafe) var textContainer: NSTextContainer? { get set }
    public var textContainerInset: NSSize { get { fatalError() } set { fatalError() } }
    public var textContainerOrigin: NSPoint { get { fatalError() } }
    public var textContentStorage: NSTextContentStorage? { get { fatalError() } }
    public var textHighlightAttributes: [NSAttributedString.Key : Any] { get { fatalError() } set { fatalError() } }
    public var textLayoutManager: NSTextLayoutManager? { get { fatalError() } }
    // UNPARSED var: unowned(unsafe) var textStorage: NSTextStorage? { get }
    public func tightenKerning(_ sender: Any?) { fatalError() }
    public func toggleAutomaticDashSubstitution(_ sender: Any?) { fatalError() }
    public func toggleAutomaticDataDetection(_ sender: Any?) { fatalError() }
    public func toggleAutomaticLinkDetection(_ sender: Any?) { fatalError() }
    public func toggleAutomaticQuoteSubstitution(_ sender: Any?) { fatalError() }
    public func toggleAutomaticSpellingCorrection(_ sender: Any?) { fatalError() }
    public func toggleAutomaticTextReplacement(_ sender: Any?) { fatalError() }
    public func toggleContinuousSpellChecking(_ sender: Any?) { fatalError() }
    public func toggleGrammarChecking(_ sender: Any?) { fatalError() }
    public func toggleSmartInsertDelete(_ sender: Any?) { fatalError() }
    public func toggleTraditionalCharacterShape(_ sender: Any?) { fatalError() }
    public func turnOffKerning(_ sender: Any?) { fatalError() }
    public func turnOffLigatures(_ sender: Any?) { fatalError() }
    public var typingAttributes: [NSAttributedString.Key : Any] { get { fatalError() } set { fatalError() } }
    public func updateCandidates() { fatalError() }
    public func updateDragTypeRegistration() { fatalError() }
    public func updateFontPanel() { fatalError() }
    public func updateInsertionPointStateAndRestartTimer(_ restartFlag: Bool) { fatalError() }
    public func updateQuickLookPreviewPanel() { fatalError() }
    public func updateRuler() { fatalError() }
    public func updateTextTouchBarItems() { fatalError() }
    public func updateTouchBarItemIdentifiers() { fatalError() }
    public func useAllLigatures(_ sender: Any?) { fatalError() }
    public func useStandardKerning(_ sender: Any?) { fatalError() }
    public func useStandardLigatures(_ sender: Any?) { fatalError() }
    public var usesAdaptiveColorMappingForDarkAppearance: Bool { get { fatalError() } set { fatalError() } }
    public var usesFindBar: Bool { get { fatalError() } set { fatalError() } }
    public var usesFindPanel: Bool { get { fatalError() } set { fatalError() } }
    public var usesFontPanel: Bool { get { fatalError() } set { fatalError() } }
    public var usesInspectorBar: Bool { get { fatalError() } set { fatalError() } }
    public var usesRolloverButtonForSelection: Bool { get { fatalError() } set { fatalError() } }
    public var usesRuler: Bool { get { fatalError() } set { fatalError() } }
    public class var willChangeNotifyingTextViewNotification: NSNotification.Name { fatalError() }
    public class var willSwitchToNSLayoutManagerNotification: NSNotification.Name { fatalError() }
    public var writablePasteboardTypes: [NSPasteboard.PasteboardType] { get { fatalError() } }
    public func writeSelection(to pboard: NSPasteboard, type: NSPasteboard.PasteboardType) -> Bool { fatalError() }
    public func writeSelection(to pboard: NSPasteboard, types: [NSPasteboard.PasteboardType]) -> Bool { fatalError() }
    public var writingToolsAllowedInputOptions: NSWritingToolsAllowedInputOptions { get { fatalError() } set { fatalError() } }
    public var writingToolsBehavior: NSWritingToolsBehavior { get { fatalError() } set { fatalError() } }
}

public extension NSTextViewportLayoutController {
    public func adjustViewport(byVerticalOffset verticalOffset: CGFloat) { fatalError() }
    public var delegate: (NSTextViewportLayoutControllerDelegate)? { get { fatalError() } set { fatalError() } }
    public convenience init(textLayoutManager: NSTextLayoutManager) { fatalError() }
    public func layoutViewport() { fatalError() }
    public func relocateViewport(to textLocation: NSTextLocation) -> CGFloat { fatalError() }
    public var textLayoutManager: NSTextLayoutManager? { get { fatalError() } }
    public var viewportBounds: CGRect { get { fatalError() } }
    public var viewportRange: NSTextRange? { get { fatalError() } }
}

public extension NSTintConfiguration {
    public var adaptsToUserAccentColor: Bool { get { fatalError() } }
    public var baseTintColor: NSColor? { get { fatalError() } }
    public class var `default`: NSTintConfiguration { fatalError() }
    public var equivalentContentTintColor: NSColor? { get { fatalError() } }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(fixedColor color: NSColor) { fatalError() }
    public convenience init(preferredColor color: NSColor) { fatalError() }
    public class var monochrome: NSTintConfiguration { fatalError() }
}

public extension NSTitlebarAccessoryViewController {
    public var automaticallyAdjustsSize: Bool { get { fatalError() } set { fatalError() } }
    public var fullScreenMinHeight: CGFloat { get { fatalError() } set { fatalError() } }
    public var isHidden: Bool { get { fatalError() } set { fatalError() } }
    public var layoutAttribute: NSLayoutConstraint.Attribute { get { fatalError() } set { fatalError() } }
}

public extension NSTitlebarSeparatorStyle {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSTokenField {
    public var completionDelay: TimeInterval { get { fatalError() } set { fatalError() } }
    public class var defaultCompletionDelay: TimeInterval { fatalError() }
    public class var defaultTokenizingCharacterSet: CharacterSet { fatalError() }
    public var tokenStyle: NSTokenField.TokenStyle { get { fatalError() } set { fatalError() } }
    public var tokenizingCharacterSet: CharacterSet! { get { fatalError() } set { fatalError() } }
}

public extension NSTokenField.TokenStyle {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSTokenFieldCell {
    public var completionDelay: TimeInterval { get { fatalError() } set { fatalError() } }
    public class var defaultCompletionDelay: TimeInterval { fatalError() }
    public class var defaultTokenizingCharacterSet: CharacterSet { fatalError() }
    public var delegate: (NSTokenFieldCellDelegate)? { get { fatalError() } set { fatalError() } }
    public var tokenStyle: NSTokenField.TokenStyle { get { fatalError() } set { fatalError() } }
    public var tokenizingCharacterSet: CharacterSet! { get { fatalError() } set { fatalError() } }
}

public extension NSToolbar {
    public var allowsDisplayModeCustomization: Bool { get { fatalError() } set { fatalError() } }
    public var allowsExtensionItems: Bool { get { fatalError() } set { fatalError() } }
    public var centeredItemIdentifier: NSToolbarItem.Identifier? { get { fatalError() } set { fatalError() } }
    public var centeredItemIdentifiers: Set<NSToolbarItem.Identifier> { get { fatalError() } set { fatalError() } }
    public var configuration: [String : Any] { get { fatalError() } }
    public var customizationPaletteIsRunning: Bool { get { fatalError() } }
    public class var didRemoveItemNotification: NSNotification.Name { fatalError() }
    public var fullScreenAccessoryView: NSView? { get { fatalError() } set { fatalError() } }
    public var fullScreenAccessoryViewMaxHeight: CGFloat { get { fatalError() } set { fatalError() } }
    public var fullScreenAccessoryViewMinHeight: CGFloat { get { fatalError() } set { fatalError() } }
    public var isVisible: Bool { get { fatalError() } set { fatalError() } }
    public var itemIdentifiers: [NSToolbarItem.Identifier] { get { fatalError() } set { fatalError() } }
    public func removeItem(identifier itemIdentifier: NSToolbarItem.Identifier) { fatalError() }
    public var selectedItemIdentifier: NSToolbarItem.Identifier? { get { fatalError() } set { fatalError() } }
    public func setConfiguration(_ configDict: [String : Any]) { fatalError() }
    public var showsBaselineSeparator: Bool { get { fatalError() } set { fatalError() } }
    public var sizeMode: NSToolbar.SizeMode { get { fatalError() } set { fatalError() } }
    public class var willAddItemNotification: NSNotification.Name { fatalError() }
}

public extension NSToolbar.DisplayMode {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSToolbar.SizeMode {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSToolbarItem {
    public var allowsDuplicatesInToolbar: Bool { get { fatalError() } }
    public var isHidden: Bool { get { fatalError() } set { fatalError() } }
    public var isNavigational: Bool { get { fatalError() } set { fatalError() } }
    public var isVisible: Bool { get { fatalError() } }
    public var maxSize: NSSize { get { fatalError() } set { fatalError() } }
    public var menuFormRepresentation: NSMenuItem? { get { fatalError() } set { fatalError() } }
    public var minSize: NSSize { get { fatalError() } set { fatalError() } }
    public var possibleLabels: Set<String> { get { fatalError() } set { fatalError() } }
    public var title: String { get { fatalError() } set { fatalError() } }
    public var toolbar: NSToolbar? { get { fatalError() } }
    public var visibilityPriority: NSToolbarItem.VisibilityPriority { get { fatalError() } set { fatalError() } }
}

public extension NSToolbarItem.Identifier {
    public static var cloudSharing: NSToolbarItem.Identifier { fatalError() }
    public static var customizeToolbar: NSToolbarItem.Identifier { fatalError() }
    public static var flexibleSpace: NSToolbarItem.Identifier { fatalError() }
    public static var inspectorTrackingSeparator: NSToolbarItem.Identifier { fatalError() }
    public static var print: NSToolbarItem.Identifier { fatalError() }
    public static var separator: NSToolbarItem.Identifier { fatalError() }
    public static var showColors: NSToolbarItem.Identifier { fatalError() }
    public static var showFonts: NSToolbarItem.Identifier { fatalError() }
    public static var sidebarTrackingSeparator: NSToolbarItem.Identifier { fatalError() }
    public static var space: NSToolbarItem.Identifier { fatalError() }
    public static var toggleInspector: NSToolbarItem.Identifier { fatalError() }
    public static var toggleSidebar: NSToolbarItem.Identifier { fatalError() }
}

public extension NSToolbarItem.VisibilityPriority {
    public static func +(lhs: Self.RawValue, rhs: Self) -> Self { fatalError() }
    public static func +=(lhs: inout Self, rhs: Self.RawValue) { fatalError() }
    public static func -(lhs: Self, rhs: Self) -> Self.RawValue { fatalError() }
    public static func -=(lhs: inout Self, rhs: Self.RawValue) { fatalError() }
    public static prefix func ...(minimum: Self) -> PartialRangeFrom<Self> { fatalError() }
    public static func ...(minimum: Self, maximum: Self) -> ClosedRange<Self> { fatalError() }
    public static prefix func ..<(maximum: Self) -> PartialRangeUpTo<Self> { fatalError() }
    public static var high: NSToolbarItem.VisibilityPriority { fatalError() }
    public static var low: NSToolbarItem.VisibilityPriority { fatalError() }
    public static var standard: NSToolbarItem.VisibilityPriority { fatalError() }
    public static var user: NSToolbarItem.VisibilityPriority { fatalError() }
}

public extension NSToolbarItemGroup {
    public var controlRepresentation: NSToolbarItemGroup.ControlRepresentation { get { fatalError() } set { fatalError() } }
    public func isSelected(at index: Int) -> Bool { fatalError() }
    public func setSelected(_ selected: Bool, at index: Int) { fatalError() }
}

public extension NSToolbarItemGroup.ControlRepresentation {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSToolbarItemGroup.SelectionMode {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSToolbarUserInfoKey {
    public static var itemKey: NSToolbarUserInfoKey { fatalError() }
    public static var newIndexKey: NSToolbarUserInfoKey { fatalError() }
}

public extension NSTouch {
    public var device: Any? { get { fatalError() } }
    public var deviceSize: NSSize { get { fatalError() } }
    public var identity: NSCopying & NSObjectProtocol { get { fatalError() } }
    public var isResting: Bool { get { fatalError() } }
    public func location(in view: NSView?) -> NSPoint { fatalError() }
    public var normalizedPosition: NSPoint { get { fatalError() } }
    public var phase: NSTouch.Phase { get { fatalError() } }
    public func previousLocation(in view: NSView?) -> NSPoint { fatalError() }
    public var type: NSTouch.TouchType { get { fatalError() } }
}

public extension NSTouch.Phase {
    public static var any: NSTouch.Phase { fatalError() }
    public static var began: NSTouch.Phase { fatalError() }
    public static var cancelled: NSTouch.Phase { fatalError() }
    public static var ended: NSTouch.Phase { fatalError() }
    public static var moved: NSTouch.Phase { fatalError() }
    public static var stationary: NSTouch.Phase { fatalError() }
    public static var touching: NSTouch.Phase { fatalError() }
}

public extension NSTouch.TouchType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSTouch.TouchTypeMask {
    public static var direct: NSTouch.TouchTypeMask { fatalError() }
    public static var indirect: NSTouch.TouchTypeMask { fatalError() }
    public init(type: NSTouch.TouchType) { fatalError() }
}

public extension NSTrackingArea {
    public convenience init?(coder: NSCoder) { fatalError() }
}


public extension NSTrackingSeparatorToolbarItem {
    public var dividerIndex: Int { get { fatalError() } set { fatalError() } }
    public var splitView: NSSplitView { get { fatalError() } set { fatalError() } }
}

public extension NSTreeController {
    public func addSelectionIndexPaths(_ indexPaths: [IndexPath]) -> Bool { fatalError() }
    public var alwaysUsesMultipleValuesMarker: Bool { get { fatalError() } set { fatalError() } }
    public var arrangedObjects: NSTreeNode { get { fatalError() } }
    public var avoidsEmptySelection: Bool { get { fatalError() } set { fatalError() } }
    public var canAddChild: Bool { get { fatalError() } }
    public var canInsert: Bool { get { fatalError() } }
    public var canInsertChild: Bool { get { fatalError() } }
    public var childrenKeyPath: String? { get { fatalError() } set { fatalError() } }
    public func childrenKeyPath(for node: NSTreeNode) -> String? { fatalError() }
    public var countKeyPath: String? { get { fatalError() } set { fatalError() } }
    public func countKeyPath(for node: NSTreeNode) -> String? { fatalError() }
    public func insert(_ object: Any?, atArrangedObjectIndexPath indexPath: IndexPath) { fatalError() }
    public func insert(_ objects: [Any], atArrangedObjectIndexPaths indexPaths: [IndexPath]) { fatalError() }
    public var leafKeyPath: String? { get { fatalError() } set { fatalError() } }
    public func leafKeyPath(for node: NSTreeNode) -> String? { fatalError() }
    public func move(_ nodes: [NSTreeNode], to startingIndexPath: IndexPath) { fatalError() }
    public var preservesSelection: Bool { get { fatalError() } set { fatalError() } }
    public func rearrangeObjects() { fatalError() }
    public func removeObjects(atArrangedObjectIndexPaths indexPaths: [IndexPath]) { fatalError() }
    public func removeSelectionIndexPaths(_ indexPaths: [IndexPath]) -> Bool { fatalError() }
    public var selectedNodes: [NSTreeNode] { get { fatalError() } }
    public var selectionIndexPath: IndexPath? { get { fatalError() } }
    public var selectionIndexPaths: [IndexPath] { get { fatalError() } }
    public var selectsInsertedObjects: Bool { get { fatalError() } set { fatalError() } }
    public func setSelectionIndexPath(_ indexPath: IndexPath?) -> Bool { fatalError() }
    public func setSelectionIndexPaths(_ indexPaths: [IndexPath]) -> Bool { fatalError() }
    public var sortDescriptors: [NSSortDescriptor] { get { fatalError() } set { fatalError() } }
}

public extension NSTreeNode {
    public var children: [NSTreeNode]? { get { fatalError() } }
    public func descendant(at indexPath: IndexPath) -> NSTreeNode? { fatalError() }
    public var indexPath: IndexPath { get { fatalError() } }
    public convenience init(representedObject modelObject: Any?) { fatalError() }
    public var isLeaf: Bool { get { fatalError() } }
    public var mutableChildren: NSMutableArray { get { fatalError() } }
    public var parent: NSTreeNode? { get { fatalError() } }
    public var representedObject: Any? { get { fatalError() } }
    public func sort(with sortDescriptors: [NSSortDescriptor], recursively: Bool) { fatalError() }
}

public extension NSTypesetter {
    public func actionForControlCharacter(at charIndex: Int) -> NSTypesetterControlCharacterAction { fatalError() }
    // UNPARSED var: unowned(unsafe) var attributedString: NSAttributedString? { get set }
    public var attributesForExtraLineFragment: [NSAttributedString.Key : Any] { get { fatalError() } }
    public func baselineOffset(in layoutMgr: NSLayoutManager, glyphIndex: Int) -> CGFloat { fatalError() }
    public func beginLine(withGlyphAt glyphIndex: Int) { fatalError() }
    public func beginParagraph() { fatalError() }
    public var bidiProcessingEnabled: Bool { get { fatalError() } set { fatalError() } }
    public func boundingBox(forControlGlyphAt glyphIndex: Int, for textContainer: NSTextContainer, proposedLineFragment proposedRect: NSRect, glyphPosition: NSPoint, characterIndex charIndex: Int) -> NSRect { fatalError() }
    public func characterRange(forGlyphRange glyphRange: NSRange, actualGlyphRange: NSRangePointer?) -> NSRange { fatalError() }
    public var currentParagraphStyle: NSParagraphStyle? { get { fatalError() } }
    // UNPARSED var: unowned(unsafe) var currentTextContainer: NSTextContainer? { get }
    public class var defaultTypesetterBehavior: NSLayoutManager.TypesetterBehavior { fatalError() }
    public func deleteGlyphs(in glyphRange: NSRange) { fatalError() }
    public func endLine(withGlyphRange lineGlyphRange: NSRange) { fatalError() }
    public func endParagraph() { fatalError() }
    public func getGlyphs(in glyphsRange: NSRange, glyphs glyphBuffer: UnsafeMutablePointer<NSGlyph>!, characterIndexes charIndexBuffer: UnsafeMutablePointer<Int>!, glyphInscriptions inscribeBuffer: UnsafeMutablePointer<NSGlyphInscription>!, elasticBits elasticBuffer: UnsafeMutablePointer<ObjCBool>!, bidiLevels bidiLevelBuffer: UnsafeMutablePointer<UInt8>!) -> Int { fatalError() }
    public func getLineFragmentRect(_ lineFragmentRect: NSRectPointer, usedRect lineFragmentUsedRect: NSRectPointer, forParagraphSeparatorGlyphRange paragraphSeparatorGlyphRange: NSRange, atProposedOrigin lineOrigin: NSPoint) { fatalError() }
    public func getLineFragmentRect(_ lineFragmentRect: NSRectPointer!, usedRect lineFragmentUsedRect: NSRectPointer!, remaining remainingRect: NSRectPointer!, forStartingGlyphAt startingGlyphIndex: Int, proposedRect: NSRect, lineSpacing: CGFloat, paragraphSpacingBefore: CGFloat, paragraphSpacingAfter: CGFloat) { fatalError() }
    public func glyphRange(forCharacterRange charRange: NSRange, actualCharacterRange actualCharRange: NSRangePointer?) -> NSRange { fatalError() }
    public func hyphenCharacter(forGlyphAt glyphIndex: Int) -> UTF32Char { fatalError() }
    public var hyphenationFactor: Float { get { fatalError() } set { fatalError() } }
    public func hyphenationFactor(forGlyphAt glyphIndex: Int) -> Float { fatalError() }
    public func insertGlyph(_ glyph: NSGlyph, atGlyphIndex glyphIndex: Int, characterIndex: Int) { fatalError() }
    public func layoutCharacters(in characterRange: NSRange, for layoutManager: NSLayoutManager, maximumNumberOfLineFragments maxNumLines: Int) -> NSRange { fatalError() }
    public func layoutGlyphs(in layoutManager: NSLayoutManager, startingAtGlyphIndex startGlyphIndex: Int, maxNumberOfLineFragments maxNumLines: Int, nextGlyphIndex nextGlyph: UnsafeMutablePointer<Int>) { fatalError() }
    // UNPARSED var: unowned(unsafe) var layoutManager: NSLayoutManager? { get }
    public func layoutParagraph(at lineFragmentOrigin: NSPointPointer) -> Int { fatalError() }
    public var lineFragmentPadding: CGFloat { get { fatalError() } set { fatalError() } }
    public func lineSpacing(afterGlyphAt glyphIndex: Int, withProposedLineFragmentRect rect: NSRect) -> CGFloat { fatalError() }
    public var paragraphCharacterRange: NSRange { get { fatalError() } }
    public var paragraphGlyphRange: NSRange { get { fatalError() } }
    public var paragraphSeparatorCharacterRange: NSRange { get { fatalError() } }
    public var paragraphSeparatorGlyphRange: NSRange { get { fatalError() } }
    public func paragraphSpacing(afterGlyphAt glyphIndex: Int, withProposedLineFragmentRect rect: NSRect) -> CGFloat { fatalError() }
    public func paragraphSpacing(beforeGlyphAt glyphIndex: Int, withProposedLineFragmentRect rect: NSRect) -> CGFloat { fatalError() }
    public class func printingAdjustment(in layoutMgr: NSLayoutManager, forNominallySpacedGlyphRange nominallySpacedGlyphsRange: NSRange, packedGlyphs: UnsafePointer<UInt8>, count packedGlyphsCount: Int) -> NSSize { fatalError() }
    public func setAttachmentSize(_ attachmentSize: NSSize, forGlyphRange glyphRange: NSRange) { fatalError() }
    public func setBidiLevels(_ levels: UnsafePointer<UInt8>!, forGlyphRange glyphRange: NSRange) { fatalError() }
    public func setDrawsOutsideLineFragment(_ flag: Bool, forGlyphRange glyphRange: NSRange) { fatalError() }
    public func setHardInvalidation(_ flag: Bool, forGlyphRange glyphRange: NSRange) { fatalError() }
    public func setLineFragmentRect(_ fragmentRect: NSRect, forGlyphRange glyphRange: NSRange, usedRect: NSRect, baselineOffset: CGFloat) { fatalError() }
    public func setLocation(_ location: NSPoint, withAdvancements advancements: UnsafePointer<CGFloat>!, forStartOfGlyphRange glyphRange: NSRange) { fatalError() }
    public func setNotShownAttribute(_ flag: Bool, forGlyphRange glyphRange: NSRange) { fatalError() }
    public func setParagraphGlyphRange(_ paragraphRange: NSRange, separatorGlyphRange paragraphSeparatorRange: NSRange) { fatalError() }
    public class var sharedSystemTypesetter: NSTypesetter { fatalError() }
    public class func sharedSystemTypesetter(for behavior: NSLayoutManager.TypesetterBehavior) -> Any { fatalError() }
    public func shouldBreakLine(byHyphenatingBeforeCharacterAt charIndex: Int) -> Bool { fatalError() }
    public func shouldBreakLine(byWordBeforeCharacterAt charIndex: Int) -> Bool { fatalError() }
    public func substituteFont(for originalFont: NSFont) -> NSFont { fatalError() }
    public func substituteGlyphs(in glyphRange: NSRange, withGlyphs glyphs: UnsafeMutablePointer<NSGlyph>!) { fatalError() }
    // UNPARSED var: unowned(unsafe) var textContainers: NSArray? { get }
    public func textTab(forGlyphLocation glyphLocation: CGFloat, writingDirection direction: NSWritingDirection, maxLocation: CGFloat) -> NSTextTab? { fatalError() }
    public var typesetterBehavior: NSLayoutManager.TypesetterBehavior { get { fatalError() } set { fatalError() } }
    public var usesFontLeading: Bool { get { fatalError() } set { fatalError() } }
    public func willSetLineFragmentRect(_ lineRect: NSRectPointer, forGlyphRange glyphRange: NSRange, usedRect: NSRectPointer, baselineOffset: UnsafeMutablePointer<CGFloat>) { fatalError() }
}

public extension NSTypesetterControlCharacterAction {
    public static var containerBreakAction: NSTypesetterControlCharacterAction { fatalError() }
    public static var horizontalTabAction: NSTypesetterControlCharacterAction { fatalError() }
    public static var lineBreakAction: NSTypesetterControlCharacterAction { fatalError() }
    public static var paragraphBreakAction: NSTypesetterControlCharacterAction { fatalError() }
    public static var whitespaceAction: NSTypesetterControlCharacterAction { fatalError() }
    public static var zeroAdvancementAction: NSTypesetterControlCharacterAction { fatalError() }
}

public extension NSUnderlineStyle {
    public static var byWord: NSUnderlineStyle { fatalError() }
    public static var double: NSUnderlineStyle { fatalError() }
    public static var patternDash: NSUnderlineStyle { fatalError() }
    public static var patternDashDot: NSUnderlineStyle { fatalError() }
    public static var patternDashDotDot: NSUnderlineStyle { fatalError() }
    public static var patternDot: NSUnderlineStyle { fatalError() }
    public static var single: NSUnderlineStyle { fatalError() }
    public static var thick: NSUnderlineStyle { fatalError() }
}

public extension NSUserDefaultsController {
    public var appliesImmediately: Bool { get { fatalError() } set { fatalError() } }
    public var defaults: UserDefaults { get { fatalError() } }
    public var hasUnappliedChanges: Bool { get { fatalError() } }
    public convenience init(defaults: UserDefaults?, initialValues: [String : Any]?) { fatalError() }
    public var initialValues: [String : Any]? { get { fatalError() } set { fatalError() } }
    public class var shared: NSUserDefaultsController { fatalError() }
    public var values: Any { get { fatalError() } }
}

public extension NSUserInterfaceCompressionOptions {
    public class var breakEqualWidths: NSUserInterfaceCompressionOptions { fatalError() }
    public func contains(_ options: NSUserInterfaceCompressionOptions) -> Bool { fatalError() }
    public class var hideImages: NSUserInterfaceCompressionOptions { fatalError() }
    public class var hideText: NSUserInterfaceCompressionOptions { fatalError() }
    public convenience init(coder: NSCoder) { fatalError() }
    public convenience init(compressionOptions options: Set<NSUserInterfaceCompressionOptions>) { fatalError() }
    public convenience init(identifier: String) { fatalError() }
    public convenience init(options: Set<NSUserInterfaceCompressionOptions>) { fatalError() }
    public func intersects(_ options: NSUserInterfaceCompressionOptions) -> Bool { fatalError() }
    public var isEmpty: Bool { get { fatalError() } }
    public class var reduceMetrics: NSUserInterfaceCompressionOptions { fatalError() }
    public class var standardOptions: NSUserInterfaceCompressionOptions { fatalError() }
    public func subtracting(_ options: NSUserInterfaceCompressionOptions) -> NSUserInterfaceCompressionOptions { fatalError() }
    public func union(_ options: NSUserInterfaceCompressionOptions) -> NSUserInterfaceCompressionOptions { fatalError() }
}

public extension NSUserInterfaceLayoutOrientation {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSVerticalDirection {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public static var allCases: [NSVerticalDirection] { fatalError() }
    public func encode(to encoder: any Encoder) throws { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init(from decoder: any Decoder) throws { fatalError() }
    public init?(rawValue: Int8) { fatalError() }
    public var rawValue: Int8 { get { fatalError() } }
}

public extension NSVerticalDirection.Set {
    public static var all: NSVerticalDirection.Set { fatalError() }
    public static var down: NSVerticalDirection.Set { fatalError() }
    public static var up: NSVerticalDirection.Set { fatalError() }
}

public extension NSView {
    public var acceptsTouchEvents: Bool { get { fatalError() } set { fatalError() } }
    public func addCursorRect(_ rect: NSRect, cursor object: NSCursor) { fatalError() }
    public func addGestureRecognizer(_ gestureRecognizer: NSGestureRecognizer) { fatalError() }
    public func addSubview(_ view: NSView, positioned place: NSWindow.OrderingMode, relativeTo otherView: NSView?) { fatalError() }
    public func addToolTip(_ rect: NSRect, owner: Any, userData data: UnsafeMutableRawPointer?) -> NSView.ToolTipTag { fatalError() }
    public func addTrackingRect(_ rect: NSRect, owner: Any, userData data: UnsafeMutableRawPointer?, assumeInside flag: Bool) -> NSView.TrackingRectTag { fatalError() }
    public var additionalSafeAreaInsets: NSEdgeInsets { get { fatalError() } set { fatalError() } }
    public func adjustPageHeightNew(_ newBottom: UnsafeMutablePointer<CGFloat>, top oldTop: CGFloat, bottom oldBottom: CGFloat, limit bottomLimit: CGFloat) { fatalError() }
    public func adjustPageWidthNew(_ newRight: UnsafeMutablePointer<CGFloat>, left oldLeft: CGFloat, right oldRight: CGFloat, limit rightLimit: CGFloat) { fatalError() }
    public func adjustScroll(_ newVisible: NSRect) -> NSRect { fatalError() }
    public func alignmentRect(forFrame frame: NSRect) -> NSRect { fatalError() }
    public var alignmentRectInsets: NSEdgeInsets { get { fatalError() } }
    public func allocateGState() { fatalError() }
    public var allowedTouchTypes: NSTouch.TouchTypeMask { get { fatalError() } set { fatalError() } }
    public var allowsVibrancy: Bool { get { fatalError() } }
    public func ancestorShared(with view: NSView) -> NSView? { fatalError() }
    public var autoresizesSubviews: Bool { get { fatalError() } set { fatalError() } }
    public func autoscroll(with event: NSEvent) -> Bool { fatalError() }
    public var backgroundFilters: [CIFilter] { get { fatalError() } set { fatalError() } }
    public func backingAlignedRect(_ rect: NSRect, options: AlignmentOptions) -> NSRect { fatalError() }
    public var baselineOffsetFromBottom: CGFloat { get { fatalError() } }
    public func beginDocument() { fatalError() }
    public func beginPage(in rect: NSRect, atPlacement location: NSPoint) { fatalError() }
    public func bitmapImageRepForCachingDisplay(in rect: NSRect) -> NSBitmapImageRep? { fatalError() }
    public class var boundsDidChangeNotification: NSNotification.Name { fatalError() }
    public var boundsRotation: CGFloat { get { fatalError() } set { fatalError() } }
    public func cacheDisplay(in rect: NSRect, to bitmapImageRep: NSBitmapImageRep) { fatalError() }
    public var canBecomeKeyView: Bool { get { fatalError() } }
    public var canDraw: Bool { get { fatalError() } }
    public var canDrawConcurrently: Bool { get { fatalError() } set { fatalError() } }
    public var canDrawSubviewsIntoLayer: Bool { get { fatalError() } set { fatalError() } }
    public var candidateListTouchBarItem: NSCandidateListTouchBarItem<AnyObject>? { get { fatalError() } }
    public func centerScanRect(_ rect: NSRect) -> NSRect { fatalError() }
    public var compositingFilter: CIFilter? { get { fatalError() } set { fatalError() } }
    public func constraintsAffectingLayout(for orientation: NSLayoutConstraint.Orientation) -> [NSLayoutConstraint] { fatalError() }
    public var contentFilters: [CIFilter] { get { fatalError() } set { fatalError() } }
    public func convert(_ rect: NSRect, from view: NSView?) -> NSRect { fatalError() }
    public func convert(_ rect: NSRect, to view: NSView?) -> NSRect { fatalError() }
    public func convertFromBacking(_ rect: NSRect) -> NSRect { fatalError() }
    public func convertFromLayer(_ rect: NSRect) -> NSRect { fatalError() }
    public func convertToBacking(_ rect: NSRect) -> NSRect { fatalError() }
    public func convertToLayer(_ rect: NSRect) -> NSRect { fatalError() }
    public func dataWithEPS(inside rect: NSRect) -> Data { fatalError() }
    public func dataWithPDF(inside rect: NSRect) -> Data { fatalError() }
    public class var defaultFocusRingType: NSFocusRingType { fatalError() }
    public class var defaultMenu: NSMenu? { fatalError() }
    public func didCloseMenu(_ menu: NSMenu, with event: NSEvent?) { fatalError() }
    public class var didUpdateTrackingAreasNotification: NSNotification.Name { fatalError() }
    public func discardCursorRects() { fatalError() }
    public func display(_ rect: NSRect) { fatalError() }
    public func displayIfNeeded() { fatalError() }
    public func displayIfNeeded(_ rect: NSRect) { fatalError() }
    public func displayIfNeededIgnoringOpacity() { fatalError() }
    public func displayIfNeededIgnoringOpacity(_ rect: NSRect) { fatalError() }
    public func displayIgnoringOpacity(_ rect: NSRect) { fatalError() }
    public func displayIgnoringOpacity(_ rect: NSRect, in context: NSGraphicsContext) { fatalError() }
    public func displayLink(target: Any, selector: Selector) -> CADisplayLink { fatalError() }
    public func dragFile(_ filename: String, from rect: NSRect, slideBack flag: Bool, event: NSEvent) -> Bool { fatalError() }
    public func dragPromisedFiles(ofTypes typeArray: [String], from rect: NSRect, source sourceObject: Any, slideBack flag: Bool, event: NSEvent) -> Bool { fatalError() }
    public func drawFocusRingMask() { fatalError() }
    public func drawPageBorder(with borderSize: NSSize) { fatalError() }
    public func drawSheetBorder(with borderSize: NSSize) { fatalError() }
    public var enclosingMenuItem: NSMenuItem? { get { fatalError() } }
    public func endDocument() { fatalError() }
    public func endPage() { fatalError() }
    public func enterFullScreenMode(_ screen: NSScreen, withOptions options: [NSView.FullScreenModeOptionKey : Any]?) -> Bool { fatalError() }
    public func exerciseAmbiguityInLayout() { fatalError() }
    public func exitFullScreenMode(options: [NSView.FullScreenModeOptionKey : Any]?) { fatalError() }
    public var firstBaselineAnchor: NSLayoutYAxisAnchor { get { fatalError() } }
    public var focusRingMaskBounds: NSRect { get { fatalError() } }
    public var focusRingType: NSFocusRingType { get { fatalError() } set { fatalError() } }
    public class var focusView: NSView? { fatalError() }
    public var frameCenterRotation: CGFloat { get { fatalError() } set { fatalError() } }
    public class var frameDidChangeNotification: NSNotification.Name { fatalError() }
    public var frameRotation: CGFloat { get { fatalError() } set { fatalError() } }
    public func gState() -> Int { fatalError() }
    public var gestureRecognizers: [NSGestureRecognizer] { get { fatalError() } set { fatalError() } }
    public func getRectsBeingDrawn(_ rects: UnsafeMutablePointer<UnsafePointer<NSRect>?>?, count: UnsafeMutablePointer<Int>?) { fatalError() }
    public func getRectsExposedDuringLiveResize(_ exposedRects: UnsafeMutablePointer<NSRect>, count: UnsafeMutablePointer<Int>) { fatalError() }
    public class var globalFrameDidChangeNotification: NSNotification.Name { fatalError() }
    public var hasAmbiguousLayout: Bool { get { fatalError() } }
    public var heightAdjustLimit: CGFloat { get { fatalError() } }
    public var inLiveResize: Bool { get { fatalError() } }
    public var inputContext: NSTextInputContext? { get { fatalError() } }
    public class var isCompatibleWithResponsiveScrolling: Bool { fatalError() }
    public var isDrawingFindIndicator: Bool { get { fatalError() } }
    public var isHiddenOrHasHiddenAncestor: Bool { get { fatalError() } }
    public var isHorizontalContentSizeConstraintActive: Bool { get { fatalError() } set { fatalError() } }
    public var isInFullScreenMode: Bool { get { fatalError() } }
    public func isMousePoint(_ point: NSPoint, in rect: NSRect) -> Bool { fatalError() }
    public var isOpaque: Bool { get { fatalError() } }
    public var isRotatedFromBase: Bool { get { fatalError() } }
    public var isRotatedOrScaledFromBase: Bool { get { fatalError() } }
    public var isVerticalContentSizeConstraintActive: Bool { get { fatalError() } set { fatalError() } }
    public func knowsPageRange(_ range: NSRangePointer) -> Bool { fatalError() }
    public var lastBaselineAnchor: NSLayoutYAxisAnchor { get { fatalError() } }
    public var layerContentsPlacement: NSView.LayerContentsPlacement { get { fatalError() } set { fatalError() } }
    public var layerUsesCoreImageFilters: Bool { get { fatalError() } set { fatalError() } }
    public var layoutMarginsGuide: NSLayoutGuide { get { fatalError() } }
    public func locationOfPrintRect(_ rect: NSRect) -> NSPoint { fatalError() }
    public func lockFocus() { fatalError() }
    public func lockFocusIfCanDraw() -> Bool { fatalError() }
    public func lockFocusIfCanDraw(in context: NSGraphicsContext) -> Bool { fatalError() }
    public func makeBackingLayer() -> CALayer { fatalError() }
    public var mouseDownCanMoveWindow: Bool { get { fatalError() } }
    public func needsToDraw(_ rect: NSRect) -> Bool { fatalError() }
    public var needsUpdateConstraints: Bool { get { fatalError() } set { fatalError() } }
    // UNPARSED var: unowned(unsafe) var nextValidKeyView: NSView? { get }
    public class var noIntrinsicMetric: CGFloat { fatalError() }
    public func noteFocusRingMaskChanged() { fatalError() }
    // UNPARSED var: unowned(unsafe) var opaqueAncestor: NSView? { get }
    public var pageFooter: NSAttributedString { get { fatalError() } }
    public var pageHeader: NSAttributedString { get { fatalError() } }
    public var postsBoundsChangedNotifications: Bool { get { fatalError() } set { fatalError() } }
    public var postsFrameChangedNotifications: Bool { get { fatalError() } set { fatalError() } }
    public func prepareContent(in rect: NSRect) { fatalError() }
    public var preparedContentRect: NSRect { get { fatalError() } set { fatalError() } }
    public var preservesContentDuringLiveResize: Bool { get { fatalError() } }
    public var pressureConfiguration: NSPressureConfiguration? { get { fatalError() } set { fatalError() } }
    // UNPARSED var: unowned(unsafe) var previousValidKeyView: NSView? { get }
    public var printJobTitle: String { get { fatalError() } }
    public func printView(_ sender: Any?) { fatalError() }
    public func rectForPage(_ page: Int) -> NSRect { fatalError() }
    public func rectForSmartMagnification(at location: NSPoint, in visibleRect: NSRect) -> NSRect { fatalError() }
    public var rectPreservedDuringLiveResize: NSRect { get { fatalError() } }
    public func reflectScrolledClipView(_ clipView: NSClipView) { fatalError() }
    public func releaseGState() { fatalError() }
    public func removeAllToolTips() { fatalError() }
    public func removeCursorRect(_ rect: NSRect, cursor object: NSCursor) { fatalError() }
    public func removeFromSuperviewWithoutNeedingDisplay() { fatalError() }
    public func removeGestureRecognizer(_ gestureRecognizer: NSGestureRecognizer) { fatalError() }
    public func removeToolTip(_ tag: NSView.ToolTipTag) { fatalError() }
    public func removeTrackingRect(_ tag: NSView.TrackingRectTag) { fatalError() }
    public func renewGState() { fatalError() }
    public func replaceSubview(_ oldView: NSView, with newView: NSView) { fatalError() }
    public func resetCursorRects() { fatalError() }
    public func resize(withOldSuperviewSize oldSize: NSSize) { fatalError() }
    public func resizeSubviews(withOldSize oldSize: NSSize) { fatalError() }
    public func rulerView(_ ruler: NSRulerView, didAdd marker: NSRulerMarker) { fatalError() }
    public func rulerView(_ ruler: NSRulerView, didMove marker: NSRulerMarker) { fatalError() }
    public func rulerView(_ ruler: NSRulerView, didRemove marker: NSRulerMarker) { fatalError() }
    public func rulerView(_ ruler: NSRulerView, handleMouseDownWith event: NSEvent) { fatalError() }
    public func rulerView(_ ruler: NSRulerView, locationFor point: NSPoint) -> CGFloat { fatalError() }
    public func rulerView(_ ruler: NSRulerView, pointForLocation point: CGFloat) -> NSPoint { fatalError() }
    public func rulerView(_ ruler: NSRulerView, shouldAdd marker: NSRulerMarker) -> Bool { fatalError() }
    public func rulerView(_ ruler: NSRulerView, shouldMove marker: NSRulerMarker) -> Bool { fatalError() }
    public func rulerView(_ ruler: NSRulerView, shouldRemove marker: NSRulerMarker) -> Bool { fatalError() }
    public func rulerView(_ ruler: NSRulerView, willAdd marker: NSRulerMarker, atLocation location: CGFloat) -> CGFloat { fatalError() }
    public func rulerView(_ ruler: NSRulerView, willMove marker: NSRulerMarker, toLocation location: CGFloat) -> CGFloat { fatalError() }
    public func rulerView(_ ruler: NSRulerView, willSetClientView newClient: NSView) { fatalError() }
    public var safeAreaInsets: NSEdgeInsets { get { fatalError() } }
    public var safeAreaLayoutGuide: NSLayoutGuide { get { fatalError() } }
    public var safeAreaRect: NSRect { get { fatalError() } }
    public func scaleUnitSquare(to newUnitSize: NSSize) { fatalError() }
    public func scroll(_ point: NSPoint) { fatalError() }
    public func scroll(_ rect: NSRect, by delta: NSSize) { fatalError() }
    public func scroll(_ clipView: NSClipView, to point: NSPoint) { fatalError() }
    public func scrollToVisible(_ rect: NSRect) -> Bool { fatalError() }
    public func setBoundsOrigin(_ newOrigin: NSPoint) { fatalError() }
    public func setBoundsSize(_ newSize: NSSize) { fatalError() }
    public func setUpGState() { fatalError() }
    public var shadow: NSShadow? { get { fatalError() } set { fatalError() } }
    public func shouldDrawColor() -> Bool { fatalError() }
    public func showDefinition(for attrString: NSAttributedString?, at textBaselineOrigin: NSPoint) { fatalError() }
    public func showDefinition(for attrString: NSAttributedString?, range targetRange: NSRange, options: [NSView.DefinitionOptionKey : Any]?, baselineOriginProvider originProvider: ((NSRange) -> NSPoint)?) { fatalError() }
    public func sortSubviews(_ compare: (NSView, NSView, UnsafeMutableRawPointer?) -> ComparisonResult, context: UnsafeMutableRawPointer?) { fatalError() }
    public func translateOrigin(to translation: NSPoint) { fatalError() }
    public func translateRectsNeedingDisplay(in clipRect: NSRect, by delta: NSSize) { fatalError() }
    public func unlockFocus() { fatalError() }
    public func updateConstraintsForSubtreeIfNeeded() { fatalError() }
    public func updateLayer() { fatalError() }
    public func viewDidEndLiveResize() { fatalError() }
    public func viewDidHide() { fatalError() }
    public func viewDidMoveToSuperview() { fatalError() }
    public func viewDidUnhide() { fatalError() }
    public func viewWillMove(toSuperview newSuperview: NSView?) { fatalError() }
    public func viewWillStartLiveResize() { fatalError() }
    public func viewWithTag(_ tag: Int) -> NSView? { fatalError() }
    public var visibleRect: NSRect { get { fatalError() } }
    public var wantsBestResolutionOpenGLSurface: Bool { get { fatalError() } set { fatalError() } }
    public var wantsDefaultClipping: Bool { get { fatalError() } }
    public var wantsExtendedDynamicRangeOpenGLSurface: Bool { get { fatalError() } set { fatalError() } }
    public var wantsRestingTouches: Bool { get { fatalError() } set { fatalError() } }
    public var wantsUpdateLayer: Bool { get { fatalError() } }
    public var widthAdjustLimit: CGFloat { get { fatalError() } }
    public func willOpenMenu(_ menu: NSMenu, with event: NSEvent) { fatalError() }
    public func writeEPS(inside rect: NSRect, to pasteboard: NSPasteboard) { fatalError() }
    public func writePDF(inside rect: NSRect, to pasteboard: NSPasteboard) { fatalError() }
}

public extension NSView.AutoresizingMask {
    public static var height: NSView.AutoresizingMask { fatalError() }
    public static var maxXMargin: NSView.AutoresizingMask { fatalError() }
    public static var maxYMargin: NSView.AutoresizingMask { fatalError() }
    public static var minXMargin: NSView.AutoresizingMask { fatalError() }
    public static var minYMargin: NSView.AutoresizingMask { fatalError() }
    public static var none: NSView.AutoresizingMask { fatalError() }
    public static var width: NSView.AutoresizingMask { fatalError() }
}

public extension NSView.BackgroundStyle {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public static var dark: NSView.BackgroundStyle { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
    public static var light: NSView.BackgroundStyle { fatalError() }
}

public extension NSView.DefinitionOptionKey {
    public static var presentationType: NSView.DefinitionOptionKey { fatalError() }
}

public extension NSView.DefinitionPresentationType {
    public static var dictionaryApplication: NSView.DefinitionPresentationType { fatalError() }
    public static var overlay: NSView.DefinitionPresentationType { fatalError() }
}

public extension NSView.FullScreenModeOptionKey {
    public static var fullScreenModeAllScreens: NSView.FullScreenModeOptionKey { fatalError() }
    public static var fullScreenModeApplicationPresentationOptions: NSView.FullScreenModeOptionKey { fatalError() }
    public static var fullScreenModeSetting: NSView.FullScreenModeOptionKey { fatalError() }
    public static var fullScreenModeWindowLevel: NSView.FullScreenModeOptionKey { fatalError() }
}

public extension NSView.Invalidating {
    public init(wrappedValue: Value, _ invalidation: InvalidationType) { fatalError() }
}

public extension NSView.Invalidations.Constraints {
    public static var constraints: NSView.Invalidations.Constraints { fatalError() }
    public func invalidate(view: NSView) { fatalError() }
}

public extension NSView.Invalidations.Display {
    public static var display: NSView.Invalidations.Display { fatalError() }
    public func invalidate(view: NSView) { fatalError() }
}

public extension NSView.Invalidations.IntrinsicContentSize {
    public static var intrinsicContentSize: NSView.Invalidations.IntrinsicContentSize { fatalError() }
    public func invalidate(view: NSView) { fatalError() }
}

public extension NSView.Invalidations.Layout {
    public func invalidate(view: NSView) { fatalError() }
    public static var layout: NSView.Invalidations.Layout { fatalError() }
}

public extension NSView.Invalidations.RestorableState {
    public func invalidate(view: NSView) { fatalError() }
    public static var restorableState: NSView.Invalidations.RestorableState { fatalError() }
}

public extension NSView.Invalidations.Tuple {
    public init(_ invalidation1: Invalidation1, _ invalidation2: Invalidation2) { fatalError() }
    public func invalidate(view: NSView) { fatalError() }
}

public extension NSView.LayerContentsPlacement {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSViewAnimation {
    public convenience init(viewAnimations: [[NSViewAnimation.Key : Any]]) { fatalError() }
    public var viewAnimations: [[NSViewAnimation.Key : Any]] { get { fatalError() } set { fatalError() } }
}

public extension NSViewAnimation.EffectName {
    public static var fadeIn: NSViewAnimation.EffectName { fatalError() }
    public static var fadeOut: NSViewAnimation.EffectName { fatalError() }
}

public extension NSViewAnimation.Key {
    public static var effect: NSViewAnimation.Key { fatalError() }
    public static var endFrame: NSViewAnimation.Key { fatalError() }
    public static var startFrame: NSViewAnimation.Key { fatalError() }
    public static var target: NSViewAnimation.Key { fatalError() }
}

public extension NSViewController {
    public var children: [NSViewController] { get { fatalError() } set { fatalError() } }
    public func commitEditing() -> Bool { fatalError() }
    public func commitEditing(withDelegate delegate: Any?, didCommit didCommitSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) { fatalError() }
    public func discardEditing() { fatalError() }
    public var extensionContext: NSExtensionContext? { get { fatalError() } }
    public func insertChild(_ childViewController: NSViewController, at index: Int) { fatalError() }
    public var nibBundle: Bundle? { get { fatalError() } }
    public var nibName: NSNib.Name? { get { fatalError() } }
    public func preferredContentSizeDidChange(for viewController: NSViewController) { fatalError() }
    public var preferredMaximumSize: NSSize { get { fatalError() } }
    public var preferredMinimumSize: NSSize { get { fatalError() } }
    public var preferredScreenOrigin: NSPoint { get { fatalError() } set { fatalError() } }
    public func present(_ viewController: NSViewController, animator: NSViewControllerPresentationAnimator) { fatalError() }
    public func present(_ viewController: NSViewController, asPopoverRelativeTo positioningRect: NSRect, of positioningView: NSView, preferredEdge: NSRectEdge, behavior: NSPopover.Behavior) { fatalError() }
    public func present(_ viewController: NSViewController, asPopoverRelativeTo positioningRect: NSRect, of positioningView: NSView, preferredEdge: NSRectEdge, behavior: NSPopover.Behavior, hasFullSizeContent: Bool) { fatalError() }
    // UNPARSED var: unowned(unsafe) var presentingViewController: NSViewController? { get }
    public func removeChild(at index: Int) { fatalError() }
    public var sourceItemView: NSView? { get { fatalError() } set { fatalError() } }
    public var storyboard: NSStoryboard? { get { fatalError() } }
    public func transition(from fromViewController: NSViewController, to toViewController: NSViewController, options: NSViewController.TransitionOptions) async { fatalError() }
    public func transition(from fromViewController: NSViewController, to toViewController: NSViewController, options: NSViewController.TransitionOptions, completionHandler completion: (@Sendable () -> Void)?) { fatalError() }
    public var viewIfLoaded: NSView? { get { fatalError() } }
    public func viewWillTransition(to newSize: NSSize) { fatalError() }
}

public extension NSViewController.TransitionOptions {
    public static var allowUserInteraction: NSViewController.TransitionOptions { fatalError() }
    public static var crossfade: NSViewController.TransitionOptions { fatalError() }
    public static var slideBackward: NSViewController.TransitionOptions { fatalError() }
    public static var slideDown: NSViewController.TransitionOptions { fatalError() }
    public static var slideForward: NSViewController.TransitionOptions { fatalError() }
    public static var slideLeft: NSViewController.TransitionOptions { fatalError() }
    public static var slideRight: NSViewController.TransitionOptions { fatalError() }
    public static var slideUp: NSViewController.TransitionOptions { fatalError() }
}

public extension NSViewController.ViewLoading {
    public init(wrappedValue: Value) { fatalError() }
}

public extension NSVisualEffectView {
    public var blendingMode: NSVisualEffectView.BlendingMode { get { fatalError() } set { fatalError() } }
    public var interiorBackgroundStyle: NSView.BackgroundStyle { get { fatalError() } }
    public var isEmphasized: Bool { get { fatalError() } set { fatalError() } }
    public var maskImage: NSImage? { get { fatalError() } set { fatalError() } }
    public var material: NSVisualEffectView.Material { get { fatalError() } set { fatalError() } }
    public var state: NSVisualEffectView.State { get { fatalError() } set { fatalError() } }
}

public extension NSVisualEffectView.BlendingMode {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSVisualEffectView.Material {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSVisualEffectView.State {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSWindow {
    public var acceptsMouseMovedEvents: Bool { get { fatalError() } set { fatalError() } }
    public func addChildWindow(_ childWin: NSWindow, ordered place: NSWindow.OrderingMode) { fatalError() }
    public func addTabbedWindow(_ window: NSWindow, ordered: NSWindow.OrderingMode) { fatalError() }
    public func addTitlebarAccessoryViewController(_ childViewController: NSTitlebarAccessoryViewController) { fatalError() }
    public class var allowsAutomaticWindowTabbing: Bool { fatalError() }
    public var allowsConcurrentViewDrawing: Bool { get { fatalError() } set { fatalError() } }
    public var allowsToolTipsWhenApplicationIsInactive: Bool { get { fatalError() } set { fatalError() } }
    public var alphaValue: CGFloat { get { fatalError() } set { fatalError() } }
    public func anchorAttribute(for orientation: NSLayoutConstraint.Orientation) -> NSLayoutConstraint.Attribute { fatalError() }
    public var animationBehavior: NSWindow.AnimationBehavior { get { fatalError() } set { fatalError() } }
    public func animationResizeTime(_ newFrame: NSRect) -> TimeInterval { fatalError() }
    public var appearanceSource: (NSAppearanceCustomization)! { get { fatalError() } set { fatalError() } }
    public var areCursorRectsEnabled: Bool { get { fatalError() } }
    public var aspectRatio: NSSize { get { fatalError() } set { fatalError() } }
    public var attachedSheet: NSWindow? { get { fatalError() } }
    public func autorecalculatesContentBorderThickness(for edge: NSRectEdge) -> Bool { fatalError() }
    public var autorecalculatesKeyViewLoop: Bool { get { fatalError() } set { fatalError() } }
    public func backingAlignedRect(_ rect: NSRect, options: AlignmentOptions) -> NSRect { fatalError() }
    public var backingLocation: NSWindow.BackingLocation { get { fatalError() } }
    public var backingType: NSWindow.BackingStoreType { get { fatalError() } set { fatalError() } }
    public func becomeMain() { fatalError() }
    public func beginCriticalSheet(_ sheetWindow: NSWindow) async -> NSApplication.ModalResponse { fatalError() }
    public func beginCriticalSheet(_ sheetWindow: NSWindow, completionHandler handler: ((NSApplication.ModalResponse) -> Void)?) { fatalError() }
    public func beginDraggingSession(items: [NSDraggingItem], event: NSEvent, source: NSDraggingSource) -> NSDraggingSession { fatalError() }
    public func beginSheet(_ sheetWindow: NSWindow) async -> NSApplication.ModalResponse { fatalError() }
    public func cacheImage(in rect: NSRect) { fatalError() }
    public var canBecomeVisibleWithoutLogin: Bool { get { fatalError() } set { fatalError() } }
    public var canHide: Bool { get { fatalError() } set { fatalError() } }
    public func canRepresent(_ displayGamut: NSDisplayGamut) -> Bool { fatalError() }
    public func canStoreColor() -> Bool { fatalError() }
    public func cascadeTopLeft(from topLeftPoint: NSPoint) -> NSPoint { fatalError() }
    public var cascadingReferenceFrame: NSRect { get { fatalError() } }
    public var childWindows: [NSWindow]? { get { fatalError() } }
    public var collectionBehavior: NSWindow.CollectionBehavior { get { fatalError() } set { fatalError() } }
    public var colorSpace: NSColorSpace? { get { fatalError() } set { fatalError() } }
    public func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect { fatalError() }
    public var contentAspectRatio: NSSize { get { fatalError() } set { fatalError() } }
    public func contentBorderThickness(for edge: NSRectEdge) -> CGFloat { fatalError() }
    public var contentLayoutGuide: Any? { get { fatalError() } }
    public var contentLayoutRect: NSRect { get { fatalError() } }
    public func contentRect(forFrameRect frameRect: NSRect) -> NSRect { fatalError() }
    public class func contentRect(forFrameRect fRect: NSRect, styleMask style: NSWindow.StyleMask) -> NSRect { fatalError() }
    public var contentResizeIncrements: NSSize { get { fatalError() } set { fatalError() } }
    public var contentViewController: NSViewController? { get { fatalError() } set { fatalError() } }
    public func convertFromBacking(_ rect: NSRect) -> NSRect { fatalError() }
    public func convertFromScreen(_ rect: NSRect) -> NSRect { fatalError() }
    public func convertPoint(fromScreen point: NSPoint) -> NSPoint { fatalError() }
    public func convertPoint(toScreen point: NSPoint) -> NSPoint { fatalError() }
    public func convertPointFromBacking(_ point: NSPoint) -> NSPoint { fatalError() }
    public func convertPointToBacking(_ point: NSPoint) -> NSPoint { fatalError() }
    public func convertToBacking(_ rect: NSRect) -> NSRect { fatalError() }
    public func convertToScreen(_ rect: NSRect) -> NSRect { fatalError() }
    public var currentEvent: NSEvent? { get { fatalError() } }
    public func dataWithEPS(inside rect: NSRect) -> Data { fatalError() }
    public func dataWithPDF(inside rect: NSRect) -> Data { fatalError() }
    public var deepestScreen: NSScreen? { get { fatalError() } }
    public var defaultButtonCell: NSButtonCell? { get { fatalError() } set { fatalError() } }
    public class var defaultDepthLimit: NSWindow.Depth { fatalError() }
    public var depthLimit: NSWindow.Depth { get { fatalError() } set { fatalError() } }
    public var deviceDescription: [NSDeviceDescriptionKey : Any] { get { fatalError() } }
    public class var didBecomeKeyNotification: NSNotification.Name { fatalError() }
    public class var didBecomeMainNotification: NSNotification.Name { fatalError() }
    public class var didChangeBackingPropertiesNotification: NSNotification.Name { fatalError() }
    public class var didChangeOcclusionStateNotification: NSNotification.Name { fatalError() }
    public class var didChangeScreenNotification: NSNotification.Name { fatalError() }
    public class var didChangeScreenProfileNotification: NSNotification.Name { fatalError() }
    public class var didDeminiaturizeNotification: NSNotification.Name { fatalError() }
    public class var didEndLiveResizeNotification: NSNotification.Name { fatalError() }
    public class var didEndSheetNotification: NSNotification.Name { fatalError() }
    public class var didEnterFullScreenNotification: NSNotification.Name { fatalError() }
    public class var didEnterVersionBrowserNotification: NSNotification.Name { fatalError() }
    public class var didExitFullScreenNotification: NSNotification.Name { fatalError() }
    public class var didExitVersionBrowserNotification: NSNotification.Name { fatalError() }
    public class var didExposeNotification: NSNotification.Name { fatalError() }
    public class var didMiniaturizeNotification: NSNotification.Name { fatalError() }
    public class var didMoveNotification: NSNotification.Name { fatalError() }
    public class var didResignKeyNotification: NSNotification.Name { fatalError() }
    public class var didResignMainNotification: NSNotification.Name { fatalError() }
    public class var didResizeNotification: NSNotification.Name { fatalError() }
    public class var didUpdateNotification: NSNotification.Name { fatalError() }
    public func disableCursorRects() { fatalError() }
    public func disableFlushing() { fatalError() }
    public func disableKeyEquivalentForDefaultButtonCell() { fatalError() }
    public func disableScreenUpdatesUntilFlush() { fatalError() }
    public func disableSnapshotRestoration() { fatalError() }
    public func discardCachedImage() { fatalError() }
    public func discardCursorRects() { fatalError() }
    public func discardEvents(matching mask: NSEvent.EventTypeMask, before lastEvent: NSEvent?) { fatalError() }
    public func display() { fatalError() }
    public func displayIfNeeded() { fatalError() }
    public func displayLink(target: Any, selector: Selector) -> CADisplayLink { fatalError() }
    public var displaysWhenScreenProfileChanges: Bool { get { fatalError() } set { fatalError() } }
    public var dockTile: NSDockTile { get { fatalError() } }
    public func drag(_ image: NSImage, at baseLocation: NSPoint, offset initialOffset: NSSize, event: NSEvent, pasteboard pboard: NSPasteboard, source sourceObj: Any, slideBack slideFlag: Bool) { fatalError() }
    public var drawers: [NSDrawer]? { get { fatalError() } }
    public func enableCursorRects() { fatalError() }
    public func enableFlushing() { fatalError() }
    public func enableKeyEquivalentForDefaultButtonCell() { fatalError() }
    public func enableSnapshotRestoration() { fatalError() }
    public func flush() { fatalError() }
    public func flushIfNeeded() { fatalError() }
    public var frameAutosaveName: NSWindow.FrameAutosaveName { get { fatalError() } }
    public var frameDescriptor: NSWindow.PersistableFrameDescriptor { get { fatalError() } }
    public func frameRect(forContentRect contentRect: NSRect) -> NSRect { fatalError() }
    public class func frameRect(forContentRect cRect: NSRect, styleMask style: NSWindow.StyleMask) -> NSRect { fatalError() }
    public func gState() -> Int { fatalError() }
    public var graphicsContext: NSGraphicsContext? { get { fatalError() } }
    public func handleClose(_ command: NSCloseCommand) -> Any? { fatalError() }
    public func handlePrint(_ command: NSScriptCommand) -> Any? { fatalError() }
    public func handleSave(_ command: NSScriptCommand) -> Any? { fatalError() }
    public var hasActiveWindowSharingSession: Bool { get { fatalError() } }
    public var hasCloseBox: Bool { get { fatalError() } }
    public var hasDynamicDepthLimit: Bool { get { fatalError() } }
    public var hasTitleBar: Bool { get { fatalError() } }
    public var hidesOnDeactivate: Bool { get { fatalError() } set { fatalError() } }
    public var ignoresMouseEvents: Bool { get { fatalError() } set { fatalError() } }
    public var inLiveResize: Bool { get { fatalError() } }
    public var initialFirstResponder: NSView? { get { fatalError() } set { fatalError() } }
    public func insertTitlebarAccessoryViewController(_ childViewController: NSTitlebarAccessoryViewController, at index: Int) { fatalError() }
    public func invalidateCursorRects(for view: NSView) { fatalError() }
    public func invalidateShadow() { fatalError() }
    public var isAutodisplay: Bool { get { fatalError() } set { fatalError() } }
    public var isDocumentEdited: Bool { get { fatalError() } set { fatalError() } }
    public var isExcludedFromWindowsMenu: Bool { get { fatalError() } set { fatalError() } }
    public var isFloatingPanel: Bool { get { fatalError() } }
    public var isFlushWindowDisabled: Bool { get { fatalError() } }
    public var isMiniaturizable: Bool { get { fatalError() } }
    public var isModalPanel: Bool { get { fatalError() } }
    public var isMovable: Bool { get { fatalError() } set { fatalError() } }
    public var isMovableByWindowBackground: Bool { get { fatalError() } set { fatalError() } }
    public var isOnActiveSpace: Bool { get { fatalError() } }
    public var isOneShot: Bool { get { fatalError() } set { fatalError() } }
    public var isResizable: Bool { get { fatalError() } }
    public var isRestorable: Bool { get { fatalError() } set { fatalError() } }
    public var isZoomable: Bool { get { fatalError() } }
    public var keyViewSelectionDirection: NSWindow.SelectionDirection { get { fatalError() } }
    public func layoutIfNeeded() { fatalError() }
    public var maxFullScreenContentSize: NSSize { get { fatalError() } set { fatalError() } }
    public class func menuChanged(_ menu: NSMenu) { fatalError() }
    public class func minFrameWidth(withTitle title: String, styleMask style: NSWindow.StyleMask) -> CGFloat { fatalError() }
    public var minFullScreenContentSize: NSSize { get { fatalError() } set { fatalError() } }
    public var miniwindowImage: NSImage? { get { fatalError() } set { fatalError() } }
    public var miniwindowTitle: String! { get { fatalError() } set { fatalError() } }
    public var mouseLocationOutsideOfEventStream: NSPoint { get { fatalError() } }
    public func nextEvent(matching mask: NSEvent.EventTypeMask) -> NSEvent? { fatalError() }
    public func nextEvent(matching mask: NSEvent.EventTypeMask, until expiration: Date?, inMode mode: RunLoop.Mode, dequeue deqFlag: Bool) -> NSEvent? { fatalError() }
    public var occlusionState: NSWindow.OcclusionState { get { fatalError() } }
    public class var oldColorSpaceUserInfoKey: String { fatalError() }
    public class var oldScaleFactorUserInfoKey: String { fatalError() }
    public func order(_ place: NSWindow.OrderingMode, relativeTo otherWin: Int) { fatalError() }
    public func orderBack(_ sender: Any?) { fatalError() }
    public func orderFrontRegardless() { fatalError() }
    public var orderedIndex: Int { get { fatalError() } set { fatalError() } }
    public var parent: NSWindow? { get { fatalError() } set { fatalError() } }
    public func performClose(_ sender: Any?) { fatalError() }
    public func performDrag(with event: NSEvent) { fatalError() }
    public func performMiniaturize(_ sender: Any?) { fatalError() }
    public func postEvent(_ event: NSEvent, atStart flag: Bool) { fatalError() }
    public var preferredBackingLocation: NSWindow.BackingLocation { get { fatalError() } set { fatalError() } }
    public var preservesContentDuringLiveResize: Bool { get { fatalError() } set { fatalError() } }
    public var preventsApplicationTerminationWhenModal: Bool { get { fatalError() } set { fatalError() } }
    public func printWindow(_ sender: Any?) { fatalError() }
    public func recalculateKeyViewLoop() { fatalError() }
    public func registerForDraggedTypes(_ newTypes: [NSPasteboard.PasteboardType]) { fatalError() }
    public func removeChildWindow(_ childWin: NSWindow) { fatalError() }
    public class func removeFrame(usingName name: NSWindow.FrameAutosaveName) { fatalError() }
    public func removeTitlebarAccessoryViewController(at index: Int) { fatalError() }
    public var representedFilename: String { get { fatalError() } set { fatalError() } }
    public var representedURL: URL? { get { fatalError() } set { fatalError() } }
    public func requestSharingOfWindow(_ window: NSWindow) async throws { fatalError() }
    public func requestSharingOfWindow(_ window: NSWindow, completionHandler: @escaping ((any Error)?) -> Void) { fatalError() }
    public func requestSharingOfWindow(usingPreview image: NSImage, title: String) async throws { fatalError() }
    public func requestSharingOfWindow(usingPreview image: NSImage, title: String, completionHandler: @escaping ((any Error)?) -> Void) { fatalError() }
    public func resetCursorRects() { fatalError() }
    public var resizeFlags: NSEvent.ModifierFlags { get { fatalError() } }
    public var resizeIncrements: NSSize { get { fatalError() } set { fatalError() } }
    public var restorationClass: (NSWindowRestoration.Type)? { get { fatalError() } set { fatalError() } }
    public func restoreCachedImage() { fatalError() }
    public func runToolbarCustomizationPalette(_ sender: Any?) { fatalError() }
    public var screen: NSScreen? {
        let screens = NSScreen.screens
        for s in screens where s.frame.intersects(frame) { return s }
        return screens.first
    }
    public func selectKeyView(following view: NSView) { fatalError() }
    public func selectKeyView(preceding view: NSView) { fatalError() }
    public func setAnchorAttribute(_ attr: NSLayoutConstraint.Attribute, for orientation: NSLayoutConstraint.Orientation) { fatalError() }
    public func setAutorecalculatesContentBorderThickness(_ flag: Bool, for edge: NSRectEdge) { fatalError() }
    public func setContentBorderThickness(_ thickness: CGFloat, for edge: NSRectEdge) { fatalError() }
    @objc(setContentSize:) public func setContentSize(_ size: NSSize) { frame.size = size }
    @objc(setDynamicDepthLimit:) public func setDynamicDepthLimit(_ flag: Bool) { _ = flag }
    @objc(setFrame:display:animate:) public func setFrame(_ frameRect: NSRect, display displayFlag: Bool, animate animateFlag: Bool) { frame = frameRect; _ = (displayFlag, animateFlag) }
    public func setFrame(from string: NSWindow.PersistableFrameDescriptor) { fatalError() }
    public func setFrameUsingName(_ name: NSWindow.FrameAutosaveName, force: Bool) -> Bool { fatalError() }
    @objc(setIsMiniaturized:) public func setIsMiniaturized(_ flag: Bool) { isMiniaturized = flag }
    @objc(setIsVisible:) public func setIsVisible(_ flag: Bool) { if flag { orderFront(nil) } else { orderOut(nil) } }
    @objc(setIsZoomed:) public func setIsZoomed(_ flag: Bool) { isZoomed = flag }
    @objc(setTitleWithRepresentedFilename:) public func setTitleWithRepresentedFilename(_ filename: String) { title = filename }
    public var sharingType: NSWindow.SharingType { get { fatalError() } set { fatalError() } }
    public var showsResizeIndicator: Bool { get { fatalError() } set { fatalError() } }
    public var showsToolbarButton: Bool { get { fatalError() } set { fatalError() } }
    public class func standardWindowButton(_ b: NSWindow.ButtonType, for styleMask: NSWindow.StyleMask) -> NSButton? { fatalError() }
    public var subtitle: String { get { fatalError() } set { fatalError() } }
    public var tab: NSWindowTab { get { fatalError() } }
    public var tabGroup: NSWindowTabGroup? { get { fatalError() } }
    public var tabbedWindows: [NSWindow]? { get { fatalError() } }
    public var tabbingIdentifier: NSWindow.TabbingIdentifier { get { fatalError() } set { fatalError() } }
    public var tabbingMode: NSWindow.TabbingMode { get { fatalError() } set { fatalError() } }
    public var titlebarAccessoryViewControllers: [NSTitlebarAccessoryViewController] { get { fatalError() } set { fatalError() } }
    public func toggleToolbarShown(_ sender: Any?) { fatalError() }
    public func trackEvents(matching mask: NSEvent.EventTypeMask, timeout: TimeInterval, mode: RunLoop.Mode, handler trackingHandler: (NSEvent?, UnsafeMutablePointer<ObjCBool>) -> Void) { fatalError() }
    public func transferWindowSharing(to window: NSWindow) async throws { fatalError() }
    public func transferWindowSharing(to window: NSWindow, completionHandler: @escaping ((any Error)?) -> Void) { fatalError() }
    public func unregisterDraggedTypes() { fatalError() }
    public func update() { fatalError() }
    public func updateConstraintsIfNeeded() { fatalError() }
    public func useOptimizedDrawing(_ flag: Bool) { fatalError() }
    public class var userTabbingPreference: NSWindow.UserTabbingPreference { fatalError() }
    public var viewsNeedDisplay: Bool { get { fatalError() } set { fatalError() } }
    public func visualizeConstraints(_ constraints: [NSLayoutConstraint]?) { fatalError() }
    public class var willBeginSheetNotification: NSNotification.Name { fatalError() }
    public class var willCloseNotification: NSNotification.Name { fatalError() }
    public class var willEnterFullScreenNotification: NSNotification.Name { fatalError() }
    public class var willEnterVersionBrowserNotification: NSNotification.Name { fatalError() }
    public class var willExitFullScreenNotification: NSNotification.Name { fatalError() }
    public class var willExitVersionBrowserNotification: NSNotification.Name { fatalError() }
    public class var willMiniaturizeNotification: NSNotification.Name { fatalError() }
    public class var willMoveNotification: NSNotification.Name { fatalError() }
    public class var willStartLiveResizeNotification: NSNotification.Name { fatalError() }
    public var windowController: NSWindowController? { get { fatalError() } set { fatalError() } }
    public class func windowNumbers(options: NSWindow.NumberListOptions) -> [NSNumber]? { fatalError() }
    public var windowRef: UnsafeMutableRawPointer { get { fatalError() } }
    public var windowTitlebarLayoutDirection: NSUserInterfaceLayoutDirection { get { fatalError() } }
    public var worksWhenModal: Bool { get { fatalError() } }
}

public extension NSWindow.AnimationBehavior {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSWindow.BackingLocation {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSWindow.BackingStoreType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSWindow.ButtonType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public static var fullScreenButton: NSWindow.ButtonType { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSWindow.CollectionBehavior {
    public static var auxiliary: NSWindow.CollectionBehavior { fatalError() }
    public static var canJoinAllApplications: NSWindow.CollectionBehavior { fatalError() }
    public static var canJoinAllSpaces: NSWindow.CollectionBehavior { fatalError() }
    public static var fullScreenAllowsTiling: NSWindow.CollectionBehavior { fatalError() }
    public static var fullScreenAuxiliary: NSWindow.CollectionBehavior { fatalError() }
    public static var fullScreenDisallowsTiling: NSWindow.CollectionBehavior { fatalError() }
    public static var fullScreenNone: NSWindow.CollectionBehavior { fatalError() }
    public static var fullScreenPrimary: NSWindow.CollectionBehavior { fatalError() }
    public static var ignoresCycle: NSWindow.CollectionBehavior { fatalError() }
    public static var managed: NSWindow.CollectionBehavior { fatalError() }
    public static var moveToActiveSpace: NSWindow.CollectionBehavior { fatalError() }
    public static var participatesInCycle: NSWindow.CollectionBehavior { fatalError() }
    public static var primary: NSWindow.CollectionBehavior { fatalError() }
    public static var stationary: NSWindow.CollectionBehavior { fatalError() }
    public static var transient: NSWindow.CollectionBehavior { fatalError() }
}

public extension NSWindow.Depth {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public static var availableDepths: [NSWindow.Depth] { fatalError() }
    public static func bestDepth(colorSpaceName: NSColorSpaceName, bitsPerSample: Int, bitsPerPixel: Int, isPlanar: Bool) -> (NSWindow.Depth, isExactMatch: Bool) { fatalError() }
    public var bitsPerPixel: Int { get { fatalError() } }
    public var bitsPerSample: Int { get { fatalError() } }
    public var colorSpaceName: NSColorSpaceName? { get { fatalError() } }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int32) { fatalError() }
    public var isPlanar: Bool { get { fatalError() } }
}

public extension NSWindow.Level {
    public static func +(lhs: Self.RawValue, rhs: Self) -> Self { fatalError() }
    public static func +=(lhs: inout Self, rhs: Self.RawValue) { fatalError() }
    public static func -(lhs: Self, rhs: Self) -> Self.RawValue { fatalError() }
    public static func -=(lhs: inout Self, rhs: Self.RawValue) { fatalError() }
    public static prefix func ...(minimum: Self) -> PartialRangeFrom<Self> { fatalError() }
    public static func ...(minimum: Self, maximum: Self) -> ClosedRange<Self> { fatalError() }
    public static prefix func ..<(maximum: Self) -> PartialRangeUpTo<Self> { fatalError() }
    public static var dock: NSWindow.Level { fatalError() }
    public static var floating: NSWindow.Level { fatalError() }
    public static var mainMenu: NSWindow.Level { fatalError() }
    public static var modalPanel: NSWindow.Level { fatalError() }
    public static var normal: NSWindow.Level { fatalError() }
    public static var popUpMenu: NSWindow.Level { fatalError() }
    public static var screenSaver: NSWindow.Level { fatalError() }
    public static var statusBar: NSWindow.Level { fatalError() }
    public static var submenu: NSWindow.Level { fatalError() }
    public static var tornOffMenu: NSWindow.Level { fatalError() }
}

public extension NSWindow.NumberListOptions {
    public static var allApplications: NSWindow.NumberListOptions { fatalError() }
    public static var allSpaces: NSWindow.NumberListOptions { fatalError() }
}

public extension NSWindow.OcclusionState {
    public static var visible: NSWindow.OcclusionState { fatalError() }
}

public extension NSWindow.OrderingMode {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSWindow.SelectionDirection {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
}

public extension NSWindow.SharingType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: UInt) { fatalError() }
    public static var readWrite: NSWindow.SharingType { fatalError() }
}

public extension NSWindow.StyleMask {
    public static var borderless: NSWindow.StyleMask { fatalError() }
    public static var closable: NSWindow.StyleMask { fatalError() }
    public static var docModalWindow: NSWindow.StyleMask { fatalError() }
    public static var fullScreen: NSWindow.StyleMask { fatalError() }
    public static var fullSizeContentView: NSWindow.StyleMask { fatalError() }
    public static var hudWindow: NSWindow.StyleMask { fatalError() }
    public static var miniaturizable: NSWindow.StyleMask { fatalError() }
    public static var nonactivatingPanel: NSWindow.StyleMask { fatalError() }
    public static var resizable: NSWindow.StyleMask { fatalError() }
    public static var texturedBackground: NSWindow.StyleMask { fatalError() }
    public static var titled: NSWindow.StyleMask { fatalError() }
    public static var unifiedTitleAndToolbar: NSWindow.StyleMask { fatalError() }
    public static var utilityWindow: NSWindow.StyleMask { fatalError() }
}

public extension NSWindow.TabbingMode {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSWindow.TitleVisibility {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSWindow.ToolbarStyle {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSWindow.UserTabbingPreference {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSWindowController {
    public var contentViewController: NSViewController? { get { fatalError() } set { fatalError() } }
    public var isWindowLoaded: Bool { get { fatalError() } }
    public func loadWindow() { fatalError() }
    public var owner: AnyObject? { get { fatalError() } }
    public var previewRepresentableActivityItems: [NSPreviewRepresentableActivityItem]? { get { fatalError() } set { fatalError() } }
    public func setDocumentEdited(_ dirtyFlag: Bool) { fatalError() }
    public var shouldCascadeWindows: Bool { get { fatalError() } set { fatalError() } }
    public var shouldCloseDocument: Bool { get { fatalError() } set { fatalError() } }
    public var storyboard: NSStoryboard? { get { fatalError() } }
    public func synchronizeWindowTitleWithDocumentName() { fatalError() }
    public func windowDidLoad() { fatalError() }
    public var windowFrameAutosaveName: NSWindow.FrameAutosaveName { get { fatalError() } set { fatalError() } }
    public var windowNibName: NSNib.Name? { get { fatalError() } }
    public var windowNibPath: String? { get { fatalError() } }
    public func windowTitle(forDocumentDisplayName displayName: String) -> String { fatalError() }
    public func windowWillLoad() { fatalError() }
}

public extension NSWindowController.WindowLoading {
    public init(wrappedValue: Value) { fatalError() }
}

public extension NSWindowDelegate {
    public func customWindowsToEnterFullScreen(for window: NSWindow) -> [NSWindow]? { fatalError() }
    public func customWindowsToEnterFullScreen(for window: NSWindow, on screen: NSScreen) -> [NSWindow]? { fatalError() }
    public func customWindowsToExitFullScreen(for window: NSWindow) -> [NSWindow]? { fatalError() }
    public func previewRepresentableActivityItems(for window: NSWindow) -> [NSPreviewRepresentableActivityItem]? { fatalError() }
    public func window(_ window: NSWindow, didDecodeRestorableState state: NSCoder) { fatalError() }
    public func window(_ window: NSWindow, shouldDragDocumentWith event: NSEvent, from dragImageLocation: NSPoint, with pasteboard: NSPasteboard) -> Bool { fatalError() }
    public func window(_ window: NSWindow, shouldPopUpDocumentPathMenu menu: NSMenu) -> Bool { fatalError() }
    public func window(_ window: NSWindow, startCustomAnimationToEnterFullScreenOn screen: NSScreen, withDuration duration: TimeInterval) { fatalError() }
    public func window(_ window: NSWindow, startCustomAnimationToEnterFullScreenWithDuration duration: TimeInterval) { fatalError() }
    public func window(_ window: NSWindow, startCustomAnimationToExitFullScreenWithDuration duration: TimeInterval) { fatalError() }
    public func window(_ window: NSWindow, willEncodeRestorableState state: NSCoder) { fatalError() }
    public func window(_ window: NSWindow, willPositionSheet sheet: NSWindow, using rect: NSRect) -> NSRect { fatalError() }
    public func window(_ window: NSWindow, willResizeForVersionBrowserWithMaxPreferredSize maxPreferredFrameSize: NSSize, maxAllowedSize maxAllowedFrameSize: NSSize) -> NSSize { fatalError() }
    public func window(_ window: NSWindow, willUseFullScreenContentSize proposedSize: NSSize) -> NSSize { fatalError() }
    public func window(_ window: NSWindow, willUseFullScreenPresentationOptions proposedOptions: NSApplication.PresentationOptions) -> NSApplication.PresentationOptions { fatalError() }
    public func windowDidChangeBackingProperties(_ notification: Notification) { fatalError() }
    public func windowDidChangeOcclusionState(_ notification: Notification) { fatalError() }
    public func windowDidChangeScreen(_ notification: Notification) { fatalError() }
    public func windowDidChangeScreenProfile(_ notification: Notification) { fatalError() }
    public func windowDidEndLiveResize(_ notification: Notification) { fatalError() }
    public func windowDidEndSheet(_ notification: Notification) { fatalError() }
    public func windowDidEnterFullScreen(_ notification: Notification) { fatalError() }
    public func windowDidEnterVersionBrowser(_ notification: Notification) { fatalError() }
    public func windowDidExitFullScreen(_ notification: Notification) { fatalError() }
    public func windowDidExitVersionBrowser(_ notification: Notification) { fatalError() }
    public func windowDidExpose(_ notification: Notification) { fatalError() }
    public func windowDidFailToEnterFullScreen(_ window: NSWindow) { fatalError() }
    public func windowDidFailToExitFullScreen(_ window: NSWindow) { fatalError() }
    public func windowForSharingRequest(from window: NSWindow) -> NSWindow? { fatalError() }
    public func windowShouldZoom(_ window: NSWindow, toFrame newFrame: NSRect) -> Bool { fatalError() }
    public func windowWillBeginSheet(_ notification: Notification) { fatalError() }
    public func windowWillEnterFullScreen(_ notification: Notification) { fatalError() }
    public func windowWillEnterVersionBrowser(_ notification: Notification) { fatalError() }
    public func windowWillExitFullScreen(_ notification: Notification) { fatalError() }
    public func windowWillExitVersionBrowser(_ notification: Notification) { fatalError() }
    public func windowWillMove(_ notification: Notification) { fatalError() }
    public func windowWillResize(_ sender: NSWindow, to frameSize: NSSize) -> NSSize { fatalError() }
    public func windowWillReturnFieldEditor(_ sender: NSWindow, to client: Any?) -> Any? { fatalError() }
    public func windowWillReturnUndoManager(_ window: NSWindow) -> UndoManager? { fatalError() }
    public func windowWillStartLiveResize(_ notification: Notification) { fatalError() }
    public func windowWillUseStandardFrame(_ window: NSWindow, defaultFrame newFrame: NSRect) -> NSRect { fatalError() }
}

public extension NSWindowTab {
    public var accessoryView: NSView? { get { fatalError() } set { fatalError() } }
    public var attributedTitle: NSAttributedString? { get { fatalError() } set { fatalError() } }
    public var title: String! { get { fatalError() } set { fatalError() } }
    public var toolTip: String! { get { fatalError() } set { fatalError() } }
}

public extension NSWindowTabGroup {
    public func addWindow(_ window: NSWindow) { fatalError() }
    public var identifier: NSWindow.TabbingIdentifier { get { fatalError() } }
    public func insertWindow(_ window: NSWindow, at index: Int) { fatalError() }
    public var isOverviewVisible: Bool { get { fatalError() } set { fatalError() } }
    public var isTabBarVisible: Bool { get { fatalError() } }
    public func removeWindow(_ window: NSWindow) { fatalError() }
    public var selectedWindow: NSWindow? { get { fatalError() } set { fatalError() } }
    public var windows: [NSWindow] { get { fatalError() } }
}

public extension NSWorkspace {
    public func absolutePathForApplication(withBundleIdentifier bundleIdentifier: String) -> String? { fatalError() }
    public class var accessibilityDisplayOptionsDidChangeNotification: NSNotification.Name { fatalError() }
    public var accessibilityDisplayShouldDifferentiateWithoutColor: Bool { get { fatalError() } }
    public var accessibilityDisplayShouldIncreaseContrast: Bool { get { fatalError() } }
    public var accessibilityDisplayShouldInvertColors: Bool { get { fatalError() } }
    public var accessibilityDisplayShouldReduceMotion: Bool { get { fatalError() } }
    public var accessibilityDisplayShouldReduceTransparency: Bool { get { fatalError() } }
    public class var activeSpaceDidChangeNotification: NSNotification.Name { fatalError() }
    public class var applicationUserInfoKey: String { fatalError() }
    public func desktopImageOptions(for screen: NSScreen) -> [NSWorkspace.DesktopImageOptionKey : Any]? { fatalError() }
    public func desktopImageURL(for screen: NSScreen) -> URL? { fatalError() }
    public class var didActivateApplicationNotification: NSNotification.Name { fatalError() }
    public class var didChangeFileLabelsNotification: NSNotification.Name { fatalError() }
    public class var didDeactivateApplicationNotification: NSNotification.Name { fatalError() }
    public class var didHideApplicationNotification: NSNotification.Name { fatalError() }
    public class var didLaunchApplicationNotification: NSNotification.Name { fatalError() }
    public class var didMountNotification: NSNotification.Name { fatalError() }
    public class var didPerformFileOperationNotification: NSNotification.Name { fatalError() }
    public class var didRenameVolumeNotification: NSNotification.Name { fatalError() }
    public class var didTerminateApplicationNotification: NSNotification.Name { fatalError() }
    public class var didUnhideApplicationNotification: NSNotification.Name { fatalError() }
    public class var didUnmountNotification: NSNotification.Name { fatalError() }
    public class var didWakeNotification: NSNotification.Name { fatalError() }
    public func duplicate(_ URLs: [URL]) async throws -> [URL : URL] { fatalError() }
    public func duplicate(_ URLs: [URL], completionHandler handler: (@Sendable ([URL : URL], (any Error)?) -> Void)?) { fatalError() }
    public func extendPowerOff(by requested: Int) -> Int { fatalError() }
    public func filenameExtension(_ filenameExtension: String, isValidForType typeName: String) -> Bool { fatalError() }
    public func fullPath(forApplication appName: String) -> String? { fatalError() }
    public func getFileSystemInfo(forPath fullPath: String, isRemovable removableFlag: UnsafeMutablePointer<ObjCBool>?, isWritable writableFlag: UnsafeMutablePointer<ObjCBool>?, isUnmountable unmountableFlag: UnsafeMutablePointer<ObjCBool>?, description: AutoreleasingUnsafeMutablePointer<NSString?>?, type fileSystemType: AutoreleasingUnsafeMutablePointer<NSString?>?) -> Bool { fatalError() }
    public func getInfoForFile(_ fullPath: String, application appName: AutoreleasingUnsafeMutablePointer<NSString?>?, type: AutoreleasingUnsafeMutablePointer<NSString?>?) -> Bool { fatalError() }
    public func hideOtherApplications() { fatalError() }
    public func icon(for contentType: UTType) -> NSImage { fatalError() }
    public func icon(forFile fullPath: String) -> NSImage { fatalError() }
    public func icon(forFileType fileType: String) -> NSImage { fatalError() }
    public func icon(forFiles fullPaths: [String]) -> NSImage? { fatalError() }
    public func isFilePackage(atPath fullPath: String) -> Bool { fatalError() }
    public var isSwitchControlEnabled: Bool { get { fatalError() } }
    public var isVoiceOverEnabled: Bool { get { fatalError() } }
    public func launchApplication(_ appName: String, showIcon: Bool, autolaunch: Bool) -> Bool { fatalError() }
    public func launchApplication(withBundleIdentifier bundleIdentifier: String, options: NSWorkspace.LaunchOptions, additionalEventParamDescriptor descriptor: NSAppleEventDescriptor?, launchIdentifier identifier: AutoreleasingUnsafeMutablePointer<NSNumber?>?) -> Bool { fatalError() }
    public func localizedDescription(forType typeName: String) -> String? { fatalError() }
    public class var localizedVolumeNameUserInfoKey: String { fatalError() }
    public func mountedLocalVolumePaths() -> [Any]? { fatalError() }
    public func mountedRemovableMedia() -> [Any]? { fatalError() }
    public func noteFileSystemChanged(_ path: String) { fatalError() }
    public class var oldLocalizedVolumeNameUserInfoKey: String { fatalError() }
    public class var oldVolumeURLUserInfoKey: String { fatalError() }
    public func open(_ url: URL, configuration: NSWorkspace.OpenConfiguration) async throws -> NSRunningApplication { fatalError() }
    public func open(_ url: URL, configuration: NSWorkspace.OpenConfiguration, completionHandler: (@Sendable (NSRunningApplication?, (any Error)?) -> Void)?) { fatalError() }
    public func open(_ url: URL, options: NSWorkspace.LaunchOptions, configuration: [NSWorkspace.LaunchConfigurationKey : Any]) throws -> NSRunningApplication { fatalError() }
    public func open(_ urls: [URL], withAppBundleIdentifier bundleIdentifier: String?, options: NSWorkspace.LaunchOptions, additionalEventParamDescriptor descriptor: NSAppleEventDescriptor?, launchIdentifiers identifiers: AutoreleasingUnsafeMutablePointer<NSArray?>?) -> Bool { fatalError() }
    public func open(_ urls: [URL], withApplicationAt applicationURL: URL, configuration: NSWorkspace.OpenConfiguration) async throws -> NSRunningApplication { fatalError() }
    public func open(_ urls: [URL], withApplicationAt applicationURL: URL, configuration: NSWorkspace.OpenConfiguration, completionHandler: (@Sendable (NSRunningApplication?, (any Error)?) -> Void)?) { fatalError() }
    public func open(_ urls: [URL], withApplicationAt applicationURL: URL, options: NSWorkspace.LaunchOptions, configuration: [NSWorkspace.LaunchConfigurationKey : Any]) throws -> NSRunningApplication { fatalError() }
    public func openApplication(at applicationURL: URL, configuration: NSWorkspace.OpenConfiguration) async throws -> NSRunningApplication { fatalError() }
    public func openFile(_ fullPath: String, from image: NSImage?, at point: NSPoint, in view: NSView?) -> Bool { fatalError() }
    public func openFile(_ fullPath: String, withApplication appName: String?, andDeactivate flag: Bool) -> Bool { fatalError() }
    public func performFileOperation(_ operation: NSWorkspace.FileOperationName, source: String, destination: String, files: [Any], tag: UnsafeMutablePointer<Int>?) -> Bool { fatalError() }
    public func preferredFilenameExtension(forType typeName: String) -> String? { fatalError() }
    public func recycle(_ URLs: [URL], completionHandler handler: (@Sendable ([URL : URL], (any Error)?) -> Void)?) { fatalError() }
    public func requestAuthorization(to type: NSWorkspace.AuthorizationType) async throws -> NSWorkspace.Authorization { fatalError() }
    public func requestAuthorization(to type: NSWorkspace.AuthorizationType, completionHandler: @escaping @Sendable (NSWorkspace.Authorization?, (any Error)?) -> Void) { fatalError() }
    public class var screensDidSleepNotification: NSNotification.Name { fatalError() }
    public class var screensDidWakeNotification: NSNotification.Name { fatalError() }
    public class var sessionDidBecomeActiveNotification: NSNotification.Name { fatalError() }
    public class var sessionDidResignActiveNotification: NSNotification.Name { fatalError() }
    public func setDefaultApplication(at applicationURL: URL, toOpen contentType: UTType) async throws { fatalError() }
    public func setDefaultApplication(at applicationURL: URL, toOpen contentType: UTType, completion completionHandler: (@Sendable ((any Error)?) -> Void)?) { fatalError() }
    public func setDefaultApplication(at applicationURL: URL, toOpenContentTypeOfFileAt url: URL) async throws { fatalError() }
    public func setDefaultApplication(at applicationURL: URL, toOpenContentTypeOfFileAt url: URL, completion completionHandler: (@Sendable ((any Error)?) -> Void)?) { fatalError() }
    public func setDefaultApplication(at applicationURL: URL, toOpenFileAt url: URL) async throws { fatalError() }
    public func setDefaultApplication(at applicationURL: URL, toOpenFileAt url: URL, completion completionHandler: (@Sendable ((any Error)?) -> Void)?) { fatalError() }
    public func setDefaultApplication(at applicationURL: URL, toOpenURLsWithScheme urlScheme: String) async throws { fatalError() }
    public func setDefaultApplication(at applicationURL: URL, toOpenURLsWithScheme urlScheme: String, completion completionHandler: (@Sendable ((any Error)?) -> Void)?) { fatalError() }
    public func setDesktopImageURL(_ url: URL, for screen: NSScreen, options: [NSWorkspace.DesktopImageOptionKey : Any]) throws { fatalError() }
    public func setIcon(_ image: NSImage?, forFile fullPath: String, options: NSWorkspace.IconCreationOptions) -> Bool { fatalError() }
    public class var shared: NSWorkspace { fatalError() }
    public func showSearchResults(forQueryString queryString: String) -> Bool { fatalError() }
    public func type(_ firstTypeName: String, conformsToType secondTypeName: String) -> Bool { fatalError() }
    public func type(ofFile absoluteFilePath: String) throws -> String { fatalError() }
    public func unmountAndEjectDevice(at url: URL) throws { fatalError() }
    public func unmountAndEjectDevice(atPath path: String) -> Bool { fatalError() }
    public func urlForApplication(toOpen contentType: UTType) -> URL? { fatalError() }
    public func urlForApplication(withBundleIdentifier bundleIdentifier: String) -> URL? { fatalError() }
    public func urlsForApplications(toOpen contentType: UTType) -> [URL] { fatalError() }
    public func urlsForApplications(withBundleIdentifier bundleIdentifier: String) -> [URL] { fatalError() }
    public class var volumeURLUserInfoKey: String { fatalError() }
    public class var willLaunchApplicationNotification: NSNotification.Name { fatalError() }
    public class var willPowerOffNotification: NSNotification.Name { fatalError() }
    public class var willSleepNotification: NSNotification.Name { fatalError() }
    public class var willUnmountNotification: NSNotification.Name { fatalError() }
}

public extension NSWorkspace.AuthorizationType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSWorkspace.DesktopImageOptionKey {
    public static var allowClipping: NSWorkspace.DesktopImageOptionKey { fatalError() }
    public static var fillColor: NSWorkspace.DesktopImageOptionKey { fatalError() }
    public static var imageScaling: NSWorkspace.DesktopImageOptionKey { fatalError() }
}

public extension NSWorkspace.FileOperationName {
    public static var compressOperation: NSWorkspace.FileOperationName { fatalError() }
    public static var copyOperation: NSWorkspace.FileOperationName { fatalError() }
    public static var decompressOperation: NSWorkspace.FileOperationName { fatalError() }
    public static var decryptOperation: NSWorkspace.FileOperationName { fatalError() }
    public static var destroyOperation: NSWorkspace.FileOperationName { fatalError() }
    public static var duplicateOperation: NSWorkspace.FileOperationName { fatalError() }
    public static var encryptOperation: NSWorkspace.FileOperationName { fatalError() }
    public static var linkOperation: NSWorkspace.FileOperationName { fatalError() }
    public static var moveOperation: NSWorkspace.FileOperationName { fatalError() }
    public static var recycleOperation: NSWorkspace.FileOperationName { fatalError() }
}

public extension NSWorkspace.IconCreationOptions {
    public static var exclude10_4ElementsIconCreationOption: NSWorkspace.IconCreationOptions { fatalError() }
    public static var excludeQuickDrawElementsIconCreationOption: NSWorkspace.IconCreationOptions { fatalError() }
}

public extension NSWorkspace.LaunchConfigurationKey {
    public static var appleEvent: NSWorkspace.LaunchConfigurationKey { fatalError() }
    public static var architecture: NSWorkspace.LaunchConfigurationKey { fatalError() }
    public static var arguments: NSWorkspace.LaunchConfigurationKey { fatalError() }
    public static var environment: NSWorkspace.LaunchConfigurationKey { fatalError() }
}

public extension NSWorkspace.LaunchOptions {
    public static var allowingClassicStartup: NSWorkspace.LaunchOptions { fatalError() }
    public static var andHide: NSWorkspace.LaunchOptions { fatalError() }
    public static var andHideOthers: NSWorkspace.LaunchOptions { fatalError() }
    public static var andPrint: NSWorkspace.LaunchOptions { fatalError() }
    public static var async: NSWorkspace.LaunchOptions { fatalError() }
    public static var `default`: NSWorkspace.LaunchOptions { fatalError() }
    public static var inhibitingBackgroundOnly: NSWorkspace.LaunchOptions { fatalError() }
    public static var newInstance: NSWorkspace.LaunchOptions { fatalError() }
    public static var preferringClassic: NSWorkspace.LaunchOptions { fatalError() }
    public static var withErrorPresentation: NSWorkspace.LaunchOptions { fatalError() }
    public static var withoutActivation: NSWorkspace.LaunchOptions { fatalError() }
    public static var withoutAddingToRecents: NSWorkspace.LaunchOptions { fatalError() }
}

public extension NSWorkspace.OpenConfiguration {
    public var activates: Bool { get { fatalError() } set { fatalError() } }
    public var addsToRecentItems: Bool { get { fatalError() } set { fatalError() } }
    public var allowsRunningApplicationSubstitution: Bool { get { fatalError() } set { fatalError() } }
    public var appleEvent: NSAppleEventDescriptor? { get { fatalError() } set { fatalError() } }
    public var architecture: cpu_type_t { get { fatalError() } set { fatalError() } }
    public var arguments: [String] { get { fatalError() } set { fatalError() } }
    public var createsNewApplicationInstance: Bool { get { fatalError() } set { fatalError() } }
    public var environment: [String : String] { get { fatalError() } set { fatalError() } }
    public var hides: Bool { get { fatalError() } set { fatalError() } }
    public var hidesOthers: Bool { get { fatalError() } set { fatalError() } }
    public var isForPrinting: Bool { get { fatalError() } set { fatalError() } }
    public var promptsUserIfNeeded: Bool { get { fatalError() } set { fatalError() } }
    public var requiresUniversalLinks: Bool { get { fatalError() } set { fatalError() } }
}

public extension NSWritingDirection {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSWritingDirectionFormatType {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSWritingToolsAllowedInputOptions {
    public static var list: NSWritingToolsAllowedInputOptions { fatalError() }
    public static var plainText: NSWritingToolsAllowedInputOptions { fatalError() }
    public static var richText: NSWritingToolsAllowedInputOptions { fatalError() }
    public static var table: NSWritingToolsAllowedInputOptions { fatalError() }
}

public extension NSWritingToolsBehavior {
    public static func !=(lhs: Self, rhs: Self) -> Bool { fatalError() }
    public func hash(into hasher: inout Hasher) { fatalError() }
    public var hashValue: Int { get { fatalError() } }
    public init?(rawValue: Int) { fatalError() }
}

public extension NSWritingToolsResultOptions {
    public static var list: NSWritingToolsResultOptions { fatalError() }
    public static var plainText: NSWritingToolsResultOptions { fatalError() }
    public static var richText: NSWritingToolsResultOptions { fatalError() }
    public static var table: NSWritingToolsResultOptions { fatalError() }
}

public var NSAlertAlternateReturn: Int { fatalError() }
public var NSAlertDefaultReturn: Int { fatalError() }
public var NSAlertErrorReturn: Int { fatalError() }
public var NSAlertOtherReturn: Int { fatalError() }
public let NSAllRomanInputSourcesLocaleIdentifier: String = { fatalError() }()
public let NSAnimationTriggerOrderIn: String = { fatalError() }()
public let NSAnimationTriggerOrderOut: String = { fatalError() }()
public var NSApp: NSApplication! { fatalError() }
public func NSApplicationMain(_ argc: Int32, _ argv: UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>) -> Int32 {
    _ = (argc, argv)
    let app = NSApplication.sharedApplication()
    // P1.0: wire the app delegate (class name *AppDelegate) and a default main
    // menu when the app has none; NSApplication.run() then registers the app
    // and calls the delegate's applicationDidFinishLaunching.
    // P1.0: storyboard apps keep their main menu + delegate outlet in
    // Main.storyboardc/MainMenu.nib; decode it when present.
    if !app._dwLoadMainMenuNib() {
        _ = _dwWireAppDelegate()
        _dwInstallDefaultMenu()
    }
    app.run()
    return 0
}
public var NSBackTabCharacter: Int { fatalError() }
public var NSBackspaceCharacter: Int { fatalError() }
public var NSBacktabTextMovement: Int { fatalError() }
public var NSBeginFunctionKey: Int { fatalError() }
public var NSBreakFunctionKey: Int { fatalError() }
public var NSCancelButton: Int { fatalError() }
public var NSCancelTextMovement: Int { fatalError() }
public var NSCarriageReturnCharacter: Int { fatalError() }
public var NSClearDisplayFunctionKey: Int { fatalError() }
public var NSClearLineFunctionKey: Int { fatalError() }
public var NSControlGlyph: Int { fatalError() }
public func NSConvertGlyphsToPackedGlyphs(_ glBuf: UnsafeMutablePointer<NSGlyph>, _ count: Int, _ packing: NSMultibyteGlyphPacking, _ packedGlyphs: UnsafeMutablePointer<CChar>) -> Int { fatalError() }
public func NSCopyBits(_ srcGState: Int, _ srcRect: NSRect, _ destPoint: NSPoint) { fatalError() }
public var NSDeleteCharFunctionKey: Int { fatalError() }
public var NSDeleteCharacter: Int { fatalError() }
public var NSDeleteFunctionKey: Int { fatalError() }
public var NSDeleteLineFunctionKey: Int { fatalError() }
public let NSDirectionalEdgeInsetsZero: NSDirectionalEdgeInsets = { fatalError() }()
public func NSDisableScreenUpdates() { fatalError() }
public func NSDottedFrameRect(_ rect: NSRect) { fatalError() }
public var NSDownArrowFunctionKey: Int { fatalError() }
public var NSDownTextMovement: Int { fatalError() }
public func NSDrawBitmap(_ rect: NSRect, _ width: Int, _ height: Int, _ bps: Int, _ spp: Int, _ bpp: Int, _ bpr: Int, _ isPlanar: Bool, _ hasAlpha: Bool, _ colorSpaceName: NSColorSpaceName, _ data: UnsafePointer<UnsafePointer<UInt8>?>) { fatalError() }
public func NSDrawButton(_ rect: NSRect, _ clipRect: NSRect) { fatalError() }
public func NSDrawColorTiledRects(_ boundsRect: NSRect, _ clipRect: NSRect, _ sides: UnsafePointer<NSRectEdge>, _ colors: AutoreleasingUnsafeMutablePointer<NSColor>, _ count: Int) -> NSRect { fatalError() }
public func NSDrawDarkBezel(_ rect: NSRect, _ clipRect: NSRect) { fatalError() }
public func NSDrawGrayBezel(_ rect: NSRect, _ clipRect: NSRect) { fatalError() }
public func NSDrawGroove(_ rect: NSRect, _ clipRect: NSRect) { fatalError() }
public func NSDrawLightBezel(_ rect: NSRect, _ clipRect: NSRect) { fatalError() }
public func NSDrawNinePartImage(_ frame: NSRect, _ topLeftCorner: NSImage?, _ topEdgeFill: NSImage?, _ topRightCorner: NSImage?, _ leftEdgeFill: NSImage?, _ centerFill: NSImage?, _ rightEdgeFill: NSImage?, _ bottomLeftCorner: NSImage?, _ bottomEdgeFill: NSImage?, _ bottomRightCorner: NSImage?, _ op: NSCompositingOperation, _ alphaFraction: CGFloat, _ flipped: Bool) { fatalError() }
public func NSDrawThreePartImage(_ frame: NSRect, _ startCap: NSImage?, _ centerFill: NSImage?, _ endCap: NSImage?, _ vertical: Bool, _ op: NSCompositingOperation, _ alphaFraction: CGFloat, _ flipped: Bool) { fatalError() }
public func NSDrawTiledRects(_ boundsRect: NSRect, _ clipRect: NSRect, _ sides: UnsafePointer<NSRectEdge>, _ grays: UnsafePointer<CGFloat>, _ count: Int) -> NSRect { fatalError() }
public func NSDrawWhiteBezel(_ rect: NSRect, _ clipRect: NSRect) { fatalError() }
public func NSDrawWindowBackground(_ rect: NSRect) { fatalError() }
public func NSEnableScreenUpdates() { fatalError() }
public var NSEndFunctionKey: Int { fatalError() }
public var NSEnterCharacter: Int { fatalError() }
public func NSEraseRect(_ rect: NSRect) { fatalError() }
public var NSExecuteFunctionKey: Int { fatalError() }
public var NSF10FunctionKey: Int { fatalError() }
public var NSF11FunctionKey: Int { fatalError() }
public var NSF12FunctionKey: Int { fatalError() }
public var NSF13FunctionKey: Int { fatalError() }
public var NSF14FunctionKey: Int { fatalError() }
public var NSF15FunctionKey: Int { fatalError() }
public var NSF16FunctionKey: Int { fatalError() }
public var NSF17FunctionKey: Int { fatalError() }
public var NSF18FunctionKey: Int { fatalError() }
public var NSF19FunctionKey: Int { fatalError() }
public var NSF1FunctionKey: Int { fatalError() }
public var NSF20FunctionKey: Int { fatalError() }
public var NSF21FunctionKey: Int { fatalError() }
public var NSF22FunctionKey: Int { fatalError() }
public var NSF23FunctionKey: Int { fatalError() }
public var NSF24FunctionKey: Int { fatalError() }
public var NSF25FunctionKey: Int { fatalError() }
public var NSF26FunctionKey: Int { fatalError() }
public var NSF27FunctionKey: Int { fatalError() }
public var NSF28FunctionKey: Int { fatalError() }
public var NSF29FunctionKey: Int { fatalError() }
public var NSF2FunctionKey: Int { fatalError() }
public var NSF30FunctionKey: Int { fatalError() }
public var NSF31FunctionKey: Int { fatalError() }
public var NSF32FunctionKey: Int { fatalError() }
public var NSF33FunctionKey: Int { fatalError() }
public var NSF34FunctionKey: Int { fatalError() }
public var NSF35FunctionKey: Int { fatalError() }
public var NSF3FunctionKey: Int { fatalError() }
public var NSF4FunctionKey: Int { fatalError() }
public var NSF5FunctionKey: Int { fatalError() }
public var NSF6FunctionKey: Int { fatalError() }
public var NSF7FunctionKey: Int { fatalError() }
public var NSF8FunctionKey: Int { fatalError() }
public var NSF9FunctionKey: Int { fatalError() }
public var NSFileHandlingPanelCancelButton: Int { fatalError() }
public var NSFileHandlingPanelOKButton: Int { fatalError() }
public var NSFindFunctionKey: Int { fatalError() }
public var NSFontBoldTrait: Int { fatalError() }
public var NSFontClarendonSerifsClass: Int { fatalError() }
public var NSFontCondensedTrait: Int { fatalError() }
public var NSFontExpandedTrait: Int { fatalError() }
public var NSFontFamilyClassMask: UInt32 { fatalError() }
public var NSFontFreeformSerifsClass: Int { fatalError() }
public var NSFontItalicTrait: Int { fatalError() }
public var NSFontModernSerifsClass: Int { fatalError() }
public var NSFontMonoSpaceTrait: Int { fatalError() }
public var NSFontOldStyleSerifsClass: Int { fatalError() }
public var NSFontOrnamentalsClass: Int { fatalError() }
public var NSFontPanelAllEffectsModeMask: UInt32 { fatalError() }
public var NSFontPanelAllModesMask: UInt32 { fatalError() }
public var NSFontPanelCollectionModeMask: UInt32 { fatalError() }
public var NSFontPanelDocumentColorEffectModeMask: UInt32 { fatalError() }
public var NSFontPanelFaceModeMask: UInt32 { fatalError() }
public var NSFontPanelShadowEffectModeMask: UInt32 { fatalError() }
public var NSFontPanelSizeModeMask: UInt32 { fatalError() }
public var NSFontPanelStandardModesMask: UInt32 { fatalError() }
public var NSFontPanelStrikethroughEffectModeMask: UInt32 { fatalError() }
public var NSFontPanelTextColorEffectModeMask: UInt32 { fatalError() }
public var NSFontPanelUnderlineEffectModeMask: UInt32 { fatalError() }
public var NSFontSansSerifClass: Int { fatalError() }
public var NSFontScriptsClass: Int { fatalError() }
public var NSFontSlabSerifsClass: Int { fatalError() }
public var NSFontSymbolicClass: Int { fatalError() }
public var NSFontTransitionalSerifsClass: Int { fatalError() }
public var NSFontUIOptimizedTrait: Int { fatalError() }
public var NSFontUnknownClass: Int { fatalError() }
public var NSFontVerticalTrait: Int { fatalError() }
public var NSFormFeedCharacter: Int { fatalError() }
public func NSGetWindowServerMemory(_ context: Int, _ virtualMemory: UnsafeMutablePointer<Int>, _ windowBackingMemory: UnsafeMutablePointer<Int>, _ windowDumpString: AutoreleasingUnsafeMutablePointer<NSString>) -> Int { fatalError() }
public var NSGlyphAttributeBidiLevel: Int { fatalError() }
public var NSGlyphAttributeElastic: Int { fatalError() }
public var NSGlyphAttributeInscribe: Int { fatalError() }
public var NSGlyphAttributeSoft: Int { fatalError() }
public var NSHelpFunctionKey: Int { fatalError() }
public var NSHomeFunctionKey: Int { fatalError() }
public var NSIMAGE_UNAVAILABLE_MACCATALYST: Int32 { fatalError() }
public var NSIllegalTextMovement: Int { fatalError() }
public var NSImageRepMatchesDevice: Int { fatalError() }
public var NSInsertCharFunctionKey: Int { fatalError() }
public var NSInsertFunctionKey: Int { fatalError() }
public var NSInsertLineFunctionKey: Int { fatalError() }
public func NSIsControllerMarker(_ object: Any?) -> Bool { fatalError() }
public var NSLeftArrowFunctionKey: Int { fatalError() }
public var NSLeftTextMovement: Int { fatalError() }
public var NSLineSeparatorCharacter: Int { fatalError() }
public var NSMenuFunctionKey: Int { fatalError() }
public var NSModeSwitchFunctionKey: Int { fatalError() }
public var NSMultipleValuesMarker: AnyObject { fatalError() }
public var NSNewlineCharacter: Int { fatalError() }
public var NSNextFunctionKey: Int { fatalError() }
public var NSNoSelectionMarker: AnyObject { fatalError() }
public var NSNotApplicableMarker: AnyObject { fatalError() }
public var NSNullGlyph: Int { fatalError() }
public var NSOKButton: Int { fatalError() }
public var NSOpenGLPFAAccelerated: Int { fatalError() }
public var NSOpenGLPFAAcceleratedCompute: Int { fatalError() }
public var NSOpenGLPFAAccumSize: Int { fatalError() }
public var NSOpenGLPFAAllRenderers: Int { fatalError() }
public var NSOpenGLPFAAllowOfflineRenderers: Int { fatalError() }
public var NSOpenGLPFAAlphaSize: Int { fatalError() }
public var NSOpenGLPFAAuxBuffers: Int { fatalError() }
public var NSOpenGLPFAAuxDepthStencil: Int { fatalError() }
public var NSOpenGLPFABackingStore: Int { fatalError() }
public var NSOpenGLPFAClosestPolicy: Int { fatalError() }
public var NSOpenGLPFAColorFloat: Int { fatalError() }
public var NSOpenGLPFAColorSize: Int { fatalError() }
public var NSOpenGLPFADepthSize: Int { fatalError() }
public var NSOpenGLPFADoubleBuffer: Int { fatalError() }
public var NSOpenGLPFAMaximumPolicy: Int { fatalError() }
public var NSOpenGLPFAMinimumPolicy: Int { fatalError() }
public var NSOpenGLPFAMultisample: Int { fatalError() }
public var NSOpenGLPFANoRecovery: Int { fatalError() }
public var NSOpenGLPFAOpenGLProfile: Int { fatalError() }
public var NSOpenGLPFARendererID: Int { fatalError() }
public var NSOpenGLPFASampleAlpha: Int { fatalError() }
public var NSOpenGLPFASampleBuffers: Int { fatalError() }
public var NSOpenGLPFASamples: Int { fatalError() }
public var NSOpenGLPFAScreenMask: Int { fatalError() }
public var NSOpenGLPFAStencilSize: Int { fatalError() }
public var NSOpenGLPFAStereo: Int { fatalError() }
public var NSOpenGLPFASupersample: Int { fatalError() }
public var NSOpenGLPFATripleBuffer: Int { fatalError() }
public var NSOpenGLPFAVirtualScreenCount: Int { fatalError() }
public var NSOpenGLProfileVersion3_2Core: Int { fatalError() }
public var NSOpenGLProfileVersion4_1Core: Int { fatalError() }
public var NSOpenGLProfileVersionLegacy: Int { fatalError() }
public var NSOtherTextMovement: Int { fatalError() }
public var NSOutlineViewDropOnItemIndex: Int { fatalError() }
public var NSPageDownFunctionKey: Int { fatalError() }
public var NSPageUpFunctionKey: Int { fatalError() }
public var NSParagraphSeparatorCharacter: Int { fatalError() }
public var NSPauseFunctionKey: Int { fatalError() }
public func NSPerformService(_ itemName: String, _ pboard: NSPasteboard?) -> Bool { fatalError() }
public var NSPrevFunctionKey: Int { fatalError() }
public var NSPrintFunctionKey: Int { fatalError() }
public var NSPrintScreenFunctionKey: Int { fatalError() }
public func NSReadPixel(_ passedPoint: NSPoint) -> NSColor? { fatalError() }
public var NSRedoFunctionKey: Int { fatalError() }
public func NSRegisterServicesProvider(_ provider: Any?, _ name: NSServiceProviderName) { fatalError() }
public func NSReleaseAlertPanel(_ panel: Any!) { fatalError() }
public var NSResetFunctionKey: Int { fatalError() }
public var NSReturnTextMovement: Int { fatalError() }
public var NSRightArrowFunctionKey: Int { fatalError() }
public var NSRightTextMovement: Int { fatalError() }
public var NSRunAbortedResponse: Int { fatalError() }
public var NSRunContinuesResponse: Int { fatalError() }
public var NSRunStoppedResponse: Int { fatalError() }
public var NSScrollLockFunctionKey: Int { fatalError() }
public var NSSelectFunctionKey: Int { fatalError() }
public func NSSetShowsServicesMenuItem(_ itemName: String, _ enabled: Bool) -> Int { fatalError() }
public var NSShowControlGlyphs: Int { fatalError() }
public var NSShowInvisibleGlyphs: Int { fatalError() }
public func NSShowsServicesMenuItem(_ itemName: String) -> Bool { fatalError() }
public var NSStopFunctionKey: Int { fatalError() }
public var NSSysReqFunctionKey: Int { fatalError() }
public var NSSystemFunctionKey: Int { fatalError() }
public var NSTabCharacter: Int { fatalError() }
public var NSTabTextMovement: Int { fatalError() }
public var NSTextWritingDirectionEmbedding: Int { fatalError() }
public var NSTextWritingDirectionOverride: Int { fatalError() }
public let NSTypeIdentifierAddressText: String = { fatalError() }()
public let NSTypeIdentifierDateText: String = { fatalError() }()
public let NSTypeIdentifierPhoneNumberText: String = { fatalError() }()
public let NSTypeIdentifierTransitInformationText: String = { fatalError() }()
public var NSUndoFunctionKey: Int { fatalError() }
public func NSUnregisterServicesProvider(_ name: NSServiceProviderName) { fatalError() }
public var NSUpArrowFunctionKey: Int { fatalError() }
public var NSUpTextMovement: Int { fatalError() }
public func NSUpdateDynamicServices() { fatalError() }
public let NSUserActivityDocumentURLKey: String = { fatalError() }()
public var NSUserFunctionKey: Int { fatalError() }
public var NSWantsBidiLevels: Int { fatalError() }
public var NSWindowSharingErrorMaximum: Int { fatalError() }
public var NSWindowSharingErrorMinimum: Int { fatalError() }
public var NSWindowSharingRequestAlreadyRequested: Int { fatalError() }
public var NSWindowSharingRequestNoEligibleSession: Int { fatalError() }
public var NSWindowSharingRequestUnspecifiedError: Int { fatalError() }
public var NSWorkspaceAuthorizationInvalidError: Int { fatalError() }
public var NSWorkspaceErrorMaximum: Int { fatalError() }
public var NSWorkspaceErrorMinimum: Int { fatalError() }
public var NS_USER_ACTIVITY_SUPPORTED: Int32 { fatalError() }
// UNPARSED top: @freestanding(declaration) macro Preview(_ name: String? = nil, traits: PreviewTrait<Preview.ViewTraits>..., @PreviewMacroBodyBuilder<NSViewController> body: @escaping () -> NSViewController)


// ---- P2.1: NSImage side table (no stored properties on NSImage: its layout
// is fixed for prebuilt binaries such as tests/ui/p9.swift.macho) ------------
nonisolated(unsafe) private var _dwNSImageReps: [ObjectIdentifier: [NSImageRep]] = [:]
nonisolated(unsafe) private var _dwNSImageTemplate: [ObjectIdentifier: Bool] = [:]
nonisolated(unsafe) private var _dwNSImageFocus: [ObjectIdentifier: (CGContext, NSGraphicsContext?)] = [:]
nonisolated(unsafe) var _dwNSImageNames: [ObjectIdentifier: String] = [:]
func _dwNSImageName(_ img: NSImage) -> String? { return _dwNSImageNames[ObjectIdentifier(img)] }

func _nsImgReps(_ img: NSImage) -> [NSImageRep] { return _dwNSImageReps[ObjectIdentifier(img)] ?? [] }
func _nsImgSetReps(_ img: NSImage, _ r: [NSImageRep]) { _dwNSImageReps[ObjectIdentifier(img)] = r }

// ---- P3.6: NSImage cgImage accessor for C/ObjC clients (WebKit snapshot) ----
@_cdecl("_dwNSImageGetCGImage")
public func _dwNSImageGetCGImage(_ img: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? {
    guard let p = img else { return nil }
    let image = Unmanaged<NSImage>.fromOpaque(p).takeUnretainedValue()
    guard let cg = image.cgImage else { return nil }
    return Unmanaged.passUnretained(cg).toOpaque()
}
