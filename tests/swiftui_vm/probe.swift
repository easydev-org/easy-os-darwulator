// SwiftUI render probe: renders a set of small views with ImageRenderer and
// dumps each as raw RGBA (4-byte LE W, 4-byte LE H, then rows top-down).
import Foundation
import SwiftUI

@_silgen_name("dw_probe_mkdir")
func probe_mkdir(_ p: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_probe_write")
func probe_write(_ p: UnsafePointer<CChar>?, _ buf: UnsafeRawPointer?, _ len: Int) -> Int32
@_silgen_name("getenv")
func probe_getenv(_ name: UnsafePointer<CChar>?) -> UnsafePointer<CChar>?

@MainActor
func renderCase(_ name: String, _ view: some View, _ dir: String) -> String {
    let r = ImageRenderer(content: view)
    r.scale = 1.0
    guard let img = r.cgImage else { return "\(name)=noimage" }
    let w = img.width, h = img.height
    var buf = [UInt8](repeating: 0, count: w * h * 4)
    let cs = CGColorSpaceCreateDeviceRGB()
    let ctx = CGContext(data: &buf, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                        space: cs, bitmapInfo: UInt32(CGImageAlphaInfo.premultipliedLast.rawValue))!
    ctx.draw(img, in: CGRect(x: 0, y: 0, width: CGFloat(w), height: CGFloat(h)))
    var hsh: UInt64 = 1469598103934665603
    for b in buf { hsh = (hsh ^ UInt64(b)) &* 1099511628211 }
    var out = [UInt8](repeating: 0, count: 8 + buf.count)
    out[0] = UInt8(w & 0xff); out[1] = UInt8((w >> 8) & 0xff); out[2] = UInt8((w >> 16) & 0xff); out[3] = UInt8((w >> 24) & 0xff)
    out[4] = UInt8(h & 0xff); out[5] = UInt8((h >> 8) & 0xff); out[6] = UInt8((h >> 16) & 0xff); out[7] = UInt8((h >> 24) & 0xff)
    for i in 0..<buf.count { out[8 + i] = buf[i] }
    let path = dir + "/" + name + ".rgba"
    let _ = path.withCString { p in out.withUnsafeBytes { raw in probe_write(p, raw.baseAddress, out.count) } }
    return "\(name)=\(w)x\(h),hash=\(hsh),ink=\(buf.filter { $0 > 16 }.count)"
}

@main
struct Probe {
    @MainActor
    static func main() {
        let envp = probe_getenv("DW_PROBE_OUT")
        let dir = envp != nil ? String(cString: envp!) : "/tmp/dw_swiftui_probe"
        let _ = dir.withCString { probe_mkdir($0) }
        // 1: the original P25 oracle case
        print(renderCase("oracle", VStack(alignment: .leading, spacing: 4) {
            Text("hi").font(.title)
            Button("go") {}
            Color.red.frame(width: 10, height: 10)
        }.padding(8), dir))
        // 2: text metrics
        print(renderCase("text", Text("Hello SwiftUI").font(.system(size: 17)), dir))
        // 3: stack + padding + frame
        print(renderCase("stack", VStack(spacing: 6) {
            Text("One")
            Text("Two")
            RoundedRectangle(cornerRadius: 4).fill(Color.blue).frame(width: 40, height: 20)
        }.padding(10), dir))
        // 4: color rect
        print(renderCase("color", Color(red: 0.2, green: 0.4, blue: 0.6).frame(width: 30, height: 20), dir))
        // 5: gradient
        print(renderCase("gradient", LinearGradient(colors: [.red, .blue], startPoint: .top, endPoint: .bottom).frame(width: 20, height: 20), dir))
        // 6: hstack with spacing
        print(renderCase("hstack", HStack(spacing: 4) {
            Color.red.frame(width: 8, height: 8)
            Color.green.frame(width: 8, height: 8)
            Color.blue.frame(width: 8, height: 8)
        }.padding(2), dir))
        // 7: overlay / background
        print(renderCase("overlay", Text("X").frame(width: 24, height: 24).background(Color.yellow).overlay(Rectangle().fill(Color.red).frame(width: 8, height: 8)), dir))
        // 8: .title font (large title = 28pt) to calibrate text metrics
        print(renderCase("title", Text("hi").font(.title), dir))
        // 9: default body font text
        print(renderCase("body", Text("hi"), dir))
        // 10: padded leading stack (no controls) — layout golden
        print(renderCase("padded", VStack(alignment: .leading, spacing: 4) {
            Text("hi").font(.title)
            Color.red.frame(width: 10, height: 10)
        }.padding(8), dir))
        // 11: rounded rectangle (corner AA)
        print(renderCase("roundrect", RoundedRectangle(cornerRadius: 6).fill(Color.blue).frame(width: 24, height: 16), dir))
        // S6 coverage: containers, navigation, tab, modal, canvas
        print(renderCase("list", List {
            Text("Row A")
            Text("Row B")
            Text("Row C")
        }.frame(width: 120, height: 90), dir))
        print(renderCase("scroll", ScrollView {
            VStack(spacing: 2) {
                Color.red.frame(width: 30, height: 10)
                Color.green.frame(width: 30, height: 10)
                Color.blue.frame(width: 30, height: 10)
                Color.yellow.frame(width: 30, height: 10)
            }
        }.frame(width: 40, height: 24), dir))
        print(renderCase("nav", NavigationStack {
            VStack(spacing: 4) {
                Text("Home").font(.headline)
                NavigationLink("Detail") { Text("Detail Page") }
            }.navigationTitle("Title")
        }.frame(width: 100, height: 80), dir))
        print(renderCase("tab", TabView {
            Text("Tab One").tabItem { Text("One") }
            Text("Tab Two").tabItem { Text("Two") }
        }.frame(width: 120, height: 90), dir))
        print(renderCase("sheet", VStack { Text("Base") }.frame(width: 80, height: 60).sheet(isPresented: .constant(true)) { VStack { Text("Sheet") }.padding(8).frame(width: 60, height: 40) }, dir))
        print(renderCase("canvas", Canvas { ctx, size in
            ctx.fill(Path(CGRect(x: 2, y: 2, width: 10, height: 10)), with: .color(.red))
            ctx.fill(Path(CGRect(x: 12, y: 12, width: 8, height: 8)), with: .color(.blue))
        }.frame(width: 30, height: 30), dir))
        // S6: richer coverage cases
        print(renderCase("vstack_align", VStack(alignment: .trailing, spacing: 8) {
            Text("Alpha")
            Text("Beta").font(.headline)
            Color.orange.frame(width: 20, height: 10)
        }.padding(6), dir))
        print(renderCase("zstack", ZStack {
            Color.blue.frame(width: 30, height: 30)
            Color.yellow.frame(width: 16, height: 16)
            RoundedRectangle(cornerRadius: 3).fill(Color.red).frame(width: 8, height: 8)
        }, dir))
        print(renderCase("gradient_radial", RadialGradient(colors: [.white, .blue], center: .center, startRadius: 0, endRadius: 12).frame(width: 24, height: 24), dir))
        print(renderCase("opacity", ZStack {
            Color.red.frame(width: 20, height: 20)
            Color.blue.opacity(0.5).frame(width: 20, height: 20)
        }, dir))
        print(renderCase("text_styles", VStack(alignment: .leading, spacing: 2) {
            Text("Title").font(.title2)
            Text("Headline").font(.headline)
            Text("Body")
            Text("Caption").font(.caption)
        }, dir))
        print(renderCase("geometry", GeometryReader { g in
            Color.purple.frame(width: g.size.width / 2, height: g.size.height / 2)
        }.frame(width: 40, height: 40), dir))
        print(renderCase("clip", Color.red.frame(width: 30, height: 30).clipShape(RoundedRectangle(cornerRadius: 8)), dir))
        print(renderCase("spacer", HStack(spacing: 0) {
            Color.red.frame(width: 10, height: 10)
            Spacer(minLength: 0)
            Color.blue.frame(width: 10, height: 10)
        }.frame(width: 60, height: 10), dir))
        print("APPLE_RENDER_PROBE_DONE")
    }
}
