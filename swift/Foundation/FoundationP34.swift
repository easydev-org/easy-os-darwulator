// P3.4 fs: NSFileManager trash + extended attributes (xattr) and a
// thread-safe NSFileHandle-friendly facade on top of the libsystem shims.

import Foundation

@_silgen_name("dw_xattr_set")
private func _dwSetxattrRaw(_ path: UnsafePointer<CChar>?, _ name: UnsafePointer<CChar>?, _ value: UnsafeRawPointer?, _ size: Int, _ pos: UInt32, _ opts: Int32) -> Int32
@_silgen_name("dw_xattr_get")
private func _dwGetxattrRaw(_ path: UnsafePointer<CChar>?, _ name: UnsafePointer<CChar>?, _ value: UnsafeMutableRawPointer?, _ size: Int, _ pos: UInt32, _ opts: Int32) -> Int
@_silgen_name("dw_xattr_list")
private func _dwListxattrRaw(_ path: UnsafePointer<CChar>?, _ buf: UnsafeMutablePointer<UInt8>?, _ size: Int, _ opts: Int32) -> Int
@_silgen_name("dw_xattr_remove")
private func _dwRemovexattrRaw(_ path: UnsafePointer<CChar>?, _ name: UnsafePointer<CChar>?, _ opts: Int32) -> Int32
@_silgen_name("getenv")
private func _dwGetenvP34(_ name: UnsafePointer<CChar>?) -> UnsafePointer<CChar>?

func _dwEnvStringP34(_ name: String) -> String? {
    let p = name.withCString { _dwGetenvP34($0) }
    guard let v = p else { return nil }
    return String(cString: v)
}

public extension NSFileManager {
    /// Move the item at `url` into the user's Trash directory (`~/.Trash`, or
    /// `$DW_TRASH_DIR` when set, e.g. in a headless test).  Equivalent to the
    /// Swift async/throwing `trashItem(at:resultingItemURL:)` but usable from
    /// the NSFileManager ObjC flavour.
    @discardableResult
    func moveItemToTrash(at url: URL) -> Int32 {
        let path = url.path
        let base = path.split(separator: "/").last.map(String.init) ?? path
        var trash = _dwEnvStringP34("DW_TRASH_DIR")
        if trash == nil || trash!.isEmpty {
            let home = _dwEnvStringP34("HOME") ?? "/tmp"
            trash = home + "/.Trash"
        }
        let tdir = trash!
        if dw_fs_is_dir(tdir) == 0 { _ = dw_fs_mkdir(tdir, 1) }
        var dest = tdir + "/" + base
        var n = 1
        while dw_fs_exists(dest) != 0 {
            dest = tdir + "/" + base + " " + String(n)
            n += 1
        }
        let rc = dw_fs_move(path, dest)
        return rc == 0 ? 1 : 0
    }

    /// Extended attribute helpers (Darwin getxattr/setxattr semantics).
    @discardableResult
    func setExtendedAttribute(_ name: String, value: Data, atPath path: String) -> Int32 {
        return path.withCString { p in name.withCString { n in
            value.withUnsafeBytes { raw in
                _dwSetxattrRaw(p, n, raw.baseAddress, value.count, 0, 0)
            }
        } }
    }
    func extendedAttribute(_ name: String, atPath path: String) -> Data? {
        let sz = path.withCString { p in name.withCString { n in _dwGetxattrRaw(p, n, nil, 0, 0, 0) } }
        if sz < 0 { return nil }
        var buf = [UInt8](repeating: 0, count: max(1, sz))
        let got = path.withCString { p in name.withCString { n in
            buf.withUnsafeMutableBufferPointer { raw in _dwGetxattrRaw(p, n, raw.baseAddress, sz, 0, 0) }
        } }
        if got < 0 { return nil }
        return Data(buf[0..<min(got, buf.count)])
    }
    func extendedAttributeNames(atPath path: String) -> [String] {
        let sz = path.withCString { _dwListxattrRaw($0, nil, 0, 0) }
        if sz <= 0 { return [] }
        var buf = [UInt8](repeating: 0, count: sz)
        let got = path.withCString { p in buf.withUnsafeMutableBufferPointer { raw in _dwListxattrRaw(p, raw.baseAddress, sz, 0) } }
        if got <= 0 { return [] }
        var out: [String] = []
        var start = 0
        for i in 0..<got {
            if buf[i] == 0 {
                if i > start { out.append(String(decoding: buf[start..<i], as: UTF8.self)) }
                start = i + 1
            }
        }
        return out
    }
    @discardableResult
    func removeExtendedAttribute(_ name: String, atPath path: String) -> Int32 {
        return path.withCString { p in name.withCString { n in _dwRemovexattrRaw(p, n, 0) } }
    }
}

// ---- P3.5: standard directory search paths + app containers ---------------

/// Standard directory resolution (Darwin NSPathUtilities semantics; numeric
/// NSSearchPathDirectory raw values: 1 Applications, 5 Library, 6 User(Home),
/// 9 Documents, 12 Desktop, 13 Caches, 14 Application Support, 15 Downloads,
/// 17 Movies, 18 Music, 19 Pictures, 21 Public, 22 PreferencePanes, 23
/// ApplicationScripts, 99 ItemReplacement, 102 Trash).
func _dwSearchPath(_ directory: Int, _ domain: Int, appID: String?) -> String {
    let home = _dwEnvStringP34("HOME") ?? "/tmp"
    let lib = home + "/Library"
    switch directory {
    case 1: return "/Applications"
    case 5: return lib
    case 6: return home
    case 9: return home + "/Documents"
    case 12: return home + "/Desktop"
    case 13: return lib + "/Caches"
    case 14: return lib + "/Application Support"
    case 15: return home + "/Downloads"
    case 17: return home + "/Movies"
    case 18: return home + "/Music"
    case 19: return home + "/Pictures"
    case 21: return home + "/Public"
    case 22: return lib + "/PreferencePanes"
    case 23:
        if let id = appID, !id.isEmpty { return lib + "/Application Scripts/" + id }
        return lib + "/Application Scripts"
    case 99: return (_dwEnvStringP34("TMPDIR") ?? "/tmp") + "dw-itemreplacement"
    case 102: return home + "/.Trash"
    case 100: return "/Applications"
    case 101: return lib
    default: return "/tmp"
    }
}

func _dwBundleIdentifierPath() -> String? {
    if let p = _dwEnvStringP34("DW_BUNDLE_ID"), !p.isEmpty { return p }
    let info = NSBundle.mainBundle().infoDictionaryValue()
    if let b = info?.objectForKey(NSString(utf8String: "CFBundleIdentifier")) as? NSString {
        return String(cString: b.utf8String!)
    }
    return nil
}

/// Map `FileManager.SearchPathDirectory` cases to the NS integer raw values
/// used by `_dwSearchPath` (NSPathUtilities.h numeric order).
func _dwSearchDirRaw(_ d: FileManager.SearchPathDirectory) -> Int {
    switch d {
    case .applicationDirectory: return 1
    case .libraryDirectory: return 5
    case .userDirectory: return 6
    case .documentDirectory: return 9
    case .desktopDirectory: return 12
    case .cachesDirectory: return 13
    case .applicationSupportDirectory: return 14
    case .downloadsDirectory: return 15
    case .moviesDirectory: return 17
    case .musicDirectory: return 18
    case .picturesDirectory: return 19
    case .sharedPublicDirectory: return 21
    case .preferencePanesDirectory: return 22
    case .applicationScriptsDirectory: return 23
    case .itemReplacementDirectory: return 99
    case .allApplicationsDirectory: return 100
    case .allLibrariesDirectory: return 101
    case .trashDirectory: return 102
    default: return 14
    }
}


public extension NSFileManager {
    /// `url(for:in:appropriateFor:create:)` for the common search paths.
    func standardDirectoryURL(_ directory: Int, _ domain: Int, create: Bool) -> URL? {
        let p = _dwSearchPath(directory, domain, appID: _dwBundleIdentifierPath())
        if create {
            _ = p.withCString { dw_fs_mkdir($0, 1) }
        }
        return URL(fileURLWithPath: p)
    }

    /// Per-app container under ~/Library/Application Support/<bundle-id>
    /// (created on demand), the equivalent of `containerURL(forSecurityApplicationGroupIdentifier:)
    /// for the app's own container.
    func applicationContainerURL() -> URL {
        let id = _dwBundleIdentifierPath() ?? "default"
        let base = (_dwEnvStringP34("HOME") ?? "/tmp") + "/Library/Application Support/" + id
        _ = base.withCString { dw_fs_mkdir($0, 1) }
        return URL(fileURLWithPath: base)
    }

    func cachesContainerURL() -> URL {
        let id = _dwBundleIdentifierPath() ?? "default"
        let base = (_dwEnvStringP34("HOME") ?? "/tmp") + "/Library/Caches/" + id
        _ = base.withCString { dw_fs_mkdir($0, 1) }
        return URL(fileURLWithPath: base)
    }
}

// ---- P3.5: .strings parsing + NSBundle localization ----------------------

/// Parse a classic `.strings` file ("key" = "value"; comments // and /* */).
func _dwParseStrings(_ text: String) -> [String: String] {
    var out: [String: String] = [:]
    var i = text.startIndex
    let n = text.endIndex
    func skipWS() {
        while i < n {
            let c = text[i]
            if c == " " || c == "\t" || c == "\n" || c == "\r" { i = text.index(after: i); continue }
            if c == "/" {
                let nx = text.index(after: i)
                if nx < n && text[nx] == "/" {
                    while i < n && text[i] != "\n" { i = text.index(after: i) }
                    continue
                }
                if nx < n && text[nx] == "*" {
                    i = text.index(i, offsetBy: 2)
                    while i < n {
                        let nx2 = text.index(after: i)
                        if text[i] == "*" && nx2 < n && text[nx2] == "/" { i = text.index(i, offsetBy: 2); break }
                        i = nx2
                    }
                    continue
                }
            }
            break
        }
    }
    func readQuoted() -> String? {
        skipWS()
        guard i < n, text[i] == "\"" else { return nil }
        i = text.index(after: i)
        var s = ""
        while i < n {
            let c = text[i]
            if c == "\\" {
                let nx = text.index(after: i)
                if nx >= n { break }
                let e = text[nx]
                s.append(e == "n" ? "\n" : e == "t" ? "\t" : e)
                i = text.index(after: nx)
                continue
            }
            if c == "\"" { i = text.index(after: i); return s }
            s.append(c)
            i = text.index(after: i)
        }
        return s
    }
    while true {
        skipWS()
        if i >= n { break }
        guard let key = readQuoted() else { break }
        skipWS()
        var value = key
        if i < n && text[i] == "=" {
            i = text.index(after: i)
            if let v = readQuoted() { value = v }
        }
        skipWS()
        if i < n && text[i] == ";" { i = text.index(after: i) }
        out[key] = value
    }
    return out
}

public extension NSBundle {
    /// Look up a localized string from the bundle's Resources:
    ///   <lang>.lproj/<table>.strings  →  Base.lproj/<table>.strings
    ///   →  <table>.strings  →  fallback (`value` ?? key).
    /// Language preference comes from AppleLanguages (NSUserDefaults) or
    /// $DW_APPLE_LANGUAGES.
    func localizedStringFromTable(_ key: String, table: String, value: String?, language: String?) -> String {
        let res = _resourcesPath
        var langs: [String] = []
        if let l = language, !l.isEmpty { langs.append(l) }
        if let env = _dwEnvStringP34("DW_APPLE_LANGUAGES"), !env.isEmpty {
            langs.append(contentsOf: env.split(separator: ",").map { String($0) })
        }
        if langs.isEmpty {
            if let obj = NSUserDefaults.standardUserDefaults().objectForKey(NSString(utf8String: "AppleLanguages")) {
                if let arr = obj as? NSArray {
                    for i in 0..<arr.count() { if let s = arr.stringAt(i)?.utf8String { langs.append(String(cString: s)) } }
                } else if let s = obj as? NSString, let u = s.utf8String {
                    langs.append(String(cString: u))
                }
            }
        }
        langs.append("Base")
        var candidates: [String] = []
        for l in langs {
            candidates.append(res + "/" + l + ".lproj/" + table + ".strings")
        }
        candidates.append(res + "/" + table + ".strings")
        for path in candidates {
            let data = NSData(contentsOfFile: (path as NSString).utf8String)
            if let d = data, d.length > 0, let p = d.bytes() {
                let txt = String(decoding: UnsafeBufferPointer(start: p, count: d.length), as: UTF8.self)
                let table = _dwParseStrings(txt)
                if let v = table[key] { return v }
            }
        }
        return value ?? key
    }
}
