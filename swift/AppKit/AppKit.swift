@_exported import Foundation
@_exported import CoreGraphics
@_exported import QuartzCore

public typealias NSRect = CGRect
public typealias NSPoint = CGPoint
public typealias NSSize = CGSize

// =====================================================================
// NSColor
// =====================================================================

@objc(NSColor)
open class NSColor: NSObject {
    public var cgColorValue: CGColor
    public init(cg: CGColor) { self.cgColorValue = cg; super.init() }
    public override init() { self.cgColorValue = CGColor(red: 0, green: 0, blue: 0, alpha: 1); super.init() }
    private static func make(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> NSColor {
        return NSColor(cg: CGColor(red: r, green: g, blue: b, alpha: a))
    }
    public static let black = make(0, 0, 0)
    public static let white = make(1, 1, 1)
    public static let red = make(1, 0, 0)
    public static let green = make(0, 1, 0)
    public static let blue = make(0, 0, 1)
    public static let yellow = make(1, 1, 0)
    public static let orange = make(1, 0.5, 0)
    public static let purple = make(0.5, 0, 0.5)
    public static let brown = make(0.6, 0.4, 0.2)
    public static let gray = make(0.5, 0.5, 0.5)
    public static let darkGray = make(0.33, 0.33, 0.33)
    public static let lightGray = make(0.66, 0.66, 0.66)
    public static let clear = make(0, 0, 0, 0)
    public static let labelColor = make(0, 0, 0)
    public static let secondaryLabelColor = make(0.4, 0.4, 0.4)
    public static let tertiaryLabelColor = make(0.6, 0.6, 0.6)
    public static let quaternaryLabelColor = make(0.75, 0.75, 0.75)
    public static let controlBackgroundColor = make(0.95, 0.95, 0.95)
    public static let windowBackgroundColor = make(0.93, 0.93, 0.93)
    public static let textBackgroundColor = make(1, 1, 1)
    public static let separatorColor = make(0.8, 0.8, 0.8)
    public static let selectedTextBackgroundColor = make(0.0, 0.4, 0.8)
    public static let selectedTextColor = make(1, 1, 1)
    public static let controlAccentColor = make(0, 0.478, 1)
    public static let systemBlue = make(0, 0.478, 1)
    public static let systemRed = make(1, 0.231, 0.188)
    public static let systemGreen = make(0.204, 0.78, 0.349)
    public static let systemOrange = make(1, 0.584, 0)
    public static let systemYellow = make(1, 0.8, 0)
    public static let systemPink = make(1, 0.176, 0.333)
    public static let systemPurple = make(0.686, 0.322, 0.871)
    public static let systemTeal = make(0.353, 0.784, 0.98)
    public static let systemIndigo = make(0.345, 0.337, 0.839)
    public static let systemMint = make(0, 0.78, 0.745)
    public static let systemCyan = make(0.196, 0.678, 0.902)
    public static let systemBrown = make(0.635, 0.518, 0.369)
    public static let selectedContentBackgroundColor = make(0.0, 0.4, 0.8)

    public class func colorWithCalibratedRed(_ r: CGFloat, green g: CGFloat, blue b: CGFloat, alpha a: CGFloat) -> NSColor {
        return NSColor(cg: CGColor(red: r, green: g, blue: b, alpha: a))
    }
    public class func colorWithRed(_ r: CGFloat, green g: CGFloat, blue b: CGFloat, alpha a: CGFloat) -> NSColor {
        return NSColor(cg: CGColor(red: r, green: g, blue: b, alpha: a))
    }
    public class func colorWithCalibratedWhite(_ w: CGFloat, alpha a: CGFloat) -> NSColor {
        return NSColor(cg: CGColor(gray: w, alpha: a))
    }
    public class func colorWithWhite(_ w: CGFloat, alpha a: CGFloat) -> NSColor {
        return NSColor(cg: CGColor(gray: w, alpha: a))
    }
    public class func colorWithDeviceRed(_ r: CGFloat, green g: CGFloat, blue b: CGFloat, alpha a: CGFloat) -> NSColor {
        return NSColor(cg: CGColor(red: r, green: g, blue: b, alpha: a))
    }
    public class func colorWithDeviceWhite(_ w: CGFloat, alpha a: CGFloat) -> NSColor {
        return NSColor(cg: CGColor(gray: w, alpha: a))
    }
    /// HSB -> RGB. Hue is 0...1, saturation 0...1, brightness 0...1.
    public class func colorWithHue(_ h: CGFloat, saturation s: CGFloat, brightness v: CGFloat, alpha a: CGFloat) -> NSColor {
        let hh = (h - _nsFloor(h)) * 6
        let sector = Int(_nsFloor(hh))
        let f = hh - CGFloat(sector)
        let p = v * (1 - s), q = v * (1 - s * f), t = v * (1 - s * (1 - f))
        var r: CGFloat = v, g: CGFloat = v, b: CGFloat = v
        switch sector % 6 {
        case 0: r = v; g = t; b = p
        case 1: r = q; g = v; b = p
        case 2: r = p; g = v; b = t
        case 3: r = p; g = q; b = v
        case 4: r = t; g = p; b = v
        default: r = v; g = p; b = q
        }
        return NSColor(cg: CGColor(red: r, green: g, blue: b, alpha: a))
    }
    public class func colorWithCalibratedHue(_ h: CGFloat, saturation s: CGFloat, brightness v: CGFloat, alpha a: CGFloat) -> NSColor {
        return colorWithHue(h, saturation: s, brightness: v, alpha: a)
    }
    public class func colorWithCGColor(_ c: UnsafeRawPointer?) -> NSColor { return NSColor() }
    public class func colorWithCatalogName(_ name: String, colorName: String) -> NSColor? { return NSColor() }

    public var redComponent: CGFloat { return cgColorValue.components.count > 2 ? cgColorValue.components[0] : cgColorValue.components[0] }
    public var greenComponent: CGFloat { return cgColorValue.components.count > 2 ? cgColorValue.components[1] : cgColorValue.components[0] }
    public var blueComponent: CGFloat { return cgColorValue.components.count > 2 ? cgColorValue.components[2] : cgColorValue.components[0] }
    public var whiteComponent: CGFloat { return cgColorValue.components[0] }
    public var alphaComponent: CGFloat { return cgColorValue.alpha }
    public var numberOfComponents: Int { return cgColorValue.components.count }
    public var colorSpaceName: String { return cgColorValue.colorSpace?.name ?? "sRGB" }

    /// Hue/saturation/brightness derived from the stored RGB components.
    public var hueComponent: CGFloat {
        let c = cgColorValue.components
        let r = c.count >= 3 ? c[0] : c[0], g = c.count >= 3 ? c[1] : c[0], b = c.count >= 3 ? c[2] : c[0]
        let mx = max(r, max(g, b)), mn = min(r, min(g, b))
        let d = mx - mn
        if d < 0.00001 { return 0 }
        var h: CGFloat = 0
        if mx == r { h = (g - b) / d }
        else if mx == g { h = (b - r) / d + 2 }
        else { h = (r - g) / d + 4 }
        h /= 6
        if h < 0 { h += 1 }
        return h
    }
    public var saturationComponent: CGFloat {
        let c = cgColorValue.components
        let r = c.count >= 3 ? c[0] : c[0], g = c.count >= 3 ? c[1] : c[0], b = c.count >= 3 ? c[2] : c[0]
        let mx = max(r, max(g, b)), mn = min(r, min(g, b))
        return mx <= 0 ? 0 : (mx - mn) / mx
    }
    public var brightnessComponent: CGFloat {
        let c = cgColorValue.components
        return c.count >= 3 ? max(c[0], max(c[1], c[2])) : c[0]
    }

    public func getHue(_ h: UnsafeMutablePointer<CGFloat>?, saturation s: UnsafeMutablePointer<CGFloat>?, brightness v: UnsafeMutablePointer<CGFloat>?, alpha a: UnsafeMutablePointer<CGFloat>?) {
        h?.pointee = hueComponent; s?.pointee = saturationComponent; v?.pointee = brightnessComponent; a?.pointee = alphaComponent
    }
    public func getRed(_ r: UnsafeMutablePointer<CGFloat>?, green g: UnsafeMutablePointer<CGFloat>?, blue b: UnsafeMutablePointer<CGFloat>?, alpha a: UnsafeMutablePointer<CGFloat>?) {
        r?.pointee = redComponent; g?.pointee = greenComponent; b?.pointee = blueComponent; a?.pointee = alphaComponent
    }
    public func withAlphaComponent(_ a: CGFloat) -> NSColor {
        let c = cgColorValue.components
        if c.count >= 4 { return NSColor(cg: CGColor(red: c[0], green: c[1], blue: c[2], alpha: a)) }
        return NSColor(cg: CGColor(gray: c[0], alpha: a))
    }
    public func blended(withFraction fraction: CGFloat, of color: NSColor) -> NSColor? {
        let a = cgColorValue.components, b = color.cgColorValue.components
        let ar = a.count >= 3 ? a[0] : a[0], ag = a.count >= 3 ? a[1] : a[0], ab = a.count >= 3 ? a[2] : a[0]
        let br = b.count >= 3 ? b[0] : b[0], bg = b.count >= 3 ? b[1] : b[0], bb = b.count >= 3 ? b[2] : b[0]
        let f = max(0, min(1, fraction))
        return NSColor(cg: CGColor(red: ar + (br - ar) * f, green: ag + (bg - ag) * f, blue: ab + (bb - ab) * f,
                                   alpha: alphaComponent + (color.alphaComponent - alphaComponent) * f))
    }
    public func highlight(withLevel val: CGFloat) -> NSColor? {
        return blended(withFraction: max(0, min(1, val)), of: .white)
    }
    public func shadow(withLevel val: CGFloat) -> NSColor? {
        return blended(withFraction: max(0, min(1, val)), of: .black)
    }
    public func toCGColor() -> CGColor { return cgColorValue }
    public func set() {
        guard let ctx = NSGraphicsContext.current()?.cg else { return }
        ctx.setFillColor(cgColorValue)
    }
    public func setFill() { NSGraphicsContext.current()?.cg.setFillColor(cgColorValue) }
    public func setStroke() { NSGraphicsContext.current()?.cg.setStrokeColor(cgColorValue) }
    public var isEqualColor: Bool { return true }
    public func isEqual(_ other: NSColor) -> Bool {
        let a = cgColorValue.components, b = other.cgColorValue.components
        if a.count != b.count { return false }
        for i in 0..<a.count { if abs(a[i] - b[i]) > 0.0001 { return false } }
        return true
    }
    /// Hex representation like "rrggbb" (for tests / diagnostics).
    public var hexString: String {
        func h(_ v: CGFloat) -> String {
            let n = max(0, min(255, Int((v * 255).rounded())))
            let s = String(n, radix: 16)
            return s.count == 1 ? "0" + s : s
        }
        let c = cgColorValue.components
        if c.count >= 4 { return h(c[0]) + h(c[1]) + h(c[2]) }
        return h(c[0]) + h(c[0]) + h(c[0])
    }
}

private func _nsFloor(_ v: CGFloat) -> CGFloat { let t = CGFloat(Int64(v)); return t > v ? t - 1 : t }
private func _nsCeil(_ v: CGFloat) -> CGFloat { let t = CGFloat(Int64(v)); return t < v ? t + 1 : t }

// =====================================================================
// NSFont
// =====================================================================

@objc(NSFont)
open class NSFont: NSObject {
    public var fontName: String
    public var pointSize: CGFloat
    public var traits: [String]
    public init(name: String, size: CGFloat, traits: [String] = []) {
        self.fontName = name; self.pointSize = size; self.traits = traits
        super.init()
    }
    public class var systemFont: NSFont { return NSFont(name: ".SFNS-Regular", size: 13) }
    public class var labelFont: NSFont { return NSFont(name: ".SFNS-Regular", size: 13) }
    public class var boldSystemFont: NSFont { return NSFont(name: ".SFNS-Bold", size: 13) }
    public class var smallSystemFont: NSFont { return NSFont(name: ".SFNS-Regular", size: 11) }
    public class var systemFontSize: CGFloat { return 13 }
    public class var smallSystemFontSize: CGFloat { return 11 }
    public class func systemFont(ofSize size: CGFloat) -> NSFont {
        return NSFont(name: ".SFNS-Regular", size: size)
    }
    public class func boldSystemFont(ofSize size: CGFloat) -> NSFont {
        return NSFont(name: ".SFNS-Bold", size: size)
    }
    public class func labelFont(ofSize size: CGFloat) -> NSFont {
        return NSFont(name: ".SFNS-Regular", size: size)
    }
    public class func systemFontOfSize(_ size: CGFloat) -> NSFont {
        return NSFont(name: ".SFNS-Regular", size: size)
    }
    public class func boldSystemFontOfSize(_ size: CGFloat) -> NSFont {
        return NSFont(name: ".SFNS-Bold", size: size)
    }
    public class func monospacedSystemFont(ofSize size: CGFloat, weight: Int) -> NSFont {
        return NSFont(name: ".SFNS-Mono", size: size)
    }
    public class func fontWithName(_ name: String?, size: CGFloat) -> NSFont? {
        return NSFont(name: name ?? "Helvetica", size: size)
    }
    public var isBold: Bool { return fontName.contains("Bold") || traits.contains("bold") }
    public var isItalic: Bool { return traits.contains("italic") }
    public var ascender: CGFloat { return CGTextAscent(pointSize) }
    public var descender: CGFloat { return -CGTextDescent(pointSize) }
    public var leading: CGFloat { return pointSize * 0.1 }
    public var capHeight: CGFloat { return pointSize * 0.7 }
    public var xHeight: CGFloat { return pointSize * 0.5 }
    public var lineHeight: CGFloat { return ascender - descender + leading }
    public var boundingRectForFont: CGRect { return CGRect(x: 0, y: descender, width: 0, height: lineHeight) }
    public var maximumAdvancement: CGSize { return CGSize(width: width(of: "M"), height: lineHeight) }
    public func width(of text: String) -> CGFloat {
        return CGTextWidth(text, pointSize)
    }
    public func size(of text: String) -> CGSize {
        return CGSize(width: width(of: text), height: lineHeight)
    }
}

// =====================================================================
// NSGraphicsContext
// =====================================================================

@objc(NSGraphicsContext)
open class NSGraphicsContext: NSObject {
    public var cg: CGContext
    private static var _current: NSGraphicsContext? = nil
    public init(cg: CGContext) { self.cg = cg; super.init() }
    public class func current() -> NSGraphicsContext? {
        if let c = _current { return c }
        let c = NSGraphicsContext(cg: CGContext(width: 800, height: 600))
        _current = c
        return c
    }
    public class func setCurrent(_ c: NSGraphicsContext?) { _current = c }
    public class func graphicsContextWithCGContext(_ cg: CGContext) -> NSGraphicsContext {
        return NSGraphicsContext(cg: cg)
    }
    public class func graphicsContext(withCGContext cg: CGContext) -> NSGraphicsContext {
        return NSGraphicsContext(cg: cg)
    }
    public func saveGraphicsState() { cg.saveGState() }
    public func restoreGraphicsState() { cg.restoreGState() }
    public func flushGraphics() { cg.flush() }
    public func cgContext() -> CGContext { return cg }
}

public func NSRectFill(_ r: CGRect) {
    guard let ctx = NSGraphicsContext.current() else { return }
    ctx.cg.fill(r)
}
public func NSFrameRect(_ r: CGRect) {
    guard let ctx = NSGraphicsContext.current() else { return }
    ctx.cg.stroke(r)
}
public func NSBezierPathFill(_ path: NSBezierPath) { path.fill() }
public func NSBezierPathStroke(_ path: NSBezierPath) { path.stroke() }

// ---- NSBezierPath (records into the current CGContext) ----

@objc(NSBezierPath)
open class NSBezierPath: NSObject {
    public var elements: [(String, [CGPoint])] = []
    public var lineWidth: CGFloat = 1
    public var currentPoint: CGPoint = .zero
    public override init() { super.init() }
    public class func bezierPath() -> NSBezierPath { return NSBezierPath() }
    public class func rect(_ r: CGRect) -> NSBezierPath { let p = NSBezierPath(); p.appendRect(r); return p }
    public class func oval(in r: CGRect) -> NSBezierPath { let p = NSBezierPath(); p.appendOval(in: r); return p }
    public class func roundedRect(_ r: CGRect, xRadius: CGFloat, yRadius: CGFloat) -> NSBezierPath {
        let p = NSBezierPath(); p.appendRoundedRect(r, xRadius: xRadius, yRadius: yRadius); return p
    }
    public func move(to p: CGPoint) { elements.append(("move", [p])); currentPoint = p }
    public func line(to p: CGPoint) { elements.append(("line", [p])); currentPoint = p }
    public func curve(to p: CGPoint, controlPoint1 c1: CGPoint, controlPoint2 c2: CGPoint) {
        elements.append(("curve", [p, c1, c2])); currentPoint = p
    }
    public func close() { elements.append(("close", [])) }
    public func appendRect(_ r: CGRect) { elements.append(("rect", [r.origin, CGPoint(x: r.maxX, y: r.maxY)])) }
    public func appendOval(in r: CGRect) { elements.append(("oval", [r.origin, CGPoint(x: r.maxX, y: r.maxY)])) }
    public func appendRoundedRect(_ r: CGRect, xRadius: CGFloat, yRadius: CGFloat) {
        elements.append(("roundedRect", [r.origin, CGPoint(x: r.maxX, y: r.maxY), CGPoint(x: xRadius, y: yRadius)]))
    }
    public func removeAllPoints() { elements.removeAll() }
    public func setLineWidth(_ w: CGFloat) { lineWidth = w }
    public func fill() {
        guard let ctx = NSGraphicsContext.current()?.cg else { return }
        ctx.saveGState()
        ctx.setLineWidth(lineWidth)
        for (kind, pts) in elements {
            switch kind {
            case "move": ctx.move(to: pts[0])
            case "line": ctx.addLine(to: pts[0])
            case "curve": ctx.addCurve(to: pts[0], controlPoint1: pts[1], controlPoint2: pts[2])
            case "close": ctx.closePath()
            case "rect": ctx.addRect(CGRect(x: pts[0].x, y: pts[0].y, width: pts[1].x - pts[0].x, height: pts[1].y - pts[0].y))
            case "oval": ctx.addEllipse(in: CGRect(x: pts[0].x, y: pts[0].y, width: pts[1].x - pts[0].x, height: pts[1].y - pts[0].y))
            case "roundedRect": ctx.addRoundedRect(in: CGRect(x: pts[0].x, y: pts[0].y, width: pts[1].x - pts[0].x, height: pts[1].y - pts[0].y), cornerWidth: pts[2].x, cornerHeight: pts[2].y)
            default: break
            }
        }
        ctx.fillPath()
        ctx.restoreGState()
    }
    public func stroke() {
        guard let ctx = NSGraphicsContext.current()?.cg else { return }
        ctx.saveGState()
        ctx.setLineWidth(lineWidth)
        for (kind, pts) in elements {
            switch kind {
            case "move": ctx.move(to: pts[0])
            case "line": ctx.addLine(to: pts[0])
            case "curve": ctx.addCurve(to: pts[0], controlPoint1: pts[1], controlPoint2: pts[2])
            case "close": ctx.closePath()
            case "rect": ctx.addRect(CGRect(x: pts[0].x, y: pts[0].y, width: pts[1].x - pts[0].x, height: pts[1].y - pts[0].y))
            case "oval": ctx.addEllipse(in: CGRect(x: pts[0].x, y: pts[0].y, width: pts[1].x - pts[0].x, height: pts[1].y - pts[0].y))
            case "roundedRect": ctx.addRoundedRect(in: CGRect(x: pts[0].x, y: pts[0].y, width: pts[1].x - pts[0].x, height: pts[1].y - pts[0].y), cornerWidth: pts[2].x, cornerHeight: pts[2].y)
            default: break
            }
        }
        ctx.strokePath()
        ctx.restoreGState()
    }
}

public struct EdgeInsets: Equatable {
    public var top: CGFloat, leading: CGFloat, bottom: CGFloat, trailing: CGFloat
    public init(top: CGFloat = 0, leading: CGFloat = 0, bottom: CGFloat = 0, trailing: CGFloat = 0) {
        self.top = top; self.leading = leading; self.bottom = bottom; self.trailing = trailing
    }
    public static let zero = EdgeInsets()
}

// =====================================================================
// Events
// =====================================================================

@objc(NSEvent)
open class NSEvent: NSObject {
    public struct ModifierFlags: OptionSet {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public static let capsLock = ModifierFlags(rawValue: 1 << 16)
        public static let shift = ModifierFlags(rawValue: 1 << 17)
        public static let control = ModifierFlags(rawValue: 1 << 18)
        public static let option = ModifierFlags(rawValue: 1 << 19)
        public static let command = ModifierFlags(rawValue: 1 << 20)
        public static let numericPad = ModifierFlags(rawValue: 1 << 21)
        public static let help = ModifierFlags(rawValue: 1 << 22)
        public static let function = ModifierFlags(rawValue: 1 << 23)
        public static let deviceIndependentFlagsMask = ModifierFlags(rawValue: 0xFFFF0000)
    }

    public enum EventType: UInt {
        case leftMouseDown = 1, leftMouseUp = 2, rightMouseDown = 3, rightMouseUp = 4
        case mouseMoved = 5, leftMouseDragged = 6, rightMouseDragged = 7
        case mouseEntered = 8, mouseExited = 9
        case keyDown = 10, keyUp = 11, flagsChanged = 12
        case appKitDefined = 13, systemDefined = 14, applicationDefined = 15, periodic = 16
        case cursorUpdate = 17, scrollWheel = 22, tabletPoint = 23, otherMouseDown = 25
        case otherMouseUp = 26, otherMouseDragged = 27, gesture = 29, magnify = 30, swipe = 31
        case rotate = 18, beginGesture = 19, endGesture = 20, tabletProximity = 24
        case smartMagnify = 32, quickLook = 33, pressure = 34, directTouch = 37, changeMode = 38
    }

    public var type: EventType = .leftMouseDown
    public var typeName: String = "leftMouseDown"
    public var location: CGPoint = .zero
    public var keyCode: UInt16 = 0
    public var characters: String? = ""
    public var charactersIgnoringModifiers: String? = ""
    public var modifierFlags: ModifierFlags = []
    public var clickCount: Int = 1
    public var buttonNumber: Int = 0
    public var timestamp: Double = 0
    public var windowNumber: Int = 0
    public var window: NSWindow? = nil
    public weak var windowRef: NSWindow? = nil
    public var isARepeat: Bool = false
    public var deltaX: CGFloat = 0
    public var deltaY: CGFloat = 0
    public var scrollingDeltaX: CGFloat = 0
    public var scrollingDeltaY: CGFloat = 0
    public var hasPreciseScrollingDeltas: Bool = false
    public var pressure: Float = 0
    public var eventNumber: Int = 0

    public init(type: EventType, location: CGPoint = .zero, modifierFlags: ModifierFlags = [], timestamp: Double = 0,
                windowNumber: Int = 0, characters: String = "", charactersIgnoringModifiers: String = "",
                isARepeat: Bool = false, keyCode: UInt16 = 0, clickCount: Int = 1, buttonNumber: Int = 0) {
        self.type = type; self.location = location; self.modifierFlags = modifierFlags
        self.timestamp = timestamp; self.windowNumber = windowNumber
        self.characters = characters
        self.charactersIgnoringModifiers = charactersIgnoringModifiers.isEmpty ? characters : charactersIgnoringModifiers
        self.isARepeat = isARepeat; self.keyCode = keyCode; self.clickCount = clickCount
        self.buttonNumber = buttonNumber
        super.init()
        self.typeName = NSEvent._name(for: type)
    }
    /// Legacy string-typed initializer used by earlier tests.
    public init(type: String, location: CGPoint = .zero) {
        self.typeName = type
        self.location = location
        super.init()
        self.type = NSEvent._type(for: type)
    }
    public static func _name(for t: EventType) -> String {
        switch t {
        case .leftMouseDown: return "leftMouseDown"
        case .leftMouseUp: return "leftMouseUp"
        case .rightMouseDown: return "rightMouseDown"
        case .rightMouseUp: return "rightMouseUp"
        case .mouseMoved: return "mouseMoved"
        case .leftMouseDragged: return "leftMouseDragged"
        case .rightMouseDragged: return "rightMouseDragged"
        case .mouseEntered: return "mouseEntered"
        case .mouseExited: return "mouseExited"
        case .keyDown: return "keyDown"
        case .keyUp: return "keyUp"
        case .flagsChanged: return "flagsChanged"
        case .scrollWheel: return "scrollWheel"
        case .otherMouseDown: return "otherMouseDown"
        case .otherMouseUp: return "otherMouseUp"
        case .otherMouseDragged: return "otherMouseDragged"
        default: return "other"
        }
    }
    public static func _type(for s: String) -> EventType {
        switch s {
        case "leftMouseDown": return .leftMouseDown
        case "leftMouseUp": return .leftMouseUp
        case "rightMouseDown": return .rightMouseDown
        case "rightMouseUp": return .rightMouseUp
        case "mouseMoved": return .mouseMoved
        case "leftMouseDragged": return .leftMouseDragged
        case "keyDown": return .keyDown
        case "keyUp": return .keyUp
        case "flagsChanged": return .flagsChanged
        case "scrollWheel": return .scrollWheel
        default: return .applicationDefined
        }
    }

    public class func mouseEvent(with type: EventType, location: CGPoint, modifierFlags flags: ModifierFlags,
                                 timestamp time: Double, windowNumber wNum: Int, context: Any?, eventNumber eNum: Int,
                                 clickCount cNum: Int, pressure: Float) -> NSEvent? {
        let e = NSEvent(type: type, location: location, modifierFlags: flags, timestamp: time,
                        windowNumber: wNum, clickCount: cNum, buttonNumber: type == .rightMouseDown || type == .rightMouseUp ? 1 : 0)
        e.eventNumber = eNum; e.pressure = pressure
        return e
    }
    public class func keyEvent(with type: EventType, location: CGPoint, modifierFlags flags: ModifierFlags,
                               timestamp time: Double, windowNumber wNum: Int, context: Any?, characters: String,
                               charactersIgnoringModifiers: String, isARepeat: Bool, keyCode: UInt16) -> NSEvent? {
        let e = NSEvent(type: type, location: location, modifierFlags: flags, timestamp: time, windowNumber: wNum,
                        characters: characters, charactersIgnoringModifiers: charactersIgnoringModifiers,
                        isARepeat: isARepeat, keyCode: keyCode)
        return e
    }
    public class func otherEvent(with type: EventType, location: CGPoint, modifierFlags flags: ModifierFlags,
                                 timestamp time: Double, windowNumber wNum: Int, context: Any?, subtype: Int16,
                                 data1: Int, data2: Int) -> NSEvent? {
        return NSEvent(type: type, location: location, modifierFlags: flags, timestamp: time, windowNumber: wNum)
    }
    public func typeString() -> String { return typeName }
    public func locationInWindow() -> CGPoint { return location }
    public func keyCodeValue() -> UInt16 { return keyCode }
    public func charactersString() -> String { return characters ?? "" }
    public func modifierFlagsValue() -> Int { return Int(modifierFlags.rawValue) }
    public func windowObject() -> NSWindow? { return windowRef ?? window }
    public func hasCommandModifier() -> Bool { return modifierFlags.contains(.command) }
    public func hasShiftModifier() -> Bool { return modifierFlags.contains(.shift) }
}

public typealias NSEventType = NSEvent.EventType
public typealias NSEventModifierFlags = NSEvent.ModifierFlags

// =====================================================================
// NSResponder
// =====================================================================

@objc(NSResponder)
open class NSResponder: NSObject {
    public var nextResponder: NSResponder? = nil
    open var acceptsFirstResponder: Bool { return false }
    public var isFirstResponder: Bool { return false }
    public override init() { super.init() }
    public init?(coder: NSCoder) { super.init() }

    open func becomeFirstResponder() -> Bool { return acceptsFirstResponder }
    open func resignFirstResponder() -> Bool { return true }
    open func mouseDown(with event: NSEvent) { nextResponder?.mouseDown(with: event) }
    open func mouseUp(with event: NSEvent) { nextResponder?.mouseUp(with: event) }
    open func mouseDragged(with event: NSEvent) { nextResponder?.mouseDragged(with: event) }
    open func rightMouseDown(with event: NSEvent) { nextResponder?.rightMouseDown(with: event) }
    open func rightMouseUp(with event: NSEvent) { nextResponder?.rightMouseUp(with: event) }
    open func mouseMoved(with event: NSEvent) { nextResponder?.mouseMoved(with: event) }
    open func mouseEntered(with event: NSEvent) { nextResponder?.mouseEntered(with: event) }
    open func mouseExited(with event: NSEvent) { nextResponder?.mouseExited(with: event) }
    open func scrollWheel(with event: NSEvent) { nextResponder?.scrollWheel(with: event) }
    open func keyDown(with event: NSEvent) {
        if nextResponder != nil { nextResponder?.keyDown(with: event) } else { NSApplication.sharedApplication().beep() }
    }
    open func keyUp(with event: NSEvent) { nextResponder?.keyUp(with: event) }
    open func rightMouseDragged(with event: NSEvent) { nextResponder?.rightMouseDragged(with: event) }
    open func otherMouseDown(with event: NSEvent) { nextResponder?.otherMouseDown(with: event) }
    open func otherMouseDragged(with event: NSEvent) { nextResponder?.otherMouseDragged(with: event) }
    open func otherMouseUp(with event: NSEvent) { nextResponder?.otherMouseUp(with: event) }
    open func cursorUpdate(with event: NSEvent) {}
    open func magnify(with event: NSEvent) {}
    open func rotate(with event: NSEvent) {}
    open func touchesBegan(with event: NSEvent) {}
    open func touchesMoved(with event: NSEvent) {}
    open func touchesEnded(with event: NSEvent) {}
    open func touchesCancelled(with event: NSEvent) {}
    open func makeTouchBar() -> NSTouchBar? { return nil }
    open func validRequestor(forSendType sendType: NSPasteboard.PasteboardType?, returnType: NSPasteboard.PasteboardType?) -> Any? { return nil }
    open func didChangeValue(forKey key: String) {}
    open func flagsChanged(with event: NSEvent) { nextResponder?.flagsChanged(with: event) }
    open func insertText(_ string: Any) {}
    open func doCommand(by selector: Selector) {}
    open func interpretKeyEvents(_ eventArray: [NSEvent]) {
        for e in eventArray {
            if e.type == .keyDown, let ch = e.characters, !ch.isEmpty {
                insertText(ch)
            }
        }
    }
    open func cancelOperation(_ sender: Any?) { nextResponder?.cancelOperation(sender) }
    open func tryToPerform(_ action: String, with object: Any?) -> Bool {
        if _responds(self, action) {
            _ = _sendSelector(self, action, object as AnyObject?)
            return true
        }
        return nextResponder?.tryToPerform(action, with: object) ?? false
    }
    open func performKeyEquivalent(with event: NSEvent) -> Bool {
        return false
    }
    open func noResponder(for event: NSEvent) {}
}

func _nsNote(_ name: String, _ object: AnyObject?) -> NSNotification {
    return NSNotification(name: NSString(utf8String: name), object: object as? NSObject, userInfo: nil)
}

// =====================================================================
// Input pump: Linux evdev /dev/input/event0 (keyboard) & event1 (mouse)
// =====================================================================

@_silgen_name("dw_input_open")
func _dwInputOpen(_ isMouse: Int32) -> Int32
@_silgen_name("dw_input_read")
func _dwInputRead(_ fd: Int32, _ buf: UnsafeMutablePointer<UInt8>?, _ len: Int) -> Int
@_silgen_name("dw_input_close")
func _dwInputClose(_ fd: Int32) -> Int32

/// Translates Linux evdev input_event records into NSEvents and posts them to
/// the application. Headless-friendly: the device fds can be regular files.
public final class _DWInputPump {
    public let keyFD: Int32
    public let mouseFD: Int32
    public var mousePosition: CGPoint
    public var screenSize: CGSize
    public var keyMap: [UInt16: (String, String)] = _dwDefaultKeyMap()
    private var pendingMouseButtons: UInt32 = 0
    private var lastMouseButtons: UInt32 = 0
    private var lastMouseTime: Double = 0

    public init(keyFD: Int32 = -1, mouseFD: Int32 = -1, mousePosition: CGPoint = CGPoint(x: 40, y: 40),
                screenSize: CGSize = CGSize(width: 1024, height: 768)) {
        self.keyFD = keyFD
        self.mouseFD = mouseFD
        self.mousePosition = mousePosition
        self.screenSize = screenSize
    }

    public class func openDefault(mousePosition: CGPoint = CGPoint(x: 40, y: 40)) -> _DWInputPump {
        let k = _dwInputOpen(0)
        let m = _dwInputOpen(1)
        return _DWInputPump(keyFD: k, mouseFD: m, mousePosition: mousePosition)
    }

    deinit {
        if keyFD >= 0 { _ = _dwInputClose(keyFD) }
        if mouseFD >= 0 { _ = _dwInputClose(mouseFD) }
    }

    private func readRecords(_ fd: Int32) -> [(type: UInt16, code: UInt16, value: Int32)] {
        if fd < 0 { return [] }
        var buf = [UInt8](repeating: 0, count: 24 * 64)
        let n = buf.withUnsafeMutableBytes { raw in
            _dwInputRead(fd, raw.bindMemory(to: UInt8.self).baseAddress, raw.count)
        }
        if n <= 0 { return [] }
        var out: [(UInt16, UInt16, Int32)] = []
        var off = 0
        while off + 24 <= n {
            let ty = UInt16(buf[off + 16]) | (UInt16(buf[off + 17]) << 8)
            let code = UInt16(buf[off + 18]) | (UInt16(buf[off + 19]) << 8)
            let v = Int32(bitPattern: UInt32(buf[off + 20]) | (UInt32(buf[off + 21]) << 8) | (UInt32(buf[off + 22]) << 16) | (UInt32(buf[off + 23]) << 24))
            out.append((ty, code, v))
            off += 24
        }
        return out
    }

    /// Read all pending evdev events and post translated NSEvents to `app`.
    @discardableResult
    public func pump(into app: NSApplication, window: NSWindow? = nil) -> Int {
        var count = 0
        let winNum = window?.windowNumber ?? app.keyWindow?.windowNumber ?? 0
        // ---- keyboard ----
        for r in readRecords(keyFD) {
            if r.type == 1 { // EV_KEY
                let mapped = keyMap[r.code] ?? ("", "")
                if r.value == 1 {
                    app.postEvent(NSEvent(type: .keyDown, location: .zero, windowNumber: winNum, characters: mapped.0, charactersIgnoringModifiers: mapped.1, keyCode: r.code))
                    count += 1
                } else if r.value == 0 {
                    app.postEvent(NSEvent(type: .keyUp, location: .zero, windowNumber: winNum, characters: mapped.0, charactersIgnoringModifiers: mapped.1, keyCode: r.code))
                    count += 1
                }
            }
        }
        // ---- mouse ----
        for r in readRecords(mouseFD) {
            if r.type == 2 { // EV_REL
                if r.code == 0 { mousePosition.x += CGFloat(r.value) } else if r.code == 1 { mousePosition.y += CGFloat(r.value) }
                let p = _clampedMouse()
                app.postEvent(NSEvent(type: .mouseMoved, location: p, windowNumber: winNum))
                count += 1
            } else if r.type == 3 { // EV_ABS
                if r.code == 0 { mousePosition.x = CGFloat(r.value) } else if r.code == 1 { mousePosition.y = CGFloat(r.value) }
                let p = _clampedMouse()
                app.postEvent(NSEvent(type: .mouseMoved, location: p, windowNumber: winNum))
                count += 1
            } else if r.type == 1 { // EV_KEY (buttons)
                let p = _clampedMouse()
                let isLeft = r.code == 0x110
                let isRight = r.code == 0x111
                if isLeft || isRight {
                    if r.value == 1 {
                        let e = NSEvent(type: isLeft ? .leftMouseDown : .rightMouseDown, location: p, windowNumber: winNum, clickCount: 1)
                        app.postEvent(e)
                    } else if r.value == 0 {
                        let e = NSEvent(type: isLeft ? .leftMouseUp : .rightMouseUp, location: p, windowNumber: winNum, clickCount: 1)
                        app.postEvent(e)
                    }
                    count += 1
                }
            }
        }
        return count
    }

    private func _clampedMouse() -> CGPoint {
        return CGPoint(x: max(0, min(screenSize.width - 1, mousePosition.x)),
                       y: max(0, min(screenSize.height - 1, mousePosition.y)))
    }
}

private func _dwDefaultKeyMap() -> [UInt16: (String, String)] {
    // Linux evdev key codes (include/uapi/linux/input-event-codes.h)
    var m: [UInt16: (String, String)] = [:]
    let letters: [(UInt16, String)] = [
        (30, "a"), (48, "b"), (46, "c"), (32, "d"), (18, "e"), (33, "f"), (34, "g"),
        (35, "h"), (23, "i"), (36, "j"), (37, "k"), (38, "l"), (50, "m"), (49, "n"),
        (24, "o"), (25, "p"), (16, "q"), (19, "r"), (31, "s"), (20, "t"), (22, "u"),
        (47, "v"), (17, "w"), (45, "x"), (21, "y"), (44, "z"),
        (2, "1"), (3, "2"), (4, "3"), (5, "4"), (6, "5"), (7, "6"), (8, "7"), (9, "8"),
        (10, "9"), (11, "0"), (57, " "), (28, "\r"), (14, "\u{7f}"), (1, "\u{1b}"),
    ]
    for (code, ch) in letters { m[code] = (ch, ch) }
    return m
}

// =====================================================================
// NSApplication
// =====================================================================

public protocol NSApplicationDelegate: AnyObject {
    func applicationWillFinishLaunching(_ notification: NSNotification)
    func applicationDidFinishLaunching(_ notification: NSNotification)
    func applicationWillTerminate(_ notification: NSNotification)
    func applicationDidBecomeActive(_ notification: NSNotification)
    func applicationDidResignActive(_ notification: NSNotification)
    func applicationShouldTerminate(_ sender: NSApplication) -> Int
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool
    func applicationWillHide(_ notification: NSNotification)
    func applicationDidHide(_ notification: NSNotification)
}
public extension NSApplicationDelegate {
    func applicationWillFinishLaunching(_ notification: NSNotification) {}
    func applicationDidFinishLaunching(_ notification: NSNotification) {}
    func applicationWillTerminate(_ notification: NSNotification) {}
    func applicationDidBecomeActive(_ notification: NSNotification) {}
    func applicationDidResignActive(_ notification: NSNotification) {}
    func applicationShouldTerminate(_ sender: NSApplication) -> Int { return 1 }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { return false }
    func applicationWillHide(_ notification: NSNotification) {}
    func applicationDidHide(_ notification: NSNotification) {}
}

@objc(NSApplication)
open class NSApplication: NSResponder {
    private static var _shared: NSApplication? = nil
    public var delegate: (any NSApplicationDelegate)? = nil
    public var windows: [NSWindow] = []
    public var mainWindow: NSWindow? = nil
    public var keyWindow: NSWindow? = nil
    public var isRunning: Bool = false
    private var _activationPolicy: Int = 0 // 0 regular, 1 accessory, 2 prohibited
    public var events: [String] = []
    public var appName: String = "App"
    public var eventQueue: [NSEvent] = []
    public var stopWhenQueueEmpty: Bool = true
    public var beepCount: Int = 0
    public var sentActions: [String] = []
    public var inputPump: _DWInputPump? = nil
    public var eventHandler: ((NSEvent) -> Void)? = nil
    public var runIterations: Int = 0
    public var maxRunIterations: Int = 0

    public class func sharedApplication() -> NSApplication {
        if let s = _shared { return s }
        let s = NSApplication()
        _shared = s
        return s
    }
    public func activationPolicy() -> NSApplication.ActivationPolicy { switch _activationPolicy { case 1: return .accessory; case 2: return .prohibited; default: return .regular } }
    public func setActivationPolicy(_ p: Int) -> Int32 { _activationPolicy = p; return 1 }
    public func activateIgnoringOtherApps(_ flag: Int32) { _ = flag }
    public func finishLaunching() {
        if let dd = delegate as? NSApplicationDelegate {
            dd.applicationWillFinishLaunching(_nsNote("NSApplicationWillFinishLaunchingNotification", self))
            dd.applicationDidFinishLaunching(_nsNote("NSApplicationDidFinishLaunchingNotification", self))
        } else if let d = (delegate ?? _dwAppDelegateObject) {
            // ObjC delegate selectors take the NSNotification (not the app).
            _ = _safeSendSelector(d, "applicationWillFinishLaunching:", _nsNote("NSApplicationWillFinishLaunchingNotification", self))
            _ = _safeSendSelector(d, "applicationDidFinishLaunching:", _nsNote("NSApplicationDidFinishLaunchingNotification", self))
        }
    }
    /// Headless run loop: finishes launching, then drains the event queue
    /// (posting more events from delegates / handlers is supported). When
    /// `stopWhenQueueEmpty` is true the loop returns once the queue is empty.
    open func run() {
        isRunning = true
        _wsRegister()
        finishLaunching()
        if let d = (delegate ?? _dwAppDelegateObject) {
            if let dd = d as? NSApplicationDelegate {
                dd.applicationDidBecomeActive(_nsNote("NSApplicationDidBecomeActiveNotification", self))
            } else {
                _ = _safeSendSelector(d, "applicationDidBecomeActive:", _nsNote("NSApplicationDidBecomeActiveNotification", self))
            }
        }
        while isRunning {
            if let p = inputPump { _ = p.pump(into: self) }
            _ = _wsPumpEvents()
            guard let e = nextEventMatchingMask(Int.max, until: nil, inMode: nil, dequeue: 1) else {
                if stopWhenQueueEmpty { break }
                break
            }
            runIterations += 1
            if let h = eventHandler { h(e) }
            sendEvent(e)
            if maxRunIterations > 0 && runIterations >= maxRunIterations { break }
        }
        isRunning = false
    }
    /// Pump pending input-device events and dispatch them once.
    @discardableResult
    open func pumpAndDispatch(window: NSWindow? = nil) -> Int {
        var n = 0
        n += _wsPumpEvents()
        if let p = inputPump { n += p.pump(into: self, window: window) }
        while let e = nextEventMatchingMask(Int.max, until: nil, inMode: nil, dequeue: 1) {
            runIterations += 1
            if let h = eventHandler { h(e) }
            sendEvent(e)
        }
        return n
    }
    public func stop() { isRunning = false }
    open func terminate(_ sender: AnyObject?) {
        if let d = delegate, let dd = d as? NSApplicationDelegate {
            if dd.applicationShouldTerminate(self) == 0 { return }
        }
        if let dd = delegate as? NSApplicationDelegate {
            dd.applicationWillTerminate(_nsNote("NSApplicationWillTerminateNotification", self))
        } else if let d = delegate {
            _ = _safeSendSelector(d, "applicationWillTerminate:", _nsNote("NSApplicationWillTerminateNotification", self))
        }
        isRunning = false
        _ = _wsAppTerminate(_wsGetpid())
    }
    public func nextEventMatchingMask(_ mask: Int, until date: NSDate?, inMode mode: String?, dequeue deq: Int32) -> NSEvent? {
        if eventQueue.isEmpty { return nil }
        if deq != 0 { return eventQueue.removeFirst() }
        return eventQueue.first
    }
    open func postEvent(_ e: NSEvent) {
        events.append(e.typeName)
        eventQueue.append(e)
    }
    open func sendEvent(_ e: NSEvent) {
        events.append(e.typeName)
        switch e.type {
        case .leftMouseDown, .leftMouseUp, .rightMouseDown, .rightMouseUp, .leftMouseDragged, .rightMouseDragged, .mouseMoved:
            if let w = windowForEvent(e) {
                w.sendEvent(e)
            } else if let w = keyWindow {
                w.sendEvent(e)
            }
        case .keyDown, .keyUp, .flagsChanged:
            if let w = windowForEvent(e) ?? keyWindow {
                w.sendEvent(e)
            }
        case .scrollWheel:
            if let w = windowForEvent(e) ?? keyWindow { w.sendEvent(e) }
        default:
            break
        }
    }
    private func windowForEvent(_ e: NSEvent) -> NSWindow? {
        if let w = e.windowRef { return w }
        if e.windowNumber != 0 { for w in windows where w.windowNumber == e.windowNumber { return w } }
        return nil
    }
    open func beep() { beepCount += 1 }
    open func setMainMenu(_ menu: NSMenu) { mainMenu = menu }
    public var mainMenu: NSMenu? = nil

    /// Sends `action` to `target` (or through the responder chain when nil).
    @discardableResult
    open func sendAction(_ action: String?, to target: AnyObject?, from sender: AnyObject?) -> Bool {
        guard let action, !action.isEmpty else { return false }
        sentActions.append(action)
        if let t = target {
            if _responds(t, action) {
                _ = _sendSelector(t, action, sender)
                return true
            }
            return false
        }
        var r: NSResponder? = keyWindow?.firstResponder ?? keyWindow?.contentView
        while let cur = r {
            if _responds(cur, action) {
                _ = _sendSelector(cur, action, sender)
                return true
            }
            r = cur.nextResponder
        }
        if let w = keyWindow, _responds(w, action) {
            _ = _sendSelector(w, action, sender)
            return true
        }
        if _responds(self, action) {
            _ = _sendSelector(self, action, sender)
            return true
        }
        if let d = delegate, _responds(d, action) {
            _ = _sendSelector(d, action, sender)
            return true
        }
        return false
    }
    open func performKeyEquivalent(_ event: NSEvent) -> Bool {
        if let m = mainMenu, m.performKeyEquivalent(event) { return true }
        if let w = keyWindow, w.performKeyEquivalent(with: event) { return true }
        return false
    }
    open func orderFrontStandardAboutPanel(_ sender: AnyObject?) {}
    open func hide(_ sender: AnyObject?) {}
    open func unhide(_ sender: AnyObject?) {}
}

// =====================================================================
// Auto Layout subset
// =====================================================================

public class NSLayoutAnchor<AnchorType: AnyObject>: NSObject {
    public weak var view: NSView?
    public let attribute: NSLayoutConstraint.Attribute
    public init(view: NSView?, attribute: NSLayoutConstraint.Attribute) {
        self.view = view; self.attribute = attribute
        super.init()
    }
    public func constraint(equalTo anchor: NSLayoutAnchor<AnchorType>) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .equal, toItem: anchor.view, attribute: anchor.attribute, multiplier: 1, constant: 0)
    }
    public func constraint(equalTo anchor: NSLayoutAnchor<AnchorType>, constant c: CGFloat) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .equal, toItem: anchor.view, attribute: anchor.attribute, multiplier: 1, constant: c)
    }
    public func constraint(greaterThanOrEqualTo anchor: NSLayoutAnchor<AnchorType>) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .greaterThanOrEqual, toItem: anchor.view, attribute: anchor.attribute, multiplier: 1, constant: 0)
    }
    public func constraint(greaterThanOrEqualTo anchor: NSLayoutAnchor<AnchorType>, constant c: CGFloat) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .greaterThanOrEqual, toItem: anchor.view, attribute: anchor.attribute, multiplier: 1, constant: c)
    }
    public func constraint(lessThanOrEqualTo anchor: NSLayoutAnchor<AnchorType>) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .lessThanOrEqual, toItem: anchor.view, attribute: anchor.attribute, multiplier: 1, constant: 0)
    }
    public func constraint(lessThanOrEqualTo anchor: NSLayoutAnchor<AnchorType>, constant c: CGFloat) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .lessThanOrEqual, toItem: anchor.view, attribute: anchor.attribute, multiplier: 1, constant: c)
    }
}
public class NSLayoutDimension: NSLayoutAnchor<NSLayoutDimension> {
    public func constraint(equalToConstant c: CGFloat) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .equal, toItem: nil, attribute: .notAnAttribute, multiplier: 1, constant: c)
    }
    public func constraint(greaterThanOrEqualToConstant c: CGFloat) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .greaterThanOrEqual, toItem: nil, attribute: .notAnAttribute, multiplier: 1, constant: c)
    }
    public func constraint(lessThanOrEqualToConstant c: CGFloat) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .lessThanOrEqual, toItem: nil, attribute: .notAnAttribute, multiplier: 1, constant: c)
    }
    public func constraint(equalTo anchor: NSLayoutDimension, multiplier m: CGFloat, constant c: CGFloat = 0) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .equal, toItem: anchor.view, attribute: anchor.attribute, multiplier: m, constant: c)
    }
}

@objc(NSLayoutConstraint)
open class NSLayoutConstraint: NSObject {
    public enum Attribute: Int {
        case left = 1, right, top, bottom, leading, trailing, width, height
        case centerX, centerY, lastBaseline, firstBaseline, notAnAttribute = 0
    }
    public enum Relation: Int { case lessThanOrEqual = -1, equal = 0, greaterThanOrEqual = 1 }
    public struct Priority: RawRepresentable, Comparable, Hashable, Sendable {
        public var rawValue: Float
        public init(rawValue: Float) { self.rawValue = rawValue }
        public init(_ rawValue: Float) { self.rawValue = rawValue }
        public static let required = Priority(1000)
        public static let defaultHigh = Priority(750)
        public static let defaultLow = Priority(250)
        public static let dragThatCanResizeWindow = Priority(500)
        public static let dragThatCannotResizeWindow = Priority(490)
        public static let fittingSizeCompression = Priority(50)
        public static let windowSizeStayPut = Priority(500)
        public func hash(into hasher: inout Hasher) { hasher.combine(rawValue) }
        public var hashValue: Int { return rawValue.hashValue }
        public static func == (a: Priority, b: Priority) -> Bool { return a.rawValue == b.rawValue }
        public static func < (lhs: Priority, rhs: Priority) -> Bool { return lhs.rawValue < rhs.rawValue }
        public static func <= (lhs: Priority, rhs: Priority) -> Bool { return lhs.rawValue <= rhs.rawValue }
        public static func > (lhs: Priority, rhs: Priority) -> Bool { return lhs.rawValue > rhs.rawValue }
        public static func >= (lhs: Priority, rhs: Priority) -> Bool { return lhs.rawValue >= rhs.rawValue }
        public static func != (lhs: Priority, rhs: Priority) -> Bool { return lhs.rawValue != rhs.rawValue }
        public static func + (lhs: Priority.RawValue, rhs: Priority) -> Priority { return Priority(lhs + rhs.rawValue) }
        public static func += (lhs: inout Priority, rhs: Priority.RawValue) { lhs.rawValue += rhs }
        public static func - (lhs: Priority, rhs: Priority) -> Priority.RawValue { return lhs.rawValue - rhs.rawValue }
        public static func -= (lhs: inout Priority, rhs: Priority.RawValue) { lhs.rawValue -= rhs }
        public static func ... (minimum: Priority, maximum: Priority) -> ClosedRange<Priority> { return ClosedRange(uncheckedBounds: (minimum, maximum)) }
        public static func ..< (minimum: Priority, maximum: Priority) -> Range<Priority> { return Range(uncheckedBounds: (minimum, maximum)) }
    }
    public weak var firstItem: AnyObject?
    public var firstAttribute: Attribute
    public var relation: Relation
    public weak var secondItem: AnyObject?
    public var secondAttribute: Attribute
    public var multiplier: CGFloat
    public var constant: CGFloat
    public var priority: NSLayoutConstraint.Priority = .required
    public var identifier: String = ""
    public var isActive: Bool = false
    public var shouldBeArchived: Bool = false

    public init(item: Any, attribute: Attribute, relatedBy: Relation, toItem: Any?, attribute secondAttribute: Attribute, multiplier: CGFloat, constant: CGFloat) {
        self.firstItem = item as AnyObject
        self.firstAttribute = attribute
        self.relation = relatedBy
        self.secondItem = toItem as AnyObject?
        self.secondAttribute = secondAttribute
        self.multiplier = multiplier
        self.constant = constant
        super.init()
    }
    public convenience init(item: Any, attribute: Attribute, relatedBy: Relation, toItem: Any?, attribute secondAttribute: Attribute, multiplier: CGFloat, constant: CGFloat, priority: NSLayoutConstraint.Priority) {
        self.init(item: item, attribute: attribute, relatedBy: relatedBy, toItem: toItem, attribute: secondAttribute, multiplier: multiplier, constant: constant)
        self.priority = priority
    }
    public convenience init(item: Any, attribute: Attribute, relatedBy: Relation, toItem: Any?, attribute secondAttribute: Attribute, multiplier: CGFloat, constant: CGFloat, priority: Float) {
        self.init(item: item, attribute: attribute, relatedBy: relatedBy, toItem: toItem, attribute: secondAttribute, multiplier: multiplier, constant: constant)
        self.priority = NSLayoutConstraint.Priority(priority)
    }
    public static var _activeConstraints: [NSLayoutConstraint] = []
    public class func activate(_ constraints: [NSLayoutConstraint]) {
        for c in constraints {
            c.isActive = true
            if !_activeConstraints.contains(where: { $0 === c }) { _activeConstraints.append(c) }
        }
    }
    public class func deactivate(_ constraints: [NSLayoutConstraint]) {
        for c in constraints {
            c.isActive = false
            _activeConstraints.removeAll { $0 === c }
        }
    }
    public var isActiveValue: Bool { return isActive }
    public var descriptionText: String {
        return "<NSLayoutConstraint \(identifier) attr=\(firstAttribute.rawValue) rel=\(relation.rawValue) mult=\(multiplier) c=\(constant) active=\(isActive)>"
    }
}

// =====================================================================
// NSView
// =====================================================================

@objc(NSView)
open class NSView: NSResponder {
    public var frame: CGRect = .zero
    public var bounds: CGRect { return CGRect(origin: .zero, size: frame.size) }
    public var subviews: [NSView] = []
    public var superview: NSView? = nil
    public weak var window: NSWindow? = nil
    public var isHidden: Bool = false
    public var wantsLayer: Bool = false
    public var layer: CALayer? = nil
    public var tag: Int = 0
    public var alphaValue: CGFloat = 1
    public var backgroundColor: NSColor? = nil
    open var isFlipped: Bool { get { return false } set {} }
    public var toolTip: String? = nil
    open var identifier: NSUserInterfaceItemIdentifier? = nil
    open var clipsToBounds: Bool = false
    open var needsPanelToBecomeKey: Bool { return false }
    open var userInterfaceLayoutDirection: NSUserInterfaceLayoutDirection = .leftToRight
    open var layerContentsRedrawPolicy: NSView.LayerContentsRedrawPolicy = .duringViewResize
    open var firstBaselineOffsetFromTop: CGFloat { return 0 }
    open var lastBaselineOffsetFromBottom: CGFloat { return 0 }
    open class var requiresConstraintBasedLayout: Bool { return false }
    public var needsDisplay: Bool = false
    public var needsLayout: Bool = false
    public var translatesAutoresizingMaskIntoConstraints: Bool = true
    public var autoresizingMask: Int = 0
    public var constraints: [NSLayoutConstraint] = []
    public var contentHuggingPriority: Float = 250
    public var contentCompressionResistancePriority: Float = 750

    public override init() { super.init() }
    public init(frame: CGRect) {
        self.frame = frame
        super.init()
    }
    open override var nextResponder: NSResponder? {
        get { return superview ?? window }
        set { }
    }
    open override var acceptsFirstResponder: Bool { return false }
    open func accessibilityRole() -> NSAccessibility.Role? { return _p18RoleRaw().map { NSAccessibility.Role(rawValue: $0) } }
    open func accessibilitySubrole() -> NSAccessibility.Subrole? { return nil }
    open func accessibilityHitTest(_ point: NSPoint) -> Any? { return nil }
    open func isAccessibilityElement() -> Bool { return true }
    open func accessibilityChildren() -> [Any]? { return nil }
    open func accessibilityChildrenInNavigationOrder() -> [any NSAccessibilityElementProtocol]? { return nil }
    open var accessibilityFocusedUIElement: Any? { return nil }
    open override func performKeyEquivalent(with event: NSEvent) -> Bool {
        if let s = superview, s.performKeyEquivalent(with: event) { return true }
        return false
    }

    public func addSubview(_ v: NSView) {
        v.removeFromSuperview()
        v.superview = self
        v.window = window
        subviews.append(v)
        propagateWindow(window)
        setNeedsLayout(1)
    }
    public func addSubview(_ v: NSView, positioned place: Int) {
        addSubview(v)
    }
    public func removeFromSuperview() {
        if let s = superview { s.subviews.removeAll { $0 === self } }
        superview = nil
        window = nil
    }
    private func propagateWindow(_ w: NSWindow?) {
        window = w
        for v in subviews { v.propagateWindow(w) }
    }
    public func setFrame(_ r: CGRect) { frame = r; needsLayout = true }
    public func frameValue() -> CGRect { return frame }
    @objc(setFrameOrigin:) public func setFrameOrigin(_ p: CGPoint) { frame.origin = p }
    open func setFrameSize(_ s: NSSize) { frame.size = s }
    public func setHidden(_ h: Int32) { isHidden = h != 0 }
    public func isHiddenValue() -> Int32 { return isHidden ? 1 : 0 }
    public func setWantsLayer(_ w: Int32) {
        wantsLayer = w != 0
        if wantsLayer && layer == nil { layer = CALayer() }
    }
    public func setNeedsDisplay(_ flag: Int32) { needsDisplay = flag != 0 }
    public func setAlphaValue(_ a: CGFloat) { alphaValue = a }
    public func setBackgroundColor(_ c: NSColor?) { backgroundColor = c }
    public func setToolTip(_ t: String?) { toolTip = t }
    public func setTag(_ t: Int) { tag = t }
    public func layerValue() -> CALayer? { return layer }
    public func subviewsArray() -> NSArray {
        let a = NSArray()
        for v in subviews { a.addObject(v) }
        return a
    }
    public func convertPoint(_ p: CGPoint, from: NSView?) -> CGPoint {
        guard let from else { return p }
        return CGPoint(x: p.x + from.frame.origin.x - frame.origin.x, y: p.y + from.frame.origin.y - frame.origin.y)
    }
    public func convertPoint(_ p: CGPoint, to: NSView?) -> CGPoint {
        guard let to else { return p }
        return CGPoint(x: p.x + frame.origin.x - to.frame.origin.x, y: p.y + frame.origin.y - to.frame.origin.y)
    }
    /// AppKit semantics: `p` is in the receiver's superview coordinates.
    open func hitTest(_ p: NSPoint) -> NSView? {
        if isHidden { return nil }
        let local = CGPoint(x: p.x - frame.origin.x, y: p.y - frame.origin.y)
        let b = CGRect(origin: .zero, size: frame.size)
        if !b.contains(local) { return nil }
        for v in subviews.reversed() {
            if let h = v.hitTest(local) { return h }
        }
        return self
    }
    /// Point is in window coordinates.
    public func hitTestWindowPoint(_ p: CGPoint) -> NSView? {
        if let s = superview { return s.hitTestWindowPoint(p) }
        return hitTest(p)
    }

    // ---- drawing ----
    open func draw(_ dirtyRect: CGRect) {
        drawRect(dirtyRect)
    }
    open func drawRect(_ dirty: CGRect) {
        _ = dirty
    }
    open func display() {}
    open func viewDidMoveToWindow() {}
    open func viewWillDraw() {}
    open func viewWillMove(toWindow newWindow: NSWindow?) {}
    open func viewDidChangeBackingProperties() {}
    open func viewDidChangeEffectiveAppearance() {}
    open func didAddSubview(_ subview: NSView) {}
    open func willRemoveSubview(_ subview: NSView) {}
    open func prepareForReuse() {}
    open func updateConstraints() {}
    open func acceptsFirstMouse(for event: NSEvent?) -> Bool { return false }
    open func shouldDelayWindowOrdering(for event: NSEvent) -> Bool { return false }
    open func menu(for event: NSEvent) -> NSMenu? { return nil }

    /// Headless render of this view hierarchy into a CGContext.
    open func renderInto(_ ctx: CGContext, origin: CGPoint = .zero) {
        if isHidden { return }
        ctx.saveGState()
        ctx.translateBy(x: origin.x + frame.origin.x, y: origin.y + frame.origin.y)
        if let bg = backgroundColor {
            ctx.setFillColor(bg.cgColorValue)
            ctx.fill(CGRect(origin: .zero, size: bounds.size))
        }
        let prev = NSGraphicsContext.current()
        NSGraphicsContext.setCurrent(NSGraphicsContext(cg: ctx))
        draw(bounds)
        NSGraphicsContext.setCurrent(prev)
        for v in subviews { v.renderInto(ctx, origin: .zero) }
        ctx.restoreGState()
    }

    // ---- layout ----
    open var intrinsicContentSize: NSSize { return NSSize(width: -1, height: -1) }
    open func invalidateIntrinsicContentSize() { needsLayout = true }
    open func setContentHuggingPriority(_ p: Float, for axis: Int) { contentHuggingPriority = p }
    open func setContentCompressionResistancePriority(_ p: Float, for axis: Int) { contentCompressionResistancePriority = p }
    public func setNeedsLayout(_ flag: Int32) { needsLayout = flag != 0 }
    open func layout() {}
    open func layoutSubtreeIfNeeded() {
        _p18SolveLayout()
        layout()
        for v in subviews { v.layoutSubtreeIfNeeded() }
        needsLayout = false
    }
    public func addConstraint(_ c: NSLayoutConstraint) {
        constraints.append(c); c.isActive = true
        if !NSLayoutConstraint._activeConstraints.contains(where: { $0 === c }) { NSLayoutConstraint._activeConstraints.append(c) }
    }
    public func addConstraints(_ cs: [NSLayoutConstraint]) {
        for c in cs { addConstraint(c) }
    }
    public func removeConstraint(_ c: NSLayoutConstraint) {
        constraints.removeAll { $0 === c }; c.isActive = false
    }
    public func removeConstraints(_ cs: [NSLayoutConstraint]) {
        for c in cs { removeConstraint(c) }
    }
    public var fittingSize: CGSize { return frame.size }

    // ---- anchors ----
    public var leadingAnchor: NSLayoutXAxisAnchor { return NSLayoutXAxisAnchor(view: self, attribute: .leading) }
    public var trailingAnchor: NSLayoutXAxisAnchor { return NSLayoutXAxisAnchor(view: self, attribute: .trailing) }
    public var leftAnchor: NSLayoutXAxisAnchor { return NSLayoutXAxisAnchor(view: self, attribute: .left) }
    public var rightAnchor: NSLayoutXAxisAnchor { return NSLayoutXAxisAnchor(view: self, attribute: .right) }
    public var topAnchor: NSLayoutYAxisAnchor { return NSLayoutYAxisAnchor(view: self, attribute: .top) }
    public var bottomAnchor: NSLayoutYAxisAnchor { return NSLayoutYAxisAnchor(view: self, attribute: .bottom) }
    public var centerXAnchor: NSLayoutXAxisAnchor { return NSLayoutXAxisAnchor(view: self, attribute: .centerX) }
    public var centerYAnchor: NSLayoutYAxisAnchor { return NSLayoutYAxisAnchor(view: self, attribute: .centerY) }
    public var widthAnchor: NSLayoutDimension { return NSLayoutDimension(view: self, attribute: .width) }
    public var heightAnchor: NSLayoutDimension { return NSLayoutDimension(view: self, attribute: .height) }

    // ---- constraint solver (iterative relaxation over common ancestor coords) ----
    public func isDescendant(of view: NSView) -> Bool {
        var v: NSView? = self
        while let cur = v {
            if cur === view { return true }
            v = cur.superview
        }
        return false
    }
    private func _collectConstraints(into out: inout [NSLayoutConstraint]) {
        for c in constraints where c.isActive { if !out.contains(where: { $0 === c }) { out.append(c) } }
        for c in NSLayoutConstraint._activeConstraints where c.isActive {
            let v1 = c.firstItem as? NSView
            let v2 = c.secondItem as? NSView
            if (v1?.isDescendant(of: self) ?? false) || (v2?.isDescendant(of: self) ?? false) {
                if !out.contains(where: { $0 === c }) { out.append(c) }
            }
        }
        for v in subviews { v._collectConstraints(into: &out) }
    }
    private func _frameInAncestor(_ ancestor: NSView) -> CGRect {
        if self === ancestor { return frame }
        if let s = superview {
            let pf = s._frameInAncestor(ancestor)
            return CGRect(x: pf.minX + frame.minX, y: pf.minY + frame.minY, width: frame.size.width, height: frame.size.height)
        }
        return frame
    }
    private func _ancestorCommon(_ other: NSView?) -> NSView {
        guard let other else { return self }
        var chain: [NSView] = []
        var v: NSView? = self
        while let cur = v { chain.append(cur); v = cur.superview }
        var o: NSView? = other
        while let cur = o {
            if chain.contains(where: { $0 === cur }) { return cur }
            o = cur.superview
        }
        return self
    }
    private static func _attrValue(_ view: NSView, _ attr: NSLayoutConstraint.Attribute, in anc: NSView) -> CGFloat {
        let f = view._frameInAncestor(anc)
        switch attr {
        case .left, .leading: return f.minX
        case .right, .trailing: return f.maxX
        case .top: return f.minY
        case .bottom: return f.maxY
        case .width: return f.size.width
        case .height: return f.size.height
        case .centerX: return f.midX
        case .centerY: return f.midY
        case .firstBaseline: return f.minY + f.size.height * 0.8
        case .lastBaseline: return f.minY + f.size.height * 0.8
        case .notAnAttribute: return 0
        }
    }
    private func _solveConstraints() {
        var all: [NSLayoutConstraint] = []
        _collectConstraints(into: &all)
        if all.isEmpty { return }
        for _ in 0..<80 {
            for c in all {
                guard let v1 = c.firstItem as? NSView else { continue }
                let v2 = c.secondItem as? NSView
                let anc = v1._ancestorCommon(v2)
                let cur = NSView._attrValue(v1, c.firstAttribute, in: anc)
                var target: CGFloat
                if let v2, c.secondAttribute != .notAnAttribute {
                    target = NSView._attrValue(v2, c.secondAttribute, in: anc) * c.multiplier + c.constant
                } else {
                    target = c.constant
                }
                let diff = target - cur
                switch c.relation {
                case .equal: break
                case .greaterThanOrEqual: if diff <= 0 { continue }
                case .lessThanOrEqual: if diff >= 0 { continue }
                }
                // Size attributes adjust the frame size; position attributes move the origin.
                switch c.firstAttribute {
                case .width, .height:
                    let newVal = cur + diff
                    let clamped = max(0, newVal)
                    if c.firstAttribute == .width { v1.frame.size.width = clamped } else { v1.frame.size.height = clamped }
                case .centerX:
                    v1.frame.origin.x += diff
                case .centerY:
                    v1.frame.origin.y += diff
                case .right, .trailing:
                    v1.frame.origin.x += diff
                case .bottom:
                    v1.frame.origin.y += diff
                default:
                    if c.firstAttribute == .top { v1.frame.origin.y += diff }
                    else { v1.frame.origin.x += diff }
                }
            }
        }
    }
}

// =====================================================================
// NSControl + standard controls
// =====================================================================

@objc(NSControl)
open class NSControl: NSView {
    public var target: AnyObject? = nil
    public var action: String? = nil
    public var isEnabled: Bool = true
    public var stringValue: String = ""
    public var font: NSFont? = nil
    public var textColor: NSColor? = nil
    public var alignment: Int = 0
    public var isContinuous: Bool = false
    public var tagValue: Int { return tag }
    public override var acceptsFirstResponder: Bool { return isEnabled }

    open func performClick(_ sender: AnyObject?) {
        if !isEnabled { return }
        sendAction(action, to: target)
    }
    open override func mouseDown(with event: NSEvent) {
        performClick(self)
    }
    open override func mouseUp(with event: NSEvent) {}
    open func sendAction(_ action: String?, to target: AnyObject?) -> Bool {
        if let a = action ?? self.action {
            return NSApplication.sharedApplication().sendAction(a, to: target, from: self)
        }
        return false
    }
    public func setTarget(_ t: AnyObject?) { target = t }
    public func setAction(_ a: String?) { action = a }
    public func setStringValue(_ s: String?) { stringValue = s ?? "" }
    public func stringValueString() -> String { return stringValue }
    public func setEnabled(_ e: Int32) { isEnabled = e != 0 }
    public func isEnabledValue() -> Int32 { return isEnabled ? 1 : 0 }
    public func doubleValue() -> Double { return _nsParseDouble(stringValue) ?? 0 }
    public func floatValue() -> Float { return Float(doubleValue()) }
    public func intValue() -> Int32 { return Int32(doubleValue()) }
    public func integerValue() -> Int { return Int(doubleValue()) }
    public func setDoubleValue(_ v: Double) { stringValue = "\(v)" }
    public func setIntegerValue(_ v: Int) { stringValue = "\(v)" }
    public func setIntValue(_ v: Int32) { stringValue = "\(v)" }
    public func setFont(_ f: NSFont?) { font = f }
    public func setTextColor(_ c: NSColor?) { textColor = c }
    public func setAlignment(_ a: Int) { alignment = a }
    public func setContinuous(_ c: Int32) { isContinuous = c != 0 }
}

private func _nsParseDouble(_ s: String) -> Double? {
    let chars = Array(s)
    var i = 0, neg = false
    if i < chars.count && (chars[i] == "-" || chars[i] == "+") { neg = chars[i] == "-"; i += 1 }
    var v: Double = 0, digits = 0
    while i < chars.count, let a = chars[i].asciiValue, a >= 48 && a <= 57 {
        v = v * 10 + Double(a - 48); i += 1; digits += 1
    }
    if i < chars.count && chars[i] == "." {
        i += 1
        var scale = 1.0
        while i < chars.count, let a = chars[i].asciiValue, a >= 48 && a <= 57 {
            v = v * 10 + Double(a - 48); scale *= 10; i += 1; digits += 1
        }
        v /= scale
    }
    if digits == 0 { return nil }
    if i != chars.count { return nil }
    return neg ? -v : v
}

@objc(NSButton)
open class NSButton: NSControl {
    public var title: String = ""
    public var isBordered: Bool = true
    public var buttonStyle: Int = 0
    public var state: Int = 0
    public var buttonType: String = "momentaryPushIn"
    public var bezelStyle: Int = 0
    public var imagePosition: Int = 0
    // NOTE: image/alternateImage/alternateTitle/imageScaling/keyEquivalent/...
    // are stored in side tables (see AppKitP18.swift extension NSButton)
    // instead of new stored properties: adding stored properties to an
    // @objc class changes its layout and breaks prebuilt clients that were
    // compiled against the previous swiftmodule.

    public class func buttonWithTitle(_ title: String, target: AnyObject?, action: String?) -> NSButton {
        let b = NSButton()
        b.title = title
        b.target = target
        b.action = action
        return b
    }
    public func setTitle(_ t: String?) { title = t ?? "" }
    public func titleString() -> String { return title }
    public func setBordered(_ b: Int32) { isBordered = b != 0 }
    public func setButtonType(_ t: String) { buttonType = t }
    public func setState(_ s: Int) { state = s }
    public func stateValue() -> Int { return state }
    open override func performClick(_ sender: AnyObject?) {
        if buttonType == "switch" || buttonType == "toggle" || buttonType == "pushOnPushOff" {
            state = state == 0 ? 1 : 0
        }
        super.performClick(sender)
    }
    open override func mouseDown(with event: NSEvent) {
        performClick(self)
    }
    open override func mouseUp(with event: NSEvent) {}
    open override var intrinsicContentSize: CGSize {
        let f = font ?? NSFont.systemFontOfSize(13)
        return CGSize(width: CGTextWidth(title, f.pointSize) + 20, height: max(20, f.lineHeight + 6))
    }
    open override func draw(_ dirtyRect: CGRect) {
        guard let ctx = NSGraphicsContext.current()?.cg else { return }
        if isBordered {
            ctx.setFillColor((backgroundColor ?? NSColor.controlBackgroundColor).cgColorValue)
            ctx.fillRoundedRect(CGRect(origin: .zero, size: bounds.size), cornerRadius: 5)
        }
        let f = font ?? NSFont.systemFontOfSize(13)
        ctx.drawText(title, at: CGPoint(x: 8, y: (bounds.size.height - f.lineHeight) / 2), fontSize: f.pointSize, color: (textColor ?? NSColor.labelColor).cgColorValue)
    }
}

@objc(NSTextField)
open class NSTextField: NSControl {
    public var placeholder: String = ""
    public var isEditable: Bool = true
    public var isBezeled: Bool = true
    public var drawsBackground: Bool = true

    public class func textFieldWithString(_ s: String) -> NSTextField {
        let f = NSTextField()
        f.stringValue = s
        return f
    }
    public class func labelWithString(_ s: String) -> NSTextField {
        let f = NSTextField()
        f.stringValue = s
        f.isEditable = false
        f.isBezeled = false
        f.drawsBackground = false
        return f
    }
    public class func wrappingLabelWithString(_ s: String) -> NSTextField {
        return labelWithString(s)
    }
    open override var intrinsicContentSize: CGSize {
        let f = font ?? NSFont.systemFontOfSize(13)
        let txt = stringValue.isEmpty ? placeholder : stringValue
        return CGSize(width: CGTextWidth(txt, f.pointSize) + (isBezeled ? 12 : 0), height: f.lineHeight)
    }
    public func setPlaceholderString(_ s: String?) { placeholder = s ?? "" }
    public func setEditable(_ e: Int32) { isEditable = e != 0 }
    public func setBezeled(_ b: Int32) { isBezeled = b != 0 }
    public func setDrawsBackground(_ b: Int32) { drawsBackground = b != 0 }
    open override func insertText(_ string: Any) {
        if let s = string as? String { stringValue += s }
    }
    open override func keyDown(with event: NSEvent) {
        if isEditable {
            if event.keyCode == 51 { if !stringValue.isEmpty { stringValue.removeLast() } }
            else if let ch = event.characters, !ch.isEmpty { stringValue += ch }
        }
        // do not bubble to the application when editing a text field
    }
    open override func draw(_ dirtyRect: CGRect) {
        guard let ctx = NSGraphicsContext.current()?.cg else { return }
        if drawsBackground {
            ctx.setFillColor(NSColor.textBackgroundColor.cgColorValue)
            if isBezeled { ctx.fillRoundedRect(CGRect(origin: .zero, size: bounds.size), cornerRadius: 4) }
            else { ctx.fill(CGRect(origin: .zero, size: bounds.size)) }
        }
        let f = font ?? NSFont.systemFontOfSize(13)
        let shown = stringValue.isEmpty ? placeholder : stringValue
        let col = stringValue.isEmpty ? NSColor.secondaryLabelColor : (textColor ?? NSColor.labelColor)
        ctx.drawText(shown, at: CGPoint(x: 4, y: (bounds.size.height - f.lineHeight) / 2), fontSize: f.pointSize, color: col.cgColorValue)
    }
}

@objc(NSTextView)
open class NSTextView: NSView {
    public var string: String = ""
    public var font: NSFont? = nil
    public var textColor: NSColor? = nil
    public var isEditable: Bool = true
    public var isRichText: Bool = false
    public override var acceptsFirstResponder: Bool { return isEditable }
    public init(frame: CGRect, textContainer: Any?) { super.init(frame: frame) }
    public override init() { super.init() }
    open override func insertText(_ string: Any) {
        if let s = string as? String { self.string += s }
    }
    open override func keyDown(with event: NSEvent) {
        if isEditable {
            if event.keyCode == 51 { if !string.isEmpty { string.removeLast() } }
            else if let ch = event.characters, !ch.isEmpty { string += ch }
        }
    }
    open override func draw(_ dirtyRect: CGRect) {
        guard let ctx = NSGraphicsContext.current()?.cg else { return }
        ctx.setFillColor((backgroundColor ?? NSColor.textBackgroundColor).cgColorValue)
        ctx.fill(CGRect(origin: .zero, size: bounds.size))
        let f = font ?? NSFont.systemFontOfSize(13)
        ctx.drawText(string, at: CGPoint(x: 4, y: 4), fontSize: f.pointSize, color: (textColor ?? NSColor.labelColor).cgColorValue)
    }
}

@objc(NSSlider)
open class NSSlider: NSControl {
    public var minValue: Double = 0
    public var maxValue: Double = 1
    public var doubleValueStorage: Double = 0
    public var isVertical: Bool = false
    public var numberOfTickMarks: Int = 0
    public var allowsTickMarkValuesOnly: Bool = false

    public class func sliderWithValue(_ value: Double, minValue: Double, maxValue: Double, target: AnyObject?, action: String?) -> NSSlider {
        let s = NSSlider()
        s.minValue = minValue; s.maxValue = maxValue; s.doubleValueStorage = value
        s.target = target; s.action = action
        return s
    }
    open override func doubleValue() -> Double { return doubleValueStorage }
    open override func floatValue() -> Float { return Float(doubleValueStorage) }
    open override func intValue() -> Int32 { return Int32(doubleValueStorage) }
    open override func setDoubleValue(_ v: Double) { doubleValueStorage = max(minValue, min(maxValue, v)) }
    open override func setIntegerValue(_ v: Int) { setDoubleValue(Double(v)) }
    open override func setIntValue(_ v: Int32) { setDoubleValue(Double(v)) }
    public func setMinValue(_ v: Double) { minValue = v }
    public func setMaxValue(_ v: Double) { maxValue = v }
    public func minValueValue() -> Double { return minValue }
    public func maxValueValue() -> Double { return maxValue }
    open override func draw(_ dirtyRect: CGRect) {
        guard let ctx = NSGraphicsContext.current()?.cg else { return }
        ctx.setFillColor(NSColor.lightGray.cgColorValue)
        ctx.fillRoundedRect(CGRect(origin: .zero, size: bounds.size), cornerRadius: bounds.size.height / 2)
        let span = maxValue - minValue
        let frac = span <= 0 ? 0 : CGFloat((doubleValueStorage - minValue) / span)
        ctx.setFillColor(NSColor.systemBlue.cgColorValue)
        ctx.fillRoundedRect(CGRect(x: 0, y: 0, width: bounds.size.width * max(0, min(1, frac)), height: bounds.size.height), cornerRadius: bounds.size.height / 2)
    }
}

@objc(NSSwitch)
open class NSSwitch: NSControl {
    public var state: Int = 0
    public var stateValue: Int { return state }
    public func setState(_ s: Int) { state = s }
    open override func performClick(_ sender: AnyObject?) {
        state = state == 0 ? 1 : 0
        super.performClick(sender)
    }
    open override func draw(_ dirtyRect: CGRect) {
        guard let ctx = NSGraphicsContext.current()?.cg else { return }
        ctx.setFillColor((state != 0 ? NSColor.systemGreen : NSColor.lightGray).cgColorValue)
        ctx.fillRoundedRect(CGRect(origin: .zero, size: bounds.size), cornerRadius: bounds.size.height / 2)
        let d = bounds.size.height - 4
        let x = state != 0 ? bounds.size.width - d - 2 : 2
        ctx.setFillColor(NSColor.white.cgColorValue)
        ctx.fillEllipse(in: CGRect(x: x, y: 2, width: d, height: d))
    }
}

@objc(NSPopUpButton)
open class NSPopUpButton: NSControl {
    public var items: [String] = []
    public var selectedIndex: Int = -1
    public var pullsDown: Bool = false
    public override init() { super.init() }
    public init(frame: CGRect, pullsDown flag: Bool) { self.pullsDown = flag; super.init(frame: frame) }
    public func addItemWithTitle(_ title: String) {
        items.append(title)
        if selectedIndex < 0 { selectedIndex = 0; stringValue = title }
    }
    public func addItems(withTitles titles: [String]) { for t in titles { addItemWithTitle(t) } }
    public func removeAllItems() { items.removeAll(); selectedIndex = -1; stringValue = "" }
    public func numberOfItems() -> Int { return items.count }
    public func itemTitle(at index: Int) -> String { return index >= 0 && index < items.count ? items[index] : "" }
    public func titleOfSelectedItem() -> String? { return selectedIndex >= 0 && selectedIndex < items.count ? items[selectedIndex] : nil }
    public func indexOfSelectedItem() -> Int { return selectedIndex }
    public func selectItem(at index: Int) {
        if index >= 0 && index < items.count { selectedIndex = index; stringValue = items[index] }
    }
    public func selectItem(withTitle title: String) {
        for i in 0..<items.count where items[i] == title { selectItem(at: i); return }
    }
    open override func draw(_ dirtyRect: CGRect) {
        guard let ctx = NSGraphicsContext.current()?.cg else { return }
        ctx.setFillColor(NSColor.controlBackgroundColor.cgColorValue)
        ctx.fillRoundedRect(CGRect(origin: .zero, size: bounds.size), cornerRadius: 4)
        let f = font ?? NSFont.systemFontOfSize(13)
        ctx.drawText(titleOfSelectedItem() ?? stringValue, at: CGPoint(x: 6, y: (bounds.size.height - f.lineHeight) / 2), fontSize: f.pointSize, color: NSColor.labelColor.cgColorValue)
    }
}

@objc(NSProgressIndicator)
open class NSProgressIndicator: NSView {
    public var doubleValue: Double = 0
    public var minValue: Double = 0
    public var maxValue: Double = 100
    public var isIndeterminate: Bool = false
    public var isDisplayedWhenStopped: Bool = true
    public var controlSize: Int = 0
    public override init() { super.init() }
    public override func setFrame(_ r: CGRect) { frame = r }
    public func setDoubleValue(_ v: Double) { doubleValue = v }
    public func doubleValueValue() -> Double { return doubleValue }
    public func setMinValue(_ v: Double) { minValue = v }
    public func setMaxValue(_ v: Double) { maxValue = v }
    public func setIndeterminate(_ b: Int32) { isIndeterminate = b != 0 }
    public func startAnimation(_ sender: AnyObject?) {}
    public func stopAnimation(_ sender: AnyObject?) {}
    open override func draw(_ dirtyRect: CGRect) {
        guard let ctx = NSGraphicsContext.current()?.cg else { return }
        ctx.setFillColor(NSColor.lightGray.cgColorValue)
        ctx.fillRoundedRect(CGRect(origin: .zero, size: bounds.size), cornerRadius: 3)
        let span = maxValue - minValue
        let frac = span <= 0 ? 0 : CGFloat((doubleValue - minValue) / span)
        ctx.setFillColor(NSColor.systemBlue.cgColorValue)
        ctx.fillRoundedRect(CGRect(x: 0, y: 0, width: bounds.size.width * max(0, min(1, frac)), height: bounds.size.height), cornerRadius: 3)
    }
}

@objc(NSScrollView)
open class NSScrollView: NSView {
    public var documentView: NSView? = nil
    public var hasVerticalScroller: Bool = false
    public var hasHorizontalScroller: Bool = false
    public var borderType: Int = 0
    public var drawsBackground: Bool = true
    public var contentView: NSClipView = NSClipView()
    public override init() { super.init() }
    public override func setFrame(_ r: CGRect) { frame = r }
    public func setDocumentView(_ v: NSView?) {
        documentView?.removeFromSuperview()
        documentView = v
        if let v { v.frame.origin = .zero; addSubview(v) }
    }
}

@objc(NSClipView)
open class NSClipView: NSView {
    public var documentView: NSView? = nil
}

@objc(NSStackView)
open class NSStackView: NSView {
    public var orientation: Int = 0 // 0 horizontal, 1 vertical
    public var spacing: CGFloat = 8
    public var distribution: Int = 0 // 0 gravityAreas/fill, 1 fillEqually, 2 fillProportionally
    public var alignment: Int = 0 // 0 leading, 1 center, 2 trailing, 3 top, 4 centerY, 5 bottom
    public var edgeInsets: NSEdgeInsets = NSEdgeInsets()
    public var arrangedSubviews: [NSView] { return subviews }
    public override init() { super.init() }
    public init(views: [NSView]) {
        super.init()
        for v in views { addArrangedSubview(v) }
    }
    public func setOrientation(_ o: Int) { orientation = o }
    public func setSpacing(_ s: CGFloat) { spacing = s }
    public func setDistribution(_ d: Int) { distribution = d }
    public func setAlignment(_ a: Int) { alignment = a }
    public func addArrangedSubview(_ v: NSView) { addSubview(v) }
    public func insertArrangedSubview(_ v: NSView, at index: Int) { addSubview(v) }
    public func removeArrangedSubview(_ v: NSView) { v.removeFromSuperview() }
    open override func layout() {
        let n = subviews.count
        if n == 0 { return }
        let totalSpacing = spacing * CGFloat(n - 1)
        let insetW = edgeInsets.leading + edgeInsets.trailing
        let insetH = edgeInsets.top + edgeInsets.bottom
        if orientation == 0 {
            let availW = max(0, frame.size.width - insetW - totalSpacing)
            let availH = max(0, frame.size.height - insetH)
            var widths = subviews.map { $0.frame.size.width }
            let sumW = widths.reduce(0, +)
            if distribution == 1 {
                let each = availW / CGFloat(n)
                for i in 0..<n { widths[i] = each }
            } else if distribution == 2 && sumW > 0 {
                let scale = availW / sumW
                for i in 0..<n { widths[i] *= scale }
            } else if distribution == 0 && sumW < availW {
                // gravity areas: expand flexible views (those with width 0)
                let flexible = (0..<n).filter { subviews[$0].frame.size.width == 0 }
                if !flexible.isEmpty {
                    let each = (availW - sumW) / CGFloat(flexible.count)
                    for i in flexible { widths[i] = each }
                }
            }
            var x = edgeInsets.leading
            for i in 0..<n {
                let v = subviews[i]
                let h = v.frame.size.height > 0 ? min(v.frame.size.height, availH) : availH
                var y = edgeInsets.top
                if alignment == 4 { y = edgeInsets.top + (availH - h) / 2 }
                else if alignment == 5 { y = edgeInsets.top + (availH - h) }
                v.frame = CGRect(x: x, y: y, width: widths[i], height: h)
                x += widths[i] + spacing
            }
        } else {
            let availH = max(0, frame.size.height - insetH - totalSpacing)
            let availW = max(0, frame.size.width - insetW)
            var heights = subviews.map { $0.frame.size.height }
            let sumH = heights.reduce(0, +)
            if distribution == 1 {
                let each = availH / CGFloat(n)
                for i in 0..<n { heights[i] = each }
            } else if distribution == 2 && sumH > 0 {
                let scale = availH / sumH
                for i in 0..<n { heights[i] *= scale }
            } else if distribution == 0 && sumH < availH {
                let flexible = (0..<n).filter { subviews[$0].frame.size.height == 0 }
                if !flexible.isEmpty {
                    let each = (availH - sumH) / CGFloat(flexible.count)
                    for i in flexible { heights[i] = each }
                }
            }
            var y = edgeInsets.top
            for i in 0..<n {
                let v = subviews[i]
                let w = v.frame.size.width > 0 ? min(v.frame.size.width, availW) : availW
                var x = edgeInsets.leading
                if alignment == 1 { x = edgeInsets.leading + (availW - w) / 2 }
                else if alignment == 2 { x = edgeInsets.leading + (availW - w) }
                v.frame = CGRect(x: x, y: y, width: w, height: heights[i])
                y += heights[i] + spacing
            }
        }
    }
}

@objc(NSGridView)
open class NSGridView: NSView {
    public var rows: [[NSView]] = []
    public var rowSpacing: CGFloat = 8
    public var columnSpacing: CGFloat = 8
    public class func gridViewWithViews(_ views: NSArray) -> NSGridView {
        let g = NSGridView()
        let n = views.count()
        for i in 0..<n {
            if let a = views.objectAt(i) as? NSArray {
                var row: [NSView] = []
                for j in 0..<a.count() { if let v = a.objectAt(j) as? NSView { row.append(v); g.addSubview(v) } }
                g.rows.append(row)
            }
        }
        return g
    }
    public func rowCount() -> Int { return rows.count }
    public func columnCount() -> Int { return rows.first?.count ?? 0 }
}

// =====================================================================
// NSImage / NSImageView
// =====================================================================

@objc(NSImage)
open class NSImage: NSObject {
    public var size: CGSize
    public var cgImage: CGImage?
    private var _name: String
    public func name() -> String? { if let n = _dwNSImageName(self), !n.isEmpty { return n }; return _name.isEmpty ? nil : _name }
    public init(size: CGSize) { self.size = size; self._name = ""; super.init() }
    public override init() { self.size = CGSize(width: 24, height: 24); self._name = ""; super.init() }
    public init?(named name: String) { self.size = CGSize(width: 24, height: 24); self._name = name; super.init() }
    public init(cgImage: CGImage) {
        self.cgImage = cgImage
        self.size = CGSize(width: CGFloat(cgImage.width), height: CGFloat(cgImage.height))
        self._name = cgImage.label
        super.init()
    }
    public convenience init?(contentsOfFile path: String) {
        guard let d = NSData(contentsOfFile: path) else { return nil }
        let n = d.length
        guard n >= 24, let p = d.bytes(), p[0] == 0x89, p[1] == 0x50, p[2] == 0x4E, p[3] == 0x47 else { return nil }
        // Copy into a native array (the NSData buffer may be a CF pointer).
        let bytes = Array(UnsafeBufferPointer(start: p, count: n))
        func be32(_ o: Int) -> Int { return (Int(bytes[o]) << 24) | (Int(bytes[o+1]) << 16) | (Int(bytes[o+2]) << 8) | Int(bytes[o+3]) }
        let w = be32(16), h = be32(20)
        if w <= 0 || h <= 0 || w > 4096 || h > 4096 { return nil }
        // Minimal PNG decoder: supports 8-bit RGB/RGBA, non-interlaced, filters 0-4.
        var pos = 8
        var idat: [UInt8] = []
        var colorType = 0
        while pos + 8 <= n {
            let len = (Int(bytes[pos]) << 24) | (Int(bytes[pos+1]) << 16) | (Int(bytes[pos+2]) << 8) | Int(bytes[pos+3])
            let type = String(decoding: bytes[pos+4..<pos+8], as: UTF8.self)
            if type == "IHDR" { colorType = Int(bytes[pos+8+9]) }
            if type == "IDAT" { idat.append(contentsOf: bytes[pos+8..<min(n, pos+8+len)]) }
            if type == "IEND" { break }
            pos += 12 + len
        }
        let bpp = colorType == 6 ? 4 : (colorType == 2 ? 3 : 0)
        if bpp == 0 { return nil }
        let inflated = _dwInflate(idat)
        let stride = w * bpp
        if inflated.count < (stride + 1) * h { return nil }
        var out = [UInt8](repeating: 0, count: w * h * 4)
        var prev = [UInt8](repeating: 0, count: stride)
        var cur = [UInt8](repeating: 0, count: stride)
        var off = 0
        var y = 0
        while y < h {
            let f = inflated[off]; off += 1
            var i = 0
            while i < stride {
                let x = Int(inflated[off + i])
                let a = i >= bpp ? Int(cur[i - bpp]) : 0
                let b = Int(prev[i])
                let c = i >= bpp ? Int(prev[i - bpp]) : 0
                var v = x
                switch f {
                case 1: v = (x + a) & 0xff
                case 2: v = (x + b) & 0xff
                case 3: v = (x + (a + b) / 2) & 0xff
                case 4:
                    let pp = a + b - c
                    let pa = abs(pp - a), pb = abs(pp - b), pc = abs(pp - c)
                    let pr = (pa <= pb && pa <= pc) ? a : (pb <= pc ? b : c)
                    v = (x + pr) & 0xff
                default: break
                }
                cur[i] = UInt8(v)
                i += 1
            }
            var x = 0
            while x < w {
                let si = x * bpp
                let di = (y * w + x) * 4
                out[di] = cur[si]
                out[di + 1] = cur[si + 1]
                out[di + 2] = cur[si + 2]
                out[di + 3] = bpp == 4 ? cur[si + 3] : 255
                x += 1
            }
            swap(&prev, &cur)
            off += stride
            y += 1
        }
        let cg = CGImage(width: w, height: h, rgba: out, label: path)
        self.init(cgImage: cg)
    }
    public func draw(in rect: CGRect) {
        guard let ctx = NSGraphicsContext.current()?.cg else { return }
        if let cg = cgImage { ctx.draw(cg, in: rect) }
        else {
            ctx.setFillColor(CGColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1))
            ctx.fill(rect)
        }
    }
    public func draw(at point: CGPoint) { draw(in: CGRect(origin: point, size: size)) }
    public var isValid: Bool { return true }
}

/// Tiny DEFLATE (RFC 1951) decompressor for PNG IDAT (stored + fixed + dynamic Huffman).
public func _dwInflate(_ input: [UInt8]) -> [UInt8] {
    var out: [UInt8] = []
    // Skip the 2-byte zlib header (CMF/FLG) when present.
    var bitPos = (input.count >= 2 && (Int(input[0]) & 0x0f) == 8) ? 16 : 0
    let totalBits = input.count * 8
    func bit() -> Int {
        if bitPos >= totalBits { return 0 }
        let v = (Int(input[bitPos >> 3]) >> (bitPos & 7)) & 1
        bitPos += 1
        return v
    }
    func bits(_ n: Int) -> Int {
        var v = 0, i = 0
        while i < n { v |= bit() << i; i += 1 }
        return v
    }
    func build(_ lengths: [Int]) -> [(Int, Int)] {
        // Returns code -> (symbol, length) via canonical decode table.
        var maxLen = 0
        for l in lengths { if l > maxLen { maxLen = l } }
        var blCount = [Int](repeating: 0, count: maxLen + 1)
        for l in lengths { if l > 0 { blCount[l] += 1 } }
        var nextCode = [Int](repeating: 0, count: maxLen + 2)
        var code = 0
        var b = 1
        while b <= maxLen { code = (code + blCount[b - 1]) << 1; nextCode[b] = code; b += 1 }
        var table = [(Int, Int)](repeating: (0, 0), count: 1 << maxLen)
        for sym in 0..<lengths.count {
            let l = lengths[sym]
            if l == 0 { continue }
            let c = nextCode[l]; nextCode[l] += 1
            var idx = 0, i = 0
            while i < l { idx |= ((c >> i) & 1) << (l - 1 - i); i += 1 }
            // fill table entries with reversed-bit prefix: simpler decode below
            _ = idx
            table[0] = table[0]
        }
        // Use simple bit-by-bit canonical decode instead of table.
        _ = table
        return []
    }
    // Canonical Huffman decoder helper.
    func makeCodes(_ lengths: [Int]) -> ([Int], [Int], Int) {
        var maxLen = 0
        for l in lengths { if l > maxLen { maxLen = l } }
        var blCount = [Int](repeating: 0, count: maxLen + 1)
        for l in lengths { if l > 0 { blCount[l] += 1 } }
        var nextCode = [Int](repeating: 0, count: maxLen + 1)
        var code = 0
        var b = 1
        while b <= maxLen { code = (code + blCount[b - 1]) << 1; nextCode[b] = code; b += 1 }
        var codes = [Int](repeating: 0, count: lengths.count)
        for sym in 0..<lengths.count {
            let l = lengths[sym]
            if l > 0 { codes[sym] = nextCode[l]; nextCode[l] += 1 }
        }
        return (codes, lengths, maxLen)
    }
    func decode(_ h: ([Int], [Int], Int)) -> Int {
        let (codes, lengths, maxLen) = h
        var code = 0
        var len = 1
        while len <= maxLen {
            code = (code << 1) | bit()
            for sym in 0..<lengths.count {
                if lengths[sym] == len && codes[sym] == code { return sym }
            }
            len += 1
        }
        return -1
    }
    var fixedLit: ([Int], [Int], Int)? = nil
    var fixedDist: ([Int], [Int], Int)? = nil
    func ensureFixed() {
        if fixedLit != nil { return }
        var lit = [Int](repeating: 0, count: 288)
        var i = 0
        while i <= 143 { lit[i] = 8; i += 1 }
        while i <= 255 { lit[i] = 9; i += 1 }
        while i <= 279 { lit[i] = 7; i += 1 }
        while i <= 287 { lit[i] = 8; i += 1 }
        fixedLit = makeCodes(lit)
        fixedDist = makeCodes([Int](repeating: 5, count: 32))
    }
    var final = false
    while !final {
        final = bit() == 1
        let btype = bits(2)
        if btype == 0 {
            // stored
            bitPos = (bitPos + 7) & ~7
            let len = bits(16), nlen = bits(16)
            if (len ^ 0xffff) != nlen { break }
            var i = 0
            while i < len { out.append(UInt8(bits(8))); i += 1 }
        } else if btype == 1 || btype == 2 {
            var litH: ([Int], [Int], Int)
            var distH: ([Int], [Int], Int)
            if btype == 1 {
                ensureFixed()
                litH = fixedLit!; distH = fixedDist!
            } else {
                let hlit = bits(5) + 257, hdist = bits(5) + 1, hclen = bits(4) + 4
                let order = [16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15]
                var clen = [Int](repeating: 0, count: 19)
                var i = 0
                while i < hclen { clen[order[i]] = bits(3); i += 1 }
                let clH = makeCodes(clen)
                var lens = [Int]()
                while lens.count < hlit + hdist {
                    let sym = decode(clH)
                    if sym < 16 { lens.append(sym) }
                    else if sym == 16 { let prev = lens.last ?? 0; let r = bits(2) + 3; var k = 0; while k < r { lens.append(prev); k += 1 } }
                    else if sym == 17 { let r = bits(3) + 3; var k = 0; while k < r { lens.append(0); k += 1 } }
                    else if sym == 18 { let r = bits(7) + 11; var k = 0; while k < r { lens.append(0); k += 1 } }
                    else { break }
                }
                var lit = [Int](repeating: 0, count: hlit)
                for i in 0..<min(hlit, lens.count) { lit[i] = lens[i] }
                var dist = [Int](repeating: 0, count: hdist)
                for i in 0..<hdist { let idx = hlit + i; dist[i] = idx < lens.count ? lens[idx] : 0 }
                litH = makeCodes(lit); distH = makeCodes(dist)
            }
            let lenBase = [3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,131,163,195,227,258]
            let lenExtra = [0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0]
            let distBase = [1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577]
            let distExtra = [0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13]
            while true {
                let sym = decode(litH)
                if sym < 0 { break }
                if sym < 256 { out.append(UInt8(sym)) }
                else if sym == 256 { break }
                else {
                    let li = sym - 257
                    if li >= lenBase.count { break }
                    let length = lenBase[li] + (lenExtra[li] > 0 ? bits(lenExtra[li]) : 0)
                    let ds = decode(distH)
                    if ds < 0 || ds >= distBase.count { break }
                    let distance = distBase[ds] + (distExtra[ds] > 0 ? bits(distExtra[ds]) : 0)
                    var k = 0
                    while k < length {
                        let src = out.count - distance
                        if src < 0 { break }
                        out.append(out[src])
                        k += 1
                    }
                }
            }
        } else { break }
    }
    return out
}

@objc(NSImageView)
open class NSImageView: NSView {
    public var image: NSImage? = nil
    public var imageScaling: Int = 0
    public var isEditable: Bool = false
    public func setImage(_ i: NSImage?) { image = i }
    open override func draw(_ dirtyRect: CGRect) {
        guard let img = image else { return }
        guard let ctx = NSGraphicsContext.current()?.cg else { return }
        if let cg = img.cgImage { ctx.draw(cg, in: bounds) }
    }
}

// =====================================================================
// NSWindow
// =====================================================================

public typealias NSWindowButton = NSWindow.ButtonKind

public protocol NSWindowDelegate: AnyObject {
    func windowWillClose(_ notification: NSNotification)
    func windowDidBecomeKey(_ notification: NSNotification)
    func windowDidResignKey(_ notification: NSNotification)
    func windowDidBecomeMain(_ notification: NSNotification)
    func windowDidResignMain(_ notification: NSNotification)
    func windowDidMove(_ notification: NSNotification)
    func windowDidResize(_ notification: NSNotification)
    func windowShouldClose(_ sender: NSWindow) -> Bool
    func windowWillMiniaturize(_ notification: NSNotification)
    func windowDidMiniaturize(_ notification: NSNotification)
    func windowDidDeminiaturize(_ notification: NSNotification)
    func windowDidUpdate(_ notification: NSNotification)
}
public extension NSWindowDelegate {
    func windowWillClose(_ notification: NSNotification) {}
    func windowDidBecomeKey(_ notification: NSNotification) {}
    func windowDidResignKey(_ notification: NSNotification) {}
    func windowDidBecomeMain(_ notification: NSNotification) {}
    func windowDidResignMain(_ notification: NSNotification) {}
    func windowDidMove(_ notification: NSNotification) {}
    func windowDidResize(_ notification: NSNotification) {}
    func windowShouldClose(_ sender: NSWindow) -> Bool { return true }
    func windowWillMiniaturize(_ notification: NSNotification) {}
    func windowDidMiniaturize(_ notification: NSNotification) {}
    func windowDidDeminiaturize(_ notification: NSNotification) {}
    func windowDidUpdate(_ notification: NSNotification) {}
}

@objc(NSWindow)
open class NSWindow: NSResponder {
    private static var _nextNumber = 1
    public var frame: CGRect
    public var title: String = "" {
        didSet { _wsSync() }
    }
    public var contentView: NSView
    public var isVisible: Bool = false
    public var isReleasedWhenClosed: Bool = true
    public var styleMask: Int = 0
    public var level: Int = 0
    public var backgroundColor: NSColor = NSColor.windowBackgroundColor
    public var isOpaque: Bool = true
    public weak var delegate: (any NSWindowDelegate)? = nil
    public var screenFrame: CGRect = CGRect(x: 0, y: 0, width: 1920, height: 1080)
    public var windowNumber: Int = 0
    public var firstResponder: NSResponder? = nil
    public var isMiniaturized: Bool = false
    public var isZoomed: Bool = false
    public var hasShadow: Bool = true
    public var titleVisibility: Int = 0
    public var titlebarAppearsTransparent: Bool = false
    private var _standardButtons: [NSWindow.ButtonKind: NSButton] = [:]

    @objc(initWithContentRect:styleMask:backing:defer:)
    public init(contentRect: CGRect, styleMask: Int, backing: Int, defer flag: Bool) {
        self.frame = contentRect
        self.styleMask = styleMask
        self.contentView = NSView(frame: CGRect(origin: .zero, size: contentRect.size))
        super.init()
        _ = backing; _ = flag
        self.windowNumber = NSWindow._nextNumber
        NSWindow._nextNumber += 1
        self.contentView.window = self
        // A real NSWindow is registered with the window server as soon as it
        // is created (it gets a window number immediately, even before it is
        // ordered front).  Mirror that so apps which keep a window hidden /
        // show it later still surface it in the window server.  NOTE: only the
        // method body changes here; no class/vtable members are added so
        // prebuilt clients keep ABI compatibility (add new members only in
        // extensions at the end of the file).
        self._wsSync()
    }
    public override init() {
        self.frame = CGRect(x: 0, y: 0, width: 400, height: 300)
        self.contentView = NSView(frame: CGRect(origin: .zero, size: CGSize(width: 400, height: 300)))
        super.init()
        self.windowNumber = NSWindow._nextNumber
        NSWindow._nextNumber += 1
        self.contentView.window = self
        self._wsSync()
    }
    public var isKeyWindow: Bool { return NSApplication.sharedApplication().keyWindow === self }
    public var isMainWindow: Bool { return NSApplication.sharedApplication().mainWindow === self }
    open var canBecomeKey: Bool { return true }
    open var canBecomeMain: Bool { return true }
    open override var acceptsFirstResponder: Bool { return true }

    @objc(setTitle:) public func setTitle(_ t: String?) { title = t ?? "" }
    public func titleString() -> String { return title }
    @objc(setContentView:) public func setContentView(_ v: NSView) {
        v.removeFromSuperview()
        v.superview = nil
        v.frame = CGRect(origin: .zero, size: frame.size)
        contentView = v
        v.window = self
        v.propagateWindowPublic(self)
        v.viewDidMoveToWindow()
    }
    public func contentViewValue() -> NSView { return contentView }
    @objc(makeKeyAndOrderFront:) public func makeKeyAndOrderFront(_ sender: AnyObject?) {
        let app = NSApplication.sharedApplication()
        if app.keyWindow !== self {
            let old = app.keyWindow
            old?.resignKey()
        }
        isVisible = true
        if !app.windows.contains(where: { $0 === self }) { app.windows.append(self) }
        app.keyWindow = self
        if app.mainWindow == nil { app.mainWindow = self }
        becomeKey()
        contentView.viewDidMoveToWindow()
        _wsSync()
    }
    @objc(orderFront:) public func orderFront(_ sender: AnyObject?) {
        isVisible = true
        let app = NSApplication.sharedApplication()
        if !app.windows.contains(where: { $0 === self }) { app.windows.append(self) }
        _wsSync()
    }
    @objc(orderOut:) public func orderOut(_ sender: AnyObject?) { isVisible = false; _wsSync() }
    public func makeKey() {
        let app = NSApplication.sharedApplication()
        if app.keyWindow !== self {
            app.keyWindow?.resignKey()
            app.keyWindow = self
            becomeKey()
        }
        _wsSync()
    }
    public func makeMain() {
        let app = NSApplication.sharedApplication()
        if app.mainWindow !== self {
            app.mainWindow?.resignMain()
            app.mainWindow = self
            _delegateCall("windowDidBecomeMain:") { $0.windowDidBecomeMain(_nsNote("NSWindowDidBecomeMainNotification", self)) }
        }
    }
    private func _delegateCall(_ name: String, _ protocolCall: (NSWindowDelegate) -> Void) {
        if let d = delegate as? NSWindowDelegate { protocolCall(d) }
        else { _ = _safeSendSelector(delegate, name, self) }
    }
    open func becomeKey() {
        _delegateCall("windowDidBecomeKey:") { $0.windowDidBecomeKey(_nsNote("NSWindowDidBecomeKeyNotification", self)) }
    }
    open func resignKey() {
        _delegateCall("windowDidResignKey:") { $0.windowDidResignKey(_nsNote("NSWindowDidResignKeyNotification", self)) }
    }
    open func resignMain() {
        _delegateCall("windowDidResignMain:") { $0.windowDidResignMain(_nsNote("NSWindowDidResignMainNotification", self)) }
    }
    @objc(close) open func close() {
        if let d = delegate as? NSWindowDelegate {
            if !d.windowShouldClose(self) { return }
        } else if let d = delegate, _responds(d, "windowShouldClose:") {
            if _sendSelector(d, "windowShouldClose:", self) == nil { return }
        }
        isVisible = false
        _delegateCall("windowWillClose:") { $0.windowWillClose(_nsNote("NSWindowWillCloseNotification", self)) }
        let app = NSApplication.sharedApplication()
        app.windows.removeAll { $0 === self }
        if app.keyWindow === self { app.keyWindow = app.windows.last }
        if app.mainWindow === self { app.mainWindow = app.windows.last }
        if app.windows.isEmpty, let d = app.delegate as? NSApplicationDelegate, d.applicationShouldTerminateAfterLastWindowClosed(app) {
            app.terminate(nil)
        }
        _wsClose()
    }
    @objc(setFrame:display:) public func setFrame(_ r: CGRect, display flag: Int32) {
        frame = r; _ = flag
        _delegateCall("windowDidResize:") { $0.windowDidResize(_nsNote("NSWindowDidResizeNotification", self)) }
        _wsSync()
    }
    public func setFrameOrigin(_ p: CGPoint) {
        frame.origin = p
        _delegateCall("windowDidMove:") { $0.windowDidMove(_nsNote("NSWindowDidMoveNotification", self)) }
        _wsSync()
    }
    @objc(setFrameTopLeftPoint:) public func setFrameTopLeftPoint(_ p: CGPoint) { frame.origin = p }
    public func setBackgroundColor(_ c: NSColor) { backgroundColor = c }
    @objc(center) public func center() {
        frame.origin = CGPoint(x: (screenFrame.size.width - frame.size.width) / 2,
                               y: (screenFrame.size.height - frame.size.height) / 2)
    }
    public func isVisibleValue() -> Int32 { return isVisible ? 1 : 0 }
    public func setDelegate(_ d: (any NSWindowDelegate)?) { delegate = d }
    public func makeFirstResponder(_ r: NSResponder?) -> Bool {
        if let r, !r.acceptsFirstResponder { return false }
        if let cur = firstResponder, cur !== r {
            if !cur.resignFirstResponder() { return false }
        }
        firstResponder = r
        if let r { _ = r.becomeFirstResponder() }
        return true
    }
    public func selectNextKeyView(_ sender: AnyObject?) {}
    public func selectPreviousKeyView(_ sender: AnyObject?) {}
    public func toggleFullScreen(_ sender: AnyObject?) { isZoomed.toggle(); _wsSync() }
    @objc(miniaturize:) public func miniaturize(_ sender: AnyObject?) {
        isMiniaturized = true
        (delegate as? NSWindowDelegate)?.windowWillMiniaturize(_nsNote("NSWindowWillMiniaturizeNotification", self))
        (delegate as? NSWindowDelegate)?.windowDidMiniaturize(_nsNote("NSWindowDidMiniaturizeNotification", self))
        _wsSync()
    }
    @objc(deminiaturize:) public func deminiaturize(_ sender: AnyObject?) {
        isMiniaturized = false
        (delegate as? NSWindowDelegate)?.windowDidDeminiaturize(_nsNote("NSWindowDidDeminiaturizeNotification", self))
        _wsSync()
    }
    public func fieldEditor(_ create: Bool, for object: Any?) -> NSText? { return nil }
    public func endEditing(for object: Any?) {}

    open func sendEvent(_ event: NSEvent) {
        event.windowRef = self
        switch event.type {
        case .leftMouseDown, .rightMouseDown, .otherMouseDown, .leftMouseUp, .rightMouseUp, .otherMouseUp, .leftMouseDragged, .rightMouseDragged, .mouseMoved:
            let p = event.location
            guard let hit = contentView.hitTestWindowPoint(p) else { return }
            if event.type == .leftMouseDown || event.type == .rightMouseDown {
                if hit.acceptsFirstResponder { _ = makeFirstResponder(hit) }
            }
            switch event.type {
            case .leftMouseDown, .otherMouseDown: hit.mouseDown(with: event)
            case .rightMouseDown: hit.rightMouseDown(with: event)
            case .leftMouseUp, .otherMouseUp: hit.mouseUp(with: event)
            case .rightMouseUp: hit.rightMouseUp(with: event)
            case .leftMouseDragged, .rightMouseDragged: hit.mouseDragged(with: event)
            case .mouseMoved: hit.mouseMoved(with: event)
            default: break
            }
        case .keyDown:
            if (firstResponder ?? contentView).performKeyEquivalent(with: event) { return }
            (firstResponder ?? contentView).keyDown(with: event)
        case .keyUp:
            (firstResponder ?? contentView).keyUp(with: event)
        case .flagsChanged:
            (firstResponder ?? contentView).flagsChanged(with: event)
        case .scrollWheel:
            let p = event.location
            if let hit = contentView.hitTestWindowPoint(p) { hit.scrollWheel(with: event) } else { contentView.scrollWheel(with: event) }
        default:
            break
        }
    }
    open override func performKeyEquivalent(with event: NSEvent) -> Bool {
        if let m = NSApplication.sharedApplication().mainMenu, m.performKeyEquivalent(event) { return true }
        return contentView.performKeyEquivalent(with: event)
    }

    /// Headless snapshot: renders the content view hierarchy into a bitmap
    /// CGContext and returns the recording context.
    public func snapshot() -> CGContext {
        let ctx = CGContext(width: Int(frame.size.width), height: Int(frame.size.height))
        contentView.renderInto(ctx)
        return ctx
    }

    public enum ButtonKind: Int {
        case closeButton = 0, miniaturizeButton = 1, zoomButton = 2
    }
    /// Standard window buttons (close/minimize/zoom). Created lazily and laid
    /// out over the drawn traffic lights so they are real, clickable controls.
    public func standardWindowButton(_ kind: NSWindow.ButtonKind) -> NSButton? {
        if _standardButtons.isEmpty {
            let specs: [(NSWindow.ButtonKind, String, String)] = [
                (.closeButton, "close", "_trafficClose:"),
                (.miniaturizeButton, "miniaturize", "_trafficMiniaturize:"),
                (.zoomButton, "zoom", "_trafficZoom:"),
            ]
            let titleH: CGFloat = 28.0
            let d: CGFloat = 12.0
            for (i, spec) in specs.enumerated() {
                let b = NSButton()
                b.title = ""
                b.isBordered = false
                b.bezelStyle = 0
                let x = 10.0 + CGFloat(i) * (d + 6.0)
                b.frame = CGRect(x: x - 2.0, y: frame.size.height - titleH + (titleH - d) / 2.0 - 2.0, width: d + 4.0, height: d + 4.0)
                b.target = self
                b.action = spec.2
                _standardButtons[spec.0] = b
            }
        }
        return _standardButtons[kind]
    }
    public var standardButtons: [NSButton] {
        return [NSWindow.ButtonKind.closeButton, .miniaturizeButton, .zoomButton].compactMap { standardWindowButton($0) }
    }
    @objc public func _trafficClose(_ sender: AnyObject?) { close() }
    @objc public func _trafficMiniaturize(_ sender: AnyObject?) { miniaturize(sender) }
    @objc public func _trafficZoom(_ sender: AnyObject?) { toggleFullScreen(sender) }

    /// Classic macOS window chrome: title bar with the three traffic-light
    /// buttons (close = red, minimize = yellow, zoom = green).
    public func drawTitleBar(in ctx: CGContext, titleBarHeight: CGFloat = 28) {
        let w = frame.size.width
        let y: CGFloat = 0
        // Title bar background (light gray, slightly darker than content).
        ctx.setFillColor(CGColor(red: 0.92, green: 0.92, blue: 0.92, alpha: 1))
        ctx.fill(CGRect(x: 0, y: y, width: w, height: titleBarHeight))
        // Hairline separator.
        ctx.setFillColor(CGColor(red: 0.78, green: 0.78, blue: 0.78, alpha: 1))
        ctx.fill(CGRect(x: 0, y: y + titleBarHeight - 1, width: w, height: 1))
        // Traffic lights: red (close), yellow (minimize), green (zoom).
        let d: CGFloat = 12
        let cy = y + (titleBarHeight - d) / 2
        let colors: [(CGFloat, CGFloat, CGFloat)] = [
            (1.0, 0.373, 0.341),   // #FF5F57
            (0.996, 0.737, 0.180), // #FEBC2E
            (0.157, 0.784, 0.251), // #28C840
        ]
        for (i, c) in colors.enumerated() {
            let x = 10.0 + CGFloat(i) * (d + 6.0)
            ctx.setFillColor(CGColor(red: c.0, green: c.1, blue: c.2, alpha: 1))
            ctx.fillEllipse(in: CGRect(x: x, y: cy, width: d, height: d))
            // Subtle darker rim for the glass-button look.
            ctx.setStrokeColor(CGColor(red: c.0 * 0.72, green: c.1 * 0.72, blue: c.2 * 0.72, alpha: 1))
            ctx.setLineWidth(1)
            ctx.strokeEllipse(in: CGRect(x: x, y: cy, width: d, height: d))
        }
        // Title text (centered).
        let f = NSFont.systemFontOfSize(13)
        let tw = f.width(of: title)
        ctx.drawText(title, at: CGPoint(x: (w - tw) / 2, y: y + (titleBarHeight - f.lineHeight) / 2),
                     fontSize: 13, color: CGColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1))
    }

    /// Full-window snapshot including the title bar and traffic lights.
    public func snapshotWindow() -> CGContext {
        let ctx = CGContext(width: Int(frame.size.width), height: Int(frame.size.height))
        drawTitleBar(in: ctx)
        // Content sits below the title bar.
        ctx.saveGState()
        ctx.translateBy(x: 0, y: 0)
        contentView.renderInto(ctx)
        ctx.restoreGState()
        return ctx
    }
    @objc(standardWindowButton:) public class func standardWindowButton(_ b: Int) -> NSButton? { let x = NSButton(); x.title = ""; return x }
    @objc(standardWindowButton:forStyleMask:) public class func standardWindowButton(_ b: Int, forStyleMask mask: Int) -> NSButton? { let x = NSButton(); x.title = ""; return x }
}

extension NSView {
    fileprivate func propagateWindowPublic(_ w: NSWindow?) {
        window = w
        for v in subviews { v.propagateWindowPublic(w) }
    }
}

@objc(NSWindowController)
open class NSWindowController: NSResponder {
    public var window: NSWindow? = nil
    public override init() { super.init() }
    public init(window: NSWindow?) {
        self.window = window
        super.init()
    }
    public init(windowNibName: String) { super.init() }
    public func showWindow(_ sender: AnyObject?) { window?.makeKeyAndOrderFront(sender) }
    public func windowValue() -> NSWindow? { return window }
    public func close() { window?.close() }
    public var document: AnyObject? = nil
}

// =====================================================================
// Menus
// =====================================================================

@objc(NSMenu)
open class NSMenu: NSObject {
    public var title: String = ""
    public var items: [NSMenuItem] = []
    public var autoenablesItems: Bool = true
    public weak var delegate: (any NSMenuDelegate)? = nil
    public override init() { super.init() }
    @objc(initWithTitle:) public init(title: String) { self.title = title; super.init() }
    @objc(addItem:) public func addItem(_ item: NSMenuItem) { items.append(item) }
    @objc(addItemWithTitle:action:keyEquivalent:)
    public func addItemWithTitle(_ title: String, action: String?, keyEquivalent: String) -> NSMenuItem {
        let it = NSMenuItem(title: title, action: action, keyEquivalent: keyEquivalent)
        items.append(it)
        return it
    }
    public func insertItem(_ item: NSMenuItem, at index: Int) {
        if index >= 0 && index <= items.count { items.insert(item, at: index) } else { items.append(item) }
    }
    public func removeAllItems() { items.removeAll() }
    public func removeItem(_ item: NSMenuItem) { items.removeAll { $0 === item } }
    public func removeItem(at index: Int) { if index >= 0 && index < items.count { items.remove(at: index) } }
    public func numberOfItems() -> Int { return items.count }
    public func itemAt(_ i: Int) -> NSMenuItem? { return i >= 0 && i < items.count ? items[i] : nil }
    public func item(withTitle title: String) -> NSMenuItem? { return items.first { $0.title == title } }
    public func update() {}
    open func performKeyEquivalent(_ event: NSEvent) -> Bool {
        let chars = (event.charactersIgnoringModifiers ?? "").lowercased()
        for it in items {
            if !it.keyEquivalent.isEmpty && it.keyEquivalent.lowercased() == chars && it.isEnabled {
                if event.modifierFlags.contains(.command) {
                    if let sub = it.submenu, sub.performKeyEquivalent(event) { return true }
                    if let t = it.target {
                        if _responds(t, it.action ?? "") { _ = _sendSelector(t, it.action ?? "", it); return true }
                    } else if NSApplication.sharedApplication().sendAction(it.action, to: nil, from: it) {
                        return true
                    }
                    if it.action == "terminate:" { NSApplication.sharedApplication().terminate(nil); return true }
                }
            }
            if let sub = it.submenu, sub.performKeyEquivalent(event) { return true }
        }
        return false
    }
}

@objc(NSMenuItem)
open class NSMenuItem: NSObject {
    public var title: String = ""
    public var action: String? = nil
    public var keyEquivalent: String = ""
    public var keyEquivalentModifierMask: NSEvent.ModifierFlags = [.command]
    public var submenu: NSMenu? = nil
    public var target: AnyObject? = nil
    public var isEnabled: Bool = true
    public var state: Int = 0
    public var isSeparatorItem: Bool = false
    public var tag: Int = 0
    public var representedObject: AnyObject? = nil
    public override init() { super.init() }
    @objc(initWithTitle:action:keyEquivalent:)
    public init(title: String, action: String?, keyEquivalent: String) {
        self.title = title; self.action = action; self.keyEquivalent = keyEquivalent
        super.init()
    }
    public class func separator() -> NSMenuItem {
        let it = NSMenuItem()
        it.isSeparatorItem = true
        return it
    }
    @objc(separatorItem) public class func separatorItem() -> NSMenuItem {
        return separator()
    }
    public func setState(_ s: Int) { state = s }
    public func setEnabled(_ e: Bool) { isEnabled = e }
}

// =====================================================================
// NSAlert
// =====================================================================

@objc(NSAlert)
open class NSAlert: NSObject {
    public var messageText: String = ""
    public var informativeText: String = ""
    public var buttons: [NSButton] = []
    public var alertStyle: Int = 0
    public var accessoryView: NSView? = nil
    public var suppressionButton: NSButton? = nil
    public var showsSuppressionButton: Bool = false
    public override init() { super.init() }
    public class func alertWithMessageText(_ title: String, defaultButton: String?, alternateButton: String?, otherButton: String?, informativeTextWithFormat: String?) -> NSAlert {
        let a = NSAlert()
        a.messageText = title
        if let d = defaultButton { _ = a.addButtonWithTitle(d) }
        if let x = alternateButton { _ = a.addButtonWithTitle(x) }
        if let o = otherButton { _ = a.addButtonWithTitle(o) }
        a.informativeText = informativeTextWithFormat ?? ""
        return a
    }
    public func setMessageText(_ s: String) { messageText = s }
    public func setInformativeText(_ s: String) { informativeText = s }
    public func addButtonWithTitle(_ s: String) -> NSButton {
        let b = NSButton.buttonWithTitle(s, target: nil, action: nil)
        buttons.append(b)
        return b
    }
    public func runModal() -> Int { return 1 }
    public func beginSheetModal(for window: NSWindow?, completionHandler handler: ((Int) -> Void)?) { handler?(1) }
    public func messageTextString() -> String { return messageText }
    public func buttonCount() -> Int { return buttons.count }
    public func setAlertStyle(_ s: Int) { alertStyle = s }
    public func setAccessoryView(_ v: NSView?) { accessoryView = v }
    public func layout() {}
}

// =====================================================================
// NSString / NSAttributedString drawing + measurement (AppKit additions)
// =====================================================================

extension NSAttributedString {
    public func _nsFont() -> NSFont {
        if let d = runs.first?.1, let f = d.objectForKey(NSString(utf8String: NSAttributedStringKey.font)) as? NSFont { return f }
        return NSFont.systemFontOfSize(13)
    }
    public func _nsColor() -> NSColor {
        if let d = runs.first?.1, let c = d.objectForKey(NSString(utf8String: NSAttributedStringKey.foregroundColor)) as? NSColor { return c }
        return NSColor.labelColor
    }
    public func size() -> CGSize {
        let f = _nsFont()
        return CGSize(width: f.width(of: stringValue), height: f.lineHeight)
    }
    public func draw(at point: CGPoint) {
        guard let ctx = NSGraphicsContext.current()?.cg else { return }
        let f = _nsFont()
        ctx.drawAttributedText(stringValue, at: point, fontSize: f.pointSize, color: _nsColor().cgColorValue)
    }
    public func draw(in rect: CGRect) {
        guard let ctx = NSGraphicsContext.current()?.cg else { return }
        let f = _nsFont()
        ctx.drawText(stringValue, in: rect, fontSize: f.pointSize, color: _nsColor().cgColorValue)
    }
    public func draw(with rect: CGRect, options: Int = 0) { draw(in: rect) }
}

extension NSString {
    public func size(withAttributes attrs: NSDictionary?) -> CGSize {
        var f = NSFont.systemFontOfSize(13)
        if let a = attrs, let fo = a.objectForKey(NSString(utf8String: NSAttributedStringKey.font)) as? NSFont { f = fo }
        let s = String(cString: utf8String!)
        return CGSize(width: f.width(of: s), height: f.lineHeight)
    }
    public func draw(at point: CGPoint, withAttributes attrs: NSDictionary?) {
        guard let ctx = NSGraphicsContext.current()?.cg else { return }
        var f = NSFont.systemFontOfSize(13)
        var c = NSColor.labelColor
        if let a = attrs {
            if let fo = a.objectForKey(NSString(utf8String: NSAttributedStringKey.font)) as? NSFont { f = fo }
            if let co = a.objectForKey(NSString(utf8String: NSAttributedStringKey.foregroundColor)) as? NSColor { c = co }
        }
        let s = String(cString: utf8String!)
        ctx.drawText(s, at: point, fontSize: f.pointSize, color: c.cgColorValue)
    }
    public func draw(in rect: CGRect, withAttributes attrs: NSDictionary?) {
        guard let ctx = NSGraphicsContext.current()?.cg else { return }
        var f = NSFont.systemFontOfSize(13)
        var c = NSColor.labelColor
        if let a = attrs {
            if let fo = a.objectForKey(NSString(utf8String: NSAttributedStringKey.font)) as? NSFont { f = fo }
            if let co = a.objectForKey(NSString(utf8String: NSAttributedStringKey.foregroundColor)) as? NSColor { c = co }
        }
        let s = String(cString: utf8String!)
        ctx.drawText(s, in: rect, fontSize: f.pointSize, color: c.cgColorValue)
    }
}

// =====================================================================
// Objective-C selector helpers (internal)
// =====================================================================

@_silgen_name("dw_objc_msg1")
func dw_objc_msg1(_ obj: UnsafeRawPointer?, _ sel: UnsafePointer<CChar>?, _ a0: UnsafeRawPointer?) -> UnsafeRawPointer?

func _responds(_ target: AnyObject, _ name: String) -> Bool {
    let raw = UnsafeRawPointer(Unmanaged.passUnretained(target).toOpaque())
    let sel = name + "\0"
    let rs = "respondsToSelector:\0"
    let r = sel.withCString { sp in
        rs.withCString { rp in
            dw_objc_msg1(raw, rp, UnsafeRawPointer(sp))
        }
    }
    return r != nil
}

func _sendSelector(_ target: AnyObject, _ name: String, _ arg: AnyObject? = nil) -> UnsafeRawPointer? {
    let raw = UnsafeRawPointer(Unmanaged.passUnretained(target).toOpaque())
    let sel = name + "\0"
    let a = arg.map { UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque()) }
    return sel.withCString { p in dw_objc_msg1(raw, p, a) }
}

func _safeSendSelector(_ target: AnyObject?, _ name: String, _ arg: AnyObject? = nil) -> UnsafeRawPointer? {
    guard let target else { return nil }
    if !_responds(target, name) { return nil }
    return _sendSelector(target, name, arg)
}

// P1.0: ObjC-selector entry points for AppKit classes, kept in extensions so
// the classes' existing Swift vtable layouts stay ABI-compatible with
// prebuilt clients (extension methods are appended after the class's own
// vtable entries).
// Keep class-level AppKit additions in extensions (not in the class body) so
// the prebuilt clients' Swift metadata/vtable expectations stay valid.
extension NSWorkspace {
    @objc(sharedWorkspace) public class func sharedWorkspaceObjc() -> NSWorkspace { return sharedWorkspace() }
}

extension NSMenu {
    @objc(setDelegate:) public func setDelegate(_ d: AnyObject?) { delegate = d as? NSMenuDelegate }
    @objc(delegate) public func delegateValue() -> AnyObject? { return delegate }
}
extension NSMenuItem {
    @objc(setTarget:) public func setTarget(_ t: AnyObject?) { target = t }
    @objc(setAction:) public func setAction(_ a: String?) { action = a }
    @objc(setSubmenu:) public func setSubmenu(_ m: NSMenu) { submenu = m }
}
extension NSImage {
    @objc(initWithNamed:) public convenience init?(namedObjc name: String) { self.init(named: name) }
    @objc(imageNamed:) public class func imageNamed(_ name: String) -> NSImage? { return NSImage(named: name) }
}
extension NSButton {
    @objc(setBezelStyle:) public func setBezelStyle(_ s: Int) { bezelStyle = s }
    @objc(setImagePosition:) public func setImagePosition(_ p: Int) { imagePosition = p }
    @objc(setBordered:) public func setBorderedObjc(_ b: Bool) { isBordered = b }
}

// P1.0: ObjC-selector entry points for window/view-controller assembly
// (kept in extensions so the classes' Swift vtables stay unchanged).
extension NSWindow {
    @objc(setMovableByWindowBackground:) public func setMovableByWindowBackground(_ v: Bool) { _dwWindowFlagStore["movableByWindowBackground" + _dwWKey] = v }
    @objc(setMovable:) public func setMovable(_ v: Bool) { _dwWindowFlagStore["movable" + _dwWKey] = v }
    @objc(setOpaque:) public func setOpaque(_ v: Bool) { isOpaque = v }
    @objc(setAcceptsMouseMovedEvents:) public func setAcceptsMouseMovedEvents(_ v: Bool) { _dwWindowFlagStore["acceptsMouseMovedEvents" + _dwWKey] = v }
    @objc(setIgnoresMouseEvents:) public func setIgnoresMouseEvents(_ v: Bool) { _dwWindowFlagStore["ignoresMouseEvents" + _dwWKey] = v }
    @objc(setRestorable:) public func setRestorable(_ v: Bool) { _dwWindowFlagStore["restorable" + _dwWKey] = v }
    @objc(setSharingType:) public func setSharingType(_ t: Int) { _dwWindowFlagStore["sharingType" + _dwWKey] = t }
    @objc(setAnimationBehavior:) public func setAnimationBehavior(_ b: Int) { _dwWindowFlagStore["animationBehavior" + _dwWKey] = b }
    @objc(setTabbingMode:) public func setTabbingMode(_ m: Int) { _dwWindowFlagStore["tabbingMode" + _dwWKey] = m }
    @objc(setWindowController:) public func setWindowController(_ c: AnyObject?) { _dwWindowFlagStore["windowController" + _dwWKey] = c }
    @objc(setAlphaValue:) public func setAlphaValue(_ v: CGFloat) { _dwWindowFlagStore["alphaValue" + _dwWKey] = v }
    @objc(setHidesOnDeactivate:) public func setHidesOnDeactivate(_ v: Bool) { _dwWindowFlagStore["hidesOnDeactivate" + _dwWKey] = v }
    @objc(setCanHide:) public func setCanHide(_ v: Bool) { _dwWindowFlagStore["canHide" + _dwWKey] = v }
    @objc(setExcludedFromWindowsMenu:) public func setExcludedFromWindowsMenu(_ v: Bool) { _dwWindowFlagStore["excludedFromWindowsMenu" + _dwWKey] = v }
    @objc(setAutorecalculatesKeyViewLoop:) public func setAutorecalculatesKeyViewLoop(_ v: Bool) { _dwWindowFlagStore["autorecalculatesKeyViewLoop" + _dwWKey] = v }
    @objc(setRepresentedURL:) public func setRepresentedURL(_ u: AnyObject?) { _dwWindowFlagStore["representedURL" + _dwWKey] = u }
    @objc(setRepresentedFilename:) public func setRepresentedFilename(_ s: String) { _dwWindowFlagStore["representedFilename" + _dwWKey] = s }
    @objc(setDocumentEdited:) public func setDocumentEdited(_ v: Bool) { _dwWindowFlagStore["documentEdited" + _dwWKey] = v }
    @objc(setBackingType:) public func setBackingType(_ t: Int) { _dwWindowFlagStore["backingType" + _dwWKey] = t }
    @objc(setDepthLimit:) public func setDepthLimit(_ d: Int) { _dwWindowFlagStore["depthLimit" + _dwWKey] = d }
    @objc(setPreferredBackingLocation:) public func setPreferredBackingLocation(_ l: Int) { _dwWindowFlagStore["preferredBackingLocation" + _dwWKey] = l }
    @objc(setOneShot:) public func setOneShot(_ v: Bool) { _dwWindowFlagStore["oneShot" + _dwWKey] = v }
    @objc(setDisplaysWhenScreenProfileChanges:) public func setDisplaysWhenScreenProfileChanges(_ v: Bool) { _dwWindowFlagStore["displaysWhenScreenProfileChanges" + _dwWKey] = v }
    @objc(setColorSpace:) public func setColorSpace(_ c: AnyObject?) { _dwWindowFlagStore["colorSpace" + _dwWKey] = c }
    @objc(setTitled:) public func setTitled(_ v: Bool) { _dwWindowFlagStore["titled" + _dwWKey] = v }
    @objc(setClosable:) public func setClosable(_ v: Bool) { _dwWindowFlagStore["closable" + _dwWKey] = v }
    @objc(setMiniaturizable:) public func setMiniaturizable(_ v: Bool) { _dwWindowFlagStore["miniaturizable" + _dwWKey] = v }
    @objc(setResizable:) public func setResizable(_ v: Bool) { _dwWindowFlagStore["resizable" + _dwWKey] = v }
    @objc(setFullScreen:) public func setFullScreen(_ v: Bool) { _dwWindowFlagStore["fullScreen" + _dwWKey] = v }
    @objc(showWindow:) public func showWindowSel(_ sender: AnyObject?) { makeKeyAndOrderFront(sender) }
    @objc(performClose:) public func performClose(_ sender: AnyObject?) { close() }
    @objc(performMiniaturize:) public func performMiniaturize(_ sender: AnyObject?) { miniaturize(sender) }
    @objc(setTitlebarAppearsTransparent:) public func setTitlebarAppearsTransparent(_ v: Bool) { titlebarAppearsTransparent = v }
    @objc(setTitleVisibility:) public func setTitleVisibility(_ v: Int) { titleVisibility = v }
    @objc(setContentViewController:) public func setContentViewController(_ vc: AnyObject?) { _dwWindowContentVCStore[UInt(bitPattern: UnsafeRawPointer(Unmanaged.passUnretained(self).toOpaque()))] = vc }
}
nonisolated(unsafe) private var _dwWindowContentVCStore: [UInt: AnyObject] = [:]

extension NSWindowController {
    @objc(initWithWindow:) public convenience init(windowObjc window: NSWindow?) { self.init(window: window) }
    @objc(initWithWindowNibName:) public convenience init(windowNibNameObjc name: String) { self.init(windowNibName: name) }
    @objc(window) public func windowValueObjc() -> NSWindow? { return window }
    @objc(setWindow:) public func setWindow(_ w: NSWindow?) { window = w }
    @objc(showWindow:) public func showWindowObjc(_ sender: AnyObject?) { showWindow(sender) }
    @objc(close) public func closeObjc() { close() }
    @objc(document) public func documentValue() -> AnyObject? { return document }
    @objc(setDocument:) public func setDocument(_ d: AnyObject?) { document = d }
}

// P1.0: NSWindow selectors not yet implemented as Swift methods (kept in an
// extension so the class vtable layout is unchanged).
private extension NSWindow {
    var _dwWKey: String { return String(UInt(bitPattern: UnsafeRawPointer(Unmanaged.passUnretained(self).toOpaque())), radix: 16) }
}
nonisolated(unsafe) private var _dwWindowFlagStore: [String: Any] = [:]
nonisolated(unsafe) private var _dwWindowSizeStore: [String: CGSize] = [:]
extension NSWindow {
}

// P1.0: NSMenu setters used by AppKit/SwiftUI menu assembly (kept in an
// extension so the class vtable layout stays unchanged).
extension NSMenu {
    @objc(setAutoenablesItems:) public func setAutoenablesItems(_ v: Bool) { autoenablesItems = v }
    @objc(autoenablesItems) public func autoenablesItemsValue() -> Bool { return autoenablesItems }
    @objc(setTitle:) public func setTitle(_ t: String) { title = t }
    @objc(setMinimumWidth:) public func setMinimumWidth(_ w: CGFloat) {}
    @objc(setShowsStateColumn:) public func setShowsStateColumn(_ v: Bool) {}
    @objc(setUserInterfaceLayoutDirection:) public func setUserInterfaceLayoutDirection(_ d: Int) {}
    @objc(setFont:) public func setFont(_ f: NSFont?) {}
}

// P1.0: NSMenu itemArray (ObjC array of NSMenuItem) for Apple-built callers.
extension NSMenu {
    @objc(itemArray) public func itemArrayValue() -> NSArray {
        let arr = NSArray()
        for it in items { arr.addObject(it) }
        return arr
    }
    @objc(setItemArray:) public func setItemArray(_ arr: NSArray?) {}
    @objc(insertItem:atIndex:) public func insertItemObjc(_ item: NSMenuItem, at index: Int) {
        if index >= 0 && index <= items.count { items.insert(item, at: index) } else { items.append(item) }
    }
    @objc(insertItem:at:) public func insertItemObjc2(_ item: NSMenuItem, at index: Int) {
        insertItemObjc(item, at: index)
    }
    @objc(setSubmenu:) public func setSubmenu(_ m: NSMenu?) {}
    @objc(submenu) public func submenuValue() -> NSMenu? { return nil }
    @objc(update) public func updateMenu() {}
    @objc(indexOfItem:) public func indexOfItem(_ item: NSMenuItem) -> Int {
        for (i, it) in items.enumerated() where it === item { return i }
        return -1
    }
    @objc(itemAtIndex:) public func itemAtIndex(_ i: Int) -> NSMenuItem? {
        return (i >= 0 && i < items.count) ? items[i] : nil
    }
    @objc(removeItem:) public func removeItemObjc(_ item: NSMenuItem) { items.removeAll { $0 === item } }
    @objc(removeItemAtIndex:) public func removeItemAtIndex(_ i: Int) { if i >= 0 && i < items.count { items.remove(at: i) } }
    @objc(numberOfItems) public func numberOfItemsValue() -> Int { return items.count }
    @objc(setSubmenu:forItem:) public func setSubmenuForItem(_ m: NSMenu?, for item: NSMenuItem) { item.submenu = m }
}

// P1.0: NSImage symbol / system image constructors (SF Symbols).  The symbol
// image is an empty 24x24 image carrying the symbol name.
extension NSImage {
    @objc(imageWithSystemSymbolName:accessibilityDescription:)
    public class func imageWithSystemSymbolName(_ name: String, accessibilityDescription: String?) -> NSImage? {
        let img = NSImage(size: CGSize(width: 24, height: 24))
        img.setSymbolName(name)
        return img
    }
    @objc(imageWithSystemSymbolName:withConfiguration:)
    public class func imageWithSystemSymbolName(_ name: String, withConfiguration cfg: AnyObject?) -> NSImage? {
        return imageWithSystemSymbolName(name, accessibilityDescription: nil)
    }
    @objc public func setSymbolName(_ n: String) { _dwSymbolNameStore[UInt(bitPattern: UnsafeRawPointer(Unmanaged.passUnretained(self).toOpaque()))] = n }
    @objc public func symbolName() -> String? { return _dwSymbolNameStore[UInt(bitPattern: UnsafeRawPointer(Unmanaged.passUnretained(self).toOpaque()))] }
}
nonisolated(unsafe) private var _dwSymbolNameStore: [UInt: String] = [:]

// P1.0: NSView ObjC selectors used by SwiftUI/AppKit window assembly (kept
// in an extension so the class vtable layout stays unchanged; subclasses
// inherit them).
extension NSView {
    @objc(setHidden:) public func setHidden(_ v: Bool) { isHidden = v }
    @objc(hidden) public func hiddenValue() -> Bool { return isHidden }
    @objc(setWantsLayer:) public func setWantsLayer(_ v: Bool) { wantsLayer = v }
    @objc(setLayer:) public func setLayer(_ l: AnyObject?) { layer = l as? CALayer }
    @objc(setNeedsDisplay:) public func setNeedsDisplay(_ v: Bool) { needsDisplay = v }
    @objc(setNeedsLayout:) public func setNeedsLayout(_ v: Bool) { needsLayout = v }
    @objc(setAutoresizingMask:) public func setAutoresizingMask(_ m: Int) { autoresizingMask = m }
    @objc(setIdentifier:) public func setIdentifier(_ i: String?) {}
}
extension NSMenuItem {
    @objc(setRepresentedObject:) public func setRepresentedObject(_ o: AnyObject?) { representedObject = o }
    @objc(setTag:) public func setTag(_ t: Int) { tag = t }
    @objc(tag) public func tagValue() -> Int { return tag }
    @objc(setTitle:) public func setTitle(_ t: String) { title = t }
    @objc(title) public func titleValue() -> String { return title }
    @objc(setKeyEquivalent:) public func setKeyEquivalent(_ k: String) { keyEquivalent = k }
    @objc(setKeyEquivalentModifierMask:) public func setKeyEquivalentModifierMask(_ m: Int) { keyEquivalentModifierMask = NSEvent.ModifierFlags(rawValue: UInt(m)) }
    @objc(setToolTip:) public func setToolTip(_ t: String?) {}
    @objc(setImage:) public func setImage(_ i: NSImage?) {}
    @objc(setOnStateImage:) public func setOnStateImage(_ i: NSImage?) {}
    @objc(setOffStateImage:) public func setOffStateImage(_ i: NSImage?) {}
    @objc(setMixedStateImage:) public func setMixedStateImage(_ i: NSImage?) {}
    @objc(setIndentationLevel:) public func setIndentationLevel(_ n: Int) {}
    @objc(setAttributedTitle:) public func setAttributedTitle(_ t: String?) {}
    @objc(setAllowsKeyEquivalentWhenHidden:) public func setAllowsKeyEquivalentWhenHidden(_ v: Bool) {}
}
