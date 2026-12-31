// P27.3d: Apple-precise View modifier signatures (generated from SwiftUICore/SwiftUI
// swiftinterface). Behaviour for the ones not already rendered is a no-op modifier node.
extension View {
    public func accessibility(value: Text) -> ModifiedContent<Self, AccessibilityAttachmentModifier> {return modifier(AccessibilityAttachmentModifier(value: _textString(value)))}
    public func accessibilityActions<Content: View>(category: AccessibilityActionCategory, @ViewBuilder _ content: () -> Content) -> some View { let n = _renderAny(content()); return _ModifiedView(self, _Mod(name: "accessibilityActions", builder: { n })) }
    public func accessibilityActivationPoint(_ activationPoint: CGPoint, isEnabled: Bool) -> ModifiedContent<Self, AccessibilityAttachmentModifier> {return modifier(AccessibilityAttachmentModifier(activationPoint: activationPoint))}
    public func accessibilityAdjustableAction(_ handler: @escaping (AccessibilityAdjustmentDirection) -> Void) -> ModifiedContent<Self, AccessibilityAttachmentModifier> {return modifier(AccessibilityAttachmentModifier(actionKind: "adjustable"))}
    public func accessibilityChartDescriptor<R>(_ representable: R) -> some View {return _ModifiedView(self, _Mod(name: "accessibilityChartDescriptor", args: ["type": "\(R.self)"]))}
    public func accessibilityChartDescriptor<R: AXChartDescriptorRepresentable>(_ representable: R) -> some View {return _ModifiedView(self, _Mod(name: "accessibilityChartDescriptor", args: ["type": "\(R.self)"]))}
    public func accessibilityChildren<V: View>(@ViewBuilder children: () -> V) -> some View { let n = _renderAny(children()); return _ModifiedView(self, _Mod(name: "accessibilityChildren", builder: { n })) }
    public func accessibilityCustomContent(_ key: AccessibilityCustomContentKey, _ value: Text?, importance: AXCustomContentImportance = .default) -> ModifiedContent<Self, AccessibilityAttachmentModifier> {return modifier(AccessibilityAttachmentModifier(customContent: key.key))}
    public func accessibilityDirectTouch(_ isDirectTouchArea: Bool = true, options: AccessibilityDirectTouchOptions = []) -> ModifiedContent<Self, AccessibilityAttachmentModifier> {return modifier(AccessibilityAttachmentModifier(directTouch: isDirectTouchArea))}
    public func accessibilityDragPoint(_ point: UnitPoint, description: Text, isEnabled: Bool) -> ModifiedContent<Self, AccessibilityAttachmentModifier> {return modifier(AccessibilityAttachmentModifier(dragPoint: point))}
    public func accessibilityDropPoint(_ point: UnitPoint, description: Text, isEnabled: Bool) -> ModifiedContent<Self, AccessibilityAttachmentModifier> {return modifier(AccessibilityAttachmentModifier(dropPoint: point))}
    public func accessibilityFocused<Value: Hashable>(_ binding: AccessibilityFocusState<Value>.Binding, equals value: Value) -> some View {return _ModifiedView(self, _Mod(name: "accessibilityFocused", args: ["value": "\(value)"]))}
    public func accessibilityHeading(_ level: AccessibilityHeadingLevel) -> ModifiedContent<Self, AccessibilityAttachmentModifier> {return modifier(AccessibilityAttachmentModifier(heading: level))}
    public func accessibilityIgnoresInvertColors(_ active: Bool = true) -> some View {return _ModifiedView(self, _Mod(name: "accessibilityIgnoresInvertColors", args: ["active": active ? "1" : "0"]))}
    public func accessibilityInputLabels(_ inputLabels: [Text], isEnabled: Bool) -> ModifiedContent<Self, AccessibilityAttachmentModifier> {return modifier(AccessibilityAttachmentModifier(inputLabels: inputLabels.map { String(describing: $0) }))}
    public func accessibilityLabeledPair<ID: Hashable>(role: AccessibilityLabeledPairRole, id: ID, in namespace: Namespace.ID) -> some View {return _ModifiedView(self, _Mod(name: "accessibilityLabeledPair", args: ["role": "\(role)", "id": "\(id)"]))}
    public func accessibilityLinkedGroup<ID: Hashable>(id: ID, in namespace: Namespace.ID) -> some View {return _ModifiedView(self, _Mod(name: "accessibilityLinkedGroup", args: ["id": "\(id)"]))}
    public func accessibilityQuickAction<Style, Content: View>(style: Style, @ViewBuilder content: () -> Content) -> some View { let n = _renderAny(content()); return _ModifiedView(self, _Mod(name: "accessibilityQuickAction", builder: { n })) }
    public func accessibilityRemoveTraits(_ traits: AccessibilityTraits) -> ModifiedContent<Self, AccessibilityAttachmentModifier> {return modifier(AccessibilityAttachmentModifier(removeTraits: traits))}
    public func accessibilityRepresentation<V: View>(@ViewBuilder representation: () -> V) -> some View { let n = _renderAny(representation()); return _ModifiedView(self, _Mod(name: "accessibilityRepresentation", builder: { n })) }
    public func accessibilityRespondsToUserInteraction(_ respondsToUserInteraction: Bool, isEnabled: Bool) -> ModifiedContent<Self, AccessibilityAttachmentModifier> {return modifier(AccessibilityAttachmentModifier(responds: respondsToUserInteraction))}
    public func accessibilityRotorEntry<ID: Hashable>(id: ID, in namespace: Namespace.ID) -> some View {return _ModifiedView(self, _Mod(name: "accessibilityRotorEntry", args: ["id": "\(id)"]))}
    public func accessibilityScrollAction(_ handler: @escaping (Edge) -> Void) -> ModifiedContent<Self, AccessibilityAttachmentModifier> {return modifier(AccessibilityAttachmentModifier(scrollAction: true))}
    public func accessibilityShowsLargeContentViewer<V: View>(@ViewBuilder _ largeContentView: () -> V) -> some View { let n = _renderAny(largeContentView()); return _ModifiedView(self, _Mod(name: "accessibilityShowsLargeContentViewer", builder: { n })) }
    public func accessibilitySortPriority(_ sortPriority: Double) -> ModifiedContent<Self, AccessibilityAttachmentModifier> {return modifier(AccessibilityAttachmentModifier(sortPriority: sortPriority))}
    public func accessibilityTextContentType(_ value: AccessibilityTextContentType) -> ModifiedContent<Self, AccessibilityAttachmentModifier> {return modifier(AccessibilityAttachmentModifier(textContentType: value))}
    public func accessibilityZoomAction(_ handler: @escaping (AccessibilityZoomGestureAction) -> Void) -> ModifiedContent<Self, AccessibilityAttachmentModifier> {return modifier(AccessibilityAttachmentModifier(zoomAction: true))}
    public func actionSheet<T>(item: Binding<T?>, content: (T) -> ActionSheet) -> some View {return _ModifiedView(self, _Mod(name: "actionSheet"))}
    public func allowedDynamicRange(_ range: Image.DynamicRange?) -> some View {return _ModifiedView(self, _Mod(name: "allowedDynamicRange"))}
    public func allowsTightening(_ flag: Bool) -> some View {return _ModifiedView(self, _Mod(name: "allowsTightening"))}
    public func allowsWindowActivationEvents(_ value: Bool? = true) -> some View {return _ModifiedView(self, _Mod(name: "allowsWindowActivationEvents"))}
    public func alternatingRowBackgrounds(_ behavior: AlternatingRowBackgroundBehavior = .enabled) -> some View {return _ModifiedView(self, _Mod(name: "alternatingRowBackgrounds", args: ["behavior": "\(behavior)"]))}
    public func backgroundStyle<S: ShapeStyle>(_ style: S) -> some View {return _ModifiedView(self, _Mod(name: "backgroundStyle", args: ["style": "\(S.self)"]))}
    public func badgeProminence(_ prominence: BadgeProminence) -> some View {return _ModifiedView(self, _Mod(name: "badgeProminence"))}
    public func blur(radius: CGFloat, opaque: Bool = false) -> some View { var m = _Mod(name: "blur"); m.blurRadius = radius; return _ModifiedView(self, m) }
    public func brightness(_ amount: Double) -> some View { var m = _Mod(name: "brightness", args: ["amount": "\(amount)"]); return _ModifiedView(self, m) }
    public func buttonRepeatBehavior(_ behavior: ButtonRepeatBehavior) -> some View {return _ModifiedView(self, _Mod(name: "buttonRepeatBehavior"))}
    public func colorEffect(_ shader: Shader, isEnabled: Bool = true) -> some View {return _ModifiedView(self, _Mod(name: "colorEffect"))}
    public func colorInvert() -> some View { var m = _Mod(name: "colorInvert", args: ["amount": "1"]); return _ModifiedView(self, m) }
    public func colorMultiply(_ color: Color) -> some View { var m = _Mod(name: "colorMultiply", color: color); return _ModifiedView(self, m) }
    public func colorScheme(_ colorScheme: ColorScheme) -> some View {return _ModifiedView(self, _Mod(name: "colorScheme", args: ["scheme": "\(colorScheme.rawValue)"]))}
    public func containerBackground<S>(_ style: S, for container: ContainerBackgroundPlacement) -> some View { var m = _Mod(name: "containerBackground", args: ["placement": "\(container.rawValue)"]); if let c = style as? Color { m.color = c }; return _ModifiedView(self, m) }
    public func containerShape<T: InsettableShape>(_ shape: T) -> some View { var m = _Mod(name: "containerShape"); m.shapeValue = shape; return _ModifiedView(self, m) }
    public func containerValue<V>(_ keyPath: WritableKeyPath<ContainerValues, V>, _ value: V) -> some View {return _ModifiedView(self, _Mod(name: "containerValue", args: ["value": "\(value)"]))}
    public func contentMargins(_ edges: Edge.Set = .all, _ insets: EdgeInsets, for placement: ContentMarginPlacement = .automatic) -> some View { return _ModifiedView(self, _Mod(name: "contentMargins", args: ["top": "\(insets.top)", "leading": "\(insets.leading)", "bottom": "\(insets.bottom)", "trailing": "\(insets.trailing)", "edges": "\(edges.rawValue)"])) }
    public func contentTransition(_ transition: ContentTransition) -> some View {return _ModifiedView(self, _Mod(name: "contentTransition", args: ["transition": transition._dwName]))}
    public func contrast(_ amount: Double) -> some View { var m = _Mod(name: "contrast", args: ["amount": "\(amount)"]); return _ModifiedView(self, m) }
    public func controlGroupStyle<S>(_ style: S) -> some View {
        var m = _Mod(name: "controlGroupStyle", args: ["style": "\(S.self)"]); m.styleName = "\(S.self)"
        m.styleBody = { child in
            guard let st = style as? any ControlGroupStyle else { return child }
            var content: [String] = []
            let lbl = _styleLabel(child)
            let cfg = ControlGroupStyleConfiguration(content: ControlGroupStyleConfiguration.Content(child), label: ControlGroupStyleConfiguration.Label(lbl))
            _ = content
            return _renderAny(st.makeBody(configuration: cfg))
        }
        return _ModifiedView(self, m)
    }
    public func datePickerStyle<S>(_ style: S) -> some View {
        var m = _Mod(name: "datePickerStyle", args: ["style": "\(S.self)"]); m.styleName = "\(S.self)"
        m.styleBody = { child in
            guard let st = style as? any DatePickerStyle else { return child }
            return _renderAny(st.makeBody(configuration: DatePickerStyleConfiguration()))
        }
        return _ModifiedView(self, m)
    }
    public func defaultAdaptableTabBarPlacement(_ defaultPlacement: AdaptableTabBarPlacement = .automatic) -> some View {return _ModifiedView(self, _Mod(name: "defaultAdaptableTabBarPlacement", args: ["placement": "\(defaultPlacement)"]))}
    public func defaultHoverEffect(_ effect: HoverEffect?) -> some View {return _ModifiedView(self, _Mod(name: "defaultHoverEffect", args: ["effect": effect.map { "\($0)" } ?? "nil"]))}
    public func defaultScrollAnchor(_ anchor: UnitPoint?) -> some View {return _ModifiedView(self, _Mod(name: "defaultScrollAnchor"))}
    public func defaultWheelPickerItemHeight(_ height: CGFloat) -> some View {return _ModifiedView(self, _Mod(name: "defaultWheelPickerItemHeight", args: ["height": "\(height)"]))}
    public func defersSystemGestures(on edges: Edge.Set) -> some View {return _ModifiedView(self, _Mod(name: "defersSystemGestures"))}
    public func deleteDisabled(_ isDisabled: Bool) -> some View {return _ModifiedView(self, _Mod(name: "deleteDisabled", args: ["disabled": isDisabled ? "1" : "0"]))}
    public func dialogIcon(_ icon: Image?) -> some View {return _ModifiedView(self, _Mod(name: "dialogIcon", args: ["hasIcon": icon == nil ? "0" : "1"]))}
    public func dialogSeverity(_ severity: DialogSeverity) -> some View {return _ModifiedView(self, _Mod(name: "dialogSeverity", args: ["severity": "\(severity)"]))}
    public func dialogSuppressionToggle(_ titleKey: LocalizedStringKey, isSuppressed: Binding<Bool>) -> some View {return _ModifiedView(self, _Mod(name: "dialogSuppressionToggle", args: ["title": titleKey.key, "suppressed": isSuppressed.wrappedValue ? "1" : "0"]))}
    public func digitalCrownAccessory<Content>(@ViewBuilder content: @escaping () -> Content) -> some View {return _ModifiedView(self, _Mod(name: "digitalCrownAccessory"))}
    public func disableAutocorrection(_ disable: Bool?) -> some View {return _ModifiedView(self, _Mod(name: "disableAutocorrection", args: ["disable": disable == nil ? "nil" : (disable! ? "1" : "0")]))}
    public func disclosureGroupStyle<S>(_ style: S) -> some View {
        var m = _Mod(name: "disclosureGroupStyle", args: ["style": "\(S.self)"]); m.styleName = "\(S.self)"
        m.styleBody = { child in
            guard let st = style as? any DisclosureGroupStyle else { return child }
            let lbl = _styleLabel(child)
            let cfg = DisclosureGroupStyleConfiguration(label: DisclosureGroupStyleConfiguration.Label(lbl), content: DisclosureGroupStyleConfiguration.Content(child), isExpanded: .constant(true))
            return _renderAny(st.makeBody(configuration: cfg))
        }
        return _ModifiedView(self, m)
    }
    public func dismissalConfirmationDialog<A>(_ titleKey: LocalizedStringKey, shouldPresent: Bool, @ViewBuilder actions: () -> A) -> some View {return _ModifiedView(self, _Mod(name: "dismissalConfirmationDialog"))}
    public func distortionEffect(_ shader: Shader, maxSampleOffset: CGSize, isEnabled: Bool = true) -> some View {return _ModifiedView(self, _Mod(name: "distortionEffect"))}
    public func edgesIgnoringSafeArea(_ edges: Edge.Set) -> some View { return _ModifiedView(self, _Mod(name: "edgesIgnoringSafeArea", args: ["edges": "\(edges.rawValue)"])) }
    public func equatable() -> some View {return _ModifiedView(self, _Mod(name: "equatable", args: ["eq": "1"]))}
    public func fileDialogBrowserOptions(_ options: FileDialogBrowserOptions) -> some View {return _ModifiedView(self, _Mod(name: "fileDialogBrowserOptions"))}
    public func fileDialogConfirmationLabel<S>(_ label: S) -> some View {return _ModifiedView(self, _Mod(name: "fileDialogConfirmationLabel"))}
    public func fileDialogConfirmationLabel(_ label: LocalizedStringKey) -> some View {return _ModifiedView(self, _Mod(name: "fileDialogConfirmationLabel", args: ["label": label.key]))}
    public func fileDialogCustomizationID(_ id: String) -> some View {return _ModifiedView(self, _Mod(name: "fileDialogCustomizationID"))}
    public func fileDialogDefaultDirectory(_ defaultDirectory: URL?) -> some View {return _ModifiedView(self, _Mod(name: "fileDialogDefaultDirectory"))}
    public func fileDialogImportsUnresolvedAliases(_ imports: Bool) -> some View {return _ModifiedView(self, _Mod(name: "fileDialogImportsUnresolvedAliases"))}
    public func fileDialogMessage(_ message: Text?) -> some View {return _ModifiedView(self, _Mod(name: "fileDialogMessage"))}
    public func fileExporterFilenameLabel(_ label: Text?) -> some View {return _ModifiedView(self, _Mod(name: "fileExporterFilenameLabel"))}
    public func fileMover(isPresented: Binding<Bool>, file: URL?, onCompletion: @escaping (_ result: Result<URL, any Error>) -> Void) -> some View {return _ModifiedView(self, _Mod(name: "fileMover"))}
    public func findDisabled(_ isDisabled: Bool = true) -> some View {return _ModifiedView(self, _Mod(name: "findDisabled", args: ["disabled": isDisabled ? "1" : "0"]))}
    public func findNavigator(isPresented: Binding<Bool>) -> some View {return _ModifiedView(self, _Mod(name: "findNavigator", isPresented: { isPresented.wrappedValue }))}
    public func flipsForRightToLeftLayoutDirection(_ enabled: Bool) -> some View {return _ModifiedView(self, _Mod(name: "flipsForRightToLeftLayoutDirection"))}
    public func focusEffectDisabled(_ disabled: Bool = true) -> some View {return _ModifiedView(self, _Mod(name: "focusEffectDisabled"))}
    public func focusScope(_ namespace: Namespace.ID) -> some View {return _ModifiedView(self, _Mod(name: "focusScope"))}
    public func focusSection() -> some View {return _ModifiedView(self, _Mod(name: "focusSection"))}
    public func fontDesign(_ design: Font.Design?) -> some View {return _ModifiedView(self, _Mod(name: "fontDesign"))}
    public func fontWidth(_ width: Font.Width?) -> some View {return _ModifiedView(self, _Mod(name: "fontWidth"))}
    public func gaugeStyle<S>(_ style: S) -> some View {
        var m = _Mod(name: "gaugeStyle", args: ["style": "\(S.self)"]); m.styleName = "\(S.self)"
        m.styleBody = { child in
            guard let st = style as? any GaugeStyle else { return child }
            let cfg = GaugeStyleConfiguration(value: child.props["value"].flatMap { Double($0) } ?? 0, label: GaugeStyleConfiguration.Label(_styleLabel(child)))
            return _renderAny(st.makeBody(configuration: cfg))
        }
        return _ModifiedView(self, m)
    }
    public func geometryGroup() -> some View {return _ModifiedView(self, _Mod(name: "geometryGroup", args: ["group": "1"]))}
    public func grayscale(_ amount: Double) -> some View { var m = _Mod(name: "grayscale", args: ["amount": "\(amount)"]); return _ModifiedView(self, m) }
    public func gridCellAnchor(_ anchor: UnitPoint) -> some View {return _ModifiedView(self, _Mod(name: "gridCellAnchor", args: ["x": "\(anchor.x)", "y": "\(anchor.y)"]))}
    public func gridCellColumns(_ count: Int) -> some View {return _ModifiedView(self, _Mod(name: "gridCellColumns", args: ["count": "\(count)"]))}
    public func gridCellUnsizedAxes(_ axes: Axis.Set) -> some View {return _ModifiedView(self, _Mod(name: "gridCellUnsizedAxes", args: ["axes": "\(axes.rawValue)"]))}
    public func gridColumnAlignment(_ guide: HorizontalAlignment) -> some View {return _ModifiedView(self, _Mod(name: "gridColumnAlignment", args: ["guide": guide.raw]))}
    public func handlesExternalEvents(preferring: Set<String>, allowing: Set<String>) -> some View {return _ModifiedView(self, _Mod(name: "handlesExternalEvents"))}
    public func headerProminence(_ prominence: Prominence) -> some View {return _ModifiedView(self, _Mod(name: "headerProminence", args: ["prominence": "\(prominence)"]))}
    public func horizontalRadioGroupLayout() -> some View {return _ModifiedView(self, _Mod(name: "horizontalRadioGroupLayout"))}
    public func hoverEffectDisabled(_ disabled: Bool = true) -> some View {return _ModifiedView(self, _Mod(name: "hoverEffectDisabled", args: ["disabled": disabled ? "1" : "0"]))}
    public func hoverEffectGroup(id: String? = nil, in namespace: Namespace.ID, behavior: HoverEffectGroup.Behavior = .activatesGroup) -> some View {return _ModifiedView(self, _Mod(name: "hoverEffectGroup"))}
    public func hueRotation(_ angle: Angle) -> some View { var m = _Mod(name: "hueRotation"); m.rotationDegrees = angle.degrees; return _ModifiedView(self, m) }
    public func immersiveEnvironmentPicker<Content>(@ViewBuilder content: () -> Content) -> some View {return _ModifiedView(self, _Mod(name: "immersiveEnvironmentPicker"))}
    public func inspectorColumnWidth(min: CGFloat? = nil, ideal: CGFloat, max: CGFloat? = nil) -> some View {return _ModifiedView(self, _Mod(name: "inspectorColumnWidth"))}
    public func interactionActivityTrackingTag(_ tag: String) -> some View {return _ModifiedView(self, _Mod(name: "interactionActivityTrackingTag"))}
    public func interactiveDismissDisabled(_ isDisabled: Bool = true) -> some View {return _ModifiedView(self, _Mod(name: "interactiveDismissDisabled"))}
    public func invalidatableContent(_ invalidatable: Bool = true) -> some View {return _ModifiedView(self, _Mod(name: "invalidatableContent"))}
    public func labeledContentStyle<S>(_ style: S) -> some View {
        var m = _Mod(name: "labeledContentStyle", args: ["style": "\(S.self)"]); m.styleName = "\(S.self)"
        m.styleBody = { child in
            guard let st = style as? any LabeledContentStyle else { return child }
            let kids = _flatten(child.children)
            let lbl = kids.first ?? child
            let cnt = kids.count > 1 ? kids[1] : child
            let cfg = LabeledContentStyleConfiguration(label: LabeledContentStyleConfiguration.Label(lbl), content: LabeledContentStyleConfiguration.Content(cnt))
            return _renderAny(st.makeBody(configuration: cfg))
        }
        return _ModifiedView(self, m)
    }
    public func labelsHidden() -> some View {return _ModifiedView(self, _Mod(name: "labelsHidden", args: ["hidden": "1"]))}
    public func labelsVisibility(_ visibility: Visibility) -> some View {return _ModifiedView(self, _Mod(name: "labelsVisibility", args: ["hidden": visibility == .hidden ? "1" : "0"]))}
    public func layerEffect(_ shader: Shader, maxSampleOffset: CGSize, isEnabled: Bool = true) -> some View {return _ModifiedView(self, _Mod(name: "layerEffect"))}
    public func layoutDirectionBehavior(_ behavior: LayoutDirectionBehavior) -> some View {return _ModifiedView(self, _Mod(name: "layoutDirectionBehavior"))}
    public func listItemTint(_ tint: ListItemTint?) -> some View {return _ModifiedView(self, _Mod(name: "listItemTint", args: ["tint": tint.map { "\($0)" } ?? "nil"]))}
    public func listRowBackground<V: View>(_ view: V?) -> some View { var m = _Mod(name: "listRowBackground"); if let v = view { m.builder = { _renderAny(v) } }; return _ModifiedView(self, m) }
    public func listRowHoverEffect(_ effect: HoverEffect?) -> some View {return _ModifiedView(self, _Mod(name: "listRowHoverEffect"))}
    public func listRowHoverEffectDisabled(_ disabled: Bool = true) -> some View {return _ModifiedView(self, _Mod(name: "listRowHoverEffectDisabled"))}
    public func listRowPlatterColor(_ color: Color?) -> some View { var m = _Mod(name: "listRowPlatterColor", args: ["hex": color?.hexString ?? "nil"]); m.color = color; return _ModifiedView(self, m) }
    public func listRowSeparatorTint(_ color: Color?, edges: VerticalEdge.Set = .all) -> some View { var m = _Mod(name: "listRowSeparatorTint", args: ["hex": color?.hexString ?? "nil"]); m.color = color; return _ModifiedView(self, m) }
    public func listRowSpacing(_ spacing: CGFloat?) -> some View {return _ModifiedView(self, _Mod(name: "listRowSpacing", args: ["spacing": "\(spacing ?? 0)"]))}
    public func listSectionSeparator(_ visibility: Visibility, edges: VerticalEdge.Set = .all) -> some View {return _ModifiedView(self, _Mod(name: "listSectionSeparator", args: ["visible": visibility == .hidden ? "0" : "1"]))}
    public func listSectionSeparatorTint(_ color: Color?, edges: VerticalEdge.Set = .all) -> some View { var m = _Mod(name: "listSectionSeparatorTint", args: ["hex": color?.hexString ?? "nil"]); m.color = color; return _ModifiedView(self, m) }
    public func listSectionSpacing(_ spacing: ListSectionSpacing) -> some View {return _ModifiedView(self, _Mod(name: "listSectionSpacing", args: ["spacing": "\(spacing.rawValue)"]))}
    public func luminanceToAlpha() -> some View {return _ModifiedView(self, _Mod(name: "luminanceToAlpha", args: ["on": "1"]))}
    public func matchedGeometryEffect<ID: Hashable>(id: ID, in namespace: Namespace.ID, properties: MatchedGeometryProperties = .frame, anchor: UnitPoint = .center, isSource: Bool = true) -> some View { var m = _Mod(name: "matchedGeometryEffect", args: ["id": "\(id)", "isSource": isSource ? "1" : "0", "properties": "\(properties.rawValue)"]); m.matchedID = "\(id)"; m.matchedIsSource = isSource; return _ModifiedView(self, m) }
    public func matchedTransitionSource(id: some Hashable, in namespace: Namespace.ID) -> some View {return _ModifiedView(self, _Mod(name: "matchedTransitionSource", args: ["id": "\(id)"]))}
    public func materialActiveAppearance(_ appearance: MaterialActiveAppearance) -> some View {return _ModifiedView(self, _Mod(name: "materialActiveAppearance", args: ["appearance": "\(appearance)"]))}
    public func menuActionDismissBehavior(_ behavior: MenuActionDismissBehavior) -> some View {return _ModifiedView(self, _Mod(name: "menuActionDismissBehavior", args: ["behavior": "\(behavior)"]))}
    public func menuButtonStyle<S>(_ style: S) -> some View {return _ModifiedView(self, _Mod(name: "menuButtonStyle", args: ["style": "\(S.self)"]))}
    public func menuIndicator(_ visibility: Visibility) -> some View {return _ModifiedView(self, _Mod(name: "menuIndicator", args: ["visible": visibility == .hidden ? "0" : "1"]))}
    public func menuOrder(_ order: MenuOrder) -> some View {return _ModifiedView(self, _Mod(name: "menuOrder", args: ["order": "\(order)"]))}
    public func modifierKeyAlternate<V: View>(_ modifiers: EventModifiers, @ViewBuilder _ alternate: () -> V) -> some View {return _ModifiedView(self, _Mod(name: "modifierKeyAlternate", args: ["modifiers": "\(modifiers.rawValue)"]))}
    public func monospaced(_ isActive: Bool = true) -> some View {return _ModifiedView(self, _Mod(name: "monospaced", args: ["on": isActive ? "1" : "0"]))}
    public func moveDisabled(_ isDisabled: Bool) -> some View {return _ModifiedView(self, _Mod(name: "moveDisabled", args: ["disabled": isDisabled ? "1" : "0"]))}
    public func navigationBarBackButtonHidden(_ hidesBackButton: Bool = true) -> some View {return _ModifiedView(self, _Mod(name: "navigationBarBackButtonHidden", args: ["hidden": hidesBackButton ? "1" : "0"]))}
    public func navigationBarHidden(_ hidden: Bool) -> some View {return _ModifiedView(self, _Mod(name: "navigationBarHidden", args: ["hidden": hidden ? "1" : "0"]))}
    public func navigationBarItems<L, T>(leading: L, trailing: T) -> some View {return _ModifiedView(self, _Mod(name: "navigationBarItems"))}
    public func navigationBarTitleDisplayMode(_ displayMode: NavigationBarItem.TitleDisplayMode) -> some View {return _ModifiedView(self, _Mod(name: "navigationBarTitleDisplayMode"))}
    public func navigationSplitViewColumnWidth(_ width: CGFloat) -> some View {return _ModifiedView(self, _Mod(name: "navigationSplitViewColumnWidth", args: ["width": "\(width)"]))}
    public func navigationSubtitle(_ subtitle: Text) -> some View {return _ModifiedView(self, _Mod(name: "navigationSubtitle"))}
    public func navigationTransition(_ style: some NavigationTransition) -> some View {return _ModifiedView(self, _Mod(name: "navigationTransition"))}
    public func onContinueUserActivity(_ activityType: String, perform action: @escaping (NSUserActivity) -> ()) -> some View {return _ModifiedView(self, _Mod(name: "onContinueUserActivity"))}
    public func onContinuousHover<C: CoordinateSpaceProtocol>(coordinateSpace: C = .local, perform action: @escaping (HoverPhase) -> Void) -> some View { var m = _Mod(name: "onContinuousHover"); m.hoverClosure = { on in action(on ? .active(.zero) : .ended) }; return _ModifiedView(self, m) }
    public func onDeleteCommand(perform action: (() -> Void)?) -> some View { var m = _Mod(name: "onDeleteCommand"); m.commandAction = action; return _ModifiedView(self, m) }
    public func onExitCommand(perform action: (() -> Void)?) -> some View { var m = _Mod(name: "onExitCommand"); m.commandAction = action; return _ModifiedView(self, m) }
    public func onLongTouchGesture(minimumDuration: Double = 0.5, perform action: @escaping () -> Void, onTouchingChanged: ((Bool) -> Void)? = nil) -> some View {return _ModifiedView(self, _Mod(name: "onLongTouchGesture"))}
    public func onMoveCommand(perform action: ((MoveCommandDirection) -> Void)?) -> some View {return _ModifiedView(self, _Mod(name: "onMoveCommand"))}
    public func onPencilDoubleTap(perform action: @escaping (_ value: PencilDoubleTapGestureValue) -> Void) -> some View {return _ModifiedView(self, _Mod(name: "onPencilDoubleTap"))}
    public func onPencilSqueeze(perform action: @escaping (_ phase: PencilSqueezeGesturePhase) -> Void) -> some View {return _ModifiedView(self, _Mod(name: "onPencilSqueeze"))}
    public func onPlayPauseCommand(perform action: (() -> Void)?) -> some View { var m = _Mod(name: "onPlayPauseCommand"); m.commandAction = action; return _ModifiedView(self, m) }
    public func onScrollTargetVisibilityChange<ID: Hashable>(idType: ID.Type, threshold: Double = 0.5, _ action: @escaping ([ID]) -> Void) -> some View {return _ModifiedView(self, _Mod(name: "onScrollTargetVisibilityChange", args: ["threshold": "\(threshold)"]))}
    public func ornament<Content>(visibility: Visibility = .automatic, attachmentAnchor: OrnamentAttachmentAnchor, contentAlignment: Alignment = .center, @ViewBuilder ornament: () -> Content) -> some View {return _ModifiedView(self, _Mod(name: "ornament"))}
    public func pageCommand<V>(value: Binding<V>, in bounds: ClosedRange<V>, step: V = 1) -> some View {return _ModifiedView(self, _Mod(name: "pageCommand"))}
    public func paletteSelectionEffect(_ effect: PaletteSelectionEffect) -> some View {return _ModifiedView(self, _Mod(name: "paletteSelectionEffect"))}
    public func persistentSystemOverlays(_ visibility: Visibility) -> some View {return _ModifiedView(self, _Mod(name: "persistentSystemOverlays"))}
    public func pointerStyle(_ style: PointerStyle?) -> some View {return _ModifiedView(self, _Mod(name: "pointerStyle", args: ["style": style.map { "\($0)" } ?? "nil"]))}
    public func pointerVisibility(_ visibility: Visibility) -> some View {return _ModifiedView(self, _Mod(name: "pointerVisibility", args: ["visible": visibility == .hidden ? "0" : "1"]))}
    public func prefersDefaultFocus(_ prefersDefaultFocus: Bool = true, in namespace: Namespace.ID) -> some View {return _ModifiedView(self, _Mod(name: "prefersDefaultFocus", args: ["prefers": prefersDefaultFocus ? "1" : "0"]))}
    public func presentationBackground<S>(_ style: S) -> some View { var m = _Mod(name: "presentationBackground"); m.shapeStyleValue = style; return _ModifiedView(self, m) }
    public func presentationBackgroundInteraction(_ interaction: PresentationBackgroundInteraction) -> some View {return _ModifiedView(self, _Mod(name: "presentationBackgroundInteraction"))}
    public func presentationCompactAdaptation(_ adaptation: PresentationAdaptation) -> some View {return _ModifiedView(self, _Mod(name: "presentationCompactAdaptation"))}
    public func presentationContentInteraction(_ behavior: PresentationContentInteraction) -> some View {return _ModifiedView(self, _Mod(name: "presentationContentInteraction"))}
    public func presentationCornerRadius(_ cornerRadius: CGFloat?) -> some View { var m = _Mod(name: "presentationCornerRadius"); m.cornerRadiusValue = cornerRadius; return _ModifiedView(self, m) }
    public func presentationDetents(_ detents: Set<PresentationDetent>) -> some View {return _ModifiedView(self, _Mod(name: "presentationDetents"))}
    public func presentationDragIndicator(_ visibility: Visibility) -> some View {return _ModifiedView(self, _Mod(name: "presentationDragIndicator"))}
    public func presentationSizing(_ sizing: some PresentationSizing) -> some View {return _ModifiedView(self, _Mod(name: "presentationSizing"))}
    public func presentedWindowStyle<S>(_ style: S) -> some View {return _ModifiedView(self, _Mod(name: "presentedWindowStyle"))}
    public func presentedWindowToolbarStyle<S>(_ style: S) -> some View {return _ModifiedView(self, _Mod(name: "presentedWindowToolbarStyle"))}
    public func previewDevice(_ value: PreviewDevice?) -> some View {return _ModifiedView(self, _Mod(name: "previewDevice", args: ["device": value?.rawValue ?? ""]))}
    public func previewDisplayName(_ value: String?) -> some View {return _ModifiedView(self, _Mod(name: "previewDisplayName", args: ["name": value ?? ""]))}
    public func previewInterfaceOrientation(_ value: InterfaceOrientation) -> some View {return _ModifiedView(self, _Mod(name: "previewInterfaceOrientation", args: ["orientation": "\(value)"]))}
    public func projectionEffect(_ transform: ProjectionTransform) -> some View { var m = _Mod(name: "projectionEffect"); m.projection = transform; return _ModifiedView(self, m) }
    public func renameAction(_ isFocused: FocusState<Bool>.Binding) -> some View {return _ModifiedView(self, _Mod(name: "renameAction", args: ["focused": isFocused.wrappedValue ? "1" : "0"]))}
    public func replaceDisabled(_ isDisabled: Bool = true) -> some View {return _ModifiedView(self, _Mod(name: "replaceDisabled", args: ["disabled": isDisabled ? "1" : "0"]))}
    public func rotation3DEffect(_ angle: Angle, axis: (x: CGFloat, y: CGFloat, z: CGFloat), anchor: UnitPoint = .center, anchorZ: CGFloat = 0, perspective: CGFloat = 1) -> some View { var m = _Mod(name: "rotation3DEffect"); m.rotation3DAngle = angle.degrees; m.rotation3DAxis = axis; m.rotationAnchor = anchor; return _ModifiedView(self, m) }
    public func rotationEffect(_ angle: Angle, anchor: UnitPoint = .center) -> some View { var m = _Mod(name: "rotationEffect"); m.rotationDegrees = angle.degrees; m.rotationAnchor = anchor; return _ModifiedView(self, m) }
    public func saturation(_ amount: Double) -> some View { var m = _Mod(name: "saturation", args: ["amount": "\(amount)"]); return _ModifiedView(self, m) }
    public func scaleEffect(_ scale: CGSize, anchor: UnitPoint = .center) -> some View { var m = _Mod(name: "scaleEffect"); m.scaleX = scale.width; m.scaleY = scale.height; m.scaleAnchor = anchor; return _ModifiedView(self, m) }
    public func scaleEffect(_ scale: CGFloat, anchor: UnitPoint = .center) -> some View { var m = _Mod(name: "scaleEffect"); m.scaleX = scale; m.scaleY = scale; m.scaleAnchor = anchor; return _ModifiedView(self, m) }
    public func scaleEffect(x: CGFloat = 1, y: CGFloat = 1, anchor: UnitPoint = .center) -> some View { var m = _Mod(name: "scaleEffect"); m.scaleX = x; m.scaleY = y; m.scaleAnchor = anchor; return _ModifiedView(self, m) }
    public func scrollBounceBehavior(_ behavior: ScrollBounceBehavior, axes: Axis.Set = [.vertical]) -> some View {return _ModifiedView(self, _Mod(name: "scrollBounceBehavior"))}
    public func scrollContentBackground(_ visibility: Visibility) -> some View {return _ModifiedView(self, _Mod(name: "scrollContentBackground", args: ["visible": visibility == .hidden ? "0" : "1"]))}
    public func scrollDisabled(_ disabled: Bool) -> some View {return _ModifiedView(self, _Mod(name: "scrollDisabled"))}
    public func scrollDismissesKeyboard(_ mode: ScrollDismissesKeyboardMode) -> some View {return _ModifiedView(self, _Mod(name: "scrollDismissesKeyboard"))}
    public func scrollIndicators(_ visibility: ScrollIndicatorVisibility, axes: Axis.Set = [.vertical, .horizontal]) -> some View {return _ModifiedView(self, _Mod(name: "scrollIndicators"))}
    public func scrollIndicatorsFlash(trigger value: some Equatable) -> some View {return _ModifiedView(self, _Mod(name: "scrollIndicatorsFlash", args: ["trigger": "\(value)"]))}
    public func scrollInputBehavior(_ behavior: ScrollInputBehavior, for input: ScrollInputKind) -> some View {return _ModifiedView(self, _Mod(name: "scrollInputBehavior"))}
    public func scrollTransition(_ configuration: ScrollTransitionConfiguration = .identity, axis: Axis? = nil, transition: @escaping @Sendable (EmptyVisualEffect, ScrollTransitionPhase) -> some VisualEffect) -> some View { var m = _Mod(name: "scrollTransition", args: ["axis": axis == nil ? "auto" : "\(axis!.rawValue)"]); m.scrollTransitionClosure = { phase in _ = transition(EmptyVisualEffect(), phase) }; return _ModifiedView(self, m) }
    public func searchCompletion(_ completion: String) -> some View {return _ModifiedView(self, _Mod(name: "searchCompletion"))}
    public func searchDictationBehavior(_ dictationBehavior: TextInputDictationBehavior) -> some View {return _ModifiedView(self, _Mod(name: "searchDictationBehavior", args: ["behavior": "\(dictationBehavior)"]))}
    public func searchFocused(_ binding: FocusState<Bool>.Binding) -> some View {return _ModifiedView(self, _Mod(name: "searchFocused", args: ["value": "\(binding.wrappedValue)"]))}
    public func searchPresentationToolbarBehavior(_ behavior: SearchPresentationToolbarBehavior) -> some View {return _ModifiedView(self, _Mod(name: "searchPresentationToolbarBehavior", args: ["behavior": "\(behavior)"]))}
    public func searchScopes<V, S>(_ scope: Binding<V>, @ViewBuilder scopes: () -> S) -> some View {return _ModifiedView(self, _Mod(name: "searchScopes"))}
    public func searchSuggestions<S>(@ViewBuilder _ suggestions: () -> S) -> some View {return _ModifiedView(self, _Mod(name: "searchSuggestions"))}
    public func sectionActions<Content: View>(@ViewBuilder content: () -> Content) -> some View { let n = _renderAny(content()); return _ModifiedView(self, _Mod(name: "sectionActions", builder: { n })) }
    public func sensoryFeedback<T: Equatable>(_ feedback: SensoryFeedback, trigger: T) -> some View { var m = _Mod(name: "sensoryFeedback", args: ["feedback": "SensoryFeedback(rawValue: \(feedback.rawValue))"]); m.sensoryClosure = { _ = feedback }; return _ModifiedView(self, m) }
    public func speechAdjustedPitch(_ value: Double) -> some View {return _ModifiedView(self, _Mod(name: "speechAdjustedPitch", args: ["value": "\(value)"]))}
    public func speechAlwaysIncludesPunctuation(_ value: Bool = true) -> some View {return _ModifiedView(self, _Mod(name: "speechAlwaysIncludesPunctuation", args: ["value": value ? "1" : "0"]))}
    public func speechAnnouncementsQueued(_ value: Bool = true) -> some View {return _ModifiedView(self, _Mod(name: "speechAnnouncementsQueued", args: ["value": value ? "1" : "0"]))}
    public func speechSpellsOutCharacters(_ value: Bool = true) -> some View {return _ModifiedView(self, _Mod(name: "speechSpellsOutCharacters", args: ["value": value ? "1" : "0"]))}
    public func springLoadingBehavior(_ behavior: SpringLoadingBehavior) -> some View {return _ModifiedView(self, _Mod(name: "springLoadingBehavior"))}
    public func statusBar(hidden: Bool) -> some View {return _ModifiedView(self, _Mod(name: "statusBar", args: ["hidden": hidden ? "1" : "0"]))}
    public func statusBarHidden(_ hidden: Bool = true) -> some View {return _ModifiedView(self, _Mod(name: "statusBarHidden", args: ["hidden": hidden ? "1" : "0"]))}
    public func submitScope(_ isBlocking: Bool = true) -> some View {return _ModifiedView(self, _Mod(name: "submitScope", args: ["blocking": isBlocking ? "1" : "0"]))}
    public func supportedVolumeViewpoints(_ viewpoints: SquareAzimuth.Set) -> some View {return _ModifiedView(self, _Mod(name: "supportedVolumeViewpoints"))}
    public func swipeActions<T: View>(edge: HorizontalEdge = .trailing, allowsFullSwipe: Bool = true, @ViewBuilder content: () -> T) -> some View { let n = _renderAny(content()); var m = _Mod(name: "swipeActions", args: ["edge": "\(edge.rawValue)", "full": allowsFullSwipe ? "1" : "0"]); m.swipeBuilder = { n }; return _ModifiedView(self, m) }
    public func symbolEffectsRemoved(_ isEnabled: Bool = true) -> some View {return _ModifiedView(self, _Mod(name: "symbolEffectsRemoved", args: ["removed": isEnabled ? "1" : "0"]))}
    public func symbolVariant(_ variant: SymbolVariants) -> some View {return _ModifiedView(self, _Mod(name: "symbolVariant", args: ["variant": "\(variant)" ]))}
    public func tabViewCustomization(_ customization: Binding<TabViewCustomization>?) -> some View {return _ModifiedView(self, _Mod(name: "tabViewCustomization", args: ["customized": customization == nil ? "0" : "1"]))}
    public func tabViewSidebarBottomBar<Content: View>(@ViewBuilder content: () -> Content) -> some View { let n = _renderAny(content()); return _ModifiedView(self, _Mod(name: "tabViewSidebarBottomBar", builder: { n })) }
    public func tabViewSidebarFooter<Content: View>(@ViewBuilder content: () -> Content) -> some View { let n = _renderAny(content()); return _ModifiedView(self, _Mod(name: "tabViewSidebarFooter", builder: { n })) }
    public func tabViewSidebarHeader<Content: View>(@ViewBuilder content: () -> Content) -> some View { let n = _renderAny(content()); return _ModifiedView(self, _Mod(name: "tabViewSidebarHeader", builder: { n })) }
    public func tableColumnHeaders(_ visibility: Visibility) -> some View {return _ModifiedView(self, _Mod(name: "tableColumnHeaders", args: ["visible": visibility == .hidden ? "0" : "1"]))}
    public func textInputCompletion(_ completion: String) -> some View {return _ModifiedView(self, _Mod(name: "textInputCompletion"))}
    public func textInputSuggestions<S>(@ViewBuilder _ suggestions: () -> S) -> some View {return _ModifiedView(self, _Mod(name: "textInputSuggestions"))}
    public func textRenderer<T>(_ renderer: T) -> some View {return _ModifiedView(self, _Mod(name: "textRenderer"))}
    public func textSelectionAffinity(_ affinity: TextSelectionAffinity) -> some View {return _ModifiedView(self, _Mod(name: "textSelectionAffinity", args: ["affinity": "\(affinity)"]))}
    public func toolbarBackgroundVisibility(_ visibility: Visibility, for bars: ToolbarPlacement...) -> some View {return _ModifiedView(self, _Mod(name: "toolbarBackgroundVisibility", args: ["visible": visibility == .hidden ? "0" : "1"]))}
    public func toolbarColorScheme(_ colorScheme: ColorScheme?, for bars: ToolbarPlacement...) -> some View {return _ModifiedView(self, _Mod(name: "toolbarColorScheme"))}
    public func toolbarItemHidden(_ hidden: Bool = true) -> some View {return _ModifiedView(self, _Mod(name: "toolbarItemHidden", args: ["hidden": hidden ? "1" : "0"]))}
    public func toolbarRole(_ role: ToolbarRole) -> some View {return _ModifiedView(self, _Mod(name: "toolbarRole"))}
    public func toolbarTitleDisplayMode(_ mode: ToolbarTitleDisplayMode) -> some View {return _ModifiedView(self, _Mod(name: "toolbarTitleDisplayMode"))}
    public func toolbarTitleMenu<C: View>(@ViewBuilder content: () -> C) -> some View { let n = _renderAny(content()); return _ModifiedView(self, _Mod(name: "toolbarTitleMenu", builder: { n })) }
    public func toolbarVisibility(_ visibility: Visibility, for bars: ToolbarPlacement...) -> some View {return _ModifiedView(self, _Mod(name: "toolbarVisibility"))}
    public func touchBarCustomizationLabel(_ label: Text) -> some View {return _ModifiedView(self, _Mod(name: "touchBarCustomizationLabel", args: ["label": _textString(label)]))}
    public func touchBarItemPresence(_ presence: TouchBarItemPresence) -> some View {return _ModifiedView(self, _Mod(name: "touchBarItemPresence", args: ["presence": "\(presence)"]))}
    public func touchBarItemPrincipal(_ principal: Bool = true) -> some View {return _ModifiedView(self, _Mod(name: "touchBarItemPrincipal", args: ["principal": principal ? "1" : "0"]))}
    public func transaction(_ transform: @escaping (inout Transaction) -> Void) -> some View { var m = _Mod(name: "transaction"); m.transactionClosure = transform; return _ModifiedView(self, m) }
    public func transformEffect(_ transform: CGAffineTransform) -> some View { var m = _Mod(name: "transformEffect"); m.affineTransform = transform; return _ModifiedView(self, m) }
    public func transformEnvironment<V>(_ keyPath: WritableKeyPath<EnvironmentValues, V>, transform: @escaping (inout V) -> Void) -> some View { var m = _Mod(name: "transformEnvironment"); m.transformEnvClosure = { env in transform(&env[keyPath: keyPath]) }; return _ModifiedView(self, m) }
    public func typeSelectEquivalent(_ text: Text?) -> some View {return _ModifiedView(self, _Mod(name: "typeSelectEquivalent"))}
    public func unredacted() -> some View {return _ModifiedView(self, _Mod(name: "unredacted", args: ["reason": "0"]))}
    public func userActivity(_ activityType: String, isActive: Bool = true, _ update: @escaping (NSUserActivity) -> ()) -> some View {return _ModifiedView(self, _Mod(name: "userActivity"))}
    public func windowDismissBehavior(_ behavior: WindowInteractionBehavior) -> some View {return _ModifiedView(self, _Mod(name: "windowDismissBehavior", args: ["behavior": "\(behavior)"]))}
    public func windowFullScreenBehavior(_ behavior: WindowInteractionBehavior) -> some View {return _ModifiedView(self, _Mod(name: "windowFullScreenBehavior"))}
    public func windowMinimizeBehavior(_ behavior: WindowInteractionBehavior) -> some View {return _ModifiedView(self, _Mod(name: "windowMinimizeBehavior", args: ["behavior": "\(behavior)"]))}
    public func windowResizeBehavior(_ behavior: WindowInteractionBehavior) -> some View {return _ModifiedView(self, _Mod(name: "windowResizeBehavior", args: ["behavior": "\(behavior)"]))}
    public func windowToolbarFullScreenVisibility(_ visibility: WindowToolbarFullScreenVisibility) -> some View {return _ModifiedView(self, _Mod(name: "windowToolbarFullScreenVisibility", args: ["visibility": "\(visibility)"]))}
    public func writingToolsBehavior(_ behavior: WritingToolsBehavior) -> some View {return _ModifiedView(self, _Mod(name: "writingToolsBehavior"))}
}
