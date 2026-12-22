@_silgen_name("CFStringCreateWithCString")
func CFStringCreateWithCString(_ a: UnsafeRawPointer?, _ s: UnsafePointer<CChar>, _ e: UInt32) -> UnsafeRawPointer?
@_silgen_name("CFStringCreateMutableCopy")
func CFStringCreateMutableCopy(_ a: UnsafeRawPointer?, _ c: Int, _ s: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFStringCreateMutable")
func CFStringCreateMutable(_ a: UnsafeRawPointer?, _ c: Int) -> UnsafeRawPointer?
@_silgen_name("CFStringAppend")
func CFStringAppend(_ s: UnsafeRawPointer?, _ o: UnsafeRawPointer?)
@_silgen_name("CFStringAppendCString")
func CFStringAppendCString(_ s: UnsafeRawPointer?, _ c: UnsafePointer<CChar>, _ e: UInt32)
@_silgen_name("CFStringGetCStringPtr")
func CFStringGetCStringPtr(_ s: UnsafeRawPointer?, _ e: UInt32) -> UnsafePointer<CChar>?
@_silgen_name("CFStringGetLength")
func CFStringGetLength(_ s: UnsafeRawPointer?) -> Int
@_silgen_name("CFStringHasPrefix")
func CFStringHasPrefix(_ s: UnsafeRawPointer?, _ p: UnsafeRawPointer?) -> Bool
@_silgen_name("CFStringHasSuffix")
func CFStringHasSuffix(_ s: UnsafeRawPointer?, _ p: UnsafeRawPointer?) -> Bool
@_silgen_name("CFStringGetIntValue")
func CFStringGetIntValue(_ s: UnsafeRawPointer?) -> Int32
@_silgen_name("CFStringCompare")
func CFStringCompare(_ a: UnsafeRawPointer?, _ b: UnsafeRawPointer?, _ o: UInt64) -> Int32
@_silgen_name("CFRelease")
func CFRelease(_ p: UnsafeRawPointer?)

@main
struct App {
    static func main() {
        let a = CFStringCreateWithCString(nil, "hello", 0x08000100)
        let b = CFStringCreateWithCString(nil, " world", 0x08000100)
        let m = CFStringCreateMutableCopy(nil, 0, a)
        CFStringAppend(m, b)
        CFStringAppendCString(m, "!", 0x08000100)
        let s = String(cString: CFStringGetCStringPtr(m, 0x08000100)!)
        print("m=\(s) len=\(CFStringGetLength(m))")
        print("prefix=\(CFStringHasPrefix(m, a)) suffix=\(CFStringHasSuffix(m, b)) cmp=\(CFStringCompare(a, b, 0))")
        let n = CFStringCreateWithCString(nil, "12345abc", 0x08000100)
        print("int=\(CFStringGetIntValue(n))")
        let lower = CFStringCreateMutable(nil, 0)
        CFStringAppendCString(lower, "abc", 0x08000100)
        CFStringAppendCString(lower, "def", 0x08000100)
        print("mut=\(String(cString: CFStringGetCStringPtr(lower, 0x08000100)!))")
        CFRelease(a); CFRelease(b); CFRelease(m); CFRelease(n); CFRelease(lower)
    }
}
