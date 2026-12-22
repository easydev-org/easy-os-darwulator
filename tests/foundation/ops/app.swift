import Foundation
import ObjCShim

@_silgen_name("strdup")
func dw_strdup(_ s: UnsafePointer<CChar>) -> UnsafeMutablePointer<CChar>?

@main
struct App {
    static func main() {
        // ---- NSOperationQueue: queued blocks run on runPending ----
        let q = NSOperationQueue()
        var log: [Int] = []
        q.addOperation { log.append(1) }
        q.addOperation { log.append(2) }
        q.addOperation { log.append(3) }
        let before = q.operationCount()
        let ran = q.runPending()
        print("opq=\(before) \(ran) \(log) \(q.operationCount()) name=\(String(cString: q.name()!))")
        q.setName("worker")
        q.setSuspended(1)
        q.addOperation { log.append(9) }
        let r2 = q.runPending()
        q.setSuspended(0)
        let r3 = q.runPending()
        print("opq2=\(r2) \(r3) \(log) \(String(cString: q.name()!))")

        // ---- NSError extras ----
        let ui = NSDictionary()
        ui.setString(NSString(utf8String: "NSLocalizedDescription"), NSString(utf8String: "boom"))
        ui.setString(NSString(utf8String: "NSLocalizedRecoverySuggestion"), NSString(utf8String: "try again"))
        ui.setString(NSString(utf8String: "NSUnderlyingErrorDomain"), NSString(utf8String: "Inner"))
        ui.setNumber(NSString(utf8String: "NSUnderlyingErrorCode"), NSNumber(int64: 7))
        let e = NSError(domain: "Outer", code: 5, userInfo: ui)
        let under = e.underlyingError()!
        print("err=\(String(cString: e.localizedDescription().utf8String()!)) rec=\(String(cString: e.localizedRecoverySuggestion()!.utf8String()!)) under=\(String(cString: under.errorDomain()!)):\(under.errorCode())")

        // ---- NSFileManager error-out variants ----
        let fm = NSFileManager.defaultManager()
        let base = "/tmp/dw_ops_err"
        _ = fm.removeItem(atPath: UnsafePointer(dw_strdup(base)!))
        var err: UnsafeRawPointer? = nil
        let rmMissing = fm.removeItem(atPath: UnsafePointer(dw_strdup(base + "/nope")!), error: &err)
        let e1 = err.map { Unmanaged<NSError>.fromOpaque($0).takeUnretainedValue() }
        print("fmrm=\(rmMissing) \(String(cString: e1!.errorDomain()!)):\(e1!.errorCode())")
        err = nil
        let mk = fm.createDirectory(atPath: UnsafePointer(dw_strdup(base)!), withIntermediateDirectories: 1, attributes: nil, error: &err)
        err = nil
        let mkAgain = fm.createDirectory(atPath: UnsafePointer(dw_strdup(base)!), withIntermediateDirectories: 0, attributes: nil, error: &err)
        let e2 = err.map { Unmanaged<NSError>.fromOpaque($0).takeUnretainedValue() }
        print("fmmk=\(mk) again=\(mkAgain) \(String(cString: e2!.errorDomain()!)):\(e2!.errorCode())")
        err = nil
        let f = base + "/a.txt"
        _ = NSString(utf8String: "data").writeToFile(UnsafePointer(dw_strdup(f)!))
        let cp = fm.copyItem(atPath: UnsafePointer(dw_strdup(f)!), toPath: UnsafePointer(dw_strdup(base + "/b.txt")!), error: &err)
        let cpMissing = fm.copyItem(atPath: UnsafePointer(dw_strdup(base + "/zz")!), toPath: UnsafePointer(dw_strdup(base + "/y")!), error: &err)
        let e3 = err.map { Unmanaged<NSError>.fromOpaque($0).takeUnretainedValue() }
        print("fmcp=\(cp) missing=\(cpMissing) \(String(cString: e3!.errorDomain()!)):\(e3!.errorCode())")
        err = nil
        let mv = fm.moveItem(atPath: UnsafePointer(dw_strdup(base + "/b.txt")!), toPath: UnsafePointer(dw_strdup(base + "/c.txt")!), error: &err)
        let list = fm.contentsOfDirectory(atPath: UnsafePointer(dw_strdup(base)!), error: &err)!
        print("fmmv=\(mv) list=\(list.count()) \(String(cString: list.stringAt(0)!.utf8String()!))")
        err = nil
        let notDir = fm.contentsOfDirectory(atPath: UnsafePointer(dw_strdup(f)!), error: &err)
        let e4 = err.map { Unmanaged<NSError>.fromOpaque($0).takeUnretainedValue() }
        print("fmnotdir=\(notDir == nil) \(String(cString: e4!.errorDomain()!)):\(e4!.errorCode())")
        _ = fm.removeItem(atPath: UnsafePointer(dw_strdup(base)!))
    }
}
