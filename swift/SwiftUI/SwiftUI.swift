@_exported import Foundation
@_exported import CoreGraphics
@_exported import AppKit

// =====================================================================
// SwiftUI declarative layer — value-type Views, property wrappers and a
// headless renderer (view tree -> virtual nodes -> CGContext recording).
// =====================================================================

public protocol View {
    associatedtype Body: View
    @ViewBuilder var body: Self.Body { get }
}

// A View that draws nothing — used as the base case and for conditionals.
public struct EmptyView: View, _SwiftUIViewNode {
    public init() {}
    public var body: Never { fatalError("EmptyView has no body") }
    func _makeNode() -> _VNode { return _VNode(kind: "Empty") }
}
extension Never: View {
    public var body: Never { fatalError() }
}

extension View {
    public func _render() -> _VNode { return _renderAny(self) }
}

// A concrete render node produced from a View.
public final class _VNode {
    public var kind: String
    public var props: [String: String]
    public var frames: [CGRect]
    public var colors: [CGColor]
    public var children: [_VNode]
    public var action: (() -> Void)? = nil
    public init(kind: String, props: [String: String] = [:], children: [_VNode] = []) {
        self.kind = kind
        self.props = props
        self.frames = []
        self.colors = []
        self.children = children
    }
    public func add(_ c: _VNode) { children.append(c) }
}

protocol _SwiftUIViewNode { func _makeNode() -> _VNode }

// A View whose body is opaque (AnyView).
public struct AnyView: View, _SwiftUIViewNode {
    private let node: _VNode
    public init<V: View>(_ view: V) { self.node = _renderAny(view) }
    public init<V: View>(erasing view: V) { self.node = _renderAny(view) }
    public var body: Never { fatalError() }
    public var _node: _VNode { return node }
    func _makeNode() -> _VNode { return node }
}

func _renderAny<V: View>(_ view: V) -> _VNode {
    if let n = view as? _SwiftUIViewNode { return n._makeNode() }
    return _renderAny(view.body)
}

// ---- Colors ----

public struct Color: Equatable {
    public var r: Double, g: Double, b: Double, a: Double
    public init(red: Double, green: Double, blue: Double, opacity: Double = 1) {
        self.r = red; self.g = green; self.b = blue; self.a = opacity
    }
    public init(_ color: NSColor) {
        let c = color.cgColorValue.components
        if c.count >= 4 { self.init(red: c[0], green: c[1], blue: c[2], opacity: c[3]) }
        else { self.init(red: c[0], green: c[0], blue: c[0], opacity: c[1]) }
    }
    public init(white: Double, opacity: Double = 1) { self.init(red: white, green: white, blue: white, opacity: opacity) }
    public static let black = Color(red: 0, green: 0, blue: 0)
    public static let white = Color(red: 1, green: 1, blue: 1)
    public static let red = Color(red: 1, green: 0, blue: 0)
    public static let green = Color(red: 0, green: 1, blue: 0)
    public static let blue = Color(red: 0, green: 0, blue: 1)
    public static let yellow = Color(red: 1, green: 1, blue: 0)
    public static let orange = Color(red: 1, green: 0.5, blue: 0)
    public static let purple = Color(red: 0.5, green: 0, blue: 0.5)
    public static let gray = Color(red: 0.5, green: 0.5, blue: 0.5)
    public static let clear = Color(red: 0, green: 0, blue: 0, opacity: 0)
    public static let primary = Color(red: 0, green: 0, blue: 0)
    public static let secondary = Color(red: 0.4, green: 0.4, blue: 0.4)
    public static let accentColor = Color(red: 0, green: 0.478, blue: 1)
    public var cgColor: CGColor { return CGColor(red: CGFloat(r), green: CGFloat(g), blue: CGFloat(b), alpha: CGFloat(a)) }
    public var hexString: String {
        func h(_ v: Double) -> String {
            let n = max(0, min(255, Int((v * 255).rounded())))
            let s = String(n, radix: 16)
            return s.count == 1 ? "0" + s : s
        }
        return h(r) + h(g) + h(b)
    }
}

// ---- Font ----

public struct Font: Equatable {
    public enum Weight: String { case ultraLight, thin, light, regular, medium, semibold, bold, heavy, black }
    public var size: CGFloat
    public var weight: Weight
    public var design: String
    public var isMonospaced: Bool = false
    public init(size: CGFloat, weight: Weight = .regular) {
        self.size = size; self.weight = weight; self.design = "default"
    }
    public static let largeTitle = Font(size: 34, weight: .bold)
    public static let title = Font(size: 28, weight: .regular)
    public static let title2 = Font(size: 22, weight: .regular)
    public static let title3 = Font(size: 20, weight: .regular)
    public static let headline = Font(size: 17, weight: .semibold)
    public static let body = Font(size: 17, weight: .regular)
    public static let callout = Font(size: 16, weight: .regular)
    public static let subheadline = Font(size: 15, weight: .regular)
    public static let footnote = Font(size: 13, weight: .regular)
    public static let caption = Font(size: 12, weight: .regular)
    public static let caption2 = Font(size: 11, weight: .regular)
    public func weight(_ w: Weight) -> Font { var c = self; c.weight = w; return c }
    public func bold() -> Font { return weight(.bold) }
    public func italic() -> Font { var c = self; c.isMonospaced = false; return c }
    public func monospaced() -> Font { var c = self; c.isMonospaced = true; return c }
    public func system(size: CGFloat, weight: Weight = .regular) -> Font { return Font(size: size, weight: weight) }
}

// ---- alignment / edge sets / unit point ----

public struct HorizontalAlignment: Equatable { public let raw: String; public static let leading = HorizontalAlignment(raw: "leading"); public static let center = HorizontalAlignment(raw: "center"); public static let trailing = HorizontalAlignment(raw: "trailing") }
public struct VerticalAlignment: Equatable { public let raw: String; public static let top = VerticalAlignment(raw: "top"); public static let center = VerticalAlignment(raw: "center"); public static let bottom = VerticalAlignment(raw: "bottom"); public static let firstTextBaseline = VerticalAlignment(raw: "firstTextBaseline"); public static let lastTextBaseline = VerticalAlignment(raw: "lastTextBaseline") }
public struct Alignment: Equatable {
    public let h: HorizontalAlignment
    public let v: VerticalAlignment
    public init(horizontal: HorizontalAlignment, vertical: VerticalAlignment) { self.h = horizontal; self.v = vertical }
    public static let center = Alignment(horizontal: .center, vertical: .center)
    public static let leading = Alignment(horizontal: .leading, vertical: .center)
    public static let trailing = Alignment(horizontal: .trailing, vertical: .center)
    public static let top = Alignment(horizontal: .center, vertical: .top)
    public static let bottom = Alignment(horizontal: .center, vertical: .bottom)
    public static let topLeading = Alignment(horizontal: .leading, vertical: .top)
    public static let topTrailing = Alignment(horizontal: .trailing, vertical: .top)
    public static let bottomLeading = Alignment(horizontal: .leading, vertical: .bottom)
    public static let bottomTrailing = Alignment(horizontal: .trailing, vertical: .bottom)
}
public struct Edge: OptionSet {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }
    public static let top = Edge(rawValue: 1)
    public static let leading = Edge(rawValue: 2)
    public static let bottom = Edge(rawValue: 4)
    public static let trailing = Edge(rawValue: 8)
    public static let all: Edge = [.top, .leading, .bottom, .trailing]
    public static let horizontal: Edge = [.leading, .trailing]
    public static let vertical: Edge = [.top, .bottom]
    public typealias Set = Edge
}
public struct EdgeInsets: Equatable {
    public var top: CGFloat, leading: CGFloat, bottom: CGFloat, trailing: CGFloat
    public init(top: CGFloat = 0, leading: CGFloat = 0, bottom: CGFloat = 0, trailing: CGFloat = 0) {
        self.top = top; self.leading = leading; self.bottom = bottom; self.trailing = trailing
    }
    public static let zero = EdgeInsets()
}
public struct UnitPoint: Equatable {
    public var x: CGFloat, y: CGFloat
    public init(x: CGFloat = 0, y: CGFloat = 0) { self.x = x; self.y = y }
    public static let zero = UnitPoint(x: 0, y: 0)
    public static let center = UnitPoint(x: 0.5, y: 0.5)
    public static let leading = UnitPoint(x: 0, y: 0.5)
    public static let trailing = UnitPoint(x: 1, y: 0.5)
    public static let top = UnitPoint(x: 0.5, y: 0)
    public static let bottom = UnitPoint(x: 0.5, y: 1)
    public static let topLeading = UnitPoint(x: 0, y: 0)
    public static let topTrailing = UnitPoint(x: 1, y: 0)
    public static let bottomLeading = UnitPoint(x: 0, y: 1)
    public static let bottomTrailing = UnitPoint(x: 1, y: 1)
}

// MARK: - Property wrappers

@propertyWrapper
public struct State<Value> {
    private var storage: Box<Value>
    public init(wrappedValue value: Value) { self.storage = Box(value) }
    public init(initialValue value: Value) { self.storage = Box(value) }
    public var wrappedValue: Value {
        get { return storage.value }
        nonmutating set { storage.value = newValue }
    }
    public var projectedValue: Binding<Value> {
        return Binding(get: { self.storage.value }, set: { self.storage.value = $0 })
    }
    final class Box<V> { var value: V; init(_ v: V) { value = v } }
}

public final class Binding<Value> {
    private let getter: () -> Value
    private let setter: (Value) -> Void
    public init(get: @escaping () -> Value, set: @escaping (Value) -> Void) {
        self.getter = get; self.setter = set
    }
    public var wrappedValue: Value {
        get { return getter() }
        set { setter(newValue) }
    }
    public var projectedValue: Binding<Value> { return self }
}

@propertyWrapper
public struct StateObject<ObjectType: ObservableObject> {
    private var storage: ObjectType
    public init(wrappedValue thunk: @autoclosure @escaping () -> ObjectType) {
        self.storage = thunk()
    }
    public var wrappedValue: ObjectType { return storage }
    public var projectedValue: ObservedObject<ObjectType>.Wrapper { return ObservedObject<ObjectType>.Wrapper(obj: storage) }
}

public protocol ObservableObject: AnyObject {}

@propertyWrapper
public struct ObservedObject<ObjectType: ObservableObject> {
    private let obj: ObjectType
    public init(wrappedValue: ObjectType) { self.obj = wrappedValue }
    public init(initialValue: ObjectType) { self.obj = initialValue }
    public var wrappedValue: ObjectType { return obj }
    public var projectedValue: Wrapper { return Wrapper(obj: obj) }
    public struct Wrapper {
        let obj: ObjectType
        public subscript<Value>(dynamicMember keyPath: ReferenceWritableKeyPath<ObjectType, Value>) -> Binding<Value> {
            return Binding(get: { self.obj[keyPath: keyPath] }, set: { self.obj[keyPath: keyPath] = $0 })
        }
        public subscript<Value>(dynamicMember keyPath: ReferenceWritableKeyPath<ObjectType, Value?>) -> Binding<Value?> {
            return Binding(get: { self.obj[keyPath: keyPath] }, set: { self.obj[keyPath: keyPath] = $0 })
        }
    }
}

public protocol EnvironmentKey {
    associatedtype Value
    static var defaultValue: Value { get }
}

@propertyWrapper
public struct Environment<Value> {
    private let keyPath: KeyPath<EnvironmentValues, Value>
    public init(_ keyPath: KeyPath<EnvironmentValues, Value>) { self.keyPath = keyPath }
    public var wrappedValue: Value { return EnvironmentValues.current[keyPath: keyPath] }
}

public struct EnvironmentValues {
    public static var current = EnvironmentValues()
    public var colorScheme: ColorScheme = .light
    public var locale: Locale = Locale(identifier: "en_US")
    public var calendar: Calendar = Calendar(identifier: "gregorian")
    public var horizontalSizeClass: UserInterfaceSizeClass? = .regular
    public var verticalSizeClass: UserInterfaceSizeClass? = .regular
    public var dismissAction: () -> Void = {}
    public init() {}
}
public enum ColorScheme: String { case light, dark }
public enum UserInterfaceSizeClass: String { case compact, regular }

@propertyWrapper
public struct EnvironmentObject<ObjectType: ObservableObject> {
    private let obj: ObjectType?
    public init() { self.obj = nil }
    public var wrappedValue: ObjectType {
        guard let o = obj else { fatalError("No ObservableObject of type \(ObjectType.self) found") }
        return o
    }
    public static subscript<T: ObservableObject>(
        _enclosingInstance instance: T,
        wrapped wrappedKeyPath: ReferenceWritableKeyPath<T, ObjectType>,
        storage storageKeyPath: ReferenceWritableKeyPath<T, EnvironmentObject<ObjectType>>
    ) -> ObjectType {
        return instance[keyPath: storageKeyPath].wrappedValue
    }
}

@propertyWrapper
public struct AppStorage<Value> {
    private let key: String
    private let defaultValue: Value
    public init(wrappedValue: Value, _ key: String) {
        self.key = key
        self.defaultValue = wrappedValue
    }
    public var wrappedValue: Value {
        get { return defaultValue }
        nonmutating set { _ = newValue }
    }
}

// MARK: - ViewBuilder

@resultBuilder
public struct ViewBuilder {
    public static func buildBlock() -> EmptyView { return EmptyView() }
    public static func buildBlock<Content: View>(_ content: Content) -> Content { return content }
    public static func buildBlock<C0: View, C1: View>(_ c0: C0, _ c1: C1) -> TupleView<(C0, C1)> { return TupleView((c0, c1)) }
    public static func buildBlock<C0: View, C1: View, C2: View>(_ c0: C0, _ c1: C1, _ c2: C2) -> TupleView<(C0, C1, C2)> { return TupleView((c0, c1, c2)) }
    public static func buildBlock<C0: View, C1: View, C2: View, C3: View>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3) -> TupleView<(C0, C1, C2, C3)> { return TupleView((c0, c1, c2, c3)) }
    public static func buildBlock<C0: View, C1: View, C2: View, C3: View, C4: View>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4) -> TupleView<(C0, C1, C2, C3, C4)> { return TupleView((c0, c1, c2, c3, c4)) }
    public static func buildBlock<C0: View, C1: View, C2: View, C3: View, C4: View, C5: View>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5) -> TupleView<(C0, C1, C2, C3, C4, C5)> { return TupleView((c0, c1, c2, c3, c4, c5)) }
    public static func buildBlock<C0: View, C1: View, C2: View, C3: View, C4: View, C5: View, C6: View>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6) -> TupleView<(C0, C1, C2, C3, C4, C5, C6)> { return TupleView((c0, c1, c2, c3, c4, c5, c6)) }
    public static func buildBlock<C0: View, C1: View, C2: View, C3: View, C4: View, C5: View, C6: View, C7: View>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7) -> TupleView<(C0, C1, C2, C3, C4, C5, C6, C7)> { return TupleView((c0, c1, c2, c3, c4, c5, c6, c7)) }
    public static func buildBlock<C0: View, C1: View, C2: View, C3: View, C4: View, C5: View, C6: View, C7: View, C8: View>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7, _ c8: C8) -> TupleView<(C0, C1, C2, C3, C4, C5, C6, C7, C8)> { return TupleView((c0, c1, c2, c3, c4, c5, c6, c7, c8)) }
    public static func buildBlock<C0: View, C1: View, C2: View, C3: View, C4: View, C5: View, C6: View, C7: View, C8: View, C9: View>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7, _ c8: C8, _ c9: C9) -> TupleView<(C0, C1, C2, C3, C4, C5, C6, C7, C8, C9)> { return TupleView((c0, c1, c2, c3, c4, c5, c6, c7, c8, c9)) }
    public static func buildEither<TrueContent: View, FalseContent: View>(first: TrueContent) -> _ConditionalContent<TrueContent, FalseContent> {
        return _ConditionalContent(storage: .trueContent(first))
    }
    public static func buildEither<TrueContent: View, FalseContent: View>(second: FalseContent) -> _ConditionalContent<TrueContent, FalseContent> {
        return _ConditionalContent(storage: .falseContent(second))
    }
    public static func buildIf<Content: View>(_ content: Content?) -> Content? { return content }
    public static func buildOptional<Content: View>(_ content: Content?) -> Content? { return content }
    public static func buildLimitedAvailability<Content: View>(_ content: Content) -> Content { return content }
}

public struct TupleView<T>: View, _SwiftUIViewNode {
    public let value: T
    public init(_ value: T) { self.value = value }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let node = _VNode(kind: "Group")
        _expandTuple(value, into: node)
        return node
    }
}

private func _expandTuple<T>(_ t: T, into node: _VNode) {
    let mirror = Mirror(reflecting: t)
    for child in mirror.children {
        _appendAny(child.value, to: node)
    }
}

private func _appendAny(_ v: Any, to node: _VNode) {
    if let n = v as? _SwiftUIViewNode { node.add(n._makeNode()); return }
    if let opt = v as? OptionalProtocol {
        if let inner = opt.unwrapped { _appendAny(inner, to: node) }
    }
}

private protocol OptionalProtocol { var unwrapped: Any? { get } }
extension Optional: OptionalProtocol {
    var unwrapped: Any? {
        switch self {
        case .some(let v): return v
        case .none: return nil
        }
    }
}

private protocol _AnyRenderable { func _renderNode() -> _VNode }

public struct _ConditionalContent<TrueContent: View, FalseContent: View>: View, _SwiftUIViewNode {
    enum Storage { case trueContent(TrueContent); case falseContent(FalseContent) }
    let storage: Storage
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let node = _VNode(kind: "Group")
        switch storage {
        case .trueContent(let v): node.add(_renderAny(v))
        case .falseContent(let v): node.add(_renderAny(v))
        }
        return node
    }
}

// MARK: - Primitive views (all leaf nodes)

public struct Text: View, _SwiftUIViewNode {
    public var content: String
    public init(_ s: String) { self.content = s }
    public init(verbatim s: String) { self.content = s }
    public init<F: BinaryFloatingPoint>(_ v: F) { self.content = "\(v)" }
    public init(_ v: Int) { self.content = "\(v)" }
    public init<S: LosslessStringConvertible>(_ v: S) { self.content = String(v) }
    public static func + (a: Text, b: Text) -> Text { return Text(a.content + b.content) }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { return _VNode(kind: "Text", props: ["text": content]) }
}

public struct Image: View, _SwiftUIViewNode {
    public var name: String
    public var symbol: Bool
    public var sizing: Int = 0
    public init(_ name: String) { self.name = name; self.symbol = false }
    public init(systemName: String) { self.name = systemName; self.symbol = true }
    public init(decorative name: String) { self.name = name; self.symbol = false }
    public func resizable(capInsets: EdgeInsets = EdgeInsets(), resizingMode: Int = 0) -> Image { return self }
    public func aspectRatio(_ r: CGFloat? = nil, contentMode: Int = 0) -> Image { return self }
    public func scaledToFit() -> Image { return self }
    public func scaledToFill() -> Image { return self }
    public func foregroundColor(_ c: Color?) -> Image { return self }
    public func font(_ f: Font?) -> Image { return self }
    public func imageScale(_ s: Int) -> Image { return self }
    public enum ResizingMode { case tile, stretch }
    public enum TemplateRenderingMode { case template, original }
    public func renderingMode(_ m: TemplateRenderingMode) -> Image { return self }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { return _VNode(kind: symbol ? "Image.symbol" : "Image", props: ["name": name]) }
}

public enum ContentMode { case fit, fill }

public struct ColorView: View, _SwiftUIViewNode {
    public var color: Color
    public init(_ c: Color) { self.color = c }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Color", props: ["hex": color.hexString])
        n.colors = [color.cgColor]
        return n
    }
}

extension Color: View {
    public var body: Never { fatalError() }
}
extension Color: _SwiftUIViewNode {
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Color", props: ["hex": hexString])
        n.colors = [cgColor]
        return n
    }
}

public struct Rectangle: View, _SwiftUIViewNode {
    public init() {}
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { return _VNode(kind: "Rectangle") }
}

public struct RoundedRectangle: View, _SwiftUIViewNode {
    public var cornerRadius: CGFloat
    public var style: Int
    public init(cornerRadius: CGFloat, style: Int = 0) { self.cornerRadius = cornerRadius; self.style = style }
    public init(cornerSize: CGSize, style: Int = 0) { self.cornerRadius = cornerSize.width; self.style = style }
    public init(cornerRadii: Int = 0) { self.cornerRadius = 8; self.style = 0 }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { return _VNode(kind: "RoundedRectangle", props: ["radius": "\(cornerRadius)"]) }
}

public struct Circle: View, _SwiftUIViewNode {
    public init() {}
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { return _VNode(kind: "Circle") }
}

public struct Ellipse: View, _SwiftUIViewNode {
    public init() {}
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { return _VNode(kind: "Ellipse") }
}

public struct Capsule: View, _SwiftUIViewNode {
    public init(style: Int = 0) {}
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { return _VNode(kind: "Capsule") }
}

public struct Spacer: View, _SwiftUIViewNode {
    public var minLength: CGFloat?
    public init(minLength: CGFloat? = nil) { self.minLength = minLength }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { return _VNode(kind: "Spacer", props: ["min": "\(minLength ?? 8)"]) }
}

public struct Divider: View, _SwiftUIViewNode {
    public init() {}
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { return _VNode(kind: "Divider") }
}

public struct LinearGradient: View, _SwiftUIViewNode {
    public var colors: [Color]
    public var startPoint: UnitPoint
    public var endPoint: UnitPoint
    public init(colors: [Color], startPoint: UnitPoint = .top, endPoint: UnitPoint = .bottom) {
        self.colors = colors; self.startPoint = startPoint; self.endPoint = endPoint
    }
    public init(gradient: Gradient, startPoint: UnitPoint, endPoint: UnitPoint) {
        self.colors = gradient.colors; self.startPoint = startPoint; self.endPoint = endPoint
    }
    public init(stops: [Gradient.Stop], startPoint: UnitPoint, endPoint: UnitPoint) {
        self.colors = stops.map { $0.color }; self.startPoint = startPoint; self.endPoint = endPoint
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "LinearGradient", props: ["colors": colors.map { $0.hexString }.joined(separator: ",")])
        n.colors = colors.map { $0.cgColor }
        return n
    }
}

public struct Gradient: Equatable {
    public var colors: [Color]
    public init(colors: [Color]) { self.colors = colors }
    public init(stops: [Stop]) { self.colors = stops.map { $0.color } }
    public struct Stop: Equatable {
        public var color: Color
        public var location: CGFloat
        public init(color: Color, location: CGFloat) { self.color = color; self.location = location }
    }
}

public enum Axis { case horizontal, vertical }
public enum Axis2 { case horizontal, vertical }

// MARK: - Stacks and layout containers

public struct VStack<Content: View>: View, _SwiftUIViewNode {
    public var alignment: HorizontalAlignment
    public var spacing: CGFloat?
    public var content: Content
    public init(alignment: HorizontalAlignment = .center, spacing: CGFloat? = nil, @ViewBuilder content: () -> Content) {
        self.alignment = alignment; self.spacing = spacing; self.content = content()
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "VStack", props: ["alignment": alignment.raw, "spacing": "\(spacing ?? 8)"])
        n.add(_renderAny(content))
        return n
    }
}

public struct HStack<Content: View>: View, _SwiftUIViewNode {
    public var alignment: VerticalAlignment
    public var spacing: CGFloat?
    public var content: Content
    public init(alignment: VerticalAlignment = .center, spacing: CGFloat? = nil, @ViewBuilder content: () -> Content) {
        self.alignment = alignment; self.spacing = spacing; self.content = content()
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "HStack", props: ["alignment": alignment.raw, "spacing": "\(spacing ?? 8)"])
        n.add(_renderAny(content))
        return n
    }
}

public struct ZStack<Content: View>: View, _SwiftUIViewNode {
    public var alignment: Alignment
    public var content: Content
    public init(alignment: Alignment = .center, @ViewBuilder content: () -> Content) {
        self.alignment = alignment; self.content = content()
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "ZStack", props: ["alignment": "\(alignment.h.raw)/\(alignment.v.raw)"])
        n.add(_renderAny(content))
        return n
    }
}

public struct LazyVStack<Content: View>: View, _SwiftUIViewNode {
    public var alignment: HorizontalAlignment
    public var spacing: CGFloat?
    public var content: Content
    public init(alignment: HorizontalAlignment = .center, spacing: CGFloat? = nil, @ViewBuilder content: () -> Content) {
        self.alignment = alignment; self.spacing = spacing; self.content = content()
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "VStack", props: ["alignment": alignment.raw, "spacing": "\(spacing ?? 8)", "lazy": "1"])
        n.add(_renderAny(content)); return n
    }
}

public struct LazyHStack<Content: View>: View, _SwiftUIViewNode {
    public var alignment: VerticalAlignment
    public var spacing: CGFloat?
    public var content: Content
    public init(alignment: VerticalAlignment = .center, spacing: CGFloat? = nil, @ViewBuilder content: () -> Content) {
        self.alignment = alignment; self.spacing = spacing; self.content = content()
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "HStack", props: ["alignment": alignment.raw, "spacing": "\(spacing ?? 8)", "lazy": "1"])
        n.add(_renderAny(content)); return n
    }
}

public struct ScrollView<Content: View>: View, _SwiftUIViewNode {
    public var axes: Int
    public var showsIndicators: Bool
    public var content: Content
    public init(_ axes: Int = 1, showsIndicators: Bool = true, @ViewBuilder content: () -> Content) {
        self.axes = axes; self.showsIndicators = showsIndicators; self.content = content()
    }
    public init(_ axes: Axis.Set = .vertical, showsIndicators: Bool = true, @ViewBuilder content: () -> Content) {
        self.axes = axes.contains(.horizontal) ? 0 : 1
        self.showsIndicators = showsIndicators; self.content = content()
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "ScrollView", props: ["axes": "\(axes)", "indicators": showsIndicators ? "1" : "0"])
        n.add(_renderAny(content)); return n
    }
}
extension Axis {
    public struct Set: OptionSet {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
        public static let horizontal = Set(rawValue: 1)
        public static let vertical = Set(rawValue: 2)
        public static let all: Set = [.horizontal, .vertical]
    }
}

public struct List<Content: View>: View, _SwiftUIViewNode {
    public var content: Content
    public var style: Int = 0
    public init(@ViewBuilder content: () -> Content) { self.content = content() }
    public init(data: [String], @ViewBuilder content: (String) -> Content) { self.content = content("") }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "List")
        n.add(_renderAny(content)); return n
    }
    public func listStyle(_ s: Int) -> List { var c = self; c.style = s; return c }
}

public struct ForEach<Data: RandomAccessCollection, ID: Hashable, Content: View>: View, _SwiftUIViewNode {
    public var data: Data
    public var content: (Data.Element) -> Content
    public init(_ data: Data, @ViewBuilder content: @escaping (Data.Element) -> Content) {
        self.data = data; self.content = content
    }
    public init(_ data: Data, id: KeyPath<Data.Element, ID>, @ViewBuilder content: @escaping (Data.Element) -> Content) {
        self.data = data; self.content = content
    }
    public init(_ data: Range<Int>, @ViewBuilder content: @escaping (Int) -> Content) where Data == Range<Int>, ID == Int {
        self.data = data; self.content = content
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "ForEach")
        for item in data { n.add(_renderAny(content(item))) }
        return n
    }
}

public struct Group<Content: View>: View, _SwiftUIViewNode {
    public var content: Content
    public init(@ViewBuilder content: () -> Content) { self.content = content() }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Group")
        n.add(_renderAny(content)); return n
    }
}

// MARK: - Controls

public struct Button<Label: View>: View, _SwiftUIViewNode {
    public var action: () -> Void
    public var label: Label
    public var role: String?
    public init(role: String? = nil, action: @escaping () -> Void, @ViewBuilder label: () -> Label) {
        self.action = action; self.label = label(); self.role = role
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Button", props: ["role": role ?? ""])
        n.action = action
        n.add(_renderAny(label))
        return n
    }
}
extension Button where Label == Text {
    public init(_ titleKey: String, action: @escaping () -> Void) {
        self.init(action: action, label: { Text(titleKey) })
    }
    public init(role: String? = nil, _ titleKey: String, action: @escaping () -> Void) {
        self.init(role: role, action: action, label: { Text(titleKey) })
    }
}
extension Button where Label == Image {
    public init(action: @escaping () -> Void, @ViewBuilder label: () -> Image) {
        self.action = action; self.label = label()
    }
}

public struct Toggle<Label: View>: View, _SwiftUIViewNode {
    private var binding: Binding<Bool>
    public var label: Label
    public init(isOn: Binding<Bool>, @ViewBuilder label: () -> Label) {
        self.binding = isOn; self.label = label()
    }
    public init(_ title: String, isOn: Binding<Bool>) {
        self.binding = isOn; self.label = Text(title) as! Label
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Toggle", props: ["isOn": binding.wrappedValue ? "1" : "0"])
        n.add(_renderAny(label)); return n
    }
}
extension Toggle where Label == Text {
    public init(isOn: Binding<Bool>, label: () -> Text) { self.binding = isOn; self.label = label() }
}

public struct Slider: View, _SwiftUIViewNode {
    private var value: Binding<Double>
    public var bounds: ClosedRange<Double>
    public var step: Double?
    public init(value: Binding<Double>, in bounds: ClosedRange<Double> = 0...1, step: Double? = nil) {
        self.value = value; self.bounds = bounds; self.step = step
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { return _VNode(kind: "Slider", props: ["value": "\(value.wrappedValue)", "min": "\(bounds.lowerBound)", "max": "\(bounds.upperBound)"]) }
}

public struct Stepper<Label: View>: View, _SwiftUIViewNode {
    private var value: Binding<Int>
    public var label: Label
    public init(value: Binding<Int>, @ViewBuilder label: () -> Label) { self.value = value; self.label = label() }
    public init(_ title: String, value: Binding<Int>) { self.value = value; self.label = Text(title) as! Label }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Stepper", props: ["value": "\(value.wrappedValue)"])
        n.add(_renderAny(label)); return n
    }
}
extension Stepper where Label == Text {
    public init(value: Binding<Int>, in bounds: ClosedRange<Int>, label: () -> Text) { self.value = value; self.label = label() }
}

public struct TextField: View, _SwiftUIViewNode {
    private var text: Binding<String>
    public var title: String
    public init(_ titleKey: String, text: Binding<String>) { self.title = titleKey; self.text = text }
    public init(_ titleKey: String, text: Binding<String>, onCommit: @escaping () -> Void) { self.title = titleKey; self.text = text }
    public init(_ titleKey: String, value: Binding<String>, format: Int) { self.title = titleKey; self.text = value }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { return _VNode(kind: "TextField", props: ["title": title, "text": text.wrappedValue]) }
}

public struct SecureField: View, _SwiftUIViewNode {
    private var text: Binding<String>
    public var title: String
    public init(_ titleKey: String, text: Binding<String>) { self.title = titleKey; self.text = text }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { return _VNode(kind: "SecureField", props: ["title": title, "text": text.wrappedValue]) }
}

public struct ProgressView: View, _SwiftUIViewNode {
    public var label: String
    public var value: Double?
    public init() { self.label = ""; self.value = nil }
    public init(_ label: String) { self.label = label; self.value = nil }
    public init(value: Double?, total: Double = 1.0) { self.label = ""; self.value = value }
    public init(_ label: String, value: Double?, total: Double = 1.0) { self.label = label; self.value = value }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "ProgressView", props: ["label": label, "value": value.map { "\($0)" } ?? ""])
        return n
    }
}

public struct Picker<Label: View, SelectionValue: Hashable, Content: View>: View, _SwiftUIViewNode {
    private var selection: Binding<SelectionValue>
    public var label: Label
    public var content: Content
    public init(selection: Binding<SelectionValue>, @ViewBuilder label: () -> Label, @ViewBuilder content: () -> Content) {
        self.selection = selection; self.label = label(); self.content = content()
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Picker", props: ["selection": "\(selection.wrappedValue)"])
        n.add(_renderAny(label)); n.add(_renderAny(content)); return n
    }
}
extension Picker where Label == Text {
    public init(_ title: String, selection: Binding<SelectionValue>, @ViewBuilder content: () -> Content) {
        self.selection = selection; self.label = Text(title); self.content = content()
    }
}

public struct NavigationStack<Content: View>: View, _SwiftUIViewNode {
    public var content: Content
    public var path: Binding<[String]>?
    public init(@ViewBuilder content: () -> Content) { self.content = content(); self.path = nil }
    public init(path: Binding<[String]>, @ViewBuilder content: () -> Content) { self.content = content(); self.path = path }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "NavigationStack")
        n.add(_renderAny(content)); return n
    }
}

public struct NavigationLink<Label: View, Destination: View>: View, _SwiftUIViewNode {
    public var destination: Destination
    public var label: Label
    public init(@ViewBuilder destination: () -> Destination, @ViewBuilder label: () -> Label) {
        self.destination = destination(); self.label = label()
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "NavigationLink")
        n.add(_renderAny(label)); n.add(_renderAny(destination)); return n
    }
}
extension NavigationLink where Label == Text {
    public init(_ title: String, @ViewBuilder destination: () -> Destination) {
        self.destination = destination(); self.label = Text(title)
    }
}

public struct TabView<Content: View>: View, _SwiftUIViewNode {
    public var content: Content
    public var selection: Binding<Int>?
    public init(@ViewBuilder content: () -> Content) { self.content = content(); self.selection = nil }
    public init(selection: Binding<Int>, @ViewBuilder content: () -> Content) { self.content = content(); self.selection = selection }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { let n = _VNode(kind: "TabView"); n.add(_renderAny(content)); return n }
}

public struct Section<Content: View, Header: View>: View, _SwiftUIViewNode {
    public var content: Content
    public var header: Header
    public init(@ViewBuilder content: () -> Content, @ViewBuilder header: () -> Header) {
        self.content = content(); self.header = header()
    }
    public init(_ title: String, @ViewBuilder content: () -> Content) {
        self.content = content(); self.header = Text(title) as! Header
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Section")
        n.add(_renderAny(header)); n.add(_renderAny(content)); return n
    }
}
extension Section where Header == EmptyView {
    public init(@ViewBuilder content: () -> Content) { self.content = content(); self.header = EmptyView() as! Header }
}

public struct GeometryReader<Content: View>: View, _SwiftUIViewNode {
    public var content: (GeometryProxy) -> Content
    public init(@ViewBuilder content: @escaping (GeometryProxy) -> Content) { self.content = content }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "GeometryReader")
        n.add(_renderAny(content(GeometryProxy(size: CGSize(width: 390, height: 844)))))
        return n
    }
}

public struct GeometryProxy {
    public var size: CGSize
    public init(size: CGSize) { self.size = size }
    public func frame(in space: Int = 0) -> CGRect { return CGRect(origin: .zero, size: size) }
}

public struct NavigationView<Content: View>: View, _SwiftUIViewNode {
    public var content: Content
    public init(@ViewBuilder content: () -> Content) { self.content = content() }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { let n = _VNode(kind: "NavigationView"); n.add(_renderAny(content)); return n }
}

// MARK: - Modifiers

public struct _ModifiedView<Content: View>: View, _SwiftUIViewNode {
    let content: Content
    let mods: [(String, String)]
    init(_ content: Content, _ mods: [(String, String)]) { self.content = content; self.mods = mods }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        var node = _renderAny(content)
        for (k, v) in mods { node.props[k] = v }
        return node
    }
}

// Layout / appearance modifiers
extension View {
    public func frame(width: CGFloat? = nil, height: CGFloat? = nil, alignment: Alignment = .center) -> some View {
        return _ModifiedView(self, [("frame", "\(width.map { "\($0)" } ?? "nil"),\(height.map { "\($0)" } ?? "nil")"),
                                    ("frame.align", "\(alignment.h.raw)/\(alignment.v.raw)")])
    }
    public func frame(minWidth: CGFloat? = nil, idealWidth: CGFloat? = nil, maxWidth: CGFloat? = nil,
                      minHeight: CGFloat? = nil, idealHeight: CGFloat? = nil, maxHeight: CGFloat? = nil,
                      alignment: Alignment = .center) -> some View {
        return _ModifiedView(self, [("frame.minmax", "\(minWidth ?? 0),\(maxWidth ?? 0),\(minHeight ?? 0),\(maxHeight ?? 0)")])
    }
    public func frame(width: CGFloat? = nil, height: CGFloat? = nil) -> some View {
        return _ModifiedView(self, [("frame", "\(width.map { "\($0)" } ?? "nil"),\(height.map { "\($0)" } ?? "nil")")])
    }
    public func frame(minWidth: CGFloat? = nil, maxWidth: CGFloat? = nil) -> some View {
        return _ModifiedView(self, [("frame.width", "\(minWidth ?? 0),\(maxWidth ?? 0)")])
    }
    public func frame(minHeight: CGFloat? = nil, maxHeight: CGFloat? = nil) -> some View {
        return _ModifiedView(self, [("frame.height", "\(minHeight ?? 0),\(maxHeight ?? 0)")])
    }
    public func padding(_ edges: Edge.Set = .all, _ length: CGFloat? = nil) -> some View {
        let l = length ?? 8
        return _ModifiedView(self, [("padding", "\(edges.rawValue),\(l)")])
    }
    public func padding(_ length: CGFloat) -> some View {
        return _ModifiedView(self, [("padding", "\(Edge.Set.all.rawValue),\(length)")])
    }
    public func padding(_ insets: EdgeInsets) -> some View {
        return _ModifiedView(self, [("padding.insets", "\(insets.top),\(insets.leading),\(insets.bottom),\(insets.trailing)")])
    }
    public func foregroundColor(_ color: Color?) -> some View {
        return _ModifiedView(self, [("foreground", color?.hexString ?? "nil")])
    }
    public func foregroundStyle(_ color: Color) -> some View {
        return _ModifiedView(self, [("foreground", color.hexString)])
    }
    public func background(_ color: Color) -> some View {
        return _ModifiedView(self, [("background", color.hexString)])
    }
    public func background<Background: View>(@ViewBuilder _ background: () -> Background) -> some View {
        let n = _renderAny(background())
        return _ModifiedView(self, [("background.view", n.props["hex"] ?? n.kind)])
    }
    public func background(_ style: Color, in shape: Int = 0) -> some View {
        return _ModifiedView(self, [("background", style.hexString)])
    }
    public func font(_ font: Font?) -> some View {
        let f = font ?? .body
        return _ModifiedView(self, [("font.size", "\(f.size)"), ("font.weight", f.weight.rawValue), ("font.mono", f.isMonospaced ? "1" : "0")])
    }
    public func fontWeight(_ w: Font.Weight?) -> some View {
        return _ModifiedView(self, [("font.weight", (w ?? .regular).rawValue)])
    }
    public func bold(_ on: Bool = true) -> some View { return _ModifiedView(self, [("font.weight", on ? "bold" : "regular")]) }
    public func italic() -> some View { return _ModifiedView(self, [("italic", "1")]) }
    public func underline(_ on: Bool = true, color: Color? = nil) -> some View { return _ModifiedView(self, [("underline", on ? "1" : "0")]) }
    public func cornerRadius(_ r: CGFloat, antialiased: Bool = true) -> some View {
        return _ModifiedView(self, [("cornerRadius", "\(r)")])
    }
    public func border<S: View>(_ content: S, width: CGFloat = 1) -> some View {
        return _ModifiedView(self, [("border", "\(width)")])
    }
    public func border(_ color: Color, width: CGFloat = 1) -> some View {
        return _ModifiedView(self, [("border", "\(width)"), ("border.color", color.hexString)])
    }
    public func overlay<S: View>(_ content: S, alignment: Alignment = .center) -> some View {
        let n = _renderAny(content)
        return _ModifiedView(self, [("overlay", n.kind)])
    }
    public func opacity(_ value: Double) -> some View {
        return _ModifiedView(self, [("opacity", "\(value)")])
    }
    public func hidden() -> some View { return _ModifiedView(self, [("hidden", "1")]) }
    public func offset(x: CGFloat = 0, y: CGFloat = 0) -> some View {
        return _ModifiedView(self, [("offset", "\(x),\(y)")])
    }
    public func offset(_ p: CGPoint) -> some View {
        return _ModifiedView(self, [("offset", "\(p.x),\(p.y)")])
    }
    public func position(x: CGFloat, y: CGFloat) -> some View {
        return _ModifiedView(self, [("position", "\(x),\(y)")])
    }
    public func position(_ p: CGPoint) -> some View {
        return _ModifiedView(self, [("position", "\(p.x),\(p.y)")])
    }
    public func shadow(color: Color = Color(red: 0, green: 0, blue: 0, opacity: 0.33), radius: CGFloat, x: CGFloat = 0, y: CGFloat = 0) -> some View {
        return _ModifiedView(self, [("shadow", "\(radius),\(x),\(y)"), ("shadow.color", color.hexString)])
    }
    public func shadow(radius: CGFloat) -> some View {
        return _ModifiedView(self, [("shadow", "\(radius),0,0")])
    }
    public func clipShape<T>(_ shape: T) -> some View { return _ModifiedView(self, [("clip", "\(T.self)")]) }
    public func clipped(antialiased: Bool = false) -> some View { return _ModifiedView(self, [("clipped", "1")]) }
    public func scaledToFit() -> some View { return _ModifiedView(self, [("scaledToFit", "1")]) }
    public func scaledToFill() -> some View { return _ModifiedView(self, [("scaledToFill", "1")]) }
    public func aspectRatio(_ r: CGFloat? = nil, contentMode: ContentMode = .fit) -> some View {
        return _ModifiedView(self, [("aspectRatio", r.map { "\($0),\(contentMode == .fit ? "fit" : "fill")" } ?? (contentMode == .fit ? "fit" : "fill"))])
    }
    public func fixedSize() -> some View { return _ModifiedView(self, [("fixedSize", "1")]) }
    public func fixedSize(horizontal: Bool, vertical: Bool) -> some View {
        return _ModifiedView(self, [("fixedSize", "\(horizontal ? 1 : 0),\(vertical ? 1 : 0)")])
    }
    public func layoutPriority(_ p: Double) -> some View { return _ModifiedView(self, [("layoutPriority", "\(p)")]) }
    public func lineLimit(_ n: Int?) -> some View { return _ModifiedView(self, [("lineLimit", "\(n ?? 0)")]) }
    public func multilineTextAlignment(_ a: Int) -> some View { return _ModifiedView(self, [("textAlign", "\(a)")]) }
    public func disabled(_ d: Bool) -> some View { return _ModifiedView(self, [("disabled", d ? "1" : "0")]) }
    public func accentColor(_ c: Color?) -> some View { return _ModifiedView(self, [("accent", c?.hexString ?? "nil")]) }
    public func tint(_ c: Color?) -> some View { return _ModifiedView(self, [("accent", c?.hexString ?? "nil")]) }
    public func environment<V>(_ keyPath: WritableKeyPath<EnvironmentValues, V>, _ value: V) -> some View { return self }
    public func environmentObject<T: ObservableObject>(_ object: T) -> some View { return self }
    public func onTapGesture(count: Int = 1, perform action: @escaping () -> Void) -> some View {
        return _ModifiedView(self, [("onTap", "\(count)"), ("onTap.action", "1")])
    }
    public func onAppear(perform action: (() -> Void)? = nil) -> some View {
        action?()
        return _ModifiedView(self, [("onAppear", "1")])
    }
    public func onDisappear(perform action: (() -> Void)? = nil) -> some View {
        return _ModifiedView(self, [("onDisappear", "1")])
    }
    public func help(_ text: String) -> some View { return _ModifiedView(self, [("help", text)]) }
    public func navigationTitle(_ title: String) -> some View { return _ModifiedView(self, [("navTitle", title)]) }
    public func navigationBarTitle(_ title: String, displayMode: Int = 0) -> some View { return _ModifiedView(self, [("navTitle", title)]) }
    public func toolbar(_ content: Any) -> some View { return self }
    public func toolbar<Content: View>(@ViewBuilder content: () -> Content) -> some View { return self }
    public func listRowInsets(_ insets: EdgeInsets?) -> some View { return _ModifiedView(self, [("rowInsets", "1")]) }
    public func listRowSeparator(_ visible: Bool) -> some View { return _ModifiedView(self, [("rowSeparator", visible ? "1" : "0")]) }
    public func textFieldStyle(_ style: Int) -> some View { return _ModifiedView(self, [("textFieldStyle", "\(style)")]) }
    public func toggleStyle(_ style: Int) -> some View { return _ModifiedView(self, [("toggleStyle", "\(style)")]) }
    public func buttonStyle(_ style: Int) -> some View { return _ModifiedView(self, [("buttonStyle", "\(style)")]) }
    public func pickerStyle(_ style: Int) -> some View { return _ModifiedView(self, [("pickerStyle", "\(style)")]) }
    public func keyboardType(_ t: Int) -> some View { return _ModifiedView(self, [("keyboard", "\(t)")]) }
    public func autocorrectionDisabled(_ d: Bool = true) -> some View { return self }
    public func textInputAutocapitalization(_ s: Int) -> some View { return self }
    public func safeAreaInset(edge: Edge, @ViewBuilder content: () -> some View) -> some View { return self }
    public func ignoresSafeArea(_ regions: Int = 0, edges: Edge = .all) -> some View { return self }
    public func clippedShape<T>(_ shape: T) -> some View { return _ModifiedView(self, [("clip", "\(T.self)")]) }
    public func mask<S: View>(_ shape: S) -> some View { return _ModifiedView(self, [("mask", _renderAny(shape).kind)]) }
    public func zIndex(_ v: Double) -> some View { return _ModifiedView(self, [("zIndex", "\(v)")]) }
    public func id<ID: Hashable>(_ id: ID) -> some View { return _ModifiedView(self, [("id", "\(id)")]) }
    public func tag<V: Hashable>(_ tag: V) -> some View { return _ModifiedView(self, [("tag", "\(tag)")]) }
    public func contextMenu<M: View>(@ViewBuilder menuItems: () -> M) -> some View { return self }
    public func refreshable(action: @escaping () async -> Void) -> some View { return self }
    public func task(priority: Int = 0, _ action: @escaping () async -> Void) -> some View { return self }
    public func tabItem<L: View>(@ViewBuilder _ label: () -> L) -> some View { return self }
    public func sheet<Content: View>(isPresented: Binding<Bool>, @ViewBuilder content: @escaping () -> Content) -> some View { return self }
}

// MARK: - App / Scene / WindowGroup

public protocol Scene {
    var _sceneNode: _SceneNode { get }
}

public final class _SceneNode {
    public var kind: String
    public var title: String
    public var width: CGFloat
    public var height: CGFloat
    public var root: _VNode?
    public var children: [_SceneNode] = []
    public init(kind: String) { self.kind = kind; self.title = ""; self.width = 800; self.height = 600 }
}

public struct WindowGroup<Content: View>: Scene {
    public var content: () -> Content
    public var title: String
    public init(_ titleKey: String = "", @ViewBuilder content: @escaping () -> Content) {
        self.title = titleKey; self.content = content
    }
    public init(@ViewBuilder content: @escaping () -> Content) { self.title = ""; self.content = content }
    public var _sceneNode: _SceneNode {
        let n = _SceneNode(kind: "WindowGroup")
        n.title = title
        n.root = _renderAny(content())
        return n
    }
}

public struct Settings<Content: View>: Scene {
    public var content: () -> Content
    public init(@ViewBuilder content: @escaping () -> Content) { self.content = content }
    public var _sceneNode: _SceneNode {
        let n = _SceneNode(kind: "Settings")
        n.root = _renderAny(content())
        return n
    }
}

public protocol App {
    associatedtype Body: Scene
    init()
    @SceneBuilder var body: Self.Body { get }
}

@resultBuilder
public struct SceneBuilder {
    public static func buildBlock<Content: Scene>(_ content: Content) -> Content { return content }
    public static func buildBlock<S0: Scene, S1: Scene>(_ s0: S0, _ s1: S1) -> _TupleScene<(S0, S1)> { return _TupleScene((s0, s1)) }
    public static func buildBlock<S0: Scene, S1: Scene, S2: Scene>(_ s0: S0, _ s1: S1, _ s2: S2) -> _TupleScene<(S0, S1, S2)> { return _TupleScene((s0, s1, s2)) }
    public static func buildEither<T: Scene, F: Scene>(first: T) -> _ConditionalScene<T, F> { return _ConditionalScene(storage: .first(first)) }
    public static func buildEither<T: Scene, F: Scene>(second: F) -> _ConditionalScene<T, F> { return _ConditionalScene(storage: .second(second)) }
    public static func buildOptional<S: Scene>(_ s: S?) -> _OptionalScene<S> { return _OptionalScene(s) }
}

public struct _TupleScene<T>: Scene {
    let value: T
    public init(_ value: T) { self.value = value }
    public var _sceneNode: _SceneNode {
        let n = _SceneNode(kind: "Tuple")
        for c in Mirror(reflecting: value).children {
            if let s = c.value as? Scene { n.children.append(s._sceneNode) }
        }
        return n
    }
}

public struct _ConditionalScene<T: Scene, F: Scene>: Scene {
    enum Storage { case first(T); case second(F) }
    let storage: Storage
    public var _sceneNode: _SceneNode {
        switch storage {
        case .first(let s): return s._sceneNode
        case .second(let s): return s._sceneNode
        }
    }
}

public struct _OptionalScene<S: Scene>: Scene {
    let value: S?
    public init(_ v: S?) { self.value = v }
    public var _sceneNode: _SceneNode {
        if let v = value { return v._sceneNode }
        return _SceneNode(kind: "Empty")
    }
}

// MARK: - Headless renderer: virtual tree -> AppKit views + CGContext

public struct _RenderStats {
    public var nodeCount = 0
    public var drawingOps = 0
    public var texts: [String] = []
    public var buttons: [String] = []
    public var frames: [String] = []
}

public final class _SwiftUIRenderer {
    public var width: CGFloat
    public var height: CGFloat
    public var stats = _RenderStats()

    public init(width: CGFloat = 800, height: CGFloat = 600) {
        self.width = width; self.height = height
    }

    /// Render a root view into a bitmap CGContext.
    public func render<V: View>(_ view: V) -> CGContext {
        let node = _renderAny(view)
        let ctx = CGContext(width: Int(width), height: Int(height))
        var y: CGFloat = 0
        _layout(node, ctx: ctx, x: 0, y: &y, available: width)
        stats.drawingOps = ctx.ops.count
        return ctx
    }

    /// Render a scene node (from an App body) into an NSWindow snapshot.
    public func renderScene(_ scene: _SceneNode) -> NSWindow {
        let root = _renderRootScene(scene)
        let w = NSWindow(contentRect: CGRect(x: 0, y: 0, width: width, height: height), styleMask: 0, backing: 0, defer: false)
        w.title = root.title
        if let n = root.root {
            let ctx = CGContext(width: Int(width), height: Int(height))
            var y: CGFloat = 0
            _layout(n, ctx: ctx, x: 0, y: &y, available: width)
            stats.drawingOps = ctx.ops.count
            // Also build an AppKit NSView tree mirroring the layout.
            w.contentView = _buildAppKitView(n, x: 0, y: 0, width: width, height: height)
        }
        return w
    }

    private func _renderRootScene(_ s: _SceneNode) -> _SceneNode {
        if s.kind == "Tuple" || s.kind == "Empty" {
            for c in s.children { let r = _renderRootScene(c); if r.root != nil { return r } }
        }
        return s
    }

    private func _buildAppKitView(_ n: _VNode, x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat) -> NSView {
        let v = NSView(frame: CGRect(x: x, y: y, width: width, height: height))
        if let hex = n.props["background"] {
            v.backgroundColor = NSColor(cg: _cgColor(hex))
        }
        for c in _flatten(n.children) {
            let cv = _buildAppKitView(c, x: 0, y: 0, width: width, height: height)
            if let hex = c.props["background"] { cv.backgroundColor = NSColor(cg: _cgColor(hex)) }
            v.addSubview(cv)
        }
        return v
    }

    private func _cgColor(_ hex: String) -> CGColor {
        if hex == "nil" || hex.count < 6 { return CGColor(red: 0, green: 0, blue: 0, alpha: 1) }
        let chars = Array(hex)
        func comp(_ i: Int) -> CGFloat {
            let s = String(chars[i..<i + 2])
            return CGFloat(Int(s, radix: 16) ?? 0) / 255.0
        }
        return CGColor(red: comp(0), green: comp(2), blue: comp(4), alpha: 1)
    }

    private func _layout(_ n: _VNode, ctx: CGContext, x: CGFloat, y: inout CGFloat, available: CGFloat) {
        stats.nodeCount += 1
        let indent: CGFloat = 0
        switch n.kind {
        case "Empty", "Spacer", "Divider":
            if n.kind == "Spacer" { y += CGFloat(Double(n.props["min"] ?? "8") ?? 8) }
            return
        case "Text":
            let t = n.props["text"] ?? ""
            let size = CGFloat(Double(n.props["font.size"] ?? "17") ?? 17)
            stats.texts.append(t)
            let w = max(20, CGFloat(t.count) * size * 0.55)
            let h = size * 1.3
            let fg = n.props["foreground"] ?? "000000"
            ctx.setFillColor(_cgColor(fg))
            ctx.fill(CGRect(x: x + indent, y: y, width: w, height: h))
            n.frames.append(CGRect(x: x, y: y, width: w, height: h))
            y += h + CGFloat(Double(n.props["font.size"] ?? "17") ?? 17) * 0.2
            return
        case "Image", "Image.symbol":
            let name = n.props["name"] ?? ""
            let w: CGFloat = 40, h: CGFloat = 40
            n.frames.append(CGRect(x: x, y: y, width: w, height: h))
            ctx.setFillColor(_cgColor(n.props["foreground"] ?? "888888"))
            ctx.fill(CGRect(x: x, y: y, width: w, height: h))
            stats.texts.append("[img:\(name)]")
            y += h + 4
            return
        case "Color", "Rectangle", "Circle", "Ellipse", "Capsule", "RoundedRectangle", "LinearGradient":
            let hex = n.props["hex"] ?? n.props["colors"] ?? "000000"
            let w = available
            let h = CGFloat(Double(n.props["height"] ?? "44") ?? 44)
            ctx.setFillColor(_cgColor(String(hex.split(separator: ",").first ?? "000000")))
            if n.kind == "Circle" || n.kind == "Ellipse" { ctx.fillEllipse(in: CGRect(x: x, y: y, width: w, height: h)) }
            else { ctx.fill(CGRect(x: x, y: y, width: w, height: h)) }
            n.frames.append(CGRect(x: x, y: y, width: w, height: h))
            y += h
            return
        case "Button":
            let labelText: String = n.children.first?.props["text"] ?? "Button"
            stats.buttons.append(labelText)
            let w: CGFloat = min(available - x, max(80, CGFloat(labelText.count) * 10 + 24))
            let h: CGFloat = 32
            ctx.setFillColor(_cgColor(n.props["background"] ?? "007aff"))
            ctx.fill(CGRect(x: x, y: y, width: w, height: h))
            n.frames.append(CGRect(x: x, y: y, width: w, height: h))
            y += h + 8
            return
        case "Toggle", "Slider", "Stepper", "TextField", "SecureField", "Picker":
            let w = available
            let h: CGFloat = 28
            ctx.setStrokeColor(_cgColor("999999"))
            ctx.stroke(CGRect(x: x, y: y, width: w, height: h))
            n.frames.append(CGRect(x: x, y: y, width: w, height: h))
            if let t = n.children.first?.props["text"] { stats.texts.append(t) }
            y += h + 6
            return
        case "ProgressView":
            let w = available
            let h: CGFloat = 8
            ctx.setFillColor(_cgColor("dddddd"))
            ctx.fill(CGRect(x: x, y: y, width: w, height: h))
            if let v = n.props["value"], let d = Double(v) {
                ctx.setFillColor(_cgColor("007aff"))
                ctx.fill(CGRect(x: x, y: y, width: w * CGFloat(max(0, min(1, d))), height: h))
            }
            n.frames.append(CGRect(x: x, y: y, width: w, height: h))
            y += h + 8
            return
        case "VStack", "List", "ScrollView", "NavigationStack", "NavigationView", "Group", "Section", "GeometryReader", "TabView", "ForEach":
            let inner = n.children
            if n.kind == "VStack" || n.kind == "ForEach" || n.kind == "Group" {
                let pad = CGFloat(Double(n.props["padding"]?.split(separator: ",").last.map(String.init) ?? "0") ?? 0)
                for c in _flatten(inner) {
                    var yy = y
                    _layout(c, ctx: ctx, x: x + pad, y: &yy, available: available - pad * 2)
                    y = yy + (n.props["spacing"].flatMap { Double($0) }.map { CGFloat($0) } ?? 0) * 0
                }
            } else {
                for c in inner { _layout(c, ctx: ctx, x: x, y: &y, available: available) }
            }
            return
        case "HStack", "ZStack":
            // Simple left-to-right placement for HStack; overlap for ZStack.
            var cx = x
            for c in _flatten(n.children) {
                var yy = y
                let start = y
                _layout(c, ctx: ctx, x: cx, y: &yy, available: max(20, available / CGFloat(max(1, _flatten(n.children).count))))
                if n.kind == "HStack" {
                    let f = c.frames.last
                    cx += (f?.size.width ?? 20) + (n.props["spacing"].flatMap { Double($0) }.map { CGFloat($0) } ?? 8)
                    if yy > y { y = yy }
                } else {
                    if yy > y { y = yy }
                    y = start
                }
            }
            return
        default:
            for c in n.children { _layout(c, ctx: ctx, x: x, y: &y, available: available) }
        }
    }

    private func _flatten(_ nodes: [_VNode]) -> [_VNode] {
        var out: [_VNode] = []
        for n in nodes {
            if n.kind == "Group" && n.props.isEmpty { out.append(contentsOf: _flatten(n.children)) }
            else { out.append(n) }
        }
        return out
    }
}
