// =====================================================================
// P19 — SwiftUI v2: gestures, richer modifiers, menus/tables/trees,
// navigation path (typed), tab items, scenes (Window/DocumentGroup/Commands),
// NSHostingView / NSViewRepresentable bridging, timeline/async/phase views,
// transition animation progress and environment actions.
// =====================================================================

// ---- Gestures ------------------------------------------------------------


var _dwOnReceiveCancellables: [AnyCancellable] = []

public protocol Gesture<Value> {
    associatedtype Value
    associatedtype Body: Gesture
    var body: Self.Body { get }
    func _makeGestureNode(changed: Bool, onChanged: @escaping (Value) -> Void, onEnded: @escaping (Value) -> Void) -> _VNode
}
extension Gesture where Self.Body == Never {
    public var body: Never { fatalError() }
}
extension Never: Gesture {
    public typealias Value = Never
    public func _makeGestureNode(changed: Bool, onChanged: @escaping (Never) -> Void, onEnded: @escaping (Never) -> Void) -> _VNode {
        return _VNode(kind: "Empty")
    }
}
extension Gesture {
    public func onEnded(_ action: @escaping (Self.Value) -> Void) -> _EndedGesture<Self> {
        return _EndedGesture(content: self, action: action)
    }
    public func updating<State>(_ state: GestureState<State>, body: @escaping (Self.Value, inout State, inout Transaction) -> Void) -> GestureStateGesture<Self, State> {
        return GestureStateGesture(base: self, state: state, body: body)
    }
}
extension Gesture where Self.Value: Equatable {
    public func onChanged(_ action: @escaping (Self.Value) -> Void) -> _ChangedGesture<Self> {
        return _ChangedGesture(content: self, action: action)
    }
}

public struct _ChangedGesture<Content: Gesture>: Gesture, View, _SwiftUIViewNode where Content.Value: Equatable {
    public typealias Value = Content.Value
    public typealias Body = Never
    public var content: Content
    public var action: (Content.Value) -> Void
    public init(content: Content, action: @escaping (Content.Value) -> Void) { self.content = content; self.action = action }
    public func _makeGestureNode(changed: Bool, onChanged: @escaping (Value) -> Void, onEnded: @escaping (Value) -> Void) -> _VNode {
        return content._makeGestureNode(changed: changed, onChanged: { v in self.action(v); onChanged(v) }, onEnded: onEnded)
    }
    func _makeNode() -> _VNode {
        return _makeGestureNode(changed: true, onChanged: { _ in }, onEnded: { _ in })
    }
}
public struct _EndedGesture<Content: Gesture>: Gesture, View, _SwiftUIViewNode {
    public typealias Value = Content.Value
    public typealias Body = Never
    public var content: Content
    public var action: (Content.Value) -> Void
    public init(content: Content, action: @escaping (Content.Value) -> Void) { self.content = content; self.action = action }
    public func _makeGestureNode(changed: Bool, onChanged: @escaping (Value) -> Void, onEnded: @escaping (Value) -> Void) -> _VNode {
        return content._makeGestureNode(changed: changed, onChanged: onChanged, onEnded: { v in self.action(v); onEnded(v) })
    }
    func _makeNode() -> _VNode {
        return _makeGestureNode(changed: false, onChanged: { _ in }, onEnded: { _ in })
    }
}
@frozen public struct GestureStateGesture<Base: Gesture, State>: Gesture, View, _SwiftUIViewNode {
    public typealias Value = Base.Value
    public typealias Body = Never
    public var base: Base
    public var state: GestureState<State>
    public var body_: (Base.Value, inout State, inout Transaction) -> Void
    public var body: (GestureStateGesture<Base, State>.Value, inout State, inout Transaction) -> Void {
        get { return body_ }
        set { body_ = newValue }
    }
    public init(base: Base, state: GestureState<State>, body: @escaping (GestureStateGesture<Base, State>.Value, inout State, inout Transaction) -> Void) {
        self.base = base; self.state = state; self.body_ = body
    }
    public func _makeGestureNode(changed: Bool, onChanged: @escaping (Value) -> Void, onEnded: @escaping (Value) -> Void) -> _VNode {
        var st = state.wrappedValue
        var tx = Transaction()
        let bodyFn = body_
        return base._makeGestureNode(changed: true, onChanged: { v in bodyFn(v, &st, &tx); self.state.wrappedValue = st; onChanged(v) }, onEnded: onEnded)
    }
    func _makeNode() -> _VNode {
        return _makeGestureNode(changed: true, onChanged: { _ in }, onEnded: { _ in })
    }
}

public struct DragGesture: Gesture {
    public struct Value: Equatable, Sendable {
        public var startLocation: CGPoint
        public var location: CGPoint
        public var translation: CGSize { return CGSize(width: location.x - startLocation.x, height: location.y - startLocation.y) }
        public var predictedEndLocation: CGPoint { return location }
        public var predictedEndTranslation: CGSize { return translation }
        public var time: Date = Date()
        public static func == (a: Value, b: Value) -> Bool {
            return a.startLocation == b.startLocation && a.location == b.location && a.time == b.time
        }
    }
    public typealias Body = Never
    public var minimumDistance: CGFloat
    public var coordinateSpace: CoordinateSpace
    @_disfavoredOverload public init(minimumDistance: CGFloat = 10, coordinateSpace: CoordinateSpace = .local) {
        self.minimumDistance = minimumDistance; self.coordinateSpace = coordinateSpace
    }
    public init<A: CoordinateSpaceProtocol>(minimumDistance: CGFloat = 10, coordinateSpace: A = .local) {
        self.minimumDistance = minimumDistance; self.coordinateSpace = coordinateSpace.coordinateSpace
    }
    public func _makeGestureNode(changed: Bool, onChanged: @escaping (Value) -> Void, onEnded: @escaping (Value) -> Void) -> _VNode {
        let n = _VNode(kind: "DragGestureArea")
        n.mod = _Mod(name: "drag", args: ["min": "\(Double(minimumDistance))"],
                     dragChanged: { start, loc in
                         var v = DragGesture.Value(startLocation: start, location: loc)
                         v.time = Date()
                         onChanged(v)
                     },
                     dragEnded: { loc in
                         var v = DragGesture.Value(startLocation: loc, location: loc)
                         v.time = Date()
                         onEnded(v)
                     })
        return n
    }
}

public struct _DragGestureModifier {
    public var gesture: DragGesture
    public var onChanged: ((DragGesture.Value) -> Void)?
    public var onEnded: ((DragGesture.Value) -> Void)?
    public init(gesture: DragGesture, onChanged: ((DragGesture.Value) -> Void)?, onEnded: ((DragGesture.Value) -> Void)?) {
        self.gesture = gesture; self.onChanged = onChanged; self.onEnded = onEnded
    }
    public func onChanged(_ action: @escaping (DragGesture.Value) -> Void) -> _DragGestureModifier {
        var c = self; c.onChanged = action; return c
    }
    public func onEnded(_ action: @escaping (DragGesture.Value) -> Void) -> _DragGestureModifier {
        var c = self; c.onEnded = action; return c
    }
    public var body: Never { fatalError() }
}
extension _DragGestureModifier: View, _SwiftUIViewNode {
    func _makeNode() -> _VNode {
        let changed = onChanged
        let ended = onEnded
        return gesture._makeGestureNode(changed: true, onChanged: { changed?($0) }, onEnded: { ended?($0) })
    }
}

public struct TapGesture: Gesture {
    public typealias Value = Void
    public typealias Body = Never
    public var count: Int
    public init(count: Int = 1) { self.count = count }
    public func _makeGestureNode(changed: Bool, onChanged: @escaping (Void) -> Void, onEnded: @escaping (Void) -> Void) -> _VNode {
        let n = _VNode(kind: "Modified")
        n.mod = _Mod(name: "onTap", args: ["count": "\(count)"], action: { onEnded(()) })
        return n
    }
}
public struct _TapGestureModifier {
    public var count: Int
    public var action: () -> Void
    public var body: Never { fatalError() }
}
extension _TapGestureModifier: View, _SwiftUIViewNode {
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Modified", props: ["mod": "onTap"])
        n.mod = _Mod(name: "onTap", args: ["count": "\(count)"], action: action)
        return n
    }
}

public struct LongPressGesture: Gesture {
    public typealias Value = Bool
    public typealias Body = Never
    public var minimumDuration: Double
    public var maximumDistance: CGFloat = 10
    public init(minimumDuration: Double = 0.5, maximumDistance: CGFloat = 10) { self.minimumDuration = minimumDuration; self.maximumDistance = maximumDistance }
    public init(minimumDuration: Double) { self.minimumDuration = minimumDuration }
    public func _makeGestureNode(changed: Bool, onChanged: @escaping (Bool) -> Void, onEnded: @escaping (Bool) -> Void) -> _VNode {
        let n = _VNode(kind: "Modified")
        n.mod = _Mod(name: "onLongPress", args: ["duration": "\(minimumDuration)"], action: { onEnded(true) })
        return n
    }
}
public struct _LongPressModifier {
    public var duration: Double
    public var action: () -> Void
    public var body: Never { fatalError() }
}
extension _LongPressModifier: View, _SwiftUIViewNode {
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Modified", props: ["mod": "onLongPress"])
        n.mod = _Mod(name: "onLongPress", args: ["duration": "\(duration)"], action: action)
        return n
    }
}

public struct MagnificationGesture: Gesture {
    public typealias Value = CGFloat
    public typealias Body = Never
    public var minimumScaleDelta: CGFloat
    public init(minimumScaleDelta: CGFloat = 0.01) { self.minimumScaleDelta = minimumScaleDelta }
    public func _makeGestureNode(changed: Bool, onChanged: @escaping (CGFloat) -> Void, onEnded: @escaping (CGFloat) -> Void) -> _VNode {
        let n = _VNode(kind: "Modified")
        let name = changed ? "magnify" : "magnifyEnd"
        let cb = changed ? onChanged : onEnded
        n.mod = _Mod(name: name, action: { cb(0) })
        return n
    }
}
public struct RotationGesture: Gesture {
    public typealias Value = Angle
    public typealias Body = Never
    public var minimumAngleDelta: Angle
    public init(minimumAngleDelta: Angle = .degrees(1)) { self.minimumAngleDelta = minimumAngleDelta }
    public func _makeGestureNode(changed: Bool, onChanged: @escaping (Angle) -> Void, onEnded: @escaping (Angle) -> Void) -> _VNode {
        let n = _VNode(kind: "Modified")
        let name = changed ? "rotate" : "rotateEnd"
        let cb = changed ? onChanged : onEnded
        n.mod = _Mod(name: name, action: { cb(Angle()) })
        return n
    }
}
public struct _GestureValueModifier {
    public var name: String
    public var action: (CGFloat) -> Void
    public var body: Never { fatalError() }
}
extension _GestureValueModifier: View, _SwiftUIViewNode {
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Modified", props: ["mod": name])
        n.mod = _Mod(name: name, action: { self.action(0) })
        return n
    }
}
public struct ExclusiveGesture<First: Gesture, Second: Gesture>: Gesture {
    public enum Value { case first(First.Value), second(Second.Value) }
    public typealias Body = Never
    public var first: First; public var second: Second
    public init(_ first: First, _ second: Second) { self.first = first; self.second = second }
    public func _makeGestureNode(changed: Bool, onChanged: @escaping (Value) -> Void, onEnded: @escaping (Value) -> Void) -> _VNode {
        return _VNode(kind: "Empty")
    }
}
public struct SimultaneousGesture<First: Gesture, Second: Gesture>: Gesture {
    public struct Value { public var first: First.Value?; public var second: Second.Value? }
    public typealias Body = Never
    public var first: First; public var second: Second
    public init(_ first: First, _ second: Second) { self.first = first; self.second = second }
    public func _makeGestureNode(changed: Bool, onChanged: @escaping (Value) -> Void, onEnded: @escaping (Value) -> Void) -> _VNode {
        return first._makeGestureNode(changed: changed, onChanged: { _ in }, onEnded: { _ in })
    }
}
public struct SequenceGesture<First: Gesture, Second: Gesture>: Gesture {
    public enum Value { case first(First.Value), second(First.Value, Second.Value?) }
    public typealias Body = Never
    public var first: First; public var second: Second
    public init(_ first: First, _ second: Second) { self.first = first; self.second = second }
    public func _makeGestureNode(changed: Bool, onChanged: @escaping (Value) -> Void, onEnded: @escaping (Value) -> Void) -> _VNode {
        return first._makeGestureNode(changed: changed, onChanged: { _ in }, onEnded: { _ in })
    }
}
public struct EmptyGesture: Gesture, View {
    public typealias Value = Void
    public typealias Body = Never
    public init() {}
    public var body: Never { fatalError() }
    public func _makeGestureNode(changed: Bool, onChanged: @escaping (Void) -> Void, onEnded: @escaping (Void) -> Void) -> _VNode {
        return _VNode(kind: "Empty")
    }
}
public struct AnyGesture<Value>: Gesture {
    public typealias Body = Never
    public init<T: Gesture>(_ gesture: T) where T.Value == Value {}
    public func _makeGestureNode(changed: Bool, onChanged: @escaping (Value) -> Void, onEnded: @escaping (Value) -> Void) -> _VNode {
        return _VNode(kind: "Empty")
    }
}
public struct SpatialTapGesture: Gesture {
    public struct Value: Equatable, Sendable {
        public var location: CGPoint = .zero
        public static func == (a: Value, b: Value) -> Bool { return a.location == b.location }
    }
    public typealias Body = Never
    public var count: Int
    public var coordinateSpace: CoordinateSpace
    @_disfavoredOverload public init(count: Int = 1, coordinateSpace: CoordinateSpace = .local) { self.count = count; self.coordinateSpace = coordinateSpace }
    public init<A: CoordinateSpaceProtocol>(count: Int = 1, coordinateSpace: A = .local) {
        self.count = count; self.coordinateSpace = coordinateSpace.coordinateSpace
    }
    public func _makeGestureNode(changed: Bool, onChanged: @escaping (Value) -> Void, onEnded: @escaping (Value) -> Void) -> _VNode {
        let n = _VNode(kind: "Modified")
        n.mod = _Mod(name: "onTap", args: ["count": "\(count)"], action: { onEnded(Value()) })
        return n
    }
}

// ---- More View modifiers -------------------------------------------------

extension View {
    private func _rawGestureView<T: Gesture>(_ gesture: T) -> some View {
        var node = _VNode(kind: "Empty")
        node = gesture._makeGestureNode(changed: true, onChanged: { _ in }, onEnded: { _ in })
        if let mod = node.mod {
            return AnyView(_DragWrapper(content: self, mod: mod))
        }
        return AnyView(self)
    }
    public func gesture<T: Gesture>(_ gesture: T, including mask: GestureMask = .all) -> some View {
        return AnyView(_ModifiedView(_rawGestureView(gesture), _Mod(name: "gesture", args: ["inner": "gesture"])))
    }
    @_disfavoredOverload public func gesture<T>(_ gesture: T) -> some View {
        if let g = gesture as? any _SwiftUIViewNode {
            let n = g._makeNode()
            if let mod = n.mod {
                return AnyView(_ModifiedView(_DragWrapper(content: self, mod: mod), _Mod(name: "gesture", args: ["inner": mod.name])))
            }
        }
        return AnyView(self)
    }
    public func highPriorityGesture<T: Gesture>(_ gesture: T, including mask: GestureMask = .all) -> some View {
        return _ModifiedView(_rawGestureView(gesture), _Mod(name: "highPriorityGesture", args: ["inner": "gesture"]))
    }
    public func simultaneousGesture<T: Gesture>(_ gesture: T, including mask: GestureMask = .all) -> some View {
        return _ModifiedView(_rawGestureView(gesture), _Mod(name: "simultaneousGesture", args: ["inner": "gesture"]))
    }
    public func highPriorityGesture<T>(_ gesture: T) -> some View { return self.gesture(gesture) }
    public func simultaneousGesture<T>(_ gesture: T) -> some View { return self.gesture(gesture) }
    public func onHover(perform action: @escaping (Bool) -> Void) -> some View {
        return _ModifiedView(self, _Mod(name: "onHover", hoverAction: action))
    }
    public func onLongPressGesture(minimumDuration: Double = 0.5, maximumDistance: CGFloat = 10, perform action: @escaping () -> Void, onPressingChanged: ((Bool) -> Void)? = nil) -> some View {
        return _ModifiedView(self, _Mod(name: "onLongPress", args: ["duration": "\(minimumDuration)"], action: action))
    }
    public func focused(_ binding: Binding<Bool>, onFocusChange: ((Bool) -> Void)? = nil) -> some View {
        var m = _Mod(name: "focused", args: ["f": "\(binding.wrappedValue)"], action: { binding.wrappedValue = true; onFocusChange?(true) })
        m.focusedOn = binding.wrappedValue
        return _ModifiedView(self, m)
    }
    public func focusedSceneValue<T>(_ value: T?) -> some View { return self }
    public func keyboardShortcut(_ key: String, modifiers: Int = 0) -> some View {
        return _ModifiedView(self, _Mod(name: "keyboardShortcut", args: ["key": key, "mods": "\(modifiers)"]))
    }
    public func submitLabel(_ label: Int) -> some View { return _ModifiedView(self, _Mod(name: "submitLabel", args: ["label": "\(label)"])) }
    public func onSubmit(of trigger: Int = 0, _ action: @escaping () -> Void) -> some View {
        return _ModifiedView(self, _Mod(name: "onSubmit", action: action))
    }
    public func contextMenu<M: View>(@ViewBuilder menuItems: () -> M) -> some View {
        let n = _renderAny(menuItems())
        return _ModifiedView(self, _Mod(name: "contextMenu", menuBuilder: { n }))
    }
    public func contextMenu<I, M: View>(forSelectionType itemType: I.Type = Int.self, @ViewBuilder menu: @escaping (Set<I>) -> M, primaryAction: ((Set<I>) -> Void)? = nil) -> some View {
        return self
    }
    @_disfavoredOverload public func popover<Content: View>(isPresented: Binding<Bool>, attachmentAnchor: Int = 0, arrowEdge: Edge = .top, @ViewBuilder content: @escaping () -> Content) -> some View {
        let n = _renderAny(content())
        return _PopoverView(content: self, isPresented: isPresented, popoverContent: content)
    }
    public func confirmationDialog<A: View>(_ titleKey: String, isPresented: Binding<Bool>, titleVisibility: Int = 0, @ViewBuilder actions: () -> A) -> some View {
        return _ModifiedView(self, _Mod(name: "confirmationDialog", args: ["title": titleKey, "presented": isPresented.wrappedValue ? "1" : "0"]))
    }
    public func confirmationDialog<A: View, M: View>(_ titleKey: String, isPresented: Binding<Bool>, titleVisibility: Int = 0, @ViewBuilder actions: () -> A, @ViewBuilder message: () -> M) -> some View {
        return _ModifiedView(self, _Mod(name: "confirmationDialog", args: ["title": titleKey, "presented": isPresented.wrappedValue ? "1" : "0"]))
    }
    public func toolbar<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        let n = _renderAny(content())
        return _ModifiedView(self, _Mod(name: "toolbar", builder: { n }))
    }
    public func toolbar(removing defaultItemKind: Int) -> some View { return self }
    public func toolbarBackground<S: ShapeStyle>(_ style: S, for bars: Int = 0) -> some View { return _ModifiedView(self, _Mod(name: "toolbarBackground")) }
    @_disfavoredOverload public func searchable(text: Binding<String>, placement: Int = 0, prompt: String? = nil) -> some View {
        return _ModifiedView(self, _Mod(name: "searchable", args: ["text": text.wrappedValue, "prompt": prompt ?? "Search"]))
    }
    @_disfavoredOverload public func searchable(text: Binding<String>, isPresented: Binding<Bool>, placement: Int = 0, prompt: String? = nil) -> some View {
        return searchable(text: text, placement: placement, prompt: prompt)
    }
    public func refreshable(action: @escaping @Sendable () async -> Void) -> some View {
        return _ModifiedView(self, _Mod(name: "refreshable"))
    }
    public func task(priority: Int = 0, _ action: @escaping @Sendable () async -> Void) -> some View {
        return _ModifiedView(self, _Mod(name: "task"))
    }
    public func task<T>(id value: T, priority: Int = 0, _ action: @escaping @Sendable () async -> Void) -> some View where T: Equatable {
        return _ModifiedView(self, _Mod(name: "task"))
    }
    public func safeAreaInset<V: View>(edge: Edge, alignment: Alignment = .center, spacing: CGFloat? = nil, @ViewBuilder content: () -> V) -> some View {
        let n = _renderAny(content())
        return _ModifiedView(self, _Mod(name: "safeAreaInset", args: ["edge": "\(edge.rawValue)", "spacing": "\(spacing ?? 0)"], safeAreaBuilder: { n }))
    }
    public func ignoresSafeArea(_ regions: SafeAreaRegions = .all, edges: Edge.Set = .all) -> some View {
        return _ModifiedView(self, _Mod(name: "ignoresSafeArea", args: ["edges": "\(edges.rawValue)", "regions": "\(regions.rawValue)"]))
    }
    public func safeAreaPadding(_ length: CGFloat) -> some View { return _ModifiedView(self, _Mod(name: "safeAreaPadding", args: ["edges": "15", "length": "\(length)"])) }
    public func coordinateSpace(_ name: Int) -> some View { return _ModifiedView(self, _Mod(name: "coordinateSpace", args: ["name": "\(name)"])) }
    public func coordinateSpace<T>(name: T) -> some View { return _ModifiedView(self, _Mod(name: "coordinateSpace")) }
    public func scrollPosition(id: Binding<String?>, anchor: Int = 0) -> some View {
        return _ModifiedView(self, _Mod(name: "scrollPosition", args: ["id": id.wrappedValue ?? ""]))
    }
    @_disfavoredOverload public func scrollPosition(_ position: Binding<ScrollPosition>, anchor: UnitPoint? = nil) -> some View {
        var m = _Mod(name: "scrollPosition")
        m.scrollPositionValue = position.wrappedValue
        return _ModifiedView(self, m)
    }
    public func scrollTargetBehavior(_ behavior: Int) -> some View { return _ModifiedView(self, _Mod(name: "scrollTargetBehavior")) }
    public func scrollTargetLayout(isEnabled: Bool = true) -> some View { return _ModifiedView(self, _Mod(name: "scrollTargetLayout")) }
    public func scrollClipDisabled(_ disabled: Bool = true) -> some View { return _ModifiedView(self, _Mod(name: "scrollClipDisabled", args: ["disabled": disabled ? "1" : "0"])) }
    public func containerRelativeFrame(_ axes: Int, alignment: Alignment = .center, _ length: @escaping (CGFloat, Int) -> CGFloat) -> some View {
        return _ModifiedView(self, _Mod(name: "containerRelativeFrame", args: ["axes": "\(axes)"], containerRelativeLength: length))
    }
    public func containerRelativeFrame(_ axes: Int, alignment: Alignment = .center) -> some View {
        return _ModifiedView(self, _Mod(name: "containerRelativeFrame", args: ["axes": "\(axes)"]))
    }
    public func visualEffect(_ effect: @escaping (Any, CGSize) -> Void) -> some View {
        var m = _Mod(name: "visualEffect"); m.visualEffectClosure = effect; return _ModifiedView(self, m)
    }
    public func visualEffect(_ effect: @escaping @Sendable (EmptyVisualEffect, GeometryProxy) -> some VisualEffect) -> some View {
        var m = _Mod(name: "visualEffect"); m.visualEffectClosure = { _, size in _ = effect(EmptyVisualEffect(), GeometryProxy(size: size)) }; return _ModifiedView(self, m)
    }
    @_disfavoredOverload public func blendMode(_ mode: Int) -> some View {
        return _ModifiedView(self, _Mod(name: "blendMode", args: ["mode": "\(mode)"]))
    }
    @_disfavoredOverload public func blendMode(_ blendMode: BlendMode) -> some View {
        return _ModifiedView(self, _Mod(name: "blendMode", args: ["mode": "\(blendMode.cgIndex)"]))
    }
    public func compositingGroup() -> some View { return _ModifiedView(self, _Mod(name: "compositingGroup")) }
    public func mask<Mask: View>(_ mask: Mask) -> some View {
        return _ModifiedView(self, _Mod(name: "mask", builder: { _renderAny(mask) }))
    }
    public func mask<Mask: View>(alignment: Alignment = .center, @ViewBuilder _ mask: () -> Mask) -> some View {
        let m = mask()
        return _ModifiedView(self, _Mod(name: "mask", builder: { _renderAny(m) }))
    }
    @_disfavoredOverload public func overlay<S: ShapeStyle>(_ style: S, ignoresSafeAreaEdges edges: Edge.Set = .all) -> some View {
        var m = _Mod(name: "overlay.shape"); m.shapeStyleValue = style
        if let c = style as? Color { m.color = c; m.args["styleColor"] = "1" }
        return _ModifiedView(self, m)
    }
    @_disfavoredOverload public func overlay<S: ShapeStyle, T: Shape>(_ style: S, in shape: T, fillStyle: FillStyle = FillStyle()) -> some View {
        var m = _Mod(name: "overlay.shape"); m.shapeStyleValue = style; m.shapeValue = shape
        if let c = style as? Color { m.color = c; m.args["styleColor"] = "1" }
        return _ModifiedView(self, m)
    }
    public func overlay<Overlay: View>(_ overlay: Overlay, alignment: Alignment = .center) -> some View {
        return _ModifiedView(self, _Mod(name: "overlay.view", args: ["align": "\(alignment.h.raw)/\(alignment.v.raw)"], builder: { _renderAny(overlay) }))
    }
    @inlinable public func clipped(antialiased: Bool = false) -> some View {
        return clipShape(Rectangle(), style: FillStyle(antialiased: antialiased))
    }
    public func help(_ text: String) -> some View { var m = _Mod(name: "help", args: ["text": text]); m.helpText = text; return _ModifiedView(self, m) }
    @_disfavoredOverload public func accessibilityLabel(_ label: String) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(label: label)) }
    @_disfavoredOverload public func accessibilityIdentifier(_ id: String) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(identifier: id)) }
    public func accessibilityHint(_ hint: String) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(hint: hint)) }
    public func accessibilityValue(_ value: String) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(value: value)) }
    @_disfavoredOverload public func accessibilityHidden(_ hidden: Bool = true) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { return modifier(AccessibilityAttachmentModifier(isHidden: hidden)) }
    public func accessibilityElement(children: Int = 0) -> some View { return _ModifiedView(self, _Mod(name: "accessibilityElement", args: ["children": "\(children)"])) }
    /// `popoverCore` (SwiftUI's internal spelling that `popover` forwards to):
    /// records the call and presents the popover content when `isPresented`.
    public func popoverCore<Content: View>(isPresented: Binding<Bool>, attachmentAnchor: Int = 0, arrowEdges: Int = 0, @ViewBuilder content: @escaping () -> Content) -> some View {
        return _PopoverCoreView(content: self, isPresented: isPresented, popoverContent: content, arrowEdges: arrowEdges)
    }
    @_disfavoredOverload public func accessibilityAddTraits(_ traits: Int) -> some View { return _ModifiedView(self, _Mod(name: "accessibilityAddTraits", args: ["traits": "\(traits)"])) }
    @_disfavoredOverload public func accessibilityAction(named name: String, _ handler: @escaping () -> Void) -> some View { return _ModifiedView(self, _Mod(name: "accessibilityAction", args: ["named": name])) }
    public func preferredColorScheme(_ scheme: ColorScheme?) -> some View {
        return _ModifiedView(self, _Mod(name: "preferredColorScheme", args: ["scheme": scheme?.rawValue ?? "nil"]))
    }
    public func dynamicTypeSize(_ size: CGFloat) -> some View {
        return _ModifiedView(self, _Mod(name: "dynamicTypeSize", args: ["size": "\(size)"]))
    }
    public func redacted(reason: RedactionReasons) -> some View { return _ModifiedView(self, _Mod(name: "redacted", args: ["reason": reason.rawValue == 0 ? "0" : "1"])) }
    public func redacted(reason: Int) -> some View { return _ModifiedView(self, _Mod(name: "redacted", args: ["reason": "\(reason)"])) }
    public func privacySensitive(_ sensitive: Bool = true) -> some View { return _ModifiedView(self, _Mod(name: "privacySensitive", args: ["s": sensitive ? "1" : "0"])) }
    public func inspector<Content: View>(isPresented: Binding<Bool>, @ViewBuilder content: () -> Content) -> some View {
        let n = _renderAny(content())
        return _ModifiedView(self, _Mod(name: "inspector", args: ["presented": isPresented.wrappedValue ? "1" : "0"], builder: { n }))
    }
    public func fileImporter(isPresented: Binding<Bool>, allowedContentTypes: [String], onCompletion: @escaping (Result<[URL], Error>) -> Void) -> some View {
        return _ModifiedView(self, _Mod(name: "fileImporter", args: ["presented": isPresented.wrappedValue ? "1" : "0"]))
    }
    public func fileExporter(isPresented: Binding<Bool>, document: Any?, contentType: String, defaultFilename: String? = nil, onCompletion: @escaping (Result<URL, Error>) -> Void) -> some View {
        return _ModifiedView(self, _Mod(name: "fileExporter", args: ["presented": isPresented.wrappedValue ? "1" : "0"]))
    }
    public func onDrop(of types: [String], isTargeted: Binding<Bool>? = nil, perform action: @escaping ([Any]) -> Bool) -> some View {
        return _ModifiedView(self, _Mod(name: "onDrop"))
    }
    public func onDrag(_ data: @escaping () -> NSItemProvider) -> some View { return _ModifiedView(self, _Mod(name: "onDrag")) }
    public func onOpenURL(perform action: @escaping (URL) -> Void) -> some View { return self }
    public func onReceive<P: Publisher>(_ publisher: P, perform action: @escaping (P.Output) -> Void) -> some View where P.Failure == Never {
        let cancellable = publisher.sink(receiveCompletion: { _ in }, receiveValue: { v in action(v) })
        _dwOnReceiveCancellables.append(cancellable)
        return _ModifiedView(self, _Mod(name: "onReceive", args: ["value": String(describing: cancellable)]))
    }
    public func onChange<P: Publisher>(of publisher: P, perform action: @escaping (P.Output) -> Void) -> some View where P.Failure == Never {
        return onReceive(publisher, perform: action)
    }
    public func task<P: Publisher>(_ publisher: P, priority: TaskPriority? = nil, _ action: @escaping (P.Output) async -> Void) -> some View where P.Failure == Never {
        return self
    }
    public func onReceive<P>(_ publisher: P, perform action: @escaping (Any) -> Void) -> some View {
        if let pub = publisher as? AnyPublisher<Any, Never> {
            return AnyView(onReceive(pub, perform: action))
        }
        return AnyView(self)
    }
    public func allowsHitTesting(_ enabled: Bool) -> some View { return _ModifiedView(self, _Mod(name: "allowsHitTesting", args: ["enabled": enabled ? "1" : "0"])) }
    public func contentShape<S: Shape>(_ shape: S) -> some View { return _ModifiedView(self, _Mod(name: "contentShape")) }
    @_disfavoredOverload public func contentShape<S: Shape>(_ shape: S, eoFill: Bool = false) -> some View {
        return _ModifiedView(self, _Mod(name: "contentShape", args: ["eoFill": eoFill ? "1" : "0"]))
    }
    public func selectionDisabled(_ disabled: Bool = true) -> some View { return self }
    public func symbolRenderingMode(_ mode: Int) -> some View { return self }
    public func imageScale(_ scale: Int) -> some View { return self }
    public func labelStyle(_ style: Int) -> some View { return _ModifiedView(self, _Mod(name: "labelStyle", args: ["style": "\(style)"])) }
    public func controlSize(_ size: Int) -> some View { return _ModifiedView(self, _Mod(name: "controlSize", args: ["size": "\(size)"])) }
    public func formStyle(_ style: Int) -> some View { return _ModifiedView(self, _Mod(name: "formStyle", args: ["style": "\(style)"])) }
    public func groupBoxStyle(_ style: Int) -> some View { return _ModifiedView(self, _Mod(name: "groupBoxStyle", args: ["style": "\(style)"])) }
    public func navigationSplitViewStyle(_ style: Int) -> some View { return self }
    public func tabViewStyle(_ style: Int) -> some View { return self }
    public func tableStyle(_ style: Int) -> some View { return self }
    public func scenePadding(_ edges: Edge.Set = .all) -> some View { return _ModifiedView(self, _Mod(name: "scenePadding", args: ["edges": "\(edges.rawValue)", "length": "8"])) }
    
    public func minimumScaleFactor(_ factor: CGFloat) -> some View { return _ModifiedView(self, _Mod(name: "minimumScaleFactor", args: ["f": "\(factor)"])) }
    public func monospacedDigit() -> some View { return _ModifiedView(self, _Mod(name: "monospacedDigit")) }
    @_disfavoredOverload public func textSelection(_ enabled: Bool) -> some View { return self }
    @_disfavoredOverload public func textSelection<S: TextSelectability>(_ selectability: S) -> some View { return self }
    @_disfavoredOverload public func textCase(_ mode: Int) -> some View { return _ModifiedView(self, _Mod(name: "textCase", args: ["mode": "\(mode)"])) }
    @_disfavoredOverload public func textCase(_ textCase: Text.Case?) -> some View {
        let mode: String
        switch textCase { case .uppercase: mode = "uppercase"; case .lowercase: mode = "lowercase"; default: mode = "" }
        return _ModifiedView(self, _Mod(name: "textCase", args: ["mode": mode]))
    }
    public func tracking(_ value: CGFloat) -> some View { return _ModifiedView(self, _Mod(name: "tracking", args: ["v": "\(value)"])) }
    public func kerning(_ value: CGFloat) -> some View { return _ModifiedView(self, _Mod(name: "kerning", args: ["v": "\(value)"])) }
    public func lineSpacing(_ value: CGFloat) -> some View { return _ModifiedView(self, _Mod(name: "lineSpacing", args: ["v": "\(value)"])) }
    public func baselineOffset(_ value: CGFloat) -> some View { return _ModifiedView(self, _Mod(name: "baselineOffset", args: ["v": "\(value)"])) }
    public func multilineTextAlignment(_ a: TextAlignment) -> some View {
        return _ModifiedView(self, _Mod(name: "textAlign", args: ["a": "\(a == .center ? 1 : (a == .trailing ? 2 : 0))"]))
    }
}

public enum TextAlignment: CaseIterable { case leading, center, trailing
    public static var allCases: [TextAlignment] { return [.leading, .center, .trailing] } }
extension TextAlignment: Equatable {}
extension TextAlignment: Hashable {
    public func hash(into hasher: inout Hasher) { hasher.combine(self == .leading ? 0 : (self == .center ? 1 : 2)) }
    public var hashValue: Int { return self == .leading ? 0 : (self == .center ? 1 : 2) }
}

public struct _DragWrapper<Content: View>: View, _SwiftUIViewNode {
    let content: Content
    let mod: _Mod
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Modified", props: ["mod": "drag"])
        n.mod = mod
        n.add(_renderAny(content))
        return n
    }
}

public struct _PopoverView<Content: View, PopoverContent: View>: View, _SwiftUIViewNode {
    let content: Content
    let isPresented: Binding<Bool>
    let popoverContent: () -> PopoverContent
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Modified", props: ["mod": "popover"])
        n.mod = _Mod(name: "popover", args: ["presented": isPresented.wrappedValue ? "1" : "0"], isPresented: { isPresented.wrappedValue }, popoverBuilder: { _renderAny(self.popoverContent()) })
        n.isPresented = { self.isPresented.wrappedValue }
        n.add(_renderAny(content))
        return n
    }
}

public struct _PopoverCoreView<Content: View, PopoverContent: View>: View, _SwiftUIViewNode {
    let content: Content
    let isPresented: Binding<Bool>
    let popoverContent: () -> PopoverContent
    let arrowEdges: Int
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Modified", props: ["mod": "popoverCore"])
        n.mod = _Mod(name: "popoverCore", args: ["presented": isPresented.wrappedValue ? "1" : "0", "arrowEdges": "\(arrowEdges)"], isPresented: { isPresented.wrappedValue }, popoverBuilder: { _renderAny(self.popoverContent()) })
        n.isPresented = { self.isPresented.wrappedValue }
        n.add(_renderAny(content))
        return n
    }
}

public protocol NSItemProviderProtocol {}

// ---- Environment actions -------------------------------------------------

public struct OpenWindowAction {
    public var id: String?
    public func callAsFunction(id: String) {
        if let h = EnvironmentValues.current.openWindowHandler { h(id, nil) }
    }
    public func callAsFunction<D>(id: String, value: D) {
        if let h = EnvironmentValues.current.openWindowHandler { h(id, value) }
    }
    public func callAsFunction<D>(value: D) {
        if let h = EnvironmentValues.current.openWindowHandler { h("", value) }
    }
}
public struct OpenURLAction {
    public var handler: (String) -> Bool
    public init(handler: @escaping (String) -> Bool) { self.handler = handler }
    public func callAsFunction(_ url: URL) {
        _ = handler(url.absoluteString)
    }
    public static let `default` = OpenURLAction(handler: { _ in true })
}
public struct DismissAction {
    public var handler: () -> Void
    public init(handler: @escaping () -> Void) { self.handler = handler }
    public func callAsFunction() { handler() }
}
public struct DismissActionKey: EnvironmentKey {
    public static let defaultValue = DismissAction(handler: {})
}

// ---- Menu / LabeledContent / ShareLink / DisclosureGroup / OutlineGroup --

public struct Menu<Label: View, Content: View>: View, _SwiftUIViewNode {
    public var content: Content
    public var label: Label
    public init(@ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        self.content = content(); self.label = label()
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Menu")
        n.add(_renderAny(label))
        n.mod = _Mod(name: "menu", menuBuilder: { _renderAny(self.content) })
        return n
    }
}
extension Menu {
    public init(_ titleKey: LocalizedStringKey, @ViewBuilder content: () -> Content) where Label == Text {
        self.content = content(); self.label = Text(titleKey) as! Label
    }
}
extension Menu where Label == Image {
    public init(_ titleKey: String, systemImage: String, @ViewBuilder content: () -> Content) {
        self.content = content(); self.label = Image(systemName: systemImage)
    }
}

public struct MenuButton<Label: View, Content: View>: View, _SwiftUIViewNode {
    public var content: Content
    public var label: Label
    public init(@ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        self.content = content(); self.label = label()
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Menu")
        n.add(_renderAny(label))
        return n
    }
}
extension MenuButton where Label == Text {
    public init(_ titleKey: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.content = content(); self.label = Text(titleKey)
    }
    public init<S: StringProtocol>(_ title: S, @ViewBuilder content: () -> Content) {
        self.content = content(); self.label = Text(String(title))
    }
}

public struct ButtonMenu<Label: View, Content: View>: View {
    public var content: Content
    public var label: Label
    public init(@ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        self.content = content(); self.label = label()
    }
    public var body: Never { fatalError() }
}

public struct LabeledContent<Label, Content> {
    public var content: Content
    public var label: Label
}
extension LabeledContent: View where Label: View, Content: View {
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension LabeledContent: _SwiftUIViewNode where Label: View, Content: View {
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "LabeledContent")
        n.add(_renderAny(label)); n.add(_renderAny(content))
        return n
    }
}
extension LabeledContent where Label: View, Content: View {
    public init(@ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        self.content = content(); self.label = label()
    }
}
extension LabeledContent where Label == Text, Content: View {
    public init(_ titleKey: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.label = Text(titleKey.key); self.content = content()
    }
    @_disfavoredOverload public init(_ titleKey: String, @ViewBuilder content: () -> Content) {
        self.label = Text(titleKey); self.content = content()
    }
}
extension LabeledContent where Label == Text, Content == Text {
    public init<S: StringProtocol>(_ titleKey: LocalizedStringKey, value: S) {
        self.label = Text(titleKey.key); self.content = Text(String(value))
    }
    @_disfavoredOverload public init(_ titleKey: String, value: String) {
        self.label = Text(titleKey); self.content = Text(value)
    }
}

public struct ShareLink<Data: RandomAccessCollection, PreviewImage, PreviewIcon, Label: View>: View, _SwiftUIViewNode where Data.Element: Hashable {
    public var items: Data
    public var label: Label
    public var subject: String? = nil
    public var message: String? = nil
    public init(items: Data, subject: String? = nil, message: String? = nil, @ViewBuilder label: () -> Label) where PreviewImage == Never, PreviewIcon == Never {
        self.items = items; self.subject = subject; self.message = message; self.label = label()
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "ShareLink")
        n.add(_renderAny(label))
        return n
    }
}
extension ShareLink where Label == Text, PreviewImage == Never, PreviewIcon == Never {
    public init(items: Data, subject: String? = nil, message: String? = nil) {
        self.items = items; self.subject = subject; self.message = message; self.label = Text("Share")
    }
}
extension ShareLink where PreviewImage == Never, PreviewIcon == Never, Label == DefaultShareLinkLabel {
    public init(_ titleKey: LocalizedStringKey, item: String, subject: Text? = nil, message: Text? = nil) where Data == CollectionOfOne<String> {
        self.items = CollectionOfOne(item); self.subject = subject.map { _textString($0) }; self.message = message.map { _textString($0) }; self.label = DefaultShareLinkLabel()
    }
    @_disfavoredOverload public init<S: StringProtocol>(_ title: S, item: String, subject: Text? = nil, message: Text? = nil) where Data == CollectionOfOne<String> {
        self.items = CollectionOfOne(item); self.subject = subject.map { _textString($0) }; self.message = message.map { _textString($0) }; self.label = DefaultShareLinkLabel()
    }
    public init(_ title: Text, item: String, subject: Text? = nil, message: Text? = nil) where Data == CollectionOfOne<String> {
        self.items = CollectionOfOne(item); self.subject = subject.map { _textString($0) }; self.message = message.map { _textString($0) }; self.label = DefaultShareLinkLabel()
    }
    public init(item: String, subject: Text? = nil, message: Text? = nil) where Data == CollectionOfOne<String> {
        self.items = CollectionOfOne(item); self.subject = subject.map { _textString($0) }; self.message = message.map { _textString($0) }; self.label = DefaultShareLinkLabel()
    }
}
extension ShareLink where Data == [String], Label == Text, PreviewImage == Never, PreviewIcon == Never {
    public init(item: String, subject: String? = nil, message: String? = nil) {
        self.items = [item]; self.subject = subject; self.message = message; self.label = Text("Share")
    }
    public init(item: String, subject: String? = nil, message: String? = nil, @ViewBuilder label: () -> Text) {
        self.items = [item]; self.subject = subject; self.message = message; self.label = label()
    }
}

public struct DisclosureGroup<Label: View, Content: View>: View, _SwiftUIViewNode {
    public var content: Content
    public var label: Label
    public var isExpanded: Binding<Bool>?
    public init(isExpanded: Binding<Bool>? = nil, @ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        self.isExpanded = isExpanded; self.content = content(); self.label = label()
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "DisclosureGroup")
        n.props["expanded"] = (isExpanded?.wrappedValue ?? false) ? "1" : "0"
        n.add(_renderAny(label))
        n.add(_renderAny(content))
        n.disclosureContent = { _renderAny(self.content) }
        if let b = isExpanded {
            n.toggleAction = { b.wrappedValue.toggle() }
        }
        return n
    }
}
extension DisclosureGroup where Label == Text {
    public init(_ titleKey: String, isExpanded: Binding<Bool>? = nil, @ViewBuilder content: () -> Content) {
        self.isExpanded = isExpanded; self.content = content(); self.label = Text(titleKey)
    }
    public init(_ titleKey: LocalizedStringKey, @ViewBuilder content: @escaping () -> Content) {
        self.isExpanded = nil; self.content = content(); self.label = Text(titleKey)
    }
    @_disfavoredOverload public init<S: StringProtocol>(_ label: S, @ViewBuilder content: @escaping () -> Content) {
        self.isExpanded = nil; self.content = content(); self.label = Text(label)
    }
    public init(_ titleKey: LocalizedStringKey, isExpanded: Binding<Bool>, @ViewBuilder content: @escaping () -> Content) {
        self.isExpanded = isExpanded; self.content = content(); self.label = Text(titleKey)
    }
    @_disfavoredOverload public init<S: StringProtocol>(_ label: S, isExpanded: Binding<Bool>, @ViewBuilder content: @escaping () -> Content) {
        self.isExpanded = isExpanded; self.content = content(); self.label = Text(label)
    }
}

public struct OutlineGroup<Data: RandomAccessCollection, ID: Hashable, Parent, Leaf, Subgroup> {
    public var data: Data
    public var children: KeyPath<Data.Element, Data?>?
    public var content: (Data.Element) -> Leaf
}
extension OutlineGroup: View where Parent: View, Leaf: View, Subgroup: View {
    public var body: Never { fatalError() }
}
extension OutlineGroup: _SwiftUIViewNode where Parent: View, Leaf: View, Subgroup: View {
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "OutlineGroup")
        var nodes: [_VNode] = []
        func walk(_ d: [Data.Element], _ level: Int) {
            for e in d {
                let c = content(e)
                let cn = _renderAny(c)
                cn.props["outlineLevel"] = "\(level)"
                nodes.append(cn)
                if let kp = children, let sub = e[keyPath: kp] {
                    var arr: [Data.Element] = []
                    for x in sub { arr.append(x) }
                    if level < 32 { walk(arr, level + 1) }
                }
            }
        }
        var top: [Data.Element] = []
        for e in data { top.append(e) }
        walk(top, 0)
        for x in nodes { n.add(x) }
        return n
    }
}
extension OutlineGroup where Parent: View, Parent == Leaf, Subgroup == DisclosureGroup<Parent, OutlineSubgroupChildren> {
    public init<DataElement>(_ data: Data, id: KeyPath<DataElement, ID>, children: KeyPath<DataElement, Data?>, @ViewBuilder content: @escaping (DataElement) -> Leaf) where DataElement == Data.Element {
        self.data = data; self.children = children; self.content = content
    }
}
extension OutlineGroup where ID == Data.Element.ID, Parent: View, Parent == Leaf, Subgroup == DisclosureGroup<Parent, OutlineSubgroupChildren>, Data.Element: Identifiable {
    public init<DataElement>(_ root: DataElement, children: KeyPath<DataElement, Data?>, @ViewBuilder content: @escaping (DataElement) -> Leaf) where ID == DataElement.ID, DataElement : Identifiable, DataElement == Data.Element, Data == [DataElement] {
        self.data = [root]; self.children = children; self.content = content
    }
    public init<DataElement>(_ data: Data, children: KeyPath<DataElement, Data?>, @ViewBuilder content: @escaping (DataElement) -> Leaf) where ID == DataElement.ID, DataElement : Identifiable, DataElement == Data.Element {
        self.data = data; self.children = children; self.content = content
    }
}
extension OutlineGroup where ID == Data.Element.ID, Parent: View, Parent == Leaf, Subgroup == OutlineSubgroupChildren, Data.Element: Identifiable {
    public init(_ data: Data, children: KeyPath<Data.Element, Data?>?, @ViewBuilder content: @escaping (Data.Element) -> Leaf) {
        self.data = data; self.children = children; self.content = content
    }
    public init<DataElement>(_ root: DataElement, children: KeyPath<DataElement, Data?>, @ViewBuilder content: @escaping (DataElement) -> Leaf) where ID == DataElement.ID, DataElement : Identifiable, DataElement == Data.Element, Data == [DataElement] {
        self.data = [root]; self.children = children; self.content = content
    }
}

public protocol TableRowContent<TableRowValue> {
    associatedtype TableRowValue: Identifiable
    associatedtype TableRowBody: TableRowContent = Never
    var tableRowBody: Self.TableRowBody { get }
    static func _makeRows(content: _GraphValue<Self>, inputs: _TableRowInputs) -> _TableRowOutputs
    static func _tableRowCount(inputs: _TableRowInputs) -> Int?
    static func _containsOutlineSymbol(inputs: _TableRowInputs) -> Bool
}
extension TableRowContent where TableRowBody == Never {
    public var tableRowBody: Never { fatalError() }
}
extension TableRowContent {
    public static func _makeRows(content: _GraphValue<Self>, inputs: _TableRowInputs) -> _TableRowOutputs { return _TableRowOutputs() }
    public static func _tableRowCount(inputs: _TableRowInputs) -> Int? { return 1 }
    public static func _containsOutlineSymbol(inputs: _TableRowInputs) -> Bool { return false }
}
public typealias SortComparator = Foundation.SortComparator
public struct KeyPathComparator<Compared>: Foundation.SortComparator {
    public var keyPath: AnyKeyPath
    public var order: SortOrder
    public init<Value>(_ keyPath: KeyPath<Compared, Value>, order: SortOrder = .forward) { self.keyPath = keyPath; self.order = order }
    public func compare(_ lhs: Compared, _ rhs: Compared) -> ComparisonResult { return .orderedSame }
}
public protocol TableColumnContent<TableRowValue, TableColumnSortComparator> {
    associatedtype TableRowValue: Identifiable
    associatedtype TableColumnSortComparator: SortComparator
    associatedtype TableColumnBody: TableColumnContent = Never
    var tableColumnBody: Self.TableColumnBody { get }
    static func _makeContent(content: _GraphValue<Self>, inputs: _TableColumnInputs) -> _TableColumnOutputs
    static func _tableColumnCount(inputs: _TableColumnInputs) -> Int?
}
extension TableColumnContent where TableColumnBody == Never {
    public var tableColumnBody: Never { fatalError() }
}
extension TableColumnContent {
    public static func _makeContent(content: _GraphValue<Self>, inputs: _TableColumnInputs) -> _TableColumnOutputs { return _TableColumnOutputs() }
    public static func _tableColumnCount(inputs: _TableColumnInputs) -> Int? { return 1 }
}
public struct EmptyTableRowContent<Value: Identifiable>: TableRowContent {
    public typealias TableRowValue = Value
    public typealias TableRowBody = Never
    public init() {}
}


public struct Table<Value: Identifiable, Rows: TableRowContent, Columns: TableColumnContent>: View, _SwiftUIViewNode where Rows.TableRowValue == Value, Columns.TableRowValue == Value {
    public var rows: [Value]
    public var columns: Columns
    public init(columns: () -> Columns, rows: () -> Rows) {
        self.columns = columns(); self.rows = []
        _ = rows()
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Table", props: ["rows": "\(rows.count)"])
        return n
    }
}
public struct TableColumn<RowValue: Identifiable, Sort: SortComparator, Content: View, Label: View>: View, TableColumnContent {
    public typealias TableRowValue = RowValue
    public typealias TableColumnSortComparator = Sort
    public typealias TableColumnBody = Never
    public var title: String
    public var content: (RowValue) -> Content
    public var label: Label?
    public var sort: Sort?
    public init(_ titleKey: LocalizedStringKey, content: @escaping (RowValue) -> Content, @ViewBuilder label: () -> Label) {
        self.title = titleKey.key; self.content = content; self.label = label(); self.sort = nil
    }
    public init(_ titleKey: LocalizedStringKey, sortUsing comparator: Sort, @ViewBuilder content: @escaping (RowValue) -> Content) where RowValue == Sort.Compared, Label == Text {
        self.title = titleKey.key; self.content = content; self.label = Text(titleKey); self.sort = comparator
    }
    @_disfavoredOverload public init<S: StringProtocol>(_ title: S, sortUsing comparator: Sort, @ViewBuilder content: @escaping (RowValue) -> Content) where RowValue == Sort.Compared, Label == Text {
        self.title = String(title); self.content = content; self.label = Text(title); self.sort = comparator
    }
    public init(_ text: Text, sortUsing comparator: Sort, @ViewBuilder content: @escaping (RowValue) -> Content) where RowValue == Sort.Compared, Label == Text {
        self.title = _textString(text); self.content = content; self.label = text; self.sort = comparator
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        return _VNode(kind: "TableColumn", props: ["title": title])
    }
}
extension TableColumn where Sort == Never, Label == Text {
    public init(_ titleKey: LocalizedStringKey, @ViewBuilder content: @escaping (RowValue) -> Content) {
        self.title = titleKey.key; self.content = content; self.label = Text(titleKey); self.sort = nil
    }
    @_disfavoredOverload public init<S: StringProtocol>(_ title: S, @ViewBuilder content: @escaping (RowValue) -> Content) {
        self.title = String(title); self.content = content; self.label = Text(title); self.sort = nil
    }
    public init(_ text: Text, @ViewBuilder content: @escaping (RowValue) -> Content) {
        self.title = _textString(text); self.content = content; self.label = text; self.sort = nil
    }
    public init(_ titleKey: LocalizedStringKey, value: KeyPath<RowValue, String>) where Content == Text {
        self.title = titleKey.key; self.content = { Text($0[keyPath: value]) }; self.label = Text(titleKey); self.sort = nil
    }
    @_disfavoredOverload public init<S: StringProtocol>(_ title: S, value: KeyPath<RowValue, String>) where Content == Text {
        self.title = String(title); self.content = { Text($0[keyPath: value]) }; self.label = Text(title); self.sort = nil
    }
    public init(_ text: Text, value: KeyPath<RowValue, String>) where Content == Text {
        self.title = _textString(text); self.content = { Text($0[keyPath: value]) }; self.label = text; self.sort = nil
    }
}

// ---- AsyncImage / TimelineView / PhaseAnimator / KeyframeAnimator --------

public enum AsyncImagePhase {
    case empty
    case success(Image)
    case failure(Error)
    public var image: Image? {
        if case .success(let i) = self { return i }
        return nil
    }
    public var error: Error? {
        if case .failure(let e) = self { return e }
        return nil
    }
}
public struct AsyncImage<Content: View>: View, _SwiftUIViewNode {
    public var url: URL?
    public var content: (AsyncImagePhase) -> Content
    public init(url: URL?, @ViewBuilder content: @escaping (AsyncImagePhase) -> Content) {
        self.url = url; self.content = content
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "AsyncImage", props: ["url": url?.absoluteString ?? ""])
        n.add(_renderAny(content(.empty)))
        return n
    }
}
extension AsyncImage where Content == Image {
    public init(url: URL?, scale: CGFloat = 1) { self.url = url; self.content = { $0.image ?? Image(systemName: "photo") } }
}
extension AsyncImage {
}

public struct TimelineView<Schedule: TimelineSchedule, Content> {
    public struct Context {
        public enum Cadence: Comparable, Sendable {
            case live, seconds, minutes
            public static func == (a: Cadence, b: Cadence) -> Bool {
                func rank(_ c: Cadence) -> Int { switch c { case .live: return 0; case .seconds: return 1; case .minutes: return 2 } }
                return rank(a) == rank(b)
            }
            public static func < (a: Cadence, b: Cadence) -> Bool {
                func rank(_ c: Cadence) -> Int { switch c { case .live: return 0; case .seconds: return 1; case .minutes: return 2 } }
                return rank(a) < rank(b)
            }
        }
        public let date: Date
        public let cadence: TimelineView<Schedule, Content>.Context.Cadence
        public init(date: Date = Date(timeIntervalSince1970: 0), cadence: Cadence = .live) {
            self.date = date; self.cadence = cadence
        }
    }
    public var schedule: Schedule
    public var content: (TimelineView<Schedule, Content>.Context) -> Content
    public var date: Date
}
public typealias TimelineViewDefaultContext = TimelineView<EveryMinuteTimelineSchedule, Never>.Context
extension TimelineView: View where Content: View {
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension TimelineView: _SwiftUIViewNode where Content: View {
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "TimelineView")
        let d = date
        n.timelineBuilder = { _ in _renderAny(self.content(TimelineView<Schedule, Content>.Context(date: d, cadence: .live))) }
        return n
    }
}
extension TimelineView where Content: View {
    @_alwaysEmitIntoClient public init(_ schedule: Schedule, @ViewBuilder content: @escaping (TimelineViewDefaultContext) -> Content) {
        self.init(schedule) { (ctx: TimelineView<Schedule, Content>.Context) -> Content in
            content(unsafeBitCast(ctx, to: TimelineViewDefaultContext.self))
        }
    }
    @_disfavoredOverload public init(_ schedule: Schedule, @ViewBuilder content: @escaping (TimelineView<Schedule, Content>.Context) -> Content) {
        self.schedule = schedule; self.content = content; self.date = Date(timeIntervalSince1970: 0)
    }
    public init(_ schedule: Schedule, _ date: Date, @ViewBuilder content: @escaping (TimelineView<Schedule, Content>.Context) -> Content) {
        self.schedule = schedule; self.content = content; self.date = date
    }
}
public struct Period: Equatable {
    public var date: Date
    public init(date: Date) { self.date = date }
}
public protocol TimelineSchedule {
    associatedtype Entries: Sequence where Entries.Element == Date
    func entries(from startDate: Date, mode: TimelineScheduleMode) -> Self.Entries
}
public struct EveryMinuteTimelineSchedule: TimelineSchedule, Equatable {
    public struct Entries: Sequence, IteratorProtocol {
        public mutating func next() -> Date? { return nil }
    }
    public init() {}
    public func entries(from startDate: Date, mode: TimelineScheduleMode) -> Entries { return Entries() }
}
public struct AnimationTimelineSchedule: TimelineSchedule, Equatable {
    public struct Entries: Sequence, IteratorProtocol {
        public mutating func next() -> Date? { return nil }
    }
    public init(minimumInterval: Double? = nil, paused: Bool = false) {}
    public func entries(from startDate: Date, mode: TimelineScheduleMode) -> Entries { return Entries() }
}
public struct PeriodicTimelineSchedule: TimelineSchedule, Equatable {
    public struct Entries: Sequence, IteratorProtocol {
        public mutating func next() -> Date? { return nil }
    }
    public var startDate: Date = Date(timeIntervalSince1970: 0)
    public var interval: Double = 1
    public init(from startDate: Date, by interval: Double) { self.startDate = startDate; self.interval = interval }
    public func entries(from startDate: Date, mode: TimelineScheduleMode) -> Entries { return Entries() }
}
extension TimelineSchedule where Self == PeriodicTimelineSchedule {
    public static func periodic(from startDate: Date, by interval: Double) -> PeriodicTimelineSchedule { return PeriodicTimelineSchedule(from: startDate, by: interval) }
}
extension TimelineSchedule where Self == EveryMinuteTimelineSchedule {
    public static var everyMinute: EveryMinuteTimelineSchedule { return EveryMinuteTimelineSchedule() }
}
extension TimelineSchedule where Self == AnimationTimelineSchedule {
    public static func animation(minimumInterval: Double? = nil, paused: Bool = false) -> AnimationTimelineSchedule { return AnimationTimelineSchedule(minimumInterval: minimumInterval, paused: paused) }
}

public struct PhaseAnimator<Phase: Equatable, Content: View>: View, _SwiftUIViewNode {
    public var phases: [Phase]
    public var content: (Phase) -> Content
    public init(_ phases: [Phase], @ViewBuilder content: @escaping (Phase) -> Content) {
        self.phases = phases; self.content = content
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "PhaseAnimator", props: ["phases": "\(phases.count)"])
        // Store all phases so renderers/tests can step through them; draw the
        // first phase initially.
        n.phaseBuilder = { i in
            let idx = max(0, min(i, self.phases.count - 1))
            return self.phases.isEmpty ? _VNode(kind: "Empty") : _renderAny(self.content(self.phases[idx]))
        }
        if !phases.isEmpty { n.add(_renderAny(content(phases[0]))) }
        return n
    }
}
public struct KeyframeAnimator<Value: Animatable, KeyframePath: Keyframes, Content: View>: View, _SwiftUIViewNode where Value == KeyframePath.Value {
    public var initialValue: Value
    public var content: (Value) -> Content
    public var keyframes: (Value) -> KeyframePath
    public init(initialValue: Value, trigger: some Equatable, @ViewBuilder content: @escaping (Value) -> Content, @KeyframesBuilder<Value> keyframes: @escaping (Value) -> KeyframePath) {
        self.initialValue = initialValue; self.content = content; self.keyframes = keyframes
    }
    public init(initialValue: Value, repeating: Bool = true, @ViewBuilder content: @escaping (Value) -> Content, @KeyframesBuilder<Value> keyframes: @escaping (Value) -> KeyframePath) {
        self.initialValue = initialValue; self.content = content; self.keyframes = keyframes
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "KeyframeAnimator")
        // Resolve the keyframe timeline and expose an evaluator so renderers
        // can sample any time (and stats can record 0 / 0.5 / 1.0 values).
        let timeline = KeyframeTimeline(initialValue: initialValue) { keyframes(initialValue) }
        n.keyframeDuration = timeline.duration
        n.keyframeBuilder = { t in _renderAny(self.content(timeline.value(time: t))) }
        n.add(_renderAny(content(timeline.value(time: _dwKeyframeTime * timeline.duration))))
        return n
    }
}
public struct KeyframeTrack<Root, Value, Content>: Keyframes where Content: KeyframeTrackContent, Content.Value == Value, Value: Animatable {
    public typealias Body = KeyframeTrack<Root, Value, Content>
    public var body: KeyframeTrack<Root, Value, Content> { return self }
    public var content: Content
    public init(_ content: Content) where Root == Value { self.content = content }
    public init(_ keyPath: WritableKeyPath<Root, Value>, _ content: Content) { self.content = content }
    public init(_ keyPath: KeyPath<Root, Value>, _ content: Content) { self.content = content }
    public func _resolve(into resolved: inout _ResolvedKeyframes<Value>, initialValue: Value, initialVelocity: Value?) {
        var rc = _ResolvedKeyframeTrackContent<Value>(value: initialValue)
        content._resolve(into: &rc)
        for pair in rc.keyframes { resolved.keyframes.append(pair) }
    }
}
public struct CubicKeyframe<Value: Animatable>: KeyframeTrackContent {
    public typealias Body = CubicKeyframe<Value>
    public var body: CubicKeyframe<Value> { return self }
    public var toValue: Value
    public var duration: Double
    public init(_ value: Value, duration: Double) { self.toValue = value; self.duration = duration }
    public func _resolve(into resolved: inout _ResolvedKeyframeTrackContent<Value>) {
        resolved.add(toValue, duration: duration)
    }
}
public struct LinearKeyframe<Value: Animatable>: KeyframeTrackContent {
    public typealias Body = LinearKeyframe<Value>
    public var body: LinearKeyframe<Value> { return self }
    public var toValue: Value
    public var duration: Double
    public var timingCurve: UnitCurve
    public init(_ value: Value, duration: Double, timingCurve: UnitCurve = .linear) {
        self.toValue = value; self.duration = duration; self.timingCurve = timingCurve
    }
    public func _resolve(into resolved: inout _ResolvedKeyframeTrackContent<Value>) {
        resolved.add(toValue, duration: duration)
    }
}
public struct SpringKeyframe<Value: Animatable>: KeyframeTrackContent {
    public typealias Body = SpringKeyframe<Value>
    public var body: SpringKeyframe<Value> { return self }
    public var toValue: Value
    public var duration: Double
    public init(_ value: Value, duration: Double, spring: Spring = Spring()) { self.toValue = value; self.duration = duration }
    public func _resolve(into resolved: inout _ResolvedKeyframeTrackContent<Value>) {
        resolved.add(toValue, duration: duration)
    }
}

// ---- ViewThatFits --------------------------------------------------------

public struct ViewThatFits<Content: View>: View, _SwiftUIViewNode {
    public var content: Content
    public var axes: Axis.Set
    public init(in axes: Axis.Set = [.horizontal, .vertical], @ViewBuilder content: () -> Content) {
        self.content = content(); self.axes = axes
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "ViewThatFits")
        n.add(_renderAny(content))
        return n
    }
}

// ---- Typed NavigationPath ------------------------------------------------

public struct NavigationPath: Equatable {
    public var elements: [Any] = []
    public var count: Int { return elements.count }
    public var isEmpty: Bool { return elements.isEmpty }
    public init() {}
    public init<S: Sequence>(_ elements: S) where S.Element: Hashable { self.elements = elements.map { $0 } }
    public mutating func append<V: Hashable>(_ value: V) { elements.append(value) }
    public mutating func removeLast(_ k: Int = 1) {
        for _ in 0..<min(k, elements.count) { elements.removeLast() }
    }
    public mutating func removeLast() { if !elements.isEmpty { elements.removeLast() } }
    public static func == (a: NavigationPath, b: NavigationPath) -> Bool {
        return a.elements.count == b.elements.count && "\(a.elements)" == "\(b.elements)"
    }
}

public struct NavigationStackV2<Content: View>: View {
    public var content: Content
    public init(@ViewBuilder content: () -> Content) { self.content = content() }
    public var body: Never { fatalError() }
}

// Typed-path NavigationStack initializer is provided in an extension below
// (the generic `NavigationStack<Content>` is extended to accept a typed path
// binding via a wrapper view).
public struct _TypedNavigationStack<Content: View, PathValue: Hashable>: View, _SwiftUIViewNode {
    public var content: Content
    public var path: Binding<[PathValue]>
    public var builder: (PathValue) -> _VNode
    public init(path: Binding<[PathValue]>, @ViewBuilder content: () -> Content, builder: @escaping (PathValue) -> _VNode) {
        self.content = content(); self.path = path; self.builder = builder
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "NavigationStack")
        n.add(_renderAny(content))
        return n
    }
}

// ---- TabView with Tab builder -------------------------------------------

public struct Tab<Value, Content, Label> {
    public var content: Content
    public var label: Label
    public var value: Value
}
extension Tab: _TabRenderNode where Value: Hashable, Content: View, Label: View {
    func _makeTabNode() -> _VNode {
        let ln = _renderAny(label)
        var title = ""
        if ln.kind == "Text" { title = ln.props["text"] ?? "" } else { title = ln.children.first?.props["text"] ?? "" }
        let n = _VNode(kind: "Tab", props: ["title": title, "value": "\(value)"])
        n.tabValueAny = "\(value)"
        n.add(_renderAny(label))
        n.add(_renderAny(content))
        return n
    }
}
extension Tab: TabContent where Value: Hashable, Content: View, Label: View {
    public typealias TabValue = Value
    public typealias Body = Tab<Value, Content, Label>
    public var body: Tab<Value, Content, Label> { return self }
    public var _identifiedView: some View { return EmptyView() }
    public init(_ titleKey: LocalizedStringKey, value: Value, @ViewBuilder content: () -> Content) where Label == Text {
        self.label = Text(titleKey); self.content = content(); self.value = value
    }
    @_disfavoredOverload public init<S: StringProtocol>(_ title: S, value: Value, @ViewBuilder content: () -> Content) where Label == Text {
        self.label = Text(title); self.content = content(); self.value = value
    }
    public init(value: Value, @ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        self.label = label(); self.content = content(); self.value = value
    }
    public init(_ titleKey: LocalizedStringKey, systemImage: String, value: Value, @ViewBuilder content: () -> Content) where Label == DefaultTabLabel {
        self.label = DefaultTabLabel(); self.content = content(); self.value = value
    }
    @_disfavoredOverload public init<S: StringProtocol>(_ title: S, systemImage: String, value: Value, @ViewBuilder content: () -> Content) where Label == DefaultTabLabel {
        self.label = DefaultTabLabel(); self.content = content(); self.value = value
    }
    public init(_ titleKey: LocalizedStringKey, systemImage: String, @ViewBuilder content: () -> Content) where Label == DefaultTabLabel {
        self.label = DefaultTabLabel(); self.content = content(); self.value = Never.self as! Value
    }
    public init(value: Value, @ViewBuilder content: () -> Content) where Label == EmptyView {
        self.label = EmptyView() as! Label; self.content = content(); self.value = value
    }
    public init(_ title: Text, systemImage: String, value: Value, @ViewBuilder content: () -> Content) where Label == DefaultTabLabel {
        self.label = DefaultTabLabel(); self.content = content(); self.value = value
    }
}
extension Tab where Value == Never, Content: View, Label: View {
    public init(_ titleKey: LocalizedStringKey, systemImage: String, @ViewBuilder content: () -> Content) where Label == DefaultTabLabel {
        self.label = DefaultTabLabel(); self.content = content(); self.value = Never.self as! Value
    }
    @_disfavoredOverload public init<S: StringProtocol>(_ title: S, systemImage: String, @ViewBuilder content: () -> Content) where Label == DefaultTabLabel {
        self.label = DefaultTabLabel(); self.content = content(); self.value = Never.self as! Value
    }
    public init(@ViewBuilder content: () -> Content) where Label == EmptyView {
        self.label = EmptyView() as! Label; self.content = content(); self.value = Never.self as! Value
    }
    public init(_ titleKey: LocalizedStringKey, @ViewBuilder content: () -> Content) where Label == Text {
        self.label = Text(titleKey); self.content = content(); self.value = Never.self as! Value
    }
    @_disfavoredOverload public init<S: StringProtocol>(_ title: S, @ViewBuilder content: () -> Content) where Label == Text {
        self.label = Text(title); self.content = content(); self.value = Never.self as! Value
    }
}
extension Tab where Value == Never, Content == EmptyView, Label == Text {
    public init(_ titleKey: LocalizedStringKey, systemImage: String) {
        self.label = Text(titleKey); self.content = EmptyView() as! Content; self.value = Never.self as! Value
    }
}

public struct TabViewV2<Content: View, SelectionValue: Hashable>: View, _SwiftUIViewNode {
    public var content: Content
    public var selection: Binding<SelectionValue>?
    public init(selection: Binding<SelectionValue>?, @ViewBuilder content: () -> Content) {
        self.content = content(); self.selection = selection
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "TabView")
        let sel = selection?.wrappedValue
        n.props["selectedValue"] = sel.map { "\($0)" } ?? ""
        n.add(_renderAny(content))
        return n
    }
}

// ---- Scenes: Window / DocumentGroup / Commands / MenuBarExtra ------------

public struct Window<Content: View>: Scene {
    public var content: () -> Content
    public var title: String
    public var id: String
    public init(_ titleKey: String, id: String, @ViewBuilder content: () -> Content) {
        self.title = titleKey; self.id = id; let v = content(); self.content = { v }
    }
    @_disfavoredOverload public init<S: StringProtocol>(_ title: S, id: String, @ViewBuilder content: () -> Content) {
        self.title = String(title); self.id = id; let v = content(); self.content = { v }
    }
    public init(_ titleKey: LocalizedStringKey, id: String, @ViewBuilder content: () -> Content) {
        self.title = titleKey.key; self.id = id; let v = content(); self.content = { v }
    }
    public init(_ title: Text, id: String, @ViewBuilder content: () -> Content) {
        self.title = _textString(title); self.id = id; let v = content(); self.content = { v }
    }
    public var _sceneNode: _SceneNode {
        let n = _SceneNode(kind: "Window")
        n.title = title
        n.rootBuilder = { _renderAny(self.content()) }
        return n
    }
}

public struct WindowGroupV2<Content: View, D: Hashable>: Scene {
    public var content: (Binding<D?>) -> Content
    public var title: String
    public init(_ titleKey: String = "", for valueType: D.Type, @ViewBuilder content: @escaping (Binding<D?>) -> Content) {
        self.title = titleKey; self.content = content
    }
    public var _sceneNode: _SceneNode {
        let n = _SceneNode(kind: "WindowGroup")
        n.title = title
        n.rootBuilder = { _renderAny(self.content(Binding.constant(nil))) }
        return n
    }
}

public struct DocumentGroup<Document: AnyObject, Content: View>: Scene {
    public var content: (Binding<Document?>) -> Content
    public var title: String
    public init(_ titleKey: String = "", @ViewBuilder content: @escaping (Binding<Document?>) -> Content) {
        self.title = titleKey; self.content = content
    }
    public var _sceneNode: _SceneNode {
        let n = _SceneNode(kind: "DocumentGroup")
        n.title = title
        n.rootBuilder = { _renderAny(self.content(Binding.constant(nil))) }
        return n
    }
}

public struct _CommandsInputs { public init() {} }
public struct _CommandsOutputs { public init() {} }
public struct _ResolvedCommands { public init() {} }
public protocol Commands {
    associatedtype Body: Commands
    @CommandsBuilder var body: Self.Body { get }
    static func _makeCommands(content: _GraphValue<Self>, inputs: _CommandsInputs) -> _CommandsOutputs
    func _resolve(into resolved: inout _ResolvedCommands)
}
extension Commands {
    public static func _makeCommands(content: _GraphValue<Self>, inputs: _CommandsInputs) -> _CommandsOutputs { return _CommandsOutputs() }
    public func _resolve(into resolved: inout _ResolvedCommands) {}
}
extension Never: Commands {
    public typealias Body = Never
}
public struct EmptyCommands: Commands {
    public typealias Body = Never
    public var body: Never { fatalError() }
    public init() {}
}
public struct CommandGroup<Content: View>: Commands {
    public typealias Body = Never
    public var content: Content
    public var body: Never { fatalError() }
    public init(before group: CommandGroupPlacement, @ViewBuilder addition: () -> Content) { self.content = addition() }
    public init(after group: CommandGroupPlacement, @ViewBuilder addition: () -> Content) { self.content = addition() }
    public init(replacing group: CommandGroupPlacement, @ViewBuilder addition: () -> Content) { self.content = addition() }
}
public struct CommandMenu<Content: View>: Commands {
    public typealias Body = Never
    public var title: String
    public var content: Content
    public var body: Never { fatalError() }
    public init(_ nameKey: LocalizedStringKey, @ViewBuilder content: () -> Content) { self.title = nameKey.key; self.content = content() }
    public init(_ name: Text, @ViewBuilder content: () -> Content) { self.title = name.content; self.content = content() }
    @_disfavoredOverload public init<S: StringProtocol>(_ name: S, @ViewBuilder content: () -> Content) { self.title = String(name); self.content = content() }
}
public struct TupleCommandContent<T>: Commands {
    public typealias Body = Never
    public var body: Never { fatalError() }
    public init(_ value: T) {}
}
public struct CommandGroupPlacement: Hashable, Sendable {
    public var rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }
    public static let appInfo = CommandGroupPlacement(rawValue: 0)
    public static let appSettings = CommandGroupPlacement(rawValue: 1)
    public static let appVisibility = CommandGroupPlacement(rawValue: 2)
    public static let appTermination = CommandGroupPlacement(rawValue: 3)
    public static let newItem = CommandGroupPlacement(rawValue: 4)
    public static let saveItem = CommandGroupPlacement(rawValue: 5)
    public static let importExport = CommandGroupPlacement(rawValue: 6)
    public static let printItem = CommandGroupPlacement(rawValue: 7)
    public static let undoRedo = CommandGroupPlacement(rawValue: 8)
    public static let pasteboard = CommandGroupPlacement(rawValue: 9)
    public static let textEditing = CommandGroupPlacement(rawValue: 10)
    public static let textFormatting = CommandGroupPlacement(rawValue: 11)
    public static let toolbar = CommandGroupPlacement(rawValue: 12)
    public static let sidebar = CommandGroupPlacement(rawValue: 13)
    public static let windowSize = CommandGroupPlacement(rawValue: 14)
    public static let windowArrangement = CommandGroupPlacement(rawValue: 15)
    public static let help = CommandGroupPlacement(rawValue: 16)
    public static let view = CommandGroupPlacement(rawValue: 17)
    public static let window = CommandGroupPlacement(rawValue: 18)
    public static let systemServices = CommandGroupPlacement(rawValue: 19)
    public static let windowList = CommandGroupPlacement(rawValue: 20)
    public static let singleWindowList = CommandGroupPlacement(rawValue: 21)
    public static let text = CommandGroupPlacement(rawValue: 22)
}

public struct ToolbarItem<ID, Content: View>: View, _SwiftUIViewNode {
    public var content: Content
    public var placement: String
    public var id: ID
    public init(id: ID, placement: ToolbarItemPlacement = .automatic, @ViewBuilder content: () -> Content) {
        self.placement = "\(placement.rawValue)"; self.content = content(); self.id = id
    }
    public init(placement: String = "automatic", @ViewBuilder content: () -> Content) where ID == () {
        self.placement = placement; self.content = content(); self.id = () as! ID
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "ToolbarItem", props: ["placement": placement])
        n.add(_renderAny(content))
        return n
    }
}
extension ToolbarItem: ToolbarContent {}
extension ToolbarItem where ID == () {
    public init(placement: ToolbarItemPlacement = .automatic, @ViewBuilder content: () -> Content) {
        self.placement = "\(placement.rawValue)"; self.content = content(); self.id = () as! ID
    }
}
public struct ToolbarItemGroup<Content: View>: View, _SwiftUIViewNode {
    public var content: Content
    public var placement: String
    public init(placement: ToolbarItemPlacement = .automatic, @ViewBuilder content: () -> Content) {
        self.placement = "\(placement.rawValue)"; self.content = content()
    }
    public init(placement: String, @ViewBuilder content: () -> Content) {
        self.placement = placement; self.content = content()
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "ToolbarItemGroup", props: ["placement": placement])
        n.add(_renderAny(content))
        return n
    }
}
public struct ToolbarItemPlacement {
    public var rawValue: Int
    public init() { rawValue = 0 }
    public init(rawValue: Int) { self.rawValue = rawValue }
    public static let automatic = ToolbarItemPlacement()
    public static let principal = ToolbarItemPlacement()
    public static let navigation = ToolbarItemPlacement()
    public static let primaryAction = ToolbarItemPlacement()
    public static let secondaryAction = ToolbarItemPlacement()
    public static let status = ToolbarItemPlacement()
    public static let confirmationAction = ToolbarItemPlacement()
    public static let cancellationAction = ToolbarItemPlacement()
    public static let destructiveAction = ToolbarItemPlacement()
    public static let keyboard = ToolbarItemPlacement()
    public static let bottomBar = ToolbarItemPlacement()
}

// ---- NSViewRepresentable / NSViewControllerRepresentable + NSHostingView -

public protocol NSViewRepresentable: View {
    associatedtype NSViewType: NSView
    associatedtype Coordinator = Void
    typealias Context = NSViewRepresentableContext<Self>
    func makeNSView(context: Context) -> NSViewType
    func updateNSView(_ nsView: NSViewType, context: Context)
}
public extension NSViewRepresentable {
    func updateNSView(_ nsView: NSViewType, context: Context) {}
    func makeCoordinator() -> Coordinator { return (() as! Coordinator) }
}
public struct NSViewRepresentableContext<View: NSViewRepresentable> {
    public let coordinator: View.Coordinator
    public var environment: EnvironmentValues
    public init(coordinator: View.Coordinator, environment: EnvironmentValues = EnvironmentValues()) {
        self.coordinator = coordinator; self.environment = environment
    }
}
public extension NSViewRepresentable {
    var body: Never { fatalError() }
}
public struct _ViewRepresentableWrapper<R: NSViewRepresentable>: View, _SwiftUIViewNode {
    public var representable: R
    public init(_ representable: R) { self.representable = representable }
    public var body: Never { fatalError() }
    /// Build the AppKit view from the representable: makeCoordinator() then
    /// makeNSView(context:) then updateNSView(_:context:) — exactly the order
    /// real SwiftUI uses when a representable enters the tree.
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "ViewRepresentable")
        n.viewRepresentable = representable
        let coord = representable.makeCoordinator()
        let ctx = NSViewRepresentableContext<R>(coordinator: coord, environment: EnvironmentValues.current)
        let v: NSView = representable.makeNSView(context: ctx)
        representable.updateNSView(v as! R.NSViewType, context: ctx)
        n.nsView = v
        n.props["repr"] = _dwReprName(representable, fallback: "\(R.self)")
        return n
    }
}
extension View {
    public func background<R: NSViewRepresentable>(_ representable: R) -> some View {
        return _ModifiedView(self, _Mod(name: "background.view", builder: { _renderAny(_ViewRepresentableWrapper(representable)) }))
    }
    public func overlay<R: NSViewRepresentable>(_ representable: R, alignment: Alignment = .center) -> some View {
        return _ModifiedView(self, _Mod(name: "overlay.view", args: ["align": "\(alignment.h.raw)/\(alignment.v.raw)"], builder: { _renderAny(_ViewRepresentableWrapper(representable)) }))
    }
}

public protocol NSViewControllerRepresentable: View {
    associatedtype NSViewControllerType: NSViewController
    associatedtype Coordinator = Void
    typealias Context = NSViewControllerRepresentableContext<Self>
    func makeNSViewController(context: Context) -> NSViewControllerType
    func updateNSViewController(_ nsViewController: NSViewControllerType, context: Context)
    func makeCoordinator() -> Coordinator
}
public extension NSViewControllerRepresentable {
    func updateNSViewController(_ nsViewController: NSViewControllerType, context: Context) {}
    func makeCoordinator() -> Coordinator where Coordinator == Void { return () }
}
/// Open an existential NSViewRepresentable through a generic helper so the
/// renderer can materialize arbitrary representables (Swift 5.7+ implicitly
/// opens the existential for a single generic parameter).
func _dwOpenRepresentable<R: NSViewRepresentable>(_ r: R) -> _VNode {
    return _ViewRepresentableWrapper(r)._makeNode()
}

@_silgen_name("dw_objc_className")
private func _dwReprClassObjcName(_ obj: UnsafeRawPointer?) -> UnsafePointer<CChar>?

func _dwReprName<T>(_ obj: T, fallback: String) -> String {
    // Value-type representables are not objects; box-free reflection via
    // Mirror keeps this working for structs and classes alike.
    let m = Mirror(reflecting: obj)
    if m.displayStyle == .class {
        let raw = UnsafeRawPointer(Unmanaged.passUnretained(obj as AnyObject).toOpaque())
        if let p = _dwReprClassObjcName(raw) { return String(cString: p) }
    }
    return fallback
}

public struct NSViewControllerRepresentableContext<ViewController: NSViewControllerRepresentable> {
    public let coordinator: ViewController.Coordinator
    public var environment: EnvironmentValues
    public init(coordinator: ViewController.Coordinator, environment: EnvironmentValues = EnvironmentValues()) {
        self.coordinator = coordinator; self.environment = environment
    }
}

/// Hosts a SwiftUI view inside AppKit (`NSView` subclass).
open class NSHostingView<Content: View>: NSView, NSUserInterfaceValidations, NSDraggingSource {
    public var rootView: Content
    private var _renderer: _SwiftUIRenderer?
    private var _node: _VNode?
    public var sizingOptions: NSHostingSizingOptions = .standardBounds
    public var safeAreaRegions: SafeAreaRegions = .all
    public var sceneBridgingOptions: NSHostingSceneBridgingOptions = [.title, .toolbars]
    public var firstTextLineCenter: CGFloat? = nil
    public required init(rootView: Content) {
        self.rootView = rootView
        super.init(frame: CGRect(x: 0, y: 0, width: 400, height: 300))
    }
    public required dynamic init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    public override final var isFlipped: Bool { get { return true } set {} }
    open override dynamic class var requiresConstraintBasedLayout: Bool { return true }
    open override dynamic var intrinsicContentSize: NSSize {
        let r = _SwiftUIRenderer(width: frame.size.width > 0 ? frame.size.width : 400, height: frame.size.height > 0 ? frame.size.height : 300)
        _ = r.render(rootView)
        return r.rootNode?.frames.last?.size ?? NSSize(width: 10, height: 10)
    }
    open override dynamic var firstBaselineOffsetFromTop: CGFloat { return 0 }
    open override dynamic var lastBaselineOffsetFromBottom: CGFloat { return 0 }
    open override dynamic var clipsToBounds: Bool { get { return true } set {} }
    open override dynamic var needsPanelToBecomeKey: Bool { return false }
    open override dynamic var userInterfaceLayoutDirection: NSUserInterfaceLayoutDirection { get { return .leftToRight } set {} }
    open override dynamic var layerContentsRedrawPolicy: NSView.LayerContentsRedrawPolicy { get { return .duringViewResize } set {} }
    open override dynamic var acceptsFirstResponder: Bool { return true }
    open override dynamic var accessibilityFocusedUIElement: Any? { return nil }
    open override dynamic func acceptsFirstMouse(for event: NSEvent?) -> Bool { return false }
    open override dynamic func shouldDelayWindowOrdering(for event: NSEvent) -> Bool { return false }
    open override dynamic func hitTest(_ point: NSPoint) -> NSView? { return super.hitTest(point) }
    open override dynamic func setFrameSize(_ newSize: NSSize) { super.setFrameSize(newSize) }
    open override dynamic func updateConstraints() { super.updateConstraints() }
    open override dynamic func prepareForReuse() {}
    open override dynamic func viewWillMove(toWindow newWindow: NSWindow?) { super.viewWillMove(toWindow: newWindow) }
    open override dynamic func viewDidMoveToWindow() { super.viewDidMoveToWindow() }
    open override dynamic func viewDidChangeBackingProperties() {}
    open override dynamic func viewDidChangeEffectiveAppearance() {}
    open override dynamic func didChangeValue(forKey key: String) { super.didChangeValue(forKey: key) }
    open override dynamic func didAddSubview(_ subview: NSView) { super.didAddSubview(subview) }
    open override dynamic func willRemoveSubview(_ subview: NSView) { super.willRemoveSubview(subview) }
    open override dynamic func mouseDown(with nsEvent: NSEvent) { super.mouseDown(with: nsEvent) }
    open override dynamic func mouseDragged(with nsEvent: NSEvent) { super.mouseDragged(with: nsEvent) }
    open override dynamic func mouseUp(with nsEvent: NSEvent) { super.mouseUp(with: nsEvent) }
    open override dynamic func rightMouseDown(with nsEvent: NSEvent) { super.rightMouseDown(with: nsEvent) }
    open override dynamic func rightMouseDragged(with nsEvent: NSEvent) { super.rightMouseDragged(with: nsEvent) }
    open override dynamic func rightMouseUp(with nsEvent: NSEvent) { super.rightMouseUp(with: nsEvent) }
    open override dynamic func otherMouseDown(with nsEvent: NSEvent) { super.otherMouseDown(with: nsEvent) }
    open override dynamic func otherMouseDragged(with nsEvent: NSEvent) { super.otherMouseDragged(with: nsEvent) }
    open override dynamic func otherMouseUp(with nsEvent: NSEvent) { super.otherMouseUp(with: nsEvent) }
    open override dynamic func mouseEntered(with nsEvent: NSEvent) { super.mouseEntered(with: nsEvent) }
    open override dynamic func mouseMoved(with nsEvent: NSEvent) { super.mouseMoved(with: nsEvent) }
    open override dynamic func mouseExited(with nsEvent: NSEvent) { super.mouseExited(with: nsEvent) }
    open override dynamic func cursorUpdate(with event: NSEvent) { super.cursorUpdate(with: event) }
    open override dynamic func scrollWheel(with nsEvent: NSEvent) { super.scrollWheel(with: nsEvent) }
    open override dynamic func magnify(with nsEvent: NSEvent) { super.magnify(with: nsEvent) }
    open override dynamic func rotate(with nsEvent: NSEvent) { super.rotate(with: nsEvent) }
    open override dynamic func touchesBegan(with nsEvent: NSEvent) { super.touchesBegan(with: nsEvent) }
    open override dynamic func touchesMoved(with nsEvent: NSEvent) { super.touchesMoved(with: nsEvent) }
    open override dynamic func touchesEnded(with nsEvent: NSEvent) { super.touchesEnded(with: nsEvent) }
    open override dynamic func touchesCancelled(with nsEvent: NSEvent) { super.touchesCancelled(with: nsEvent) }
    open override dynamic func menu(for event: NSEvent) -> NSMenu? { return super.menu(for: event) }
    open override dynamic func performKeyEquivalent(with nsEvent: NSEvent) -> Bool { return super.performKeyEquivalent(with: nsEvent) }
    open override dynamic func keyDown(with event: NSEvent) { super.keyDown(with: event) }
    open override dynamic func keyUp(with event: NSEvent) { super.keyUp(with: event) }
    open override dynamic func insertText(_ insertString: Any) { super.insertText(insertString) }
    open override dynamic func doCommand(by selector: Selector) {}
    open override dynamic func responds(to selector: Selector!) -> Bool { return super.responds(to: selector) }
    open override dynamic func forwardingTarget(for selector: Selector!) -> Any? { return nil }
    open override dynamic func validRequestor(forSendType sendType: NSPasteboard.PasteboardType?, returnType: NSPasteboard.PasteboardType?) -> Any? { return super.validRequestor(forSendType: sendType, returnType: returnType) }
    open override dynamic func makeTouchBar() -> NSTouchBar? { return nil }
    open override dynamic func accessibilityChildren() -> [Any]? { return nil }
    open override dynamic func accessibilityChildrenInNavigationOrder() -> [any NSAccessibilityElementProtocol]? { return nil }
    open override dynamic func isAccessibilityElement() -> Bool { return true }
    open override dynamic func accessibilityRole() -> NSAccessibility.Role? { return .group }
    open override dynamic func accessibilitySubrole() -> NSAccessibility.Subrole? { return nil }
    open override dynamic func accessibilityHitTest(_ point: NSPoint) -> Any? { return self }
    public func validateUserInterfaceItem(_ item: any NSValidatedUserInterfaceItem) -> Bool { return true }
    public func draggingSession(_ session: NSDraggingSession, sourceOperationMaskFor context: NSDraggingContext) -> NSDragOperation { return .every }
    public func draggingSession(_ session: NSDraggingSession, willBeginAt screenPoint: NSPoint) {}
    public func draggingSession(_ session: NSDraggingSession, endedAt screenPoint: NSPoint, operation: NSDragOperation) {}
    public func measureAction(action: () -> Void) -> Double { let t = Date(); action(); return Date().timeIntervalSince(t) }
    public func measureRender(interval: Double = 1.0 / 60.0) -> Double { return interval }
    public func measureRenders(duration: Double) -> [Double] { return [] }
    public func measureRenders(seconds: Double) -> [Double] { return [] }
    public func viewForIdentifier<V: View, I: Hashable>(_ identifier: I, _ type: V.Type = V.self) -> V? { return nil }
    public func stateForIdentifier<I: Hashable, S, V: View>(_ id: I, type stateType: S.Type = S.self, in viewType: V.Type = V.self) -> Binding<S>? { return nil }
    public func _renderHosted(width: CGFloat, height: CGFloat) -> CGContext {
        let r = _SwiftUIRenderer(width: width, height: height)
        _renderer = r
        let ctx = r.render(rootView)
        _node = r.rootNode
        return ctx
    }
    open override func draw(_ dirtyRect: CGRect) {
        guard let ctx = NSGraphicsContext.current()?.cg else { return }
        let size = frame.size.width > 0 ? frame.size : bounds.size
        let r = _SwiftUIRenderer(width: size.width, height: size.height)
        _renderer = r
        let rendered = r.render(rootView)
        _node = r.rootNode
        for op in rendered.ops { ctx.ops.append(op) }
    }
    open override dynamic func layout() {
        super.layout()
        if let n = _node, let r = _renderer, n.kind != "" {
            _ = r.width; _ = r.height
        }
    }
}

/// Hosts a SwiftUI view inside AppKit view-controller hierarchies.
open class NSHostingController<Content: View>: NSViewController {
    public var rootView: Content
    public var sizingOptions: NSHostingSizingOptions = .standardBounds
    public var safeAreaRegions: SafeAreaRegions = .all
    public var sceneBridgingOptions: NSHostingSceneBridgingOptions = [.title, .toolbars]
    public init(rootView: Content) {
        self.rootView = rootView
        super.init()
        self.view = NSHostingView(rootView: rootView)
    }
    public init?(coder: NSCoder, rootView: Content) {
        self.rootView = rootView
        super.init()
        self.view = NSHostingView(rootView: rootView)
    }
    public required dynamic init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    open override dynamic var identifier: NSUserInterfaceItemIdentifier? { get { return super.identifier } set { super.identifier = newValue } }
    open override dynamic var preferredContentSize: NSSize { get { return super.preferredContentSize } set { super.preferredContentSize = newValue } }
    public func sizeThatFits(in size: CGSize) -> CGSize {
        let r = _SwiftUIRenderer(width: size.width, height: size.height)
        _ = r.render(rootView)
        if let n = r.rootNode {
            return CGSize(width: min(size.width, n.frames.last?.width ?? size.width), height: min(size.height, n.frames.last?.height ?? size.height))
        }
        return size
    }
}

/// `NSApplicationDelegateAdaptor`-style delegate holder.
final class _DelegateBox<D> { var value: D; init(_ v: D) { value = v } }
@propertyWrapper
public struct NSApplicationDelegateAdaptor<DelegateType: NSObject> {
    let box: _DelegateBox<DelegateType>
    public init(_ delegateType: DelegateType.Type = DelegateType.self) {
        self.box = _DelegateBox(DelegateType.init())
    }
    public var wrappedValue: DelegateType {
        get { return box.value }
        nonmutating set { box.value = newValue }
    }
}
extension NSApplicationDelegateAdaptor where DelegateType: ObservableObject {
    public var projectedValue: ObservedObject<DelegateType>.Wrapper {
        return ObservedObject<DelegateType>.Wrapper(obj: box.value)
    }
}

extension NavigationPath {
    public struct CodableRepresentation: Codable {
        public init(from decoder: Decoder) throws {}
        public func encode(to encoder: Encoder) throws {}
    }
}
