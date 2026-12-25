// =====================================================================
// Combine — Apple-ABI-compatible reimplementation (P27.4/P27.5).
// Core protocols and concrete types: Cancellable/Subscription/Subscriber/
// Publisher/Subject, AnyCancellable/AnySubscriber/AnyPublisher, Just/Empty/
// Fail/Future/Deferred/Record, @Published and ObservableObject, Async
// Publishers, ConnectablePublisher, TopLevelDecoder/Encoder.
// The operator publisher types live in CombinePublishers.swift; operator
// implementations in CombineOps.swift; schedulers in CombineSched.swift.
// =====================================================================

public protocol Cancellable {
    func cancel()
}

extension Cancellable {
    public func store<C: RangeReplaceableCollection>(in collection: inout C) where C.Element == AnyCancellable {
        collection.append(AnyCancellable(self))
    }
    public func store(in set: inout Set<AnyCancellable>) {
        set.insert(AnyCancellable(self))
    }
}

/// Apple-ABI `CombineIdentifier` (1-word struct wrapping a per-instance id).
public struct CombineIdentifier: Hashable, CustomStringConvertible {
    @usableFromInline internal let rawValue: UInt64
    public init() {
        self.rawValue = _dwNextCombineIdentifier()
    }
    public init(_ obj: AnyObject) {
        self.rawValue = UInt64(UInt(bitPattern: ObjectIdentifier(obj)))
    }
    public var description: String { return "0x\(String(rawValue, radix: 16))" }
    public func hash(into hasher: inout Hasher) { hasher.combine(rawValue) }
    public static func == (a: CombineIdentifier, b: CombineIdentifier) -> Bool { return a.rawValue == b.rawValue }
    public var hashValue: Int { return rawValue.hashValue }
}

private var _dwCombineIDCounter: UInt64 = 0
private func _dwNextCombineIdentifier() -> UInt64 {
    _dwCombineIDCounter &+= 1
    return _dwCombineIDCounter
}

/// Apple-ABI protocol requirement for subscribers/subscriptions.
public protocol CustomCombineIdentifierConvertible {
    var combineIdentifier: CombineIdentifier { get }
}

extension CustomCombineIdentifierConvertible where Self: AnyObject {
    public var combineIdentifier: CombineIdentifier { return CombineIdentifier(self) }
}

public final class AnyCancellable: Cancellable, Hashable {
    private var cancelBody: (() -> Void)?
    public init(_ cancel: @escaping () -> Void) { self.cancelBody = cancel }
    public init<C: Cancellable>(_ canceller: C) { self.cancelBody = { canceller.cancel() } }
    public final func cancel() {
        cancelBody?()
        cancelBody = nil
    }
    public static func == (lhs: AnyCancellable, rhs: AnyCancellable) -> Bool { return lhs === rhs }
    public final func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }
    public final var hashValue: Int { return ObjectIdentifier(self).hashValue }
    public final func store<C: RangeReplaceableCollection>(in collection: inout C) where C.Element == AnyCancellable {
        collection.append(self)
    }
    public final func store(in set: inout Set<AnyCancellable>) { set.insert(self) }
    deinit { cancel() }
}

public protocol Subscription: Cancellable, CustomCombineIdentifierConvertible {
    func request(_ demand: Subscribers.Demand)
}

public enum Subscribers {
    /// Apple-ABI `Subscribers.Demand`: @frozen, stores a UInt rawValue.
    @frozen public struct Demand: Equatable, Comparable, Hashable, Codable, CustomStringConvertible {
        @usableFromInline internal let rawValue: UInt
        @inline(__always) @inlinable internal init(rawValue: UInt) {
            self.rawValue = Swift.min(UInt(Int.max) + 1, rawValue)
        }
        public init(_ value: Int) { self.rawValue = UInt(Swift.max(0, value)) }
        public static let unlimited = Demand(rawValue: UInt(Int.max) + 1)
        public static let none = Demand(rawValue: 0)
        @inline(__always) @inlinable public static func max(_ value: Int) -> Demand {
            precondition(value >= 0)
            return Demand(rawValue: UInt(value))
        }
        public var max: Int? {
            if self == .unlimited { return nil }
            return Int(rawValue)
        }
        public var description: String {
            if self == .unlimited { return "unlimited" }
            return "\(rawValue)"
        }
        @inline(__always) @inlinable public static func + (lhs: Demand, rhs: Demand) -> Demand {
            if lhs == .unlimited { return .unlimited }
            if rhs == .unlimited { return .unlimited }
            let r = Int(lhs.rawValue).addingReportingOverflow(Int(rhs.rawValue))
            if r.overflow { return .unlimited }
            return .max(r.partialValue)
        }
        @inline(__always) @inlinable public static func += (lhs: inout Demand, rhs: Demand) {
            if lhs == .unlimited { return }
            lhs = lhs + rhs
        }
        @inline(__always) @inlinable public static func + (lhs: Demand, rhs: Int) -> Demand {
            if lhs == .unlimited { return .unlimited }
            let r = Int(lhs.rawValue).addingReportingOverflow(rhs)
            if r.overflow { return .unlimited }
            return .max(r.partialValue)
        }
        @inline(__always) @inlinable public static func += (lhs: inout Demand, rhs: Int) { lhs = lhs + rhs }
        public static func * (lhs: Demand, rhs: Int) -> Demand {
            if lhs == .unlimited { return .unlimited }
            let r = Int(lhs.rawValue).multipliedReportingOverflow(by: rhs)
            if r.overflow { return .unlimited }
            return .max(r.partialValue)
        }
        @inline(__always) @inlinable public static func *= (lhs: inout Demand, rhs: Int) { lhs = lhs * rhs }
        @inline(__always) @inlinable public static func - (lhs: Demand, rhs: Demand) -> Demand {
            if lhs == .unlimited { return .unlimited }
            if rhs == .unlimited { return .none }
            let r = Int(lhs.rawValue).subtractingReportingOverflow(Int(rhs.rawValue))
            if r.overflow { return .max(0) }
            return .max(r.partialValue)
        }
        @inline(__always) @inlinable public static func -= (lhs: inout Demand, rhs: Demand) { lhs = lhs - rhs }
        @inline(__always) @inlinable public static func - (lhs: Demand, rhs: Int) -> Demand {
            if lhs == .unlimited { return .unlimited }
            let r = Int(lhs.rawValue).subtractingReportingOverflow(rhs)
            if r.overflow { return .max(0) }
            return .max(r.partialValue)
        }
        @inline(__always) @inlinable public static func -= (lhs: inout Demand, rhs: Int) {
            if lhs == .unlimited { return }
            lhs = lhs - rhs
        }
        @inline(__always) @inlinable public static func > (lhs: Demand, rhs: Int) -> Bool {
            if lhs == .unlimited { return true }
            return Int(lhs.rawValue) > rhs
        }
        @inline(__always) @inlinable public static func >= (lhs: Demand, rhs: Int) -> Bool {
            if lhs == .unlimited { return true }
            return Int(lhs.rawValue) >= rhs
        }
        @inline(__always) @inlinable public static func > (lhs: Int, rhs: Demand) -> Bool {
            if rhs == .unlimited { return false }
            return lhs > Int(rhs.rawValue)
        }
        @inline(__always) @inlinable public static func >= (lhs: Int, rhs: Demand) -> Bool {
            if rhs == .unlimited { return false }
            return lhs >= Int(rhs.rawValue)
        }
        @inline(__always) @inlinable public static func < (lhs: Demand, rhs: Int) -> Bool {
            if lhs == .unlimited { return false }
            return Int(lhs.rawValue) < rhs
        }
        @inline(__always) @inlinable public static func < (lhs: Int, rhs: Demand) -> Bool {
            if rhs == .unlimited { return true }
            return lhs < Int(rhs.rawValue)
        }
        @inline(__always) @inlinable public static func <= (lhs: Demand, rhs: Int) -> Bool {
            if lhs == .unlimited { return false }
            return Int(lhs.rawValue) <= rhs
        }
        @inline(__always) @inlinable public static func <= (lhs: Int, rhs: Demand) -> Bool {
            if rhs == .unlimited { return true }
            return lhs <= Int(rhs.rawValue)
        }
        @inline(__always) @inlinable public static func < (lhs: Demand, rhs: Demand) -> Bool {
            if lhs == .unlimited { return false }
            if rhs == .unlimited { return true }
            return lhs.rawValue < rhs.rawValue
        }
        @inline(__always) @inlinable public static func <= (lhs: Demand, rhs: Demand) -> Bool {
            if lhs == .unlimited { return rhs == .unlimited }
            if rhs == .unlimited { return true }
            return lhs.rawValue <= rhs.rawValue
        }
        @inline(__always) @inlinable public static func >= (lhs: Demand, rhs: Demand) -> Bool {
            if lhs == .unlimited { return true }
            if rhs == .unlimited { return false }
            return lhs.rawValue >= rhs.rawValue
        }
        @inline(__always) @inlinable public static func > (lhs: Demand, rhs: Demand) -> Bool {
            if lhs == .unlimited { return rhs != .unlimited }
            if rhs == .unlimited { return false }
            return lhs.rawValue > rhs.rawValue
        }
        @inline(__always) @inlinable public static func == (lhs: Demand, rhs: Int) -> Bool {
            if lhs == .unlimited { return false }
            return Int(lhs.rawValue) == rhs
        }
        @inline(__always) @inlinable public static func != (lhs: Demand, rhs: Int) -> Bool { return !(lhs == rhs) }
        @inline(__always) @inlinable public static func == (lhs: Int, rhs: Demand) -> Bool {
            if rhs == .unlimited { return false }
            return rhs.rawValue == UInt(lhs)
        }
        @inline(__always) @inlinable public static func != (lhs: Int, rhs: Demand) -> Bool { return !(lhs == rhs) }
        public static func == (a: Demand, b: Demand) -> Bool { return a.rawValue == b.rawValue }
        public func hash(into hasher: inout Hasher) { hasher.combine(rawValue) }
        public var hashValue: Int { return rawValue.hashValue }
        public init(from decoder: Decoder) throws {
            let v = try decoder.singleValueContainer().decode(UInt.self)
            self.init(rawValue: v)
        }
        public func encode(to encoder: Encoder) throws {
            var c = encoder.singleValueContainer()
            try c.encode(rawValue)
        }
    }
    @frozen public enum Completion<Failure: Error> {
        case finished
        case failure(Failure)
    }

    /// Apple-ABI `Subscribers.Sink` (final class, CustomStringConvertible...).
    public final class Sink<Input, Failure: Error>: Subscriber, Cancellable, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible {
        private let _receiveValue: (Input) -> Void
        private let _receiveCompletion: (Subscribers.Completion<Failure>) -> Void
        public final var receiveValue: (Input) -> Void { return _receiveValue }
        public final var receiveCompletion: (Subscribers.Completion<Failure>) -> Void { return _receiveCompletion }
        private var subscription: Subscription?
        public init(receiveCompletion: @escaping (Subscribers.Completion<Failure>) -> Void, receiveValue: @escaping (Input) -> Void) {
            self._receiveCompletion = receiveCompletion
            self._receiveValue = receiveValue
        }
        public final func receive(subscription: Subscription) {
            self.subscription = subscription
            subscription.request(.unlimited)
        }
        public final func receive(_ value: Input) -> Subscribers.Demand {
            _receiveValue(value)
            return .none
        }
        public final func receive(completion: Subscribers.Completion<Failure>) {
            subscription = nil
            _receiveCompletion(completion)
        }
        public final func cancel() {
            subscription?.cancel()
            subscription = nil
        }
        public final var description: String { return "Sink" }
        public final var customMirror: Mirror { return Mirror(self, children: EmptyCollection<(label: String?, value: Any)>()) }
        public final var playgroundDescription: Any { return description }
    }

    /// Apple-ABI `Subscribers.Assign` (final class).
    public final class Assign<Root, Input>: Subscriber, Cancellable, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible {
        public typealias Failure = Never
        private let _object: Root?
        private let _keyPath: ReferenceWritableKeyPath<Root, Input>
        public final var object: Root? { return _object }
        public final let keyPath: ReferenceWritableKeyPath<Root, Input>
        private var subscription: Subscription?
        public init(object: Root, keyPath: ReferenceWritableKeyPath<Root, Input>) {
            self._object = object
            self._keyPath = keyPath
            self.keyPath = keyPath
        }
        public final func receive(subscription: Subscription) {
            self.subscription = subscription
            subscription.request(.unlimited)
        }
        public final func receive(_ value: Input) -> Subscribers.Demand {
            if let o = _object { o[keyPath: _keyPath] = value }
            return .none
        }
        public final func receive(completion: Subscribers.Completion<Never>) {
            subscription = nil
        }
        public final func cancel() {
            subscription?.cancel()
            subscription = nil
        }
        public final var description: String { return "Assign" }
        public final var customMirror: Mirror { return Mirror(self, children: EmptyCollection<(label: String?, value: Any)>()) }
        public final var playgroundDescription: Any { return description }
    }
}

extension Subscribers.Completion: Equatable where Failure: Equatable {
    public static func == (a: Subscribers.Completion<Failure>, b: Subscribers.Completion<Failure>) -> Bool {
        switch (a, b) {
        case (.finished, .finished): return true
        case (.failure(let x), .failure(let y)): return x == y
        default: return false
        }
    }
}
extension Subscribers.Completion: Hashable where Failure: Hashable {
    public func hash(into hasher: inout Hasher) {
        switch self {
        case .finished: hasher.combine(0)
        case .failure(let e): hasher.combine(1); hasher.combine(e)
        }
    }
    public var hashValue: Int { var h = Hasher(); hash(into: &h); return h.finalize() }
}
extension Subscribers.Completion: Encodable where Failure: Encodable {
    public func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .finished: try c.encode(true)
        case .failure(let e): try c.encode(e)
        }
    }
}
extension Subscribers.Completion: Decodable where Failure: Decodable {
    public init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if let b = try? c.decode(Bool.self), b { self = .finished }
        else { self = .failure(try c.decode(Failure.self)) }
    }
}

public protocol Subscriber<Input, Failure>: CustomCombineIdentifierConvertible {
    associatedtype Input
    associatedtype Failure: Error
    func receive(subscription: Subscription)
    func receive(_ input: Input) -> Subscribers.Demand
    func receive(completion: Subscribers.Completion<Failure>)
}

extension Subscriber where Input == () {
    public func receive() -> Subscribers.Demand { return receive(()) }
}

public protocol Publisher<Output, Failure> {
    associatedtype Output
    associatedtype Failure: Error
    func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure
}

public protocol ConnectablePublisher<Output, Failure>: Publisher {
    func connect() -> Cancellable
}

extension ConnectablePublisher {
    public func autoconnect() -> Publishers.Autoconnect<Self> {
        return Publishers.Autoconnect(upstream: self)
    }
}

public protocol TopLevelDecoder {
    associatedtype Input
    func decode<T: Decodable>(_ type: T.Type, from: Self.Input) throws -> T
}

public protocol TopLevelEncoder {
    associatedtype Output
    func encode<T: Encodable>(_ value: T) throws -> Self.Output
}

/// Apple-ABI `AnySubscriber`: @frozen struct (erased subscriber).
public struct AnySubscriber<Input, Failure: Error>: Subscriber, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible {
    public let combineIdentifier: CombineIdentifier
    private let _receiveSubscription: (Subscription) -> Void
    private let _receiveValue: (Input) -> Subscribers.Demand
    private let _receiveCompletion: (Subscribers.Completion<Failure>) -> Void
    private let _description: () -> String
    private let _mirror: () -> Mirror

    public init<S: Subscriber>(_ s: S) where Input == S.Input, Failure == S.Failure {
        self.combineIdentifier = s.combineIdentifier
        self._receiveSubscription = { s.receive(subscription: $0) }
        self._receiveValue = { s.receive($0) }
        self._receiveCompletion = { s.receive(completion: $0) }
        self._description = {
            if let d = s as? CustomStringConvertible { return d.description }
            return "\(type(of: s))"
        }
        self._mirror = {
            if let m = s as? CustomReflectable { return m.customMirror }
            return Mirror(s, children: [:])
        }
    }
    public init<S: Subject>(_ s: S) where Input == S.Output, Failure == S.Failure {
        self.combineIdentifier = CombineIdentifier(s as AnyObject)
        self._receiveSubscription = { sub in s.send(subscription: sub) }
        self._receiveValue = { v in s.send(v); return .unlimited }
        self._receiveCompletion = { c in s.send(completion: c) }
        self._description = { "\(type(of: s))" }
        self._mirror = { Mirror(s, children: [:]) }
    }
    public init(receiveSubscription: ((Subscription) -> Void)? = nil,
                receiveValue: ((Input) -> Subscribers.Demand)? = nil,
                receiveCompletion: ((Subscribers.Completion<Failure>) -> Void)? = nil) {
        self.combineIdentifier = CombineIdentifier()
        self._receiveSubscription = receiveSubscription ?? { $0.request(.unlimited) }
        self._receiveValue = receiveValue ?? { _ in .unlimited }
        self._receiveCompletion = receiveCompletion ?? { _ in }
        self._description = { "Anonymous AnySubscriber" }
        self._mirror = { Mirror(reflecting: "Anonymous AnySubscriber") }
    }
    public func receive(subscription: Subscription) { _receiveSubscription(subscription) }
    public func receive(_ input: Input) -> Subscribers.Demand { return _receiveValue(input) }
    public func receive(completion: Subscribers.Completion<Failure>) { _receiveCompletion(completion) }
    public var description: String { return _description() }
    public var customMirror: Mirror { return _mirror() }
    public var playgroundDescription: Any { return _description() }
}

public struct AnyPublisher<Output, Failure: Error>: Publisher, CustomStringConvertible, CustomPlaygroundDisplayConvertible {
    private let subscribeBody: (AnySubscriber<Output, Failure>) -> Void
    public init<P: Publisher>(_ publisher: P) where P.Output == Output, P.Failure == Failure {
        if let erased = publisher as? AnyPublisher<Output, Failure> {
            subscribeBody = erased.subscribeBody
        } else {
            subscribeBody = { subscriber in publisher.receive(subscriber: subscriber) }
        }
    }
    public init(_ subscribe: @escaping (AnySubscriber<Output, Failure>) -> Void) {
        subscribeBody = subscribe
    }
    public func receive<S: Subscriber>(subscriber: S) where Output == S.Input, Failure == S.Failure {
        subscribeBody(AnySubscriber(subscriber))
    }
    public var description: String { return "AnyPublisher" }
    public var playgroundDescription: Any { return description }
}


/// Legacy convenience publisher retained for existing tests/samples: a
/// `Never`-failing array publisher matching `Publishers.Sequence<[Output], Never>`.
public struct SequencePublisher<Output>: Publisher {
    public typealias Failure = Never
    let elements: [Output]
    public init<S: Swift.Sequence>(_ elements: S) where S.Element == Output { self.elements = Array(elements) }
    public init(_ elements: [Output]) { self.elements = elements }
    public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Never {
        subscriber.receive(subscription: Subscriptions.empty)
        for e in elements { _ = subscriber.receive(e) }
        subscriber.receive(completion: .finished)
    }
}

public enum Subscriptions {
    public static let empty: Subscription = EmptySubscription()
    private final class EmptySubscription: Subscription {
        func request(_ demand: Subscribers.Demand) {}
        func cancel() {}
    }
}

public final class _SimpleSubscription<Input, Failure: Error>: Subscription {
    private var subscriber: AnySubscriber<Input, Failure>?
    private var cancelled = false
    public init(_ subscriber: AnySubscriber<Input, Failure>) { self.subscriber = subscriber }
    public func request(_ demand: Subscribers.Demand) {}
    public func cancel() { cancelled = true; subscriber = nil }
    public var isCancelled: Bool { return cancelled }
    public func send(_ value: Input) -> Subscribers.Demand {
        if cancelled { return .none }
        return subscriber?.receive(value) ?? .none
    }
    public func finish() {
        if cancelled { return }
        subscriber?.receive(completion: .finished)
        subscriber = nil
    }
    public func fail(_ error: Failure) {
        if cancelled { return }
        subscriber?.receive(completion: .failure(error))
        subscriber = nil
    }
}

final class _SinkBox {
    var sub: Subscription? = nil
    var cancelled = false
    var finished = false
}

public protocol Subject<Output, Failure>: AnyObject, Publisher {
    func send(_ value: Output)
    func send(completion: Subscribers.Completion<Failure>)
    func send(subscription: Subscription)
}

extension Subject where Output == () {
    public func send() { send(()) }
}

public final class PassthroughSubject<Output, Failure: Error>: Subject {
    private var subscribers: [AnySubscriber<Output, Failure>] = []
    private var completed = false
    public init() {}
    public final func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
        let sub = AnySubscriber(subscriber)
        subscribers.append(sub)
        subscriber.receive(subscription: _SimpleSubscription(sub))
    }
    public final func send(_ input: Output) {
        if completed { return }
        let snapshot = subscribers
        for s in snapshot { _ = s.receive(input) }
    }
    public final func send(completion: Subscribers.Completion<Failure>) {
        if completed { return }
        completed = true
        let snapshot = subscribers
        subscribers = []
        for s in snapshot { s.receive(completion: completion) }
    }
    public final func send(subscription: Subscription) {
        subscription.request(.unlimited)
    }
    public final func subscriberCount() -> Int { return subscribers.count }
}

public final class CurrentValueSubject<Output, Failure: Error>: Subject {
    private var subscribers: [AnySubscriber<Output, Failure>] = []
    private var completed = false
    public final var value: Output
    public init(_ value: Output) { self.value = value }
    public final func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
        let sub = AnySubscriber(subscriber)
        subscribers.append(sub)
        subscriber.receive(subscription: _SimpleSubscription(sub))
        _ = sub.receive(value)
    }
    public final func send(_ input: Output) {
        if completed { return }
        value = input
        let snapshot = subscribers
        for s in snapshot { _ = s.receive(input) }
    }
    public final func send(completion: Subscribers.Completion<Failure>) {
        if completed { return }
        completed = true
        let snapshot = subscribers
        subscribers = []
        for s in snapshot { s.receive(completion: completion) }
    }
    public final func send(subscription: Subscription) {
        subscription.request(.unlimited)
    }
}

// ---- concrete publishers -------------------------------------------------

public struct Just<Output>: Publisher {
    public typealias Failure = Never
    public let output: Output
    public init(_ output: Output) { self.output = output }
    public func receive<S: Subscriber>(subscriber: S) where Output == S.Input, S.Failure == Never {
        subscriber.receive(subscription: Subscriptions.empty)
        _ = subscriber.receive(output)
        subscriber.receive(completion: .finished)
    }
}

extension Just: Equatable where Output: Equatable {
    public static func == (lhs: Just<Output>, rhs: Just<Output>) -> Bool { return lhs.output == rhs.output }
}

public struct Empty<Output, Failure: Error>: Publisher, Equatable {
    public let completeImmediately: Bool
    public init(completeImmediately: Bool = true) { self.completeImmediately = completeImmediately }
    public init(completeImmediately: Bool = true, outputType: Output.Type, failureType: Failure.Type) {
        self.completeImmediately = completeImmediately
    }
    public func receive<S: Subscriber>(subscriber: S) where Output == S.Input, Failure == S.Failure {
        subscriber.receive(subscription: Subscriptions.empty)
        if completeImmediately { subscriber.receive(completion: .finished) }
    }
    public static func == (lhs: Empty<Output, Failure>, rhs: Empty<Output, Failure>) -> Bool {
        return lhs.completeImmediately == rhs.completeImmediately
    }
}

public struct Fail<Output, Failure: Error>: Publisher {
    public let error: Failure
    public init(error: Failure) { self.error = error }
    public init(outputType: Output.Type, failure: Failure) { self.error = failure }
    public func receive<S: Subscriber>(subscriber: S) where Output == S.Input, Failure == S.Failure {
        subscriber.receive(subscription: Subscriptions.empty)
        subscriber.receive(completion: .failure(error))
    }
}

extension Fail: Equatable where Failure: Equatable {
    public static func == (lhs: Fail<Output, Failure>, rhs: Fail<Output, Failure>) -> Bool { return lhs.error == rhs.error }
}

public final class Future<Output, Failure: Error>: Publisher {
    public typealias Promise = (Result<Output, Failure>) -> Void
    private let attempt: (@escaping Promise) -> Void
    public init(_ attemptToFulfill: @escaping (@escaping Promise) -> Void) { self.attempt = attemptToFulfill }
    public final func receive<S: Subscriber>(subscriber: S) where Output == S.Input, Failure == S.Failure {
        subscriber.receive(subscription: Subscriptions.empty)
        attempt { result in
            switch result {
            case .success(let v): _ = subscriber.receive(v); subscriber.receive(completion: .finished)
            case .failure(let e): subscriber.receive(completion: .failure(e))
            }
        }
    }
}

extension Future {
    public final var value: Output {
        get async throws {
            let box = _FutureValueBox<Output, Failure>()
            receive(subscriber: box)
            while !box.done { _dwSchedSleep(1_000_000) }
            switch box.result! {
            case .success(let v): return v
            case .failure(let e): throw e
            }
        }
    }
}

final class _FutureValueBox<Output, Failure: Error>: Subscriber {
    typealias Input = Output
    var done = false
    var result: Result<Output, Failure>? = nil
    let id = CombineIdentifier()
    var combineIdentifier: CombineIdentifier { return id }
    func receive(subscription: Subscription) { subscription.request(.unlimited) }
    func receive(_ input: Output) -> Subscribers.Demand { result = .success(input); return .unlimited }
    func receive(completion: Subscribers.Completion<Failure>) {
        done = true
        if case .failure(let e) = completion, result == nil { result = .failure(e) }
    }
}

public struct Deferred<DeferredPublisher: Publisher>: Publisher {
    public typealias Output = DeferredPublisher.Output
    public typealias Failure = DeferredPublisher.Failure
    public let createPublisher: () -> DeferredPublisher
    public init(createPublisher: @escaping () -> DeferredPublisher) { self.createPublisher = createPublisher }
    public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
        createPublisher().receive(subscriber: subscriber)
    }
}

public struct Record<Output, Failure: Error>: Publisher {
    public let recording: Recording
    public init(record: (inout Recording) -> Void) {
        var r = Recording()
        record(&r)
        self.recording = r
    }
    public init(recording: Recording) { self.recording = recording }
    public init(output: [Output], completion: Subscribers.Completion<Failure>) {
        self.recording = Recording(output: output, completion: completion)
    }
    public func receive<S: Subscriber>(subscriber: S) where Output == S.Input, Failure == S.Failure {
        subscriber.receive(subscription: Subscriptions.empty)
        for v in recording.output { _ = subscriber.receive(v) }
        subscriber.receive(completion: recording.completion)
    }
    public struct Recording {
        public typealias Input = Output
        private var _output: [Output]
        private var _completion: Subscribers.Completion<Failure>
        public var output: [Output] { return _output }
        public var completion: Subscribers.Completion<Failure> { return _completion }
        public init() { _output = []; _completion = .finished }
        public init(output: [Output], completion: Subscribers.Completion<Failure> = .finished) {
            _output = output; _completion = completion
        }
        public mutating func receive(_ input: Input) { _output.append(input) }
        public mutating func receive(completion: Subscribers.Completion<Failure>) { _completion = completion }
    }
}

extension Record.Recording: Codable where Output: Codable, Failure: Codable {
    enum CodingKeys: String, CodingKey { case output, completion }
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        _output = try c.decode([Output].self, forKey: .output)
        _completion = try c.decode(Subscribers.Completion<Failure>.self, forKey: .completion)
    }
    public func encode(into encoder: Encoder) throws { try encode(to: encoder) }
    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(_output, forKey: .output)
        try c.encode(_completion, forKey: .completion)
    }
}

extension Record: Codable where Output: Codable, Failure: Codable {
    enum CodingKeys: String, CodingKey { case recording }
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        recording = try c.decode(Recording.self, forKey: .recording)
    }
    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(recording, forKey: .recording)
    }
}

// ---- ObservableObject / @Published --------------------------------------

public final class ObservableObjectPublisher: Publisher {
    public typealias Output = Void
    public typealias Failure = Never
    private var subscribers: [AnySubscriber<Void, Never>] = []
    public init() {}
    public final func receive<S: Subscriber>(subscriber: S) where S.Input == (), S.Failure == Never {
        subscribers.append(AnySubscriber(subscriber))
    }
    public final func send() {
        let snapshot = subscribers
        for s in snapshot { _ = s.receive(()) }
    }
}

private var _dwObjectWillChangeMap: [ObjectIdentifier: ObservableObjectPublisher] = [:]

public protocol ObservableObject: AnyObject {
    associatedtype ObjectWillChangePublisher: Publisher = ObservableObjectPublisher where ObjectWillChangePublisher.Failure == Never
    var objectWillChange: ObjectWillChangePublisher { get }
}

var _dwAllObjectWillChange: [ObservableObjectPublisher] = []

public extension ObservableObject where ObjectWillChangePublisher == ObservableObjectPublisher {
    var objectWillChange: ObservableObjectPublisher {
        let key = ObjectIdentifier(self)
        if let p = _dwObjectWillChangeMap[key] { return p }
        let p = ObservableObjectPublisher()
        _dwObjectWillChangeMap[key] = p
        _dwAllObjectWillChange.append(p)
        return p
    }
}

@inline(never) public func _dwEmitObjectWillChange<T: ObservableObject>(_ t: T) -> T.ObjectWillChangePublisher { return t.objectWillChange }

func _dwNotifyObjectWillChange() {
    for p in _dwAllObjectWillChange { p.send() }
}

@propertyWrapper
public struct Published<Value> {
    final class Box {
        var value: Value
        let publisher = ObservableObjectPublisher()
        init(_ v: Value) { value = v }
    }
    private let box: Box
    @_alwaysEmitIntoClient public init(wrappedValue: Value) { self.init(initialValue: wrappedValue) }
    public init(initialValue: Value) { box = Box(initialValue) }
    public var wrappedValue: Value {
        get { return box.value }
        set {
            box.value = newValue
            box.publisher.send()
            _dwNotifyObjectWillChange()
        }
    }
    public static subscript<T: AnyObject>(
        _enclosingInstance instance: T,
        wrapped wrappedKeyPath: ReferenceWritableKeyPath<T, Value>,
        storage storageKeyPath: ReferenceWritableKeyPath<T, Published<Value>>
    ) -> Value {
        get { return instance[keyPath: storageKeyPath].wrappedValue }
        set { instance[keyPath: storageKeyPath].wrappedValue = newValue }
    }
    public var projectedValue: Publisher {
        mutating get { return Publisher(box: box) }
        set { _ = newValue }
    }
    public struct Publisher: Combine.Publisher {
        public typealias Output = Value
        public typealias Failure = Never
        let box: Box
        init(box: Box) { self.box = box }
        func _assign(_ v: Value) { box.value = v; box.publisher.send(); _dwNotifyObjectWillChange() }
        var wrappedValue: Value {
            get { return box.value }
            set { _assign(newValue) }
        }
        public func receive<S: Combine.Subscriber>(subscriber: S) where Value == S.Input, S.Failure == Never {
            subscriber.receive(subscription: Subscriptions.empty)
            _ = subscriber.receive(box.value)
            box.publisher.receive(subscriber: AnySubscriber<Void, Never>(
                receiveSubscription: { _ in },
                receiveValue: { _ in _ = subscriber.receive(self.box.value); return .unlimited },
                receiveCompletion: { _ in }))
        }
    }
}

// ---- AsyncPublisher / AsyncThrowingPublisher -----------------------------

public struct AsyncPublisher<P: Publisher>: AsyncSequence where P.Failure == Never {
    public typealias Element = P.Output
    let publisher: P
    public init(_ publisher: P) { self.publisher = publisher }
    public struct Iterator: AsyncIteratorProtocol {
        public typealias Element = P.Output
        var values: [P.Output]
        var index: Int = 0
        public mutating func next() async -> P.Output? {
            if index < values.count {
                let v = values[index]
                index += 1
                return v
            }
            return nil
        }
    }
    public func makeAsyncIterator() -> Iterator {
        var vals: [P.Output] = []
        let sub = AnySubscriber<P.Output, Never>(
            receiveSubscription: { $0.request(.unlimited) },
            receiveValue: { v in vals.append(v); return .unlimited },
            receiveCompletion: { _ in })
        publisher.receive(subscriber: sub)
        return Iterator(values: vals)
    }
    public typealias AsyncIterator = Iterator
}

public struct AsyncThrowingPublisher<P: Publisher>: AsyncSequence {
    public typealias Element = P.Output
    let publisher: P
    public init(_ publisher: P) { self.publisher = publisher }
    public struct Iterator: AsyncIteratorProtocol {
        public typealias Element = P.Output
        var values: [P.Output]
        var index: Int = 0
        var error: Error? = nil
        public mutating func next() async throws -> P.Output? {
            if index < values.count {
                let v = values[index]
                index += 1
                return v
            }
            if let e = error { error = nil; throw e }
            return nil
        }
    }
    public func makeAsyncIterator() -> Iterator {
        var vals: [P.Output] = []
        var err: Error? = nil
        let sub = AnySubscriber<P.Output, P.Failure>(
            receiveSubscription: { $0.request(.unlimited) },
            receiveValue: { v in vals.append(v); return .unlimited },
            receiveCompletion: { c in if case .failure(let e) = c { err = e } })
        publisher.receive(subscriber: sub)
        return Iterator(values: vals, error: err)
    }
    public typealias AsyncIterator = Iterator
}

extension Publisher where Failure == Never {
    public var values: AsyncPublisher<Self> { return AsyncPublisher(self) }
}
extension Publisher {
    public var values: AsyncThrowingPublisher<Self> { return AsyncThrowingPublisher(self) }
}

// ---- Sequence.publisher convenience --------------------------------------

public extension Sequence {
    var publisher: Publishers.Sequence<Self, Never> { return Publishers.Sequence(sequence: self) }
}
