import Foundation
import AppKit

@main
struct P27H {
    static func main() {
        // ---- generated Apple-surface types are present at compile time ----
        let types: [Any.Type] = [
            NSATSTypesetter.self, NSAccessibilityCustomAction.self, NSAccessibilityCustomRotor.self,
            NSAccessibilityElement.self, NSActionCell.self, NSAdaptiveImageGlyph.self, NSAnimation.self,
            NSAnimationContext.self, NSAppearance.self, NSArrayController.self, NSBindingSelectionMarker.self,
            NSBox.self, NSBrowser.self, NSBrowserCell.self, NSButtonCell.self, NSButtonTouchBarItem.self,
            NSCIImageRep.self, NSCandidateListTouchBarItem<AnyObject>.self, NSCell.self,
            NSClickGestureRecognizer.self, NSColorList.self, NSColorPanel.self, NSColorPickerTouchBarItem.self,
            NSColorSpace.self, NSColorWell.self, NSComboBox.self, NSComboBoxCell.self, NSComboButton.self,
            NSDatePicker.self, NSDatePickerCell.self, NSDrawer.self, NSEPSImageRep.self,
            NSFontAssetRequest.self, NSFontCollection.self, NSFontDescriptor.self, NSFontManager.self,
            NSFontPanel.self, NSGradient.self, NSGraphicsContext.self, NSGridCell.self, NSGridView.self,
            NSGroupTouchBarItem.self, NSImageRep.self, NSImageView.self, NSLevelIndicator.self,
            NSLevelIndicatorCell.self, NSMatrix.self, NSMenu.self, NSMenuItem.self, NSMenuItemCell.self,
            NSMutableFontCollection.self, NSOpenGLContext.self, NSOpenGLPixelFormat.self, NSOpenGLView.self,
            NSOpenPanel.self, NSPageController.self, NSPathCell.self, NSPathComponentCell.self,
            NSPathControl.self, NSPDFImageRep.self, NSPickerTouchBarItem.self, NSPopUpButton.self,
            NSPopUpButtonCell.self, NSPopover.self, NSPopoverTouchBarItem.self, NSPredicateEditor.self,
            NSPredicateEditorRowTemplate.self, NSPrintInfo.self, NSPrintOperation.self, NSPrintPanel.self,
            NSProgressIndicator.self, NSRuleEditor.self, NSRulerMarker.self, NSRulerView.self,
            NSSavePanel.self, NSScrollView.self, NSScroller.self, NSScrubber.self,
            NSScrubberItemView.self, NSScrubberLayout.self, NSScrubberLayoutAttributes.self,
            NSScrubberProportionalLayout.self, NSSearchField.self, NSSearchFieldCell.self,
            NSSecureTextField.self, NSSecureTextFieldCell.self, NSSegmentedCell.self,
            NSSegmentedControl.self, NSSharingService.self, NSSharingServicePicker.self,
            NSSlider.self, NSSliderCell.self, NSSliderTouchBarItem.self, NSSound.self,
            NSSpeechRecognizer.self, NSSpeechSynthesizer.self, NSSpellChecker.self, NSSplitView.self,
            NSSplitViewController.self, NSSplitViewItem.self, NSStackView.self, NSStatusBar.self,
            NSStatusBarButton.self, NSStatusItem.self, NSStepper.self, NSStepperCell.self,
            NSStoryboard.self, NSTabView.self, NSTabViewController.self, NSTabViewItem.self,
            NSTableCellView.self, NSTableColumn.self, NSTableHeaderCell.self, NSTableHeaderView.self,
            NSTableRowView.self, NSTableView.self, NSText.self, NSTextAttachment.self, NSTextAttachmentCell.self,
            NSTextBlock.self, NSTextCheckingController.self, NSTextContainer.self, NSTextContentManager.self,
            NSTextContentStorage.self, NSTextField.self, NSTextFieldCell.self, NSTextFinder.self,
            NSTextLayoutFragment.self, NSTextLayoutManager.self, NSTextLineFragment.self, NSTextList.self,
            NSTextListElement.self, NSTextRange.self, NSTextSelection.self, NSTextSelectionNavigation.self,
            NSTextStorage.self, NSTextTable.self, NSTextTableBlock.self, NSTextView.self, NSTokenField.self,
            NSTokenFieldCell.self, NSToolbar.self, NSToolbarItem.self, NSToolbarItemGroup.self,
            NSTouch.self, NSTouchBar.self, NSTouchBarItem.self, NSTrackingArea.self, NSTreeController.self,
            NSTreeNode.self, NSTypesetter.self, NSUserInterfaceCompressionOptions.self,
            NSUserInterfaceItemIdentifier.self, NSView.self, NSViewController.self, NSVisualEffectView.self,
            NSWindow.self, NSWindowController.self, NSWindowTab.self, NSWindowTabGroup.self,
            NSWorkspace.self, NSWorkspaceOpenConfiguration.self,
        ]
        print("types=\(types.count)")

        // ---- real behaviour: colors, fonts, bezier paths ----
        let c = NSColor(cg: CGColor(red: 1, green: 0.5, blue: 0, alpha: 1))
        let c2 = NSColor(cg: CGColor(gray: 0.5, alpha: 1))
        let blended = c.blended(withFraction: 0.5, of: .white)!
        let alpha = c.withAlphaComponent(0.25)
        print("color=\(c.redComponent > 0.9) \(c.greenComponent > 0.4) \(c2.whiteComponent > 0.4) \(blended.redComponent > 0.9) \(abs(alpha.alphaComponent - 0.25) < 0.001) \(NSColor.labelColor.alphaComponent) \(c.hexString)")

        let f = NSFont.systemFont(ofSize: 13)
        let fb = NSFont.boldSystemFont(ofSize: 13)
        let fm = NSFont.monospacedSystemFont(ofSize: 12, weight: 0)
        print("font=\(Int(f.pointSize)) \(Int(fb.pointSize)) \(fm.fontName) \(f.isBold) \(fb.isBold) \(f.ascender > 0) \(f.width(of: "AB") > 0)")

        let path = NSBezierPath(rect: NSRect(x: 0, y: 0, width: 10, height: 10))
        let oval = NSBezierPath(ovalIn: NSRect(x: 0, y: 0, width: 10, height: 10))
        let rounded = NSBezierPath(roundedRect: NSRect(x: 0, y: 0, width: 10, height: 10), xRadius: 2, yRadius: 2)
        path.lineWidth = 2
        let p = NSBezierPath()
        p.move(to: NSPoint(x: 0, y: 0))
        p.line(to: NSPoint(x: 5, y: 5))
        p.close()
        print("path=\(Int(path.lineWidth)) \(Int(oval.bounds.width)) \(Int(rounded.bounds.height)) \(Int(p.currentPoint.x))")

        // ---- real behaviour: views, controls, window ----
        let view = NSView(frame: NSRect(x: 0, y: 0, width: 100, height: 80))
        let sub = NSView(frame: NSRect(x: 1, y: 2, width: 20, height: 20))
        view.addSubview(sub)
        view.frame = NSRect(x: 5, y: 6, width: 100, height: 80)
        let label = NSTextField.labelWithString("hello")
        label.frame = NSRect(x: 0, y: 0, width: 60, height: 20)
        view.addSubview(label)
        let btn = NSButton.buttonWithTitle("OK", target: nil, action: nil)
        btn.frame = NSRect(x: 0, y: 30, width: 60, height: 20)
        btn.state = 1
        view.addSubview(btn)
        let scroll = NSScrollView()
        scroll.frame = NSRect(x: 0, y: 0, width: 100, height: 80)
        scroll.hasVerticalScroller = true
        print("view=\(Int(view.frame.width))x\(Int(view.frame.height)) sub=\(view.subviews.count) label=\(label.stringValue) btn=\(btn.title) state=\(btn.state) scroll=\(scroll.hasVerticalScroller)")

        let vc = NSViewController()
        vc.view = NSView(frame: NSRect(x: 0, y: 0, width: 120, height: 90))
        let win = NSWindow(contentRect: NSRect(x: 10, y: 20, width: 300, height: 200), styleMask: 3, backing: 2, defer: false)
        win.title = "P27H"
        win.makeKeyAndOrderFront(nil)
        print("window=\(win.title) \(Int(win.frame.width))x\(Int(win.frame.height)) style=\(win.styleMask) visible=\(win.isVisible)")

        let lc = NSLayoutConstraint(item: sub, attribute: .width, relatedBy: .equal, toItem: nil, attribute: .notAnAttribute, multiplier: 1, constant: 20)
        sub.addConstraint(lc)
        let guide = NSLayoutGuide(owner: view)
        guide._attach(to: view)
        print("layout=\(sub.constraints.count) \(Int(lc.constant)) \(guide.owningView === view)")

        // ---- real behaviour: alert, menu, pasteboard, notification ----
        let alert = NSAlert()
        alert.messageText = "hi"
        alert.informativeText = "info"
        alert.addButton(withTitle: "OK")
        print("alert=\(alert.messageText) \(alert.informativeText) \(alert.buttons.count)")

        let menu = NSMenu(title: "Main")
        let item = NSMenuItem(title: "Open", action: nil, keyEquivalent: "o")
        menu.addItem(item)
        print("menu=\(menu.title) \(menu.items.count) \(menu.items.first?.title ?? "")")

        let pb = NSPasteboard.general
        pb.clearContents()
        pb.setString("hello", forType: .string)
        let got = pb.string(forType: .string) ?? ""
        print("pasteboard=\(got) \(pb.changeCount > 0)")

        var notified = 0
        let center = NSNotificationCenter.defaultCenter()
        let tok = center.addObserverForName(NSString(utf8String: "p27h"), object: nil, queue: nil) { _ in notified += 1 }
        center.postNotificationName(NSString(utf8String: "p27h"), object: nil)
        center.removeObserver(tok)
        print("notify=\(notified)")

        // ---- existing table/outline/collection real implementations ----
        let table = NSTableView()
        table.frame = NSRect(x: 0, y: 0, width: 120, height: 60)
        let col = NSTableColumn(identifier: "c")
        col.width = 80
        table.addTableColumn(col)
        let outline = NSOutlineView()
        let collection = NSCollectionView()
        let stack = NSStackView()
        let split = NSSplitView()
        let grid = NSGridView()
        let tracking = NSTrackingArea(rect: NSRect(x: 0, y: 0, width: 10, height: 10), options: NSTrackingAreaOptions(rawValue: 1), owner: nil, userInfo: nil)
        print("controls=\(table.tableColumns.count) \(Int(col.width)) \(outline.numberOfRows) \(collection.numberOfItems(inSection: 0)) \(split.isVertical) \(stack.orientation) \(grid.rowCount()) \(tracking.rect.width > 0)")

        print("P27H_TEST_DONE")
    }
}
