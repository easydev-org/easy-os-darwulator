import Foundation
import ObjCShim

@main
struct App {
    static func main() {
        // ---- NSOrderedSet / NSMutableOrderedSet ----
        let a = NSArray()
        a.addString(NSString(utf8String: "b"))
        a.addString(NSString(utf8String: "a"))
        a.addString(NSString(utf8String: "b"))
        a.addString(NSString(utf8String: "c"))
        let os = NSOrderedSet.orderedSetWithArray(a)
        print("oset=\(os.count()) \(String(cString: (os.objectAtIndex(0) as! NSString).utf8String()!)) \(String(cString: (os.objectAtIndex(1) as! NSString).utf8String()!)) \(os.containsObject(NSString(utf8String: "c"))) \(os.indexOfObject(NSString(utf8String: "c"))) \(os.indexOfObject(NSString(utf8String: "z")) == NSNotFound)")
        let mos = NSMutableOrderedSet()
        mos.addObject(NSString(utf8String: "one"))
        mos.addObject(NSString(utf8String: "two"))
        mos.addObject(NSString(utf8String: "three"))
        mos.addObject(NSString(utf8String: "two"))
        mos.insertObject(NSString(utf8String: "zero"), atIndex: 0)
        mos.removeObjectAtIndex(2)
        print("moset=\(mos.count()) \(String(cString: (mos.firstObject() as! NSString).utf8String()!)) \(String(cString: (mos.lastObject() as! NSString).utf8String()!)) \(String(cString: (mos.objectAtIndex(1) as! NSString).utf8String()!))")
        let mos2 = NSMutableOrderedSet()
        mos2.addObject(NSString(utf8String: "c"))
        mos2.addObject(NSString(utf8String: "a"))
        mos2.addObject(NSString(utf8String: "b"))
        mos2.sortUsingComparator { x, y in
            let xs = String(cString: (x as! NSString).utf8String()!)
            let ys = String(cString: (y as! NSString).utf8String()!)
            if xs < ys { return -1 }
            if xs > ys { return 1 }
            return 0
        }
        let sortedArr = mos2.array()
        let arr = os.array()
        let set = os.set()
        print("moset2=\(String(cString: sortedArr.stringAt(0)!.utf8String()!))\(String(cString: sortedArr.stringAt(1)!.utf8String()!))\(String(cString: sortedArr.stringAt(2)!.utf8String()!)) arr=\(arr.count()) set=\(set.count()) eq=\(os.isEqualToOrderedSet(NSOrderedSet.orderedSetWithArray(arr)))")

        // ---- NSByteCountFormatter ----
        let bc = NSByteCountFormatter()
        print("bc1=\(String(cString: bc.stringFromByteCount(0).utf8String()!)) \(String(cString: bc.stringFromByteCount(1).utf8String()!)) \(String(cString: bc.stringFromByteCount(999).utf8String()!))")
        print("bc2=\(String(cString: bc.stringFromByteCount(1500).utf8String()!)) \(String(cString: bc.stringFromByteCount(1536).utf8String()!))")
        bc.setCountStyle(1)
        print("bc3=\(String(cString: bc.stringFromByteCount(1024).utf8String()!)) \(String(cString: bc.stringFromByteCount(1536).utf8String()!)) \(String(cString: bc.stringFromByteCount(1048576).utf8String()!))")
        bc.setCountStyle(0)
        print("bc4=\(String(cString: bc.stringFromByteCount(1500000).utf8String()!)) \(String(cString: bc.stringFromByteCount(1500000000).utf8String()!))")
        bc.setIncludesUnit(0)
        print("bc5=\(String(cString: bc.stringFromByteCount(1500).utf8String()!))")
        bc.setIncludesUnit(1); bc.setIncludesActualByteCount(1)
        print("bc6=\(String(cString: bc.stringFromByteCount(1500).utf8String()!))")
        print("bc7=\(String(cString: NSByteCountFormatter.stringFromByteCount(2048, countStyle: 1).utf8String()!))")

        // ---- NSDateComponentsFormatter ----
        let dc = NSDateComponentsFormatter()
        dc.setAllowedUnits(0x20 | 0x40 | 0x80)
        dc.setUnitsStyle(1)
        print("dc1=\(String(cString: dc.stringFromTimeInterval(3661)!.utf8String()!))")
        dc.setUnitsStyle(3)
        print("dc2=\(String(cString: dc.stringFromTimeInterval(3661)!.utf8String()!))")
        dc.setUnitsStyle(4)
        print("dc3=\(String(cString: dc.stringFromTimeInterval(3661)!.utf8String()!))")
        dc.setUnitsStyle(1)
        dc.setAllowedUnits(0x10 | 0x20 | 0x40 | 0x80)
        print("dc4=\(String(cString: dc.stringFromTimeInterval(90061)!.utf8String()!))")
        let comps = NSDateComponents()
        comps.setHour(2); comps.setMinute(30); comps.setSecond(5)
        dc.setAllowedUnits(0x20 | 0x40 | 0x80)
        print("dc5=\(String(cString: dc.stringFromDateComponents(comps)!.utf8String()!))")
        let d1 = NSDate(timeIntervalSince1970: 100)
        let d2 = NSDate(timeIntervalSince1970: 100 + 3725)
        dc.setAllowedUnits(0x20 | 0x40 | 0x80)
        dc.setUnitsStyle(1)
        print("dc6=\(String(cString: dc.stringFromDate(d1, to: d2)!.utf8String()!))")
        dc.setMaximumUnitCount(1)
        print("dc7=\(String(cString: dc.stringFromTimeInterval(3661)!.utf8String()!))")

        // ---- NSError userInfo semantics ----
        let inner = NSError(domain: "Inner", code: 9, userInfo: nil)
        let ui = NSDictionary()
        ui.setString(NSString(utf8String: "NSLocalizedDescription"), NSString(utf8String: "outer failed"))
        ui.setString(NSString(utf8String: "NSLocalizedFailureReason"), NSString(utf8String: "because inner"))
        ui.setString(NSString(utf8String: "NSHelpAnchor"), NSString(utf8String: "help"))
        ui.setObject(inner, forKey: NSString(utf8String: "NSUnderlyingErrorKey"))
        ui.setString(NSString(utf8String: "extra"), NSString(utf8String: "val"))
        let outer = NSError(domain: "Outer", code: 3, userInfo: ui)
        let u = outer.underlyingError()!
        print("err=\(String(cString: outer.localizedDescription().utf8String()!)) reason=\(String(cString: outer.localizedFailureReason()!.utf8String()!)) under=\(String(cString: u.errorDomain()!)):\(u.errorCode()) help=\(String(cString: outer.helpAnchor()!.utf8String()!))")
        let ev = outer.userInfoValue(NSString(utf8String: "extra")) as! NSString
        print("err2=\(String(cString: ev.utf8String()!)) keys=\(ui.allKeys().count()) desc=\(String(cString: outer.descriptionString().utf8String()!))")
    }
}
