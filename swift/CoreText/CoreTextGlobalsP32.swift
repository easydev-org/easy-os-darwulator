// P27.21: CoreText missing global functions/constants.

import Foundation
import CoreGraphics

public typealias CFSet = Set<AnyHashable>
public typealias CFCharacterSet = NSCharacterSet
public typealias CFRange = NSRange
public typealias CFNumber = NSNumber
public typealias CFOptionFlags = UInt
public typealias CFRunLoopSource = OpaquePointer
public typealias ConstStr255Param = UnsafePointer<UInt8>
public typealias CFError = NSError
public typealias CFAttributedString = NSAttributedString

public func CTFontCollectionCopyExclusionDescriptors(_ collection: CTFontCollection) -> CFArray? { fatalError() }
public func CTFontCollectionCopyFontAttribute(_ collection: CTFontCollection, _ attributeName: CFString, _ options: CTFontCollectionCopyOptions) -> CFArray { fatalError() }
public func CTFontCollectionCopyFontAttributes(_ collection: CTFontCollection, _ attributeNames: CFSet, _ options: CTFontCollectionCopyOptions) -> CFArray { fatalError() }
public func CTFontCollectionCopyQueryDescriptors(_ collection: CTFontCollection) -> CFArray? { fatalError() }
public func CTFontCollectionCreateCopyWithFontDescriptors(_ original: CTFontCollection, _ queryDescriptors: CFArray?, _ options: CFDictionary?) -> CTFontCollection { fatalError() }
public func CTFontCollectionCreateFromAvailableFonts(_ options: CFDictionary?) -> CTFontCollection { fatalError() }
public func CTFontCollectionCreateMatchingFontDescriptors(_ collection: CTFontCollection) -> CFArray? { fatalError() }
public func CTFontCollectionCreateMatchingFontDescriptorsForFamily(_ collection: CTFontCollection, _ familyName: CFString, _ options: CFDictionary?) -> CFArray? { fatalError() }
public func CTFontCollectionCreateMatchingFontDescriptorsSortedWithCallback(_ collection: CTFontCollection, _ sortCallback: CTFontCollectionSortDescriptorsCallback?, _ refCon: UnsafeMutableRawPointer?) -> CFArray? { fatalError() }
public func CTFontCollectionCreateMatchingFontDescriptorsWithOptions(_ collection: CTFontCollection, _ options: CFDictionary?) -> CFArray? { fatalError() }
public func CTFontCollectionCreateWithFontDescriptors(_ queryDescriptors: CFArray?, _ options: CFDictionary?) -> CTFontCollection { fatalError() }
public func CTFontCollectionGetTypeID() -> CFTypeID { fatalError() }
public func CTFontCollectionSetExclusionDescriptors(_ collection: CTMutableFontCollection, _ descriptors: CFArray?) { fatalError() }
public func CTFontCollectionSetQueryDescriptors(_ collection: CTMutableFontCollection, _ descriptors: CFArray?) { fatalError() }
public func CTFontCopyAttribute(_ font: CTFont, _ attribute: CFString) -> CFTypeRef? { return _dwCTFontCopyAttribute(font, attribute) }
public func CTFontCopyAvailableTables(_ font: CTFont, _ options: CTFontTableOptions) -> CFArray? { return NSArray() }
public func CTFontCopyCharacterSet(_ font: CTFont) -> CFCharacterSet { fatalError() }
public func CTFontCopyDefaultCascadeListForLanguages(_ font: CTFont, _ languagePrefList: CFArray?) -> CFArray? { fatalError() }
public func CTFontCopyDisplayName(_ font: CTFont) -> CFString { return NSString(utf8String: font.fontName) }
public func CTFontCopyFeatureSettings(_ font: CTFont) -> CFArray? { fatalError() }
public func CTFontCopyFeatures(_ font: CTFont) -> CFArray? { fatalError() }
public func CTFontCopyFontDescriptor(_ font: CTFont) -> CTFontDescriptor { return font.descriptor }
public func CTFontCopyGraphicsFont(_ font: CTFont, _ attributes: UnsafeMutablePointer<Unmanaged<CTFontDescriptor>?>?) -> CGFont { return _dwCTFontCopyGraphicsFont(font) }
public func CTFontCopyLocalizedName(_ font: CTFont, _ nameKey: CFString, _ actualLanguage: UnsafeMutablePointer<Unmanaged<CFString>?>?) -> CFString? { fatalError() }
public func CTFontCopyName(_ font: CTFont, _ nameKey: CFString) -> CFString? { return _dwCTFontCopyName(font, nameKey) }
public func CTFontCopyNameForGlyph(_ font: CTFont, _ glyph: CGGlyph) -> CFString? { return NSString(utf8String: "glyph\(glyph)") }
public func CTFontCopySupportedLanguages(_ font: CTFont) -> CFArray { fatalError() }
public func CTFontCopyTable(_ font: CTFont, _ table: CTFontTableTag, _ options: CTFontTableOptions) -> CFData? { return nil }
public func CTFontCopyTraits(_ font: CTFont) -> CFDictionary { return _dwCTFontCopyTraits(font) }
public func CTFontCopyVariation(_ font: CTFont) -> CFDictionary? { fatalError() }
public func CTFontCopyVariationAxes(_ font: CTFont) -> CFArray? { fatalError() }
public func CTFontCreateCopyWithAttributes(_ font: CTFont, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?, _ attributes: CTFontDescriptor?) -> CTFont { return _dwCTFontCreateCopyWithAttributes(font, size, matrix, attributes) }
public func CTFontCreateCopyWithFamily(_ font: CTFont, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?, _ family: CFString) -> CTFont? { fatalError() }
public func CTFontCreateCopyWithSymbolicTraits(_ font: CTFont, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?, _ symTraitValue: CTFontSymbolicTraits, _ symTraitMask: CTFontSymbolicTraits) -> CTFont? { return _dwCTFontCreateCopyWithTraits(font, size, matrix, symTraitValue, symTraitMask) }
public func CTFontCreateForString(_ currentFont: CTFont, _ string: CFString, _ range: CFRange) -> CTFont { fatalError() }
public func CTFontCreateForStringWithLanguage(_ currentFont: CTFont, _ string: CFString, _ range: CFRange, _ language: CFString?) -> CTFont { fatalError() }
public func CTFontCreatePathForGlyph(_ font: CTFont, _ glyph: CGGlyph, _ matrix: UnsafePointer<CGAffineTransform>?) -> CGPath? { return _dwCTFontPathForGlyph(font, glyph, matrix) }
public func CTFontCreateWithFontDescriptorAndOptions(_ descriptor: CTFontDescriptor, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?, _ options: CTFontOptions) -> CTFont { let f = CTFont.font(name: descriptor.name, size: size); if let m = matrix { f.matrix = m.pointee }; return f }
public func CTFontCreateWithGraphicsFont(_ graphicsFont: CGFont, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?, _ attributes: CTFontDescriptor?) -> CTFont { return _dwCTFontCreateWithGraphicsFont(graphicsFont, size, matrix, attributes) }
public func CTFontCreateWithNameAndOptions(_ name: CFString, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?, _ options: CTFontOptions) -> CTFont { let n = name.utf8String.map { String(cString: $0) } ?? "Helvetica"; return CTFontCreateWithName(n, size, matrix) }
public func CTFontCreateWithPlatformFont(_ platformFont: ATSFontRef, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?, _ attributes: CTFontDescriptor?) -> CTFont? { fatalError() }
public func CTFontCreateWithQuickdrawInstance(_ name: ConstStr255Param?, _ identifier: Int16, _ style: UInt8, _ size: CGFloat) -> CTFont { fatalError() }
public func CTFontDescriptorCopyAttribute(_ descriptor: CTFontDescriptor, _ attribute: CFString) -> CFTypeRef? {
    let k = attribute.utf8String.map { String(cString: $0) } ?? ""
    if k == "NSFontNameAttribute" { return NSString(utf8String: descriptor.name) }
    if k == "NSFontSizeAttribute" { return NSNumber(double: Double(descriptor.size)) }
    return nil
}
public func CTFontDescriptorCopyAttributes(_ descriptor: CTFontDescriptor) -> CFDictionary {
    let d = NSDictionary()
    d.setString(NSString(utf8String: "NSFontNameAttribute"), NSString(utf8String: descriptor.name))
    d.setNumber(NSString(utf8String: "NSFontSizeAttribute"), NSNumber(double: Double(descriptor.size)))
    return d
}
public func CTFontDescriptorCopyLocalizedAttribute(_ descriptor: CTFontDescriptor, _ attribute: CFString, _ language: UnsafeMutablePointer<Unmanaged<CFString>?>?) -> CFTypeRef? { fatalError() }
public func CTFontDescriptorCreateCopyWithAttributes(_ original: CTFontDescriptor, _ attributes: CFDictionary) -> CTFontDescriptor { fatalError() }
public func CTFontDescriptorCreateCopyWithFamily(_ original: CTFontDescriptor, _ family: CFString) -> CTFontDescriptor? { fatalError() }
public func CTFontDescriptorCreateCopyWithFeature(_ original: CTFontDescriptor, _ featureTypeIdentifier: CFNumber, _ featureSelectorIdentifier: CFNumber) -> CTFontDescriptor { fatalError() }
public func CTFontDescriptorCreateCopyWithSymbolicTraits(_ original: CTFontDescriptor, _ symTraitValue: CTFontSymbolicTraits, _ symTraitMask: CTFontSymbolicTraits) -> CTFontDescriptor? { fatalError() }
public func CTFontDescriptorCreateCopyWithVariation(_ original: CTFontDescriptor, _ variationIdentifier: CFNumber, _ variationValue: CGFloat) -> CTFontDescriptor { fatalError() }
public func CTFontDescriptorCreateMatchingFontDescriptor(_ descriptor: CTFontDescriptor, _ mandatoryAttributes: CFSet?) -> CTFontDescriptor? { fatalError() }
public func CTFontDescriptorCreateMatchingFontDescriptors(_ descriptor: CTFontDescriptor, _ mandatoryAttributes: CFSet?) -> CFArray? { fatalError() }
public func CTFontDescriptorCreateWithAttributes(_ attributes: CFDictionary) -> CTFontDescriptor { fatalError() }
public func CTFontDescriptorCreateWithNameAndSize(_ name: CFString, _ size: CGFloat) -> CTFontDescriptor { return CTFontDescriptor(name: name.utf8String.map { String(cString: $0) } ?? "Helvetica", size: size) }
public func CTFontDescriptorGetTypeID() -> CFTypeID { return 0x43544644 }
public func CTFontDescriptorMatchFontDescriptorsWithProgressHandler(_ descriptors: CFArray, _ mandatoryAttributes: CFSet?, _ progressBlock: @escaping CTFontDescriptorProgressHandler) -> Bool { fatalError() }
public func CTFontDrawGlyphs(_ font: CTFont, _ glyphs: UnsafePointer<CGGlyph>, _ positions: UnsafePointer<CGPoint>, _ count: Int, _ context: CGContext) { _dwCTFontDrawGlyphs(font, glyphs, positions, count, context) }
public func CTFontDrawImageFromAdaptiveImageProviderAtPoint(_ font: CTFont, _ provider: any CTAdaptiveImageProviding, _ point: CGPoint, _ context: CGContext) { fatalError() }
public func CTFontGetBoundingRectsForGlyphs(_ font: CTFont, _ orientation: CTFontOrientation, _ glyphs: UnsafePointer<CGGlyph>, _ boundingRects: UnsafeMutablePointer<CGRect>?, _ count: CFIndex) -> CGRect {
    var total = CGRect.null
    for i in 0..<count {
        let b = _dwCTFontGlyphBounds(font, glyphs[i])
        if let out = boundingRects { out[i] = b }
        total = total.union(b)
    }
    return total.isNull ? .zero : total
}
public func CTFontGetGlyphWithName(_ font: CTFont, _ glyphName: CFString) -> CGGlyph { return _dwCTFontGlyphWithName(font, glyphName) }
public func CTFontGetLigatureCaretPositions(_ font: CTFont, _ glyph: CGGlyph, _ positions: UnsafeMutablePointer<CGFloat>?, _ maxPositions: CFIndex) -> CFIndex { fatalError() }
public func CTFontGetOpticalBoundsForGlyphs(_ font: CTFont, _ glyphs: UnsafePointer<CGGlyph>, _ boundingRects: UnsafeMutablePointer<CGRect>?, _ count: CFIndex, _ options: CFOptionFlags) -> CGRect { return CTFontGetBoundingRectsForGlyphs(font, .horizontal, glyphs, boundingRects, count) }
public func CTFontGetTypeID() -> CFTypeID { return 0x43544646 }
public func CTFontGetVerticalTranslationsForGlyphs(_ font: CTFont, _ glyphs: UnsafePointer<CGGlyph>, _ translations: UnsafeMutablePointer<CGSize>, _ count: CFIndex) { fatalError() }
public func CTFontManagerCompareFontFamilyNames(_ family1: UnsafeRawPointer, _ family2: UnsafeRawPointer, _ context: UnsafeMutableRawPointer?) -> CFComparisonResult { fatalError() }
public func CTFontManagerCopyAvailableFontFamilyNames() -> CFArray { fatalError() }
public func CTFontManagerCopyAvailableFontURLs() -> CFArray { fatalError() }
public func CTFontManagerCopyAvailablePostScriptNames() -> CFArray { fatalError() }
public func CTFontManagerCreateFontDescriptorFromData(_ data: CFData) -> CTFontDescriptor? { fatalError() }
public func CTFontManagerCreateFontDescriptorsFromData(_ data: CFData) -> CFArray { fatalError() }
public func CTFontManagerCreateFontDescriptorsFromURL(_ fileURL: CFURL) -> CFArray? { fatalError() }
public func CTFontManagerCreateFontRequestRunLoopSource(_ sourceOrder: CFIndex, _ createMatchesCallback: @escaping (CFDictionary, pid_t) -> Unmanaged<CFArray>) -> CFRunLoopSource? { fatalError() }
public func CTFontManagerEnableFontDescriptors(_ descriptors: CFArray, _ enable: Bool) { fatalError() }
public func CTFontManagerGetAutoActivationSetting(_ bundleIdentifier: CFString?) -> CTFontManagerAutoActivationSetting { fatalError() }
public func CTFontManagerGetScopeForURL(_ fontURL: CFURL) -> CTFontManagerScope { fatalError() }
public func CTFontManagerIsSupportedFont(_ fontURL: CFURL) -> Bool { fatalError() }
public func CTFontManagerRegisterFontDescriptors(_ fontDescriptors: CFArray, _ scope: CTFontManagerScope, _ enabled: Bool, _ registrationHandler: ((CFArray, Bool) -> Bool)?) { fatalError() }
public func CTFontManagerRegisterFontURLs(_ fontURLs: CFArray, _ scope: CTFontManagerScope, _ enabled: Bool, _ registrationHandler: ((CFArray, Bool) -> Bool)?) { fatalError() }
public func CTFontManagerRegisterFontsForURL(_ fontURL: CFURL, _ scope: CTFontManagerScope, _ error: UnsafeMutablePointer<Unmanaged<CFError>?>?) -> Bool { fatalError() }
public func CTFontManagerRegisterFontsForURLs(_ fontURLs: CFArray, _ scope: CTFontManagerScope, _ errors: UnsafeMutablePointer<Unmanaged<CFArray>?>?) -> Bool { fatalError() }
public func CTFontManagerRegisterGraphicsFont(_ font: CGFont, _ error: UnsafeMutablePointer<Unmanaged<CFError>?>?) -> Bool { fatalError() }
public func CTFontManagerSetAutoActivationSetting(_ bundleIdentifier: CFString?, _ setting: CTFontManagerAutoActivationSetting) { fatalError() }
public func CTFontManagerUnregisterFontDescriptors(_ fontDescriptors: CFArray, _ scope: CTFontManagerScope, _ registrationHandler: ((CFArray, Bool) -> Bool)?) { fatalError() }
public func CTFontManagerUnregisterFontURLs(_ fontURLs: CFArray, _ scope: CTFontManagerScope, _ registrationHandler: ((CFArray, Bool) -> Bool)?) { fatalError() }
public func CTFontManagerUnregisterFontsForURL(_ fontURL: CFURL, _ scope: CTFontManagerScope, _ error: UnsafeMutablePointer<Unmanaged<CFError>?>?) -> Bool { fatalError() }
public func CTFontManagerUnregisterFontsForURLs(_ fontURLs: CFArray, _ scope: CTFontManagerScope, _ errors: UnsafeMutablePointer<Unmanaged<CFArray>?>?) -> Bool { fatalError() }
public func CTFontManagerUnregisterGraphicsFont(_ font: CGFont, _ error: UnsafeMutablePointer<Unmanaged<CFError>?>?) -> Bool { fatalError() }
public func CTFrameGetFrameAttributes(_ frame: CTFrame) -> CFDictionary? { fatalError() }
public func CTFrameGetStringRange(_ frame: CTFrame) -> CFRange { fatalError() }
public func CTFrameGetTypeID() -> CFTypeID { fatalError() }
public func CTFrameGetVisibleStringRange(_ frame: CTFrame) -> CFRange { fatalError() }
public func CTFramesetterGetTypeID() -> CFTypeID { fatalError() }
public func CTGlyphInfoCreateWithCharacterIdentifier(_ cid: CGFontIndex, _ collection: CTCharacterCollection, _ baseString: CFString) -> CTGlyphInfo? { fatalError() }
public func CTGlyphInfoCreateWithGlyph(_ glyph: CGGlyph, _ font: CTFont, _ baseString: CFString) -> CTGlyphInfo? { fatalError() }
public func CTGlyphInfoCreateWithGlyphName(_ glyphName: CFString, _ font: CTFont, _ baseString: CFString) -> CTGlyphInfo? { fatalError() }
public func CTGlyphInfoGetCharacterIdentifier(_ glyphInfo: CTGlyphInfo) -> CGFontIndex { fatalError() }
public func CTGlyphInfoGetGlyphName(_ glyphInfo: CTGlyphInfo) -> CFString? { fatalError() }
public func CTGlyphInfoGetTypeID() -> CFTypeID { fatalError() }
public func CTLineEnumerateCaretOffsets(_ line: CTLine, _ block: @escaping (Double, CFIndex, Bool, UnsafeMutablePointer<Bool>) -> Void) { fatalError() }
public func CTLineGetOffsetForStringIndex(_ line: CTLine, _ charIndex: CFIndex, _ secondaryOffset: UnsafeMutablePointer<CGFloat>?) -> CGFloat { fatalError() }
public func CTLineGetStringIndexForPosition(_ line: CTLine, _ position: CGPoint) -> CFIndex { fatalError() }
public func CTLineGetStringRange(_ line: CTLine) -> CFRange { fatalError() }
public func CTLineGetTypeID() -> CFTypeID { fatalError() }
public func CTParagraphStyleGetTypeID() -> CFTypeID { fatalError() }
public func CTRubyAnnotationCreate(_ alignment: CTRubyAlignment, _ overhang: CTRubyOverhang, _ sizeFactor: CGFloat, _ text: UnsafeMutablePointer<Unmanaged<CFString>?>) -> CTRubyAnnotation { fatalError() }
public func CTRubyAnnotationCreateWithAttributes(_ alignment: CTRubyAlignment, _ overhang: CTRubyOverhang, _ position: CTRubyPosition, _ string: CFString, _ attributes: CFDictionary) -> CTRubyAnnotation { fatalError() }
public func CTRubyAnnotationGetTextForPosition(_ rubyAnnotation: CTRubyAnnotation, _ position: CTRubyPosition) -> CFString? { fatalError() }
public func CTRubyAnnotationGetTypeID() -> CFTypeID { fatalError() }
public func CTRunDelegateGetRefCon(_ runDelegate: CTRunDelegate) -> UnsafeMutableRawPointer { fatalError() }
public func CTRunDelegateGetTypeID() -> CFTypeID { fatalError() }
public func CTRunDraw(_ run: CTRun, _ context: CGContext, _ range: CFRange) { fatalError() }
public func CTRunGetAdvances(_ run: CTRun, _ range: CFRange, _ buffer: UnsafeMutablePointer<CGSize>) { fatalError() }
public func CTRunGetAdvancesPtr(_ run: CTRun) -> UnsafePointer<CGSize>? { fatalError() }
public func CTRunGetAttributes(_ run: CTRun) -> CFDictionary { fatalError() }
public func CTRunGetBaseAdvancesAndOrigins(_ runRef: CTRun, _ range: CFRange, _ advancesBuffer: UnsafeMutablePointer<CGSize>?, _ originsBuffer: UnsafeMutablePointer<CGPoint>?) { fatalError() }
public func CTRunGetGlyphCount(_ run: CTRun) -> CFIndex { fatalError() }
public func CTRunGetGlyphs(_ run: CTRun, _ range: CFRange, _ buffer: UnsafeMutablePointer<CGGlyph>) { fatalError() }
public func CTRunGetGlyphsPtr(_ run: CTRun) -> UnsafePointer<CGGlyph>? { fatalError() }
public func CTRunGetImageBounds(_ run: CTRun, _ context: CGContext?, _ range: CFRange) -> CGRect { fatalError() }
public func CTRunGetPositions(_ run: CTRun, _ range: CFRange, _ buffer: UnsafeMutablePointer<CGPoint>) { fatalError() }
public func CTRunGetPositionsPtr(_ run: CTRun) -> UnsafePointer<CGPoint>? { fatalError() }
public func CTRunGetStatus(_ run: CTRun) -> CTRunStatus { fatalError() }
public func CTRunGetStringIndices(_ run: CTRun, _ range: CFRange, _ buffer: UnsafeMutablePointer<CFIndex>) { fatalError() }
public func CTRunGetStringIndicesPtr(_ run: CTRun) -> UnsafePointer<CFIndex>? { fatalError() }
public func CTRunGetStringRange(_ run: CTRun) -> CFRange { fatalError() }
public func CTRunGetTextMatrix(_ run: CTRun) -> CGAffineTransform { fatalError() }
public func CTRunGetTypeID() -> CFTypeID { fatalError() }
public func CTRunGetTypographicBounds(_ run: CTRun, _ range: CFRange, _ ascent: UnsafeMutablePointer<CGFloat>?, _ descent: UnsafeMutablePointer<CGFloat>?, _ leading: UnsafeMutablePointer<CGFloat>?) -> Double { fatalError() }
public func CTTextTabCreate(_ alignment: CTTextAlignment, _ location: Double, _ options: CFDictionary?) -> CTTextTab { fatalError() }
public func CTTextTabGetOptions(_ tab: CTTextTab) -> CFDictionary? { fatalError() }
public func CTTextTabGetTypeID() -> CFTypeID { fatalError() }
public func CTTypesetterCreateLine(_ typesetter: CTTypesetter, _ stringRange: CFRange) -> CTLine { fatalError() }
public func CTTypesetterCreateLineWithOffset(_ typesetter: CTTypesetter, _ stringRange: CFRange, _ offset: Double) -> CTLine { fatalError() }
public func CTTypesetterCreateWithAttributedString(_ string: CFAttributedString) -> CTTypesetter { fatalError() }
public func CTTypesetterCreateWithAttributedStringAndOptions(_ string: CFAttributedString, _ options: CFDictionary?) -> CTTypesetter? { fatalError() }
public func CTTypesetterGetTypeID() -> CFTypeID { fatalError() }
public func CTTypesetterSuggestClusterBreak(_ typesetter: CTTypesetter, _ startIndex: CFIndex, _ width: Double) -> CFIndex { fatalError() }
public func CTTypesetterSuggestClusterBreakWithOffset(_ typesetter: CTTypesetter, _ startIndex: CFIndex, _ width: Double, _ offset: Double) -> CFIndex { fatalError() }
public func CTTypesetterSuggestLineBreak(_ typesetter: CTTypesetter, _ startIndex: CFIndex, _ width: Double) -> CFIndex { fatalError() }
public func CTTypesetterSuggestLineBreakWithOffset(_ typesetter: CTTypesetter, _ startIndex: CFIndex, _ width: Double, _ offset: Double) -> CFIndex { fatalError() }
public var cmapFontTableTag: Int { fatalError() }
public var descriptorFontTableTag: Int { fatalError() }
public var featureFontTableTag: Int { fatalError() }
public var kANKRCurrentVersion: Int { fatalError() }
public var kAbbrevSquaredLigaturesOffSelector: Int { fatalError() }
public var kAbbrevSquaredLigaturesOnSelector: Int { fatalError() }
public var kAllCapsSelector: Int { fatalError() }
public var kAllLowerCaseSelector: Int { fatalError() }
public var kAllTypeFeaturesOffSelector: Int { fatalError() }
public var kAllTypeFeaturesOnSelector: Int { fatalError() }
public var kAllTypographicFeaturesType: Int { fatalError() }
public var kAltHalfWidthTextSelector: Int { fatalError() }
public var kAltProportionalTextSelector: Int { fatalError() }
public var kAlternateHorizKanaOffSelector: Int { fatalError() }
public var kAlternateHorizKanaOnSelector: Int { fatalError() }
public var kAlternateKanaType: Int { fatalError() }
public var kAlternateVertKanaOffSelector: Int { fatalError() }
public var kAlternateVertKanaOnSelector: Int { fatalError() }
public var kAnnotationType: Int { fatalError() }
public var kAsteriskToMultiplyOffSelector: Int { fatalError() }
public var kAsteriskToMultiplyOnSelector: Int { fatalError() }
public var kBSLNControlPointFormatNoMap: Int { fatalError() }
public var kBSLNControlPointFormatWithMap: Int { fatalError() }
public var kBSLNCurrentVersion: Int { fatalError() }
public var kBSLNDistanceFormatNoMap: Int { fatalError() }
public var kBSLNDistanceFormatWithMap: Int { fatalError() }
public var kBSLNHangingBaseline: Int { fatalError() }
public var kBSLNIdeographicCenterBaseline: Int { fatalError() }
public var kBSLNIdeographicHighBaseline: Int { fatalError() }
public var kBSLNIdeographicLowBaseline: Int { fatalError() }
public var kBSLNLastBaseline: Int { fatalError() }
public var kBSLNMathBaseline: Int { fatalError() }
public var kBSLNNoBaseline: Int { fatalError() }
public var kBSLNNoBaselineOverride: Int { fatalError() }
public var kBSLNNumBaselineClasses: Int { fatalError() }
public var kBSLNRomanBaseline: Int { fatalError() }
public var kBSLNTag: Int { fatalError() }
public var kBoxAnnotationSelector: Int { fatalError() }
public var kCJKItalicRomanOffSelector: Int { fatalError() }
public var kCJKItalicRomanOnSelector: Int { fatalError() }
public var kCJKItalicRomanSelector: Int { fatalError() }
public var kCJKRomanSpacingType: Int { fatalError() }
public var kCJKSymbolAltFiveSelector: Int { fatalError() }
public var kCJKSymbolAltFourSelector: Int { fatalError() }
public var kCJKSymbolAltOneSelector: Int { fatalError() }
public var kCJKSymbolAltThreeSelector: Int { fatalError() }
public var kCJKSymbolAltTwoSelector: Int { fatalError() }
public var kCJKSymbolAlternativesType: Int { fatalError() }
public var kCJKVerticalRomanCenteredSelector: Int { fatalError() }
public var kCJKVerticalRomanHBaselineSelector: Int { fatalError() }
public var kCJKVerticalRomanPlacementType: Int { fatalError() }
public var kCTAdaptiveImageProviderAttributeName: CFString { fatalError() }
public var kCTBackgroundColorAttributeName: CFString { fatalError() }
public var kCTBaselineClassAttributeName: CFString { fatalError() }
public var kCTBaselineClassHanging: CFString { fatalError() }
public var kCTBaselineClassIdeographicCentered: CFString { fatalError() }
public var kCTBaselineClassIdeographicHigh: CFString { fatalError() }
public var kCTBaselineClassIdeographicLow: CFString { fatalError() }
public var kCTBaselineClassMath: CFString { fatalError() }
public var kCTBaselineClassRoman: CFString { fatalError() }
public var kCTBaselineInfoAttributeName: CFString { fatalError() }
public var kCTBaselineOffsetAttributeName: CFString { fatalError() }
public var kCTBaselineOriginalFont: CFString { fatalError() }
public var kCTBaselineReferenceFont: CFString { fatalError() }
public var kCTBaselineReferenceInfoAttributeName: CFString { fatalError() }
public var kCTCharacterShapeAttributeName: CFString { fatalError() }
public var kCTFontAttributeName: CFString { fatalError() }
public var kCTFontBaselineAdjustAttribute: CFString { fatalError() }
public var kCTFontCascadeListAttribute: CFString { fatalError() }
public var kCTFontCharacterSetAttribute: CFString { fatalError() }
public var kCTFontClassMaskShift: Int { fatalError() }
public var kCTFontCollectionDisallowAutoActivationOption: CFString { fatalError() }
public var kCTFontCollectionIncludeDisabledFontsOption: CFString { fatalError() }
public var kCTFontCollectionRemoveDuplicatesOption: CFString { fatalError() }
public var kCTFontCopyrightNameKey: CFString { fatalError() }
public var kCTFontDescriptionNameKey: CFString { fatalError() }
public var kCTFontDescriptorMatchingCurrentAssetSize: CFString { fatalError() }
public var kCTFontDescriptorMatchingDescriptors: CFString { fatalError() }
public var kCTFontDescriptorMatchingError: CFString { fatalError() }
public var kCTFontDescriptorMatchingPercentage: CFString { fatalError() }
public var kCTFontDescriptorMatchingResult: CFString { fatalError() }
public var kCTFontDescriptorMatchingSourceDescriptor: CFString { fatalError() }
public var kCTFontDescriptorMatchingTotalAssetSize: CFString { fatalError() }
public var kCTFontDescriptorMatchingTotalDownloadedSize: CFString { fatalError() }
public var kCTFontDesignerNameKey: CFString { fatalError() }
public var kCTFontDesignerURLNameKey: CFString { fatalError() }
public var kCTFontDisplayNameAttribute: CFString { fatalError() }
public var kCTFontDownloadableAttribute: CFString { fatalError() }
public var kCTFontDownloadedAttribute: CFString { fatalError() }
public var kCTFontEnabledAttribute: CFString { fatalError() }
public var kCTFontFamilyNameAttribute: CFString { fatalError() }
public var kCTFontFamilyNameKey: CFString { fatalError() }
public var kCTFontFeatureSampleTextKey: CFString { fatalError() }
public var kCTFontFeatureSelectorDefaultKey: CFString { fatalError() }
public var kCTFontFeatureSelectorIdentifierKey: CFString { fatalError() }
public var kCTFontFeatureSelectorNameKey: CFString { fatalError() }
public var kCTFontFeatureSelectorSettingKey: CFString { fatalError() }
public var kCTFontFeatureSettingsAttribute: CFString { fatalError() }
public var kCTFontFeatureTooltipTextKey: CFString { fatalError() }
public var kCTFontFeatureTypeExclusiveKey: CFString { fatalError() }
public var kCTFontFeatureTypeIdentifierKey: CFString { fatalError() }
public var kCTFontFeatureTypeNameKey: CFString { fatalError() }
public var kCTFontFeatureTypeSelectorsKey: CFString { fatalError() }
public var kCTFontFeaturesAttribute: CFString { fatalError() }
public var kCTFontFixedAdvanceAttribute: CFString { fatalError() }
public var kCTFontFormatAttribute: CFString { fatalError() }
public var kCTFontFullNameKey: CFString { fatalError() }
public var kCTFontLanguagesAttribute: CFString { fatalError() }
public var kCTFontLicenseNameKey: CFString { fatalError() }
public var kCTFontLicenseURLNameKey: CFString { fatalError() }
public var kCTFontMacintoshEncodingsAttribute: CFString { fatalError() }
public var kCTFontManagerBundleIdentifier: CFString { fatalError() }
public var kCTFontManagerErrorDomain: CFString { fatalError() }
public var kCTFontManagerErrorFontURLsKey: CFString { fatalError() }
public var kCTFontManagerRegisteredFontsChangedNotification: CFString { fatalError() }
public var kCTFontManufacturerNameKey: CFString { fatalError() }
public var kCTFontMatrixAttribute: CFString { fatalError() }
public var kCTFontNameAttribute: CFString { fatalError() }
public var kCTFontOpenTypeFeatureTag: CFString { fatalError() }
public var kCTFontOpenTypeFeatureValue: CFString { fatalError() }
public var kCTFontOpticalSizeAttribute: CFString { fatalError() }
public var kCTFontOrientationAttribute: CFString { fatalError() }
public var kCTFontPostScriptCIDNameKey: CFString { fatalError() }
public var kCTFontPostScriptNameKey: CFString { fatalError() }
public var kCTFontPriorityAttribute: CFString { fatalError() }
public var kCTFontPriorityComputer: Int { fatalError() }
public var kCTFontPriorityDynamic: Int { fatalError() }
public var kCTFontPriorityNetwork: Int { fatalError() }
public var kCTFontPriorityProcess: Int { fatalError() }
public var kCTFontPrioritySystem: Int { fatalError() }
public var kCTFontPriorityUser: Int { fatalError() }
public var kCTFontRegistrationScopeAttribute: CFString { fatalError() }
public var kCTFontSampleTextNameKey: CFString { fatalError() }
public var kCTFontSizeAttribute: CFString { fatalError() }
public var kCTFontSlantTrait: CFString { fatalError() }
public var kCTFontStyleNameAttribute: CFString { fatalError() }
public var kCTFontStyleNameKey: CFString { fatalError() }
public var kCTFontSubFamilyNameKey: CFString { fatalError() }
public var kCTFontSymbolicTrait: CFString { fatalError() }
public var kCTFontTableAcnt: Int { fatalError() }
public var kCTFontTableAnkr: Int { fatalError() }
public var kCTFontTableAvar: Int { fatalError() }
public var kCTFontTableBASE: Int { fatalError() }
public var kCTFontTableBdat: Int { fatalError() }
public var kCTFontTableBhed: Int { fatalError() }
public var kCTFontTableBloc: Int { fatalError() }
public var kCTFontTableBsln: Int { fatalError() }
public var kCTFontTableCBDT: Int { fatalError() }
public var kCTFontTableCBLC: Int { fatalError() }
public var kCTFontTableCFF: Int { fatalError() }
public var kCTFontTableCFF2: Int { fatalError() }
public var kCTFontTableCOLR: Int { fatalError() }
public var kCTFontTableCPAL: Int { fatalError() }
public var kCTFontTableCidg: Int { fatalError() }
public var kCTFontTableCmap: Int { fatalError() }
public var kCTFontTableCvar: Int { fatalError() }
public var kCTFontTableCvt: Int { fatalError() }
public var kCTFontTableDSIG: Int { fatalError() }
public var kCTFontTableEBDT: Int { fatalError() }
public var kCTFontTableEBLC: Int { fatalError() }
public var kCTFontTableEBSC: Int { fatalError() }
public var kCTFontTableFdsc: Int { fatalError() }
public var kCTFontTableFeat: Int { fatalError() }
public var kCTFontTableFmtx: Int { fatalError() }
public var kCTFontTableFond: Int { fatalError() }
public var kCTFontTableFpgm: Int { fatalError() }
public var kCTFontTableFvar: Int { fatalError() }
public var kCTFontTableGDEF: Int { fatalError() }
public var kCTFontTableGPOS: Int { fatalError() }
public var kCTFontTableGSUB: Int { fatalError() }
public var kCTFontTableGasp: Int { fatalError() }
public var kCTFontTableGlyf: Int { fatalError() }
public var kCTFontTableGvar: Int { fatalError() }
public var kCTFontTableHVAR: Int { fatalError() }
public var kCTFontTableHdmx: Int { fatalError() }
public var kCTFontTableHead: Int { fatalError() }
public var kCTFontTableHhea: Int { fatalError() }
public var kCTFontTableHmtx: Int { fatalError() }
public var kCTFontTableHsty: Int { fatalError() }
public var kCTFontTableJSTF: Int { fatalError() }
public var kCTFontTableJust: Int { fatalError() }
public var kCTFontTableKern: Int { fatalError() }
public var kCTFontTableKerx: Int { fatalError() }
public var kCTFontTableLTSH: Int { fatalError() }
public var kCTFontTableLcar: Int { fatalError() }
public var kCTFontTableLoca: Int { fatalError() }
public var kCTFontTableLtag: Int { fatalError() }
public var kCTFontTableMATH: Int { fatalError() }
public var kCTFontTableMERG: Int { fatalError() }
public var kCTFontTableMVAR: Int { fatalError() }
public var kCTFontTableMaxp: Int { fatalError() }
public var kCTFontTableMeta: Int { fatalError() }
public var kCTFontTableMort: Int { fatalError() }
public var kCTFontTableMorx: Int { fatalError() }
public var kCTFontTableName: Int { fatalError() }
public var kCTFontTableOS2: Int { fatalError() }
public var kCTFontTableOpbd: Int { fatalError() }
public var kCTFontTablePCLT: Int { fatalError() }
public var kCTFontTablePost: Int { fatalError() }
public var kCTFontTablePrep: Int { fatalError() }
public var kCTFontTableProp: Int { fatalError() }
public var kCTFontTableSTAT: Int { fatalError() }
public var kCTFontTableSVG: Int { fatalError() }
public var kCTFontTableSbit: Int { fatalError() }
public var kCTFontTableSbix: Int { fatalError() }
public var kCTFontTableTrak: Int { fatalError() }
public var kCTFontTableVDMX: Int { fatalError() }
public var kCTFontTableVORG: Int { fatalError() }
public var kCTFontTableVVAR: Int { fatalError() }
public var kCTFontTableVhea: Int { fatalError() }
public var kCTFontTableVmtx: Int { fatalError() }
public var kCTFontTableXref: Int { fatalError() }
public var kCTFontTableZapf: Int { fatalError() }
public var kCTFontTrademarkNameKey: CFString { fatalError() }
public var kCTFontTraitsAttribute: CFString { fatalError() }
public var kCTFontURLAttribute: CFString { fatalError() }
public var kCTFontUniqueNameKey: CFString { fatalError() }
public var kCTFontVariationAttribute: CFString { fatalError() }
public var kCTFontVariationAxesAttribute: CFString { fatalError() }
public var kCTFontVariationAxisDefaultValueKey: CFString { fatalError() }
public var kCTFontVariationAxisHiddenKey: CFString { fatalError() }
public var kCTFontVariationAxisIdentifierKey: CFString { fatalError() }
public var kCTFontVariationAxisMaximumValueKey: CFString { fatalError() }
public var kCTFontVariationAxisMinimumValueKey: CFString { fatalError() }
public var kCTFontVariationAxisNameKey: CFString { fatalError() }
public var kCTFontVendorURLNameKey: CFString { fatalError() }
public var kCTFontVersionNameKey: CFString { fatalError() }
public var kCTFontWeightTrait: CFString { fatalError() }
public var kCTFontWidthTrait: CFString { fatalError() }
public var kCTForegroundColorAttributeName: CFString { fatalError() }
public var kCTForegroundColorFromContextAttributeName: CFString { fatalError() }
public var kCTFrameClippingPathsAttributeName: CFString { fatalError() }
public var kCTFramePathClippingPathAttributeName: CFString { fatalError() }
public var kCTFramePathFillRuleAttributeName: CFString { fatalError() }
public var kCTFramePathWidthAttributeName: CFString { fatalError() }
public var kCTFrameProgressionAttributeName: CFString { fatalError() }
public var kCTGlyphInfoAttributeName: CFString { fatalError() }
public var kCTHorizontalInVerticalFormsAttributeName: CFString { fatalError() }
public var kCTKernAttributeName: CFString { fatalError() }
public var kCTLanguageAttributeName: CFString { fatalError() }
public var kCTLigatureAttributeName: CFString { fatalError() }
public var kCTParagraphStyleAttributeName: CFString { fatalError() }
public var kCTRubyAnnotationAttributeName: CFString { fatalError() }
public var kCTRubyAnnotationScaleToFitAttributeName: CFString { fatalError() }
public var kCTRubyAnnotationSizeFactorAttributeName: CFString { fatalError() }
public var kCTRunDelegateAttributeName: CFString { fatalError() }
public var kCTRunDelegateCurrentVersion: Int { fatalError() }
public var kCTRunDelegateVersion1: Int { fatalError() }
public var kCTStrokeColorAttributeName: CFString { fatalError() }
public var kCTStrokeWidthAttributeName: CFString { fatalError() }
public var kCTSuperscriptAttributeName: CFString { fatalError() }
public var kCTTabColumnTerminatorsAttributeName: CFString { fatalError() }
public var kCTTrackingAttributeName: CFString { fatalError() }
public var kCTTypesetterOptionAllowUnboundedLayout: CFString { fatalError() }
public var kCTTypesetterOptionForcedEmbeddingLevel: CFString { fatalError() }
public var kCTUnderlineColorAttributeName: CFString { fatalError() }
public var kCTUnderlineStyleAttributeName: CFString { fatalError() }
public var kCTVersionNumber10_10: Int32 { fatalError() }
public var kCTVersionNumber10_11: Int32 { fatalError() }
public var kCTVersionNumber10_12: Int32 { fatalError() }
public var kCTVersionNumber10_13: Int32 { fatalError() }
public var kCTVersionNumber10_14: Int32 { fatalError() }
public var kCTVersionNumber10_15: Int32 { fatalError() }
public var kCTVersionNumber10_5: Int32 { fatalError() }
public var kCTVersionNumber10_5_2: Int32 { fatalError() }
public var kCTVersionNumber10_5_3: Int32 { fatalError() }
public var kCTVersionNumber10_5_5: Int32 { fatalError() }
public var kCTVersionNumber10_6: Int32 { fatalError() }
public var kCTVersionNumber10_7: Int32 { fatalError() }
public var kCTVersionNumber10_8: Int32 { fatalError() }
public var kCTVersionNumber10_9: Int32 { fatalError() }
public var kCTVersionNumber11_0: Int32 { fatalError() }
public var kCTVerticalFormsAttributeName: CFString { fatalError() }
public var kCTWritingDirectionAttributeName: CFString { fatalError() }
public var kCTWritingDirectionEmbedding: Int { fatalError() }
public var kCTWritingDirectionOverride: Int { fatalError() }
public var kCanonicalCompositionOffSelector: Int { fatalError() }
public var kCanonicalCompositionOnSelector: Int { fatalError() }
public var kCaseSensitiveLayoutOffSelector: Int { fatalError() }
public var kCaseSensitiveLayoutOnSelector: Int { fatalError() }
public var kCaseSensitiveLayoutType: Int { fatalError() }
public var kCaseSensitiveSpacingOffSelector: Int { fatalError() }
public var kCaseSensitiveSpacingOnSelector: Int { fatalError() }
public var kCharacterAlternativesType: Int { fatalError() }
public var kCharacterShapeType: Int { fatalError() }
public var kCircleAnnotationSelector: Int { fatalError() }
public var kCommonLigaturesOffSelector: Int { fatalError() }
public var kCommonLigaturesOnSelector: Int { fatalError() }
public var kCompatibilityCompositionOffSelector: Int { fatalError() }
public var kCompatibilityCompositionOnSelector: Int { fatalError() }
public var kContextualAlternatesOffSelector: Int { fatalError() }
public var kContextualAlternatesOnSelector: Int { fatalError() }
public var kContextualAlternatesType: Int { fatalError() }
public var kContextualLigaturesOffSelector: Int { fatalError() }
public var kContextualLigaturesOnSelector: Int { fatalError() }
public var kContextualSwashAlternatesOffSelector: Int { fatalError() }
public var kContextualSwashAlternatesOnSelector: Int { fatalError() }
public var kCursiveConnectionType: Int { fatalError() }
public var kCursiveSelector: Int { fatalError() }
public var kDecomposeDiacriticsSelector: Int { fatalError() }
public var kDecorativeBordersSelector: Int { fatalError() }
public var kDefaultCJKRomanSelector: Int { fatalError() }
public var kDefaultLowerCaseSelector: Int { fatalError() }
public var kDefaultUpperCaseSelector: Int { fatalError() }
public var kDesignComplexityType: Int { fatalError() }
public var kDesignLevel1Selector: Int { fatalError() }
public var kDesignLevel2Selector: Int { fatalError() }
public var kDesignLevel3Selector: Int { fatalError() }
public var kDesignLevel4Selector: Int { fatalError() }
public var kDesignLevel5Selector: Int { fatalError() }
public var kDiacriticsType: Int { fatalError() }
public var kDiagonalFractionsSelector: Int { fatalError() }
public var kDiamondAnnotationSelector: Int { fatalError() }
public var kDingbatsSelector: Int { fatalError() }
public var kDiphthongLigaturesOffSelector: Int { fatalError() }
public var kDiphthongLigaturesOnSelector: Int { fatalError() }
public var kDisplayTextSelector: Int { fatalError() }
public var kEngravedTextSelector: Int { fatalError() }
public var kExpertCharactersSelector: Int { fatalError() }
public var kExponentsOffSelector: Int { fatalError() }
public var kExponentsOnSelector: Int { fatalError() }
public var kFleuronsSelector: Int { fatalError() }
public var kFontAlbanianLanguage: Int { fatalError() }
public var kFontAmharicLanguage: Int { fatalError() }
public var kFontAmharicScript: Int { fatalError() }
public var kFontArabicLanguage: Int { fatalError() }
public var kFontArabicScript: Int { fatalError() }
public var kFontArmenianLanguage: Int { fatalError() }
public var kFontArmenianScript: Int { fatalError() }
public var kFontAssameseLanguage: Int { fatalError() }
public var kFontAymaraLanguage: Int { fatalError() }
public var kFontAzerbaijanArLanguage: Int { fatalError() }
public var kFontAzerbaijaniLanguage: Int { fatalError() }
public var kFontBasqueLanguage: Int { fatalError() }
public var kFontBengaliLanguage: Int { fatalError() }
public var kFontBengaliScript: Int { fatalError() }
public var kFontBulgarianLanguage: Int { fatalError() }
public var kFontBurmeseLanguage: Int { fatalError() }
public var kFontBurmeseScript: Int { fatalError() }
public var kFontByelorussianLanguage: Int { fatalError() }
public var kFontCatalanLanguage: Int { fatalError() }
public var kFontChewaLanguage: Int { fatalError() }
public var kFontChineseScript: Int { fatalError() }
public var kFontCopyrightName: Int { fatalError() }
public var kFontCroatianLanguage: Int { fatalError() }
public var kFontCustom16BitScript: Int { fatalError() }
public var kFontCustom816BitScript: Int { fatalError() }
public var kFontCustom8BitScript: Int { fatalError() }
public var kFontCustomPlatform: Int { fatalError() }
public var kFontCyrillicScript: Int { fatalError() }
public var kFontCzechLanguage: Int { fatalError() }
public var kFontDanishLanguage: Int { fatalError() }
public var kFontDescriptionName: Int { fatalError() }
public var kFontDesignerName: Int { fatalError() }
public var kFontDesignerURLName: Int { fatalError() }
public var kFontDevanagariScript: Int { fatalError() }
public var kFontDutchLanguage: Int { fatalError() }
public var kFontDzongkhaLanguage: Int { fatalError() }
public var kFontEastEuropeanRomanScript: Int { fatalError() }
public var kFontEnglishLanguage: Int { fatalError() }
public var kFontEsperantoLanguage: Int { fatalError() }
public var kFontEstonianLanguage: Int { fatalError() }
public var kFontEthiopicScript: Int { fatalError() }
public var kFontExtendedArabicScript: Int { fatalError() }
public var kFontFaeroeseLanguage: Int { fatalError() }
public var kFontFamilyName: Int { fatalError() }
public var kFontFarsiLanguage: Int { fatalError() }
public var kFontFinnishLanguage: Int { fatalError() }
public var kFontFlemishLanguage: Int { fatalError() }
public var kFontFrenchLanguage: Int { fatalError() }
public var kFontFullName: Int { fatalError() }
public var kFontGallaLanguage: Int { fatalError() }
public var kFontGeezScript: Int { fatalError() }
public var kFontGeorgianLanguage: Int { fatalError() }
public var kFontGeorgianScript: Int { fatalError() }
public var kFontGermanLanguage: Int { fatalError() }
public var kFontGreekLanguage: Int { fatalError() }
public var kFontGreekScript: Int { fatalError() }
public var kFontGuaraniLanguage: Int { fatalError() }
public var kFontGujaratiLanguage: Int { fatalError() }
public var kFontGujaratiScript: Int { fatalError() }
public var kFontGurmukhiScript: Int { fatalError() }
public var kFontHebrewLanguage: Int { fatalError() }
public var kFontHebrewScript: Int { fatalError() }
public var kFontHindiLanguage: Int { fatalError() }
public var kFontHungarianLanguage: Int { fatalError() }
public var kFontISO10646_1993Semantics: Int { fatalError() }
public var kFontIcelandicLanguage: Int { fatalError() }
public var kFontIndonesianLanguage: Int { fatalError() }
public var kFontIrishLanguage: Int { fatalError() }
public var kFontItalianLanguage: Int { fatalError() }
public var kFontJapaneseLanguage: Int { fatalError() }
public var kFontJapaneseScript: Int { fatalError() }
public var kFontJavaneseRomLanguage: Int { fatalError() }
public var kFontKannadaLanguage: Int { fatalError() }
public var kFontKannadaScript: Int { fatalError() }
public var kFontKashmiriLanguage: Int { fatalError() }
public var kFontKazakhLanguage: Int { fatalError() }
public var kFontKhmerLanguage: Int { fatalError() }
public var kFontKhmerScript: Int { fatalError() }
public var kFontKirghizLanguage: Int { fatalError() }
public var kFontKoreanLanguage: Int { fatalError() }
public var kFontKoreanScript: Int { fatalError() }
public var kFontKurdishLanguage: Int { fatalError() }
public var kFontLaoLanguage: Int { fatalError() }
public var kFontLaotianScript: Int { fatalError() }
public var kFontLappishLanguage: Int { fatalError() }
public var kFontLastReservedName: Int { fatalError() }
public var kFontLatinLanguage: Int { fatalError() }
public var kFontLatvianLanguage: Int { fatalError() }
public var kFontLettishLanguage: Int { fatalError() }
public var kFontLicenseDescriptionName: Int { fatalError() }
public var kFontLicenseInfoURLName: Int { fatalError() }
public var kFontLithuanianLanguage: Int { fatalError() }
public var kFontMacCompatibleFullName: Int { fatalError() }
public var kFontMacedonianLanguage: Int { fatalError() }
public var kFontMacintoshPlatform: Int { fatalError() }
public var kFontMalagasyLanguage: Int { fatalError() }
public var kFontMalayArabicLanguage: Int { fatalError() }
public var kFontMalayRomanLanguage: Int { fatalError() }
public var kFontMalayalamLanguage: Int { fatalError() }
public var kFontMalayalamScript: Int { fatalError() }
public var kFontMalteseLanguage: Int { fatalError() }
public var kFontManufacturerName: Int { fatalError() }
public var kFontMarathiLanguage: Int { fatalError() }
public var kFontMicrosoftPlatform: Int { fatalError() }
public var kFontMicrosoftStandardScript: Int { fatalError() }
public var kFontMicrosoftSymbolScript: Int { fatalError() }
public var kFontMicrosoftUCS4Script: Int { fatalError() }
public var kFontMoldavianLanguage: Int { fatalError() }
public var kFontMongolianCyrLanguage: Int { fatalError() }
public var kFontMongolianLanguage: Int { fatalError() }
public var kFontMongolianScript: Int { fatalError() }
public var kFontNepaliLanguage: Int { fatalError() }
public var kFontNoLanguageCode: UInt32 { fatalError() }
public var kFontNoNameCode: UInt32 { fatalError() }
public var kFontNoPlatformCode: UInt32 { fatalError() }
public var kFontNoScriptCode: UInt32 { fatalError() }
public var kFontNorwegianLanguage: Int { fatalError() }
public var kFontOriyaLanguage: Int { fatalError() }
public var kFontOriyaScript: Int { fatalError() }
public var kFontOromoLanguage: Int { fatalError() }
public var kFontPashtoLanguage: Int { fatalError() }
public var kFontPersianLanguage: Int { fatalError() }
public var kFontPolishLanguage: Int { fatalError() }
public var kFontPortugueseLanguage: Int { fatalError() }
public var kFontPostScriptCIDName: Int { fatalError() }
public var kFontPostscriptName: Int { fatalError() }
public var kFontPreferredFamilyName: Int { fatalError() }
public var kFontPreferredSubfamilyName: Int { fatalError() }
public var kFontPunjabiLanguage: Int { fatalError() }
public var kFontQuechuaLanguage: Int { fatalError() }
public var kFontRSymbolScript: Int { fatalError() }
public var kFontReservedPlatform: Int { fatalError() }
public var kFontRomanScript: Int { fatalError() }
public var kFontRomanianLanguage: Int { fatalError() }
public var kFontRuandaLanguage: Int { fatalError() }
public var kFontRundiLanguage: Int { fatalError() }
public var kFontRussian: Int { fatalError() }
public var kFontRussianLanguage: Int { fatalError() }
public var kFontSaamiskLanguage: Int { fatalError() }
public var kFontSampleTextName: Int { fatalError() }
public var kFontSanskritLanguage: Int { fatalError() }
public var kFontSerbianLanguage: Int { fatalError() }
public var kFontSimpChineseLanguage: Int { fatalError() }
public var kFontSimpleChineseScript: Int { fatalError() }
public var kFontSindhiLanguage: Int { fatalError() }
public var kFontSindhiScript: Int { fatalError() }
public var kFontSinhaleseLanguage: Int { fatalError() }
public var kFontSinhaleseScript: Int { fatalError() }
public var kFontSlavicScript: Int { fatalError() }
public var kFontSlovakLanguage: Int { fatalError() }
public var kFontSlovenianLanguage: Int { fatalError() }
public var kFontSomaliLanguage: Int { fatalError() }
public var kFontSpanishLanguage: Int { fatalError() }
public var kFontStyleName: Int { fatalError() }
public var kFontSundaneseRomLanguage: Int { fatalError() }
public var kFontSwahiliLanguage: Int { fatalError() }
public var kFontSwedishLanguage: Int { fatalError() }
public var kFontTagalogLanguage: Int { fatalError() }
public var kFontTajikiLanguage: Int { fatalError() }
public var kFontTamilLanguage: Int { fatalError() }
public var kFontTamilScript: Int { fatalError() }
public var kFontTatarLanguage: Int { fatalError() }
public var kFontTeluguLanguage: Int { fatalError() }
public var kFontTeluguScript: Int { fatalError() }
public var kFontThaiLanguage: Int { fatalError() }
public var kFontThaiScript: Int { fatalError() }
public var kFontTibetanLanguage: Int { fatalError() }
public var kFontTibetanScript: Int { fatalError() }
public var kFontTigrinyaLanguage: Int { fatalError() }
public var kFontTradChineseLanguage: Int { fatalError() }
public var kFontTrademarkName: Int { fatalError() }
public var kFontTraditionalChineseScript: Int { fatalError() }
public var kFontTurkishLanguage: Int { fatalError() }
public var kFontTurkmenLanguage: Int { fatalError() }
public var kFontUighurLanguage: Int { fatalError() }
public var kFontUkrainianLanguage: Int { fatalError() }
public var kFontUnicodeDefaultSemantics: Int { fatalError() }
public var kFontUnicodePlatform: Int { fatalError() }
public var kFontUnicodeV1_1Semantics: Int { fatalError() }
public var kFontUnicodeV2_0BMPOnlySemantics: Int { fatalError() }
public var kFontUnicodeV2_0FullCoverageSemantics: Int { fatalError() }
public var kFontUnicodeV4_0VariationSequenceSemantics: Int { fatalError() }
public var kFontUnicode_FullRepertoire: Int { fatalError() }
public var kFontUninterpretedScript: Int { fatalError() }
public var kFontUniqueName: Int { fatalError() }
public var kFontUrduLanguage: Int { fatalError() }
public var kFontUzbekLanguage: Int { fatalError() }
public var kFontVendorURLName: Int { fatalError() }
public var kFontVersionName: Int { fatalError() }
public var kFontVietnameseLanguage: Int { fatalError() }
public var kFontVietnameseScript: Int { fatalError() }
public var kFontWelshLanguage: Int { fatalError() }
public var kFontYiddishLanguage: Int { fatalError() }
public var kFormInterrobangOffSelector: Int { fatalError() }
public var kFormInterrobangOnSelector: Int { fatalError() }
public var kFractionsType: Int { fatalError() }
public var kFullWidthCJKRomanSelector: Int { fatalError() }
public var kFullWidthIdeographsSelector: Int { fatalError() }
public var kFullWidthKanaSelector: Int { fatalError() }
public var kHalfWidthCJKRomanSelector: Int { fatalError() }
public var kHalfWidthIdeographsSelector: Int { fatalError() }
public var kHalfWidthTextSelector: Int { fatalError() }
public var kHanjaToHangulAltOneSelector: Int { fatalError() }
public var kHanjaToHangulAltThreeSelector: Int { fatalError() }
public var kHanjaToHangulAltTwoSelector: Int { fatalError() }
public var kHanjaToHangulSelector: Int { fatalError() }
public var kHideDiacriticsSelector: Int { fatalError() }
public var kHiraganaToKatakanaSelector: Int { fatalError() }
public var kHistoricalLigaturesOffSelector: Int { fatalError() }
public var kHistoricalLigaturesOnSelector: Int { fatalError() }
public var kHojoCharactersSelector: Int { fatalError() }
public var kHyphenToEnDashOffSelector: Int { fatalError() }
public var kHyphenToEnDashOnSelector: Int { fatalError() }
public var kHyphenToMinusOffSelector: Int { fatalError() }
public var kHyphenToMinusOnSelector: Int { fatalError() }
public var kHyphensToEmDashOffSelector: Int { fatalError() }
public var kHyphensToEmDashOnSelector: Int { fatalError() }
public var kIdeographicAltFiveSelector: Int { fatalError() }
public var kIdeographicAltFourSelector: Int { fatalError() }
public var kIdeographicAltOneSelector: Int { fatalError() }
public var kIdeographicAltThreeSelector: Int { fatalError() }
public var kIdeographicAltTwoSelector: Int { fatalError() }
public var kIdeographicAlternativesType: Int { fatalError() }
public var kIdeographicSpacingType: Int { fatalError() }
public var kIlluminatedCapsSelector: Int { fatalError() }
public var kInequalityLigaturesOffSelector: Int { fatalError() }
public var kInequalityLigaturesOnSelector: Int { fatalError() }
public var kInferiorsSelector: Int { fatalError() }
public var kInitialCapsAndSmallCapsSelector: Int { fatalError() }
public var kInitialCapsSelector: Int { fatalError() }
public var kInternationalSymbolsSelector: Int { fatalError() }
public var kInvertedBoxAnnotationSelector: Int { fatalError() }
public var kInvertedCircleAnnotationSelector: Int { fatalError() }
public var kInvertedRoundedBoxAnnotationSelector: Int { fatalError() }
public var kItalicCJKRomanType: Int { fatalError() }
public var kJIS1978CharactersSelector: Int { fatalError() }
public var kJIS1983CharactersSelector: Int { fatalError() }
public var kJIS1990CharactersSelector: Int { fatalError() }
public var kJIS2004CharactersSelector: Int { fatalError() }
public var kJUSTCurrentVersion: Int { fatalError() }
public var kJUSTKashidaPriority: Int { fatalError() }
public var kJUSTLetterPriority: Int { fatalError() }
public var kJUSTNullPriority: Int { fatalError() }
public var kJUSTOverrideLimits: Int { fatalError() }
public var kJUSTOverridePriority: Int { fatalError() }
public var kJUSTOverrideUnlimited: Int { fatalError() }
public var kJUSTPriorityCount: Int { fatalError() }
public var kJUSTPriorityMask: Int { fatalError() }
public var kJUSTSpacePriority: Int { fatalError() }
public var kJUSTStandardFormat: Int { fatalError() }
public var kJUSTTag: Int { fatalError() }
public var kJUSTUnlimited: Int { fatalError() }
public var kJUSTnoGlyphcode: Int { fatalError() }
public var kJUSTpcConditionalAddAction: Int { fatalError() }
public var kJUSTpcDecompositionAction: Int { fatalError() }
public var kJUSTpcDuctilityAction: Int { fatalError() }
public var kJUSTpcGlyphRepeatAddAction: Int { fatalError() }
public var kJUSTpcGlyphStretchAction: Int { fatalError() }
public var kJUSTpcUnconditionalAddAction: Int { fatalError() }
public var kKERNCrossStream: Int { fatalError() }
public var kKERNCrossStreamResetNote: Int { fatalError() }
public var kKERNCurrentVersion: Int { fatalError() }
public var kKERNFormatMask: Int { fatalError() }
public var kKERNIndexArray: Int { fatalError() }
public var kKERNLineEndKerning: Int { fatalError() }
public var kKERNLineStart: Int { fatalError() }
public var kKERNNoCrossKerning: Int { fatalError() }
public var kKERNNoStakeNote: Int { fatalError() }
public var kKERNNotApplied: Int { fatalError() }
public var kKERNNotesRequested: Int { fatalError() }
public var kKERNOrderedList: Int { fatalError() }
public var kKERNResetCrossStream: Int { fatalError() }
public var kKERNSimpleArray: Int { fatalError() }
public var kKERNStateTable: Int { fatalError() }
public var kKERNTag: Int { fatalError() }
public var kKERNUnusedBits: Int { fatalError() }
public var kKERNVariation: Int { fatalError() }
public var kKERNVertical: Int { fatalError() }
public var kKERXActionOffsetMask: UInt32 { fatalError() }
public var kKERXActionTypeAnchorPoints: UInt32 { fatalError() }
public var kKERXActionTypeControlPoints: UInt32 { fatalError() }
public var kKERXActionTypeCoordinates: UInt32 { fatalError() }
public var kKERXActionTypeMask: UInt32 { fatalError() }
public var kKERXControlPoint: Int { fatalError() }
public var kKERXCrossStream: Int { fatalError() }
public var kKERXCrossStreamResetNote: Int { fatalError() }
public var kKERXCurrentVersion: Int { fatalError() }
public var kKERXDescending: Int { fatalError() }
public var kKERXFormatMask: Int { fatalError() }
public var kKERXIndexArray: Int { fatalError() }
public var kKERXLineEndKerning: Int { fatalError() }
public var kKERXLineStart: Int { fatalError() }
public var kKERXNoCrossKerning: Int { fatalError() }
public var kKERXNoStakeNote: Int { fatalError() }
public var kKERXNotApplied: Int { fatalError() }
public var kKERXNotesRequested: Int { fatalError() }
public var kKERXOrderedList: Int { fatalError() }
public var kKERXResetCrossStream: Int { fatalError() }
public var kKERXSimpleArray: Int { fatalError() }
public var kKERXStateTable: Int { fatalError() }
public var kKERXTag: Int { fatalError() }
public var kKERXUnusedBits: Int { fatalError() }
public var kKERXUnusedFlags: UInt32 { fatalError() }
public var kKERXValuesAreLong: Int { fatalError() }
public var kKERXVariation: Int { fatalError() }
public var kKERXVertical: Int { fatalError() }
public var kKanaSpacingType: Int { fatalError() }
public var kKanaToRomanizationSelector: Int { fatalError() }
public var kKatakanaToHiraganaSelector: Int { fatalError() }
public var kLCARCtlPointFormat: Int { fatalError() }
public var kLCARCurrentVersion: Int { fatalError() }
public var kLCARLinearFormat: Int { fatalError() }
public var kLCARTag: Int { fatalError() }
public var kLTAGCurrentVersion: Int { fatalError() }
public var kLanguageTagType: Int { fatalError() }
public var kLastFeatureType: Int { fatalError() }
public var kLetterCaseType: Int { fatalError() }
public var kLigaturesType: Int { fatalError() }
public var kLineFinalSwashesOffSelector: Int { fatalError() }
public var kLineFinalSwashesOnSelector: Int { fatalError() }
public var kLineInitialSwashesOffSelector: Int { fatalError() }
public var kLineInitialSwashesOnSelector: Int { fatalError() }
public var kLinguisticRearrangementOffSelector: Int { fatalError() }
public var kLinguisticRearrangementOnSelector: Int { fatalError() }
public var kLinguisticRearrangementType: Int { fatalError() }
public var kLogosOffSelector: Int { fatalError() }
public var kLogosOnSelector: Int { fatalError() }
public var kLowerCaseNumbersSelector: Int { fatalError() }
public var kLowerCasePetiteCapsSelector: Int { fatalError() }
public var kLowerCaseSmallCapsSelector: Int { fatalError() }
public var kLowerCaseType: Int { fatalError() }
public var kMORTContextualType: Int { fatalError() }
public var kMORTCoverDescending: Int { fatalError() }
public var kMORTCoverIgnoreVertical: Int { fatalError() }
public var kMORTCoverTypeMask: Int { fatalError() }
public var kMORTCoverVertical: Int { fatalError() }
public var kMORTCurrInsertBefore: Int { fatalError() }
public var kMORTCurrInsertCountMask: Int { fatalError() }
public var kMORTCurrInsertCountShift: Int { fatalError() }
public var kMORTCurrInsertKashidaLike: Int { fatalError() }
public var kMORTCurrJustTableCountMask: Int { fatalError() }
public var kMORTCurrJustTableCountShift: Int { fatalError() }
public var kMORTCurrentVersion: Int { fatalError() }
public var kMORTDoInsertionsBefore: Int { fatalError() }
public var kMORTInsertionType: Int { fatalError() }
public var kMORTInsertionsCountMask: Int { fatalError() }
public var kMORTIsSplitVowelPiece: Int { fatalError() }
public var kMORTLigFormOffsetMask: Int { fatalError() }
public var kMORTLigFormOffsetShift: Int { fatalError() }
public var kMORTLigLastAction: Int { fatalError() }
public var kMORTLigStoreLigature: Int { fatalError() }
public var kMORTLigatureType: Int { fatalError() }
public var kMORTMarkInsertBefore: Int { fatalError() }
public var kMORTMarkInsertCountMask: Int { fatalError() }
public var kMORTMarkInsertCountShift: Int { fatalError() }
public var kMORTMarkInsertKashidaLike: Int { fatalError() }
public var kMORTMarkJustTableCountMask: Int { fatalError() }
public var kMORTMarkJustTableCountShift: Int { fatalError() }
public var kMORTRearrangementType: Int { fatalError() }
public var kMORTSwashType: Int { fatalError() }
public var kMORTTag: Int { fatalError() }
public var kMORTraCDx: Int { fatalError() }
public var kMORTraCDxA: Int { fatalError() }
public var kMORTraCDxAB: Int { fatalError() }
public var kMORTraCDxBA: Int { fatalError() }
public var kMORTraDCx: Int { fatalError() }
public var kMORTraDCxA: Int { fatalError() }
public var kMORTraDCxAB: Int { fatalError() }
public var kMORTraDCxBA: Int { fatalError() }
public var kMORTraDx: Int { fatalError() }
public var kMORTraDxA: Int { fatalError() }
public var kMORTraDxAB: Int { fatalError() }
public var kMORTraDxBA: Int { fatalError() }
public var kMORTraNoAction: Int { fatalError() }
public var kMORTraxA: Int { fatalError() }
public var kMORTraxAB: Int { fatalError() }
public var kMORTraxBA: Int { fatalError() }
public var kMORXCoverDescending: Int { fatalError() }
public var kMORXCoverIgnoreVertical: Int { fatalError() }
public var kMORXCoverLogicalOrder: Int { fatalError() }
public var kMORXCoverTypeMask: Int { fatalError() }
public var kMORXCoverVertical: Int { fatalError() }
public var kMORXCurrentVersion: Int { fatalError() }
public var kMORXTag: Int { fatalError() }
public var kMathSymbolsSelector: Int { fatalError() }
public var kMathematicalExtrasType: Int { fatalError() }
public var kMathematicalGreekOffSelector: Int { fatalError() }
public var kMathematicalGreekOnSelector: Int { fatalError() }
public var kMonospacedNumbersSelector: Int { fatalError() }
public var kMonospacedTextSelector: Int { fatalError() }
public var kNLCCharactersSelector: Int { fatalError() }
public var kNoAlternatesSelector: Int { fatalError() }
public var kNoAnnotationSelector: Int { fatalError() }
public var kNoCJKItalicRomanSelector: Int { fatalError() }
public var kNoCJKSymbolAlternativesSelector: Int { fatalError() }
public var kNoFractionsSelector: Int { fatalError() }
public var kNoIdeographicAlternativesSelector: Int { fatalError() }
public var kNoOrnamentsSelector: Int { fatalError() }
public var kNoRubyKanaSelector: Int { fatalError() }
public var kNoStyleOptionsSelector: Int { fatalError() }
public var kNoStylisticAlternatesSelector: Int { fatalError() }
public var kNoTransliterationSelector: Int { fatalError() }
public var kNonFinalSwashesOffSelector: Int { fatalError() }
public var kNonFinalSwashesOnSelector: Int { fatalError() }
public var kNormalPositionSelector: Int { fatalError() }
public var kNumberCaseType: Int { fatalError() }
public var kNumberSpacingType: Int { fatalError() }
public var kOPBDControlPointFormat: Int { fatalError() }
public var kOPBDCurrentVersion: Int { fatalError() }
public var kOPBDDistanceFormat: Int { fatalError() }
public var kOPBDTag: Int { fatalError() }
public var kOrdinalsSelector: Int { fatalError() }
public var kOrnamentSetsType: Int { fatalError() }
public var kOverlappingCharactersType: Int { fatalError() }
public var kPROPALDirectionClass: Int { fatalError() }
public var kPROPANDirectionClass: Int { fatalError() }
public var kPROPBNDirectionClass: Int { fatalError() }
public var kPROPCSDirectionClass: Int { fatalError() }
public var kPROPCanHangLTMask: Int { fatalError() }
public var kPROPCanHangRBMask: Int { fatalError() }
public var kPROPCurrentVersion: Int { fatalError() }
public var kPROPDirectionMask: Int { fatalError() }
public var kPROPENDirectionClass: Int { fatalError() }
public var kPROPESDirectionClass: Int { fatalError() }
public var kPROPETDirectionClass: Int { fatalError() }
public var kPROPIsFloaterMask: Int { fatalError() }
public var kPROPLDirectionClass: Int { fatalError() }
public var kPROPLREDirectionClass: Int { fatalError() }
public var kPROPLRODirectionClass: Int { fatalError() }
public var kPROPNSMDirectionClass: Int { fatalError() }
public var kPROPNumDirectionClasses: Int { fatalError() }
public var kPROPONDirectionClass: Int { fatalError() }
public var kPROPPDFDirectionClass: Int { fatalError() }
public var kPROPPSDirectionClass: Int { fatalError() }
public var kPROPPairOffsetMask: Int { fatalError() }
public var kPROPPairOffsetShift: Int { fatalError() }
public var kPROPPairOffsetSign: Int { fatalError() }
public var kPROPRDirectionClass: Int { fatalError() }
public var kPROPRLEDirectionClass: Int { fatalError() }
public var kPROPRLODirectionClass: Int { fatalError() }
public var kPROPRightConnectMask: Int { fatalError() }
public var kPROPSDirectionClass: Int { fatalError() }
public var kPROPSENDirectionClass: Int { fatalError() }
public var kPROPTag: Int { fatalError() }
public var kPROPUseRLPairMask: Int { fatalError() }
public var kPROPWSDirectionClass: Int { fatalError() }
public var kPROPZeroReserved: Int { fatalError() }
public var kParenthesisAnnotationSelector: Int { fatalError() }
public var kPartiallyConnectedSelector: Int { fatalError() }
public var kPeriodAnnotationSelector: Int { fatalError() }
public var kPeriodsToEllipsisOffSelector: Int { fatalError() }
public var kPeriodsToEllipsisOnSelector: Int { fatalError() }
public var kPiCharactersSelector: Int { fatalError() }
public var kPreventOverlapOffSelector: Int { fatalError() }
public var kPreventOverlapOnSelector: Int { fatalError() }
public var kProportionalCJKRomanSelector: Int { fatalError() }
public var kProportionalIdeographsSelector: Int { fatalError() }
public var kProportionalKanaSelector: Int { fatalError() }
public var kProportionalNumbersSelector: Int { fatalError() }
public var kProportionalTextSelector: Int { fatalError() }
public var kQuarterWidthNumbersSelector: Int { fatalError() }
public var kQuarterWidthTextSelector: Int { fatalError() }
public var kRareLigaturesOffSelector: Int { fatalError() }
public var kRareLigaturesOnSelector: Int { fatalError() }
public var kRebusPicturesOffSelector: Int { fatalError() }
public var kRebusPicturesOnSelector: Int { fatalError() }
public var kRequiredLigaturesOffSelector: Int { fatalError() }
public var kRequiredLigaturesOnSelector: Int { fatalError() }
public var kRomanNumeralAnnotationSelector: Int { fatalError() }
public var kRomanizationToHiraganaSelector: Int { fatalError() }
public var kRomanizationToKatakanaSelector: Int { fatalError() }
public var kRoundedBoxAnnotationSelector: Int { fatalError() }
public var kRubyKanaOffSelector: Int { fatalError() }
public var kRubyKanaOnSelector: Int { fatalError() }
public var kRubyKanaSelector: Int { fatalError() }
public var kRubyKanaType: Int { fatalError() }
public var kSFNTLookupSegmentArray: Int { fatalError() }
public var kSFNTLookupSegmentSingle: Int { fatalError() }
public var kSFNTLookupSimpleArray: Int { fatalError() }
public var kSFNTLookupSingleTable: Int { fatalError() }
public var kSFNTLookupTrimmedArray: Int { fatalError() }
public var kSFNTLookupVector: Int { fatalError() }
public var kSTClassDeletedGlyph: Int { fatalError() }
public var kSTClassEndOfLine: Int { fatalError() }
public var kSTClassEndOfText: Int { fatalError() }
public var kSTClassOutOfBounds: Int { fatalError() }
public var kSTKCrossStreamReset: Int { fatalError() }
public var kSTLigActionMask: Int { fatalError() }
public var kSTMarkEnd: Int { fatalError() }
public var kSTNoAdvance: Int { fatalError() }
public var kSTRearrVerbMask: Int { fatalError() }
public var kSTSetMark: Int { fatalError() }
public var kSTXHasLigAction: Int { fatalError() }
public var kScientificInferiorsSelector: Int { fatalError() }
public var kShowDiacriticsSelector: Int { fatalError() }
public var kSimplifiedCharactersSelector: Int { fatalError() }
public var kSlashToDivideOffSelector: Int { fatalError() }
public var kSlashToDivideOnSelector: Int { fatalError() }
public var kSlashedZeroOffSelector: Int { fatalError() }
public var kSlashedZeroOnSelector: Int { fatalError() }
public var kSmallCapsSelector: Int { fatalError() }
public var kSmartQuotesOffSelector: Int { fatalError() }
public var kSmartQuotesOnSelector: Int { fatalError() }
public var kSmartSwashType: Int { fatalError() }
public var kSquaredLigaturesOffSelector: Int { fatalError() }
public var kSquaredLigaturesOnSelector: Int { fatalError() }
public var kStyleOptionsType: Int { fatalError() }
public var kStylisticAltEightOffSelector: Int { fatalError() }
public var kStylisticAltEightOnSelector: Int { fatalError() }
public var kStylisticAltEighteenOffSelector: Int { fatalError() }
public var kStylisticAltEighteenOnSelector: Int { fatalError() }
public var kStylisticAltElevenOffSelector: Int { fatalError() }
public var kStylisticAltElevenOnSelector: Int { fatalError() }
public var kStylisticAltFifteenOffSelector: Int { fatalError() }
public var kStylisticAltFifteenOnSelector: Int { fatalError() }
public var kStylisticAltFiveOffSelector: Int { fatalError() }
public var kStylisticAltFiveOnSelector: Int { fatalError() }
public var kStylisticAltFourOffSelector: Int { fatalError() }
public var kStylisticAltFourOnSelector: Int { fatalError() }
public var kStylisticAltFourteenOffSelector: Int { fatalError() }
public var kStylisticAltFourteenOnSelector: Int { fatalError() }
public var kStylisticAltNineOffSelector: Int { fatalError() }
public var kStylisticAltNineOnSelector: Int { fatalError() }
public var kStylisticAltNineteenOffSelector: Int { fatalError() }
public var kStylisticAltNineteenOnSelector: Int { fatalError() }
public var kStylisticAltOneOffSelector: Int { fatalError() }
public var kStylisticAltOneOnSelector: Int { fatalError() }
public var kStylisticAltSevenOffSelector: Int { fatalError() }
public var kStylisticAltSevenOnSelector: Int { fatalError() }
public var kStylisticAltSeventeenOffSelector: Int { fatalError() }
public var kStylisticAltSeventeenOnSelector: Int { fatalError() }
public var kStylisticAltSixOffSelector: Int { fatalError() }
public var kStylisticAltSixOnSelector: Int { fatalError() }
public var kStylisticAltSixteenOffSelector: Int { fatalError() }
public var kStylisticAltSixteenOnSelector: Int { fatalError() }
public var kStylisticAltTenOffSelector: Int { fatalError() }
public var kStylisticAltTenOnSelector: Int { fatalError() }
public var kStylisticAltThirteenOffSelector: Int { fatalError() }
public var kStylisticAltThirteenOnSelector: Int { fatalError() }
public var kStylisticAltThreeOffSelector: Int { fatalError() }
public var kStylisticAltThreeOnSelector: Int { fatalError() }
public var kStylisticAltTwelveOffSelector: Int { fatalError() }
public var kStylisticAltTwelveOnSelector: Int { fatalError() }
public var kStylisticAltTwentyOffSelector: Int { fatalError() }
public var kStylisticAltTwentyOnSelector: Int { fatalError() }
public var kStylisticAltTwoOffSelector: Int { fatalError() }
public var kStylisticAltTwoOnSelector: Int { fatalError() }
public var kStylisticAlternativesType: Int { fatalError() }
public var kSubstituteVerticalFormsOffSelector: Int { fatalError() }
public var kSubstituteVerticalFormsOnSelector: Int { fatalError() }
public var kSuperiorsSelector: Int { fatalError() }
public var kSwashAlternatesOffSelector: Int { fatalError() }
public var kSwashAlternatesOnSelector: Int { fatalError() }
public var kSymbolLigaturesOffSelector: Int { fatalError() }
public var kSymbolLigaturesOnSelector: Int { fatalError() }
public var kTRAKCurrentVersion: Int { fatalError() }
public var kTRAKTag: Int { fatalError() }
public var kTRAKUniformFormat: Int { fatalError() }
public var kTallCapsSelector: Int { fatalError() }
public var kTextSpacingType: Int { fatalError() }
public var kThirdWidthNumbersSelector: Int { fatalError() }
public var kThirdWidthTextSelector: Int { fatalError() }
public var kTitlingCapsSelector: Int { fatalError() }
public var kTraditionalAltFiveSelector: Int { fatalError() }
public var kTraditionalAltFourSelector: Int { fatalError() }
public var kTraditionalAltOneSelector: Int { fatalError() }
public var kTraditionalAltThreeSelector: Int { fatalError() }
public var kTraditionalAltTwoSelector: Int { fatalError() }
public var kTraditionalCharactersSelector: Int { fatalError() }
public var kTraditionalNamesCharactersSelector: Int { fatalError() }
public var kTranscodingCompositionOffSelector: Int { fatalError() }
public var kTranscodingCompositionOnSelector: Int { fatalError() }
public var kTransliterationType: Int { fatalError() }
public var kTypographicExtrasType: Int { fatalError() }
public var kUnconnectedSelector: Int { fatalError() }
public var kUnicodeDecompositionType: Int { fatalError() }
public var kUpperAndLowerCaseSelector: Int { fatalError() }
public var kUpperCaseNumbersSelector: Int { fatalError() }
public var kUpperCasePetiteCapsSelector: Int { fatalError() }
public var kUpperCaseSmallCapsSelector: Int { fatalError() }
public var kUpperCaseType: Int { fatalError() }
public var kVerticalFractionsSelector: Int { fatalError() }
public var kVerticalPositionType: Int { fatalError() }
public var kVerticalSubstitutionType: Int { fatalError() }
public var kWordFinalSwashesOffSelector: Int { fatalError() }
public var kWordFinalSwashesOnSelector: Int { fatalError() }
public var kWordInitialSwashesOffSelector: Int { fatalError() }
public var kWordInitialSwashesOnSelector: Int { fatalError() }
public var nameFontTableTag: Int { fatalError() }
public var nonGlyphID: Int { fatalError() }
public var os2FontTableTag: Int { fatalError() }
