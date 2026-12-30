@_exported import Foundation
@_exported import CoreGraphics

private func _qcFloor(_ x: Double) -> Double { let t = Double(Int(x)); return t > x ? t - 1 : t }
private func _qcCos(_ x: Double) -> Double { let t = x.truncatingRemainder(dividingBy: 2 * Double.pi); let t2 = t * t; return 1 - t2 / 2 + t2 * t2 / 24 - t2 * t2 * t2 / 720 }
private func _qcSin(_ x: Double) -> Double { let t = x.truncatingRemainder(dividingBy: 2 * Double.pi); let t2 = t * t; return t * (1 - t2 / 6 + t2 * t2 / 120 - t2 * t2 * t2 / 5040) }

// =====================================================================
// QuartzCore — CALayer tree, real animation engine, shape/text/gradient/
// metal/replicator layers, CATransaction commit and CADisplayLink.
// =====================================================================

// ---- timing functions ----------------------------------------------------

public enum CAMediaTimingFunctionName: String {
    case linear = "linear"
    case easeIn = "easeIn"
    case easeOut = "easeOut"
    case easeInEaseOut = "easeInEaseOut"
    case `default` = "default"
}

@objc(CAMediaTimingFunction)
public final class CAMediaTimingFunction: NSObject {
    public let name: CAMediaTimingFunctionName
    public var controlPoints: (CGFloat, CGFloat, CGFloat, CGFloat)
    public init(name: CAMediaTimingFunctionName) {
        self.name = name
        switch name {
        case .linear: self.controlPoints = (0, 0, 1, 1)
        case .easeIn: self.controlPoints = (0.42, 0, 1, 1)
        case .easeOut: self.controlPoints = (0, 0, 0.58, 1)
        case .easeInEaseOut, .default: self.controlPoints = (0.42, 0, 0.58, 1)
        }
        super.init()
    }
    public init(controlPoints c1x: CGFloat, _ c1y: CGFloat, _ c2x: CGFloat, _ c2y: CGFloat) {
        self.name = .default
        self.controlPoints = (c1x, c1y, c2x, c2y)
        super.init()
    }
    public class func function(withName name: CAMediaTimingFunctionName) -> CAMediaTimingFunction {
        return CAMediaTimingFunction(name: name)
    }
    public class func function(withControlPoints c1x: CGFloat, _ c1y: CGFloat, _ c2x: CGFloat, _ c2y: CGFloat) -> CAMediaTimingFunction {
        return CAMediaTimingFunction(controlPoints: c1x, c1y, c2x, c2y)
    }
    /// Evaluate the cubic Bézier timing curve at time `t` (0...1) using a
    /// fixed-point solve on x(s) = t.
    public func value(at t: Double) -> Double {
        if t <= 0 { return 0 }
        if t >= 1 { return 1 }
        if name == .linear { return max(0, min(1, t)) }
        let (x1, y1, x2, y2) = (Double(controlPoints.0), Double(controlPoints.1), Double(controlPoints.2), Double(controlPoints.3))
        var lo = 0.0, hi = 1.0
        for _ in 0..<24 {
            let mid = (lo + hi) / 2
            let x = 3 * (1 - mid) * (1 - mid) * mid * x1 + 3 * (1 - mid) * mid * mid * x2 + mid * mid * mid
            if x < t { lo = mid } else { hi = mid }
        }
        let s = (lo + hi) / 2
        return 3 * (1 - s) * (1 - s) * s * y1 + 3 * (1 - s) * s * s * y2 + s * s * s
    }
}

// ---- CAAnimation hierarchy ----------------------------------------------

public protocol CAAnimationDelegate: AnyObject {
    func animationDidStart(_ anim: CAAnimation)
    func animationDidStop(_ anim: CAAnimation, finished flag: Bool)
}

@objc(CAAnimation)
open class CAAnimation: NSObject {
    public var duration: Double = 0.25
    public var beginTime: Double = 0
    public var repeatCount: Double = 0
    public var autoreverses: Bool = false
    public var timingFunction: CAMediaTimingFunction? = CAMediaTimingFunction(name: .default)
    public var removedOnCompletion: Bool = true
    public var isRemovedOnCompletion: Bool { return removedOnCompletion }
    public weak var delegate: CAAnimationDelegate?
    public var keyPath: String? = nil
    public var fromValue: Any? = nil
    public var toValue: Any? = nil
    public var byValue: Any? = nil
    public var speed: Double = 1
    public var timeOffset: Double = 0

    public override init() { super.init() }

    /// Progress (0...1) for the animation at elapsed time `t`.
    public func progress(at t: Double) -> Double {
        if duration <= 0 { return 1 }
        var local = (t - beginTime) * speed + timeOffset
        var cycles = local / duration
        if repeatCount > 0 {
            if cycles > repeatCount { cycles = repeatCount }
        }
        let frac = cycles - _qcFloor(cycles)
        var p = frac
        if repeatCount <= 0 && cycles >= 1 { p = 1 }
        if repeatCount > 0 && cycles >= repeatCount { p = 1 }
        if autoreverses {
            let cyc = _qcFloor(cycles)
            if Int(cyc) % 2 == 1 { p = 1 - p }
        }
        if let tf = timingFunction { p = tf.value(at: p) }
        return max(0, min(1, p))
    }
    /// Interpolate a scalar key path at progress `p`.
    public func value(at progress: Double) -> Double {
        let f = (fromValue as? Double) ?? (fromValue as? CGFloat).map { Double($0) } ?? 0
        let t = (toValue as? Double) ?? (toValue as? CGFloat).map { Double($0) } ?? f
        if let by = byValue as? Double { return f + (by) * progress }
        return f + (t - f) * progress
    }
    public func isActive(at t: Double) -> Bool {
        if duration <= 0 { return false }
        let total = duration * (repeatCount > 0 ? repeatCount : 1)
        return t >= beginTime && t <= beginTime + total
    }
}

open class CAPropertyAnimation: CAAnimation {
    public override init() { super.init() }
    public class func animation(withKeyPath path: String) -> CAPropertyAnimation {
        let a = CAPropertyAnimation()
        a.keyPath = path
        return a
    }
    public var isAdditive: Bool = false
    public var isCumulative: Bool = false
}

@objc(CABasicAnimation)
open class CABasicAnimation: CAPropertyAnimation {
    public override class func animation(withKeyPath path: String) -> CAPropertyAnimation {
        let a = CABasicAnimation()
        a.keyPath = path
        return a
    }
    public class func animation(withKeyPath path: String, fromValue: Any?, toValue: Any?) -> CABasicAnimation {
        let a = CABasicAnimation()
        a.keyPath = path
        a.fromValue = fromValue
        a.toValue = toValue
        return a
    }
}

public struct CAKeyframeAnimationValue {
    public var value: Any
    public var keyTime: Double?
}

open class CAKeyframeAnimation: CAPropertyAnimation {
    public var values: [Any] = []
    public var keyTimes: [Double]? = nil
    public var path: CGPath? = nil
    public var calculationMode: String = "linear"

    public override class func animation(withKeyPath path: String) -> CAPropertyAnimation {
        let a = CAKeyframeAnimation()
        a.keyPath = path
        return a
    }
    public class func animation(withKeyPath path: String, values: [Any]) -> CAKeyframeAnimation {
        let a = CAKeyframeAnimation()
        a.keyPath = path
        a.values = values
        return a
    }
    public override func value(at progress: Double) -> Double {
        if values.isEmpty { return 0 }
        let n = values.count
        let scaled = progress * Double(n - 1)
        let i0 = max(0, min(n - 1, Int(_qcFloor(scaled))))
        let i1 = max(0, min(n - 1, i0 + 1))
        let frac = scaled - Double(i0)
        func num(_ v: Any) -> Double {
            if let d = v as? Double { return d }
            if let c = v as? CGFloat { return Double(c) }
            if let f = v as? Float { return Double(f) }
            if let i = v as? Int { return Double(i) }
            return 0
        }
        let a: Double = num(values[i0]), b: Double = num(values[i1])
        return a + (b - a) * frac
    }
}

@objc(CAAnimationGroup)
open class CAAnimationGroup: CAAnimation {
    public var animations: [CAAnimation] = []
    public override init() { super.init() }
    public override func value(at progress: Double) -> Double {
        let t = progress * duration
        var out = 0.0
        for a in animations { out = a.value(at: t) }
        return out
    }
}

@objc(CATransition)
open class CATransition: CAAnimation {
    public enum TransitionType: String { case fade, moveIn, push, reveal, slide, cube, suck, oglFlip, ripple }
    public var type: String = "fade"
    public var subtype: String? = nil
    public var startProgress: CGFloat = 0
    public var endProgress: CGFloat = 1
    public override init() { super.init() }
    public class func animation() -> CATransition { return CATransition() }
}

open class CASpringAnimation: CABasicAnimation {
    public var mass: CGFloat = 1
    public var stiffness: CGFloat = 100
    public var damping: CGFloat = 10
    public var initialVelocity: CGFloat = 0
    public var settlingDuration: Double { return 0.5 }
    public override class func animation(withKeyPath path: String) -> CAPropertyAnimation {
        let a = CASpringAnimation()
        a.keyPath = path
        return a
    }
}

// ---- CALayer -------------------------------------------------------------

@objc(CALayer)
open class CALayer: NSObject {
    public var bounds: CGRect = .zero
    public var position: CGPoint = .zero
    public var anchorPoint: CGPoint = CGPoint(x: 0.5, y: 0.5)
    public var backgroundColor: CGColor? = nil
    public var borderColor: CGColor? = nil
    public var borderWidth: CGFloat = 0
    public var cornerRadius: CGFloat = 0
    public var opacity: Float = 1
    public var isHidden: Bool = false
    public var name: String = ""
    public var sublayers: [CALayer] = []
    public var superlayer: CALayer? = nil
    public var transform: CGAffineTransform = .identity
    public var masksToBounds: Bool = false
    public var contents: CGImage? = nil
    public var contentsGravity: String = "resize"
    public var shadowColor: CGColor? = nil
    public var shadowOpacity: Float = 0
    public var shadowRadius: CGFloat = 0
    public var shadowOffset: CGSize = .zero
    public var zPosition: CGFloat = 0
    public var isOpaque: Bool = false
    public var allowsEdgeAntialiasing: Bool = false
    public var presentationLayer: CALayer? = nil
    public struct ToneMapMode: RawRepresentable, Hashable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public static let automatic = ToneMapMode(rawValue: "automatic")
        public static let ifSupported = ToneMapMode(rawValue: "ifSupported")
        public static let never = ToneMapMode(rawValue: "never")
    }
    public var toneMapMode: ToneMapMode = .automatic
    public var speed: Float = 1
    public var beginTime: Double = 0
    public var delegate: AnyObject? = nil
    public var actions: [String: CAAnimation] = [:]
    public var isGeometryFlipped: Bool = false
    /// Active animations keyed by animation key.
    public var animationKeys: [String] = []
    public var animationList: [String: CAAnimation] = [:]
    public var animationClock: Double = 0

    public override init() { super.init() }
    public func presentation() -> Self? { return nil }

    /// `frame` is derived from position/bounds/anchorPoint (like real
    /// Core Animation) when set via `setFrame`, but a stored frame is kept
    /// for simple uses; setting `frame` updates bounds + position.
    private var _frameOverride: CGRect? = nil
    public var frame: CGRect {
        get {
            if let f = _frameOverride { return f }
            return CGRect(x: position.x - bounds.width * anchorPoint.x,
                          y: position.y - bounds.height * anchorPoint.y,
                          width: bounds.width, height: bounds.height)
        }
        set {
            _frameOverride = newValue
            bounds = CGRect(origin: bounds.origin, size: newValue.size)
            position = CGPoint(x: newValue.midX, y: newValue.midY)
        }
    }

    public func addSublayer(_ layer: CALayer) {
        layer.removeFromSuperlayer()
        layer.superlayer = self
        sublayers.append(layer)
    }
    public func insertSublayer(_ layer: CALayer, at index: UInt32) {
        layer.removeFromSuperlayer()
        layer.superlayer = self
        let i = min(Int(index), sublayers.count)
        sublayers.insert(layer, at: i)
    }
    public func insertSublayer(_ layer: CALayer, below sibling: CALayer?) {
        layer.removeFromSuperlayer()
        layer.superlayer = self
        if let s = sibling, let i = sublayers.firstIndex(where: { $0 === s }) { sublayers.insert(layer, at: i) }
        else { sublayers.insert(layer, at: 0) }
    }
    public func insertSublayer(_ layer: CALayer, above sibling: CALayer?) {
        layer.removeFromSuperlayer()
        layer.superlayer = self
        if let s = sibling, let i = sublayers.firstIndex(where: { $0 === s }) { sublayers.insert(layer, at: i + 1) }
        else { sublayers.append(layer) }
    }
    public func removeFromSuperlayer() {
        if let s = superlayer { s.sublayers.removeAll { $0 === self } }
        superlayer = nil
    }
    public func removeAllSublayers() {
        for l in sublayers { l.superlayer = nil }
        sublayers.removeAll()
    }
    public func setNeedsDisplay() {}
    public func displayIfNeeded() {}
    public func layoutIfNeeded() {}
    public func setNeedsLayout() {}
    public func render(in ctx: CGContext) { _render(in: ctx, time: animationClock) }

    /// Render the layer (and its active animations at `time`) into `ctx`.
    public func render(in ctx: CGContext, at time: Double) {
        _render(in: ctx, time: time)
    }

    // ---- animations ----
    public func add(_ anim: CAAnimation, forKey key: String?) {
        let k = key ?? "anim\(animationList.count)"
        anim.delegate?.animationDidStart(anim)
        animationList[k] = anim
        if !animationKeys.contains(k) { animationKeys.append(k) }
    }
    public func animation(forKey key: String) -> CAAnimation? { return animationList[key] }
    public func removeAnimation(forKey key: String) {
        if let a = animationList.removeValue(forKey: key) {
            animationKeys.removeAll { $0 == key }
            a.delegate?.animationDidStop(a, finished: false)
        }
    }
    public func removeAllAnimations() {
        for k in animationKeys { removeAnimation(forKey: k) }
    }
    /// Advance the layer's animation clock to `time` (absolute seconds) and
    /// remove completed animations, invoking delegate callbacks.
    public func advance(to time: Double) {
        animationClock = time
        var finishedKeys: [String] = []
        for (k, a) in animationList {
            let end = a.beginTime + a.duration * (a.repeatCount > 0 ? a.repeatCount : 1)
            if time > end + 1e-9 { finishedKeys.append(k) }
        }
        for k in finishedKeys {
            if let a = animationList[k], a.removedOnCompletion {
                animationList.removeValue(forKey: k)
                animationKeys.removeAll { $0 == k }
                a.delegate?.animationDidStop(a, finished: true)
            }
        }
        for l in sublayers { l.advance(to: time) }
    }
    /// Current animated value for a scalar key path.
    public func animatedValue(forKeyPath key: String, at time: Double, base: Double) -> Double {
        var v = base
        for k in animationKeys {
            guard let a = animationList[k], let kp = a.keyPath, kp == key else { continue }
            if a.isActive(at: time) {
                v = a.value(at: a.progress(at: time))
            } else if a.removedOnCompletion == false && time > a.beginTime + a.duration {
                v = a.value(at: 1)
            }
        }
        return v
    }
    public func currentOpacity(at time: Double) -> Double {
        return animatedValue(forKeyPath: "opacity", at: time, base: Double(opacity))
    }
    public func currentTransform(at time: Double) -> CGAffineTransform {
        var t = transform
        for k in animationKeys {
            guard let a = animationList[k], let kp = a.keyPath, kp == "transform" else { continue }
            if a.isActive(at: time) {
                let p = a.progress(at: time)
                // interpolate as a scale/rotation around identity
                let s = 1.0 + (a.value(at: p) - 1.0)
                t = CGAffineTransform(a: s, b: 0, c: 0, d: s, tx: 0, ty: 0).concatenating(t)
            }
        }
        return t
    }

    // ---- drawing ----
    private func _applyTransform(_ p: CGPoint, _ t: CGAffineTransform) -> CGPoint { return p.applying(t) }

    private func _render(in ctx: CGContext, time: Double) {
        if isHidden { return }
        let op = currentOpacity(at: time)
        if op <= 0.001 { return }
        var t = transform
        for k in animationKeys {
            guard let a = animationList[k], let kp = a.keyPath, kp == "transform" else { continue }
            if a.isActive(at: time) {
                let p = a.progress(at: time)
                let val = a.value(at: p)
                // transform animation fromValue/toValue: treat as scale (1 -> 1.2) or rotation
                if let f = a.fromValue as? Double, let to = a.toValue as? Double {
                    let cur = f + (to - f) * p
                    if to > 6.0 && f < 1.0 && to > 6.0 {
                        t = CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: 0, ty: 0)
                    }
                    _ = cur
                    _ = val
                }
                // Apply uniform scale derived from the animation value when it
                // is a scale factor.
                if let f = a.fromValue as? Double, f > 0 && f < 5 {
                    let to = (a.toValue as? Double) ?? f
                    let s = CGFloat(f + (to - f) * p)
                    t = CGAffineTransform(a: s, b: 0, c: 0, d: s, tx: 0, ty: 0).concatenating(t)
                }
            }
        }
        let r = frame
        ctx.saveGState()
        // Core Animation applies `transform` about the layer's anchor point
        // (in the parent's coordinate space).
        if !t.isIdentity {
            let ax = r.minX + bounds.width * anchorPoint.x
            let ay = r.minY + bounds.height * anchorPoint.y
            ctx.translateBy(x: ax, y: ay)
            ctx.concatenate(t)
            ctx.translateBy(x: -ax, y: -ay)
        }
        // `mask`: an opaque-mask layer whose alpha clips this layer's content.
        if let m = _dwLayerMask(self) {
            let mframe = m.frame
            let mctx = CGContext(width: max(1, Int(mframe.width)), height: max(1, Int(mframe.height)))
            m._render(in: mctx, time: time)
            let img = mctx.makeImage()
            if let mi = img {
                if mframe != CGRect(x: r.minX, y: r.minY, width: mframe.width, height: mframe.height) {
                    ctx.clip(to: CGRect(x: r.minX, y: r.minY, width: mframe.width, height: mframe.height), mask: mi)
                } else {
                    ctx.clip(to: mframe, mask: mi)
                }
            }
        }
        if op < 0.999 { ctx.setAlpha(CGFloat(op)) }
        if cornerRadius > 0 || masksToBounds {
            ctx.addRoundedRect(in: r, cornerWidth: cornerRadius, cornerHeight: cornerRadius)
            ctx.clipPath()
        }
        if let bg = backgroundColor {
            ctx.setFillColor(bg)
            if cornerRadius > 0 { ctx.fillRoundedRect(r, cornerRadius: cornerRadius) }
            else { ctx.fill(r) }
        }
        if let img = contents, !img.pixels.isEmpty {
            ctx.draw(img, in: r)
        }
        if borderWidth > 0, let bc = borderColor {
            ctx.setStrokeColor(bc)
            ctx.setLineWidth(borderWidth)
            if cornerRadius > 0 { ctx.strokeRoundedRect(r, cornerRadius: cornerRadius, lineWidth: borderWidth) }
            else { ctx.stroke(r) }
        }
        // Shape layer drawing
        if let shape = self as? CAShapeLayer {
            if let path = shape.cgPath {
                if let fc = shape.fillColor {
                    ctx.setFillColor(fc)
                    ctx.addPath(path)
                    ctx.fillPath()
                }
                if let sc = shape.strokeColor {
                    ctx.setStrokeColor(sc)
                    ctx.setLineWidth(shape.lineWidth)
                    ctx.addPath(path)
                    ctx.strokePath()
                }
            }
        }
        // Gradient layer
        if let grad = self as? CAGradientLayer {
            if let colors = grad.colors, !colors.isEmpty {
                var locs: [CGFloat] = []
                if let gl = grad.locations {
                    for v in gl { locs.append(CGFloat(v.doubleValue)) }
                } else {
                    let n = max(1, colors.count - 1)
                    for i in 0..<colors.count { locs.append(CGFloat(i) / CGFloat(n)) }
                }
                ctx.saveGState()
                ctx.clip(to: r)
                if grad.type == "radial" {
                    ctx.drawRadialGradient(colors: colors, locations: locs,
                                           startCenter: CGPoint(x: r.midX, y: r.midY), startRadius: 0,
                                           endCenter: CGPoint(x: r.midX, y: r.midY), endRadius: max(r.width, r.height) / 2)
                } else {
                    let sp = CGPoint(x: r.minX + r.width * grad.startPoint.x, y: r.minY + r.height * grad.startPoint.y)
                    let ep = CGPoint(x: r.minX + r.width * grad.endPoint.x, y: r.minY + r.height * grad.endPoint.y)
                    ctx.drawLinearGradient(colors: colors, locations: locs, start: sp, end: ep)
                }
                ctx.restoreGState()
            }
        }
        // Text layer
        if let text = self as? CATextLayer {
            if let s = text.stringValue {
                let col = text.foregroundColor ?? CGColor(red: 1, green: 1, blue: 1, alpha: 1)
                let fs = CGFloat(text.fontSize)
                ctx.drawTextAligned(s, in: r, fontSize: fs, color: col, alignment: text.alignmentMode == "center" ? 1 : (text.alignmentMode == "right" ? 2 : 0))
            }
        }
        // Replicator layer
        if let rep = self as? CAReplicatorLayer {
            for i in 0..<max(0, rep.instanceCount) {
                for l in sublayers {
                    let off = CGPoint(x: CGFloat(i) * rep.instanceDelay * 0, y: 0)
                    _ = off
                    let ctx2 = ctx
                    l._render(in: ctx2, time: time - Double(i) * rep.instanceDelay)
                }
            }
            ctx.restoreGState()
            return
        }
        for l in sublayers.sorted(by: { $0.zPosition < $1.zPosition }) {
            l._render(in: ctx, time: time)
        }
        ctx.restoreGState()
    }
}

// Side table for CALayer.mask (stored outside the class so the CALayer
// vtable/layout stays unchanged for prebuilt clients).
nonisolated(unsafe) private var _dwLayerMasks: [ObjectIdentifier: CALayer] = [:]
func _dwLayerMask(_ l: CALayer) -> CALayer? { return _dwLayerMasks[ObjectIdentifier(l)] }
func _dwSetLayerMask(_ l: CALayer, _ m: CALayer?) {
    if let m = m { _dwLayerMasks[ObjectIdentifier(l)] = m } else { _dwLayerMasks.removeValue(forKey: ObjectIdentifier(l)) }
}

@objc(CADisplayLink)
public class CADisplayLink: NSObject {
    public var frameInterval: Int = 1
    public var isPaused: Bool = false
    private var target: AnyObject?
    private var selector: String?
    public var timestamp: Double = 0
    public var targetTimestamp: Double = 0
    public var duration: Double = 1.0 / 60.0
    public var preferredFramesPerSecond: Int = 60
    public var isInvalidated: Bool = false
    public var mode: String? = nil

    public class func displayLinkWithTarget(_ target: AnyObject?, selector: String?) -> CADisplayLink {
        let l = CADisplayLink()!
        l.target = target
        l.selector = selector
        return l
    }
    public func addToRunLoop() {}
    public func add(to mode: String) { self.mode = mode }
    public func remove(from mode: String) { self.mode = nil }
    public func invalidate() { target = nil; isInvalidated = true }
    @_silgen_name("dw_objc_msg1")
    func _qt_dw_objc_msg1(_ obj: UnsafeRawPointer?, _ sel: UnsafePointer<CChar>?, _ a0: UnsafeRawPointer?) -> UnsafeRawPointer?

    public func fire() -> Int32 {
        guard let t = target, let s = selector else { return 0 }
        let raw = UnsafeRawPointer(Unmanaged.passUnretained(t).toOpaque())
        let sel = s + "\0"
        let r = sel.withCString { p in _qt_dw_objc_msg1(raw, p, UnsafeRawPointer(Unmanaged.passUnretained(self).toOpaque())) }
        _ = r
        return 1
    }
}

@objc(CATransaction)
public class CATransaction: NSObject {
    public static var animationDuration: Double = 0.25
    public static var disableActions: Bool = false
    public static var completionBlock: (() -> Void)? = nil
    private static var _stack: [(Double, Bool)] = []
    public class func begin() { _stack.append((animationDuration, disableActions)) }
    public class func commit() {
        if let top = _stack.popLast() {
            animationDuration = top.0
            disableActions = top.1
        }
        completionBlock?()
        completionBlock = nil
    }
    public class func setAnimationDuration(_ d: Double) { animationDuration = d }
    public class func setDisableActions(_ v: Bool) { disableActions = v }
    public class func setCompletionBlock(_ b: (() -> Void)?) { completionBlock = b }
    public class func flush() {}
}

@objc(CAShapeLayer)
public class CAShapeLayer: CALayer {
    public var pathString: String = ""
    public var cgPath: CGPath? = nil
    public var fillColor: CGColor? = nil
    public var strokeColor: CGColor? = nil
    public var lineWidth: CGFloat = 1
    public var lineCap: String = "butt"
    public var lineJoin: String = "miter"
    public var lineDashPattern: [NSNumber]? = nil
    public var lineDashPhase: CGFloat = 0
    public var fillRule: String = "nonZero"
    public var strokeStart: CGFloat = 0
    public var strokeEnd: CGFloat = 1
    public var path: CGPath? {
        get { return cgPath }
        set { cgPath = newValue }
    }
    public override init() { super.init() }
}

@objc(CAGradientLayer)
public class CAGradientLayer: CALayer {
    public var colors: [CGColor]? = nil
    public var locations: [NSNumber]? = nil
    public var startPoint: CGPoint = CGPoint(x: 0.5, y: 0)
    public var endPoint: CGPoint = CGPoint(x: 0.5, y: 1)
    public var type: String = "axial"
    public override init() { super.init() }
}

@objc(CATextLayer)
public class CATextLayer: CALayer {
    public var string: Any? = nil
    public var stringValue: String? {
        get {
            if let s = string as? String { return s }
            if let s = string as? NSString { return String(cString: s.utf8String!) }
            return nil
        }
        set { string = newValue }
    }
    public var fontSize: CGFloat = 12
    public var foregroundColor: CGColor? = CGColor(red: 1, green: 1, blue: 1, alpha: 1)
    public var font: String = "Helvetica"
    public var alignmentMode: String = "left"
    public var wrapped: Bool = false
    public var truncationMode: String = "none"
    public var isWrapped: Bool { get { wrapped } set { wrapped = newValue } }
    public override init() { super.init() }
}

@objc(CAMetalLayer)
public class CAMetalLayer: CALayer {
    public var device: AnyObject? = nil
    public var pixelFormat: Int = 80
    public var framebufferOnly: Bool = true
    public var drawableSize: CGSize = .zero
    public var presentsWithTransaction: Bool = false
    public var maximumDrawableCount: Int = 3
    public override init() { super.init() }
    public var _nextDrawable: AnyObject? = nil
    public func nextDrawable() -> AnyObject? { return _nextDrawable }
}

@objc(CAReplicatorLayer)
public class CAReplicatorLayer: CALayer {
    public var instanceCount: Int = 1
    public var instanceDelay: Double = 0
    public var instanceTransform: CATransform3D = CATransform3DIdentity
    public var instanceColor: CGColor? = nil
    public var instanceRedOffset: Float = 0
    public var instanceGreenOffset: Float = 0
    public var instanceBlueOffset: Float = 0
    public var instanceAlphaOffset: Float = 0
    public override init() { super.init() }
}

@objc(CAEmitterLayer)
public class CAEmitterLayer: CALayer {
    public var emitterPosition: CGPoint = .zero
    public var emitterShape: String = "point"
    public var emitterMode: String = "volume"
    public var birthRate: Float = 1
    public var renderMode: String = "unordered"
    public override init() { super.init() }
}

@objc(CAEmitterCell)
public class CAEmitterCell: NSObject {
    public var contents: CGImage? = nil
    public var birthRate: Float = 1
    public var lifetime: Float = 1
    public var velocity: CGFloat = 0
    public var velocityRange: CGFloat = 0
    public var emissionLongitude: CGFloat = 0
    public var emissionRange: CGFloat = 0
    public var scale: CGFloat = 1
    public var scaleRange: CGFloat = 0
    public var scaleSpeed: CGFloat = 0
    public var spin: CGFloat = 0
    public var spinRange: CGFloat = 0
    public var alphaSpeed: Float = 0
    public var color: CGColor? = nil
    public var redRange: Float = 0
    public var greenRange: Float = 0
    public var blueRange: Float = 0
    public var name: String = ""
    public override init() { super.init() }
    public class func emitterCell() -> CAEmitterCell { return CAEmitterCell() }
}

// ---- CATransform3D -------------------------------------------------------

public struct CATransform3D: Equatable {
    public var m11, m12, m13, m14: CGFloat
    public var m21, m22, m23, m24: CGFloat
    public var m31, m32, m33, m34: CGFloat
    public var m41, m42, m43, m44: CGFloat
    public init() {
        self.m11 = 1; self.m12 = 0; self.m13 = 0; self.m14 = 0
        self.m21 = 0; self.m22 = 1; self.m23 = 0; self.m24 = 0
        self.m31 = 0; self.m32 = 0; self.m33 = 1; self.m34 = 0
        self.m41 = 0; self.m42 = 0; self.m43 = 0; self.m44 = 1
    }
    public init(m11: CGFloat, m12: CGFloat, m13: CGFloat, m14: CGFloat,
                m21: CGFloat, m22: CGFloat, m23: CGFloat, m24: CGFloat,
                m31: CGFloat, m32: CGFloat, m33: CGFloat, m34: CGFloat,
                m41: CGFloat, m42: CGFloat, m43: CGFloat, m44: CGFloat) {
        self.m11 = m11; self.m12 = m12; self.m13 = m13; self.m14 = m14
        self.m21 = m21; self.m22 = m22; self.m23 = m23; self.m24 = m24
        self.m31 = m31; self.m32 = m32; self.m33 = m33; self.m34 = m34
        self.m41 = m41; self.m42 = m42; self.m43 = m43; self.m44 = m44
    }
    public var isIdentity: Bool { return self == CATransform3DIdentity }
}
public let CATransform3DIdentity = CATransform3D()
public func CATransform3DMakeTranslation(_ tx: CGFloat, _ ty: CGFloat, _ tz: CGFloat) -> CATransform3D {
    var t = CATransform3D(); t.m41 = tx; t.m42 = ty; t.m43 = tz; return t
}
public func CATransform3DMakeScale(_ sx: CGFloat, _ sy: CGFloat, _ sz: CGFloat) -> CATransform3D {
    var t = CATransform3D(); t.m11 = sx; t.m22 = sy; t.m33 = sz; return t
}
public func CATransform3DMakeRotation(_ angle: CGFloat, _ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> CATransform3D {
    let c = _qcCos(Double(angle)), s = _qcSin(Double(angle))
    var t = CATransform3D()
    if z != 0 { t.m11 = CGFloat(c); t.m12 = CGFloat(s); t.m21 = -CGFloat(s); t.m22 = CGFloat(c) }
    else if x != 0 { t.m22 = CGFloat(c); t.m23 = CGFloat(s); t.m32 = -CGFloat(s); t.m33 = CGFloat(c) }
    else { t.m11 = CGFloat(c); t.m13 = -CGFloat(s); t.m31 = CGFloat(s); t.m33 = CGFloat(c) }
    return t
}
public func CATransform3DConcat(_ a: CATransform3D, _ b: CATransform3D) -> CATransform3D {
    // row-vector convention (CoreAnimation): result = a * b
    func row(_ m: CATransform3D, _ i: Int) -> (CGFloat, CGFloat, CGFloat, CGFloat) {
        switch i { case 0: return (m.m11, m.m12, m.m13, m.m14)
        case 1: return (m.m21, m.m22, m.m23, m.m24)
        case 2: return (m.m31, m.m32, m.m33, m.m34)
        default: return (m.m41, m.m42, m.m43, m.m44) }
    }
    func col(_ m: CATransform3D, _ j: Int) -> (CGFloat, CGFloat, CGFloat, CGFloat) {
        switch j { case 0: return (m.m11, m.m21, m.m31, m.m41)
        case 1: return (m.m12, m.m22, m.m32, m.m42)
        case 2: return (m.m13, m.m23, m.m33, m.m43)
        default: return (m.m14, m.m24, m.m34, m.m44) }
    }
    var r = CATransform3D()
    var vals: [CGFloat] = []
    for i in 0..<4 {
        let arow = row(a, i)
        for j in 0..<4 {
            let bcol = col(b, j)
            vals.append(arow.0 * bcol.0 + arow.1 * bcol.1 + arow.2 * bcol.2 + arow.3 * bcol.3)
        }
    }
    r.m11 = vals[0]; r.m12 = vals[1]; r.m13 = vals[2]; r.m14 = vals[3]
    r.m21 = vals[4]; r.m22 = vals[5]; r.m23 = vals[6]; r.m24 = vals[7]
    r.m31 = vals[8]; r.m32 = vals[9]; r.m33 = vals[10]; r.m34 = vals[11]
    r.m41 = vals[12]; r.m42 = vals[13]; r.m43 = vals[14]; r.m44 = vals[15]
    return r
}
public func CATransform3DTranslate(_ t: CATransform3D, _ tx: CGFloat, _ ty: CGFloat, _ tz: CGFloat) -> CATransform3D {
    return CATransform3DConcat(CATransform3DMakeTranslation(tx, ty, tz), t)
}
public func CATransform3DScale(_ t: CATransform3D, _ sx: CGFloat, _ sy: CGFloat, _ sz: CGFloat) -> CATransform3D {
    return CATransform3DConcat(CATransform3DMakeScale(sx, sy, sz), t)
}
public func CATransform3DRotate(_ t: CATransform3D, _ angle: CGFloat, _ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> CATransform3D {
    return CATransform3DConcat(CATransform3DMakeRotation(angle, x, y, z), t)
}
public func CATransform3DGetAffineTransform(_ t: CATransform3D) -> CGAffineTransform {
    return CGAffineTransform(a: t.m11, b: t.m12, c: t.m21, d: t.m22, tx: t.m41, ty: t.m42)
}
public func CATransform3DMakeAffineTransform(_ a: CGAffineTransform) -> CATransform3D {
    var t = CATransform3D()
    t.m11 = a.a; t.m12 = a.b; t.m21 = a.c; t.m22 = a.d; t.m41 = a.tx; t.m42 = a.ty
    return t
}

// ---- CALayer convenience actions / implicit animations -------------------

extension CALayer {
    public func action(forKey key: String) -> CAAction? { return actions[key] as? CAAction }
    public func add(_ anim: CAAnimation, forKey key: String?, completion: (() -> Void)?) {
        add(anim, forKey: key)
        CATransaction.setCompletionBlock(completion)
    }
}

public protocol CAAction {
    func run(forKey event: String, object: AnyObject, arguments: [String: Any]?)
}
