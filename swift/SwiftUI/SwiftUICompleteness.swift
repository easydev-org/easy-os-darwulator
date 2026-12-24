// P27.3i: SwiftUI surface completeness members (Spring, Text, Binding, EdgeInsets,
// placements, transitions, shader, animation, color, misc enums).

extension Spring {
    public static var smooth: Spring { return Spring(response: 0.5, dampingRatio: 1.0) }
    public static func smooth(duration: TimeInterval = 0.5, extraBounce: Double = 0.0) -> Spring { return Spring(duration: duration, bounce: extraBounce) }
    public static var snappy: Spring { return Spring(response: 0.5, dampingRatio: 0.85) }
    public static func snappy(duration: TimeInterval = 0.5, extraBounce: Double = 0.0) -> Spring { return Spring(duration: duration, bounce: extraBounce) }
    public static var bouncy: Spring { return Spring(response: 0.5, dampingRatio: 0.7) }
    public static func bouncy(duration: TimeInterval = 0.5, extraBounce: Double = 0.0) -> Spring { return Spring(duration: duration, bounce: extraBounce) }
    public var settlingDuration: TimeInterval { return response * 4.0 }
    public func settlingDuration<V: VectorArithmetic>(target: V, initialVelocity: V = .zero, epsilon: Double) -> TimeInterval { return settlingDuration }
    public func value<V: VectorArithmetic>(target: V, initialVelocity: V = .zero, time: TimeInterval) -> V { return target }
    public func velocity<V: VectorArithmetic>(target: V, initialVelocity: V = .zero, time: TimeInterval) -> V { return .zero }
    public func update<V: VectorArithmetic>(value: inout V, velocity: inout V, target: V, deltaTime: TimeInterval) { value = target; velocity = .zero }
    public func force<V: VectorArithmetic>(target: V, position: V, velocity: V) -> V { return .zero }
    public func settlingDuration<V: Animatable>(fromValue: V, toValue: V, initialVelocity: V, epsilon: Double) -> TimeInterval { return settlingDuration }
    public func value<V: Animatable>(fromValue: V, toValue: V, initialVelocity: V, time: TimeInterval) -> V { return toValue }
    public func velocity<V: Animatable>(fromValue: V, toValue: V, initialVelocity: V, time: TimeInterval) -> V { return initialVelocity }
    public func force<V: Animatable>(fromValue: V, toValue: V, position: V, velocity: V) -> V { return velocity }
}

extension PointerStyle {
    public static let horizontalText = PointerStyle()
    public static let verticalText = PointerStyle()
    public static let rectSelection = PointerStyle()
    public static let columnResize = PointerStyle()
    public static let rowResize = PointerStyle()
    public static let frameResize = PointerStyle()
    public static let grabIdle = PointerStyle()
    public static let grabActive = PointerStyle()
    public static let zoomIn = PointerStyle()
    public static let zoomOut = PointerStyle()
    public static let link = PointerStyle()
    public static let image = PointerStyle()
    public var shape: Shape { get { return .default } set {} }
}

extension Text {
    public func accessibilityHeading(_ level: AccessibilityHeadingLevel) -> Text { return self }
    public func accessibilityTextContentType(_ contentType: AccessibilityTextContentType) -> Text { return self }
    public func textScale(_ scale: Text.Scale, isEnabled: Bool = true) -> Text { return self }
    public func typesettingLanguage(_ language: TypesettingLanguage, isEnabled: Bool = true) -> Text { return self }
    public var advanced: Any { return 0 }
    public var ascent: CGFloat { return 12 }
    public var descent: CGFloat { return 4 }
    public var characterIndices: [Int] { return [] }
    public var disablesSubpixelQuantization: Bool { return false }
    public var baselineOffset: CGFloat { return 0 }
    public init(_ image: Image) { self.init(verbatim: "image") }
    public init(_ date: Date, style: Text.DateStyle) { self.init(verbatim: "\(date)") }
    public init(_ dates: ClosedRange<Date>) { self.init(verbatim: "\(dates)") }
    public init(_ interval: DateInterval) { self.init(verbatim: "\(interval)") }
    public init(timerInterval: ClosedRange<Date>, pauseTime: Date? = nil, countsDown: Bool = true, showsHours: Bool = true) {
        self.init(verbatim: "\(timerInterval)")
    }
}
extension Text.DateStyle: Codable {
    public func encode(to encoder: Encoder) throws {}
    public init(from decoder: Decoder) throws { self = .date }
}

extension TransitionPhase {
    public var isIdentity: Bool { return rawValue == 1 }
    public var value: Double { return Double(rawValue) / 2.0 }
}
extension ScrollTransitionPhase {
    public var value: Double { return 0 }
}
extension ScrollAnchorRole {
    public var initialOffset: CGFloat { return 0 }
}

extension Binding {
    public init<V>(_ base: Binding<V>) where Value == V? {
        self.init(get: { base.wrappedValue }, set: { v in if let v = v { base.wrappedValue = v } })
    }
    public init?(_ base: Binding<Value?>) {
        self.init(get: { base.wrappedValue! }, set: { base.wrappedValue = $0 })
    }
    public init<V: Hashable>(_ base: Binding<V>) where Value == AnyHashable {
        self.init(get: { AnyHashable(base.wrappedValue) }, set: { if let v = $0.base as? V { base.wrappedValue = v } })
    }
}
extension Binding: Sequence where Value: MutableCollection {
    public typealias Element = Binding<Value.Element>
    public typealias Iterator = IndexingIterator<Binding<Value>>
    public typealias Index = Value.Index
    public typealias Indices = Value.Indices
    public typealias SubSequence = Slice<Binding<Value>>
    public var startIndex: Index { return wrappedValue.startIndex }
    public var endIndex: Index { return wrappedValue.endIndex }
    public var indices: Indices { return wrappedValue.indices }
    public func index(after i: Index) -> Index { return wrappedValue.index(after: i) }
    public func formIndex(after i: inout Index) { wrappedValue.formIndex(after: &i) }
    public subscript(position: Index) -> Binding<Value.Element> {
        return Binding<Value.Element>(get: { self.wrappedValue[position] }, set: { self.wrappedValue[position] = $0 })
    }
    public func makeIterator() -> IndexingIterator<Binding<Value>> { return IndexingIterator(_elements: self) }
}
extension Binding: Collection where Value: MutableCollection {
    public subscript(bounds: Range<Index>) -> Slice<Binding<Value>> { return Slice(base: self, bounds: bounds) }
}
extension Binding where Value: Identifiable {
    public var id: Value.ID { return wrappedValue.id }
}

extension EdgeInsets {
    public func rounded(_ rule: FloatingPointRoundingRule = .toNearestOrAwayFromZero, toMultipleOf m: CGFloat) -> EdgeInsets {
        func r(_ v: CGFloat) -> CGFloat { return (v / m).rounded(rule) * m }
        return EdgeInsets(top: r(top), leading: r(leading), bottom: r(bottom), trailing: r(trailing))
    }
    public func approximates(_ other: EdgeInsets, epsilon: CGFloat) -> Bool {
        return abs(top - other.top) <= epsilon && abs(leading - other.leading) <= epsilon
            && abs(bottom - other.bottom) <= epsilon && abs(trailing - other.trailing) <= epsilon
    }
    public var r: EdgeInsets { return rounded(toMultipleOf: 1) }
}

extension ToolbarItemPlacement {
    public static let bottomOrnament = ToolbarItemPlacement(rawValue: 20)
    public static let navigationBarLeading = ToolbarItemPlacement(rawValue: 21)
    public static let navigationBarTrailing = ToolbarItemPlacement(rawValue: 22)
    public static let topBarLeading = ToolbarItemPlacement(rawValue: 23)
    public static let topBarTrailing = ToolbarItemPlacement(rawValue: 24)
    public static func accessoryBar<ID: Hashable>(id: ID) -> ToolbarItemPlacement { return ToolbarItemPlacement(rawValue: 25) }
    public init<ID: Hashable>(id: ID) { self = ToolbarItemPlacement(rawValue: 25) }
}
extension ScrollTransitionConfiguration {
    public static let centered = ScrollTransitionConfiguration()
    public var threshold: Double { return 0 }
    public func interpolated(from: ScrollTransitionConfiguration, to: ScrollTransitionConfiguration, progress: Double) -> ScrollTransitionConfiguration { return self }
    public var visible: ScrollTransitionConfiguration { return self }
    public var inset: ScrollTransitionConfiguration { return self }
}
extension PencilHoverPose {
    public var anchor: UnitPoint { return .center }
    public var location3D: Any { return 0 }
    public static func == (a: PencilHoverPose, b: PencilHoverPose) -> Bool { return a.location == b.location }
}
extension PencilDoubleTapGestureValue {
    public var hoverPose: PencilHoverPose? { return nil }
    public static func == (a: PencilDoubleTapGestureValue, b: PencilDoubleTapGestureValue) -> Bool { return a.hoverLocation == b.hoverLocation }
}
extension Viewpoint3D {
    public var squareAzimuth: SquareAzimuth { return .front }
    public var standard: Viewpoint3D { return Viewpoint3D(x: 0, y: 0, z: 1) }
    public var debugDescription: String { return "Viewpoint3D(\(x), \(y), \(z))" }
    public static func == (a: Viewpoint3D, b: Viewpoint3D) -> Bool { return a.x == b.x && a.y == b.y && a.z == b.z }
}
extension Shader {
    public var function: ShaderFunction { return ShaderFunction(name: name) }
    public var arguments: [Shader.Argument] { return [] }
    public var dithersColor: Bool { return false }
    public init(function: ShaderFunction, arguments: [Shader.Argument]) { self.name = function.name }
    public static func == (a: Shader, b: Shader) -> Bool { return a.name == b.name }
    public enum UsageType: Hashable, Sendable { case fill, stroke, shapeStyle, colorEffect, distortionEffect, layerEffect, colorMatrix }
    public func compile(as type: UsageType) async throws {}
}
extension Animation {
    public func animate<V: VectorArithmetic>(value: V, time: TimeInterval, context: inout AnimationContext<V>) -> V? { return nil }
    public func velocity<V: VectorArithmetic>(value: V, time: TimeInterval, context: AnimationContext<V>) -> V? { return nil }
    public func shouldMerge<V: VectorArithmetic>(previous: Animation, value: V, time: TimeInterval, context: inout AnimationContext<V>) -> Bool { return false }
    public var customMirror: Mirror { return Mirror(self, children: []) }
    public var description: String { return label }
    public var debugDescription: String { return label }
}
extension Color {
    public var linearRed: Float { return Float(r) }
    public var linearGreen: Float { return Float(g) }
    public var linearBlue: Float { return Float(b) }
    public func darkened(by amount: Double) -> Color { return mix(with: .black, by: amount) }
    public func lightened(by amount: Double) -> Color { return mix(with: .white, by: amount) }
    public var color: Color { return self }
}
extension ButtonBorderShape {
    public static let `default` = ButtonBorderShape("default")
}
extension TableColumnCustomization {
    public func resetVisibility() {}
    public func resetOrder() {}
}
extension TabViewCustomization {
    public func resetVisibility() {}
    public func resetSectionOrder() {}
}
extension WritingToolsBehavior {
    public static let disabled = WritingToolsBehavior.none
    public static let `default` = WritingToolsBehavior.automatic
}
extension InterfaceOrientation: CaseIterable {
    public static var allCases: [InterfaceOrientation] { return [.portrait, .landscapeLeft, .landscapeRight, .portraitUpsideDown] }
}
extension SquareAzimuth: CaseIterable {
    public static var allCases: [SquareAzimuth] { return [.front, .back, .left, .right, .top, .bottom] }
    public var orientation: SquareAzimuth { return self }
}
extension TableColumnAlignment {
    public static let numeric = TableColumnAlignment(rawValue: 4)
}
extension BadgeProminence {
    public static let decreased = BadgeProminence(rawValue: 2)
}
extension EditMode {
    public var isEditing: Bool { return self == .active }
}
extension AccessibilityActionKind {
    public static let delete = AccessibilityActionKind(rawValue: 3)
    public static let showMenu = AccessibilityActionKind(rawValue: 4)
}
extension AccessibilityTextContentType {
    public static let sourceCode = AccessibilityTextContentType("sourceCode")
    public static let spreadsheet = AccessibilityTextContentType("spreadsheet")
    public static let wordProcessing = AccessibilityTextContentType("wordProcessing")
}
extension AccessibilityLabeledPairRole: Equatable {
    public static func == (a: AccessibilityLabeledPairRole, b: AccessibilityLabeledPairRole) -> Bool { return a.rawValue == b.rawValue }
}
extension AccessibilityActionCategory: Hashable {
    public func hash(into hasher: inout Hasher) { hasher.combine(value) }
}
extension AccessibilityHeadingLevel {
    public init(_ rawValue: UInt) { self.rawValue = rawValue }
}
extension HorizontalDirection: CaseIterable {
    public static var allCases: [HorizontalDirection] { return [.leading, .trailing] }
}
extension VerticalDirection: CaseIterable {
    public static var allCases: [VerticalDirection] { return [.up, .down] }
}
extension WindowLevel {
    public static let automatic = WindowLevel.normal
}
extension ContainerBackgroundPlacement {
    public static let navigationSplitView = ContainerBackgroundPlacement(rawValue: 4)
    public static let window = ContainerBackgroundPlacement(rawValue: 5)
    public static let tabBar = ContainerBackgroundPlacement(rawValue: 6)
}
extension ToolbarItemPlacement {
    public static let navigationBar = ToolbarItemPlacement(rawValue: 30)
    public static let tabBar = ToolbarItemPlacement(rawValue: 31)
    public static let windowToolbar = ToolbarItemPlacement(rawValue: 32)
}
extension ToolbarPlacement {
    public static let bottomOrnament = ToolbarPlacement(rawValue: 10)
    public static let navigationBar = ToolbarPlacement(rawValue: 11)
    public static let tabBar = ToolbarPlacement(rawValue: 12)
    public static let windowToolbar = ToolbarPlacement(rawValue: 13)
    public static func accessoryBar<ID: Hashable>(id: ID) -> ToolbarPlacement { return ToolbarPlacement(rawValue: 14) }
}
