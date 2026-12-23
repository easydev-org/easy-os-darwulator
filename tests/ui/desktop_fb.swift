import Foundation
import CoreGraphics
import QuartzCore
import AppKit

@_silgen_name("getenv")
func _dfGetenv(_ name: UnsafePointer<CChar>?) -> UnsafePointer<CChar>?
@_silgen_name("dw_ws_register_app")
func _dfWsRegisterApp(_ pid: Int32, _ name: UnsafePointer<CChar>?, _ bid: UnsafePointer<CChar>?) -> Int32
@_silgen_name("dw_ws_input")
func _dfWsInput(_ kind: Int32, _ gx: Double, _ gy: Double, _ code: Int32, _ flags: Int32, _ ch: UInt32) -> Int64
@_silgen_name("dw_ws_window_info")
func _dfWsWindowInfo(_ i: Int32, _ out: UnsafeMutablePointer<Int64>?) -> Int32
@_silgen_name("dw_ws_window_title")
func _dfWsWindowTitle(_ i: Int32, _ buf: UnsafeMutablePointer<UInt8>?, _ cap: Int) -> Int32

@main
struct DesktopFB {
    static func env(_ name: String) -> String? {
        let p = name.withCString { _dfGetenv($0) }
        guard let p = p else { return nil }
        return String(cString: p)
    }
    static func winTitle(_ i: Int32) -> String {
        var buf = [UInt8](repeating: 0, count: 128)
        let n = buf.withUnsafeMutableBufferPointer { p in _dfWsWindowTitle(i, p.baseAddress, p.count) }
        if n <= 0 { return "" }
        return String(decoding: buf[0..<min(Int(n), buf.count)], as: UTF8.self)
    }
    static func main() {
        let ws = _DWWindowServer.shared
        ws.reset()
        let app = NSApplication.sharedApplication()
        app.appName = "Demo"
        _ = _dfWsRegisterApp(1, "Demo", "com.example.demo")
        _ = _dfWsRegisterApp(2, "Second", "com.example.second")
        app._wsSyncMenu()

        // Window 1 (red) and window 2 (blue); w2 is key/topmost.
        let w1 = NSWindow(contentRect: CGRect(x: 10, y: 10, width: 80, height: 60), styleMask: 1, backing: 2, defer: false)
        w1.title = "Red"
        let rv = NSView(frame: CGRect(x: 0, y: 0, width: 80, height: 60))
        rv.backgroundColor = NSColor(cg: CGColor(red: 1, green: 0, blue: 0, alpha: 1))
        w1.contentView = rv
        w1.makeKeyAndOrderFront(nil)
        let w2 = NSWindow(contentRect: CGRect(x: 60, y: 40, width: 80, height: 60), styleMask: 1, backing: 2, defer: false)
        w2.title = "Blue"
        let bv = NSView(frame: CGRect(x: 0, y: 0, width: 80, height: 60))
        bv.backgroundColor = NSColor(cg: CGColor(red: 0, green: 0, blue: 1, alpha: 1))
        w2.contentView = bv
        w2.makeKeyAndOrderFront(nil)

        let W = 200, H = 140
        let mbh = ws.menuBarHeight(), tbh = ws.titleBarHeight()
        // Pixels: w1 exclusive red; overlap (70, 40+mbh+tbh+4) blue (w2 on top).
        let redPx = ws.pixel(x: 20, y: 10 + mbh + tbh + 4, width: W, height: H)
        let bluePx = ws.pixel(x: 70, y: 40 + mbh + tbh + 4, width: W, height: H)
        let mbPx = ws.pixel(x: 5, y: 5, width: W, height: H)
        let dockPx = ws.pixel(x: 190, y: 120, width: W, height: H)
        let tbPx = ws.pixel(x: 80, y: 40 + mbh + 3, width: W, height: H)
        let tlPx = ws.pixel(x: 60 + 16, y: 40 + mbh + tbh / 2, width: W, height: H)
        print("desktop=windows=\(Int(dw_ws_window_count())) key=\(winTitle(-1)) red=\(redPx.r),\(redPx.g),\(redPx.b) blue=\(bluePx.r),\(bluePx.g),\(bluePx.b)")
        print("scene=menubar=\(mbPx.r > 200) dock=\(dockPx.r < 80) titlebar=\(tbPx.r > 230) close=\(tlPx.r > 200 && tlPx.g < 160)")

        // Clipboard sync through the window server.
        let pb = NSPasteboard.general
        _ = pb.clearContents()
        _ = pb.setString("easyos desktop", forType: .string)
        var cbuf = [UInt8](repeating: 0, count: 64)
        let cn = cbuf.withUnsafeMutableBufferPointer { p in
            "public.utf8-plain-text".withCString { k in dw_ws_clipboard_get(k, p.baseAddress, p.count) }
        }
        let clip = String(decoding: cbuf[0..<max(0, Int(cn))], as: UTF8.self)
        print("clipboard=\(clip)")

        // Input routing: click on w1's exclusive area -> w1 becomes key window.
        let hit = _dfWsInput(1, 20, 30, 0, 0, 0) // w1-only area in window-server frame coords
        var info = [Int64](repeating: 0, count: 16)
        _ = _dfWsWindowInfo(-1, &info)
        print("input=hit=\(hit) key=\(winTitle(-1)) keypid=\(info[1])")

        // Re-focus w2 for the final frame, then composite and present to /dev/fb0.
        _ = _dfWsInput(1, 70, 90, 0, 0, 0) // overlap -> topmost w2
        let fbPath = env("DW_FB_PATH") ?? "/dev/fb0"
        guard let fb = CGFramebuffer(path: fbPath) else { print("fb_open=false"); print("DESKTOP_FB_DONE"); return }
        let ok = ws.presentScene(to: fb, width: W, height: H)
        print("fb=\(fb.width)x\(fb.height) present=\(ok)")
        print("DESKTOP_FB_DONE")
    }
}

@_silgen_name("dw_ws_window_count")
func dw_ws_window_count() -> Int32
@_silgen_name("dw_ws_clipboard_get")
func dw_ws_clipboard_get(_ kind: UnsafePointer<CChar>?, _ buf: UnsafeMutablePointer<UInt8>?, _ cap: Int) -> Int32
