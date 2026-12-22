import Foundation

@objc(AssocTarget)
class AssocTarget: NSObject {
    @objc func ping() -> Int { return 7 }
    @objc dynamic func greet() -> NSString { return NSString(utf8String: "base") }
}

@main
struct P12Test {
    static func main() {
        let t = AssocTarget()!
        // associated objects
        let key = UnsafeRawPointer(bitPattern: 0x1234)!
        let box = NSNumber(int64: 99)
        objc_setAssociatedObject(t, key, box, OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        let got = objc_getAssociatedObject(t, key) as? NSNumber
        print("assoc=\(got?.intValue() ?? -1) same=\(got === box)")
        objc_setAssociatedObject(t, key, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        print("assoc2=\(objc_getAssociatedObject(t, key) == nil)")
        // dynamic method lookup / IMP roundtrip
        let cls: UnsafeRawPointer? = object_getClass(t)
        let sel = sel_registerName("ping")
        let method = class_getInstanceMethod(cls, sel)
        print("method=\(method != nil) name=\(String(cString: sel_getName(method_getName(method)!)!))")
        let greetSel = sel_registerName("greet")
        let m = class_getInstanceMethod(cls, greetSel)!
        let orig = method_getImplementation(m)
        print("greet0=\(String(cString: t.greet().utf8String()!)) imp0=\(orig != nil)")
        let old = method_setImplementation(m, orig)
        print("imp_roundtrip=\(old == orig)")
        print("responds=\(class_respondsToSelector(cls, greetSel)) cls=\(String(cString: class_getName(cls!)!))")
        print("P12_TEST_DONE")
    }
}
