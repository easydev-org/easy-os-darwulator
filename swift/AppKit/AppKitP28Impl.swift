// P27.6: real implementations for AppKit surface entry points that wrap the
// existing working primitives. The generated stub file drops these
// declarations (generator skip list) so they are defined only once.
import Foundation

public extension NSBezierPath {
    convenience init(rect: NSRect) {
        self.init()
        self.appendRect(rect)
    }
    convenience init(ovalIn rect: NSRect) {
        self.init()
        self.appendOval(in: rect)
    }
    convenience init(ovalInRect rect: NSRect) {
        self.init()
        self.appendOval(in: rect)
    }
    convenience init(roundedRect rect: NSRect, xRadius: CGFloat, yRadius: CGFloat) {
        self.init()
        self.appendRoundedRect(rect, xRadius: xRadius, yRadius: yRadius)
    }
    convenience init(cgPath: CGPath) {
        self.init()
        for e in cgPath.elements {
            switch e.type {
            case .moveToPoint: self.move(to: e.points[0])
            case .addLineToPoint: self.line(to: e.points[0])
            case .addQuadCurveToPoint: self.curve(to: e.points[1], controlPoint1: e.points[0], controlPoint2: e.points[0])
            case .addCurveToPoint: self.curve(to: e.points[2], controlPoint1: e.points[0], controlPoint2: e.points[1])
            case .closeSubpath: self.close()
            }
        }
    }
    convenience init(CGPath cgPath: CGPath) {
        self.init(cgPath: cgPath)
    }
    var bounds: NSRect {
        var r = NSRect.null
        for (_, pts) in elements {
            for p in pts { r = r.union(NSRect(x: p.x, y: p.y, width: 0, height: 0)) }
        }
        return r.isNull ? .zero : r
    }
    var cgPath: CGPath {
        get {
            let path = CGMutablePath()
            for (kind, pts) in elements {
                switch kind {
                case "move": path.move(to: pts[0])
                case "line": path.addLine(to: pts[0])
                case "curve": path.addCurve(to: pts[0], control1: pts[1], control2: pts[2])
                case "close": path.closeSubpath()
                case "rect": path.addRect(CGRect(x: pts[0].x, y: pts[0].y, width: pts[1].x - pts[0].x, height: pts[1].y - pts[0].y))
                case "oval": path.addEllipse(in: CGRect(x: pts[0].x, y: pts[0].y, width: pts[1].x - pts[0].x, height: pts[1].y - pts[0].y))
                case "roundedRect": path.addRoundedRect(in: CGRect(x: pts[0].x, y: pts[0].y, width: pts[1].x - pts[0].x, height: pts[1].y - pts[0].y), cornerWidth: pts[2].x, cornerHeight: pts[2].y)
                default: break
                }
            }
            return path
        }
        set { self.removeAllPoints() }
    }
}

public extension NSAlert {
    func addButton(withTitle title: String) -> NSButton {
        buttons.append(title)
        return NSButton.buttonWithTitle(title, target: nil, action: nil)
    }
}
