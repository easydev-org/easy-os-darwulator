// P27.3z+6: Apple internal (underscore-prefixed) View modifiers and the
// supporting SwiftUICore value types they reference.

// ---- Supporting value types ------------------------------------------------

@frozen public struct _ColorMatrix: Equatable, Codable {
    public var m11: Float = 1, m12: Float = 0, m13: Float = 0, m14: Float = 0, m15: Float = 0
    public var m21: Float = 0, m22: Float = 1, m23: Float = 0, m24: Float = 0, m25: Float = 0
    public var m31: Float = 0, m32: Float = 0, m33: Float = 1, m34: Float = 0, m35: Float = 0
    public var m41: Float = 0, m42: Float = 0, m43: Float = 0, m44: Float = 1, m45: Float = 0
    @inlinable public init() {}
    public init(color: Color, in environment: EnvironmentValues) {
        self.init()
        let r = color.resolve(in: environment)
        m11 = r.red; m22 = r.green; m33 = r.blue; m44 = r.opacity
    }
    public static func * (a: _ColorMatrix, b: _ColorMatrix) -> _ColorMatrix { return a }
    public static func == (a: _ColorMatrix, b: _ColorMatrix) -> Bool {
        return a.m11 == b.m11 && a.m12 == b.m12 && a.m13 == b.m13 && a.m14 == b.m14 && a.m15 == b.m15
            && a.m21 == b.m21 && a.m22 == b.m22 && a.m23 == b.m23 && a.m24 == b.m24 && a.m25 == b.m25
            && a.m31 == b.m31 && a.m32 == b.m32 && a.m33 == b.m33 && a.m34 == b.m34 && a.m35 == b.m35
            && a.m41 == b.m41 && a.m42 == b.m42 && a.m43 == b.m43 && a.m44 == b.m44 && a.m45 == b.m45
    }
}

@frozen public enum _VAlignment: Hashable, Sendable {
    case top
    case center
    case bottom
}

public protocol _Detachable {
    static func matches<K: PreferenceKey>(key: K.Type) -> Bool
    static var detachedProperties: _DetachableProperties { get }
}

public struct _DetachableProperties: OptionSet, Sendable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public static let position = _DetachableProperties(rawValue: 1 << 0)
    public static let size = _DetachableProperties(rawValue: 1 << 1)
    public static let transform = _DetachableProperties(rawValue: 1 << 2)
}

public struct _EmptyDetached: _Detachable {
    public static func matches<K: PreferenceKey>(key: K.Type) -> Bool { return false }
    public static var detachedProperties: _DetachableProperties { return [] }
}

public struct _DetachedPlaceholder<Detached: _Detachable>: View {
    public init() {}
    public typealias Body = Never
    public var body: Never { fatalError() }
}

@frozen public struct _BackdropEffectPlaceholder: View {
    @inlinable internal init() {}
    public typealias Body = Never
    public var body: Never { fatalError() }
}

public protocol _ScrollableContentProvider {
    associatedtype ScrollableContent: View
    var scrollableContent: Self.ScrollableContent { get }
    associatedtype Root: View
    func root(scrollView: _ScrollView<Self>.Main) -> Self.Root
}

public struct _ScrollViewConfig {
    public static let decelerationRateNormal: Double = 0.998
    public static let decelerationRateFast: Double = 0.99
    public enum ContentOffset {
        case initially(CGPoint)
        case binding(Binding<CGPoint>)
    }
    public var contentOffset: ContentOffset = .initially(.zero)
    public var contentInsets: EdgeInsets = EdgeInsets()
    public var decelerationRate: Double = _ScrollViewConfig.decelerationRateNormal
    public var alwaysBounceVertical: Bool = false
    public var alwaysBounceHorizontal: Bool = false
    public init() {}
}

public struct _ScrollView<Provider: _ScrollableContentProvider>: View {
    public var contentProvider: Provider
    public var config: _ScrollViewConfig
    public init(contentProvider: Provider, config: _ScrollViewConfig = _ScrollViewConfig()) {
        self.contentProvider = contentProvider; self.config = config
    }
    public typealias Body = Never
    public var body: Never { fatalError() }
    public struct Main: View {
        public typealias Body = Never
        public var body: Never { fatalError() }
    }
}

public struct _AligningContentProvider<Content: View>: _ScrollableContentProvider {
    public var content: Content
    public var horizontal: TextAlignment?
    public var vertical: _VAlignment?
    public init(content: Content, horizontal: TextAlignment? = nil, vertical: _VAlignment? = nil) {
        self.content = content; self.horizontal = horizontal; self.vertical = vertical
    }
    public struct AligningContentProviderLayout: ViewModifier {
        public typealias AnimatableData = EmptyAnimatableData
        public typealias Body = Never
        public init() {}
        public func body(content: _ViewModifierContent) -> Never { fatalError() }
    }
    public var scrollableContent: ModifiedContent<Content, _AligningContentProvider<Content>.AligningContentProviderLayout> {
        return ModifiedContent(content: content, modifier: AligningContentProviderLayout())
    }
    public typealias ScrollableContent = ModifiedContent<Content, _AligningContentProvider<Content>.AligningContentProviderLayout>
    public typealias Root = _ScrollViewRoot<_AligningContentProvider<Content>>
    public func root(scrollView: _ScrollView<Self>.Main) -> _ScrollViewRoot<Self> { return _ScrollViewRoot() }
}

public struct _ScrollViewRoot<P: _ScrollableContentProvider>: View {
    public init() {}
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension _AligningContentProvider.AligningContentProviderLayout: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode { return content() }
}
extension _ScrollViewRoot: _SwiftUIViewNode {
    func _makeNode() -> _VNode { return _VNode(kind: "Empty") }
}

// ---- Internal View modifiers -----------------------------------------------

extension View {
    public func _automaticPadding(_ edgeInsets: EdgeInsets? = nil) -> some View {
        return _ModifiedView(self, _Mod(name: "_automaticPadding"))
    }
    public func _ignoresAutomaticPadding(_ ignoresPadding: Bool) -> some View {
        return _ModifiedView(self, _Mod(name: "_ignoresAutomaticPadding", args: ["ignores": "\(ignoresPadding)"]))
    }
    public func _colorMonochrome(_ color: Color, amount: Double = 1, bias: Double = 0) -> some View {
        var m = _Mod(name: "colorMonochrome", args: ["amount": "\(amount)", "bias": "\(bias)"])
        m.color = color
        return _ModifiedView(self, m)
    }
    public func _colorMatrix(_ matrix: _ColorMatrix) -> some View {
        return _ModifiedView(self, _Mod(name: "_colorMatrix"))
    }
    public func _containerShape<T: InsettableShape>(_ shape: T) -> some View {
        return _ModifiedView(self, _Mod(name: "containerShape"))
    }
    public func _cover<Item: Identifiable, Content: View>(item: Binding<Item?>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping (Item) -> Content) -> some View {
        return _ModifiedView(self, _Mod(name: "fullScreenCover", isPresented: { item.wrappedValue != nil }))
    }
    public func _cover<Content: View>(isPresented: Binding<Bool>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping () -> Content) -> some View {
        return _ModifiedView(self, _Mod(name: "fullScreenCover", isPresented: { isPresented.wrappedValue }))
    }
    public func _defaultContext() -> some View {
        return _ModifiedView(self, _Mod(name: "_defaultContext"))
    }
    public func _detached<T: _Detachable, U: View>(with _: T.Type = T.self, _ transform: @escaping (_DetachedPlaceholder<T>) -> U) -> some View {
        return _ModifiedView(self, _Mod(name: "_detached"))
    }
    public func _detached<T: View>(_ transform: @escaping (_DetachedPlaceholder<_EmptyDetached>) -> T) -> some View {
        return _ModifiedView(self, _Mod(name: "_detached"))
    }
    public func _identified<I: Hashable>(by identifier: I) -> some View {
        return _ModifiedView(self, _Mod(name: "id", args: ["id": "\(identifier)"]))
    }
    public func _listLinkedGroup(_ isLinked: Bool) -> some View {
        return _ModifiedView(self, _Mod(name: "_listLinkedGroup", args: ["linked": "\(isLinked)"]))
    }
    public static func _logChanges() {}
    public static func _printChanges() {}
    public func _navigationDestination<Content: View>(isPresented: Binding<Bool>, @ViewBuilder content: () -> Content) -> some View {
        return _ModifiedView(self, _Mod(name: "navigationDestination", isPresented: { isPresented.wrappedValue }))
    }
    public func _navigationDestination<Item: Identifiable, Content: View>(item: Binding<Item?>, @ViewBuilder content: @escaping (Item) -> Content) -> some View {
        return _ModifiedView(self, _Mod(name: "navigationDestination", isPresented: { item.wrappedValue != nil }))
    }
    public func _navigationDestination(isPresented: Binding<Bool>, storyboardName: String) -> some View {
        return _ModifiedView(self, _Mod(name: "navigationDestination", isPresented: { isPresented.wrappedValue }))
    }
    public func _navigationDestination<Item: Identifiable>(item: Binding<Item?>, storyboardName: String) -> some View {
        return _ModifiedView(self, _Mod(name: "navigationDestination", isPresented: { item.wrappedValue != nil }))
    }
    public func _onBindingChange<Value: Equatable>(_ binding: Binding<Value>, perform action: @escaping (Value) -> Void) -> some View {
        return _ModifiedView(self, _Mod(name: "onChange"))
    }
    public func _onButtonGesture(pressing: ((Bool) -> Void)? = nil, perform action: @escaping () -> Void) -> some View {
        var m = _Mod(name: "onTap"); m.action = action
        return _ModifiedView(self, m)
    }
    public func _onEnvironmentChange<Value: Equatable>(_ keyPath: KeyPath<EnvironmentValues, Value>, perform action: @escaping (_ newValue: Value) -> Void) -> some View {
        return _ModifiedView(self, _Mod(name: "onChange"))
    }
    public func _onEnvironmentChange<Value: Equatable>(_ keyPath: KeyPath<EnvironmentValues, Value>, perform action: @escaping (_ oldValue: Value?, _ newValue: Value) -> Void) -> some View {
        return _ModifiedView(self, _Mod(name: "onChange"))
    }
    public func _prefersDefaultFocus(_ prefersDefaultFocus: Bool = true) -> some View {
        return _ModifiedView(self, _Mod(name: "prefersDefaultFocus", args: ["value": "\(prefersDefaultFocus)"]))
    }
    public func _scrollable(stretchChildrenToMaxHeight: Bool = false, horizontal: TextAlignment? = .center, vertical: _VAlignment? = .center) -> _ScrollView<_AligningContentProvider<Self>> {
        return _ScrollView(contentProvider: _AligningContentProvider(content: self, horizontal: horizontal, vertical: vertical))
    }
    public func _texturedSegmentedControlStyle() -> some View {
        return _ModifiedView(self, _Mod(name: "_texturedSegmentedControlStyle"))
    }
    public func _trait<K: _ViewTraitKey>(_ key: K.Type = K.self, _ value: K.Value, isEnabled: Bool) -> some View {
        return _ModifiedView(self, _Mod(name: "_trait"))
    }
    public func _backdropEffect<T: View>(_ effect: (_BackdropEffectPlaceholder) -> T) -> some View {
        return _ModifiedView(self, _Mod(name: "_backdropEffect"))
    }
    internal func _lineHeightMultiple(_ multiple: CGFloat) -> some View {
        return _ModifiedView(self, _Mod(name: "_lineHeightMultiple"))
    }
}

extension _DetachedPlaceholder: _SwiftUIViewNode {
    func _makeNode() -> _VNode { return _VNode(kind: "Empty") }
}

extension _BackdropEffectPlaceholder: _SwiftUIViewNode {
    func _makeNode() -> _VNode { return _VNode(kind: "Empty") }
}

extension _ScrollView: _SwiftUIViewNode {
    func _makeNode() -> _VNode { return _VNode(kind: "Empty") }
}
