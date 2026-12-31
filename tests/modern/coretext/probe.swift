// P2.1 CoreText gate: CTFont metrics / traits / path-for-glyph / bounding
// boxes / CTFontDrawGlyphs, plus the CGFont bridge (CTFontCopyGraphicsFont,
// CTFontCreateWithGraphicsFont, CGFont(name:) and CGFont metrics).
import Foundation
import CoreGraphics
import CoreText

@main
struct CoreTextProbe {
    static func main() {
        let f = CTFontCreateWithName("DejaVuSans", 32, nil)
        print("font=name=\(CTFontCopyPostScriptName(f)) units=\(CTFontGetUnitsPerEm(f)) glyphs=\(CTFontGetGlyphCount(f) > 100) asc=\(Int(CTFontGetAscent(f))) desc=\(Int(CTFontGetDescent(f)))")

        // ---- metrics / matrix / underline ----
        let bb = CTFontGetBoundingBox(f)
        let m = CTFontGetMatrix(f)
        let up = CTFontGetUnderlinePosition(f)
        let ut = CTFontGetUnderlineThickness(f)
        print("metrics=box=\(bb.height > 0) matrix=\(m.isIdentity) underline=\(up < 0 && ut > 0) slant=\(CTFontGetSlantAngle(f))")

        // ---- symbolic traits ----
        let tNormal = CTFontGetSymbolicTraits(f)
        let bold = CTFontCreateWithName("DejaVuSans-Bold", 32, nil)
        let tBold = CTFontGetSymbolicTraits(bold)
        let mono = CTFontCreateWithName("DejaVuSansMono", 32, nil)
        let tMono = CTFontGetSymbolicTraits(mono)
        print("traits=normal=\(tNormal.isEmpty) bold=\(tBold.contains(.traitBold)) italic=\(tBold.contains(.traitItalic)) mono=\(tMono.contains(.traitMonoSpace))")

        // ---- path for glyph ----
        let gA = CTFontGetGlyphWithName(f, NSString(utf8String: "A"))
        let gA2 = f.glyphID(forCharacter: 65)
        let path = CTFontCreatePathForGlyph(f, gA, nil)
        var pathBox = CGRect.null
        if let p = path { pathBox = p.boundingBoxOfPath }
        print("path=glyph=\(gA == gA2 && gA != 0) nonnil=\(path != nil) box=\(pathBox.width > 5 && pathBox.height > 10)")

        // ---- bounding rects for glyphs ----
        var glyphs: [CGGlyph] = [gA, f.glyphID(forCharacter: 66)]
        var rects = [CGRect](repeating: .zero, count: 2)
        let union: CGRect = glyphs.withUnsafeBufferPointer { gp in
            rects.withUnsafeMutableBufferPointer { rp in
                CTFontGetBoundingRectsForGlyphs(f, .horizontal, gp.baseAddress!, rp.baseAddress!, 2)
            }
        }
        print("bounds=union=\(union.width > 10 && union.height > 10) rect0=\(rects[0].height > 10) rect1=\(rects[1].width > 0)")

        // ---- CTFontDrawGlyphs into a context (y-up positions -> ink) ----
        let ctx = CGContext(width: 80, height: 80)
        ctx.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: 1))
        var gs: [CGGlyph] = [gA]
        var pos: [CGPoint] = [CGPoint(x: 10, y: 60)]
        gs.withUnsafeBufferPointer { gp in
            pos.withUnsafeBufferPointer { pp in
                CTFontDrawGlyphs(f, gp.baseAddress!, pp.baseAddress!, 1, ctx)
            }
        }
        let buf = ctx._rasterBuffer()
        var ink = 0
        for i in stride(from: 3, to: buf.count, by: 4) { if buf[i] > 32 { ink += 1 } }
        print("draw=ink=\(ink > 100)")

        // ---- CGFont bridge ----
        let gf = CTFontCopyGraphicsFont(f, nil)
        var adv: [Int32] = [0, 0]
        var ga: [CGGlyph] = [gA, f.glyphID(forCharacter: 66)]
        let advOK: Bool = ga.withUnsafeBufferPointer { gp in adv.withUnsafeMutableBufferPointer { ap in gf.getGlyphAdvances(glyphs: gp.baseAddress!, count: 2, advances: ap.baseAddress!) } }
        let gfName = gf.postScriptName?.utf8String.map { String(cString: $0) } ?? ""
        print("cgfont=name=\(gfName) upem=\(gf.unitsPerEm) glyphs=\(gf.numberOfGlyphs > 100) asc=\(gf.ascent) desc=\(gf.descent) adv=\(advOK && adv[0] > 1000 && adv[1] > 1000)")
        let box = gf.fontBBox
        print("cgbbox=w=\(box.width > 500) h=\(box.height > 1000) stem=\(gf.stemV > 0) italic=\(gf.italicAngle)")

        // CGFont(name:) and CTFontCreateWithGraphicsFont round-trip
        let gf2 = CGFont("DejaVuSans-Bold" as NSString)
        let gf3 = CGFont("NoSuchFont-Zzz" as NSString)
        var f2: CTFont? = nil
        if let g2 = gf2 { f2 = CTFontCreateWithGraphicsFont(g2, 24, nil, nil) }
        let boldTrait = f2.map { CTFontGetSymbolicTraits($0).contains(.traitBold) } ?? false
        print("cginit=bold=\(gf2 != nil && gf2!.numberOfGlyphs > 100) missing=\(gf3 == nil) roundtrip=\(f2 != nil && f2!.pointSize == 24 && boldTrait)")

        // ---- traits / attributes / copy-with-attributes ----
        let traits = CTFontCopyTraits(f)
        let sizeNum = traits.objectForKey(NSString(utf8String: "NSFontSizeAttribute")) as? NSNumber
        let nameAttr = CTFontCopyAttribute(f, NSString(utf8String: "NSFontNameAttribute")) as? NSString
        let f48 = CTFontCreateCopyWithAttributes(f, 48, nil, nil)
        print("attrs=size=\(Int(sizeNum?.doubleValue ?? 0)) name=\(nameAttr.map { String(cString: $0.utf8String!) } ?? "nil") copy=\(f48.pointSize == 48 && f48.fontName == f.fontName)")
        // ---- P2.1: CTLine ranges/truncation/justification + CTFrame info ----
        let line = CTLineCreateWithString("Hello World", f)
        let rng = CTLineGetStringRange(line)
        let off6 = CTLineGetOffsetForStringIndex(line, 6, nil)
        let pen = CTLineGetPenOffsetForFlush(line, 0.5, 400)
        print("lineinfo=range=\(rng.location),\(rng.length) off6=\(off6 > 0) pen=\(Int(pen))")
        let trEnd = CTLineCreateTruncatedLine(line, 80, .end, nil)
        let trMid = CTLineCreateTruncatedLine(line, 80, .middle, CTLineCreateWithString("...", f))
        print("trunc=w=\(trEnd.map { Int($0.width()) } ?? -1) end=\(trEnd?.string ?? "nil") mid=\(trMid?.string ?? "nil")")
        let just = CTLineCreateJustifiedLine(line, 1.0, 400)
        let lb = CTLineGetBoundsWithOptions(line, [])
        print("justify=w=\(just.map { Int($0.width()) } ?? -1) bounds=\(lb.width > 100 && lb.height > 20)")
        let attr = NSAttributedString(string: "one two three four five six seven eight nine ten")
        let fs = CTFramesetterCreateWithAttributedString(attr, font: f)
        let frame = CTFramesetterCreateFrame(fs, NSRange(location: 0, length: attr.length), CGRect(x: 0, y: 0, width: 200, height: 300), nil)
        let fpath = CTFrameGetPath(frame)
        let fr = CTFrameGetStringRange(frame)
        let ts = CTFramesetterGetTypesetter(fs)
        let fs2 = CTFramesetterCreateWithTypesetter(ts)
        print("frameinfo=path=\(Int(fpath.boundingBoxOfPath.width))x\(Int(fpath.boundingBoxOfPath.height)) len=\(fr.length) lines=\(frame.lines.count) typesetter=\(fs2.attributedString.length == attr.length) ver=\(CTGetCoreTextVersion() > 0)")
        // ---- P2.1: CTRun / CTTypesetter / caret / type IDs ----
        let attr2 = NSAttributedString(string: "one two three four five six seven")
        let fs3 = CTFramesetterCreateWithAttributedString(attr2, font: f)
        let ts3 = CTFramesetterGetTypesetter(fs3)
        let n3 = CTTypesetterSuggestLineBreak(ts3, 0, 100)
        let line3 = CTTypesetterCreateLine(ts3, CFRange(location: 0, length: n3))
        let run0 = line3.runs[0]
        var gs3: [CGGlyph] = Array(repeating: 0, count: run0.glyphCount)
        gs3.withUnsafeMutableBufferPointer { p in CTRunGetGlyphs(run0, CFRange(location: 0, length: run0.glyphCount), p.baseAddress!) }
        var pos3 = [CGPoint](repeating: .zero, count: run0.glyphCount)
        pos3.withUnsafeMutableBufferPointer { p in CTRunGetPositions(run0, CFRange(location: 0, length: run0.glyphCount), p.baseAddress!) }
        var adv3 = [CGSize](repeating: .zero, count: run0.glyphCount)
        adv3.withUnsafeMutableBufferPointer { p in CTRunGetAdvances(run0, CFRange(location: 0, length: run0.glyphCount), p.baseAddress!) }
        var asc3: CGFloat = 0, desc3: CGFloat = 0, lead3: CGFloat = 0
        let tw3 = CTRunGetTypographicBounds(run0, CFRange(location: 0, length: run0.glyphCount), &asc3, &desc3, &lead3)
        print("typesetter=n=\(n3) glyphs=\(line3.glyphCount) w=\(Int(line3.width()))")
        print("run=count=\(CTRunGetGlyphCount(run0)) g0=\(gs3[0] != 0) pos=\(pos3[1].x > 0) adv=\(adv3[0].width > 0) tw=\(Int(tw3)) asc=\(Int(asc3)) range=\(CTRunGetStringRange(run0).length)")
        let idx3 = CTLineGetStringIndexForPosition(line3, CGPoint(x: line3.width() / 2, y: 0))
        var caret = 0
        CTLineEnumerateCaretOffsets(line3) { _, _, _, stop in caret += 1; if caret > 100 { stop.pointee = true } }
        print("caret=idx=\(idx3 > 0) count=\(caret)")
        print("typeids=\(CTFrameGetTypeID() != 0 && CTLineGetTypeID() != 0 && CTRunGetTypeID() != 0 && CTTypesetterGetTypeID() != 0)")
        // ---- P2.1: CTParagraphStyle settings (specifier raw values) ----
        let pst = CTParagraphStyleCreate([
            CTParagraphStyleSetting(spec: 0, value: 2),      // alignment center
            CTParagraphStyleSetting(spec: 1, value: 12),     // firstLineHeadIndent
            CTParagraphStyleSetting(spec: 6, value: 4),      // lineBreakMode truncatingTail
            CTParagraphStyleSetting(spec: 7, value: 1.5),    // lineHeightMultiple
            CTParagraphStyleSetting(spec: 8, value: 40),     // max line height
            CTParagraphStyleSetting(spec: 9, value: 20),     // min line height
            CTParagraphStyleSetting(spec: 11, value: 6),     // paragraphSpacing
            CTParagraphStyleSetting(spec: 12, value: 3),     // paragraphSpacingBefore
        ], 8)
        let pstCopy = CTParagraphStyleCreateCopy(pst)
        print("para=align=\(pst.alignment.rawValue) indent=\(Int(pst.firstLineHeadIndent)) break=\(pst.lineBreakMode) mult=\(pst.lineHeightMultiple) min=\(Int(pst.minimumLineHeight)) max=\(Int(pst.maximumLineHeight)) psp=\(Int(pst.paragraphSpacing)) psb=\(Int(pst.paragraphSpacingBefore)) copy=\(pstCopy.alignment.rawValue == pst.alignment.rawValue && pstCopy.lineBreakMode == pst.lineBreakMode)")
        // ---- P2.1: CTFontDescriptor creation/copy + CTFontCollection + paragraph specifier ----
        let dAttrs = NSDictionary()
        dAttrs.setString(NSString(utf8String: "NSFontNameAttribute"), NSString(utf8String: "DejaVuSans-Bold"))
        dAttrs.setNumber(NSString(utf8String: "NSFontSizeAttribute"), NSNumber(double: 20))
        let descA = CTFontDescriptorCreateWithAttributes(dAttrs)
        let dAttrs2 = NSDictionary()
        dAttrs2.setString(NSString(utf8String: "NSFontNameAttribute"), NSString(utf8String: "DejaVuSansMono"))
        let descB = CTFontDescriptorCreateCopyWithAttributes(descA, dAttrs2)
        let coll = CTFontCollectionCreateFromAvailableFonts(nil)
        let collA = CTFontCollectionCreateMatchingFontDescriptors(coll)
        let collFam = CTFontCollectionCreateMatchingFontDescriptorsForFamily(coll, NSString(utf8String: "DejaVuSans-Bold"), nil)
        let mutable = CTFontCollectionCreateMutableCopy(coll)
        let mArr = NSMutableArray()
        mArr.addObject(descA); mArr.addObject(descB)
        CTFontCollectionSetQueryDescriptors(mutable, mArr)
        let collM = CTFontCollectionCreateWithFontDescriptors(mArr, nil)
        let collMDescs = CTFontCollectionCreateMatchingFontDescriptors(collM)
        var specVal: CGFloat = 0
        let okSpec = CTParagraphStyleGetValueForSpecifier(pst, CTParagraphStyleSpecifier(rawValue: 1)!, MemoryLayout<CGFloat>.size, &specVal)
        let okSpec2 = CTParagraphStyleGetValueForSpecifier(pst, CTParagraphStyleSpecifier(rawValue: 8)!, MemoryLayout<CGFloat>.size, &specVal)
        print("fontdesc=name=\(descA.name) size=\(Int(descA.size)) copy=\(descB.name) family=\(CTFontDescriptorCreateCopyWithFamily(descA, NSString(utf8String: "DejaVuSans"))?.name ?? "nil")")
        print("fontcoll=avail=\(collA?.count ?? -1) fam=\(collFam?.count ?? -1) query=\(collMDescs?.count ?? -1) spec=\(okSpec && specVal == 40) spec2=\(okSpec2)")
        // ---- P2.1: HarfBuzz shaping (kerning/ligature-aware CTLine) ----
        let hbLine = CTLineCreateWithStringHarfBuzz("AV To", f)
        let plainLine = CTLineCreateWithString("AV To", f)
        let hbWidth = Double(hbLine.width()), plainWidth = Double(plainLine.width())
        let hbGlyphs = hbLine.runs.first?.glyphs.count ?? 0
        let hbAdv = hbLine.runs.first?.advances.map { Double($0.width) } ?? []
        let hbPos = hbLine.runs.first?.positions.map { Double($0.x) } ?? []
        print("harfbuzz=glyphs=\(hbGlyphs) width=\(Int(hbWidth)) plain=\(Int(plainWidth)) kern=\(hbWidth != plainWidth) adv=\(hbAdv.map { Int($0) }) pos=\(hbPos.map { Int($0) })")
        // ligature: "fi" shapes to fewer glyphs in DejaVu
        let fiHB = CTLineCreateWithStringHarfBuzz("fi", f)
        let fiPlain = CTLineCreateWithString("fi", f)
        print("harfbuzz=fi=\(fiHB.runs.first?.glyphs.count ?? 0) vs \(fiPlain.runs.first?.glyphs.count ?? 0) w=\(Int(fiHB.width()))")
        print("CORETEXT_PROBE_DONE")
    }
}
