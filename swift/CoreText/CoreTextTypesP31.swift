// P27.19: CoreText missing top-level types.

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

public typealias BslnBaselineClass = UInt32
public typealias Fixed = Int32
public typealias CFComparisonResult = Int32
public typealias BslnBaselineRecord = (Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed)
public struct BslnFormat0Part {
    public init() {}
}
public typealias CTFontCollectionSortDescriptorsCallback = (CTFontDescriptor, CTFontDescriptor, UnsafeMutableRawPointer) -> CFComparisonResult
public enum CTFontDescriptorMatchingState: UInt32 {
    case didBegin
    case didFailWithError
    case didFinish
    case didFinishDownloading
    case didMatch
    case downloading
    case stalled
    case willBeginDownloading
    case willBeginQuerying
}
public typealias CTFontDescriptorProgressHandler = (CTFontDescriptorMatchingState, CFDictionary) -> Bool
public enum CTFontFormat: UInt32 {
    case bitmap
    case openTypePostScript
    case openTypeTrueType
    case postScript
    case trueType
    case unrecognized
}
public typealias CTRunDelegateDeallocateCallback = (UnsafeMutableRawPointer) -> Void
public typealias CTRunDelegateGetAscentCallback = (UnsafeMutableRawPointer) -> CGFloat
public typealias CTRunDelegateGetDescentCallback = (UnsafeMutableRawPointer) -> CGFloat
public typealias CTRunDelegateGetWidthCallback = (UnsafeMutableRawPointer) -> CGFloat
public struct CTRunStatus: OptionSet, Equatable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt32 = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public typealias TrakValue = Int16
public struct sfntCMapEncoding {
    public init() {}
}
