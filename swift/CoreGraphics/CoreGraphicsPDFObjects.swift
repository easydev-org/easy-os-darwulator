// P2.1: CGPDF object model (dictionary / array / stream / string / content
// stream / scanner) — a tiny parsed representation of PDF syntax so clients
// can walk a page's /Resources, /MediaBox, /Rotate, /Contents, strings etc.
import Foundation

// ---- side tables ----------------------------------------------------------
nonisolated(unsafe) private var _dwPDFDicts: [ObjectIdentifier: [String: _DwPDFVal]] = [:]
nonisolated(unsafe) private var _dwPDFArrays: [ObjectIdentifier: [_DwPDFVal]] = [:]
nonisolated(unsafe) private var _dwPDFStreams: [ObjectIdentifier: (dict: [String: _DwPDFVal], data: [UInt8])] = [:]
nonisolated(unsafe) private var _dwPDFStrings: [ObjectIdentifier: [UInt8]] = [:]
nonisolated(unsafe) private var _dwPDFContent: [ObjectIdentifier: (page: CGPDFPage?, stream: CGPDFStreamRef?, resources: CGPDFDictionaryRef?, parent: CGPDFContentStreamRef?)] = [:]
nonisolated(unsafe) private var _dwPDFTables: [ObjectIdentifier: [String: UnsafeMutableRawPointer]] = [:]
nonisolated(unsafe) private var _dwPDFScanners: [ObjectIdentifier: (cs: CGPDFContentStreamRef?, table: CGPDFOperatorTableRef?, info: UnsafeMutableRawPointer?, stack: [_DwPDFVal], stopped: Bool)] = [:]
nonisolated(unsafe) private var _dwPDFObjs: [ObjectIdentifier: _DwPDFVal] = [:]
nonisolated(unsafe) private var _dwPDFCStrings: [ObjectIdentifier: UnsafeMutablePointer<CChar>] = [:]

indirect enum _DwPDFVal {
    case null
    case bool(Bool)
    case int(Int)
    case real(Double)
    case name(String)
    case string([UInt8])
    case array([_DwPDFVal])
    case dict([String: _DwPDFVal])
    case stream(dict: [String: _DwPDFVal], data: [UInt8])
}

// ---- minimal PDF tokenizer/parser -----------------------------------------
struct _DwPDFLexer {
    let b: [UInt8]
    var i: Int
    init(_ bytes: [UInt8], _ start: Int = 0) { b = bytes; i = start }
    mutating func skipWS() {
        while i < b.count {
            let c = b[i]
            if c == 32 || c == 10 || c == 13 || c == 9 || c == 0 { i += 1; continue }
            if c == 37 { while i < b.count && b[i] != 10 && b[i] != 13 { i += 1 }; continue } // % comment
            break
        }
    }
    mutating func token() -> String? {
        skipWS()
        if i >= b.count { return nil }
        let c = b[i]
        if c == 40 { // '(' literal string
            var s = [UInt8](); i += 1; var depth = 1
            while i < b.count && depth > 0 {
                let ch = b[i]
                if ch == 92 { i += 1; if i < b.count { s.append(b[i]); i += 1 }; continue }
                if ch == 40 { depth += 1 } else if ch == 41 { depth -= 1; if depth == 0 { i += 1; break } }
                s.append(ch); i += 1
            }
            return "(" + String(decoding: s, as: UTF8.self)
        }
        if c == 60 { // '<' hex string or '<<' dict
            if i + 1 < b.count && b[i + 1] == 60 { i += 2; return "<<" }
            i += 1
            var hex = [UInt8]()
            while i < b.count && b[i] != 62 { if let d = _hex(b[i]) { hex.append(d) }; i += 1 }
            if i < b.count { i += 1 }
            var bytes = [UInt8](); var k = 0
            while k < hex.count { let hi = hex[k]; let lo = k + 1 < hex.count ? hex[k + 1] : 0; bytes.append(hi << 4 | lo); k += 2 }
            return "<" + String(decoding: bytes, as: UTF8.self)
        }
        if c == 62 && i + 1 < b.count && b[i + 1] == 62 { i += 2; return ">>" }
        if c == 91 { i += 1; return "[" }
        if c == 93 { i += 1; return "]" }
        if c == 47 { // /Name
            i += 1
            var n = [UInt8]()
            while i < b.count {
                let ch = b[i]
                if ch == 32 || ch == 10 || ch == 13 || ch == 9 || ch == 47 || ch == 91 || ch == 93 || ch == 60 || ch == 62 || ch == 40 || ch == 41 { break }
                n.append(ch); i += 1
            }
            return "/" + String(decoding: n, as: UTF8.self)
        }
        var t = [UInt8]()
        while i < b.count {
            let ch = b[i]
            if ch == 32 || ch == 10 || ch == 13 || ch == 9 || ch == 47 || ch == 91 || ch == 93 || ch == 60 || ch == 62 || ch == 40 || ch == 41 { break }
            t.append(ch); i += 1
        }
        return String(decoding: t, as: UTF8.self)
    }
    func _hex(_ c: UInt8) -> UInt8? {
        if c >= 48 && c <= 57 { return c - 48 }
        if c >= 65 && c <= 70 { return c - 55 }
        if c >= 97 && c <= 102 { return c - 87 }
        return nil
    }
}

func _dwPDFParseVal(_ lx: inout _DwPDFLexer) -> _DwPDFVal? {
    guard let t = lx.token() else { return nil }
    if t == "<<" {
        var d: [String: _DwPDFVal] = [:]
        while let k = lx.token() {
            if k == ">>" { break }
            guard k.hasPrefix("/") else { continue }
            let key = String(k.dropFirst())
            if let v = _dwPDFParseVal(&lx) { d[key] = v }
        }
        return .dict(d)
    }
    if t == "[" {
        var a: [_DwPDFVal] = []
        while let v = _dwPDFParseVal(&lx) { a.append(v) }
        return .array(a)
    }
    if t.hasPrefix("/") { return .name(String(t.dropFirst())) }
    if t == "true" { return .bool(true) }
    if t == "false" { return .bool(false) }
    if t == "null" { return .null }
    if t.hasPrefix("(") { return .string(Array(t.dropFirst().utf8)) }
    if t.hasPrefix("<") { return .string(Array(t.dropFirst().utf8)) }
    if let iv = Int(t) { return .int(iv) }
    if let dv = Double(t) { return .real(dv) }
    // indirect reference "N G R": skip G and R
    if Int(t) != nil { _ = lx.token(); _ = lx.token() }
    return .null
}

func _dwPDFParseObjects(_ bytes: [UInt8], start: Int) -> [String: _DwPDFVal] {
    // parse the dictionary/array that starts at/after `start`
    var lx = _DwPDFLexer(bytes, start)
    _ = lx.skipWS()
    // skip whitespace
    while lx.i < bytes.count && (bytes[lx.i] == 32 || bytes[lx.i] == 10 || bytes[lx.i] == 13 || bytes[lx.i] == 9) { lx.i += 1 }
    guard let v = _dwPDFParseVal(&lx) else { return [:] }
    switch v {
    case .dict(let d): return d
    case .array(let a): return ["_array": .array(a)]
    default: return [:]
    }
}

// ---- object wrappers -------------------------------------------------------
private func _objPtr(_ v: _DwPDFVal) -> CGPDFObjectRef? {
    let box = _DwPDFObjBox()
    _dwPDFObjs[ObjectIdentifier(box)] = v
    return OpaquePointer(Unmanaged.passRetained(box).toOpaque())
}
final class _DwPDFObjBox {}

private func _valOf(_ o: CGPDFObjectRef?) -> _DwPDFVal? {
    guard let p = o else { return nil }
    let box = Unmanaged<_DwPDFObjBox>.fromOpaque(UnsafeRawPointer(p)).takeUnretainedValue()
    return _dwPDFObjs[ObjectIdentifier(box)]
}
private func _dictPtr(_ d: [String: _DwPDFVal]) -> CGPDFDictionaryRef? {
    let box = _DwPDFDictBox()
    _dwPDFDicts[ObjectIdentifier(box)] = d
    return OpaquePointer(Unmanaged.passRetained(box).toOpaque())
}
private func _arrayPtr(_ a: [_DwPDFVal]) -> CGPDFArrayRef? {
    let box = _DwPDFArrBox()
    _dwPDFArrays[ObjectIdentifier(box)] = a
    return OpaquePointer(Unmanaged.passRetained(box).toOpaque())
}
private func _streamPtr(_ s: (dict: [String: _DwPDFVal], data: [UInt8])) -> CGPDFStreamRef? {
    let box = _DwPDFStreamBox()
    _dwPDFStreams[ObjectIdentifier(box)] = s
    return OpaquePointer(Unmanaged.passRetained(box).toOpaque())
}
private func _stringPtr(_ bytes: [UInt8]) -> CGPDFStringRef? {
    let box = _DwPDFStrBox()
    _dwPDFStrings[ObjectIdentifier(box)] = bytes
    return OpaquePointer(Unmanaged.passRetained(box).toOpaque())
}
final class _DwPDFDictBox {}
final class _DwPDFArrBox {}
final class _DwPDFStreamBox {}
final class _DwPDFStrBox {}

private func _dictOf(_ d: CGPDFDictionaryRef?) -> [String: _DwPDFVal]? {
    guard let p = d else { return nil }
    let box = Unmanaged<_DwPDFDictBox>.fromOpaque(UnsafeRawPointer(p)).takeUnretainedValue()
    return _dwPDFDicts[ObjectIdentifier(box)]
}
private func _arrOf(_ a: CGPDFArrayRef?) -> [_DwPDFVal]? {
    guard let p = a else { return nil }
    let box = Unmanaged<_DwPDFArrBox>.fromOpaque(UnsafeRawPointer(p)).takeUnretainedValue()
    return _dwPDFArrays[ObjectIdentifier(box)]
}

// ---- CGPDFDictionaryGet* ---------------------------------------------------
public func CGPDFDictionaryGetCount(_ d: CGPDFDictionaryRef?) -> Int { return _dictOf(d)?.count ?? 0 }

public func CGPDFDictionaryGetInteger(_ d: CGPDFDictionaryRef?, _ key: UnsafePointer<CChar>?, _ out: UnsafeMutablePointer<CGPDFInteger>?) -> Bool {
    guard let d = d, let key = key, let dict = _dictOf(d) else { return false }
    let k = String(cString: key)
    switch dict[k] {
    case .int(let v)?: out?.pointee = v; return true
    case .real(let v)?: out?.pointee = Int(v); return true
    default: return false
    }
}
public func CGPDFDictionaryGetNumber(_ d: CGPDFDictionaryRef?, _ key: UnsafePointer<CChar>?, _ out: UnsafeMutablePointer<CGPDFReal>?) -> Bool {
    guard let d = d, let key = key, let dict = _dictOf(d) else { return false }
    switch dict[String(cString: key)] {
    case .int(let v)?: out?.pointee = CGFloat(v); return true
    case .real(let v)?: out?.pointee = CGFloat(v); return true
    default: return false
    }
}
public func CGPDFDictionaryGetBoolean(_ d: CGPDFDictionaryRef?, _ key: UnsafePointer<CChar>?, _ out: UnsafeMutablePointer<CGPDFBoolean>?) -> Bool {
    guard let d = d, let key = key, let dict = _dictOf(d) else { return false }
    if case .bool(let v)? = dict[String(cString: key)] { out?.pointee = v ? 1 : 0; return true }
    return false
}
public func CGPDFDictionaryGetName(_ d: CGPDFDictionaryRef?, _ key: UnsafePointer<CChar>?, _ out: UnsafeMutablePointer<UnsafePointer<CChar>?>?) -> Bool {
    guard let d = d, let key = key, let dict = _dictOf(d) else { return false }
    guard case .name(let n)? = dict[String(cString: key)] else { return false }
    out?.pointee = _cstr(n)
    return true
}
public func CGPDFDictionaryGetString(_ d: CGPDFDictionaryRef?, _ key: UnsafePointer<CChar>?, _ out: UnsafeMutablePointer<CGPDFStringRef?>?) -> Bool {
    guard let d = d, let key = key, let dict = _dictOf(d) else { return false }
    guard case .string(let s)? = dict[String(cString: key)] else { return false }
    out?.pointee = _stringPtr(s)
    return true
}
public func CGPDFDictionaryGetArray(_ d: CGPDFDictionaryRef?, _ key: UnsafePointer<CChar>?, _ out: UnsafeMutablePointer<CGPDFArrayRef?>?) -> Bool {
    guard let d = d, let key = key, let dict = _dictOf(d) else { return false }
    guard case .array(let a)? = dict[String(cString: key)] else { return false }
    out?.pointee = _arrayPtr(a)
    return true
}
public func CGPDFDictionaryGetDictionary(_ d: CGPDFDictionaryRef?, _ key: UnsafePointer<CChar>?, _ out: UnsafeMutablePointer<CGPDFDictionaryRef?>?) -> Bool {
    guard let d = d, let key = key, let dict = _dictOf(d) else { return false }
    guard case .dict(let sub)? = dict[String(cString: key)] else { return false }
    out?.pointee = _dictPtr(sub)
    return true
}
public func CGPDFDictionaryGetStream(_ d: CGPDFDictionaryRef?, _ key: UnsafePointer<CChar>?, _ out: UnsafeMutablePointer<CGPDFStreamRef?>?) -> Bool {
    guard let d = d, let key = key, let dict = _dictOf(d) else { return false }
    guard case .stream(let sd, let data)? = dict[String(cString: key)] else { return false }
    out?.pointee = _streamPtr((sd, data))
    return true
}
public func CGPDFDictionaryGetObject(_ d: CGPDFDictionaryRef?, _ key: UnsafePointer<CChar>?, _ out: UnsafeMutablePointer<CGPDFObjectRef?>?) -> Bool {
    guard let d = d, let key = key, let dict = _dictOf(d) else { return false }
    guard let v = dict[String(cString: key)] else { return false }
    out?.pointee = _objPtr(v)
    return true
}
public func CGPDFDictionaryApplyBlock(_ d: CGPDFDictionaryRef?, _ block: @escaping CGPDFDictionaryApplierBlock, _ info: UnsafeMutableRawPointer?) {
    guard let d = d, let dict = _dictOf(d) else { return }
    for (k, v) in dict {
        var cont = true
        if let obj = _objPtr(v) { k.withCString { kp in cont = block(kp, obj, info) } }
        if !cont { break }
    }
}
public func CGPDFDictionaryApplyFunction(_ d: CGPDFDictionaryRef?, _ fn: CGPDFDictionaryApplierFunction, _ info: UnsafeMutableRawPointer?) {
    guard let d = d, let dict = _dictOf(d) else { return }
    for (k, v) in dict { if let obj = _objPtr(v) { k.withCString { fn($0, obj, info) } } }
}

// ---- CGPDFArrayGet* --------------------------------------------------------
public func CGPDFArrayGetCount(_ a: CGPDFArrayRef?) -> Int { return _arrOf(a)?.count ?? 0 }
public func CGPDFArrayGetInteger(_ a: CGPDFArrayRef?, _ idx: Int, _ out: UnsafeMutablePointer<CGPDFInteger>?) -> Bool {
    guard let arr = _arrOf(a), idx >= 0, idx < arr.count else { return false }
    switch arr[idx] { case .int(let v): out?.pointee = v; return true; case .real(let v): out?.pointee = Int(v); return true; default: return false }
}
public func CGPDFArrayGetNumber(_ a: CGPDFArrayRef?, _ idx: Int, _ out: UnsafeMutablePointer<CGPDFReal>?) -> Bool {
    guard let arr = _arrOf(a), idx >= 0, idx < arr.count else { return false }
    switch arr[idx] { case .int(let v): out?.pointee = CGFloat(v); return true; case .real(let v): out?.pointee = CGFloat(v); return true; default: return false }
}
public func CGPDFArrayGetName(_ a: CGPDFArrayRef?, _ idx: Int, _ out: UnsafeMutablePointer<UnsafePointer<CChar>?>?) -> Bool {
    guard let arr = _arrOf(a), idx >= 0, idx < arr.count else { return false }
    guard case .name(let n) = arr[idx] else { return false }
    out?.pointee = _cstr(n); return true
}
public func CGPDFArrayGetString(_ a: CGPDFArrayRef?, _ idx: Int, _ out: UnsafeMutablePointer<CGPDFStringRef?>?) -> Bool {
    guard let arr = _arrOf(a), idx >= 0, idx < arr.count else { return false }
    guard case .string(let s) = arr[idx] else { return false }
    out?.pointee = _stringPtr(s); return true
}
public func CGPDFArrayGetBoolean(_ a: CGPDFArrayRef?, _ idx: Int, _ out: UnsafeMutablePointer<CGPDFBoolean>?) -> Bool {
    guard let arr = _arrOf(a), idx >= 0, idx < arr.count else { return false }
    if case .bool(let v) = arr[idx] { out?.pointee = v ? 1 : 0; return true }
    return false
}
public func CGPDFArrayGetDictionary(_ a: CGPDFArrayRef?, _ idx: Int, _ out: UnsafeMutablePointer<CGPDFDictionaryRef?>?) -> Bool {
    guard let arr = _arrOf(a), idx >= 0, idx < arr.count else { return false }
    guard case .dict(let d) = arr[idx] else { return false }
    out?.pointee = _dictPtr(d); return true
}
public func CGPDFArrayGetArray(_ a: CGPDFArrayRef?, _ idx: Int, _ out: UnsafeMutablePointer<CGPDFArrayRef?>?) -> Bool {
    guard let arr = _arrOf(a), idx >= 0, idx < arr.count else { return false }
    guard case .array(let sub) = arr[idx] else { return false }
    out?.pointee = _arrayPtr(sub); return true
}
public func CGPDFArrayGetStream(_ a: CGPDFArrayRef?, _ idx: Int, _ out: UnsafeMutablePointer<CGPDFStreamRef?>?) -> Bool {
    guard let arr = _arrOf(a), idx >= 0, idx < arr.count else { return false }
    guard case .stream(let sd, let data) = arr[idx] else { return false }
    out?.pointee = _streamPtr((sd, data)); return true
}
public func CGPDFArrayGetObject(_ a: CGPDFArrayRef?, _ idx: Int, _ out: UnsafeMutablePointer<CGPDFObjectRef?>?) -> Bool {
    guard let arr = _arrOf(a), idx >= 0, idx < arr.count else { return false }
    out?.pointee = _objPtr(arr[idx]); return true
}
public func CGPDFArrayGetNull(_ a: CGPDFArrayRef?, _ idx: Int) -> Bool {
    guard let arr = _arrOf(a), idx >= 0, idx < arr.count else { return false }
    if case .null = arr[idx] { return true }
    return false
}
public func CGPDFArrayApplyBlock(_ a: CGPDFArrayRef?, _ block: @escaping CGPDFArrayApplierBlock, _ info: UnsafeMutableRawPointer?) {
    guard let arr = _arrOf(a) else { return }
    for (i, v) in arr.enumerated() { if let obj = _objPtr(v) { if !block(i, obj, info) { break } } }
}

// ---- CGPDFStream / CGPDFString --------------------------------------------
public func CGPDFStreamGetDictionary(_ s: CGPDFStreamRef?) -> CGPDFDictionaryRef? {
    guard let p = s else { return nil }
    let box = Unmanaged<_DwPDFStreamBox>.fromOpaque(UnsafeRawPointer(p)).takeUnretainedValue()
    guard let st = _dwPDFStreams[ObjectIdentifier(box)] else { return nil }
    return _dictPtr(st.dict)
}
public func CGPDFStreamCopyData(_ s: CGPDFStreamRef?, _ format: UnsafeMutablePointer<CGPDFDataFormat>?) -> CFData? {
    guard let p = s else { return nil }
    let box = Unmanaged<_DwPDFStreamBox>.fromOpaque(UnsafeRawPointer(p)).takeUnretainedValue()
    guard let st = _dwPDFStreams[ObjectIdentifier(box)] else { return nil }
    format?.pointee = CGPDFDataFormat.raw
    let d = NSMutableData()
    if !st.data.isEmpty { st.data.withUnsafeBytes { _ = d.append($0.bindMemory(to: UInt8.self).baseAddress!, length: st.data.count) } }
    return d
}
public func CGPDFStringGetBytePtr(_ s: CGPDFStringRef?) -> UnsafePointer<UInt8>? {
    guard let p = s else { return nil }
    let box = Unmanaged<_DwPDFStrBox>.fromOpaque(UnsafeRawPointer(p)).takeUnretainedValue()
    guard let bytes = _dwPDFStrings[ObjectIdentifier(box)] else { return nil }
    let buf = UnsafeMutablePointer<UInt8>.allocate(capacity: bytes.count + 1)
    for (i, b) in bytes.enumerated() { buf[i] = b }
    buf[bytes.count] = 0
    return UnsafePointer(buf)
}
public func CGPDFStringCopyTextString(_ s: CGPDFStringRef?) -> CFString? {
    guard let p = s else { return nil }
    let box = Unmanaged<_DwPDFStrBox>.fromOpaque(UnsafeRawPointer(p)).takeUnretainedValue()
    guard let bytes = _dwPDFStrings[ObjectIdentifier(box)] else { return nil }
    let str = String(decoding: bytes, as: UTF8.self)
    return NSString(utf8String: str)
}

// ---- content stream + operator table + scanner ----------------------------
public func CGPDFOperatorTableCreate() -> CGPDFOperatorTableRef? {
    let box = _DwPDFTableBox()
    _dwPDFTables[ObjectIdentifier(box)] = [:]
    return OpaquePointer(Unmanaged.passRetained(box).toOpaque())
}
final class _DwPDFTableBox {}
public func CGPDFOperatorTableRetain(_ t: CGPDFOperatorTableRef?) -> CGPDFOperatorTableRef { return t! }
public func CGPDFOperatorTableRelease(_ t: CGPDFOperatorTableRef?) { }
public func CGPDFOperatorTableSetCallback(_ t: CGPDFOperatorTableRef?, _ name: UnsafePointer<CChar>?, _ cb: CGPDFOperatorCallback?) {
    guard let t = t, let name = name, let cb = cb else { return }
    let box = Unmanaged<_DwPDFTableBox>.fromOpaque(UnsafeRawPointer(t)).takeUnretainedValue()
    let key = ObjectIdentifier(box)
    let k = String(cString: name)
    var d = _dwPDFTables[key] ?? [:]
    // Store the C function pointer as a raw address and invoke it with
    // @convention(c): a plain Swift closure value has a different ABI.
    d[k] = unsafeBitCast(cb, to: UnsafeMutableRawPointer.self)
    _dwPDFTables[key] = d
}

public func CGPDFContentStreamCreateWithPage(_ page: CGPDFPage) -> CGPDFContentStreamRef {
    let box = _DwPDFCSBox()
    _dwPDFContent[ObjectIdentifier(box)] = (page, nil, nil, nil)
    return OpaquePointer(Unmanaged.passRetained(box).toOpaque())!
}
final class _DwPDFCSBox {}
public func CGPDFContentStreamCreateWithStream(_ stream: CGPDFStreamRef?, _ resources: CGPDFDictionaryRef?, _ parent: CGPDFContentStreamRef?) -> CGPDFContentStreamRef {
    let box = _DwPDFCSBox()
    _dwPDFContent[ObjectIdentifier(box)] = (nil, stream, resources, parent)
    return OpaquePointer(Unmanaged.passRetained(box).toOpaque())!
}
public func CGPDFContentStreamRetain(_ cs: CGPDFContentStreamRef?) -> CGPDFContentStreamRef { return cs! }
public func CGPDFContentStreamRelease(_ cs: CGPDFContentStreamRef?) { }
public func CGPDFContentStreamGetStreams(_ cs: CGPDFContentStreamRef?) -> CFArray? { return NSArray() }
public func CGPDFContentStreamGetResource(_ cs: CGPDFContentStreamRef?, _ category: UnsafePointer<CChar>?, _ name: UnsafePointer<CChar>?) -> CGPDFObjectRef? {
    _ = category; _ = name
    return nil
}

public func CGPDFScannerCreate(_ cs: CGPDFContentStreamRef?, _ table: CGPDFOperatorTableRef?, _ info: UnsafeMutableRawPointer?) -> CGPDFScannerRef {
    let box = _DwPDFScannerBox()
    _dwPDFScanners[ObjectIdentifier(box)] = (cs, table, info, [], false)
    return OpaquePointer(Unmanaged.passRetained(box).toOpaque())!
}
final class _DwPDFScannerBox {}
public func CGPDFScannerRetain(_ s: CGPDFScannerRef?) -> CGPDFScannerRef { return s! }
public func CGPDFScannerRelease(_ s: CGPDFScannerRef?) { }
public func CGPDFScannerGetContentStream(_ s: CGPDFScannerRef?) -> CGPDFContentStreamRef {
    guard let s = s else { return OpaquePointer(bitPattern: 1)! }
    let box = Unmanaged<_DwPDFScannerBox>.fromOpaque(UnsafeRawPointer(s)).takeUnretainedValue()
    return _dwPDFScanners[ObjectIdentifier(box)]?.cs ?? OpaquePointer(bitPattern: 1)!
}
public func CGPDFScannerStop(_ s: CGPDFScannerRef?) {
    guard let s = s else { return }
    let box = Unmanaged<_DwPDFScannerBox>.fromOpaque(UnsafeRawPointer(s)).takeUnretainedValue()
    _dwPDFScanners[ObjectIdentifier(box)]?.stopped = true
}
public func CGPDFScannerScan(_ s: CGPDFScannerRef?) -> Bool {
    guard let s = s else { return false }
    let box = Unmanaged<_DwPDFScannerBox>.fromOpaque(UnsafeRawPointer(s)).takeUnretainedValue()
    guard var rec = _dwPDFScanners[ObjectIdentifier(box)] else { return false }
    // Build the op text: from a stream (data) or from the page's content lines.
    var opsText = ""
    if let cs = rec.cs {
        let cb = Unmanaged<_DwPDFCSBox>.fromOpaque(UnsafeRawPointer(cs)).takeUnretainedValue()
        if let info = _dwPDFContent[ObjectIdentifier(cb)] {
            if let st = info.stream {
                let sb = Unmanaged<_DwPDFStreamBox>.fromOpaque(UnsafeRawPointer(st)).takeUnretainedValue()
                if let stv = _dwPDFStreams[ObjectIdentifier(sb)] { opsText = String(decoding: stv.data, as: UTF8.self) }
            } else if let page = info.page, let lines = _dwPDFPageContentLines(page) {
                opsText = lines.joined(separator: "\n")
            }
        }
    }
    guard let table = rec.table else { return false }
    let tb = Unmanaged<_DwPDFTableBox>.fromOpaque(UnsafeRawPointer(table)).takeUnretainedValue()
    let callbacks = _dwPDFTables[ObjectIdentifier(tb)] ?? [:]

    // tokenize: operands push onto the stack; operator names invoke callbacks
    let tokens = opsText.split(whereSeparator: { $0 == " " || $0 == "\n" || $0 == "\r" || $0 == "\t" }).map { String($0) }
    for t in tokens {
        guard var cur = _dwPDFScanners[ObjectIdentifier(box)], !cur.stopped else { break }
        if let raw = callbacks[t] {
            typealias OpCB = @convention(c) (CGPDFScannerRef?, UnsafeMutableRawPointer?) -> Void
            let fn = unsafeBitCast(raw, to: OpCB.self)
            fn(s, cur.info)
            continue
        }
        if let n = _pdfParseNum(t) { cur.stack.append(.real(Double(n))) }
        else if t.hasPrefix("/") { cur.stack.append(.name(String(t.dropFirst()))) }
        else if t.hasPrefix("(") { cur.stack.append(.string(Array(t.dropFirst().utf8))) }
        else if t == "true" { cur.stack.append(.bool(true)) }
        else if t == "false" { cur.stack.append(.bool(false)) }
        _dwPDFScanners[ObjectIdentifier(box)] = cur
    }
    return true
}
private func _pdfParseNum(_ t: String) -> CGFloat? {
    let b = Array(t.utf8)
    if b.isEmpty { return nil }
    var i = 0, neg = false
    if b[i] == 45 { neg = true; i += 1 }
    var v = 0.0, frac = 0.0, scale = 1.0, any = false
    while i < b.count && b[i] >= 48 && b[i] <= 57 { v = v * 10 + Double(b[i] - 48); i += 1; any = true }
    if i < b.count && b[i] == 46 {
        i += 1
        while i < b.count && b[i] >= 48 && b[i] <= 57 { frac = frac * 10 + Double(b[i] - 48); scale *= 10; i += 1; any = true }
    }
    if !any || i != b.count { return nil }
    let r = v + frac / scale
    return CGFloat(neg ? -r : r)
}
private func _scanPop(_ s: CGPDFScannerRef?) -> _DwPDFVal? {
    guard let s = s else { return nil }
    let box = Unmanaged<_DwPDFScannerBox>.fromOpaque(UnsafeRawPointer(s)).takeUnretainedValue()
    guard var rec = _dwPDFScanners[ObjectIdentifier(box)], !rec.stack.isEmpty else { return nil }
    let v = rec.stack.removeLast()
    _dwPDFScanners[ObjectIdentifier(box)] = rec
    return v
}
public func CGPDFScannerPopNumber(_ s: CGPDFScannerRef?, _ out: UnsafeMutablePointer<CGPDFReal>?) -> Bool {
    guard let v = _scanPop(s) else { return false }
    switch v { case .real(let d): out?.pointee = CGFloat(d); return true; case .int(let i): out?.pointee = CGFloat(i); return true; default: return false }
}
public func CGPDFScannerPopInteger(_ s: CGPDFScannerRef?, _ out: UnsafeMutablePointer<CGPDFInteger>?) -> Bool {
    guard let v = _scanPop(s) else { return false }
    switch v { case .real(let d): out?.pointee = Int(d); return true; case .int(let i): out?.pointee = i; return true; default: return false }
}
public func CGPDFScannerPopName(_ s: CGPDFScannerRef?, _ out: UnsafeMutablePointer<UnsafePointer<CChar>?>?) -> Bool {
    guard let v = _scanPop(s) else { return false }
    guard case .name(let n) = v else { return false }
    out?.pointee = _cstr(n); return true
}
public func CGPDFScannerPopString(_ s: CGPDFScannerRef?, _ out: UnsafeMutablePointer<CGPDFStringRef?>?) -> Bool {
    guard let v = _scanPop(s) else { return false }
    guard case .string(let b) = v else { return false }
    out?.pointee = _stringPtr(b); return true
}
public func CGPDFScannerPopBoolean(_ s: CGPDFScannerRef?, _ out: UnsafeMutablePointer<CGPDFBoolean>?) -> Bool {
    guard let v = _scanPop(s) else { return false }
    if case .bool(let b) = v { out?.pointee = b ? 1 : 0; return true }
    return false
}
public func CGPDFScannerPopArray(_ s: CGPDFScannerRef?, _ out: UnsafeMutablePointer<CGPDFArrayRef?>?) -> Bool {
    guard let v = _scanPop(s) else { return false }
    guard case .array(let a) = v else { return false }
    out?.pointee = _arrayPtr(a); return true
}
public func CGPDFScannerPopDictionary(_ s: CGPDFScannerRef?, _ out: UnsafeMutablePointer<CGPDFDictionaryRef?>?) -> Bool {
    guard let v = _scanPop(s) else { return false }
    guard case .dict(let d) = v else { return false }
    out?.pointee = _dictPtr(d); return true
}
public func CGPDFScannerPopStream(_ s: CGPDFScannerRef?, _ out: UnsafeMutablePointer<CGPDFStreamRef?>?) -> Bool {
    guard let v = _scanPop(s) else { return false }
    guard case .stream(let sd, let data) = v else { return false }
    out?.pointee = _streamPtr((sd, data)); return true
}
public func CGPDFScannerPopObject(_ s: CGPDFScannerRef?, _ out: UnsafeMutablePointer<CGPDFObjectRef?>?) -> Bool {
    guard let v = _scanPop(s) else { return false }
    out?.pointee = _objPtr(v); return true
}

// Page content lines come from CoreGraphicsPDF's private table via a helper
// exported there; keep a C string cache for name results.
nonisolated(unsafe) private var _dwPDFCStrCache: [String: UnsafeMutablePointer<CChar>] = [:]
func _cstr(_ s: String) -> UnsafePointer<CChar> {
    if let p = _dwPDFCStrCache[s] { return UnsafePointer(p) }
    let p = UnsafeMutablePointer<CChar>.allocate(capacity: s.utf8.count + 1)
    for (i, b) in s.utf8.enumerated() { p[i] = CChar(bitPattern: b) }
    p[s.utf8.count] = 0
    _dwPDFCStrCache[s] = p
    return UnsafePointer(p)
}


// ---- C ABI wrappers (unmangled CGPDF* symbols for C/ObjC clients) ----------
@_cdecl("CGPDFDictionaryGetCount")
public func _c_CGPDFDictionaryGetCount(_ d: CGPDFDictionaryRef?) -> Int { return CGPDFDictionaryGetCount(d) }
@_cdecl("CGPDFDictionaryGetInteger")
public func _c_CGPDFDictionaryGetInteger(_ d: CGPDFDictionaryRef?, _ key: UnsafePointer<CChar>?, _ out: UnsafeMutablePointer<CGPDFInteger>?) -> Bool { return CGPDFDictionaryGetInteger(d, key, out) }
@_cdecl("CGPDFDictionaryGetNumber")
public func _c_CGPDFDictionaryGetNumber(_ d: CGPDFDictionaryRef?, _ key: UnsafePointer<CChar>?, _ out: UnsafeMutablePointer<CGPDFReal>?) -> Bool { return CGPDFDictionaryGetNumber(d, key, out) }
@_cdecl("CGPDFDictionaryGetBoolean")
public func _c_CGPDFDictionaryGetBoolean(_ d: CGPDFDictionaryRef?, _ key: UnsafePointer<CChar>?, _ out: UnsafeMutablePointer<CGPDFBoolean>?) -> Bool { return CGPDFDictionaryGetBoolean(d, key, out) }
@_cdecl("CGPDFDictionaryGetName")
public func _c_CGPDFDictionaryGetName(_ d: CGPDFDictionaryRef?, _ key: UnsafePointer<CChar>?, _ out: UnsafeMutablePointer<UnsafePointer<CChar>?>?) -> Bool { return CGPDFDictionaryGetName(d, key, out) }
@_cdecl("CGPDFDictionaryGetString")
public func _c_CGPDFDictionaryGetString(_ d: CGPDFDictionaryRef?, _ key: UnsafePointer<CChar>?, _ out: UnsafeMutablePointer<CGPDFStringRef?>?) -> Bool { return CGPDFDictionaryGetString(d, key, out) }
@_cdecl("CGPDFDictionaryGetArray")
public func _c_CGPDFDictionaryGetArray(_ d: CGPDFDictionaryRef?, _ key: UnsafePointer<CChar>?, _ out: UnsafeMutablePointer<CGPDFArrayRef?>?) -> Bool { return CGPDFDictionaryGetArray(d, key, out) }
@_cdecl("CGPDFDictionaryGetDictionary")
public func _c_CGPDFDictionaryGetDictionary(_ d: CGPDFDictionaryRef?, _ key: UnsafePointer<CChar>?, _ out: UnsafeMutablePointer<CGPDFDictionaryRef?>?) -> Bool { return CGPDFDictionaryGetDictionary(d, key, out) }
@_cdecl("CGPDFDictionaryGetStream")
public func _c_CGPDFDictionaryGetStream(_ d: CGPDFDictionaryRef?, _ key: UnsafePointer<CChar>?, _ out: UnsafeMutablePointer<CGPDFStreamRef?>?) -> Bool { return CGPDFDictionaryGetStream(d, key, out) }
@_cdecl("CGPDFDictionaryGetObject")
public func _c_CGPDFDictionaryGetObject(_ d: CGPDFDictionaryRef?, _ key: UnsafePointer<CChar>?, _ out: UnsafeMutablePointer<CGPDFObjectRef?>?) -> Bool { return CGPDFDictionaryGetObject(d, key, out) }
@_cdecl("CGPDFArrayGetCount")
public func _c_CGPDFArrayGetCount(_ a: CGPDFArrayRef?) -> Int { return CGPDFArrayGetCount(a) }
@_cdecl("CGPDFArrayGetInteger")
public func _c_CGPDFArrayGetInteger(_ a: CGPDFArrayRef?, _ idx: Int, _ out: UnsafeMutablePointer<CGPDFInteger>?) -> Bool { return CGPDFArrayGetInteger(a, idx, out) }
@_cdecl("CGPDFArrayGetNumber")
public func _c_CGPDFArrayGetNumber(_ a: CGPDFArrayRef?, _ idx: Int, _ out: UnsafeMutablePointer<CGPDFReal>?) -> Bool { return CGPDFArrayGetNumber(a, idx, out) }
@_cdecl("CGPDFArrayGetName")
public func _c_CGPDFArrayGetName(_ a: CGPDFArrayRef?, _ idx: Int, _ out: UnsafeMutablePointer<UnsafePointer<CChar>?>?) -> Bool { return CGPDFArrayGetName(a, idx, out) }
@_cdecl("CGPDFArrayGetString")
public func _c_CGPDFArrayGetString(_ a: CGPDFArrayRef?, _ idx: Int, _ out: UnsafeMutablePointer<CGPDFStringRef?>?) -> Bool { return CGPDFArrayGetString(a, idx, out) }
@_cdecl("CGPDFArrayGetBoolean")
public func _c_CGPDFArrayGetBoolean(_ a: CGPDFArrayRef?, _ idx: Int, _ out: UnsafeMutablePointer<CGPDFBoolean>?) -> Bool { return CGPDFArrayGetBoolean(a, idx, out) }
@_cdecl("CGPDFArrayGetDictionary")
public func _c_CGPDFArrayGetDictionary(_ a: CGPDFArrayRef?, _ idx: Int, _ out: UnsafeMutablePointer<CGPDFDictionaryRef?>?) -> Bool { return CGPDFArrayGetDictionary(a, idx, out) }
@_cdecl("CGPDFArrayGetArray")
public func _c_CGPDFArrayGetArray(_ a: CGPDFArrayRef?, _ idx: Int, _ out: UnsafeMutablePointer<CGPDFArrayRef?>?) -> Bool { return CGPDFArrayGetArray(a, idx, out) }
@_cdecl("CGPDFArrayGetStream")
public func _c_CGPDFArrayGetStream(_ a: CGPDFArrayRef?, _ idx: Int, _ out: UnsafeMutablePointer<CGPDFStreamRef?>?) -> Bool { return CGPDFArrayGetStream(a, idx, out) }
@_cdecl("CGPDFArrayGetObject")
public func _c_CGPDFArrayGetObject(_ a: CGPDFArrayRef?, _ idx: Int, _ out: UnsafeMutablePointer<CGPDFObjectRef?>?) -> Bool { return CGPDFArrayGetObject(a, idx, out) }
@_cdecl("CGPDFArrayGetNull")
public func _c_CGPDFArrayGetNull(_ a: CGPDFArrayRef?, _ idx: Int) -> Bool { return CGPDFArrayGetNull(a, idx) }
@_cdecl("CGPDFStreamGetDictionary")
public func _c_CGPDFStreamGetDictionary(_ s: CGPDFStreamRef?) -> CGPDFDictionaryRef? { return CGPDFStreamGetDictionary(s) }
@_cdecl("CGPDFStringGetBytePtr")
public func _c_CGPDFStringGetBytePtr(_ s: CGPDFStringRef?) -> UnsafePointer<UInt8>? { return CGPDFStringGetBytePtr(s) }
@_cdecl("CGPDFOperatorTableCreate")
public func _c_CGPDFOperatorTableCreate() -> CGPDFOperatorTableRef? { return CGPDFOperatorTableCreate() }
@_cdecl("CGPDFOperatorTableRetain")
public func _c_CGPDFOperatorTableRetain(_ t: CGPDFOperatorTableRef?) -> CGPDFOperatorTableRef { return CGPDFOperatorTableRetain(t) }
@_cdecl("CGPDFOperatorTableRelease")
public func _c_CGPDFOperatorTableRelease(_ t: CGPDFOperatorTableRef?) { CGPDFOperatorTableRelease(t) }
public typealias _DwPDFOpCFn = @convention(c) (CGPDFScannerRef?, UnsafeMutableRawPointer?) -> Void
@_cdecl("CGPDFOperatorTableSetCallback")
public func _c_CGPDFOperatorTableSetCallback(_ t: CGPDFOperatorTableRef?, _ name: UnsafePointer<CChar>?, _ cb: _DwPDFOpCFn?) {
    guard let t = t, let name = name, let cb = cb else { return }
    let box = Unmanaged<_DwPDFTableBox>.fromOpaque(UnsafeRawPointer(t)).takeUnretainedValue()
    let key = ObjectIdentifier(box)
    var d = _dwPDFTables[key] ?? [:]
    d[String(cString: name)] = unsafeBitCast(cb, to: UnsafeMutableRawPointer.self)
    _dwPDFTables[key] = d
}
@_cdecl("CGPDFContentStreamCreateWithPage")
public func _c_CGPDFContentStreamCreateWithPage(_ page: CGPDFPage) -> CGPDFContentStreamRef { return CGPDFContentStreamCreateWithPage(page) }
@_cdecl("CGPDFContentStreamCreateWithStream")
public func _c_CGPDFContentStreamCreateWithStream(_ stream: CGPDFStreamRef?, _ resources: CGPDFDictionaryRef?, _ parent: CGPDFContentStreamRef?) -> CGPDFContentStreamRef { return CGPDFContentStreamCreateWithStream(stream, resources, parent) }
@_cdecl("CGPDFContentStreamRetain")
public func _c_CGPDFContentStreamRetain(_ cs: CGPDFContentStreamRef?) -> CGPDFContentStreamRef { return CGPDFContentStreamRetain(cs) }
@_cdecl("CGPDFContentStreamRelease")
public func _c_CGPDFContentStreamRelease(_ cs: CGPDFContentStreamRef?) { CGPDFContentStreamRelease(cs) }
@_cdecl("CGPDFContentStreamGetStreams")
public func _c_CGPDFContentStreamGetStreams(_ cs: CGPDFContentStreamRef?) -> CFArray? { return CGPDFContentStreamGetStreams(cs) }
@_cdecl("CGPDFContentStreamGetResource")
public func _c_CGPDFContentStreamGetResource(_ cs: CGPDFContentStreamRef?, _ category: UnsafePointer<CChar>?, _ name: UnsafePointer<CChar>?) -> CGPDFObjectRef? { return CGPDFContentStreamGetResource(cs, category, name) }
@_cdecl("CGPDFScannerCreate")
public func _c_CGPDFScannerCreate(_ cs: CGPDFContentStreamRef?, _ table: CGPDFOperatorTableRef?, _ info: UnsafeMutableRawPointer?) -> CGPDFScannerRef { return CGPDFScannerCreate(cs, table, info) }
@_cdecl("CGPDFScannerRetain")
public func _c_CGPDFScannerRetain(_ s: CGPDFScannerRef?) -> CGPDFScannerRef { return CGPDFScannerRetain(s) }
@_cdecl("CGPDFScannerRelease")
public func _c_CGPDFScannerRelease(_ s: CGPDFScannerRef?) { CGPDFScannerRelease(s) }
@_cdecl("CGPDFScannerGetContentStream")
public func _c_CGPDFScannerGetContentStream(_ s: CGPDFScannerRef?) -> CGPDFContentStreamRef { return CGPDFScannerGetContentStream(s) }
@_cdecl("CGPDFScannerStop")
public func _c_CGPDFScannerStop(_ s: CGPDFScannerRef?) { CGPDFScannerStop(s) }
@_cdecl("CGPDFScannerScan")
public func _c_CGPDFScannerScan(_ s: CGPDFScannerRef?) -> Bool { return CGPDFScannerScan(s) }
@_cdecl("CGPDFScannerPopNumber")
public func _c_CGPDFScannerPopNumber(_ s: CGPDFScannerRef?, _ out: UnsafeMutablePointer<CGPDFReal>?) -> Bool { return CGPDFScannerPopNumber(s, out) }
@_cdecl("CGPDFScannerPopInteger")
public func _c_CGPDFScannerPopInteger(_ s: CGPDFScannerRef?, _ out: UnsafeMutablePointer<CGPDFInteger>?) -> Bool { return CGPDFScannerPopInteger(s, out) }
@_cdecl("CGPDFScannerPopName")
public func _c_CGPDFScannerPopName(_ s: CGPDFScannerRef?, _ out: UnsafeMutablePointer<UnsafePointer<CChar>?>?) -> Bool { return CGPDFScannerPopName(s, out) }
@_cdecl("CGPDFScannerPopString")
public func _c_CGPDFScannerPopString(_ s: CGPDFScannerRef?, _ out: UnsafeMutablePointer<CGPDFStringRef?>?) -> Bool { return CGPDFScannerPopString(s, out) }
@_cdecl("CGPDFScannerPopBoolean")
public func _c_CGPDFScannerPopBoolean(_ s: CGPDFScannerRef?, _ out: UnsafeMutablePointer<CGPDFBoolean>?) -> Bool { return CGPDFScannerPopBoolean(s, out) }
@_cdecl("CGPDFScannerPopArray")
public func _c_CGPDFScannerPopArray(_ s: CGPDFScannerRef?, _ out: UnsafeMutablePointer<CGPDFArrayRef?>?) -> Bool { return CGPDFScannerPopArray(s, out) }
@_cdecl("CGPDFScannerPopDictionary")
public func _c_CGPDFScannerPopDictionary(_ s: CGPDFScannerRef?, _ out: UnsafeMutablePointer<CGPDFDictionaryRef?>?) -> Bool { return CGPDFScannerPopDictionary(s, out) }
@_cdecl("CGPDFScannerPopStream")
public func _c_CGPDFScannerPopStream(_ s: CGPDFScannerRef?, _ out: UnsafeMutablePointer<CGPDFStreamRef?>?) -> Bool { return CGPDFScannerPopStream(s, out) }
@_cdecl("CGPDFScannerPopObject")
public func _c_CGPDFScannerPopObject(_ s: CGPDFScannerRef?, _ out: UnsafeMutablePointer<CGPDFObjectRef?>?) -> Bool { return CGPDFScannerPopObject(s, out) }
@_cdecl("CGPDFDictionaryApplyFunction")
public func _c_CGPDFDictionaryApplyFunction(_ d: CGPDFDictionaryRef?, _ fn: CGPDFDictionaryApplierFunction, _ info: UnsafeMutableRawPointer?) { CGPDFDictionaryApplyFunction(d, fn, info) }
@_cdecl("CGPDFDictionaryApplyBlock")
public func _c_CGPDFDictionaryApplyBlock(_ d: CGPDFDictionaryRef?, _ block: @escaping CGPDFDictionaryApplierBlock, _ info: UnsafeMutableRawPointer?) { CGPDFDictionaryApplyBlock(d, block, info) }
@_cdecl("CGPDFArrayApplyBlock")
public func _c_CGPDFArrayApplyBlock(_ a: CGPDFArrayRef?, _ block: @escaping CGPDFArrayApplierBlock, _ info: UnsafeMutableRawPointer?) { CGPDFArrayApplyBlock(a, block, info) }
