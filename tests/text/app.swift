import Foundation
import CoreGraphics
import CoreText

@main
struct Main {
    static func main() {

    let f = CTFont.font(name: "DejaVuSans", size: 32)
    print("font=\(f.fontName) size=\(f.pointSize) glyphs=\(f.numberOfGlyphs > 100) asc=\(f.ascent > 20) desc=\(f.descent > 5)")
    print("adv=\(f.advance(forGlyph: f.glyphID(forCharacter: 65)) > 10) hasA=\(f.hasGlyph(forCharacter: 65)) hasCJK=\(f.hasGlyph(forCharacter: 0x4E2D))")
    let w1 = f.advance(forText: "Hello")
    let w2 = f.advance(forText: "Hello World")
    print("measure=\(w1 > 30) \(w2 > w1) width=\(f.width(of: "Hello"))")
    let line = CTLineCreateWithString("Hello", f)
    print("line=glyphs=\(CTLineGetGlyphCount(line)) w=\(CTLineGetWidth(line)) asc=\(line.typographicBounds.ascent > 20)")

    // rasterize "A" and verify ink in the glyph box + hole in the counter
    let c = CGContext(width: 64, height: 64)
    CTLineDraw(line, in: c, at: CGPoint(x: 4, y: 44))
    var ink = 0
    for y in 0..<64 { for x in 0..<64 {
        if c.rasterPixel(x: x, y: y).a > 0 { ink += 1 }
    }}
    print("raster=ink=\(ink > 100)")
    // measure glyph A ink bounds (no ink outside the expected box)
    var minX = 99, maxX = -1, minY = 99, maxY = -1
    for y in 0..<64 { for x in 0..<64 {
        if c.rasterPixel(x: x, y: y).a > 0 { minX = min(minX, x); maxX = max(maxX, x); minY = min(minY, y); maxY = max(maxY, y) }
    }}
    print("bbox=inrange=\(minX >= 0 && maxX < 64 && minY < 44 && maxY >= 20) h=\(maxY - minY > 10)")

    // multi-run attributed string: red "AB" + blue "CD"
    let attr = NSMutableAttributedString(string: "ABCD")
    let red = NSDictionary()
    red.setObject(CGColor(red: 1, green: 0, blue: 0, alpha: 1), forKey: NSString(utf8String: "NSColor"))
    red.setObject(f, forKey: NSString(utf8String: "NSFont"))
    let blue = NSDictionary()
    blue.setObject(CGColor(red: 0, green: 0, blue: 1, alpha: 1), forKey: NSString(utf8String: "NSColor"))
    blue.setObject(f, forKey: NSString(utf8String: "NSFont"))
    attr.addAttributes(red, range: NSRange(location: 0, length: 2))
    attr.addAttributes(blue, range: NSRange(location: 2, length: 2))
    let aline = CTLineCreateWithAttributedString(attr)
    print("attr=runs=\(aline.runs.count) glyphs=\(aline.glyphCount)")
    let c2 = CGContext(width: 140, height: 64)
    CTLineDraw(aline, in: c2, at: CGPoint(x: 4, y: 44))
    var redPx = 0, bluePx = 0
    for y in 0..<64 { for x in 0..<140 {
        let p = c2.rasterPixel(x: x, y: y)
        if p.a > 128 {
            if p.r > 150 && p.b < 80 { redPx += 1 }
            if p.b > 150 && p.r < 80 { bluePx += 1 }
        }
    }}
    print("attrdraw=red=\(redPx > 50) blue=\(bluePx > 50)")

    // line breaking + frame layout
    let para = "The quick brown fox jumps over the lazy dog"
    let lines = CTTypesetter.breakLines(para, font: f, maxWidth: 150)
    print("wrap=lines=\(lines.count > 2) lines=\(lines)")
    let ps = CTParagraphStyle(alignment: .center)
    let fs = CTFramesetterCreateWithAttributedString(NSAttributedString(string: para), font: f)
    let frame = CTFramesetterCreateFrame(fs, NSRange(location: 0, length: para.count), CGRect(x: 0, y: 0, width: 150, height: 300), ps)
    let origins = CTFrameGetLineOrigins(frame)
    print("frame=lines=\(CTFrameGetLines(frame).count) origins=\(origins.count) centered=\(origins.first.map { $0.x > 0 } ?? false)")
    let c3 = CGContext(width: 160, height: 300)
    CTFrameDraw(frame, in: c3)
    var frameInk = 0
    for y in 0..<300 { for x in 0..<160 { if c3.rasterPixel(x: x, y: y).a > 0 { frameInk += 1 } } }
    print("framedraw=ink=\(frameInk > 500)")

    // outline API returns polygons for 'A' (2 contours: outer + hole)
    let outlines = f.outline(forGlyph: f.glyphID(forCharacter: 65))
    let ptCount = outlines.first?.count ?? 0
print("outline=contours=\(outlines.count) pts=\(ptCount >= 3) total=\(outlines.reduce(0) { $0 + $1.count } > 10)")
    print("CORETEXT_DONE")

    }
}
