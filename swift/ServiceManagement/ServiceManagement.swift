// P3.5 ServiceManagement: SMAppService (mainApp / agent / daemon / loginItem)
// with a persistent status store under
// $HOME/Library/Application Support/darwulator-servicemanagement/<key>.status
// so register/unregister round-trips across processes.  `status` is
// 0 = notRegistered, 1 = enabled, 2 = requiresApproval, 3 = notFound.
import Foundation

@_silgen_name("dw_fs_read_file")
private func _smReadFile(_ path: UnsafePointer<CChar>, _ outLen: UnsafeMutablePointer<Int>) -> UnsafeMutablePointer<UInt8>?
@_silgen_name("dw_fs_write_file")
private func _smWriteFile(_ path: UnsafePointer<CChar>, _ data: UnsafePointer<UInt8>, _ len: Int) -> Int32
@_silgen_name("dw_fs_mkdir")
private func _smMkdir(_ path: UnsafePointer<CChar>, _ rec: Int32) -> Int32
@_silgen_name("dw_fs_remove")
private func _smRemove(_ path: UnsafePointer<CChar>) -> Int32
@_silgen_name("dw_fs_exists")
private func _smExists(_ path: UnsafePointer<CChar>) -> Int32
@_silgen_name("dw_free")
private func _smFree(_ p: UnsafeMutablePointer<UInt8>?)
@_silgen_name("getenv")
private func _smGetenv(_ name: UnsafePointer<CChar>?) -> UnsafePointer<CChar>?

private func _smEnv(_ n: String) -> String? {
    return n.withCString { p in
        guard let v = _smGetenv(p) else { return nil }
        let s = String(cString: v)
        return s.isEmpty ? nil : s
    }
}

/// Status directory: DW_SM_DIR override, else
/// $HOME/Library/Application Support/darwulator-servicemanagement.
private func _smDir() -> String {
    if let d = _smEnv("DW_SM_DIR") { return d }
    let home = _smEnv("HOME") ?? "/tmp"
    let dir = home + "/Library/Application Support/darwulator-servicemanagement"
    _ = dir.withCString { _smMkdir($0, 1) }
    return dir
}

private func _smKeyFor(_ kind: String, _ ident: String) -> String {
    // sanitize the identifier for a file name
    var out = ""
    for ch in (kind + "-" + ident) {
        if ch.isLetter || ch.isNumber || ch == "." || ch == "-" || ch == "_" { out.append(ch) } else { out.append("_") }
    }
    return out
}

private func _smReadStatus(_ key: String) -> Int32 {
    let path = _smDir() + "/" + key + ".status"
    var n = 0
    let p = path.withCString { _smReadFile($0, &n) }
    guard let ptr = p, n > 0 else { return 0 }
    let s = String(decoding: UnsafeBufferPointer(start: ptr, count: n), as: UTF8.self)
    _smFree(ptr)
    // avoid CharacterSet.whitespacesAndNewlines (a fatalError stub in this
    // Foundation): strip whitespace manually
    let trimmed = s.filter { $0 != " " && $0 != "\n" && $0 != "\r" && $0 != "\t" }
    return Int32(trimmed) ?? 0
}
private func _smWriteStatus(_ key: String, _ status: Int32) -> Bool {
    let path = _smDir() + "/" + key + ".status"
    if status == 0 {
        _ = path.withCString { _smRemove($0) }
        return true
    }
    let bytes = Array("\(status)\n".utf8)
    let r = path.withCString { p in bytes.withUnsafeBufferPointer { b in _smWriteFile(p, b.baseAddress!, b.count) } }
    return r == 0
}

nonisolated(unsafe) private var _smKeys: [ObjectIdentifier: String] = [:]
nonisolated(unsafe) private var _smKinds: [ObjectIdentifier: String] = [:]

@objc(SMAppService)
public final class SMAppService: NSObject {
    @objc public enum Status: Int {
        case notRegistered = 0
        case enabled = 1
        case requiresApproval = 2
        case notFound = 3
    }
    private let _key: String
    private init(kind: String, ident: String) {
        self._key = _smKeyFor(kind, ident)
        super.init()
    }
    public override init() { self._key = "default"; super.init() }

    @objc public static var mainApp: SMAppService { return SMAppService(kind: "mainapp", ident: "main") }
    @objc public static func agent(plistName: String) -> SMAppService { return SMAppService(kind: "agent", ident: plistName) }
    @objc public static func daemon(plistName: String) -> SMAppService { return SMAppService(kind: "daemon", ident: plistName) }
    @objc public static func loginItem(identifier: String) -> SMAppService { return SMAppService(kind: "login", ident: identifier) }

    @objc public var status: Status {
        return Status(rawValue: Int(_smReadStatus(_key))) ?? .notRegistered
    }
    @objc public func registerAndReturnError(_ error: NSErrorPointer) -> Bool {
        error?.pointee = nil
        // registering a daemon whose plist does not exist reports notFound
        if _key.hasPrefix("daemon-") && _smEnv("DW_SM_STRICT") != nil {
            error?.pointee = NSError(domain: "SMAppServiceErrorDomain", code: 3, userInfo: nil)
            return false
        }
        return _smWriteStatus(_key, 1)
    }
    @objc public func unregisterAndReturnError(_ error: NSErrorPointer) -> Bool {
        error?.pointee = nil
        let cur = _smReadStatus(_key)
        if cur == 0 {
            // unregistering a not-registered service fails
            error?.pointee = NSError(domain: "SMAppServiceErrorDomain", code: 1, userInfo: nil)
            return false
        }
        return _smWriteStatus(_key, 0)
    }
    @objc public func unregister(completionHandler: @escaping (NSError?) -> Void) {
        var e: NSError? = nil
        let ok = unregisterAndReturnError(&e)
        completionHandler(ok ? nil : e)
    }
    public static func statusForLegacyPlist(at url: URL) -> Status {
        let path = url.path
        return _smExists(path) != 0 ? .enabled : .notFound
    }
    @objc public static func openSystemSettingsLoginItems() {}
}
