import Foundation
import CoreGraphics
import AppKit
import SwiftUI

struct GroupProbe: View {
    var body: some View {
        VStack(spacing: 0) {
            Color.red.frame(width: 10, height: 10).drawingGroup()
            Color.green.frame(width: 10, height: 10).compositingGroup()
        }
        .frame(width: 10, height: 20)
    }
}

struct MaskEdgeProbe: View {
    var body: some View {
        Color.red.frame(width: 20, height: 20).mask(
            HStack(spacing: 0) {
                Color.white.frame(width: 10, height: 20)
                Color.clear.frame(width: 10, height: 20)
            }.frame(width: 20, height: 20)
        )
    }
}

struct TextFitProbe: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("HelloWorld").font(.system(size: 20)).frame(width: 60, height: 24).truncationMode(.tail)
            Text("HelloWorld").font(.system(size: 20)).frame(width: 60, height: 24).truncationMode(.head)
            Text("HelloWorld").font(.system(size: 20)).frame(width: 60, height: 24).truncationMode(.middle)
            Text("WWWW").font(.system(size: 20)).frame(width: 14, height: 24).minimumScaleFactor(0.4)
            Text("It").italic()
        }
        .frame(width: 80, height: 110)
    }
}

struct ContainerProbe: View {
    var body: some View {
        VStack(spacing: 0) {
            Text("A").safeAreaPadding(8)
            Text("B").containerRelativeFrame([.horizontal, .vertical])
        }
        .frame(width: 80, height: 60)
    }
}


struct AlignProbe: View {
    var body: some View {
        Color.red.frame(width: 20, height: 20)
            .overlay(alignment: .topLeading) { Color.blue.frame(width: 5, height: 5) }
            .frame(width: 20, height: 20)
    }
}

struct BgAlignProbe: View {
    var body: some View {
        Color.clear.frame(width: 20, height: 20)
            .background(alignment: .bottomTrailing) { Color.green.frame(width: 5, height: 5) }
            .frame(width: 20, height: 20)
    }
}

struct ZOrderProbe: View {
    var body: some View {
        ZStack {
            Color.red.frame(width: 10, height: 10).zIndex(2)
            Color.blue.frame(width: 10, height: 10).zIndex(0)
        }.frame(width: 10, height: 10)
    }
}

struct AspectProbe: View {
    var body: some View {
        VStack(spacing: 0) {
            Color.red.frame(width: 10, height: 10).aspectRatio(2.0, contentMode: .fit).frame(width: 40, height: 40)
            Color.green.frame(width: 20, height: 10).scaledToFit().frame(width: 40, height: 40)
        }.frame(width: 40, height: 80)
    }
}

@main
struct Main {
    static func main() {
        // 1) Real offscreen filters / blur (each in its own predictable bounds).
        func px<V: View>(_ v: V, _ w: Int, _ h: Int, _ x: Int, _ y: Int) -> (r: UInt8, g: UInt8, b: UInt8, a: UInt8) {
            let r = _SwiftUIRenderer(width: CGFloat(w), height: CGFloat(h))
            let c = r.render(v)
            return c.rasterPixel(x: x, y: y)
        }
        let blurEdge = px(Color.red.frame(width: 20, height: 20).blur(radius: 4), 40, 40, 21, 10)
        let blurCenter = px(Color.red.frame(width: 20, height: 20).blur(radius: 4), 40, 40, 10, 10)
        let inv = px(Color.red.frame(width: 10, height: 10).colorInvert(), 20, 20, 5, 5)
        let gray = px(Color.red.frame(width: 10, height: 10).grayscale(1), 20, 20, 5, 5)
        let mul = px(Color.red.frame(width: 10, height: 10).colorMultiply(.blue), 20, 20, 5, 5)
        let bri = px(Color.black.frame(width: 10, height: 10).brightness(0.5), 20, 20, 5, 5)
        print("filter=blurEdge=\(blurEdge.a > 0 && blurEdge.a < 255) blurCenter=\(blurCenter.r > 240 && blurCenter.a == 255) invert=\(inv.r < 5 && inv.g > 245 && inv.b > 245) gray=\(abs(Int(gray.r) - Int(gray.g)) <= 2 && abs(Int(gray.g) - Int(gray.b)) <= 2 && gray.r > 70 && gray.r < 90) mul=\(mul.r < 5 && mul.g < 5 && mul.b < 5 && mul.a == 255) bri=\(bri.r > 100 && bri.r < 150 && abs(Int(bri.r) - Int(bri.g)) <= 2)")

        let rStats = _SwiftUIRenderer(width: 20, height: 20)
        _ = rStats.render(VStack {
            Color.red.frame(width: 4, height: 4).blur(radius: 3)
            Color.red.frame(width: 4, height: 4).grayscale(0.5).saturation(0.5).contrast(1.2)
            Color.red.frame(width: 4, height: 4).brightness(0.2).colorInvert().colorMultiply(.white).hueRotation(.degrees(30))
        }.frame(width: 20, height: 20))
        print("filter=stats=\(rStats.stats.blurRadii) effects=\(rStats.stats.effectModifiers.sorted()) filters=\(rStats.stats.offscreenFilters)")

        // 2) drawingGroup / compositingGroup / mask.
        let r2 = _SwiftUIRenderer(width: 10, height: 20)
        let c2 = r2.render(GroupProbe())
        print("group=draw=\(r2.stats.drawingGroups) comp=\(r2.stats.compositingGroups) masks=\(r2.stats.softMaskCount) ops=\(c2.ops.contains { $0.name == "fill" })")
        let r2b = _SwiftUIRenderer(width: 20, height: 20)
        let c2b = r2b.render(MaskEdgeProbe())
        let mIn = c2b.rasterPixel(x: 4, y: 10)
        let mOut = c2b.rasterPixel(x: 16, y: 10)
        print("mask=in=\(mIn.r > 200 && mIn.a > 200) out=\(mOut.a == 0)")

        // 3) Text truncation / minimumScaleFactor / italic.
        let r3 = _SwiftUIRenderer(width: 80, height: 110)
        let c3 = r3.render(TextFitProbe())
        let labels = c3.ops.filter { $0.name == "drawTextInRect" }.map { $0.label }
        let sizes = c3.ops.filter { $0.name == "drawTextInRect" }.map { $0.args[4] }
        print("textfit=labels=\(labels)")
        print("textfit=tail=\(labels.count > 0 && labels[0].hasSuffix("\u{2026}") && labels[0].hasPrefix("He")) head=\(labels.count > 1 && labels[1].hasPrefix("\u{2026}") && labels[1].hasSuffix("ld")) mid=\(labels.count > 2 && labels[2].contains("\u{2026}") && labels[2].hasPrefix("H") && labels[2].hasSuffix("ld"))")
        print("textfit=scale=\(sizes.count > 3 && sizes[3] < 20 && sizes[3] > 7) italic=\(r3.stats.italicCount) skew=\(c3.ops.contains { $0.name == "concat" })")

        // 4) safeAreaPadding / containerRelativeFrame layout.
        let r4 = _SwiftUIRenderer(width: 80, height: 60)
        _ = r4.render(ContainerProbe())
        var frames: [String] = []
        func walk(_ n: _VNode) {
            if n.kind == "Text" { frames.append("\(n.props["text"] ?? ""):\(Int(n.frames.first?.minX ?? -1)),\(Int(n.frames.first?.minY ?? -1)),\(Int(n.frames.first?.width ?? -1)),\(Int(n.frames.first?.height ?? -1))") }
            for c in n.children { walk(c) }
        }
        if let root = r4.rootNode { walk(root) }
        print("contain=frames=\(frames.joined(separator: "|"))")

        // 5) SystemFormatStyle real algorithms.
        let epoch = Date(timeIntervalSince1970: 0)
        let off = SystemFormatStyle.DateOffset(to: epoch)
        let sw = SystemFormatStyle.Stopwatch(startingAt: epoch, showsHours: false)
        let tm = SystemFormatStyle.Timer(countingUpIn: epoch...Date(timeIntervalSince1970: 3600))
        print("sysfmt=\(off.format(Date(timeIntervalSince1970: -90)).stringValue) \(sw.format(Date(timeIntervalSince1970: 65)).stringValue) \(tm.format(Date(timeIntervalSince1970: 65)).stringValue)")
        print("sysfmt=in=\(Int(off.input(after: epoch)?.timeIntervalSince(epoch) ?? -999)) \(Int(sw.input(before: epoch)?.timeIntervalSince(epoch) ?? -999)) \(Int(tm.input(after: epoch)?.timeIntervalSince(epoch) ?? -999))")

        // 6) SpatialEventCollection public collection surface.
        let sc = SpatialEventCollection()
        print("spatial=count=\(sc.count) empty=\(sc.isEmpty) gesture=\(SpatialEventGesture().coordinateSpace == .local)")

        // 7) Binding difference.
        let arr: Binding<[Int]> = .constant([1, 2, 3])
        let diff = arr.difference(from: [1, 3]) { a, b in a == b }
        print("binddiff=\(diff.count)")

        // 8) Image(size:renderer:) renders pixels.
        let img = Image(size: CGSize(width: 4, height: 4)) { ctx in
            ctx.fill(Path(CGRect(x: 0, y: 0, width: 2, height: 2)), with: .color(.red))
        }
        var pxOk = false
        if let cg = img.cgImage, cg.pixels.count >= 4 * 4 * 4 {
            let i = (1 * cg.width + 1) * 4
            pxOk = cg.pixels[i] > 200 && cg.pixels[i + 1] < 40
        }
        print("imgrender=\(img.cgImage?.width ?? 0)x\(img.cgImage?.height ?? 0) px=\(pxOk)")

        // 9) overlay/background alignment, zIndex order, aspectRatio/scaledToFit.
        let aov = px(AlignProbe(), 20, 20, 2, 2)
        let ared = px(AlignProbe(), 20, 20, 15, 15)
        let bgr = px(BgAlignProbe(), 20, 20, 17, 17)
        let bgclear = px(BgAlignProbe(), 20, 20, 2, 2)
        let zpx = px(ZOrderProbe(), 10, 10, 5, 5)
        let aspIn = px(AspectProbe(), 40, 80, 20, 20)
        let aspOut = px(AspectProbe(), 40, 80, 20, 5)
        let fitIn = px(AspectProbe(), 40, 80, 20, 60)
        let fitOut = px(AspectProbe(), 40, 80, 20, 45)
        print("align=overlay=\(aov.b > 200 && aov.r < 5) red=\(ared.r > 200 && ared.b < 5) bg=\(bgr.g > 200 && bgr.r < 5) bgclear=\(bgclear.a == 0) z=\(zpx.r > 200 && zpx.b < 5)")
        print("aspect=fit=\(aspIn.r > 200 && aspOut.a == 0) scaled=\(fitIn.g > 200 && fitOut.a == 0)")
        print("P273B_TEST_DONE")
    }
}
