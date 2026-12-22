import Foundation
import ObjCShim

@_silgen_name("dw_dnstring_new")
func dw_dnstring_new(_ s: UnsafePointer<CChar>) -> UnsafeMutableRawPointer
@_silgen_name("dw_dnstring_cstr")
func dw_dnstring_cstr(_ p: UnsafeMutableRawPointer) -> UnsafePointer<CChar>?
@_silgen_name("dw_objc_msg0")
func dw_objc_msg0(_ obj: UnsafeMutableRawPointer?, _ sel: UnsafePointer<CChar>?) -> UnsafeMutableRawPointer?

@main
struct App {
    static func main() {
        let p = dw_dnstring_new("foundation string")
        print("s=\(String(cString: dw_dnstring_cstr(p)!))")
        let n: Int = "length".withCString { sel in
            Int(bitPattern: dw_objc_msg0(p, sel))
        }
        print("len=\(n)")
        let c = objc_getClass("DNString")
        let name = c.flatMap { class_getName($0) }.map { String(cString: $0) } ?? "nil"
        print("class=\(name) isNSObjectSub=\(c != nil)")
    }
}
