// P27.6: AppKit Apple-ABI surface client. Compiled unchanged with the Apple
// macOS 26 SDK; every AppKit symbol it references must be exported by our
// libAppKit.dylib (apple_symbol_gate.py).
import AppKit
import Foundation

func appKitSurface() {
    // Classes / initializers from the generated surface
    let color = NSColor(srgbRed: 1, green: 0, blue: 0, alpha: 1)
    _ = color.alphaComponent
    _ = NSColor(calibratedWhite: 0.5, alpha: 1)
    _ = NSColor(calibratedHue: 0.5, saturation: 1, brightness: 1, alpha: 1)
    _ = NSColor(calibratedRed: 1, green: 0, blue: 0, alpha: 1)
    _ = NSColor(cgColor: color.cgColor)

    let rep = NSBitmapImageRep(cgImage: NSImage().cgImage(forProposedRect: nil, context: nil, hints: nil)!)
    _ = rep.pixelsWide
    _ = NSBitmapImageRep(cgImage: NSImage().cgImage(forProposedRect: nil, context: nil, hints: nil)!)
    _ = NSImage(cgImage: NSImage().cgImage(forProposedRect: nil, context: nil, hints: nil)!, size: NSSize(width: 10, height: 10))

    let vc = NSViewController()
    let window = NSWindow(contentViewController: vc)
    _ = window.contentView
    _ = window.styleMask
    _ = window.title
    window.setFrame(NSRect(x: 0, y: 0, width: 200, height: 100), display: true)
    _ = window.frame
    window.makeKeyAndOrderFront(nil)

    let guide = NSLayoutGuide()
    _ = guide.leadingAnchor
    _ = guide.trailingAnchor
    _ = guide.topAnchor
    _ = guide.bottomAnchor
    _ = guide.widthAnchor
    _ = guide.heightAnchor

    let seg = NSSegmentedControl()
    _ = seg.selectedSegment

    let slider = NSSlider()
    _ = slider.doubleValue

    let button = NSButton()
    _ = button.bezelStyle
    _ = button.state

    let alert = NSAlert()
    _ = alert.alertStyle
    _ = alert.buttons

    let pasteboard = NSPasteboard.general
    _ = pasteboard.types
    _ = pasteboard.changeCount

    let font = NSFont.systemFont(ofSize: 13)
    _ = font.pointSize
    _ = font.fontName
    _ = NSFont.boldSystemFont(ofSize: 13)

    let para = NSMutableParagraphStyle()
    para.alignment = .center
    para.lineSpacing = 2
    para.paragraphSpacing = 4
    para.firstLineHeadIndent = 1
    para.headIndent = 2
    para.tailIndent = 3
    _ = para.lineBreakMode
    _ = para.baseWritingDirection

    let menu = NSMenu()
    let item = NSMenuItem()
    menu.addItem(item)
    _ = menu.items

    let path = NSBezierPath(rect: NSRect(x: 0, y: 0, width: 10, height: 10))
    path.lineWidth = 2
    path.stroke()
    _ = NSBezierPath(ovalIn: NSRect(x: 0, y: 0, width: 10, height: 10))
    _ = NSBezierPath(roundedRect: NSRect(x: 0, y: 0, width: 10, height: 10), xRadius: 2, yRadius: 2)

    let scroll = NSScrollView(frame: NSRect(x: 0, y: 0, width: 100, height: 100))
    _ = scroll.hasVerticalScroller
    _ = scroll.contentView
    _ = scroll.documentView

    let outline = NSOutlineView()
    _ = outline.numberOfRows
    let table = NSTableView()
    _ = table.numberOfRows

    let tableColumn = NSTableColumn()
    _ = tableColumn.width
    table.addTableColumn(tableColumn)

    let event = NSEvent()
    _ = event.type
    _ = event.modifierFlags
    _ = event.locationInWindow

    let app = NSApplication.shared
    _ = app.activationPolicy()
    _ = app.mainMenu

    _ = NSApp

    // Protocols / enums / structs / options
    _ = NSApplication.ActivationPolicy.regular
    _ = NSWindow.StyleMask.titled
    _ = NSWindow.StyleMask([.titled, .closable])
    _ = NSView.AutoresizingMask.width
    _ = NSEvent.EventType.leftMouseDown
    _ = NSLayoutConstraint.Orientation.horizontal
    _ = NSLayoutConstraint.Priority.required
    _ = NSLayoutConstraint.Priority.defaultHigh
    _ = NSLayoutConstraint.Priority.defaultLow
    _ = NSAccessibility.Role.button
    _ = NSAccessibility.Action.press
    _ = NSUserInterfaceItemIdentifier(rawValue: "id")
    _ = NSBindingName.title
    _ = NSAppKitVersion.current
    _ = NSAppKitVersion.macOS13_1
    _ = NSColorSpaceName.calibratedRGB
    _ = NSPasteboard.PasteboardType.string
    _ = NSTextAlignment.center
    _ = NSWritingDirection.leftToRight
    _ = NSLineBreakMode.byWordWrapping
    _ = NSFont.Weight.bold
    _ = NSFont.Weight.regular
    _ = NSFont.TextStyle.body
    _ = NSImage.SymbolConfiguration(pointSize: 12, weight: .regular)
    _ = NSAnimationEffect.poof
    _ = NSDraggingContext.withinApplication
    _ = NSUserInterfaceLayoutDirection.leftToRight
    _ = NSBorderType.bezelBorder
    _ = NSButton.BezelStyle.rounded
    _ = NSButton.ButtonType.momentaryPushIn
    _ = NSCell.StyleMask.pushInCellMask
    _ = NSWindow.AnimationBehavior.default
    _ = NSWindow.Level.normal
    _ = NSTextFieldDelegate.self
    _ = NSOutlineViewDelegate.self
    _ = NSTableViewDelegate.self
    _ = NSCollectionViewDelegate.self
    _ = NSWindowDelegate.self

    let field = NSTextField()
    _ = field
    let box = NSBox()
    _ = box
    let clip = NSClipView()
    _ = clip
    let drawer = NSDrawer()
    _ = drawer
    let split = NSSplitView()
    _ = split
    let tab = NSTabView()
    _ = tab
    let grid = NSGridView()
    _ = grid
    let stepper = NSStepper()
    _ = stepper
    let level = NSLevelIndicator()
    _ = level
    let popup = NSPopUpButton()
    _ = popup
    let combo = NSComboBox()
    _ = combo
    let token = NSTokenField()
    _ = token
    let date = NSDatePicker()
    _ = date
    let progress = NSProgressIndicator()
    _ = progress
    let imageView = NSImageView()
    _ = imageView
    let collection = NSCollectionView()
    _ = collection
    let scrubber = NSScrubber()
    _ = scrubber
    let touchBar = NSTouchBar()
    _ = touchBar
    let sharing = NSSharingService(named: .sendViaAirDrop)
    _ = sharing
    let printInfo = NSPrintInfo()
    _ = printInfo
    let printOp = NSPrintOperation()
    _ = printOp
    let speech = NSSpeechSynthesizer()
    _ = speech
    let workspace = NSWorkspace.shared
    _ = workspace
    let screen = NSScreen.main
    _ = screen
    let cursor = NSCursor.arrow
    _ = cursor
    _ = NSCursor.resizeLeftRight
    let workspace2 = NSWorkspace.shared
    _ = workspace2
    let appearance = NSAppearance(named: .aqua)
    _ = appearance
    let fontManager = NSFontManager.shared
    _ = fontManager
    let help = NSHelpManager.shared
    _ = help
    let spell = NSSpellChecker.shared
    _ = spell
    let drag = NSDraggingItem(pasteboardWriter: NSPasteboardItem())
    _ = drag
    let pasteItem = NSPasteboardItem()
    _ = pasteItem
    let colorPanel = NSColorPanel.shared
    _ = colorPanel
    let fontPanel = NSFontPanel.shared
    _ = fontPanel
    let openPanel = NSOpenPanel()
    _ = openPanel
    let savePanel = NSSavePanel()
    _ = savePanel
    let doc = NSDocument()
    _ = doc
    let docController = NSDocumentController.shared
    _ = docController
    let undo = UndoManager()
    _ = undo
    let tracking = NSTrackingArea(rect: .zero, options: [], owner: nil, userInfo: nil)
    _ = tracking
    let toolTip = NSUserInterfaceItemIdentifier(rawValue: "tip")
    _ = toolTip
    let textList = NSTextList(markerFormat: NSTextList.MarkerFormat(rawValue: "{decimal}."), options: 0)
    _ = textList
    let textBlock = NSTextBlock()
    _ = textBlock
    let paragraphStyle = NSParagraphStyle.default
    _ = paragraphStyle
}
