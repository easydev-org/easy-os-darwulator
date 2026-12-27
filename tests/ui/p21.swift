import Foundation
import CoreGraphics
import QuartzCore
import AppKit

final class P21Handler: NSObject {
    var gotURL = ""
    var gotDoc = ""
    @objc func onGetURL(_ event: NSAppleEventDescriptor) -> NSAppleEventDescriptor {
        gotURL = event.stringValue ?? ""
        return NSAppleEventDescriptor.descriptor(withString: "ok")
    }
    @objc func onOpenDocs(_ event: NSAppleEventDescriptor) -> NSAppleEventDescriptor {
        if let first = event.atIndex(1) { gotDoc = first.stringValue ?? "" }
        return NSAppleEventDescriptor.descriptor(withString: "docs")
    }
}

final class P21DistObserver: NSObject {
    var fired = ""
    @objc func onNote(_ note: NSNotification) {
        fired = String(cString: note.nameValue().utf8String!)
    }
}

final class P21MenuTarget: NSObject {
    var last = ""
    @objc func pick(_ sender: AnyObject?) { last = "picked" }
}

@main
struct P21Test {
    static func main() {
        let ws = _DWWindowServer.shared
        ws.reset()
        let W = 400, H = 300

        // ---- .app bundle layout + NSBundle ----
        // On the host the bundle files are created here; on easyos they are
        // pre-seeded in the (read-only) imagefs rootfs at the same path.
        let appPath = "/tmp/dw_p21_Demo.app"
        let fm = NSFileManager.defaultManager()
        _ = fm.removeItem(atPath: appPath)
        _ = fm.createDirectory(atPath: appPath + "/Contents/MacOS", withIntermediateDirectories: 1)
        _ = fm.createDirectory(atPath: appPath + "/Contents/Resources", withIntermediateDirectories: 1)
        func ensureFile(_ path: String, _ content: String) -> Bool {
            if path.withCString({ dw_fs_exists($0) }) != 0 { return true }
            return content.withCString { p in dw_fs_write_file(path, p, strlen(p)) == 0 }
        }
        let plist = """
        <?xml version="1.0" encoding="UTF-8"?>
        <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
        <plist version="1.0"><dict>
        <key>CFBundleIdentifier</key><string>com.example.demo</string>
        <key>CFBundleName</key><string>DemoApp</string>
        <key>CFBundleExecutable</key><string>Demo</string>
        <key>CFBundleShortVersionString</key><string>2.1</string>
        </dict></plist>
        """
        let seeded = ensureFile(appPath + "/Contents/Info.plist", plist)
            && ensureFile(appPath + "/Contents/Resources/hello.txt", "hello resource")
            && ensureFile(appPath + "/Contents/MacOS/Demo", "bin")
        _ = seeded
        let bundle = NSBundle(path: appPath)
        let bid = bundle.bundleIdentifier
        let info = bundle.infoDictionaryValue()
        let bname = info?.objectForKey(NSString(utf8String: "CFBundleName")) as? NSString
        let bver = bundle.objectForInfoDictionaryKey(NSString(utf8String: "CFBundleShortVersionString")) as? NSString
        let resPath = bundle.pathForResource(NSString(utf8String: "hello"), ofType: NSString(utf8String: "txt"))
        let exePath = bundle.executablePathCString()
        print("bundle=bid=\(bid.map { String(cString: $0.utf8String!) } ?? "") name=\(bname.map { String(cString: $0.utf8String!) } ?? "") ver=\(bver.map { String(cString: $0.utf8String!) } ?? "") res=\(resPath.map { String(cString: $0) } ?? "nil") exe=\(exePath.map { String(cString: $0) } ?? "nil")")

        // ---- NSWorkspace launch / runningApplications ----
        let workspace = NSWorkspace.sharedWorkspace()
        let bi = workspace.bundleInfo(at: URL(fileURLWithPath: appPath))
        print("workspace=info=\(bi.bundleIdentifier) \(bi.name) exec=\(bi.executable != nil) launch=\(workspace.launchApplication(at: URL(fileURLWithPath: appPath), options: 0, configuration: nil)?.name ?? "nil")")
        let running = workspace.runningApplications
        print("running=count=\(running.count) front=\(workspace.frontmostApplication?.name ?? "nil") bid=\(running.first?.bundleIdentifier ?? "nil")")
        // second app registered directly in the window server
        _ = dw_ws_register_app(99, "Second", "com.example.second")
        let running2 = workspace.runningApplications
        let second = running2.first { $0.bundleID == "com.example.second" }
        let actOk = second?.activate() ?? false
        print("running2=count=\(running2.count) active=\(workspace.frontmostApplication?.name ?? "nil") activate=\(actOk) hide=\(second?.hide() ?? false) hidden=\(second?.isHidden ?? false) unhide=\(second?.unhide() ?? false)")

        // ---- windows + compositor ----
        let app = NSApplication.sharedApplication()
        let w1 = NSWindow(contentRect: CGRect(x: 20, y: 40, width: 120, height: 80), styleMask: 1, backing: 2, defer: false)
        w1.title = "Window One"
        let red = NSView(frame: CGRect(x: 0, y: 0, width: 120, height: 80))
        red.backgroundColor = NSColor(cg: CGColor(red: 1, green: 0, blue: 0, alpha: 1))
        w1.contentView = red
        w1.makeKeyAndOrderFront(nil)
        let w2 = NSWindow(contentRect: CGRect(x: 70, y: 80, width: 140, height: 90), styleMask: 1, backing: 2, defer: false)
        w2.title = "Window Two"
        let blue = NSView(frame: CGRect(x: 0, y: 0, width: 140, height: 90))
        blue.backgroundColor = NSColor(cg: CGColor(red: 0, green: 0, blue: 1, alpha: 1))
        w2.contentView = blue
        w2.makeKeyAndOrderFront(nil)
        let winCount = Int(dw_ws_window_count())
        var wi = [Int64](repeating: 0, count: 16)
        _ = dw_ws_window_info(-1, &wi)
        let keyTitle = _wsWindowTitleStr(-1)
        print("windows=count=\(winCount) key=\(keyTitle) xy=\(wi[2]),\(wi[3]) wh=\(wi[4])x\(wi[5]) id1=\(w1._wsID) id2=\(w2._wsID)")
        // focus switching via window server: pixel at overlap (110, 100) -> blue (w2 on top)
        let top = ws.pixel(x: 110, y: 138, width: W, height: H)
        _ = dw_ws_window_focus(w1._wsID)
        let top2 = ws.pixel(x: 110, y: 138, width: W, height: H)
        _ = dw_ws_window_focus(w2._wsID)
        let top3 = ws.pixel(x: 110, y: 138, width: W, height: H)
        print("composite=blue=\(top.b == 255 && top.r == 0) afterFocus1=\(top2.r == 255 && top2.b == 0) afterFocus2=\(top3.b == 255)")
        // w1 content pixel (30,110) is outside w2 (w2 starts x=70)
        let c1 = ws.pixel(x: 30, y: 110, width: W, height: H)
        let bg = ws.pixel(x: 300, y: 200, width: W, height: H)
        let menubar = ws.pixel(x: 5, y: 5, width: W, height: H)
        let dock = ws.pixel(x: 250, y: 285, width: W, height: H)
        print("scene=w1=\(c1.r),\(c1.g),\(c1.b) bg=\(bg.b > 80 && bg.r < 80) menubar=\(menubar.r),\(menubar.g),\(menubar.b) dock=\(dock.r < 80)")
        // title bar + traffic light of w2: y = frame.y + menubar_h
        let mbh = ws.menuBarHeight(), tbh = ws.titleBarHeight()
        let titlePx = ws.pixel(x: 100, y: 80 + mbh + 4, width: W, height: H)
        let tlPx = ws.pixel(x: 70 + 16, y: 80 + mbh + tbh / 2, width: W, height: H)
        print("chrome=titlebar=\(titlePx.r > 230) closeBtn=\(tlPx.r > 200 && tlPx.g < 160) mbh=\(mbh) tbh=\(tbh) dockh=\(ws.dockHeight())")

        // ---- input routing ----
        let hit1 = dw_ws_input(1, 30, 110, 0, 0, 0) // click w1 only
        let tgt1 = _wsWindowTitleStr(-1)
        let pop1 = Int(dw_ws_event_count())
        var ev = [Int64](repeating: 0, count: 9)
        _ = dw_ws_event_pop(&ev)
        let lx = Double(bitPattern: UInt64(bitPattern: ev[2])), ly = Double(bitPattern: UInt64(bitPattern: ev[3]))
        let hit2 = dw_ws_input(1, 110, 138, 0, 0, 0) // overlap content -> topmost (w2)
        let tgt2 = _wsWindowTitleStr(-1)
        var ev2 = [Int64](repeating: 0, count: 9)
        _ = dw_ws_event_pop(&ev2)
        let keyAfter = dw_ws_input(7, 0, 0, 4, 0, 104) // key down 'h' to key window
        var ev3 = [Int64](repeating: 0, count: 9)
        _ = dw_ws_event_pop(&ev3)
        let kcode = ev3[6]
        print("input=hit1=\(hit1) tgt1=\(tgt1) local=\(Int(lx)),\(Int(ly)) events=\(pop1) hit2=\(hit2) tgt2=\(tgt2) keyWin=\(keyAfter) keycode=\(kcode)")

        // ---- minimize / zoom / fullscreen ----
        _ = dw_ws_window_minimize(w2._wsID, 1)
        let hiddenPx = ws.pixel(x: 110, y: 138, width: W, height: H)
        _ = dw_ws_window_minimize(w2._wsID, 0)
        _ = dw_ws_window_zoom(w2._wsID, 1)
        var zi = [Int64](repeating: 0, count: 16)
        _ = dw_ws_window_info(1, &zi)
        _ = dw_ws_window_zoom(w2._wsID, 0)
        _ = dw_ws_window_fullscreen(w2._wsID, 1)
        var fi = [Int64](repeating: 0, count: 16)
        _ = dw_ws_window_info(1, &fi)
        _ = dw_ws_window_fullscreen(w2._wsID, 0)
        var ri = [Int64](repeating: 0, count: 16)
        _ = dw_ws_window_info(1, &ri)
        print("windowops=minimizedPx=\(hiddenPx.r != 0 || hiddenPx.b == 0) zoomed=\(zi[8]) \(zi[4])x\(zi[5]) full=\(fi[9]) \(fi[4])x\(fi[5]) restore=\(ri[4])x\(ri[5])")

        // ---- clipboard sync ----
        let pb = NSPasteboard.general
        _ = pb.clearContents()
        _ = pb.setString("window server clip", forType: .string)
        var clipBuf = [UInt8](repeating: 0, count: 64)
        let got = clipBuf.withUnsafeMutableBufferPointer { p in
            "public.utf8-plain-text".withCString { k in dw_ws_clipboard_get(k, p.baseAddress, p.count) }
        }
        let clipStr = String(decoding: clipBuf[0..<max(0, Int(got))], as: UTF8.self)
        _ = "public.utf8-plain-text".withCString { k in dw_ws_clipboard_clear() }
        let set2 = "public.utf8-plain-text".withCString { k in "magic".withCString { c in dw_ws_clipboard_set(k, c, 5) } }
        let pulled = pb._wsPull()
        let pulledStr = pb.string(forType: .string) ?? ""
        print("clipboard=get=\(clipStr) set2=\(set2 > 0) pull=\(pulled) value=\(pulledStr)")

        // ---- menu bar + menu selection ----
        let target: P21MenuTarget = P21MenuTarget()!
        let mainMenu = NSMenu(title: "Main")
        let appItem = NSMenuItem(title: "DemoApp", action: nil, keyEquivalent: "")
        let appMenu = NSMenu(title: "DemoApp")
        let quit = appMenu.addItemWithTitle("Quit Demo", action: "pick:", keyEquivalent: "q")
        quit.target = target
        let editItem = NSMenuItem(title: "Edit", action: nil, keyEquivalent: "")
        let editMenu = NSMenu(title: "Edit")
        _ = editMenu.addItemWithTitle("Copy", action: "copy:", keyEquivalent: "c")
        _ = editMenu.addItemWithTitle("Paste", action: "paste:", keyEquivalent: "v")
        _ = editMenu.addItem(NSMenuItem.separator())
        let dis = editMenu.addItemWithTitle("Disabled", action: "noop:", keyEquivalent: "")
        dis.isEnabled = false
        appItem.submenu = appMenu
        editItem.submenu = editMenu
        mainMenu.addItem(appItem)
        mainMenu.addItem(editItem)
        app.setMainMenu(mainMenu)
        app.appName = "DemoApp"
        app._wsSyncMenu()
        let mn = Int(dw_ws_menu_count())
        let m0 = _wsMenuText(0, 0) + "/" + _wsMenuText(0, 1) + "/" + _wsMenuText(0, 2)
        let m1 = _wsMenuText(1, 0)
        let mDis = dw_ws_menu_item_flags(6)
        let selOk = app._wsPerformMenuSelection(1)
        print("menu=count=\(mn) first=\(m0) second=\(m1) disabled=\((mDis & 2) != 0) select=\(selOk) action=\(target.last)")

        // ---- cursor + displays ----
        _ = dw_ws_cursor_set(123, 45)
        var cur = [Int32](repeating: 0, count: 3)
        _ = dw_ws_cursor_get(&cur)
        NSCursor.pointingHand.set()
        var cur2 = [Int32](repeating: 0, count: 3)
        _ = dw_ws_cursor_get(&cur2)
        let dispIdx = "External 1440p".withCString { p in dw_ws_display_add(1440, 900, 2.0, p) }
        let screens = NSScreen.screens
        let mainScr = NSScreen.mainScreen
        let curKind = cur2[2]
        print("cursor=\(cur[0]),\(cur[1]) kind=\(curKind) ns=\(NSCursor.current().kind.rawValue) displays=\(dispIdx) screens=\(screens.count) main=\(Int(mainScr.frame.width))x\(Int(mainScr.frame.height)) scale=\(mainScr.backingScaleFactor) vis=\(Int(mainScr.visibleFrame.height))")

        // ---- distributed notifications ----
        let dnc = NSDistributedNotificationCenter.defaultCenter()
        let obs: P21DistObserver = P21DistObserver()!
        dnc.addObserver(obs, selector: "onNote:", name: "com.example.ping", object: nil)
        var blockGot = ""
        _ = dnc.addObserver(forName: "com.example.ping", object: "senderA") { note in
            blockGot = String(cString: note.nameValue().utf8String!)
        }
        dnc.postNotificationName(NSString(utf8String: "com.example.ping"), object: NSString(utf8String: "senderA"), userInfo: nil, deliverImmediately: true)
        dnc.postNotificationName("com.example.other")
        print("dist=sel=\(obs.fired == "com.example.ping" || obs.fired == "com.example.other") block=\(blockGot == "com.example.ping") count=\(dnc.observerCount())")

        // ---- Apple events / open URL ----
        let aem = NSAppleEventManager.sharedAppleEventManager()
        let handler: P21Handler = P21Handler()!
        aem.setEventHandler(handler, andSelector: "onGetURL:", forEventClass: AEEventClassConstants.kInternetEventClass, andEventID: AEEventIDConstants.kAEGetURL)
        aem.setEventHandler(handler, andSelector: "onOpenDocs:", forEventClass: AEEventClassConstants.kCoreEventClass, andEventID: AEEventIDConstants.kAEOpenDocuments)
        let openOK = workspace.open(URL(string: "https://example.com/file")!)
        let openDoc = workspace.open(URL(fileURLWithPath: appPath))
        print("appleevent=open=\(openOK) doc=\(openDoc) url=\(handler.gotURL) docs=\(handler.gotDoc.hasPrefix("file:///tmp/dw_p21_Demo.app")) dispatched=\(aem.dispatched.count)")

        // ---- drag and drop ----
        w1.isDraggingDestination = true
        w2.isDraggingDestination = true
        let dragSrc = NSView(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
        w2.contentView.addSubview(dragSrc)
        dragSrc.registerForDraggedTypes([.string])
        let it = NSDraggingItem(pasteboardWriter: NSString(utf8String: "payload"))
        it.draggingFrame = CGRect(x: 0, y: 0, width: 10, height: 10)
        let session = dragSrc.beginDraggingSession(with: [it], event: NSEvent(type: .leftMouseDown, location: .zero), source: nil)
        // drop over w1's exclusive area (30, 60)
        let dropTarget = dragSrc._wsEndDrag(at: CGPoint(x: 30, y: 60))
        var dk = [UInt8](repeating: 0, count: 64)
        let dkn = dk.withUnsafeMutableBufferPointer { p in dw_ws_drag_kind(p.baseAddress, p.count) }
        var dd = [UInt8](repeating: 0, count: 64)
        let ddn = dd.withUnsafeMutableBufferPointer { p in dw_ws_drag_data(p.baseAddress, p.count) }
        let droppedKind = String(decoding: dk[0..<max(0, Int(dkn))], as: UTF8.self)
        let droppedData = String(decoding: dd[0..<max(0, Int(ddn))], as: UTF8.self)
        print("dragdrop=targetMatch=\(dropTarget == w1._wsID) kind=\(droppedKind) data=\(droppedData) types=\(dragSrc.registeredDraggedTypes.count) session=\(session.items.count)")

        // ---- close + terminate ----
        w2.close()
        let afterClose = Int(dw_ws_window_count())
        _ = dw_ws_app_terminate(99)
        print("lifecycle=windowsAfterClose=\(afterClose) appsAfterTerminate=\(Int(dw_ws_app_count()))")
        print("P21_TEST_DONE")
    }
}

@_silgen_name("dw_fs_write_file")
func dw_fs_write_file(_ path: UnsafePointer<CChar>, _ data: UnsafePointer<CChar>?, _ len: Int) -> Int32
@_silgen_name("dw_fs_exists")
func dw_fs_exists(_ path: UnsafePointer<CChar>?) -> Int32
@_silgen_name("strlen")
func strlen(_ s: UnsafePointer<CChar>?) -> Int
@_silgen_name("dw_ws_register_app")
func dw_ws_register_app(_ pid: Int32, _ name: UnsafePointer<CChar>?, _ bid: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_ws_app_count")
func dw_ws_app_count() -> Int32
@_silgen_name("dw_ws_app_terminate")
func dw_ws_app_terminate(_ pid: Int32) -> Int32
@_silgen_name("dw_ws_window_count")
func dw_ws_window_count() -> Int32
@_silgen_name("dw_ws_window_info")
func dw_ws_window_info(_ i: Int32, _ out: UnsafeMutablePointer<Int64>?) -> Int32
@_silgen_name("dw_ws_window_title")
func dw_ws_window_title(_ i: Int32, _ buf: UnsafeMutablePointer<UInt8>?, _ cap: Int) -> Int32
@_silgen_name("dw_ws_window_focus")
func dw_ws_window_focus(_ id: UInt64) -> Int32
@_silgen_name("dw_ws_window_minimize")
func dw_ws_window_minimize(_ id: UInt64, _ v: Int32) -> Int32
@_silgen_name("dw_ws_window_zoom")
func dw_ws_window_zoom(_ id: UInt64, _ v: Int32) -> Int32
@_silgen_name("dw_ws_window_fullscreen")
func dw_ws_window_fullscreen(_ id: UInt64, _ v: Int32) -> Int32
@_silgen_name("dw_ws_input")
func dw_ws_input(_ kind: Int32, _ gx: Double, _ gy: Double, _ code: Int32, _ flags: Int32, _ ch: UInt32) -> Int64
@_silgen_name("dw_ws_event_count")
func dw_ws_event_count() -> Int32
@_silgen_name("dw_ws_event_pop")
func dw_ws_event_pop(_ out: UnsafeMutablePointer<Int64>?) -> Int32
@_silgen_name("dw_ws_clipboard_get")
func dw_ws_clipboard_get(_ kind: UnsafePointer<CChar>?, _ buf: UnsafeMutablePointer<UInt8>?, _ cap: Int) -> Int32
@_silgen_name("dw_ws_clipboard_clear")
func dw_ws_clipboard_clear() -> Int32
@_silgen_name("dw_ws_clipboard_set")
func dw_ws_clipboard_set(_ kind: UnsafePointer<CChar>?, _ data: UnsafePointer<CChar>?, _ len: Int) -> Int32
@_silgen_name("dw_ws_menu_count")
func dw_ws_menu_count() -> Int32
@_silgen_name("dw_ws_menu_item_text")
func dw_ws_menu_item_text(_ i: Int32, _ which: Int32, _ buf: UnsafeMutablePointer<UInt8>?, _ cap: Int) -> Int32
@_silgen_name("dw_ws_menu_item_flags")
func dw_ws_menu_item_flags(_ i: Int32) -> Int32
@_silgen_name("dw_ws_cursor_set")
func dw_ws_cursor_set(_ x: Int32, _ y: Int32) -> Int32
@_silgen_name("dw_ws_cursor_get")
func dw_ws_cursor_get(_ out: UnsafeMutablePointer<Int32>?) -> Int32
@_silgen_name("dw_ws_display_add")
func dw_ws_display_add(_ w: Int32, _ h: Int32, _ s: Double, _ name: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_ws_drag_kind")
func dw_ws_drag_kind(_ buf: UnsafeMutablePointer<UInt8>?, _ cap: Int) -> Int32
@_silgen_name("dw_ws_drag_data")
func dw_ws_drag_data(_ buf: UnsafeMutablePointer<UInt8>?, _ cap: Int) -> Int32

func _wsWindowTitleStr(_ i: Int32) -> String {
    var buf = [UInt8](repeating: 0, count: 128)
    let n = buf.withUnsafeMutableBufferPointer { p in dw_ws_window_title(i, p.baseAddress, p.count) }
    if n <= 0 { return "" }
    return String(decoding: buf[0..<min(Int(n), buf.count)], as: UTF8.self)
}

func _wsMenuText(_ i: Int32, _ which: Int32) -> String {
    var buf = [UInt8](repeating: 0, count: 128)
    let n = buf.withUnsafeMutableBufferPointer { p in dw_ws_menu_item_text(i, which, p.baseAddress, p.count) }
    if n <= 0 { return "" }
    return String(decoding: buf[0..<min(Int(n), buf.count)], as: UTF8.self)
}
