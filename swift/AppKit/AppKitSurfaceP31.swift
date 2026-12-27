// P27.10z: AppKit Apple-ABI convenience initializers (remaining missing inits).

import Foundation
import CoreGraphics
import QuartzCore
import ObjectiveC
import CoreTransferable

public extension NSBitmapImageRep {
    public convenience init(CGImage cgImage: CGImage) { fatalError() }
}
public extension NSBitmapImageRep {
    public convenience init(CIImage ciImage: CIImage) { fatalError() }
}
public extension NSBitmapImageRep {
    public convenience init?(bitmapDataPlanes planes: UnsafeMutablePointer<UnsafeMutablePointer<UInt8>?>?, pixelsWide width: Int, pixelsHigh height: Int, bitsPerSample bps: Int, samplesPerPixel spp: Int, hasAlpha alpha: Bool, isPlanar: Bool, colorSpaceName: NSColorSpaceName, bitmapFormat: NSBitmapImageRep.Format, bytesPerRow rBytes: Int, bitsPerPixel pBits: Int) { fatalError() }
}
public extension NSBitmapImageRep {
    public convenience init(cgImage: CGImage) { fatalError() }
}
public extension NSBitmapImageRep {
    public convenience init(ciImage: CIImage) { fatalError() }
}
public extension NSBitmapImageRep {
    public convenience init?(focusedViewRect rect: NSRect) { fatalError() }
}
public extension NSBitmapImageRep {
    public convenience init(forIncrementalLoad: ()) { fatalError() }
}
public extension NSButton {
    public convenience init(checkboxWithTitle title: String, target: Any?, action: Selector?) { fatalError() }
}
public extension NSButton {
    public convenience init(image: NSImage, target: Any?, action: Selector?) { fatalError() }
}
public extension NSButton {
    public convenience init(radioButtonWithTitle title: String, target: Any?, action: Selector?) { fatalError() }
}
public extension NSButton {
    public convenience init(title: String, image: NSImage, target: Any?, action: Selector?) { fatalError() }
}
public extension NSButton {
    public convenience init(title: String, target: Any?, action: Selector?) { fatalError() }
}
public extension NSButtonTouchBarItem {
    public convenience init(identifier: NSTouchBarItem.Identifier, image: NSImage, target: Any?, action: Selector?) { fatalError() }
}
public extension NSButtonTouchBarItem {
    public convenience init(identifier: NSTouchBarItem.Identifier, title: String, image: NSImage, target: Any?, action: Selector?) { fatalError() }
}
public extension NSButtonTouchBarItem {
    public convenience init(identifier: NSTouchBarItem.Identifier, title: String, target: Any?, action: Selector?) { fatalError() }
}
public extension NSCIImageRep {
    public convenience init(CIImage image: CIImage) { fatalError() }
}
public extension NSCIImageRep {
    public convenience init(ciImage image: CIImage) { fatalError() }
}
public extension NSColorWell {
    public convenience init(style: NSColorWell.Style) { fatalError() }
}
public extension NSComboButton {
    public convenience init(image: NSImage, menu: NSMenu?, target: Any?, action: Selector?) { fatalError() }
}
public extension NSComboButton {
    public convenience init(title: String, image: NSImage, menu: NSMenu?, target: Any?, action: Selector?) { fatalError() }
}
public extension NSComboButton {
    public convenience init(title: String, menu: NSMenu?, target: Any?, action: Selector?) { fatalError() }
}
public extension NSCustomImageRep {
    public convenience init(draw selector: Selector, delegate: Any) { fatalError() }
}
public extension NSCustomImageRep {
    public convenience init(drawSelector selector: Selector, delegate: Any) { fatalError() }
}
public extension NSCustomImageRep {
    public convenience init(size: NSSize, flipped drawingHandlerShouldBeCalledWithFlippedContext: Bool, drawingHandler: @escaping (NSRect) -> Bool) { fatalError() }
}
public extension NSDrawer {
    public convenience init(contentSize: NSSize, preferredEdge edge: NSRectEdge) { fatalError() }
}
public extension NSEPSImageRep {
    public convenience init?(data epsData: Data) { fatalError() }
}
public extension NSGridView {
    public convenience init(numberOfColumns columnCount: Int, rows rowCount: Int) { fatalError() }
}
public extension NSGridView {
    public convenience init(views rows: [[NSView]]) { fatalError() }
}
public extension NSGroupTouchBarItem {
    public convenience init(alertStyleWithIdentifier identifier: NSTouchBarItem.Identifier) { fatalError() }
}
public extension NSGroupTouchBarItem {
    public convenience init(identifier: NSTouchBarItem.Identifier, items: [NSTouchBarItem]) { fatalError() }
}
public extension NSGroupTouchBarItem {
    public convenience init(identifier: NSTouchBarItem.Identifier, items: [NSTouchBarItem], allowedCompressionOptions: NSUserInterfaceCompressionOptions) { fatalError() }
}
public extension NSImageRep {
    public convenience init?(contentsOf url: URL) { fatalError() }
}
public extension NSImageRep {
    public convenience init?(contentsOfFile filename: String) { fatalError() }
}
public extension NSImageRep {
    public convenience init?(contentsOfURL url: URL) { fatalError() }
}
public extension NSImageRep {
    public convenience init?(pasteboard: NSPasteboard) { fatalError() }
}
public extension NSImageView {
    public convenience init(image: NSImage) { fatalError() }
}
public extension NSPDFImageRep {
    public convenience init?(data pdfData: Data) { fatalError() }
}
public extension NSPICTImageRep {
    public convenience init?(data pictData: Data) { fatalError() }
}
public extension NSPickerTouchBarItem {
    public convenience init(identifier: NSTouchBarItem.Identifier, images: [NSImage], selectionMode: NSPickerTouchBarItem.SelectionMode, target: Any?, action: Selector?) { fatalError() }
}
public extension NSPickerTouchBarItem {
    public convenience init(identifier: NSTouchBarItem.Identifier, labels: [String], selectionMode: NSPickerTouchBarItem.SelectionMode, target: Any?, action: Selector?) { fatalError() }
}
public extension NSPopUpButton {
    public convenience init(image: NSImage, pullDownMenu: NSMenu) { fatalError() }
}
public extension NSPopUpButton {
    public convenience init(popUpMenu: NSMenu, target: AnyObject?, action: Selector?) { fatalError() }
}
public extension NSPopUpButton {
    public convenience init(title: String, image: NSImage? = nil, pullDownMenu: NSMenu) { fatalError() }
}
public extension NSRulerView {
    public convenience init(scrollView: NSScrollView?, orientation: NSRulerView.Orientation) { fatalError() }
}
public extension NSSegmentedControl {
    public convenience init(images: [NSImage], trackingMode: NSSegmentedControl.SwitchTracking, target: Any?, action: Selector?) { fatalError() }
}
public extension NSSegmentedControl {
    public convenience init(labels: [String], trackingMode: NSSegmentedControl.SwitchTracking, target: Any?, action: Selector?) { fatalError() }
}
public extension NSSlider {
    public convenience init(target: Any?, action: Selector?) { fatalError() }
}
public extension NSSlider {
    public convenience init(value: Double, minValue: Double, maxValue: Double, target: Any?, action: Selector?) { fatalError() }
}
public extension NSStepperTouchBarItem {
    public convenience init(identifier: NSTouchBarItem.Identifier, drawingHandler: @escaping (NSRect, Double) -> Void) { fatalError() }
}
public extension NSStepperTouchBarItem {
    public convenience init(identifier: NSTouchBarItem.Identifier, formatter: Formatter) { fatalError() }
}
public extension NSTextField {
    public convenience init(labelWithAttributedString attributedStringValue: NSAttributedString) { fatalError() }
}
public extension NSTextField {
    public convenience init(labelWithString stringValue: String) { fatalError() }
}
public extension NSTextField {
    public convenience init(string stringValue: String) { fatalError() }
}
public extension NSTextField {
    public convenience init(wrappingLabelWithString stringValue: String) { fatalError() }
}
public extension NSTextView {
    public convenience init(usingTextLayoutManager: Bool) { fatalError() }
}
public extension NSToolbarItemGroup {
    public convenience init(itemIdentifier: NSToolbarItem.Identifier, images: [NSImage], selectionMode: NSToolbarItemGroup.SelectionMode, labels: [String]?, target: Any?, action: Selector?) { fatalError() }
}
public extension NSToolbarItemGroup {
    public convenience init(itemIdentifier: NSToolbarItem.Identifier, titles: [String], selectionMode: NSToolbarItemGroup.SelectionMode, labels: [String]?, target: Any?, action: Selector?) { fatalError() }
}
public extension NSTrackingSeparatorToolbarItem {
    public convenience init(identifier: NSToolbarItem.Identifier, splitView: NSSplitView, dividerIndex: Int) { fatalError() }
}
public extension NSWindow {
    public convenience init(contentRect: NSRect, styleMask style: NSWindow.StyleMask, backing backingStoreType: NSWindow.BackingStoreType, defer flag: Bool, screen: NSScreen?) { fatalError() }
}
public extension NSWindow {
    public convenience init(contentViewController: NSViewController) { fatalError() }
}
public extension NSWindow {
    public convenience init?(windowRef: UnsafeMutableRawPointer) { fatalError() }
}
public extension NSWindowController {
    public convenience init(windowNibName: NSNib.Name, owner: Any) { fatalError() }
}
public extension NSWindowController {
    public convenience init(windowNibPath: String, owner: Any) { fatalError() }
}
