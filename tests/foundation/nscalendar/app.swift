import Foundation

@main
struct App {
    static func main() {
        let cal = NSCalendar.currentCalendar()
        cal.setTimeZoneOffset(0)
        let d = NSDate(timeIntervalSince1970: 1714521600) // 2024-05-01 Wed
        let c = cal.components(0x04 | 0x08 | 0x10 | 0x200 | 0x1000, from: d)
        print("nscomp=\(c.getYear())-\(c.getMonth())-\(c.getDay()) wd=\(c.getWeekday()) week=\(c.getWeekOfYear())")
        let c2 = NSDateComponents()
        c2.setYear(2024); c2.setMonth(5); c2.setDay(1)
        let back = cal.date(from: c2)
        print("nsdate=\(back?.timeIntervalSince1970() ?? -1)")
        let add = NSDateComponents()
        add.setMonth(2); add.setDay(0)
        let plus = cal.date(byAdding: add, to: d)!
        let pc = cal.components(0x04 | 0x08 | 0x10, from: plus)
        print("nsadd=\(pc.getYear())-\(pc.getMonth())-\(pc.getDay())")
        print("nssame=\(cal.isDate(NSDate(timeIntervalSince1970: 1714521600 + 100), inSameDayAs: NSDate(timeIntervalSince1970: 1714521600 + 80000)))")
        print("nsrange=\(cal.rangeOfUnit(0x10, inUnit: 0x08, for: d)) \(cal.rangeOfUnit(0x10, inUnit: 0x04, for: d))")
        cal.setTimeZoneOffset(8 * 3600)
        let sh = cal.components(0x20, from: d)
        print("nstz=\(sh.getHour()) offset=\(cal.timeZoneOffset())")
        let c3 = NSDateComponents()
        c3.setYear(2024); c3.setMonth(5); c3.setDay(1); c3.setHour(8)
        let d3 = cal.date(from: c3)!
        print("nsround=\(d3.timeIntervalSince1970() == 1714521600.0)")
        // Invalid month must fail (rolls over or nil; report normalized result)
        let bad = NSDateComponents()
        bad.setYear(2024); bad.setMonth(13); bad.setDay(1)
        if let bd = cal.date(from: bad) {
            let bc = cal.components(0x04 | 0x08, from: bd)
            print("nsnorm=\(bc.getYear())-\(bc.getMonth())")
        } else {
            print("nsnorm=nil")
        }
    }
}
