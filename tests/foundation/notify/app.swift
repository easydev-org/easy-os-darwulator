import Foundation
import ObjCShim
@objc(NTarget)
public class NTarget: NSObject {
    var hits: Int32 = 0
    @objc public func onNote(_ note: NSObject?) -> Void { hits += 1 }
    public override init() { super.init() }
}
@main struct App { static func main() {
    let c = NSNotificationCenter.defaultCenter()
    NSNotificationCenter.resetForTests()
    let t = NTarget()
    let nm = NSString(utf8String: "com.test.note")
    c.addObserver(t, selector: "onNote:", name: nm, object: nil)
    c.postNotificationName(nm, object: t)
    print("hits=\(t.hits)")
    let n = NSNotification(name: nm, object: t, userInfo: nil)
    print("note=\(String(cString: n.nameValue().utf8String!)) obj=\((n.object as AnyObject) === t)")
    c.removeObserver(t)
    c.postNotificationName(nm, object: t)
    print("after=\(t.hits)")
} }
