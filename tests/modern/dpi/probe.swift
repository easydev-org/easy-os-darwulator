// P1.2 DPI / multi-monitor gate: winsrv display table + NSScreen +
// CGDisplay* + NSWindow.backingScaleFactor.
import Foundation
import AppKit
import CoreGraphics

@_silgen_name("dw_ws_reset") func wsReset()
@_silgen_name("dw_ws_display_add") func wsDisplayAdd(_ w: Int32, _ h: Int32, _ scale: Double, _ name: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_ws_display_count") func wsDisplayCount() -> Int32
@_silgen_name("dw_ws_display_info") func wsDisplayInfo(_ i: Int32, _ out: UnsafeMutablePointer<Int64>?) -> Int32

@main
struct DpiProbe {
    static func main() {
        wsReset()
        let a = "Built-in Retina".withCString { wsDisplayAdd(1440, 900, 2.0, $0) }
        let b = "External 4K".withCString { wsDisplayAdd(3840, 2160, 1.0, $0) }
        print("displays=count=\(Int(wsDisplayCount())) idx=\(a),\(b)")

        var info = [Int64](repeating: 0, count: 4)
        _ = wsDisplayInfo(0, &info)
        let w0 = info[0], h0 = info[1], s0 = Double(bitPattern: UInt64(bitPattern: info[2]))
        _ = wsDisplayInfo(1, &info)
        let w1 = info[0], h1 = info[1], s1 = Double(bitPattern: UInt64(bitPattern: info[2]))
        _ = wsDisplayInfo(2, &info)
        let w2 = info[0], h2 = info[1], s2 = Double(bitPattern: UInt64(bitPattern: info[2]))
        print("display0=\(w0)x\(h0)@\(s0) display1=\(w1)x\(h1)@\(s1) display2=\(w2)x\(h2)@\(s2)")

        let screens = NSScreen.screens
        print("screens=count=\(screens.count) main=\(Int(NSScreen.mainScreen.frame.width))x\(Int(NSScreen.mainScreen.frame.height)) scale=\(NSScreen.mainScreen.backingScaleFactor)")

        // CGDisplay* C ABI for the main display.
        let main = CGMainDisplayID()
        let bounds = CGDisplayBounds(main)
        let pw = CGDisplayPixelsWide(main)
        let ph = CGDisplayPixelsHigh(main)
        var list = [UInt32](repeating: 0, count: 8)
        var cnt: UInt32 = 0
        let err = CGGetActiveDisplayList(8, &list, &cnt)
        let b2 = CGDisplayBounds(3)
        print("cg=main=\(main) bounds=\(Int(bounds.size.width))x\(Int(bounds.size.height)) pixels=\(pw)x\(ph) active=\(cnt) err=\(err.rawValue) d2=\(Int(b2.size.width))x\(Int(b2.size.height))")

        // Window backing scale follows the screen's scale.
        let w = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 320, height: 200), styleMask: 1, backing: 2, defer: false)
        w.title = "DPI"
        let retina = screens.count > 1 ? screens[1] : NSScreen.mainScreen
        w.screenFrame = retina.frame
        print("window=scale=\(w.backingScaleFactor) frame=\(Int(w.frame.width))x\(Int(w.frame.height)) screen=\(Int(retina.frame.width))x\(Int(retina.frame.height))@\(retina.backingScaleFactor)")
        print("DPI_PROBE_DONE")
    }
}
