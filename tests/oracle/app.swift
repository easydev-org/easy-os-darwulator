// P23 oracle corpus app: deterministic cross-framework outputs used as golden
// fixtures on host and easyos (compared byte-for-byte by tests/oracle/run.sh
// and tests/easyos_qemu/matrix.sh).
import Foundation
import CoreGraphics
import QuartzCore
import AppKit
import SwiftUI
import Combine
import UniformTypeIdentifiers
import OSLog

struct OracleView: View {
    @State var count = 3
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Oracle \(count)").foregroundColor(.white)
            HStack(spacing: 4) {
                Color.red.frame(width: 16, height: 16)
                Color.green.frame(width: 16, height: 16)
                Color.blue.frame(width: 16, height: 16)
            }
            Button("Next") { count += 1 }
        }
        .padding(8)
        .frame(width: 160, height: 100)
        .background(Color(red: 0.1, green: 0.2, blue: 0.4))
    }
}

@main
struct OracleApp {
    static func main() {
        // ---- Foundation value semantics ----
        let d = Date(timeIntervalSince1970: 1714521600)
        print("date=\(Int(d.timeIntervalSince1970)) \(d.addingTimeInterval(2.5).timeIntervalSince1970)")
        let u = URL(fileURLWithPath: "/tmp/oracle/dir/file.tar.gz")
        print("url=\(u.path) \(u.lastPathComponent) \(u.pathExtension) \(u.deletingPathExtension.lastPathComponent)")
        let data = Data([0, 1, 2, 250, 255])
        print("data=\(data.count) \(data.bytes) \(data == Data([0, 1, 2, 250, 255]))")
        let s = "Hello, Oracle World"
        print("str=\(s.count) \(s.uppercased()) \(s.lowercased()) \(s.hasPrefix("Hello")) \(s.hasSuffix("World"))")

        // ---- JSON / plist round-trip ----
        let json = "{\"a\":1,\"b\":[true,false,null],\"c\":{\"d\":\"x\"}}"
        let obj = NSJSONSerialization.JSONObject(with: Data(Array(json.utf8)).ns, options: 0) as? NSDictionary
        let n = obj?.numberForKey(NSString(utf8String: "a"))?.intValue() ?? -1
        let arr = obj?.objectForKey(NSString(utf8String: "b")) as? NSArray
        let nested = obj?.objectForKey(NSString(utf8String: "c")) as? NSDictionary
        print("json=a=\(n) arr=\(arr?.count() ?? 0) d=\(nested?.stringForKey(NSString(utf8String: "d")).map { String(cString: $0.utf8String()!) } ?? "")")

        // ---- NSNumberFormatter / DateFormatter ----
        let nf = NSNumberFormatter()
        nf.setNumberStyle(1)
        let n1 = nf.stringFromNumber(NSNumber(double: 1234567.89))
        print("format=\(String(cString: n1.utf8String()!))")

        // ---- Regex ----
        let re = NSRegularExpression(pattern: "([a-z]+)([0-9]+)", options: 0)
        let text = NSString(utf8String: "abc123 xyz9")
        let ms = re.matches(in: text, options: 0, range: NSRange(location: 0, length: text.length()))
        print("regex=\(ms.count())")

        // ---- Predicate ----
        let pred = NSPredicate.predicateWithFormat("age > 30 AND name BEGINSWITH 'A'", args: [])
        let person = NSDictionary()
        person.setNumber(NSString(utf8String: "age"), NSNumber(int64: 35))
        person.setString(NSString(utf8String: "name"), NSString(utf8String: "Alice"))
        print("pred=\(pred.evaluateWithObject(person) != 0)")

        // ---- Keyed archive ----
        let root = NSDictionary()
        root.setString(NSString(utf8String: "k"), NSString(utf8String: "archived"))
        let a = NSKeyedArchiver.archivedDataWithRootObject(root)
        let back = NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(a) as? NSDictionary
        print("archive=\(a.length() > 0) \(back?.stringForKey(NSString(utf8String: "k")).map { String(cString: $0.utf8String()!) } ?? "")")

        // ---- Combine ----
        let subj = PassthroughSubject<Int, Never>()
        var vals: [Int] = []
        let c = subj.map { $0 * 3 }.filter { $0 > 5 }.sink { v in vals.append(v) }
        subj.send(1); subj.send(2); subj.send(3)
        _ = c
        print("combine=\(vals)")

        // ---- UTType ----
        let png = UTType(filenameExtension: "png")
        let jsonT = UTType(mimeType: "application/json")
        print("uti=\(png?.identifier ?? "") \(png?.conforms(to: .image) ?? false) \(jsonT?.identifier ?? "") \(jsonT?.conforms(to: .text) ?? false)")

        // ---- OSLog ----
        OSLogStore.shared.clear()
        let log = Logger(subsystem: "oracle", category: "test")
        log.info("oracle \("value", privacy: .public)")
        log.debug("hidden \("secret", privacy: .private)")
        let entries = OSLogStore.shared.entries(for: log.log)
        print("oslog=\(entries.count) \(entries.first?.message ?? "") \(entries.last?.message ?? "")")

        // ---- CoreGraphics raster determinism ----
        let ctx = CGContext(width: 16, height: 16)
        ctx.setFillColor(CGColor(red: 0.25, green: 0.5, blue: 0.75, alpha: 1))
        ctx.fill(CGRect(x: 0, y: 0, width: 16, height: 16))
        ctx.setFillColor(CGColor(red: 1, green: 0, blue: 0, alpha: 1))
        ctx.fill(CGRect(x: 4, y: 4, width: 8, height: 8))
        let p0 = ctx.rasterPixel(x: 0, y: 0)
        let p1 = ctx.rasterPixel(x: 8, y: 8)
        print("cg=\(p0.r),\(p0.g),\(p0.b),\(p0.a) \(p1.r),\(p1.g),\(p1.b),\(p1.a)")

        // ---- SwiftUI layout + render stats ----
        let r = _SwiftUIRenderer(width: 160, height: 100)
        let rctx = r.render(OracleView())
        print("swiftui=texts=\(r.stats.texts.joined(separator: "|")) ops=\(rctx.ops.count) size=\(rctx.width)x\(rctx.height)")
        let bg = rctx.rasterPixel(x: 3, y: 3)
        print("swiftui_bg=\(bg.r),\(bg.g),\(bg.b),\(bg.a)")
        // deterministic render hash of the rasterized view
        let px = rctx.rasterize()
        var h: UInt64 = 1469598103934665603
        for b in px { h = (h ^ UInt64(b)) &* 1099511628211 }
        print("render_hash=\(h)")

        // ---- AppKit window model ----
        let win = NSWindow(contentRect: CGRect(x: 10, y: 20, width: 160, height: 100), styleMask: 1, backing: 2, defer: false)
        win.title = "Oracle Window"
        let tb = win.standardWindowButton(.closeButton)
        print("appkit=title=\(win.titleString()) buttons=\(tb != nil) frame=\(Int(win.frame.origin.x)),\(Int(win.frame.origin.y)) \(Int(win.frame.size.width))x\(Int(win.frame.size.height))")

        // ---- Strings / formatting ----
        print("fmt=\(String(format: "%@-%04d-%.2f", "x", 7, 3.14159)) \(String(format: "%+d|%x|%X|%%", 5, 255, 255))")
        print("ORACLE_DONE")
    }
}
