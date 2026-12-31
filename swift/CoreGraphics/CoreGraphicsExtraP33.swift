// P27.24: CoreGraphics remaining global functions / members.

import Foundation
import CoreGraphics

public typealias boolean_t = Bool
public typealias CFPropertyList = AnyObject
public typealias UniChar = UInt16
public typealias CFMutableData = NSMutableData
public typealias CFAllocator = AnyObject
public typealias CFMachPort = OpaquePointer
public typealias CFDate = Date

public func CGAssociateMouseAndMouseCursorPosition(_ connected: boolean_t) -> CGError { fatalError() }
public extension CGColorSpace {
    func copyPropertyList() -> CFPropertyList? { fatalError() }
}
public func CGConfigureDisplayStereoOperation(_ config: CGDisplayConfigRef?, _ display: CGDirectDisplayID, _ stereo: boolean_t, _ forceBlueLine: boolean_t) -> CGError { fatalError() }
public extension CGContext {
    func addCurve(to end: CGPoint, control1: CGPoint, control2: CGPoint) { addCurve(to: end, controlPoint1: control1, controlPoint2: control2) }
    /// Mark the current path as even-odd (used by clip(using: .evenOdd) /
    /// fillPath(using:)).  Lives in an extension on purpose: adding a method
    /// to the CGContext class body changes its vtable and breaks prebuilt
    /// binaries (tests/ui/app.swift.macho).
    func _dwSetFillRuleEvenOdd() {
        ops.append(CGContextOp(name: "setFillRule", args: [1], label: ""))
    }
    /// Append a recorded op without adding methods to the class body.
    func _dwAppendOp(_ name: String, _ args: [CGFloat], _ label: String = "") {
        ops.append(CGContextOp(name: name, args: args, label: label))
    }
    /// Replay a CGShading: linear → drawLinearGradient, radial → drawRadialGradient.
    func drawShading(_ shading: CGShading) {
        guard let g = shading.gradient else { return }
        let locs = g.locations ?? (0..<g.colors.count).map { CGFloat($0) / CGFloat(max(1, g.colors.count - 1)) }
        if shading.isRadial {
            drawRadialGradient(colors: g.colors, locations: locs, startCenter: shading.start, startRadius: shading.startRadius, endCenter: shading.end, endRadius: shading.endRadius)
        } else {
            drawLinearGradient(colors: g.colors, locations: locs, start: shading.start, end: shading.end)
        }
    }
    func setFont(_ font: CGFont) {
        var lbl = ""
        if let ps = font.postScriptName { lbl = ps.utf8String.map { String(cString: $0) } ?? "" }
        _dwAppendOp("setFont", [], lbl)
    }
    func setFontSize(_ size: CGFloat) { _dwAppendOp("setFontSize", [size]) }
    func showGlyphs(_ glyphs: [CGGlyph], at positions: [CGPoint]) {
        var a: [CGFloat] = []
        for p in positions { a.append(p.x); a.append(p.y) }
        let lbl = glyphs.map { String($0) }.joined(separator: ",")
        _dwAppendOp("showGlyphs", a, lbl)
    }
    func strokeLineSegments(between points: [CGPoint]) {
        var i = 0
        while i + 1 < points.count {
            beginPath(); move(to: points[i]); addLine(to: points[i + 1]); strokePath()
            i += 2
        }
    }
    var currentPointOfPath: CGPoint {
        // Last moveTo/addLineTo coordinate in the recorded ops (reverse scan).
        for op in ops.reversed() {
            if (op.name == "moveTo" || op.name == "addLineTo") && op.args.count >= 2 {
                return CGPoint(x: op.args[0], y: op.args[1])
            }
            if op.name == "beginPath" { break }
        }
        return .zero
    }
    func endPDFPage() { _dwAppendOp("endPDFPage", []) }
    func setFlatness(_ flatness: CGFloat) { _dwAppendOp("setFlatness", [flatness]) }
    func setRenderingIntent(_ intent: CGColorRenderingIntent) { _dwAppendOp("setRenderingIntent", [CGFloat(intent.rawValue)]) }
    func setShouldSmoothFonts(_ v: Bool) { _dwAppendOp("setShouldSmoothFonts", [v ? 1 : 0]) }
    func setShouldSubpixelPositionFonts(_ v: Bool) { _dwAppendOp("setShouldSubpixelPositionFonts", [v ? 1 : 0]) }
    func setShouldSubpixelQuantizeFonts(_ v: Bool) { _dwAppendOp("setShouldSubpixelQuantizeFonts", [v ? 1 : 0]) }
    func setTextDrawingMode(_ mode: CGTextDrawingMode) { _dwAppendOp("setTextDrawingMode", [CGFloat(mode.rawValue)]) }
    func setFillPattern(_ pattern: CGPattern, colorComponents components: UnsafePointer<CGFloat>) { _dwAppendOp("setFillPattern", []) }
    func setStrokePattern(_ pattern: CGPattern, colorComponents components: UnsafePointer<CGFloat>) { _dwAppendOp("setStrokePattern", []) }
    /// Append a recorded op without adding methods to the class body.
}
public extension CGContext {
    func beginTransparencyLayer(in rect: CGRect, auxiliaryInfo auxInfo: CFDictionary?) { saveGState() }
}
public extension CGContext {
    func clip(using rule: CGPathFillRule = .winding) { if rule == .evenOdd { _dwSetFillRuleEvenOdd() }; clipPath() }
}
public extension CGContext {
    func draw(_ layer: CGLayer, at point: CGPoint) { fatalError() }
}
public extension CGContext {
    func draw(_ image: CGImage, in rect: CGRect, by toneMapping: CGToneMapping = .default, options: CFDictionary?) -> Bool { draw(image, in: rect); return true }
}
public extension CGContext {
    func drawPath(using mode: CGPathDrawingMode) {
        // kCGPathFill=0, kCGPathEOFill=1, kCGPathStroke=2, kCGPathFillStroke=3,
        // kCGPathEOFillStroke=4 (imported as a raw-value enum).
        let m = mode.rawValue
        if m == 1 || m == 4 { _dwSetFillRuleEvenOdd() }
        if m == 0 || m == 1 || m == 3 || m == 4 { fillPath() }
        if m == 2 || m == 3 || m == 4 { strokePath() }
    }
}
public extension CGContext {
    func fillPath(using rule: CGPathFillRule = .winding) { if rule == .evenOdd { _dwSetFillRuleEvenOdd() }; fillPath() }
}
public extension CGContext {
    func setFillColor(cyan: CGFloat, magenta: CGFloat, yellow: CGFloat, black: CGFloat, alpha: CGFloat) { let r = (1 - cyan) * (1 - black), g = (1 - magenta) * (1 - black), b = (1 - yellow) * (1 - black); setFillColor(red: r, green: g, blue: b, alpha: alpha) }
}
public extension CGContext {
    func setShadow(offset: CGSize, blur: CGFloat) { setShadow(offset: offset, blur: blur, color: nil) }
}
public extension CGContext {
    func setStrokeColor(cyan: CGFloat, magenta: CGFloat, yellow: CGFloat, black: CGFloat, alpha: CGFloat) { let r = (1 - cyan) * (1 - black), g = (1 - magenta) * (1 - black), b = (1 - yellow) * (1 - black); setStrokeColor(red: r, green: g, blue: b, alpha: alpha) }
}
public extension CGContext {
    func stroke(_ rect: CGRect, width: CGFloat) { setLineWidth(width); stroke(rect) }
}
public func CGDirectDisplayCopyCurrentMetalDevice(_ display: CGDirectDisplayID) -> AnyObject? { fatalError() }
public func CGDisplayFade(_ token: CGDisplayFadeReservationToken, _ duration: CGDisplayFadeInterval, _ startBlend: CGDisplayBlendFraction, _ endBlend: CGDisplayBlendFraction, _ redBlend: Float, _ greenBlend: Float, _ blueBlend: Float, _ synchronous: boolean_t) -> CGError { fatalError() }
public func CGDisplayIsActive(_ display: CGDirectDisplayID) -> boolean_t { fatalError() }
public func CGDisplayIsAlwaysInMirrorSet(_ display: CGDirectDisplayID) -> boolean_t { fatalError() }
public func CGDisplayIsAsleep(_ display: CGDirectDisplayID) -> boolean_t { fatalError() }
public func CGDisplayIsBuiltin(_ display: CGDirectDisplayID) -> boolean_t { fatalError() }
public func CGDisplayIsInHWMirrorSet(_ display: CGDirectDisplayID) -> boolean_t { fatalError() }
public func CGDisplayIsInMirrorSet(_ display: CGDirectDisplayID) -> boolean_t { fatalError() }
public func CGDisplayIsMain(_ display: CGDirectDisplayID) -> boolean_t { fatalError() }
public func CGDisplayIsOnline(_ display: CGDirectDisplayID) -> boolean_t { fatalError() }
public func CGDisplayIsStereo(_ display: CGDirectDisplayID) -> boolean_t { fatalError() }
public extension CGDisplayMode {
    static var typeID: CFTypeID { fatalError() }
}
public func CGDisplaySetStereoOperation(_ display: CGDirectDisplayID, _ stereo: boolean_t, _ forceBlueLine: boolean_t, _ option: CGConfigureOption) -> CGError { fatalError() }
public func CGDisplayUsesOpenGLAcceleration(_ display: CGDirectDisplayID) -> boolean_t { fatalError() }
public extension CGEvent {
    func keyboardGetUnicodeString(maxStringLength: Int, actualStringLength: UnsafeMutablePointer<Int>?, unicodeString: UnsafeMutablePointer<UniChar>?) { fatalError() }
}
public extension CGEvent {
    func keyboardSetUnicodeString(stringLength: Int, unicodeString: UnsafePointer<UniChar>?) { fatalError() }
}
public extension CGEvent {
    class func tapCreate(tap: CGEventTapLocation, place: CGEventTapPlacement, options: CGEventTapOptions, eventsOfInterest: CGEventMask, callback: CGEventTapCallBack, userInfo: UnsafeMutableRawPointer?) -> CFMachPort? { fatalError() }
}
public extension CGEvent {
    class func tapCreateForPSN(processSerialNumber: UnsafeMutableRawPointer, place: CGEventTapPlacement, options: CGEventTapOptions, eventsOfInterest: CGEventMask, callback: CGEventTapCallBack, userInfo: UnsafeMutableRawPointer?) -> CFMachPort? { fatalError() }
}
public extension CGEvent {
    class func tapCreateForPid(pid: pid_t, place: CGEventTapPlacement, options: CGEventTapOptions, eventsOfInterest: CGEventMask, callback: CGEventTapCallBack, userInfo: UnsafeMutableRawPointer?) -> CFMachPort? { fatalError() }
}
public extension CGEvent {
    class func tapEnable(tap: CFMachPort, enable: Bool) { fatalError() }
}
public extension CGEvent {
    class func tapIsEnabled(tap: CFMachPort) -> Bool { fatalError() }
}
public extension CGMutablePath {
    func addArc(center: CGPoint, radius: CGFloat, startAngle: CGFloat, endAngle: CGFloat, clockwise: Bool, transform: CGAffineTransform = .identity) { fatalError() }
}
public extension CGMutablePath {
    func addArc(tangent1End: CGPoint, tangent2End: CGPoint, radius: CGFloat, transform: CGAffineTransform = .identity) { fatalError() }
}
public extension CGMutablePath {
    func addCurve(to end: CGPoint, control1: CGPoint, control2: CGPoint, transform: CGAffineTransform = .identity) { fatalError() }
}
public extension CGMutablePath {
    func addLine(to point: CGPoint, transform: CGAffineTransform = .identity) { fatalError() }
}
public extension CGMutablePath {
    func addLines(between points: [CGPoint], transform: CGAffineTransform = .identity) { fatalError() }
}
public extension CGMutablePath {
    func addQuadCurve(to end: CGPoint, control: CGPoint, transform: CGAffineTransform = .identity) { fatalError() }
}
public extension CGMutablePath {
    func addRect(_ rect: CGRect, transform: CGAffineTransform = .identity) { fatalError() }
}
public extension CGMutablePath {
    func addRoundedRect(in rect: CGRect, cornerWidth: CGFloat, cornerHeight: CGFloat, transform: CGAffineTransform = .identity) { fatalError() }
}
public extension CGMutablePath {
    func move(to point: CGPoint, transform: CGAffineTransform = .identity) { fatalError() }
}
public func CGPDFStringCopyDate(_ string: CGPDFStringRef) -> CFDate? { fatalError() }
public extension CGPath {
    func apply(info: UnsafeMutableRawPointer?, function: CGPathApplierFunction) { fatalError() }
}
public extension CGPath {
    func copy(dashingWithPhase phase: CGFloat, lengths: [CGFloat], transform: CGAffineTransform = .identity) -> CGPath { fatalError() }
}
public extension CGPath {
    func copy(strokingWithWidth lineWidth: CGFloat, lineCap: CGLineCap, lineJoin: CGLineJoin, miterLimit: CGFloat, transform: CGAffineTransform = .identity) -> CGPath { fatalError() }
}
public extension CGPath {
    func copy(using transform: UnsafePointer<CGAffineTransform>?) -> CGPath? { fatalError() }
}
public extension CGPath {
    func mutableCopy(using transform: UnsafePointer<CGAffineTransform>?) -> CGMutablePath? { fatalError() }
}
public func CGWindowServerCreateServerPort() -> CFMachPort? { fatalError() }

public extension CGDataConsumer {
    public convenience init?(data: CFMutableData) { self.init() }
}
public extension CGEvent {
    public convenience init?(withDataAllocator allocator: CFAllocator?, data: CFData?) { self.init() }
}
