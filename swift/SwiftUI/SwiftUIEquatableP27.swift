// P27.3z+7: explicit `==` for SwiftUI/SwiftUICore value types whose synthesized
// Equatable conformance does not surface a public `static func ==` symbol.
// Apple's swiftinterface declares `==` explicitly for each of these types.


private func _dwDeepEqual(_ a: Any, _ b: Any) -> Bool {
    let ma = Mirror(reflecting: a), mb = Mirror(reflecting: b)
    if ma.displayStyle != mb.displayStyle { return false }
    if ma.displayStyle == .enum {
        return String(describing: a) == String(describing: b)
    }
    if ma.children.count == 0 && mb.children.count == 0 {
        return String(describing: a) == String(describing: b)
    }
    var ia = ma.children.makeIterator(), ib = mb.children.makeIterator()
    while true {
        let ca = ia.next(), cb = ib.next()
        if ca == nil && cb == nil { return true }
        guard let ca = ca, let cb = cb else { return false }
        if !_dwDeepEqual(ca.value, cb.value) { return false }
    }
}

extension AccessibilityActionCategory {
    public static func == (a: AccessibilityActionCategory, b: AccessibilityActionCategory) -> Bool { return _dwDeepEqual(a, b) }
}
extension AccessibilityActionKind {
    public static func == (a: AccessibilityActionKind, b: AccessibilityActionKind) -> Bool { return _dwDeepEqual(a, b) }
}
extension AccessibilityAdjustmentDirection {
    public static func == (a: AccessibilityAdjustmentDirection, b: AccessibilityAdjustmentDirection) -> Bool { return _dwDeepEqual(a, b) }
}
extension AccessibilityChildBehavior {
    public static func == (a: AccessibilityChildBehavior, b: AccessibilityChildBehavior) -> Bool { return _dwDeepEqual(a, b) }
}
extension AccessibilityLabeledPairRole {
    public static func == (a: AccessibilityLabeledPairRole, b: AccessibilityLabeledPairRole) -> Bool { return _dwDeepEqual(a, b) }
}
extension AccessibilityZoomGestureAction.Direction {
    public static func == (a: AccessibilityZoomGestureAction.Direction, b: AccessibilityZoomGestureAction.Direction) -> Bool { return _dwDeepEqual(a, b) }
}
extension AdaptableTabBarPlacement {
    public static func == (a: AdaptableTabBarPlacement, b: AdaptableTabBarPlacement) -> Bool { return _dwDeepEqual(a, b) }
}
extension AlternatingRowBackgroundBehavior {
    public static func == (a: AlternatingRowBackgroundBehavior, b: AlternatingRowBackgroundBehavior) -> Bool { return _dwDeepEqual(a, b) }
}
extension AnimationCompletionCriteria {
    public static func == (a: AnimationCompletionCriteria, b: AnimationCompletionCriteria) -> Bool { return _dwDeepEqual(a, b) }
}
extension BadgeProminence {
    public static func == (a: BadgeProminence, b: BadgeProminence) -> Bool { return _dwDeepEqual(a, b) }
}
extension ButtonBorderShape {
    public static func == (a: ButtonBorderShape, b: ButtonBorderShape) -> Bool { return _dwDeepEqual(a, b) }
}
extension ButtonRepeatBehavior {
    public static func == (a: ButtonRepeatBehavior, b: ButtonRepeatBehavior) -> Bool { return _dwDeepEqual(a, b) }
}
extension ButtonRole {
    public static func == (a: ButtonRole, b: ButtonRole) -> Bool { return _dwDeepEqual(a, b) }
}
extension ContainerBackgroundPlacement {
    public static func == (a: ContainerBackgroundPlacement, b: ContainerBackgroundPlacement) -> Bool { return _dwDeepEqual(a, b) }
}
extension DialogSeverity {
    public static func == (a: DialogSeverity, b: DialogSeverity) -> Bool { return _dwDeepEqual(a, b) }
}
extension DropOperation {
    public static func == (a: DropOperation, b: DropOperation) -> Bool { return _dwDeepEqual(a, b) }
}
extension FocusedValues {
    public static func == (a: FocusedValues, b: FocusedValues) -> Bool { return _dwDeepEqual(a, b) }
}
extension HandGestureShortcut {
    public static func == (a: HandGestureShortcut, b: HandGestureShortcut) -> Bool { return _dwDeepEqual(a, b) }
}
extension HoverPhase {
    public static func == (a: HoverPhase, b: HoverPhase) -> Bool { return _dwDeepEqual(a, b) }
}
extension InterfaceOrientation {
    public static func == (a: InterfaceOrientation, b: InterfaceOrientation) -> Bool { return _dwDeepEqual(a, b) }
}
extension KeyPress.Result {
    public static func == (a: KeyPress.Result, b: KeyPress.Result) -> Bool { return _dwDeepEqual(a, b) }
}
extension MenuActionDismissBehavior {
    public static func == (a: MenuActionDismissBehavior, b: MenuActionDismissBehavior) -> Bool { return _dwDeepEqual(a, b) }
}
extension MenuOrder {
    public static func == (a: MenuOrder, b: MenuOrder) -> Bool { return _dwDeepEqual(a, b) }
}
extension MoveCommandDirection {
    public static func == (a: MoveCommandDirection, b: MoveCommandDirection) -> Bool { return _dwDeepEqual(a, b) }
}
extension NavigationPath.CodableRepresentation {
    public static func == (a: NavigationPath.CodableRepresentation, b: NavigationPath.CodableRepresentation) -> Bool { return _dwDeepEqual(a, b) }
}
extension NavigationSplitViewColumn {
    public static func == (a: NavigationSplitViewColumn, b: NavigationSplitViewColumn) -> Bool { return _dwDeepEqual(a, b) }
}
extension NavigationSplitViewVisibility {
    public static func == (a: NavigationSplitViewVisibility, b: NavigationSplitViewVisibility) -> Bool { return _dwDeepEqual(a, b) }
}
extension PaletteSelectionEffect {
    public static func == (a: PaletteSelectionEffect, b: PaletteSelectionEffect) -> Bool { return _dwDeepEqual(a, b) }
}
extension PencilDoubleTapGestureValue {
    public static func == (a: PencilDoubleTapGestureValue, b: PencilDoubleTapGestureValue) -> Bool { return _dwDeepEqual(a, b) }
}
extension PencilHoverPose {
    public static func == (a: PencilHoverPose, b: PencilHoverPose) -> Bool { return _dwDeepEqual(a, b) }
}
extension PencilPreferredAction {
    public static func == (a: PencilPreferredAction, b: PencilPreferredAction) -> Bool { return _dwDeepEqual(a, b) }
}
extension PencilSqueezeGesturePhase {
    public static func == (a: PencilSqueezeGesturePhase, b: PencilSqueezeGesturePhase) -> Bool { return _dwDeepEqual(a, b) }
}
extension PresentationContentInteraction {
    public static func == (a: PresentationContentInteraction, b: PresentationContentInteraction) -> Bool { return _dwDeepEqual(a, b) }
}
extension PreviewPlatform {
    public static func == (a: PreviewPlatform, b: PreviewPlatform) -> Bool { return _dwDeepEqual(a, b) }
}
extension ScenePadding {
    public static func == (a: ScenePadding, b: ScenePadding) -> Bool { return _dwDeepEqual(a, b) }
}
extension ScenePhase {
    public static func == (a: ScenePhase, b: ScenePhase) -> Bool { return _dwDeepEqual(a, b) }
}
extension ScrollAnchorRole {
    public static func == (a: ScrollAnchorRole, b: ScrollAnchorRole) -> Bool { return _dwDeepEqual(a, b) }
}
extension ScrollIndicatorVisibility {
    public static func == (a: ScrollIndicatorVisibility, b: ScrollIndicatorVisibility) -> Bool { return _dwDeepEqual(a, b) }
}
extension ScrollInputBehavior {
    public static func == (a: ScrollInputBehavior, b: ScrollInputBehavior) -> Bool { return _dwDeepEqual(a, b) }
}
extension ScrollInputKind {
    public static func == (a: ScrollInputKind, b: ScrollInputKind) -> Bool { return _dwDeepEqual(a, b) }
}
extension ScrollTransitionPhase {
    public static func == (a: ScrollTransitionPhase, b: ScrollTransitionPhase) -> Bool { return _dwDeepEqual(a, b) }
}
extension SearchSuggestionsPlacement {
    public static func == (a: SearchSuggestionsPlacement, b: SearchSuggestionsPlacement) -> Bool { return _dwDeepEqual(a, b) }
}
extension SectionConfiguration.ID {
    public static func == (a: SectionConfiguration.ID, b: SectionConfiguration.ID) -> Bool { return _dwDeepEqual(a, b) }
}
extension SensoryFeedback {
    public static func == (a: SensoryFeedback, b: SensoryFeedback) -> Bool { return _dwDeepEqual(a, b) }
}
extension SensoryFeedback.Weight {
    public static func == (a: SensoryFeedback.Weight, b: SensoryFeedback.Weight) -> Bool { return _dwDeepEqual(a, b) }
}
extension SidebarRowSize {
    public static func == (a: SidebarRowSize, b: SidebarRowSize) -> Bool { return _dwDeepEqual(a, b) }
}
extension SpatialEventCollection {
    public static func == (a: SpatialEventCollection, b: SpatialEventCollection) -> Bool { return _dwDeepEqual(a, b) }
}
extension SpatialEventCollection.Event {
    public static func == (a: SpatialEventCollection.Event, b: SpatialEventCollection.Event) -> Bool { return _dwDeepEqual(a, b) }
}
extension SpatialEventCollection.Event.ID {
    public static func == (a: SpatialEventCollection.Event.ID, b: SpatialEventCollection.Event.ID) -> Bool { return _dwDeepEqual(a, b) }
}
extension SpatialEventCollection.Event.Kind {
    public static func == (a: SpatialEventCollection.Event.Kind, b: SpatialEventCollection.Event.Kind) -> Bool { return _dwDeepEqual(a, b) }
}
extension SpatialEventCollection.Event.Phase {
    public static func == (a: SpatialEventCollection.Event.Phase, b: SpatialEventCollection.Event.Phase) -> Bool { return _dwDeepEqual(a, b) }
}
extension SpatialEventCollection.Index {
    public static func == (a: SpatialEventCollection.Index, b: SpatialEventCollection.Index) -> Bool { return _dwDeepEqual(a, b) }
}
extension SpringLoadingBehavior {
    public static func == (a: SpringLoadingBehavior, b: SpringLoadingBehavior) -> Bool { return _dwDeepEqual(a, b) }
}
extension Subview.ID {
    public static func == (a: Subview.ID, b: Subview.ID) -> Bool { return _dwDeepEqual(a, b) }
}
extension TabBarPlacement {
    public static func == (a: TabBarPlacement, b: TabBarPlacement) -> Bool { return _dwDeepEqual(a, b) }
}
extension TabCustomizationBehavior {
    public static func == (a: TabCustomizationBehavior, b: TabCustomizationBehavior) -> Bool { return _dwDeepEqual(a, b) }
}
extension TabPlacement {
    public static func == (a: TabPlacement, b: TabPlacement) -> Bool { return _dwDeepEqual(a, b) }
}
extension TabRole {
    public static func == (a: TabRole, b: TabRole) -> Bool { return _dwDeepEqual(a, b) }
}
extension TabViewCustomization {
    public static func == (a: TabViewCustomization, b: TabViewCustomization) -> Bool { return _dwDeepEqual(a, b) }
}
extension TableColumnAlignment {
    public static func == (a: TableColumnAlignment, b: TableColumnAlignment) -> Bool { return _dwDeepEqual(a, b) }
}
extension TextSelection {
    public static func == (a: TextSelection, b: TextSelection) -> Bool { return _dwDeepEqual(a, b) }
}
extension TextSelection.Indices {
    public static func == (a: TextSelection.Indices, b: TextSelection.Indices) -> Bool { return _dwDeepEqual(a, b) }
}
extension TextSelectionAffinity {
    public static func == (a: TextSelectionAffinity, b: TextSelectionAffinity) -> Bool { return _dwDeepEqual(a, b) }
}
extension ToolbarLabelStyle {
    public static func == (a: ToolbarLabelStyle, b: ToolbarLabelStyle) -> Bool { return _dwDeepEqual(a, b) }
}
extension Visibility {
    public static func == (a: Visibility, b: Visibility) -> Bool { return _dwDeepEqual(a, b) }
}
extension WindowLevel {
    public static func == (a: WindowLevel, b: WindowLevel) -> Bool { return _dwDeepEqual(a, b) }
}
extension WindowPlacement {
    public static func == (a: WindowPlacement, b: WindowPlacement) -> Bool { return _dwDeepEqual(a, b) }
}
extension WritingToolsBehavior {
    public static func == (a: WritingToolsBehavior, b: WritingToolsBehavior) -> Bool { return _dwDeepEqual(a, b) }
}
extension AccessibilityCustomContentKey {
    public static func == (a: AccessibilityCustomContentKey, b: AccessibilityCustomContentKey) -> Bool { return _dwDeepEqual(a, b) }
}
extension Alignment {
    public static func == (a: Alignment, b: Alignment) -> Bool { return _dwDeepEqual(a, b) }
}
extension Animation {
    public static func == (a: Animation, b: Animation) -> Bool { return _dwDeepEqual(a, b) }
}
extension BackgroundProminence {
    public static func == (a: BackgroundProminence, b: BackgroundProminence) -> Bool { return _dwDeepEqual(a, b) }
}
extension BlendMode {
    public static func == (a: BlendMode, b: BlendMode) -> Bool { return _dwDeepEqual(a, b) }
}
extension Color.RGBColorSpace {
    public static func == (a: Color.RGBColorSpace, b: Color.RGBColorSpace) -> Bool { return _dwDeepEqual(a, b) }
}
extension Color.Resolved {
    public static func == (a: Color.Resolved, b: Color.Resolved) -> Bool { return _dwDeepEqual(a, b) }
}
extension ColorRenderingMode {
    public static func == (a: ColorRenderingMode, b: ColorRenderingMode) -> Bool { return _dwDeepEqual(a, b) }
}
extension ColorSchemeContrast {
    public static func == (a: ColorSchemeContrast, b: ColorSchemeContrast) -> Bool { return _dwDeepEqual(a, b) }
}
extension ContentMode {
    public static func == (a: ContentMode, b: ContentMode) -> Bool { return _dwDeepEqual(a, b) }
}
extension ContentSizeCategory {
    public static func == (a: ContentSizeCategory, b: ContentSizeCategory) -> Bool { return _dwDeepEqual(a, b) }
}
extension ControlActiveState {
    public static func == (a: ControlActiveState, b: ControlActiveState) -> Bool { return _dwDeepEqual(a, b) }
}
extension ControlSize {
    public static func == (a: ControlSize, b: ControlSize) -> Bool { return _dwDeepEqual(a, b) }
}
extension CoordinateSpace {
    public static func == (a: CoordinateSpace, b: CoordinateSpace) -> Bool { return _dwDeepEqual(a, b) }
}
extension DynamicTypeSize {
    public static func == (a: DynamicTypeSize, b: DynamicTypeSize) -> Bool { return _dwDeepEqual(a, b) }
}
extension EdgeInsets {
    public static func == (a: EdgeInsets, b: EdgeInsets) -> Bool { return _dwDeepEqual(a, b) }
}
extension FillStyle {
    public static func == (a: FillStyle, b: FillStyle) -> Bool { return _dwDeepEqual(a, b) }
}
extension Font.Design {
    public static func == (a: Font.Design, b: Font.Design) -> Bool { return _dwDeepEqual(a, b) }
}
extension Font.Leading {
    public static func == (a: Font.Leading, b: Font.Leading) -> Bool { return _dwDeepEqual(a, b) }
}
extension Font.TextStyle {
    public static func == (a: Font.TextStyle, b: Font.TextStyle) -> Bool { return _dwDeepEqual(a, b) }
}
extension Font.Weight {
    public static func == (a: Font.Weight, b: Font.Weight) -> Bool { return _dwDeepEqual(a, b) }
}
extension Font.Width {
    public static func == (a: Font.Width, b: Font.Width) -> Bool { return _dwDeepEqual(a, b) }
}
extension Gradient {
    public static func == (a: Gradient, b: Gradient) -> Bool { return _dwDeepEqual(a, b) }
}
extension Gradient.ColorSpace {
    public static func == (a: Gradient.ColorSpace, b: Gradient.ColorSpace) -> Bool { return _dwDeepEqual(a, b) }
}
extension Gradient.Stop {
    public static func == (a: Gradient.Stop, b: Gradient.Stop) -> Bool { return _dwDeepEqual(a, b) }
}
extension HorizontalAlignment {
    public static func == (a: HorizontalAlignment, b: HorizontalAlignment) -> Bool { return _dwDeepEqual(a, b) }
}
extension Image.DynamicRange {
    public static func == (a: Image.DynamicRange, b: Image.DynamicRange) -> Bool { return _dwDeepEqual(a, b) }
}
extension Image.Interpolation {
    public static func == (a: Image.Interpolation, b: Image.Interpolation) -> Bool { return _dwDeepEqual(a, b) }
}
extension Image.ResizingMode {
    public static func == (a: Image.ResizingMode, b: Image.ResizingMode) -> Bool { return _dwDeepEqual(a, b) }
}
extension Image.Scale {
    public static func == (a: Image.Scale, b: Image.Scale) -> Bool { return _dwDeepEqual(a, b) }
}
extension Image.TemplateRenderingMode {
    public static func == (a: Image.TemplateRenderingMode, b: Image.TemplateRenderingMode) -> Bool { return _dwDeepEqual(a, b) }
}
extension LayoutDirection {
    public static func == (a: LayoutDirection, b: LayoutDirection) -> Bool { return _dwDeepEqual(a, b) }
}
extension LegibilityWeight {
    public static func == (a: LegibilityWeight, b: LegibilityWeight) -> Bool { return _dwDeepEqual(a, b) }
}
extension LocalizedStringKey {
    public static func == (a: LocalizedStringKey, b: LocalizedStringKey) -> Bool { return _dwDeepEqual(a, b) }
}
extension MaterialActiveAppearance {
    public static func == (a: MaterialActiveAppearance, b: MaterialActiveAppearance) -> Bool { return _dwDeepEqual(a, b) }
}
extension MeshGradient.BezierPoint {
    public static func == (a: MeshGradient.BezierPoint, b: MeshGradient.BezierPoint) -> Bool { return _dwDeepEqual(a, b) }
}
extension NamedCoordinateSpace {
    public static func == (a: NamedCoordinateSpace, b: NamedCoordinateSpace) -> Bool { return _dwDeepEqual(a, b) }
}
extension Path {
    public static func == (a: Path, b: Path) -> Bool { return _dwDeepEqual(a, b) }
}
extension Prominence {
    public static func == (a: Prominence, b: Prominence) -> Bool { return _dwDeepEqual(a, b) }
}
extension ProposedViewSize {
    public static func == (a: ProposedViewSize, b: ProposedViewSize) -> Bool { return _dwDeepEqual(a, b) }
}
extension RoundedCornerStyle {
    public static func == (a: RoundedCornerStyle, b: RoundedCornerStyle) -> Bool { return _dwDeepEqual(a, b) }
}
extension ScrollPhase {
    public static func == (a: ScrollPhase, b: ScrollPhase) -> Bool { return _dwDeepEqual(a, b) }
}
extension Shader.UsageType {
    public static func == (a: Shader.UsageType, b: Shader.UsageType) -> Bool { return _dwDeepEqual(a, b) }
}
extension ShaderFunction {
    public static func == (a: ShaderFunction, b: ShaderFunction) -> Bool { return _dwDeepEqual(a, b) }
}
extension ShaderLibrary {
    public static func == (a: ShaderLibrary, b: ShaderLibrary) -> Bool { return _dwDeepEqual(a, b) }
}
extension ShapeRole {
    public static func == (a: ShapeRole, b: ShapeRole) -> Bool { return _dwDeepEqual(a, b) }
}
extension SymbolVariants {
    public static func == (a: SymbolVariants, b: SymbolVariants) -> Bool { return _dwDeepEqual(a, b) }
}
extension Text.Case {
    public static func == (a: Text.Case, b: Text.Case) -> Bool { return _dwDeepEqual(a, b) }
}
extension Text.DateStyle {
    public static func == (a: Text.DateStyle, b: Text.DateStyle) -> Bool { return _dwDeepEqual(a, b) }
}
extension Text.Layout {
    public static func == (a: Text.Layout, b: Text.Layout) -> Bool { return _dwDeepEqual(a, b) }
}
extension Text.Layout.Line {
    public static func == (a: Text.Layout.Line, b: Text.Layout.Line) -> Bool { return _dwDeepEqual(a, b) }
}
extension Text.Layout.Run {
    public static func == (a: Text.Layout.Run, b: Text.Layout.Run) -> Bool { return _dwDeepEqual(a, b) }
}
extension Text.LineStyle {
    public static func == (a: Text.LineStyle, b: Text.LineStyle) -> Bool { return _dwDeepEqual(a, b) }
}
extension Text.Scale {
    public static func == (a: Text.Scale, b: Text.Scale) -> Bool { return _dwDeepEqual(a, b) }
}
extension Text.TruncationMode {
    public static func == (a: Text.TruncationMode, b: Text.TruncationMode) -> Bool { return _dwDeepEqual(a, b) }
}
extension TextAlignment {
    public static func == (a: TextAlignment, b: TextAlignment) -> Bool { return _dwDeepEqual(a, b) }
}
extension TimelineScheduleMode {
    public static func == (a: TimelineScheduleMode, b: TimelineScheduleMode) -> Bool { return _dwDeepEqual(a, b) }
}
extension TransitionPhase {
    public static func == (a: TransitionPhase, b: TransitionPhase) -> Bool { return _dwDeepEqual(a, b) }
}
extension TypesettingLanguage {
    public static func == (a: TypesettingLanguage, b: TypesettingLanguage) -> Bool { return _dwDeepEqual(a, b) }
}
extension UnitPoint {
    public static func == (a: UnitPoint, b: UnitPoint) -> Bool { return _dwDeepEqual(a, b) }
}
extension VerticalAlignment {
    public static func == (a: VerticalAlignment, b: VerticalAlignment) -> Bool { return _dwDeepEqual(a, b) }
}
extension ViewDimensions {
    public static func == (a: ViewDimensions, b: ViewDimensions) -> Bool { return _dwDeepEqual(a, b) }
}

extension ModifiedContent: Equatable where Content: Equatable, Modifier: Equatable {
    public static func == (a: ModifiedContent<Content, Modifier>, b: ModifiedContent<Content, Modifier>) -> Bool {
        return a.content == b.content && a.modifier == b.modifier
    }
}
extension SequenceGesture.Value: Equatable where First.Value: Equatable, Second.Value: Equatable {
    public static func == (a: SequenceGesture<First, Second>.Value, b: SequenceGesture<First, Second>.Value) -> Bool {
        return _dwDeepEqual(a, b)
    }
}
extension ExclusiveGesture.Value: Equatable where First.Value: Equatable, Second.Value: Equatable {
    public static func == (a: ExclusiveGesture<First, Second>.Value, b: ExclusiveGesture<First, Second>.Value) -> Bool {
        return _dwDeepEqual(a, b)
    }
}
extension SimultaneousGesture.Value: Equatable where First.Value: Equatable, Second.Value: Equatable {
    public static func == (a: SimultaneousGesture<First, Second>.Value, b: SimultaneousGesture<First, Second>.Value) -> Bool {
        return _dwDeepEqual(a, b)
    }
}

