// P1.1 shell gate: NSMenu / NSStatusItem / NSPasteboard / NSOpenPanel /
// NSSavePanel / NSWorkspace.  Uses the Swift AppKit API (our modules).
import Foundation
import AppKit

@_silgen_name("dw_ws_menu_count") func wsMenuCount() -> Int32
@_silgen_name("dw_ws_clipboard_types") func wsClipboardTypes() -> Int32
@_silgen_name("dw_ws_menu_bar_height") func wsMenuBarHeight() -> Int32
@_silgen_name("dw_ws_dialog_script") func wsDialogScript(_ kind: Int32, _ action: Int32, _ path: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_ws_dialog_count") func wsDialogCount() -> Int32
@_silgen_name("dw_ws_dialog_pick") func wsDialogPick(_ id: UInt32, _ path: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_ws_status_count") func wsStatusCount() -> Int32
@_silgen_name("dw_ws_status_text") func wsStatusText(_ id: UInt32, _ buf: UnsafeMutablePointer<UInt8>?, _ cap: Int) -> Int32
@_silgen_name("dw_ws_status_click") func wsStatusClick(_ id: UInt32) -> Int32
@_silgen_name("dw_ws_status_menu_open") func wsStatusMenuOpen(_ id: UInt32) -> Int32
@_silgen_name("dw_ws_status_menu_select") func wsStatusMenuSelect(_ id: UInt32, _ idx: Int32) -> Int32
@_silgen_name("dw_ws_status_rect") func wsStatusRect(_ screenW: Int32, _ id: UInt32, _ out: UnsafeMutablePointer<Int64>?) -> Int32
@_silgen_name("dw_ws_status_hit") func wsStatusHit(_ screenW: Int32, _ x: Int32) -> UInt32
@_silgen_name("dw_ws_scene_pixel") func wsScenePixel(_ w: Int32, _ h: Int32, _ x: Int32, _ y: Int32, _ out: UnsafeMutablePointer<UInt8>?) -> Int32
@_silgen_name("$s6AppKit17_dwStatusItemSyncyyAA08NSStatusE0CF") func _dwStatusItemSync(_ item: NSStatusItem)
@_silgen_name("dw_fs_write_file") func dw_fs_write_file(_ path: UnsafePointer<CChar>?, _ data: UnsafeRawPointer?, _ len: Int) -> Int32
@_silgen_name("strlen") func strlen(_ s: UnsafePointer<CChar>?) -> Int

final class TrayTarget: NSObject {
    var picked = ""
    @objc(pick:) func pick(_ sender: AnyObject?) { picked = "tray-pick" }
}

@main
struct ShellProbe {
    static func main() {
        let app = NSApplication.sharedApplication()
        app.appName = "ModernShell"
        _ = app.setActivationPolicy(0)
        app.finishLaunching()

        // ---- main menu ----
        let main = NSMenu(title: "Main")
        let appItem = NSMenuItem(title: "ModernShell", action: nil, keyEquivalent: "")
        let appMenu = NSMenu(title: "ModernShell")
        _ = appMenu.addItemWithTitle("About ModernShell", action: "orderFrontStandardAboutPanel:", keyEquivalent: "")
        _ = appMenu.addItem(NSMenuItem.separator())
        _ = appMenu.addItemWithTitle("Quit ModernShell", action: "terminate:", keyEquivalent: "q")
        appItem.submenu = appMenu
        main.addItem(appItem)
        let editItem = NSMenuItem(title: "Edit", action: nil, keyEquivalent: "")
        let editMenu = NSMenu(title: "Edit")
        _ = editMenu.addItemWithTitle("Copy", action: "copy:", keyEquivalent: "c")
        _ = editMenu.addItemWithTitle("Paste", action: "paste:", keyEquivalent: "v")
        editItem.submenu = editMenu
        main.addItem(editItem)
        app.setMainMenu(main)
        app._wsSyncMenu()
        print("menu=items=\(main.items.count) app=\(appMenu.items.count) ws=\(Int(wsMenuCount())) mbh=\(Int(wsMenuBarHeight()))")

        // ---- status item (tray) ----
        let bar = NSStatusBar.system()
        let item = bar.statusItem(withLength: 24)
        item.menu = appMenu
        item.button?.setTitle("RS")
        _dwStatusItemSync(item)
        print("status=items=\(bar.items.count) len=\(Int(item.length)) menu=\(item.menu != nil)")

        // tray item in the winsrv status bar: registered, synthesized at the
        // right edge of the menu bar, clickable, and its menu selectable.
        let trayID = _trayID(for: item)
        var rect = [Int64](repeating: 0, count: 6)
        _ = wsStatusRect(1024, trayID, &rect)
        var tpix = [UInt8](repeating: 0, count: 4)
        _ = wsScenePixel(1024, 768, Int32(rect[0] + 4), 12, &tpix)
        let clicked = wsStatusClick(trayID)
        let menuOpen = wsStatusMenuOpen(trayID)
        let selected = wsStatusMenuSelect(trayID, 2)
        let hitID = wsStatusHit(1024, Int32(rect[0] + 2))
        print("tray=count=\(Int(wsStatusCount())) title=\(_trayText(trayID)) rect=\(rect[0]),\(rect[1]),\(rect[2])x\(rect[3]) px=\(tpix[0]),\(tpix[1]),\(tpix[2]) click=\(clicked) open=\(menuOpen) select=\(selected) hit=\(hitID == trayID)")

        // tray action (status item without a menu dispatches target/action)
        let actionItem = bar.statusItem(withLength: 20)
        let actionTarget = TrayTarget()!
        actionItem.target = actionTarget
        actionItem.action = "pick:"
        let actionID = _trayID(for: actionItem)
        actionItem.button?.setTitle("A")
        _dwStatusItemSync(actionItem)
        let clickOK = _dwStatusItemClick(actionItem)
        print("tray2=count=\(Int(wsStatusCount())) title=\(_trayText(actionID)) click=\(clickOK) picked=\(actionTarget.picked)")

        // ---- clipboard ----
        let pb = NSPasteboard.general
        pb.clearContents()
        _ = pb.setString("hello-shell", forType: .string)
        let got = pb.string(forType: .string) ?? ""
        print("clipboard=\(got) types=\(Int(wsClipboardTypes()))")

        // ---- open/save panels ----
        let panel = NSOpenPanel.openPanel()
        panel.setTitle("Open")
        let save = NSSavePanel.savePanel()
        save.setTitle("Save")
        print("panels=open=\(panel.title) save=\(save.title)")

        // scripted open panel: a path is picked by the harness -> runModal
        // returns 1 and url/urls expose it; a cancelled script returns 0.
        wsDialogScript(0, 1, "/tmp/from-modern-shell.txt")
        let p1 = NSOpenPanel.openPanel()
        p1.title = "Pick"
        let r1 = p1.runModal()
        print("open1=rc=\(r1) url=\(p1.url?.path ?? "nil") urls=\(p1.urls.count) pending=\(Int(wsDialogCount()))")
        wsDialogScript(0, 0, nil)
        let p2 = NSOpenPanel.openPanel()
        let r2 = p2.runModal()
        print("open2=rc=\(r2) url=\(p2.url?.path ?? "nil") urls=\(p2.urls.count)")
        wsDialogScript(0, 1, "/tmp/a.txt\n/tmp/b.txt")
        let p3 = NSOpenPanel.openPanel()
        p3.allowsMultipleSelection = true
        let r3 = p3.runModal()
        print("open3=rc=\(r3) urls=\(p3.urls.map { $0.path }.joined(separator: ","))")
        wsDialogScript(1, 1, "/tmp/out-modern-shell.txt")
        let s1 = NSSavePanel.savePanel()
        s1.title = "Save As"
        s1.nameFieldStringValue = "ignored.txt"
        let rs = s1.runModal()
        print("save1=rc=\(rs) url=\(s1.url?.path ?? "nil") name=\(s1.nameFieldStringValue)")

        // ---- workspace ----
        let ws = NSWorkspace.sharedWorkspace()
        let name = ws.frontmostApplication?.localizedName ?? "nil"
        print("workspace=front=\(name)")

        // .webloc (web location plist) opens the URL it points at through the
        // AppleEvent kAEGetURL handler.
        let weblocPath = "/tmp/dw-modern-shell.webloc"
        let weblocXML = """
        <?xml version="1.0" encoding="UTF-8"?>
        <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
        <plist version="1.0"><dict><key>URL</key><string>https://example.com/from-webloc</string></dict></plist>
        """
        let wrote = weblocPath.withCString { p in weblocXML.withCString { s in dw_fs_write_file(p, s, strlen(s)) == 0 } }
        let aem = NSAppleEventManager.sharedAppleEventManager()
        let gotURL = NSAppleEventDescriptor.descriptor(withString: "ok")
        var handled = ""
        final class _URLHandler: NSObject {
            var got = ""
            @objc(handleGetURL:withReplyEvent:) func handle(_ ev: NSAppleEventDescriptor, _ reply: NSAppleEventDescriptor) {
                got = ev.stringValue ?? ""
            }
        }
        let handler = _URLHandler()!
        aem.setEventHandler(handler, andSelector: "handleGetURL:withReplyEvent:", forEventClass: AEEventClassConstants.kInternetEventClass, andEventID: AEEventIDConstants.kAEGetURL)
        let opened = ws.open(URL(fileURLWithPath: weblocPath))
        print("webloc=wrote=\(wrote) opened=\(opened) handler=\(handler.got) dispatched=\(aem.dispatched.count)")
        _ = gotURL
        _ = handled

        // NSDocumentController: scripted open panel -> openDocument -> document
        // opened from the picked file; NSSharingService named service.
        let docPath = "/tmp/dw-modern-shell-doc.txt"
        let docWrote = docPath.withCString { p in "hello doc".withCString { c in dw_fs_write_file(p, c, strlen(c)) == 0 } }
        wsDialogScript(0, 1, docPath)
        let dc = NSDocumentController.sharedDocumentController()
        let before = dc.documents.count
        dc.openDocument(nil)
        let openedDoc = dc.currentDocument()
        print("doc=wrote=\(docWrote) before=\(before) after=\(dc.documents.count) url=\(openedDoc?.fileURL?.path ?? "nil") name=\(openedDoc?.displayName ?? "")")
        let svc = NSSharingService(named: NSSharingService.Name.sendViaAirDrop)
        svc?.subject = "hi"
        svc?.perform(withItems: ["a", "b"])
        print("sharing=svc=\(svc != nil) title=\(svc?.title ?? "nil") can=\(svc?.canPerform(withItems: ["a"]) ?? false)")
        // ---- P1.1 (P1-1): panel as sheet on a window + completion callback ----
        let sheetWin = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 200, height: 120), styleMask: 1, backing: 0, defer: false)
        sheetWin.windowNumber = 51
        wsDialogScript(1, 1, "/tmp/sheet-out.txt")
        let sp = NSSavePanel.savePanel()
        var sresp = -1
        sp.beginSheetModal(for: sheetWin) { r in sresp = r }
        print("sheet=resp=\(sresp) url=\(sp.url?.path ?? "nil") win=\(sp.beginSheetModalWindow === sheetWin) pending=\(Int(wsDialogCount()))")
        // open panel begin (non-sheet) with multiple selection
        wsDialogScript(0, 1, "/tmp/s1.txt\n/tmp/s2.txt")
        let op = NSOpenPanel.openPanel()
        op.allowsMultipleSelection = true
        var oresp = -1
        op.begin { r in oresp = r }
        print("begin=resp=\(oresp) urls=\(op.urls.map { $0.path }.joined(separator: ","))")
        print("SHELL_PROBE_DONE")
    }

    static func _trayID(for item: NSStatusItem) -> UInt32 {
        return _dwStatusItemID(item)
    }
    static func _trayText(_ id: UInt32) -> String {
        var buf = [UInt8](repeating: 0, count: 64)
        let n = buf.withUnsafeMutableBufferPointer { p in wsStatusText(id, p.baseAddress, p.count) }
        if n <= 0 { return "" }
        return String(decoding: buf[0..<min(Int(n), buf.count)], as: UTF8.self)
    }
}
