// P27.12: QuartzCore Apple-ABI surface stubs (missing types + members).

import Foundation
import CoreGraphics
public typealias CFTimeInterval = Double
public typealias CFString = String

public struct CAAnimationCalculationMode {
    public init() {}
}
public struct CAAnimationRotationMode {
    public init() {}
}
public struct CAAutoresizingMask: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
}
public class CAConstraint: NSObject {
    public override init() { super.init() }
}
public enum CAConstraintAttribute: Int, Hashable {
    case height
    case maxX
    case maxY
    case midX
    case midY
    case minX
    case minY
    case width
}
public class CAConstraintLayoutManager: NSObject {
    public override init() { super.init() }
}
public struct CACornerMask: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public func CACurrentMediaTime() -> CFTimeInterval { fatalError() }
public class CAEDRMetadata: NSObject {
    public override init() { super.init() }
}
public struct CAEdgeAntialiasingMask: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public struct CAEmitterLayerEmitterMode {
    public init() {}
}
public struct CAEmitterLayerEmitterShape {
    public init() {}
}
public struct CAEmitterLayerRenderMode {
    public init() {}
}
public struct CAFrameRateRange {
    public init() {}
}
public struct CAGradientLayerType {
    public init() {}
}
public struct CALayerContentsFilter {
    public init() {}
}
public struct CALayerContentsFormat {
    public init() {}
}
public struct CALayerContentsGravity {
    public init() {}
}
public struct CALayerCornerCurve {
    public init() {}
}
public protocol CALayerDelegate: NSObjectProtocol {
    func action(for layer: CALayer, forKey event: String) -> (any CAAction)?
    func display(_ layer: CALayer)
    func draw(_ layer: CALayer, in ctx: CGContext)
    func layerWillDraw(_ layer: CALayer)
    func layoutSublayers(of layer: CALayer)
}
public protocol CALayoutManager: NSObjectProtocol {
    func invalidateLayout(of layer: CALayer)
    func layoutSublayers(of layer: CALayer)
    func preferredSize(of layer: CALayer) -> CGSize
}
public protocol CAMediaTiming: NSObjectProtocol {
}
public struct CAMediaTimingFillMode {
    public init() {}
}
public class CAMetalDisplayLink: NSObject {
    public class Update {
        public var drawable: any CAMetalDrawable { fatalError() }
        public var targetPresentationTimestamp: CFTimeInterval { fatalError() }
        public var targetTimestamp: CFTimeInterval { fatalError() }
        public init() {}
    }
    public override init() { super.init() }
}
public protocol CAMetalDisplayLinkDelegate: NSObjectProtocol {
    func metalDisplayLink(_ link: CAMetalDisplayLink, needsUpdate update: CAMetalDisplayLink.Update)
}
public protocol CAMetalDrawable: NSObjectProtocol {
}
public class CAOpenGLLayer: NSObject {
    public override init() { super.init() }
}
public class CARemoteLayerClient: NSObject {
    public override init() { super.init() }
}
public class CARemoteLayerServer: NSObject {
    public override init() { super.init() }
}
public class CARenderer: NSObject {
    public override init() { super.init() }
}
public class CAScrollLayer: NSObject {
    public override init() { super.init() }
}
public struct CAScrollLayerScrollMode {
    public init() {}
}
public struct CAShapeLayerFillRule {
    public init() {}
}
public struct CAShapeLayerLineCap {
    public init() {}
}
public struct CAShapeLayerLineJoin {
    public init() {}
}
public struct CATextLayerAlignmentMode {
    public init() {}
}
public struct CATextLayerTruncationMode {
    public init() {}
}
public class CATiledLayer: NSObject {
    public override init() { super.init() }
}
public func CATransform3DEqualToTransform(_ a: CATransform3D, _ b: CATransform3D) -> Bool { fatalError() }
public func CATransform3DInvert(_ t: CATransform3D) -> CATransform3D { fatalError() }
public func CATransform3DIsAffine(_ t: CATransform3D) -> Bool { fatalError() }
public func CATransform3DIsIdentity(_ t: CATransform3D) -> Bool { fatalError() }
public class CATransformLayer: NSObject {
    public override init() { super.init() }
}
public struct CATransitionSubtype {
    public init() {}
}
public struct CATransitionType {
    public init() {}
}
public class CAValueFunction: NSObject {
    public override init() { super.init() }
}
public struct CAValueFunctionName {
    public init() {}
}
public var CA_WARN_DEPRECATED: Int32 { fatalError() }
public var kCAOnOrderIn: String { fatalError() }
public var kCAOnOrderOut: String { fatalError() }
public var kCARendererColorSpace: String { fatalError() }
public var kCARendererMetalCommandQueue: String { fatalError() }
public var kCATransactionAnimationDuration: String { fatalError() }
public var kCATransactionAnimationTimingFunction: String { fatalError() }
public var kCATransactionCompletionBlock: String { fatalError() }
public var kCATransactionDisableActions: String { fatalError() }
public var kCATransition: String { fatalError() }
public extension CAAnimation {
    class func defaultValue(forKey key: String) -> Any? { fatalError() }
}
public extension CAAnimation {
    var preferredFrameRateRange: CAFrameRateRange { get { fatalError() } set { fatalError() } }
}
public extension CAAnimation {
    func shouldArchiveValue(forKey key: String) -> Bool { fatalError() }
}
public extension CAAnimationCalculationMode {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CAAnimationCalculationMode {
    static var cubic: CAAnimationCalculationMode { fatalError() }
}
public extension CAAnimationCalculationMode {
    static var cubicPaced: CAAnimationCalculationMode { fatalError() }
}
public extension CAAnimationCalculationMode {
    static var discrete: CAAnimationCalculationMode { fatalError() }
}
public extension CAAnimationCalculationMode {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CAAnimationCalculationMode {
    var hashValue: Int { fatalError() }
}
public extension CAAnimationCalculationMode {
    static var linear: CAAnimationCalculationMode { fatalError() }
}
public extension CAAnimationCalculationMode {
    static var paced: CAAnimationCalculationMode { fatalError() }
}
public extension CAAnimationRotationMode {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CAAnimationRotationMode {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CAAnimationRotationMode {
    var hashValue: Int { fatalError() }
}
public extension CAAnimationRotationMode {
    static var rotateAuto: CAAnimationRotationMode { fatalError() }
}
public extension CAAnimationRotationMode {
    static var rotateAutoReverse: CAAnimationRotationMode { fatalError() }
}
public extension CAAutoresizingMask {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CAAutoresizingMask {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension CAAutoresizingMask {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension CAAutoresizingMask {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension CAAutoresizingMask {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension CAAutoresizingMask {
    mutating func insert(_ newMember: Self.Element) -> (inserted: Bool, memberAfterInsert: Self.Element) { fatalError() }
}
public extension CAAutoresizingMask {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension CAAutoresizingMask {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension CAAutoresizingMask {
    var isEmpty: Bool { fatalError() }
}
public extension CAAutoresizingMask {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension CAAutoresizingMask {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CAAutoresizingMask {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension CAAutoresizingMask {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CAAutoresizingMask {
    static var layerHeightSizable: CAAutoresizingMask { fatalError() }
}
public extension CAAutoresizingMask {
    static var layerMaxXMargin: CAAutoresizingMask { fatalError() }
}
public extension CAAutoresizingMask {
    static var layerMaxYMargin: CAAutoresizingMask { fatalError() }
}
public extension CAAutoresizingMask {
    static var layerMinXMargin: CAAutoresizingMask { fatalError() }
}
public extension CAAutoresizingMask {
    static var layerMinYMargin: CAAutoresizingMask { fatalError() }
}
public extension CAAutoresizingMask {
    static var layerWidthSizable: CAAutoresizingMask { fatalError() }
}
public extension CAAutoresizingMask {
    mutating func remove(_ member: Self.Element) -> Self.Element? { fatalError() }
}
public extension CAAutoresizingMask {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension CAAutoresizingMask {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension CAAutoresizingMask {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension CAAutoresizingMask {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension CAAutoresizingMask {
    mutating func update(with newMember: Self.Element) -> Self.Element? { fatalError() }
}
public extension CAConstraint {
    var attribute: CAConstraintAttribute { fatalError() }
}
public extension CAConstraint {
    var offset: CGFloat { get { fatalError() } set { fatalError() } }
}
public extension CAConstraint {
    var scale: CGFloat { fatalError() }
}
public extension CAConstraint {
    var sourceAttribute: CAConstraintAttribute { fatalError() }
}
public extension CAConstraint {
    var sourceName: String { fatalError() }
}
public extension CAConstraintAttribute {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CAConstraintAttribute {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CAConstraintAttribute {
    var hashValue: Int { fatalError() }
}
public extension CACornerMask {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CACornerMask {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension CACornerMask {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension CACornerMask {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension CACornerMask {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension CACornerMask {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension CACornerMask {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension CACornerMask {
    var isEmpty: Bool { fatalError() }
}
public extension CACornerMask {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension CACornerMask {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CACornerMask {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension CACornerMask {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CACornerMask {
    static var layerMaxXMaxYCorner: CACornerMask { fatalError() }
}
public extension CACornerMask {
    static var layerMaxXMinYCorner: CACornerMask { fatalError() }
}
public extension CACornerMask {
    static var layerMinXMaxYCorner: CACornerMask { fatalError() }
}
public extension CACornerMask {
    static var layerMinXMinYCorner: CACornerMask { fatalError() }
}
public extension CACornerMask {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension CACornerMask {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension CACornerMask {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension CACornerMask {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension CADisplayLink {
    var preferredFrameRateRange: CAFrameRateRange { get { fatalError() } set { fatalError() } }
}
public extension CAEDRMetadata {
    class func hdr10(displayInfo displayData: Data?, contentInfo contentData: Data?, opticalOutputScale scale: Float) -> CAEDRMetadata { fatalError() }
}
public extension CAEDRMetadata {
    class func hdr10(minLuminance minNits: Float, maxLuminance maxNits: Float, opticalOutputScale scale: Float) -> CAEDRMetadata { fatalError() }
}
public extension CAEDRMetadata {
    class var hlg: CAEDRMetadata { fatalError() }
}
public extension CAEDRMetadata {
    class func hlg(ambientViewingEnvironment data: Data) -> CAEDRMetadata { fatalError() }
}
public extension CAEDRMetadata {
    class var isAvailable: Bool { fatalError() }
}
public extension CAEdgeAntialiasingMask {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CAEdgeAntialiasingMask {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension CAEdgeAntialiasingMask {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension CAEdgeAntialiasingMask {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension CAEdgeAntialiasingMask {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension CAEdgeAntialiasingMask {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension CAEdgeAntialiasingMask {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension CAEdgeAntialiasingMask {
    var isEmpty: Bool { fatalError() }
}
public extension CAEdgeAntialiasingMask {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension CAEdgeAntialiasingMask {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CAEdgeAntialiasingMask {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension CAEdgeAntialiasingMask {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CAEdgeAntialiasingMask {
    static var layerBottomEdge: CAEdgeAntialiasingMask { fatalError() }
}
public extension CAEdgeAntialiasingMask {
    static var layerLeftEdge: CAEdgeAntialiasingMask { fatalError() }
}
public extension CAEdgeAntialiasingMask {
    static var layerRightEdge: CAEdgeAntialiasingMask { fatalError() }
}
public extension CAEdgeAntialiasingMask {
    static var layerTopEdge: CAEdgeAntialiasingMask { fatalError() }
}
public extension CAEdgeAntialiasingMask {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension CAEdgeAntialiasingMask {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension CAEdgeAntialiasingMask {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension CAEdgeAntialiasingMask {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension CAEmitterCell {
    var alphaRange: Float { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterCell {
    var blueSpeed: Float { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterCell {
    var contentsRect: CGRect { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterCell {
    var contentsScale: CGFloat { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterCell {
    class func defaultValue(forKey key: String) -> Any? { fatalError() }
}
public extension CAEmitterCell {
    var emissionLatitude: CGFloat { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterCell {
    var emitterCells: [CAEmitterCell]? { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterCell {
    var greenSpeed: Float { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterCell {
    var isEnabled: Bool { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterCell {
    var lifetimeRange: Float { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterCell {
    var magnificationFilter: String { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterCell {
    var minificationFilter: String { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterCell {
    var minificationFilterBias: Float { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterCell {
    var redSpeed: Float { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterCell {
    func shouldArchiveValue(forKey key: String) -> Bool { fatalError() }
}
public extension CAEmitterCell {
    var style: [AnyHashable : Any]? { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterCell {
    var xAcceleration: CGFloat { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterCell {
    var yAcceleration: CGFloat { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterCell {
    var zAcceleration: CGFloat { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterLayer {
    var emitterCells: [CAEmitterCell]? { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterLayer {
    var emitterDepth: CGFloat { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterLayer {
    var emitterSize: CGSize { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterLayer {
    var emitterZPosition: CGFloat { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterLayer {
    var lifetime: Float { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterLayer {
    var preservesDepth: Bool { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterLayer {
    var scale: Float { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterLayer {
    var seed: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterLayer {
    var spin: Float { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterLayer {
    var velocity: Float { get { fatalError() } set { fatalError() } }
}
public extension CAEmitterLayerEmitterMode {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CAEmitterLayerEmitterMode {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CAEmitterLayerEmitterMode {
    var hashValue: Int { fatalError() }
}
public extension CAEmitterLayerEmitterMode {
    static var outline: CAEmitterLayerEmitterMode { fatalError() }
}
public extension CAEmitterLayerEmitterMode {
    static var points: CAEmitterLayerEmitterMode { fatalError() }
}
public extension CAEmitterLayerEmitterMode {
    static var surface: CAEmitterLayerEmitterMode { fatalError() }
}
public extension CAEmitterLayerEmitterMode {
    static var volume: CAEmitterLayerEmitterMode { fatalError() }
}
public extension CAEmitterLayerEmitterShape {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CAEmitterLayerEmitterShape {
    static var circle: CAEmitterLayerEmitterShape { fatalError() }
}
public extension CAEmitterLayerEmitterShape {
    static var cuboid: CAEmitterLayerEmitterShape { fatalError() }
}
public extension CAEmitterLayerEmitterShape {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CAEmitterLayerEmitterShape {
    var hashValue: Int { fatalError() }
}
public extension CAEmitterLayerEmitterShape {
    static var line: CAEmitterLayerEmitterShape { fatalError() }
}
public extension CAEmitterLayerEmitterShape {
    static var point: CAEmitterLayerEmitterShape { fatalError() }
}
public extension CAEmitterLayerEmitterShape {
    static var rectangle: CAEmitterLayerEmitterShape { fatalError() }
}
public extension CAEmitterLayerEmitterShape {
    static var sphere: CAEmitterLayerEmitterShape { fatalError() }
}
public extension CAEmitterLayerRenderMode {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CAEmitterLayerRenderMode {
    static var additive: CAEmitterLayerRenderMode { fatalError() }
}
public extension CAEmitterLayerRenderMode {
    static var backToFront: CAEmitterLayerRenderMode { fatalError() }
}
public extension CAEmitterLayerRenderMode {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CAEmitterLayerRenderMode {
    var hashValue: Int { fatalError() }
}
public extension CAEmitterLayerRenderMode {
    static var oldestFirst: CAEmitterLayerRenderMode { fatalError() }
}
public extension CAEmitterLayerRenderMode {
    static var oldestLast: CAEmitterLayerRenderMode { fatalError() }
}
public extension CAEmitterLayerRenderMode {
    static var unordered: CAEmitterLayerRenderMode { fatalError() }
}
public extension CAFrameRateRange {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CAFrameRateRange {
    static func == (lhs: CAFrameRateRange, rhs: CAFrameRateRange) -> Bool { fatalError() }
}
public extension CAFrameRateRange {
    static var `default`: CAFrameRateRange { fatalError() }
}
public extension CAFrameRateRange {
    var maximum: Float { fatalError() }
}
public extension CAFrameRateRange {
    var minimum: Float { fatalError() }
}
public extension CAFrameRateRange {
    var preferred: Float? { get { fatalError() } set { fatalError() } }
}
public extension CAGradientLayerType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CAGradientLayerType {
    static var axial: CAGradientLayerType { fatalError() }
}
public extension CAGradientLayerType {
    static var conic: CAGradientLayerType { fatalError() }
}
public extension CAGradientLayerType {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CAGradientLayerType {
    var hashValue: Int { fatalError() }
}
public extension CAGradientLayerType {
    static var radial: CAGradientLayerType { fatalError() }
}
public extension CAKeyframeAnimation {
    var biasValues: [NSNumber]? { get { fatalError() } set { fatalError() } }
}
public extension CAKeyframeAnimation {
    var continuityValues: [NSNumber]? { get { fatalError() } set { fatalError() } }
}
public extension CAKeyframeAnimation {
    var rotationMode: CAAnimationRotationMode? { get { fatalError() } set { fatalError() } }
}
public extension CAKeyframeAnimation {
    var tensionValues: [NSNumber]? { get { fatalError() } set { fatalError() } }
}
public extension CAKeyframeAnimation {
    var timingFunctions: [CAMediaTimingFunction]? { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    func addConstraint(_ c: CAConstraint) { fatalError() }
}
public extension CALayer {
    func affineTransform() -> CGAffineTransform { fatalError() }
}
public extension CALayer {
    var allowsGroupOpacity: Bool { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    var anchorPointZ: CGFloat { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    var autoresizingMask: CAAutoresizingMask { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    var backgroundFilters: [Any]? { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    var compositingFilter: Any? { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    var constraints: [CAConstraint]? { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    func contains(_ p: CGPoint) -> Bool { fatalError() }
}
public extension CALayer {
    func contentsAreFlipped() -> Bool { fatalError() }
}
public extension CALayer {
    var contentsCenter: CGRect { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    var contentsFormat: CALayerContentsFormat { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    var contentsRect: CGRect { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    var contentsScale: CGFloat { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    func convert(_ r: CGRect, from l: CALayer?) -> CGRect { fatalError() }
}
public extension CALayer {
    func convert(_ r: CGRect, to l: CALayer?) -> CGRect { fatalError() }
}
public extension CALayer {
    func convertTime(_ t: CFTimeInterval, from l: CALayer?) -> CFTimeInterval { fatalError() }
}
public extension CALayer {
    func convertTime(_ t: CFTimeInterval, to l: CALayer?) -> CFTimeInterval { fatalError() }
}
public extension CALayer {
    var cornerCurve: CALayerCornerCurve { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    class func cornerCurveExpansionFactor(_ curve: CALayerCornerCurve) -> CGFloat { fatalError() }
}
public extension CALayer {
    class func defaultAction(forKey event: String) -> (any CAAction)? { fatalError() }
}
public extension CALayer {
    class func defaultValue(forKey key: String) -> Any? { fatalError() }
}
public extension CALayer {
    func display() { fatalError() }
}
public extension CALayer {
    func draw(in ctx: CGContext) { fatalError() }
}
public extension CALayer {
    var drawsAsynchronously: Bool { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    var edgeAntialiasingMask: CAEdgeAntialiasingMask { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    var filters: [Any]? { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    /// Hit-test `p` (in the receiver's superlayer coordinates): returns the
    /// deepest visible sublayer whose frame contains the point, or `self`
    /// when the point lies in this layer's frame (and this layer is drawn).
    func hitTest(_ p: CGPoint) -> CALayer? {
        if isHidden || opacity <= 0.001 { return nil }
        for l in sublayers.sorted(by: { $0.zPosition > $1.zPosition }) {
            if let hit = l.hitTest(p) { return hit }
        }
        if frame.contains(p) { return self }
        return nil
    }
}
public extension CALayer {
    var isDoubleSided: Bool { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    var layoutManager: (any CALayoutManager)? { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    func layoutSublayers() { fatalError() }
}
public extension CALayer {
    var magnificationFilter: CALayerContentsFilter { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    var mask: CALayer? {
        get { return _dwLayerMask(self) }
        set { _dwSetLayerMask(self, newValue) }
    }
}
public extension CALayer {
    var maskedCorners: CACornerMask { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    var minificationFilter: CALayerContentsFilter { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    var minificationFilterBias: Float { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    func model() -> Self { fatalError() }
}
public extension CALayer {
    func needsDisplay() -> Bool { fatalError() }
}
public extension CALayer {
    class func needsDisplay(forKey key: String) -> Bool { fatalError() }
}
public extension CALayer {
    var needsDisplayOnBoundsChange: Bool { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    func needsLayout() -> Bool { fatalError() }
}
public extension CALayer {
    func preferredFrameSize() -> CGSize { fatalError() }
}
public extension CALayer {
    var rasterizationScale: CGFloat { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    func replaceSublayer(_ oldLayer: CALayer, with newLayer: CALayer) { fatalError() }
}
public extension CALayer {
    func resize(withOldSuperlayerSize size: CGSize) { fatalError() }
}
public extension CALayer {
    func resizeSublayers(withOldSize size: CGSize) { fatalError() }
}
public extension CALayer {
    func scroll(_ p: CGPoint) { fatalError() }
}
public extension CALayer {
    func scrollRectToVisible(_ r: CGRect) { fatalError() }
}
public extension CALayer {
    func setAffineTransform(_ m: CGAffineTransform) { fatalError() }
}
public extension CALayer {
    var shadowPath: CGPath? { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    func shouldArchiveValue(forKey key: String) -> Bool { fatalError() }
}
public extension CALayer {
    var shouldRasterize: Bool { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    var style: [AnyHashable : Any]? { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    var sublayerTransform: CATransform3D { get { fatalError() } set { fatalError() } }
}
public extension CALayer {
    var visibleRect: CGRect { fatalError() }
}
public extension CALayer {
    var wantsExtendedDynamicRangeContent: Bool { get { fatalError() } set { fatalError() } }
}
public extension CALayerContentsFilter {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CALayerContentsFilter {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CALayerContentsFilter {
    var hashValue: Int { fatalError() }
}
public extension CALayerContentsFilter {
    static var linear: CALayerContentsFilter { fatalError() }
}
public extension CALayerContentsFilter {
    static var nearest: CALayerContentsFilter { fatalError() }
}
public extension CALayerContentsFilter {
    static var trilinear: CALayerContentsFilter { fatalError() }
}
public extension CALayerContentsFormat {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CALayerContentsFormat {
    static var RGBA16Float: CALayerContentsFormat { fatalError() }
}
public extension CALayerContentsFormat {
    static var RGBA8Uint: CALayerContentsFormat { fatalError() }
}
public extension CALayerContentsFormat {
    static var gray8Uint: CALayerContentsFormat { fatalError() }
}
public extension CALayerContentsFormat {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CALayerContentsFormat {
    var hashValue: Int { fatalError() }
}
public extension CALayerContentsGravity {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CALayerContentsGravity {
    static var bottom: CALayerContentsGravity { fatalError() }
}
public extension CALayerContentsGravity {
    static var bottomLeft: CALayerContentsGravity { fatalError() }
}
public extension CALayerContentsGravity {
    static var bottomRight: CALayerContentsGravity { fatalError() }
}
public extension CALayerContentsGravity {
    static var center: CALayerContentsGravity { fatalError() }
}
public extension CALayerContentsGravity {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CALayerContentsGravity {
    var hashValue: Int { fatalError() }
}
public extension CALayerContentsGravity {
    static var left: CALayerContentsGravity { fatalError() }
}
public extension CALayerContentsGravity {
    static var resize: CALayerContentsGravity { fatalError() }
}
public extension CALayerContentsGravity {
    static var resizeAspect: CALayerContentsGravity { fatalError() }
}
public extension CALayerContentsGravity {
    static var resizeAspectFill: CALayerContentsGravity { fatalError() }
}
public extension CALayerContentsGravity {
    static var right: CALayerContentsGravity { fatalError() }
}
public extension CALayerContentsGravity {
    static var top: CALayerContentsGravity { fatalError() }
}
public extension CALayerContentsGravity {
    static var topLeft: CALayerContentsGravity { fatalError() }
}
public extension CALayerContentsGravity {
    static var topRight: CALayerContentsGravity { fatalError() }
}
public extension CALayerCornerCurve {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CALayerCornerCurve {
    static var circular: CALayerCornerCurve { fatalError() }
}
public extension CALayerCornerCurve {
    static var continuous: CALayerCornerCurve { fatalError() }
}
public extension CALayerCornerCurve {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CALayerCornerCurve {
    var hashValue: Int { fatalError() }
}
public extension CAMediaTiming {
    var autoreverses: Bool { get { fatalError() } set { fatalError() } }
}
public extension CAMediaTiming {
    var beginTime: CFTimeInterval { get { fatalError() } set { fatalError() } }
}
public extension CAMediaTiming {
    var duration: CFTimeInterval { get { fatalError() } set { fatalError() } }
}
public extension CAMediaTiming {
    var fillMode: CAMediaTimingFillMode { get { fatalError() } set { fatalError() } }
}
public extension CAMediaTiming {
    var repeatCount: Float { get { fatalError() } set { fatalError() } }
}
public extension CAMediaTiming {
    var repeatDuration: CFTimeInterval { get { fatalError() } set { fatalError() } }
}
public extension CAMediaTiming {
    var speed: Float { get { fatalError() } set { fatalError() } }
}
public extension CAMediaTiming {
    var timeOffset: CFTimeInterval { get { fatalError() } set { fatalError() } }
}
public extension CAMediaTimingFillMode {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CAMediaTimingFillMode {
    static var backwards: CAMediaTimingFillMode { fatalError() }
}
public extension CAMediaTimingFillMode {
    static var both: CAMediaTimingFillMode { fatalError() }
}
public extension CAMediaTimingFillMode {
    static var forwards: CAMediaTimingFillMode { fatalError() }
}
public extension CAMediaTimingFillMode {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CAMediaTimingFillMode {
    var hashValue: Int { fatalError() }
}
public extension CAMediaTimingFillMode {
    static var removed: CAMediaTimingFillMode { fatalError() }
}
public extension CAMediaTimingFunction {
    func getControlPoint(at idx: Int, values ptr: UnsafeMutablePointer<Float>) { fatalError() }
}
public extension CAMetalDisplayLink {
    func add(to runloop: RunLoop, forMode mode: RunLoop.Mode) { fatalError() }
}
public extension CAMetalDisplayLink {
    var delegate: (any CAMetalDisplayLinkDelegate)? { get { fatalError() } set { fatalError() } }
}
public extension CAMetalDisplayLink {
    func invalidate() { fatalError() }
}
public extension CAMetalDisplayLink {
    var isPaused: Bool { get { fatalError() } set { fatalError() } }
}
public extension CAMetalDisplayLink {
    var preferredFrameLatency: Float { get { fatalError() } set { fatalError() } }
}
public extension CAMetalDisplayLink {
    var preferredFrameRateRange: CAFrameRateRange { get { fatalError() } set { fatalError() } }
}
public extension CAMetalDisplayLink {
    func remove(from runloop: RunLoop, forMode mode: RunLoop.Mode) { fatalError() }
}
public extension CAMetalDrawable {
    var layer: CAMetalLayer { fatalError() }
}
public extension CAMetalLayer {
    var allowsNextDrawableTimeout: Bool { get { fatalError() } set { fatalError() } }
}
public extension CAMetalLayer {
    var colorspace: CGColorSpace? { get { fatalError() } set { fatalError() } }
}
public extension CAMetalLayer {
    var developerHUDProperties: [AnyHashable : Any]? { get { fatalError() } set { fatalError() } }
}
public extension CAMetalLayer {
    var displaySyncEnabled: Bool { get { fatalError() } set { fatalError() } }
}
public extension CAMetalLayer {
    var edrMetadata: CAEDRMetadata? { get { fatalError() } set { fatalError() } }
}
public extension CAOpenGLLayer {
    var colorspace: CGColorSpace? { get { fatalError() } set { fatalError() } }
}
public extension CAOpenGLLayer {
    var isAsynchronous: Bool { get { fatalError() } set { fatalError() } }
}
public extension CAOpenGLLayer {
    var wantsExtendedDynamicRangeContent: Bool { get { fatalError() } set { fatalError() } }
}
public extension CAPropertyAnimation {
    var valueFunction: CAValueFunction? { get { fatalError() } set { fatalError() } }
}
public extension CARemoteLayerClient {
    var clientId: UInt32 { fatalError() }
}
public extension CARemoteLayerClient {
    func invalidate() { fatalError() }
}
public extension CARemoteLayerClient {
    var layer: CALayer? { get { fatalError() } set { fatalError() } }
}
public extension CARemoteLayerServer {
    class func shared() -> CARemoteLayerServer { fatalError() }
}
public extension CARenderer {
    func addUpdate(_ r: CGRect) { fatalError() }
}
public extension CARenderer {
    var bounds: CGRect { get { fatalError() } set { fatalError() } }
}
public extension CARenderer {
    func endFrame() { fatalError() }
}
public extension CARenderer {
    var layer: CALayer? { get { fatalError() } set { fatalError() } }
}
public extension CARenderer {
    func nextFrameTime() -> CFTimeInterval { fatalError() }
}
public extension CARenderer {
    func render() { fatalError() }
}
public extension CARenderer {
    func updateBounds() -> CGRect { fatalError() }
}
public extension CAReplicatorLayer {
    var preservesDepth: Bool { get { fatalError() } set { fatalError() } }
}
public extension CAScrollLayer {
    func scroll(to r: CGRect) { fatalError() }
}
public extension CAScrollLayer {
    var scrollMode: CAScrollLayerScrollMode { get { fatalError() } set { fatalError() } }
}
public extension CAScrollLayerScrollMode {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CAScrollLayerScrollMode {
    static var both: CAScrollLayerScrollMode { fatalError() }
}
public extension CAScrollLayerScrollMode {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CAScrollLayerScrollMode {
    var hashValue: Int { fatalError() }
}
public extension CAScrollLayerScrollMode {
    static var horizontally: CAScrollLayerScrollMode { fatalError() }
}
public extension CAScrollLayerScrollMode {
    static var none: CAScrollLayerScrollMode { fatalError() }
}
public extension CAScrollLayerScrollMode {
    static var vertically: CAScrollLayerScrollMode { fatalError() }
}
public extension CAShapeLayer {
    var miterLimit: CGFloat { get { fatalError() } set { fatalError() } }
}
public extension CAShapeLayerFillRule {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CAShapeLayerFillRule {
    static var evenOdd: CAShapeLayerFillRule { fatalError() }
}
public extension CAShapeLayerFillRule {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CAShapeLayerFillRule {
    var hashValue: Int { fatalError() }
}
public extension CAShapeLayerFillRule {
    static var nonZero: CAShapeLayerFillRule { fatalError() }
}
public extension CAShapeLayerLineCap {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CAShapeLayerLineCap {
    static var butt: CAShapeLayerLineCap { fatalError() }
}
public extension CAShapeLayerLineCap {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CAShapeLayerLineCap {
    var hashValue: Int { fatalError() }
}
public extension CAShapeLayerLineCap {
    static var round: CAShapeLayerLineCap { fatalError() }
}
public extension CAShapeLayerLineCap {
    static var square: CAShapeLayerLineCap { fatalError() }
}
public extension CAShapeLayerLineJoin {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CAShapeLayerLineJoin {
    static var bevel: CAShapeLayerLineJoin { fatalError() }
}
public extension CAShapeLayerLineJoin {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CAShapeLayerLineJoin {
    var hashValue: Int { fatalError() }
}
public extension CAShapeLayerLineJoin {
    static var miter: CAShapeLayerLineJoin { fatalError() }
}
public extension CAShapeLayerLineJoin {
    static var round: CAShapeLayerLineJoin { fatalError() }
}
public extension CASpringAnimation {
    var allowsOverdamping: Bool { get { fatalError() } set { fatalError() } }
}
public extension CASpringAnimation {
    var bounce: CGFloat { fatalError() }
}
public extension CASpringAnimation {
    var perceptualDuration: CFTimeInterval { fatalError() }
}
public extension CATextLayer {
    var allowsFontSubpixelQuantization: Bool { get { fatalError() } set { fatalError() } }
}
public extension CATextLayerAlignmentMode {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CATextLayerAlignmentMode {
    static var center: CATextLayerAlignmentMode { fatalError() }
}
public extension CATextLayerAlignmentMode {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CATextLayerAlignmentMode {
    var hashValue: Int { fatalError() }
}
public extension CATextLayerAlignmentMode {
    static var justified: CATextLayerAlignmentMode { fatalError() }
}
public extension CATextLayerAlignmentMode {
    static var left: CATextLayerAlignmentMode { fatalError() }
}
public extension CATextLayerAlignmentMode {
    static var natural: CATextLayerAlignmentMode { fatalError() }
}
public extension CATextLayerAlignmentMode {
    static var right: CATextLayerAlignmentMode { fatalError() }
}
public extension CATextLayerTruncationMode {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CATextLayerTruncationMode {
    static var end: CATextLayerTruncationMode { fatalError() }
}
public extension CATextLayerTruncationMode {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CATextLayerTruncationMode {
    var hashValue: Int { fatalError() }
}
public extension CATextLayerTruncationMode {
    static var middle: CATextLayerTruncationMode { fatalError() }
}
public extension CATextLayerTruncationMode {
    static var none: CATextLayerTruncationMode { fatalError() }
}
public extension CATextLayerTruncationMode {
    static var start: CATextLayerTruncationMode { fatalError() }
}
public extension CATiledLayer {
    class func fadeDuration() -> CFTimeInterval { fatalError() }
}
public extension CATiledLayer {
    var levelsOfDetail: Int { get { fatalError() } set { fatalError() } }
}
public extension CATiledLayer {
    var levelsOfDetailBias: Int { get { fatalError() } set { fatalError() } }
}
public extension CATiledLayer {
    var tileSize: CGSize { get { fatalError() } set { fatalError() } }
}
public extension CATransaction {
    class func animationTimingFunction() -> CAMediaTimingFunction? { fatalError() }
}
public extension CATransaction {
    class func lock() { fatalError() }
}
public extension CATransaction {
    class func setAnimationTimingFunction(_ function: CAMediaTimingFunction?) { fatalError() }
}
public extension CATransaction {
    class func setValue(_ anObject: Any?, forKey key: String) { fatalError() }
}
public extension CATransaction {
    class func unlock() { fatalError() }
}
public extension CATransaction {
    class func value(forKey key: String) -> Any? { fatalError() }
}
public extension CATransition {
    var filter: Any? { get { fatalError() } set { fatalError() } }
}
public extension CATransitionSubtype {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CATransitionSubtype {
    static var fromBottom: CATransitionSubtype { fatalError() }
}
public extension CATransitionSubtype {
    static var fromLeft: CATransitionSubtype { fatalError() }
}
public extension CATransitionSubtype {
    static var fromRight: CATransitionSubtype { fatalError() }
}
public extension CATransitionSubtype {
    static var fromTop: CATransitionSubtype { fatalError() }
}
public extension CATransitionSubtype {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CATransitionSubtype {
    var hashValue: Int { fatalError() }
}
public extension CATransitionType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CATransitionType {
    static var fade: CATransitionType { fatalError() }
}
public extension CATransitionType {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CATransitionType {
    var hashValue: Int { fatalError() }
}
public extension CATransitionType {
    static var moveIn: CATransitionType { fatalError() }
}
public extension CATransitionType {
    static var push: CATransitionType { fatalError() }
}
public extension CATransitionType {
    static var reveal: CATransitionType { fatalError() }
}
public extension CAValueFunction {
    var name: CAValueFunctionName { fatalError() }
}
public extension CAValueFunctionName {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CAValueFunctionName {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CAValueFunctionName {
    var hashValue: Int { fatalError() }
}
public extension CAValueFunctionName {
    static var rotateX: CAValueFunctionName { fatalError() }
}
public extension CAValueFunctionName {
    static var rotateY: CAValueFunctionName { fatalError() }
}
public extension CAValueFunctionName {
    static var rotateZ: CAValueFunctionName { fatalError() }
}
public extension CAValueFunctionName {
    static var scale: CAValueFunctionName { fatalError() }
}
public extension CAValueFunctionName {
    static var scaleX: CAValueFunctionName { fatalError() }
}
public extension CAValueFunctionName {
    static var scaleY: CAValueFunctionName { fatalError() }
}
public extension CAValueFunctionName {
    static var scaleZ: CAValueFunctionName { fatalError() }
}
public extension CAValueFunctionName {
    static var translate: CAValueFunctionName { fatalError() }
}
public extension CAValueFunctionName {
    static var translateX: CAValueFunctionName { fatalError() }
}
public extension CAValueFunctionName {
    static var translateY: CAValueFunctionName { fatalError() }
}
public extension CAValueFunctionName {
    static var translateZ: CAValueFunctionName { fatalError() }
}
