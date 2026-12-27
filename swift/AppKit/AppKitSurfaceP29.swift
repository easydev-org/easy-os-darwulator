// P27.10w: AppKit Apple-ABI surface stubs (remaining missing members).

import Foundation
import CoreGraphics
import QuartzCore
import ObjectiveC
import CoreTransferable

public extension NSATSTypesetter {
    func getGlyphs(in glyphsRange: NSRange, glyphs glyphBuffer: UnsafeMutablePointer<NSGlyph>!, characterIndexes charIndexBuffer: UnsafeMutablePointer<Int>!, glyphInscriptions inscribeBuffer: UnsafeMutablePointer<NSGlyphInscription>!, elasticBits elasticBuffer: UnsafeMutablePointer<ObjCBool>!) -> Int { fatalError() }
}
public extension NSATSTypesetter {
    func getLineFragmentRect(_ lineFragmentRect: UnsafeMutablePointer<NSRect>, usedRect lineFragmentUsedRect: UnsafeMutablePointer<NSRect>, forParagraphSeparatorGlyphRange paragraphSeparatorGlyphRange: NSRange, atProposedOrigin lineOrigin: NSPoint) { fatalError() }
}
public extension NSATSTypesetter {
    func layoutParagraph(at lineFragmentOrigin: UnsafeMutablePointer<NSPoint>) -> Int { fatalError() }
}
public extension NSATSTypesetter {
    func willSetLineFragmentRect(_ lineRect: UnsafeMutablePointer<NSRect>, forGlyphRange glyphRange: NSRange, usedRect: UnsafeMutablePointer<NSRect>, baselineOffset: UnsafeMutablePointer<CGFloat>) { fatalError() }
}
public extension NSAccessibility {
    static var ErrorCodeExceptionInfo: String { fatalError() }
}
public extension NSAccessibility.Role {
    static var busyIndicator: NSAccessibility.Role { fatalError() }
}
public extension NSAccessibility.Role {
    static var cell: NSAccessibility.Role { fatalError() }
}
public extension NSAccessibility.Role {
    static var disclosureTriangle: NSAccessibility.Role { fatalError() }
}
public extension NSAccessibility.Role {
    static var levelIndicator: NSAccessibility.Role { fatalError() }
}
public extension NSAccessibility.Role {
    static var menuBarItem: NSAccessibility.Role { fatalError() }
}
public extension NSAccessibility {
    static func post(element: Any, notification: NSAccessibility.Notification) { fatalError() }
}
public extension NSAccessibility {
    static func post(element: Any, notification: NSAccessibility.Notification, userInfo: [NSAccessibility.NotificationUserInfoKey : Any]?) { fatalError() }
}
public extension NSAccessibility {
    static func raiseBadArgumentException(_ element: Any!, _ attribute: NSAccessibility.Attribute!, _ value: Any!) { fatalError() }
}
public extension NSAccessibility {
    static func screenPoint(fromView parentView: NSView, point: NSPoint) -> NSPoint { fatalError() }
}
public extension NSAccessibility {
    static func screenRect(fromView parentView: NSView, rect frame: NSRect) -> NSRect { fatalError() }
}
public extension NSAccessibility {
    static func setMayContainProtectedContent(_ flag: Bool) -> Bool { fatalError() }
}
public extension NSAccessibility {
    static func unignoredAncestor(of element: Any) -> Any? { fatalError() }
}
public extension NSAccessibility {
    static func unignoredChildren(from originalChildren: [Any]) -> [Any] { fatalError() }
}
public extension NSAccessibility {
    static func unignoredChildrenForOnlyChild(from originalChild: Any) -> [Any] { fatalError() }
}
public extension NSAccessibility {
    static func unignoredDescendant(of element: Any) -> Any? { fatalError() }
}
public extension NSApplication {
    func toggleTouchBarCustomizationPalette(_ sender: Any?) { fatalError() }
}
public extension NSApplication {
    func tryToPerform(_ action: Selector, with object: Any?) -> Bool { fatalError() }
}
public extension NSArrayController {
    func add(contentsOf objects: [Any]) { fatalError() }
}
public extension NSArrayController {
    func remove(atArrangedObjectIndex index: Int) { fatalError() }
}
public extension NSArrayController {
    func remove(atArrangedObjectIndexes indexes: IndexSet) { fatalError() }
}
public extension NSArrayController {
    func remove(contentsOf objects: [Any]) { fatalError() }
}
public extension NSArrayController {
    func selectNext(_ sender: Any?) { fatalError() }
}
public extension NSArrayController {
    func selectPrevious(_ sender: Any?) { fatalError() }
}
public extension NSBitmapImageRep {
    var cgImage: CGImage? { fatalError() }
}
public extension NSBitmapImageRep {
    class func imageReps(with data: Data) -> [NSImageRep] { fatalError() }
}
public extension NSBrowser {
    func frame(ofColumn column: Int) -> NSRect { fatalError() }
}
public extension NSBrowser {
    func frame(ofInsideOfColumn column: Int) -> NSRect { fatalError() }
}
public extension NSBrowser {
    func frame(ofRow row: Int, inColumn column: Int) -> NSRect { fatalError() }
}
public extension NSBrowser {
    func selectedCell() -> Any? { fatalError() }
}
public extension NSBrowser {
    func selectedCell(inColumn column: Int) -> Any? { fatalError() }
}
public extension NSBrowser {
    func sendAction() -> Bool { fatalError() }
}
public extension NSBrowserCell {
    func highlightColor(in controlView: NSView) -> NSColor? { fatalError() }
}
public extension NSCell {
    var controlView: NSView? { get { fatalError() } set { fatalError() } }
}
public extension NSClipView {
    func scroll(to newOrigin: NSPoint) { fatalError() }
}
public extension NSCollectionView {
    func deselectAll(_ sender: Any?) { fatalError() }
}
public extension NSCollectionView {
    func selectAll(_ sender: Any?) { fatalError() }
}
public extension NSCollectionView {
    func toggleSectionCollapse(_ sender: Any) { fatalError() }
}
public extension NSComboBox {
    var dataSource: (any NSComboBoxDataSource)? { get { fatalError() } set { fatalError() } }
}
public extension NSComboBoxCell {
    var dataSource: (any NSComboBoxCellDataSource)? { get { fatalError() } set { fatalError() } }
}
public extension NSControl {
    func draw(withExpansionFrame contentFrame: NSRect, in view: NSView) { fatalError() }
}
public extension NSControl {
    func invalidateIntrinsicContentSize(for cell: NSCell) { fatalError() }
}
public extension NSControl {
    func setNeedsDisplay() { fatalError() }
}
public extension NSCursor {
    class var disappearingItem: NSCursor { fatalError() }
}
public extension NSCursor {
    class var operationNotAllowed: NSCursor { fatalError() }
}
public extension NSDictionaryController {
    func newObject() -> NSDictionaryControllerKeyValuePair { fatalError() }
}
public extension NSDocument {
    func browseVersions(_ sender: Any?) { fatalError() }
}
public extension NSDocument {
    func moveToUbiquityContainer(_ sender: Any?) { fatalError() }
}
public extension NSDocument {
    func printDocument(_ sender: Any?) { fatalError() }
}
public extension NSDocument {
    func rename(_ sender: Any?) { fatalError() }
}
public extension NSDocument {
    func revertToSaved(_ sender: Any?) { fatalError() }
}
public extension NSDocument {
    func runPageLayout(_ sender: Any?) { fatalError() }
}
public extension NSDocument {
    func saveAs(_ sender: Any?) { fatalError() }
}
public extension NSDocument {
    func saveTo(_ sender: Any?) { fatalError() }
}
public extension NSDocument {
    func saveToPDF(_ sender: Any?) { fatalError() }
}
public extension NSDocumentController {
    func saveAllDocuments(_ sender: Any?) { fatalError() }
}
public extension NSDrawer {
    var delegate: (any NSDrawerDelegate)? { get { fatalError() } set { fatalError() } }
}
public extension NSDrawer {
    var parentWindow: NSWindow? { get { fatalError() } set { fatalError() } }
}
public extension NSFontManager {
    var delegate: AnyObject? { get { fatalError() } set { fatalError() } }
}
public extension NSForm {
    func cell(at index: Int) -> Any! { fatalError() }
}
public extension NSForm {
    func drawCell(at index: Int) { fatalError() }
}
public extension NSForm {
    func selectText(at index: Int) { fatalError() }
}
public extension NSLayoutConstraint.Priority {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension NSLayoutConstraint.Priority {
    static func < (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension NSLayoutConstraint.Priority {
    static func <= (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension NSLayoutConstraint.Priority {
    static func > (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension NSLayoutConstraint.Priority {
    static func >= (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension NSLayoutConstraint.Priority {
    static var dragThatCanResizeWindow: NSLayoutConstraint.Priority { fatalError() }
}
public extension NSLayoutConstraint.Priority {
    static var dragThatCannotResizeWindow: NSLayoutConstraint.Priority { fatalError() }
}
public extension NSLayoutConstraint.Priority {
    static var fittingSizeCompression: NSLayoutConstraint.Priority { fatalError() }
}
public extension NSLayoutConstraint.Priority {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension NSLayoutConstraint.Priority {
    var hashValue: Int { fatalError() }
}
public extension NSLayoutConstraint.Priority {
    static var windowSizeStayPut: NSLayoutConstraint.Priority { fatalError() }
}
public extension NSLayoutManager {
    var firstTextView: NSTextView? { fatalError() }
}
public extension NSLayoutManager {
    var textViewForBeginningOfSelection: NSTextView? { fatalError() }
}
public extension NSMatrix {
    func cell(atRow row: Int, column col: Int) -> NSCell? { fatalError() }
}
public extension NSMatrix {
    var cellClass: AnyClass { get { fatalError() } set { fatalError() } }
}
public extension NSMatrix {
    func drawCell(atRow row: Int, column col: Int) { fatalError() }
}
public extension NSMatrix {
    func selectCell(atRow row: Int, column col: Int) { fatalError() }
}
public extension NSMatrix {
    func sendAction() -> Bool { fatalError() }
}
public extension NSMatrix {
    func sendAction(_ selector: Selector, to object: Any, forAllCells flag: Bool) { fatalError() }
}
public extension NSMatrix {
    func setToolTip(_ toolTipString: String?, for cell: NSCell) { fatalError() }
}
public extension NSMatrix {
    func toolTip(for cell: NSCell) -> String? { fatalError() }
}
public extension NSMediaLibraryBrowserController {
    func togglePanel(_ sender: Any?) { fatalError() }
}
public extension NSMenu {
    var supermenu: NSMenu? { get { fatalError() } set { fatalError() } }
}
public extension NSMenuItem {
    var menu: NSMenu? { get { fatalError() } set { fatalError() } }
}
public extension NSMenuItem {
    var parent: NSMenuItem? { fatalError() }
}
public extension NSMenuItemCell {
    func drawImage(withFrame cellFrame: NSRect, in controlView: NSView) { fatalError() }
}
public extension NSMenuItemCell {
    func drawTitle(withFrame cellFrame: NSRect, in controlView: NSView) { fatalError() }
}
public extension NSObjectController {
    func add(_ sender: Any?) { fatalError() }
}
public extension NSObjectController {
    func remove(_ sender: Any?) { fatalError() }
}
public extension NSOutlineView {
    var outlineTableColumn: NSTableColumn? { get { fatalError() } set { fatalError() } }
}
public extension NSPageController {
    func navigateBack(_ sender: Any?) { fatalError() }
}
public extension NSPageController {
    func takeSelectedIndexFrom(_ sender: Any?) { fatalError() }
}
public extension NSPasteboard.PasteboardType {
    static var fileContents: NSPasteboard.PasteboardType { fatalError() }
}
public extension NSPasteboard.PasteboardType {
    static func fileContentsType(forPathExtension fileType: String) -> NSPasteboard.PasteboardType! { fatalError() }
}
public extension NSPasteboard.PasteboardType {
    static func fileNameType(forPathExtension fileType: String) -> NSPasteboard.PasteboardType! { fatalError() }
}
public extension NSPasteboard.PasteboardType {
    static var filePromise: NSPasteboard.PasteboardType { fatalError() }
}
public extension NSPasteboard.PasteboardType {
    static var font: NSPasteboard.PasteboardType { fatalError() }
}
public extension NSPasteboard.PasteboardType {
    static var inkText: NSPasteboard.PasteboardType { fatalError() }
}
public extension NSPasteboard.PasteboardType {
    static var pdf: NSPasteboard.PasteboardType { fatalError() }
}
public extension NSPasteboard.PasteboardType {
    static var postScript: NSPasteboard.PasteboardType { fatalError() }
}
public extension NSPasteboard.PasteboardType {
    var representedPathExtension: String? { fatalError() }
}
public extension NSPasteboard.PasteboardType {
    static func representedPathExtensions(from pboardTypes: [NSPasteboard.PasteboardType]) -> [String]? { fatalError() }
}
public extension NSPasteboard.PasteboardType {
    static var rtfd: NSPasteboard.PasteboardType { fatalError() }
}
public extension NSPasteboard.PasteboardType {
    static var ruler: NSPasteboard.PasteboardType { fatalError() }
}
public extension NSPasteboard.PasteboardType {
    static var sound: NSPasteboard.PasteboardType { fatalError() }
}
public extension NSPasteboard.PasteboardType {
    static var tabularText: NSPasteboard.PasteboardType { fatalError() }
}
public extension NSPasteboard.PasteboardType {
    static var textFinderOptions: NSPasteboard.PasteboardType { fatalError() }
}
public extension NSPasteboard.PasteboardType {
    static var vCard: NSPasteboard.PasteboardType { fatalError() }
}
public extension NSPopUpButton {
    func select(_ item: NSMenuItem?) { fatalError() }
}
public extension NSPopUpButtonCell {
    func performClick(withFrame frame: NSRect, in controlView: NSView) { fatalError() }
}
public extension NSPopUpButtonCell {
    func select(_ item: NSMenuItem?) { fatalError() }
}
public extension NSPopover {
    func performClose(_ sender: Any?) { fatalError() }
}
public extension NSResponder {
    func newWindowForTab(_ sender: Any?) { fatalError() }
}
public extension NSScrollView {
    func magnify(toFit rect: NSRect) { fatalError() }
}
public extension NSSegmentedCell {
    func image(forSegment segment: Int) -> NSImage? { fatalError() }
}
public extension NSSegmentedCell {
    func interiorBackgroundStyle(forSegment segment: Int) -> NSView.BackgroundStyle { fatalError() }
}
public extension NSSegmentedCell {
    func isEnabled(forSegment segment: Int) -> Bool { fatalError() }
}
public extension NSSegmentedCell {
    func menu(forSegment segment: Int) -> NSMenu? { fatalError() }
}
public extension NSSegmentedControl {
    func alignment(forSegment segment: Int) -> NSTextAlignment { fatalError() }
}
public extension NSSegmentedControl {
    func isEnabled(forSegment segment: Int) -> Bool { fatalError() }
}
public extension NSSegmentedControl {
    func menu(forSegment segment: Int) -> NSMenu? { fatalError() }
}
public extension NSSegmentedControl {
    func setAlignment(_ alignment: NSTextAlignment, forSegment segment: Int) { fatalError() }
}
public extension NSSegmentedControl {
    func setEnabled(_ enabled: Bool, forSegment segment: Int) { fatalError() }
}
public extension NSSegmentedControl {
    func setToolTip(_ toolTip: String?, forSegment segment: Int) { fatalError() }
}
public extension NSSegmentedControl {
    func toolTip(forSegment segment: Int) -> String? { fatalError() }
}
public extension NSSplitViewController {
    func toggleInspector(_ sender: Any?) { fatalError() }
}
public extension NSSplitViewController {
    func toggleSidebar(_ sender: Any?) { fatalError() }
}
public extension NSSuggestionItem {
    var hashValue: Int { fatalError() }
}
public extension NSSuggestionItemResponse {
    var hashValue: Int { fatalError() }
}
public extension NSSuggestionItemSection {
    var hashValue: Int { fatalError() }
}
public extension NSText {
    var delegate: (any NSTextDelegate)? { get { fatalError() } set { fatalError() } }
}
public extension NSTextAttachmentCellProtocol {
    var attachment: NSTextAttachment? { get { fatalError() } set { fatalError() } }
}
public extension NSTextContainer {
    var layoutManager: NSLayoutManager? { get { fatalError() } set { fatalError() } }
}
public extension NSTextFinder {
    var client: (any NSTextFinderClient)? { get { fatalError() } set { fatalError() } }
}
public extension NSTextFinder {
    var findBarContainer: (any NSTextFinderBarContainer)? { get { fatalError() } set { fatalError() } }
}
public extension NSTextTable {
    func boundsRect(for block: NSTextTableBlock, contentRect: NSRect, in rect: NSRect, textContainer: NSTextContainer, characterRange charRange: NSRange) -> NSRect { fatalError() }
}
public extension NSTextTable {
    func drawBackground(for block: NSTextTableBlock, withFrame frameRect: NSRect, in controlView: NSView, characterRange charRange: NSRange, layoutManager: NSLayoutManager) { fatalError() }
}
public extension NSTextView {
    func highlight(_ sender: Any?) { fatalError() }
}
public extension NSTextView {
    var layoutManager: NSLayoutManager? { fatalError() }
}
public extension NSTextView {
    func orderFrontSharingServicePicker(_ sender: Any?) { fatalError() }
}
public extension NSTextView {
    func setNeedsDisplay(_ rect: NSRect, avoidAdditionalLayout flag: Bool) { fatalError() }
}
public extension NSTextView {
    var textContainer: NSTextContainer? { get { fatalError() } set { fatalError() } }
}
public extension NSTextView {
    var textStorage: NSTextStorage? { fatalError() }
}
public extension NSTextView {
    func toggleAutomaticTextCompletion(_ sender: Any?) { fatalError() }
}
public extension NSTextView {
    func toggleQuickLookPreviewPanel(_ sender: Any?) { fatalError() }
}
public extension NSTreeController {
    func addChild(_ sender: Any?) { fatalError() }
}
public extension NSTreeController {
    func insertChild(_ sender: Any?) { fatalError() }
}
public extension NSTreeController {
    func removeObject(atArrangedObjectIndexPath indexPath: IndexPath) { fatalError() }
}
public extension NSTypesetter {
    var attributedString: NSAttributedString? { get { fatalError() } set { fatalError() } }
}
public extension NSTypesetter {
    var currentTextContainer: NSTextContainer? { fatalError() }
}
public extension NSTypesetter {
    var layoutManager: NSLayoutManager? { fatalError() }
}
public extension NSTypesetter {
    var textContainers: NSArray? { fatalError() }
}
public extension NSUserDefaultsController {
    func revert(_ sender: Any?) { fatalError() }
}
public extension NSUserDefaultsController {
    func revertToInitialValues(_ sender: Any?) { fatalError() }
}
public extension NSUserDefaultsController {
    func save(_ sender: Any?) { fatalError() }
}
public extension NSView {
    var nextValidKeyView: NSView? { fatalError() }
}
public extension NSView {
    var opaqueAncestor: NSView? { fatalError() }
}
public extension NSView {
    var previousValidKeyView: NSView? { fatalError() }
}
public extension NSView {
    func rotate(byDegrees angle: CGFloat) { fatalError() }
}
public extension NSViewController {
    var presentingViewController: NSViewController? { fatalError() }
}
public extension NSWindow {
    func mergeAllWindows(_ sender: Any?) { fatalError() }
}
public extension NSWindow {
    func moveTabToNewWindow(_ sender: Any?) { fatalError() }
}
public extension NSWindow {
    func selectNextTab(_ sender: Any?) { fatalError() }
}
public extension NSWindow {
    func selectPreviousTab(_ sender: Any?) { fatalError() }
}
public extension NSWindow {
    func toggleTabBar(_ sender: Any?) { fatalError() }
}
public extension NSWindow {
    func toggleTabOverview(_ sender: Any?) { fatalError() }
}
public extension NSWindow {
    func tryToPerform(_ action: Selector, with object: Any?) -> Bool { fatalError() }
}
public extension NSWindowController {
    func dismissController(_ sender: Any?) { fatalError() }
}
