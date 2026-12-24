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
    public func bold(_ isActive: Bool = true) -> Text { return isActive ? self.bold() : self }
    public func fontDesign(_ design: Font.Design?) -> Text { return self }
    public func fontWidth(_ width: Font.Width?) -> Text { return self }
    public func monospaced(_ isActive: Bool = true) -> Text { return self }
    public func monospacedDigit() -> Text { return self }
    public func baselineOffset(_ offset: CGFloat) -> Text { return self }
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


extension TransitionPhase {
    public var isIdentity: Bool { return self == .identity }
    public var value: Double {
        switch self {
        case .willAppear: return 0
        case .identity: return 1
        case .didDisappear: return 2
        }
    }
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






extension Shader {
    public var function: ShaderFunction { return ShaderFunction(name: name) }
    public var arguments: [Shader.Argument] { return [] }
    public var dithersColor: Bool { return false }
    public init(function: ShaderFunction, arguments: [Shader.Argument]) { self.name = function.name }
    public static func == (a: Shader, b: Shader) -> Bool { return a.name == b.name }
    public struct UsageType: Hashable, Sendable {
        var rawValue: Int
        public init(rawValue: Int = 0) { self.rawValue = rawValue }
        public static let fill = UsageType(rawValue: 0)
        public static let stroke = UsageType(rawValue: 1)
        public static let shapeStyle = UsageType(rawValue: 2)
        public static let colorEffect = UsageType(rawValue: 3)
        public static let distortionEffect = UsageType(rawValue: 4)
        public static let layerEffect = UsageType(rawValue: 5)
        public static let colorMatrix = UsageType(rawValue: 6)
    }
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

extension AccessibilityTextContentType {
    public static let sourceCode = AccessibilityTextContentType("sourceCode")
    public static let spreadsheet = AccessibilityTextContentType("spreadsheet")
    public static let wordProcessing = AccessibilityTextContentType("wordProcessing")
}

extension AccessibilityActionCategory: Hashable {
    public func hash(into hasher: inout Hasher) { hasher.combine(value) }
}

extension HorizontalDirection: CaseIterable {
    public static var allCases: [HorizontalDirection] { return [.leading, .trailing] }
}
extension VerticalDirection: CaseIterable {
    public static var allCases: [VerticalDirection] { return [.up, .down] }
}

extension ContainerBackgroundPlacement {
    public static let navigationSplitView = ContainerBackgroundPlacement(rawValue: 4)
    public static let window = ContainerBackgroundPlacement(rawValue: 5)
    public static let tabBar = ContainerBackgroundPlacement(rawValue: 6)
}


