import Foundation

@objc(Widget)
public class Widget: NSObject {
    @objc public var code: Int32 = 3
    @objc public func value() -> Int32 { return 5 }
    public override init() { super.init() }
}

@main
struct App {
    static func main() {
        let w = Widget()
        print("v=\(w.value()) code=\(w.code)")
    }
}
