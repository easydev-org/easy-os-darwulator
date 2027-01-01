// P2.2 SwiftUI depth gate: View rendering pipeline (VStack/HStack/ZStack,
// Text/Image/Button), modifiers (frame/padding/background/foregroundColor),
// Binding round trip, ObservableObject + @Published.
import Foundation
import SwiftUI

@Observable final class ObsModel {
    var count = 0
}
nonisolated(unsafe) var _dwLastObsModel: ObsModel? = nil
func _dwMakeObsModel() -> ObsModel { let m = ObsModel(); _dwLastObsModel = m; return m }

struct ObsHost: View {
    @State var model = _dwMakeObsModel()
    var body: some View {
        VStack {
            Text("c=\(model.count)")
            Button("inc") { model.count += 1 }
        }
    }
}

struct SButton: ButtonStyle { func makeBody(configuration: Configuration) -> some View { Text("B:\(configuration.labelText)") } }
struct SToggle: ToggleStyle { func makeBody(configuration: Configuration) -> some View { Text("T:\(configuration.isOn ? "on" : "off")") } }
struct SLabel: LabelStyle { func makeBody(configuration: Configuration) -> some View { Text("L:\(configuration.titleText)") } }
struct SForm: FormStyle { func makeBody(configuration: Configuration) -> some View { Text("F") } }
struct SGroupBox: GroupBoxStyle { func makeBody(configuration: Configuration) -> some View { Text("G") } }
struct SMenu: MenuStyle { func makeBody(configuration: Configuration) -> some View { Text("M") } }
struct STab: TabViewStyle { func makeBody(configuration: Configuration) -> some View { Text("Tab") } }
struct SPicker: PickerStyle { func makeBody(configuration: Configuration) -> some View { Text("P") } }
struct STextField: TextFieldStyle { func makeBody(configuration: Configuration) -> some View { Text("TF") } }

@main
struct SwiftUIProbe {
    static func main() {
        let view = VStack(alignment: .leading, spacing: 4) {
            Text("Hello").font(.title).foregroundColor(.red)
            HStack(spacing: 8) {
                Image(systemName: "star")
                Text("World")
            }
            Button("Tap") { }
        }
        .padding(10)
        .background(Color(red: 0.2, green: 0.3, blue: 0.4))

        let r = _SwiftUIRenderer(width: 400, height: 300)
        _ = r.render(view)
        let n = r.rootNode
        print("render=root=\(n != nil) frames=\(n?.frames.count ?? 0) kind=\(n?.kind ?? "")")
        if let f = n?.frames.last {
            print("frame=w=\(Int(f.width)) h=\(Int(f.height))")
        } else {
            print("frame=none")
        }

        // State + Binding round trip
        var count = 0
        let b = Binding<Int>(get: { count }, set: { count = $0 })
        b.wrappedValue = 5
        print("binding=value=\(b.wrappedValue) count=\(count)")

        // ObservableObject
        final class Model: ObservableObject {
            @Published var name: String = "initial"
        }
        let m = Model()
        m.name = "updated"
        print("observed=name=\(m.name)")

        // ---- NSViewRepresentable: makeNSView/updateNSView are called and the
        // resulting AppKit view is hosted in the AppKit tree ----
        final class Rep: NSViewRepresentable {
            typealias NSViewType = NSTextField
            var label: String
            static var made = 0
            static var updated = 0
            init(label: String) { self.label = label }
            func makeNSView(context: Context) -> NSTextField {
                Rep.made += 1
                return NSTextField.labelWithString(label)
            }
            func updateNSView(_ nsView: NSTextField, context: Context) {
                Rep.updated += 1
                nsView.stringValue = label
            }
        }
        struct RepHost: View {
            var body: some View {
                VStack {
                    Text("Host")
                    Rep(label: "Native")
                }
            }
        }
        let rr = _SwiftUIRenderer(width: 200, height: 60)
        _ = rr.render(RepHost())
        func findRep(_ n: _VNode?) -> _VNode? {
            guard let n = n else { return nil }
            if n.kind == "ViewRepresentable" { return n }
            for c in n.children { if let r = findRep(c) { return r } }
            return nil
        }
        let repNode = findRep(rr.rootNode)
        let hosted = repNode?.nsView as? NSTextField
        let hostClass = repNode?.nsView.map { String(describing: type(of: $0)) } ?? "none"
        print("repr=made=\(Rep.made) updated=\(Rep.updated) view=\(hosted?.stringValue ?? "nil") cls=\(hostClass) calls=\(rr.stats.representableCalls.count)")
        let rwin = _SwiftUIRenderer(width: 200, height: 60)
        let w = rwin.renderScene(WindowGroup("RepWin") { RepHost() }._sceneNode)
        var tvFound = false
        func walk(_ v: NSView) {
            if let tf = v as? NSTextField, tf.stringValue == "Native" { tvFound = true }
            for sub in v.subviews { walk(sub) }
        }
        walk(w.contentView)
        print("reprwin=title=\(w.title) hosted=\(tvFound) kinds=\(rwin.stats.sceneKinds.joined(separator: "+"))")

        // ---- Scene tree: WindowGroup + Settings + MenuBarExtra ----
        struct SceneProbe: Scene {
            var body: some Scene {
                WindowGroup("Main") { Text("main") }
                Settings { Text("settings") }
                MenuBarExtra("Tray", systemImage: "star") { Text("tray") }
            }
        }
        let sr = _SwiftUIRenderer(width: 100, height: 40)
        let sn = SceneProbe().body._sceneNode
        _ = sr.renderScene(sn)
        print("scenes=kinds=\(sr.stats.sceneKinds.joined(separator: "+")) titles=\(sn.children.map { $0.title }.joined(separator: ","))")

        // ---- @Observable + @State object + renderUntilStable invalidation ----
        let or = _SwiftUIRenderer(width: 160, height: 60)
        let ctx = or.render(ObsHost())
        let before = or.stats.texts
        let host = ObsHost()
        let ctx2 = or.renderUntilStable(host, actions: [{ _dwLastObsModel?.count += 1 }])
        print("observable=tracked=\(or.stats.observationTracked) rerenders=\(or.stats.rerenders) text=\(or.stats.texts.joined(separator: ",")) ctx=\(ctx.ops.count > 0) count=\(_dwLastObsModel?.count ?? -1) ctx2=\(ctx2.ops.count > 0) before=\(before.count)")
        // ---- P2.2: modifiers help / accessibilityElement / popoverCore ----
        struct ModProbe: View {
            @State var show = true
            var body: some View {
                VStack {
                    Text("host").help("tooltip-text").accessibilityElement(children: 1)
                    Text("anchor").popoverCore(isPresented: $show, attachmentAnchor: 0, arrowEdges: 0) {
                        Text("pop-content")
                    }
                }
            }
        }
        let mr = _SwiftUIRenderer(width: 240, height: 160)
        let _ = mr.render(ModProbe())
        let helpOK = mr.stats.helpTexts.contains("tooltip-text")
        let elemOK = mr.stats.accessibilityElements >= 1
        let popOK = mr.stats.popoverCoreCalls >= 1 && mr.stats.popovers >= 1
        let popText = mr.stats.texts.contains("pop-content")
        print("mods=help=\(helpOK) element=\(elemOK) popover=\(popOK) popText=\(popText)")

        // ---- P2.2 slice 3: containerRelativeFrame(length:) / contentTransition /
        //      geometryGroup / scrollClipDisabled / overlay shape style ----
        struct Mod3Probe: View {
            var body: some View {
                VStack {
                    Text("half").containerRelativeFrame(3) { len, count in len * 0.5 }
                    Text("quarter").containerRelativeFrame(1) { len, count in len / CGFloat(count) }
                    Text("plain").containerRelativeFrame(3)
                    Text("trans").contentTransition(.opacity)
                    Text("group").geometryGroup().scrollClipDisabled()
                    Color(red: 0, green: 0, blue: 1).frame(width: 20, height: 20)
                        .overlay(HierarchicalShapeStyle.primary)
                        .coordinateSpace(name: "probe")
                }
            }
        }
        let m3 = _SwiftUIRenderer(width: 200, height: 100)
        let _ = m3.render(Mod3Probe())
        print("mods3=rel=\(m3.stats.containerRelativeFrames >= 3) trans=\(m3.stats.contentTransitions.contains("opacity")) group=\(m3.stats.geometryGroups >= 1) overlay=\(m3.stats.overlays >= 1)")

        // ---- P2.2 slice 4: internal/private modifiers + menu ----
        struct PrivProbe: View {
            var body: some View {
                VStack {
                    Text("p1")._statusBarHidden(true)
                    Text("p2")._safeAreaInsets(EdgeInsets(top: 4, leading: 0, bottom: 0, trailing: 0))
                    Text("p3")._tightPadding()
                    Text("p4")._automaticPadding()._ignoresAutomaticPadding(true)
                    Text("p5")._listLinkedGroup(true)
                    Text("p6")._colorMatrix(_ColorMatrix())._backdropEffect { _ in Text("be") }
                    Text("p8")._trait(_ZIndexTraitKey.self, 1.0)
                    Text("p9")._addingBackgroundGroup()._addingBackgroundLayer()
                    Text("p10")._defaultContext()._detached { _ in Text("det") }
                    Text("p11")._texturedSegmentedControlStyle()._untagged()
                    Menu("File") { Button("New") {} }
                }.frame(width: 200, height: 200)
            }
        }
        let m4 = _SwiftUIRenderer(width: 200, height: 200)
        let _ = m4.render(PrivProbe())
        let expected: Set<String> = ["_statusBarHidden", "_safeAreaInsets", "_tightPadding", "_automaticPadding", "_ignoresAutomaticPadding", "_listLinkedGroup", "_colorMatrix", "_backdropEffect", "_trait", "_addingBackgroundGroup", "_addingBackgroundLayer", "_defaultContext", "_detached", "_texturedSegmentedControlStyle", "_untagged"]
        let got = Set(m4.stats.privateModifiers)
        let allPrivate = expected.isSubset(of: got)
        print("mods4=private=\(allPrivate) count=\(got.count) statusBar=\(m4.stats.statusBarHiddenCount) safe=\(m4.stats.safeAreaInsetModifiers.count) tight=\(m4.stats.tightPaddingCount) menu=\(m4.stats.texts.contains("[menu:File]") || m4.stats.texts.contains("[menu:New]"))")

        // ---- P2.2 slice 5: generic style makeBody (button/toggle/label/form/groupBox/menu/tab/picker/textField) ----
        struct SProbe: View {
            var body: some View {
                VStack {
                    Button("b1") {}.buttonStyle(SButton())
                    Toggle("t1", isOn: .constant(true)).toggleStyle(SToggle())
                    Label("l1", systemImage: "star").labelStyle(SLabel())
                    Form { Text("f1") }.formStyle(SForm())
                    GroupBox("g1") { Text("g2") }.groupBoxStyle(SGroupBox())
                    Menu("m1") { Button("mi") {} }.menuStyle(SMenu())
                    TabView { Text("tab1") }.tabViewStyle(STab())
                    Picker("p1", selection: .constant(0)) { Text("o1") }.pickerStyle(SPicker())
                    TextField("tf1", text: .constant("")).textFieldStyle(STextField())
                }.frame(width: 300, height: 300)
            }
        }
        let m5 = _SwiftUIRenderer(width: 300, height: 300)
        let _ = m5.render(SProbe())
        let t5 = m5.stats.texts
        let s5 = Set(m5.stats.styleApplications.map { $0.split(separator: ":").first.map(String.init) ?? "" })
        let want5: Set<String> = ["buttonStyle", "toggleStyle", "labelStyle", "formStyle", "groupBoxStyle", "menuStyle", "tabViewStyle", "pickerStyle", "textFieldStyle"]
        print("mods5=styles=\(want5.isSubset(of: s5)) count=\(s5.count) text=\(t5.contains("B:b1") && t5.contains("T:on") && t5.contains("L:l1")) other=\(t5.contains("Tab") && t5.contains("P") && t5.contains("TF"))")

        // ---- P2.2 slice 6: PhaseAnimator phase stepping + KeyframeAnimator value evaluation ----
        struct PhProbe: View {
            var body: some View {
                PhaseAnimator([0, 1, 2]) { p in Text("ph=\(p)") }.frame(width: 100, height: 20)
            }
        }
        struct KfProbe: View {
            var body: some View {
                KeyframeAnimator(initialValue: 0.0) { v in Text("kf=\(v)") } keyframes: { _ in
                    LinearKeyframe(10.0, duration: 2.0)
                }.frame(width: 100, height: 20)
            }
        }
        _dwPhaseIndex = 2
        let ph = _SwiftUIRenderer(width: 100, height: 20)
        let _ = ph.render(PhProbe())
        _dwPhaseIndex = 0
        _dwKeyframeTime = 0.5
        let kf = _SwiftUIRenderer(width: 100, height: 20)
        let _ = kf.render(KfProbe())
        _dwKeyframeTime = 0.0
        let tl = KeyframeTimeline(initialValue: 0.0) { LinearKeyframe(10.0, duration: 2.0) }
        print("mods6=phase=\(ph.stats.texts.contains("ph=2") && ph.stats.phaseAnimatorPhases == [0, 1, 2]) all=\(ph.stats.phaseAnimatorTexts == ["ph=0", "ph=1", "ph=2"]) kf=\(kf.stats.texts.contains("kf=5.0")) trail=\(kf.stats.keyframeEvaluated == ["kf=0.0,kf=5.0,kf=10.0"]) tl=\(tl.value(time: 0.0))/\(tl.value(time: 1.0))/\(tl.value(time: 2.0)) dur=\(tl.duration)")
        // ---- P2.2 (P0-1): Animation curve / deterministic frames + Transition descriptors ----
        print("anim2=curve=\(_dwAnimCurve("easeIn", 0.5))/\(_dwAnimCurve("easeOut", 0.5))/\(_dwAnimCurve("linear", 0.5))/\(_dwAnimCurve("spring", 1.0)) desc=\(_dwAnimDescriptor(.easeInOut)) val=\(_dwAnimValue(.linear, at: 0.25))")
        struct AnimProbe: View {
            var body: some View {
                Text("A").frame(width: 100, height: 20).animation(.easeInOut)
            }
        }
        _dwSetAnimationProgress(0.0)
        let ra0 = _SwiftUIRenderer(width: 100, height: 20)
        _ = ra0.render(AnimProbe())
        _dwSetAnimationProgress(0.5)
        let ra5 = _SwiftUIRenderer(width: 100, height: 20)
        _ = ra5.render(AnimProbe())
        _dwSetAnimationProgress(1.0)
        let ra1 = _SwiftUIRenderer(width: 100, height: 20)
        _ = ra1.render(AnimProbe())
        _dwSetAnimationProgress(nil)
        let f0 = ra0.stats.animationFrames.first ?? "", f5 = ra5.stats.animationFrames.first ?? "", f1 = ra1.stats.animationFrames.first ?? ""
        print("anim3=frame=\(ra5.stats.animationFrames.count == 1) label=\(ra5.stats.animations.first ?? "") p=\(ra5.stats.animationProgress) t0=\(f0.contains("t=0.0 alpha=0.25 scale=0.8")) t5=\(f5.contains("t=0.5 alpha=0.625 scale=0.9")) t1=\(f1.contains("t=1.0 alpha=1.0 scale=1.0")) text=\(ra5.stats.texts.contains("A"))")
        struct TransProbe: View {
            var body: some View {
                VStack {
                    Text("m").frame(width: 100, height: 20).transition(.move(edge: .leading).combined(with: .opacity))
                    Text("s").frame(width: 100, height: 20).transition(.asymmetric(insertion: .scale, removal: .opacity))
                    Text("p").frame(width: 100, height: 20).transition(.push(from: .bottom))
                }
            }
        }
        _dwSetAnimationProgress(0.25)
        let rt = _SwiftUIRenderer(width: 100, height: 60)
        _ = rt.render(TransProbe())
        _dwSetAnimationProgress(nil)
        let td = rt.stats.transitionDetails
        print("trans2=names=\(rt.stats.transitions.joined(separator: "|")) details=\(td.count) move=\(td.count > 0 && td[0].contains("move(edge:leading)+opacity") && td[0].contains("p=0.75") && td[0].contains("dx=-0.75") && td[0].contains("alpha=0.25")) asym=\(td.count > 1 && td[1].contains("asymmetric(scale&opacity)")) push=\(td.count > 2 && td[2].contains("push(from:bottom)") && td[2].contains("dy=0.75")) p0=\(rt.stats.transitionProgress)")
        let gm = _dwTransitionGeometry("move(edge:leading)+opacity", progress: 0.25)
        let gs = _dwTransitionGeometry("scale", progress: 0.5)
        let gl = _dwTransitionGeometry("slide", progress: 0.5)
        let ga = _dwTransitionGeometry("asymmetric(scale&opacity)", progress: 0.5)
        print("trans3=move=\(gm.alpha),\(gm.dx),\(gm.dy) scale=\(gs.scale) slide=\(gl.dy) asym=\(ga.alpha),\(ga.scale) ident=\(_dwTransitionGeometry("identity", progress: 0.5).alpha == 1.0)")
        print("SWIFTUI_PROBE_DONE")
    }
}
