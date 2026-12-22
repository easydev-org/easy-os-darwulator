import Foundation
import ObjCShim

@objc(Counter)
public class Counter: NSObject {
    @objc public var n: Int32 = 0
    @objc public func inc() -> Int32 { n += 1; return n }
    @objc public func add(_ k: Int32) -> Int32 { n += k; return n }
    public override init() { super.init() }
}

@objc(PureObjC)
public class PureObjC: NSObject {
    @objc public func pureWork() -> Int32 { return 99 }
    public override init() { super.init() }
}

@main
struct App {
    static func main() {
        let c = Counter()
        var r = [Int32]()
        "inc".withCString { sel in
            for _ in 0..<3 { r.append(Int32(truncatingIfNeeded: Int(bitPattern: dw_objc_msg0(Unmanaged.passUnretained(c).toOpaque(), sel)))) }
        }
        let a: Int32 = "add:".withCString { sel in
            Int32(truncatingIfNeeded: Int(bitPattern: dw_objc_msg1(Unmanaged.passUnretained(c).toOpaque(), sel, UnsafeMutableRawPointer(bitPattern: 10))))
        }
        print("inc=\(r) add=\(a)")
        let p = PureObjC()
        let v: Int32 = "pureWork".withCString { sel in
            Int32(truncatingIfNeeded: Int(bitPattern: dw_objc_msg0(Unmanaged.passUnretained(p).toOpaque(), sel)))
        }
        print("pure=\(v)")
    }
}
