@_exported import Foundation
@_exported import CoreGraphics

@objc(CALayer)
public class CALayer: NSObject {
    public var bounds: CGRect = .zero
    public var position: CGPoint = .zero
    public var anchorPoint: CGPoint = CGPoint(x: 0.5, y: 0.5)
    public var backgroundColor: CGColor? = nil
    public var cornerRadius: CGFloat = 0
    public var opacity: CGFloat = 1
    public var isHidden: Bool = false
    public var frame: CGRect = .zero
    public var name: String = ""
    public var sublayers: [CALayer] = []
    public var superlayer: CALayer? = nil
    public var transform: CGAffineTransform = .identity
    public var masksToBounds: Bool = false

    public override init() { super.init() }

    public func addSublayer(_ layer: CALayer) {
        layer.removeFromSuperlayer()
        layer.superlayer = self
        sublayers.append(layer)
    }
    public func removeFromSuperlayer() {
        if let s = superlayer { s.sublayers.removeAll { $0 === self } }
        superlayer = nil
    }
    public func setNeedsDisplay() {}
    public func displayIfNeeded() {}
    public func layoutIfNeeded() {}
    public func removeAllSublayers() {
        for l in sublayers { l.superlayer = nil }
        sublayers.removeAll()
    }
    /// Render this layer's tree into a CGContext (headless recording backend).
    public func render(in ctx: CGContext) {
        if isHidden { return }
        let r = frame
        if let bg = backgroundColor {
            ctx.saveGState()
            ctx.setFillColor(bg)
            ctx.fill(r)
            ctx.restoreGState()
        }
        for l in sublayers { l.render(in: ctx) }
    }
}

@objc(CADisplayLink)
public class CADisplayLink: NSObject {
    public var frameInterval: Int = 1
    public var isPaused: Bool = false
    private var target: AnyObject?
    private var selector: String?
    public var timestamp: Double = 0

    public class func displayLinkWithTarget(_ target: AnyObject?, selector: String?) -> CADisplayLink {
        let l = CADisplayLink()!
        l.target = target
        l.selector = selector
        return l
    }
    public func addToRunLoop() {}
    public func add(to mode: String) { _ = mode }
    public func invalidate() { target = nil }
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
    public class func begin() {}
    public class func commit() {}
    public class func setAnimationDuration(_ d: Double) { animationDuration = d }
    public class func setDisableActions(_ v: Bool) { disableActions = v }
}

@objc(CAShapeLayer)
public class CAShapeLayer: CALayer {
    public var pathString: String = ""
    public var fillColor: CGColor? = nil
    public var strokeColor: CGColor? = nil
    public var lineWidth: CGFloat = 1
}

@objc(CAEmitterLayer)
public class CAEmitterLayer: CALayer {
    public var emitterPosition: CGPoint = .zero
}
