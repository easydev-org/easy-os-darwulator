import Foundation
import ObjCShim

@_silgen_name("strdup")
func dw_strdup(_ s: UnsafePointer<CChar>) -> UnsafeMutablePointer<CChar>?

@main
struct App {
    static func main() {
        // ---- NSDateFormatter style-based formatting ----
        let t = NSDate(timeIntervalSince1970: 1714521600) // 2024-05-01 Wed 00:00 UTC
        let df = NSDateFormatter()
        df.setLocaleIdentifier("en_US")
        df.setDateStyle(2)   // medium
        df.setTimeStyle(0)
        print("ds1=\(String(cString: df.stringFromDate(t)!.utf8String()!))")
        df.setDateStyle(3)   // long
        print("ds2=\(String(cString: df.stringFromDate(t)!.utf8String()!))")
        df.setDateStyle(4)   // full
        print("ds3=\(String(cString: df.stringFromDate(t)!.utf8String()!))")
        df.setDateStyle(2); df.setTimeStyle(1) // medium date + short time
        print("ds4=\(String(cString: df.stringFromDate(t)!.utf8String()!))")
        df.setLocaleIdentifier("de_DE")
        df.setDateStyle(3); df.setTimeStyle(0)
        print("ds5=\(String(cString: df.stringFromDate(t)!.utf8String()!))")
        df.setLocaleIdentifier("ja_JP")
        df.setDateStyle(4); df.setTimeStyle(0)
        print("ds6=\(String(cString: df.stringFromDate(t)!.utf8String()!))")
        // template
        let tpl = NSDateFormatter.dateFormatFromTemplate("yyyyMMdd", options: 0, locale: "en_US")!
        print("tpl=\(String(cString: tpl.utf8String()!))")
        let tplDe = NSDateFormatter.dateFormatFromTemplate("yyyyMMdd", options: 0, locale: "de_DE")!
        print("tpl2=\(String(cString: tplDe.utf8String()!))")
        // style parse round trip
        df.setLocaleIdentifier("en_US"); df.setDateStyle(2); df.setTimeStyle(0)
        let s = df.stringFromDate(t)!
        let back = df.date(from: s)
        print("ds7=\(back?.timeIntervalSince1970() == 1714521600.0)")

        // ---- NSFileManager URL error-out ----
        let fm = NSFileManager.defaultManager()
        let base = "/tmp/dw_style_url"
        _ = fm.removeItem(atPath: UnsafePointer(dw_strdup(base)!))
        var err: UnsafeRawPointer? = nil
        let u = URL(fileURLWithPath: base)
        let mk = fm.createDirectory(at: u, withIntermediateDirectories: 1, attributes: nil, error: &err)
        err = nil
        let rm = fm.removeItem(at: URL(fileURLWithPath: base + "/missing"), error: &err)
        let e = err.map { Unmanaged<NSError>.fromOpaque($0).takeUnretainedValue() }
        print("url=\(mk) \(rm) \(String(cString: e!.errorDomain()!)):\(e!.errorCode())")
        err = nil
        let f = URL(fileURLWithPath: base + "/a.txt")
        _ = NSString(utf8String: "x").writeToFile(UnsafePointer(dw_strdup(f.path)!))
        let cp = fm.copyItem(at: f, to: URL(fileURLWithPath: base + "/b.txt"), error: &err)
        let list = fm.contentsOfDirectory(at: u, includingPropertiesForKeys: nil, options: 0, error: &err)!
        print("url2=\(cp) \(list.count()) \(String(cString: list.stringAt(0)!.utf8String()!))")
        _ = fm.removeItem(atPath: UnsafePointer(dw_strdup(base)!))

        // ---- NSIndexSet / NSMutableIndexSet ----
        let iset = NSIndexSet.indexSetWithIndex(5)
        let mset = NSMutableIndexSet()
        mset.addIndex(3); mset.addIndex(1); mset.addIndex(3); mset.addIndex(7)
        mset.removeIndex(3)
        print("iset=\(iset.count()) \(iset.containsIndex(5)) \(iset.containsIndex(4)) mset=\(mset.count()) \(mset.firstIndex())-\(mset.lastIndex()) at0=\(mset.indexAt(0)) at1=\(mset.indexAt(1))")
        mset.addIndexes(iset)
        var sum = 0
        mset.enumerateIndexes { i in sum += i }
        print("iset2=\(mset.count()) sum=\(sum) ge=\(mset.indexGreaterThanOrEqualToIndex(4)) le=\(mset.indexLessThanOrEqualToIndex(4))")
        let mset2 = NSMutableIndexSet()
        mset2.addIndex(1); mset2.addIndex(5); mset2.addIndex(7)
        print("iset3=\(mset.isEqualToIndexSet(mset2)) \(iset.firstIndex()) \(iset.lastIndex())")
        let rset = NSMutableIndexSet()
        rset.addIndexesInRange(NSRange(location: 2, length: 4))
        rset.removeIndexesInRange(NSRange(location: 3, length: 1))
        print("iset4=\(rset.count()) \(rset.indexAt(0)),\(rset.indexAt(1)),\(rset.indexAt(2))")
        rset.shiftIndexesStartingAtIndex(3, by: 10)
        print("iset5=\(rset.indexAt(2))")

        // ---- NSAttributedString ----
        let a = NSAttributedString(string: "hello world")
        let r = a.rangeOfString(NSString(utf8String: "world"))
        let attrs = NSDictionary()
        attrs.setString(NSString(utf8String: "color"), NSString(utf8String: "red"))
        let ma = NSMutableAttributedString(string: "ab")
        ma.addAttribute(NSString(utf8String: "font"), value: NSString(utf8String: "bold"), range: NSRange(location: 0, length: 2))
        ma.appendAttributedString(NSAttributedString(string: "cd"))
        let font = ma.attribute(NSString(utf8String: "font"), atIndex: 1) as? NSString
        print("attr=\(a.length()) \(r.location),\(r.length) \(ma.length()) \(String(cString: ma.string().utf8String()!)) \(String(cString: font!.utf8String()!))")
        ma.replaceCharacters(in: NSRange(location: 1, length: 2), with: NSString(utf8String: "XY"))
        print("attr2=\(String(cString: ma.string().utf8String()!))")
    }
}
