// P2.1 PDF rendering gate: write a PDF page (red fill + blue stroke) with the
// PDF context, read it back with CGPDFDocumentCreateWithURL, then replay the
// page into a CGContext with CGContextDrawPDFPage and check the rasterized
// pixels.
import Foundation
import CoreGraphics

@_silgen_name("CFStringCreateWithCString")
private func _cfStr(_ alloc: UnsafeRawPointer?, _ s: UnsafePointer<CChar>, _ enc: UInt32) -> UnsafeRawPointer?
@_silgen_name("CFURLCreateWithFileSystemPath")
private func _cfURL(_ alloc: UnsafeRawPointer?, _ path: UnsafeRawPointer?, _ style: Int32, _ isDir: Bool) -> UnsafeRawPointer?
@_silgen_name("CGPDFContextCreateWithURL")
private func _pdfCreate(_ url: UnsafeRawPointer?, _ box: UnsafePointer<CGRect>?, _ aux: UnsafeRawPointer?) -> OpaquePointer?
@_silgen_name("CGPDFContextBeginPage")
private func _pdfBegin(_ ctx: OpaquePointer?, _ info: UnsafeRawPointer?)
@_silgen_name("CGPDFContextEndPage")
private func _pdfEnd(_ ctx: OpaquePointer?)
@_silgen_name("CGPDFContextClose")
private func _pdfClose(_ ctx: OpaquePointer?)
@_silgen_name("CGPDFDocumentCreateWithURL")
private func _pdfDoc(_ url: UnsafeRawPointer?) -> OpaquePointer?
@_silgen_name("CGPDFDocumentGetNumberOfPages")
private func _pdfPages(_ doc: OpaquePointer?) -> Int
@_silgen_name("CGPDFDocumentGetPage")
private func _pdfPage(_ doc: OpaquePointer?, _ n: Int) -> OpaquePointer?
@_silgen_name("CGContextDrawPDFPage")
private func _drawPDFPage(_ ctx: UnsafeRawPointer?, _ page: UnsafeRawPointer?)

@main
struct DrawProbe {
    static func main() {
        let path = NSTemporaryDirectory() + "dw_pdf_draw_probe.pdf"
        var box = CGRect(x: 0, y: 0, width: 100, height: 80)
        let cpath = path.withCString { _cfStr(nil, $0, 0x08000100) }
        let url = cpath.flatMap { _cfURL(nil, $0, 0, false) }
        var ctx: OpaquePointer? = nil
        if let u = url { ctx = _pdfCreate(u, &box, nil) }
        print("ctx=\(ctx != nil)")
        if let c = ctx {
            _pdfBegin(c, nil)
            // draw via the Swift CGContext API into the PDF context's op stream
            let g = Unmanaged<CGContext>.fromOpaque(UnsafeRawPointer(c)).takeUnretainedValue()
            g.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
            g.fill(CGRect(x: 10, y: 10, width: 30, height: 20))
            g.setStrokeColor(red: 0, green: 0, blue: 1, alpha: 1)
            g.setLineWidth(2)
            g.stroke(CGRect(x: 60, y: 40, width: 20, height: 20))
            _pdfEnd(c)
            _pdfClose(c)
        }
        guard let u = url, let doc = _pdfDoc(u) else { print("doc=nil"); print("DRAW_PROBE_DONE"); return }
        print("pages=\(_pdfPages(doc))")
        guard let page = _pdfPage(doc, 1) else { print("page=nil"); print("DRAW_PROBE_DONE"); return }
        let rc = CGContext(width: 100, height: 80)
        _drawPDFPage(Unmanaged.passUnretained(rc).toOpaque(), UnsafeRawPointer(page))
        let buf = rc._rasterBuffer()
        // CGContext raster: row 0 = top; PDF y is bottom-up → red rect y 10..30 maps to rows 80-30..80-10
        func px(_ x: Int, _ y: Int) -> (UInt8, UInt8, UInt8, UInt8) {
            let i = (y * 100 + x) * 4
            return (buf[i], buf[i+1], buf[i+2], buf[i+3])
        }
        let red = px(25, 20)
        let outside = px(5, 5)
        let blue = px(60, 50)
        print("red=\(red.0),\(red.1),\(red.2) outside=\(outside.0),\(outside.1),\(outside.2) stroke=\(blue.0),\(blue.1),\(blue.2) ops=\(rc.ops.count)")
        print("DRAW_PROBE_DONE")
    }
}
