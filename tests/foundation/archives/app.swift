import Foundation
import ObjCShim
@_silgen_name("usleep")
@discardableResult
func usleep(_ usec: UInt32) -> Int32

@main
struct App {
    static func main() {
        // ---- NSKeyedArchiver / NSKeyedUnarchiver ----
        let s = NSString(utf8String: "hello archive")
        let n = NSNumber(int64: 123456)
        let dbl = NSNumber(double: 2.5)
        let data = NSData(bytes: [1, 2, 3, 250], count: 4)
        let arr = NSArray()
        arr.addObject(s)
        arr.addNumber(n)
        arr.addObject(dbl)
        let dict = NSDictionary()
        dict.setObject(s, forKey: NSString(utf8String: "str"))
        dict.setNumber(NSString(utf8String: "num"), n)
        dict.setObject(arr, forKey: NSString(utf8String: "arr"))
        arr.addObject(dict)

        let archived = NSKeyedArchiver.archivedDataWithRootObject(arr)
        print("arch=\(archived.length > 0)")
        let un = NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(archived)!
        let ua = un as! NSArray
        let us = ua.objectAt(0) as! NSString
        let unum = ua.numberAt(1)!.intValue
        let udbl = ua.numberAt(2)!.doubleValue
        let udict = ua.objectAt(3) as! NSDictionary
        let ustr = udict.stringForKey(NSString(utf8String: "str"))!
        print("unarch=\(ua.count()) \(String(cString: us.utf8String!)) \(unum) \(udbl) \(String(cString: ustr.utf8String!)) \(udict.count())")

        // inline data + date + set + ordered set
        let dict2 = NSDictionary()
        dict2.setObject(data, forKey: NSString(utf8String: "data"))
        dict2.setObject(NSDate(timeIntervalSince1970: 1700000000), forKey: NSString(utf8String: "date"))
        let set = NSSet()
        set.add(s)
        set.add(n)
        dict2.setObject(set, forKey: NSString(utf8String: "set"))
        let os = NSMutableOrderedSet()
        os.addObject(NSString(utf8String: "first"))
        os.addObject(NSString(utf8String: "second"))
        dict2.setObject(os, forKey: NSString(utf8String: "os"))
        let a2 = NSKeyedArchiver.archivedDataWithRootObject(dict2)
        let u2 = NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(a2) as! NSDictionary
        let udata = u2.objectForKey(NSString(utf8String: "data")) as! NSData
        let udate = u2.objectForKey(NSString(utf8String: "date")) as! NSDate
        let uset = u2.objectForKey(NSString(utf8String: "set")) as! NSSet
        let uos = u2.objectForKey(NSString(utf8String: "os")) as! NSOrderedSet
        let db = udata.bytes()!
        print("unarch2=\(udata.length) \(db[0]) \(db[3]) \(udate.timeIntervalSince1970) \(uset.count()) \(uos.count()) \(String(cString: (uos.objectAtIndex(1) as! NSString).utf8String!))")

        // manual NSKeyedArchiver (encodeObject:forKey: / finishEncoding)
        let ma = NSKeyedArchiver()
        ma.encodeObject(NSString(utf8String: "manual"), forKey: NSString(utf8String: "k"))
        ma.finishEncoding()
        let md = ma.archivedData()!
        let mu = NSKeyedUnarchiver(forReadingWith: md)
        print("manual=\(String(cString: (mu.decodeObject(forKey: NSString(utf8String: "k")) as! NSString).utf8String!)) exists=\(mu.containsValue(forKey: NSString(utf8String: "k"))) \(mu.containsValue(forKey: NSString(utf8String: "nope")))")

        // ---- NSPropertyListSerialization ----
        let pl = NSDictionary()
        pl.setString(NSString(utf8String: "name"), NSString(utf8String: "darwulator"))
        pl.setNumber(NSString(utf8String: "version"), NSNumber(int64: 7))
        let plarr = NSArray()
        plarr.addNumber(NSNumber(int64: 1))
        plarr.addNumber(NSNumber(int64: 2))
        pl.setObject(plarr, forKey: NSString(utf8String: "list"))
        let pdata = NSPropertyListSerialization.dataWithPropertyList(pl, format: 100, options: 0)!
        let proot = NSPropertyListSerialization.propertyListWithData(pdata, options: 0) as! NSDictionary
        let pname = proot.stringForKey(NSString(utf8String: "name"))!
        let plist = proot.objectForKey(NSString(utf8String: "list")) as! NSArray
        var bad = 0
        if NSPropertyListSerialization.propertyList(with: NSData(bytes: [65, 66], count: 2), options: 0, format: nil, error: nil) == nil { bad = 1 }
        print("plist=\(String(cString: pname.utf8String!)) \(proot.numberForKey(NSString(utf8String: "version"))!.intValue) \(plist.count()) bad=\(bad) roundtrip=true")

        // ---- NSURLSession ----
        let path = "/tmp/dw_arch_net.txt"
        let payload = NSData(bytes: [104, 105, 10], count: 3)
        _ = payload.writeToFile(path)
        let u = NSURL(filePath: path)
        let req = NSURLRequest(url: u)
        req.setHTTPMethod(NSString(utf8String: "GET"))
        let session = NSURLSession.sharedSession()
        var gotLen = -1
        var gotStatus = -1
        var gotBody = ""
        let task = session.dataTask(with: req) { data, resp, err in
            if let data { gotLen = data.length }
            if let r = resp { let h = r as! NSHTTPURLResponse; gotStatus = h.statusCode() }
            if let data = data {
                let b = data.bytes()!
                // strip trailing newline
                var n = data.length
                if n > 0 && b[n - 1] == 10 { n -= 1 }
                gotBody = String(decoding: (0..<n).map { b[$0] }, as: UTF8.self)
            }
        }
        task.resume()
        for _ in 0..<10000 where task.stateValue() != 2 { usleep(1000) }
        print("session=\(gotLen) \(gotStatus) \(gotBody)")

        var errCode: Int64 = 0
        let badTask = session.dataTask(with: NSURL(filePath: "/tmp/dw_arch_missing_file")) { _, _, err in
            if let err { errCode = err.errorCode() }
        }
        badTask.resume()
        for _ in 0..<10000 where badTask.stateValue() != 2 { usleep(1000) }
        print("sessionErr=\(errCode)")

        let murl = NSURL(filePath: u.pathCString()!)
        let mresp = NSHTTPURLResponse(url: murl, statusCode: 404, httpVersion: NSString(utf8String: "HTTP/1.1"), headerFields: nil)
        print("resp=\(mresp.statusCode()) \(murl.lastPathComponentCString().map { String(cString: $0) } ?? "")")

        // ---- NSFileCoordinator ----
        var coordRead = ""
        var coordWrite = ""
        let coord = NSFileCoordinator()
        coord.coordinateReadingItemObjC(u, options: 0, error: nil) { url in
            if let d = NSData(contentsOfFile: url.pathCString()!) {
                let b = d.bytes()!
                coordRead = String(decoding: (0..<d.length-1).map { b[$0] }, as: UTF8.self)
            }
        }
        let outPath = "/tmp/dw_arch_coord.txt"
        coord.coordinateWritingItemObjC(NSURL(filePath: outPath), options: 0, error: nil) { url in
            _ = NSData(bytes: [111, 107, 10], count: 3).writeToFile(url.pathCString()!)
            if let d = NSData(contentsOfFile: url.pathCString()!) {
                let b = d.bytes()!
                coordWrite = String(decoding: (0..<d.length-1).map { b[$0] }, as: UTF8.self)
            }
        }
        print("coord=\(coordRead) \(coordWrite)")
    }
}
