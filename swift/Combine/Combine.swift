// =====================================================================
// Combine — self-contained reimplementation of the core Combine surface
// used by SwiftUI/AppKit apps: Publisher/Subscriber/Subscription,
// PassthroughSubject/CurrentValueSubject, AnyPublisher/AnySubscriber/
// AnyCancellable, Just/Empty/Fail/Future/Deferred, @Published and
// ObservableObject, and the common operators (map, filter, compactMap,
// flatMap, merge, combineLatest, zip, sink, assign, erase).
// =====================================================================

public protocol Cancellable {
    func cancel()
}

public final class AnyCancellable: Cancellable, Hashable {
    private var cancelBody: (() -> Void)?
    public init(_ cancel: @escaping () -> Void) { self.cancelBody = cancel }
    public init<C: Cancellable>(_ canceller: C) { self.cancelBody = { canceller.cancel() } }
    public func cancel() {
        cancelBody?()
        cancelBody = nil
    }
    public func store(in set: inout Set<AnyCancellable>) { set.insert(self) }
    public func store<C: RangeReplaceableCollection>(in collection: inout C) where C.Element == AnyCancellable {
        collection.append(self)
    }
    public static func == (a: AnyCancellable, b: AnyCancellable) -> Bool { return a === b }
    public func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }
    deinit { cancel() }
}

public protocol Subscription: Cancellable {
    func request(_ demand: Subscribers.Demand)
}

public enum Subscribers {
    public struct Demand: Equatable, Comparable, Hashable {
        public let max: Int?
        public init(_ value: Int) { self.max = Swift.max(0, value) }
        fileprivate init(raw: Int?) { self.max = raw }
        public static let unlimited = Demand(raw: nil)
        public static let none = Demand(raw: 0)
        public static func max(_ value: Int) -> Demand { return Demand(raw: Swift.max(0, value)) }
        public static func + (a: Demand, b: Demand) -> Demand {
            if a.max == nil || b.max == nil { return .unlimited }
            return Demand(raw: a.max! + b.max!)
        }
        public static func - (a: Demand, b: Demand) -> Demand {
            if b.max == nil { return .none }
            if a.max == nil { return .unlimited }
            return Demand(raw: Swift.max(0, a.max! - b.max!))
        }
        public static func < (a: Demand, b: Demand) -> Bool {
            if a.max == nil { return false }
            if b.max == nil { return true }
            return a.max! < b.max!
        }
    }
    public enum Completion<Failure: Error> {
        case finished
        case failure(Failure)
    }
}

public protocol Subscriber: AnyObject {
    associatedtype Input
    associatedtype Failure: Error
    func receive(subscription: Subscription)
    func receive(_ input: Input) -> Subscribers.Demand
    func receive(completion: Subscribers.Completion<Failure>)
}

public protocol Publisher {
    associatedtype Output
    associatedtype Failure: Error
    func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure
}

public final class AnySubscriber<Input, Failure: Error>: Subscriber {
    private let receiveSubscriptionBody: (Subscription) -> Void
    private let receiveValueBody: (Input) -> Subscribers.Demand
    private let receiveCompletionBody: (Subscribers.Completion<Failure>) -> Void
    public init<S: Subscriber>(_ subscriber: S) where S.Input == Input, S.Failure == Failure {
        receiveSubscriptionBody = { subscriber.receive(subscription: $0) }
        receiveValueBody = { subscriber.receive($0) }
        receiveCompletionBody = { subscriber.receive(completion: $0) }
    }
    public init(receiveSubscription: ((Subscription) -> Void)? = nil,
                receiveValue: @escaping (Input) -> Subscribers.Demand = { _ in .unlimited },
                receiveCompletion: ((Subscribers.Completion<Failure>) -> Void)? = nil) {
        receiveSubscriptionBody = receiveSubscription ?? { $0.request(.unlimited) }
        receiveValueBody = receiveValue
        receiveCompletionBody = receiveCompletion ?? { _ in }
    }
    public func receive(subscription: Subscription) { receiveSubscriptionBody(subscription) }
    public func receive(_ input: Input) -> Subscribers.Demand { return receiveValueBody(input) }
    public func receive(completion: Subscribers.Completion<Failure>) { receiveCompletionBody(completion) }
}

public struct AnyPublisher<Output, Failure: Error>: Publisher {
    private let subscribeBody: (AnySubscriber<Output, Failure>) -> Void
    public init<P: Publisher>(_ publisher: P) where P.Output == Output, P.Failure == Failure {
        subscribeBody = { subscriber in publisher.receive(subscriber: subscriber) }
    }
    public init(_ subscribe: @escaping (AnySubscriber<Output, Failure>) -> Void) {
        subscribeBody = subscribe
    }
    public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
        subscribeBody(AnySubscriber(subscriber))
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

public protocol Subject: AnyObject, Publisher {
    func send(_ value: Output)
    func send(completion: Subscribers.Completion<Failure>)
}

public final class PassthroughSubject<Output, Failure: Error>: Subject {
    private var subscribers: [AnySubscriber<Output, Failure>] = []
    private var completed = false
    public init() {}
    public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
        let sub = AnySubscriber(subscriber)
        subscribers.append(sub)
        subscriber.receive(subscription: _SimpleSubscription(sub))
    }
    public func send(_ value: Output) {
        if completed { return }
        let snapshot = subscribers
        for s in snapshot { _ = s.receive(value) }
    }
    public func send(completion: Subscribers.Completion<Failure>) {
        if completed { return }
        completed = true
        let snapshot = subscribers
        subscribers = []
        for s in snapshot { s.receive(completion: completion) }
    }
    public func subscriberCount() -> Int { return subscribers.count }
}

public final class CurrentValueSubject<Output, Failure: Error>: Subject {
    private var subscribers: [AnySubscriber<Output, Failure>] = []
    private var completed = false
    public var value: Output
    public init(_ value: Output) { self.value = value }
    public var wrappedValue: Output {
        get { return value }
        set { send(newValue) }
    }
    public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
        let sub = AnySubscriber(subscriber)
        subscribers.append(sub)
        subscriber.receive(subscription: _SimpleSubscription(sub))
        _ = sub.receive(value)
    }
    public func send(_ newValue: Output) {
        if completed { return }
        value = newValue
        let snapshot = subscribers
        for s in snapshot { _ = s.receive(newValue) }
    }
    public func send(completion: Subscribers.Completion<Failure>) {
        if completed { return }
        completed = true
        let snapshot = subscribers
        subscribers = []
        for s in snapshot { s.receive(completion: completion) }
    }
}

// ---- concrete publishers -------------------------------------------------

public struct Just<Output>: Publisher {
    public typealias Failure = Never
    public let output: Output
    public init(_ output: Output) { self.output = output }
    public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Never {
        subscriber.receive(subscription: Subscriptions.empty)
        _ = subscriber.receive(output)
        subscriber.receive(completion: .finished)
    }
}

public struct Empty<Output, Failure: Error>: Publisher {
    public init() {}
    public init(completeImmediately: Bool = true) {}
    public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
        subscriber.receive(subscription: Subscriptions.empty)
        subscriber.receive(completion: .finished)
    }
}

public struct Fail<Output, Failure: Error>: Publisher {
    public let error: Failure
    public init(error: Failure) { self.error = error }
    public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
        subscriber.receive(subscription: Subscriptions.empty)
        subscriber.receive(completion: .failure(error))
    }
}

public struct SequencePublisher<Output>: Publisher {
    public typealias Failure = Never
    let elements: [Output]
    public init<S: Sequence>(_ elements: S) where S.Element == Output { self.elements = Array(elements) }
    public init(_ elements: [Output]) { self.elements = elements }
    public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Never {
        subscriber.receive(subscription: Subscriptions.empty)
        for e in elements { _ = subscriber.receive(e) }
        subscriber.receive(completion: .finished)
    }
}

public struct Future<Output, Failure: Error>: Publisher {
    public typealias Promise = (Result<Output, Failure>) -> Void
    private let attempt: (@escaping Promise) -> Void
    public init(_ attempt: @escaping (@escaping Promise) -> Void) { self.attempt = attempt }
    public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
        subscriber.receive(subscription: Subscriptions.empty)
        attempt { result in
            switch result {
            case .success(let v): _ = subscriber.receive(v); subscriber.receive(completion: .finished)
            case .failure(let e): subscriber.receive(completion: .failure(e))
            }
        }
    }
}

public struct Deferred<DeferredPublisher: Publisher>: Publisher {
    public typealias Output = DeferredPublisher.Output
    public typealias Failure = DeferredPublisher.Failure
    private let create: () -> DeferredPublisher
    public init(create: @escaping () -> DeferredPublisher) { self.create = create }
    public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
        create().receive(subscriber: subscriber)
    }
}

// ---- operators -----------------------------------------------------------

extension Publisher {
    // Apple ABI shape: Publisher.map(_:) -> Publishers.Map<Self, T>.
    public func map<T>(_ transform: @escaping (Output) -> T) -> Publishers.Map<Self, T> {
        return Publishers.Map(upstream: self, transform: transform)
    }
    // Apple ABI shape: Publisher.filter(_:) -> Publishers.Filter<Self>.
    public func filter(_ isIncluded: @escaping (Output) -> Bool) -> Publishers.Filter<Self> {
        return Publishers.Filter(upstream: self, isIncluded: isIncluded)
    }
    public func compactMap<T>(_ transform: @escaping (Output) -> T?) -> AnyPublisher<T, Failure> {
        return AnyPublisher<T, Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in if let t = transform(v) { return sub.receive(t) }; return .unlimited },
                receiveCompletion: { c in sub.receive(completion: c) }))
        }
    }
    public func removeDuplicates(by predicate: @escaping (Output, Output) -> Bool) -> AnyPublisher<Output, Failure> {
        var last: Output? = nil
        var hasLast = false
        return AnyPublisher<Output, Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in
                    if hasLast, let l = last, predicate(l, v) { return .unlimited }
                    last = v; hasLast = true
                    return sub.receive(v)
                },
                receiveCompletion: { c in sub.receive(completion: c) }))
        }
    }
    public func removeDuplicates() -> AnyPublisher<Output, Failure> where Output: Equatable {
        return removeDuplicates(by: { $0 == $1 })
    }
    public func dropFirst(_ count: Int = 1) -> AnyPublisher<Output, Failure> {
        var remaining = count
        return AnyPublisher<Output, Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in
                    if remaining > 0 { remaining -= 1; return .unlimited }
                    return sub.receive(v)
                },
                receiveCompletion: { c in sub.receive(completion: c) }))
        }
    }
    public func prefix(_ maxLength: Int) -> AnyPublisher<Output, Failure> {
        var taken = 0
        return AnyPublisher<Output, Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in
                    if taken >= maxLength { return .none }
                    taken += 1
                    return sub.receive(v)
                },
                receiveCompletion: { c in sub.receive(completion: c) }))
        }
    }
    public func first() -> AnyPublisher<Output, Failure> { return prefix(1) }
    public func count() -> AnyPublisher<Int, Failure> {
        var n = 0
        return AnyPublisher<Int, Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { _ in n += 1; return .unlimited },
                receiveCompletion: { c in
                    if case .finished = c { _ = sub.receive(n) }
                    sub.receive(completion: c)
                }))
        }
    }
    public func scan<T>(_ initial: T, _ next: @escaping (T, Output) -> T) -> AnyPublisher<T, Failure> {
        var acc = initial
        return AnyPublisher<T, Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in acc = next(acc, v); return sub.receive(acc) },
                receiveCompletion: { c in sub.receive(completion: c) }))
        }
    }
    public func contains(where predicate: @escaping (Output) -> Bool) -> AnyPublisher<Bool, Failure> {
        var found = false
        return AnyPublisher<Bool, Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in if predicate(v) { found = true }; return .unlimited },
                receiveCompletion: { c in
                    if case .finished = c { _ = sub.receive(found) }
                    sub.receive(completion: c)
                }))
        }
    }
    public func flatMap<P: Publisher>(_ maxPublishers: Subscribers.Demand = .unlimited, _ transform: @escaping (Output) -> P) -> AnyPublisher<P.Output, P.Failure> where Failure == P.Failure {
        return AnyPublisher<P.Output, P.Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in
                    transform(v).receive(subscriber: AnySubscriber<P.Output, P.Failure>(
                        receiveSubscription: { _ in },
                        receiveValue: { inner in sub.receive(inner) },
                        receiveCompletion: { _ in }))
                    return .unlimited
                },
                receiveCompletion: { c in sub.receive(completion: c) }))
        }
    }
    public func merge<P: Publisher>(with other: P) -> AnyPublisher<Output, Failure> where P.Output == Output, P.Failure == Failure {
        return AnyPublisher<Output, Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { _ in },
                receiveValue: { v in sub.receive(v) },
                receiveCompletion: { _ in }))
            other.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { _ in },
                receiveValue: { v in sub.receive(v) },
                receiveCompletion: { c in sub.receive(completion: c) }))
        }
    }
    public func combineLatest<P: Publisher>(_ other: P) -> AnyPublisher<(Output, P.Output), Failure> where P.Failure == Failure {
        var latestA: Output? = nil
        var latestB: P.Output? = nil
        return AnyPublisher<(Output, P.Output), Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { _ in },
                receiveValue: { a in
                    latestA = a
                    if let b = latestB { _ = sub.receive((a, b)) }
                    return .unlimited
                },
                receiveCompletion: { c in sub.receive(completion: c) }))
            other.receive(subscriber: AnySubscriber<P.Output, P.Failure>(
                receiveSubscription: { _ in },
                receiveValue: { b in
                    latestB = b
                    if let a = latestA { _ = sub.receive((a, b)) }
                    return .unlimited
                },
                receiveCompletion: { c in sub.receive(completion: c) }))
        }
    }
    public func zip<P: Publisher>(_ other: P) -> AnyPublisher<(Output, P.Output), Failure> where P.Failure == Failure {
        var as_: [Output] = []
        var bs: [P.Output] = []
        return AnyPublisher<(Output, P.Output), Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { _ in },
                receiveValue: { a in
                    as_.append(a)
                    if !bs.isEmpty { let b = bs.removeFirst(); _ = sub.receive((as_.removeFirst(), b)) }
                    return .unlimited
                },
                receiveCompletion: { c in sub.receive(completion: c) }))
            other.receive(subscriber: AnySubscriber<P.Output, P.Failure>(
                receiveSubscription: { _ in },
                receiveValue: { b in
                    bs.append(b)
                    if !as_.isEmpty { let a = as_.removeFirst(); _ = sub.receive((a, bs.removeFirst())) }
                    return .unlimited
                },
                receiveCompletion: { c in sub.receive(completion: c) }))
        }
    }
    public func collect() -> AnyPublisher<[Output], Failure> {
        var items: [Output] = []
        return AnyPublisher<[Output], Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in items.append(v); return .unlimited },
                receiveCompletion: { c in
                    if case .finished = c { _ = sub.receive(items) }
                    sub.receive(completion: c)
                }))
        }
    }
    public func replaceError(with output: Output) -> AnyPublisher<Output, Never> {
        return AnyPublisher<Output, Never> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in sub.receive(v) },
                receiveCompletion: { c in
                    switch c {
                    case .finished: sub.receive(completion: .finished)
                    case .failure: _ = sub.receive(output); sub.receive(completion: .finished)
                    }
                }))
        }
    }
    public func setFailureType<E: Error>(to failureType: E.Type) -> AnyPublisher<Output, E> where Failure == Never {
        return AnyPublisher<Output, E> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in sub.receive(v) },
                receiveCompletion: { c in sub.receive(completion: .finished) }))
        }
    }
    public func eraseToAnyPublisher() -> AnyPublisher<Output, Failure> { return AnyPublisher<Output, Failure>(self) }
    public func sink(receiveCompletion: @escaping (Subscribers.Completion<Failure>) -> Void, receiveValue: @escaping (Output) -> Void) -> AnyCancellable {
        let box = _SinkBox()
        let sub = AnySubscriber<Output, Failure>(
            receiveSubscription: { s in box.sub = s; if !box.cancelled { s.request(.unlimited) } },
            receiveValue: { v in
                if box.cancelled { return .none }
                receiveValue(v)
                return .unlimited
            },
            receiveCompletion: { c in
                if box.cancelled { return }
                box.finished = true
                receiveCompletion(c)
            })
        receive(subscriber: sub)
        return AnyCancellable { box.cancelled = true; box.sub?.cancel(); box.sub = nil }
    }
    public func assign<Root>(to keyPath: ReferenceWritableKeyPath<Root, Output>, on object: Root) -> AnyCancellable {
        return sink(receiveCompletion: { _ in }, receiveValue: { v in object[keyPath: keyPath] = v })
    }
    public func handleEvents(receiveSubscription: ((Subscription) -> Void)? = nil,
                             receiveOutput: ((Output) -> Void)? = nil,
                             receiveCompletion: ((Subscribers.Completion<Failure>) -> Void)? = nil,
                             receiveCancel: (() -> Void)? = nil,
                             receiveRequest: ((Subscribers.Demand) -> Void)? = nil) -> AnyPublisher<Output, Failure> {
        return AnyPublisher<Output, Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { s in receiveSubscription?(s); sub.receive(subscription: s) },
                receiveValue: { v in receiveOutput?(v); return sub.receive(v) },
                receiveCompletion: { c in receiveCompletion?(c); sub.receive(completion: c) }))
        }
    }
}

// ---- ObservableObject / @Published --------------------------------------

public final class ObservableObjectPublisher: Publisher {
    public typealias Output = Void
    public typealias Failure = Never
    private var subscribers: [AnySubscriber<Void, Never>] = []
    public init() {}
    public func receive<S: Subscriber>(subscriber: S) where S.Input == Void, S.Failure == Never {
        subscribers.append(AnySubscriber(subscriber))
    }
    public func send() {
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
    public init(wrappedValue: Value) { box = Box(wrappedValue) }
    public init(initialValue: Value) { box = Box(initialValue) }
    public var wrappedValue: Value {
        get { return box.value }
        set {
            box.value = newValue
            box.publisher.send()
            _dwNotifyObjectWillChange()
        }
    }
    public var projectedValue: Publisher {
        return Publisher(box: box)
    }
    public struct Publisher: Combine.Publisher {
        public typealias Output = Value
        public typealias Failure = Never
        let box: Box
        init(box: Box) { self.box = box }
        public func receive<S: Combine.Subscriber>(subscriber: S) where S.Input == Value, S.Failure == Never {
            subscriber.receive(subscription: Subscriptions.empty)
            _ = subscriber.receive(box.value)
            box.publisher.receive(subscriber: AnySubscriber<Void, Never>(
                receiveSubscription: { _ in },
                receiveValue: { _ in _ = subscriber.receive(self.box.value); return .unlimited },
                receiveCompletion: { _ in }))
        }
    }
}

// ---- Collection.publisher (Apple's Sequence.publisher convenience) ------

public extension Sequence {
    var publisher: SequencePublisher<Element> { return SequencePublisher(self) }
}
public extension Collection {
    var publisher: SequencePublisher<Element> { return SequencePublisher(self) }
}

// Apple ABI: sink(receiveValue:) lives in a Failure == Never constrained extension.
public extension Publisher where Failure == Never {
    func sink(receiveValue: @escaping (Output) -> Void) -> AnyCancellable {
        return sink(receiveCompletion: { _ in }, receiveValue: receiveValue)
    }
}

// ---- P26.2: Apple-ABI concrete operator publisher types ------------------
// Apple's `Publisher.map`/`filter` return `Publishers.Map`/`Publishers.Filter`
// rather than AnyPublisher. These wrappers mirror the Apple type shape and
// are convertible to AnyPublisher. To keep our own existing `.map/.filter`
// overloads unambiguous, these live in `Publishers` and are created by the
// explicit `_dwMap`/`_dwFilter` helpers and via `eraseToAnyPublisher`.

public extension Publishers {
    struct Map<Upstream: Publisher, Output>: Publisher {
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let transform: (Upstream.Output) -> Output
        public init(upstream: Upstream, transform: @escaping (Upstream.Output) -> Output) {
            self.upstream = upstream; self.transform = transform
        }
        public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Upstream.Failure {
            upstream.receive(subscriber: AnySubscriber<Upstream.Output, Upstream.Failure>(
                receiveSubscription: { subscriber.receive(subscription: $0) },
                receiveValue: { v in subscriber.receive(self.transform(v)) },
                receiveCompletion: { subscriber.receive(completion: $0) }))
        }
    }
    struct Filter<Upstream: Publisher>: Publisher {
        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let isIncluded: (Upstream.Output) -> Bool
        public init(upstream: Upstream, isIncluded: @escaping (Upstream.Output) -> Bool) {
            self.upstream = upstream; self.isIncluded = isIncluded
        }
        public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Upstream.Failure {
            upstream.receive(subscriber: AnySubscriber<Upstream.Output, Upstream.Failure>(
                receiveSubscription: { subscriber.receive(subscription: $0) },
                receiveValue: { v in self.isIncluded(v) ? subscriber.receive(v) : .unlimited },
                receiveCompletion: { subscriber.receive(completion: $0) }))
        }
    }
}

