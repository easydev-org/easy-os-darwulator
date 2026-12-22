import Foundation

@objc(KVOModel)
class KVOModel: NSObject {
    var _name: NSString = NSString(utf8String: "init")
    @objc func name() -> NSString { return _name }
    @objc func setName(_ v: NSString) { _name = v }
}

@objc(KVOObserver)
class KVOObserver: NSObject {
    var events: [String] = []
    @objc(observeValueForKeyPath:ofObject:change:context:)
    func observe(_ keyPath: NSString?, of object: NSObject?, change: NSDictionary?, context: UnsafeMutableRawPointer?) {
        let kp = keyPath.map { String(cString: $0.utf8String()!) } ?? "?"
        let kind = (change?.objectForKey(NSString(utf8String: "kind")) as? NSNumber)?.intValue() ?? -1
        events.append("\(kp):kind=\(kind):ctx=\(context != nil ? 1 : 0)")
    }
}

@main
struct KVO {
    static func main() {
        let model = KVOModel()!
        let obs = KVOObserver()!
        let ctx = UnsafeMutableRawPointer(bitPattern: 0x5678)
        model.addObserver(obs, forKeyPath: "name", options: 1, context: ctx)
        let before = (model.value(forKey: "name") as? NSString).map { String(cString: $0.utf8String()!) } ?? "nil"
        model.setValue(NSString(utf8String: "alpha"), forKey: "name")
        let after = (model.value(forKey: "name") as? NSString).map { String(cString: $0.utf8String()!) } ?? "nil"
        print("kvo=before=\(before) after=\(after) events=\(obs.events.joined(separator: ","))")
        model.removeObserver(obs, forKeyPath: "name")
        model.setValue(NSString(utf8String: "beta"), forKey: "name")
        let beta = (model.value(forKey: "name") as? NSString).map { String(cString: $0.utf8String()!) } ?? "nil"
        print("kvo2=value=\(beta) count=\(obs.events.count)")
        print("P12_KVO_DONE")
    }
}
