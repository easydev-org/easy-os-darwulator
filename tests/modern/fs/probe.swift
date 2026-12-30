// P3.4 fs gate: NSFileManager on the host FsSession — create directory,
// write/read via NSString + NSData, list directory, attributes, copy/move,
// remove; plus NSFileHandle-style read/write through NSData.
import Foundation

@_silgen_name("strdup") func dw_strdup(_ s: UnsafePointer<CChar>) -> UnsafeMutablePointer<CChar>?
@_silgen_name("dw_fs_exists") func dw_fs_exists(_ path: UnsafePointer<CChar>?) -> Int32
@_silgen_name("getenv") func _dwGetenvP(_ name: UnsafePointer<CChar>?) -> UnsafePointer<CChar>?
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

        // attributes (NSDictionary)
        let attrs = fm.attributesOfItem(atPath: cpath(file))
        print("attrs=has=\(attrs != nil) count=\(attrs?.count() ?? -1)")
        // ---- P3.4: extended attributes (xattr) ----
        // Use a dir under $HOME/tmp: /tmp is a tmpfs without user xattrs in
        // the zone sandbox.
        let xdir = (ProcessInfo.processInfo.environment["HOME"] ?? "/tmp") + "/tmp/dw_modern_fs_x"
        _ = fm.removeItem(atPath: cpath(xdir))
        _ = fm.createDirectory(atPath: cpath(xdir), withIntermediateDirectories: 1)
        let xfile = xdir + "/xattr.txt"
        _ = NSString(utf8String: "xattr target").writeToFile(cpath(xfile))
        let sx = fm.setExtendedAttribute("user.dw.test", value: Data(Array("hello-xattr".utf8)), atPath: xfile)
        let gx = fm.extendedAttribute("user.dw.test", atPath: xfile)
        let gxStr = gx.map { String(decoding: $0, as: UTF8.self) } ?? ""
        let xnames = fm.extendedAttributeNames(atPath: xfile)
        let hasName = xnames.contains("user.dw.test")
        let rx = fm.removeExtendedAttribute("user.dw.test", atPath: xfile)
        let gone = fm.extendedAttribute("user.dw.test", atPath: xfile) == nil
        print("xattr=set=\(sx == 0) get=\(gxStr) listed=\(hasName) names=\(xnames.count) remove=\(rx == 0) gone=\(gone)")

        // ---- P3.4: trashItem moves a file into DW_TRASH_DIR ----
        let tf = xdir + "/to-trash.txt"
        _ = NSString(utf8String: "bye").writeToFile(cpath(tf))
        let trashed = fm.moveItemToTrash(at: URL(fileURLWithPath: tf))
        let trashDir = _dwGetenvP("DW_TRASH_DIR").map { String(cString: $0) } ?? ""
        var inTrash = false
        if !trashDir.isEmpty {
            let tp = trashDir + "/to-trash.txt"
            inTrash = tp.withCString { dw_fs_exists($0) != 0 }
        }
        print("trash=moved=\(trashed == 1) gone=\(fm.fileExists(atPath: cpath(tf)) == 0) inTrash=\(inTrash)")
        _ = fm.removeItem(atPath: cpath(xfile))
        _ = fm.removeItem(atPath: cpath(xdir))
        _ = fm.removeItem(atPath: cpath(file))
        _ = fm.removeItem(atPath: cpath(dir))
        print("cleanup=dirGone=\(fm.fileExists(atPath: cpath(dir)) == 0)")

        print("FS_PROBE_DONE")
    }
}
