import Foundation
import ObjCShim

@objc(Base)
public class Base: NSObject {
    @objc public var code: Int32 = 1
    @objc public func baseValue() -> Int32 { return 10 }
    public override init() { super.init() }
}

@objc(Derived)
public class Derived: Base {
    @objc public var extra: Int32 = 2
    public override func baseValue() -> Int32 { return 20 }
    @objc public func derivedValue() -> Int32 { return baseValue() + extra }
    public override init() { super.init() }
}

@main
struct App {
    static func main() {
        let c = objc_getClass("Derived")
        let name = c.flatMap { class_getName($0) }.map { String(cString: $0) } ?? "nil"
        let sup = c.flatMap { class_getSuperclass($0) }
        let sname = sup.flatMap { class_getName($0) }.map { String(cString: $0) } ?? "nil"
        let size = c.map { class_getInstanceSize($0) } ?? 0
        let viaName = dw_objc_class_name_by_name("Base").map { String(cString: $0) } ?? "nil"
        print("name=\(name) super=\(sname) size>=8=\(size >= 8) base=\(viaName)")
        let d = Derived()
        print("vals=\(d.baseValue()) \(d.derivedValue()) \(d.code) \(d.extra)")
    }
}
