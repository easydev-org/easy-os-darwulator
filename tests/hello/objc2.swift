import Foundation

@objc(MyThing)
public class MyThing: NSObject {
    @objc public func ping() -> Int32 { return 7 }
    @objc public func add(_ a: Int32, _ b: Int32) -> Int32 { return a + b }
    public override init() { super.init() }
}

@objc(MyProto)
public protocol MyProto {
    @objc optional func opt() -> Int32
    @objc func req() -> Int32
}

@objc(MyImpl)
public class MyImpl: NSObject, MyProto {
    @objc public func req() -> Int32 { return 42 }
    public override init() { super.init() }
}

@main
struct App {
    static func main() {
        let t = MyThing()
        print("ping=\(t.ping()) add=\(t.add(20, 22))")
        let i = MyImpl()
        let p: MyProto = i
        print("req=\(p.req())")
    }
}
