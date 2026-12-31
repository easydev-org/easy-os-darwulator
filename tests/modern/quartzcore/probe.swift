// P2.3 CoreAnimation gate: CGContext affine CTM (translate/scale/concat and
// gstate save/restore), CALayer transform rendering (scale about anchor
// point), CALayer.mask clipping, and hitTest.
import Foundation
import CoreGraphics
import QuartzCore

@main
struct QuartzCoreProbe {
    static func main() {
        let c = CGContext(width: 20, height: 20)
        c.setFillColor(CGColor(red: 1, green: 0, blue: 0, alpha: 1))
        c.fill(CGRect(x: 0, y: 0, width: 4, height: 4))
        c.saveGState()
        c.scaleBy(x: 2, y: 2)
        c.setFillColor(CGColor(red: 0, green: 1, blue: 0, alpha: 1))
        c.fill(CGRect(x: 5, y: 5, width: 3, height: 3))
        c.restoreGState()
        c.setFillColor(CGColor(red: 0, green: 0, blue: 1, alpha: 1))
        let ctmAfter = c.ctm
        c.fill(CGRect(x: 12, y: 0, width: 4, height: 4))
        let p0 = c.rasterPixel(x: 1, y: 1)
        let p1 = c.rasterPixel(x: 12, y: 12)
        let p2 = c.rasterPixel(x: 14, y: 1)
        let p3 = c.rasterPixel(x: 5, y: 12)
        print("ctm=red=\(p0.r),\(p0.g),\(p0.b) green=\(p1.r),\(p1.g),\(p1.b) blue=\(p2.r),\(p2.g),\(p2.b) gap=\(p3.a) restored=\(ctmAfter.isIdentity)")

        let lctx = CGContext(width: 40, height: 40)
        let parent = CALayer()
        parent.frame = CGRect(x: 0, y: 0, width: 40, height: 40)
        let child = CALayer()
        child.frame = CGRect(x: 0, y: 0, width: 10, height: 10)
        child.backgroundColor = CGColor(red: 0, green: 0, blue: 1, alpha: 1)
        child.transform = CGAffineTransform(a: 2, b: 0, c: 0, d: 2, tx: 0, ty: 0)
        parent.addSublayer(child)
        parent.render(in: lctx)
        let s1 = lctx.rasterPixel(x: 14, y: 14)
        let s2 = lctx.rasterPixel(x: 16, y: 16)
        let s0 = lctx.rasterPixel(x: 5, y: 5)
        print("scale=in=\(s1.b),\(s1.a) edge=\(s2.a) orig=\(s0.b),\(s0.a)")

        let mctx = CGContext(width: 30, height: 30)
        let root = CALayer()
        root.frame = CGRect(x: 0, y: 0, width: 30, height: 30)
        let big = CALayer()
        big.frame = CGRect(x: 0, y: 0, width: 30, height: 30)
        big.backgroundColor = CGColor(red: 1, green: 0, blue: 0, alpha: 1)
        let mask = CALayer()
        mask.frame = CGRect(x: 0, y: 0, width: 15, height: 30)
        mask.backgroundColor = CGColor(red: 1, green: 1, blue: 1, alpha: 1)
        big.mask = mask
        root.addSublayer(big)
        root.render(in: mctx)
        let ml = mctx.rasterPixel(x: 5, y: 10)
        let mr = mctx.rasterPixel(x: 25, y: 10)
        print("mask=left=\(ml.r),\(ml.a) right=\(mr.a) set=\(big.mask === mask)")

        let hroot = CALayer()
        hroot.frame = CGRect(x: 0, y: 0, width: 100, height: 100)
        let a = CALayer(); a.name = "a"; a.frame = CGRect(x: 0, y: 0, width: 50, height: 50)
        let b = CALayer(); b.name = "b"; b.frame = CGRect(x: 10, y: 10, width: 20, height: 20)
        let hid = CALayer(); hid.name = "hid"; hid.frame = CGRect(x: 0, y: 0, width: 100, height: 100); hid.isHidden = true
        a.addSublayer(b)
        hroot.addSublayer(hid)
        hroot.addSublayer(a)
        let h1 = hroot.hitTest(CGPoint(x: 15, y: 15))?.name ?? "nil"
        let h2 = hroot.hitTest(CGPoint(x: 40, y: 40))?.name ?? "nil"
        let h3 = hroot.hitTest(CGPoint(x: 90, y: 90))?.name ?? "nil"
        let h4 = hroot.hitTest(CGPoint(x: 200, y: 200))?.name ?? "nil"
        print("hit=deep=\(h1) mid=\(h2) root=\(h3 == "") out=\(h4 == "nil" || h4 == "")")
        print("QUARTZCORE_PROBE_DONE")
    }
}
