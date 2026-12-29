// P27.3z+5: SwiftUI public surface — remaining top-level types from the Apple
// macOS 26 SDK (Transitions, scenes, commands, widgets, tables, previews,
// fetches, gestures, renderers, ...).

// ---- Transition protocol (Apple shape) -------------------------------------

extension Transition {
    public static var properties: TransitionProperties { return TransitionProperties() }
    public func _makeContentTransition(transition: inout _Transition_ContentTransition) {}
    public func apply<V: View>(content: V, phase: TransitionPhase) -> some View { return content }
    public func animation(_ animation: Animation?) -> some Transition { return self }
    public func combined<T: Transition>(with other: T) -> some Transition { return self }
}

public struct _Transition_ContentTransition {
    public init() {}
}

public struct OffsetTransition: Transition {
    public var offset: CGSize
    public init(_ offset: CGSize) { self.offset = offset }
    public func body(content: OffsetTransition.Content, phase: TransitionPhase) -> OffsetTransition.Body { return content }
    public func _makeContentTransition(transition: inout _Transition_ContentTransition) {}
    public typealias Body = PlaceholderContentView<OffsetTransition>
}
extension Transition where Self == OffsetTransition {
    public static func offset(_ offset: CGSize) -> Self { return Self(offset) }
    public static func offset(x: CGFloat = 0, y: CGFloat = 0) -> Self { return Self(CGSize(width: x, height: y)) }
}

public struct MoveTransition: Transition {
    public var edge: Edge
    public init(edge: Edge) { self.edge = edge }
    public func body(content: MoveTransition.Content, phase: TransitionPhase) -> MoveTransition.Body { return content }
    public func _makeContentTransition(transition: inout _Transition_ContentTransition) {}
    public typealias Body = PlaceholderContentView<MoveTransition>
}
extension Transition where Self == MoveTransition {
    public static func move(edge: Edge) -> Self { return Self(edge: edge) }
}

public struct PushTransition: Transition {
    public var edge: Edge
    public init(edge: Edge) { self.edge = edge }
    public func body(content: PushTransition.Content, phase: TransitionPhase) -> PushTransition.Body { return content }
    public func _makeContentTransition(transition: inout _Transition_ContentTransition) {}
    public typealias Body = PlaceholderContentView<PushTransition>
}
extension Transition where Self == PushTransition {
    public static func push(from edge: Edge) -> Self { return Self(edge: edge) }
}

public struct SlideTransition: Transition {
    public init() {}
    public func body(content: SlideTransition.Content, phase: TransitionPhase) -> SlideTransition.Body { return content }
    public typealias Body = PlaceholderContentView<SlideTransition>
}
extension Transition where Self == SlideTransition {
    public static var slide: SlideTransition { return SlideTransition() }
}

public struct ScaleTransition: Transition {
    public var scale: Double
    public var anchor: UnitPoint
    public init(_ scale: Double, anchor: UnitPoint = .center) { self.scale = scale; self.anchor = anchor }
    public func body(content: ScaleTransition.Content, phase: TransitionPhase) -> ScaleTransition.Body { return content }
    public func _makeContentTransition(transition: inout _Transition_ContentTransition) {}
    public typealias Body = PlaceholderContentView<ScaleTransition>
}
extension Transition where Self == ScaleTransition {
    public static var scale: ScaleTransition { return ScaleTransition(1) }
    public static func scale(_ scale: Double, anchor: UnitPoint = .center) -> Self { return Self(scale, anchor: anchor) }
}

public struct IdentityTransition: Transition {
    public init() {}
    public func body(content: IdentityTransition.Content, phase: TransitionPhase) -> IdentityTransition.Content { return content }
    public static let properties = TransitionProperties()
    public func _makeContentTransition(transition: inout _Transition_ContentTransition) {}
    public typealias Body = IdentityTransition.Content
}
extension Transition where Self == IdentityTransition {
    public static var identity: IdentityTransition { return IdentityTransition() }
}

public struct BlurReplaceTransition: Transition {
    public struct Configuration: Equatable {
        var raw: Int
        public static let downUp = Configuration(raw: 0)
        public static let upUp = Configuration(raw: 1)
        public static func == (a: Configuration, b: Configuration) -> Bool { return a.raw == b.raw }
    }
    public var configuration: Configuration
    public init(configuration: Configuration) { self.configuration = configuration }
    public func body(content: BlurReplaceTransition.Content, phase: TransitionPhase) -> BlurReplaceTransition.Body { return content }
    public func _makeContentTransition(transition: inout _Transition_ContentTransition) {}
    public typealias Body = PlaceholderContentView<BlurReplaceTransition>
}
extension Transition where Self == BlurReplaceTransition {
    public static var blurReplace: BlurReplaceTransition { return BlurReplaceTransition(configuration: .downUp) }
    public static func blurReplace(_ config: BlurReplaceTransition.Configuration = .downUp) -> Self { return Self(configuration: config) }
}

public struct AsymmetricTransition<Insertion: Transition, Removal: Transition>: Transition {
    public var insertion: Insertion
    public var removal: Removal
    public init(insertion: Insertion, removal: Removal) { self.insertion = insertion; self.removal = removal }
    public func body(content: AsymmetricTransition<Insertion, Removal>.Content, phase: TransitionPhase) -> AsymmetricTransition<Insertion, Removal>.Body { return content }
    public static var properties: TransitionProperties { return TransitionProperties() }
    public func _makeContentTransition(transition: inout _Transition_ContentTransition) {}
    public typealias Body = PlaceholderContentView<AsymmetricTransition<Insertion, Removal>>
}

public struct SymbolEffectTransition: Transition {
    public init<T: SymbolEffect>(effect: T, options: SymbolEffectOptions) {}
    public func body(content: SymbolEffectTransition.Content, phase: TransitionPhase) -> SymbolEffectTransition.Body { return content }
    public static let properties = TransitionProperties()
    public func _makeContentTransition(transition: inout _Transition_ContentTransition) {}
    public typealias Body = PlaceholderContentView<SymbolEffectTransition>
}
extension Transition where Self == SymbolEffectTransition {
    public static var symbolEffect: SymbolEffectTransition { return SymbolEffectTransition(effect: BounceSymbolEffect(), options: .default) }
    public static func symbolEffect<T: SymbolEffect>(_ effect: T, options: SymbolEffectOptions = .default) -> SymbolEffectTransition { return SymbolEffectTransition(effect: effect, options: options) }
}

// ---- MeshGradient ----------------------------------------------------------

public struct MeshGradient: ShapeStyle, Equatable, Sendable {
    public enum Locations: Equatable, Sendable {
        case points([SIMD2<Float>])
        case bezierPoints([MeshGradient.BezierPoint])
        public static func == (a: Locations, b: Locations) -> Bool { return "\(a)" == "\(b)" }
    }
    public enum Colors: Equatable, Sendable {
        case colors([Color])
        case resolvedColors([Color.Resolved])
        public static func == (a: Colors, b: Colors) -> Bool { return "\(a)" == "\(b)" }
    }
    @frozen public struct BezierPoint: Equatable, Sendable {
        public var position: SIMD2<Float>
        public var leadingControlPoint: SIMD2<Float>
        public var topControlPoint: SIMD2<Float>
        public var trailingControlPoint: SIMD2<Float>
        public var bottomControlPoint: SIMD2<Float>
        public init(position: SIMD2<Float>, leadingControlPoint: SIMD2<Float>, topControlPoint: SIMD2<Float>, trailingControlPoint: SIMD2<Float>, bottomControlPoint: SIMD2<Float>) {
            self.position = position; self.leadingControlPoint = leadingControlPoint
            self.topControlPoint = topControlPoint; self.trailingControlPoint = trailingControlPoint
            self.bottomControlPoint = bottomControlPoint
        }
    }
    public var width: Int
    public var height: Int
    public var locations: Locations
    public var colors: Colors
    public var background: Color
    public var smoothsColors: Bool
    public var colorSpace: Gradient.ColorSpace
    public init(width: Int, height: Int, locations: Locations, colors: Colors, background: Color = .clear, smoothsColors: Bool = true, colorSpace: Gradient.ColorSpace = .device) {
        self.width = width; self.height = height; self.locations = locations; self.colors = colors
        self.background = background; self.smoothsColors = smoothsColors; self.colorSpace = colorSpace
    }
    public init(width: Int, height: Int, points: [SIMD2<Float>], colors: [Color], background: Color = .clear, smoothsColors: Bool = true, colorSpace: Gradient.ColorSpace = .device) {
        self.init(width: width, height: height, locations: .points(points), colors: .colors(colors), background: background, smoothsColors: smoothsColors, colorSpace: colorSpace)
    }
    public init(width: Int, height: Int, points: [SIMD2<Float>], resolvedColors: [Color.Resolved], background: Color = .clear, smoothsColors: Bool = true, colorSpace: Gradient.ColorSpace = .device) {
        self.init(width: width, height: height, locations: .points(points), colors: .resolvedColors(resolvedColors), background: background, smoothsColors: smoothsColors, colorSpace: colorSpace)
    }
    public init(width: Int, height: Int, bezierPoints: [MeshGradient.BezierPoint], colors: [Color], background: Color = .clear, smoothsColors: Bool = true, colorSpace: Gradient.ColorSpace = .device) {
        self.init(width: width, height: height, locations: .bezierPoints(bezierPoints), colors: .colors(colors), background: background, smoothsColors: smoothsColors, colorSpace: colorSpace)
    }
    public init(width: Int, height: Int, bezierPoints: [MeshGradient.BezierPoint], resolvedColors: [Color.Resolved], background: Color = .clear, smoothsColors: Bool = true, colorSpace: Gradient.ColorSpace = .device) {
        self.init(width: width, height: height, locations: .bezierPoints(bezierPoints), colors: .resolvedColors(resolvedColors), background: background, smoothsColors: smoothsColors, colorSpace: colorSpace)
    }
    public static func == (a: MeshGradient, b: MeshGradient) -> Bool { return a.width == b.width && a.height == b.height }
    public typealias Body = _ShapeView<Rectangle, MeshGradient>
    public var body: _ShapeView<Rectangle, MeshGradient> { return _ShapeView(shape: Rectangle(), style: self) }
}

// ---- EmptyModifier / ShapeView wrappers ------------------------------------

@frozen public struct EmptyModifier: ViewModifier {
    public static let identity = EmptyModifier()
    public typealias Body = Never
    public init() {}
    public func body(content: EmptyModifier.Content) -> EmptyModifier.Body { fatalError() }
    public func concat<T>(_ modifier: T) -> ModifiedContent<Self, T> { return ModifiedContent(content: self, modifier: modifier) }
}
extension EmptyModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode { return content() }
}

@frozen public struct FillShapeView<Content: Shape, Style: ShapeStyle, Background: View>: ShapeView {
    public var shape: Content
    public var style: Style
    public var fillStyle: FillStyle
    public var background: Background
    public init(shape: Content, style: Style, fillStyle: FillStyle, background: Background) {
        self.shape = shape; self.style = style; self.fillStyle = fillStyle; self.background = background
    }
    public typealias Body = Never
    public var body: Never { fatalError() }
}

@frozen public struct StrokeBorderShapeView<Content: InsettableShape, Style: ShapeStyle, Background: View>: ShapeView {
    public var shape: Content
    public var style: Style
    public var strokeStyle: StrokeStyle
    public var isAntialiased: Bool
    public var background: Background
    public init(shape: Content, style: Style, strokeStyle: StrokeStyle, isAntialiased: Bool, background: Background) {
        self.shape = shape; self.style = style; self.strokeStyle = strokeStyle
        self.isAntialiased = isAntialiased; self.background = background
    }
    public typealias Body = Never
    public var body: Never { fatalError() }
}

// ---- Layout helpers --------------------------------------------------------

public struct GridLayout: _VariadicView_UnaryViewRoot, Layout {
    public var alignment: Alignment
    public var horizontalSpacing: CGFloat?
    public var verticalSpacing: CGFloat?
    public init(alignment: Alignment = .center, horizontalSpacing: CGFloat? = nil, verticalSpacing: CGFloat? = nil) {
        self.alignment = alignment; self.horizontalSpacing = horizontalSpacing; self.verticalSpacing = verticalSpacing
    }
    public struct Cache {
        public init() {}
    }
    public typealias AnimatableData = EmptyAnimatableData
    public var animatableData: EmptyAnimatableData { get { EmptyAnimatableData() } set {} }
    public static var layoutProperties: LayoutProperties { var p = LayoutProperties(); p.stackOrientation = .vertical; return p }
    public func makeCache(subviews: Subviews) -> Cache { return Cache() }
    public func updateCache(_ cache: inout Cache, subviews: Subviews) {}
    public func spacing(subviews: Subviews, cache: inout Cache) -> ViewSpacing { return ViewSpacing() }
    public func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) -> CGSize {
        var w: CGFloat = 0, h: CGFloat = 0
        for i in 0..<subviews.count { w = max(w, subviews[i].size.width); h += subviews[i].size.height }
        return CGSize(width: proposal.width ?? w, height: proposal.height ?? h)
    }
    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) {
        var y = bounds.minY
        for i in 0..<subviews.count {
            let s = subviews[i].size
            subviews[i].place(at: CGPoint(x: bounds.minX, y: y), proposal: ProposedViewSize(width: s.width, height: s.height))
            y += s.height + (verticalSpacing ?? 8)
        }
    }
    public func explicitAlignment(of guide: HorizontalAlignment, in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) -> CGFloat? { return nil }
    public func explicitAlignment(of guide: VerticalAlignment, in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) -> CGFloat? { return nil }
    public typealias Body = Never
    public func body(children: _VariadicView.Children) -> Never { fatalError() }
}

// ---- Previews --------------------------------------------------------------

public struct PreviewModifierContent: View {
    public init() {}
    public typealias Body = Never
    public var body: Never { fatalError() }
}

public protocol PreviewModifier {
    associatedtype Context = Void
    associatedtype Body: View
    typealias Content = PreviewModifierContent
    static func makeSharedContext() async throws -> Self.Context
    @ViewBuilder func body(content: Self.Content, context: Self.Context) -> Self.Body
}
extension PreviewModifier where Self.Context == () {
    public static func makeSharedContext() async throws -> Self.Context { return () }
}

public protocol _PreviewProvider {
    static var _previews: Any { get }
    static var _platform: PreviewPlatform? { get }
}
public protocol PreviewProvider: _PreviewProvider {
    associatedtype Previews: View
    @ViewBuilder static var previews: Self.Previews { get }
    static var platform: PreviewPlatform? { get }
}
extension PreviewProvider {
    public static var platform: PreviewPlatform? { return nil }
    public static var _previews: Any { return previews }
    public static var _platform: PreviewPlatform? { return platform }
}

// ---- Widgets ---------------------------------------------------------------

public protocol WidgetConfiguration {
    associatedtype Body: WidgetConfiguration
    var body: Self.Body { get }
    static func _makeWidgetConfiguration(widget: _GraphValue<Self>, inputs: _WidgetInputs) -> _WidgetOutputs
}
extension WidgetConfiguration {
    public static func _makeWidgetConfiguration(widget: _GraphValue<Self>, inputs: _WidgetInputs) -> _WidgetOutputs { return _WidgetOutputs() }
}
extension Never: WidgetConfiguration {}
extension Never: TableRowContent, TableColumnContent {
    public typealias TableRowValue = Never
    public typealias TableRowBody = Never
    public typealias TableColumnSortComparator = Never
    public typealias TableColumnBody = Never
    public var tableRowBody: Never { fatalError() }
    public var tableColumnBody: Never { fatalError() }
}
extension Never: _TableRowContentModifier {}

public protocol Widget {
    associatedtype Body: WidgetConfiguration
    init()
    var body: Self.Body { get }
}

public protocol WidgetBundle {
    associatedtype Body: Widget
    init()
    @WidgetBundleBuilder var body: Self.Body { get }
}

public struct _WidgetInputs { public init() {} }
public struct _WidgetOutputs { public init() {} }
public struct _TableRowInputs { public init() {} }
public struct _TableRowOutputs { public init() {} }
public struct _TableColumnInputs { public init() {} }
public struct _TableColumnOutputs { public init() {} }
public struct _ToolbarInputs { public init() {} }
public struct _ToolbarOutputs { public init() {} }
public struct _GestureInputs { public init() {} }
public struct _GestureOutputs<Value> { public init() {} }

@frozen public struct EmptyWidgetConfiguration: WidgetConfiguration {
    public init() {}
    public typealias Body = Never
    public var body: Never { fatalError() }
}

@frozen public struct LimitedAvailabilityConfiguration: WidgetConfiguration {
    public init() {}
    public typealias Body = Never
    public var body: Never { fatalError() }
}

// ---- DropDelegate ----------------------------------------------------------

public protocol DropDelegate {
    func validateDrop(info: DropInfo) -> Bool
    func performDrop(info: DropInfo) -> Bool
    func dropEntered(info: DropInfo)
    func dropUpdated(info: DropInfo) -> DropProposal?
    func dropExited(info: DropInfo)
}
extension DropDelegate {
    public func validateDrop(info: DropInfo) -> Bool { return true }
    public func performDrop(info: DropInfo) -> Bool { return false }
    public func dropEntered(info: DropInfo) {}
    public func dropUpdated(info: DropInfo) -> DropProposal? { return nil }
    public func dropExited(info: DropInfo) {}
}

// ---- Simple view wrappers --------------------------------------------------

public struct HSplitView<Content: View>: View, _SwiftUIViewNode {
    public var content: Content
    public init(@ViewBuilder content: () -> Content) { self.content = content() }
    public typealias Body = Never
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { let n = _VNode(kind: "HStack"); n.add(_renderAny(content)); return n }
}

public struct VSplitView<Content: View>: View, _SwiftUIViewNode {
    public var content: Content
    public init(@ViewBuilder content: () -> Content) { self.content = content() }
    public typealias Body = Never
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { let n = _VNode(kind: "VStack"); n.add(_renderAny(content)); return n }
}

@frozen public struct EquatableView<Content: Equatable & View>: View, _SwiftUIViewNode {
    public var content: Content
    public init(content: Content) { self.content = content }
    public typealias Body = Never
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { return _renderAny(content) }
}

@frozen public struct ScrollViewReader<Content: View>: View, _SwiftUIViewNode {
    public var content: (ScrollViewProxy) -> Content
    public init(@ViewBuilder content: @escaping (ScrollViewProxy) -> Content) { self.content = content }
    public typealias Body = Never
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { return _renderAny(content(ScrollViewProxy())) }
}

public struct DefaultDateProgressLabel: View {
    public init() {}
    public typealias Body = Never
    public var body: Never { fatalError() }
}

public struct DefaultDocumentGroupLaunchActions: View {
    public init() {}
    public typealias Body = Never
    public var body: Never { fatalError() }
}

public struct DefaultSettingsLinkLabel: View {
    public init() {}
    public typealias Body = Never
    public var body: Never { fatalError() }
}

public struct DefaultWindowVisibilityToggleLabel: View {
    public init() {}
    public typealias Body = Never
    public var body: Never { fatalError() }
}

public struct GroupElementsOfContent<Subviews: View, Content: View>: View {
    public var subviews: Subviews
    public var content: Content
    public init(subviews: Subviews, content: Content) { self.subviews = subviews; self.content = content }
    public typealias Body = Never
    public var body: Never { fatalError() }
}

public struct GroupSectionsOfContent<Sections: View, Content: View>: View {
    public var sections: Sections
    public var content: Content
    public init(sections: Sections, content: Content) { self.sections = sections; self.content = content }
    public typealias Body = Never
    public var body: Never { fatalError() }
}

public struct LabeledControlGroupContent<Content: View, Label: View>: View {
    public var content: Content
    public var label: Label
    public init(content: Content, label: Label) { self.content = content; self.label = label }
    public typealias Body = Never
    public var body: Never { fatalError() }
}

public struct LabeledToolbarItemGroupContent<Content: View, Label: View>: View {
    public var content: Content
    public var label: Label
    public init(content: Content, label: Label) { self.content = content; self.label = label }
    public typealias Body = Never
    public var body: Never { fatalError() }
}

public struct PresentedWindowContent<Data: Codable & Hashable, Content: View>: View {
    public var data: Data
    public var content: Content
    public init(data: Data, content: Content) { self.data = data; self.content = content }
    public typealias Body = Never
    public var body: Never { fatalError() }
}

public struct HelpLink: View {
    public var action: (() -> Void)?
    public var destination: URL?
    public init(action: @escaping () -> Void) { self.action = action; self.destination = nil }
    public init(destination: URL) { self.action = nil; self.destination = destination }
    public init(anchor: String) { self.action = nil; self.destination = nil }
    public init(anchor: String, book: String) { self.action = nil; self.destination = nil }
    public typealias Body = Never
    public var body: Never { fatalError() }
}

public struct SettingsLink<Label: View>: View {
    public var label: Label
    public init() where Label == DefaultSettingsLinkLabel { self.label = DefaultSettingsLinkLabel() as! Label }
    public init(@ViewBuilder label: () -> Label) { self.label = label() }
    public typealias Body = Never
    public var body: Never { fatalError() }
}

public struct WindowVisibilityToggle<Label: View>: View {
    public var windowID: String
    public var label: Label
    public init(windowID: String) where Label == DefaultWindowVisibilityToggleLabel {
        self.windowID = windowID; self.label = DefaultWindowVisibilityToggleLabel() as! Label
    }
    public typealias Body = Never
    public var body: Never { fatalError() }
}

public struct RenameButton<Label: View>: View {
    public var label: Label
    public init() where Label == SwiftUI.Label<Text, Image> {
        self.label = SwiftUI.Label(title: { Text("Rename") }, icon: { Image(systemName: "pencil") }) as! Label
    }
    public typealias Body = Never
    public var body: Never { fatalError() }
}

public struct NewDocumentButton<Label: View>: View {
    public var label: Label
    public init(_ label: Text? = nil, contentType: UTType? = nil) where Label == Text { self.label = label ?? Text("New") }
    public init(_ title: LocalizedStringKey, contentType: UTType? = nil) where Label == Text { self.label = Text(title) }
    public init<S: StringProtocol>(_ title: S, contentType: UTType? = nil) where Label == Text { self.label = Text(String(title)) }
    public init<D: FileDocument>(_ label: Text? = nil, for documentType: D.Type = D.self, contentType: UTType? = nil, prepareDocument: @escaping () async throws -> D? = { nil }) where Label == Text { self.label = label ?? Text("New") }
    public init<D: FileDocument>(_ title: LocalizedStringKey, for documentType: D.Type = D.self, contentType: UTType? = nil, prepareDocument: @escaping () async throws -> D? = { nil }) where Label == Text { self.label = Text(title) }
    public init<D: FileDocument, S: StringProtocol>(_ title: S, for documentType: D.Type = D.self, contentType: UTType? = nil, prepareDocument: @escaping () async throws -> D? = { nil }) where Label == Text { self.label = Text(String(title)) }
    public init<D: ReferenceFileDocument>(_ label: Text? = nil, for documentType: D.Type = D.self, contentType: UTType? = nil, prepareDocument: @escaping () async throws -> D? = { nil }) where Label == Text { self.label = label ?? Text("New") }
    public init<D: ReferenceFileDocument>(_ title: LocalizedStringKey, for documentType: D.Type = D.self, contentType: UTType? = nil, prepareDocument: @escaping () async throws -> D? = { nil }) where Label == Text { self.label = Text(title) }
    public init<D: ReferenceFileDocument, S: StringProtocol>(_ title: S, for documentType: D.Type = D.self, contentType: UTType? = nil, prepareDocument: @escaping () async throws -> D? = { nil }) where Label == Text { self.label = Text(String(title)) }
    public init(_ label: Text? = nil, contentType: UTType, prepareDocumentURL: @escaping () async throws -> URL? = { nil }) where Label == Text { self.label = label ?? Text("New") }
    public init(_ title: LocalizedStringKey, contentType: UTType, prepareDocumentURL: @escaping () async throws -> URL? = { nil }) where Label == Text { self.label = Text(title) }
    public init<S: StringProtocol>(_ title: S, contentType: UTType, prepareDocumentURL: @escaping () async throws -> URL? = { nil }) where Label == Text { self.label = Text(String(title)) }
    public typealias Body = Never
    public var body: Never { fatalError() }
}

public struct PasteButton: View {
    public var action: () -> Void
    public init(supportedContentTypes: [UTType], payloadAction: @escaping ([NSItemProvider]) -> Void) { self.action = {} }
    public init<Payload>(supportedContentTypes: [UTType], validator: @escaping ([NSItemProvider]) -> Payload?, payloadAction: @escaping (Payload) -> Void) { self.action = {} }
    public init<T: Transferable>(payloadType: T.Type, onPaste: @escaping ([T]) -> Void) { self.action = {} }
    public init(supportedTypes: [String], payloadAction: @escaping ([NSItemProvider]) -> Void) { self.action = {} }
    public init<Payload>(supportedTypes: [String], validator: @escaping ([NSItemProvider]) -> Payload?, payloadAction: @escaping (Payload) -> Void) { self.action = {} }
    public typealias Body = Never
    public var body: Never { fatalError() }
}

public struct SubscriptionView<PublisherType: Publisher, Content: View>: View where PublisherType.Failure == Never {
    public var content: Content
    public var publisher: PublisherType
    public var action: (PublisherType.Output) -> Void
    public init(content: Content, publisher: PublisherType, action: @escaping (PublisherType.Output) -> Void) {
        self.content = content; self.publisher = publisher; self.action = action
    }
    public typealias Body = Never
    public var body: Never { fatalError() }
}

// ---- Scenes / Commands -----------------------------------------------------

public struct AlertScene<Actions: View, Message: View>: Scene {
    public var title: String
    public var actions: Actions
    public var message: Message
    public init(_ titleKey: LocalizedStringKey, isPresented: Binding<Bool>, @ViewBuilder actions: () -> Actions) where Message == EmptyView {
        self.title = titleKey.key; self.actions = actions(); self.message = EmptyView() as! Message
    }
    public init<S: StringProtocol>(_ title: S, isPresented: Binding<Bool>, @ViewBuilder actions: () -> Actions) where Message == EmptyView {
        self.title = String(title); self.actions = actions(); self.message = EmptyView() as! Message
    }
    public init(_ title: Text, isPresented: Binding<Bool>, @ViewBuilder actions: () -> Actions) where Message == EmptyView {
        self.title = _textString(title); self.actions = actions(); self.message = EmptyView() as! Message
    }
    public init(_ titleKey: LocalizedStringKey, isPresented: Binding<Bool>, @ViewBuilder actions: () -> Actions, @ViewBuilder message: () -> Message) {
        self.title = titleKey.key; self.actions = actions(); self.message = message()
    }
    public init<S: StringProtocol>(_ title: S, isPresented: Binding<Bool>, @ViewBuilder actions: () -> Actions, @ViewBuilder message: () -> Message) {
        self.title = String(title); self.actions = actions(); self.message = message()
    }
    public init(_ title: Text, isPresented: Binding<Bool>, @ViewBuilder actions: () -> Actions, @ViewBuilder message: () -> Message) {
        self.title = _textString(title); self.actions = actions(); self.message = message()
    }
    public init<T>(_ titleKey: LocalizedStringKey, isPresented: Binding<Bool>, presenting data: T?, @ViewBuilder actions: (T) -> Actions) where Message == EmptyView {
        self.title = titleKey.key; self.actions = actions(data ?? (EmptyView() as! T)); self.message = EmptyView() as! Message
    }
    public init<S: StringProtocol, T>(_ title: S, isPresented: Binding<Bool>, presenting data: T?, @ViewBuilder actions: (T) -> Actions) where Message == EmptyView {
        self.title = String(title); self.actions = actions(data ?? (EmptyView() as! T)); self.message = EmptyView() as! Message
    }
    public init<T>(_ title: Text, isPresented: Binding<Bool>, presenting data: T?, @ViewBuilder actions: (T) -> Actions) where Message == EmptyView {
        self.title = _textString(title); self.actions = actions(data ?? (EmptyView() as! T)); self.message = EmptyView() as! Message
    }
    public init<T>(_ titleKey: LocalizedStringKey, isPresented: Binding<Bool>, presenting data: T?, @ViewBuilder actions: (T) -> Actions, @ViewBuilder message: (T) -> Message) {
        let d = data ?? (EmptyView() as! T)
        self.title = titleKey.key; self.actions = actions(d); self.message = message(d)
    }
    public init<S: StringProtocol, T>(_ title: S, isPresented: Binding<Bool>, presenting data: T?, @ViewBuilder actions: (T) -> Actions, @ViewBuilder message: (T) -> Message) {
        let d = data ?? (EmptyView() as! T)
        self.title = String(title); self.actions = actions(d); self.message = message(d)
    }
    public init<T>(_ title: Text, isPresented: Binding<Bool>, presenting data: T?, @ViewBuilder actions: (T) -> Actions, @ViewBuilder message: (T) -> Message) {
        let d = data ?? (EmptyView() as! T)
        self.title = _textString(title); self.actions = actions(d); self.message = message(d)
    }
    public typealias Body = Never
    public var body: Never { fatalError() }
    public var _sceneNode: _SceneNode {
        let n = _SceneNode(kind: "AlertScene"); n.title = title
        n.rootBuilder = { _renderAny(self.actions) }
        return n
    }
}

public struct UtilityWindow<Content: View>: Scene {
    public var title: String
    public var id: String
    public var content: Content
    public init(_ title: Text, id: String, @ViewBuilder content: () -> Content) {
        self.title = _textString(title); self.id = id; self.content = content()
    }
    public init(_ titleKey: LocalizedStringKey, id: String, @ViewBuilder content: () -> Content) {
        self.title = titleKey.key; self.id = id; self.content = content()
    }
    public init<S: StringProtocol>(_ title: S, id: String, @ViewBuilder content: () -> Content) {
        self.title = String(title); self.id = id; self.content = content()
    }
    public typealias Body = Never
    public var body: Never { fatalError() }
    public var _sceneNode: _SceneNode {
        let n = _SceneNode(kind: "UtilityWindow"); n.title = title
        n.rootBuilder = { _renderAny(self.content) }
        return n
    }
}

public struct TextEditingCommands: Commands {
    public init() {}
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct TextFormattingCommands: Commands {
    public init() {}
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct ToolbarCommands: Commands {
    public init() {}
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct SidebarCommands: Commands {
    public init() {}
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct InspectorCommands: Commands {
    public init() {}
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct ImportFromDevicesCommands: Commands {
    public init() {}
    public typealias Body = Never
    public var body: Never { fatalError() }
}

public struct ToolbarTitleMenu<Content: View> {
    public var content: Content
    public init() where Content == EmptyView { self.content = EmptyView() as! Content }
    public init(@ViewBuilder content: () -> Content) { self.content = content() }
    public var body: Never { fatalError() }
}
extension ToolbarTitleMenu: ToolbarContent, CustomizableToolbarContent {
    public typealias Body = Never
}

public struct ContentUnavailableView<Label: View, Description: View, Actions: View>: View {
    public var label: Label
    public var description: Description
    public var actions: Actions
    public init(@ViewBuilder label: () -> Label, @ViewBuilder description: () -> Description = { EmptyView() }, @ViewBuilder actions: () -> Actions = { EmptyView() }) {
        self.label = label(); self.description = description(); self.actions = actions()
    }
    public typealias Body = Never
    public var body: Never { fatalError() }
}

public struct GroupedTabViewStyle: TabViewStyle {
    public init() {}
    public func makeBody(configuration: TabViewStyleConfiguration) -> some View { return configuration._body }
}
extension TabViewStyle where Self == GroupedTabViewStyle {
    public static var grouped: GroupedTabViewStyle { return GroupedTabViewStyle() }
}

// ---- Gestures --------------------------------------------------------------

public struct MagnifyGesture: Gesture {
    public struct Value: Equatable, Sendable {
        public var time: Date = Date()
        public var magnification: CGFloat = 1
        public var velocity: CGFloat = 0
        public var startAnchor: UnitPoint = .center
        public var startLocation: CGPoint = .zero
        public static func == (a: Value, b: Value) -> Bool { return a.time == b.time && a.magnification == b.magnification }
    }
    public var minimumScaleDelta: CGFloat
    public init(minimumScaleDelta: CGFloat = 0.01) { self.minimumScaleDelta = minimumScaleDelta }
    public typealias Body = Never
    public var body: Never { fatalError() }
    public func _makeGestureNode(changed: Bool, onChanged: @escaping (Value) -> Void, onEnded: @escaping (Value) -> Void) -> _VNode {
        let n = _VNode(kind: "Modified")
        n.mod = _Mod(name: "magnify", action: { onEnded(Value()) })
        return n
    }
}

public struct RotateGesture: Gesture {
    public struct Value: Equatable, Sendable {
        public var time: Date = Date()
        public var rotation: Angle = .zero
        public var velocity: Angle = .zero
        public var startAnchor: UnitPoint = .center
        public var startLocation: CGPoint = .zero
        public static func == (a: Value, b: Value) -> Bool { return a.time == b.time && a.rotation == b.rotation }
    }
    public var minimumAngleDelta: Angle
    public init(minimumAngleDelta: Angle = .degrees(1)) { self.minimumAngleDelta = minimumAngleDelta }
    public typealias Body = Never
    public var body: Never { fatalError() }
    public func _makeGestureNode(changed: Bool, onChanged: @escaping (Value) -> Void, onEnded: @escaping (Value) -> Void) -> _VNode {
        let n = _VNode(kind: "Modified")
        n.mod = _Mod(name: "rotate", action: { onEnded(Value()) })
        return n
    }
}

public struct WindowDragGesture: Gesture {
    public struct Value: Equatable {
        public init() {}
        public static func == (a: Value, b: Value) -> Bool { return true }
    }
    public init() {}
    public var body: some Gesture<WindowDragGesture.Value> { return _EmptyValueGesture<WindowDragGesture.Value>() }
    public func _makeGestureNode(changed: Bool, onChanged: @escaping (WindowDragGesture.Value) -> Void, onEnded: @escaping (WindowDragGesture.Value) -> Void) -> _VNode {
        return _VNode(kind: "Empty")
    }
}
public struct _EmptyValueGesture<Value>: Gesture {
    public typealias Body = Never
    public var body: Never { fatalError() }
    public func _makeGestureNode(changed: Bool, onChanged: @escaping (Value) -> Void, onEnded: @escaping (Value) -> Void) -> _VNode { return _VNode(kind: "Empty") }
}

public struct SpatialEventGesture: Gesture {
    public typealias Value = SpatialEventCollection
    public let coordinateSpace: CoordinateSpace
    public init(coordinateSpace: any CoordinateSpaceProtocol = .local) { self.coordinateSpace = coordinateSpace.coordinateSpace }
    public typealias Body = Never
    public var body: Never { fatalError() }
    public func _makeGestureNode(changed: Bool, onChanged: @escaping (SpatialEventCollection) -> Void, onEnded: @escaping (SpatialEventCollection) -> Void) -> _VNode {
        return _VNode(kind: "Empty")
    }
}

// ---- PullDownButton --------------------------------------------------------

public struct _PullDownButton<Label: View, Content: View>: View {
    public var label: Label
    public var content: Content
    public init(label: Label, @ViewBuilder content: () -> Content) { self.label = label; self.content = content() }
    public init(_ titleKey: LocalizedStringKey, @ViewBuilder content: () -> Content) where Label == Text {
        self.label = Text(titleKey); self.content = content()
    }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public typealias PullDownButton = _PullDownButton

// ---- Table row/column content protocols + conformers -----------------------

public struct _ContextMenuPreviewTableRowModifier<M: View, P: View>: ViewModifier {
    public var menuItems: () -> M
    public var preview: () -> P
    public init(menuItems: @escaping () -> M, preview: @escaping () -> P) { self.menuItems = menuItems; self.preview = preview }
    public typealias Body = Never
    public var body: Never { fatalError() }
}

public protocol _TableRowContentModifier {
    associatedtype Body: _TableRowContentModifier
    var body: Self.Body { get }
}
public struct OnInsertTableRowModifier: _TableRowContentModifier {
    public typealias Body = Never
    public var body: Never { fatalError() }
    public init() {}
}

public struct TupleTableColumnContent<RowValue: Identifiable, Sort: Foundation.SortComparator, T>: TableColumnContent {
    public typealias TableRowValue = RowValue
    public typealias TableColumnSortComparator = Sort
    public typealias TableColumnBody = Never
    public var value: T
    public init(_ value: T, valueType: RowValue.Type, sortType: Sort.Type) { self.value = value }
    public var tableColumnBody: Never { fatalError() }
}

public struct TupleTableRowContent<Value: Identifiable, T>: TableRowContent {
    public typealias TableRowValue = Value
    public typealias TableRowBody = Never
    public var value: T
    public init(_ value: T, ofType: TableRowValue.Type) { self.value = value }
    public var tableRowBody: Never { fatalError() }
}

public struct TableColumnForEach<Data: RandomAccessCollection, ID: Hashable, RowValue: Identifiable, Sort: Foundation.SortComparator, Content: TableColumnContent>: TableColumnContent where RowValue == Content.TableRowValue, Sort == Content.TableColumnSortComparator {
    public typealias TableRowValue = RowValue
    public typealias TableColumnSortComparator = Sort
    public typealias TableColumnBody = Never
    public var data: Data
    public var content: (Data.Element) -> Content
    public init(_ data: Data, @TableColumnBuilder<TableColumnForEach<Data, ID, RowValue, Sort, Content>.TableRowValue, TableColumnForEach<Data, ID, RowValue, Sort, Content>.TableColumnSortComparator> content: @escaping (Data.Element) -> Content) where ID == Data.Element.ID, Data.Element: Identifiable {
        self.data = data; self.content = content
    }
    public init(_ data: Data, id: KeyPath<Data.Element, ID>, @TableColumnBuilder<TableColumnForEach<Data, ID, RowValue, Sort, Content>.TableRowValue, TableColumnForEach<Data, ID, RowValue, Sort, Content>.TableColumnSortComparator> content: @escaping (Data.Element) -> Content) {
        self.data = data; self.content = content
    }
    public var tableColumnBody: Never { fatalError() }
}

public struct TableForEachContent<Data: RandomAccessCollection>: TableRowContent where Data.Element: Identifiable {
    public typealias TableRowValue = Data.Element
    public var data: Data
    public init(_ data: Data) { self.data = data }
    public var tableRowBody: some TableRowContent { return EmptyTableRowContent<Data.Element>() }
}

public struct TableHeaderRowContent<Value: Identifiable, Content: View>: TableRowContent {
    public typealias TableRowValue = Value
    public var value: Value
    public var content: Content
    public init(_ value: Value, @ViewBuilder content: () -> Content) { self.value = value; self.content = content() }
    init(@ViewBuilder content: () -> Content) { self.value = EmptyView() as! Value; self.content = content() }
    public var tableRowBody: some TableRowContent { return EmptyTableRowContent<Value>() }
}

public struct TableOutlineGroupContent<Data: RandomAccessCollection>: TableRowContent where Data.Element: Identifiable {
    public typealias TableRowValue = Data.Element
    public var data: Data
    public init(_ data: Data) { self.data = data }
    public var tableRowBody: some TableRowContent { return EmptyTableRowContent<Data.Element>() }
}

public struct DisclosureTableRow<Label: TableRowContent, Content: TableRowContent>: TableRowContent where Label.TableRowValue == Content.TableRowValue {
    public typealias TableRowValue = Label.TableRowValue
    public var label: Label
    public var content: Content
    public var isExpanded: Binding<Bool>?
    public init<Value>(_ value: Value, isExpanded: Binding<Bool>? = nil, @TableRowBuilder<Value> content: @escaping () -> Content) where Label == TableRow<Value>, Value == Content.TableRowValue {
        self.label = TableRow(value) as! Label; self.content = content(); self.isExpanded = isExpanded
    }
    public var tableRowBody: some TableRowContent { return EmptyTableRowContent<Label.TableRowValue>() }
}

// ---- Fetch requests --------------------------------------------------------

public protocol NSFetchRequestResult: AnyObject {}
public typealias NSSortDescriptor = Foundation.NSSortDescriptor

public struct FetchRequest<Result: NSFetchRequestResult>: DynamicProperty {
    public struct Configuration {
        public var nsPredicate: NSPredicate?
        public var nsSortDescriptors: [NSSortDescriptor]
        public var sortDescriptors: [SortDescriptor<Result>] {
            get { return [] }
            set {}
        }
        public init(nsPredicate: NSPredicate? = nil, nsSortDescriptors: [NSSortDescriptor] = []) {
            self.nsPredicate = nsPredicate; self.nsSortDescriptors = nsSortDescriptors
        }
    }
    private final class Box { var config: Configuration; init(_ c: Configuration) { config = c } }
    private let box = Box(Configuration())
    private var results = FetchedResults<Result>()
    public init(sortDescriptors: [NSSortDescriptor] = [], predicate: NSPredicate? = nil, animation: Animation? = nil) {
        self.box.config = Configuration(nsPredicate: predicate, nsSortDescriptors: sortDescriptors)
    }
    public init(fetchRequest: Any, animation: Animation? = nil) {}
    public init(fetchRequest: Any, transaction: Transaction) {}
    public init(entity: Any, sortDescriptors: [NSSortDescriptor] = [], predicate: NSPredicate? = nil, animation: Animation? = nil) {}
    public var wrappedValue: FetchedResults<Result> { return results }
    public var projectedValue: Binding<FetchRequest<Result>.Configuration> {
        return Binding(get: { self.box.config }, set: { self.box.config = $0 })
    }
    public mutating func update() {}
}

public struct FetchedResults<Result: NSFetchRequestResult>: RandomAccessCollection {
    public typealias Element = Result
    public typealias Index = Int
    public typealias Indices = Range<Int>
    public typealias Iterator = IndexingIterator<FetchedResults<Result>>
    public typealias SubSequence = Slice<FetchedResults<Result>>
    public var items: [Result] = []
    public init() {}
    public var nsSortDescriptors: [NSSortDescriptor] {
        get { return [] } nonmutating set {}
    }
    public var nsPredicate: NSPredicate? {
        get { return nil } nonmutating set {}
    }
    public var sortDescriptors: [SortDescriptor<Result>] {
        get { return [] } nonmutating set {}
    }
    public var startIndex: Int { return 0 }
    public var endIndex: Int { return items.count }
    public subscript(position: Int) -> Result { return items[position] }
}

public struct SectionedFetchRequest<SectionIdentifier: Hashable, Result: NSFetchRequestResult>: DynamicProperty {
    public struct Configuration {
        public var sectionIdentifier: KeyPath<Result, SectionIdentifier>
        public var nsPredicate: NSPredicate?
        public var nsSortDescriptors: [NSSortDescriptor]
        public var sortDescriptors: [SortDescriptor<Result>] {
            get { return [] }
            set {}
        }
        public init(sectionIdentifier: KeyPath<Result, SectionIdentifier>, nsPredicate: NSPredicate? = nil, nsSortDescriptors: [NSSortDescriptor] = []) {
            self.sectionIdentifier = sectionIdentifier; self.nsPredicate = nsPredicate; self.nsSortDescriptors = nsSortDescriptors
        }
    }
    private final class Box { var config: Configuration; init(_ c: Configuration) { config = c } }
    private let box: Box
    private var results = SectionedFetchResults<SectionIdentifier, Result>()
    public init(sectionIdentifier: KeyPath<Result, SectionIdentifier>, sortDescriptors: [NSSortDescriptor] = [], predicate: NSPredicate? = nil, animation: Animation? = nil) {
        self.box = Box(Configuration(sectionIdentifier: sectionIdentifier, nsPredicate: predicate, nsSortDescriptors: sortDescriptors))
    }
    public init(fetchRequest: Any, sectionIdentifier: KeyPath<Result, SectionIdentifier>, animation: Animation? = nil) {
        self.box = Box(Configuration(sectionIdentifier: sectionIdentifier))
    }
    public init(fetchRequest: Any, sectionIdentifier: KeyPath<Result, SectionIdentifier>, transaction: Transaction) {
        self.box = Box(Configuration(sectionIdentifier: sectionIdentifier))
    }
    public init(entity: Any, sectionIdentifier: KeyPath<Result, SectionIdentifier>, sortDescriptors: [NSSortDescriptor] = [], predicate: NSPredicate? = nil, animation: Animation? = nil) {
        self.box = Box(Configuration(sectionIdentifier: sectionIdentifier, nsPredicate: predicate, nsSortDescriptors: sortDescriptors))
    }
    public var wrappedValue: SectionedFetchResults<SectionIdentifier, Result> { return results }
    public var projectedValue: Binding<SectionedFetchRequest<SectionIdentifier, Result>.Configuration> {
        return Binding(get: { self.box.config }, set: { self.box.config = $0 })
    }
    public func update() {}
}

public struct SectionedFetchResults<SectionIdentifier: Hashable, Result: NSFetchRequestResult>: RandomAccessCollection {
    public struct Section: Identifiable, RandomAccessCollection {
        public typealias Element = Result
        public typealias ID = SectionIdentifier
        public typealias Index = Int
        public typealias Indices = Range<Int>
        public typealias Iterator = IndexingIterator<SectionedFetchResults<SectionIdentifier, Result>.Section>
        public typealias SubSequence = Slice<SectionedFetchResults<SectionIdentifier, Result>.Section>
        public let id: SectionIdentifier
        public var items: [Result] = []
        public var startIndex: Int { return 0 }
        public var endIndex: Int { return items.count }
        public subscript(position: Int) -> Result { return items[position] }
    }
    public typealias Element = SectionedFetchResults<SectionIdentifier, Result>.Section
    public typealias Index = Int
    public typealias Indices = Range<Int>
    public typealias Iterator = IndexingIterator<SectionedFetchResults<SectionIdentifier, Result>>
    public typealias SubSequence = Slice<SectionedFetchResults<SectionIdentifier, Result>>
    public var sections: [Section] = []
    public init() {}
    public var nsSortDescriptors: [NSSortDescriptor] {
        get { return [] } nonmutating set {}
    }
    public var nsPredicate: NSPredicate? {
        get { return nil } nonmutating set {}
    }
    public var sectionIdentifier: KeyPath<Result, SectionIdentifier> {
        get { fatalError() } nonmutating set {}
    }
    public var sortDescriptors: [SortDescriptor<Result>] {
        get { return [] } nonmutating set {}
    }
    public var startIndex: Int { return 0 }
    public var endIndex: Int { return sections.count }
    public subscript(position: Int) -> Section { return sections[position] }
}

// ---- FocusedObject / ReferenceFileDocumentConfiguration --------------------

@propertyWrapper
public struct FocusedObject<ObjectType: ObservableObject>: DynamicProperty {
    @dynamicMemberLookup public struct Wrapper {
        let root: ObjectType
        public subscript<T>(dynamicMember keyPath: ReferenceWritableKeyPath<ObjectType, T>) -> Binding<T> {
            return Binding(get: { self.root[keyPath: keyPath] }, set: { self.root[keyPath: keyPath] = $0 })
        }
    }
    private var store: ObjectType?
    public init() { self.store = nil }
    public var wrappedValue: ObjectType? { return store }
    public var projectedValue: FocusedObject<ObjectType>.Wrapper? {
        guard let s = store else { return nil }
        return Wrapper(root: s)
    }
    public mutating func update() {}
}

public struct ReferenceFileDocumentConfiguration<Document: ReferenceFileDocument> {
    @ObservedObject public var document: Document
    public var fileURL: URL?
    public var isEditable: Bool
    public init(document: Document) {
        self._document = ObservedObject(wrappedValue: document)
        self.fileURL = nil; self.isEditable = true
    }
}

// ---- ImageRenderer ---------------------------------------------------------

public final class ImageRenderer<Content: View>: ObservableObject {
    public let objectWillChange: PassthroughSubject<Void, Never> = PassthroughSubject()
    public final var content: Content
    public final var proposedSize: ProposedViewSize = .unspecified
    public final var scale: CGFloat = 1
    public final var isOpaque: Bool = false
    public final var colorMode: ColorRenderingMode = .nonLinear
    public final var isObservationEnabled: Bool = true
    public init(content: Content) { self.content = content }
    public final var cgImage: CGImage? {
        // Apple's ImageRenderer uses proposedSize when given, otherwise the
        // view's ideal size; `scale` multiplies the pixel dimensions.
        let mr = _SwiftUIRenderer(width: 1, height: 1)
        mr.placeholderMode = true
        let m = mr.measureIdeal(content)
        let sc = max(0.01, scale)
        let w = Int(((proposedSize.width ?? m.width) * sc).rounded())
        let h = Int(((proposedSize.height ?? m.height) * sc).rounded())
        let r = _SwiftUIRenderer(width: CGFloat(max(1, w)), height: CGFloat(max(1, h)))
        r.placeholderMode = true
        let ctx = r.render(content)
        return ctx.makeImage()
    }
    public final var nsImage: NSImage? {
        guard let img = cgImage else { return nil }
        return NSImage(cgImage: img)
    }
    public final func render(rasterizationScale: CGFloat = 1, renderer: (CGSize, (CGContext) -> Void) -> Void) {
        let w = proposedSize.width ?? 100, h = proposedSize.height ?? 100
        let r = _SwiftUIRenderer(width: w, height: h)
        let ctx = r.render(content)
        renderer(CGSize(width: w, height: h)) { c in _ = c }
        _ = ctx
    }
    public typealias ObjectWillChangePublisher = PassthroughSubject<Void, Never>
}

// ---- withAnimation completion ----------------------------------------------

public func withAnimation<Result>(_ animation: Animation? = .default, completionCriteria: AnimationCompletionCriteria = .logicallyComplete, _ body: () throws -> Result, completion: @escaping () -> Void) rethrows -> Result {
    let r = try withAnimation(animation, body)
    completion()
    return r
}

// ---- Previews / Environment entry macros -----------------------------------

public enum Preview {
    public struct ViewTraits {}
}

public struct PreviewTrait<T> {
    public init() {}
}

@freestanding(declaration) public macro Preview(_ name: String? = nil, @ViewBuilder body: @escaping @MainActor () -> any View) = #externalMacro(module: "SwiftUIMacros", type: "SwiftUIView")
@freestanding(declaration) public macro Preview(_ name: String? = nil, traits: PreviewTrait<Preview.ViewTraits>, _ additionalTraits: PreviewTrait<Preview.ViewTraits>..., @ViewBuilder body: @escaping @MainActor () -> any View) = #externalMacro(module: "PreviewsMacros", type: "SwiftUIView")
@attached(peer) public macro Previewable() = #externalMacro(module: "PreviewsMacros", type: "PreviewableMacro")
@attached(accessor) @attached(peer, names: prefixed(__Key_)) public macro Entry() = #externalMacro(module: "SwiftUIMacros", type: "EntryMacro")
