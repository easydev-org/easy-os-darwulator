// P1.3 input / IME / hotkeys gate: NSEvent responder chain, menu key
// equivalents (Cmd+Q), NSTrackingArea / mouseEntered-mouseExited, cursor,
// and the evdev input pump (keyboard + mouse -> NSEvent -> responder).
import Foundation
import AppKit
import CoreGraphics

@_silgen_name("dw_fs_write_file")
func _dwWrite(_ path: UnsafePointer<CChar>?, _ data: UnsafeRawPointer?, _ len: Int) -> Int32
@_silgen_name("open")
func _dwOpen(_ path: UnsafePointer<CChar>?, _ flags: Int32, _ mode: Int32) -> Int32
@_silgen_name("dw_ws_ime_set_marked") func wsIMESetMarked(_ text: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_ws_ime_commit") func wsIMECommit(_ text: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_ws_ime_committed_count") func wsIMECommittedCount() -> Int32
@_silgen_name("dw_ws_ime_text") func wsIMEText(_ kind: Int32, _ buf: UnsafeMutablePointer<UInt8>?, _ cap: Int) -> Int32
@_silgen_name("dw_ws_hotkey_fire") func wsHotKeyFire(_ keycode: Int32, _ modifiers: Int32) -> UInt32
@_silgen_name("dw_ws_hotkey_count") func wsHotKeyCount() -> Int32
@_silgen_name("dw_ws_dialog_script") func wsDialogScript(_ kind: Int32, _ action: Int32, _ path: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_ws_dialog_count") func wsDialogCount() -> Int32
@_silgen_name("dw_ws_hotkey_info") func wsHotKeyInfo(_ i: Int32, _ out: UnsafeMutablePointer<Int64>?) -> Int32
@_silgen_name("dw_ws_input") func wsInput(_ kind: Int32, _ gx: Double, _ gy: Double, _ code: Int32, _ flags: Int32, _ ch: UInt32) -> Int64
func openFile(_ path: String) -> Int32 { return path.withCString { _dwOpen($0, 0, 0) } }

func writeEvdev(_ path: String, _ recs: [(UInt16, UInt16, Int32)]) {
    var data = [UInt8]()
    for (ty, code, v) in recs {
        var rec = [UInt8](repeating: 0, count: 24)
        rec[16] = UInt8(ty & 0xff); rec[17] = UInt8(ty >> 8)
        rec[18] = UInt8(code & 0xff); rec[19] = UInt8(code >> 8)
        let uv = UInt32(bitPattern: v)
        rec[20] = UInt8(uv & 0xff); rec[21] = UInt8((uv >> 8) & 0xff)
        rec[22] = UInt8((uv >> 16) & 0xff); rec[23] = UInt8((uv >> 24) & 0xff)
        data.append(contentsOf: rec)
    }
    path.withCString { p in data.withUnsafeBytes { raw in _ = _dwWrite(p, raw.baseAddress, data.count) } }
}

final class KeyView: NSView {
    var log: [String] = []
    override var acceptsFirstResponder: Bool { return true }
    override func keyDown(with event: NSEvent) { log.append("key:\(event.characters ?? "")") }
    override func mouseDown(with event: NSEvent) { log.append("click:\(Int(event.location.x)),\(Int(event.location.y))") }
    override func mouseEntered(with event: NSEvent) { log.append("enter") }
    override func mouseExited(with event: NSEvent) { log.append("exit") }
}

@objc(InputTarget)
final class InputTarget: NSObject {
    var hits = 0
    @objc func onTap(_ sender: AnyObject?) { hits += 1 }
}

@objc(MenuTarget)
final class MenuTarget: NSObject {
    var fired = 0
    @objc func onNew(_ sender: AnyObject?) { fired += 1 }
}

@main
struct InputProbe {
    static func main() {
        let app = NSApplication.sharedApplication()
        let win = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 200, height: 120), styleMask: 1, backing: 0, defer: false)
        win.windowNumber = 42
        let root = NSView(frame: CGRect(x: 0, y: 0, width: 200, height: 120))
        let kv = KeyView(frame: CGRect(x: 10, y: 10, width: 100, height: 60))
        root.addSubview(kv)
        win.setContentView(root)
        win.makeKeyAndOrderFront(nil)
        let target = InputTarget()!
        let btn = NSButton.buttonWithTitle("Go", target: target, action: "onTap:")
        btn.frame = CGRect(x: 120, y: 20, width: 60, height: 30)
        root.addSubview(btn)

        // ---- evdev keyboard + mouse -> NSEvent -> responder chain ----
        let kf = "\(NSTemporaryDirectory())dw_m_input_kbd.evdev"
        let mf = "\(NSTemporaryDirectory())dw_m_input_mouse.evdev"
        writeEvdev(kf, [(1, 30, 1), (0, 0, 0), (1, 30, 0), (0, 0, 0)])
        writeEvdev(mf, [(2, 0, 30), (2, 1, 15), (0, 0, 0), (1, 0x110, 1), (0, 0, 0), (1, 0x110, 0), (0, 0, 0)])
        let pump = _DWInputPump(keyFD: openFile(kf), mouseFD: openFile(mf), mousePosition: CGPoint(x: 40, y: 40))
        app.inputPump = pump
        var seen: [String] = []
        app.eventHandler = { e in seen.append(e.typeName) }
        let n = app.pumpAndDispatch(window: win)
        print("pump1=n=\(n) events=\(seen.joined(separator: ",")) keys=\(kv.log.joined(separator: ",")) btn=\(target.hits) pos=\(Int(pump.mousePosition.x)),\(Int(pump.mousePosition.y))")

        // second batch: click the button at (150,35)
        writeEvdev(mf, [(2, 0, 80), (2, 1, -20), (0, 0, 0), (1, 0x110, 1), (0, 0, 0), (1, 0x110, 0), (0, 0, 0)])
        let pumpB = _DWInputPump(keyFD: -1, mouseFD: openFile(mf), mousePosition: CGPoint(x: 70, y: 55))
        app.inputPump = pumpB
        let n2 = app.pumpAndDispatch(window: win)
        print("pump2=n=\(n2) btn=\(target.hits) pos=\(Int(pumpB.mousePosition.x)),\(Int(pumpB.mousePosition.y))")

        // ---- menu key equivalent: Cmd+Q -> terminate ----
        let mainMenu = NSMenu(title: "Main")
        let appItem = NSMenuItem(title: "Probe", action: nil, keyEquivalent: "")
        let appMenu = NSMenu(title: "Probe")
        let quit = appMenu.addItemWithTitle("Quit", action: "terminate:", keyEquivalent: "q")
        _ = quit
        appItem.submenu = appMenu
        mainMenu.addItem(appItem)
        app.setMainMenu(mainMenu)
        let keyEvent = NSEvent(type: .keyDown, location: .zero, modifierFlags: [.command], timestamp: 0, windowNumber: 42, characters: "q", charactersIgnoringModifiers: "q", isARepeat: false, keyCode: 12, clickCount: 1, buttonNumber: 0)
        let handled = app.performKeyEquivalent(keyEvent)
        print("keyequiv=handled=\(handled) menu=\(mainMenu.items.count)")

        // ---- tracking area + cursor ----
        let ta = NSTrackingArea(rect: CGRect(x: 0, y: 0, width: 50, height: 50), options: [.mouseEnteredAndExited, .activeInKeyWindow], owner: kv, userInfo: nil)
        kv.addTrackingArea(ta)
        print("tracking=areas=\(kv.trackingAreas.count) entered=\(kv.trackingAreas.first != nil)")
        NSCursor.pointingHand.set()
        print("cursor=kind=\(NSCursor.current().kind.rawValue)")

        // ---- window activation / foreground ----
        let w2 = NSWindow(contentRect: CGRect(x: 10, y: 10, width: 100, height: 80), styleMask: 1, backing: 0, defer: false)
        w2.title = "Second"
        w2.makeKeyAndOrderFront(nil)
        print("window=key=\(app.keyWindow === w2) count=\(app.windows.count) firstResponder=\(win.firstResponder != nil)")

        // ---- IME composition (marked text) -> commit into the NSTextView ----
        let tv = NSTextView(frame: CGRect(x: 0, y: 0, width: 180, height: 40), textContainer: nil)
        tv.isEditable = true
        win.contentView.addSubview(tv)
        win.makeKeyAndOrderFront(nil)
        _ = win.makeFirstResponder(tv)
        app.inputPump = nil
        let mark1 = "にほ".withCString { wsIMESetMarked($0) }
        _ = app.pumpAndDispatch(window: win)
        let marked1 = tv.markedText
        let mark2 = "にほん".withCString { wsIMESetMarked($0) }
        _ = app.pumpAndDispatch(window: win)
        let marked2 = tv.markedText
        _ = (mark1, mark2)
        let committed = "日本".withCString { wsIMECommit($0) }
        _ = app.pumpAndDispatch(window: win)
        var ibuf = [UInt8](repeating: 0, count: 64)
        let inN = ibuf.withUnsafeMutableBufferPointer { p in wsIMEText(0, p.baseAddress, p.count) }
        var cbuf = [UInt8](repeating: 0, count: 64)
        let cN = cbuf.withUnsafeMutableBufferPointer { p in wsIMEText(1, p.baseAddress, p.count) }
        let lastCommitted = cN > 0 ? String(decoding: cbuf[0..<Int(cN)], as: UTF8.self) : ""
        print("ime=marked1=\(marked1) marked2=\(marked2) text=\(tv.string) markedAfter=\(tv.markedText) committed=\(wsIMECommittedCount()) last=\(lastCommitted) pendingMarked=\(inN == 0)")

        // ---- global hot keys (RegisterHotKey equivalent) ----
        final class HotTarget: NSObject {
            var hits = 0
            @objc func onHot(_ sender: AnyObject?) { hits += 1 }
        }
        let hotTarget = HotTarget()!
        var fired = 0
        let hkID = dwRegisterHotKey(keycode: 2, modifiers: [.control, .option]) { fired += 1 }
        let hkCount = wsHotKeyCount()
        let hkMods = Int32(bitPattern: UInt32(truncatingIfNeeded: NSEvent.ModifierFlags([.control, .option]).rawValue))
        let hkFire = wsHotKeyFire(2, hkMods)
        var hinfo = [Int64](repeating: 0, count: 4)
        _ = wsHotKeyInfo(0, &hinfo)
        let hkNone = wsHotKeyFire(3, 0)
        _dwHotKeyFiredLog.removeAll()
        let hkOK = hkFire == hkID && hinfo[3] == 1 && hkNone == 0
        _ = hotTarget
        print("hotkey=id=\(hkID != 0) count=\(hkCount) fire=\(hkOK) fired=\(hinfo[3]) none=\(hkNone == 0) unreg=\(dwUnregisterHotKey(hkID)) countAfter=\(wsHotKeyCount())")

        // ---- Alt+F4 closes the key window ----
        let w3 = NSWindow(contentRect: CGRect(x: 20, y: 20, width: 90, height: 70), styleMask: 1, backing: 0, defer: false)
        w3.title = "Closer"
        w3.makeKeyAndOrderFront(nil)
        let before = app.windows.count
        _ = wsInput(7, 0, 0, 0x3d, Int32(bitPattern: UInt32(truncatingIfNeeded: NSEvent.ModifierFlags([.option]).rawValue)), 0)
        _ = app._wsPumpEvents()
        print("altf4=before=\(before) after=\(app.windows.count) closed=\(!app.windows.contains { $0 === w3 })")
        // ---- P1.3 (P1-1): tracking-area hover dispatch + menu key equivalents with modifier masks ----
        let hw = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 200, height: 120), styleMask: 1, backing: 0, defer: false)
        hw.windowNumber = 43
        let hroot = NSView(frame: CGRect(x: 0, y: 0, width: 200, height: 120))
        let hv = KeyView(frame: CGRect(x: 20, y: 20, width: 80, height: 50))
        hroot.addSubview(hv)
        hw.setContentView(hroot)
        hw.makeKeyAndOrderFront(nil)
        let hta = NSTrackingArea(rect: CGRect(x: 0, y: 0, width: 80, height: 50), options: [.mouseEnteredAndExited, .mouseMoved, .activeInKeyWindow], owner: hv, userInfo: nil)
        hv.addTrackingArea(hta)
        // point (30,30) in window coords is inside hv (20..100, 20..70)
        let e1 = _dwWindowDispatchTracking(hw, CGPoint(x: 30, y: 30)) ?? "none"
        let e2 = _dwWindowDispatchTracking(hw, CGPoint(x: 35, y: 35)) ?? "none"
        let e3 = _dwWindowDispatchTracking(hw, CGPoint(x: 150, y: 100)) ?? "none"
        print("hover=enter=\(e1) move=\(e2) exit=\(e3) log=\(hv.log.joined(separator: ","))")

        // menu key equivalent with an explicit modifier mask: Cmd+Shift+N
        let mm = NSMenu(title: "Main2")
        let mItem = NSMenuItem(title: "File", action: nil, keyEquivalent: "")
        let mMenu = NSMenu(title: "File")
        let newItem = mMenu.addItemWithTitle("New", action: "onNew:", keyEquivalent: "n")
        newItem.keyEquivalentModifierMask = [.command, .shift]
        let mt: MenuTarget = MenuTarget()!
        newItem.target = mt
        mItem.submenu = mMenu
        mm.addItem(mItem)
        app.setMainMenu(mm)
        let evShiftCmd = NSEvent(type: .keyDown, location: .zero, modifierFlags: [.command, .shift], timestamp: 0, windowNumber: 43, characters: "N", charactersIgnoringModifiers: "n", isARepeat: false, keyCode: 45, clickCount: 1, buttonNumber: 0)
        let evCmdOnly = NSEvent(type: .keyDown, location: .zero, modifierFlags: [.command], timestamp: 0, windowNumber: 43, characters: "n", charactersIgnoringModifiers: "n", isARepeat: false, keyCode: 45, clickCount: 1, buttonNumber: 0)
        let hitShift = _dwAppPerformKeyEquivalent(app, evShiftCmd)
        let missCmd = _dwMenuPerformKeyEquivalent(mm, evCmdOnly)
        print("keymask=shiftcmd=\(hitShift) cmdonly=\(missCmd) fired=\(mt.fired)")

        // panel completion path: begin() calls the completion handler with the scripted response
        wsDialogScript(0, 1, "/tmp/dw-input-panel.txt")
        let bp = NSOpenPanel.openPanel()
        var gotResp = -1
        bp.begin { r in gotResp = r }
        print("panel=resp=\(gotResp) url=\(bp.url?.path ?? "nil") pending=\(Int(wsDialogCount()))")
        print("INPUT_PROBE_DONE")
    }
}
