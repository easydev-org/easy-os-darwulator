import Foundation
import ObjCShim

@main
struct App {
    static func main() {
        // ---- NSTextAttachment / NSAttributedString keys ----
        let data = NSData(bytes: [1, 2, 3, 4], count: 4)
        let att = NSTextAttachment(data: data, ofType: NSString(utf8String: "public.png"))
        att.setBounds(0, 0)
        let attStr = NSAttributedString.attributedString(with: att)
        print("att1=\(String(cString: attStr.string().utf8String()!)) \(attStr.length()) \(attStr.containsAttachments()) \(attStr.attachmentAt(0) === att) \(att.contentsData()!.length()) \(String(cString: att.fileType()!.utf8String()!))")
        let ma = NSMutableAttributedString(string: "abc\u{FFFC}xyz")
        let attrs = NSDictionary()
        attrs.setObject(att, forKey: NSString(utf8String: NSAttributedStringKey.attachment))
        ma.setAttributes(attrs, range: NSRange(location: 3, length: 1))
        attrs.setObject(NSString(utf8String: "Helvetica"), forKey: NSString(utf8String: NSAttributedStringKey.font))
        print("att2=\(ma.containsAttachments()) \(ma.attachmentAt(3) === att) \(ma.attachmentAt(0) == nil) \(ma.attribute(NSString(utf8String: NSAttributedStringKey.attachment), atIndex: 3) !== nil)")
        print("att3=\(String(cString: NSAttributedStringKey.font)) \(String(cString: NSAttributedStringKey.foregroundColor)) \(String(cString: NSAttributedStringKey.link))")

        // ---- KeyedArchiver $classes inheritance chains ----
        let s = NSString(utf8String: "hi")
        let a = NSKeyedArchiver.archivedDataWithRootObject(s)
        let root = NSPropertyListSerialization.propertyList(with: a, options: 0, format: nil, error: nil) as! NSDictionary
        let objs = root.objectForKey(NSString(utf8String: "$objects")) as! NSArray
        var chains: [String] = []
        for i in 0..<objs.count() {
            let o = objs.objectAt(i)
            if let oo = o, oo.className().utf8String().map({ String(cString: $0) }) == "NSDictionary", let d = oo as? NSDictionary, let cn = d.stringForKey(NSString(utf8String: "$classname")) {
                let classes = d.objectForKey(NSString(utf8String: "$classes")) as! NSArray
                var c: [String] = []
                for j in 0..<classes.count() { c.append(String(cString: classes.stringAt(j)!.utf8String()!)) }
                chains.append(String(cString: cn.utf8String()!) + "=" + c.joined(separator: ">"))
            }
        }
        print("archcls=\(chains.joined(separator: ","))")
        // number chain includes NSNumber>NSValue>NSObject
        let an = NSKeyedArchiver.archivedDataWithRootObject(NSNumber(int64: 5))
        let rn = NSPropertyListSerialization.propertyList(with: an, options: 0, format: nil, error: nil) as! NSDictionary
        let on = rn.objectForKey(NSString(utf8String: "$objects")) as! NSArray
        var nchain: [String] = []
        for i in 0..<on.count() {
            if let oo = on.objectAt(i), oo.className().utf8String().map({ String(cString: $0) }) == "NSDictionary", let d = oo as? NSDictionary, let cn = d.stringForKey(NSString(utf8String: "$classname")) {
                let classes = d.objectForKey(NSString(utf8String: "$classes")) as! NSArray
                var c: [String] = []
                for j in 0..<classes.count() { c.append(String(cString: classes.stringAt(j)!.utf8String()!)) }
                nchain.append(String(cString: cn.utf8String()!) + "=" + c.joined(separator: ">"))
            }
        }
        print("archcls2=\(nchain.joined(separator: ","))")

        // ---- CF wrapper identity reuse (same CF pointer -> same wrapper) ----
        let dd = NSDictionary()
        let shared = NSArray()
        shared.addString(NSString(utf8String: "z"))
        dd.setObject(shared, forKey: NSString(utf8String: "a"))
        dd.setObject(shared, forKey: NSString(utf8String: "b"))
        let x = dd.objectForKey(NSString(utf8String: "a")) as! NSArray
        let y = dd.objectForKey(NSString(utf8String: "b")) as! NSArray
        print("ident1=\(x === y) \(x.count()) \(String(cString: x.stringAt(0)!.utf8String()!))")
        // array copy identity via CFArray wrapped twice from the same CF pointer
        let pl = NSDictionary()
        let arr2 = NSArray()
        arr2.addString(NSString(utf8String: "q"))
        pl.setObject(arr2, forKey: NSString(utf8String: "arr"))
        let bin = NSPropertyListSerialization.dataWithPropertyList(pl, format: 200, options: 0)!
        let r1 = NSPropertyListSerialization.propertyList(with: bin, options: 0, format: nil, error: nil) as! NSDictionary
        let a1 = r1.objectForKey(NSString(utf8String: "arr")) as! NSArray
        let a1b = r1.objectForKey(NSString(utf8String: "arr")) as! NSArray
        print("ident2=\(a1 === a1b) \(a1.count()) \(String(cString: a1.stringAt(0)!.utf8String()!))")
        // archived object identity across two references in one archive
        let one = NSString(utf8String: "same")
        let pair = NSArray()
        pair.addObject(one)
        pair.addObject(one)
        let arch = NSKeyedArchiver.archivedDataWithRootObject(pair)
        let un = NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(arch) as! NSArray
        let u0 = un.objectAt(0) as! NSString
        let u1 = un.objectAt(1) as! NSString
        print("ident3=\(u0 === u1) \(String(cString: u0.utf8String()!)) \(String(cString: u1.utf8String()!))")

        // ---- NSFileManager enumeration options + attributes edge cases ----
        let fm = NSFileManager.defaultManager()
        let fmroot = "/tmp/dw_attr2_fm"
        _ = fm.removeItem(atPath: fmroot)
        _ = fm.createDirectory(atPath: fmroot, withIntermediateDirectories: 1, attributes: nil, error: nil)
        _ = fm.createDirectory(atPath: fmroot + "/sub", withIntermediateDirectories: 0, attributes: nil, error: nil)
        _ = fm.createDirectory(atPath: fmroot + "/.hidden", withIntermediateDirectories: 0, attributes: nil, error: nil)
        _ = NSData(bytes: [65], count: 1).writeToFile(fmroot + "/a.txt")
        _ = NSData(bytes: [66], count: 1).writeToFile(fmroot + "/sub/b.txt")
        _ = NSData(bytes: [67], count: 1).writeToFile(fmroot + "/.hidden/h.txt")
        var names: [String] = []
        let sp = fm.subpaths(atPath: fmroot, options: 0)!
        for i in 0..<sp.count() { names.append(String(cString: sp.stringAt(i)!.utf8String()!)) }
        names.sort()
        var names1: [String] = []
        let sp1 = fm.subpaths(atPath: fmroot, options: 1)!
        for i in 0..<sp1.count() { names1.append(String(cString: sp1.stringAt(i)!.utf8String()!)) }
        names1.sort()
        var names4: [String] = []
        let sp4 = fm.subpaths(atPath: fmroot, options: 4)!
        for i in 0..<sp4.count() { names4.append(String(cString: sp4.stringAt(i)!.utf8String()!)) }
        names4.sort()
        print("fmenum=\(names.count) \(names.joined(separator: ",")) | \(names1.count) \(names1.joined(separator: ",")) | \(names4.count) \(names4.joined(separator: ","))")
        var err: UnsafeRawPointer? = nil
        let miss = fm.enumerator(atPath: fmroot + "/nope", options: 0)
        let sub = fm.subpaths(atPath: fmroot + "/a.txt", options: 0)
        var err2: UnsafeRawPointer? = nil
        _ = fm.subpaths(atPath: fmroot + "/a.txt", options: 0)
        // directory attributes
        let da = fm.attributesOfItem(atPath: fmroot + "/sub", error: &err)!
        let dtype = String(cString: da.stringForKey(NSString(utf8String: "NSFileType"))!.utf8String()!)
        let dsize = da.numberForKey(NSString(utf8String: "NSFileSize"))!.intValue()
        print("fmattr=\(miss == nil) \(sub != nil) \(dtype) \(dsize >= 0) \(err == nil)")
        _ = fm.removeItem(atPath: fmroot, error: nil)
    }
}
