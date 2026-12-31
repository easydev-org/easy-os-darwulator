// P27.17: AppKit remaining Apple-ABI members (functions/properties).

import Foundation
import CoreGraphics
import QuartzCore
import ObjectiveC
import CoreTransferable

public extension NSAccessibility.Role {
    static func description(for element: Any) -> String? { fatalError() }
}
public extension NSAccessibility.Role {
    func description(with subrole: NSAccessibility.Subrole?) -> String? { fatalError() }
}
public extension NSArrayController {
    func insert(_ sender: Any?) { fatalError() }
}
public extension NSDocument {
    func duplicate(_ sender: Any?) { fatalError() }
}
public extension NSDocument {
    func lock(_ sender: Any?) { fatalError() }
}
public extension NSDocument {
    func move(_ sender: Any?) { fatalError() }
}
public extension NSDocument {
    func save(_ sender: Any?) { fatalError() }
}
public extension NSDocument {
    func unlock(_ sender: Any?) { fatalError() }
}
public extension NSDocumentController {
    func documentClass(forType typeName: String) -> AnyClass? { fatalError() }
}
public extension NSEvent {
    func characters(byApplyingModifiers modifiers: NSEvent.ModifierFlags) -> String? { fatalError() }
}
public extension NSFont {
    class func systemFont(ofSize fontSize: CGFloat, weight: NSFont.Weight) -> NSFont { fatalError() }
}
public extension NSFont {
    class func systemFont(ofSize fontSize: CGFloat, weight: NSFont.Weight, width: NSFont.Width) -> NSFont { fatalError() }
}
public extension NSFont {
    class func systemFontSize(for controlSize: NSControl.ControlSize) -> CGFloat { fatalError() }
}
public extension NSImage {
    func cgImage(forProposedRect proposedDestRect: UnsafeMutablePointer<NSRect>?, context referenceContext: NSGraphicsContext?, hints: [NSImageRep.HintKey : Any]?) -> CGImage? { return cgImage }
}
public extension NSMatrix {
    func cell(withTag tag: Int) -> NSCell? { fatalError() }
}
public extension NSMatrix {
    func selectCell(withTag tag: Int) -> Bool { fatalError() }
}
public extension NSObjectController {
    func fetch(_ sender: Any?) { fatalError() }
}
public extension NSPageController {
    func navigateForward(_ sender: Any?) { fatalError() }
}
public extension NSPasteboard {
    class func types(filterableTo type: NSPasteboard.PasteboardType) -> [NSPasteboard.PasteboardType] { fatalError() }
}
public extension NSSegmentedCell {
    func tag(forSegment segment: Int) -> Int { fatalError() }
}
public extension NSSegmentedControl {
    func setTag(_ tag: Int, forSegment segment: Int) { fatalError() }
}
public extension NSSegmentedControl {
    func tag(forSegment segment: Int) -> Int { fatalError() }
}
public extension NSSplitViewController {
    func splitView(_ splitView: NSSplitView, additionalEffectiveRectOfDividerAt dividerIndex: Int) -> NSRect { fatalError() }
}
public extension NSSplitViewController {
    func splitView(_ splitView: NSSplitView, canCollapseSubview subview: NSView) -> Bool { fatalError() }
}
public extension NSSplitViewController {
    func splitView(_ splitView: NSSplitView, effectiveRect proposedEffectiveRect: NSRect, forDrawnRect drawnRect: NSRect, ofDividerAt dividerIndex: Int) -> NSRect { fatalError() }
}
public extension NSSplitViewController {
    func splitView(_ splitView: NSSplitView, shouldCollapseSubview subview: NSView, forDoubleClickOnDividerAt dividerIndex: Int) -> Bool { fatalError() }
}
public extension NSSplitViewController {
    func splitView(_ splitView: NSSplitView, shouldHideDividerAt dividerIndex: Int) -> Bool { fatalError() }
}
public extension NSTableView {
    func reloadData(forRowIndexes rowIndexes: IndexSet, columnIndexes: IndexSet) { fatalError() }
}
public extension NSTableView {
    func row(at point: NSPoint) -> Int { fatalError() }
}
public extension NSTreeController {
    func insert(_ sender: Any?) { fatalError() }
}
public extension NSView {
    func contentCompressionResistancePriority(for orientation: NSLayoutConstraint.Orientation) -> NSLayoutConstraint.Priority { fatalError() }
}
public extension NSView {
    func contentHuggingPriority(for orientation: NSLayoutConstraint.Orientation) -> NSLayoutConstraint.Priority { fatalError() }
}
public extension NSView {
    func frame(forAlignmentRect alignmentRect: NSRect) -> NSRect { fatalError() }
}
public extension NSWindow {
    class func windowNumber(at point: NSPoint, belowWindowWithWindowNumber windowNumber: Int) -> Int { fatalError() }
}
