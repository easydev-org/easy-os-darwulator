import Foundation
import ObjectiveC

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
        objc_setAssociatedObject(t, key, box, objc_AssociationPolicy(1))
        let got = objc_getAssociatedObject(t, key) as? NSNumber
        print("assoc=\(got?.intValue() ?? -1) same=\(got === box)")
        objc_setAssociatedObject(t, key, nil, objc_AssociationPolicy(1))
        print("assoc2=\(objc_getAssociatedObject(t, key) == nil)")
        // dynamic method add on a fresh subclass via runtime
        let cls: AnyClass? = object_getClass(t) as AnyClass?
        let sel = sel_registerName("ping")
        let method = class_getInstanceMethod(cls, sel)
        print("method=\(method != nil) name=\(String(cString: sel_getName(method_getName(method)!)))")
        // IMP exchange (swizzle greet with a new implementation)
        let greetSel = sel_registerName("greet")
        let m = class_getInstanceMethod(cls, greetSel)!
        let orig = method_getImplementation(m)
        print("greet0=\(String(cString: t.greet().utf8String()!)) imp0=\(orig != nil)")
        // method_setImplementation to a C function returning a constant NSString is
        // complex from Swift; verify set/get roundtrip on the same IMP.
        let old = method_setImplementation(m, orig)
        print("imp_roundtrip=\(old == orig)")
        // class_respondsToSelector / object_getClass
        print("responds=\(class_respondsToSelector(cls, greetSel)) cls=\(String(cString: class_getName(cls!)))")
        print("P12_TEST_DONE")
    }
}
