import Foundation
import ObjCShim

@_silgen_name("strdup")
func dw_strdup(_ s: UnsafePointer<CChar>) -> UnsafeMutablePointer<CChar>?

struct Stamp: Codable, Equatable {
    var when: Date
    var link: URL
}

@main
struct App {
    static func main() {
        // ---- NSFileManager: URL forms + options + attributes + contentsEqual ----
        let fm = NSFileManager.defaultManager()
        let base = "/tmp/dw_extra_fm"
        _ = fm.removeItem(atPath: UnsafePointer(dw_strdup(base)!))
        let dirURL = URL(fileURLWithPath: base + "/sub", isDirectory: true)
        let mk = fm.createDirectory(at: dirURL, withIntermediateDirectories: 1, attributes: nil)
        let f1 = URL(fileURLWithPath: base + "/sub/a.txt")
        let f2 = URL(fileURLWithPath: base + "/sub/b.txt")
        _ = NSString(utf8String: "hello").writeToFile(UnsafePointer(dw_strdup(f1.path)!))
        let cp = fm.copyItem(at: f1, to: f2)
        print("fm1=\(mk) \(cp) eq=\(fm.contentsEqual(atPath: UnsafePointer(dw_strdup(f1.path)!), andPath: UnsafePointer(dw_strdup(f2.path)!)))")
        let mv = fm.moveItem(at: f2, to: URL(fileURLWithPath: base + "/sub/c.txt"))
        let attrs = fm.attributesOfItem(atPath: UnsafePointer(dw_strdup(base + "/sub/c.txt")!))!
        let size = attrs.numberForKey(NSString(utf8String: "NSFileSize"))!.intValue()
        let type = String(cString: attrs.stringForKey(NSString(utf8String: "NSFileType"))!.utf8String()!)
        let perms = attrs.numberForKey(NSString(utf8String: "NSFilePosixPermissions"))!.intValue()
        print("fm2=\(mv) \(size) \(type) perms=\((perms & 0o777) == 0o644)")
        let urls = fm.contentsOfDirectory(at: URL(fileURLWithPath: base + "/sub"), includingPropertiesForKeys: nil, options: 0)!
        print("fm3=\(urls.count()) \(String(cString: urls.stringAt(0)!.utf8String()!))")
        var isDir: Int32 = 0
        let ex = fm.fileExists(atPath: UnsafePointer(dw_strdup(base + "/sub")!), isDirectory: &isDir)
        print("fm4=\(ex) \(isDir)")
        let rm = fm.removeItem(at: URL(fileURLWithPath: base))
        print("fm5=\(rm) \(fm.fileExists(atPath: UnsafePointer(dw_strdup(base)!)) == 0)")

        // ---- DateFormatter: new tokens (Z, z, D, w, G, K, k) ----
        let df = NSDateFormatter()
        let t = NSDate(timeIntervalSince1970: 1714521600) // 2024-05-01 Wed, day-of-year 122
        df.setDateFormat("yyyy-MM-dd'T'HH:mm:ssZ")
        print("df1=\(String(cString: df.stringFromDate(t)!.utf8String()!))")
        df.setTimeZoneOffset(-5 * 3600)
        print("df2=\(String(cString: df.stringFromDate(t)!.utf8String()!))")
        let parsed = df.date(from: NSString(utf8String: "2024-05-01T00:00:00-0500"))
        print("df3=\(parsed?.timeIntervalSince1970() ?? -1)")
        df.setTimeZoneOffset(0)
        df.setDateFormat("yyyy-DDD")
        print("df4=\(String(cString: df.stringFromDate(t)!.utf8String()!))")
        df.setDateFormat("GGGG yyyy 'week' w")
        print("df5=\(String(cString: df.stringFromDate(t)!.utf8String()!))")
        df.setDateFormat("hh a")
        print("df6=\(String(cString: df.stringFromDate(t)!.utf8String()!))")

        // ---- Vendored value types: ComparisonResult / IndexPath / DateInterval ----
        let cmp: ComparisonResult = .orderedAscending
        print("cmp=\(cmp.rawValue) \(ComparisonResult.orderedSame.rawValue) \(cmp == .orderedAscending)")
        let ip = IndexPath(indexes: [1, 2]).appending(3).appending(IndexPath(index: 4))
        print("ip=\(ip.count) \(ip[0]) \(ip[2]) \(ip[3]) lt=\(IndexPath(index: 1) < ip)")
        let di = DateInterval(start: Date(timeIntervalSince1970: 10), duration: 5)
        let di2 = DateInterval(start: Date(timeIntervalSince1970: 12), end: Date(timeIntervalSince1970: 20))
        let inter = di.intersection(with: di2)!
        print("di=\(di.end.timeIntervalSince1970) \(di.intersects(di2)) \(di.contains(Date(timeIntervalSince1970: 12))) inter=\(inter.start.timeIntervalSince1970)-\(inter.end.timeIntervalSince1970)")

        // ---- Date arithmetic / Codable ----
        let d = Date(timeIntervalSince1970: 100) + 5.0
        let diff = d - Date(timeIntervalSince1970: 100)
        var dm = Date(timeIntervalSince1970: 1)
        dm.addTimeInterval(2.5)
        print("date=\(d.timeIntervalSince1970) \(diff) \(dm.timeIntervalSince1970) ref=\(Date(timeIntervalSinceReferenceDate: 0).timeIntervalSince1970)")

        // ---- URL value type additions + Codable round-trip ----
        let u = URL(fileURLWithPath: "/a/b/c.txt")
        print("url=\(u.pathExtension) \(u.deletingLastPathComponent.path) \(u.deletingPathExtension.path) \(u.appendingPathExtension("md").lastPathComponent) comps=\(u.pathComponents)")
        let enc = JSONEncoder()
        let stamp = Stamp(when: Date(timeIntervalSince1970: 1714521600), link: URL(fileURLWithPath: "/tmp/x.txt"))
        do {
            let data = try enc.encode(stamp)
            let back = try JSONDecoder().decode(Stamp.self, from: data)
            print("codable=\(back == stamp) \(back.when.timeIntervalSince1970) \(back.link.path)")
        } catch { print("codable=FAIL \(error)") }
    }
}
