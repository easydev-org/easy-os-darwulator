import Foundation
import ObjCShim
@objc(NTarget2)
public class NTarget2: NSObject {
    var hits: Int32 = 0
    @objc public func onNote(_ note: NSObject?) -> Void { hits += 1 }
    public override init() { super.init() }
}
@main struct App { static func main() {
    let c = NSNotificationCenter.defaultCenter()
    NSNotificationCenter.resetForTests()
    let t = NTarget2()
    let nm = NSString(utf8String: "com.test.block")
    let tok = c.addObserverForName(nm, object: t, queue: NSOperationQueue.mainQueue()) { note in
        _ = note
        t.hits += 10
    }
    c.postNotificationName(nm, object: t)
    print("blockHits=\(t.hits)")
    c.removeObserver(tok)
    c.postNotificationName(nm, object: t)
    print("afterRemove=\(t.hits)")
    print("queue=\(String(cString: NSOperationQueue.mainQueue().name()!))")
} }
