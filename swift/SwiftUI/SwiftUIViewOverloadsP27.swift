// P27.3z+13: remaining Apple View-extension modifier overloads (133 signatures
// from SwiftUI/SwiftUICore swiftinterface). Behaviour reuses the existing
// _ModifiedView / AccessibilityAttachmentModifier render paths.

// ---- Supporting helpers ----------------------------------------------------

extension CustomHoverEffect where Self == AutomaticHoverEffect {
    public static var automatic: AutomaticHoverEffect { return AutomaticHoverEffect() }
}
extension EmptyHoverEffectContent: Sendable {}

extension View {
    // ---- accessibility labeled forms --------------------------------------
    public func accessibility(activationPoint: CGPoint) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(activationPoint: activationPoint)) }
    public func accessibility(addTraits traits: AccessibilityTraits) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(addTraits: traits)) }
    public func accessibility(hidden: Bool) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(isHidden: hidden)) }
    public func accessibility(hint: Text) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(hint: _textString(hint))) }
    public func accessibility(identifier: String) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(identifier: identifier)) }
    public func accessibility(inputLabels: [Text]) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(inputLabels: inputLabels.map { _textString($0) })) }
    public func accessibility(label: Text) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(label: _textString(label))) }
    public func accessibility(removeTraits traits: AccessibilityTraits) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(removeTraits: traits)) }
    public func accessibility(selectionIdentifier: AnyHashable) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(identifier: "\(selectionIdentifier)")) }
    public func accessibility(sortPriority: Double) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(sortPriority: sortPriority)) }

    public func accessibilityAction<Label: View>(action: @escaping () -> Void, @ViewBuilder label: () -> Label) -> some View { return _ModifiedView(self, _Mod(name: "accessibilityAction", action: action)) }
    public func accessibilityActions<Content: View>(@ViewBuilder _ content: () -> Content) -> some View { let n = _renderAny(content()); return _ModifiedView(self, _Mod(name: "accessibilityActions", builder: { n })) }
    public func accessibilityActivationPoint(_ activationPoint: CGPoint) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(activationPoint: activationPoint)) }
    public func accessibilityDragPoint(_ point: UnitPoint, description: Text) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(dragPoint: point)) }
    public func accessibilityDropPoint(_ point: UnitPoint, description: Text) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(dropPoint: point)) }
    public func accessibilityFocused(_ condition: AccessibilityFocusState<Bool>.Binding) -> some View { return _ModifiedView(self, _Mod(name: "accessibilityFocused")) }
    public func accessibilityHidden(_ hidden: Bool, isEnabled: Bool) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(isHidden: isEnabled ? hidden : nil)) }
    public func accessibilityHint(_ hint: Text, isEnabled: Bool) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(hint: isEnabled ? _textString(hint) : nil)) }
    public func accessibilityIdentifier(_ identifier: String, isEnabled: Bool) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(identifier: isEnabled ? identifier : nil)) }
    public func accessibilityLabel<V: View>(@ViewBuilder content: (_ label: PlaceholderContentView<Self>) -> V) -> some View { return _ModifiedView(self, _Mod(name: "accessibilityLabel")) }
    public func accessibilityQuickAction<Style: AccessibilityQuickActionStyle, Content: View>(style: Style, isActive: Binding<Bool>, @ViewBuilder content: () -> Content) -> some View { return _ModifiedView(self, _Mod(name: "accessibilityQuickAction")) }
    public func accessibilityRespondsToUserInteraction(_ respondsToUserInteraction: Bool = true) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(responds: respondsToUserInteraction)) }
    public func accessibilityRotor<EntryModel, ID: Hashable>(_ rotorLabel: Text, entries: [EntryModel], entryID: KeyPath<EntryModel, ID>, entryLabel: KeyPath<EntryModel, String>) -> some View { return _ModifiedView(self, _Mod(name: "accessibilityRotor")) }
    public func accessibilityRotor<EntryModel: Identifiable>(_ rotorLabel: Text, entries: [EntryModel], entryLabel: KeyPath<EntryModel, String>) -> some View { return _ModifiedView(self, _Mod(name: "accessibilityRotor")) }
    public func accessibilityRotor(_ label: Text, textRanges: [Range<String.Index>]) -> some View { return _ModifiedView(self, _Mod(name: "accessibilityRotor")) }
    public func accessibilityShowsLargeContentViewer() -> some View { return _ModifiedView(self, _Mod(name: "accessibilityShowsLargeContentViewer")) }
    public func accessibilityValue(_ valueDescription: Text, isEnabled: Bool) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(value: isEnabled ? _textString(valueDescription) : nil)) }

    // ---- sheets / alerts / dialogs ----------------------------------------
    public func actionSheet(isPresented: Binding<Bool>, content: () -> ActionSheet) -> some View { let a = content(); var m = _Mod(name: "actionSheet", args: ["title": a.title], isPresented: { isPresented.wrappedValue }); m.actionSheetTitle = a.title; return _ModifiedView(self, m) }
    public func alert<A: View, T>(_ titleKey: LocalizedStringKey, isPresented: Binding<Bool>, presenting data: T?, @ViewBuilder actions: (T) -> A) -> some View { return _ModifiedView(self, _Mod(name: "alert", isPresented: { isPresented.wrappedValue })) }
    public func alert(isPresented: Binding<Bool>, content: () -> Alert) -> some View { return _ModifiedView(self, _Mod(name: "alert", isPresented: { isPresented.wrappedValue })) }
    public func alert<E: LocalizedError, A: View>(isPresented: Binding<Bool>, error: E?, @ViewBuilder actions: () -> A) -> some View { return _ModifiedView(self, _Mod(name: "alert", isPresented: { isPresented.wrappedValue })) }
    public func alert<Item: Identifiable>(item: Binding<Item?>, content: (Item) -> Alert) -> some View { return _ModifiedView(self, _Mod(name: "alert", isPresented: { item.wrappedValue != nil })) }
    public func confirmationDialog<A: View, T>(_ titleKey: LocalizedStringKey, isPresented: Binding<Bool>, titleVisibility: Visibility = .automatic, presenting data: T?, @ViewBuilder actions: (T) -> A) -> some View { return _ModifiedView(self, _Mod(name: "confirmationDialog", isPresented: { isPresented.wrappedValue })) }
    public func dialogSuppressionToggle(isSuppressed: Binding<Bool>) -> some View { return _ModifiedView(self, _Mod(name: "dialogSuppressionToggle")) }

    // ---- preference values ------------------------------------------------
    public func backgroundPreferenceValue<K: PreferenceKey, V: View>(_ key: K.Type, alignment: Alignment = .center, @ViewBuilder _ transform: @escaping (K.Value) -> V) -> some View { var m = _Mod(name: "backgroundPreferenceValue", args: ["key": "\(K.self)", "align": "\(alignment.h.raw)/\(alignment.v.raw)"]); m.prefKey = "\(K.self)"; m.prefDefault = K.defaultValue; m.prefTransform = { acc, v in acc = transform(v as! K.Value) }; return _ModifiedView(self, m) }
    @_disfavoredOverload public func backgroundPreferenceValue<K: PreferenceKey, V: View>(_v0: Void = (), _ key: K.Type, alignment: Alignment, @ViewBuilder _ transform: @escaping (K.Value) -> V) -> some View { return _ModifiedView(self, _Mod(name: "backgroundPreferenceValue")) }
    public func overlayPreferenceValue<K: PreferenceKey, V: View>(_ key: K.Type, alignment: Alignment = .center, @ViewBuilder _ transform: @escaping (K.Value) -> V) -> some View { var m = _Mod(name: "overlayPreferenceValue", args: ["key": "\(K.self)", "align": "\(alignment.h.raw)/\(alignment.v.raw)"]); m.prefKey = "\(K.self)"; m.prefDefault = K.defaultValue; m.prefTransform = { acc, v in acc = transform(v as! K.Value) }; return _ModifiedView(self, m) }
    @_disfavoredOverload public func overlayPreferenceValue<K: PreferenceKey, V: View>(_v0: Void = (), _ key: K.Type, alignment: Alignment, @ViewBuilder _ transform: @escaping (K.Value) -> V) -> some View { return _ModifiedView(self, _Mod(name: "overlayPreferenceValue")) }

    // ---- containers / layout ----------------------------------------------
    public func containerBackground<V: View>(for container: ContainerBackgroundPlacement, alignment: Alignment = .center, @ViewBuilder content: () -> V) -> some View { let n = _renderAny(content()); return _ModifiedView(self, _Mod(name: "containerBackground", args: ["placement": "\(container.rawValue)", "align": "\(alignment.h.raw)/\(alignment.v.raw)"], builder: { n })) }
    public func containerRelativeFrame(_ axes: Axis.Set, alignment: Alignment = .center) -> some View { return _ModifiedView(self, _Mod(name: "containerRelativeFrame", args: ["axes": "\(axes.rawValue)", "align": "\(alignment.h.raw)/\(alignment.v.raw)"])) }
    public func containerRelativeFrame(_ axes: Axis.Set, alignment: Alignment = .center, _ length: @escaping (CGFloat, Int) -> CGFloat) -> some View { return _ModifiedView(self, _Mod(name: "containerRelativeFrame", args: ["axes": "\(axes.rawValue)", "align": "\(alignment.h.raw)/\(alignment.v.raw)"], containerRelativeLength: length)) }
    public func containerRelativeFrame(_ axes: Axis.Set, count: Int, span: Int = 1, spacing: CGFloat, alignment: Alignment = .center) -> some View { return _ModifiedView(self, _Mod(name: "containerRelativeFrame", args: ["axes": "\(axes.rawValue)", "count": "\(count)", "span": "\(span)", "align": "\(alignment.h.raw)/\(alignment.v.raw)"])) }
    public func contentMargins(_ length: CGFloat, for placement: ContentMarginPlacement = .automatic) -> some View { return _ModifiedView(self, _Mod(name: "contentMargins", args: ["top": "\(length)", "leading": "\(length)", "bottom": "\(length)", "trailing": "\(length)", "edges": "15"])) }
    public func contentShape<S: Shape>(_ kind: ContentShapeKinds, _ shape: S, eoFill: Bool = false) -> some View { return _ModifiedView(self, _Mod(name: "contentShape")) }
    public func contextMenu<MenuItems: View>(_ contextMenu: ContextMenu<MenuItems>?) -> some View { return _ModifiedView(self, _Mod(name: "contextMenu")) }
    public func defaultScrollAnchor(_ anchor: UnitPoint?, for role: ScrollAnchorRole) -> some View { return _ModifiedView(self, _Mod(name: "defaultScrollAnchor")) }
    public func scenePadding(_ padding: ScenePadding, edges: Edge.Set = .all) -> some View { return _ModifiedView(self, _Mod(name: "scenePadding", args: ["edges": "\(edges.rawValue)", "length": padding == .standard ? "16" : "8"])) }
    public func safeAreaPadding(_ edges: Edge.Set = .all, _ length: CGFloat? = nil) -> some View { return _ModifiedView(self, _Mod(name: "safeAreaPadding", args: ["edges": "\(edges.rawValue)", "length": "\(length ?? 8)"])) }
    public func inspectorColumnWidth(_ width: CGFloat) -> some View { return _ModifiedView(self, _Mod(name: "inspectorColumnWidth")) }
    public func presentationBackground<V: View>(alignment: Alignment = .center, @ViewBuilder content: () -> V) -> some View { return _ModifiedView(self, _Mod(name: "presentationBackground")) }
    public func presentationCompactAdaptation(horizontal horizontalAdaptation: PresentationAdaptation, vertical verticalAdaptation: PresentationAdaptation) -> some View { return _ModifiedView(self, _Mod(name: "presentationCompactAdaptation")) }
    public func presentationDetents(_ detents: Set<PresentationDetent>, selection: Binding<PresentationDetent>) -> some View { return _ModifiedView(self, _Mod(name: "presentationDetents")) }
    public func popover<Item: Identifiable, Content: View>(item: Binding<Item?>, attachmentAnchor: PopoverAttachmentAnchor = .rect(Anchor<CGRect>.Source(CGRect.zero)), arrowEdge: Edge = .top, @ViewBuilder content: @escaping (Item) -> Content) -> some View { return _ModifiedView(self, _Mod(name: "popover", isPresented: { item.wrappedValue != nil })) }

    // ---- digital crown ----------------------------------------------------
    @_disfavoredOverload public func digitalCrownRotation<V: BinaryFloatingPoint>(_ binding: Binding<V>) -> some View { return _ModifiedView(self, _Mod(name: "digitalCrownRotation")) }
    public func digitalCrownRotation<V: BinaryFloatingPoint>(_ binding: Binding<V>, from minValue: V, through maxValue: V, sensitivity: DigitalCrownRotationalSensitivity = .high, isContinuous: Bool = false, isHapticFeedbackEnabled: Bool = true, onChange: @escaping (DigitalCrownEvent) -> Void = { _ in }, onIdle: @escaping () -> Void = {}) -> some View { return _ModifiedView(self, _Mod(name: "digitalCrownRotation")) }
    public func digitalCrownRotation<V: BinaryFloatingPoint>(_ binding: Binding<V>, onChange: @escaping (DigitalCrownEvent) -> Void = { _ in }, onIdle: @escaping () -> Void = {}) -> some View { return _ModifiedView(self, _Mod(name: "digitalCrownRotation")) }
    public func digitalCrownRotation<V: BinaryFloatingPoint>(detent: Binding<V>, from minValue: V, through maxValue: V, by stride: V.Stride, sensitivity: DigitalCrownRotationalSensitivity = .high, isContinuous: Bool = false, isHapticFeedbackEnabled: Bool = true, onChange: @escaping (DigitalCrownEvent) -> Void = { _ in }, onIdle: @escaping () -> Void = {}) -> some View where V.Stride: BinaryFloatingPoint { return _ModifiedView(self, _Mod(name: "digitalCrownRotation")) }
    public func digitalCrownAccessory(_ visibility: Visibility) -> some View { return _ModifiedView(self, _Mod(name: "digitalCrownAccessory")) }

    // ---- environment ------------------------------------------------------
    public func environment<T: AnyObject & Observation.Observable>(_ object: T?) -> some View { return _ModifiedView(self, _Mod(name: "environmentObject")) }

    // ---- files ------------------------------------------------------------
    public func fileExporter<D: FileDocument>(isPresented: Binding<Bool>, document: D?, contentTypes: [UTType] = [], defaultFilename: String? = nil, onCompletion: @escaping (Result<URL, any Error>) -> Void, onCancellation: @escaping () -> Void = {}) -> some View { return _ModifiedView(self, _Mod(name: "fileExporter", isPresented: { isPresented.wrappedValue })) }
    public func fileExporter<C: Collection>(isPresented: Binding<Bool>, documents: C, contentType: UTType, onCompletion: @escaping (_ result: Result<[URL], any Error>) -> Void) -> some View where C.Element: FileDocument { return _ModifiedView(self, _Mod(name: "fileExporter", isPresented: { isPresented.wrappedValue })) }
    public func fileExporter<C: Collection>(isPresented: Binding<Bool>, documents: C, contentTypes: [UTType] = [], onCompletion: @escaping (Result<[URL], any Error>) -> Void, onCancellation: @escaping () -> Void = {}) -> some View where C.Element: FileDocument { return _ModifiedView(self, _Mod(name: "fileExporter", isPresented: { isPresented.wrappedValue })) }
    public func fileExporter<T: Transferable>(isPresented: Binding<Bool>, item: T?, contentTypes: [UTType] = [], defaultFilename: String? = nil, onCompletion: @escaping (Result<URL, any Error>) -> Void, onCancellation: @escaping () -> Void = {}) -> some View { return _ModifiedView(self, _Mod(name: "fileExporter", isPresented: { isPresented.wrappedValue })) }
    public func fileExporter<C: Collection, T: Transferable>(isPresented: Binding<Bool>, items: C, contentTypes: [UTType] = [], onCompletion: @escaping (Result<[URL], any Error>) -> Void, onCancellation: @escaping () -> Void = {}) -> some View where T == C.Element { return _ModifiedView(self, _Mod(name: "fileExporter", isPresented: { isPresented.wrappedValue })) }
    public func fileImporter(isPresented: Binding<Bool>, allowedContentTypes: [UTType], allowsMultipleSelection: Bool, onCompletion: @escaping (_ result: Result<[URL], any Error>) -> Void) -> some View { return _ModifiedView(self, _Mod(name: "fileImporter", isPresented: { isPresented.wrappedValue })) }
    public func fileMover<C: Collection>(isPresented: Binding<Bool>, files: C, onCompletion: @escaping (_ result: Result<[URL], any Error>) -> Void) -> some View where C.Element == URL { return _ModifiedView(self, _Mod(name: "fileMover", isPresented: { isPresented.wrappedValue })) }

    // ---- focus ------------------------------------------------------------
    public func focusable(_ isFocusable: Bool = true, interactions: FocusInteractions) -> some View { return _ModifiedView(self, _Mod(name: "focusable")) }
    public func focusable(_ isFocusable: Bool = true, onFocusChange: @escaping (_ isFocused: Bool) -> Void = { _ in }) -> some View { return _ModifiedView(self, _Mod(name: "focusable")) }
    public func focused<Value: Hashable>(_ binding: FocusState<Value>.Binding, equals value: Value) -> some View { return _ModifiedView(self, _Mod(name: "focused")) }
    public func focusedSceneValue<T>(_ keyPath: WritableKeyPath<FocusedValues, T?>, _ value: T) -> some View { return _ModifiedView(self, _Mod(name: "focusedSceneValue", args: ["value": "\(value)"])) }
    public func focusedValue<Value>(_ keyPath: WritableKeyPath<FocusedValues, Value?>, _ value: Value) -> some View { return _ModifiedView(self, _Mod(name: "focusedValue", args: ["value": "\(value)"])) }
    public func searchFocused<V: Hashable>(_ binding: FocusState<V>.Binding, equals value: V) -> some View { return _ModifiedView(self, _Mod(name: "searchFocused", args: ["value": "\(value)"])) }

    // ---- styles / gestures ------------------------------------------------
    public func foregroundStyle<S1: ShapeStyle, S2: ShapeStyle>(_ primary: S1, _ secondary: S2) -> some View { var m = _Mod(name: "foregroundStyle"); m.shapeStyleValue = primary; if let c = primary as? Color { m.color = c }; return _ModifiedView(self, m) }
    public func foregroundStyle<S1: ShapeStyle, S2: ShapeStyle, S3: ShapeStyle>(_ primary: S1, _ secondary: S2, _ tertiary: S3) -> some View { var m = _Mod(name: "foregroundStyle"); m.shapeStyleValue = primary; return _ModifiedView(self, m) }
    public func gesture<T: Gesture>(_ gesture: T, isEnabled: Bool) -> some View { var m = _Mod(name: "gesture", args: ["enabled": isEnabled ? "1" : "0"]); m.gestureKind = "gesture"; return _ModifiedView(self, m) }
    public func gesture<T: Gesture>(_ gesture: T, name: String, isEnabled: Bool = true) -> some View { var m = _Mod(name: "gesture", args: ["name": name, "enabled": isEnabled ? "1" : "0"]); m.gestureKind = "gesture"; return _ModifiedView(self, m) }
    public func highPriorityGesture<T: Gesture>(_ gesture: T, isEnabled: Bool) -> some View { var m = _Mod(name: "highPriorityGesture", args: ["enabled": isEnabled ? "1" : "0"]); m.gestureKind = "highPriorityGesture"; return _ModifiedView(self, m) }
    public func highPriorityGesture<T: Gesture>(_ gesture: T, name: String, isEnabled: Bool = true) -> some View { var m = _Mod(name: "highPriorityGesture", args: ["name": name]); m.gestureKind = "highPriorityGesture"; return _ModifiedView(self, m) }
    public func simultaneousGesture<T: Gesture>(_ gesture: T, isEnabled: Bool) -> some View { var m = _Mod(name: "simultaneousGesture", args: ["enabled": isEnabled ? "1" : "0"]); m.gestureKind = "simultaneousGesture"; return _ModifiedView(self, m) }
    public func simultaneousGesture<T: Gesture>(_ gesture: T, name: String, isEnabled: Bool = true) -> some View { var m = _Mod(name: "simultaneousGesture", args: ["name": name]); m.gestureKind = "simultaneousGesture"; return _ModifiedView(self, m) }
    public func hoverEffect(_ effect: some CustomHoverEffect = .automatic, isEnabled: Bool = true) -> some View { return _ModifiedView(self, _Mod(name: "hoverEffect", args: ["enabled": isEnabled ? "1" : "0"])) }
    public func hoverEffect(_ effect: some CustomHoverEffect, in group: HoverEffectGroup?, isEnabled: Bool = true) -> some View { return _ModifiedView(self, _Mod(name: "hoverEffect", args: ["enabled": isEnabled ? "1" : "0"])) }
    public func hoverEffect(in group: HoverEffectGroup? = nil, isEnabled: Bool = true, body: @escaping (EmptyHoverEffectContent, Bool, GeometryProxy) -> some HoverEffectContent) -> some View { return _ModifiedView(self, _Mod(name: "hoverEffect", args: ["enabled": isEnabled ? "1" : "0"])) }
    public func hoverEffectGroup() -> some View { return _ModifiedView(self, _Mod(name: "hoverEffectGroup")) }
    public func hoverEffectGroup(_ group: HoverEffectGroup?) -> some View { return _ModifiedView(self, _Mod(name: "hoverEffectGroup")) }

    // ---- text / keyboard --------------------------------------------------
    public func italic(_ isActive: Bool = true) -> some View { return _ModifiedView(self, _Mod(name: "italic", args: ["on": isActive ? "1" : "0"])) }
    public func keyboardShortcut(_ shortcut: KeyboardShortcut) -> some View { return _ModifiedView(self, _Mod(name: "keyboardShortcut", args: ["key": "\(shortcut.key.character)", "mods": "\(shortcut.modifiers.rawValue)"])) }
    public func keyboardShortcut(_ key: KeyEquivalent, modifiers: EventModifiers = .command, localization: KeyboardShortcut.Localization) -> some View { return _ModifiedView(self, _Mod(name: "keyboardShortcut", args: ["key": "\(key.character)", "mods": "\(modifiers.rawValue)"])) }
    public func lineLimit(_ limit: Int, reservesSpace: Bool) -> some View { return _ModifiedView(self, _Mod(name: "lineLimit", args: ["n": "\(limit)", "reserves": reservesSpace ? "1" : "0"])) }
    public func listRowSeparator(_ visibility: Visibility, edges: VerticalEdge.Set = .all) -> some View { return _ModifiedView(self, _Mod(name: "rowSeparator", args: ["visible": visibility == .visible ? "1" : "0"])) }
    public func matchedTransitionSource(id: some Hashable, in namespace: Namespace.ID, configuration: (EmptyMatchedTransitionSourceConfiguration) -> some MatchedTransitionSourceConfiguration) -> some View { return _ModifiedView(self, _Mod(name: "matchedTransitionSource")) }
    public func navigationBarItems<L: View>(leading: L) -> some View { return _ModifiedView(self, _Mod(name: "navigationBarItems")) }
    public func navigationBarItems<T: View>(trailing: T) -> some View { return _ModifiedView(self, _Mod(name: "navigationBarItems")) }
    public func navigationBarTitle(_ title: Text) -> some View { return _ModifiedView(self, _Mod(name: "navTitle", args: ["title": _textString(title)])) }
    public func navigationDestination<V: View>(isPresented: Binding<Bool>, @ViewBuilder destination: () -> V) -> some View { return _ModifiedView(self, _Mod(name: "navigationDestination", isPresented: { isPresented.wrappedValue })) }
    public func navigationDestination<D: Hashable, C: View>(item: Binding<D?>, @ViewBuilder destination: @escaping (D) -> C) -> some View { return _ModifiedView(self, _Mod(name: "navigationDestination", isPresented: { item.wrappedValue != nil })) }
    public func navigationDocument<D: Transferable, I1: Transferable, I2: Transferable>(_ document: D, preview: SharePreview<I1, I2>) -> some View { return _ModifiedView(self, _Mod(name: "navigationDocument")) }
    public func navigationSplitViewColumnWidth(min: CGFloat? = nil, ideal: CGFloat, max: CGFloat? = nil) -> some View { return _ModifiedView(self, _Mod(name: "navigationSplitViewColumnWidth", args: ["width": "\(ideal)"])) }
    public func onChange<V: Equatable>(of value: V, initial: Bool = false, _ action: @escaping (_ oldValue: V, _ newValue: V) -> Void) -> some View { var m = _Mod(name: "onChange", args: ["value": "\(value)", "initial": initial ? "1" : "0"]); m.onChangeAction = { action(value, value) }; m.onChangeInitial = initial; return _ModifiedView(self, m) }
    public func onDrop(of supportedContentTypes: [UTType], delegate: any DropDelegate) -> some View { return _ModifiedView(self, _Mod(name: "onDrop")) }
    public func onKeyPress(_ key: KeyEquivalent, phases: KeyPress.Phases, action: @escaping (KeyPress) -> KeyPress.Result) -> some View { return _ModifiedView(self, _Mod(name: "onKeyPress")) }
    public func onKeyPress(keys: Set<KeyEquivalent>, phases: KeyPress.Phases = [.down, .repeat], action: @escaping (KeyPress) -> KeyPress.Result) -> some View { return _ModifiedView(self, _Mod(name: "onKeyPress")) }
    public func onLongPressGesture(minimumDuration: Double = 0.5, perform action: @escaping () -> Void, onPressingChanged: ((Bool) -> Void)? = nil) -> some View { return _ModifiedView(self, _Mod(name: "onLongPress", action: action)) }
    @_disfavoredOverload public func onLongPressGesture(minimumDuration: Double = 0.5, pressing: ((Bool) -> Void)? = nil, perform action: @escaping () -> Void) -> some View { return _ModifiedView(self, _Mod(name: "onLongPress", action: action)) }
    public func onPasteCommand<Payload>(of supportedContentTypes: [UTType], validator: @escaping ([NSItemProvider]) -> Payload?, perform payloadAction: @escaping (Payload) -> Void) -> some View { return _ModifiedView(self, _Mod(name: "onPasteCommand")) }
    @_disfavoredOverload public func onTapGesture(count: Int = 1, coordinateSpace: CoordinateSpace = .local, perform action: @escaping (CGPoint) -> Void) -> some View { return _ModifiedView(self, _Mod(name: "onTap")) }
    public func scrollIndicatorsFlash(onAppear: Bool) -> some View { return _ModifiedView(self, _Mod(name: "scrollIndicatorsFlash", args: ["onAppear": onAppear ? "1" : "0"])) }
    public func scrollPosition(id: Binding<(some Hashable)?>, anchor: UnitPoint? = nil) -> some View { return _ModifiedView(self, _Mod(name: "scrollPosition")) }
    public func scrollTransition(topLeading: ScrollTransitionConfiguration, bottomTrailing: ScrollTransitionConfiguration, axis: Axis? = nil, transition: @escaping @Sendable (EmptyVisualEffect, ScrollTransitionPhase) -> some VisualEffect) -> some View { var m = _Mod(name: "scrollTransition", args: ["axis": axis == nil ? "auto" : "\(axis!.rawValue)"]); m.scrollTransitionClosure = { phase in _ = transition(EmptyVisualEffect(), phase) }; return _ModifiedView(self, m) }
    public func searchScopes<V: Hashable, S: View>(_ scope: Binding<V>, activation: SearchScopeActivation, @ViewBuilder _ scopes: () -> S) -> some View { return _ModifiedView(self, _Mod(name: "searchScopes")) }
    public func searchSuggestions(_ visibility: Visibility, for placements: SearchSuggestionsPlacement.Set) -> some View { return _ModifiedView(self, _Mod(name: "searchSuggestions")) }

    // ---- searchable overloads ---------------------------------------------
    public func searchable<S: View>(text: Binding<String>, placement: SearchFieldPlacement = .automatic, prompt: Text? = nil, @ViewBuilder suggestions: () -> S) -> some View { return _ModifiedView(self, _Mod(name: "searchable")) }
    public func searchable<C: RandomAccessCollection & RangeReplaceableCollection, T: View>(text: Binding<String>, tokens: Binding<C>, placement: SearchFieldPlacement = .automatic, prompt: Text? = nil, @ViewBuilder token: @escaping (C.Element) -> T) -> some View where C.Element: Identifiable { return _ModifiedView(self, _Mod(name: "searchable")) }
    public func searchable<C: RandomAccessCollection & RangeReplaceableCollection, T: View>(text: Binding<String>, tokens: Binding<C>, isPresented: Binding<Bool>, placement: SearchFieldPlacement = .automatic, prompt: Text? = nil, @ViewBuilder token: @escaping (C.Element) -> T) -> some View where C.Element: Identifiable { return _ModifiedView(self, _Mod(name: "searchable")) }
    public func searchable<C: RandomAccessCollection & RangeReplaceableCollection, T: View>(text: Binding<String>, tokens: Binding<C>, suggestedTokens: Binding<C>, placement: SearchFieldPlacement = .automatic, prompt: Text? = nil, @ViewBuilder token: @escaping (C.Element) -> T) -> some View where C: MutableCollection, C.Element: Identifiable { return _ModifiedView(self, _Mod(name: "searchable")) }
    public func searchable<C: RandomAccessCollection & RangeReplaceableCollection, T: View>(text: Binding<String>, tokens: Binding<C>, suggestedTokens: Binding<C>, isPresented: Binding<Bool>, placement: SearchFieldPlacement = .automatic, prompt: Text? = nil, @ViewBuilder token: @escaping (C.Element) -> T) -> some View where C.Element: Identifiable { return _ModifiedView(self, _Mod(name: "searchable")) }
    public func searchable<C: RandomAccessCollection & RangeReplaceableCollection>(text: Binding<String>, editableTokens: Binding<C>, placement: SearchFieldPlacement = .automatic, prompt: Text? = nil, @ViewBuilder token: @escaping (Binding<C.Element>) -> some View) -> some View where C.Element: Identifiable { return _ModifiedView(self, _Mod(name: "searchable")) }
    public func searchable<C: RandomAccessCollection & RangeReplaceableCollection>(text: Binding<String>, editableTokens: Binding<C>, isPresented: Binding<Bool>, placement: SearchFieldPlacement = .automatic, prompt: Text? = nil, @ViewBuilder token: @escaping (Binding<C.Element>) -> some View) -> some View where C.Element: Identifiable { return _ModifiedView(self, _Mod(name: "searchable")) }

    // ---- sensory feedback -------------------------------------------------
    public func sensoryFeedback<T: Equatable>(_ feedback: SensoryFeedback, trigger: T, condition: @escaping (_ oldValue: T, _ newValue: T) -> Bool) -> some View { var m = _Mod(name: "sensoryFeedback", args: ["feedback": "SensoryFeedback(rawValue: \(feedback.rawValue))"]); m.sensoryClosure = { _ = feedback }; return _ModifiedView(self, m) }
    public func sensoryFeedback<T: Equatable>(trigger: T, _ feedback: @escaping (_ oldValue: T, _ newValue: T) -> SensoryFeedback?) -> some View { let f = feedback(trigger, trigger); var m = _Mod(name: "sensoryFeedback", args: ["feedback": f.map { "SensoryFeedback(rawValue: \($0.rawValue))" } ?? "feedback"]); m.sensoryClosure = { _ = f }; return _ModifiedView(self, m) }

    // ---- text / toolbar / misc --------------------------------------------
    public func strikethrough(_ isActive: Bool = true, pattern: Text.LineStyle.Pattern = .solid, color: Color? = nil) -> some View { return _ModifiedView(self, _Mod(name: "strikethrough", args: ["on": isActive ? "1" : "0"])) }
    public func underline(_ isActive: Bool = true, pattern: Text.LineStyle.Pattern = .solid, color: Color? = nil) -> some View { return _ModifiedView(self, _Mod(name: "underline", args: ["on": isActive ? "1" : "0"])) }
    public func tag<V: Hashable>(_ tag: V, includeOptional: Bool = true) -> some View { return _ModifiedView(self, _Mod(name: "tag", args: ["tag": "\(tag)"])) }
    public func textInputSuggestions<Data: RandomAccessCollection, Content: View>(_ data: Data, @ViewBuilder content: @escaping (Data.Element) -> Content) -> some View where Data.Element: Identifiable { return _ModifiedView(self, _Mod(name: "textInputSuggestions")) }
    public func textInputSuggestions<Data: RandomAccessCollection, ID: Hashable, Content: View>(_ data: Data, id: KeyPath<Data.Element, ID>, @ViewBuilder content: @escaping (Data.Element) -> Content) -> some View { return _ModifiedView(self, _Mod(name: "textInputSuggestions")) }
    public func toolbar(_ visibility: Visibility, for bars: ToolbarPlacement...) -> some View { return _ModifiedView(self, _Mod(name: "toolbar", args: ["visibility": "\(visibility)"])) }
    public func toolbar<Content: CustomizableToolbarContent>(id: String, @ToolbarContentBuilder content: () -> Content) -> some View { return _ModifiedView(self, _Mod(name: "toolbar", args: ["id": id])) }
    public func touchBar<Content: View>(@ViewBuilder content: () -> Content) -> some View { let n = _renderAny(content()); return _ModifiedView(self, _Mod(name: "touchBar", builder: { n })) }
    public func transaction(value: some Equatable, _ transform: @escaping (inout Transaction) -> Void) -> some View { return _ModifiedView(self, _Mod(name: "transaction")) }
    public func userActivity<P>(_ activityType: String, element: P?, _ update: @escaping (P, NSUserActivity) -> ()) -> some View { return _ModifiedView(self, _Mod(name: "userActivity")) }
    public func animation<V: View>(_ animation: Animation?, @ViewBuilder body: (PlaceholderContentView<Self>) -> V) -> some View { return _ModifiedView(self, _Mod(name: "animation", anim: animation)) }
    public func fullScreenCover<Content: View>(isPresented: Binding<Bool>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping () -> Content) -> some View { var m = _Mod(name: "fullScreenCover", isPresented: { isPresented.wrappedValue }); m.fullScreenBuilder = { _renderAny(content()) }; return _ModifiedView(self, m) }
    public func fullScreenCover<Item: Identifiable, Content: View>(item: Binding<Item?>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping (Item) -> Content) -> some View { var m = _Mod(name: "fullScreenCover", isPresented: { item.wrappedValue != nil }); m.fullScreenBuilder = { if let it = item.wrappedValue { return _renderAny(content(it)) }; return _VNode(kind: "Empty") }; return _ModifiedView(self, m) }
}

extension Text {
    public func italic(_ isActive: Bool) -> Text { return isActive ? italic() : self }
    public func underline(_ isActive: Bool = true, pattern: Text.LineStyle.Pattern, color: Color? = nil) -> Text { return self }
    public func strikethrough(_ isActive: Bool = true, pattern: Text.LineStyle.Pattern, color: Color? = nil) -> Text { return self }
}
