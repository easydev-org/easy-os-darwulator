import Foundation
import CoreGraphics
import AppKit
import SwiftUI

struct ContainerBgProbe: View {
    var body: some View {
        Text("cb")
            .frame(width: 20, height: 20)
            .containerBackground(Color.red, for: .automatic)
    }
}

struct MarginsProbe: View {
    var body: some View {
        VStack(spacing: 0) {
            Text("M").contentMargins(10, for: .scrollContent)
            Text("S").scenePadding(.standard)
        }
        .frame(width: 80, height: 80)
    }
}

struct TextFxProbe: View {
    var body: some View {
        VStack(spacing: 0) {
            VStack { Text("TS") }.textScale(.default)
            VStack { Text("ST") }.strikethrough(true, color: .red)
        }
        .frame(width: 120, height: 60)
    }
}

struct TransformProbe: View {
    var body: some View {
        Color.red.frame(width: 10, height: 10)
            .transformEffect(CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: 20, ty: 0))
            .frame(width: 40, height: 40)
    }
}

struct ProjectionProbe: View {
    var body: some View {
        Color.green.frame(width: 10, height: 10)
            .projectionEffect(ProjectionTransform(CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: 0, ty: 20)))
            .frame(width: 40, height: 40)
    }
}

struct Rotation3DProbe: View {
    var body: some View {
        Color.blue.frame(width: 10, height: 10)
            .rotation3DEffect(.degrees(45), axis: (x: 0, y: 0, z: 1))
            .frame(width: 40, height: 40)
    }
}

struct VisualEffectProbe: View {
    var called = Box()
    final class Box { var n = 0 }
    var body: some View {
        Text("VE")
            .visualEffect { _, _ in called.n += 1 }
            .help("hint")
            .symbolEffect(BounceSymbolEffect())
            .frame(width: 60, height: 20)
    }
}

@main
struct Main {
    static func main() {
        func px<V: View>(_ v: V, _ w: Int, _ h: Int, _ x: Int, _ y: Int) -> (r: UInt8, g: UInt8, b: UInt8, a: UInt8) {
            let r = _SwiftUIRenderer(width: CGFloat(w), height: CGFloat(h))
            let c = r.render(v)
            return c.rasterPixel(x: x, y: y)
        }
        let bg = px(ContainerBgProbe(), 20, 20, 1, 1)
        let rbg = _SwiftUIRenderer(width: 20, height: 20)
        _ = rbg.render(ContainerBgProbe())
        print("cbg=red=\(bg.r > 200 && bg.g < 100) count=\(rbg.stats.containerBackgrounds) bgs=\(rbg.stats.backgrounds)")

        let rm = _SwiftUIRenderer(width: 80, height: 80)
        _ = rm.render(MarginsProbe())
        var frames: [String] = []
        func walk(_ n: _VNode) {
            if n.kind == "Text" { frames.append("\(n.props["text"] ?? ""):\(Int(n.frames.first?.minX ?? -1)),\(Int(n.frames.first?.minY ?? -1)),\(Int(n.frames.first?.width ?? -1)),\(Int(n.frames.first?.height ?? -1))") }
            for c in n.children { walk(c) }
        }
        if let root = rm.rootNode { walk(root) }
        print("margins=frames=\(frames.joined(separator: "|"))")

        let rt = _SwiftUIRenderer(width: 120, height: 60)
        let ct = rt.render(TextFxProbe())
        let sizes = ct.ops.filter { $0.name == "drawTextInRect" }.map { $0.args[4] }
        print("textfx=bigger=\(sizes.count > 0 && sizes[0] > 17) scales=\(rt.stats.textScales) strike=\(rt.stats.strikethroughs) stroke=\(ct.ops.contains { $0.name == "stroke" })")

        let tr = px(TransformProbe(), 40, 40, 37, 20)
        let tr0 = px(TransformProbe(), 40, 40, 5, 5)
        print("transform=shifted=\(tr.r > 200 && tr.g < 100) origin=\(tr0.a == 0)")

        let pj = px(ProjectionProbe(), 40, 40, 20, 37)
        let pj0 = px(ProjectionProbe(), 40, 40, 5, 5)
        print("projection=shifted=\(pj.g > 180 && pj.r < 80) origin=\(pj0.a == 0)")

        let rr = _SwiftUIRenderer(width: 40, height: 40)
        let cr = rr.render(Rotation3DProbe())
        print("rot3d=rotate=\(cr.ops.contains { $0.name == "rotate" }) ops=\(rr.stats.transformOps)")

        let rv = _SwiftUIRenderer(width: 60, height: 20)
        _ = rv.render(VisualEffectProbe())
        print("visual=effect=\(rv.stats.visualEffectCalls) help=\(rv.stats.helpTexts) sym=\(rv.stats.symbolEffects)")
        print("P273C_TEST_DONE")
    }
}
