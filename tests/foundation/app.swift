import Foundation
import DarwulatorFoundation
import ObjCShim

func iv(_ sel: String, _ obj: AnyObject) -> Int {
    return sel.withCString { s in
        Int(bitPattern: dw_objc_msg0(Unmanaged.passUnretained(obj).toOpaque(), s))
    }
}

@main
struct App {
    static func main() {
        var b = [CChar](repeating: 0, count: 16)
        let s = DNString(utf8String: "foundation kit")
        print("s=\(String(cString: s.utf8String()!)) len=\(iv("length", s))")

        let n = DNNumber(int64: -42)
        let d = DNNumber(double: 2.5)
        print("num=\(iv("intValue", n)) dbl=\(d.doubleValue()) isf=\(n.isFloat())")

        let a = DNArray()
        a.addString(s)
        a.addNumber(n)
        let a0 = a.stringAt(0)!
        let a1 = a.numberAt(1)!
        print("arr=\(iv("count", a)) s0=\(String(cString: a0.utf8String()!)) n1=\(a1.intValue())")

        let dict = DNDictionary()
        dict.setNumber(DNString(utf8String: "answer"), DNNumber(int64: 42))
        dict.setString(DNString(utf8String: "name"), s)
        let dn = dict.numberForKey(DNString(utf8String: "answer"))!
        let ds = dict.stringForKey(DNString(utf8String: "name"))!
        print("dict=\(dict.count()) answer=\(dn.intValue()) name=\(String(cString: ds.utf8String()!)) missing=\(dict.stringForKey(DNString(utf8String: "nope")) == nil)")

        var bytes: [UInt8] = [1, 2, 3, 250]
        let data = DNData(bytes: &bytes, count: bytes.count)
        let p = data.bytes()!
        let ok = data.length() == 4 && p[0] == 1 && p[3] == 250
        print("data=\(data.length()) ok=\(ok)")

        let c = objc_getClass("DNDictionary")
        print("cls=\(c.flatMap { class_getName($0) }.map { String(cString: $0) } ?? "nil")")
    }
}
