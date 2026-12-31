// P27.12: CoreGraphics Apple-ABI surface stubs (missing types + members).

import Foundation
import CoreGraphics
@_silgen_name("pow") private func _cgPow(_ x: Double, _ y: Double) -> Double
@_silgen_name("sqrt") private func _cgSqrt(_ x: Double) -> Double
@_silgen_name("cbrt") private func _cgCbrt(_ x: Double) -> Double
@_silgen_name("sin") private func _cgSin(_ x: Double) -> Double
@_silgen_name("cos") private func _cgCos(_ x: Double) -> Double
@_silgen_name("tan") private func _cgTan(_ x: Double) -> Double
@_silgen_name("log2") private func _cgLog2(_ x: Double) -> Double
@_silgen_name("rint") private func _cgRint(_ x: Double) -> Double
@_silgen_name("atan2") private func _cgAtan2(_ y: Double, _ x: Double) -> Double
@_silgen_name("atan") private func _cgAtan(_ x: Double) -> Double
@_silgen_name("asin") private func _cgAsin(_ x: Double) -> Double
@_silgen_name("acos") private func _cgAcos(_ x: Double) -> Double

public func CGAffineTransformConcat(_ t1: CGAffineTransform, _ t2: CGAffineTransform) -> CGAffineTransform { fatalError() }
public func CGAffineTransformEqualToTransform(_ t1: CGAffineTransform, _ t2: CGAffineTransform) -> Bool { fatalError() }
public var CGAffineTransformIdentity: CGAffineTransform { fatalError() }
public func CGAffineTransformInvert(_ t: CGAffineTransform) -> CGAffineTransform { fatalError() }
public func CGAffineTransformIsIdentity(_ t: CGAffineTransform) -> Bool { fatalError() }
public func CGAffineTransformMake(_ a: CGFloat, _ b: CGFloat, _ c: CGFloat, _ d: CGFloat, _ tx: CGFloat, _ ty: CGFloat) -> CGAffineTransform { fatalError() }
public func CGAffineTransformMakeRotation(_ angle: CGFloat) -> CGAffineTransform { fatalError() }
public func CGAffineTransformMakeScale(_ sx: CGFloat, _ sy: CGFloat) -> CGAffineTransform { fatalError() }
public func CGAffineTransformMakeTranslation(_ tx: CGFloat, _ ty: CGFloat) -> CGAffineTransform { fatalError() }
public func CGAffineTransformRotate(_ t: CGAffineTransform, _ angle: CGFloat) -> CGAffineTransform { fatalError() }
public func CGAffineTransformScale(_ t: CGAffineTransform, _ sx: CGFloat, _ sy: CGFloat) -> CGAffineTransform { fatalError() }
public func CGAffineTransformTranslate(_ t: CGAffineTransform, _ tx: CGFloat, _ ty: CGFloat) -> CGAffineTransform { fatalError() }
public typealias CGBitmapContextReleaseDataCallback = (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Void
public struct CGBitmapInfo: OptionSet, Equatable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt32 = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public typealias CGCharCode = UInt16
public class CGColorConversionInfo: NSObject {
    public override init() { super.init() }
}
public enum CGColorConversionInfoTransformType: Int, Hashable {
    case transformApplySpace
    case transformFromSpace
    case transformToSpace
}
public struct CGColorDataFormat {
    public init() {}
}
public enum CGColorRenderingIntent: Int, Hashable {
    case absoluteColorimetric
    case defaultIntent
    case perceptual
    case relativeColorimetric
    case saturation
}
public func CGColorSpaceCopyBaseColorSpace(_ space: CGColorSpace) -> CGColorSpace { fatalError() }
public func CGColorSpaceCreateCopyWithStandardRange(_ s: CGColorSpace) -> CGColorSpace { fatalError() }
public func CGColorSpaceCreateDeviceCMYK() -> CGColorSpace { fatalError() }
public func CGColorSpaceCreateDeviceGray() -> CGColorSpace { return CGColorSpace(name: "deviceGray") }
public func CGColorSpaceCreateDeviceRGB() -> CGColorSpace { return CGColorSpace(name: "deviceRGB") }
public func CGColorSpaceCreateExtended(_ space: CGColorSpace) -> CGColorSpace? { fatalError() }
public func CGColorSpaceCreateExtendedLinearized(_ space: CGColorSpace) -> CGColorSpace? { fatalError() }
public func CGColorSpaceCreateLinearized(_ space: CGColorSpace) -> CGColorSpace? { fatalError() }
public func CGColorSpaceIsHLGBased(_ s: CGColorSpace) -> Bool { fatalError() }
public func CGColorSpaceIsPQBased(_ s: CGColorSpace) -> Bool { fatalError() }
public enum CGColorSpaceModel: Int, Hashable {
    case XYZ
    case cmyk
    case deviceN
    case indexed
    case lab
    case monochrome
    case pattern
    case rgb
    case unknown
}
public func CGColorSpaceUsesExtendedRange(_ space: CGColorSpace) -> Bool { fatalError() }
public func CGColorSpaceUsesITUR_2100TF(_: CGColorSpace) -> Bool { fatalError() }
public struct CGConfigureOption: OptionSet, Equatable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt32 = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public func CGContextDrawConicGradient(_ c: CGContext, _ gradient: CGGradient?, _ center: CGPoint, _ angle: CGFloat) { fatalError() }
public func CGContextGetEDRTargetHeadroom(_ c: CGContext) -> Float { fatalError() }
public class CGDataConsumer: NSObject {
    public override init() { super.init() }
}
public struct CGDataConsumerCallbacks {
    public init() {}
}
public typealias CGDataConsumerPutBytesCallback = (UnsafeMutableRawPointer?, UnsafeRawPointer, Int) -> Int
public typealias CGDataConsumerReleaseInfoCallback = (UnsafeMutableRawPointer?) -> Void
public class CGDataProvider: NSObject {
    public override init() { super.init() }
}
public struct CGDataProviderDirectCallbacks {
    public init() {}
}
public typealias CGDisplayStreamFrameAvailableHandler = (CGDisplayStreamFrameStatus, UInt64, IOSurfaceRef?, CGDisplayStreamUpdate?) -> Void
public enum CGDisplayStreamFrameStatus: Int, Hashable {
    case frameBlank
    case frameComplete
    case frameIdle
    case stopped
}
public class CGDisplayStreamUpdate: NSObject {
    public override init() { super.init() }
}
public enum CGDisplayStreamUpdateRectType: Int, Hashable {
    case dirtyRects
    case movedRects
    case reducedDirtyRects
    case refreshedRects
}
public enum CGError: Int, Hashable {
    case cannotComplete
    case failure
    case illegalArgument
    case invalidConnection
    case invalidContext
    case invalidOperation
    case noneAvailable
    case notImplemented
    case rangeCheck
    case success
    case typeCheck
}
public typealias CGErrorCallback = () -> Void
public func CGErrorSetCallback(_ callback: CGErrorCallback!) { fatalError() }
public class CGEvent: NSObject {
    public override init() { super.init() }
}
public typealias CGEventErr = CGError
public enum CGEventField: Int, Hashable {
    case eventSourceGroupID
    case eventSourceStateID
    case eventSourceUnixProcessID
    case eventSourceUserData
    case eventSourceUserID
    case eventTargetProcessSerialNumber
    case eventTargetUnixProcessID
    case eventUnacceleratedPointerMovementX
    case eventUnacceleratedPointerMovementY
    case keyboardEventAutorepeat
    case keyboardEventKeyboardType
    case keyboardEventKeycode
    case mouseEventButtonNumber
    case mouseEventClickState
    case mouseEventDeltaX
    case mouseEventDeltaY
    case mouseEventInstantMouser
    case mouseEventNumber
    case mouseEventPressure
    case mouseEventSubtype
    case mouseEventWindowUnderMousePointer
    case mouseEventWindowUnderMousePointerThatCanHandleThisEvent
    case scrollWheelEventAcceleratedDeltaAxis1
    case scrollWheelEventAcceleratedDeltaAxis2
    case scrollWheelEventDeltaAxis1
    case scrollWheelEventDeltaAxis2
    case scrollWheelEventDeltaAxis3
    case scrollWheelEventFixedPtDeltaAxis1
    case scrollWheelEventFixedPtDeltaAxis2
    case scrollWheelEventFixedPtDeltaAxis3
    case scrollWheelEventInstantMouser
    case scrollWheelEventIsContinuous
    case scrollWheelEventMomentumOptionPhase
    case scrollWheelEventMomentumPhase
    case scrollWheelEventPointDeltaAxis1
    case scrollWheelEventPointDeltaAxis2
    case scrollWheelEventPointDeltaAxis3
    case scrollWheelEventRawDeltaAxis1
    case scrollWheelEventRawDeltaAxis2
    case scrollWheelEventScrollCount
    case scrollWheelEventScrollPhase
    case tabletEventDeviceID
    case tabletEventPointButtons
    case tabletEventPointPressure
    case tabletEventPointX
    case tabletEventPointY
    case tabletEventPointZ
    case tabletEventRotation
    case tabletEventTangentialPressure
    case tabletEventTiltX
    case tabletEventTiltY
    case tabletEventVendor1
    case tabletEventVendor2
    case tabletEventVendor3
    case tabletProximityEventCapabilityMask
    case tabletProximityEventDeviceID
    case tabletProximityEventEnterProximity
    case tabletProximityEventPointerID
    case tabletProximityEventPointerType
    case tabletProximityEventSystemTabletID
    case tabletProximityEventTabletID
    case tabletProximityEventVendorID
    case tabletProximityEventVendorPointerSerialNumber
    case tabletProximityEventVendorPointerType
    case tabletProximityEventVendorUniqueID
}
public struct CGEventFilterMask: OptionSet, Equatable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt32 = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public struct CGEventFlags: OptionSet, Equatable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt32 = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public typealias CGEventMask = UInt64
public enum CGEventMouseSubtype: Int, Hashable {
    case defaultType
    case tabletPoint
    case tabletProximity
}
public class CGEventSource: NSObject {
    public override init() { super.init() }
}
public typealias CGEventSourceKeyboardType = UInt32
public enum CGEventSourceStateID: Int, Hashable {
    case combinedSessionState
    case hidSystemState
    case privateState
}
public enum CGEventSuppressionState: Int, Hashable {
    case eventSuppressionStateRemoteMouseDrag
    case eventSuppressionStateSuppressionInterval
    case numberOfEventSuppressionStates
}
public enum CGEventTapOptions: Int, Hashable {
    case defaultTap
    case listenOnly
}
public enum CGEventTapPlacement: Int, Hashable {
    case headInsertEventTap
    case tailAppendEventTap
}
public typealias CGEventTapProxy = OpaquePointer
public typealias CGEventTimestamp = UInt64
public enum CGEventType: Int, Hashable {
    case flagsChanged
    case keyDown
    case keyUp
    case leftMouseDown
    case leftMouseDragged
    case leftMouseUp
    case mouseMoved
    case null
    case otherMouseDown
    case otherMouseDragged
    case otherMouseUp
    case rightMouseDown
    case rightMouseDragged
    case rightMouseUp
    case scrollWheel
    case tabletPointer
    case tabletProximity
    case tapDisabledByTimeout
    case tapDisabledByUserInput
}
public class CGFont: NSObject {
    public override init() { super.init() }
}
public typealias CGFontIndex = UInt16
public enum CGFontPostScriptFormat: Int, Hashable {
    case type1
    case type3
    case type42
}
public class CGFunction: NSObject {
    public override init() { super.init() }
}
public struct CGFunctionCallbacks {
    public init() {}
}
public typealias CGFunctionEvaluateCallback = (UnsafeMutableRawPointer?, UnsafePointer<CGFloat>, UnsafeMutablePointer<CGFloat>) -> Void
public typealias CGFunctionReleaseInfoCallback = (UnsafeMutableRawPointer?) -> Void
public typealias CGGammaValue = Float
public enum CGGesturePhase: Int, Hashable {
    case began
    case cancelled
    case changed
    case ended
    case mayBegin
    case none
}
public func CGGetLastMouseDelta() -> (x: Int32, y: Int32) { fatalError() }
public typealias CGGlyph = CGFontIndex
public enum CGGlyphDeprecatedEnum: Int, Hashable {
    case max
    case min
}
public struct CGGradientDrawingOptions: OptionSet, Equatable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt32 = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public enum CGImageAlphaInfo: Int, Hashable {
    case alphaOnly
    case first
    case last
    case none
    case noneSkipFirst
    case noneSkipLast
    case premultipliedFirst
    case premultipliedLast
}
public enum CGImageByteOrderInfo: Int, Hashable {
    case order16Big
    case order16Little
    case order32Big
    case order32Little
    case orderDefault
    case orderMask
}
public func CGImageCreateCopyWithContentHeadroom(_ headroom: Float, _ image: CGImage) -> CGImage? { fatalError() }
public enum CGImagePixelFormatInfo: Int, Hashable {
    case RGB101010
    case RGB555
    case RGB565
    case RGBCIF10
    case mask
    case packed
}
public enum CGInterpolationQuality: Int, Hashable {
    case `default`
    case high
    case low
    case medium
    case none
}
public typealias CGKeyCode = UInt16
public class CGLayer: NSObject {
    public override init() { super.init() }
}
public enum CGMomentumScrollPhase: Int, Hashable {
    case begin
    case continuous
    case end
    case none
}
public enum CGMouseButton: Int, Hashable {
    case center
    case left
    case right
}
public typealias CGPDFInteger = Int
public func CGPDFObjectGetType(_ object: CGPDFObjectRef) -> CGPDFObjectType { fatalError() }
public func CGPDFObjectGetValue(_ object: CGPDFObjectRef, _ type: CGPDFObjectType, _ value: UnsafeMutableRawPointer?) -> Bool { fatalError() }
public typealias CGPDFObjectRef = OpaquePointer
public enum CGPDFObjectType: Int, Hashable {
    case array
    case boolean
    case dictionary
    case integer
    case name
    case null
    case real
    case stream
    case string
}
public enum CGPDFTagType: Int, Hashable {
    case TOC
    case TOCI
    case annotation
    case art
    case bibliography
    case blockQuote
    case caption
    case code
    case div
    case document
    case figure
    case form
    case formula
    case header
    case header1
    case header2
    case header3
    case header4
    case header5
    case header6
    case index
    case label
    case link
    case list
    case listBody
    case listItem
    case nonStructure
    case note
    case object
    case paragraph
    case part
    case `private`
    case quote
    case reference
    case ruby
    case rubyAnnotationText
    case rubyBaseText
    case rubyPunctuation
    case section
    case span
    case table
    case tableBody
    case tableDataCell
    case tableFooter
    case tableHeader
    case tableHeaderCell
    case tableRow
    case warichu
    case warichuPunctiation
    case warichuText
}
public class CGPSConverter: NSObject {
    public override init() { super.init() }
}
public enum CGPathFillRule: Int, Hashable {
    case evenOdd
    case winding
}
public struct CGPatternCallbacks {
    public init() {}
}
public typealias CGPatternDrawPatternCallback = (UnsafeMutableRawPointer?, CGContext) -> Void
public typealias CGPatternReleaseInfoCallback = (UnsafeMutableRawPointer?) -> Void
public enum CGPatternTiling: Int, Hashable {
    case constantSpacing
    case constantSpacingMinimalDistortion
    case noDistortion
}
public func CGPointApplyAffineTransform(_ point: CGPoint, _ t: CGAffineTransform) -> CGPoint { fatalError() }
public func CGPointEqualToPoint(_ point1: CGPoint, _ point2: CGPoint) -> Bool { fatalError() }
public func CGPointMake(_ x: CGFloat, _ y: CGFloat) -> CGPoint { fatalError() }
public var CGPointZero: CGPoint { fatalError() }
public func CGPreflightListenEventAccess() -> Bool { fatalError() }
public func CGPreflightPostEventAccess() -> Bool { fatalError() }
public func CGPreflightScreenCaptureAccess() -> Bool { fatalError() }
public func CGRectApplyAffineTransform(_ rect: CGRect, _ t: CGAffineTransform) -> CGRect { fatalError() }
public func CGRectContainsPoint(_ rect: CGRect, _ point: CGPoint) -> Bool { fatalError() }
public func CGRectContainsRect(_ rect1: CGRect, _ rect2: CGRect) -> Bool { fatalError() }
public struct CGScreenUpdateOperation: OptionSet, Equatable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt32 = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public enum CGScrollEventUnit: Int, Hashable {
    case line
    case pixel
}
public enum CGScrollPhase: Int, Hashable {
    case began
    case cancelled
    case changed
    case ended
    case mayBegin
}
public func CGShieldingWindowLevel() -> CGWindowLevel { fatalError() }
public func CGSizeApplyAffineTransform(_ size: CGSize, _ t: CGAffineTransform) -> CGSize { fatalError() }
public func CGSizeEqualToSize(_ size1: CGSize, _ size2: CGSize) -> Bool { fatalError() }
public func CGSizeMake(_ width: CGFloat, _ height: CGFloat) -> CGSize { fatalError() }
public var CGSizeZero: CGSize { fatalError() }
public enum CGTextDrawingMode: Int, Hashable {
    case clip
    case fill
    case fillClip
    case fillStroke
    case fillStrokeClip
    case invisible
    case stroke
    case strokeClip
}
public enum CGToneMapping: Int, Hashable {
    case `default`
    case exrGamma
    case imageSpecificLumaScaling
    case ituRecommended
    case none
    case referenceWhiteBased
}
public func CGVectorMake(_ dx: CGFloat, _ dy: CGFloat) -> CGVector { fatalError() }
public func CGWarpMouseCursorPosition(_ newCursorPosition: CGPoint) -> CGError { fatalError() }
public typealias CGWheelCount = UInt32
public enum CGWindowBackingType: Int, Hashable {
    case backingStoreBuffered
    case backingStoreNonretained
    case backingStoreRetained
}
public typealias CGWindowID = UInt32
public struct CGWindowImageOption: OptionSet, Equatable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt32 = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public typealias CGWindowLevel = Int32
public func CGWindowLevelForKey(_ key: CGWindowLevelKey) -> CGWindowLevel { fatalError() }
public enum CGWindowLevelKey: Int, Hashable {
    case assistiveTechHighWindow
    case backstopMenu
    case baseWindow
    case cursorWindow
    case desktopIconWindow
    case desktopWindow
    case dockWindow
    case draggingWindow
    case floatingWindow
    case helpWindow
    case mainMenuWindow
    case maximumWindow
    case minimumWindow
    case modalPanelWindow
    case normalWindow
    case numberOfWindowLevelKeys
    case overlayWindow
    case popUpMenuWindow
    case screenSaverWindow
    case statusWindow
    case tornOffMenuWindow
    case utilityWindow
}
public struct CGWindowListOption: OptionSet, Equatable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt32 = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public enum CGWindowSharingType: Int, Hashable {
    case none
    case readOnly
    case readWrite
}
public var CG_HDR_BT_2100: Int32 { fatalError() }
public class ColorSyncProfile: NSObject {
    public override init() { super.init() }
}
public class IOSurfaceRef: NSObject {
    public override init() { super.init() }
}
public func acos(_ x: CGFloat) -> CGFloat { return CGFloat(_cgAcos(Double(x))) }
public func acosh(_ x: CGFloat) -> CGFloat { fatalError() }
public func asin(_ x: CGFloat) -> CGFloat { return CGFloat(_cgAsin(Double(x))) }
public func asinh(_ x: CGFloat) -> CGFloat { fatalError() }
public func atan(_ x: CGFloat) -> CGFloat { return CGFloat(_cgAtan(Double(x))) }
public func atan2(_ lhs: CGFloat, _ rhs: CGFloat) -> CGFloat { return CGFloat(_cgAtan2(Double(lhs), Double(rhs))) }
public func atanh(_ x: CGFloat) -> CGFloat { fatalError() }
public func cbrt(_ x: CGFloat) -> CGFloat { return CGFloat(_cgCbrt(Double(x))) }
public func copysign(_ lhs: CGFloat, _ rhs: CGFloat) -> CGFloat { fatalError() }
public func cos(_ x: CGFloat) -> CGFloat { return CGFloat(_cgCos(Double(x))) }
public func cosh(_ x: CGFloat) -> CGFloat { fatalError() }
public func erf(_ x: CGFloat) -> CGFloat { fatalError() }
public func erfc(_ x: CGFloat) -> CGFloat { fatalError() }
public func exp(_ x: CGFloat) -> CGFloat { fatalError() }
public func exp2(_ x: CGFloat) -> CGFloat { fatalError() }
public func expm1(_ x: CGFloat) -> CGFloat { fatalError() }
public func fdim(_ lhs: CGFloat, _ rhs: CGFloat) -> CGFloat { fatalError() }
public func fmax(_ lhs: CGFloat, _ rhs: CGFloat) -> CGFloat { fatalError() }
public func fmin(_ lhs: CGFloat, _ rhs: CGFloat) -> CGFloat { fatalError() }
public func hypot(_ lhs: CGFloat, _ rhs: CGFloat) -> CGFloat { fatalError() }
public func ilogb(_ x: CGFloat) -> Int { fatalError() }
public func j0(_ x: CGFloat) -> CGFloat { fatalError() }
public func j1(_ x: CGFloat) -> CGFloat { fatalError() }
public func jn(_ n: Int, _ x: CGFloat) -> CGFloat { fatalError() }
public var kCGAssistiveTechHighWindowLevel: CGWindowLevel { fatalError() }
public var kCGBackstopMenuLevel: CGWindowLevel { fatalError() }
public var kCGBitmapByteOrder16Host: CGBitmapInfo { fatalError() }
public var kCGBitmapByteOrder32Host: CGBitmapInfo { fatalError() }
public var kCGDefaultHDRImageContentHeadroom: Float { fatalError() }
public var kCGDisplayBitsPerPixel: String { fatalError() }
public var kCGDisplayBitsPerSample: String { fatalError() }
public var kCGDisplayBlendNormal: Double { fatalError() }
public var kCGDisplayBlendSolidColor: Double { fatalError() }
public var kCGDisplayBytesPerRow: String { fatalError() }
public var kCGDisplayFadeReservationInvalidToken: Int32 { fatalError() }
public var kCGDisplayHeight: String { fatalError() }
public var kCGDisplayIOFlags: String { fatalError() }
public var kCGDisplayMode: String { fatalError() }
public var kCGDisplayModeIsInterlaced: String { fatalError() }
public var kCGDisplayModeIsSafeForHardware: String { fatalError() }
public var kCGDisplayModeIsStretched: String { fatalError() }
public var kCGDisplayModeIsTelevisionOutput: String { fatalError() }
public var kCGDisplayModeUsableForDesktopGUI: String { fatalError() }
public var kCGDisplayRefreshRate: String { fatalError() }
public var kCGDisplaySamplesPerPixel: String { fatalError() }
public var kCGDisplayWidth: String { fatalError() }
public var kCGDockWindowLevel: CGWindowLevel { fatalError() }
public var kCGDraggingWindowLevel: CGWindowLevel { fatalError() }
public var kCGFloatingWindowLevel: CGWindowLevel { fatalError() }
public var kCGFontIndexInvalid: CGFontIndex { fatalError() }
public var kCGFontIndexMax: CGFontIndex { fatalError() }
public var kCGGlyphMax: CGFontIndex { fatalError() }
public var kCGHelpWindowLevel: CGWindowLevel { fatalError() }
public var kCGIODisplayModeID: String { fatalError() }
public var kCGMainMenuWindowLevel: CGWindowLevel { fatalError() }
public var kCGModalPanelWindowLevel: CGWindowLevel { fatalError() }
public var kCGMouseDownEventMaskingDeadSwitchTimeout: Double { fatalError() }
public var kCGNormalWindowLevel: CGWindowLevel { fatalError() }
public var kCGNotifyEventTapAdded: String { fatalError() }
public var kCGNotifyEventTapRemoved: String { fatalError() }
public var kCGNotifyGUIConsoleSessionChanged: String { fatalError() }
public var kCGNotifyGUISessionUserChanged: String { fatalError() }
public var kCGNullWindowID: CGWindowID { fatalError() }
public var kCGNumReservedBaseWindowLevels: Int32 { fatalError() }
public var kCGNumReservedWindowLevels: Int32 { fatalError() }
public var kCGOverlayWindowLevel: CGWindowLevel { fatalError() }
public var kCGPopUpMenuWindowLevel: CGWindowLevel { fatalError() }
public var kCGScreenSaverWindowLevel: CGWindowLevel { fatalError() }
public var kCGSessionConsoleSetKey: String { fatalError() }
public var kCGSessionLoginDoneKey: String { fatalError() }
public var kCGSessionOnConsoleKey: String { fatalError() }
public var kCGSessionUserIDKey: String { fatalError() }
public var kCGSessionUserNameKey: String { fatalError() }
public var kCGStatusWindowLevel: CGWindowLevel { fatalError() }
public var kCGTornOffMenuWindowLevel: CGWindowLevel { fatalError() }
public var kCGUtilityWindowLevel: CGWindowLevel { fatalError() }
public func ldexp(_ x: CGFloat, _ n: Int) -> CGFloat { fatalError() }
public func lgamma(_ x: CGFloat) -> (CGFloat, Int) { fatalError() }
public func log(_ x: CGFloat) -> CGFloat { fatalError() }
public func log10(_ x: CGFloat) -> CGFloat { fatalError() }
public func log1p(_ x: CGFloat) -> CGFloat { fatalError() }
public func log2(_ x: CGFloat) -> CGFloat { return CGFloat(_cgLog2(Double(x))) }
public func logb(_ x: CGFloat) -> CGFloat { fatalError() }
public func nan(_ tag: String) -> CGFloat { fatalError() }
public func nearbyint(_ x: CGFloat) -> CGFloat { fatalError() }
public func nextafter(_ lhs: CGFloat, _ rhs: CGFloat) -> CGFloat { fatalError() }
public func pow(_ lhs: CGFloat, _ rhs: CGFloat) -> CGFloat { return CGFloat(_cgPow(Double(lhs), Double(rhs))) }
public func remquo(_ x: CGFloat, _ y: CGFloat) -> (CGFloat, Int) { fatalError() }
public func rint(_ x: CGFloat) -> CGFloat { return CGFloat(_cgRint(Double(x))) }
public func sin(_ x: CGFloat) -> CGFloat { return CGFloat(_cgSin(Double(x))) }
public func sinh(_ x: CGFloat) -> CGFloat { fatalError() }
public func tan(_ x: CGFloat) -> CGFloat { return CGFloat(_cgTan(Double(x))) }
public func tanh(_ x: CGFloat) -> CGFloat { fatalError() }
public func tgamma(_ x: CGFloat) -> CGFloat { fatalError() }
public func y0(_ x: CGFloat) -> CGFloat { fatalError() }
public func y1(_ x: CGFloat) -> CGFloat { fatalError() }
public func yn(_ n: Int, _ x: CGFloat) -> CGFloat { fatalError() }
public extension CGBitmapInfo {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGBitmapInfo {
    static var alphaInfoMask: CGBitmapInfo { fatalError() }
}
public extension CGBitmapInfo {
    static var byteOrder16Big: CGBitmapInfo { fatalError() }
}
public extension CGBitmapInfo {
    static var byteOrder16Little: CGBitmapInfo { fatalError() }
}
public extension CGBitmapInfo {
    static var byteOrder32Big: CGBitmapInfo { fatalError() }
}
public extension CGBitmapInfo {
    static var byteOrder32Little: CGBitmapInfo { fatalError() }
}
public extension CGBitmapInfo {
    static var byteOrderDefault: CGBitmapInfo { fatalError() }
}
public extension CGBitmapInfo {
    static var byteOrderMask: CGBitmapInfo { fatalError() }
}
public extension CGBitmapInfo {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension CGBitmapInfo {
    static var floatComponents: CGBitmapInfo { fatalError() }
}
public extension CGBitmapInfo {
    static var floatInfoMask: CGBitmapInfo { fatalError() }
}
public extension CGBitmapInfo {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension CGBitmapInfo {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension CGBitmapInfo {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension CGBitmapInfo {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension CGBitmapInfo {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension CGBitmapInfo {
    var isEmpty: Bool { fatalError() }
}
public extension CGBitmapInfo {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension CGBitmapInfo {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CGBitmapInfo {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension CGBitmapInfo {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CGBitmapInfo {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension CGBitmapInfo {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension CGBitmapInfo {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension CGBitmapInfo {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension CGColor {
    func copy() -> CGColor? { fatalError() }
}
public extension CGColor {
    func copy(alpha: CGFloat) -> CGColor? { fatalError() }
}
public extension CGColor {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGColor {
    var hashValue: Int { fatalError() }
}
public extension CGColor {
    var numberOfComponents: Int { fatalError() }
}
public extension CGColor {
    var pattern: CGPattern? { fatalError() }
}
public extension CGColorConversionInfo {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGColorConversionInfo {
    var hashValue: Int { fatalError() }
}
public extension CGColorConversionInfoTransformType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGColorConversionInfoTransformType {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGColorConversionInfoTransformType {
    var hashValue: Int { fatalError() }
}
public extension CGColorDataFormat {
    var bitmap_info: CGBitmapInfo { fatalError() }
}
public extension CGColorDataFormat {
    var bits_per_component: Int { fatalError() }
}
public extension CGColorDataFormat {
    var bytes_per_row: Int { fatalError() }
}
public extension CGColorDataFormat {
    var colorspace_info: Unmanaged<CFTypeRef>! { fatalError() }
}
public extension CGColorDataFormat {
    var decode: UnsafeMutablePointer<CGFloat>! { fatalError() }
}
public extension CGColorDataFormat {
    var intent: CGColorRenderingIntent { fatalError() }
}
public extension CGColorDataFormat {
    var version: UInt32 { fatalError() }
}
public extension CGColorRenderingIntent {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGColorRenderingIntent {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGColorRenderingIntent {
    var hashValue: Int { fatalError() }
}
public extension CGColorSpace {
    var baseColorSpace: CGColorSpace? { fatalError() }
}
public extension CGColorSpace {
    var colorTable: [UInt8]? { fatalError() }
}
public extension CGColorSpace {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGColorSpace {
    var hashValue: Int { fatalError() }
}
public extension CGColorSpace {
    func isHDR() -> Bool { fatalError() }
}
public extension CGColorSpace {
    var isWideGamutRGB: Bool { fatalError() }
}
public extension CGColorSpace {
    var supportsOutput: Bool { fatalError() }
}
public extension CGColorSpaceModel {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGColorSpaceModel {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGColorSpaceModel {
    var hashValue: Int { fatalError() }
}
public extension CGConfigureOption {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGConfigureOption {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension CGConfigureOption {
    static var forAppOnly: CGConfigureOption { fatalError() }
}
public extension CGConfigureOption {
    static var forSession: CGConfigureOption { fatalError() }
}
public extension CGConfigureOption {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension CGConfigureOption {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension CGConfigureOption {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension CGConfigureOption {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension CGConfigureOption {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension CGConfigureOption {
    var isEmpty: Bool { fatalError() }
}
public extension CGConfigureOption {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension CGConfigureOption {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CGConfigureOption {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension CGConfigureOption {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CGConfigureOption {
    static var permanently: CGConfigureOption { fatalError() }
}
public extension CGConfigureOption {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension CGConfigureOption {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension CGConfigureOption {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension CGConfigureOption {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension CGContext {
    func addLines(between points: [CGPoint]) { fatalError() }
}
public extension CGContext {
    func addRects(_ rects: [CGRect]) { fatalError() }
}
public extension CGContext {
    var alphaInfo: CGImageAlphaInfo { fatalError() }
}
public extension CGContext {
    func beginPage(mediaBox: UnsafePointer<CGRect>?) { fatalError() }
}
public extension CGContext {
    var bitmapInfo: CGBitmapInfo { fatalError() }
}
public extension CGContext {
    var bitsPerComponent: Int { fatalError() }
}
public extension CGContext {
    var bitsPerPixel: Int { fatalError() }
}
public extension CGContext {
    var boundingBoxOfClipPath: CGRect { fatalError() }
}
public extension CGContext {
    var boundingBoxOfPath: CGRect { fatalError() }
}
public extension CGContext {
    var bytesPerRow: Int { fatalError() }
}
public extension CGContext {
    func closePDF() { fatalError() }
}
public extension CGContext {
    var colorSpace: CGColorSpace? { fatalError() }
}
public extension CGContext {
    func convertToDeviceSpace(_ rect: CGRect) -> CGRect { fatalError() }
}
public extension CGContext {
    func convertToUserSpace(_ rect: CGRect) -> CGRect { fatalError() }
}
public extension CGContext {
    var currentPointOfPath: CGPoint { fatalError() }
}
public extension CGContext {
    var data: UnsafeMutableRawPointer? { fatalError() }
}
public extension CGContext {
    func drawShading(_ shading: CGShading) { fatalError() }
}
public extension CGContext {
    func endPDFPage() { fatalError() }
}
public extension CGContext {
    func endPage() { fatalError() }
}
public extension CGContext {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGContext {
    var hashValue: Int { fatalError() }
}
public extension CGContext {
    var interpolationQuality: CGInterpolationQuality { get { fatalError() } set { fatalError() } }
}
public extension CGContext {
    var isPathEmpty: Bool { fatalError() }
}
public extension CGContext {
    var path: CGPath? { fatalError() }
}
public extension CGContext {
    func pathContains(_ point: CGPoint, mode: CGPathDrawingMode) -> Bool { fatalError() }
}
public extension CGContext {
    func replacePathWithStrokedPath() { fatalError() }
}
public extension CGContext {
    func resetClip() { fatalError() }
}
public extension CGContext {
    func setAllowsFontSmoothing(_ allowsFontSmoothing: Bool) { fatalError() }
}
public extension CGContext {
    func setAllowsFontSubpixelPositioning(_ allowsFontSubpixelPositioning: Bool) { fatalError() }
}
public extension CGContext {
    func setAllowsFontSubpixelQuantization(_ allowsFontSubpixelQuantization: Bool) { fatalError() }
}
public extension CGContext {
    func setCharacterSpacing(_ spacing: CGFloat) { fatalError() }
}
public extension CGContext {
    func setEDRTargetHeadroom(_ headroom: Float) -> Bool { fatalError() }
}
public extension CGContext {
    func setFillPattern(_ pattern: CGPattern, colorComponents components: UnsafePointer<CGFloat>) { fatalError() }
}
public extension CGContext {
    func setFlatness(_ flatness: CGFloat) { fatalError() }
}
public extension CGContext {
    func setFont(_ font: CGFont) { fatalError() }
}
public extension CGContext {
    func setFontSize(_ size: CGFloat) { fatalError() }
}
public extension CGContext {
    func setRenderingIntent(_ intent: CGColorRenderingIntent) { fatalError() }
}
public extension CGContext {
    func setShouldSmoothFonts(_ shouldSmoothFonts: Bool) { fatalError() }
}
public extension CGContext {
    func setShouldSubpixelPositionFonts(_ shouldSubpixelPositionFonts: Bool) { fatalError() }
}
public extension CGContext {
    func setShouldSubpixelQuantizeFonts(_ shouldSubpixelQuantizeFonts: Bool) { fatalError() }
}
public extension CGContext {
    func setStrokePattern(_ pattern: CGPattern, colorComponents components: UnsafePointer<CGFloat>) { fatalError() }
}
public extension CGContext {
    func setTextDrawingMode(_ mode: CGTextDrawingMode) { fatalError() }
}
public extension CGContext {
    func showGlyphs(_ glyphs: [CGGlyph], at positions: [CGPoint]) { fatalError() }
}
public extension CGContext {
    func strokeLineSegments(between points: [CGPoint]) { fatalError() }
}
public extension CGContext {
    func synchronize() { fatalError() }
}
public extension CGContext {
    var textMatrix: CGAffineTransform { get { fatalError() } set { fatalError() } }
}
public extension CGContext {
    var textPosition: CGPoint { get { fatalError() } set { fatalError() } }
}
public extension CGContext {
    var userSpaceToDeviceSpaceTransform: CGAffineTransform { fatalError() }
}
public extension CGDataConsumer {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGDataConsumer {
    var hashValue: Int { fatalError() }
}
public extension CGDataConsumerCallbacks {
    var putBytes: CGDataConsumerPutBytesCallback? { fatalError() }
}
public extension CGDataConsumerCallbacks {
    var releaseConsumer: CGDataConsumerReleaseInfoCallback? { fatalError() }
}
public extension CGDataProvider {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGDataProvider {
    var hashValue: Int { fatalError() }
}
public extension CGDataProvider {
    var info: UnsafeMutableRawPointer? { fatalError() }
}
public extension CGDataProviderDirectCallbacks {
    var version: UInt32 { fatalError() }
}
public extension CGDisplayMode {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGDisplayMode {
    static func == (left: Self, right: Self) -> Bool { fatalError() }
}
public extension CGDisplayMode {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGDisplayMode {
    var hashValue: Int { fatalError() }
}
public extension CGDisplayMode {
    var ioDisplayModeID: Int32 { fatalError() }
}
public extension CGDisplayMode {
    var ioFlags: UInt32 { fatalError() }
}
public extension CGDisplayMode {
    func isUsableForDesktopGUI() -> Bool { fatalError() }
}
public extension CGDisplayMode {
    var pixelHeight: Int { fatalError() }
}
public extension CGDisplayMode {
    var pixelWidth: Int { fatalError() }
}
public extension CGDisplayMode {
    var refreshRate: Double { fatalError() }
}
public extension CGDisplayStreamFrameStatus {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGDisplayStreamFrameStatus {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGDisplayStreamFrameStatus {
    var hashValue: Int { fatalError() }
}
public extension CGDisplayStreamUpdate {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGDisplayStreamUpdate {
    var hashValue: Int { fatalError() }
}
public extension CGDisplayStreamUpdateRectType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGDisplayStreamUpdateRectType {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGDisplayStreamUpdateRectType {
    var hashValue: Int { fatalError() }
}
public extension CGError {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGError {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGError {
    var hashValue: Int { fatalError() }
}
public extension CGEvent {
    func copy() -> CGEvent? { fatalError() }
}
public extension CGEvent {
    var flags: CGEventFlags { get { fatalError() } set { fatalError() } }
}
public extension CGEvent {
    func getDoubleValueField(_ field: CGEventField) -> Double { fatalError() }
}
public extension CGEvent {
    func getIntegerValueField(_ field: CGEventField) -> Int64 { fatalError() }
}
public extension CGEvent {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGEvent {
    var hashValue: Int { fatalError() }
}
public extension CGEvent {
    var location: CGPoint { get { fatalError() } set { fatalError() } }
}
public extension CGEvent {
    func postToPSN(processSerialNumber: UnsafeMutableRawPointer?) { fatalError() }
}
public extension CGEvent {
    func postToPid(_ pid: pid_t) { fatalError() }
}
public extension CGEvent {
    func setDoubleValueField(_ field: CGEventField, value: Double) { fatalError() }
}
public extension CGEvent {
    func setIntegerValueField(_ field: CGEventField, value: Int64) { fatalError() }
}
public extension CGEvent {
    func setSource(_ source: CGEventSource?) { fatalError() }
}
public extension CGEvent {
    func tapPostEvent(_ proxy: CGEventTapProxy?) { fatalError() }
}
public extension CGEvent {
    var timestamp: CGEventTimestamp { get { fatalError() } set { fatalError() } }
}
public extension CGEvent {
    var type: CGEventType { get { fatalError() } set { fatalError() } }
}
public extension CGEvent {
    var unflippedLocation: CGPoint { fatalError() }
}
public extension CGEventField {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGEventField {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGEventField {
    var hashValue: Int { fatalError() }
}
public extension CGEventFilterMask {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGEventFilterMask {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension CGEventFilterMask {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension CGEventFilterMask {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension CGEventFilterMask {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension CGEventFilterMask {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension CGEventFilterMask {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension CGEventFilterMask {
    var isEmpty: Bool { fatalError() }
}
public extension CGEventFilterMask {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension CGEventFilterMask {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CGEventFilterMask {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension CGEventFilterMask {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CGEventFilterMask {
    static var permitLocalKeyboardEvents: CGEventFilterMask { fatalError() }
}
public extension CGEventFilterMask {
    static var permitLocalMouseEvents: CGEventFilterMask { fatalError() }
}
public extension CGEventFilterMask {
    static var permitSystemDefinedEvents: CGEventFilterMask { fatalError() }
}
public extension CGEventFilterMask {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension CGEventFilterMask {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension CGEventFilterMask {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension CGEventFilterMask {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension CGEventFlags {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGEventFlags {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension CGEventFlags {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension CGEventFlags {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension CGEventFlags {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension CGEventFlags {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension CGEventFlags {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension CGEventFlags {
    var isEmpty: Bool { fatalError() }
}
public extension CGEventFlags {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension CGEventFlags {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CGEventFlags {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension CGEventFlags {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CGEventFlags {
    static var maskAlphaShift: CGEventFlags { fatalError() }
}
public extension CGEventFlags {
    static var maskAlternate: CGEventFlags { fatalError() }
}
public extension CGEventFlags {
    static var maskCommand: CGEventFlags { fatalError() }
}
public extension CGEventFlags {
    static var maskControl: CGEventFlags { fatalError() }
}
public extension CGEventFlags {
    static var maskHelp: CGEventFlags { fatalError() }
}
public extension CGEventFlags {
    static var maskNonCoalesced: CGEventFlags { fatalError() }
}
public extension CGEventFlags {
    static var maskNumericPad: CGEventFlags { fatalError() }
}
public extension CGEventFlags {
    static var maskSecondaryFn: CGEventFlags { fatalError() }
}
public extension CGEventFlags {
    static var maskShift: CGEventFlags { fatalError() }
}
public extension CGEventFlags {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension CGEventFlags {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension CGEventFlags {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension CGEventFlags {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension CGEventMouseSubtype {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGEventMouseSubtype {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGEventMouseSubtype {
    var hashValue: Int { fatalError() }
}
public extension CGEventSource {
    class func buttonState(_ stateID: CGEventSourceStateID, button: CGMouseButton) -> Bool { fatalError() }
}
public extension CGEventSource {
    class func counterForEventType(_ stateID: CGEventSourceStateID, eventType: CGEventType) -> UInt32 { fatalError() }
}
public extension CGEventSource {
    class func flagsState(_ stateID: CGEventSourceStateID) -> CGEventFlags { fatalError() }
}
public extension CGEventSource {
    func getLocalEventsFilterDuringSuppressionState(_ state: CGEventSuppressionState) -> CGEventFilterMask { fatalError() }
}
public extension CGEventSource {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGEventSource {
    var hashValue: Int { fatalError() }
}
public extension CGEventSource {
    class func keyState(_ stateID: CGEventSourceStateID, key: CGKeyCode) -> Bool { fatalError() }
}
public extension CGEventSource {
    var keyboardType: CGEventSourceKeyboardType { get { fatalError() } set { fatalError() } }
}
public extension CGEventSource {
    var pixelsPerLine: Double { get { fatalError() } set { fatalError() } }
}
public extension CGEventSource {
    func setLocalEventsFilterDuringSuppressionState(_ filter: CGEventFilterMask, state: CGEventSuppressionState) { fatalError() }
}
public extension CGEventSource {
    var sourceStateID: CGEventSourceStateID { fatalError() }
}
public extension CGEventSource {
    var userData: Int64 { get { fatalError() } set { fatalError() } }
}
public extension CGEventSourceStateID {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGEventSourceStateID {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGEventSourceStateID {
    var hashValue: Int { fatalError() }
}
public extension CGEventSuppressionState {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGEventSuppressionState {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGEventSuppressionState {
    var hashValue: Int { fatalError() }
}
public extension CGEventTapOptions {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGEventTapOptions {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGEventTapOptions {
    var hashValue: Int { fatalError() }
}
public extension CGEventTapPlacement {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGEventTapPlacement {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGEventTapPlacement {
    var hashValue: Int { fatalError() }
}
public extension CGEventType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGEventType {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGEventType {
    var hashValue: Int { fatalError() }
}
public extension CGFont {
    var ascent: Int32 { return _dwAscent }
}
public extension CGFont {
    func canCreatePostScriptSubset(_ format: CGFontPostScriptFormat) -> Bool { return _dwCanCreatePostScriptSubset(format) }
}
public extension CGFont {
    var capHeight: Int32 { return _dwCapHeight }
}
public extension CGFont {
    var descent: Int32 { return _dwDescent }
}
public extension CGFont {
    var fontBBox: CGRect { return _dwBBox }
}
public extension CGFont {
    func getGlyphAdvances(glyphs: UnsafePointer<CGGlyph>, count: Int, advances: UnsafeMutablePointer<Int32>) -> Bool { return _dwGetGlyphAdvances(glyphs: glyphs, count: count, advances: advances) }
}
public extension CGFont {
    func getGlyphBBoxes(glyphs: UnsafePointer<CGGlyph>, count: Int, bboxes: UnsafeMutablePointer<CGRect>) -> Bool { return _dwGetGlyphBBoxes(glyphs: glyphs, count: count, bboxes: bboxes) }
}
public extension CGFont {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGFont {
    var hashValue: Int { fatalError() }
}
public extension CGFont {
    var italicAngle: CGFloat { return _dwItalicAngle }
}
public extension CGFont {
    var leading: Int32 { return _dwLeading }
}
public extension CGFont {
    var numberOfGlyphs: Int { return _dwNumGlyphs }
}
public extension CGFont {
    var stemV: CGFloat { return _dwStemV }
}
public extension CGFont {
    var unitsPerEm: Int32 { return _dwUnitsPerEm }
}
public extension CGFont {
    var xHeight: Int32 { return _dwXHeight }
}
public extension CGFontPostScriptFormat {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGFontPostScriptFormat {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGFontPostScriptFormat {
    var hashValue: Int { fatalError() }
}
public extension CGFunction {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGFunction {
    var hashValue: Int { fatalError() }
}
public extension CGFunctionCallbacks {
    var evaluate: CGFunctionEvaluateCallback? { fatalError() }
}
public extension CGFunctionCallbacks {
    var releaseInfo: CGFunctionReleaseInfoCallback? { fatalError() }
}
public extension CGFunctionCallbacks {
    var version: UInt32 { fatalError() }
}
public extension CGGesturePhase {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGGesturePhase {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGGesturePhase {
    var hashValue: Int { fatalError() }
}
public extension CGGlyphDeprecatedEnum {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGGlyphDeprecatedEnum {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGGlyphDeprecatedEnum {
    var hashValue: Int { fatalError() }
}
public extension CGGradient {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGGradient {
    var hashValue: Int { fatalError() }
}
public extension CGGradientDrawingOptions {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGGradientDrawingOptions {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension CGGradientDrawingOptions {
    static var drawsAfterEndLocation: CGGradientDrawingOptions { fatalError() }
}
public extension CGGradientDrawingOptions {
    static var drawsBeforeStartLocation: CGGradientDrawingOptions { fatalError() }
}
public extension CGGradientDrawingOptions {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension CGGradientDrawingOptions {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension CGGradientDrawingOptions {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension CGGradientDrawingOptions {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension CGGradientDrawingOptions {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension CGGradientDrawingOptions {
    var isEmpty: Bool { fatalError() }
}
public extension CGGradientDrawingOptions {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension CGGradientDrawingOptions {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CGGradientDrawingOptions {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension CGGradientDrawingOptions {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CGGradientDrawingOptions {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension CGGradientDrawingOptions {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension CGGradientDrawingOptions {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension CGGradientDrawingOptions {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension CGImage {
    var alphaInfo: CGImageAlphaInfo { fatalError() }
}
public extension CGImage {
    var bitmapInfo: CGBitmapInfo { fatalError() }
}
public extension CGImage {
    var byteOrderInfo: CGImageByteOrderInfo { fatalError() }
}
public extension CGImage {
    var colorSpace: CGColorSpace? { fatalError() }
}
public extension CGImage {
    var containsImageSpecificToneMappingMetadata: Bool { fatalError() }
}
public extension CGImage {
    var contentHeadroom: Float { fatalError() }
}
public extension CGImage {
    func copy() -> CGImage? { fatalError() }
}
public extension CGImage {
    func copy(colorSpace space: CGColorSpace) -> CGImage? { fatalError() }
}
public extension CGImage {
    func copy(maskingColorComponents components: [CGFloat]) -> CGImage? { fatalError() }
}
public extension CGImage {
    func cropping(to rect: CGRect) -> CGImage? { fatalError() }
}
public extension CGImage {
    var dataProvider: CGDataProvider? { fatalError() }
}
public extension CGImage {
    var decode: UnsafePointer<CGFloat>? { fatalError() }
}
public extension CGImage {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGImage {
    var hashValue: Int { fatalError() }
}
public extension CGImage {
    var isMask: Bool { fatalError() }
}
public extension CGImage {
    func masking(_ mask: CGImage) -> CGImage? { fatalError() }
}
public extension CGImage {
    var pixelFormatInfo: CGImagePixelFormatInfo { fatalError() }
}
public extension CGImage {
    var renderingIntent: CGColorRenderingIntent { fatalError() }
}
public extension CGImage {
    var shouldInterpolate: Bool { fatalError() }
}
public extension CGImage {
    var shouldToneMap: Bool { fatalError() }
}
public extension CGImageAlphaInfo {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGImageAlphaInfo {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGImageAlphaInfo {
    var hashValue: Int { fatalError() }
}
public extension CGImageByteOrderInfo {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGImageByteOrderInfo {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGImageByteOrderInfo {
    var hashValue: Int { fatalError() }
}
public extension CGImagePixelFormatInfo {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGImagePixelFormatInfo {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGImagePixelFormatInfo {
    var hashValue: Int { fatalError() }
}
public extension CGInterpolationQuality {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGInterpolationQuality {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGInterpolationQuality {
    var hashValue: Int { fatalError() }
}
public extension CGLayer {
    var context: CGContext? { fatalError() }
}
public extension CGLayer {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGLayer {
    var hashValue: Int { fatalError() }
}
public extension CGLayer {
    var size: CGSize { fatalError() }
}
public extension CGMomentumScrollPhase {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGMomentumScrollPhase {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGMomentumScrollPhase {
    var hashValue: Int { fatalError() }
}
public extension CGMouseButton {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGMouseButton {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGMouseButton {
    var hashValue: Int { fatalError() }
}
public extension CGMutablePath {
    func addRects(_ rects: [CGRect], transform: CGAffineTransform = .identity) { fatalError() }
}
public extension CGMutablePath {
    func addRelativeArc(center: CGPoint, radius: CGFloat, startAngle: CGFloat, delta: CGFloat, transform: CGAffineTransform = .identity) { fatalError() }
}
public extension CGPDFObjectType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGPDFObjectType {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGPDFObjectType {
    var hashValue: Int { fatalError() }
}
public extension CGPDFTagType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGPDFTagType {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGPDFTagType {
    var hashValue: Int { fatalError() }
}
public extension CGPDFTagType {
    var name: UnsafePointer<CChar> { fatalError() }
}
public extension CGPSConverter {
    func abort() -> Bool { fatalError() }
}
public extension CGPSConverter {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGPSConverter {
    var hashValue: Int { fatalError() }
}
public extension CGPSConverter {
    var isConverting: Bool { fatalError() }
}
public extension CGPath {
    func applyWithBlock(_ block: (UnsafePointer<CGPathElement>) -> Void) {
        // CGPathElement is an imported C struct; build a C-compatible element
        // (type + points pointer) for each path element.
        var storage: [CGPathElement] = []
        self.apply { el in
            storage.append(el)
            storage.withUnsafeBufferPointer { buf in
                if let base = buf.baseAddress { block(base) }
            }
            storage.removeAll(keepingCapacity: true)
        }
    }
}
public extension CGPath {
    func componentsSeparated(using rule: CGPathFillRule = .winding) -> [CGPath] { fatalError() }
}
public extension CGPath {
    var currentPoint: CGPoint { fatalError() }
}
public extension CGPath {
    func flattened(threshold: CGFloat) -> CGPath { fatalError() }
}
public extension CGPath {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGPath {
    var hashValue: Int { fatalError() }
}
public extension CGPath {
    func intersection(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath { fatalError() }
}
public extension CGPath {
    func intersects(_ other: CGPath, using rule: CGPathFillRule = .winding) -> Bool { fatalError() }
}
public extension CGPath {
    func isRect(_ rect: UnsafeMutablePointer<CGRect>?) -> Bool { fatalError() }
}
public extension CGPath {
    func lineIntersection(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath { fatalError() }
}
public extension CGPath {
    func lineSubtracting(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath { fatalError() }
}
public extension CGPath {
    func normalized(using rule: CGPathFillRule = .winding) -> CGPath { fatalError() }
}
public extension CGPath {
    func subtracting(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath { fatalError() }
}
public extension CGPath {
    func symmetricDifference(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath { fatalError() }
}
public extension CGPath {
    func union(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath { fatalError() }
}
public extension CGPathFillRule {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGPathFillRule { typealias RawValue = Int }
public extension CGPathFillRule {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGPathFillRule {
    var hashValue: Int { fatalError() }
}
public extension CGPathFillRule {
    var rawValue: Int { fatalError() }
}
public extension CGPattern {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGPattern {
    var hashValue: Int { fatalError() }
}
public extension CGPatternCallbacks {
    var drawPattern: CGPatternDrawPatternCallback? { fatalError() }
}
public extension CGPatternCallbacks {
    var releaseInfo: CGPatternReleaseInfoCallback? { fatalError() }
}
public extension CGPatternCallbacks {
    var version: UInt32 { fatalError() }
}
public extension CGPatternTiling {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGPatternTiling {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGPatternTiling {
    var hashValue: Int { fatalError() }
}
public extension CGScreenUpdateOperation {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGScreenUpdateOperation {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension CGScreenUpdateOperation {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension CGScreenUpdateOperation {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension CGScreenUpdateOperation {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension CGScreenUpdateOperation {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension CGScreenUpdateOperation {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension CGScreenUpdateOperation {
    var isEmpty: Bool { fatalError() }
}
public extension CGScreenUpdateOperation {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension CGScreenUpdateOperation {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CGScreenUpdateOperation {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension CGScreenUpdateOperation {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CGScreenUpdateOperation {
    static var move: CGScreenUpdateOperation { fatalError() }
}
public extension CGScreenUpdateOperation {
    static var reducedDirtyRectangleCount: CGScreenUpdateOperation { fatalError() }
}
public extension CGScreenUpdateOperation {
    static var refresh: CGScreenUpdateOperation { fatalError() }
}
public extension CGScreenUpdateOperation {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension CGScreenUpdateOperation {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension CGScreenUpdateOperation {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension CGScreenUpdateOperation {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension CGScrollEventUnit {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGScrollEventUnit {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGScrollEventUnit {
    var hashValue: Int { fatalError() }
}
public extension CGScrollPhase {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGScrollPhase {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGScrollPhase {
    var hashValue: Int { fatalError() }
}
public extension CGShading {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGShading {
    var hashValue: Int { fatalError() }
}
public extension CGTextDrawingMode {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGTextDrawingMode {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGTextDrawingMode {
    var hashValue: Int { fatalError() }
}
public extension CGToneMapping {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGToneMapping {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGToneMapping {
    var hashValue: Int { fatalError() }
}
public extension CGWindowBackingType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGWindowBackingType {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGWindowBackingType {
    var hashValue: Int { fatalError() }
}
public extension CGWindowImageOption {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGWindowImageOption {
    static var bestResolution: CGWindowImageOption { fatalError() }
}
public extension CGWindowImageOption {
    static var boundsIgnoreFraming: CGWindowImageOption { fatalError() }
}
public extension CGWindowImageOption {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension CGWindowImageOption {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension CGWindowImageOption {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension CGWindowImageOption {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension CGWindowImageOption {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension CGWindowImageOption {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension CGWindowImageOption {
    var isEmpty: Bool { fatalError() }
}
public extension CGWindowImageOption {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension CGWindowImageOption {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CGWindowImageOption {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension CGWindowImageOption {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CGWindowImageOption {
    static var nominalResolution: CGWindowImageOption { fatalError() }
}
public extension CGWindowImageOption {
    static var onlyShadows: CGWindowImageOption { fatalError() }
}
public extension CGWindowImageOption {
    static var shouldBeOpaque: CGWindowImageOption { fatalError() }
}
public extension CGWindowImageOption {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension CGWindowImageOption {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension CGWindowImageOption {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension CGWindowImageOption {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension CGWindowLevelKey {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGWindowLevelKey {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGWindowLevelKey {
    var hashValue: Int { fatalError() }
}
public extension CGWindowListOption {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGWindowListOption {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension CGWindowListOption {
    static var excludeDesktopElements: CGWindowListOption { fatalError() }
}
public extension CGWindowListOption {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension CGWindowListOption {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension CGWindowListOption {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension CGWindowListOption {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension CGWindowListOption {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension CGWindowListOption {
    var isEmpty: Bool { fatalError() }
}
public extension CGWindowListOption {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension CGWindowListOption {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CGWindowListOption {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension CGWindowListOption {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CGWindowListOption {
    static var optionAll: CGWindowListOption { fatalError() }
}
public extension CGWindowListOption {
    static var optionIncludingWindow: CGWindowListOption { fatalError() }
}
public extension CGWindowListOption {
    static var optionOnScreenAboveWindow: CGWindowListOption { fatalError() }
}
public extension CGWindowListOption {
    static var optionOnScreenBelowWindow: CGWindowListOption { fatalError() }
}
public extension CGWindowListOption {
    static var optionOnScreenOnly: CGWindowListOption { fatalError() }
}
public extension CGWindowListOption {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension CGWindowListOption {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension CGWindowListOption {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension CGWindowListOption {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension CGWindowSharingType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGWindowSharingType {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGWindowSharingType {
    var hashValue: Int { fatalError() }
}
public extension ColorSyncProfile {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension ColorSyncProfile {
    var hashValue: Int { fatalError() }
}
public extension IOSurfaceRef {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension IOSurfaceRef {
    var hashValue: Int { fatalError() }
}
