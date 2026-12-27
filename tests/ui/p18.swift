import Foundation
import CoreGraphics
import QuartzCore
import AppKit

final class Model: NSObject, NSTableViewDataSource, NSTableViewDelegate {
    var rows: [[String]] = [["one", "1"], ["two", "2"], ["three", "3"]]
    var sortKey: String = ""
    func numberOfRows(in tableView: NSTableView) -> Int { return rows.count }
    func tableView(_ tableView: NSTableView, objectValueFor tableColumn: NSTableColumn?, row: Int) -> Any? {
        guard let c = tableColumn, let ci = Int(c.identifier) else { return nil }
        return rows[row][ci]
    }
    func tableView(_ tableView: NSTableView, setObjectValue object: Any?, for tableColumn: NSTableColumn?, row: Int) {
        guard let c = tableColumn, let ci = Int(c.identifier), let s = object as? String else { return }
        rows[row][ci] = s
    }
    func objectValueFor(_ col: NSTableColumn?, row: Int) -> Any? {
        guard let c = col, let ci = Int(c.identifier) else { return nil }
        return rows[row][ci]
    }
    func tableView(_ tableView: NSTableView, sortDescriptorsDidChange oldDescriptors: [NSSortDescriptor]) {
        sortKey = "sorted"
        rows.sort { $0[0] < $1[0] }
    }
    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        let cv = NSTableCellView()
        cv.frame = CGRect(x: 0, y: 0, width: 80, height: 20)
        cv.setObjectValue(objectValueFor(tableColumn, row: row))
        return cv
    }
    var selectedRow = -1
    func tableViewSelectionDidChange(_ notification: NSNotification) {
        if let tv = notification.object as? NSTableView { selectedRow = tv.selectedRow }
    }
}

final class Tree: NSObject, NSOutlineViewDataSource, NSOutlineViewDelegate {
    var root: [[String]] = [["Fruits", "Apple", "Banana"], ["Vegetables", "Carrot"]]
    func outlineView(_ outlineView: NSOutlineView, numberOfChildrenOfItem item: Any?) -> Int {
        if item == nil { return root.count }
        if let s = item as? String, let g = root.first(where: { $0[0] == s }) { return g.count - 1 }
        return 0
    }
    func outlineView(_ outlineView: NSOutlineView, child index: Int, ofItem item: Any?) -> Any {
        if item == nil { return root[index][0] }
        let s = item as! String
        let group = root.first(where: { $0[0] == s }) ?? [s]
        return group[index + 1]
    }
    func outlineView(_ outlineView: NSOutlineView, isItemExpandable item: Any) -> Bool {
        let s = item as! String
        return root.contains(where: { $0[0] == s })
    }
    func outlineView(_ outlineView: NSOutlineView, objectValueFor tableColumn: NSTableColumn?, byItem item: Any?) -> Any? {
        return item as? String
    }
}

final class Coll: NSObject, NSCollectionViewDataSource, NSCollectionViewDelegate {
    var items: [String] = ["a", "b", "c", "d", "e"]
    var selected: [IndexPath] = []
    func collectionView(_ collectionView: NSCollectionView, numberOfItemsInSection section: Int) -> Int { return items.count }
    func collectionView(_ collectionView: NSCollectionView, itemForRepresentedObjectAt indexPath: IndexPath) -> NSCollectionViewItem {
        let it = NSCollectionViewItem()
        it.view.frame = CGRect(x: 0, y: 0, width: 50, height: 50)
        it.textField = NSTextField.labelWithString(items[indexPath[1]])
        it.textField?.frame = CGRect(x: 0, y: 0, width: 50, height: 20)
        it.view.addSubview(it.textField!)
        return it
    }
    func collectionView(_ collectionView: NSCollectionView, didSelectItemsAt indexPaths: Set<IndexPath>) {
        selected = Array(indexPaths)
    }
}

final class VC: NSViewController {
    var appeared = ""
    var didLoad = false
    override func loadView() { view = NSView(frame: CGRect(x: 0, y: 0, width: 200, height: 100)) }
    override func viewDidLoad() { didLoad = true }
    override func viewWillAppear() { appeared += "will," }
    override func viewDidAppear() { appeared += "did," }
}

@main
struct P18Test {
    static func main() {
        // ---- NSViewController lifecycle + sheet presentation ----
        let win = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 400, height: 300), styleMask: 1, backing: 2, defer: false)
        let vc = VC()
        vc.loadViewIfNeeded()
        let child = VC()
        child.title = "Child"
        vc.presentAsSheet(child)
        print("vc=loaded=\(vc.didLoad) appeared=\(child.appeared) sheet=\(win.sheets.count + (child.view.superview != nil ? 1 : 0))")
        child.dismiss(nil)
        print("vc2=presented=\((vc.presentedViewControllers ?? []).isEmpty)")

        // ---- NSTableView (data source + delegate + selection + sort) ----
        let tv = NSTableView()
tv.frame = CGRect(x: 0, y: 0, width: 200, height: 100)
        for id in ["0", "1"] {
            let col = NSTableColumn(identifier: id)
            col.width = 100
            tv.addTableColumn(col)
        }
        let model = Model()
        tv.dataSource = model
        tv.delegate = model
        tv.reloadData()
        print("table=rows=\(tv.numberOfRows) cols=\(tv.numberOfColumns()) cell=\((tv.view(atColumn: 0, row: 1, makeIfNecessary: false) as! NSTableCellView).textField!.stringValue)")
        tv.selectRowIndexes(IndexSet(integer: 2), byExtendingSelection: false)
        print("table2=selected=\(tv.selectedRow) n=\(tv.numberOfSelectedRows())")
        tv.setSortDescriptors([NSSortDescriptor(key: NSString(utf8String: "col0"), ascending: true)])
        print("table3=sort=\(model!.sortKey) first=\(model!.rows[0][0])")
        // render
        let tctx = CGContext(width: 200, height: 100)
        NSGraphicsContext.setCurrent(NSGraphicsContext(cg: tctx))
        tv.renderInto(tctx)
        print("table4=renderInk=\(tctx.rasterPixel(x: 10, y: 10).a > 0 || tctx.rasterPixel(x: 10, y: 30).a > 0)")
        // double-click action
        let tgt: _Target = _Target()!
        tv.target = tgt
        tv.action = "hit:"
        tv.mouseDown(with: NSEvent(type: .leftMouseDown, location: CGPoint(x: 10, y: 10), windowNumber: 0, clickCount: 2))
        print("table5=action=\(tgt.hits)")

        // ---- NSOutlineView ----
        let ov = NSOutlineView()
ov.frame = CGRect(x: 0, y: 0, width: 200, height: 100)
        let oc = NSTableColumn(identifier: "name")
        oc.width = 180
        ov.addTableColumn(oc)
        let tree: Tree = Tree()!
        ov.setDataSource(tree)
        ov.setDelegate(tree)
        ov.reloadData()
        print("outline=collapsed=\(ov.numberOfRows) first=\(ov.item(atRow: 0) as? String ?? "nil")")
        ov.expandItem("Fruits")
        print("outline2=expanded=\(ov.numberOfRows) levels=\(ov.levels) lvl1=\(ov.level(ofRow: 1))")
        ov.collapseItem("Fruits")
        print("outline3=collapsed=\(ov.numberOfRows)")

        // ---- NSCollectionView ----
        let cv = NSCollectionView()
cv.frame = CGRect(x: 0, y: 0, width: 300, height: 200)
        cv.itemSize = CGSize(width: 60, height: 50)
        cv.minimumInteritemSpacing = 10
        cv.minimumLineSpacing = 10
        let coll: Coll = Coll()!
        cv.dataSource = coll
        cv.delegate = coll
        cv.reloadData()
        print("collection=items=\(cv.numberOfItems(inSection: 0)) visible=\(cv.visibleItems.count) frames=\(cv.visibleItems[1].view.frame.origin.x),\(cv.visibleItems[1].view.frame.origin.y)")
        cv.selectItems(at: [IndexPath(indexes: [0, 2])], scrollPosition: 0)
        print("collection2=sel=\(coll.selected.count) itemSel=\(cv.item(at: IndexPath(indexes: [0, 2]))?.isSelected ?? false)")

        // ---- Auto Layout v2: priorities + intrinsic sizes ----
        let root = NSView(frame: CGRect(x: 0, y: 0, width: 300, height: 200))
        let label = NSTextField.labelWithString("Hello")
        label.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(label)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 10),
            label.topAnchor.constraint(equalTo: root.topAnchor, constant: 10),
        ])
        let btn = NSButton.buttonWithTitle("Go", target: nil, action: nil)
        btn.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(btn)
        NSLayoutConstraint.activate([
            btn.leadingAnchor.constraint(equalTo: label.trailingAnchor, constant: 8),
            btn.topAnchor.constraint(equalTo: root.topAnchor, constant: 10),
        ])
        root.layoutSubtreeIfNeeded()
        print("autolayout=label=\(label.frame.origin.x),\(label.frame.origin.y),\(label.frame.size.width > 20),\(label.frame.size.height > 10) btn=\(btn.frame.origin.x > 20),\(btn.frame.size.width > 20)")
        // fitting size
        let fit = root._p18FittingSize()
        print("autolayout2=fit=\(fit.width > 40 && fit.height > 10)")

        // ---- NSPasteboard ----
        let pb = NSPasteboard.general
        pb.clearContents()
        pb.setString("hello paste", forType: .string)
        let read = pb.string(forType: .string) ?? "nil"
        print("pasteboard=\(read) count=\(pb.changeCount > 0) types=\(pb.types.contains(.string))")
        pb.clearContents()
        pb.writeObjects([NSString(utf8String: "obj1"), NSString(utf8String: "obj2")])
        print("pasteboard2=objs=\(pb.readObjects(forClasses: [NSString.self])?.count ?? 0)")

        // ---- NSUndoManager ----
        let um = NSUndoManager()
        let target: _Target = _Target()!
        um.beginUndoGrouping()
        um.registerUndo(withTarget: target, selector: "inc:", object: nil)
        um.registerUndo(withTarget: target, selector: "inc:", object: nil)
        um.setActionName("Increment")
        um.endUndoGrouping()
        print("undo=can=\(um.canUndo) count=\(um.undoCount) name=\(um.undoActionName)")
        um.undo()
        print("undo2=val=\(target.value) redo=\(um.canRedo)")
        um.redo()
        print("undo3=val=\(target.value) canUndo=\(um.canUndo)")

        // ---- NSBitmapImageRep PNG encode/decode ----
        let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 2, pixelsHigh: 2, bitsPerSample: 8,
                                   samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                   colorSpaceName: "NSCalibratedRGBColorSpace", bytesPerRow: 8, bitsPerPixel: 32)
        rep.setColor(NSColor(cg: CGColor(red: 1, green: 0, blue: 0, alpha: 1)), atX: 0, y: 0)
        rep.setColor(NSColor(cg: CGColor(red: 0, green: 1, blue: 0, alpha: 1)), atX: 1, y: 0)
        rep.setColor(NSColor(cg: CGColor(red: 0, green: 0, blue: 1, alpha: 1)), atX: 0, y: 1)
        rep.setColor(NSColor(cg: CGColor(red: 1, green: 1, blue: 0, alpha: 1)), atX: 1, y: 1)
        let png = rep.representation(using: 0, properties: [:])!
        let back = NSBitmapImageRep(data: png)!
        let c00 = back.colorAt(x: 0, y: 0)!.cgColorValue.components
        let c11 = back.colorAt(x: 1, y: 1)!.cgColorValue.components
        print("bitmap=png=\(png.count > 40) px00=\(Int(c00[0] * 255)),\(Int(c00[1] * 255)) px11=\(Int(c11[0] * 255)),\(Int(c11[1] * 255))")

        // ---- NSOpenPanel / NSSavePanel ----
        let sp = NSSavePanel.savePanel()
        sp.nameFieldStringValue = "out.txt"
        sp.directoryURL = URL(fileURLWithPath: "/tmp")
        let sr = sp.runModal()
        print("savepanel=rc=\(sr) url=\(sp.url?.path ?? "nil")")
        let op = NSOpenPanel.openPanel()
        op.allowsMultipleSelection = true
        op.directoryURL = URL(fileURLWithPath: "/tmp")
        op.nameFieldStringValue = "in.txt"
        _ = op.runModal()
        print("openpanel=urls=\(op.urls.count) multi=\(op.allowsMultipleSelection)")

        // ---- NSStatusBar / NSToolbar ----
        let sb = NSStatusBar.system()
        let item = sb.statusItem(withLength: 30)
        item.button?.title = "S"
        item.menu = NSMenu(title: "StatusMenu")
        item.menu?.addItemWithTitle("Quit", action: "terminate:", keyEquivalent: "q")
        let tb = NSToolbar(identifier: "main")
        tb.insertItem(withItemIdentifier: "play", at: 0)
        tb.insertItem(withItemIdentifier: "stop", at: 1)
        tb.removeItem(at: 1)
        print("statusbar=items=\(sb.items.count) title=\(item.button?.title ?? "") menu=\(item.menu?.numberOfItems() ?? 0) toolbar=\(tb.items.count)")

        // ---- NSDocument / NSDocumentController ----
        let dc = NSDocumentController.sharedDocumentController()
        let doc = dc.newDocument(nil)!
        doc.displayName = "Doc"
        print("document=count=\(dc.documents.count) name=\(doc.displayName) edited=\(doc.isDocumentEdited)")

        // ---- NSView tracking area / layout guide / accessibility ----
        let view = NSView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
        let ta = NSTrackingArea(rect: view.bounds, options: [.mouseEnteredAndExited, .activeInKeyWindow], owner: view, userInfo: nil)
        view.addTrackingArea(ta)
        let guide = NSLayoutGuide(owner: view)
        view.addLayoutGuide(guide)
        view.setAccessibilityLabel("button")
        view.setAccessibilityRole("AXButton")
        print("view2=tracking=\(view.trackingAreas.count) guides=\(view.layoutGuides.count) ax=\(view.accessibilityLabel() ?? "") role=\(view.accessibilityRole() ?? "")")

        // ---- window sheets + zoom ----
        let w2 = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 200, height: 100), styleMask: 1, backing: 2, defer: false)
        w2.screenFrame = CGRect(x: 0, y: 0, width: 1000, height: 800)
        let sheet = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 100, height: 50), styleMask: 0, backing: 2, defer: false)
        var sheetDone = -1
        w2.beginSheet(sheet) { r in sheetDone = r }
        print("sheet=open=\(w2.sheets.count) visible=\(sheet.isVisible) parent=\(sheet.isSheet)")
        w2.endSheet(sheet, returnCode: 2)
        print("sheet2=closed=\(w2.sheets.count) rc=\(sheetDone)")
        w2.zoom(nil)
        print("zoom=zoomed=\(w2.isZoomed) size=\(w2.frame.size.width)x\(w2.frame.size.height)")
        w2.zoom(nil)
        print("zoom2=restored=\(w2.frame.size.width)x\(w2.frame.size.height)")

        print("P18_TEST_DONE")
    }
}

final class _Target: NSObject {
    var value = 0
    var hits = 0
    @objc func inc(_ sender: AnyObject?) { value += 1 }
    @objc func hit(_ sender: AnyObject?) { hits += 1 }
}
