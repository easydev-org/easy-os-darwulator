// P3.4 fs gate: NSFileManager on the host FsSession — create directory,
// write/read via NSString + NSData, list directory, attributes, copy/move,
// remove; plus NSFileHandle-style read/write through NSData.
import Foundation

@_silgen_name("strdup") func dw_strdup(_ s: UnsafePointer<CChar>) -> UnsafeMutablePointer<CChar>?
func cpath(_ s: String) -> UnsafePointer<CChar> { return UnsafePointer(dw_strdup(s)!) }

@main
struct FsProbe {
    static func main() {
        let fm = NSFileManager.defaultManager()
        let dir = NSTemporaryDirectory() + "dw_modern_fs"
        _ = fm.removeItem(atPath: cpath(dir))
        let mk = fm.createDirectory(atPath: cpath(dir), withIntermediateDirectories: 1)
        let file = dir + "/note.txt"
        let w = NSString(utf8String: "hello modern fs").writeToFile(cpath(file))
        let backPtr = NSString(contentsOfFile: cpath(file))?.utf8String
        let back = backPtr != nil ? String(cString: backPtr!) : ""
        let data = NSData(contentsOfFile: cpath(file))
        print("write=mkdir=\(mk) w=\(w) back=\(back) len=\(data?.length ?? -1)")

        // directory listing + size + isDirectory
        let list = fm.contentsOfDirectory(atPath: cpath(dir))
        var names: [String] = []
        if let list {
            for i in 0..<list.count() {
                if let s = list.stringAt(i)?.utf8String { names.append(String(cString: s)) }
            }
        }
        print("list=count=\(list?.count() ?? -1) names=\(names.sorted().joined(separator: ",")) size=\(fm.fileSize(atPath: cpath(file))) dir=\(fm.isDirectory(atPath: cpath(dir))) exists=\(fm.fileExists(atPath: cpath(file)))")

        // copy + move + remove
        let copyPath = dir + "/copy.txt"
        let movedPath = dir + "/moved.txt"
        let cp = fm.copyItem(atPath: cpath(file), toPath: cpath(copyPath))
        let mv = fm.moveItem(atPath: cpath(copyPath), toPath: cpath(movedPath))
        let movedSize = fm.fileSize(atPath: cpath(movedPath))
        let rm = fm.removeItem(atPath: cpath(movedPath))
        print("ops=copy=\(cp) move=\(mv) movedSize=\(movedSize) remove=\(rm) gone=\(fm.fileExists(atPath: cpath(movedPath)) == 0)")

        // attributes (NSDictionary) + cleanup
        let attrs = fm.attributesOfItem(atPath: cpath(file))
        print("attrs=has=\(attrs != nil) count=\(attrs?.count() ?? -1)")
        _ = fm.removeItem(atPath: cpath(file))
        _ = fm.removeItem(atPath: cpath(dir))
        print("cleanup=dirGone=\(fm.fileExists(atPath: cpath(dir)) == 0)")
        print("FS_PROBE_DONE")
    }
}
