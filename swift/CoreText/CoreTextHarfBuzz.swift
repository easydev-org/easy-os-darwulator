// P2.1: real OpenType shaping through HarfBuzz (dlopen libharfbuzz.so.0).
//
// The TrueType parser in text_shims.rs gives glyph ids/advances/kerning, but
// proper shaping (GSUB/GPOS, ligatures, mark positioning, kerning pairs) needs
// HarfBuzz.  This file binds the small HarfBuzz C API used for shaping a line
// and exposes `_dwHarfBuzzShape(...)` (glyph ids, advances, offsets, clusters).
import Foundation

private typealias HBGlyphInfo = (codepoint: UInt32, mask: UInt32, cluster: UInt32, var1: UInt32, var2: UInt32)
private typealias HBGlyphPos = (x_advance: Int32, y_advance: Int32, x_offset: Int32, y_offset: Int32, var: UInt32)

private let _hbLib: UnsafeMutableRawPointer? = {
    return _dwHostDlopen("libharfbuzz.so.0", 2) ?? _dwHostDlopen("libharfbuzz.so", 2)
}()
@_silgen_name("dw_host_dlopen")
private func _dwHostDlopen(_ name: UnsafePointer<CChar>?, _ flags: Int32) -> UnsafeMutableRawPointer?
@_silgen_name("dw_host_dlsym")
private func _dwHostDlsym(_ handle: UnsafeMutableRawPointer?, _ name: UnsafePointer<CChar>?) -> UnsafeMutableRawPointer?

@_silgen_name("dw_fs_read_file")
private func _dwFSReadFile(_ path: UnsafePointer<CChar>?, _ outLen: UnsafeMutablePointer<Int>?) -> UnsafeMutableRawPointer?
@_silgen_name("dw_fs_free")
private func _dwFSFree(_ p: UnsafeMutableRawPointer?)

private func _hbSym<T>(_ name: String, _ type: T.Type) -> T? {
    guard let lib = _hbLib else { return nil }
    let p = name.withCString { _dwHostDlsym(lib, $0) }
    guard let sym = p else { return nil }
    return unsafeBitCast(sym, to: T.self)
}

/// Shape `text` with the font file at `fontPath` at `pointSize` (scale =
/// unitsPerEm of the font) and return the HarfBuzz glyph stream.
public struct HBShapedGlyph {
    public var glyph: UInt32
    public var advance: CGFloat      // in points
    public var xOffset: CGFloat
    public var yOffset: CGFloat
    public var cluster: Int
}

public func harfbuzzShape(text: String, fontPath: String, pointSize: CGFloat) -> [HBShapedGlyph]? {
    typealias FnCreate = @convention(c) () -> UnsafeMutableRawPointer?
    typealias FnAdd = @convention(c) (UnsafeMutableRawPointer?, UnsafePointer<CChar>?, Int32, UInt32, Int32) -> Void
    typealias FnGuess = @convention(c) (UnsafeMutableRawPointer?) -> Void
    typealias FnInfos = @convention(c) (UnsafeMutableRawPointer?, UnsafeMutablePointer<UInt32>?) -> UnsafeMutableRawPointer?
    typealias FnPos = @convention(c) (UnsafeMutableRawPointer?, UnsafeMutablePointer<UInt32>?) -> UnsafeMutableRawPointer?
    typealias FnDestroy = @convention(c) (UnsafeMutableRawPointer?) -> Void
    typealias FnBlobCreate = @convention(c) (UnsafePointer<CChar>?, UInt32, Int32, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?
    typealias FnFaceCreate = @convention(c) (UnsafeMutableRawPointer?, UInt32) -> UnsafeMutableRawPointer?
    typealias FnFontCreate = @convention(c) (UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?
    typealias FnOtSet = @convention(c) (UnsafeMutableRawPointer?) -> Void
    typealias FnScale = @convention(c) (UnsafeMutableRawPointer?, Int32, Int32) -> Void
    typealias FnShape = @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, UInt32) -> Void
    guard let create = _hbSym("hb_buffer_create", FnCreate.self),
          let add = _hbSym("hb_buffer_add_utf8", FnAdd.self),
          let guess = _hbSym("hb_buffer_guess_segment_properties", FnGuess.self),
          let infos = _hbSym("hb_buffer_get_glyph_infos", FnInfos.self),
          let positions = _hbSym("hb_buffer_get_glyph_positions", FnPos.self),
          let destroy = _hbSym("hb_buffer_destroy", FnDestroy.self),
          let blobCreate = _hbSym("hb_blob_create", FnBlobCreate.self),
          let faceCreate = _hbSym("hb_face_create", FnFaceCreate.self),
          let fontCreate = _hbSym("hb_font_create", FnFontCreate.self),
          let otSet = _hbSym("hb_ot_font_set_funcs", FnOtSet.self),
          let setScale = _hbSym("hb_font_set_scale", FnScale.self),
          let shape = _hbSym("hb_shape", FnShape.self) else { return nil }
    // Read the font bytes through the fs shim (FileManager.contents(atPath:)
    // is a stub in this Foundation).
    var len = 0
    guard let raw = fontPath.withCString({ _dwFSReadFile($0, &len) }), len > 12 else { return nil }
    let bytes = raw.assumingMemoryBound(to: UInt8.self)
    let blob = blobCreate(UnsafePointer<CChar>(OpaquePointer(bytes)), UInt32(len), 1, nil, nil)
    guard let b = blob else { return nil }
    guard let face = faceCreate(b, 0), let font = fontCreate(face) else { return nil }
    otSet(font)
    // DejaVu unitsPerEm = 2048 (read from head table at offset 18)
    var upem: Int32 = 2048
    if len >= 20 { upem = Int32(bytes[18]) << 8 | Int32(bytes[19]) }
    if upem <= 0 { upem = 2048 }
    setScale(font, upem, upem)
    guard let buf = create() else { return nil }
    let utf8 = Array(text.utf8)
    utf8.withUnsafeBufferPointer { p in
        add(buf, p.baseAddress.map { UnsafePointer<CChar>(OpaquePointer($0)) }, Int32(utf8.count), 0, -1)
    }
    guess(buf)
    shape(font, buf, nil, 0)
    var count: UInt32 = 0
    guard let infoPtr = infos(buf, &count), let posPtr = positions(buf, &count) else {
        destroy(buf); return nil
    }
    let info = infoPtr.assumingMemoryBound(to: HBGlyphInfo.self)
    let pos = posPtr.assumingMemoryBound(to: HBGlyphPos.self)
    let scale = Double(pointSize) / Double(upem)
    var out: [HBShapedGlyph] = []
    out.reserveCapacity(Int(count))
    for i in 0..<Int(count) {
        let g = info[i], p = pos[i]
        out.append(HBShapedGlyph(glyph: g.codepoint,
                                 advance: CGFloat(Double(p.x_advance) * scale),
                                 xOffset: CGFloat(Double(p.x_offset) * scale),
                                 yOffset: CGFloat(Double(p.y_offset) * scale),
                                 cluster: Int(g.cluster)))
    }
    destroy(buf)
    return out
}


/// Shape `text` with a CTFont: resolves the font's TTF path, shapes with
/// HarfBuzz, and returns the glyph stream (nil when HarfBuzz is unavailable).
public func harfbuzzShape(text: String, font: CTFont, color: (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 1)) -> [HBShapedGlyph]? {
    guard let path = _ctResolveFontPath(font.fontName) else { return nil }
    return harfbuzzShape(text: text, fontPath: path, pointSize: font.pointSize)
}

/// Build a CTLine whose glyphs/positions come from HarfBuzz shaping (real
/// OpenType GSUB/GPOS: kerning pairs, ligatures, mark positioning).
public func CTLineCreateWithStringHarfBuzz(_ string: String, _ font: CTFont, color: (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 1)) -> CTLine {
    guard let shaped = harfbuzzShape(text: string, font: font), !shaped.isEmpty else {
        return CTLineCreateWithString(string, font, color: color)
    }
    var glyphs: [CGGlyph] = []
    var positions: [CGPoint] = []
    var advances: [CGSize] = []
    var indices: [Int] = []
    var x: CGFloat = 0
    for s in shaped {
        glyphs.append(CGGlyph(truncatingIfNeeded: s.glyph))
        positions.append(CGPoint(x: x + s.xOffset, y: s.yOffset))
        advances.append(CGSize(width: s.advance, height: 0))
        indices.append(s.cluster)
        x += s.advance
    }
    let run = CTRun(font: font, glyphs: glyphs, positions: positions, advances: advances,
                    stringIndices: indices,
                    attributes: [CTAttribute.foregroundColor: CGColor(red: color.0, green: color.1, blue: color.2, alpha: color.3)],
                    text: string)
    return CTLine(runs: [run], string: string, ascent: font.ascent, descent: font.descent, leading: font.leading, width: x)
}
