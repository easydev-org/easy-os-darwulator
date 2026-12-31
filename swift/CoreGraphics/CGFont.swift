// P2.1: CGFont backed by the TrueType engine in libsystem `text_shims`
// (dw_ct_font_create_path / dw_ct_font_units / dw_ct_font_ascent ... /
// dw_ct_font_outline).  All per-instance state lives in the side table
// `_cgFontData` (CGFont is a prebuilt class; we must not add stored
// properties to it).

@_silgen_name("dw_ct_font_create_path")
private func _cgFontCreatePath(_ path: UnsafePointer<CChar>?) -> Int
@_silgen_name("dw_ct_font_units")
private func _cgFontUnits(_ h: Int) -> Double
@_silgen_name("dw_ct_font_ascent")
private func _cgFontAscent(_ h: Int) -> Double
@_silgen_name("dw_ct_font_descent")
private func _cgFontDescent(_ h: Int) -> Double
@_silgen_name("dw_ct_font_linegap")
private func _cgFontLineGap(_ h: Int) -> Double
@_silgen_name("dw_ct_font_num_glyphs")
private func _cgFontNumGlyphs(_ h: Int) -> Int
@_silgen_name("dw_ct_font_glyph_id")
private func _cgFontGlyphID(_ h: Int, _ cp: UInt32) -> UInt16
@_silgen_name("dw_ct_font_advance")
private func _cgFontAdvance(_ h: Int, _ gid: UInt16) -> Double
@_silgen_name("dw_ct_font_outline")
private func _cgFontOutline(_ h: Int, _ gid: UInt16, _ xy: UnsafeMutablePointer<Double>?, _ cap: Int,
                            _ ends: UnsafeMutablePointer<Int32>?, _ endsCap: Int) -> Int

struct _CGFontData {
    var handle: Int = 0
    var name: String = ""
    var units: Double = 1000
    var ascent: Double = 800
    var descent: Double = -200
    var leading: Double = 0
    var numGlyphs: Int = 0
    var italic: Bool = lenientItalic
    var bold: Bool = lenientBold
}
private let lenientItalic = false
private let lenientBold = false

nonisolated(unsafe) var _cgFontData: [ObjectIdentifier: _CGFontData] = [:]
private let _cgFontLock = NSRecursiveLock()

/// Resolve a PostScript name to a font file (same policy as CoreText's
/// CTFont resolver; CoreGraphics cannot import CoreText).
func _cgFontResolvePath(_ name: String) -> String? {
    let lower = name.lowercased()
    let known = ["dejavu", "helvetica", "arial", "sans", "serif", "mono", "courier", "times", "menlo", "system", ".sf", "sfns"]
    if !known.contains(where: { lower.contains($0) }) { return nil }
    let wantBold = lower.contains("bold") || lower.contains("heavy") || lower.contains("black")
    let wantMono = lower.contains("mono") || lower.contains("courier") || lower.contains("menlo")
    let wantSerif = lower.contains("serif") || lower.contains("times")
    let wantOblique = lower.contains("italic") || lower.contains("oblique")
    let dir = "/usr/share/fonts/truetype/dejavu/"
    if wantMono {
        if wantBold && wantOblique { return dir + "DejaVuSansMono-BoldOblique.ttf" }
        if wantBold { return dir + "DejaVuSansMono-Bold.ttf" }
        if wantOblique { return dir + "DejaVuSansMono-Oblique.ttf" }
        return dir + "DejaVuSansMono.ttf"
    }
    if wantSerif {
        if wantBold { return dir + "DejaVuSerif-Bold.ttf" }
        return dir + "DejaVuSerif.ttf"
    }
    if wantBold { return dir + "DejaVuSans-Bold.ttf" }
    return dir + "DejaVuSans.ttf"
}

func _cgFontLoad(handle: Int, name: String) -> _CGFontData {
    var d = _CGFontData()
    d.handle = handle
    d.name = name
    let u = _cgFontUnits(handle)
    d.units = u > 0 ? u : 1000
    d.ascent = _cgFontAscent(handle)
    d.descent = _cgFontDescent(handle)
    d.leading = _cgFontLineGap(handle)
    d.numGlyphs = _cgFontNumGlyphs(handle)
    let lower = name.lowercased()
    d.italic = lower.contains("italic") || lower.contains("oblique")
    d.bold = lower.contains("bold") || lower.contains("heavy") || lower.contains("black")
    return d
}

/// Internal factory used by CoreText (`CTFontCopyGraphicsFont`).
public func _cgFontMake(handle: Int, name: String) -> CGFont {
    let f = CGFont()
    _cgFontData[ObjectIdentifier(f)] = _cgFontLoad(handle: handle, name: name)
    return f
}
public func _cgFontHandle(_ font: CGFont) -> Int { return _cgFontData[ObjectIdentifier(font)]?.handle ?? 0 }
public func _cgFontNameFor(_ font: CGFont) -> String { return _cgFontData[ObjectIdentifier(font)]?.name ?? "" }

func _cgFontInfo(_ f: CGFont) -> _CGFontData {
    if let d = _cgFontData[ObjectIdentifier(f)] { return d }
    return _CGFontData(handle: 0, name: "", units: 1000, ascent: 800, descent: -200, leading: 0, numGlyphs: 0, italic: false, bold: false)
}

func _cgMakeFontObject(_ name: String) -> CGFont? {
    _cgFontLock.lock(); defer { _cgFontLock.unlock() }
    let pathOpt = _cgFontResolvePath(name)
    let path: String = pathOpt ?? ""
    let base = path.split(separator: "/").last.map(String.init) ?? path
    for c in ["/dw/fonts/" + base, path] {
        let h = c.withCString { _cgFontCreatePath($0) }
        if h != 0 { return _cgFontMake(handle: h, name: name) }
    }
    return nil
}

/// Glyph outline as font-unit polygons.
func _cgGlyphOutline(_ h: Int, _ gid: UInt16) -> [[CGPoint]] {
    if h == 0 { return [] }
    let n = _cgFontOutline(h, gid, nil, 0, nil, 0)
    if n == 0 { return [] }
    var xy = [Double](repeating: 0, count: n * 2)
    var ends = [Int32](repeating: 0, count: 1024)
    _ = _cgFontOutline(h, gid, &xy, n, &ends, 1024)
    var polys: [[CGPoint]] = []
    var start = 0
    for e in ends {
        let end = Int(e)
        if end <= start { continue }
        var poly: [CGPoint] = []
        for i in start..<end {
            poly.append(CGPoint(x: CGFloat(xy[i * 2]), y: CGFloat(xy[i * 2 + 1])))
        }
        polys.append(poly)
        start = end
    }
    return polys
}

func _cgGlyphBox(_ h: Int, _ gid: UInt16) -> CGRect {
    var minX = Double.greatestFiniteMagnitude, minY = Double.greatestFiniteMagnitude
    var maxX = -Double.greatestFiniteMagnitude, maxY = -Double.greatestFiniteMagnitude
    var any = false
    for poly in _cgGlyphOutline(h, gid) {
        for p in poly {
            any = true
            let x = Double(p.x), y = Double(p.y)
            if x < minX { minX = x }
            if x > maxX { maxX = x }
            if y < minY { minY = y }
            if y > maxY { maxY = y }
        }
    }
    if !any { return .zero }
    return CGRect(x: CGFloat(minX), y: CGFloat(minY), width: CGFloat(maxX - minX), height: CGFloat(maxY - minY))
}

// ---- CGFont instance properties / methods (wired to the stubs) -----------

public extension CGFont {
    var _dwAscent: Int32 { return Int32(_cgFontInfo(self).ascent.rounded()) }
    var _dwDescent: Int32 { return Int32(_cgFontInfo(self).descent.rounded()) }
    var _dwLeading: Int32 { return Int32(_cgFontInfo(self).leading.rounded()) }
    var _dwUnitsPerEm: Int32 { return Int32(_cgFontInfo(self).units.rounded()) }
    var _dwNumGlyphs: Int { return _cgFontInfo(self).numGlyphs }
    var _dwCapHeight: Int32 { return Int32((_cgFontInfo(self).ascent * 0.72).rounded()) }
    var _dwXHeight: Int32 { return Int32((_cgFontInfo(self).ascent * 0.52).rounded()) }
    var _dwItalicAngle: CGFloat { return _cgFontInfo(self).italic ? -12 : 0 }
    var _dwStemV: CGFloat { return _cgFontInfo(self).bold ? 120 : 80 }
    var _dwBBox: CGRect {
        let d = _cgFontInfo(self)
        let h = d.handle
        var box = CGRect(x: 0, y: CGFloat(d.descent), width: 0, height: CGFloat(d.ascent - d.descent))
        for ch in [0x48, 0x78, 0x67, 0x57] { // H x g W
            let g = _cgFontGlyphID(h, UInt32(ch))
            let b = _cgGlyphBox(h, g)
            if b.width > 0 || b.height > 0 { box = box.union(b) }
        }
        return box
    }
    var _dwFullName: CFString? { return NSString(utf8String: _cgFontInfo(self).name) }
    var _dwPostScriptName: CFString? { return NSString(utf8String: _cgFontInfo(self).name) }
    func _dwGetGlyphAdvances(glyphs: UnsafePointer<CGGlyph>, count: Int, advances: UnsafeMutablePointer<Int32>) -> Bool {
        let h = _cgFontInfo(self).handle
        for i in 0..<count { advances[i] = Int32(_cgFontAdvance(h, glyphs[i]).rounded()) }
        return true
    }
    func _dwGetGlyphBBoxes(glyphs: UnsafePointer<CGGlyph>, count: Int, bboxes: UnsafeMutablePointer<CGRect>) -> Bool {
        let h = _cgFontInfo(self).handle
        for i in 0..<count { bboxes[i] = _cgGlyphBox(h, glyphs[i]) }
        return true
    }
    func _dwGetGlyphWithGlyphName(name: CFString) -> CGGlyph {
        let s = name.utf8String.map { String(cString: $0) } ?? ""
        if s.count == 1, let u = s.unicodeScalars.first { return _cgFontGlyphID(_cgFontInfo(self).handle, u.value) }
        if s == "space" { return _cgFontGlyphID(_cgFontInfo(self).handle, 32) }
        return 0
    }
    func _dwNameForGlyph(_ glyph: CGGlyph) -> CFString? {
        return NSString(utf8String: "glyph\(glyph)")
    }
    func _dwCopyVariations(_ variations: CFDictionary?) -> CGFont? { return self }
    func _dwCreatePostScriptEncoding(_ encoding: UnsafePointer<CGGlyph>?) -> CFData? { return nil }
    func _dwCreatePostScriptSubset(subsetName: CFString, format: CGFontPostScriptFormat, glyphs: UnsafePointer<CGGlyph>?, count: Int, encoding: UnsafePointer<CGGlyph>?) -> CFData? { return nil }
    func _dwCanCreatePostScriptSubset(_ format: CGFontPostScriptFormat) -> Bool { return false }
    func _dwTable(for tag: UInt32) -> CFData? { return nil }
    var _dwTableTags: CFArray? { return nil }
    var _dwVariationAxes: CFArray? { return nil }
}
