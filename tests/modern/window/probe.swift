// P1.0 app assembly gate: NSWindow creation must register with the window
// server immediately (real AppKit gives a window number at init time), so
// apps that create a window without calling makeKeyAndOrderFront/orderFront
// still surface a window (Rectangle's CustomAccessibilityWindow does this).
import Foundation
import AppKit

@_silgen_name("dw_ws_reset") func wsReset()
@_silgen_name("dw_ws_window_count") func wsWindowCount() -> Int32
@_silgen_name("dw_ws_window_title") func wsWindowTitle(_ i: Int32, _ buf: UnsafeMutablePointer<UInt8>?, _ cap: Int) -> Int32

func titleAt(_ i: Int32) -> String {
    var buf = [UInt8](repeating: 0, count: 128)
    let n = buf.withUnsafeMutableBufferPointer { p in wsWindowTitle(i, p.baseAddress, p.count) }
    if n <= 0 { return "" }
    return String(decoding: buf[0..<min(Int(n), buf.count)], as: UTF8.self)
}

@main
struct WindowProbe {
    static func main() {
        wsReset()
        let app = NSApplication.sharedApplication()
        app.appName = "WindowProbe"
        app.finishLaunching()

        // A window is registered at init time, before any ordering call.
        let w = NSWindow(contentRect: CGRect(x: 12, y: 34, width: 321, height: 234), styleMask: 0x17c, backing: 2, defer: false)
        print("created=count=\(Int(wsWindowCount())) title=\(titleAt(0))")
        w.title = "Rectangle"
        print("titled=count=\(Int(wsWindowCount())) title=\(titleAt(0))")
        w.makeKeyAndOrderFront(nil)
        print("front=count=\(Int(wsWindowCount())) title=\(titleAt(0))")
        w.close()
        print("closed=count=\(Int(wsWindowCount()))")
        print("WINDOW_PROBE_DONE")
    }
}
