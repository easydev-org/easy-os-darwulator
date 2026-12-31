// P27.12: CoreText Apple-ABI surface stubs (missing types + members).

import Foundation
import CoreGraphics

public struct ALMXGlyphEntry {
    public init() {}
}
public struct ALMXHeader {
    public init() {}
}
public var ATSFONTREF_DEFINED: Int32 { fatalError() }
public typealias ATSFontRef = UInt32
public struct AnchorPoint {
    public init() {}
}
public struct AnchorPointTable {
    public init() {}
}
public struct AnkrTable {
    public init() {}
}
public struct BslnFormat1Part {
    public init() {}
}
public struct BslnFormat2Part {
    public init() {}
}
public struct BslnFormat3Part {
    public init() {}
}
public struct BslnFormatUnion {
    public init() {}
}
public struct BslnTable {
    public init() {}
}
public typealias BslnTableFormat = UInt16
public typealias BslnTablePtr = UnsafeMutablePointer<BslnTable>
public protocol CTAdaptiveImageProviding: NSObjectProtocol {
}
public enum CTCharacterCollection: Int, Hashable {
    case adobeCNS1
    case adobeGB1
    case adobeJapan1
    case adobeJapan2
    case adobeKorea1
    case identityMapping
}
public class CTFontCollection: NSObject {
    public override init() { super.init() }
}
public struct CTFontCollectionCopyOptions: OptionSet, Equatable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt32 = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public func CTFontCollectionCreateMutableCopy(_ original: CTFontCollection) -> CTMutableFontCollection { fatalError() }
public func CTFontGetBoundingBox(_ font: CTFont) -> CGRect { return _dwCTFontBBox(font) }
public func CTFontGetMatrix(_ font: CTFont) -> CGAffineTransform { return font.matrix }
public func CTFontGetPlatformFont(_ font: CTFont, _ attributes: UnsafeMutablePointer<Unmanaged<CTFontDescriptor>?>?) -> ATSFontRef { fatalError() }
public func CTFontGetSlantAngle(_ font: CTFont) -> CGFloat { return _dwCTFontSlantAngle(font) }
public func CTFontGetStringEncoding(_ font: CTFont) -> CFStringEncoding { return 0x08000100 }
public func CTFontGetSymbolicTraits(_ font: CTFont) -> CTFontSymbolicTraits { return CTFontSymbolicTraits(rawValue: _dwCTFontTraits(font)) }
public func CTFontGetTypographicBoundsForAdaptiveImageProvider(_ font: CTFont, _ provider: (any CTAdaptiveImageProviding)?) -> CGRect { fatalError() }
public func CTFontGetUnderlinePosition(_ font: CTFont) -> CGFloat { return _dwCTFontUnderlinePosition(font) }
public func CTFontGetUnderlineThickness(_ font: CTFont) -> CGFloat { return _dwCTFontUnderlineThickness(font) }
public func CTFontGetUnitsPerEm(_ font: CTFont) -> UInt32 { return UInt32(font.unitsPerEm) }
public func CTFontHasTable(_ font: CTFont, _ tag: CTFontTableTag) -> Bool { return font.numberOfGlyphs > 0 }
public enum CTFontManagerAutoActivationSetting: Int, Hashable {
    case `default`
    case disabled
    case enabled
    case promptUser
}
public enum CTFontManagerError: Int, Hashable {
    case alreadyRegistered
    case assetNotFound
    case cancelledByUser
    case duplicatedName
    case exceededResourceLimit
    case fileNotFound
    case inUse
    case insufficientInfo
    case insufficientPermissions
    case invalidFilePath
    case invalidFontData
    case missingEntitlement
    case notRegistered
    case registrationFailed
    case systemRequired
    case unrecognizedFormat
    case unsupportedScope
}
public enum CTFontManagerScope: Int, Hashable {
    case none
    case persistent
    case process
    case session
}
public struct CTFontOptions: OptionSet, Equatable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt32 = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public enum CTFontOrientation: Int, Hashable {
    case `default`
    case horizontal
    case vertical
}
public typealias CTFontPriority = UInt32
public struct CTFontStylisticClass: OptionSet, Equatable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt32 = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public struct CTFontSymbolicTraits: OptionSet, Equatable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt32 = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public struct CTFontTableOptions: OptionSet, Equatable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt32 = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public typealias CTFontTableTag = FourCharCode
public enum CTFontUIFontType: Int, Hashable {
    case alertHeader
    case application
    case controlContent
    case emphasizedSystem
    case emphasizedSystemDetail
    case label
    case menuItem
    case menuItemCmdKey
    case menuItemMark
    case menuTitle
    case message
    case miniEmphasizedSystem
    case miniSystem
    case none
    case palette
    case pushButton
    case smallEmphasizedSystem
    case smallSystem
    case smallToolbar
    case system
    case systemDetail
    case toolTip
    case toolbar
    case user
    case userFixedPitch
    case utilityWindowTitle
    case views
    case windowTitle
}
public func CTFrameDraw(_ frame: CTFrame, _ context: CGContext) { fatalError() }
public func CTFrameGetPath(_ frame: CTFrame) -> CGPath { fatalError() }
public enum CTFramePathFillRule: Int, Hashable {
    case evenOdd
    case windingNumber
}
public enum CTFrameProgression: Int, Hashable {
    case leftToRight
    case rightToLeft
    case topToBottom
}
public func CTFramesetterCreateWithTypesetter(_ typesetter: CTTypesetter) -> CTFramesetter { fatalError() }
public func CTFramesetterGetTypesetter(_ framesetter: CTFramesetter) -> CTTypesetter { fatalError() }
public func CTGetCoreTextVersion() -> UInt32 { fatalError() }
public class CTGlyphInfo: NSObject {
    public override init() { super.init() }
}
public func CTGlyphInfoGetCharacterCollection(_ glyphInfo: CTGlyphInfo) -> CTCharacterCollection { fatalError() }
public func CTGlyphInfoGetGlyph(_ glyphInfo: CTGlyphInfo) -> CGGlyph { fatalError() }
public struct CTLineBoundsOptions: OptionSet, Equatable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt32 = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public enum CTLineBreakMode: Int, Hashable {
    case byCharWrapping
    case byClipping
    case byTruncatingHead
    case byTruncatingMiddle
    case byTruncatingTail
    case byWordWrapping
}
public func CTLineCreateJustifiedLine(_ line: CTLine, _ justificationFactor: CGFloat, _ justificationWidth: Double) -> CTLine? { fatalError() }
public func CTLineCreateTruncatedLine(_ line: CTLine, _ width: Double, _ truncationType: CTLineTruncationType, _ truncationToken: CTLine?) -> CTLine? { fatalError() }
public func CTLineDraw(_ line: CTLine, _ context: CGContext) { fatalError() }
public func CTLineGetBoundsWithOptions(_ line: CTLine, _ options: CTLineBoundsOptions) -> CGRect { fatalError() }
public func CTLineGetImageBounds(_ line: CTLine, _ context: CGContext?) -> CGRect { fatalError() }
public func CTLineGetPenOffsetForFlush(_ line: CTLine, _ flushFactor: CGFloat, _ flushWidth: Double) -> Double { fatalError() }
public func CTLineGetTrailingWhitespaceWidth(_ line: CTLine) -> Double { fatalError() }
public func CTLineGetTypographicBounds(_ line: CTLine, _ ascent: UnsafeMutablePointer<CGFloat>?, _ descent: UnsafeMutablePointer<CGFloat>?, _ leading: UnsafeMutablePointer<CGFloat>?) -> Double { fatalError() }
public enum CTLineTruncationType: Int, Hashable {
    case end
    case middle
    case start
}
public class CTMutableFontCollection: NSObject {
    public override init() { super.init() }
}
public func CTParagraphStyleCreateCopy(_ paragraphStyle: CTParagraphStyle) -> CTParagraphStyle { fatalError() }
public func CTParagraphStyleGetValueForSpecifier(_ paragraphStyle: CTParagraphStyle, _ spec: CTParagraphStyleSpecifier, _ valueBufferSize: Int, _ valueBuffer: UnsafeMutableRawPointer) -> Bool { fatalError() }
public enum CTParagraphStyleSpecifier: Int, Hashable {
    case alignment
    case baseWritingDirection
    case count
    case defaultTabInterval
    case firstLineHeadIndent
    case headIndent
    case lineBoundsOptions
    case lineBreakMode
    case lineHeightMultiple
    case lineSpacingAdjustment
    case maximumLineHeight
    case maximumLineSpacing
    case minimumLineHeight
    case minimumLineSpacing
    case paragraphSpacing
    case paragraphSpacingBefore
    case tabStops
    case tailIndent
}
public enum CTRubyAlignment: Int, Hashable {
    case auto
    case center
    case distributeLetter
    case distributeSpace
    case end
    case invalid
    case lineEdge
    case start
}
public class CTRubyAnnotation: NSObject {
    public override init() { super.init() }
}
public func CTRubyAnnotationCreateCopy(_ rubyAnnotation: CTRubyAnnotation) -> CTRubyAnnotation { fatalError() }
public func CTRubyAnnotationGetAlignment(_ rubyAnnotation: CTRubyAnnotation) -> CTRubyAlignment { fatalError() }
public func CTRubyAnnotationGetOverhang(_ rubyAnnotation: CTRubyAnnotation) -> CTRubyOverhang { fatalError() }
public func CTRubyAnnotationGetSizeFactor(_ rubyAnnotation: CTRubyAnnotation) -> CGFloat { fatalError() }
public enum CTRubyOverhang: Int, Hashable {
    case auto
    case end
    case invalid
    case none
    case start
}
public enum CTRubyPosition: Int, Hashable {
    case after
    case before
    case count
    case inline
    case interCharacter
}
public class CTRunDelegate: NSObject {
    public override init() { super.init() }
}
public struct CTRunDelegateCallbacks {
    public init() {}
}
public func CTRunDelegateCreate(_ callbacks: UnsafePointer<CTRunDelegateCallbacks>, _ refCon: UnsafeMutableRawPointer?) -> CTRunDelegate? { fatalError() }
public class CTTextTab: NSObject {
    public override init() { super.init() }
}
public func CTTextTabGetAlignment(_ tab: CTTextTab) -> CTTextAlignment { fatalError() }
public func CTTextTabGetLocation(_ tab: CTTextTab) -> Double { fatalError() }
public struct CTUnderlineStyle: OptionSet, Equatable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt32 = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public struct CTUnderlineStyleModifiers: OptionSet, Equatable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public init() { self.rawValue = 0 }
    public init<S: Sequence>(_ sequence: S) where S.Element == Self { var v: UInt32 = 0; for e in sequence { v |= e.rawValue }; self.rawValue = v }
}
public enum CTWritingDirection: Int, Hashable {
    case leftToRight
    case natural
    case rightToLeft
}
public typealias FontLanguageCode = UInt32
public typealias FontNameCode = UInt32
public typealias FontPlatformCode = UInt32
public typealias FontScriptCode = UInt32
public struct FontVariation {
    public init() {}
}
public struct JustDirectionTable {
    public init() {}
}
public struct JustPCAction {
    public init() {}
}
public struct JustPCActionSubrecord {
    public init() {}
}
public typealias JustPCActionType = UInt16
public struct JustPCConditionalAddAction {
    public init() {}
}
public struct JustPCDecompositionAction {
    public init() {}
}
public struct JustPCDuctilityAction {
    public init() {}
}
public struct JustPCGlyphRepeatAddAction {
    public init() {}
}
public typealias JustPCUnconditionalAddAction = UInt16
public struct JustPostcompTable {
    public init() {}
}
public struct JustTable {
    public init() {}
}
public struct JustWidthDeltaEntry {
    public init() {}
}
public struct JustWidthDeltaGroup {
    public init() {}
}
public typealias JustificationFlags = UInt16
public typealias KernArrayOffset = UInt16
public struct KernFormatSpecificHeader {
    public init() {}
}
public struct KernIndexArrayHeader {
    public init() {}
}
public struct KernKerningPair {
    public init() {}
}
public typealias KernKerningValue = Int16
public struct KernOffsetTable {
    public init() {}
}
public typealias KernOffsetTablePtr = UnsafeMutablePointer<KernOffsetTable>
public struct KernOrderedListEntry {
    public init() {}
}
public typealias KernOrderedListEntryPtr = UnsafeMutablePointer<KernOrderedListEntry>
public struct KernOrderedListHeader {
    public init() {}
}
public struct KernSimpleArrayHeader {
    public init() {}
}
public struct KernStateEntry {
    public init() {}
}
public struct KernStateHeader {
    public init() {}
}
public struct KernSubtableHeader {
    public init() {}
}
public typealias KernSubtableHeaderPtr = UnsafeMutablePointer<KernSubtableHeader>
public typealias KernSubtableInfo = UInt16
public typealias KernTableFormat = UInt8
public struct KernTableHeader {
    public init() {}
}
public typealias KernTableHeaderHandle = UnsafeMutablePointer<KernTableHeaderPtr?>
public typealias KernTableHeaderPtr = UnsafeMutablePointer<KernTableHeader>
public struct KernVersion0Header {
    public init() {}
}
public struct KernVersion0SubtableHeader {
    public init() {}
}
public struct KerxAnchorPointAction {
    public init() {}
}
public typealias KerxArrayOffset = UInt32
public struct KerxControlPointAction {
    public init() {}
}
public struct KerxControlPointEntry {
    public init() {}
}
public struct KerxControlPointHeader {
    public init() {}
}
public struct KerxCoordinateAction {
    public init() {}
}
public struct KerxFormatSpecificHeader {
    public init() {}
}
public struct KerxIndexArrayHeader {
    public init() {}
}
public struct KerxKerningPair {
    public init() {}
}
public struct KerxOrderedListEntry {
    public init() {}
}
public typealias KerxOrderedListEntryPtr = UnsafeMutablePointer<KerxOrderedListEntry>
public struct KerxOrderedListHeader {
    public init() {}
}
public struct KerxSimpleArrayHeader {
    public init() {}
}
public struct KerxStateEntry {
    public init() {}
}
public struct KerxStateHeader {
    public init() {}
}
public typealias KerxSubtableCoverage = UInt32
public struct KerxSubtableHeader {
    public init() {}
}
public typealias KerxSubtableHeaderPtr = UnsafeMutablePointer<KerxSubtableHeader>
public struct KerxTableHeader {
    public init() {}
}
public typealias KerxTableHeaderHandle = UnsafeMutablePointer<KerxTableHeaderPtr?>
public typealias KerxTableHeaderPtr = UnsafeMutablePointer<KerxTableHeader>
public struct LcarCaretClassEntry {
    public init() {}
}
public struct LcarCaretTable {
    public init() {}
}
public typealias LcarCaretTablePtr = UnsafeMutablePointer<LcarCaretTable>
public struct LtagStringRange {
    public init() {}
}
public struct LtagTable {
    public init() {}
}
public struct MortChain {
    public init() {}
}
public struct MortContextualSubtable {
    public init() {}
}
public struct MortFeatureEntry {
    public init() {}
}
public struct MortInsertionSubtable {
    public init() {}
}
public typealias MortLigatureActionEntry = UInt32
public struct MortLigatureSubtable {
    public init() {}
}
public struct MortRearrangementSubtable {
    public init() {}
}
public struct MortSpecificSubtable {
    public init() {}
}
public struct MortSubtable {
    public init() {}
}
public typealias MortSubtableMaskFlags = UInt32
public struct MortSwashSubtable {
    public init() {}
}
public struct MortTable {
    public init() {}
}
public struct MorxChain {
    public init() {}
}
public struct MorxContextualSubtable {
    public init() {}
}
public struct MorxInsertionSubtable {
    public init() {}
}
public struct MorxLigatureSubtable {
    public init() {}
}
public struct MorxRearrangementSubtable {
    public init() {}
}
public struct MorxSpecificSubtable {
    public init() {}
}
public struct MorxSubtable {
    public init() {}
}
public struct MorxTable {
    public init() {}
}
public struct OpbdSideValues {
    public init() {}
}
public struct OpbdTable {
    public init() {}
}
public typealias OpbdTableFormat = UInt16
public typealias PropCharProperties = UInt16
public struct PropLookupSegment {
    public init() {}
}
public struct PropLookupSingle {
    public init() {}
}
public struct PropTable {
    public init() {}
}
public struct ROTAGlyphEntry {
    public init() {}
}
public struct ROTAHeader {
    public init() {}
}
public struct SFNTLookupArrayHeader {
    public init() {}
}
public struct SFNTLookupBinarySearchHeader {
    public init() {}
}
public struct SFNTLookupFormatSpecificHeader {
    public init() {}
}
public typealias SFNTLookupKind = UInt32
public typealias SFNTLookupOffset = UInt16
public struct SFNTLookupSegment {
    public init() {}
}
public struct SFNTLookupSegmentHeader {
    public init() {}
}
public struct SFNTLookupSingle {
    public init() {}
}
public struct SFNTLookupSingleHeader {
    public init() {}
}
public struct SFNTLookupTable {
    public init() {}
}
public typealias SFNTLookupTableFormat = UInt16
public typealias SFNTLookupTableHandle = UnsafeMutablePointer<SFNTLookupTablePtr?>
public typealias SFNTLookupTablePtr = UnsafeMutablePointer<SFNTLookupTable>
public struct SFNTLookupTrimmedArrayHeader {
    public init() {}
}
public typealias SFNTLookupValue = UInt16
public struct SFNTLookupVectorHeader {
    public init() {}
}
public typealias STClass = UInt8
public struct STClassTable {
    public init() {}
}
public typealias STEntryIndex = UInt8
public struct STEntryOne {
    public init() {}
}
public struct STEntryTwo {
    public init() {}
}
public struct STEntryZero {
    public init() {}
}
public struct STHeader {
    public init() {}
}
public typealias STXClass = UInt16
public typealias STXClassTable = SFNTLookupTable
public typealias STXEntryIndex = UInt16
public struct STXEntryOne {
    public init() {}
}
public struct STXEntryTwo {
    public init() {}
}
public struct STXEntryZero {
    public init() {}
}
public struct STXHeader {
    public init() {}
}
public typealias STXStateIndex = UInt16
public struct TrakTable {
    public init() {}
}
public struct TrakTableData {
    public init() {}
}
public struct TrakTableEntry {
    public init() {}
}
public struct sfntCMapExtendedSubHeader {
    public init() {}
}
public struct sfntCMapHeader {
    public init() {}
}
public struct sfntCMapSubHeader {
    public init() {}
}
public struct sfntDescriptorHeader {
    public init() {}
}
public struct sfntDirectory {
    public init() {}
}
public struct sfntDirectoryEntry {
    public init() {}
}
public struct sfntFeatureHeader {
    public init() {}
}
public struct sfntFeatureName {
    public init() {}
}
public struct sfntFontDescriptor {
    public init() {}
}
public struct sfntFontFeatureSetting {
    public init() {}
}
public struct sfntFontRunFeature {
    public init() {}
}
public struct sfntInstance {
    public init() {}
}
public struct sfntNameHeader {
    public init() {}
}
public struct sfntNameRecord {
    public init() {}
}
public struct sfntVariationAxis {
    public init() {}
}
public struct sfntVariationHeader {
    public init() {}
}
public var sizeof_sfntCMapEncoding: Int { fatalError() }
public var sizeof_sfntCMapExtendedSubHeader: Int { fatalError() }
public var sizeof_sfntCMapHeader: Int { fatalError() }
public var sizeof_sfntCMapSubHeader: Int { fatalError() }
public var sizeof_sfntDescriptorHeader: Int { fatalError() }
public var sizeof_sfntDirectory: Int { fatalError() }
public var sizeof_sfntInstance: Int { fatalError() }
public var sizeof_sfntNameHeader: Int { fatalError() }
public var sizeof_sfntNameRecord: Int { fatalError() }
public var sizeof_sfntVariationAxis: Int { fatalError() }
public var sizeof_sfntVariationHeader: Int { fatalError() }
public var variationFontTableTag: Int { fatalError() }
public extension ALMXGlyphEntry {
    var GlyphIndexOffset: Int16 { get { fatalError() } set { fatalError() } }
}
public extension ALMXGlyphEntry {
    var HorizontalAdvance: Int16 { fatalError() }
}
public extension ALMXGlyphEntry {
    var VerticalAdvance: Int16 { fatalError() }
}
public extension ALMXGlyphEntry {
    var XOffsetToHOrigin: Int16 { get { fatalError() } set { fatalError() } }
}
public extension ALMXGlyphEntry {
    var YOffsetToVOrigin: Int16 { get { fatalError() } set { fatalError() } }
}
public extension ALMXHeader {
    var FirstGlyph: UInt16 { fatalError() }
}
public extension ALMXHeader {
    var Flags: UInt16 { fatalError() }
}
public extension ALMXHeader {
    var LastGlyph: UInt16 { fatalError() }
}
public extension ALMXHeader {
    var NMasters: UInt16 { fatalError() }
}
public extension ALMXHeader {
    var lookup: SFNTLookupTable { fatalError() }
}
public extension AnchorPoint {
    var x: Int16 { fatalError() }
}
public extension AnchorPoint {
    var y: Int16 { fatalError() }
}
public extension AnchorPointTable {
    var nPoints: UInt32 { fatalError() }
}
public extension AnchorPointTable {
    var points: AnchorPoint { fatalError() }
}
public extension AnkrTable {
    var anchorPointTableOffset: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension AnkrTable {
    var flags: UInt16 { fatalError() }
}
public extension AnkrTable {
    var lookupTableOffset: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension AnkrTable {
    var version: UInt16 { fatalError() }
}
public extension BslnFormat1Part {
    var deltas: (Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16) { fatalError() }
}
public extension BslnFormat1Part {
    var mappingData: SFNTLookupTable { fatalError() }
}
public extension BslnFormat2Part {
    var ctlPoints: (Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16) { fatalError() }
}
public extension BslnFormat2Part {
    var stdGlyph: UInt16 { fatalError() }
}
public extension BslnFormat3Part {
    var ctlPoints: (Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16) { fatalError() }
}
public extension BslnFormat3Part {
    var mappingData: SFNTLookupTable { fatalError() }
}
public extension BslnFormat3Part {
    var stdGlyph: UInt16 { fatalError() }
}
public extension BslnFormatUnion {
    var fmt1Part: BslnFormat1Part { get { fatalError() } set { fatalError() } }
}
public extension BslnFormatUnion {
    var fmt2Part: BslnFormat2Part { get { fatalError() } set { fatalError() } }
}
public extension BslnFormatUnion {
    var fmt3Part: BslnFormat3Part { get { fatalError() } set { fatalError() } }
}
public extension BslnTable {
    var defaultBaseline: UInt16 { fatalError() }
}
public extension BslnTable {
    var format: BslnTableFormat { fatalError() }
}
public extension BslnTable {
    var parts: BslnFormatUnion { fatalError() }
}
public extension CTAdaptiveImageProviding {
    func image(forProposedSize proposedSize: CGSize, scaleFactor: CGFloat, imageOffset outImageOffset: UnsafeMutablePointer<CGPoint>, imageSize outImageSize: UnsafeMutablePointer<CGSize>) -> CGImage? { fatalError() }
}
public extension CTCharacterCollection {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CTCharacterCollection {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTCharacterCollection {
    var hashValue: Int { fatalError() }
}
public extension CTCharacterCollection {
    static var kCTAdobeCNS1CharacterCollection: CTCharacterCollection { fatalError() }
}
public extension CTCharacterCollection {
    static var kCTAdobeGB1CharacterCollection: CTCharacterCollection { fatalError() }
}
public extension CTCharacterCollection {
    static var kCTAdobeJapan1CharacterCollection: CTCharacterCollection { fatalError() }
}
public extension CTCharacterCollection {
    static var kCTAdobeJapan2CharacterCollection: CTCharacterCollection { fatalError() }
}
public extension CTCharacterCollection {
    static var kCTAdobeKorea1CharacterCollection: CTCharacterCollection { fatalError() }
}
public extension CTCharacterCollection {
    static var kCTIdentityMappingCharacterCollection: CTCharacterCollection { fatalError() }
}
public extension CTFont {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTFont {
    var hashValue: Int { fatalError() }
}
public extension CTFontCollection {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTFontCollection {
    var hashValue: Int { fatalError() }
}
public extension CTFontCollectionCopyOptions {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CTFontCollectionCopyOptions {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension CTFontCollectionCopyOptions {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension CTFontCollectionCopyOptions {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension CTFontCollectionCopyOptions {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension CTFontCollectionCopyOptions {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension CTFontCollectionCopyOptions {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension CTFontCollectionCopyOptions {
    var isEmpty: Bool { fatalError() }
}
public extension CTFontCollectionCopyOptions {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension CTFontCollectionCopyOptions {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CTFontCollectionCopyOptions {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension CTFontCollectionCopyOptions {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CTFontCollectionCopyOptions {
    static var standardSort: CTFontCollectionCopyOptions { fatalError() }
}
public extension CTFontCollectionCopyOptions {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension CTFontCollectionCopyOptions {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension CTFontCollectionCopyOptions {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension CTFontCollectionCopyOptions {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension CTFontCollectionCopyOptions {
    static var unique: CTFontCollectionCopyOptions { fatalError() }
}
public extension CTFontDescriptor {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTFontDescriptor {
    var hashValue: Int { fatalError() }
}
public extension CTFontManagerAutoActivationSetting {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CTFontManagerAutoActivationSetting {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTFontManagerAutoActivationSetting {
    var hashValue: Int { fatalError() }
}
public extension CTFontManagerError {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CTFontManagerError {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTFontManagerError {
    var hashValue: Int { fatalError() }
}
public extension CTFontManagerScope {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CTFontManagerScope {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTFontManagerScope {
    var hashValue: Int { fatalError() }
}
public extension CTFontManagerScope {
    static var user: CTFontManagerScope { fatalError() }
}
public extension CTFontOptions {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CTFontOptions {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension CTFontOptions {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension CTFontOptions {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension CTFontOptions {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension CTFontOptions {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension CTFontOptions {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension CTFontOptions {
    var isEmpty: Bool { fatalError() }
}
public extension CTFontOptions {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension CTFontOptions {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CTFontOptions {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension CTFontOptions {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CTFontOptions {
    static var preferSystemFont: CTFontOptions { fatalError() }
}
public extension CTFontOptions {
    static var preventAutoActivation: CTFontOptions { fatalError() }
}
public extension CTFontOptions {
    static var preventAutoDownload: CTFontOptions { fatalError() }
}
public extension CTFontOptions {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension CTFontOptions {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension CTFontOptions {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension CTFontOptions {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension CTFontOrientation {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CTFontOrientation {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTFontOrientation {
    var hashValue: Int { fatalError() }
}
public extension CTFontOrientation {
    static var kCTFontDefaultOrientation: CTFontOrientation { fatalError() }
}
public extension CTFontOrientation {
    static var kCTFontHorizontalOrientation: CTFontOrientation { fatalError() }
}
public extension CTFontOrientation {
    static var kCTFontVerticalOrientation: CTFontOrientation { fatalError() }
}
public extension CTFontStylisticClass {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CTFontStylisticClass {
    static var clarendonSerifsClass: CTFontStylisticClass { fatalError() }
}
public extension CTFontStylisticClass {
    static var classClarendonSerifs: CTFontStylisticClass { fatalError() }
}
public extension CTFontStylisticClass {
    static var classFreeformSerifs: CTFontStylisticClass { fatalError() }
}
public extension CTFontStylisticClass {
    static var classModernSerifs: CTFontStylisticClass { fatalError() }
}
public extension CTFontStylisticClass {
    static var classOldStyleSerifs: CTFontStylisticClass { fatalError() }
}
public extension CTFontStylisticClass {
    static var classOrnamentals: CTFontStylisticClass { fatalError() }
}
public extension CTFontStylisticClass {
    static var classSansSerif: CTFontStylisticClass { fatalError() }
}
public extension CTFontStylisticClass {
    static var classScripts: CTFontStylisticClass { fatalError() }
}
public extension CTFontStylisticClass {
    static var classSlabSerifs: CTFontStylisticClass { fatalError() }
}
public extension CTFontStylisticClass {
    static var classSymbolic: CTFontStylisticClass { fatalError() }
}
public extension CTFontStylisticClass {
    static var classTransitionalSerifs: CTFontStylisticClass { fatalError() }
}
public extension CTFontStylisticClass {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension CTFontStylisticClass {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension CTFontStylisticClass {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension CTFontStylisticClass {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension CTFontStylisticClass {
    static var freeformSerifsClass: CTFontStylisticClass { fatalError() }
}
public extension CTFontStylisticClass {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension CTFontStylisticClass {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension CTFontStylisticClass {
    var isEmpty: Bool { fatalError() }
}
public extension CTFontStylisticClass {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension CTFontStylisticClass {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CTFontStylisticClass {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension CTFontStylisticClass {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CTFontStylisticClass {
    static var modernSerifsClass: CTFontStylisticClass { fatalError() }
}
public extension CTFontStylisticClass {
    static var oldStyleSerifsClass: CTFontStylisticClass { fatalError() }
}
public extension CTFontStylisticClass {
    static var ornamentalsClass: CTFontStylisticClass { fatalError() }
}
public extension CTFontStylisticClass {
    static var sansSerifClass: CTFontStylisticClass { fatalError() }
}
public extension CTFontStylisticClass {
    static var scriptsClass: CTFontStylisticClass { fatalError() }
}
public extension CTFontStylisticClass {
    static var slabSerifsClass: CTFontStylisticClass { fatalError() }
}
public extension CTFontStylisticClass {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension CTFontStylisticClass {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension CTFontStylisticClass {
    static var symbolicClass: CTFontStylisticClass { fatalError() }
}
public extension CTFontStylisticClass {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension CTFontStylisticClass {
    static var transitionalSerifsClass: CTFontStylisticClass { fatalError() }
}
public extension CTFontStylisticClass {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension CTFontSymbolicTraits {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CTFontSymbolicTraits {
    static var boldTrait: CTFontSymbolicTraits { return CTFontSymbolicTraits(rawValue: 1 << 0) }
}
public extension CTFontSymbolicTraits {
    static var classMaskTrait: CTFontSymbolicTraits { return CTFontSymbolicTraits(rawValue: 0xF0000000) }
}
public extension CTFontSymbolicTraits {
    static var colorGlyphsTrait: CTFontSymbolicTraits { return CTFontSymbolicTraits(rawValue: 1 << 13) }
}
public extension CTFontSymbolicTraits {
    static var compositeTrait: CTFontSymbolicTraits { return CTFontSymbolicTraits(rawValue: 1 << 7) }
}
public extension CTFontSymbolicTraits {
    static var condensedTrait: CTFontSymbolicTraits { return CTFontSymbolicTraits(rawValue: 1 << 6) }
}
public extension CTFontSymbolicTraits {
    func contains(_ member: Self) -> Bool { return (rawValue & member.rawValue) == member.rawValue }
}
public extension CTFontSymbolicTraits {
    static var expandedTrait: CTFontSymbolicTraits { return CTFontSymbolicTraits(rawValue: 1 << 5) }
}
public extension CTFontSymbolicTraits {
    mutating func formIntersection(_ other: Self) { self = CTFontSymbolicTraits(rawValue: rawValue & other.rawValue) }
}
public extension CTFontSymbolicTraits {
    mutating func formSymmetricDifference(_ other: Self) { self = CTFontSymbolicTraits(rawValue: rawValue ^ other.rawValue) }
}
public extension CTFontSymbolicTraits {
    mutating func formUnion(_ other: Self) { self = CTFontSymbolicTraits(rawValue: rawValue | other.rawValue) }
}
public extension CTFontSymbolicTraits {
    func intersection(_ other: Self) -> Self { return CTFontSymbolicTraits(rawValue: rawValue & other.rawValue) }
}
public extension CTFontSymbolicTraits {
    func isDisjoint(with other: Self) -> Bool { return (rawValue & other.rawValue) == 0 }
}
public extension CTFontSymbolicTraits {
    var isEmpty: Bool { return rawValue == 0 }
}
public extension CTFontSymbolicTraits {
    func isStrictSubset(of other: Self) -> Bool { return rawValue != other.rawValue && (rawValue & other.rawValue) == rawValue }
}
public extension CTFontSymbolicTraits {
    func isStrictSuperset(of other: Self) -> Bool { return rawValue != other.rawValue && (rawValue & other.rawValue) == other.rawValue }
}
public extension CTFontSymbolicTraits {
    func isSubset(of other: Self) -> Bool { return (rawValue & other.rawValue) == rawValue }
}
public extension CTFontSymbolicTraits {
    func isSuperset(of other: Self) -> Bool { return (rawValue & other.rawValue) == other.rawValue }
}
public extension CTFontSymbolicTraits {
    static var italicTrait: CTFontSymbolicTraits { return CTFontSymbolicTraits(rawValue: 1 << 1) }
}
public extension CTFontSymbolicTraits {
    static var monoSpaceTrait: CTFontSymbolicTraits { return CTFontSymbolicTraits(rawValue: 1 << 10) }
}
public extension CTFontSymbolicTraits {
    mutating func subtract(_ other: Self) { self = CTFontSymbolicTraits(rawValue: rawValue & ~other.rawValue) }
}
public extension CTFontSymbolicTraits {
    func subtracting(_ other: Self) -> Self { return CTFontSymbolicTraits(rawValue: rawValue & ~other.rawValue) }
}
public extension CTFontSymbolicTraits {
    func symmetricDifference(_ other: Self) -> Self { return CTFontSymbolicTraits(rawValue: rawValue ^ other.rawValue) }
}
public extension CTFontSymbolicTraits {
    static var traitBold: CTFontSymbolicTraits { return CTFontSymbolicTraits(rawValue: 1 << 0) }
}
public extension CTFontSymbolicTraits {
    static var traitClassMask: CTFontSymbolicTraits { return CTFontSymbolicTraits(rawValue: 0xF0000000) }
}
public extension CTFontSymbolicTraits {
    static var traitColorGlyphs: CTFontSymbolicTraits { return CTFontSymbolicTraits(rawValue: 1 << 13) }
}
public extension CTFontSymbolicTraits {
    static var traitComposite: CTFontSymbolicTraits { return CTFontSymbolicTraits(rawValue: 1 << 7) }
}
public extension CTFontSymbolicTraits {
    static var traitCondensed: CTFontSymbolicTraits { return CTFontSymbolicTraits(rawValue: 1 << 6) }
}
public extension CTFontSymbolicTraits {
    static var traitExpanded: CTFontSymbolicTraits { return CTFontSymbolicTraits(rawValue: 1 << 5) }
}
public extension CTFontSymbolicTraits {
    static var traitItalic: CTFontSymbolicTraits { return CTFontSymbolicTraits(rawValue: 1 << 1) }
}
public extension CTFontSymbolicTraits {
    static var traitMonoSpace: CTFontSymbolicTraits { return CTFontSymbolicTraits(rawValue: 1 << 10) }
}
public extension CTFontSymbolicTraits {
    static var traitUIOptimized: CTFontSymbolicTraits { return CTFontSymbolicTraits(rawValue: 1 << 12) }
}
public extension CTFontSymbolicTraits {
    static var traitVertical: CTFontSymbolicTraits { return CTFontSymbolicTraits(rawValue: 1 << 12) }
}
public extension CTFontSymbolicTraits {
    static var uiOptimizedTrait: CTFontSymbolicTraits { return CTFontSymbolicTraits(rawValue: 1 << 12) }
}
public extension CTFontSymbolicTraits {
    func union(_ other: Self) -> Self { return CTFontSymbolicTraits(rawValue: rawValue | other.rawValue) }
}
public extension CTFontSymbolicTraits {
    static var verticalTrait: CTFontSymbolicTraits { return CTFontSymbolicTraits(rawValue: 1 << 12) }
}
public extension CTFontTableOptions {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CTFontTableOptions {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension CTFontTableOptions {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension CTFontTableOptions {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension CTFontTableOptions {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension CTFontTableOptions {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension CTFontTableOptions {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension CTFontTableOptions {
    var isEmpty: Bool { fatalError() }
}
public extension CTFontTableOptions {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension CTFontTableOptions {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CTFontTableOptions {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension CTFontTableOptions {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CTFontTableOptions {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension CTFontTableOptions {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension CTFontTableOptions {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension CTFontTableOptions {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension CTFontUIFontType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CTFontUIFontType {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTFontUIFontType {
    var hashValue: Int { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontAlertHeaderFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontApplicationFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontControlContentFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontEmphasizedSystemDetailFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontEmphasizedSystemFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontLabelFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontMenuItemCmdKeyFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontMenuItemFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontMenuItemMarkFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontMenuTitleFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontMessageFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontMiniEmphasizedSystemFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontMiniSystemFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontNoFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontPaletteFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontPushButtonFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontSmallEmphasizedSystemFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontSmallSystemFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontSmallToolbarFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontSystemDetailFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontSystemFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontToolTipFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontToolbarFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontUserFixedPitchFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontUserFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontUtilityWindowTitleFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontViewsFontType: CTFontUIFontType { fatalError() }
}
public extension CTFontUIFontType {
    static var kCTFontWindowTitleFontType: CTFontUIFontType { fatalError() }
}
public extension CTFrame {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTFrame {
    var hashValue: Int { fatalError() }
}
public extension CTFramePathFillRule {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CTFramePathFillRule {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTFramePathFillRule {
    var hashValue: Int { fatalError() }
}
public extension CTFrameProgression {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CTFrameProgression {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTFrameProgression {
    var hashValue: Int { fatalError() }
}
public extension CTFramesetter {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTFramesetter {
    var hashValue: Int { fatalError() }
}
public extension CTGlyphInfo {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTGlyphInfo {
    var hashValue: Int { fatalError() }
}
public extension CTLine {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTLine {
    var hashValue: Int { fatalError() }
}
public extension CTLineBoundsOptions {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CTLineBoundsOptions {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension CTLineBoundsOptions {
    static var excludeTypographicLeading: CTLineBoundsOptions { fatalError() }
}
public extension CTLineBoundsOptions {
    static var excludeTypographicShifts: CTLineBoundsOptions { fatalError() }
}
public extension CTLineBoundsOptions {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension CTLineBoundsOptions {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension CTLineBoundsOptions {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension CTLineBoundsOptions {
    static var includeLanguageExtents: CTLineBoundsOptions { fatalError() }
}
public extension CTLineBoundsOptions {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension CTLineBoundsOptions {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension CTLineBoundsOptions {
    var isEmpty: Bool { fatalError() }
}
public extension CTLineBoundsOptions {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension CTLineBoundsOptions {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CTLineBoundsOptions {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension CTLineBoundsOptions {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CTLineBoundsOptions {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension CTLineBoundsOptions {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension CTLineBoundsOptions {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension CTLineBoundsOptions {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension CTLineBoundsOptions {
    static var useGlyphPathBounds: CTLineBoundsOptions { fatalError() }
}
public extension CTLineBoundsOptions {
    static var useHangingPunctuation: CTLineBoundsOptions { fatalError() }
}
public extension CTLineBoundsOptions {
    static var useOpticalBounds: CTLineBoundsOptions { fatalError() }
}
public extension CTLineBreakMode {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CTLineBreakMode {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTLineBreakMode {
    var hashValue: Int { fatalError() }
}
public extension CTLineTruncationType {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CTLineTruncationType {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTLineTruncationType {
    var hashValue: Int { fatalError() }
}
public extension CTParagraphStyle {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTParagraphStyle {
    var hashValue: Int { fatalError() }
}
public extension CTParagraphStyleSetting {
    var valueSize: Int { fatalError() }
}
public extension CTParagraphStyleSpecifier {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CTParagraphStyleSpecifier {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTParagraphStyleSpecifier {
    var hashValue: Int { fatalError() }
}
public extension CTRubyAlignment {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CTRubyAlignment {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTRubyAlignment {
    var hashValue: Int { fatalError() }
}
public extension CTRubyAnnotation {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTRubyAnnotation {
    var hashValue: Int { fatalError() }
}
public extension CTRubyOverhang {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CTRubyOverhang {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTRubyOverhang {
    var hashValue: Int { fatalError() }
}
public extension CTRubyPosition {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CTRubyPosition {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTRubyPosition {
    var hashValue: Int { fatalError() }
}
public extension CTRun {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTRun {
    var hashValue: Int { fatalError() }
}
public extension CTRunDelegate {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTRunDelegate {
    var hashValue: Int { fatalError() }
}
public extension CTTextAlignment {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CTTextAlignment {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTTextAlignment {
    var hashValue: Int { fatalError() }
}
public extension CTTextAlignment {
    static var kCTCenterTextAlignment: CTTextAlignment { fatalError() }
}
public extension CTTextAlignment {
    static var kCTJustifiedTextAlignment: CTTextAlignment { fatalError() }
}
public extension CTTextAlignment {
    static var kCTLeftTextAlignment: CTTextAlignment { fatalError() }
}
public extension CTTextAlignment {
    static var kCTNaturalTextAlignment: CTTextAlignment { fatalError() }
}
public extension CTTextAlignment {
    static var kCTRightTextAlignment: CTTextAlignment { fatalError() }
}
public extension CTTextTab {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTTextTab {
    var hashValue: Int { fatalError() }
}
public extension CTTypesetter {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTTypesetter {
    var hashValue: Int { fatalError() }
}
public extension CTUnderlineStyle {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CTUnderlineStyle {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension CTUnderlineStyle {
    static var double: CTUnderlineStyle { fatalError() }
}
public extension CTUnderlineStyle {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension CTUnderlineStyle {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension CTUnderlineStyle {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension CTUnderlineStyle {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension CTUnderlineStyle {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension CTUnderlineStyle {
    var isEmpty: Bool { fatalError() }
}
public extension CTUnderlineStyle {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension CTUnderlineStyle {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CTUnderlineStyle {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension CTUnderlineStyle {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CTUnderlineStyle {
    static var single: CTUnderlineStyle { fatalError() }
}
public extension CTUnderlineStyle {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension CTUnderlineStyle {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension CTUnderlineStyle {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension CTUnderlineStyle {
    static var thick: CTUnderlineStyle { fatalError() }
}
public extension CTUnderlineStyle {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension CTUnderlineStyleModifiers {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CTUnderlineStyleModifiers {
    func contains(_ member: Self) -> Bool { fatalError() }
}
public extension CTUnderlineStyleModifiers {
    mutating func formIntersection(_ other: Self) { fatalError() }
}
public extension CTUnderlineStyleModifiers {
    mutating func formSymmetricDifference(_ other: Self) { fatalError() }
}
public extension CTUnderlineStyleModifiers {
    mutating func formUnion(_ other: Self) { fatalError() }
}
public extension CTUnderlineStyleModifiers {
    func intersection(_ other: Self) -> Self { fatalError() }
}
public extension CTUnderlineStyleModifiers {
    func isDisjoint(with other: Self) -> Bool { fatalError() }
}
public extension CTUnderlineStyleModifiers {
    var isEmpty: Bool { fatalError() }
}
public extension CTUnderlineStyleModifiers {
    func isStrictSubset(of other: Self) -> Bool { fatalError() }
}
public extension CTUnderlineStyleModifiers {
    func isStrictSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CTUnderlineStyleModifiers {
    func isSubset(of other: Self) -> Bool { fatalError() }
}
public extension CTUnderlineStyleModifiers {
    func isSuperset(of other: Self) -> Bool { fatalError() }
}
public extension CTUnderlineStyleModifiers {
    static var patternDash: CTUnderlineStyleModifiers { fatalError() }
}
public extension CTUnderlineStyleModifiers {
    static var patternDashDot: CTUnderlineStyleModifiers { fatalError() }
}
public extension CTUnderlineStyleModifiers {
    static var patternDashDotDot: CTUnderlineStyleModifiers { fatalError() }
}
public extension CTUnderlineStyleModifiers {
    static var patternDot: CTUnderlineStyleModifiers { fatalError() }
}
public extension CTUnderlineStyleModifiers {
    static var patternSolid: CTUnderlineStyleModifiers { fatalError() }
}
public extension CTUnderlineStyleModifiers {
    mutating func subtract(_ other: Self) { fatalError() }
}
public extension CTUnderlineStyleModifiers {
    func subtracting(_ other: Self) -> Self { fatalError() }
}
public extension CTUnderlineStyleModifiers {
    func symmetricDifference(_ other: Self) -> Self { fatalError() }
}
public extension CTUnderlineStyleModifiers {
    func union(_ other: Self) -> Self { fatalError() }
}
public extension CTWritingDirection {
    static func != (lhs: Self, rhs: Self) -> Bool { fatalError() }
}
public extension CTWritingDirection {
    func hash(into hasher: inout Hasher) { fatalError() }
}
public extension CTWritingDirection {
    var hashValue: Int { fatalError() }
}
public extension FontVariation {
    var name: FourCharCode { fatalError() }
}
public extension JustDirectionTable {
    var justClass: UInt16 { fatalError() }
}
public extension JustDirectionTable {
    var lookup: SFNTLookupTable { fatalError() }
}
public extension JustDirectionTable {
    var postcomp: UInt16 { fatalError() }
}
public extension JustDirectionTable {
    var widthDeltaClusters: UInt16 { fatalError() }
}
public extension JustPCAction {
    var actionCount: UInt32 { fatalError() }
}
public extension JustPCAction {
    var actions: JustPCActionSubrecord { fatalError() }
}
public extension JustPCActionSubrecord {
    var data: UInt32 { fatalError() }
}
public extension JustPCActionSubrecord {
    var length: UInt32 { fatalError() }
}
public extension JustPCActionSubrecord {
    var theClass: UInt16 { fatalError() }
}
public extension JustPCActionSubrecord {
    var theType: JustPCActionType { fatalError() }
}
public extension JustPCConditionalAddAction {
    var addGlyph: UInt16 { fatalError() }
}
public extension JustPCConditionalAddAction {
    var substGlyph: UInt16 { fatalError() }
}
public extension JustPCDecompositionAction {
    var count: UInt16 { fatalError() }
}
public extension JustPCDecompositionAction {
    var glyphs: UInt16 { fatalError() }
}
public extension JustPCDecompositionAction {
    var order: UInt16 { fatalError() }
}
public extension JustPCDuctilityAction {
    var ductilityAxis: UInt32 { fatalError() }
}
public extension JustPCGlyphRepeatAddAction {
    var flags: UInt16 { fatalError() }
}
public extension JustPCGlyphRepeatAddAction {
    var glyph: UInt16 { fatalError() }
}
public extension JustPostcompTable {
    var lookupTable: SFNTLookupTable { fatalError() }
}
public extension JustTable {
    var format: UInt16 { fatalError() }
}
public extension JustTable {
    var horizHeaderOffset: UInt16 { get { fatalError() } set { fatalError() } }
}
public extension JustTable {
    var vertHeaderOffset: UInt16 { get { fatalError() } set { fatalError() } }
}
public extension JustWidthDeltaEntry {
    var growFlags: JustificationFlags { fatalError() }
}
public extension JustWidthDeltaEntry {
    var justClass: UInt32 { fatalError() }
}
public extension JustWidthDeltaEntry {
    var shrinkFlags: JustificationFlags { fatalError() }
}
public extension JustWidthDeltaGroup {
    var count: UInt32 { fatalError() }
}
public extension JustWidthDeltaGroup {
    var entries: JustWidthDeltaEntry { fatalError() }
}
public extension KernFormatSpecificHeader {
    var indexArray: KernIndexArrayHeader { get { fatalError() } set { fatalError() } }
}
public extension KernFormatSpecificHeader {
    var orderedList: KernOrderedListHeader { get { fatalError() } set { fatalError() } }
}
public extension KernFormatSpecificHeader {
    var simpleArray: KernSimpleArrayHeader { get { fatalError() } set { fatalError() } }
}
public extension KernFormatSpecificHeader {
    var stateTable: KernStateHeader { get { fatalError() } set { fatalError() } }
}
public extension KernIndexArrayHeader {
    var flags: UInt8 { fatalError() }
}
public extension KernIndexArrayHeader {
    var glyphCount: UInt16 { fatalError() }
}
public extension KernIndexArrayHeader {
    var kernIndex: UInt8 { fatalError() }
}
public extension KernIndexArrayHeader {
    var kernValue: Int16 { fatalError() }
}
public extension KernIndexArrayHeader {
    var kernValueCount: UInt8 { fatalError() }
}
public extension KernIndexArrayHeader {
    var leftClass: UInt8 { fatalError() }
}
public extension KernIndexArrayHeader {
    var leftClassCount: UInt8 { fatalError() }
}
public extension KernIndexArrayHeader {
    var rightClass: UInt8 { fatalError() }
}
public extension KernIndexArrayHeader {
    var rightClassCount: UInt8 { fatalError() }
}
public extension KernKerningPair {
    var left: UInt16 { fatalError() }
}
public extension KernKerningPair {
    var right: UInt16 { fatalError() }
}
public extension KernOffsetTable {
    var firstGlyph: UInt16 { fatalError() }
}
public extension KernOffsetTable {
    var nGlyphs: UInt16 { fatalError() }
}
public extension KernOffsetTable {
    var offsetTable: KernArrayOffset { get { fatalError() } set { fatalError() } }
}
public extension KernOrderedListEntry {
    var pair: KernKerningPair { fatalError() }
}
public extension KernOrderedListEntry {
    var value: KernKerningValue { fatalError() }
}
public extension KernOrderedListHeader {
    var entrySelector: UInt16 { fatalError() }
}
public extension KernOrderedListHeader {
    var nPairs: UInt16 { fatalError() }
}
public extension KernOrderedListHeader {
    var rangeShift: UInt16 { fatalError() }
}
public extension KernOrderedListHeader {
    var searchRange: UInt16 { fatalError() }
}
public extension KernOrderedListHeader {
    var table: UInt16 { fatalError() }
}
public extension KernSimpleArrayHeader {
    var firstTable: UInt16 { fatalError() }
}
public extension KernSimpleArrayHeader {
    var leftOffsetTable: UInt16 { get { fatalError() } set { fatalError() } }
}
public extension KernSimpleArrayHeader {
    var rightOffsetTable: UInt16 { get { fatalError() } set { fatalError() } }
}
public extension KernSimpleArrayHeader {
    var rowWidth: UInt16 { fatalError() }
}
public extension KernSimpleArrayHeader {
    var theArray: KernArrayOffset { get { fatalError() } set { fatalError() } }
}
public extension KernStateEntry {
    var flags: UInt16 { fatalError() }
}
public extension KernStateEntry {
    var newState: UInt16 { fatalError() }
}
public extension KernStateHeader {
    var firstTable: UInt8 { fatalError() }
}
public extension KernStateHeader {
    var header: STHeader { fatalError() }
}
public extension KernStateHeader {
    var valueTable: UInt16 { fatalError() }
}
public extension KernSubtableHeader {
    var fsHeader: KernFormatSpecificHeader { fatalError() }
}
public extension KernSubtableHeader {
    var length: Int32 { fatalError() }
}
public extension KernSubtableHeader {
    var stInfo: KernSubtableInfo { fatalError() }
}
public extension KernSubtableHeader {
    var tupleIndex: Int16 { fatalError() }
}
public extension KernTableHeader {
    var firstSubtable: UInt16 { fatalError() }
}
public extension KernTableHeader {
    var nTables: Int32 { fatalError() }
}
public extension KernVersion0Header {
    var firstSubtable: UInt16 { fatalError() }
}
public extension KernVersion0Header {
    var nTables: UInt16 { fatalError() }
}
public extension KernVersion0Header {
    var version: UInt16 { fatalError() }
}
public extension KernVersion0SubtableHeader {
    var fsHeader: KernFormatSpecificHeader { fatalError() }
}
public extension KernVersion0SubtableHeader {
    var length: UInt16 { fatalError() }
}
public extension KernVersion0SubtableHeader {
    var stInfo: KernSubtableInfo { fatalError() }
}
public extension KernVersion0SubtableHeader {
    var version: UInt16 { fatalError() }
}
public extension KerxAnchorPointAction {
    var currAnchorPoint: UInt16 { fatalError() }
}
public extension KerxAnchorPointAction {
    var markAnchorPoint: UInt16 { fatalError() }
}
public extension KerxControlPointAction {
    var currControlPoint: UInt16 { fatalError() }
}
public extension KerxControlPointAction {
    var markControlPoint: UInt16 { fatalError() }
}
public extension KerxControlPointEntry {
    var actionIndex: UInt16 { fatalError() }
}
public extension KerxControlPointEntry {
    var flags: UInt16 { fatalError() }
}
public extension KerxControlPointEntry {
    var newState: UInt16 { fatalError() }
}
public extension KerxControlPointHeader {
    var firstTable: UInt8 { fatalError() }
}
public extension KerxControlPointHeader {
    var flags: UInt32 { fatalError() }
}
public extension KerxControlPointHeader {
    var header: STXHeader { fatalError() }
}
public extension KerxCoordinateAction {
    var currX: UInt16 { fatalError() }
}
public extension KerxCoordinateAction {
    var currY: UInt16 { fatalError() }
}
public extension KerxCoordinateAction {
    var markX: UInt16 { fatalError() }
}
public extension KerxCoordinateAction {
    var markY: UInt16 { fatalError() }
}
public extension KerxFormatSpecificHeader {
    var controlPoint: KerxControlPointHeader { get { fatalError() } set { fatalError() } }
}
public extension KerxFormatSpecificHeader {
    var indexArray: KerxIndexArrayHeader { get { fatalError() } set { fatalError() } }
}
public extension KerxFormatSpecificHeader {
    var orderedList: KerxOrderedListHeader { get { fatalError() } set { fatalError() } }
}
public extension KerxFormatSpecificHeader {
    var simpleArray: KerxSimpleArrayHeader { get { fatalError() } set { fatalError() } }
}
public extension KerxFormatSpecificHeader {
    var stateTable: KerxStateHeader { get { fatalError() } set { fatalError() } }
}
public extension KerxIndexArrayHeader {
    var columnCount: UInt16 { fatalError() }
}
public extension KerxIndexArrayHeader {
    var columnIndexTableOffset: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension KerxIndexArrayHeader {
    var flags: UInt32 { fatalError() }
}
public extension KerxIndexArrayHeader {
    var kerningArrayOffset: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension KerxIndexArrayHeader {
    var kerningVectorOffset: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension KerxIndexArrayHeader {
    var rowCount: UInt16 { fatalError() }
}
public extension KerxIndexArrayHeader {
    var rowIndexTableOffset: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension KerxKerningPair {
    var left: UInt16 { fatalError() }
}
public extension KerxKerningPair {
    var right: UInt16 { fatalError() }
}
public extension KerxOrderedListEntry {
    var pair: KerxKerningPair { fatalError() }
}
public extension KerxOrderedListEntry {
    var value: KernKerningValue { fatalError() }
}
public extension KerxOrderedListHeader {
    var entrySelector: UInt32 { fatalError() }
}
public extension KerxOrderedListHeader {
    var nPairs: UInt32 { fatalError() }
}
public extension KerxOrderedListHeader {
    var rangeShift: UInt32 { fatalError() }
}
public extension KerxOrderedListHeader {
    var searchRange: UInt32 { fatalError() }
}
public extension KerxOrderedListHeader {
    var table: UInt32 { fatalError() }
}
public extension KerxSimpleArrayHeader {
    var firstTable: UInt32 { fatalError() }
}
public extension KerxSimpleArrayHeader {
    var leftOffsetTable: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension KerxSimpleArrayHeader {
    var rightOffsetTable: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension KerxSimpleArrayHeader {
    var rowWidth: UInt32 { fatalError() }
}
public extension KerxSimpleArrayHeader {
    var theArray: KerxArrayOffset { get { fatalError() } set { fatalError() } }
}
public extension KerxStateEntry {
    var flags: UInt16 { fatalError() }
}
public extension KerxStateEntry {
    var newState: UInt16 { fatalError() }
}
public extension KerxStateEntry {
    var valueIndex: UInt16 { fatalError() }
}
public extension KerxStateHeader {
    var firstTable: UInt8 { fatalError() }
}
public extension KerxStateHeader {
    var header: STXHeader { fatalError() }
}
public extension KerxStateHeader {
    var valueTable: UInt32 { fatalError() }
}
public extension KerxSubtableHeader {
    var fsHeader: KerxFormatSpecificHeader { fatalError() }
}
public extension KerxSubtableHeader {
    var length: UInt32 { fatalError() }
}
public extension KerxSubtableHeader {
    var stInfo: KerxSubtableCoverage { fatalError() }
}
public extension KerxSubtableHeader {
    var tupleCount: UInt32 { fatalError() }
}
public extension KerxTableHeader {
    var firstSubtable: UInt32 { fatalError() }
}
public extension KerxTableHeader {
    var nTables: UInt32 { fatalError() }
}
public extension LcarCaretClassEntry {
    var count: UInt16 { fatalError() }
}
public extension LcarCaretClassEntry {
    var partials: UInt16 { fatalError() }
}
public extension LcarCaretTable {
    var format: UInt16 { fatalError() }
}
public extension LcarCaretTable {
    var lookup: SFNTLookupTable { fatalError() }
}
public extension LtagStringRange {
    var length: UInt16 { fatalError() }
}
public extension LtagStringRange {
    var offset: UInt16 { get { fatalError() } set { fatalError() } }
}
public extension LtagTable {
    var flags: UInt32 { fatalError() }
}
public extension LtagTable {
    var numTags: UInt32 { fatalError() }
}
public extension LtagTable {
    var tagRange: LtagStringRange { fatalError() }
}
public extension LtagTable {
    var version: UInt32 { fatalError() }
}
public extension MortChain {
    var defaultFlags: MortSubtableMaskFlags { fatalError() }
}
public extension MortChain {
    var featureEntries: MortFeatureEntry { fatalError() }
}
public extension MortChain {
    var length: UInt32 { fatalError() }
}
public extension MortChain {
    var nFeatures: UInt16 { fatalError() }
}
public extension MortChain {
    var nSubtables: UInt16 { fatalError() }
}
public extension MortContextualSubtable {
    var header: STHeader { fatalError() }
}
public extension MortContextualSubtable {
    var substitutionTableOffset: UInt16 { get { fatalError() } set { fatalError() } }
}
public extension MortFeatureEntry {
    var disableFlags: MortSubtableMaskFlags { fatalError() }
}
public extension MortFeatureEntry {
    var enableFlags: MortSubtableMaskFlags { fatalError() }
}
public extension MortFeatureEntry {
    var featureSelector: UInt16 { fatalError() }
}
public extension MortFeatureEntry {
    var featureType: UInt16 { fatalError() }
}
public extension MortInsertionSubtable {
    var header: STHeader { fatalError() }
}
public extension MortLigatureSubtable {
    var componentTableOffset: UInt16 { get { fatalError() } set { fatalError() } }
}
public extension MortLigatureSubtable {
    var header: STHeader { fatalError() }
}
public extension MortLigatureSubtable {
    var ligatureActionTableOffset: UInt16 { get { fatalError() } set { fatalError() } }
}
public extension MortLigatureSubtable {
    var ligatureTableOffset: UInt16 { get { fatalError() } set { fatalError() } }
}
public extension MortRearrangementSubtable {
    var header: STHeader { fatalError() }
}
public extension MortSpecificSubtable {
    var contextual: MortContextualSubtable { get { fatalError() } set { fatalError() } }
}
public extension MortSpecificSubtable {
    var insertion: MortInsertionSubtable { get { fatalError() } set { fatalError() } }
}
public extension MortSpecificSubtable {
    var ligature: MortLigatureSubtable { get { fatalError() } set { fatalError() } }
}
public extension MortSpecificSubtable {
    var rearrangement: MortRearrangementSubtable { get { fatalError() } set { fatalError() } }
}
public extension MortSpecificSubtable {
    var swash: MortSwashSubtable { get { fatalError() } set { fatalError() } }
}
public extension MortSubtable {
    var coverage: UInt16 { fatalError() }
}
public extension MortSubtable {
    var flags: MortSubtableMaskFlags { fatalError() }
}
public extension MortSubtable {
    var length: UInt16 { fatalError() }
}
public extension MortSubtable {
    var u: MortSpecificSubtable { fatalError() }
}
public extension MortSwashSubtable {
    var lookup: SFNTLookupTable { fatalError() }
}
public extension MortTable {
    var chains: MortChain { fatalError() }
}
public extension MortTable {
    var nChains: UInt32 { fatalError() }
}
public extension MorxChain {
    var defaultFlags: MortSubtableMaskFlags { fatalError() }
}
public extension MorxChain {
    var featureEntries: MortFeatureEntry { fatalError() }
}
public extension MorxChain {
    var length: UInt32 { fatalError() }
}
public extension MorxChain {
    var nFeatures: UInt32 { fatalError() }
}
public extension MorxChain {
    var nSubtables: UInt32 { fatalError() }
}
public extension MorxContextualSubtable {
    var header: STXHeader { fatalError() }
}
public extension MorxContextualSubtable {
    var substitutionTableOffset: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension MorxInsertionSubtable {
    var header: STXHeader { fatalError() }
}
public extension MorxInsertionSubtable {
    var insertionGlyphTableOffset: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension MorxLigatureSubtable {
    var componentTableOffset: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension MorxLigatureSubtable {
    var header: STXHeader { fatalError() }
}
public extension MorxLigatureSubtable {
    var ligatureActionTableOffset: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension MorxLigatureSubtable {
    var ligatureTableOffset: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension MorxRearrangementSubtable {
    var header: STXHeader { fatalError() }
}
public extension MorxSpecificSubtable {
    var contextual: MorxContextualSubtable { get { fatalError() } set { fatalError() } }
}
public extension MorxSpecificSubtable {
    var insertion: MorxInsertionSubtable { get { fatalError() } set { fatalError() } }
}
public extension MorxSpecificSubtable {
    var ligature: MorxLigatureSubtable { get { fatalError() } set { fatalError() } }
}
public extension MorxSpecificSubtable {
    var rearrangement: MorxRearrangementSubtable { get { fatalError() } set { fatalError() } }
}
public extension MorxSpecificSubtable {
    var swash: MortSwashSubtable { get { fatalError() } set { fatalError() } }
}
public extension MorxSubtable {
    var coverage: UInt32 { fatalError() }
}
public extension MorxSubtable {
    var flags: MortSubtableMaskFlags { fatalError() }
}
public extension MorxSubtable {
    var length: UInt32 { fatalError() }
}
public extension MorxSubtable {
    var u: MorxSpecificSubtable { fatalError() }
}
public extension MorxTable {
    var chains: MorxChain { fatalError() }
}
public extension MorxTable {
    var nChains: UInt32 { fatalError() }
}
public extension OpbdSideValues {
    var bottomSideShift: Int16 { fatalError() }
}
public extension OpbdSideValues {
    var leftSideShift: Int16 { fatalError() }
}
public extension OpbdSideValues {
    var rightSideShift: Int16 { fatalError() }
}
public extension OpbdSideValues {
    var topSideShift: Int16 { fatalError() }
}
public extension OpbdTable {
    var format: OpbdTableFormat { fatalError() }
}
public extension OpbdTable {
    var lookupTable: SFNTLookupTable { fatalError() }
}
public extension PropLookupSegment {
    var firstGlyph: UInt16 { fatalError() }
}
public extension PropLookupSegment {
    var lastGlyph: UInt16 { fatalError() }
}
public extension PropLookupSegment {
    var value: UInt16 { fatalError() }
}
public extension PropLookupSingle {
    var glyph: UInt16 { fatalError() }
}
public extension PropLookupSingle {
    var props: PropCharProperties { fatalError() }
}
public extension PropTable {
    var defaultProps: PropCharProperties { fatalError() }
}
public extension PropTable {
    var format: UInt16 { fatalError() }
}
public extension PropTable {
    var lookup: SFNTLookupTable { fatalError() }
}
public extension ROTAGlyphEntry {
    var GlyphIndexOffset: Int16 { get { fatalError() } set { fatalError() } }
}
public extension ROTAGlyphEntry {
    var HBaselineOffset: Int16 { get { fatalError() } set { fatalError() } }
}
public extension ROTAGlyphEntry {
    var VBaselineOffset: Int16 { get { fatalError() } set { fatalError() } }
}
public extension ROTAHeader {
    var FirstGlyph: UInt16 { fatalError() }
}
public extension ROTAHeader {
    var Flags: UInt16 { fatalError() }
}
public extension ROTAHeader {
    var LastGlyph: UInt16 { fatalError() }
}
public extension ROTAHeader {
    var NMasters: UInt16 { fatalError() }
}
public extension ROTAHeader {
    var lookup: SFNTLookupTable { fatalError() }
}
public extension SFNTLookupArrayHeader {
    var lookupValues: SFNTLookupValue { fatalError() }
}
public extension SFNTLookupBinarySearchHeader {
    var entrySelector: UInt16 { fatalError() }
}
public extension SFNTLookupBinarySearchHeader {
    var nUnits: UInt16 { fatalError() }
}
public extension SFNTLookupBinarySearchHeader {
    var rangeShift: UInt16 { fatalError() }
}
public extension SFNTLookupBinarySearchHeader {
    var searchRange: UInt16 { fatalError() }
}
public extension SFNTLookupBinarySearchHeader {
    var unitSize: UInt16 { fatalError() }
}
public extension SFNTLookupFormatSpecificHeader {
    var segment: SFNTLookupSegmentHeader { get { fatalError() } set { fatalError() } }
}
public extension SFNTLookupFormatSpecificHeader {
    var single: SFNTLookupSingleHeader { get { fatalError() } set { fatalError() } }
}
public extension SFNTLookupFormatSpecificHeader {
    var theArray: SFNTLookupArrayHeader { get { fatalError() } set { fatalError() } }
}
public extension SFNTLookupFormatSpecificHeader {
    var trimmedArray: SFNTLookupTrimmedArrayHeader { get { fatalError() } set { fatalError() } }
}
public extension SFNTLookupFormatSpecificHeader {
    var vector: SFNTLookupVectorHeader { get { fatalError() } set { fatalError() } }
}
public extension SFNTLookupSegment {
    var firstGlyph: UInt16 { fatalError() }
}
public extension SFNTLookupSegment {
    var lastGlyph: UInt16 { fatalError() }
}
public extension SFNTLookupSegment {
    var value: UInt16 { fatalError() }
}
public extension SFNTLookupSegmentHeader {
    var binSearch: SFNTLookupBinarySearchHeader { fatalError() }
}
public extension SFNTLookupSegmentHeader {
    var segments: SFNTLookupSegment { fatalError() }
}
public extension SFNTLookupSingle {
    var glyph: UInt16 { fatalError() }
}
public extension SFNTLookupSingle {
    var value: UInt16 { fatalError() }
}
public extension SFNTLookupSingleHeader {
    var binSearch: SFNTLookupBinarySearchHeader { fatalError() }
}
public extension SFNTLookupSingleHeader {
    var entries: SFNTLookupSingle { fatalError() }
}
public extension SFNTLookupTable {
    var format: SFNTLookupTableFormat { fatalError() }
}
public extension SFNTLookupTable {
    var fsHeader: SFNTLookupFormatSpecificHeader { fatalError() }
}
public extension SFNTLookupTrimmedArrayHeader {
    var count: UInt16 { fatalError() }
}
public extension SFNTLookupTrimmedArrayHeader {
    var firstGlyph: UInt16 { fatalError() }
}
public extension SFNTLookupTrimmedArrayHeader {
    var valueArray: SFNTLookupValue { fatalError() }
}
public extension SFNTLookupVectorHeader {
    var count: UInt16 { fatalError() }
}
public extension SFNTLookupVectorHeader {
    var firstGlyph: UInt16 { fatalError() }
}
public extension SFNTLookupVectorHeader {
    var valueSize: UInt16 { fatalError() }
}
public extension SFNTLookupVectorHeader {
    var values: UInt8 { fatalError() }
}
public extension STClassTable {
    var classes: STClass { fatalError() }
}
public extension STClassTable {
    var firstGlyph: UInt16 { fatalError() }
}
public extension STClassTable {
    var nGlyphs: UInt16 { fatalError() }
}
public extension STEntryOne {
    var flags: UInt16 { fatalError() }
}
public extension STEntryOne {
    var newState: UInt16 { fatalError() }
}
public extension STEntryOne {
    var offset1: UInt16 { get { fatalError() } set { fatalError() } }
}
public extension STEntryTwo {
    var flags: UInt16 { fatalError() }
}
public extension STEntryTwo {
    var newState: UInt16 { fatalError() }
}
public extension STEntryTwo {
    var offset1: UInt16 { get { fatalError() } set { fatalError() } }
}
public extension STEntryTwo {
    var offset2: UInt16 { get { fatalError() } set { fatalError() } }
}
public extension STEntryZero {
    var flags: UInt16 { fatalError() }
}
public extension STEntryZero {
    var newState: UInt16 { fatalError() }
}
public extension STHeader {
    var classTableOffset: UInt16 { get { fatalError() } set { fatalError() } }
}
public extension STHeader {
    var entryTableOffset: UInt16 { get { fatalError() } set { fatalError() } }
}
public extension STHeader {
    var filler: UInt8 { fatalError() }
}
public extension STHeader {
    var nClasses: STClass { fatalError() }
}
public extension STHeader {
    var stateArrayOffset: UInt16 { get { fatalError() } set { fatalError() } }
}
public extension STXEntryOne {
    var flags: UInt16 { fatalError() }
}
public extension STXEntryOne {
    var index1: UInt16 { fatalError() }
}
public extension STXEntryOne {
    var newState: STXStateIndex { fatalError() }
}
public extension STXEntryTwo {
    var flags: UInt16 { fatalError() }
}
public extension STXEntryTwo {
    var index1: UInt16 { fatalError() }
}
public extension STXEntryTwo {
    var index2: UInt16 { fatalError() }
}
public extension STXEntryTwo {
    var newState: STXStateIndex { fatalError() }
}
public extension STXEntryZero {
    var flags: UInt16 { fatalError() }
}
public extension STXEntryZero {
    var newState: STXStateIndex { fatalError() }
}
public extension STXHeader {
    var classTableOffset: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension STXHeader {
    var entryTableOffset: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension STXHeader {
    var nClasses: UInt32 { fatalError() }
}
public extension STXHeader {
    var stateArrayOffset: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension TrakTable {
    var format: UInt16 { fatalError() }
}
public extension TrakTable {
    var horizOffset: UInt16 { get { fatalError() } set { fatalError() } }
}
public extension TrakTable {
    var vertOffset: UInt16 { get { fatalError() } set { fatalError() } }
}
public extension TrakTableData {
    var nSizes: UInt16 { fatalError() }
}
public extension TrakTableData {
    var nTracks: UInt16 { fatalError() }
}
public extension TrakTableData {
    var sizeTableOffset: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension TrakTableData {
    var trakTable: TrakTableEntry { fatalError() }
}
public extension TrakTableEntry {
    var nameTableIndex: UInt16 { fatalError() }
}
public extension TrakTableEntry {
    var sizesOffset: UInt16 { get { fatalError() } set { fatalError() } }
}
public extension sfntCMapExtendedSubHeader {
    var format: UInt16 { fatalError() }
}
public extension sfntCMapExtendedSubHeader {
    var language: UInt32 { fatalError() }
}
public extension sfntCMapExtendedSubHeader {
    var length: UInt32 { fatalError() }
}
public extension sfntCMapExtendedSubHeader {
    var reserved: UInt16 { fatalError() }
}
public extension sfntCMapHeader {
    var numTables: UInt16 { fatalError() }
}
public extension sfntCMapHeader {
    var version: UInt16 { fatalError() }
}
public extension sfntCMapSubHeader {
    var format: UInt16 { fatalError() }
}
public extension sfntCMapSubHeader {
    var languageID: UInt16 { fatalError() }
}
public extension sfntCMapSubHeader {
    var length: UInt16 { fatalError() }
}
public extension sfntDescriptorHeader {
    var descriptor: sfntFontDescriptor { fatalError() }
}
public extension sfntDescriptorHeader {
    var descriptorCount: Int32 { fatalError() }
}
public extension sfntDirectory {
    var entrySelector: UInt16 { fatalError() }
}
public extension sfntDirectory {
    var format: FourCharCode { fatalError() }
}
public extension sfntDirectory {
    var numOffsets: UInt16 { get { fatalError() } set { fatalError() } }
}
public extension sfntDirectory {
    var rangeShift: UInt16 { fatalError() }
}
public extension sfntDirectory {
    var searchRange: UInt16 { fatalError() }
}
public extension sfntDirectory {
    var table: sfntDirectoryEntry { fatalError() }
}
public extension sfntDirectoryEntry {
    var checkSum: UInt32 { fatalError() }
}
public extension sfntDirectoryEntry {
    var length: UInt32 { fatalError() }
}
public extension sfntDirectoryEntry {
    var offset: UInt32 { get { fatalError() } set { fatalError() } }
}
public extension sfntDirectoryEntry {
    var tableTag: FourCharCode { fatalError() }
}
public extension sfntFeatureHeader {
    var featureNameCount: UInt16 { fatalError() }
}
public extension sfntFeatureHeader {
    var featureSetCount: UInt16 { fatalError() }
}
public extension sfntFeatureHeader {
    var names: sfntFeatureName { fatalError() }
}
public extension sfntFeatureHeader {
    var reserved: Int32 { fatalError() }
}
public extension sfntFeatureHeader {
    var runs: sfntFontRunFeature { fatalError() }
}
public extension sfntFeatureHeader {
    var settings: sfntFontFeatureSetting { get { fatalError() } set { fatalError() } }
}
public extension sfntFeatureHeader {
    var version: Int32 { fatalError() }
}
public extension sfntFeatureName {
    var featureFlags: UInt16 { fatalError() }
}
public extension sfntFeatureName {
    var featureType: UInt16 { fatalError() }
}
public extension sfntFeatureName {
    var nameID: Int16 { fatalError() }
}
public extension sfntFeatureName {
    var offsetToSettings: Int32 { get { fatalError() } set { fatalError() } }
}
public extension sfntFeatureName {
    var settingCount: UInt16 { get { fatalError() } set { fatalError() } }
}
public extension sfntFontDescriptor {
    var name: FourCharCode { fatalError() }
}
public extension sfntFontFeatureSetting {
    var nameID: Int16 { fatalError() }
}
public extension sfntFontFeatureSetting {
    var setting: UInt16 { get { fatalError() } set { fatalError() } }
}
public extension sfntFontRunFeature {
    var featureType: UInt16 { fatalError() }
}
public extension sfntFontRunFeature {
    var setting: UInt16 { get { fatalError() } set { fatalError() } }
}
public extension sfntInstance {
    var flags: Int16 { fatalError() }
}
public extension sfntInstance {
    var nameID: Int16 { fatalError() }
}
public extension sfntNameHeader {
    var count: UInt16 { fatalError() }
}
public extension sfntNameHeader {
    var format: UInt16 { fatalError() }
}
public extension sfntNameHeader {
    var rec: sfntNameRecord { fatalError() }
}
public extension sfntNameHeader {
    var stringOffset: UInt16 { get { fatalError() } set { fatalError() } }
}
public extension sfntNameRecord {
    var languageID: UInt16 { fatalError() }
}
public extension sfntNameRecord {
    var length: UInt16 { fatalError() }
}
public extension sfntNameRecord {
    var nameID: UInt16 { fatalError() }
}
public extension sfntNameRecord {
    var offset: UInt16 { get { fatalError() } set { fatalError() } }
}
public extension sfntNameRecord {
    var platformID: UInt16 { fatalError() }
}
public extension sfntNameRecord {
    var scriptID: UInt16 { fatalError() }
}
public extension sfntVariationAxis {
    var axisTag: FourCharCode { fatalError() }
}
public extension sfntVariationAxis {
    var flags: Int16 { fatalError() }
}
public extension sfntVariationAxis {
    var nameID: Int16 { fatalError() }
}
public extension sfntVariationHeader {
    var axis: sfntVariationAxis { fatalError() }
}
public extension sfntVariationHeader {
    var axisCount: UInt16 { fatalError() }
}
public extension sfntVariationHeader {
    var axisSize: UInt16 { fatalError() }
}
public extension sfntVariationHeader {
    var countSizePairs: UInt16 { fatalError() }
}
public extension sfntVariationHeader {
    var instance: sfntInstance { fatalError() }
}
public extension sfntVariationHeader {
    var instanceCount: UInt16 { fatalError() }
}
public extension sfntVariationHeader {
    var instanceSize: UInt16 { fatalError() }
}
public extension sfntVariationHeader {
    var offsetToData: UInt16 { get { fatalError() } set { fatalError() } }
}
