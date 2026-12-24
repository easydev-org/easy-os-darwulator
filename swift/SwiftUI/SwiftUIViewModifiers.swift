// P27.3d: Apple-precise View modifier signatures (generated from SwiftUICore/SwiftUI
// swiftinterface). Behaviour for the ones not already rendered is a no-op modifier node.
extension View {
    public func accessibility(value: Text) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "accessibility")))}
    public func accessibilityActions<Content>(category: AccessibilityActionCategory, @ViewBuilder _ content: () -> Content) -> AnyView where Content : View {return AnyView(_ModifiedView(self, _Mod(name: "accessibilityActions")))}
    public func accessibilityActivationPoint(_ activationPoint: CGPoint, isEnabled: Bool) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "accessibilityActivationPoint")))}
    public func accessibilityAdjustableAction(_ handler: @escaping (AccessibilityAdjustmentDirection) -> Void) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "accessibilityAdjustableAction")))}
    public func accessibilityChartDescriptor<R>(_ representable: R) -> AnyView where R : AXChartDescriptorRepresentable {return AnyView(_ModifiedView(self, _Mod(name: "accessibilityChartDescriptor")))}
    public func accessibilityChildren<V>(@ViewBuilder children: () -> V) -> AnyView where V : View {return AnyView(_ModifiedView(self, _Mod(name: "accessibilityChildren")))}
    public func accessibilityCustomContent(_ key: AccessibilityCustomContentKey, _ value: Text?, importance: AXCustomContentImportance = .default) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "accessibilityCustomContent")))}
    public func accessibilityDirectTouch(_ isDirectTouchArea: Bool = true, options: AccessibilityDirectTouchOptions = []) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "accessibilityDirectTouch")))}
    public func accessibilityDragPoint(_ point: UnitPoint, description: Text, isEnabled: Bool) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "accessibilityDragPoint")))}
    public func accessibilityDropPoint(_ point: UnitPoint, description: Text, isEnabled: Bool) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "accessibilityDropPoint")))}
    public func accessibilityFocused<Value>(_ binding: AccessibilityFocusState<Value>.Binding, equals value: Value) -> AnyView where Value : Hashable {return AnyView(_ModifiedView(self, _Mod(name: "accessibilityFocused")))}
    public func accessibilityHeading(_ level: AccessibilityHeadingLevel) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "accessibilityHeading")))}
    public func accessibilityIgnoresInvertColors(_ active: Bool = true) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "accessibilityIgnoresInvertColors")))}
    public func accessibilityInputLabels(_ inputLabels: [Text], isEnabled: Bool) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "accessibilityInputLabels")))}
    public func accessibilityLabeledPair<ID>(role: AccessibilityLabeledPairRole, id: ID, in namespace: Namespace.ID) -> AnyView where ID : Hashable {return AnyView(_ModifiedView(self, _Mod(name: "accessibilityLabeledPair")))}
    public func accessibilityLinkedGroup<ID>(id: ID, in namespace: Namespace.ID) -> AnyView where ID : Hashable {return AnyView(_ModifiedView(self, _Mod(name: "accessibilityLinkedGroup")))}
    public func accessibilityQuickAction<Style, Content>(style: Style, @ViewBuilder content: () -> Content) -> AnyView where Style : AccessibilityQuickActionStyle, Content : View {return AnyView(_ModifiedView(self, _Mod(name: "accessibilityQuickAction")))}
    public func accessibilityRemoveTraits(_ traits: AccessibilityTraits) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "accessibilityRemoveTraits")))}
    public func accessibilityRepresentation<V>(@ViewBuilder representation: () -> V) -> AnyView where V : View {return AnyView(_ModifiedView(self, _Mod(name: "accessibilityRepresentation")))}
    public func accessibilityRespondsToUserInteraction(_ respondsToUserInteraction: Bool, isEnabled: Bool) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "accessibilityRespondsToUserInteraction")))}
    public func accessibilityRotorEntry<ID>(id: ID, in namespace: Namespace.ID) -> AnyView where ID : Hashable {return AnyView(_ModifiedView(self, _Mod(name: "accessibilityRotorEntry")))}
    public func accessibilityScrollAction(_ handler: @escaping (Edge) -> Void) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "accessibilityScrollAction")))}
    public func accessibilityShowsLargeContentViewer<V>(@ViewBuilder _ largeContentView: () -> V) -> AnyView where V : View {return AnyView(_ModifiedView(self, _Mod(name: "accessibilityShowsLargeContentViewer")))}
    public func accessibilitySortPriority(_ sortPriority: Double) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "accessibilitySortPriority")))}
    public func accessibilityTextContentType(_ value: AccessibilityTextContentType) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "accessibilityTextContentType")))}
    public func accessibilityZoomAction(_ handler: @escaping (AccessibilityZoomGestureAction) -> Void) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "accessibilityZoomAction")))}
    public func actionSheet<T>(item: Binding<T?>, content: (T) -> ActionSheet) -> AnyView where T : Identifiable {return AnyView(_ModifiedView(self, _Mod(name: "actionSheet")))}
    public func allowedDynamicRange(_ range: Image.DynamicRange?) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "allowedDynamicRange")))}
    public func allowsTightening(_ flag: Bool) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "allowsTightening")))}
    public func allowsWindowActivationEvents(_ value: Bool? = true) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "allowsWindowActivationEvents")))}
    public func alternatingRowBackgrounds(_ behavior: AlternatingRowBackgroundBehavior = .enabled) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "alternatingRowBackgrounds")))}
    public func anchorPreference<A, K>(key _: K.Type = K.self, value: Anchor<A>.Source, transform: @escaping (Anchor<A>) -> K.Value) -> AnyView where K : PreferenceKey {return AnyView(_ModifiedView(self, _Mod(name: "anchorPreference")))}
    public func backgroundStyle<S>(_ style: S) -> AnyView where S : ShapeStyle {return AnyView(_ModifiedView(self, _Mod(name: "backgroundStyle")))}
    public func badge(_ count: Int) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "badge")))}
    public func badgeProminence(_ prominence: BadgeProminence) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "badgeProminence")))}
    public func blur(radius: CGFloat, opaque: Bool = false) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "blur")))}
    public func brightness(_ amount: Double) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "brightness")))}
    public func buttonBorderShape(_ shape: ButtonBorderShape) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "buttonBorderShape")))}
    public func buttonRepeatBehavior(_ behavior: ButtonRepeatBehavior) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "buttonRepeatBehavior")))}
    public func colorEffect(_ shader: Shader, isEnabled: Bool = true) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "colorEffect")))}
    public func colorInvert() -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "colorInvert")))}
    public func colorMultiply(_ color: Color) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "colorMultiply")))}
    public func colorScheme(_ colorScheme: ColorScheme) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "colorScheme")))}
    public func containerBackground<S>(_ style: S, for container: ContainerBackgroundPlacement) -> AnyView where S : ShapeStyle {return AnyView(_ModifiedView(self, _Mod(name: "containerBackground")))}
    public func containerShape<T>(_ shape: T) -> AnyView where T : InsettableShape {return AnyView(_ModifiedView(self, _Mod(name: "containerShape")))}
    public func containerValue<V>(_ keyPath: WritableKeyPath<ContainerValues, V>, _ value: V) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "containerValue")))}
    public func contentMargins(_ edges: Edge.Set = .all, _ insets: EdgeInsets, for placement: ContentMarginPlacement = .automatic) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "contentMargins")))}
    public func contentTransition(_ transition: ContentTransition) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "contentTransition")))}
    public func contrast(_ amount: Double) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "contrast")))}
    public func controlGroupStyle<S>(_ style: S) -> AnyView where S : ControlGroupStyle {return AnyView(_ModifiedView(self, _Mod(name: "controlGroupStyle")))}
    public func datePickerStyle<S>(_ style: S) -> AnyView where S : DatePickerStyle {return AnyView(_ModifiedView(self, _Mod(name: "datePickerStyle")))}
    public func defaultAdaptableTabBarPlacement(_ defaultPlacement: AdaptableTabBarPlacement = .automatic) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "defaultAdaptableTabBarPlacement")))}
    public func defaultFocus<V>(_ binding: FocusState<V>.Binding, _ value: V, priority: DefaultFocusEvaluationPriority = .automatic) -> AnyView where V : Hashable {return AnyView(_ModifiedView(self, _Mod(name: "defaultFocus")))}
    public func defaultHoverEffect(_ effect: HoverEffect?) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "defaultHoverEffect")))}
    public func defaultScrollAnchor(_ anchor: UnitPoint?) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "defaultScrollAnchor")))}
    public func defaultWheelPickerItemHeight(_ height: CGFloat) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "defaultWheelPickerItemHeight")))}
    public func defersSystemGestures(on edges: Edge.Set) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "defersSystemGestures")))}
    public func deleteDisabled(_ isDisabled: Bool) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "deleteDisabled")))}
    public func dialogIcon(_ icon: Image?) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "dialogIcon")))}
    public func dialogSeverity(_ severity: DialogSeverity) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "dialogSeverity")))}
    public func dialogSuppressionToggle(_ titleKey: LocalizedStringKey, isSuppressed: Binding<Bool>) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "dialogSuppressionToggle")))}
    public func digitalCrownAccessory<Content>(@ViewBuilder content: @escaping () -> Content) -> AnyView where Content : View {return AnyView(_ModifiedView(self, _Mod(name: "digitalCrownAccessory")))}
    public func digitalCrownRotation<V>(_ binding: Binding<V>, from minValue: V, through maxValue: V, by stride: V.Stride? = nil, sensitivity: DigitalCrownRotationalSensitivity = .high, isContinuous: Bool = false, isHapticFeedbackEnabled: Bool = true) -> AnyView where V : BinaryFloatingPoint, V.Stride : BinaryFloatingPoint {return AnyView(_ModifiedView(self, _Mod(name: "digitalCrownRotation")))}
    public func disableAutocorrection(_ disable: Bool?) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "disableAutocorrection")))}
    public func disclosureGroupStyle<S>(_ style: S) -> AnyView where S : DisclosureGroupStyle {return AnyView(_ModifiedView(self, _Mod(name: "disclosureGroupStyle")))}
    public func dismissalConfirmationDialog<A>(_ titleKey: LocalizedStringKey, shouldPresent: Bool, @ViewBuilder actions: () -> A) -> AnyView where A : View {return AnyView(_ModifiedView(self, _Mod(name: "dismissalConfirmationDialog")))}
    public func distortionEffect(_ shader: Shader, maxSampleOffset: CGSize, isEnabled: Bool = true) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "distortionEffect")))}
    public func edgesIgnoringSafeArea(_ edges: Edge.Set) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "edgesIgnoringSafeArea")))}
    public func equatable() -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "equatable")))}
    public func fileDialogBrowserOptions(_ options: FileDialogBrowserOptions) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "fileDialogBrowserOptions")))}
    public func fileDialogConfirmationLabel<S>(_ label: S) -> AnyView where S : StringProtocol {return AnyView(_ModifiedView(self, _Mod(name: "fileDialogConfirmationLabel")))}
    public func fileDialogCustomizationID(_ id: String) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "fileDialogCustomizationID")))}
    public func fileDialogDefaultDirectory(_ defaultDirectory: URL?) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "fileDialogDefaultDirectory")))}
    public func fileDialogImportsUnresolvedAliases(_ imports: Bool) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "fileDialogImportsUnresolvedAliases")))}
    public func fileDialogMessage(_ message: Text?) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "fileDialogMessage")))}
    public func fileExporterFilenameLabel(_ label: Text?) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "fileExporterFilenameLabel")))}
    public func fileMover(isPresented: Binding<Bool>, file: URL?, onCompletion: @escaping (_ result: Result<URL, any Error>) -> Void) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "fileMover")))}
    public func findDisabled(_ isDisabled: Bool = true) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "findDisabled")))}
    public func findNavigator(isPresented: Binding<Bool>) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "findNavigator")))}
    public func flipsForRightToLeftLayoutDirection(_ enabled: Bool) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "flipsForRightToLeftLayoutDirection")))}
    public func focusEffectDisabled(_ disabled: Bool = true) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "focusEffectDisabled")))}
    public func focusScope(_ namespace: Namespace.ID) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "focusScope")))}
    public func focusSection() -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "focusSection")))}
    public func focusable(_ isFocusable: Bool = true) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "focusable")))}
    public func focusedObject<T>(_ object: T) -> AnyView where T : Combine.ObservableObject {return AnyView(_ModifiedView(self, _Mod(name: "focusedObject")))}
    public func focusedSceneObject<T>(_ object: T) -> AnyView where T : Combine.ObservableObject {return AnyView(_ModifiedView(self, _Mod(name: "focusedSceneObject")))}
    public func focusedValue<T>(_ object: T?) -> AnyView where T : AnyObject, T : Observation.Observable {return AnyView(_ModifiedView(self, _Mod(name: "focusedValue")))}
    public func fontDesign(_ design: Font.Design?) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "fontDesign")))}
    public func fontWidth(_ width: Font.Width?) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "fontWidth")))}
    public func gaugeStyle<S>(_ style: S) -> AnyView where S : GaugeStyle {return AnyView(_ModifiedView(self, _Mod(name: "gaugeStyle")))}
    public func geometryGroup() -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "geometryGroup")))}
    public func grayscale(_ amount: Double) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "grayscale")))}
    public func gridCellAnchor(_ anchor: UnitPoint) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "gridCellAnchor")))}
    public func gridCellColumns(_ count: Int) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "gridCellColumns")))}
    public func gridCellUnsizedAxes(_ axes: Axis.Set) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "gridCellUnsizedAxes")))}
    public func gridColumnAlignment(_ guide: HorizontalAlignment) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "gridColumnAlignment")))}
    public func handGestureShortcut(_ shortcut: HandGestureShortcut, isEnabled: Bool = true) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "handGestureShortcut")))}
    public func handlesExternalEvents(preferring: Set<String>, allowing: Set<String>) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "handlesExternalEvents")))}
    public func headerProminence(_ prominence: Prominence) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "headerProminence")))}
    public func horizontalRadioGroupLayout() -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "horizontalRadioGroupLayout")))}
    public func hoverEffectDisabled(_ disabled: Bool = true) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "hoverEffectDisabled")))}
    public func hoverEffectGroup(id: String? = nil, in namespace: Namespace.ID, behavior: HoverEffectGroup.Behavior = .activatesGroup) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "hoverEffectGroup")))}
    public func hueRotation(_ angle: Angle) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "hueRotation")))}
    public func immersiveEnvironmentPicker<Content>(@ViewBuilder content: () -> Content) -> AnyView where Content : View {return AnyView(_ModifiedView(self, _Mod(name: "immersiveEnvironmentPicker")))}
    public func inspectorColumnWidth(min: CGFloat? = nil, ideal: CGFloat, max: CGFloat? = nil) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "inspectorColumnWidth")))}
    public func interactionActivityTrackingTag(_ tag: String) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "interactionActivityTrackingTag")))}
    public func interactiveDismissDisabled(_ isDisabled: Bool = true) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "interactiveDismissDisabled")))}
    public func invalidatableContent(_ invalidatable: Bool = true) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "invalidatableContent")))}
    public func labeledContentStyle<S>(_ style: S) -> AnyView where S : LabeledContentStyle {return AnyView(_ModifiedView(self, _Mod(name: "labeledContentStyle")))}
    public func labelsHidden() -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "labelsHidden")))}
    public func labelsVisibility(_ visibility: Visibility) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "labelsVisibility")))}
    public func layerEffect(_ shader: Shader, maxSampleOffset: CGSize, isEnabled: Bool = true) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "layerEffect")))}
    public func layoutDirectionBehavior(_ behavior: LayoutDirectionBehavior) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "layoutDirectionBehavior")))}
    public func layoutValue<K>(key: K.Type, value: K.Value) -> AnyView where K : LayoutValueKey {return AnyView(_ModifiedView(self, _Mod(name: "layoutValue")))}
    public func listItemTint(_ tint: ListItemTint?) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "listItemTint")))}
    public func listRowBackground<V>(_ view: V?) -> AnyView where V : View {return AnyView(_ModifiedView(self, _Mod(name: "listRowBackground")))}
    public func listRowHoverEffect(_ effect: HoverEffect?) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "listRowHoverEffect")))}
    public func listRowHoverEffectDisabled(_ disabled: Bool = true) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "listRowHoverEffectDisabled")))}
    public func listRowPlatterColor(_ color: Color?) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "listRowPlatterColor")))}
    public func listRowSeparatorTint(_ color: Color?, edges: VerticalEdge.Set = .all) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "listRowSeparatorTint")))}
    public func listRowSpacing(_ spacing: CGFloat?) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "listRowSpacing")))}
    public func listSectionSeparator(_ visibility: Visibility, edges: VerticalEdge.Set = .all) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "listSectionSeparator")))}
    public func listSectionSeparatorTint(_ color: Color?, edges: VerticalEdge.Set = .all) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "listSectionSeparatorTint")))}
    public func listSectionSpacing(_ spacing: ListSectionSpacing) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "listSectionSpacing")))}
    public func listStyle<S>(_ style: S) -> AnyView where S : ListStyle {return AnyView(_ModifiedView(self, _Mod(name: "listStyle")))}
    public func luminanceToAlpha() -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "luminanceToAlpha")))}
    public func matchedGeometryEffect<ID>(id: ID, in namespace: Namespace.ID, properties: MatchedGeometryProperties = .frame, anchor: UnitPoint = .center, isSource: Bool = true) -> AnyView where ID : Hashable {return AnyView(_ModifiedView(self, _Mod(name: "matchedGeometryEffect")))}
    public func matchedTransitionSource(id: some Hashable, in namespace: Namespace.ID) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "matchedTransitionSource")))}
    public func materialActiveAppearance(_ appearance: MaterialActiveAppearance) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "materialActiveAppearance")))}
    public func menuActionDismissBehavior(_ behavior: MenuActionDismissBehavior) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "menuActionDismissBehavior")))}
    public func menuButtonStyle<S>(_ style: S) -> AnyView where S : MenuButtonStyle {return AnyView(_ModifiedView(self, _Mod(name: "menuButtonStyle")))}
    public func menuIndicator(_ visibility: Visibility) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "menuIndicator")))}
    public func menuOrder(_ order: MenuOrder) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "menuOrder")))}
    public func menuStyle<S>(_ style: S) -> AnyView where S : MenuStyle {return AnyView(_ModifiedView(self, _Mod(name: "menuStyle")))}
    public func modifierKeyAlternate<V>(_ modifiers: EventModifiers, @ViewBuilder _ alternate: () -> V) -> AnyView where V : View {return AnyView(_ModifiedView(self, _Mod(name: "modifierKeyAlternate")))}
    public func monospaced(_ isActive: Bool = true) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "monospaced")))}
    public func moveDisabled(_ isDisabled: Bool) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "moveDisabled")))}
    public func navigationBarBackButtonHidden(_ hidesBackButton: Bool = true) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "navigationBarBackButtonHidden")))}
    public func navigationBarHidden(_ hidden: Bool) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "navigationBarHidden")))}
    public func navigationBarItems<L, T>(leading: L, trailing: T) -> AnyView where L : View, T : View {return AnyView(_ModifiedView(self, _Mod(name: "navigationBarItems")))}
    public func navigationBarTitleDisplayMode(_ displayMode: NavigationBarItem.TitleDisplayMode) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "navigationBarTitleDisplayMode")))}
    public func navigationSplitViewColumnWidth(_ width: CGFloat) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "navigationSplitViewColumnWidth")))}
    public func navigationSubtitle(_ subtitle: Text) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "navigationSubtitle")))}
    public func navigationTransition(_ style: some NavigationTransition) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "navigationTransition")))}
    public func navigationViewStyle<S>(_ style: S) -> AnyView where S : NavigationViewStyle {return AnyView(_ModifiedView(self, _Mod(name: "navigationViewStyle")))}
    public func onContinueUserActivity(_ activityType: String, perform action: @escaping (NSUserActivity) -> ()) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "onContinueUserActivity")))}
    public func onContinuousHover(coordinateSpace: CoordinateSpace = .local, perform action: @escaping (HoverPhase) -> Void) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "onContinuousHover")))}
    public func onDeleteCommand(perform action: (() -> Void)?) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "onDeleteCommand")))}
    public func onExitCommand(perform action: (() -> Void)?) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "onExitCommand")))}
    public func onGeometryChange<T>(for type: T.Type, of transform: @escaping (GeometryProxy) -> T, action: @escaping (_ newValue: T) -> Void) -> AnyView where T : Equatable {return AnyView(_ModifiedView(self, _Mod(name: "onGeometryChange")))}
    public func onKeyPress(_ key: KeyEquivalent, action: @escaping () -> KeyPress.Result) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "onKeyPress")))}
    public func onLongTouchGesture(minimumDuration: Double = 0.5, perform action: @escaping () -> Void, onTouchingChanged: ((Bool) -> Void)? = nil) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "onLongTouchGesture")))}
    public func onModifierKeysChanged(mask: EventModifiers = .all, initial: Bool = true, _ action: @escaping (_ old: EventModifiers, _ new: EventModifiers) -> Void) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "onModifierKeysChanged")))}
    public func onMoveCommand(perform action: ((MoveCommandDirection) -> Void)?) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "onMoveCommand")))}
    public func onPencilDoubleTap(perform action: @escaping (_ value: PencilDoubleTapGestureValue) -> Void) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "onPencilDoubleTap")))}
    public func onPencilSqueeze(perform action: @escaping (_ phase: PencilSqueezeGesturePhase) -> Void) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "onPencilSqueeze")))}
    public func onPlayPauseCommand(perform action: (() -> Void)?) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "onPlayPauseCommand")))}
    public func onScrollGeometryChange<T>(for type: T.Type, of transform: @escaping (ScrollGeometry) -> T, action: @escaping (_ oldValue: T, _ newValue: T) -> Void) -> AnyView where T : Equatable {return AnyView(_ModifiedView(self, _Mod(name: "onScrollGeometryChange")))}
    public func onScrollPhaseChange(_ action: @escaping (_ oldPhase: ScrollPhase, _ newPhase: ScrollPhase) -> Void) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "onScrollPhaseChange")))}
    public func onScrollTargetVisibilityChange<ID>(idType: ID.Type, threshold: Double = 0.5, _ action: @escaping ([ID]) -> Void) -> AnyView where ID : Hashable {return AnyView(_ModifiedView(self, _Mod(name: "onScrollTargetVisibilityChange")))}
    public func onScrollVisibilityChange(threshold: Double = 0.5, _ action: @escaping (Bool) -> Void) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "onScrollVisibilityChange")))}
    public func ornament<Content>(visibility: Visibility = .automatic, attachmentAnchor: OrnamentAttachmentAnchor, contentAlignment: Alignment = .center, @ViewBuilder ornament: () -> Content) -> AnyView where Content : View {return AnyView(_ModifiedView(self, _Mod(name: "ornament")))}
    public func pageCommand<V>(value: Binding<V>, in bounds: ClosedRange<V>, step: V = 1) -> AnyView where V : BinaryInteger {return AnyView(_ModifiedView(self, _Mod(name: "pageCommand")))}
    public func paletteSelectionEffect(_ effect: PaletteSelectionEffect) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "paletteSelectionEffect")))}
    public func persistentSystemOverlays(_ visibility: Visibility) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "persistentSystemOverlays")))}
    public func pointerStyle(_ style: PointerStyle?) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "pointerStyle")))}
    public func pointerVisibility(_ visibility: Visibility) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "pointerVisibility")))}
    public func prefersDefaultFocus(_ prefersDefaultFocus: Bool = true, in namespace: Namespace.ID) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "prefersDefaultFocus")))}
    public func presentationBackground<S>(_ style: S) -> AnyView where S : ShapeStyle {return AnyView(_ModifiedView(self, _Mod(name: "presentationBackground")))}
    public func presentationBackgroundInteraction(_ interaction: PresentationBackgroundInteraction) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "presentationBackgroundInteraction")))}
    public func presentationCompactAdaptation(_ adaptation: PresentationAdaptation) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "presentationCompactAdaptation")))}
    public func presentationContentInteraction(_ behavior: PresentationContentInteraction) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "presentationContentInteraction")))}
    public func presentationCornerRadius(_ cornerRadius: CGFloat?) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "presentationCornerRadius")))}
    public func presentationDetents(_ detents: Set<PresentationDetent>) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "presentationDetents")))}
    public func presentationDragIndicator(_ visibility: Visibility) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "presentationDragIndicator")))}
    public func presentationSizing(_ sizing: some PresentationSizing) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "presentationSizing")))}
    public func presentedWindowStyle<S>(_ style: S) -> AnyView where S : WindowStyle {return AnyView(_ModifiedView(self, _Mod(name: "presentedWindowStyle")))}
    public func presentedWindowToolbarStyle<S>(_ style: S) -> AnyView where S : WindowToolbarStyle {return AnyView(_ModifiedView(self, _Mod(name: "presentedWindowToolbarStyle")))}
    public func previewDevice(_ value: PreviewDevice?) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "previewDevice")))}
    public func previewDisplayName(_ value: String?) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "previewDisplayName")))}
    public func previewInterfaceOrientation(_ value: InterfaceOrientation) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "previewInterfaceOrientation")))}
    public func progressViewStyle<S>(_ style: S) -> AnyView where S : ProgressViewStyle {return AnyView(_ModifiedView(self, _Mod(name: "progressViewStyle")))}
    public func projectionEffect(_ transform: ProjectionTransform) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "projectionEffect")))}
    public func renameAction(_ isFocused: FocusState<Bool>.Binding) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "renameAction")))}
    public func replaceDisabled(_ isDisabled: Bool = true) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "replaceDisabled")))}
    public func rotation3DEffect(_ angle: Angle, axis: (x: CGFloat, y: CGFloat, z: CGFloat), anchor: UnitPoint = .center, anchorZ: CGFloat = 0, perspective: CGFloat = 1) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "rotation3DEffect")))}
    public func rotationEffect(_ angle: Angle, anchor: UnitPoint = .center) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "rotationEffect")))}
    public func saturation(_ amount: Double) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "saturation")))}
    public func scaleEffect(_ scale: CGSize, anchor: UnitPoint = .center) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "scaleEffect")))}
    public func scrollBounceBehavior(_ behavior: ScrollBounceBehavior, axes: Axis.Set = [.vertical]) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "scrollBounceBehavior")))}
    public func scrollContentBackground(_ visibility: Visibility) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "scrollContentBackground")))}
    public func scrollDisabled(_ disabled: Bool) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "scrollDisabled")))}
    public func scrollDismissesKeyboard(_ mode: ScrollDismissesKeyboardMode) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "scrollDismissesKeyboard")))}
    public func scrollIndicators(_ visibility: ScrollIndicatorVisibility, axes: Axis.Set = [.vertical, .horizontal]) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "scrollIndicators")))}
    public func scrollIndicatorsFlash(trigger value: some Equatable) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "scrollIndicatorsFlash")))}
    public func scrollInputBehavior(_ behavior: ScrollInputBehavior, for input: ScrollInputKind) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "scrollInputBehavior")))}
    public func scrollTransition(_ configuration: ScrollTransitionConfiguration = .identity, axis: Axis? = nil, transition: @escaping @Sendable (EmptyVisualEffect, ScrollTransitionPhase) -> some VisualEffect) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "scrollTransition")))}
    public func searchCompletion(_ completion: String) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "searchCompletion")))}
    public func searchDictationBehavior(_ dictationBehavior: TextInputDictationBehavior) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "searchDictationBehavior")))}
    public func searchFocused(_ binding: FocusState<Bool>.Binding) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "searchFocused")))}
    public func searchPresentationToolbarBehavior(_ behavior: SearchPresentationToolbarBehavior) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "searchPresentationToolbarBehavior")))}
    public func searchScopes<V, S>(_ scope: Binding<V>, @ViewBuilder scopes: () -> S) -> AnyView where V : Hashable, S : View {return AnyView(_ModifiedView(self, _Mod(name: "searchScopes")))}
    public func searchSuggestions<S>(@ViewBuilder _ suggestions: () -> S) -> AnyView where S : View {return AnyView(_ModifiedView(self, _Mod(name: "searchSuggestions")))}
    public func sectionActions<Content>(@ViewBuilder content: () -> Content) -> AnyView where Content : View {return AnyView(_ModifiedView(self, _Mod(name: "sectionActions")))}
    public func sensoryFeedback<T>(_ feedback: SensoryFeedback, trigger: T) -> AnyView where T : Equatable {return AnyView(_ModifiedView(self, _Mod(name: "sensoryFeedback")))}
    public func speechAdjustedPitch(_ value: Double) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "speechAdjustedPitch")))}
    public func speechAlwaysIncludesPunctuation(_ value: Bool = true) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "speechAlwaysIncludesPunctuation")))}
    public func speechAnnouncementsQueued(_ value: Bool = true) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "speechAnnouncementsQueued")))}
    public func speechSpellsOutCharacters(_ value: Bool = true) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "speechSpellsOutCharacters")))}
    public func springLoadingBehavior(_ behavior: SpringLoadingBehavior) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "springLoadingBehavior")))}
    public func statusBar(hidden: Bool) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "statusBar")))}
    public func statusBarHidden(_ hidden: Bool = true) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "statusBarHidden")))}
    public func submitScope(_ isBlocking: Bool = true) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "submitScope")))}
    public func supportedVolumeViewpoints(_ viewpoints: SquareAzimuth.Set) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "supportedVolumeViewpoints")))}
    public func swipeActions<T>(edge: HorizontalEdge = .trailing, allowsFullSwipe: Bool = true, @ViewBuilder content: () -> T) -> AnyView where T : View {return AnyView(_ModifiedView(self, _Mod(name: "swipeActions")))}
    public func symbolEffectsRemoved(_ isEnabled: Bool = true) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "symbolEffectsRemoved")))}
    public func symbolVariant(_ variant: SymbolVariants) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "symbolVariant")))}
    public func tabViewCustomization(_ customization: Binding<TabViewCustomization>?) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "tabViewCustomization")))}
    public func tabViewSidebarBottomBar<Content>(@ViewBuilder content: () -> Content) -> AnyView where Content : View {return AnyView(_ModifiedView(self, _Mod(name: "tabViewSidebarBottomBar")))}
    public func tabViewSidebarFooter<Content>(@ViewBuilder content: () -> Content) -> AnyView where Content : View {return AnyView(_ModifiedView(self, _Mod(name: "tabViewSidebarFooter")))}
    public func tabViewSidebarHeader<Content>(@ViewBuilder content: () -> Content) -> AnyView where Content : View {return AnyView(_ModifiedView(self, _Mod(name: "tabViewSidebarHeader")))}
    public func tableColumnHeaders(_ visibility: Visibility) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "tableColumnHeaders")))}
    public func textEditorStyle(_ style: some TextEditorStyle) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "textEditorStyle")))}
    public func textInputCompletion(_ completion: String) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "textInputCompletion")))}
    public func textInputSuggestions<S>(@ViewBuilder _ suggestions: () -> S) -> AnyView where S : View {return AnyView(_ModifiedView(self, _Mod(name: "textInputSuggestions")))}
    public func textRenderer<T>(_ renderer: T) -> AnyView where T : TextRenderer {return AnyView(_ModifiedView(self, _Mod(name: "textRenderer")))}
    public func textSelectionAffinity(_ affinity: TextSelectionAffinity) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "textSelectionAffinity")))}
    public func toolbarBackgroundVisibility(_ visibility: Visibility, for bars: ToolbarPlacement...) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "toolbarBackgroundVisibility")))}
    public func toolbarColorScheme(_ colorScheme: ColorScheme?, for bars: ToolbarPlacement...) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "toolbarColorScheme")))}
    public func toolbarItemHidden(_ hidden: Bool = true) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "toolbarItemHidden")))}
    public func toolbarRole(_ role: ToolbarRole) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "toolbarRole")))}
    public func toolbarTitleDisplayMode(_ mode: ToolbarTitleDisplayMode) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "toolbarTitleDisplayMode")))}
    public func toolbarTitleMenu<C>(@ViewBuilder content: () -> C) -> AnyView where C : View {return AnyView(_ModifiedView(self, _Mod(name: "toolbarTitleMenu")))}
    public func toolbarVisibility(_ visibility: Visibility, for bars: ToolbarPlacement...) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "toolbarVisibility")))}
    public func touchBarCustomizationLabel(_ label: Text) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "touchBarCustomizationLabel")))}
    public func touchBarItemPresence(_ presence: TouchBarItemPresence) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "touchBarItemPresence")))}
    public func touchBarItemPrincipal(_ principal: Bool = true) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "touchBarItemPrincipal")))}
    public func transaction(_ transform: @escaping (inout Transaction) -> Void) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "transaction")))}
    public func transformAnchorPreference<A, K>(key _: K.Type = K.self, value: Anchor<A>.Source, transform: @escaping (inout K.Value, Anchor<A>) -> Void) -> AnyView where K : PreferenceKey {return AnyView(_ModifiedView(self, _Mod(name: "transformAnchorPreference")))}
    public func transformEffect(_ transform: CGAffineTransform) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "transformEffect")))}
    public func transformEnvironment<V>(_ keyPath: WritableKeyPath<EnvironmentValues, V>, transform: @escaping (inout V) -> Void) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "transformEnvironment")))}
    public func transformPreference<K>(_ key: K.Type = K.self, _ callback: @escaping (inout K.Value) -> Void) -> AnyView where K : PreferenceKey {return AnyView(_ModifiedView(self, _Mod(name: "transformPreference")))}
    public func typeSelectEquivalent(_ text: Text?) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "typeSelectEquivalent")))}
    public func unredacted() -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "unredacted")))}
    public func userActivity(_ activityType: String, isActive: Bool = true, _ update: @escaping (NSUserActivity) -> ()) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "userActivity")))}
    public func windowDismissBehavior(_ behavior: WindowInteractionBehavior) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "windowDismissBehavior")))}
    public func windowFullScreenBehavior(_ behavior: WindowInteractionBehavior) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "windowFullScreenBehavior")))}
    public func windowMinimizeBehavior(_ behavior: WindowInteractionBehavior) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "windowMinimizeBehavior")))}
    public func windowResizeBehavior(_ behavior: WindowInteractionBehavior) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "windowResizeBehavior")))}
    public func windowToolbarFullScreenVisibility(_ visibility: WindowToolbarFullScreenVisibility) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "windowToolbarFullScreenVisibility")))}
    public func writingToolsBehavior(_ behavior: WritingToolsBehavior) -> AnyView {return AnyView(_ModifiedView(self, _Mod(name: "writingToolsBehavior")))}
}
