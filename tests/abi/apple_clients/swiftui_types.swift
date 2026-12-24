// P27.3v: broad Apple-SDK type surface client (P27.3: more of the 479 public
// SwiftUI types + modifiers).  Compiled unchanged with the Apple macOS 26 SDK.
import SwiftUI
import UniformTypeIdentifiers

struct BroadView: View {
    @State private var sel = 0
    @State private var text = "x"
    @State private var flag = true
    @State private var color = Color.red
    @State private var date = Date()
    @State private var num = 0.5
    @State private var intValue = 1
    @State private var phase = 0
    @State private var scrolled = ScrollPosition()
    @State private var selItem: SelItem? = nil
    @FocusState private var isFocused: Bool

    var textPart: some View {
        VStack(spacing: 2) {
            Text("t").font(.title).fontWeight(.bold).italic().underline().strikethrough()
            Text("t2").kerning(1).tracking(2).lineSpacing(3).baselineOffset(4)
            Text("t3").lineLimit(2).truncationMode(.middle).multilineTextAlignment(.leading)
            Text("t4").minimumScaleFactor(0.5).allowsTightening(true)
            Text("t5").textCase(.uppercase).monospacedDigit()
            Text("t6").foregroundStyle(.primary).foregroundColor(.blue)
            Text("t7").frame(width: 100, height: 20, alignment: .center)
            Link("go", destination: URL(string: "https://example.com")!)
        }
    }

    var effectsPart: some View {
        VStack(spacing: 2) {
            Text("p").padding(4).background(Color.red).cornerRadius(2).opacity(0.9)
            Text("p2").shadow(color: .black, radius: 1, x: 0, y: 1)
            Text("p3").border(Color.gray, width: 1).offset(x: 1, y: 2)
            Text("p4").rotationEffect(.degrees(5)).scaleEffect(1.1).blur(radius: 2)
            Text("p5").grayscale(0.2).brightness(0.1).contrast(1.0).saturation(0.9)
            Text("p6").colorInvert().colorMultiply(.white).hueRotation(.degrees(10))
            Text("p7").blendMode(.multiply).compositingGroup().drawingGroup()
            Text("p8").hidden().zIndex(1).layoutPriority(1).fixedSize()
            Text("p9").allowsHitTesting(false).disabled(false)
            Image(systemName: "star").resizable().scaledToFit().frame(width: 16, height: 16).imageScale(.large)
        }
    }

    var controlsPart: some View {
        VStack(spacing: 2) {
            Label("L", systemImage: "star").labelStyle(.titleAndIcon)
            Label("L2", image: "star").labelStyle(.titleOnly)
            Button("b") { flag.toggle() }.buttonStyle(.bordered).buttonBorderShape(.capsule).controlSize(.small).help("help")
            Button("b2") {}.buttonStyle(.plain)
            Toggle("t", isOn: $flag).toggleStyle(.checkbox)
            Slider(value: $num, in: 0...1).frame(width: 60)
            Stepper("s", value: $intValue, in: 0...10)
            TextField("f", text: $text, onEditingChanged: { _ in }, onCommit: {}).textFieldStyle(.roundedBorder).textContentType(.name).autocorrectionDisabled(true)
            SecureField("pw", text: $text)
            ColorPicker("c", selection: $color, supportsOpacity: true)
            DatePicker("d", selection: $date, displayedComponents: .date)
            Picker("p", selection: $sel) { Text("a").tag(0); Text("b").tag(1) }.pickerStyle(.segmented)
            ProgressView(value: 0.5).progressViewStyle(.linear)
        }
    }

    var stylesPart: some View {
        VStack(spacing: 2) {
            Gauge(value: 0.4) { Text("g") }.gaugeStyle(.accessoryLinear)
            LabeledContent("k", value: "v").labeledContentStyle(.automatic)
            Toggle("cg", isOn: $flag).toggleStyle(.switch)
            GroupBox("gb") { Text("inside") }.groupBoxStyle(.automatic)
            DisclosureGroup("dg") { Text("d") }.disclosureGroupStyle(.automatic)
            Form { Text("form") }.formStyle(.grouped)
            ControlGroup { Text("cg1"); Text("cg2") }.controlGroupStyle(.navigation)
            DatePicker("dp", selection: $date).datePickerStyle(.compact)
            TextEditor(text: $text).textEditorStyle(.plain)
            TabView(selection: $sel) {
                Tab("one", systemImage: "1.circle", value: 0) { Text("one") }
                Tab("two", systemImage: "2.circle", value: 1) { Text("two") }
            }.tabViewStyle(.automatic)
        }
    }

    var containersPart: some View {
        VStack(spacing: 2) {
            NavigationStack {
                Text("root").navigationTitle("Root").navigationSubtitle("Sub").toolbarBackground(.visible, for: .windowToolbar)
            }
            NavigationSplitView { Text("side") } detail: { Text("detail") }
            Table(of: TableRowSample.self) {
                TableColumn("n", value: \.name)
            } rows: {
                TableRow(TableRowSample(id: 1, name: "a"))
            }
            ShareLink("share", item: "x")
            OutlineGroup(OutlineNode.samples, children: \.children) { v in Text(v.name) }
            ScrollView { Text("scroll") }
                .scrollTargetBehavior(.viewAligned)
                .scrollIndicators(.hidden)
                .scrollDisabled(false)
                .scrollClipDisabled()
                .scrollBounceBehavior(.basedOnSize)
                .defaultScrollAnchor(.top)
                .scrollPosition($scrolled)
            LazyVStack { Text("lv") }
            LazyHStack { Text("lh") }
            Grid { GridRow { Text("g1"); Text("g2") } }
            ViewThatFits { Text("wide"); Text("narrow") }
            GeometryReader { proxy in Text("\(Int(proxy.size.width))") }
            Canvas { ctx, size in
                ctx.fill(Path(CGRect(x: 0, y: 0, width: 1, height: 1)), with: .color(.red))
            }
            TimelineView(.periodic(from: date, by: 1)) { _ in Text("tl") }
        }
    }

    var animPart: some View {
        VStack(spacing: 2) {
            Text("ph").phaseAnimator([0, 1], trigger: phase) { content, p in content.opacity(Double(p)) }
            Text("kf").keyframeAnimator(initialValue: 0.0) { content, _ in content } keyframes: { _ in
                LinearKeyframe(0.0, duration: 0.1)
            }
        }
    }

    var shapesPart: some View {
        ZStack {
            Color.red
            Rectangle().fill(.linearGradient(colors: [.red, .blue], startPoint: .top, endPoint: .bottom))
            Circle().fill(.radialGradient(colors: [.red, .blue], center: .center, startRadius: 1, endRadius: 10))
            Ellipse().fill(.conicGradient(colors: [.red, .blue], center: .center, angle: .zero))
            Capsule().fill(.regularMaterial)
            RoundedRectangle(cornerRadius: 2).fill(.secondary)
            UnevenRoundedRectangle(topLeadingRadius: 1).fill(.tint)
            ContainerRelativeShape().fill(.background)
            OffsetShape(shape: Rectangle(), offset: CGSize(width: 1, height: 1)).fill(.selection)
            ScaledShape(shape: Rectangle(), scale: CGSize(width: 1, height: 1)).fill(.separator)
            RotatedShape(shape: Rectangle(), angle: .zero).fill(.placeholder)
            TransformedShape(shape: Rectangle(), transform: .identity).fill(.link)
            AnyShape(Rectangle()).fill(.fill)
            Path { p in p.addRect(CGRect(x: 0, y: 0, width: 2, height: 2)) }.fill(.foreground)
            Rectangle().fill(ImagePaint(image: Image(systemName: "star")))
        }.frame(width: 50, height: 50)
    }

    var modsPart: some View {
        VStack(spacing: 2) {
            Text("m").mask(Rectangle()).overlay(alignment: .top) { Text("o") }
            Text("m2").background(alignment: .bottom) { Text("bg") }.contentShape(Rectangle())
            Text("m3").clipShape(Capsule()).clipped()
            Text("m4").accessibilityLabel("broad").accessibilityIdentifier("broad.view").accessibilityHint("hint").accessibilityValue("value")
            Text("m5").accessibilityAddTraits(.isButton).accessibilityHeading(.h1).accessibilitySortPriority(1)
            Text("m6").accessibilityHidden(false).accessibilityAction(named: "act") {}
            Text("m7").accessibilityAdjustableAction { _ in }.accessibilityScrollAction { _ in }
            Text("m8").accessibilityCustomContent(AccessibilityCustomContentKey("k"), Text("v")).accessibilityInputLabels([Text("l")])
            Text("m9").focusable().focusEffectDisabled().focused($isFocused).defaultFocus($isFocused, true)
            Text("m10").onKeyPress(.return) { .handled }
            Text("m11").onGeometryChange(for: CGSize.self, of: { $0.size }, action: { _ in })
            Text("m12").onScrollGeometryChange(for: CGSize.self, of: { $0.contentSize }, action: { _, _ in })
            Text("m13").onScrollPhaseChange { _, _ in }.onScrollVisibilityChange { _ in }
            Text("m14").onModifierKeysChanged { _, _ in }
            Text("m15").onAppear {}.onDisappear {}.onHover { _ in }.onTapGesture {}.onLongPressGesture {}.onSubmit {}
            Text("m16").submitLabel(.done).keyboardShortcut("k", modifiers: .command)
            Text("m17").searchable(text: $text, placement: .toolbar, prompt: "Search")
            Text("m18").toolbar { ToolbarItem(placement: .automatic) { Text("tb") } }
                .toolbarRole(.editor).toolbarTitleDisplayMode(.inline).toolbarColorScheme(.dark, for: .windowToolbar)
            Text("m19").navigationDestination(for: Int.self) { v in Text("\(v)") }
            Text("m20").sheet(isPresented: $flag) { Text("sheet") }.popover(isPresented: $flag) { Text("pop") }
            Text("m21").alert("a", isPresented: $flag) { Button("ok") {} }
            Text("m22").confirmationDialog("cd", isPresented: $flag) { Button("ok") {} }
            Text("m23").presentationDetents([.medium, .large]).presentationDragIndicator(.visible)
                .presentationBackground(.clear).presentationCornerRadius(8)
                .presentationCompactAdaptation(.popover).presentationSizing(.form)
                .interactiveDismissDisabled(false)
            Text("m24").inspector(isPresented: $flag) { Text("insp") }
            Text("m25").sheet(item: $selItem) { item in Text("\(item.id)") }
        }
    }

    var body: some View {
        VStack(spacing: 2) {
            textPart
            effectsPart
            controlsPart
            stylesPart
            containersPart
            animPart
            shapesPart
            modsPart
        }
        .padding(EdgeInsets(top: 1, leading: 1, bottom: 1, trailing: 1))
    }
}

final class OutlineNode: Identifiable {
    let name: String
    var id: String { return name }
    let children: [OutlineNode]?
    init(name: String, children: [OutlineNode]? = nil) { self.name = name; self.children = children }
    static let samples = [OutlineNode(name: "a")]
}
struct TableRowSample: Identifiable { let id: Int; let name: String }
struct SelItem: Identifiable { let id: Int }

struct BroadScene: Scene {
    var body: some Scene {
        WindowGroup("W") { BroadView() }
        Window("Win", id: "w") { BroadView() }
        MenuBarExtra("MB", systemImage: "star") { Text("mb") }
        Settings { Text("set") }
    }
}

struct BroadDoc: FileDocument {
    static var readableContentTypes: [UTType] { [.plainText] }
    init(configuration: ReadConfiguration) throws {}
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper { FileWrapper(regularFileWithContents: Data()) }
}

@main
struct BroadMain {
    static func main() {
        print("BROAD", type(of: BroadView()))
        print("BROAD_SCENE", type(of: BroadScene.Body.self))
        let d = ExplicitTimelineSchedule([Date()])
        print("ETS", d.entries(from: Date(timeIntervalSince1970: 0), mode: .normal).isEmpty)
        _ = EditActions<[Int]>.delete
        let sp = SharePreview("t", image: Image(systemName: "star"))
        print("SP", type(of: sp))
        _ = OutlineNode.samples.count
        print("DONE")
    }
}
