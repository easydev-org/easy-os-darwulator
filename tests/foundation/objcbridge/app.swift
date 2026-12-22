import Foundation
@objc(FlagThing)
public class FlagThing: NSObject {
    @objc public func isOn() -> Bool { return true }
    @objc public func check(_ x: Bool) -> Int32 { return x ? 1 : 0 }
    public override init() { super.init() }
}
@main struct A { static func main() { let f = FlagThing(); print("\(f.isOn()) \(f.check(true))") } }
