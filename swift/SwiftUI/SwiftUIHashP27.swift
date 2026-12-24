// P27.3z+14: explicit Hashable hash(into:)/hashValue for SwiftUI/SwiftUICore
// value types whose synthesized members do not surface in the symbol graph.

extension AccessibilityAdjustmentDirection {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension AccessibilityChildBehavior {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension AccessibilityLabeledPairRole {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension AccessibilityZoomGestureAction.Direction {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension AdaptableTabBarPlacement {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension AlternatingRowBackgroundBehavior {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension AnimationCompletionCriteria {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension BadgeProminence {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension ContainerBackgroundPlacement {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension DropOperation {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension FrameResizeDirection.Set {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension KeyPress.Result {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension MenuOrder {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension MoveCommandDirection {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension NavigationSplitViewColumn {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension PencilPreferredAction {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension ScenePhase {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension ScrollAnchorRole {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension ScrollTransitionPhase {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension SidebarRowSize {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension SpatialEventCollection.Event.Kind {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension SpatialEventCollection.Event.Phase {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension SpatialEventCollection.Event {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension SpringLoadingBehavior {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension TabBarPlacement {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension TabPlacement {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension TabRole {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension TableColumnAlignment {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension TextSelectionAffinity {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension WindowLevel {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension WritingToolsBehavior {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension BackgroundProminence {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension ColorRenderingMode {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension CoordinateSpace {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension Font.Leading {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension Font.Weight {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension Font.Width {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension Gradient.ColorSpace {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension HorizontalDirection.Set {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension Image.DynamicRange {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension Image.Interpolation {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension Image.ResizingMode {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension Image.Scale {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension Image.TemplateRenderingMode {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension RoundedCornerStyle {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension Shader.UsageType {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension SymbolVariants {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension Text.Case {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension Text.LineStyle {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension Text.Scale {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension Text.TruncationMode {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension TransitionPhase {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}

extension SimultaneousGesture.Value where First.Value: Hashable, Second.Value: Hashable {
    public func hash(into hasher: inout Hasher) { hasher.combine(first); hasher.combine(second) }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension Text {
    public static func != (lhs: Text, rhs: Text) -> Bool { return !(lhs == rhs) }
}
extension Image {
    public static func != (lhs: Image, rhs: Image) -> Bool { return !(lhs == rhs) }
}

