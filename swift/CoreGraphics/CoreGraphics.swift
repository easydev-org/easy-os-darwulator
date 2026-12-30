@_exported import Foundation
@_exported import CoreGraphics

@frozen public struct CGFloat: Sendable, Equatable, Comparable, Hashable, Codable, SignedNumeric, LosslessStringConvertible,
    ExpressibleByFloatLiteral, ExpressibleByIntegerLiteral, CustomStringConvertible {
    public typealias Magnitude = CGFloat
    public init?(_ text: Swift.String) { guard let d = Swift.Double(text) else { return nil }; self.native = d }
    public typealias NativeType = Swift.Double
    public typealias FloatLiteralType = Swift.Double
    public typealias IntegerLiteralType = Swift.Int
    public var native: NativeType

    @_transparent public init() { self.native = 0.0 }
    @_transparent public init(_ value: Swift.Double) { self.native = value }
    @_transparent public init(_ value: Swift.Float) { self.native = NativeType(value) }
    @_transparent public init(_ value: Swift.Int) { self.native = NativeType(value) }
    @_transparent public init(integerLiteral value: Swift.Int) { self.native = Swift.Double(value) }
    @_transparent public init(floatLiteral value: Swift.Double) { self.native = value }
    public init(_ value: CoreGraphics.CGFloat) { self.native = value.native }

    @_transparent public static var infinity: CGFloat { CGFloat(NativeType.infinity) }
    @_transparent public static var nan: CGFloat { CGFloat(NativeType.nan) }
    @_transparent public static var zero: CGFloat { CGFloat(0) }
    @_transparent public static var pi: CGFloat { CGFloat(NativeType.pi) }
    @_transparent public static var greatestFiniteMagnitude: CGFloat { CGFloat(NativeType.greatestFiniteMagnitude) }

    @_transparent public static func + (lhs: CGFloat, rhs: CGFloat) -> CGFloat { CGFloat(lhs.native + rhs.native) }
    @_transparent public static func - (lhs: CGFloat, rhs: CGFloat) -> CGFloat { CGFloat(lhs.native - rhs.native) }
    @_transparent public static func * (lhs: CGFloat, rhs: CGFloat) -> CGFloat { CGFloat(lhs.native * rhs.native) }
    @_transparent public static func / (lhs: CGFloat, rhs: CGFloat) -> CGFloat { CGFloat(lhs.native / rhs.native) }
    @_transparent public static func += (lhs: inout CGFloat, rhs: CGFloat) { lhs.native += rhs.native }
    @_transparent public static func -= (lhs: inout CGFloat, rhs: CGFloat) { lhs.native -= rhs.native }
    @_transparent public static func *= (lhs: inout CGFloat, rhs: CGFloat) { lhs.native *= rhs.native }
    @_transparent public static func /= (lhs: inout CGFloat, rhs: CGFloat) { lhs.native /= rhs.native }
    @_transparent public static prefix func - (a: CGFloat) -> CGFloat { CGFloat(-a.native) }
    @_transparent public static func == (a: CGFloat, b: CGFloat) -> Swift.Bool { a.native == b.native }
    @_transparent public static func < (a: CGFloat, b: CGFloat) -> Swift.Bool { a.native < b.native }
    @_transparent public var description: Swift.String { native.description }
    @_transparent public var isFinite: Swift.Bool { native.isFinite }
    @_transparent public var isInfinite: Swift.Bool { native.isInfinite }
    @_transparent public var isNaN: Swift.Bool { native.isNaN }
    @_transparent public var isZero: Swift.Bool { native.isZero }
    @_transparent public var magnitude: CGFloat { CGFloat(native.magnitude) }
    @_transparent public mutating func negate() { native.negate() }
    @_transparent public func squareRoot() -> CGFloat { CGFloat(native.squareRoot()) }
    @_transparent public func rounded(_ rule: FloatingPointRoundingRule) -> CGFloat { CGFloat(native.rounded(rule)) }
    @_transparent public mutating func round(_ rule: FloatingPointRoundingRule) { native.round(rule) }
    @_transparent public func truncatingRemainder(dividingBy other: CGFloat) -> CGFloat { CGFloat(native.truncatingRemainder(dividingBy: other.native)) }
    @_transparent public func remainder(dividingBy other: CGFloat) -> CGFloat { CGFloat(native.remainder(dividingBy: other.native)) }
    @_transparent public func addingProduct(_ lhs: CGFloat, _ rhs: CGFloat) -> CGFloat { CGFloat(native.addingProduct(lhs.native, rhs.native)) }
    @_transparent public static func maximum(_ x: CGFloat, _ y: CGFloat) -> CGFloat { CGFloat(NativeType.maximum(x.native, y.native)) }
    @_transparent public static func minimum(_ x: CGFloat, _ y: CGFloat) -> CGFloat { CGFloat(NativeType.minimum(x.native, y.native)) }
    @_transparent public static func random(in range: ClosedRange<CGFloat>) -> CGFloat { CGFloat(NativeType.random(in: range.lowerBound.native...range.upperBound.native)) }
    @_transparent public init?<T: BinaryInteger>(exactly source: T) {
        guard let n = NativeType(exactly: source) else { return nil }
        self.native = n
    }
    @_alwaysEmitIntoClient public init<T: BinaryInteger>(_ source: T) { self.native = NativeType(source) }
    public init(sign: FloatingPointSign, exponentBitPattern: Swift.UInt, significandBitPattern: Swift.UInt) {
        self.native = NativeType(sign: sign, exponentBitPattern: exponentBitPattern,
                                 significandBitPattern: NativeType.RawSignificand(significandBitPattern))
    }
    public init(signOf: CGFloat, magnitudeOf: CGFloat) {
        self.native = NativeType(signOf: signOf.native, magnitudeOf: magnitudeOf.native)
    }
    @_transparent public var exponentBitPattern: Swift.UInt { native.exponentBitPattern }
    @_transparent public var significandBitPattern: Swift.UInt { Swift.UInt(native.significandBitPattern) }
    @_transparent public var sign: FloatingPointSign { native.sign }
    @_transparent public init(nan payload: Swift.UInt, signaling: Swift.Bool) {
        self.native = NativeType(nan: NativeType.RawSignificand(payload), signaling: signaling)
    }
    @_transparent public var ulp: CGFloat { CGFloat(native.ulp) }
    public init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        self.native = try c.decode(Swift.Double.self)
    }
    public func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        try c.encode(native)
    }
}

extension Swift.Double {
    @_transparent public init(_ value: CoreGraphics.CGFloat) { self = Swift.Double(value.native) }
}
extension Swift.Float {
    @_transparent public init(_ value: CoreGraphics.CGFloat) { self = Swift.Float(value.native) }
}
extension Swift.Int {
    @_transparent public init(_ value: CoreGraphics.CGFloat) { self = Swift.Int(value.native) }
}
extension Swift.Float80 {
    @_transparent public init(_ value: CoreGraphics.CGFloat) { self = Swift.Float80(value.native) }
}
// Comparable/Hashable from Equatable + <


// ---- Swift overlay for the Clang-imported CoreGraphics geometry types ----
extension CGLineCap: Sendable {}
extension CGLineJoin: Sendable {}
extension CGPathDrawingMode: Sendable {}
extension CGBlendMode: Sendable {}

extension CGPoint: Equatable, Hashable, Codable, Sendable {
    private enum CodingKeys: String, CodingKey { case x, y }
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(x: try c.decode(CGFloat.self, forKey: .x), y: try c.decode(CGFloat.self, forKey: .y))
    }
    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(x, forKey: .x); try c.encode(y, forKey: .y)
    }
    @_transparent public static var zero: CGPoint { CGPoint(x: 0, y: 0) }
    @_transparent public static func == (a: CGPoint, b: CGPoint) -> Bool { a.x == b.x && a.y == b.y }
    @_alwaysEmitIntoClient public func hash(into h: inout Hasher) { h.combine(x); h.combine(y) }
    @_alwaysEmitIntoClient public var hashValue: Int {
        var h = Hasher(); hash(into: &h); return h.finalize()
    }
}

extension CGSize: Equatable, Hashable, Codable, Sendable {
    private enum CodingKeys: String, CodingKey { case width, height }
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(width: try c.decode(CGFloat.self, forKey: .width), height: try c.decode(CGFloat.self, forKey: .height))
    }
    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(width, forKey: .width); try c.encode(height, forKey: .height)
    }
    @_transparent public static var zero: CGSize { CGSize(width: 0, height: 0) }
    @_transparent public static func == (a: CGSize, b: CGSize) -> Bool { a.width == b.width && a.height == b.height }
    @_alwaysEmitIntoClient public func hash(into h: inout Hasher) { h.combine(width); h.combine(height) }
    @_alwaysEmitIntoClient public var hashValue: Int {
        var h = Hasher(); hash(into: &h); return h.finalize()
    }
}

extension CGVector: Equatable, Codable, Sendable {
    private enum CodingKeys: String, CodingKey { case dx, dy }
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(dx: try c.decode(CGFloat.self, forKey: .dx), dy: try c.decode(CGFloat.self, forKey: .dy))
    }
    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(dx, forKey: .dx); try c.encode(dy, forKey: .dy)
    }
    @_transparent public static func == (a: CGVector, b: CGVector) -> Bool { a.dx == b.dx && a.dy == b.dy }
}

extension CGRect: Equatable, Hashable, Codable, Sendable {
    private enum CodingKeys: String, CodingKey { case origin, size }
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(origin: try c.decode(CGPoint.self, forKey: .origin), size: try c.decode(CGSize.self, forKey: .size))
    }
    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(origin, forKey: .origin); try c.encode(size, forKey: .size)
    }
    @_transparent public init(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat) {
        self.init(origin: CGPoint(x: x, y: y), size: CGSize(width: width, height: height))
    }
    public static var zero: CGRect { CGRect(x: 0, y: 0, width: 0, height: 0) }
    public static var null: CGRect { CGRect(x: CGFloat.infinity, y: CGFloat.infinity, width: 0, height: 0) }
    public static var infinite: CGRect { CGRect(x: -CGFloat.infinity, y: -CGFloat.infinity, width: CGFloat.infinity, height: CGFloat.infinity) }
    public var width: CGFloat { size.width }
    public var height: CGFloat { size.height }
    public var minX: CGFloat { origin.x }
    public var maxX: CGFloat { origin.x + size.width }
    public var minY: CGFloat { origin.y }
    public var maxY: CGFloat { origin.y + size.height }
    public var midX: CGFloat { origin.x + size.width / 2 }
    public var midY: CGFloat { origin.y + size.height / 2 }
    public var isEmpty: Bool { size.width <= 0 || size.height <= 0 }
    public var isNull: Bool { origin.x.isInfinite || origin.y.isInfinite }
    public func contains(_ p: CGPoint) -> Bool {
        if isEmpty || isNull { return false }
        return p.x >= minX && p.x < maxX && p.y >= minY && p.y < maxY
    }
    public func contains(_ r: CGRect) -> Bool {
        if isEmpty || isNull || r.isEmpty || r.isNull { return false }
        return r.minX >= minX && r.maxX <= maxX && r.minY >= minY && r.maxY <= maxY
    }
    public func intersects(_ r: CGRect) -> Bool { return maxX > r.minX && r.maxX > minX && maxY > r.minY && r.maxY > minY }
    public func insetBy(dx: CGFloat, dy: CGFloat) -> CGRect {
        return CGRect(x: origin.x + dx, y: origin.y + dy, width: size.width - dx * 2, height: size.height - dy * 2)
    }
    public func offsetBy(dx: CGFloat, dy: CGFloat) -> CGRect {
        return CGRect(x: origin.x + dx, y: origin.y + dy, width: size.width, height: size.height)
    }
    public var standardized: CGRect {
        let x0 = min(origin.x, origin.x + size.width), y0 = min(origin.y, origin.y + size.height)
        return CGRect(x: x0, y: y0, width: abs(size.width), height: abs(size.height))
    }
    public func union(_ other: CGRect) -> CGRect {
        if isEmpty { return other }
        if other.isEmpty { return self }
        let x0 = min(minX, other.minX), y0 = min(minY, other.minY)
        let x1 = max(maxX, other.maxX), y1 = max(maxY, other.maxY)
        return CGRect(x: x0, y: y0, width: x1 - x0, height: y1 - y0)
    }
    public func intersection(_ other: CGRect) -> CGRect {
        let x0 = max(minX, other.minX), y0 = max(minY, other.minY)
        let x1 = min(maxX, other.maxX), y1 = min(maxY, other.maxY)
        if x1 <= x0 || y1 <= y0 { return .null }
        return CGRect(x: x0, y: y0, width: x1 - x0, height: y1 - y0)
    }
    @_transparent public static func == (a: CGRect, b: CGRect) -> Bool { a.origin == b.origin && a.size == b.size }
    @_alwaysEmitIntoClient public func hash(into h: inout Hasher) { h.combine(origin); h.combine(size) }
    @_alwaysEmitIntoClient public var hashValue: Int {
        var h = Hasher(); hash(into: &h); return h.finalize()
    }
}

extension CGAffineTransform: Equatable, Codable, Sendable {
    private enum CodingKeys: String, CodingKey { case a, b, c, d, tx, ty }
    public init(from decoder: Decoder) throws {
        let cont = try decoder.container(keyedBy: CodingKeys.self)
        let a = try cont.decode(CGFloat.self, forKey: .a), b = try cont.decode(CGFloat.self, forKey: .b)
        let c = try cont.decode(CGFloat.self, forKey: .c), d = try cont.decode(CGFloat.self, forKey: .d)
        let tx = try cont.decode(CGFloat.self, forKey: .tx), ty = try cont.decode(CGFloat.self, forKey: .ty)
        self.init(a: a, b: b, c: c, d: d, tx: tx, ty: ty)
    }
    public func encode(to encoder: Encoder) throws {
        var cont = encoder.container(keyedBy: CodingKeys.self)
        try cont.encode(a, forKey: .a); try cont.encode(b, forKey: .b); try cont.encode(c, forKey: .c)
        try cont.encode(d, forKey: .d); try cont.encode(tx, forKey: .tx); try cont.encode(ty, forKey: .ty)
    }
    @_transparent public init(_ a: CGFloat, _ b: CGFloat, _ c: CGFloat, _ d: CGFloat, _ tx: CGFloat, _ ty: CGFloat) {
        self.init(a: a, b: b, c: c, d: d, tx: tx, ty: ty)
    }
    @_transparent public static var identity: CGAffineTransform { CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: 0, ty: 0) }
    @_transparent public init() { self.init(a: 1, b: 0, c: 0, d: 1, tx: 0, ty: 0) }
    @_alwaysEmitIntoClient public func translatedBy(x: CGFloat, y: CGFloat) -> CGAffineTransform {
        return CGAffineTransform(a: a, b: b, c: c, d: d, tx: tx + x * a + y * c, ty: ty + x * b + y * d)
    }
    @_alwaysEmitIntoClient public func scaledBy(x: CGFloat, y: CGFloat) -> CGAffineTransform {
        return CGAffineTransform(a: a * x, b: b * x, c: c * y, d: d * y, tx: tx, ty: ty)
    }
    @_alwaysEmitIntoClient public func concatenating(_ t: CGAffineTransform) -> CGAffineTransform {
        return CGAffineTransform(
            a: a * t.a + b * t.c, b: a * t.b + b * t.d,
            c: c * t.a + d * t.c, d: c * t.b + d * t.d,
            tx: tx * t.a + ty * t.c + t.tx, ty: tx * t.b + ty * t.d + t.ty)
    }
    @_alwaysEmitIntoClient public var isIdentity: Bool { a == 1 && b == 0 && c == 0 && d == 1 && tx == 0 && ty == 0 }
    @_transparent public static func == (a: CGAffineTransform, b: CGAffineTransform) -> Bool {
        a.a == b.a && a.b == b.b && a.c == b.c && a.d == b.d && a.tx == b.tx && a.ty == b.ty
    }
}

public final class CGColorSpace: NSObject {
    public let name: String
    public init(name: String) { self.name = name; super.init() }
    public static let sRGB = CGColorSpace(name: "sRGB")
    public static let deviceRGB = CGColorSpace(name: "deviceRGB")
    public static let deviceGray = CGColorSpace(name: "deviceGray")
}

@objc(CGColor)
public class CGColor: NSObject {
    public var components: [CGFloat]
    public var colorSpace: CGColorSpace?
    public var alpha: CGFloat {
        return components.count >= 4 ? components[3] : (components.count >= 2 ? components[1] : 1)
    }
    public init(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat = 1) {
        self.components = [red, green, blue, alpha]
        self.colorSpace = .sRGB
        super.init()
    }
    public init(gray: CGFloat, alpha: CGFloat = 1) {
        self.components = [gray, alpha]
        self.colorSpace = .deviceGray
        super.init()
    }
    public convenience init(components: [CGFloat], colorSpace: CGColorSpace?) {
        let cs = colorSpace ?? .sRGB
        if components.count == 2 {
            self.init(gray: components[0], alpha: components[1])
            return
        }
        let r = components.count > 0 ? components[0] : 0
        let g = components.count > 1 ? components[1] : 0
        let b = components.count > 2 ? components[2] : 0
        let a = components.count > 3 ? components[3] : 1
        self.init(red: r, green: g, blue: b, alpha: a)
        self.colorSpace = cs
    }
    public class func make(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) -> CGColor {
        return CGColor(red: red, green: green, blue: blue, alpha: alpha)
    }
    public func componentsString() -> NSString {
        let parts = components.map { String($0) }
        return NSString(utf8String: "[" + parts.joined(separator: ",") + "]")
    }
    public static let black = CGColor(red: 0, green: 0, blue: 0, alpha: 1)
    public static let white = CGColor(red: 1, green: 1, blue: 1, alpha: 1)
    public static let red = CGColor(red: 1, green: 0, blue: 0, alpha: 1)
    public static let green = CGColor(red: 0, green: 1, blue: 0, alpha: 1)
    public static let blue = CGColor(red: 0, green: 0, blue: 1, alpha: 1)
    public static let clear = CGColor(red: 0, green: 0, blue: 0, alpha: 0)
}

extension CGColor {
    public var hexString: String {
        func h(_ v: CGFloat) -> String {
            let n = max(0, min(255, Int((v * 255).rounded())))
            let s = String(n, radix: 16)
            return s.count == 1 ? "0" + s : s
        }
        let c = components
        if c.count >= 4 { return h(c[0]) + h(c[1]) + h(c[2]) }
        if c.count >= 2 { return h(c[0]) + h(c[0]) + h(c[0]) }
        return "000000"
    }
}

/// A recorded drawing command (headless implementation: keeps the full command
/// list so rendering results are inspectable on easyos without a GPU).
public struct CGContextOp: Equatable {
    public let name: String
    public let args: [CGFloat]
    public let label: String
}

@objc(CGContext)
public class CGContext: NSObject {
    public var width: Int
    public var height: Int
    public var fillColor: CGColor = .black
    public var strokeColor: CGColor = .black
    public var lineWidth: CGFloat = 1
    public var alpha: CGFloat = 1
    public var ops: [CGContextOp] = []
    private var gstack: [[CGColor]] = []
    public var userSpaceTransform: CGAffineTransform = .identity
    public var flipped: Bool = false
    /// Per-context gstate extras stored outside the instance (adding a stored
    /// property would change the class layout and break prebuilt clients).
    nonisolated(unsafe) private static var _extraStacks: [ObjectIdentifier: [(alpha: CGFloat, lineWidth: CGFloat, ctm: CGAffineTransform)]] = [:]
    private static func _saveExtra(saveState s: (alpha: CGFloat, lineWidth: CGFloat, ctm: CGAffineTransform), for ctx: CGContext) {
        _extraStacks[ObjectIdentifier(ctx), default: []].append(s)
    }
    private static func _popExtra(for ctx: CGContext) -> (alpha: CGFloat, lineWidth: CGFloat, ctm: CGAffineTransform)? {
        return _extraStacks[ObjectIdentifier(ctx)]?.popLast()
    }

    public init(width: Int, height: Int) {
        self.width = width
        self.height = height
        super.init()
    }

    private func emit(_ name: String, _ args: [CGFloat], _ label: String = "") {
        ops.append(CGContextOp(name: name, args: args, label: label))
        _rasterBuf = nil
    }

    public func saveGState() {
        gstack.append([fillColor, strokeColor])
        CGContext._saveExtra(saveState: (alpha, lineWidth, userSpaceTransform), for: self)
        emit("saveGState", [])
    }
    public func restoreGState() {
        if let c = gstack.popLast() { fillColor = c[0]; strokeColor = c[1] }
        if let e = CGContext._popExtra(for: self) { alpha = e.alpha; lineWidth = e.lineWidth; userSpaceTransform = e.ctm }
        emit("restoreGState", [])
    }
    public func setFillColor(_ color: CGColor) { fillColor = color; emit("setFillColor", color.components) }
    public func setFillColor(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        fillColor = CGColor(red: red, green: green, blue: blue, alpha: alpha)
        emit("setFillColor", fillColor.components)
    }
    public func setStrokeColor(_ color: CGColor) { strokeColor = color; emit("setStrokeColor", color.components) }
    public func setAlpha(_ a: CGFloat) { alpha = a; emit("setAlpha", [a]) }
    public func setLineWidth(_ w: CGFloat) { lineWidth = w; emit("setLineWidth", [w]) }

    public func fill(_ rect: CGRect) {
        emit("fill", [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height])
    }
    public func stroke(_ rect: CGRect) {
        emit("stroke", [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height])
    }
    public func fillEllipse(in rect: CGRect) {
        emit("fillEllipse", [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height])
    }
    public func strokeEllipse(in rect: CGRect) {
        emit("strokeEllipse", [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height])
    }
    public func clear(_ rect: CGRect) {
        emit("clear", [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height])
    }
    public func beginPath() { emit("beginPath", []) }
    public func closePath() { emit("closePath", []) }
    public func move(to p: CGPoint) { emit("moveTo", [p.x, p.y]) }
    public func move(toX x: CGFloat, y: CGFloat) { emit("moveTo", [x, y]) }
    public func addLine(to p: CGPoint) { emit("addLineTo", [p.x, p.y]) }
    public func addLine(toX x: CGFloat, y: CGFloat) { emit("addLineTo", [x, y]) }
    public func addRect(_ r: CGRect) { emit("addRect", [r.origin.x, r.origin.y, r.size.width, r.size.height]) }
    public func addEllipse(in r: CGRect) { emit("addEllipse", [r.origin.x, r.origin.y, r.size.width, r.size.height]) }
    public func fillPath() { emit("fillPath", []) }
    public func strokePath() { emit("strokePath", []) }
    public func addPath(_ path: CGPath) { path._emit(into: self) }
    public func addPath(_ path: CGPath, transform: CGAffineTransform) {
        for e in path.elements {
            let pts = e.points.map { $0.applying(transform) }
            switch e.type {
            case .moveToPoint: move(to: pts[0])
            case .addLineToPoint: addLine(to: pts[0])
            case .addQuadCurveToPoint: addQuadCurve(to: pts[1], control: pts[0])
            case .addCurveToPoint: addCurve(to: pts[2], controlPoint1: pts[0], controlPoint2: pts[1])
            case .closeSubpath: closePath()
            }
        }
    }
    public func drawPath(_ path: CGPath, mode: Int) {
        beginPath()
        addPath(path)
        if mode == 0 { fillPath() } else if mode == 1 { strokePath() } else { fillPath(); strokePath() }
    }
    public func fillPath(_ path: CGPath) { beginPath(); addPath(path); fillPath() }
    public func strokePath(_ path: CGPath) { beginPath(); addPath(path); strokePath() }
    public func clip(to path: CGPath) { addPath(path); clipPath() }
    public func clip(to rect: CGRect, mask: CGImage?) {
        if let m = mask, m.width > 0, m.height > 0 {
            emit("clipMask", [rect.minX, rect.minY, rect.width, rect.height, CGFloat(m.width), CGFloat(m.height)] + m.pixels.map { CGFloat($0) / 255.0 }, "")
        } else {
            clip(to: rect)
        }
    }
    public func drawLinearGradient(_ gradient: CGGradient, start: CGPoint, end: CGPoint, options: Int = 0) {
        let locs = gradient.locations ?? (0..<gradient.colors.count).map { CGFloat($0) / CGFloat(max(1, gradient.colors.count - 1)) }
        drawLinearGradient(colors: gradient.colors, locations: locs, start: start, end: end)
    }
    public func drawRadialGradient(_ gradient: CGGradient, startCenter: CGPoint, startRadius: CGFloat, endCenter: CGPoint, endRadius: CGFloat, options: Int = 0) {
        let locs = gradient.locations ?? (0..<gradient.colors.count).map { CGFloat($0) / CGFloat(max(1, gradient.colors.count - 1)) }
        drawRadialGradient(colors: gradient.colors, locations: locs, startCenter: startCenter, startRadius: startRadius, endCenter: endCenter, endRadius: endRadius)
    }
    public func setBlendMode(_ mode: Int) { emit("setBlendMode", [CGFloat(mode)]) }
    public func setShadow(offset: CGSize, blur: CGFloat, color: CGColor?) {
        var args: [CGFloat] = [offset.width, offset.height, blur]
        if let c = color { args.append(contentsOf: c.components) }
        emit("setShadow", args)
    }
    public func setLineDash(phase: CGFloat, lengths: [CGFloat]) {
        emit("setLineDash", [phase] + lengths)
    }
    public func draw(_ image: CGImage, in rect: CGRect, byTiling: Bool) {
        draw(image, in: rect)
    }
    public func draw(_ layer: AnyObject, in rect: CGRect) {}
    public func fill(_ rect: CGRect, blendMode: Int) { setBlendMode(blendMode); fill(rect) }
    public func beginTransparencyLayer(auxiliaryInfo: [String: Any]? = nil) { saveGState() }
    public func endTransparencyLayer() { restoreGState() }
    public func addArc(tangent1End p1: CGPoint, tangent2End p2: CGPoint, radius: CGFloat) {
        emit("addArcTangent", [p1.x, p1.y, p2.x, p2.y, radius])
    }
    public func setShouldAntialias(_ v: Bool) { emit("setShouldAntialias", [v ? 1 : 0]) }
    public func setAllowsAntialiasing(_ v: Bool) {}
    public func setMiterLimit(_ v: CGFloat) { emit("setMiterLimit", [v]) }
    public func setLineCap(_ cap: CGLineCap) { emit("setLineCap", [CGFloat(cap.rawValue)]) }
    public func setLineJoin(_ join: CGLineJoin) { emit("setLineJoin", [CGFloat(join.rawValue)]) }
    public func setFillColorSpace(_ cs: CGColorSpace) {}
    public func setStrokeColorSpace(_ cs: CGColorSpace) {}
    public func setFillColor(gray: CGFloat, alpha: CGFloat) { setFillColor(CGColor(gray: gray, alpha: alpha)) }
    public func setStrokeColor(gray: CGFloat, alpha: CGFloat) { setStrokeColor(CGColor(gray: gray, alpha: alpha)) }
    public func setStrokeColor(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        strokeColor = CGColor(red: red, green: green, blue: blue, alpha: alpha)
        emit("setStrokeColor", strokeColor.components)
    }
    public func setFillColor(_ color: CGColor, alpha: CGFloat) {
        let c = color.components
        if c.count >= 4 { fillColor = CGColor(red: c[0], green: c[1], blue: c[2], alpha: alpha) }
        else if c.count == 2 { fillColor = CGColor(gray: c[0], alpha: alpha) }
        emit("setFillColor", fillColor.components)
    }
    public func setStrokeColor(_ color: CGColor, alpha: CGFloat) {
        let c = color.components
        if c.count >= 4 { strokeColor = CGColor(red: c[0], green: c[1], blue: c[2], alpha: alpha) }
        else if c.count == 2 { strokeColor = CGColor(gray: c[0], alpha: alpha) }
        emit("setStrokeColor", strokeColor.components)
    }
    public func setPatternPhase(_ phase: CGPoint) { emit("setPatternPhase", [phase.x, phase.y]) }
    public func concatenate(_ t: CGAffineTransform) {
        userSpaceTransform = userSpaceTransform.concatenating(t)
        emit("concat", [t.a, t.b, t.c, t.d, t.tx, t.ty])
    }
    public func rotate(by angle: CGFloat, around point: CGPoint) {
        translateBy(x: point.x, y: point.y)
        rotate(by: angle)
        translateBy(x: -point.x, y: -point.y)
    }
    public var ctm: CGAffineTransform { return userSpaceTransform }
    public func getCTM() -> CGAffineTransform { return userSpaceTransform }
    public func clip(to rect: CGRect) {
        if let old = _clipRect { _clipRect = old.intersection(rect) } else { _clipRect = rect }
        emit("clip", [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height])
    }
    public func clipPath() { emit("clip", []) }
    public func translateBy(x: CGFloat, y: CGFloat) {
        userSpaceTransform = userSpaceTransform.concatenating(CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: x, ty: y))
        emit("translate", [x, y])
    }
    public func scaleBy(x: CGFloat, y: CGFloat) {
        userSpaceTransform = userSpaceTransform.concatenating(CGAffineTransform(a: x, b: 0, c: 0, d: y, tx: 0, ty: 0))
        emit("scale", [x, y])
    }
    public func rotate(by angle: CGFloat) { emit("rotate", [angle]) }
    public func draw(_ image: CGImage, in rect: CGRect) {
        if !image.pixels.isEmpty && image.pixels.count >= image.width * image.height * 4 {
            drawPixels(image.pixels, width: image.width, height: image.height, in: rect)
            if CGContext._bmpTable[ObjectIdentifier(self)] != nil,
               Int(rect.origin.x) == 0 && Int(rect.origin.y) == 0,
               Int(rect.size.width) == width && Int(rect.size.height) == height {
                let dst = CGContext._bmpTable[ObjectIdentifier(self)]!.0.assumingMemoryBound(to: UInt8.self)
                let bpr = CGContext._bmpTable[ObjectIdentifier(self)]!.1
                for y in 0..<height {
                    let srcOff = y * image.width * 4
                    let dstOff = y * bpr
                    for x in 0..<width * 4 { dst[dstOff + x] = image.pixels[srcOff + x] }
                }
            }
        } else {
            emit("drawImage", [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height], image.label)
        }
    }
    /// Draw a pixel buffer (RGBA8, row-major, top-left origin) scaled into `rect`.
    public func drawPixels(_ rgba: [UInt8], width: Int, height: Int, in rect: CGRect) {
        var args: [CGFloat] = [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height, CGFloat(width), CGFloat(height)]
        args.append(contentsOf: rgba.map { CGFloat($0) / 255.0 })
        emit("drawPixels", args, "")
    }
    public func addRoundedRect(in rect: CGRect, cornerWidth: CGFloat, cornerHeight: CGFloat) {
        emit("addRoundedRect", [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height, cornerWidth, cornerHeight])
    }
    public func addArc(center: CGPoint, radius: CGFloat, startAngle: CGFloat, endAngle: CGFloat, clockwise: Bool) {
        emit("addArc", [center.x, center.y, radius, startAngle, endAngle, clockwise ? 1 : 0])
    }
    public func addCurve(to end: CGPoint, controlPoint1 c1: CGPoint, controlPoint2 c2: CGPoint) {
        emit("addCurve", [end.x, end.y, c1.x, c1.y, c2.x, c2.y])
    }
    public func addQuadCurve(to end: CGPoint, control c: CGPoint) {
        emit("addQuadCurve", [end.x, end.y, c.x, c.y])
    }
    public func setLineCap(_ cap: Int) { emit("setLineCap", [CGFloat(cap)]) }
    public func setLineJoin(_ join: Int) { emit("setLineJoin", [CGFloat(join)]) }
    public func drawLinearGradient(colors: [CGColor], locations: [CGFloat], start: CGPoint, end: CGPoint) {
        var args: [CGFloat] = [start.x, start.y, end.x, end.y]
        args.append(contentsOf: locations)
        emit("linearGradient", args, colors.map { $0.hexString }.joined(separator: ","))
    }
    public func drawRadialGradient(colors: [CGColor], locations: [CGFloat], startCenter: CGPoint, startRadius: CGFloat, endCenter: CGPoint, endRadius: CGFloat) {
        var args: [CGFloat] = [startCenter.x, startCenter.y, startRadius, endCenter.x, endCenter.y, endRadius]
        args.append(contentsOf: locations)
        emit("radialGradient", args, colors.map { $0.hexString }.joined(separator: ","))
    }
    public func drawAngularGradient(colors: [CGColor], center: CGPoint, radius: CGFloat, startAngle: CGFloat, endAngle: CGFloat) {
        emit("angularGradient", [center.x, center.y, radius, startAngle, endAngle], colors.map { $0.hexString }.joined(separator: ","))
    }
    public func drawText(_ text: String, at point: CGPoint, fontSize: CGFloat, color: CGColor) {
        fillColor = color
        emit("drawText", [point.x, point.y, fontSize] + color.components, text)
    }
    public func drawText(_ text: String, in rect: CGRect, fontSize: CGFloat, color: CGColor) {
        fillColor = color
        emit("drawTextInRect", [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height, fontSize] + color.components, text)
    }
    public func drawTextAligned(_ text: String, in rect: CGRect, fontSize: CGFloat, color: CGColor, alignment: Int) {
        fillColor = color
        emit("drawTextInRect", [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height, fontSize] + color.components + [CGFloat(alignment)], text)
    }
    public func drawTextAligned(_ text: String, in rect: CGRect, fontSize: CGFloat, color: CGColor, alignment: Int, ascent: CGFloat) {
        fillColor = color
        emit("drawTextInRect", [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height, fontSize] + color.components + [CGFloat(alignment), ascent], text)
    }
    public func drawTextAligned(_ text: String, in rect: CGRect, fontSize: CGFloat, color: CGColor, alignment: Int, ascent: CGFloat, weight: CGFloat) {
        fillColor = color
        emit("drawTextInRect", [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height, fontSize] + color.components + [CGFloat(alignment), ascent, weight], text)
    }
    public func drawAttributedText(_ text: String, at point: CGPoint, fontSize: CGFloat, color: CGColor) {
        fillColor = color
        emit("drawAttributedText", [point.x, point.y, fontSize] + color.components, text)
    }
    public func fillRoundedRect(_ rect: CGRect, cornerRadius: CGFloat) {
        addRoundedRect(in: rect, cornerWidth: cornerRadius, cornerHeight: cornerRadius)
        fillPath()
    }
    public func strokeRoundedRect(_ rect: CGRect, cornerRadius: CGFloat, lineWidth: CGFloat = 1) {
        setLineWidth(lineWidth)
        addRoundedRect(in: rect, cornerWidth: cornerRadius, cornerHeight: cornerRadius)
        strokePath()
    }
    public func flush() {}
    public func makeImage() -> CGImage? {
        let b = _rasterBuffer()
        return CGImage(width: width, height: height, rgba: b, label: "context")
    }

    // Data-backed bitmap contexts: stores the caller's buffer; draw() copies
    // the rasterized output into it (matches CGContext(data:...) on Apple).
    private static var _bmpTable: [ObjectIdentifier: (UnsafeMutableRawPointer, Int)] = [:]
    public static func _bmpSet(_ ctx: CGContext, _ data: UnsafeMutableRawPointer, _ bpr: Int) {
        ctx._bmpPtr = data; ctx._bmpBpr = bpr
    }
    var _bmpPtr: UnsafeMutableRawPointer? { get { CGContext._bmpTable[ObjectIdentifier(self)]?.0 } set { if let p = newValue { CGContext._bmpTable[ObjectIdentifier(self)] = (p, _bmpBpr) } } }
    var _bmpBpr: Int { get { CGContext._bmpTable[ObjectIdentifier(self)]?.1 ?? 0 } set { if let p = _bmpPtr { CGContext._bmpTable[ObjectIdentifier(self)] = (p, newValue) } } }
    public func _flushBitmap() {
        guard let (ptr, bpr) = CGContext._bmpTable[ObjectIdentifier(self)] else { return }
        let b = _rasterBuffer()
        if b.count < width * height * 4 { return }
        let dst = ptr.assumingMemoryBound(to: UInt8.self)
        for y in 0..<height {
            let srcOff = y * width * 4
            let dstOff = y * bpr
            for x in 0..<width * 4 { dst[dstOff + x] = b[srcOff + x] }
        }
    }

    // ---- raster buffer shared with CoreText glyph drawing ----
    var _rasterBuf: [UInt8]? = nil
    var _clipRect: CGRect? = nil

    /// Current rasterized pixels (cached buffer if CoreText drew into it,
    /// otherwise a fresh rasterization of the recorded ops).
    public func _rasterBuffer() -> [UInt8] {
        if let b = _rasterBuf, b.count == width * height * 4 { return b }
        let r = _CGRaster(width: width, height: height)
        r.render(ops: ops)
        let b = r.rgbaBytes()
        _rasterBuf = b
        return b
    }
    public func _setRasterBuffer(_ b: [UInt8]) {
        if b.count == width * height * 4 { _rasterBuf = b }
    }
    public func _invalidateRasterBuffer() { _rasterBuf = nil }
    public func _currentClipRect() -> CGRect? { return _clipRect }
}

@objc(CGImage)
public class CGImage: NSObject {
    public var width: Int
    public var height: Int
    public var bitsPerComponent: Int = 8
    public var bitsPerPixel: Int = 32
    public var label: String
    /// Optional RGBA8 pixel data (row-major, top-left origin).
    public var pixels: [UInt8] = []
    public init(width: Int, height: Int, label: String = "image") {
        self.width = width; self.height = height; self.label = label
        super.init()
    }
    public init(width: Int, height: Int, rgba: [UInt8], label: String = "image") {
        self.width = width; self.height = height; self.label = label
        self.pixels = rgba
        super.init()
    }
    public convenience init?(data: [UInt8], width: Int, height: Int) {
        if data.count < width * height * 4 { return nil }
        self.init(width: width, height: height, rgba: data)
    }
    public var bytesPerRow: Int { return width * 4 }
}

public func CGBitmapContextCreate(
    _ data: UnsafeMutableRawPointer?, _ width: Int, _ height: Int,
    _ bitsPerComponent: Int, _ bytesPerRow: Int, _ space: CGColorSpace?, _ bitmapInfo: UInt32
) -> CGContext? {
    _ = data; _ = bitsPerComponent; _ = bytesPerRow; _ = space; _ = bitmapInfo
    return CGContext(width: width, height: height)
}

public func CGMainDisplayID() -> UInt32 { return 1 }
public func CGDisplayPixelsWide(_ d: UInt32) -> Int { return _dwDisplayPixels(d).0 }
public func CGDisplayPixelsHigh(_ d: UInt32) -> Int { return _dwDisplayPixels(d).1 }
@_silgen_name("dw_ws_display_count") private func _dwCgDispCount() -> Int32
@_silgen_name("dw_ws_display_info") private func _dwCgDispInfo(_ i: Int32, _ out: UnsafeMutablePointer<Int64>?) -> Int32
func _dwDisplayPixels(_ d: UInt32) -> (Int, Int) {
    let n = Int(_dwCgDispCount())
    if n <= 0 { return (1920, 1080) }
    let i = max(0, min(n - 1, Int(d) - 1))
    var info = [Int64](repeating: 0, count: 4)
    if _dwCgDispInfo(Int32(i), &info) == 0 {
        let scale = Double(bitPattern: UInt64(bitPattern: info[2]))
        let s = scale > 0 ? scale : 1.0
        return (Int((Double(info[0]) * s).rounded()), Int((Double(info[1]) * s).rounded()))
    }
    return (1920, 1080)
}
public struct CGDisplayMode { public var width = 1920; public var height = 1080 }

// ---- real Vulkan backend helpers (libvulkan / lavapipe) ----
@_silgen_name("dw_vk_init")
public func _dwVkInit() -> Int32
@_silgen_name("dw_vk_device_name")
public func _dwVkDeviceName(_ buf: UnsafeMutablePointer<UInt8>?, _ cap: Int) -> Int32
@_silgen_name("dw_vk_validate_graphics")
public func _dwVkValidateGraphics(_ vwords: UnsafePointer<UInt32>?, _ vcount: Int, _ ventry: UnsafePointer<UInt8>?, _ fwords: UnsafePointer<UInt32>?, _ fcount: Int, _ fentry: UnsafePointer<UInt8>?) -> Int32
@_silgen_name("dw_vk_validate_compute")
public func _dwVkValidateCompute(_ words: UnsafePointer<UInt32>?, _ count: Int, _ entry: UnsafePointer<UInt8>?) -> Int32
@_silgen_name("dw_vk_dispatch_compute")
public func _dwVkDispatchCompute(_ words: UnsafePointer<UInt32>?, _ count: Int, _ entry: UnsafePointer<UInt8>?) -> Int32
