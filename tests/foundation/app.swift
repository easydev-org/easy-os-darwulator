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

        let c = objc_getClass("NSJSONSerialization")
        print("class=\(c.flatMap { class_getName($0) }.map { String(cString: $0) } ?? "nil")")
    }
}
