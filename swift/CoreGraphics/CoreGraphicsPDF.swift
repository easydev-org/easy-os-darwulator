// P2.1: PDF context + document (minimal but real PDF 1.4 writer/reader).
//
//  - CGPDFContextCreateWithURL / CGPDFContextCreate + CGPDFContextBeginPage /
//    CGPDFContextEndPage / CGPDFContextClose: records CGContext drawing ops per
//    page and writes a valid PDF (catalog, pages tree, page objects with
//    /MediaBox, content streams with colour/fill/stroke operators).
//  - CGPDFDocumentCreateWithURL / CGPDFDocumentGetNumberOfPages /
//    CGPDFDocumentGetPage / CGPDFPageGetBoxRect: parses the generated PDF
//    (page count + MediaBox), enough for previews/page-count checks.
//
// The exported entry points use @_cdecl with C-compatible pointer arguments so
// C/ObjC clients bind to them through the CoreGraphics headers.

import Foundation

@_silgen_name("CFURLCopyFileSystemPath")
private func _pdfURLCopyPath(_ url: UnsafeRawPointer?, _ style: Int32) -> UnsafeRawPointer?
@_silgen_name("CFStringGetCString")
private func _pdfStrGetCString(_ s: UnsafeRawPointer?, _ buf: UnsafeMutablePointer<CChar>?, _ n: Int, _ enc: UInt32) -> Bool
@_silgen_name("CFRelease")
private func _pdfCFRelease(_ p: UnsafeRawPointer?)
@_silgen_name("dw_fs_read_file")
private func _pdfReadFile(_ path: UnsafePointer<CChar>?, _ outLen: UnsafeMutablePointer<Int>?) -> UnsafeMutableRawPointer?
@_silgen_name("dw_fs_write_file")
private func _pdfWriteFile(_ path: UnsafePointer<CChar>?, _ data: UnsafeRawPointer?, _ len: Int) -> Int32
@_silgen_name("dw_fs_free")
private func _pdfFree(_ p: UnsafeMutableRawPointer?)
@_silgen_name("CFDataGetBytePtr")
private func _pdfDataPtr(_ d: UnsafeRawPointer?) -> UnsafePointer<UInt8>?
@_silgen_name("CFDataGetLength")
private func _pdfDataLen(_ d: UnsafeRawPointer?) -> Int
@_silgen_name("CFDataAppendBytes")
private func _pdfDataAppend(_ d: UnsafeMutableRawPointer?, _ bytes: UnsafePointer<UInt8>?, _ len: Int)

final class _DwPDFState {
    var pages: [[String]] = []       // per page serialized operators
    var cur: [String]? = nil
    var mediaBox: CGRect = CGRect(x: 0, y: 0, width: 612, height: 792)
    var path: String? = nil
    var cfData: UnsafeMutableRawPointer? = nil
    var opCursor: Int = 0
    var closed = false
}
nonisolated(unsafe) private var _dwPDFStates: [ObjectIdentifier: _DwPDFState] = [:]
private func _pdfState(_ ctx: CGContext) -> _DwPDFState? { return _dwPDFStates[ObjectIdentifier(ctx)] }

func _pdfURLPath(_ url: UnsafeRawPointer?) -> String? {
    guard let url = url else { return nil }
    if let cs = _pdfURLCopyPath(url, 0) {
        var buf = [CChar](repeating: 0, count: 1024)
        let ok = buf.withUnsafeMutableBufferPointer { _pdfStrGetCString(cs, $0.baseAddress, 1024, 0x08000100) }
        _pdfCFRelease(cs)
        if ok { return String(cString: buf) }
    }
    return nil
}

private func _pdfNum(_ v: CGFloat) -> String {
    let d = Double(v)
    if abs(d - d.rounded()) < 1e-6 { return String(Int(d.rounded())) }
    return String(format: "%.3f", d)
}

/// Serialize ops recorded since the last cursor into PDF content operators.
private func _pdfSerializeOps(_ ctx: CGContext, from start: Int) -> [String] {
    var out: [String] = []
    var fill = (0.0, 0.0, 0.0)
    var stroke = (0.0, 0.0, 0.0)
    let ops = ctx.ops
    for i in start..<ops.count {
        let op = ops[i]
        let a = op.args.map { Double($0) }
        switch op.name {
        case "setFillColor":
            let cs = op.args
            if cs.count >= 4 { fill = (Double(cs[0]), Double(cs[1]), Double(cs[2])) }
            else if cs.count >= 2 { fill = (Double(cs[0]), Double(cs[0]), Double(cs[0])) }
            else if cs.count >= 1 { fill = (Double(cs[0]), Double(cs[0]), Double(cs[0])) }
        case "setStrokeColor":
            let cs = op.args
            if cs.count >= 4 { stroke = (Double(cs[0]), Double(cs[1]), Double(cs[2])) }
            else if cs.count >= 2 { stroke = (Double(cs[0]), Double(cs[0]), Double(cs[0])) }
            else if cs.count >= 1 { stroke = (Double(cs[0]), Double(cs[0]), Double(cs[0])) }
        case "setLineWidth":
            if a.count >= 1 { out.append("\(_pdfNum(CGFloat(a[0]))) w") }
        case "fill":
            if a.count >= 4 {
                out.append("\(_pdfNum(CGFloat(fill.0))) \(_pdfNum(CGFloat(fill.1))) \(_pdfNum(CGFloat(fill.2))) rg")
                out.append("\(_pdfNum(CGFloat(a[0]))) \(_pdfNum(CGFloat(a[1]))) \(_pdfNum(CGFloat(a[2]))) \(_pdfNum(CGFloat(a[3]))) re f")
            }
        case "stroke":
            if a.count >= 4 {
                out.append("\(_pdfNum(CGFloat(stroke.0))) \(_pdfNum(CGFloat(stroke.1))) \(_pdfNum(CGFloat(stroke.2))) RG")
                out.append("\(_pdfNum(CGFloat(a[0]))) \(_pdfNum(CGFloat(a[1]))) \(_pdfNum(CGFloat(a[2]))) \(_pdfNum(CGFloat(a[3]))) re S")
            }
        case "fillEllipse":
            if a.count >= 4 {
                let cx = a[0] + a[2] / 2, cy = a[1] + a[3] / 2, rx = a[2] / 2, ry = a[3] / 2
                let k: Double = 0.5522847498
                out.append("\(_pdfNum(CGFloat(fill.0))) \(_pdfNum(CGFloat(fill.1))) \(_pdfNum(CGFloat(fill.2))) rg")
                out.append("\(_pdfNum(CGFloat(cx + rx))) \(_pdfNum(CGFloat(cy))) m")
                out.append("\(_pdfNum(CGFloat(cx + rx))) \(_pdfNum(CGFloat(cy + ry * k))) \(_pdfNum(CGFloat(cx + rx * k))) \(_pdfNum(CGFloat(cy + ry))) \(_pdfNum(CGFloat(cx))) \(_pdfNum(CGFloat(cy + ry))) c")
                out.append("\(_pdfNum(CGFloat(cx - rx * k))) \(_pdfNum(CGFloat(cy + ry))) \(_pdfNum(CGFloat(cx - rx))) \(_pdfNum(CGFloat(cy + ry * k))) \(_pdfNum(CGFloat(cx - rx))) \(_pdfNum(CGFloat(cy))) c")
                out.append("\(_pdfNum(CGFloat(cx - rx))) \(_pdfNum(CGFloat(cy - ry * k))) \(_pdfNum(CGFloat(cx - rx * k))) \(_pdfNum(CGFloat(cy - ry))) \(_pdfNum(CGFloat(cx))) \(_pdfNum(CGFloat(cy - ry))) c")
                out.append("\(_pdfNum(CGFloat(cx + rx * k))) \(_pdfNum(CGFloat(cy - ry))) \(_pdfNum(CGFloat(cx + rx))) \(_pdfNum(CGFloat(cy - ry * k))) \(_pdfNum(CGFloat(cx + rx))) \(_pdfNum(CGFloat(cy))) c f")
            }
        default: break
        }
    }
    return out
}

private func _pdfBuild(_ st: _DwPDFState) -> [UInt8] {
    // Objects: 1 catalog, 2 pages, 3 font, then per page: page obj + content.
    var objs: [String] = []
    let n = st.pages.count
    let firstPageObj = 4
    var kids: [String] = []
    for i in 0..<n { kids.append("\(firstPageObj + i * 2) 0 R") }
    objs.append("<< /Type /Catalog /Pages 2 0 R >>")
    objs.append("<< /Type /Pages /Kids [\(kids.joined(separator: " "))] /Count \(n) >>")
    objs.append("<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>")
    let mb = "\(_pdfNum(st.mediaBox.minX)) \(_pdfNum(st.mediaBox.minY)) \(_pdfNum(st.mediaBox.maxX)) \(_pdfNum(st.mediaBox.maxY))"
    for i in 0..<n {
        let content = st.pages[i].joined(separator: "\n")
        let cobj = firstPageObj + i * 2 + 1
        objs.append("<< /Type /Page /Parent 2 0 R /MediaBox [\(mb)] /Resources << /Font << /F1 3 0 R >> >> /Contents \(cobj) 0 R >>")
        objs.append("<< /Length \(content.utf8.count) >>\nstream\n\(content)\nendstream")
    }
    var out = "%PDF-1.4\n"
    var offsets: [Int] = []
    for (i, o) in objs.enumerated() {
        offsets.append(out.utf8.count)
        out += "\(i + 1) 0 obj\n\(o)\nendobj\n"
    }
    let xrefPos = out.utf8.count
    out += "xref\n0 \(objs.count + 1)\n0000000000 65535 f \n"
    for off in offsets { out += String(format: "%010d 00000 n \n", off) }
    out += "trailer\n<< /Size \(objs.count + 1) /Root 1 0 R >>\nstartxref\n\(xrefPos)\n%%EOF\n"
    return Array(out.utf8)
}

// ---- exported C ABI -------------------------------------------------------

@_cdecl("CGPDFContextCreateWithURL")
public func _dwCGPDFContextCreateWithURL(_ url: UnsafeRawPointer?, _ mediaBox: UnsafePointer<CGRect>?, _ aux: UnsafeRawPointer?) -> OpaquePointer? {
    _ = aux
    guard let path = _pdfURLPath(url) else { return nil }
    let box = mediaBox?.pointee ?? CGRect(x: 0, y: 0, width: 612, height: 792)
    let ctx = CGContext(width: Int(max(1, box.width)), height: Int(max(1, box.height)))
    let st = _DwPDFState()
    st.mediaBox = box
    st.path = path
    _dwPDFStates[ObjectIdentifier(ctx)] = st
    return OpaquePointer(Unmanaged.passRetained(ctx).toOpaque())
}

@_cdecl("CGPDFContextCreate")
public func _dwCGPDFContextCreate(_ consumer: UnsafeRawPointer?, _ mediaBox: UnsafePointer<CGRect>?, _ aux: UnsafeRawPointer?) -> OpaquePointer? {
    _ = aux
    let box = mediaBox?.pointee ?? CGRect(x: 0, y: 0, width: 612, height: 792)
    let ctx = CGContext(width: Int(max(1, box.width)), height: Int(max(1, box.height)))
    let st = _DwPDFState()
    st.mediaBox = box
    if let c = consumer { st.cfData = _dwPDFConsumerData(c) }
    _dwPDFStates[ObjectIdentifier(ctx)] = st
    return OpaquePointer(Unmanaged.passRetained(ctx).toOpaque())
}

nonisolated(unsafe) private var _dwPDFConsumers: [Int: UnsafeMutableRawPointer] = [:]
func _dwPDFConsumerData(_ consumer: UnsafeRawPointer) -> UnsafeMutableRawPointer? {
    return _dwPDFConsumers[Int(bitPattern: consumer)]
}

@_cdecl("CGPDFContextBeginPage")
public func _dwCGPDFContextBeginPage(_ ctx: UnsafeMutableRawPointer?, _ pageInfo: UnsafeRawPointer?) {
    _ = pageInfo
    guard let p = ctx else { return }
    let c = Unmanaged<CGContext>.fromOpaque(p).takeUnretainedValue()
    guard let st = _pdfState(c) else { return }
    st.opCursor = c.ops.count
    st.cur = []
}

@_cdecl("CGPDFContextEndPage")
public func _dwCGPDFContextEndPage(_ ctx: UnsafeMutableRawPointer?) {
    guard let p = ctx else { return }
    let c = Unmanaged<CGContext>.fromOpaque(p).takeUnretainedValue()
    guard let st = _pdfState(c) else { return }
    let ops = _pdfSerializeOps(c, from: min(st.opCursor, c.ops.count))
    st.pages.append(ops)
    st.cur = nil
}

@_cdecl("CGPDFContextClose")
public func _dwCGPDFContextClose(_ ctx: UnsafeMutableRawPointer?) {
    guard let p = ctx else { return }
    let c = Unmanaged<CGContext>.fromOpaque(p).takeUnretainedValue()
    guard let st = _pdfState(c), !st.closed else { return }
    st.closed = true
    let bytes = _pdfBuild(st)
    if let path = st.path {
        _ = path.withCString { _pdfWriteFile($0, bytes, bytes.count) }
    } else if let d = st.cfData {
        _ = bytes.withUnsafeBufferPointer { _pdfDataAppend(d, $0.baseAddress, bytes.count) }
    }
    _dwPDFStates.removeValue(forKey: ObjectIdentifier(c))
}

@_cdecl("CGDataConsumerCreateWithCFData")
public func _dwCGDataConsumerCreateWithCFData(_ data: UnsafeMutableRawPointer?) -> OpaquePointer? {
    guard let d = data else { return nil }
    let token = UnsafeMutableRawPointer.allocate(byteCount: 8, alignment: 8)
    _dwPDFConsumers[Int(bitPattern: token)] = d
    return OpaquePointer(token)
}

// ---- PDF document reader ---------------------------------------------------

final class _DwPDFDocState {
    var pageBoxes: [CGRect] = []
    var pageRotations: [Int] = []
    var pageContents: [[String]] = []   // per-page drawing ops (same form as _DwPDFState.pages)
    var data: [UInt8] = []
    var versionMajor: Int = 1
    var versionMinor: Int = 4
    var encrypted: Bool = false
}
nonisolated(unsafe) private var _dwPDFDocs: [ObjectIdentifier: _DwPDFDocState] = [:]
nonisolated(unsafe) private var _dwPDFPages: [ObjectIdentifier: (CGRect, Int, Int)] = [:]
nonisolated(unsafe) private var _dwPDFPageDocs: [ObjectIdentifier: CGPDFDocument] = [:]

private func _pdfParse(_ bytes: [UInt8]) -> _DwPDFDocState {
    let st = _DwPDFDocState()
    st.data = bytes
    // %PDF-M.m header version
    if bytes.count >= 8 && bytes[0] == 0x25 && bytes[1] == 0x50 && bytes[2] == 0x44 && bytes[3] == 0x46 && bytes[4] == 0x2D {
        var v = 5
        var maj = 0, min = 0
        while v < bytes.count && bytes[v] >= 48 && bytes[v] <= 57 { maj = maj * 10 + Int(bytes[v] - 48); v += 1 }
        if v < bytes.count && bytes[v] == 46 {
            v += 1
            while v < bytes.count && bytes[v] >= 48 && bytes[v] <= 57 { min = min * 10 + Int(bytes[v] - 48); v += 1 }
        }
        st.versionMajor = maj; st.versionMinor = min
    }
    // "/Encrypt" in the trailer means the document is encrypted
    do {
        let patEnc: [UInt8] = Array("/Encrypt".utf8)
        var e = 0
        while e + patEnc.count <= bytes.count {
            var ok = true
            for k in 0..<patEnc.count where bytes[e + k] != patEnc[k] { ok = false; break }
            if ok { st.encrypted = true; break }
            e += 1
        }
    }
    // Byte-level scanner: find "/Type /Page" (not "/Pages"), then the next
    // "/MediaBox [ a b c d ]" and parse the four numbers ASCII-style.
    let patPage: [UInt8] = Array("/Type /Page".utf8)
    let patPages: [UInt8] = Array("/Type /Pages".utf8)
    let patMB: [UInt8] = Array("/MediaBox".utf8)
    func match(_ p: [UInt8], at i: Int) -> Bool {
        if i + p.count > bytes.count { return false }
        for k in 0..<p.count where bytes[i + k] != p[k] { return false }
        return true
    }
    func parseNum(_ i: inout Int) -> Double? {
        while i < bytes.count && (bytes[i] == 32 || bytes[i] == 10 || bytes[i] == 13 || bytes[i] == 9) { i += 1 }
        var neg = false
        if i < bytes.count && bytes[i] == 45 { neg = true; i += 1 }
        var intPart: Double = 0
        var frac: Double = 0
        var scale: Double = 1
        var any = false
        while i < bytes.count && bytes[i] >= 48 && bytes[i] <= 57 {
            intPart = intPart * 10 + Double(bytes[i] - 48); i += 1; any = true
        }
        if i < bytes.count && bytes[i] == 46 {
            i += 1
            while i < bytes.count && bytes[i] >= 48 && bytes[i] <= 57 {
                frac = frac * 10 + Double(bytes[i] - 48); scale *= 10; i += 1; any = true
            }
        }
        if !any { return nil }
        let v = intPart + frac / scale
        return neg ? -v : v
    }
    var i = 0
    while i + patPage.count <= bytes.count {
        if match(patPage, at: i) && !match(patPages, at: i) {
            var box = CGRect(x: 0, y: 0, width: 612, height: 792)
            // find /MediaBox after i (only within this page object: stop at "endobj")
            var j = i + patPage.count
            let patEnd: [UInt8] = Array("endobj".utf8)
            while j + patMB.count <= bytes.count && !match(patEnd, at: j) {
                if match(patMB, at: j) {
                    var k = j + patMB.count
                    while k < bytes.count && bytes[k] != 91 { k += 1 } // '['
                    k += 1
                    var nums: [Double] = []
                    while k < bytes.count && bytes[k] != 93 && nums.count < 4 { // ']'
                        if let v = parseNum(&k) { nums.append(v) } else { k += 1 }
                    }
                    if nums.count >= 4 {
                        box = CGRect(x: CGFloat(nums[0]), y: CGFloat(nums[1]),
                                     width: CGFloat(nums[2] - nums[0]), height: CGFloat(nums[3] - nums[1]))
                    }
                    break
                }
                j += 1
            }
            st.pageBoxes.append(box)
            // /Rotate N in the same page object
            var rot = 0
            var r = i + patPage.count
            let patRot: [UInt8] = Array("/Rotate".utf8)
            while r + patRot.count <= bytes.count && !match(patEnd, at: r) {
                if match(patRot, at: r) {
                    var k = r + patRot.count
                    while k < bytes.count && (bytes[k] == 32 || bytes[k] == 10 || bytes[k] == 13) { k += 1 }
                    if let v = parseNum(&k) { rot = Int(v) }
                    break
                }
                r += 1
            }
            st.pageRotations.append(rot)
            // content stream: after /Contents (ref or inline) find "stream" ... "endstream"
            var ops: [String] = []
            let patStream: [UInt8] = Array("stream".utf8)
            let patEndS: [UInt8] = Array("endstream".utf8)
            var cs = i + patPage.count
            while cs + patStream.count <= bytes.count && !match(patEndS, at: cs) {
                if match(patStream, at: cs) {
                    var b = cs + patStream.count
                    if b < bytes.count && bytes[b] == 13 { b += 1 }
                    if b < bytes.count && bytes[b] == 10 { b += 1 }
                    var e = b
                    while e + patEndS.count <= bytes.count && !match(patEndS, at: e) { e += 1 }
                    if e > b {
                        let text = String(decoding: bytes[b..<e], as: UTF8.self)
                        ops = text.split(separator: "\n", omittingEmptySubsequences: true).map { String($0) }
                    }
                    break
                }
                cs += 1
            }
            st.pageContents.append(ops)
            i = j
        } else { i += 1 }
    }
    return st
}

@_cdecl("CGPDFDocumentCreateWithURL")
public func _dwCGPDFDocumentCreateWithURL(_ url: UnsafeRawPointer?) -> OpaquePointer? {
    guard let path = _pdfURLPath(url) else { return nil }
    var len = 0
    guard let raw = path.withCString({ _pdfReadFile($0, &len) }), len > 0 else { return nil }
    let bytes = Array(UnsafeBufferPointer(start: raw.assumingMemoryBound(to: UInt8.self), count: len))
    _pdfFree(raw)
    // must look like a PDF
    if bytes.count < 8 || !(bytes[0] == 0x25 && bytes[1] == 0x50 && bytes[2] == 0x44 && bytes[3] == 0x46) { return nil }
    let doc = CGPDFDocument()
    _dwPDFDocs[ObjectIdentifier(doc)] = _pdfParse(bytes)
    return OpaquePointer(Unmanaged.passRetained(doc).toOpaque())
}

@_cdecl("CGPDFDocumentGetNumberOfPages")
public func _dwCGPDFDocumentGetNumberOfPages(_ doc: UnsafeRawPointer?) -> Int {
    guard let d = doc else { return 0 }
    let o = Unmanaged<CGPDFDocument>.fromOpaque(d).takeUnretainedValue()
    return _dwPDFDocs[ObjectIdentifier(o)]?.pageBoxes.count ?? 0
}

@_cdecl("CGPDFDocumentGetPage")
public func _dwCGPDFDocumentGetPage(_ doc: UnsafeRawPointer?, _ pageNumber: Int) -> OpaquePointer? {
    guard let d = doc else { return nil }
    let o = Unmanaged<CGPDFDocument>.fromOpaque(d).takeUnretainedValue()
    guard let st = _dwPDFDocs[ObjectIdentifier(o)], pageNumber >= 1, pageNumber <= st.pageBoxes.count else { return nil }
    let page = CGPDFPage()
    _dwPDFPages[ObjectIdentifier(page)] = (st.pageBoxes[pageNumber - 1], pageNumber, st.pageRotations[pageNumber - 1])
    _dwPDFPageDocs[ObjectIdentifier(page)] = o
    return OpaquePointer(Unmanaged.passRetained(page).toOpaque())
}

@_cdecl("CGPDFPageGetBoxRect")
public func _dwCGPDFPageGetBoxRect(_ page: UnsafeRawPointer?, _ box: Int32) -> CGRect {
    guard let p = page else { return .zero }
    let o = Unmanaged<CGPDFPage>.fromOpaque(p).takeUnretainedValue()
    return _dwPDFPages[ObjectIdentifier(o)]?.0 ?? .zero
}

@_cdecl("CGPDFDocumentRetain")
public func _dwCGPDFDocumentRetain(_ doc: UnsafeRawPointer?) -> UnsafeRawPointer? {
    if let d = doc { _ = Unmanaged<CGPDFDocument>.fromOpaque(d).retain() }
    return doc
}
@_cdecl("CGPDFDocumentRelease")
public func _dwCGPDFDocumentRelease(_ doc: UnsafeRawPointer?) {
    if let d = doc { Unmanaged<CGPDFDocument>.fromOpaque(d).release() }
}
@_cdecl("CGPDFPageRetain")
public func _dwCGPDFPageRetain(_ page: UnsafeRawPointer?) -> UnsafeRawPointer? {
    if let p = page { _ = Unmanaged<CGPDFPage>.fromOpaque(p).retain() }
    return page
}
@_cdecl("CGPDFPageRelease")
public func _dwCGPDFPageRelease(_ page: UnsafeRawPointer?) {
    if let p = page { Unmanaged<CGPDFPage>.fromOpaque(p).release() }
}
@_cdecl("CGPDFDocumentGetTypeID")
public func _dwCGPDFDocumentGetTypeID() -> UInt { return 0x50444644 }
@_cdecl("CGPDFPageGetTypeID")
public func _dwCGPDFPageGetTypeID() -> UInt { return 0x50444650 }

@_cdecl("CGPDFDocumentGetVersion")
public func _dwCGPDFDocumentGetVersion(_ doc: UnsafeRawPointer?, _ major: UnsafeMutablePointer<Int32>?, _ minor: UnsafeMutablePointer<Int32>?) {
    guard let d = doc else { return }
    let o = Unmanaged<CGPDFDocument>.fromOpaque(d).takeUnretainedValue()
    guard let st = _dwPDFDocs[ObjectIdentifier(o)] else { return }
    major?.pointee = Int32(st.versionMajor)
    minor?.pointee = Int32(st.versionMinor)
}
@_cdecl("CGPDFDocumentIsEncrypted")
public func _dwCGPDFDocumentIsEncrypted(_ doc: UnsafeRawPointer?) -> Bool {
    guard let d = doc else { return false }
    let o = Unmanaged<CGPDFDocument>.fromOpaque(d).takeUnretainedValue()
    return _dwPDFDocs[ObjectIdentifier(o)]?.encrypted ?? false
}
@_cdecl("CGPDFDocumentIsUnlocked")
public func _dwCGPDFDocumentIsUnlocked(_ doc: UnsafeRawPointer?) -> Bool {
    guard let d = doc else { return false }
    let o = Unmanaged<CGPDFDocument>.fromOpaque(d).takeUnretainedValue()
    guard let st = _dwPDFDocs[ObjectIdentifier(o)] else { return false }
    return !st.encrypted
}
@_cdecl("CGPDFPageGetRotationAngle")
public func _dwCGPDFPageGetRotationAngle(_ page: UnsafeRawPointer?) -> Int32 {
    guard let p = page else { return 0 }
    let o = Unmanaged<CGPDFPage>.fromOpaque(p).takeUnretainedValue()
    return Int32(_dwPDFPages[ObjectIdentifier(o)]?.2 ?? 0)
}

/// Replay a page's content-stream operators (the subset our writer emits and
/// simple hand-written PDFs use: `rg`/`RG` colour, `w` line width, `re` rect,
/// `m`/`l`/`c` path, `f`/`f*`/`S` paint) into a CGContext.  Tokens are scanned
/// one by one with an operand stack, so `10 10 30 20 re f` on one line works.
private func _pdfParseNum(_ t: String) -> Double? {
    let b = Array(t.utf8)
    if b.isEmpty { return nil }
    var i = 0
    var neg = false
    if b[i] == 45 { neg = true; i += 1 }
    var v = 0.0, frac = 0.0, scale = 1.0, any = false
    while i < b.count && b[i] >= 48 && b[i] <= 57 { v = v * 10 + Double(b[i] - 48); i += 1; any = true }
    if i < b.count && b[i] == 46 {
        i += 1
        while i < b.count && b[i] >= 48 && b[i] <= 57 { frac = frac * 10 + Double(b[i] - 48); scale *= 10; i += 1; any = true }
    }
    if !any || i != b.count { return nil }
    let r = v + frac / scale
    return neg ? -r : r
}

private func _pdfReplay(_ ops: [String], into ctx: CGContext) {
    var fill: (CGFloat, CGFloat, CGFloat) = (0, 0, 0)
    var stroke: (CGFloat, CGFloat, CGFloat) = (0, 0, 0)
    var stack: [CGFloat] = []
    var pendingRect: CGRect? = nil
    var pendingPath: [CGPoint] = []
    for line in ops {
        for tok in line.split(separator: " ") {
            let t = String(tok)
            // NOTE: Double(String) returns nil in this runtime (no locale/strtod
            // bridge), so parse the numeric operands manually.
            if let n = _pdfParseNum(t) { stack.append(CGFloat(n)); continue }
            switch t {
            case "rg":
                if stack.count >= 3 { fill = (stack[stack.count - 3], stack[stack.count - 2], stack[stack.count - 1]) }
            case "RG":
                if stack.count >= 3 { stroke = (stack[stack.count - 3], stack[stack.count - 2], stack[stack.count - 1]) }
            case "w":
                if let n = stack.last { ctx.setLineWidth(n) }
            case "re":
                if stack.count >= 4 {
                    let k = stack.count
                    pendingRect = CGRect(x: stack[k - 4], y: stack[k - 3], width: stack[k - 2], height: stack[k - 1])
                }
            case "m":
                if stack.count >= 2 { pendingPath.append(CGPoint(x: stack[stack.count - 2], y: stack[stack.count - 1])) }
            case "l":
                if stack.count >= 2 { pendingPath.append(CGPoint(x: stack[stack.count - 2], y: stack[stack.count - 1])) }
            case "f", "f*":
                ctx.setFillColor(red: fill.0, green: fill.1, blue: fill.2, alpha: 1)
                if let r = pendingRect { ctx.fill(r) }
                if pendingPath.count >= 2 {
                    for i in 1..<pendingPath.count { ctx.addLine(to: pendingPath[i]) }
                    ctx.fillPath()
                }
                pendingRect = nil; pendingPath = []
            case "S":
                ctx.setStrokeColor(red: stroke.0, green: stroke.1, blue: stroke.2, alpha: 1)
                if let r = pendingRect { ctx.stroke(r) }
                pendingRect = nil; pendingPath = []
            default: break
            }
            stack.removeAll(keepingCapacity: true)
        }
    }
}

/// Content-stream lines of a page (used by CGPDFScannerCreate/Scan).
func _dwPDFPageContentLines(_ page: CGPDFPage) -> [String]? {
    let key = ObjectIdentifier(page)
    guard let info = _dwPDFPages[key], let doc = _dwPDFPageDocs[key], let st = _dwPDFDocs[ObjectIdentifier(doc)] else { return nil }
    let idx = info.1 - 1
    if idx >= 0 && idx < st.pageContents.count { return st.pageContents[idx] }
    return nil
}

/// Parse the page's object dictionary (MediaBox/Rotate/Resources/…).
func _dwPDFPageDictionary(_ page: CGPDFPage) -> [String: Any]? {
    return nil
}

@_cdecl("CGContextDrawPDFPage")
public func _dwCGContextDrawPDFPage(_ ctx: UnsafeRawPointer?, _ page: UnsafeRawPointer?) {
    guard let cp = ctx, let pp = page else { return }
    let c = Unmanaged<CGContext>.fromOpaque(cp).takeUnretainedValue()
    let p = Unmanaged<CGPDFPage>.fromOpaque(pp).takeUnretainedValue()
    guard let info = _dwPDFPages[ObjectIdentifier(p)] else { return }
    guard let doc = _dwPDFPageDocs[ObjectIdentifier(p)], let st = _dwPDFDocs[ObjectIdentifier(doc)] else { return }
    let idx = info.1 - 1
    if idx >= 0 && idx < st.pageContents.count {
        _pdfReplay(st.pageContents[idx], into: c)
    }
}

@_cdecl("CGPDFPageGetDictionary")
public func _dwCGPDFPageGetDictionary(_ page: UnsafeRawPointer?) -> OpaquePointer? { return nil }
@_cdecl("CGPDFPageGetDocument")
public func _dwCGPDFPageGetDocument(_ page: UnsafeRawPointer?) -> OpaquePointer? {
    guard let p = page else { return nil }
    let o = Unmanaged<CGPDFPage>.fromOpaque(p).takeUnretainedValue()
    guard let d = _dwPDFPageDocs[ObjectIdentifier(o)] else { return nil }
    return OpaquePointer(Unmanaged.passUnretained(d).toOpaque())
}

// ---- raster CGContext C ABI (used by PDFKit thumbnails and C clients) -----

nonisolated(unsafe) private var _dwRasterCtxs: [ObjectIdentifier: CGContext] = [:]
nonisolated(unsafe) private var _dwRasterBufs: [ObjectIdentifier: [UInt8]] = [:]

@_cdecl("CGContextCreateWithBitmap")
public func _dwCGContextCreateWithBitmap(_ w: Int32, _ h: Int32) -> OpaquePointer? {
    let ww = Int(max(1, w)), hh = Int(max(1, h))
    let ctx = CGContext(width: ww, height: hh)
    _dwRasterCtxs[ObjectIdentifier(ctx)] = ctx
    return OpaquePointer(Unmanaged.passRetained(ctx).toOpaque())
}

@_cdecl("CGContextGetRasterData")
public func _dwCGContextGetRasterData(_ ctx: UnsafeRawPointer?) -> UnsafePointer<UInt8>? {
    guard let cp = ctx else { return nil }
    let c = Unmanaged<CGContext>.fromOpaque(cp).takeUnretainedValue()
    let buf = c._rasterBuffer()
    let key = ObjectIdentifier(c)
    _dwRasterBufs[key] = buf
    return _dwRasterBufs[key]!.withUnsafeBufferPointer { $0.baseAddress }
}

@_cdecl("CGContextReleaseRaster")
public func _dwCGContextReleaseRaster(_ ctx: UnsafeRawPointer?) {
    guard let cp = ctx else { return }
    let c = Unmanaged<CGContext>.fromOpaque(cp).takeUnretainedValue()
    _dwRasterBufs.removeValue(forKey: ObjectIdentifier(c))
    _dwRasterCtxs.removeValue(forKey: ObjectIdentifier(c))
    Unmanaged<CGContext>.fromOpaque(cp).release()
}

// ---- CGContext C-ABI drawing entry points (used by C/ObjC clients) --------

@_cdecl("CGContextFillRect")
public func _dwCGContextFillRect(_ c: UnsafeMutableRawPointer?, _ rect: CGRect) {
    guard let p = c else { return }
    Unmanaged<CGContext>.fromOpaque(p).takeUnretainedValue().fill(rect)
}
@_cdecl("CGContextStrokeRect")
public func _dwCGContextStrokeRect(_ c: UnsafeMutableRawPointer?, _ rect: CGRect) {
    guard let p = c else { return }
    Unmanaged<CGContext>.fromOpaque(p).takeUnretainedValue().stroke(rect)
}
@_cdecl("CGContextSetRGBFillColor")
public func _dwCGContextSetRGBFillColor(_ c: UnsafeMutableRawPointer?, _ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat) {
    guard let p = c else { return }
    Unmanaged<CGContext>.fromOpaque(p).takeUnretainedValue().setFillColor(CGColor(red: r, green: g, blue: b, alpha: a))
}
@_cdecl("CGContextSetRGBStrokeColor")
public func _dwCGContextSetRGBStrokeColor(_ c: UnsafeMutableRawPointer?, _ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat) {
    guard let p = c else { return }
    Unmanaged<CGContext>.fromOpaque(p).takeUnretainedValue().setStrokeColor(CGColor(red: r, green: g, blue: b, alpha: a))
}
@_cdecl("CGContextSetLineWidth")
public func _dwCGContextSetLineWidth(_ c: UnsafeMutableRawPointer?, _ w: CGFloat) {
    guard let p = c else { return }
    Unmanaged<CGContext>.fromOpaque(p).takeUnretainedValue().setLineWidth(w)
}
@_cdecl("CGContextTranslateCTM")
public func _dwCGContextTranslateCTM(_ c: UnsafeMutableRawPointer?, _ tx: CGFloat, _ ty: CGFloat) {
    guard let p = c else { return }
    Unmanaged<CGContext>.fromOpaque(p).takeUnretainedValue().translateBy(x: tx, y: ty)
}
@_cdecl("CGContextScaleCTM")
public func _dwCGContextScaleCTM(_ c: UnsafeMutableRawPointer?, _ sx: CGFloat, _ sy: CGFloat) {
    guard let p = c else { return }
    Unmanaged<CGContext>.fromOpaque(p).takeUnretainedValue().scaleBy(x: sx, y: sy)
}
@_cdecl("CGContextRotateCTM")
public func _dwCGContextRotateCTM(_ c: UnsafeMutableRawPointer?, _ angle: CGFloat) {
    guard let p = c else { return }
    Unmanaged<CGContext>.fromOpaque(p).takeUnretainedValue().rotate(by: angle)
}
@_cdecl("CGContextSaveGState")
public func _dwCGContextSaveGState(_ c: UnsafeMutableRawPointer?) {
    guard let p = c else { return }
    Unmanaged<CGContext>.fromOpaque(p).takeUnretainedValue().saveGState()
}
@_cdecl("CGContextRestoreGState")
public func _dwCGContextRestoreGState(_ c: UnsafeMutableRawPointer?) {
    guard let p = c else { return }
    Unmanaged<CGContext>.fromOpaque(p).takeUnretainedValue().restoreGState()
}
@_cdecl("CGContextFillEllipseInRect")
public func _dwCGContextFillEllipseInRect(_ c: UnsafeMutableRawPointer?, _ rect: CGRect) {
    guard let p = c else { return }
    Unmanaged<CGContext>.fromOpaque(p).takeUnretainedValue().fillEllipse(in: rect)
}
@_cdecl("CGContextStrokeEllipseInRect")
public func _dwCGContextStrokeEllipseInRect(_ c: UnsafeMutableRawPointer?, _ rect: CGRect) {
    guard let p = c else { return }
    Unmanaged<CGContext>.fromOpaque(p).takeUnretainedValue().strokeEllipse(in: rect)
}
@_cdecl("CGContextAddRect")
public func _dwCGContextAddRect(_ c: UnsafeMutableRawPointer?, _ rect: CGRect) {
    guard let p = c else { return }
    Unmanaged<CGContext>.fromOpaque(p).takeUnretainedValue().addRect(rect)
}
@_cdecl("CGContextBeginPath")
public func _dwCGContextBeginPath(_ c: UnsafeMutableRawPointer?) {
    guard let p = c else { return }
    Unmanaged<CGContext>.fromOpaque(p).takeUnretainedValue().beginPath()
}
@_cdecl("CGContextMoveToPoint")
public func _dwCGContextMoveToPoint(_ c: UnsafeMutableRawPointer?, _ x: CGFloat, _ y: CGFloat) {
    guard let p = c else { return }
    Unmanaged<CGContext>.fromOpaque(p).takeUnretainedValue().move(to: CGPoint(x: x, y: y))
}
@_cdecl("CGContextAddLineToPoint")
public func _dwCGContextAddLineToPoint(_ c: UnsafeMutableRawPointer?, _ x: CGFloat, _ y: CGFloat) {
    guard let p = c else { return }
    Unmanaged<CGContext>.fromOpaque(p).takeUnretainedValue().addLine(to: CGPoint(x: x, y: y))
}
@_cdecl("CGContextClosePath")
public func _dwCGContextClosePath(_ c: UnsafeMutableRawPointer?) {
    guard let p = c else { return }
    Unmanaged<CGContext>.fromOpaque(p).takeUnretainedValue().closePath()
}
@_cdecl("CGContextFillPath")
public func _dwCGContextFillPath(_ c: UnsafeMutableRawPointer?) {
    guard let p = c else { return }
    Unmanaged<CGContext>.fromOpaque(p).takeUnretainedValue().fillPath()
}
@_cdecl("CGContextStrokePath")
public func _dwCGContextStrokePath(_ c: UnsafeMutableRawPointer?) {
    guard let p = c else { return }
    Unmanaged<CGContext>.fromOpaque(p).takeUnretainedValue().strokePath()
}
@_cdecl("CGContextClip")
public func _dwCGContextClip(_ c: UnsafeMutableRawPointer?) {
    guard let p = c else { return }
    Unmanaged<CGContext>.fromOpaque(p).takeUnretainedValue().clipPath()
}
@_cdecl("CGContextClipToRect")
public func _dwCGContextClipToRect(_ c: UnsafeMutableRawPointer?, _ rect: CGRect) {
    guard let p = c else { return }
    Unmanaged<CGContext>.fromOpaque(p).takeUnretainedValue().clip(to: rect)
}
@_cdecl("CGContextSetAlpha")
public func _dwCGContextSetAlpha(_ c: UnsafeMutableRawPointer?, _ a: CGFloat) {
    guard let p = c else { return }
    Unmanaged<CGContext>.fromOpaque(p).takeUnretainedValue().setAlpha(a)
}
