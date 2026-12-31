import AppleBridgeC
// P27.3v: Apple-ABI effect/modifier types and LocalizedStringKey/enum overloads.

// ---- Effect / trait / modifier ABI types ------------------------------------

public struct _GrayscaleEffect: ViewModifier, Equatable, Sendable {
    public var amount: Double
    public init(amount: Double) { self.amount = amount }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct _BrightnessEffect: ViewModifier, Equatable, Sendable {
    public var amount: Double
    public init(amount: Double) { self.amount = amount }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct _ContrastEffect: ViewModifier, Equatable, Sendable {
    public var amount: Double
    public init(amount: Double) { self.amount = amount }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct _SaturationEffect: ViewModifier, Equatable, Sendable {
    public var amount: Double
    public init(amount: Double) { self.amount = amount }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct _ColorInvertEffect: ViewModifier, Equatable, Sendable {
    public init() {}
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct _ColorMultiplyEffect: ViewModifier, Equatable, Sendable {
    public var color: Color?
    public init(color: Color?) { self.color = color }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct _HueRotationEffect: ViewModifier, Equatable, Sendable {
    public var angle: Angle
    public init(angle: Angle) { self.angle = angle }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct _BlendModeEffect: ViewModifier, Equatable, Sendable {
    public var blendMode: BlendMode
    public init(blendMode: BlendMode) { self.blendMode = blendMode }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct _CompositingGroupEffect: ViewModifier, Equatable, Sendable {
    public init() {}
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct _BlurEffect: ViewModifier, Equatable, Sendable {
    public var radius: CGFloat
    public var opaque: Bool
    public init(radius: CGFloat, opaque: Bool = false) { self.radius = radius; self.opaque = opaque }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct _ScaleEffect: ViewModifier, Equatable, Sendable {
    public var scale: CGSize
    public var anchor: UnitPoint
    public init(scale: CGSize, anchor: UnitPoint = .center) { self.scale = scale; self.anchor = anchor }
    public init(_ scale: CGFloat, anchor: UnitPoint = .center) { self.scale = CGSize(width: scale, height: scale); self.anchor = anchor }
    public init(x: CGFloat, y: CGFloat, anchor: UnitPoint = .center) { self.scale = CGSize(width: x, height: y); self.anchor = anchor }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct _OffsetEffect: ViewModifier, Equatable, Sendable {
    public var offset: CGSize
    public init(offset: CGSize) { self.offset = offset }
    public init(_ offset: CGPoint) { self.offset = CGSize(width: offset.x, height: offset.y) }
    public init(x: CGFloat = 0, y: CGFloat = 0) { self.offset = CGSize(width: x, height: y) }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct _RotationEffect: ViewModifier, Equatable, Sendable {
    public var angle: Angle
    public var anchor: UnitPoint
    public init(angle: Angle, anchor: UnitPoint = .center) { self.angle = angle; self.anchor = anchor }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct _FixedSizeLayout: ViewModifier, Equatable, Sendable {
    public var horizontal: Bool
    public var vertical: Bool
    public init(horizontal: Bool = true, vertical: Bool = true) { self.horizontal = horizontal; self.vertical = vertical }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct _AspectRatioLayout: ViewModifier, Equatable, Sendable {
    public var aspectRatio: CGFloat?
    public var contentMode: ContentMode
    public init(aspectRatio: CGFloat? = nil, contentMode: ContentMode = .fit) { self.aspectRatio = aspectRatio; self.contentMode = contentMode }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct _HiddenModifier: ViewModifier, Equatable, Sendable {
    public init() {}
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct _OverlayModifier<Overlay: View>: ViewModifier {
    public var overlay: Overlay
    public var alignment: Alignment
    public init(overlay: Overlay, alignment: Alignment = .center) { self.overlay = overlay; self.alignment = alignment }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct _MaskEffect<Mask: View>: ViewModifier {
    public var mask: Mask
    public var alignment: Alignment
    public init(mask: Mask, alignment: Alignment = .center) { self.mask = mask; self.alignment = alignment }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct _AllowsHitTestingModifier: ViewModifier, Equatable, Sendable {
    public var allowsHitTesting: Bool
    public init(allowsHitTesting: Bool) { self.allowsHitTesting = allowsHitTesting }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct _ContentShapeModifier<S: Shape>: ViewModifier {
    public var shape: S
    public var kind: ContentShapeKinds
    public var eoFill: Bool
    public init(shape: S, kind: ContentShapeKinds = .interaction, eoFill: Bool = false) { self.shape = shape; self.kind = kind; self.eoFill = eoFill }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct _HoverRegionModifier: ViewModifier, Equatable, Sendable {
    public init() {}
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct _GeometryActionModifier<Value: Equatable>: ViewModifier {
    public var value: (GeometryProxy) -> Value
    public var action: (_ newValue: Value) -> Void
    public init(value: @escaping (GeometryProxy) -> Value, action: @escaping (_ newValue: Value) -> Void) { self.value = value; self.action = action }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct _EnvironmentKeyTransformModifier<Value>: ViewModifier {
    public var keyPath: WritableKeyPath<EnvironmentValues, Value>
    public var transform: (inout Value) -> Void
    public init(keyPath: WritableKeyPath<EnvironmentValues, Value>, transform: @escaping (inout Value) -> Void) { self.keyPath = keyPath; self.transform = transform }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
// ---- Renderable conformances for the effect/modifier ABI types (S1) --------
extension _GrayscaleEffect: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "grayscale"]); node.mod = _Mod(name: "grayscale", args: ["amount": "\(amount)"]); node.add(content()); return node
    }
}
extension _BrightnessEffect: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "brightness"]); node.mod = _Mod(name: "brightness", args: ["amount": "\(amount)"]); node.add(content()); return node
    }
}
extension _ContrastEffect: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "contrast"]); node.mod = _Mod(name: "contrast", args: ["amount": "\(amount)"]); node.add(content()); return node
    }
}
extension _SaturationEffect: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "saturation"]); node.mod = _Mod(name: "saturation", args: ["amount": "\(amount)"]); node.add(content()); return node
    }
}
extension _ColorInvertEffect: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "colorInvert"]); node.mod = _Mod(name: "colorInvert"); node.add(content()); return node
    }
}
extension _ColorMultiplyEffect: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "colorMultiply"]); node.mod = _Mod(name: "colorMultiply", args: ["hex": color?.hexString ?? "ffffff"], color: color); node.add(content()); return node
    }
}
extension _HueRotationEffect: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "hueRotation"]); node.mod = _Mod(name: "hueRotation", args: ["angle": "\(angle.radians)"]); node.add(content()); return node
    }
}
extension _BlendModeEffect: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "blendMode"]); node.mod = _Mod(name: "blendMode", args: ["mode": "\(blendMode == .normal ? 0 : blendMode == .multiply ? 1 : blendMode == .screen ? 2 : 3)"]); node.add(content()); return node
    }
}
extension _CompositingGroupEffect: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "compositingGroup"]); node.mod = _Mod(name: "compositingGroup"); node.add(content()); return node
    }
}
extension _BlurEffect: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "blur"]); node.mod = _Mod(name: "blur", args: ["radius": "\(radius)"]); node.add(content()); return node
    }
}
extension _ScaleEffect: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "scaleEffect"]); node.mod = _Mod(name: "scaleEffect", args: ["sx": "\(scale.width)", "sy": "\(scale.height)"]); node.add(content()); return node
    }
}
extension _OffsetEffect: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "offset"]); node.mod = _Mod(name: "offset", args: ["x": "\(offset.width)", "y": "\(offset.height)"]); node.add(content()); return node
    }
}
extension _RotationEffect: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "rotationEffect"]); node.mod = _Mod(name: "rotationEffect", args: ["angle": "\(angle.radians)"]); node.add(content()); return node
    }
}
extension _FixedSizeLayout: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "fixedSize"]); node.mod = _Mod(name: "fixedSize", args: ["x": horizontal ? "1" : "0", "y": vertical ? "1" : "0"]); node.add(content()); return node
    }
}
extension _AspectRatioLayout: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "aspectRatio"]); node.mod = _Mod(name: "aspectRatio", args: ["ratio": aspectRatio.map { "\($0)" } ?? "nil", "mode": contentMode == .fit ? "0" : "1"]); node.add(content()); return node
    }
}
extension _HiddenModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "hidden"]); var m = _Mod(name: "hidden"); m.hiddenValue = true; node.mod = m; node.add(content()); return node
    }
}
extension _OverlayModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let ov = _renderAny(overlay)
        let node = _VNode(kind: "Modified", props: ["mod": "overlay.view"]); node.mod = _Mod(name: "overlay.view", args: ["align": "\(alignment.h.raw)/\(alignment.v.raw)"], builder: { ov }); node.add(content()); return node
    }
}
extension _MaskEffect: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let mk = _renderAny(mask)
        let node = _VNode(kind: "Modified", props: ["mod": "mask"]); node.mod = _Mod(name: "mask", args: ["align": "\(alignment.h.raw)/\(alignment.v.raw)"], builder: { mk }); node.add(content()); return node
    }
}
extension _AllowsHitTestingModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode { return content() }
}
extension _ContentShapeModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "contentShape"]); node.mod = _Mod(name: "contentShape", args: ["eoFill": eoFill ? "1" : "0"]); node.mod?.shapeValue = shape; node.add(content()); return node
    }
}
extension _HoverRegionModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode { return content() }
}
extension _GeometryActionModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode { return content() }
}
extension _EnvironmentKeyTransformModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let kp = keyPath; let tf = transform
        let node = _VNode(kind: "Modified", props: ["mod": "environment"]); node.mod = _Mod(name: "environment", keyPathSet: { env in tf(&env[keyPath: kp]) }); node.add(content()); return node
    }
}

public struct _LayoutPriorityTraitKey: _ViewTraitKey {
    public static var defaultValue: Double { return 0 }
}
public struct _ZIndexTraitKey: _ViewTraitKey {
    public static var defaultValue: Double { return 0 }
}
public struct _TagValueTraitKey: _ViewTraitKey {
    public static var defaultValue: Any? { return nil }
}
public struct DefaultShareLinkLabel: View {
    public init() {}
    public typealias Body = AnyView
    public var body: AnyView { return AnyView(Text("Share")) }
}
extension Image: Transferable {
    public static var transferRepresentation: some TransferRepresentation { return StringTransfer() }
}

public struct DefaultTabLabel: View, _SwiftUIViewNode {
    public init() {}
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { return _VNode(kind: "Empty") }
}
// ---- View overloads ---------------------------------------------------------

extension View {
    public func navigationSubtitle(_ subtitleKey: LocalizedStringKey) -> some View {
        return _ModifiedView(self, _Mod(name: "navigationSubtitle"))
    }
    public func keyframeAnimator<Value: Animatable>(initialValue: Value, repeating: Bool = true, @ViewBuilder content: @escaping @Sendable (PlaceholderContentView<Self>, Value) -> some View, @KeyframesBuilder<Value> keyframes: @escaping (Value) -> some Keyframes<Value>) -> some View {
        var m = _Mod(name: "keyframeAnimator")
        m.keyframeValue = "\(initialValue)"
        let tl = KeyframeTimeline(initialValue: initialValue) { keyframes(initialValue) }
        m.keyframeDuration = tl.duration
        _ = keyframes(initialValue)
        m.keyframeContent = { child in
            var ph = PlaceholderContentView(self); ph._override = child
            return _renderAny(content(ph, tl.value(time: _dwKeyframeTime * tl.duration)))
        }
        m.keyframeEval = { t in
            var ph = PlaceholderContentView(self); ph._override = _VNode(kind: "Empty")
            return _renderAny(content(ph, tl.value(time: t)))
        }
        return _ModifiedView(self, m)
    }
    @inlinable @_disfavoredOverload public func modifier<T>(_ modifier: T) -> ModifiedContent<Self, T> {
        return ModifiedContent(content: self, modifier: modifier)
    }
    public func submitLabel(_ label: SubmitLabel) -> some View {
        return _ModifiedView(self, _Mod(name: "submitLabel", args: ["label": "\(label)"]))
    }
    public func keyboardShortcut(_ key: KeyEquivalent, modifiers: EventModifiers = .command) -> some View {
        return _ModifiedView(self, _Mod(name: "keyboardShortcut", args: ["key": String(key.character), "mods": "\(modifiers.rawValue)"]))
    }
    public func searchable(text: Binding<String>, placement: SearchFieldPlacement = .automatic, prompt: Text? = nil) -> some View {
        return _ModifiedView(self, _Mod(name: "searchable", args: ["text": text.wrappedValue, "prompt": prompt.map { _textString($0) } ?? "Search"]))
    }
    public func searchable(text: Binding<String>, placement: SearchFieldPlacement = .automatic, prompt: LocalizedStringKey) -> some View {
        return _ModifiedView(self, _Mod(name: "searchable", args: ["text": text.wrappedValue, "prompt": prompt.key]))
    }
    public func searchable(text: Binding<String>, isPresented: Binding<Bool>, placement: SearchFieldPlacement = .automatic, prompt: Text? = nil) -> some View {
        return searchable(text: text, placement: placement, prompt: prompt)
    }
    public func toolbarBackground(_ visibility: Visibility, for bars: ToolbarPlacement...) -> some View {
        return _ModifiedView(self, _Mod(name: "toolbarBackground"))
    }
    public func toolbarBackground<S: ShapeStyle>(_ style: S, for bars: ToolbarPlacement...) -> some View {
        var m = _Mod(name: "toolbarBackground"); m.shapeStyleValue = style; return _ModifiedView(self, m)
    }
    public func drawingGroup(opaque: Bool = false, colorMode: ColorRenderingMode = .nonLinear) -> some View {
        return _ModifiedView(self, _Mod(name: "drawingGroup"))
    }
    public func imageScale(_ scale: Image.Scale) -> some View {
        return _ModifiedView(self, _Mod(name: "imageScale", args: ["scale": "\(scale)"]))
    }
    public func onKeyPress(_ key: KeyEquivalent, action: @escaping () -> KeyPress.Result) -> some View {
        return _ModifiedView(self, _Mod(name: "onKeyPress"))
    }
    public func onLongPressGesture(minimumDuration: Double = 0.5, maximumDistance: CGFloat = 10, pressing: ((Bool) -> Void)?, perform action: @escaping () -> Void) -> some View {
        return _ModifiedView(self, _Mod(name: "onLongPress", args: ["duration": "\(minimumDuration)"], action: action))
    }
    public func onSubmit(of triggers: SubmitTriggers = .text, _ action: @escaping () -> Void) -> some View {
        return _ModifiedView(self, _Mod(name: "onSubmit", action: action))
    }
    public func focused(_ binding: FocusState<Bool>.Binding) -> some View {
        return _ModifiedView(self, _Mod(name: "focused", args: ["f": "\(binding.wrappedValue)"], action: { binding.wrappedValue = true }))
    }
    public func alert(_ titleKey: LocalizedStringKey, isPresented: Binding<Bool>, @ViewBuilder actions: () -> some View) -> some View {
        return _ModifiedView(self, _Mod(name: "alert", args: ["title": titleKey.key], isPresented: { isPresented.wrappedValue }))
    }
    public func alert<A: View>(_ titleKey: LocalizedStringKey, isPresented: Binding<Bool>, @ViewBuilder actions: () -> A, @ViewBuilder message: () -> Text) -> some View {
        return _ModifiedView(self, _Mod(name: "alert", args: ["title": titleKey.key], isPresented: { isPresented.wrappedValue }))
    }
    public func confirmationDialog<A: View>(_ titleKey: LocalizedStringKey, isPresented: Binding<Bool>, titleVisibility: Visibility = .automatic, @ViewBuilder actions: () -> A) -> some View {
        return _ModifiedView(self, _Mod(name: "confirmationDialog", args: ["title": titleKey.key, "presented": isPresented.wrappedValue ? "1" : "0"]))
    }
    public func confirmationDialog<A: View, M: View>(_ titleKey: LocalizedStringKey, isPresented: Binding<Bool>, titleVisibility: Visibility = .automatic, @ViewBuilder actions: () -> A, @ViewBuilder message: () -> M) -> some View {
        return _ModifiedView(self, _Mod(name: "confirmationDialog", args: ["title": titleKey.key, "presented": isPresented.wrappedValue ? "1" : "0"]))
    }
    public func popover<Content: View>(isPresented: Binding<Bool>, attachmentAnchor: PopoverAttachmentAnchor = .rect(Anchor<CGRect>.Source(CGRect.zero)), arrowEdge: Edge = .top, @ViewBuilder content: @escaping () -> Content) -> some View {
        return _PopoverView(content: self, isPresented: isPresented, popoverContent: content)
    }
    public func popover<Content: View>(isPresented: Binding<Bool>, attachmentAnchor: PopoverAttachmentAnchor = .rect(Anchor<CGRect>.Source(CGRect.zero)), @ViewBuilder content: @escaping () -> Content) -> some View {
        return _PopoverView(content: self, isPresented: isPresented, popoverContent: content)
    }
    public func toolbar<Content: ToolbarContent>(content: () -> Content) -> some View {
        return _ModifiedView(self, _Mod(name: "toolbar", args: ["count": "1"]))
    }
    public func border<S: ShapeStyle>(_ style: S, width: CGFloat = 1) -> some View {
        var m = _Mod(name: "border", args: ["w": "\(width)"])
        if let c = style as? Color { m.color = c }
        return _ModifiedView(self, m)
    }
    public func sheet<Item: Identifiable, Content: View>(item: Binding<Item?>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping (Item) -> Content) -> some View {
        return _ModifiedView(self, _Mod(name: "sheet", isPresented: { item.wrappedValue != nil }))
    }
    public func _trait<K: _ViewTraitKey>(_ key: K.Type, value: K.Value) -> some View { return self }
    public func _trait<K: _ViewTraitKey>(_ key: K.Type, _ value: K.Value) -> some View { return _ModifiedView(self, _Mod(name: "_trait")) }
    public func gaugeStyle<S: GaugeStyle>(_ style: S) -> some View {
        var m = _Mod(name: "gaugeStyle", args: ["style": "\(S.self)"]); m.styleName = "\(S.self)"
        m.styleBody = { child in
            let cfg = GaugeStyleConfiguration(value: child.props["value"].flatMap { Double($0) } ?? 0, label: GaugeStyleConfiguration.Label(_styleLabel(child)))
            return _renderAny(style.makeBody(configuration: cfg))
        }
        return _ModifiedView(self, m)
    }
    public func controlGroupStyle<S: ControlGroupStyle>(_ style: S) -> some View {
        var m = _Mod(name: "controlGroupStyle", args: ["style": "\(S.self)"]); m.styleName = "\(S.self)"
        m.styleBody = { child in
            let cfg = ControlGroupStyleConfiguration(content: ControlGroupStyleConfiguration.Content(child), label: ControlGroupStyleConfiguration.Label(_styleLabel(child)))
            return _renderAny(style.makeBody(configuration: cfg))
        }
        return _ModifiedView(self, m)
    }
    public func labeledContentStyle<S: LabeledContentStyle>(_ style: S) -> some View {
        var m = _Mod(name: "labeledContentStyle", args: ["style": "\(S.self)"]); m.styleName = "\(S.self)"
        m.styleBody = { child in
            let kids = _flatten(child.children)
            let cfg = LabeledContentStyleConfiguration(label: LabeledContentStyleConfiguration.Label(kids.first ?? child), content: LabeledContentStyleConfiguration.Content(kids.count > 1 ? kids[1] : child))
            return _renderAny(style.makeBody(configuration: cfg))
        }
        return _ModifiedView(self, m)
    }
    public func disclosureGroupStyle<S: DisclosureGroupStyle>(_ style: S) -> some View {
        var m = _Mod(name: "disclosureGroupStyle", args: ["style": "\(S.self)"]); m.styleName = "\(S.self)"
        m.styleBody = { child in
            let cfg = DisclosureGroupStyleConfiguration(label: DisclosureGroupStyleConfiguration.Label(_styleLabel(child)), content: DisclosureGroupStyleConfiguration.Content(child), isExpanded: .constant(true))
            return _renderAny(style.makeBody(configuration: cfg))
        }
        return _ModifiedView(self, m)
    }
    public func datePickerStyle<S: DatePickerStyle>(_ style: S) -> some View {
        var m = _Mod(name: "datePickerStyle", args: ["style": "\(S.self)"]); m.styleName = "\(S.self)"
        m.styleBody = { child in
            _ = child
            return _renderAny(style.makeBody(configuration: DatePickerStyleConfiguration()))
        }
        return _ModifiedView(self, m)
    }
    public func presentationBackground<S: ShapeStyle>(_ style: S) -> some View {
        var m = _Mod(name: "presentationBackground"); m.shapeStyleValue = style; return _ModifiedView(self, m)
    }
}
extension Text {
    public func accessibilityLabel(_ label: LocalizedStringKey) -> Text { var t = self; t.modifiers.append(.accessibilityLabel(label.key)); return t }
    public func accessibilityLabel(_ label: Text) -> Text { var t = self; t.modifiers.append(.accessibilityLabel(_textString(label))); return t }
    @_disfavoredOverload public func accessibilityLabel<S: StringProtocol>(_ label: S) -> Text { var t = self; t.modifiers.append(.accessibilityLabel(String(label))); return t }
    public func strikethrough(_ active: Bool = true, color: Color? = nil) -> Text { var t = self; if active { let tm = AnyTextModifier(strikethrough: true); t.modifiers.append(.anyTextModifier(tm)) }; return t }
    public func underline(_ active: Bool = true, color: Color? = nil) -> Text { var t = self; if active { let tm = AnyTextModifier(underline: true); t.modifiers.append(.anyTextModifier(tm)) }; return t }
    public func kerning(_ kerning: CGFloat) -> Text { var t = self; t.modifiers.append(.kerning(kerning)); return t }
    public func tracking(_ tracking: CGFloat) -> Text { var t = self; t.modifiers.append(.tracking(tracking)); return t }
}
extension ModifiedContent where Modifier == AccessibilityAttachmentModifier {
    public func accessibilityAction(named nameKey: LocalizedStringKey, _ handler: @escaping () -> Void) -> ModifiedContent<Content, Modifier> { return _copy(actionKind: "named:\(nameKey.key)") }
    public func accessibilityHeading(_ level: AccessibilityHeadingLevel) -> ModifiedContent<Content, Modifier> { return _copy(heading: level) }
    public func accessibilityInputLabels(_ labels: [Text]) -> ModifiedContent<Content, Modifier> { return _copy(inputLabels: labels.map { _textString($0) }) }
    public func accessibilityScrollAction(_ handler: @escaping (Edge) -> Void) -> ModifiedContent<Content, Modifier> { return _copy(scrollAction: true) }
    public func accessibilitySortPriority(_ priority: Double) -> ModifiedContent<Content, Modifier> { return _copy(sortPriority: priority) }
    public func accessibilityAddTraits(_ traits: AccessibilityTraits) -> ModifiedContent<Content, Modifier> { return _copy(addTraits: traits) }
    public func accessibilityAction(named name: Text, _ handler: @escaping () -> Void) -> ModifiedContent<Content, Modifier> { return _copy(actionKind: "named:\(_textString(name))") }
    public func accessibilityAction(_ kind: AccessibilityActionKind, _ handler: @escaping () -> Void) -> ModifiedContent<Content, Modifier> { return _copy(actionKind: "\(kind.rawValue)") }
    public func accessibilityCustomContent(_ key: AccessibilityCustomContentKey, _ value: Text?, importance: AXCustomContentImportance = .default) -> ModifiedContent<Content, Modifier> { return _copy(customContent: key.key) }
}

// Objective-C enum cases from the Apple headers, exposed with Swift names.
public extension AXCustomContentImportance {
    static let `default` = AXCustomContentImportanceDefault
    static let high = AXCustomContentImportanceHigh
}
