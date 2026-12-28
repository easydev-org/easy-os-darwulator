// P27.28: CoreText remaining surface members (signature-aware).

import Foundation
import CoreGraphics

public extension ALMXHeader {
    var Version: Fixed { fatalError() }
}
public extension BslnFormat0Part {
    var deltas: (Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16) { fatalError() }
}
public extension BslnFormatUnion {
    var fmt0Part: BslnFormat0Part { get { fatalError() } set { fatalError() } }
}
public extension BslnTable {
    var version: Fixed { fatalError() }
}
public extension CTFont {
    static func != (lhs: CTFont, rhs: CTFont) -> Bool { fatalError() }
}
public extension CTFont {
    static func == (left: CTFont, right: CTFont) -> Bool { fatalError() }
}
public extension CTFontCollection {
    static func != (lhs: CTFontCollection, rhs: CTFontCollection) -> Bool { fatalError() }
}
public extension CTFontCollection {
    static func == (left: CTFontCollection, right: CTFontCollection) -> Bool { fatalError() }
}
public extension CTFontDescriptor {
    static func != (lhs: CTFontDescriptor, rhs: CTFontDescriptor) -> Bool { fatalError() }
}
public extension CTFontDescriptor {
    static func == (left: CTFontDescriptor, right: CTFontDescriptor) -> Bool { fatalError() }
}
public extension CTFontDescriptorMatchingState {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTFontDescriptorMatchingState {
    var hashValue: Int { fatalError() }
}
public extension CTFontFormat {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTFontFormat {
    var hashValue: Int { fatalError() }
}
public extension CTFrame {
    static func != (lhs: CTFrame, rhs: CTFrame) -> Bool { fatalError() }
}
public extension CTFrame {
    static func == (left: CTFrame, right: CTFrame) -> Bool { fatalError() }
}
public extension CTFramesetter {
    static func != (lhs: CTFramesetter, rhs: CTFramesetter) -> Bool { fatalError() }
}
public extension CTFramesetter {
    static func == (left: CTFramesetter, right: CTFramesetter) -> Bool { fatalError() }
}
public extension CTGlyphInfo {
    static func != (lhs: CTGlyphInfo, rhs: CTGlyphInfo) -> Bool { fatalError() }
}
public extension CTGlyphInfo {
    static func == (left: CTGlyphInfo, right: CTGlyphInfo) -> Bool { fatalError() }
}
public extension CTLine {
    static func != (lhs: CTLine, rhs: CTLine) -> Bool { fatalError() }
}
public extension CTLine {
    static func == (left: CTLine, right: CTLine) -> Bool { fatalError() }
}
public extension CTParagraphStyle {
    static func != (lhs: CTParagraphStyle, rhs: CTParagraphStyle) -> Bool { fatalError() }
}
public extension CTParagraphStyle {
    static func == (left: CTParagraphStyle, right: CTParagraphStyle) -> Bool { fatalError() }
}
public extension CTRubyAnnotation {
    static func != (lhs: CTRubyAnnotation, rhs: CTRubyAnnotation) -> Bool { fatalError() }
}
public extension CTRubyAnnotation {
    static func == (left: CTRubyAnnotation, right: CTRubyAnnotation) -> Bool { fatalError() }
}
public extension CTRun {
    static func != (lhs: CTRun, rhs: CTRun) -> Bool { fatalError() }
}
public extension CTRun {
    static func == (left: CTRun, right: CTRun) -> Bool { fatalError() }
}
public extension CTRunDelegate {
    static func != (lhs: CTRunDelegate, rhs: CTRunDelegate) -> Bool { fatalError() }
}
public extension CTRunDelegate {
    static func == (left: CTRunDelegate, right: CTRunDelegate) -> Bool { fatalError() }
}
public extension CTRunDelegateCallbacks {
    var dealloc: CTRunDelegateDeallocateCallback { fatalError() }
}
public extension CTRunDelegateCallbacks {
    var getAscent: CTRunDelegateGetAscentCallback { fatalError() }
}
public extension CTRunDelegateCallbacks {
    var getDescent: CTRunDelegateGetDescentCallback { fatalError() }
}
public extension CTRunDelegateCallbacks {
    var getWidth: CTRunDelegateGetWidthCallback { fatalError() }
}
public extension CTRunDelegateCallbacks {
    var version: CFIndex { fatalError() }
}
public extension CTRunStatus {
    static var hasNonIdentityMatrix: CTRunStatus { fatalError() }
}
public extension CTRunStatus {
    static var nonMonotonic: CTRunStatus { fatalError() }
}
public extension CTRunStatus {
    static var rightToLeft: CTRunStatus { fatalError() }
}
public extension CTTextTab {
    static func != (lhs: CTTextTab, rhs: CTTextTab) -> Bool { fatalError() }
}
public extension CTTextTab {
    static func == (left: CTTextTab, right: CTTextTab) -> Bool { fatalError() }
}
public extension CTTypesetter {
    static func != (lhs: CTTypesetter, rhs: CTTypesetter) -> Bool { fatalError() }
}
public extension CTTypesetter {
    static func == (left: CTTypesetter, right: CTTypesetter) -> Bool { fatalError() }
}
public extension FontVariation {
    var value: Fixed { fatalError() }
}
public extension JustPCConditionalAddAction {
    var substThreshold: Fixed { fatalError() }
}
public extension JustPCDecompositionAction {
    var lowerLimit: Fixed { fatalError() }
}
public extension JustPCDecompositionAction {
    var upperLimit: Fixed { fatalError() }
}
public extension JustPCDuctilityAction {
    var maximumLimit: Fixed { fatalError() }
}
public extension JustPCDuctilityAction {
    var minimumLimit: Fixed { fatalError() }
}
public extension JustPCDuctilityAction {
    var noStretchValue: Fixed { fatalError() }
}
public extension JustTable {
    var version: Fixed { fatalError() }
}
public extension JustWidthDeltaEntry {
    var afterGrowLimit: Fixed { fatalError() }
}
public extension JustWidthDeltaEntry {
    var afterShrinkLimit: Fixed { fatalError() }
}
public extension JustWidthDeltaEntry {
    var beforeGrowLimit: Fixed { fatalError() }
}
public extension JustWidthDeltaEntry {
    var beforeShrinkLimit: Fixed { fatalError() }
}
public extension KernTableHeader {
    var version: Fixed { fatalError() }
}
public extension KerxTableHeader {
    var version: Fixed { fatalError() }
}
public extension LcarCaretTable {
    var version: Fixed { fatalError() }
}
public extension MortTable {
    var version: Fixed { fatalError() }
}
public extension MorxTable {
    var version: Fixed { fatalError() }
}
public extension OpbdTable {
    var version: Fixed { fatalError() }
}
public extension PropTable {
    var version: Fixed { fatalError() }
}
public extension ROTAHeader {
    var Version: Fixed { fatalError() }
}
public extension TrakTable {
    var version: Fixed { fatalError() }
}
public extension TrakTableEntry {
    var track: Fixed { fatalError() }
}
public extension sfntCMapEncoding {
    var offset: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension sfntCMapEncoding {
    var platformID: UInt16 { fatalError() }
}
public extension sfntCMapEncoding {
    var scriptID: UInt16 { fatalError() }
}
public extension sfntCMapHeader {
    var encoding: sfntCMapEncoding { fatalError() }
}
public extension sfntDescriptorHeader {
    var version: Fixed { fatalError() }
}
public extension sfntFontDescriptor {
    var value: Fixed { fatalError() }
}
public extension sfntInstance {
    var coord: Fixed { fatalError() }
}
public extension sfntVariationAxis {
    var defaultValue: Fixed { fatalError() }
}
public extension sfntVariationAxis {
    var maxValue: Fixed { fatalError() }
}
public extension sfntVariationAxis {
    var minValue: Fixed { fatalError() }
}
public extension sfntVariationHeader {
    var version: Fixed { fatalError() }
}
