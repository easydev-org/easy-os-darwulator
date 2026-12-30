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
