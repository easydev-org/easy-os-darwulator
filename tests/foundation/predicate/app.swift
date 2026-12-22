import Foundation
import ObjCShim

@main
struct App {
    static func main() {
        // ---- NSPredicate ----
        func mk(_ name: String, _ age: Int, _ city: String) -> NSDictionary {
            let d = NSDictionary()
            d.setString(NSString(utf8String: "name"), NSString(utf8String: name))
            d.setNumber(NSString(utf8String: "age"), NSNumber(int64: Int64(age)))
            d.setString(NSString(utf8String: "city"), NSString(utf8String: city))
            return d
        }
        let alice = mk("alice", 30, "Paris")
        let bob = mk("Bob", 17, "London")
        let carol = mk("carol", 42, "paris")
        let p1 = NSPredicate.predicate("age >= 18", [])
        print("p1=\(p1.evaluateWithObject(alice)) \(p1.evaluateWithObject(bob))")
        let p2 = NSPredicate.predicate("age >= %@ AND city == %@", [18, "Paris"])
        print("p2=\(p2.evaluateWithObject(alice)) \(p2.evaluateWithObject(bob)) \(p2.evaluateWithObject(carol))")
        let p3 = NSPredicate.predicate("name CONTAINS[c] 'AR'", [])
        print("p3=\(p3.evaluateWithObject(alice)) \(p3.evaluateWithObject(bob)) \(p3.evaluateWithObject(carol))")
        let p4 = NSPredicate.predicate("name BEGINSWITH 'a' OR age < 18", [])
        print("p4=\(p4.evaluateWithObject(alice)) \(p4.evaluateWithObject(bob)) \(p4.evaluateWithObject(carol))")
        let p5 = NSPredicate.predicate("NOT (age BETWEEN {20, 40})", [])
        print("p5=\(p5.evaluateWithObject(alice)) \(p5.evaluateWithObject(bob)) \(p5.evaluateWithObject(carol))")
        let p6 = NSPredicate.predicate("city IN {'Paris', 'Rome'}", [])
        print("p6=\(p6.evaluateWithObject(alice)) \(p6.evaluateWithObject(bob))")
        let p7 = NSPredicate.predicate("name LIKE[c] 'b*'", [])
        print("p7=\(p7.evaluateWithObject(bob)) \(p7.evaluateWithObject(alice))")
        let p8 = NSPredicate.predicate("age > 18 AND name != 'bob'", [])
        print("p8=\(p8.evaluateWithObject(alice)) \(p8.evaluateWithObject(bob))")
        // compound
        let a1 = NSPredicate.predicate("age > 20", [])
        let a2 = NSPredicate.predicate("city == 'London'", [])
        let arr = NSArray()
        arr.addObject(a1)
        arr.addObject(a2)
        let anyP = NSCompoundPredicate.orPredicateWithSubpredicates(arr)
        let notP = NSCompoundPredicate.notPredicateWithSubpredicate(a2)
        print("pc=\(anyP.evaluateWithObject(alice)) \(anyP.evaluateWithObject(bob)) \(notP.evaluateWithObject(alice)) \(notP.evaluateWithObject(bob))")
        // string functions
        print("p8b=done")
        let p9 = NSPredicate.predicate("length(name) == 5 AND lowercase(name) == 'alice'", [])
        print("p9=\(p9.evaluateWithObject(alice)) \(p9.evaluateWithObject(bob))")
        // format string + format accessor
        let p10 = NSPredicate.predicate("age == %@", [42])
        print("p10=\(p10.evaluateWithObject(carol)) fmt=\(String(cString: p10.predicateFormat().utf8String()!))")

        // ---- NSOperation / NSBlockOperation ----
        var order: [Int] = []
        let op1 = NSBlockOperation.blockOperationWithBlock { order.append(1) }
        let op2 = NSBlockOperation.blockOperationWithBlock { order.append(2) }
        op1.addExecutionBlock { order.append(11) }
        let q = NSOperationQueue()
        q.addOperationObjC(op1)
        q.addOperationObjC(op2)
        let ran = q.runPending()
        print("nop=\(ran) \(order) \(op1.isFinished()) \(op2.isFinished()) \(op1.executionBlockCount())")
        let op3 = NSBlockOperation.blockOperationWithBlock { order.append(3) }
        op3.cancel()
        op3.start()
        print("nopc=\(order) \(op3.isCancelled()) \(op3.isFinished())")

        // ---- NSLocale ----
        let loc = NSLocale.localeWithLocaleIdentifier("fr_FR")
        print("nsloc=\(String(cString: loc.localeIdentifier().utf8String()!)) \(String(cString: loc.languageCode().utf8String()!)) \(String(cString: loc.regionCode().utf8String()!))")

        // ---- NSNumberFormatter localization ----
        let nf = NSNumberFormatter()
        nf.setUsesGroupingSeparator(1)
        print("nf1=\(String(cString: nf.stringFromInt(1234567).utf8String()!))")
        nf.setLocaleIdentifier("de_DE")
        print("nf2=\(String(cString: nf.stringFromInt(1234567).utf8String()!))")
        nf.setLocaleIdentifier("fr_FR")
        print("nf3=\(String(cString: nf.stringFromInt(1234567).utf8String()!))")
        nf.setLocaleIdentifier("en_US")
        nf.setNumberStyle(2)
        print("nf4=\(String(cString: nf.stringFromInt(1234).utf8String()!))")
        nf.setLocaleIdentifier("de_DE")
        nf.setCurrencyCode("EUR")
        print("nf5=\(String(cString: nf.stringFromInt(1234).utf8String()!))")
        nf.setLocaleIdentifier("en_US")
        nf.setNumberStyle(3)
        print("nf6=\(String(cString: nf.stringFromDouble(0.125).utf8String()!))")
        nf.setNumberStyle(1)
        nf.setMaximumFractionDigits(2)
        print("nf7=\(String(cString: nf.stringFromDouble(3.14159).utf8String()!))")
        let back = nf.numberFromString(NSString(utf8String: "1,234.5"))
        print("nf8=\(back?.doubleValue() ?? -1)")
        nf.setLocaleIdentifier("de_DE")
        let back2 = nf.numberFromString(NSString(utf8String: "1.234,5"))
        print("nf9=\(back2?.doubleValue() ?? -1)")
    }
}
