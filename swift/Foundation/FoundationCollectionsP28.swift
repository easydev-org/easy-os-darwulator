// Apple Foundation value-bridged collection conformances.
extension NSFastEnumerationIterator: IteratorProtocol {}
extension NSIndexSetIterator: IteratorProtocol {}
extension NSDictionary.Iterator: IteratorProtocol {}
extension NSData: RandomAccessCollection {
    public typealias Element = UInt8
    public typealias Index = Int
    public var startIndex: Int { 0 }
    public var endIndex: Int { length() }
    public subscript(i: Int) -> UInt8 { bytes()![i] }
}
extension NSArray: RandomAccessCollection {
    public typealias Element = Any
    public typealias Index = Int
    public var startIndex: Int { 0 }
    public var endIndex: Int { count() }
    public subscript(i: Int) -> Any { objectAt(i) as Any }
}
extension NSDictionary: Collection {
    public func makeIterator() -> NSDictionary.Iterator { fatalError() }
    public typealias Element = (key: Any, value: Any)
    public typealias Index = Int
    public var startIndex: Int { 0 }
    public var endIndex: Int { count() }
    public func index(after i: Int) -> Int { i + 1 }
    public subscript(i: Int) -> (key: Any, value: Any) {
        let k = allKeys().objectAt(i) as Any
        let v = objectForKey(k as! NSString) as Any
        return (key: k, value: v)
    }
}
extension NSSet: Collection {
    public typealias Element = Any
    public typealias Index = Int
    public var startIndex: Int { 0 }
    public var endIndex: Int { count() }
    public func index(after i: Int) -> Int { i + 1 }
    public subscript(i: Int) -> Any { allObjects()[i] }
}
extension NSOrderedSet: RandomAccessCollection {
    public typealias Element = Any
    public typealias Index = Int
    public var startIndex: Int { 0 }
    public var endIndex: Int { count() }
    public subscript(i: Int) -> Any { objectAtIndex(i) as Any }
}
extension NSIndexSet: Collection {
    public typealias Element = Int
    public typealias Index = Int
    public var startIndex: Int { 0 }
    public var endIndex: Int { indexes.count }
    public func index(after i: Int) -> Int { i + 1 }
    public subscript(i: Int) -> Int { indexes[i] }
}
public struct _NSEnumeratorIterator: IteratorProtocol {
    let e: NSEnumerator
    public mutating func next() -> Any? { return e.nextObject() }
}
extension NSEnumerator: Sequence {
    public typealias Element = Any
    public func makeIterator() -> _NSEnumeratorIterator { return _NSEnumeratorIterator(e: self) }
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
