@_exported import Foundation

// =====================================================================
// UniformTypeIdentifiers — self-contained UTType implementation with the
// standard system type hierarchy (public.item / data / content / text /
// image / audio / video / archive / folder / application / url ...),
// conformance checks, preferred filename extensions and MIME types.
// Declarations follow the Apple macOS 26 SDK surface (UTTagClass,
// init?(_:), init?(filenameExtension:conformingTo: .data), ...).
// =====================================================================

public struct UTTagClass: RawRepresentable, Hashable, Codable, CustomStringConvertible, CustomDebugStringConvertible {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public static let filenameExtension = UTTagClass(rawValue: "public.filename-extension")
    public static let mimeType = UTTagClass(rawValue: "public.mime-type")
    public var description: String { return rawValue }
    public var debugDescription: String { return "UTTagClass(\(rawValue))" }
}

public struct UTType: Equatable, Hashable, Sendable, Codable {
    private let _identifier: String
    private let _superTypes: [String]
    private let _extensions: [String]
    private let _mimeTypes: [String]
    private let _description: String

    public var identifier: String { return _identifier }

    /// Apple's `init?(_ identifier: String)`: nil for identifiers that are
    /// neither in the catalog nor a plausible reverse-DNS dynamic type.
    public init?(_ identifier: String) {
        if UTType._catalog[identifier] == nil && !identifier.contains(".") { return nil }
        self.init(identifier: identifier)
    }
    /// Internal / test-friendly non-optional named initializer (kept for
    /// existing callers; Apple spells this `init?(_:)`).
    public init(identifier: String) {
        let info = UTType._catalog[identifier]
        self._identifier = identifier
        self._superTypes = info?.supers ?? []
        self._extensions = info?.exts ?? []
        self._mimeTypes = info?.mimes ?? []
        self._description = info?.desc ?? identifier
    }

    public init?(filenameExtension: String, conformingTo supertype: UTType = .data) {
        let ext = filenameExtension
        let lower = ext.lowercased()
        for (id, info) in UTType._catalog where info.exts.contains(lower) {
            let t = UTType(identifier: id)
            if supertype == .item || supertype == .data || t.conforms(to: supertype) || t.identifier == supertype.identifier {
                self = t
                return
            }
        }
        return nil
    }
    public init?(filenameExtension: String) { self.init(filenameExtension: filenameExtension, conformingTo: .data) }
    public init?(mimeType: String, conformingTo supertype: UTType = .data) {
        let lower = mimeType.lowercased()
        for (id, info) in UTType._catalog where info.mimes.contains(lower) {
            let t = UTType(identifier: id)
            if supertype == .item || supertype == .data || t.conforms(to: supertype) || t.identifier == supertype.identifier {
                self = t
                return
            }
        }
        return nil
    }
    public init?(mimeType: String) { self.init(mimeType: mimeType, conformingTo: .data) }
    public init?(tag: String, tagClass: UTTagClass, conformingTo supertype: UTType?) {
        let lower = tag.lowercased()
        for (id, info) in UTType._catalog {
            let matches = tagClass == .filenameExtension ? info.exts.contains(lower) : info.mimes.contains(lower)
            if matches {
                let t = UTType(identifier: id)
                if let st = supertype {
                    if st == .item || st == .data || t.conforms(to: st) { self = t; return }
                } else {
                    self = t
                    return
                }
            }
        }
        return nil
    }
    public init(importedAs identifier: String, conformingTo parentType: UTType? = nil) {
        self.init(identifier: identifier)
    }
    public init(exportedAs identifier: String, conformingTo parentType: UTType? = nil) {
        self.init(identifier: identifier)
    }
    public static func importedAs(_ identifier: String, conformingTo parent: UTType? = nil) -> UTType {
        return UTType(identifier: identifier)
    }
    public static func exportedAs(_ identifier: String, conformingTo parent: UTType? = nil) -> UTType {
        return UTType(identifier: identifier)
    }

    public var preferredFilenameExtension: String? { return _extensions.first }
    public var preferredMIMEType: String? { return _mimeTypes.first }
    public var localizedDescription: String? { return _description }
    public var isDeclared: Bool { return UTType._catalog[_identifier] != nil }
    public var isDynamic: Bool { return !isDeclared }
    public var supertypes: Set<UTType> {
        var out: Set<UTType> = []
        var stack = _superTypes
        var seen: Set<String> = []
        while let cur = stack.popLast() {
            if !seen.insert(cur).inserted { continue }
            out.insert(UTType(identifier: cur))
            if let info = UTType._catalog[cur] { stack.append(contentsOf: info.supers) }
        }
        return out
    }
    public var version: Int? { return UTType._catalog[_identifier] == nil ? nil : 0 }
    public var referenceURL: URL? { return nil }
    public var tags: [UTTagClass: [String]] {
        var out: [UTTagClass: [String]] = [:]
        if !_extensions.isEmpty { out[.filenameExtension] = _extensions }
        if !_mimeTypes.isEmpty { out[.mimeType] = _mimeTypes }
        return out
    }
    public static func types(tag: String, tagClass: UTTagClass, conformingTo supertype: UTType?) -> [UTType] {
        let lower = tag.lowercased()
        var out: [UTType] = []
        for (id, info) in UTType._catalog {
            let matches = tagClass == .filenameExtension ? info.exts.contains(lower) : info.mimes.contains(lower)
            if matches {
                let t = UTType(identifier: id)
                if let st = supertype {
                    if st == .item || st == .data || t.conforms(to: st) { out.append(t) }
                } else { out.append(t) }
            }
        }
        return out.sorted { $0.identifier < $1.identifier }
    }

    public func conforms(to type: UTType) -> Bool {
        if _identifier == type._identifier { return true }
        if type._identifier == "public.item" { return true }
        var seen: Set<String> = []
        var stack = _superTypes
        while let cur = stack.popLast() {
            if cur == type._identifier { return true }
            if !seen.insert(cur).inserted { continue }
            if let info = UTType._catalog[cur] { stack.append(contentsOf: info.supers) }
        }
        return false
    }
    public func conforms(to type: String) -> Bool { return conforms(to: UTType(identifier: type)) }
    public static func == (lhs: UTType, rhs: UTType) -> Bool { return lhs.identifier == rhs.identifier }
    public func hash(into hasher: inout Hasher) { hasher.combine(identifier) }

    // ---- standard types ----
    public static let item = UTType(identifier: "public.item")
    public static let data = UTType(identifier: "public.data")
    public static let content = UTType(identifier: "public.content")
    public static let compositeContent = UTType(identifier: "public.composite-content")
    public static let text = UTType(identifier: "public.text")
    public static let plainText = UTType(identifier: "public.plain-text")
    public static let utf8PlainText = UTType(identifier: "public.utf8-plain-text")
    public static let utf16PlainText = UTType(identifier: "public.utf16-plain-text")
    public static let utf16ExternalPlainText = UTType(identifier: "public.utf16-external-plain-text")
    public static let utf8TabSeparatedText = UTType(identifier: "public.utf8-tab-separated-values-text")
    public static let tabSeparatedText = UTType(identifier: "public.tab-separated-values-text")
    public static let rtf = UTType(identifier: "public.rtf")
    public static let rtfd = UTType(identifier: "com.apple.rtfd")
    public static let html = UTType(identifier: "public.html")
    public static let xml = UTType(identifier: "public.xml")
    public static let json = UTType(identifier: "public.json")
    public static let yaml = UTType(identifier: "public.yaml")
    public static let sourceCode = UTType(identifier: "public.source-code")
    public static let swiftSourceCode = UTType(identifier: "public.swift-source")
    public static let swiftSource = UTType(identifier: "public.swift-source")
    public static let csv = UTType(identifier: "public.comma-separated-values-text")
    public static let propertyList = UTType(identifier: "com.apple.property-list")
    public static let binaryPropertyList = UTType(identifier: "com.apple.binary-property-list")
    public static let xmlPropertyList = UTType(identifier: "com.apple.xml-property-list")
    public static let url = UTType(identifier: "public.url")
    public static let fileURL = UTType(identifier: "public.file-url")
    public static let urlBookmarkData = UTType(identifier: "com.apple.bookmark")
    public static let image = UTType(identifier: "public.image")
    public static let png = UTType(identifier: "public.png")
    public static let jpeg = UTType(identifier: "public.jpeg")
    public static let gif = UTType(identifier: "com.compuserve.gif")
    public static let tiff = UTType(identifier: "public.tiff")
    public static let heic = UTType(identifier: "public.heic")
    public static let webP = UTType(identifier: "org.webmproject.webp")
    public static let bmp = UTType(identifier: "com.microsoft.bmp")
    public static let svg = UTType(identifier: "public.svg-image")
    public static let icns = UTType(identifier: "com.apple.icns")
    public static let pdf = UTType(identifier: "com.adobe.pdf")
    public static let rawImage = UTType(identifier: "public.camera-raw-image")
    public static let audio = UTType(identifier: "public.audio")
    public static let mp3 = UTType(identifier: "public.mp3")
    public static let wav = UTType(identifier: "com.microsoft.waveform-audio")
    public static let aiff = UTType(identifier: "public.aiff-audio")
    public static let movie = UTType(identifier: "public.movie")
    public static let video = UTType(identifier: "public.video")
    public static let mpeg4Movie = UTType(identifier: "public.mpeg-4")
    public static let quickTimeMovie = UTType(identifier: "com.apple.quicktime-movie")
    public static let archive = UTType(identifier: "public.archive")
    public static let zip = UTType(identifier: "public.zip-archive")
    public static let gzip = UTType(identifier: "org.gnu.gnu-zip-archive")
    public static let tar = UTType(identifier: "public.tar-archive")
    public static let directory = UTType(identifier: "public.directory")
    public static let folder = UTType(identifier: "public.folder")
    public static let volume = UTType(identifier: "public.volume")
    public static let application = UTType(identifier: "com.apple.application")
    public static let applicationBundle = UTType(identifier: "com.apple.application-bundle")
    public static let executable = UTType(identifier: "public.executable")
    public static let unixExecutable = UTType(identifier: "public.unix-executable")
    public static let machO = UTType(identifier: "public.mach-o-executable")
    public static let dylib = UTType(identifier: "public.dynamic-library")
    public static let alias = UTType(identifier: "com.apple.alias-file")
    public static let symbolicLink = UTType(identifier: "public.symlink")
    public static let font = UTType(identifier: "public.font")
    public static let ttf = UTType(identifier: "public.truetype-font")
    public static let otf = UTType(identifier: "public.opentype-font")
    public static let database = UTType(identifier: "public.database")
    public static let spreadsheet = UTType(identifier: "public.spreadsheet")
    public static let presentation = UTType(identifier: "public.presentation")
    public static let script = UTType(identifier: "public.script")
    public static let shellScript = UTType(identifier: "public.shell-script")
    public static let pythonScript = UTType(identifier: "public.python-script")
    public static let rubyScript = UTType(identifier: "public.ruby-script")
    public static let markdown = UTType(identifier: "net.daringfireball.markdown")
    public static let log = UTType(identifier: "public.log")
    public static let vCard = UTType(identifier: "public.vcard")
    public static let contact = UTType(identifier: "public.vcard")
    public static let calendarEvent = UTType(identifier: "public.calendar-event")
    public static let emailMessage = UTType(identifier: "public.email-message")
    public static let webArchive = UTType(identifier: "com.apple.webarchive")
    public static let epub = UTType(identifier: "org.idpf.epub-container")
    public static let x509Certificate = UTType(identifier: "public.x509-certificate")
    public static let pkcs12 = UTType(identifier: "com.apple.pkcs12")

    private struct Info { let supers: [String]; let exts: [String]; let mimes: [String]; let desc: String }
    private static let _catalog: [String: Info] = [
        "public.item": Info(supers: [], exts: [], mimes: [], desc: "item"),
        "public.data": Info(supers: ["public.item"], exts: [], mimes: [], desc: "data"),
        "public.content": Info(supers: ["public.item"], exts: [], mimes: [], desc: "content"),
        "public.composite-content": Info(supers: ["public.content"], exts: [], mimes: [], desc: "composite content"),
        "public.text": Info(supers: ["public.data", "public.content"], exts: ["txt", "text"], mimes: ["text/plain"], desc: "text"),
        "public.plain-text": Info(supers: ["public.text"], exts: ["txt", "text"], mimes: ["text/plain"], desc: "plain text"),
        "public.utf8-plain-text": Info(supers: ["public.plain-text"], exts: ["txt"], mimes: ["text/plain"], desc: "UTF-8 text"),
        "public.utf16-plain-text": Info(supers: ["public.plain-text"], exts: [], mimes: [], desc: "UTF-16 text"),
        "public.utf16-external-plain-text": Info(supers: ["public.plain-text"], exts: [], mimes: [], desc: "UTF-16 external text"),
        "public.utf8-tab-separated-values-text": Info(supers: ["public.tab-separated-values-text"], exts: ["tsv"], mimes: ["text/tab-separated-values"], desc: "TSV"),
        "public.tab-separated-values-text": Info(supers: ["public.text"], exts: ["tsv"], mimes: ["text/tab-separated-values"], desc: "tab separated text"),
        "public.rtf": Info(supers: ["public.text"], exts: ["rtf"], mimes: ["application/rtf"], desc: "RTF"),
        "com.apple.rtfd": Info(supers: ["public.composite-content"], exts: ["rtfd"], mimes: [], desc: "RTFD"),
        "public.html": Info(supers: ["public.text"], exts: ["html", "htm"], mimes: ["text/html"], desc: "HTML"),
        "public.xml": Info(supers: ["public.text"], exts: ["xml"], mimes: ["application/xml"], desc: "XML"),
        "public.json": Info(supers: ["public.text"], exts: ["json"], mimes: ["application/json"], desc: "JSON"),
        "public.yaml": Info(supers: ["public.text"], exts: ["yaml", "yml"], mimes: ["application/yaml"], desc: "YAML"),
        "public.source-code": Info(supers: ["public.text"], exts: ["c", "h", "m"], mimes: [], desc: "source code"),
        "public.swift-source": Info(supers: ["public.source-code"], exts: ["swift"], mimes: [], desc: "Swift source"),
        "public.comma-separated-values-text": Info(supers: ["public.text"], exts: ["csv"], mimes: ["text/csv"], desc: "CSV"),
        "com.apple.property-list": Info(supers: ["public.data"], exts: ["plist"], mimes: [], desc: "property list"),
        "com.apple.binary-property-list": Info(supers: ["com.apple.property-list"], exts: ["plist"], mimes: [], desc: "binary property list"),
        "com.apple.xml-property-list": Info(supers: ["com.apple.property-list"], exts: ["plist"], mimes: ["application/xml"], desc: "XML property list"),
        "public.url": Info(supers: ["public.data"], exts: [], mimes: [], desc: "URL"),
        "public.file-url": Info(supers: ["public.url"], exts: [], mimes: [], desc: "file URL"),
        "com.apple.bookmark": Info(supers: ["public.data"], exts: [], mimes: [], desc: "bookmark"),
        "public.image": Info(supers: ["public.data", "public.content"], exts: [], mimes: ["image/*"], desc: "image"),
        "public.png": Info(supers: ["public.image"], exts: ["png"], mimes: ["image/png"], desc: "PNG"),
        "public.jpeg": Info(supers: ["public.image"], exts: ["jpg", "jpeg"], mimes: ["image/jpeg"], desc: "JPEG"),
        "com.compuserve.gif": Info(supers: ["public.image"], exts: ["gif"], mimes: ["image/gif"], desc: "GIF"),
        "public.tiff": Info(supers: ["public.image"], exts: ["tiff", "tif"], mimes: ["image/tiff"], desc: "TIFF"),
        "public.heic": Info(supers: ["public.image"], exts: ["heic"], mimes: ["image/heic"], desc: "HEIC"),
        "org.webmproject.webp": Info(supers: ["public.image"], exts: ["webp"], mimes: ["image/webp"], desc: "WebP"),
        "com.microsoft.bmp": Info(supers: ["public.image"], exts: ["bmp"], mimes: ["image/bmp"], desc: "BMP"),
        "public.svg-image": Info(supers: ["public.image"], exts: ["svg"], mimes: ["image/svg+xml"], desc: "SVG"),
        "com.apple.icns": Info(supers: ["public.image"], exts: ["icns"], mimes: [], desc: "Apple icon"),
        "public.camera-raw-image": Info(supers: ["public.image"], exts: [], mimes: [], desc: "raw image"),
        "com.adobe.pdf": Info(supers: ["public.data", "public.composite-content"], exts: ["pdf"], mimes: ["application/pdf"], desc: "PDF"),
        "public.audio": Info(supers: ["public.data", "public.content"], exts: [], mimes: ["audio/*"], desc: "audio"),
        "public.mp3": Info(supers: ["public.audio"], exts: ["mp3"], mimes: ["audio/mpeg"], desc: "MP3"),
        "com.microsoft.waveform-audio": Info(supers: ["public.audio"], exts: ["wav"], mimes: ["audio/wav"], desc: "WAV"),
        "public.aiff-audio": Info(supers: ["public.audio"], exts: ["aiff", "aif"], mimes: ["audio/aiff"], desc: "AIFF"),
        "public.movie": Info(supers: ["public.audiovisual-content"], exts: ["mov", "mp4"], mimes: [], desc: "movie"),
        "public.video": Info(supers: ["public.movie"], exts: [], mimes: ["video/*"], desc: "video"),
        "public.audiovisual-content": Info(supers: ["public.data", "public.content"], exts: [], mimes: [], desc: "audiovisual content"),
        "public.mpeg-4": Info(supers: ["public.movie"], exts: ["mp4"], mimes: ["video/mp4"], desc: "MPEG-4"),
        "com.apple.quicktime-movie": Info(supers: ["public.movie"], exts: ["mov", "qt"], mimes: ["video/quicktime"], desc: "QuickTime movie"),
        "public.archive": Info(supers: ["public.data"], exts: [], mimes: [], desc: "archive"),
        "public.zip-archive": Info(supers: ["public.archive"], exts: ["zip"], mimes: ["application/zip"], desc: "ZIP"),
        "org.gnu.gnu-zip-archive": Info(supers: ["public.archive"], exts: ["gz", "gzip"], mimes: ["application/gzip"], desc: "gzip"),
        "public.tar-archive": Info(supers: ["public.archive"], exts: ["tar"], mimes: ["application/x-tar"], desc: "tar"),
        "public.directory": Info(supers: ["public.item"], exts: [], mimes: [], desc: "directory"),
        "public.folder": Info(supers: ["public.directory"], exts: [], mimes: [], desc: "folder"),
        "public.volume": Info(supers: ["public.item"], exts: [], mimes: [], desc: "volume"),
        "com.apple.application": Info(supers: ["public.data"], exts: [], mimes: [], desc: "application"),
        "com.apple.application-bundle": Info(supers: ["com.apple.application", "public.directory"], exts: ["app"], mimes: [], desc: "application bundle"),
        "public.executable": Info(supers: ["public.data"], exts: [], mimes: [], desc: "executable"),
        "public.unix-executable": Info(supers: ["public.executable"], exts: [], mimes: [], desc: "Unix executable"),
        "public.mach-o-executable": Info(supers: ["public.unix-executable"], exts: [], mimes: [], desc: "Mach-O executable"),
        "public.dynamic-library": Info(supers: ["public.executable"], exts: ["dylib"], mimes: [], desc: "dynamic library"),
        "com.apple.alias-file": Info(supers: ["public.data"], exts: [], mimes: [], desc: "alias"),
        "public.symlink": Info(supers: ["public.item"], exts: [], mimes: [], desc: "symbolic link"),
        "public.font": Info(supers: ["public.data"], exts: [], mimes: [], desc: "font"),
        "public.truetype-font": Info(supers: ["public.font"], exts: ["ttf"], mimes: ["font/ttf"], desc: "TrueType font"),
        "public.opentype-font": Info(supers: ["public.font"], exts: ["otf"], mimes: ["font/otf"], desc: "OpenType font"),
        "public.database": Info(supers: ["public.data"], exts: ["db", "sqlite"], mimes: [], desc: "database"),
        "public.spreadsheet": Info(supers: ["public.composite-content"], exts: ["xlsx"], mimes: [], desc: "spreadsheet"),
        "public.presentation": Info(supers: ["public.composite-content"], exts: ["pptx"], mimes: [], desc: "presentation"),
        "public.script": Info(supers: ["public.source-code"], exts: [], mimes: [], desc: "script"),
        "public.shell-script": Info(supers: ["public.script"], exts: ["sh"], mimes: [], desc: "shell script"),
        "public.python-script": Info(supers: ["public.script"], exts: ["py"], mimes: [], desc: "Python script"),
        "public.ruby-script": Info(supers: ["public.script"], exts: ["rb"], mimes: [], desc: "Ruby script"),
        "net.daringfireball.markdown": Info(supers: ["public.text"], exts: ["md", "markdown"], mimes: ["text/markdown"], desc: "Markdown"),
        "public.log": Info(supers: ["public.text"], exts: ["log"], mimes: [], desc: "log"),
        "public.vcard": Info(supers: ["public.text"], exts: ["vcf"], mimes: ["text/vcard"], desc: "vCard"),
        "public.calendar-event": Info(supers: ["public.data"], exts: ["ics"], mimes: ["text/calendar"], desc: "calendar event"),
        "public.email-message": Info(supers: ["public.data", "public.content"], exts: ["eml"], mimes: ["message/rfc822"], desc: "email message"),
        "com.apple.webarchive": Info(supers: ["public.data"], exts: ["webarchive"], mimes: [], desc: "web archive"),
        "org.idpf.epub-container": Info(supers: ["public.archive"], exts: ["epub"], mimes: ["application/epub+zip"], desc: "EPUB"),
        "public.x509-certificate": Info(supers: ["public.data"], exts: ["cer", "crt", "der"], mimes: ["application/x-x509-ca-cert"], desc: "X.509 certificate"),
        "com.apple.pkcs12": Info(supers: ["public.data"], exts: ["p12", "pfx"], mimes: [], desc: "PKCS#12"),
    ]
}

public protocol UTTypeRepresentable {
    var utType: UTType { get }
}

public extension URL {
    var utType: UTType? {
        let ext = pathExtension
        if ext.isEmpty { return nil }
        return UTType(filenameExtension: ext)
    }
}
