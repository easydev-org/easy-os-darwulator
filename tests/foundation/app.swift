import Foundation
import DarwulatorFoundation
import ObjCShim

@objc(AppThing)
public class AppThing: NSObject {
    @objc public func answer() -> Int32 { return 42 }
    public override init() { super.init() }
}

func iv(_ sel: String, _ obj: AnyObject) -> Int {
    return sel.withCString { s in
        Int(bitPattern: dw_objc_msg0(Unmanaged.passUnretained(obj).toOpaque(), s))
    }
}

@main
struct App {
    static func main() {
        let t = AppThing()
        print("app=\(t.answer())")
        let s = DNString(utf8String: "via foundation module")
        print("s=\(String(cString: s.utf8String()!)) len=\(iv("length", s))")
        let c = objc_getClass("AppThing")
        print("class=\(c.flatMap { class_getName($0) }.map { String(cString: $0) } ?? "nil")")
    }
}
