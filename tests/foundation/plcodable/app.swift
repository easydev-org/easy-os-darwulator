import Foundation
import ObjCShim

struct Inner: Codable, Equatable {
    var title: String
    var n: Int
}
struct Outer: Codable, Equatable {
    var name: String
    var count: Int
    var ratio: Double
    var flag: Bool
    var tags: [String]
    var inner: Inner
    var opt: String?
}
enum Choice: String, Codable { case a, b, c }

@main
struct App {
    static func main() {
        // ---- PropertyListEncoder / PropertyListDecoder (XML + binary) ----
        let v = Outer(name: "widget", count: 7, ratio: 2.5, flag: true, tags: ["x", "y"],
                      inner: Inner(title: "in", n: 3), opt: nil)
        do {
            let enc = PropertyListEncoder()
            enc.outputFormat = .xml
            let xml = try enc.encode(v)
            let s = String(decoding: (0..<xml.count).map { xml.ns.bytes()![$0] }, as: UTF8.self)
            print("plex=\(s.contains("<key>name</key>") ? "xml" : "?") \(s.contains("<string>widget</string>")) \(s.contains("<integer>7</integer>")) \(s.contains("<real>2.5</real>")) \(s.contains("<true/>")) \(s.contains("<string>x</string>"))")
            let dec = PropertyListDecoder()
            let back = try dec.decode(Outer.self, from: xml)
            print("pldec=\(back == v) \(back.name) \(back.count) \(back.ratio) \(back.flag) \(back.tags) \(back.inner.title) \(back.inner.n) opt=\(back.opt == nil)")

            let encBin = PropertyListEncoder()
            encBin.outputFormat = .binary
            let bin = try encBin.encode(v)
            let b0 = bin.ns.bytes()!
            let hdr = String(decoding: (0..<8).map { b0[$0] }, as: UTF8.self)
            let back2 = try dec.decode(Outer.self, from: bin)
            print("plbin=\(hdr) \(back2 == v)")

            // top-level primitives and containers
            let n = try dec.decode(Int.self, from: try enc.encode(42))
            let t = try dec.decode(String.self, from: try enc.encode("hello"))
            let arr = try dec.decode([Int].self, from: try enc.encode([1, 2, 3]))
            let dict = try dec.decode([String: Int].self, from: try enc.encode(["a": 1, "b": 2]))
            print("plprim=\(n) \(t) \(arr) \(dict["a"] ?? -1) \(dict["b"] ?? -1)")
            let ch = try dec.decode(Choice.self, from: try enc.encode(Choice.b))
            print("plenum=\(ch.rawValue)")

            var threw = false
            do { _ = try dec.decode(Outer.self, from: Data(Array("not a plist".utf8))) } catch { threw = true }
            print("plbad=\(threw)")
        } catch { print("plFAIL \(error)") }

        // ---- NSExpression + NSComparisonPredicate + NSBlockPredicate ----
        let d1 = NSDictionary()
        d1.setObject(NSString(utf8String: "apple"), forKey: NSString(utf8String: "name"))
        d1.setNumber(NSString(utf8String: "price"), NSNumber(int64: 10))
        let d2 = NSDictionary()
        d2.setObject(NSString(utf8String: "banana"), forKey: NSString(utf8String: "name"))
        d2.setNumber(NSString(utf8String: "price"), NSNumber(int64: 25))

        let leftKey = NSExpression.expressionForKeyPath(NSString(utf8String: "price"))
        let rightConst = NSExpression.expressionForConstantValue(NSNumber(int64: 15))
        let cp = NSComparisonPredicate.predicate(left: leftKey, right: rightConst, type: .greaterThanOrEqualTo)
        print("cmp1=\(cp.evaluateWithObject(d1)) \(cp.evaluateWithObject(d2)) \(NSComparisonPredicate.predicate(left: leftKey, right: rightConst, type: .lessThan).evaluateWithObject(d1)) \(cp.comparisonPredicateOperatorType())")

        let nk = NSExpression.expressionForKeyPath(NSString(utf8String: "name"))
        let abc = NSExpression.expressionForConstantValue(NSString(utf8String: "ap"))
        let bp = NSComparisonPredicate.predicate(left: nk, right: abc, type: .beginsWith)
        print("cmp2=\(bp.evaluateWithObject(d1)) \(bp.evaluateWithObject(d2))")

        // functions: add:to:, count:, uppercase:
        let pExpr = NSExpression.expressionForKeyPath(NSString(utf8String: "price"))
        let add = NSExpression.expressionForFunction(NSString(utf8String: "add:to:"), arguments: {
            let a = NSArray(); a.addObject(pExpr); a.addObject(rightConst); return a
        }())
        let addCp = NSComparisonPredicate.predicate(left: add, right: NSExpression.expressionForConstantValue(NSNumber(int64: 40)), type: .equalTo)
        print("func1=\(addCp.evaluateWithObject(d2)) \(add.evaluate(with: d2)?.className() != nil)")

        // block predicate
        let blk = NSBlockPredicate.blockPredicateWithBlock { obj in
            guard let o = obj, let dd = o as? NSDictionary else { return 0 }
            let v = dd.numberForKey(NSString(utf8String: "price"))?.intValue() ?? 0
            return v > 20 ? 1 : 0
        }
        print("blk=\(blk.evaluateWithObject(d1)) \(blk.evaluateWithObject(d2))")

        // combined with compound predicate
        let comp = NSCompoundPredicate.andPredicateWithSubpredicates({
            let a = NSArray(); a.addObject(cp); a.addObject(bp); return a
        }())
        print("comp=\(comp.evaluateWithObject(d1)) \(comp.evaluateWithObject(d2))")

        // ---- IntegerFormatStyle / FloatingPointFormatStyle ----
        let istyle = IntegerFormatStyle().grouping(true)
        print("ifmt=\(istyle.format(1234567)) \(istyle.format(-42)) \(istyle.format(0)) \(istyle.locale(Locale(identifier: "de_DE")).format(9876543))")
        print("ifmt2=\(Int(1234).formatted(istyle)) \((1234567 as Int64).formatted())")
        let fstyle = FloatingPointFormatStyle().grouping(true).precision(.fractionLength(min: 0, max: 2))
        print("ffmt=\(fstyle.format(1234.5)) \(fstyle.format(12.345)) \(fstyle.format(-0.5)) \(fstyle.format(1000.0))")
        print("ffmt2=\(fstyle.locale(Locale(identifier: "de_DE")).format(1234.5)) \(Double(2.5).formatted())")
    }
}
