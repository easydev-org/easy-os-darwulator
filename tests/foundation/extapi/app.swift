import Foundation
import ObjCShim

@main
struct App {
    static func main() {
        // ---- NSString encoding / trimming / casing / prefix / compare ----
        let s = NSString(utf8String: "  Hello World  ")
        let ws = NSCharacterSet.whitespaceCharacterSet()
        let tr = s.stringByTrimmingCharactersInSet(ws)
        print("str1=\(String(cString: tr.utf8String()!))|")
        let cap = NSString(utf8String: "hello world foo").capitalizedString()
        print("str2=\(String(cString: cap.utf8String()!))")
        let cp = NSString(utf8String: "prefix_common_x").commonPrefix(with: NSString(utf8String: "prefix_common_y"))
        print("str3=\(String(cString: cp.utf8String()!))")
        print("str4=\(NSString(utf8String: "ABC").caseInsensitiveCompare(NSString(utf8String: "abc")) == 0) \(NSString(utf8String: "a").caseInsensitiveCompare(NSString(utf8String: "B")) < 0)")
        let repl = NSString(utf8String: "a-b-c").stringByReplacingOccurrencesOfString(NSString(utf8String: "-"), withString: NSString(utf8String: ":"))
        print("str5=\(String(cString: repl.utf8String()!)) sub=\(String(cString: NSString(utf8String: "abcdef").substringFromIndex(2).utf8String()!)) \(String(cString: NSString(utf8String: "abcdef").substringToIndex(3).utf8String()!))")
        let enc = NSString(utf8String: "hi").dataUsingEncoding(4)!
        let dec = NSString(data: enc, encoding: 4)!
        print("str6=\(enc.length()) \(String(cString: dec.utf8String()!)) bool=\(NSString(utf8String: "yes").boolValue()) \(NSString(utf8String: "0").boolValue()) \(NSString(utf8String: "12.5").floatValue())")

        // ---- Base64 ----
        let bdata = NSData(bytes: [72, 101, 108, 108, 111], count: 5) // "Hello"
        let b64 = bdata.base64EncodedStringWithOptions(0)
        print("b64=\(String(cString: b64.utf8String()!))")
        let back = NSData(base64EncodedString: b64, options: 0)!
        let bb = back.bytes()!
        print("b64d=\(back.length()) \(bb[0]) \(bb[4]) eq=\(bdata.isEqualToData(back))")
        let bin = NSData(bytes: [251, 255, 0], count: 3)
        let bb64 = bin.base64EncodedStringWithOptions(0)
        print("b64b=\(String(cString: bb64.utf8String()!)) ign=\(NSData(base64EncodedString: NSString(utf8String: "SGVsbG8=!"), options: 1) != nil) bad=\(NSData(base64EncodedString: NSString(utf8String: "!!!"), options: 0) == nil)")
        let sub = bdata.subdataWithRange(NSRange(location: 1, length: 3))
        print("b64s=\(sub.length()) \(sub.bytes()![0])")
        let sdata = Data([65, 66, 67])
        print("d64=\(sdata.base64EncodedString()) dsub=\(sdata.subdata(in: 1..<3).bytes)")

        // ---- NSMutableData ----
        let md = NSMutableData()
        md.appendBytes([1, 2], length: 2)
        md.appendData(NSData(bytes: [3, 4], count: 2))
        md.setLength(6)
        let mb = md.bytes()!
        print("mdata=\(md.length()) \(mb[0]) \(mb[3]) \(mb[5])")

        // ---- NSArray / NSMutableArray editing ----
        let a = NSArray()
        a.addString(NSString(utf8String: "x"))
        a.addString(NSString(utf8String: "y"))
        a.addString(NSString(utf8String: "z"))
        print("arr1=\(String(cString: a.componentsJoinedByString(NSString(utf8String: "-")).utf8String()!))")
        let sa = a.subarrayWithRange(NSRange(location: 1, length: 2))
        print("arr2=\(sa.count()) \(String(cString: sa.componentsJoinedByString(NSString(utf8String: ",")).utf8String()!))")
        let add = a.arrayByAddingObject(NSString(utf8String: "w"))
        let add2 = add.arrayByAddingObjectsFromArray(a)
        print("arr3=\(String(cString: add2.componentsJoinedByString(NSString(utf8String: "")).utf8String()!))")
        let ma = NSMutableArray()
        ma.addString(NSString(utf8String: "b"))
        ma.addString(NSString(utf8String: "a"))
        ma.insertObject(NSString(utf8String: "c"), atIndex: 0)
        ma.addObjectsFromArray(a)
        ma.removeLastObject()
        ma.removeObjectAtIndex(1)
        let mstr = ma.componentsJoinedByString(NSString(utf8String: ","))
        ma.sortUsingComparator { x, y in
            let xs = (x as! NSString).utf8String().map { String(cString: $0) } ?? ""
            let ys = (y as! NSString).utf8String().map { String(cString: $0) } ?? ""
            return xs < ys ? -1 : (xs > ys ? 1 : 0)
        }
        print("marr=\(String(cString: mstr.utf8String()!)) sorted=\(String(cString: ma.componentsJoinedByString(NSString(utf8String: "")).utf8String()!))")
        var idxs: [Int] = []
        a.enumerateObjectsUsingBlock { _, i, _ in idxs.append(i) }
        let same = NSString(utf8String: "y")
        print("arr4=\(idxs) \(a.indexOfObjectIdenticalTo(same) == NSNotFound) \(a.isEqualToArray(add.arrayByAddingObject(NSString(utf8String: "w")).subarrayWithRange(NSRange(location: 0, length: 3))) == 0)")

        // ---- NSDictionary extras ----
        let d = NSMutableDictionary()
        d.setObject(NSString(utf8String: "1"), forKey: NSString(utf8String: "one"))
        d.setObject(NSString(utf8String: "2"), forKey: NSString(utf8String: "two"))
        let d2 = NSMutableDictionary()
        d2.addEntriesFromDictionary(d)
        d.removeObjectForKey(NSString(utf8String: "one"))
        print("dict=\(d2.count()) \(d2.objectForKey(NSString(utf8String: "one")) != nil) \(d.count()) \(d2.allValues().count())")
        let d3 = NSMutableDictionary()
        d3.setObject(NSString(utf8String: "x"), forKey: NSString(utf8String: "k"))
        print("dict2=\(d2.isEqualToDictionary(d2)) \(d2.isEqualToDictionary(d3)) \(d2.objectsForKeys(add, notFoundMarker: NSString(utf8String: "?")) != nil)")

        // ---- NSUserDefaults extras ----
        let ud = NSUserDefaults()
        let reg = NSDictionary()
        reg.setString(NSString(utf8String: "dflt"), NSString(utf8String: "v"))
        reg.setNumber(NSString(utf8String: "flag"), NSNumber(int64: 1))
        ud.registerDefaults(reg)
        ud.setBool(1, forKey: NSString(utf8String: "enabled"))
        ud.setDouble(2.5, forKey: NSString(utf8String: "ratio"))
        ud.setObject(NSNumber(int64: 9), forKey: NSString(utf8String: "n"))
        print("ud=\(String(cString: ud.stringForKey(NSString(utf8String: "dflt"))!.utf8String()!)) \(ud.boolForKey(NSString(utf8String: "flag"))) \(ud.boolForKey(NSString(utf8String: "enabled"))) \(ud.doubleForKey(NSString(utf8String: "ratio"))) \(ud.integerForKey(NSString(utf8String: "n"))) \(ud.boolForKey(NSString(utf8String: "missing")))")
        ud.setObject(nil, forKey: NSString(utf8String: "n"))
        print("ud2=\(ud.objectForKey(NSString(utf8String: "n")) == nil) \(ud.dictionaryRepresentation().count())")

        // ---- NSBundle extras ----
        let b = NSBundle.mainBundle()
        print("bundle=\(String(cString: b.bundleIdentifier()!.utf8String()!)) \(String(cString: b.infoDictionary()!.stringForKey(NSString(utf8String: "CFBundleName"))!.utf8String()!)) \(String(cString: b.objectForInfoDictionaryKey(NSString(utf8String: "CFBundleShortVersionString"))!.className().utf8String()!)) res=\(b.URLForResource(NSString(utf8String: "nope"), withExtension: NSString(utf8String: "txt")) == nil)")

        // ---- NSFileManager URL helpers ----
        let fm = NSFileManager.defaultManager()
        print("fmurl=\(String(cString: fm.temporaryDirectory().path()!)) \(fm.URLsForDirectory(0, inDomains: 0).count()) \(fm.url(for: 0, in: 0, appropriateFor: nil, create: false)!.path)")
        let dirURL = NSURL(filePath: "/tmp")
        let items = fm.contentsOfDirectoryAtURL(dirURL, includingPropertiesForKeys: nil, options: 0, error: nil)
        print("fmurl2=\(items != nil) mismatch=\(fm.contentsOfDirectoryAtURL(NSURL(filePath: "/tmp/definitely_missing_dir_x"), includingPropertiesForKeys: nil, options: 0, error: nil) == nil)")

        // ---- URLComponents.queryItems ----
        var qc = URLComponents(string: "https://example.com/search?q=swift&lang=en&empty")!
        let qi = qc.queryItems!
        print("qi=\(qi.count) \(qi[0].name)=\(qi[0].value ?? "nil") \(qi[2].name)=\(qi[2].value ?? "nil")")
        qc.queryItems = [URLQueryItem(name: "a", value: "1"), URLQueryItem(name: "b", value: nil)]
        print("qi2=\(qc.query ?? "nil") \(qc.url?.absoluteString ?? "nil")")

        // ---- NSFileHandle writing ----
        let fhPath = "/tmp/dw_fh_write.txt"
        _ = NSData(bytes: [97, 98, 99], count: 3).writeToFile(fhPath)
        let fw = NSFileHandle.fileHandleForWriting(atPath: fhPath)!
        fw.seekToFileOffset(1)
        fw.writeData(NSData(bytes: [88, 89], count: 2))
        let full = NSData(contentsOfFile: fhPath)!
        let fb = full.bytes()!
        print("fh=\(full.length()) \(fb[0]) \(fb[1]) \(fb[2])")
        let fr = NSFileHandle(contentsOfFile: fhPath)
        fr.seekToFileOffset(2)
        print("fh2=\(fr.readDataUpToLength(1)!.bytes()![0]) \(fr.seekToEndOfFile())")

        // ---- Locks ----
        let lock = NSLock()
        "mylock".withCString { lock.setName($0) }
        lock.lock(); lock.unlock()
        let rlock = NSRecursiveLock()
        rlock.lock(); rlock.lock(); rlock.unlock(); rlock.unlock()
        let cond = NSCondition()
        cond.lock(); cond.signal(); cond.broadcast(); cond.unlock()
        print("lock=\(lock.tryLock() == 1) \(String(cString: lock.name()!.utf8String()!)) \(rlock.tryLock() == 1) \(cond.wait() == 1)")

        // ---- NSScanner ----
        let sc = NSScanner(string: NSString(utf8String: " 42 3.5 rest word"))
        var iv: Int64 = 0
        var dv: Double = 0
        let ok1 = sc.scanInteger(&iv)
        let ok2 = sc.scanDouble(&dv)
        let rest = sc.scanUpToString(NSString(utf8String: " word"), into: nil)
        print("scan=\(ok1) \(iv) \(ok2) \(dv) \(rest) \(sc.isAtEnd()) \(sc.scanLocation())")
        let sc2 = NSScanner(string: NSString(utf8String: "abc123"))
        let cs = NSCharacterSet.letterCharacterSet()
        let ok3 = sc2.scanCharactersFromSet(cs, into: nil)
        let sc3 = NSScanner(string: NSString(utf8String: "XYZ"))
        print("scan2=\(ok3) \(sc2.scanLocation()) \(sc3.scanString(NSString(utf8String: "xyz"), into: nil) == 0) \(sc3.scanString(NSString(utf8String: "X"), into: nil) == 1)")

        // ---- NSProcessInfo / NSDate / paths / String ----
        let pi = NSProcessInfo.processInfo()
        print("pi=\(pi.processorCount()) \(String(cString: pi.hostName().utf8String()!)) \(pi.environment().objectForKey(NSString(utf8String: "TZ")) != nil) \(String(cString: pi.globallyUniqueString().utf8String()!).count == 36)")
        let d0 = NSDate(timeIntervalSince1970: 100)
        let d1 = NSDate.dateWithTimeIntervalSince1970(103)
        print("date=\(d1.timeIntervalSinceDate(d0)) \(d0.earlierDate(d1).timeIntervalSince1970()) \(d1.laterDate(d0).timeIntervalSince1970()) \(d0.isEqualToDate(NSDate(timeIntervalSince1970: 100))) \(d0.dateByAddingTimeInterval(2).timeIntervalSince1970()) \(NSDate.distantPastDate().timeIntervalSince1970() < 0)")
        print("path=\(NSHomeDirectory()) \(NSTemporaryDirectory()) \(NSUserName())")
        let st = "  Hello,World  "
        print("swiftstr=\(st.trimmingCharacters(in: ws).capitalized) \("a.b.c".components(separatedBy: ".").count) \("hello".replacingOccurrences(of: "l", with: "L")) \("hello".range(of: "ell") != nil) \("abc".commonPrefix(with: "abd")) \("hello".data(using: 4)!.count)")
    }
}
