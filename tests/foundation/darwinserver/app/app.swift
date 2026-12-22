import Foundation
import ObjCShim

@_silgen_name("strdup")
func dw_strdup(_ s: UnsafePointer<CChar>) -> UnsafeMutablePointer<CChar>?

@main
struct App {
    static func main() {
        // Runs under darwinserver with the easyos FsSession wire-protocol client
        // installed as the Foundation fs backend (backed by a CUBEIMG1 image).
        let fm = NSFileManager.defaultManager()
        let motd = NSString(contentsOfFile: UnsafePointer(dw_strdup("/etc/motd")!))
        let data = NSData(contentsOfFile: UnsafePointer(dw_strdup("/usr/lib/data.bin")!))!
        let raw = data.bytes()!
        let list = fm.contentsOfDirectory(atPath: UnsafePointer(dw_strdup("/etc")!))!
        let n0 = String(cString: list.stringAt(0)!.utf8String()!)
        let n1 = String(cString: list.stringAt(1)!.utf8String()!)
        print("dsfs=\(String(cString: motd!.utf8String()!)) \(data.length()) \(raw[4]) \(n0),\(n1) dir=\(fm.isDirectory(atPath: UnsafePointer(dw_strdup("/usr/lib")!))) missing=\(fm.fileExists(atPath: UnsafePointer(dw_strdup("/etc/nope")!)) == 0)")
        let attrs = fm.attributesOfItem(atPath: UnsafePointer(dw_strdup("/usr/lib/data.bin")!))!
        let type = String(cString: attrs.stringForKey(NSString(utf8String: "NSFileType"))!.utf8String()!)
        print("dsfs2=\(type) \(attrs.numberForKey(NSString(utf8String: "NSFileSize"))!.intValue()) write=\(NSString(utf8String: "x").writeToFile(UnsafePointer(dw_strdup("/etc/new")!)))")
        let dict = NSDictionary()
        dict.setString(NSString(utf8String: "k"), NSString(utf8String: "v"))
        let j = NSJSONSerialization.data(withJSONObject: dict, options: 0)
        print("dsjson=\(j != nil) \(j!.length())")
    }
}
