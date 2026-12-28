// P27.19: CoreGraphics missing top-level types.

import Foundation
import CoreGraphics

public typealias CFString = NSString
public typealias CFIndex = Int
public typealias CFArray = NSArray
public typealias CFDictionary = NSDictionary
public typealias CFData = NSData
public typealias CFTypeRef = AnyObject
public typealias CFTypeID = UInt
public typealias CFTimeInterval = Double
public typealias CFURL = NSURL
public typealias off_t = Int64

public typealias CGButtonCount = UInt32
public struct CGCaptureOptions: OptionSet, Equatable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt32 = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public typealias CGDataProviderGetBytePointerCallback = (UnsafeMutableRawPointer?) -> UnsafeRawPointer?
public typealias CGDataProviderGetBytesAtPositionCallback = (UnsafeMutableRawPointer?, UnsafeMutableRawPointer, off_t, Int) -> Int
public typealias CGDataProviderGetBytesCallback = (UnsafeMutableRawPointer?, UnsafeMutableRawPointer, Int) -> Int
public typealias CGDataProviderReleaseBytePointerCallback = (UnsafeMutableRawPointer?, UnsafeRawPointer) -> Void
public typealias CGDataProviderReleaseDataCallback = (UnsafeMutableRawPointer?, UnsafeRawPointer, Int) -> Void
public typealias CGDataProviderReleaseInfoCallback = (UnsafeMutableRawPointer?) -> Void
public typealias CGDataProviderRewindCallback = (UnsafeMutableRawPointer?) -> Void
public struct CGDataProviderSequentialCallbacks {
    public init() {}
}
public typealias CGDataProviderSkipForwardCallback = (UnsafeMutableRawPointer?, off_t) -> off_t
public struct CGDeviceColor {
    public init() {}
}
public typealias CGDirectDisplayID = UInt32
public typealias CGDisplayBlendFraction = Float
public struct CGDisplayChangeSummaryFlags: OptionSet, Equatable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt32 = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public typealias CGDisplayConfigRef = OpaquePointer
public typealias CGDisplayCount = UInt32
public typealias CGDisplayErr = CGError
public typealias CGDisplayFadeInterval = Float
public typealias CGDisplayFadeReservationToken = UInt32
public typealias CGDisplayReconfigurationCallBack = (CGDirectDisplayID, CGDisplayChangeSummaryFlags, UnsafeMutableRawPointer?) -> Void
public typealias CGDisplayReservationInterval = Float
public class CGDisplayStream: NSObject {
    public override init() { super.init() }
}
public typealias CGEventTapCallBack = (CGEventTapProxy, CGEventType, CGEvent, UnsafeMutableRawPointer?) -> Unmanaged<CGEvent>?
public struct __CGEventTapInformation { public init() {} }
public typealias CGEventTapInformation = __CGEventTapInformation
public enum CGEventTapLocation: UInt32 {
    case cgAnnotatedSessionEventTap
    case cgSessionEventTap
    case cghidEventTap
}
public typealias CGOpenGLDisplayMask = UInt32
public struct CGPDFAccessPermissions: OptionSet, Equatable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt32 = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public typealias CGPDFArrayApplierBlock = (Int, CGPDFObjectRef, UnsafeMutableRawPointer?) -> Bool
public typealias CGPDFArrayRef = OpaquePointer
public typealias CGPDFBoolean = UInt8
public enum CGPDFBox: UInt32 {
    case artBox
    case bleedBox
    case cropBox
    case mediaBox
    case trimBox
}
public typealias CGPDFContentStreamRef = OpaquePointer
public enum CGPDFDataFormat: UInt32 {
    case JPEG2000
    case jpegEncoded
    case raw
}
public typealias CGPDFDictionaryApplierBlock = (UnsafePointer<CChar>, CGPDFObjectRef, UnsafeMutableRawPointer?) -> Bool
public typealias CGPDFDictionaryApplierFunction = (UnsafePointer<CChar>, CGPDFObjectRef, UnsafeMutableRawPointer?) -> Void
public typealias CGPDFDictionaryRef = OpaquePointer
public class CGPDFDocument: NSObject {
    public override init() { super.init() }
}
public typealias CGPDFOperatorCallback = (CGPDFScannerRef, UnsafeMutableRawPointer?) -> Void
public typealias CGPDFOperatorTableRef = OpaquePointer
public class CGPDFPage: NSObject {
    public override init() { super.init() }
}
public typealias CGPDFReal = CGFloat
public typealias CGPDFScannerRef = OpaquePointer
public typealias CGPDFStreamRef = OpaquePointer
public typealias CGPDFStringRef = OpaquePointer
public struct CGPDFTagProperty {
    public init() {}
}
public typealias CGPSConverterBeginDocumentCallback = (UnsafeMutableRawPointer?) -> Void
public typealias CGPSConverterBeginPageCallback = (UnsafeMutableRawPointer?, Int, CFDictionary) -> Void
public struct CGPSConverterCallbacks {
    public init() {}
}
public typealias CGPSConverterEndDocumentCallback = (UnsafeMutableRawPointer?, Bool) -> Void
public typealias CGPSConverterEndPageCallback = (UnsafeMutableRawPointer?, Int, CFDictionary) -> Void
public typealias CGPSConverterMessageCallback = (UnsafeMutableRawPointer?, CFString) -> Void
public typealias CGPSConverterProgressCallback = (UnsafeMutableRawPointer?) -> Void
public typealias CGPSConverterReleaseInfoCallback = (UnsafeMutableRawPointer?) -> Void
public typealias CGPathApplierFunction = (UnsafeMutableRawPointer?, UnsafePointer<CGPathElement>) -> Void
public typealias CGPathApplyBlock = (UnsafePointer<CGPathElement>) -> Void
public typealias CGRectCount = UInt32
public typealias CGRefreshRate = Double
public typealias CGScreenRefreshCallback = (UInt32, UnsafePointer<CGRect>, UnsafeMutableRawPointer?) -> Void
public typealias CGScreenUpdateMoveCallback = (CGScreenUpdateMoveDelta, Int, UnsafePointer<CGRect>, UnsafeMutableRawPointer?) -> Void
public struct CGScreenUpdateMoveDelta {
    public init() {}
}
