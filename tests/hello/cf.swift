@_silgen_name("CFStringCreateWithCString")
func CFStringCreateWithCString(_ alloc: UnsafeRawPointer?, _ s: UnsafePointer<CChar>, _ enc: UInt32) -> UnsafeRawPointer?
@_silgen_name("CFStringGetCStringPtr")
func CFStringGetCStringPtr(_ s: UnsafeRawPointer?, _ enc: UInt32) -> UnsafePointer<CChar>?
@_silgen_name("CFStringGetLength")
func CFStringGetLength(_ s: UnsafeRawPointer?) -> Int
@_silgen_name("CFArrayCreateMutable")
func CFArrayCreateMutable(_ alloc: UnsafeRawPointer?, _ cap: Int, _ cb: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFArrayAppendValue")
func CFArrayAppendValue(_ a: UnsafeRawPointer?, _ v: UnsafeRawPointer?)
@_silgen_name("CFArrayGetCount")
func CFArrayGetCount(_ a: UnsafeRawPointer?) -> Int
@_silgen_name("CFArrayGetValueAtIndex")
func CFArrayGetValueAtIndex(_ a: UnsafeRawPointer?, _ i: Int) -> UnsafeRawPointer?
@_silgen_name("CFDictionaryCreateMutable")
func CFDictionaryCreateMutable(_ alloc: UnsafeRawPointer?, _ cap: Int, _ kcb: UnsafeRawPointer?, _ vcb: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFDictionarySetValue")
func CFDictionarySetValue(_ d: UnsafeRawPointer?, _ k: UnsafeRawPointer?, _ v: UnsafeRawPointer?)
@_silgen_name("CFDictionaryGetValue")
func CFDictionaryGetValue(_ d: UnsafeRawPointer?, _ k: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFDictionaryGetCount")
func CFDictionaryGetCount(_ d: UnsafeRawPointer?) -> Int
@_silgen_name("CFNumberCreate")
func CFNumberCreate(_ alloc: UnsafeRawPointer?, _ kind: Int32, _ v: UnsafeRawPointer?) -> UnsafeRawPointer?
@_silgen_name("CFNumberGetValue")
func CFNumberGetValue(_ n: UnsafeRawPointer?, _ kind: Int32, _ out: UnsafeMutableRawPointer?) -> Bool
@_silgen_name("CFEqual")
func CFEqual(_ a: UnsafeRawPointer?, _ b: UnsafeRawPointer?) -> Bool
@_silgen_name("CFRelease")
func CFRelease(_ p: UnsafeRawPointer?)
@_silgen_name("CFHash")
func CFHash(_ p: UnsafeRawPointer?) -> Int

@main
struct App {
    static func main() {
        let s1 = CFStringCreateWithCString(nil, "hello corefoundation", 0x08000100)
        let s2 = CFStringCreateWithCString(nil, "hello corefoundation", 0x08000100)
        let s3 = CFStringCreateWithCString(nil, "other", 0x08000100)
        print("str=\(String(cString: CFStringGetCStringPtr(s1, 0x08000100)!)) len=\(CFStringGetLength(s1)) eq=\(CFEqual(s1, s2)) ne=\(CFEqual(s1, s3))")

        let arr = CFArrayCreateMutable(nil, 0, nil)
        CFArrayAppendValue(arr, s1)
        CFArrayAppendValue(arr, s3)
        let first = CFArrayGetValueAtIndex(arr, 0)
        print("arr=\(CFArrayGetCount(arr)) first=\(String(cString: CFStringGetCStringPtr(first, 0x08000100)!))")

        let dict = CFDictionaryCreateMutable(nil, 0, nil, nil)
        CFDictionarySetValue(dict, s1, s3)
        let v = CFDictionaryGetValue(dict, s2)
        print("dict=\(CFDictionaryGetCount(dict)) val=\(String(cString: CFStringGetCStringPtr(v, 0x08000100)!))")

        var x: Int64 = 42
        let num = CFNumberCreate(nil, 4, &x)
        var out: Int64 = 0
        _ = CFNumberGetValue(num, 4, &out)
        print("num=\(out) hash=\(CFHash(s1) != 0)")

        CFRelease(arr)
        CFRelease(dict)
        CFRelease(num)
        CFRelease(s1)
        CFRelease(s2)
        CFRelease(s3)
    }
}
