import Foundation
import CoreGraphics
import QuartzCore

@main
struct P17Test {
    static func main() {
        // ---- CGPath ----
        let p = CGMutablePath()
        p.move(to: CGPoint(x: 0, y: 0))
        p.addLine(to: CGPoint(x: 100, y: 0))
        p.addLine(to: CGPoint(x: 100, y: 50))
        p.addLine(to: CGPoint(x: 0, y: 50))
        p.closeSubpath()
        print("path=empty=\(p.isEmpty) bbox=\(p.boundingBox.width)x\(p.boundingBox.height) contains=\(p.contains(CGPoint(x: 50, y: 25))) outside=\(p.contains(CGPoint(x: 150, y: 25)))")
        let cp = p.copy()
        print("pathcopy=same=\(cp.elements.count == p.elements.count) box=\(cp.boundingBoxOfPath.width)")
        var count = 0
        p.apply { _ in count += 1 }
        print("apply=\(count)")
        // rounded rect path + ellipse
        let rp = CGMutablePath()
        rp.addRoundedRect(in: CGRect(x: 0, y: 0, width: 40, height: 20), cornerWidth: 5, cornerHeight: 5)
        print("rounded=containsCenter=\(rp.contains(CGPoint(x: 20, y: 10))) cornerOut=\(rp.contains(CGPoint(x: 0.2, y: 0.2)))")
        let ep = CGMutablePath()
        ep.addEllipse(in: CGRect(x: 0, y: 0, width: 40, height: 40))
        print("ellipse=center=\(ep.contains(CGPoint(x: 20, y: 20))) out=\(ep.contains(CGPoint(x: 39, y: 1)))")
        // dash
        let dp = p.copy(dashingWithPhase: 0, lengths: [10, 10])
        print("dash=elements=\(dp.elements.count > 4) empty=\(dp.isEmpty)")
        // stroke outline
        let sp = p.copy(strokingWithWidth: 4, lineCap: 0, lineJoin: 0, miterLimit: 10)
        print("stroke=elements=\(sp.elements.count > 8)")
        // CGContext drawPath / addPath
        let ctx = CGContext(width: 120, height: 60)
        ctx.setFillColor(CGColor(red: 1, green: 0, blue: 0, alpha: 1))
        ctx.beginPath()
        ctx.addPath(p)
        ctx.fillPath()
        let px = ctx.rasterPixel(x: 50, y: 25)
        print("fillpath=\(px.r) \(px.a) outside=\(ctx.rasterPixel(x: 110, y: 55).a)")
        // gradient
        let gctx = CGContext(width: 60, height: 20)
        let g = CGGradient(colorsSpace: .sRGB, colors: [CGColor(red: 1, green: 0, blue: 0, alpha: 1), CGColor(red: 0, green: 0, blue: 1, alpha: 1)], locations: [0, 1])!
        gctx.drawLinearGradient(g, start: CGPoint(x: 0, y: 0), end: CGPoint(x: 60, y: 0))
        let gl = gctx.rasterPixel(x: 2, y: 10), gr = gctx.rasterPixel(x: 57, y: 10)
        print("gradient=left=\(gl.r > 200 && gl.b < 60) right=\(gr.b > 200 && gr.r < 60)")
        // blend mode multiply: red over green -> black
        let bctx = CGContext(width: 20, height: 20)
        bctx.setFillColor(CGColor(red: 0, green: 1, blue: 0, alpha: 1))
        bctx.fill(CGRect(x: 0, y: 0, width: 20, height: 20))
        bctx.setBlendMode(Int(CGBlendMode.multiply.rawValue))
        bctx.setFillColor(CGColor(red: 1, green: 0, blue: 0, alpha: 1))
        bctx.fill(CGRect(x: 0, y: 0, width: 20, height: 20))
        let mb = bctx.rasterPixel(x: 10, y: 10)
        print("blend=multiply=\(mb.r) \(mb.g) \(mb.b)")
        // shadow blur
        let sctx = CGContext(width: 60, height: 60)
        sctx.setShadow(offset: CGSize(width: 2, height: 2), blur: 4, color: CGColor(red: 0, green: 0, blue: 0, alpha: 0.8))
        sctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
        sctx.fill(CGRect(x: 20, y: 20, width: 20, height: 20))
        let sc = sctx.rasterPixel(x: 18, y: 18), sm = sctx.rasterPixel(x: 30, y: 30)
        print("shadow=outside=\(sc.a > 0 && sc.a < 255) inside=\(sm.r == 255)")

        // ---- QuartzCore ----
        let tf = CAMediaTimingFunction(name: .easeInEaseOut)
        print("timing=linear=\(CAMediaTimingFunction(name: .linear).value(at: 0.5) == 0.5) easeMid=\(tf.value(at: 0.5) > 0.4 && tf.value(at: 0.5) < 0.6) ends=\(tf.value(at: 0) == 0 && tf.value(at: 1) == 1)")
        let anim = CABasicAnimation.animation(withKeyPath: "opacity", fromValue: 0.0, toValue: 1.0)
        anim.duration = 1.0
        anim.timingFunction = CAMediaTimingFunction(name: .linear)
        print("anim=mid=\(anim.value(at: anim.progress(at: 0.5))) start=\(anim.value(at: anim.progress(at: 0))) end=\(anim.value(at: anim.progress(at: 1)))")
        let kf = CAKeyframeAnimation.animation(withKeyPath: "position.x", values: [0.0, 10.0, 20.0])
        kf.duration = 2.0
        kf.timingFunction = CAMediaTimingFunction(name: .linear)
        print("keyframe=mid=\(kf.value(at: 0.5)) quarter=\(kf.value(at: 0.25))")
        let group = CAAnimationGroup()
        group.duration = 1
        group.animations = [anim]
        print("group=\(group.animations.count) val=\(group.value(at: 0.5))")
        let spring = CASpringAnimation.animation(withKeyPath: "scale") as! CASpringAnimation
        print("spring=settle=\(spring.settlingDuration > 0)")
        // CATransform3D
        let t1 = CATransform3DMakeTranslation(10, 20, 0)
        let t2 = CATransform3DMakeScale(2, 2, 1)
        let tc = CATransform3DConcat(t1, t2)
        print("transform3d=t=\(tc.m41) s=\(tc.m11) affine=\(CATransform3DGetAffineTransform(tc).tx)")
        // layer animation + delegate
        final class Del: NSObject, CAAnimationDelegate {
            var started = 0, stopped = 0, finished = false
            func animationDidStart(_ anim: CAAnimation) { started += 1 }
            func animationDidStop(_ anim: CAAnimation, finished flag: Bool) { stopped += 1; finished = flag }
        }
        let d: Del = Del()!
        let layer = CALayer.init()
        layer.frame = CGRect(x: 0, y: 0, width: 40, height: 40)
        layer.opacity = 0
        anim.delegate = d
        layer.add(anim, forKey: "fade")
        print("layer=keys=\(layer.animationKeys.count) atHalf=\(layer.currentOpacity(at: 0.5)) started=\(d.started)")
        layer.advance(to: 1.5)
        print("layer2=keys=\(layer.animationKeys.count) stopped=\(d.stopped) finished=\(d.finished)")
        // CAShapeLayer render
        let sl = CAShapeLayer.init()
        sl.frame = CGRect(x: 0, y: 0, width: 60, height: 60)
        sl.cgPath = p
        sl.fillColor = CGColor(red: 0, green: 1, blue: 0, alpha: 1)
        let sctx2 = CGContext(width: 120, height: 60)
        sl.render(in: sctx2)
        print("shapelayer=px=\(sctx2.rasterPixel(x: 50, y: 25).g)")
        // CAGradientLayer render
        let glayer = CAGradientLayer.init()
        glayer.frame = CGRect(x: 0, y: 0, width: 60, height: 20)
        glayer.colors = [CGColor(red: 1, green: 0, blue: 0, alpha: 1), CGColor(red: 0, green: 0, blue: 1, alpha: 1)]
        glayer.startPoint = CGPoint(x: 0, y: 0)
        glayer.endPoint = CGPoint(x: 1, y: 0)
        let gctx2 = CGContext(width: 60, height: 20)
        glayer.render(in: gctx2)
        print("gradientlayer=left=\(gctx2.rasterPixel(x: 2, y: 10).r > 200) right=\(gctx2.rasterPixel(x: 57, y: 10).b > 200)")
        // CATextLayer render
        let tlayer = CATextLayer.init()
        tlayer.frame = CGRect(x: 0, y: 0, width: 120, height: 30)
        tlayer.stringValue = "Hi"
        tlayer.fontSize = 24
        tlayer.foregroundColor = CGColor(red: 1, green: 1, blue: 1, alpha: 1)
        let tctx = CGContext(width: 120, height: 30)
        tlayer.render(in: tctx)
        var ink = 0
        for y in 0..<30 { for x in 0..<120 { if tctx.rasterPixel(x: x, y: y).a > 0 { ink += 1 } } }
        print("textlayer=ink=\(ink > 20)")
        // transaction
        CATransaction.begin()
        CATransaction.setAnimationDuration(0.5)
        CATransaction.setDisableActions(true)
        CATransaction.commit()
        print("transaction=dur=\(CATransaction.animationDuration)")
        print("P17_TEST_DONE")
    }
}
