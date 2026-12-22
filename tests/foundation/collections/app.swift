import Foundation
import ObjCShim

@main
struct App {
    static func main() {
        // ---- NSString utilities ----
        let s = NSString(utf8String: "Hello, Darwulator")
        let up = s.uppercaseString()
        let lo = s.lowercaseString()
        let pre = s.hasPrefix(NSString(utf8String: "Hello"))
        let suf = s.hasSuffix(NSString(utf8String: "lator"))
        let sub = s.substringWithRange(7, 10)
        let comps = s.componentsSeparatedByString(NSString(utf8String: ", "))
        let rep = s.replacingOccurrences(of: NSString(utf8String: "l"), with: NSString(utf8String: "L"))
        let app = NSString(utf8String: "abc").stringByAppendingString(NSString(utf8String: "def"))
        let path = NSString(utf8String: "/tmp").stringByAppendingPathComponent(NSString(utf8String: "x.txt"))
        let r = s.rangeOfString(NSString(utf8String: "Darw"))
        print("str=\(String(cString: up.utf8String()!)) \(String(cString: lo.utf8String()!)) \(pre) \(suf) \(String(cString: sub.utf8String()!)) \(comps.count()) \(String(cString: comps.stringAt(1)!.utf8String()!)) \(String(cString: rep.utf8String()!)) \(String(cString: app.utf8String()!)) \(String(cString: path.utf8String()!)) \(r.location),\(r.length) \(s.rangeOfString(NSString(utf8String: "zzz")).location == NSNotFound) \(s.integerValue()) \(s.characterAtIndex(0))")

        // ---- NSNumber / NSDecimalNumber ----
        let n = NSNumber(double: 2.5)
        let ni = NSNumber(int64: -7)
        print("num=\(String(cString: ni.stringValue().utf8String()!)) \(String(cString: n.stringValue().utf8String()!)) \(n.compare(NSNumber(double: 1.0))) \(n.isEqualToNumber(NSNumber(double: 2.5)))")
        let d1 = NSDecimalNumber.decimalNumberWithString(NSString(utf8String: "10.5"))
        let d2 = NSDecimalNumber.decimalNumberWithString(NSString(utf8String: "2.25"))
        let add = d1.decimalNumberByAdding(d2)
        let subd = d1.decimalNumberBySubtracting(d2)
        let mul = d1.decimalNumberByMultiplying(by: d2)
        let div = d1.decimalNumberByDividing(by: d2)
        let cmp = d1.compare(d2)
        print("dec=\(String(cString: add.decimalString().utf8String()!)) \(String(cString: subd.decimalString().utf8String()!)) \(String(cString: mul.decimalString().utf8String()!)) \(String(cString: div.decimalString().utf8String()!)) \(d1.intValue()) \(d1.doubleValue()) \(cmp) \(String(cString: d1.decimalNumberByRoundingAccordingToBehavior(0).decimalString().utf8String()!))")

        // ---- NSEnumerator ----
        let arr = NSArray()
        arr.addString(NSString(utf8String: "a"))
        arr.addString(NSString(utf8String: "b"))
        arr.addString(NSString(utf8String: "c"))
        var fwd = ""
        var e = arr.objectEnumerator()
        while let o = e.nextObject() { fwd += (o as! NSString).utf8String().map { String(cString: $0) } ?? "" }
        var rev = ""
        let re = arr.reverseObjectEnumerator()
        while let o = re.nextObject() { rev += (o as! NSString).utf8String().map { String(cString: $0) } ?? "" }
        let dict = NSDictionary()
        dict.setNumber(NSString(utf8String: "k1"), NSNumber(int64: 1))
        var dk = 0
        let ke = dict.keyEnumerator()
        while let _ = ke.nextObject() { dk += 1 }
        let set = NSSet.setWithArray(arr)
        var sn = 0
        let se = set.objectEnumerator()
        while let _ = se.nextObject() { sn += 1 }
        print("enum=\(fwd) \(rev) \(dk) \(sn)")

        // ---- NSSortDescriptor / sorting / filtering ----
        let n1 = NSNumber(int64: 3), n2 = NSNumber(int64: 1), n3 = NSNumber(int64: 2)
        let nums = NSArray()
        nums.addNumber(n1); nums.addNumber(n2); nums.addNumber(n3)
        let sorted = nums.sortedArrayUsingDescriptors(NSArray())
        let cmpSorted = nums.sortedArrayUsingComparator { a, b in
            let av = (a as! NSNumber).intValue(), bv = (b as! NSNumber).intValue()
            return av < bv ? -1 : (av > bv ? 1 : 0)
        }
        let rows = NSArray()
        let r1 = NSDictionary(); r1.setObject(NSString(utf8String: "pear"), forKey: NSString(utf8String: "name")); r1.setNumber(NSString(utf8String: "k"), NSNumber(int64: 3)); rows.addObject(r1)
        let r2 = NSDictionary(); r2.setObject(NSString(utf8String: "apple"), forKey: NSString(utf8String: "name")); r2.setNumber(NSString(utf8String: "k"), NSNumber(int64: 1)); rows.addObject(r2)
        let r3 = NSDictionary(); r3.setObject(NSString(utf8String: "banana"), forKey: NSString(utf8String: "name")); r3.setNumber(NSString(utf8String: "k"), NSNumber(int64: 2)); rows.addObject(r3)
        let desc = NSArray()
        desc.addObject(NSSortDescriptor(key: NSString(utf8String: "k"), ascending: true))
        let byK = rows.sortedArrayUsingDescriptors(desc)
        let descKey = NSArray()
        descKey.addObject(NSSortDescriptor(key: NSString(utf8String: "name"), ascending: false))
        let byName = rows.sortedArrayUsingDescriptors(descKey)
        let pred = NSPredicate.predicate("k > 1", [])
        let filtered = rows.filteredArrayUsingPredicate(pred)
        print("sort=\(nums.sortedArrayUsingDescriptors(NSArray()).count()) \(cmpSorted.count()) \(String(cString: ((byK.objectAt(0) as! NSDictionary).stringForKey(NSString(utf8String: "name"))!).utf8String()!)) \(String(cString: ((byName.objectAt(0) as! NSDictionary).stringForKey(NSString(utf8String: "name"))!).utf8String()!)) \(filtered.count())")
    }
}
