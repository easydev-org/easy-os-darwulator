// P2.1: CTFont full surface — metrics, path-for-glyph, bounding boxes,
// glyph drawing, traits/attributes, graphics-font bridge.  The stub files
// (CoreTextGlobalsP32 / CoreTextSurfaceP31) call these `_dwCTFont*` helpers.

import Foundation
import CoreGraphics

private let _dwCTBold: UInt32 = 1 << 0
private let _dwCTItalic: UInt32 = 1 << 1
private let _dwCTMono: UInt32 = 1 << 10
private let _dwCTVertical: UInt32 = 1 << 12
private let _dwCTColorGlyph: UInt32 = 1 << 13
private let _dwCTExpanded: UInt32 = 1 << 5
private let _dwCTCondensed: UInt32 = 1 << 6

func _dwCTFontTraits(_ font: CTFont) -> UInt32 {
    let l = font.fontName.lowercased()
    var t: UInt32 = 0
    if l.contains("bold") || l.contains("heavy") || l.contains("black") { t |= _dwCTBold }
    if l.contains("italic") || l.contains("oblique") { t |= _dwCTItalic }
    if l.contains("mono") || l.contains("courier") || l.contains("menlo") { t |= _dwCTMono }
    return t
}

func _dwCTFontBBox(_ font: CTFont) -> CGRect {
    return font.boundingBox
}

func _dwCTFontUnderlinePosition(_ font: CTFont) -> CGFloat { return -font.pointSize * 0.1 }
func _dwCTFontUnderlineThickness(_ font: CTFont) -> CGFloat { return max(1, font.pointSize * 0.055) }
func _dwCTFontSlantAngle(_ font: CTFont) -> CGFloat { return (_dwCTFontTraits(font) & _dwCTItalic) != 0 ? -12 : 0 }

func _dwCTFontPathForGlyph(_ font: CTFont, _ gid: CGGlyph, _ matrix: UnsafePointer<CGAffineTransform>?) -> CGPath? {
    let polys = font.outline(forGlyph: gid)
    if polys.isEmpty { return nil }
    let u = font.unitsPerEm > 0 ? font.unitsPerEm : 1000
    let s = font.pointSize / u
    let m = matrix?.pointee ?? .identity
    let path = CGMutablePath()
    for poly in polys {
        if poly.isEmpty { continue }
        var first = true
        for p in poly {
            var q = CGPoint(x: p.x * s, y: p.y * s)
            if !m.isIdentity { q = q.applying(m) }
            if first { path.move(to: q); first = false } else { path.addLine(to: q) }
        }
        path.closeSubpath()
    }
    return path
}

func _dwCTFontGlyphBox(_ font: CTFont, _ gid: CGGlyph) -> CGRect {
    let polys = font.outline(forGlyph: gid)
    if polys.isEmpty { return .zero }
    var minX = CGFloat.greatestFiniteMagnitude, minY = CGFloat.greatestFiniteMagnitude
    var maxX = -CGFloat.greatestFiniteMagnitude, maxY = -CGFloat.greatestFiniteMagnitude
    for poly in polys {
        for p in poly {
            if p.x < minX { minX = p.x }
            if p.x > maxX { maxX = p.x }
            if p.y < minY { minY = p.y }
            if p.y > maxY { maxY = p.y }
        }
    }
    return CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
}

/// Bounding box of a glyph in points, baseline at y=0 with y up (CG coords).
func _dwCTFontGlyphBounds(_ font: CTFont, _ gid: CGGlyph) -> CGRect {
    let b = _dwCTFontGlyphBox(font, gid)
    let u = font.unitsPerEm > 0 ? font.unitsPerEm : 1000
    let s = font.pointSize / u
    return CGRect(x: b.minX * s, y: b.minY * s, width: b.width * s, height: b.height * s)
}

func _dwCTFontDrawGlyphs(_ font: CTFont, _ glyphs: UnsafePointer<CGGlyph>, _ positions: UnsafePointer<CGPoint>, _ count: Int, _ ctx: CGContext) {
    let w = ctx.width, h = ctx.height
    var buf = ctx._rasterBuffer()
    let comps = ctx.fillColor.components
    let color: (CGFloat, CGFloat, CGFloat, CGFloat)
    if comps.count >= 4 { color = (comps[0], comps[1], comps[2], comps[3]) }
    else if comps.count == 2 { color = (comps[0], comps[0], comps[0], comps[1]) }
    else { color = (0, 0, 0, 1) }
    // y-up CG positions -> y-down rasterizer baseline.
    let clipRect = ctx._currentClipRect()
    for i in 0..<count {
        let p = positions[i]
        font.rasterizeGlyph(gid: glyphs[i], originX: p.x, baselineY: CGFloat(Double(h) - Double(p.y)),
                            width: w, height: h, rgba: &buf, color: color, alpha: 1, clip: clipRect)
    }
    ctx._setRasterBuffer(buf)
}

func _dwCTFontCopyTraits(_ font: CTFont) -> CFDictionary {
    let d = NSDictionary()
    d.setString(NSString(utf8String: "NSFontNameAttribute"), NSString(utf8String: font.fontName))
    d.setNumber(NSString(utf8String: "NSFontSizeAttribute"), NSNumber(double: Double(font.pointSize)))
    d.setNumber(NSString(utf8String: "NSFontSymbolicTraits"), NSNumber(int64: Int64(_dwCTFontTraits(font))))
    return d
}

func _dwCTFontCopyAttribute(_ font: CTFont, _ attr: CFString) -> CFTypeRef? {
    let k = attr.utf8String.map { String(cString: $0) } ?? ""
    switch k {
    case "NSFontNameAttribute": return NSString(utf8String: font.fontName)
    case "NSFontSizeAttribute": return NSNumber(double: Double(font.pointSize))
    case "NSFontSymbolicTraits": return NSNumber(int64: Int64(_dwCTFontTraits(font)))
    default: return nil
    }
}

func _dwCTFontCopyGraphicsFont(_ font: CTFont) -> CGFont {
    return _cgFontMake(handle: font.handle, name: font.fontName)
}

func _dwCTFontCreateWithGraphicsFont(_ gf: CGFont, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?, _ attrs: CTFontDescriptor?) -> CTFont {
    let name = _cgFontNameFor(gf)
    let f = CTFont(handle: _cgFontHandle(gf), pointSize: size, name: name,
                   descriptor: attrs ?? CTFontDescriptor(name: name, size: size))
    if let m = matrix { f.matrix = m.pointee }
    return f
}

func _dwCTFontGlyphWithName(_ font: CTFont, _ glyphName: CFString) -> CGGlyph {
    let s = glyphName.utf8String.map { String(cString: $0) } ?? ""
    if s.count == 1, let u = s.unicodeScalars.first { return font.glyphID(forCharacter: u.value) }
    if s == "space" { return font.glyphID(forCharacter: 32) }
    return 0
}

func _dwCTFontCopyName(_ font: CTFont, _ key: CFString) -> CFString? {
    let k = key.utf8String.map { String(cString: $0) } ?? ""
    if k.contains("PostScript") || k.contains("Full") || k.contains("Family") { return NSString(utf8String: font.fontName) }
    return NSString(utf8String: font.fontName)
}

func _dwCTFontCreateCopyWithAttributes(_ font: CTFont, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?, _ attrs: CTFontDescriptor?) -> CTFont {
    let d = attrs ?? font.descriptor
    let f = CTFont(handle: font.handle, pointSize: size, name: d.name.isEmpty ? font.fontName : d.name, descriptor: d)
    f.matrix = matrix?.pointee ?? font.matrix
    return f
}

func _dwCTFontCreateCopyWithTraits(_ font: CTFont, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?, _ value: CTFontSymbolicTraits, _ mask: CTFontSymbolicTraits) -> CTFont? {
    // DejaVu family variants: pick the file by the requested traits.
    var name = font.fontName
    if (value.rawValue & _dwCTBold) != 0 && (mask.rawValue & _dwCTBold) != 0 { name = "DejaVuSans-Bold" }
    if (value.rawValue & _dwCTItalic) != 0 && (mask.rawValue & _dwCTItalic) != 0 { name = "DejaVuSans-Oblique" }
    let f = CTFont.font(name: name, size: size)
    f.matrix = matrix?.pointee ?? font.matrix
    return f
}
