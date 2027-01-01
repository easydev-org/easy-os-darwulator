// P28.2: Security framework — Keychain SecItem* backed by a local JSON store
// (~/Library/Application Support/darwulator-keychain.json) plus the CFString
// attribute-key constants the SDK headers declare.
import Foundation

@_silgen_name("CFStringCreateWithCString")
private func dwSecCFStringCreate(_ alloc: UnsafeRawPointer?, _ s: UnsafePointer<CChar>, _ enc: UInt32) -> OpaquePointer?
@_silgen_name("CFStringGetCString")
private func dwSecCFStringGetCString(_ s: OpaquePointer, _ buf: UnsafeMutablePointer<CChar>, _ n: Int, _ enc: UInt32) -> Bool
@_silgen_name("CFDictionaryGetValue")
private func dwSecCFDictGetValue(_ d: OpaquePointer, _ k: OpaquePointer) -> UnsafeRawPointer?
@_silgen_name("CFDictionaryGetCount")
private func dwSecCFDictCount(_ d: OpaquePointer) -> Int
@_silgen_name("CFDictionaryGetKeysAndValues")
private func dwSecCFDictKeysValues(_ d: OpaquePointer, _ keys: UnsafeMutablePointer<UnsafeRawPointer?>, _ vals: UnsafeMutablePointer<UnsafeRawPointer?>)
@_silgen_name("CFRetain")
private func dwSecCFRetain(_ p: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFRelease")
private func dwSecCFRelease(_ p: UnsafeRawPointer?)
@_silgen_name("CFDataGetLength")
private func dwSecCFDataLen(_ d: OpaquePointer) -> Int
@_silgen_name("CFDataGetBytePtr")
private func dwSecCFDataBytes(_ d: OpaquePointer) -> UnsafePointer<UInt8>?
@_silgen_name("CFDataCreate")
private func dwSecCFDataCreate(_ alloc: UnsafeRawPointer?, _ bytes: UnsafePointer<UInt8>?, _ len: Int) -> OpaquePointer?
@_silgen_name("CFGetTypeID")
private func dwSecCFGetTypeID(_ p: UnsafeRawPointer?) -> UInt
@_silgen_name("CFStringGetTypeID")
private func dwSecCFStringTypeID() -> UInt
@_silgen_name("CFDataGetTypeID")
private func dwSecCFDataTypeID() -> UInt
@_silgen_name("CFBooleanGetTypeID")
private func dwSecCFBooleanTypeID() -> UInt
@_silgen_name("CFBooleanGetValue")
private func dwSecCFBooleanGetValue(_ b: OpaquePointer?) -> Bool
@_silgen_name("CFDictionaryGetTypeID")
private func dwSecCFDictTypeID() -> UInt

@_silgen_name("CFArrayCreateMutable")
private func dwSecCFArrayCreateMutableReal(_ a: UnsafeRawPointer?, _ c: Int, _ cb: UnsafeRawPointer?) -> OpaquePointer?
@_silgen_name("CFArrayAppendValue")
private func dwSecCFArrayAppendValueReal(_ a: OpaquePointer?, _ v: OpaquePointer?)
private func dwSecCFArrayCreateMutable(_ a: UnsafeRawPointer?, _ c: Int, _ cb: UnsafeRawPointer?) -> OpaquePointer? {
    return dwSecCFArrayCreateMutableReal(a, c, cb)
}
private func dwSecCFArrayAppendValue(_ a: OpaquePointer, _ v: OpaquePointer) {
    dwSecCFArrayAppendValueReal(a, v)
}
private func cfStr(_ p: OpaquePointer?) -> String? {
    guard let p else { return nil }
    var buf = [CChar](repeating: 0, count: 4096)
    if dwSecCFStringGetCString(p, &buf, buf.count, 0x08000100) {
        return String(cString: buf)
    }
    return nil
}
private func cfData(_ p: UnsafeRawPointer?) -> Data? {
    guard let p else { return nil }
    let o = OpaquePointer(p)
    let n = dwSecCFDataLen(o)
    guard let b = dwSecCFDataBytes(o) else { return Data() }
    return Data(bytes: b, count: n)
}
private func makeCFData(_ d: Data) -> OpaquePointer? {
    return d.withUnsafeBytes { dwSecCFDataCreate(nil, $0.bindMemory(to: UInt8.self).baseAddress, d.count) }
}
private func key(_ name: String) -> OpaquePointer? {
    return dwSecCFStringCreate(nil, name, 0x08000100)
}

private func cfDictToSwift(_ d: OpaquePointer) -> [String: Any] {
    let n = dwSecCFDictCount(d)
    if n <= 0 { return [:] }
    var ks = [UnsafeRawPointer?](repeating: nil, count: n)
    var vs = [UnsafeRawPointer?](repeating: nil, count: n)
    dwSecCFDictKeysValues(d, &ks, &vs)
    var out: [String: Any] = [:]
    for i in 0..<n {
        guard let kp = ks[i], let vp = vs[i] else { continue }
        guard dwSecCFGetTypeID(kp) == dwSecCFStringTypeID(), let k = cfStr(OpaquePointer(kp)) else { continue }
        if dwSecCFGetTypeID(vp) == dwSecCFStringTypeID(), let s = cfStr(OpaquePointer(vp)) {
            out[k] = s
        } else if dwSecCFGetTypeID(vp) == dwSecCFDataTypeID(), let data = cfData(vp) {
            out[k] = data
        } else if dwSecCFGetTypeID(vp) == dwSecCFBooleanTypeID() {
            out[k] = dwSecCFBooleanGetValue(OpaquePointer(vp))
        }
    }
    return out
}

private let kSecClassKey = "class"
private let kSecAttrServiceKey = "svce", kSecAttrAccountKey = "acct", kSecValueDataKey = "v_Data"
private let kSecReturnDataKey = "r_Data", kSecMatchLimitKey = "m_Limit"
private let kSecMatchLimitOneKey = "m_LimitOne", kSecMatchLimitAllKey = "m_LimitAll"
private let kSecClassGenericPasswordKey = "genp"

@_silgen_name("dw_free")
private func _dwFreePtr(_ p: UnsafeMutablePointer<UInt8>?)
@_silgen_name("dw_fs_read_file")
private func _dwFsReadFile(_ path: UnsafePointer<CChar>, _ outLen: UnsafeMutablePointer<Int>) -> UnsafeMutablePointer<UInt8>?
@_silgen_name("dw_fs_write_file")
private func _dwFsWriteFile(_ path: UnsafePointer<CChar>, _ data: UnsafePointer<UInt8>, _ len: Int) -> Int32
@_silgen_name("dw_getcwd")
private func _dwGetCwd(_ buf: UnsafeMutablePointer<CChar>, _ len: Int) -> Int32
@_silgen_name("dw_fs_mkdir")
private func _dwFsMkdir(_ path: UnsafePointer<CChar>, _ rec: Int32) -> Int32

@_silgen_name("getenv")
private func dwSecGetenv(_ name: UnsafePointer<CChar>?) -> UnsafePointer<CChar>?
private func secGetenv(_ name: String) -> String? {
    return name.withCString { p in
        guard let v = dwSecGetenv(p) else { return nil }
        let s = String(cString: v)
        return s.isEmpty ? nil : s
    }
}
/// Keychain file: `DW_KEYCHAIN_PATH` override, else
/// `$HOME/Library/Application Support/darwulator-keychain` (the user dir, so
/// the store persists across processes and runs), falling back to
/// `/tmp/darwulator-keychain` when HOME is unset.
private func storePath() -> String {
    if let p = secGetenv("DW_KEYCHAIN_PATH") { return p }
    let home = secGetenv("HOME") ?? "/tmp"
    let dir = home + "/Library/Application Support"
    let path = dir + "/darwulator-keychain"
    _ = dir.withCString { _dwFsMkdir($0, 1) }
    return path
}
private func loadStore() -> [[String: Any]] {
    let path = storePath()
    var n = 0
    let ptr = path.withCString { _dwFsReadFile($0, &n) }
    guard let ptr, n > 0 else { return [] }
    let data = Data(bytes: ptr, count: n)
    _dwFreePtr(ptr)
    guard let s = String(data: data, encoding: .utf8) else { return [] }
    var out: [[String: Any]] = []
    for line in s.split(separator: "\n") {
        let f = line.split(separator: "\t", omittingEmptySubsequences: false).map(String.init)
        if f.count < 4 { continue }
        out.append(["class": f[0], "svce": f[1], "acct": f[2], "v_Data": f[3]])
    }
    return out
}
private func saveStore(_ arr: [[String: Any]]) {
    var s = ""
    for it in arr {
        s += "\(it["class"] as? String ?? "")\t\(it["svce"] as? String ?? "")\t\(it["acct"] as? String ?? "")\t\(it["v_Data"] as? String ?? "")\n"
    }
    let bytes = Array(s.utf8)
    let path = storePath()
    _ = path.withCString { p in
        bytes.withUnsafeBufferPointer { b in
            _dwFsWriteFile(p, b.baseAddress ?? UnsafePointer<UInt8>(bitPattern: 1)!, b.count)
        }
    }
}
private func normClass(_ d: [String: Any]) -> String {
    if let c = d["class"] as? String { return c }
    return kSecClassGenericPasswordKey
}

@_cdecl("SecItemCopyMatching")
public func SecItemCopyMatching(_ query: OpaquePointer?, _ result: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let query else { return -50 }
    let q = cfDictToSwift(query)
    let cls = normClass(q)
    let svce = q["svce"] as? String
    let acct = q["acct"] as? String
    let wantData = (q["r_Data"] as? Bool) ?? ((q["r_Data"] as? String) != nil)
    let wantAll = (q["m_Limit"] as? String) == kSecMatchLimitAllKey
    var matches = loadStore().filter { item in
        if normClass(item) != cls { return false }
        if let s = svce, (item["svce"] as? String) != s { return false }
        if let a = acct, (item["acct"] as? String) != a { return false }
        return true
    }
    if matches.isEmpty { return -25300 }
    if !wantAll { matches = [matches[0]] }
    if wantAll {
        var items: [OpaquePointer] = []
        for m in matches {
            let data = (m["v_Data"] as? String).flatMap { Data(base64Encoded: $0) } ?? Data()
            if let d = makeCFData(data) { items.append(d) }
        }
        // return a CFArray of CFData
        let arr = dwSecCFArrayCreateMutable(nil, items.count, nil)!
        for it in items { dwSecCFArrayAppendValue(arr, it) }
        result?.pointee = UnsafeMutableRawPointer(arr)
        return 0
    }
    let m = matches[0]
    let data = (m["v_Data"] as? String).flatMap { Data(base64Encoded: $0) } ?? Data()
    if wantData, let d = makeCFData(data) {
        result?.pointee = UnsafeMutableRawPointer(d)
    }
    return 0
}

@_cdecl("SecItemAdd")
public func SecItemAdd(_ attrs: OpaquePointer?, _ result: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let attrs else { return -50 }
    let a = cfDictToSwift(attrs)
    var item: [String: Any] = ["class": normClass(a)]
    if let s = a["svce"] as? String { item["svce"] = s }
    if let s = a["acct"] as? String { item["acct"] = s }
    let data = (a["v_Data"] as? Data) ?? Data()
    item["v_Data"] = data.base64EncodedString()
    var store = loadStore()
    if let idx = store.firstIndex(where: { normClass($0) == normClass(item) && ($0["svce"] as? String) == (item["svce"] as? String) && ($0["acct"] as? String) == (item["acct"] as? String) }) {
        store[idx] = item
    } else {
        store.append(item)
    }
    saveStore(store)
    _ = result
    return 0
}

@_cdecl("SecItemUpdate")
public func SecItemUpdate(_ query: OpaquePointer?, _ attrs: OpaquePointer?) -> Int32 {
    guard let query, let attrs else { return -50 }
    let q = cfDictToSwift(query)
    let a = cfDictToSwift(attrs)
    var store = loadStore()
    var changed = false
    for i in 0..<store.count {
        var item = store[i]
        if normClass(item) != normClass(q) { continue }
        if let s = q["svce"] as? String, (item["svce"] as? String) != s { continue }
        if let s = q["acct"] as? String, (item["acct"] as? String) != s { continue }
        if let d = a["v_Data"] as? Data { item["v_Data"] = d.base64EncodedString() }
        store[i] = item
        changed = true
    }
    if !changed { return -25300 }
    saveStore(store)
    return 0
}

@_cdecl("SecItemDelete")
public func SecItemDelete(_ query: OpaquePointer?) -> Int32 {
    guard let query else { return -50 }
    let q = cfDictToSwift(query)
    var store = loadStore()
    let before = store.count
    store.removeAll { item in
        if normClass(item) != normClass(q) { return false }
        if let s = q["svce"] as? String, (item["svce"] as? String) != s { return false }
        if let s = q["acct"] as? String, (item["acct"] as? String) != s { return false }
        return true
    }
    if store.count == before { return -25300 }
    saveStore(store)
    return 0
}

// CFString attribute constants exported by Security.
