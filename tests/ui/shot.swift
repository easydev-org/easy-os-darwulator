import Foundation
import CoreGraphics
import QuartzCore
import AppKit
import SwiftUI
import Observation

@_silgen_name("dw_fs_write_file")
func _dwWriteFile(_ path: UnsafePointer<CChar>?, _ data: UnsafeRawPointer?, _ len: Int) -> Int32

struct DemoAppView: View {
    @State var count = 2
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Darwulator SwiftUI")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.white)
            HStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 6).fill(Color.red).frame(width: 32, height: 32)
                RoundedRectangle(cornerRadius: 6).fill(Color.green).frame(width: 32, height: 32)
                RoundedRectangle(cornerRadius: 6).fill(Color.blue).frame(width: 32, height: 32)
                Text("count=\(count)").foregroundColor(.white)
            }
            HStack(spacing: 8) {
                Button("Increment") { count += 1 }
                Text("tap the button").foregroundColor(Color(red: 0.8, green: 0.85, blue: 1))
            }
            Text("Hello from easyos /dev/fb0")
                .foregroundColor(Color(red: 0.7, green: 0.95, blue: 0.7))
        }
        .padding(12)
        .frame(width: 360, height: 220, alignment: .topLeading)
        .background(LinearGradient(colors: [Color(red: 0.10, green: 0.20, blue: 0.45), Color(red: 0.05, green: 0.10, blue: 0.25)], startPoint: .top, endPoint: .bottom))
    }
}

@main
struct Shot {
    static func main() {
        let W = 360, H = 220 + 28
        let r = _SwiftUIRenderer(width: 360, height: 220)
        let ctx = r.render(DemoAppView())
        let win = NSWindow(contentRect: CGRect(x: 0, y: 0, width: CGFloat(W), height: CGFloat(H)), styleMask: 1, backing: 0, defer: false)
        win.title = "Darwulator"
        let wctx = CGContext(width: W, height: H)
        win.drawTitleBar(in: wctx)
        let winRaster = _CGRaster(width: W, height: H)
        winRaster.render(ops: wctx.ops)
        let contentRaster = _CGRaster(width: 360, height: 220)
        contentRaster.render(ops: ctx.ops)
        // SwiftUI renderer emits top-down rows (row 0 = top of content).
        // Title bar raster rows 0..27 are the top bar (drawn at y=0..28).
        var out = [UInt8](repeating: 0, count: W * H * 4)
        for y in 0..<28 {
            for x in 0..<W {
                let si = (y * W + x) * 4
                let di = (y * W + x) * 4
                out[di] = winRaster.pixels[si]
                out[di + 1] = winRaster.pixels[si + 1]
                out[di + 2] = winRaster.pixels[si + 2]
                out[di + 3] = winRaster.pixels[si + 3]
            }
        }
        for y in 0..<220 {
            let dstRow = 28 + y
            for x in 0..<360 {
                let si = (y * 360 + x) * 4
                let di = (dstRow * W + x) * 4
                out[di] = contentRaster.pixels[si]
                out[di + 1] = contentRaster.pixels[si + 1]
                out[di + 2] = contentRaster.pixels[si + 2]
                out[di + 3] = contentRaster.pixels[si + 3]
            }
        }
        let path = "/tmp/shot.rgba"
        path.withCString { p in
            out.withUnsafeBytes { raw in _ = _dwWriteFile(p, raw.baseAddress, out.count) }
        }
        print("wrote \(out.count) bytes \(W)x\(H)")
    }
}
