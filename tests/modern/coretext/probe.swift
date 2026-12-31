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
        // ---- P2.1: more CoreText surface (fallback, glyph info, text tab, ruby, font manager, run bounds) ----
        let fb = CTFontCreateForString(f, NSString(utf8String: "A"), CFRange(location: 0, length: 1))
        let fbMissing = CTFontCreateForString(f, NSString(utf8String: "\u{2500}"), CFRange(location: 0, length: 1))
        print("fallback=has=\(fb.hasGlyph(forCharacter: 65)) missing=\(fbMissing.fontName != f.fontName || f.hasGlyph(forCharacter: 0x2500))")
        let famFont = CTFontCreateCopyWithFamily(f, 20, nil, NSString(utf8String: "DejaVuSerif"))
        print("copyfamily=name=\(famFont?.fontName ?? "nil") size=\(Int(famFont?.pointSize ?? 0))")
        let gA3 = f.glyphID(forCharacter: 65)
        var vtrans = [CGSize](repeating: .zero, count: 2)
        var vglyphs: [CGGlyph] = [gA3, f.glyphID(forCharacter: 66)]
        vglyphs.withUnsafeBufferPointer { gp in vtrans.withUnsafeMutableBufferPointer { tp in CTFontGetVerticalTranslationsForGlyphs(f, gp.baseAddress!, tp.baseAddress!, 2) } }
        var caretPos = [CGFloat](repeating: 0, count: 4)
        let nCaret = caretPos.withUnsafeMutableBufferPointer { p in CTFontGetLigatureCaretPositions(f, gA3, p.baseAddress!, 4) }
        print("vertical=trans=\(vtrans[0].width != 0 || vtrans[0].height != 0) carets=\(nCaret) pos=\(caretPos[0] > 0)")
        let gi = CTGlyphInfoCreateWithGlyph(gA3, f, NSString(utf8String: "A"))
        let gi2 = CTGlyphInfoCreateWithGlyphName(NSString(utf8String: "B"), f, NSString(utf8String: "B"))
        print("glyphinfo=glyph=\(CTGlyphInfoGetGlyph(gi!) == gA3) name=\(CTGlyphInfoGetGlyphName(gi2!) != nil) coll=\(CTGlyphInfoGetCharacterCollection(gi!).rawValue)")
        let tab = CTTextTabCreate(.center, 100, nil)
        print("texttab=align=\(CTTextTabGetAlignment(tab).rawValue) loc=\(Int(CTTextTabGetLocation(tab))) type=\(CTTextTabGetTypeID() > 0)")
        let ruby = CTRubyAnnotationCreateWithAttributes(.center, .auto, .before, NSString(utf8String: "ふりがな"), NSDictionary())
        print("ruby=text=\(CTRubyAnnotationGetTextForPosition(ruby, .before) != nil) none=\(CTRubyAnnotationGetTextForPosition(ruby, .after) == nil)")
        let fams = CTFontManagerCopyAvailableFontFamilyNames()
        let psn = CTFontManagerCopyAvailablePostScriptNames()
        let urls = CTFontManagerCopyAvailableFontURLs()
        print("fontmgr=fams=\(fams.count > 0) ps=\(psn.count > 0) urls=\(urls.count > 0)")
        let regURL = NSURL.fileURLWithPath(NSString(utf8String: "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf") as AnyObject)
        let regOK = CTFontManagerRegisterFontsForURL(regURL as CFURL, .user, nil)
        let scope = CTFontManagerGetScopeForURL(regURL as CFURL)
        let unregOK = CTFontManagerUnregisterFontsForURL(regURL as CFURL, .user, nil)
        print("fontmgr=register=\(regOK) scope=\(scope == .user) unregister=\(unregOK) supported=\(CTFontManagerIsSupportedFont(regURL as CFURL))")
        let r = hbLine.runs.first!
        var baseAdv = [CGSize](repeating: .zero, count: 5)
        var baseOrig = [CGPoint](repeating: .zero, count: 5)
        baseAdv.withUnsafeMutableBufferPointer { ap in baseOrig.withUnsafeMutableBufferPointer { op in CTRunGetBaseAdvancesAndOrigins(r, CFRange(location: 0, length: 5), ap.baseAddress!, op.baseAddress!) } }
        let imgB = CTRunGetImageBounds(r, nil, CFRange(location: 0, length: 5))
        print("runmore=adv=\(baseAdv[1].width > 0) origin=\(baseOrig[1].x > 0) bounds=\(imgB.width > 10 && imgB.height > 5)")
        var tsFont = CTFontCreateWithName("DejaVuSans", 16, nil)
        let tsAttr = NSAttributedString(string: "Hello typesetter")
        let ts2 = CTTypesetterCreateWithAttributedString(tsAttr as CFAttributedString)
        let tsLen = CTTypesetterSuggestLineBreak(ts2, 0, 100)
        print("typesetter2=len=\(tsLen) width=\(Int(ts2.width)) lines=\(CTTypesetterSuggestLineBreak(ts2, 0, 60))")
        // C-parameter entry points
        let cctx = CGContext(width: 80, height: 40)
        var cLine: CTLine? = nil
        let cAttr = NSAttributedString(string: "Hi")
        cLine = CTLineCreateWithAttributedString(cAttr)
        CTLineDraw(cLine!, cctx)
        var asc: CGFloat = 0, desc: CGFloat = 0, lead: CGFloat = 0
        let cw = CTLineGetTypographicBounds(cLine!, &asc, &desc, &lead)
        let cFrame = CTFramesetterCreateFrame(CTFramesetterCreateWithAttributedString(cAttr as CFAttributedString), CFRange(location: 0, length: 2), CGRect(x: 0, y: 0, width: 80, height: 40), nil)
        let cctx2 = CGContext(width: 80, height: 40)
        CTFrameDraw(cFrame, cctx2)
        let rasterInk = cctx._rasterBuffer().contains { $0 != 0 }
        let cctx3 = CGContext(width: 80, height: 40)
        CTLineDraw(cLine!, in: cctx3, at: CGPoint(x: 4, y: 20))
        let cInk = cctx3._rasterBuffer().contains { $0 != 0 }
        print("cparams=line=\(Int(cw)) asc=\(Int(asc)) desc=\(Int(desc)) frameOps=\(cctx2.ops.count) ink=\(cInk)")
        print("CORETEXT_PROBE_DONE")
    }
}
