@_silgen_name("dw_cf_add_timer")
func dw_cf_add_timer(_ secs: Double, _ callout: UnsafeRawPointer?, _ info: UnsafeMutableRawPointer?)
@_silgen_name("CFRunLoopRunInMode")
func CFRunLoopRunInMode(_ mode: UnsafeRawPointer?, _ seconds: Double, _ after: UInt8) -> Int32
@_silgen_name("CFAbsoluteTimeGetCurrent")
func CFAbsoluteTimeGetCurrent() -> Double
@_silgen_name("CFNotificationCenterGetLocalCenter")
func CFNotificationCenterGetLocalCenter() -> UnsafeRawPointer?
@_silgen_name("CFNotificationCenterAddObserver")
func CFNotificationCenterAddObserver(_ c: UnsafeRawPointer?, _ o: UnsafeRawPointer?, _ cb: UnsafeRawPointer?, _ n: UnsafeRawPointer?, _ obj: UnsafeRawPointer?, _ s: UInt32)
@_silgen_name("CFNotificationCenterPostNotification")
func CFNotificationCenterPostNotification(_ c: UnsafeRawPointer?, _ n: UnsafeRawPointer?, _ obj: UnsafeRawPointer?, _ info: UnsafeRawPointer?, _ deliver: UInt8)
@_silgen_name("CFStringCreateWithCString")
func CFStringCreateWithCString(_ a: UnsafeRawPointer?, _ s: UnsafePointer<CChar>, _ e: UInt32) -> UnsafeRawPointer?
@_silgen_name("CFStringGetCStringPtr")
func CFStringGetCStringPtr(_ s: UnsafeRawPointer?, _ e: UInt32) -> UnsafePointer<CChar>?

var fired = 0
func timerFire(_ timer: UnsafeMutableRawPointer?, _ info: UnsafeMutableRawPointer?) {
    fired += 1
}

var noteCount = 0
var lastName = ""
func noteFire(_ center: UnsafeRawPointer?, _ observer: UnsafeMutableRawPointer?, _ name: UnsafeRawPointer?, _ obj: UnsafeRawPointer?, _ info: UnsafeRawPointer?) {
    noteCount += 1
    if let n = name, let cs = CFStringGetCStringPtr(n, 0x08000100) {
        lastName = String(cString: cs)
    }
}

@main
struct App {
    static func main() {
        let t0 = CFAbsoluteTimeGetCurrent()
        print("time_ok=\(t0 > 0)")
        let cb: @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Void = timerFire
        dw_cf_add_timer(0.05, unsafeBitCast(cb, to: UnsafeRawPointer.self), nil)
        _ = CFRunLoopRunInMode(nil, 0.5, 1)
        print("timer_fired=\(fired)")

        let center = CFNotificationCenterGetLocalCenter()
        let obsCb: @convention(c) (UnsafeRawPointer?, UnsafeMutableRawPointer?, UnsafeRawPointer?, UnsafeRawPointer?, UnsafeRawPointer?) -> Void = noteFire
        CFNotificationCenterAddObserver(center, nil, unsafeBitCast(obsCb, to: UnsafeRawPointer.self), nil, nil, 0)
        let n = CFStringCreateWithCString(nil, "com.example.ping", 0x08000100)
        CFNotificationCenterPostNotification(center, n, nil, nil, 1)
        print("note=\(noteCount) name=\(lastName)")
    }
}
