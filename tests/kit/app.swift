import Foundation
import DarwulatorKit
import ObjCShim

@main
struct App {
    static func main() {
        let b = DWBox(text: "bridge works")
        print("text=\(String(cString: b.text()!)) len=\(b.length()) value=\(b.value)")
        let c = objc_getClass("DWBox")
        let name = c.flatMap { class_getName($0) }.map { String(cString: $0) } ?? "nil"
        print("cls=\(c != nil) name=\(name)")
    }
}
