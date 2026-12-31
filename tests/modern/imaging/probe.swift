// P2.1 imaging gate (CoreGraphics side): CGContext fills -> makeImage ->
// RGBA rasterization, CGImage draw into a second context, CGImage from raw
// RGBA pixels.  The ImageIO C surface (PNG/JPEG/GIF/WebP decode + PNG encode)
// is covered by imageio.macho in the same run.sh.
import Foundation
import CoreGraphics
import CoreText
import AppKit

@main
struct ImagingProbe {
    static func main() {
        let w = 8, h = 6
        let ctx = CGContext(width: w, height: h)
        ctx.setFillColor(CGColor(red: 1, green: 0, blue: 0, alpha: 1))
        ctx.fill(CGRect(x: 0, y: 0, width: 4, height: 6))
        ctx.setFillColor(CGColor(red: 0, green: 0, blue: 1, alpha: 1))
        ctx.fill(CGRect(x: 4, y: 0, width: 4, height: 6))
        let img = ctx.makeImage()!
        let buf = ctx._rasterBuffer()
        let ro = (w - 1) * 4
        print("ctx=w=\(img.width) h=\(img.height) bytes=\(buf.count) left=\(buf[0]),\(buf[1]),\(buf[2]),\(buf[3]) right=\(buf[ro]),\(buf[ro+1]),\(buf[ro+2]),\(buf[ro+3])")

        // draw the image into a second context (pixel copy path)
        let dst = CGContext(width: w, height: h)
        dst.draw(img, in: CGRect(x: 0, y: 0, width: CGFloat(w), height: CGFloat(h)))
        let db = dst._rasterBuffer()
        print("draw=left=\(db[0]),\(db[1]),\(db[2]),\(db[3]) right=\(db[ro]),\(db[ro+1]),\(db[ro+2]),\(db[ro+3])")

        // image built from raw RGBA pixels (green block)
        var px = [UInt8](repeating: 0, count: 2 * 2 * 4)
        for i in 0..<4 { px[i * 4] = 0; px[i * 4 + 1] = 255; px[i * 4 + 2] = 0; px[i * 4 + 3] = 255 }
        let raw = CGImage(width: 2, height: 2, rgba: px, label: "green")
        let c3 = CGContext(width: 2, height: 2)
        c3.draw(raw, in: CGRect(x: 0, y: 0, width: 2, height: 2))
        let b3 = c3._rasterBuffer()
        print("raw=w=\(raw.width) h=\(raw.height) px=\(b3[0]),\(b3[1]),\(b3[2]),\(b3[3])")

        // CoreText depth: CTFont -> CTLine -> CTLineDraw into a CGContext and
        // verify glyph ink pixels; CTFramesetter -> CTFrame -> CTFrameDraw.
        let font = CTFontCreateWithName("DejaVuSans", 32, nil)
        let line = CTLineCreateWithString("Hello", font)
        let tb = CTLineGetTypographicBounds(line)
        let tc = CGContext(width: 120, height: 56)
        CTLineDraw(line, in: tc, at: CGPoint(x: 4, y: 40))
        let tbuf = tc._rasterBuffer()
        var ink = 0
        var minX = 120, maxX = -1
        for y in 0..<56 {
            for x in 0..<120 {
                let i = (y * 120 + x) * 4
                if tbuf[i + 3] > 32 {
                    ink += 1
                    if x < minX { minX = x }
                    if x > maxX { maxX = x }
                }
            }
        }
        print("ct=glyphs=\(CTLineGetGlyphCount(line)) width=\(Int(tb.width)) asc=\(Int(tb.ascent)) ink=\(ink > 100) bbox=\(minX >= 0 && maxX < 120 && maxX - minX > 30)")

        let fs = CTFramesetterCreateWithAttributedString(NSAttributedString(string: "The quick brown fox jumps over the lazy dog"), font: font)
        let frame = CTFramesetterCreateFrame(fs, NSRange(location: 0, length: 43), CGRect(x: 0, y: 0, width: 150, height: 200), nil)
        let fc = CGContext(width: 160, height: 200)
        CTFrameDraw(frame, in: fc)
        let fbuf = fc._rasterBuffer()
        var fink = 0
        for i in stride(from: 3, to: fbuf.count, by: 4) { if fbuf[i] > 32 { fink += 1 } }
        print("ctframe=lines=\(CTFrameGetLines(frame).count > 1) origins=\(CTFrameGetLineOrigins(frame).count) ink=\(fink > 300)")
        // P2.1 NSBitmapImageRep: TIFF write/read round trip, PNG, JPEG, RGB TIFF
        let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 2, pixelsHigh: 2, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: "NSCalibratedRGBColorSpace", bytesPerRow: 8, bitsPerPixel: 32)
        rep.setColor(NSColor.red, atX: 0, y: 0)
        rep.setColor(NSColor.green, atX: 1, y: 0)
        rep.setColor(NSColor.blue, atX: 0, y: 1)
        rep.setColor(NSColor.yellow, atX: 1, y: 1)
        let tiff = rep.tiffRepresentation
        var tmagic = 0, rt = 0, rtw = 0, rth = 0, gpx = -1
        if let t = tiff {
            let b = [UInt8](t)
            tmagic = (b.count > 4 && b[0] == 0x49 && b[1] == 0x49 && b[2] == 0x2A && b[3] == 0) ? 1 : 0
            if let r2 = NSBitmapImageRep(data: t) {
                rt = 1; rtw = r2.pixelsWide; rth = r2.pixelsHigh
                if let c = r2.colorAt(x: 1, y: 0) { gpx = Int(c.cgColorValue.components[1] * 255 + 0.5) }
            }
        }
        let pngD = rep.representation(using: 4)
        let jpgD = rep.representation(using: 3)
        let jmagic = (jpgD != nil && jpgD!.count > 2 && jpgD!.bytes[0] == 0xFF && jpgD!.bytes[1] == 0xD8) ? 1 : 0
        let rgbRep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 2, pixelsHigh: 2, bitsPerSample: 8, samplesPerPixel: 3, hasAlpha: false, isPlanar: false, colorSpaceName: "NSCalibratedRGBColorSpace", bytesPerRow: 6, bitsPerPixel: 24)
        let t3 = rgbRep.tiffRepresentation
        print("rep=tiff=\(tiff != nil) magic=\(tmagic) rt=\(rt) \(rtw)x\(rth) g=\(gpx) png=\(pngD != nil) jpeg=\(jmagic) rgb=\(t3 != nil)")
        // NSImage tiffRepresentation → NSBitmapImageRep round trip
        let nsimg = NSImage(cgImage: CGImage(width: 4, height: 4, rgba: [UInt8](repeating: 255, count: 4 * 4 * 4)))
        let nsTiff = nsimg.tiffRepresentation
        var nsrt = 0, nsw = 0, nsh = 0
        if let t = nsTiff, let r = NSBitmapImageRep(data: t) { nsrt = 1; nsw = r.pixelsWide; nsh = r.pixelsHigh }
        print("nsimg=tiff=\(nsTiff != nil) rt=\(nsrt) \(nsw)x\(nsh)")
        // NSImage lockFocus drawing → cgImage, data: from TIFF, representations
        let fimg = NSImage(size: CGSize(width: 8, height: 6))
        fimg.lockFocus()
        NSGraphicsContext.current()?.cg.setFillColor(CGColor(red: 1, green: 0, blue: 0, alpha: 1))
        NSGraphicsContext.current()?.cg.fill(CGRect(x: 0, y: 0, width: 4, height: 6))
        fimg.unlockFocus()
        let fcg = fimg.cgImage
        let fpx = fcg?.pixels.count ?? 0
        let img2 = NSImage(data: tiff!)
        img2?.addRepresentation(rep)
        img2?.addRepresentation(rep)
        img2?.removeRepresentation(rep)
        let bestOK = img2?.bestRepresentation(for: CGRect(x: 0, y: 0, width: 1, height: 1), context: nil, hints: nil) != nil
        fimg.isTemplate = true
        let named = fimg.setName("dwtest")
        print("nsimg2=focus=\(fcg != nil) \(fcg?.width ?? 0)x\(fcg?.height ?? 0) px=\(fpx) data=\(img2 != nil) reps=\(img2?.representations.count ?? -1) best=\(bestOK) template=\(fimg.isTemplate) name=\(fimg.name() ?? "nil") set=\(named)")
        // P2.1 CGContext extras: CMYK fill, stroke(rect,width:), drawPath(using:),
        // shadow without color, addCurve alias, even-odd fill rule
        let xctx = CGContext(width: 20, height: 20)
        xctx.beginPath(); xctx.move(to: CGPoint(x: 2, y: 2)); xctx.addCurve(to: CGPoint(x: 18, y: 2), control1: CGPoint(x: 6, y: 18), control2: CGPoint(x: 14, y: 18))
        xctx.setFillColor(cyan: 1, magenta: 0, yellow: 0, black: 0, alpha: 1); xctx.fillPath(using: .evenOdd)
        xctx.beginPath(); xctx.addRect(CGRect(x: 0, y: 10, width: 3, height: 3)); xctx.setFillColor(red: 0, green: 1, blue: 0, alpha: 1); xctx.drawPath(using: CGPathDrawingMode(rawValue: 3)!)
        xctx.stroke(CGRect(x: 10, y: 10, width: 6, height: 6), width: 2)
        xctx.setShadow(offset: CGSize(width: 1, height: 1), blur: 2)
        let xops = xctx.ops.map { $0.name }
        print("cgextra=curve=\(xops.contains("addCurve")) cmyk=\(xops.contains("setFillColor")) fill=\(xops.filter { $0 == "fillPath" }.count) stroke=\(xops.contains("stroke")) shadow=\(xops.contains("setShadow")) rule=\(xops.contains("setFillRule"))")
        // P2.1 CGContext: drawShading / setFont / showGlyphs / strokeLineSegments / currentPointOfPath
        let gs2 = CGContext(width: 20, height: 20)
        let grad = CGGradient(colorsSpace: nil, colors: [CGColor(red: 1, green: 0, blue: 0, alpha: 1), CGColor(red: 0, green: 0, blue: 1, alpha: 1)], locations: [0, 1])!
        let shading = CGShading(gradient: grad, start: CGPoint(x: 0, y: 0), end: CGPoint(x: 20, y: 0))
        gs2.drawShading(shading)
        let cf = CTFontCreateWithName("DejaVuSans", 18, nil)
        gs2.setFont(CTFontCopyGraphicsFont(cf, nil))
        gs2.setFontSize(18)
        gs2.showGlyphs([cf.glyphID(forCharacter: 65)], at: [CGPoint(x: 4, y: 10)])
        gs2.strokeLineSegments(between: [CGPoint(x: 0, y: 0), CGPoint(x: 5, y: 5), CGPoint(x: 6, y: 6), CGPoint(x: 9, y: 9)])
        gs2.beginPath(); gs2.move(to: CGPoint(x: 3, y: 4)); gs2.addLine(to: CGPoint(x: 7, y: 8))
        let cp = gs2.currentPointOfPath
        let gops = gs2.ops.map { $0.name }
        print("cgextra2=shading=\(gops.contains("linearGradient")) font=\(gops.contains("setFont") && gops.contains("setFontSize")) glyphs=\(gops.contains("showGlyphs")) segs=\(gops.filter { $0 == "strokePath" }.count) cp=\(Int(cp.x)),\(Int(cp.y))")
        print("IMAGING_PROBE_DONE")
    }
}
