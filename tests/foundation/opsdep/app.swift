import Foundation
import ObjCShim

@main
struct App {
    static func main() {
        // ---- NSOperation dependencies ----
        var order: [String] = []
        let a = NSBlockOperation.blockOperationWithBlock { order.append("A") }
        let b = NSBlockOperation.blockOperationWithBlock { order.append("B") }
        let c = NSBlockOperation.blockOperationWithBlock { order.append("C") }
        b.addDependency(a)
        c.addDependency(b)
        print("dep1=\(a.isReady()) \(b.isReady()) \(c.isReady()) \(b.dependencyCount())")
        let q = NSOperationQueue()
        q.addOperationObjC(c)   // added before dependencies
        q.addOperationObjC(b)
        q.addOperationObjC(a)
        let ran = q.runPending()
        print("dep2=\(order) ran=\(ran) count=\(q.operationCount()) fin=\(a.isFinished()) \(b.isFinished()) \(c.isFinished())")
        // dependency removal
        let d = NSBlockOperation.blockOperationWithBlock { order.append("D") }
        let e = NSBlockOperation.blockOperationWithBlock { order.append("E") }
        d.addDependency(e)
        print("dep3=\(d.isReady())")
        d.removeDependency(e)
        print("dep4=\(d.isReady()) \(d.dependencyCount())")
        d.start()
        print("dep5=\(order)")
        // cancelled dependency / waitUntilFinished
        let f = NSBlockOperation.blockOperationWithBlock { order.append("F") }
        let g = NSBlockOperation.blockOperationWithBlock { order.append("G") }
        g.addDependency(f)
        _ = g.waitUntilFinished()
        print("dep6=\(order) f=\(f.isFinished()) g=\(g.isFinished())")
        // quality of service / priority roundtrip
        f.setQueuePriority(4)
        f.setQualityOfService(17)
        f.setThreadPriority(0.25)
        print("dep7=\(f.queuePriorityValue()) \(f.qualityOfServiceValue()) \(f.threadPriorityValue())")
        // cancelled op is skipped by the queue
        let h = NSBlockOperation.blockOperationWithBlock { order.append("H") }
        h.cancel()
        let q2 = NSOperationQueue()
        q2.addOperationObjC(h)
        let r2 = q2.runPending()
        print("dep8=\(r2) \(order) cancelled=\(h.isCancelled())")

        // ---- binary plist (bplist00) ----
        let pl = NSDictionary()
        pl.setString(NSString(utf8String: "name"), NSString(utf8String: "darwulator"))
        pl.setNumber(NSString(utf8String: "version"), NSNumber(int64: 7))
        pl.setNumber(NSString(utf8String: "neg"), NSNumber(int64: -42))
        pl.setObject(NSNumber(double: 2.5), forKey: NSString(utf8String: "real"))
        pl.setObject(NSData(bytes: [1, 2, 3, 250], count: 4), forKey: NSString(utf8String: "blob"))
        let arr = NSArray()
        arr.addString(NSString(utf8String: "x"))
        arr.addString(NSString(utf8String: "héllo"))
        arr.addNumber(NSNumber(int64: 9))
        pl.setObject(arr, forKey: NSString(utf8String: "list"))
        let bin = NSPropertyListSerialization.dataWithPropertyList(pl, format: 200, options: 0)!
        let binb = bin.bytes()!
        let magic = (0..<8).map { Character(UnicodeScalar(binb[$0])) }
        print("bplist1=\(bin.length() > 40) \(String(magic))")
        var fmt = 0
        let root = NSPropertyListSerialization.propertyList(with: bin, options: 0, format: &fmt, error: nil) as! NSDictionary
        print("bplist2=\(fmt) \(String(cString: root.stringForKey(NSString(utf8String: "name"))!.utf8String()!)) \(root.numberForKey(NSString(utf8String: "version"))!.intValue()) \(root.numberForKey(NSString(utf8String: "neg"))!.intValue()) \(root.numberForKey(NSString(utf8String: "real"))!.doubleValue())")
        let blob = root.objectForKey(NSString(utf8String: "blob")) as! NSData
        let bb = blob.bytes()!
        print("bplist3=\(blob.length()) \(bb[0]) \(bb[3]) \(root.objectForKey(NSString(utf8String: "list"))!.className().utf8String().map { String(cString: $0) } ?? "?")")
        let lista = root.objectForKey(NSString(utf8String: "list")) as! NSArray
        print("bplist4=\(lista.count()) \(String(cString: lista.stringAt(0)!.utf8String()!)) \(String(cString: lista.stringAt(1)!.utf8String()!)) \(lista.numberAt(2)!.intValue())")
        // roundtrip: binary from XML input and XML from binary input
        let xml = NSPropertyListSerialization.dataWithPropertyList(pl, format: 100, options: 0)!
        let fromXml = NSPropertyListSerialization.propertyList(with: bin, options: 0, format: nil, error: nil) as! NSDictionary
        let fromBinToXml = NSPropertyListSerialization.dataWithPropertyList(fromXml, format: 100, options: 0)!
        let xb = fromBinToXml.bytes()!
        let xmlHead = String(decoding: (0..<min(5, fromBinToXml.length())).map { xb[$0] }, as: UTF8.self)
        print("bplist5=\(xml.length() > 100) \(xmlHead) \(fromBinToXml.length() > 100)")
        // corrupt binary plist returns nil + error
        var err: UnsafeRawPointer? = nil
        let badBin = NSData(bytes: [0x62, 0x70, 0x6c, 0x69, 0x73, 0x74, 0x30, 0x30, 0, 0, 0], count: 11)
        let badRes = NSPropertyListSerialization.propertyList(with: badBin, options: 0, format: nil, error: &err)
        print("bplist6=\(badRes == nil) \(err != nil)")

        // ---- NSKeyedArchiver now emits binary plist ----
        let s = NSString(utf8String: "arch")
        let arch = NSKeyedArchiver.archivedDataWithRootObject(s)
        let ab = arch.bytes()!
        print("archbin=\(String(decoding: (0..<8).map { ab[$0] }, as: UTF8.self)) >40=\(arch.length() > 40)")
        let un = NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(arch) as! NSString
        print("archbin2=\(String(cString: un.utf8String()!))")
    }
}
