import Foundation
import ObjCShim

@main
struct App {
    static func main() {
        // ---- NSURL / URL relative + standardized resolution ----
        let u1 = NSURL(string: "file:///a/b/../c/./d.txt")!
        print("u1=\(String(cString: u1.standardizedURL().absoluteString()!)) \(String(cString: u1.standardizedURL().path()!))")
        let u2 = NSURL(filePath: "/a/b/../c/./d.txt")
        print("urlstd=\(URL(u2).standardizedFileURL.path) \(URL(u2).standardized?.path ?? "nil")")
        let u3 = NSURL(string: "https://example.com:8080/x/y?q=1#frag")!
        print("https=\(String(cString: u3.absoluteString()!)) scheme=\(String(cString: u3.schemeString()!.utf8String()!)) path=\(String(cString: u3.pathCF()!.utf8String()!)) q=\(u3.query() ?? "nil") frag=\(u3.fragment() ?? "nil")")
        let u4 = NSURL(filePath: "/a/b/file.txt")
        print("parts=\(u4.pathComponents().count()) \(String(cString: u4.pathComponents().stringAt(1)!.utf8String()!)) del=\(String(cString: u4.URLByDeletingLastPathComponent().path()!))\(String(cString: u4.URLByDeletingPathExtension().path()!)) ext=\(u4.URLByAppendingPathExtension("md").map { String(cString: $0.path()!) } ?? "nil")")
        let su = URL(fileURLWithPath: "/tmp/x/../y/./z")
        print("struct=\(su.standardizedFileURL.path) \(su.deletingLastPathComponent.path) \(su.pathComponents.joined(separator: "|")) \(su.scheme ?? "nil")")
        let hex = NSURL(string: "file:///a/../b")!
        print("hex=\(hex.standardizedURL().standardizedURL().pathCF() != nil ? String(cString: hex.standardizedURL().path()!) : "nil")")

        // ---- NSAttributedString attributes ----
        let ma = NSMutableAttributedString(string: "hello world")
        let red = NSString(utf8String: "red"), font = NSString(utf8String: "font")
        ma.addAttribute(NSString(utf8String: "color"), value: red, range: NSRange(location: 0, length: 5))
        let bold = NSString(utf8String: "bold")
        ma.addAttribute(font, value: bold, range: NSRange(location: 0, length: 5))
        print("as1=\(String(cString: ma.string().utf8String()!)) \(ma.length()) \(String(cString: (ma.attribute(NSString(utf8String: "color"), atIndex: 1) as! NSString).utf8String()!)) \(String(cString: (ma.attribute(font, atIndex: 4) as! NSString).utf8String()!)) \(ma.attribute(NSString(utf8String: "color"), atIndex: 6) == nil)")
        var eff = NSRange(location: 0, length: 0)
        let a1 = ma.attributes(at: 2, effectiveRange: &eff)
        print("as2=\(a1!.count()) \(eff.location),\(eff.length)")
        let blue = NSString(utf8String: "blue")
        let d = NSDictionary()
        d.setObject(blue, forKey: NSString(utf8String: "color"))
        ma.setAttributes(d, range: NSRange(location: 6, length: 5))
        print("as3=\(String(cString: (ma.attribute(NSString(utf8String: "color"), atIndex: 1) as! NSString).utf8String()!)) \(String(cString: (ma.attribute(NSString(utf8String: "color"), atIndex: 8) as! NSString).utf8String()!)) font=\(ma.attribute(font, atIndex: 8) == nil)")
        ma.removeAttribute(NSString(utf8String: "color"), range: NSRange(location: 0, length: 2))
        print("as4=\(ma.attribute(NSString(utf8String: "color"), atIndex: 0) == nil) \(String(cString: (ma.attribute(NSString(utf8String: "color"), atIndex: 3) as! NSString).utf8String()!)) \(ma.runs.count)")
        let ins = NSMutableAttributedString(string: "XX")
        ins.addAttribute(font, value: bold, range: NSRange(location: 0, length: 2))
        ma.insertAttributedString(ins, at: 5)
        print("as5=\(String(cString: ma.string().utf8String()!)) \(String(cString: (ma.attribute(font, atIndex: 5) as! NSString).utf8String()!)) \(String(cString: (ma.attribute(font, atIndex: 6) as! NSString).utf8String()!))")
        ma.deleteCharacters(in: NSRange(location: 5, length: 2))
        print("as6=\(String(cString: ma.string().utf8String()!)) \(ma.length())")
        let repl = NSMutableAttributedString(string: "abc")
        repl.addAttribute(NSString(utf8String: "k"), value: NSString(utf8String: "v"), range: NSRange(location: 0, length: 3))
        repl.replaceCharacters(in: NSRange(location: 1, length: 1), with: NSString(utf8String: "ZZZ"))
        print("as7=\(String(cString: repl.string().utf8String()!)) \(String(cString: (repl.attribute(NSString(utf8String: "k"), atIndex: 0) as! NSString).utf8String()!)) \(String(cString: (repl.attribute(NSString(utf8String: "k"), atIndex: 3) as! NSString).utf8String()!))")

        // ---- NSFileManager richer API ----
        let fm = NSFileManager.defaultManager()
        let root = "/tmp/dw_fm_test2"
        _ = fm.removeItem(atPath: root)
        _ = fm.createDirectory(atPath: root, withIntermediateDirectories: 1, attributes: nil, error: nil)
        let f1 = root + "/a.txt"
        _ = fm.createFile(atPath: f1, contents: NSData(bytes: [104, 105, 10], count: 3), attributes: nil)
        _ = fm.createDirectory(atPath: root + "/sub", withIntermediateDirectories: 0, attributes: nil, error: nil)
        _ = NSData(bytes: [98, 10], count: 2).writeToFile(root + "/sub/b.txt")
        let attrs = fm.attributesOfItem(atPath: f1, error: nil)!
        print("fm1=\(attrs.numberForKey(NSString(utf8String: "NSFileSize"))!.intValue()) \(String(cString: attrs.stringForKey(NSString(utf8String: "NSFileType"))!.utf8String()!)) \(attrs.numberForKey(NSString(utf8String: "NSFileModificationDate"))!.doubleValue() > 0) \(attrs.numberForKey(NSString(utf8String: "NSFilePosixPermissions"))!.intValue() & 0o777) \(attrs.numberForKey(NSString(utf8String: "NSFileOwnerAccountID")) != nil)")
        var errPtr: UnsafeRawPointer? = nil
        let missing = fm.attributesOfItem(atPath: root + "/nope", error: &errPtr)
        let errObj = errPtr != nil ? Unmanaged<NSObject>.fromOpaque(errPtr!).takeUnretainedValue() as! NSError : nil
        print("fm2=\(missing == nil) \(errObj?.errorCode() ?? 0) \(errObj?.errorDomain().map { String(cString: $0) } ?? "")")
        var err2: UnsafeRawPointer? = nil
        _ = fm.attributesOfItem(atPath: root + "/nope", error: &err2)
        let e2 = Unmanaged<NSObject>.fromOpaque(err2!).takeUnretainedValue() as! NSError
        let e2path = e2.userInfoValue(NSString(utf8String: "NSFilePath")) as? NSString
        print("fm3=\(e2.errorCode()) \(String(cString: e2path!.utf8String()!))")
        let sp = fm.subpaths(atPath: root)!
        var names: [String] = []
        for i in 0..<sp.count() { names.append(String(cString: sp.stringAt(i)!.utf8String()!)) }
        names.sort()
        print("fm4=\(names.count) \(names.joined(separator: ","))")
        let en = fm.enumerator(atPath: root)!
        var ec = 0
        while let _ = en.nextObject() { ec += 1 }
        print("fm5=\(ec) \(fm.changeCurrentDirectoryPath(root)) \(String(cString: fm.currentDirectoryPath()!)) \(fm.changeCurrentDirectoryPath("/"))")
        let newFile = root + "/new.txt"
        _ = NSData(bytes: [78, 10], count: 2).writeToFile(newFile)
        let rep = fm.replaceItem(at: URL(fileURLWithPath: root + "/sub/b.txt"), withItemAt: URL(fileURLWithPath: newFile), backupItemName: "b.bak", options: 0)
        print("fm6=\(rep != nil) \(fm.fileExists(atPath: root + "/sub/b.bak")) \(fm.fileExists(atPath: root + "/sub/b.txt"))")
        _ = fm.removeItem(atPath: root, error: nil)
    }
}
