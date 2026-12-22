@_silgen_name("CFStringCreateWithCString")
func CFStringCreateWithCString(_ a: UnsafeRawPointer?, _ s: UnsafePointer<CChar>, _ e: UInt32) -> UnsafeRawPointer?
@_silgen_name("CFStringCreateWithFormatAndArguments")
func CFStringCreateWithFormatAndArguments(_ a: UnsafeRawPointer?, _ o: UnsafeRawPointer?, _ fmt: UnsafeRawPointer?, _ args: CVaListPointer) -> UnsafeRawPointer?
@_silgen_name("CFStringAppendFormatAndArguments")
func CFStringAppendFormatAndArguments(_ s: UnsafeRawPointer?, _ o: UnsafeRawPointer?, _ fmt: UnsafeRawPointer?, _ args: CVaListPointer)
@_silgen_name("CFStringGetCStringPtr")
func CFStringGetCStringPtr(_ s: UnsafeRawPointer?, _ e: UInt32) -> UnsafePointer<CChar>?
@_silgen_name("CFStringCreateMutable")
func CFStringCreateMutable(_ a: UnsafeRawPointer?, _ c: Int) -> UnsafeRawPointer?
@_silgen_name("CFRelease")
func CFRelease(_ p: UnsafeRawPointer?)

func cs(_ s: UnsafeRawPointer?) -> String {
    guard let s, let p = CFStringGetCStringPtr(s, 0x08000100) else { return "nil" }
    return String(cString: p)
}

@main
struct App {
    static func main() {
        let f = CFStringCreateWithCString(nil, "int=%d hex=%x", 0x08000100)
        let s = withVaList([42, 255] as [CVarArg]) { ap in
            CFStringCreateWithFormatAndArguments(nil, nil, f, ap)
        }
        print("fmt=\(cs(s))")
        let m = CFStringCreateMutable(nil, 0)
        withVaList([7, 16] as [CVarArg]) { ap in
            CFStringAppendFormatAndArguments(m, nil, f, ap)
        }
        print("app=\(cs(m))")
        CFRelease(s); CFRelease(m); CFRelease(f)
    }
}
