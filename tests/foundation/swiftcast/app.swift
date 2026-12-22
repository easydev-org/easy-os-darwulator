import Foundation
import ObjCShim

@objc(CastDerived)
public class CastDerived: NSObject {
    @objc public func value() -> Int32 { return 7 }
    public override init() { super.init() }
}

@objc(CastOther)
public class CastOther: NSObject {
    public override init() { super.init() }
}

@main
struct App {
    static func main() {
        let n: Any = NSNumber(int64: 9)
        let s: Any = NSString(utf8String: "hi")
        let a: Any = NSArray()
        let d: Any = NSDictionary()
        print("any1=\(n is NSNumber) \(n is NSObject) \(n is NSString) \(type(of: n))")
        print("any2=\(s is NSString) \(s is NSObject) \(a is NSArray) \(d is NSDictionary)")
        let nn = n as? NSNumber
        let ss = s as? NSString
        let bad = n as? NSString
        print("any3=\(nn?.intValue() ?? -1) \(ss.flatMap { $0.utf8String() }.map { String(cString: $0) } ?? "nil") \(bad == nil)")
        let forced = n as! NSNumber
        print("any4=\(forced.intValue())")
        let obj: NSObject = NSNumber(double: 2.5)
        print("opt1=\((obj as? NSNumber)?.doubleValue() ?? -1) \((obj as? NSString) == nil) \(obj is NSNumber)")
        let arr = NSArray()
        arr.addObject(NSNumber(int64: 1))
        let o0 = arr.objectAt(0)
        print("cont1=\(o0 != nil) \((o0 as? NSNumber)?.intValue() ?? -1) \((o0 as? NSString) == nil)")
        let dict = NSDictionary()
        dict.setObject(NSString(utf8String: "val"), forKey: NSString(utf8String: "k"))
        let dv = dict.objectForKey(NSString(utf8String: "k"))
        print("cont2=\((dv as? NSString)?.utf8String().map { String(cString: $0) } ?? "nil") \((dv as? NSNumber) == nil)")
        let cd: Any = CastDerived()
        let co: Any = CastOther()
        print("cls1=\(cd is CastDerived) \(cd is NSObject) \(cd is CastOther) \(co is CastOther) \(co is CastDerived)")
        let dcast = cd as? CastDerived
        let oc = co as? CastOther
        print("cls2=\(dcast?.value() ?? -1) \(oc != nil) \((cd as? CastOther) == nil) \(cd as? CastDerived != nil)")
        let base: NSObject = CastDerived()
        print("cls3=\(base is CastDerived) \((base as? CastDerived)?.value() ?? -1) \((base as? CastOther) == nil)")
        let round: Any = nn as Any
        print("round=\(round is NSNumber) \(round is NSObject) \((round as? NSNumber)?.intValue() ?? -1)")
        let none: NSNumber? = nil
        print("nil=\(none == nil)")
        let some: NSNumber? = NSNumber(int64: 4)
        print("nil2=\((some as Any) is NSNumber) \((some as? NSNumber)?.intValue() ?? -1)")
        print("fmt=\(String(format: "%@ %d %.1f %x", NSNumber(int64: 12), NSNumber(int64: 7), NSNumber(double: 1.5), NSNumber(int64: 255)))")
        let ns = NSString(format: "obj=%@", NSString(utf8String: "z"))
        print("fmt2=\(String(cString: ns.utf8String()!))")
    }
}
