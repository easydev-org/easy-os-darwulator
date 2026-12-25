// =====================================================================
// Combine — operator implementations (P27.4/P27.5 Apple-ABI alignment).
// Publisher extension methods match the macOS 26 swiftinterface signatures
// and return the concrete Publishers.* types; each operator has a helper
// `_dw*` implementation used by the corresponding type's receive().
// =====================================================================

// ---- generic Publisher operators -----------------------------------------

extension Publisher {
    public func map<T>(_ transform: @escaping (Output) -> T) -> Publishers.Map<Self, T> {
        return Publishers.Map(upstream: self, transform: transform)
    }
    public func tryMap<T>(_ transform: @escaping (Output) throws -> T) -> Publishers.TryMap<Self, T> {
        return Publishers.TryMap(upstream: self, transform: transform)
    }
    public func map<T0, T1>(_ keyPath0: KeyPath<Self.Output, T0>, _ keyPath1: KeyPath<Self.Output, T1>) -> Publishers.MapKeyPath2<Self, T0, T1> {
        return Publishers.MapKeyPath2(upstream: self, keyPath0: keyPath0, keyPath1: keyPath1)
    }
    public func map<T0, T1, T2>(_ keyPath0: KeyPath<Self.Output, T0>, _ keyPath1: KeyPath<Self.Output, T1>, _ keyPath2: KeyPath<Self.Output, T2>) -> Publishers.MapKeyPath3<Self, T0, T1, T2> {
        return Publishers.MapKeyPath3(upstream: self, keyPath0: keyPath0, keyPath1: keyPath1, keyPath2: keyPath2)
    }
    public func map<T>(_ keyPath: KeyPath<Self.Output, T>) -> Publishers.MapKeyPath<Self, T> {
        return Publishers.MapKeyPath(upstream: self, keyPath: keyPath)
    }
    public func filter(_ isIncluded: @escaping (Output) -> Bool) -> Publishers.Filter<Self> {
        return Publishers.Filter(upstream: self, isIncluded: isIncluded)
    }
    public func tryFilter(_ isIncluded: @escaping (Output) throws -> Bool) -> Publishers.TryFilter<Self> {
        return Publishers.TryFilter(upstream: self, isIncluded: isIncluded)
    }
    public func compactMap<T>(_ transform: @escaping (Output) -> T?) -> Publishers.CompactMap<Self, T> {
        return Publishers.CompactMap(upstream: self, transform: transform)
    }
    public func tryCompactMap<T>(_ transform: @escaping (Output) throws -> T?) -> Publishers.TryCompactMap<Self, T> {
        return Publishers.TryCompactMap(upstream: self, transform: transform)
    }
    public func reduce<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Output) -> T) -> Publishers.Reduce<Self, T> {
        return Publishers.Reduce(upstream: self, initial: initialResult, nextPartialResult: nextPartialResult)
    }
    public func tryReduce<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Output) throws -> T) -> Publishers.TryReduce<Self, T> {
        return Publishers.TryReduce(upstream: self, initial: initialResult, nextPartialResult: nextPartialResult)
    }
    public func scan<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Self.Output) -> T) -> Publishers.Scan<Self, T> {
        return Publishers.Scan(upstream: self, initialResult: initialResult, nextPartialResult: nextPartialResult)
    }
    public func tryScan<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Self.Output) throws -> T) -> Publishers.TryScan<Self, T> {
        return Publishers.TryScan(upstream: self, initialResult: initialResult, nextPartialResult: nextPartialResult)
    }
    public func removeDuplicates(by predicate: @escaping (Output, Output) -> Bool) -> Publishers.RemoveDuplicates<Self> {
        return Publishers.RemoveDuplicates(upstream: self, predicate: predicate)
    }
    public func tryRemoveDuplicates(by predicate: @escaping (Output, Output) throws -> Bool) -> Publishers.TryRemoveDuplicates<Self> {
        return Publishers.TryRemoveDuplicates(upstream: self, predicate: predicate)
    }
    public func dropFirst(_ count: Int = 1) -> Publishers.Drop<Self> {
        return Publishers.Drop(upstream: self, count: count)
    }
    public func drop(while predicate: @escaping (Output) -> Bool) -> Publishers.DropWhile<Self> {
        return Publishers.DropWhile(upstream: self, predicate: predicate)
    }
    public func tryDrop(while predicate: @escaping (Output) throws -> Bool) -> Publishers.TryDropWhile<Self> {
        return Publishers.TryDropWhile(upstream: self, predicate: predicate)
    }
    public func drop<P: Publisher>(untilOutputFrom publisher: P) -> Publishers.DropUntilOutput<Self, P> where Self.Failure == P.Failure {
        return Publishers.DropUntilOutput(upstream: self, other: publisher)
    }
    public func prefix(_ maxLength: Int) -> Publishers.Output<Self> {
        let upper = maxLength <= 0 ? 0 : maxLength
        return Publishers.Output(upstream: self, range: 0..<upper)
    }
    public func prefix(while predicate: @escaping (Output) -> Bool) -> Publishers.PrefixWhile<Self> {
        return Publishers.PrefixWhile(upstream: self, predicate: predicate)
    }
    public func tryPrefix(while predicate: @escaping (Output) throws -> Bool) -> Publishers.TryPrefixWhile<Self> {
        return Publishers.TryPrefixWhile(upstream: self, predicate: predicate)
    }
    public func prefix<P: Publisher>(untilOutputFrom publisher: P) -> Publishers.PrefixUntilOutput<Self, P> {
        return Publishers.PrefixUntilOutput(upstream: self, other: publisher)
    }
    public func output(at index: Int) -> Publishers.Output<Self> {
        let lo = Swift.max(0, index)
        let hi = lo == Swift.Int.max ? Swift.Int.max : lo + 1
        return Publishers.Output(upstream: self, range: lo..<hi)
    }
    public func output<R: RangeExpression>(in range: R) -> Publishers.Output<Self> where R.Bound == Int {
        let r = range.relative(to: 0..<Int.max)
        return Publishers.Output(upstream: self, range: CountableRange(uncheckedBounds: (r.lowerBound, r.upperBound)))
    }
    public func first() -> Publishers.First<Self> { return Publishers.First(upstream: self) }
    public func first(where predicate: @escaping (Output) -> Bool) -> Publishers.FirstWhere<Self> {
        return Publishers.FirstWhere(upstream: self, predicate: predicate)
    }
    public func tryFirst(where predicate: @escaping (Output) throws -> Bool) -> Publishers.TryFirstWhere<Self> {
        return Publishers.TryFirstWhere(upstream: self, predicate: predicate)
    }
    public func last() -> Publishers.Last<Self> { return Publishers.Last(upstream: self) }
    public func last(where predicate: @escaping (Output) -> Bool) -> Publishers.LastWhere<Self> {
        return Publishers.LastWhere(upstream: self, predicate: predicate)
    }
    public func tryLast(where predicate: @escaping (Output) throws -> Bool) -> Publishers.TryLastWhere<Self> {
        return Publishers.TryLastWhere(upstream: self, predicate: predicate)
    }
    public func count() -> Publishers.Count<Self> { return Publishers.Count(upstream: self) }
    public func collect() -> Publishers.Collect<Self> { return Publishers.Collect(upstream: self) }
    public func collect(_ count: Int) -> Publishers.CollectByCount<Self> {
        return Publishers.CollectByCount(upstream: self, count: count)
    }
    public func collect<S: Scheduler>(_ strategy: Publishers.TimeGroupingStrategy<S>, options: S.SchedulerOptions? = nil) -> Publishers.CollectByTime<Self, S> {
        return Publishers.CollectByTime(upstream: self, strategy: strategy, options: options)
    }
    public func ignoreOutput() -> Publishers.IgnoreOutput<Self> { return Publishers.IgnoreOutput(upstream: self) }
    public func allSatisfy(_ predicate: @escaping (Output) -> Bool) -> Publishers.AllSatisfy<Self> {
        return Publishers.AllSatisfy(upstream: self, predicate: predicate)
    }
    public func tryAllSatisfy(_ predicate: @escaping (Output) throws -> Bool) -> Publishers.TryAllSatisfy<Self> {
        return Publishers.TryAllSatisfy(upstream: self, predicate: predicate)
    }
    public func contains(where predicate: @escaping (Output) -> Bool) -> Publishers.ContainsWhere<Self> {
        return Publishers.ContainsWhere(upstream: self, predicate: predicate)
    }
    public func tryContains(where predicate: @escaping (Output) throws -> Bool) -> Publishers.TryContainsWhere<Self> {
        return Publishers.TryContainsWhere(upstream: self, predicate: predicate)
    }
    public func min(by areInIncreasingOrder: @escaping (Output, Output) -> Bool) -> Publishers.Comparison<Self> {
        return Publishers.Comparison(upstream: self, areInIncreasingOrder: areInIncreasingOrder)
    }
    public func tryMin(by areInIncreasingOrder: @escaping (Output, Output) throws -> Bool) -> Publishers.TryComparison<Self> {
        return Publishers.TryComparison(upstream: self, areInIncreasingOrder: areInIncreasingOrder)
    }
    public func max(by areInIncreasingOrder: @escaping (Output, Output) -> Bool) -> Publishers.Comparison<Self> {
        return Publishers.Comparison(upstream: self, areInIncreasingOrder: { areInIncreasingOrder($1, $0) })
    }
    public func tryMax(by areInIncreasingOrder: @escaping (Output, Output) throws -> Bool) -> Publishers.TryComparison<Self> {
        return Publishers.TryComparison(upstream: self, areInIncreasingOrder: { try areInIncreasingOrder($1, $0) })
    }
    public func replaceEmpty(with output: Output) -> Publishers.ReplaceEmpty<Self> {
        return Publishers.ReplaceEmpty(upstream: self, output: output)
    }
    public func replaceError(with output: Output) -> Publishers.ReplaceError<Self> {
        return Publishers.ReplaceError(upstream: self, output: output)
    }
    public func replaceNil<T>(with output: T) -> Publishers.Map<Self, T> where Self.Output == T? {
        return Publishers.Map(upstream: self, transform: { $0 ?? output })
    }
    public func mapError<E: Error>(_ transform: @escaping (Self.Failure) -> E) -> Publishers.MapError<Self, E> {
        return Publishers.MapError(upstream: self, transform: transform)
    }
    public func `catch`<P: Publisher>(_ handler: @escaping (Self.Failure) -> P) -> Publishers.Catch<Self, P> where P: Publisher, Self.Output == P.Output {
        return Publishers.Catch(upstream: self, handler: handler)
    }
    public func tryCatch<P: Publisher>(_ handler: @escaping (Self.Failure) throws -> P) -> Publishers.TryCatch<Self, P> where P: Publisher, Self.Output == P.Output {
        return Publishers.TryCatch(upstream: self, handler: handler)
    }
    public func retry(_ retries: Int) -> Publishers.Retry<Self> {
        return Publishers.Retry(upstream: self, retries: retries)
    }
    public func buffer(size: Int, prefetch: Publishers.PrefetchStrategy, whenFull: Publishers.BufferingStrategy<Self.Failure>) -> Publishers.Buffer<Self> {
        return Publishers.Buffer(upstream: self, size: size, prefetch: prefetch, whenFull: whenFull)
    }
    public func print(_ prefix: String = "", to stream: (any TextOutputStream)? = nil) -> Publishers.Print<Self> {
        return Publishers.Print(upstream: self, prefix: prefix, to: stream)
    }
    public func handleEvents(receiveSubscription: ((any Subscription) -> Void)? = nil, receiveOutput: ((Self.Output) -> Void)? = nil, receiveCompletion: ((Subscribers.Completion<Self.Failure>) -> Void)? = nil, receiveCancel: (() -> Void)? = nil, receiveRequest: ((Subscribers.Demand) -> Void)? = nil) -> Publishers.HandleEvents<Self> {
        return Publishers.HandleEvents(upstream: self, receiveSubscription: receiveSubscription, receiveOutput: receiveOutput, receiveCompletion: receiveCompletion, receiveCancel: receiveCancel, receiveRequest: receiveRequest)
    }
    public func breakpoint(receiveSubscription: ((any Subscription) -> Bool)? = nil, receiveOutput: ((Self.Output) -> Bool)? = nil, receiveCompletion: ((Subscribers.Completion<Self.Failure>) -> Bool)? = nil) -> Publishers.Breakpoint<Self> {
        return Publishers.Breakpoint(upstream: self, receiveSubscription: receiveSubscription, receiveOutput: receiveOutput, receiveCompletion: receiveCompletion)
    }
    public func breakpointOnError() -> Publishers.Breakpoint<Self> {
        return Publishers.Breakpoint(upstream: self, receiveSubscription: nil, receiveOutput: nil, receiveCompletion: { c in if case .failure = c { return true }; return false })
    }
    public func assertNoFailure(_ prefix: String = "", file: StaticString = #file, line: UInt = #line) -> Publishers.AssertNoFailure<Self> {
        return Publishers.AssertNoFailure(upstream: self, prefix: prefix, file: file, line: line)
    }
    public func decode<Item: Decodable, Coder: TopLevelDecoder>(type: Item.Type, decoder: Coder) -> Publishers.Decode<Self, Item, Coder> where Self.Output == Coder.Input {
        return Publishers.Decode(upstream: self, decoder: decoder)
    }
    public func eraseToAnyPublisher() -> AnyPublisher<Self.Output, Self.Failure> {
        return AnyPublisher(self)
    }
    public func sink(receiveCompletion: @escaping (Subscribers.Completion<Self.Failure>) -> Void, receiveValue: @escaping (Self.Output) -> Void) -> AnyCancellable {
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
    public func assign<Root>(to keyPath: ReferenceWritableKeyPath<Root, Self.Output>, on object: Root) -> AnyCancellable {
        return sink(receiveCompletion: { _ in }, receiveValue: { v in object[keyPath: keyPath] = v })
    }
    public func subscribe<S: Subscriber>(_ subscriber: S) where S.Failure == Self.Failure, S.Input == Self.Output {
        receive(subscriber: subscriber)
    }
    public func subscribe<S: Subject>(_ subject: S) -> AnyCancellable where S.Failure == Self.Failure, S.Output == Self.Output {
        return sink(receiveCompletion: { subject.send(completion: $0) }, receiveValue: { subject.send($0) })
    }

    // merge
    public func merge<P: Publisher>(with other: P) -> Publishers.Merge<Self, P> where P: Publisher, Self.Failure == P.Failure, Self.Output == P.Output {
        return Publishers.Merge(self, other)
    }
    public func merge<B: Publisher, C: Publisher>(with b: B, _ c: C) -> Publishers.Merge3<Self, B, C> where B.Output == Self.Output, B.Failure == Self.Failure, B.Output == C.Output, B.Failure == C.Failure {
        return Publishers.Merge3(self, b, c)
    }
    public func merge<B: Publisher, C: Publisher, D: Publisher>(with b: B, _ c: C, _ d: D) -> Publishers.Merge4<Self, B, C, D> where Self.Output == B.Output, Self.Failure == B.Failure, B.Output == C.Output, B.Failure == C.Failure, C.Output == D.Output, C.Failure == D.Failure {
        return Publishers.Merge4(self, b, c, d)
    }
    public func merge<B: Publisher, C: Publisher, D: Publisher, E: Publisher>(with b: B, _ c: C, _ d: D, _ e: E) -> Publishers.Merge5<Self, B, C, D, E> where Self.Output == B.Output, Self.Failure == B.Failure, B.Output == C.Output, B.Failure == C.Failure, C.Output == D.Output, C.Failure == D.Failure, D.Output == E.Output, D.Failure == E.Failure {
        return Publishers.Merge5(self, b, c, d, e)
    }
    public func merge<B: Publisher, C: Publisher, D: Publisher, E: Publisher, F: Publisher>(with b: B, _ c: C, _ d: D, _ e: E, _ f: F) -> Publishers.Merge6<Self, B, C, D, E, F> where Self.Output == B.Output, Self.Failure == B.Failure, B.Output == C.Output, B.Failure == C.Failure, C.Output == D.Output, C.Failure == D.Failure, D.Output == E.Output, D.Failure == E.Failure, E.Output == F.Output, E.Failure == F.Failure {
        return Publishers.Merge6(self, b, c, d, e, f)
    }
    public func merge<B: Publisher, C: Publisher, D: Publisher, E: Publisher, F: Publisher, G: Publisher>(with b: B, _ c: C, _ d: D, _ e: E, _ f: F, _ g: G) -> Publishers.Merge7<Self, B, C, D, E, F, G> where Self.Output == B.Output, Self.Failure == B.Failure, B.Output == C.Output, B.Failure == C.Failure, C.Output == D.Output, C.Failure == D.Failure, D.Output == E.Output, D.Failure == E.Failure, E.Output == F.Output, E.Failure == F.Failure, F.Output == G.Output, F.Failure == G.Failure {
        return Publishers.Merge7(self, b, c, d, e, f, g)
    }
    public func merge<B: Publisher, C: Publisher, D: Publisher, E: Publisher, F: Publisher, G: Publisher, H: Publisher>(with b: B, _ c: C, _ d: D, _ e: E, _ f: F, _ g: G, _ h: H) -> Publishers.Merge8<Self, B, C, D, E, F, G, H> where Self.Output == B.Output, Self.Failure == B.Failure, B.Output == C.Output, B.Failure == C.Failure, C.Output == D.Output, C.Failure == D.Failure, D.Output == E.Output, D.Failure == E.Failure, E.Output == F.Output, E.Failure == F.Failure, F.Output == G.Output, F.Failure == G.Failure, G.Output == H.Output, G.Failure == H.Failure {
        return Publishers.Merge8(self, b, c, d, e, f, g, h)
    }
    public func merge(with other: Self) -> Publishers.MergeMany<Self> {
        return Publishers.MergeMany([self, other])
    }

    // combineLatest
    public func combineLatest<P: Publisher>(_ other: P) -> Publishers.CombineLatest<Self, P> where P: Publisher, Self.Failure == P.Failure {
        return Publishers.CombineLatest(self, other)
    }
    public func combineLatest<P: Publisher, T>(_ other: P, _ transform: @escaping (Self.Output, P.Output) -> T) -> Publishers.Map<Publishers.CombineLatest<Self, P>, T> where P: Publisher, Self.Failure == P.Failure {
        return Publishers.CombineLatest(self, other).map(transform)
    }
    public func combineLatest<P: Publisher, Q: Publisher>(_ publisher1: P, _ publisher2: Q) -> Publishers.CombineLatest3<Self, P, Q> where P: Publisher, Q: Publisher, Self.Failure == P.Failure, P.Failure == Q.Failure {
        return Publishers.CombineLatest3(self, publisher1, publisher2)
    }
    public func combineLatest<P: Publisher, Q: Publisher, T>(_ publisher1: P, _ publisher2: Q, _ transform: @escaping (Self.Output, P.Output, Q.Output) -> T) -> Publishers.Map<Publishers.CombineLatest3<Self, P, Q>, T> where P: Publisher, Q: Publisher, Self.Failure == P.Failure, P.Failure == Q.Failure {
        return Publishers.CombineLatest3(self, publisher1, publisher2).map(transform)
    }
    public func combineLatest<P: Publisher, Q: Publisher, R: Publisher>(_ publisher1: P, _ publisher2: Q, _ publisher3: R) -> Publishers.CombineLatest4<Self, P, Q, R> where P: Publisher, Q: Publisher, R: Publisher, Self.Failure == P.Failure, P.Failure == Q.Failure, Q.Failure == R.Failure {
        return Publishers.CombineLatest4(self, publisher1, publisher2, publisher3)
    }
    public func combineLatest<P: Publisher, Q: Publisher, R: Publisher, T>(_ publisher1: P, _ publisher2: Q, _ publisher3: R, _ transform: @escaping (Self.Output, P.Output, Q.Output, R.Output) -> T) -> Publishers.Map<Publishers.CombineLatest4<Self, P, Q, R>, T> where P: Publisher, Q: Publisher, R: Publisher, Self.Failure == P.Failure, P.Failure == Q.Failure, Q.Failure == R.Failure {
        return Publishers.CombineLatest4(self, publisher1, publisher2, publisher3).map(transform)
    }

    // zip
    public func zip<P: Publisher>(_ other: P) -> Publishers.Zip<Self, P> where P: Publisher, Self.Failure == P.Failure {
        return Publishers.Zip(self, other)
    }
    public func zip<P: Publisher, T>(_ other: P, _ transform: @escaping (Self.Output, P.Output) -> T) -> Publishers.Map<Publishers.Zip<Self, P>, T> where P: Publisher, Self.Failure == P.Failure {
        return Publishers.Zip(self, other).map(transform)
    }
    public func zip<P: Publisher, Q: Publisher>(_ publisher1: P, _ publisher2: Q) -> Publishers.Zip3<Self, P, Q> where P: Publisher, Q: Publisher, Self.Failure == P.Failure, P.Failure == Q.Failure {
        return Publishers.Zip3(self, publisher1, publisher2)
    }
    public func zip<P: Publisher, Q: Publisher, T>(_ publisher1: P, _ publisher2: Q, _ transform: @escaping (Self.Output, P.Output, Q.Output) -> T) -> Publishers.Map<Publishers.Zip3<Self, P, Q>, T> where P: Publisher, Q: Publisher, Self.Failure == P.Failure, P.Failure == Q.Failure {
        return Publishers.Zip3(self, publisher1, publisher2).map(transform)
    }
    public func zip<P: Publisher, Q: Publisher, R: Publisher>(_ publisher1: P, _ publisher2: Q, _ publisher3: R) -> Publishers.Zip4<Self, P, Q, R> where P: Publisher, Q: Publisher, R: Publisher, Self.Failure == P.Failure, P.Failure == Q.Failure, Q.Failure == R.Failure {
        return Publishers.Zip4(self, publisher1, publisher2, publisher3)
    }
    public func zip<P: Publisher, Q: Publisher, R: Publisher, T>(_ publisher1: P, _ publisher2: Q, _ publisher3: R, _ transform: @escaping (Self.Output, P.Output, Q.Output, R.Output) -> T) -> Publishers.Map<Publishers.Zip4<Self, P, Q, R>, T> where P: Publisher, Q: Publisher, R: Publisher, Self.Failure == P.Failure, P.Failure == Q.Failure, Q.Failure == R.Failure {
        return Publishers.Zip4(self, publisher1, publisher2, publisher3).map(transform)
    }

    // prepend / append
    public func prepend<P: Publisher>(_ publisher: P) -> Publishers.Concatenate<P, Self> where P: Publisher, Self.Failure == P.Failure, Self.Output == P.Output {
        return Publishers.Concatenate(prefix: publisher, suffix: self)
    }
    public func append<P: Publisher>(_ publisher: P) -> Publishers.Concatenate<Self, P> where P: Publisher, Self.Failure == P.Failure, Self.Output == P.Output {
        return Publishers.Concatenate(prefix: self, suffix: publisher)
    }
    public func prepend(_ elements: Self.Output...) -> Publishers.Concatenate<Publishers.Sequence<[Self.Output], Self.Failure>, Self> {
        return Publishers.Concatenate(prefix: Publishers.Sequence(sequence: elements), suffix: self)
    }
    public func prepend<S: Swift.Sequence>(_ elements: S) -> Publishers.Concatenate<Publishers.Sequence<S, Self.Failure>, Self> where Self.Output == S.Element {
        return Publishers.Concatenate(prefix: Publishers.Sequence(sequence: elements), suffix: self)
    }
    public func append(_ elements: Self.Output...) -> Publishers.Concatenate<Self, Publishers.Sequence<[Self.Output], Self.Failure>> {
        return Publishers.Concatenate(prefix: self, suffix: Publishers.Sequence(sequence: elements))
    }
    public func append<S: Swift.Sequence>(_ elements: S) -> Publishers.Concatenate<Self, Publishers.Sequence<S, Self.Failure>> where Self.Output == S.Element {
        return Publishers.Concatenate(prefix: self, suffix: Publishers.Sequence(sequence: elements))
    }

    // multicast
    public func multicast<S: Subject>(_ createSubject: @escaping () -> S) -> Publishers.Multicast<Self, S> where S: Subject, Self.Failure == S.Failure, Self.Output == S.Output {
        return Publishers.Multicast(upstream: self, createSubject: createSubject)
    }
    public func multicast<S: Subject>(subject: S) -> Publishers.Multicast<Self, S> where S: Subject, Self.Failure == S.Failure, Self.Output == S.Output {
        return Publishers.Multicast(upstream: self, createSubject: { subject })
    }
}

// Output: Encodable constrained
extension Publisher where Self.Output: Encodable {
    public func encode<Coder: TopLevelEncoder>(encoder: Coder) -> Publishers.Encode<Self, Coder> where Coder: TopLevelEncoder {
        return Publishers.Encode(upstream: self, encoder: encoder)
    }
}

// Failure == Never constrained single-arg sink
extension Publisher where Failure == Never {
    public func sink(receiveValue: @escaping (Self.Output) -> Void) -> AnyCancellable {
        return sink(receiveCompletion: { _ in }, receiveValue: receiveValue)
    }
}

// Output: Equatable constrained
extension Publisher where Self.Output: Equatable {
    public func removeDuplicates() -> Publishers.RemoveDuplicates<Self> {
        return Publishers.RemoveDuplicates(upstream: self, predicate: { $0 == $1 })
    }
    public func contains(_ output: Self.Output) -> Publishers.Contains<Self> {
        return Publishers.Contains(upstream: self, output: output)
    }
}

// Output: Comparable constrained
extension Publisher where Self.Output: Comparable {
    public func min() -> Publishers.Comparison<Self> { return Publishers.Comparison(upstream: self, areInIncreasingOrder: { $0 < $1 }) }
    public func max() -> Publishers.Comparison<Self> { return Publishers.Comparison(upstream: self, areInIncreasingOrder: { $1 < $0 }) }
}

// Output: Encodable constrained (declared above already with where Output: Encodable compatible)

// Failure == Never constrained
extension Publisher where Self.Failure == Never {
    public func setFailureType<E: Error>(to failureType: E.Type) -> Publishers.SetFailureType<Self, E> {
        return Publishers.SetFailureType<Self, E>(upstream: self)
    }
    public func assign(to published: inout Published<Self.Output>.Publisher) {
        let box = published.box
        let sub = AnySubscriber<Self.Output, Self.Failure>(
            receiveSubscription: { $0.request(.unlimited) },
            receiveValue: { v in
                box.value = v
                box.publisher.send()
                _dwNotifyObjectWillChange()
                return .unlimited
            },
            receiveCompletion: { _ in })
        receive(subscriber: sub)
    }
    public func makeConnectable() -> Publishers.MakeConnectable<Self> {
        return Publishers.MakeConnectable(upstream: self)
    }
    public func flatMap<P: Publisher>(maxPublishers: Subscribers.Demand = .unlimited, _ transform: @escaping (Self.Output) -> P) -> Publishers.FlatMap<P, Publishers.SetFailureType<Self, P.Failure>> where P: Publisher {
        return Publishers.FlatMap(upstream: Publishers.SetFailureType<Self, P.Failure>(upstream: self), maxPublishers: maxPublishers, transform: transform)
    }
    public func flatMap<P: Publisher>(maxPublishers: Subscribers.Demand = .unlimited, _ transform: @escaping (Self.Output) -> P) -> Publishers.FlatMap<P, Self> where P: Publisher, P.Failure == Never {
        return Publishers.FlatMap(upstream: self, maxPublishers: maxPublishers, transform: transform)
    }
}

extension Publisher where Self.Failure == Never, Self.Output: Publisher {
    public func switchToLatest() -> Publishers.SwitchToLatest<Self.Output, Publishers.SetFailureType<Self, Self.Output.Failure>> {
        return Publishers.SwitchToLatest(upstream: Publishers.SetFailureType<Self, Self.Output.Failure>(upstream: self))
    }
}

extension Publisher where Self.Failure == Never, Self.Output: Publisher, Self.Output.Failure == Never {
    public func switchToLatest() -> Publishers.SwitchToLatest<Self.Output, Self> {
        return Publishers.SwitchToLatest(upstream: self)
    }
}

extension Publisher {
    public func switchToLatest() -> Publishers.SwitchToLatest<Self.Output, Self> where Self.Output: Publisher, Self.Failure == Self.Output.Failure {
        return Publishers.SwitchToLatest(upstream: self)
    }
    public func switchToLatest() -> Publishers.SwitchToLatest<Publishers.SetFailureType<Self.Output, Self.Failure>, Publishers.Map<Self, Publishers.SetFailureType<Self.Output, Self.Failure>>> where Self.Output: Publisher, Self.Output.Failure == Never {
        let mapped = self.map { Publishers.SetFailureType<Self.Output, Self.Failure>(upstream: $0) }
        return Publishers.SwitchToLatest(upstream: mapped)
    }
}

// Generic Failure == Output.Failure switchToLatest and flatMap overloads.
extension Publisher {
    public func flatMap<T, P: Publisher>(maxPublishers: Subscribers.Demand = .unlimited, _ transform: @escaping (Self.Output) -> P) -> Publishers.FlatMap<P, Self> where T == P.Output, Self.Failure == P.Failure {
        return Publishers.FlatMap(upstream: self, maxPublishers: maxPublishers, transform: transform)
    }
    public func flatMap<P: Publisher>(maxPublishers: Subscribers.Demand = .unlimited, _ transform: @escaping (Self.Output) -> P) -> Publishers.FlatMap<Publishers.SetFailureType<P, Self.Failure>, Self> where P: Publisher, P.Failure == Never {
        return Publishers.FlatMap(upstream: self, maxPublishers: maxPublishers, transform: { Publishers.SetFailureType<P, Self.Failure>(upstream: transform($0)) })
    }
}

// ---- helper implementations ------------------------------------------------

func _dwMap<U: Publisher, T, S: Subscriber>(_ upstream: U, _ transform: @escaping (U.Output) -> T, _ sub: S) where S.Input == T, S.Failure == U.Failure {
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in sub.receive(transform(v)) },
        receiveCompletion: { c in sub.receive(completion: c) }))
}

func _dwTryMap<U: Publisher, T, S: Subscriber>(_ upstream: U, _ transform: @escaping (U.Output) throws -> T, _ sub: S) where S.Input == T, S.Failure == Error {
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in
            do { return sub.receive(try transform(v)) }
            catch { sub.receive(completion: .failure(error)); return .none }
        },
        receiveCompletion: { c in
            switch c {
            case .finished: sub.receive(completion: .finished)
            case .failure(let e): sub.receive(completion: .failure(e))
            }
        }))
}

func _dwFilter<U: Publisher, S: Subscriber>(_ upstream: U, _ isIncluded: @escaping (U.Output) -> Bool, _ sub: S) where S.Input == U.Output, S.Failure == U.Failure {
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in isIncluded(v) ? sub.receive(v) : .unlimited },
        receiveCompletion: { c in sub.receive(completion: c) }))
}

func _dwTryFilter<U: Publisher, S: Subscriber>(_ upstream: U, _ isIncluded: @escaping (U.Output) throws -> Bool, _ sub: S) where S.Input == U.Output, S.Failure == Error {
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in
            do { return try isIncluded(v) ? sub.receive(v) : .unlimited }
            catch { sub.receive(completion: .failure(error)); return .none }
        },
        receiveCompletion: { c in
            switch c {
            case .finished: sub.receive(completion: .finished)
            case .failure(let e): sub.receive(completion: .failure(e))
            }
        }))
}

func _dwCompactMap<U: Publisher, T, S: Subscriber>(_ upstream: U, _ transform: @escaping (U.Output) -> T?, _ sub: S) where S.Input == T, S.Failure == U.Failure {
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in if let t = transform(v) { return sub.receive(t) }; return .unlimited },
        receiveCompletion: { c in sub.receive(completion: c) }))
}

func _dwTryCompactMap<U: Publisher, T, S: Subscriber>(_ upstream: U, _ transform: @escaping (U.Output) throws -> T?, _ sub: S) where S.Input == T, S.Failure == Error {
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in
            do { if let t = try transform(v) { return sub.receive(t) }; return .unlimited }
            catch { sub.receive(completion: .failure(error)); return .none }
        },
        receiveCompletion: { c in
            switch c {
            case .finished: sub.receive(completion: .finished)
            case .failure(let e): sub.receive(completion: .failure(e))
            }
        }))
}

func _dwReduce<U: Publisher, T, S: Subscriber>(_ upstream: U, _ initial: T, _ next: @escaping (T, U.Output) -> T, _ sub: S) where S.Input == T, S.Failure == U.Failure {
    var acc = initial
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in acc = next(acc, v); return .unlimited },
        receiveCompletion: { c in
            if case .finished = c { _ = sub.receive(acc) }
            sub.receive(completion: c)
        }))
}

func _dwTryReduce<U: Publisher, T, S: Subscriber>(_ upstream: U, _ initial: T, _ next: @escaping (T, U.Output) throws -> T, _ sub: S) where S.Input == T, S.Failure == Error {
    var acc = initial
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in
            do { acc = try next(acc, v); return .unlimited }
            catch { sub.receive(completion: .failure(error)); return .none }
        },
        receiveCompletion: { c in
            switch c {
            case .finished: _ = sub.receive(acc); sub.receive(completion: .finished)
            case .failure(let e): sub.receive(completion: .failure(e))
            }
        }))
}

func _dwScan<U: Publisher, T, S: Subscriber>(_ upstream: U, _ initial: T, _ next: @escaping (T, U.Output) -> T, _ sub: S) where S.Input == T, S.Failure == U.Failure {
    var acc = initial
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in acc = next(acc, v); return sub.receive(acc) },
        receiveCompletion: { c in sub.receive(completion: c) }))
}

func _dwTryScan<U: Publisher, T, S: Subscriber>(_ upstream: U, _ initial: T, _ next: @escaping (T, U.Output) throws -> T, _ sub: S) where S.Input == T, S.Failure == Error {
    var acc = initial
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in
            do { acc = try next(acc, v); return sub.receive(acc) }
            catch { sub.receive(completion: .failure(error)); return .none }
        },
        receiveCompletion: { c in
            switch c {
            case .finished: sub.receive(completion: .finished)
            case .failure(let e): sub.receive(completion: .failure(e))
            }
        }))
}

func _dwRemoveDuplicates<U: Publisher, S: Subscriber>(_ upstream: U, _ predicate: @escaping (U.Output, U.Output) -> Bool, _ sub: S) where S.Input == U.Output, S.Failure == U.Failure {
    var last: U.Output? = nil
    var hasLast = false
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in
            if hasLast, let l = last, predicate(l, v) { return .unlimited }
            last = v; hasLast = true
            return sub.receive(v)
        },
        receiveCompletion: { c in sub.receive(completion: c) }))
}

func _dwTryRemoveDuplicates<U: Publisher, S: Subscriber>(_ upstream: U, _ predicate: @escaping (U.Output, U.Output) throws -> Bool, _ sub: S) where S.Input == U.Output, S.Failure == Error {
    var last: U.Output? = nil
    var hasLast = false
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in
            do {
                if hasLast, let l = last, try predicate(l, v) { return .unlimited }
                last = v; hasLast = true
                return sub.receive(v)
            } catch { sub.receive(completion: .failure(error)); return .none }
        },
        receiveCompletion: { c in
            switch c {
            case .finished: sub.receive(completion: .finished)
            case .failure(let e): sub.receive(completion: .failure(e))
            }
        }))
}

func _dwDrop<U: Publisher, S: Subscriber>(_ upstream: U, _ count: Int, _ sub: S) where S.Input == U.Output, S.Failure == U.Failure {
    var remaining = count
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in
            if remaining > 0 { remaining -= 1; return .unlimited }
            return sub.receive(v)
        },
        receiveCompletion: { c in sub.receive(completion: c) }))
}

func _dwDropWhile<U: Publisher, S: Subscriber>(_ upstream: U, _ predicate: @escaping (U.Output) -> Bool, _ sub: S) where S.Input == U.Output, S.Failure == U.Failure {
    var dropping = true
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in
            if dropping { if predicate(v) { return .unlimited }; dropping = false }
            return sub.receive(v)
        },
        receiveCompletion: { c in sub.receive(completion: c) }))
}

func _dwTryDropWhile<U: Publisher, S: Subscriber>(_ upstream: U, _ predicate: @escaping (U.Output) throws -> Bool, _ sub: S) where S.Input == U.Output, S.Failure == Error {
    var dropping = true
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in
            do {
                if dropping { if try predicate(v) { return .unlimited }; dropping = false }
                return sub.receive(v)
            } catch { sub.receive(completion: .failure(error)); return .none }
        },
        receiveCompletion: { c in
            switch c {
            case .finished: sub.receive(completion: .finished)
            case .failure(let e): sub.receive(completion: .failure(e))
            }
        }))
}

func _dwDropUntilOutput<U: Publisher, O: Publisher, S: Subscriber>(_ upstream: U, _ other: O, _ sub: S) where S.Input == U.Output, S.Failure == U.Failure {
    var open = false
    var done = false
    other.receive(subscriber: AnySubscriber<O.Output, O.Failure>(
        receiveSubscription: { $0.request(.unlimited) },
        receiveValue: { _ in open = true; return .unlimited },
        receiveCompletion: { _ in }))
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in
            if done { return .none }
            if !open { return .unlimited }
            return sub.receive(v)
        },
        receiveCompletion: { c in if !done { done = true; sub.receive(completion: c) } }))
}

func _dwPrefixWhile<U: Publisher, S: Subscriber>(_ upstream: U, _ predicate: @escaping (U.Output) -> Bool, _ sub: S) where S.Input == U.Output, S.Failure == U.Failure {
    var done = false
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in
            if done { return .none }
            if predicate(v) { return sub.receive(v) }
            done = true
            sub.receive(completion: .finished)
            return .none
        },
        receiveCompletion: { c in if !done { sub.receive(completion: c) } }))
}

func _dwTryPrefixWhile<U: Publisher, S: Subscriber>(_ upstream: U, _ predicate: @escaping (U.Output) throws -> Bool, _ sub: S) where S.Input == U.Output, S.Failure == Error {
    var done = false
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in
            do {
                if done { return .none }
                if try predicate(v) { return sub.receive(v) }
                done = true
                sub.receive(completion: .finished)
                return .none
            } catch { sub.receive(completion: .failure(error)); return .none }
        },
        receiveCompletion: { c in
            if done { return }
            switch c {
            case .finished: sub.receive(completion: .finished)
            case .failure(let e): sub.receive(completion: .failure(e))
            }
        }))
}

func _dwPrefixUntilOutput<U: Publisher, O: Publisher, S: Subscriber>(_ upstream: U, _ other: O, _ sub: S) where S.Input == U.Output, S.Failure == U.Failure {
    var done = false
    other.receive(subscriber: AnySubscriber<O.Output, O.Failure>(
        receiveSubscription: { $0.request(.unlimited) },
        receiveValue: { _ in
            if !done { done = true; sub.receive(completion: .finished) }
            return .unlimited
        },
        receiveCompletion: { _ in }))
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in if done { return .none }; return sub.receive(v) },
        receiveCompletion: { c in if !done { done = true; sub.receive(completion: c) } }))
}

func _dwOutput<U: Publisher, S: Subscriber>(_ upstream: U, _ range: CountableRange<Int>, _ sub: S) where S.Input == U.Output, S.Failure == U.Failure {
    var n = 0
    var done = false
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in
            if done { return .none }
            let hit = range.contains(n)
            n += 1
            if hit {
                _ = sub.receive(v)
                if n >= range.upperBound {
                    done = true
                    sub.receive(completion: .finished)
                    return .none
                }
                return .unlimited
            }
            return .unlimited
        },
        receiveCompletion: { c in if !done { done = true; sub.receive(completion: c) } }))
}

func _dwFirst<U: Publisher, S: Subscriber>(_ upstream: U, _ sub: S) where S.Input == U.Output, S.Failure == U.Failure {
    var done = false
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in
            if done { return .none }
            done = true
            _ = sub.receive(v)
            sub.receive(completion: .finished)
            return .none
        },
        receiveCompletion: { c in if !done { done = true; sub.receive(completion: c) } }))
}

func _dwFirstWhere<U: Publisher, S: Subscriber>(_ upstream: U, _ predicate: @escaping (U.Output) -> Bool, _ sub: S) where S.Input == U.Output, S.Failure == U.Failure {
    var done = false
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in
            if done { return .none }
            if predicate(v) {
                done = true
                _ = sub.receive(v)
                sub.receive(completion: .finished)
                return .none
            }
            return .unlimited
        },
        receiveCompletion: { c in if !done { done = true; sub.receive(completion: c) } }))
}

func _dwTryFirstWhere<U: Publisher, S: Subscriber>(_ upstream: U, _ predicate: @escaping (U.Output) throws -> Bool, _ sub: S) where S.Input == U.Output, S.Failure == Error {
    var done = false
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in
            do {
                if done { return .none }
                if try predicate(v) {
                    done = true
                    _ = sub.receive(v)
                    sub.receive(completion: .finished)
                    return .none
                }
                return .unlimited
            } catch { sub.receive(completion: .failure(error)); return .none }
        },
        receiveCompletion: { c in
            if done { return }
            switch c {
            case .finished: sub.receive(completion: .finished)
            case .failure(let e): sub.receive(completion: .failure(e))
            }
        }))
}

func _dwLast<U: Publisher, S: Subscriber>(_ upstream: U, _ sub: S) where S.Input == U.Output, S.Failure == U.Failure {
    var lastVal: U.Output? = nil
    var has = false
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in lastVal = v; has = true; return .unlimited },
        receiveCompletion: { c in
            if case .finished = c, has, let l = lastVal { _ = sub.receive(l) }
            sub.receive(completion: c)
        }))
}

func _dwLastWhere<U: Publisher, S: Subscriber>(_ upstream: U, _ predicate: @escaping (U.Output) -> Bool, _ sub: S) where S.Input == U.Output, S.Failure == U.Failure {
    var lastVal: U.Output? = nil
    var has = false
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in if predicate(v) { lastVal = v; has = true }; return .unlimited },
        receiveCompletion: { c in
            if case .finished = c, has, let l = lastVal { _ = sub.receive(l) }
            sub.receive(completion: c)
        }))
}

func _dwTryLastWhere<U: Publisher, S: Subscriber>(_ upstream: U, _ predicate: @escaping (U.Output) throws -> Bool, _ sub: S) where S.Input == U.Output, S.Failure == Error {
    var lastVal: U.Output? = nil
    var has = false
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in
            do { if try predicate(v) { lastVal = v; has = true }; return .unlimited }
            catch { sub.receive(completion: .failure(error)); return .none }
        },
        receiveCompletion: { c in
            switch c {
            case .finished:
                if has, let l = lastVal { _ = sub.receive(l) }
                sub.receive(completion: .finished)
            case .failure(let e): sub.receive(completion: .failure(e))
            }
        }))
}

func _dwCount<U: Publisher, S: Subscriber>(_ upstream: U, _ sub: S) where S.Input == Int, S.Failure == U.Failure {
    var n = 0
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { _ in n += 1; return .unlimited },
        receiveCompletion: { c in
            if case .finished = c { _ = sub.receive(n) }
            sub.receive(completion: c)
        }))
}

func _dwCollect<U: Publisher, S: Subscriber>(_ upstream: U, _ sub: S) where S.Input == [U.Output], S.Failure == U.Failure {
    var items: [U.Output] = []
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in items.append(v); return .unlimited },
        receiveCompletion: { c in
            if case .finished = c { _ = sub.receive(items) }
            sub.receive(completion: c)
        }))
}

func _dwCollectByCount<U: Publisher, S: Subscriber>(_ upstream: U, _ count: Int, _ sub: S) where S.Input == [U.Output], S.Failure == U.Failure {
    var buf: [U.Output] = []
    let n = max(1, count)
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in
            buf.append(v)
            if buf.count >= n { let out = buf; buf = []; _ = sub.receive(out) }
            return .unlimited
        },
        receiveCompletion: { c in
            if case .finished = c, !buf.isEmpty { _ = sub.receive(buf) }
            sub.receive(completion: c)
        }))
}

func _dwCollectByTime<U: Publisher, C: Scheduler, S: Subscriber>(_ upstream: U, _ strategy: Publishers.TimeGroupingStrategy<C>, _ options: C.SchedulerOptions?, _ sub: S) where S.Input == [U.Output], S.Failure == U.Failure {
    var buf: [U.Output] = []
    var finished = false
    let lock = _CombineLock()
    func flush() {
        let out: [U.Output] = lock.withLock { let o = buf; buf = []; return o }
        if !out.isEmpty { _ = sub.receive(out) }
    }
    var ctx: C
    var stride: C.SchedulerTimeType.Stride
    var limit: Int? = nil
    switch strategy {
    case .byTime(let c, let s): ctx = c; stride = s
    case .byTimeOrCount(let c, let s, let n): ctx = c; stride = s; limit = n
    }
    func startTimer() {
        let st = stride
        _ = ctx.schedule(after: ctx.now.advanced(by: st), tolerance: ctx.minimumTolerance, options: options) {
            let done: Bool = lock.withLock {
                if finished { return true }
                return false
            }
            if done { return }
            flush()
            if !lock.withLock({ finished }) { startTimer() }
        }
    }
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { s in sub.receive(subscription: s); startTimer() },
        receiveValue: { v in
            var emit = false
            lock.withLock {
                buf.append(v)
                if let l = limit, buf.count >= l { emit = true }
            }
            if emit { flush() }
            return .unlimited
        },
        receiveCompletion: { c in
            lock.withLock { finished = true }
            flush()
            sub.receive(completion: c)
        }))
}

func _dwIgnoreOutput<U: Publisher, S: Subscriber>(_ upstream: U, _ sub: S) where S.Input == Never, S.Failure == U.Failure {
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { _ in .unlimited },
        receiveCompletion: { sub.receive(completion: $0) }))
}

func _dwAllSatisfy<U: Publisher, S: Subscriber>(_ upstream: U, _ predicate: @escaping (U.Output) -> Bool, _ sub: S) where S.Input == Bool, S.Failure == U.Failure {
    var all = true
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in if !predicate(v) { all = false }; return .unlimited },
        receiveCompletion: { c in
            if case .finished = c { _ = sub.receive(all) }
            sub.receive(completion: c)
        }))
}

func _dwTryAllSatisfy<U: Publisher, S: Subscriber>(_ upstream: U, _ predicate: @escaping (U.Output) throws -> Bool, _ sub: S) where S.Input == Bool, S.Failure == Error {
    var all = true
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in
            do { if try !predicate(v) { all = false }; return .unlimited }
            catch { sub.receive(completion: .failure(error)); return .none }
        },
        receiveCompletion: { c in
            switch c {
            case .finished: _ = sub.receive(all); sub.receive(completion: .finished)
            case .failure(let e): sub.receive(completion: .failure(e))
            }
        }))
}

func _dwContains<U: Publisher, S: Subscriber>(_ upstream: U, _ output: U.Output, _ sub: S) where S.Input == Bool, S.Failure == U.Failure, U.Output: Equatable {
    _dwContainsWhere(upstream, { $0 == output }, sub)
}

func _dwContainsWhere<U: Publisher, S: Subscriber>(_ upstream: U, _ predicate: @escaping (U.Output) -> Bool, _ sub: S) where S.Input == Bool, S.Failure == U.Failure {
    var found = false
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in if predicate(v) { found = true }; return .unlimited },
        receiveCompletion: { c in
            if case .finished = c { _ = sub.receive(found) }
            sub.receive(completion: c)
        }))
}

func _dwTryContainsWhere<U: Publisher, S: Subscriber>(_ upstream: U, _ predicate: @escaping (U.Output) throws -> Bool, _ sub: S) where S.Input == Bool, S.Failure == Error {
    var found = false
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in
            do { if try predicate(v) { found = true }; return .unlimited }
            catch { sub.receive(completion: .failure(error)); return .none }
        },
        receiveCompletion: { c in
            switch c {
            case .finished: _ = sub.receive(found); sub.receive(completion: .finished)
            case .failure(let e): sub.receive(completion: .failure(e))
            }
        }))
}

func _dwComparison<U: Publisher, S: Subscriber>(_ upstream: U, _ areInIncreasingOrder: @escaping (U.Output, U.Output) -> Bool, _ sub: S) where S.Input == U.Output, S.Failure == U.Failure {
    var best: U.Output? = nil
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in
            if let b = best { if areInIncreasingOrder(v, b) { best = v } } else { best = v }
            return .unlimited
        },
        receiveCompletion: { c in
            if case .finished = c, let b = best { _ = sub.receive(b) }
            sub.receive(completion: c)
        }))
}

func _dwTryComparison<U: Publisher, S: Subscriber>(_ upstream: U, _ areInIncreasingOrder: @escaping (U.Output, U.Output) throws -> Bool, _ sub: S) where S.Input == U.Output, S.Failure == Error {
    var best: U.Output? = nil
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in
            do {
                if let b = best { if try areInIncreasingOrder(v, b) { best = v } } else { best = v }
                return .unlimited
            } catch { sub.receive(completion: .failure(error)); return .none }
        },
        receiveCompletion: { c in
            switch c {
            case .finished:
                if let b = best { _ = sub.receive(b) }
                sub.receive(completion: .finished)
            case .failure(let e): sub.receive(completion: .failure(e))
            }
        }))
}

func _dwReplaceEmpty<U: Publisher, S: Subscriber>(_ upstream: U, _ output: U.Output, _ sub: S) where S.Input == U.Output, S.Failure == U.Failure {
    var got = false
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in got = true; return sub.receive(v) },
        receiveCompletion: { c in
            if case .finished = c, !got { _ = sub.receive(output) }
            sub.receive(completion: c)
        }))
}

func _dwReplaceError<U: Publisher, S: Subscriber>(_ upstream: U, _ output: U.Output, _ sub: S) where S.Input == U.Output, S.Failure == Never {
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in sub.receive(v) },
        receiveCompletion: { c in
            switch c {
            case .finished: sub.receive(completion: .finished)
            case .failure: _ = sub.receive(output); sub.receive(completion: .finished)
            }
        }))
}

func _dwMapError<U: Publisher, E: Error, S: Subscriber>(_ upstream: U, _ transform: @escaping (U.Failure) -> E, _ sub: S) where S.Input == U.Output, S.Failure == E {
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in sub.receive(v) },
        receiveCompletion: { c in
            switch c {
            case .finished: sub.receive(completion: .finished)
            case .failure(let e): sub.receive(completion: .failure(transform(e)))
            }
        }))
}

func _dwCatch<U: Publisher, P: Publisher, S: Subscriber>(_ upstream: U, _ handler: @escaping (U.Failure) -> P, _ sub: S) where S.Input == U.Output, S.Failure == P.Failure, P.Output == U.Output {
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in sub.receive(v) },
        receiveCompletion: { c in
            switch c {
            case .finished: sub.receive(completion: .finished)
            case .failure(let e):
                handler(e).receive(subscriber: AnySubscriber<P.Output, P.Failure>(
                    receiveSubscription: { sub.receive(subscription: $0) },
                    receiveValue: { v in sub.receive(v) },
                    receiveCompletion: { sub.receive(completion: $0) }))
            }
        }))
}

func _dwTryCatch<U: Publisher, P: Publisher, S: Subscriber>(_ upstream: U, _ handler: @escaping (U.Failure) throws -> P, _ sub: S) where S.Input == U.Output, S.Failure == Error, P.Output == U.Output {
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in sub.receive(v) },
        receiveCompletion: { c in
            switch c {
            case .finished: sub.receive(completion: .finished)
            case .failure(let e):
                do {
                    try handler(e).receive(subscriber: AnySubscriber<P.Output, P.Failure>(
                        receiveSubscription: { sub.receive(subscription: $0) },
                        receiveValue: { v in sub.receive(v) },
                        receiveCompletion: { c2 in
                            switch c2 {
                            case .finished: sub.receive(completion: .finished)
                            case .failure(let e2): sub.receive(completion: .failure(e2))
                            }
                        }))
                } catch { sub.receive(completion: .failure(error)) }
            }
        }))
}

func _dwRetry<U: Publisher, S: Subscriber>(_ upstream: U, _ retries: Int?, _ sub: S) where S.Input == U.Output, S.Failure == U.Failure {
    let maxRetries = retries ?? Int.max
    var attempt = 0
    func run() {
        var failed = false
        upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
            receiveSubscription: { s in s.request(.unlimited) },
            receiveValue: { v in sub.receive(v) },
            receiveCompletion: { c in
                switch c {
                case .finished: sub.receive(completion: .finished)
                case .failure(let e):
                    if attempt < maxRetries { attempt += 1; failed = true }
                    else { sub.receive(completion: .failure(e)) }
                }
            }))
        if failed { run() }
    }
    run()
}

func _dwBuffer<U: Publisher, S: Subscriber>(_ upstream: U, _ size: Int, _ prefetch: Publishers.PrefetchStrategy, _ whenFull: Publishers.BufferingStrategy<U.Failure>, _ sub: S) where S.Input == U.Output, S.Failure == U.Failure {
    var buf: [U.Output] = []
    var failed = false
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in
            if buf.count >= size {
                switch whenFull {
                case .dropOldest: if !buf.isEmpty { buf.removeFirst() }
                case .dropNewest: return .unlimited
                case .customError(let make):
                    sub.receive(completion: .failure(make())); failed = true; return .none
                }
            }
            buf.append(v)
            return .unlimited
        },
        receiveCompletion: { c in
            if failed { return }
            for v in buf { _ = sub.receive(v) }
            buf = []
            sub.receive(completion: c)
        }))
}

final class _PrintStream: TextOutputStream {
    var out: String = ""
    func write(_ string: String) { out += string; _dwPrintString(out); out = "" }
}

func _dwPrintString(_ s: String) { print(s, terminator: "") }

func _dwPrint<U: Publisher, S: Subscriber>(_ upstream: U, _ prefix: String, _ stream: (any TextOutputStream)?, _ sub: S) where S.Input == U.Output, S.Failure == U.Failure {
    var stream = stream
    func emit(_ s: String) {
        if var st = stream { st.write(prefix + ": " + s + "\n"); stream = st }
        else { print("\(prefix): \(s)") }
    }
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { s in
            emit("receive subscription")
            sub.receive(subscription: s)
        },
        receiveValue: { v in
            emit("receive value: (\(v))")
            return sub.receive(v)
        },
        receiveCompletion: { c in
            emit("receive completion: (\(c))")
            sub.receive(completion: c)
        }))
}

func _dwHandleEvents<U: Publisher, S: Subscriber>(_ upstream: U,
                                                 _ receiveSubscription: ((any Subscription) -> Void)?,
                                                 _ receiveOutput: ((U.Output) -> Void)?,
                                                 _ receiveCompletion: ((Subscribers.Completion<U.Failure>) -> Void)?,
                                                 _ receiveCancel: (() -> Void)?,
                                                 _ receiveRequest: ((Subscribers.Demand) -> Void)?,
                                                 _ sub: S) where S.Input == U.Output, S.Failure == U.Failure {
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { s in
            receiveSubscription?(s)
            sub.receive(subscription: s)
        },
        receiveValue: { v in receiveOutput?(v); return sub.receive(v) },
        receiveCompletion: { c in receiveCompletion?(c); sub.receive(completion: c) }))
    _ = receiveCancel
    _ = receiveRequest
}

func _dwBreakpoint<U: Publisher, S: Subscriber>(_ upstream: U,
                                               _ receiveSubscription: ((any Subscription) -> Bool)?,
                                               _ receiveOutput: ((U.Output) -> Bool)?,
                                               _ receiveCompletion: ((Subscribers.Completion<U.Failure>) -> Bool)?,
                                               _ sub: S) where S.Input == U.Output, S.Failure == U.Failure {
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { s in
            if receiveSubscription?(s) == true { _dwTrap("breakpoint: subscription") }
            sub.receive(subscription: s)
        },
        receiveValue: { v in
            if receiveOutput?(v) == true { _dwTrap("breakpoint: output") }
            return sub.receive(v)
        },
        receiveCompletion: { c in
            if receiveCompletion?(c) == true { _dwTrap("breakpoint: completion") }
            sub.receive(completion: c)
        }))
}

func _dwTrap(_ msg: String) -> Never {
    print("Combine breakpoint: \(msg)")
    fatalError(msg)
}

func _dwAssertNoFailure<U: Publisher, S: Subscriber>(_ upstream: U, _ sub: S) where S.Input == U.Output, S.Failure == Never {
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in sub.receive(v) },
        receiveCompletion: { c in
            switch c {
            case .finished: sub.receive(completion: .finished)
            case .failure: _dwTrap("assertNoFailure")
            }
        }))
}

func _dwDecode<U: Publisher, T: Decodable, C: TopLevelDecoder, S: Subscriber>(_ upstream: U, _ decoder: C, _ sub: S) where U.Output == C.Input, S.Input == T, S.Failure == Error {
    _dwMap(upstream, { v in
        do { return try decoder.decode(T.self, from: v) as Any }
        catch { return error as Any }
    }, AnySubscriber<Any, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in
            if let e = v as? Error { sub.receive(completion: .failure(e)); return .none }
            return sub.receive(v as! T)
        },
        receiveCompletion: { c in
            switch c {
            case .finished: sub.receive(completion: .finished)
            case .failure(let e): sub.receive(completion: .failure(e))
            }
        }))
}

func _dwEncode<U: Publisher, C: TopLevelEncoder, S: Subscriber>(_ upstream: U, _ encoder: C, _ sub: S) where S.Input == C.Output, S.Failure == Error, U.Output: Encodable {
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in
            do { return sub.receive(try encoder.encode(v)) }
            catch { sub.receive(completion: .failure(error)); return .none }
        },
        receiveCompletion: { c in
            switch c {
            case .finished: sub.receive(completion: .finished)
            case .failure(let e): sub.receive(completion: .failure(e))
            }
        }))
}

func _dwFlatMap<U: Publisher, P: Publisher, S: Subscriber>(_ upstream: U, _ transform: @escaping (U.Output) -> P, _ sub: S) where S.Input == P.Output, S.Failure == U.Failure, P.Failure == U.Failure {
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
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

func _dwSwitchToLatest<U: Publisher, P: Publisher, S: Subscriber>(_ upstream: U, _ sub: S) where U.Output == P, P.Failure == U.Failure, S.Input == P.Output, S.Failure == U.Failure {
    upstream.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { inner in
            inner.receive(subscriber: AnySubscriber<P.Output, P.Failure>(
                receiveSubscription: { _ in },
                receiveValue: { v in sub.receive(v) },
                receiveCompletion: { _ in }))
            return .unlimited
        },
        receiveCompletion: { c in sub.receive(completion: c) }))
}

func _dwMergeMany<Out, Fail: Error, S: Subscriber>(_ list: [AnyPublisher<Out, Fail>], _ sub: S) where S.Input == Out, S.Failure == Fail {
    var remaining = list.count
    if remaining == 0 { sub.receive(completion: .finished); return }
    for p in list {
        p.receive(subscriber: AnySubscriber<Out, Fail>(
            receiveSubscription: { s in s.request(.unlimited) },
            receiveValue: { v in sub.receive(v) },
            receiveCompletion: { c in
                switch c {
                case .finished:
                    remaining -= 1
                    if remaining <= 0 { sub.receive(completion: .finished) }
                case .failure(let e):
                    sub.receive(completion: .failure(e))
                }
            }))
    }
}

func _dwConcatenate<P: Publisher, Q: Publisher, S: Subscriber>(_ prefix: P, _ suffix: Q, _ sub: S) where S.Input == P.Output, S.Failure == P.Failure, Q.Output == P.Output, Q.Failure == P.Failure {
    prefix.receive(subscriber: AnySubscriber<P.Output, P.Failure>(
        receiveSubscription: { _ in },
        receiveValue: { v in sub.receive(v) },
        receiveCompletion: { c in
            switch c {
            case .finished:
                suffix.receive(subscriber: AnySubscriber<Q.Output, Q.Failure>(
                    receiveSubscription: { _ in },
                    receiveValue: { v in sub.receive(v) },
                    receiveCompletion: { sub.receive(completion: $0) }))
            case .failure(let e): sub.receive(completion: .failure(e))
            }
        }))
}

func _dwZip2<A: Publisher, B: Publisher, S: Subscriber>(_ a: A, _ b: B, _ sub: S) where S.Input == (A.Output, B.Output), S.Failure == A.Failure, B.Failure == A.Failure {
    var as_: [A.Output] = []
    var bs: [B.Output] = []
    a.receive(subscriber: AnySubscriber<A.Output, A.Failure>(
        receiveSubscription: { _ in },
        receiveValue: { v in
            as_.append(v)
            if !bs.isEmpty { let bv = bs.removeFirst(); _ = sub.receive((as_.removeFirst(), bv)) }
            return .unlimited
        },
        receiveCompletion: { c in sub.receive(completion: c) }))
    b.receive(subscriber: AnySubscriber<B.Output, B.Failure>(
        receiveSubscription: { _ in },
        receiveValue: { v in
            bs.append(v)
            if !as_.isEmpty { let av = as_.removeFirst(); _ = sub.receive((av, bs.removeFirst())) }
            return .unlimited
        },
        receiveCompletion: { c in sub.receive(completion: c) }))
}

func _dwZip3<A: Publisher, B: Publisher, C: Publisher, S: Subscriber>(_ a: A, _ b: B, _ c: C, _ sub: S) where S.Input == (A.Output, B.Output, C.Output), S.Failure == A.Failure, B.Failure == A.Failure, C.Failure == A.Failure {
    var as_: [A.Output] = []; var bs: [B.Output] = []; var cs: [C.Output] = []
    func emit() {
        while !as_.isEmpty && !bs.isEmpty && !cs.isEmpty {
            _ = sub.receive((as_.removeFirst(), bs.removeFirst(), cs.removeFirst()))
        }
    }
    a.receive(subscriber: AnySubscriber<A.Output, A.Failure>(receiveSubscription: { _ in }, receiveValue: { as_.append($0); emit(); return .unlimited }, receiveCompletion: { sub.receive(completion: $0) }))
    b.receive(subscriber: AnySubscriber<B.Output, B.Failure>(receiveSubscription: { _ in }, receiveValue: { bs.append($0); emit(); return .unlimited }, receiveCompletion: { sub.receive(completion: $0) }))
    c.receive(subscriber: AnySubscriber<C.Output, C.Failure>(receiveSubscription: { _ in }, receiveValue: { cs.append($0); emit(); return .unlimited }, receiveCompletion: { sub.receive(completion: $0) }))
}

func _dwZip4<A: Publisher, B: Publisher, C: Publisher, D: Publisher, S: Subscriber>(_ a: A, _ b: B, _ c: C, _ d: D, _ sub: S) where S.Input == (A.Output, B.Output, C.Output, D.Output), S.Failure == A.Failure, B.Failure == A.Failure, C.Failure == A.Failure, D.Failure == A.Failure {
    var as_: [A.Output] = []; var bs: [B.Output] = []; var cs: [C.Output] = []; var ds: [D.Output] = []
    func emit() {
        while !as_.isEmpty && !bs.isEmpty && !cs.isEmpty && !ds.isEmpty {
            _ = sub.receive((as_.removeFirst(), bs.removeFirst(), cs.removeFirst(), ds.removeFirst()))
        }
    }
    a.receive(subscriber: AnySubscriber<A.Output, A.Failure>(receiveSubscription: { _ in }, receiveValue: { as_.append($0); emit(); return .unlimited }, receiveCompletion: { sub.receive(completion: $0) }))
    b.receive(subscriber: AnySubscriber<B.Output, B.Failure>(receiveSubscription: { _ in }, receiveValue: { bs.append($0); emit(); return .unlimited }, receiveCompletion: { sub.receive(completion: $0) }))
    c.receive(subscriber: AnySubscriber<C.Output, C.Failure>(receiveSubscription: { _ in }, receiveValue: { cs.append($0); emit(); return .unlimited }, receiveCompletion: { sub.receive(completion: $0) }))
    d.receive(subscriber: AnySubscriber<D.Output, D.Failure>(receiveSubscription: { _ in }, receiveValue: { ds.append($0); emit(); return .unlimited }, receiveCompletion: { sub.receive(completion: $0) }))
}

func _dwCombineLatest2<A: Publisher, B: Publisher, S: Subscriber>(_ a: A, _ b: B, _ sub: S) where S.Input == (A.Output, B.Output), S.Failure == A.Failure, B.Failure == A.Failure {
    var latestA: A.Output? = nil; var latestB: B.Output? = nil
    a.receive(subscriber: AnySubscriber<A.Output, A.Failure>(
        receiveSubscription: { _ in },
        receiveValue: { v in latestA = v; if let bv = latestB { _ = sub.receive((v, bv)) }; return .unlimited },
        receiveCompletion: { sub.receive(completion: $0) }))
    b.receive(subscriber: AnySubscriber<B.Output, B.Failure>(
        receiveSubscription: { _ in },
        receiveValue: { v in latestB = v; if let av = latestA { _ = sub.receive((av, v)) }; return .unlimited },
        receiveCompletion: { sub.receive(completion: $0) }))
}

func _dwCombineLatest3<A: Publisher, B: Publisher, C: Publisher, S: Subscriber>(_ a: A, _ b: B, _ c: C, _ sub: S) where S.Input == (A.Output, B.Output, C.Output), S.Failure == A.Failure, B.Failure == A.Failure, C.Failure == A.Failure {
    var la: A.Output? = nil; var lb: B.Output? = nil; var lc: C.Output? = nil
    func emit() { if let x = la, let y = lb, let z = lc { _ = sub.receive((x, y, z)) } }
    a.receive(subscriber: AnySubscriber<A.Output, A.Failure>(receiveSubscription: { _ in }, receiveValue: { la = $0; emit(); return .unlimited }, receiveCompletion: { sub.receive(completion: $0) }))
    b.receive(subscriber: AnySubscriber<B.Output, B.Failure>(receiveSubscription: { _ in }, receiveValue: { lb = $0; emit(); return .unlimited }, receiveCompletion: { sub.receive(completion: $0) }))
    c.receive(subscriber: AnySubscriber<C.Output, C.Failure>(receiveSubscription: { _ in }, receiveValue: { lc = $0; emit(); return .unlimited }, receiveCompletion: { sub.receive(completion: $0) }))
}

func _dwCombineLatest4<A: Publisher, B: Publisher, C: Publisher, D: Publisher, S: Subscriber>(_ a: A, _ b: B, _ c: C, _ d: D, _ sub: S) where S.Input == (A.Output, B.Output, C.Output, D.Output), S.Failure == A.Failure, B.Failure == A.Failure, C.Failure == A.Failure, D.Failure == A.Failure {
    var la: A.Output? = nil; var lb: B.Output? = nil; var lc: C.Output? = nil; var ld: D.Output? = nil
    func emit() { if let w = la, let x = lb, let y = lc, let z = ld { _ = sub.receive((w, x, y, z)) } }
    a.receive(subscriber: AnySubscriber<A.Output, A.Failure>(receiveSubscription: { _ in }, receiveValue: { la = $0; emit(); return .unlimited }, receiveCompletion: { sub.receive(completion: $0) }))
    b.receive(subscriber: AnySubscriber<B.Output, B.Failure>(receiveSubscription: { _ in }, receiveValue: { lb = $0; emit(); return .unlimited }, receiveCompletion: { sub.receive(completion: $0) }))
    c.receive(subscriber: AnySubscriber<C.Output, C.Failure>(receiveSubscription: { _ in }, receiveValue: { lc = $0; emit(); return .unlimited }, receiveCompletion: { sub.receive(completion: $0) }))
    d.receive(subscriber: AnySubscriber<D.Output, D.Failure>(receiveSubscription: { _ in }, receiveValue: { ld = $0; emit(); return .unlimited }, receiveCompletion: { sub.receive(completion: $0) }))
}

// ---- MakeConnectable / Multicast helpers ------------------------------------

final class _MakeConnectableState<U: Publisher> {
    let lock = _CombineLock()
    var subscribers: [AnySubscriber<U.Output, U.Failure>] = []
    var upstream: U?
    var connected = false
    init(upstream: U) { self.upstream = upstream }
    func add<S: Subscriber>(_ sub: S) where S.Input == U.Output, S.Failure == U.Failure {
        lock.withLock { subscribers.append(AnySubscriber(sub)) }
    }
    func connect() -> Cancellable {
        let up: U? = lock.withLock {
            if connected { return nil }
            connected = true
            let u = upstream; upstream = nil; return u
        }
        if let u = up {
            u.receive(subscriber: AnySubscriber<U.Output, U.Failure>(
                receiveSubscription: { s in s.request(.unlimited) },
                receiveValue: { v in let snap = self.lock.withLock { self.subscribers }; for s in snap { _ = s.receive(v) }; return .unlimited },
                receiveCompletion: { c in let snap = self.lock.withLock { self.subscribers }; for s in snap { s.receive(completion: c) } }))
        }
        return AnyCancellable {}
    }
}

final class _MulticastCancellable: Cancellable {
    var sub: Subscription?
    var cancelled = false
    func cancel() { cancelled = true; sub?.cancel(); sub = nil }
}

func _dwSetFailureType<U: Publisher, E: Error, S: Subscriber>(_ upstream: U, _ sub: S) where U.Failure == Never, S.Input == U.Output, S.Failure == E {
    upstream.receive(subscriber: AnySubscriber<U.Output, Never>(
        receiveSubscription: { sub.receive(subscription: $0) },
        receiveValue: { v in sub.receive(v) },
        receiveCompletion: { _ in sub.receive(completion: .finished) }))
}
