import Foundation
import ObjCShim

@main
struct App {
    static func main() {
        // printf-style formatting
        print("fmt1=\(String(format: "%@-%d-%04d", "x", 7, 42))")
        print("fmt2=\(String(format: "%.2f|%+d|%x|%X|%%", 3.14159, 5, 255, 255))")
        print("fmt3=\(String(format: "%5d|%-5d|", 42, 42))")
        let ns = NSString(format: "n=%@", NSNumber(int64: 9))
        print("fmt4=\(String(cString: ns.utf8String()!)) \(String(cString: NSString(utf8String: "a").stringByAppendingFormat("%d", 3).utf8String()!))")
        // String file I/O with throws
        let p = "/tmp/dw_extapi4_str.txt"
        do {
            try "hello file".write(toFile: p, atomically: true, encoding: 4)
            let back = try String(contentsOfFile: p, encoding: 4)
            print("strfile=\(back) \(back.count)")
        } catch { print("strfile=err") }
        var threw = false
        do { _ = try String(contentsOfFile: "/tmp/dw_extapi4_missing", encoding: 4) } catch { threw = true }
        print("strfile2=\(threw)")
        // NSUUID(string:)
        let u = NSUUID(uuidString: NSString(utf8String: "12345678-9abc-def0-1234-56789abcdef0"))!
        print("uuid=\(String(cString: u.uuidString().utf8String()!)) bad=\(NSUUID(uuidString: NSString(utf8String: "not-a-uuid")) == nil) \(NSUUID.UUIDWithUUIDString(NSString(utf8String: "00000000-0000-0000-0000-000000000000")) != nil)")
        // NSIndexPath extras
        let ia = NSArray()
        ia.addNumber(NSNumber(int64: 2)); ia.addNumber(NSNumber(int64: 5))
        let ip = NSIndexPath.indexPathWithIndexes2(ia)
        print("ip=\(ip.length()) \(ip.indexAt(0)) \(ip.indexAt(1)) rm=\(ip.indexPathByRemovingLastIndex().length()) add=\(ip.indexPathByAddingIndex(9).indexAt(2)) eq=\(ip.isEqualToIndexPath(NSIndexPath.indexPathWithIndexes(2, 5)))")
        // NSLocale / NSBundle
        let loc = NSLocale.currentLocale()
        print("loc=\(String(cString: loc.localeIdentifier().utf8String()!)) \(NSLocale.preferredLanguages().count()) \(loc.localizedString(forKey: NSString(utf8String: "k"), value: NSString(utf8String: "v"), table: nil).utf8String().map { String(cString: $0) } ?? "") \(NSLocale.availableLocaleIdentifiers().count())")
        let b = NSBundle.mainBundle()
        print("bundle=\(String(cString: b.bundleURL().path()!)) \(b.load()) \(b.isLoaded()) \(b.localizedString(forKey: NSString(utf8String: "k"), value: nil, table: nil).utf8String().map { String(cString: $0) } ?? "")")
        // NSLog goes to stderr
        NSLog("nslog=%@ %d", "ok", 7)
    }
}
