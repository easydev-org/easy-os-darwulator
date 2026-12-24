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
    @_disfavoredOverload public func accessibilityRotor<Content: AccessibilityRotorContent>(_ label: Text, @ViewBuilder entries: @escaping () -> Content) -> AnyView {
        return AnyView(_ModifiedView(self, _Mod(name: "accessibilityRotor")))
    }
    @_disfavoredOverload public func keyframeAnimator<Value: Animatable>(initialValue: Value, trigger: some Equatable, content: @escaping @Sendable (PlaceholderContentView<Self>) -> some View, keyframes: @escaping @Sendable (Value) -> some Keyframes<Value>) -> AnyView {
        return AnyView(_ModifiedView(self, _Mod(name: "keyframeAnimator")))
    }
    @_disfavoredOverload public func keyframeAnimator<Value: Animatable>(initialValue: Value, repeating: Bool = true, content: @escaping @Sendable (PlaceholderContentView<Self>) -> some View, keyframes: @escaping @Sendable (Value) -> some Keyframes<Value>) -> AnyView {
        return AnyView(_ModifiedView(self, _Mod(name: "keyframeAnimator")))
    }
    @_disfavoredOverload public func keyframeAnimator<Value: Animatable>(trigger: some Equatable, initialValue: Value, content: @escaping @Sendable (PlaceholderContentView<Self>) -> some View, keyframes: @escaping @Sendable (Value) -> some Keyframes<Value>) -> AnyView {
        return AnyView(_ModifiedView(self, _Mod(name: "keyframeAnimator")))
    }
    @_disfavoredOverload public func phaseAnimator<Phase: Equatable>(_ phases: some Sequence<Phase>, trigger: some Equatable, content: @escaping (PlaceholderContentView<Self>, Phase) -> some View, animation: @escaping (Phase) -> Animation? = { _ in .default }) -> AnyView {
        return AnyView(_ModifiedView(self, _Mod(name: "phaseAnimator")))
    }
    @_disfavoredOverload public func phaseAnimator<Phase: Equatable>(_ phases: some Sequence<Phase>, content: @escaping (PlaceholderContentView<Self>, Phase) -> some View, animation: @escaping (Phase) -> Animation? = { _ in .default }) -> AnyView {
        return AnyView(_ModifiedView(self, _Mod(name: "phaseAnimator")))
    }
    @_disfavoredOverload public func symbolEffect<T: IndefiniteSymbolEffect>(_ effect: T, options: SymbolEffectOptions = .default, isActive: Bool = true) -> AnyView {
        return AnyView(_ModifiedView(self, _Mod(name: "symbolEffect")))
    }
    @_disfavoredOverload public func symbolEffect<T: DiscreteSymbolEffect>(_ effect: T, options: SymbolEffectOptions = .default) -> AnyView {
        return AnyView(_ModifiedView(self, _Mod(name: "symbolEffect")))
    }
    @_disfavoredOverload public func symbolEffect<T: DiscreteSymbolEffect>(_ effect: T, options: SymbolEffectOptions = .default, value: Int) -> AnyView {
        return AnyView(_ModifiedView(self, _Mod(name: "symbolEffect")))
    }
    @_disfavoredOverload public func symbolEffect<T: IndefiniteSymbolEffect>(_ effect: T, options: SymbolEffectOptions = .default, value: Bool) -> AnyView {
        return AnyView(_ModifiedView(self, _Mod(name: "symbolEffect")))
    }
    @_disfavoredOverload public func textScale(_ scale: Text.Scale = .default, isEnabled: Bool = true) -> AnyView {
        return AnyView(_ModifiedView(self, _Mod(name: "textScale")))
    }
    @_disfavoredOverload public func navigationDocument<D: FileDocument>(_ document: D) -> AnyView {
        return AnyView(_ModifiedView(self, _Mod(name: "navigationDocument")))
    }
    @_disfavoredOverload public func previewLayout(_ value: PreviewLayout) -> AnyView {
        return AnyView(_ModifiedView(self, _Mod(name: "previewLayout")))
    }
    @_disfavoredOverload public func previewContext<C>(_ value: C) -> AnyView where C: PreviewContext {
        return AnyView(_ModifiedView(self, _Mod(name: "previewContext")))
    }
    @_disfavoredOverload public func typesettingLanguage(_ language: _TypesettingLanguageValue, isEnabled: Bool = true) -> AnyView {
        return AnyView(_ModifiedView(self, _Mod(name: "typesettingLanguage")))
    }
    @_disfavoredOverload public func onVolumeViewpointChange(updateStrategy: VolumeViewpointUpdateStrategy = .supported, initial: Bool = true, _ action: @escaping (Viewpoint3D?, Viewpoint3D) -> Void) -> AnyView {
        return AnyView(_ModifiedView(self, _Mod(name: "onVolumeViewpointChange")))
    }
}
public struct _TypesettingLanguageValue: Hashable, Sendable {
    public var code: String
    public init(_ code: String) { self.code = code }
}
