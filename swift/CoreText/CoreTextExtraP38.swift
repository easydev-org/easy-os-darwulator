// P27.30: CoreText C-style function overloads (CFRange/CFDictionary/CFAttributedString).
import Foundation
import CoreGraphics

public func CTLineCreateWithAttributedString(_ attrString: NSAttributedString) -> CTLine {
    return CTLineCreateWithAttributedString(attrString, defaultFont: nil)
}
public func CTFramesetterCreateWithAttributedString(_ attrString: NSAttributedString) -> CTFramesetter {
    return CTFramesetterCreateWithAttributedString(attrString, font: nil)
}
public func CTFramesetterSuggestFrameSizeWithConstraints(_ framesetter: CTFramesetter, _ stringRange: CFRange, _ frameAttributes: NSDictionary?, _ constraints: CGSize, _ fitRange: UnsafeMutablePointer<CFRange>?) -> CGSize {
    return CTFramesetterSuggestFrameSizeWithConstraints(framesetter, stringRange, nil, constraints)
}
public func CTFrameGetLineOrigins(_ frame: CTFrame, _ range: CFRange, _ origins: UnsafeMutablePointer<CGPoint>) {
    let o = CTFrameGetLineOrigins(frame)
    for i in 0..<min(o.count, max(0, range.length)) { origins[i] = o[i] }
}
