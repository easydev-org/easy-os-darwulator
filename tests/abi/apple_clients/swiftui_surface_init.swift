// P27.3z+22: Apple-SDK client for the remaining SwiftUI initializers and
// value/type surface completed in P27.3z+18 (Surface4): Button/Toggle/Picker/
// Slider/Stepper/TextField/SecureField/ProgressView/DatePicker/Gauge/GroupBox/
// Menu/MenuBarExtra/NavigationLink/NavigationSplitView/OutlineGroup/Tab/Table/
// TableColumn/Toolbar/WindowGroup/WindowPlacement/DocumentGroup/Content
// UnavailableView/AsyncImage/ShareLink/GestureState/AppStorage/SceneStorage/
// AccessibilityRotorEntry/AccessibilityFocusState/Image/Color/Font/Animation/
// AnyTransition/PhaseAnimator/KeyframeTrack/EnvironmentValues/GeometryProxy/
// GraphicsContext/Layout/Bindable/Binding/SpatialEventCollection/
// SystemFormatStyle/WindowDragGesture.
import SwiftUI
import CoreGraphics
import UniformTypeIdentifiers

struct SurfaceInitView: View {
    @State private var sel = 0
    @State private var optSel: Int? = nil
    @State private var text = "x"
    @State private var flag = true
    @State private var date = Date()
    @State private var num = 0.5
    @State private var list = [1, 2, 3]
    @FocusState private var focused: Bool
    @AccessibilityFocusState private var axFocused: Bool
    @GestureState private var drag = 0.0
    @AppStorage("probe.count") private var storedCount = 0
    @SceneStorage("probe.scene") private var sceneText = "s"

    @State private var flags: [Binding<Bool>] = [.constant(true), .constant(false)]
    private let sources = [0, 1, 2]
    private let epoch = Date(timeIntervalSince1970: 0)
    private struct EnvKey: EnvironmentKey { static let defaultValue = 0 }
    private struct LeadingID: AlignmentID { static func defaultValue(in context: ViewDimensions) -> CGFloat { return context[HorizontalAlignment.leading] } }
    private struct MyK: Keyframes {
        typealias Value = Double
        typealias Body = MyK
        var body: MyK { return self }
        func _resolve(into resolved: inout _ResolvedKeyframes<Double>, initialValue: Double, initialVelocity: Double?) {}
    }
    private struct KT { var v: Double = 0 }
    private struct Aligned: Layout {
        func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
            return CGSize(width: proposal.width ?? 0, height: proposal.height ?? 0)
        }
        func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {}
    }

    var body: some View {
        VStack(spacing: 2) {
            // Button family (image/systemImage + roles, PrimitiveButtonStyleConfiguration).
            Button("b1", systemImage: "star") {}
            Button("b2", systemImage: "star", role: .destructive) {}
            Button("b3", image: ImageResource(name: "icon", bundle: .main)) {}
            Button("b4", image: ImageResource(name: "icon", bundle: .main), role: .cancel) {}
            Button(action: {}, label: { Image(systemName: "star") })
            // Toggle family.
            Toggle("t1", isOn: $flag)
            Toggle("t2", systemImage: "star", isOn: $flag)
            Toggle("t3", image: ImageResource(name: "icon", bundle: .main), isOn: $flag)
            Toggle(isOn: $flag, label: { Text("t4") })
            Toggle(sources: flags, isOn: \.self) { Text("x") }
            Toggle("t5", sources: flags, isOn: \.self)
            // Picker family.
            Picker("p1", selection: $sel) { Text("a").tag(0) }
            Picker("p2", systemImage: "star", selection: $sel) { Text("a").tag(0) }
            Picker("p3", image: ImageResource(name: "icon", bundle: .main), selection: $sel) { Text("a").tag(0) }
            Picker(selection: $sel, content: { Text("a").tag(0) }, label: { Text("p5") })
            Picker(selection: $sel, content: { Text("a").tag(0) }, label: { Text("p6") }, currentValueLabel: { Text("cur") })
            // Slider / Stepper.
            Slider(value: $num, in: 0...1)
            Slider(value: $num, in: 0...1, step: 0.1) { Text("s") }
            Slider(value: $num, in: 0...1, label: { Text("s") }, minimumValueLabel: { Text("0") }, maximumValueLabel: { Text("1") })
            Stepper("st1", value: $sel, in: 0...10)
            Stepper("st2", value: $sel, step: 1, onEditingChanged: { _ in })
            Stepper(value: $sel, in: 0...5, step: 1, onEditingChanged: { _ in }) { Text("st3") }
            Stepper("st4", onIncrement: {}, onDecrement: {}, onEditingChanged: { _ in })
            // TextField / SecureField.
            TextField("tf1", text: $text)
            TextField("tf2", text: $text, prompt: Text("p"))
            TextField("tf3", text: $text, axis: .vertical)
            TextField("tf4", text: $text, selection: .constant(nil))
            SecureField("sf1", text: $text)
            SecureField("sf2", text: $text, prompt: Text("p"))
            // ProgressView family.
            ProgressView()
            ProgressView("pv1")
            ProgressView(value: 0.5, total: 1.0)
            ProgressView(value: 0.5) { Text("pv2") } currentValueLabel: { Text("50%") }
            ProgressView(timerInterval: epoch...Date(timeIntervalSince1970: 60), countsDown: true) { Text("pv3") }
            ProgressView(timerInterval: epoch...Date(timeIntervalSince1970: 60), countsDown: true)
            // DatePicker / Gauge / GroupBox.
            DatePicker("dp1", selection: $date, in: epoch...Date(timeIntervalSince1970: 90))
            DatePicker(selection: $date, in: epoch..., displayedComponents: .date) { Text("dp2") }
            Gauge(value: 0.5, in: 0...1) {
                Text("g")
            } currentValueLabel: {
                Text("50")
            } minimumValueLabel: {
                Text("0")
            } maximumValueLabel: {
                Text("1")
            }
            Gauge(value: 0.5, in: 0...1, label: { Text("g2") }, currentValueLabel: { Text("50") }, minimumValueLabel: { Text("0") }, maximumValueLabel: { Text("1") }, markedValueLabels: { Text("m") })
            GroupBox(label: Text("gb")) { Text("body") }
            GroupBox { Text("gb2") }
            // Menu / MenuBarExtra / MenuButton.
            Menu("m1") { Button("a") {} }
            Menu("m2", systemImage: "star") { Button("a") {} }
            Menu("m3", image: ImageResource(name: "icon", bundle: .main)) { Button("a") {} }
            Menu(content: { Button("a") {} }, label: { Text("m4") }, primaryAction: {})
            MenuButton("mb") { Button("a") {} }
            // NavigationLink / NavigationSplitView.
            NavigationLink("nl1", isActive: .constant(false)) { Text("d") }
            NavigationLink("nl2", destination: Text("d"), isActive: .constant(false))
            NavigationLink(destination: Text("d"), tag: 1, selection: $optSel) { Text("nl3") }
            NavigationLink(destination: Text("d"), isActive: .constant(false)) { Text("nl4") }
            NavigationSplitView(columnVisibility: .constant(.all)) { Text("sidebar") } content: { Text("content") } detail: { Text("detail") }
            NavigationSplitView { Text("sidebar") } detail: { Text("detail") }
            // OutlineGroup.
            OutlineGroup(OutlineNode.samples, id: \.id, children: \.children) { node in Text(node.name) }
            // Tab.
            TabView(selection: $sel) {
                Tab("one", systemImage: "1.circle", value: 0) { Text("tab1") }
                Tab("two", systemImage: "2.circle", value: 1) { Text("tab2") }
                Tab(value: 2) { Text("tab3") }
                Tab("role", systemImage: "1.circle", value: 3, role: .search) { Text("tab4") }
            }
            // Table.
            Table(of: SurfaceRow.self) {
                TableColumn("Name") { (row: SurfaceRow) in Text(row.name) }
                TableColumn("Value") { (row: SurfaceRow) in Text("\(row.id)") }
            } rows: {
                TableRow(SurfaceRow(id: 1, name: "a"))
                TableRow(SurfaceRow(id: 2, name: "b"))
            }
            Table(SurfaceRow.samples) {
                TableColumn("Name", value: \.name)
            }
            // Toolbar.
            Text("tb0").toolbar {
                ToolbarItem(placement: .automatic) { Text("ti") }
                ToolbarItem(id: "x", placement: .automatic, showsByDefault: true) { Text("ti2") }
                ToolbarItemGroup(placement: .primaryAction) { Text("g1") }
                ToolbarItemGroup(placement: .automatic) { Text("g2") } label: { Text("lbl") }
            }
            // WindowGroup / DocumentGroup (compile-only scene types).
            Text("wg").onAppear {}
            // ContentUnavailableView / AsyncImage / ShareLink.
            ContentUnavailableView("Empty", systemImage: "tray", description: Text("desc"))
            ContentUnavailableView("Empty2", image: "icon")
            AsyncImage(url: URL(string: "https://example.com/a.png")) { image in
                image.resizable()
            } placeholder: {
                ProgressView()
            }
            AsyncImage(url: URL(string: "https://example.com/a.png"), scale: 2, transaction: Transaction()) { phase in
                switch phase {
                case .success(let img): img.resizable()
                default: Color.gray
                }
            }
            ShareLink(item: "hello")
            ShareLink("share", item: "hello")
            ShareLink("share2", items: ["a", "b"], preview: { v in SharePreview(v) })
            // GestureState / accessibility.
            Text("gs").gesture(DragGesture().updating($drag) { _, state, _ in state = 1 })
            Text("ax").accessibilityFocused($axFocused)
            let _ = AccessibilityRotorEntry("label", 0, in: Namespace().wrappedValue) {}
            // Value/type constructions.
            let _ = Image(systemName: "star", variableValue: 0.5)
            let _ = Image("name", bundle: nil)
            let _ = Image(decorative: "d", variableValue: 0.3, bundle: nil)
            let _ = Image(size: CGSize(width: 2, height: 2)) { ctx in
                ctx.fill(Path(CGRect(x: 0, y: 0, width: 1, height: 1)), with: .color(.red))
            }
            let _ = Color("named", bundle: nil)
            let _ = Color.Resolved(red: 1, green: 0, blue: 0, opacity: 1)
            let _ = Font.custom("Name", fixedSize: 12)
            let _ = Font.system(.body, design: .rounded)
            let _ = Animation.easeIn(duration: 0.2)
            let _ = Animation.easeOut(duration: 0.2)
            let _ = Animation.easeInOut(duration: 0.2)
            let _ = Animation.linear(duration: 0.2)
            let _ = Animation.spring(duration: 0.4, bounce: 0.2, blendDuration: 0)
            let _ = AnyTransition.modifier(active: EmptyModifier(), identity: EmptyModifier())
            let _ = AnyTransition.push(from: .leading)
            let _ = AnyTransition.scale(scale: 1.2, anchor: .center)
            let _ = PhaseAnimator([0, 1]) { p in Text("\(p)") } animation: { _ in .default }
            let _ = MoveKeyframe(1.0)
            let _ = CubicKeyframe(1.0, duration: 0.2)
            let _ = SpringKeyframe(1.0, duration: 0.2)
            let _ = KeyframeTrack(\KT.v) { LinearKeyframe(1.0, duration: 0.2) }
            let _ = EnvironmentValues().openURL
            let _ = EdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4).magnitude
            let _ = CoordinateSpace.global.isGlobal
            let _ = ProjectionTransform().concatenating(ProjectionTransform())
            let _ = ProposedViewSize(CGSize(width: 10, height: 10))
            let _ = Binding.constant([1, 2, 3]).difference(from: [Binding.constant(1), Binding.constant(3)]) { $0.wrappedValue == $1.wrappedValue }
            let _ = HorizontalAlignment(LeadingID.self)
            let _ = ANGLE()
            Text("\(epoch, format: SystemFormatStyle.Stopwatch(startingAt: epoch))")
            Text("\(epoch, format: SystemFormatStyle.Timer(countingUpIn: epoch..<Date(timeIntervalSince1970: 60)))")
            Text("\(epoch, format: SystemFormatStyle.DateOffset(to: epoch))")
            Text("layout").background { Aligned { Text("in") } }
            let _ = SpatialEventGesture(coordinateSpace: .local)
            let _ = WindowDragGesture()
        }
    }

    private func ANGLE() -> Angle { return .degrees(0) }
}

struct SurfaceRow: Identifiable {
    let id: Int
    let name: String
    static let samples = [SurfaceRow(id: 1, name: "a"), SurfaceRow(id: 2, name: "b")]
}

struct OutlineNode {
    let name: String
    var id: String { return name }
    let children: [OutlineNode]?
    static let samples = [OutlineNode(name: "a", children: [OutlineNode(name: "b", children: nil)])]
}
