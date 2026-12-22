import Foundation
import CoreGraphics
import QuartzCore
import AppKit
import SwiftUI

struct CounterView: View {
    @State var count = 0
    var body: some View {
        VStack(spacing: 8) {
            Text("count=\(count)").foregroundColor(.white)
            Button("Bump") { count += 1 }
        }
        .frame(width: 120, height: 80)
        .background(Color(red: 0.1, green: 0.2, blue: 0.4))
    }
}

@main
struct InputFB {
    static func main() {
        let r = _SwiftUIRenderer(width: 120, height: 80)
        let scene = WindowGroup("Input") { CounterView() }._sceneNode
        let win = r.renderScene(scene)
        win.windowNumber = 1
        win.makeKeyAndOrderFront(nil)
        guard let fb = CGFramebuffer(path: "/dev/fb0") else { print("fb_open=false"); return }
        _ = fb.present(r.rootContext ?? CGContext(width: 120, height: 80), flipY: true)
        print("initial=\(r.stats.texts.joined(separator: ","))")
        var btns: [NSButton] = []
        func collect(_ v: NSView) { if let b = v as? NSButton { btns.append(b) }; for s in v.subviews { collect(s) } }
        collect(win.contentView)
        let bf = btns.first?.frame ?? CGRect(x: 20, y: 8, width: 80, height: 32)
        print("button=\(Int(bf.midX)),\(Int(bf.midY))")
        // Open the virtual evdev devices (linuxserver input-page rings).
        let pump = _DWInputPump.openDefault(mousePosition: CGPoint(x: 4, y: 4))
        let app = NSApplication.sharedApplication()
        app.inputPump = pump
        var iterations = 0
        var clicked = false
        while iterations < 300 && !clicked {
            // Wait for injected events (launcher injector sends moves + click).
            let n = pump.pump(into: app, window: win)
            if n > 0 { _ = app.pumpAndDispatch(window: win) }
            let before = r.stats.texts.joined(separator: ",")
            _ = r.renderScene(scene)
            let after = r.stats.texts.joined(separator: ",")
            if after != before || iterations == 0 {
                if let ctx = r.rootContext { _ = fb.present(ctx, flipY: true) }
            }
            if after.contains("count=1") { clicked = true; break }
            iterations += 1
            NSThread.sleepForTimeInterval(0.05)
        }
        _ = r.renderScene(scene)
        if let ctx = r.rootContext { _ = fb.present(ctx, flipY: true) }
        print("final=\(r.stats.texts.joined(separator: ",")) clicked=\(clicked) iterations=\(iterations) pos=\(Int(pump.mousePosition.x)),\(Int(pump.mousePosition.y))")
        print("INPUT_FB_DONE")
    }
}
