import Foundation
import CoreGraphics
import QuartzCore
import AppKit
import SwiftUI
import Observation

struct DemoView: View {
    @State var count = 3
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Hello Framebuffer")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.white)
            HStack(spacing: 6) {
                Color.red.frame(width: 24, height: 24)
                Color.green.frame(width: 24, height: 24)
                Color.blue.frame(width: 24, height: 24)
                Text("count=\(count)").foregroundColor(.white)
            }
            Button("Tap") { count += 1 }
            Text("Second line").foregroundColor(.white)
        }
        .padding(10)
        .frame(width: 200, height: 140)
        .background(Color(red: 0.1, green: 0.2, blue: 0.4))
    }
}

@_silgen_name("getenv")
func _fbGetenv(_ name: UnsafePointer<CChar>?) -> UnsafePointer<CChar>?

func _fbEnv(_ name: String) -> String? {
    let p = name.withCString { _fbGetenv($0) }
    guard let p = p else { return nil }
    return String(cString: p)
}

@main
struct FBTest {
    static func main() {
        let w = 200
        let h = 140
        // 1. SwiftUI -> CGContext
        let r = _SwiftUIRenderer(width: CGFloat(w), height: CGFloat(h))
        let ctx = r.render(DemoView())
        print("render=\(ctx.width)x\(ctx.height) ops=\(ctx.ops.count) texts=\(r.stats.texts.joined(separator: "|"))")

        // 2. Rasterize
        let px = ctx.rasterPixel(x: 5, y: 5)
        print("raster_bg=\(px.r),\(px.g),\(px.b),\(px.a)")
        let swatch = ctx.rasterPixel(x: 30, y: 30)
        print("raster_has_color=\(swatch.r != swatch.g || swatch.g != swatch.b)")

        // 3. Present to the framebuffer (path override for host tests)
        let fbPath = _fbEnv("DW_FB_PATH") ?? "/dev/fb0"
        guard let fb = CGFramebuffer(path: fbPath) else { print("fb_open=false"); return }
        print("fb=\(fb.width)x\(fb.height) bpp=\(fb.bitsPerPixel) line=\(fb.lineLength)")
        let ok = fb.present(ctx, flipY: true)
        print("present=\(ok)")

        // 4. Read back and verify pixels (top-left = background blue-ish;
        //    red swatch pixel present somewhere in the row band).
        let corner = fb.readPixel(x: 3, y: 3)
        print("read_corner=\(corner.r),\(corner.g),\(corner.b)")
        var foundRed = false
        var foundGreen = false
        var y = 0
        while y < min(fb.height, h) {
            let row = fb.readRow(y: y, count: min(fb.width, w))
            var x = 0
            while x < row.count / 4 {
                let rr = row[x * 4], gg = row[x * 4 + 1], bb = row[x * 4 + 2]
                if rr > 200 && gg < 60 && bb < 60 { foundRed = true }
                if gg > 200 && rr < 60 && bb < 60 { foundGreen = true }
                x += 1
            }
            y += 1
        }
        print("fb_swatches=red:\(foundRed) green:\(foundGreen)")

        // 5. AppKit window snapshot -> framebuffer
        let win = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 60, height: 40), styleMask: 1, backing: 0, defer: false)
        let root = NSView(frame: CGRect(x: 0, y: 0, width: 60, height: 40))
        root.backgroundColor = NSColor.green
        let label = NSTextField.labelWithString("OK")
        label.frame = CGRect(x: 2, y: 2, width: 30, height: 16)
        root.addSubview(label)
        win.setContentView(root)
        let snap = win.snapshot()
        let ok2 = fb.present(snap, flipY: true, x: 0, y: 0)
        let c2 = fb.readPixel(x: 30, y: 30)
        print("fb_appkit=\(ok2) \(c2.r),\(c2.g),\(c2.b)")
        print("FB_TEST_DONE")
    }
}
