// P27.12: CoreGraphics Apple-ABI surface stubs (missing types + members).

import Foundation
import CoreGraphics

public func CGAcquireDisplayFadeReservation(_ seconds: CGDisplayReservationInterval, _ token: UnsafeMutablePointer<CGDisplayFadeReservationToken>?) -> CGError { if let token { token.pointee = 1 }; _ = seconds; return .success }
public func CGBeginDisplayConfiguration(_ config: UnsafeMutablePointer<CGDisplayConfigRef?>?) -> CGError { fatalError() }
public func CGCancelDisplayConfiguration(_ config: CGDisplayConfigRef?) -> CGError { fatalError() }
public func CGCaptureAllDisplays() -> CGError { fatalError() }
public func CGCaptureAllDisplaysWithOptions(_ options: CGCaptureOptions) -> CGError { fatalError() }
public func CGColorSpaceCreateWithColorSyncProfile(_: ColorSyncProfile?, _ options: CFDictionary?) -> CGColorSpace? { fatalError() }
public func CGCompleteDisplayConfiguration(_ config: CGDisplayConfigRef?, _ option: CGConfigureOption) -> CGError { fatalError() }
public func CGConfigureDisplayFadeEffect(_ config: CGDisplayConfigRef?, _ fadeOutSeconds: CGDisplayFadeInterval, _ fadeInSeconds: CGDisplayFadeInterval, _ fadeRed: Float, _ fadeGreen: Float, _ fadeBlue: Float) -> CGError { fatalError() }
public func CGConfigureDisplayMirrorOfDisplay(_ config: CGDisplayConfigRef?, _ display: CGDirectDisplayID, _ master: CGDirectDisplayID) -> CGError { fatalError() }
public func CGConfigureDisplayOrigin(_ config: CGDisplayConfigRef?, _ display: CGDirectDisplayID, _ x: Int32, _ y: Int32) -> CGError { fatalError() }
public func CGConfigureDisplayWithDisplayMode(_ config: CGDisplayConfigRef?, _ display: CGDirectDisplayID, _ mode: CGDisplayMode?, _ options: CFDictionary?) -> CGError { fatalError() }
public func CGConvertColorDataWithFormat(_ width: Int, _ height: Int, _ dst_data: UnsafeMutableRawPointer!, _ dst_format: CGColorDataFormat, _ src_data: UnsafeMutableRawPointer!, _ src_format: CGColorDataFormat, _ options: CFDictionary!) -> Bool { fatalError() }
public func CGDisplayBounds(_ display: CGDirectDisplayID) -> CGRect { return _dwDisplayBounds(display) }
public func CGDisplayCapture(_ display: CGDirectDisplayID) -> CGError { _ = display; return .success }
public func CGDisplayCaptureWithOptions(_ display: CGDirectDisplayID, _ options: CGCaptureOptions) -> CGError { fatalError() }
public func CGDisplayCopyAllDisplayModes(_ display: CGDirectDisplayID, _ options: CFDictionary?) -> CFArray? { fatalError() }
public func CGDisplayCopyColorSpace(_ display: CGDirectDisplayID) -> CGColorSpace { fatalError() }
public func CGDisplayCopyDisplayMode(_ display: CGDirectDisplayID) -> CGDisplayMode? { _ = display; return nil }
public func CGDisplayGammaTableCapacity(_ display: CGDirectDisplayID) -> UInt32 { fatalError() }
public func CGDisplayGetDrawingContext(_ display: CGDirectDisplayID) -> CGContext? { fatalError() }
public func CGDisplayHideCursor(_ display: CGDirectDisplayID) -> CGError { fatalError() }
public func CGDisplayIDToOpenGLDisplayMask(_ display: CGDirectDisplayID) -> CGOpenGLDisplayMask { fatalError() }
public func CGDisplayMirrorsDisplay(_ display: CGDirectDisplayID) -> CGDirectDisplayID { fatalError() }
public func CGDisplayModelNumber(_ display: CGDirectDisplayID) -> UInt32 { fatalError() }
public func CGDisplayMoveCursorToPoint(_ display: CGDirectDisplayID, _ point: CGPoint) -> CGError { fatalError() }
public func CGDisplayPrimaryDisplay(_ display: CGDirectDisplayID) -> CGDirectDisplayID { fatalError() }
public func CGDisplayRegisterReconfigurationCallback(_ callback: CGDisplayReconfigurationCallBack?, _ userInfo: UnsafeMutableRawPointer?) -> CGError { fatalError() }
public func CGDisplayRelease(_ display: CGDirectDisplayID) -> CGError { _ = display; return .success }
public func CGDisplayRemoveReconfigurationCallback(_ callback: CGDisplayReconfigurationCallBack?, _ userInfo: UnsafeMutableRawPointer?) -> CGError { fatalError() }
public func CGDisplayRestoreColorSyncSettings() { fatalError() }
public func CGDisplayRotation(_ display: CGDirectDisplayID) -> Double { fatalError() }
public func CGDisplayScreenSize(_ display: CGDirectDisplayID) -> CGSize { fatalError() }
public func CGDisplaySerialNumber(_ display: CGDirectDisplayID) -> UInt32 { fatalError() }
public func CGDisplaySetDisplayMode(_ display: CGDirectDisplayID, _ mode: CGDisplayMode?, _ options: CFDictionary?) -> CGError { fatalError() }
public func CGDisplayShowCursor(_ display: CGDirectDisplayID) -> CGError { fatalError() }
public func CGDisplayUnitNumber(_ display: CGDirectDisplayID) -> UInt32 { fatalError() }
public func CGDisplayVendorNumber(_ display: CGDirectDisplayID) -> UInt32 { fatalError() }
public func CGGetActiveDisplayList(_ maxDisplays: UInt32, _ activeDisplays: UnsafeMutablePointer<CGDirectDisplayID>?, _ displayCount: UnsafeMutablePointer<UInt32>?) -> CGError { return _dwGetActiveDisplayList(maxDisplays, activeDisplays, displayCount) }
public func CGGetDisplayTransferByFormula(_ display: CGDirectDisplayID, _ redMin: UnsafeMutablePointer<CGGammaValue>?, _ redMax: UnsafeMutablePointer<CGGammaValue>?, _ redGamma: UnsafeMutablePointer<CGGammaValue>?, _ greenMin: UnsafeMutablePointer<CGGammaValue>?, _ greenMax: UnsafeMutablePointer<CGGammaValue>?, _ greenGamma: UnsafeMutablePointer<CGGammaValue>?, _ blueMin: UnsafeMutablePointer<CGGammaValue>?, _ blueMax: UnsafeMutablePointer<CGGammaValue>?, _ blueGamma: UnsafeMutablePointer<CGGammaValue>?) -> CGError { fatalError() }
public func CGGetDisplayTransferByTable(_ display: CGDirectDisplayID, _ capacity: UInt32, _ redTable: UnsafeMutablePointer<CGGammaValue>?, _ greenTable: UnsafeMutablePointer<CGGammaValue>?, _ blueTable: UnsafeMutablePointer<CGGammaValue>?, _ sampleCount: UnsafeMutablePointer<UInt32>?) -> CGError { fatalError() }
public func CGGetDisplaysWithOpenGLDisplayMask(_ mask: CGOpenGLDisplayMask, _ maxDisplays: UInt32, _ displays: UnsafeMutablePointer<CGDirectDisplayID>?, _ matchingDisplayCount: UnsafeMutablePointer<UInt32>?) -> CGError { fatalError() }
public func CGGetDisplaysWithPoint(_ point: CGPoint, _ maxDisplays: UInt32, _ displays: UnsafeMutablePointer<CGDirectDisplayID>?, _ matchingDisplayCount: UnsafeMutablePointer<UInt32>?) -> CGError { fatalError() }
public func CGGetDisplaysWithRect(_ rect: CGRect, _ maxDisplays: UInt32, _ displays: UnsafeMutablePointer<CGDirectDisplayID>?, _ matchingDisplayCount: UnsafeMutablePointer<UInt32>?) -> CGError { fatalError() }
public func CGGetEventTapList(_ maxNumberOfTaps: UInt32, _ tapList: UnsafeMutablePointer<CGEventTapInformation>?, _ eventTapCount: UnsafeMutablePointer<UInt32>?) -> CGError { fatalError() }
public func CGGetOnlineDisplayList(_ maxDisplays: UInt32, _ onlineDisplays: UnsafeMutablePointer<CGDirectDisplayID>?, _ displayCount: UnsafeMutablePointer<UInt32>?) -> CGError { fatalError() }
public func CGOpenGLDisplayMaskToDisplayID(_ mask: CGOpenGLDisplayMask) -> CGDirectDisplayID { fatalError() }
public func CGPDFArrayApplyBlock(_ array: CGPDFArrayRef, _ block: @escaping CGPDFArrayApplierBlock, _ info: UnsafeMutableRawPointer?) { fatalError() }
public func CGPDFArrayGetArray(_ array: CGPDFArrayRef, _ index: Int, _ value: UnsafeMutablePointer<CGPDFArrayRef?>?) -> Bool { fatalError() }
public func CGPDFArrayGetBoolean(_ array: CGPDFArrayRef, _ index: Int, _ value: UnsafeMutablePointer<CGPDFBoolean>?) -> Bool { fatalError() }
public func CGPDFArrayGetCount(_ array: CGPDFArrayRef) -> Int { fatalError() }
public func CGPDFArrayGetDictionary(_ array: CGPDFArrayRef, _ index: Int, _ value: UnsafeMutablePointer<CGPDFDictionaryRef?>?) -> Bool { fatalError() }
public func CGPDFArrayGetInteger(_ array: CGPDFArrayRef, _ index: Int, _ value: UnsafeMutablePointer<CGPDFInteger>?) -> Bool { fatalError() }
public func CGPDFArrayGetName(_ array: CGPDFArrayRef, _ index: Int, _ value: UnsafeMutablePointer<UnsafePointer<CChar>?>?) -> Bool { fatalError() }
public func CGPDFArrayGetNull(_ array: CGPDFArrayRef, _ index: Int) -> Bool { fatalError() }
public func CGPDFArrayGetNumber(_ array: CGPDFArrayRef, _ index: Int, _ value: UnsafeMutablePointer<CGPDFReal>?) -> Bool { fatalError() }
public func CGPDFArrayGetObject(_ array: CGPDFArrayRef, _ index: Int, _ value: UnsafeMutablePointer<CGPDFObjectRef?>?) -> Bool { fatalError() }
public func CGPDFArrayGetStream(_ array: CGPDFArrayRef, _ index: Int, _ value: UnsafeMutablePointer<CGPDFStreamRef?>?) -> Bool { fatalError() }
public func CGPDFArrayGetString(_ array: CGPDFArrayRef, _ index: Int, _ value: UnsafeMutablePointer<CGPDFStringRef?>?) -> Bool { fatalError() }
public func CGPDFContentStreamCreateWithPage(_ page: CGPDFPage) -> CGPDFContentStreamRef { fatalError() }
public func CGPDFContentStreamCreateWithStream(_ stream: CGPDFStreamRef, _ streamResources: CGPDFDictionaryRef, _ parent: CGPDFContentStreamRef) -> CGPDFContentStreamRef { fatalError() }
public func CGPDFContentStreamGetResource(_ cs: CGPDFContentStreamRef, _ category: UnsafePointer<CChar>, _ name: UnsafePointer<CChar>) -> CGPDFObjectRef? { fatalError() }
public func CGPDFContentStreamGetStreams(_ cs: CGPDFContentStreamRef) -> CFArray? { fatalError() }
public func CGPDFContentStreamRelease(_ cs: CGPDFContentStreamRef) { fatalError() }
public func CGPDFContentStreamRetain(_ cs: CGPDFContentStreamRef) -> CGPDFContentStreamRef { fatalError() }
public func CGPDFContextBeginTag(_ context: CGContext, _ tagType: CGPDFTagType, _ tagProperties: CFDictionary) { fatalError() }
public func CGPDFContextEndTag(_ context: CGContext) { fatalError() }
public func CGPDFContextSetIDTree(_ context: CGContext, _ IDTreeDictionary: CGPDFDictionaryRef) { fatalError() }
public func CGPDFContextSetOutline(_ context: CGContext, _ outline: CFDictionary?) { fatalError() }
public func CGPDFContextSetPageTagStructureTree(_ context: CGContext, _ pageTagStructureTreeDictionary: CFDictionary) { fatalError() }
public func CGPDFContextSetParentTree(_ context: CGContext, _ parentTreeDictionary: CGPDFDictionaryRef) { fatalError() }
public func CGPDFDictionaryApplyBlock(_ dict: CGPDFDictionaryRef, _ block: @escaping CGPDFDictionaryApplierBlock, _ info: UnsafeMutableRawPointer?) { fatalError() }
public func CGPDFDictionaryApplyFunction(_ dict: CGPDFDictionaryRef, _ function: CGPDFDictionaryApplierFunction, _ info: UnsafeMutableRawPointer?) { fatalError() }
public func CGPDFDictionaryGetArray(_ dict: CGPDFDictionaryRef, _ key: UnsafePointer<CChar>, _ value: UnsafeMutablePointer<CGPDFArrayRef?>?) -> Bool { fatalError() }
public func CGPDFDictionaryGetBoolean(_ dict: CGPDFDictionaryRef, _ key: UnsafePointer<CChar>, _ value: UnsafeMutablePointer<CGPDFBoolean>?) -> Bool { fatalError() }
public func CGPDFDictionaryGetCount(_ dict: CGPDFDictionaryRef) -> Int { fatalError() }
public func CGPDFDictionaryGetDictionary(_ dict: CGPDFDictionaryRef, _ key: UnsafePointer<CChar>, _ value: UnsafeMutablePointer<CGPDFDictionaryRef?>?) -> Bool { fatalError() }
public func CGPDFDictionaryGetInteger(_ dict: CGPDFDictionaryRef, _ key: UnsafePointer<CChar>, _ value: UnsafeMutablePointer<CGPDFInteger>?) -> Bool { fatalError() }
public func CGPDFDictionaryGetName(_ dict: CGPDFDictionaryRef, _ key: UnsafePointer<CChar>, _ value: UnsafeMutablePointer<UnsafePointer<CChar>?>?) -> Bool { fatalError() }
public func CGPDFDictionaryGetNumber(_ dict: CGPDFDictionaryRef, _ key: UnsafePointer<CChar>, _ value: UnsafeMutablePointer<CGPDFReal>?) -> Bool { fatalError() }
public func CGPDFDictionaryGetObject(_ dict: CGPDFDictionaryRef, _ key: UnsafePointer<CChar>, _ value: UnsafeMutablePointer<CGPDFObjectRef?>?) -> Bool { fatalError() }
public func CGPDFDictionaryGetStream(_ dict: CGPDFDictionaryRef, _ key: UnsafePointer<CChar>, _ value: UnsafeMutablePointer<CGPDFStreamRef?>?) -> Bool { fatalError() }
public func CGPDFDictionaryGetString(_ dict: CGPDFDictionaryRef, _ key: UnsafePointer<CChar>, _ value: UnsafeMutablePointer<CGPDFStringRef?>?) -> Bool { fatalError() }
public func CGPDFOperatorTableCreate() -> CGPDFOperatorTableRef? { fatalError() }
public func CGPDFOperatorTableRelease(_ table: CGPDFOperatorTableRef) { fatalError() }
public func CGPDFOperatorTableRetain(_ table: CGPDFOperatorTableRef) -> CGPDFOperatorTableRef { fatalError() }
public func CGPDFOperatorTableSetCallback(_ table: CGPDFOperatorTableRef, _ name: UnsafePointer<CChar>, _ callback: CGPDFOperatorCallback) { fatalError() }
public func CGPDFScannerCreate(_ cs: CGPDFContentStreamRef, _ table: CGPDFOperatorTableRef?, _ info: UnsafeMutableRawPointer?) -> CGPDFScannerRef { fatalError() }
public func CGPDFScannerGetContentStream(_ scanner: CGPDFScannerRef) -> CGPDFContentStreamRef { fatalError() }
public func CGPDFScannerPopArray(_ scanner: CGPDFScannerRef, _ value: UnsafeMutablePointer<CGPDFArrayRef?>?) -> Bool { fatalError() }
public func CGPDFScannerPopBoolean(_ scanner: CGPDFScannerRef, _ value: UnsafeMutablePointer<CGPDFBoolean>?) -> Bool { fatalError() }
public func CGPDFScannerPopDictionary(_ scanner: CGPDFScannerRef, _ value: UnsafeMutablePointer<CGPDFDictionaryRef?>?) -> Bool { fatalError() }
public func CGPDFScannerPopInteger(_ scanner: CGPDFScannerRef, _ value: UnsafeMutablePointer<CGPDFInteger>?) -> Bool { fatalError() }
public func CGPDFScannerPopName(_ scanner: CGPDFScannerRef, _ value: UnsafeMutablePointer<UnsafePointer<CChar>?>?) -> Bool { fatalError() }
public func CGPDFScannerPopNumber(_ scanner: CGPDFScannerRef, _ value: UnsafeMutablePointer<CGPDFReal>?) -> Bool { fatalError() }
public func CGPDFScannerPopObject(_ scanner: CGPDFScannerRef, _ value: UnsafeMutablePointer<CGPDFObjectRef?>?) -> Bool { fatalError() }
public func CGPDFScannerPopStream(_ scanner: CGPDFScannerRef, _ value: UnsafeMutablePointer<CGPDFStreamRef?>?) -> Bool { fatalError() }
public func CGPDFScannerPopString(_ scanner: CGPDFScannerRef, _ value: UnsafeMutablePointer<CGPDFStringRef?>?) -> Bool { fatalError() }
public func CGPDFScannerRelease(_ scanner: CGPDFScannerRef) { fatalError() }
public func CGPDFScannerRetain(_ scanner: CGPDFScannerRef) -> CGPDFScannerRef { fatalError() }
public func CGPDFScannerScan(_ scanner: CGPDFScannerRef) -> Bool { fatalError() }
public func CGPDFScannerStop(_ s: CGPDFScannerRef) { fatalError() }
public func CGPDFStreamCopyData(_ stream: CGPDFStreamRef, _ format: UnsafeMutablePointer<CGPDFDataFormat>) -> CFData? { fatalError() }
public func CGPDFStreamGetDictionary(_ stream: CGPDFStreamRef) -> CGPDFDictionaryRef? { fatalError() }
public func CGPDFStringCopyTextString(_ string: CGPDFStringRef) -> CFString? { fatalError() }
public func CGPDFStringGetBytePtr(_ string: CGPDFStringRef) -> UnsafePointer<UInt8>? { fatalError() }
public func CGPDFStringGetLength(_ string: CGPDFStringRef) -> Int { fatalError() }
public func CGPointCreateDictionaryRepresentation(_ point: CGPoint) -> CFDictionary { fatalError() }
public func CGPointMakeWithDictionaryRepresentation(_ dict: CFDictionary, _ point: UnsafeMutablePointer<CGPoint>) -> Bool { fatalError() }
public func CGRectCreateDictionaryRepresentation(_: CGRect) -> CFDictionary { fatalError() }
public func CGRectEqualToRect(_ rect1: CGRect, _ rect2: CGRect) -> Bool { fatalError() }
public func CGRectGetHeight(_ rect: CGRect) -> CGFloat { fatalError() }
public func CGRectGetMaxX(_ rect: CGRect) -> CGFloat { fatalError() }
public func CGRectGetMaxY(_ rect: CGRect) -> CGFloat { fatalError() }
public func CGRectGetMidX(_ rect: CGRect) -> CGFloat { fatalError() }
public func CGRectGetMidY(_ rect: CGRect) -> CGFloat { fatalError() }
public func CGRectGetMinX(_ rect: CGRect) -> CGFloat { fatalError() }
public func CGRectGetMinY(_ rect: CGRect) -> CGFloat { fatalError() }
public func CGRectGetWidth(_ rect: CGRect) -> CGFloat { fatalError() }
public var CGRectInfinite: CGRect { fatalError() }
public func CGRectInset(_ rect: CGRect, _ dx: CGFloat, _ dy: CGFloat) -> CGRect { fatalError() }
public func CGRectIntegral(_ rect: CGRect) -> CGRect { fatalError() }
public func CGRectIntersection(_ r1: CGRect, _ r2: CGRect) -> CGRect { fatalError() }
public func CGRectIntersectsRect(_ rect1: CGRect, _ rect2: CGRect) -> Bool { fatalError() }
public func CGRectIsEmpty(_ rect: CGRect) -> Bool { fatalError() }
public func CGRectIsInfinite(_ rect: CGRect) -> Bool { fatalError() }
public func CGRectIsNull(_ rect: CGRect) -> Bool { fatalError() }
public func CGRectMake(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) -> CGRect { fatalError() }
public func CGRectMakeWithDictionaryRepresentation(_ dict: CFDictionary, _ rect: UnsafeMutablePointer<CGRect>) -> Bool { fatalError() }
public var CGRectNull: CGRect { fatalError() }
public func CGRectOffset(_ rect: CGRect, _ dx: CGFloat, _ dy: CGFloat) -> CGRect { fatalError() }
public func CGRectStandardize(_ rect: CGRect) -> CGRect { fatalError() }
public func CGRectUnion(_ r1: CGRect, _ r2: CGRect) -> CGRect { fatalError() }
public var CGRectZero: CGRect { fatalError() }
public func CGReleaseAllDisplays() -> CGError { fatalError() }
public func CGReleaseDisplayFadeReservation(_ token: CGDisplayFadeReservationToken) -> CGError { fatalError() }
public func CGRequestListenEventAccess() -> Bool { fatalError() }
public func CGRequestPostEventAccess() -> Bool { fatalError() }
public func CGRequestScreenCaptureAccess() -> Bool { fatalError() }
public func CGRestorePermanentDisplayConfiguration() { fatalError() }
public func CGSessionCopyCurrentDictionary() -> CFDictionary? { fatalError() }
public func CGSetDisplayTransferByByteTable(_ display: CGDirectDisplayID, _ tableSize: UInt32, _ redTable: UnsafePointer<UInt8>, _ greenTable: UnsafePointer<UInt8>, _ blueTable: UnsafePointer<UInt8>) -> CGError { fatalError() }
public func CGSetDisplayTransferByFormula(_ display: CGDirectDisplayID, _ redMin: CGGammaValue, _ redMax: CGGammaValue, _ redGamma: CGGammaValue, _ greenMin: CGGammaValue, _ greenMax: CGGammaValue, _ greenGamma: CGGammaValue, _ blueMin: CGGammaValue, _ blueMax: CGGammaValue, _ blueGamma: CGGammaValue) -> CGError { fatalError() }
public func CGSetDisplayTransferByTable(_ display: CGDirectDisplayID, _ tableSize: UInt32, _ redTable: UnsafePointer<CGGammaValue>?, _ greenTable: UnsafePointer<CGGammaValue>?, _ blueTable: UnsafePointer<CGGammaValue>?) -> CGError { fatalError() }
public func CGShieldingWindowID(_ display: CGDirectDisplayID) -> CGWindowID { fatalError() }
public func CGSizeCreateDictionaryRepresentation(_ size: CGSize) -> CFDictionary { fatalError() }
public func CGSizeMakeWithDictionaryRepresentation(_ dict: CFDictionary, _ size: UnsafeMutablePointer<CGSize>) -> Bool { fatalError() }
public func CGWindowListCopyWindowInfo(_ option: CGWindowListOption, _ relativeToWindow: CGWindowID) -> CFArray? { fatalError() }
public func CGWindowListCreateDescriptionFromArray(_ windowArray: CFArray?) -> CFArray? { fatalError() }
public var kCGColorSpaceExtendedRange: CFString { fatalError() }
public var kCGDisplayShowDuplicateLowResolutionModes: CFString { fatalError() }
public var kCGEXRToneMappingGammaDefog: CFString { fatalError() }
public var kCGEXRToneMappingGammaExposure: CFString { fatalError() }
public var kCGEXRToneMappingGammaKneeHigh: CFString { fatalError() }
public var kCGEXRToneMappingGammaKneeLow: CFString { fatalError() }
public var kCGNullDirectDisplay: CGDirectDisplayID { fatalError() }
public var kCGPDFContextAccessPermissions: CFString { fatalError() }
public var kCGPDFContextAllowsCopying: CFString { fatalError() }
public var kCGPDFContextAllowsPrinting: CFString { fatalError() }
public var kCGPDFContextArtBox: CFString { fatalError() }
public var kCGPDFContextAuthor: CFString { fatalError() }
public var kCGPDFContextBleedBox: CFString { fatalError() }
public var kCGPDFContextCreateLinearizedPDF: CFString { fatalError() }
public var kCGPDFContextCreatePDFA: CFString { fatalError() }
public var kCGPDFContextCreator: CFString { fatalError() }
public var kCGPDFContextCropBox: CFString { fatalError() }
public var kCGPDFContextEncryptionKeyLength: CFString { fatalError() }
public var kCGPDFContextKeywords: CFString { fatalError() }
public var kCGPDFContextMediaBox: CFString { fatalError() }
public var kCGPDFContextOutputIntent: CFString { fatalError() }
public var kCGPDFContextOutputIntents: CFString { fatalError() }
public var kCGPDFContextOwnerPassword: CFString { fatalError() }
public var kCGPDFContextSubject: CFString { fatalError() }
public var kCGPDFContextTitle: CFString { fatalError() }
public var kCGPDFContextTrimBox: CFString { fatalError() }
public var kCGPDFContextUserPassword: CFString { fatalError() }
public var kCGPDFOutlineChildren: CFString { fatalError() }
public var kCGPDFOutlineDestination: CFString { fatalError() }
public var kCGPDFOutlineDestinationRect: CFString { fatalError() }
public var kCGPDFOutlineTitle: CFString { fatalError() }
public var kCGPDFXDestinationOutputProfile: CFString { fatalError() }
public var kCGPDFXInfo: CFString { fatalError() }
public var kCGPDFXOutputCondition: CFString { fatalError() }
public var kCGPDFXOutputConditionIdentifier: CFString { fatalError() }
public var kCGPDFXOutputIntentSubtype: CFString { fatalError() }
public var kCGPDFXRegistryName: CFString { fatalError() }
public var kCGSkipBoostToHDR: CFString { fatalError() }
public var kCGUse100nitsHLGOOTF: CFString { fatalError() }
public var kCGUseBT1886ForCoreVideoGamma: CFString { fatalError() }
public var kCGWindowAlpha: CFString { fatalError() }
public var kCGWindowBackingLocationVideoMemory: CFString { fatalError() }
public var kCGWindowBounds: CFString { fatalError() }
public var kCGWindowIsOnscreen: CFString { fatalError() }
public var kCGWindowLayer: CFString { fatalError() }
public var kCGWindowMemoryUsage: CFString { fatalError() }
public var kCGWindowName: CFString { fatalError() }
public var kCGWindowNumber: CFString { fatalError() }
public var kCGWindowOwnerName: CFString { fatalError() }
public var kCGWindowOwnerPID: CFString { fatalError() }
public var kCGWindowSharingState: CFString { fatalError() }
public var kCGWindowStoreType: CFString { fatalError() }
public extension CGCaptureOptions {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGCaptureOptions {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension CGCaptureOptions {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension CGCaptureOptions {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension CGCaptureOptions {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension CGCaptureOptions {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension CGCaptureOptions {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension CGCaptureOptions {
    var isEmpty: Bool { fatalError() }
}
public extension CGCaptureOptions {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension CGCaptureOptions {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CGCaptureOptions {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension CGCaptureOptions {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CGCaptureOptions {
    static var noFill: CGCaptureOptions { fatalError() }
}
public extension CGCaptureOptions {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension CGCaptureOptions {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension CGCaptureOptions {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension CGCaptureOptions {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension CGColor {
    class var conversionBlackPointCompensation: CFString { fatalError() }
}
public extension CGColor {
    class var conversionTRCSize: CFString { fatalError() }
}
public extension CGColor {
    func converted(to _: CGColorSpace, intent: CGColorRenderingIntent, options: CFDictionary?) -> CGColor? { fatalError() }
}
public extension CGColor {
    class var typeID: CFTypeID { fatalError() }
}
public extension CGColorConversionInfo {
    class var typeID: CFTypeID { fatalError() }
}
public extension CGColorSpace {
    class var acescgLinear: CFString { fatalError() }
}
public extension CGColorSpace {
    class var adobeRGB1998: CFString { fatalError() }
}
public extension CGColorSpace {
    func copyICCData() -> CFData? { fatalError() }
}
public extension CGColorSpace {
    class var coreMedia709: CFString { fatalError() }
}
public extension CGColorSpace {
    class var dcip3: CFString { fatalError() }
}
public extension CGColorSpace {
    class var displayP3_HLG: CFString { fatalError() }
}
public extension CGColorSpace {
    class var displayP3_PQ: CFString { fatalError() }
}
public extension CGColorSpace {
    class var displayP3_PQ_EOTF: CFString { fatalError() }
}
public extension CGColorSpace {
    class var extendedDisplayP3: CFString { fatalError() }
}
public extension CGColorSpace {
    class var extendedGray: CFString { fatalError() }
}
public extension CGColorSpace {
    class var extendedITUR_2020: CFString { fatalError() }
}
public extension CGColorSpace {
    class var extendedLinearDisplayP3: CFString { fatalError() }
}
public extension CGColorSpace {
    class var extendedLinearGray: CFString { fatalError() }
}
public extension CGColorSpace {
    class var extendedLinearITUR_2020: CFString { fatalError() }
}
public extension CGColorSpace {
    class var extendedLinearSRGB: CFString { fatalError() }
}
public extension CGColorSpace {
    class var extendedSRGB: CFString { fatalError() }
}
public extension CGColorSpace {
    class var genericCMYK: CFString { fatalError() }
}
public extension CGColorSpace {
    class var genericGrayGamma2_2: CFString { fatalError() }
}
public extension CGColorSpace {
    class var genericLab: CFString { fatalError() }
}
public extension CGColorSpace {
    class var genericRGBLinear: CFString { fatalError() }
}
public extension CGColorSpace {
    class var genericXYZ: CFString { fatalError() }
}
public extension CGColorSpace {
    var iccData: CFData? { fatalError() }
}
public extension CGColorSpace {
    class var itur_2020: CFString { fatalError() }
}
public extension CGColorSpace {
    class var itur_2020_HLG: CFString { fatalError() }
}
public extension CGColorSpace {
    class var itur_2020_PQ: CFString { fatalError() }
}
public extension CGColorSpace {
    class var itur_2020_PQ_EOTF: CFString { fatalError() }
}
public extension CGColorSpace {
    class var itur_2020_sRGBGamma: CFString { fatalError() }
}
public extension CGColorSpace {
    class var itur_2100_HLG: CFString { fatalError() }
}
public extension CGColorSpace {
    class var itur_2100_PQ: CFString { fatalError() }
}
public extension CGColorSpace {
    class var itur_709: CFString { fatalError() }
}
public extension CGColorSpace {
    class var itur_709_HLG: CFString { fatalError() }
}
public extension CGColorSpace {
    class var itur_709_PQ: CFString { fatalError() }
}
public extension CGColorSpace {
    class var linearDisplayP3: CFString { fatalError() }
}
public extension CGColorSpace {
    class var linearGray: CFString { fatalError() }
}
public extension CGColorSpace {
    class var linearITUR_2020: CFString { fatalError() }
}
public extension CGColorSpace {
    class var linearSRGB: CFString { fatalError() }
}
public extension CGColorSpace {
    class var rommrgb: CFString { fatalError() }
}
public extension CGColorSpace {
    class var typeID: CFTypeID { fatalError() }
}
public extension CGContext {
    func addDestination(_ name: CFString, at point: CGPoint) { fatalError() }
}
public extension CGContext {
    func addDocumentMetadata(_ metadata: CFData?) { fatalError() }
}
public extension CGContext {
    func beginPDFPage(_ pageInfo: CFDictionary?) { fatalError() }
}
public extension CGContext {
    func drawPDFPage(_ page: CGPDFPage) { fatalError() }
}
public extension CGContext {
    func setDestination(_ name: CFString, for rect: CGRect) { fatalError() }
}
public extension CGContext {
    func setURL(_ url: CFURL, for rect: CGRect) { fatalError() }
}
public extension CGContext {
    class var typeID: CFTypeID { fatalError() }
}
public extension CGDataConsumer {
    class var typeID: CFTypeID { fatalError() }
}
public extension CGDataProvider {
    var data: CFData? { fatalError() }
}
public extension CGDataProvider {
    class var typeID: CFTypeID { fatalError() }
}
public extension CGDataProviderDirectCallbacks {
    var getBytePointer: CGDataProviderGetBytePointerCallback? { fatalError() }
}
public extension CGDataProviderDirectCallbacks {
    var getBytesAtPosition: CGDataProviderGetBytesAtPositionCallback? { fatalError() }
}
public extension CGDataProviderDirectCallbacks {
    var releaseBytePointer: CGDataProviderReleaseBytePointerCallback? { fatalError() }
}
public extension CGDataProviderDirectCallbacks {
    var releaseInfo: CGDataProviderReleaseInfoCallback? { fatalError() }
}
public extension CGDataProviderSequentialCallbacks {
    var getBytes: CGDataProviderGetBytesCallback? { fatalError() }
}
public extension CGDataProviderSequentialCallbacks {
    var releaseInfo: CGDataProviderReleaseInfoCallback? { fatalError() }
}
public extension CGDataProviderSequentialCallbacks {
    var rewind: CGDataProviderRewindCallback? { fatalError() }
}
public extension CGDataProviderSequentialCallbacks {
    var skipForward: CGDataProviderSkipForwardCallback? { fatalError() }
}
public extension CGDataProviderSequentialCallbacks {
    var version: UInt32 { fatalError() }
}
public extension CGDeviceColor {
    var blue: Float { fatalError() }
}
public extension CGDeviceColor {
    var green: Float { fatalError() }
}
public extension CGDeviceColor {
    var red: Float { fatalError() }
}
public extension CGDisplayChangeSummaryFlags {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGDisplayChangeSummaryFlags {
    static var addFlag: CGDisplayChangeSummaryFlags { fatalError() }
}
public extension CGDisplayChangeSummaryFlags {
    static var beginConfigurationFlag: CGDisplayChangeSummaryFlags { fatalError() }
}
public extension CGDisplayChangeSummaryFlags {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension CGDisplayChangeSummaryFlags {
    static var desktopShapeChangedFlag: CGDisplayChangeSummaryFlags { fatalError() }
}
public extension CGDisplayChangeSummaryFlags {
    static var disabledFlag: CGDisplayChangeSummaryFlags { fatalError() }
}
public extension CGDisplayChangeSummaryFlags {
    static var enabledFlag: CGDisplayChangeSummaryFlags { fatalError() }
}
public extension CGDisplayChangeSummaryFlags {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension CGDisplayChangeSummaryFlags {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension CGDisplayChangeSummaryFlags {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension CGDisplayChangeSummaryFlags {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension CGDisplayChangeSummaryFlags {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension CGDisplayChangeSummaryFlags {
    var isEmpty: Bool { fatalError() }
}
public extension CGDisplayChangeSummaryFlags {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension CGDisplayChangeSummaryFlags {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CGDisplayChangeSummaryFlags {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension CGDisplayChangeSummaryFlags {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CGDisplayChangeSummaryFlags {
    static var mirrorFlag: CGDisplayChangeSummaryFlags { fatalError() }
}
public extension CGDisplayChangeSummaryFlags {
    static var movedFlag: CGDisplayChangeSummaryFlags { fatalError() }
}
public extension CGDisplayChangeSummaryFlags {
    static var removeFlag: CGDisplayChangeSummaryFlags { fatalError() }
}
public extension CGDisplayChangeSummaryFlags {
    static var setMainFlag: CGDisplayChangeSummaryFlags { get { fatalError() } set { fatalError() } }
}
public extension CGDisplayChangeSummaryFlags {
    static var setModeFlag: CGDisplayChangeSummaryFlags { get { fatalError() } set { fatalError() } }
}
public extension CGDisplayChangeSummaryFlags {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension CGDisplayChangeSummaryFlags {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension CGDisplayChangeSummaryFlags {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension CGDisplayChangeSummaryFlags {
    static var unMirrorFlag: CGDisplayChangeSummaryFlags { fatalError() }
}
public extension CGDisplayChangeSummaryFlags {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension CGDisplayMode {
    var pixelEncoding: CFString? { fatalError() }
}
public extension CGDisplayStream {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGDisplayStream {
    var hashValue: Int { fatalError() }
}
public extension CGDisplayStream {
    class var yCbCrMatrix_ITU_R_601_4: CFString { fatalError() }
}
public extension CGDisplayStream {
    class var yCbCrMatrix_ITU_R_709_2: CFString { fatalError() }
}
public extension CGDisplayStream {
    class var yCbCrMatrix_SMPTE_240M_1995: CFString { fatalError() }
}
public extension CGEvent {
    var data: CFData? { fatalError() }
}
public extension CGEvent {
    func post(tap: CGEventTapLocation) { fatalError() }
}
public extension CGEvent {
    class var typeID: CFTypeID { fatalError() }
}
public extension CGEventSource {
    var localEventsSuppressionInterval: CFTimeInterval { get { fatalError() } set { fatalError() } }
}
public extension CGEventSource {
    class func secondsSinceLastEventType(_ stateID: CGEventSourceStateID, eventType: CGEventType) -> CFTimeInterval { fatalError() }
}
public extension CGEventSource {
    class var typeID: CFTypeID { fatalError() }
}
public extension CGEventTapLocation {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGEventTapLocation {
    var hashValue: Int { fatalError() }
}
public extension CGFont {
    func copy(withVariations variations: CFDictionary?) -> CGFont? { return _dwCopyVariations(variations) }
}
public extension CGFont {
    func createPostScriptEncoding(encoding: UnsafePointer<CGGlyph>?) -> CFData? { return _dwCreatePostScriptEncoding(encoding) }
}
public extension CGFont {
    func createPostScriptSubset(subsetName: CFString, format: CGFontPostScriptFormat, glyphs: UnsafePointer<CGGlyph>?, count: Int, encoding: UnsafePointer<CGGlyph>?) -> CFData? { return _dwCreatePostScriptSubset(subsetName: subsetName, format: format, glyphs: glyphs, count: count, encoding: encoding) }
}
public extension CGFont {
    var fullName: CFString? { return _dwFullName }
}
public extension CGFont {
    func getGlyphWithGlyphName(name: CFString) -> CGGlyph { return _dwGetGlyphWithGlyphName(name: name) }
}
public extension CGFont {
    func name(for glyph: CGGlyph) -> CFString? { return _dwNameForGlyph(glyph) }
}
public extension CGFont {
    var postScriptName: CFString? { return _dwPostScriptName }
}
public extension CGFont {
    func table(for tag: UInt32) -> CFData? { return _dwTable(for: tag) }
}
public extension CGFont {
    var tableTags: CFArray? { return _dwTableTags }
}
public extension CGFont {
    class var typeID: CFTypeID { fatalError() }
}
public extension CGFont {
    var variationAxes: CFArray? { return _dwVariationAxes }
}
public extension CGFont {
    class var variationAxisDefaultValue: CFString { fatalError() }
}
public extension CGFont {
    class var variationAxisMaxValue: CFString { fatalError() }
}
public extension CGFont {
    class var variationAxisMinValue: CFString { fatalError() }
}
public extension CGFont {
    class var variationAxisName: CFString { fatalError() }
}
public extension CGFont {
    var variations: CFDictionary? { fatalError() }
}
public extension CGFunction {
    class var typeID: CFTypeID { fatalError() }
}
public extension CGGradient {
    class var typeID: CFTypeID { fatalError() }
}
public extension CGImage {
    class var typeID: CFTypeID { fatalError() }
}
public extension CGImage {
    var utType: CFString? { fatalError() }
}
public extension CGLayer {
    class var typeID: CFTypeID { fatalError() }
}
public extension CGPDFAccessPermissions {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGPDFAccessPermissions {
    static var allowsCommenting: CGPDFAccessPermissions { fatalError() }
}
public extension CGPDFAccessPermissions {
    static var allowsContentAccessibility: CGPDFAccessPermissions { fatalError() }
}
public extension CGPDFAccessPermissions {
    static var allowsContentCopying: CGPDFAccessPermissions { fatalError() }
}
public extension CGPDFAccessPermissions {
    static var allowsDocumentAssembly: CGPDFAccessPermissions { fatalError() }
}
public extension CGPDFAccessPermissions {
    static var allowsDocumentChanges: CGPDFAccessPermissions { fatalError() }
}
public extension CGPDFAccessPermissions {
    static var allowsFormFieldEntry: CGPDFAccessPermissions { fatalError() }
}
public extension CGPDFAccessPermissions {
    static var allowsHighQualityPrinting: CGPDFAccessPermissions { fatalError() }
}
public extension CGPDFAccessPermissions {
    static var allowsLowQualityPrinting: CGPDFAccessPermissions { fatalError() }
}
public extension CGPDFAccessPermissions {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension CGPDFAccessPermissions {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension CGPDFAccessPermissions {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension CGPDFAccessPermissions {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension CGPDFAccessPermissions {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension CGPDFAccessPermissions {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension CGPDFAccessPermissions {
    var isEmpty: Bool { fatalError() }
}
public extension CGPDFAccessPermissions {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension CGPDFAccessPermissions {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CGPDFAccessPermissions {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension CGPDFAccessPermissions {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CGPDFAccessPermissions {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension CGPDFAccessPermissions {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension CGPDFAccessPermissions {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension CGPDFAccessPermissions {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension CGPDFBox {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGPDFBox {
    var hashValue: Int { fatalError() }
}
public extension CGPDFDataFormat {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGPDFDataFormat {
    var hashValue: Int { fatalError() }
}
public extension CGPDFDocument {
    var accessPermissions: CGPDFAccessPermissions { fatalError() }
}
public extension CGPDFDocument {
    var allowsCopying: Bool { fatalError() }
}
public extension CGPDFDocument {
    var allowsPrinting: Bool { fatalError() }
}
public extension CGPDFDocument {
    var catalog: CGPDFDictionaryRef? { fatalError() }
}
public extension CGPDFDocument {
    var fileIdentifier: CGPDFArrayRef? { fatalError() }
}
public extension CGPDFDocument {
    func getVersion(majorVersion: UnsafeMutablePointer<Int32>, minorVersion: UnsafeMutablePointer<Int32>) { fatalError() }
}
public extension CGPDFDocument {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGPDFDocument {
    var hashValue: Int { fatalError() }
}
public extension CGPDFDocument {
    var info: CGPDFDictionaryRef? { fatalError() }
}
public extension CGPDFDocument {
    var isEncrypted: Bool { fatalError() }
}
public extension CGPDFDocument {
    var isUnlocked: Bool { fatalError() }
}
public extension CGPDFDocument {
    var numberOfPages: Int { fatalError() }
}
public extension CGPDFDocument {
    var outline: CFDictionary? { fatalError() }
}
public extension CGPDFDocument {
    func page(at pageNumber: Int) -> CGPDFPage? { fatalError() }
}
public extension CGPDFDocument {
    class var typeID: CFTypeID { fatalError() }
}
public extension CGPDFDocument {
    func unlockWithPassword(_ password: UnsafePointer<CChar>) -> Bool { fatalError() }
}
public extension CGPDFPage {
    var dictionary: CGPDFDictionaryRef? { fatalError() }
}
public extension CGPDFPage {
    var document: CGPDFDocument? { fatalError() }
}
public extension CGPDFPage {
    func getBoxRect(_ box: CGPDFBox) -> CGRect { fatalError() }
}
public extension CGPDFPage {
    func getDrawingTransform(_ box: CGPDFBox, rect: CGRect, rotate: Int32, preserveAspectRatio: Bool) -> CGAffineTransform { fatalError() }
}
public extension CGPDFPage {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGPDFPage {
    var hashValue: Int { fatalError() }
}
public extension CGPDFPage {
    var pageNumber: Int { fatalError() }
}
public extension CGPDFPage {
    var rotationAngle: Int32 { fatalError() }
}
public extension CGPDFPage {
    class var typeID: CFTypeID { fatalError() }
}
public extension CGPDFTagProperty {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CGPDFTagProperty {
    static var actualText: CGPDFTagProperty { fatalError() }
}
public extension CGPDFTagProperty {
    static var alternativeText: CGPDFTagProperty { fatalError() }
}
public extension CGPDFTagProperty {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CGPDFTagProperty {
    var hashValue: Int { fatalError() }
}
public extension CGPDFTagProperty {
    static var languageText: CGPDFTagProperty { fatalError() }
}
public extension CGPDFTagProperty {
    static var titleText: CGPDFTagProperty { fatalError() }
}
public extension CGPSConverter {
    func convert(_ provider: CGDataProvider, consumer: CGDataConsumer, options: CFDictionary?) -> Bool { fatalError() }
}
public extension CGPSConverter {
    class var typeID: CFTypeID { fatalError() }
}
public extension CGPSConverterCallbacks {
    var beginDocument: CGPSConverterBeginDocumentCallback? { fatalError() }
}
public extension CGPSConverterCallbacks {
    var beginPage: CGPSConverterBeginPageCallback? { fatalError() }
}
public extension CGPSConverterCallbacks {
    var endDocument: CGPSConverterEndDocumentCallback? { fatalError() }
}
public extension CGPSConverterCallbacks {
    var endPage: CGPSConverterEndPageCallback? { fatalError() }
}
public extension CGPSConverterCallbacks {
    var noteMessage: CGPSConverterMessageCallback? { fatalError() }
}
public extension CGPSConverterCallbacks {
    var noteProgress: CGPSConverterProgressCallback? { fatalError() }
}
public extension CGPSConverterCallbacks {
    var releaseInfo: CGPSConverterReleaseInfoCallback? { fatalError() }
}
public extension CGPSConverterCallbacks {
    var version: UInt32 { fatalError() }
}
public extension CGPath {
    class var typeID: CFTypeID { fatalError() }
}
public extension CGPattern {
    class var typeID: CFTypeID { fatalError() }
}
public extension CGScreenUpdateMoveDelta {
    var dX: Int32 { fatalError() }
}
public extension CGScreenUpdateMoveDelta {
    var dY: Int32 { fatalError() }
}
public extension CGShading {
    class var typeID: CFTypeID { fatalError() }
}

// P1.2: display table helpers shared with AppKit's NSScreen (winsrv display
// list: width, height, scale, name).  Used by CGDisplayBounds / CGGetActiveDisplayList.
@_silgen_name("dw_ws_display_count") private func _dwDispCount() -> Int32
@_silgen_name("dw_ws_display_info") private func _dwDispInfo(_ i: Int32, _ out: UnsafeMutablePointer<Int64>?) -> Int32
@_silgen_name("dw_ws_display_text") private func _dwDispText(_ i: Int32, _ buf: UnsafeMutablePointer<UInt8>?, _ cap: Int) -> Int32
@_silgen_name("dw_ws_display_bounds") private func _dwDispBounds(_ i: Int32, _ out: UnsafeMutablePointer<Int64>?) -> Int32

func _dwDisplaySize(_ display: CGDirectDisplayID) -> (Int, Int) {
    let n = Int(_dwDispCount())
    if n <= 0 { return (1920, 1080) }
    let i = max(0, min(n - 1, Int(display) - 1))
    var info = [Int64](repeating: 0, count: 4)
    if _dwDispInfo(Int32(i), &info) == 0 { return (Int(info[0]), Int(info[1])) }
    return (1920, 1080)
}
func _dwDisplayBounds(_ display: CGDirectDisplayID) -> CGRect {
    let n = Int(_dwDispCount())
    let i = max(0, min(n - 1, Int(display) - 1))
    var info = [Int64](repeating: 0, count: 4)
    if _dwDispBounds(Int32(i), &info) == 0 {
        return CGRect(x: CGFloat(info[0]), y: CGFloat(info[1]), width: CGFloat(info[2]), height: CGFloat(info[3]))
    }
    let (w, h) = _dwDisplaySize(display)
    return CGRect(x: 0, y: 0, width: CGFloat(w), height: CGFloat(h))
}
func _dwGetActiveDisplayList(_ maxDisplays: UInt32, _ activeDisplays: UnsafeMutablePointer<CGDirectDisplayID>?, _ displayCount: UnsafeMutablePointer<UInt32>?) -> CGError {
    let n = min(Int(maxDisplays), max(1, Int(_dwDispCount())))
    if let list = activeDisplays {
        for i in 0..<n { list[i] = CGDirectDisplayID(i + 1) }
    }
    displayCount?.pointee = UInt32(n)
    return .success
}
