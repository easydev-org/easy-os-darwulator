import Foundation
import CoreGraphics
import AppKit
import SwiftUI

struct EffectsProbe: View {
    var body: some View {
        VStack(spacing: 4) {
            Text("Base").foregroundColor(.red).padding(4)
                .background(Color.yellow)
                .cornerRadius(4)
                .opacity(0.9)
                .shadow(radius: 2)
            Text("Blur").blur(radius: 6)
            Text("Gray").grayscale(0.5)
            Text("Rot").rotationEffect(.degrees(15))
            Text("Scale").scaleEffect(1.5)
            Text("Hidden").hidden()
            Text("Z").zIndex(3).layoutPriority(2)
            Text("Track").kerning(1.5).tracking(2.0).lineSpacing(3.0).baselineOffset(1.0)
            Text("Hit").allowsHitTesting(false).disabled(true).contentShape(Rectangle())
            Text("Fix").fixedSize(horizontal: true, vertical: true)
            Text("Overlay").overlay(Color.blue.opacity(0.4))
            Rectangle().fill(Color.green).frame(width: 20, height: 10)
                .overlay(Color.red, in: Circle())
                .background(Color.black, in: Capsule())
                .clipShape(RoundedRectangle(cornerRadius: 3))
        }
        .frame(width: 140, height: 220)
    }
}

struct TypesProbe: View {
    var body: some View {
        HStack(spacing: 6) {
            Text("A").font(.system(size: 14, weight: .semibold, design: .rounded))
            Text("B").fontWeight(.bold)
            Capsule().fill(.linearGradient(colors: [.red, .blue], startPoint: .top, endPoint: .bottom)).frame(width: 20, height: 8)
            Circle().fill(.regularMaterial).frame(width: 12, height: 12)
            UnevenRoundedRectangle(topLeadingRadius: 4).fill(.tint).frame(width: 16, height: 10)
        }
        .frame(width: 160, height: 30)
    }
}


struct CustomStyleProbe: View {
    var body: some View {
        VStack {
            Button("Go") {}.buttonStyle(TagButtonStyle())
            Label("Item", systemImage: "star").labelStyle(TagLabelStyle())
        }.frame(width: 160, height: 80)
    }
}

struct SideEffectProbe: View {
    @State var focused = true
    var body: some View {
        VStack(spacing: 2) {
            Text("Dis").disabled(true)
            Text("Focus").focused($focused)
            Text("Pres").presentationBackground(Color.red).presentationCornerRadius(16)
            Text("Scroll").scrollPosition(.constant(ScrollPosition(idType: Int.self, x: 3, y: 7)))
            Text("Bar").toolbarBackground(Color.gray)
        }.frame(width: 220, height: 160)
    }
}

struct ModifiersProbe: View {
    @State var sel: Int = 0
    var body: some View {
        VStack(spacing: 2) {
            Text("A11y")
                .accessibilityLabel("lbl")
                .accessibilityHint("hnt")
                .accessibilityValue("val")
                .accessibilityIdentifier("aid")
                .accessibilityAddTraits(.isHeader)
                .accessibilityHeading(.h2)
                .accessibilitySortPriority(4)
                .accessibilityInputLabels([Text("one")])
                .accessibilityAction(named: "Act") {}
                .accessibilityCustomContent(AccessibilityCustomContentKey("key"), Text("v"))
            Text("Focus").focusable().focusEffectDisabled()
            Text("Scroll").scrollTargetBehavior(PagingScrollTargetBehavior()).scrollIndicators(.hidden).scrollClipDisabled()
            Text("Pres").presentationDetents([.medium])
            Text("Style").buttonStyle(.borderedProminent).controlSize(.large).badge(2)
            Text("Nav").navigationTitle("Title").toolbarBackground(Color.gray)
            Text("Search").searchable(text: $text)
        }
        .frame(width: 220, height: 200)
    }
    @State var text = "q"
}

struct StylesProbe: View {
    var body: some View {
        VStack {
            Button("Go") {}
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            Text("L").labelStyle(.titleAndIcon)
            Toggle("T", isOn: .constant(true)).toggleStyle(.switch)
            ProgressView(value: 0.5).progressViewStyle(.linear)
            TextField("F", text: .constant("x")).textFieldStyle(.roundedBorder)
            Picker("P", selection: .constant(0)) { Text("a").tag(0) }.pickerStyle(.segmented)
        }
        .frame(width: 160, height: 120)
    }
}


struct StyleTag: View {
    let text: String
    var body: some View { Text(text) }
}
struct TagButtonStyle: ButtonStyle {
    func makeBody(configuration: ButtonStyleConfiguration) -> some View {
        VStack { Text("tagged"); configuration.label }
    }
}
struct TagLabelStyle: LabelStyle {
    func makeBody(configuration: LabelStyleConfiguration) -> some View {
        HStack { Text("L:"); configuration.title; configuration.icon }
    }
}

struct MyKeyframes: Keyframes {
    typealias Value = Double
    typealias Body = MyKeyframes
    var body: MyKeyframes { return self }
    func _resolve(into resolved: inout _ResolvedKeyframes<Double>, initialValue: Double, initialVelocity: Double?) {}
}

struct AnimProbe: View {
    @State var trigger = 0
    var body: some View {
        VStack(spacing: 2) {
            Text("phase").phaseAnimator([0, 1], trigger: trigger) { content, phase in
                HStack { content; Text("p\(phase)") }
            }
            Text("kf").keyframeAnimator(initialValue: 0.0, repeating: true) { content in
                HStack { content; Text("k") }
            } keyframes: { v in
                MyKeyframes()
            }
            Text("K1").keyframeAnimator(initialValue: 1.0, trigger: trigger) { content in
                HStack { content; Text("k2") }
            } keyframes: { v in
                MyKeyframes()
            }
        }.frame(width: 180, height: 100)
    }
}

struct LabeledContentProbe: View {
    var body: some View {
        VStack {
            LabeledContent("Name", value: "Ada").labeledContentStyle(MyLC())
            Gauge(value: 0.4, label: { Text("G") }).gaugeStyle(MyGauge())
            ControlGroup { Text("c1"); Text("c2") }.controlGroupStyle(MyCG())
            DisclosureGroup("Det") { Text("body") }.disclosureGroupStyle(MyDG())
        }.frame(width: 180, height: 140)
    }
}
struct MyLC: LabeledContentStyle {
    func makeBody(configuration: LabeledContentStyleConfiguration) -> some View {
        VStack { Text("LC"); configuration.label; configuration.content }
    }
}
struct MyGauge: GaugeStyle {
    func makeBody(configuration: GaugeStyleConfiguration) -> some View {
        VStack { Text("GAUGE"); configuration.label }
    }
}
struct MyCG: ControlGroupStyle {
    func makeBody(configuration: ControlGroupStyleConfiguration) -> some View {
        VStack { Text("CG"); configuration.content; configuration.label }
    }
}
struct MyDG: DisclosureGroupStyle {
    func makeBody(configuration: DisclosureGroupStyleConfiguration) -> some View {
        VStack { Text("DG"); configuration.label; configuration.content }
    }
}


struct RenderSideProbe: View {
    var body: some View {
        VStack(spacing: 2) {
            Text("hi").textCase(.uppercase)
            Text("LO").textCase(.lowercase)
            Rectangle().fill(Color.red).frame(width: 10, height: 10)
                .contentShape(Rectangle(), eoFill: true)
                .blendMode(.multiply)
        }.frame(width: 100, height: 60)
    }
}


struct SectionCanvasProbe: View {
    var body: some View {
        VStack(spacing: 2) {
            Section {
                Text("body")
            } header: {
                Text("head")
            } footer: {
                Text("foot")
            }
            Canvas { ctx, size in
                ctx.fill(Path(CGRect(x: 0, y: 0, width: size.width, height: size.height)), with: .color(.red))
            }.frame(width: 20, height: 10)
        }.frame(width: 120, height: 80)
    }
}


struct GestureTabProbe: View {
    @GestureState var drag: Double = 0
    var body: some View {
        VStack(spacing: 2) {
            Text("G").gesture(
                DragGesture(minimumDistance: 4)
                    .updating($drag) { _, state, _ in state = 1 }
                    .onChanged { _ in }
                    .onEnded { _ in }
            )
            TabView(selection: .constant(0)) {
                Tab("One", systemImage: "1.circle", value: 0) { Text("TabOne") }
                Tab("Two", systemImage: "2.circle", value: 1) { Text("TabTwo") }
            }
        }.frame(width: 120, height: 60)
    }
}

@main
struct Main {
    static func main() {
        // 1) Render effects probe and collect observability stats.
        let r = _SwiftUIRenderer(width: 200, height: 240)
        let ctx = r.render(EffectsProbe())
        let s = r.stats
        print("effects=texts=\(s.texts.joined(separator: ","))")
        print("effects=blur=\(s.blurRadii) gray=\(s.effectModifiers) hidden=\(s.hiddenCount) hit=\(s.hitTestingDisabled)")
        print("effects=z=\(s.zIndices) prio=\(s.layoutPriorities) kern=\(s.kernings) track=\(s.trackings) line=\(s.lineSpacings) base=\(s.baselineOffsets)")
        print("effects=shapes=\(s.contentShapes) ops=\(ctx.ops.count)")
        // Frames are recorded for Text nodes; rotation/scale move childRects.
        var rects: [String] = []
        func walk(_ n: _VNode) {
            if n.kind == "Text" { rects.append("\(n.props["text"] ?? ""):\(Int(n.frames.first?.minX ?? -1)),\(Int(n.frames.first?.minY ?? -1))") }
            for c in n.children { walk(c) }
        }
        if let root = r.rootNode { walk(root) }
        print("effects=rects=\(rects.joined(separator: "|"))")

        // 2) Value types / shapes / state behavior.
        print("angle=\(Angle(degrees: 180).radians) spring=\(Spring(response: 0.5, dampingRatio: 0.8).bounce)")
        print("curve=\(UnitCurve.linear.value(at: 0.25))")
        var p = Path(CGRect(x: 0, y: 0, width: 10, height: 20))
        p.addLine(to: CGPoint(x: 20, y: 20))
        let b = p.boundingRect
        let moved = p.offsetBy(dx: 5, dy: 5).boundingRect
        print("path=\(Int(b.width))x\(Int(b.height)) moved=\(Int(moved.minX)),\(Int(moved.minY)) elements=\(p.elements.count)")
        var sp = ViewSpacing()
        var sp2 = ViewSpacing(); sp2.top = 12; sp2.trailing = 8
        sp.formUnion(sp2)
        print("spacing=\(Int(sp.top)) \(Int(sp.distance(to: sp2, along: .vertical)))")
        let rr = RectangleCornerRadii(topLeading: 1, bottomLeading: 2, bottomTrailing: 3, topTrailing: 4)
        print("radii=\(rr.topLeading),\(rr.topLeading),\(rr.bottomTrailing),\(rr.topTrailing) anim=\(rr.animatableData.first)")
        var tx = Transaction()
        tx[ProbeTxKey.self] = 7
        print("tx=\(tx[ProbeTxKey.self])")
        var bnd = Binding.constant(3)
        bnd = bnd.transaction(Transaction())
        print("binding=\(bnd.wrappedValue) trans=\(bnd.transaction.isEmpty)")
        let ev = EnvironmentValues.current
        print("env=\(ev.colorScheme) \(ev.multilineTextAlignment) \(ev.contentTransition == .identity) \(ev.labelsVisibility)")
        print("key=\(KeyEquivalent("x").character) mods=\(EventModifiers([.command, .option]).rawValue) kc=\(KeyboardShortcut.defaultAction.key == .return)")
        print("gradient=\(Gradient(stops: [.init(color: .red, location: 0.25), .init(color: .blue, location: 0.75)]).stops.count)")
        print("color=\(Color(red: 1, green: 0, blue: 0).mix(with: .blue, by: 0.5).hexString)")
        var cacheZ = ()
        var cacheV = ()
        print("zstack=\(ZStackLayout().sizeThatFits(proposal: ProposedViewSize(width: 10, height: 20), subviews: LayoutSubviews(nodes: [], sizes: []), cache: &cacheZ))")
        print("layoutprops=\(VStackLayout().sizeThatFits(proposal: ProposedViewSize(width: nil, height: nil), subviews: LayoutSubviews(nodes: [], sizes: []), cache: &cacheV))")
        print("alert=\(Alert(title: Text("t"), primaryButton: .default(Text("ok")), secondaryButton: nil).sideBySideButtons)")

        // 3) GraphicsContext fill/stroke emits ops.
        let rctx = _SwiftUIRenderer(width: 20, height: 20)
        let gctx = rctx.render(EmptyView())
        var gc = GraphicsContext(ctx: gctx)
        gc.fill(Path(CGRect(x: 0, y: 0, width: 10, height: 10)), with: .color(.red))
        gc.stroke(Path(CGRect(x: 2, y: 2, width: 8, height: 8)), with: .color(.blue), lineWidth: 2)
        print("gctx=ops=\(gctx.ops.count > 0)")

        // 4) Types probe renders.
        let r2 = _SwiftUIRenderer(width: 200, height: 40)
        _ = r2.render(TypesProbe())
        print("types=texts=\(r2.stats.texts.joined(separator: ","))")

        // 5) List/ProgressView/TextField generic API behavior
        let r3 = _SwiftUIRenderer(width: 160, height: 80)
        _ = r3.render(VStack {
            List { Text("row1"); Text("row2") }
            ProgressView(value: 0.5)
            TextField("name", text: .constant("x"))
        }.frame(width: 160, height: 80))
        print("api=texts=\(r3.stats.texts.joined(separator: ","))")

        // 6) Transition/phase helpers
        print("transition=\(OpacityTransition() is Transition) anim=\(Animation.smooth == Animation.smooth)")

        // 7) Accessibility / focus / scroll / presentation / style modifiers.
        let r4 = _SwiftUIRenderer(width: 240, height: 220)
        _ = r4.render(ModifiersProbe())
        let s4 = r4.stats
        print("a11y=labels=\(s4.accessibilityLabels) hints=\(s4.accessibilityHints) values=\(s4.accessibilityValues) ids=\(s4.accessibilityIdentifiers)")
        print("a11y=traits=\(s4.accessibilityTraits) headings=\(s4.accessibilityHeadings) prio=\(s4.accessibilitySortPriorities) inputs=\(s4.accessibilityInputLabels) actions=\(s4.accessibilityActions)")
        print("focus=\(s4.focusModifiers) scroll=\(s4.scrollModifiers) pres=\(s4.presentationModifiers) search=\(s4.searchText) toolbar=\(s4.toolbarItems)")
        print("styles=\(s4.styleModifiers)")
        let r5 = _SwiftUIRenderer(width: 180, height: 140)
        _ = r5.render(StylesProbe())
        print("styles2=\(r5.stats.styleModifiers) texts=\(r5.stats.texts.joined(separator: ","))")
        let r6 = _SwiftUIRenderer(width: 180, height: 100)
        _ = r6.render(CustomStyleProbe())
        print("custom=\(r6.stats.texts.joined(separator: ",")) styles=\(r6.stats.styleModifiers)")
        let r7 = _SwiftUIRenderer(width: 240, height: 180)
        _ = r7.render(SideEffectProbe())
        let s7 = r7.stats
        print("side=dis=\(s7.disabledCount) focus=\(s7.focusDetails) scroll=\(s7.scrollOffsets)")
        print("side=pres=\(s7.presentationModifiers) presBg=\(s7.presentationBackgrounds) radii=\(s7.cornerRadii) toolbarBg=\(s7.toolbarBackgrounds)")
        // pixel check: disabled Text drawn at ~45% alpha and focus ring drawn
        let r8 = _SwiftUIRenderer(width: 240, height: 180)
        _ = r8.render(SideEffectProbe())
        var ring = 0
        // Access the rendered raster via a fresh render context (pixel probe).
        let rc8 = _SwiftUIRenderer(width: 240, height: 180)
        let cx8 = rc8.render(SideEffectProbe())
        for x in 0..<240 { for y in 0..<180 { let c = cx8.rasterPixel(x: x, y: y); if c.b > 200 && c.r < 60 && c.g > 90 && c.g < 170 { ring += 1 } } }
        print("side=ringPixels=\(ring > 0) disabledAlpha=\(r7.stats.disabledCount == 1)")
        let r9 = _SwiftUIRenderer(width: 200, height: 120)
        _ = r9.render(AnimProbe())
        let s9 = r9.stats
        print("anim=phase=\(s9.phaseAnimatorCalls) phases=\(s9.phaseAnimatorPhases) kf=\(s9.keyframeAnimatorCalls) vals=\(s9.keyframeValues)")
        print("anim=texts=\(s9.texts.joined(separator: ","))")
        let r10 = _SwiftUIRenderer(width: 200, height: 160)
        _ = r10.render(LabeledContentProbe())
        print("cfg=texts=\(r10.stats.texts.joined(separator: ",")) styles=\(r10.stats.styleModifiers)")
        // 10) Apple-kind-aligned enums / structs (P27.3v).
        let phase = ScrollTransitionPhase.topLeading
        print("enumcheck=\(ScrollBounceBehavior.basedOnSize == .basedOnSize) \(TextSelectionAffinity.downstream == .downstream) \(TouchBarItemPresence.required("x") == .required("x")) \(phase.isIdentity) \(ScrollTransitionPhase.identity.isIdentity)")
        print("enumcheck2=orient=\(InterfaceOrientation.allCases.count) menu=\(MenuOrder.fixed == .fixed) sym=\(SymbolRenderingMode.palette == .palette) win=\(WindowLevel.floating == .floating) wl=\(WindowLevel.automatic == .normal)")
        print("enumcheck3=\(WritingToolsBehavior.disabled == .disabled) \(ScrollIndicatorVisibility.hidden == .hidden) \(Shader.Argument.float(1.5) == Shader.Argument.float(1.5)) \(Text.LineStyle.single == Text.LineStyle(pattern: .solid)) \(Text.DateStyle.timer == .timer)")
        // 11) textCase / contentShape(eoFill) / blendMode(BlendMode) real effects (P27.3w).
        let r11 = _SwiftUIRenderer(width: 120, height: 80)
        let c11 = r11.render(RenderSideProbe())
        print("renderSide=texts=\(r11.stats.texts.joined(separator: ",")) eoFill=\(r11.stats.eoFillShapes) blend=\(c11.ops.contains { $0.name == "setBlendMode" })")
        // 12) Section header/content/footer + Canvas(GraphicsContext) (P27.3y).
        let r12 = _SwiftUIRenderer(width: 140, height: 100)
        let c12 = r12.render(SectionCanvasProbe())
        print("sectionCanvas=texts=\(r12.stats.texts.joined(separator: ",")) canvasOps=\(c12.ops.count > 0) colResolved=\(Color.red.resolve(in: EnvironmentValues()).opacity)")
        // 13) Gesture wrapper (GestureStateGesture) + TabContentBuilder TabView (P27.3z).
        let r13 = _SwiftUIRenderer(width: 140, height: 80)
        _ = r13.render(GestureTabProbe())
        let sel = TextSelection(insertionPoint: "abc".startIndex)
        print("gestureTab=texts=\(r13.stats.texts.joined(separator: ",")) kinds=\(r13.stats.gestureKinds.sorted().joined(separator: ",")) drags=\(r13.stats.dragEvents > 0) insert=\(sel.isInsertion) resolved=\(Color.red.resolve(in: EnvironmentValues()).red)")
        print("P273_TEST_DONE")
    }
}

struct ProbeTxKey: TransactionKey {
    static var defaultValue: Int { 0 }
}
