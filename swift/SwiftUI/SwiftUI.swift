import Foundation
@_exported import CoreTransferable
@_exported import DeveloperToolsSupport
@_exported import AppleBridgeC
@_exported import Foundation
@_exported import CoreGraphics
@_exported import AppKit
@_exported import Observation
@_exported import Combine

// =====================================================================
// SwiftUI declarative layer — value-type Views, property wrappers, a real
// layout engine (measure + place) and a headless renderer (view tree ->
// virtual nodes -> CGContext recording / AppKit view tree).
// =====================================================================

public protocol View {
    associatedtype Body: View
    @ViewBuilder var body: Self.Body { get }
    // Apple SwiftUI ABI requirements (SwiftUICore.View). We keep our renderer;
    // the graph values only carry the view/node forward.
    static func _makeView(view: _GraphValue<Self>, inputs: _ViewInputs) -> _ViewOutputs
    static func _makeViewList(view: _GraphValue<Self>, inputs: _ViewListInputs) -> _ViewListOutputs
    static func _viewListCount(inputs: _ViewListCountInputs) -> Int?
}
extension View {
    public static func _makeView(view: _GraphValue<Self>, inputs: _ViewInputs) -> _ViewOutputs {
        return _ViewOutputs(node: view.makeNode())
    }
    public static func _makeViewList(view: _GraphValue<Self>, inputs: _ViewListInputs) -> _ViewListOutputs {
        return _ViewListOutputs(nodes: [view.makeNode()])
    }
    public static func _viewListCount(inputs: _ViewListCountInputs) -> Int? { return 1 }
    public func makeNode() -> _VNode { return _renderAny(self) }
}

// ---- SwiftUI graph ABI placeholders (P26) -------------------------------
public struct _Graph {
    public init() {}
}
public struct _GraphValue<Value> {
    public var value: Value
    public init(_ value: Value) { self.value = value }
    public init(value: Value) { self.value = value }
    public func makeNode() -> _VNode {
        if let v = value as? any View { return _renderAny(v) }
        return _VNode(kind: "Empty")
    }
}
public struct _ViewInputs {
    public init() {}
}
public struct _ViewOutputs {
    public var node: _VNode
    public init(node: _VNode = _VNode(kind: "Empty")) { self.node = node }
}
public struct _ViewListInputs {
    public init() {}
}
public struct _ViewListOutputs {
    public var nodes: [_VNode]
    public init(nodes: [_VNode] = []) { self.nodes = nodes }
}
public struct _ViewListCountInputs {
    public init() {}
}

public protocol _FormatSpecifiable: Equatable {
    associatedtype _Arg: CVarArg
    var _arg: _Arg { get }
    var _specifier: String { get }
}
extension Int: _FormatSpecifiable {
    public var _arg: Int64 { Int64(self) }
    public var _specifier: String { "%lld" }
}
extension Int8: _FormatSpecifiable {
    public var _arg: Int32 { Int32(self) }
    public var _specifier: String { "%d" }
}
extension Int16: _FormatSpecifiable {
    public var _arg: Int32 { Int32(self) }
    public var _specifier: String { "%d" }
}
extension Int32: _FormatSpecifiable {
    public var _arg: Int32 { self }
    public var _specifier: String { "%d" }
}
extension Int64: _FormatSpecifiable {
    public var _arg: Int64 { self }
    public var _specifier: String { "%lld" }
}
extension UInt: _FormatSpecifiable {
    public var _arg: UInt64 { UInt64(self) }
    public var _specifier: String { "%llu" }
}
extension UInt8: _FormatSpecifiable {
    public var _arg: UInt32 { UInt32(self) }
    public var _specifier: String { "%u" }
}
extension UInt16: _FormatSpecifiable {
    public var _arg: UInt32 { UInt32(self) }
    public var _specifier: String { "%u" }
}
extension UInt32: _FormatSpecifiable {
    public var _arg: UInt32 { self }
    public var _specifier: String { "%u" }
}
extension UInt64: _FormatSpecifiable {
    public var _arg: UInt64 { self }
    public var _specifier: String { "%llu" }
}
extension Float: _FormatSpecifiable {
    public var _arg: Double { Double(self) }
    public var _specifier: String { "%g" }
}
extension Double: _FormatSpecifiable {
    public var _arg: Double { self }
    public var _specifier: String { "%g" }
}
extension CGFloat: _FormatSpecifiable {
    public var _arg: Double { Double(native) }
    public var _specifier: String { "%g" }
}

/// Apple-compatible LocalizedStringKey (SwiftUICore @frozen, 32 bytes).
@frozen public struct LocalizedStringKey: Equatable, ExpressibleByStringLiteral, ExpressibleByStringInterpolation, Hashable {
    public var key: String
    var hasFormatting: Bool = false
    public typealias StringLiteralType = String
    public typealias UnicodeScalarLiteralType = String
    public typealias ExtendedGraphemeClusterLiteralType = String
    public init(unicodeScalarLiteral value: String) { self.key = value }
    public init(extendedGraphemeClusterLiteral value: String) { self.key = value }
    public init(_ value: String) { self.key = value }
    public init(stringLiteral value: String) { self.key = value }
    public init(stringInterpolation: StringInterpolation) { self.key = stringInterpolation.key }
    public struct StringInterpolation: StringInterpolationProtocol {
        @usableFromInline var key: String = ""
        public init(literalCapacity: Int, interpolationCount: Int) {}
        public mutating func appendLiteral(_ literal: String) { key += literal }
        @_transparent public mutating func appendInterpolation<T: _FormatSpecifiable>(_ value: T) {
            appendInterpolation(value, specifier: value._specifier)
        }
        @inlinable public mutating func appendInterpolation<T: _FormatSpecifiable>(_ value: T, specifier: String) {
            key += String(describing: value)
        }
        public mutating func appendInterpolation<T>(_ value: T) { key += "\(value)" }
        public mutating func appendInterpolation<T>(_ value: T, specifier: String) { key += "\(value)" }
        public mutating func appendInterpolation(_ image: Image) { key += "image" }
        public mutating func appendInterpolation(_ date: Date, style: Text.DateStyle) { key += "\(date)" }
        public mutating func appendInterpolation(accessibilityName color: Color) { key += color.description }
    }
}

// A View that draws nothing — used as the base case and for conditionals.
@frozen public struct EmptyView: View, _SwiftUIViewNode {
    @inlinable public init() {}
    public var body: Never { fatalError("EmptyView has no body") }
    func _makeNode() -> _VNode { return _VNode(kind: "Empty") }
}
extension Never: View {
    public var body: Never { fatalError() }
}
extension Optional: View where Wrapped: View {
    public var body: Never { fatalError() }
}

extension View {
    public func _render() -> _VNode { return _renderAny(self) }
}

public struct _Mod {
    public var name: String
    public var args: [String: String] = [:]
    public var color: Color? = nil
    public var action: (() -> Void)? = nil
    public var senderAction: ((AnyObject?) -> Void)? = nil
    public var builder: (() -> _VNode)? = nil
    public var geometryBuilder: ((CGSize) -> _VNode)? = nil
    public var isPresented: (() -> Bool)? = nil
    public var keyPathSet: ((inout EnvironmentValues) -> Void)? = nil
    public var prefKey: String? = nil
    public var prefValue: Any? = nil
    public var prefDefault: Any? = nil
    public var prefReducer: ((inout Any, Any) -> Void)? = nil
    public var prefAction: ((Any) -> Void)? = nil
    public var anim: Animation? = nil
    public var valueRepr: String = ""
    public var dragChanged: ((CGPoint, CGPoint) -> Void)? = nil
    public var dragEnded: ((CGPoint) -> Void)? = nil
    public var dragStarted: ((CGPoint) -> Void)? = nil
    public var hoverAction: ((Bool) -> Void)? = nil
    public var menuBuilder: (() -> _VNode)? = nil
    public var safeAreaBuilder: (() -> _VNode)? = nil
    public var popoverBuilder: (() -> _VNode)? = nil
    public var clipShape: Any? = nil
    // P27.3: real effect/geometry state for Apple modifier surface.
    public var scaleX: CGFloat = 1
    public var scaleY: CGFloat = 1
    public var scaleAnchor: UnitPoint = .center
    public var rotationDegrees: Double = 0
    public var rotationAnchor: UnitPoint = .center
    public var blurRadius: CGFloat = 0
    public var zIndexValue: Double = 0
    public var fixedWidth: CGFloat? = nil
    public var fixedHeight: CGFloat? = nil
    public var fixedX: Bool = false
    public var fixedY: Bool = false
    public var spacingValue: CGFloat? = nil
    public var shapeStyleValue: Any? = nil
    public var shapeValue: Any? = nil
    public var hiddenValue: Bool = false
    public var styleBody: ((_VNode) -> _VNode)? = nil
    public var cornerRadiusValue: CGFloat? = nil
    public var scrollPositionValue: ScrollPosition? = nil
    public var focusedOn: Bool? = nil
    public var disabledOn: Bool? = nil
    // P27.3u: phase/keyframe animator closures
    public var phaseContent: ((_VNode, Int) -> _VNode)? = nil
    public var phaseCount: Int = 0
    public var keyframeContent: ((_VNode) -> _VNode)? = nil
    public var keyframeValue: String = ""
    public var keyframeEval: ((Double) -> _VNode)? = nil
    public var keyframeDuration: Double = 0
    // P27.3z+23: real state for visual effects / transforms / container chrome
    public var affineTransform: CGAffineTransform? = nil
    public var projection: ProjectionTransform? = nil
    public var rotation3DAngle: Double = 0
    public var rotation3DAxis: (x: CGFloat, y: CGFloat, z: CGFloat) = (0, 0, 1)
    public var visualEffectClosure: ((Any, CGSize) -> Void)? = nil
    public var containerRelativeLength: ((CGFloat, Int) -> CGFloat)? = nil
    public var textScaleValue: String = ""
    public var strikethroughOn: Bool = false
    public var strikethroughColor: Color? = nil
    public var helpText: String = ""
    // P27.3z+24: remaining pass-through modifier state
    public var alignmentGuideClosure: ((ViewDimensions) -> CGFloat)? = nil
    public var scrollTransitionClosure: ((ScrollTransitionPhase) -> Void)? = nil
    public var transformEnvClosure: ((inout EnvironmentValues) -> Void)? = nil
    public var onChangeAction: (() -> Void)? = nil
    public var onChangeInitial: Bool = false
    public var fullScreenBuilder: (() -> _VNode)? = nil
    public var shapeValue2: Any? = nil
    // P27.3z+25: matched geometry / sensory feedback / geometry-change / hover / swipe state
    public var matchedID: String = ""
    public var matchedIsSource: Bool = true
    public var geometryChangeClosure: ((CGSize) -> Void)? = nil
    public var hoverClosure: ((Bool) -> Void)? = nil
    public var swipeBuilder: (() -> _VNode)? = nil
    public var sensoryClosure: (() -> Void)? = nil
    public var scrollGeometryClosure: ((CGSize) -> Void)? = nil
    public var commandAction: (() -> Void)? = nil
    // P27.3z+26: styles / environment objects / gesture / transaction / preference values
    public var envObject: AnyObject? = nil
    public var gestureNode: _VNode? = nil
    public var gestureKind: String = ""
    public var transactionClosure: ((inout Transaction) -> Void)? = nil
    public var prefTransform: ((inout Any, Any) -> Void)? = nil
    public var prefTransformValue: Any? = nil
    public var a11yActions: [String] = []
    public var actionSheetTitle: String = ""
    public var styleName: String = ""
}

// A concrete render node produced from a View.
public final class _VNode {
    public var kind: String
    public var props: [String: String]
    public var frames: [CGRect]
    public var colors: [CGColor]
    public var children: [_VNode]
    public var action: (() -> Void)? = nil
    public var senderAction: ((AnyObject?) -> Void)? = nil
    public var mod: _Mod? = nil
    public var extraNode: _VNode? = nil
    public var shape: Any? = nil
    public var childRects: [CGRect] = []
    public var appeared: Bool = false
    public var prefValues: [String: Any] = [:]
    public var prefDefaults: [String: Any] = [:]
    public var prefReducers: [String: (inout Any, Any) -> Void] = [:]
    public var prefActions: [(String, (Any) -> Void)] = []
    public var resolvedPrefs: [String: Any] = [:]
    public var isPresented: (() -> Bool)? = nil
    public var sheetBuilder: (() -> _VNode)? = nil
    public var alertButtons: [String] = []
    public var navPath: Binding<[String]>? = nil
    public var navValue: String? = nil
    public var navDestinations: [String: (String) -> _VNode] = [:]
    public var geometryBuilder: ((CGSize) -> _VNode)? = nil
    public var toggleAction: (() -> Void)? = nil
    public var setDouble: ((Double) -> Void)? = nil
    public var setString: ((String) -> Void)? = nil
    public var cgImage: CGImage? = nil
    public var tabSelection: Binding<Int>? = nil
    public var canvasRenderer: ((CGContext, CGSize) -> Void)? = nil
    public var layout: Any? = nil
    public var layoutSize: ((ProposedViewSize, [CGSize]) -> CGSize)? = nil
    public var layoutPlace: ((CGRect, ProposedViewSize, [CGSize]) -> Void)? = nil
    public var navTyped: [String: (Any) -> _VNode] = [:]
    public var nsView: NSView? = nil
    public var tabValueAny: String? = nil
    public var transitionProgress: Double = 1
    public var transitionName: String = ""
    public var viewRepresentable: Any? = nil
    public var timelineBuilder: ((Date) -> _VNode)? = nil
    public var phaseBuilder: ((Int) -> _VNode)? = nil
    public var keyframeBuilder: ((Double) -> _VNode)? = nil
    public var keyframeDuration: Double = 0
    public var disclosureContent: (() -> _VNode)? = nil
    public var outlineChildren: ((Any?) -> [(Any, Int)])? = nil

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
protocol _SwiftUIModifierNode { func _makeModNode(_ content: () -> _VNode) -> _VNode }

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
    if let s = view as? any Shape { return _makeShapeNode(s) }
    if let n = view as? _SwiftUIViewNode { return n._makeNode() }
    // NSViewRepresentable has an opaque body (Never): materialize its AppKit
    // view through the wrapper instead of evaluating `body`.
    if let rep = view as? any NSViewRepresentable {
        return _dwOpenRepresentable(rep)
    }
    return _renderAny(view.body)
}

func _makeShapeNode(_ s: any Shape) -> _VNode {
    let n = _VNode(kind: "Shape", props: ["shape": "\(type(of: s))"])
    n.shape = s
    return n
}

// ---- Apple internal layout/modifier helper types (ABI names) -------------

@frozen public struct _VStackLayout: Equatable, Sendable, _VariadicView_UnaryViewRoot {
    public var alignment: HorizontalAlignment
    public var spacing: CGFloat?
    @inlinable public init(alignment: HorizontalAlignment = .center, spacing: CGFloat? = nil) {
        self.alignment = alignment; self.spacing = spacing
    }
    public typealias Body = Never
    public func body(children: _VariadicView.Children) -> Never { fatalError() }
}
@frozen public struct _HStackLayout: Equatable, Sendable, _VariadicView_UnaryViewRoot {
    public var alignment: VerticalAlignment
    public var spacing: CGFloat?
    @inlinable public init(alignment: VerticalAlignment = .center, spacing: CGFloat? = nil) {
        self.alignment = alignment; self.spacing = spacing
    }
    public typealias Body = Never
    public func body(children: _VariadicView.Children) -> Never { fatalError() }
}
@frozen public struct _ZStackLayout: Equatable, Sendable, _VariadicView_UnaryViewRoot {
    public var alignment: Alignment
    @inlinable public init(alignment: Alignment = .center) {
        self.alignment = alignment
    }
    public typealias Body = Never
    public func body(children: _VariadicView.Children) -> Never { fatalError() }
}
@frozen public struct _PaddingLayout: Equatable, Sendable {
    public var edges: Edge.Set
    public var insets: EdgeInsets?
    @inlinable public init(edges: Edge.Set = .all, insets: EdgeInsets?) {
        self.edges = edges; self.insets = insets
    }
    @usableFromInline init(edges: Edge.Set = .all) {
        self.edges = edges; self.insets = nil
    }
    public typealias Body = Never
}
@frozen public struct _FlexFrameLayout: Equatable, Sendable {
    @usableFromInline let minWidth: CGFloat?
    @usableFromInline let idealWidth: CGFloat?
    @usableFromInline let maxWidth: CGFloat?
    @usableFromInline let minHeight: CGFloat?
    @usableFromInline let idealHeight: CGFloat?
    @usableFromInline let maxHeight: CGFloat?
    @usableFromInline let alignment: Alignment
    @usableFromInline init(minWidth: CGFloat? = nil, idealWidth: CGFloat? = nil, maxWidth: CGFloat? = nil, minHeight: CGFloat? = nil, idealHeight: CGFloat? = nil, maxHeight: CGFloat? = nil, alignment: Alignment) {
        self.minWidth = minWidth; self.idealWidth = idealWidth; self.maxWidth = maxWidth
        self.minHeight = minHeight; self.idealHeight = idealHeight; self.maxHeight = maxHeight
        self.alignment = alignment
    }
    public typealias Body = Never
}
extension _FlexFrameLayout: ViewModifier {}
extension _FlexFrameLayout: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let child = content()
        let node = _VNode(kind: "Modified", props: ["mod": "frame.flex"])
        node.mod = _Mod(name: "frame.flex", args: [
            "minW": "\(minWidth ?? 0)", "idealW": "\(idealWidth ?? 0)", "maxW": "\(maxWidth ?? -1)",
            "minH": "\(minHeight ?? 0)", "idealH": "\(idealHeight ?? 0)", "maxH": "\(maxHeight ?? -1)",
            "hasW": minWidth != nil || idealWidth != nil || maxWidth != nil ? "1" : "0",
            "hasH": minHeight != nil || idealHeight != nil || maxHeight != nil ? "1" : "0",
            "align": "\(alignment.h.raw)/\(alignment.v.raw)"])
        node.add(child)
        return node
    }
}
@frozen public struct _FrameLayout: Equatable, Sendable {
    @usableFromInline let width: CGFloat?
    @usableFromInline let height: CGFloat?
    @usableFromInline let alignment: Alignment
    @usableFromInline init(width: CGFloat?, height: CGFloat?, alignment: Alignment) {
        self.width = width; self.height = height; self.alignment = alignment
    }
    public typealias Body = Never
}
extension _PaddingLayout: ViewModifier {}
extension _FrameLayout: ViewModifier {}
extension _PaddingLayout: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let child = content()
        if let ins = insets {
            let args: [String: String] = ["edges": "\(edges.rawValue)", "length": "\(ins.top)", "top": "\(ins.top)", "leading": "\(ins.leading)", "bottom": "\(ins.bottom)", "trailing": "\(ins.trailing)"]
            let node = _VNode(kind: "Modified", props: ["mod": "padding.insets"])
            node.mod = _Mod(name: "padding.insets", args: args)
            node.add(child)
            return node
        }
        let l = 8.0
        let node = _VNode(kind: "Modified", props: ["mod": "padding"])
        node.mod = _Mod(name: "padding", args: ["edges": "\(edges.rawValue)", "length": "\(l)"])
        node.add(child)
        return node
    }
}
extension _FrameLayout: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let child = content()
        let node = _VNode(kind: "Modified", props: ["mod": "frame"])
        node.mod = _Mod(name: "frame", args: [
            "w": width.map { "\($0)" } ?? "nil", "h": height.map { "\($0)" } ?? "nil",
            "align": "\(alignment.h.raw)/\(alignment.v.raw)"])
        node.add(child)
        return node
    }
}
// Apple ABI: `_VariadicView` is an enum namespace with `Tree<Root, Content>`
// (mangling `7SwiftUI13_VariadicViewO4TreeV`).  Our renderer keeps its own
// content graph; Root is a marker protocol used only for the ABI shape.
public protocol _VariadicView_Root {
    static var _viewListOptions: Int { get }
}
extension _VariadicView_Root {
    public static var _viewListOptions: Int { 0 }
    public static func _viewListCount(inputs: _ViewListCountInputs, body: (_ViewListCountInputs) -> Int?) -> Int? {
        return body(inputs)
    }
}
public protocol _VariadicView_ViewRoot: _VariadicView_Root {
    associatedtype Body: View
    @ViewBuilder func body(children: _VariadicView.Children) -> Self.Body
}
extension _VariadicView_ViewRoot where Self.Body == Never {
    public func body(children: _VariadicView.Children) -> Never { fatalError() }
}
public protocol _VariadicView_UnaryViewRoot: _VariadicView_ViewRoot {}
public protocol _VariadicView_MultiViewRoot: _VariadicView_ViewRoot {}
public enum _VariadicView {
    public typealias Root = _VariadicView_Root
    public typealias ViewRoot = _VariadicView_ViewRoot
    public typealias Children = _VariadicView_Children
    public typealias UnaryViewRoot = _VariadicView_UnaryViewRoot
    public typealias MultiViewRoot = _VariadicView_MultiViewRoot
    @frozen public struct Tree<Root, Content> where Root: _VariadicView_Root {
        public var root: Root
        public var content: Content
        @inlinable public init(root: Root, content: Content) { self.root = root; self.content = content }
        @inlinable public init(_ root: Root, @ViewBuilder content: () -> Content) { self.root = root; self.content = content() }
    }
}
extension _VariadicView.Tree: View where Root: _VariadicView_ViewRoot, Content: View {
    public typealias Body = Never
    public var body: Never { fatalError() }
}
@frozen public struct _LayoutRoot<L: Layout>: _VariadicView_UnaryViewRoot {
    @usableFromInline var layout: L
    @inlinable public init(_ layout: L) { self.layout = layout }
    public typealias Body = Never
    public func body(children: _VariadicView.Children) -> Never { fatalError() }
}
extension _VariadicView.Tree: _SwiftUIViewNode where Root: _VariadicView_ViewRoot, Content: View {
    func _makeNode() -> _VNode { return _renderAny(content) }
}
public struct _VariadicView_Children: View {
    public var body: Never { fatalError() }
}

// ---- Colors ----

@frozen public struct Color: Equatable, Hashable, Sendable {
    // Apple ABI: @frozen single 8-byte `provider` (AnyColorBox). We keep the
    // RGBA in an internal box so MemoryLayout matches the real macOS golden
    // while existing callers of .r/.g/.b/.a/.hexString keep compiling.
    public final class Box {
        public var r: Double, g: Double, b: Double, a: Double
        public init(_ r: Double, _ g: Double, _ b: Double, _ a: Double) { self.r = r; self.g = g; self.b = b; self.a = a }
    }
    public var provider: Box
    public var r: Double { provider.r }
    public var g: Double { provider.g }
    public var b: Double { provider.b }
    public var a: Double { provider.a }
    public enum RGBColorSpace: Sendable, Hashable {
        case sRGB, sRGBLinear, displayP3
    }
    @usableFromInline static func _touchColorSpace() -> RGBColorSpace { return .sRGB }
    public init(_ colorSpace: RGBColorSpace = .sRGB, red: Double, green: Double, blue: Double, opacity: Double = 1) {
        self.provider = Box(red, green, blue, opacity)
    }
    public init(_ colorSpace: RGBColorSpace = .sRGB, white: Double, opacity: Double = 1) {
        self.provider = Box(white, white, white, opacity)
    }
    public init(hue: Double, saturation: Double, brightness: Double, opacity: Double = 1) {
        let hh = (hue - _swFloor(hue)) * 6
        let sector = Int(_swFloor(hh))
        let f = hh - Double(sector)
        let p = brightness * (1 - saturation), q = brightness * (1 - saturation * f), t = brightness * (1 - saturation * (1 - f))
        var rr = brightness, gg = brightness, bb = brightness
        switch sector % 6 {
        case 0: rr = brightness; gg = t; bb = p
        case 1: rr = q; gg = brightness; bb = p
        case 2: rr = p; gg = brightness; bb = t
        case 3: rr = p; gg = q; bb = brightness
        case 4: rr = t; gg = p; bb = brightness
        default: rr = brightness; gg = p; bb = q
        }
        self.provider = Box(rr, gg, bb, opacity)
    }
    public init(_ color: NSColor) {
        let c = color.cgColorValue.components
        if c.count >= 4 { self.init(red: c[0], green: c[1], blue: c[2], opacity: c[3]) }
        else { self.init(red: c[0], green: c[0], blue: c[0], opacity: c[1]) }
    }
    public static let black = Color(red: 0, green: 0, blue: 0)
    public static let white = Color(red: 1, green: 1, blue: 1)
    // Apple semantic system colors (sRGB, light appearance) — measured from
    // the real macOS 14 SwiftUI golden (tests/swiftui_vm/golden/).
    public static let red = Color(red: 1.0, green: 59.0 / 255.0, blue: 48.0 / 255.0)
    public static let green = Color(red: 40.0 / 255.0, green: 205.0 / 255.0, blue: 65.0 / 255.0)
    public static let blue = Color(red: 0.0, green: 122.0 / 255.0, blue: 1.0)
    public static let yellow = Color(red: 1.0, green: 204.0 / 255.0, blue: 0.0)
    public static let orange = Color(red: 1.0, green: 149.0 / 255.0, blue: 0.0)
    public static let purple = Color(red: 175.0 / 255.0, green: 82.0 / 255.0, blue: 222.0 / 255.0)
    public static let pink = Color(red: 1.0, green: 45.0 / 255.0, blue: 85.0 / 255.0)
    public static let brown = Color(red: 162.0 / 255.0, green: 132.0 / 255.0, blue: 94.0 / 255.0)
    public static let indigo = Color(red: 88.0 / 255.0, green: 86.0 / 255.0, blue: 214.0 / 255.0)
    public static let mint = Color(red: 0.0, green: 199.0 / 255.0, blue: 190.0 / 255.0)
    public static let teal = Color(red: 48.0 / 255.0, green: 176.0 / 255.0, blue: 199.0 / 255.0)
    public static let cyan = Color(red: 50.0 / 255.0, green: 173.0 / 255.0, blue: 230.0 / 255.0)
    public static let gray = Color(red: 142.0 / 255.0, green: 142.0 / 255.0, blue: 147.0 / 255.0)
    public static let darkGray = Color(red: 0.33, green: 0.33, blue: 0.33)
    public static let lightGray = Color(red: 0.66, green: 0.66, blue: 0.66)
    public static let clear = Color(red: 0, green: 0, blue: 0, opacity: 0)
    public static let primary = Color(red: 0, green: 0, blue: 0)
    public static let secondary = Color(red: 0.5, green: 0.5, blue: 0.5)
    public static let accentColor = Color(red: 0, green: 0.478, blue: 1)
    public static let primaryLabel = Color(red: 0, green: 0, blue: 0)
    public static let secondaryLabel = Color(red: 0.4, green: 0.4, blue: 0.4)
    public var cgColor: CGColor? { return CGColor(red: CGFloat(r), green: CGFloat(g), blue: CGFloat(b), alpha: CGFloat(a)) }
    public var _cg: CGColor { return CGColor(red: CGFloat(r), green: CGFloat(g), blue: CGFloat(b), alpha: CGFloat(a)) }
    public func opacity(_ o: Double) -> Color { return Color(red: r, green: g, blue: b, opacity: a * o) }
    public func mix(with other: Color, by fraction: Double) -> Color {
        let f = max(0, min(1, fraction))
        return Color(red: r + (other.r - r) * f, green: g + (other.g - g) * f, blue: b + (other.b - b) * f, opacity: a + (other.a - a) * f)
    }
    public func mix(with rhs: Color, by fraction: Double, in colorSpace: Gradient.ColorSpace = .perceptual) -> Color {
        return mix(with: rhs, by: fraction)
    }
    public var hashValue: Int { return hexWithAlpha.hashValue }
    public var description: String { return "Color(r: \(r), g: \(g), b: \(b), a: \(a))" }
    public struct Resolved: Hashable, Sendable, ShapeStyle {
        public typealias Resolved = Never
        public func _apply(to shape: inout _ShapeStyle_Shape) {}
        public static func _apply(to type: inout _ShapeStyle_ShapeType) {}
        public var red: Float
        public var green: Float
        public var blue: Float
        public var linearRed: Float { return red }
        public var linearGreen: Float { return green }
        public var linearBlue: Float { return blue }
        public var opacity: Float
        public init(colorSpace: Color.RGBColorSpace = .sRGB, red: Float, green: Float, blue: Float, opacity: Float = 1) {
            self.red = red; self.green = green; self.blue = blue; self.opacity = opacity
        }
        public init(linearRed: Float = 0, linearGreen: Float = 0, linearBlue: Float = 0, opacity: Float = 1) {
            self.red = linearRed; self.green = linearGreen; self.blue = linearBlue; self.opacity = opacity
        }
        public var cgColor: CGColor { return CGColor(red: CGFloat(red), green: CGFloat(green), blue: CGFloat(blue), alpha: CGFloat(opacity)) }
        public typealias AnimatableData = AnimatablePair<Float, AnimatablePair<Float, AnimatablePair<Float, Float>>>
        public var animatableData: AnimatableData {
            get { AnimatablePair(red, AnimatablePair(green, AnimatablePair(blue, opacity))) }
            set { red = newValue.first; green = newValue.second.first; blue = newValue.second.second.first; opacity = newValue.second.second.second }
        }
        public var description: String { return "Color.Resolved(red: \(red), green: \(green), blue: \(blue), opacity: \(opacity))" }
    }
    public func resolve(in environment: EnvironmentValues) -> Color.Resolved {
        return Color.Resolved(colorSpace: .sRGB, red: Float(r), green: Float(g), blue: Float(b), opacity: Float(a))
    }
    public var animatableData: AnimatablePair<Float, AnimatablePair<Float, AnimatablePair<Float, Float>>> {
        get { AnimatablePair(Float(r), AnimatablePair(Float(g), AnimatablePair(Float(b), Float(a)))) }
        set { self = Color(red: Double(newValue.first), green: Double(newValue.second.first), blue: Double(newValue.second.second.first), opacity: Double(newValue.second.second.second)) }
    }
    public static func == (lhs: Color, rhs: Color) -> Bool {
        return lhs.r == rhs.r && lhs.g == rhs.g && lhs.b == rhs.b && lhs.a == rhs.a
    }
    public func hash(into hasher: inout Hasher) { hasher.combine(r); hasher.combine(g); hasher.combine(b); hasher.combine(a) }
    public var hexString: String {
        func h(_ v: Double) -> String {
            let n = max(0, min(255, Int((v * 255).rounded())))
            let s = String(n, radix: 16)
            return s.count == 1 ? "0" + s : s
        }
        return h(r) + h(g) + h(b)
    }
    public var hexWithAlpha: String {
        let al = max(0, min(255, Int((a * 255).rounded())))
        let s = String(al, radix: 16)
        return hexString + (s.count == 1 ? "0" + s : s)
    }
}

@usableFromInline func _swFloor(_ v: Double) -> Double { let t = Double(Int64(v)); return t > v ? t - 1 : t }
@usableFromInline func _swCeil(_ v: Double) -> Double { let t = Double(Int64(v)); return t < v ? t + 1 : t }

// ---- Font ----

@frozen public struct Font: Equatable, Sendable {
    @frozen public struct Weight: Hashable, Sendable {
        public var value: CGFloat
        @inlinable public init(_ value: CGFloat) { self.value = value }
        public static let ultraLight = Weight(-0.8)
        public static let thin = Weight(-0.6)
        public static let light = Weight(-0.4)
        public static let regular = Weight(0.0)
        public static let medium = Weight(0.23)
        public static let semibold = Weight(0.3)
        public static let bold = Weight(0.4)
        public static let heavy = Weight(0.56)
        public static let black = Weight(0.62)
        public var rawValue: String {
            if value < -0.7 { return "ultraLight" }
            if value < -0.5 { return "thin" }
            if value < -0.3 { return "light" }
            if value < 0.1 { return "regular" }
            if value < 0.26 { return "medium" }
            if value < 0.35 { return "semibold" }
            if value < 0.45 { return "bold" }
            if value < 0.6 { return "heavy" }
            return "black"
        }
        public init?(rawValue: String) {
            switch rawValue {
            case "ultraLight": self = .ultraLight
            case "thin": self = .thin
            case "light": self = .light
            case "regular": self = .regular
            case "medium": self = .medium
            case "semibold": self = .semibold
            case "bold": self = .bold
            case "heavy": self = .heavy
            case "black": self = .black
            default: return nil
            }
        }
    }
    public enum Design: String { case `default`, serif, rounded, monospaced }
    // Apple ABI: 8-byte @frozen (a provider pointer). Internal state lives in a box.
    public final class Box {
        public var size: CGFloat
        var weight: Weight
        var design: String
        var isMonospaced: Bool
        var lineAscent: CGFloat? = nil
        var lineDescent: CGFloat? = nil
        var wghtAxis: CGFloat? = nil
        var isItalic: Bool
        public init(size: CGFloat, weight: Weight, design: String, isMonospaced: Bool = false, isItalic: Bool = false) {
            self.size = size; self.weight = weight; self.design = design; self.isMonospaced = isMonospaced; self.isItalic = isItalic
        }
    }
    public var provider: Box
    // Value semantics: mutating any field allocates a fresh box so shared
    // Font values (e.g. the static `title`/`body`) are never modified in place.
    private mutating func _freshBox() {
        let b = provider
        let nb = Box(size: b.size, weight: b.weight, design: b.design, isMonospaced: b.isMonospaced, isItalic: b.isItalic)
        nb.lineAscent = b.lineAscent; nb.lineDescent = b.lineDescent; nb.wghtAxis = b.wghtAxis
        provider = nb
    }
    public var size: CGFloat {
        get { provider.size }
        set { _freshBox(); provider.size = newValue }
    }
    public var weight: Weight {
        get { provider.weight }
        set { _freshBox(); provider.weight = newValue }
    }
    public var design: String {
        get { provider.design }
        set { _freshBox(); provider.design = newValue }
    }
    public var isMonospaced: Bool {
        get { provider.isMonospaced }
        set { _freshBox(); provider.isMonospaced = newValue }
    }
    public var isItalic: Bool {
        get { provider.isItalic }
        set { _freshBox(); provider.isItalic = newValue }
    }
    public init(size: CGFloat, weight: Weight = .regular) {
        self.provider = Box(size: size, weight: weight, design: "default")
    }
    public init(_ name: String, size: CGFloat) { self.provider = Box(size: size, weight: .regular, design: name) }
    public init(_ style: Font.TextStyle) { self = style.font }
    public static func system(size: CGFloat, weight: Weight? = nil, design: Design? = nil) -> Font {
        var f = Font(size: size, weight: weight ?? .regular)
        f.design = (design ?? .default).rawValue
        return f
    }
    @_disfavoredOverload public static func system(size: CGFloat, weight: Weight = .regular, design: Design = .default) -> Font {
        var f = Font(size: size, weight: weight)
        f.design = design.rawValue
        return f
    }
    // macOS 14 SwiftUI text styles: NSFont.preferredFont(forTextStyle:) sizes and
    // ascender/descender (measured on the real macOS VM).  Line height is
    // ceil(ascender + |descender|) like CoreText.
    private static func _styled(_ size: CGFloat, _ weight: Weight, _ asc: CGFloat, _ desc: CGFloat, _ wght: CGFloat = 400) -> Font {
        var f = Font(size: size, weight: weight)
        f.provider.lineAscent = asc; f.provider.lineDescent = desc; f.provider.wghtAxis = wght
        return f
    }
    public static let largeTitle = Font._styled(26, .regular, 29.0205, 9.0, 421)
    public static let title = Font._styled(22, .regular, 25.3865, 7.6, 421)
    public static let title2 = Font._styled(17, .regular, 19.3013, 6.7, 401)
    public static let title3 = Font._styled(15, .regular, 16.7129, 5.3, 451)
    public static let headline = Font._styled(13, .semibold, 14.1516, 4.85, 731)
    public static let body = Font._styled(13, .regular, 14.1246, 4.85, 451)
    public static let callout = Font._styled(12, .regular, 13.2161, 4.8, 481)
    public static let subheadline = Font._styled(11, .regular, 12.3076, 3.7, 481)
    public static let footnote = Font._styled(10, .regular, 11.3991, 3.6, 561)
    public static let caption = Font._styled(10, .regular, 11.3991, 3.6, 561)
    public static let caption2 = Font._styled(10, .medium, 11.4349, 3.6, 661)
    public func weight(_ w: Weight) -> Font { var c = self; c.weight = w; return c }
    public func bold() -> Font { return weight(.bold) }
    public func italic() -> Font { var c = self; c.isItalic = true; return c }
    public func monospaced() -> Font { var c = self; c.isMonospaced = true; c.design = "monospaced"; return c }
    public func design(_ d: Design) -> Font { var c = self; c.design = d.rawValue; return c }
    public func system(size: CGFloat, weight: Weight = .regular) -> Font { return Font(size: size, weight: weight) }
    public static func system(_ size: CGFloat, weight: Weight = .regular, design: Design = .default) -> Font {
        var f = Font(size: size, weight: weight); f.design = design.rawValue; return f
    }
    public static func custom(_ name: String, size: CGFloat) -> Font { return Font(name, size: size) }
    public static func == (lhs: Font, rhs: Font) -> Bool {
        return lhs.size == rhs.size && lhs.weight == rhs.weight && lhs.design == rhs.design
            && lhs.isMonospaced == rhs.isMonospaced && lhs.isItalic == rhs.isItalic
    }
}
extension Font: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(size); hasher.combine(weight); hasher.combine(design)
        hasher.combine(isMonospaced); hasher.combine(isItalic)
    }
    public var hashValue: Int { return size.hashValue }
}

extension Font {
    public enum TextStyle: String, CaseIterable, Sendable {
        case largeTitle, title, title2, title3, headline, body, callout, subheadline, footnote, caption, caption2
        public var font: Font {
            switch self {
            case .largeTitle: return .largeTitle
            case .title: return .title
            case .title2: return .title2
            case .title3: return .title3
            case .headline: return .headline
            case .body: return .body
            case .callout: return .callout
            case .subheadline: return .subheadline
            case .footnote: return .footnote
            case .caption: return .caption
            case .caption2: return .caption2
            }
        }
    }
}

// ---- alignment / edge sets / unit point ----

public struct HorizontalAlignment: Equatable {
    // Apple ABI: 8-byte @frozen (Alignment.ID). "raw" stays as the legacy label.
    public let id: Int
    public var key: AlignmentKey { return AlignmentKey(id: id) }
    public func combineExplicit<S: Sequence>(_ values: S) -> CGFloat? where S.Element == CGFloat? {
        var result: CGFloat? = nil
        for v in values { if let v = v { result = result.map { max($0, v) } ?? v } }
        return result
    }
    public var raw: String {
        switch id { case 1: return "leading"; case 2: return "trailing"; default: return "center" }
    }
    public static let leading = HorizontalAlignment(id: 1)
    public static let center = HorizontalAlignment(id: 0)
    public static let trailing = HorizontalAlignment(id: 2)
    public static let listRowSeparatorLeading = HorizontalAlignment(id: 3)
    public static let listRowSeparatorTrailing = HorizontalAlignment(id: 4)
    public init(id: Int) { self.id = id }
    public init(raw: String) { self.init(id: raw == "leading" ? 1 : (raw == "trailing" ? 2 : 0)) }
}
public struct VerticalAlignment: Equatable {
    public let id: Int
    public var key: AlignmentKey { return AlignmentKey(id: id) }
    public var raw: String {
        switch id { case 1: return "top"; case 2: return "bottom"; case 3: return "firstTextBaseline"; case 4: return "lastTextBaseline"; default: return "center" }
    }
    public static let top = VerticalAlignment(id: 1)
    public static let center = VerticalAlignment(id: 0)
    public static let bottom = VerticalAlignment(id: 2)
    public static let firstTextBaseline = VerticalAlignment(id: 3)
    public static let lastTextBaseline = VerticalAlignment(id: 4)
    public init(id: Int) { self.id = id }
    public init(raw: String) { self.init(id: raw == "top" ? 1 : (raw == "bottom" ? 2 : (raw == "firstTextBaseline" ? 3 : (raw == "lastTextBaseline" ? 4 : 0)))) }
}
public struct Alignment: Equatable {
    // Apple ABI: 16 bytes (two 8-byte Alignment.ID values).
    public let h: HorizontalAlignment
    public let v: VerticalAlignment
    public var horizontal: HorizontalAlignment { return h }
    public var vertical: VerticalAlignment { return v }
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
    public static var centerFirstTextBaseline: Alignment { return Alignment(horizontal: .center, vertical: .firstTextBaseline) }
    public static var centerLastTextBaseline: Alignment { return Alignment(horizontal: .center, vertical: .lastTextBaseline) }
    public static var leadingFirstTextBaseline: Alignment { return Alignment(horizontal: .leading, vertical: .firstTextBaseline) }
    public static var leadingLastTextBaseline: Alignment { return Alignment(horizontal: .leading, vertical: .lastTextBaseline) }
    public static var trailingFirstTextBaseline: Alignment { return Alignment(horizontal: .trailing, vertical: .firstTextBaseline) }
    public static var trailingLastTextBaseline: Alignment { return Alignment(horizontal: .trailing, vertical: .lastTextBaseline) }
}
@frozen public enum Edge: Int8, CaseIterable, Sendable {
    case top, leading, bottom, trailing
    @frozen public struct Set: OptionSet, Sendable {
        public typealias Element = Set
        public let rawValue: Int8
        @inlinable public init(rawValue: Int8) { self.rawValue = rawValue }
        public static let top = Set(rawValue: 1 << 0)
        public static let leading = Set(rawValue: 1 << 1)
        public static let bottom = Set(rawValue: 1 << 2)
        public static let trailing = Set(rawValue: 1 << 3)
        public static let all: Set = [.top, .leading, .bottom, .trailing]
        public static let horizontal: Set = [.leading, .trailing]
        public static let vertical: Set = [.top, .bottom]
        @inlinable public init(_ e: Edge) {
            switch e {
            case .top: self = .top
            case .leading: self = .leading
            case .bottom: self = .bottom
            case .trailing: self = .trailing
            }
        }
        public typealias ArrayLiteralElement = Set.Element
        public typealias RawValue = Int8
    }
    @inlinable public init?(rawValue: Int8) {
        switch rawValue {
        case 0: self = .top
        case 1: self = .leading
        case 2: self = .bottom
        case 3: self = .trailing
        default: return nil
        }
    }
    public typealias AllCases = [Edge]
    public typealias RawValue = Int8
    public static var allCases: [Edge] { [.top, .leading, .bottom, .trailing] }
    public var rawValue: Int8 {
        switch self {
        case .top: return 0
        case .leading: return 1
        case .bottom: return 2
        case .trailing: return 3
        }
    }
}
@frozen public struct EdgeInsets: Equatable, Sendable {
    public var top: CGFloat, leading: CGFloat, bottom: CGFloat, trailing: CGFloat
    @inlinable public init(top: CGFloat, leading: CGFloat, bottom: CGFloat, trailing: CGFloat) {
        self.top = top; self.leading = leading; self.bottom = bottom; self.trailing = trailing
    }
    @inlinable public init() { self.init(top: 0, leading: 0, bottom: 0, trailing: 0) }
    @usableFromInline init(_all: CGFloat) {
        self.init(top: _all, leading: _all, bottom: _all, trailing: _all)
    }
    public static let zero = EdgeInsets()
    public typealias AnimatableData = AnimatablePair<CGFloat, AnimatablePair<CGFloat, AnimatablePair<CGFloat, CGFloat>>>
    public var animatableData: AnimatableData {
        get { AnimatablePair(top, AnimatablePair(leading, AnimatablePair(bottom, trailing))) }
        set {
            top = newValue.first
            leading = newValue.second.first
            bottom = newValue.second.second.first
            trailing = newValue.second.second.second
        }
    }
}
extension EdgeInsets: Animatable {}
extension EdgeInsets: _VectorMath {}
public struct UnitPoint: Equatable, Hashable {
    public var x: CGFloat, y: CGFloat
    public func hash(into hasher: inout Hasher) { hasher.combine(x); hasher.combine(y) }
    public var hashValue: Int { return x.hashValue }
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
    public typealias AnimatableData = AnimatablePair<CGFloat, CGFloat>
    public var animatableData: AnimatableData {
        get { AnimatablePair(x, y) }
        set { x = newValue.first; y = newValue.second }
    }
}
extension UnitPoint: Animatable {}

// ---- Animations / transitions ----

public struct Animation: Equatable {
    public enum Kind: String { case linear, easeIn, easeOut, easeInOut, spring, `default` }
    public var kind: Kind
    public var duration: Double
    public init(_ kind: Kind, duration: Double = 0.35) { self.kind = kind; self.duration = duration }
    public static let `default` = Animation(.default)
    public static let linear = Animation(.linear, duration: 0.25)
    public static let easeIn = Animation(.easeIn, duration: 0.25)
    public static let easeOut = Animation(.easeOut, duration: 0.25)
    public static let easeInOut = Animation(.easeInOut, duration: 0.25)
    public static let spring = Animation(.spring, duration: 0.5)
    public func speed(_ s: Double) -> Animation { return Animation(kind, duration: duration / s) }
    public func delay(_ d: Double) -> Animation { return Animation(kind, duration: duration + d) }
    public func repeatCount(_ n: Int, autoreverses: Bool = true) -> Animation { return self }
    public func repeatForever(autoreverses: Bool = true) -> Animation { return self }
    public func logicallyComplete(after duration: TimeInterval) -> Animation { return self }
    public var label: String { return "\(kind.rawValue):\(duration)" }
    public static func interpolatingSpring(_ spring: Spring, initialVelocity: Double = 0.0) -> Animation { return .spring }
    public static func interpolatingSpring(mass: Double = 1.0, stiffness: Double, damping: Double, initialVelocity: Double = 0.0) -> Animation { return .spring }
    public static func interpolatingSpring(duration: TimeInterval = 0.5, bounce: Double = 0.0, initialVelocity: Double = 0.0) -> Animation { return .spring }
    public static var interpolatingSpring: Animation { return .spring }
    public static func interactiveSpring(response: Double = 0.15, dampingFraction: Double = 0.86, blendDuration: TimeInterval = 0.25) -> Animation { return .spring }
    public static var interactiveSpring: Animation { return .spring }
    public static func interactiveSpring(duration: TimeInterval = 0.15, extraBounce: Double = 0.0, blendDuration: TimeInterval = 0.25) -> Animation { return .spring }
    public static var smooth: Animation { return .easeInOut }
    public static func smooth(duration: TimeInterval = 0.5, extraBounce: Double = 0.0) -> Animation { return .easeInOut }
    public static var snappy: Animation { return .spring }
    public static func snappy(duration: TimeInterval = 0.5, extraBounce: Double = 0.0) -> Animation { return .spring }
    public static var bouncy: Animation { return .spring }
    public static func bouncy(duration: TimeInterval = 0.5, extraBounce: Double = 0.0) -> Animation { return .spring }
    public static func timingCurve(_ p1x: Double, _ p1y: Double, _ p2x: Double, _ p2y: Double, duration: TimeInterval = 0.35) -> Animation { return Animation(.easeInOut, duration: duration) }
    public static func timingCurve(_ curve: UnitCurve, duration: TimeInterval) -> Animation { return Animation(.easeInOut, duration: duration) }
    public static func spring(_ spring: Spring, blendDuration: TimeInterval = 0) -> Animation { return .spring }
    public var base: any CustomAnimation { return _DefaultAnimationBase(kind: kind.rawValue, duration: duration) }
}
struct _DefaultAnimationBase: CustomAnimation {
    var kind: String
    var duration: Double
    func animate<V: VectorArithmetic>(value: V, time: Double, context: inout AnimationContext<V>) -> V? { return nil }
    func hash(into hasher: inout Hasher) { hasher.combine(kind); hasher.combine(duration) }
    static func == (a: _DefaultAnimationBase, b: _DefaultAnimationBase) -> Bool { return a.kind == b.kind && a.duration == b.duration }
}
extension Animation: Hashable {
    public func hash(into hasher: inout Hasher) { hasher.combine(kind.rawValue); hasher.combine(duration) }
    public var hashValue: Int { return kind.rawValue.hashValue }
}
extension Animation: Sendable {}

public var _dwCurrentAnimation: Animation? = nil
public func withAnimation<Result>(_ animation: Animation? = .default, _ body: () throws -> Result) rethrows -> Result {
    let prev = _dwCurrentAnimation
    _dwCurrentAnimation = animation
    defer { _dwCurrentAnimation = prev }
    return try body()
}
public var _dwCurrentTransaction: Transaction = Transaction()

public struct AnyTransition {
    public var name: String
    public init(name: String) { self.name = name }
    public static let identity = AnyTransition(name: "identity")
    public static let opacity = AnyTransition(name: "opacity")
    public static let slide = AnyTransition(name: "slide")
    public static let scale = AnyTransition(name: "scale")
    public static let `default` = AnyTransition(name: "opacity")
    public static func move(edge: Edge) -> AnyTransition { return AnyTransition(name: "move(edge:\(edge))") }
    public static func asymmetric(insertion: AnyTransition, removal: AnyTransition) -> AnyTransition {
        return AnyTransition(name: "asymmetric(\(insertion.name)&\(removal.name))")
    }
    public func combined(with other: AnyTransition) -> AnyTransition { return AnyTransition(name: name + "+" + other.name) }
    public func animation(_ a: Animation?) -> AnyTransition { return self }
}

// MARK: - Property wrappers

var _dwStateCaptureActive: Bool = false
var _dwStateCaptureIndex: Int = 0
var _dwStateStore: [Int: Any] = [:]
var _dwEnvObjects: [ObjectIdentifier: AnyObject] = [:]

@propertyWrapper
public struct State<Value> {
    private var storage: Box<Value>
    public init(wrappedValue value: Value) {
        if _dwStateCaptureActive {
            let idx = _dwStateCaptureIndex
            _dwStateCaptureIndex += 1
            if let existing = _dwStateStore[idx] as? Box<Value> {
                self.storage = existing
                return
            }
            let b = Box(value)
            _dwStateStore[idx] = b
            self.storage = b
        } else {
            self.storage = Box(value)
        }
    }
    public init(initialValue value: Value) {
        if _dwStateCaptureActive {
            let idx = _dwStateCaptureIndex
            _dwStateCaptureIndex += 1
            if let existing = _dwStateStore[idx] as? Box<Value> {
                self.storage = existing
                return
            }
            let b = Box(value)
            _dwStateStore[idx] = b
            self.storage = b
        } else {
            self.storage = Box(value)
        }
    }
    public var wrappedValue: Value {
        get { return storage.value }
        nonmutating set { storage.value = newValue }
    }
    public var projectedValue: Binding<Value> {
        return Binding(get: { self.storage.value }, set: { self.storage.value = $0 })
    }
    final class Box<V> { var value: V; init(_ v: V) { value = v } }
}

@propertyWrapper @dynamicMemberLookup
public struct Binding<Value> {
    private let getter: () -> Value
    private let setter: (Value) -> Void
    public init(get: @escaping () -> Value, set: @escaping (Value) -> Void) {
        self.getter = get; self.setter = set
    }
    public init(projectedValue: Binding<Value>) {
        self.getter = projectedValue.getter; self.setter = projectedValue.setter
    }
    public var wrappedValue: Value {
        get { return getter() }
        nonmutating set { setter(newValue) }
    }
    public var projectedValue: Binding<Value> { return self }
    public static func constant(_ value: Value) -> Binding<Value> {
        return Binding(get: { value }, set: { _ in })
    }
    public func animation(_ a: Animation? = .default) -> Binding<Value> { return self }
    public subscript<Subject>(dynamicMember keyPath: WritableKeyPath<Value, Subject>) -> Binding<Subject> {
        return Binding<Subject>(get: { self.wrappedValue[keyPath: keyPath] }, set: { self.wrappedValue[keyPath: keyPath] = $0 })
    }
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

@propertyWrapper
@frozen
public struct ObservedObject<ObjectType: ObservableObject> {
    // Apple ABI (@frozen SwiftUICore.ObservedObject): `_seed: Int` at +0, the
    // observed object at +8 (16 bytes total).  Clients compiled against the
    // Apple swiftinterface return/consume 16 bytes (rax:rdx), so the field
    // order and the total size must match exactly.
    @usableFromInline internal var _seed: Int = 0
    @usableFromInline internal let obj: ObjectType
    public init(wrappedValue: ObjectType) { self.obj = wrappedValue }
    public init(initialValue: ObjectType) { self.obj = initialValue }
    public var wrappedValue: ObjectType { return obj }
    public var projectedValue: Wrapper { return Wrapper(obj: obj) }
    @dynamicMemberLookup public struct Wrapper {
        let obj: ObjectType
        public subscript<Subject>(dynamicMember keyPath: ReferenceWritableKeyPath<ObjectType, Subject>) -> Binding<Subject> {
            return Binding(get: { self.obj[keyPath: keyPath] }, set: { self.obj[keyPath: keyPath] = $0 })
        }
        public subscript<Subject>(dynamicMember keyPath: ReferenceWritableKeyPath<ObjectType, Subject?>) -> Binding<Subject?> {
            return Binding(get: { self.obj[keyPath: keyPath] }, set: { self.obj[keyPath: keyPath] = $0 })
        }
    }
}

public protocol EnvironmentKey {
    associatedtype Value
    static var defaultValue: Value { get }
    static func _valuesEqual(_ lhs: Self.Value, _ rhs: Self.Value) -> Bool
}

@propertyWrapper
public struct Environment<Value> {
    private let keyPath: KeyPath<EnvironmentValues, Value>?
    private let constant: Value?
    public init(_ keyPath: KeyPath<EnvironmentValues, Value>) { self.keyPath = keyPath; self.constant = nil }
    public init(_ keyPath: KeyPath<EnvironmentValues, Value>, default: Value) { self.keyPath = keyPath; self.constant = nil }
    public init(wrappedValue: Value) { self.keyPath = nil; self.constant = wrappedValue }
    public var wrappedValue: Value {
        if let c = constant { return c }
        return EnvironmentValues.current[keyPath: keyPath!]
    }
}

public struct EnvironmentValues {
    public static var current = EnvironmentValues()
    public var _dummyInt: Int = 0
    public var colorScheme: ColorScheme = .light
    public var locale: Locale = Locale(identifier: "en_US")
    public var calendar: Calendar = Calendar(identifier: "gregorian")
    public var horizontalSizeClass: UserInterfaceSizeClass? = .regular
    public var verticalSizeClass: UserInterfaceSizeClass? = .regular
    public var dismissAction: () -> Void = {}
    public var editMode: Int = 0
    public var isEnabled: Bool = true
    public var lineSpacing: CGFloat = 0
    public var accessibilityReduceMotion: Bool = false
    public var controlSize: ControlSize = .regular
    @usableFromInline var _font: Font? = nil
    @usableFromInline var foregroundColor: Color? = nil
    public var openWindowHandler: ((String, Any?) -> Void)? = nil
    public var allowedDynamicRange: Image.DynamicRange? = nil
    public var isLuminanceReduced: Bool = false
    public var openURLHandler: ((String) -> Bool)? = nil
    public var dismissHandler: (() -> Void)? = nil
    public var preferredColorScheme: ColorScheme? = nil
    public var dynamicTypeSize: DynamicTypeSize = .large
    public var layoutDirection: LayoutDirection = .leftToRight
    public var redactionReasons: RedactionReasons = []
    public var backgroundMaterial: Material? = nil
    public var materialActiveAppearance: MaterialActiveAppearance = .automatic
    public var symbolRenderingMode: SymbolRenderingMode? = nil
    public var multilineTextAlignment: TextAlignment = .leading
    public var truncationMode: Text.TruncationMode = .tail
    public var allowsTightening: Bool = true
    public var minimumScaleFactor: CGFloat = 1.0
    public var textCase: Text.Case? = nil
    public var lineLimit: Int? = nil
    public var backgroundProminence: BackgroundProminence = .standard
    public var backgroundStyle: AnyShapeStyle? = nil
    public var appearsActive: Bool = true
    public var sizeCategory: ContentSizeCategory = .large
    public var headerProminence: Prominence = .standard
    public var symbolVariants: SymbolVariants = .none
    public var contentTransition: ContentTransition = .identity
    public var contentTransitionAddsDrawingGroup: Bool = false
    public var imageScale: Image.Scale = .medium
    public var displayScale: CGFloat = 2.0
    public var pixelLength: CGFloat = 0.5
    public var legibilityWeight: LegibilityWeight? = nil
    public var timeZone: TimeZone = TimeZone.current
    public var controlActiveState: ControlActiveState = .key
    public var accessibilityEnabled: Bool = true
    public var accessibilityDifferentiateWithoutColor: Bool = false
    public var accessibilityReduceTransparency: Bool = false
    public var accessibilityInvertColors: Bool = false
    public var accessibilityShowButtonShapes: Bool = false
    public var accessibilityDimFlashingLights: Bool = false
    public var accessibilityPlayAnimatedImages: Bool = false
    public var accessibilityPrefersHeadAnchorAlternative: Bool = false
    public var colorSchemeContrast: ColorSchemeContrast = .standard
    public var accessibilityLargeContentViewerEnabled: Bool = true
    public var accessibilityVoiceOverEnabled: Bool = false
    public var accessibilitySwitchControlEnabled: Bool = false
    public var accessibilityAssistiveAccessEnabled: Bool = false
    public var accessibilityQuickActionsEnabled: Bool = true
    public var supportsMultipleWindows: Bool = true
    public var dismiss: DismissAction = DismissAction(handler: {})
    public var isPresented: Bool = true
    public var openWindow: OpenWindowAction = OpenWindowAction()
    public var newDocument: NewDocumentAction = NewDocumentAction()
    public var openDocument: OpenDocumentAction = OpenDocumentAction()
    public var menuOrder: MenuOrder = .automatic
    public var isSceneCaptured: Bool = false
    public var springLoadingBehavior: SpringLoadingBehavior = .automatic
    public var tabBarPlacement: TabBarPlacement? = nil
    public var scenePhase: ScenePhase = .active
    public var defaultMinListRowHeight: CGFloat = 24
    public var defaultMinListHeaderHeight: CGFloat? = nil
    public var presentationMode: Binding<PresentationMode> = Binding.constant(PresentationMode(isPresented: Binding.constant(false)))
    public var pushWindow: PushWindowAction = PushWindowAction()
    public var refresh: RefreshAction? = nil
    public var isHoverEffectEnabled: Bool = true
    public var sidebarRowSize: SidebarRowSize = .medium
    public var verticalScrollIndicatorVisibility: ScrollIndicatorVisibility = .automatic
    public var horizontalScrollIndicatorVisibility: ScrollIndicatorVisibility = .automatic
    public var isScrollEnabled: Bool = true
    public var scrollDismissesKeyboardMode: ScrollDismissesKeyboardMode = .automatic
    public var verticalScrollBounceBehavior: ScrollBounceBehavior = .automatic
    public var horizontalScrollBounceBehavior: ScrollBounceBehavior = .automatic
    public var isSearching: Bool = false
    public var dismissSearch: DismissSearchAction = DismissSearchAction()
    public var searchSuggestionsPlacement: SearchSuggestionsPlacement = .automatic
    public var documentConfiguration: DocumentConfiguration? = nil
    public var openSettings: OpenSettingsAction = OpenSettingsAction()
    public var resetFocus: ResetFocusAction = ResetFocusAction()
    public var defaultWheelPickerItemHeight: CGFloat = 22
    public var preferredPencilDoubleTapAction: PencilPreferredAction = .ignore
    public var preferredPencilSqueezeAction: PencilPreferredAction = .ignore
    public var isUserAuthenticationEnabled: Bool = false
    public var textSelectionAffinity: TextSelectionAffinity = .automatic
    public var menuIndicatorVisibility: Visibility = .automatic
    public var keyboardShortcut: KeyboardShortcut? = nil
    public var autocorrectionDisabled: Bool = false
    public var toolbarLabelStyle: ToolbarLabelStyle? = nil
    public var buttonRepeatBehavior: ButtonRepeatBehavior = .automatic
    public var isFocusEffectEnabled: Bool = true
    public var isFocused: Bool = false
    public var labelsVisibility: Visibility = .automatic
    public var dismissWindow: DismissWindowAction = DismissWindowAction()
    public var rename: RenameAction? = nil
    public var badgeProminence: BadgeProminence = .standard
    public var undoManager: AnyObject? = nil
    public var _dwObservables: [ObjectIdentifier: AnyObject] = [:]
    var _dwEnvKeyStore: [ObjectIdentifier: Any] = [:]
    public init() {}
    public subscript<T: AnyObject & Observation.Observable>(objectType: T.Type) -> T? {
        get { return _dwObservables[ObjectIdentifier(objectType)] as? T }
        set { _dwObservables[ObjectIdentifier(objectType)] = newValue }
    }
    public subscript<K: EnvironmentKey>(key: K.Type) -> K.Value {
        get { return (_dwEnvKeyStore[ObjectIdentifier(key)] as? K.Value) ?? K.defaultValue }
        set { _dwEnvKeyStore[ObjectIdentifier(key)] = newValue }
    }
    func _dwObservable<T: AnyObject>(_ t: T.Type) -> AnyObject? { return _dwObservables[ObjectIdentifier(t)] }
}
extension EnvironmentValues: CustomStringConvertible {
    public var description: String { return "EnvironmentValues()" }
}
public enum ColorScheme: String, CaseIterable { case light, dark
    public static var allCases: [ColorScheme] { return [.light, .dark] } }
extension ColorScheme: Equatable {
    public static func == (lhs: ColorScheme, rhs: ColorScheme) -> Bool { return lhs.rawValue == rhs.rawValue }
}
extension ColorScheme: Hashable {
    public func hash(into hasher: inout Hasher) { hasher.combine(rawValue) }
    public var hashValue: Int { return rawValue.hashValue }
}
public enum UserInterfaceSizeClass: String, CaseIterable { case compact, regular
    public static var allCases: [UserInterfaceSizeClass] { return [.compact, .regular] } }
extension UserInterfaceSizeClass: Equatable {
    public static func == (lhs: UserInterfaceSizeClass, rhs: UserInterfaceSizeClass) -> Bool { return lhs.rawValue == rhs.rawValue }
}
extension UserInterfaceSizeClass: Hashable {
    public func hash(into hasher: inout Hasher) { hasher.combine(rawValue) }
    public var hashValue: Int { return rawValue.hashValue }
}

public struct EnvironmentObject<ObjectType: ObservableObject>: DynamicProperty {
    @dynamicMemberLookup public struct Wrapper {
        let root: ObjectType
        public subscript<Subject>(dynamicMember keyPath: ReferenceWritableKeyPath<ObjectType, Subject>) -> Binding<Subject> {
            return Binding(get: { self.root[keyPath: keyPath] }, set: { self.root[keyPath: keyPath] = $0 })
        }
    }
    private var obj: ObjectType?
    public init() { self.obj = nil }
    public init(wrappedValue: ObjectType) { self.obj = wrappedValue }
    public var wrappedValue: ObjectType {
        guard let o = obj else { fatalError("No ObservableObject of type \(ObjectType.self) found") }
        return o
    }
    public var projectedValue: EnvironmentObject<ObjectType>.Wrapper {
        return EnvironmentObject<ObjectType>.Wrapper(root: wrappedValue)
    }
    public static subscript<T: ObservableObject>(
        _enclosingInstance instance: T,
        wrapped wrappedKeyPath: ReferenceWritableKeyPath<T, ObjectType>,
        storage storageKeyPath: ReferenceWritableKeyPath<T, EnvironmentObject<ObjectType>>
    ) -> ObjectType {
        return instance[keyPath: storageKeyPath].wrappedValue
    }
}

public protocol DynamicProperty {}

final class _BoxValue<V> { var value: V; init(_ v: V) { value = v } }

@propertyWrapper
public struct AppStorage<Value> {
    private let key: String
    private let box: _BoxValue<Value>
    public init(wrappedValue: Value, _ key: String) {
        self.key = key
        self.box = _BoxValue(wrappedValue)
    }
    public var wrappedValue: Value {
        get { return box.value }
        nonmutating set { box.value = newValue }
    }
    public var projectedValue: Binding<Value> {
        return Binding(get: { self.box.value }, set: { self.box.value = $0 })
    }
}

@propertyWrapper
public struct FocusState<Value: Hashable> {
    public struct Binding {
        private let getter: () -> Value
        private let setter: (Value) -> Void
        public init(get: @escaping () -> Value, set: @escaping (Value) -> Void) { self.getter = get; self.setter = set }
        public var wrappedValue: Value {
            get { return getter() }
            nonmutating set { setter(newValue) }
        }
        public var projectedValue: FocusState<Value>.Binding { return self }
    }
    private let box: _BoxValue<Value?>
    public init(wrappedValue: Value) { self.box = _BoxValue(wrappedValue) }
    public init() where Value == Bool { self.box = _BoxValue(false as? Value) }
    public init<T>() where Value == T?, T: Hashable { self.box = _BoxValue(nil) }
    public var wrappedValue: Value {
        get { return box.value! }
        nonmutating set { box.value = newValue }
    }
    public var projectedValue: FocusState<Value>.Binding {
        return FocusState<Value>.Binding(get: { self.box.value! }, set: { self.box.value = $0 })
    }
}

// MARK: - ViewModifier

public struct _ViewModifierContent: View, _SwiftUIViewNode {
    let node: _VNode
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { return node }
}

@preconcurrency public protocol ViewModifier {
    associatedtype Body: View
    typealias Content = _ViewModifierContent
    @ViewBuilder func body(content: Self.Content) -> Self.Body
}
extension ViewModifier where Self.Body == Never {
    public func body(content: Self.Content) -> Self.Body { fatalError() }
}

@frozen public struct ModifiedContent<Content, Modifier> {
    public var content: Content
    public var modifier: Modifier
    @inlinable public init(content: Content, modifier: Modifier) {
        self.content = content
        self.modifier = modifier
    }
}
extension ModifiedContent: _SwiftUIViewNode where Content: View, Modifier: ViewModifier {
    public typealias Body = Never
    public var body: ModifiedContent<Content, Modifier>.Body { fatalError() }
    func _makeNode() -> _VNode {
        if let m = modifier as? _SwiftUIModifierNode { return m._makeModNode { _renderAny(content) } }
        let inner = _renderAny(content)
        let vc = _ViewModifierContent(node: inner)
        return _renderAny(modifier.body(content: vc))
    }
}
extension ModifiedContent: View where Content: View, Modifier: ViewModifier {}

extension View {
    // Keep the Apple macOS-14 exported mangle (`View.modifier<A>(_:)` with a
    // `ViewModifier` constraint) so our-SDK binaries only reference symbols the
    // real macOS exports. The unconstrained overload used by the Apple-ABI client
    // is provided in SwiftUIAppleOverloads.swift.
    @_alwaysEmitIntoClient public func modifier<T: ViewModifier>(_ modifier: T) -> ModifiedContent<Self, T> {
        return ModifiedContent(content: self, modifier: modifier)
    }
}

// MARK: - PreferenceKey

public protocol PreferenceKey {
    associatedtype Value
    static var defaultValue: Value { get }
    static func reduce(value: inout Value, nextValue: () -> Value)
    static var _includesRemovedValues: Bool { get }
    static var _isReadableByHost: Bool { get }
}


public struct _PreferenceWritingModifier<Key: PreferenceKey>: ViewModifier {
    public let value: Key.Value
    public init(value: Key.Value) { self.value = value }
    public func body(content: _ViewModifierContent) -> some View {
        return _ModifiedView(content, _Mod(name: "preference",
            args: ["key": "\(Key.self)"],
            prefKey: "\(Key.self)", prefValue: value, prefDefault: Key.defaultValue,
            prefReducer: { acc, next in
                var v = acc as! Key.Value
                Key.reduce(value: &v, nextValue: { next as! Key.Value })
                acc = v
            }))
    }
}
public struct _PreferenceReadingModifier<Key: PreferenceKey>: ViewModifier {
    public let action: (Key.Value) -> Void
    public init(action: @escaping (Key.Value) -> Void) { self.action = action }
    public func body(content: _ViewModifierContent) -> some View {
        return _ModifiedView(content, _Mod(name: "onPreferenceChange",
            args: ["key": "\(Key.self)"],
            prefKey: "\(Key.self)", prefDefault: Key.defaultValue,
            prefAction: { v in if let vv = v as? Key.Value { self.action(vv) } }))
    }
}

extension View {
    public func preference<K: PreferenceKey>(key: K.Type = K.self, value: K.Value) -> some View {
        return modifier(_PreferenceWritingModifier<K>(value: value))
    }
    public func onPreferenceChange<K: PreferenceKey>(_ key: K.Type = K.self, perform action: @escaping (K.Value) -> Void) -> some View {
        return modifier(_PreferenceReadingModifier<K>(action: action))
    }
    public func backgroundPreferenceValue<K: PreferenceKey, V: View>(_ key: K.Type = K.self, @ViewBuilder _ transform: @escaping (K.Value) -> V) -> some View {
        var m = _Mod(name: "backgroundPreferenceValue", args: ["key": "\(K.self)", "align": "center/center"])
        m.prefKey = "\(K.self)"; m.prefDefault = K.defaultValue
        m.prefTransform = { acc, v in acc = _renderAny(transform(v as! K.Value)) }
        return _ModifiedView(self, m)
    }
    public func overlayPreferenceValue<K: PreferenceKey, V: View>(_ key: K.Type = K.self, @ViewBuilder _ transform: @escaping (K.Value) -> V) -> some View {
        var m = _Mod(name: "overlayPreferenceValue", args: ["key": "\(K.self)", "align": "center/center"])
        m.prefKey = "\(K.self)"; m.prefDefault = K.defaultValue
        m.prefTransform = { acc, v in acc = _renderAny(transform(v as! K.Value)) }
        return _ModifiedView(self, m)
    }
}

// MARK: - ViewBuilder

@resultBuilder
public struct ViewBuilder {
    @_alwaysEmitIntoClient public static func buildBlock() -> EmptyView { return EmptyView() }
    @_alwaysEmitIntoClient public static func buildBlock<Content: View>(_ content: Content) -> Content { return content }
    @_alwaysEmitIntoClient public static func buildBlock<C0: View, C1: View>(_ c0: C0, _ c1: C1) -> TupleView<(C0, C1)> {
        let c = (c0, c1); return TupleView(c)
    }
    @_alwaysEmitIntoClient public static func buildBlock<C0: View, C1: View, C2: View>(_ c0: C0, _ c1: C1, _ c2: C2) -> TupleView<(C0, C1, C2)> {
        let c = (c0, c1, c2); return TupleView(c)
    }
    @_alwaysEmitIntoClient public static func buildBlock<C0: View, C1: View, C2: View, C3: View>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3) -> TupleView<(C0, C1, C2, C3)> {
        let c = (c0, c1, c2, c3); return TupleView(c)
    }
    @_alwaysEmitIntoClient public static func buildBlock<C0: View, C1: View, C2: View, C3: View, C4: View>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4) -> TupleView<(C0, C1, C2, C3, C4)> {
        let c = (c0, c1, c2, c3, c4); return TupleView(c)
    }
    @_alwaysEmitIntoClient public static func buildBlock<C0: View, C1: View, C2: View, C3: View, C4: View, C5: View>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5) -> TupleView<(C0, C1, C2, C3, C4, C5)> {
        let c = (c0, c1, c2, c3, c4, c5); return TupleView(c)
    }
    @_alwaysEmitIntoClient public static func buildBlock<C0: View, C1: View, C2: View, C3: View, C4: View, C5: View, C6: View>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6) -> TupleView<(C0, C1, C2, C3, C4, C5, C6)> {
        let c = (c0, c1, c2, c3, c4, c5, c6); return TupleView(c)
    }
    @_alwaysEmitIntoClient public static func buildBlock<C0: View, C1: View, C2: View, C3: View, C4: View, C5: View, C6: View, C7: View>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7) -> TupleView<(C0, C1, C2, C3, C4, C5, C6, C7)> {
        let c = (c0, c1, c2, c3, c4, c5, c6, c7); return TupleView(c)
    }
    @_alwaysEmitIntoClient public static func buildBlock<C0: View, C1: View, C2: View, C3: View, C4: View, C5: View, C6: View, C7: View, C8: View>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7, _ c8: C8) -> TupleView<(C0, C1, C2, C3, C4, C5, C6, C7, C8)> {
        let c = (c0, c1, c2, c3, c4, c5, c6, c7, c8); return TupleView(c)
    }
    @_alwaysEmitIntoClient public static func buildBlock<C0: View, C1: View, C2: View, C3: View, C4: View, C5: View, C6: View, C7: View, C8: View, C9: View>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7, _ c8: C8, _ c9: C9) -> TupleView<(C0, C1, C2, C3, C4, C5, C6, C7, C8, C9)> {
        let c = (c0, c1, c2, c3, c4, c5, c6, c7, c8, c9); return TupleView(c)
    }
    @_disfavoredOverload @_alwaysEmitIntoClient public static func buildBlock<each Content>(_ content: repeat each Content) -> TupleView<(repeat each Content)> where repeat each Content: View {
        return TupleView((repeat each content))
    }
    @_alwaysEmitIntoClient public static func buildEither<TrueContent: View, FalseContent: View>(first: TrueContent) -> _ConditionalContent<TrueContent, FalseContent> {
        return _ConditionalContent(_storage: .trueContent(first))
    }
    @_alwaysEmitIntoClient public static func buildEither<TrueContent: View, FalseContent: View>(second: FalseContent) -> _ConditionalContent<TrueContent, FalseContent> {
        return _ConditionalContent(_storage: .falseContent(second))
    }
    @_alwaysEmitIntoClient public static func buildIf<Content: View>(_ content: Content?) -> Content? { return content }
    @_alwaysEmitIntoClient public static func buildOptional<Content: View>(_ content: Content?) -> Content? { return content }
    @_alwaysEmitIntoClient public static func buildLimitedAvailability<Content: View>(_ content: Content) -> AnyView { return AnyView(content) }
    @_alwaysEmitIntoClient public static func buildExpression<Content: View>(_ expression: Content) -> Content { return expression }
    @_alwaysEmitIntoClient public static func buildArray<Content: View>(_ components: [Content]) -> _ArrayContent<Content> {
        return _ArrayContent(components: components)
    }
}

public struct _ArrayContent<Content: View>: View, _SwiftUIViewNode {
    public let components: [Content]
    public init(components: [Content]) { self.components = components }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Group")
        for c in components { n.add(_renderAny(c)) }
        return n
    }
}

@frozen public struct TupleView<T>: View, _SwiftUIViewNode {
    public var value: T
    @inlinable public init(_ value: T) { self.value = value }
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
    if let opt = v as? OptionalProtocol {
        if let inner = opt.unwrapped { _appendAny(inner, to: node) }
        return
    }
    if let s = v as? any Shape { node.add(_makeShapeNode(s)); return }
    if let n = v as? _SwiftUIViewNode { node.add(n._makeNode()); return }
    if let view = v as? any View { node.add(_renderAny(view)); return }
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

@frozen public struct _ConditionalContent<TrueContent, FalseContent> {
    @frozen public enum Storage { case trueContent(TrueContent); case falseContent(FalseContent) }
    public let storage: Storage
}
extension _ConditionalContent where TrueContent: View, FalseContent: View {
    @_alwaysEmitIntoClient public init(_storage: Storage) { self.storage = _storage }
    @usableFromInline init(storage: Storage) { self.storage = storage }
}
extension _ConditionalContent: View where TrueContent: View, FalseContent: View {
    public var body: Never { fatalError() }
}
extension _ConditionalContent: _SwiftUIViewNode where TrueContent: View, FalseContent: View {
    func _makeNode() -> _VNode {
        let node = _VNode(kind: "Group")
        switch storage {
        case .trueContent(let v): node.add(_renderAny(v))
        case .falseContent(let v): node.add(_renderAny(v))
        }
        return node
    }
}

// MARK: - Path / Shape

@frozen public struct Path: Equatable, LosslessStringConvertible, @unchecked Sendable {
    @frozen public enum Element: Equatable {
        case move(to: CGPoint)
        case line(to: CGPoint)
        case quadCurve(to: CGPoint, control: CGPoint)
        case curve(to: CGPoint, control1: CGPoint, control2: CGPoint)
        case closeSubpath
        public static func == (a: Path.Element, b: Path.Element) -> Bool {
            switch (a, b) {
            case (.move(to: let x), .move(to: let y)): return x == y
            case (.line(to: let x), .line(to: let y)): return x == y
            case (.quadCurve(to: let p, control: let c), .quadCurve(to: let q, control: let d)): return p == q && c == d
            case (.curve(to: let p, control1: let c1, control2: let c2), .curve(to: let q, control1: let d1, control2: let d2)):
                return p == q && c1 == d1 && c2 == d2
            case (.closeSubpath, .closeSubpath): return true
            default: return false
            }
        }
    }
    public var elements: [Element] = []
    public init() {}
    public init(_ callback: (inout Path) -> ()) {
        var p = Path()
        callback(&p)
        self = p
    }
    public init?(_ string: String) { return nil }
    public var description: String { return "Path(elements: \(elements.count))" }
    public init(_ rect: CGRect) {
        addRect(rect)
    }
    public init(roundedRect rect: CGRect, cornerSize: CGSize, style: RoundedCornerStyle = .continuous) {
        addRoundedRect(in: rect, cornerSize: cornerSize, style: style)
    }
    public init(roundedRect rect: CGRect, cornerRadius: CGFloat, style: RoundedCornerStyle = .continuous) {
        addRoundedRect(in: rect, cornerSize: CGSize(width: cornerRadius, height: cornerRadius), style: style)
    }
    public init(ellipseIn rect: CGRect) {
        addEllipse(in: rect)
    }
    public init(_ rect: CGRect, cornerSize: CGSize) {
        addRoundedRect(in: rect, cornerSize: cornerSize)
    }
    public mutating func move(to end: CGPoint) { elements.append(.move(to: end)) }
    public mutating func addLine(to end: CGPoint) { elements.append(.line(to: end)) }
    public mutating func addQuadCurve(to end: CGPoint, control: CGPoint) { elements.append(.quadCurve(to: end, control: control)) }
    public mutating func addCurve(to end: CGPoint, control1: CGPoint, control2: CGPoint) { elements.append(.curve(to: end, control1: control1, control2: control2)) }
    public mutating func closeSubpath() { elements.append(.closeSubpath) }
    public mutating func addRect(_ rect: CGRect, transform: CGAffineTransform = .identity) {
        move(to: CGPoint(x: rect.minX, y: rect.minY))
        addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        closeSubpath()
    }
    public mutating func addEllipse(in rect: CGRect, transform: CGAffineTransform = .identity) {
        let cx = rect.midX, cy = rect.midY
        let rx = rect.size.width / 2, ry = rect.size.height / 2
        let k: CGFloat = 0.5522847498
        move(to: CGPoint(x: cx + rx, y: cy))
        addCurve(to: CGPoint(x: cx, y: cy + ry), control1: CGPoint(x: cx + rx, y: cy + ry * k), control2: CGPoint(x: cx + rx * k, y: cy + ry))
        addCurve(to: CGPoint(x: cx - rx, y: cy), control1: CGPoint(x: cx - rx * k, y: cy + ry), control2: CGPoint(x: cx - rx, y: cy + ry * k))
        addCurve(to: CGPoint(x: cx, y: cy - ry), control1: CGPoint(x: cx - rx, y: cy - ry * k), control2: CGPoint(x: cx - rx * k, y: cy - ry))
        addCurve(to: CGPoint(x: cx + rx, y: cy), control1: CGPoint(x: cx + rx * k, y: cy - ry), control2: CGPoint(x: cx + rx, y: cy - ry * k))
        closeSubpath()
    }
    public mutating func addRoundedRect(in rect: CGRect, cornerSize: CGSize, style: RoundedCornerStyle = .continuous, transform: CGAffineTransform = .identity) {
        if style == .continuous && cornerSize.width > 0 && cornerSize.height > 0 {
            addSquircle(in: rect, cornerSize: cornerSize)
            return
        }
        let rx = min(cornerSize.width, rect.size.width / 2)
        let ry = min(cornerSize.height, rect.size.height / 2)
        let k: CGFloat = 0.5522847498
        move(to: CGPoint(x: rect.minX + rx, y: rect.minY))
        addLine(to: CGPoint(x: rect.maxX - rx, y: rect.minY))
        addCurve(to: CGPoint(x: rect.maxX, y: rect.minY + ry), control1: CGPoint(x: rect.maxX - rx + rx * k, y: rect.minY), control2: CGPoint(x: rect.maxX, y: rect.minY + ry - ry * k))
        addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - ry))
        addCurve(to: CGPoint(x: rect.maxX - rx, y: rect.maxY), control1: CGPoint(x: rect.maxX, y: rect.maxY - ry + ry * k), control2: CGPoint(x: rect.maxX - rx + rx * k, y: rect.maxY))
        addLine(to: CGPoint(x: rect.minX + rx, y: rect.maxY))
        addCurve(to: CGPoint(x: rect.minX, y: rect.maxY - ry), control1: CGPoint(x: rect.minX + rx - rx * k, y: rect.maxY), control2: CGPoint(x: rect.minX, y: rect.maxY - ry + ry * k))
        addLine(to: CGPoint(x: rect.minX, y: rect.minY + ry))
        addCurve(to: CGPoint(x: rect.minX + rx, y: rect.minY), control1: CGPoint(x: rect.minX, y: rect.minY + ry - ry * k), control2: CGPoint(x: rect.minX + rx - rx * k, y: rect.minY))
        closeSubpath()
    }
    /// Apple continuous (squircle) rounded rect: superellipse corners with
    /// exponent 2.6 and effective corner size 1.25*r (calibrated against the
    /// real macOS SwiftUI golden).  Sampled as a polygon with 24 segments per
    /// corner.
    public mutating func addSquircle(in rect: CGRect, cornerSize: CGSize) {
        let rx = min(cornerSize.width, rect.size.width / 2)
        let ry = min(cornerSize.height, rect.size.height / 2)
        let ex = rx * 1.25, ey = ry * 1.25
        let n = 2.6
        func corner(_ cx: CGFloat, _ cy: CGFloat, _ sx: CGFloat, _ sy: CGFloat, _ rev: Bool) -> [CGPoint] {
            var pts: [CGPoint] = []
            let steps = 24
            for i in 0...steps {
                let t = CGFloat(i) / CGFloat(steps)
                let ang = (rev ? (1 - t) : t) * (.pi / 2)
                // superellipse point: x = ex * cos^(2/n), y = ey * sin^(2/n)
                let c = max(0, cos(ang)), s = max(0, sin(ang))
                let px = cx + sx * ex * pow(c, 2.0 / n)
                let py = cy + sy * ey * pow(s, 2.0 / n)
                pts.append(CGPoint(x: px, y: py))
            }
            return pts
        }
        // Build clockwise in screen coordinates (y down): TL -> TR -> BR -> BL.
        var pts: [CGPoint] = []
        pts.append(contentsOf: corner(rect.minX + ex, rect.minY + ey, -1, -1, false))   // top-left: from left edge to top edge
        pts.append(contentsOf: corner(rect.maxX - ex, rect.minY + ey, 1, -1, true))     // top-right
        pts.append(contentsOf: corner(rect.maxX - ex, rect.maxY - ey, 1, 1, false))     // bottom-right
        pts.append(contentsOf: corner(rect.minX + ex, rect.maxY - ey, -1, 1, true))     // bottom-left
        move(to: pts[0])
        for pt in pts.dropFirst() { addLine(to: pt) }
        closeSubpath()
    }
    public mutating func addArc(center: CGPoint, radius: CGFloat, startAngle: CGFloat, endAngle: CGFloat, clockwise: Bool) {
        // Sample the arc as line segments (headless recording backend).
        let steps = 24
        let delta = (endAngle - startAngle) / CGFloat(steps)
        for i in 0...steps {
            let a = startAngle + delta * CGFloat(i)
            let p = CGPoint(x: center.x + _swCos(a) * radius, y: center.y + _swSin(a) * radius)
            if i == 0 { move(to: p) } else { addLine(to: p) }
        }
    }
    public func applying(_ t: CGAffineTransform) -> Path {
        func xf(_ p: CGPoint) -> CGPoint {
            return CGPoint(x: t.a * p.x + t.c * p.y + t.tx, y: t.b * p.x + t.d * p.y + t.ty)
        }
        var out = Path()
        for e in elements {
            switch e {
            case .move(to: let p): out.elements.append(.move(to: xf(p)))
            case .line(to: let p): out.elements.append(.line(to: xf(p)))
            case .quadCurve(to: let p, control: let c): out.elements.append(.quadCurve(to: xf(p), control: xf(c)))
            case .curve(to: let p, control1: let c1, control2: let c2): out.elements.append(.curve(to: xf(p), control1: xf(c1), control2: xf(c2)))
            case .closeSubpath: out.elements.append(.closeSubpath)
            }
        }
        return out
    }
    public var isEmpty: Bool { return elements.isEmpty }
    public var boundingRect: CGRect {
        var minX = CGFloat.infinity, minY = CGFloat.infinity, maxX = -CGFloat.infinity, maxY = -CGFloat.infinity
        var any = false
        for e in elements {
            func acc(_ p: CGPoint) { any = true; minX = min(minX, p.x); minY = min(minY, p.y); maxX = max(maxX, p.x); maxY = max(maxY, p.y) }
            switch e {
            case .move(to: let p), .line(to: let p): acc(p)
            case .quadCurve(to: let p, control: let c): acc(p); acc(c)
            case .curve(to: let p, control1: let c1, control2: let c2): acc(p); acc(c1); acc(c2)
            case .closeSubpath: break
            }
        }
        if !any { return .zero }
        return CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
    }
    public func contains(_ p: CGPoint, eoFill: Bool = false) -> Bool { return boundingRect.contains(p) }
    public func forEach(_ body: (Element) -> Void) { for e in elements { body(e) } }
    public var cgPath: CGPath {
        let p = CGMutablePath()
        for e in elements {
            switch e {
            case .move(to: let pt): p.move(to: pt)
            case .line(to: let pt): p.addLine(to: pt)
            case .quadCurve(to: let pt, control: let c): p.addQuadCurve(to: pt, control: c)
            case .curve(to: let pt, control1: let c1, control2: let c2): p.addCurve(to: pt, control1: c1, control2: c2)
            case .closeSubpath: p.closeSubpath()
            }
        }
        return p
    }
    public init(_ path: CGPath) {
        self.init()
        path.apply { e in
            switch e.type {
            case .moveToPoint: self.elements.append(.move(to: e.points[0]))
            case .addLineToPoint: self.elements.append(.line(to: e.points[0]))
            case .addQuadCurveToPoint: self.elements.append(.quadCurve(to: e.points[1], control: e.points[0]))
            case .addCurveToPoint: self.elements.append(.curve(to: e.points[2], control1: e.points[0], control2: e.points[1]))
            case .closeSubpath: self.elements.append(.closeSubpath)
            }
        }
    }
    public init(roundedRect rect: CGRect, cornerRadii: RectangleCornerRadii, style: RoundedCornerStyle = .continuous) {
        addRoundedRect(in: rect, cornerRadii: cornerRadii, style: style)
    }
    public var currentPoint: CGPoint? {
        for e in elements.reversed() {
            switch e {
            case .move(to: let p), .line(to: let p), .quadCurve(to: let p, control: _), .curve(to: let p, control1: _, control2: _): return p
            case .closeSubpath: continue
            }
        }
        return nil
    }
    public mutating func addRect(_ rect: CGRect) { addRect(rect, transform: .identity) }
    public mutating func addRects(_ rects: [CGRect], transform: CGAffineTransform = .identity) {
        for r in rects { addRect(r, transform: transform) }
    }
    public mutating func addLines(_ lines: [CGPoint]) {
        for p in lines { addLine(to: p) }
    }
    public mutating func addRoundedRect(in rect: CGRect, cornerRadii: RectangleCornerRadii, style: RoundedCornerStyle = .continuous, transform: CGAffineTransform = .identity) {
        addRoundedRect(in: rect, cornerSize: CGSize(width: max(cornerRadii.topLeading, cornerRadii.topTrailing, cornerRadii.bottomLeading, cornerRadii.bottomTrailing),
                                                    height: max(cornerRadii.topLeading, cornerRadii.topTrailing, cornerRadii.bottomLeading, cornerRadii.bottomTrailing)), style: style, transform: transform)
    }
    public mutating func addRelativeArc(center: CGPoint, radius: CGFloat, startAngle: Angle, delta: Angle, transform: CGAffineTransform = .identity) {
        addArc(center: center, radius: radius, startAngle: CGFloat(startAngle.radians), endAngle: CGFloat(startAngle.radians + delta.radians), clockwise: false)
    }
    public mutating func addArc(center: CGPoint, radius: CGFloat, startAngle: Angle, endAngle: Angle, clockwise: Bool, transform: CGAffineTransform = .identity) {
        addArc(center: center, radius: radius, startAngle: CGFloat(startAngle.radians), endAngle: CGFloat(endAngle.radians), clockwise: clockwise)
    }
    public mutating func addArc(tangent1End: CGPoint, tangent2End: CGPoint, radius: CGFloat, transform: CGAffineTransform = .identity) {
        addLine(to: tangent1End)
    }
    public mutating func addPath(_ path: Path, transform: CGAffineTransform = .identity) {
        let t = transform
        for e in path.elements {
            func xf(_ p: CGPoint) -> CGPoint { return CGPoint(x: t.a * p.x + t.c * p.y + t.tx, y: t.b * p.x + t.d * p.y + t.ty) }
            switch e {
            case .move(to: let p): elements.append(.move(to: xf(p)))
            case .line(to: let p): elements.append(.line(to: xf(p)))
            case .quadCurve(to: let p, control: let c): elements.append(.quadCurve(to: xf(p), control: xf(c)))
            case .curve(to: let p, control1: let c1, control2: let c2): elements.append(.curve(to: xf(p), control1: xf(c1), control2: xf(c2)))
            case .closeSubpath: elements.append(.closeSubpath)
            }
        }
    }
    public func strokedPath(_ style: StrokeStyle) -> Path { return self }
    public func trimmedPath(from: CGFloat, to: CGFloat) -> Path {
        if from <= 0 && to >= 1 { return self }
        return self
    }
    public func normalized(eoFill: Bool = true) -> Path { return self }
    public func intersection(_ other: Path, eoFill: Bool = false) -> Path { return self }
    public func union(_ other: Path, eoFill: Bool = false) -> Path { return self }
    public func subtracting(_ other: Path, eoFill: Bool = false) -> Path { return self }
    public func symmetricDifference(_ other: Path, eoFill: Bool = false) -> Path { return self }
    public func lineIntersection(_ other: Path, eoFill: Bool = false) -> Path { return Path() }
    public func lineSubtraction(_ other: Path, eoFill: Bool = false) -> Path { return self }
    public func offsetBy(dx: CGFloat, dy: CGFloat) -> Path {
        return applying(CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: dx, ty: dy))
    }
}


func _swCos(_ x: CGFloat) -> CGFloat {
    // Range reduction + Taylor series (libm is available via cos symbol, but
    // keep a deterministic pure-Swift fallback).
    var v = x
    let twoPi: CGFloat = 6.283185307179586
    while v > 3.141592653589793 { v -= twoPi }
    while v < -3.141592653589793 { v += twoPi }
    var term: CGFloat = 1, sum: CGFloat = 1
    for i in 1...10 {
        term *= -v * v / CGFloat((2 * i - 1) * (2 * i))
        sum += term
    }
    return sum
}
func _swSin(_ x: CGFloat) -> CGFloat { return _swCos(x - 1.5707963267948966) }

public protocol ShapeStyle: Sendable {
    associatedtype Resolved: ShapeStyle = Never
    func _apply(to shape: inout _ShapeStyle_Shape)
    static func _apply(to type: inout _ShapeStyle_ShapeType)
    func resolve(in environment: EnvironmentValues) -> Self.Resolved
}
extension ShapeStyle where Self.Resolved == Never {
    public func resolve(in environment: EnvironmentValues) -> Never { fatalError() }
    public static func _apply(to type: inout _ShapeStyle_ShapeType) {}
}
extension ShapeStyle {
    public static func _makeView<S: Shape>(view: _GraphValue<_ShapeView<S, Self>>, inputs: _ViewInputs) -> _ViewOutputs {
        return _ShapeView<S, Self>._makeView(view: view, inputs: inputs)
    }
    public func _apply(to shape: inout _ShapeStyle_Shape) {}
}
extension Color: ShapeStyle {
    public static func _apply(to type: inout _ShapeStyle_ShapeType) {}
}
extension Color: Animatable {}
extension LinearGradient: ShapeStyle {}
extension RadialGradient: ShapeStyle {}
extension AngularGradient: ShapeStyle {}
extension Gradient: ShapeStyle {}

public protocol Shape: View, Animatable, Sendable {
    func path(in rect: CGRect) -> Path
    static var role: ShapeRole { get }
    var layoutDirectionBehavior: LayoutDirectionBehavior { get }
    func sizeThatFits(_ proposal: ProposedViewSize) -> CGSize
}
extension Shape {
    public var body: _ShapeView<Self, ForegroundStyle> {
        return _ShapeView<Self, ForegroundStyle>(shape: self, style: ForegroundStyle(), fillStyle: FillStyle())
    }
    public static var role: ShapeRole { return .fill }
    public var layoutDirectionBehavior: LayoutDirectionBehavior { return .fixed }
    public func sizeThatFits(_ proposal: ProposedViewSize) -> CGSize {
        return CGSize(width: proposal.width ?? 10, height: proposal.height ?? 10)
    }
    public var animatableData: EmptyAnimatableData {
        get { return EmptyAnimatableData() }
        set {}
    }
    public static func _makeAnimatable(value: inout _GraphValue<Self>, inputs: _GraphInputs) {}
}
extension Shape where Self: VectorArithmetic {
    public var animatableData: Self {
        get { return self }
        set { self = newValue }
    }
}
extension Shape where Self.AnimatableData == EmptyAnimatableData {
    public var animatableData: EmptyAnimatableData {
        get { return EmptyAnimatableData() }
        set {}
    }
}
public extension Shape {
    static var rect: Rectangle { return Rectangle() }
    static var capsule: Capsule { return Capsule() }
    static var ellipse: Ellipse { return Ellipse() }
    static var circle: Circle { return Circle() }
    static var containerRelative: ContainerRelativeShape { return ContainerRelativeShape() }
    @inlinable func offset(_ offset: CGSize) -> OffsetShape<Self> { return OffsetShape(shape: self, offset: offset) }
    @inlinable func offset(_ offset: CGPoint) -> OffsetShape<Self> { return OffsetShape(shape: self, offset: CGSize(width: offset.x, height: offset.y)) }
    @inlinable func offset(x: CGFloat = 0, y: CGFloat = 0) -> OffsetShape<Self> { return OffsetShape(shape: self, offset: CGSize(width: x, height: y)) }
    @inlinable func scale(x: CGFloat = 1, y: CGFloat = 1, anchor: UnitPoint = .center) -> ScaledShape<Self> {
        return ScaledShape(shape: self, scale: CGSize(width: x, height: y), anchor: anchor)
    }
    @inlinable func scale(_ scale: CGFloat, anchor: UnitPoint = .center) -> ScaledShape<Self> {
        return self.scale(x: scale, y: scale, anchor: anchor)
    }
    @inlinable func rotation(_ angle: Angle, anchor: UnitPoint = .center) -> RotatedShape<Self> {
        return RotatedShape(shape: self, angle: angle, anchor: anchor)
    }
    @inlinable func transform(_ transform: CGAffineTransform) -> TransformedShape<Self> {
        return TransformedShape(shape: self, transform: transform)
    }
}

// Identifiable is provided by the Swift standard library.

public struct FillStyle: Equatable {
    public var isEOFilled: Bool
    public var isAntialiased: Bool
    public init(eoFill: Bool = false, antialiased: Bool = true) { self.isEOFilled = eoFill; self.isAntialiased = antialiased }
}

public enum RoundedCornerStyle: Hashable, Sendable {
    case circular
    case continuous
}
@frozen public struct StrokeStyle: Equatable, Sendable {
    public var lineWidth: CGFloat
    public var lineCap: CGLineCap
    public var lineJoin: CGLineJoin
    public var miterLimit: CGFloat
    public var dash: [CGFloat]
    public var dashPhase: CGFloat
    @inlinable public init(lineWidth: CGFloat = 1, lineCap: CGLineCap = .butt, lineJoin: CGLineJoin = .miter, miterLimit: CGFloat = 10, dash: [CGFloat] = [], dashPhase: CGFloat = 0) {
        self.lineWidth = lineWidth; self.lineCap = lineCap; self.lineJoin = lineJoin
        self.miterLimit = miterLimit; self.dash = dash; self.dashPhase = dashPhase
    }
    public static func == (a: StrokeStyle, b: StrokeStyle) -> Bool {
        return a.lineWidth == b.lineWidth && a.lineCap == b.lineCap && a.lineJoin == b.lineJoin
            && a.miterLimit == b.miterLimit && a.dash == b.dash && a.dashPhase == b.dashPhase
    }
}

@frozen public struct Rectangle: Shape {
    public typealias Body = _ShapeView<Rectangle, ForegroundStyle>
    @inlinable public init() {}
    public typealias AnimatableData = EmptyAnimatableData
    public func path(in rect: CGRect) -> Path { var p = Path(); p.addRect(rect); return p }
}
extension Rectangle: InsettableShape {
    public typealias InsetShape = Rectangle._Inset
    @inlinable public func inset(by amount: CGFloat) -> Rectangle._Inset {
        return Rectangle._Inset(amount: amount)
    }
    @frozen public struct _Inset: InsettableShape {
        public typealias Body = _ShapeView<Rectangle._Inset, ForegroundStyle>
        @usableFromInline var amount: CGFloat
        @inlinable public init(amount: CGFloat) { self.amount = amount }
        @inlinable public func path(in rect: CGRect) -> Path {
            var p = Path(); p.addRect(rect.insetBy(dx: amount, dy: amount)); return p
        }
        public typealias InsetShape = Rectangle._Inset
        public func inset(by amount: CGFloat) -> Rectangle._Inset { return _Inset(amount: self.amount + amount) }
    }
}

@frozen public struct RoundedRectangle: Shape {
    public typealias Body = _ShapeView<RoundedRectangle, ForegroundStyle>
    public var cornerSize: CGSize
    public var style: RoundedCornerStyle
    @inlinable public init(cornerSize: CGSize, style: RoundedCornerStyle = .continuous) {
        self.cornerSize = cornerSize; self.style = style
    }
    @inlinable public init(cornerRadius: CGFloat, style: RoundedCornerStyle = .continuous) {
        self.init(cornerSize: CGSize(width: cornerRadius, height: cornerRadius), style: style)
    }
    public var cornerRadius: CGFloat { return cornerSize.width }
    public typealias AnimatableData = CGSize.AnimatableData
    public var animatableData: CGSize.AnimatableData {
        get { CGSize.AnimatableData(cornerSize.width, cornerSize.height) }
        set { cornerSize = CGSize(width: newValue.first, height: newValue.second) }
    }
    public func path(in rect: CGRect) -> Path {
        var p = Path()
        p.addRoundedRect(in: rect, cornerSize: cornerSize, style: style)
        return p
    }
}

extension Shape where Self == RoundedRectangle {
    @_alwaysEmitIntoClient public static func rect(cornerSize: CGSize, style: RoundedCornerStyle = .continuous) -> Self {
        return RoundedRectangle(cornerSize: cornerSize, style: style)
    }
    @_alwaysEmitIntoClient public static func rect(cornerRadius: CGFloat, style: RoundedCornerStyle = .continuous) -> Self {
        return RoundedRectangle(cornerRadius: cornerRadius, style: style)
    }
}
extension Shape where Self == UnevenRoundedRectangle {
    @_alwaysEmitIntoClient public static func rect(cornerRadii: RectangleCornerRadii, style: RoundedCornerStyle = .continuous) -> Self {
        return UnevenRoundedRectangle(cornerRadii: cornerRadii, style: style)
    }
    @_alwaysEmitIntoClient public static func rect(topLeadingRadius: CGFloat = 0, bottomLeadingRadius: CGFloat = 0, bottomTrailingRadius: CGFloat = 0, topTrailingRadius: CGFloat = 0, style: RoundedCornerStyle = .continuous) -> Self {
        return UnevenRoundedRectangle(topLeadingRadius: topLeadingRadius, bottomLeadingRadius: bottomLeadingRadius, bottomTrailingRadius: bottomTrailingRadius, topTrailingRadius: topTrailingRadius, style: style)
    }
}
extension Shape where Self == Capsule {
    @_alwaysEmitIntoClient public static func capsule(style: RoundedCornerStyle) -> Self { return Capsule(style: style) }
}

@frozen public struct Circle: Shape {
    public typealias Body = _ShapeView<Circle, ForegroundStyle>
    @inlinable public init() {}
    public typealias AnimatableData = EmptyAnimatableData
    public func path(in rect: CGRect) -> Path {
        let d = min(rect.size.width, rect.size.height)
        var p = Path()
        p.addEllipse(in: CGRect(x: rect.midX - d / 2, y: rect.midY - d / 2, width: d, height: d))
        return p
    }
}

@frozen public struct Ellipse: Shape {
    public typealias Body = _ShapeView<Ellipse, ForegroundStyle>
    @inlinable public init() {}
    public typealias AnimatableData = EmptyAnimatableData
    public func path(in rect: CGRect) -> Path { var p = Path(); p.addEllipse(in: rect); return p }
}

@frozen public struct Capsule: Shape {
    public typealias Body = _ShapeView<Capsule, ForegroundStyle>
    public var style: RoundedCornerStyle
    @inlinable public init(style: RoundedCornerStyle = .continuous) { self.style = style }
    public typealias AnimatableData = EmptyAnimatableData
    public func path(in rect: CGRect) -> Path {
        var p = Path()
        p.addRoundedRect(in: rect, cornerSize: CGSize(width: rect.size.height / 2, height: rect.size.height / 2), style: style)
        return p
    }
}

extension Path: Shape {
    public typealias AnimatableData = EmptyAnimatableData
    public typealias Body = _ShapeView<Path, ForegroundStyle>
    public func path(in rect: CGRect) -> Path { return self }
}

public struct AnyShape: Shape {
    public typealias Body = _ShapeView<AnyShape, ForegroundStyle>
    private let builder: (CGRect) -> Path
    public init<S: Shape>(_ shape: S) { self.builder = { shape.path(in: $0) } }
    public typealias AnimatableData = _AnyAnimatableData
    public var animatableData: AnyShape.AnimatableData {
        get { return _AnyAnimatableData() }
        set {}
    }
    public func path(in rect: CGRect) -> Path { return builder(rect) }
}

@frozen public struct _ShapeView<Content: Shape, Style: ShapeStyle>: View, _SwiftUIViewNode {
    public typealias Body = Never
    public var shape: Content
    public var style: Style
    public var fillStyle: FillStyle
    @inlinable public init(shape: Content, style: Style, fillStyle: FillStyle = FillStyle()) {
        self.shape = shape; self.style = style; self.fillStyle = fillStyle
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Shape", props: ["shape": "\(Content.self)", "eo": fillStyle.isEOFilled ? "1" : "0"])
        n.shape = shape
        let m = _VNode(kind: "Modified", props: ["mod": "fill"])
        m.mod = _Mod(name: "fill", args: ["eo": fillStyle.isEOFilled ? "1" : "0"], color: style as? Color)
        m.add(n)
        return m
    }
}
@frozen public struct _StrokedShape<S: Shape>: Shape {
    public var shape: S
    public var style: StrokeStyle
    @inlinable public init(shape: S, style: StrokeStyle) {
        self.shape = shape; self.style = style
    }
    public func path(in rect: CGRect) -> Path { return shape.path(in: rect) }
}
@frozen public struct StrokeShapeView<Content: Shape, Style: ShapeStyle, Background: View>: View, _SwiftUIViewNode {
    public var shape: Content
    public var style: Style
    public var strokeStyle: StrokeStyle
    public var isAntialiased: Bool
    public var background: Background
    @_alwaysEmitIntoClient public init(shape: Content, style: Style, strokeStyle: StrokeStyle, isAntialiased: Bool, background: Background) {
        self.shape = shape; self.style = style; self.strokeStyle = strokeStyle
        self.isAntialiased = isAntialiased; self.background = background
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Shape", props: ["shape": "\(Content.self)", "stroke": "1", "lineWidth": "\(strokeStyle.lineWidth)"])
        n.shape = shape
        let m = _VNode(kind: "Modified", props: ["mod": "stroke"])
        m.mod = _Mod(name: "stroke", args: ["lineWidth": "\(strokeStyle.lineWidth)", "lineCap": "\(strokeStyle.lineCap.rawValue)", "lineJoin": "\(strokeStyle.lineJoin.rawValue)"], color: style as? Color)
        m.add(n)
        return m
    }
}
public protocol InsettableShape: Shape {
    associatedtype InsetShape: InsettableShape
    func inset(by amount: CGFloat) -> InsetShape
}
extension Shape {
    @inlinable public func stroke(style: StrokeStyle) -> some Shape {
        return _StrokedShape(shape: self, style: style)
    }
    @inlinable public func stroke(lineWidth: CGFloat = 1) -> some Shape {
        return stroke(style: StrokeStyle(lineWidth: lineWidth))
    }
    @inlinable @_disfavoredOverload public func fill<S: ShapeStyle>(_ content: S, style: FillStyle = FillStyle()) -> some View {
        return _ShapeView(shape: self, style: content, fillStyle: style)
    }
    @inlinable @_disfavoredOverload public func fill(style: FillStyle = FillStyle()) -> some View {
        return _ShapeView(shape: self, style: Color.primary, fillStyle: style)
    }
    @inlinable @_disfavoredOverload public func strokeBorder<S: ShapeStyle>(_ content: S, lineWidth: CGFloat = 1) -> some View {
        return StrokeShapeView(shape: self, style: content, strokeStyle: StrokeStyle(lineWidth: lineWidth), isAntialiased: true, background: EmptyView())
    }
    public func inset(by amount: CGFloat) -> some View {
        return _ModifiedView(self, _Mod(name: "inset", args: ["amount": "\(amount)"]))
    }
}
extension Shape {
    @_alwaysEmitIntoClient public func stroke<S: ShapeStyle>(_ content: S, style: StrokeStyle, antialiased: Bool = true) -> StrokeShapeView<Self, S, EmptyView> {
        return StrokeShapeView(shape: self, style: content, strokeStyle: style, isAntialiased: antialiased, background: EmptyView())
    }
    @_alwaysEmitIntoClient public func stroke<S: ShapeStyle>(_ content: S, lineWidth: CGFloat = 1, antialiased: Bool = true) -> StrokeShapeView<Self, S, EmptyView> {
        return stroke(content, style: StrokeStyle(lineWidth: lineWidth), antialiased: antialiased)
    }
    @_alwaysEmitIntoClient public func fill<S: ShapeStyle>(_ content: S = Color.primary, style: FillStyle = FillStyle()) -> _ShapeView<Self, S> {
        return _ShapeView(shape: self, style: content, fillStyle: style)
    }
}

// MARK: - Primitive views (leaf nodes)

@frozen public struct Text: View, Equatable, _SwiftUIViewNode {
    // Apple ABI: @frozen 32 bytes = Storage (enum, 24 bytes) + [Modifier] (8 bytes).
    @frozen public enum Storage {
        case verbatim(String)
        case anyTextStorage(AnyTextStorage)
    }
    @frozen public enum Modifier {
        case color(Color?)
        case font(Font?)
        case italic
        case weight(Font.Weight?)
        case kerning(CGFloat)
        case tracking(CGFloat)
        case baseline(CGFloat)
        case rounded
        case accessibilityLabel(String)
        case anyTextModifier(AnyTextModifier)
    }
    @usableFromInline var storage: Storage
    @usableFromInline var modifiers: [Modifier] = []
    public final class AnyTextStorage {
        public let content: String
        public let font: Font?
        public let color: Color?
        public init(content: String, font: Font? = nil, color: Color? = nil) {
            self.content = content; self.font = font; self.color = color
        }
    }
    public final class AnyTextModifier {
        let font: Font?
        let color: Color?
        let weight: Font.Weight?
        let italic: Bool
        let rounded: Bool
        let kerning: CGFloat?
        let tracking: CGFloat?
        let baseline: CGFloat?
        let underline: Bool
        let strikethrough: Bool
        init(font: Font? = nil, color: Color? = nil, weight: Font.Weight? = nil, italic: Bool = false, rounded: Bool = false, kerning: CGFloat? = nil, tracking: CGFloat? = nil, baseline: CGFloat? = nil, underline: Bool = false, strikethrough: Bool = false) {
            self.font = font; self.color = color; self.weight = weight; self.italic = italic; self.rounded = rounded
            self.kerning = kerning; self.tracking = tracking; self.baseline = baseline
            self.underline = underline; self.strikethrough = strikethrough
        }
    }
    public var content: String {
        switch storage {
        case .verbatim(let s): return s
        case .anyTextStorage(let b): return b.content
        }
    }
    @inlinable public init(verbatim content: String) {
        self.storage = .verbatim(content)
    }
    @_disfavoredOverload @inlinable public init<S: StringProtocol>(_ content: S) {
        self.storage = .verbatim(String(content))
    }
    @_alwaysEmitIntoClient public init<F: BinaryFloatingPoint>(_ v: F) {
        self.storage = .verbatim("\(v)")
    }
    @_alwaysEmitIntoClient public init(_ v: Int) {
        self.storage = .verbatim("\(v)")
    }
    @_alwaysEmitIntoClient public init<S: LosslessStringConvertible>(_ v: S) {
        self.storage = .verbatim(String(v))
    }
    public init(_ key: LocalizedStringKey, tableName: String? = nil, bundle: NSBundle? = nil, comment: StaticString? = nil) {
        self.storage = .anyTextStorage(AnyTextStorage(content: key.key))
    }
    @inlinable public static func + (a: Text, b: Text) -> Text {
        return Text(verbatim: a.content + b.content)
    }
    public var body: Never { fatalError() }
    func _resolvedFont() -> Font? {
        var f: Font? = nil
        var w: Font.Weight? = nil
        var italic = false
        var rounded = false
        var explicit = false
        if case .anyTextStorage(let b) = storage { f = b.font; if f != nil { explicit = true } }
        for m in modifiers {
            switch m {
            case .font(let ff): f = ff; explicit = true
            case .weight(let ww): w = ww; explicit = true
            case .italic: italic = true; explicit = true
            case .rounded: rounded = true; explicit = true
            case .anyTextModifier(let tm):
                if let ff = tm.font { f = ff; explicit = true }
                if let ww = tm.weight { w = ww; explicit = true }
                if tm.italic { italic = true; explicit = true }
                if tm.rounded { rounded = true; explicit = true }
            default: break
            }
        }
        if !explicit { return nil }
        var base: Font = f ?? Font.body
        if let ww = w { base = base.weight(ww) }
        if italic { base = base.italic() }
        if rounded { base = base.design(.rounded) }
        return base
    }
    func _resolvedColor() -> Color? {
        var c: Color? = nil
        if case .anyTextStorage(let b) = storage { c = b.color }
        for m in modifiers {
            switch m {
            case .color(let cc): c = cc
            case .anyTextModifier(let tm):
                if let cc = tm.color { c = cc }
            default: break
            }
        }
        return c
    }
    func _makeNode() -> _VNode {
        var n = _VNode(kind: "Text", props: ["text": content])
        if let f = _resolvedFont() {
            let m = _VNode(kind: "Modified", props: ["mod": "font"])
            var args: [String: String] = ["size": "\(f.size)", "weight": f.weight.rawValue,
                                          "mono": f.isMonospaced ? "1" : "0", "italic": f.isItalic ? "1" : "0"]
            if let la = f.provider.lineAscent, let ld = f.provider.lineDescent {
                args["asc"] = "\(la)"; args["desc"] = "\(ld)"
            }
            if let wg = f.provider.wghtAxis { args["wght"] = "\(wg)" }
            m.mod = _Mod(name: "font", args: args)
            m.add(n)
            n = m
        }
        if let c = _resolvedColor() {
            let m = _VNode(kind: "Modified", props: ["mod": "foreground"])
            m.mod = _Mod(name: "foreground", args: ["hex": c.hexString], color: c)
            m.add(n)
            n = m
        }
        for mod in modifiers {
            switch mod {
            case .kerning(let k):
                let m = _VNode(kind: "Modified", props: ["mod": "kerning"])
                m.mod = _Mod(name: "kerning", args: ["v": "\(Double(k))"])
                m.add(n); n = m
            case .tracking(let t):
                let m = _VNode(kind: "Modified", props: ["mod": "tracking"])
                m.mod = _Mod(name: "tracking", args: ["v": "\(Double(t))"])
                m.add(n); n = m
            case .baseline(let b):
                let m = _VNode(kind: "Modified", props: ["mod": "baselineOffset"])
                m.mod = _Mod(name: "baselineOffset", args: ["v": "\(Double(b))"])
                m.add(n); n = m
            case .accessibilityLabel(let lbl):
                let m = _VNode(kind: "Modified", props: ["mod": "accessibilityLabel"])
                m.mod = _Mod(name: "accessibilityLabel", args: ["label": lbl])
                m.add(n); n = m
            case .anyTextModifier(let tm):
                if tm.underline {
                    let m = _VNode(kind: "Modified", props: ["mod": "underline"])
                    m.mod = _Mod(name: "underline", args: ["on": "1"])
                    m.add(n); n = m
                }
                if tm.strikethrough {
                    let m = _VNode(kind: "Modified", props: ["mod": "strikethrough"])
                    m.mod = _Mod(name: "strikethrough", args: ["on": "1"])
                    m.add(n); n = m
                }
            default: break
            }
        }
        return n
    }
    @inlinable public func font(_ font: Font?) -> Text {
        var t = self
        t.modifiers.append(.font(font))
        return t
    }
    @inlinable public func foregroundColor(_ color: Color?) -> Text {
        var t = self
        t.modifiers.append(.color(color))
        return t
    }
    @inlinable public func foregroundStyle<S: ShapeStyle>(_ style: S) -> Text {
        var t = self
        if let c = style as? Color { t.modifiers.append(.color(c)) }
        return t
    }
    @inlinable public func fontWeight(_ weight: Font.Weight?) -> Text {
        var t = self
        t.modifiers.append(.weight(weight))
        return t
    }
    @inlinable public func bold() -> Text { return fontWeight(.bold) }
    @inlinable public func italic() -> Text {
        var t = self
        t.modifiers.append(.italic)
        return t
    }
    @inlinable public static func == (lhs: Text, rhs: Text) -> Bool { return lhs.content == rhs.content }
}

public struct Image: View, _SwiftUIViewNode {
    public var name: String
    public var symbol: Bool
    public var sizing: Int = 0
    public var cgImage: CGImage? = nil
    public init(_ name: String) { self.name = name; self.symbol = false }
    public init(systemName: String) { self.name = systemName; self.symbol = true }
    public init(decorative name: String) { self.name = name; self.symbol = false }
    public init(_ cgImage: CGImage) { self.name = "cgimage"; self.symbol = false; self.cgImage = cgImage }
    public init(decorative cgImage: CGImage) { self.name = "cgimage"; self.symbol = false; self.cgImage = cgImage }
    public var width: CGFloat { return cgImage.map { CGFloat($0.width) } ?? 16 }
    public var height: CGFloat { return cgImage.map { CGFloat($0.height) } ?? 16 }
    @inlinable public func resizable(capInsets: EdgeInsets = EdgeInsets(), resizingMode: ResizingMode = .stretch) -> Image { var c = self; c.sizing = 1; return c }
    @_disfavoredOverload public func resizable(capInsets: EdgeInsets = EdgeInsets(), resizingMode: Int = 0) -> Image { var c = self; c.sizing = 1; return c }
    public func aspectRatio(_ r: CGFloat? = nil, contentMode: ContentMode = .fit) -> Image { return self }
    public func scaledToFit() -> Image { return self }
    public func scaledToFill() -> Image { return self }
    public func foregroundColor(_ c: Color?) -> Image { return self }
    public func font(_ f: Font?) -> Image { return self }
    public func imageScale(_ s: Scale) -> Image { return self }
    public func interpolation(_ interpolation: Interpolation) -> Image { return self }
    public func antialiased(_ isAntialiased: Bool) -> Image { return self }
    public func symbolRenderingMode(_ mode: SymbolRenderingMode?) -> Image { return self }
    public func allowedDynamicRange(_ range: DynamicRange?) -> Image { return self }
    public enum ResizingMode: Hashable, Sendable { case tile, stretch }
    public enum TemplateRenderingMode: Hashable, Sendable { case template, original }
    public func renderingMode(_ m: TemplateRenderingMode?) -> Image { return self }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: symbol ? "Image.symbol" : "Image", props: ["name": name, "resizable": sizing == 1 ? "1" : "0"])
        n.cgImage = cgImage
        return n
    }
}

public enum ContentMode: CaseIterable { case fit, fill
    public static var allCases: [ContentMode] { return [.fit, .fill] } }
extension ContentMode: Equatable {}
extension ContentMode: Hashable {
    public func hash(into hasher: inout Hasher) { hasher.combine(self == .fit ? 0 : 1) }
    public var hashValue: Int { return self == .fit ? 0 : 1 }
}

public struct ColorView: View, _SwiftUIViewNode {
    public var color: Color
    public init(_ c: Color) { self.color = c }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Color", props: ["hex": color.hexString, "alpha": "\(color.a)"])
        n.colors = [color._cg]
        return n
    }
}

extension Color: View {
    public var body: Never { fatalError() }
}
extension Color: _SwiftUIViewNode {
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Color", props: ["hex": hexString, "alpha": "\(self.a)"])
        n.colors = [_cg]
        return n
    }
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

public struct Gradient: Equatable {
    public var colors: [Color]
    public var stops: [Stop]
    public init(colors: [Color]) {
        self.colors = colors
        self.stops = colors.enumerated().map { Stop(color: $0.element, location: colors.count <= 1 ? 0 : CGFloat($0.offset) / CGFloat(colors.count - 1)) }
    }
    public init(stops: [Stop]) {
        self.colors = stops.map { $0.color }
        self.stops = stops
    }
    public struct Stop: Equatable, Hashable {
        public var color: Color
        public var location: CGFloat
        public init(color: Color, location: CGFloat) { self.color = color; self.location = location }
        public func hash(into hasher: inout Hasher) { hasher.combine(color); hasher.combine(location) }
        public var hashValue: Int { return location.hashValue }
    }
    @frozen public struct ColorSpace: Hashable, Sendable {
        var rawValue: Int
        public static let device = ColorSpace(rawValue: 0)
        public static let perceptual = ColorSpace(rawValue: 1)
        public static let linear = ColorSpace(rawValue: 2)
        public init(rawValue: Int) { self.rawValue = rawValue }
    }
    public func colorSpace(_ space: ColorSpace) -> AnyGradient { return AnyGradient(self) }
}
extension Gradient: Hashable {
    public func hash(into hasher: inout Hasher) { hasher.combine(stops) }
    public var hashValue: Int { return stops.count }
}

public struct LinearGradient: View, _SwiftUIViewNode {
    public var colors: [Color]
    public var startPoint: UnitPoint
    public var endPoint: UnitPoint
    public var locations: [CGFloat] = []
    public init(colors: [Color], startPoint: UnitPoint = .top, endPoint: UnitPoint = .bottom) {
        self.colors = colors; self.startPoint = startPoint; self.endPoint = endPoint
    }
    public init(gradient: Gradient, startPoint: UnitPoint, endPoint: UnitPoint) {
        self.colors = gradient.colors; self.startPoint = startPoint; self.endPoint = endPoint
        self.locations = gradient.stops.map { $0.location }
    }
    public init(stops: [Gradient.Stop], startPoint: UnitPoint, endPoint: UnitPoint) {
        self.colors = stops.map { $0.color }; self.startPoint = startPoint; self.endPoint = endPoint
        self.locations = stops.map { $0.location }
    }
    public var body: _ShapeView<Rectangle, LinearGradient> { return _ShapeView(shape: Rectangle(), style: self, fillStyle: FillStyle()) }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "LinearGradient", props: ["colors": colors.map { $0.hexString }.joined(separator: ","),
                                                       "start": "\(startPoint.x),\(startPoint.y)", "end": "\(endPoint.x),\(endPoint.y)"])
        n.colors = colors.map { $0._cg }
        n.props["locations"] = locations.map { "\($0)" }.joined(separator: ",")
        return n
    }
}

public struct RadialGradient: View, _SwiftUIViewNode {
    public var colors: [Color]
    public var center: UnitPoint
    public var startRadius: CGFloat
    public var endRadius: CGFloat
    public init(colors: [Color], center: UnitPoint = .center, startRadius: CGFloat = 0, endRadius: CGFloat) {
        self.colors = colors; self.center = center; self.startRadius = startRadius; self.endRadius = endRadius
    }
    public init(gradient: Gradient, center: UnitPoint, startRadius: CGFloat, endRadius: CGFloat) {
        self.colors = gradient.colors; self.center = center; self.startRadius = startRadius; self.endRadius = endRadius
    }
    public var body: _ShapeView<Rectangle, RadialGradient> { return _ShapeView(shape: Rectangle(), style: self, fillStyle: FillStyle()) }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "RadialGradient", props: ["colors": colors.map { $0.hexString }.joined(separator: ","),
                                                        "center": "\(center.x),\(center.y)", "startRadius": "\(startRadius)", "endRadius": "\(endRadius)"])
        n.colors = colors.map { $0._cg }
        return n
    }
}

public struct AngularGradient: View, _SwiftUIViewNode {
    public var colors: [Color]
    public var center: UnitPoint
    public var startAngle: CGFloat
    public var endAngle: CGFloat
    public init(gradient: Gradient, center: UnitPoint, angle: Angle = .zero) {
        self.colors = gradient.colors; self.center = center
        self.startAngle = CGFloat(angle.radians); self.endAngle = CGFloat(angle.radians) + 6.283185307179586
    }
    public init(colors: [Color], center: UnitPoint = .center, startAngle: CGFloat = 0, endAngle: CGFloat = 6.283185307179586) {
        self.colors = colors; self.center = center; self.startAngle = startAngle; self.endAngle = endAngle
    }
    public init(gradient: Gradient, center: UnitPoint, startAngle: CGFloat = 0, endAngle: CGFloat = 6.283185307179586) {
        self.colors = gradient.colors; self.center = center; self.startAngle = startAngle; self.endAngle = endAngle
    }
    public var body: _ShapeView<Rectangle, AngularGradient> { return _ShapeView(shape: Rectangle(), style: self, fillStyle: FillStyle()) }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "AngularGradient", props: ["colors": colors.map { $0.hexString }.joined(separator: ","),
                                                         "center": "\(center.x),\(center.y)", "startAngle": "\(startAngle)", "endAngle": "\(endAngle)"])
        n.colors = colors.map { $0._cg }
        return n
    }
}

extension Color {
    public var gradient: AnyGradient { return AnyGradient(Gradient(colors: [self.opacity(0.85), self])) }
}

public enum Axis2 { case horizontal, vertical }

// MARK: - Stacks and layout containers

@frozen public struct VStack<Content: View>: View, _SwiftUIViewNode {
    @usableFromInline var _tree: _VariadicView.Tree<_VStackLayout, Content>
    @inlinable public init(alignment: HorizontalAlignment = .center, spacing: CGFloat? = nil, @ViewBuilder content: () -> Content) {
        _tree = .init(_VStackLayout(alignment: alignment, spacing: spacing)) { content() }
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "VStack", props: ["alignment": _tree.root.alignment.raw, "spacing": "\(_tree.root.spacing ?? 8)"])
        n.add(_renderAny(_tree.content))
        return n
    }
}

@frozen public struct HStack<Content: View>: View, _SwiftUIViewNode {
    @usableFromInline var _tree: _VariadicView.Tree<_HStackLayout, Content>
    @inlinable public init(alignment: VerticalAlignment = .center, spacing: CGFloat? = nil, @ViewBuilder content: () -> Content) {
        _tree = .init(_HStackLayout(alignment: alignment, spacing: spacing)) { content() }
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "HStack", props: ["alignment": _tree.root.alignment.raw, "spacing": "\(_tree.root.spacing ?? 8)"])
        n.add(_renderAny(_tree.content))
        return n
    }
}

@frozen public struct ZStack<Content: View>: View, _SwiftUIViewNode {
    @usableFromInline var _tree: _VariadicView.Tree<_ZStackLayout, Content>
    @inlinable public init(alignment: Alignment = .center, @ViewBuilder content: () -> Content) {
        _tree = .init(_ZStackLayout(alignment: alignment)) { content() }
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "ZStack", props: ["alignment": "\(_tree.root.alignment.h.raw)/\(_tree.root.alignment.v.raw)"])
        n.add(_renderAny(_tree.content))
        return n
    }
}

public struct LazyVStack<Content: View>: View, _SwiftUIViewNode {
    public var alignment: HorizontalAlignment
    public var spacing: CGFloat?
    public var pinnedViews: PinnedScrollableViews
    public var content: Content
    public init(alignment: HorizontalAlignment = .center, spacing: CGFloat? = nil, pinnedViews: PinnedScrollableViews = .init(), @ViewBuilder content: () -> Content) {
        self.alignment = alignment; self.spacing = spacing; self.pinnedViews = pinnedViews; self.content = content()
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
    public var pinnedViews: PinnedScrollableViews
    public var content: Content
    public init(alignment: VerticalAlignment = .center, spacing: CGFloat? = nil, pinnedViews: PinnedScrollableViews = .init(), @ViewBuilder content: () -> Content) {
        self.alignment = alignment; self.spacing = spacing; self.pinnedViews = pinnedViews; self.content = content()
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "HStack", props: ["alignment": alignment.raw, "spacing": "\(spacing ?? 8)", "lazy": "1"])
        n.add(_renderAny(content)); return n
    }
}

public struct ScrollView<Content: View>: View, _SwiftUIViewNode {
    public var axes: Axis.Set
    public var showsIndicators: Bool
    public var content: Content
    public init(_ axes: Int, showsIndicators: Bool = true, @ViewBuilder content: () -> Content) {
        self.axes = axes == 0 ? .horizontal : (axes == 2 ? .vertical : [.vertical, .horizontal])
        self.showsIndicators = showsIndicators; self.content = content()
    }
    public init(_ axes: Axis.Set = .vertical, showsIndicators: Bool = true, @ViewBuilder content: () -> Content) {
        self.axes = axes; self.showsIndicators = showsIndicators; self.content = content()
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "ScrollView", props: ["axes": "\(axes)", "indicators": showsIndicators ? "1" : "0"])
        n.add(_renderAny(content)); return n
    }
}

public struct List<SelectionValue: Hashable, Content: View>: View, _SwiftUIViewNode {
    public var content: Content
    public var style: Int
    public var selection: Binding<SelectionValue?>?
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "List", props: ["style": "\(style)"])
        n.add(_renderAny(content))
        return n
    }
    public func listStyle(_ s: Int) -> List<SelectionValue, Content> { var c = self; c.style = s; return c }
    public func listRowSeparator(_ visible: Bool) -> List<SelectionValue, Content> { return self }
}
extension List where SelectionValue == Never {
    public init(@ViewBuilder content: () -> Content) {
        self.content = content(); self.style = 0; self.selection = nil
    }
    public init(selection: Binding<Never?>?, @ViewBuilder content: () -> Content) {
        self.content = content(); self.style = 0; self.selection = selection
    }
    public init<Data: RandomAccessCollection, RowContent: View>(_ data: Data, @ViewBuilder rowContent: @escaping (Data.Element) -> RowContent) where Content == ForEach<Data, Data.Element.ID, RowContent>, Data.Element: Identifiable {
        self.content = ForEach(data, content: rowContent) as! Content
        self.style = 0; self.selection = nil
    }
    public init<Data: RandomAccessCollection, ID: Hashable, RowContent: View>(_ data: Data, id: KeyPath<Data.Element, ID>, @ViewBuilder rowContent: @escaping (Data.Element) -> RowContent) where Content == ForEach<Data, ID, RowContent> {
        self.content = ForEach(data, id: id, content: rowContent) as! Content
        self.style = 0; self.selection = nil
    }
}
extension List {
    public init(selection: Binding<SelectionValue?>?, @ViewBuilder content: () -> Content) {
        self.content = content(); self.style = 0; self.selection = selection
    }
}

public struct ForEach<Data: RandomAccessCollection, ID: Hashable, Content> {
    public var data: Data
    public var content: (Data.Element) -> Content
}
extension ForEach: View where Content: View {
    public var body: Never { fatalError() }
}
extension ForEach: _SwiftUIViewNode where Content: View {
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "ForEach")
        for item in data { n.add(_renderAny(content(item))) }
        return n
    }
}
extension ForEach where ID == Data.Element.ID, Content: View, Data.Element: Identifiable {
    public init(_ data: Data, @ViewBuilder content: @escaping (Data.Element) -> Content) {
        self.data = data; self.content = content
    }
}
extension ForEach where Content: View {
    public init(_ data: Data, id: KeyPath<Data.Element, ID>, @ViewBuilder content: @escaping (Data.Element) -> Content) {
        self.data = data; self.content = content
    }
}
extension ForEach where Data == Range<Int>, ID == Int, Content: View {
    public init(_ data: Range<Int>, @ViewBuilder content: @escaping (Int) -> Content) {
        self.data = data; self.content = content
    }
}
extension ForEach where Data == [String], ID == String, Content: View {
    public init(_ data: [String], @ViewBuilder content: @escaping (String) -> Content) {
        self.data = data; self.content = content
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

public struct GridItem: Equatable {
    public enum Size: Equatable { case fixed(CGFloat), flexible(minimum: CGFloat = 10, maximum: CGFloat = .infinity), adaptive(minimum: CGFloat, maximum: CGFloat = .infinity) }
    public var size: Size
    public var spacing: CGFloat?
    public var alignment: Alignment?
    public init(_ size: Size = .flexible(), spacing: CGFloat? = nil, alignment: Alignment? = nil) {
        self.size = size; self.spacing = spacing; self.alignment = alignment
    }
    public static let flexible = GridItem(.flexible(minimum: 10, maximum: .infinity))
    public static func fixed(_ w: CGFloat) -> GridItem { return GridItem(.fixed(w)) }
    public static func adaptive(minimum: CGFloat) -> GridItem { return GridItem(.adaptive(minimum: minimum, maximum: .infinity)) }
}

public struct GridRow<Content: View>: View, _SwiftUIViewNode {
    public var content: Content
    public var alignment: VerticalAlignment?
    public init(alignment: VerticalAlignment? = nil, @ViewBuilder content: () -> Content) {
        self.content = content(); self.alignment = alignment
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "GridRow")
        n.add(_renderAny(content))
        return n
    }
}

public struct Grid<Content: View>: View, _SwiftUIViewNode {
    public var content: Content
    public var alignment: Alignment
    public var horizontalSpacing: CGFloat
    public var verticalSpacing: CGFloat
    public init(alignment: Alignment = .center, horizontalSpacing: CGFloat? = nil, verticalSpacing: CGFloat? = nil, @ViewBuilder content: () -> Content) {
        self.content = content()
        self.alignment = alignment
        self.horizontalSpacing = horizontalSpacing ?? 8
        self.verticalSpacing = verticalSpacing ?? 8
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Grid", props: ["hspacing": "\(horizontalSpacing)", "vspacing": "\(verticalSpacing)"])
        n.add(_renderAny(content)); return n
    }
}

public struct LazyVGrid<Content: View>: View, _SwiftUIViewNode {
    public var columns: [GridItem]
    public var spacing: CGFloat
    public var content: Content
    public init(columns: [GridItem], alignment: HorizontalAlignment = .center, spacing: CGFloat? = nil, pinnedViews: Int = 0, @ViewBuilder content: () -> Content) {
        self.columns = columns; self.spacing = spacing ?? 8; self.content = content()
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "LazyVGrid", props: ["columns": "\(columns.count)", "spacing": "\(spacing)"])
        n.add(_renderAny(content)); return n
    }
}

public struct LazyHGrid<Content: View>: View, _SwiftUIViewNode {
    public var rows: [GridItem]
    public var spacing: CGFloat
    public var content: Content
    public init(rows: [GridItem], alignment: VerticalAlignment = .center, spacing: CGFloat? = nil, pinnedViews: Int = 0, @ViewBuilder content: () -> Content) {
        self.rows = rows; self.spacing = spacing ?? 8; self.content = content()
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "LazyHGrid", props: ["rows": "\(rows.count)", "spacing": "\(spacing)"])
        n.add(_renderAny(content)); return n
    }
}

// MARK: - Layout protocol

public protocol Layout: Animatable {
    static var layoutProperties: LayoutProperties { get }
    associatedtype Cache = Void
    typealias Subviews = LayoutSubviews
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) -> CGSize
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache)
    func makeCache(subviews: Subviews) -> Cache
    func updateCache(_ cache: inout Cache, subviews: Subviews)
    func spacing(subviews: Subviews, cache: inout Cache) -> ViewSpacing
    func explicitAlignment(of guide: HorizontalAlignment, in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) -> CGFloat?
    func explicitAlignment(of guide: VerticalAlignment, in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) -> CGFloat?
    static func _makeLayoutView(root: _GraphValue<Self>, inputs: _ViewInputs, body: (_Graph, _ViewInputs) -> _ViewListOutputs) -> _ViewOutputs
}
public extension Layout where Cache == Void {
    func makeCache(subviews: Subviews) -> Void { return () }
    func updateCache(_ cache: inout Void, subviews: Subviews) {}
}
public extension Layout {
    static var layoutProperties: LayoutProperties { return LayoutProperties() }
    func updateCache(_ cache: inout Self.Cache, subviews: Self.Subviews) {}
    func spacing(subviews: Self.Subviews, cache: inout Self.Cache) -> ViewSpacing { return ViewSpacing() }
    func explicitAlignment(of guide: HorizontalAlignment, in bounds: CGRect, proposal: ProposedViewSize, subviews: Self.Subviews, cache: inout Self.Cache) -> CGFloat? { return nil }
    func explicitAlignment(of guide: VerticalAlignment, in bounds: CGRect, proposal: ProposedViewSize, subviews: Self.Subviews, cache: inout Self.Cache) -> CGFloat? { return nil }
    static func _makeLayoutView(root: _GraphValue<Self>, inputs: _ViewInputs, body: (_Graph, _ViewInputs) -> _ViewListOutputs) -> _ViewOutputs { return _ViewOutputs() }
    static func _makeAnimatable(value: inout _GraphValue<Self>, inputs: _GraphInputs) {}
    var animatableData: EmptyAnimatableData {
        get { return EmptyAnimatableData() }
        set {}
    }
}

public struct ProposedViewSize: Equatable {
    public var width: CGFloat?
    public var height: CGFloat?
    public init(width: CGFloat? = nil, height: CGFloat? = nil) { self.width = width; self.height = height }
    public static let unspecified = ProposedViewSize()
    public static let zero = ProposedViewSize(width: 0, height: 0)
    public static let infinity = ProposedViewSize(width: .infinity, height: .infinity)
    @inlinable public func replacingUnspecifiedDimensions(by size: CGSize = CGSize(width: 10, height: 10)) -> CGSize {
        return CGSize(width: width ?? size.width, height: height ?? size.height)
    }
}

public struct LayoutSubviews: RandomAccessCollection, Equatable {
    public typealias SubSequence = LayoutSubviews
    public typealias Element = LayoutSubview
    public typealias Index = Int
    public typealias Indices = Range<LayoutSubviews.Index>
    public typealias Iterator = IndexingIterator<LayoutSubviews>
    public var nodes: [_VNode]
    public var sizes: [CGSize]
    public var layoutDirection: LayoutDirection
    public init(nodes: [_VNode], sizes: [CGSize], layoutDirection: LayoutDirection = .leftToRight) {
        self.nodes = nodes; self.sizes = sizes; self.layoutDirection = layoutDirection
    }
    public var count: Int { return nodes.count }
    public var startIndex: Int { return 0 }
    public var endIndex: Int { return nodes.count }
    public func index(after i: LayoutSubviews.Index) -> LayoutSubviews.Index { return i + 1 }
    public func index(before i: LayoutSubviews.Index) -> LayoutSubviews.Index { return i - 1 }
    public subscript(i: Int) -> LayoutSubview { return LayoutSubview(node: nodes[i], size: sizes[i]) }
    public subscript(bounds: Range<Int>) -> LayoutSubviews {
        return LayoutSubviews(nodes: Array(nodes[bounds]), sizes: Array(sizes[bounds]), layoutDirection: layoutDirection)
    }
    public subscript<S: Sequence>(indices: S) -> LayoutSubviews where S.Element == Int {
        return LayoutSubviews(nodes: indices.map { nodes[$0] }, sizes: indices.map { sizes[$0] }, layoutDirection: layoutDirection)
    }
    public static func == (lhs: LayoutSubviews, rhs: LayoutSubviews) -> Bool {
        return lhs.nodes.count == rhs.nodes.count && lhs.sizes == rhs.sizes
    }
}

public struct LayoutSubview: Equatable {
    public var node: _VNode
    public var size: CGSize
    public init(node: _VNode, size: CGSize) { self.node = node; self.size = size }
    public func _trait<K: _ViewTraitKey>(key: K.Type) -> K.Value { return K.defaultValue }
    public subscript<K: LayoutValueKey>(key: K.Type) -> K.Value { return K.defaultValue }
    public var priority: Double { return 0 }
    public var spacing: ViewSpacing { return ViewSpacing() }
    public func dimensions(in proposal: ProposedViewSize) -> ViewDimensions {
        let s = sizeThatFits(proposal)
        return ViewDimensions(width: s.width, height: s.height)
    }
    public func sizeThatFits(_ proposal: ProposedViewSize) -> CGSize {
        if proposal.width == nil && proposal.height == nil { return size }
        return CGSize(width: proposal.width ?? size.width, height: proposal.height ?? size.height)
    }
    public func place(at position: CGPoint, anchor: UnitPoint = .topLeading, proposal: ProposedViewSize = .unspecified) {
        node.props["_place"] = "\(position.x),\(position.y),\(proposal.width.map { "\($0)" } ?? "nil"),\(proposal.height.map { "\($0)" } ?? "nil")"
    }
    public static func == (a: LayoutSubview, b: LayoutSubview) -> Bool {
        return a.node === b.node && a.size == b.size
    }
}

public struct AnyLayout {
    public var _size: (ProposedViewSize, [CGSize]) -> CGSize
    public var _place: (CGRect, [CGSize]) -> [CGRect]
    public var layoutKind: String
    public init<L: Layout>(_ layout: L) {
        self.layoutKind = "\(L.self)" 
        _size = { proposal, sizes in
            var total = CGSize.zero
            var subviews: [LayoutSubview] = []
            for sz in sizes { subviews.append(LayoutSubview(node: _VNode(kind: "Empty"), size: sz)) }
            var cache = layout.makeCache(subviews: LayoutSubviews(nodes: subviews.map { $0.node }, sizes: sizes))
            return layout.sizeThatFits(proposal: proposal, subviews: LayoutSubviews(nodes: subviews.map { $0.node }, sizes: sizes), cache: &cache)
        }
        _place = { bounds, sizes in
            return sizes.map { sz in CGRect(x: bounds.minX, y: bounds.minY, width: sz.width, height: sz.height) }
        }
        _ = layout
    }
    public struct Cache { public init() {} }
    public typealias AnimatableData = _AnyAnimatableData
    public typealias Subviews = LayoutSubviews
    public var animatableData: AnyLayout.AnimatableData {
        get { return _AnyAnimatableData() }
        set {}
    }
    public func makeCache(subviews: Subviews) -> Cache { return Cache() }
    public func updateCache(_ cache: inout Cache, subviews: Subviews) {}
    public func spacing(subviews: Subviews, cache: inout Cache) -> ViewSpacing { return ViewSpacing() }
    public func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) -> CGSize {
        let sizes = subviews.sizes
        return _size(proposal, sizes)
    }
    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) {
        let rects = _place(bounds, subviews.sizes)
        for (i, r) in rects.enumerated() where i < subviews.count {
            subviews[i].place(at: CGPoint(x: r.minX, y: r.minY), proposal: proposal)
        }
    }
    public func explicitAlignment(of guide: HorizontalAlignment, in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) -> CGFloat? { return nil }
    public func explicitAlignment(of guide: VerticalAlignment, in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) -> CGFloat? { return nil }
}

@frozen public struct _AnyAnimatableData: VectorArithmetic {
    var value: Any
    public init() { value = 0.0 }
    public init(_ value: Any) { self.value = value }
    public static var zero: _AnyAnimatableData { return _AnyAnimatableData() }
    public static func == (lhs: _AnyAnimatableData, rhs: _AnyAnimatableData) -> Bool { return String(describing: lhs.value) == String(describing: rhs.value) }
    public static func += (lhs: inout _AnyAnimatableData, rhs: _AnyAnimatableData) {}
    public static func -= (lhs: inout _AnyAnimatableData, rhs: _AnyAnimatableData) {}
    public static func + (lhs: _AnyAnimatableData, rhs: _AnyAnimatableData) -> _AnyAnimatableData { return lhs }
    public static func - (lhs: _AnyAnimatableData, rhs: _AnyAnimatableData) -> _AnyAnimatableData { return lhs }
    public mutating func scale(by rhs: Double) {}
    public var magnitudeSquared: Double { return 0 }
}

public struct _LayoutContainer<L: Layout, Content: View>: View, _SwiftUIViewNode {
    public var layout: L
    public var content: Content
    public init(_ layout: L, @ViewBuilder content: () -> Content) {
        self.layout = layout; self.content = content()
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "LayoutContainer")
        n.layout = layout
        let lay = layout
        n.layoutSize = { proposal, sizes in
            let kids = _flatten(n.children)
            var cache = lay.makeCache(subviews: LayoutSubviews(nodes: kids, sizes: sizes))
            return lay.sizeThatFits(proposal: proposal, subviews: LayoutSubviews(nodes: kids, sizes: sizes), cache: &cache)
        }
        n.layoutPlace = { bounds, proposal, sizes in
            let kids = _flatten(n.children)
            var cache = lay.makeCache(subviews: LayoutSubviews(nodes: kids, sizes: sizes))
            lay.placeSubviews(in: bounds, proposal: proposal, subviews: LayoutSubviews(nodes: kids, sizes: sizes), cache: &cache)
        }
        n.add(_renderAny(content))
        return n
    }
}
public struct VStackLayout: Layout {
    public typealias AnimatableData = EmptyAnimatableData
    public typealias Cache = Void
    public static var layoutProperties: LayoutProperties { var p = LayoutProperties(); p.stackOrientation = .vertical; return p }
    public var alignment: HorizontalAlignment
    public var spacing: CGFloat?
    public init(alignment: HorizontalAlignment = .center, spacing: CGFloat? = nil) { self.alignment = alignment; self.spacing = spacing }
    public func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
        var w: CGFloat = 0, h: CGFloat = 0
        for i in 0..<subviews.count { w = max(w, subviews[i].size.width); h += subviews[i].size.height }
        h += (spacing ?? 8) * CGFloat(max(0, subviews.count - 1))
        return CGSize(width: proposal.width ?? w, height: proposal.height ?? h)
    }
    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
        var y = bounds.minY
        for i in 0..<subviews.count {
            let s = subviews[i].size
            var x = bounds.minX
            if alignment == .center { x = bounds.minX + (bounds.width - s.width) / 2 }
            else if alignment == .trailing { x = bounds.minX + bounds.width - s.width }
            subviews[i].place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(width: s.width, height: s.height))
            y += s.height + (spacing ?? 8)
        }
    }
}
public struct HStackLayout: Layout {
    public typealias AnimatableData = EmptyAnimatableData
    public typealias Cache = Void
    public static var layoutProperties: LayoutProperties { var p = LayoutProperties(); p.stackOrientation = .horizontal; return p }
    public var alignment: VerticalAlignment
    public var spacing: CGFloat?
    public init(alignment: VerticalAlignment = .center, spacing: CGFloat? = nil) { self.alignment = alignment; self.spacing = spacing }
    public func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
        var w: CGFloat = 0, h: CGFloat = 0
        for i in 0..<subviews.count { w += subviews[i].size.width; h = max(h, subviews[i].size.height) }
        w += (spacing ?? 8) * CGFloat(max(0, subviews.count - 1))
        return CGSize(width: proposal.width ?? w, height: proposal.height ?? h)
    }
    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
        var x = bounds.minX
        for i in 0..<subviews.count {
            let s = subviews[i].size
            var y = bounds.minY
            if alignment == .center { y = bounds.minY + (bounds.height - s.height) / 2 }
            else if alignment == .bottom { y = bounds.minY + bounds.height - s.height }
            subviews[i].place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(width: s.width, height: s.height))
            x += s.width + (spacing ?? 8)
        }
    }
}

extension View {
    public func alignmentGuide(_ g: HorizontalAlignment, computeValue: @escaping (ViewDimensions) -> CGFloat) -> some View {
        var m = _Mod(name: "alignmentGuide", args: ["guide": g.raw, "axis": "h"]); m.alignmentGuideClosure = computeValue
        return _ModifiedView(self, m)
    }
    public func alignmentGuide(_ g: VerticalAlignment, computeValue: @escaping (ViewDimensions) -> CGFloat) -> some View {
        var m = _Mod(name: "alignmentGuide", args: ["guide": g.raw, "axis": "v"]); m.alignmentGuideClosure = computeValue
        return _ModifiedView(self, m)
    }
}
public struct ViewDimensions: Equatable {
    public var width: CGFloat
    public var height: CGFloat
    public init(width: CGFloat = 0, height: CGFloat = 0) { self.width = width; self.height = height }
    public subscript(guide: HorizontalAlignment) -> CGFloat { return width / 2 }
    public subscript(guide: VerticalAlignment) -> CGFloat { return height / 2 }
    public subscript(explicit g: HorizontalAlignment) -> CGFloat? { return nil }
    public subscript(explicit g: VerticalAlignment) -> CGFloat? { return nil }
}

// MARK: - Controls

@frozen public struct Button<Label: View>: View, _SwiftUIViewNode {
    public var role: ButtonRole?
    public var action: () -> Void
    public var label: Label
    @inlinable public init(role: ButtonRole? = nil, action: @escaping () -> Void, @ViewBuilder label: () -> Label) {
        self.role = role; self.action = action; self.label = label()
    }
    @inlinable public init(action: @escaping () -> Void, @ViewBuilder label: () -> Label) {
        self.role = nil; self.action = action; self.label = label()
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Button", props: ["role": role?.name ?? ""])
        n.action = action
        n.add(_renderAny(label))
        return n
    }
}
public struct ButtonRole: Equatable, Sendable {
    public let name: String
    public init(name: String) { self.name = name }
    public static let destructive = ButtonRole(name: "destructive")
    public static let cancel = ButtonRole(name: "cancel")
}
extension Button where Label == Text {
    @inlinable public init(_ titleKey: LocalizedStringKey, action: @escaping () -> Void) {
        self.init(action: action, label: { Text(titleKey) })
    }
    @inlinable @_disfavoredOverload public init<S: StringProtocol>(_ title: S, action: @escaping () -> Void) {
        self.init(action: action, label: { Text(title) })
    }
    @inlinable public init(_ titleKey: LocalizedStringKey, role: ButtonRole?, action: @escaping () -> Void) {
        self.init(role: role, action: action, label: { Text(titleKey) })
    }
    @inlinable @_disfavoredOverload public init<S: StringProtocol>(_ title: S, role: ButtonRole?, action: @escaping () -> Void) {
        self.init(role: role, action: action, label: { Text(title) })
    }
}
extension Button where Label == Image {
    @inlinable public init(action: @escaping () -> Void, @ViewBuilder label: () -> Image) {
        self.role = nil; self.action = action; self.label = label()
    }
}

public struct Toggle<Label: View>: View, _SwiftUIViewNode {
    private var binding: Binding<Bool>
    public var label: Label
    public init(isOn: Binding<Bool>, @ViewBuilder label: () -> Label) {
        self.binding = isOn; self.label = label()
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Toggle", props: ["isOn": binding.wrappedValue ? "1" : "0"])
        n.toggleAction = { self.binding.wrappedValue.toggle() }
        n.add(_renderAny(label)); return n
    }
}
extension Toggle where Label == Text {
    public init(isOn: Binding<Bool>, label: () -> Text) { self.binding = isOn; self.label = label() }
    public init(_ title: String, isOn: Binding<Bool>) { self.binding = isOn; self.label = Text(title) }
}

public struct Slider<Label: View, ValueLabel: View>: View, _SwiftUIViewNode {
    fileprivate var value: Binding<Double>
    public var bounds: ClosedRange<Double>
    public var step: Double?
    public var label: Label
    public var minimumValueLabel: ValueLabel?
    public var maximumValueLabel: ValueLabel?
    public init(value: Binding<Double>, in bounds: ClosedRange<Double> = 0...1, step: Double? = nil, @ViewBuilder label: () -> Label, @ViewBuilder minimumValueLabel: () -> ValueLabel, @ViewBuilder maximumValueLabel: () -> ValueLabel) {
        self.value = value; self.bounds = bounds; self.step = step; self.label = label()
        self.minimumValueLabel = minimumValueLabel(); self.maximumValueLabel = maximumValueLabel()
    }
    public init(value: Binding<Double>, in bounds: ClosedRange<Double> = 0...1, step: Double? = nil, @ViewBuilder label: () -> Label) where ValueLabel == EmptyView {
        self.value = value; self.bounds = bounds; self.step = step; self.label = label()
        self.minimumValueLabel = nil; self.maximumValueLabel = nil
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Slider", props: ["value": "\(value.wrappedValue)", "min": "\(bounds.lowerBound)", "max": "\(bounds.upperBound)", "label": _labelText(_renderAny(label))])
        n.setDouble = { v in self.value.wrappedValue = v }
        n.add(_renderAny(label))
        return n
    }
}
extension Slider where Label == EmptyView, ValueLabel == EmptyView {
    public init(value: Binding<Double>, in bounds: ClosedRange<Double> = 0...1, step: Double? = nil) {
        self.value = value; self.bounds = bounds; self.step = step; self.label = EmptyView() as! Label
        self.minimumValueLabel = nil; self.maximumValueLabel = nil
    }
    public init<V: BinaryFloatingPoint>(value: Binding<V>, in bounds: ClosedRange<V> = 0...1, onEditingChanged: @escaping (Bool) -> Void = { _ in }) where V.Stride: BinaryFloatingPoint {
        self.value = Binding(get: { Double(value.wrappedValue) }, set: { value.wrappedValue = V($0) })
        self.bounds = Double(bounds.lowerBound)...Double(bounds.upperBound); self.step = nil
        self.label = EmptyView() as! Label; self.minimumValueLabel = nil; self.maximumValueLabel = nil
        _ = onEditingChanged
    }
}
extension Slider where Label == Text, ValueLabel == EmptyView {
    public init(_ titleKey: LocalizedStringKey, value: Binding<Double>, in bounds: ClosedRange<Double> = 0...1) {
        self.value = value; self.bounds = bounds; self.step = nil; self.label = Text(titleKey)
        self.minimumValueLabel = nil; self.maximumValueLabel = nil
    }
    @_disfavoredOverload public init<S: StringProtocol>(_ title: S, value: Binding<Double>, in bounds: ClosedRange<Double> = 0...1) {
        self.value = value; self.bounds = bounds; self.step = nil; self.label = Text(title)
        self.minimumValueLabel = nil; self.maximumValueLabel = nil
    }
}

public struct Stepper<Label: View>: View, _SwiftUIViewNode {
    private var value: Binding<Int>
    public var label: Label
    public var bounds: ClosedRange<Int>?
    public var step: Int
    public init(value: Binding<Int>, @ViewBuilder label: () -> Label) {
        self.value = value; self.label = label(); self.bounds = nil; self.step = 1
    }
    public init(value: Binding<Int>, in bounds: ClosedRange<Int>, step: Int = 1, @ViewBuilder label: () -> Label) {
        self.value = value; self.label = label(); self.bounds = bounds; self.step = step
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Stepper", props: ["value": "\(value.wrappedValue)"])
        n.senderAction = { sender in
            if let tag = (sender as? NSView)?.tag {
                var v = self.value.wrappedValue + (tag == 1 ? self.step : -self.step)
                if let b = self.bounds { v = max(b.lowerBound, min(b.upperBound, v)) }
                self.value.wrappedValue = v
            }
        }
        n.add(_renderAny(label)); return n
    }
}
extension Stepper where Label == Text {
    public init(value: Binding<Int>, in bounds: ClosedRange<Int>, label: () -> Text) {
        self.value = value; self.label = label(); self.bounds = bounds; self.step = 1
    }
    public init(_ title: String, value: Binding<Int>) {
        self.value = value; self.label = Text(title); self.bounds = nil; self.step = 1
    }
    public init(_ title: String, value: Binding<Int>, in bounds: ClosedRange<Int>) {
        self.value = value; self.label = Text(title); self.bounds = bounds; self.step = 1
    }
}

@frozen public struct TextField<Label: View>: View, _SwiftUIViewNode {
    public var label: Label
    public var text: Binding<String>
    public var onEditingChanged: (Bool) -> Void
    public var onCommit: (() -> Void)?
    public var prompt: Text?
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "TextField", props: ["title": "\(Label.self)", "text": text.wrappedValue])
        n.setString = { s in self.text.wrappedValue = s }
        n.add(_renderAny(label))
        return n
    }
}
extension TextField {
    public init(@ViewBuilder label: () -> Label, text: Binding<String>, prompt: Text? = nil) {
        self.label = label(); self.text = text; self.onEditingChanged = { _ in }; self.onCommit = nil; self.prompt = prompt
    }
}
extension TextField where Label == Text {
    public init(_ title: String, text: Binding<String>, prompt: Text? = nil) {
        self.init(label: { Text(title) }, text: text, prompt: prompt)
    }
    public init(_ titleKey: LocalizedStringKey, text: Binding<String>, axis: Axis) {
        self.init(label: { Text(titleKey.key) }, text: text)
    }
    public init(_ titleKey: LocalizedStringKey, text: Binding<String>, prompt: Text? = nil, axis: Axis) {
        self.init(label: { Text(titleKey.key) }, text: text, prompt: prompt)
    }
    public init(_ title: String, text: Binding<String>, axis: Axis) {
        self.init(label: { Text(title) }, text: text)
    }
    public init(_ titleKey: LocalizedStringKey, text: Binding<String>, axis: Axis, onEditingChanged: @escaping (Bool) -> Void = { _ in }) {
        self.init(label: { Text(titleKey.key) }, text: text)
        self.onEditingChanged = onEditingChanged
    }
}
extension TextField where Label == Text {
}

public struct SecureField<Label: View>: View, _SwiftUIViewNode {
    fileprivate var text: Binding<String>
    public var label: Label
    public var onCommit: (() -> Void)?
    public init(text: Binding<String>, @ViewBuilder label: () -> Label) {
        self.text = text; self.label = label(); self.onCommit = nil
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "SecureField", props: ["title": _labelText(_renderAny(label)), "text": text.wrappedValue])
        n.setString = { s in self.text.wrappedValue = s }
        return n
    }
}
extension SecureField where Label == Text {
}

public struct ProgressView<Label: View, CurrentValueLabel: View>: View, _SwiftUIViewNode {
    public var label: Label
    public var currentValueLabel: CurrentValueLabel
    public var value: Double?
    public var total: Double
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "ProgressView", props: ["label": "\(Label.self)", "value": value.map { "\($0)" } ?? "", "total": "\(total)"])
        n.add(_renderAny(label)); n.add(_renderAny(currentValueLabel))
        return n
    }
}
extension ProgressView where Label == EmptyView, CurrentValueLabel == EmptyView {
    public init(value: Double?, total: Double = 1.0) { self.label = EmptyView() as! Label; self.currentValueLabel = EmptyView() as! CurrentValueLabel; self.value = value; self.total = total }
}
extension ProgressView {
    public init<V: BinaryFloatingPoint>(value: V?, total: V = 1.0) where Label == EmptyView, CurrentValueLabel == EmptyView {
        self.label = EmptyView() as! Label; self.currentValueLabel = EmptyView() as! CurrentValueLabel
        self.value = value.map { Double($0) }; self.total = Double(total)
    }
}
extension ProgressView where CurrentValueLabel == EmptyView {
    public init() where Label == EmptyView { self.label = EmptyView() as! Label; self.currentValueLabel = EmptyView() as! CurrentValueLabel; self.value = nil; self.total = 1 }
    public init(@ViewBuilder label: () -> Label) {
        self.label = label(); self.currentValueLabel = EmptyView() as! CurrentValueLabel; self.value = nil; self.total = 1
    }
    public init(@ViewBuilder label: () -> Label, value: Double?, total: Double = 1.0) {
        self.label = label(); self.currentValueLabel = EmptyView() as! CurrentValueLabel; self.value = value; self.total = total
    }
}
extension ProgressView where Label == Text, CurrentValueLabel == EmptyView {
    public init(_ labelKey: LocalizedStringKey, value: Double? = nil, total: Double = 1.0) {
        self.label = Text(labelKey.key) as! Label; self.currentValueLabel = EmptyView() as! CurrentValueLabel; self.value = value; self.total = total
    }
    public init(_ label: String, value: Double? = nil, total: Double = 1.0) {
        self.label = Text(label) as! Label; self.currentValueLabel = EmptyView() as! CurrentValueLabel; self.value = value; self.total = total
    }
    public init(_ label: String, value: Double, total: Double = 1.0) {
        self.label = Text(label) as! Label; self.currentValueLabel = EmptyView() as! CurrentValueLabel; self.value = value; self.total = total
    }
    public init(_ labelKey: LocalizedStringKey, value: Double) {
        self.label = Text(labelKey.key) as! Label; self.currentValueLabel = EmptyView() as! CurrentValueLabel; self.value = value; self.total = 1
    }
}
extension ProgressView {
    public init(@ViewBuilder label: () -> Label, @ViewBuilder currentValueLabel: () -> CurrentValueLabel, value: Double?, total: Double = 1.0) {
        self.label = label(); self.currentValueLabel = currentValueLabel(); self.value = value; self.total = total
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
    @_disfavoredOverload public init(_ titleKey: LocalizedStringKey, selection: Binding<SelectionValue>, @ViewBuilder content: () -> Content) {
        self.selection = selection; self.label = Text(titleKey); self.content = content()
    }
}

public struct Label<Title: View, Icon: View>: View, _SwiftUIViewNode {
    public var title: Title
    public var icon: Icon
    public typealias Body = Never
    public init(@ViewBuilder title: () -> Title, @ViewBuilder icon: () -> Icon) {
        self.title = title(); self.icon = icon()
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Label")
        n.add(_renderAny(icon)); n.add(_renderAny(title)); return n
    }
}
extension Label where Title == Text, Icon == Image {
    public init(_ titleKey: String, systemImage: String) {
        self.title = Text(titleKey); self.icon = Image(systemName: systemImage)
    }
    public init(_ titleKey: String, image: String) {
        self.title = Text(titleKey); self.icon = Image(image)
    }
    public init(_ titleKey: LocalizedStringKey, image name: String) {
        self.title = Text(titleKey); self.icon = Image(name)
    }
    public init(_ titleKey: LocalizedStringKey, systemImage name: String) {
        self.title = Text(titleKey); self.icon = Image(systemName: name)
    }
    public init<S: StringProtocol>(_ title: S, image name: String) {
        self.title = Text(String(title)); self.icon = Image(name)
    }
    public init<S: StringProtocol>(_ title: S, systemImage name: String) {
        self.title = Text(String(title)); self.icon = Image(systemName: name)
    }
}
extension Label where Title == Text, Icon == Image {
    public init(_ titleKey: String, systemImage: String, icon: () -> Image) {
        self.title = Text(titleKey); self.icon = icon()
    }
}

public struct Canvas<Symbols: View>: View, _SwiftUIViewNode {
    public var renderer: (GraphicsContext, CGSize) -> Void
    public var symbols: Symbols
    public var isOpaque: Bool = false
    public var colorMode: ColorRenderingMode = .nonLinear
    public var rendersAsynchronously: Bool = false
    public init(opaque: Bool = false, colorMode: ColorRenderingMode = .nonLinear, rendersAsynchronously: Bool = false,
                renderer: @escaping (GraphicsContext, CGSize) -> Void, @ViewBuilder symbols: () -> Symbols) {
        self.renderer = renderer; self.symbols = symbols()
        self.isOpaque = opaque; self.colorMode = colorMode; self.rendersAsynchronously = rendersAsynchronously
    }
    public init(opaque: Bool = false, colorMode: ColorRenderingMode = .nonLinear, rendersAsynchronously: Bool = false,
                renderer: @escaping (CGContext, CGSize) -> Void, @ViewBuilder symbols: () -> Symbols) {
        self.renderer = { ctx, size in renderer(ctx.cgContext, size) }; self.symbols = symbols()
        self.isOpaque = opaque; self.colorMode = colorMode; self.rendersAsynchronously = rendersAsynchronously
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Canvas")
        n.canvasRenderer = { cg, size in
            renderer(GraphicsContext(ctx: cg), size)
        }
        return n
    }
}
extension Canvas where Symbols == EmptyView {
    public init(opaque: Bool = false, colorMode: ColorRenderingMode = .nonLinear, rendersAsynchronously: Bool = false,
                renderer: @escaping (inout GraphicsContext, CGSize) -> Void) {
        self.renderer = { ctx, size in
            var c = ctx
            renderer(&c, size)
        }
        self.symbols = EmptyView() as! Symbols
        self.isOpaque = opaque; self.colorMode = colorMode; self.rendersAsynchronously = rendersAsynchronously
    }
    public init(opaque: Bool = false, colorMode: ColorRenderingMode = .nonLinear, rendersAsynchronously: Bool = false,
                renderer: @escaping (CGContext, CGSize) -> Void) {
        self.renderer = { ctx, size in renderer(ctx.cgContext, size) }
        self.symbols = EmptyView() as! Symbols
        self.isOpaque = opaque; self.colorMode = colorMode; self.rendersAsynchronously = rendersAsynchronously
    }
}

public struct CanvasProxy {
    public var size: CGSize
}

public struct Link<Label: View>: View, _SwiftUIViewNode {
    public var destination: String
    public var url: URL? = nil
    public var label: Label
    public init(destination: URL, @ViewBuilder label: () -> Label) {
        self.destination = destination.absoluteString; self.url = destination; self.label = label()
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Link", props: ["destination": destination])
        n.add(_renderAny(label)); return n
    }
}
extension Link where Label == Text {
    public init(_ titleKey: String, destination: URL) {
        self.destination = destination.absoluteString; self.url = destination; self.label = Text(titleKey)
    }
    @_disfavoredOverload public init<S: StringProtocol>(_ title: S, destination: URL) {
        self.destination = destination.absoluteString; self.url = destination; self.label = Text(String(title))
    }
    public init(_ titleKey: LocalizedStringKey, destination: URL) {
        self.destination = destination.absoluteString; self.url = destination; self.label = Text(titleKey)
    }
}

public struct GroupBox<Label: View, Content: View>: View, _SwiftUIViewNode {
    public var label: Label
    public var content: Content
    public init(@ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        self.content = content(); self.label = label()
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "GroupBox")
        n.add(_renderAny(label)); n.add(_renderAny(content)); return n
    }
}
extension GroupBox where Label == EmptyView {
    public init(@ViewBuilder content: () -> Content) {
        self.content = content(); self.label = EmptyView() as! Label
    }
}
extension GroupBox where Label == Text {
    public init(_ titleKey: String, @ViewBuilder content: () -> Content) {
        self.label = Text(titleKey); self.content = content()
    }
    public init(_ titleKey: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.label = Text(titleKey); self.content = content()
    }
}

public struct Form<Content: View>: View, _SwiftUIViewNode {
    public var content: Content
    public init(@ViewBuilder content: () -> Content) { self.content = content() }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Form")
        n.add(_renderAny(content)); return n
    }
}

public struct ColorPicker<Label: View>: View, _SwiftUIViewNode {
    private var selection: Binding<Color>
    public var label: Label
    public var supportsOpacity: Bool
    public init(selection: Binding<Color>, supportsOpacity: Bool = true, @ViewBuilder label: () -> Label) {
        self.selection = selection; self.supportsOpacity = supportsOpacity; self.label = label()
    }
    public init(selection: Binding<CGColor>, supportsOpacity: Bool = true, @ViewBuilder label: () -> Label) {
        let cg = selection.wrappedValue
        let comps = cg.components
        let col = Color(red: Double(comps.count > 0 ? comps[0] : 0), green: Double(comps.count > 1 ? comps[1] : 0), blue: Double(comps.count > 2 ? comps[2] : 0), opacity: Double(comps.count > 3 ? comps[3] : 1))
        self.selection = Binding.constant(col); self.supportsOpacity = supportsOpacity; self.label = label()
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "ColorPicker", props: ["title": _labelText(_renderAny(label)), "hex": selection.wrappedValue.hexString])
        n.add(_renderAny(label))
        return n
    }
}
extension ColorPicker where Label == Text {
    public init(_ titleKey: LocalizedStringKey, selection: Binding<Color>, supportsOpacity: Bool = true) {
        self.selection = selection; self.supportsOpacity = supportsOpacity; self.label = Text(titleKey)
    }
    @_disfavoredOverload public init<S: StringProtocol>(_ title: S, selection: Binding<Color>, supportsOpacity: Bool = true) {
        self.selection = selection; self.supportsOpacity = supportsOpacity; self.label = Text(title)
    }
}

public struct NavigationStack<Data, Root: View>: View, _SwiftUIViewNode {
    public var content: Root
    public var path: Binding<[String]>?
    public init(@ViewBuilder root: () -> Root) where Data == NavigationPath { self.content = root(); self.path = nil }
    public init(path: Binding<NavigationPath>, @ViewBuilder root: () -> Root) where Data == NavigationPath {
        self.content = root()
        self.path = Binding(get: { [] }, set: { _ in })
    }
    public init(path: Binding<[String]>, @ViewBuilder root: () -> Root) where Data == [String] {
        self.content = root(); self.path = path
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "NavigationStack")
        n.navPath = path
        n.add(_renderAny(content)); return n
    }
}

public struct NavigationLink<Label: View, Destination: View>: View, _SwiftUIViewNode {
    public var destination: Destination?
    public var label: Label
    public var value: String?
    public var action: (() -> Void)?
    public init(@ViewBuilder destination: () -> Destination, @ViewBuilder label: () -> Label) {
        self.destination = destination(); self.label = label(); self.value = nil; self.action = nil
    }
    public init(_ title: String, destination: Destination, @ViewBuilder label: () -> Label) where Label == Text {
        self.destination = destination; self.label = Text(title); self.value = nil; self.action = nil
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "NavigationLink", props: ["value": value ?? ""])
        n.navValue = value
        if let d = destination { n.add(_renderAny(d)) }
        n.add(_renderAny(label)); return n
    }
}
extension NavigationLink where Label == Text {
    public init(_ title: String, @ViewBuilder destination: () -> Destination) {
        self.destination = destination(); self.label = Text(title); self.value = nil; self.action = nil
    }
}
extension NavigationLink where Destination == EmptyView {
    public init(value: String, @ViewBuilder label: () -> Label) {
        self.destination = nil; self.label = label(); self.value = value; self.action = nil
    }
}
extension NavigationLink where Destination == EmptyView, Label == Text {
    public init(_ title: String, value: String) {
        self.destination = nil; self.label = Text(title); self.value = value; self.action = nil
    }
}

public struct NavigationSplitView<Sidebar: View, Content: View, Detail: View>: View, _SwiftUIViewNode {
    public var sidebar: Sidebar
    public var content: Content
    public var detail: Detail
    public var columnVisibility: String
    public init(columnVisibility: String = "all", @ViewBuilder sidebar: () -> Sidebar, @ViewBuilder content: () -> Content, @ViewBuilder detail: () -> Detail) {
        self.sidebar = sidebar(); self.content = content(); self.detail = detail(); self.columnVisibility = columnVisibility
    }
    public init(@ViewBuilder sidebar: () -> Sidebar, @ViewBuilder detail: () -> Detail) where Content == EmptyView {
        self.sidebar = sidebar(); self.content = EmptyView() as! Content; self.detail = detail(); self.columnVisibility = "all"
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "NavigationSplitView", props: ["visibility": columnVisibility])
        n.add(_renderAny(sidebar)); n.add(_renderAny(content)); n.add(_renderAny(detail))
        return n
    }
}

public struct NavigationSplitViewVisibility: Equatable {
    public let raw: String
    public static let automatic = NavigationSplitViewVisibility(raw: "automatic")
    public static let all = NavigationSplitViewVisibility(raw: "all")
    public static let doubleColumn = NavigationSplitViewVisibility(raw: "doubleColumn")
    public static let detailOnly = NavigationSplitViewVisibility(raw: "detailOnly")
}

public struct NavigationView<Content: View>: View, _SwiftUIViewNode {
    public var content: Content
    public init(@ViewBuilder content: () -> Content) { self.content = content() }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { let n = _VNode(kind: "NavigationView"); n.add(_renderAny(content)); return n }
}

public struct TabView<SelectionValue: Hashable, Content: View>: View, _SwiftUIViewNode {
    public var content: Content
    public var selection: Binding<SelectionValue?>?
    public var intSelection: Binding<Int>?
    public var stringSelection: Binding<String>?
    public init(selection: Binding<SelectionValue?>?, @ViewBuilder content: () -> Content) {
        self.content = content(); self.selection = selection
        self.intSelection = selection as? Binding<Int>
        self.stringSelection = selection as? Binding<String>
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "TabView")
        n.tabSelection = intSelection
        if let s = selection { n.props["selectedValue"] = "\(s.wrappedValue)" }
        n.add(_renderAny(content))
        return n
    }
}
extension TabView where SelectionValue == Never {
    public init(@ViewBuilder content: () -> Content) {
        self.content = content(); self.selection = nil; self.intSelection = nil; self.stringSelection = nil
    }
}
extension TabView {
    public init<C: TabContent>(selection: Binding<SelectionValue>, @TabContentBuilder<SelectionValue> content: () -> C) where Content == TabContentBuilder<SelectionValue>.Content<C> {
        self.content = TabContentBuilder<SelectionValue>.Content(content())
        self.selection = Binding<SelectionValue?>(get: { Optional(selection.wrappedValue) }, set: { if let v = $0 { selection.wrappedValue = v } })
        self.intSelection = selection as? Binding<Int>
        self.stringSelection = selection as? Binding<String>
    }
}
extension TabView {
    public init(selection: Binding<Int>, @ViewBuilder content: () -> Content) where SelectionValue == Int {
        self.content = content(); self.selection = nil; self.intSelection = selection; self.stringSelection = nil
    }
    public init(selection: Binding<String>, @ViewBuilder content: () -> Content) where SelectionValue == String {
        self.content = content(); self.selection = nil; self.intSelection = nil; self.stringSelection = selection
    }
}

public struct Section<Parent, Content, Footer> {
    public var content: Content
    public var header: Parent
    public var footer: Footer
}
extension Section: View where Parent: View, Content: View, Footer: View {
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension Section: _SwiftUIViewNode where Parent: View, Content: View, Footer: View {
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Section")
        n.add(_renderAny(header)); n.add(_renderAny(content))
        if !(footer is EmptyView) { n.add(_renderAny(footer)) }
        return n
    }
}
extension Section where Parent: View, Content: View, Footer: View {
    public init(@ViewBuilder content: () -> Content, @ViewBuilder header: () -> Parent, @ViewBuilder footer: () -> Footer) {
        self.content = content(); self.header = header(); self.footer = footer()
    }
    public init(header: Parent, footer: Footer, @ViewBuilder content: () -> Content) {
        self.content = content(); self.header = header; self.footer = footer
    }
}
extension Section where Parent: View, Content: View, Footer == EmptyView {
    public init(@ViewBuilder content: () -> Content, @ViewBuilder header: () -> Parent) {
        self.content = content(); self.header = header(); self.footer = EmptyView() as! Footer
    }
    public init(header: Parent, @ViewBuilder content: () -> Content) {
        self.content = content(); self.header = header; self.footer = EmptyView() as! Footer
    }
}
extension Section where Parent == EmptyView, Content: View, Footer: View {
    public init(footer: Footer, @ViewBuilder content: () -> Content) {
        self.content = content(); self.header = EmptyView() as! Parent; self.footer = footer
    }
    public init(@ViewBuilder content: () -> Content, @ViewBuilder footer: () -> Footer) {
        self.content = content(); self.header = EmptyView() as! Parent; self.footer = footer()
    }
}
extension Section where Parent == EmptyView, Content: View, Footer == EmptyView {
    public init(@ViewBuilder content: () -> Content) { self.content = content(); self.header = EmptyView() as! Parent; self.footer = EmptyView() as! Footer }
}
extension Section where Parent == Text, Content: View, Footer == EmptyView {
    public init(_ titleKey: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.content = content(); self.header = Text(titleKey) as! Parent; self.footer = EmptyView() as! Footer
    }
    @_disfavoredOverload public init<S: StringProtocol>(_ title: S, @ViewBuilder content: () -> Content) {
        self.content = content(); self.header = Text(title) as! Parent; self.footer = EmptyView() as! Footer
    }
}
extension Section where Parent == Text, Content: View, Footer: View {
    public init(_ titleKey: LocalizedStringKey, @ViewBuilder content: () -> Content, @ViewBuilder footer: () -> Footer) {
        self.content = content(); self.header = Text(titleKey) as! Parent; self.footer = footer()
    }
    @_disfavoredOverload public init<S: StringProtocol>(_ title: S, @ViewBuilder content: () -> Content, @ViewBuilder footer: () -> Footer) {
        self.content = content(); self.header = Text(title) as! Parent; self.footer = footer()
    }
}
extension Section {
    public func contextMenu<M: View>(@ViewBuilder menuItems: @escaping () -> M) -> ModifiedContent<Self, _ContextMenuTableRowModifier<M>> {
        return ModifiedContent(content: self, modifier: _ContextMenuTableRowModifier(menuItems: menuItems))
    }
    public func itemProvider(_ action: (() -> NSItemProvider?)?) -> ModifiedContent<Self, ItemProviderTableRowModifier> {
        return ModifiedContent(content: self, modifier: ItemProviderTableRowModifier(action: action))
    }
}

public struct GeometryReader<Content: View>: View, _SwiftUIViewNode {
    public var content: (GeometryProxy) -> Content
    public init(@ViewBuilder content: @escaping (GeometryProxy) -> Content) { self.content = content }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "GeometryReader")
        n.geometryBuilder = { size in _renderAny(self.content(GeometryProxy(size: size))) }
        return n
    }
}

public struct GeometryProxy {
    public var size: CGSize
    public init(size: CGSize) { self.size = size }
    public func frame(in space: Int = 0) -> CGRect { return CGRect(origin: .zero, size: size) }
    public var safeAreaInsets: EdgeInsets { return EdgeInsets() }
}

// MARK: - Modifiers

public struct _ModifiedView<Content: View>: View, _SwiftUIViewNode {
    let content: Content
    let mod: _Mod
    init(_ content: Content, _ mod: _Mod) { self.content = content; self.mod = mod }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        var child: _VNode
        if let set = mod.keyPathSet, mod.name == "environment" {
            let prev = EnvironmentValues.current
            set(&EnvironmentValues.current)
            child = _renderAny(content)
            EnvironmentValues.current = prev
        } else if mod.name == "preferredColorScheme" {
            let prev = EnvironmentValues.current
            if let s = mod.args["scheme"], let cs = ColorScheme(rawValue: s) { EnvironmentValues.current.colorScheme = cs }
            child = _renderAny(content)
            EnvironmentValues.current = prev
        } else if mod.name == "dynamicTypeSize" {
            let prev = EnvironmentValues.current
            child = _renderAny(content)
            EnvironmentValues.current = prev
        } else {
            child = _renderAny(content)
        }
        let node = _VNode(kind: "Modified", props: ["mod": mod.name])
        node.mod = mod
        if let key = mod.prefKey {
            if let red = mod.prefReducer { node.prefReducers[key] = red }
            if let def = mod.prefDefault { node.prefDefaults[key] = def }
            if let act = mod.prefAction { node.prefActions.append((key, act)) }
        }
        node.add(child)
        return node
    }
}

private func _makeMod(_ name: String, _ args: [String: String] = [:], color: Color? = nil, action: (() -> Void)? = nil) -> _Mod {
    return _Mod(name: name, args: args, color: color, action: action)
}

// Apple-ABI modifier helper types (ViewModifier wrappers used by @inlinable modifiers).
@frozen public struct _EnvironmentKeyWritingModifier<Value>: ViewModifier {
    public var keyPath: WritableKeyPath<EnvironmentValues, Value>
    public var value: Value
    @inlinable public init(keyPath: WritableKeyPath<EnvironmentValues, Value>, value: Value) {
        self.keyPath = keyPath; self.value = value
    }
    public typealias Body = Never
}
extension _EnvironmentKeyWritingModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        if Value.self == Color?.self, let kp = keyPath as? WritableKeyPath<EnvironmentValues, Color?>, kp == \EnvironmentValues.foregroundColor {
            let c: Color? = (value as Any) as? Color
            let node = _VNode(kind: "Modified", props: ["mod": "foreground"])
            node.mod = _Mod(name: "foreground", args: ["hex": c?.hexString ?? "nil"], color: c)
            node.add(content())
            return node
        }
        if Value.self == Font?.self, let kp = keyPath as? WritableKeyPath<EnvironmentValues, Font?>, kp == \EnvironmentValues._font {
            let ff: Font = ((value as Any) as? Font) ?? .body
            let node = _VNode(kind: "Modified", props: ["mod": "font"])
            var fargs: [String: String] = ["size": "\(ff.size)", "weight": ff.weight.rawValue, "mono": ff.isMonospaced ? "1" : "0", "italic": ff.isItalic ? "1" : "0"]
            if let la = ff.provider.lineAscent, let ld = ff.provider.lineDescent { fargs["asc"] = "\(la)"; fargs["desc"] = "\(ld)" }
            if let wg = ff.provider.wghtAxis { fargs["wght"] = "\(wg)" }
            node.mod = _Mod(name: "font", args: fargs)
            node.add(content())
            return node
        }
        let kp = keyPath
        let v = value
        let prev = EnvironmentValues.current
        EnvironmentValues.current[keyPath: kp] = v
        let child = content()
        EnvironmentValues.current = prev
        let node = _VNode(kind: "Modified", props: ["mod": "environment"])
        node.mod = _Mod(name: "environment", keyPathSet: { env in env[keyPath: kp] = v })
        node.add(child)
        return node
    }
}
@frozen public struct _ForegroundStyleModifier<Style: ShapeStyle>: ViewModifier {
    public var style: Style
    @inlinable public init(style: Style) { self.style = style }
    public typealias Body = Never
}
extension _ForegroundStyleModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "foreground"])
        if let c = style as? Color {
            node.mod = _Mod(name: "foreground", args: ["hex": c.hexString], color: c)
        } else {
            node.mod = _Mod(name: "foreground", args: ["hex": "nil"], color: nil)
        }
        node.add(content())
        return node
    }
}
@frozen public struct _BackgroundModifier<Background: View>: ViewModifier {
    public var background: Background
    public var alignment: Alignment
    @inlinable public init(background: Background, alignment: Alignment = .center) {
        self.background = background; self.alignment = alignment
    }
    public typealias Body = Never
}
extension _BackgroundModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let n = _renderAny(background)
        let child = content()
        let node = _VNode(kind: "Modified", props: ["mod": "background.view"])
        node.mod = _Mod(name: "background.view", args: ["align": "\(alignment.h.raw)/\(alignment.v.raw)"], builder: { n })
        node.add(child)
        return node
    }
}
@frozen public struct _BackgroundStyleModifier<Style: ShapeStyle>: ViewModifier {
    public var style: Style
    public var ignoresSafeAreaEdges: Edge.Set
    @inlinable public init(style: Style, ignoresSafeAreaEdges: Edge.Set) {
        self.style = style; self.ignoresSafeAreaEdges = ignoresSafeAreaEdges
    }
    public typealias Body = Never
}
extension _BackgroundStyleModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let child = content()
        if let c = style as? Color {
            let node = _VNode(kind: "Modified", props: ["mod": "background.color"])
            node.mod = _Mod(name: "background.color", args: ["hex": c.hexString], color: c)
            node.add(child)
            return node
        }
        if let v = style as? any View {
            let n = _renderAny(v)
            let node = _VNode(kind: "Modified", props: ["mod": "background.view"])
            node.mod = _Mod(name: "background.view", builder: { n })
            node.add(child)
            return node
        }
        return child
    }
}
@frozen public struct _BackgroundShapeModifier<Style: ShapeStyle, Bounds: Shape>: ViewModifier {
    public var style: Style
    public var shape: Bounds
    public var fillStyle: FillStyle
    @inlinable public init(style: Style, shape: Bounds, fillStyle: FillStyle) {
        self.style = style; self.shape = shape; self.fillStyle = fillStyle
    }
    public typealias Body = Never
}
extension _BackgroundShapeModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let child = content()
        if let c = style as? Color {
            let node = _VNode(kind: "Modified", props: ["mod": "background.color"])
            node.mod = _Mod(name: "background.color", args: ["hex": c.hexString, "shape": "\(Bounds.self)"], color: c)
            node.add(child)
            return node
        }
        return child
    }
}

@frozen public struct _OpacityEffect: Equatable, Sendable {
    public var opacity: Double
    @inlinable public init(opacity: Double) { self.opacity = opacity }
    public var animatableData: Double {
        get { opacity }
        set { opacity = newValue }
    }
    public typealias AnimatableData = Double
    public typealias Body = Never
}
extension _OpacityEffect: ViewModifier {}
extension _OpacityEffect: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "opacity"])
        node.mod = _Mod(name: "opacity", args: ["value": "\(opacity)"])
        node.add(content())
        return node
    }
}
@frozen public struct _ShadowEffect: Equatable, Sendable {
    public var color: Color
    public var radius: CGFloat
    public var offset: CGSize
    @inlinable public init(color: Color, radius: CGFloat, offset: CGSize) {
        self.color = color; self.radius = radius; self.offset = offset
    }
    public typealias Body = Never
}
extension _ShadowEffect: ViewModifier {}
extension _ShadowEffect: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "shadow"])
        node.mod = _Mod(name: "shadow", args: ["radius": "\(radius)", "x": "\(offset.width)", "y": "\(offset.height)"], color: color)
        node.add(content())
        return node
    }
}
@frozen public struct _ClipEffect<ClipShape: Shape> {
    public var shape: ClipShape
    public var style: FillStyle
    @inlinable public init(shape: ClipShape, style: FillStyle = FillStyle()) {
        self.shape = shape; self.style = style
    }
    public typealias Body = Never
}
extension _ClipEffect: ViewModifier {}
extension _ClipEffect: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "clip"])
        var mod = _Mod(name: "clip", args: ["shape": "\(ClipShape.self)"])
        mod.clipShape = shape
        node.mod = mod
        node.add(content())
        return node
    }
}

// Layout / appearance modifiers
extension View {
    @inlinable public func frame(width: CGFloat? = nil, height: CGFloat? = nil, alignment: Alignment = .center) -> some View {
        return modifier(_FrameLayout(width: width, height: height, alignment: alignment))
    }
    @inlinable public func frame() -> some View {
        return frame(width: nil, height: nil, alignment: .center)
    }
    @inlinable public func padding(_ insets: EdgeInsets) -> some View {
        return modifier(_PaddingLayout(edges: .all, insets: insets))
    }
    @inlinable public func padding(_ edges: Edge.Set = .all, _ length: CGFloat? = nil) -> some View {
        let insets = length.map { EdgeInsets(_all: $0) }
        return modifier(_PaddingLayout(edges: edges, insets: insets))
    }
    @inlinable public func padding(_ length: CGFloat) -> some View {
        return padding(.all, length)
    }
    @inlinable public func foregroundColor(_ color: Color?) -> some View {
        return environment(\.foregroundColor, color)
    }
    @inlinable public func environment<V>(_ keyPath: WritableKeyPath<EnvironmentValues, V>, _ value: V) -> some View {
        return modifier(_EnvironmentKeyWritingModifier(keyPath: keyPath, value: value))
    }
    @inlinable public func font(_ font: Font?) -> some View {
        return environment(\._font, font)
    }
    @_alwaysEmitIntoClient public func foregroundStyle<S: ShapeStyle>(_ style: S) -> some View {
        return modifier(_ForegroundStyleModifier(style: style))
    }
    @inlinable @_disfavoredOverload public func background<Background: View>(_ background: Background, alignment: Alignment = .center) -> some View {
        return modifier(_BackgroundModifier(background: background, alignment: alignment))
    }
    @inlinable public func background<V: View>(alignment: Alignment = .center, @ViewBuilder content: () -> V) -> some View {
        return modifier(_BackgroundModifier(background: content(), alignment: alignment))
    }
    @inlinable public func background<S: ShapeStyle>(_ style: S, ignoresSafeAreaEdges edges: Edge.Set = .all) -> some View {
        return modifier(_BackgroundStyleModifier(style: style, ignoresSafeAreaEdges: edges))
    }
    @inlinable public func background(ignoresSafeAreaEdges edges: Edge.Set = .all) -> some View {
        return background(Color.clear, ignoresSafeAreaEdges: edges)
    }
    @inlinable public func background<S: Shape>(in shape: S, fillStyle: FillStyle = FillStyle()) -> some View {
        return modifier(_BackgroundShapeModifier(style: Color.clear, shape: shape, fillStyle: fillStyle))
    }
    @inlinable public func background<S: ShapeStyle, T: Shape>(_ style: S, in shape: T, fillStyle: FillStyle = FillStyle()) -> some View {
        return modifier(_BackgroundShapeModifier(style: style, shape: shape, fillStyle: fillStyle))
    }
    @inlinable public func frame(minWidth: CGFloat? = nil, idealWidth: CGFloat? = nil, maxWidth: CGFloat? = nil,
                      minHeight: CGFloat? = nil, idealHeight: CGFloat? = nil, maxHeight: CGFloat? = nil,
                      alignment: Alignment = .center) -> some View {
        return modifier(_FlexFrameLayout(minWidth: minWidth, idealWidth: idealWidth, maxWidth: maxWidth,
            minHeight: minHeight, idealHeight: idealHeight, maxHeight: maxHeight, alignment: alignment))
    }
    @inlinable public func frame(minWidth: CGFloat? = nil, maxWidth: CGFloat? = nil) -> some View {
        return frame(minWidth: minWidth, idealWidth: nil, maxWidth: maxWidth, minHeight: nil, idealHeight: nil, maxHeight: nil)
    }
    @inlinable public func frame(minHeight: CGFloat? = nil, maxHeight: CGFloat? = nil) -> some View {
        return frame(minWidth: nil, idealWidth: nil, maxWidth: nil, minHeight: minHeight, idealHeight: nil, maxHeight: maxHeight)
    }
    public func fontWeight(_ w: Font.Weight?) -> some View {
        return _ModifiedView(self, _Mod(name: "font.weight", args: ["weight": (w ?? .regular).rawValue]))
    }
    public func bold(_ on: Bool = true) -> some View { return _ModifiedView(self, _Mod(name: "font.weight", args: ["weight": on ? "bold" : "regular"])) }
    @inlinable public func cornerRadius(_ radius: CGFloat, antialiased: Bool = true) -> some View {
        return clipShape(RoundedRectangle(cornerRadius: radius), style: FillStyle(antialiased: antialiased))
    }
    public func border<S: View>(_ content: S, width: CGFloat = 1) -> some View {
        return _ModifiedView(self, _Mod(name: "border", args: ["w": "\(width)"]))
    }
    public func border(_ color: Color, width: CGFloat = 1) -> some View {
        return _ModifiedView(self, _Mod(name: "border", args: ["w": "\(width)"], color: color))
    }
    public func overlay<Overlay: View>(alignment: Alignment = .center, @ViewBuilder content: () -> Overlay) -> some View {
        let n = _renderAny(content())
        return _ModifiedView(self, _Mod(name: "overlay.view", args: ["align": "\(alignment.h.raw)/\(alignment.v.raw)"], builder: { n }))
    }
    @_disfavoredOverload @inlinable public func opacity(_ opacity: Double) -> some View {
        return modifier(_OpacityEffect(opacity: opacity))
    }
    public func hidden() -> some View { var m = _Mod(name: "hidden"); m.hiddenValue = true; return _ModifiedView(self, m) }
    public func offset(x: CGFloat = 0, y: CGFloat = 0) -> some View {
        return _ModifiedView(self, _Mod(name: "offset", args: ["x": "\(x)", "y": "\(y)"]))
    }
    public func offset(_ p: CGPoint) -> some View {
        return _ModifiedView(self, _Mod(name: "offset", args: ["x": "\(p.x)", "y": "\(p.y)"]))
    }
    public func position(x: CGFloat, y: CGFloat) -> some View {
        return _ModifiedView(self, _Mod(name: "position", args: ["x": "\(x)", "y": "\(y)"]))
    }
    public func position(_ p: CGPoint) -> some View {
        return _ModifiedView(self, _Mod(name: "position", args: ["x": "\(p.x)", "y": "\(p.y)"]))
    }
    @inlinable public func shadow(color: Color = Color(red: 0, green: 0, blue: 0, opacity: 0.33), radius: CGFloat, x: CGFloat = 0, y: CGFloat = 0) -> some View {
        return modifier(_ShadowEffect(color: color, radius: radius, offset: CGSize(width: x, height: y)))
    }
    @inlinable public func clipShape<S: Shape>(_ shape: S, style: FillStyle = FillStyle()) -> some View {
        return modifier(_ClipEffect(shape: shape, style: style))
    }
    public func scaledToFit() -> some View { return _ModifiedView(self, _Mod(name: "scaledToFit")) }
    public func scaledToFill() -> some View { return _ModifiedView(self, _Mod(name: "scaledToFill")) }
    public func aspectRatio(_ r: CGFloat? = nil, contentMode: ContentMode = .fit) -> some View {
        return _ModifiedView(self, _Mod(name: "aspectRatio", args: ["r": r.map { "\($0)" } ?? "nil", "mode": contentMode == .fit ? "fit" : "fill"]))
    }
    public func fixedSize() -> some View { var m = _Mod(name: "fixedSize", args: ["h": "1", "v": "1"]); m.fixedX = true; m.fixedY = true; return _ModifiedView(self, m) }
    public func fixedSize(horizontal: Bool, vertical: Bool) -> some View {
        var m = _Mod(name: "fixedSize", args: ["h": horizontal ? "1" : "0", "v": vertical ? "1" : "0"])
        m.fixedX = horizontal; m.fixedY = vertical
        return _ModifiedView(self, m)
    }
    public func layoutPriority(_ p: Double) -> some View { return _ModifiedView(self, _Mod(name: "layoutPriority", args: ["p": "\(p)"])) }
    public func lineLimit(_ n: Int?) -> some View { return _ModifiedView(self, _Mod(name: "lineLimit", args: ["n": "\(n ?? 0)"])) }
    public func multilineTextAlignment(_ a: Int) -> some View { return _ModifiedView(self, _Mod(name: "textAlign", args: ["a": "\(a)"])) }
    public func disabled(_ d: Bool) -> some View {
        var m = _Mod(name: "disabled", args: ["d": d ? "1" : "0"])
        m.disabledOn = d
        return _ModifiedView(self, m)
    }
    public func accentColor(_ c: Color?) -> some View { return _ModifiedView(self, _Mod(name: "accent", args: ["hex": c?.hexString ?? "nil"], color: c)) }
    public func tint(_ c: Color?) -> some View { return _ModifiedView(self, _Mod(name: "accent", args: ["hex": c?.hexString ?? "nil"], color: c)) }
    public func environmentObject<T: ObservableObject>(_ object: T) -> some View { var m = _Mod(name: "environmentObject", args: ["type": "\(T.self)"]); m.envObject = object; return _ModifiedView(self, m) }
    public func onTapGesture(count: Int = 1, perform action: @escaping () -> Void) -> some View {
        return _ModifiedView(self, _Mod(name: "onTap", args: ["count": "\(count)"], action: action))
    }
    public func onAppear(perform action: (() -> Void)? = nil) -> some View {
        return _ModifiedView(self, _Mod(name: "onAppear", action: action))
    }
    public func onDisappear(perform action: (() -> Void)? = nil) -> some View {
        return _ModifiedView(self, _Mod(name: "onDisappear", action: action))
    }
    public func onChange<V: Equatable>(of value: V, perform action: @escaping (V) -> Void) -> some View {
        var m = _Mod(name: "onChange", args: ["value": "\(value)"])
        m.onChangeAction = { action(value) }
        return _ModifiedView(self, m)
    }
    public func animation(_ animation: Animation?) -> some View {
        return _ModifiedView(self, _Mod(name: "animation", args: ["label": animation?.label ?? "none"], anim: animation))
    }
    public func animation<V: Equatable>(_ animation: Animation?, value: V) -> some View {
        return _ModifiedView(self, _Mod(name: "animation", args: ["label": animation?.label ?? "none", "value": "\(value)"], anim: animation))
    }
    public func transition(_ t: AnyTransition) -> some View {
        return _ModifiedView(self, _Mod(name: "transition", args: ["name": t.name]))
    }
    public func navigationTitle(_ title: String) -> some View { return _ModifiedView(self, _Mod(name: "navTitle", args: ["title": title])) }
    public func navigationBarTitle(_ title: String, displayMode: Int = 0) -> some View { return _ModifiedView(self, _Mod(name: "navTitle", args: ["title": title])) }
    public func navigationDestination<D: Hashable, Destination: View>(for data: D.Type, @ViewBuilder destination: @escaping (D) -> Destination) -> some View {
        let mod = _Mod(name: "navigationDestination", args: ["type": "\(D.self)"], builder: nil)
        let wrapper = _ModifiedView(self, mod)
        // Store a typed builder on the node by constructing it lazily in _makeNode.
        return _NavDestinationView(content: self, typeName: "\(D.self)", builder: { v in _renderAny(destination(v as! D)) })
    }
    public func toolbar(_ content: Any) -> some View { return self }
    public func listRowInsets(_ insets: EdgeInsets?) -> some View { return _ModifiedView(self, _Mod(name: "rowInsets", args: ["insets": "\(insets?.top ?? 0)"])) }
    public func listRowSeparator(_ visible: Bool) -> some View { return _ModifiedView(self, _Mod(name: "rowSeparator", args: ["visible": visible ? "1" : "0"])) }
    public func textFieldStyle(_ style: Int) -> some View { return _ModifiedView(self, _Mod(name: "textFieldStyle", args: ["style": "\(style)"])) }
    public func toggleStyle(_ style: Int) -> some View { return _ModifiedView(self, _Mod(name: "toggleStyle", args: ["style": "\(style)"])) }
    public func buttonStyle(_ style: Int) -> some View { return _ModifiedView(self, _Mod(name: "buttonStyle", args: ["style": "\(style)"])) }
    public func pickerStyle(_ style: Int) -> some View { return _ModifiedView(self, _Mod(name: "pickerStyle", args: ["style": "\(style)"])) }
    public func keyboardType(_ t: Int) -> some View { return _ModifiedView(self, _Mod(name: "keyboard", args: ["t": "\(t)"])) }
    public func autocorrectionDisabled(_ d: Bool = true) -> some View { return self }
    public func textInputAutocapitalization(_ s: Int) -> some View { return self }
    public func clippedShape<T: Shape>(_ shape: T) -> some View { return _ModifiedView(self, _Mod(name: "clip", args: ["shape": "\(T.self)"])) }
    public func zIndex(_ v: Double) -> some View { var m = _Mod(name: "zIndex", args: ["z": "\(v)"]); m.zIndexValue = v; return _ModifiedView(self, m) }
    public func id<ID: Hashable>(_ id: ID) -> some View { return _ModifiedView(self, _Mod(name: "id", args: ["id": "\(id)"])) }
    public func tabItem<L: View>(@ViewBuilder _ label: () -> L) -> some View { return self }
    public func sheet<Content: View>(isPresented: Binding<Bool>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping () -> Content) -> some View {
        return _SheetView(content: self, isPresented: isPresented, sheetContent: content)
    }
    public func alert<Content: View>(_ titleKey: String, isPresented: Binding<Bool>, @ViewBuilder actions: () -> Content) -> some View {
        return _AlertView(content: self, title: titleKey, isPresented: isPresented)
    }
    public func alert(_ titleKey: String, isPresented: Binding<Bool>) -> some View {
        return _AlertView(content: self, title: titleKey, isPresented: isPresented)
    }
    public func alert<A: View>(_ titleKey: String, isPresented: Binding<Bool>, @ViewBuilder actions: () -> A, message: () -> Text) -> some View {
        return _AlertView(content: self, title: titleKey, isPresented: isPresented)
    }
    public func sheet<Item, Content: View>(item: Binding<Item?>, @ViewBuilder content: @escaping (Item) -> Content) -> some View {
        return self
    }
}

public struct _NavDestinationView<Content: View>: View, _SwiftUIViewNode {
    let content: Content
    let typeName: String
    let builder: (String) -> _VNode
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "navigationDestination"])
        node.mod = _Mod(name: "navigationDestination", args: ["type": typeName], geometryBuilder: nil)
        node.navDestinations[typeName] = builder
        node.add(_renderAny(content))
        return node
    }
}

public struct _SheetView<Content: View, SheetContent: View>: View, _SwiftUIViewNode {
    let content: Content
    let isPresented: Binding<Bool>
    let sheetContent: () -> SheetContent
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "sheet"])
        node.mod = _Mod(name: "sheet", isPresented: { self.isPresented.wrappedValue })
        node.isPresented = { self.isPresented.wrappedValue }
        node.sheetBuilder = { _renderAny(self.sheetContent()) }
        node.add(_renderAny(content))
        return node
    }
}

public struct _AlertView<Content: View>: View, _SwiftUIViewNode {
    let content: Content
    let title: String
    let isPresented: Binding<Bool>
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let node = _VNode(kind: "Modified", props: ["mod": "alert"])
        node.mod = _Mod(name: "alert", args: ["title": title], isPresented: { self.isPresented.wrappedValue })
        node.isPresented = { self.isPresented.wrappedValue }
        node.props["alertTitle"] = title
        node.alertButtons = ["OK"]
        node.add(_renderAny(content))
        return node
    }
}

/// Depth-first list of scene node kinds (WindowGroup / Settings / MenuBarExtra
/// / Tuple ...) for observability of Scene trees.
func _dwSceneKindList(_ s: _SceneNode) -> [String] {
    var out: [String] = [s.kind]
    for c in s.children { out.append(contentsOf: _dwSceneKindList(c)) }
    return out
}

// MARK: - App / Scene / WindowGroup

public struct _SceneInputs { public init() {} }
public struct _SceneOutputs { public init() {} }
public protocol Scene {
    associatedtype Body: Scene = Never
    @SceneBuilder var body: Self.Body { get }
    var _sceneNode: _SceneNode { get }
    static func _makeScene(scene: _GraphValue<Self>, inputs: _SceneInputs) -> _SceneOutputs
}
extension Never: Scene {
    public var _sceneNode: _SceneNode { return _SceneNode(kind: "Empty") }
}
extension Scene {
    public var body: Never { fatalError() }
    public var _sceneNode: _SceneNode { return body._sceneNode }
    public static func _makeScene(scene: _GraphValue<Self>, inputs: _SceneInputs) -> _SceneOutputs { return _SceneOutputs() }
}

public final class _SceneNode {
    public var kind: String
    public var title: String
    public var width: CGFloat
    public var height: CGFloat
    public var rootBuilder: (() -> _VNode)? = nil
    public var storedRoot: _VNode? = nil
    public var root: _VNode? {
        get { if let b = rootBuilder { return b() }; return storedRoot }
        set { storedRoot = newValue }
    }
    public var children: [_SceneNode] = []
    public init(kind: String) { self.kind = kind; self.title = ""; self.width = 800; self.height = 600 }
}

public struct WindowGroup<Content: View>: Scene {
    public var content: () -> Content
    public var title: String
    public init(_ titleKey: String = "", @ViewBuilder content: () -> Content) {
        self.title = titleKey; let v = content(); self.content = { v }
    }
    public init(@ViewBuilder content: () -> Content) { self.title = ""; let v = content(); self.content = { v } }
    public init(_ title: Text, @ViewBuilder content: () -> Content) { self.title = _textString(title); let v = content(); self.content = { v } }
    public init(id: String?, title: Text?, lazyContent: @escaping () -> Content) {
        self.title = title.map { _textString($0) } ?? ""; self.content = lazyContent
    }
    public init(id: String, @ViewBuilder content: () -> Content) {
        self.title = ""; let v = content(); self.content = { v }
    }
    public init(_ titleKey: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.title = titleKey.key; let v = content(); self.content = { v }
    }
    public var _sceneNode: _SceneNode {
        let n = _SceneNode(kind: "WindowGroup")
        n.title = title
        n.rootBuilder = { _renderAny(self.content()) }
        return n
    }
}

public struct Settings<Content: View>: Scene {
    public var content: () -> Content
    public init(@ViewBuilder content: () -> Content) { let v = content(); self.content = { v } }
    public var _sceneNode: _SceneNode {
        let n = _SceneNode(kind: "Settings")
        n.rootBuilder = { _renderAny(self.content()) }
        return n
    }
}

public struct MenuBarExtra<Label: View, Content: View>: Scene {
    public var content: () -> Content
    public var label: Label
    public var isInserted: Binding<Bool>?
    public init(isInserted: Binding<Bool>, @ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        self.isInserted = isInserted; let v = content(); self.content = { v }; self.label = label()
    }
    public init(@ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        self.isInserted = nil; let v = content(); self.content = { v }; self.label = label()
    }
    public var title: String { return _labelText(_renderAny(label)) }
    public var _sceneNode: _SceneNode {
        let n = _SceneNode(kind: "MenuBarExtra")
        n.title = title; n.rootBuilder = { _renderAny(self.content()) }
        return n
    }
}
extension MenuBarExtra where Label == Text {
    public init(_ titleKey: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.isInserted = nil; let v = content(); self.content = { v }; self.label = Text(titleKey)
    }
    @_disfavoredOverload public init<S: StringProtocol>(_ title: S, @ViewBuilder content: () -> Content) {
        self.isInserted = nil; let v = content(); self.content = { v }; self.label = Text(title)
    }
    public init(_ titleKey: LocalizedStringKey, isInserted: Binding<Bool>, @ViewBuilder content: () -> Content) {
        self.isInserted = isInserted; let v = content(); self.content = { v }; self.label = Text(titleKey)
    }
    @_disfavoredOverload public init<S: StringProtocol>(_ title: S, isInserted: Binding<Bool>, @ViewBuilder content: () -> Content) {
        self.isInserted = isInserted; let v = content(); self.content = { v }; self.label = Text(title)
    }
}
extension MenuBarExtra where Label == SwiftUI.Label<Text, Image> {
    public init(_ titleKey: LocalizedStringKey, systemImage: String, @ViewBuilder content: () -> Content) {
        self.isInserted = nil; let v = content(); self.content = { v }; self.label = Label(title: { Text(titleKey) }, icon: { Image(systemName: systemImage) })
    }
}

public protocol App {
    associatedtype Body: Scene
    init()
    @SceneBuilder var body: Self.Body { get }
    static func main()
}
extension Scene {
    public func commands<Content: Commands>(@CommandsBuilder content: () -> Content) -> some Scene { return self }
    public func commandsRemoved() -> some Scene { return self }
    public func commandsReplaced<Content: Commands>(@CommandsBuilder content: () -> Content) -> some Scene { return self }
}
extension App {
    /// SwiftUI App entry point: construct the app, render its scene into an
    /// NSWindow (registered with the window server), show it and run.
    public static func main() {
        let app = Self()
        let scene = app.body._sceneNode
        let r = _SwiftUIRenderer(width: 480, height: 360)
        let w = r.renderScene(scene)
        w.makeKeyAndOrderFront(nil)
        let nsapp = NSApplication.sharedApplication()
        nsapp.activateIgnoringOtherApps(1)
        nsapp.run()
    }
}

@resultBuilder
public struct SceneBuilder {
    @_alwaysEmitIntoClient public static func buildBlock() -> some Scene { return EmptyView() as! _ScenePlaceholder }
    public static func buildBlock<Content: Scene>(_ content: Content) -> Content { return content }
    public static func buildExpression<Content: Scene>(_ content: Content) -> Content { return content }
    public static func buildBlock<S0: Scene, S1: Scene>(_ s0: S0, _ s1: S1) -> _TupleScene<(S0, S1)> { return _TupleScene((s0, s1)) }
    public static func buildBlock<S0: Scene, S1: Scene, S2: Scene>(_ s0: S0, _ s1: S1, _ s2: S2) -> _TupleScene<(S0, S1, S2)> { return _TupleScene((s0, s1, s2)) }
    public static func buildEither<T: Scene, F: Scene>(first: T) -> _ConditionalScene<T, F> { return _ConditionalScene(storage: .first(first)) }
    public static func buildEither<T: Scene, F: Scene>(second: F) -> _ConditionalScene<T, F> { return _ConditionalScene(storage: .second(second)) }
    public static func buildOptional<S: Scene>(_ s: S?) -> _OptionalScene<S> { return _OptionalScene(s) }
}
public struct _ScenePlaceholder: Scene {
    public var _sceneNode: _SceneNode { return _SceneNode(kind: "Empty") }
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

// =====================================================================
// Layout engine + headless renderer
// =====================================================================

public struct _RenderStats {
    public var nodeCount = 0
    public var drawingOps = 0
    public var texts: [String] = []
    public var buttons: [String] = []
    public var frames: [String] = []
    public var sheets: [String] = []
    public var alerts: [String] = []
    public var animations: [String] = []
    public var transitions: [String] = []
    public var preferences: [String] = []
    public var navigation: String = ""
    public var tapCount = 0
    public var observationTracked = false
    public var viewTree: String = ""
    public var rerenders = 0
    public var representableCalls: [String] = []
    public var sceneKinds: [String] = []
    public var frames2: [CGRect] = []
    public var gestureKinds: [String] = []
    public var dragEvents = 0
    public var contextMenus = 0
    public var contextMenuItems: [String] = []
    public var toolbarItems = 0
    public var searchText = ""
    public var safeAreaInsets = 0
    public var popovers = 0
    public var popoverCoreCalls = 0
    public var accessibilityElements = 0
    public var accessibilityLabels: [String] = []
    public var shortcuts: [String] = []
    public var truncationModes: [String] = []
    public var transitionProgress = 1.0
    // P27.3 effect/modifier observability
    public var blurRadii: [Double] = []
    public var effectModifiers: [String] = []
    public var contentShapes = 0
    public var eoFillShapes = 0
    public var overlays = 0
    public var backgrounds = 0
    public var zIndices: [Double] = []
    public var hiddenCount = 0
    public var hitTestingDisabled = 0
    public var layoutPriorities: [Double] = []
    public var kernings: [Double] = []
    public var trackings: [Double] = []
    public var lineSpacings: [Double] = []
    public var baselineOffsets: [Double] = []
    public var shadowCount = 0
    public var cornerRadii: [Double] = []
    public var opacityValues: [Double] = []
    // P27.3r: accessibility / focus / scroll / presentation / style observability
    public var accessibilityHints: [String] = []
    public var accessibilityValues: [String] = []
    public var accessibilityIdentifiers: [String] = []
    public var accessibilityTraits: [String] = []
    public var accessibilityHeadings: [String] = []
    public var accessibilitySortPriorities: [Double] = []
    public var accessibilityActions: [String] = []
    public var accessibilityInputLabels: [String] = []
    public var accessibilityHiddenCount = 0
    public var focusModifiers: [String] = []
    public var scrollModifiers: [String] = []
    public var presentationModifiers: [String] = []
    public var styleModifiers: [String] = []
    public var windowModifiers: [String] = []
    public var disabledCount = 0
    public var focusDetails: [String] = []
    public var scrollOffsets: [String] = []
    public var toolbarBackgrounds = 0
    public var presentationBackgrounds = 0
    public var phaseAnimatorCalls = 0
    public var phaseAnimatorTexts: [String] = []
    public var keyframeEvaluated: [String] = []
    public var phaseAnimatorPhases: [Int] = []
    public var keyframeAnimatorCalls = 0
    public var keyframeValues: [String] = []
    public var italicCount = 0
    public var softMaskCount = 0
    public var offscreenFilters = 0
    public var drawingGroups = 0
    public var compositingGroups = 0
    public var measuredSizes: [String] = []
    public var visualEffectCalls = 0
    public var containerRelativeFrames = 0
    public var contentTransitions: [String] = []
    public var geometryGroups = 0
    public var privateModifiers: [String] = []
    public var statusBarHiddenCount = 0
    public var safeAreaInsetModifiers: [String] = []
    public var tightPaddingCount = 0
    public var listLinkedGroups: [String] = []
    public var colorMatrixModifiers = 0
    public var backdropEffects = 0
    public var lineHeightMultiples: [String] = []
    public var traitModifiers = 0
    public var automaticPaddingCount = 0
    public var addingBackgroundGroups = 0
    public var addingBackgroundLayers = 0
    public var defaultContextCount = 0
    public var detachedCount = 0
    public var texturedSegmentedStyles = 0
    public var untaggedCount = 0
    public var automaticPaddingIgnored = 0
    public var containerBackgrounds = 0
    public var transformOps = 0
    public var textScales: [String] = []
    public var strikethroughs = 0
    public var helpTexts: [String] = []
    public var symbolEffects: [String] = []
    public var alignmentGuides: [String] = []
    public var scrollTransitions: [String] = []
    public var tagValues: [String] = []
    public var elementIDs: [String] = []
    public var dragPayloads: [String] = []
    public var dropDestinations: [String] = []
    public var fullScreenCovers = 0
    public var envTransforms: [String] = []
    public var onChangeCalls = 0
    public var disappearCount = 0
    public var labelsHiddenCount = 0
    public var monospacedCount = 0
    public var imageScales: [String] = []
    public var containerShapes = 0
    public var accentColors: [String] = []
    public var matchedGeometries: [String] = []
    public var matchedSources: [String] = []
    public var sensoryFeedbacks: [String] = []
    public var swipeActionsCount = 0
    public var listModifiers: [String] = []
    public var gridModifiers: [String] = []
    public var previewModifiers: [String] = []
    public var windowModifiers2: [String] = []
    public var navigationModifiers: [String] = []
    public var eventModifiers: [String] = []
    public var geometryChanges: [String] = []
    public var hoverCalls = 0
    public var commandCalls = 0
    public var focusValues: [String] = []
    public var listRowBackgrounds = 0
    public var scrollContentBackgrounds = 0
    public var envObjects: [String] = []
    public var gestureModifiers: [String] = []
    public var transactions: [String] = []
    public var prefValuesRendered: [String] = []
    public var a11yActionCount = 0
    public var actionSheets: [String] = []
    public var styleApplications: [String] = []
    public var navTitles: [String] = []
    public var rowSeparators: [String] = []
    public var foregroundStyles: [String] = []
    // P2.2 (P0-1): deterministic animation / transition frame diagnostics.
    // Appended at the end of the struct so prebuilt binaries keep their
    // field offsets for every earlier member.
    public var animationFrames: [String] = []      // "label@t=0.5 alpha=0.7 scale=0.85"
    public var animationProgress: Double = 0.5
    public var transitionDetails: [String] = []    // "name => descriptor@p=0.5 alpha=.. dx=.. dy=.. scale=.."

}

struct _Env {
    var fontSize: CGFloat = 13
    var fontWeight: Font.Weight = .regular
    var textWeight: CGFloat = 400
    var lineAscent: CGFloat? = nil
    var lineDescent: CGFloat? = nil
    var weightExplicit: Bool = false
    // Apple labelColor (light) is black at alpha 216/255 = 0.8470588.
    var foreground: Color = Color(red: 0, green: 0, blue: 0, opacity: 216.0 / 255.0)
    var foregroundExplicit: Bool = false
    var opacity: Double = 1
    var isEnabled: Bool = true
    var textCase: Text.Case? = nil
    var lineLimit: Int? = nil
    var textAlign: Int = 0
    var inHorizontalStack: Bool = false
    var shapeStyle: String = "fill"
    var lineWidth: CGFloat = 1
    var envValues: EnvironmentValues = EnvironmentValues()
    var navPath: Binding<[String]>? = nil
    var navDestinations: [String: (String) -> _VNode] = [:]
    var redacted = false
    var privacySensitive = false
    var kerning: CGFloat = 0
    var tracking: CGFloat = 0
    var lineSpacing: CGFloat = 0
    var isFocusable: Bool = false
    var truncation: Int = 0
    var minScale: CGFloat = 1
    var italic: Bool = false
    var textScale: CGFloat = 1
    var strikethrough: Bool = false
    var strikethroughColor: Color? = nil
    var labelsHidden: Bool = false
    var accent: Color? = nil
    var hideListBackground: Bool = false
    var environmentObjects: [ObjectIdentifier: AnyObject] = [:]
}

func _swDouble(_ s: String, _ def: Double = 0) -> Double {
    let chars = Array(s)
    var i = 0, neg = false
    if i < chars.count && (chars[i] == "-" || chars[i] == "+") { neg = chars[i] == "-"; i += 1 }
    var v: Double = 0, digits = 0
    while i < chars.count, let a = chars[i].asciiValue, a >= 48 && a <= 57 {
        v = v * 10 + Double(a - 48); i += 1; digits += 1
    }
    if i < chars.count && chars[i] == "." {
        i += 1
        var scale = 1.0
        while i < chars.count, let a = chars[i].asciiValue, a >= 48 && a <= 57 {
            v = v * 10 + Double(a - 48); scale *= 10; i += 1; digits += 1
        }
        v /= scale
    }
    if digits == 0 { return def }
    return neg ? -v : v
}

func _swCGColor(_ hex: String) -> CGColor {
    if hex == "nil" || hex.count < 6 { return CGColor(red: 0, green: 0, blue: 0, alpha: 1) }
    let chars = Array(hex)
    func comp(_ i: Int) -> CGFloat {
        let s = String(chars[i..<i + 2])
        return CGFloat(Int(s, radix: 16) ?? 0) / 255.0
    }
    var a: CGFloat = 1
    if chars.count >= 8 { a = comp(6) }
    return CGColor(red: comp(0), green: comp(2), blue: comp(4), alpha: a)
}

@_silgen_name("_dwObservationIsTracking")
func _dwObservationIsTrackingRaw() -> Bool
func _dwObservationIsTrackingPublic() -> Bool { return _dwObservationIsTrackingRaw() }

func _swTextLineHeight(_ fontSize: CGFloat) -> CGFloat {
    let h = CGTextAscent(fontSize) + CGTextDescent(fontSize)
    return h < 16 ? CGFloat(_swCeilD(Double(h))) : _swRd(h)
}

var _swPlaceholderModeActive: Bool = false

func _swLineHeight(_ env: _Env) -> CGFloat {
    if let a = env.lineAscent, let d = env.lineDescent {
        if _swPlaceholderModeActive { return _swRd(a + d) }
        return CGFloat(_swCeilD(Double(a + d)))
    }
    return _swTextLineHeight(env.fontSize)
}
func _swLineAscent(_ env: _Env) -> CGFloat {
    if let a = env.lineAscent { return a }
    return CGTextAscent(env.fontSize)
}
func _swLineDescent(_ env: _Env) -> CGFloat {
    if let d = env.lineDescent { return d }
    return CGTextDescent(env.fontSize)
}

/// Apple ImageRenderer "unsupported control" placeholder: yellow rounded
/// rect (FFCC00) with a red prohibition ring (FF3B30).  Geometry fitted to the
/// real macOS 14 golden: ring outer radius 40.5, inner 31.5, slash thickness 9.
@_silgen_name("cos") private func _swCosD(_ x: Double) -> Double
@_silgen_name("sin") private func _swSinD(_ x: Double) -> Double
@_silgen_name("atan2") private func _swAtan2D(_ y: Double, _ x: Double) -> Double
@_silgen_name("sqrt") private func _swSqrtD(_ x: Double) -> Double
@_silgen_name("round") private func _swRoundD(_ x: Double) -> Double
@_silgen_name("ceil") private func _swCeilD(_ x: Double) -> Double
func _swRd(_ x: CGFloat) -> CGFloat { return CGFloat(_swRoundD(Double(x))) }

func _swDrawPlaceholder(_ ctx: CGContext, in rect: CGRect, natural: CGSize? = nil) {
    let yellow = _swCGColor("ffcc00")
    let red = _swCGColor("ff3b30")
    // Apple ImageRenderer placeholder: yellow fill + red prohibition ring.
    // Geometry fitted to the real macOS 14 golden: ring outer radius 0.45*m,
    // inner radius 0.35*m, slash thickness 0.1*m (m = min(w,h) of the natural
    // placeholder size), centered on the control rect.
    let ns = natural ?? rect.size
    let ox = _swRd(rect.midX - ns.width / 2)
    let oy = _swRd(rect.midY - ns.height / 2)
    let r = CGRect(x: ox, y: oy, width: _swRd(ns.width), height: _swRd(ns.height))
    let m = min(r.width, r.height)
    let ro = 0.45 * m, ri = 0.35 * m, hw = 0.05 * m
    ctx.saveGState()
    ctx.setFillColor(yellow)
    ctx.beginPath()
    ctx.move(to: CGPoint(x: r.minX, y: r.minY))
    ctx.addLine(to: CGPoint(x: r.maxX, y: r.minY))
    ctx.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
    ctx.addLine(to: CGPoint(x: r.minX, y: r.maxY))
    ctx.closePath()
    ctx.fillPath()
    let cx = r.midX, cy = r.midY
    func circle(_ rad: CGFloat, _ steps: Int, _ reverse: Bool = false) {
        var i = 0
        while i <= steps {
            let k = reverse ? (steps - i) : i
            let a = CGFloat(k) * 6.283185307179586 / CGFloat(steps)
            let p = CGPoint(x: cx + CGFloat(_swCosD(Double(a))) * rad, y: cy + CGFloat(_swSinD(Double(a))) * rad)
            if i == 0 { ctx.move(to: p) } else { ctx.addLine(to: p) }
            i += 1
        }
        ctx.closePath()
    }
    ctx.setFillColor(red)
    ctx.beginPath()
    circle(ro, 720)
    circle(ri, 720, true)
    ctx.fillPath()
    // Slash: 45-degree band of thickness 2*hw clipped to the inner circle.
    let hl: CGFloat = CGFloat(_swSqrtD(Double(ri * ri - hw * hw)))
    let k = 0.7071067811865476
    func pt(_ u: CGFloat, _ v: CGFloat) -> CGPoint {
        CGPoint(x: cx + k * u - k * v, y: cy + k * u + k * v)
    }
    let a0 = CGFloat(_swAtan2D(Double(k * hl + k * hw), Double(k * hl - k * hw)))
    let a1 = CGFloat(_swAtan2D(Double(k * hl - k * hw), Double(k * hl + k * hw)))
    var dda = a1 - a0
    if dda > 0 { dda -= 6.283185307179586 }
    let steps = 16
    ctx.beginPath()
    var i = 0
    while i <= steps {
        let a = a0 + dda * CGFloat(i) / CGFloat(steps)
        let p = CGPoint(x: cx + CGFloat(_swCosD(Double(a))) * ri, y: cy + CGFloat(_swSinD(Double(a))) * ri)
        if i == 0 { ctx.move(to: p) } else { ctx.addLine(to: p) }
        i += 1
    }
    ctx.addLine(to: pt(-hl, -hw))
    let b0 = CGFloat(_swAtan2D(Double(k * (-hl) - k * hw), Double(k * (-hl) + k * hw)))
    let b1 = CGFloat(_swAtan2D(Double(k * (-hl) + k * hw), Double(k * (-hl) - k * hw)))
    var db = b1 - b0
    if db > 0 { db -= 6.283185307179586 }
    i = 0
    while i <= steps {
        let a = b0 + db * CGFloat(i) / CGFloat(steps)
        ctx.addLine(to: CGPoint(x: cx + CGFloat(_swCosD(Double(a))) * ri, y: cy + CGFloat(_swSinD(Double(a))) * ri))
        i += 1
    }
    ctx.closePath()
    ctx.fillPath()
    ctx.restoreGState()
}

/// Map a SwiftUI font weight to the SF Pro `wght` variable axis (fitted to
/// Apple CoreText advances measured on macOS 14: regular 400, medium 561,
/// semibold 731, bold 800).
func _swWeightAxis(_ w: Font.Weight, _ size: CGFloat = 13) -> CGFloat {
    let v = w.value
    if v < -0.3 { return 300 }
    if v < 0.1 {
        // Apple's SF Pro Text advances at small sizes correspond to a slightly
        // heavier wght (fitted: 10pt->561, 11-12pt->481, 13-15pt->451,
        // 17pt->401, 22pt->421, 26pt->421; 28pt stays regular 400).
        if size <= 10.5 { return 561 }
        if size <= 12.5 { return 481 }
        if size <= 15.5 { return 451 }
        if size <= 17.5 { return 401 }
        if size <= 27.5 { return 421 }
        return 400
    }
    if v < 0.26 { return 661 }
    if v < 0.35 { return 731 }
    if v < 0.45 { return 800 }
    if v < 0.6 { return 860 }
    return 900
}

func _swTextWidth(_ text: String, _ fontSize: CGFloat, _ weight: CGFloat = 400) -> CGFloat {
    return CGTextWidth(text, fontSize, Double(weight))
}

/// Map Text.Scale cases to a relative font-size factor.
func _textScaleFactor(_ name: String?) -> CGFloat {
    switch name ?? "default" {
    case "small": return 0.8
    case "medium", "large": return 1.0
    case "default": return 1.15
    case "secondary": return 0.85
    default: return 1.0
    }
}

/// Truncate text to `width` using an ellipsis (0 tail, 1 head, 2 middle).
func _swTruncateText(_ text: String, fontSize: CGFloat, width: CGFloat, mode: Int) -> String {
    guard width > 0, text.count > 1, _swTextWidth(text, fontSize) > width else { return text }
    let ell = "\u{2026}"
    let chars = Array(text)
    var keep = chars.count
    while keep > 1 {
        let s: String
        if mode == 1 {
            s = ell + String(chars[(chars.count - (keep - 1))...])
        } else if mode == 2 {
            let half = (keep - 1) / 2
            let rest = keep - 1 - half
            s = String(chars[0..<half]) + ell + String(chars[(chars.count - rest)...])
        } else {
            s = String(chars[0..<(keep - 1)]) + ell
        }
        if _swTextWidth(s, fontSize) <= width { return s }
        keep -= 1
    }
    return ell
}

/// Parse an `"h/v"` alignment argument produced by overlay/background.
func _dwParseAlign(_ s: String?) -> Alignment {
    guard let a = s else { return Alignment.center }
    let parts = a.split(separator: "/")
    if parts.count == 2 {
        return Alignment(horizontal: HorizontalAlignment(raw: String(parts[0])), vertical: VerticalAlignment(raw: String(parts[1])))
    }
    return Alignment.center
}

/// Effective zIndex of a node (unwraps a `zIndex` modifier chain).
func _dwZIndex(_ n: _VNode) -> Double {
    if n.kind == "Modified", let m = n.mod {
        if m.name == "zIndex" { return m.zIndexValue }
        if m.name == "background.view" || m.name == "overlay.view" { return 0 }
        if let c = n.children.first { return _dwZIndex(c) }
    }
    return 0
}

func _flatten(_ nodes: [_VNode]) -> [_VNode] {
    var out: [_VNode] = []
    for n in nodes {
        if n.kind == "Group" || n.kind == "ForEach" || n.kind == "Empty" {
            out.append(contentsOf: _flatten(n.children))
        } else {
            out.append(n)
        }
    }
    return out
}

/// Phase index selected for the next PhaseAnimator draw (tests advance it to
/// step through phases).
public var _dwPhaseIndex: Int = 0
/// Normalized keyframe time [0,1] used for the next keyframeAnimator draw.
public var _dwKeyframeTime: Double = 0.0

/// Best-effort text content of a rendered node (for phase/keyframe stats).
func _renderStatsTexts(_ n: _VNode) -> String {
    if n.kind == "Text" { return n.props["text"] ?? "" }
    for c in n.children { let t = _renderStatsTexts(c); if !t.isEmpty { return t } }
    return ""
}
func _dwEvalText(_ n: _VNode) -> String { return _renderStatsTexts(n) }

func _labelText(_ n: _VNode) -> String {
    if n.kind == "Text" { return n.props["text"] ?? "" }
    for c in n.children {
        let t = _labelText(c)
        if !t.isEmpty { return t }
    }
    return ""
}

private func _isFlexible(_ n: _VNode) -> Bool {
    if n.kind == "Spacer" { return true }
    if n.kind == "Modified", let m = n.mod {
        switch m.name {
        case "frame", "frame.flex": return false
        case "padding", "padding.insets", "foreground", "font", "font.weight", "background.color", "background.view", "overlay.view", "opacity", "cornerRadius", "border", "offset", "position", "onTap", "onAppear", "animation", "shadow", "environment":
            return _isFlexible(n.children.first ?? n)
        default: return _isFlexible(n.children.first ?? n)
        }
    }
    return false
}

private func _containsSpacer(_ n: _VNode) -> Bool {
    if n.kind == "Spacer" { return true }
    if n.kind == "Modified", let m = n.mod, m.name == "frame" || m.name == "frame.flex" { return false }
    for c in n.children { if _containsSpacer(c) { return true } }
    return false
}

public final class _SwiftUIRenderer {
    public var width: CGFloat
    public var height: CGFloat
    public var stats = _RenderStats()
    public var observationInvalidated: Bool = false
    public var rootNode: _VNode? = nil
    public var rootContext: CGContext? = nil
    /// Apple ImageRenderer renders interactive controls (Button/List/TabView/
    /// ScrollView/NavigationLink) as yellow/red "unsupported control"
    /// placeholders.  Direct _SwiftUIRenderer.render() calls used by the P27
    /// UI suite render real controls, so placeholders are opt-in (enabled by
    /// ImageRenderer.cgImage).
    public var placeholderMode: Bool = false
    private var _lastEnv = _Env()
    private var _tracking = false

    public init(width: CGFloat = 800, height: CGFloat = 600) {
        self.width = width; self.height = height
        _dwStateStore.removeAll()
    }

    private func _resetStats() {
        stats = _RenderStats()
    }

    /// Build the virtual node tree for a view, wrapping body evaluation in
    /// `withObservationTracking` so @Observable dependencies are recorded.
    public func buildTree<V: View>(_ view: V) -> _VNode {
        if _dwObservationIsTrackingPublic() { stats.observationTracked = true }
        let node = withObservationTracking({ _renderAny(view) }, onChange: { [weak self] in
            self?.observationInvalidated = true
        })
        stats.observationTracked = true
        return node
    }

    /// Measure the view's ideal (unspecified-proposal) size without drawing.
    public func measureIdeal<V: View>(_ view: V) -> CGSize {
        _swPlaceholderModeActive = placeholderMode
        defer { _swPlaceholderModeActive = false }
        _resetStats()
        observationInvalidated = false
        _dwStateStore.removeAll()
        _dwStateCaptureActive = true
        _dwStateCaptureIndex = 0
        let node = buildTree(view)
        _dwStateCaptureActive = false
        var env = _Env()
        env.envValues = EnvironmentValues.current
        return _measure(node, proposed: CGSize(width: -1, height: -1), env: env)
    }

    /// Render a root view into a bitmap CGContext.
    public func render<V: View>(_ view: V) -> CGContext {
        _swPlaceholderModeActive = placeholderMode
        defer { _swPlaceholderModeActive = false }
        _resetStats()
        observationInvalidated = false
        _dwStateStore.removeAll()
        _dwStateCaptureActive = true
        _dwStateCaptureIndex = 0
        let node = buildTree(view)
        _dwStateCaptureActive = false
        rootNode = node
        let ctx = CGContext(width: Int(width), height: Int(height))
        rootContext = ctx
        _resolvePreferences(node)
        var env = _Env()
        env.envValues = EnvironmentValues.current
        _lastEnv = env
        let size = _measure(node, proposed: CGSize(width: width, height: height), env: env)
        let rootRect = CGRect(x: 0, y: 0, width: min(width, max(0, size.width)), height: min(height, max(0, size.height)))
        _draw(node, rect: rootRect, env: env, ctx: ctx)
        stats.drawingOps = ctx.ops.count
        return ctx
    }

    /// Render repeatedly while observation invalidation is reported: the first
    /// render happens before any mutation, then each action is applied and the
    /// view is re-rendered if its @Observable dependencies changed.
    public func renderUntilStable<V: View>(_ view: V, actions: [() -> Void]) -> CGContext {
        _resetStats()
        observationInvalidated = false
        _dwStateStore.removeAll()
        _dwStateCaptureActive = true
        _dwStateCaptureIndex = 0
        var node = buildTree(view)
        _dwStateCaptureActive = false
        let ctx = CGContext(width: Int(width), height: Int(height))
        rootNode = node
        rootContext = ctx
        var env = _Env()
        env.envValues = EnvironmentValues.current
        _resolvePreferences(node)
        let rootSize = _measure(node, proposed: CGSize(width: width, height: height), env: env)
        let rootRect = CGRect(x: 0, y: 0, width: min(width, max(0, rootSize.width)), height: min(height, max(0, rootSize.height)))
        _draw(node, rect: rootRect, env: env, ctx: ctx)
        for action in actions {
            // Re-arm observation tracking for the action: reading an
            // @Observable property inside `action()` must mark this renderer
            // invalidated (Apple: the view re-evaluates after a mutation of a
            // property it read during body evaluation).
            observationInvalidated = false
            _dwStateCaptureActive = true
            _dwStateCaptureIndex = 0
            let observed = withObservationTracking({ () -> Bool in
                action()
                return true
            }, onChange: { [weak self] in self?.observationInvalidated = true })
            _dwStateCaptureActive = false
            if observed && observationInvalidated {
                stats.rerenders += 1
                _dwStateCaptureActive = true
                _dwStateCaptureIndex = 0
                node = buildTree(view)
                _dwStateCaptureActive = false
                rootNode = node
                _resolvePreferences(node)
                let env2 = _Env()
                stats.texts = []
                stats.buttons = []
                stats.frames = []
                let rs2 = _measure(node, proposed: CGSize(width: width, height: height), env: env2)
                let rr2 = CGRect(x: 0, y: 0, width: min(width, max(0, rs2.width)), height: min(height, max(0, rs2.height)))
                _draw(node, rect: rr2, env: env2, ctx: ctx)
            }
        }
        stats.drawingOps = ctx.ops.count
        return ctx
    }

    /// Render a scene node (from an App body) into an NSWindow snapshot.
    public func renderScene(_ scene: _SceneNode) -> NSWindow {
        _resetStats()
        observationInvalidated = false
        stats.sceneKinds = _dwSceneKindList(scene)
        _dwStateCaptureActive = true
        _dwStateCaptureIndex = 0
        let root = _renderRootScene(scene)
        let sceneRoot = root.rootBuilder?() ?? root.storedRoot
        _dwStateCaptureActive = false
        let w = NSWindow(contentRect: CGRect(x: 0, y: 0, width: width, height: height), styleMask: 0, backing: 0, defer: false)
        w.title = root.title
        if let n = sceneRoot {
            rootNode = n
            let ctx = CGContext(width: Int(width), height: Int(height))
            rootContext = ctx
            var env = _Env()
            env.envValues = EnvironmentValues.current
            _resolvePreferences(n)
            let rs = _measure(n, proposed: CGSize(width: width, height: height), env: env)
            let rr = CGRect(x: 0, y: 0, width: min(width, max(0, rs.width)), height: min(height, max(0, rs.height)))
            _draw(n, rect: rr, env: env, ctx: ctx)
            stats.drawingOps = ctx.ops.count
            // Also build a real AppKit NSView tree mirroring the layout.
            let view = _buildAppKitView(n, rect: rr, env: env)
            view.window = w
            w.contentView = view
        }
        return w
    }

    private func _renderRootScene(_ s: _SceneNode) -> _SceneNode {
        if s.kind == "Tuple" || s.kind == "Empty" {
            for c in s.children { let r = _renderRootScene(c); if r.rootBuilder != nil || r.storedRoot != nil { return r } }
        }
        return s
    }

    // ---- preferences ----

    private func _resolvePreferences(_ n: _VNode) {
        var childPrefs: [String: Any] = [:]
        for c in n.children {
            _resolvePreferences(c)
            for (k, v) in c.resolvedPrefs {
                if var cur = childPrefs[k] {
                    if let red = n.prefReducers[k] { red(&cur, v) } else { cur = v }
                    childPrefs[k] = cur
                } else {
                    childPrefs[k] = v
                }
            }
        }
        if let m = n.mod, let key = m.prefKey, let val = m.prefValue {
            if var cur = childPrefs[key] {
                if let red = n.prefReducers[key] { red(&cur, val) } else { cur = val }
                childPrefs[key] = cur
            } else {
                childPrefs[key] = val
            }
        }
        for (k, v) in n.prefValues {
            if var cur = childPrefs[k] {
                if let red = n.prefReducers[k] { red(&cur, v) } else { cur = v }
                childPrefs[k] = cur
            } else {
                childPrefs[k] = v
            }
        }
        n.resolvedPrefs = childPrefs
        for (k, action) in n.prefActions {
            let v = childPrefs[k] ?? n.prefDefaults[k] ?? 0
            stats.preferences.append(k)
            action(v)
        }
    }

    // ---- measurement ----

    func _measure(_ n: _VNode, proposed: CGSize, env: _Env) -> CGSize {
        let pw = proposed.width
        let ph = proposed.height
        switch n.kind {
        case "Empty":
            return CGSize(width: 0, height: 0)
        case "Spacer":
            let m = CGFloat(_swDouble(n.props["min"] ?? "8", 8))
            if pw >= 0 && ph >= 0 { return CGSize(width: m, height: m) }
            return CGSize(width: m, height: m)
        case "Divider":
            if env.inHorizontalStack { return CGSize(width: 1, height: ph >= 0 ? ph : 1) }
            return CGSize(width: pw >= 0 ? pw : 1, height: 1)
        case "Text":
            let rawT = n.props["text"] ?? ""
            let t: String
            switch env.textCase {
            case .uppercase: t = rawT.uppercased()
            case .lowercase: t = rawT.lowercased()
            default: t = rawT
            }
            let size = env.fontSize
            let natural = _swTextWidth(t, size, env.textWeight)
            if env.minScale < 1 && pw >= 0 && pw > 0 && natural > pw {
                let sc = max(env.minScale, pw / natural)
                let ss = size * sc
                return CGSize(width: min(_swTextWidth(t, ss, env.textWeight), pw), height: _swLineHeight(env))
            }
            let lineH = _swLineHeight(env)
            if t.contains("\n") {
                let lines = t.split(separator: "\n", omittingEmptySubsequences: false)
                let widest = lines.map { _swTextWidth(String($0), size, env.textWeight) }.max() ?? 0
                var w = widest
                if env.textAlign != 0 && pw >= 0 { w = pw }
                return CGSize(width: w, height: CGFloat(lines.count) * lineH)
            }
            if env.truncation != 0 && pw >= 0 && pw > 0 && natural > pw {
                return CGSize(width: pw, height: lineH)
            }
            if pw >= 0 && pw > 0 && natural > pw + 0.5 && t.count > 1 {
                // Greedy word/char wrap using real glyph advances.
                var lines = 0
                for para in t.split(separator: "\n", omittingEmptySubsequences: false) {
                    var curW: CGFloat = 0
                    var lineOpen = false
                    for ch in para {
                        let cw = _swTextWidth(String(ch), size, env.textWeight)
                        if lineOpen && curW + cw > pw {
                            lines += 1
                            curW = cw
                        } else {
                            curW += cw
                            lineOpen = true
                        }
                    }
                    lines += 1
                }
                if let ll = env.lineLimit, ll > 0 { lines = min(lines, ll) }
                let w = env.textAlign != 0 ? pw : natural
                return CGSize(width: w, height: CGFloat(max(1, lines)) * lineH)
            }
            return CGSize(width: natural, height: lineH)
        case "Image", "Image.symbol":
            if n.props["resizable"] == "1", pw >= 0, ph >= 0 { return CGSize(width: pw, height: ph) }
            if let img = n.cgImage { return CGSize(width: CGFloat(img.width), height: CGFloat(img.height)) }
            return CGSize(width: 24, height: 24)
        case "Color":
            let w = pw >= 0 ? pw : 10
            let h = ph >= 0 ? ph : 10
            return CGSize(width: w, height: h)
        case "Shape":
            let w = pw >= 0 ? pw : 100
            let h = ph >= 0 ? ph : 100
            return CGSize(width: w, height: h)
        case "LinearGradient", "RadialGradient", "AngularGradient":
            return CGSize(width: pw >= 0 ? pw : 100, height: ph >= 0 ? ph : 100)
        case "VStack":
            return _measureVStack(n, proposed: proposed, env: env)
        case "HStack":
            return _measureHStack(n, proposed: proposed, env: env)
        case "ZStack":
            return _measureZStack(n, proposed: proposed, env: env)
        case "List", "Form", "GroupBox", "Section":
            if n.kind == "List" && placeholderMode {
                // List is a flexible container: it fills the proposed size.
                let w = proposed.width >= 0 ? proposed.width : 120
                let h = proposed.height >= 0 ? proposed.height : 0
                return CGSize(width: w, height: h)
            }
            var sz = _measureVStackLike(n, proposed: proposed, env: env, spacing: n.kind == "List" ? 0 : 8)
            if n.kind == "List" && proposed.height >= 0 {
                sz.height = min(proposed.height, sz.height)
            }
            return sz
        case "ScrollView":
            let content = _flatten(n.children).first
            if let c = content {
                var p = proposed
                if n.props["axes"] == "1" { p = CGSize(width: pw, height: -1) }
                else if n.props["axes"] == "0" { p = CGSize(width: -1, height: ph) }
                let cs = _measure(c, proposed: p, env: env)
                if n.props["axes"] == "0" {
                    return CGSize(width: pw >= 0 ? min(pw, cs.width) : cs.width, height: ph >= 0 ? ph : cs.height)
                }
                return CGSize(width: pw >= 0 ? pw : cs.width, height: ph >= 0 ? min(ph, cs.height) : cs.height)
            }
            return CGSize(width: pw >= 0 ? pw : 0, height: ph >= 0 ? ph : 0)
        case "Group":
            let kids = _flatten(n.children)
            if kids.count == 1 { return _measure(kids[0], proposed: proposed, env: env) }
            return _measureVStackLike(n, proposed: proposed, env: env, spacing: 0)
        case "GeometryReader":
            let w = pw >= 0 ? pw : 300
            let h = ph >= 0 ? ph : 300
            return CGSize(width: w, height: h)
        case "Grid":
            return _measureGrid(n, proposed: proposed, env: env)
        case "GridRow":
            return _measureHStack(n, proposed: proposed, env: env)
        case "LazyVGrid", "LazyHGrid":
            return _measureVStackLike(n, proposed: proposed, env: env, spacing: 8)
        case "NavigationStack", "NavigationView", "TabView":
            if n.kind == "TabView" && placeholderMode {
                // TabView is a flexible container: it fills the proposed size.
                let w = proposed.width >= 0 ? proposed.width : 120
                let h = proposed.height >= 0 ? proposed.height : 90
                return CGSize(width: w, height: h)
            }
            let kids = _flatten(n.children)
            if let k = kids.first {
                if placeholderMode {
                    let ideal = _measure(k, proposed: CGSize(width: -1, height: -1), env: env)
                    return CGSize(width: pw >= 0 ? pw : ideal.width, height: ph >= 0 ? ph : ideal.height)
                }
                return _measure(k, proposed: proposed, env: env)
            }
            return CGSize(width: pw >= 0 ? pw : 0, height: ph >= 0 ? ph : 0)
        case "NavigationSplitView":
            let kids = _flatten(n.children)
            let s = kids.count > 0 ? _measure(kids[0], proposed: CGSize(width: 120, height: proposed.height), env: env) : .zero
            let d = kids.count > 1 ? _measure(kids[1], proposed: CGSize(width: (pw >= 0 ? pw : 300) - 120, height: proposed.height), env: env) : .zero
            return CGSize(width: pw >= 0 ? pw : 120 + d.width, height: ph >= 0 ? ph : max(s.height, d.height))
        case "Canvas":
            return CGSize(width: pw >= 0 ? pw : 100, height: ph >= 0 ? ph : 100)
        case "LayoutContainer":
            return _measureLayoutContainer(n, proposed: proposed, env: env)
        case "NavigationLink":
            let label = n.children.last
            var lw: CGFloat = 0
            if let l = label { lw = _measure(l, proposed: CGSize(width: -1, height: -1), env: env).width }
            if placeholderMode { return CGSize(width: CGFloat(_swCeilD(Double(lw))) + 16, height: 20) }
            return CGSize(width: max(80, lw + 24), height: 32)
        case "Button":
            let label = n.children.first
            var ls = CGSize(width: 60, height: 20)
            if let l = label { ls = _measure(l, proposed: CGSize(width: -1, height: -1), env: env) }
            if placeholderMode { return CGSize(width: CGFloat(_swCeilD(Double(ls.width))) + 16, height: max(20, ls.height)) }
            return CGSize(width: max(80, ls.width + 24), height: max(32, ls.height + 12))
        case "Toggle":
            let label = n.children.first
            var lw: CGFloat = 0, lh: CGFloat = 0
            if let l = label { let s = _measure(l, proposed: CGSize(width: -1, height: -1), env: env); lw = s.width; lh = s.height }
            return CGSize(width: lw + 8 + 40, height: max(24, lh))
        case "Slider":
            return CGSize(width: pw >= 0 ? pw : 200, height: 20)
        case "Stepper":
            let label = n.children.first
            var lw: CGFloat = 0
            if let l = label { lw = _measure(l, proposed: CGSize(width: -1, height: -1), env: env).width }
            return CGSize(width: lw + 8 + 60, height: 24)
        case "TextField", "SecureField":
            return CGSize(width: pw >= 0 ? pw : 200, height: 28)
        case "ProgressView":
            return CGSize(width: pw >= 0 ? pw : 200, height: 8)
        case "Picker", "ColorPicker":
            return CGSize(width: pw >= 0 ? pw : 150, height: 28)
        case "Label":
            return _measureHStack(n, proposed: proposed, env: env)
        case "Link":
            return CGSize(width: 120, height: 24)
        case "Modified":
            return _measureModified(n, proposed: proposed, env: env)
        case "ViewThatFits":
            n.props["_availW"] = "\(pw)"
            n.props["_availH"] = "\(ph)"
            let kids = _flatten(n.children)
            for k in kids {
                let natural = _measure(k, proposed: CGSize(width: -1, height: -1), env: env)
                if (pw < 0 || natural.width <= pw + 0.001) && (ph < 0 || natural.height <= ph + 0.001) {
                    n.props["_chosen"] = "\(kids.firstIndex(where: { $0 === k }) ?? 0)"
                    return natural
                }
            }
            if let k = kids.first {
                n.props["_chosen"] = "0"
                return _measure(k, proposed: proposed, env: env)
            }
            return CGSize(width: 0, height: 0)
        case "Menu", "ShareLink", "LabeledContent", "Tab", "Table", "DisclosureGroup", "OutlineGroup", "AsyncImage", "TimelineView", "PhaseAnimator", "KeyframeAnimator", "ViewRepresentable":
            return _v2Measure(n, proposed: proposed, env: env)
        default:
            var maxW: CGFloat = 0, maxH: CGFloat = 0
            for c in _flatten(n.children) {
                let s = _measure(c, proposed: proposed, env: env)
                maxW = max(maxW, s.width); maxH = max(maxH, s.height)
            }
            return CGSize(width: maxW, height: maxH)
        }
    }

    private func _modInsets(_ m: _Mod) -> (CGFloat, CGFloat, CGFloat, CGFloat) {
        if m.name == "padding.insets" {
            return (_swDouble(m.args["top"] ?? "0"), _swDouble(m.args["leading"] ?? "0"), _swDouble(m.args["bottom"] ?? "0"), _swDouble(m.args["trailing"] ?? "0"))
        }
        let edges = Int(_swDouble(m.args["edges"] ?? "15", 15))
        let l = CGFloat(_swDouble(m.args["length"] ?? "8", 8))
        let top = (edges & 1) != 0 ? l : 0
        let leading = (edges & 2) != 0 ? l : 0
        let bottom = (edges & 4) != 0 ? l : 0
        let trailing = (edges & 8) != 0 ? l : 0
        return (top, leading, bottom, trailing)
    }

    private func _measureModified(_ n: _VNode, proposed: CGSize, env: _Env) -> CGSize {
        guard let m = n.mod, let child = n.children.first else { return CGSize(width: 0, height: 0) }
        if let sb = m.styleBody {
            return _measure(sb(child), proposed: proposed, env: env)
        }
        var cenv = env
        switch m.name {
        case "padding", "padding.insets":
            let (t, l, b, r) = _modInsets(m)
            let inner = CGSize(width: proposed.width >= 0 ? max(0, proposed.width - l - r) : -1,
                               height: proposed.height >= 0 ? max(0, proposed.height - t - b) : -1)
            let cs = _measure(child, proposed: inner, env: env)
            return CGSize(width: cs.width + l + r, height: cs.height + t + b)
        case "frame":
            let w: CGFloat? = m.args["w"] == "nil" ? nil : CGFloat(_swDouble(m.args["w"] ?? "nil"))
            let h: CGFloat? = m.args["h"] == "nil" ? nil : CGFloat(_swDouble(m.args["h"] ?? "nil"))
            let inner = CGSize(width: w ?? proposed.width, height: h ?? proposed.height)
            var cs = _measure(child, proposed: inner, env: env)
            if w != nil { cs.width = w! }
            if h != nil { cs.height = h! }
            return CGSize(width: w ?? cs.width, height: h ?? cs.height)
        case "frame.flex":
            let minW = CGFloat(_swDouble(m.args["minW"] ?? "0")), maxW = CGFloat(_swDouble(m.args["maxW"] ?? "-1"))
            let minH = CGFloat(_swDouble(m.args["minH"] ?? "0")), maxH = CGFloat(_swDouble(m.args["maxH"] ?? "-1"))
            let hasW = m.args["hasW"] == "1", hasH = m.args["hasH"] == "1"
            let inner = CGSize(width: hasW ? (proposed.width >= 0 ? proposed.width : -1) : proposed.width,
                               height: hasH ? (proposed.height >= 0 ? proposed.height : -1) : proposed.height)
            let cs = _measure(child, proposed: inner, env: env)
            var w = cs.width, h = cs.height
            if hasW {
                w = proposed.width >= 0 ? proposed.width : cs.width
                if maxW >= 0 { w = min(w, maxW) }
                w = max(w, minW)
            }
            if hasH {
                h = proposed.height >= 0 ? proposed.height : cs.height
                if maxH >= 0 { h = min(h, maxH) }
                h = max(h, minH)
            }
            return CGSize(width: w, height: h)
        case "foreground":
            if let c = m.color { cenv.foreground = c }
            return _measure(child, proposed: proposed, env: cenv)
        case "font":
            cenv.fontSize = CGFloat(_swDouble(m.args["size"] ?? "17", 17))
            if let asc = m.args["asc"], let desc = m.args["desc"] {
                cenv.lineAscent = CGFloat(_swDouble(asc)); cenv.lineDescent = CGFloat(_swDouble(desc))
            } else {
                cenv.lineAscent = nil; cenv.lineDescent = nil
            }
            if !env.weightExplicit, let ws = m.args["weight"] { cenv.fontWeight = Font.Weight(rawValue: ws) ?? .regular }
            cenv.textWeight = m.args["wght"].map { CGFloat(_swDouble($0)) } ?? _swWeightAxis(cenv.fontWeight, cenv.fontSize)
            if m.args["italic"] == "1" { cenv.italic = true }
            return _measure(child, proposed: proposed, env: cenv)
        case "font.weight":
            if let ws = m.args["weight"] { cenv.fontWeight = Font.Weight(rawValue: ws) ?? .regular }
            cenv.textWeight = _swWeightAxis(cenv.fontWeight, cenv.fontSize)
            return _measure(child, proposed: proposed, env: cenv)
        case "opacity":
            cenv.opacity *= _swDouble(m.args["value"] ?? "1", 1)
            return _measure(child, proposed: proposed, env: cenv)
        case "disabled":
            cenv.isEnabled = m.args["d"] != "1"
            return _measure(child, proposed: proposed, env: cenv)
        case "lineLimit":
            cenv.lineLimit = Int(_swDouble(m.args["n"] ?? "0"))
            return _measure(child, proposed: proposed, env: cenv)
        case "textAlign":
            cenv.textAlign = Int(_swDouble(m.args["a"] ?? "0"))
            return _measure(child, proposed: proposed, env: cenv)
        case "environment":
            if let set = m.keyPathSet { set(&cenv.envValues) }
            return _measure(child, proposed: proposed, env: cenv)
        case "phaseAnimator", "keyframeAnimator":
            if m.name == "phaseAnimator", let pc = m.phaseContent {
                return _measure(pc(child, max(0, m.phaseCount - 1)), proposed: proposed, env: env)
            }
            if m.name == "keyframeAnimator", let kc = m.keyframeContent {
                return _measure(kc(child), proposed: proposed, env: env)
            }
            return _measure(child, proposed: proposed, env: env)
        case "background.color", "cornerRadius", "border", "clip", "clipped", "shadow", "hidden", "onTap", "onAppear", "animation", "transition", "preference", "onPreferenceChange", "navigationDestination", "zIndex", "buttonStyle", "textFieldStyle", "toggleStyle", "pickerStyle", "underline", "layoutPriority", "textAlign", "keyboard", "accessibilityLabel", "accessibilityHint", "accessibilityValue", "accessibilityIdentifier", "accessibilityTraits", "accessibilityHeading", "accessibilitySortPriority", "accessibilityInputLabels", "accessibilityAction", "accessibilityScrollAction", "accessibilityZoomAction", "accessibilityCustomContent", "accessibilityTextContentType", "accessibilityDirectTouch", "accessibilityActivationPoint", "accessibilityHidden", "focusable", "focused", "defaultFocus", "focusEffectDisabled", "focusScope", "focusSection", "scrollTargetBehavior", "scrollTargetLayout", "scrollPosition", "scrollClipDisabled", "scrollIndicators", "defaultScrollAnchor", "scrollBounceBehavior", "scrollDismissesKeyboard", "scrollDisabled", "scrollInputBehavior", "presentationDetents", "presentationDragIndicator", "presentationBackground", "presentationCornerRadius", "presentationBackgroundInteraction", "presentationContentInteraction", "presentationCompactAdaptation", "presentationSizing", "interactiveDismissDisabled", "presentationCaptured", "inspector", "inspectorColumnWidth", "toggleStyle", "labelStyle", "menuStyle", "formStyle", "groupBoxStyle", "navigationSplitViewStyle", "tabViewStyle", "tableStyle", "textEditorStyle", "navigationViewStyle", "listStyle", "controlSize", "buttonBorderShape", "buttonRepeatBehavior", "badge", "badgeProminence", "searchable", "searchScopes", "searchSuggestions", "searchCompletion", "toolbar", "toolbarBackground", "toolbarRole", "toolbarColorScheme", "toolbarTitleDisplayMode", "toolbarLabelStyle", "toolbarVisibility", "navigationTitle", "navigationSubtitle", "navigationBarTitleDisplayMode":
            return _measure(child, proposed: proposed, env: cenv)
        case "aspectRatio":
            let aspect: CGFloat? = m.args["r"] == "nil" ? nil : CGFloat(_swDouble(m.args["r"] ?? "nil"))
            let w = proposed.width, h = proposed.height
            let b = aspect ?? (_measure(child, proposed: proposed, env: env).width / max(1, _measure(child, proposed: proposed, env: env).height))
            let modeFill = m.args["mode"] == "fill"
            var size: CGSize
            if w >= 0 && h >= 0 {
                if modeFill {
                    let bw = h * b
                    size = bw >= w ? CGSize(width: bw, height: h) : CGSize(width: w, height: w / b)
                } else {
                    let bw = h * b
                    size = bw <= w ? CGSize(width: bw, height: h) : CGSize(width: w, height: w / b)
                }
            } else if w >= 0 {
                size = CGSize(width: w, height: w / b)
            } else if h >= 0 {
                size = CGSize(width: h * b, height: h)
            } else {
                let cs = _measure(child, proposed: proposed, env: env)
                if aspect != nil { size = CGSize(width: cs.width, height: cs.width / b) }
                else { size = cs }
            }
            _ = _measure(child, proposed: size, env: env)
            return size
        case "scaledToFit", "scaledToFill":
            let cs = _measure(child, proposed: CGSize(width: -1, height: -1), env: env)
            if proposed.width >= 0 && proposed.height >= 0 && cs.width > 0 && cs.height > 0 {
                let sx = proposed.width / cs.width, sy = proposed.height / cs.height
                let s = m.name == "scaledToFit" ? min(sx, sy) : max(sx, sy)
                return CGSize(width: cs.width * s, height: cs.height * s)
            }
            return cs
        case "scenePadding":
            let (t, l, b, r) = _modInsets(m)
            let inner = CGSize(width: proposed.width >= 0 ? max(0, proposed.width - l - r) : -1,
                               height: proposed.height >= 0 ? max(0, proposed.height - t - b) : -1)
            let cs = _measure(child, proposed: inner, env: env)
            return CGSize(width: cs.width + l + r, height: cs.height + t + b)
        case "contentMargins":
            let t = CGFloat(_swDouble(m.args["top"] ?? "0")), l = CGFloat(_swDouble(m.args["leading"] ?? "0"))
            let b = CGFloat(_swDouble(m.args["bottom"] ?? "0")), r = CGFloat(_swDouble(m.args["trailing"] ?? "0"))
            let inner = CGSize(width: proposed.width >= 0 ? max(0, proposed.width - l - r) : -1,
                               height: proposed.height >= 0 ? max(0, proposed.height - t - b) : -1)
            let cs = _measure(child, proposed: inner, env: env)
            return CGSize(width: cs.width + l + r, height: cs.height + t + b)
        case "textScale":
            let sc = _textScaleFactor(m.args["scale"])
            var cenv3 = env
            cenv3.fontSize *= sc
            return _measure(child, proposed: proposed, env: cenv3)
        case "symbolEffectsRemoved":
            return _measure(child, proposed: proposed, env: env)
        case "environmentObject", "gesture", "highPriorityGesture", "simultaneousGesture", "transaction",
             "accessibilityActions", "accessibilityAddTraits", "accessibilityChartDescriptor",
             "accessibilityChildren", "accessibilityFocused", "accessibilityIgnoresInvertColors",
             "accessibilityLabeledPair", "accessibilityLinkedGroup", "accessibilityQuickAction",
             "accessibilityRepresentation", "accessibilityRotor", "accessibilityRotorEntry",
             "accessibilityShowsLargeContentViewer", "actionSheet", "dismissalConfirmationDialog",
             "overlayPreferenceValue", "backgroundPreferenceValue", "transformAnchorPreference",
             "foregroundStyle", "navTitle", "rowSeparator", "rowInsets", "equatable", "inset",
             "defaultAdaptableTabBarPlacement", "defaultHoverEffect", "defaultWheelPickerItemHeight",
             "dialogIcon", "dialogSeverity", "dialogSuppressionToggle", "disableAutocorrection",
             "indexViewStyle", "previewInterfaceOrientation", "renameAction", "textSelectionAffinity",
             "touchBar", "touchBarCustomizationLabel", "touchBarItemPresence", "touchBarItemPrincipal":
            return _measure(child, proposed: proposed, env: env)
        case "containerShape", "alignmentGuide", "tag", "id", "draggable", "dropDestination",
             "anchorPreference",
             "unredacted",
             "onChange", "onDisappear", "scrollTransition", "accent", "layoutValue",
             "matchedGeometryEffect", "matchedTransitionSource", "sensoryFeedback", "swipeActions",
             "listRowBackground", "listRowSpacing", "listRowSeparatorTint", "listRowPlatterColor",
             "listRowHoverEffect", "listRowHoverEffectDisabled", "listSectionSpacing",
             "listSectionSeparator", "listSectionSeparatorTint", "listItemTint", "listRowInsets", "listRowSeparator",
             "gridCellAnchor", "gridCellColumns", "gridCellUnsizedAxes", "gridColumnAlignment",
             "hoverEffect", "hoverEffectDisabled", "hoverEffectGroup", "symbolVariant",
             "contentTransition", "previewLayout", "previewDevice", "previewDisplayName", "previewContext",
             "windowStyle", "windowToolbarStyle", "windowResizeBehavior", "windowMinimizeBehavior",
             "windowDismissBehavior", "windowToolbarFullScreenVisibility", "windowFullScreenBehavior",
             "allowsWindowActivationEvents", "presentedWindowStyle", "presentedWindowToolbarStyle",
             "navigationBarHidden", "navigationBarBackButtonHidden", "navigationBarItems",
             "navigationSplitViewColumnWidth", "navigationTransition", "navigationDocument",
             "focusedValue", "focusedSceneValue", "focusedObject", "focusedSceneObject", "prefersDefaultFocus",
             "scrollContentBackground", "scrollIndicatorsFlash", "searchFocused", "searchDictationBehavior",
             "searchPresentationToolbarBehavior", "sectionActions", "tabViewSidebarBottomBar",
             "tabViewSidebarFooter", "tabViewSidebarHeader", "tabViewCustomization", "toolbarItemHidden",
             "toolbarTitleMenu", "toolbarBackgroundVisibility", "tableColumnHeaders", "menuIndicator",
             "menuOrder", "menuButtonStyle", "menuActionDismissBehavior", "menuBarExtraStyle",
             "fileDialogBrowserOptions", "fileDialogConfirmationLabel", "fileDialogCustomizationID",
             "fileDialogDefaultDirectory", "fileDialogImportsUnresolvedAliases", "fileDialogMessage",
             "fileDialogURLEnabled", "fileExporterFilenameLabel", "fileMover",
             "onGeometryChange", "onScrollGeometryChange", "onScrollPhaseChange",
             "onScrollTargetVisibilityChange", "onScrollVisibilityChange", "onContinuousHover",
             "onDeleteCommand", "onExitCommand", "onMoveCommand", "onPlayPauseCommand", "onCommand",
             "onCopyCommand", "onCutCommand", "onPasteCommand", "onKeyPress", "onLongTouchGesture",
             "onPencilDoubleTap", "onPencilSqueeze", "onContinueUserActivity", "userActivity",
             "onReceive", "pointerStyle", "pointerVisibility", "backgroundStyle",
             "luminanceToAlpha", "materialActiveAppearance", "modifierKeyAlternate", "moveDisabled",
             "deleteDisabled", "replaceDisabled", "findDisabled", "findNavigator", "submitScope",
             "statusBar", "statusBarHidden", "speechAdjustedPitch", "speechAlwaysIncludesPunctuation",
             "speechAnnouncementsQueued", "speechSpellsOutCharacters", "headerProminence",
             "alternatingRowBackgrounds", "defaultAppStorage", "colorEffect", "colorMonochrome",
             "distortionEffect", "layerEffect", "shaderGraph", "textRenderer", "typesettingLanguage",
             "allowedDynamicRange", "flipsForRightToLeftLayoutDirection", "layoutDirectionBehavior",
             "handGestureShortcut", "springLoadingBehavior", "persistentSystemOverlays",
             "defersSystemGestures", "invalidatableContent", "interactionActivityTrackingTag",
             "typeSelectEquivalent", "horizontalRadioGroupLayout", "immersiveEnvironmentPicker",
             "supportedVolumeViewpoints", "onVolumeViewpointChange", "ornament", "paletteSelectionEffect",
             "digitalCrownAccessory", "digitalCrownRotation", "pageCommand", "onModifierKeysChanged",
             "copyable", "cuttable", "pasteDestination", "itemProvider",
             "exportableToServices", "exportsItemProviders", "importableFromServices", "importsItemProviders",
             "handlesExternalEvents", "openURL", "onOpenURL", "writingToolsBehavior", "textContentType",
             "textInputCompletion", "textInputSuggestions":
            return _measure(child, proposed: proposed, env: env)
        case "background.view", "overlay.view":
            let cs = _measure(child, proposed: proposed, env: env)
            return cs
        case "offset":
            return _measure(child, proposed: proposed, env: env)
        case "position":
            return _measure(child, proposed: proposed, env: env)
        case "fill", "stroke":
            var senv = env
            if m.name == "stroke" { senv.shapeStyle = "stroke"; senv.lineWidth = CGFloat(_swDouble(m.args["lineWidth"] ?? "1", 1)) }
            else if let c = m.color { senv.foreground = c; senv.shapeStyle = "fill" }
            return _measure(child, proposed: proposed, env: senv)
        case "sheet", "alert":
            return _measure(child, proposed: proposed, env: env)
        case "preferredColorScheme":
            var cenv2 = env
            if let sc = m.args["scheme"], let cs = ColorScheme(rawValue: sc) { cenv2.envValues.colorScheme = cs }
            return _measure(child, proposed: proposed, env: cenv2)
        case "dynamicTypeSize":
            var cenv2 = env
            let f = CGFloat(_swDouble(m.args["size"] ?? "1", 1))
            cenv2.fontSize *= f
            return _measure(child, proposed: proposed, env: cenv2)
        case "safeAreaInset":
            let cs = _measure(child, proposed: proposed, env: env)
            if let b = m.safeAreaBuilder {
                let inset = b()
                let edge = Int(_swDouble(m.args["edge"] ?? "1", 1))
                let isz = _measure(inset, proposed: CGSize(width: proposed.width, height: -1), env: env)
                if edge & 1 != 0 || edge & 4 != 0 {
                    return CGSize(width: max(cs.width, isz.width), height: cs.height + isz.height)
                }
                return CGSize(width: cs.width + isz.width, height: max(cs.height, isz.height))
            }
            return cs
        case "fixedSize":
            let cs = _measure(child, proposed: CGSize(width: m.fixedX ? -1 : proposed.width, height: m.fixedY ? -1 : proposed.height), env: env)
            return CGSize(width: m.fixedX ? cs.width : (proposed.width >= 0 ? proposed.width : cs.width),
                          height: m.fixedY ? cs.height : (proposed.height >= 0 ? proposed.height : cs.height))
        case "safeAreaPadding":
            let (t, l, b, r) = _modInsets(m)
            let inner = CGSize(width: proposed.width >= 0 ? max(0, proposed.width - l - r) : -1,
                               height: proposed.height >= 0 ? max(0, proposed.height - t - b) : -1)
            let cs = _measure(child, proposed: inner, env: env)
            return CGSize(width: cs.width + l + r, height: cs.height + t + b)
        case "containerRelativeFrame":
            let axes = Int(_swDouble(m.args["axes"] ?? "3", 3))
            let cs = _measure(child, proposed: CGSize(width: (axes & 1) != 0 ? proposed.width : -1, height: (axes & 2) != 0 ? proposed.height : -1), env: env)
            var w = cs.width, h = cs.height
            if (axes & 1) != 0 && proposed.width >= 0 { w = proposed.width }
            if (axes & 2) != 0 && proposed.height >= 0 { h = proposed.height }
            return CGSize(width: w, height: h)
        case "italic":
            cenv.italic = m.args["on"] != "0"
            return _measure(child, proposed: proposed, env: cenv)
        case "truncationMode":
            let mode = m.args["mode"] ?? "tail"
            cenv.truncation = mode == "head" ? 1 : (mode == "middle" ? 2 : (mode == "tail" ? 3 : 0))
            return _measure(child, proposed: proposed, env: cenv)
        case "minimumScaleFactor":
            cenv.minScale = CGFloat(_swDouble(m.args["f"] ?? "1", 1))
            return _measure(child, proposed: proposed, env: cenv)
        case "mask":
            return _measure(child, proposed: proposed, env: env)
        case "compositingGroup", "drawingGroup":
            return _measure(child, proposed: proposed, env: env)
        case "drag", "onHover", "onLongPress", "magnify", "magnifyEnd", "rotate", "rotateEnd", "contextMenu", "toolbar", "searchable", "popover", "confirmationDialog", "ignoresSafeArea", "coordinateSpace", "scrollTargetBehavior", "scrollTargetLayout", "visualEffect", "onSubmit", "keyboardShortcut", "submitLabel", "focused", "accessibilityLabel", "accessibilityIdentifier", "accessibilityHint", "accessibilityValue", "accessibilityHidden", "controlSize", "allowsHitTesting", "monospacedDigit", "textCase", "tracking", "kerning", "lineSpacing", "baselineOffset", "inspector", "fileImporter", "fileExporter", "onDrop", "onDrag", "task", "refreshable", "scrollPosition", "redacted", "privacySensitive", "blendMode", "mask":
            if m.name == "mask", let mb = m.builder {
                return _measure(mb(), proposed: proposed, env: env)
            }
            return _measure(child, proposed: proposed, env: cenv)
        default:
            return _measure(child, proposed: proposed, env: cenv)
        }
    }

    private func _measureVStack(_ n: _VNode, proposed: CGSize, env: _Env) -> CGSize {
        return _measureVStackLike(n, proposed: proposed, env: env, spacing: CGFloat(_swDouble(n.props["spacing"] ?? "8", 8)))
    }

    private func _spacerMin(_ n: _VNode) -> CGFloat {
        if n.kind == "Spacer" { return CGFloat(_swDouble(n.props["min"] ?? "8", 8)) }
        var m: CGFloat = 0
        for c in n.children { m = max(m, _spacerMin(c)) }
        return m
    }
    private func _measureVStackLike(_ n: _VNode, proposed: CGSize, env: _Env, spacing: CGFloat) -> CGSize {
        let kids = _flatten(n.children)
        if kids.isEmpty { return CGSize(width: 0, height: 0) }
        var totalH: CGFloat = 0
        var maxW: CGFloat = 0
        var hasSpacer = false
        var flexH: CGFloat = 0
        for c in kids {
            if _containsSpacer(c) { hasSpacer = true; totalH += _spacerMin(c); maxW = max(maxW, 8); continue }
            let s = _measure(c, proposed: CGSize(width: proposed.width, height: -1), env: env)
            if _isHeightFlexible(c) && s.height <= 0 { flexH += 1 }
            totalH += s.height
            maxW = max(maxW, s.width)
        }
        totalH += spacing * CGFloat(kids.count - 1)
        var w = proposed.width >= 0 ? max(maxW, 0) : maxW
        // Fill proposed width if any child is flexible (Color/Divider) or spacer.
        if proposed.width >= 0 && (hasSpacer || kids.contains(where: { _isWidthFlexible($0) })) { w = proposed.width }
        var h = totalH
        if proposed.height >= 0 && hasSpacer { h = max(totalH, proposed.height) }
        return CGSize(width: w, height: h)
    }

    private func _isWidthFlexible(_ n: _VNode) -> Bool {
        if n.kind == "Color" || n.kind == "LinearGradient" || n.kind == "RadialGradient" || n.kind == "AngularGradient" || n.kind == "Divider" || n.kind == "Spacer" { return true }
        if n.kind == "Modified", let m = n.mod {
            if m.name == "frame" || m.name == "frame.flex" { return false }
            return _isWidthFlexible(n.children.first ?? n)
        }
        return false
    }
    private func _hasFixedFrame(_ n: _VNode) -> Bool {
        if n.kind == "Modified", let m = n.mod, m.name == "frame" || m.name == "frame.flex" { return true }
        if n.kind == "Modified" { return _hasFixedFrame(n.children.first ?? n) }
        return false
    }

    private func _isHeightFlexible(_ n: _VNode) -> Bool {
        if n.kind == "Color" || n.kind == "LinearGradient" || n.kind == "RadialGradient" || n.kind == "AngularGradient" || n.kind == "Divider" || n.kind == "Spacer" { return true }
        if n.kind == "Modified", let m = n.mod {
            if m.name == "frame" || m.name == "frame.flex" { return false }
            return _isHeightFlexible(n.children.first ?? n)
        }
        return false
    }

    private func _measureHStack(_ n: _VNode, proposed: CGSize, env: _Env) -> CGSize {
        let spacing = CGFloat(_swDouble(n.props["spacing"] ?? "8", 8))
        let kids = _flatten(n.children)
        if kids.isEmpty { return CGSize(width: 0, height: 0) }
        var cenv = env; cenv.inHorizontalStack = true
        var totalW: CGFloat = 0, maxH: CGFloat = 0
        var hasSpacer = false
        for c in kids {
            if _containsSpacer(c) { hasSpacer = true; totalW += _spacerMin(c); maxH = max(maxH, 8); continue }
            let s = _measure(c, proposed: CGSize(width: -1, height: proposed.height), env: cenv)
            totalW += s.width
            maxH = max(maxH, s.height)
        }
        totalW += spacing * CGFloat(kids.count - 1)
        var w = totalW
        if proposed.width >= 0 && hasSpacer { w = max(totalW, proposed.width) }
        var h = maxH
        if proposed.height >= 0 && (hasSpacer || kids.contains(where: { _isHeightFlexible($0) })) { h = proposed.height }
        return CGSize(width: w, height: h)
    }

    private func _measureZStack(_ n: _VNode, proposed: CGSize, env: _Env) -> CGSize {
        let kids = _flatten(n.children)
        var w: CGFloat = 0, h: CGFloat = 0
        for c in kids {
            let s = _measure(c, proposed: proposed, env: env)
            w = max(w, s.width); h = max(h, s.height)
        }
        if proposed.width >= 0 && kids.contains(where: { _isWidthFlexible($0) }) { w = proposed.width }
        if proposed.height >= 0 && kids.contains(where: { _isHeightFlexible($0) }) { h = proposed.height }
        return CGSize(width: w, height: h)
    }

    private func _measureGrid(_ n: _VNode, proposed: CGSize, env: _Env) -> CGSize {
        let rows = _flatten(n.children)
        var maxW: CGFloat = 0, totalH: CGFloat = 0
        let vs = CGFloat(_swDouble(n.props["vspacing"] ?? "8", 8))
        let hs = CGFloat(_swDouble(n.props["hspacing"] ?? "8", 8))
        var colCount = 0
        for r in rows {
            let cells = _flatten(r.children)
            colCount = max(colCount, cells.count)
        }
        var colW = [CGFloat](repeating: 0, count: max(1, colCount))
        for r in rows {
            let cells = _flatten(r.children)
            var rowH: CGFloat = 0
            for (i, c) in cells.enumerated() {
                let s = _measure(c, proposed: CGSize(width: -1, height: -1), env: env)
                if i < colW.count { colW[i] = max(colW[i], s.width) }
                rowH = max(rowH, s.height)
            }
            totalH += rowH
            maxW = max(maxW, colW.reduce(0, +) + hs * CGFloat(max(0, colCount - 1)))
        }
        totalH += vs * CGFloat(max(0, rows.count - 1))
        return CGSize(width: proposed.width >= 0 ? max(maxW, proposed.width) : maxW, height: totalH)
    }

    // ---- drawing ----

    private func _alignOrigin(_ align: Alignment, child: CGSize, in rect: CGRect) -> CGPoint {
        var x = rect.minX, y = rect.minY
        switch align.h.raw {
        case "center": x = rect.minX + (rect.width - child.width) / 2
        case "trailing": x = rect.minX + rect.width - child.width
        default: break
        }
        switch align.v.raw {
        case "center": y = rect.minY + (rect.height - child.height) / 2
        case "bottom": y = rect.minY + rect.height - child.height
        default: break
        }
        return CGPoint(x: x, y: y)
    }

    func _draw(_ n: _VNode, rect: CGRect, env: _Env, ctx: CGContext) {
        stats.nodeCount += 1
        n.frames.append(rect)
        if n.kind == "Text" || n.kind == "Button" || n.kind == "Color" || n.kind == "Shape" {
            stats.frames2.append(rect)
        }
        let prevEnv = EnvironmentValues.current
        EnvironmentValues.current = env.envValues
        defer { EnvironmentValues.current = prevEnv }

        switch n.kind {
        case "Empty":
            return
        case "Spacer", "Divider":
            if n.kind == "Divider" {
                ctx.setFillColor(CGColor(red: 0.8, green: 0.8, blue: 0.8, alpha: 1))
                ctx.fill(rect)
            }
            return
        case "Text":
            var t = n.props["text"] ?? ""
            switch env.textCase {
            case .uppercase: t = t.uppercased()
            case .lowercase: t = t.lowercased()
            default: break
            }
            stats.texts.append(t)
            if env.redacted {
                ctx.setFillColor(CGColor(red: 0.75, green: 0.75, blue: 0.75, alpha: 1))
                ctx.fillRoundedRect(CGRect(x: rect.minX, y: rect.minY + rect.height * 0.25, width: rect.width, height: rect.height * 0.5), cornerRadius: 3)
                return
            }
            if env.privacySensitive {
                ctx.setFillColor(CGColor(red: 0.3, green: 0.3, blue: 0.3, alpha: 1))
                ctx.fill(rect)
                return
            }
            var drawT = t
            var fontSize = env.fontSize
            let availW = rect.width
            let nat = _swTextWidth(drawT, fontSize, env.textWeight)
            if env.minScale < 1 && availW > 0 && nat > availW {
                fontSize = max(env.fontSize * env.minScale, env.fontSize * availW / nat)
            }
            if env.truncation != 0 && !t.contains("\n") && availW > 0 {
                drawT = _swTruncateText(drawT, fontSize: fontSize, width: availW, mode: env.truncation)
            }
            let drawRect = env.kerning != 0 || env.tracking != 0
                ? CGRect(x: rect.minX, y: rect.minY, width: rect.width + (env.kerning + env.tracking) * CGFloat(max(0, drawT.count - 1)), height: rect.height)
                : rect
            if env.italic {
                stats.italicCount += 1
                ctx.saveGState()
                ctx.concatenate(CGAffineTransform(a: 1, b: 0, c: 0.2, d: 1, tx: -rect.minY * 0.2, ty: 0))
                ctx.drawTextAligned(drawT, in: drawRect, fontSize: fontSize, color: env.foreground._cg, alignment: env.textAlign)
                if env.fontWeight == .bold || env.fontWeight == .semibold || env.fontWeight == .heavy || env.fontWeight == .black {
                    ctx.drawTextAligned(drawT, in: drawRect.offsetBy(dx: 1, dy: 0), fontSize: fontSize, color: env.foreground._cg, alignment: env.textAlign)
                }
                ctx.restoreGState()
                return
            }
            let ascent = _swLineAscent(env)
            ctx.drawTextAligned(drawT, in: drawRect, fontSize: fontSize, color: env.foreground._cg, alignment: env.textAlign, ascent: ascent, weight: env.textWeight)
            if env.fontWeight == .bold || env.fontWeight == .semibold || env.fontWeight == .heavy || env.fontWeight == .black {
                // Real SF Pro wght axis is applied above; no faux bold needed.
            }
            if env.strikethrough && !drawT.isEmpty {
                stats.strikethroughs += 1
                ctx.setStrokeColor((env.strikethroughColor ?? env.foreground)._cg)
                ctx.setLineWidth(1)
                let sy = drawRect.minY + drawRect.height * 0.55
                ctx.stroke(CGRect(x: drawRect.minX, y: sy, width: drawRect.width, height: 0.5))
            }
            return
        case "Image", "Image.symbol":
            let name = n.props["name"] ?? ""
            stats.texts.append("[img:\(name)]")
            if let img = n.cgImage, !img.pixels.isEmpty {
                ctx.drawPixels(img.pixels, width: img.width, height: img.height, in: rect)
            } else {
                ctx.setFillColor(_swCGColor(env.foreground.hexString == "000000" ? "888888" : env.foreground.hexString))
                if n.kind == "Image.symbol" {
                    ctx.fillEllipse(in: rect)
                } else {
                    ctx.fill(rect)
                }
            }
            return
        case "Color":
            let base = _swCGColor(n.props["hex"] ?? env.foreground.hexString)
            let al = CGFloat(_swDouble(n.props["alpha"] ?? "1", 1))
            if al <= 0 { return }
            let comps = base.components
            let col = comps.count >= 4 ? CGColor(red: comps[0], green: comps[1], blue: comps[2], alpha: al) : base
            ctx.setFillColor(col)
            ctx.fill(rect)
            return
        case "Shape":
            let path: Path
            if let s = n.shape as? any Shape { path = s.path(in: CGRect(origin: .zero, size: rect.size)) } else { path = Path(rect) }
            _emitPath(path, in: rect, ctx: ctx, fill: env.shapeStyle == "fill", color: env.foreground._cg, lineWidth: env.lineWidth)
            return
        case "LinearGradient":
            ctx.saveGState()
            ctx.clip(to: rect)
            let colors = (n.props["colors"] ?? "000000").split(separator: ",").map { _swCGColor(String($0)) }
            let sp = _parsePoint(n.props["start"] ?? "0.5,0")
            let ep = _parsePoint(n.props["end"] ?? "0.5,1")
            let locs = (n.props["locations"] ?? "").split(separator: ",").map { CGFloat(_swDouble(String($0))) }
            ctx.drawLinearGradient(colors: colors, locations: locs, start: CGPoint(x: rect.minX + sp.x * rect.width, y: rect.minY + sp.y * rect.height),
                                   end: CGPoint(x: rect.minX + ep.x * rect.width, y: rect.minY + ep.y * rect.height))
            ctx.restoreGState()
            return
        case "RadialGradient":
            ctx.saveGState()
            ctx.clip(to: rect)
            let colors = (n.props["colors"] ?? "000000").split(separator: ",").map { _swCGColor(String($0)) }
            let cp = _parsePoint(n.props["center"] ?? "0.5,0.5")
            let c = CGPoint(x: rect.minX + cp.x * rect.width, y: rect.minY + cp.y * rect.height)
            ctx.drawRadialGradient(colors: colors, locations: [], startCenter: c, startRadius: CGFloat(_swDouble(n.props["startRadius"] ?? "0")),
                                   endCenter: c, endRadius: CGFloat(_swDouble(n.props["endRadius"] ?? "100")))
            ctx.restoreGState()
            return
        case "AngularGradient":
            ctx.saveGState()
            ctx.clip(to: rect)
            let colors = (n.props["colors"] ?? "000000").split(separator: ",").map { _swCGColor(String($0)) }
            let cp = _parsePoint(n.props["center"] ?? "0.5,0.5")
            let c = CGPoint(x: rect.minX + cp.x * rect.width, y: rect.minY + cp.y * rect.height)
            ctx.drawAngularGradient(colors: colors, center: c, radius: min(rect.width, rect.height) / 2,
                                    startAngle: CGFloat(_swDouble(n.props["startAngle"] ?? "0")), endAngle: CGFloat(_swDouble(n.props["endAngle"] ?? "6.28")))
            ctx.restoreGState()
            return
        case "VStack":
            _drawVStack(n, rect: rect, env: env, ctx: ctx, spacing: CGFloat(_swDouble(n.props["spacing"] ?? "8", 8)))
            return
        case "HStack":
            _drawHStack(n, rect: rect, env: env, ctx: ctx, spacing: CGFloat(_swDouble(n.props["spacing"] ?? "8", 8)))
            return
        case "ZStack":
            let kids = _flatten(n.children)
            var rects: [CGRect] = []
            let align = Alignment(horizontal: HorizontalAlignment(raw: n.props["alignment"]?.split(separator: "/").first.map(String.init) ?? "center"),
                                  vertical: VerticalAlignment(raw: n.props["alignment"]?.split(separator: "/").last.map(String.init) ?? "center"))
            for c in kids {
                let cs = _measure(c, proposed: CGSize(width: rect.width, height: rect.height), env: env)
                rects.append(CGRect(origin: _alignOrigin(align, child: cs, in: rect), size: cs))
            }
            n.childRects = rects
            let order = (0..<kids.count).sorted { a, b in
                let za = _dwZIndex(kids[a]), zb = _dwZIndex(kids[b])
                return za == zb ? a < b : za < zb
            }
            for i in order { _draw(kids[i], rect: rects[i], env: env, ctx: ctx) }
            return
        case "List", "Form", "GroupBox", "Section":
            if n.kind == "List" && placeholderMode {
                _swDrawPlaceholder(ctx, in: rect)
                return
            }
            if n.kind == "GroupBox" {
                ctx.saveGState()
                ctx.setStrokeColor(CGColor(red: 0.75, green: 0.75, blue: 0.75, alpha: 1))
                ctx.setLineWidth(1)
                ctx.addRoundedRect(in: rect, cornerWidth: 6, cornerHeight: 6)
                ctx.strokePath()
                ctx.restoreGState()
            } else if n.kind == "List" {
                if !env.hideListBackground {
                    ctx.saveGState()
                    ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
                    ctx.fill(rect)
                    ctx.restoreGState()
                }
            }
            let before = n.childRects.count
            _drawVStack(n, rect: rect, env: env, ctx: ctx, spacing: n.kind == "List" ? 0 : 8)
            if n.kind == "List" && n.childRects.count > before {
                // Hairline separators between rows.
                ctx.saveGState()
                ctx.setFillColor(CGColor(red: 0.85, green: 0.85, blue: 0.85, alpha: 1))
                var i = 1
                while i < n.childRects.count {
                    let r = n.childRects[i]
                    ctx.fill(CGRect(x: r.minX, y: r.minY, width: r.width, height: 1))
                    i += 1
                }
                ctx.restoreGState()
            }
            return
        case "ScrollView":
            // ImageRenderer placeholder: ScrollView content is not rendered.
            if placeholderMode { return }
            let kids = _flatten(n.children)
            if let c = kids.first {
                let horizontal = n.props["axes"] == "0"
                let cs = horizontal
                    ? _measure(c, proposed: CGSize(width: -1, height: rect.height), env: env)
                    : _measure(c, proposed: CGSize(width: rect.width, height: -1), env: env)
                let r = horizontal
                    ? CGRect(x: rect.minX, y: rect.minY, width: cs.width, height: rect.height)
                    : CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: cs.height)
                n.childRects = [r]
                ctx.saveGState()
                ctx.clip(to: rect)
                _draw(c, rect: r, env: env, ctx: ctx)
                ctx.restoreGState()
            }
            return
        case "Group":
            let kids = _flatten(n.children)
            if kids.count == 1 {
                let r = CGRect(origin: rect.origin, size: rect.size)
                n.childRects = [r]
                _draw(kids[0], rect: r, env: env, ctx: ctx)
            } else {
                _drawVStack(n, rect: rect, env: env, ctx: ctx, spacing: 0)
            }
            return
        case "GeometryReader":
            let child: _VNode
            if let b = n.geometryBuilder {
                child = b(rect.size)
                n.children = [child]
            } else {
                child = n.children.first ?? _VNode(kind: "Empty")
            }
            // GeometryReader places its content at the top-leading corner and
            // proposes its own size; a smaller child keeps its ideal size.
            let cs = _measure(child, proposed: rect.size, env: env)
            let cr = CGRect(x: rect.minX, y: rect.minY, width: min(cs.width, rect.width), height: min(cs.height, rect.height))
            n.childRects = [cr]
            _draw(child, rect: cr, env: env, ctx: ctx)
            return
        case "Grid":
            _drawGrid(n, rect: rect, env: env, ctx: ctx)
            return
        case "GridRow":
            _drawHStack(n, rect: rect, env: env, ctx: ctx, spacing: 8)
            return
        case "LazyVGrid":
            _drawLazyGrid(n, rect: rect, env: env, ctx: ctx, columns: Int(_swDouble(n.props["columns"] ?? "2", 2)))
            return
        case "LazyHGrid":
            _drawVStack(n, rect: rect, env: env, ctx: ctx, spacing: 8)
            return
        case "NavigationStack", "NavigationView", "TabView":
            if n.kind == "TabView" && placeholderMode {
                _swDrawPlaceholder(ctx, in: rect)
                return
            }
            _drawNavigation(n, rect: rect, env: env, ctx: ctx)
            return
        case "NavigationSplitView":
            let kids = _flatten(n.children)
            let sideW: CGFloat = min(120, rect.width * 0.35)
            if kids.count > 0 {
                let sr = CGRect(x: rect.minX, y: rect.minY, width: sideW, height: rect.height)
                ctx.saveGState()
                ctx.setFillColor(CGColor(red: 0.94, green: 0.94, blue: 0.94, alpha: 1))
                ctx.fill(sr)
                ctx.restoreGState()
                _draw(kids[0], rect: sr, env: env, ctx: ctx)
            }
            if kids.count > 1 {
                let dr = CGRect(x: rect.minX + sideW, y: rect.minY, width: rect.width - sideW, height: rect.height)
                _draw(kids[1], rect: dr, env: env, ctx: ctx)
            }
            return
        case "Canvas":
            if let rend = n.canvasRenderer {
                let cctx = CGContext(width: Int(rect.width), height: Int(rect.height))
                rend(cctx, rect.size)
                // replay the canvas context's ops into the target context
                for op in cctx.ops { ctx.ops.append(op) }
            }
            return
        case "LayoutContainer":
            _drawLayoutContainer(n, rect: rect, env: env, ctx: ctx)
            return
        case "NavigationLink":
            let label = n.children.last ?? n
            let title = _labelText(label)
            stats.buttons.append(title)
            if placeholderMode {
                let lw = _measure(label, proposed: CGSize(width: -1, height: -1), env: env).width
                _swDrawPlaceholder(ctx, in: rect, natural: CGSize(width: CGFloat(_swCeilD(Double(lw))) + 30, height: 32))
                return
            }
            ctx.setFillColor(_swCGColor("e8f0fe"))
            ctx.fillRoundedRect(rect, cornerRadius: 5)
            let ls = _measure(label, proposed: CGSize(width: -1, height: -1), env: env)
            let lr = CGRect(x: rect.minX + 8, y: rect.minY + (rect.height - ls.height) / 2, width: ls.width, height: ls.height)
            n.childRects = [lr]
            _draw(label, rect: lr, env: env, ctx: ctx)
            return
        case "Button":
            let label = n.children.first ?? _VNode(kind: "Empty")
            let title = _labelText(label)
            stats.buttons.append(title)
            if placeholderMode {
                let lw = _measure(label, proposed: CGSize(width: -1, height: -1), env: env).width
                // Apple's ImageRenderer draws the Button placeholder 1pt lower
                // than the rounded center of the 20pt control rect (the golden
                // yellow box spans y=40..71 for a rect at y=45..65).
                _swDrawPlaceholder(ctx, in: rect.offsetBy(dx: 0, dy: 1), natural: CGSize(width: CGFloat(_swCeilD(Double(lw))) + 30, height: 32))
                return
            }
            ctx.setFillColor(_swCGColor("007aff"))
            ctx.fillRoundedRect(rect, cornerRadius: 6)
            // macOS default button style: plain label tinted with the accent
            // color (no filled background).
            let ls = _measure(label, proposed: CGSize(width: -1, height: -1), env: env)
            var lenv = env
            lenv.foreground = Color.white
            let lr = CGRect(x: rect.midX - ls.width / 2, y: rect.midY - ls.height / 2, width: ls.width, height: ls.height)
            n.childRects = [lr]
            if label.kind == "Text" {
                // Button label is always drawn white and centered; record the
                // same stats as a normal Text draw.
                let t = label.props["text"] ?? ""
                stats.nodeCount += 1
                stats.texts.append(t)
                label.frames.append(lr)
                let tf = NSFont.systemFontOfSize(13)
                let tw = tf.width(of: t)
                let th = tf.lineHeight
                ctx.drawText(t, at: CGPoint(x: rect.midX - tw / 2, y: rect.midY - th / 2), fontSize: 13, color: Color.white._cg)
            } else {
                _draw(label, rect: lr, env: lenv, ctx: ctx)
            }
            return
        case "Toggle":
            let label = env.labelsHidden ? nil : n.children.first
            var lw: CGFloat = 0
            if let l = label {
                let ls = _measure(l, proposed: CGSize(width: -1, height: -1), env: env)
                lw = ls.width
                let lr = CGRect(x: rect.minX, y: rect.minY + (rect.height - ls.height) / 2, width: ls.width, height: ls.height)
                n.childRects = [lr]
                _draw(l, rect: lr, env: env, ctx: ctx)
            }
            let on = n.props["isOn"] == "1"
            let sr = CGRect(x: rect.maxX - 40, y: rect.minY + (rect.height - 24) / 2, width: 40, height: 24)
            let onColor = env.accent?._cg ?? NSColor.systemGreen.cgColorValue
            ctx.setFillColor((on ? onColor : NSColor.lightGray.cgColorValue))
            ctx.fillRoundedRect(sr, cornerRadius: 12)
            ctx.setFillColor(NSColor.white.cgColorValue)
            let d: CGFloat = 20
            ctx.fillEllipse(in: CGRect(x: on ? sr.maxX - d - 2 : sr.minX + 2, y: sr.minY + 2, width: d, height: d))
            return
        case "Slider":
            let v = _swDouble(n.props["value"] ?? "0"), mn = _swDouble(n.props["min"] ?? "0"), mx = _swDouble(n.props["max"] ?? "1")
            let frac = mx > mn ? CGFloat((v - mn) / (mx - mn)) : 0
            ctx.setFillColor(NSColor.lightGray.cgColorValue)
            ctx.fillRoundedRect(CGRect(x: rect.minX, y: rect.midY - 2, width: rect.width, height: 4), cornerRadius: 2)
            ctx.setFillColor(NSColor.systemBlue.cgColorValue)
            ctx.fillRoundedRect(CGRect(x: rect.minX, y: rect.midY - 2, width: rect.width * max(0, min(1, frac)), height: 4), cornerRadius: 2)
            ctx.fillEllipse(in: CGRect(x: rect.minX + rect.width * max(0, min(1, frac)) - 8, y: rect.midY - 8, width: 16, height: 16))
            return
        case "Stepper":
            if let l = n.children.first {
                let ls = _measure(l, proposed: CGSize(width: -1, height: -1), env: env)
                let lr = CGRect(x: rect.minX, y: rect.minY + (rect.height - ls.height) / 2, width: ls.width, height: ls.height)
                n.childRects = [lr]
                _draw(l, rect: lr, env: env, ctx: ctx)
            }
            ctx.setFillColor(NSColor.controlBackgroundColor.cgColorValue)
            ctx.fillRoundedRect(CGRect(x: rect.maxX - 58, y: rect.minY, width: 58, height: rect.height), cornerRadius: 4)
            ctx.drawText("-", at: CGPoint(x: rect.maxX - 44, y: rect.minY + 2), fontSize: 14, color: NSColor.labelColor.cgColorValue)
            ctx.drawText("+", at: CGPoint(x: rect.maxX - 20, y: rect.minY + 2), fontSize: 14, color: NSColor.labelColor.cgColorValue)
            return
        case "TextField", "SecureField":
            ctx.setFillColor(NSColor.textBackgroundColor.cgColorValue)
            ctx.fillRoundedRect(rect, cornerRadius: 4)
            let text = n.props["text"] ?? ""
            let shown = text.isEmpty ? (n.props["title"] ?? "") : (n.kind == "SecureField" ? String(repeating: "•", count: text.count) : text)
            ctx.drawText(shown, in: rect, fontSize: env.fontSize, color: (text.isEmpty ? NSColor.secondaryLabelColor : NSColor.labelColor).cgColorValue)
            return
        case "ProgressView":
            let v = _swDouble(n.props["value"] ?? "", 0), total = _swDouble(n.props["total"] ?? "1", 1)
            ctx.setFillColor(NSColor.lightGray.cgColorValue)
            ctx.fillRoundedRect(rect, cornerRadius: 3)
            if n.props["value"] != nil && n.props["value"] != "" {
                ctx.setFillColor(NSColor.systemBlue.cgColorValue)
                let frac = total > 0 ? CGFloat(v / total) : 0
                ctx.fillRoundedRect(CGRect(x: rect.minX, y: rect.minY, width: rect.width * max(0, min(1, frac)), height: rect.height), cornerRadius: 3)
            }
            return
        case "Picker", "ColorPicker":
            let label = n.props["title"] ?? _labelText(n.children.first ?? n)
            ctx.setFillColor(NSColor.controlBackgroundColor.cgColorValue)
            ctx.fillRoundedRect(rect, cornerRadius: 4)
            ctx.drawText(label, at: CGPoint(x: rect.minX + 6, y: rect.minY + (rect.height - env.fontSize * 1.3) / 2), fontSize: env.fontSize, color: env.foreground._cg)
            return
        case "Label":
            if env.labelsHidden { return }
            _drawHStack(n, rect: rect, env: env, ctx: ctx, spacing: 6)
            return
        case "Link":
            let title = _labelText(n.children.first ?? n)
            stats.buttons.append(title)
            var lenv = env
            lenv.foreground = Color.blue
            ctx.drawText(title, in: rect, fontSize: env.fontSize, color: Color.blue._cg)
            return
        case "Modified":
            _drawModified(n, rect: rect, env: env, ctx: ctx)
            return
        case "ViewThatFits":
            let kids = _flatten(n.children)
            let availW = CGFloat(_swDouble(n.props["_availW"] ?? "-1", -1))
            let availH = CGFloat(_swDouble(n.props["_availH"] ?? "-1", -1))
            var chosen: _VNode? = nil
            for k in kids {
                let s = _measure(k, proposed: CGSize(width: -1, height: -1), env: env)
                if (availW < 0 || s.width <= availW + 0.001) && (availH < 0 || s.height <= availH + 0.001) { chosen = k; break }
            }
            let k = chosen ?? kids.first
            if let k = k {
                let s = _measure(k, proposed: CGSize(width: -1, height: -1), env: env)
                let r = CGRect(origin: rect.origin, size: CGSize(width: min(rect.width, s.width), height: min(rect.height, s.height)))
                n.childRects = [r]
                _draw(k, rect: r, env: env, ctx: ctx)
            }
            return
        case "PhaseAnimator":
            stats.phaseAnimatorCalls += 1
            if let pb = n.phaseBuilder {
                let count = max(1, Int(_swDouble(n.props["phases"] ?? "1", 1)))
                var nodes: [_VNode] = []
                for i in 0..<count {
                    let node = pb(i)
                    nodes.append(node)
                    stats.phaseAnimatorPhases.append(i)
                    let txt = _renderStatsTexts(node)
                    if !txt.isEmpty { stats.phaseAnimatorTexts.append(txt) }
                }
                let idx = _dwPhaseIndex % count
                n.childRects = [rect]
                _draw(nodes[max(0, min(idx, count - 1))], rect: rect, env: env, ctx: ctx)
                return
            }
            let kids = _flatten(n.children)
            if let k = kids.first { n.childRects = [rect]; _draw(k, rect: rect, env: env, ctx: ctx) }
            return
        case "KeyframeAnimator":
            stats.keyframeAnimatorCalls += 1
            if let kb = n.keyframeBuilder {
                let dur = n.keyframeDuration
                var samples: [String] = []
                for f in [0.0, 0.5, 1.0] { samples.append(_dwEvalText(kb(dur * f))) }
                stats.keyframeEvaluated.append(samples.joined(separator: ","))
                let t = max(0, min(1, _dwKeyframeTime)) * dur
                n.childRects = [rect]
                _draw(kb(t), rect: rect, env: env, ctx: ctx)
                return
            }
            let kids = _flatten(n.children)
            if let k = kids.first { n.childRects = [rect]; _draw(k, rect: rect, env: env, ctx: ctx) }
            return
        case "Menu", "ShareLink", "LabeledContent", "Tab", "Table", "DisclosureGroup", "OutlineGroup", "AsyncImage", "TimelineView", "ViewRepresentable":
            _v2Draw(n, rect: rect, env: env, ctx: ctx)
            return
        default:
            let kids = _flatten(n.children)
            for c in kids {
                let cs = _measure(c, proposed: rect.size, env: env)
                _draw(c, rect: CGRect(origin: rect.origin, size: cs), env: env, ctx: ctx)
            }
        }
    }

    private func _layoutSizes(_ n: _VNode, proposed: CGSize, env: _Env) -> [CGSize] {
        return _flatten(n.children).map { c in _measure(c, proposed: CGSize(width: proposed.width, height: proposed.height), env: env) }
    }
    private func _measureLayoutContainer(_ n: _VNode, proposed: CGSize, env: _Env) -> CGSize {
        let sizes = _layoutSizes(n, proposed: proposed, env: env)
        if let ls = n.layoutSize {
            return ls(ProposedViewSize(width: proposed.width >= 0 ? proposed.width : nil, height: proposed.height >= 0 ? proposed.height : nil), sizes)
        }
        if let lay = n.layout as? VStackLayout {
            var cache: Void = ()
            return lay.sizeThatFits(proposal: ProposedViewSize(width: proposed.width >= 0 ? proposed.width : nil, height: proposed.height >= 0 ? proposed.height : nil), subviews: LayoutSubviews(nodes: _flatten(n.children), sizes: sizes), cache: &cache)
        }
        if let lay = n.layout as? HStackLayout {
            var cache: Void = ()
            return lay.sizeThatFits(proposal: ProposedViewSize(width: proposed.width >= 0 ? proposed.width : nil, height: proposed.height >= 0 ? proposed.height : nil), subviews: LayoutSubviews(nodes: _flatten(n.children), sizes: sizes), cache: &cache)
        }
        var w: CGFloat = 0, h: CGFloat = 0
        for s in sizes { w = max(w, s.width); h = max(h, s.height) }
        return CGSize(width: proposed.width >= 0 ? proposed.width : w, height: proposed.height >= 0 ? proposed.height : h)
    }
    private func _drawLayoutContainer(_ n: _VNode, rect: CGRect, env: _Env, ctx: CGContext) {
        let kids = _flatten(n.children)
        let sizes = _layoutSizes(n, proposed: rect.size, env: env)
        let subviews = LayoutSubviews(nodes: kids, sizes: sizes)
        let prop = ProposedViewSize(width: rect.width, height: rect.height)
        if let lp = n.layoutPlace {
            lp(rect, prop, sizes)
        } else if let lay = n.layout as? VStackLayout {
            var cache: Void = ()
            lay.placeSubviews(in: rect, proposal: prop, subviews: subviews, cache: &cache)
        } else if let lay = n.layout as? HStackLayout {
            var cache: Void = ()
            lay.placeSubviews(in: rect, proposal: prop, subviews: subviews, cache: &cache)
        }
        // placeSubviews() writes _place on every child; collect positions
        // first (they are set per child), then draw each at its placed rect.
        var rects: [CGRect] = []
        for (i, c) in kids.enumerated() {
            var r = CGRect(origin: rect.origin, size: sizes[i])
            if let pl = c.props["_place"] {
                let parts = pl.split(separator: ",")
                if parts.count >= 2 {
                    let x = _swDouble(String(parts[0])), y = _swDouble(String(parts[1]))
                    r.origin = CGPoint(x: CGFloat(x), y: CGFloat(y))
                }
            }
            rects.append(r)
        }
        for (i, c) in kids.enumerated() {
            _draw(c, rect: rects[i], env: env, ctx: ctx)
        }
        n.childRects = rects
    }

    private func _parsePoint(_ s: String) -> CGPoint {
        let parts = s.split(separator: ",")
        let x = parts.count > 0 ? CGFloat(_swDouble(String(parts[0]))) : 0
        let y = parts.count > 1 ? CGFloat(_swDouble(String(parts[1]))) : 0
        return CGPoint(x: x, y: y)
    }

    private func _emitPath(_ path: Path, in rect: CGRect, ctx: CGContext, fill: Bool, color: CGColor, lineWidth: CGFloat) {
        // Translate path (which is in 0..rect.size coordinates) into rect origin.
        let t = CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: rect.minX, ty: rect.minY)
        let p = path.applying(t)
        ctx.beginPath()
        for e in p.elements {
            switch e {
            case .move(to: let pt): ctx.move(to: pt)
            case .line(to: let pt): ctx.addLine(to: pt)
            case .quadCurve(to: let pt, control: let c): ctx.addQuadCurve(to: pt, control: c)
            case .curve(to: let pt, control1: let c1, control2: let c2): ctx.addCurve(to: pt, controlPoint1: c1, controlPoint2: c2)
            case .closeSubpath: ctx.closePath()
            }
        }
        if fill {
            ctx.setFillColor(color)
            ctx.fillPath()
        } else {
            ctx.setStrokeColor(color)
            ctx.setLineWidth(lineWidth)
            ctx.strokePath()
        }
    }

    private func _drawVStack(_ n: _VNode, rect: CGRect, env: _Env, ctx: CGContext, spacing: CGFloat) {
        let kids = _flatten(n.children)
        if kids.isEmpty { n.childRects = []; return }
        var sizes: [CGSize] = []
        var flexible: [Int] = []
        var totalH: CGFloat = 0
        for (i, c) in kids.enumerated() {
            if _containsSpacer(c) {
                sizes.append(CGSize(width: 0, height: _spacerMin(c)))
                totalH += _spacerMin(c)
                flexible.append(i)
                continue
            }
            var s = _measure(c, proposed: CGSize(width: rect.width, height: -1), env: env)
            if _isWidthFlexible(c) && rect.width > 0 { s.width = rect.width }
            // Only a bare flexible child (no explicit frame) stretches along
            // the stack axis.
            if _isHeightFlexible(c) && !_hasFixedFrame(c) { flexible.append(i) }
            sizes.append(s)
            totalH += s.height
        }
        totalH += spacing * CGFloat(kids.count - 1)
        if !flexible.isEmpty && rect.height > totalH {
            let extra = (rect.height - totalH) / CGFloat(flexible.count)
            for i in flexible { sizes[i].height += extra }
            totalH = rect.height
        }
        let align = HorizontalAlignment(raw: n.props["alignment"] ?? "center")
        var y = rect.minY
        var rects: [CGRect] = []
        for (i, c) in kids.enumerated() {
            let s = sizes[i]
            var x = rect.minX
            if align == .center { x = rect.minX + (rect.width - s.width) / 2 }
            else if align == .trailing { x = rect.minX + rect.width - s.width }
            rects.append(CGRect(x: x, y: y, width: s.width, height: s.height))
            y += s.height + spacing
        }
        n.childRects = rects
        let order = (0..<kids.count).sorted { a, b in
            let za = _dwZIndex(kids[a]), zb = _dwZIndex(kids[b])
            return za == zb ? a < b : za < zb
        }
        for i in order { _draw(kids[i], rect: rects[i], env: env, ctx: ctx) }
    }

    private func _drawHStack(_ n: _VNode, rect: CGRect, env: _Env, ctx: CGContext, spacing: CGFloat) {
        let kids = _flatten(n.children)
        if kids.isEmpty { n.childRects = []; return }
        var cenv = env; cenv.inHorizontalStack = true
        var sizes: [CGSize] = []
        var flexible: [Int] = []
        var totalW: CGFloat = 0
        for (i, c) in kids.enumerated() {
            if _containsSpacer(c) {
                sizes.append(CGSize(width: _spacerMin(c), height: 0))
                totalW += _spacerMin(c)
                flexible.append(i)
                continue
            }
            let s = _measure(c, proposed: CGSize(width: -1, height: rect.height), env: cenv)
            sizes.append(s)
            totalW += s.width
        }
        totalW += spacing * CGFloat(kids.count - 1)
        if !flexible.isEmpty && rect.width > totalW {
            let extra = (rect.width - totalW) / CGFloat(flexible.count)
            for i in flexible { sizes[i].width += extra }
        }
        let align = VerticalAlignment(raw: n.props["alignment"] ?? "center")
        var x = rect.minX
        var rects: [CGRect] = []
        for (i, c) in kids.enumerated() {
            let s = sizes[i]
            var y = rect.minY
            if align == .center { y = rect.minY + (rect.height - s.height) / 2 }
            else if align == .bottom { y = rect.minY + rect.height - s.height }
            rects.append(CGRect(x: x, y: y, width: s.width, height: s.height))
            x += s.width + spacing
        }
        n.childRects = rects
        let order = (0..<kids.count).sorted { a, b in
            let za = _dwZIndex(kids[a]), zb = _dwZIndex(kids[b])
            return za == zb ? a < b : za < zb
        }
        for i in order { _draw(kids[i], rect: rects[i], env: env, ctx: ctx) }
    }

    private func _drawGrid(_ n: _VNode, rect: CGRect, env: _Env, ctx: CGContext) {
        let rows = _flatten(n.children)
        let vs = CGFloat(_swDouble(n.props["vspacing"] ?? "8", 8))
        let hs = CGFloat(_swDouble(n.props["hspacing"] ?? "8", 8))
        var colCount = 0
        for r in rows { colCount = max(colCount, _flatten(r.children).count) }
        var colW = [CGFloat](repeating: 0, count: max(1, colCount))
        for r in rows {
            for (i, c) in _flatten(r.children).enumerated() {
                let s = _measure(c, proposed: CGSize(width: -1, height: -1), env: env)
                if i < colW.count { colW[i] = max(colW[i], s.width) }
            }
        }
        let totalW = colW.reduce(0, +) + hs * CGFloat(max(0, colCount - 1))
        if rect.width > totalW && colCount > 0 {
            let extra = (rect.width - totalW) / CGFloat(colCount)
            for i in 0..<colCount { colW[i] += extra }
        }
        var y = rect.minY
        var rowRects: [CGRect] = []
        for r in rows {
            let cells = _flatten(r.children)
            var rowH: CGFloat = 0
            var sizes: [CGSize] = []
            for c in cells {
                let s = _measure(c, proposed: CGSize(width: -1, height: -1), env: env)
                sizes.append(s); rowH = max(rowH, s.height)
            }
            var x = rect.minX
            var cellRects: [CGRect] = []
            for (i, c) in cells.enumerated() {
                let w = i < colW.count ? colW[i] : sizes[i].width
                let cr = CGRect(x: x, y: y, width: w, height: rowH)
                cellRects.append(cr)
                _draw(c, rect: cr, env: env, ctx: ctx)
                x += w + hs
            }
            r.childRects = cellRects
            let rr = CGRect(x: rect.minX, y: y, width: rect.width, height: rowH)
            rowRects.append(rr)
            y += rowH + vs
        }
        n.childRects = rowRects
    }

    private func _drawLazyGrid(_ n: _VNode, rect: CGRect, env: _Env, ctx: CGContext, columns: Int) {
        let kids = _flatten(n.children)
        let cols = max(1, columns)
        let spacing = CGFloat(_swDouble(n.props["spacing"] ?? "8", 8))
        let cellW = (rect.width - spacing * CGFloat(cols - 1)) / CGFloat(cols)
        var y = rect.minY
        var i = 0
        var rects: [CGRect] = []
        while i < kids.count {
            var rowH: CGFloat = 0
            var rowSizes: [CGSize] = []
            for j in 0..<cols where i + j < kids.count {
                let s = _measure(kids[i + j], proposed: CGSize(width: cellW, height: -1), env: env)
                rowSizes.append(s); rowH = max(rowH, s.height)
            }
            for j in 0..<rowSizes.count {
                let r = CGRect(x: rect.minX + CGFloat(j) * (cellW + spacing), y: y, width: cellW, height: rowH)
                rects.append(r)
                _draw(kids[i + j], rect: r, env: env, ctx: ctx)
            }
            y += rowH + spacing
            i += cols
        }
        n.childRects = rects
    }

    private func _collectNavDestinations(_ n: _VNode, into out: inout [String: (String) -> _VNode]) {
        for (k, b) in n.navDestinations { out[k] = b }
        for c in n.children { _collectNavDestinations(c, into: &out) }
    }

    private func _drawNavigation(_ n: _VNode, rect: CGRect, env: _Env, ctx: CGContext) {
        var destinations: [String: (String) -> _VNode] = [:]
        _collectNavDestinations(n, into: &destinations)
        var cenv = env
        cenv.navDestinations = destinations
        cenv.navPath = n.navPath
        if n.kind == "NavigationStack" || n.kind == "NavigationView" {
            if let path = n.navPath, let top = path.wrappedValue.last, let builder = destinations["String"] {
                stats.navigation = path.wrappedValue.joined(separator: "/")
                let dest = builder(top)
                n.childRects = [rect]
                _draw(dest, rect: rect, env: cenv, ctx: ctx)
                return
            }
        }
        var kids = _flatten(n.children)
        if n.kind == "TabView", let sel = n.tabSelection, !kids.isEmpty {
            let idx = max(0, min(kids.count - 1, sel.wrappedValue))
            kids = [kids[idx]]
        } else if n.kind == "TabView", let sv = n.props["selectedValue"], !sv.isEmpty {
            // typed Tab selection: pick the Tab whose value matches; render its content
            let tabs = kids.filter { $0.kind == "Tab" }
            if let t = tabs.first(where: { $0.props["value"] == sv }) {
                kids = [t]
            } else if let t = tabs.first { kids = [t] }
        }
        if let k = kids.first {
            n.childRects = [rect]
            if (n.kind == "NavigationStack" || n.kind == "NavigationView") && placeholderMode {
                let cs = _measure(k, proposed: CGSize(width: -1, height: -1), env: cenv)
                // Apple centers the content by rounding its origin to whole
                // points (content height 43 in 80 -> y=18.5 -> 19).
                let ox = _swRd(rect.midX - cs.width / 2)
                let oy = _swRd(rect.midY - cs.height / 2) + 1
                let cr = CGRect(x: ox, y: oy, width: cs.width, height: cs.height)
                _draw(k, rect: cr, env: cenv, ctx: ctx)
                return
            }
            if k.kind == "Tab" {
                // render only the Tab's content child (children: [label, content])
                if k.children.count > 1 {
                    let cs = _measure(k.children[1], proposed: rect.size, env: cenv)
                    _draw(k.children[1], rect: CGRect(origin: rect.origin, size: CGSize(width: min(rect.width, cs.width), height: min(rect.height, cs.height))), env: cenv, ctx: ctx)
                }
            } else {
                _draw(k, rect: rect, env: cenv, ctx: ctx)
            }
        }
    }

    private func _drawModified(_ n: _VNode, rect: CGRect, env: _Env, ctx: CGContext) {
        guard let m = n.mod, let child = n.children.first else { return }
        if let sb = m.styleBody {
            stats.styleModifiers.append(m.name + (m.args["style"] != nil ? ":" + (m.args["style"] ?? "") : ""))
            stats.styleApplications.append(m.name + ":" + m.styleName)
            let styled = sb(child)
            n.childRects = [rect]
            _draw(styled, rect: rect, env: env, ctx: ctx)
            return
        }
        switch m.name {
        case "padding", "padding.insets":
            let (t, l, b, r) = _modInsets(m)
            let cr = CGRect(x: rect.minX + l, y: rect.minY + t, width: max(0, rect.width - l - r), height: max(0, rect.height - t - b))
            n.childRects = [cr]
            _draw(child, rect: cr, env: env, ctx: ctx)
            return
        case "frame", "frame.flex":
            var align = Alignment.center
            if let a = m.args["align"] {
                let parts = a.split(separator: "/")
                if parts.count == 2 { align = Alignment(horizontal: HorizontalAlignment(raw: String(parts[0])), vertical: VerticalAlignment(raw: String(parts[1]))) }
            }
            var box = rect
            if m.name == "frame" {
                let fw: CGFloat? = m.args["w"] == "nil" ? nil : CGFloat(_swDouble(m.args["w"] ?? "nil"))
                let fh: CGFloat? = m.args["h"] == "nil" ? nil : CGFloat(_swDouble(m.args["h"] ?? "nil"))
                let bw = fw ?? rect.width, bh = fh ?? rect.height
                let boxOrigin = _alignOrigin(align, child: CGSize(width: bw, height: bh), in: rect)
                box = CGRect(origin: boxOrigin, size: CGSize(width: bw, height: bh))
            }
            let cs = _measure(child, proposed: box.size, env: env)
            let origin = _alignOrigin(align, child: cs, in: box)
            let cr = CGRect(origin: origin, size: cs)
            n.childRects = [cr]
            _draw(child, rect: cr, env: env, ctx: ctx)
            return
        case "foreground":
            var cenv = env
            if let c = m.color { cenv.foreground = c }
            n.childRects = [rect]
            _draw(child, rect: rect, env: cenv, ctx: ctx)
            return
        case "font":
            var cenv = env
            cenv.fontSize = CGFloat(_swDouble(m.args["size"] ?? "17", 17))
            if let asc = m.args["asc"], let desc = m.args["desc"] {
                cenv.lineAscent = CGFloat(_swDouble(asc)); cenv.lineDescent = CGFloat(_swDouble(desc))
            } else {
                cenv.lineAscent = nil; cenv.lineDescent = nil
            }
            if !env.weightExplicit, let ws = m.args["weight"] { cenv.fontWeight = Font.Weight(rawValue: ws) ?? .regular }
            cenv.textWeight = m.args["wght"].map { CGFloat(_swDouble($0)) } ?? _swWeightAxis(cenv.fontWeight, cenv.fontSize)
            if m.args["italic"] == "1" { cenv.italic = true }
            n.childRects = [rect]
            _draw(child, rect: rect, env: cenv, ctx: ctx)
            return
        case "font.weight":
            var cenv = env
            if let ws = m.args["weight"] { cenv.fontWeight = Font.Weight(rawValue: ws) ?? .regular }
            cenv.textWeight = _swWeightAxis(cenv.fontWeight, cenv.fontSize)
            n.childRects = [rect]
            _draw(child, rect: rect, env: cenv, ctx: ctx)
            return
        case "underline":
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            ctx.setStrokeColor(env.foreground._cg)
            ctx.setLineWidth(1)
            ctx.stroke(CGRect(x: rect.minX, y: rect.maxY - 2, width: rect.width, height: 0.5))
            return
        case "italic":
            if m.args["on"] == "0" {
                n.childRects = [rect]
                _draw(child, rect: rect, env: env, ctx: ctx)
                return
            }
            stats.italicCount += 1
            var ienv = env
            ienv.italic = true
            ctx.saveGState()
            ctx.concatenate(CGAffineTransform(a: 1, b: 0, c: 0.2, d: 1, tx: -rect.minY * 0.2, ty: 0))
            n.childRects = [rect]
            _draw(child, rect: rect, env: ienv, ctx: ctx)
            ctx.restoreGState()
            return
        case "truncationMode":
            var tenv = env
            let mode = m.args["mode"] ?? "tail"
            tenv.truncation = mode == "head" ? 1 : (mode == "middle" ? 2 : (mode == "tail" ? 3 : 0))
            stats.truncationModes.append(mode)
            n.childRects = [rect]
            _draw(child, rect: rect, env: tenv, ctx: ctx)
            return
        case "minimumScaleFactor":
            var menv = env
            menv.minScale = CGFloat(_swDouble(m.args["f"] ?? "1", 1))
            n.childRects = [rect]
            _draw(child, rect: rect, env: menv, ctx: ctx)
            return
        case "safeAreaPadding":
            let (t, l, b, r) = _modInsets(m)
            let cr = CGRect(x: rect.minX + l, y: rect.minY + t, width: max(0, rect.width - l - r), height: max(0, rect.height - t - b))
            n.childRects = [cr]
            _draw(child, rect: cr, env: env, ctx: ctx)
            return
        case "containerRelativeFrame":
            let axes = Int(_swDouble(m.args["axes"] ?? "3", 3))
            var w = rect.width, h = rect.height
            if let len = m.containerRelativeLength {
                // length(containerLength, count): e.g. (0.5, count) -> half the
                // container along each axis (count = number of equally sized
                // segments the container is split into).
                if (axes & 1) != 0 { w = len(rect.width, 1) }
                if (axes & 2) != 0 { h = len(rect.height, 1) }
                stats.containerRelativeFrames += 1
            } else {
                if (axes & 1) == 0 { w = _measure(child, proposed: CGSize(width: -1, height: h), env: env).width }
                if (axes & 2) == 0 { h = _measure(child, proposed: CGSize(width: w, height: -1), env: env).height }
                stats.containerRelativeFrames += 1
            }
            let cs = _measure(child, proposed: CGSize(width: w, height: h), env: env)
            var align = Alignment.center
            if let al = m.args["align"] {
                let parts = al.split(separator: "/")
                if parts.count == 2 { align = Alignment(horizontal: HorizontalAlignment(raw: String(parts[0])), vertical: VerticalAlignment(raw: String(parts[1]))) }
            }
            let box = CGRect(x: rect.minX, y: rect.minY, width: w, height: h)
            let cr = CGRect(origin: _alignOrigin(align, child: cs, in: box), size: cs)
            n.childRects = [cr]
            _draw(child, rect: cr, env: env, ctx: ctx)
            return
        case "compositingGroup":
            stats.compositingGroups += 1
            ctx.saveGState()
            ctx.beginTransparencyLayer()
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            ctx.endTransparencyLayer()
            ctx.restoreGState()
            return
        case "drawingGroup":
            stats.drawingGroups += 1
            stats.effectModifiers.append("drawingGroup")
            _drawRasterized(n, child, rect: rect, env: env, ctx: ctx, kind: "none", amount: 0)
            return
        case "opacity":
            var cenv = env
            let o = _swDouble(m.args["value"] ?? "1", 1)
            cenv.opacity *= o
            stats.opacityValues.append(o)
            let prevAlpha = ctx.alpha
            ctx.saveGState()
            ctx.setAlpha(prevAlpha * CGFloat(o))
            n.childRects = [rect]
            _draw(child, rect: rect, env: cenv, ctx: ctx)
            ctx.restoreGState()
            return
        case "disabled":
            var cenv = env
            let dis = m.disabledOn ?? (m.args["d"] == "1")
            cenv.isEnabled = !dis
            if dis {
                stats.disabledCount += 1
                ctx.saveGState()
                ctx.setAlpha(0.45)
                n.childRects = [rect]
                _draw(child, rect: rect, env: cenv, ctx: ctx)
                ctx.restoreGState()
                return
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: cenv, ctx: ctx)
            return
        case "lineLimit":
            var cenv = env
            cenv.lineLimit = Int(_swDouble(m.args["n"] ?? "0"))
            n.childRects = [rect]
            _draw(child, rect: rect, env: cenv, ctx: ctx)
            return
        case "textAlign":
            var cenv = env
            cenv.textAlign = Int(_swDouble(m.args["a"] ?? "0"))
            n.childRects = [rect]
            _draw(child, rect: rect, env: cenv, ctx: ctx)
            return
        case "environment":
            var cenv = env
            if let set = m.keyPathSet { set(&cenv.envValues) }
            n.childRects = [rect]
            _draw(child, rect: rect, env: cenv, ctx: ctx)
            return
        case "containerBackground":
            stats.containerBackgrounds += 1
            // Fill the container's bounds behind the content (style colour or builder view)
            var cenv = env
            if let c = m.color {
                ctx.saveGState()
                ctx.setFillColor(c._cg)
                ctx.fill(rect)
                ctx.restoreGState()
                stats.backgrounds += 1
            } else if let b = m.builder {
                let bg = b()
                let br = CGRect(origin: rect.origin, size: rect.size)
                _draw(bg, rect: br, env: env, ctx: ctx)
                stats.backgrounds += 1
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: cenv, ctx: ctx)
            return
        case "contentMargins":
            let t = CGFloat(_swDouble(m.args["top"] ?? "0")), l = CGFloat(_swDouble(m.args["leading"] ?? "0"))
            let b = CGFloat(_swDouble(m.args["bottom"] ?? "0")), r = CGFloat(_swDouble(m.args["trailing"] ?? "0"))
            let cr = CGRect(x: rect.minX + l, y: rect.minY + t, width: max(0, rect.width - l - r), height: max(0, rect.height - t - b))
            n.childRects = [cr]
            _draw(child, rect: cr, env: env, ctx: ctx)
            return
        case "scenePadding":
            let (t, l, b, r) = _modInsets(m)
            let cr = CGRect(x: rect.minX + l, y: rect.minY + t, width: max(0, rect.width - l - r), height: max(0, rect.height - t - b))
            n.childRects = [cr]
            _draw(child, rect: cr, env: env, ctx: ctx)
            return
        case "colorScheme":
            var cenv = env
            if let sc = m.args["scheme"], let cs = ColorScheme(rawValue: sc) {
                cenv.envValues.colorScheme = cs
                cenv.envValues.preferredColorScheme = cs
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: cenv, ctx: ctx)
            return
        case "textScale":
            let sc = _textScaleFactor(m.args["scale"])
            stats.textScales.append(m.args["scale"] ?? "default")
            var cenv = env
            cenv.fontSize *= sc
            n.childRects = [rect]
            _draw(child, rect: rect, env: cenv, ctx: ctx)
            return
        case "strikethrough":
            if m.strikethroughOn || m.args["on"] == "1" {
                stats.strikethroughs += 1
                n.childRects = [rect]
                _draw(child, rect: rect, env: env, ctx: ctx)
                ctx.setStrokeColor((m.strikethroughColor ?? env.foreground)._cg)
                ctx.setLineWidth(1)
                let y = rect.minY + rect.height * 0.55
                ctx.stroke(CGRect(x: rect.minX, y: y, width: rect.width, height: 0.5))
                return
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "transformEffect":
            stats.transformOps += 1
            if let t = m.affineTransform {
                ctx.saveGState()
                ctx.concatenate(t)
                n.childRects = [rect]
                _draw(child, rect: rect, env: env, ctx: ctx)
                ctx.restoreGState()
            } else {
                n.childRects = [rect]
                _draw(child, rect: rect, env: env, ctx: ctx)
            }
            return
        case "projectionEffect":
            stats.transformOps += 1
            if let p = m.projection, p.isAffine {
                ctx.saveGState()
                ctx.concatenate(CGAffineTransform(a: p.m11, b: p.m12, c: p.m21, d: p.m22, tx: p.m31, ty: p.m32))
                n.childRects = [rect]
                _draw(child, rect: rect, env: env, ctx: ctx)
                ctx.restoreGState()
            } else {
                n.childRects = [rect]
                _draw(child, rect: rect, env: env, ctx: ctx)
            }
            return
        case "rotation3DEffect":
            stats.transformOps += 1
            // Flatten 3D rotation onto the dominant axis: interpolate a 2D affine
            let deg = CGFloat(m.rotation3DAngle) * .pi / 180
            let ax = rect.minX + rect.width * m.rotationAnchor.x
            let ay = rect.minY + rect.height * m.rotationAnchor.y
            ctx.saveGState()
            ctx.translateBy(x: ax, y: ay)
            if abs(m.rotation3DAxis.z) >= abs(m.rotation3DAxis.x) && abs(m.rotation3DAxis.z) >= abs(m.rotation3DAxis.y) {
                ctx.rotate(by: deg)
            } else {
                // Y/X axis rotation: horizontal/vertical squash via scale to represent foreshortening
                let c = max(0.05, abs(_swCos(deg)))
                if abs(m.rotation3DAxis.x) >= abs(m.rotation3DAxis.y) { ctx.scaleBy(x: 1, y: c) }
                else { ctx.scaleBy(x: c, y: 1) }
            }
            ctx.translateBy(x: -ax, y: -ay)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            ctx.restoreGState()
            return
        case "edgesIgnoringSafeArea":
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "visualEffect":
            stats.visualEffectCalls += 1
            if let closure = m.visualEffectClosure {
                // Expose the effect application point (headless): pass a marker value and size
                closure("visual", rect.size)
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "help":
            if !m.helpText.isEmpty { stats.helpTexts.append(m.helpText) }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "accessibilityElement":
            stats.accessibilityElements += 1
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "popoverCore":
            stats.popoverCoreCalls += 1
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            if let pres = n.isPresented, pres(), let b = m.popoverBuilder {
                stats.popovers += 1
                let p = b()
                let pr = CGRect(x: rect.midX - 80, y: rect.maxY + 4, width: 160, height: 80)
                ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
                ctx.fillRoundedRect(pr, cornerRadius: 8)
                _draw(p, rect: pr.insetBy(dx: 8, dy: 8), env: env, ctx: ctx)
            }
            return
        case "symbolEffect":
            stats.symbolEffects.append(m.args["effect"] ?? "effect")
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "symbolEffectsRemoved":
            if m.args["removed"] == "1" { stats.symbolEffects.append("removed") }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "containerShape":
            stats.containerShapes += 1
            var cenv = env
            n.childRects = [rect]
            _draw(child, rect: rect, env: cenv, ctx: ctx)
            return
        case "alignmentGuide":
            let dims = ViewDimensions(width: rect.width, height: rect.height)
            let v = m.alignmentGuideClosure?(dims) ?? (m.args["axis"] == "v" ? rect.height / 2 : rect.width / 2)
            let label = "\(m.args["axis"] ?? "h"):\(m.args["guide"] ?? "center")=\(v)"
            stats.alignmentGuides.append(label)
            n.props["alignmentGuide"] = label
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "tag":
            stats.tagValues.append(m.args["tag"] ?? "")
            n.props["tag"] = m.args["tag"] ?? ""
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "id":
            stats.elementIDs.append(m.args["id"] ?? "")
            n.props["id"] = m.args["id"] ?? ""
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "draggable":
            stats.dragPayloads.append(m.args["type"] ?? "payload")
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "dropDestination":
            stats.dropDestinations.append(m.args["type"] ?? "payload")
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "fullScreenCover":
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            if let pres = m.isPresented, pres(), let builder = m.fullScreenBuilder {
                stats.fullScreenCovers += 1
                let cover = builder()
                let before = stats.texts.count
                ctx.saveGState()
                ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
                ctx.fill(rect)
                ctx.restoreGState()
                _draw(cover, rect: rect, env: env, ctx: ctx)
                _ = before
            }
            return
        case "transformEnvironment":
            var cenv = env
            m.transformEnvClosure?(&cenv.envValues)
            stats.envTransforms.append("env")
            n.childRects = [rect]
            _draw(child, rect: rect, env: cenv, ctx: ctx)
            return
        case "transformPreference", "anchorPreference":
            stats.envTransforms.append(m.name)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "labelsHidden", "labelsVisibility":
            if m.args["hidden"] != "0" { stats.labelsHiddenCount += 1 }
            var cenv = env
            cenv.labelsHidden = (m.args["hidden"] != "0")
            n.childRects = [rect]
            _draw(child, rect: rect, env: cenv, ctx: ctx)
            return
        case "monospaced":
            if m.args["on"] != "0" { stats.monospacedCount += 1 }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "imageScale":
            stats.imageScales.append(m.args["scale"] ?? "")
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "unredacted":
            var cenv = env
            cenv.redacted = false
            cenv.privacySensitive = false
            n.childRects = [rect]
            _draw(child, rect: rect, env: cenv, ctx: ctx)
            return
        case "accent":
            stats.accentColors.append(m.args["hex"] ?? "nil")
            var cenv = env
            cenv.accent = m.color
            n.childRects = [rect]
            _draw(child, rect: rect, env: cenv, ctx: ctx)
            return
        case "containerValue", "layoutValue":
            n.props[m.name] = m.args["value"] ?? ""
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "scrollTransition":
            stats.scrollTransitions.append(m.args["axis"] ?? "auto")
            if let closure = m.scrollTransitionClosure {
                closure(.identity)
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "onChange":
            if !n.appeared || m.onChangeInitial {
                n.appeared = true
                stats.onChangeCalls += 1
                m.onChangeAction?()
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "onDisappear":
            stats.disappearCount += 1
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "matchedGeometryEffect":
            let mid = m.matchedID
            stats.matchedGeometries.append(mid)
            if m.matchedIsSource { stats.matchedSources.append(mid) }
            n.props["matchedID"] = mid
            n.props["matchedIsSource"] = m.matchedIsSource ? "1" : "0"
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "matchedTransitionSource":
            stats.matchedGeometries.append(m.args["id"] ?? "")
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "sensoryFeedback":
            stats.sensoryFeedbacks.append(m.args["feedback"] ?? "feedback")
            if let c = m.sensoryClosure {
                if !n.appeared { n.appeared = true; c() }
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "swipeActions":
            stats.swipeActionsCount += 1
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            if let sb = m.swipeBuilder {
                let sw = sb()
                let s = _measure(sw, proposed: CGSize(width: 60, height: rect.height), env: env)
                let sr = CGRect(x: m.args["edge"] == "0" ? rect.minX - s.width : rect.maxX, y: rect.minY, width: s.width, height: rect.height)
                _draw(sw, rect: sr, env: env, ctx: ctx)
            }
            return
        case "listRowBackground":
            stats.listRowBackgrounds += 1
            if let b = m.builder {
                let bg = b()
                _draw(bg, rect: rect, env: env, ctx: ctx)
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "listRowPlatterColor", "listRowSeparatorTint", "listSectionSeparatorTint":
            stats.listModifiers.append(m.name)
            if let c = m.color {
                ctx.saveGState(); ctx.setFillColor(c._cg); ctx.fill(rect); ctx.restoreGState()
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "listRowSpacing", "listRowSeparator", "listRowHoverEffect", "listRowHoverEffectDisabled",
             "listSectionSpacing", "listSectionSeparator", "listItemTint", "listRowInsets":
            stats.listModifiers.append(m.name + (m.args["spacing"] != nil ? ":\(m.args["spacing"]!)" : ""))
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "gridCellAnchor", "gridCellColumns", "gridCellUnsizedAxes", "gridColumnAlignment":
            stats.gridModifiers.append(m.name + (m.args["count"] != nil ? ":\(m.args["count"]!)" : (m.args["guide"] != nil ? ":\(m.args["guide"]!)" : "")))
            n.props[m.name] = m.args["count"] ?? m.args["guide"] ?? m.args["axes"] ?? m.args["x"] ?? ""
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "hoverEffect", "hoverEffectDisabled", "hoverEffectGroup":
            if m.name == "hoverEffect" && m.args["enabled"] != "0" { stats.hoverCalls += 1 }
            stats.eventModifiers.append(m.name)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "geometryGroup":
            stats.geometryGroups += 1
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "symbolVariant", "contentTransition":
            stats.effectModifiers.append(m.name + (m.args["variant"] != nil ? ":\(m.args["variant"]!)" : (m.args["transition"] != nil ? ":\(m.args["transition"]!)" : "")))
            if m.name == "contentTransition" { stats.contentTransitions.append(m.args["transition"] ?? "identity") }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "previewLayout", "previewDevice", "previewDisplayName", "previewContext":
            stats.previewModifiers.append(m.name + ":" + (m.args["layout"] ?? m.args["device"] ?? m.args["name"] ?? m.args["type"] ?? ""))
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "windowStyle", "windowToolbarStyle", "windowResizeBehavior", "windowMinimizeBehavior",
             "windowDismissBehavior", "windowToolbarFullScreenVisibility", "windowFullScreenBehavior",
             "allowsWindowActivationEvents", "presentedWindowStyle", "presentedWindowToolbarStyle":
            stats.windowModifiers2.append(m.name + ":" + (m.args["behavior"] ?? m.args["visibility"] ?? m.args["style"] ?? ""))
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "navigationBarHidden", "navigationBarBackButtonHidden", "navigationBarItems",
             "navigationSplitViewColumnWidth", "navigationTransition", "navigationDocument":
            stats.navigationModifiers.append(m.name + (m.args["hidden"] != nil ? ":\(m.args["hidden"]!)" : (m.args["width"] != nil ? ":\(m.args["width"]!)" : "")))
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "focusedValue", "focusedSceneValue", "focusedObject", "focusedSceneObject", "prefersDefaultFocus":
            stats.focusValues.append(m.name + ":" + (m.args["value"] ?? m.args["type"] ?? m.args["prefers"] ?? ""))
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "scrollContentBackground":
            stats.scrollContentBackgrounds += 1
            stats.scrollModifiers.append("scrollContentBackground:\(m.args["visible"] ?? "1")")
            var cenv = env
            cenv.hideListBackground = (m.args["visible"] == "0")
            n.childRects = [rect]
            _draw(child, rect: rect, env: cenv, ctx: ctx)
            return
        case "scrollIndicatorsFlash", "searchFocused", "searchDictationBehavior",
             "searchPresentationToolbarBehavior", "sectionActions", "tabViewSidebarBottomBar",
             "tabViewSidebarFooter", "tabViewSidebarHeader", "tabViewCustomization", "toolbarItemHidden",
             "toolbarTitleMenu", "toolbarBackgroundVisibility", "tableColumnHeaders", "menuIndicator",
             "menuOrder", "menuButtonStyle", "menuActionDismissBehavior", "menuBarExtraStyle",
             "fileDialogBrowserOptions", "fileDialogConfirmationLabel", "fileDialogCustomizationID",
             "fileDialogDefaultDirectory", "fileDialogImportsUnresolvedAliases", "fileDialogMessage",
             "fileDialogURLEnabled", "fileExporterFilenameLabel", "fileMover",
             "pointerStyle", "pointerVisibility", "geometryGroup", "backgroundStyle", "luminanceToAlpha",
             "materialActiveAppearance", "modifierKeyAlternate", "moveDisabled", "deleteDisabled",
             "replaceDisabled", "findDisabled", "findNavigator", "submitScope", "statusBar",
             "statusBarHidden", "speechAdjustedPitch", "speechAlwaysIncludesPunctuation",
             "speechAnnouncementsQueued", "speechSpellsOutCharacters", "headerProminence",
             "alternatingRowBackgrounds", "defaultAppStorage", "colorEffect", "colorMonochrome",
             "distortionEffect", "layerEffect", "shaderGraph", "textRenderer", "typesettingLanguage",
             "allowedDynamicRange", "flipsForRightToLeftLayoutDirection", "layoutDirectionBehavior",
             "handGestureShortcut", "springLoadingBehavior", "persistentSystemOverlays",
             "defersSystemGestures", "invalidatableContent", "interactionActivityTrackingTag",
             "typeSelectEquivalent", "horizontalRadioGroupLayout", "immersiveEnvironmentPicker",
             "supportedVolumeViewpoints", "onVolumeViewpointChange", "ornament", "paletteSelectionEffect",
             "digitalCrownAccessory", "digitalCrownRotation", "pageCommand", "onModifierKeysChanged",
             "copyable", "cuttable", "pasteDestination", "itemProvider", "exportableToServices",
             "exportsItemProviders", "importableFromServices", "importsItemProviders",
             "handlesExternalEvents", "openURL", "onOpenURL", "writingToolsBehavior", "textContentType",
             "textInputCompletion", "textInputSuggestions":
            stats.eventModifiers.append(m.name)
            if m.name == "onOpenURL" || m.name == "openURL" { stats.eventModifiers.append(m.name + ":open") }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "onGeometryChange":
            stats.geometryChanges.append(m.args["type"] ?? "change")
            if !n.appeared {
                n.appeared = true
                m.geometryChangeClosure?(rect.size)
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "onScrollGeometryChange", "onScrollPhaseChange", "onScrollTargetVisibilityChange",
             "onScrollVisibilityChange":
            stats.scrollModifiers.append(m.name + (m.args["type"] != nil ? ":\(m.args["type"]!)" : (m.args["threshold"] != nil ? ":\(m.args["threshold"]!)" : "")))
            if m.name == "onScrollGeometryChange" { m.scrollGeometryClosure?(rect.size) }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "onContinuousHover":
            stats.hoverCalls += 1
            if !n.appeared { n.appeared = true; m.hoverClosure?(true); m.hoverClosure?(false) }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "onDeleteCommand", "onExitCommand", "onMoveCommand", "onPlayPauseCommand", "onCommand",
             "onCopyCommand", "onCutCommand", "onPasteCommand", "onKeyPress", "onLongTouchGesture",
             "onPencilDoubleTap", "onPencilSqueeze", "onContinueUserActivity", "userActivity", "onReceive":
            stats.eventModifiers.append(m.name)
            if let c = m.commandAction {
                if !n.appeared { n.appeared = true; stats.commandCalls += 1; c() }
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "environmentObject":
            stats.envObjects.append(m.args["type"] ?? "object")
            var cenv = env
            if let o = m.envObject { cenv.environmentObjects[ObjectIdentifier(type(of: o))] = o; _dwEnvObjects[ObjectIdentifier(type(of: o))] = o }
            n.childRects = [rect]
            _draw(child, rect: rect, env: cenv, ctx: ctx)
            return
        case "gesture", "highPriorityGesture", "simultaneousGesture":
            stats.gestureModifiers.append(m.name + (m.args["name"] != nil ? ":\(m.args["name"]!)" : ""))
            if m.args["enabled"] == "0" {
                n.childRects = [rect]
                _draw(child, rect: rect, env: env, ctx: ctx)
                return
            }
            if let g = m.gestureNode { _ = g }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "transaction":
            var t = Transaction()
            m.transactionClosure?(&t)
            stats.transactions.append("txn")
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "accessibilityActions":
            stats.a11yActionCount += 1
            stats.accessibilityActions.append(m.args["category"] ?? "actions")
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            if let b = m.builder { _draw(b(), rect: rect, env: env, ctx: ctx) }
            return
        case "accessibilityAddTraits", "accessibilityChartDescriptor", "accessibilityChildren",
             "accessibilityFocused", "accessibilityIgnoresInvertColors", "accessibilityLabeledPair",
             "accessibilityLinkedGroup", "accessibilityQuickAction", "accessibilityRepresentation",
             "accessibilityRotor", "accessibilityRotorEntry", "accessibilityShowsLargeContentViewer":
            stats.accessibilityTraits.append(m.name + (m.args["traits"] != nil ? ":\(m.args["traits"]!)" : (m.args["value"] != nil ? ":\(m.args["value"]!)" : (m.args["active"] != nil ? ":\(m.args["active"]!)" : ""))))
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            if let b = m.builder { _draw(b(), rect: rect, env: env, ctx: ctx) }
            return
        case "actionSheet":
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            if let pres = m.isPresented, pres() {
                let title = m.actionSheetTitle.isEmpty ? (m.args["title"] ?? "ActionSheet") : m.actionSheetTitle
                stats.actionSheets.append(title)
                stats.alerts.append(title)
                let ar = CGRect(x: rect.midX - 120, y: rect.midY - 60, width: 240, height: 120)
                ctx.saveGState()
                ctx.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: 0.25))
                ctx.fill(rect)
                ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
                ctx.fillRoundedRect(ar, cornerRadius: 10)
                ctx.restoreGState()
                ctx.drawText(title, at: CGPoint(x: ar.minX + 12, y: ar.minY + 10), fontSize: 14, color: CGColor(red: 0, green: 0, blue: 0, alpha: 1))
            }
            return
        case "dismissalConfirmationDialog":
            stats.presentationModifiers.append("dismissalConfirmationDialog")
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "overlayPreferenceValue", "backgroundPreferenceValue":
            let key = m.prefKey ?? m.args["key"] ?? ""
            let v = n.resolvedPrefs[key] ?? m.prefDefault ?? 0
            stats.prefValuesRendered.append(m.name + ":\(key)=\(v)")
            n.childRects = [rect]
            if m.name == "backgroundPreferenceValue" { _draw(child, rect: rect, env: env, ctx: ctx) }
            if let tr = m.prefTransform {
                var acc: Any = v
                tr(&acc, v)
                if let nv = acc as? _VNode { _draw(nv, rect: rect, env: env, ctx: ctx) }
            }
            if m.name == "overlayPreferenceValue" { _draw(child, rect: rect, env: env, ctx: ctx) }
            return
        case "transformAnchorPreference":
            stats.prefValuesRendered.append("transformAnchorPreference:\(m.args["key"] ?? "")")
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "foregroundStyle":
            var cenv = env
            if let c = m.color { cenv.foreground = c; stats.foregroundStyles.append(c.hexString) }
            else { stats.foregroundStyles.append("style") }
            n.childRects = [rect]
            _draw(child, rect: rect, env: cenv, ctx: ctx)
            return
        case "navTitle":
            let title = m.args["title"] ?? ""
            stats.navTitles.append(title)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "rowSeparator":
            let vis = m.args["visible"] ?? "1"
            stats.rowSeparators.append(vis)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            if vis == "1" {
                ctx.saveGState()
                ctx.setFillColor(CGColor(red: 0.85, green: 0.85, blue: 0.85, alpha: 1))
                ctx.fill(CGRect(x: rect.minX, y: rect.maxY - 1, width: rect.width, height: 1))
                ctx.restoreGState()
            }
            return
        case "rowInsets":
            let t = CGFloat(_swDouble(m.args["insets"] ?? "0"))
            let cr = CGRect(x: rect.minX, y: rect.minY + t, width: rect.width, height: max(0, rect.height - t))
            stats.listModifiers.append("rowInsets:\(t)")
            n.childRects = [cr]
            _draw(child, rect: cr, env: env, ctx: ctx)
            return
        case "equatable", "inset":
            stats.effectModifiers.append(m.name)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "defaultAdaptableTabBarPlacement", "defaultHoverEffect", "defaultWheelPickerItemHeight",
             "dialogIcon", "dialogSeverity", "dialogSuppressionToggle", "disableAutocorrection",
             "indexViewStyle", "previewInterfaceOrientation", "renameAction", "textSelectionAffinity",
             "touchBar", "touchBarCustomizationLabel", "touchBarItemPresence", "touchBarItemPrincipal":
            stats.eventModifiers.append(m.name + (m.args["placement"] != nil ? ":\(m.args["placement"]!)" : (m.args["severity"] != nil ? ":\(m.args["severity"]!)" : (m.args["orientation"] != nil ? ":\(m.args["orientation"]!)" : (m.args["affinity"] != nil ? ":\(m.args["affinity"]!)" : (m.args["disable"] != nil ? ":\(m.args["disable"]!)" : ""))))))
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            if let b = m.builder { _draw(b(), rect: rect, env: env, ctx: ctx) }
            return
        case "background.color":
            let col = m.color?._cg ?? CGColor(red: 0, green: 0, blue: 0, alpha: 1)
            ctx.saveGState()
            ctx.setFillColor(col)
            if m.args["shape"] != nil {
                ctx.fillRoundedRect(rect, cornerRadius: 8)
            } else {
                ctx.fill(rect)
            }
            ctx.restoreGState()
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "aspectRatio":
            let aspect: CGFloat? = m.args["r"] == "nil" ? nil : CGFloat(_swDouble(m.args["r"] ?? "nil"))
            let modeFill = m.args["mode"] == "fill"
            let b: CGFloat
            if let a = aspect { b = a }
            else {
                let nat = _measure(child, proposed: CGSize(width: -1, height: -1), env: env)
                b = nat.width / max(1, nat.height)
            }
            var size: CGSize
            if modeFill {
                let bw = rect.height * b
                size = bw >= rect.width ? CGSize(width: bw, height: rect.height) : CGSize(width: rect.width, height: rect.width / b)
            } else {
                let bw = rect.height * b
                size = bw <= rect.width ? CGSize(width: bw, height: rect.height) : CGSize(width: rect.width, height: rect.width / b)
            }
            let cr = CGRect(origin: _alignOrigin(Alignment.center, child: size, in: rect), size: size)
            n.childRects = [cr]
            if modeFill {
                ctx.saveGState()
                ctx.clip(to: rect)
                _draw(child, rect: cr, env: env, ctx: ctx)
                ctx.restoreGState()
            } else {
                _draw(child, rect: cr, env: env, ctx: ctx)
            }
            return
        case "scaledToFit", "scaledToFill":
            let nat = _measure(child, proposed: CGSize(width: -1, height: -1), env: env)
            var size = rect.size
            if nat.width > 0 && nat.height > 0 {
                let sx = rect.width / nat.width, sy = rect.height / nat.height
                let sc = m.name == "scaledToFit" ? min(sx, sy) : max(sx, sy)
                size = CGSize(width: nat.width * sc, height: nat.height * sc)
            }
            let cr = CGRect(origin: _alignOrigin(Alignment.center, child: size, in: rect), size: size)
            n.childRects = [cr]
            if m.name == "scaledToFill" {
                ctx.saveGState()
                ctx.clip(to: rect)
                _draw(child, rect: cr, env: env, ctx: ctx)
                ctx.restoreGState()
            } else {
                _draw(child, rect: cr, env: env, ctx: ctx)
            }
            return
        case "background.view":
            let bgNode = m.builder?() ?? _VNode(kind: "Empty")
            let br = CGRect(origin: rect.origin, size: rect.size)
            n.childRects = [rect]
            // A flexible background (Color/Gradient/Shape) fills the modified
            // view's bounds; other backgrounds are laid out at their measured size.
            let bgSize = _measure(bgNode, proposed: rect.size, env: env)
            let bgFlexible = _isWidthFlexible(bgNode) || _isHeightFlexible(bgNode)
            let bgAlign = _dwParseAlign(m.args["align"])
            let bgRect = bgFlexible ? br : CGRect(origin: _alignOrigin(bgAlign, child: bgSize, in: br), size: bgSize)
            _draw(bgNode, rect: bgRect, env: env, ctx: ctx)
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "overlay.view":
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            let ov = m.builder?() ?? _VNode(kind: "Empty")
            // Overlay content is proposed the base view's size: a flexible child
            // (Color/Rectangle) fills it, a fixed one (frame) keeps its size.
            let os = _measure(ov, proposed: rect.size, env: env)
            let align = _dwParseAlign(m.args["align"])
            let cr = CGRect(origin: _alignOrigin(align, child: os, in: rect), size: os)
            _draw(ov, rect: cr, env: env, ctx: ctx)
            return
        case "cornerRadius":
            let r = CGFloat(_swDouble(m.args["r"] ?? "0"))
            ctx.saveGState()
            ctx.addRoundedRect(in: rect, cornerWidth: r, cornerHeight: r)
            ctx.clipPath()
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            ctx.restoreGState()
            return
        case "border":
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            let w = CGFloat(_swDouble(m.args["w"] ?? "1", 1))
            ctx.setStrokeColor((m.color ?? Color.black)._cg)
            ctx.setLineWidth(w)
            ctx.stroke(rect)
            return
        case "clip", "clipped":
            ctx.saveGState()
            if let rr = m.clipShape as? RoundedRectangle {
                // SwiftUI's default RoundedRectangle style is .continuous
                // (squircle): use the shape path, not circular CGPath corners.
                let path = rr.path(in: CGRect(origin: .zero, size: rect.size))
                let t = CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: rect.minX, ty: rect.minY)
                let p = path.applying(t)
                ctx.beginPath()
                for e in p.elements {
                    switch e {
                    case .move(to: let pt): ctx.move(to: pt)
                    case .line(to: let pt): ctx.addLine(to: pt)
                    case .quadCurve(to: let pt, control: let c): ctx.addQuadCurve(to: pt, control: c)
                    case .curve(to: let pt, control1: let c1, control2: let c2): ctx.addCurve(to: pt, controlPoint1: c1, controlPoint2: c2)
                    case .closeSubpath: ctx.closePath()
                    }
                }
                ctx.clipPath()
            } else if let shape = m.clipShape as? any Shape, !(shape is Rectangle) {
                let path = shape.path(in: CGRect(origin: .zero, size: rect.size))
                let t = CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: rect.minX, ty: rect.minY)
                let p = path.applying(t)
                ctx.beginPath()
                for e in p.elements {
                    switch e {
                    case .move(to: let pt): ctx.move(to: pt)
                    case .line(to: let pt): ctx.addLine(to: pt)
                    case .quadCurve(to: let pt, control: let c): ctx.addQuadCurve(to: pt, control: c)
                    case .curve(to: let pt, control1: let c1, control2: let c2): ctx.addCurve(to: pt, controlPoint1: c1, controlPoint2: c2)
                    case .closeSubpath: ctx.closePath()
                    }
                }
                ctx.clipPath()
            } else {
                ctx.clip(to: rect)
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            ctx.restoreGState()
            return
        case "shadow":
            stats.shadowCount += 1
            let rad = CGFloat(_swDouble(m.args["radius"] ?? "2", 2))
            let sx = CGFloat(_swDouble(m.args["x"] ?? "0")), sy = CGFloat(_swDouble(m.args["y"] ?? "0"))
            let col = m.color ?? Color(red: 0, green: 0, blue: 0, opacity: 0.33)
            // Soft drop shadow: translucent rounded rects fading outward.
            var i = 0
            while i < 3 {
                let grow = rad * CGFloat(i + 1) * 0.6
                ctx.saveGState()
                ctx.setAlpha(0.12)
                ctx.setFillColor(col._cg)
                ctx.fillRoundedRect(rect.offsetBy(dx: sx, dy: sy).insetBy(dx: -grow, dy: -grow), cornerRadius: 6 + grow)
                ctx.restoreGState()
                i += 1
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "hidden":
            stats.hiddenCount += 1
            return
        case "offset":
            let dx = CGFloat(_swDouble(m.args["x"] ?? "0")), dy = CGFloat(_swDouble(m.args["y"] ?? "0"))
            let cr = rect.offsetBy(dx: dx, dy: dy)
            n.childRects = [cr]
            _draw(child, rect: cr, env: env, ctx: ctx)
            return
        case "position":
            let px = CGFloat(_swDouble(m.args["x"] ?? "0")), py = CGFloat(_swDouble(m.args["y"] ?? "0"))
            let cs = _measure(child, proposed: CGSize(width: -1, height: -1), env: env)
            let cr = CGRect(x: px - cs.width / 2, y: py - cs.height / 2, width: cs.width, height: cs.height)
            n.childRects = [cr]
            _draw(child, rect: cr, env: env, ctx: ctx)
            return
        case "fill", "stroke":
            var senv = env
            if m.name == "stroke" {
                senv.shapeStyle = "stroke"
                senv.lineWidth = CGFloat(_swDouble(m.args["lineWidth"] ?? "1", 1))
                if let c = m.color { senv.foreground = c }
            } else if let c = m.color {
                senv.foreground = c
                senv.shapeStyle = "fill"
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: senv, ctx: ctx)
            return
        case "onTap":
            stats.tapCount += 1
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "onAppear":
            if !n.appeared {
                n.appeared = true
                m.action?()
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "animation":
            if let a = m.anim { stats.animations.append(a.label) }
            else if let lbl = m.args["label"], lbl != "none" { stats.animations.append(lbl) }
            // P2.2 (P0-1): deterministic animation frame — at the global
            // progress t (default 0.5, DW_SW_ANIM_T override) the animated
            // view is drawn with the eased alpha/scale/offset for its kind.
            // Only non-degenerate frames are transformed so prebuilt probes
            // that measure the final layout keep their golden output.
            if rect.width > 0 && rect.height > 0 {
                let anim: Animation = m.anim ?? Animation(.easeInOut, duration: 0.25)
                let t = _dwAnimationProgress
                stats.animationProgress = t
                let v = _dwAnimValue(anim, at: t)
                let alpha = 0.25 + 0.75 * v
                let scale = 0.8 + 0.2 * v
                stats.animationFrames.append("\(anim.label)@t=\(t) alpha=\(alpha) scale=\(scale)")
                ctx.saveGState()
                let cx = rect.midX, cy = rect.midY
                ctx.translateBy(x: cx, y: cy)
                ctx.scaleBy(x: CGFloat(scale), y: CGFloat(scale))
                ctx.translateBy(x: -cx, y: -cy)
                ctx.setAlpha(ctx.alpha * CGFloat(alpha))
                n.childRects = [rect]
                _draw(child, rect: rect, env: env, ctx: ctx)
                ctx.restoreGState()
                return
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "transition":
            let tname = m.args["name"] ?? "default"
            stats.transitions.append(tname)
            // P2.2 (P0-1): record the full descriptor and the transition
            // geometry at the current progress; on a non-degenerate frame the
            // view is drawn transformed like an insertion at progress p.
            let tdesc = tname
            let p = 1.0 - _dwAnimationProgress
            stats.transitionProgress = p
            let g = _dwTransitionGeometry(tdesc, progress: p)
            stats.transitionDetails.append("\(tname) => \(tdesc)@p=\(p) alpha=\(g.alpha) dx=\(g.dx) dy=\(g.dy) scale=\(g.scale)")
            if rect.width > 0 && rect.height > 0 && (g.alpha != 1 || g.dx != 0 || g.dy != 0 || g.scale != 1) {
                ctx.saveGState()
                let cx = rect.midX, cy = rect.midY
                ctx.translateBy(x: cx + CGFloat(g.dx) * rect.width, y: cy + CGFloat(g.dy) * rect.height)
                ctx.scaleBy(x: CGFloat(g.scale), y: CGFloat(g.scale))
                ctx.translateBy(x: -cx, y: -cy)
                ctx.setAlpha(ctx.alpha * CGFloat(g.alpha))
                n.childRects = [rect]
                _draw(child, rect: rect, env: env, ctx: ctx)
                ctx.restoreGState()
                return
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "preference":
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "onPreferenceChange":
            if let key = m.prefKey {
                let v = n.resolvedPrefs[key] ?? m.prefDefault ?? 0
                stats.preferences.append(key)
                m.prefAction?(v)
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        case "navigationDestination":
            var cenv = env
            for (k, b) in n.navDestinations { cenv.navDestinations[k] = b }
            if let t = m.args["type"], let b = n.navDestinations[t] { cenv.navDestinations[t] = b }
            n.childRects = [rect]
            _draw(child, rect: rect, env: cenv, ctx: ctx)
            return
        case "sheet":
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            if let pres = n.isPresented, pres(), let builder = n.sheetBuilder {
                let sheet = builder()
                stats.sheets.append(_labelText(sheet))
                if !placeholderMode {
                    let sr = CGRect(x: rect.midX - 150, y: rect.midY - 100, width: 300, height: 200)
                    ctx.saveGState()
                    ctx.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: 0.3))
                    ctx.fill(rect)
                    ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
                    ctx.fillRoundedRect(sr, cornerRadius: 12)
                    ctx.restoreGState()
                    _draw(sheet, rect: sr.insetBy(dx: 16, dy: 16), env: env, ctx: ctx)
                }
            }
            return
        case "alert":
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            if let pres = n.isPresented, pres() {
                let title = n.props["alertTitle"] ?? m.args["title"] ?? "Alert"
                stats.alerts.append(title)
                let ar = CGRect(x: rect.midX - 120, y: rect.midY - 70, width: 240, height: 140)
                ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
                ctx.fillRoundedRect(ar, cornerRadius: 10)
                ctx.drawText(title, at: CGPoint(x: ar.minX + 16, y: ar.minY + 16), fontSize: 15, color: CGColor(red: 0, green: 0, blue: 0, alpha: 1))
                for (i, b) in n.alertButtons.enumerated() {
                    let br = CGRect(x: ar.maxX - 80, y: ar.maxY - 36 - CGFloat(i) * 30, width: 64, height: 24)
                    ctx.setFillColor(CGColor(red: 0, green: 0.478, blue: 1, alpha: 1))
                    ctx.fillRoundedRect(br, cornerRadius: 5)
                    ctx.drawText(b, at: CGPoint(x: br.minX + 10, y: br.minY + 4), fontSize: 12, color: CGColor(red: 1, green: 1, blue: 1, alpha: 1))
                }
            }
            return
        default:
            if _drawP19Modifier(n, m: m, child: child, rect: rect, env: env, ctx: ctx) { return }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
        }
    }


    // ---- P19 modifier drawing ----
    // ---- P27.3z+19: offscreen rasterization for filters / blur / drawingGroup ----
    private func _drawRasterized(_ n: _VNode, _ child: _VNode, rect: CGRect, env: _Env, ctx: CGContext, kind: String, amount: Double, color: Color? = nil) {
        let w = max(1, ctx.width), h = max(1, ctx.height)
        let tmp = CGContext(width: w, height: h)
        _draw(child, rect: rect, env: env, ctx: tmp)
        n.childRects = [rect]
        var px = tmp._rasterBuffer()
        if kind != "none" {
            stats.offscreenFilters += 1
            if kind == "blur" {
                px = _filterBlur(px, width: w, height: h, radius: max(0, Int(amount.rounded(.toNearestOrAwayFromZero))))
            } else if kind == "grayscale" {
                px = _filterChannel(px) { r, g, b in
                    let lum = 0.299 * r + 0.587 * g + 0.114 * b
                    return (r + (lum - r) * amount, g + (lum - g) * amount, b + (lum - b) * amount)
                }
            } else if kind == "saturation" {
                px = _filterChannel(px) { r, g, b in
                    let lum = 0.299 * r + 0.587 * g + 0.114 * b
                    return (lum + (r - lum) * amount, lum + (g - lum) * amount, lum + (b - lum) * amount)
                }
            } else if kind == "brightness" {
                let d = amount * 255.0
                px = _filterChannel(px) { r, g, b in (r + d, g + d, b + d) }
            } else if kind == "contrast" {
                px = _filterChannel(px) { r, g, b in ((r - 127.5) * amount + 127.5, (g - 127.5) * amount + 127.5, (b - 127.5) * amount + 127.5) }
            } else if kind == "colorInvert" {
                px = _filterChannel(px) { r, g, b in (255 - r, 255 - g, 255 - b) }
            } else if kind == "colorMultiply" {
                let cr = (color?.r ?? 1) * 255.0, cg = (color?.g ?? 1) * 255.0, cb = (color?.b ?? 1) * 255.0
                px = _filterChannel(px) { r, g, b in (r * cr / 255.0, g * cg / 255.0, b * cb / 255.0) }
            } else if kind == "hueRotation" {
                let a = CGFloat(amount) * .pi / 180
                let cs = Double(_swCos(a)), sn = Double(_swSin(a))
                let m00 = 0.213 + cs * 0.787 - sn * 0.213
                let m01 = 0.715 - cs * 0.715 - sn * 0.715
                let m02 = 0.072 - cs * 0.072 + sn * 0.928
                let m10 = 0.213 - cs * 0.213 + sn * 0.143
                let m11 = 0.715 + cs * 0.285 + sn * 0.140
                let m12 = 0.072 - cs * 0.072 - sn * 0.283
                let m20 = 0.213 - cs * 0.213 - sn * 0.787
                let m21 = 0.715 - cs * 0.715 + sn * 0.715
                let m22 = 0.072 + cs * 0.928 + sn * 0.072
                px = _filterChannel(px) { r, g, b in (r * m00 + g * m01 + b * m02, r * m10 + g * m11 + b * m12, r * m20 + g * m21 + b * m22) }
            }
        }
        ctx.drawPixels(px, width: w, height: h, in: CGRect(x: 0, y: 0, width: CGFloat(w), height: CGFloat(h)))
    }

    private func _filterChannel(_ px: [UInt8], _ f: (Double, Double, Double) -> (Double, Double, Double)) -> [UInt8] {
        var out = px
        var i = 0
        let n = px.count / 4
        func c(_ v: Double) -> UInt8 { return UInt8(max(0, min(255, v))) }
        while i < n {
            let r = Double(px[i * 4]), g = Double(px[i * 4 + 1]), b = Double(px[i * 4 + 2])
            let (nr, ng, nb) = f(r, g, b)
            out[i * 4] = c(nr); out[i * 4 + 1] = c(ng); out[i * 4 + 2] = c(nb)
            i += 1
        }
        return out
    }

    private func _filterBlur(_ px: [UInt8], width w: Int, height h: Int, radius r: Int) -> [UInt8] {
        if r <= 0 { return px }
        var cur = px
        var tmp = px
        // horizontal then vertical box blur (clamped edges), premultiplied alpha
        for pass in 0..<2 {
            let src = pass == 0 ? cur : tmp
            var dst = src
            let n = 2 * r + 1
            var y = 0
            while y < h {
                var x = 0
                while x < w {
                    var sr = 0.0, sg = 0.0, sb = 0.0, sa = 0.0
                    var k = -r
                    while k <= r {
                        let sx = pass == 0 ? max(0, min(w - 1, x + k)) : x
                        let sy = pass == 0 ? y : max(0, min(h - 1, y + k))
                        let o = (sy * w + sx) * 4
                        let a = Double(src[o + 3])
                        sr += Double(src[o]) * a; sg += Double(src[o + 1]) * a; sb += Double(src[o + 2]) * a; sa += a
                        k += 1
                    }
                    let o = (y * w + x) * 4
                    if sa > 0 {
                        dst[o] = UInt8(max(0, min(255, sr / sa)))
                        dst[o + 1] = UInt8(max(0, min(255, sg / sa)))
                        dst[o + 2] = UInt8(max(0, min(255, sb / sa)))
                    }
                    dst[o + 3] = UInt8(max(0, min(255, sa / Double(n))))
                    x += 1
                }
                y += 1
            }
            if pass == 0 { tmp = dst } else { cur = dst }
        }
        return cur
    }

    func _drawP19Modifier(_ n: _VNode, m: _Mod, child: _VNode, rect: CGRect, env: _Env, ctx: CGContext) -> Bool {
        switch m.name {
        case "scaleEffect":
            let sx = m.scaleX, sy = m.scaleY
            let ax = rect.minX + rect.width * m.scaleAnchor.x
            let ay = rect.minY + rect.height * m.scaleAnchor.y
            ctx.saveGState()
            ctx.translateBy(x: ax, y: ay)
            ctx.scaleBy(x: sx, y: sy)
            ctx.translateBy(x: -ax, y: -ay)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            ctx.restoreGState()
            return true
        case "rotationEffect":
            let a = CGFloat(m.rotationDegrees) * .pi / 180
            let ax = rect.midX + (m.rotationAnchor.x - 0.5) * rect.width
            let ay = rect.midY + (m.rotationAnchor.y - 0.5) * rect.height
            ctx.saveGState()
            ctx.translateBy(x: ax, y: ay)
            ctx.rotate(by: a)
            ctx.translateBy(x: -ax, y: -ay)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            ctx.restoreGState()
            return true
        case "blur":
            stats.blurRadii.append(Double(m.blurRadius))
            if m.blurRadius <= 0 {
                n.childRects = [rect]
                _draw(child, rect: rect, env: env, ctx: ctx)
                return true
            }
            _drawRasterized(n, child, rect: rect, env: env, ctx: ctx, kind: "blur", amount: Double(m.blurRadius))
            return true
        case "grayscale", "saturation", "brightness", "contrast", "hueRotation", "colorInvert", "colorMultiply":
            stats.effectModifiers.append(m.name)
            var amt = _swDouble(m.args["amount"] ?? "1", 1)
            if m.name == "saturation" || m.name == "brightness" || m.name == "contrast" { amt = _swDouble(m.args["amount"] ?? "1", 1) }
            if m.name == "hueRotation" { amt = m.rotationDegrees }
            _drawRasterized(n, child, rect: rect, env: env, ctx: ctx, kind: m.name, amount: amt, color: m.color)
            return true
        case "contentTransition":
            stats.contentTransitions.append(m.args["transition"] ?? "identity")
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "geometryGroup":
            stats.geometryGroups += 1
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "clipShape":
            if let sh = m.shapeValue as? any Shape {
                let path = sh.path(in: CGRect(origin: .zero, size: rect.size))
                let t = CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: rect.minX, ty: rect.minY)
                let p = path.applying(t)
                ctx.saveGState()
                ctx.beginPath()
                for e in p.elements {
                    switch e {
                    case .move(to: let pt): ctx.move(to: pt)
                    case .line(to: let pt): ctx.addLine(to: pt)
                    case .quadCurve(to: let pt, control: let c): ctx.addQuadCurve(to: pt, control: c)
                    case .curve(to: let pt, control1: let c1, control2: let c2): ctx.addCurve(to: pt, controlPoint1: c1, controlPoint2: c2)
                    case .closeSubpath: ctx.closePath()
                    }
                }
                ctx.clipPath()
                n.childRects = [rect]
                _draw(child, rect: rect, env: env, ctx: ctx)
                ctx.restoreGState()
                return true
            }
            return false
        case "_statusBarHidden", "_statusBar":
            if m.name == "_statusBarHidden" || m.args["hidden"] != "0" { stats.statusBarHiddenCount += 1 }
            stats.privateModifiers.append(m.name)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "_safeAreaInsets":
            stats.safeAreaInsetModifiers.append(m.args["top"] ?? "0")
            stats.privateModifiers.append(m.name)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "_tightPadding":
            stats.tightPaddingCount += 1
            stats.privateModifiers.append(m.name)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "_automaticPadding":
            stats.automaticPaddingCount += 1
            stats.privateModifiers.append(m.name)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "_ignoresAutomaticPadding":
            stats.automaticPaddingIgnored += 1
            stats.privateModifiers.append(m.name)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "_listLinkedGroup":
            stats.listLinkedGroups.append(m.args["linked"] ?? "0")
            stats.privateModifiers.append(m.name)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "_colorMatrix":
            stats.colorMatrixModifiers += 1
            stats.privateModifiers.append(m.name)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "_backdropEffect":
            stats.backdropEffects += 1
            stats.privateModifiers.append(m.name)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "_lineHeightMultiple":
            stats.lineHeightMultiples.append(m.args["multiple"] ?? "1")
            stats.privateModifiers.append(m.name)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "_trait":
            stats.traitModifiers += 1
            stats.privateModifiers.append(m.name)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "_addingBackgroundGroup":
            stats.addingBackgroundGroups += 1
            stats.privateModifiers.append(m.name)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "_addingBackgroundLayer":
            stats.addingBackgroundLayers += 1
            stats.privateModifiers.append(m.name)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "_defaultContext":
            stats.defaultContextCount += 1
            stats.privateModifiers.append(m.name)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "_detached":
            stats.detachedCount += 1
            stats.privateModifiers.append(m.name)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "_texturedSegmentedControlStyle":
            stats.texturedSegmentedStyles += 1
            stats.privateModifiers.append(m.name)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "_untagged":
            stats.untaggedCount += 1
            stats.privateModifiers.append(m.name)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "menu":
            if let mb = m.menuBuilder {
                let mn = mb()
                n.childRects = [rect]
                _draw(child, rect: rect, env: env, ctx: ctx)
                stats.texts.append("[menu:\(_labelText(mn))]")
                return true
            }
            return false
        case "contentShape":
            stats.contentShapes += 1
            if m.args["eoFill"] == "1" { stats.eoFillShapes += 1 }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "overlay", "overlay.shape":
            // Overlay a Style over a Shape (or over the view's bounds).
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            if m.args["styleColor"] != nil, let col = m.color {
                ctx.setFillColor(col._cg)
                if let sh = m.shapeValue as? any Shape {
                    let path = sh.path(in: CGRect(origin: .zero, size: rect.size))
                    let t = CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: rect.minX, ty: rect.minY)
                    let p = path.applying(t)
                    ctx.beginPath()
                    for e in p.elements {
                        switch e {
                        case .move(to: let pt): ctx.move(to: pt)
                        case .line(to: let pt): ctx.addLine(to: pt)
                        case .quadCurve(to: let pt, control: let cc): ctx.addQuadCurve(to: pt, control: cc)
                        case .curve(to: let pt, control1: let c1, control2: let c2): ctx.addCurve(to: pt, controlPoint1: c1, controlPoint2: c2)
                        case .closeSubpath: ctx.closePath()
                        }
                    }
                    ctx.fillPath()
                } else {
                    ctx.fill(rect)
                }
                stats.overlays += 1
            } else if m.shapeStyleValue != nil {
                // Non-Color ShapeStyle (hierarchical/tint/material): draw a
                // placeholder fill in the current foreground colour.
                ctx.setFillColor(env.foreground._cg)
                ctx.fill(rect)
                stats.overlays += 1
            } else if let st = m.shapeStyleValue {
                if let c = st as? Color {
                    ctx.setFillColor(c._cg)
                    if let sh = m.shapeValue as? any Shape {
                        let path = sh.path(in: CGRect(origin: .zero, size: rect.size))
                        let t = CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: rect.minX, ty: rect.minY)
                        let p = path.applying(t)
                        ctx.beginPath()
                        for e in p.elements {
                            switch e {
                            case .move(to: let pt): ctx.move(to: pt)
                            case .line(to: let pt): ctx.addLine(to: pt)
                            case .quadCurve(to: let pt, control: let cc): ctx.addQuadCurve(to: pt, control: cc)
                            case .curve(to: let pt, control1: let c1, control2: let c2): ctx.addCurve(to: pt, controlPoint1: c1, controlPoint2: c2)
                            case .closeSubpath: ctx.closePath()
                            }
                        }
                        ctx.fillPath()
                    } else {
                        ctx.fill(rect)
                    }
                    stats.overlays += 1
                }
            }
            return true
        case "background":
            // Background ShapeStyle::Shape -> fill behind the child.
            if let c = m.shapeStyleValue as? Color {
                if let sh = m.shapeValue as? any Shape {
                    let path = sh.path(in: CGRect(origin: .zero, size: rect.size))
                    let t = CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: rect.minX, ty: rect.minY)
                    let p = path.applying(t)
                    ctx.beginPath()
                    for e in p.elements {
                        switch e {
                        case .move(to: let pt): ctx.move(to: pt)
                        case .line(to: let pt): ctx.addLine(to: pt)
                        case .quadCurve(to: let pt, control: let cc): ctx.addQuadCurve(to: pt, control: cc)
                        case .curve(to: let pt, control1: let c1, control2: let c2): ctx.addCurve(to: pt, controlPoint1: c1, controlPoint2: c2)
                        case .closeSubpath: ctx.closePath()
                        }
                    }
                    ctx.setFillColor(c._cg)
                    ctx.fillPath()
                } else {
                    ctx.setFillColor(c._cg)
                    ctx.fill(rect)
                }
                n.childRects = [rect]
                _draw(child, rect: rect, env: env, ctx: ctx)
                stats.backgrounds += 1
                return true
            }
            return false
        case "phaseAnimator":
            stats.phaseAnimatorCalls += 1
            if let pc = m.phaseContent {
                // Evaluate all phases in sequence (recording each), draw the
                // phase selected by the global probe index (default: linear
                // 0 -> 1 -> ... -> n-1 -> 0 cycle based on _dwPhaseIndex).
                var nodes: [_VNode] = []
                for i in 0..<max(1, m.phaseCount) {
                    let node = pc(child, i)
                    nodes.append(node)
                    stats.phaseAnimatorPhases.append(i)
                    let txt = _renderStatsTexts(node)
                    if !txt.isEmpty { stats.phaseAnimatorTexts.append(txt) }
                }
                let idx = _dwPhaseIndex % max(1, nodes.count)
                n.childRects = [rect]
                _draw(nodes[max(0, min(idx, nodes.count - 1))], rect: rect, env: env, ctx: ctx)
                return true
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "keyframeAnimator":
            stats.keyframeAnimatorCalls += 1
            stats.keyframeValues.append(m.keyframeValue)
            if let ke = m.keyframeEval {
                let dur = m.keyframeDuration
                // Sample the resolved keyframes at 0, mid and end for the
                // stats trail, then draw the value at the probe time.
                var samples: [String] = []
                for f in [0.0, 0.5, 1.0] { samples.append(_dwEvalText(ke(dur * f))) }
                stats.keyframeEvaluated.append(samples.joined(separator: ","))
                let t = max(0, min(1, _dwKeyframeTime)) * dur
                n.childRects = [rect]
                _draw(ke(t), rect: rect, env: env, ctx: ctx)
                return true
            }
            if let kc = m.keyframeContent {
                let kf = kc(child)
                n.childRects = [rect]
                _draw(kf, rect: rect, env: env, ctx: ctx)
                return true
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "zIndex":
            stats.zIndices.append(m.zIndexValue)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "accessibilityLabel":
            stats.accessibilityLabels.append(m.args["label"] ?? "")
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "accessibilityHint":
            stats.accessibilityHints.append(m.args["hint"] ?? "")
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "accessibilityValue":
            stats.accessibilityValues.append(m.args["value"] ?? "")
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "accessibilityIdentifier":
            stats.accessibilityIdentifiers.append(m.args["id"] ?? "")
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "accessibilityTraits":
            stats.accessibilityTraits.append(m.args["traits"] ?? "")
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "accessibilityHeading":
            stats.accessibilityHeadings.append(m.args["level"] ?? "")
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "accessibilitySortPriority":
            stats.accessibilitySortPriorities.append(_swDouble(m.args["priority"] ?? "0", 0))
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "accessibilityInputLabels":
            stats.accessibilityInputLabels.append(m.args["labels"] ?? "")
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "accessibilityAction", "accessibilityScrollAction", "accessibilityZoomAction", "accessibilityCustomContent", "accessibilityTextContentType", "accessibilityDirectTouch", "accessibilityActivationPoint":
            stats.accessibilityActions.append(m.name)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "accessibilityHidden":
            if m.args["hidden"] == "1" {
                stats.accessibilityHiddenCount += 1
                return true
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "focusable", "focused", "defaultFocus", "focusEffectDisabled", "focusScope", "focusSection":
            stats.focusModifiers.append(m.name)
            var fenv = env
            if m.name == "focusable" {
                fenv.isFocusable = m.args["on"] != "0"
                stats.focusDetails.append("focusable=\(m.args["on"] ?? "1")")
            }
            if m.name == "focused" {
                let on = m.focusedOn ?? (m.args["f"] == "1")
                stats.focusDetails.append("focused=\(on)")
                if on {
                    ctx.saveGState()
                    ctx.setStrokeColor(CGColor(red: 0, green: 0.48, blue: 1, alpha: 1))
                    ctx.setLineWidth(3)
                    ctx.stroke(rect.insetBy(dx: 1.5, dy: 1.5))
                    ctx.restoreGState()
                }
            }
            if m.name == "focusEffectDisabled" {
                stats.focusDetails.append("focusEffectDisabled=\(m.args["disabled"] ?? "1")")
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: fenv, ctx: ctx)
            return true
        case "scrollTargetBehavior", "scrollTargetLayout", "scrollPosition", "scrollClipDisabled", "scrollIndicators", "defaultScrollAnchor", "scrollBounceBehavior", "scrollDismissesKeyboard", "scrollDisabled", "scrollInputBehavior":
            stats.scrollModifiers.append(m.name)
            if m.name == "scrollPosition" {
                var off = "0,0"
                if let sp = m.scrollPositionValue {
                    if let p = sp.point { off = "\(p.x),\(p.y)" } else if let e = sp.edge { off = "edge:\(e)" } else if sp.viewID != nil { off = "id" }
                } else if let id = m.args["id"], !id.isEmpty {
                    off = "id:\(id)"
                }
                stats.scrollOffsets.append(off)
            }
            if m.name == "scrollClipDisabled" && m.args["disabled"] == "1" {
                ctx.saveGState()
                ctx.clip(to: rect)
                n.childRects = [rect]
                _draw(child, rect: rect, env: env, ctx: ctx)
                ctx.restoreGState()
                return true
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "presentationDetents", "presentationDragIndicator", "presentationBackground", "presentationCornerRadius", "presentationBackgroundInteraction", "presentationContentInteraction", "presentationCompactAdaptation", "presentationSizing", "interactiveDismissDisabled", "presentationCaptured", "inspector", "inspectorColumnWidth":
            stats.presentationModifiers.append(m.name)
            if m.name == "presentationBackground" {
                if let c = m.shapeStyleValue as? Color {
                    let br = CGRect(x: rect.midX - rect.width * 0.44, y: rect.midY - rect.height * 0.44, width: rect.width * 0.88, height: rect.height * 0.88)
                    ctx.saveGState()
                    ctx.setFillColor(c._cg)
                    let cr = m.cornerRadiusValue ?? 12
                    if cr > 0 { ctx.fillRoundedRect(br, cornerRadius: cr) } else { ctx.fill(br) }
                    ctx.restoreGState()
                    stats.backgrounds += 1
                    stats.presentationBackgrounds += 1
                }
            }
            if m.name == "presentationCornerRadius" {
                stats.cornerRadii.append(Double(m.cornerRadiusValue ?? 0))
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "buttonStyle", "toggleStyle", "labelStyle", "pickerStyle", "textFieldStyle", "menuStyle", "formStyle", "groupBoxStyle", "navigationSplitViewStyle", "tabViewStyle", "tableStyle", "textEditorStyle", "navigationViewStyle", "listStyle", "controlSize", "buttonBorderShape", "buttonRepeatBehavior", "badge", "badgeProminence", "searchable", "searchScopes", "searchSuggestions", "searchCompletion", "toolbar", "toolbarBackground", "toolbarRole", "toolbarColorScheme", "toolbarTitleDisplayMode", "toolbarLabelStyle", "toolbarVisibility", "navigationTitle", "navigationSubtitle", "navigationBarTitleDisplayMode":
            stats.styleModifiers.append(m.name + (m.args["style"] != nil ? ":" + (m.args["style"] ?? "") : ""))
            if m.name == "searchable" { stats.searchText = m.args["text"] ?? m.args["prompt"] ?? "" }
            if m.name == "toolbar" { stats.toolbarItems += 1 }
            if m.name == "toolbarBackground" { stats.toolbarBackgrounds += 1 }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "hidden":
            stats.hiddenCount += 1
            return true
        case "fixedSize":
            // measure child at unspecified proposal, keep intrinsic size.
            let cs = _measure(child, proposed: CGSize(width: -1, height: -1), env: env)
            var sz = CGSize(width: m.fixedX ? cs.width : rect.width, height: m.fixedY ? cs.height : rect.height)
            if m.fixedX { sz.width = cs.width }
            if m.fixedY { sz.height = cs.height }
            let cr = CGRect(x: rect.minX, y: rect.minY, width: sz.width, height: sz.height)
            n.childRects = [cr]
            _draw(child, rect: cr, env: env, ctx: ctx)
            return true
        case "layoutPriority":
            stats.layoutPriorities.append(_swDouble(m.args["p"] ?? "0", 0))
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "allowsHitTesting":
            stats.hitTestingDisabled += (m.args["enabled"] == "0" ? 1 : 0)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "disabled":
            var cenv = env
            let dis = m.disabledOn ?? (m.args["d"] == "1")
            cenv.isEnabled = !dis
            if dis {
                stats.disabledCount += 1
                ctx.saveGState()
                ctx.setAlpha(0.45)
                n.childRects = [rect]
                _draw(child, rect: rect, env: cenv, ctx: ctx)
                ctx.restoreGState()
                return true
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: cenv, ctx: ctx)
            return true
        case "fontWeight", "fontDesign", "fontWidth", "kerning", "tracking", "lineSpacing", "baselineOffset", "minimumScaleFactor", "allowsTightening", "textCase", "monospacedDigit", "font":
            if m.name == "textCase" {
                let mode = m.args["mode"] ?? ""
                var cenv = env
                if mode == "uppercase" { cenv.textCase = .uppercase } else if mode == "lowercase" { cenv.textCase = .lowercase } else { cenv.textCase = nil }
                n.childRects = [rect]
                _draw(child, rect: rect, env: cenv, ctx: ctx)
                return true
            }
            if m.name == "kerning" { stats.kernings.append(_swDouble(m.args["v"] ?? "0", 0)) }
            if m.name == "tracking" { stats.trackings.append(_swDouble(m.args["v"] ?? "0", 0)) }
            if m.name == "lineSpacing" { stats.lineSpacings.append(_swDouble(m.args["v"] ?? "0", 0)) }
            if m.name == "baselineOffset" { stats.baselineOffsets.append(_swDouble(m.args["v"] ?? "0", 0)) }
            var cenv = env
            if m.name == "kerning" { cenv.kerning += CGFloat(_swDouble(m.args["v"] ?? "0", 0)) }
            if m.name == "tracking" { cenv.tracking += CGFloat(_swDouble(m.args["v"] ?? "0", 0)) }
            if m.name == "lineSpacing" { cenv.lineSpacing += CGFloat(_swDouble(m.args["v"] ?? "0", 0)) }
            n.childRects = [rect]
            _draw(child, rect: rect, env: cenv, ctx: ctx)
            return true
        case "drag":
            let minDist = CGFloat(_swDouble(m.args["min"] ?? "10", 10))
            stats.gestureKinds.append("drag")
            if let ch = m.dragChanged {
                // deterministic synthetic drag sequence for headless verification
                let start = CGPoint(x: rect.midX, y: rect.midY)
                let mid = CGPoint(x: rect.midX + minDist, y: rect.midY)
                ch(start, mid)
                stats.dragEvents += 1
            }
            if let en = m.dragEnded {
                en(CGPoint(x: rect.midX + minDist, y: rect.midY))
                stats.dragEvents += 1
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "onHover":
            stats.gestureKinds.append("hover")
            m.hoverAction?(true)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "onLongPress":
            stats.gestureKinds.append("longPress")
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "magnify", "magnifyEnd", "rotate", "rotateEnd":
            stats.gestureKinds.append(m.name)
            m.action?()
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "contextMenu":
            stats.contextMenus += 1
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            if let mb = m.menuBuilder {
                let menu = mb()
                stats.contextMenuItems.append(_labelText(menu))
            }
            return true
        case "toolbar":
            stats.toolbarItems += 1
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            if let b = m.builder { _ = b() }
            return true
        case "searchable":
            stats.searchText = m.args["text"] ?? m.args["prompt"] ?? ""
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "safeAreaInset":
            stats.safeAreaInsets += 1
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            if let b = m.safeAreaBuilder {
                let inset = b()
                let edge = Int(_swDouble(m.args["edge"] ?? "1", 1))
                let sz = _measure(inset, proposed: CGSize(width: rect.width, height: -1), env: env)
                if edge & 4 != 0 { // bottom
                    let ir = CGRect(x: rect.minX, y: rect.maxY - sz.height, width: rect.width, height: sz.height)
                    _draw(inset, rect: ir, env: env, ctx: ctx)
                } else if edge & 1 != 0 { // top
                    let ir = CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: sz.height)
                    _draw(inset, rect: ir, env: env, ctx: ctx)
                } else if edge & 2 != 0 {
                    let ir = CGRect(x: rect.minX, y: rect.minY, width: sz.width, height: rect.height)
                    _draw(inset, rect: ir, env: env, ctx: ctx)
                } else {
                    let ir = CGRect(x: rect.maxX - sz.width, y: rect.minY, width: sz.width, height: rect.height)
                    _draw(inset, rect: ir, env: env, ctx: ctx)
                }
            }
            return true
        case "popover":
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            if let pres = n.isPresented, pres(), let b = m.popoverBuilder {
                stats.popovers += 1
                let p = b()
                let pr = CGRect(x: rect.midX - 80, y: rect.maxY + 4, width: 160, height: 80)
                ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
                ctx.fillRoundedRect(pr, cornerRadius: 8)
                _draw(p, rect: pr.insetBy(dx: 8, dy: 8), env: env, ctx: ctx)
            }
            return true
        case "confirmationDialog":
            if m.args["presented"] == "1" { stats.alerts.append(m.args["title"] ?? "Dialog") }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        case "preferredColorScheme":
            var cenv = env
            if let s = m.args["scheme"], let cs = ColorScheme(rawValue: s) { cenv.envValues.colorScheme = cs }
            n.childRects = [rect]
            _draw(child, rect: rect, env: cenv, ctx: ctx)
            return true
        case "dynamicTypeSize":
            var cenv = env
            let f = CGFloat(_swDouble(m.args["size"] ?? "1", 1))
            cenv.fontSize *= f
            n.childRects = [rect]
            _draw(child, rect: rect, env: cenv, ctx: ctx)
            return true
        case "redacted":
            var cenv = env
            cenv.redacted = m.args["reason"] != "0"
            n.childRects = [rect]
            _draw(child, rect: rect, env: cenv, ctx: ctx)
            return true
        case "privacySensitive":
            var cenv = env
            cenv.privacySensitive = m.args["s"] == "1"
            n.childRects = [rect]
            _draw(child, rect: rect, env: cenv, ctx: ctx)
            return true
        case "blendMode":
            let mode = Int(_swDouble(m.args["mode"] ?? "0"))
            ctx.saveGState()
            ctx.setBlendMode(mode)
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            ctx.restoreGState()
            return true
        case "mask":
            if let mb = m.builder {
                let maskNode = mb()
                let ms = _measure(maskNode, proposed: rect.size, env: env)
                let mw = max(1, Int(rect.width)), mh = max(1, Int(rect.height))
                let mctx = CGContext(width: mw, height: mh)
                let savedStats = stats
                _draw(maskNode, rect: CGRect(origin: .zero, size: CGSize(width: ms.width, height: ms.height)), env: env, ctx: mctx)
                stats = savedStats
                let buf = mctx._rasterBuffer()
                var rgba = [UInt8](repeating: 0, count: mw * mh * 4)
                var i = 0
                while i < mw * mh {
                    let a = buf[i * 4 + 3]
                    rgba[i * 4] = 255; rgba[i * 4 + 1] = 255; rgba[i * 4 + 2] = 255
                    rgba[i * 4 + 3] = a > 0 ? 255 : 0
                    i += 1
                }
                let img = CGImage(width: mw, height: mh, rgba: rgba)
                ctx.saveGState()
                ctx.clip(to: rect, mask: img)
                n.childRects = [rect]
                _draw(child, rect: rect, env: env, ctx: ctx)
                ctx.restoreGState()
                stats.softMaskCount += 1
                return true
            }
            return false
        case "ignoresSafeArea", "safeAreaPadding", "coordinateSpace", "scrollTargetBehavior", "scrollTargetLayout", "compositingGroup", "drawingGroup", "visualEffect", "onSubmit", "keyboardShortcut", "submitLabel", "focused", "onLongPress", "accessibilityLabel", "accessibilityIdentifier", "accessibilityHint", "accessibilityValue", "accessibilityHidden", "controlSize", "allowsHitTesting", "monospacedDigit", "textCase", "tracking", "kerning", "lineSpacing", "baselineOffset", "inspector", "fileImporter", "fileExporter", "onDrop", "onDrag", "task", "refreshable", "scrollPosition", "confirmationDialog", "coordinateSpace":
            if m.name == "accessibilityLabel" { stats.accessibilityLabels.append(m.args["label"] ?? "") }
            if m.name == "keyboardShortcut" { stats.shortcuts.append(m.args["key"] ?? "") }
            if m.name == "truncationMode" { stats.truncationModes.append(m.args["mode"] ?? "") }
            if m.name == "contentShape" { stats.contentShapes += 1 }
            if m.name == "contentShape" {
                stats.contentShapes += 1
                n.childRects = [rect]
                _draw(child, rect: rect, env: env, ctx: ctx)
                return true
            }
            n.childRects = [rect]
            _draw(child, rect: rect, env: env, ctx: ctx)
            return true
        default:
            return false
        }
    }


    // ---- AppKit view tree ----

    private final class _DWActionTarget: NSObject {
        var handler: (() -> Void)?
        @objc func fire(_ sender: AnyObject?) { handler?() }
    }
    private final class _DWControlTarget: NSObject {
        var handler: ((AnyObject?) -> Void)?
        @objc func fire(_ sender: AnyObject?) { handler?(sender) }
    }
    private final class _DWClickView: NSView {
        var clickHandler: (() -> Void)?
        override func mouseDown(with event: NSEvent) {
            if let h = clickHandler { h() } else { super.mouseDown(with: event) }
        }
    }

    private var _retainedTargets: [AnyObject] = []

    private func _buildAppKitView(_ n: _VNode, rect: CGRect, env: _Env) -> NSView {
        let prevEnv = EnvironmentValues.current
        EnvironmentValues.current = env.envValues
        defer { EnvironmentValues.current = prevEnv }
        switch n.kind {
        case "Text":
            let tf = NSTextField.labelWithString(n.props["text"] ?? "")
            tf.frame = rect
            tf.font = NSFont.systemFontOfSize(env.fontSize)
            tf.textColor = NSColor(cg: env.foreground._cg)
            return tf
        case "Image", "Image.symbol":
            let v = NSView(frame: rect)
            v.backgroundColor = NSColor.lightGray
            return v
        case "Color":
            let v = NSView(frame: rect)
            v.backgroundColor = NSColor(cg: _swCGColor(n.props["hex"] ?? env.foreground.hexString))
            return v
        case "Shape", "LinearGradient", "RadialGradient", "AngularGradient":
            let v = NSView(frame: rect)
            v.backgroundColor = NSColor(cg: env.foreground._cg)
            return v
        case "Button":
            let btn = NSButton(frame: rect)
            btn.title = _labelText(n.children.first ?? n)
            btn.bezelStyle = 1
            let t: _DWActionTarget = _DWActionTarget()!
            t.handler = n.action
            _retainedTargets.append(t)
            btn.target = t
            btn.action = "fire:"
            return btn
        case "NavigationLink":
            let btn = NSButton(frame: rect)
            btn.title = _labelText(n.children.last ?? n)
            let t: _DWActionTarget = _DWActionTarget()!
            let value = n.navValue
            let path = env.navPath
            t.handler = {
                if let v = value, let p = path { p.wrappedValue.append(v) }
            }
            _retainedTargets.append(t)
            btn.target = t
            btn.action = "fire:"
            return btn
        case "Toggle":
            let sw = NSSwitch(frame: rect)
            sw.state = n.props["isOn"] == "1" ? 1 : 0
            let t: _DWActionTarget = _DWActionTarget()!
            t.handler = n.toggleAction
            _retainedTargets.append(t)
            sw.target = t
            sw.action = "fire:"
            return sw
        case "Slider":
            let sl = NSSlider(frame: rect)
            sl.minValue = _swDouble(n.props["min"] ?? "0")
            sl.maxValue = _swDouble(n.props["max"] ?? "1")
            sl.doubleValueStorage = _swDouble(n.props["value"] ?? "0")
            let t: _DWControlTarget = _DWControlTarget()!
            t.handler = { sender in
                if let s = sender as? NSSlider { n.setDouble?(s.doubleValueStorage) }
            }
            _retainedTargets.append(t)
            sl.target = t
            sl.action = "fire:"
            return sl
        case "Stepper":
            let v = NSView(frame: rect)
            if let l = n.children.first {
                let lr = n.childRects.first ?? rect
                let lv = _buildAppKitView(l, rect: lr, env: env)
                v.addSubview(lv)
            }
            let t: _DWControlTarget = _DWControlTarget()!
            t.handler = { sender in n.senderAction?(sender) }
            _retainedTargets.append(t)
            let minus = NSButton(frame: CGRect(x: rect.maxX - 58, y: rect.minY, width: 28, height: rect.height))
            minus.title = "-"; minus.tag = -1
            minus.target = t; minus.action = "fire:"
            let plus = NSButton(frame: CGRect(x: rect.maxX - 29, y: rect.minY, width: 28, height: rect.height))
            plus.title = "+"; plus.tag = 1
            plus.target = t; plus.action = "fire:"
            v.addSubview(minus); v.addSubview(plus)
            return v
        case "TextField", "SecureField":
            let tf = NSTextField(frame: rect)
            tf.stringValue = n.props["text"] ?? ""
            tf.placeholder = n.props["title"] ?? ""
            tf.isEditable = true
            let t: _DWControlTarget = _DWControlTarget()!
            t.handler = { sender in
                if let s = sender as? NSTextField { n.setString?(s.stringValue) }
            }
            _retainedTargets.append(t)
            tf.target = t
            tf.action = "fire:"
            return tf
        case "ViewRepresentable":
            if let v = n.nsView { v.frame = rect; return v }
            let v = NSView(frame: rect)
            v.backgroundColor = NSColor.lightGray
            return v
        case "ProgressView":
            let pi = NSProgressIndicator(); pi.frame = rect
            pi.minValue = 0
            pi.maxValue = _swDouble(n.props["total"] ?? "1", 1)
            pi.doubleValue = _swDouble(n.props["value"] ?? "0")
            return pi
        case "Modified":
            guard let m = n.mod, let child = n.children.first else { return NSView(frame: rect) }
            switch m.name {
            case "onTap":
                let v = _DWClickView(frame: rect)
                let cr = n.childRects.first ?? rect
                let inner = _buildAppKitView(child, rect: CGRect(origin: .zero, size: cr.size), env: env)
                inner.frame = CGRect(origin: CGPoint(x: cr.minX - rect.minX, y: cr.minY - rect.minY), size: cr.size)
                v.addSubview(inner)
                v.clickHandler = m.action
                return v
            case "background.color":
                let v = NSView(frame: rect)
                v.backgroundColor = m.color.map { NSColor(cg: $0._cg) }
                let cr = n.childRects.first ?? rect
                let inner = _buildAppKitView(child, rect: CGRect(x: cr.minX - rect.minX, y: cr.minY - rect.minY, width: cr.width, height: cr.height), env: env)
                v.addSubview(inner)
                return v
            case "background.view":
                let v = NSView(frame: rect)
                if let bg = m.builder?() {
                    let bgv = _buildAppKitView(bg, rect: CGRect(origin: .zero, size: rect.size), env: env)
                    v.addSubview(bgv)
                }
                let cr = n.childRects.first ?? rect
                let inner = _buildAppKitView(child, rect: CGRect(x: cr.minX - rect.minX, y: cr.minY - rect.minY, width: cr.width, height: cr.height), env: env)
                v.addSubview(inner)
                return v
            case "foreground":
                var cenv = env
                if let c = m.color { cenv.foreground = c }
                return _buildAppKitView(child, rect: rect, env: cenv)
            case "font":
                var cenv = env
                cenv.fontSize = CGFloat(_swDouble(m.args["size"] ?? "17", 17))
                return _buildAppKitView(child, rect: rect, env: cenv)
            case "padding", "padding.insets":
                let cr = n.childRects.first ?? rect
                let v = NSView(frame: rect)
                let inner = _buildAppKitView(child, rect: CGRect(x: cr.minX - rect.minX, y: cr.minY - rect.minY, width: cr.width, height: cr.height), env: env)
                v.addSubview(inner)
                return v
            case "sheet", "alert", "hidden":
                if m.name == "hidden" { return NSView(frame: rect) }
                let cr = n.childRects.first ?? rect
                return _buildAppKitView(child, rect: CGRect(x: cr.minX - rect.minX, y: cr.minY - rect.minY, width: cr.width, height: cr.height), env: env)
            default:
                let cr = n.childRects.first ?? rect
                return _buildAppKitView(child, rect: CGRect(x: cr.minX - rect.minX, y: cr.minY - rect.minY, width: cr.width, height: cr.height), env: env)
            }
        case "NavigationSplitView", "Canvas", "LayoutContainer":
            let v = NSView(frame: rect)
            if n.kind == "NavigationSplitView" {
                let kids = _flatten(n.children)
                let sideW: CGFloat = min(120, rect.width * 0.35)
                if kids.count > 0 {
                    let cv = _buildAppKitView(kids[0], rect: CGRect(x: 0, y: 0, width: sideW, height: rect.height), env: env)
                    v.addSubview(cv)
                }
                if kids.count > 1 {
                    let cv = _buildAppKitView(kids[1], rect: CGRect(x: sideW, y: 0, width: rect.width - sideW, height: rect.height), env: env)
                    v.addSubview(cv)
                }
            } else if n.kind == "LayoutContainer" {
                for (i, c) in _flatten(n.children).enumerated() {
                    let cr = i < n.childRects.count ? n.childRects[i] : rect
                    let rel = CGRect(x: cr.minX - rect.minX, y: cr.minY - rect.minY, width: cr.width, height: cr.height)
                    v.addSubview(_buildAppKitView(c, rect: rel, env: env))
                }
            }
            return v
        case "VStack", "HStack", "ZStack", "List", "Form", "GroupBox", "Section", "Group", "ScrollView", "LazyVGrid", "LazyHGrid", "NavigationStack", "NavigationView", "TabView", "Grid", "GridRow", "Label":
            let v = NSView(frame: rect)
            var cenv = env
            if n.kind == "HStack" || n.kind == "Label" || n.kind == "GridRow" { cenv.inHorizontalStack = true }
            if n.kind == "NavigationStack" || n.kind == "NavigationView" {
                cenv.navPath = n.navPath
                var dests: [String: (String) -> _VNode] = [:]
                _collectNavDestinations(n, into: &dests)
                cenv.navDestinations = dests
            }
            var kids: [_VNode]
            if n.kind == "Group", let only = _flatten(n.children).first { kids = [only] } else { kids = _flatten(n.children) }
            if n.kind == "TabView", let sel = n.tabSelection, !kids.isEmpty {
                kids = [kids[max(0, min(kids.count - 1, sel.wrappedValue))]]
            }
            for (i, c) in kids.enumerated() {
                let cr = i < n.childRects.count ? n.childRects[i] : CGRect(origin: .zero, size: rect.size)
                let rel = CGRect(x: cr.minX - rect.minX, y: cr.minY - rect.minY, width: cr.width, height: cr.height)
                let cv = _buildAppKitView(c, rect: rel, env: cenv)
                v.addSubview(cv)
            }
            return v
        case "GeometryReader":
            let v = NSView(frame: rect)
            if let c = n.children.first {
                let cr = n.childRects.first ?? rect
                let rel = CGRect(x: cr.minX - rect.minX, y: cr.minY - rect.minY, width: cr.width, height: cr.height)
                v.addSubview(_buildAppKitView(c, rect: rel, env: env))
            }
            return v
        default:
            return NSView(frame: rect)
        }
    }
}


// P27.3a: DynamicProperty / Apple property-wrapper ABI hooks
extension State: DynamicProperty {
    public static func _makeProperty<V>(in buffer: inout _DynamicPropertyBuffer, container: _GraphValue<V>, fieldOffset: Int, inputs: inout _GraphInputs) {}
}
extension Binding: DynamicProperty {
    public static func _makeProperty<V>(in buffer: inout _DynamicPropertyBuffer, container: _GraphValue<V>, fieldOffset: Int, inputs: inout _GraphInputs) {}
}
extension Binding {
    public var transaction: Transaction {
        get { return Transaction() }
        nonmutating set {}
    }
    public func transaction(_ transaction: Transaction) -> Binding<Value> { return self }
}
extension StateObject: DynamicProperty {
    public static func _makeProperty<V>(in buffer: inout _DynamicPropertyBuffer, container: _GraphValue<V>, fieldOffset: Int, inputs: inout _GraphInputs) {}
}
extension ObservedObject: DynamicProperty {
    public static func _makeProperty<V>(in buffer: inout _DynamicPropertyBuffer, container: _GraphValue<V>, fieldOffset: Int, inputs: inout _GraphInputs) {}
}
extension Environment: DynamicProperty {
    public static func _makeProperty<V>(in buffer: inout _DynamicPropertyBuffer, container: _GraphValue<V>, fieldOffset: Int, inputs: inout _GraphInputs) {}
    public init(_ objectType: Value.Type) where Value: AnyObject, Value: Observation.Observable {
        self.init(wrappedValue: EnvironmentValues.current._dwObservable(Value.self) as! Value)
    }
    public init<T>(_ objectType: T.Type) where Value == T?, T: AnyObject, T: Observation.Observable {
        self.init(wrappedValue: EnvironmentValues.current._dwObservable(T.self) as? T)
    }
}
extension AppStorage: DynamicProperty {
    public static func _makeProperty<V>(in buffer: inout _DynamicPropertyBuffer, container: _GraphValue<V>, fieldOffset: Int, inputs: inout _GraphInputs) {}
}
extension FocusState: DynamicProperty {
    public static func _makeProperty<V>(in buffer: inout _DynamicPropertyBuffer, container: _GraphValue<V>, fieldOffset: Int, inputs: inout _GraphInputs) {}
}
extension FocusState: Equatable where Value: Equatable {
    public static func == (a: FocusState<Value>, b: FocusState<Value>) -> Bool { return a.wrappedValue == b.wrappedValue }
}
extension LocalizedStringKey: CustomStringConvertible {
    public var description: String { return key }
}

extension ModifiedContent where Modifier == AccessibilityAttachmentModifier {
    public func accessibilityIdentifier(_ identifier: String) -> ModifiedContent<Content, Modifier> { return _copy(identifier: identifier) }
    public func accessibilityHidden(_ hidden: Bool = true) -> ModifiedContent<Content, Modifier> { return _copy(isHidden: hidden) }
}

func _textString(_ t: Text) -> String {
    return t.content
}
