import Foundation
import ObjCShim

@main
struct App {
    static func main() {
        // Percent encoding
        let host = NSCharacterSet.urlHostAllowedCharacterSet()
        let path = NSCharacterSet.urlPathAllowedCharacterSet()
        let query = NSCharacterSet.urlQueryAllowedCharacterSet()
        let s = NSString(utf8String: "a b/c?d=e&f")
        print("pct1=\(String(cString: s.stringByAddingPercentEncodingWithAllowedCharacters(path)!.utf8String!))")
        let q = NSString(utf8String: "a b")
        print("pct2=\(String(cString: q.stringByAddingPercentEncodingWithAllowedCharacters(host)!.utf8String!)) \(String(cString: q.stringByAddingPercentEncodingWithAllowedCharacters(query)!.utf8String!))")
        let dec = NSString(utf8String: "a%20b%2Fc")
        print("pct3=\(String(cString: dec.stringByRemovingPercentEncoding()!.utf8String!)) bad=\(NSString(utf8String: "bad%zz").stringByRemovingPercentEncoding() == nil)")
        let sw = "hello world".addingPercentEncoding(withAllowedCharacters: host)!
        print("pct4=\(sw) \(sw.removingPercentEncoding()!) \("x".isPercentEncoded)")

        // CharacterSet kinds
        print("cs=\(path.contains(47)) \(host.contains(47)) \(NSCharacterSet.uppercaseLetterCharacterSet().contains(65)) \(NSCharacterSet.lowercaseLetterCharacterSet().contains(65)) \(NSCharacterSet.newlineCharacterSet().contains(10)) \(NSCharacterSet.punctuationCharacterSet().contains(33))")

        // NSMutableSet operations
        let a = NSMutableSet()
        a.addObject(NSString(utf8String: "a"))
        a.addObject(NSString(utf8String: "b"))
        let b = NSMutableSet()
        b.addObject(NSString(utf8String: "b"))
        b.addObject(NSString(utf8String: "c"))
        a.unionSet(b)
        print("set1=\(a.count()) \(String(cString: a.allObjectsArray().componentsJoinedByString(NSString(utf8String: "")).utf8String!).count) \(a.anyObject() != nil) \(a.contains(NSString(utf8String: "c")))")
        a.minusSet(b)
        print("set2=\(a.count()) \(a.contains(NSString(utf8String: "a"))) \(a.contains(NSString(utf8String: "b")))")
        a.intersectSet(b)
        print("set3=\(a.count())")
        let s1 = NSSet.setWithArray(a.allObjectsArray())
        let s2 = NSSet.setWithArray(a.allObjectsArray())
        print("set4=\(s1.isEqualToSet(s2)) \(s1.isSubsetOfSet(s2))")
        let extra = NSArray()
        extra.addString(NSString(utf8String: "x")); extra.addString(NSString(utf8String: "y"))
        a.addObjectsFromArray(extra)
        print("set5=\(a.count())")

        // JSON validation
        let obj = NSMutableDictionary()
        obj.setObject(NSNumber(int64: 1), forKey: NSString(utf8String: "n"))
        print("json=\(NSJSONSerialization.isValidJSONObject(obj)) \(NSJSONSerialization.isValidJSONObject(NSString(utf8String: "x"))) \(NSJSONSerialization.isValidJSONObject(NSArray()))")
        var buf = [UInt8](repeating: 0, count: 64)
        let n = NSJSONSerialization.writeJSONObject(obj, toBuffer: &buf, maxLength: 64)
        let bytes = Array(buf[0..<max(0, n)])
        print("jsonw=\(n > 0) \(String(decoding: bytes, as: UTF8.self).contains("n"))")
    }
}
