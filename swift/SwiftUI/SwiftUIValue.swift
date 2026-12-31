// P27.3a: SwiftUI value types / ABI primitives, aligned with Apple's
// SwiftUICore + SwiftUI swiftinterface (frozen layouts, enum raw values,
// CaseIterable/Comparable/Hashable, and the classic SwiftUI factories).

public protocol VectorArithmetic: AdditiveArithmetic {
    mutating func scale(by rhs: Double)
    var magnitudeSquared: Double { get }
}
extension VectorArithmetic {
    @_alwaysEmitIntoClient public func scaled(by rhs: Double) -> Self {
        var result = self
        result.scale(by: rhs)
        return result
    }
    @_alwaysEmitIntoClient public mutating func interpolate(towards other: Self, amount: Double) {
        var result = other
        result -= self
        result.scale(by: amount)
        result += self
        self = result
    }
    @_alwaysEmitIntoClient public func interpolated(towards other: Self, amount: Double) -> Self {
        var result = self
        result.interpolate(towards: other, amount: amount)
        return result
    }
}
extension Double: VectorArithmetic {
    public mutating func scale(by rhs: Double) { self *= rhs }
    public var magnitudeSquared: Double { return self * self }
}
extension Float: VectorArithmetic {
    public mutating func scale(by rhs: Double) { self *= Float(rhs) }
    public var magnitudeSquared: Double { return Double(self * self) }
}
extension CGFloat: VectorArithmetic {
    public mutating func scale(by rhs: Double) { self *= CGFloat(rhs) }
    public var magnitudeSquared: Double { return Double(self * self) }
}

@frozen public struct AnimatablePair<First: VectorArithmetic, Second: VectorArithmetic>: VectorArithmetic {
    public var first: First
    public var second: Second
    @inlinable public init(_ first: First, _ second: Second) { self.first = first; self.second = second }
    public static var zero: AnimatablePair<First, Second> { return AnimatablePair(First.zero, Second.zero) }
    public static func += (lhs: inout AnimatablePair<First, Second>, rhs: AnimatablePair<First, Second>) {
        lhs.first += rhs.first; lhs.second += rhs.second
    }
    public static func -= (lhs: inout AnimatablePair<First, Second>, rhs: AnimatablePair<First, Second>) {
        lhs.first -= rhs.first; lhs.second -= rhs.second
    }
    public static func + (lhs: AnimatablePair<First, Second>, rhs: AnimatablePair<First, Second>) -> AnimatablePair<First, Second> {
        return AnimatablePair(lhs.first + rhs.first, lhs.second + rhs.second)
    }
    public static func - (lhs: AnimatablePair<First, Second>, rhs: AnimatablePair<First, Second>) -> AnimatablePair<First, Second> {
        return AnimatablePair(lhs.first - rhs.first, lhs.second - rhs.second)
    }
    public mutating func scale(by rhs: Double) { first.scale(by: rhs); second.scale(by: rhs) }
    public var magnitudeSquared: Double { return first.magnitudeSquared + second.magnitudeSquared }
    public static func == (a: AnimatablePair<First, Second>, b: AnimatablePair<First, Second>) -> Bool {
        return a.first == b.first && a.second == b.second
    }
}

@frozen public struct EmptyAnimatableData: VectorArithmetic {
    @inlinable public init() {}
    @inlinable public static var zero: EmptyAnimatableData { return .init() }
    @inlinable public static func += (lhs: inout EmptyAnimatableData, rhs: EmptyAnimatableData) {}
    @inlinable public static func -= (lhs: inout EmptyAnimatableData, rhs: EmptyAnimatableData) {}
    @inlinable public static func + (lhs: EmptyAnimatableData, rhs: EmptyAnimatableData) -> EmptyAnimatableData { return .zero }
    @inlinable public static func - (lhs: EmptyAnimatableData, rhs: EmptyAnimatableData) -> EmptyAnimatableData { return .zero }
    @inlinable public mutating func scale(by rhs: Double) {}
    @inlinable public var magnitudeSquared: Double { return 0 }
    public static func == (a: EmptyAnimatableData, b: EmptyAnimatableData) -> Bool { return true }
}
extension EmptyAnimatableData: Hashable {
    public func hash(into hasher: inout Hasher) {}
    public var hashValue: Int { return 0 }
}

public protocol _VectorMath: Animatable {}
extension _VectorMath {
    public var magnitude: Double {
        get { return animatableData.magnitudeSquared.squareRoot() }
    }
    public mutating func negate() { animatableData = .zero - animatableData }
    public prefix static func - (operand: Self) -> Self { var r = operand; r.negate(); return r }
    public static func += (lhs: inout Self, rhs: Self) { lhs.animatableData += rhs.animatableData }
    public static func + (lhs: Self, rhs: Self) -> Self { var r = lhs; r += rhs; return r }
    public static func -= (lhs: inout Self, rhs: Self) { lhs.animatableData -= rhs.animatableData }
    public static func - (lhs: Self, rhs: Self) -> Self { var r = lhs; r -= rhs; return r }
    public static func *= (lhs: inout Self, rhs: Double) { lhs.animatableData.scale(by: rhs) }
    public static func * (lhs: Self, rhs: Double) -> Self { var r = lhs; r *= rhs; return r }
    public static func /= (lhs: inout Self, rhs: Double) { lhs *= 1 / rhs }
    public static func / (lhs: Self, rhs: Double) -> Self { var r = lhs; r /= rhs; return r }
}

public protocol Animatable {
    associatedtype AnimatableData: VectorArithmetic
    var animatableData: Self.AnimatableData { get set }
    static func _makeAnimatable(value: inout _GraphValue<Self>, inputs: _GraphInputs)
}
extension Animatable where Self: VectorArithmetic {
    public var animatableData: Self {
        get { return self }
        set { self = newValue }
    }
}
extension Animatable where Self.AnimatableData == EmptyAnimatableData {
    public var animatableData: EmptyAnimatableData {
        @inlinable get { return EmptyAnimatableData() }
        @inlinable set {}
    }
    public static func _makeAnimatable(value: inout _GraphValue<Self>, inputs: _GraphInputs) {}
}
extension Animatable {
    public static func _makeAnimatable(value: inout _GraphValue<Self>, inputs: _GraphInputs) {}
}
extension Double: Animatable { public typealias AnimatableData = Double }
extension CGFloat: Animatable { public typealias AnimatableData = CGFloat }
extension Float: Animatable { public typealias AnimatableData = Float }

// CGPoint/CGSize/CGRect/CGAffineTransform/UnitPoint/EdgeInsets/Angle conform
// to Animatable with their natural component pairs.
extension CGSize: Animatable {
    public typealias AnimatableData = AnimatablePair<CGFloat, CGFloat>
    public var animatableData: AnimatableData {
        get { AnimatablePair(width, height) }
        set { width = newValue.first; height = newValue.second }
    }
}
extension CGPoint: Animatable {
    public typealias AnimatableData = AnimatablePair<CGFloat, CGFloat>
    public var animatableData: AnimatableData {
        get { AnimatablePair(x, y) }
        set { x = newValue.first; y = newValue.second }
    }
}

public protocol _ViewTraitKey {
    associatedtype Value
    static var defaultValue: Self.Value { get }
}
public protocol _ViewInputKey {}
public protocol _ViewListInputKey {}
public protocol _ViewTraitKeyReset {}


// ---- Angle ----

@frozen public struct Angle {
    public var radians: Double
    @inlinable public var degrees: Double {
        get { return radians * (180.0 / .pi) }
        set { radians = newValue * (.pi / 180.0) }
    }
    @inlinable public init() { self.init(radians: 0.0) }
    @inlinable public init(radians: Double) { self.radians = radians }
    @inlinable public init(degrees: Double) { self.init(radians: degrees * (.pi / 180.0)) }
    @inlinable public static func radians(_ radians: Double) -> Angle { return Angle(radians: radians) }
    @inlinable public static func degrees(_ degrees: Double) -> Angle { return Angle(degrees: degrees) }
    public static let zero = Angle(radians: 0)
}
extension Angle: Hashable, Comparable {
    @inlinable public static func < (lhs: Angle, rhs: Angle) -> Bool { return lhs.radians < rhs.radians }
    public func hash(into hasher: inout Hasher) { hasher.combine(radians) }
    public static func == (a: Angle, b: Angle) -> Bool { return a.radians == b.radians }
    public var hashValue: Int { return radians.hashValue }
}
extension Angle: Animatable {
    public typealias AnimatableData = Double
    public var animatableData: Double {
        get { return radians }
        set { radians = newValue }
    }
}
public extension Angle {
    static let zeroRadians = Angle(radians: 0)
}

// ---- EventModifiers ----

@frozen public struct EventModifiers: OptionSet {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }
    public static let capsLock = EventModifiers(rawValue: 1 << 0)
    public static let shift = EventModifiers(rawValue: 1 << 1)
    public static let control = EventModifiers(rawValue: 1 << 2)
    public static let option = EventModifiers(rawValue: 1 << 3)
    public static let command = EventModifiers(rawValue: 1 << 4)
    public static let numericPad = EventModifiers(rawValue: 1 << 5)
    public static let function = EventModifiers(rawValue: 1 << 6)
    public static let all: EventModifiers = [.capsLock, .shift, .control, .option, .command, .numericPad, .function]
}
extension EventModifiers {
    public typealias ArrayLiteralElement = EventModifiers
    public typealias Element = EventModifiers
    public typealias RawValue = Int
}
extension EventModifiers: Hashable {
    public func hash(into hasher: inout Hasher) { hasher.combine(rawValue) }
    public var hashValue: Int { return rawValue.hashValue }
}
extension EventModifiers: Sendable {}

// ---- Axis ----

@frozen public enum Axis: Int8, CaseIterable {
    case horizontal
    case vertical
    @frozen public struct Set: OptionSet {
        public typealias Element = Axis.Set
        public let rawValue: Int8
        public init(rawValue: Int8) { self.rawValue = rawValue }
        public static let horizontal = Set(rawValue: 1 << 0)
        public static let vertical = Set(rawValue: 1 << 1)
        public typealias ArrayLiteralElement = Axis.Set.Element
        public typealias RawValue = Int8
    }
    public typealias AllCases = [Axis]
    public typealias RawValue = Int8
    public static var allCases: [Axis] { return [.horizontal, .vertical] }
    public var rawValue: Int8 { return self == .horizontal ? 0 : 1 }
    public init?(rawValue: Int8) {
        switch rawValue {
        case 0: self = .horizontal
        case 1: self = .vertical
        default: return nil
        }
    }
}
extension Axis: Hashable, Sendable {
    public func hash(into hasher: inout Hasher) { hasher.combine(rawValue) }
    public var hashValue: Int { return rawValue.hashValue }
    public var description: String { return self == .horizontal ? "horizontal" : "vertical" }
}
extension Axis {
    public static let allCasesList = [Axis.horizontal, .vertical]
    @inlinable public var otherAxis: Axis { return self == .horizontal ? .vertical : .horizontal }
    @inlinable public var perpendicularEdges: (min: Edge, max: Edge) { return self == .vertical ? (.top, .bottom) : (.leading, .trailing) }
}

// ---- Transaction / TransactionKey ----

@usableFromInline
@frozen struct PropertyList: CustomStringConvertible {
    @usableFromInline internal var elements: PropertyList.Element?
    @inlinable init() { elements = nil }
    @inlinable var data: AnyObject? { return elements }
    @inlinable var isEmpty: Bool { return elements === nil }
    @inlinable func isIdentical(to other: PropertyList) -> Bool { return elements === other.elements }
    @usableFromInline var description: String { return elements?.description ?? "empty" }
    @usableFromInline final class Element: CustomStringConvertible {
        var storage: Any?
        init() {}
        @usableFromInline var description: String { return String(describing: storage) }
    }
}

public protocol TransactionKey {
    associatedtype Value
    static var defaultValue: Self.Value { get }
    static func _valuesEqual(_ lhs: Self.Value, _ rhs: Self.Value) -> Bool
}
extension TransactionKey {
    public static func _valuesEqual(_ lhs: Self.Value, _ rhs: Self.Value) -> Bool { return true }
}
extension TransactionKey where Self.Value: Equatable {
    public static func _valuesEqual(_ lhs: Self.Value, _ rhs: Self.Value) -> Bool { return lhs == rhs }
}
extension TransactionKey where Self: EnvironmentKey, Self.Value: Equatable {
    public static func _valuesEqual(_ lhs: Self.Value, _ rhs: Self.Value) -> Bool { return lhs == rhs }
}

@frozen public struct Transaction {
    @usableFromInline var plist: PropertyList
    @usableFromInline var values: [ObjectIdentifier: Any]
    @inlinable public init() { plist = PropertyList(); values = [:] }
    @usableFromInline init(plist: PropertyList) { self.plist = plist; values = [:] }
    public subscript<K: TransactionKey>(key: K.Type) -> K.Value {
        get { return values[ObjectIdentifier(K.self)] as? K.Value ?? K.defaultValue }
        set { values[ObjectIdentifier(K.self)] = newValue }
    }
    public var isEmpty: Bool { return values.isEmpty }
}

public func withTransaction<Result>(_ transaction: Transaction, _ body: () throws -> Result) rethrows -> Result {
    let prev = _dwCurrentTransaction
    _dwCurrentTransaction = transaction
    defer { _dwCurrentTransaction = prev }
    return try body()
}
@_alwaysEmitIntoClient public func withTransaction<R, V>(_ keyPath: WritableKeyPath<Transaction, V>, _ value: V, _ body: () throws -> R) rethrows -> R {
    var transaction = Transaction()
    transaction[keyPath: keyPath] = value
    return try withTransaction(transaction, body)
}

// ---- Namespace ----

@frozen @propertyWrapper public struct Namespace: DynamicProperty, Sendable {
    @usableFromInline internal var id: Int
    @inlinable public init() { id = 0 }
    public static func _makeProperty<V>(in buffer: inout _DynamicPropertyBuffer, container: _GraphValue<V>, fieldOffset: Int, inputs: inout _GraphInputs) {}
    public var wrappedValue: Namespace.ID { return ID(id: id) }
    @frozen public struct ID: Hashable {
        var id: Int
        public func hash(into hasher: inout Hasher) { hasher.combine(id) }
        public static func == (a: Namespace.ID, b: Namespace.ID) -> Bool { return a.id == b.id }
        public var hashValue: Int { return id.hashValue }
    }
}

// ---- ProjectionTransform / ColorMatrix ----

@frozen public struct ProjectionTransform {
    public var m11: CGFloat = 1.0, m12: CGFloat = 0.0, m13: CGFloat = 0.0
    public var m21: CGFloat = 0.0, m22: CGFloat = 1.0, m23: CGFloat = 0.0
    public var m31: CGFloat = 0.0, m32: CGFloat = 0.0, m33: CGFloat = 1.0
    @inlinable public init() {}
    @inlinable public init(_ m: CGAffineTransform) {
        m11 = m.a; m12 = m.b; m21 = m.c; m22 = m.d; m31 = m.tx; m32 = m.ty
    }
    @inlinable public var isIdentity: Bool { return self == ProjectionTransform() }
    @inlinable public var isAffine: Bool { return m13 == 0 && m23 == 0 && m33 == 1 }
    public mutating func invert() -> Bool {
        let det = m11 * (m22 * m33 - m23 * m32) - m12 * (m21 * m33 - m23 * m31) + m13 * (m21 * m32 - m22 * m31)
        if det == 0 { return false }
        let inv = 1.0 / det
        let a = m11, b = m12, c = m13, d = m21, e = m22, f = m23, g = m31, h = m32, i = m33
        m11 = (e * i - f * h) * inv; m12 = (c * h - b * i) * inv; m13 = (b * f - c * e) * inv
        m21 = (f * g - d * i) * inv; m22 = (a * i - c * g) * inv; m23 = (c * d - a * f) * inv
        m31 = (d * h - e * g) * inv; m32 = (b * g - a * h) * inv; m33 = (a * e - b * d) * inv
        return true
    }
    public func inverted() -> ProjectionTransform {
        var copy = self
        _ = copy.invert()
        return copy
    }
}
extension ProjectionTransform: Equatable {
    public static func == (a: ProjectionTransform, b: ProjectionTransform) -> Bool {
        return a.m11 == b.m11 && a.m12 == b.m12 && a.m13 == b.m13
            && a.m21 == b.m21 && a.m22 == b.m22 && a.m23 == b.m23
            && a.m31 == b.m31 && a.m32 == b.m32 && a.m33 == b.m33
    }
}
extension ProjectionTransform: Sendable {}

@frozen public struct ColorMatrix: Equatable {
    public var r1: Float = 1, r2: Float = 0, r3: Float = 0, r4: Float = 0, r5: Float = 0
    public var g1: Float = 0, g2: Float = 1, g3: Float = 0, g4: Float = 0, g5: Float = 0
    public var b1: Float = 0, b2: Float = 0, b3: Float = 1, b4: Float = 0, b5: Float = 0
    public var a1: Float = 0, a2: Float = 0, a3: Float = 0, a4: Float = 1, a5: Float = 0
    @inlinable public init() {}
    public static func == (a: ColorMatrix, b: ColorMatrix) -> Bool {
        return a.r1 == b.r1 && a.r2 == b.r2 && a.r3 == b.r3 && a.r4 == b.r4 && a.r5 == b.r5
            && a.g1 == b.g1 && a.g2 == b.g2 && a.g3 == b.g3 && a.g4 == b.g4 && a.g5 == b.g5
            && a.b1 == b.b1 && a.b2 == b.b2 && a.b3 == b.b3 && a.b4 == b.b4 && a.b5 == b.b5
            && a.a1 == b.a1 && a.a2 == b.a2 && a.a3 == b.a3 && a.a4 == b.a4 && a.a5 == b.a5
    }
}

// ---- UnitCurve / Spring ----

public struct UnitCurve {
    public var start: UnitPoint
    public var end: UnitPoint
    public init(start: UnitPoint, end: UnitPoint) { self.start = start; self.end = end }
    public static func bezier(startControlPoint: UnitPoint, endControlPoint: UnitPoint) -> UnitCurve {
        return UnitCurve(start: startControlPoint, end: endControlPoint)
    }
    public func value(at progress: Double) -> Double {
        // cubic bezier y(t) with control points (0,0), start, end, (1,1)
        let p = max(0, min(1, progress))
        // solve x(t)=p via Newton for t, then evaluate y(t)
        func bx(_ t: Double) -> Double {
            let mt = 1 - t
            return 3 * mt * mt * t * start.x + 3 * mt * t * t * end.x + t * t * t
        }
        func by(_ t: Double) -> Double {
            let mt = 1 - t
            return 3 * mt * mt * t * start.y + 3 * mt * t * t * end.y + t * t * t
        }
        var lo = 0.0, hi = 1.0
        for _ in 0..<48 {
            let mid = (lo + hi) * 0.5
            if bx(mid) < p { lo = mid } else { hi = mid }
        }
        let t = (lo + hi) * 0.5
        return by(t)
    }
    public func velocity(at progress: Double) -> Double {
        let eps = 1e-4
        let a = max(0, progress - eps), b = min(1, progress + eps)
        return (value(at: b) - value(at: a)) / (b - a)
    }
    public var inverse: UnitCurve {
        return UnitCurve(start: UnitPoint(x: start.y, y: start.x), end: UnitPoint(x: end.y, y: end.x))
    }
    public static let linear = UnitCurve(start: UnitPoint(x: 1.0 / 3.0, y: 1.0 / 3.0), end: UnitPoint(x: 2.0 / 3.0, y: 2.0 / 3.0))
    public static let easeIn = UnitCurve(start: UnitPoint(x: 0.42, y: 0.0), end: UnitPoint(x: 1.0, y: 1.0))
    public static let easeOut = UnitCurve(start: UnitPoint(x: 0.0, y: 0.0), end: UnitPoint(x: 0.58, y: 1.0))
    public static let easeInOut = UnitCurve(start: UnitPoint(x: 0.42, y: 0.0), end: UnitPoint(x: 0.58, y: 1.0))
    public static let easeInEaseOut = UnitCurve.easeInOut
    public static let circularEaseIn = UnitCurve(start: UnitPoint(x: 0.55, y: 0.085), end: UnitPoint(x: 0.68, y: 0.53))
    public static let circularEaseOut = UnitCurve(start: UnitPoint(x: 0.25, y: 0.46), end: UnitPoint(x: 0.45, y: 0.94))
    public static let circularEaseInOut = UnitCurve(start: UnitPoint(x: 0.85, y: 0.15), end: UnitPoint(x: 0.15, y: 0.85))
}
extension UnitCurve: Hashable, Sendable {
    public func hash(into hasher: inout Hasher) { hasher.combine(start.x); hasher.combine(start.y); hasher.combine(end.x); hasher.combine(end.y) }
    public static func == (a: UnitCurve, b: UnitCurve) -> Bool {
        return a.start == b.start && a.end == b.end
    }
    public var hashValue: Int { return start.x.hashValue }
}

public struct Spring: Hashable, Sendable {
    public var mass: Double
    public var stiffness: Double
    public var damping: Double
    public var allowOverDamping: Bool
    public init(mass: Double = 1.0, stiffness: Double, damping: Double, allowOverDamping: Bool = false) {
        self.mass = mass; self.stiffness = stiffness; self.damping = damping; self.allowOverDamping = allowOverDamping
    }
    public init(response: Double, dampingRatio: Double) {
        let omega = 2.0 * .pi / max(response, 1e-6)
        self.init(mass: 1.0, stiffness: omega * omega, damping: 2.0 * dampingRatio * omega)
    }
    public init(settlingDuration: TimeInterval, dampingRatio: Double, epsilon: Double = 0.001) {
        self.init(response: max(settlingDuration / 4.0, 1e-6), dampingRatio: dampingRatio)
    }
    public init(duration: TimeInterval = 0.5, bounce: Double = 0.0) {
        let b = max(-1.0, min(1.0, bounce))
        let ratio = 1.0 - b
        self.init(response: duration, dampingRatio: ratio > 0 ? ratio : 0.0001)
    }
    public var duration: TimeInterval { return response }
    public var bounce: Double { return 1.0 - dampingRatio }
    public var response: Double { return 2.0 * .pi / max(((stiffness / mass) > 0 ? _swSqrt(stiffness / mass) : 0), 1e-9) }
    public var dampingRatio: Double { return damping / (2.0 * ((stiffness * mass) > 0 ? _swSqrt(stiffness * mass) : 0)) }
    public func hash(into hasher: inout Hasher) {
        hasher.combine(mass); hasher.combine(stiffness); hasher.combine(damping); hasher.combine(allowOverDamping)
    }
    public static func == (a: Spring, b: Spring) -> Bool {
        return a.mass == b.mass && a.stiffness == b.stiffness && a.damping == b.damping && a.allowOverDamping == b.allowOverDamping
    }
    public var hashValue: Int { return mass.hashValue }
}

// ---- DynamicTypeSize / ControlSize / ContentSizeCategory / ColorSchemeContrast ----

public enum DynamicTypeSize: Hashable, Comparable, CaseIterable, Sendable {
    case xSmall, small, medium, large, xLarge, xxLarge, xxxLarge
    case accessibility1, accessibility2, accessibility3, accessibility4, accessibility5
    public var isAccessibilitySize: Bool {
        switch self {
        case .accessibility1, .accessibility2, .accessibility3, .accessibility4, .accessibility5: return true
        default: return false
        }
    }
    private var _order: Int {
        switch self {
        case .xSmall: return 0
        case .small: return 1
        case .medium: return 2
        case .large: return 3
        case .xLarge: return 4
        case .xxLarge: return 5
        case .xxxLarge: return 6
        case .accessibility1: return 7
        case .accessibility2: return 8
        case .accessibility3: return 9
        case .accessibility4: return 10
        case .accessibility5: return 11
        }
    }
    public static func < (a: DynamicTypeSize, b: DynamicTypeSize) -> Bool { return a._order < b._order }
    public static var allCases: [DynamicTypeSize] {
        return [.xSmall, .small, .medium, .large, .xLarge, .xxLarge, .xxxLarge,
                .accessibility1, .accessibility2, .accessibility3, .accessibility4, .accessibility5]
    }
    public var hashValue: Int { return _order.hashValue }
}

public enum ControlSize: CaseIterable, Sendable {
    case mini, small, regular, large, extraLarge
    public static var allCases: [ControlSize] { return [.mini, .small, .regular, .large, .extraLarge] }
}
extension ControlSize: Equatable {}
extension ControlSize: Hashable {
    public func hash(into hasher: inout Hasher) {
        switch self {
        case .mini: hasher.combine(0)
        case .small: hasher.combine(1)
        case .regular: hasher.combine(2)
        case .large: hasher.combine(3)
        case .extraLarge: hasher.combine(4)
        }
    }
    public var hashValue: Int { return 0 }
}

public enum ContentSizeCategory: Hashable, CaseIterable {
    case extraSmall, small, medium, large, extraLarge, extraExtraLarge, extraExtraExtraLarge
    case accessibilityMedium, accessibilityLarge, accessibilityExtraLarge, accessibilityExtraExtraLarge, accessibilityExtraExtraExtraLarge
    public var isAccessibilityCategory: Bool {
        switch self {
        case .accessibilityMedium, .accessibilityLarge, .accessibilityExtraLarge,
             .accessibilityExtraExtraLarge, .accessibilityExtraExtraExtraLarge: return true
        default: return false
        }
    }
    public static var allCases: [ContentSizeCategory] {
        return [.extraSmall, .small, .medium, .large, .extraLarge, .extraExtraLarge, .extraExtraExtraLarge,
                .accessibilityMedium, .accessibilityLarge, .accessibilityExtraLarge,
                .accessibilityExtraExtraLarge, .accessibilityExtraExtraExtraLarge]
    }
    @_alwaysEmitIntoClient public static func < (lhs: ContentSizeCategory, rhs: ContentSizeCategory) -> Bool {
        func v(_ s: Self) -> Int {
            switch s {
            case .extraSmall: return 0
            case .small: return 1
            case .medium: return 2
            case .large: return 3
            case .extraLarge: return 4
            case .extraExtraLarge: return 5
            case .extraExtraExtraLarge: return 6
            case .accessibilityMedium: return 7
            case .accessibilityLarge: return 8
            case .accessibilityExtraLarge: return 9
            case .accessibilityExtraExtraLarge: return 10
            case .accessibilityExtraExtraExtraLarge: return 11
            }
        }
        return v(lhs) < v(rhs)
    }
    @_alwaysEmitIntoClient public static func <= (lhs: ContentSizeCategory, rhs: ContentSizeCategory) -> Bool { return !(rhs < lhs) }
    @_alwaysEmitIntoClient public static func > (lhs: ContentSizeCategory, rhs: ContentSizeCategory) -> Bool { return rhs < lhs }
    @_alwaysEmitIntoClient public static func >= (lhs: ContentSizeCategory, rhs: ContentSizeCategory) -> Bool { return !(lhs < rhs) }
    public var hashValue: Int { return 0 }
}

public enum ColorSchemeContrast: CaseIterable, Sendable {
    case standard, increased
    public static var allCases: [ColorSchemeContrast] { return [.standard, .increased] }
}
extension ColorSchemeContrast: Equatable {}
extension ColorSchemeContrast: Hashable {
    public func hash(into hasher: inout Hasher) { hasher.combine(self == .standard ? 0 : 1) }
    public var hashValue: Int { return 0 }
}

public enum Prominence: Sendable {
    case standard, increased
}
extension Prominence: Equatable {}
extension Prominence: Hashable {
    public func hash(into hasher: inout Hasher) { hasher.combine(self == .standard ? 0 : 1) }
    public var hashValue: Int { return 0 }
}

public enum LayoutDirection: Hashable, CaseIterable, Sendable {
    case leftToRight, rightToLeft
    public static var allCases: [LayoutDirection] { return [.leftToRight, .rightToLeft] }
    public var hashValue: Int { return self == .leftToRight ? 0 : 1 }
}

public enum LayoutDirectionBehavior: Hashable, Sendable {
    case fixed
    case mirrors(in: LayoutDirection)
    public static var mirrors: LayoutDirectionBehavior { return .mirrors(in: .rightToLeft) }
    public func hash(into hasher: inout Hasher) {
        switch self {
        case .fixed: hasher.combine(0)
        case .mirrors(let d): hasher.combine(1); hasher.combine(d)
        }
    }
    public static func == (a: LayoutDirectionBehavior, b: LayoutDirectionBehavior) -> Bool {
        switch (a, b) {
        case (.fixed, .fixed): return true
        case (.mirrors(let x), .mirrors(let y)): return x == y
        default: return false
        }
    }
    public var hashValue: Int { return 0 }
}

public enum ShapeRole: Sendable {
    case fill, stroke, separator
}
extension ShapeRole: Equatable {}
extension ShapeRole: Hashable {
    public func hash(into hasher: inout Hasher) {
        switch self {
        case .fill: hasher.combine(0)
        case .stroke: hasher.combine(1)
        case .separator: hasher.combine(2)
        }
    }
    public var hashValue: Int { return 0 }
}

public enum ControlActiveState: Equatable, CaseIterable, Sendable {
    case key, active, inactive
    public static var allCases: [ControlActiveState] { return [.key, .active, .inactive] }
}
extension ControlActiveState: Hashable {
    public func hash(into hasher: inout Hasher) { hasher.combine(self == .key ? 0 : (self == .active ? 1 : 2)) }
    public var hashValue: Int { return 0 }
}

public enum Visibility: Hashable, CaseIterable {
    case automatic, visible, hidden
    public static var allCases: [Visibility] { return [.automatic, .visible, .hidden] }
    public var hashValue: Int { return 0 }
}

public struct ButtonBorderShape: Equatable, Sendable {
    public var name: String
    init(_ n: String) { name = n }
    public static let automatic = ButtonBorderShape("automatic")
    public static let capsule = ButtonBorderShape("capsule")
    public static let roundedRectangle = ButtonBorderShape("roundedRectangle")
    public static let circle = ButtonBorderShape("circle")
    public static func roundedRectangle(radius: CGFloat) -> ButtonBorderShape { return ButtonBorderShape("roundedRectangle") }
    public static let buttonBorder = ButtonBorderShape("buttonBorder")
}
extension ButtonBorderShape: Hashable {
    public func hash(into hasher: inout Hasher) { hasher.combine(name) }
    public var hashValue: Int { return name.hashValue }
}

public struct ButtonRepeatBehavior: Hashable, Sendable {
    var enabled: Bool
    init(_ e: Bool) { enabled = e }
    public static let automatic = ButtonRepeatBehavior(false)
    public static let enabled = ButtonRepeatBehavior(true)
    public static let disabled = ButtonRepeatBehavior(false)
    public var hashValue: Int { return enabled.hashValue }
}

public enum LegibilityWeight: Hashable, CaseIterable, Sendable {
    case regular, bold
    public static var allCases: [LegibilityWeight] { return [.regular, .bold] }
    public var hashValue: Int { return self == .regular ? 0 : 1 }
}

public struct ContentShapeKinds: OptionSet, Sendable {
    public var rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }
    public static let interaction = ContentShapeKinds(rawValue: 1 << 0)
    public static let dragPreview = ContentShapeKinds(rawValue: 1 << 1)
    public static let contextMenuPreview = ContentShapeKinds(rawValue: 1 << 2)
    public static let hoverEffect = ContentShapeKinds(rawValue: 1 << 3)
    public static let focusEffect = ContentShapeKinds(rawValue: 1 << 4)
    public static let accessibility = ContentShapeKinds(rawValue: 1 << 5)
    public typealias ArrayLiteralElement = ContentShapeKinds
    public typealias Element = ContentShapeKinds
    public typealias RawValue = Int
}

public struct RedactionReasons: OptionSet, Sendable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }
    public static let placeholder = RedactionReasons(rawValue: 1 << 0)
    public static let privacy = RedactionReasons(rawValue: 1 << 1)
    public static let invalidated = RedactionReasons(rawValue: 1 << 2)
    public typealias ArrayLiteralElement = RedactionReasons
    public typealias Element = RedactionReasons
    public typealias RawValue = Int
}

public struct ContentTransition: Equatable, Sendable {
    enum Kind: Equatable { case identity, opacity, interpolate, numericText(Bool), numericTextValue(Double), symbol }
    var kind: Kind
    init(_ kind: Kind) { self.kind = kind }
    public static let identity = ContentTransition(.identity)
    public static let opacity = ContentTransition(.opacity)
    public static let interpolate = ContentTransition(.interpolate)
    public static let symbol = ContentTransition(.symbol)
    public static func numericText(countsDown: Bool = false) -> ContentTransition { return ContentTransition(.numericText(countsDown)) }
    public static func numericText(value: Double) -> ContentTransition { return ContentTransition(.numericTextValue(value)) }
    public static func == (a: ContentTransition, b: ContentTransition) -> Bool { return a.kind == b.kind }
    /// Stable name used when a content transition is recorded as a modifier arg.
    var _dwName: String {
        switch kind {
        case .identity: return "identity"
        case .opacity: return "opacity"
        case .interpolate: return "interpolate"
        case .numericText: return "numericText"
        case .numericTextValue: return "numericTextValue"
        case .symbol: return "symbol"
        }
    }
}
extension ContentTransition: Hashable {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: kind)) }
    public var hashValue: Int { return 0 }
}

public struct Material: Sendable {
    var name: String
    init(_ n: String) { name = n }
    public static let regular = Material("regular")
    public static let thick = Material("thick")
    public static let thin = Material("thin")
    public static let ultraThin = Material("ultraThin")
    public static let ultraThick = Material("ultraThick")
    public static let bar = Material("bar")
}
extension Material: ShapeStyle {
    public typealias Resolved = Never
    public func _apply(to shape: inout _ShapeStyle_Shape) {}
    public static func _apply(to type: inout _ShapeStyle_ShapeType) {}
    public func resolve(in environment: EnvironmentValues) -> Never { fatalError() }
    public static func _makeView<S: Shape>(view: _GraphValue<_ShapeView<S, Material>>, inputs: _ViewInputs) -> _ViewOutputs { return _ShapeView<S, Material>._makeView(view: view, inputs: inputs) }
    public func materialActiveAppearance(_ appearance: MaterialActiveAppearance) -> Material { return self }
}

public struct MaterialActiveAppearance: Sendable, Equatable {
    public init(rawValue: Int) { self.rawValue = rawValue }
    public var rawValue: Int
    init(_ r: Int) { rawValue = r }
    public static let automatic = MaterialActiveAppearance(0)
    public static let active = MaterialActiveAppearance(1)
    public static let inactive = MaterialActiveAppearance(2)
    public static let matchWindow = MaterialActiveAppearance(3)
}

public struct ShadowStyle: Equatable, Sendable {
    public var x: CGFloat
    public var y: CGFloat
    public var radius: CGFloat
    public var color: Color
    public var kind: Int
    public static func drop(color: Color = Color(.sRGBLinear, white: 0, opacity: 0.33), radius: CGFloat, x: CGFloat = 0, y: CGFloat = 0) -> ShadowStyle {
        return ShadowStyle(x: x, y: y, radius: radius, color: color, kind: 0)
    }
    public static func inner(color: Color = Color(.sRGBLinear, white: 0, opacity: 0.55), radius: CGFloat, x: CGFloat = 0, y: CGFloat = 0) -> ShadowStyle {
        return ShadowStyle(x: x, y: y, radius: radius, color: color, kind: 1)
    }
    public static func == (a: ShadowStyle, b: ShadowStyle) -> Bool {
        return a.x == b.x && a.y == b.y && a.radius == b.radius && a.color == b.color && a.kind == b.kind
    }
}

public struct ViewSpacing: Sendable {
    public var top: CGFloat
    public var leading: CGFloat
    public var bottom: CGFloat
    public var trailing: CGFloat
    public init() { top = 0; leading = 0; bottom = 0; trailing = 0 }
    public static let zero = ViewSpacing()
    public mutating func formUnion(_ other: ViewSpacing, edges: Edge.Set = .all) {
        if edges.contains(.top) { top = max(top, other.top) }
        if edges.contains(.leading) { leading = max(leading, other.leading) }
        if edges.contains(.bottom) { bottom = max(bottom, other.bottom) }
        if edges.contains(.trailing) { trailing = max(trailing, other.trailing) }
    }
    public func union(_ other: ViewSpacing, edges: Edge.Set = .all) -> ViewSpacing {
        var copy = self
        copy.formUnion(other, edges: edges)
        return copy
    }
    public func distance(to next: ViewSpacing, along axis: Axis) -> CGFloat {
        return axis == .horizontal ? max(trailing, next.leading) : max(bottom, next.top)
    }
}

public struct LayoutProperties: Sendable {
    public init() {}
    public var stackOrientation: Axis?
}

public protocol LayoutValueKey {
    associatedtype Value
    static var defaultValue: Self.Value { get }
}

public struct EllipticalGradient: View, _SwiftUIViewNode {
    public var colors: [Color]
    public var center: UnitPoint
    public var startRadiusFraction: CGFloat
    public var endRadiusFraction: CGFloat
    public var locations: [CGFloat] = []
    public init(colors: [Color], center: UnitPoint = .center, startRadiusFraction: CGFloat = 0, endRadiusFraction: CGFloat = 0.5) {
        self.colors = colors; self.center = center
        self.startRadiusFraction = startRadiusFraction; self.endRadiusFraction = endRadiusFraction
    }
    public init(gradient: Gradient, center: UnitPoint = .center, startRadiusFraction: CGFloat = 0, endRadiusFraction: CGFloat = 0.5) {
        self.colors = gradient.colors; self.center = center
        self.startRadiusFraction = startRadiusFraction; self.endRadiusFraction = endRadiusFraction
        self.locations = gradient.stops.map { $0.location }
    }
    public init(stops: [Gradient.Stop], center: UnitPoint = .center, startRadiusFraction: CGFloat = 0, endRadiusFraction: CGFloat = 0.5) {
        self.colors = stops.map { $0.color }; self.center = center
        self.startRadiusFraction = startRadiusFraction; self.endRadiusFraction = endRadiusFraction
        self.locations = stops.map { $0.location }
    }
    public var body: _ShapeView<Rectangle, EllipticalGradient> { return _ShapeView(shape: Rectangle(), style: self, fillStyle: FillStyle()) }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "EllipticalGradient", props: ["colors": colors.map { $0.hexString }.joined(separator: ","),
                                                           "center": "\(center.x),\(center.y)",
                                                           "startRadiusFraction": "\(startRadiusFraction)",
                                                           "endRadiusFraction": "\(endRadiusFraction)"])
        n.colors = colors.map { $0._cg }
        n.props["locations"] = locations.map { "\($0)" }.joined(separator: ",")
        return n
    }
}
extension EllipticalGradient: ShapeStyle {}
extension EllipticalGradient: Sendable {}

public struct ImagePaint: ShapeStyle {
    public var image: Image
    public var sourceRect: CGRect
    public var scale: CGFloat
    public init(image: Image, sourceRect: CGRect = CGRect(x: 0, y: 0, width: 1, height: 1), scale: CGFloat = 1) {
        self.image = image; self.sourceRect = sourceRect; self.scale = scale
    }
    public typealias Resolved = Never
    public func _apply(to shape: inout _ShapeStyle_Shape) {}
    public static func _apply(to type: inout _ShapeStyle_ShapeType) {}
    public func resolve(in environment: EnvironmentValues) -> Never { fatalError() }
    public static func _makeView<S: Shape>(view: _GraphValue<_ShapeView<S, ImagePaint>>, inputs: _ViewInputs) -> _ViewOutputs {
        return _ShapeView<S, ImagePaint>._makeView(view: view, inputs: inputs)
    }
}

public struct ScaledMetric<Value: BinaryFloatingPoint>: DynamicProperty {
    private var storage: _BoxValue<Value>
    public init(wrappedValue: Value, relativeTo textStyle: Font.TextStyle) { storage = _BoxValue(wrappedValue) }
    public init(wrappedValue: Value) { storage = _BoxValue(wrappedValue) }
    public var wrappedValue: Value { return storage.value }
}

// ---- KeyEquivalent / KeyboardShortcut ----

public struct KeyEquivalent: Sendable {
    public var character: Character
    public init(_ character: Character) { self.character = character }
    public static let upArrow = KeyEquivalent("\u{F700}")
    public static let downArrow = KeyEquivalent("\u{F701}")
    public static let leftArrow = KeyEquivalent("\u{F702}")
    public static let rightArrow = KeyEquivalent("\u{F703}")
    public static let escape = KeyEquivalent("\u{1B}")
    public static let delete = KeyEquivalent("\u{7F}")
    public static let deleteForward = KeyEquivalent("\u{F728}")
    public static let home = KeyEquivalent("\u{F729}")
    public static let end = KeyEquivalent("\u{F72B}")
    public static let pageUp = KeyEquivalent("\u{F72C}")
    public static let pageDown = KeyEquivalent("\u{F72D}")
    public static let clear = KeyEquivalent("\u{F739}")
    public static let tab = KeyEquivalent("\t")
    public static let space = KeyEquivalent(" ")
    public static let `return` = KeyEquivalent("\r")
}
extension KeyEquivalent: Hashable {
    public func hash(into hasher: inout Hasher) { hasher.combine(character) }
    public static func == (a: KeyEquivalent, b: KeyEquivalent) -> Bool { return a.character == b.character }
    public var hashValue: Int { return character.hashValue }
}
extension KeyEquivalent: ExpressibleByExtendedGraphemeClusterLiteral {
    public init(extendedGraphemeClusterLiteral: Character) { self.character = extendedGraphemeClusterLiteral }
    public typealias ExtendedGraphemeClusterLiteralType = Character
    public typealias UnicodeScalarLiteralType = Character
}

public struct KeyboardShortcut: Sendable {
    public struct Localization: Sendable {
        var value: Int
        init(_ v: Int) { value = v }
        public static let automatic = Localization(0)
        public static let withoutMirroring = Localization(1)
        public static let custom = Localization(2)
    }
    public var key: KeyEquivalent
    public var modifiers: EventModifiers
    public var localization: Localization
    public init(_ key: KeyEquivalent, modifiers: EventModifiers = .command) {
        self.key = key; self.modifiers = modifiers; self.localization = .automatic
    }
    public init(_ key: KeyEquivalent, modifiers: EventModifiers = .command, localization: Localization) {
        self.key = key; self.modifiers = modifiers; self.localization = localization
    }
    public static let defaultAction = KeyboardShortcut(.return, modifiers: [])
    public static let cancelAction = KeyboardShortcut(.escape, modifiers: [])
}
extension KeyboardShortcut: Hashable {
    public static func == (lhs: KeyboardShortcut, rhs: KeyboardShortcut) -> Bool {
        return lhs.key == rhs.key && lhs.modifiers == rhs.modifiers && lhs.localization.value == rhs.localization.value
    }
    public func hash(into hasher: inout Hasher) {
        hasher.combine(key); hasher.combine(modifiers.rawValue); hasher.combine(localization.value)
    }
    public var hashValue: Int { return key.hashValue }
}

// ---- Anchor ----

@frozen public struct Anchor<Value> {
    @frozen public struct Source {
        var box: Any
        public init(_ box: Any) { self.box = box }
    }
    var box: Any
    public init(_ value: Value) { self.box = value }
    public init(box: Any) { self.box = box }
    public var source: Source { return Source(box) }
}
extension Anchor: Equatable where Value: Equatable {
    public static func == (lhs: Anchor<Value>, rhs: Anchor<Value>) -> Bool {
        if let a = lhs.box as? Value, let b = rhs.box as? Value { return a == b }
        return (lhs.box as AnyObject) === (rhs.box as AnyObject)
    }
}
extension Anchor: Hashable where Value: Hashable {
    public func hash(into hasher: inout Hasher) { if let v = box as? Value { hasher.combine(v) } }
    public var hashValue: Int { return 0 }
}
extension Anchor: Sendable where Value: Sendable {}
extension Anchor.Source where Value == CGRect {
    public static var bounds: Anchor<CGRect>.Source { return Anchor<CGRect>.Source(CGRect.zero) }
    public static func rect(_ r: CGRect) -> Anchor<CGRect>.Source { return Anchor<CGRect>.Source(r) }
}

public protocol AlignmentID {
    static func defaultValue(in context: ViewDimensions) -> CGFloat
    static func _combineExplicit(childValue: CGFloat, _ n: Int, into parentValue: inout CGFloat?)
}
extension AlignmentID {
    public static func _combineExplicit(childValue: CGFloat, _ n: Int, into parentValue: inout CGFloat?) {
        if n == 0 { parentValue = childValue }
        else if let p = parentValue { parentValue = max(p, childValue) }
        else { parentValue = childValue }
    }
}
@frozen public struct AlignmentKey: Hashable, Comparable {
    var id: Int
    public init(id: Int) { self.id = id }
    public static func < (l: AlignmentKey, r: AlignmentKey) -> Bool { return l.id < r.id }
    public func hash(into hasher: inout Hasher) { hasher.combine(id) }
    public static func == (l: AlignmentKey, r: AlignmentKey) -> Bool { return l.id == r.id }
    public var hashValue: Int { return id.hashValue }
}

// ---- DynamicProperty machinery ----

public struct _GraphInputs {
    public init() {}
}
public struct _DynamicPropertyBuffer {
    public init() {}
}

extension DynamicProperty {
    public static func _makeProperty<V>(in buffer: inout _DynamicPropertyBuffer, container: _GraphValue<V>, fieldOffset: Int, inputs: inout _GraphInputs) {}
    public mutating func update() {}
    public static var _propertyBehaviors: UInt32 { return 0 }
}
extension EnvironmentKey {
    public static func _valuesEqual(_ lhs: Self.Value, _ rhs: Self.Value) -> Bool { return false }
}
extension EnvironmentKey where Self.Value: Equatable {
    public static func _valuesEqual(_ lhs: Self.Value, _ rhs: Self.Value) -> Bool { return lhs == rhs }
}

@propertyWrapper @dynamicMemberLookup public struct Bindable<Value> {
    public var wrappedValue: Value
    public init(wrappedValue: Value) { self.wrappedValue = wrappedValue }
    public init(_ value: Value) { self.wrappedValue = value }
    public static subscript<EnclosingSelf: AnyObject>(
        _enclosingInstance instance: EnclosingSelf,
        wrapped wrappedKeyPath: ReferenceWritableKeyPath<EnclosingSelf, Value>,
        storage storageKeyPath: ReferenceWritableKeyPath<EnclosingSelf, Bindable<Value>>
    ) -> Value {
        get { return instance[keyPath: storageKeyPath].wrappedValue }
        set { instance[keyPath: storageKeyPath].wrappedValue = newValue }
    }
    public subscript<Subject>(dynamicMember keyPath: ReferenceWritableKeyPath<Value, Subject>) -> Binding<Subject> {
        let object = wrappedValue
        return Binding(get: { object[keyPath: keyPath] }, set: { object[keyPath: keyPath] = $0 })
    }
}

// ---- Shapes: RectangleCornerRadii / UnevenRoundedRectangle / transformed shapes ----

@frozen public struct RectangleCornerRadii: Equatable, Animatable {
    @usableFromInline var topLeft: CGFloat
    @usableFromInline var topRight: CGFloat
    @usableFromInline var bottomRight: CGFloat
    @usableFromInline var bottomLeft: CGFloat
    @_alwaysEmitIntoClient public var topLeading: CGFloat {
        get { topLeft }
        set { topLeft = newValue }
    }
    @_alwaysEmitIntoClient public var bottomLeading: CGFloat {
        get { bottomLeft }
        set { bottomLeft = newValue }
    }
    @_alwaysEmitIntoClient public var bottomTrailing: CGFloat {
        get { bottomRight }
        set { bottomRight = newValue }
    }
    @_alwaysEmitIntoClient public var topTrailing: CGFloat {
        get { topRight }
        set { topRight = newValue }
    }
    @_alwaysEmitIntoClient public init(topLeading: CGFloat = 0, bottomLeading: CGFloat = 0, bottomTrailing: CGFloat = 0, topTrailing: CGFloat = 0) {
        topLeft = topLeading; topRight = topTrailing; bottomRight = bottomTrailing; bottomLeft = bottomLeading
    }
    public typealias AnimatableData = AnimatablePair<CGFloat, AnimatablePair<CGFloat, AnimatablePair<CGFloat, CGFloat>>>
    public var animatableData: AnimatableData {
        get { AnimatablePair(topLeft, AnimatablePair(topRight, AnimatablePair(bottomRight, bottomLeft))) }
        set {
            topLeft = newValue.first
            topRight = newValue.second.first
            bottomRight = newValue.second.second.first
            bottomLeft = newValue.second.second.second
        }
    }
    public static func == (a: RectangleCornerRadii, b: RectangleCornerRadii) -> Bool {
        return a.topLeft == b.topLeft && a.topRight == b.topRight && a.bottomRight == b.bottomRight && a.bottomLeft == b.bottomLeft
    }
}
extension RectangleCornerRadii: Sendable {}

@frozen public struct UnevenRoundedRectangle: Shape {
    public typealias Body = _ShapeView<UnevenRoundedRectangle, ForegroundStyle>
    public var cornerRadii: RectangleCornerRadii
    public var style: RoundedCornerStyle
    @inlinable public init(cornerRadii: RectangleCornerRadii, style: RoundedCornerStyle = .continuous) {
        self.cornerRadii = cornerRadii; self.style = style
    }
    @_alwaysEmitIntoClient public init(topLeadingRadius: CGFloat = 0, bottomLeadingRadius: CGFloat = 0, bottomTrailingRadius: CGFloat = 0, topTrailingRadius: CGFloat = 0, style: RoundedCornerStyle = .continuous) {
        self.init(cornerRadii: .init(topLeading: topLeadingRadius, bottomLeading: bottomLeadingRadius, bottomTrailing: bottomTrailingRadius, topTrailing: topTrailingRadius), style: style)
    }
    public var topLeadingRadius: CGFloat {
        get { return cornerRadii.topLeading }
        set { cornerRadii.topLeading = newValue }
    }
    public var bottomLeadingRadius: CGFloat {
        get { return cornerRadii.bottomLeading }
        set { cornerRadii.bottomLeading = newValue }
    }
    public var bottomTrailingRadius: CGFloat {
        get { return cornerRadii.bottomTrailing }
        set { cornerRadii.bottomTrailing = newValue }
    }
    public var topTrailingRadius: CGFloat {
        get { return cornerRadii.topTrailing }
        set { cornerRadii.topTrailing = newValue }
    }
    public func path(in rect: CGRect) -> Path {
        var p = Path()
        p.addRoundedRect(in: rect, cornerSize: CGSize(width: max(cornerRadii.topLeading, cornerRadii.topTrailing, cornerRadii.bottomLeading, cornerRadii.bottomTrailing),
                                                       height: max(cornerRadii.topLeading, cornerRadii.topTrailing, cornerRadii.bottomLeading, cornerRadii.bottomTrailing)), style: style)
        return p
    }
    public var animatableData: RectangleCornerRadii.AnimatableData {
        get { return cornerRadii.animatableData }
        set { cornerRadii.animatableData = newValue }
    }
}

@frozen public struct ContainerRelativeShape: Shape {
    public typealias Body = _ShapeView<ContainerRelativeShape, ForegroundStyle>
    @inlinable public init() {}
    public func path(in rect: CGRect) -> Path {
        var p = Path()
        p.addRoundedRect(in: rect, cornerSize: CGSize(width: 8, height: 8))
        return p
    }
    public typealias AnimatableData = EmptyAnimatableData
}

@frozen public struct OffsetShape<Content: Shape>: Shape {
    public var shape: Content
    public var offset: CGSize
    @inlinable public init(shape: Content, offset: CGSize) { self.shape = shape; self.offset = offset }
    public func path(in rect: CGRect) -> Path {
        return shape.path(in: rect).applying(CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: offset.width, ty: offset.height))
    }
    public static var role: ShapeRole { return Content.role }
    public var layoutDirectionBehavior: LayoutDirectionBehavior { return shape.layoutDirectionBehavior }
    public typealias AnimatableData = AnimatablePair<Content.AnimatableData, CGSize.AnimatableData>
    public var animatableData: AnimatableData {
        get { AnimatablePair(shape.animatableData, offset.animatableData) }
        set { shape.animatableData = newValue.first; offset.animatableData = newValue.second }
    }
}
extension OffsetShape: InsettableShape where Content: InsettableShape {
    @inlinable public func inset(by amount: CGFloat) -> OffsetShape<Content.InsetShape> {
        return OffsetShape<Content.InsetShape>(shape: shape.inset(by: amount), offset: offset)
    }
    public typealias InsetShape = OffsetShape<Content.InsetShape>
}

@frozen public struct ScaledShape<Content: Shape>: Shape {
    public var shape: Content
    public var scale: CGSize
    public var anchor: UnitPoint
    @inlinable public init(shape: Content, scale: CGSize, anchor: UnitPoint = .center) {
        self.shape = shape; self.scale = scale; self.anchor = anchor
    }
    public func path(in rect: CGRect) -> Path {
        let ax = rect.minX + rect.width * anchor.x
        let ay = rect.minY + rect.height * anchor.y
        let t0 = CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: ax, ty: ay)
        let t1 = t0.scaledBy(x: scale.width, y: scale.height)
        let t = t1.translatedBy(x: -ax, y: -ay)
        return shape.path(in: rect).applying(t)
    }
    public static var role: ShapeRole { return Content.role }
    public var layoutDirectionBehavior: LayoutDirectionBehavior { return shape.layoutDirectionBehavior }
    public typealias AnimatableData = AnimatablePair<Content.AnimatableData, AnimatablePair<CGSize.AnimatableData, UnitPoint.AnimatableData>>
    public var animatableData: AnimatableData {
        get { AnimatablePair(shape.animatableData, AnimatablePair(scale.animatableData, anchor.animatableData)) }
        set {
            shape.animatableData = newValue.first
            scale.animatableData = newValue.second.first
            anchor.animatableData = newValue.second.second
        }
    }
}

@frozen public struct RotatedShape<Content: Shape>: Shape {
    public var shape: Content
    public var angle: Angle
    public var anchor: UnitPoint
    @inlinable public init(shape: Content, angle: Angle, anchor: UnitPoint = .center) {
        self.shape = shape; self.angle = angle; self.anchor = anchor
    }
    public func path(in rect: CGRect) -> Path {
        let ax = rect.minX + rect.width * anchor.x
        let ay = rect.minY + rect.height * anchor.y
        let t0 = CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: ax, ty: ay)
        let t1 = t0._swRotated(by: CGFloat(angle.radians))
        let t = t1.translatedBy(x: -ax, y: -ay)
        return shape.path(in: rect).applying(t)
    }
    public static var role: ShapeRole { return Content.role }
    public var layoutDirectionBehavior: LayoutDirectionBehavior { return shape.layoutDirectionBehavior }
    public typealias AnimatableData = AnimatablePair<Content.AnimatableData, AnimatablePair<Angle.AnimatableData, UnitPoint.AnimatableData>>
    public var animatableData: AnimatableData {
        get { AnimatablePair(shape.animatableData, AnimatablePair(angle.animatableData, anchor.animatableData)) }
        set {
            shape.animatableData = newValue.first
            angle.animatableData = newValue.second.first
            anchor.animatableData = newValue.second.second
        }
    }
}
extension RotatedShape: InsettableShape where Content: InsettableShape {
    @inlinable public func inset(by amount: CGFloat) -> RotatedShape<Content.InsetShape> {
        return RotatedShape<Content.InsetShape>(shape: shape.inset(by: amount), angle: angle, anchor: anchor)
    }
    public typealias InsetShape = RotatedShape<Content.InsetShape>
}

@frozen public struct TransformedShape<Content: Shape>: Shape {
    public var shape: Content
    public var transform: CGAffineTransform
    @inlinable public init(shape: Content, transform: CGAffineTransform) {
        self.shape = shape; self.transform = transform
    }
    public func path(in rect: CGRect) -> Path {
        return shape.path(in: rect).applying(transform)
    }
    public static var role: ShapeRole { return Content.role }
    public var layoutDirectionBehavior: LayoutDirectionBehavior { return shape.layoutDirectionBehavior }
    public typealias AnimatableData = Content.AnimatableData
    public var animatableData: AnimatableData {
        get { return shape.animatableData }
        set { shape.animatableData = newValue }
    }
}

// Shape style primitives -------------------------------------------------

public struct _ShapeStyle_Shape {}
public struct _ShapeStyle_ShapeType {}

extension Never: ShapeStyle {
    public typealias Resolved = Never
}

@frozen public struct ForegroundStyle: ShapeStyle {
    @inlinable public init() {}
    public typealias Resolved = Never
    public func _apply(to shape: inout _ShapeStyle_Shape) {}
    public static func _apply(to type: inout _ShapeStyle_ShapeType) {}
    public func resolve(in environment: EnvironmentValues) -> Never { fatalError() }
    public static func _makeView<S: Shape>(view: _GraphValue<_ShapeView<S, ForegroundStyle>>, inputs: _ViewInputs) -> _ViewOutputs {
        return _ShapeView<S, ForegroundStyle>._makeView(view: view, inputs: inputs)
    }
}

@frozen public struct BackgroundStyle: ShapeStyle {
    @inlinable public init() {}
    public typealias Resolved = Never
    public func _apply(to shape: inout _ShapeStyle_Shape) {}
    public static func _apply(to type: inout _ShapeStyle_ShapeType) {}
    public func resolve(in environment: EnvironmentValues) -> Never { fatalError() }
    public static func _makeView<S: Shape>(view: _GraphValue<_ShapeView<S, BackgroundStyle>>, inputs: _ViewInputs) -> _ViewOutputs {
        return _ShapeView<S, BackgroundStyle>._makeView(view: view, inputs: inputs)
    }
}

public struct TintShapeStyle: ShapeStyle {
    public init() {}
    public typealias Resolved = Never
    public func _apply(to shape: inout _ShapeStyle_Shape) {}
    public static func _apply(to type: inout _ShapeStyle_ShapeType) {}
    public func resolve(in environment: EnvironmentValues) -> Never { fatalError() }
}

public struct SelectionShapeStyle: ShapeStyle {
    public init() {}
    public typealias Resolved = Never
    public func _apply(to shape: inout _ShapeStyle_Shape) {}
    public static func _apply(to type: inout _ShapeStyle_ShapeType) {}
    public func resolve(in environment: EnvironmentValues) -> Never { fatalError() }
}

public struct SeparatorShapeStyle: ShapeStyle {
    public init() {}
    public typealias Resolved = Never
    public func _apply(to shape: inout _ShapeStyle_Shape) {}
    public static func _apply(to type: inout _ShapeStyle_ShapeType) {}
    public func resolve(in environment: EnvironmentValues) -> Never { fatalError() }
    public static func _makeView<S: Shape>(view: _GraphValue<_ShapeView<S, SeparatorShapeStyle>>, inputs: _ViewInputs) -> _ViewOutputs {
        return _ShapeView<S, SeparatorShapeStyle>._makeView(view: view, inputs: inputs)
    }
}

@frozen public struct FillShapeStyle: ShapeStyle {
    @_alwaysEmitIntoClient public init() {}
    public typealias Resolved = Never
    public func _apply(to shape: inout _ShapeStyle_Shape) {}
    public static func _apply(to type: inout _ShapeStyle_ShapeType) {}
    public func resolve(in environment: EnvironmentValues) -> Never { fatalError() }
}

@frozen public struct LinkShapeStyle: ShapeStyle {
    public init() {}
    public typealias Resolved = Never
    public func _apply(to shape: inout _ShapeStyle_Shape) {}
    public static func _apply(to type: inout _ShapeStyle_ShapeType) {}
    public func resolve(in environment: EnvironmentValues) -> Never { fatalError() }
}

@frozen public struct PlaceholderTextShapeStyle: ShapeStyle {
    @_alwaysEmitIntoClient public init() {}
    public typealias Resolved = Never
    public func _apply(to shape: inout _ShapeStyle_Shape) {}
    public static func _apply(to type: inout _ShapeStyle_ShapeType) {}
    public func resolve(in environment: EnvironmentValues) -> Never { fatalError() }
}

@frozen public struct HierarchicalShapeStyle: ShapeStyle {
    var id: UInt32
    public init(id: UInt32) { self.id = id }
    public static let primary = HierarchicalShapeStyle(id: 0)
    public static let secondary = HierarchicalShapeStyle(id: 1)
    public static let tertiary = HierarchicalShapeStyle(id: 2)
    public static let quaternary = HierarchicalShapeStyle(id: 3)
    public typealias Resolved = Never
    public func _apply(to shape: inout _ShapeStyle_Shape) {}
    public static func _apply(to type: inout _ShapeStyle_ShapeType) {}
    public func resolve(in environment: EnvironmentValues) -> Never { fatalError() }
}
extension HierarchicalShapeStyle {
    public static let quinary = HierarchicalShapeStyle(id: 4)
}

@frozen public struct AnyShapeStyle: ShapeStyle {
    var style: Any
    public init<S: ShapeStyle>(_ style: S) { self.style = style }
    public typealias Resolved = Never
    public func _apply(to shape: inout _ShapeStyle_Shape) {}
    public static func _apply(to type: inout _ShapeStyle_ShapeType) {}
    public func resolve(in environment: EnvironmentValues) -> Never { fatalError() }
}

@frozen public struct AnyGradient: Hashable, ShapeStyle, Sendable {
    var gradient: Gradient
    public init(_ gradient: Gradient) { self.gradient = gradient }
    public typealias Resolved = Never
    public func _apply(to shape: inout _ShapeStyle_Shape) {}
    public func hash(into hasher: inout Hasher) { hasher.combine(gradient) }
    public static func == (lhs: AnyGradient, rhs: AnyGradient) -> Bool { return lhs.gradient == rhs.gradient }
    public var hashValue: Int { return gradient.hashValue }
    public func colorSpace(_ space: Gradient.ColorSpace) -> AnyGradient { return self }
}

// ShapeStyle factories (Apple's `where Self == ...` overloads)
extension ShapeStyle where Self == LinearGradient {
    @_alwaysEmitIntoClient public static func linearGradient(_ gradient: Gradient, startPoint: UnitPoint, endPoint: UnitPoint) -> LinearGradient {
        return LinearGradient(gradient: gradient, startPoint: startPoint, endPoint: endPoint)
    }
    @_alwaysEmitIntoClient public static func linearGradient(colors: [Color], startPoint: UnitPoint, endPoint: UnitPoint) -> LinearGradient {
        return LinearGradient(colors: colors, startPoint: startPoint, endPoint: endPoint)
    }
    @_alwaysEmitIntoClient public static func linearGradient(stops: [Gradient.Stop], startPoint: UnitPoint, endPoint: UnitPoint) -> LinearGradient {
        return LinearGradient(stops: stops, startPoint: startPoint, endPoint: endPoint)
    }
}
extension ShapeStyle where Self == RadialGradient {
    @_alwaysEmitIntoClient public static func radialGradient(_ gradient: Gradient, center: UnitPoint, startRadius: CGFloat, endRadius: CGFloat) -> RadialGradient {
        return RadialGradient(gradient: gradient, center: center, startRadius: startRadius, endRadius: endRadius)
    }
    @_alwaysEmitIntoClient public static func radialGradient(colors: [Color], center: UnitPoint, startRadius: CGFloat, endRadius: CGFloat) -> RadialGradient {
        return RadialGradient(colors: colors, center: center, startRadius: startRadius, endRadius: endRadius)
    }
    @_alwaysEmitIntoClient public static func radialGradient(stops: [Gradient.Stop], center: UnitPoint, startRadius: CGFloat, endRadius: CGFloat) -> RadialGradient {
        return RadialGradient(colors: stops.map { $0.color }, center: center, startRadius: startRadius, endRadius: endRadius)
    }
}
extension ShapeStyle where Self == EllipticalGradient {
    @_alwaysEmitIntoClient public static func ellipticalGradient(_ gradient: Gradient, center: UnitPoint = .center, startRadiusFraction: CGFloat = 0, endRadiusFraction: CGFloat = 0.5) -> EllipticalGradient {
        return EllipticalGradient(gradient: gradient, center: center, startRadiusFraction: startRadiusFraction, endRadiusFraction: endRadiusFraction)
    }
    @_alwaysEmitIntoClient public static func ellipticalGradient(colors: [Color], center: UnitPoint = .center, startRadiusFraction: CGFloat = 0, endRadiusFraction: CGFloat = 0.5) -> EllipticalGradient {
        return EllipticalGradient(colors: colors, center: center, startRadiusFraction: startRadiusFraction, endRadiusFraction: endRadiusFraction)
    }
    @_alwaysEmitIntoClient public static func ellipticalGradient(stops: [Gradient.Stop], center: UnitPoint = .center, startRadiusFraction: CGFloat = 0, endRadiusFraction: CGFloat = 0.5) -> EllipticalGradient {
        return EllipticalGradient(stops: stops, center: center, startRadiusFraction: startRadiusFraction, endRadiusFraction: endRadiusFraction)
    }
}
extension ShapeStyle where Self == AngularGradient {
    @_alwaysEmitIntoClient public static func angularGradient(_ gradient: Gradient, center: UnitPoint, startAngle: Angle, endAngle: Angle) -> AngularGradient {
        return AngularGradient(colors: gradient.colors, center: center, startAngle: CGFloat(startAngle.radians), endAngle: CGFloat(endAngle.radians))
    }
    @_alwaysEmitIntoClient public static func angularGradient(colors: [Color], center: UnitPoint, startAngle: Angle, endAngle: Angle) -> AngularGradient {
        return AngularGradient(colors: colors, center: center, startAngle: CGFloat(startAngle.radians), endAngle: CGFloat(endAngle.radians))
    }
    @_alwaysEmitIntoClient public static func angularGradient(stops: [Gradient.Stop], center: UnitPoint, startAngle: Angle, endAngle: Angle) -> AngularGradient {
        return AngularGradient(colors: stops.map { $0.color }, center: center, startAngle: CGFloat(startAngle.radians), endAngle: CGFloat(endAngle.radians))
    }
    @_alwaysEmitIntoClient public static func conicGradient(_ gradient: Gradient, center: UnitPoint = .center, angle: Angle = .zero) -> AngularGradient {
        return AngularGradient(colors: gradient.colors, center: center, startAngle: CGFloat(angle.radians), endAngle: CGFloat(angle.radians) + 6.283185307179586)
    }
    @_alwaysEmitIntoClient public static func conicGradient(colors: [Color], center: UnitPoint = .center, angle: Angle = .zero) -> AngularGradient {
        return AngularGradient(colors: colors, center: center, startAngle: CGFloat(angle.radians), endAngle: CGFloat(angle.radians) + 6.283185307179586)
    }
    @_alwaysEmitIntoClient public static func conicGradient(stops: [Gradient.Stop], center: UnitPoint = .center, angle: Angle = .zero) -> AngularGradient {
        return AngularGradient(colors: stops.map { $0.color }, center: center, startAngle: CGFloat(angle.radians), endAngle: CGFloat(angle.radians) + 6.283185307179586)
    }
}
extension ShapeStyle where Self == ImagePaint {
    @_alwaysEmitIntoClient public static func image(_ image: Image, sourceRect: CGRect = CGRect(x: 0, y: 0, width: 1, height: 1), scale: CGFloat = 1) -> ImagePaint {
        return ImagePaint(image: image, sourceRect: sourceRect, scale: scale)
    }
}
extension ShapeStyle where Self == FillShapeStyle {
    @_alwaysEmitIntoClient public static var fill: FillShapeStyle { return FillShapeStyle() }
}
extension ShapeStyle where Self == PlaceholderTextShapeStyle {
    @_alwaysEmitIntoClient public static var placeholder: PlaceholderTextShapeStyle { return PlaceholderTextShapeStyle() }
}
extension ShapeStyle where Self == LinkShapeStyle {
    @_alwaysEmitIntoClient public static var link: LinkShapeStyle { return LinkShapeStyle() }
}
extension ShapeStyle where Self == TintShapeStyle {
    @_alwaysEmitIntoClient public static var tint: TintShapeStyle { return TintShapeStyle() }
}
extension ShapeStyle where Self == BackgroundStyle {
    @_alwaysEmitIntoClient public static var background: BackgroundStyle { return BackgroundStyle() }
}
extension ShapeStyle where Self == ForegroundStyle {
    @_alwaysEmitIntoClient public static var foreground: ForegroundStyle { return ForegroundStyle() }
}
extension ShapeStyle where Self == SeparatorShapeStyle {
    @_alwaysEmitIntoClient public static var separator: SeparatorShapeStyle { return SeparatorShapeStyle() }
}
extension ShapeStyle where Self == SelectionShapeStyle {
    @_alwaysEmitIntoClient public static var selection: SelectionShapeStyle { return SelectionShapeStyle() }
}

extension ShapeStyle where Self == Material {
    @_alwaysEmitIntoClient public static var regularMaterial: Material { return .regular }
    @_alwaysEmitIntoClient public static var thickMaterial: Material { return .thick }
    @_alwaysEmitIntoClient public static var thinMaterial: Material { return .thin }
    @_alwaysEmitIntoClient public static var ultraThinMaterial: Material { return .ultraThin }
    @_alwaysEmitIntoClient public static var ultraThickMaterial: Material { return .ultraThick }
    @_alwaysEmitIntoClient public static var bar: Material { return .bar }
}
extension ShapeStyle where Self == HierarchicalShapeStyle {
    @_alwaysEmitIntoClient public static var primary: HierarchicalShapeStyle { return .primary }
    @_alwaysEmitIntoClient public static var secondary: HierarchicalShapeStyle { return .secondary }
    @_alwaysEmitIntoClient public static var tertiary: HierarchicalShapeStyle { return .tertiary }
    @_alwaysEmitIntoClient public static var quaternary: HierarchicalShapeStyle { return .quaternary }
    @_alwaysEmitIntoClient public static var quinary: HierarchicalShapeStyle { return .quinary }
}
extension ShapeStyle {
    @_alwaysEmitIntoClient public var secondary: some ShapeStyle { return HierarchicalShapeStyleModifier(base: self, level: 1) }
    @_alwaysEmitIntoClient public var tertiary: some ShapeStyle { return HierarchicalShapeStyleModifier(base: self, level: 2) }
    @_alwaysEmitIntoClient public var quaternary: some ShapeStyle { return HierarchicalShapeStyleModifier(base: self, level: 3) }
    @_alwaysEmitIntoClient public var quinary: some ShapeStyle { return HierarchicalShapeStyleModifier(base: self, level: 4) }
}
extension ShapeStyle where Self == Color {
    @_alwaysEmitIntoClient public static var red: Color { return Color.red }
    @_alwaysEmitIntoClient public static var orange: Color { return Color.orange }
    @_alwaysEmitIntoClient public static var yellow: Color { return Color.yellow }
    @_alwaysEmitIntoClient public static var green: Color { return Color.green }
    @_alwaysEmitIntoClient public static var mint: Color { return Color.mint }
    @_alwaysEmitIntoClient public static var teal: Color { return Color.teal }
    @_alwaysEmitIntoClient public static var cyan: Color { return Color.cyan }
    @_alwaysEmitIntoClient public static var blue: Color { return Color.blue }
    @_alwaysEmitIntoClient public static var indigo: Color { return Color.indigo }
    @_alwaysEmitIntoClient public static var purple: Color { return Color.purple }
    @_alwaysEmitIntoClient public static var pink: Color { return Color.pink }
    @_alwaysEmitIntoClient public static var brown: Color { return Color.brown }
    @_alwaysEmitIntoClient public static var white: Color { return Color.white }
    @_alwaysEmitIntoClient public static var gray: Color { return Color.gray }
    @_alwaysEmitIntoClient public static var black: Color { return Color.black }
    @_alwaysEmitIntoClient public static var clear: Color { return Color.clear }
}
// P27.3a: Environment / Scene / Presentation support value types & actions.

public struct SymbolRenderingMode: Hashable, Sendable {
    var rawValue: Int
    public init(rawValue: Int = 0) { self.rawValue = rawValue }
    public static let monochrome = SymbolRenderingMode(rawValue: 0)
    public static let multicolor = SymbolRenderingMode(rawValue: 1)
    public static let hierarchical = SymbolRenderingMode(rawValue: 2)
    public static let palette = SymbolRenderingMode(rawValue: 3)
}

public struct SymbolVariants: Hashable, Sendable {
    var rawValue: String
    init(_ r: String) { rawValue = r }
    public static let none = SymbolVariants("none")
    public static let fill = SymbolVariants("fill")
    public static let slash = SymbolVariants("slash")
    public static let circle = SymbolVariants("circle")
    public static let square = SymbolVariants("square")
    public static let rectangle = SymbolVariants("rectangle")
    public static func circle(_ v: SymbolVariants) -> SymbolVariants { return .circle }
    public static func fill(_ v: SymbolVariants) -> SymbolVariants { return .fill }
    public func contains(_ v: SymbolVariants) -> Bool { return self == v }
}

public struct BackgroundProminence: Hashable, Sendable {
    public init(rawValue: Int) { self.rawValue = rawValue }
    var rawValue: Int
    init(_ r: Int) { rawValue = r }
    public static let standard = BackgroundProminence(0)
    public static let increased = BackgroundProminence(1)
}

public struct MenuOrder: Hashable, Sendable {
    var rawValue: Int
    public init(rawValue: Int = 0) { self.rawValue = rawValue }
    public static let automatic = MenuOrder(rawValue: 0)
    public static let fixed = MenuOrder(rawValue: 1)
    public static let priority = MenuOrder(rawValue: 2)
}

public struct SpringLoadingBehavior: Hashable, Sendable {
    public init(rawValue: Int) { self.rawValue = rawValue }
    var rawValue: Int
    init(_ r: Int) { rawValue = r }
    public static let automatic = SpringLoadingBehavior(0)
    public static let enabled = SpringLoadingBehavior(1)
    public static let disabled = SpringLoadingBehavior(2)
}

public struct TabBarPlacement: Hashable, Sendable {
    var rawValue: Int
    public init(rawValue: Int = 0) { self.rawValue = rawValue }
    public static let automatic = TabBarPlacement(rawValue: 0)
    public static let sidebar = TabBarPlacement(rawValue: 1)
    public static let top = TabBarPlacement(rawValue: 2)
    public static let bottom = TabBarPlacement(rawValue: 3)
}

public enum ScenePhase: Hashable, Comparable, Sendable {
    case active, inactive, background
}

public struct PresentationMode {
    var isPresentedBinding: Binding<Bool>
    public init(isPresented: Binding<Bool>) { self.isPresentedBinding = isPresented }
    public var isPresented: Bool { return isPresentedBinding.wrappedValue }
    public mutating func dismiss() { isPresentedBinding.wrappedValue = false }
}

public struct PushWindowAction {
    public init() {}
    public func callAsFunction<ID>(id: ID) {}
    public func callAsFunction<D>(value: D) {}
}

public struct RefreshAction {
    public init() {}
    public func callAsFunction() async {}
}

public enum SidebarRowSize: Hashable, Sendable {
    case small, medium, large
}

public struct ScrollIndicatorVisibility: Hashable, Sendable {
    var rawValue: Int
    public init(rawValue: Int = 0) { self.rawValue = rawValue }
    public static let automatic = ScrollIndicatorVisibility(rawValue: 0)
    public static let visible = ScrollIndicatorVisibility(rawValue: 1)
    public static let hidden = ScrollIndicatorVisibility(rawValue: 2)
    public static let never = ScrollIndicatorVisibility(rawValue: 3)
}

public struct ScrollDismissesKeyboardMode: Hashable, Sendable {
    var rawValue: Int
    public init(rawValue: Int = 0) { self.rawValue = rawValue }
    public static let automatic = ScrollDismissesKeyboardMode(rawValue: 0)
    public static let immediately = ScrollDismissesKeyboardMode(rawValue: 1)
    public static let interactively = ScrollDismissesKeyboardMode(rawValue: 2)
    public static let never = ScrollDismissesKeyboardMode(rawValue: 3)
}

public struct ScrollBounceBehavior: Hashable, Sendable {
    var rawValue: Int
    public init(rawValue: Int = 0) { self.rawValue = rawValue }
    public static let automatic = ScrollBounceBehavior(rawValue: 0)
    public static let always = ScrollBounceBehavior(rawValue: 1)
    public static let basedOnSize = ScrollBounceBehavior(rawValue: 2)
}

public struct DismissSearchAction {
    public init() {}
    public func callAsFunction() {}
}

public struct SearchSuggestionsPlacement: Hashable, Sendable {
    public init(rawValue: Int) { self.rawValue = rawValue }
    var rawValue: Int
    init(_ r: Int) { rawValue = r }
    public static let automatic = SearchSuggestionsPlacement(0)
    public static let content = SearchSuggestionsPlacement(1)
    public static let menu = SearchSuggestionsPlacement(2)
}

public struct DocumentConfiguration {
    public var fileURL: URL?
    public var isEditable: Bool = true
    public init(fileURL: URL? = nil) { self.fileURL = fileURL }
}

public struct OpenSettingsAction {
    public init() {}
    public func callAsFunction() {}
}

public struct ResetFocusAction {
    public init() {}
    public func callAsFunction() async {}
}

public struct PencilPreferredAction: Hashable, Sendable {
    var rawValue: Int
    public init(rawValue: Int = 0) { self.rawValue = rawValue }
    public static let ignore = PencilPreferredAction(rawValue: 0)
    public static let switchEraser = PencilPreferredAction(rawValue: 1)
    public static let switchPrevious = PencilPreferredAction(rawValue: 2)
    public static let showColorPalette = PencilPreferredAction(rawValue: 3)
    public static let showInkAttributes = PencilPreferredAction(rawValue: 4)
    public static let showContextualPalette = PencilPreferredAction(rawValue: 5)
    public static let runSystemShortcut = PencilPreferredAction(rawValue: 6)
}

public enum TextSelectionAffinity: Hashable, Sendable {
    case automatic
    case upstream
    case downstream
}

public struct ToolbarLabelStyle: Hashable, Sendable {
    public init(rawValue: Int) { self.rawValue = rawValue }
    var rawValue: Int
    init(_ r: Int) { rawValue = r }
    public static let automatic = ToolbarLabelStyle(0)
    public static let iconOnly = ToolbarLabelStyle(1)
    public static let titleAndIcon = ToolbarLabelStyle(2)
    public static let titleOnly = ToolbarLabelStyle(3)
}

public struct DismissWindowAction {
    public init() {}
    public func callAsFunction<ID>(id: ID) {}
    public func callAsFunction<D>(value: D) {}
}

public struct RenameAction {
    public init() {}
    public func callAsFunction() {}
}

public struct BadgeProminence: Hashable, Sendable {
    public init(rawValue: Int) { self.rawValue = rawValue }
    var rawValue: Int
    init(_ r: Int) { rawValue = r }
    public static let standard = BadgeProminence(0)
    public static let increased = BadgeProminence(1)
}

public struct NewDocumentAction {
    public init() {}
    public func callAsFunction<D>(_ documentType: D.Type, _ newDocument: @autoclosure () -> D) {}
}

public struct OpenDocumentAction {
    public init() {}
    public func callAsFunction<D>(_ documentType: D.Type, _ openDocument: @escaping (URL, Bool) -> Void) {}
}

// Small enums used by modifiers.
public struct SubmitLabel: Hashable, Sendable {
    public init(rawValue: Int) { self.rawValue = rawValue }
    var rawValue: Int
    init(_ r: Int) { rawValue = r }
    public static let done = SubmitLabel(0)
    public static let go = SubmitLabel(1)
    public static let send = SubmitLabel(2)
    public static let join = SubmitLabel(3)
    public static let route = SubmitLabel(4)
    public static let search = SubmitLabel(5)
    public static let `return` = SubmitLabel(6)
    public static let next = SubmitLabel(7)
    public static let `continue` = SubmitLabel(8)
}

public struct SubmitTriggers: OptionSet, Sendable {
    public let rawValue: SubmitTriggers.RawValue
    public init(rawValue: Int) { self.rawValue = rawValue }
    public static let text = SubmitTriggers(rawValue: 1 << 0)
    public static let search = SubmitTriggers(rawValue: 1 << 1)
    public typealias RawValue = Int
}

public enum EditMode: Hashable, Sendable {
    case inactive, active, transient
}


public struct GestureMask: OptionSet, Sendable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public static let none = GestureMask(rawValue: 0)
    public static let gesture = GestureMask(rawValue: 1 << 0)
    public static let subviews = GestureMask(rawValue: 1 << 1)
    public static let all: GestureMask = [.gesture, .subviews]
}

public enum CoordinateSpace: Hashable, Sendable {
    case global, local, named(AnyHashable)
}

public protocol CoordinateSpaceProtocol {
    var coordinateSpace: CoordinateSpace { get }
}
extension CoordinateSpace: CoordinateSpaceProtocol {
    public var coordinateSpace: CoordinateSpace { return self }
}
public struct GlobalCoordinateSpace: Hashable, Sendable, CoordinateSpaceProtocol {
    public init() {}
    public var coordinateSpace: CoordinateSpace { return .global }
}
public struct LocalCoordinateSpace: Hashable, Sendable, CoordinateSpaceProtocol {
    public init() {}
    public var coordinateSpace: CoordinateSpace { return .local }
}
public struct NamedCoordinateSpace: Hashable, Sendable, CoordinateSpaceProtocol {
    public var name: AnyHashable
    public init(name: AnyHashable) { self.name = name }
    public var coordinateSpace: CoordinateSpace { return .named(name) }
}
extension CoordinateSpaceProtocol where Self == GlobalCoordinateSpace {
    public static var global: GlobalCoordinateSpace { return GlobalCoordinateSpace() }
}
extension CoordinateSpaceProtocol where Self == LocalCoordinateSpace {
    public static var local: LocalCoordinateSpace { return LocalCoordinateSpace() }
}
extension CoordinateSpaceProtocol where Self == NamedCoordinateSpace {
    public static func named(_ name: some Hashable) -> NamedCoordinateSpace { return NamedCoordinateSpace(name: AnyHashable(name)) }
}

// Transaction support for AnimationContext/AnimationState.
public protocol AnimationStateKey {
    associatedtype Value
    static var defaultValue: Self.Value { get }
}
public struct AnimationState<Value: VectorArithmetic>: Sendable {
    var values: [ObjectIdentifier: Any] = [:]
    public init() {}
    public subscript<K: AnimationStateKey>(key: K.Type) -> K.Value {
        get { return values[ObjectIdentifier(K.self)] as? K.Value ?? K.defaultValue }
        set { values[ObjectIdentifier(K.self)] = newValue }
    }
}
public struct AnimationContext<Value: VectorArithmetic>: Sendable {
    public var state: AnimationState<Value> = AnimationState()
    public var isLogicallyComplete: Bool = false
    public var environment: EnvironmentValues { return EnvironmentValues.current }
    public init() {}
    public func withState<T: VectorArithmetic>(_ state: AnimationState<T>) -> AnimationContext<T> {
        var c = AnimationContext<T>()
        c.state = state
        return c
    }
}

// Focused values plumbing.
public protocol FocusedValueKey {
    associatedtype Value
}
public struct FocusedValues {
    var values: [ObjectIdentifier: Any] = [:]
    public init() {}
    public subscript<Key: FocusedValueKey>(key: Key.Type) -> Key.Value? {
        get { return values[ObjectIdentifier(key)] as? Key.Value }
        set { values[ObjectIdentifier(key)] = newValue }
    }
}
public struct _PreferenceValue<Key: PreferenceKey> {
    public let value: Key.Value
}
extension PreferenceKey {
    public static var _includesRemovedValues: Bool { return false }
    public static var _isReadableByHost: Bool { return false }
    @inlinable public static func _delay<T: View>(_ transform: @escaping (_PreferenceValue<Self>) -> T) -> some View { return EmptyView() }
}

// Focus / keyboard types.
public struct FocusInteractions: OptionSet, Sendable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }
    public static let automatic = FocusInteractions(rawValue: 1 << 0)
    public static let activate = FocusInteractions(rawValue: 1 << 1)
    public static let edit = FocusInteractions(rawValue: 1 << 2)
}

public struct KeyPress {
    public struct Phases: OptionSet, Sendable {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
        public static let down = Phases(rawValue: 1 << 0)
        public static let `repeat` = Phases(rawValue: 1 << 1)
        public static let up = Phases(rawValue: 1 << 2)
        public static let all: Phases = [.down, .repeat, .up]
    }
    public enum Result: Sendable, Equatable, Hashable {
        case handled
        case ignored
    }
    public var key: KeyEquivalent = KeyEquivalent(" ")
    public var characters: String = ""
    public var modifiers: EventModifiers = []
    public var phase: Phases = .down
    public init(key: KeyEquivalent = KeyEquivalent(" ")) { self.key = key }
}

// Environment key convenience for observable / scene-phase.
public struct ScenePhaseKey: EnvironmentKey {
    public static var defaultValue: ScenePhase { return .active }
}

public enum BlendMode: Sendable {
    case normal, multiply, screen, overlay, darken, lighten, colorDodge, colorBurn, softLight, hardLight
    case difference, exclusion, hue, saturation, color, luminosity
    case sourceAtop, destinationOver, destinationOut, plusDarker, plusLighter
}
extension BlendMode: Equatable {}
extension BlendMode: Hashable {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { return 0 }
}


// ---- GraphicsContext ----

@frozen public struct GraphicsContext {
    @usableFromInline final class Storage {
        var ctx: CGContext
        init(_ ctx: CGContext) { self.ctx = ctx }
    }
    var storage: Storage
    public var clipBoundingRect: CGRect { return .infinite }
    public var opacity: Double = 1.0
    public var blendMode: BlendMode = .normal
    public var environment: EnvironmentValues { return EnvironmentValues.current }
    public var transform: CGAffineTransform {
        get { return storage.ctx.ctm }
        set { storage.ctx.concatenate(newValue) }
    }
    public init(ctx: CGContext) { storage = Storage(ctx) }
    public var cgContext: CGContext { return storage.ctx }
    public mutating func scaleBy(x: CGFloat, y: CGFloat) { storage.ctx.scaleBy(x: x, y: y) }
    public mutating func translateBy(x: CGFloat, y: CGFloat) { storage.ctx.translateBy(x: x, y: y) }
    public mutating func rotate(by angle: Angle) { storage.ctx.rotate(by: CGFloat(angle.radians)) }
    public mutating func concatenate(_ matrix: CGAffineTransform) { storage.ctx.concatenate(matrix) }
    @frozen public struct BlendMode: RawRepresentable, Equatable {
        public let rawValue: Int32
        @inlinable public init(rawValue: Int32) { self.rawValue = rawValue }
        public static var normal: BlendMode { return BlendMode(rawValue: 0) }
        public static var multiply: BlendMode { return BlendMode(rawValue: 1) }
        public static var screen: BlendMode { return BlendMode(rawValue: 2) }
        public static var overlay: BlendMode { return BlendMode(rawValue: 3) }
        public static var darken: BlendMode { return BlendMode(rawValue: 4) }
        public static var lighten: BlendMode { return BlendMode(rawValue: 5) }
        public static var colorDodge: BlendMode { return BlendMode(rawValue: 6) }
        public static var colorBurn: BlendMode { return BlendMode(rawValue: 7) }
        public static var softLight: BlendMode { return BlendMode(rawValue: 8) }
        public static var hardLight: BlendMode { return BlendMode(rawValue: 9) }
        public static var difference: BlendMode { return BlendMode(rawValue: 10) }
        public static var exclusion: BlendMode { return BlendMode(rawValue: 11) }
        public static var hue: BlendMode { return BlendMode(rawValue: 12) }
        public static var saturation: BlendMode { return BlendMode(rawValue: 13) }
        public static var color: BlendMode { return BlendMode(rawValue: 14) }
        public static var luminosity: BlendMode { return BlendMode(rawValue: 15) }
        public static var clear: BlendMode { return BlendMode(rawValue: 16) }
        public static var copy: BlendMode { return BlendMode(rawValue: 17) }
        public static var sourceIn: BlendMode { return BlendMode(rawValue: 18) }
        public static var sourceOut: BlendMode { return BlendMode(rawValue: 19) }
        public static var sourceAtop: BlendMode { return BlendMode(rawValue: 20) }
        public static var destinationOver: BlendMode { return BlendMode(rawValue: 21) }
        public static var destinationIn: BlendMode { return BlendMode(rawValue: 22) }
        public static var destinationOut: BlendMode { return BlendMode(rawValue: 23) }
        public static var destinationAtop: BlendMode { return BlendMode(rawValue: 24) }
        public static var xor: BlendMode { return BlendMode(rawValue: 25) }
        public static var plusDarker: BlendMode { return BlendMode(rawValue: 26) }
        public static var plusLighter: BlendMode { return BlendMode(rawValue: 27) }
    }
    @frozen public struct ClipOptions: OptionSet {
        public let rawValue: UInt32
        @inlinable public init(rawValue: UInt32) { self.rawValue = rawValue }
        public static let inverse = ClipOptions(rawValue: 1 << 0)
        public typealias ArrayLiteralElement = ClipOptions
        public typealias Element = ClipOptions
        public typealias RawValue = UInt32
    }
    public mutating func clip(to path: Path, style: FillStyle = FillStyle(), options: ClipOptions = ClipOptions()) {
        storage.ctx.beginPath()
        _pcEmit(path.cgPath, into: storage.ctx)
        storage.ctx.clipPath()
    }
    public mutating func clipToLayer(opacity: Double = 1, options: ClipOptions = ClipOptions(), content: (inout GraphicsContext) throws -> Void) rethrows {
        var copy = self
        try content(&copy)
    }
    public struct Filter: Sendable {
        var kind: String
        public static func projectionTransform(_ matrix: ProjectionTransform) -> Filter { return Filter(kind: "projectionTransform") }
        public static func shadow(color: Color = Color(.sRGBLinear, white: 0, opacity: 0.33), radius: CGFloat, x: CGFloat = 0, y: CGFloat = 0, blendMode: BlendMode = .normal, options: ShadowOptions = ShadowOptions()) -> Filter { return Filter(kind: "shadow") }
        public static func colorMultiply(_ color: Color) -> Filter { return Filter(kind: "colorMultiply") }
        public static func colorMatrix(_ matrix: ColorMatrix) -> Filter { return Filter(kind: "colorMatrix") }
        public static func hueRotation(_ angle: Angle) -> Filter { return Filter(kind: "hueRotation") }
        public static func saturation(_ amount: Double) -> Filter { return Filter(kind: "saturation") }
        public static func brightness(_ amount: Double) -> Filter { return Filter(kind: "brightness") }
        public static func contrast(_ amount: Double) -> Filter { return Filter(kind: "contrast") }
        public static func colorInvert(_ amount: Double = 1) -> Filter { return Filter(kind: "colorInvert") }
        public static func grayscale(_ amount: Double) -> Filter { return Filter(kind: "grayscale") }
        public static var luminanceToAlpha: Filter { return Filter(kind: "luminanceToAlpha") }
        public static func blur(radius: CGFloat, options: BlurOptions = BlurOptions()) -> Filter { return Filter(kind: "blur") }
        public static func alphaThreshold(min: Double, max: Double = 1, color: Color = Color.black) -> Filter { return Filter(kind: "alphaThreshold") }
        public static func colorShader(_ shader: Shader) -> Filter { return Filter(kind: "colorShader") }
        public static func distortionShader(_ shader: Shader, maxSampleOffset: CGSize) -> Filter { return Filter(kind: "distortionShader") }
        public static func layerShader(_ shader: Shader, maxSampleOffset: CGSize) -> Filter { return Filter(kind: "layerShader") }
    }
    @frozen public struct ShadowOptions: OptionSet {
        public let rawValue: UInt32
        @inlinable public init(rawValue: UInt32) { self.rawValue = rawValue }
        public static var shadowAbove: ShadowOptions { return ShadowOptions(rawValue: 1 << 0) }
        public static var shadowOnly: ShadowOptions { return ShadowOptions(rawValue: 1 << 1) }
        public static var invertsAlpha: ShadowOptions { return ShadowOptions(rawValue: 1 << 2) }
        public static var disablesGroup: ShadowOptions { return ShadowOptions(rawValue: 1 << 3) }
        public typealias ArrayLiteralElement = ShadowOptions
        public typealias Element = ShadowOptions
        public typealias RawValue = UInt32
    }
    @frozen public struct BlurOptions: OptionSet {
        public let rawValue: UInt32
        @inlinable public init(rawValue: UInt32) { self.rawValue = rawValue }
        public static var opaque: BlurOptions { return BlurOptions(rawValue: 1 << 0) }
        public static var dithersResult: BlurOptions { return BlurOptions(rawValue: 1 << 1) }
        public typealias ArrayLiteralElement = BlurOptions
        public typealias Element = BlurOptions
        public typealias RawValue = UInt32
    }
    @frozen public struct FilterOptions: OptionSet {
        public let rawValue: UInt32
        @inlinable public init(rawValue: UInt32) { self.rawValue = rawValue }
        public static var linearColor: FilterOptions { return FilterOptions(rawValue: 1 << 0) }
        public typealias ArrayLiteralElement = FilterOptions
        public typealias Element = FilterOptions
        public typealias RawValue = UInt32
    }
    @frozen public struct GradientOptions: OptionSet {
        public let rawValue: UInt32
        @inlinable public init(rawValue: UInt32) { self.rawValue = rawValue }
        @inlinable public static var `repeat`: GradientOptions { return GradientOptions(rawValue: 1 << 0) }
        @inlinable public static var mirror: GradientOptions { return GradientOptions(rawValue: 1 << 1) }
        @inlinable public static var linearColor: GradientOptions { return GradientOptions(rawValue: 1 << 2) }
        public typealias ArrayLiteralElement = GradientOptions
        public typealias Element = GradientOptions
        public typealias RawValue = UInt32
    }
    public mutating func addFilter(_ filter: Filter, options: FilterOptions = FilterOptions()) {
        if filter.kind == "blur" { storage.ctx.setShadow(offset: .zero, blur: 0, color: nil) }
    }
    public struct Shading: Sendable {
        var color: Color?
        var kind: String
        init(_ c: Color? = nil, kind: String = "color") { self.color = c; self.kind = kind }
        public static var backdrop: Shading { return Shading(kind: "backdrop") }
        public static var foreground: Shading { return Shading(kind: "foreground") }
        public static func palette(_ array: [Shading]) -> Shading { return Shading(kind: "palette") }
        public static func color(_ color: Color) -> Shading { return Shading(color, kind: "color") }
        public static func color(_ colorSpace: Color.RGBColorSpace = .sRGB, red: Double, green: Double, blue: Double, opacity: Double = 1) -> Shading {
            return Shading(Color(colorSpace, red: red, green: green, blue: blue, opacity: opacity))
        }
        public static func color(_ colorSpace: Color.RGBColorSpace = .sRGB, white: Double, opacity: Double = 1) -> Shading {
            return Shading(Color(colorSpace, white: white, opacity: opacity))
        }
        public static func shader(_ shader: Shader, bounds: CGRect = .zero) -> Shading { return Shading(kind: "shader") }
        public static func style<S: ShapeStyle>(_ style: S) -> Shading {
            if let c = style as? Color { return Shading(c, kind: "color") }
            return Shading(kind: "style")
        }
        public static func linearGradient(_ gradient: Gradient, startPoint: CGPoint, endPoint: CGPoint, options: GradientOptions = GradientOptions()) -> Shading { return Shading(gradient.colors.first, kind: "linearGradient") }
        public static func radialGradient(_ gradient: Gradient, center: CGPoint, startRadius: CGFloat, endRadius: CGFloat, options: GradientOptions = GradientOptions()) -> Shading { return Shading(gradient.colors.first, kind: "radialGradient") }
        public static func conicGradient(_ gradient: Gradient, center: CGPoint, angle: Angle = Angle(), options: GradientOptions = GradientOptions()) -> Shading { return Shading(gradient.colors.first, kind: "conicGradient") }
        public static func tiledImage(_ image: Image, origin: CGPoint = .zero, sourceRect: CGRect = CGRect(x: 0, y: 0, width: 1, height: 1), scale: CGFloat = 1) -> Shading { return Shading(kind: "tiledImage") }
    }
    public func resolve(_ shading: Shading) -> Shading { return shading }
    public func drawLayer(content: (inout GraphicsContext) throws -> Void) rethrows {
        var copy = self
        try content(&copy)
    }
    private func _shadingColor(_ shading: Shading) -> CGColor {
        return (shading.color ?? Color.black)._cg
    }
    public func fill(_ path: Path, with shading: Shading, style: FillStyle = FillStyle()) {
        storage.ctx.beginPath()
        _pcEmit(path.cgPath, into: storage.ctx)
        storage.ctx.setFillColor(_shadingColor(shading))
        storage.ctx.fillPath()
    }
    public func stroke(_ path: Path, with shading: Shading, style: StrokeStyle) {
        storage.ctx.beginPath()
        _pcEmit(path.cgPath, into: storage.ctx)
        storage.ctx.setStrokeColor(_shadingColor(shading))
        storage.ctx.setLineWidth(style.lineWidth)
        storage.ctx.strokePath()
    }
    public func stroke(_ path: Path, with shading: Shading, lineWidth: CGFloat = 1) {
        stroke(path, with: shading, style: StrokeStyle(lineWidth: lineWidth))
    }
    public struct ResolvedImage: Sendable {
        public var size: CGSize
        public let baseline: CGFloat
        public var shading: Shading?
        public var image: Image?
    }
    public struct ResolvedText: Sendable {
        public var shading: Shading
        public var text: Text
        public func measure(in size: CGSize) -> CGSize { return CGSize(width: size.width, height: 17) }
        public func firstBaseline(in size: CGSize) -> CGFloat { return 13 }
        public func lastBaseline(in size: CGSize) -> CGFloat { return 13 }
    }
    public struct ResolvedSymbol: Sendable {
        public var size: CGSize
    }
    public func resolve(_ image: Image) -> ResolvedImage {
        return ResolvedImage(size: CGSize(width: image.width, height: image.height), baseline: 0, shading: nil, image: image)
    }
    public func draw(_ image: ResolvedImage, in rect: CGRect, style: FillStyle = FillStyle()) {
        guard let img = image.image else { return }
        let node = _renderAny(img)
        _ = node
    }
    public func draw(_ image: ResolvedImage, at point: CGPoint, anchor: UnitPoint = .center) {
        let r = CGRect(x: point.x - image.size.width * anchor.x, y: point.y - image.size.height * anchor.y, width: image.size.width, height: image.size.height)
        draw(image, in: r)
    }
    public func draw(_ image: Image, in rect: CGRect, style: FillStyle = FillStyle()) {
        draw(resolve(image), in: rect, style: style)
    }
    public func draw(_ image: Image, at point: CGPoint, anchor: UnitPoint = .center) {
        draw(resolve(image), at: point, anchor: anchor)
    }
    public func resolve(_ text: Text) -> ResolvedText {
        return ResolvedText(shading: Shading(.black), text: text)
    }
    public func draw(_ text: ResolvedText, in rect: CGRect) {
        _ = text
        storage.ctx.setFillColor(text.shading.color?._cg ?? CGColor(red: 0, green: 0, blue: 0, alpha: 1))
        storage.ctx.fill(rect)
    }
    public func draw(_ text: ResolvedText, at point: CGPoint, anchor: UnitPoint = .center) {
        draw(text, in: CGRect(x: point.x - 50, y: point.y - 10, width: 100, height: 20))
    }
    public func draw(_ text: Text, in rect: CGRect) {
        draw(resolve(text), in: rect)
    }
    public func draw(_ text: Text, at point: CGPoint, anchor: UnitPoint = .center) {
        draw(resolve(text), at: point, anchor: anchor)
    }
    public func resolveSymbol<ID: Hashable>(id: ID) -> ResolvedSymbol? {
        return ResolvedSymbol(size: CGSize(width: 16, height: 16))
    }
    public func draw(_ symbol: ResolvedSymbol, in rect: CGRect) {}
    public func draw(_ symbol: ResolvedSymbol, at point: CGPoint, anchor: UnitPoint = .center) {}
    public func withCGContext(content: (CGContext) throws -> Void) rethrows {
        try content(storage.ctx)
    }
}
extension GraphicsContext: Sendable {}
extension GraphicsContext.Storage: Sendable {}

func _pcEmit(_ path: CGPath, into ctx: CGContext) {
    path.apply { e in
        switch e.type {
        case .moveToPoint: ctx.move(to: e.points[0])
        case .addLineToPoint: ctx.addLine(to: e.points[0])
        case .addQuadCurveToPoint: ctx.addQuadCurve(to: e.points[1], control: e.points[0])
        case .addCurveToPoint: ctx.addCurve(to: e.points[2], controlPoint1: e.points[0], controlPoint2: e.points[1])
        case .closeSubpath: ctx.closePath()
        @unknown default: break
        }
    }
}

public struct Shader: Equatable, Sendable {
    public var name: String
    public init(function: ShaderFunction) { name = function.name }
    public func colorEffect(_ args: [Shader.Argument]) -> Shader { return self }
}
extension Shader {
    public struct Argument: Equatable, Sendable {
        public var kind: String
        public var desc: String
        public init(kind: String, desc: String) { self.kind = kind; self.desc = desc }
        public static func == (a: Argument, b: Argument) -> Bool { return a.kind == b.kind && a.desc == b.desc }
        public static var boundingRect: Shader.Argument { return Shader.Argument(kind: "boundingRect", desc: "boundingRect") }
        public static func float<T: BinaryFloatingPoint>(_ x: T) -> Shader.Argument { return Shader.Argument(kind: "float", desc: "\(x)") }
        public static func float2<T: BinaryFloatingPoint>(_ x: T, _ y: T) -> Shader.Argument { return Shader.Argument(kind: "float2", desc: "\(x),\(y)") }
        public static func float2(_ point: CGPoint) -> Shader.Argument { return Shader.Argument(kind: "float2", desc: "\(point.x),\(point.y)") }
        public static func float3<T: BinaryFloatingPoint>(_ x: T, _ y: T, _ z: T) -> Shader.Argument { return Shader.Argument(kind: "float3", desc: "\(x),\(y),\(z)") }
        public static func float4<T: BinaryFloatingPoint>(_ x: T, _ y: T, _ z: T, _ w: T) -> Shader.Argument { return Shader.Argument(kind: "float4", desc: "\(x),\(y),\(z),\(w)") }
        public static func floatArray(_ array: [Float]) -> Shader.Argument { return Shader.Argument(kind: "floatArray", desc: "\(array.count)") }
        public static func color(_ color: Color) -> Shader.Argument { return Shader.Argument(kind: "color", desc: color.hexString) }
        public static func colorArray(_ array: [Color]) -> Shader.Argument { return Shader.Argument(kind: "colorArray", desc: "\(array.count)") }
        public static func image(_ image: Image) -> Shader.Argument { return Shader.Argument(kind: "image", desc: image.name) }
        public static func data(_ data: Data) -> Shader.Argument { return Shader.Argument(kind: "data", desc: "\(data.count)") }
        public static func size(_ size: CGSize) -> Shader.Argument { return Shader.Argument(kind: "size", desc: "\(size.width),\(size.height)") }
        public static func point(_ point: CGPoint) -> Shader.Argument { return Shader.Argument(kind: "point", desc: "\(point.x),\(point.y)") }
    }
}
@dynamicCallable public struct ShaderFunction: Equatable, Sendable {
    public var name: String
    public init(name: String) { self.name = name }
    public func dynamicallyCall(withArguments args: [Shader.Argument]) -> Shader { return Shader(function: self) }
    public func dynamicallyCall(withKeywordArguments args: KeyValuePairs<String, Shader.Argument>) -> Shader { return Shader(function: self) }
}
@dynamicMemberLookup public struct ShaderLibrary: Equatable, @unchecked Sendable {
    public var name: String
    public init(name: String = "default") { self.name = name }
    public static let `default` = ShaderLibrary(name: "default")
    public static subscript(dynamicMember member: String) -> ShaderFunction { return ShaderFunction(name: member) }
    public func dynamicallyCall(withArguments args: [Shader.Argument]) -> Shader { return Shader(function: ShaderFunction(name: name)) }
}




extension Image {
    public enum Scale: Hashable, Sendable { case small, medium, large }
    public enum Interpolation: Hashable, Sendable { case none, low, medium, high }
    public struct DynamicRange: Hashable, Sendable {
        var rawValue: Int
        public static let standard = DynamicRange(rawValue: 0)
        public static let increased = DynamicRange(rawValue: 1)
        public static let high = DynamicRange(rawValue: 2)
        public init(rawValue: Int) { self.rawValue = rawValue }
    }
}
extension Text {
    public enum TruncationMode: Hashable, Sendable { case head, tail, middle }
    public enum Case: Hashable, Sendable { case uppercase, lowercase }
    public struct DateStyle: Hashable, Sendable, Codable {
        var rawValue: Int
        public init(rawValue: Int = 0) { self.rawValue = rawValue }
        public static let date = DateStyle(rawValue: 0)
        public static let time = DateStyle(rawValue: 1)
        public static let relative = DateStyle(rawValue: 2)
        public static let offset = DateStyle(rawValue: 3)
        public static let timer = DateStyle(rawValue: 4)
    }
    public struct LineStyle: Hashable, Sendable {
        public struct Pattern: Hashable, Sendable {
            var rawValue: Int
            public init(rawValue: Int = 0) { self.rawValue = rawValue }
            public static let solid = Pattern(rawValue: 0)
            public static let dot = Pattern(rawValue: 1)
            public static let dash = Pattern(rawValue: 2)
            public static let dashDot = Pattern(rawValue: 3)
            public static let dashDotDot = Pattern(rawValue: 4)
        }
        public var pattern: Pattern
        public var color: Color?
        public init(pattern: Pattern = .solid, color: Color? = nil) { self.pattern = pattern; self.color = color }
        public static let single = LineStyle()
        public static let thick = LineStyle(pattern: .solid)
        public static let double = LineStyle(pattern: .solid)
    }
}

private func _swSqrt(_ x: Double) -> Double {
    if x <= 0 { return 0 }
    var g = x / 2
    for _ in 0..<24 { g = 0.5 * (g + x / g) }
    return g
}
extension CGAffineTransform {
    func _swRotated(by angle: CGFloat) -> CGAffineTransform {
        let c = CGFloat(_swCos(angle)), s = CGFloat(_swSin(angle))
        return CGAffineTransform(a: a * c - b * s, b: a * s + b * c, c: c * c - d * s, d: c * s + d * c, tx: tx, ty: ty)
    }
}
