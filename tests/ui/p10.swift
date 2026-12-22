import Foundation
import CoreGraphics
import QuartzCore
import AppKit
import SwiftUI
import Observation

struct SplitProbe: View {
    var body: some View {
        NavigationSplitView {
            VStack { Text("Sidebar"); Text("Item 1") }
        } detail: {
            Text("Detail")
        }
        .frame(width: 300, height: 100)
    }
}

struct TabProbe: View {
    @State var sel = 1
    var body: some View {
        TabView(selection: $sel) {
            Text("Tab0").tag(0)
            Text("Tab1").tag(1)
        }
        .frame(width: 120, height: 40)
    }
}

struct CanvasProbe: View {
    var body: some View {
        Canvas { ctx, size in
            ctx.setFillColor(CGColor(red: 1, green: 0, blue: 0, alpha: 1))
            ctx.fill(CGRect(x: 0, y: 0, width: size.width / 2, height: size.height))
            ctx.setFillColor(CGColor(red: 0, green: 0, blue: 1, alpha: 1))
            ctx.fill(CGRect(x: size.width / 2, y: 0, width: size.width / 2, height: size.height))
        }
        .frame(width: 40, height: 20)
    }
}

struct HStackLayoutProbe: View {
    var body: some View {
        _LayoutContainer(HStackLayout(spacing: 4)) {
            Color.red.frame(width: 10, height: 10)
            Color.green.frame(width: 10, height: 10)
            Color.blue.frame(width: 10, height: 10)
        }
        .frame(width: 100, height: 20)
    }
}

@main
struct P10Test {
    static func main() {
        // NavigationSplitView
        let r1 = _SwiftUIRenderer(width: 300, height: 100)
        let c1 = r1.render(SplitProbe())
        let side = c1.rasterPixel(x: 5, y: 5)
        print("split=texts=\(r1.stats.texts.joined(separator: ",")) sidebar_bg=\(side.r),\(side.g),\(side.b)")

        // TabView selection
        let r2 = _SwiftUIRenderer(width: 120, height: 40)
        _ = r2.render(TabProbe())
        print("tab1=\(r2.stats.texts.joined(separator: ","))")

        // Canvas
        let r3 = _SwiftUIRenderer(width: 40, height: 20)
        let c3 = r3.render(CanvasProbe())
        let left = c3.rasterPixel(x: 5, y: 10)
        let right = c3.rasterPixel(x: 30, y: 10)
        print("canvas=left=\(left.r),\(left.g),\(left.b) right=\(right.r),\(right.g),\(right.b)")

        // Layout protocol
        let r4 = _SwiftUIRenderer(width: 100, height: 20)
        let c4 = r4.render(HStackLayoutProbe())
        let p1 = c4.rasterPixel(x: 5, y: 5)
        let p2 = c4.rasterPixel(x: 19, y: 5)
        let p3 = c4.rasterPixel(x: 33, y: 5)
        if let n = r4.rootNode {
            func dump(_ v: _VNode, _ d: Int) {
                print("layout_dbg \(String(repeating: " ", count: d))\(v.kind) frames=\(v.frames) childRects=\(v.childRects) place=\(v.props["_place"] ?? "-")")
                for c in v.children { dump(c, d + 1) }
            }
            dump(n, 0)
        }
        print("layout=\(p1.r),\(p1.g),\(p1.b) \(p2.r),\(p2.g),\(p2.b) \(p3.r),\(p3.g),\(p3.b)")

        // Traffic light button click (close)
        let app = NSApplication.sharedApplication()
        let win = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 200, height: 120), styleMask: 1, backing: 0, defer: false)
        win.makeKeyAndOrderFront(nil)
        let close = win.standardWindowButton(.closeButton)!
        close.performClick(nil)
        print("traffic_close=visible=\(win.isVisibleValue())")

        // NSImageView drawing
        let iv = NSImageView(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
        iv.image = NSImage(cgImage: CGImage(width: 1, height: 1, rgba: [0, 255, 0, 255], label: "g"))
        let ic = CGContext(width: 20, height: 20)
        iv.renderInto(ic)
        let px = ic.rasterPixel(x: 10, y: 10)
        print("imageview=\(px.r),\(px.g),\(px.b),\(px.a)")
        print("P10_TEST_DONE")
    }
}
