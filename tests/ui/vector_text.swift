import Foundation
import CoreGraphics
import QuartzCore
import AppKit
import SwiftUI

struct AlignedText: View {
    var body: some View {
        VStack(spacing: 2) {
            Text("Line1\nLine2")
                .font(.system(size: 16))
                .multilineTextAlignment(1)
            Text("Centered")
                .font(.system(size: 16))
                .multilineTextAlignment(1)
        }
        .frame(width: 120, height: 60)
    }
}

func countInk(_ ctx: CGContext, _ rect: CGRect) -> Int {
    var n = 0
    var y = Int(rect.minY)
    while y < Int(rect.maxY) {
        var x = Int(rect.minX)
        while x < Int(rect.maxX) {
            let p = ctx.rasterPixel(x: x, y: y)
            if p.a > 20 { n += 1 }
            x += 1
        }
        y += 1
    }
    return n
}

@main
struct VectorTextTest {
    static func main() {
        // ---- vector glyph strokes: 'A' has an apex at the top centre and
        // two legs at the bottom; an 8x8 bitmap glyph would be blocky, so check
        // the vector shape via diagonal coverage: the top-middle pixel is inked
        // while the top-left corner is empty.
        let c = CGContext(width: 60, height: 60)
        c.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
        c.drawText("A", at: CGPoint(x: 10, y: 10), fontSize: 40, color: CGColor(red: 1, green: 1, blue: 1, alpha: 1))
        let apex = c.rasterPixel(x: 21, y: 12)
        let leftLeg = c.rasterPixel(x: 11, y: 38)
        let corner = c.rasterPixel(x: 10, y: 10)
        let counter = c.rasterPixel(x: 21, y: 38) // interior hole of 'A'
        print("glyph_A=apex=\(apex.a) leg=\(leftLeg.a) corner=\(corner.a) hole=\(counter.a)")

        // ---- diagonal stroke anti-aliasing: the slash '/' covers a diagonal,
        // so at the centre of the cell there should be partial coverage values.
        let d = CGContext(width: 40, height: 40)
        d.drawText("/", at: CGPoint(x: 5, y: 5), fontSize: 30, color: CGColor(red: 1, green: 1, blue: 1, alpha: 1))
        var partial = 0, full = 0
        for y in 0..<40 { for x in 0..<40 {
            let a = d.rasterPixel(x: x, y: y).a
            if a > 10 && a < 245 { partial += 1 } else if a >= 245 { full += 1 }
        }}
        print("slash=partial=\(partial > 20) full=\(full > 10)")

        // ---- multi-line text: two lines produce ink in two vertical bands ----
        let m = CGContext(width: 100, height: 80)
        m.drawText("AB\nCD", in: CGRect(x: 0, y: 0, width: 100, height: 80), fontSize: 16, color: CGColor(red: 1, green: 1, blue: 1, alpha: 1))
        let band1 = countInk(m, CGRect(x: 0, y: 0, width: 100, height: 14))
        let gap = countInk(m, CGRect(x: 0, y: 14, width: 100, height: 3))
        let band2 = countInk(m, CGRect(x: 0, y: 17, width: 100, height: 14))
        print("multiline=band1=\(band1 > 50) gap=\(gap == 0) band2=\(band2 > 50)")

        // ---- SwiftUI multilineTextAlignment(.center) centers each line ----
        let r = _SwiftUIRenderer(width: 120, height: 60)
        let ctx = r.render(AlignedText())
        // "Line1" at size 16: width ~ 5*16*0.55=44 -> centered starts around x=38
        let leftInk = countInk(ctx, CGRect(x: 2, y: 2, width: 30, height: 16))
        let midInk = countInk(ctx, CGRect(x: 36, y: 2, width: 48, height: 16))
        let rightInk = countInk(ctx, CGRect(x: 90, y: 2, width: 28, height: 16))
        print("centered=left=\(leftInk) mid=\(midInk > 20) right=\(rightInk)")
        print("texts=\(r.stats.texts.joined(separator: "|"))")
        print("VECTOR_TEXT_DONE")
    }
}
