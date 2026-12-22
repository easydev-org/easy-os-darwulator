@_silgen_name("CFStringCreateWithCString")
func CFStringCreateWithCString(_ a: UnsafeRawPointer?, _ s: UnsafePointer<CChar>, _ e: UInt32) -> UnsafeRawPointer?
@_silgen_name("CFStringGetCStringPtr")
func CFStringGetCStringPtr(_ s: UnsafeRawPointer?, _ e: UInt32) -> UnsafePointer<CChar>?
@_silgen_name("CFURLCreateWithFileSystemPath")
func CFURLCreateWithFileSystemPath(_ a: UnsafeRawPointer?, _ p: UnsafeRawPointer?, _ style: Int32, _ isDir: UInt8) -> UnsafeRawPointer?
@_silgen_name("CFURLCopyFileSystemPath")
func CFURLCopyFileSystemPath(_ u: UnsafeRawPointer?, _ style: Int32) -> UnsafeRawPointer?
@_silgen_name("CFURLGetFileSystemRepresentation")
func CFURLGetFileSystemRepresentation(_ u: UnsafeRawPointer?, _ r: UInt8, _ buf: UnsafeMutablePointer<CChar>, _ max: Int) -> Bool
@_silgen_name("CFURLCopyLastPathComponent")
func CFURLCopyLastPathComponent(_ u: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFURLCopyPathExtension")
func CFURLCopyPathExtension(_ u: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFURLGetString")
func CFURLGetString(_ u: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFURLCreateWithString")
func CFURLCreateWithString(_ a: UnsafeRawPointer?, _ s: UnsafeRawPointer?, _ base: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFURLCreateCopyAppendingPathComponent")
func CFURLCreateCopyAppendingPathComponent(_ a: UnsafeRawPointer?, _ u: UnsafeRawPointer?, _ c: UnsafeRawPointer?, _ isDir: UInt8) -> UnsafeRawPointer?
@_silgen_name("CFRetain")
func CFRetain(_ p: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFRelease")
func CFRelease(_ p: UnsafeRawPointer?)

func S(_ p: UnsafeRawPointer?) -> String {
    guard let p, let cs = CFStringGetCStringPtr(p, 0x08000100) else { return "nil" }
    return String(cString: cs)
}

@main
struct App {
    static func main() {
        let p = CFStringCreateWithCString(nil, "/usr/local/bin/tool.swift", 0x08000100)
        let dir = CFURLCreateWithFileSystemPath(nil, p, 0, 0)
        print("path=\(S(CFURLCopyFileSystemPath(dir, 0))) last=\(S(CFURLCopyLastPathComponent(dir))) ext=\(S(CFURLCopyPathExtension(dir)))")
        var buf = [CChar](repeating: 0, count: 256)
        let ok = CFURLGetFileSystemRepresentation(dir, 1, &buf, 256)
        print("repr=\(ok) \(String(cString: buf))")
        let home = CFURLCreateWithString(nil, CFStringCreateWithCString(nil, "file:///home", 0x08000100), nil)
        let file = CFURLCreateCopyAppendingPathComponent(nil, home, CFStringCreateWithCString(nil, "note.txt", 0x08000100), 0)
        print("str=\(S(CFURLGetString(file)))")
        CFRelease(dir); CFRelease(file); CFRelease(home); CFRelease(p)
    }
}
