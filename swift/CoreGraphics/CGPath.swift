// CGPath / CGMutablePath — public CoreGraphics path API.
//
// Paths are stored as flattened element lists (move/line/quad/cubic/close)
// with absolute points in user space.  `CGContext.addPath` replays the
// elements into the context's op stream; `contains`, `boundingBox`, `apply`,
// `copy(dashingWithPhase:lengths:)` and `copy(strokingWithWidth:...)` are
// implemented geometrically.

@_exported import Foundation

private func _pathSqrt(_ x: Double) -> Double {
    if x <= 0 { return 0 }
    var g = x
    var i = 0
    while i < 40 { g = 0.5 * (g + x / g); i += 1 }
    return g
}
private func _pathHypot(_ x: Double, _ y: Double) -> Double { return _pathSqrt(x * x + y * y) }
private func _pathSin(_ x: Double) -> Double {
    var t = x
    while t > Double.pi { t -= 2 * Double.pi }
    while t < -Double.pi { t += 2 * Double.pi }
    let t2 = t * t
    return t * (1 - t2 / 6 + t2 * t2 / 120 - t2 * t2 * t2 / 5040 + t2 * t2 * t2 * t2 / 362880)
}
private func _pathCos(_ x: Double) -> Double { return _pathSin(x + Double.pi / 2) }

public enum CGPathElementType: Int {
    case moveToPoint = 0
    case addLineToPoint = 1
    case addQuadCurveToPoint = 2
    case addCurveToPoint = 3
    case closeSubpath = 4
}

public struct CGPathElement {
    public var type: CGPathElementType
    public var points: [CGPoint]
    public init(type: CGPathElementType, points: [CGPoint]) {
        self.type = type
        self.points = points
    }
}

public class CGPath {
    public struct Element {
        public var type: CGPathElementType
        public var points: [CGPoint]
    }
    public var elements: [Element] = []
    public var isEmpty: Bool { return elements.isEmpty }

    public init() {}
    public init(_ other: CGPath) { self.elements = other.elements }

    /// Rectangle path (CGPath(rect:transform:)).
    public convenience init(rect: CGRect, transform: UnsafePointer<CGAffineTransform>?) {
        self.init()
        let r = CGRect(x: rect.minX, y: rect.minY, width: abs(rect.width), height: abs(rect.height))
        let pts: [(CGFloat, CGFloat)] = [(r.minX, r.minY), (r.maxX, r.minY), (r.maxX, r.maxY), (r.minX, r.maxY)]
        for (i, (x, y)) in pts.enumerated() {
            var p = CGPoint(x: x, y: y)
            if let t = transform { p = CGPoint(x: t.pointee.a * x + t.pointee.c * y + t.pointee.tx, y: t.pointee.b * x + t.pointee.d * y + t.pointee.ty) }
            elements.append(Element(type: i == 0 ? .moveToPoint : .addLineToPoint, points: [p]))
        }
        elements.append(Element(type: .closeSubpath, points: []))
    }

    /// Ellipse inscribed in `rect` (4 cubic Béziers, k = 0.5522847498).
    public convenience init(ellipseIn rect: CGRect, transform: UnsafePointer<CGAffineTransform>?) {
        self.init()
        let rx = abs(rect.width) / 2, ry = abs(rect.height) / 2
        let cx = rect.midX, cy = rect.midY
        let k: CGFloat = 0.5522847498
        func tp(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            if let t = transform { return CGPoint(x: t.pointee.a * x + t.pointee.c * y + t.pointee.tx, y: t.pointee.b * x + t.pointee.d * y + t.pointee.ty) }
            return CGPoint(x: x, y: y)
        }
        elements.append(Element(type: .moveToPoint, points: [tp(cx + rx, cy)]))
        elements.append(Element(type: .addCurveToPoint, points: [tp(cx + rx, cy + ry * k), tp(cx + rx * k, cy + ry), tp(cx, cy + ry)]))
        elements.append(Element(type: .addCurveToPoint, points: [tp(cx - rx * k, cy + ry), tp(cx - rx, cy + ry * k), tp(cx - rx, cy)]))
        elements.append(Element(type: .addCurveToPoint, points: [tp(cx - rx, cy - ry * k), tp(cx - rx * k, cy - ry), tp(cx, cy - ry)]))
        elements.append(Element(type: .addCurveToPoint, points: [tp(cx + rx * k, cy - ry), tp(cx + rx, cy - ry * k), tp(cx + rx, cy)]))
        elements.append(Element(type: .closeSubpath, points: []))
    }

    /// Rounded rectangle path (CGPath(roundedRect:cornerWidth:cornerHeight:transform:)).
    public convenience init(roundedRect rect: CGRect, cornerWidth: CGFloat, cornerHeight: CGFloat, transform: UnsafePointer<CGAffineTransform>?) {
        self.init()
        let r = CGRect(x: rect.minX, y: rect.minY, width: abs(rect.width), height: abs(rect.height))
        let cw = min(max(0, abs(cornerWidth)), r.width / 2)
        let ch = min(max(0, abs(cornerHeight)), r.height / 2)
        func tp(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            if let t = transform { return CGPoint(x: t.pointee.a * x + t.pointee.c * y + t.pointee.tx, y: t.pointee.b * x + t.pointee.d * y + t.pointee.ty) }
            return CGPoint(x: x, y: y)
        }
        let k: CGFloat = 0.5522847498
        elements.append(Element(type: .moveToPoint, points: [tp(r.minX + cw, r.minY)]))
        elements.append(Element(type: .addLineToPoint, points: [tp(r.maxX - cw, r.minY)]))
        elements.append(Element(type: .addCurveToPoint, points: [tp(r.maxX - cw * (1 - k), r.minY), tp(r.maxX, r.minY + ch * (1 - k)), tp(r.maxX, r.minY + ch)]))
        elements.append(Element(type: .addLineToPoint, points: [tp(r.maxX, r.maxY - ch)]))
        elements.append(Element(type: .addCurveToPoint, points: [tp(r.maxX, r.maxY - ch * (1 - k)), tp(r.maxX - cw * (1 - k), r.maxY), tp(r.maxX - cw, r.maxY)]))
        elements.append(Element(type: .addLineToPoint, points: [tp(r.minX + cw, r.maxY)]))
        elements.append(Element(type: .addCurveToPoint, points: [tp(r.minX + cw * (1 - k), r.maxY), tp(r.minX, r.maxY - ch * (1 - k)), tp(r.minX, r.maxY - ch)]))
        elements.append(Element(type: .addLineToPoint, points: [tp(r.minX, r.minY + ch)]))
        elements.append(Element(type: .addCurveToPoint, points: [tp(r.minX, r.minY + ch * (1 - k)), tp(r.minX + cw * (1 - k), r.minY), tp(r.minX + cw, r.minY)]))
        elements.append(Element(type: .closeSubpath, points: []))
    }

    public func copy() -> CGPath { return CGPath(self) }
    public func mutableCopy() -> CGMutablePath {
        let p = CGMutablePath()
        p.elements = elements
        return p
    }

    /// Bounding box of all control points (conservative, like CGPath's
    /// boundingBoxOfPath for flattened curves).
    public var boundingBox: CGRect {
        var minX = Double.infinity, minY = Double.infinity
        var maxX = -Double.infinity, maxY = -Double.infinity
        for e in elements {
            for p in e.points {
                minX = min(minX, Double(p.x)); maxX = max(maxX, Double(p.x))
                minY = min(minY, Double(p.y)); maxY = max(maxY, Double(p.y))
            }
        }
        if minX.isInfinite { return .null }
        return CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
    }
    public var boundingBoxOfPath: CGRect { return boundingBox }

    /// True if `point` is inside the path (even-odd or non-zero winding rule).
    public func contains(_ point: CGPoint, using rule: Int = 0, transform: CGAffineTransform? = nil) -> Bool {
        var p = point
        if let t = transform {
            // inverse transform the point
            let det: Double = Double(t.a) * Double(t.d) - Double(t.b) * Double(t.c)
            if abs(det) < 1e-12 { return false }
            let x = Double(point.x) - Double(t.tx), y = Double(point.y) - Double(t.ty)
            p = CGPoint(x: CGFloat((x * Double(t.d) - y * Double(t.c)) / det),
                        y: CGFloat((y * Double(t.a) - x * Double(t.b)) / det))
        }
        // Flatten to polylines.
        let polys = _flattenedPolygons()
        let px = Double(p.x), py = Double(p.y)
        if rule == 1 {
            // even-odd
            var inside = false
            for poly in polys {
                let n = poly.count
                if n < 3 { continue }
                var j = n - 1
                for i in 0..<n {
                    let a = poly[i], b = poly[j]
                    if ((a.y > py) != (b.y > py)) && (px < (b.x - a.x) * (py - a.y) / (b.y - a.y) + a.x) {
                        inside.toggle()
                    }
                    j = i
                }
            }
            return inside
        }
        // non-zero winding
        var winding = 0
        for poly in polys {
            let n = poly.count
            if n < 3 { continue }
            var j = n - 1
            for i in 0..<n {
                let a = poly[i], b = poly[j]
                if a.y <= py {
                    if b.y > py && ((b.x - a.x) * (py - a.y) - (px - a.x) * (b.y - a.y)) > 0 { winding += 1 }
                } else {
                    if b.y <= py && ((b.x - a.x) * (py - a.y) - (px - a.x) * (b.y - a.y)) < 0 { winding -= 1 }
                }
                j = i
            }
        }
        return winding != 0
    }

    /// Apply `body` to each element (like `CGPath.applyWithBlock`).
    public func apply(_ body: (CGPathElement) -> Void) {
        for e in elements { body(CGPathElement(type: e.type, points: e.points)) }
    }

    /// Flattened closed polygons in user space.
    public func _flattenedPolygons() -> [[(x: Double, y: Double)]] {
        var polys: [[(x: Double, y: Double)]] = []
        var cur: [(x: Double, y: Double)] = []
        var start = (x: 0.0, y: 0.0)
        var last = (x: 0.0, y: 0.0)
        func flush() {
            if cur.count >= 2 { polys.append(cur) }
            cur = []
        }
        for e in elements {
            switch e.type {
            case .moveToPoint:
                flush()
                let p = e.points[0]
                start = (Double(p.x), Double(p.y))
                last = start
                cur = [start]
            case .addLineToPoint:
                let p = e.points[0]
                last = (Double(p.x), Double(p.y))
                cur.append(last)
            case .addQuadCurveToPoint:
                let c = e.points[0], p = e.points[1]
                let c1x = Double(c.x), c1y = Double(c.y), p1x = Double(p.x), p1y = Double(p.y)
                for k in 1...8 {
                    let t = Double(k) / 8.0, mt = 1 - t
                    cur.append((mt * mt * last.0 + 2 * mt * t * c1x + t * t * p1x,
                                mt * mt * last.1 + 2 * mt * t * c1y + t * t * p1y))
                }
                last = (p1x, p1y)
            case .addCurveToPoint:
                let c1 = e.points[0], c2 = e.points[1], p = e.points[2]
                let ax = Double(c1.x), ay = Double(c1.y), bx = Double(c2.x), by = Double(c2.y), p1x = Double(p.x), p1y = Double(p.y)
                for k in 1...12 {
                    let t = Double(k) / 12.0, mt = 1 - t
                    cur.append((mt * mt * mt * last.0 + 3 * mt * mt * t * ax + 3 * mt * t * t * bx + t * t * t * p1x,
                                mt * mt * mt * last.1 + 3 * mt * mt * t * ay + 3 * mt * t * t * by + t * t * t * p1y))
                }
                last = (p1x, p1y)
            case .closeSubpath:
                cur.append(start)
                last = start
                flush()
            }
        }
        flush()
        return polys
    }

    /// A dashed copy of the path.  `phase` offsets the dash pattern.
    public func copy(dashingWithPhase phase: CGFloat, lengths: [CGFloat]) -> CGPath {
        let out = CGMutablePath()
        let pat = lengths.map { Double($0) }.filter { $0 > 0 }
        if pat.isEmpty { return CGPath(self) }
        for poly in _flattenedPolygons() {
            if poly.count < 2 { continue }
            var idx = 0
            var remaining = pat[0]
            var drawing = true
            var ph = Double(phase)
            while ph > 0 {
                if ph >= remaining { ph -= remaining; idx = (idx + 1) % pat.count; remaining = pat[idx]; drawing.toggle() }
                else { remaining -= ph; ph = 0 }
            }
            var penDown = false
            for i in 0..<(poly.count - 1) {
                let a = poly[i], b = poly[i + 1]
                let dx = b.0 - a.0, dy = b.1 - a.1
                let segLen = _pathHypot(dx, dy)
                if segLen <= 1e-12 { continue }
                var t = 0.0
                while t < 1.0 - 1e-12 {
                    let remainSeg = segLen * (1.0 - t)
                    let step = min(remainSeg, remaining)
                    let t2: Double = t + step / segLen
                    let pa = CGPoint(x: a.0 + dx * t, y: a.1 + dy * t)
                    let pb = CGPoint(x: a.0 + dx * t2, y: a.1 + dy * t2)
                    if drawing {
                        if !penDown { out.move(to: pa); penDown = true }
                        out.addLine(to: pb)
                    } else {
                        penDown = false
                    }
                    t = t2
                    remaining -= step
                    if remaining <= 1e-9 {
                        idx = (idx + 1) % pat.count
                        remaining = pat[idx]
                        drawing.toggle()
                        penDown = false
                    }
                }
            }
        }
        return out
    }

    /// A stroked-outline copy of the path (approximated as a union of thick
    /// segments with round joins; suitable for filling with a colour).
    public func copy(strokingWithWidth width: CGFloat, lineCap: Int = 0, lineJoin: Int = 0, miterLimit: CGFloat = 10) -> CGPath {
        let out = CGMutablePath()
        let hw = Double(width) / 2
        if hw <= 0 { return out }
        func addCircle(_ c: CGPoint, _ r: Double) {
            let n = 12
            out.move(to: CGPoint(x: Double(c.x) + r, y: Double(c.y)))
            for i in 1...n {
                let a = Double(i) * 2 * Double.pi / Double(n)
                out.addLine(to: CGPoint(x: Double(c.x) + _pathCos(a) * r, y: Double(c.y) + _pathSin(a) * r))
            }
            out.closeSubpath()
        }
        for poly in _flattenedPolygons() {
            if poly.count < 2 { continue }
            for i in 0..<(poly.count - 1) {
                let a = poly[i], b = poly[i + 1]
                let dx = b.x - a.x, dy = b.y - a.y
                let l = _pathHypot(dx, dy)
                if l <= 1e-12 { continue }
                let nx = -dy / l * hw, ny = dx / l * hw
                out.move(to: CGPoint(x: a.x + nx, y: a.y + ny))
                out.addLine(to: CGPoint(x: b.x + nx, y: b.y + ny))
                out.addLine(to: CGPoint(x: b.x - nx, y: b.y - ny))
                out.addLine(to: CGPoint(x: a.x - nx, y: a.y - ny))
                out.closeSubpath()
                if lineJoin == 1 || lineCap == 1 {
                    addCircle(CGPoint(x: a.x, y: a.y), hw)
                    addCircle(CGPoint(x: b.x, y: b.y), hw)
                }
            }
            if lineCap == 1 {
                addCircle(CGPoint(x: poly[0].x, y: poly[0].y), hw)
                addCircle(CGPoint(x: poly[poly.count - 1].x, y: poly[poly.count - 1].y), hw)
            }
        }
        return out
    }

    // ---- CGContext bridging ----
    public func _emit(into ctx: CGContext) {
        for e in elements {
            switch e.type {
            case .moveToPoint: ctx.move(to: e.points[0])
            case .addLineToPoint: ctx.addLine(to: e.points[0])
            case .addQuadCurveToPoint: ctx.addQuadCurve(to: e.points[1], control: e.points[0])
            case .addCurveToPoint: ctx.addCurve(to: e.points[2], controlPoint1: e.points[0], controlPoint2: e.points[1])
            case .closeSubpath: ctx.closePath()
            }
        }
    }
}

public final class CGMutablePath: CGPath {
    public override init() { super.init() }

    public func move(to point: CGPoint) {
        elements.append(Element(type: .moveToPoint, points: [point]))
    }
    public func move(toX x: CGFloat, y: CGFloat) { move(to: CGPoint(x: x, y: y)) }
    public func addLine(to point: CGPoint) {
        elements.append(Element(type: .addLineToPoint, points: [point]))
    }
    public func addLine(toX x: CGFloat, y: CGFloat) { addLine(to: CGPoint(x: x, y: y)) }
    public func addQuadCurve(to end: CGPoint, control: CGPoint) {
        elements.append(Element(type: .addQuadCurveToPoint, points: [control, end]))
    }
    public func addCurve(to end: CGPoint, control1: CGPoint, control2: CGPoint) {
        elements.append(Element(type: .addCurveToPoint, points: [control1, control2, end]))
    }
    public func closeSubpath() {
        elements.append(Element(type: .closeSubpath, points: []))
    }
    public func addRect(_ rect: CGRect) {
        move(to: CGPoint(x: rect.minX, y: rect.minY))
        addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        closeSubpath()
    }
    public func addEllipse(in rect: CGRect) {
        addEllipse(in: rect, transform: nil)
    }
    public func addEllipse(in rect: CGRect, transform: CGAffineTransform?) {
        let cx = rect.midX, cy = rect.midY, rx = rect.width / 2, ry = rect.height / 2
        let k: CGFloat = 0.5522847498
        var pts: [CGPoint] = [
            CGPoint(x: cx + rx, y: cy),
            CGPoint(x: cx + rx, y: cy + ry * k), CGPoint(x: cx + rx * k, y: cy + ry), CGPoint(x: cx, y: cy + ry),
            CGPoint(x: cx - rx * k, y: cy + ry), CGPoint(x: cx - rx, y: cy + ry * k), CGPoint(x: cx - rx, y: cy),
            CGPoint(x: cx - rx, y: cy - ry * k), CGPoint(x: cx - rx * k, y: cy - ry), CGPoint(x: cx, y: cy - ry),
            CGPoint(x: cx + rx * k, y: cy - ry), CGPoint(x: cx + rx, y: cy - ry * k), CGPoint(x: cx + rx, y: cy),
        ]
        if let t = transform { pts = pts.map { $0.applying(t) } }
        move(to: pts[0])
        addCurve(to: pts[3], control1: pts[1], control2: pts[2])
        addCurve(to: pts[6], control1: pts[4], control2: pts[5])
        addCurve(to: pts[9], control1: pts[7], control2: pts[8])
        addCurve(to: pts[12], control1: pts[10], control2: pts[11])
        closeSubpath()
    }
    public func addRoundedRect(in rect: CGRect, cornerWidth: CGFloat, cornerHeight: CGFloat) {
        let r = min(cornerWidth, rect.width / 2), ry = min(cornerHeight, rect.height / 2)
        if r <= 0 || ry <= 0 { addRect(rect); return }
        let k: CGFloat = 0.5522847498
        let x0 = rect.minX, x1 = rect.maxX, y0 = rect.minY, y1 = rect.maxY
        move(to: CGPoint(x: x0 + r, y: y0))
        addLine(to: CGPoint(x: x1 - r, y: y0))
        addCurve(to: CGPoint(x: x1, y: y0 + ry), control1: CGPoint(x: x1 - r + r * k, y: y0), control2: CGPoint(x: x1, y: y0 + ry - ry * k))
        addLine(to: CGPoint(x: x1, y: y1 - ry))
        addCurve(to: CGPoint(x: x1 - r, y: y1), control1: CGPoint(x: x1, y: y1 - ry + ry * k), control2: CGPoint(x: x1 - r + r * k, y: y1))
        addLine(to: CGPoint(x: x0 + r, y: y1))
        addCurve(to: CGPoint(x: x0, y: y1 - ry), control1: CGPoint(x: x0 + r - r * k, y: y1), control2: CGPoint(x: x0, y: y1 - ry + ry * k))
        addLine(to: CGPoint(x: x0, y: y0 + ry))
        addCurve(to: CGPoint(x: x0 + r, y: y0), control1: CGPoint(x: x0, y: y0 + ry - ry * k), control2: CGPoint(x: x0 + r - r * k, y: y0))
        closeSubpath()
    }
    public func addArc(center: CGPoint, radius: CGFloat, startAngle: CGFloat, endAngle: CGFloat, clockwise: Bool) {
        let steps = max(4, Int(abs(Double(endAngle - startAngle)) * 16 / Double.pi))
        var first = true
        for i in 0...steps {
            let t = Double(i) / Double(steps)
            let a = Double(startAngle) + (Double(endAngle) - Double(startAngle)) * t
            let p = CGPoint(x: Double(center.x) + _pathCos(a) * Double(radius), y: Double(center.y) + _pathSin(a) * Double(radius))
            if first { move(to: p); first = false } else { addLine(to: p) }
        }
    }
    public func addPath(_ path: CGPath) { elements.append(contentsOf: path.elements) }
    public func addPath(_ path: CGPath, transform: CGAffineTransform) {
        for e in path.elements {
            elements.append(Element(type: e.type, points: e.points.map { $0.applying(transform) }))
        }
    }
    public func addLines(between points: [CGPoint]) {
        if points.isEmpty { return }
        move(to: points[0])
        for p in points.dropFirst() { addLine(to: p) }
    }
}

extension CGPoint {
    @_alwaysEmitIntoClient public func applying(_ t: CGAffineTransform) -> CGPoint {
        return CGPoint(x: Double(x) * Double(t.a) + Double(y) * Double(t.c) + Double(t.tx),
                       y: Double(x) * Double(t.b) + Double(y) * Double(t.d) + Double(t.ty))
    }
}

// ---- CGGradient / CGShading ---------------------------------------------

public final class CGGradient: NSObject {
    public let colors: [CGColor]
    public let locations: [CGFloat]?
    public let colorSpace: CGColorSpace?
    public init?(colorsSpace: CGColorSpace?, colors: [CGColor], locations: [CGFloat]?) {
        self.colorSpace = colorsSpace
        self.colors = colors
        self.locations = locations
        super.init()
    }
    public class func drawLinearGradient(_ gradient: CGGradient, start: CGPoint, end: CGPoint) -> CGGradient {
        return gradient
    }
}

public final class CGShading: NSObject {
    public let gradient: CGGradient?
    public let start: CGPoint
    public let end: CGPoint
    public let startRadius: CGFloat
    public let endRadius: CGFloat
    public let isRadial: Bool
    public init(gradient: CGGradient?, start: CGPoint, end: CGPoint, startRadius: CGFloat = 0, endRadius: CGFloat = 0, isRadial: Bool = false) {
        self.gradient = gradient
        self.start = start
        self.end = end
        self.startRadius = startRadius
        self.endRadius = endRadius
        self.isRadial = isRadial
        super.init()
    }
    public func draw(in ctx: CGContext) {
        guard let g = gradient else { return }
        let locs = g.locations ?? (0..<g.colors.count).map { CGFloat($0) / CGFloat(max(1, g.colors.count - 1)) }
        if isRadial {
            ctx.drawRadialGradient(colors: g.colors, locations: locs, startCenter: start, startRadius: startRadius, endCenter: end, endRadius: endRadius)
        } else {
            ctx.drawLinearGradient(colors: g.colors, locations: locs, start: start, end: end)
        }
    }
}

public func CGGradientCreateWithColors(_ space: CGColorSpace?, _ colors: [CGColor], _ locations: [CGFloat]?) -> CGGradient? {
    return CGGradient(colorsSpace: space, colors: colors, locations: locations)
}
public func CGGradientCreateWithColorComponents(_ space: CGColorSpace?, _ components: [CGFloat], _ locations: [CGFloat]?, _ count: Int) -> CGGradient? {
    let compsPerColor = components.count / max(1, count)
    var cols: [CGColor] = []
    for i in 0..<count {
        let base = i * compsPerColor
        if compsPerColor >= 4 {
            cols.append(CGColor(red: components[base], green: components[base + 1], blue: components[base + 2], alpha: components[base + 3]))
        } else if compsPerColor == 2 {
            cols.append(CGColor(gray: components[base], alpha: components[base + 1]))
        }
    }
    return CGGradient(colorsSpace: space, colors: cols, locations: locations)
}

// ---- CGPattern -----------------------------------------------------------

public final class CGPattern: NSObject {
    public let bounds: CGRect
    public let tile: CGImage?
    public init(bounds: CGRect, tile: CGImage? = nil) {
        self.bounds = bounds
        self.tile = tile
        super.init()
    }
}

// ---- CGColorSpace conversions --------------------------------------------

extension CGColorSpace {
    public static let displayP3 = CGColorSpace(name: "displayP3")
    public static let genericRGB = CGColorSpace(name: "genericRGB")
    public static let sRGBLinear = CGColorSpace(name: "sRGBLinear")
    public var model: String {
        if name.contains("Gray") { return "monochrome" }
        return "rgb"
    }
    public var numberOfComponents: Int { return model == "monochrome" ? 2 : 4 }
}
