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

        let c = objc_getClass("NSString")
        print("class=\(c.flatMap { class_getName($0) }.map { String(cString: $0) } ?? "nil")")
    }
}
