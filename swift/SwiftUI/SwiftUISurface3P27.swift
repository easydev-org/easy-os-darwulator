// P27.3z+17: MeshGradient View conformance, InsettableShape conformances,
// explicit Body aliases and Hashable members.

extension MeshGradient: View {}

extension Capsule: InsettableShape {
    public func inset(by amount: CGFloat) -> Capsule { return self }
}
extension Circle: InsettableShape {
    public func inset(by amount: CGFloat) -> Circle { return self }
}
extension Ellipse: InsettableShape {
    public func inset(by amount: CGFloat) -> Ellipse { return self }
}
extension RoundedRectangle: InsettableShape {
    public func inset(by amount: CGFloat) -> RoundedRectangle { return self }
}
extension ContainerRelativeShape: InsettableShape {
    public func inset(by amount: CGFloat) -> ContainerRelativeShape { return self }
}
extension UnevenRoundedRectangle: InsettableShape {
    public func inset(by amount: CGFloat) -> UnevenRoundedRectangle { return self }
}
extension ButtonBorderShape: InsettableShape {}

extension AsyncImage { public typealias Body = Never }

extension Button { public typealias Body = Never }

extension ColorPicker { public typealias Body = Never }

extension ControlGroup { public typealias Body = Never }

extension DatePicker { public typealias Body = Never }

extension DefaultTabLabel { public typealias Body = Never }

extension DisclosureGroup { public typealias Body = Never }

extension Divider { public typealias Body = Never }

extension DocumentGroup { public typealias Body = Never }

extension EditableCollectionContent { public typealias Body = Never }

extension Form { public typealias Body = Never }

extension Gauge { public typealias Body = Never }

extension Grid { public typealias Body = Never }

extension GridRow { public typealias Body = Never }

extension GroupBox { public typealias Body = Never }

extension LazyHGrid { public typealias Body = Never }

extension LazyHStack { public typealias Body = Never }

extension LazyVGrid { public typealias Body = Never }

extension LazyVStack { public typealias Body = Never }

extension Link { public typealias Body = Never }

extension List { public typealias Body = Never }

extension Menu { public typealias Body = Never }

extension MenuBarExtra { public typealias Body = Never }

extension MenuButton { public typealias Body = Never }

extension NavigationLink { public typealias Body = Never }

extension NavigationSplitView { public typealias Body = Never }

extension NavigationStack { public typealias Body = Never }

extension NavigationView { public typealias Body = Never }

extension OutlineGroup { public typealias Body = Never }

extension OutlineSubgroupChildren { public typealias Body = Never }

extension Picker { public typealias Body = Never }

extension ProgressView { public typealias Body = Never }

extension ScrollView { public typealias Body = Never }

extension SecureField { public typealias Body = Never }

extension Settings { public typealias Body = Never }

extension ShareLink { public typealias Body = Never }

extension Slider { public typealias Body = Never }

extension Stepper { public typealias Body = Never }

extension TabView { public typealias Body = Never }

extension Table { public typealias Body = Never }

extension TextEditor { public typealias Body = Never }

extension TextField { public typealias Body = Never }

extension Toggle { public typealias Body = Never }

extension ToolbarItem { public typealias Body = Never }

extension ToolbarItemGroup { public typealias Body = Never }

extension ViewThatFits { public typealias Body = Never }

extension Window { public typealias Body = Never }

extension WindowGroup { public typealias Body = Never }

extension AngularGradient { public typealias Body = _ShapeView<Rectangle, AngularGradient> }

extension AnyView { public typealias Body = Never }

extension Canvas { public typealias Body = Never }

extension Color { public typealias Body = Never }

extension EllipticalGradient { public typealias Body = _ShapeView<Rectangle, EllipticalGradient> }

extension EmptyView { public typealias Body = Never }

extension ForEach { public typealias Body = Never }

extension GeometryReader { public typealias Body = Never }

extension Group { public typealias Body = Never }

extension HStack { public typealias Body = Never }

extension Image { public typealias Body = Never }

extension KeyframeAnimator { public typealias Body = Never }

extension LinearGradient { public typealias Body = _ShapeView<Rectangle, LinearGradient> }

extension PhaseAnimator { public typealias Body = Never }

extension PlaceholderContentView { public typealias Body = Never }

extension RadialGradient { public typealias Body = _ShapeView<Rectangle, RadialGradient> }

extension Spacer { public typealias Body = Never }

extension StrokeShapeView { public typealias Body = Never }

extension Text { public typealias Body = Never }

extension TupleView { public typealias Body = Never }

extension VStack { public typealias Body = Never }

extension ZStack { public typealias Body = Never }

extension ButtonRepeatBehavior {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
}
extension PencilDoubleTapGestureValue {
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension PencilHoverPose {
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension SectionConfiguration.ID {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
}
extension SectionConfiguration.ID {
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension SpatialEventCollection.Event.ID {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
}
extension SpatialEventCollection.Event.ID {
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension Subview.ID {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
}
extension Subview.ID {
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension TextSelection.Indices {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
}
extension TextSelection.Indices {
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension TextSelection {
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension Visibility {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
}
extension Color.RGBColorSpace {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
}
extension Color.RGBColorSpace {
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension Color.Resolved {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
}
extension Color.Resolved {
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension ContentSizeCategory {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
}
extension DynamicTypeSize {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
}
extension LayoutDirection {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
}
extension LegibilityWeight {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
}
extension SystemFormatStyle.DateOffset {
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension SystemFormatStyle.DateReference {
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension SystemFormatStyle.Stopwatch {
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension SystemFormatStyle.Timer {
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
