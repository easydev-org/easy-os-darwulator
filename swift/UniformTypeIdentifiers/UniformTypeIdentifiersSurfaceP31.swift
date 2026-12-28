// P27.11: UniformTypeIdentifiers Apple-ABI surface stubs (missing types + members).

import Foundation

public typealias os_activity_id_t = UInt64
public typealias os_signpost_id_t = UInt64
public typealias os_log_t = OpaquePointer

public class UTTypeReference {
}
public extension UTTypeReference {
    public class func types(tag: String, tagClass: String, conformingTo supertype: UTType?) -> [UTType] { fatalError() }
    public convenience init?(MIMEType mimeType: String) { fatalError() }
    public convenience init?(MIMEType mimeType: String, conformingToType supertype: UTType) { fatalError() }
    public convenience init?(_ identifier: String) { fatalError() }
    public convenience init?(coder: NSCoder) { fatalError() }
    public convenience init(exportedAs identifier: String) { fatalError() }
    public convenience init(exportedAs identifier: String, conformingTo parentType: UTType) { fatalError() }
    public convenience init?(filenameExtension: String) { fatalError() }
    public convenience init?(filenameExtension: String, conformingTo supertype: UTType) { fatalError() }
    public convenience init?(filenameExtension: String, conformingToType supertype: UTType) { fatalError() }
    public convenience init?(identifier: String) { fatalError() }
    public convenience init(importedAs identifier: String) { fatalError() }
    public convenience init(importedAs identifier: String, conformingTo parentType: UTType) { fatalError() }
    public convenience init?(mimeType: String) { fatalError() }
    public convenience init?(mimeType: String, conformingTo supertype: UTType) { fatalError() }
    public convenience init?(tag: String, tagClass: String, conformingTo supertype: UTType?) { fatalError() }
    public convenience init?(tag: String, tagClass: String, conformingToType supertype: UTType?) { fatalError() }
}
public extension UTTagClass {
    static func == (lhs: UTTagClass, rhs: UTTagClass) -> Bool { fatalError() }
}
public extension UTTagClass { typealias RawValue = String }
public extension UTType { typealias ReferenceType = UTTypeReference }
public extension UTType {
    static var ahap: UTType { fatalError() }
}
public extension UTType {
    static var aliasFile: UTType { fatalError() }
}
public extension UTType {
    static var appleArchive: UTType { fatalError() }
}
public extension UTType {
    static var appleProtectedMPEG4Audio: UTType { fatalError() }
}
public extension UTType {
    static var appleProtectedMPEG4Video: UTType { fatalError() }
}
public extension UTType {
    static var appleScript: UTType { fatalError() }
}
public extension UTType {
    static var applicationExtension: UTType { fatalError() }
}
public extension UTType {
    static var arReferenceObject: UTType { fatalError() }
}
public extension UTType {
    static var assemblyLanguageSource: UTType { fatalError() }
}
public extension UTType {
    static var audiovisualContent: UTType { fatalError() }
}
public extension UTType {
    static var avi: UTType { fatalError() }
}
public extension UTType {
    static var bookmark: UTType { fatalError() }
}
public extension UTType {
    static var bundle: UTType { fatalError() }
}
public extension UTType {
    static var bz2: UTType { fatalError() }
}
public extension UTType {
    static var cHeader: UTType { fatalError() }
}
public extension UTType {
    static var cPlusPlusHeader: UTType { fatalError() }
}
public extension UTType {
    static var cPlusPlusSource: UTType { fatalError() }
}
public extension UTType {
    static var cSource: UTType { fatalError() }
}
public extension UTType {
    static var commaSeparatedText: UTType { fatalError() }
}
public extension UTType {
    static var css: UTType { fatalError() }
}
public extension UTType {
    var debugDescription: String { fatalError() }
}
public extension UTType {
    static var delimitedText: UTType { fatalError() }
}
public extension UTType {
    var description: String { fatalError() }
}
public extension UTType {
    static var diskImage: UTType { fatalError() }
}
public extension UTType {
    static var dng: UTType { fatalError() }
}
public extension UTType {
    func encode(to encoder: any Encoder) throws { fatalError() }
}
public extension UTType {
    static var exe: UTType { fatalError() }
}
public extension UTType {
    static var exr: UTType { fatalError() }
}
public extension UTType {
    static var flatRTFD: UTType { fatalError() }
}
public extension UTType {
    static var framework: UTType { fatalError() }
}
public extension UTType {
    static var geoJSON: UTType { fatalError() }
}
public extension UTType {
    var hashValue: Int { fatalError() }
}
public extension UTType {
    static var heics: UTType { fatalError() }
}
public extension UTType {
    static var heif: UTType { fatalError() }
}
public extension UTType {
    static var ico: UTType { fatalError() }
}
public extension UTType {
    static var internetLocation: UTType { fatalError() }
}
public extension UTType {
    static var internetShortcut: UTType { fatalError() }
}
public extension UTType {
    var isPublic: Bool { fatalError() }
}
public extension UTType {
    func isSubtype(of type: UTType) -> Bool { fatalError() }
}
public extension UTType {
    func isSupertype(of type: UTType) -> Bool { fatalError() }
}
public extension UTType {
    static var javaScript: UTType { fatalError() }
}
public extension UTType {
    static var linkPresentationMetadata: UTType { fatalError() }
}
public extension UTType {
    static var livePhoto: UTType { fatalError() }
}
public extension UTType {
    static var m3uPlaylist: UTType { fatalError() }
}
public extension UTType {
    static var makefile: UTType { fatalError() }
}
public extension UTType {
    static var message: UTType { fatalError() }
}
public extension UTType {
    static var midi: UTType { fatalError() }
}
public extension UTType {
    static var mountPoint: UTType { fatalError() }
}
public extension UTType {
    static var mpeg: UTType { fatalError() }
}
public extension UTType {
    static var mpeg2TransportStream: UTType { fatalError() }
}
public extension UTType {
    static var mpeg2Video: UTType { fatalError() }
}
public extension UTType {
    static var mpeg4Audio: UTType { fatalError() }
}
public extension UTType {
    static var objectiveCPlusPlusSource: UTType { fatalError() }
}
public extension UTType {
    static var objectiveCSource: UTType { fatalError() }
}
public extension UTType {
    static var osaScript: UTType { fatalError() }
}
public extension UTType {
    static var osaScriptBundle: UTType { fatalError() }
}
public extension UTType {
    static var package: UTType { fatalError() }
}
public extension UTType {
    static var perlScript: UTType { fatalError() }
}
public extension UTType {
    static var phpScript: UTType { fatalError() }
}
public extension UTType {
    static var playlist: UTType { fatalError() }
}
public extension UTType {
    static var pluginBundle: UTType { fatalError() }
}
public extension UTType {
    static var quickLookGenerator: UTType { fatalError() }
}
public extension UTType {
    static var realityFile: UTType { fatalError() }
}
public extension UTType {
    static var resolvable: UTType { fatalError() }
}
public extension UTType {
    static var sceneKitScene: UTType { fatalError() }
}
public extension UTType {
    static var spotlightImporter: UTType { fatalError() }
}
public extension UTType {
    static var systemPreferencesPane: UTType { fatalError() }
}
public extension UTType {
    static var tarArchive: UTType { fatalError() }
}
public extension UTType {
    static var threeDContent: UTType { fatalError() }
}
public extension UTType {
    static var toDoItem: UTType { fatalError() }
}
public extension UTType {
    static var usd: UTType { fatalError() }
}
public extension UTType {
    static var usdz: UTType { fatalError() }
}
public extension UTType {
    static var xpcService: UTType { fatalError() }
}
public extension UTTypeReference {
    func conforms(to type: UTType) -> Bool { fatalError() }
}
public extension UTTypeReference {
    var identifier: String { fatalError() }
}
public extension UTTypeReference {
    var isDeclared: Bool { fatalError() }
}
public extension UTTypeReference {
    var isDynamic: Bool { fatalError() }
}
public extension UTTypeReference {
    var isPublic: Bool { fatalError() }
}
public extension UTTypeReference {
    func isSubtype(of type: UTType) -> Bool { fatalError() }
}
public extension UTTypeReference {
    func isSupertype(of type: UTType) -> Bool { fatalError() }
}
public extension UTTypeReference {
    var localizedDescription: String? { fatalError() }
}
public extension UTTypeReference {
    var preferredFilenameExtension: String? { fatalError() }
}
public extension UTTypeReference {
    var preferredMIMEType: String? { fatalError() }
}
public extension UTTypeReference {
    var referenceURL: URL? { fatalError() }
}
public extension UTTypeReference {
    var supertypes: Set<UTType> { fatalError() }
}
public extension UTTypeReference {
    var tags: [String : [String]] { fatalError() }
}
public extension UTTypeReference {
    var version: NSNumber? { fatalError() }
}
