extension NSFastEnumerationIterator: IteratorProtocol {}
extension NSIndexSetIterator: IteratorProtocol {}
// Apple Foundation value-bridged collection conformances.
extension NSDictionary.Iterator: IteratorProtocol {}
extension NSData: RandomAccessCollection {
    public typealias Element = UInt8
    public typealias Iterator = IndexingIterator<NSData>
    public typealias Index = Int
    public var startIndex: Int { 0 }
    public var endIndex: Int { length }
    public subscript(i: Int) -> UInt8 { bytes()![i] }
}
extension NSArray: RandomAccessCollection {
    public typealias Element = Any
    public typealias ArrayLiteralElement = Any
    public typealias Iterator = NSFastEnumerationIterator
    public typealias Index = Int
    public var startIndex: Int { 0 }
    public var endIndex: Int { count() }
    public func makeIterator() -> NSFastEnumerationIterator { NSFastEnumerationIterator(objects: allObjectsSwift()) }
}
extension NSDictionary: Collection {
    public func makeIterator() -> NSDictionary.Iterator { fatalError() }
    public typealias Element = (key: Any, value: Any)
    public typealias Index = Int
    public var startIndex: Int { 0 }
    public var endIndex: Int { count() }
    public func index(after i: Int) -> Int { i + 1 }
    public subscript(i: Int) -> (key: Any, value: Any) {
        let k = allKeysArray().objectAt(i) as Any
        let v = objectForKey(k as! NSString) as Any
        return (key: k, value: v)
    }
}
extension NSSet: Collection {
    public typealias Element = Any
    public typealias ArrayLiteralElement = Any
    public typealias Iterator = NSFastEnumerationIterator
    public typealias Index = Int
    public var startIndex: Int { 0 }
    public var endIndex: Int { count() }
    public func index(after i: Int) -> Int { i + 1 }
    public subscript(i: Int) -> Any { allObjectsArray()[i] }
    public func makeIterator() -> NSFastEnumerationIterator { NSFastEnumerationIterator(objects: allObjectsArray().allObjectsSwift()) }
}
extension NSOrderedSet: RandomAccessCollection {
    public typealias Element = Any
    public typealias ArrayLiteralElement = Any
    public typealias Iterator = NSFastEnumerationIterator
    public typealias Index = Int
    public var startIndex: Int { 0 }
    public var endIndex: Int { count() }
    public func makeIterator() -> NSFastEnumerationIterator { NSFastEnumerationIterator(objects: items) }
}
extension NSIndexSet: Collection {
    public typealias Element = Int
    public typealias Iterator = NSIndexSetIterator
    public typealias Index = Int
    public var startIndex: Int { 0 }
    public var endIndex: Int { indexes.count }
    public func index(after i: Int) -> Int { i + 1 }
    public subscript(i: Int) -> Int { indexes[i] }
    public func makeIterator() -> NSIndexSetIterator { NSIndexSetIterator(indexes: indexes) }
}
public struct _NSEnumeratorIterator: IteratorProtocol {
    let e: NSEnumerator
    public mutating func next() -> Any? { return e.nextObject() }
}
extension NSEnumerator: Sequence {
    public typealias Element = Any
    public typealias Iterator = NSFastEnumerationIterator
    public func makeIterator() -> NSFastEnumerationIterator { return NSFastEnumerationIterator(objects: items) }
}

extension AttributedString.CharacterView: RandomAccessCollection {
    public typealias Element = Character
    public typealias Index = AttributedString.Index
    public var startIndex: AttributedString.Index { AttributedString.Index(0) }
    public var endIndex: AttributedString.Index { AttributedString.Index(0) }
    public func index(after i: AttributedString.Index) -> AttributedString.Index { AttributedString.Index(i.offset + 1) }
    public func index(before i: AttributedString.Index) -> AttributedString.Index { AttributedString.Index(i.offset - 1) }
    public subscript(i: AttributedString.Index) -> Character { fatalError() }
}
extension AttributedString.UnicodeScalarView: RandomAccessCollection {
    public typealias Element = Unicode.Scalar
    public typealias Index = AttributedString.Index
    public var startIndex: AttributedString.Index { AttributedString.Index(0) }
    public var endIndex: AttributedString.Index { AttributedString.Index(0) }
    public func index(after i: AttributedString.Index) -> AttributedString.Index { AttributedString.Index(i.offset + 1) }
    public func index(before i: AttributedString.Index) -> AttributedString.Index { AttributedString.Index(i.offset - 1) }
    public subscript(i: AttributedString.Index) -> Unicode.Scalar { fatalError() }
}

extension URL {
    public func _bridgeToObjectiveC() -> NSURL { return ns }
    public static func _forceBridgeFromObjectiveC(_ source: NSURL, result: inout URL?) { result = URL(source) }
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSURL, result: inout URL?) -> Bool { result = URL(source); return true }
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSURL?) -> URL { return URL(source ?? NSURL(filePath: "/")) }
}
extension Calendar {
    public func _bridgeToObjectiveC() -> NSCalendar { let c = NSCalendar(identifier: identifier.debugDescription); c.calendar = self; return c }
    public static func _forceBridgeFromObjectiveC(_ source: NSCalendar, result: inout Calendar?) { result = source.calendar }
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSCalendar, result: inout Calendar?) -> Bool { result = source.calendar; return true }
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSCalendar?) -> Calendar { return source?.calendar ?? Calendar(identifier: .gregorian) }
}

extension AttributedString.Runs: RandomAccessCollection {
    public subscript(position: AttributedString.Runs.Index) -> AttributedString.Runs.Run { fatalError() }
    public subscript(bounds: Range<AttributedString.Runs.Index>) -> Slice<AttributedString.Runs> { fatalError() }
}
extension AttributedString.Runs.AttributesSlice1.Iterator: IteratorProtocol {}
extension AttributedString.Runs.AttributesSlice2.Iterator: IteratorProtocol {}
extension AttributedString.Runs.AttributesSlice3.Iterator: IteratorProtocol {}
extension AttributedString.Runs.AttributesSlice4.Iterator: IteratorProtocol {}
extension AttributedString.Runs.AttributesSlice5.Iterator: IteratorProtocol {}
extension AttributedString.Runs.AttributesSlice1: RandomAccessCollection {}
extension AttributedString.Runs.AttributesSlice2: RandomAccessCollection {}
extension AttributedString.Runs.AttributesSlice3: RandomAccessCollection {}
extension AttributedString.Runs.AttributesSlice4: RandomAccessCollection {}
extension AttributedString.Runs.AttributesSlice5: RandomAccessCollection {}
