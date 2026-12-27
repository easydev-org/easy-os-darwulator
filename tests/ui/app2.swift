import Foundation
import CoreGraphics
import QuartzCore
import AppKit
import SwiftUI
import Observation

// ---- helpers for tests ----

@objc(EventTarget)
class EventTarget: NSObject {
    var log: [String] = []
    var count = 0
    @objc func onAction(_ sender: AnyObject?) -> Void { count += 1; log.append("action") }
    @objc func onTap(_ sender: AnyObject?) -> Void { log.append("tap") }
    @objc func onMenu(_ sender: AnyObject?) -> Void { log.append("menu") }
    @objc func windowWillClose(_ note: NSObject?) -> Void { log.append("willClose") }
}

class TestWindowDelegate: NSObject, NSWindowDelegate {
    var log: [String] = []
    func windowDidBecomeKey(_ notification: NSNotification) { log.append("didBecomeKey") }
    func windowDidResignKey(_ notification: NSNotification) { log.append("didResignKey") }
    func windowWillClose(_ notification: NSNotification) { log.append("willClose") }
    func windowDidResize(_ notification: NSNotification) { log.append("didResize") }
    func windowShouldClose(_ sender: NSWindow) -> Bool { log.append("shouldClose"); return allowClose }
    var allowClose = true
}

class TestAppDelegate: NSObject, NSApplicationDelegate {
    var log: [String] = []
    func applicationDidFinishLaunching(_ notification: NSNotification) { log.append("didFinish") }
    func applicationWillTerminate(_ notification: NSNotification) { log.append("willTerminate") }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { log.append("lastWindow"); return false }
}

class DragView: NSView {
    var log: [String] = []
    override var acceptsFirstResponder: Bool { return true }
    override func mouseDown(with event: NSEvent) {
        log.append("down@\(Int(event.location.x)),\(Int(event.location.y))")
    }
    override func mouseUp(with event: NSEvent) { log.append("up") }
    override func mouseMoved(with event: NSEvent) { log.append("move") }
    override func scrollWheel(with event: NSEvent) { log.append("scroll") }
    override func keyDown(with event: NSEvent) { log.append("key:\(event.characters ?? "")") }
}

class BubblingView: NSView {
    var log: [String] = []
    override func mouseDown(with event: NSEvent) { log.append("child"); super.mouseDown(with: event) }
}
class ParentView: NSView {
    var log: [String] = []
    override func mouseDown(with event: NSEvent) { log.append("parent") }
}

@Observable class CounterModel {
    var count = 0
    var name = "Model"
}

struct PreferenceKeyMax: PreferenceKey {
    static var defaultValue: Int = 0
    static func reduce(value: inout Int, nextValue: () -> Int) {
        value = max(value, nextValue())
    }
}

struct PreferenceKeyWidth: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

struct BoxView: View {
    let text: String
    var body: some View {
        Text(text)
            .padding(10)
            .background(Color.blue)
            .foregroundColor(.white)
    }
}

struct FixedRow: View {
    var body: some View {
        HStack(spacing: 10) {
            Text("A").frame(width: 50, height: 20)
            Text("B").frame(width: 30, height: 20)
            Spacer()
            Text("C").frame(width: 40, height: 20)
        }
        .padding(8)
        .background(Color.gray)
    }
}

struct LayoutProbe: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Title").font(.title)
            HStack(spacing: 6) {
                Color.red.frame(width: 20, height: 20)
                Color.green.frame(width: 30, height: 40)
                Text("Label")
            }
            ZStack(alignment: .topLeading) {
                Color.blue.frame(width: 100, height: 50)
                Text("Overlay").padding(4)
            }
            VStack {
                Text("top")
                Spacer(minLength: 10)
                Text("bottom")
            }
            .frame(height: 120)
            .background(Color.white)
        }
        .padding(12)
        .frame(width: 300, height: 400)
    }
}

struct ForEachListView: View {
    let items = ["one", "two", "three"]
    var body: some View {
        List {
            ForEach(items, id: \.self) { item in
                HStack {
                    Text(item)
                    Spacer()
                    Text("#\(item.count)")
                }
            }
        }
        .frame(width: 200, height: 150)
    }
}

struct GeometryProbe: View {
    var body: some View {
        GeometryReader { geo in
            VStack {
                Text("w=\(Int(geo.size.width))")
                Text("h=\(Int(geo.size.height))")
            }
        }
        .frame(width: 240, height: 120)
    }
}

struct GridProbe: View {
    var body: some View {
        Grid(horizontalSpacing: 4, verticalSpacing: 6) {
            GridRow {
                Text("r1c1").frame(width: 40, height: 18)
                Text("r1c2").frame(width: 60, height: 18)
            }
            GridRow {
                Text("r2c1").frame(width: 50, height: 22)
                Text("r2c2").frame(width: 70, height: 22)
            }
        }
        .frame(width: 200, height: 80)
    }
}

struct ShapeProbe: View {
    var body: some View {
        VStack(spacing: 4) {
            Rectangle().fill(Color.red).frame(width: 40, height: 20)
            RoundedRectangle(cornerRadius: 6).fill(Color.green).frame(width: 40, height: 20)
            Circle().stroke(Color.blue, lineWidth: 2).frame(width: 30, height: 30)
            Capsule().fill(Color.orange).frame(width: 50, height: 20)
            Ellipse().fill(Color.purple).frame(width: 40, height: 20)
            LinearGradient(colors: [.red, .blue], startPoint: .leading, endPoint: .trailing).frame(width: 60, height: 12)
            RadialGradient(colors: [.white, .black], center: .center, startRadius: 0, endRadius: 20).frame(width: 40, height: 40)
        }
        .frame(width: 120, height: 260)
    }
}

struct ModifierProbe: View {
    var body: some View {
        VStack(spacing: 4) {
            BoxView(text: "Box")
            Text("Shadowed")
                .padding(4)
                .background(Color.yellow)
                .cornerRadius(5)
                .border(Color.black, width: 1)
                .shadow(color: .gray, radius: 2, x: 1, y: 1)
            Text("Hidden").hidden()
            Text("Moved").offset(x: 5, y: 6)
            Text("Clipped").frame(width: 50, height: 20).clipped()
            Text("Opacity").opacity(0.5)
            Text("Overlay").padding(6).overlay(Text("!"), alignment: .topTrailing)
            Text("Z").zIndex(2)
        }
        .frame(width: 200, height: 300)
    }
}

struct PrefProbe: View {
    @State var seen = 0
    var body: some View {
        VStack {
            Text("a").preference(key: PreferenceKeyMax.self, value: 3)
            Text("b").preference(key: PreferenceKeyMax.self, value: 7)
            Text("c").preference(key: PreferenceKeyMax.self, value: 5)
        }
        .onPreferenceChange(PreferenceKeyMax.self) { v in seen = v }
        .frame(width: 100, height: 80)
    }
}

struct NavProbe: View {
    @State var path: [String] = []
    var body: some View {
        NavigationStack(path: $path) {
            VStack {
                Text("Root")
                NavigationLink("Go", value: "detail")
            }
            .navigationDestination(for: String.self) { value in
                Text("Detail:\(value)")
            }
        }
        .frame(width: 200, height: 150)
    }
}

struct SheetProbe: View {
    @State var show = true
    @State var showAlert = true
    var body: some View {
        VStack {
            Text("Main")
            Button("Open") { show = true }
        }
        .sheet(isPresented: $show) {
            Text("SheetContent")
        }
        .alert("AlertTitle", isPresented: $showAlert) {
            Button("OK") {}
        }
        .frame(width: 300, height: 300)
    }
}

struct CustomModifier: ViewModifier {
    let pad: CGFloat
    func body(content: Content) -> some View {
        content.padding(pad).background(Color.cyan)
    }
}

struct ModifierTestView: View {
    var body: some View {
        Text("Modified").modifier(CustomModifier(pad: 12))
    }
}

struct ObservableProbe: View {
    let model: CounterModel
    var body: some View {
        VStack {
            Text("count=\(model.count)")
            Text("name=\(model.name)")
            Button("Inc") { model.count += 1 }
        }
        .frame(width: 200, height: 100)
    }
}

struct EnvProbe: View {
    @Environment(\.colorScheme) var scheme
    var body: some View {
        VStack {
            Text("scheme=\(scheme.rawValue)")
        }
    }
}

struct ControlsProbe: View {
    @State var on = false
    @State var slider = 0.25
    @State var text = "hi"
    @State var step = 3
    var body: some View {
        VStack(spacing: 6) {
            Toggle("Toggle", isOn: $on)
            Slider(value: $slider, in: 0...1)
            TextField("Name", text: $text)
            Stepper("Step", value: $step, in: 0...10)
            ProgressView(value: 0.5, total: 1.0)
            Picker("Pick", selection: $text) {
                Text("A").tag("a")
                Text("B").tag("b")
            }
            Label("Label", systemImage: "star")
        }
        .frame(width: 250, height: 300)
    }
}

struct StateCounterView: View {
    @State var n = 0
    @State var label = "none"
    var body: some View {
        VStack {
            Text("n=\(n)")
            Text(label)
            Button("Bump") { n += 1; label = "bumped" }
        }
    }
}

struct FancyView: View {
    @State var flag = true
    var body: some View {
        VStack {
            Text("Fancy")
            if flag {
                Text("on")
            } else {
                Text("off")
            }
            ForEach(0..<3) { i in
                Text("i\(i)")
            }
            Group {
                Text("g1")
                Text("g2")
            }
        }
    }
}

struct MultiModifierView: View {
    var body: some View {
        VStack {
            Text("Hello World")
                .font(.title)
                .fontWeight(.bold)
                .italic()
                .underline()
                .padding(.horizontal, 4)
                .padding(.vertical, 2)
                .foregroundColor(.red)
        }
    }
}

@main
struct UITest2 {
    static func main() {
        // ================= AppKit: NSColor / NSFont =================
        let hsb = NSColor.colorWithHue(0.5, saturation: 1, brightness: 1, alpha: 1)
        print("color1=\(hsb.hexString) \(hsb.hueComponent) \(hsb.saturationComponent) \(hsb.brightnessComponent)")
        let blend = NSColor.red.blended(withFraction: 0.5, of: .blue)!
        print("color2=\(blend.hexString) hl=\(NSColor.gray.highlight(withLevel: 0.5)!.hexString) sh=\(NSColor.gray.shadow(withLevel: 0.5)!.hexString)")
        var rr: CGFloat = 0, gg: CGFloat = 0, bb: CGFloat = 0, aa: CGFloat = 0
        NSColor.systemOrange.getRed(&rr, green: &gg, blue: &bb, alpha: &aa)
        print("color3=\(rr),\(gg),\(bb),\(aa) count=\(NSColor.systemOrange.numberOfComponents) cs=\(NSColor.systemOrange.colorSpaceName)")
        let f = NSFont.boldSystemFontOfSize(16)
        print("font1=\(f.ascender) \(f.descender) \(f.leading) \(f.capHeight) \(f.xHeight) \(f.lineHeight)")
        let sz = f.size(of: "Hello")
        print("font2=\(sz.width)x\(sz.height) max=\(f.maximumAdvancement.width) mono=\(NSFont.monospacedSystemFont(ofSize: 12, weight: 0).fontName)")

        // ================= AppKit: events / responder chain =================
        let app = NSApplication.sharedApplication()
        let ad = TestAppDelegate()!
        app.delegate = ad
        let win = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 300, height: 200), styleMask: 1, backing: 0, defer: false)
        win.windowNumber = 100
        let wd = TestWindowDelegate()!
        win.delegate = wd
        let root = NSView(frame: CGRect(x: 0, y: 0, width: 300, height: 200))
        let drag = DragView(frame: CGRect(x: 10, y: 10, width: 100, height: 100))
        root.addSubview(drag)
        win.setContentView(root)
        win.makeKeyAndOrderFront(nil)
        print("ev1=\(win.isVisibleValue()) \(win.isKeyWindow) \(wd.log.joined(separator: ",")) \(app.keyWindow === win)")

        // mouse events routed to hit view
        let down = NSEvent.mouseEvent(with: .leftMouseDown, location: CGPoint(x: 20, y: 20), modifierFlags: [], timestamp: 0, windowNumber: 100, context: nil, eventNumber: 1, clickCount: 1, pressure: 1)!
        app.postEvent(down)
        let up = NSEvent.mouseEvent(with: .leftMouseUp, location: CGPoint(x: 20, y: 20), modifierFlags: [], timestamp: 0, windowNumber: 100, context: nil, eventNumber: 2, clickCount: 1, pressure: 0)!
        app.postEvent(up)
        let move = NSEvent.mouseEvent(with: .mouseMoved, location: CGPoint(x: 30, y: 30), modifierFlags: [], timestamp: 0, windowNumber: 100, context: nil, eventNumber: 3, clickCount: 0, pressure: 0)!
        app.postEvent(move)
        let scroll = NSEvent(type: .scrollWheel, location: CGPoint(x: 20, y: 20), windowNumber: 100)
        app.postEvent(scroll)
        let key = NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: [], timestamp: 0, windowNumber: 100, context: nil, characters: "x", charactersIgnoringModifiers: "x", isARepeat: false, keyCode: 7)!
        app.postEvent(key)
        // app.run() drains the queue; should finish immediately
        app.run()
        print("ev2=\(drag.log.joined(separator: ",")) firstResponder=\(win.firstResponder === drag)")

        // responder chain bubbling: child -> parent
        let parent = ParentView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
        let child = BubblingView(frame: CGRect(x: 10, y: 10, width: 50, height: 50))
        parent.addSubview(child)
        let w2 = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 200, height: 100), styleMask: 1, backing: 0, defer: false)
        w2.setContentView(parent)
        w2.makeKeyAndOrderFront(nil)
        let cd = NSEvent(type: .leftMouseDown, location: CGPoint(x: 20, y: 20), windowNumber: w2.windowNumber)
        w2.sendEvent(cd)
        print("ev3=\(child.log.joined(separator: ",")) \(parent.log.joined(separator: ","))")

        // keyDown unhandled -> beep
        let emptyWin = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 100, height: 100), styleMask: 1, backing: 0, defer: false)
        emptyWin.makeKeyAndOrderFront(nil)
        let beepsBefore = app.beepCount
        emptyWin.sendEvent(NSEvent(type: .keyDown, location: .zero, characters: "q"))
        print("ev4=\(app.beepCount - beepsBefore)")

        // window delegate: close veto, resize, resign key
        wd.allowClose = false
        win.close()
        let stillOpen = win.isVisible
        wd.allowClose = true
        win.setFrame(CGRect(x: 5, y: 5, width: 320, height: 220), display: 1)
        win.close()
        print("ev5=\(stillOpen) \(wd.log.joined(separator: ",")) \(win.isVisible)")

        // menu shortcut (Cmd+S) -> action via responder chain / delegate
        let target = EventTarget()!
        let menu = NSMenu(title: "File")
        let item = menu.addItemWithTitle("Save", action: "onMenu:", keyEquivalent: "s")
        item.target = target
        let mainMenu = NSMenu(title: "Main")
        mainMenu.addItem(item)
        app.mainMenu = mainMenu
        let menuEvent = NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: [.command], timestamp: 0, windowNumber: 0, context: nil, characters: "s", charactersIgnoringModifiers: "s", isARepeat: false, keyCode: 1)!
        let handled = app.performKeyEquivalent(menuEvent)
        print("ev6=\(handled) \(target.log.joined(separator: ",")) items=\(menu.numberOfItems()) title=\(menu.item(withTitle: "Save")?.title ?? "")")

        // control target-action + states
        let btn = NSButton.buttonWithTitle("OK", target: target, action: "onAction:")
        btn.performClick(nil)
        let sw = NSSwitch()
        sw.target = target
        sw.action = "onTap:"
        sw.performClick(nil)
        print("ev7=\(target.count) \(target.log.joined(separator: ",")) switch=\(sw.state)")

        // NSTextField editing
        let tf = NSTextField.textFieldWithString("ab")
        tf.isEditable = true
        tf.keyDown(with: NSEvent(type: .keyDown, location: .zero, characters: "c"))
        tf.keyDown(with: NSEvent(type: .keyDown, location: .zero, characters: "", keyCode: 51))
        print("ev8=\(tf.stringValue) val=\(tf.doubleValue())")

        // NSSlider / NSPopUpButton / NSProgressIndicator / NSTextView
        let sl = NSSlider.sliderWithValue(0.3, minValue: 0, maxValue: 1, target: target, action: "onAction:")
        sl.setDoubleValue(2.0)
        let pop = NSPopUpButton()
        pop.addItems(withTitles: ["A", "B", "C"])
        pop.selectItem(at: 2)
        let pi = NSProgressIndicator()
        pi.setDoubleValue(40)
        let tv = NSTextView()
        tv.insertText("hello")
        print("ctl1=\(sl.doubleValue()) \(pop.numberOfItems()) \(pop.titleOfSelectedItem() ?? "") \(pi.doubleValueValue()) \(tv.string)")

        // NSStackView layout
        let stack = NSStackView(views: [
            NSView(frame: CGRect(x: 0, y: 0, width: 50, height: 20)),
            NSView(frame: CGRect(x: 0, y: 0, width: 0, height: 20)),
            NSView(frame: CGRect(x: 0, y: 0, width: 30, height: 20)),
        ])
        stack.frame = CGRect(x: 0, y: 0, width: 200, height: 40)
        stack.spacing = 10
        stack.orientation = 0
        stack.layout()
        let sf = stack.subviews.map { "\(Int($0.frame.origin.x)):\(Int($0.frame.size.width))" }.joined(separator: ",")
        print("stack=\(sf)")

        // NSStackView vertical fillEqually
        let vstack = NSStackView(views: [NSView(frame: CGRect(x: 0, y: 0, width: 40, height: 0)), NSView(frame: CGRect(x: 0, y: 0, width: 40, height: 0))])
        vstack.frame = CGRect(x: 0, y: 0, width: 40, height: 100)
        vstack.orientation = 1
        vstack.distribution = 1
        vstack.spacing = 0
        vstack.layout()
        print("stack2=\(vstack.subviews.map { Int($0.frame.size.height) })")

        // Auto Layout constraints
        let container = NSView(frame: CGRect(x: 0, y: 0, width: 400, height: 300))
        let childA = NSView(frame: CGRect(x: 0, y: 0, width: 0, height: 0))
        container.addSubview(childA)
        childA.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            childA.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
            childA.topAnchor.constraint(equalTo: container.topAnchor, constant: 30),
            childA.widthAnchor.constraint(equalToConstant: 100),
            childA.heightAnchor.constraint(equalToConstant: 50),
        ])
        container.layoutSubtreeIfNeeded()
        let f1 = childA.frame
        let childB = NSView(frame: CGRect(x: 10, y: 10, width: 20, height: 20))
        container.addSubview(childB)
        NSLayoutConstraint.activate([
            childB.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            childB.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            childB.widthAnchor.constraint(equalTo: childA.widthAnchor, multiplier: 0.5),
        ])
        container.layoutSubtreeIfNeeded()
        let f2 = childB.frame
        print("autolayout=\(f1.origin.x),\(f1.origin.y),\(f1.size.width),\(f1.size.height) \(f2.origin.x),\(f2.origin.y),\(f2.size.width),\(f2.size.height)")

        // NSBezierPath + drawing
        let drawWin = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 200, height: 100), styleMask: 1, backing: 0, defer: false)
        let drawRoot = NSView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
        drawRoot.backgroundColor = NSColor.white
        let label = NSTextField.labelWithString("Hello")
        label.frame = CGRect(x: 5, y: 5, width: 80, height: 20)
        drawRoot.addSubview(label)
        let pathView = NSView(frame: CGRect(x: 10, y: 40, width: 100, height: 50))
        drawRoot.addSubview(pathView)
        drawWin.setContentView(drawRoot)
        let snap = drawWin.snapshot()
        let names = snap.ops.map { $0.name }
        print("draw1=\(snap.ops.count) text=\(names.contains("drawText") || names.contains("drawTextInRect")) bg=\(names.contains("fill"))")
        // attributed string measurement/drawing
        let attrs = NSDictionary()
        attrs.setObject(f, forKey: NSString(utf8String: NSAttributedStringKey.font))
        attrs.setObject(NSColor.red, forKey: NSString(utf8String: NSAttributedStringKey.foregroundColor))
        let astr = NSAttributedString(string: "Attributed", attributes: attrs)
        let asz = astr.size()
        let actx = CGContext(width: 100, height: 40)
        NSGraphicsContext.setCurrent(NSGraphicsContext(cg: actx))
        astr.draw(at: CGPoint(x: 2, y: 3))
        print("draw2=\(asz.width)x\(asz.height) ops=\(actx.ops.map { $0.name }) label=\(actx.ops.last?.label ?? "")")
        NSGraphicsContext.setCurrent(nil)

        // NSAlert + NSWindowController
        let wc = NSWindowController(window: win)
        let al = NSAlert.alertWithMessageText("Title", defaultButton: "Yes", alternateButton: "No", otherButton: nil, informativeTextWithFormat: "Body")
        print("alert=\(al.messageTextString()) \(al.buttonCount()) \(al.runModal()) wc=\(wc.windowValue() === win)")

        // app delegate terminate
        app.terminate(nil)
        print("app=\(ad.log.joined(separator: ","))")

        // ================= SwiftUI: layout engine =================
        let r = _SwiftUIRenderer(width: 390, height: 844)
        _ = r.render(LayoutProbe())
        let node = r.rootNode!
        print("layout1=root=\(_rf(node.frames.first))")
        if let v = _findKind(node, "VStack") {
            print("layout2=\(v.childRects.map { _rf($0) }.joined(separator: "|"))")
            let kids = _flattenForTest(v.children)
            if kids.count >= 2 {
                let hs = _findKind(kids[1], "HStack") ?? kids[1]
                print("layout3=\(hs.childRects.map { _rf($0) }.joined(separator: "|"))")
            }
            if kids.count >= 3 {
                let zs = _findKind(kids[2], "ZStack") ?? kids[2]
                print("layout4=\(zs.childRects.map { _rf($0) }.joined(separator: "|"))")
            }
            if kids.count >= 4 {
                let inner = _findKind(kids[3], "VStack") ?? kids[3]
                print("layout6=\(inner.childRects.map { _rf($0) }.joined(separator: "|"))")
            }
        }

        // fixed row with spacer
        let r2 = _SwiftUIRenderer(width: 300, height: 100)
        _ = r2.render(FixedRow())
        let n2 = r2.rootNode!
        // root Modified(padding) -> Modified(background) -> HStack
        if let hstack = _findKind(n2, "HStack") {
            print("layout5=\(hstack.childRects.map { _rf($0) }.joined(separator: "|"))")
        }

        // ForEach + List
        let r3 = _SwiftUIRenderer(width: 200, height: 150)
        _ = r3.render(ForEachListView())
        print("list=\(r3.stats.texts.joined(separator: ",")) frames=\(r3.stats.nodeCount > 0)")

        // GeometryReader
        let r4 = _SwiftUIRenderer(width: 500, height: 500)
        _ = r4.render(GeometryProbe())
        print("geo=\(r4.stats.texts.joined(separator: ","))")

        // Grid
        let r5 = _SwiftUIRenderer(width: 200, height: 80)
        _ = r5.render(GridProbe())
        if let grid = _findKind(r5.rootNode!, "Grid") {
            let rows = grid.childRects.map { _rf($0) }
            print("grid=\(r5.stats.texts.joined(separator: ",")) rows=\(rows.joined(separator: "|"))")
        }

        // Shapes
        let r6 = _SwiftUIRenderer(width: 120, height: 260)
        let c6 = r6.render(ShapeProbe())
        let ops6 = c6.ops.map { $0.name }
        print("shapes=\(ops6.filter { $0 == "fillPath" || $0 == "strokePath" }.count) grad=\(ops6.filter { $0 == "linearGradient" || $0 == "radialGradient" }.count) ops=\(ops6.joined(separator: ","))")

        // Modifiers
        let r7 = _SwiftUIRenderer(width: 200, height: 300)
        let c7 = r7.render(ModifierProbe())
        let ops7 = c7.ops.map { $0.name }
        print("mods=texts=\(r7.stats.texts.joined(separator: ",")) rounded=\(ops7.contains("addRoundedRect")) stroke=\(ops7.contains("stroke")) clip=\(ops7.contains("clip")) alpha=\(ops7.contains("setAlpha"))")

        // PreferenceKey
        let r8 = _SwiftUIRenderer(width: 100, height: 80)
        _ = r8.render(PrefProbe())
        print("pref=\(r8.stats.preferences.joined(separator: ",")) value=\(_findModValue(r8.rootNode!, "onPreferenceChange"))")

        // NavigationStack + NavigationLink
        let r9 = _SwiftUIRenderer(width: 200, height: 150)
        _ = r9.render(NavProbe())
        print("nav1=\(r9.stats.texts.joined(separator: ",")) buttons=\(r9.stats.buttons.joined(separator: ",")) path=\(r9.stats.navigation)")
        // push destination by clicking the NSButton built from NavigationLink? Use renderScene and click.
        struct NavApp: SwiftUI.App {
            var body: some Scene {
                WindowGroup("Nav") { NavProbe() }
            }
        }
        let r9b = _SwiftUIRenderer(width: 200, height: 150)
        let navScene = NavApp().body._sceneNode
        let navWin = r9b.renderScene(navScene)
        var navBtns: [NSButton] = []
        func collect(_ v: NSView) { if let b = v as? NSButton { navBtns.append(b) }; for s in v.subviews { collect(s) } }
        collect(navWin.contentView)
        if let b = navBtns.first { b.performClick(nil) }
        _ = r9b.renderScene(navScene)
        print("nav2=btn=\(navBtns.first?.title ?? "nil") path=\(r9b.stats.navigation) texts=\(r9b.stats.texts.joined(separator: ","))")

        // Sheet + Alert
        let r10 = _SwiftUIRenderer(width: 300, height: 300)
        let c10 = r10.render(SheetProbe())
        print("sheet=\(r10.stats.sheets.joined(separator: ",")) alert=\(r10.stats.alerts.joined(separator: ",")) ops=\(c10.ops.count > 5)")

        // Custom ViewModifier
        let r11 = _SwiftUIRenderer(width: 200, height: 80)
        let c11 = r11.render(ModifierTestView())
        print("viewmod=texts=\(r11.stats.texts.joined(separator: ",")) ops=\(c11.ops.map { $0.name }.filter { $0 == "fill" }.count)")

        // @Observable
        let model = CounterModel()
        let r12 = _SwiftUIRenderer(width: 200, height: 100)
        let probe = ObservableProbe(model: model)
        let c12 = r12.renderUntilStable(probe, actions: [{
            model.count = 5
        }])
        print("observable=\(r12.stats.texts.joined(separator: ",")) rerenders=\(r12.stats.rerenders) ops=\(c12.ops.count > 0)")

        // Environment value via modifier
        let r13 = _SwiftUIRenderer(width: 200, height: 100)
        _ = r13.render(EnvProbe().environment(\.colorScheme, .dark))
        print("env=\(r13.stats.texts.joined(separator: ","))")

        // Controls render + NSButton action through AppKit tree
        let r14 = _SwiftUIRenderer(width: 250, height: 300)
        let c14 = r14.render(ControlsProbe())
        let ops14 = c14.ops.map { $0.name }
        print("controls=texts=\(r14.stats.texts.joined(separator: ",")) ops=\(ops14.filter { $0 == "fillPath" }.count) ell=\(ops14.contains("fillEllipse"))")

        // State + Button action via renderScene AppKit tree
        struct CounterApp: SwiftUI.App {
            var body: some Scene {
                WindowGroup("Counter") { StateCounterView() }
            }
        }
        let r15 = _SwiftUIRenderer(width: 200, height: 120)
        let scene15 = CounterApp().body._sceneNode
        let cwin = r15.renderScene(scene15)
        var btns: [NSButton] = []
        func collect2(_ v: NSView) { if let b = v as? NSButton { btns.append(b) }; for s in v.subviews { collect2(s) } }
        collect2(cwin.contentView)
        let before = r15.stats.texts.joined(separator: ",")
        if let b = btns.first { b.performClick(nil) }
        // re-render after state change (same scene, state boxes persist)
        _ = r15.renderScene(scene15)
        print("state=\(before) -> \(r15.stats.texts.joined(separator: ",")) btn=\(btns.first?.title ?? "")")

        // Multi modifiers and conditional branches
        let r16 = _SwiftUIRenderer(width: 300, height: 200)
        let c16 = r16.render(MultiModifierView())
        let ops16 = c16.ops.map { $0.name }
        print("multi=texts=\(r16.stats.texts.joined(separator: ",")) stroke=\(ops16.contains("stroke"))")
        let r17 = _SwiftUIRenderer(width: 300, height: 200)
        _ = r17.render(FancyView())
        print("fancy=\(r17.stats.texts.joined(separator: ","))")

        // Animations / transitions recorded
        struct AnimView: View {
            var body: some View {
                Text("Anim").animation(.easeInOut).transition(.slide)
            }
        }
        let r18 = _SwiftUIRenderer(width: 100, height: 50)
        _ = r18.render(AnimView())
        print("anim=\(r18.stats.animations.joined(separator: ",")) trans=\(r18.stats.transitions.joined(separator: ","))")

        // onTapGesture via AppKit tree
        var tapped = 0
        let tapView = Text("Tap").onTapGesture { tapped += 1 }
        let r19 = _SwiftUIRenderer(width: 100, height: 40)
        _ = r19.render(tapView)
        print("tap=\(r19.stats.tapCount)")

        // Path geometry
        var p = Path()
        p.addRoundedRect(in: CGRect(x: 0, y: 0, width: 100, height: 50), cornerSize: CGSize(width: 10, height: 10))
        let pbb = p.boundingRect
        print("path=\(p.elements.count) \(pbb.origin.x),\(pbb.origin.y),\(pbb.size.width),\(pbb.size.height) contains=\(p.contains(CGPoint(x: 50, y: 25))) empty=\(Path().isEmpty)")
        var pc = Path()
        pc.addEllipse(in: CGRect(x: 0, y: 0, width: 40, height: 40))
        print("path2=\(pc.elements.count) \(pc.boundingRect.size.width)x\(pc.boundingRect.size.height)")
    }
}

// Test helpers exposed from the renderer internals (mirror the private flatten).
func _flattenForTest(_ nodes: [_VNode]) -> [_VNode] {
    var out: [_VNode] = []
    for n in nodes {
        if n.kind == "Group" || n.kind == "ForEach" || n.kind == "Empty" {
            out.append(contentsOf: _flattenForTest(n.children))
        } else {
            out.append(n)
        }
    }
    return out
}

func _rf(_ r: CGRect?) -> String {
    guard let r = r else { return "nil" }
    func f(_ v: CGFloat) -> String {
        let scaled = (v * 10).rounded() / 10
        if scaled == scaled.rounded() { return "\(Int(scaled))" }
        return "\(scaled)"
    }
    return "\(f(r.origin.x)),\(f(r.origin.y)),\(f(r.size.width)),\(f(r.size.height))"
}

func _findKind(_ n: _VNode, _ kind: String) -> _VNode? {
    if n.kind == kind { return n }
    for c in n.children { if let f = _findKind(c, kind) { return f } }
    return nil
}

func _findModValue(_ n: _VNode, _ mod: String) -> String {
    if n.kind == "Modified", let m = n.mod, m.name == mod {
        if let key = m.prefKey, let v = n.resolvedPrefs[key] { return "\(key)=\(v)" }
    }
    for c in n.children { let r = _findModValue(c, mod); if !r.isEmpty { return r } }
    return ""
}

func _findNavPath(_ w: NSWindow) -> String {
    // Walk the view tree for NavigationStack-related buttons; path state is
    // internal, so report whether any view was rebuilt with a detail title.
    return w.title
}
