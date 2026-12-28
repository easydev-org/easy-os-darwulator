// P27.26: CoreGraphics remaining initializers.

import Foundation
import CoreGraphics

public extension CGBitmapInfo {
    public init(rawValue: UInt32) { fatalError() }
}
public extension CGCaptureOptions {
    public init(rawValue: UInt32) { fatalError() }
}
public extension CGColor {
    public convenience init?(colorSpace space: CGColorSpace, components: UnsafePointer<CGFloat>) { fatalError() }
}
public extension CGColor {
    public convenience init(genericCMYKCyan cyan: CGFloat, magenta: CGFloat, yellow: CGFloat, black: CGFloat, alpha: CGFloat) { fatalError() }
}
public extension CGColor {
    public convenience init(genericGrayGamma2_2Gray gray: CGFloat, alpha: CGFloat) { fatalError() }
}
public extension CGColor {
    public convenience init?(patternSpace space: CGColorSpace, pattern: CGPattern, components: UnsafePointer<CGFloat>) { fatalError() }
}
public extension CGColor {
    public convenience init(srgbRed red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) { fatalError() }
}
public extension CGColorConversionInfo {
    public convenience init?(optionsSrc src: CGColorSpace, dst: CGColorSpace, options: CFDictionary?) { fatalError() }
}
public extension CGColorConversionInfo {
    public convenience init?(src: CGColorSpace, dst: CGColorSpace) { fatalError() }
}
public extension CGColorDataFormat {
    public init(version: UInt32, colorspace_info: Unmanaged<CFTypeRef>!, bitmap_info: CGBitmapInfo, bits_per_component: Int, bytes_per_row: Int, intent: CGColorRenderingIntent, decode: UnsafeMutablePointer<CGFloat>!) { fatalError() }
}
public extension CGColorSpace {
    public convenience init?(calibratedGrayWhitePoint whitePoint: UnsafePointer<CGFloat>, blackPoint: UnsafePointer<CGFloat>?, gamma: CGFloat) { fatalError() }
}
public extension CGColorSpace {
    public convenience init?(calibratedRGBWhitePoint whitePoint: UnsafePointer<CGFloat>, blackPoint: UnsafePointer<CGFloat>?, gamma: UnsafePointer<CGFloat>?, matrix: UnsafePointer<CGFloat>?) { fatalError() }
}
public extension CGColorSpace {
    public convenience init?(iccBasedNComponents nComponents: Int, range: UnsafePointer<CGFloat>?, profile: CGDataProvider, alternate: CGColorSpace?) { fatalError() }
}
public extension CGColorSpace {
    public convenience init?(iccData data: CFTypeRef) { fatalError() }
}
public extension CGColorSpace {
    public convenience init?(iccProfileData data: CFData) { fatalError() }
}
public extension CGColorSpace {
    public convenience init?(indexedBaseSpace baseSpace: CGColorSpace, last lastIndex: Int, colorTable: UnsafePointer<UInt8>) { fatalError() }
}
public extension CGColorSpace {
    public convenience init?(labWhitePoint whitePoint: UnsafePointer<CGFloat>, blackPoint: UnsafePointer<CGFloat>?, range: UnsafePointer<CGFloat>?) { fatalError() }
}
public extension CGColorSpace {
    public convenience init?(patternBaseSpace baseSpace: CGColorSpace?) { fatalError() }
}
public extension CGColorSpace {
    public convenience init?(platformColorSpaceRef ref: UnsafeRawPointer) { fatalError() }
}
public extension CGColorSpace {
    public convenience init?(propertyListPlist plist: CFPropertyList) { fatalError() }
}
public extension CGConfigureOption {
    public init(rawValue: UInt32) { fatalError() }
}
public extension CGContext {
    public convenience init?(_ url: CFURL, mediaBox: UnsafePointer<CGRect>?, _ auxiliaryInfo: CFDictionary?) { fatalError() }
}
public extension CGContext {
    public convenience init?(consumer: CGDataConsumer, mediaBox: UnsafePointer<CGRect>?, _ auxiliaryInfo: CFDictionary?) { fatalError() }
}
public extension CGContext {
    public convenience init?(data: UnsafeMutableRawPointer?, width: Int, height: Int, bitsPerComponent: Int, bytesPerRow: Int, space: CGColorSpace, bitmapInfo: UInt32) { fatalError() }
}
public extension CGContext {
    public convenience init?(data: UnsafeMutableRawPointer?, width: Int, height: Int, bitsPerComponent: Int, bytesPerRow: Int, space: CGColorSpace, bitmapInfo: UInt32, releaseCallback: CGBitmapContextReleaseDataCallback?, releaseInfo: UnsafeMutableRawPointer?) { fatalError() }
}
public extension CGDataConsumer {
    public convenience init?(info: UnsafeMutableRawPointer?, cbks: UnsafePointer<CGDataConsumerCallbacks>) { fatalError() }
}
public extension CGDataConsumer {
    public convenience init?(url: CFURL) { fatalError() }
}
public extension CGDataConsumerCallbacks {
    public init(putBytes: CGDataConsumerPutBytesCallback?, releaseConsumer: CGDataConsumerReleaseInfoCallback?) { fatalError() }
}
public extension CGDataProvider {
    public convenience init?(data: CFData) { fatalError() }
}
public extension CGDataProvider {
    public convenience init?(dataInfo info: UnsafeMutableRawPointer?, data: UnsafeRawPointer, size: Int, releaseData: CGDataProviderReleaseDataCallback) { fatalError() }
}
public extension CGDataProvider {
    public convenience init?(directInfo info: UnsafeMutableRawPointer?, size: off_t, callbacks: UnsafePointer<CGDataProviderDirectCallbacks>) { fatalError() }
}
public extension CGDataProvider {
    public convenience init?(filename: UnsafePointer<CChar>) { fatalError() }
}
public extension CGDataProvider {
    public convenience init?(sequentialInfo info: UnsafeMutableRawPointer?, callbacks: UnsafePointer<CGDataProviderSequentialCallbacks>) { fatalError() }
}
public extension CGDataProvider {
    public convenience init?(url: CFURL) { fatalError() }
}
public extension CGDataProviderDirectCallbacks {
    public init(version: UInt32, getBytePointer: CGDataProviderGetBytePointerCallback?, releaseBytePointer: CGDataProviderReleaseBytePointerCallback?, getBytesAtPosition: CGDataProviderGetBytesAtPositionCallback?, releaseInfo: CGDataProviderReleaseInfoCallback?) { fatalError() }
}
public extension CGDataProviderSequentialCallbacks {
    public init(version: UInt32, getBytes: CGDataProviderGetBytesCallback?, skipForward: CGDataProviderSkipForwardCallback?, rewind: CGDataProviderRewindCallback?, releaseInfo: CGDataProviderReleaseInfoCallback?) { fatalError() }
}
public extension CGDeviceColor {
    public init(red: Float, green: Float, blue: Float) { fatalError() }
}
public extension CGDisplayChangeSummaryFlags {
    public init(rawValue: UInt32) { fatalError() }
}
public extension CGEvent {
    public convenience init?(keyboardEventSource source: CGEventSource?, virtualKey: CGKeyCode, keyDown: Bool) { fatalError() }
}
public extension CGEvent {
    public convenience init?(mouseEventSource source: CGEventSource?, mouseType: CGEventType, mouseCursorPosition: CGPoint, mouseButton: CGMouseButton) { fatalError() }
}
public extension CGEvent {
    public convenience init?(scrollWheelEvent2Source source: CGEventSource?, units: CGScrollEventUnit, wheelCount: UInt32, wheel1: Int32, wheel2: Int32, wheel3: Int32) { fatalError() }
}
public extension CGEvent {
    public convenience init?(source: CGEventSource?) { fatalError() }
}
public extension CGEventFilterMask {
    public init(rawValue: UInt32) { fatalError() }
}
public extension CGEventFlags {
    public init(rawValue: UInt64) { fatalError() }
}
public extension CGEventSource {
    public convenience init?(event: CGEvent?) { fatalError() }
}
public extension CGEventSource {
    public convenience init?(stateID: CGEventSourceStateID) { fatalError() }
}
public extension CGFont {
    public convenience init?(_ name: CFString) { fatalError() }
}
public extension CGFunction {
    public convenience init?(info: UnsafeMutableRawPointer?, domainDimension: Int, domain: UnsafePointer<CGFloat>?, rangeDimension: Int, range: UnsafePointer<CGFloat>?, callbacks: UnsafePointer<CGFunctionCallbacks>) { fatalError() }
}
public extension CGFunctionCallbacks {
    public init(version: UInt32, evaluate: CGFunctionEvaluateCallback?, releaseInfo: CGFunctionReleaseInfoCallback?) { fatalError() }
}
public extension CGGradient {
    public convenience init?(colorSpace space: CGColorSpace, colorComponents components: UnsafePointer<CGFloat>, locations: UnsafePointer<CGFloat>?, count: Int) { fatalError() }
}
public extension CGGradientDrawingOptions {
    public init(rawValue: UInt32) { fatalError() }
}
public extension CGImage {
    public convenience init?(headroom: Float, width: Int, height: Int, bitsPerComponent: Int, bitsPerPixel: Int, bytesPerRow: Int, space: CGColorSpace, bitmapInfo: CGBitmapInfo, provider: CGDataProvider, decode: UnsafePointer<CGFloat>?, shouldInterpolate: Bool, intent: CGColorRenderingIntent) { fatalError() }
}
public extension CGImage {
    public convenience init?(jpegDataProviderSource source: CGDataProvider, decode: UnsafePointer<CGFloat>?, shouldInterpolate: Bool, intent: CGColorRenderingIntent) { fatalError() }
}
public extension CGImage {
    public convenience init?(maskWidth width: Int, height: Int, bitsPerComponent: Int, bitsPerPixel: Int, bytesPerRow: Int, provider: CGDataProvider, decode: UnsafePointer<CGFloat>?, shouldInterpolate: Bool) { fatalError() }
}
public extension CGImage {
    public convenience init?(pngDataProviderSource source: CGDataProvider, decode: UnsafePointer<CGFloat>?, shouldInterpolate: Bool, intent: CGColorRenderingIntent) { fatalError() }
}
public extension CGImage {
    public convenience init?(width: Int, height: Int, bitsPerComponent: Int, bitsPerPixel: Int, bytesPerRow: Int, space: CGColorSpace, bitmapInfo: CGBitmapInfo, provider: CGDataProvider, decode: UnsafePointer<CGFloat>?, shouldInterpolate: Bool, intent: CGColorRenderingIntent) { fatalError() }
}
public extension CGLayer {
    public convenience init?(_ context: CGContext, size: CGSize, auxiliaryInfo: CFDictionary?) { fatalError() }
}
public extension CGPDFAccessPermissions {
    public init(rawValue: UInt32) { fatalError() }
}
public extension CGPDFDocument {
    public convenience init?(_ url: CFURL) { fatalError() }
}
public extension CGPDFTagProperty {
    public init(rawValue: CFString) { fatalError() }
}
public extension CGPSConverter {
    public convenience init?(info: UnsafeMutableRawPointer?, callbacks: UnsafePointer<CGPSConverterCallbacks>, options: CFDictionary?) { fatalError() }
}
public extension CGPSConverterCallbacks {
    public init(version: UInt32, beginDocument: CGPSConverterBeginDocumentCallback?, endDocument: CGPSConverterEndDocumentCallback?, beginPage: CGPSConverterBeginPageCallback?, endPage: CGPSConverterEndPageCallback?, noteProgress: CGPSConverterProgressCallback?, noteMessage: CGPSConverterMessageCallback?, releaseInfo: CGPSConverterReleaseInfoCallback?) { fatalError() }
}
public extension CGPath {
    public convenience init(ellipseIn rect: CGRect, transform: UnsafePointer<CGAffineTransform>?) { fatalError() }
}
public extension CGPath {
    public convenience init(rect: CGRect, transform: UnsafePointer<CGAffineTransform>?) { fatalError() }
}
public extension CGPath {
    public convenience init(roundedRect rect: CGRect, cornerWidth: CGFloat, cornerHeight: CGFloat, transform: UnsafePointer<CGAffineTransform>?) { fatalError() }
}
public extension CGPattern {
    public convenience init?(info: UnsafeMutableRawPointer?, bounds: CGRect, matrix: CGAffineTransform, xStep: CGFloat, yStep: CGFloat, tiling: CGPatternTiling, isColored: Bool, callbacks: UnsafePointer<CGPatternCallbacks>) { fatalError() }
}
public extension CGPatternCallbacks {
    public init(version: UInt32, drawPattern: CGPatternDrawPatternCallback?, releaseInfo: CGPatternReleaseInfoCallback?) { fatalError() }
}
public extension CGScreenUpdateMoveDelta {
    public init(dX: Int32, dY: Int32) { fatalError() }
}
public extension CGScreenUpdateOperation {
    public init(rawValue: UInt32) { fatalError() }
}
public extension CGShading {
    public convenience init?(axialSpace space: CGColorSpace, start: CGPoint, end: CGPoint, function: CGFunction, extendStart: Bool, extendEnd: Bool) { fatalError() }
}
public extension CGShading {
    public convenience init?(radialSpace space: CGColorSpace, start: CGPoint, startRadius: CGFloat, end: CGPoint, endRadius: CGFloat, function: CGFunction, extendStart: Bool, extendEnd: Bool) { fatalError() }
}
public extension CGWindowImageOption {
    public init(rawValue: UInt32) { fatalError() }
}
public extension CGWindowListOption {
    public init(rawValue: UInt32) { fatalError() }
}
