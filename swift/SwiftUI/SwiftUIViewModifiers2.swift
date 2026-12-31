func _styleLabel(_ child: _VNode) -> _VNode {
    if child.kind == "Button" || child.kind == "Toggle" || child.kind == "Label" || child.kind == "Picker" || child.kind == "ProgressView" || child.kind == "TextField" {
        return child.children.first ?? child
    }
    return child
}

func _styleIcon(_ child: _VNode) -> _VNode {
    let kids = _flatten(child.children)
    if kids.count > 1 { return kids[1] }
    return _VNode(kind: "Empty")
}

// P27.3e: remaining SwiftUI View modifiers that don't depend on unimplemented external
// frameworks (KeyframeAnimator / PhaseAnimator / SymbolEffect / preview / text scale / navigationDocument).
extension Text {
    public struct Scale: Hashable, Sendable {
        var rawValue: Int
        public static let `default` = Scale(rawValue: 0)
        public static let secondary = Scale(rawValue: 1)
        public init(rawValue: Int) { self.rawValue = rawValue }
    }
}
public protocol SymbolEffect {
    var isDiscrete: Bool { get }
}
extension SymbolEffect {
    public var isDiscrete: Bool { return false }
}
public struct SymbolEffectOptions: Hashable, Sendable {
    public var isRepeating: Bool = false
    public var repeatCount: Int? = nil
    public var speed: Double? = nil
    public var isNonRepeating: Bool { return !isRepeating }
    public init() {}
    public static let `default` = SymbolEffectOptions()
    public func repeating(_ count: Int? = nil) -> SymbolEffectOptions { return self }
    public func speed(_ speed: Double) -> SymbolEffectOptions { return self }
}
public protocol IndefiniteSymbolEffect: SymbolEffect {}
public protocol DiscreteSymbolEffect: SymbolEffect {}
public struct AnyIndefiniteSymbolEffect: IndefiniteSymbolEffect, Sendable { public init() {} }
public struct AnyDiscreteSymbolEffect: DiscreteSymbolEffect, Sendable { public init() {} }
public struct ReplaceSymbolEffect: DiscreteSymbolEffect, Sendable { public init() {} }
public struct BounceSymbolEffect: DiscreteSymbolEffect, Sendable { public init() {} }
public struct PulseSymbolEffect: IndefiniteSymbolEffect, Sendable { public init() {} }
public struct VariableColorSymbolEffect: IndefiniteSymbolEffect, Sendable { public init() {} }
public struct ScaleSymbolEffect: IndefiniteSymbolEffect, Sendable { public init() {} }
public enum PreviewLayout {
    case sizeThatFits
    case fixed(width: CGFloat, height: CGFloat)
    case device
}
extension View {
    @_disfavoredOverload public func accessibilityRotor<Content: AccessibilityRotorContent>(_ label: Text, @ViewBuilder entries: @escaping () -> Content) -> some View { return _ModifiedView(self, _Mod(name: "accessibilityRotor")) }
    @_disfavoredOverload public func keyframeAnimator<Value: Animatable>(initialValue: Value, trigger: some Equatable, content: @escaping @Sendable (PlaceholderContentView<Self>) -> some View, keyframes: @escaping @Sendable (Value) -> some Keyframes<Value>) -> some View {
        var m = _Mod(name: "keyframeAnimator")
        m.keyframeValue = "\(initialValue)"
        let tl = KeyframeTimeline(initialValue: initialValue) { keyframes(initialValue) }
        m.keyframeDuration = tl.duration
        m.keyframeEval = { t in
            var ph = PlaceholderContentView(self)
            ph._override = _VNode(kind: "Empty")
            return _renderAny(content(ph))
        }
        let kf = keyframes(initialValue)
        m.keyframeContent = { child in { var ph = PlaceholderContentView(self); ph._override = child; return _renderAny(content(ph)) }() }
        _ = kf
        return _ModifiedView(self, m)
    }
    @_disfavoredOverload public func keyframeAnimator<Value: Animatable>(initialValue: Value, repeating: Bool = true, content: @escaping @Sendable (PlaceholderContentView<Self>) -> some View, keyframes: @escaping @Sendable (Value) -> some Keyframes<Value>) -> some View {
        var m = _Mod(name: "keyframeAnimator")
        m.keyframeValue = "\(initialValue)"
        let tl = KeyframeTimeline(initialValue: initialValue) { keyframes(initialValue) }
        m.keyframeDuration = tl.duration
        m.keyframeEval = { t in
            var ph = PlaceholderContentView(self)
            ph._override = _VNode(kind: "Empty")
            return _renderAny(content(ph))
        }
        let kf = keyframes(initialValue)
        m.keyframeContent = { child in { var ph = PlaceholderContentView(self); ph._override = child; return _renderAny(content(ph)) }() }
        _ = kf
        return _ModifiedView(self, m)
    }
    @_disfavoredOverload public func keyframeAnimator<Value: Animatable>(trigger: some Equatable, initialValue: Value, content: @escaping @Sendable (PlaceholderContentView<Self>) -> some View, keyframes: @escaping @Sendable (Value) -> some Keyframes<Value>) -> some View {
        var m = _Mod(name: "keyframeAnimator")
        m.keyframeValue = "\(initialValue)"
        let tl = KeyframeTimeline(initialValue: initialValue) { keyframes(initialValue) }
        m.keyframeDuration = tl.duration
        m.keyframeEval = { t in
            var ph = PlaceholderContentView(self)
            ph._override = _VNode(kind: "Empty")
            return _renderAny(content(ph))
        }
        let kf = keyframes(initialValue)
        m.keyframeContent = { child in { var ph = PlaceholderContentView(self); ph._override = child; return _renderAny(content(ph)) }() }
        _ = kf
        return _ModifiedView(self, m)
    }
    @_disfavoredOverload public func phaseAnimator<Phase: Equatable>(_ phases: some Sequence<Phase>, trigger: some Equatable, content: @escaping (PlaceholderContentView<Self>, Phase) -> some View, animation: @escaping (Phase) -> Animation? = { _ in .default }) -> some View {
        let arr = Array(phases)
        var m = _Mod(name: "phaseAnimator")
        m.phaseCount = arr.count
        m.phaseContent = { child, i in
            let phaseValue = arr[min(max(i, 0), arr.count - 1)]
            _ = animation(phaseValue)
            var wrapper = PlaceholderContentView(self)
            wrapper._override = child
            return _renderAny(content(wrapper, phaseValue))
        }
        // keep the trigger alive so views that change it re-render
        _ = trigger
        return _ModifiedView(self, m)
    }
    @_disfavoredOverload public func phaseAnimator<Phase: Equatable>(_ phases: some Sequence<Phase>, content: @escaping (PlaceholderContentView<Self>, Phase) -> some View, animation: @escaping (Phase) -> Animation? = { _ in .default }) -> some View {
        let arr = Array(phases)
        var m = _Mod(name: "phaseAnimator")
        m.phaseCount = arr.count
        m.phaseContent = { child, i in
            let phaseValue = arr[min(max(i, 0), arr.count - 1)]
            _ = animation(phaseValue)
            var wrapper = PlaceholderContentView(self)
            wrapper._override = child
            return _renderAny(content(wrapper, phaseValue))
        }
        return _ModifiedView(self, m)
    }
    @_disfavoredOverload public func symbolEffect<T: IndefiniteSymbolEffect>(_ effect: T, options: SymbolEffectOptions = .default, isActive: Bool = true) -> some View { return _ModifiedView(self, _Mod(name: "symbolEffect", args: ["effect": "\(T.self)", "active": isActive ? "1" : "0"])) }
    @_disfavoredOverload public func symbolEffect<T: DiscreteSymbolEffect>(_ effect: T, options: SymbolEffectOptions = .default) -> some View { return _ModifiedView(self, _Mod(name: "symbolEffect")) }
    @_disfavoredOverload public func symbolEffect<T: DiscreteSymbolEffect>(_ effect: T, options: SymbolEffectOptions = .default, value: Int) -> some View { return _ModifiedView(self, _Mod(name: "symbolEffect")) }
    @_disfavoredOverload public func symbolEffect<T: IndefiniteSymbolEffect>(_ effect: T, options: SymbolEffectOptions = .default, value: Bool) -> some View { return _ModifiedView(self, _Mod(name: "symbolEffect")) }
    @_disfavoredOverload public func textScale(_ scale: Text.Scale = .default, isEnabled: Bool = true) -> some View { let name: String = isEnabled ? (scale == .secondary ? "secondary" : "default") : "default"; return _ModifiedView(self, _Mod(name: "textScale", args: ["scale": name])) }
    @_disfavoredOverload public func navigationDocument<D: FileDocument>(_ document: D) -> some View { return _ModifiedView(self, _Mod(name: "navigationDocument")) }
    @_disfavoredOverload public func previewLayout(_ value: PreviewLayout) -> some View { return _ModifiedView(self, _Mod(name: "previewLayout", args: ["layout": "\(value)"])) }
    @_disfavoredOverload public func previewContext<C>(_ value: C) -> some View {return _ModifiedView(self, _Mod(name: "previewContext", args: ["type": "\(C.self)"]))}
    public func previewContext<C: PreviewContext>(_ value: C) -> some View {return _ModifiedView(self, _Mod(name: "previewContext", args: ["type": "\(C.self)"]))}
    @_disfavoredOverload public func typesettingLanguage(_ language: _TypesettingLanguageValue, isEnabled: Bool = true) -> some View { return _ModifiedView(self, _Mod(name: "typesettingLanguage")) }
    @_disfavoredOverload public func onVolumeViewpointChange(updateStrategy: VolumeViewpointUpdateStrategy = .supported, initial: Bool = true, _ action: @escaping (Viewpoint3D?, Viewpoint3D) -> Void) -> some View { return _ModifiedView(self, _Mod(name: "onVolumeViewpointChange")) }
}
public struct _TypesettingLanguageValue: Hashable, Sendable {
    public var code: String
    public init(_ code: String) { self.code = code }
}
// P27.3f: remaining View modifiers that are implementable with our current modules
// (Transferable / UTType / UserDefaults / Predicate / ObjectiveC.Selector / drag & drop).
extension View {
    @_disfavoredOverload public func defaultAppStorage(_ store: UserDefaults) -> some View { return _ModifiedView(self, _Mod(name: "defaultAppStorage", args: ["store": "UserDefaults"])) }
    @_disfavoredOverload public func indexViewStyle(_ style: IndexViewStyle) -> some View { return _ModifiedView(self, _Mod(name: "indexViewStyle", args: ["style": "\(style)"])) }
    @_disfavoredOverload public func copyable<T: Transferable>(_ payload: @autoclosure @escaping () -> T) -> some View { return _ModifiedView(self, _Mod(name: "copyable")) }
    public func copyable<T: Transferable>(_ payload: @autoclosure @escaping () -> [T]) -> some View { return _ModifiedView(self, _Mod(name: "copyable", args: ["count": "\(payload().count)"])) }
    @_disfavoredOverload public func cuttable<T: Transferable>(for payloadType: T.Type = T.self, action: @escaping ([T]) -> Void = { _ in }) -> some View { return _ModifiedView(self, _Mod(name: "cuttable")) }
    @_disfavoredOverload public func draggable<T: Transferable>(_ payload: @autoclosure @escaping () -> T) -> some View { return _ModifiedView(self, _Mod(name: "draggable", args: ["type": "\(T.self)"])) }
    @_disfavoredOverload public func dropDestination<T: Transferable>(for payloadType: T.Type = T.self, action: @escaping ([T], CGPoint) -> Bool, isTargeted: @escaping (Bool) -> Void = { _ in }) -> some View { return _ModifiedView(self, _Mod(name: "dropDestination", args: ["type": "\(T.self)"])) }
    @_disfavoredOverload public func itemProvider(_ action: (() -> NSItemProvider?)?) -> some View { return _ModifiedView(self, _Mod(name: "itemProvider")) }
    @_disfavoredOverload public func onCopyCommand(perform payloadAction: @escaping () -> [NSItemProvider]) -> some View { return _ModifiedView(self, _Mod(name: "onCopyCommand")) }
    @_disfavoredOverload public func onCutCommand(perform payloadAction: @escaping () -> [NSItemProvider]) -> some View { return _ModifiedView(self, _Mod(name: "onCutCommand")) }
    @_disfavoredOverload public func onPasteCommand(of supportedContentTypes: [UTType], perform payloadAction: @escaping ([NSItemProvider]) -> Void) -> some View { return _ModifiedView(self, _Mod(name: "onPasteCommand")) }
    @_disfavoredOverload public func onPasteCommand(of supportedContentTypes: [UTType], perform payloadAction: @escaping ([NSItemProvider]) -> Void, options: Any = ()) -> some View { return _ModifiedView(self, _Mod(name: "onPasteCommand")) }
    @_disfavoredOverload public func pasteDestination<T: Transferable>(for payloadType: T.Type = T.self, action: @escaping ([T]) -> Void) -> some View { return _ModifiedView(self, _Mod(name: "pasteDestination")) }
    @_disfavoredOverload public func onCommand(_ selector: Selector, perform action: (() -> Void)? = nil) -> some View { return _ModifiedView(self, _Mod(name: "onCommand")) }
    @_disfavoredOverload public func exportsItemProviders(_ contentTypes: [UTType], onExport: @escaping ([NSItemProvider]) -> Void) -> some View { return _ModifiedView(self, _Mod(name: "exportsItemProviders")) }
    public func exportsItemProviders(_ contentTypes: [UTType], onExport: @escaping () -> [NSItemProvider], onEdit: @escaping ([NSItemProvider]) -> Bool) -> some View { return _ModifiedView(self, _Mod(name: "exportsItemProviders", args: ["types": "\(contentTypes.count)"])) }
    public func importsItemProviders(_ contentTypes: [UTType], onImport: @escaping ([NSItemProvider]) -> Bool) -> some View { return _ModifiedView(self, _Mod(name: "importsItemProviders", args: ["types": "\(contentTypes.count)"])) }
    @_disfavoredOverload public func importsItemProviders(_ contentTypes: [UTType], onImport: @escaping ([NSItemProvider]) -> Void) -> some View { return _ModifiedView(self, _Mod(name: "importsItemProviders")) }
    @_disfavoredOverload public func exportableToServices<T: Transferable>(_ payload: @autoclosure @escaping () -> T) -> some View { return _ModifiedView(self, _Mod(name: "exportableToServices")) }
    @_disfavoredOverload public func importableFromServices<T: Transferable>(for payloadType: T.Type = T.self, action: @escaping ([T]) -> Bool) -> some View { return _ModifiedView(self, _Mod(name: "importableFromServices")) }
    @_disfavoredOverload public func fileDialogURLEnabled(_ predicate: Predicate<URL>) -> some View { return _ModifiedView(self, _Mod(name: "fileDialogURLEnabled")) }
    @_disfavoredOverload public func textContentType(_ textContentType: NSTextContentType?) -> some View { return _ModifiedView(self, _Mod(name: "textContentType")) }
    @_disfavoredOverload public func touchBar<Content: View>(_ touchBar: TouchBar<Content>) -> some View { return _ModifiedView(self, _Mod(name: "touchBar")) }
}
// P27.3g: Apple generic style modifiers (shadowing legacy Int overloads via @_disfavoredOverload).
extension View {
    @_disfavoredOverload public func buttonStyle<S: PrimitiveButtonStyle>(_ style: S) -> some View {
        var m = _Mod(name: "buttonStyle", args: ["style": "\(S.self)"]); m.styleName = "\(S.self)"
        m.styleBody = { child in
            let label = ButtonStyleConfiguration.Label(_styleLabel(child))
            let cfg = PrimitiveButtonStyleConfiguration(role: nil, label: label, action: {})
            return _renderAny(style.makeBody(configuration: cfg))
        }
        return _ModifiedView(self, m)
    }
    @_disfavoredOverload public func buttonStyle<S: ButtonStyle>(_ style: S) -> some View {
        var m = _Mod(name: "buttonStyle", args: ["style": "\(S.self)"]); m.styleName = "\(S.self)"
        m.styleBody = { child in
            let label = ButtonStyleConfiguration.Label(_styleLabel(child))
            let cfg = ButtonStyleConfiguration(role: nil, label: label, isPressed: false)
            return _renderAny(style.makeBody(configuration: cfg))
        }
        return _ModifiedView(self, m)
    }
    @_disfavoredOverload public func toggleStyle<S: ToggleStyle>(_ style: S) -> some View {
        var m = _Mod(name: "toggleStyle", args: ["style": "\(S.self)"]); m.styleName = "\(S.self)"
        m.styleBody = { child in
            let label = ToggleStyleConfiguration.Label(_styleLabel(child))
            let cfg = ToggleStyleConfiguration(label: label, isOn: .constant(true))
            return _renderAny(style.makeBody(configuration: cfg))
        }
        return _ModifiedView(self, m)
    }
    @_disfavoredOverload public func labelStyle<S: LabelStyle>(_ style: S) -> some View {
        var m = _Mod(name: "labelStyle", args: ["style": "\(S.self)"]); m.styleName = "\(S.self)"
        m.styleBody = { child in
            // Label nodes are [icon, title]; Button etc. are [label].
            let titleNode: _VNode
            if child.kind == "Label", let t = child.children.last { titleNode = t } else { titleNode = _styleLabel(child) }
            let iconNode: _VNode
            if child.kind == "Label", let ic = child.children.first { iconNode = ic } else { iconNode = _styleIcon(child) }
            let cfg = LabelStyleConfiguration(title: LabelStyleConfiguration.Title(titleNode), icon: LabelStyleConfiguration.Icon(iconNode))
            return _renderAny(style.makeBody(configuration: cfg))
        }
        return _ModifiedView(self, m)
    }
    @_disfavoredOverload public func pickerStyle<S: PickerStyle>(_ style: S) -> some View {
        var m = _Mod(name: "pickerStyle", args: ["style": "\(S.self)"]); m.styleName = "\(S.self)"
        m.styleBody = { child in _renderAny(style.makeBody(configuration: PickerStyleConfiguration())) }
        return _ModifiedView(self, m)
    }
    @_disfavoredOverload public func textFieldStyle<S: TextFieldStyle>(_ style: S) -> some View {
        var m = _Mod(name: "textFieldStyle", args: ["style": "\(S.self)"]); m.styleName = "\(S.self)"
        m.styleBody = { child in
            let cfg = TextFieldStyleConfiguration(AnyView(EmptyView()))
            return _renderAny(style.makeBody(configuration: cfg))
        }
        return _ModifiedView(self, m)
    }
    @_disfavoredOverload public func menuStyle<S: MenuStyle>(_ style: S) -> some View {
        var m = _Mod(name: "menuStyle", args: ["style": "\(S.self)"]); m.styleName = "\(S.self)"
        m.styleBody = { child in
            let cfg = MenuStyleConfiguration(label: MenuStyleConfiguration.Label(_styleLabel(child)), content: MenuStyleConfiguration.Content(child))
            return _renderAny(style.makeBody(configuration: cfg))
        }
        return _ModifiedView(self, m)
    }
    @_disfavoredOverload public func formStyle<S: FormStyle>(_ style: S) -> some View {
        var m = _Mod(name: "formStyle", args: ["style": "\(S.self)"]); m.styleName = "\(S.self)"
        m.styleBody = { child in _renderAny(style.makeBody(configuration: FormStyleConfiguration(content: FormStyleConfiguration.Content(child)))) }
        return _ModifiedView(self, m)
    }
    @_disfavoredOverload public func groupBoxStyle<S: GroupBoxStyle>(_ style: S) -> some View {
        var m = _Mod(name: "groupBoxStyle", args: ["style": "\(S.self)"]); m.styleName = "\(S.self)"
        m.styleBody = { child in
            let cfg = GroupBoxStyleConfiguration(label: GroupBoxStyleConfiguration.Label(_VNode(kind: "Empty")), content: GroupBoxStyleConfiguration.Content(child))
            return _renderAny(style.makeBody(configuration: cfg))
        }
        return _ModifiedView(self, m)
    }
    @_disfavoredOverload public func navigationSplitViewStyle<S: NavigationSplitViewStyle>(_ style: S) -> some View { return _ModifiedView(self, _Mod(name: "navigationSplitViewStyle", args: ["style": "\(S.self)"])) }
    @_disfavoredOverload public func tabViewStyle<S: TabViewStyle>(_ style: S) -> some View {
        var m = _Mod(name: "tabViewStyle", args: ["style": "\(S.self)"]); m.styleName = "\(S.self)"
        m.styleBody = { child in _renderAny(style.makeBody(configuration: TabViewStyleConfiguration(AnyView(EmptyView())))) }
        return _ModifiedView(self, m)
    }
    @_disfavoredOverload public func tableStyle<S: TableStyle>(_ style: S) -> some View {
        var m = _Mod(name: "tableStyle", args: ["style": "\(S.self)"]); m.styleName = "\(S.self)"
        m.styleBody = { child in _renderAny(style.makeBody(configuration: TableStyleConfiguration())) }
        return _ModifiedView(self, m)
    }
    @_disfavoredOverload public func textEditorStyle<S: TextEditorStyle>(_ style: S) -> some View {
        var m = _Mod(name: "textEditorStyle", args: ["style": "\(S.self)"])
        m.styleBody = { child in _renderAny(style.makeBody(configuration: TextEditorStyleConfiguration())) }
        return _ModifiedView(self, m)
    }
    @_disfavoredOverload public func navigationViewStyle<S: NavigationViewStyle>(_ style: S) -> some View { return _ModifiedView(self, _Mod(name: "navigationViewStyle", args: ["style": "\(S.self)"])) }
    @_disfavoredOverload public func controlSize(_ size: ControlSize) -> some View { return _ModifiedView(self, _Mod(name: "controlSize", args: ["size": "\(size)"])) }
    @_disfavoredOverload public func buttonBorderShape(_ shape: ButtonBorderShape) -> some View { return _ModifiedView(self, _Mod(name: "buttonBorderShape", args: ["shape": shape.name])) }
    @_disfavoredOverload public func listStyle<S: ListStyle>(_ style: S) -> some View { return _ModifiedView(self, _Mod(name: "listStyle", args: ["style": "\(S.self)"])) }
    @_disfavoredOverload public func windowStyle<S: WindowStyle>(_ style: S) -> some View { return _ModifiedView(self, _Mod(name: "windowStyle", args: ["style": "\(S.self)"])) }
    @_disfavoredOverload public func windowToolbarStyle<S: WindowToolbarStyle>(_ style: S) -> some View { return _ModifiedView(self, _Mod(name: "windowToolbarStyle", args: ["style": "\(S.self)"])) }
    @_disfavoredOverload public func menuBarExtraStyle<S: MenuBarExtraStyle>(_ style: S) -> some View { return _ModifiedView(self, _Mod(name: "menuBarExtraStyle", args: ["style": "\(S.self)"])) }
    @_disfavoredOverload public func badge(_ key: LocalizedStringKey) -> some View { return _ModifiedView(self, _Mod(name: "badge", args: ["text": key.key])) }
    @_disfavoredOverload public func badge(_ count: Text) -> some View { return _ModifiedView(self, _Mod(name: "badge")) }
}

extension View {
    @_disfavoredOverload public func progressViewStyle<S: ProgressViewStyle>(_ style: S) -> some View {
        var m = _Mod(name: "progressViewStyle", args: ["style": "\(S.self)"]); m.styleName = "\(S.self)"
        m.styleBody = { child in
            let frac = child.props["value"].flatMap { Double($0) }
            let cfg = ProgressViewStyleConfiguration(fractionCompleted: frac, label: nil, currentValueLabel: nil)
            return _renderAny(style.makeBody(configuration: cfg))
        }
        return _ModifiedView(self, m)
    }
    @_disfavoredOverload public func truncationMode(_ mode: Text.TruncationMode) -> some View { return _ModifiedView(self, _Mod(name: "truncationMode", args: ["mode": "\(mode)"])) }
    @_disfavoredOverload public func navigationTitle(_ titleKey: LocalizedStringKey) -> some View { return _ModifiedView(self, _Mod(name: "navTitle", args: ["title": titleKey.key])) }
    @_disfavoredOverload public func navigationTitle(_ title: Text) -> some View { return _ModifiedView(self, _Mod(name: "navTitle", args: ["title": String(describing: title)])) }
    @_disfavoredOverload public func help(_ textKey: LocalizedStringKey) -> some View { var m = _Mod(name: "help", args: ["text": textKey.key]); m.helpText = textKey.key; return _ModifiedView(self, m) }
    public func accessibilityLabel(_ label: LocalizedStringKey) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(label: label.key)) }
    public func accessibilityLabel(_ label: Text) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(label: _textString(label))) }
    @_disfavoredOverload public func accessibilityLabel(_ label: LocalizedStringKey, isEnabled: Bool) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(label: label.key)) }
    public func accessibilityLabel(_ label: Text, isEnabled: Bool) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier()) }
    @_disfavoredOverload public func accessibilityHint(_ hint: Text) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(hint: _textString(hint))) }
    @_disfavoredOverload public func accessibilityValue(_ value: Text) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(value: _textString(value))) }
}

extension View {
    @_disfavoredOverload public func accessibilityHint(_ hint: LocalizedStringKey) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(hint: hint.key)) }
    @_disfavoredOverload public func accessibilityValue(_ value: LocalizedStringKey) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(value: value.key)) }
    @_disfavoredOverload public func badge(_ count: Int) -> some View { return _ModifiedView(self, _Mod(name: "badge", args: ["n": "\(count)"])) }
}
extension ModifiedContent where Modifier == AccessibilityAttachmentModifier {
    func _copy(label: String? = nil, hint: String? = nil, value: String? = nil, identifier: String? = nil, isHidden: Bool? = nil,
               addTraits: AccessibilityTraits? = nil, sortPriority: Double? = nil, heading: AccessibilityHeadingLevel? = nil,
               inputLabels: [String]? = nil, actionKind: String? = nil, scrollAction: Bool = false, customContent: String? = nil) -> ModifiedContent<Content, Modifier> {
        var m = modifier
        m.label = label ?? m.label; m.hint = hint ?? m.hint; m.value = value ?? m.value
        m.identifier = identifier ?? m.identifier; m.isHidden = isHidden ?? m.isHidden
        m.addTraits = addTraits ?? m.addTraits; m.sortPriority = sortPriority ?? m.sortPriority
        m.heading = heading ?? m.heading; m.inputLabels = inputLabels ?? m.inputLabels
        m.actionKind = actionKind ?? m.actionKind; m.customContent = customContent ?? m.customContent
        if scrollAction { m.scrollAction = true }
        return ModifiedContent(content: content, modifier: m)
    }
    public func accessibilityHint(_ hint: Text) -> ModifiedContent<Content, Modifier> { return _copy(hint: _textString(hint)) }
    public func accessibilityHint(_ hint: LocalizedStringKey) -> ModifiedContent<Content, Modifier> { return _copy(hint: hint.key) }
    public func accessibilityValue(_ value: Text) -> ModifiedContent<Content, Modifier> { return _copy(value: _textString(value)) }
    public func accessibilityValue(_ value: LocalizedStringKey) -> ModifiedContent<Content, Modifier> { return _copy(value: value.key) }
    public func accessibilityLabel(_ label: Text) -> ModifiedContent<Content, Modifier> { return _copy(label: _textString(label)) }
    public func accessibilityLabel(_ label: LocalizedStringKey) -> ModifiedContent<Content, Modifier> { return _copy(label: label.key) }
}
// P27.3h: final View modifiers (focus/keyboard/scroll geometry/preferences).
extension View {
    @_disfavoredOverload public func anchorPreference<A, K: PreferenceKey>(key _: K.Type = K.self, value: Anchor<A>.Source, transform: @escaping (Anchor<A>) -> K.Value) -> some View {
        return _ModifiedView(self, _Mod(name: "anchorPreference", args: ["key": "\(K.self)"]))
    }
    @_disfavoredOverload public func transformAnchorPreference<A, K: PreferenceKey>(key _: K.Type = K.self, value: Anchor<A>.Source, transform: @escaping (inout K.Value, Anchor<A>) -> Void) -> some View {
        return _ModifiedView(self, _Mod(name: "transformAnchorPreference", args: ["key": "\(K.self)"]))
    }
    @_disfavoredOverload public func transformPreference<K: PreferenceKey>(_ key: K.Type = K.self, _ callback: @escaping (inout K.Value) -> Void) -> some View {
        return _ModifiedView(self, _Mod(name: "transformPreference", args: ["key": "\(K.self)"]))
    }
    @_disfavoredOverload public func layoutValue<K: LayoutValueKey>(key: K.Type, value: K.Value) -> some View {
        return _ModifiedView(self, _Mod(name: "layoutValue"))
    }
    @_disfavoredOverload public func defaultFocus<V: Hashable>(_ binding: FocusState<V>.Binding, _ value: V, priority: DefaultFocusEvaluationPriority = .automatic) -> some View {
        return _ModifiedView(self, _Mod(name: "defaultFocus"))
    }
    @_disfavoredOverload public func focusable(_ isFocusable: Bool = true) -> some View {
        return _ModifiedView(self, _Mod(name: "focusable"))
    }
    @_disfavoredOverload public func focusedValue<T>(_ value: T?) -> some View {
        return _ModifiedView(self, _Mod(name: "focusedValue", args: ["value": "\(String(describing: value))"]))
    }
    @_disfavoredOverload public func focusedObject<T: ObservableObject>(_ object: T) -> some View {
        return _ModifiedView(self, _Mod(name: "focusedObject", args: ["type": "\(T.self)"]))
    }
    @_disfavoredOverload public func focusedSceneObject<T: ObservableObject>(_ object: T) -> some View {
        return _ModifiedView(self, _Mod(name: "focusedSceneObject", args: ["type": "\(T.self)"]))
    }
    @_disfavoredOverload public func handGestureShortcut(_ shortcut: HandGestureShortcut, isEnabled: Bool = true) -> some View {
        return _ModifiedView(self, _Mod(name: "handGestureShortcut"))
    }
    @_disfavoredOverload public func onGeometryChange<T: Equatable>(for type: T.Type, of transform: @escaping (GeometryProxy) -> T, action: @escaping (_ newValue: T) -> Void) -> some View {
        var m = _Mod(name: "onGeometryChange", args: ["type": "\(T.self)"]); m.geometryChangeClosure = { size in _ = action(transform(GeometryProxy(size: size))) }
        return _ModifiedView(self, m)
    }
    @_disfavoredOverload public func onGeometryChange<T: Equatable>(for type: T.Type, of transform: @escaping (GeometryProxy) -> T, action: @escaping (_ oldValue: T, _ newValue: T) -> Void) -> some View {
        var m = _Mod(name: "onGeometryChange", args: ["type": "\(T.self)"]); m.geometryChangeClosure = { size in let v = transform(GeometryProxy(size: size)); action(v, v) }
        return _ModifiedView(self, m)
    }
    @_disfavoredOverload public func onKeyPress(_ key: KeyEquivalent, action: @escaping (KeyPress) -> KeyPress.Result) -> some View {
        return _ModifiedView(self, _Mod(name: "onKeyPress"))
    }
    @_disfavoredOverload public func onKeyPress(phases: KeyPress.Phases, action: @escaping (KeyPress) -> KeyPress.Result) -> some View {
        return _ModifiedView(self, _Mod(name: "onKeyPress"))
    }
    @_disfavoredOverload public func onKeyPress(phases: KeyPress.Phases, _ action: @escaping (KeyPress) -> KeyPress.Result) -> some View {
        return _ModifiedView(self, _Mod(name: "onKeyPress"))
    }
    @_disfavoredOverload public func onKeyPress(characters: String, phases: KeyPress.Phases = [.down, .repeat], action: @escaping (KeyPress) -> KeyPress.Result) -> some View {
        return _ModifiedView(self, _Mod(name: "onKeyPress"))
    }
    @_disfavoredOverload public func onModifierKeysChanged(mask: EventModifiers = .all, initial: Bool = true, _ action: @escaping (_ old: EventModifiers, _ new: EventModifiers) -> Void) -> some View {
        return _ModifiedView(self, _Mod(name: "onModifierKeysChanged"))
    }
    @_disfavoredOverload public func onScrollGeometryChange<T: Equatable>(for type: T.Type, of transform: @escaping (ScrollGeometry) -> T, action: @escaping (_ oldValue: T, _ newValue: T) -> Void) -> some View {
        var m = _Mod(name: "onScrollGeometryChange", args: ["type": "\(T.self)"]); m.scrollGeometryClosure = { _ in }
        return _ModifiedView(self, m)
    }
    @_disfavoredOverload public func onScrollPhaseChange(_ action: @escaping (_ oldPhase: ScrollPhase, _ newPhase: ScrollPhase) -> Void) -> some View {
        return _ModifiedView(self, _Mod(name: "onScrollPhaseChange", args: ["phase": "identity"]))
    }
    @_disfavoredOverload public func onScrollVisibilityChange(threshold: Double = 0.5, _ action: @escaping (Bool) -> Void) -> some View {
        return _ModifiedView(self, _Mod(name: "onScrollVisibilityChange"))
    }
    @_disfavoredOverload public func onScrollPhaseChange(_ action: @escaping (_ oldPhase: ScrollPhase, _ newPhase: ScrollPhase, _ context: ScrollPhaseChangeContext) -> Void) -> some View {
        return _ModifiedView(self, _Mod(name: "onScrollPhaseChange"))
    }
}
extension ButtonStyle where Self == BorderlessButtonStyle { public static var automatic: DefaultButtonStyle { return DefaultButtonStyle() } }

extension View {
    @_disfavoredOverload public func digitalCrownRotation<V: BinaryFloatingPoint>(_ binding: Binding<V>, from minValue: V, through maxValue: V, by stride: V.Stride? = nil, sensitivity: DigitalCrownRotationalSensitivity = .high, isContinuous: Bool = false, isHapticFeedbackEnabled: Bool = true) -> some View {
        return _ModifiedView(self, _Mod(name: "digitalCrownRotation"))
    }
    @_disfavoredOverload public func digitalCrownRotation<V: BinaryFloatingPoint>(_ binding: Binding<V>, sensitivity: DigitalCrownRotationalSensitivity = .high, isContinuous: Bool = false, isHapticFeedbackEnabled: Bool = true) -> some View {
        return _ModifiedView(self, _Mod(name: "digitalCrownRotation"))
    }
}

extension View {
    public func _statusBarHidden(_ hidden: Bool = true) -> some View { return _ModifiedView(self, _Mod(name: "_statusBarHidden")) }
    public func _statusBar(hidden: Bool) -> some View { return _ModifiedView(self, _Mod(name: "_statusBar")) }
    public func _safeAreaInsets(_ insets: EdgeInsets) -> some View { return _ModifiedView(self, _Mod(name: "_safeAreaInsets")) }
    public func _tightPadding() -> some View { return _ModifiedView(self, _Mod(name: "_tightPadding")) }
    public func _untagged() -> some View { return _ModifiedView(self, _Mod(name: "_untagged")) }
    public func _addingBackgroundGroup() -> some View { return _ModifiedView(self, _Mod(name: "_addingBackgroundGroup")) }
    public func _addingBackgroundLayer() -> some View { return _ModifiedView(self, _Mod(name: "_addingBackgroundLayer")) }
}

extension View {
    public func accessibilityAddTraits(_ traits: AccessibilityTraits) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(addTraits: traits)) }
    public func accessibilityInputLabels(_ inputLabels: [Text]) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(inputLabels: inputLabels.map { _textString($0) })) }
    public func accessibilityAction(named name: Text, _ handler: @escaping () -> Void) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(actionKind: "named:\(_textString(name))")) }
    public func accessibilityAction(named nameKey: LocalizedStringKey, _ handler: @escaping () -> Void) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(actionKind: "named:\(nameKey.key)")) }
    public func accessibilityAction(_ kind: AccessibilityActionKind, _ handler: @escaping () -> Void) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(actionKind: "\(kind.rawValue)")) }
}

extension View {
    @_disfavoredOverload public func scrollTargetBehavior<S: ScrollTargetBehavior>(_ behavior: S) -> some View { return _ModifiedView(self, _Mod(name: "scrollTargetBehavior")) }
}
