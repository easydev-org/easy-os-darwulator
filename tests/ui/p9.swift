import Foundation
import CoreGraphics
import QuartzCore
import AppKit
import SwiftUI
import Observation

@_silgen_name("dw_fs_write_file")
func _dwWriteFile(_ path: UnsafePointer<CChar>?, _ data: UnsafeRawPointer?, _ len: Int) -> Int32
@_silgen_name("dw_fs_read_file")
func _dwReadFile(_ path: UnsafePointer<CChar>?, _ outLen: UnsafeMutablePointer<Int>?) -> UnsafeMutableRawPointer?

// ---- helpers to encode a PNG (RGBA, filter 0, zlib stored blocks) ----
func _crc32(_ data: [UInt8]) -> UInt32 {
    var c: UInt32 = 0xFFFFFFFF
    for b in data {
        c ^= UInt32(b)
        var k = 0
        while k < 8 { c = (c & 1) != 0 ? (c >> 1) ^ 0xEDB88320 : c >> 1; k += 1 }
    }
    return c ^ 0xFFFFFFFF
}
func _be32(_ v: UInt32) -> [UInt8] { return [UInt8(v >> 24), UInt8((v >> 16) & 255), UInt8((v >> 8) & 255), UInt8(v & 255)] }
func _chunk(_ type: String, _ body: [UInt8]) -> [UInt8] {
    var out: [UInt8] = _be32(UInt32(body.count))
    let t = Array(type.utf8)
    out.append(contentsOf: t)
    out.append(contentsOf: body)
    var crcIn: [UInt8] = t
    crcIn.append(contentsOf: body)
    out.append(contentsOf: _be32(_crc32(crcIn)))
    return out
}
func _adler32(_ data: [UInt8]) -> UInt32 {
    var a: UInt32 = 1, b: UInt32 = 0
    for x in data { a = (a + UInt32(x)) % 65521; b = (b + a) % 65521 }
    return (b << 16) | a
}
/// zlib stream with stored (uncompressed) deflate blocks.
func _zlibStore(_ data: [UInt8]) -> [UInt8] {
    var out: [UInt8] = [0x78, 0x01]
    var i = 0
    while i < data.count {
        let n = min(65535, data.count - i)
        let last: UInt8 = i + n >= data.count ? 1 : 0
        out.append(last)
        out.append(UInt8(n & 255)); out.append(UInt8(n >> 8))
        out.append(UInt8((~n) & 255)); out.append(UInt8(((~n) >> 8) & 255))
        out.append(contentsOf: data[i..<i+n])
        i += n
    }
    out.append(contentsOf: _be32(_adler32(data)))
    return out
}
func makePNG(width: Int, height: Int, rgba: [UInt8]) -> [UInt8] {
    var raw: [UInt8] = []
    for y in 0..<height {
        raw.append(0)
        raw.append(contentsOf: rgba[y*width*4..<(y+1)*width*4])
    }
    var out: [UInt8] = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]
    var ihdr: [UInt8] = []
    ihdr.append(contentsOf: _be32(UInt32(width)))
    ihdr.append(contentsOf: _be32(UInt32(height)))
    ihdr.append(contentsOf: [8, 6, 0, 0, 0] as [UInt8])
    out.append(contentsOf: _chunk("IHDR", ihdr))
    out.append(contentsOf: _chunk("IDAT", _zlibStore(raw)))
    out.append(contentsOf: _chunk("IEND", []))
    return out
}

// ---- test views ----
struct ImageProbe: View {
    var body: some View {
        VStack(spacing: 4) {
            Image(CGImage(width: 2, height: 2, rgba: [
                255, 0, 0, 255,   0, 255, 0, 255,
                0, 0, 255, 255,   255, 255, 0, 255,
            ], label: "checker"))
            .resizable()
            .frame(width: 40, height: 40)
            Image(systemName: "star")
        }
        .frame(width: 80, height: 80)
    }
}

struct ListProbe: View {
    var body: some View {
        List {
            ForEach(0..<3) { i in
                Text("row\(i)")
            }
        }
        .frame(width: 120, height: 90)
    }
}

struct ScrollProbe: View {
    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 0) {
                Color.red.frame(width: 30, height: 20)
                Color.green.frame(width: 30, height: 20)
                Color.blue.frame(width: 30, height: 20)
            }
        }
        .frame(width: 50, height: 20)
    }
}

struct ShadowProbe: View {
    var body: some View {
        Text("S").padding(8).background(Color.white).shadow(radius: 3)
    }
}

struct RoundProbe: View {
    var body: some View {
        Color.red.frame(width: 40, height: 40).cornerRadius(10)
    }
}

@main
struct P9Test {
    static func main() {
        // ---- anti-aliased rasterizer ----
        let aa = CGContext(width: 40, height: 40)
        aa.setFillColor(CGColor(red: 1, green: 0, blue: 0, alpha: 1))
        aa.fill(CGRect(x: 10.5, y: 10.25, width: 20, height: 20))
        let edge = aa.rasterPixel(x: 10, y: 15)   // fractional coverage
        let inner = aa.rasterPixel(x: 20, y: 20)
        let outside = aa.rasterPixel(x: 5, y: 5)
        print("aa=edge=\(edge.r),\(edge.g),\(edge.b),\(edge.a) inner=\(inner.r),\(inner.a) out=\(outside.a)")

        let ac = CGContext(width: 40, height: 40)
        ac.setFillColor(CGColor(red: 0, green: 0, blue: 1, alpha: 1))
        ac.fillEllipse(in: CGRect(x: 5, y: 5, width: 30, height: 30))
        let ecenter = ac.rasterPixel(x: 20, y: 20)
        let eedge = ac.rasterPixel(x: 20, y: 5)
        let eout = ac.rasterPixel(x: 20, y: 2)
        print("ellipse=center=\(ecenter.b),\(ecenter.a) edge=\(eedge.b),\(eedge.a) out=\(eout.a)")

        // ---- image drawing (CGImage with pixels) ----
        let r1 = _SwiftUIRenderer(width: 80, height: 80)
        let c1 = r1.render(ImageProbe())
        let tl = c1.rasterPixel(x: 25, y: 10)
        let tr = c1.rasterPixel(x: 55, y: 10)
        let bl = c1.rasterPixel(x: 25, y: 40)
        let br = c1.rasterPixel(x: 55, y: 40)
        print("image=tl=\(tl.r),\(tl.g),\(tl.b) tr=\(tr.r),\(tr.g),\(tr.b) bl=\(bl.r),\(bl.g),\(bl.b) br=\(br.r),\(br.g),\(br.b)")

        // ---- PNG decode via NSImage(contentsOfFile:) ----
        let pngPixels: [UInt8] = [
            255, 0, 0, 255,   0, 255, 0, 255,
            0, 0, 255, 255,   255, 255, 0, 255,
        ]
        let png = makePNG(width: 2, height: 2, rgba: pngPixels)
        let p = "/tmp/dw_test.png"
        png.withUnsafeBytes { raw in p.withCString { _ = _dwWriteFile($0, raw.baseAddress, png.count) } }
        if let img = NSImage(contentsOfFile: p), let cg = img.cgImage {
            print("png=size=\(Int(img.size.width))x\(Int(img.size.height)) px0=\(cg.pixels[0]),\(cg.pixels[1]),\(cg.pixels[2]) px3=\(cg.pixels[12]),\(cg.pixels[13]),\(cg.pixels[14])")
        } else {
            print("png=nil")
        }
        // draw NSImage into a context
        let ic = CGContext(width: 20, height: 20)
        if let img = NSImage(contentsOfFile: p) {
            NSGraphicsContext.setCurrent(NSGraphicsContext(cg: ic))
            img.draw(in: CGRect(x: 0, y: 0, width: 20, height: 20))
            NSGraphicsContext.setCurrent(nil)
        }
        let ip = ic.rasterPixel(x: 5, y: 5)
        print("nsimage_draw=\(ip.r),\(ip.g),\(ip.b),\(ip.a) ops=\(ic.ops.map { $0.name })")

        // ---- List with row separators ----
        let r2 = _SwiftUIRenderer(width: 120, height: 90)
        let c2 = r2.render(ListProbe())
        let ops2 = c2.ops.map { $0.name }
        print("list=texts=\(r2.stats.texts.joined(separator: ",")) fills=\(ops2.filter { $0 == "fill" }.count)")
        let lc = c2.rasterPixel(x: 60, y: 30)
        print("list_bg=\(lc.r),\(lc.g),\(lc.b),\(lc.a)")

        // ---- horizontal ScrollView clips ----
        let r3 = _SwiftUIRenderer(width: 50, height: 20)
        let c3 = r3.render(ScrollProbe())
        let s1 = c3.rasterPixel(x: 10, y: 10)   // red
        let s2 = c3.rasterPixel(x: 40, y: 10)   // green
        let s3 = c3.rasterPixel(x: 55, y: 10)   // clipped out (out of bounds)
        print("scroll=\(s1.r),\(s1.g),\(s1.b) \(s2.r),\(s2.g),\(s2.b) ops=\(c3.ops.map { $0.name }.contains("clip"))")
        _ = s3

        // ---- shadow ----
        let r4 = _SwiftUIRenderer(width: 60, height: 60)
        let c4 = r4.render(ShadowProbe())
        let ops4 = c4.ops.map { $0.name }
        print("shadow=alpha=\(ops4.contains("setAlpha")) fills=\(ops4.filter { $0 == "fillPath" }.count)")

        // ---- rounded clip ----
        let r5 = _SwiftUIRenderer(width: 60, height: 60)
        let c5 = r5.render(RoundProbe())
        let corner = c5.rasterPixel(x: 1, y: 1)
        let mid = c5.rasterPixel(x: 20, y: 20)
        print("round=corner=\(corner.r),\(corner.a) mid=\(mid.r),\(mid.a) ops=\(c5.ops.map { $0.name })")

        // ---- standardWindowButton ----
        let win = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 200, height: 120), styleMask: 1, backing: 0, defer: false)
        let b1 = win.standardWindowButton(.closeButton)
        let b2 = win.standardWindowButton(.miniaturizeButton)
        let b3 = win.standardWindowButton(.zoomButton)
        print("traffic=\(b1?.title ?? "nil")/\(b2?.title ?? "nil")/\(b3?.title ?? "nil") frames=\(Int(b1?.frame.origin.x ?? -1)),\(Int(b1?.frame.origin.y ?? -1)) actions=\(b1?.action ?? "-"),\(b2?.action ?? "-"),\(b3?.action ?? "-")")
        print("P9_TEST_DONE")
    }
}
