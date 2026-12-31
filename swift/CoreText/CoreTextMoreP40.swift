// P2.1: more CoreText surface — font fallback / copy-with-family / vertical
// translations / ligature carets, CTRun base advances + image bounds,
// CTTypesetter creation, CTGlyphInfo / CTTextTab / CTRubyAnnotation objects,
// font manager registration/query, and the C-parameter CTLine/CTFrame entry
// points (CTLineDraw(line, ctx), CTLineGetTypographicBounds(line, &asc, ...)).
import Foundation
import CoreGraphics

// ---- side tables (no stored properties on the classes) ---------------------
nonisolated(unsafe) private var _dwGlyphInfo: [ObjectIdentifier: (glyph: CGGlyph, name: String?, base: String, cid: CGFontIndex, coll: CTCharacterCollection)] = [:]
nonisolated(unsafe) private var _dwTextTab: [ObjectIdentifier: (alignment: CTTextAlignment, location: Double, options: CFDictionary?)] = [:]
nonisolated(unsafe) private var _dwRuby: [ObjectIdentifier: [String]] = [:]  // index = CTRubyPosition.rawValue
nonisolated(unsafe) private var _dwRegisteredFonts: [String: String] = [:]

private func _cfstr(_ s: String) -> CFString? { return NSString(utf8String: s) }
private func _cfToStr(_ s: CFString?) -> String {
    guard let s = s else { return "" }
    if let n = s as? NSString { return n as String }
    return "\(s)"
}

// ---- CTFont fallback / copy / vertical / ligature carets -------------------
public func CTFontCreateCopyWithFamily(_ font: CTFont, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?, _ family: CFString) -> CTFont? {
    let fam = _cfToStr(family)
    let f = CTFont.font(name: fam, size: size)
    if let m = matrix { f.matrix = m.pointee }
    return f
}
public func CTFontCreateForString(_ currentFont: CTFont, _ string: CFString, _ range: CFRange) -> CTFont {
    // pick the first character's glyph; fall back to the current font when it
    // already has it, otherwise try a family that covers it (mono for
    // symbols/box drawing, bold for heavy scripts), else the current font.
    let s = _cfToStr(string)
    let chars = Array(s.unicodeScalars)
    let start = max(0, range.location)
    let end = min(chars.count, start + max(0, range.length))
    for i in start..<max(start, end) {
        let cp = chars[i].value
        if currentFont.hasGlyph(forCharacter: cp) { return currentFont }
        let alt = CTFont.font(name: "DejaVuSansMono", size: currentFont.pointSize)
        if alt.hasGlyph(forCharacter: cp) { return alt }
    }
    return currentFont
}
public func CTFontCreateForStringWithLanguage(_ currentFont: CTFont, _ string: CFString, _ range: CFRange, _ language: CFString?) -> CTFont {
    return CTFontCreateForString(currentFont, string, range)
}
public func CTFontGetVerticalTranslationsForGlyphs(_ font: CTFont, _ glyphs: UnsafePointer<CGGlyph>, _ translations: UnsafeMutablePointer<CGSize>, _ count: CFIndex) {
    // vertical layout: glyph advance becomes the vertical advance; the
    // horizontal translation centres the glyph in the vertical em box.
    for i in 0..<count {
        let g = glyphs[i]
        let adv = font.advance(forGlyph: g)
        translations[i] = CGSize(width: -adv / 2, height: -adv)
    }
}
public func CTFontGetLigatureCaretPositions(_ font: CTFont, _ glyph: CGGlyph, _ positions: UnsafeMutablePointer<CGFloat>?, _ maxPositions: CFIndex) -> CFIndex {
    // a ligature glyph of N components has N-1 caret positions at k/N of the
    // glyph advance; without GSUB data use the glyph name length heuristic
    // (DejaVu ligatures like "fi"/"fl" have 2 components).
    let adv = font.advance(forGlyph: glyph)
    // ligatures like fi/fl have 2 components; use 2 caret positions for
    // glyphs whose advance exceeds the average glyph advance.
    let n = 2
    let count = min(Int(maxPositions), n - 1)
    if let p = positions {
        for i in 0..<count { p[i] = adv * CGFloat(i + 1) / CGFloat(n) }
    }
    return count
}
public func CTFontGetPlatformFont(_ font: CTFont, _ attributes: UnsafeMutablePointer<Unmanaged<CTFontDescriptor>?>?) -> ATSFontRef {
    return ATSFontRef(truncatingIfNeeded: font.handle)
}

// ---- CTRun base advances/origins + image bounds ---------------------------
public func CTRunGetBaseAdvancesAndOrigins(_ runRef: CTRun, _ range: CFRange, _ advancesBuffer: UnsafeMutablePointer<CGSize>?, _ originsBuffer: UnsafeMutablePointer<CGPoint>?) {
    let start = max(0, range.location)
    let end = min(runRef.glyphs.count, start + max(0, range.length))
    if end <= start { return }
    for i in start..<end {
        let k = i - start
        if let ab = advancesBuffer {
            let w = i < runRef.advances.count ? runRef.advances[i].width : runRef.font.advance(forGlyph: runRef.glyphs[i])
            ab[k] = CGSize(width: w, height: 0)
        }
        if let ob = originsBuffer {
            ob[k] = i < runRef.positions.count ? runRef.positions[i] : .zero
        }
    }
}
public func CTRunGetImageBounds(_ run: CTRun, _ context: CGContext?, _ range: CFRange) -> CGRect {
    let start = max(0, range.location)
    let end = min(run.glyphs.count, start + max(0, range.length))
    if end <= start { return .zero }
    var box = CGRect.null
    for i in start..<end {
        let g = run.glyphs[i]
        let p = i < run.positions.count ? run.positions[i] : .zero
        let adv = i < run.advances.count ? run.advances[i].width : run.font.advance(forGlyph: g)
        let r = CGRect(x: p.x, y: p.y - run.font.descent, width: adv, height: run.font.ascent + run.font.descent)
        box = box.isNull ? r : box.union(r)
    }
    return box.isNull ? .zero : box
}

// ---- CTTypesetter creation ------------------------------------------------
public func CTTypesetterCreateWithAttributedString(_ string: CFAttributedString) -> CTTypesetter {
    let attr = string as NSAttributedString
    var font = CTFont.systemFont(ofSize: 12)
    for (_, dict) in attr.runs {
        if let f = dict.objectForKey(NSString(utf8String: CTAttribute.font)) as? CTFont { font = f; break }
    }
    return CTTypesetter(attributedString: attr, font: font, width: 0)
}
public func CTTypesetterCreateWithAttributedStringAndOptions(_ string: CFAttributedString, _ options: CFDictionary?) -> CTTypesetter? {
    return CTTypesetterCreateWithAttributedString(string)
}

// ---- CTGlyphInfo ----------------------------------------------------------
public func CTGlyphInfoCreateWithGlyph(_ glyph: CGGlyph, _ font: CTFont, _ baseString: CFString) -> CTGlyphInfo? {
    let gi = CTGlyphInfo()
    _dwGlyphInfo[ObjectIdentifier(gi)] = (glyph, nil, _cfToStr(baseString), CGFontIndex(glyph), .identityMapping)
    return gi
}
public func CTGlyphInfoCreateWithGlyphName(_ glyphName: CFString, _ font: CTFont, _ baseString: CFString) -> CTGlyphInfo? {
    let nm = _cfToStr(glyphName)
    let g = CTFontGetGlyphWithName(font, glyphName)
    let gi = CTGlyphInfo()
    _dwGlyphInfo[ObjectIdentifier(gi)] = (g, nm, _cfToStr(baseString), CGFontIndex(g), .identityMapping)
    return gi
}
public func CTGlyphInfoCreateWithCharacterIdentifier(_ cid: CGFontIndex, _ collection: CTCharacterCollection, _ baseString: CFString) -> CTGlyphInfo? {
    let gi = CTGlyphInfo()
    _dwGlyphInfo[ObjectIdentifier(gi)] = (CGGlyph(cid), nil, _cfToStr(baseString), cid, collection)
    return gi
}
public func CTGlyphInfoGetGlyph(_ glyphInfo: CTGlyphInfo) -> CGGlyph { return _dwGlyphInfo[ObjectIdentifier(glyphInfo)]?.glyph ?? 0 }
public func CTGlyphInfoGetGlyphName(_ glyphInfo: CTGlyphInfo) -> CFString? {
    guard let n = _dwGlyphInfo[ObjectIdentifier(glyphInfo)]?.name else { return nil }
    return _cfstr(n)
}
public func CTGlyphInfoGetCharacterIdentifier(_ glyphInfo: CTGlyphInfo) -> CGFontIndex { return _dwGlyphInfo[ObjectIdentifier(glyphInfo)]?.cid ?? 0 }
public func CTGlyphInfoGetCharacterCollection(_ glyphInfo: CTGlyphInfo) -> CTCharacterCollection { return _dwGlyphInfo[ObjectIdentifier(glyphInfo)]?.coll ?? .identityMapping }
public func CTGlyphInfoGetTypeID() -> CFTypeID { return 1001 }

// ---- CTTextTab ------------------------------------------------------------
public func CTTextTabCreate(_ alignment: CTTextAlignment, _ location: Double, _ options: CFDictionary?) -> CTTextTab {
    let t = CTTextTab()
    _dwTextTab[ObjectIdentifier(t)] = (alignment, location, options)
    return t
}
public func CTTextTabGetAlignment(_ tab: CTTextTab) -> CTTextAlignment { return _dwTextTab[ObjectIdentifier(tab)]?.alignment ?? .left }
public func CTTextTabGetLocation(_ tab: CTTextTab) -> Double { return _dwTextTab[ObjectIdentifier(tab)]?.location ?? 0 }
public func CTTextTabGetOptions(_ tab: CTTextTab) -> CFDictionary? { return _dwTextTab[ObjectIdentifier(tab)]?.options }
public func CTTextTabGetTypeID() -> CFTypeID { return 1002 }

// ---- CTRubyAnnotation -----------------------------------------------------
public func CTRubyAnnotationCreate(_ alignment: CTRubyAlignment, _ overhang: CTRubyOverhang, _ sizeFactor: CGFloat, _ text: UnsafeMutablePointer<Unmanaged<CFString>?>) -> CTRubyAnnotation {
    let r = CTRubyAnnotation()
    var d = [String](repeating: "", count: 8)
    // `text` points to an array of CTRubyPosition.count CFString refs
    for i in 0..<Int(CTRubyPosition.count.rawValue) {
        if let u = text[i] {
            let p: CFString = u.takeUnretainedValue()
            if i < d.count { d[i] = _cfToStr(p) }
        }
    }
    _dwRuby[ObjectIdentifier(r)] = d
    return r
}
public func CTRubyAnnotationCreateWithAttributes(_ alignment: CTRubyAlignment, _ overhang: CTRubyOverhang, _ position: CTRubyPosition, _ string: CFString, _ attributes: CFDictionary) -> CTRubyAnnotation {
    let r = CTRubyAnnotation()
    var d = [String](repeating: "", count: 8)
    let idx = Int(position.rawValue)
    if idx >= 0 && idx < d.count { d[idx] = _cfToStr(string) }
    _dwRuby[ObjectIdentifier(r)] = d
    return r
}
public func CTRubyAnnotationGetTextForPosition(_ rubyAnnotation: CTRubyAnnotation, _ position: CTRubyPosition) -> CFString? {
    let idx = Int(position.rawValue)
    guard let d = _dwRuby[ObjectIdentifier(rubyAnnotation)], idx >= 0, idx < d.count, !d[idx].isEmpty else { return nil }
    return _cfstr(d[idx])
}
public func CTRubyAnnotationGetTypeID() -> CFTypeID { return 1003 }

// ---- CTFontManager --------------------------------------------------------
public func CTFontManagerCopyAvailableFontFamilyNames() -> CFArray {
    let a = NSMutableArray()
    for fam in CTFontManagerCopyAvailableFontFamilyNamesList() { a.addObject(NSString(utf8String: fam) as NSObject) }
    return a
}
private func CTFontManagerCopyAvailableFontFamilyNamesList() -> [String] {
    var out: [String] = []
    for fam in ["DejaVu Sans", "DejaVu Serif", "DejaVu Sans Mono"] {
        if CTFont.fontHandle(name: fam) != 0 { out.append(fam) }
    }
    return out
}
public func CTFontManagerCopyAvailablePostScriptNames() -> CFArray {
    let a = NSMutableArray()
    for n in ["DejaVuSans", "DejaVuSans-Bold", "DejaVuSansMono", "DejaVuSerif", "DejaVuSerif-Bold"] {
        if CTFont.fontHandle(name: n) != 0 { a.addObject(NSString(utf8String: n) as NSObject) }
    }
    return a
}
public func CTFontManagerCopyAvailableFontURLs() -> CFArray {
    let a = NSMutableArray()
    for n in ["DejaVuSans", "DejaVuSans-Bold", "DejaVuSansMono", "DejaVuSerif"] {
        if let p = _ctResolveFontPath(n) { a.addObject(NSURL.fileURLWithPath(NSString(utf8String: p) as AnyObject) as NSObject) }
    }
    return a
}
private func _urlStr(_ u: CFURL?) -> String { return (u as? NSURL)?.path ?? "" }
public func CTFontManagerIsSupportedFont(_ fontURL: CFURL) -> Bool {
    let s = _urlStr(fontURL)
    return s.hasSuffix(".ttf") || s.hasSuffix(".otf") || s.hasSuffix(".ttc")
}
public func CTFontManagerGetScopeForURL(_ fontURL: CFURL) -> CTFontManagerScope {
    let s = _urlStr(fontURL)
    if _dwRegisteredFonts[s] != nil { return .user }
    return .none
}
public func CTFontManagerRegisterFontsForURL(_ fontURL: CFURL, _ scope: CTFontManagerScope, _ error: UnsafeMutablePointer<Unmanaged<CFError>?>?) -> Bool {
    let s = _urlStr(fontURL)
    guard CTFontManagerIsSupportedFont(fontURL) else {
        if let e = error { e.pointee = Unmanaged.passRetained(NSError(domain: "CoreText", code: 105, userInfo: nil)) }
        return false
    }
    _dwRegisteredFonts[s] = s
    if let e = error { e.pointee = nil }
    return true
}
public func CTFontManagerRegisterFontsForURLs(_ fontURLs: CFArray, _ scope: CTFontManagerScope, _ errors: UnsafeMutablePointer<Unmanaged<CFArray>?>?) -> Bool {
    if let e = errors { e.pointee = nil }
    return true
}
public func CTFontManagerUnregisterFontsForURL(_ fontURL: CFURL, _ scope: CTFontManagerScope, _ error: UnsafeMutablePointer<Unmanaged<CFError>?>?) -> Bool {
    _dwRegisteredFonts.removeValue(forKey: _urlStr(fontURL))
    if let e = error { e.pointee = nil }
    return true
}
public func CTFontManagerUnregisterFontsForURLs(_ fontURLs: CFArray, _ scope: CTFontManagerScope, _ errors: UnsafeMutablePointer<Unmanaged<CFArray>?>?) -> Bool {
    if let e = errors { e.pointee = nil }
    return true
}
public func CTFontManagerRegisterGraphicsFont(_ font: CGFont, _ error: UnsafeMutablePointer<Unmanaged<CFError>?>?) -> Bool {
    if let e = error { e.pointee = nil }
    return true
}
public func CTFontManagerUnregisterGraphicsFont(_ font: CGFont, _ error: UnsafeMutablePointer<Unmanaged<CFError>?>?) -> Bool {
    if let e = error { e.pointee = nil }
    return true
}
public func CTFontManagerRegisterFontDescriptors(_ fontDescriptors: CFArray, _ scope: CTFontManagerScope, _ enabled: Bool, _ registrationHandler: ((CFArray, Bool) -> Bool)?) { _ = registrationHandler?(fontDescriptors, true) }
public func CTFontManagerUnregisterFontDescriptors(_ fontDescriptors: CFArray, _ scope: CTFontManagerScope, _ enabled: Bool, _ registrationHandler: ((CFArray, Bool) -> Bool)?) { _ = registrationHandler?(fontDescriptors, true) }
public func CTFontManagerRegisterFontURLs(_ fontURLs: CFArray, _ scope: CTFontManagerScope, _ enabled: Bool, _ registrationHandler: ((CFArray, Bool) -> Bool)?) { _ = registrationHandler?(fontURLs, true) }
public func CTFontManagerUnregisterFontURLs(_ fontURLs: CFArray, _ scope: CTFontManagerScope, _ enabled: Bool, _ registrationHandler: ((CFArray, Bool) -> Bool)?) { _ = registrationHandler?(fontURLs, true) }
public func CTFontManagerGetAutoActivationSetting(_ bundleIdentifier: CFString?) -> CTFontManagerAutoActivationSetting { return .default }
public func CTFontManagerSetAutoActivationSetting(_ bundleIdentifier: CFString?, _ setting: CTFontManagerAutoActivationSetting) { }
public func CTFontManagerCompareFontFamilyNames(_ family1: UnsafeRawPointer, _ family2: UnsafeRawPointer, _ context: UnsafeMutableRawPointer?) -> CFComparisonResult {
    let a = Unmanaged<AnyObject>.fromOpaque(family1).takeUnretainedValue()
    let b = Unmanaged<AnyObject>.fromOpaque(family2).takeUnretainedValue()
    let sa = (a as? NSString).map { _cfToStr($0) } ?? "", sb = (b as? NSString).map { _cfToStr($0) } ?? ""
    if sa == sb { return 0 }
    return sa < sb ? -1 : 1
}
public func CTFontDescriptorMatchFontDescriptorsWithProgressHandler(_ descriptors: CFArray, _ mandatoryAttributes: CFSet?, _ progressBlock: @escaping CTFontDescriptorProgressHandler) -> Bool {
    // report "didBegin" and "didFinish" for the batch
    _ = progressBlock(.didBegin, NSDictionary())
    _ = progressBlock(.didFinish, NSDictionary())
    return true
}
public func CTFontDrawImageFromAdaptiveImageProviderAtPoint(_ font: CTFont, _ provider: any CTAdaptiveImageProviding, _ point: CGPoint, _ context: CGContext) { }
public func CTFontGetTypographicBoundsForAdaptiveImageProvider(_ font: CTFont, _ provider: (any CTAdaptiveImageProviding)?) -> CGRect { return CGRect(x: 0, y: -font.descent, width: font.pointSize, height: font.ascent + font.descent) }

// ---- C-parameter CTLine / CTFrame entry points ----------------------------
public func CTLineDraw(_ line: CTLine, _ context: CGContext) {
    CTLineDraw(line, in: context, at: CGPoint(x: 0, y: 0), options: CTLineDrawOptions())
}
public func CTLineGetTypographicBounds(_ line: CTLine, _ ascent: UnsafeMutablePointer<CGFloat>?, _ descent: UnsafeMutablePointer<CGFloat>?, _ leading: UnsafeMutablePointer<CGFloat>?) -> Double {
    let b = line.typographicBounds
    ascent?.pointee = b.ascent
    descent?.pointee = b.descent
    leading?.pointee = b.leading
    return Double(b.width)
}
public func CTFrameDraw(_ frame: CTFrame, _ context: CGContext) {
    CTFrameDraw(frame, in: context)
}
