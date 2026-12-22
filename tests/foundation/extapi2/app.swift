import Foundation
import ObjCShim

@main
struct App {
    static func main() {
        // Data URL I/O + throw-on-missing (NSError: Error)
        let p = "/tmp/dw_extapi2_data.bin"
        do {
            try Data([1, 2, 3, 4]).write(to: URL(fileURLWithPath: p))
            let back = try Data(contentsOf: URL(fileURLWithPath: p))
            print("data1=\(back.count) \(back[0]) \(back[3]) \(back.startIndex) \(back.endIndex)")
        } catch { print("data1=err") }
        var didThrow = false
        do { _ = try Data(contentsOf: URL(fileURLWithPath: "/tmp/dw_extapi2_missing")) } catch { didThrow = true }
        print("data2=\(didThrow)")
        var dv = Data([9])
        dv.append(contentsOf: [8, 7])
        print("data3=\(dv.count) \(dv.bytes)")

        // NSArray selector sort (NSString compare:)
        let arr = NSMutableArray()
        arr.addString(NSString(utf8String: "pear"))
        arr.addString(NSString(utf8String: "apple"))
        arr.addString(NSString(utf8String: "orange"))
        arr.sortUsingSelector("compare:")
        print("sortsel=\(String(cString: arr.componentsJoinedByString(NSString(utf8String: ",")).utf8String()!))")

        // NSString compare / options / contains / range
        let a = NSString(utf8String: "Hello")
        print("cmp=\(a.compare(NSString(utf8String: "World")) < 0) \(a.compare(NSString(utf8String: "hello")) > 0) \(a.compare(NSString(utf8String: "hello"), options: 1) == 0) \(a.localizedCaseInsensitiveCompare(NSString(utf8String: "HELLO")) == 0)")
        print("rng=\(a.containsString(NSString(utf8String: "ell"))) \(a.localizedCaseInsensitiveContainsString(NSString(utf8String: "ELL"))) \(a.rangeOfStringOptions(NSString(utf8String: "LL"), options: 1).location) \(a.lengthOfBytesUsingEncoding(4))")

        // NSMutableString mutation
        let ms = NSMutableString()
        ms.setString(NSString(utf8String: "hello"))
        ms.appendString(NSString(utf8String: " world"))
        ms.insertString(NSString(utf8String: ","), at: 5)
        ms.deleteCharactersInRangeObjC(NSRange(location: 0, length: 1))
        ms.replaceCharactersInRangeObjC(NSRange(location: 0, length: 1), with: NSString(utf8String: "H"))
        print("mstr=\(String(cString: ms.utf8String()!))")

        // NSURLComponents ObjC bridge
        let uc = NSURLComponentsObjC(string: NSString(utf8String: "https://u:p@example.com:8443/a/b?x=1&y=2#frag"))!
        print("uc=\(String(cString: uc.scheme()!.utf8String()!)) \(String(cString: uc.host()!.utf8String()!)) \(uc.port()!.intValue()) \(String(cString: uc.path().utf8String()!)) \(String(cString: uc.query()!.utf8String()!)) \(String(cString: uc.fragment()!.utf8String()!))")
        let qis = uc.queryItems()!
        print("ucq=\(qis.count()) \(qis.objectAt(0) is NSURLQueryItemObjC) \(uc.URL()!.absoluteString().map { String(cString: $0) } ?? "")")
        let asArr = NSMutableArray()
        let sharedItem = NSURLQueryItemObjC(name: NSString(utf8String: "id"), value: NSString(utf8String: "7"))
        asArr.addObject(sharedItem)
        print("ident2=\((asArr.objectAt(0) as AnyObject) === sharedItem) \((asArr.objectAt(0) as? NSURLQueryItemObjC)?.name().utf8String().map { String(cString: $0) } ?? "")")
        let uc2 = NSURLComponentsObjC()
        uc2.setScheme(NSString(utf8String: "https"))
        uc2.setHost(NSString(utf8String: "example.org"))
        uc2.setPath(NSString(utf8String: "/new"))
        let qi2 = NSMutableArray()
        qi2.addObject(NSURLQueryItemObjC(name: NSString(utf8String: "k"), value: NSString(utf8String: "v")))
        uc2.setQueryItems(qi2)
        print("uc2=\(String(cString: uc2.string()!.utf8String()!))")

        // NSURLComponents (Swift) from URL + URLQueryItem
        let uc3 = URLComponents(url: URL(string: "https://a.test/p?q=1&r=2")!)!
        print("uc3=\(uc3.host ?? "") \(uc3.path) \(uc3.queryItems?.count ?? -1) \(uc3.queryItems?[0].name ?? "")")
        // NSArray mutable sort with descriptors and removeObjectIdenticalTo
        let ma = NSMutableArray()
        let o1 = NSString(utf8String: "z"), o2 = NSString(utf8String: "a")
        ma.addObject(o1); ma.addObject(o2); ma.addObject(o1)
        ma.removeObjectIdenticalTo(o1)
        print("ident=\(ma.count()) \(String(cString: ma.componentsJoinedByString(NSString(utf8String: "")).utf8String()!))")
    }
}
