import Foundation
import ObjCShim

@objc(NoteTarget)
public class NoteTarget: NSObject {
    var hits: Int32 = 0
    @objc public func onNote(_ note: NSObject?) -> Void { hits += 1 }
    public override init() { super.init() }
}

@main
struct App {
    static func main() {
        // ---- NSRegularExpression ----
        let re = NSRegularExpression.regularExpressionWithPattern("([a-z]+)-(\\d+)", options: 0)!
        let s = NSString(utf8String: "abc-12 xyz-345")
        let all = re.matches(in: s, options: 0, range: NSRange(location: 0, length: 13))
        let m0 = all.objectAt(0) as! NSTextCheckingResult
        let m1 = all.objectAt(1) as! NSTextCheckingResult
        let txt = String(cString: s.utf8String()!)
        let chars = Array(txt)
        let w0 = String(chars[m0.range(at: 1).location..<m0.range(at: 1).location + m0.range(at: 1).length])
        let n1 = String(chars[m1.range(at: 2).location..<m1.range(at: 2).location + m1.range(at: 2).length])
        print("re1=\(all.count()) \(m0.range.location),\(m0.range.length) \(w0) \(n1) n=\(re.numberOfMatches(in: s, options: 0, range: NSRange(location: 0, length: 13)))")
        let fm = re.firstMatch(in: s, options: 0, range: NSRange(location: 0, length: 13))!
        print("re2=\(fm.range.location),\(fm.range.length) ranges=\(fm.numberOfRangesValue())")
        let rep = re.stringByReplacingMatches(in: s, options: 0, range: NSRange(location: 0, length: 13), withTemplate: NSString(utf8String: "$2:$1"))
        print("re3=\(String(cString: rep.utf8String()!))")
        let re2 = NSRegularExpression.regularExpressionWithPattern("\\d+", options: 0)!
        let r2 = re2.stringByReplacingMatches(in: NSString(utf8String: "a1b22c333"), options: 0, range: NSRange(location: 0, length: 9), withTemplate: NSString(utf8String: "#"))
        print("re4=\(String(cString: r2.utf8String()!))")
        let re3 = NSRegularExpression.regularExpressionWithPattern("^[A-Z][a-z]+$", options: 0)!
        print("re5=\(re3.numberOfMatches(in: NSString(utf8String: "Hello"), options: 0, range: NSRange(location: 0, length: 5))) \(re3.numberOfMatches(in: NSString(utf8String: "hello"), options: 0, range: NSRange(location: 0, length: 5)))")
        let re4 = NSRegularExpression.regularExpressionWithPattern("colou?r|gray|grey", options: 0)!
        print("re6=\(re4.numberOfMatches(in: NSString(utf8String: "color colour gray grey"), options: 0, range: NSRange(location: 0, length: 23)))")
        let re5 = NSRegularExpression.regularExpressionWithPattern("a{2,3}b", options: 0)!
        print("re7=\(re5.numberOfMatches(in: NSString(utf8String: "ab aab aaab aaaab"), options: 0, range: NSRange(location: 0, length: 17)))")
        let re6 = NSRegularExpression.regularExpressionWithPattern("x.*?y", options: 0)!
        let lazy = re6.firstMatch(in: NSString(utf8String: "a xbb y c x d y"), options: 0, range: NSRange(location: 0, length: 15))!
        let lt = Array("a xbb y c x d y")
        print("re8=\(String(lt[lazy.range.location..<lazy.range.location + lazy.range.length]))")
        print("re9=\(NSRegularExpression.regularExpressionWithPattern("[", options: 0) == nil) \(String(cString: NSRegularExpression.escapedPattern(for: NSString(utf8String: "a.b*c")).utf8String()!))")

        // ---- NSNotificationQueue ----
        let nc = NSNotificationCenter.defaultCenter()
        NSNotificationCenter.resetForTests()
        let t = NoteTarget()
        let nm = NSString(utf8String: "com.test.queued")
        nc.addObserver(t, selector: "onNote:", name: nm, object: nil)
        let q = NSNotificationQueue(notificationCenter: nc)
        let note1 = NSNotification(name: nm, object: nil, userInfo: nil)
        let note2 = NSNotification(name: nm, object: nil, userInfo: nil)
        q.enqueueNotification(note1, postingStyle: 0)
        q.enqueueNotification(note2, postingStyle: 1, coalesceMask: 1) // coalesce on name -> replaces n1
        print("nq1=\(q.pendingCount()) \(t.hits)")
        q.postNow()
        print("nq2=\(q.pendingCount()) \(t.hits)")
        let q2 = NSNotificationQueue.defaultQueue()
        q2.enqueueNotification(NSNotification(name: nm, object: nil, userInfo: nil), postingStyle: 0)
        print("nq3=\(q2.postOne()) \(q2.pendingCount()) \(t.hits)")
        // postNotification through the queue's center
        q2.center.postNotificationName(nm)
        print("nq4=\(t.hits)")
    }
}
