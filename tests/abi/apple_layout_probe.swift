// P25.2: Apple @frozen layout + SwiftUI render probe.
// Built with the Apple macOS SDK (x86_64-apple-macos14.0) and run on the real
// macOS 14 guest in tests/macos_vm. Prints MemoryLayout facts for the public
// SwiftUI value types we must match and renders a small SwiftUI view with
// ImageRenderer for an oracle hash. The recorded golden is tests/abi/apple_layouts.json.
import Foundation
import SwiftUI

func ml<T>(_ name: String, _ t: T.Type) {
    print("\(name)=size:\(MemoryLayout<T>.size),align:\(MemoryLayout<T>.alignment),stride:\(MemoryLayout<T>.stride)")
}

@MainActor
func renderHash() -> String {
    let view = VStack(alignment: .leading, spacing: 4) {
        Text("hi").font(.title)
        Button("go") {}
        Color.red.frame(width: 10, height: 10)
    }.padding(8)
    let r = ImageRenderer(content: view)
    r.scale = 1.0
    guard let img = r.cgImage else { return "noimage" }
    let w = img.width, h = img.height
    var buf = [UInt8](repeating: 0, count: w * h * 4)
    let cs = CGColorSpaceCreateDeviceRGB()
    let ctx = CGContext(data: &buf, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                        space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    ctx.draw(img, in: CGRect(x: 0, y: 0, width: w, height: h))
    var hsh: UInt64 = 1469598103934665603
    for b in buf { hsh = (hsh ^ UInt64(b)) &* 1099511628211 }
    return "size=\(w)x\(h),hash=\(hsh),ink=\(buf.filter { $0 > 16 }.count)"
}

@main
struct Probe {
    @MainActor
    static func main() {
        ml("Text", Text.self)
        ml("Color", Color.self)
        ml("Font", Font.self)
        ml("Font.Weight", Font.Weight.self)
        ml("Alignment", Alignment.self)
        ml("HorizontalAlignment", HorizontalAlignment.self)
        ml("VerticalAlignment", VerticalAlignment.self)
        ml("EdgeInsets", EdgeInsets.self)
        ml("Edge.Set", Edge.Set.self)
        ml("Angle", Angle.self)
        ml("Binding<Int>", Binding<Int>.self)
        ml("State<Int>", State<Int>.self)
        ml("AnyView", AnyView.self)
        ml("LocalizedStringKey", LocalizedStringKey.self)
        ml("VStack<TupleView<(Text, Button<Text>)>>", VStack<TupleView<(Text, Button<Text>)>>.self)
        ml("ModifiedContent<Text, _PaddingLayout>", ModifiedContent<Text, _PaddingLayout>.self)
        print("swiftui_render=\(renderHash())")
        print("os=\(ProcessInfo.processInfo.operatingSystemVersionString)")
        print("APPLE_LAYOUT_PROBE_DONE")
    }
}
