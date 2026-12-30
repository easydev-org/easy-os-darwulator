// P1.2 DPI / multi-monitor gate: winsrv display table + NSScreen +
// CGDisplay* + NSWindow.backingScaleFactor.
import Foundation
import AppKit
import CoreGraphics

@_silgen_name("dw_ws_reset") func wsReset()
@_silgen_name("dw_ws_display_add") func wsDisplayAdd(_ w: Int32, _ h: Int32, _ scale: Double, _ name: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_ws_display_count") func wsDisplayCount() -> Int32
@_silgen_name("dw_ws_display_info") func wsDisplayInfo(_ i: Int32, _ out: UnsafeMutablePointer<Int64>?) -> Int32
@_silgen_name("dw_ws_display_set_origin") func wsDisplaySetOrigin(_ i: Int32, _ x: Int32, _ y: Int32) -> Int32
@_silgen_name("dw_ws_display_bounds") func wsDisplayBounds(_ i: Int32, _ out: UnsafeMutablePointer<Int64>?) -> Int32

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
        // Window placed on the Retina display (screen 1) picks scale 2.0.
        let retina = screens.count > 1 ? screens[1] : NSScreen.mainScreen
        let w = NSWindow(contentRect: CGRect(x: retina.frame.origin.x, y: retina.frame.origin.y, width: 320, height: 200), styleMask: 1, backing: 2, defer: false)
        w.title = "DPI"
        w.screenFrame = retina.frame
        print("window=scale=\(w.backingScaleFactor) frame=\(Int(w.frame.width))x\(Int(w.frame.height)) screen=\(Int(retina.frame.width))x\(Int(retina.frame.height))@\(retina.backingScaleFactor)")

        // Multi-monitor layout: secondary display placed to the right of the
        // primary one in the virtual desktop.
        _ = wsDisplaySetOrigin(1, 1024, 0)
        _ = wsDisplaySetOrigin(2, 100, 200)
        let sm = NSScreen.screens
        let f1 = sm[1].frame, f2 = sm[2].frame
        var b1 = [Int64](repeating: 0, count: 4)
        _ = wsDisplayBounds(1, &b1)
        let cgB1 = CGDisplayBounds(2)
        var b2m = [Int64](repeating: 0, count: 4)
        _ = wsDisplayBounds(2, &b2m)
        _ = b2m
        // Pixel sizes = points * backing scale (Retina 1440x900@2 -> 2880x1800).
        let px1 = (CGDisplayPixelsWide(2), CGDisplayPixelsHigh(2))
        let px2 = (CGDisplayPixelsWide(3), CGDisplayPixelsHigh(3))
        print("multimon=scr1=\(Int(f1.origin.x)),\(Int(f1.origin.y)) \(Int(f1.width))x\(Int(f1.height)) scr2=\(Int(f2.origin.x)),\(Int(f2.origin.y)) bounds1=\(b1[0]),\(b1[1]) cgB1=\(Int(cgB1.origin.x)),\(Int(cgB1.size.width))x\(Int(cgB1.size.height)) px1=\(px1.0)x\(px1.1) px2=\(px2.0)x\(px2.1)")

        // NSWindow.screen picks the screen containing the window frame, and
        // backing conversion scales by that screen's backingScaleFactor.
        let wr = NSWindow(contentRect: CGRect(x: 1024 + 20, y: 30, width: 100, height: 50), styleMask: 1, backing: 2, defer: false)
        let scr = wr.screen
        let b2r = wr.backingScaleFactor
        let toB = wr._dwToBacking(CGRect(x: 10, y: 20, width: 30, height: 40))
        let fromB = wr._dwFromBacking(CGRect(x: 20, y: 40, width: 60, height: 80))
        print("winscreen=name=\(scr?.localizedName ?? "nil") scale=\(b2r) toB=\(Int(toB.origin.x)),\(Int(toB.origin.y)),\(Int(toB.size.width))x\(Int(toB.size.height)) fromB=\(Int(fromB.origin.x)),\(Int(fromB.origin.y)),\(Int(fromB.size.width))x\(Int(fromB.size.height))")
        print("DPI_PROBE_DONE")
    }
}
