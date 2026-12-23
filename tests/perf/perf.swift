// P24: performance benchmark + cache/dirty-rect verification.
import Foundation
import CoreGraphics
import QuartzCore
import AppKit
import SwiftUI

@_silgen_name("dw_ws_register_app") func dw_ws_register_app(_ pid: Int32, _ name: UnsafePointer<CChar>?, _ bid: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_ws_window_create") func dw_ws_window_create(_ pid: Int32, _ title: UnsafePointer<CChar>?, _ x: Int32, _ y: Int32, _ w: Int32, _ h: Int32, _ style: Int32) -> UInt64
@_silgen_name("dw_ws_window_set_pixels") func dw_ws_window_set_pixels(_ id: UInt64, _ w: Int32, _ h: Int32, _ rgba: UnsafePointer<UInt8>?, _ len: Int) -> Int32
@_silgen_name("dw_fs_write_file") func dw_fs_write_file(_ path: UnsafePointer<CChar>, _ data: UnsafePointer<CChar>?, _ len: Int) -> Int32
@_silgen_name("dw_ws_composite") func dw_ws_composite(_ out: UnsafeMutablePointer<UInt8>?, _ outLen: Int, _ w: Int32, _ h: Int32) -> Int32

struct BenchView: View {
    @State var count = 1
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Bench \(count)").foregroundColor(.white)
            HStack(spacing: 4) {
                Color.red.frame(width: 12, height: 12)
                Color.green.frame(width: 12, height: 12)
                Color.blue.frame(width: 12, height: 12)
                Text("row").foregroundColor(.white)
            }
            Button("Go") { count += 1 }
        }
        .padding(6)
        .frame(width: 200, height: 120)
        .background(Color(red: 0.1, green: 0.2, blue: 0.4))
    }
}

@main
struct P24Perf {
    static func main() {
        // ---- 1. SwiftUI build + layout + record (no raster) ----
        let r = _SwiftUIRenderer(width: 200, height: 120)
        let view = BenchView()
        let t0 = Date().timeIntervalSince1970
        let N = 50
        for _ in 0..<N { _ = r.buildTree(view) }
        let t1 = Date().timeIntervalSince1970
        let buildMs = (t1 - t0) * 1000.0 / Double(N)
        let t2 = Date().timeIntervalSince1970
        var ctx: CGContext? = nil
        for _ in 0..<N { ctx = r.render(view) }
        let t3 = Date().timeIntervalSince1970
        let renderMs = (t3 - t2) * 1000.0 / Double(N)
        let ops = ctx?.ops.count ?? 0
        let texts = r.stats.texts.joined(separator: "|")
        print("perf_build_ms=\(String(format: "%.2f", buildMs)) render_ms=\(String(format: "%.2f", renderMs)) ops=\(ops) texts=\(texts)")

        // ---- 2. rasterization time ----
        let c = ctx ?? CGContext(width: 200, height: 120)
        let t4 = Date().timeIntervalSince1970
        var lastPx: [UInt8] = []
        let RN = 20
        for _ in 0..<RN {
            let ras = _CGRaster(width: 200, height: 120)
            ras.render(ops: c.ops)
            lastPx = ras.rgbaBytes()
        }
        let t5 = Date().timeIntervalSince1970
        let rasterMs = (t5 - t4) * 1000.0 / Double(RN)
        var h: UInt64 = 1469598103934665603
        for b in lastPx { h = (h ^ UInt64(b)) &* 1099511628211 }
        print("perf_raster_ms=\(String(format: "%.2f", rasterMs)) bytes=\(lastPx.count) hash=\(h)")

        // ---- 3. raster cache: second rasterize reuses the cached buffer ----
        let ctx2 = CGContext(width: 200, height: 120)
        ctx2.setFillColor(CGColor(red: 1, green: 0, blue: 0, alpha: 1))
        ctx2.fill(CGRect(x: 0, y: 0, width: 200, height: 120))
        let a1 = ctx2.rasterize()
        let t6 = Date().timeIntervalSince1970
        for _ in 0..<100 { _ = ctx2.rasterize() }
        let t7 = Date().timeIntervalSince1970
        let cacheMs = (t7 - t6) * 1000.0 / 100.0
        let a2 = ctx2.rasterize()
        print("perf_cache_ms=\(String(format: "%.3f", cacheMs)) same=\(a1 == a2) size=\(a1.count)")

        // ---- 4. window server composite time (1024x768, 2 windows) ----
        let ws = _DWWindowServer.shared
        ws.reset()
        _ = dw_ws_register_app(1, "One", "com.example.one")
        let w1 = dw_ws_window_create(1, "W1", 40, 40, 320, 200, 1)
        _ = dw_ws_window_set_pixels(w1, 320, 200, lastPx, lastPx.count)
        let w2 = dw_ws_window_create(1, "W2", 200, 120, 320, 200, 1)
        _ = dw_ws_window_set_pixels(w2, 320, 200, lastPx, lastPx.count)
        let t8 = Date().timeIntervalSince1970
        var scene: [UInt8] = []
        for _ in 0..<5 {
            let n = 1024 * 768 * 4
            var buf = [UInt8](repeating: 0, count: n)
            _ = buf.withUnsafeMutableBufferPointer { p in dw_ws_composite(p.baseAddress, p.count, 1024, 768) }
            scene = buf
        }
        let t9 = Date().timeIntervalSince1970
        let compMs = (t9 - t8) * 1000.0 / 5.0
        print("perf_composite_ms=\(String(format: "%.2f", compMs)) bytes=\(scene.count)")

        // ---- 5. dirty-rect blit to framebuffer: only dirty rows written ----
        let fbPath = "/tmp/dw_p24_fb.bin"
        fbPath.withCString { p in _ = dw_fs_write_file(p, nil, 0) }
        let fb = CGFramebuffer(path: fbPath)
        if let fb {
            fb.doubleBuffered = true
            let small = [UInt8](repeating: 200, count: 40 * 40 * 4)
            _ = fb.presentPixels(small, srcWidth: 40, srcHeight: 40, flipY: false, x: 10, y: 10)
            _ = fb.swap()
            let dirty = fb.lastSwapBytes
            _ = fb.presentPixels(small, srcWidth: 40, srcHeight: 40, flipY: false, x: 10, y: 10)
            _ = fb.swap()
            let full = 200 * 140 * 4
            print("perf_fb=\(fb.width)x\(fb.height) dirtySwapBytes=\(dirty) fullBytes=\(full) swaps=\(fb.swapCount)")
        } else {
            print("perf_fb=unavailable")
        }

        // ---- 6. glyph cache hit: repeated text draws reuse cached glyphs ----
        let t10 = Date().timeIntervalSince1970
        let c3 = CGContext(width: 400, height: 60)
        for i in 0..<100 {
            c3.drawTextAligned("Hello World \(i % 10)", in: CGRect(x: 0, y: 0, width: 400, height: 60), fontSize: 14, color: CGColor(red: 0, green: 0, blue: 0, alpha: 1), alignment: 0)
        }
        let t11 = Date().timeIntervalSince1970
        let textMs = (t11 - t10) * 1000.0 / 100.0
        print("perf_text_ms=\(String(format: "%.3f", textMs)) ops=\(c3.ops.count)")
        print("P24_PERF_DONE")
    }
}
