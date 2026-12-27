import Foundation
import CoreGraphics
import QuartzCore
import AppKit
import SwiftUI
import Observation

@_silgen_name("dw_fs_write_file")
func _dwWrite(_ path: UnsafePointer<CChar>?, _ data: UnsafeRawPointer?, _ len: Int) -> Int32

func writeEvdev(_ path: String, _ recs: [(UInt16, UInt16, Int32)]) {
    var data = [UInt8]()
    for (ty, code, v) in recs {
        // input_event: u64 sec, u64 usec, u16 type, u16 code, i32 value
        var rec = [UInt8](repeating: 0, count: 24)
        rec[16] = UInt8(ty & 0xff); rec[17] = UInt8(ty >> 8)
        rec[18] = UInt8(code & 0xff); rec[19] = UInt8(code >> 8)
        let uv = UInt32(bitPattern: v)
        rec[20] = UInt8(uv & 0xff); rec[21] = UInt8((uv >> 8) & 0xff)
        rec[22] = UInt8((uv >> 16) & 0xff); rec[23] = UInt8((uv >> 24) & 0xff)
        data.append(contentsOf: rec)
    }
    path.withCString { p in
        data.withUnsafeBytes { raw in _ = _dwWrite(p, raw.baseAddress, data.count) }
    }
}

class KeyView: NSView {
    var log: [String] = []
    override var acceptsFirstResponder: Bool { return true }
    override func keyDown(with event: NSEvent) { log.append("key:\(event.characters ?? "")") }
    override func mouseDown(with event: NSEvent) { log.append("click:\(Int(event.location.x)),\(Int(event.location.y))") }
}

@objc(InputTarget)
class InputTarget: NSObject {
    var hits = 0
    @objc func onTap(_ sender: AnyObject?) { hits += 1 }
}

struct CounterView: View {
    @State var count = 0
    var body: some View {
        VStack(spacing: 8) {
            Text("count=\(count)")
                .foregroundColor(.white)
            Button("Bump") { count += 1 }
        }
        .frame(width: 120, height: 80)
        .background(Color(red: 0.1, green: 0.2, blue: 0.4))
    }
}

struct InputApp: SwiftUI.App {
    var body: some Scene {
        WindowGroup("Input") { CounterView() }
    }
}

@main
struct InputTest {
    static func main() {
        // ---- AppKit: evdev keyboard + mouse -> NSEvent -> responder chain ----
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

        let kf = "/tmp/dw_kbd.evdev"
        let mf = "/tmp/dw_mouse.evdev"
        // keyboard: KEY_A down, SYN, KEY_A up, SYN
        writeEvdev(kf, [(1, 30, 1), (0, 0, 0), (1, 30, 0), (0, 0, 0)])
        // mouse: move (+30,+15) from (40,40) => (70,55); left down; left up
        writeEvdev(mf, [(2, 0, 30), (2, 1, 15), (0, 0, 0), (1, 0x110, 1), (0, 0, 0), (1, 0x110, 0), (0, 0, 0)])
        let pump = _DWInputPump(keyFD: _dwOpenFile(kf), mouseFD: _dwOpenFile(mf), mousePosition: CGPoint(x: 40, y: 40))
        app.inputPump = pump
        var seen: [String] = []
        app.eventHandler = { e in seen.append(e.typeName) }
        let n = app.pumpAndDispatch(window: win)
        print("input1=\(n) events=\(seen.joined(separator: ",")) keys=\(kv.log.joined(separator: ",")) btnHits=\(target.hits) pos=\(Int(pump.mousePosition.x)),\(Int(pump.mousePosition.y))")

        // second mouse batch: click the button at (150,35) => move +80,+(-20) from (70,55)
        writeEvdev(mf, [(2, 0, 80), (2, 1, -20), (0, 0, 0), (1, 0x110, 1), (0, 0, 0), (1, 0x110, 0), (0, 0, 0)])
        let pumpB = _DWInputPump(keyFD: -1, mouseFD: _dwOpenFile(mf), mousePosition: CGPoint(x: 70, y: 55))
        app.inputPump = pumpB
        let n2 = app.pumpAndDispatch(window: win)
        print("input2=\(n2) btnHits=\(target.hits) pos=\(Int(pumpB.mousePosition.x)),\(Int(pumpB.mousePosition.y))")

        // ---- SwiftUI: click Button via evdev -> @State changes -> re-render ----
        let r = _SwiftUIRenderer(width: 120, height: 80)
        let scene = InputApp().body._sceneNode
        let swin = r.renderScene(scene)
        swin.windowNumber = 43
        swin.makeKeyAndOrderFront(nil)
        let ctx0 = r.renderScene(scene)
        _ = ctx0
        print("sui0=\(r.stats.texts.joined(separator: ","))")
        var btns: [NSButton] = []
        func collect(_ v: NSView) { if let b = v as? NSButton { btns.append(b) }; for s in v.subviews { collect(s) } }
        collect(swin.contentView)
        let bf = btns.first
        let bframe = bf?.frame ?? .zero
        print("sui1=btn=\(bf?.title ?? "nil") frame=\(Int(bframe.origin.x)),\(Int(bframe.origin.y)),\(Int(bframe.size.width)),\(Int(bframe.size.height))")
        // compute a mouse delta to hit the button center in window coordinates
        let cx = bframe.midX, cy = bframe.midY
        let start = CGPoint(x: 5, y: 5)
        writeEvdev(mf, [(2, 0, Int32(cx - start.x)), (2, 1, Int32(cy - start.y)), (0, 0, 0), (1, 0x110, 1), (0, 0, 0), (1, 0x110, 0), (0, 0, 0)])
        let pump2 = _DWInputPump(keyFD: -1, mouseFD: _dwOpenFile(mf), mousePosition: start)
        app.inputPump = pump2
        let n3 = app.pumpAndDispatch(window: swin)
        print("sui2=events=\(n3) pos=\(Int(pump2.mousePosition.x)),\(Int(pump2.mousePosition.y))")
        // re-render the same scene: state boxes persist, count should be 1
        _ = r.renderScene(scene)
        print("sui3=\(r.stats.texts.joined(separator: ","))")
        print("INPUT_TEST_DONE")
    }
}

@_silgen_name("open")
func _dwOpen(_ path: UnsafePointer<CChar>?, _ flags: Int32, _ mode: Int32) -> Int32
func _dwOpenFile(_ path: String) -> Int32 {
    return path.withCString { _dwOpen($0, 0, 0) }
}
