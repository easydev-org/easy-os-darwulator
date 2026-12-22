import Foundation

@main
struct App {
    static func main() {
        let t = NSDate(timeIntervalSince1970: 1714521600) // Wed 2024-05-01 UTC
        let df = NSDateFormatter()
        df.setDateFormat("EEEE, d MMMM yyyy")
        let cases: [(String, String)] = [
            ("en_US", "Wednesday, 1 May 2024"),
            ("de_DE", "Mittwoch, 1 Mai 2024"),
            ("fr_FR", "mercredi, 1 mai 2024"),
            ("es_ES", "miércoles, 1 mayo 2024"),
            ("ja_JP", "水曜日, 1 5月 2024"),
            ("zh_CN", "星期三, 1 五月 2024"),
        ]
        for (loc, want) in cases {
            df.setLocaleIdentifier(loc)
            let got = String(cString: df.stringFromDate(t)!.utf8String()!)
            print("loc=\(loc) ok=\(got == want) \(got)")
        }
        // parse with locale names
        df.setLocaleIdentifier("de_DE")
        let d = df.date(from: NSString(utf8String: "Mittwoch, 1 Mai 2024"))
        print("parse=\(d?.timeIntervalSince1970() == 1714521600.0)")
        df.setDateFormat("EEE, d MMM yyyy")
        df.setLocaleIdentifier("fr_FR")
        print("short=\(String(cString: df.stringFromDate(t)!.utf8String()!))")
        // unknown locale falls back to English
        df.setLocaleIdentifier("xx_YY")
        df.setDateFormat("MMMM")
        print("fallback=\(String(cString: df.stringFromDate(t)!.utf8String()!))")
    }
}
