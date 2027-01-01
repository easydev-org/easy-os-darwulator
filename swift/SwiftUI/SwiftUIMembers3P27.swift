// P27.3z+14: remaining Shape / ShapeStyle / ShapeView / View / Gesture /
// TableRowContent extensions and miscellaneous value-type members.

// ---- Shape geometry helpers ------------------------------------------------

public struct _SizedShape<Content: Shape>: Shape {
    public var shape: Content
    public var size: CGSize
    public var anchor: UnitPoint
    public init(shape: Content, size: CGSize, anchor: UnitPoint = .center) {
        self.shape = shape; self.size = size; self.anchor = anchor
    }
    public func path(in rect: CGRect) -> Path {
        let r = CGRect(x: rect.midX - size.width * anchor.x, y: rect.midY - size.height * anchor.y, width: size.width, height: size.height)
        return shape.path(in: r)
    }
    public typealias AnimatableData = Content.AnimatableData
    public var animatableData: Content.AnimatableData {
        get { return shape.animatableData }
        set { shape.animatableData = newValue }
    }
}
public struct _TrimmedShape<Content: Shape>: Shape {
    public var shape: Content
    public var from: CGFloat
    public var to: CGFloat
    public init(shape: Content, from: CGFloat, to: CGFloat) { self.shape = shape; self.from = from; self.to = to }
    public func path(in rect: CGRect) -> Path { return shape.path(in: rect).trimmedPath(from: from, to: to) }
}
public struct _ShapeIntersection<T: Shape, U: Shape>: Shape {
    public var lhs: T; public var rhs: U
    public init(_ lhs: T, _ rhs: U) { self.lhs = lhs; self.rhs = rhs }
    public func path(in rect: CGRect) -> Path { return lhs.path(in: rect).intersection(rhs.path(in: rect)) }
}
public struct _ShapeUnion<T: Shape, U: Shape>: Shape {
    public var lhs: T; public var rhs: U
    public init(_ lhs: T, _ rhs: U) { self.lhs = lhs; self.rhs = rhs }
    public func path(in rect: CGRect) -> Path { return lhs.path(in: rect).union(rhs.path(in: rect)) }
}
public struct _ShapeSubtracting<T: Shape, U: Shape>: Shape {
    public var lhs: T; public var rhs: U
    public init(_ lhs: T, _ rhs: U) { self.lhs = lhs; self.rhs = rhs }
    public func path(in rect: CGRect) -> Path { return lhs.path(in: rect).subtracting(rhs.path(in: rect)) }
}
public struct _ShapeSymmetricDifference<T: Shape, U: Shape>: Shape {
    public var lhs: T; public var rhs: U
    public init(_ lhs: T, _ rhs: U) { self.lhs = lhs; self.rhs = rhs }
    public func path(in rect: CGRect) -> Path { return lhs.path(in: rect).symmetricDifference(rhs.path(in: rect)) }
}
public struct _ShapeLineIntersection<T: Shape, U: Shape>: Shape {
    public var lhs: T; public var rhs: U
    public init(_ lhs: T, _ rhs: U) { self.lhs = lhs; self.rhs = rhs }
    public func path(in rect: CGRect) -> Path { return lhs.path(in: rect).lineIntersection(rhs.path(in: rect)) }
}
public struct _ShapeLineSubtraction<T: Shape, U: Shape>: Shape {
    public var lhs: T; public var rhs: U
    public init(_ lhs: T, _ rhs: U) { self.lhs = lhs; self.rhs = rhs }
    public func path(in rect: CGRect) -> Path { return lhs.path(in: rect).lineSubtraction(rhs.path(in: rect)) }
}

extension Shape {
    public func trim(from startFraction: CGFloat = 0, to endFraction: CGFloat = 1) -> some Shape {
        return _TrimmedShape(shape: self, from: startFraction, to: endFraction)
    }
    public func size(_ size: CGSize) -> some Shape { return _SizedShape(shape: self, size: size, anchor: .center) }
    public func size(_ size: CGSize, anchor: UnitPoint) -> some Shape { return _SizedShape(shape: self, size: size, anchor: anchor) }
    public func size(width: CGFloat, height: CGFloat) -> some Shape { return _SizedShape(shape: self, size: CGSize(width: width, height: height), anchor: .center) }
    public func size(width: CGFloat, height: CGFloat, anchor: UnitPoint) -> some Shape { return _SizedShape(shape: self, size: CGSize(width: width, height: height), anchor: anchor) }
    public func intersection<T: Shape>(_ other: T, eoFill: Bool = false) -> some Shape { return _ShapeIntersection(self, other) }
    public func union<T: Shape>(_ other: T, eoFill: Bool = false) -> some Shape { return _ShapeUnion(self, other) }
    public func subtracting<T: Shape>(_ other: T, eoFill: Bool = false) -> some Shape { return _ShapeSubtracting(self, other) }
    public func symmetricDifference<T: Shape>(_ other: T, eoFill: Bool = false) -> some Shape { return _ShapeSymmetricDifference(self, other) }
    public func lineIntersection<T: Shape>(_ other: T, eoFill: Bool = false) -> some Shape { return _ShapeLineIntersection(self, other) }
    public func lineSubtraction<T: Shape>(_ other: T, eoFill: Bool = false) -> some Shape { return _ShapeLineSubtraction(self, other) }
    public func stroke<S: ShapeStyle>(_ content: S, style: StrokeStyle) -> some View {
        return StrokeShapeView(shape: self, style: content, strokeStyle: style, isAntialiased: true, background: EmptyView())
    }
    public func stroke<S: ShapeStyle>(_ content: S, lineWidth: CGFloat = 1) -> some View {
        return StrokeShapeView(shape: self, style: content, strokeStyle: StrokeStyle(lineWidth: lineWidth), isAntialiased: true, background: EmptyView())
    }
}
extension InsettableShape {
    public func strokeBorder<S: ShapeStyle>(_ content: S = ForegroundStyle(), style: StrokeStyle, antialiased: Bool = true) -> StrokeBorderShapeView<Self, S, EmptyView> {
        return StrokeBorderShapeView(shape: self, style: content, strokeStyle: style, isAntialiased: antialiased, background: EmptyView())
    }
    public func strokeBorder<S: ShapeStyle>(_ content: S = ForegroundStyle(), lineWidth: CGFloat = 1, antialiased: Bool = true) -> StrokeBorderShapeView<Self, S, EmptyView> {
        return strokeBorder(content, style: StrokeStyle(lineWidth: lineWidth), antialiased: antialiased)
    }
    public func strokeBorder(lineWidth: CGFloat = 1, antialiased: Bool = true) -> some View {
        return strokeBorder(ForegroundStyle(), style: StrokeStyle(lineWidth: lineWidth), antialiased: antialiased)
    }
    public func strokeBorder(style: StrokeStyle, antialiased: Bool = true) -> some View {
        return strokeBorder(ForegroundStyle(), style: style, antialiased: antialiased)
    }
}

// ---- ShapeView -------------------------------------------------------------

extension ShapeView {
    public func fill<S: ShapeStyle>(_ content: S = ForegroundStyle(), style: FillStyle = FillStyle()) -> FillShapeView<Self.Content, S, Self> {
        return FillShapeView(shape: shape, style: content, fillStyle: style, background: self)
    }
    public func stroke<S: ShapeStyle>(_ content: S, style: StrokeStyle, antialiased: Bool = true) -> StrokeShapeView<Self.Content, S, Self> {
        return StrokeShapeView(shape: shape, style: content, strokeStyle: style, isAntialiased: antialiased, background: self)
    }
    public func stroke<S: ShapeStyle>(_ content: S, lineWidth: CGFloat = 1, antialiased: Bool = true) -> StrokeShapeView<Self.Content, S, Self> {
        return stroke(content, style: StrokeStyle(lineWidth: lineWidth), antialiased: antialiased)
    }
}
extension ShapeView where Self.Content: InsettableShape {
    public func strokeBorder<S: ShapeStyle>(_ content: S = ForegroundStyle(), style: StrokeStyle, antialiased: Bool = true) -> StrokeBorderShapeView<Self.Content, S, Self> {
        return StrokeBorderShapeView(shape: shape, style: content, strokeStyle: style, isAntialiased: antialiased, background: self)
    }
    public func strokeBorder<S: ShapeStyle>(_ content: S = ForegroundStyle(), lineWidth: CGFloat = 1, antialiased: Bool = true) -> StrokeBorderShapeView<Self.Content, S, Self> {
        return strokeBorder(content, style: StrokeStyle(lineWidth: lineWidth), antialiased: antialiased)
    }
}

// ---- ShapeStyle style modifiers --------------------------------------------

public struct _BlendModeShapeStyle<S: ShapeStyle>: ShapeStyle {
    public var style: S
    public var blendMode: BlendMode
    public typealias Resolved = S.Resolved
    public func _apply(to shape: inout _ShapeStyle_Shape) { style._apply(to: &shape) }
    public static func _apply(to type: inout _ShapeStyle_ShapeType) { S._apply(to: &type) }
    public func resolve(in environment: EnvironmentValues) -> S.Resolved { return style.resolve(in: environment) }
}
public struct _ShadowShapeStyle<S: ShapeStyle>: ShapeStyle {
    public var style: S
    public var shadowStyle: ShadowStyle
    public typealias Resolved = S.Resolved
    public func _apply(to shape: inout _ShapeStyle_Shape) { style._apply(to: &shape) }
    public static func _apply(to type: inout _ShapeStyle_ShapeType) { S._apply(to: &type) }
    public func resolve(in environment: EnvironmentValues) -> S.Resolved { return style.resolve(in: environment) }
}
public struct _MaterialActiveAppearanceShapeStyle<S: ShapeStyle>: ShapeStyle {
    public var style: S
    public var appearance: MaterialActiveAppearance
    public typealias Resolved = S.Resolved
    public func _apply(to shape: inout _ShapeStyle_Shape) { style._apply(to: &shape) }
    public static func _apply(to type: inout _ShapeStyle_ShapeType) { S._apply(to: &type) }
    public func resolve(in environment: EnvironmentValues) -> S.Resolved { return style.resolve(in: environment) }
}
public struct _OpacityShapeStyle<S: ShapeStyle>: ShapeStyle {
    public var style: S
    public var opacity: Double
    public typealias Resolved = S.Resolved
    public func _apply(to shape: inout _ShapeStyle_Shape) { style._apply(to: &shape) }
    public static func _apply(to type: inout _ShapeStyle_ShapeType) { S._apply(to: &type) }
    public func resolve(in environment: EnvironmentValues) -> S.Resolved { return style.resolve(in: environment) }
}
extension ShapeStyle {
    public func blendMode(_ mode: BlendMode) -> some ShapeStyle { return _BlendModeShapeStyle(style: self, blendMode: mode) }
    public func shadow(_ style: ShadowStyle) -> some ShapeStyle { return _ShadowShapeStyle(style: self, shadowStyle: style) }
    public func materialActiveAppearance(_ appearance: MaterialActiveAppearance) -> some ShapeStyle {
        return _MaterialActiveAppearanceShapeStyle(style: self, appearance: appearance)
    }
}
extension ShapeStyle where Self == AnyShapeStyle {
    public static func opacity(_ opacity: Double) -> some ShapeStyle {
        return _OpacityShapeStyle(style: AnyShapeStyle(ForegroundStyle()), opacity: opacity)
    }
    public static func blendMode(_ mode: BlendMode) -> some ShapeStyle {
        return _BlendModeShapeStyle(style: AnyShapeStyle(ForegroundStyle()), blendMode: mode)
    }
    public static func shadow(_ style: ShadowStyle) -> some ShapeStyle {
        return _ShadowShapeStyle(style: AnyShapeStyle(ForegroundStyle()), shadowStyle: style)
    }
}
extension ShapeStyle where Self: View, Self.Body == _ShapeView<Rectangle, Self> {
    public var body: _ShapeView<Rectangle, Self> { return _ShapeView(shape: Rectangle(), style: self) }
}

// ---- View: remaining overloads ---------------------------------------------

extension View {
    public func contextMenu<M: View, P: View>(@ViewBuilder menuItems: () -> M, @ViewBuilder preview: () -> P) -> some View {
        return _ModifiedView(self, _Mod(name: "contextMenu"))
    }
    @_disfavoredOverload public func alert<S: StringProtocol, A: View, M: View, T>(_ title: S, isPresented: Binding<Bool>, presenting data: T?, @ViewBuilder actions: (T) -> A, @ViewBuilder message: (T) -> M) -> some View {
        return _ModifiedView(self, _Mod(name: "alert", isPresented: { isPresented.wrappedValue }))
    }
    public func alert<E: LocalizedError, A: View, M: View>(isPresented: Binding<Bool>, error: E?, @ViewBuilder actions: (E) -> A, @ViewBuilder message: (E) -> M) -> some View {
        return _ModifiedView(self, _Mod(name: "alert", isPresented: { isPresented.wrappedValue }))
    }
    @_disfavoredOverload public func confirmationDialog<S: StringProtocol, A: View, M: View, T>(_ title: S, isPresented: Binding<Bool>, titleVisibility: Visibility = .automatic, presenting data: T?, @ViewBuilder actions: (T) -> A, @ViewBuilder message: (T) -> M) -> some View {
        return _ModifiedView(self, _Mod(name: "confirmationDialog", isPresented: { isPresented.wrappedValue }))
    }
        public func dismissalConfirmationDialog<A: View>(_ titleKey: LocalizedStringKey, shouldPresent: Bool, @ViewBuilder actions: () -> A) -> some View {
        return _ModifiedView(self, _Mod(name: "dismissalConfirmationDialog", args: ["title": titleKey.key, "presented": shouldPresent ? "1" : "0"]))
    }
    public func dismissalConfirmationDialog<A: View, M: View>(_ titleKey: LocalizedStringKey, shouldPresent: Bool, @ViewBuilder actions: () -> A, @ViewBuilder message: () -> M) -> some View {

        return _ModifiedView(self, _Mod(name: "dismissalConfirmationDialog"))
    }
    @_disfavoredOverload public func dismissalConfirmationDialog<S: StringProtocol, A: View, M: View>(_ title: S, shouldPresent: Bool, @ViewBuilder actions: () -> A, @ViewBuilder message: () -> M) -> some View {
        return _ModifiedView(self, _Mod(name: "dismissalConfirmationDialog"))
    }
    public func dismissalConfirmationDialog<A: View, M: View>(_ title: Text, shouldPresent: Bool, @ViewBuilder actions: () -> A, @ViewBuilder message: () -> M) -> some View {
        return _ModifiedView(self, _Mod(name: "dismissalConfirmationDialog"))
    }
    public func draggable<V: View, T: Transferable>(_ payload: @autoclosure @escaping () -> T, @ViewBuilder preview: () -> V) -> some View {
        return _ModifiedView(self, _Mod(name: "draggable", args: ["type": "\(T.self)"]))
    }
    public func exportableToServices<T: Transferable>(_ payload: @autoclosure @escaping () -> [T], onEdit: @escaping ([T]) -> Bool) -> some View {
        return _ModifiedView(self, _Mod(name: "exportableToServices"))
    }
    public func fileImporter(isPresented: Binding<Bool>, allowedContentTypes: [UTType], allowsMultipleSelection: Bool, onCompletion: @escaping (_ result: Result<[URL], any Error>) -> Void, onCancellation: @escaping () -> Void) -> some View {
        return _ModifiedView(self, _Mod(name: "fileImporter", isPresented: { isPresented.wrappedValue }))
    }
    public func fileMover(isPresented: Binding<Bool>, file: URL?, onCompletion: @escaping (Result<URL, any Error>) -> Void, onCancellation: @escaping () -> Void) -> some View {
        return _ModifiedView(self, _Mod(name: "fileMover", isPresented: { isPresented.wrappedValue }))
    }
    public func fileMover<C: Collection>(isPresented: Binding<Bool>, files: C, onCompletion: @escaping (Result<[URL], any Error>) -> Void, onCancellation: @escaping () -> Void) -> some View where C.Element == URL {
        return _ModifiedView(self, _Mod(name: "fileMover", isPresented: { isPresented.wrappedValue }))
    }
    public func onDrag<V: View>(_ data: @escaping () -> NSItemProvider, @ViewBuilder preview: () -> V) -> some View {
        return _ModifiedView(self, _Mod(name: "onDrag"))
    }
    public func pasteDestination<T: Transferable>(for payloadType: T.Type = T.self, action: @escaping ([T]) -> Void, validator: @escaping ([T]) -> [T] = { $0 }) -> some View {
        return _ModifiedView(self, _Mod(name: "pasteDestination"))
    }
    public func popover<Item: Identifiable, Content: View>(item: Binding<Item?>, attachmentAnchor: PopoverAttachmentAnchor = .rect(Anchor<CGRect>.Source(CGRect.zero)), @ViewBuilder content: @escaping (Item) -> Content) -> some View {
        return _ModifiedView(self, _Mod(name: "popover", isPresented: { item.wrappedValue != nil }))
    }
    public func transaction<V: View>(_ transform: @escaping (inout Transaction) -> Void, @ViewBuilder body: (PlaceholderContentView<Self>) -> V) -> some View {
        return _ModifiedView(self, _Mod(name: "transaction"))
    }
    public func dropDestination<T: Transferable>(for payloadType: T.Type = T.self, action: @escaping ([T]) -> Void) -> some View {
        return _ModifiedView(self, _Mod(name: "dropDestination", args: ["type": "\(T.self)"]))
    }
}

// ---- TableRowContent -------------------------------------------------------

public struct _ModifiedTableRowContent<Content: TableRowContent>: TableRowContent {
    public typealias TableRowValue = Content.TableRowValue
    public typealias TableRowBody = Never
    public var content: Content
    public var name: String
    public init(_ content: Content, name: String) { self.content = content; self.name = name }
    public var tableRowBody: Never { fatalError() }
}
extension TableRowContent {
    public func selectionDisabled(_ isDisabled: Bool = true) -> some TableRowContent<Self.TableRowValue> {
        return _ModifiedTableRowContent(self, name: "selectionDisabled")
    }
    public func draggable<T: Transferable>(_ payload: @autoclosure @escaping () -> T) -> some TableRowContent<Self.TableRowValue> {
        return _ModifiedTableRowContent(self, name: "draggable")
    }
    public func dropDestination<T: Transferable>(for payloadType: T.Type = T.self, action: @escaping ([T]) -> Void) -> some TableRowContent<Self.TableRowValue> {
        return _ModifiedTableRowContent(self, name: "dropDestination")
    }
    public func itemProvider(_ action: (() -> NSItemProvider?)?) -> ModifiedContent<Self, ItemProviderTableRowModifier> {
        return ModifiedContent(content: self, modifier: ItemProviderTableRowModifier(action: action))
    }
    public func onHover(perform action: @escaping (Bool) -> Void) -> some TableRowContent<Self.TableRowValue> {
        return _ModifiedTableRowContent(self, name: "onHover")
    }
    public func contextMenu<M: View>(@ViewBuilder menuItems: @escaping () -> M) -> ModifiedContent<Self, _ContextMenuTableRowModifier<M>> {
        return ModifiedContent(content: self, modifier: _ContextMenuTableRowModifier(menuItems: menuItems))
    }
    public func contextMenu<M: View, P: View>(@ViewBuilder menuItems: @escaping () -> M, @ViewBuilder preview: @escaping () -> P) -> ModifiedContent<Self, _ContextMenuPreviewTableRowModifier<M, P>> {
        return ModifiedContent(content: self, modifier: _ContextMenuPreviewTableRowModifier(menuItems: menuItems, preview: preview))
    }
}

// ---- Gesture ---------------------------------------------------------------

public struct _MapGesture<Content: Gesture, Value>: Gesture {
    public typealias Body = Never
    public var content: Content
    public var body_: (Content.Value) -> Value
    public init(content: Content, body: @escaping (Content.Value) -> Value) { self.content = content; self.body_ = body }
    public func _makeGestureNode(changed: Bool, onChanged: @escaping (Value) -> Void, onEnded: @escaping (Value) -> Void) -> _VNode {
        let fn = body_
        return content._makeGestureNode(changed: changed, onChanged: { v in onChanged(fn(v)) }, onEnded: { v in onEnded(fn(v)) })
    }
}
public struct _ModifiersGesture<Content: Gesture>: Gesture {
    public typealias Body = Never
    public typealias Value = Content.Value
    public var content: Content
    public var modifiers: EventModifiers
    public init(content: Content, modifiers: EventModifiers) { self.content = content; self.modifiers = modifiers }
    public func _makeGestureNode(changed: Bool, onChanged: @escaping (Value) -> Void, onEnded: @escaping (Value) -> Void) -> _VNode {
        return content._makeGestureNode(changed: changed, onChanged: onChanged, onEnded: onEnded)
    }
}
extension Gesture {
    public func sequenced<Other: Gesture>(before other: Other) -> SequenceGesture<Self, Other> {
        return SequenceGesture(self, other)
    }
    public func simultaneously<Other: Gesture>(with other: Other) -> SimultaneousGesture<Self, Other> {
        return SimultaneousGesture(self, other)
    }
    public func exclusively<Other: Gesture>(before other: Other) -> ExclusiveGesture<Self, Other> {
        return ExclusiveGesture(self, other)
    }
    public func map<T>(_ body: @escaping (Self.Value) -> T) -> _MapGesture<Self, T> {
        return _MapGesture(content: self, body: body)
    }
    public func modifiers(_ modifiers: EventModifiers) -> _ModifiersGesture<Self> {
        return _ModifiersGesture(content: self, modifiers: modifiers)
    }
}

// ---- Layout callAsFunction -------------------------------------------------

public struct _LayoutCallView<Content: View>: View, _SwiftUIViewNode {
    public var content: Content
    public init(content: Content) { self.content = content }
    public typealias Body = Never
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { return _renderAny(content) }
}
extension AnyLayout {
    public func callAsFunction<V: View>(@ViewBuilder _ content: () -> V) -> some View {
        return _LayoutCallView(content: content())
    }
}
extension HStackLayout {
    public func callAsFunction<V: View>(@ViewBuilder _ content: () -> V) -> some View {
        return _LayoutCallView(content: content())
    }
}
extension VStackLayout {
    public func callAsFunction<V: View>(@ViewBuilder _ content: () -> V) -> some View {
        return _LayoutCallView(content: content())
    }
}
extension ZStackLayout {
    public func callAsFunction<V: View>(@ViewBuilder _ content: () -> V) -> some View {
        return _LayoutCallView(content: content())
    }
}

// ---- Transition / AnyTransition --------------------------------------------

extension Transition where Self == OpacityTransition {
    public static var opacity: OpacityTransition { return OpacityTransition() }
}
extension AnyTransition {
    public static func offset(_ offset: CGSize) -> AnyTransition { return AnyTransition(name: "offset(x:\(offset.width),y:\(offset.height))") }
    public static func offset(x: CGFloat = 0, y: CGFloat = 0) -> AnyTransition { return AnyTransition(name: "offset(x:\(x),y:\(y))") }
}

// ---- Anchor / gradients / shaders ------------------------------------------

extension Anchor.Source where Value == CGPoint {
    public static var center: Anchor<CGPoint>.Source { return Anchor<CGPoint>.Source(CGPoint.zero) }
}
extension Anchor.Source {
    public static func point(_ p: CGPoint) -> Anchor<Value>.Source { return Anchor<Value>.Source(p) }
}
extension AngularGradient {
    public init(colors: [Color], center: UnitPoint, angle: Angle) {
        self.init(colors: colors, center: center, startAngle: CGFloat(angle.radians), endAngle: CGFloat(angle.radians) + 6.283185307179586)
    }
    public init(stops: [Gradient.Stop], center: UnitPoint, angle: Angle) {
        self.init(gradient: Gradient(stops: stops), center: center, angle: angle)
    }
}
extension ShaderFunction {
    public init(library: ShaderLibrary, name: String) { self.init(name: library.name + "." + name) }
}
extension ShaderLibrary {
    public init(data: Data) { self.init(name: "data") }
    public init(url: URL) { self.init(name: url.lastPathComponent) }
}

// ---- TimeDataSource / TypesettingLanguage / TextSelectability --------------

extension TimeDataSource {
    public static var currentDate: TimeDataSource<Date> { return TimeDataSource<Date>(Date()) }
    public static func dateRange(endingAt date: Date) -> TimeDataSource<Range<Date>> { return TimeDataSource<Range<Date>>(Date(timeIntervalSinceReferenceDate: 0)..<date) }
    public static func dateRange(startingAt date: Date) -> TimeDataSource<Range<Date>> { return TimeDataSource<Range<Date>>(date..<Date(timeIntervalSince1970: 4102444800)) }
    public static func durationOffset(to date: Date) -> TimeDataSource<Duration> { return TimeDataSource<Duration>(Duration.seconds(0)) }
}
extension TypesettingLanguage {
    public static func explicit(_ language: String) -> TypesettingLanguage { return TypesettingLanguage(language) }
}
extension TextSelectability where Self == DisabledTextSelectability {
    public static var disabled: DisabledTextSelectability { return DisabledTextSelectability() }
}
extension TimelineSchedule {
    public static func explicit<S: Sequence>(_ dates: S) -> ExplicitTimelineSchedule<S> where S.Element == Date {
        return ExplicitTimelineSchedule(dates)
    }
}

// ---- Transaction / StrokeStyle / ScrollPosition / UnitPoint / VerticalAlignment

extension Transaction {
    public var animation: Animation? {
        get { return nil }
        set {}
    }
    public var disablesAnimations: Bool {
        get { return false }
        set {}
    }
    public var isContinuous: Bool { return true }
    public var scrollTargetAnchor: UnitPoint? { return nil }
    public var tracksVelocity: Bool { return false }
    public init(animation: Animation?) { self.init() }
}
extension StrokeStyle {
    public typealias AnimatableData = AnimatablePair<CGFloat, AnimatablePair<CGFloat, AnimatablePair<CGFloat, CGFloat>>>
    public var animatableData: StrokeStyle.AnimatableData {
        get { return AnimatablePair(lineWidth, AnimatablePair(miterLimit, AnimatablePair(dashPhase, 0))) }
        set { lineWidth = newValue.first; miterLimit = newValue.second.first; dashPhase = newValue.second.second.first }
    }
}
extension ScrollPosition {
    public mutating func scrollTo(x: CGFloat) { point = CGPoint(x: x, y: point?.y ?? 0) }
}
extension UnitPoint {
    public init() { self.init(x: 0, y: 0) }
}
extension VerticalAlignment {
    public init(_ key: AlignmentKey) { self.init(id: key.id) }
    public func combineExplicit<S: Sequence>(_ values: S) -> CGFloat? where S.Element == CGFloat? {
        var out: CGFloat? = nil
        for v in values { if let v = v { out = out.map { max($0, v) } ?? v } }
        return out
    }
}
extension ViewModifier {
    public func animation(_ animation: Animation?) -> some ViewModifier { return self }
    public func transaction(_ transaction: Transaction) -> some ViewModifier { return self }
    public func concat<T>(_ modifier: T) -> ModifiedContent<Self, T> { return ModifiedContent(content: self, modifier: modifier) }
}
extension VisualEffect {
    public func blendMode(_ blendMode: BlendMode) -> some VisualEffect { return self }
}

// ---- SystemFormatStyle Codable / input -------------------------------------

extension SystemFormatStyle.DateReference {
    public func encode(to encoder: Encoder) throws {}
    public init(from decoder: Decoder) throws { self.init(to: Date()) }
}
extension SystemFormatStyle.DateOffset {
    public func encode(to encoder: Encoder) throws {}
    public init(from decoder: Decoder) throws { self.init(to: Date()) }
    public static func offset(to date: Date, allowedFields: Set<Date.ComponentsFormatStyle.Field> = [.year, .month, .week, .day, .hour, .minute, .second], maxFieldCount: Int = 2, sign: NumberFormatStyleConfiguration.SignDisplayStrategy = .automatic) -> SystemFormatStyle.DateOffset {
        return SystemFormatStyle.DateOffset(to: date, allowedFields: allowedFields, maxFieldCount: maxFieldCount, sign: sign)
    }
}
extension SystemFormatStyle.Stopwatch {
    public func encode(to encoder: Encoder) throws {}
    public init(from decoder: Decoder) throws { self.init(startingAt: Date()) }
}
extension SystemFormatStyle.Timer {
    public func encode(to encoder: Encoder) throws {}
    public init(from decoder: Decoder) throws { self.init() }
    public init(countingDownIn interval: ClosedRange<Date>, showsHours: Bool = true, maxFieldCount: Int = 3, maxPrecision: Any = 0) {
        self.init(countingUpIn: nil, countingDownIn: interval, showsHours: showsHours, maxFieldCount: maxFieldCount, maxPrecision: maxPrecision)
    }
    public init(countingUpIn interval: ClosedRange<Date>, showsHours: Bool = true, maxFieldCount: Int = 3, maxPrecision: Any = 0) {
        self.init(countingUpIn: interval, countingDownIn: nil, showsHours: showsHours, maxFieldCount: maxFieldCount, maxPrecision: maxPrecision)
    }
}

// ---- Text ------------------------------------------------------------------

extension Text {
    public func customAttribute<T: TextAttribute>(_ value: T) -> Text { return self }
    public func textVariant<V: TextVariantPreference>(_ preference: V) -> some View { return self }
}
