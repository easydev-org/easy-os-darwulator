// P27.3z+8: remaining public members referenced by Apple's SwiftUI / SwiftUICore
// interfaces (ShapeStyle `in(_:)`, Anchor.Source points, Angle/EdgeInsets math,
// Image.Orientation, OpenURLAction.Result, ScrollTransitionConfiguration.Threshold,
// SensoryFeedback.Flexibility, SpatialEventCollection.Event.InputDevicePose,
// style factories, timeline schedule statics, ...).

// ---- ShapeStyle.in(_:) -----------------------------------------------------

public struct _AnchoredShapeStyle<S: ShapeStyle>: ShapeStyle {
    public var style: S
    public var bounds: CGRect
    public init(style: S, bounds: CGRect) { self.style = style; self.bounds = bounds }
    public typealias Resolved = S.Resolved
    public func _apply(to shape: inout _ShapeStyle_Shape) { style._apply(to: &shape) }
    public static func _apply(to type: inout _ShapeStyle_ShapeType) { S._apply(to: &type) }
    public func resolve(in environment: EnvironmentValues) -> S.Resolved { return style.resolve(in: environment) }
}
extension ShapeStyle {
    public func `in`(_ rect: CGRect) -> some ShapeStyle {
        return _AnchoredShapeStyle(style: self, bounds: rect)
    }
}

// ---- Anchor.Source points --------------------------------------------------

extension Anchor.Source where Value == CGPoint {
    public static var topLeading: Anchor<CGPoint>.Source { return Anchor<CGPoint>.Source(CGPoint.zero) }
    public static var top: Anchor<CGPoint>.Source { return Anchor<CGPoint>.Source(CGPoint.zero) }
    public static var topTrailing: Anchor<CGPoint>.Source { return Anchor<CGPoint>.Source(CGPoint.zero) }
    public static var leading: Anchor<CGPoint>.Source { return Anchor<CGPoint>.Source(CGPoint.zero) }
    public static var trailing: Anchor<CGPoint>.Source { return Anchor<CGPoint>.Source(CGPoint.zero) }
    public static var bottomLeading: Anchor<CGPoint>.Source { return Anchor<CGPoint>.Source(CGPoint.zero) }
    public static var bottom: Anchor<CGPoint>.Source { return Anchor<CGPoint>.Source(CGPoint.zero) }
    public static var bottomTrailing: Anchor<CGPoint>.Source { return Anchor<CGPoint>.Source(CGPoint.zero) }
}
extension Anchor.Source {
    public static func unitPoint(_ point: UnitPoint) -> Anchor<Value>.Source { return Anchor<Value>.Source(point) }
}

// ---- Angle / EdgeInsets arithmetic -----------------------------------------

extension Angle {
    public static func + (lhs: Angle, rhs: Angle) -> Angle { return Angle(radians: lhs.radians + rhs.radians) }
    public static func += (lhs: inout Angle, rhs: Angle) { lhs.radians += rhs.radians }
    public static func - (lhs: Angle, rhs: Angle) -> Angle { return Angle(radians: lhs.radians - rhs.radians) }
    public static func -= (lhs: inout Angle, rhs: Angle) { lhs.radians -= rhs.radians }
    public static prefix func - (angle: Angle) -> Angle { return Angle(radians: -angle.radians) }
    public static func * (lhs: Angle, rhs: Double) -> Angle { return Angle(radians: lhs.radians * rhs) }
    public static func *= (lhs: inout Angle, rhs: Double) { lhs.radians *= rhs }
    public static func / (lhs: Angle, rhs: Double) -> Angle { return Angle(radians: lhs.radians / rhs) }
    public static func /= (lhs: inout Angle, rhs: Double) { lhs.radians /= rhs }
    public var magnitude: Double { return abs(radians) }
    public mutating func negate() { radians = -radians }
}
extension EdgeInsets {
    public static func + (lhs: EdgeInsets, rhs: EdgeInsets) -> EdgeInsets {
        return EdgeInsets(top: lhs.top + rhs.top, leading: lhs.leading + rhs.leading, bottom: lhs.bottom + rhs.bottom, trailing: lhs.trailing + rhs.trailing)
    }
    public static func += (lhs: inout EdgeInsets, rhs: EdgeInsets) {
        lhs = lhs + rhs
    }
    public static func - (lhs: EdgeInsets, rhs: EdgeInsets) -> EdgeInsets {
        return EdgeInsets(top: lhs.top - rhs.top, leading: lhs.leading - rhs.leading, bottom: lhs.bottom - rhs.bottom, trailing: lhs.trailing - rhs.trailing)
    }
    public static func -= (lhs: inout EdgeInsets, rhs: EdgeInsets) { lhs = lhs - rhs }
    public static prefix func - (insets: EdgeInsets) -> EdgeInsets {
        return EdgeInsets(top: -insets.top, leading: -insets.leading, bottom: -insets.bottom, trailing: -insets.trailing)
    }
    public static func * (lhs: EdgeInsets, rhs: CGFloat) -> EdgeInsets {
        return EdgeInsets(top: lhs.top * rhs, leading: lhs.leading * rhs, bottom: lhs.bottom * rhs, trailing: lhs.trailing * rhs)
    }
    public static func *= (lhs: inout EdgeInsets, rhs: CGFloat) { lhs = lhs * rhs }
    public static func / (lhs: EdgeInsets, rhs: CGFloat) -> EdgeInsets {
        return EdgeInsets(top: lhs.top / rhs, leading: lhs.leading / rhs, bottom: lhs.bottom / rhs, trailing: lhs.trailing / rhs)
    }
    public static func /= (lhs: inout EdgeInsets, rhs: CGFloat) { lhs = lhs / rhs }
}

// ---- Image.Orientation / DynamicRange.constrainedHigh ----------------------

extension Image {
    public enum Orientation: UInt8, CaseIterable, Sendable {
        case up, upMirrored, down, downMirrored, left, leftMirrored, right, rightMirrored
    }
    public static let constrainedHighDynamicRange = DynamicRange(rawValue: 3)
}
extension Image.DynamicRange {
    public static let constrainedHigh = Image.DynamicRange(rawValue: 3)
}

// ---- OpenURLAction.Result --------------------------------------------------

extension OpenURLAction {
    public struct Result {
        var kind: String
        public static let handled = Result(kind: "handled")
        public static let discarded = Result(kind: "discarded")
        public static let systemAction = Result(kind: "systemAction")
        public static func systemAction(_ url: URL?) -> Result { return Result(kind: "systemAction") }
    }
}

// ---- ScrollTransitionConfiguration -----------------------------------------

extension ScrollTransitionConfiguration {
    public struct Threshold {
        var value: Double
        public static var centered: Threshold { return Threshold(value: 0) }
        public static var visible: Threshold { return Threshold(value: 1) }
        public static func visible(_ amount: Double) -> Threshold { return Threshold(value: amount) }
    }
    public static var interactive: ScrollTransitionConfiguration { return ScrollTransitionConfiguration() }
    public static func interactive(timingCurve: UnitCurve) -> ScrollTransitionConfiguration { return ScrollTransitionConfiguration() }
    public func threshold(_ threshold: ScrollTransitionConfiguration.Threshold) -> ScrollTransitionConfiguration { return self }
}

// ---- SensoryFeedback -------------------------------------------------------

extension SensoryFeedback {
    public struct Flexibility: Hashable, Sendable {
        var rawValue: Int
        public static let rigid = Flexibility(rawValue: 0)
        public static let soft = Flexibility(rawValue: 1)
        public static let solid = Flexibility(rawValue: 2)
    }
    public static func impact(flexibility: Flexibility, intensity: Double = 1) -> SensoryFeedback { return .impact }
}

// ---- SpatialEventCollection.Event ------------------------------------------

extension SpatialEventCollection.Event {
    public var timestamp: Double { return 0 }
    public struct InputDevicePose: Equatable, Hashable, Sendable {
        public var altitude: Angle
        public var azimuth: Angle
        public init(altitude: Angle = .zero, azimuth: Angle = .zero) { self.altitude = altitude; self.azimuth = azimuth }
        public static func == (a: InputDevicePose, b: InputDevicePose) -> Bool { return a.altitude == b.altitude && a.azimuth == b.azimuth }
    }
}

// ---- Style / placement factories -------------------------------------------

extension AccessibilitySystemRotor {
    public static func links(visited: Bool) -> AccessibilitySystemRotor { return AccessibilitySystemRotor() }
}
extension TableColumnAlignment {
    public static func numeric(_ locale: Locale? = nil) -> TableColumnAlignment { return TableColumnAlignment(rawValue: 4) }
}
extension ToolbarPlacement {
    public static func accessoryBar(id: String) -> ToolbarPlacement { return ToolbarPlacement(rawValue: 20) }
}
extension PointerStyle {
    public static func image(_ image: Image, hotSpot: UnitPoint = .center) -> PointerStyle { return PointerStyle() }
    public static func columnResize(directions: HorizontalDirection.Set) -> PointerStyle { return PointerStyle() }
    public static func rowResize(directions: VerticalDirection.Set) -> PointerStyle { return PointerStyle() }
    public static func frameResize(position: FrameResizePosition, directions: FrameResizeDirection.Set) -> PointerStyle { return PointerStyle() }
}
extension ListItemTint {
    public static func preferred(_ tint: Color?) -> ListItemTint { return ListItemTint(rawValue: 3) }
}
extension BorderedListStyle {
    public static func bordered(alternatesRowBackgrounds: Bool) -> BorderedListStyle { return BorderedListStyle() }
}
extension ListStyle where Self == BorderedListStyle {
    public static func bordered(alternatesRowBackgrounds: Bool) -> BorderedListStyle { return BorderedListStyle() }
}
extension BorderedTableStyle {
    public static func bordered(alternatesRowBackgrounds: Bool) -> BorderedTableStyle { return BorderedTableStyle() }
}
extension TableStyle where Self == BorderedTableStyle {
    public static func bordered(alternatesRowBackgrounds: Bool) -> BorderedTableStyle { return BorderedTableStyle() }
}
extension WindowToolbarStyle where Self == UnifiedWindowToolbarStyle {
    public static func unified(showsTitle: Bool) -> UnifiedWindowToolbarStyle { return UnifiedWindowToolbarStyle() }
}
extension WindowToolbarStyle where Self == UnifiedCompactWindowToolbarStyle {
    public static func unifiedCompact(showsTitle: Bool) -> UnifiedCompactWindowToolbarStyle { return UnifiedCompactWindowToolbarStyle() }
}
extension UnifiedWindowToolbarStyle {
    public static func unified(showsTitle: Bool) -> UnifiedWindowToolbarStyle { return UnifiedWindowToolbarStyle() }
}
extension UnifiedCompactWindowToolbarStyle {
    public static func unifiedCompact(showsTitle: Bool) -> UnifiedCompactWindowToolbarStyle { return UnifiedCompactWindowToolbarStyle() }
}
extension NavigationTransition where Self == AutomaticNavigationTransition {
    public static var automatic: AutomaticNavigationTransition { return AutomaticNavigationTransition() }
}
extension WindowBackgroundShapeStyle {
    public static var windowBackground: WindowBackgroundShapeStyle { return WindowBackgroundShapeStyle() }
}
extension TextSelectability where Self == EnabledTextSelectability {
    public static var enabled: EnabledTextSelectability { return EnabledTextSelectability() }
}
extension EnabledTextSelectability {
    public static var enabled: EnabledTextSelectability { return EnabledTextSelectability() }
}
extension EveryMinuteTimelineSchedule {
    public static var everyMinute: EveryMinuteTimelineSchedule { return EveryMinuteTimelineSchedule() }
}
extension TimelineSchedule {
    public typealias Mode = TimelineScheduleMode
}
extension CoordinateSpaceProtocol where Self == NamedCoordinateSpace {
    public static var scrollView: NamedCoordinateSpace { return NamedCoordinateSpace(name: "scrollView") }
    public static func scrollView(axis: Axis) -> Self { return NamedCoordinateSpace(name: "scrollView") }
}
extension NamedCoordinateSpace {
    public static var scrollView: NamedCoordinateSpace { return NamedCoordinateSpace(name: "scrollView") }
    public static func scrollView(axis: Axis) -> NamedCoordinateSpace { return NamedCoordinateSpace(name: "scrollView") }
}
extension GraphicsContext.Shading {
    public static func meshGradient(_ mesh: MeshGradient) -> GraphicsContext.Shading { return .color(.clear) }
}
extension ShaderLibrary {
    public static func bundle(_ bundle: NSBundle) -> ShaderLibrary { return ShaderLibrary() }
}
extension Shader {
    public func resolve(in environment: EnvironmentValues) -> Never { fatalError() }
}
extension ContentUnavailableView where Label == SearchUnavailableContent.Label, Description == SearchUnavailableContent.Description, Actions == SearchUnavailableContent.Actions {
    public static var search: ContentUnavailableView<SearchUnavailableContent.Label, SearchUnavailableContent.Description, SearchUnavailableContent.Actions> {
        return ContentUnavailableView(label: { SearchUnavailableContent.Label() }, description: { SearchUnavailableContent.Description() }, actions: { SearchUnavailableContent.Actions() })
    }
}
extension ContentUnavailableView {
    public static func search(text: String) -> ContentUnavailableView<Label, Description, Actions> { fatalError() }
}

// ---- Misc typealiases / nested types ---------------------------------------

extension DatePicker {
    public typealias Components = DatePickerComponents
}
extension NSViewRepresentable {
    public typealias LayoutOptions = _PlatformViewRepresentableLayoutOptions
}
extension NSViewControllerRepresentable {
    public typealias LayoutOptions = _PlatformViewRepresentableLayoutOptions
}
public struct _PlatformViewRepresentableLayoutOptions: OptionSet, Sendable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
}
extension OpenWindowAction {
    public struct SharingBehavior: Hashable, Sendable {
        var rawValue: Int
        public static let requested = SharingBehavior(rawValue: 0)
        public static let required = SharingBehavior(rawValue: 1)
    }
}
extension TabViewCustomization {
    public mutating func resetSectionOrder(for sectionID: String) {}
}
extension Binding where Value: Identifiable {
    public typealias ID = Value.ID
}
extension Bindable where Value: Identifiable {
    public typealias ID = Value.ID
}
extension Binding where Value: MutableCollection {
    public typealias Indices = Value.Indices
}
extension HorizontalDirection {
    public struct Set: OptionSet, Sendable {
        public let rawValue: Int8
        public init(rawValue: Int8) { self.rawValue = rawValue }
        public static let leading = Set(rawValue: 1 << 0)
        public static let trailing = Set(rawValue: 1 << 1)
        public static let all: Set = [.leading, .trailing]
    }
}
extension VerticalDirection {
    public struct Set: OptionSet, Sendable {
        public let rawValue: Int8
        public init(rawValue: Int8) { self.rawValue = rawValue }
        public static let up = Set(rawValue: 1 << 0)
        public static let down = Set(rawValue: 1 << 1)
        public static let all: Set = [.up, .down]
    }
}
extension FrameResizeDirection {
    public struct Set: OptionSet, Sendable {
        public let rawValue: Int8
        public init(rawValue: Int8) { self.rawValue = rawValue }
        public static let inward = Set(rawValue: 1 << 0)
        public static let outward = Set(rawValue: 1 << 1)
        public static let all: Set = [.inward, .outward]
    }
}
extension SearchSuggestionsPlacement {
    public struct Set: OptionSet, Sendable {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
        public static let content = Set(rawValue: 1 << 0)
        public static let menu = Set(rawValue: 1 << 1)
    }
}
extension View {
    public func equatable() -> EquatableView<Self> where Self: Equatable { return EquatableView(content: self) }
}
extension Section where Parent: View, Content: View, Footer: View {
    public func collapsible(_ collapsible: Bool) -> some View { return self }
}
extension ButtonBorderShape {
    public func path(in rect: CGRect) -> Path { var p = Path(); p.addRect(rect); return p }
}
extension ButtonBorderShape: Shape {
    public typealias Body = _ShapeView<ButtonBorderShape, ForegroundStyle>
    public typealias AnimatableData = EmptyAnimatableData
    public typealias InsetShape = ButtonBorderShape
    public static var role: ShapeRole { return .fill }
    public func inset(by amount: CGFloat) -> ButtonBorderShape { return self }
}
extension Capsule {
    public typealias InsetShape = Capsule
}
extension Circle {
    public typealias InsetShape = Circle
}
extension Ellipse {
    public typealias InsetShape = Ellipse
}
extension RoundedRectangle {
    public typealias InsetShape = RoundedRectangle
}
extension ContainerRelativeShape {
    public typealias InsetShape = ContainerRelativeShape
}
extension UnevenRoundedRectangle {
    public typealias InsetShape = UnevenRoundedRectangle
    public typealias AnimatableData = RectangleCornerRadii.AnimatableData
}
extension StrokeStyle {
    public typealias AnimatableData = AnimatablePair<CGFloat, AnimatablePair<CGFloat, AnimatablePair<CGFloat, CGFloat>>>
}
extension EmptyVisualEffect {
    public typealias AnimatableData = EmptyAnimatableData
}
extension Font.TextStyle {
    public typealias AllCases = [Font.TextStyle]
}
extension AccessibilityHeadingLevel {
    public typealias RawValue = UInt
}
extension FocusInteractions {
    public typealias RawValue = Int
}
extension GestureMask {
    public typealias RawValue = UInt32
}
extension KeyPress.Phases {
    public typealias RawValue = Int
}
extension FrameResizeDirection {
    public typealias AllCases = [FrameResizeDirection]
    public typealias RawValue = Int8
}
extension FrameResizePosition {
    public typealias AllCases = [FrameResizePosition]
    public typealias RawValue = Int8
}
extension InterfaceOrientation {
    public typealias AllCases = [InterfaceOrientation]
    public typealias ID = String
}
extension HorizontalDirection {
    public typealias AllCases = [HorizontalDirection]
    public typealias RawValue = Int8
}
extension VerticalDirection {
    public typealias AllCases = [VerticalDirection]
    public typealias RawValue = Int8
}
extension Visibility {
    public typealias AllCases = [Visibility]
}
extension TextAlignment {
    public typealias AllCases = [TextAlignment]
}
extension ColorScheme {
    public typealias AllCases = [ColorScheme]
}
extension ColorSchemeContrast {
    public typealias AllCases = [ColorSchemeContrast]
}
extension ControlActiveState {
    public typealias AllCases = [ControlActiveState]
}
extension ControlSize {
    public typealias AllCases = [ControlSize]
}
extension ContentMode {
    public typealias AllCases = [ContentMode]
}
extension ContentSizeCategory {
    public typealias AllCases = [ContentSizeCategory]
}
extension DynamicTypeSize {
    public typealias AllCases = [DynamicTypeSize]
}
extension LayoutDirection {
    public typealias AllCases = [LayoutDirection]
}
extension HorizontalEdge {
    public typealias AllCases = [HorizontalEdge]
}
extension VerticalEdge {
    public typealias AllCases = [VerticalEdge]
}
extension Image.Orientation {
    public typealias AllCases = [Image.Orientation]
    public typealias RawValue = UInt8
}
extension AnimationTimelineSchedule.Entries {
    public typealias Iterator = AnimationTimelineSchedule.Entries
}
extension PeriodicTimelineSchedule.Entries {
    public typealias Iterator = PeriodicTimelineSchedule.Entries
}
extension EveryMinuteTimelineSchedule.Entries {
    public typealias Iterator = EveryMinuteTimelineSchedule.Entries
}
extension LocalizedStringKey.StringInterpolation {
    public typealias StringLiteralType = String
}
extension OpenURLAction.Result {
    public static let discarded2 = OpenURLAction.Result(kind: "discarded2")
}

extension PrimitiveButtonStyle where Self == BorderedProminentButtonStyle {
    public static var borderedProminent: BorderedProminentButtonStyle { return BorderedProminentButtonStyle() }
}
