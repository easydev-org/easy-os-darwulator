import Foundation

@main
struct App {
    static func main() {
        let t = Date(timeIntervalSince1970: 1714521600) // 2024-05-01T00:00:00Z
        let df = NSDateFormatter()
        df.setDateFormat("yyyy-MM-dd HH:mm:ss")
        print("df1=\(String(cString: df.stringFromDate(NSDate(timeIntervalSince1970: 1714521600))!.utf8String()!))")
        df.setDateFormat("EEEE, MMMM d, yyyy h:mm a")
        print("df2=\(String(cString: df.stringFromDate(NSDate(timeIntervalSince1970: 1714521600))!.utf8String()!))")
        df.setDateFormat("yyyy-MM-dd HH:mm:ss")
        let parsed = df.date(from: NSString(utf8String: "2024-05-01 00:00:00"))
        print("df3=\(parsed?.timeIntervalSince1970() ?? -1) round=\(parsed?.timeIntervalSince1970() == 1714521600)")
        let bad = df.date(from: NSString(utf8String: "2024/05/01"))
        print("dfbad=\(bad == nil)")
        df.setTimeZoneOffset(8 * 3600)
        print("df4=\(String(cString: df.stringFromDate(NSDate(timeIntervalSince1970: 1714521600))!.utf8String()!)) back=\(df.date(from: NSString(utf8String: "2024-05-01 08:00:00"))?.timeIntervalSince1970() ?? -1)")
        df.setTimeZoneOffset(0)
        let dfm = NSDateFormatter()
        dfm.setDateFormat("MMM d, yyyy")
        print("df5=\(String(cString: dfm.stringFromDate(NSDate(timeIntervalSince1970: 1714521600))!.utf8String()!))")

        var cal = Calendar(identifier: "gregorian")
        cal.timeZone = TimeZone(secondsFromGMT: 0)
        let d = Date(timeIntervalSince1970: 1714521600)
        print("cal1=\(cal.component(.year, from: d))-\(cal.component(.month, from: d))-\(cal.component(.day, from: d)) wd=\(cal.component(.weekday, from: d))")
        let sod = cal.startOfDay(for: Date(timeIntervalSince1970: 1714521600 + 3600 * 15))
        print("cal2=\(sod.timeIntervalSince1970)")
        print("cal3=\(cal.isDate(Date(timeIntervalSince1970: 1714521600 + 100), inSameDayAs: Date(timeIntervalSince1970: 1714521600 + 80000)))")
        let comps = Calendar.DateComponents(year: 1, month: 2, day: 0)
        let added = cal.date(byAdding: comps, to: d)!
        print("cal4=\(added.timeIntervalSince1970) \(cal.component(.year, from: added))-\(cal.component(.month, from: added))-\(cal.component(.day, from: added))")
        let comps2 = cal.dateComponents([.year, .month, .day], from: Date(timeIntervalSince1970: 1717200000)) // 2024-06-01
        print("cal5=\(comps2.value(for: .year) ?? 0)-\(comps2.value(for: .month) ?? 0)-\(comps2.value(for: .day) ?? 0)")
        let tz = TimeZone(identifier: "Asia/Shanghai")!
        let c3 = cal.dateComponents(in: tz, from: d)
        print("cal6=\(c3.hour ?? -1)")
    }
}
