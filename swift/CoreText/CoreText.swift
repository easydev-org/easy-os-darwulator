// CoreText — real TrueType/OpenType font engine.
//
// Fonts are parsed by the Rust `text_shims` backend (head/hhea/maxp/hmtx/
// cmap 4+12/loca/glyf/kern/name); glyph outlines are flattened quadratic
// Béziers and rasterized with analytic coverage.  Provides the CoreText
// types (CTFont, CTFontDescriptor, CTLine, CTRun, CTFrame, CTFramesetter,
// CTTypesetter, CTParagraphStyle) and draws into a CGContext.

@_exported import Foundation
@_exported import CoreGraphics

@_silgen_name("dw_ct_font_create")
private func _ctCreate(_ data: UnsafePointer<UInt8>?, _ len: Int) -> Int
@_silgen_name("dw_ct_font_destroy")
private func _ctDestroy(_ h: Int)
@_silgen_name("dw_ct_font_units")
private func _ctUnits(_ h: Int) -> Double
@_silgen_name("dw_ct_font_ascent")
private func _ctAscent(_ h: Int) -> Double
@_silgen_name("dw_ct_font_descent")
private func _ctDescent(_ h: Int) -> Double
@_silgen_name("dw_ct_font_linegap")
private func _ctLineGap(_ h: Int) -> Double
@_silgen_name("dw_ct_font_num_glyphs")
private func _ctNumGlyphs(_ h: Int) -> Int
@_silgen_name("dw_ct_font_glyph_id")
private func _ctGlyphID(_ h: Int, _ cp: UInt32) -> UInt16
@_silgen_name("dw_ct_font_has_glyph")
private func _ctHasGlyph(_ h: Int, _ cp: UInt32) -> Int32
@_silgen_name("dw_ct_font_advance")
private func _ctAdvance(_ h: Int, _ gid: UInt16) -> Double
@_silgen_name("dw_ct_font_kern")
private func _ctKern(_ h: Int, _ a: UInt16, _ b: UInt16) -> Double
@_silgen_name("dw_ct_font_name")
private func _ctName(_ h: Int, _ buf: UnsafeMutablePointer<UInt8>?, _ cap: Int) -> Int32
@_silgen_name("dw_ct_font_rasterize")
private func _ctRasterize(_ h: Int, _ gid: UInt16, _ size: Double, _ wght: Double, _ ox: Double, _ by: Double,
                          _ w: Int, _ hgt: Int, _ rgba: UnsafeMutablePointer<UInt8>?,
                          _ r: Double, _ g: Double, _ b: Double, _ a: Double, _ alphaMul: Double,
                          _ clip: UnsafePointer<Double>?)
@_silgen_name("dw_ct_font_outline")
private func _ctOutline(_ h: Int, _ gid: UInt16, _ xy: UnsafeMutablePointer<Double>?, _ cap: Int,
                        _ ends: UnsafeMutablePointer<Int32>?, _ endsCap: Int) -> Int
@_silgen_name("dw_fs_read_file")
private func _ctReadFile(_ path: UnsafePointer<CChar>?, _ outLen: UnsafeMutablePointer<Int>?) -> UnsafeMutableRawPointer?
@_silgen_name("dw_fs_free")
private func _ctFree(_ p: UnsafeMutableRawPointer?)

public typealias CTFontRef = CTFont
public typealias CTLineRef = CTLine

// ---- font discovery / registry -------------------------------------------

private var _ctRegistry: [String: Int] = [:]
private var _ctFontCache: [String: CTFont] = [:]
private let _ctLock = NSRecursiveLock()

private let _ctSearchPaths: [String] = [
    "/dw/fonts/DejaVuSans.ttf",
    "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
    "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
    "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf",
    "/usr/share/fonts/truetype/dejavu/DejaVuSerif.ttf",
    "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf",
    "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Oblique.ttf",
    "/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf",
    "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-BoldOblique.ttf",
]

/// Load a font file and return its backend handle (0 on failure).
public func _ctLoadFontFile(_ path: String) -> Int {
    _ctLock.lock(); defer { _ctLock.unlock() }
    if let h = _ctRegistry[path] { return h }
    var len = 0
    guard let p = path.withCString({ _ctReadFile($0, &len) }), len > 12 else { return 0 }
    let h = _ctCreate(p.assumingMemoryBound(to: UInt8.self), len)
    _ctFree(p)
    if h != 0 { _ctRegistry[path] = h }
    return h
}

/// Resolve a PostScript/family name to a bundled font file.
public func _ctResolveFontPath(_ name: String) -> String? {
    let lower = name.lowercased()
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

public func _ctDefaultFontHandle() -> Int {
    for p in _ctSearchPaths {
        let h = _ctLoadFontFile(p)
        if h != 0 { return h }
    }
    return 0
}

// ---- CTFontDescriptor ----------------------------------------------------

public final class CTFontDescriptor: NSObject {
    public var name: String
    public var size: CGFloat
    public var attributes: [String: Any] = [:]
    public init(name: String = "Helvetica", size: CGFloat = 12) {
        self.name = name
        self.size = size
        super.init()
    }
    public override init() {
        self.name = "Helvetica"
        self.size = 12
        super.init()
    }
    public func copy(withName newName: String, size newSize: CGFloat) -> CTFontDescriptor {
        let d = CTFontDescriptor(name: newName, size: newSize)
        d.attributes = attributes
        return d
    }
}

// ---- CTFont --------------------------------------------------------------

public final class CTFont: NSObject {
    public let handle: Int
    public let pointSize: CGFloat
    public let fontName: String
    public let descriptor: CTFontDescriptor
    public var matrix: CGAffineTransform = .identity
    private var _glyphCache: [UInt32: UInt16] = [:]

    public init(handle: Int, pointSize: CGFloat, name: String, descriptor: CTFontDescriptor) {
        self.handle = handle
        self.pointSize = pointSize
        self.fontName = name
        self.descriptor = descriptor
        super.init()
    }

    public var unitsPerEm: CGFloat {
        return CGFloat(_ctUnits(handle))
    }
    public var ascent: CGFloat {
        let u = _ctUnits(handle)
        return CGFloat(_ctAscent(handle) * Double(pointSize) / (u > 0 ? u : 1000))
    }
    public var descent: CGFloat {
        let u = _ctUnits(handle)
        return CGFloat(-_ctDescent(handle) * Double(pointSize) / (u > 0 ? u : 1000))
    }
    public var leading: CGFloat {
        let u = _ctUnits(handle)
        return CGFloat(_ctLineGap(handle) * Double(pointSize) / (u > 0 ? u : 1000))
    }
    public var capHeight: CGFloat { return pointSize * 0.72 }
    public var xHeight: CGFloat { return pointSize * 0.52 }
    public var numberOfGlyphs: Int { return _ctNumGlyphs(handle) }
    public var boundingBox: CGRect {
        return CGRect(x: 0, y: -descent, width: 0, height: ascent + descent + leading)
    }

    public func glyphID(forCharacter ch: UInt32) -> UInt16 {
        if let g = _glyphCache[ch] { return g }
        let g = _ctGlyphID(handle, ch)
        _glyphCache[ch] = g
        return g
    }
    public func hasGlyph(forCharacter ch: UInt32) -> Bool {
        return _ctHasGlyph(handle, ch) != 0
    }
    public func advance(forGlyph gid: UInt16) -> CGFloat {
        let u = _ctUnits(handle)
        return CGFloat(_ctAdvance(handle, gid) * Double(pointSize) / (u > 0 ? u : 1000))
    }
    public func kerning(_ a: UInt16, _ b: UInt16) -> CGFloat {
        let u = _ctUnits(handle)
        return CGFloat(_ctKern(handle, a, b) * Double(pointSize) / (u > 0 ? u : 1000))
    }
    /// Advance width of a string (glyph advances + kerning).
    public func advance(forText text: String) -> CGFloat {
        var w: CGFloat = 0
        var prev: UInt16? = nil
        for ch in text {
            let cp = ch.unicodeScalars.first?.value ?? 32
            let g = glyphID(forCharacter: cp)
            if let p = prev { w += kerning(p, g) }
            w += advance(forGlyph: g)
            prev = g
        }
        return w
    }
    public func width(of text: String) -> CGFloat { return advance(forText: text) }

    public func copy(withSize size: CGFloat) -> CTFont {
        return CTFont(handle: handle, pointSize: size, name: fontName, descriptor: descriptor)
    }
    public func copy(withName name: String) -> CTFont? {
        let h = CTFont.fontHandle(name: name)
        if h == 0 { return nil }
        return CTFont(handle: h, pointSize: pointSize, name: name, descriptor: descriptor)
    }

    /// Create from a font name and size (falls back to the default font).
    public class func font(name: String, size: CGFloat) -> CTFont {
        let h = fontHandle(name: name)
        let d = CTFontDescriptor(name: name, size: size)
        return CTFont(handle: h != 0 ? h : _ctDefaultFontHandle(), pointSize: size, name: name, descriptor: d)
    }
    public class func systemFont(ofSize size: CGFloat) -> CTFont {
        let name = "DejaVuSans"
        let h = fontHandle(name: name)
        return CTFont(handle: h, pointSize: size, name: name, descriptor: CTFontDescriptor(name: name, size: size))
    }
    public class func boldSystemFont(ofSize size: CGFloat) -> CTFont {
        let name = "DejaVuSans-Bold"
        let h = fontHandle(name: name)
        return CTFont(handle: h, pointSize: size, name: name, descriptor: CTFontDescriptor(name: name, size: size))
    }
    public class func monospacedSystemFont(ofSize size: CGFloat) -> CTFont {
        let name = "DejaVuSansMono"
        let h = fontHandle(name: name)
        return CTFont(handle: h, pointSize: size, name: name, descriptor: CTFontDescriptor(name: name, size: size))
    }
    public class func fontWithName(_ name: String, size: CGFloat) -> CTFont? {
        let h = fontHandle(name: name)
        if h == 0 { return nil }
        return CTFont(handle: h, pointSize: size, name: name, descriptor: CTFontDescriptor(name: name, size: size))
    }
    public class func fontHandle(name: String) -> Int {
        _ctLock.lock(); defer { _ctLock.unlock() }
        if let h = _ctRegistry["name:" + name] { return h }
        guard let path = _ctResolveFontPath(name) else { return 0 }
        // Try the bundled guest font path first, then the host system path.
        let base = path.split(separator: "/").last.map(String.init) ?? path
        let candidates = ["/dw/fonts/" + base, path]
        for c in candidates {
            let h = _ctLoadFontFile(c)
            if h != 0 { _ctRegistry["name:" + name] = h; return h }
        }
        return 0
    }

    /// Glyph outline in font units (flattened polygons).
    public func outline(forGlyph gid: UInt16) -> [[CGPoint]] {
        let n = _ctOutline(handle, gid, nil, 0, nil, 0)
        if n == 0 { return [] }
        var xy = [Double](repeating: 0, count: n * 2)
        var ends = [Int32](repeating: 0, count: 1024)
        _ = _ctOutline(handle, gid, &xy, n, &ends, 1024)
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

    /// Rasterize one glyph into an RGBA8 buffer (y-down, baseline at by).
    public func rasterizeGlyph(gid: UInt16, originX: CGFloat, baselineY: CGFloat,
                               width: Int, height: Int, rgba: inout [UInt8],
                               color: (r: CGFloat, g: CGFloat, b: CGFloat, a: CGFloat),
                               alpha: CGFloat = 1, clip: CGRect? = nil) {
        var clipArr: [Double] = []
        if let c = clip { clipArr = [Double(c.minX), Double(c.minY), Double(c.width), Double(c.height)] }
        rgba.withUnsafeMutableBufferPointer { buf in
            clipArr.withUnsafeBufferPointer { cb in
                _ctRasterize(handle, gid, Double(pointSize), 400.0, Double(originX), Double(baselineY),
                             width, height, buf.baseAddress, Double(color.r), Double(color.g),
                             Double(color.b), Double(color.a), Double(alpha),
                             cb.isEmpty ? nil : cb.baseAddress)
            }
        }
    }
}

public func CTFontCreateWithName(_ name: String, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?) -> CTFont {
    let f = CTFont.font(name: name, size: size)
    if let m = matrix { f.matrix = m.pointee }
    return f
}
public func CTFontCreateWithName(_ name: String, _ size: CGFloat) -> CTFont {
    return CTFont.font(name: name, size: size)
}
public func CTFontCreateWithFontDescriptor(_ desc: CTFontDescriptor, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?) -> CTFont {
    return CTFont.font(name: desc.name, size: size)
}
public func CTFontCreateUIFontForLanguage(_ uiType: Int, _ size: CGFloat, _ language: String?) -> CTFont? {
    return CTFont.systemFont(ofSize: size)
}
public func CTFontCopyPostScriptName(_ font: CTFont) -> String { return font.fontName }
public func CTFontCopyFullName(_ font: CTFont) -> String { return font.fontName }
public func CTFontCopyFamilyName(_ font: CTFont) -> String { return font.fontName }
public func CTFontGetSize(_ font: CTFont) -> CGFloat { return font.pointSize }
public func CTFontGetAscent(_ font: CTFont) -> CGFloat { return font.ascent }
public func CTFontGetDescent(_ font: CTFont) -> CGFloat { return font.descent }
public func CTFontGetLeading(_ font: CTFont) -> CGFloat { return font.leading }
public func CTFontGetCapHeight(_ font: CTFont) -> CGFloat { return font.capHeight }
public func CTFontGetXHeight(_ font: CTFont) -> CGFloat { return font.xHeight }
public func CTFontGetGlyphCount(_ font: CTFont) -> Int { return font.numberOfGlyphs }
public func CTFontGetGlyphsForCharacters(_ font: CTFont, _ chars: [UniChar], _ glyphs: inout [CGGlyph], _ count: Int) -> Bool {
    var ok = true
    for i in 0..<count {
        let g = font.glyphID(forCharacter: UInt32(chars[i]))
        if i < glyphs.count { glyphs[i] = g }
        if g == 0 { ok = false }
    }
    return ok
}
public func CTFontGetAdvancesForGlyphs(_ font: CTFont, _ orientation: Int, _ glyphs: [CGGlyph], _ advances: inout [CGSize], _ count: Int) -> Double {
    var total = 0.0
    for i in 0..<count {
        let a = font.advance(forGlyph: glyphs[i])
        if i < advances.count { advances[i] = CGSize(width: a, height: 0) }
        total += Double(a)
    }
    return total
}

public typealias UniChar = UInt16
public typealias CGGlyph = UInt16

// ---- CTRun / CTLine ------------------------------------------------------

public final class CTRun: NSObject {
    public let font: CTFont
    public let glyphs: [CGGlyph]
    public let positions: [CGPoint]
    public let advances: [CGSize]
    public let stringIndices: [Int]
    public let attributes: [String: Any]
    public let text: String
    public init(font: CTFont, glyphs: [CGGlyph], positions: [CGPoint], advances: [CGSize],
                stringIndices: [Int], attributes: [String: Any], text: String) {
        self.font = font
        self.glyphs = glyphs
        self.positions = positions
        self.advances = advances
        self.stringIndices = stringIndices
        self.attributes = attributes
        self.text = text
        super.init()
    }
    public var glyphCount: Int { return glyphs.count }
    public func width() -> CGFloat {
        var w: CGFloat = 0
        for a in advances { w += a.width }
        return w
    }
    public func stringRange() -> NSRange {
        return NSRange(location: stringIndices.first ?? 0, length: glyphs.count)
    }
}

public final class CTLine: NSObject {
    public let runs: [CTRun]
    public let string: String
    public let typographicBounds: (ascent: CGFloat, descent: CGFloat, leading: CGFloat, width: CGFloat)
    public init(runs: [CTRun], string: String, ascent: CGFloat, descent: CGFloat, leading: CGFloat, width: CGFloat) {
        self.runs = runs
        self.string = string
        self.typographicBounds = (ascent, descent, leading, width)
        super.init()
    }
    public var glyphCount: Int { return runs.reduce(0) { $0 + $1.glyphs.count } }
    public var glyphRuns: [CTRun] { return runs }
    public func width() -> CGFloat { return typographicBounds.width }
    public func offset(forStringIndex idx: Int) -> CGFloat {
        var x: CGFloat = 0
        for r in runs {
            for (i, _) in r.glyphs.enumerated() {
                if i < r.stringIndices.count && r.stringIndices[i] >= idx { return x }
                x += r.advances[i].width
            }
        }
        return x
    }
    public func stringIndex(forPosition p: CGPoint) -> Int {
        var x: CGFloat = 0
        var last = 0
        for r in runs {
            for (i, _) in r.glyphs.enumerated() {
                let a = r.advances[i].width
                if p.x < x + a { return r.stringIndices.count > i ? r.stringIndices[i] : last }
                x += a
                if i < r.stringIndices.count { last = r.stringIndices[i] }
            }
        }
        return string.count
    }
}

// ---- CTParagraphStyle ----------------------------------------------------

public struct CTTextAlignment: RawRepresentable {
    public var rawValue: Int32
    public init(rawValue: Int32) { self.rawValue = rawValue }
    public static let left = CTTextAlignment(rawValue: 0)
    public static let right = CTTextAlignment(rawValue: 1)
    public static let center = CTTextAlignment(rawValue: 2)
    public static let justified = CTTextAlignment(rawValue: 3)
    public static let natural = CTTextAlignment(rawValue: 4)
}

public final class CTParagraphStyle: NSObject {
    public var alignment: CTTextAlignment = .natural
    public var lineSpacing: CGFloat = 0
    public var paragraphSpacing: CGFloat = 0
    public var paragraphSpacingBefore: CGFloat = 0
    public var firstLineHeadIndent: CGFloat = 0
    public var headIndent: CGFloat = 0
    public var tailIndent: CGFloat = 0
    public var lineBreakMode: Int = 0 // 0 word wrap, 1 char wrap, 2 truncate tail
    public var lineHeightMultiple: CGFloat = 0
    public var minimumLineHeight: CGFloat = 0
    public var maximumLineHeight: CGFloat = 0
    public var defaultTabInterval: CGFloat = 0
    public var baseWritingDirection: Int = 0 // 0 natural, 1 LTR, 2 RTL
    public override init() { super.init() }
    public init(alignment: CTTextAlignment, lineSpacing: CGFloat = 0) {
        self.alignment = alignment
        self.lineSpacing = lineSpacing
        super.init()
    }
    /// Copy with the same settings (CTParagraphStyleCreateCopy).
    public func copyStyle() -> CTParagraphStyle {
        let c = CTParagraphStyle()
        c.alignment = alignment; c.lineSpacing = lineSpacing
        c.paragraphSpacing = paragraphSpacing; c.paragraphSpacingBefore = paragraphSpacingBefore
        c.firstLineHeadIndent = firstLineHeadIndent; c.headIndent = headIndent; c.tailIndent = tailIndent
        c.lineBreakMode = lineBreakMode; c.lineHeightMultiple = lineHeightMultiple
        c.minimumLineHeight = minimumLineHeight; c.maximumLineHeight = maximumLineHeight
        c.defaultTabInterval = defaultTabInterval; c.baseWritingDirection = baseWritingDirection
        return c
    }
}

public struct CTParagraphStyleSetting {
    public var spec: Int
    public var value: CGFloat
    public init(spec: Int, value: CGFloat) { self.spec = spec; self.value = value }
}
public func CTParagraphStyleCreate(_ settings: [CTParagraphStyleSetting], _ count: Int) -> CTParagraphStyle {
    let s = CTParagraphStyle()
    for st in settings.prefix(count) {
        // CTParagraphStyleSpecifier raw values (CTParagraphStyle.h)
        switch st.spec {
        case 0: s.alignment = CTTextAlignment(rawValue: Int32(st.value))
        case 1: s.firstLineHeadIndent = st.value
        case 2: s.headIndent = st.value
        case 3: s.tailIndent = st.value
        case 4: break // tab stops
        case 5: s.defaultTabInterval = st.value
        case 6: s.lineBreakMode = Int(st.value)
        case 7: s.lineHeightMultiple = st.value
        case 8: s.maximumLineHeight = st.value
        case 9: s.minimumLineHeight = st.value
        case 10: s.lineSpacing = st.value
        case 11: s.paragraphSpacing = st.value
        case 12: s.paragraphSpacingBefore = st.value
        case 13: s.baseWritingDirection = Int(st.value)
        default: break
        }
    }
    return s
}

// ---- attributed string helpers -------------------------------------------

public enum CTAttribute {
    public static let font = "NSFont"
    public static let foregroundColor = "NSColor"
    public static let paragraphStyle = "NSParagraphStyle"
    public static let kern = "NSKern"
    public static let baselineOffset = "NSBaselineOffset"
}

private func _ctColorFromAttribute(_ v: Any?) -> (CGFloat, CGFloat, CGFloat, CGFloat) {
    if let c = v as? CGColor {
        let comps = c.components
        if comps.count >= 4 { return (comps[0], comps[1], comps[2], comps[3]) }
        if comps.count == 2 { return (comps[0], comps[0], comps[0], comps[1]) }
    }
    return (0, 0, 0, 1)
}

/// Build a CTLine from a plain string and font.
public func CTLineCreateWithString(_ string: String, _ font: CTFont, color: (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 1)) -> CTLine {
    var glyphs: [CGGlyph] = []
    var positions: [CGPoint] = []
    var advances: [CGSize] = []
    var indices: [Int] = []
    var x: CGFloat = 0
    var prev: CGGlyph? = nil
    var idx = 0
    for ch in string {
        let cp = ch.unicodeScalars.first?.value ?? 32
        let g = font.glyphID(forCharacter: cp)
        if let p = prev { x += font.kerning(p, g) }
        let adv = font.advance(forGlyph: g)
        glyphs.append(g)
        positions.append(CGPoint(x: x, y: 0))
        advances.append(CGSize(width: adv, height: 0))
        indices.append(idx)
        x += adv
        prev = g
        idx += 1
    }
    let run = CTRun(font: font, glyphs: glyphs, positions: positions, advances: advances,
                    stringIndices: indices, attributes: [CTAttribute.foregroundColor: CGColor(red: color.0, green: color.1, blue: color.2, alpha: color.3)],
                    text: string)
    return CTLine(runs: [run], string: string, ascent: font.ascent, descent: font.descent, leading: font.leading, width: x)
}

/// Build a CTLine from attributed string runs (each run may carry its own font,
/// foreground colour, kern and paragraph style).
public func CTLineCreateWithAttributedString(_ attr: NSAttributedString, defaultFont: CTFont? = nil, defaultColor: (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 1)) -> CTLine {
    let baseFont = defaultFont ?? CTFont.systemFont(ofSize: 12)
    let chars = Array(attr.stringValue)
    if chars.isEmpty {
        return CTLine(runs: [], string: "", ascent: baseFont.ascent, descent: baseFont.descent, leading: baseFont.leading, width: 0)
    }
    // Resolve per-character attributes.
    struct CharAttr { var font: CTFont; var color: (CGFloat, CGFloat, CGFloat, CGFloat); var kern: CGFloat; var style: CTParagraphStyle? }
    var resolved: [CharAttr] = []
    resolved.reserveCapacity(chars.count)
    for i in 0..<chars.count {
        var font = baseFont
        var color = defaultColor
        var kern: CGFloat = 0
        var style: CTParagraphStyle? = nil
        for (range, dict) in attr.runs {
            if i >= range.location && i < range.location + range.length {
                if let f = dict.objectForKey(NSString(utf8String: CTAttribute.font)) as? CTFont {
                    font = f
                }
                if let c = dict.objectForKey(NSString(utf8String: CTAttribute.foregroundColor)) {
                    color = _ctColorFromAttribute(c)
                }
                if let k = dict.objectForKey(NSString(utf8String: CTAttribute.kern)) as? NSNumber {
                    kern = CGFloat(k.doubleValue)
                }
                if let p = dict.objectForKey(NSString(utf8String: CTAttribute.paragraphStyle)) as? CTParagraphStyle {
                    style = p
                }
            }
        }
        resolved.append(CharAttr(font: font, color: color, kern: kern, style: style))
    }
    // Group into runs of identical (font, color, kern).
    var runs: [CTRun] = []
    var i = 0
    var x: CGFloat = 0
    var maxAscent = baseFont.ascent
    var maxDescent = baseFont.descent
    var maxLeading = baseFont.leading
    while i < chars.count {
        let cur = resolved[i]
        var j = i
        while j < chars.count {
            let n = resolved[j]
            if n.font.handle != cur.font.handle || n.color.0 != cur.color.0 || n.color.1 != cur.color.1
                || n.color.2 != cur.color.2 || n.color.3 != cur.color.3 || n.kern != cur.kern { break }
            j += 1
        }
        var glyphs: [CGGlyph] = []
        var positions: [CGPoint] = []
        var advances: [CGSize] = []
        var indices: [Int] = []
        var prev: CGGlyph? = nil
        var text = ""
        for k in i..<j {
            let ch = chars[k]
            text.append(ch)
            let cp = ch.unicodeScalars.first?.value ?? 32
            let g = cur.font.glyphID(forCharacter: cp)
            if let p = prev { x += cur.font.kerning(p, g) }
            let adv = cur.font.advance(forGlyph: g) + cur.kern
            glyphs.append(g)
            positions.append(CGPoint(x: x, y: 0))
            advances.append(CGSize(width: adv, height: 0))
            indices.append(k)
            x += adv
            prev = g
        }
        maxAscent = max(maxAscent, cur.font.ascent)
        maxDescent = max(maxDescent, cur.font.descent)
        maxLeading = max(maxLeading, cur.font.leading)
        let run = CTRun(font: cur.font, glyphs: glyphs, positions: positions, advances: advances,
                        stringIndices: indices,
                        attributes: [CTAttribute.foregroundColor: CGColor(red: cur.color.0, green: cur.color.1, blue: cur.color.2, alpha: cur.color.3)],
                        text: text)
        runs.append(run)
        i = j
    }
    return CTLine(runs: runs, string: attr.stringValue, ascent: maxAscent, descent: maxDescent, leading: maxLeading, width: x)
}

// ---- drawing into CGContext ----------------------------------------------

public struct CTLineDrawOptions {
    public var color: (CGFloat, CGFloat, CGFloat, CGFloat)
    public var alpha: CGFloat
    public var clip: CGRect?
    public init(color: (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 1), alpha: CGFloat = 1, clip: CGRect? = nil) {
        self.color = color; self.alpha = alpha; self.clip = clip
    }
}

/// Draw a CTLine into a CGContext at `point` (baseline origin, y-down).
public func CTLineDraw(_ line: CTLine, in context: CGContext, at point: CGPoint,
                       options: CTLineDrawOptions = CTLineDrawOptions()) {
    let px = Double(point.x)
    let py = Double(point.y)
    let width = context.width
    let height = context.height
    // The rasterizer is called directly on a shared buffer; store it on the
    // context so multiple draws composite in order.
    var buf = context._rasterBuffer()
    let clipRect = options.clip ?? context._currentClipRect()
    for run in line.runs {
        let col = _ctColorFromAttribute(run.attributes[CTAttribute.foregroundColor])
        for (i, g) in run.glyphs.enumerated() {
            let pos = run.positions[i]
            let ox = px + Double(pos.x)
            let by = py + Double(pos.y)
            run.font.rasterizeGlyph(gid: g, originX: CGFloat(ox), baselineY: CGFloat(by),
                                    width: width, height: height, rgba: &buf,
                                    color: col, alpha: options.alpha, clip: clipRect)
        }
    }
    context._setRasterBuffer(buf)
}

public func CTLineDraw(_ line: CTLine, in context: CGContext, at point: CGPoint) {
    CTLineDraw(line, in: context, at: point, options: CTLineDrawOptions())
}

public func CTLineDraw(_ line: CTLine, in context: CGContext) {
    CTLineDraw(line, in: context, at: CGPoint(x: 0, y: 0), options: CTLineDrawOptions())
}

public func CTLineGetTypographicBounds(_ line: CTLine) -> (ascent: CGFloat, descent: CGFloat, leading: CGFloat, width: CGFloat) {
    return line.typographicBounds
}
public func CTLineGetWidth(_ line: CTLine) -> CGFloat { return line.width() }
public func CTLineGetGlyphCount(_ line: CTLine) -> Int { return line.glyphCount }
public func CTLineGetGlyphRuns(_ line: CTLine) -> [CTRun] { return line.runs }

// ---- typesetter / framesetter --------------------------------------------

public final class CTTypesetter: NSObject {
    public let attributedString: NSAttributedString
    public let font: CTFont
    public let width: CGFloat
    public init(attributedString: NSAttributedString, font: CTFont, width: CGFloat) {
        self.attributedString = attributedString
        self.font = font
        self.width = width
        super.init()
    }
    /// Break `string` into lines no wider than `maxWidth` (word wrap with
    /// character fallback), honoring explicit newlines.
    public class func breakLines(_ string: String, font: CTFont, maxWidth: CGFloat, breakMode: Int = 0) -> [String] {
        var lines: [String] = []
        for para in string.split(separator: "\n", omittingEmptySubsequences: false) {
            let p = String(para)
            if p.isEmpty { lines.append(""); continue }
            if maxWidth <= 0 { lines.append(p); continue }
            var cur = ""
            var curW: CGFloat = 0
            var lastSpace: String.Index? = nil
            var i = p.startIndex
            while i < p.endIndex {
                let ch = p[i]
                let adv = font.advance(forText: String(ch))
                if curW + adv > maxWidth && !cur.isEmpty {
                    if breakMode == 0, let sp = lastSpace {
                        // word wrap at the last space
                        let cut = p.index(after: sp)
                        let line = String(p[p.startIndex..<sp])
                        lines.append(line)
                        let rest = String(p[cut...])
                        // recursively wrap the remainder
                        let sub = breakLines(rest, font: font, maxWidth: maxWidth, breakMode: breakMode)
                        if !sub.isEmpty {
                            lines.append(contentsOf: sub.dropLast())
                            cur = sub.last ?? ""
                            curW = font.advance(forText: cur)
                            lastSpace = nil
                            i = p.endIndex
                            break
                        }
                    }
                    lines.append(cur)
                    cur = String(ch)
                    curW = adv
                    lastSpace = nil
                } else {
                    cur.append(ch)
                    curW += adv
                    if ch == " " { lastSpace = i }
                }
                i = p.index(after: i)
            }
            if !cur.isEmpty || lines.isEmpty { lines.append(cur) }
        }
        return lines
    }
    public func line(at index: Int) -> CTLine? {
        let lines = CTTypesetter.breakLines(attributedString.stringValue, font: font, maxWidth: width)
        if index < 0 || index >= lines.count { return nil }
        return CTLineCreateWithString(lines[index], font)
    }
    public func lineCount() -> Int {
        return CTTypesetter.breakLines(attributedString.stringValue, font: font, maxWidth: width).count
    }
}

public final class CTFrame: NSObject {
    public let lines: [CTLine]
    public let frame: CGRect
    public let paragraphStyle: CTParagraphStyle
    public init(lines: [CTLine], frame: CGRect, paragraphStyle: CTParagraphStyle) {
        self.lines = lines
        self.frame = frame
        self.paragraphStyle = paragraphStyle
        super.init()
    }
    public func visibleLines() -> [CTLine] { return lines }
    public func lineOrigins() -> [CGPoint] {
        var out: [CGPoint] = []
        var y = frame.minY
        for l in lines {
            let align = paragraphStyle.alignment.rawValue
            var x = frame.minX
            if align == 2 { x = frame.minX + max(0, (frame.width - l.width()) / 2) }
            else if align == 1 { x = frame.minX + max(0, frame.width - l.width()) }
            out.append(CGPoint(x: x, y: y + l.typographicBounds.ascent))
            y += l.typographicBounds.ascent + l.typographicBounds.descent + paragraphStyle.lineSpacing
        }
        return out
    }
}

public final class CTFramesetter: NSObject {
    public let attributedString: NSAttributedString
    public let font: CTFont
    public init(attributedString: NSAttributedString, font: CTFont) {
        self.attributedString = attributedString
        self.font = font
        super.init()
    }
    public class func create(attributedString: NSAttributedString, font: CTFont) -> CTFramesetter {
        return CTFramesetter(attributedString: attributedString, font: font)
    }
    public func frame(at range: NSRange, in rect: CGRect, paragraphStyle: CTParagraphStyle) -> CTFrame {
        let s = attributedString.stringValue
        let start = max(0, min(s.count, range.location))
        let len = max(0, min(s.count - start, range.length))
        let sub = String(Array(s)[start..<(start + len)])
        let linesStr = CTTypesetter.breakLines(sub, font: font, maxWidth: rect.width, breakMode: paragraphStyle.lineBreakMode)
        let lines = linesStr.map { CTLineCreateWithString($0, font) }
        return CTFrame(lines: lines, frame: rect, paragraphStyle: paragraphStyle)
    }
    public func suggestFrameSize(withConstrainedSize size: CGSize, paragraphStyle: CTParagraphStyle) -> CGSize {
        let linesStr = CTTypesetter.breakLines(attributedString.stringValue, font: font, maxWidth: size.width > 0 ? size.width : 100000, breakMode: paragraphStyle.lineBreakMode)
        var maxW: CGFloat = 0
        var h: CGFloat = 0
        for l in linesStr {
            let line = CTLineCreateWithString(l, font)
            maxW = max(maxW, line.width())
            h += font.ascent + font.descent + paragraphStyle.lineSpacing
        }
        return CGSize(width: min(size.width > 0 ? size.width : maxW, maxW), height: h)
    }
}

public func CTFramesetterCreateWithAttributedString(_ attr: NSAttributedString, font: CTFont? = nil) -> CTFramesetter {
    let f = font ?? CTFont.systemFont(ofSize: 12)
    return CTFramesetter(attributedString: attr, font: f)
}
public func CTFramesetterCreateFrame(_ fs: CTFramesetter, _ range: NSRange, _ rect: CGRect, _ style: CTParagraphStyle?) -> CTFrame {
    return fs.frame(at: range, in: rect, paragraphStyle: style ?? CTParagraphStyle())
}
public func CTFramesetterSuggestFrameSizeWithConstraints(_ fs: CTFramesetter, _ range: NSRange, _ style: CTParagraphStyle?, _ size: CGSize) -> CGSize {
    return fs.suggestFrameSize(withConstrainedSize: size, paragraphStyle: style ?? CTParagraphStyle())
}
public func CTFrameDraw(_ frame: CTFrame, in context: CGContext) {
    let origins = frame.lineOrigins()
    for (i, line) in frame.lines.enumerated() where i < origins.count {
        CTLineDraw(line, in: context, at: origins[i])
    }
}
public func CTFrameGetLines(_ frame: CTFrame) -> [CTLine] { return frame.lines }
public func CTFrameGetLineOrigins(_ frame: CTFrame) -> [CGPoint] { return frame.lineOrigins() }


// ---- P2.1: CTLine truncation / justification / ranges + CTFrame info --------

extension CTLine {
    /// The range of the line's string (always the whole line here).
    public var stringRange: NSRange { return NSRange(location: 0, length: string.count) }
    /// Width of the trailing whitespace of the line.
    public var trailingWhitespaceWidth: CGFloat {
        var w: CGFloat = 0
        for ch in string.reversed() {
            if ch == " " || ch == "\t" { w += typographicBounds.width / CGFloat(max(1, string.count)) } else { break }
        }
        return w
    }
}

public func CTLineGetStringRange(_ line: CTLine) -> CFRange {
    return CFRange(location: 0, length: line.string.count)
}

public func CTLineGetOffsetForStringIndex(_ line: CTLine, _ charIndex: CFIndex, _ secondaryOffset: UnsafeMutablePointer<CGFloat>?) -> CGFloat {
    let x = line.offset(forStringIndex: Int(charIndex))
    secondaryOffset?.pointee = x
    return x
}

public func CTLineGetTrailingWhitespaceWidth(_ line: CTLine) -> Double {
    return Double(line.trailingWhitespaceWidth)
}

public func CTLineGetPenOffsetForFlush(_ line: CTLine, _ flushFactor: CGFloat, _ flushWidth: Double) -> Double {
    return Double((CGFloat(flushWidth) - line.width()) * flushFactor)
}

/// Truncate a line to `width` (end/middle/start) with an optional token line.
public func CTLineCreateTruncatedLine(_ line: CTLine, _ width: Double, _ truncationType: CTLineTruncationType, _ truncationToken: CTLine?) -> CTLine? {
    if Double(line.width()) <= width { return line }
    let tokenStr = truncationToken?.string ?? "…"
    let tokenW = Double(truncationToken?.width() ?? 0)
    let avail = width - (truncationToken != nil ? tokenW : 0)
    if avail <= 0 { return nil }
    // Drop characters until the remaining text fits in `avail`.
    var chars = Array(line.string)
    func widthOf(_ s: String) -> Double {
        if s == line.string { return Double(line.width()) }
        return Double(CTLineCreateWithString(s, line.runs.first?.font ?? CTFont.systemFont(ofSize: 12)).width())
    }
    var result = ""
    switch truncationType {
    case .end:
        var keep = chars.count
        while keep > 0 {
            let cand = String(chars.prefix(keep))
            if widthOf(cand) <= avail { result = cand; break }
            keep -= 1
        }
        result += tokenStr
    case .start:
        var drop = 0
        while drop < chars.count {
            let cand = String(chars.suffix(from: drop))
            if widthOf(cand) <= avail { result = cand; break }
            drop += 1
        }
        result = tokenStr + result
    case .middle:
        var keep = chars.count
        while keep > 1 {
            let head = String(chars.prefix(keep / 2))
            let tail = String(chars.suffix(keep - keep / 2))
            let cand = head + tail
            if widthOf(cand) <= avail { result = head + tokenStr + tail; break }
            keep -= 1
        }
        if result.isEmpty { result = tokenStr }
    }
    _ = chars
    let font = line.runs.first?.font ?? CTFont.systemFont(ofSize: 12)
    let out = CTLineCreateWithString(result, font)
    return out
}

/// Justify a line to `justificationWidth` by scaling the inter-glyph spacing.
public func CTLineCreateJustifiedLine(_ line: CTLine, _ justificationFactor: CGFloat, _ justificationWidth: Double) -> CTLine? {
    if justificationFactor <= 0 { return line }
    let target = CGFloat(justificationWidth)
    let delta = target - line.width()
    if line.glyphCount <= 1 { return line }
    // Rebuild the line's single run with extra advances spread over the gaps.
    let font = line.runs.first?.font ?? CTFont.systemFont(ofSize: 12)
    var runs: [CTRun] = []
    for r in line.runs {
        var advances = r.advances
        let extra = delta * justificationFactor / CGFloat(max(1, advances.count - 1))
        for i in 0..<advances.count { advances[i] = CGSize(width: advances[i].width + extra, height: advances[i].height) }
        var positions = r.positions
        var x = positions.first?.x ?? 0
        for i in 0..<positions.count {
            positions[i] = CGPoint(x: x, y: positions[i].y)
            x += advances[i].width
        }
        runs.append(CTRun(font: r.font, glyphs: r.glyphs, positions: positions, advances: advances, stringIndices: r.stringIndices, attributes: r.attributes, text: r.text))
    }
    let w = line.width() + delta * justificationFactor
    return CTLine(runs: runs, string: line.string, ascent: line.typographicBounds.ascent, descent: line.typographicBounds.descent, leading: line.typographicBounds.leading, width: w)
}

public func CTLineGetBoundsWithOptions(_ line: CTLine, _ options: CTLineBoundsOptions) -> CGRect {
    let tb = line.typographicBounds
    return CGRect(x: 0, y: -tb.descent, width: tb.width, height: tb.ascent + tb.descent)
}

public func CTLineGetImageBounds(_ line: CTLine, _ context: CGContext?) -> CGRect {
    return CTLineGetBoundsWithOptions(line, [])
}

public func CTFrameGetPath(_ frame: CTFrame) -> CGPath {
    return CGPath(rect: frame.frame, transform: nil)
}
public func CTFrameGetStringRange(_ frame: CTFrame) -> CFRange {
    var n = 0
    for l in frame.lines { n += l.string.count }
    return CFRange(location: 0, length: n)
}
public func CTFrameGetVisibleStringRange(_ frame: CTFrame) -> CFRange { return CTFrameGetStringRange(frame) }
public func CTFramesetterCreateWithTypesetter(_ typesetter: CTTypesetter) -> CTFramesetter {
    return CTFramesetter(attributedString: typesetter.attributedString, font: typesetter.font)
}
public func CTFramesetterGetTypesetter(_ framesetter: CTFramesetter) -> CTTypesetter {
    return CTTypesetter(attributedString: framesetter.attributedString, font: framesetter.font, width: 0)
}
public func CTGetCoreTextVersion() -> UInt32 { return 0x000A0000 }


// ---- P2.1: CTRun / CTTypesetter / CTLine caret surface ----------------------

public func CTFrameGetFrameAttributes(_ frame: CTFrame) -> CFDictionary? { return nil }
public func CTFrameGetTypeID() -> CFTypeID { return 0x43544672 }
public func CTFramesetterGetTypeID() -> CFTypeID { return 0x43544673 }
public func CTLineGetTypeID() -> CFTypeID { return 0x43544C6E }
public func CTRunGetTypeID() -> CFTypeID { return 0x4354526E }
public func CTTypesetterGetTypeID() -> CFTypeID { return 0x43545473 }
public func CTParagraphStyleGetTypeID() -> CFTypeID { return 0x43545053 }

public func CTLineGetStringIndexForPosition(_ line: CTLine, _ position: CGPoint) -> CFIndex {
    return CFIndex(line.stringIndex(forPosition: position))
}
public func CTLineEnumerateCaretOffsets(_ line: CTLine, _ block: @escaping (Double, CFIndex, Bool, UnsafeMutablePointer<Bool>) -> Void) {
    var x: CGFloat = 0
    var stop = false
    for r in line.runs {
        for (i, _) in r.glyphs.enumerated() {
            let idx = i < r.stringIndices.count ? r.stringIndices[i] : 0
            block(Double(x), CFIndex(idx), false, &stop)
            if stop { return }
            x += r.advances[i].width
        }
    }
    block(Double(x), CFIndex(line.string.count), true, &stop)
}

public func CTRunGetGlyphCount(_ run: CTRun) -> CFIndex { return CFIndex(run.glyphs.count) }
public func CTRunGetGlyphs(_ run: CTRun, _ range: CFRange, _ buffer: UnsafeMutablePointer<CGGlyph>) {
    let start = max(0, range.location), n = min(range.length, run.glyphs.count - start)
    if n <= 0 { return }
    for i in 0..<n { buffer[i] = run.glyphs[start + i] }
}
public func CTRunGetPositions(_ run: CTRun, _ range: CFRange, _ buffer: UnsafeMutablePointer<CGPoint>) {
    let start = max(0, range.location), n = min(range.length, run.positions.count - start)
    if n <= 0 { return }
    for i in 0..<n { buffer[i] = run.positions[start + i] }
}
public func CTRunGetAdvances(_ run: CTRun, _ range: CFRange, _ buffer: UnsafeMutablePointer<CGSize>) {
    let start = max(0, range.location), n = min(range.length, run.advances.count - start)
    if n <= 0 { return }
    for i in 0..<n { buffer[i] = run.advances[start + i] }
}
public func CTRunGetStringIndices(_ run: CTRun, _ range: CFRange, _ buffer: UnsafeMutablePointer<CFIndex>) {
    let start = max(0, range.location), n = min(range.length, run.stringIndices.count - start)
    if n <= 0 { return }
    for i in 0..<n { buffer[i] = CFIndex(run.stringIndices[start + i]) }
}
// The *Ptr accessors return NULL: the run stores Swift arrays, so a pointer
// into a temporary copy would dangle.  Callers must use the range-copy
// variants (CTRunGetGlyphs/Positions/Advances/StringIndices).
public func CTRunGetGlyphsPtr(_ run: CTRun) -> UnsafePointer<CGGlyph>? { return nil }
public func CTRunGetPositionsPtr(_ run: CTRun) -> UnsafePointer<CGPoint>? { return nil }
public func CTRunGetAdvancesPtr(_ run: CTRun) -> UnsafePointer<CGSize>? { return nil }
public func CTRunGetStringIndicesPtr(_ run: CTRun) -> UnsafePointer<CFIndex>? { return nil }
public func CTRunGetStringRange(_ run: CTRun) -> CFRange {
    return CFRange(location: run.stringIndices.first ?? 0, length: run.glyphs.count)
}
public func CTRunGetAttributes(_ run: CTRun) -> CFDictionary { return run.attributes as CFDictionary }
public func CTRunGetStatus(_ run: CTRun) -> CTRunStatus { return [] }
public func CTRunGetTextMatrix(_ run: CTRun) -> CGAffineTransform { return CGAffineTransform.identity }
public func CTRunGetTypographicBounds(_ run: CTRun, _ range: CFRange, _ ascent: UnsafeMutablePointer<CGFloat>?, _ descent: UnsafeMutablePointer<CGFloat>?, _ leading: UnsafeMutablePointer<CGFloat>?) -> Double {
    ascent?.pointee = run.font.ascent
    descent?.pointee = run.font.descent
    leading?.pointee = run.font.leading
    return Double(run.width())
}
public func CTRunDraw(_ run: CTRun, _ context: CGContext, _ range: CFRange) {
    let line = CTLine(runs: [run], string: run.text, ascent: run.font.ascent, descent: run.font.descent, leading: run.font.leading, width: run.width())
    CTLineDraw(line, in: context, at: CGPoint(x: 0, y: 0))
}

public func CTTypesetterCreateLine(_ typesetter: CTTypesetter, _ stringRange: CFRange) -> CTLine {
    let s = typesetter.attributedString.string
    let start = max(0, min(stringRange.location, s.count))
    let len = max(0, min(stringRange.length, s.count - start))
    let sub = String(Array(s)[start..<(start + len)])
    return CTLineCreateWithString(sub, typesetter.font)
}
public func CTTypesetterCreateLineWithOffset(_ typesetter: CTTypesetter, _ stringRange: CFRange, _ offset: Double) -> CTLine {
    return CTTypesetterCreateLine(typesetter, stringRange)
}
public func CTTypesetterSuggestLineBreak(_ typesetter: CTTypesetter, _ startIndex: CFIndex, _ width: Double) -> CFIndex {
    let s = typesetter.attributedString.string
    let start = max(0, min(Int(startIndex), s.count))
    let rest = String(Array(s)[start...])
    if rest.isEmpty { return 0 }
    var w: CGFloat = 0
    var n = 0
    for ch in rest {
        let a = typesetter.font.advance(forText: String(ch))
        if w + a > CGFloat(width) && n > 0 { break }
        w += a; n += 1
    }
    return CFIndex(n)
}
public func CTTypesetterSuggestLineBreakWithOffset(_ typesetter: CTTypesetter, _ startIndex: CFIndex, _ width: Double, _ offset: Double) -> CFIndex {
    return CTTypesetterSuggestLineBreak(typesetter, startIndex, width)
}
public func CTTypesetterSuggestClusterBreak(_ typesetter: CTTypesetter, _ startIndex: CFIndex, _ width: Double) -> CFIndex {
    return CTTypesetterSuggestLineBreak(typesetter, startIndex, width)
}
public func CTTypesetterSuggestClusterBreakWithOffset(_ typesetter: CTTypesetter, _ startIndex: CFIndex, _ width: Double, _ offset: Double) -> CFIndex {
    return CTTypesetterSuggestLineBreak(typesetter, startIndex, width)
}


public func CTParagraphStyleCreateCopy(_ paragraphStyle: CTParagraphStyle) -> CTParagraphStyle {
    return paragraphStyle.copyStyle()
}


// ---- P2.1: CTFontDescriptor creation + CTFontCollection + paragraph value ---

private func _ctAttrString(_ attrs: NSDictionary?, _ key: String) -> String? {
    guard let attrs = attrs else { return nil }
    guard let v = attrs.objectForKey(NSString(utf8String: key)) else { return nil }
    if let s = v as? NSString { return s.utf8String.map { String(cString: $0) } }
    return nil
}
private func _ctAttrNumber(_ attrs: NSDictionary?, _ key: String) -> Double? {
    guard let attrs = attrs else { return nil }
    guard let v = attrs.objectForKey(NSString(utf8String: key)) else { return nil }
    if let n = v as? NSNumber { return n.doubleValue }
    return nil
}

public func CTFontDescriptorCreateWithAttributes(_ attributes: CFDictionary) -> CTFontDescriptor {
    let d = attributes as NSDictionary
    let name = _ctAttrString(d, "NSFontNameAttribute") ?? _ctAttrString(d, "NSFontFamilyAttribute") ?? "Helvetica"
    let size = CGFloat(_ctAttrNumber(d, "NSFontSizeAttribute") ?? 12)
    let desc = CTFontDescriptor(name: name, size: size)
    if let fam = _ctAttrString(d, "NSFontFamilyAttribute") { desc.attributes["family"] = fam }
    return desc
}

public func CTFontDescriptorCreateCopyWithAttributes(_ original: CTFontDescriptor, _ attributes: CFDictionary) -> CTFontDescriptor {
    let d = attributes as NSDictionary
    let name = _ctAttrString(d, "NSFontNameAttribute") ?? _ctAttrString(d, "NSFontFamilyAttribute") ?? original.name
    let size = CGFloat(_ctAttrNumber(d, "NSFontSizeAttribute") ?? Double(original.size))
    let out = CTFontDescriptor(name: name, size: size)
    out.attributes = original.attributes
    if let fam = _ctAttrString(d, "NSFontFamilyAttribute") { out.attributes["family"] = fam }
    return out
}

public func CTFontDescriptorCreateCopyWithFamily(_ original: CTFontDescriptor, _ family: CFString) -> CTFontDescriptor? {
    let fam = family.utf8String.map { String(cString: $0) } ?? original.name
    let out = CTFontDescriptor(name: fam, size: original.size)
    out.attributes = original.attributes
    out.attributes["family"] = fam
    return out
}
public func CTFontDescriptorCreateCopyWithFeature(_ original: CTFontDescriptor, _ featureTypeIdentifier: CFNumber, _ featureSelectorIdentifier: CFNumber) -> CTFontDescriptor {
    return original.copy(withName: original.name, size: original.size)
}
public func CTFontDescriptorCreateCopyWithSymbolicTraits(_ original: CTFontDescriptor, _ symTraitValue: CTFontSymbolicTraits, _ symTraitMask: CTFontSymbolicTraits) -> CTFontDescriptor? {
    return original.copy(withName: original.name, size: original.size)
}
public func CTFontDescriptorCreateCopyWithVariation(_ original: CTFontDescriptor, _ variationIdentifier: CFNumber, _ variationValue: CGFloat) -> CTFontDescriptor {
    return original.copy(withName: original.name, size: original.size)
}
public func CTFontDescriptorCreateMatchingFontDescriptor(_ descriptor: CTFontDescriptor, _ mandatoryAttributes: CFSet?) -> CTFontDescriptor? {
    return descriptor
}
public func CTFontDescriptorCreateMatchingFontDescriptors(_ descriptor: CTFontDescriptor, _ mandatoryAttributes: CFSet?) -> CFArray? {
    let a = NSMutableArray()
    a.addObject(descriptor)
    return a
}
public func CTFontDescriptorCopyLocalizedAttribute(_ descriptor: CTFontDescriptor, _ attribute: CFString, _ language: UnsafeMutablePointer<Unmanaged<CFString>?>?) -> CFTypeRef? {
    return CTFontDescriptorCopyAttribute(descriptor, attribute)
}

// ---- CTFontCollection ------------------------------------------------------

nonisolated(unsafe) private var _dwCTCollections: [ObjectIdentifier: [CTFontDescriptor]] = [:]
nonisolated(unsafe) private var _dwCTCollectionQuery: [ObjectIdentifier: NSArray] = [:]

private func _ctCollKey(_ c: CTFontCollection) -> ObjectIdentifier { return ObjectIdentifier(c) }
private func _ctAvailableDescriptors() -> [CTFontDescriptor] {
    return [
        CTFontDescriptor(name: "DejaVuSans", size: 12),
        CTFontDescriptor(name: "DejaVuSans-Bold", size: 12),
        CTFontDescriptor(name: "DejaVuSansMono", size: 12),
    ]
}
public func CTFontCollectionCreateFromAvailableFonts(_ options: CFDictionary?) -> CTFontCollection {
    let c = CTFontCollection()
    _dwCTCollections[_ctCollKey(c)] = _ctAvailableDescriptors()
    return c
}
public func CTFontCollectionCreateWithFontDescriptors(_ queryDescriptors: CFArray?, _ options: CFDictionary?) -> CTFontCollection {
    let c = CTFontCollection()
    var out: [CTFontDescriptor] = []
    if let arr = queryDescriptors {
        // CFArray → NSArray bridging: use the NSArray count/objectAtIndex:
        // accessors (a plain `as? [Any]` cast yields an empty array here).
        let ns = arr as NSArray
        let n = ns.count
        for i in 0..<n {
            if let d = ns.objectAt(i) as? CTFontDescriptor { out.append(d) }
        }
    }
    _dwCTCollections[_ctCollKey(c)] = out
    if let q = queryDescriptors { _dwCTCollectionQuery[_ctCollKey(c)] = q }
    return c
}
public func CTFontCollectionCreateCopyWithFontDescriptors(_ original: CTFontCollection, _ queryDescriptors: CFArray?, _ options: CFDictionary?) -> CTFontCollection {
    return CTFontCollectionCreateWithFontDescriptors(queryDescriptors, options)
}
public func CTFontCollectionCopyQueryDescriptors(_ collection: CTFontCollection) -> CFArray? {
    return _dwCTCollectionQuery[_ctCollKey(collection)]
}
public func CTFontCollectionCopyExclusionDescriptors(_ collection: CTFontCollection) -> CFArray? { return nil }
public func CTFontCollectionCreateMatchingFontDescriptors(_ collection: CTFontCollection) -> CFArray? {
    let a = NSMutableArray()
    for d in _dwCTCollections[_ctCollKey(collection)] ?? [] { a.addObject(d) }
    return a
}
public func CTFontCollectionCreateMatchingFontDescriptorsForFamily(_ collection: CTFontCollection, _ familyName: CFString, _ options: CFDictionary?) -> CFArray? {
    let fam = familyName.utf8String.map { String(cString: $0) } ?? ""
    let a = NSMutableArray()
    for d in _dwCTCollections[_ctCollKey(collection)] ?? [] where d.name.hasPrefix(fam) || fam.isEmpty { a.addObject(d) }
    return a
}
public func CTFontCollectionCreateMatchingFontDescriptorsWithOptions(_ collection: CTFontCollection, _ options: CFDictionary?) -> CFArray? {
    return CTFontCollectionCreateMatchingFontDescriptors(collection)
}
public func CTFontCollectionCreateMatchingFontDescriptorsSortedWithCallback(_ collection: CTFontCollection, _ sortCallback: CTFontCollectionSortDescriptorsCallback?, _ refCon: UnsafeMutableRawPointer?) -> CFArray? {
    return CTFontCollectionCreateMatchingFontDescriptors(collection)
}
public func CTFontCollectionCopyFontAttributes(_ collection: CTFontCollection, _ attributeNames: CFSet, _ options: CTFontCollectionCopyOptions) -> CFArray {
    let a = NSMutableArray()
    for d in _dwCTCollections[_ctCollKey(collection)] ?? [] { a.addObject(CTFontDescriptorCopyAttributes(d)) }
    return a
}
public func CTFontCollectionCopyFontAttribute(_ collection: CTFontCollection, _ attributeName: CFString, _ options: CTFontCollectionCopyOptions) -> CFArray {
    let key = attributeName.utf8String.map { String(cString: $0) } ?? ""
    let a = NSMutableArray()
    for d in _dwCTCollections[_ctCollKey(collection)] ?? [] {
        if key == "NSFontNameAttribute" { a.addObject(NSString(utf8String: d.name)) }
        else if key == "NSFontSizeAttribute" { a.addObject(NSNumber(double: Double(d.size))) }
        else { a.addObject(NSString(utf8String: d.name)) }
    }
    return a
}
public func CTFontCollectionCreateMutableCopy(_ original: CTFontCollection) -> CTMutableFontCollection {
    let c = CTMutableFontCollection()
    _dwCTCollections[ObjectIdentifier(c)] = _dwCTCollections[_ctCollKey(original)] ?? []
    return c
}
public func CTFontCollectionSetQueryDescriptors(_ collection: CTMutableFontCollection, _ descriptors: CFArray?) {
    _dwCTCollectionQuery[ObjectIdentifier(collection)] = descriptors
}
public func CTFontCollectionSetExclusionDescriptors(_ collection: CTMutableFontCollection, _ descriptors: CFArray?) { }
public func CTFontCollectionGetTypeID() -> CFTypeID { return 0x43544643 }

// ---- CTParagraphStyleGetValueForSpecifier ---------------------------------
public func CTParagraphStyleGetValueForSpecifier(_ paragraphStyle: CTParagraphStyle, _ spec: CTParagraphStyleSpecifier, _ valueBufferSize: Int, _ valueBuffer: UnsafeMutableRawPointer) -> Bool {
    // CTParagraphStyleSpecifier is an imported C enum; compare by rawValue.
    var d: Double
    switch spec.rawValue {
    case 0: d = Double(paragraphStyle.alignment.rawValue)
    case 1: d = Double(paragraphStyle.firstLineHeadIndent)
    case 2: d = Double(paragraphStyle.headIndent)
    case 3: d = Double(paragraphStyle.tailIndent)
    case 5: d = Double(paragraphStyle.defaultTabInterval)
    case 6: d = Double(paragraphStyle.lineBreakMode)
    case 7: d = Double(paragraphStyle.lineHeightMultiple)
    case 8: d = Double(paragraphStyle.maximumLineHeight)
    case 9: d = Double(paragraphStyle.minimumLineHeight)
    case 10: d = Double(paragraphStyle.lineSpacing)
    case 11: d = Double(paragraphStyle.paragraphSpacing)
    case 12: d = Double(paragraphStyle.paragraphSpacingBefore)
    case 13: d = Double(paragraphStyle.baseWritingDirection)
    default: return false
    }
    if valueBufferSize >= MemoryLayout<CGFloat>.size { valueBuffer.assumingMemoryBound(to: CGFloat.self).pointee = CGFloat(d); return true }
    if valueBufferSize >= MemoryLayout<Int32>.size { valueBuffer.assumingMemoryBound(to: Int32.self).pointee = Int32(d); return true }
    return false
}
