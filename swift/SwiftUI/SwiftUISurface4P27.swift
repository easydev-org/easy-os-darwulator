// P27.3z+18: remaining Apple-SDK SwiftUI/SwiftUICore initializers, style
// convenience initializers, toolbar/table/tab/window builders and value-type
// members.

// ---- AccessibilityFocusState / AccessibilityRotorEntry ---------------------


extension AccessibilityFocusState.Binding {
    public var projectedValue: AccessibilityFocusState<Value>.Binding { return self }
}
extension AccessibilityRotorEntry {
    public init<L: StringProtocol>(_ label: L, _ id: ID, in namespace: Namespace.ID, textRange: Range<String.Index>? = nil, prepare: @escaping () -> Void = {}) {
        self.id = id; self.handler = prepare
    }
}
extension AccessibilityRotorEntry where ID == Never {
    public init(_ label: Text? = nil, textRange: Range<String.Index>, prepare: @escaping () -> Void = {}) {
        self.id = Never.self as! Never; self.handler = prepare
    }
}

// ---- Animation / transitions ----------------------------------------------

extension Animation {
    public init<A: CustomAnimation>(_ base: A) { self.init(.default, duration: 0.35) }
    public static func easeIn(duration: TimeInterval) -> Animation { return Animation(.easeIn, duration: duration) }
    public static func easeOut(duration: TimeInterval) -> Animation { return Animation(.easeOut, duration: duration) }
    public static func easeInOut(duration: TimeInterval) -> Animation { return Animation(.easeInOut, duration: duration) }
    public static func linear(duration: TimeInterval) -> Animation { return Animation(.linear, duration: duration) }
    public static func spring(duration: TimeInterval = 0.5, bounce: Double = 0.0, blendDuration: Double = 0) -> Animation { return Animation(.spring, duration: duration) }
}
extension AnyTransition {
    public static func modifier<E: ViewModifier>(active: E, identity: E) -> AnyTransition { return AnyTransition(name: "modifier") }
    public static func push(from edge: Edge) -> AnyTransition { return AnyTransition(name: "push(from:\(edge))") }
    public static func scale(scale: CGFloat, anchor: UnitPoint = .center) -> AnyTransition { return AnyTransition(name: "scale") }
}

// ---- AnyLayout / Layout ----------------------------------------------------

extension AnyLayout {
    public static var layoutProperties: LayoutProperties { return LayoutProperties() }
}
extension Layout {
    public func callAsFunction<V: View>(@ViewBuilder _ content: () -> V) -> _LayoutContainer<Self, V> {
        return _LayoutContainer(self, content: content)
    }
}

// ---- Bindable / Binding ----------------------------------------------------

extension Bindable where Value: Identifiable {
    public var id: Value.ID { return wrappedValue.id }
}
extension Bindable {
    public init(projectedValue: Bindable<Value>) { self.wrappedValue = projectedValue.wrappedValue }
}
extension Binding: RandomAccessCollection where Value: MutableCollection, Value: RandomAccessCollection {}
extension Binding: BidirectionalCollection where Value: MutableCollection, Value: BidirectionalCollection {
    public func index(before i: Index) -> Index { return wrappedValue.index(before: i) }
    public func formIndex(before i: inout Index) { wrappedValue.formIndex(before: &i) }
    public var last: Element? { return wrappedValue.last.map { _ in Binding<Value.Element>(get: { self.wrappedValue.last! }, set: { _ in }) } }
    public func last(where predicate: (Element) throws -> Bool) rethrows -> Element? {
        guard let _ = wrappedValue.last else { return nil }
        let b = Binding<Value.Element>(get: { self.wrappedValue.last! }, set: { _ in })
        return try predicate(b) ? b : nil
    }
    public func lastIndex(where predicate: (Value.Element) throws -> Bool) rethrows -> Index? {
        return try wrappedValue.lastIndex(where: predicate)
    }
    public func difference<C: BidirectionalCollection>(from other: C, by areEquivalent: (C.Element, Value.Element) -> Bool) -> CollectionDifference<Self.Element> where C.Element == Value.Element {
        let a = Array(self)
        let b: [Binding<Value.Element>] = other.map { el in Binding<Value.Element>(get: { el }, set: { _ in }) }
        return a.difference(from: b) { x, y in areEquivalent(y.wrappedValue, x.wrappedValue) }
    }
}
// ---- Color / Font / Environment -------------------------------------------

extension Color {
    public init(_ name: String, bundle: Bundle? = nil) { self.init(red: 0, green: 0, blue: 0, opacity: 1) }
    public init(cgColor: CGColor) {
        let c = cgColor.components
        if c.count >= 4 { self.init(red: Double(c[0]), green: Double(c[1]), blue: Double(c[2]), opacity: Double(c[3])) }
        else if c.count >= 2 { self.init(white: Double(c[0]), opacity: Double(c[1])) }
        else { self.init(white: 0, opacity: 1) }
    }
}
extension Color.Resolved {
    public init(from decoder: Decoder) throws { self.init(red: 0, green: 0, blue: 0, opacity: 1) }
    public func encode(to encoder: Encoder) throws {}
}
extension Font {
    public static var allCasesTextStyle: [Font.TextStyle] { return Font.TextStyle.allCases }
    public static func custom(_ name: String, fixedSize: CGFloat) -> Font { return Font(name, size: fixedSize) }
    public static func system(_ style: Font.TextStyle, design: Font.Design = .default) -> Font { return style.font }
}
extension Font.TextStyle {
    public static var allCases: [Font.TextStyle] {
        return [.largeTitle, .title, .title2, .title3, .headline, .body, .callout, .subheadline, .footnote, .caption, .caption2]
    }
}
extension EnvironmentValues {
    public var font: Font? {
        get { return _font }
        set { _font = newValue }
    }
    public var openURL: OpenURLAction {
        get { return OpenURLAction(handler: { [self] s in openURLHandler?(s) ?? true }) }
        set { openURLHandler = { s in _ = newValue.handler(s); return true } }
    }
}

// ---- EdgeInsets / CoordinateSpace / GeometryProxy --------------------------

extension EdgeInsets {
    public var magnitude: Double { return Double(top + leading + bottom + trailing) }
    public mutating func negate() { top = -top; leading = -leading; bottom = -bottom; trailing = -trailing }
}
extension CoordinateSpace {
    public var isGlobal: Bool { if case .global = self { return true }; return false }
    public var isLocal: Bool { if case .local = self { return true }; return false }
}
extension GeometryProxy {
    public func bounds(of coordinateSpace: NamedCoordinateSpace) -> CGRect? { return nil }
    public subscript<T>(anchor: Anchor<T>) -> T { return anchor.box as! T }
}

// ---- ProjectionTransform / ProposedViewSize / OpenURLAction ----------------

extension ProjectionTransform {
    public func concatenating(_ rhs: ProjectionTransform) -> ProjectionTransform {
        var r = ProjectionTransform()
        r.m11 = m11 * rhs.m11 + m12 * rhs.m21 + m13 * rhs.m31
        r.m12 = m11 * rhs.m12 + m12 * rhs.m22 + m13 * rhs.m32
        r.m13 = m11 * rhs.m13 + m12 * rhs.m23 + m13 * rhs.m33
        r.m21 = m21 * rhs.m11 + m22 * rhs.m21 + m23 * rhs.m31
        r.m22 = m21 * rhs.m12 + m22 * rhs.m22 + m23 * rhs.m32
        r.m23 = m21 * rhs.m13 + m22 * rhs.m23 + m23 * rhs.m33
        r.m31 = m31 * rhs.m11 + m32 * rhs.m21 + m33 * rhs.m31
        r.m32 = m31 * rhs.m12 + m32 * rhs.m22 + m33 * rhs.m32
        r.m33 = m31 * rhs.m13 + m32 * rhs.m23 + m33 * rhs.m33
        return r
    }
}
extension ProposedViewSize {
    public init(_ size: CGSize) { self.init(width: size.width, height: size.height) }
}
extension OpenURLAction {
    public func callAsFunction(_ url: URL, completion: @escaping (Bool) -> Void) {
        completion(handler(url.absoluteString))
    }
}

// ---- State / Keyframes -----------------------------------------------------

extension State where Value: ExpressibleByNilLiteral {
    public init() { self.init(wrappedValue: nil) }
}
extension MoveKeyframe {
    public init(_ to: Value) { self.toValue = to; self.initialValue = to }
}
extension CubicKeyframe {
    public init(_ to: Value, duration: TimeInterval, startVelocity: Value? = nil, endVelocity: Value? = nil) {
        self.toValue = to; self.duration = duration
    }
}
extension SpringKeyframe {
    public init(_ to: Value, duration: TimeInterval? = nil, spring: Spring = Spring(), startVelocity: Value? = nil) {
        self.toValue = to; self.duration = duration ?? 0.5
    }
}
extension KeyframeTrack {
    public init(_ keyPath: WritableKeyPath<Root, Value>, @KeyframeTrackContentBuilder<Value> content: () -> Content) {
        self.content = content()
    }
    public init(@KeyframeTrackContentBuilder<Root> content: () -> Content) where Root == Value {
        self.content = content()
    }
}
extension KeyframeTrackContentBuilder {
    public static func buildEither<First: KeyframeTrackContent, Second: KeyframeTrackContent>(second component: Second) -> KeyframeTrackContentBuilder<Value>.Conditional<Value, First, Second> where Value == First.Value, First.Value == Second.Value {
        return Conditional(second: component)
    }
}
extension KeyframesBuilder {
    public static func buildEither<First: KeyframeTrackContent, Second: KeyframeTrackContent>(second component: Second) -> KeyframeTrackContentBuilder<Value>.Conditional<Value, First, Second> where Value == First.Value, First.Value == Second.Value {
        return KeyframeTrackContentBuilder<Value>.Conditional(second: component)
    }
}
extension PhaseAnimator {
    public init(_ phases: some Sequence<Phase>, @ViewBuilder content: @escaping (Phase) -> Content, animation: @escaping (Phase) -> Animation? = { _ in .default }) {
        var arr: [Phase] = []; for p in phases { arr.append(p) }
        self.phases = arr; self.content = content
    }
    public init(_ phases: some Sequence<Phase>, trigger: some Equatable, @ViewBuilder content: @escaping (Phase) -> Content, animation: @escaping (Phase) -> Animation? = { _ in .default }) {
        var arr: [Phase] = []; for p in phases { arr.append(p) }
        self.phases = arr; self.content = content
    }
}

// ---- Layout / GraphicsContext / Alignment ---------------------------------

extension GraphicsContext {
    public func draw(_ line: Text.Layout.Line, options: Text.Layout.DrawingOptions = .init()) {}
}
extension HorizontalAlignment {
    public init(_ id: any AlignmentID.Type) { self.init(id: 0) }
}

// ---- LocalizedStringKey / Text ---------------------------------------------

extension LocalizedStringKey.StringInterpolation {
    public mutating func appendInterpolation<F: FormatStyle>(_ input: F.FormatInput, format: F) where F.FormatInput: Equatable, F.FormatOutput == String {
        key += format.format(input)
    }
    public mutating func appendInterpolation<Subject: ReferenceConvertible>(_ subject: Subject, formatter: Formatter? = nil) {
        key += "\(subject)"
    }
    public mutating func appendInterpolation(timerInterval: ClosedRange<Date>, pauseTime: Date? = nil, countsDown: Bool = true, showsHours: Bool = true) {
        key += "\(timerInterval)"
    }
}
extension LocalizedStringKey.StringInterpolation {
    public mutating func appendInterpolation<F: FormatStyle>(_ input: F.FormatInput, format: F) where F.FormatInput: Equatable, F.FormatOutput == AttributedString {
        key += format.format(input).stringValue
    }
}
extension Text {
    public init<F: FormatStyle>(_ input: F.FormatInput, format: F) where F.FormatInput: Equatable, F.FormatOutput == AttributedString {
        self.init(verbatim: format.format(input).stringValue)
    }
    public init<F: FormatStyle>(_ input: F.FormatInput, format: F) where F.FormatInput: Equatable, F.FormatOutput == String {
        self.init(verbatim: format.format(input))
    }
    public init<Subject: ReferenceConvertible>(_ subject: Subject, formatter: Formatter) {
        self.init(verbatim: "\(subject)")
    }
}

// ---- Geometry values -------------------------------------------------------

extension AngularGradient {
    public init(stops: [Gradient.Stop], center: UnitPoint, startAngle: Angle, endAngle: Angle) {
        self.init(gradient: Gradient(stops: stops), center: center, startAngle: CGFloat(startAngle.radians), endAngle: CGFloat(endAngle.radians))
    }
}
extension RadialGradient {
    public init(stops: [Gradient.Stop], center: UnitPoint, startRadius: CGFloat, endRadius: CGFloat) {
        self.init(gradient: Gradient(stops: stops), center: center, startRadius: startRadius, endRadius: endRadius)
    }
}

// ---- Image -----------------------------------------------------------------

extension Image {
    public init(_ name: String, bundle: Bundle? = nil) { self.init(name) }
    public init(_ name: String, bundle: Bundle? = nil, label: Text) { self.init(name) }
    public init(_ name: String, variableValue: Double?, bundle: Bundle? = nil) { self.init(name) }
    public init(_ name: String, variableValue: Double?, bundle: Bundle? = nil, label: Text) { self.init(name) }
    public init(_ cgImage: CGImage, scale: CGFloat, orientation: Image.Orientation = .up, label: Text) { self.init(cgImage) }
    public init(decorative name: String, bundle: Bundle? = nil) { self.init(decorative: name) }
    public init(decorative name: String, variableValue: Double?, bundle: Bundle? = nil) { self.init(decorative: name) }
    public init(decorative cgImage: CGImage, scale: CGFloat, orientation: Image.Orientation = .up) { self.init(decorative: cgImage) }
    public init(systemName: String, variableValue: Double?) { self.init(systemName: systemName) }
    public init(size: CGSize, label: Text? = nil, opaque: Bool = false, colorMode: ColorRenderingMode = .nonLinear, renderer: @escaping (inout GraphicsContext) -> Void) {
        let w = max(1, Int(size.width.rounded(.toNearestOrAwayFromZero))), h = max(1, Int(size.height.rounded(.toNearestOrAwayFromZero)))
        let cg = CGContext(width: w, height: h)
        var g = GraphicsContext(ctx: cg)
        renderer(&g)
        self.init(CGImage(width: w, height: h, rgba: cg._rasterBuffer(), label: "rendered"))
    }
    public static var allCasesOrientation: [Image.Orientation] { return Image.Orientation.allCases }
}
extension Image.Orientation {
    public static var allCases: [Image.Orientation] {
        return [.up, .upMirrored, .down, .downMirrored, .left, .leftMirrored, .right, .rightMirrored]
    }
    public var rawValue: UInt8 {
        switch self {
        case .up: return 0
        case .upMirrored: return 1
        case .down: return 2
        case .downMirrored: return 3
        case .left: return 4
        case .leftMirrored: return 5
        case .right: return 6
        case .rightMirrored: return 7
        }
    }
}

// ---- Directions / edges / enums --------------------------------------------

extension AccessibilityHeadingLevel {
    public var rawValue: UInt {
        switch self {
        case .unspecified: return 0
        case .h1: return 1
        case .h2: return 2
        case .h3: return 3
        case .h4: return 4
        case .h5: return 5
        case .h6: return 6
        }
    }
}
extension HorizontalDirection: Codable {
    public init(from decoder: Decoder) throws { self = .leading }
    public func encode(to encoder: Encoder) throws {}
    public var rawValue: Int8 { return self == .leading ? 0 : 1 }
}
extension VerticalDirection: Codable {
    public init(from decoder: Decoder) throws { self = .up }
    public func encode(to encoder: Encoder) throws {}
    public var rawValue: Int8 { return self == .up ? 0 : 1 }
}
extension HorizontalEdge {
    public var rawValue: Int8 { return self == .leading ? 0 : 1 }
}
extension VerticalEdge {
    public var rawValue: Int8 { return self == .top ? 0 : 1 }
}
extension HorizontalDirection.Set {
    public typealias Element = HorizontalDirection.Set
    public typealias ArrayLiteralElement = HorizontalDirection.Set.Element
}
extension VerticalDirection.Set {
    public typealias Element = VerticalDirection.Set
    public typealias ArrayLiteralElement = VerticalDirection.Set.Element
}
extension AccessibilityTraits {
    public typealias Element = AccessibilityTraits
    public typealias ArrayLiteralElement = AccessibilityTraits
}
extension GestureMask {
    public typealias Element = GestureMask
    public typealias ArrayLiteralElement = GestureMask
}
extension FrameResizeDirection {
    public static var allCases: [FrameResizeDirection] { return [.inward, .outward] }
    public var rawValue: Int8 { return self == .inward ? 0 : 1 }
}
extension FrameResizePosition {
    public static var allCases: [FrameResizePosition] { return [.top, .leading, .bottom, .trailing, .topLeading, .topTrailing, .bottomLeading, .bottomTrailing] }
    public var rawValue: Int8 {
        switch self {
        case .top: return 1; case .leading: return 4; case .bottom: return 6; case .trailing: return 5
        case .topLeading: return 2; case .topTrailing: return 3; case .bottomLeading: return 7; case .bottomTrailing: return 8
        }
    }
}
extension Text.DateStyle {
    public func encode(to encoder: Encoder) throws {}
}
extension Text.Layout.Line {
    // DrawingOptions default initializer exists.
}

// ---- Timeline schedules ----------------------------------------------------

extension EveryMinuteTimelineSchedule.Entries {
    public typealias Element = Date
}
extension PeriodicTimelineSchedule.Entries {
    public typealias Element = Date
}
extension AnimationTimelineSchedule.Entries {
    public typealias Element = Date
}
extension TimelineSchedule where Self == AnimationTimelineSchedule {
    public static var animation: AnimationTimelineSchedule { return AnimationTimelineSchedule() }
}
extension AnimationTimelineSchedule {
    public static var animation: AnimationTimelineSchedule { return AnimationTimelineSchedule() }
}
extension TimelineView.Context.Cadence {
    public func hash(into hasher: inout Hasher) {
        switch self { case .live: hasher.combine(0); case .seconds: hasher.combine(1); case .minutes: hasher.combine(2) }
    }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension SpatialEventCollection.Event.InputDevicePose {
    public static func == (a: SpatialEventCollection.Event.InputDevicePose, b: SpatialEventCollection.Event.InputDevicePose) -> Bool {
        return a.altitude == b.altitude && a.azimuth == b.azimuth
    }
    public func hash(into hasher: inout Hasher) { hasher.combine(altitude.radians); hasher.combine(azimuth.radians) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension SpatialEventCollection {
    public func contains(_ element: Event) -> Bool { return elements.contains { $0.id == element.id } }
    public func elementsEqual<OtherSequence: Sequence>(_ other: OtherSequence) -> Bool where OtherSequence.Element == Event {
        var it = other.makeIterator()
        for e in elements { guard let o = it.next(), o.id == e.id else { return false } }
        return it.next() == nil
    }
    public func firstIndex(of element: Event) -> Index? { return elements.firstIndex { $0.id == element.id }.map { Index(raw: $0) } }
    public func index(of element: Event) -> Index? { return firstIndex(of: element) }
    public func firstRange<C: Collection>(of other: C) -> Range<Index>? where C.Element == Event {
        let pat = Array(other)
        if pat.isEmpty { return Index(raw: 0)..<Index(raw: 0) }
        if pat.count > elements.count { return nil }
        var i = 0
        while i + pat.count <= elements.count {
            var ok = true
            var j = 0
            while j < pat.count {
                if elements[i + j].id != pat[j].id { ok = false; break }
                j += 1
            }
            if ok { return Index(raw: i)..<Index(raw: i + pat.count) }
            i += 1
        }
        return nil
    }
    public func ranges<C: Collection>(of other: C) -> [Range<Index>] where C.Element == Event {
        let pat = Array(other)
        var out: [Range<Index>] = []
        if pat.isEmpty { return out }
        var i = 0
        while i + pat.count <= elements.count {
            var ok = true
            var j = 0
            while j < pat.count {
                if elements[i + j].id != pat[j].id { ok = false; break }
                j += 1
            }
            if ok {
                out.append(Index(raw: i)..<Index(raw: i + pat.count))
                i += pat.count
            } else {
                i += 1
            }
        }
        return out
    }
    public func indices(of element: Event) -> RangeSet<Index> {
        var rs = RangeSet<Index>()
        for (i, e) in elements.enumerated() where e.id == element.id {
            rs.insert(contentsOf: Index(raw: i)..<Index(raw: i + 1))
        }
        return rs
    }
    public func split(separator: Event, maxSplits: Int = Int.max, omittingEmptySubsequences: Bool = true) -> [Self.SubSequence] {
        var out: [Self.SubSequence] = []
        var start = 0
        var splits = 0
        var i = 0
        while i < elements.count && splits < maxSplits {
            if elements[i].id == separator.id {
                if !(omittingEmptySubsequences && i == start) {
                    out.append(self[Index(raw: start)..<Index(raw: i)])
                }
                start = i + 1
                splits += 1
            }
            i += 1
        }
        if !(omittingEmptySubsequences && start == elements.count) {
            out.append(self[Index(raw: start)..<Index(raw: elements.count)])
        }
        return out
    }
    public func starts<PossiblePrefix: Sequence>(with possiblePrefix: PossiblePrefix) -> Bool where PossiblePrefix.Element == Event {
        let pat = Array(possiblePrefix)
        if pat.count > elements.count { return false }
        var i = 0
        while i < pat.count {
            if elements[i].id != pat[i].id { return false }
            i += 1
        }
        return true
    }
    public func trimmingPrefix<Prefix: Sequence>(_ prefix: Prefix) -> Self.SubSequence where Prefix.Element == Event {
        let pat = Array(prefix)
        var n = 0
        while n < pat.count && n < elements.count && elements[n].id == pat[n].id { n += 1 }
        return self[Index(raw: n)..<endIndex]
    }
}
extension SpatialEventCollection.Event: Identifiable {}
extension SpatialEventCollection {
    public subscript(index: SpatialEventCollection.Event.ID) -> SpatialEventCollection.Event? {
        return elements.first { $0.id == index }
    }
}
extension IndexedIdentifierCollection {
    public func difference<C: BidirectionalCollection>(from other: C, by areEquivalent: (C.Element, Element) -> Bool) -> CollectionDifference<Element> where C.Element == Element {
        return Array(self).difference(from: Array(other), by: areEquivalent)
    }
}
extension Binding where Value: MutableCollection {
    // Collection difference support (see Bidirectional conformance above).
}

extension SystemFormatStyle.DateReference: DiscreteFormatStyle {}
extension SystemFormatStyle.DateOffset: DiscreteFormatStyle {}
extension SystemFormatStyle.Stopwatch: DiscreteFormatStyle {}
extension SystemFormatStyle.Timer: DiscreteFormatStyle {}

// ---- SystemFormatStyle inputs ---------------------------------------------

extension SystemFormatStyle.DateOffset {
    public func input(after referenceDate: Date) -> Date? { return referenceDate.addingTimeInterval(60) }
    public func input(before referenceDate: Date) -> Date? { return referenceDate.addingTimeInterval(-60) }
}
extension SystemFormatStyle.Stopwatch {
    public func input(after input: FormatInput) -> FormatInput? { return input.addingTimeInterval(1) }
    public func input(before input: FormatInput) -> FormatInput? { return input.addingTimeInterval(-1) }
}
extension SystemFormatStyle.Timer {
    public func input(after input: FormatInput) -> FormatInput? { return input.addingTimeInterval(1) }
    public func input(before input: FormatInput) -> FormatInput? { return input.addingTimeInterval(-1) }
}

// ---- Controls: Button / Toggle / Picker / Slider / Stepper / TextField etc.

extension Button where Label == PrimitiveButtonStyleConfiguration.Label {
    public init(_ configuration: PrimitiveButtonStyleConfiguration) {
        self.role = configuration.role; self.action = configuration.action
        self.label = configuration.label
    }
}
extension Button where Label == SwiftUI.Label<Text, Image> {
    public init(_ titleKey: LocalizedStringKey, image: ImageResource, action: @escaping () -> Void) {
        self.role = nil; self.action = action; self.label = SwiftUI.Label(title: { Text(titleKey) }, icon: { Image(image.name) })
    }
    public init(_ titleKey: LocalizedStringKey, image: ImageResource, role: ButtonRole?, action: @escaping () -> Void) {
        self.role = role; self.action = action; self.label = SwiftUI.Label(title: { Text(titleKey) }, icon: { Image(image.name) })
    }
    public init(_ titleKey: LocalizedStringKey, systemImage: String, action: @escaping () -> Void) {
        self.role = nil; self.action = action; self.label = SwiftUI.Label(title: { Text(titleKey) }, icon: { Image(systemName: systemImage) })
    }
    public init(_ titleKey: LocalizedStringKey, systemImage: String, role: ButtonRole?, action: @escaping () -> Void) {
        self.role = role; self.action = action; self.label = SwiftUI.Label(title: { Text(titleKey) }, icon: { Image(systemName: systemImage) })
    }
}
extension Toggle where Label == ToggleStyleConfiguration.Label {
    public init(_ configuration: ToggleStyleConfiguration) {
        self.init(isOn: Binding.constant(configuration.isOn), label: { configuration.label })
    }
}
extension Toggle {
    public init<C: RandomAccessCollection>(sources: C, isOn: KeyPath<C.Element, Binding<Bool>>, @ViewBuilder label: () -> Label) {
        self.init(isOn: Binding.constant(false), label: label)
    }
}
extension Toggle where Label == Text {
    public init(_ titleKey: LocalizedStringKey, isOn: Binding<Bool>) {
        self.init(isOn: isOn, label: { Text(titleKey) })
    }
    public init<S: StringProtocol>(_ title: S, isOn: Binding<Bool>) {
        self.init(isOn: isOn, label: { Text(title) })
    }
    public init<C: RandomAccessCollection>(_ titleKey: LocalizedStringKey, sources: C, isOn: KeyPath<C.Element, Binding<Bool>>) {
        self.init(isOn: Binding.constant(false), label: { Text(titleKey) })
    }
    public init<S: StringProtocol, C: RandomAccessCollection>(_ title: S, sources: C, isOn: KeyPath<C.Element, Binding<Bool>>) {
        self.init(isOn: Binding.constant(false), label: { Text(title) })
    }
}
extension Toggle where Label == SwiftUI.Label<Text, Image> {
    public init(_ titleKey: LocalizedStringKey, systemImage: String, isOn: Binding<Bool>) {
        self.init(isOn: isOn, label: { SwiftUI.Label(title: { Text(titleKey) }, icon: { Image(systemName: systemImage) }) })
    }
    public init<S: StringProtocol>(_ title: S, systemImage: String, isOn: Binding<Bool>) {
        self.init(isOn: isOn, label: { SwiftUI.Label(title: { Text(title) }, icon: { Image(systemName: systemImage) }) })
    }
    public init<C: RandomAccessCollection>(_ titleKey: LocalizedStringKey, systemImage: String, sources: C, isOn: KeyPath<C.Element, Binding<Bool>>) {
        self.init(isOn: Binding.constant(false), label: { SwiftUI.Label(title: { Text(titleKey) }, icon: { Image(systemName: systemImage) }) })
    }
    public init<S: StringProtocol, C: RandomAccessCollection>(_ title: S, systemImage: String, sources: C, isOn: KeyPath<C.Element, Binding<Bool>>) {
        self.init(isOn: Binding.constant(false), label: { SwiftUI.Label(title: { Text(title) }, icon: { Image(systemName: systemImage) }) })
    }
    public init(_ titleKey: LocalizedStringKey, image: ImageResource, isOn: Binding<Bool>) {
        self.init(isOn: isOn, label: { SwiftUI.Label(title: { Text(titleKey) }, icon: { Image(image.name) }) })
    }
    public init<S: StringProtocol>(_ title: S, image: ImageResource, isOn: Binding<Bool>) {
        self.init(isOn: isOn, label: { SwiftUI.Label(title: { Text(title) }, icon: { Image(image.name) }) })
    }
    public init<C: RandomAccessCollection>(_ titleKey: LocalizedStringKey, image: ImageResource, sources: C, isOn: KeyPath<C.Element, Binding<Bool>>) {
        self.init(isOn: Binding.constant(false), label: { SwiftUI.Label(title: { Text(titleKey) }, icon: { Image(image.name) }) })
    }
    public init<S: StringProtocol, C: RandomAccessCollection>(_ title: S, image: ImageResource, sources: C, isOn: KeyPath<C.Element, Binding<Bool>>) {
        self.init(isOn: Binding.constant(false), label: { SwiftUI.Label(title: { Text(title) }, icon: { Image(image.name) }) })
    }
}

// ---- Picker ----------------------------------------------------------------

extension Picker {
    public init<C: RandomAccessCollection>(sources: C, selection: KeyPath<C.Element, Binding<SelectionValue>>, @ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        self.init(selection: sources[sources.startIndex][keyPath: selection], label: label, content: content)
    }
    public init(selection: Binding<SelectionValue>, @ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        self.init(selection: selection, label: label, content: content)
    }
    public init(selection: Binding<SelectionValue>, @ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label, @ViewBuilder currentValueLabel: () -> some View) {
        self.init(selection: selection, label: label, content: content)
    }
    public init<C: RandomAccessCollection>(sources: C, selection: KeyPath<C.Element, Binding<SelectionValue>>, @ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label, @ViewBuilder currentValueLabel: () -> some View) {
        self.init(selection: sources[sources.startIndex][keyPath: selection], label: label, content: content)
    }
    public init(selection: Binding<SelectionValue>, label: Label, @ViewBuilder content: () -> Content) {
        self.init(selection: selection, label: { label }, content: content)
    }
}
extension Picker where Label == Text {
    public init<C: RandomAccessCollection>(_ titleKey: LocalizedStringKey, sources: C, selection: KeyPath<C.Element, Binding<SelectionValue>>, @ViewBuilder content: () -> Content) {
        self.init(selection: sources[sources.startIndex][keyPath: selection], label: { Text(titleKey) }, content: content)
    }
    public init<S: StringProtocol>(_ title: S, selection: Binding<SelectionValue>, @ViewBuilder content: () -> Content) {
        self.init(selection: selection, label: { Text(title) }, content: content)
    }
    public init<S: StringProtocol, C: RandomAccessCollection>(_ title: S, sources: C, selection: KeyPath<C.Element, Binding<SelectionValue>>, @ViewBuilder content: () -> Content) {
        self.init(selection: sources[sources.startIndex][keyPath: selection], label: { Text(title) }, content: content)
    }
    public init(_ titleKey: LocalizedStringKey, selection: Binding<SelectionValue>, @ViewBuilder content: () -> Content, @ViewBuilder currentValueLabel: () -> some View) {
        self.init(selection: selection, label: { Text(titleKey) }, content: content)
    }
    public init<S: StringProtocol>(_ title: S, selection: Binding<SelectionValue>, @ViewBuilder content: () -> Content, @ViewBuilder currentValueLabel: () -> some View) {
        self.init(selection: selection, label: { Text(title) }, content: content)
    }
    public init<C: RandomAccessCollection>(_ titleKey: LocalizedStringKey, sources: C, selection: KeyPath<C.Element, Binding<SelectionValue>>, @ViewBuilder content: () -> Content, @ViewBuilder currentValueLabel: () -> some View) {
        self.init(selection: sources[sources.startIndex][keyPath: selection], label: { Text(titleKey) }, content: content)
    }
    public init<S: StringProtocol, C: RandomAccessCollection>(_ title: S, sources: C, selection: KeyPath<C.Element, Binding<SelectionValue>>, @ViewBuilder content: () -> Content, @ViewBuilder currentValueLabel: () -> some View) {
        self.init(selection: sources[sources.startIndex][keyPath: selection], label: { Text(title) }, content: content)
    }
}
extension Picker where Label == SwiftUI.Label<Text, Image> {
    public init(_ titleKey: LocalizedStringKey, systemImage: String, selection: Binding<SelectionValue>, @ViewBuilder content: () -> Content) {
        self.init(selection: selection, label: { SwiftUI.Label(title: { Text(titleKey) }, icon: { Image(systemName: systemImage) }) }, content: content)
    }
    public init<S: StringProtocol>(_ title: S, systemImage: String, selection: Binding<SelectionValue>, @ViewBuilder content: () -> Content) {
        self.init(selection: selection, label: { SwiftUI.Label(title: { Text(title) }, icon: { Image(systemName: systemImage) }) }, content: content)
    }
    public init<C: RandomAccessCollection>(_ titleKey: LocalizedStringKey, systemImage: String, sources: C, selection: KeyPath<C.Element, Binding<SelectionValue>>, @ViewBuilder content: () -> Content) where C.Element == Binding<SelectionValue> {
        self.init(selection: sources[sources.startIndex][keyPath: selection], label: { SwiftUI.Label(title: { Text(titleKey) }, icon: { Image(systemName: systemImage) }) }, content: content)
    }
    public init<S: StringProtocol, C: RandomAccessCollection>(_ title: S, systemImage: String, sources: C, selection: KeyPath<C.Element, Binding<SelectionValue>>, @ViewBuilder content: () -> Content) where C.Element == Binding<SelectionValue> {
        self.init(selection: sources[sources.startIndex][keyPath: selection], label: { SwiftUI.Label(title: { Text(title) }, icon: { Image(systemName: systemImage) }) }, content: content)
    }
    public init(_ titleKey: LocalizedStringKey, systemImage: String, selection: Binding<SelectionValue>, @ViewBuilder content: () -> Content, @ViewBuilder currentValueLabel: () -> some View) {
        self.init(selection: selection, label: { SwiftUI.Label(title: { Text(titleKey) }, icon: { Image(systemName: systemImage) }) }, content: content)
    }
    public init<S: StringProtocol>(_ title: S, systemImage: String, selection: Binding<SelectionValue>, @ViewBuilder content: () -> Content, @ViewBuilder currentValueLabel: () -> some View) {
        self.init(selection: selection, label: { SwiftUI.Label(title: { Text(title) }, icon: { Image(systemName: systemImage) }) }, content: content)
    }
    public init<C: RandomAccessCollection>(_ titleKey: LocalizedStringKey, systemImage: String, sources: C, selection: KeyPath<C.Element, Binding<SelectionValue>>, @ViewBuilder content: () -> Content, @ViewBuilder currentValueLabel: () -> some View) {
        self.init(selection: sources[sources.startIndex][keyPath: selection], label: { SwiftUI.Label(title: { Text(titleKey) }, icon: { Image(systemName: systemImage) }) }, content: content)
    }
    public init<S: StringProtocol, C: RandomAccessCollection>(_ title: S, systemImage: String, sources: C, selection: KeyPath<C.Element, Binding<SelectionValue>>, @ViewBuilder content: () -> Content, @ViewBuilder currentValueLabel: () -> some View) {
        self.init(selection: sources[sources.startIndex][keyPath: selection], label: { SwiftUI.Label(title: { Text(title) }, icon: { Image(systemName: systemImage) }) }, content: content)
    }
    public init(_ titleKey: LocalizedStringKey, image: ImageResource, selection: Binding<SelectionValue>, @ViewBuilder content: () -> Content) {
        self.init(selection: selection, label: { SwiftUI.Label(title: { Text(titleKey) }, icon: { Image(image.name) }) }, content: content)
    }
    public init<S: StringProtocol>(_ title: S, image: ImageResource, selection: Binding<SelectionValue>, @ViewBuilder content: () -> Content) {
        self.init(selection: selection, label: { SwiftUI.Label(title: { Text(title) }, icon: { Image(image.name) }) }, content: content)
    }
    public init<C: RandomAccessCollection>(_ titleKey: LocalizedStringKey, image: ImageResource, sources: C, selection: KeyPath<C.Element, Binding<SelectionValue>>, @ViewBuilder content: () -> Content) where C.Element == Binding<SelectionValue> {
        self.init(selection: sources[sources.startIndex][keyPath: selection], label: { SwiftUI.Label(title: { Text(titleKey) }, icon: { Image(image.name) }) }, content: content)
    }
    public init<S: StringProtocol, C: RandomAccessCollection>(_ title: S, image: ImageResource, sources: C, selection: KeyPath<C.Element, Binding<SelectionValue>>, @ViewBuilder content: () -> Content) where C.Element == Binding<SelectionValue> {
        self.init(selection: sources[sources.startIndex][keyPath: selection], label: { SwiftUI.Label(title: { Text(title) }, icon: { Image(image.name) }) }, content: content)
    }
    public init(_ titleKey: LocalizedStringKey, image: ImageResource, selection: Binding<SelectionValue>, @ViewBuilder content: () -> Content, @ViewBuilder currentValueLabel: () -> some View) {
        self.init(selection: selection, label: { SwiftUI.Label(title: { Text(titleKey) }, icon: { Image(image.name) }) }, content: content)
    }
    public init<S: StringProtocol>(_ title: S, image: ImageResource, selection: Binding<SelectionValue>, @ViewBuilder content: () -> Content, @ViewBuilder currentValueLabel: () -> some View) {
        self.init(selection: selection, label: { SwiftUI.Label(title: { Text(title) }, icon: { Image(image.name) }) }, content: content)
    }
    public init<C: RandomAccessCollection>(_ titleKey: LocalizedStringKey, image: ImageResource, sources: C, selection: KeyPath<C.Element, Binding<SelectionValue>>, @ViewBuilder content: () -> Content, @ViewBuilder currentValueLabel: () -> some View) where C.Element == Binding<SelectionValue> {
        self.init(selection: sources[sources.startIndex][keyPath: selection], label: { SwiftUI.Label(title: { Text(titleKey) }, icon: { Image(image.name) }) }, content: content)
    }
    public init<S: StringProtocol, C: RandomAccessCollection>(_ title: S, image: ImageResource, sources: C, selection: KeyPath<C.Element, Binding<SelectionValue>>, @ViewBuilder content: () -> Content, @ViewBuilder currentValueLabel: () -> some View) where C.Element == Binding<SelectionValue> {
        self.init(selection: sources[sources.startIndex][keyPath: selection], label: { SwiftUI.Label(title: { Text(title) }, icon: { Image(image.name) }) }, content: content)
    }
}

// ---- Slider ----------------------------------------------------------------

extension Slider {
    public init<V: BinaryFloatingPoint>(value: Binding<V>, in bounds: ClosedRange<V> = 0...1, @ViewBuilder label: () -> Label, @ViewBuilder minimumValueLabel: () -> ValueLabel, @ViewBuilder maximumValueLabel: () -> ValueLabel, onEditingChanged: @escaping (Bool) -> Void = { _ in }) where V.Stride: BinaryFloatingPoint {
        self.init(value: Binding(get: { Double(value.wrappedValue) }, set: { value.wrappedValue = V($0) }), in: Double(bounds.lowerBound)...Double(bounds.upperBound), step: nil, label: label, minimumValueLabel: minimumValueLabel, maximumValueLabel: maximumValueLabel)
    }
    public init<V: BinaryFloatingPoint>(value: Binding<V>, in bounds: ClosedRange<V>, step: V.Stride = 1, @ViewBuilder label: () -> Label, @ViewBuilder minimumValueLabel: () -> ValueLabel, @ViewBuilder maximumValueLabel: () -> ValueLabel, onEditingChanged: @escaping (Bool) -> Void = { _ in }) where V.Stride: BinaryFloatingPoint {
        self.init(value: Binding(get: { Double(value.wrappedValue) }, set: { value.wrappedValue = V($0) }), in: Double(bounds.lowerBound)...Double(bounds.upperBound), step: Double(step), label: label, minimumValueLabel: minimumValueLabel, maximumValueLabel: maximumValueLabel)
    }
    public init<V: BinaryFloatingPoint>(value: Binding<V>, in bounds: ClosedRange<V> = 0...1, onEditingChanged: @escaping (Bool) -> Void = { _ in }, minimumValueLabel: ValueLabel, maximumValueLabel: ValueLabel, @ViewBuilder label: () -> Label) where V.Stride: BinaryFloatingPoint {
        self.init(value: Binding(get: { Double(value.wrappedValue) }, set: { value.wrappedValue = V($0) }), in: Double(bounds.lowerBound)...Double(bounds.upperBound), step: nil, label: label, minimumValueLabel: { minimumValueLabel }, maximumValueLabel: { maximumValueLabel })
    }
    public init<V: BinaryFloatingPoint>(value: Binding<V>, in bounds: ClosedRange<V>, step: V.Stride = 1, onEditingChanged: @escaping (Bool) -> Void = { _ in }, minimumValueLabel: ValueLabel, maximumValueLabel: ValueLabel, @ViewBuilder label: () -> Label) where V.Stride: BinaryFloatingPoint {
        self.init(value: Binding(get: { Double(value.wrappedValue) }, set: { value.wrappedValue = V($0) }), in: Double(bounds.lowerBound)...Double(bounds.upperBound), step: Double(step), label: label, minimumValueLabel: { minimumValueLabel }, maximumValueLabel: { maximumValueLabel })
    }
}
extension Slider where ValueLabel == EmptyView {
    public init<V: BinaryFloatingPoint>(value: Binding<V>, in bounds: ClosedRange<V> = 0...1, @ViewBuilder label: () -> Label, onEditingChanged: @escaping (Bool) -> Void = { _ in }) where V.Stride: BinaryFloatingPoint {
        self.init(value: Binding(get: { Double(value.wrappedValue) }, set: { value.wrappedValue = V($0) }), in: Double(bounds.lowerBound)...Double(bounds.upperBound), step: nil, label: label, minimumValueLabel: { EmptyView() as! ValueLabel }, maximumValueLabel: { EmptyView() as! ValueLabel })
    }
    public init<V: BinaryFloatingPoint>(value: Binding<V>, in bounds: ClosedRange<V>, step: V.Stride = 1, @ViewBuilder label: () -> Label, onEditingChanged: @escaping (Bool) -> Void = { _ in }) where V.Stride: BinaryFloatingPoint {
        self.init(value: Binding(get: { Double(value.wrappedValue) }, set: { value.wrappedValue = V($0) }), in: Double(bounds.lowerBound)...Double(bounds.upperBound), step: Double(step), label: label, minimumValueLabel: { EmptyView() as! ValueLabel }, maximumValueLabel: { EmptyView() as! ValueLabel })
    }
    public init<V: BinaryFloatingPoint>(value: Binding<V>, in bounds: ClosedRange<V> = 0...1, onEditingChanged: @escaping (Bool) -> Void = { _ in }, @ViewBuilder label: () -> Label) where V.Stride: BinaryFloatingPoint {
        self.init(value: Binding(get: { Double(value.wrappedValue) }, set: { value.wrappedValue = V($0) }), in: Double(bounds.lowerBound)...Double(bounds.upperBound), step: nil, label: label, minimumValueLabel: { EmptyView() as! ValueLabel }, maximumValueLabel: { EmptyView() as! ValueLabel })
    }
    public init<V: BinaryFloatingPoint>(value: Binding<V>, in bounds: ClosedRange<V>, step: V.Stride = 1, onEditingChanged: @escaping (Bool) -> Void = { _ in }, @ViewBuilder label: () -> Label) where V.Stride: BinaryFloatingPoint {
        self.init(value: Binding(get: { Double(value.wrappedValue) }, set: { value.wrappedValue = V($0) }), in: Double(bounds.lowerBound)...Double(bounds.upperBound), step: Double(step), label: label, minimumValueLabel: { EmptyView() as! ValueLabel }, maximumValueLabel: { EmptyView() as! ValueLabel })
    }
}
extension Slider where Label == EmptyView, ValueLabel == EmptyView {
    public init<V: BinaryFloatingPoint>(value: Binding<V>, in bounds: ClosedRange<V>, step: V.Stride = 1, onEditingChanged: @escaping (Bool) -> Void = { _ in }) where V.Stride: BinaryFloatingPoint {
        self.init(value: Binding(get: { Double(value.wrappedValue) }, set: { value.wrappedValue = V($0) }), in: Double(bounds.lowerBound)...Double(bounds.upperBound), step: Double(step))
    }
}

// ---- Stepper ---------------------------------------------------------------

extension Stepper where Label == Text {
    public init(_ titleKey: LocalizedStringKey, onIncrement: (() -> Void)?, onDecrement: (() -> Void)?, onEditingChanged: @escaping (Bool) -> Void = { _ in }) {
        self.init(value: Binding.constant(0), label: { Text(titleKey) })
    }
    public init(label: (() -> Text)? = nil, onIncrement: (() -> Void)?, onDecrement: (() -> Void)?, onEditingChanged: @escaping (Bool) -> Void = { _ in }) {
        self.init(value: Binding.constant(0), label: { Text("") })
    }
    public init(onIncrement: (() -> Void)?, onDecrement: (() -> Void)?, onEditingChanged: @escaping (Bool) -> Void = { _ in }, @ViewBuilder label: () -> Label) {
        self.init(value: Binding.constant(0), label: label)
    }
    public init<V: Strideable>(_ titleKey: LocalizedStringKey, value: Binding<V>, in bounds: ClosedRange<V>, step: V.Stride = 1, onEditingChanged: @escaping (Bool) -> Void = { _ in }) {
        self.init(value: Binding.constant(0), label: { Text(titleKey) })
    }
    public init<V: Strideable>(value: Binding<V>, in bounds: ClosedRange<V>, label: () -> Label, onEditingChanged: @escaping (Bool) -> Void = { _ in }) {
        self.init(value: Binding.constant(0), label: label)
    }
    public init<V: Strideable>(value: Binding<V>, in bounds: ClosedRange<V>, step: V.Stride = 1, onEditingChanged: @escaping (Bool) -> Void = { _ in }, @ViewBuilder label: () -> Label) {
        self.init(value: Binding.constant(0), label: label)
    }
    public init<V: Strideable>(value: Binding<V>, step: V.Stride = 1, @ViewBuilder label: () -> Label, onEditingChanged: @escaping (Bool) -> Void = { _ in }) {
        self.init(value: Binding.constant(0), label: label)
    }
    public init<V: Strideable>(value: Binding<V>, step: V.Stride = 1, onEditingChanged: @escaping (Bool) -> Void = { _ in }, @ViewBuilder label: () -> Label) {
        self.init(value: Binding.constant(0), label: label)
    }
}
extension Stepper where Label == Text {
    public init<F: ParseableFormatStyle>(_ titleKey: LocalizedStringKey, value: Binding<F.FormatInput>, in bounds: ClosedRange<F.FormatInput>, step: F.FormatInput.Stride = 1, format: F, onEditingChanged: @escaping (Bool) -> Void = { _ in }) where F.FormatInput: BinaryFloatingPoint, F.FormatOutput == String {
        self.init(value: Binding.constant(0), label: { Text(titleKey) })
    }
    public init<F: ParseableFormatStyle>(_ titleKey: LocalizedStringKey, value: Binding<F.FormatInput>, step: F.FormatInput.Stride = 1, format: F, onEditingChanged: @escaping (Bool) -> Void = { _ in }) where F.FormatInput: BinaryFloatingPoint, F.FormatOutput == String {
        self.init(value: Binding.constant(0), label: { Text(titleKey) })
    }
}
extension Stepper {
    public init<F: ParseableFormatStyle>(value: Binding<F.FormatInput>, in bounds: ClosedRange<F.FormatInput>, step: F.FormatInput.Stride = 1, format: F, @ViewBuilder label: () -> Label, onEditingChanged: @escaping (Bool) -> Void = { _ in }) where F.FormatInput: BinaryFloatingPoint, F.FormatOutput == String {
        self.init(value: Binding.constant(0), label: label)
    }
    public init<F: ParseableFormatStyle>(value: Binding<F.FormatInput>, step: F.FormatInput.Stride = 1, format: F, @ViewBuilder label: () -> Label, onEditingChanged: @escaping (Bool) -> Void = { _ in }) where F.FormatInput: BinaryFloatingPoint, F.FormatOutput == String {
        self.init(value: Binding.constant(0), label: label)
    }
}
// ---- TextField / SecureField ----------------------------------------------

extension TextField {
    public init(text: Binding<String>, prompt: Text? = nil, @ViewBuilder label: () -> Label) {
        self.init(label: label, text: text, prompt: prompt)
    }
    public init(text: Binding<String>, prompt: Text? = nil, axis: Axis, @ViewBuilder label: () -> Label) {
        self.init(label: label, text: text, prompt: prompt)
    }
    public init<F: ParseableFormatStyle>(value: Binding<F.FormatInput?>, format: F, prompt: Text? = nil, @ViewBuilder label: () -> Label) where F.FormatOutput == String {
        self.init(label: label, text: Binding.constant(""), prompt: prompt)
    }
    public init<V>(value: Binding<V>, formatter: Formatter, prompt: Text? = nil, @ViewBuilder label: () -> Label) {
        self.init(label: label, text: Binding.constant(""), prompt: prompt)
    }
}
extension TextField where Label == Text {
    public init(_ titleKey: LocalizedStringKey, text: Binding<String>) {
        self.init(label: { Text(titleKey) }, text: text)
    }
    public init<S: StringProtocol>(_ title: S, text: Binding<String>) {
        self.init(label: { Text(String(title)) }, text: text)
    }
    public init(_ titleKey: LocalizedStringKey, text: Binding<String>, prompt: Text?) {
        self.init(label: { Text(titleKey) }, text: text, prompt: prompt)
    }
    public init<S: StringProtocol>(_ title: S, text: Binding<String>, prompt: Text?) {
        self.init(label: { Text(String(title)) }, text: text, prompt: prompt)
    }
    public init(_ titleKey: LocalizedStringKey, text: Binding<String>, onCommit: @escaping () -> Void) {
        self.init(label: { Text(titleKey) }, text: text)
        self.onCommit = onCommit
    }
    public init(_ titleKey: LocalizedStringKey, text: Binding<String>, onEditingChanged: @escaping (Bool) -> Void, onCommit: @escaping () -> Void) {
        self.init(label: { Text(titleKey) }, text: text)
        self.onEditingChanged = onEditingChanged; self.onCommit = onCommit
    }
    public init<S: StringProtocol>(_ title: S, text: Binding<String>, onEditingChanged: @escaping (Bool) -> Void, onCommit: @escaping () -> Void) {
        self.init(label: { Text(String(title)) }, text: text)
        self.onEditingChanged = onEditingChanged; self.onCommit = onCommit
    }
    public init(_ titleKey: LocalizedStringKey, text: Binding<String>, selection: Binding<TextSelection?>, prompt: Text? = nil, axis: Axis? = nil) {
        self.init(label: { Text(titleKey) }, text: text, prompt: prompt)
    }
    public init<S: StringProtocol>(_ title: S, text: Binding<String>, selection: Binding<TextSelection?>, prompt: Text? = nil, axis: Axis? = nil) {
        self.init(label: { Text(String(title)) }, text: text, prompt: prompt)
    }
    public init<F: ParseableFormatStyle>(_ titleKey: LocalizedStringKey, value: Binding<F.FormatInput?>, format: F, prompt: Text? = nil) where F.FormatOutput == String {
        self.init(label: { Text(titleKey) }, text: Binding.constant(""), prompt: prompt)
    }
    public init<V>(_ titleKey: LocalizedStringKey, value: Binding<V>, formatter: Formatter) {
        self.init(label: { Text(titleKey) }, text: Binding.constant(""))
    }
    public init<V>(_ titleKey: LocalizedStringKey, value: Binding<V>, formatter: Formatter, onCommit: @escaping () -> Void) {
        self.init(label: { Text(titleKey) }, text: Binding.constant(""))
        self.onCommit = onCommit
    }
    public init<V>(_ titleKey: LocalizedStringKey, value: Binding<V>, formatter: Formatter, onEditingChanged: @escaping (Bool) -> Void) {
        self.init(label: { Text(titleKey) }, text: Binding.constant(""))
        self.onEditingChanged = onEditingChanged
    }
    public init<V>(_ titleKey: LocalizedStringKey, value: Binding<V>, formatter: Formatter, onEditingChanged: @escaping (Bool) -> Void, onCommit: @escaping () -> Void) {
        self.init(label: { Text(titleKey) }, text: Binding.constant(""))
        self.onEditingChanged = onEditingChanged; self.onCommit = onCommit
    }
    public init<V>(_ titleKey: LocalizedStringKey, value: Binding<V>, formatter: Formatter, prompt: Text?) {
        self.init(label: { Text(titleKey) }, text: Binding.constant(""), prompt: prompt)
    }
}
extension SecureField {
    public init(text: Binding<String>, prompt: Text? = nil, @ViewBuilder label: () -> Label) {
        self.init(text: text, label: label)
    }
}
extension SecureField where Label == Text {
    public init(_ titleKey: LocalizedStringKey, text: Binding<String>) {
        self.init(text: text, label: { Text(titleKey) })
    }
    public init<S: StringProtocol>(_ title: S, text: Binding<String>) {
        self.init(text: text, label: { Text(String(title)) })
    }
    public init(_ titleKey: LocalizedStringKey, text: Binding<String>, prompt: Text?) {
        self.init(text: text, label: { Text(titleKey) })
    }
    public init<S: StringProtocol>(_ title: S, text: Binding<String>, prompt: Text?) {
        self.init(text: text, label: { Text(String(title)) })
    }
    public init(_ titleKey: LocalizedStringKey, text: Binding<String>, onCommit: @escaping () -> Void) {
        self.init(text: text, label: { Text(titleKey) })
        self.onCommit = onCommit
    }
    public init<S: StringProtocol>(_ title: S, text: Binding<String>, onCommit: @escaping () -> Void) {
        self.init(text: text, label: { Text(String(title)) })
        self.onCommit = onCommit
    }
}

// ---- ProgressView ----------------------------------------------------------

extension ProgressView where CurrentValueLabel == EmptyView {
    public init(_ titleKey: LocalizedStringKey) where Label == Text {
        self.init(titleKey, value: nil as Double?, total: 1.0)
    }
    public init<S: StringProtocol>(_ title: S) where Label == Text {
        self.init(String(title), value: nil as Double?, total: 1.0)
    }
}
extension ProgressView {
    public init<V: BinaryFloatingPoint>(value: V?, total: V = 1.0, @ViewBuilder label: () -> Label) where CurrentValueLabel == EmptyView, V: BinaryFloatingPoint {
        self.init(label: label, value: Double(value ?? 0), total: Double(total))
    }
    public init<V: BinaryFloatingPoint>(value: V?, total: V = 1.0, @ViewBuilder label: () -> Label, @ViewBuilder currentValueLabel: () -> CurrentValueLabel) where V: BinaryFloatingPoint {
        self.init(label: label, currentValueLabel: currentValueLabel, value: Double(value ?? 0), total: Double(total))
    }
    public init<V: BinaryFloatingPoint>(_ titleKey: LocalizedStringKey, value: V?, total: V = 1.0) where Label == Text, CurrentValueLabel == EmptyView, V: BinaryFloatingPoint {
        self.init(titleKey, value: value.map { Double($0) }, total: Double(total))
    }
    public init<S: StringProtocol, V: BinaryFloatingPoint>(_ title: S, value: V?, total: V = 1.0) where Label == Text, CurrentValueLabel == EmptyView, V: BinaryFloatingPoint {
        self.init(String(title), value: value.map { Double($0) }, total: Double(total))
    }
}
extension ProgressView {
    public init(timerInterval: ClosedRange<Date>, countsDown: Bool = true, @ViewBuilder label: () -> Label, @ViewBuilder currentValueLabel: () -> CurrentValueLabel) {
        self.init(label: label, currentValueLabel: currentValueLabel, value: nil, total: 1.0)
    }
}
extension ProgressView where CurrentValueLabel == DefaultDateProgressLabel {
    public init(timerInterval: ClosedRange<Date>, countsDown: Bool = true, @ViewBuilder label: () -> Label) {
        self.init(label: label, currentValueLabel: { DefaultDateProgressLabel() }, value: nil, total: 1.0)
    }
}
extension ProgressView where Label == EmptyView, CurrentValueLabel == DefaultDateProgressLabel {
    public init(timerInterval: ClosedRange<Date>, countsDown: Bool = true) {
        self.init(timerInterval: timerInterval, countsDown: countsDown, label: { EmptyView() })
    }
}

// ---- DatePicker / Gauge / GroupBox / Menu ---------------------------------

extension DatePicker {
    public init(selection: Binding<Date>, in range: ClosedRange<Date>, displayedComponents: DatePickerComponents = [.hourAndMinute, .date], @ViewBuilder label: () -> Label) {
        self.init(selection: selection, displayedComponents: displayedComponents, label: label)
    }
    public init(selection: Binding<Date>, in range: PartialRangeFrom<Date>, displayedComponents: DatePickerComponents = [.hourAndMinute, .date], @ViewBuilder label: () -> Label) {
        self.init(selection: selection, displayedComponents: displayedComponents, label: label)
    }
    public init(selection: Binding<Date>, in range: PartialRangeThrough<Date>, displayedComponents: DatePickerComponents = [.hourAndMinute, .date], @ViewBuilder label: () -> Label) {
        self.init(selection: selection, displayedComponents: displayedComponents, label: label)
    }
}
extension DatePicker where Label == Text {
    public init(_ titleKey: LocalizedStringKey, selection: Binding<Date>, in range: ClosedRange<Date>, displayedComponents: DatePickerComponents = [.hourAndMinute, .date]) {
        self.init(selection: selection, displayedComponents: displayedComponents, label: { Text(titleKey) })
    }
    public init(_ titleKey: LocalizedStringKey, selection: Binding<Date>, in range: PartialRangeFrom<Date>, displayedComponents: DatePickerComponents = [.hourAndMinute, .date]) {
        self.init(selection: selection, displayedComponents: displayedComponents, label: { Text(titleKey) })
    }
    public init(_ titleKey: LocalizedStringKey, selection: Binding<Date>, in range: PartialRangeThrough<Date>, displayedComponents: DatePickerComponents = [.hourAndMinute, .date]) {
        self.init(selection: selection, displayedComponents: displayedComponents, label: { Text(titleKey) })
    }
}
extension Gauge {
    public init<V: BinaryFloatingPoint>(value: V, in bounds: ClosedRange<V> = 0...1, @ViewBuilder label: () -> Label, @ViewBuilder currentValueLabel: () -> CurrentValueLabel, @ViewBuilder minimumValueLabel: () -> BoundsLabel, @ViewBuilder maximumValueLabel: () -> BoundsLabel, @ViewBuilder markedValueLabels: () -> MarkedValueLabels) {
        self.value = Double(value)
        self.bounds = Double(bounds.lowerBound)...Double(bounds.upperBound)
        self.label = label(); self.currentValueLabel = currentValueLabel()
        self.minimumValueLabel = minimumValueLabel(); self.maximumValueLabel = maximumValueLabel()
        self.markedValueLabels = markedValueLabels()
    }
}
extension GroupBox where Label == GroupBoxStyleConfiguration.Label, Content == GroupBoxStyleConfiguration.Content {
    public init(_ configuration: GroupBoxStyleConfiguration) {
        self.init(content: { configuration.content }, label: { configuration.label })
    }
}
extension GroupBox {
    public init(label: Label, @ViewBuilder content: () -> Content) {
        self.init(content: content, label: { label })
    }
}
extension Menu {
    public init(_ titleKey: LocalizedStringKey, @ViewBuilder content: () -> Content, primaryAction: @escaping () -> Void) where Label == Text {
        self.init(content: content, label: { Text(titleKey) })
    }
    public init<S: StringProtocol>(_ title: S, @ViewBuilder content: () -> Content, primaryAction: @escaping () -> Void) where Label == Text {
        self.init(content: content, label: { Text(title) })
    }
    public init(@ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label, primaryAction: @escaping () -> Void) {
        self.init(content: content, label: label)
    }
    public init(_ configuration: MenuStyleConfiguration) where Label == MenuStyleConfiguration.Label, Content == MenuStyleConfiguration.Content {
        self.init(content: { configuration.content }, label: { configuration.label })
    }
}
extension Menu where Label == SwiftUI.Label<Text, Image> {
    public init(_ titleKey: LocalizedStringKey, systemImage: String, @ViewBuilder content: () -> Content) {
        self.init(content: content, label: { SwiftUI.Label(title: { Text(titleKey) }, icon: { Image(systemName: systemImage) }) })
    }
    public init<S: StringProtocol>(_ title: S, systemImage: String, @ViewBuilder content: () -> Content) {
        self.init(content: content, label: { SwiftUI.Label(title: { Text(title) }, icon: { Image(systemName: systemImage) }) })
    }
    public init(_ titleKey: LocalizedStringKey, systemImage: String, @ViewBuilder content: () -> Content, primaryAction: @escaping () -> Void) {
        self.init(content: content, label: { SwiftUI.Label(title: { Text(titleKey) }, icon: { Image(systemName: systemImage) }) })
    }
    public init(_ titleKey: LocalizedStringKey, image: ImageResource, @ViewBuilder content: () -> Content) {
        self.init(content: content, label: { SwiftUI.Label(title: { Text(titleKey) }, icon: { Image(image.name) }) })
    }
    public init<S: StringProtocol>(_ title: S, image: ImageResource, @ViewBuilder content: () -> Content) {
        self.init(content: content, label: { SwiftUI.Label(title: { Text(title) }, icon: { Image(image.name) }) })
    }
    public init(_ titleKey: LocalizedStringKey, image: ImageResource, @ViewBuilder content: () -> Content, primaryAction: @escaping () -> Void) {
        self.init(content: content, label: { SwiftUI.Label(title: { Text(titleKey) }, icon: { Image(image.name) }) })
    }
}
extension MenuButton {
    public init(label: Label, @ViewBuilder content: () -> Content) {
        self.init(content: content, label: { label })
    }
}
extension MenuBarExtra where Label == SwiftUI.Label<Text, Image> {
    public init(_ titleKey: LocalizedStringKey, image: String, @ViewBuilder content: () -> Content) {
        self.init(titleKey, systemImage: image, content: content)
    }
    public init(_ titleKey: LocalizedStringKey, systemImage: String, isInserted: Binding<Bool>, @ViewBuilder content: () -> Content) {
        self.isInserted = isInserted; let v = content(); self.content = { v }; self.label = SwiftUI.Label(title: { Text(titleKey) }, icon: { Image(systemName: systemImage) })
    }
    public init(_ titleKey: LocalizedStringKey, image: String, isInserted: Binding<Bool>, @ViewBuilder content: () -> Content) {
        self.init(titleKey, systemImage: image, isInserted: isInserted, content: content)
    }
    public init<S: StringProtocol>(_ title: S, image: String, @ViewBuilder content: () -> Content) {
        self.isInserted = nil; let v = content(); self.content = { v }; self.label = SwiftUI.Label(title: { Text(title) }, icon: { Image(image) })
    }
    public init<S: StringProtocol>(_ title: S, systemImage: String, @ViewBuilder content: () -> Content) {
        self.isInserted = nil; let v = content(); self.content = { v }; self.label = SwiftUI.Label(title: { Text(title) }, icon: { Image(systemName: systemImage) })
    }
    public init<S: StringProtocol>(_ title: S, systemImage: String, isInserted: Binding<Bool>, @ViewBuilder content: () -> Content) {
        self.isInserted = isInserted; let v = content(); self.content = { v }; self.label = SwiftUI.Label(title: { Text(title) }, icon: { Image(systemName: systemImage) })
    }
    public init<S: StringProtocol>(_ title: S, image: String, isInserted: Binding<Bool>, @ViewBuilder content: () -> Content) {
        self.isInserted = isInserted; let v = content(); self.content = { v }; self.label = SwiftUI.Label(title: { Text(title) }, icon: { Image(image) })
    }
}

// ---- NavigationLink / NavigationSplitView ---------------------------------

extension NavigationLink {
    public init(isActive: Binding<Bool>, @ViewBuilder destination: () -> Destination, @ViewBuilder label: () -> Label) {
        self.init(destination: destination, label: label)
    }
    public init<V: Hashable>(tag: V, selection: Binding<V?>, @ViewBuilder destination: () -> Destination, @ViewBuilder label: () -> Label) {
        self.init(destination: destination, label: label)
    }
    public init(destination: Destination, isActive: Binding<Bool>, @ViewBuilder label: () -> Label) {
        self.init(destination: { destination }, label: label)
    }
    public init<V: Hashable>(destination: Destination, tag: V, selection: Binding<V?>, @ViewBuilder label: () -> Label) {
        self.init(destination: { destination }, label: label)
    }
}
extension NavigationLink where Label == Text {
    public init(_ titleKey: LocalizedStringKey, isActive: Binding<Bool>, @ViewBuilder destination: () -> Destination) {
        self.destination = destination(); self.label = Text(titleKey); self.value = nil; self.action = nil
    }
    public init(_ titleKey: LocalizedStringKey, destination: Destination, isActive: Binding<Bool>) {
        self.destination = destination; self.label = Text(titleKey); self.value = nil; self.action = nil
    }
    public init<V: Hashable>(_ titleKey: LocalizedStringKey, destination: Destination, tag: V, selection: Binding<V?>) {
        self.destination = destination; self.label = Text(titleKey); self.value = nil; self.action = nil
    }
    public init<V: Hashable>(_ titleKey: LocalizedStringKey, tag: V, selection: Binding<V?>, @ViewBuilder destination: () -> Destination) {
        self.destination = destination(); self.label = Text(titleKey); self.value = nil; self.action = nil
    }
    public init<S: StringProtocol>(_ title: S, isActive: Binding<Bool>, @ViewBuilder destination: () -> Destination) {
        self.destination = destination(); self.label = Text(String(title)); self.value = nil; self.action = nil
    }
    public init<S: StringProtocol>(_ title: S, destination: Destination, isActive: Binding<Bool>) {
        self.destination = destination; self.label = Text(String(title)); self.value = nil; self.action = nil
    }
    public init<S: StringProtocol, V: Hashable>(_ title: S, destination: Destination, tag: V, selection: Binding<V?>) {
        self.destination = destination; self.label = Text(String(title)); self.value = nil; self.action = nil
    }
    public init<S: StringProtocol, V: Hashable>(_ title: S, tag: V, selection: Binding<V?>, @ViewBuilder destination: () -> Destination) {
        self.destination = destination(); self.label = Text(String(title)); self.value = nil; self.action = nil
    }
}
extension NavigationSplitView {
    public init(columnVisibility: Binding<NavigationSplitViewVisibility>, @ViewBuilder sidebar: () -> Sidebar, @ViewBuilder content: () -> Content, @ViewBuilder detail: () -> Detail) {
        self.init(columnVisibility: columnVisibility.wrappedValue.raw, sidebar: sidebar, content: content, detail: detail)
    }
    public init(columnVisibility: Binding<NavigationSplitViewVisibility>, preferredCompactColumn: Binding<NavigationSplitViewColumn>, @ViewBuilder sidebar: () -> Sidebar, @ViewBuilder content: () -> Content, @ViewBuilder detail: () -> Detail) {
        self.init(columnVisibility: columnVisibility.wrappedValue.raw, sidebar: sidebar, content: content, detail: detail)
    }
    public init(preferredCompactColumn: Binding<NavigationSplitViewColumn>, @ViewBuilder sidebar: () -> Sidebar, @ViewBuilder content: () -> Content, @ViewBuilder detail: () -> Detail) {
        self.init(sidebar: sidebar, content: content, detail: detail)
    }
}
extension NavigationSplitView where Content == EmptyView {
    public init(columnVisibility: Binding<NavigationSplitViewVisibility>, preferredCompactColumn: Binding<NavigationSplitViewColumn>, @ViewBuilder sidebar: () -> Sidebar, @ViewBuilder detail: () -> Detail) {
        self.init(sidebar: sidebar, detail: detail); self.columnVisibility = columnVisibility.wrappedValue.raw
    }
    public init(columnVisibility: Binding<NavigationSplitViewVisibility>, @ViewBuilder sidebar: () -> Sidebar, @ViewBuilder detail: () -> Detail) {
        self.init(sidebar: sidebar, detail: detail); self.columnVisibility = columnVisibility.wrappedValue.raw
    }
    public init(preferredCompactColumn: Binding<NavigationSplitViewColumn>, @ViewBuilder sidebar: () -> Sidebar, @ViewBuilder detail: () -> Detail) {
        self.init(sidebar: sidebar, detail: detail)
    }
}
extension NavigationSplitViewVisibility: Codable {
    public init(from decoder: Decoder) throws { self = .automatic }
    public func encode(to encoder: Encoder) throws {}
}

// ---- OutlineGroup ----------------------------------------------------------


// ---- Section (table rows) --------------------------------------------------


// ---- Tab -------------------------------------------------------------------

extension Tab where Value: Hashable, Content: View, Label: View {
    public init<S: StringProtocol>(_ title: S, image: String, value: Value, @ViewBuilder content: () -> Content) where Label == DefaultTabLabel {
        self.label = DefaultTabLabel(); self.content = content(); self.value = value
    }
    public init<S: StringProtocol>(_ title: S, image: String, value: Value, role: TabRole?, @ViewBuilder content: () -> Content) where Label == DefaultTabLabel {
        self.label = DefaultTabLabel(); self.content = content(); self.value = value
    }
    public init<S: StringProtocol>(_ title: S, systemImage: String, value: Value, role: TabRole?, @ViewBuilder content: () -> Content) where Label == DefaultTabLabel {
        self.label = DefaultTabLabel(); self.content = content(); self.value = value
    }
    public init(value: Value, role: TabRole?, @ViewBuilder content: () -> Content) where Label == DefaultTabLabel {
        self.label = DefaultTabLabel(); self.content = content(); self.value = value
    }
    public init(value: Value, role: TabRole?, @ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        self.label = label(); self.content = content(); self.value = value
    }
    public init(@ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        self.label = label(); self.content = content(); self.value = Never.self as! Value
    }
    public init(role: TabRole?, @ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        self.label = label(); self.content = content(); self.value = Never.self as! Value
    }
    public init(_ titleKey: LocalizedStringKey, image: String, value: Value, @ViewBuilder content: () -> Content) where Label == DefaultTabLabel {
        self.label = DefaultTabLabel(); self.content = content(); self.value = value
    }
    public init(_ titleKey: LocalizedStringKey, image: String, value: Value, role: TabRole?, @ViewBuilder content: () -> Content) where Label == DefaultTabLabel {
        self.label = DefaultTabLabel(); self.content = content(); self.value = value
    }
    public init(_ titleKey: LocalizedStringKey, systemImage: String, value: Value, role: TabRole?, @ViewBuilder content: () -> Content) where Label == DefaultTabLabel {
        self.label = DefaultTabLabel(); self.content = content(); self.value = value
    }
}
extension Tab where Value == Never, Content: View, Label: View {
    public init(role: TabRole?, @ViewBuilder content: () -> Content) where Label == DefaultTabLabel {
        self.label = DefaultTabLabel(); self.content = content(); self.value = Never.self as! Value
    }
    public init(@ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        self.label = label(); self.content = content(); self.value = Never.self as! Value
    }
    public init(role: TabRole?, @ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        self.label = label(); self.content = content(); self.value = Never.self as! Value
    }
    public init(_ titleKey: LocalizedStringKey, image: String, @ViewBuilder content: () -> Content) where Label == DefaultTabLabel {
        self.label = DefaultTabLabel(); self.content = content(); self.value = Never.self as! Value
    }
    public init<S: StringProtocol>(_ title: S, image: String, @ViewBuilder content: () -> Content) where Label == DefaultTabLabel {
        self.label = DefaultTabLabel(); self.content = content(); self.value = Never.self as! Value
    }
    public init(_ titleKey: LocalizedStringKey, image: String, role: TabRole?, @ViewBuilder content: () -> Content) where Label == DefaultTabLabel {
        self.label = DefaultTabLabel(); self.content = content(); self.value = Never.self as! Value
    }
    public init<S: StringProtocol>(_ title: S, image: String, role: TabRole?, @ViewBuilder content: () -> Content) where Label == DefaultTabLabel {
        self.label = DefaultTabLabel(); self.content = content(); self.value = Never.self as! Value
    }
    public init(_ titleKey: LocalizedStringKey, systemImage: String, role: TabRole?, @ViewBuilder content: () -> Content) where Label == DefaultTabLabel {
        self.label = DefaultTabLabel(); self.content = content(); self.value = Never.self as! Value
    }
    public init<S: StringProtocol>(_ title: S, systemImage: String, role: TabRole?, @ViewBuilder content: () -> Content) where Label == DefaultTabLabel {
        self.label = DefaultTabLabel(); self.content = content(); self.value = Never.self as! Value
    }
    public init<S: StringProtocol>(_ title: S, systemImage: String, value: Value, role: TabRole?, @ViewBuilder content: () -> Content) where Label == DefaultTabLabel {
        self.label = DefaultTabLabel(); self.content = content(); self.value = value
    }
    public init(_ titleKey: LocalizedStringKey, systemImage: String, value: Value, role: TabRole?, @ViewBuilder content: () -> Content) where Label == DefaultTabLabel {
        self.label = DefaultTabLabel(); self.content = content(); self.value = value
    }
}

// ---- Table -----------------------------------------------------------------

extension Table {
    public init<Data>(_ data: Data, @TableColumnBuilder<Value, Never> columns: () -> Columns) where Rows == TableForEachContent<Data>, Data: RandomAccessCollection, Columns.TableRowValue == Data.Element {
        self.rows = Array(data); self.columns = columns()
    }
    public init<Data>(_ data: Data, selection: Binding<Value.ID?>, @TableColumnBuilder<Value, Never> columns: () -> Columns) where Rows == TableForEachContent<Data>, Data: RandomAccessCollection, Columns.TableRowValue == Data.Element {
        self.rows = Array(data); self.columns = columns()
    }
    public init<Data, Sort: SortComparator>(_ data: Data, sortOrder: Binding<[Sort]>, @TableColumnBuilder<Value, Sort> columns: () -> Columns) where Rows == TableForEachContent<Data>, Data: RandomAccessCollection, Columns.TableRowValue == Data.Element, Data.Element == Sort.Compared {
        self.rows = Array(data); self.columns = columns()
    }
    public init<Data, Sort: SortComparator>(_ data: Data, selection: Binding<Value.ID?>, sortOrder: Binding<[Sort]>, @TableColumnBuilder<Value, Sort> columns: () -> Columns) where Rows == TableForEachContent<Data>, Data: RandomAccessCollection, Columns.TableRowValue == Data.Element, Data.Element == Sort.Compared {
        self.rows = Array(data); self.columns = columns()
    }
    public init<Data>(_ data: Data, columnCustomization: Binding<TableColumnCustomization<Value>>, @TableColumnBuilder<Value, Never> columns: () -> Columns) where Rows == TableForEachContent<Data>, Data: RandomAccessCollection, Columns.TableRowValue == Data.Element {
        self.rows = Array(data); self.columns = columns()
    }
    public init<Data>(_ data: Data, selection: Binding<Value.ID?>, columnCustomization: Binding<TableColumnCustomization<Value>>, @TableColumnBuilder<Value, Never> columns: () -> Columns) where Rows == TableForEachContent<Data>, Data: RandomAccessCollection, Columns.TableRowValue == Data.Element {
        self.rows = Array(data); self.columns = columns()
    }
    public init<Data, Sort: SortComparator>(_ data: Data, sortOrder: Binding<[Sort]>, columnCustomization: Binding<TableColumnCustomization<Value>>, @TableColumnBuilder<Value, Sort> columns: () -> Columns) where Rows == TableForEachContent<Data>, Data: RandomAccessCollection, Columns.TableRowValue == Data.Element, Data.Element == Sort.Compared {
        self.rows = Array(data); self.columns = columns()
    }
    public init<Data, Sort: SortComparator>(_ data: Data, selection: Binding<Value.ID?>, sortOrder: Binding<[Sort]>, columnCustomization: Binding<TableColumnCustomization<Value>>, @TableColumnBuilder<Value, Sort> columns: () -> Columns) where Rows == TableForEachContent<Data>, Data: RandomAccessCollection, Columns.TableRowValue == Data.Element, Data.Element == Sort.Compared {
        self.rows = Array(data); self.columns = columns()
    }
    public init<Data>(_ data: Data, children: KeyPath<Value, Data?>, columnCustomization: Binding<TableColumnCustomization<Value>>? = nil, @TableColumnBuilder<Value, Never> columns: () -> Columns) where Rows == TableOutlineGroupContent<Data>, Data: RandomAccessCollection, Columns.TableRowValue == Data.Element {
        self.rows = Array(data); self.columns = columns()
    }
    public init<Data>(_ data: Data, children: KeyPath<Data.Element, Data?>, selection: Binding<Value.ID?>, columnCustomization: Binding<TableColumnCustomization<Value>>? = nil, @TableColumnBuilder<Value, Never> columns: () -> Columns) where Rows == TableOutlineGroupContent<Data>, Data: RandomAccessCollection, Columns.TableRowValue == Data.Element {
        self.rows = Array(data); self.columns = columns()
    }
    public init<Data>(_ data: Data, children: KeyPath<Data.Element, Data?>, selection: Binding<Set<Value.ID>>, columnCustomization: Binding<TableColumnCustomization<Value>>? = nil, @TableColumnBuilder<Value, Never> columns: () -> Columns) where Rows == TableOutlineGroupContent<Data>, Data: RandomAccessCollection, Columns.TableRowValue == Data.Element {
        self.rows = Array(data); self.columns = columns()
    }
    public init<Data, Sort: SortComparator>(_ data: Data, children: KeyPath<Data.Element, Data?>, sortOrder: Binding<[Sort]>, columnCustomization: Binding<TableColumnCustomization<Value>>? = nil, @TableColumnBuilder<Value, Sort> columns: () -> Columns) where Rows == TableOutlineGroupContent<Data>, Data: RandomAccessCollection, Columns.TableRowValue == Data.Element, Data.Element == Sort.Compared {
        self.rows = Array(data); self.columns = columns()
    }
    public init<Data, Sort: SortComparator>(_ data: Data, children: KeyPath<Data.Element, Data?>, selection: Binding<Value.ID?>, sortOrder: Binding<[Sort]>, columnCustomization: Binding<TableColumnCustomization<Value>>? = nil, @TableColumnBuilder<Value, Sort> columns: () -> Columns) where Rows == TableOutlineGroupContent<Data>, Data: RandomAccessCollection, Columns.TableRowValue == Data.Element, Data.Element == Sort.Compared {
        self.rows = Array(data); self.columns = columns()
    }
    public init<Data, Sort: SortComparator>(_ data: Data, children: KeyPath<Data.Element, Data?>, selection: Binding<Set<Value.ID>>, sortOrder: Binding<[Sort]>, columnCustomization: Binding<TableColumnCustomization<Value>>? = nil, @TableColumnBuilder<Value, Sort> columns: () -> Columns) where Rows == TableOutlineGroupContent<Data>, Data: RandomAccessCollection, Columns.TableRowValue == Data.Element, Data.Element == Sort.Compared {
        self.rows = Array(data); self.columns = columns()
    }
    public init(of valueType: Value.Type, @TableColumnBuilder<Value, Never> columns: () -> Columns, @TableRowBuilder<Value> rows: () -> Rows) {
        self.rows = []; self.columns = columns(); _ = rows()
    }
    public init(of valueType: Value.Type, columnCustomization: Binding<TableColumnCustomization<Value>>, @TableColumnBuilder<Value, Never> columns: () -> Columns, @TableRowBuilder<Value> rows: () -> Rows) {
        self.rows = []; self.columns = columns(); _ = rows()
    }
    public init(of valueType: Value.Type, selection: Binding<Value.ID?>, columnCustomization: Binding<TableColumnCustomization<Value>>, @TableColumnBuilder<Value, Never> columns: () -> Columns, @TableRowBuilder<Value> rows: () -> Rows) {
        self.rows = []; self.columns = columns(); _ = rows()
    }
    public init(of valueType: Value.Type, selection: Binding<Set<Value.ID>>, columnCustomization: Binding<TableColumnCustomization<Value>>, @TableColumnBuilder<Value, Never> columns: () -> Columns, @TableRowBuilder<Value> rows: () -> Rows) {
        self.rows = []; self.columns = columns(); _ = rows()
    }
    public init<Sort: SortComparator>(of valueType: Value.Type = Value.self, sortOrder: Binding<[Sort]>, columnCustomization: Binding<TableColumnCustomization<Value>>, @TableColumnBuilder<Value, Sort> columns: () -> Columns, @TableRowBuilder<Value> rows: () -> Rows) where Columns.TableRowValue == Sort.Compared {
        self.rows = []; self.columns = columns(); _ = rows()
    }
    public init<Sort: SortComparator>(of valueType: Value.Type = Value.self, selection: Binding<Value.ID?>, sortOrder: Binding<[Sort]>, columnCustomization: Binding<TableColumnCustomization<Value>>, @TableColumnBuilder<Value, Sort> columns: () -> Columns, @TableRowBuilder<Value> rows: () -> Rows) where Columns.TableRowValue == Sort.Compared {
        self.rows = []; self.columns = columns(); _ = rows()
    }
    public init<Sort: SortComparator>(of valueType: Value.Type = Value.self, selection: Binding<Set<Value.ID>>, sortOrder: Binding<[Sort]>, columnCustomization: Binding<TableColumnCustomization<Value>>, @TableColumnBuilder<Value, Sort> columns: () -> Columns, @TableRowBuilder<Value> rows: () -> Rows) where Columns.TableRowValue == Sort.Compared {
        self.rows = []; self.columns = columns(); _ = rows()
    }
    public init(of valueType: Value.Type, selection: Binding<Value.ID?>, @TableColumnBuilder<Value, Never> columns: () -> Columns, @TableRowBuilder<Value> rows: () -> Rows) {
        self.rows = []; self.columns = columns(); _ = rows()
    }
    public init(of valueType: Value.Type, selection: Binding<Set<Value.ID>>, @TableColumnBuilder<Value, Never> columns: () -> Columns, @TableRowBuilder<Value> rows: () -> Rows) {
        self.rows = []; self.columns = columns(); _ = rows()
    }
    public init<Sort: SortComparator>(sortOrder: Binding<[Sort]>, @TableColumnBuilder<Value, Sort> columns: () -> Columns, @TableRowBuilder<Value> rows: () -> Rows) where Columns.TableRowValue == Sort.Compared {
        self.rows = []; self.columns = columns(); _ = rows()
    }
    public init<Sort: SortComparator>(selection: Binding<Value.ID?>, sortOrder: Binding<[Sort]>, @TableColumnBuilder<Value, Sort> columns: () -> Columns, @TableRowBuilder<Value> rows: () -> Rows) where Columns.TableRowValue == Sort.Compared {
        self.rows = []; self.columns = columns(); _ = rows()
    }
    public init<Sort: SortComparator>(of valueType: Value.Type = Value.self, selection: Binding<Value.ID?>, sortOrder: Binding<[Sort]>, @TableColumnBuilder<Value, Sort> columns: () -> Columns, @TableRowBuilder<Value> rows: () -> Rows) where Columns.TableRowValue == Sort.Compared {
        self.rows = []; self.columns = columns(); _ = rows()
    }
    public init<Sort: SortComparator>(of valueType: Value.Type = Value.self, sortOrder: Binding<[Sort]>, @TableColumnBuilder<Value, Sort> columns: () -> Columns, @TableRowBuilder<Value> rows: () -> Rows) where Columns.TableRowValue == Sort.Compared {
        self.rows = []; self.columns = columns(); _ = rows()
    }
}
extension TableColumn where Label == Text {
    public init(_ titleKey: LocalizedStringKey, value: KeyPath<RowValue, String>, comparator: String.StandardComparator = .localizedStandard) where Content == Text {
        self.title = titleKey.key; self.content = { Text($0[keyPath: value]) }; self.label = Text(titleKey); self.sort = nil
    }
}
extension TableColumn where Label == Text {
    public init<V: Comparable>(_ titleKey: LocalizedStringKey, value: KeyPath<RowValue, V>, @ViewBuilder content: @escaping (RowValue) -> Content) {
        self.title = titleKey.key; self.content = content; self.label = Text(titleKey); self.sort = nil
    }
    public init<V, C: SortComparator>(_ titleKey: LocalizedStringKey, value: KeyPath<RowValue, V>, comparator: C, @ViewBuilder content: @escaping (RowValue) -> Content) where V == C.Compared {
        self.title = titleKey.key; self.content = content; self.label = Text(titleKey); self.sort = nil
    }
}
extension TableColumnBuilder {
    public static func buildBlock<C0: TableColumnContent, C1: TableColumnContent, C2: TableColumnContent, C3: TableColumnContent, C4: TableColumnContent, C5: TableColumnContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5) -> TupleTableColumnContent<RowValue, Sort, (C0, C1, C2, C3, C4, C5)> where RowValue == C0.TableRowValue, C0.TableRowValue == C1.TableRowValue, C1.TableRowValue == C2.TableRowValue, C2.TableRowValue == C3.TableRowValue, C3.TableRowValue == C4.TableRowValue, C4.TableRowValue == C5.TableRowValue, Sort == C0.TableColumnSortComparator, C0.TableColumnSortComparator == C1.TableColumnSortComparator, C1.TableColumnSortComparator == C2.TableColumnSortComparator, C2.TableColumnSortComparator == C3.TableColumnSortComparator, C3.TableColumnSortComparator == C4.TableColumnSortComparator, C4.TableColumnSortComparator == C5.TableColumnSortComparator {
        return TupleTableColumnContent((c0, c1, c2, c3, c4, c5), valueType: RowValue.self, sortType: Sort.self)
    }
    public static func buildBlock<C0: TableColumnContent, C1: TableColumnContent, C2: TableColumnContent, C3: TableColumnContent, C4: TableColumnContent, C5: TableColumnContent, C6: TableColumnContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6) -> TupleTableColumnContent<RowValue, Sort, (C0, C1, C2, C3, C4, C5, C6)> where RowValue == C0.TableRowValue, C0.TableRowValue == C1.TableRowValue, C1.TableRowValue == C2.TableRowValue, C2.TableRowValue == C3.TableRowValue, C3.TableRowValue == C4.TableRowValue, C4.TableRowValue == C5.TableRowValue, C5.TableRowValue == C6.TableRowValue, Sort == C0.TableColumnSortComparator, C0.TableColumnSortComparator == C1.TableColumnSortComparator, C1.TableColumnSortComparator == C2.TableColumnSortComparator, C2.TableColumnSortComparator == C3.TableColumnSortComparator, C3.TableColumnSortComparator == C4.TableColumnSortComparator, C4.TableColumnSortComparator == C5.TableColumnSortComparator, C5.TableColumnSortComparator == C6.TableColumnSortComparator {
        return TupleTableColumnContent((c0, c1, c2, c3, c4, c5, c6), valueType: RowValue.self, sortType: Sort.self)
    }
    public static func buildBlock<C0: TableColumnContent, C1: TableColumnContent, C2: TableColumnContent, C3: TableColumnContent, C4: TableColumnContent, C5: TableColumnContent, C6: TableColumnContent, C7: TableColumnContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7) -> TupleTableColumnContent<RowValue, Sort, (C0, C1, C2, C3, C4, C5, C6, C7)> where RowValue == C0.TableRowValue, Sort == C0.TableColumnSortComparator {
        return TupleTableColumnContent((c0, c1, c2, c3, c4, c5, c6, c7), valueType: RowValue.self, sortType: Sort.self)
    }
    public static func buildBlock<C0: TableColumnContent, C1: TableColumnContent, C2: TableColumnContent, C3: TableColumnContent, C4: TableColumnContent, C5: TableColumnContent, C6: TableColumnContent, C7: TableColumnContent, C8: TableColumnContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7, _ c8: C8) -> TupleTableColumnContent<RowValue, Sort, (C0, C1, C2, C3, C4, C5, C6, C7, C8)> where RowValue == C0.TableRowValue, Sort == C0.TableColumnSortComparator {
        return TupleTableColumnContent((c0, c1, c2, c3, c4, c5, c6, c7, c8), valueType: RowValue.self, sortType: Sort.self)
    }
    public static func buildBlock<C0: TableColumnContent, C1: TableColumnContent, C2: TableColumnContent, C3: TableColumnContent, C4: TableColumnContent, C5: TableColumnContent, C6: TableColumnContent, C7: TableColumnContent, C8: TableColumnContent, C9: TableColumnContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7, _ c8: C8, _ c9: C9) -> TupleTableColumnContent<RowValue, Sort, (C0, C1, C2, C3, C4, C5, C6, C7, C8, C9)> where RowValue == C0.TableRowValue, Sort == C0.TableColumnSortComparator {
        return TupleTableColumnContent((c0, c1, c2, c3, c4, c5, c6, c7, c8, c9), valueType: RowValue.self, sortType: Sort.self)
    }
}
extension TableRowBuilder {
    public static func buildBlock<C0: TableRowContent, C1: TableRowContent>(_ c0: C0, _ c1: C1) -> TupleTableRowContent<Value, (C0, C1)> where Value == C0.TableRowValue, C0.TableRowValue == C1.TableRowValue {
        return TupleTableRowContent((c0, c1), ofType: Value.self)
    }
    public static func buildBlock<C0: TableRowContent, C1: TableRowContent, C2: TableRowContent>(_ c0: C0, _ c1: C1, _ c2: C2) -> TupleTableRowContent<Value, (C0, C1, C2)> where Value == C0.TableRowValue {
        return TupleTableRowContent((c0, c1, c2), ofType: Value.self)
    }
    public static func buildBlock<C0: TableRowContent, C1: TableRowContent, C2: TableRowContent, C3: TableRowContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3) -> TupleTableRowContent<Value, (C0, C1, C2, C3)> where Value == C0.TableRowValue {
        return TupleTableRowContent((c0, c1, c2, c3), ofType: Value.self)
    }
    public static func buildBlock<C0: TableRowContent, C1: TableRowContent, C2: TableRowContent, C3: TableRowContent, C4: TableRowContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4) -> TupleTableRowContent<Value, (C0, C1, C2, C3, C4)> where Value == C0.TableRowValue {
        return TupleTableRowContent((c0, c1, c2, c3, c4), ofType: Value.self)
    }
    public static func buildBlock<C0: TableRowContent, C1: TableRowContent, C2: TableRowContent, C3: TableRowContent, C4: TableRowContent, C5: TableRowContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5) -> TupleTableRowContent<Value, (C0, C1, C2, C3, C4, C5)> where Value == C0.TableRowValue {
        return TupleTableRowContent((c0, c1, c2, c3, c4, c5), ofType: Value.self)
    }
    public static func buildBlock<C0: TableRowContent, C1: TableRowContent, C2: TableRowContent, C3: TableRowContent, C4: TableRowContent, C5: TableRowContent, C6: TableRowContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6) -> TupleTableRowContent<Value, (C0, C1, C2, C3, C4, C5, C6)> where Value == C0.TableRowValue {
        return TupleTableRowContent((c0, c1, c2, c3, c4, c5, c6), ofType: Value.self)
    }
    public static func buildBlock<C0: TableRowContent, C1: TableRowContent, C2: TableRowContent, C3: TableRowContent, C4: TableRowContent, C5: TableRowContent, C6: TableRowContent, C7: TableRowContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7) -> TupleTableRowContent<Value, (C0, C1, C2, C3, C4, C5, C6, C7)> where Value == C0.TableRowValue {
        return TupleTableRowContent((c0, c1, c2, c3, c4, c5, c6, c7), ofType: Value.self)
    }
    public static func buildBlock<C0: TableRowContent, C1: TableRowContent, C2: TableRowContent, C3: TableRowContent, C4: TableRowContent, C5: TableRowContent, C6: TableRowContent, C7: TableRowContent, C8: TableRowContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7, _ c8: C8) -> TupleTableRowContent<Value, (C0, C1, C2, C3, C4, C5, C6, C7, C8)> where Value == C0.TableRowValue {
        return TupleTableRowContent((c0, c1, c2, c3, c4, c5, c6, c7, c8), ofType: Value.self)
    }
    public static func buildBlock<C0: TableRowContent, C1: TableRowContent, C2: TableRowContent, C3: TableRowContent, C4: TableRowContent, C5: TableRowContent, C6: TableRowContent, C7: TableRowContent, C8: TableRowContent, C9: TableRowContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7, _ c8: C8, _ c9: C9) -> TupleTableRowContent<Value, (C0, C1, C2, C3, C4, C5, C6, C7, C8, C9)> where Value == C0.TableRowValue {
        return TupleTableRowContent((c0, c1, c2, c3, c4, c5, c6, c7, c8, c9), ofType: Value.self)
    }
}
extension TableColumnContent {
    public func defaultVisibility(_ visibility: Visibility) -> some TableColumnContent<Self.TableRowValue, Self.TableColumnSortComparator> { return self }
}
extension TableColumn {
    public func defaultVisibility(_ visibility: Visibility) -> some TableColumnContent<Self.TableRowValue, Self.TableColumnSortComparator> { return self }
}
extension TableColumnForEach {
    public func defaultVisibility(_ visibility: Visibility) -> some TableColumnContent<Self.TableRowValue, Self.TableColumnSortComparator> { return self }
}
extension TupleTableColumnContent {
    public func defaultVisibility(_ visibility: Visibility) -> some TableColumnContent<Self.TableRowValue, Self.TableColumnSortComparator> { return self }
}
extension DynamicTableRowContent {
    public func onInsert(of supportedContentTypes: [UTType], perform action: @escaping (Int, [NSItemProvider]) -> Void) -> ModifiedContent<Self, OnInsertTableRowModifier> {
        return ModifiedContent(content: self, modifier: OnInsertTableRowModifier())
    }
}

// ---- Toolbar ---------------------------------------------------------------

extension CustomizableToolbarContent {
    public func customizationBehavior(_ behavior: ToolbarCustomizationBehavior) -> some CustomizableToolbarContent { return self }
    public func defaultCustomization() -> some CustomizableToolbarContent { return self }
    public func defaultCustomization(_ defaultVisibility: Visibility = .automatic, options: ToolbarCustomizationOptions = []) -> some CustomizableToolbarContent { return self }
}
extension ToolbarContent {
    public func hidden(_ hidden: Bool = true) -> some ToolbarContent { return self }
}
extension ToolbarItem: CustomizableToolbarContent where ID == String {}
extension ToolbarItem where ID == String {
    public func customizationBehavior(_ behavior: ToolbarCustomizationBehavior) -> some CustomizableToolbarContent { return self }
    public func defaultCustomization() -> some CustomizableToolbarContent { return self }
    public func defaultCustomization(_ defaultVisibility: Visibility = .automatic, options: ToolbarCustomizationOptions = []) -> some CustomizableToolbarContent { return self }
}
extension ToolbarItemGroup: ToolbarContent {}
extension ToolbarItemGroup {
    public func hidden(_ hidden: Bool = true) -> some ToolbarContent { return self }
}
extension ToolbarTitleMenu {
    public func customizationBehavior(_ behavior: ToolbarCustomizationBehavior) -> some CustomizableToolbarContent { return self }
    public func defaultCustomization() -> some CustomizableToolbarContent { return self }
    public func defaultCustomization(_ defaultVisibility: Visibility = .automatic, options: ToolbarCustomizationOptions = []) -> some CustomizableToolbarContent { return self }
}
extension ToolbarItem where ID == String {
    public init(id: String, placement: ToolbarItemPlacement = .automatic, showsByDefault: Bool, @ViewBuilder content: () -> Content) {
        self.placement = "\(placement.rawValue)"; self.content = content(); self.id = id
    }
}
extension ToolbarItemGroup {
    public init<C: View, L: View>(placement: ToolbarItemPlacement = .automatic, @ViewBuilder content: () -> C, @ViewBuilder label: () -> L) where Content == LabeledToolbarItemGroupContent<C, L> {
        self.placement = "\(placement.rawValue)"; self.content = LabeledToolbarItemGroupContent(content: content(), label: label())
    }
}
extension ToolbarItemPlacement {
    public init<ID: Hashable>(id: ID) { self.init() }
}
extension ToolbarPlacement {
    public init<ID: Hashable>(id: ID) { self.init(rawValue: 0) }
}
extension TouchBar {
    public init(id: String, @ViewBuilder content: () -> Content) { self.init(content: content) }
}
extension UnifiedWindowToolbarStyle {
    public init(showsTitle: Bool) { self.init() }
}
extension UnifiedCompactWindowToolbarStyle {
    public init(showsTitle: Bool) { self.init() }
}

// ---- WindowGroup / WindowPlacement / DocumentGroup -------------------------

extension WindowGroup {
    public init<D: Codable & Hashable, C: View>(_ title: Text, for type: D.Type, @ViewBuilder content: @escaping (Binding<D?>) -> C) where Content == PresentedWindowContent<D, C> {
        self.title = _textString(title); self.content = { PresentedWindowContent(data: D.self as! D, content: content(Binding.constant(nil))) }
    }
    public init<D: Codable & Hashable, C: View>(_ title: Text, for type: D.Type = D.self, @ViewBuilder content: @escaping (Binding<D>) -> C, defaultValue: @escaping () -> D) where Content == PresentedWindowContent<D, C> {
        self.title = _textString(title); let d = defaultValue(); self.content = { PresentedWindowContent(data: d, content: content(Binding.constant(d))) }
    }
    public init(_ title: Text, id: String, @ViewBuilder content: () -> Content) {
        self.title = _textString(title); let v = content(); self.content = { v }
    }
    public init<D: Codable & Hashable, C: View>(_ title: Text, id: String, for type: D.Type, @ViewBuilder content: @escaping (Binding<D?>) -> C) where Content == PresentedWindowContent<D, C> {
        self.title = _textString(title); self.content = { PresentedWindowContent(data: D.self as! D, content: content(Binding.constant(nil))) }
    }
    public init<D: Codable & Hashable, C: View>(_ title: Text, id: String, for type: D.Type = D.self, @ViewBuilder content: @escaping (Binding<D>) -> C, defaultValue: @escaping () -> D) where Content == PresentedWindowContent<D, C> {
        self.title = _textString(title); let d = defaultValue(); self.content = { PresentedWindowContent(data: d, content: content(Binding.constant(d))) }
    }
    public init(_ title: Text, id: String, @ViewBuilder makeContent: @escaping () -> Content) {
        self.title = _textString(title); self.content = makeContent
    }
    public init(_ title: Text, @ViewBuilder makeContent: @escaping () -> Content) {
        self.title = _textString(title); self.content = makeContent
    }
    public init<D: Codable & Hashable, C: View>(for type: D.Type, @ViewBuilder content: @escaping (Binding<D?>) -> C) where Content == PresentedWindowContent<D, C> {
        self.title = ""; self.content = { PresentedWindowContent(data: D.self as! D, content: content(Binding.constant(nil))) }
    }
    public init<D: Codable & Hashable, C: View>(for type: D.Type = D.self, @ViewBuilder content: @escaping (Binding<D>) -> C, defaultValue: @escaping () -> D) where Content == PresentedWindowContent<D, C> {
        self.title = ""; let d = defaultValue(); self.content = { PresentedWindowContent(data: d, content: content(Binding.constant(d))) }
    }
    public init<D: Codable & Hashable, C: View>(id: String, for type: D.Type, @ViewBuilder content: @escaping (Binding<D?>) -> C) where Content == PresentedWindowContent<D, C> {
        self.title = ""; self.content = { PresentedWindowContent(data: D.self as! D, content: content(Binding.constant(nil))) }
    }
    public init<D: Codable & Hashable, C: View>(id: String, for type: D.Type = D.self, @ViewBuilder content: @escaping (Binding<D>) -> C, defaultValue: @escaping () -> D) where Content == PresentedWindowContent<D, C> {
        self.title = ""; let d = defaultValue(); self.content = { PresentedWindowContent(data: d, content: content(Binding.constant(d))) }
    }
    public init(id: String, @ViewBuilder makeContent: @escaping () -> Content) {
        self.title = ""; self.content = makeContent
    }
    public init(@ViewBuilder makeContent: @escaping () -> Content) {
        self.title = ""; self.content = makeContent
    }
}
extension WindowGroup {
    public init<S: StringProtocol>(_ title: S, @ViewBuilder content: () -> Content) {
        self.title = String(title); let v = content(); self.content = { v }
    }
    public init<S: StringProtocol>(_ title: S, id: String, @ViewBuilder content: () -> Content) {
        self.title = String(title); let v = content(); self.content = { v }
    }
    public init(_ titleKey: LocalizedStringKey, id: String, @ViewBuilder content: () -> Content) {
        self.title = titleKey.key; let v = content(); self.content = { v }
    }
}
extension WindowPlacement {
    public init(_ position: CGPoint? = nil, size: CGSize? = nil) { self.rawValue = 0 }
    public init(x: CGFloat? = nil, y: CGFloat? = nil, width: CGFloat? = nil, height: CGFloat? = nil) { self.rawValue = 0 }
    public init(_ position: UnitPoint, width: CGFloat? = nil, height: CGFloat? = nil) { self.rawValue = 0 }
}
extension DocumentGroup where Document: ReferenceFileDocument {
    public init(newDocument: @escaping @Sendable () -> Document, @ViewBuilder editor: @escaping (ReferenceFileDocumentConfiguration<Document>) -> Content) {
        self.title = ""
        self.content = { _ in editor(ReferenceFileDocumentConfiguration(document: newDocument())) }
    }
    public init(viewing documentType: Document.Type, @ViewBuilder viewer: @escaping (ReferenceFileDocumentConfiguration<Document>) -> Content) {
        self.title = ""
        self.content = { _ in viewer(ReferenceFileDocumentConfiguration(document: try! documentType.init(configuration: FileDocumentReadConfiguration()))) }
    }
}
extension DocumentGroup where Document: FileDocument {
    public init(newDocument: @escaping @Sendable () -> Document, @ViewBuilder editor: @escaping (FileDocumentConfiguration<Document>) -> Content) {
        self.title = ""
        self.content = { _ in editor(FileDocumentConfiguration(document: newDocument())) }
    }
    public init(viewing documentType: Document.Type, @ViewBuilder viewer: @escaping (FileDocumentConfiguration<Document>) -> Content) {
        self.title = ""
        self.content = { _ in viewer(FileDocumentConfiguration(document: newDocumentFallback(documentType))) }
    }
}
private func newDocumentFallback<D: FileDocument>(_ t: D.Type) -> D {
    return try! D(configuration: FileDocumentReadConfiguration() as! D.ReadingConfiguration)
}

// ---- MatchedTransitionSourceConfiguration / widgets ------------------------

extension MatchedTransitionSourceConfiguration {
    public func background(_ style: Color) -> some MatchedTransitionSourceConfiguration { return self }
    public func clipShape(_ shape: RoundedRectangle) -> some MatchedTransitionSourceConfiguration { return self }
}
extension EmptyMatchedTransitionSourceConfiguration {
    public func background(_ style: Color) -> some MatchedTransitionSourceConfiguration { return self }
    public func clipShape(_ shape: RoundedRectangle) -> some MatchedTransitionSourceConfiguration { return self }
}
extension WidgetConfiguration {
    public func backgroundTask<D: Sendable, R: Sendable>(_ task: BackgroundTask<D, R>, action: @escaping @Sendable (D) async -> R) -> some WidgetConfiguration { return self }
}
extension EmptyWidgetConfiguration {
    public func backgroundTask<D: Sendable, R: Sendable>(_ task: BackgroundTask<D, R>, action: @escaping @Sendable (D) async -> R) -> some WidgetConfiguration { return self }
}
extension LimitedAvailabilityConfiguration {
    public func backgroundTask<D: Sendable, R: Sendable>(_ task: BackgroundTask<D, R>, action: @escaping @Sendable (D) async -> R) -> some WidgetConfiguration { return self }
}
extension WidgetBundleBuilder {
    public static func buildOptional(_ widget: (any Widget & _LimitedAvailabilityWidgetMarker)?) -> some Widget { return _LimitedAvailabilityWidgetPlaceholder() }
}

// ---- Styles initializers / conveniences ------------------------------------

extension InsetListStyle { public init(alternatesRowBackgrounds: Bool) { self.init() } }
extension InsetTableStyle { public init(alternatesRowBackgrounds: Bool) { self.init() } }
extension LinearProgressViewStyle { public init(tint: Color) { self.init() } }
extension SwitchToggleStyle { public init(tint: Color) { self.init() } }

// ---- ContentUnavailableView / AsyncImage / ScrollView / TextEditor --------

extension ContentUnavailableView where Label == SwiftUI.Label<Text, Image>, Description == Text?, Actions == EmptyView {
    public init(_ titleKey: LocalizedStringKey, image name: String, description: Text? = nil) {
        self.init(label: { SwiftUI.Label(title: { Text(titleKey) }, icon: { Image(name) }) }, description: { description }, actions: { EmptyView() })
    }
    public init(_ titleKey: LocalizedStringKey, systemImage name: String, description: Text? = nil) {
        self.init(label: { SwiftUI.Label(title: { Text(titleKey) }, icon: { Image(systemName: name) }) }, description: { description }, actions: { EmptyView() })
    }
    public init<S: StringProtocol>(_ title: S, image name: String, description: Text? = nil) {
        self.init(label: { SwiftUI.Label(title: { Text(title) }, icon: { Image(name) }) }, description: { description }, actions: { EmptyView() })
    }
    public init<S: StringProtocol>(_ title: S, systemImage name: String, description: Text? = nil) {
        self.init(label: { SwiftUI.Label(title: { Text(title) }, icon: { Image(systemName: name) }) }, description: { description }, actions: { EmptyView() })
    }
}
extension AsyncImage {
    public init<I: View, P: View>(url: URL?, scale: CGFloat = 1, @ViewBuilder content: @escaping (Image) -> I, @ViewBuilder placeholder: @escaping () -> P) where Content == _ConditionalContent<I, P> {
        self.url = url; self.content = { phase in
            switch phase {
            case .success(let img): return _ConditionalContent<I, P>(_storage: .trueContent(content(img)))
            default: return _ConditionalContent<I, P>(_storage: .falseContent(placeholder()))
            }
        }
    }
    public init(url: URL?, scale: CGFloat = 1, transaction: Transaction = Transaction(), @ViewBuilder content: @escaping (AsyncImagePhase) -> Content) {
        self.url = url; self.content = content
    }
}
extension ScrollView {
    public init(_ axes: Axis.Set = .vertical, @ViewBuilder content: () -> Content) {
        self.init(axes, showsIndicators: true, content: content)
    }
}
extension TextEditor {
    public init(text: Binding<String>, selection: Binding<TextSelection?>) { self.init(text: text) }
}

// ---- ShareLink -------------------------------------------------------------

extension ShareLink {
    public init(items: Data, subject: Text? = nil, message: Text? = nil, preview: @escaping (Data.Element) -> SharePreview<PreviewImage, PreviewIcon>, @ViewBuilder label: () -> Label) {
        self.items = items; self.subject = subject.map { _textString($0) }; self.message = message.map { _textString($0) }; self.label = label()
    }
    public init<I: Transferable>(item: I, subject: Text? = nil, message: Text? = nil, preview: SharePreview<PreviewImage, PreviewIcon>, @ViewBuilder label: () -> Label) where Data == CollectionOfOne<I> {
        self.items = CollectionOfOne(item); self.label = label()
    }
}
extension ShareLink where Label == DefaultShareLinkLabel {
    public init(items: Data, subject: Text? = nil, message: Text? = nil, preview: @escaping (Data.Element) -> SharePreview<PreviewImage, PreviewIcon>) {
        self.items = items; self.label = DefaultShareLinkLabel()
    }
    public init(_ titleKey: LocalizedStringKey, items: Data, subject: Text? = nil, message: Text? = nil, preview: @escaping (Data.Element) -> SharePreview<PreviewImage, PreviewIcon>) {
        self.items = items; self.label = DefaultShareLinkLabel()
    }
    public init<S: StringProtocol>(_ title: S, items: Data, subject: Text? = nil, message: Text? = nil, preview: @escaping (Data.Element) -> SharePreview<PreviewImage, PreviewIcon>) {
        self.items = items; self.label = DefaultShareLinkLabel()
    }
    public init(_ title: Text, items: Data, subject: Text? = nil, message: Text? = nil, preview: @escaping (Data.Element) -> SharePreview<PreviewImage, PreviewIcon>) {
        self.items = items; self.label = DefaultShareLinkLabel()
    }
    public init<I: Transferable>(item: I, subject: Text? = nil, message: Text? = nil, preview: SharePreview<PreviewImage, PreviewIcon>) where Data == CollectionOfOne<I> {
        self.items = CollectionOfOne(item); self.label = DefaultShareLinkLabel()
    }
    public init<I: Transferable>(_ titleKey: LocalizedStringKey, item: I, subject: Text? = nil, message: Text? = nil, preview: SharePreview<PreviewImage, PreviewIcon>) where Data == CollectionOfOne<I> {
        self.items = CollectionOfOne(item); self.label = DefaultShareLinkLabel()
    }
    public init<S: StringProtocol, I: Transferable>(_ title: S, item: I, subject: Text? = nil, message: Text? = nil, preview: SharePreview<PreviewImage, PreviewIcon>) where Data == CollectionOfOne<I> {
        self.items = CollectionOfOne(item); self.label = DefaultShareLinkLabel()
    }
    public init<I: Transferable>(_ title: Text, item: I, subject: Text? = nil, message: Text? = nil, preview: SharePreview<PreviewImage, PreviewIcon>) where Data == CollectionOfOne<I> {
        self.items = CollectionOfOne(item); self.label = DefaultShareLinkLabel()
    }
}
extension ShareLink where PreviewImage == Never, PreviewIcon == Never, Label == DefaultShareLinkLabel {
    public init(items: Data, subject: Text? = nil, message: Text? = nil) { self.items = items; self.label = DefaultShareLinkLabel() }
    public init(_ titleKey: LocalizedStringKey, items: Data, subject: Text? = nil, message: Text? = nil) { self.items = items; self.label = DefaultShareLinkLabel() }
    public init<S: StringProtocol>(_ title: S, items: Data, subject: Text? = nil, message: Text? = nil) { self.items = items; self.label = DefaultShareLinkLabel() }
    public init(_ title: Text, items: Data, subject: Text? = nil, message: Text? = nil) { self.items = items; self.label = DefaultShareLinkLabel() }
    public init(item: URL, subject: Text? = nil, message: Text? = nil) where Data == CollectionOfOne<URL> { self.items = CollectionOfOne(item); self.label = DefaultShareLinkLabel() }
    public init(_ titleKey: LocalizedStringKey, item: URL, subject: Text? = nil, message: Text? = nil) where Data == CollectionOfOne<URL> { self.items = CollectionOfOne(item); self.label = DefaultShareLinkLabel() }
    public init<S: StringProtocol>(_ title: S, item: URL, subject: Text? = nil, message: Text? = nil) where Data == CollectionOfOne<URL> { self.items = CollectionOfOne(item); self.label = DefaultShareLinkLabel() }
    public init(_ title: Text, item: URL, subject: Text? = nil, message: Text? = nil) where Data == CollectionOfOne<URL> { self.items = CollectionOfOne(item); self.label = DefaultShareLinkLabel() }
}

// ---- Label / LabeledContent / Form / ControlGroup --------------------------

extension Label where Title == LabelStyleConfiguration.Title, Icon == LabelStyleConfiguration.Icon {
    public init(_ configuration: LabelStyleConfiguration) {
        self.title = configuration.title; self.icon = configuration.icon
    }
}
extension LabeledContent where Label == LabeledContentStyleConfiguration.Label, Content == LabeledContentStyleConfiguration.Content {
    public init(_ configuration: LabeledContentStyleConfiguration) {
        self.label = configuration.label; self.content = configuration.content
    }
}
extension Form where Content == FormStyleConfiguration.Content {
    public init(_ configuration: FormStyleConfiguration) { self.content = configuration.content }
}
extension ControlGroup where Content == ControlGroupStyleConfiguration.Content {
    public init(_ configuration: ControlGroupStyleConfiguration) { self.content = configuration.content }
}
extension ControlGroup {
    public init<C: View, L: View>(@ViewBuilder content: () -> C, @ViewBuilder label: () -> L) where Content == LabeledControlGroupContent<C, L> {
        self.content = LabeledControlGroupContent(content: content(), label: label())
    }
    public init<C: View>(_ titleKey: LocalizedStringKey, @ViewBuilder content: () -> C) where Content == LabeledControlGroupContent<C, Text> {
        self.content = LabeledControlGroupContent(content: content(), label: Text(titleKey))
    }
    public init<C: View, S: StringProtocol>(_ title: S, @ViewBuilder content: () -> C) where Content == LabeledControlGroupContent<C, Text> {
        self.content = LabeledControlGroupContent(content: content(), label: Text(title))
    }
    public init<C: View>(_ titleKey: LocalizedStringKey, systemImage: String, @ViewBuilder content: () -> C) where Content == LabeledControlGroupContent<C, SwiftUI.Label<Text, Image>> {
        self.content = LabeledControlGroupContent(content: content(), label: SwiftUI.Label(title: { Text(titleKey) }, icon: { Image(systemName: systemImage) }))
    }
    public init<C: View, S: StringProtocol>(_ title: S, systemImage: String, @ViewBuilder content: () -> C) where Content == LabeledControlGroupContent<C, SwiftUI.Label<Text, Image>> {
        self.content = LabeledControlGroupContent(content: content(), label: SwiftUI.Label(title: { Text(title) }, icon: { Image(systemName: systemImage) }))
    }
    public init<C: View>(_ titleKey: LocalizedStringKey, image: ImageResource, @ViewBuilder content: () -> C) where Content == LabeledControlGroupContent<C, SwiftUI.Label<Text, Image>> {
        self.content = LabeledControlGroupContent(content: content(), label: SwiftUI.Label(title: { Text(titleKey) }, icon: { Image(image.name) }))
    }
    public init<C: View, S: StringProtocol>(_ title: S, image: ImageResource, @ViewBuilder content: () -> C) where Content == LabeledControlGroupContent<C, SwiftUI.Label<Text, Image>> {
        self.content = LabeledControlGroupContent(content: content(), label: SwiftUI.Label(title: { Text(title) }, icon: { Image(image.name) }))
    }
}

// ---- AppStorage / SceneStorage / GestureState ------------------------------

extension AppStorage {
    public init(wrappedValue: Value = 0, _ key: String, store: UserDefaults? = nil) where Value == Int {
        self.init(wrappedValue: wrappedValue, key)
    }
    public init(wrappedValue: Value = "", _ key: String, store: UserDefaults? = nil) where Value == String {
        self.init(wrappedValue: wrappedValue, key)
    }
}
extension AppStorage where Value: ExpressibleByNilLiteral {
    public init(_ key: String, store: UserDefaults? = nil) where Value == Bool? {
        self.init(wrappedValue: nil, key)
    }
}
extension AppStorage {
    public init<RowValue: Identifiable>(wrappedValue: Value = TableColumnCustomization<RowValue>(), _ key: String, store: UserDefaults? = nil) where Value == TableColumnCustomization<RowValue> {
        self.init(wrappedValue: wrappedValue, key)
    }
    public init(wrappedValue: Value = .automatic, _ key: String, store: UserDefaults? = nil) where Value == ToolbarLabelStyle {
        self.init(wrappedValue: wrappedValue, key)
    }
}
extension SceneStorage where Value: ExpressibleByNilLiteral {
    public init(_ key: String) where Value == Bool? { self.init(wrappedValue: nil, key) }
    public init<R: RawRepresentable>(_ key: String) where Value == R?, R.RawValue == String { self.init(wrappedValue: nil, key) }
    public init<R: RawRepresentable>(_ key: String) where Value == R?, R.RawValue == Int { self.init(wrappedValue: nil, key) }
}
extension SceneStorage {
    public init(wrappedValue: Value = "", _ key: String) where Value == String {
        self.init(wrappedValue: wrappedValue, key)
    }
}
extension SceneStorage {
    public init<RowValue: Identifiable>(wrappedValue: Value = TableColumnCustomization<RowValue>(), _ key: String) where Value == TableColumnCustomization<RowValue> {
        self.init(wrappedValue: wrappedValue, key)
    }
    public init<R: RawRepresentable>(wrappedValue: Value, _ key: String) where Value == R, R.RawValue == Int { self.init(wrappedValue: wrappedValue, key) }
    public init<R: RawRepresentable>(wrappedValue: Value, _ key: String) where Value == R, R.RawValue == String { self.init(wrappedValue: wrappedValue, key) }
}
extension GestureState {
    public init(initialValue: Value) { self.init(wrappedValue: initialValue) }
    public init(initialValue: Value, resetTransaction: Transaction) { self.init(wrappedValue: initialValue) }
    public init(initialValue: Value, reset: @escaping (Value, inout Transaction) -> Void) { self.init(wrappedValue: initialValue) }
    public init(wrappedValue: Value, resetTransaction: Transaction) { self.init(wrappedValue: wrappedValue) }
    public init(wrappedValue: Value, reset: @escaping (Value, inout Transaction) -> Void) { self.init(wrappedValue: wrappedValue) }
}
extension GestureState where Value: ExpressibleByNilLiteral {
    public init(resetTransaction: Transaction = Transaction()) { self.init(wrappedValue: nil) }
    public init(reset: @escaping (Value, inout Transaction) -> Void) { self.init(wrappedValue: nil) }
}

// ---- P27.3z+18e: final SwiftUI surface completions -------------------------

extension CustomizableToolbarContent {
    public func hidden(_ hidden: Bool = true) -> some CustomizableToolbarContent { return self }
}

extension DisclosureGroup {
    public init(@ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        self.init(isExpanded: nil, content: content, label: label)
    }
}

extension LabeledContent where Label == Text, Content == Text {
    public init<F: FormatStyle>(_ titleKey: LocalizedStringKey, value: F.FormatInput, format: F) where F.FormatInput: Equatable, F.FormatOutput == String {
        self.label = Text(titleKey); self.content = Text(format.format(value))
    }
}

extension NavigationSplitView {
    public init(@ViewBuilder sidebar: () -> Sidebar, @ViewBuilder content: () -> Content, @ViewBuilder detail: () -> Detail) {
        self.init(columnVisibility: "all", sidebar: sidebar, content: content, detail: detail)
    }
}

extension Stepper where Label == Text {
    public init<V: Strideable>(_ titleKey: LocalizedStringKey, value: Binding<V>, step: V.Stride = 1, onEditingChanged: @escaping (Bool) -> Void = { _ in }) {
        self.init(value: Binding.constant(0), label: { Text(titleKey) })
    }
}
extension Stepper {
    public init<V: Strideable>(value: Binding<V>, in bounds: ClosedRange<V>, step: V.Stride = 1, onEditingChanged: @escaping (Bool) -> Void = { _ in }, @ViewBuilder label: () -> Label) {
        self.init(value: Binding.constant(0), label: label)
    }
    public init<V: Strideable>(value: Binding<V>, in bounds: ClosedRange<V>, step: V.Stride = 1, @ViewBuilder label: () -> Label, onEditingChanged: @escaping (Bool) -> Void = { _ in }) {
        self.init(value: Binding.constant(0), label: label)
    }
}

extension TextField where Label == Text {
    public init(_ titleKey: LocalizedStringKey, text: Binding<String>, onEditingChanged: @escaping (Bool) -> Void) {
        self.init(label: { Text(titleKey) }, text: text)
        self.onEditingChanged = onEditingChanged
    }
}

extension SceneStorage where Value == TabViewCustomization {
    public init(wrappedValue: Value = TabViewCustomization(), _ key: String, store: UserDefaults? = nil) {
        self.init(wrappedValue: wrappedValue, key)
    }
}

extension TabViewCustomization: Codable {
    public init(from decoder: Decoder) throws { self.init() }
}
extension TableColumnCustomization: Codable where RowValue.ID: Hashable {
    public init(from decoder: Decoder) throws { self.init() }
}

extension Section where Parent: TableRowContent, Content: TableRowContent {
    public init<V, H: View>(isExpanded: Binding<Bool>, @TableRowBuilder<V> content: () -> Content, @ViewBuilder header: () -> H) where Parent == TableHeaderRowContent<V, H>, Footer == EmptyTableRowContent<V>, V == Content.TableRowValue {
        self.content = content(); self.header = TableHeaderRowContent<V, H>(content: header) as! Parent; self.footer = EmptyTableRowContent<V>() as! Footer
    }
    public init<V>(_ titleKey: LocalizedStringKey, isExpanded: Binding<Bool>, @TableRowBuilder<V> content: () -> Content) where Parent == TableHeaderRowContent<V, Text>, Footer == EmptyTableRowContent<V>, V == Content.TableRowValue {
        self.content = content(); self.header = TableHeaderRowContent<V, Text>(content: { Text(titleKey) }) as! Parent; self.footer = EmptyTableRowContent<V>() as! Footer
    }
    @_disfavoredOverload public init<V, S: StringProtocol>(_ title: S, isExpanded: Binding<Bool>, @TableRowBuilder<V> content: () -> Content) where Parent == TableHeaderRowContent<V, Text>, Footer == EmptyTableRowContent<V>, V == Content.TableRowValue {
        self.content = content(); self.header = TableHeaderRowContent<V, Text>(content: { Text(String(title)) }) as! Parent; self.footer = EmptyTableRowContent<V>() as! Footer
    }
}

extension OutlineGroup where ID == Data.Element.ID, Parent: TableRowContent, Parent == Leaf, Leaf == Subgroup, Data.Element == Parent.TableRowValue {
    public init<DataElement: Identifiable>(_ root: DataElement, children: KeyPath<DataElement, Data?>) where ID == DataElement.ID, Parent == TableRow<DataElement>, Leaf == TableRow<DataElement>, Subgroup == TableRow<DataElement>, DataElement == Data.Element, Data == [DataElement] {
        self.data = [root]; self.children = children; self.content = { TableRow($0) as! Leaf }
    }
}
extension OutlineGroup where Parent: View, Parent == Leaf, Subgroup == DisclosureGroup<Parent, OutlineSubgroupChildren> {
    public init<DataElement>(_ root: DataElement, id: KeyPath<DataElement, ID>, children: KeyPath<DataElement, Data?>, @ViewBuilder content: @escaping (DataElement) -> Leaf) where DataElement == Data.Element {
        self.data = [root] as! Data; self.children = children; self.content = content
    }
}

extension List where SelectionValue == Never {
    public init<Data: RandomAccessCollection, RowContent: View>(_ data: Data, children: KeyPath<Data.Element, Data?>, @ViewBuilder rowContent: @escaping (Data.Element) -> RowContent) where Content == OutlineGroup<Data, Data.Element.ID, RowContent, RowContent, DisclosureGroup<RowContent, OutlineSubgroupChildren>>, Data.Element: Identifiable {
        let og = OutlineGroup<Data, Data.Element.ID, RowContent, RowContent, DisclosureGroup<RowContent, OutlineSubgroupChildren>>(data, children: children, content: rowContent)
        self.content = og
        self.style = 0; self.selection = nil
    }
    public init<Data: RandomAccessCollection, RowContent: View>(_ data: Data, children: KeyPath<Data.Element, Data?>, selection: Binding<Set<SelectionValue>>?, @ViewBuilder rowContent: @escaping (Data.Element) -> RowContent) where Content == OutlineGroup<Data, Data.Element.ID, RowContent, RowContent, DisclosureGroup<RowContent, OutlineSubgroupChildren>>, Data.Element: Identifiable {
        let og = OutlineGroup<Data, Data.Element.ID, RowContent, RowContent, DisclosureGroup<RowContent, OutlineSubgroupChildren>>(data, children: children, content: rowContent)
        self.content = og
        self.style = 0; self.selection = nil
    }
    public init<Data: RandomAccessCollection, ID: Hashable, RowContent: View>(_ data: Data, id: KeyPath<Data.Element, ID>, children: KeyPath<Data.Element, Data?>, @ViewBuilder rowContent: @escaping (Data.Element) -> RowContent) where Content == OutlineGroup<Data, ID, RowContent, RowContent, DisclosureGroup<RowContent, OutlineSubgroupChildren>> {
        let og = OutlineGroup<Data, ID, RowContent, RowContent, DisclosureGroup<RowContent, OutlineSubgroupChildren>>(data, id: id, children: children, content: rowContent)
        self.content = og
        self.style = 0; self.selection = nil
    }
    public init<Data: RandomAccessCollection, ID: Hashable, RowContent: View>(_ data: Data, id: KeyPath<Data.Element, ID>, children: KeyPath<Data.Element, Data?>, selection: Binding<Set<SelectionValue>>?, @ViewBuilder rowContent: @escaping (Data.Element) -> RowContent) where Content == OutlineGroup<Data, ID, RowContent, RowContent, DisclosureGroup<RowContent, OutlineSubgroupChildren>> {
        let og = OutlineGroup<Data, ID, RowContent, RowContent, DisclosureGroup<RowContent, OutlineSubgroupChildren>>(data, id: id, children: children, content: rowContent)
        self.content = og
        self.style = 0; self.selection = nil
    }
}
extension List {
    public init<Data: RandomAccessCollection, RowContent: View>(_ data: Data, selection: Binding<Set<SelectionValue>>?, @ViewBuilder rowContent: @escaping (Data.Element) -> RowContent) where Content == ForEach<Data, Data.Element.ID, RowContent>, RowContent: View, Data.Element: Identifiable {
        self.content = ForEach(data, content: rowContent) as! Content
        self.style = 0; self.selection = nil
    }
    public init<Data: RandomAccessCollection, ID: Hashable, RowContent: View>(_ data: Data, id: KeyPath<Data.Element, ID>, selection: Binding<Set<SelectionValue>>?, @ViewBuilder rowContent: @escaping (Data.Element) -> RowContent) where Content == ForEach<Data, ID, RowContent> {
        self.content = ForEach(data, id: id, content: rowContent) as! Content
        self.style = 0; self.selection = nil
    }
}
extension List where SelectionValue == Never {
    public init<Data: MutableCollection & RandomAccessCollection, RowContent: View>(_ data: Binding<Data>, editActions: EditActions<Data>, @ViewBuilder rowContent: @escaping (Binding<Data.Element>) -> RowContent) where Content == ForEach<IndexedIdentifierCollection<Data, Data.Element.ID>, Data.Element.ID, EditableCollectionContent<RowContent, Data>>, RowContent: View, Data.Element: Identifiable, Data.Index: Hashable {
        self.content = _editListContent(data, editActions, rowContent, nil)
        self.style = 0; self.selection = nil
    }
    public init<Data: MutableCollection & RandomAccessCollection, RowContent: View>(_ data: Binding<Data>, editActions: EditActions<Data>, selection: Binding<Set<SelectionValue>>?, @ViewBuilder rowContent: @escaping (Binding<Data.Element>) -> RowContent) where Content == ForEach<IndexedIdentifierCollection<Data, Data.Element.ID>, Data.Element.ID, EditableCollectionContent<RowContent, Data>>, RowContent: View, Data.Element: Identifiable, Data.Index: Hashable {
        self.content = _editListContent(data, editActions, rowContent, nil)
        self.style = 0; self.selection = nil
    }
    public init<Data: MutableCollection & RandomAccessCollection, ID: Hashable, RowContent: View>(_ data: Binding<Data>, id: KeyPath<Data.Element, ID>, editActions: EditActions<Data>, @ViewBuilder rowContent: @escaping (Binding<Data.Element>) -> RowContent) where Content == ForEach<IndexedIdentifierCollection<Data, ID>, ID, EditableCollectionContent<RowContent, Data>>, RowContent: View, Data.Index: Hashable {
        self.content = _editListContent(data, editActions, rowContent, id)
        self.style = 0; self.selection = nil
    }
    public init<Data: MutableCollection & RandomAccessCollection, ID: Hashable, RowContent: View>(_ data: Binding<Data>, id: KeyPath<Data.Element, ID>, editActions: EditActions<Data>, selection: Binding<Set<SelectionValue>>?, @ViewBuilder rowContent: @escaping (Binding<Data.Element>) -> RowContent) where Content == ForEach<IndexedIdentifierCollection<Data, ID>, ID, EditableCollectionContent<RowContent, Data>>, RowContent: View, Data.Index: Hashable {
        self.content = _editListContent(data, editActions, rowContent, id)
        self.style = 0; self.selection = nil
    }
}
private func _editListContent<Data: MutableCollection & RandomAccessCollection, ID: Hashable, RowContent: View>(_ data: Binding<Data>, _ editActions: EditActions<Data>, _ rowContent: @escaping (Binding<Data.Element>) -> RowContent, _ id: KeyPath<Data.Element, ID>?) -> ForEach<IndexedIdentifierCollection<Data, ID>, ID, EditableCollectionContent<RowContent, Data>> {
    let arr = Array(data.wrappedValue)
    let ids: [ID] = arr.map { id == nil ? ($0 as! Identifiable).id as! ID : $0[keyPath: id!] }
    let coll = IndexedIdentifierCollection<Data, ID>(elements: arr, ids: ids)
    let base = data
    return ForEach(coll, id: \.id) { (pair: IndexedIdentifierCollection<Data, ID>.Element) in
        let b = Binding<Data.Element>(get: { pair.element }, set: { _ in })
        return EditableCollectionContent(content: rowContent(b), data: base.wrappedValue)
    }
}

// ---- P27.3z+20: ModifiedContent as ViewModifier + concat -------------------

extension ModifiedContent: ViewModifier where Content: ViewModifier, Modifier: ViewModifier {
    public typealias Body = Never
    public func body(content: _ViewModifierContent) -> Never { fatalError() }
    public func concat<T>(_ modifier: T) -> ModifiedContent<Self, T> {
        return ModifiedContent<Self, T>(content: self, modifier: modifier)
    }
}

// ---- P27.3z+23: Apple ABI effect modifier helper types ---------------------

extension View {
    public func containerBackground<S: ShapeStyle>(_ style: S, for container: ContainerBackgroundPlacement) -> some View {
        var m = _Mod(name: "containerBackground", args: ["placement": "\(container.rawValue)"])
        if let c = style as? Color { m.color = c }
        return _ModifiedView(self, m)
    }
}

@frozen public struct _TransformEffect: GeometryEffect, Equatable {
    public var transform: CGAffineTransform
    @inlinable public init(transform: CGAffineTransform) { self.transform = transform }
    public func effectValue(size: CGSize) -> ProjectionTransform { return ProjectionTransform(transform) }
    public static func == (a: _TransformEffect, b: _TransformEffect) -> Bool {
        return a.transform.a == b.transform.a && a.transform.b == b.transform.b && a.transform.c == b.transform.c
            && a.transform.d == b.transform.d && a.transform.tx == b.transform.tx && a.transform.ty == b.transform.ty
    }
    public typealias AnimatableData = EmptyAnimatableData
    public typealias Body = Never
}
extension _TransformEffect: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "transformEffect"])
        var m = _Mod(name: "transformEffect"); m.affineTransform = transform
        node.mod = m; node.add(content()); return node
    }
}
@frozen public struct _ProjectionEffect: GeometryEffect, Equatable {
    public var transform: ProjectionTransform
    @inlinable public init(transform: ProjectionTransform) { self.transform = transform }
    public func effectValue(size: CGSize) -> ProjectionTransform { return transform }
    public static func == (a: _ProjectionEffect, b: _ProjectionEffect) -> Bool { return a.transform == b.transform }
    public typealias AnimatableData = EmptyAnimatableData
    public typealias Body = Never
}
extension _ProjectionEffect: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "projectionEffect"])
        var m = _Mod(name: "projectionEffect"); m.projection = transform
        node.mod = m; node.add(content()); return node
    }
}
@frozen public struct _Rotation3DEffect: GeometryEffect, Equatable {
    public var angle: Angle
    public var axis: (x: CGFloat, y: CGFloat, z: CGFloat)
    public var anchor: UnitPoint
    public var anchorZ: CGFloat
    public var perspective: CGFloat
    @inlinable public init(angle: Angle, axis: (x: CGFloat, y: CGFloat, z: CGFloat), anchor: UnitPoint = .center, anchorZ: CGFloat = 0, perspective: CGFloat = 1) {
        self.angle = angle; self.axis = axis; self.anchor = anchor; self.anchorZ = anchorZ; self.perspective = perspective
    }
    public func effectValue(size: CGSize) -> ProjectionTransform { return ProjectionTransform() }
    public typealias AnimatableData = AnimatablePair<Angle.AnimatableData, AnimatablePair<CGFloat, AnimatablePair<CGFloat, CGFloat>>>
    public var animatableData: AnimatableData {
        get { AnimatablePair(angle.animatableData, AnimatablePair(anchor.x, AnimatablePair(anchor.y, perspective))) }
        set { angle.animatableData = newValue.first; anchor.x = newValue.second.first; anchor.y = newValue.second.second.first; perspective = newValue.second.second.second }
    }
    public static func == (lhs: _Rotation3DEffect, rhs: _Rotation3DEffect) -> Bool {
        return lhs.angle == rhs.angle && lhs.axis.x == rhs.axis.x && lhs.axis.y == rhs.axis.y && lhs.axis.z == rhs.axis.z
            && lhs.anchor == rhs.anchor && lhs.anchorZ == rhs.anchorZ && lhs.perspective == rhs.perspective
    }
    public typealias Body = Never
}
extension _Rotation3DEffect: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "rotation3DEffect"])
        var m = _Mod(name: "rotation3DEffect"); m.rotation3DAngle = angle.degrees; m.rotation3DAxis = axis; m.rotationAnchor = anchor
        node.mod = m; node.add(content()); return node
    }
}
@frozen public struct _SafeAreaIgnoringLayout: ViewModifier {
    public var edges: Edge.Set
    @inlinable public init(edges: Edge.Set = .all) { self.edges = edges }
    public typealias AnimatableData = EmptyAnimatableData
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension _SafeAreaIgnoringLayout: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "edgesIgnoringSafeArea"])
        node.mod = _Mod(name: "edgesIgnoringSafeArea", args: ["edges": "\(edges.rawValue)"])
        node.add(content()); return node
    }
}
@frozen public struct _ForegroundStyleModifier2<S1: ShapeStyle, S2: ShapeStyle>: ViewModifier {
    public var primary: S1
    public var secondary: S2
    @inlinable public init(primary: S1, secondary: S2) { self.primary = primary; self.secondary = secondary }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension _ForegroundStyleModifier2: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "foregroundStyle"])
        var m = _Mod(name: "foregroundStyle"); if let c = primary as? Color { m.color = c }
        node.mod = m; node.add(content()); return node
    }
}
@frozen public struct _ForegroundStyleModifier3<S1: ShapeStyle, S2: ShapeStyle, S3: ShapeStyle>: ViewModifier {
    public var primary: S1
    public var secondary: S2
    public var tertiary: S3
    @inlinable public init(primary: S1, secondary: S2, tertiary: S3) {
        self.primary = primary; self.secondary = secondary; self.tertiary = tertiary
    }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension _ForegroundStyleModifier3: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "foregroundStyle"])
        var m = _Mod(name: "foregroundStyle"); if let c = primary as? Color { m.color = c }
        node.mod = m; node.add(content()); return node
    }
}
@frozen public struct _SymbolEffectsRemovedModifier: ViewModifier {
    @usableFromInline var isEnabled: Bool
    @_alwaysEmitIntoClient init(isEnabled: Bool) { self.isEnabled = isEnabled }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension _SymbolEffectsRemovedModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "symbolEffectsRemoved"])
        node.mod = _Mod(name: "symbolEffectsRemoved", args: ["removed": isEnabled ? "1" : "0"])
        node.add(content()); return node
    }
}
@frozen public struct _IndefiniteSymbolEffectModifier: ViewModifier {
    @usableFromInline var config: Any
    @usableFromInline var options: SymbolEffectOptions
    @usableFromInline var isActive: Bool
    @_alwaysEmitIntoClient init<T: IndefiniteSymbolEffect & SymbolEffect>(effect: T, options: SymbolEffectOptions, isActive: Bool) {
        self.config = effect; self.options = options; self.isActive = isActive
    }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension _IndefiniteSymbolEffectModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "symbolEffect"])
        node.mod = _Mod(name: "symbolEffect", args: ["effect": "\(config)", "active": isActive ? "1" : "0"])
        node.add(content()); return node
    }
}

// ---- P27.3z+25: Apple ABI helper modifiers/trait keys for the second batch ---

@frozen public struct _MatchedGeometryEffect<ID: Hashable>: ViewModifier {
    public var id: ID
    public var namespace: Namespace.ID
    public var args: (properties: MatchedGeometryProperties, anchor: UnitPoint, isSource: Bool)
    @inlinable public init(id: ID, namespace: Namespace.ID, properties: MatchedGeometryProperties, anchor: UnitPoint, isSource: Bool) {
        self.id = id; self.namespace = namespace
        self.args = (properties: properties, anchor: anchor, isSource: isSource)
    }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension _MatchedGeometryEffect: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "matchedGeometryEffect"])
        var m = _Mod(name: "matchedGeometryEffect", args: ["id": "\\(id)", "isSource": args.isSource ? "1" : "0"])
        m.matchedID = "\\(id)"; m.matchedIsSource = args.isSource
        node.mod = m; node.add(content()); return node
    }
}

@frozen public struct _FlipForRTLEffect: ViewModifier {
    public var isEnabled: Bool
    @inlinable public init(isEnabled: Bool) { self.isEnabled = isEnabled }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension _FlipForRTLEffect: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "flipsForRightToLeftLayoutDirection"])
        node.mod = _Mod(name: "flipsForRightToLeftLayoutDirection", args: ["enabled": isEnabled ? "1" : "0"])
        node.add(content()); return node
    }
}

@frozen public struct _LayoutDirectionBehaviorEffect: ViewModifier {
    public var behavior: LayoutDirectionBehavior
    @inlinable public init(behavior: LayoutDirectionBehavior) { self.behavior = behavior }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension _LayoutDirectionBehaviorEffect: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "layoutDirectionBehavior"])
        node.mod = _Mod(name: "layoutDirectionBehavior", args: ["behavior": "\\(behavior)"])
        node.add(content()); return node
    }
}

@frozen public struct _GeometryGroupEffect: ViewModifier, Equatable {
    @inlinable public init() {}
    public static func == (a: _GeometryGroupEffect, b: _GeometryGroupEffect) -> Bool { return true }
    public typealias AnimatableData = EmptyAnimatableData
    public typealias Body = Never
}
extension _GeometryGroupEffect: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "geometryGroup"])
        node.mod = _Mod(name: "geometryGroup", args: ["group": "1"])
        node.add(content()); return node
    }
}

@frozen public struct _LuminanceToAlphaEffect: ViewModifier, Equatable {
    @inlinable public init() {}
    public static func == (a: _LuminanceToAlphaEffect, b: _LuminanceToAlphaEffect) -> Bool { return true }
    public typealias AnimatableData = EmptyAnimatableData
    public typealias Body = Never
}
extension _LuminanceToAlphaEffect: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "luminanceToAlpha"])
        node.mod = _Mod(name: "luminanceToAlpha", args: ["on": "1"])
        node.add(content()); return node
    }
}

@frozen public struct _EnvironmentBackgroundStyleModifier<S: ShapeStyle>: ViewModifier {
    @usableFromInline var style: S
    @inlinable init(style: S) { self.style = style }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension _EnvironmentBackgroundStyleModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "backgroundStyle"])
        var m = _Mod(name: "backgroundStyle", args: ["style": "\\(S.self)"])
        if let c = style as? Color { m.color = c }
        node.mod = m; node.add(content()); return node
    }
}

@frozen public struct _GridAnchorModifier: ViewModifier {
    @usableFromInline var anchor: UnitPoint
    @inlinable init(anchor: UnitPoint) { self.anchor = anchor }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension _GridAnchorModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "gridCellAnchor"])
        node.mod = _Mod(name: "gridCellAnchor", args: ["x": "\\(anchor.x)", "y": "\\(anchor.y)"])
        node.add(content()); return node
    }
}

@frozen public struct _GridCellSizeModifier: ViewModifier {
    @usableFromInline var count: Int
    @usableFromInline var axis: Axis
    @inlinable init(count: Int, axis: Axis) { self.count = count; self.axis = axis }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension _GridCellSizeModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "gridCellColumns"])
        node.mod = _Mod(name: "gridCellColumns", args: ["count": "\\(count)"])
        node.add(content()); return node
    }
}

@frozen public struct _GridAlignmentModifier: ViewModifier {
    @usableFromInline var alignment: AlignmentKey
    @inlinable init(alignment: AlignmentKey) { self.alignment = alignment }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension _GridAlignmentModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "gridColumnAlignment"])
        node.mod = _Mod(name: "gridColumnAlignment", args: ["guide": "center"])
        node.add(content()); return node
    }
}

@frozen public struct _GridUnsizedAxesModifier: ViewModifier {
    @usableFromInline var axes: Axis.Set
    @inlinable init(axes: Axis.Set) { self.axes = axes }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension _GridUnsizedAxesModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "gridCellUnsizedAxes"])
        node.mod = _Mod(name: "gridCellUnsizedAxes", args: ["axes": "\\(axes.rawValue)"])
        node.add(content()); return node
    }
}

// trait keys (Apple ABI)
public struct ListRowBackgroundTraitKey: _ViewTraitKey { public static var defaultValue: Any? { return nil } }
public struct ListItemTintTraitKey: _ViewTraitKey { public static var defaultValue: ListItemTint? { return nil } }
public struct PreviewLayoutTraitKey: _ViewTraitKey { public static var defaultValue: PreviewLayout? { return nil } }
public struct PreviewDeviceTraitKey: _ViewTraitKey { public static var defaultValue: PreviewDevice? { return nil } }
public struct PreviewDisplayNameTraitKey: _ViewTraitKey { public static var defaultValue: String? { return nil } }
public struct PreviewContextTraitKey: _ViewTraitKey { public static var defaultValue: Any? { return nil } }
public struct IsDeleteDisabledTraitKey: _ViewTraitKey { public static var defaultValue: Bool { return false } }
public struct IsMoveDisabledTraitKey: _ViewTraitKey { public static var defaultValue: Bool { return false } }
public struct ItemProviderTraitKey: _ViewTraitKey { public static var defaultValue: Any? { return nil } }
public struct TypeSelectEquivalentKey: _ViewTraitKey { public static var defaultValue: String? { return nil } }

// ---- P27.3z+24: Apple ABI helper types for id/tag/alignment/containerShape ---
// ---- P27.3z+24: Apple ABI helper types for id/tag/alignment/containerShape ---

@frozen public struct _ContainerShapeModifier<Shape: InsettableShape>: ViewModifier {
    public var shape: Shape
    @inlinable public init(shape: Shape) { self.shape = shape }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension _ContainerShapeModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "containerShape"])
        var m = _Mod(name: "containerShape"); m.shapeValue = shape
        node.mod = m; node.add(content()); return node
    }
}

@frozen public struct _AlignmentWritingModifier: ViewModifier {
    public let key: AlignmentKey
    @usableFromInline let computeValue: (ViewDimensions) -> CGFloat
    @inlinable init(key: AlignmentKey, computeValue: @escaping (ViewDimensions) -> CGFloat) {
        self.key = key; self.computeValue = computeValue
    }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension _AlignmentWritingModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "alignmentGuide"])
        var m = _Mod(name: "alignmentGuide", args: ["guide": "\(key.id)"])
        m.alignmentGuideClosure = computeValue
        node.mod = m; node.add(content()); return node
    }
}

@frozen public struct _PreferenceTransformModifier<Key: PreferenceKey>: ViewModifier {
    public var transform: (inout Key.Value) -> Void
    @inlinable public init(key: Key.Type = Key.self, transform: @escaping (inout Key.Value) -> Void) {
        self.transform = transform
    }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension _PreferenceTransformModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "transformPreference"])
        node.mod = _Mod(name: "transformPreference"); node.add(content()); return node
    }
}

@frozen public struct _ValueActionModifier<Value>: ViewModifier {
    public var value: Value
    public var action: (Value) -> Void
    @inlinable public init(value: Value, action: @escaping (Value) -> Void) {
        self.value = value; self.action = action
    }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension _ValueActionModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "onChange"])
        var m = _Mod(name: "onChange"); m.onChangeAction = { self.action(self.value) }
        node.mod = m; node.add(content()); return node
    }
}

@frozen public struct IDView<Content, ID>: View where Content: View, ID: Hashable {
    @usableFromInline var content: Content
    @usableFromInline var id: ID
    @inlinable init(_ content: Content, id: ID) { self.content = content; self.id = id }
    public var body: Never { fatalError() }
    public typealias Body = Never
}
extension IDView: _SwiftUIViewNode {
    func _makeNode() -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "id"])
        node.mod = _Mod(name: "id", args: ["id": "\(id)"])
        node.add(_renderAny(content)); return node
    }
}

public struct _LayoutTrait<K: LayoutValueKey>: _ViewTraitKey {
    public static var defaultValue: K.Value { return K.defaultValue }
    public typealias Value = K.Value
}

// ---- P27.3z+20: Apple ABI modifier helper types ---------------------------

@frozen public struct _MaskAlignmentEffect<Mask: View>: ViewModifier {
    public var alignment: Alignment
    public var mask: Mask
    public init(alignment: Alignment, mask: Mask) { self.mask = mask; self.alignment = alignment }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension _MaskAlignmentEffect: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "mask"])
        node.mod = _Mod(name: "mask", builder: { _renderAny(mask) })
        node.add(content())
        return node
    }
}

@usableFromInline
struct SafeAreaPaddingModifier: ViewModifier {
    @usableFromInline var edges: Edge.Set
    @usableFromInline var insets: EdgeInsets?
    @usableFromInline init(edges: Edge.Set, insets: EdgeInsets?) { self.edges = edges; self.insets = insets }
    @usableFromInline typealias Body = Never
    @usableFromInline func body(content: SafeAreaPaddingModifier.Content) -> Never { fatalError() }
}
extension SafeAreaPaddingModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let edgeMask = Int(edges.rawValue)
        let ins = insets ?? EdgeInsets()
        let len = ins.top
        let node = _VNode(kind: "Modified", props: ["mod": "safeAreaPadding"])
        node.mod = _Mod(name: "safeAreaPadding", args: ["edges": "\(edgeMask)", "length": "\(len)"])
        node.add(content())
        return node
    }
}

@frozen public struct _SafeAreaRegionsIgnoringLayout: ViewModifier {
    public var regions: SafeAreaRegions
    public var edges: Edge.Set
    @inlinable public init(regions: SafeAreaRegions, edges: Edge.Set) {
        self.regions = regions; self.edges = edges
    }
    public typealias AnimatableData = EmptyAnimatableData
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension _SafeAreaRegionsIgnoringLayout: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "ignoresSafeArea"])
        node.mod = _Mod(name: "ignoresSafeArea", args: ["edges": "\(edges.rawValue)", "regions": "\(regions.rawValue)"])
        node.add(content())
        return node
    }
}

// ---- P27.3z+25: Text speech/typesetting helpers ----------------------------
extension Text {
    public func speechAnnouncementsQueued(_ value: Bool = true) -> Text { return self }
    public func speechSpellsOutCharacters(_ value: Bool = true) -> Text { return self }
    public func typesettingLanguage(_ language: Locale.Language, isEnabled: Bool = true) -> Text { return self }
}

// ---- P27.3z+26: Apple ABI helper modifiers/trait keys for styles & prefs ----

@frozen public struct _TransactionModifier: ViewModifier {
    public var transform: (inout Transaction) -> Void
    @inlinable public init(transform: @escaping (inout Transaction) -> Void) { self.transform = transform }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension _TransactionModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "transaction"])
        var m = _Mod(name: "transaction"); m.transactionClosure = transform
        node.mod = m; node.add(content()); return node
    }
}

@frozen public struct _AnchorWritingModifier<AnchorValue, Key: PreferenceKey>: ViewModifier {
    public var anchor: Anchor<AnchorValue>.Source
    public var transform: (Anchor<AnchorValue>) -> Key.Value
    @inlinable public init(anchor: Anchor<AnchorValue>.Source, transform: @escaping (Anchor<AnchorValue>) -> Key.Value) {
        self.anchor = anchor; self.transform = transform
    }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension _AnchorWritingModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "anchorPreference"])
        node.mod = _Mod(name: "anchorPreference", args: ["key": "\(Key.self)"]); node.add(content()); return node
    }
}

@frozen public struct _OverlayPreferenceModifier<Key: PreferenceKey, Overlay: View>: ViewModifier {
    public var transform: (Key.Value) -> Overlay
    public var alignment: Alignment
    @inlinable public init(alignment: Alignment, @ViewBuilder transform: @escaping (Key.Value) -> Overlay) {
        self.transform = transform; self.alignment = alignment
    }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension _OverlayPreferenceModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "overlayPreferenceValue"])
        var m = _Mod(name: "overlayPreferenceValue", args: ["key": "\(Key.self)"])
        m.prefKey = "\(Key.self)"; m.prefDefault = Key.defaultValue
        m.prefTransform = { acc, v in acc = _renderAny(transform(v as! Key.Value)) }
        node.mod = m; node.add(content()); return node
    }
}

@frozen public struct _BackgroundPreferenceModifier<Key: PreferenceKey, Overlay: View>: ViewModifier {
    public var transform: (Key.Value) -> Overlay
    public var alignment: Alignment
    @inlinable public init(alignment: Alignment, @ViewBuilder transform: @escaping (Key.Value) -> Overlay) {
        self.transform = transform; self.alignment = alignment
    }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension _BackgroundPreferenceModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "backgroundPreferenceValue"])
        var m = _Mod(name: "backgroundPreferenceValue", args: ["key": "\(Key.self)"])
        m.prefKey = "\(Key.self)"; m.prefDefault = Key.defaultValue
        m.prefTransform = { acc, v in acc = _renderAny(transform(v as! Key.Value)) }
        node.mod = m; node.add(content()); return node
    }
}

@frozen public struct _AccessibilityIgnoresInvertColorsViewModifier: ViewModifier {
    public var active: Bool
    @inlinable public init(active: Bool) { self.active = active }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension _AccessibilityIgnoresInvertColorsViewModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "accessibilityIgnoresInvertColors"])
        node.mod = _Mod(name: "accessibilityIgnoresInvertColors", args: ["active": active ? "1" : "0"])
        node.add(content()); return node
    }
}

public struct TouchBarItemPresenceTraitKey: _ViewTraitKey { public static var defaultValue: Any? { return nil } }
public struct TouchBarItemPrincipalTraitKey: _ViewTraitKey { public static var defaultValue: Bool { return false } }
