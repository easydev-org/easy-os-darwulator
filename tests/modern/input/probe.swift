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
        print("INPUT_PROBE_DONE")
    }
}
