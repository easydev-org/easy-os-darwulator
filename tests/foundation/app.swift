import Foundation
import ObjCShim

@objc(AppThing)
public class AppThing: NSObject {
    @objc public func answer() -> Int32 { return 42 }
    public override init() { super.init() }
}

func iv(_ sel: String, _ obj: AnyObject) -> Int {
    return sel.withCString { s in
        Int(bitPattern: dw_objc_msg0(Unmanaged.passUnretained(obj).toOpaque(), s))
    }
}

var noteCbCount = 0
@_silgen_name("CFAbsoluteTimeGetCurrent")
func CFAbsoluteTimeGetCurrent() -> Double
@_silgen_name("strdup")
func dw_strdup(_ s: UnsafePointer<CChar>?) -> UnsafeMutablePointer<CChar>?

let noteCb: @convention(c) (UnsafeRawPointer?, UnsafeMutableRawPointer?, UnsafeRawPointer?, UnsafeRawPointer?, UnsafeRawPointer?) -> Void = { _, _, _, _, _ in
    noteCbCount += 1
}
func noteCbHook() {}

@objc(TimerTarget)
public class TimerTarget: NSObject {
    var count: Int32 = 0
    @objc public func tick() -> Int32 { count += 1; return count }
    public override init() { super.init() }
}

@main
struct App {
    static func main() {
        let t = AppThing()
        print("app=\(t.answer())")
        let s = NSString(utf8String: "via Foundation module")
        print("s=\(String(cString: s.utf8String()!)) len=\(iv("length", s))")
        let n = NSNumber(int64: -42)
        let d = NSNumber(double: 2.5)
        print("num=\(iv("intValue", n)) dbl=\(d.doubleValue()) isf=\(n.isFloat())")
        let a = NSArray()
        a.addString(s)
        a.addNumber(n)
        let a0 = a.stringAt(0)!
        let a1 = a.numberAt(1)!
        print("arr=\(iv("count", a)) s0=\(String(cString: a0.utf8String()!)) n1=\(a1.intValue())")
        let dict = NSDictionary()
        dict.setNumber(NSString(utf8String: "answer"), NSNumber(int64: 42))
        dict.setString(NSString(utf8String: "name"), s)
        let dn = dict.numberForKey(NSString(utf8String: "answer"))!
        let ds = dict.stringForKey(NSString(utf8String: "name"))!
        print("dict=\(dict.count()) answer=\(dn.intValue()) name=\(String(cString: ds.utf8String()!)) missing=\(dict.stringForKey(NSString(utf8String: "nope")) == nil)")
        var bytes: [UInt8] = [1, 2, 3, 250]
        let data = NSData(bytes: &bytes, count: bytes.count)
        let p = data.bytes()!
        print("data=\(data.length()) ok=\(data.length() == 4 && p[0] == 1 && p[3] == 250)")
        let url = NSURL(filePath: "/usr/local/bin/tool.swift")
        let u2 = url.appendingPathComponent("data.bin")
        print("url=\(String(cString: url.path()!)) last=\(String(cString: url.lastPathComponent()!)) ext=\(String(cString: url.pathExtension()!)) app=\(String(cString: u2.absoluteString()!))")

        let dir = "/tmp/dw_foundation_test"
        let fm = NSFileManager.defaultManager()
        _ = fm.removeItem(atPath: dir)
        let mk = fm.createDirectory(atPath: dir, withIntermediateDirectories: 1)
        let path = dir + "/hello.txt"
        let nsPath = NSString(utf8String: path)
        let okW = NSString(utf8String: "file io works").writeToFile(nsPath.utf8String())
        let back = NSString(contentsOfFile: nsPath.utf8String())
        let dataBack = NSData(contentsOfFile: nsPath.utf8String())
        let nsD2 = "second".withCString { sp in NSString(utf8String: sp).writeToFile(nsPath.utf8String()) }
        let after = NSData(contentsOfFile: nsPath.utf8String())!
        let raw = after.bytes()!
        let afterStr = String(decoding: (0..<after.length()).map { raw[$0] }, as: UTF8.self)
        let list = fm.contentsOfDirectory(atPath: dir)!
        let listStr = list.stringAt(0)!.utf8String()!
        print("fs=\(mk) \(okW) \(String(cString: back!.utf8String()!)) \(dataBack!.length()) \(nsD2) \(afterStr) \(String(cString: listStr)) dir=\(fm.isDirectory(atPath: dir)) exists=\(fm.fileExists(atPath: path))")

        let date = NSDate()
        let d2 = NSDate(timeIntervalSince1970: 42)
        print("time=\(date.timeIntervalSince1970() > 0) cmp=\(date.compare(d2)) t42=\(d2.timeIntervalSince1970())")
        let pi = NSProcessInfo.processInfo()
        print("proc=\(pi.argumentCount() >= 1) args=\(pi.arguments().count() >= 1) name=\(String(cString: pi.processName().utf8String()!).hasSuffix("darwulator-rt"))")
        let rm = fm.removeItem(atPath: dir)
        print("removed=\(rm) gone=\(fm.fileExists(atPath: path) == 0)")

        // JSON (Rust CF JSON codec) through the Foundation C helpers.
        let jsonIn = "{\"name\":\"darw\",\"n\":7,\"ok\":true,\"arr\":[1,2.5,\"x\"],\"nested\":{\"k\":null}}"
        let jd = NSData(bytes: Array(jsonIn.utf8), count: jsonIn.utf8.count)
        let jo = dw_foundation_json_parse(jd.bytes(), jd.length())
        if let jo {
            let nameV = dw_foundation_json_dict_str(jo, "name")
            let nV = dw_foundation_json_dict_int(jo, "n")
            let arrV = dw_foundation_json_dict_get(jo, "arr")
            let arrCount = dw_foundation_json_arr_count(arrV)
            let a1 = dw_foundation_json_arr_num(arrV, 1)
            let nested = dw_foundation_json_dict_get(jo, "nested")
            print("json=\(String(cString: nameV!)) \(nV) \(arrCount) \(a1) nested=\(dw_foundation_json_dict_count(nested))")
            let jo2 = dw_foundation_json_set_int(jo, "extra", 99)
            var outLen = 0
            let outP = dw_foundation_json_serialize(jo2, &outLen)
            let outStr = String(decoding: (0..<outLen).map { outP!.assumingMemoryBound(to: UInt8.self)[$0] }, as: UTF8.self)
            print("jsonOut=\(outStr.contains("\"extra\":99")) \(outStr.contains("\"arr\":[1,2.5,\"x\"]"))")
            dw_foundation_json_free(outP)
            dw_foundation_json_free(jo2)
        }
        let bad = NSData(bytes: Array("not json".utf8), count: 8)
        print("badJson=\(dw_foundation_json_parse(bad.bytes(), bad.length()) == nil)")


        // ---- NSNull / NSError / NSDateFormatter / NSFileHandle / NSUserDefaults ----
        let nl = NSNull.null()
        print("null=\(iv("class", nl) != 0)")
        let err = NSError(domain: "com.example", code: 7, userInfo: nil)
        print("err=\(err.errorCode()) \(String(cString: err.errorDomain()!))")
        let df = NSDateFormatter()
        df.setDateFormat("yyyy-MM-dd HH:mm:ss")
        let fs2 = df.stringFromDate(NSDate(timeIntervalSince1970: 0))
        print("fmt=\(String(cString: fs2!.utf8String()!))")

        let fhPath = "/tmp/dw_foundation_fh.txt"
        _ = NSString(utf8String: "abcdefghij").writeToFile(UnsafePointer(dw_strdup(fhPath)!))
        let fh = NSFileHandle(contentsOfFile: fhPath)
        let c1 = fh.readDataOfLength(4)!
        let c2 = fh.readDataToEndOfFile()!
        let s1 = String(decoding: (0..<c1.length()).map { c1.bytes()![$0] }, as: UTF8.self)
        let s2 = String(decoding: (0..<c2.length()).map { c2.bytes()![$0] }, as: UTF8.self)
        print("fh=\(s1)-\(s2) off=\(fh.offsetInFile())")

        let ud = NSUserDefaults.standardUserDefaults()
        ud.setString(NSString(utf8String: "user"), NSString(utf8String: "alice"))
        ud.setInteger(NSString(utf8String: "count"), 42)
        let udPath = "/tmp/dw_foundation_defaults.plist"
        let saved = ud.synchronizeToPath(UnsafePointer(dw_strdup(udPath)!))
        let ud2 = NSUserDefaults()
        let loaded = ud2.loadFromPath(UnsafePointer(dw_strdup(udPath)!))
        print("ud=\(saved) \(loaded) \(String(cString: ud2.string(NSString(utf8String: "user"))!.utf8String()!)) \(ud2.integer(NSString(utf8String: "count")))")

        // ---- NSNotificationCenter ----
        let nc = NSNotificationCenter.defaultCenter()
        let noteName = NSString(utf8String: "com.darw.ping")
        var observed = 0
        noteCbHook()
        nc.addObserverRaw(nil, unsafeBitCast(noteCb, to: UnsafeRawPointer.self), noteName)
        nc.postNotificationName(noteName)
        observed = noteCbCount
        print("note=\(observed)")

        // ---- NSRunLoop / NSTimer (CFRunLoop timer) ----
        let rl = NSRunLoop.current()
        let t0 = CFAbsoluteTimeGetCurrent()
        let tt = TimerTarget()
        let timer = NSTimer(interval: 0.02, target: tt, selector: "tick")
        timer.schedule()
        _ = rl.run(until: 0.12)
        let dt = CFAbsoluteTimeGetCurrent() - t0
        print("loop=\(dt >= 0.015) timer=\(timer.fired()) tick=\(tt.count > 0)")

        // ---- NSMutable* / NSSet / NSEnumerator / NSUUID / NSIndexPath / NSBundle ----
        let ma = NSMutableArray()
        ma.addString(NSString(utf8String: "one"))
        ma.addString(NSString(utf8String: "two"))
        ma.removeAll()
        ma.addNumber(NSNumber(int64: 5))
        print("marr=\(ma.count()) \(ma.numberAt(0)!.intValue())")

        let md = NSMutableDictionary()
        md.setString(NSString(utf8String: "k"), NSString(utf8String: "v"))
        md.removeObjectForKey(NSString(utf8String: "k"))
        print("mdict=\(md.count())")

        let mdata = NSMutableData()
        mdata.appendBytes([1, 2, 3], length: 3)
        mdata.appendBytes([4, 5], length: 2)
        let mb = mdata.bytes()!
        print("mdata=\(mdata.length()) \(mb[0]) \(mb[4])")

        let set = NSSet.setWithArray(a)
        set.add(s)
        set.add(NSString(utf8String: "via Foundation module"))
        print("set=\(set.count()) has=\(set.contains(n))")

        let en = NSEnumerator()
        print("enum=\(en.nextObject() == nil)")

        let uuid = NSUUID()
        let us = String(cString: uuid.uuidString().utf8String()!)
        print("uuid=\(us.count) \(us.contains("-"))")

        let ip = NSIndexPath.indexPathWithIndexes(3, 7).appendingIndex(9)
        print("ip=\(ip.length()) \(ip.indexAt(0)) \(ip.indexAt(2))")

        let bundle = NSBundle.mainBundle()
        let res = bundle.pathForResource(NSString(utf8String: "Info.plist"))
        print("bundle=\(String(cString: bundle.bundlePath()!)) \(res != nil)")

        // ---- Swift value types (Date/UUID/Data/URL) + NSThread/NSException/NSCharacterSet/NSNumberFormatter ----
        let vd1 = Date(timeIntervalSince1970: 1000)
        let vd2 = vd1.addingTimeInterval(2.5)
        print("date=\(vd2.timeIntervalSince1970) \(vd2.timeIntervalSince(vd1)) \(vd1 < vd2) \(vd2.nsDate.timeIntervalSince1970() == 1002.5)")
        let uu = UUID()
        print("uuidv=\(withUnsafeBytes(of: uu.uuid) { $0.count }) \(uu.uuidString.count == 36)")
        var dv = Data([1, 2, 3])
        dv.append(Data([4, 5]))
        print("datav=\(dv.count) \(dv.bytes) \(dv == Data([1, 2, 3, 4, 5]))")
        let uv = URL(fileURLWithPath: "/tmp/some/dir/file.txt")
        print("urlv=\(uv.path) \(uv.lastPathComponent) \(uv.pathExtension) \(uv.appendingPathComponent("x").absoluteString) isFile=\(uv.isFileURL)")
        print("thread=\(NSThread.isMainThread())")
        let ex = NSException(name: nil, reason: nil)
        print("except=\(String(cString: ex.name()!))")
        let cs = NSCharacterSet.decimalDigitCharacterSet()
        print("charset=\(cs.contains(56)) \(cs.contains(97))")
        let nf = NSNumberFormatter()
        print("nf=\(String(cString: nf.stringFromNumber(NSNumber(int64: 1234)).utf8String()!)) \(nf.numberFromString(NSString(utf8String: "77"))!.intValue())")
        let c = objc_getClass("NSJSONSerialization")
        print("class=\(c.flatMap { class_getName($0) }.map { String(cString: $0) } ?? "nil")")
    }
}
