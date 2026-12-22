import Foundation
import ObjCShim

@_silgen_name("dw_fs_install_memtest")
func dw_fs_install_memtest() -> Int32
@_silgen_name("strdup")
func dw_strdup(_ s: UnsafePointer<CChar>) -> UnsafeMutablePointer<CChar>?

@main
struct App {
    static func main() {
        _ = dw_fs_install_memtest()
        let fm = NSFileManager.defaultManager()
        let dir = "/mem/data"
        let mk = fm.createDirectory(atPath: UnsafePointer(dw_strdup(dir)!), withIntermediateDirectories: 1)
        let p = dir + "/hello.txt"
        let w = NSString(utf8String: "via FsSession").writeToFile(UnsafePointer(dw_strdup(p)!))
        let back = NSString(contentsOfFile: UnsafePointer(dw_strdup(p)!))
        let d = NSData(contentsOfFile: UnsafePointer(dw_strdup(p)!))
        let list = fm.contentsOfDirectory(atPath: UnsafePointer(dw_strdup(dir)!))!
        let n0 = String(cString: list.stringAt(0)!.utf8String()!)
        let size = fm.fileSize(atPath: UnsafePointer(dw_strdup(p)!))
        let exists = fm.fileExists(atPath: UnsafePointer(dw_strdup(p)!))
        print("memfs=\(mk) \(w) \(String(cString: back!.utf8String()!)) \(d!.length()) \(n0) \(size) \(exists) dir=\(fm.isDirectory(atPath: UnsafePointer(dw_strdup(dir)!)))")
        // Host file must NOT exist because the active backend is the in-memory session.
        print("hostHidden=\(fm.fileExists(atPath: UnsafePointer(dw_strdup("/tmp/dw_foundation_test")!)) == 0)")
        let rm = fm.removeItem(atPath: UnsafePointer(dw_strdup(p)!))
        print("removed=\(rm) gone=\(fm.fileExists(atPath: UnsafePointer(dw_strdup(p)!)) == 0)")
    }
}
