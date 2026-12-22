import Foundation
import CoreGraphics
import QuartzCore
import AppKit
import SwiftUI

@objc(UIClickTarget)
class ClickTarget: NSObject {
    var clicks: Int = 0
    @objc func onClick(_ sender: AnyObject?) -> Void { clicks += 1 }
}

struct CounterView: View {
    @State var count = 0
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Hello SwiftUI")
                .font(.title)
                .foregroundColor(.red)
            HStack(spacing: 8) {
                Text("count=\(count)").font(.body)
                Color.blue.frame(width: 20, height: 20)
            }
            Button("Increment") { count += 1 }
                .padding(8)
                .background(Color.green)
            if count > 0 {
                Text("positive")
            } else {
                Text("zero")
            }
        }
        .padding(16)
        .background(Color.white)
    }
}

@main
struct UITest {
    static func main() {
        // ---- CoreGraphics geometry ----
        let r = CGRect(x: 10, y: 20, width: 100, height: 50)
        print("cg1=\(r.minX),\(r.maxX),\(r.midY),\(r.width)x\(r.height) empty=\(r.isEmpty)")
        let r2 = CGRect(x: 50, y: 0, width: 100, height: 100)
        print("cg2=\(r.intersects(r2)) \(r.intersection(r2).origin.x),\(r.intersection(r2).size.width) \(r.contains(CGPoint(x: 20, y: 30))) \(r.contains(CGPoint(x: 200, y: 30)))")
        let u = r.union(r2)
        print("cg3=\(u.origin.x),\(u.origin.y),\(u.size.width),\(u.size.height) inset=\(r.insetBy(dx: 5, dy: 5).size.width)x\(r.insetBy(dx: 5, dy: 5).size.height)")
        let t = CGAffineTransform.identity.translatedBy(x: 5, y: 7).scaledBy(x: 2, y: 2)
        print("cg4=\(t.a),\(t.d),\(t.tx),\(t.ty) \(t.isIdentity) \(CGAffineTransform.identity.isIdentity)")

        // ---- CoreGraphics context recording ----
        let ctx = CGContext(width: 200, height: 100)
        ctx.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
        ctx.fill(CGRect(x: 0, y: 0, width: 200, height: 50))
        ctx.setStrokeColor(CGColor(red: 0, green: 0, blue: 1, alpha: 1))
        ctx.setLineWidth(3)
        ctx.stroke(CGRect(x: 10, y: 10, width: 100, height: 60))
        ctx.saveGState()
        ctx.translateBy(x: 5, y: 6)
        ctx.restoreGState()
        let ops = ctx.ops.map { $0.name }
        print("cgctx=\(ops.joined(separator: ",")) w=\(ctx.width) lw=\(ctx.lineWidth)")
        let gray = CGColor(gray: 0.5, alpha: 1)
        print("cgcolor=\(String(cString: gray.componentsString().utf8String()!)) a=\(gray.alpha)")

        // ---- QuartzCore CALayer ----
        let root = CALayer()
        root.frame = CGRect(x: 0, y: 0, width: 200, height: 100)
        root.backgroundColor = CGColor(red: 1, green: 1, blue: 1, alpha: 1)
        let child = CALayer()
        child.frame = CGRect(x: 10, y: 10, width: 50, height: 50)
        child.backgroundColor = CGColor(red: 1, green: 0, blue: 0, alpha: 1)
        root.addSublayer(child)
        let lctx = CGContext(width: 200, height: 100)
        root.render(in: lctx)
        print("layer=\(root.sublayers.count) \(child.superlayer === root) \(lctx.ops.count) \(lctx.ops.map { $0.name }.joined(separator: ","))")
        child.removeFromSuperlayer()
        print("layer2=\(root.sublayers.count) \(child.superlayer == nil)")

        // ---- AppKit NSColor / NSFont / NSWindow / NSButton / NSControl target-action ----
        let c = NSColor.colorWithRed(0.5, green: 0.25, blue: 1, alpha: 1)
        print("nscolor=\(c.hexString) \(c.redComponent) \(c.withAlphaComponent(0.5).alphaComponent)")
        let f = NSFont.systemFontOfSize(20)
        print("nsfont=\(f.pointSize) \(f.width(of: "hello")) bold=\(NSFont.boldSystemFontOfSize(13).isBold)")
        let win = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 400, height: 300), styleMask: 0, backing: 0, defer: false)
        win.setTitle("Test")
        let tv = NSView(frame: CGRect(x: 0, y: 0, width: 400, height: 300))
        tv.backgroundColor = NSColor.systemBlue
        let cv = NSView(frame: CGRect(x: 20, y: 30, width: 100, height: 40))
        cv.backgroundColor = NSColor.red
        tv.addSubview(cv)
        win.setContentView(tv)
        win.makeKeyAndOrderFront(nil)
        let snap = win.snapshot()
        print("nswin=\(win.titleString()) \(win.isVisibleValue()) \(tv.subviews.count) \(snap.ops.count) hit=\(tv.hitTest(CGPoint(x: 30, y: 40)) === cv)")
        let target = ClickTarget()!
        let btn = NSButton.buttonWithTitle("Go", target: target, action: "onClick:")
        btn.performClick(nil)
        btn.performClick(nil)
        print("nsbtn=\(btn.titleString()) \(target.clicks)")
        let al = NSAlert()
        al.setMessageText("Hi")
        al.addButtonWithTitle("OK")
        print("nsalert=\(al.messageTextString()) \(al.buttonCount()) \(al.runModal())")

        // ---- SwiftUI values, property wrappers, rendering ----
        var text = Text("a") + Text("b")
        print("sui1=\(text.content) \(Color.red.hexString) \(Color(red: 0.1, green: 0.2, blue: 0.3).hexString)")
        let st = State(wrappedValue: 41)
        st.wrappedValue += 1
        print("sui2=\(st.wrappedValue) \(st.projectedValue.wrappedValue) \(Font.title.size) \(Font.body.weight(.bold).weight.rawValue)")

        let counter = CounterView()
        let renderer = _SwiftUIRenderer(width: 390, height: 844)
        let rc = renderer.render(counter)
        print("sui3=nodes>0=\(renderer.stats.nodeCount > 0) texts=\(renderer.stats.texts.joined(separator: "|")) works=\(renderer.stats.buttons.joined(separator: ",")) ops=\(rc.ops.count)")
        print("sui4=\((renderer.stats.texts.contains("count=0"))) frames=\(renderer.stats.nodeCount)")

        // mutate state and re-render: choose the other conditional branch
        counter.$count.wrappedValue = 3
        let r2render = _SwiftUIRenderer(width: 390, height: 844)
        let rc2 = r2render.render(counter)
        print("sui5=\(r2render.stats.texts.contains("count=3")) \(r2render.stats.texts.contains("positive")) ops2=\(rc2.ops.count > 0)")

        // ---- SwiftUI App/Scene -> NSWindow ----
        struct DemoApp: SwiftUI.App {
            var body: some Scene {
                WindowGroup("Demo") {
                    VStack {
                        Text("Root")
                        Button("Tap") {}
                    }
                }
            }
        }
        let app = DemoApp()
        let scene = app.body._sceneNode
        print("sui6=\(scene.kind) \(scene.title) root=\(scene.root?.kind ?? "nil") texts=\(scene.root?.children.first?.children.compactMap { $0.props["text"] }.joined(separator: ",") ?? "")")
        let sr = _SwiftUIRenderer(width: 320, height: 480)
        let sw = sr.renderScene(app.body._sceneNode)
        print("sui7=\(sw.titleString()) \(sw.contentView.subviews.count) \(sr.stats.texts.joined(separator: ","))")
    }
}
