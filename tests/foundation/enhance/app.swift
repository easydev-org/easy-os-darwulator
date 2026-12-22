import Foundation
import ObjCShim

@main
struct App {
    static func main() {
        // ---- NSAttributedString enumerateAttributes / enumerateAttribute ----
        let ma = NSMutableAttributedString(string: "abcdef")
        let red = NSDictionary()
        red.setObject(NSString(utf8String: "red"), forKey: NSString(utf8String: "color"))
        let blue = NSDictionary()
        blue.setObject(NSString(utf8String: "blue"), forKey: NSString(utf8String: "color"))
        ma.setAttributes(red, range: NSRange(location: 0, length: 2))
        ma.setAttributes(blue, range: NSRange(location: 3, length: 3))
        var runs: [String] = []
        ma.enumerateAttributes(in: NSRange(location: 0, length: 6), options: 0) { attrs, r, _ in
            let c = attrs.objectForKey(NSString(utf8String: "color"))
            let cs = (c as? NSString)?.utf8String().map { String(cString: $0) } ?? "none"
            runs.append("\(r.location):\(r.length):\(cs)")
        }
        print("enum1=\(runs.joined(separator: ","))")
        // clipped range: only second run clipped to 4..6
        var clipped: [String] = []
        ma.enumerateAttributes(in: NSRange(location: 4, length: 2), options: 0) { attrs, r, _ in
            let c = attrs.objectForKey(NSString(utf8String: "color"))
            let cs = (c as? NSString)?.utf8String().map { String(cString: $0) } ?? "none"
            clipped.append("\(r.location):\(r.length):\(cs)")
        }
        print("enum2=\(clipped.joined(separator: ","))")
        // early stop after first run
        var stopCount = 0
        ma.enumerateAttributes(in: NSRange(location: 0, length: 6), options: 0) { _, _, stop in
            stopCount += 1
            stop.pointee = 1
        }
        print("enum3=\(stopCount)")
        var colors: [String] = []
        ma.enumerateAttribute(NSString(utf8String: "color"), in: NSRange(location: 0, length: 6), options: 0) { v, r, _ in
            let cs = (v as? NSString)?.utf8String().map { String(cString: $0) } ?? "none"
            colors.append("\(r.location):\(cs)")
        }
        print("enum4=\(colors.joined(separator: ","))")

        // ---- NSDateFormatter timezone ----
        let df = NSDateFormatter()
        df.setDateFormat("yyyy-MM-dd HH:mm")
        df.setTimeZone("Asia/Tokyo")
        let t0 = df.stringFromDate(NSDate(timeIntervalSince1970: 0))
        print("df1=\(String(cString: t0!.utf8String()!)) tz=\(String(cString: df.timeZoneName().utf8String()!)) off=\(df.timeZoneOffset())")
        df.setTimeZoneName("GMT-05:30")
        let t1 = df.stringFromDate(NSDate(timeIntervalSince1970: 0))
        print("df2=\(String(cString: t1!.utf8String()!)) tz=\(String(cString: df.timeZoneName().utf8String()!)) off=\(df.timeZoneOffset())")

        // ---- NSURL userinfo ----
        let u = NSURL(string: "https://alice:secret@example.com:8443/p/q")!
        print("url1=\(String(cString: u.userString()!.utf8String()!)) \(String(cString: u.passwordString()!.utf8String()!)) \(String(cString: u.hostString()!.utf8String()!)) \(u.portNumber())")
        let u2 = URL(string: "http://bob@example.org/x")!
        print("url2=\(u2.user ?? "nil") \(u2.password ?? "nil") \(u2.host ?? "nil") \(u2.port ?? -1)")
        let u3 = URL(string: "http://example.org/x")!
        print("url3=\(u3.user ?? "nil") \(u3.password ?? "nil")")

        // ---- NSSecureCoding-style archiving ----
        let s = NSString(utf8String: "secure")
        let sec = NSKeyedArchiver.archivedData(withRootObject: s, requiringSecureCoding: 1)
        let objs = NSArray()
        objs.addString(NSString(utf8String: "NSString"))
        let ud = NSKeyedUnarchiver(forReadingWith: sec)
        let dec = ud.decodeObject(of: objs, forKey: NSString(utf8String: "root"))
        print("sec1=\(dec != nil ? String(cString: (dec as! NSString).utf8String()!) : "nil")")
        let numArr = NSArray()
        numArr.addString(NSString(utf8String: "NSNumber"))
        let ud2 = NSKeyedUnarchiver(forReadingWith: sec)
        let wrong = ud2.decodeObject(of: numArr, forKey: NSString(utf8String: "root"))
        print("sec2=\(wrong == nil)")
        let top = NSKeyedUnarchiver.unarchiveObject(ofClasses: objs, from: sec)
        print("sec3=\(top != nil ? String(cString: (top as! NSString).utf8String()!) : "nil")")
        let topWrong = NSKeyedUnarchiver.unarchiveObject(ofClasses: numArr, from: sec)
        print("sec4=\(topWrong == nil)")
        let a2 = NSKeyedArchiver()
        a2.setRequiresSecureCoding(1)
        a2.encodeObject(NSNumber(int64: 9), forKey: NSString(utf8String: "n"), requiringSecureCoding: 1)
        a2.finishEncoding()
        let ud3 = NSKeyedUnarchiver(forReadingWith: a2.archivedData()!)
        ud3.setRequiresSecureCoding(1)
        let nv = ud3.decodeObject(ofClass: NSString(utf8String: "NSNumber"), forKey: NSString(utf8String: "n"))
        print("sec5=\((nv as? NSNumber)?.intValue() ?? -1) \(a2.requiresSecureCodingValue()) \(ud3.requiresSecureCodingValue())")

        // ---- NSFileManager enumerator(at:...errorHandler:) ----
        let fm = NSFileManager.defaultManager()
        let root = "/tmp/dw_enhance_fm"
        _ = fm.removeItem(atPath: root)
        _ = fm.createDirectory(atPath: root, withIntermediateDirectories: 1, attributes: nil, error: nil)
        _ = fm.createDirectory(atPath: root + "/sub", withIntermediateDirectories: 0, attributes: nil, error: nil)
        _ = NSData(bytes: [65], count: 1).writeToFile(root + "/f.txt")
        var cbCount = 0
        var cbCode: Int64 = -1
        var cbPath = ""
        let missing = fm.enumerator(at: URL(fileURLWithPath: root + "/nope"), includingPropertiesForKeys: nil, options: 0) { u, e in
            cbCount += 1
            cbCode = e.errorCode()
            cbPath = (e.userInfoDict()?.stringForKey(NSString(utf8String: "NSFilePath"))).flatMap { $0.utf8String() }.map { String(cString: $0) } ?? ""
            return 0
        }
        print("fmerr=\(missing == nil) \(cbCount) \(cbCode) \(cbPath)")
        var enumNames: [String] = []
        let en = fm.enumerator(at: URL(fileURLWithPath: root), includingPropertiesForKeys: nil, options: 0) { _, _ in 0 }
        if let en {
            while let o = en.nextObject() {
                if let p = (o as? NSString)?.utf8String() { enumNames.append(String(cString: p)) }
            }
        }
        enumNames.sort()
        print("fmenum=\(en != nil) \(enumNames.joined(separator: ",")) cb=\(cbCount)")
        _ = fm.removeItem(atPath: root)
    }
}
