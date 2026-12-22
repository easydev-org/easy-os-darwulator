import Foundation
import ObjCShim

@_silgen_name("dw_fs_install_image")
func dw_fs_install_image(_ path: UnsafePointer<CChar>?) -> Int32
@_silgen_name("strdup")
func dw_strdup(_ s: UnsafePointer<CChar>) -> UnsafeMutablePointer<CChar>?

@main
struct App {
    static func main() {
        let imgPath = "/tmp/dw_cubeimg1.img"
        let ok = dw_fs_install_image(UnsafePointer(dw_strdup(imgPath)!))
        print("install=\(ok)")
        let fm = NSFileManager.defaultManager()
        let host = NSString(utf8String: "/etc/hostname")
        let hostText = String(cString: host.utf8String()!)
        let motd = NSString(contentsOfFile: UnsafePointer(dw_strdup("/etc/motd")!))
        let data = NSData(contentsOfFile: UnsafePointer(dw_strdup("/usr/lib/data.bin")!))!
        let raw = data.bytes()!
        let list = fm.contentsOfDirectory(atPath: UnsafePointer(dw_strdup("/etc")!))!
        let n0 = String(cString: list.stringAt(0)!.utf8String()!)
        let n1 = String(cString: list.stringAt(1)!.utf8String()!)
        print("img=\(String(cString: motd!.utf8String()!)) \(data.length()) \(raw[4]) \(n0),\(n1)")
        print("img2=dir=\(fm.isDirectory(atPath: UnsafePointer(dw_strdup("/usr/lib")!))) file=\(fm.fileExists(atPath: UnsafePointer(dw_strdup("/etc/hostname")!))) missing=\(fm.fileExists(atPath: UnsafePointer(dw_strdup("/etc/nope")!)) == 0) size=\(fm.fileSize(atPath: UnsafePointer(dw_strdup("/usr/lib/data.bin")!)))")
        let attrs = fm.attributesOfItem(atPath: UnsafePointer(dw_strdup("/usr/lib/data.bin")!))!
        let type = String(cString: attrs.stringForKey(NSString(utf8String: "NSFileType"))!.utf8String()!)
        print("img3=\(type) \(attrs.numberForKey(NSString(utf8String: "NSFileSize"))!.intValue())")
        // read-only image: writes must fail and host files must stay hidden
        let w = NSString(utf8String: "x").writeToFile(UnsafePointer(dw_strdup("/etc/new.txt")!))
        print("img4=write=\(w) hostHidden=\(fm.fileExists(atPath: UnsafePointer(dw_strdup("/tmp/dw_foundation_test")!)) == 0)")
    }
}
