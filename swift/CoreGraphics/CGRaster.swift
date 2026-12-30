
// =====================================================================
// Software pixel rasterizer for CGContext's recorded command stream.
// Turns the headless op list into RGBA8 / XRGB8888 pixels so SwiftUI and
// AppKit windows can be presented on a framebuffer (e.g. /dev/fb0).
// =====================================================================


@_silgen_name("dw_ct_default_font")
private func _cgDefaultFont() -> Int
@_silgen_name("dw_ct_font_units")
private func _cgFontUnits(_ h: Int) -> Double
@_silgen_name("dw_ct_font_ascent")
private func _cgFontAscent(_ h: Int) -> Double
@_silgen_name("dw_ct_font_descent")
private func _cgFontDescent(_ h: Int) -> Double
@_silgen_name("dw_ct_font_glyph_id")
private func _cgGlyphID(_ h: Int, _ cp: UInt32) -> UInt16
@_silgen_name("dw_ct_font_advance")
private func _cgGlyphAdvance(_ h: Int, _ gid: UInt16) -> Double
@_silgen_name("dw_ct_font_advance_px")
private func _cgGlyphAdvancePx(_ h: Int, _ gid: UInt16, _ size: Double, _ wght: Double) -> Double
@_silgen_name("dw_ct_font_kern")
private func _cgGlyphKern(_ h: Int, _ a: UInt16, _ b: UInt16) -> Double
@_silgen_name("dw_ct_font_rasterize")
private func _cgRasterizeGlyph(_ h: Int, _ gid: UInt16, _ size: Double, _ wght: Double, _ ox: Double, _ by: Double,
                               _ w: Int, _ hgt: Int, _ rgba: UnsafeMutablePointer<UInt8>?,
                               _ r: Double, _ g: Double, _ b: Double, _ a: Double, _ alphaMul: Double,
                               _ clip: UnsafePointer<Double>?)

private var _cgCachedFont: Int = -1

private func _srgbToLinear(_ c: Double) -> Double {
    return c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
}
private func _linearToSrgb(_ c: Double) -> Double {
    let x = max(0, min(1, c))
    return x <= 0.0031308 ? 12.92 * x : 1.055 * pow(x, 1.0 / 2.4) - 0.055
}
private func _rgbToOklab(_ r: Double, _ g: Double, _ b: Double) -> (Double, Double, Double) {
    let lr = _srgbToLinear(r), lg = _srgbToLinear(g), lb = _srgbToLinear(b)
    let l = 0.4122214708 * lr + 0.5363325363 * lg + 0.0514459929 * lb
    let m = 0.2119034982 * lr + 0.6806995451 * lg + 0.1073969566 * lb
    let s = 0.0883024619 * lr + 0.2817188376 * lg + 0.6299787005 * lb
    let l_ = cbrt(l), m_ = cbrt(m), s_ = cbrt(s)
    return (0.2104542553 * l_ + 0.7936177850 * m_ - 0.0040720468 * s_,
            1.9779984951 * l_ - 2.4285922050 * m_ + 0.4505937099 * s_,
            0.0259040371 * l_ + 0.7827717662 * m_ - 0.8086757660 * s_)
}
private func _oklabToRgb(_ L: Double, _ a: Double, _ b: Double) -> (Double, Double, Double) {
    let l_ = L + 0.3963377774 * a + 0.2158037573 * b
    let m_ = L - 0.1055613458 * a - 0.0638541728 * b
    let s_ = L - 0.0894841775 * a - 1.2914855480 * b
    let l = l_ * l_ * l_, m = m_ * m_ * m_, s = s_ * s_ * s_
    let r = 4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s
    let g = -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s
    let bl = -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s
    return (_linearToSrgb(r), _linearToSrgb(g), _linearToSrgb(bl))
}

private struct _RColor {
    var r: Double, g: Double, b: Double, a: Double
}

private struct _RState {
    var fill: _RColor = _RColor(r: 0, g: 0, b: 0, a: 1)
    var stroke: _RColor = _RColor(r: 0, g: 0, b: 0, a: 1)
    var alpha: Double = 1
    var lineWidth: Double = 1
    var tx: Double = 0
    var ty: Double = 0
    var a: Double = 1
    var b: Double = 0
    var c: Double = 0
    var d: Double = 1
    var clip: CGRect? = nil
    var clipPath: [_RSubpath]? = nil
    var blend: Int = 0
    var shadowBlur: Double = 0
    var shadowDX: Double = 0
    var shadowDY: Double = 0
    var shadowColor: _RColor = _RColor(r: 0, g: 0, b: 0, a: 0.35)
    var lineDashPhase: Double = 0
    var lineDash: [Double] = []
    var lineCap: Int = 0
    var lineJoin: Int = 0
}

private struct _RPoint { var x: Double; var y: Double }

private struct _RSubpath { var points: [_RPoint] = []; var closed: Bool = false }

/// Minimal 8x8 bitmap font (public-domain VGA-style glyphs, ASCII 0x20..0x7E).
private let _dwFont8x8: [[UInt8]] = [
    [0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00], // space
    [0x18,0x3C,0x3C,0x18,0x18,0x00,0x18,0x00], // !
    [0x36,0x36,0x00,0x00,0x00,0x00,0x00,0x00], // "
    [0x36,0x36,0x7F,0x36,0x7F,0x36,0x36,0x00], // #
    [0x0C,0x3E,0x03,0x1E,0x30,0x1F,0x0C,0x00], // $
    [0x00,0x63,0x33,0x18,0x0C,0x66,0x63,0x00], // %
    [0x1C,0x36,0x1C,0x6E,0x3B,0x33,0x6E,0x00], // &
    [0x06,0x06,0x03,0x00,0x00,0x00,0x00,0x00], // '
    [0x18,0x0C,0x06,0x06,0x06,0x0C,0x18,0x00], // (
    [0x06,0x0C,0x18,0x18,0x18,0x0C,0x06,0x00], // )
    [0x00,0x66,0x3C,0xFF,0x3C,0x66,0x00,0x00], // *
    [0x00,0x0C,0x0C,0x3F,0x0C,0x0C,0x00,0x00], // +
    [0x00,0x00,0x00,0x00,0x00,0x0C,0x0C,0x06], // ,
    [0x00,0x00,0x00,0x3F,0x00,0x00,0x00,0x00], // -
    [0x00,0x00,0x00,0x00,0x00,0x0C,0x0C,0x00], // .
    [0x60,0x30,0x18,0x0C,0x06,0x03,0x01,0x00], // /
    [0x3E,0x63,0x73,0x7B,0x6F,0x67,0x3E,0x00], // 0
    [0x0C,0x0E,0x0C,0x0C,0x0C,0x0C,0x3F,0x00], // 1
    [0x1E,0x33,0x30,0x1C,0x06,0x33,0x3F,0x00], // 2
    [0x1E,0x33,0x30,0x1C,0x30,0x33,0x1E,0x00], // 3
    [0x38,0x3C,0x36,0x33,0x7F,0x30,0x78,0x00], // 4
    [0x3F,0x03,0x1F,0x30,0x30,0x33,0x1E,0x00], // 5
    [0x1C,0x06,0x03,0x1F,0x33,0x33,0x1E,0x00], // 6
    [0x3F,0x33,0x30,0x18,0x0C,0x0C,0x0C,0x00], // 7
    [0x1E,0x33,0x33,0x1E,0x33,0x33,0x1E,0x00], // 8
    [0x1E,0x33,0x33,0x3E,0x30,0x18,0x0E,0x00], // 9
    [0x00,0x0C,0x0C,0x00,0x00,0x0C,0x0C,0x00], // :
    [0x00,0x0C,0x0C,0x00,0x00,0x0C,0x0C,0x06], // ;
    [0x18,0x0C,0x06,0x03,0x06,0x0C,0x18,0x00], // <
    [0x00,0x00,0x3F,0x00,0x00,0x3F,0x00,0x00], // =
    [0x06,0x0C,0x18,0x30,0x18,0x0C,0x06,0x00], // >
    [0x1E,0x33,0x30,0x18,0x0C,0x00,0x0C,0x00], // ?
    [0x3E,0x63,0x7B,0x7B,0x7B,0x03,0x1E,0x00], // @
    [0x0C,0x1E,0x33,0x33,0x3F,0x33,0x33,0x00], // A
    [0x3F,0x66,0x66,0x3E,0x66,0x66,0x3F,0x00], // B
    [0x3C,0x66,0x03,0x03,0x03,0x66,0x3C,0x00], // C
    [0x1F,0x36,0x66,0x66,0x66,0x36,0x1F,0x00], // D
    [0x7F,0x46,0x16,0x1E,0x16,0x46,0x7F,0x00], // E
    [0x7F,0x46,0x16,0x1E,0x16,0x06,0x0F,0x00], // F
    [0x3C,0x66,0x03,0x03,0x73,0x66,0x7C,0x00], // G
    [0x33,0x33,0x33,0x3F,0x33,0x33,0x33,0x00], // H
    [0x1E,0x0C,0x0C,0x0C,0x0C,0x0C,0x1E,0x00], // I
    [0x78,0x30,0x30,0x30,0x33,0x33,0x1E,0x00], // J
    [0x67,0x66,0x36,0x1E,0x36,0x66,0x67,0x00], // K
    [0x0F,0x06,0x06,0x06,0x46,0x66,0x7F,0x00], // L
    [0x63,0x77,0x7F,0x7F,0x6B,0x63,0x63,0x00], // M
    [0x63,0x67,0x6F,0x7B,0x73,0x63,0x63,0x00], // N
    [0x1C,0x36,0x63,0x63,0x63,0x36,0x1C,0x00], // O
    [0x3F,0x66,0x66,0x3E,0x06,0x06,0x0F,0x00], // P
    [0x1E,0x33,0x33,0x33,0x3B,0x1E,0x38,0x00], // Q
    [0x3F,0x66,0x66,0x3E,0x36,0x66,0x67,0x00], // R
    [0x1E,0x33,0x07,0x0E,0x38,0x33,0x1E,0x00], // S
    [0x3F,0x2D,0x0C,0x0C,0x0C,0x0C,0x1E,0x00], // T
    [0x33,0x33,0x33,0x33,0x33,0x33,0x3F,0x00], // U
    [0x33,0x33,0x33,0x33,0x33,0x1E,0x0C,0x00], // V
    [0x63,0x63,0x63,0x6B,0x7F,0x77,0x63,0x00], // W
    [0x63,0x63,0x36,0x1C,0x1C,0x36,0x63,0x00], // X
    [0x33,0x33,0x33,0x1E,0x0C,0x0C,0x1E,0x00], // Y
    [0x7F,0x63,0x31,0x18,0x4C,0x66,0x7F,0x00], // Z
    [0x1E,0x06,0x06,0x06,0x06,0x06,0x1E,0x00], // [
    [0x03,0x06,0x0C,0x18,0x30,0x60,0x40,0x00], // backslash
    [0x1E,0x18,0x18,0x18,0x18,0x18,0x1E,0x00], // ]
    [0x08,0x1C,0x36,0x63,0x00,0x00,0x00,0x00], // ^
    [0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xFF], // _
    [0x0C,0x0C,0x18,0x00,0x00,0x00,0x00,0x00], // `
    [0x00,0x00,0x1E,0x30,0x3E,0x33,0x6E,0x00], // a
    [0x07,0x06,0x06,0x3E,0x66,0x66,0x3B,0x00], // b
    [0x00,0x00,0x1E,0x33,0x03,0x33,0x1E,0x00], // c
    [0x38,0x30,0x30,0x3E,0x33,0x33,0x6E,0x00], // d
    [0x00,0x00,0x1E,0x33,0x3F,0x03,0x1E,0x00], // e
    [0x1C,0x36,0x06,0x0F,0x06,0x06,0x0F,0x00], // f
    [0x00,0x00,0x6E,0x33,0x33,0x3E,0x30,0x1F], // g
    [0x07,0x06,0x36,0x6E,0x66,0x66,0x67,0x00], // h
    [0x0C,0x00,0x0E,0x0C,0x0C,0x0C,0x1E,0x00], // i
    [0x30,0x00,0x30,0x30,0x30,0x33,0x33,0x1E], // j
    [0x07,0x06,0x66,0x36,0x1E,0x36,0x67,0x00], // k
    [0x0E,0x0C,0x0C,0x0C,0x0C,0x0C,0x1E,0x00], // l
    [0x00,0x00,0x33,0x7F,0x7F,0x6B,0x63,0x00], // m
    [0x00,0x00,0x1F,0x33,0x33,0x33,0x33,0x00], // n
    [0x00,0x00,0x1E,0x33,0x33,0x33,0x1E,0x00], // o
    [0x00,0x00,0x3B,0x66,0x66,0x3E,0x06,0x0F], // p
    [0x00,0x00,0x6E,0x33,0x33,0x3E,0x30,0x78], // q
    [0x00,0x00,0x3B,0x6E,0x66,0x06,0x0F,0x00], // r
    [0x00,0x00,0x3E,0x03,0x1E,0x30,0x1F,0x00], // s
    [0x08,0x0C,0x3E,0x0C,0x0C,0x2C,0x18,0x00], // t
    [0x00,0x00,0x33,0x33,0x33,0x33,0x6E,0x00], // u
    [0x00,0x00,0x33,0x33,0x33,0x1E,0x0C,0x00], // v
    [0x00,0x00,0x63,0x6B,0x7F,0x7F,0x36,0x00], // w
    [0x00,0x00,0x63,0x36,0x1C,0x36,0x63,0x00], // x
    [0x00,0x00,0x33,0x33,0x33,0x3E,0x30,0x1F], // y
    [0x00,0x00,0x3F,0x19,0x0C,0x26,0x3F,0x00], // z
    [0x38,0x0C,0x0C,0x07,0x0C,0x0C,0x38,0x00], // {
    [0x18,0x18,0x18,0x00,0x18,0x18,0x18,0x00], // |
    [0x07,0x0C,0x0C,0x38,0x0C,0x0C,0x07,0x00], // }
    [0x6E,0x3B,0x00,0x00,0x00,0x00,0x00,0x00], // ~
]



/// Measure text width using the TrueType font backend (falls back to the
/// legacy 0.55 em ASCII metric when no font is available).
public func CGTextWidth(_ text: String, _ fontSize: CGFloat) -> CGFloat {
    return CGTextWidth(text, fontSize, 400)
}
public func CGTextWidth(_ text: String, _ fontSize: CGFloat, _ weight: Double) -> CGFloat {
    let h = _cgDefaultFont()
    if h == 0 {
        var w: CGFloat = 0
        for ch in text { w += ch.unicodeScalars.first!.value < 128 ? fontSize * 0.55 : fontSize }
        return w
    }
    let s = fontSize / CGFloat(_cgFontUnits(h) > 0 ? _cgFontUnits(h) : 1000)
    var w: CGFloat = 0
    var prev: UInt16 = 0
    var hasPrev = false
    for ch in text {
        let cp = ch.unicodeScalars.first?.value ?? 32
        let g = _cgGlyphID(h, cp)
        if hasPrev { w += CGFloat(_cgGlyphKern(h, prev, g)) * s }
        w += CGFloat(_cgGlyphAdvancePx(h, g, Double(fontSize), weight))
        prev = g; hasPrev = true
    }
    return w
}

/// Optical-size (opsz) advance scale: SF Pro Display at large sizes is
/// tighter than the Text instance (opsz 17) stored in hmtx.
func _cgOpszScale(_ fontSize: CGFloat) -> CGFloat {
    let f = Double(fontSize)
    if f <= 20 { return 1.0 }
    return CGFloat(max(0.80, 1.0 - (f - 20.0) * (1.0 - 0.80) / 8.0))
}

public func CGTextAscent(_ fontSize: CGFloat) -> CGFloat {
    let h = _cgDefaultFont()
    if h == 0 { return fontSize * 0.8 }
    let u = _cgFontUnits(h)
    return CGFloat(_cgFontAscent(h)) * fontSize / CGFloat(u > 0 ? u : 1000)
}

public func CGTextDescent(_ fontSize: CGFloat) -> CGFloat {
    let h = _cgDefaultFont()
    if h == 0 { return fontSize * 0.2 }
    let u = _cgFontUnits(h)
    return CGFloat(-_cgFontDescent(h)) * fontSize / CGFloat(u > 0 ? u : 1000)
}

public final class _CGRaster {
    public let width: Int
    public let height: Int
    /// RGBA8 pixels, row-major (4 bytes per pixel).
    public var pixels: [UInt8]

    public init(width: Int, height: Int) {
        self.width = max(1, width)
        self.height = max(1, height)
        self.pixels = [UInt8](repeating: 0, count: self.width * self.height * 4)
    }

    // ---- pixel helpers ----
    private var _activeClipPath: [_RSubpath]? = nil

    private func pointInClipPath(_ x: Double, _ y: Double, _ subs: [_RSubpath]) -> Bool {
        var inside = false
        for sp in subs {
            let pts = sp.points
            let n = pts.count
            if n < 3 { continue }
            var i = 0
            var j = n - 1
            while i < n {
                let a = pts[i], b = pts[j]
                if ((a.y > y) != (b.y > y)) && (x < (b.x - a.x) * (y - a.y) / (b.y - a.y) + a.x) { inside.toggle() }
                j = i; i += 1
            }
        }
        return inside
    }

    private var _blendMode: Int = 0

    /// Blend one source pixel over the destination using `_blendMode`.
    private func blend(_ x: Int, _ y: Int, _ c: _RColor, _ alphaMul: Double) {
        if x < 0 || y < 0 || x >= width || y >= height { return }
        var clipCov = 1.0
        if let cp = _activeClipPath {
            // 8x8 supersampled clip coverage (anti-aliased path clip like CG).
            var inside = 0
            for sy in 0..<8 {
                for sx in 0..<8 {
                    let px = Double(x) + (Double(sx) + 0.5) / 8.0
                    let py = Double(y) + (Double(sy) + 0.5) / 8.0
                    if pointInClipPath(px, py, cp) { inside += 1 }
                }
            }
            if inside == 0 { return }
            clipCov = Double(inside) / 64.0
        }
        let a = max(0, min(1, c.a * alphaMul * clipCov))
        if a <= 0 { return }
        let i = (y * width + x) * 4
        // Fast path: fully opaque source in normal blend mode -> store source
        // colour (bit-identical to the general formula with a == 1).
        if a >= 1.0 && _blendMode == 0 {
            pixels[i] = UInt8(max(0, min(255, Int((c.r * 255).rounded()))))
            pixels[i + 1] = UInt8(max(0, min(255, Int((c.g * 255).rounded()))))
            pixels[i + 2] = UInt8(max(0, min(255, Int((c.b * 255).rounded()))))
            pixels[i + 3] = 255
            return
        }
        let dr = Double(pixels[i]) / 255.0, dg = Double(pixels[i + 1]) / 255.0
        let db = Double(pixels[i + 2]) / 255.0, da = Double(pixels[i + 3]) / 255.0
        // Separable blend functions B(cb, cs) per W3C compositing spec.
        func bf(_ cb: Double, _ cs: Double, _ mode: Int) -> Double {
            switch mode {
            case 1: return cb * cs                       // multiply
            case 2: return cb + cs - cb * cs             // screen
            case 3: return cb <= 0.5 ? 2 * cb * cs : 1 - 2 * (1 - cb) * (1 - cs) // overlay
            case 4: return cb <= 0.5 ? 2 * cb * cs : 1 - 2 * (1 - cb) * (1 - cs) // hardLight (swapped)
            case 5: return abs(cb - cs) < 0.5 ? 2 * cb * cs + cb * cb + cs * cs - 1 : 0 // placeholder
            default: return cs
            }
        }
        let r: Double, g: Double, b: Double
        if _blendMode == 0 || da <= 0 {
            r = c.r * a + dr * (1 - a)
            g = c.g * a + dg * (1 - a)
            b = c.b * a + db * (1 - a)
        } else {
            let br = bf(dr, c.r, _blendMode), bg = bf(dg, c.g, _blendMode), bb = bf(db, c.b, _blendMode)
            r = (1 - da) * c.r * a + da * (br * a + dr * (1 - a))
            g = (1 - da) * c.g * a + da * (bg * a + dg * (1 - a))
            b = (1 - da) * c.b * a + da * (bb * a + db * (1 - a))
        }
        let oa = a + da * (1 - a)
        pixels[i] = UInt8(max(0, min(255, Int((r * 255).rounded()))))
        pixels[i + 1] = UInt8(max(0, min(255, Int((g * 255).rounded()))))
        pixels[i + 2] = UInt8(max(0, min(255, Int((b * 255).rounded()))))
        pixels[i + 3] = UInt8(max(0, min(255, Int((oa * 255).rounded()))))
    }

    /// Gaussian blur of a rectangular region of the RGBA buffer (box blur x3).
    private func blurRegion(_ x0: Int, _ y0: Int, _ x1: Int, _ y1: Int, _ radius: Int) {
        if radius <= 0 { return }
        let w = x1 - x0, h = y1 - y0
        if w <= 0 || h <= 0 { return }
        var tmp = [Double](repeating: 0, count: w * h * 4)
        for yy in 0..<h {
            for xx in 0..<w {
                let i = ((y0 + yy) * width + (x0 + xx)) * 4
                let o = (yy * w + xx) * 4
                tmp[o] = Double(pixels[i]); tmp[o + 1] = Double(pixels[i + 1])
                tmp[o + 2] = Double(pixels[i + 2]); tmp[o + 3] = Double(pixels[i + 3])
            }
        }
        var src = tmp, dst = tmp
        let passes = 3
        for _ in 0..<passes {
            // horizontal
            for yy in 0..<h {
                var sum = [Double](repeating: 0, count: 4)
                for k in -radius...radius { let sx = max(0, min(w - 1, k)); let o = (yy * w + sx) * 4; for c in 0..<4 { sum[c] += src[o + c] } }
                for xx in 0..<w {
                    let o = (yy * w + xx) * 4
                    for c in 0..<4 { dst[o + c] = sum[c] / Double(2 * radius + 1) }
                    let addX = min(w - 1, xx + radius + 1), subX = max(0, xx - radius)
                    let ao = (yy * w + addX) * 4, so = (yy * w + subX) * 4
                    for c in 0..<4 { sum[c] += src[ao + c] - src[so + c] }
                }
            }
            src = dst
            // vertical
            for xx in 0..<w {
                var sum = [Double](repeating: 0, count: 4)
                for k in -radius...radius { let sy = max(0, min(h - 1, k)); let o = (sy * w + xx) * 4; for c in 0..<4 { sum[c] += src[o + c] } }
                for yy in 0..<h {
                    let o = (yy * w + xx) * 4
                    for c in 0..<4 { dst[o + c] = sum[c] / Double(2 * radius + 1) }
                    let addY = min(h - 1, yy + radius + 1), subY = max(0, yy - radius)
                    let ao = (addY * w + xx) * 4, so = (subY * w + xx) * 4
                    for c in 0..<4 { sum[c] += src[ao + c] - src[so + c] }
                }
            }
            src = dst
        }
        for yy in 0..<h {
            for xx in 0..<w {
                let i = ((y0 + yy) * width + (x0 + xx)) * 4
                let o = (yy * w + xx) * 4
                pixels[i] = UInt8(max(0, min(255, Int(src[o].rounded()))))
                pixels[i + 1] = UInt8(max(0, min(255, Int(src[o + 1].rounded()))))
                pixels[i + 2] = UInt8(max(0, min(255, Int(src[o + 2].rounded()))))
                pixels[i + 3] = UInt8(max(0, min(255, Int(src[o + 3].rounded()))))
            }
        }
    }

    /// Draw a blurred shadow of `rect` (offset + blur) using `_blendMode = 0`.
    private func drawShadowRect(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ st: _RState, _ clip: CGRect?) {
        if st.shadowColor.a <= 0 || st.shadowBlur <= 0 { return }
        let pad = Int(st.shadowBlur) + 2
        let rx = Int(x + st.shadowDX) - pad, ry = Int(y + st.shadowDY) - pad
        let rw = Int(w) + pad * 2, rh = Int(h) + pad * 2
        let x0 = max(0, rx), y0 = max(0, ry), x1 = min(width, rx + rw), y1 = min(height, ry + rh)
        if x1 <= x0 || y1 <= y0 { return }
        var mask = [Double](repeating: 0, count: (x1 - x0) * (y1 - y0))
        for yy in y0..<y1 {
            for xx in x0..<x1 {
                let px = Double(xx) + 0.5 - st.shadowDX, py = Double(yy) + 0.5 - st.shadowDY
                if px >= x && px < x + w && py >= y && py < y + h {
                    mask[(yy - y0) * (x1 - x0) + (xx - x0)] = 1
                }
            }
        }
        let radius = max(1, Int(st.shadowBlur / 2))
        var tmp = mask
        for _ in 0..<3 {
            var out = tmp
            let mw = x1 - x0, mh = y1 - y0
            for yy in 0..<mh {
                var sum = 0.0
                for k in -radius...radius { sum += tmp[yy * mw + max(0, min(mw - 1, k))] }
                for xx in 0..<mw {
                    out[yy * mw + xx] = sum / Double(2 * radius + 1)
                    sum += tmp[yy * mw + min(mw - 1, xx + radius + 1)] - tmp[yy * mw + max(0, xx - radius)]
                }
            }
            var out2 = out
            for xx in 0..<mw {
                var sum = 0.0
                for k in -radius...radius { sum += out[max(0, min(mh - 1, k)) * mw + xx] }
                for yy in 0..<mh {
                    out2[yy * mw + xx] = sum / Double(2 * radius + 1)
                    sum += out[min(mh - 1, yy + radius + 1) * mw + xx] - out[max(0, yy - radius) * mw + xx]
                }
            }
            tmp = out2
        }
        let saved = _blendMode
        _blendMode = 0
        for yy in y0..<y1 {
            for xx in x0..<x1 {
                let cov = tmp[(yy - y0) * (x1 - x0) + (xx - x0)]
                if cov > 0.003 { blend(xx, yy, st.shadowColor, st.alpha * cov) }
            }
        }
        _blendMode = saved
    }

    private func inClip(_ x: Double, _ y: Double, _ clip: CGRect?) -> Bool {
        if let c = clip { return x >= Double(c.minX) && x < Double(c.maxX) && y >= Double(c.minY) && y < Double(c.maxY) }
        return true
    }

    private func fillSpan(_ x0: Int, _ x1: Int, _ y: Int, _ c: _RColor, _ alpha: Double, _ clip: CGRect?) {
        var a = x0, b = x1
        if let cl = clip {
            a = max(a, Int(cl.minX)); b = min(b, Int(cl.maxX) - 1)
            if Double(y) < Double(cl.minY) || Double(y) >= Double(cl.maxY) { return }
        }
        a = max(a, 0); b = min(b, width - 1)
        if a > b { return }
        var x = a
        while x <= b { blend(x, y, c, alpha); x += 1 }
    }

    /// Anti-aliased horizontal span: fractional coverage at both edges.
    private func fillSpanAA(_ xa: Double, _ xb: Double, _ y: Int, _ c: _RColor, _ alpha: Double, _ clip: CGRect?) {
        if xb <= xa { return }
        var y0 = y
        if let cl = clip {
            if Double(y) < Double(cl.minY) || Double(y) >= Double(cl.maxY) { return }
            if xb <= Double(cl.minX) || xa >= Double(cl.maxX) { return }
        }
        let x0 = _rFloor(xa), x1 = _rCeil(xb)
        var x = Int(x0)
        let end = Int(x1)
        let opaque = c.a * alpha >= 1.0 && _blendMode == 0 && _activeClipPath == nil && y >= 0 && y < height
        let pr = UInt8(max(0, min(255, Int((c.r * 255).rounded()))))
        let pg = UInt8(max(0, min(255, Int((c.g * 255).rounded()))))
        let pb = UInt8(max(0, min(255, Int((c.b * 255).rounded()))))
        let rowBase = y * width
        while x < end {
            let l = max(xa, Double(x)), r = min(xb, Double(x) + 1)
            let cov = r - l
            if cov > 0 {
                var px = x
                if let cl = clip { if Double(px) < Double(cl.minX) || Double(px) >= Double(cl.maxX) { x += 1; continue } }
                if px >= 0 && px < width {
                    if opaque && cov >= 1.0 {
                        let i = (rowBase + px) * 4
                        pixels[i] = pr; pixels[i + 1] = pg; pixels[i + 2] = pb; pixels[i + 3] = 255
                    } else {
                        blend(px, y, c, alpha * cov)
                    }
                }
                _ = px
            }
            x += 1
        }
        y0 = y
        _ = y0
    }

    /// Anti-aliased filled rectangle: full-coverage interior rows, fractional
    /// top/bottom rows and left/right edges.
    private func fillRectAA(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ c: _RColor, _ alpha: Double, _ clip: CGRect?) {
        if w <= 0 || h <= 0 { return }
        let y0 = _rFloor(y), y1 = _rCeil(y + h)
        var yy = Int(y0)
        let yEnd = Int(y1)
        while yy < yEnd {
            let top = Double(yy), bot = top + 1
            let covY = max(0, min(y + h, bot) - max(y, top))
            if covY > 0 { fillSpanAA(x, x + w, yy, c, alpha * covY, clip) }
            yy += 1
        }
    }

    private func fillRectRaw(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ c: _RColor, _ alpha: Double, _ clip: CGRect?) {
        fillRectAA(x, y, w, h, c, alpha, clip)
    }

    private func fillEllipseRaw(_ rx: Double, _ ry: Double, _ rw: Double, _ rh: Double, _ c: _RColor, _ alpha: Double, _ clip: CGRect?) {
        if rw <= 0 || rh <= 0 { return }
        let cx = rx + rw / 2, cy = ry + rh / 2
        let ax = rw / 2, ay = rh / 2
        let y0 = Int(_rFloor(ry)), y1 = Int(_rCeil(ry + rh)) - 1
        var yy = max(0, y0)
        while yy <= min(height - 1, y1) {
            let py = Double(yy) + 0.5
            let dy = (py - cy) / ay
            let t = 1 - dy * dy
            if t >= 0 {
                let dx = ax * _rSqrt(t)
                fillSpanAA(cx - dx, cx + dx, yy, c, alpha, clip)
            }
            yy += 1
        }
    }

    private func strokeRectRaw(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ lw: Double, _ c: _RColor, _ alpha: Double, _ clip: CGRect?) {
        let t = max(1, lw)
        fillRectRaw(x, y, w, t, c, alpha, clip)
        fillRectRaw(x, y + h - t, w, t, c, alpha, clip)
        fillRectRaw(x, y, t, h, c, alpha, clip)
        fillRectRaw(x + w - t, y, t, h, c, alpha, clip)
    }

    private func fillRoundedRaw(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ cw: Double, _ ch: Double, _ c: _RColor, _ alpha: Double, _ clip: CGRect?) {
        if w <= 0 || h <= 0 { return }
        let r = max(0, min(cw, min(w, h) / 2))
        let y0 = Int(_rFloor(y)), y1 = Int(_rCeil(y + h)) - 1
        var yy = max(0, y0)
        while yy <= min(height - 1, y1) {
            let py = Double(yy) + 0.5
            var x0 = x, x1 = x + w
            if r > 0 {
                let cy: Double
                if py < y + r { cy = y + r } else if py > y + h - r { cy = y + h - r } else { cy = py }
                let dy = py - cy
                if abs(dy) < r {
                    let dx = _rSqrt(r * r - dy * dy)
                    x0 = x + r - dx
                    x1 = x + w - r + dx
                }
            }
            fillSpanAA(x0, x1, yy, c, alpha, clip)
            yy += 1
        }
    }

    // ---- polygon fill (even-odd scanline) ----
    private func fillPolygon(_ subs: [_RSubpath], _ c: _RColor, _ alpha: Double, _ clip: CGRect?) {
        var minY = Double.infinity, maxY = -Double.infinity
        var minX = Double.infinity, maxX = -Double.infinity
        for sp in subs {
            if sp.points.isEmpty { continue }
            for p in sp.points {
                minY = min(minY, p.y); maxY = max(maxY, p.y)
                minX = min(minX, p.x); maxX = max(maxX, p.x)
            }
        }
        if minY.isInfinite || maxY <= minY { return }
        let SS = 16
        var y = max(0, Int(_rFloor(minY)))
        let yEnd = min(height - 1, Int(_rCeil(maxY)))
        var cov = [Double](repeating: 0, count: width)
        var xminUsed = width, xmaxUsed = -1
        while y <= yEnd {
            var used = false
            var sx = xminUsed
            while sx <= xmaxUsed { cov[sx] = 0; sx += 1 }
            xminUsed = width; xmaxUsed = -1
            for sub in 0..<SS {
                let sy = Double(y) + (Double(sub) + 0.5) / Double(SS)
                var xs: [Double] = []
                for sp in subs {
                    let pts = sp.points
                    if pts.count < 2 { continue }
                    let n = pts.count
                    var i = 0
                    while i < n {
                        let a = pts[i], b = pts[(i + 1) % n]
                        if (a.y <= sy && b.y > sy) || (b.y <= sy && a.y > sy) {
                            let t = (sy - a.y) / (b.y - a.y)
                            xs.append(a.x + t * (b.x - a.x))
                        }
                        i += 1
                    }
                }
                if xs.count < 2 { continue }
                xs.sort()
                var k = 0
                while k + 1 < xs.count {
                    let xa = max(0, xs[k]), xb = min(Double(width), xs[k + 1])
                    if xb > xa {
                        var px = Int(_rFloor(xa))
                        let pe = min(width - 1, Int(_rCeil(xb)) - 1)
                        while px <= pe {
                            let l = max(xa, Double(px)), r = min(xb, Double(px) + 1)
                            if r > l {
                                cov[px] += (r - l) / Double(SS)
                                if px < xminUsed { xminUsed = px }
                                if px > xmaxUsed { xmaxUsed = px }
                                used = true
                            }
                            px += 1
                        }
                    }
                    k += 2
                }
            }
            if used && xmaxUsed >= xminUsed {
                var px = xminUsed
                while px <= xmaxUsed {
                    let cv = cov[px]
                    if cv > 0.0005 {
                        if let cl = clip {
                            if Double(y) < Double(cl.minY) || Double(y) >= Double(cl.maxY) || Double(px) < Double(cl.minX) || Double(px) >= Double(cl.maxX) {
                                px += 1; continue
                            }
                        }
                        let a2 = alpha * min(1.0, cv)
                        if c.a * a2 >= 1.0 && _blendMode == 0 && _activeClipPath == nil && y >= 0 && y < height {
                            let i = (y * width + px) * 4
                            pixels[i] = UInt8(max(0, min(255, Int((c.r * 255).rounded()))))
                            pixels[i + 1] = UInt8(max(0, min(255, Int((c.g * 255).rounded()))))
                            pixels[i + 2] = UInt8(max(0, min(255, Int((c.b * 255).rounded()))))
                            pixels[i + 3] = 255
                        } else {
                            blend(px, y, c, a2)
                        }
                    }
                    px += 1
                }
            }
            y += 1
        }
    }

    private func strokePolyline(_ subs: [_RSubpath], _ lw: Double, _ c: _RColor, _ alpha: Double, _ clip: CGRect?) {
        let t = max(1, lw)
        for sp in subs {
            let pts = sp.points
            if pts.count < 2 { continue }
            var i = 0
            while i + 1 < pts.count {
                let a = pts[i], b = pts[i + 1]
                let steps = max(1, Int(max(abs(b.x - a.x), abs(b.y - a.y))))
                var s = 0
                while s <= steps {
                    let f = Double(s) / Double(steps)
                    let px = a.x + (b.x - a.x) * f, py = a.y + (b.y - a.y) * f
                    fillRectRaw(px - t / 2, py - t / 2, t, t, c, alpha, clip)
                    s += 1
                }
                i += 1
            }
        }
    }

    private func _rParseDouble(_ str: String) -> Double {
        let ch = Array(str)
        var i = 0, neg = false
        if i < ch.count && ch[i] == "-" { neg = true; i += 1 }
        var v: Double = 0
        while i < ch.count, let a = ch[i].asciiValue, a >= 48 && a <= 57 {
            v = v * 10 + Double(a - 48); i += 1
        }
        if i < ch.count && ch[i] == "." {
            i += 1
            var frac = 0.1
            while i < ch.count, let a = ch[i].asciiValue, a >= 48 && a <= 57 {
                v += Double(a - 48) * frac; frac *= 0.1; i += 1
            }
        }
        return neg ? -v : v
    }

    /// Parse a vector glyph polyline string into grid-space points.
    private func _parseGlyph(_ spec: String) -> [[(Double, Double)]] {
        var out: [[(Double, Double)]] = []
        for stroke in spec.split(separator: ";") {
            var pts: [(Double, Double)] = []
            for tok in stroke.split(separator: " ") {
                let xy = tok.split(separator: ",")
                if xy.count == 2 {
                    pts.append((_rParseDouble(String(xy[0])), _rParseDouble(String(xy[1]))))
                }
            }
            if !pts.isEmpty { out.append(pts) }
        }
        return out
    }

    /// Distance from point to a segment.
    private func _segDist(_ px: Double, _ py: Double, _ ax: Double, _ ay: Double, _ bx: Double, _ by: Double) -> Double {
        let dx = bx - ax, dy = by - ay
        let l2 = dx * dx + dy * dy
        if l2 <= 1e-12 { return _rSqrt((px - ax) * (px - ax) + (py - ay) * (py - ay)) }
        var t = ((px - ax) * dx + (py - ay) * dy) / l2
        if t < 0 { t = 0 } else if t > 1 { t = 1 }
        let cx = ax + t * dx, cy = ay + t * dy
        return _rSqrt((px - cx) * (px - cx) + (py - cy) * (py - cy))
    }

    /// Vector glyph rasterizer: each stroke is a capsule with a round cap,
    /// anti-aliased by analytic coverage (smoothstep over the pixel).
    private func drawVectorGlyph(_ code: Int, _ gx: Double, _ gy: Double, _ fontSize: Double, _ c: _RColor, _ alpha: Double, _ clip: CGRect?) {
        let idx = code - 32
        if idx < 0 || idx >= _dwVectorFont.count { return }
        let strokes = _parseGlyph(_dwVectorFont[idx])
        if strokes.isEmpty { return }
        let unit = fontSize / 10.0
        let radius = max(0.45, fontSize * 0.045)
        for pts in strokes {
            let n = pts.count
            if n == 1 {
                // dot
                let x = gx + pts[0].0 * unit, y = gy + pts[0].1 * unit
                let r = max(radius * 0.9, fontSize * 0.05)
                let x0 = Int(_rFloor(x - r - 1)), x1 = Int(_rCeil(x + r + 1))
                let y0 = Int(_rFloor(y - r - 1)), y1 = Int(_rCeil(y + r + 1))
                var yy = max(0, y0)
                while yy <= min(height - 1, y1) {
                    var xx = max(0, x0)
                    while xx <= min(width - 1, x1) {
                        let d = _rSqrt((Double(xx) + 0.5 - x) * (Double(xx) + 0.5 - x) + (Double(yy) + 0.5 - y) * (Double(yy) + 0.5 - y))
                        let cov = max(0, min(1, r + 0.5 - d))
                        if cov > 0 { blend(xx, yy, c, alpha * cov) }
                        xx += 1
                    }
                    yy += 1
                }
                continue
            }
            var seg = 0
            while seg + 1 < n {
                let ax = gx + pts[seg].0 * unit, ay = gy + pts[seg].1 * unit
                let bx = gx + pts[seg + 1].0 * unit, by = gy + pts[seg + 1].1 * unit
                let minX = max(0, Int(_rFloor(min(ax, bx) - radius - 1)))
                let maxX = min(width - 1, Int(_rCeil(max(ax, bx) + radius + 1)))
                let minY = max(0, Int(_rFloor(min(ay, by) - radius - 1)))
                let maxY = min(height - 1, Int(_rCeil(max(ay, by) + radius + 1)))
                var yy = minY
                while yy <= maxY {
                    var xx = minX
                    while xx <= maxX {
                        let d = _segDist(Double(xx) + 0.5, Double(yy) + 0.5, ax, ay, bx, by)
                        let cov = max(0, min(1, radius + 0.5 - d))
                        if cov > 0 { blend(xx, yy, c, alpha * cov) }
                        xx += 1
                    }
                    yy += 1
                }
                seg += 1
            }
        }
    }


    // ---- TrueType text via CoreText backend (text_shims) ----
    private func _ttfFont() -> Int {
        if _cgCachedFont >= 0 { return _cgCachedFont }
        _cgCachedFont = _cgDefaultFont()
        return _cgCachedFont
    }
    private func _ttfScale(_ h: Int, _ size: Double) -> Double {
        let u = _cgFontUnits(h)
        return size / (u > 0 ? u : 1000.0)
    }
    private func _ttfAscent(_ size: Double) -> Double {
        let h = _ttfFont()
        if h == 0 { return size * 0.8 }
        let u = _cgFontUnits(h)
        return _cgFontAscent(h) * size / (u > 0 ? u : 1000)
    }
    private func _ttfDescent(_ size: Double) -> Double {
        let h = _ttfFont()
        if h == 0 { return size * 0.2 }
        let u = _cgFontUnits(h)
        return abs(_cgFontDescent(h)) * size / (u > 0 ? u : 1000)
    }
    private func _ttfLineHeight(_ size: Double) -> Double {
        return _ttfAscent(size) + _ttfDescent(size)
    }

    func _ttfTextWidth(_ text: String, _ size: Double, _ weight: Double = 400) -> Double {
        let h = _ttfFont()
        if h == 0 { return 0 }
        let s = _ttfScale(h, size)
        var w = 0.0
        var prev: UInt16 = 0
        var hasPrev = false
        for ch in text {
            let cp = ch.unicodeScalars.first?.value ?? 32
            let g = _cgGlyphID(h, cp)
            if hasPrev { w += _cgGlyphKern(h, prev, g) * s }
            w += _cgGlyphAdvancePx(h, g, size, weight)
            prev = g; hasPrev = true
        }
        return w
    }
    private func _ttfDrawLine(_ text: String, _ x: Double, _ baseline: Double, _ size: Double,
                              _ c: _RColor, _ alpha: Double, _ clip: CGRect?, _ weight: Double = 400) {
        let h = _ttfFont()
        if h == 0 { return }
        let s = _ttfScale(h, size)
        var clipArr: [Double] = []
        if let cl = clip { clipArr = [Double(cl.minX), Double(cl.minY), Double(cl.width), Double(cl.height)] }
        let w = width, ht = height
        if pixels.count < w * ht * 4 { return }
        pixels.withUnsafeMutableBufferPointer { buf in
            let base = buf.baseAddress
            let cp = clipArr.isEmpty ? nil : clipArr.withUnsafeBufferPointer { $0.baseAddress }
            var cx = x
            var prev: UInt16 = 0
            var hasPrev = false
            for ch in text {
                let code = ch.unicodeScalars.first?.value ?? 32
                let g = _cgGlyphID(h, code)
                if hasPrev { cx += _cgGlyphKern(h, prev, g) * s }
                _cgRasterizeGlyph(h, g, size, weight, cx, baseline, w, ht, base,
                                  c.r, c.g, c.b, c.a, alpha, cp)
                cx += _cgGlyphAdvancePx(h, g, size, weight)
                prev = g; hasPrev = true
            }
        }
    }
    private func _ttfBreakLines(_ text: String, _ size: Double, _ maxWidth: Double) -> [String] {
        var out: [String] = []
        for para in text.split(separator: "\n", omittingEmptySubsequences: false) {
            let p = String(para)
            if p.isEmpty { out.append(""); continue }
            if maxWidth <= 0 { out.append(p); continue }
            var cur = ""
            var lastSpace: String.Index? = nil
            var i = p.startIndex
            while i < p.endIndex {
                let ch = p[i]
                let cand = cur + String(ch)
                if _ttfTextWidth(cand, size) > maxWidth + 0.5 && !cur.isEmpty {
                    if let sp = lastSpace, sp > p.startIndex {
                        out.append(String(p[p.startIndex..<sp]))
                        let restStart = p.index(after: sp)
                        let rest = String(p[restStart...])
                        let sub = _ttfBreakLines(rest, size, maxWidth)
                        out.append(contentsOf: sub)
                        cur = ""
                        lastSpace = nil
                        i = p.endIndex
                        break
                    }
                    out.append(cur)
                    cur = String(ch)
                    lastSpace = nil
                } else {
                    cur = cand
                    if ch == " " { lastSpace = i }
                }
                i = p.index(after: i)
            }
            if !cur.isEmpty || (p.count > 0 && out.isEmpty) { out.append(cur) }
        }
        return out
    }

    private func drawGlyphs(_ text: String, _ x: Double, _ y: Double, _ fontSize: Double, _ c: _RColor, _ alpha: Double, _ clip: CGRect?) {
        // Real TrueType outlines when the font backend is available.
        if _ttfFont() != 0 {
            _ttfDrawLine(text, x, y + fontSize * 0.8, fontSize, c, alpha, clip)
            return
        }
        // Vector stroke font fallback; advance matches the layout engine 0.55 em.
        let advance = fontSize * 0.55
        let unit = fontSize / 10.0
        var cx = x
        var cy = y
        for ch in text {
            let code = Int(ch.unicodeScalars.first?.value ?? 32)
            if code == 10 { cx = x; cy += fontSize * 1.25; continue }
            if code >= 32 && code <= 126 {
                drawVectorGlyph(code, cx, cy, fontSize, c, alpha, clip)
            }
            cx += advance
        }
    }

    /// Draw possibly multi-line text clipped/aligned inside `rect`.
    private func drawTextBlock(_ text: String, _ rx: Double, _ ry: Double, _ rw: Double, _ rh: Double, _ fontSize: Double, _ c: _RColor, _ alpha: Double, _ align: Int, _ clip: CGRect?, _ ascOverride: Double? = nil, _ weight: Double? = nil) {
        if _ttfFont() != 0 {
            let lines = _ttfBreakLines(text, fontSize, rw)
            let asc = ascOverride ?? _ttfAscent(fontSize)
            let lineH = ascOverride != nil ? asc + _ttfDescent(fontSize) : _ttfLineHeight(fontSize)
            let wgt = weight ?? 400.0
            var ly = ry
            for line in lines {
                let lw = _ttfTextWidth(line, fontSize, wgt)
                var lx = rx
                if align == 1 { lx = rx + max(0, (rw - lw) / 2) }
                else if align == 2 { lx = rx + max(0, rw - lw) }
                if rh > 0 && ly >= ry + rh { break }
                _ttfDrawLine(line, lx, ly + asc, fontSize, c, alpha, clip, wgt)
                ly += lineH
            }
            return
        }
        let advance = fontSize * 0.55
        let lineH = fontSize * 1.25
        let maxChars = rw > 0 ? max(1, Int(rw / advance)) : Int.max
        var lines: [String] = []
        for para in text.split(separator: "\n", omittingEmptySubsequences: false) {
            var cur = ""
            var count = 0
            for ch in para {
                if count >= maxChars {
                    lines.append(cur); cur = ""; count = 0
                }
                cur.append(ch); count += 1
            }
            lines.append(cur)
        }
        var ly = ry
        for line in lines {
            let lw = Double(line.count) * advance
            var lx = rx
            if align == 1 { lx = rx + max(0, (rw - lw) / 2) }
            else if align == 2 { lx = rx + max(0, rw - lw) }
            if rh > 0 && ly >= ry + rh { break }
            drawGlyphs(line, lx, ly, fontSize, c, alpha, clip)
            ly += lineH
        }
    }

    // ---- op interpreter ----
    public func render(ops: [CGContextOp]) {
        var st = _RState()
        var stack: [_RState] = []
        var subs: [_RSubpath] = []
        var cur = _RSubpath()
        var curHas = false

        func colorFrom(_ args: [CGFloat]) -> _RColor {
            if args.count >= 4 { return _RColor(r: Double(args[0]), g: Double(args[1]), b: Double(args[2]), a: Double(args[3])) }
            if args.count >= 2 { return _RColor(r: Double(args[0]), g: Double(args[0]), b: Double(args[0]), a: Double(args[1])) }
            if args.count == 1 { return _RColor(r: Double(args[0]), g: Double(args[0]), b: Double(args[0]), a: 1) }
            return _RColor(r: 0, g: 0, b: 0, a: 1)
        }
        func tx(_ x: Double, _ y: Double) -> _RPoint { return _RPoint(x: st.a * x + st.c * y + st.tx, y: st.b * x + st.d * y + st.ty) }
        func isLinearIdentity(_ s: _RState) -> Bool { return s.a == 1 && s.b == 0 && s.c == 0 && s.d == 1 }
        func commitCur() {
            if !cur.points.isEmpty { subs.append(cur) }
            cur = _RSubpath(); curHas = false
        }
        func addLineSeg(_ a: _RPoint, _ b: _RPoint) {
            if !curHas { cur.points.append(a); curHas = true }
            cur.points.append(b)
        }
        func flattenQuad(_ p0: _RPoint, _ c: _RPoint, _ p1: _RPoint, _ depth: Int) {
            if depth <= 0 { cur.points.append(p1); return }
            let m1 = _RPoint(x: (p0.x + c.x) / 2, y: (p0.y + c.y) / 2)
            let m2 = _RPoint(x: (c.x + p1.x) / 2, y: (c.y + p1.y) / 2)
            let mid = _RPoint(x: (m1.x + m2.x) / 2, y: (m1.y + m2.y) / 2)
            flattenQuad(p0, m1, mid, depth - 1)
            flattenQuad(mid, m2, p1, depth - 1)
        }
        func flattenCubic(_ p0: _RPoint, _ c1: _RPoint, _ c2: _RPoint, _ p1: _RPoint, _ depth: Int) {
            if depth <= 0 { cur.points.append(p1); return }
            let a = _RPoint(x: (p0.x + c1.x) / 2, y: (p0.y + c1.y) / 2)
            let b = _RPoint(x: (c1.x + c2.x) / 2, y: (c1.y + c2.y) / 2)
            let c = _RPoint(x: (c2.x + p1.x) / 2, y: (c2.y + p1.y) / 2)
            let d = _RPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
            let e = _RPoint(x: (b.x + c.x) / 2, y: (b.y + c.y) / 2)
            let m = _RPoint(x: (d.x + e.x) / 2, y: (d.y + e.y) / 2)
            flattenCubic(p0, a, d, m, depth - 1)
            flattenCubic(m, e, c, p1, depth - 1)
        }
        func addEllipsePath(_ x: Double, _ y: Double, _ w: Double, _ h: Double) {
            let cx = x + w / 2, cy = y + h / 2, rx = w / 2, ry = h / 2
            let n = 32
            var first = true
            var i = 0
            while i < n {
                let a = Double(i) * 6.283185307179586 / Double(n)
                let p = _RPoint(x: cx + _rCos(a) * rx, y: cy + _rSin(a) * ry)
                if first { cur.points.append(p); first = false } else { cur.points.append(p) }
                i += 1
            }
            cur.closed = true
            commitCur()
        }
        func xform(_ x: Double, _ y: Double) -> _RPoint { return _RPoint(x: st.a * x + st.c * y + st.tx, y: st.b * x + st.d * y + st.ty) }
        func rectPoly(_ x: Double, _ y: Double, _ w: Double, _ h: Double) -> [_RPoint] {
            return [xform(x, y), xform(x + w, y), xform(x + w, y + h), xform(x, y + h)]
        }
        func addRoundedPath(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ cw: Double, _ ch: Double) {
            let r = max(0, min(cw, min(w, h) / 2))
            if r <= 0 { addRectPath(x, y, w, h); return }
            let corners: [(Double, Double, Double)] = [
                (x + w - r, y + r, -1.5707963267948966),
                (x + w - r, y + h - r, 0),
                (x + r, y + h - r, 1.5707963267948966),
                (x + r, y + r, 3.141592653589793),
            ]
            var first = true
            for (cx, cy, start) in corners {
                var k = 0
                while k <= 16 {
                    let a = start + Double(k) * 1.5707963267948966 / 16.0
                    let p = _RPoint(x: cx + _rCos(a) * r, y: cy + _rSin(a) * r)
                    if first { cur.points.append(p); first = false } else { cur.points.append(p) }
                    k += 1
                }
            }
            cur.closed = true
            commitCur()
        }
        func addRectPath(_ x: Double, _ y: Double, _ w: Double, _ h: Double) {
            cur.points.append(_RPoint(x: x, y: y))
            cur.points.append(_RPoint(x: x + w, y: y))
            cur.points.append(_RPoint(x: x + w, y: y + h))
            cur.points.append(_RPoint(x: x, y: y + h))
            cur.closed = true
            commitCur()
        }
        var lastPoint = _RPoint(x: 0, y: 0)
        var fillRule = 0

        for op in ops {
            let a = op.args.map { Double($0) }
            switch op.name {
            case "saveGState": st.clipPath = _activeClipPath; stack.append(st)
            case "restoreGState": if let s = stack.popLast() { st = s; _activeClipPath = s.clipPath; _blendMode = s.blend }
            case "setFillColor": st.fill = colorFrom(op.args)
            case "setStrokeColor": st.stroke = colorFrom(op.args)
            case "setAlpha": st.alpha = a.count > 0 ? a[0] : 1
            case "setLineWidth": st.lineWidth = a.count > 0 ? a[0] : 1
            case "setBlendMode":
                st.blend = a.count > 0 ? Int(a[0]) : 0
                _blendMode = st.blend
            case "setShadow":
                if a.count >= 3 {
                    st.shadowDX = a[0]; st.shadowDY = a[1]; st.shadowBlur = a[2]
                    if a.count >= 7 { st.shadowColor = _RColor(r: a[3], g: a[4], b: a[5], a: a[6]) }
                    else { st.shadowColor = _RColor(r: 0, g: 0, b: 0, a: 0.35) }
                }
            case "setLineDash":
                if a.count >= 1 {
                    st.lineDashPhase = a[0]
                    st.lineDash = Array(a.dropFirst())
                }
            case "setLineCap": st.lineCap = a.count > 0 ? Int(a[0]) : 0
            case "setLineJoin": st.lineJoin = a.count > 0 ? Int(a[0]) : 0
            case "concat":
                if a.count >= 6 {
                    // Concatenate affine transform: new = old * t (CGAffineTransform order).
                    let ta = a[0], tb = a[1], tc = a[2], td = a[3], ttx = a[4], tty = a[5]
                    let na = st.a * ta + st.b * tc
                    let nb = st.a * tb + st.b * td
                    let nc = st.c * ta + st.d * tc
                    let nd = st.c * tb + st.d * td
                    let ntx = st.a * ttx + st.b * tty + st.tx
                    let nty = st.c * ttx + st.d * tty + st.ty
                    st.a = na; st.b = nb; st.c = nc; st.d = nd; st.tx = ntx; st.ty = nty
                }
            case "setMiterLimit", "setShouldAntialias", "setPatternPhase", "addArcTangent":
                break
            case "clipMask":
                // args: rect x,y,w,h, sw,sh, pixels... : restrict clip to opaque mask pixels
                if a.count >= 6 {
                    let rx = a[0], ry = a[1], rw = a[2], rh = a[3]
                    let sw = max(1, Int(a[4])), sh = max(1, Int(a[5]))
                    let base = 6
                    if a.count >= base + sw * sh * 4 {
                        // Build clip mask pixels: store in a mask array applied by blend
                        var maskPts: [_RSubpath] = []
                        for sy in 0..<sh {
                            for sx in 0..<sw {
                                let o = base + (sy * sw + sx) * 4
                                if a[o + 3] > 0.5 {
                                    let mx = rx + (Double(sx) / Double(sw)) * rw
                                    let my = ry + (Double(sy) / Double(sh)) * rh
                                    let cw = rw / Double(sw), ch = rh / Double(sh)
                                    maskPts.append(_RSubpath(points: [_RPoint(x: mx, y: my), _RPoint(x: mx + cw, y: my), _RPoint(x: mx + cw, y: my + ch), _RPoint(x: mx, y: my + ch)], closed: true))
                                }
                            }
                        }
                        if let old = st.clip {
                            st.clip = old.intersection(CGRect(x: rx, y: ry, width: rw, height: rh))
                        } else {
                            st.clip = CGRect(x: rx, y: ry, width: rw, height: rh)
                        }
                        _activeClipPath = maskPts
                    }
                }
            case "translate":
                if a.count >= 2 {
                    let dx = a[0], dy = a[1]
                    st.tx += st.a * dx + st.c * dy
                    st.ty += st.b * dx + st.d * dy
                }
            case "scale":
                if a.count >= 2 {
                    st.a *= a[0]; st.b *= a[0]; st.c *= a[1]; st.d *= a[1]
                }
            case "rotate":
                if a.count >= 1 {
                    let ang = a[0], cs = _rCos(ang), sn = _rSin(ang)
                    let na = st.a * cs + st.b * sn
                    let nb = st.a * sn - st.b * cs
                    let nc = st.c * cs + st.d * sn
                    let nd = st.c * sn - st.d * cs
                    st.a = na; st.b = nb; st.c = nc; st.d = nd
                }
            case "clip":
                if a.count >= 4 {
                    let r = CGRect(x: CGFloat(a[0] + st.tx), y: CGFloat(a[1] + st.ty), width: CGFloat(a[2]), height: CGFloat(a[3]))
                    if let old = st.clip { st.clip = old.intersection(r) } else { st.clip = r }
                } else if a.isEmpty {
                    // Clip to the current path (true path clip for rounded rects/shapes).
                    commitCur()
                    var minX = Double.infinity, minY = Double.infinity, maxX = -Double.infinity, maxY = -Double.infinity
                    for sp in subs { for p in sp.points { minX = min(minX, p.x); minY = min(minY, p.y); maxX = max(maxX, p.x); maxY = max(maxY, p.y) } }
                    if !minX.isInfinite {
                        let r = CGRect(x: CGFloat(minX), y: CGFloat(minY), width: CGFloat(maxX - minX), height: CGFloat(maxY - minY))
                        if let old = st.clip { st.clip = old.intersection(r) } else { st.clip = r }
                        st.clipPath = subs
                        _activeClipPath = subs
                    }
                    subs = []
                }
            case "fill":
                if a.count >= 4 {
                    _blendMode = st.blend
                    if isLinearIdentity(st) {
                        if st.shadowBlur > 0 { drawShadowRect(a[0] + st.tx, a[1] + st.ty, a[2], a[3], st, st.clip) }
                        fillRectRaw(a[0] + st.tx, a[1] + st.ty, a[2], a[3], st.fill, st.alpha, st.clip)
                    } else {
                        fillPolygon([_RSubpath(points: rectPoly(a[0], a[1], a[2], a[3]), closed: true)], st.fill, st.alpha, st.clip)
                    }
                }
            case "clear":
                if a.count >= 4 {
                    let x0 = max(0, Int(a[0])), y0 = max(0, Int(a[1]))
                    let x1 = min(width, Int(a[0] + a[2])), y1 = min(height, Int(a[1] + a[3]))
                    var yy = y0
                    while yy < y1 {
                        var xx = x0
                        while xx < x1 {
                            let i = (yy * width + xx) * 4
                            pixels[i] = 0; pixels[i + 1] = 0; pixels[i + 2] = 0; pixels[i + 3] = 0
                            xx += 1
                        }
                        yy += 1
                    }
                }
            case "stroke":
                if a.count >= 4 {
                    if isLinearIdentity(st) { strokeRectRaw(a[0] + st.tx, a[1] + st.ty, a[2], a[3], st.lineWidth, st.stroke, st.alpha, st.clip) }
                    else {
                        var pts = rectPoly(a[0], a[1], a[2], a[3]); pts.append(pts[0])
                        strokePolyline([_RSubpath(points: pts, closed: false)], st.lineWidth, st.stroke, st.alpha, st.clip)
                    }
                }
            case "fillEllipse":
                if a.count >= 4 {
                    if isLinearIdentity(st) { fillEllipseRaw(a[0] + st.tx, a[1] + st.ty, a[2], a[3], st.fill, st.alpha, st.clip) }
                    else {
                        let cx = a[0] + a[2] / 2, cy = a[1] + a[3] / 2, rx = a[2] / 2, ry = a[3] / 2
                        var pts: [_RPoint] = []
                        for i in 0..<32 { let ang = Double(i) * 6.283185307179586 / 32.0; pts.append(xform(cx + _rCos(ang) * rx, cy + _rSin(ang) * ry)) }
                        fillPolygon([_RSubpath(points: pts, closed: true)], st.fill, st.alpha, st.clip)
                    }
                }
            case "strokeEllipse":
                if a.count >= 4 {
                    let subs2 = [_RSubpath(points: (0..<32).map { i -> _RPoint in
                        let ang = Double(i) * 6.283185307179586 / 32.0
                        return _RPoint(x: a[0] + st.tx + a[2] / 2 + _rCos(ang) * a[2] / 2, y: a[1] + st.ty + a[3] / 2 + _rSin(ang) * a[3] / 2)
                    }, closed: true)]
                    strokePolyline(subs2, st.lineWidth, st.stroke, st.alpha, st.clip)
                }
            case "fillRoundedRect":
                if a.count >= 5 {
                    if isLinearIdentity(st) { fillRoundedRaw(a[0] + st.tx, a[1] + st.ty, a[2], a[3], a[4], a.count > 5 ? a[5] : a[4], st.fill, st.alpha, st.clip) }
                    else {
                        let x = a[0], y = a[1], w = a[2], h = a[3]
                        fillPolygon([_RSubpath(points: rectPoly(x, y, w, h), closed: true)], st.fill, st.alpha, st.clip)
                    }
                }
            case "beginPath":
                subs = []; cur = _RSubpath(); curHas = false
            case "moveTo":
                if a.count >= 2 {
                    commitCur()
                    let p = tx(a[0], a[1])
                    cur.points.append(p); curHas = true; lastPoint = p
                }
            case "addLineTo":
                if a.count >= 2 {
                    let p = tx(a[0], a[1])
                    addLineSeg(lastPoint, p); lastPoint = p
                }
            case "addQuadCurve":
                if a.count >= 4 {
                    let c = tx(a[2], a[3]), p = tx(a[0], a[1])
                    flattenQuad(lastPoint, c, p, 4); lastPoint = p
                }
            case "addCurve":
                if a.count >= 6 {
                    let c1 = tx(a[2], a[3]), c2 = tx(a[4], a[5]), p = tx(a[0], a[1])
                    flattenCubic(lastPoint, c1, c2, p, 5); lastPoint = p
                }
            case "addRect":
                if a.count >= 4 {
                    commitCur()
                    if isLinearIdentity(st) { addRectPath(a[0] + st.tx, a[1] + st.ty, a[2], a[3]) }
                    else {
                        let ps = rectPoly(a[0], a[1], a[2], a[3])
                        cur.points.append(contentsOf: ps); cur.closed = true; commitCur()
                    }
                }
            case "addEllipse":
                if a.count >= 4 {
                    commitCur()
                    if isLinearIdentity(st) { addEllipsePath(a[0] + st.tx, a[1] + st.ty, a[2], a[3]) }
                    else {
                        let cx = a[0] + a[2] / 2, cy = a[1] + a[3] / 2, rx = a[2] / 2, ry = a[3] / 2
                        var first = true
                        for i in 0..<32 { let ang = Double(i) * 6.283185307179586 / 32.0; let p = xform(cx + _rCos(ang) * rx, cy + _rSin(ang) * ry); if first { cur.points.append(p); first = false } else { cur.points.append(p) } }
                        cur.closed = true; commitCur()
                    }
                }
            case "addRoundedRect":
                if a.count >= 5 {
                    commitCur()
                    addRoundedPath(a[0] + st.tx, a[1] + st.ty, a[2], a[3], a[4], a.count > 5 ? a[5] : a[4])
                }
            case "addArc":
                if a.count >= 5 {
                    let cx = a[0] + st.tx, cy = a[1] + st.ty, r = a[2]
                    let sa = a[3], ea = a[4]
                    let steps = 24
                    var first = true
                    var i = 0
                    while i <= steps {
                        let ang = sa + (ea - sa) * Double(i) / Double(steps)
                        let p = _RPoint(x: cx + _rCos(ang) * r, y: cy + _rSin(ang) * r)
                        if first { cur.points.append(p); first = false } else { cur.points.append(p) }
                        i += 1
                    }
                    lastPoint = cur.points.last ?? lastPoint
                }
            case "closePath":
                cur.closed = true
            case "fillPath":
                commitCur()
                _blendMode = st.blend
                if st.shadowBlur > 0 && !subs.isEmpty {
                    var minX = Double.infinity, minY = Double.infinity, maxX = -Double.infinity, maxY = -Double.infinity
                    for sp in subs { for p in sp.points { minX = min(minX, p.x); minY = min(minY, p.y); maxX = max(maxX, p.x); maxY = max(maxY, p.y) } }
                    if !minX.isInfinite { drawShadowRect(minX, minY, maxX - minX, maxY - minY, st, st.clip) }
                }
                fillPolygon(subs, st.fill, st.alpha, st.clip)
                subs = []
            case "strokePath":
                commitCur()
                strokePolyline(subs, st.lineWidth, st.stroke, st.alpha, st.clip)
                subs = []
            case "linearGradient":
                // args: x0,y0,x1,y1,locations... ; colors in label "rrggbb,rrggbb"
                if a.count >= 4 {
                    let colors = _rParseColors(op.label)
                    if !colors.isEmpty {
                        let x0 = a[0] + st.tx, y0 = a[1] + st.ty, x1 = a[2] + st.tx, y1 = a[3] + st.ty
                        let dx = x1 - x0, dy = y1 - y0
                        let len2 = dx * dx + dy * dy
                        let rx = st.clip.map { Int($0.minX) } ?? 0
                        let ry = st.clip.map { Int($0.minY) } ?? 0
                        let rw = st.clip.map { Int($0.maxX) } ?? width
                        let rh = st.clip.map { Int($0.maxY) } ?? height
                        var yy = max(0, ry)
                        while yy < min(height, rh) {
                            var xx = max(0, rx)
                            while xx < min(width, rw) {
                                let px = Double(xx) + 0.5, py = Double(yy) + 0.5
                                var t = len2 <= 0 ? 0 : ((px - x0) * dx + (py - y0) * dy) / len2
                                t = max(0, min(1, t))
                                let c = _rSampleColors(colors, t)
                                blend(xx, yy, c, st.alpha)
                                xx += 1
                            }
                            yy += 1
                        }
                    }
                }
            case "radialGradient":
                if a.count >= 6 {
                    let colors = _rParseColors(op.label)
                    if !colors.isEmpty {
                        let cx = a[0] + st.tx, cy = a[1] + st.ty, r0 = a[2], r1 = a[5]
                        let rx = st.clip.map { Int($0.minX) } ?? 0
                        let ry = st.clip.map { Int($0.minY) } ?? 0
                        let rw = st.clip.map { Int($0.maxX) } ?? width
                        let rh = st.clip.map { Int($0.maxY) } ?? height
                        var yy = max(0, ry)
                        while yy < min(height, rh) {
                            var xx = max(0, rx)
                            while xx < min(width, rw) {
                                let ddx = Double(xx) + 0.5 - cx, ddy = Double(yy) + 0.5 - cy
                                let d = _rSqrt(ddx * ddx + ddy * ddy)
                                let t = r1 <= r0 ? 0 : max(0, min(1, (d - r0) / (r1 - r0)))
                                blend(xx, yy, _rSampleColors(colors, t), st.alpha)
                                xx += 1
                            }
                            yy += 1
                        }
                    }
                }
            case "angularGradient":
                if a.count >= 5 {
                    let colors = _rParseColors(op.label)
                    if !colors.isEmpty {
                        let cx = a[0] + st.tx, cy = a[1] + st.ty
                        let sa = a[3], ea = a[4]
                        let rx = st.clip.map { Int($0.minX) } ?? 0
                        let ry = st.clip.map { Int($0.minY) } ?? 0
                        let rw = st.clip.map { Int($0.maxX) } ?? width
                        let rh = st.clip.map { Int($0.maxY) } ?? height
                        var yy = max(0, ry)
                        while yy < min(height, rh) {
                            var xx = max(0, rx)
                            while xx < min(width, rw) {
                                let ang = _rAtan2(Double(yy) + 0.5 - cy, Double(xx) + 0.5 - cx)
                                let t = ea <= sa ? 0 : max(0, min(1, (ang - sa) / (ea - sa)))
                                blend(xx, yy, _rSampleColors(colors, t), st.alpha)
                                xx += 1
                            }
                            yy += 1
                        }
                    }
                }
            case "drawPixels":
                if a.count >= 6 {
                    let rx = a[0] + st.tx, ry = a[1] + st.ty, rw = a[2], rh = a[3]
                    let sw = max(1, Int(a[4])), sh = max(1, Int(a[5]))
                    let base = 6
                    if a.count >= base + sw * sh * 4 {
                        let x0 = max(0, Int(_rFloor(rx))), y0 = max(0, Int(_rFloor(ry)))
                        let x1 = min(width, Int(_rCeil(rx + rw))), y1 = min(height, Int(_rCeil(ry + rh)))
                        if x1 > x0 && y1 > y0 && rw > 0 && rh > 0 {
                            var yy = y0
                            while yy < y1 {
                                var xx = x0
                                while xx < x1 {
                                    let u = max(0, min(1, (Double(xx) + 0.5 - rx) / rw))
                                    let v = max(0, min(1, (Double(yy) + 0.5 - ry) / rh))
                                    let sx = min(sw - 1, Int(u * Double(sw)))
                                    let sy = min(sh - 1, Int(v * Double(sh)))
                                    let o = base + (sy * sw + sx) * 4
                                    let c = _RColor(r: Double(a[o]), g: Double(a[o + 1]), b: Double(a[o + 2]), a: Double(a[o + 3]))
                                    blend(xx, yy, c, st.alpha)
                                    xx += 1
                                }
                                yy += 1
                            }
                        }
                    }
                }
            case "drawText", "drawAttributedText":
                if a.count >= 3 {
                    let col = a.count >= 7 ? _RColor(r: a[3], g: a[4], b: a[5], a: a[6]) : st.fill
                    drawGlyphs(op.label, a[0] + st.tx, a[1] + st.ty, a[2], col, st.alpha, st.clip)
                }
            case "drawTextInRect":
                if a.count >= 5 {
                    let col = a.count >= 9 ? _RColor(r: a[5], g: a[6], b: a[7], a: a[8]) : st.fill
                    let align = a.count >= 10 ? Int(a[9]) : 0
                    let ascOverride = a.count >= 11 ? a[10] : nil
                    let weight = a.count >= 12 ? a[11] : nil
                    drawTextBlock(op.label, a[0] + st.tx, a[1] + st.ty, a[2], a[3], a[4], col, st.alpha, align, st.clip, ascOverride, weight)
                }
            default:
                break
            }
        }
    }

    /// RGBA8 buffer (row-major).
    public func rgbaBytes() -> [UInt8] { return pixels }

    /// XRGB8888 little-endian buffer (B, G, R, 0xFF) as expected by Linux
    /// fbdev / easyos /dev/fb0.
    public func xrgbBytes() -> [UInt8] {
        var out = [UInt8](repeating: 0, count: width * height * 4)
        var i = 0
        while i < pixels.count {
            let r = pixels[i], g = pixels[i + 1], b = pixels[i + 2]
            out[i] = b; out[i + 1] = g; out[i + 2] = r; out[i + 3] = 0xFF
            i += 4
        }
        return out
    }

    public func pixel(x: Int, y: Int) -> (r: UInt8, g: UInt8, b: UInt8, a: UInt8) {
        if x < 0 || y < 0 || x >= width || y >= height { return (0, 0, 0, 0) }
        let i = (y * width + x) * 4
        return (pixels[i], pixels[i + 1], pixels[i + 2], pixels[i + 3])
    }
}

private func _rFloor(_ v: Double) -> Double { let t = Double(Int64(v)); return t > v ? t - 1 : t }
private func _rCeil(_ v: Double) -> Double { let t = Double(Int64(v)); return t < v ? t + 1 : t }
private func _rSqrt(_ v: Double) -> Double {
    if v <= 0 { return 0 }
    var x = v
    var i = 0
    while i < 24 { x = 0.5 * (x + v / x); i += 1 }
    return x
}
private func _rCos(_ x: Double) -> Double {
    var v = x
    let twoPi = 6.283185307179586
    while v > 3.141592653589793 { v -= twoPi }
    while v < -3.141592653589793 { v += twoPi }
    var term = 1.0, sum = 1.0
    var i = 1
    while i <= 12 {
        term *= -v * v / Double((2 * i - 1) * (2 * i))
        sum += term
        i += 1
    }
    return sum
}
private func _rSin(_ x: Double) -> Double { return _rCos(x - 1.5707963267948966) }
private func _rAtan2(_ y: Double, _ x: Double) -> Double {
    // Returns an angle in [0, 2*pi).
    if x == 0 && y == 0 { return 0 }
    let ax = abs(x), ay = abs(y)
    let mn = min(ax, ay), mx = max(ax, ay)
    var z = mn / mx
    // atan(z) via series after range reduction
    var a: Double
    if z > 0.4142135623730950 {
        let t = (z - 1) / (z + 1)
        var term = t, sum = t
        var k = 3
        while k <= 19 { term *= -t * t; sum += term / Double(k); k += 2 }
        a = 0.7853981633974483 + sum
    } else {
        var term = z, sum = z
        var k = 3
        while k <= 21 { term *= -z * z; sum += term / Double(k); k += 2 }
        a = sum
    }
    if x < 0 { a = 3.141592653589793 - a }
    if y < 0 { a = -a }
    if a < 0 { a += 6.283185307179586 }
    _ = ay; _ = mn; _ = mx; _ = z
    return a
}

private func _rParseColors(_ label: String) -> [_RColor] {
    var out: [_RColor] = []
    for part in label.split(separator: ",") {
        let s = Array(String(part))
        if s.count >= 6 {
            func hex(_ i: Int) -> Double {
                let str = String(s[i..<i + 2])
                let v = Int(str, radix: 16) ?? 0
                return Double(v) / 255.0
            }
            var al = 1.0
            if s.count >= 8 { al = hex(6) }
            out.append(_RColor(r: hex(0), g: hex(2), b: hex(4), a: al))
        }
    }
    return out
}

private func _rSampleColors(_ colors: [_RColor], _ t: Double) -> _RColor {
    if colors.count == 1 { return colors[0] }
    // Perceptual gradient interpolation in OKLab (SwiftUI's default on macOS 14+).
    let seg = max(0, min(colors.count - 1, Int(t * Double(colors.count - 1))))
    let segF = Double(seg) / Double(colors.count - 1)
    let segNext = Double(seg + 1) / Double(colors.count - 1)
    let lt = segNext > segF ? max(0, min(1, (t - segF) / (segNext - segF))) : 0
    let a = colors[seg], b = colors[min(colors.count - 1, seg + 1)]
    let oa = _rgbToOklab(a.r, a.g, a.b), ob = _rgbToOklab(b.r, b.g, b.b)
    let rgb = _oklabToRgb(oa.0 + (ob.0 - oa.0) * lt, oa.1 + (ob.1 - oa.1) * lt, oa.2 + (ob.2 - oa.2) * lt)
    return _RColor(r: rgb.0, g: rgb.1, b: rgb.2, a: a.a + (b.a - a.a) * lt)
}

extension CGContext {
    /// Rasterize the recorded command list into an RGBA8 pixel buffer.
    public func rasterize() -> [UInt8] {
        if let b = _rasterBuf, b.count == width * height * 4 { return b }
        let r = _CGRaster(width: width, height: height)
        r.render(ops: ops)
        let b = r.rgbaBytes()
        _rasterBuf = b
        return b
    }

    /// Rasterize into XRGB8888 (little-endian B,G,R,0xFF) for fbdev.
    public func rasterizeXRGB() -> [UInt8] {
        let r = _CGRaster(width: width, height: height)
        r.render(ops: ops)
        return r.xrgbBytes()
    }

    /// Pixel readback from the rasterized command list.
    public func rasterPixel(x: Int, y: Int) -> (r: UInt8, g: UInt8, b: UInt8, a: UInt8) {
        if x < 0 || y < 0 || x >= width || y >= height { return (0, 0, 0, 0) }
        let b = _rasterBuffer()
        let i = (y * width + x) * 4
        return (b[i], b[i + 1], b[i + 2], b[i + 3])
    }
}

/// Vector stroke font: printable ASCII 32..126, glyph box 6x8 grid units
/// (advance 5.5), y down. Each glyph is a list of polylines `x,y x,y ...`
/// separated by `;`. Rendered with anti-aliased round-capped strokes.
private let _dwVectorFont: [String] = [
    "",
    "3,0 3,5.5;3,7 3,8",
    "2,0 2,2.5;4,0 4,2.5",
    "2,0 2,8;4,0 4,8;0,2.5 6,2.5;0,5.5 6,5.5",
    "6,1 5,0 1,0 0,1 0,3 1,4 5,4 6,5 6,7 5,8 1,8 0,7;3,-0.5 3,8.5",
    "0,8 6,0;0,0 2,0 2,2 0,2 0,0;4,6 6,6 6,8 4,8 4,6",
    "6,8 1,2 1,0 4,0 4,2 0,5 0,7 1,8 3,8 6,4",
    "3,0 3,2.5",
    "4,0 2,2 2,6 4,8",
    "2,0 4,2 4,6 2,8",
    "3,2 3,6;1,3 5,5;5,3 1,5",
    "0,4 6,4;3,1 3,7",
    "3,7 2,9",
    "1,4 5,4",
    "3,7.5 3,8",
    "0,8 6,0",
    "1,0 5,0 6,1 6,7 5,8 1,8 0,7 0,1 1,0;2,6 4,2",
    "1,2 3,0 3,8;1,8 5,8",
    "0,2 1,0 5,0 6,1 6,3 0,8 6,8",
    "0,0 6,0 3,3 5,3 6,4 6,7 5,8 1,8 0,7",
    "5,8 5,0 0,6 6,6",
    "6,0 0,0 0,3 5,3 6,4 6,7 5,8 1,8 0,7",
    "5,0 1,0 0,1 0,7 1,8 5,8 6,7 6,4 5,3 0,3",
    "0,0 6,0 2,8",
    "1,0 5,0 6,1 6,3 5,4 1,4 0,3 0,1 1,0;1,4 0,5 0,7 1,8 5,8 6,7 6,5 5,4",
    "6,5 5,4 1,4 0,5 0,1 1,0 5,0 6,1 6,7 5,8 1,8",
    "3,2.5 3,3;3,6.5 3,7",
    "3,2.5 3,3;3,6.5 2,9",
    "6,1 0,4 6,7",
    "0,3 6,3;0,5 6,5",
    "0,1 6,4 0,7",
    "0,1 1,0 5,0 6,1 6,3 3,4.5 3,5.5;3,7 3,8",
    "6,4 4,4 4,6 2,6 2,3 4,3 4,5;6,4 6,7 5,8 1,8 0,7 0,1 1,0 5,0 6,1",
    "0,8 3,0 6,8;1,5 5,5",
    "0,8 0,0 4,0 6,1 6,3 4,4 0,4;4,4 6,5 6,7 4,8 0,8",
    "6,1 5,0 1,0 0,1 0,7 1,8 5,8 6,7",
    "0,8 0,0 4,0 6,2 6,6 4,8 0,8",
    "6,0 0,0 0,8 6,8;0,4 4,4",
    "6,0 0,0 0,8;0,4 4,4",
    "6,1 5,0 1,0 0,1 0,7 1,8 5,8 6,7 6,4 3,4",
    "0,0 0,8;6,0 6,8;0,4 6,4",
    "1,0 5,0;3,0 3,8;1,8 5,8",
    "6,0 6,7 5,8 1,8 0,7",
    "0,0 0,8;6,0 0,5;2,4 6,8",
    "0,0 0,8 6,8",
    "0,8 0,0 3,4 6,0 6,8",
    "0,8 0,0 6,8 6,0",
    "1,0 5,0 6,1 6,7 5,8 1,8 0,7 0,1 1,0",
    "0,8 0,0 5,0 6,1 6,3 5,4 0,4",
    "1,0 5,0 6,1 6,7 5,8 1,8 0,7 0,1 1,0;3,6 6,9",
    "0,8 0,0 5,0 6,1 6,3 5,4 0,4;3,4 6,8",
    "6,1 5,0 1,0 0,1 0,3 1,4 5,4 6,5 6,7 5,8 1,8 0,7",
    "0,0 6,0;3,0 3,8",
    "0,0 0,7 1,8 5,8 6,7 6,0",
    "0,0 3,8 6,0",
    "0,0 1,8 3,3 5,8 6,0",
    "0,0 6,8;6,0 0,8",
    "0,0 3,4 6,0;3,4 3,8",
    "0,0 6,0 0,8 6,8",
    "4,0 2,0 2,8 4,8",
    "0,0 6,8",
    "2,0 4,0 4,8 2,8",
    "0,4 3,0 6,4",
    "0,8.5 6,8.5",
    "1,0 3,2",
    "1,3 5,3 6,4 6,8;6,5 1,5 0,6 0,7 1,8 5,8 6,7",
    "0,0 0,8;0,4 1,3 5,3 6,4 6,7 5,8 1,8 0,7",
    "6,4 5,3 1,3 0,4 0,7 1,8 5,8 6,7",
    "6,0 6,8;6,4 5,3 1,3 0,4 0,7 1,8 5,8 6,7",
    "0,5 6,5 6,4 5,3 1,3 0,4 0,7 1,8 5,8 6,7",
    "5,0 4,0 3,1 3,8;1,3 5,3",
    "6,3 6,9 5,10 1,10 0,9;6,4 5,3 1,3 0,4 0,7 1,8 5,8 6,7",
    "0,0 0,8;0,4 1,3 5,3 6,4 6,8",
    "3,3 3,8;3,1 3,1.4",
    "4,3 4,9 3,10 1,10;4,1 4,1.4",
    "0,0 0,8;5,3 0,6;2,5 6,8",
    "3,0 3,8",
    "0,3 0,8;0,4 1,3 2,3 3,4 3,8;3,4 4,3 5,3 6,4 6,8",
    "0,3 0,8;0,4 1,3 5,3 6,4 6,8",
    "1,3 5,3 6,4 6,7 5,8 1,8 0,7 0,4 1,3",
    "0,3 0,10;0,4 1,3 5,3 6,4 6,7 5,8 1,8 0,7",
    "6,3 6,10;6,4 5,3 1,3 0,4 0,7 1,8 5,8 6,7",
    "0,3 0,8;0,4 1,3 4,3 5,4",
    "6,4 5,3 1,3 0,4 0,5 1,6 5,6 6,7 6,7.5 5,8 1,8 0,7",
    "3,1 3,7 4,8 6,8;1,3 5,3",
    "0,3 0,7 1,8 5,8 6,7;6,3 6,8",
    "0,3 3,8 6,3",
    "0,3 1,8 3,5 5,8 6,3",
    "0,3 6,8;6,3 0,8",
    "0,3 3,8;6,3 2,10 1,10",
    "0,3 6,3 0,8 6,8",
    "5,0 3,1 3,3 1,4 3,5 3,7 5,8",
    "3,0 3,8",
    "1,0 3,1 3,3 5,4 3,5 3,7 1,8",
    "0,4 1,3 3,4 5,5 6,4",
]
