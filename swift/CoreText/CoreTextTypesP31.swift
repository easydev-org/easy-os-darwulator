// P27.19: CoreText missing top-level types.

import Foundation
import CoreGraphics

public typealias CFString = String
public typealias CFIndex = Int
public typealias CFArray = [Any]
public typealias CFDictionary = [AnyHashable: Any]
public typealias CFData = Data
public typealias CFTypeRef = AnyObject
public typealias CFTypeID = UInt
public typealias CFTimeInterval = Double
public typealias CFURL = URL

public typealias BslnBaselineClass = UInt32
public typealias Fixed = Int32
public typealias CFComparisonResult = Int32
public typealias BslnBaselineRecord = (Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed, Fixed)
public struct BslnFormat0Part {
    public init() {}
}
public typealias CTFontCollectionSortDescriptorsCallback = (CTFontDescriptor, CTFontDescriptor, UnsafeMutableRawPointer) -> CFComparisonResult
public enum CTFontDescriptorMatchingState {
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
public enum CTFontFormat {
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
public struct CTRunStatus {
    public init() {}
}
public typealias TrakValue = Int16
public struct sfntCMapEncoding {
    public init() {}
}
