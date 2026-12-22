import Foundation
import ObjCShim

@main
struct App {
    static func main() {
        // relative URL resolution (RFC 3986) via URLComponents / URL(string:relativeTo:)
        let base = URL(fileURLWithPath: "/a/b/c/doc.txt")
        let baseUrl = base
        func rel(_ s: String) -> String {
            if let u = URL(string: s, relativeTo: baseUrl) { return u.absoluteString + " | " + u.path }
            return "nil"
        }
        print("rel1=\(rel("x.txt"))")
        print("rel2=\(rel("../y.txt"))")
        print("rel3=\(rel("./z/../q.txt"))")
        print("rel4=\(rel("/root/file.txt"))")
        print("rel5=\(rel("?k=v"))")
        print("rel6=\(rel("#frag"))")
        print("rel7=\(rel("//host/share/f"))")
        let hbase = URL(string: "https://example.com/a/b/c")!
        let hrel = URL(string: "../x?q=1#f", relativeTo: hbase)!
        print("rel8=\(hrel.absoluteString) host=\(hrel.host ?? "nil") port=\(hrel.port ?? -1) scheme=\(hrel.scheme ?? "nil") q=\(hrel.query ?? "nil") frag=\(hrel.fragment ?? "nil")")
        let hrel2 = URL(string: "https://other.org:8443/y/z", relativeTo: hbase)!
        print("rel9=\(hrel2.absoluteString) host=\(hrel2.host ?? "nil") port=\(hrel2.port ?? -1)")
        let nsrel = NSURL.URLWithString("sub/file.txt", relativeTo: NSURL(filePath: "/base/dir/"))!
        print("rel10=\(String(cString: nsrel.absoluteString()!)) \(String(cString: nsrel.path()!))")
        print("rel11=\(String(cString: NSURL(string: "https://a.example:99/p/q?x=1#yy")!.hostString()!.utf8String()!)) \(NSURL(string: "https://a.example:99/p/q?x=1#yy")!.portNumber()) \(NSURL(filePath: "/x").portNumber())")
        print("std=\(URL(string: "file:///a//b/./c/../d/")!.standardizedFileURL.path) \(URL(fileURLWithPath: "/a/./b/../c").standardizedFileURL.path)")

        // NSDateComponentsFormatter: localization / zero behavior / fractional / approximations
        let dc = NSDateComponentsFormatter()
        dc.setAllowedUnits(0x20 | 0x40 | 0x80)
        dc.setUnitsStyle(1)
        dc.setZeroFormattingBehavior(2) // dropTrailing
        print("dcf1=\(String(cString: dc.stringFromTimeInterval(3660)!.utf8String()!))")
        dc.setZeroFormattingBehavior(0)
        dc.setUnitsStyle(0)
        print("dcf2=\(String(cString: dc.stringFromTimeInterval(3661)!.utf8String()!))")
        dc.setUnitsStyle(2)
        dc.setAllowedUnits(0x10 | 0x20 | 0x40 | 0x80)
        print("dcf3=\(String(cString: dc.stringFromTimeInterval(90061)!.utf8String()!))")
        dc.setUnitsStyle(3)
        dc.setIncludesApproximationPhrase(1)
        print("dcf4=\(String(cString: dc.stringFromTimeInterval(3600)!.utf8String()!))")
        dc.setIncludesApproximationPhrase(0)
        dc.setIncludesTimeRemainingPhrase(1)
        print("dcf5=\(String(cString: dc.stringFromTimeInterval(7200)!.utf8String()!))")
        dc.setIncludesTimeRemainingPhrase(0)
        dc.setUnitsStyle(4)
        dc.setAllowedUnits(0x80)
        print("dcf6=\(String(cString: dc.stringFromTimeInterval(21)!.utf8String()!)) \(String(cString: dc.stringFromTimeInterval(105)!.utf8String()!))")
        dc.setZeroFormattingBehavior(16)
        print("dcf7=\(String(cString: dc.stringFromTimeInterval(0)!.utf8String()!)) _")
        dc.setZeroFormattingBehavior(0)
        dc.setUnitsStyle(1)
        dc.setAllowedUnits(0x80)
        print("dcf8=\(String(cString: dc.stringFromTimeInterval(-5)!.utf8String()!)) \(String(cString: dc.stringFromTimeInterval(0)!.utf8String()!))")
        let comps = NSDateComponents()
        comps.setYear(1); comps.setMonth(2); comps.setDay(3); comps.setHour(4); comps.setMinute(5); comps.setSecond(6)
        dc.setAllowedUnits(0x04 | 0x08 | 0x10 | 0x20 | 0x40 | 0x80)
        dc.setUnitsStyle(3)
        print("dcf9=\(String(cString: dc.stringFromDateComponents(comps)!.utf8String()!))")

        // NSLocale: language/region/identifier + localized date/number formatting via Locale
        let loc = NSLocale.localeWithLocaleIdentifier("de_DE")
        let loc2 = NSLocale.localeWithLocaleIdentifier("fr_FR")
        let loc3 = NSLocale.localeWithLocaleIdentifier("ja_JP")
        let loc4 = NSLocale.localeWithLocaleIdentifier("zh_CN")
        print("loc=\(String(cString: loc.localeIdentifier().utf8String()!)) \(String(cString: loc.languageCode().utf8String()!)) \(String(cString: loc.regionCode().utf8String()!)) \(String(cString: (loc.objectForKey(NSString(utf8String: "NSLocaleLanguageCode"))! as NSString).utf8String()!))")
        let df = NSDateFormatter()
        df.setLocaleIdentifier("de_DE")
        df.setDateStyle(2); df.setTimeStyle(0)
        let d = NSDate(timeIntervalSince1970: 1700000000)
        print("locfmt=\(String(cString: df.stringFromDate(d)!.utf8String()!))")
        df.setLocaleIdentifier("fr_FR")
        print("locfmt2=\(String(cString: df.stringFromDate(d)!.utf8String()!))")
        df.setLocaleIdentifier("ja_JP")
        print("locfmt3=\(String(cString: df.stringFromDate(d)!.utf8String()!))")
        df.setLocaleIdentifier("zh_CN")
        print("locfmt4=\(String(cString: df.stringFromDate(d)!.utf8String()!))")
        let nf = NSNumberFormatter()
        nf.setNumberStyle(1)
        nf.setLocaleIdentifier("de_DE")
        nf.setUsesGroupingSeparator(1)
        print("nfde=\(String(cString: nf.stringFromNumber(NSNumber(double: 1234567.5)).utf8String()!))")
        nf.setLocaleIdentifier("fr_FR")
        print("nffr=\(String(cString: nf.stringFromNumber(NSNumber(double: 1234567.5)).utf8String()!))")
        nf.setLocaleIdentifier("en_US")
        print("nfen=\(String(cString: nf.stringFromNumber(NSNumber(double: 1234567.5)).utf8String()!))")
        nf.setNumberStyle(2)
        print("ncur=\(String(cString: nf.stringFromNumber(NSNumber(double: 1234.5)).utf8String()!))")
    }
}
