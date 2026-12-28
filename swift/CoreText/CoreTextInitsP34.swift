// P27.26: CoreText remaining initializers.

import Foundation
import CoreGraphics

public extension ALMXGlyphEntry {
    public init(GlyphIndexOffset: Int16, HorizontalAdvance: Int16, XOffsetToHOrigin: Int16, VerticalAdvance: Int16, YOffsetToVOrigin: Int16) { fatalError() }
}
public extension ALMXHeader {
    public init(Version: Fixed, Flags: UInt16, NMasters: UInt16, FirstGlyph: UInt16, LastGlyph: UInt16, lookup: SFNTLookupTable) { fatalError() }
}
public extension AnchorPoint {
    public init(x: Int16, y: Int16) { fatalError() }
}
public extension AnchorPointTable {
    public init(nPoints: UInt32, points: AnchorPoint) { fatalError() }
}
public extension AnkrTable {
    public init(version: UInt16, flags: UInt16, lookupTableOffset: UInt32, anchorPointTableOffset: UInt32) { fatalError() }
}
public extension BslnFormat0Part {
    public init(deltas: (Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16)) { fatalError() }
}
public extension BslnFormat1Part {
    public init(deltas: (Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16), mappingData: SFNTLookupTable) { fatalError() }
}
public extension BslnFormat2Part {
    public init(stdGlyph: UInt16, ctlPoints: (Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16)) { fatalError() }
}
public extension BslnFormat3Part {
    public init(stdGlyph: UInt16, ctlPoints: (Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16, Int16), mappingData: SFNTLookupTable) { fatalError() }
}
public extension BslnFormatUnion {
    public init(fmt0Part: BslnFormat0Part) { fatalError() }
}
public extension BslnFormatUnion {
    public init(fmt1Part: BslnFormat1Part) { fatalError() }
}
public extension BslnFormatUnion {
    public init(fmt2Part: BslnFormat2Part) { fatalError() }
}
public extension BslnFormatUnion {
    public init(fmt3Part: BslnFormat3Part) { fatalError() }
}
public extension BslnTable {
    public init(version: Fixed, format: BslnTableFormat, defaultBaseline: UInt16, parts: BslnFormatUnion) { fatalError() }
}
public extension CTFont {
    public convenience init(_ uiType: CTFontUIFontType, size: CGFloat) { fatalError() }
}
public extension CTFont {
    public convenience init(_ uiType: CTFontUIFontType, size: CGFloat, language: CFString?) { fatalError() }
}
public extension CTFont {
    public convenience init(_ descriptor: CTFontDescriptor, transform matrix: CGAffineTransform) { fatalError() }
}
public extension CTFont {
    public convenience init(font currentFont: CTFont, string: CFString, range: CFRange) { fatalError() }
}
public extension CTFont {
    public convenience init(font currentFont: CTFont, string: CFString, range: CFRange, language: CFString?) { fatalError() }
}
public extension CTFontCollectionCopyOptions {
    public init(rawValue: UInt32) { fatalError() }
}
public extension CTFontOptions {
    public init(rawValue: CFOptionFlags) { fatalError() }
}
public extension CTFontStylisticClass {
    public init(rawValue: UInt32) { fatalError() }
}
public extension CTFontSymbolicTraits {
    public init(rawValue: UInt32) { fatalError() }
}
public extension CTFontTableOptions {
    public init(rawValue: UInt32) { fatalError() }
}
public extension CTLineBoundsOptions {
    public init(rawValue: CFOptionFlags) { fatalError() }
}
public extension CTParagraphStyleSetting {
    public init(spec: CTParagraphStyleSpecifier, valueSize: Int, value: UnsafeRawPointer) { fatalError() }
}
public extension CTRunDelegateCallbacks {
    public init(version: CFIndex, dealloc: CTRunDelegateDeallocateCallback, getAscent: CTRunDelegateGetAscentCallback, getDescent: CTRunDelegateGetDescentCallback, getWidth: CTRunDelegateGetWidthCallback) { fatalError() }
}
public extension CTRunStatus {
    public init(rawValue: UInt32) { fatalError() }
}
public extension CTUnderlineStyle {
    public init(rawValue: Int32) { fatalError() }
}
public extension CTUnderlineStyleModifiers {
    public init(rawValue: Int32) { fatalError() }
}
public extension FontVariation {
    public init(name: FourCharCode, value: Fixed) { fatalError() }
}
public extension JustDirectionTable {
    public init(justClass: UInt16, widthDeltaClusters: UInt16, postcomp: UInt16, lookup: SFNTLookupTable) { fatalError() }
}
public extension JustPCAction {
    public init(actionCount: UInt32, actions: JustPCActionSubrecord) { fatalError() }
}
public extension JustPCActionSubrecord {
    public init(theClass: UInt16, theType: JustPCActionType, length: UInt32, data: UInt32) { fatalError() }
}
public extension JustPCConditionalAddAction {
    public init(substThreshold: Fixed, addGlyph: UInt16, substGlyph: UInt16) { fatalError() }
}
public extension JustPCDecompositionAction {
    public init(lowerLimit: Fixed, upperLimit: Fixed, order: UInt16, count: UInt16, glyphs: UInt16) { fatalError() }
}
public extension JustPCDuctilityAction {
    public init(ductilityAxis: UInt32, minimumLimit: Fixed, noStretchValue: Fixed, maximumLimit: Fixed) { fatalError() }
}
public extension JustPCGlyphRepeatAddAction {
    public init(flags: UInt16, glyph: UInt16) { fatalError() }
}
public extension JustPostcompTable {
    public init(lookupTable: SFNTLookupTable) { fatalError() }
}
public extension JustTable {
    public init(version: Fixed, format: UInt16, horizHeaderOffset: UInt16, vertHeaderOffset: UInt16) { fatalError() }
}
public extension JustWidthDeltaEntry {
    public init(justClass: UInt32, beforeGrowLimit: Fixed, beforeShrinkLimit: Fixed, afterGrowLimit: Fixed, afterShrinkLimit: Fixed, growFlags: JustificationFlags, shrinkFlags: JustificationFlags) { fatalError() }
}
public extension JustWidthDeltaGroup {
    public init(count: UInt32, entries: JustWidthDeltaEntry) { fatalError() }
}
public extension KernFormatSpecificHeader {
    public init(indexArray: KernIndexArrayHeader) { fatalError() }
}
public extension KernFormatSpecificHeader {
    public init(orderedList: KernOrderedListHeader) { fatalError() }
}
public extension KernFormatSpecificHeader {
    public init(simpleArray: KernSimpleArrayHeader) { fatalError() }
}
public extension KernFormatSpecificHeader {
    public init(stateTable: KernStateHeader) { fatalError() }
}
public extension KernIndexArrayHeader {
    public init(glyphCount: UInt16, kernValueCount: UInt8, leftClassCount: UInt8, rightClassCount: UInt8, flags: UInt8, kernValue: Int16, leftClass: UInt8, rightClass: UInt8, kernIndex: UInt8) { fatalError() }
}
public extension KernKerningPair {
    public init(left: UInt16, right: UInt16) { fatalError() }
}
public extension KernOffsetTable {
    public init(firstGlyph: UInt16, nGlyphs: UInt16, offsetTable: KernArrayOffset) { fatalError() }
}
public extension KernOrderedListEntry {
    public init(pair: KernKerningPair, value: KernKerningValue) { fatalError() }
}
public extension KernOrderedListHeader {
    public init(nPairs: UInt16, searchRange: UInt16, entrySelector: UInt16, rangeShift: UInt16, table: UInt16) { fatalError() }
}
public extension KernSimpleArrayHeader {
    public init(rowWidth: UInt16, leftOffsetTable: UInt16, rightOffsetTable: UInt16, theArray: KernArrayOffset, firstTable: UInt16) { fatalError() }
}
public extension KernStateEntry {
    public init(newState: UInt16, flags: UInt16) { fatalError() }
}
public extension KernStateHeader {
    public init(header: STHeader, valueTable: UInt16, firstTable: UInt8) { fatalError() }
}
public extension KernSubtableHeader {
    public init(length: Int32, stInfo: KernSubtableInfo, tupleIndex: Int16, fsHeader: KernFormatSpecificHeader) { fatalError() }
}
public extension KernTableHeader {
    public init(version: Fixed, nTables: Int32, firstSubtable: UInt16) { fatalError() }
}
public extension KernVersion0Header {
    public init(version: UInt16, nTables: UInt16, firstSubtable: UInt16) { fatalError() }
}
public extension KernVersion0SubtableHeader {
    public init(version: UInt16, length: UInt16, stInfo: KernSubtableInfo, fsHeader: KernFormatSpecificHeader) { fatalError() }
}
public extension KerxAnchorPointAction {
    public init(markAnchorPoint: UInt16, currAnchorPoint: UInt16) { fatalError() }
}
public extension KerxControlPointAction {
    public init(markControlPoint: UInt16, currControlPoint: UInt16) { fatalError() }
}
public extension KerxControlPointEntry {
    public init(newState: UInt16, flags: UInt16, actionIndex: UInt16) { fatalError() }
}
public extension KerxControlPointHeader {
    public init(header: STXHeader, flags: UInt32, firstTable: UInt8) { fatalError() }
}
public extension KerxCoordinateAction {
    public init(markX: UInt16, markY: UInt16, currX: UInt16, currY: UInt16) { fatalError() }
}
public extension KerxFormatSpecificHeader {
    public init(controlPoint: KerxControlPointHeader) { fatalError() }
}
public extension KerxFormatSpecificHeader {
    public init(indexArray: KerxIndexArrayHeader) { fatalError() }
}
public extension KerxFormatSpecificHeader {
    public init(orderedList: KerxOrderedListHeader) { fatalError() }
}
public extension KerxFormatSpecificHeader {
    public init(simpleArray: KerxSimpleArrayHeader) { fatalError() }
}
public extension KerxFormatSpecificHeader {
    public init(stateTable: KerxStateHeader) { fatalError() }
}
public extension KerxIndexArrayHeader {
    public init(flags: UInt32, rowCount: UInt16, columnCount: UInt16, rowIndexTableOffset: UInt32, columnIndexTableOffset: UInt32, kerningArrayOffset: UInt32, kerningVectorOffset: UInt32) { fatalError() }
}
public extension KerxKerningPair {
    public init(left: UInt16, right: UInt16) { fatalError() }
}
public extension KerxOrderedListEntry {
    public init(pair: KerxKerningPair, value: KernKerningValue) { fatalError() }
}
public extension KerxOrderedListHeader {
    public init(nPairs: UInt32, searchRange: UInt32, entrySelector: UInt32, rangeShift: UInt32, table: UInt32) { fatalError() }
}
public extension KerxSimpleArrayHeader {
    public init(rowWidth: UInt32, leftOffsetTable: UInt32, rightOffsetTable: UInt32, theArray: KerxArrayOffset, firstTable: UInt32) { fatalError() }
}
public extension KerxStateEntry {
    public init(newState: UInt16, flags: UInt16, valueIndex: UInt16) { fatalError() }
}
public extension KerxStateHeader {
    public init(header: STXHeader, valueTable: UInt32, firstTable: UInt8) { fatalError() }
}
public extension KerxSubtableHeader {
    public init(length: UInt32, stInfo: KerxSubtableCoverage, tupleCount: UInt32, fsHeader: KerxFormatSpecificHeader) { fatalError() }
}
public extension KerxTableHeader {
    public init(version: Fixed, nTables: UInt32, firstSubtable: UInt32) { fatalError() }
}
public extension LcarCaretClassEntry {
    public init(count: UInt16, partials: UInt16) { fatalError() }
}
public extension LcarCaretTable {
    public init(version: Fixed, format: UInt16, lookup: SFNTLookupTable) { fatalError() }
}
public extension LtagStringRange {
    public init(offset: UInt16, length: UInt16) { fatalError() }
}
public extension LtagTable {
    public init(version: UInt32, flags: UInt32, numTags: UInt32, tagRange: LtagStringRange) { fatalError() }
}
public extension MortChain {
    public init(defaultFlags: MortSubtableMaskFlags, length: UInt32, nFeatures: UInt16, nSubtables: UInt16, featureEntries: MortFeatureEntry) { fatalError() }
}
public extension MortContextualSubtable {
    public init(header: STHeader, substitutionTableOffset: UInt16) { fatalError() }
}
public extension MortFeatureEntry {
    public init(featureType: UInt16, featureSelector: UInt16, enableFlags: MortSubtableMaskFlags, disableFlags: MortSubtableMaskFlags) { fatalError() }
}
public extension MortInsertionSubtable {
    public init(header: STHeader) { fatalError() }
}
public extension MortLigatureSubtable {
    public init(header: STHeader, ligatureActionTableOffset: UInt16, componentTableOffset: UInt16, ligatureTableOffset: UInt16) { fatalError() }
}
public extension MortRearrangementSubtable {
    public init(header: STHeader) { fatalError() }
}
public extension MortSpecificSubtable {
    public init(contextual: MortContextualSubtable) { fatalError() }
}
public extension MortSpecificSubtable {
    public init(insertion: MortInsertionSubtable) { fatalError() }
}
public extension MortSpecificSubtable {
    public init(ligature: MortLigatureSubtable) { fatalError() }
}
public extension MortSpecificSubtable {
    public init(rearrangement: MortRearrangementSubtable) { fatalError() }
}
public extension MortSpecificSubtable {
    public init(swash: MortSwashSubtable) { fatalError() }
}
public extension MortSubtable {
    public init(length: UInt16, coverage: UInt16, flags: MortSubtableMaskFlags, u: MortSpecificSubtable) { fatalError() }
}
public extension MortSwashSubtable {
    public init(lookup: SFNTLookupTable) { fatalError() }
}
public extension MortTable {
    public init(version: Fixed, nChains: UInt32, chains: MortChain) { fatalError() }
}
public extension MorxChain {
    public init(defaultFlags: MortSubtableMaskFlags, length: UInt32, nFeatures: UInt32, nSubtables: UInt32, featureEntries: MortFeatureEntry) { fatalError() }
}
public extension MorxContextualSubtable {
    public init(header: STXHeader, substitutionTableOffset: UInt32) { fatalError() }
}
public extension MorxInsertionSubtable {
    public init(header: STXHeader, insertionGlyphTableOffset: UInt32) { fatalError() }
}
public extension MorxLigatureSubtable {
    public init(header: STXHeader, ligatureActionTableOffset: UInt32, componentTableOffset: UInt32, ligatureTableOffset: UInt32) { fatalError() }
}
public extension MorxRearrangementSubtable {
    public init(header: STXHeader) { fatalError() }
}
public extension MorxSpecificSubtable {
    public init(contextual: MorxContextualSubtable) { fatalError() }
}
public extension MorxSpecificSubtable {
    public init(insertion: MorxInsertionSubtable) { fatalError() }
}
public extension MorxSpecificSubtable {
    public init(ligature: MorxLigatureSubtable) { fatalError() }
}
public extension MorxSpecificSubtable {
    public init(rearrangement: MorxRearrangementSubtable) { fatalError() }
}
public extension MorxSpecificSubtable {
    public init(swash: MortSwashSubtable) { fatalError() }
}
public extension MorxSubtable {
    public init(length: UInt32, coverage: UInt32, flags: MortSubtableMaskFlags, u: MorxSpecificSubtable) { fatalError() }
}
public extension MorxTable {
    public init(version: Fixed, nChains: UInt32, chains: MorxChain) { fatalError() }
}
public extension OpbdSideValues {
    public init(leftSideShift: Int16, topSideShift: Int16, rightSideShift: Int16, bottomSideShift: Int16) { fatalError() }
}
public extension OpbdTable {
    public init(version: Fixed, format: OpbdTableFormat, lookupTable: SFNTLookupTable) { fatalError() }
}
public extension PropLookupSegment {
    public init(lastGlyph: UInt16, firstGlyph: UInt16, value: UInt16) { fatalError() }
}
public extension PropLookupSingle {
    public init(glyph: UInt16, props: PropCharProperties) { fatalError() }
}
public extension PropTable {
    public init(version: Fixed, format: UInt16, defaultProps: PropCharProperties, lookup: SFNTLookupTable) { fatalError() }
}
public extension ROTAGlyphEntry {
    public init(GlyphIndexOffset: Int16, HBaselineOffset: Int16, VBaselineOffset: Int16) { fatalError() }
}
public extension ROTAHeader {
    public init(Version: Fixed, Flags: UInt16, NMasters: UInt16, FirstGlyph: UInt16, LastGlyph: UInt16, lookup: SFNTLookupTable) { fatalError() }
}
public extension SFNTLookupArrayHeader {
    public init(lookupValues: SFNTLookupValue) { fatalError() }
}
public extension SFNTLookupBinarySearchHeader {
    public init(unitSize: UInt16, nUnits: UInt16, searchRange: UInt16, entrySelector: UInt16, rangeShift: UInt16) { fatalError() }
}
public extension SFNTLookupFormatSpecificHeader {
    public init(segment: SFNTLookupSegmentHeader) { fatalError() }
}
public extension SFNTLookupFormatSpecificHeader {
    public init(single: SFNTLookupSingleHeader) { fatalError() }
}
public extension SFNTLookupFormatSpecificHeader {
    public init(theArray: SFNTLookupArrayHeader) { fatalError() }
}
public extension SFNTLookupFormatSpecificHeader {
    public init(trimmedArray: SFNTLookupTrimmedArrayHeader) { fatalError() }
}
public extension SFNTLookupFormatSpecificHeader {
    public init(vector: SFNTLookupVectorHeader) { fatalError() }
}
public extension SFNTLookupSegment {
    public init(lastGlyph: UInt16, firstGlyph: UInt16, value: UInt16) { fatalError() }
}
public extension SFNTLookupSegmentHeader {
    public init(binSearch: SFNTLookupBinarySearchHeader, segments: SFNTLookupSegment) { fatalError() }
}
public extension SFNTLookupSingle {
    public init(glyph: UInt16, value: UInt16) { fatalError() }
}
public extension SFNTLookupSingleHeader {
    public init(binSearch: SFNTLookupBinarySearchHeader, entries: SFNTLookupSingle) { fatalError() }
}
public extension SFNTLookupTable {
    public init(format: SFNTLookupTableFormat, fsHeader: SFNTLookupFormatSpecificHeader) { fatalError() }
}
public extension SFNTLookupTrimmedArrayHeader {
    public init(firstGlyph: UInt16, count: UInt16, valueArray: SFNTLookupValue) { fatalError() }
}
public extension SFNTLookupVectorHeader {
    public init(valueSize: UInt16, firstGlyph: UInt16, count: UInt16, values: UInt8) { fatalError() }
}
public extension STClassTable {
    public init(firstGlyph: UInt16, nGlyphs: UInt16, classes: STClass) { fatalError() }
}
public extension STEntryOne {
    public init(newState: UInt16, flags: UInt16, offset1: UInt16) { fatalError() }
}
public extension STEntryTwo {
    public init(newState: UInt16, flags: UInt16, offset1: UInt16, offset2: UInt16) { fatalError() }
}
public extension STEntryZero {
    public init(newState: UInt16, flags: UInt16) { fatalError() }
}
public extension STHeader {
    public init(filler: UInt8, nClasses: STClass, classTableOffset: UInt16, stateArrayOffset: UInt16, entryTableOffset: UInt16) { fatalError() }
}
public extension STXEntryOne {
    public init(newState: STXStateIndex, flags: UInt16, index1: UInt16) { fatalError() }
}
public extension STXEntryTwo {
    public init(newState: STXStateIndex, flags: UInt16, index1: UInt16, index2: UInt16) { fatalError() }
}
public extension STXEntryZero {
    public init(newState: STXStateIndex, flags: UInt16) { fatalError() }
}
public extension STXHeader {
    public init(nClasses: UInt32, classTableOffset: UInt32, stateArrayOffset: UInt32, entryTableOffset: UInt32) { fatalError() }
}
public extension TrakTable {
    public init(version: Fixed, format: UInt16, horizOffset: UInt16, vertOffset: UInt16) { fatalError() }
}
public extension TrakTableData {
    public init(nTracks: UInt16, nSizes: UInt16, sizeTableOffset: UInt32, trakTable: TrakTableEntry) { fatalError() }
}
public extension TrakTableEntry {
    public init(track: Fixed, nameTableIndex: UInt16, sizesOffset: UInt16) { fatalError() }
}
public extension sfntCMapEncoding {
    public init(platformID: UInt16, scriptID: UInt16, offset: UInt32) { fatalError() }
}
public extension sfntCMapExtendedSubHeader {
    public init(format: UInt16, reserved: UInt16, length: UInt32, language: UInt32) { fatalError() }
}
public extension sfntCMapHeader {
    public init(version: UInt16, numTables: UInt16, encoding: sfntCMapEncoding) { fatalError() }
}
public extension sfntCMapSubHeader {
    public init(format: UInt16, length: UInt16, languageID: UInt16) { fatalError() }
}
public extension sfntDescriptorHeader {
    public init(version: Fixed, descriptorCount: Int32, descriptor: sfntFontDescriptor) { fatalError() }
}
public extension sfntDirectory {
    public init(format: FourCharCode, numOffsets: UInt16, searchRange: UInt16, entrySelector: UInt16, rangeShift: UInt16, table: sfntDirectoryEntry) { fatalError() }
}
public extension sfntDirectoryEntry {
    public init(tableTag: FourCharCode, checkSum: UInt32, offset: UInt32, length: UInt32) { fatalError() }
}
public extension sfntFeatureHeader {
    public init(version: Int32, featureNameCount: UInt16, featureSetCount: UInt16, reserved: Int32, names: sfntFeatureName, settings: sfntFontFeatureSetting, runs: sfntFontRunFeature) { fatalError() }
}
public extension sfntFeatureName {
    public init(featureType: UInt16, settingCount: UInt16, offsetToSettings: Int32, featureFlags: UInt16, nameID: Int16) { fatalError() }
}
public extension sfntFontDescriptor {
    public init(name: FourCharCode, value: Fixed) { fatalError() }
}
public extension sfntFontFeatureSetting {
    public init(setting: UInt16, nameID: Int16) { fatalError() }
}
public extension sfntFontRunFeature {
    public init(featureType: UInt16, setting: UInt16) { fatalError() }
}
public extension sfntInstance {
    public init(nameID: Int16, flags: Int16, coord: Fixed) { fatalError() }
}
public extension sfntNameHeader {
    public init(format: UInt16, count: UInt16, stringOffset: UInt16, rec: sfntNameRecord) { fatalError() }
}
public extension sfntNameRecord {
    public init(platformID: UInt16, scriptID: UInt16, languageID: UInt16, nameID: UInt16, length: UInt16, offset: UInt16) { fatalError() }
}
public extension sfntVariationAxis {
    public init(axisTag: FourCharCode, minValue: Fixed, defaultValue: Fixed, maxValue: Fixed, flags: Int16, nameID: Int16) { fatalError() }
}
public extension sfntVariationHeader {
    public init(version: Fixed, offsetToData: UInt16, countSizePairs: UInt16, axisCount: UInt16, axisSize: UInt16, instanceCount: UInt16, instanceSize: UInt16, axis: sfntVariationAxis, instance: sfntInstance) { fatalError() }
}
