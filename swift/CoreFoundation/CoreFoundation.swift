// Minimal Swift `CoreFoundation` module (the Swift overlay part): the _CFObject
// protocol that Foundation's CF types conform to, with Hashable helpers.
// Apple-SDK clients (Sparkle/Rectangle) bind these protocol symbols.

public protocol _CFObject: Hashable {
    // Swift overlay requirement: the CFTypeRef identity used for equality/hash.
    var _cfObjectHashValue: Int { get }
}

extension _CFObject {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        return lhs._cfObjectHashValue == rhs._cfObjectHashValue
    }
    public func hash(into hasher: inout Hasher) {
        hasher.combine(_cfObjectHashValue)
    }
    public var hashValue: Int { return _cfObjectHashValue }
}
