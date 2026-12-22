// Phase 0 ObjC sample: a Swift `@objc` class compiled against a minimal
// Foundation/NSObject header shim. Exercises objc_msgSend, objc_msgSendSuper2,
// objc_allocWithZone, objc_retain/release, the NSObject root class, Swift
// class metadata (swift_isaMask, $sBOWV) and method lookup.
import Foundation

@objc(MyThing)
public class MyThing: NSObject {
    @objc public func ping() -> Int32 { return 7 }
    public override init() { super.init() }
}

@_silgen_name("dw_report")
func dw_report(_ v: Int32)

@_cdecl("main")
public func entry() -> Int32 {
    let t = MyThing()
    let r = t.ping()
    dw_report(r)
    return 0
}
