// =====================================================================
// Combine — Apple-ABI operator publisher types (Publishers.*, 87 types).
// Generated to match the macOS 26 Combine swiftinterface.
// =====================================================================

extension Publishers {
    public struct Map<Upstream: Publisher, Output>: Publisher {

        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let transform: (Upstream.Output) -> Output
        public init(upstream: Upstream, transform: @escaping (Upstream.Output) -> Output) {
            self.upstream = upstream; self.transform = transform
        }
        public func receive<S: Subscriber>(subscriber: S) where Output == S.Input, S.Failure == Upstream.Failure {
            _dwMap(upstream, transform, AnySubscriber(subscriber))
        }
    }

    public struct TryMap<Upstream: Publisher, Output>: Publisher {

        public typealias Failure = Error
        public let upstream: Upstream
        public let transform: (Upstream.Output) throws -> Output
        public init(upstream: Upstream, transform: @escaping (Upstream.Output) throws -> Output) {
            self.upstream = upstream; self.transform = transform
        }
        public func receive<S: Subscriber>(subscriber: S) where Output == S.Input, S.Failure == Error {
            _dwTryMap(upstream, transform, AnySubscriber(subscriber))
        }
    }

    public struct Filter<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let isIncluded: (Upstream.Output) -> Bool
        public init(upstream: Upstream, isIncluded: @escaping (Upstream.Output) -> Bool) {
            self.upstream = upstream; self.isIncluded = isIncluded
        }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            _dwFilter(upstream, isIncluded, AnySubscriber(subscriber))
        }
    }

    public struct TryFilter<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Error
        public let upstream: Upstream
        public let isIncluded: (Upstream.Output) throws -> Bool
        public init(upstream: Upstream, isIncluded: @escaping (Upstream.Output) throws -> Bool) {
            self.upstream = upstream; self.isIncluded = isIncluded
        }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Output == S.Input, S.Failure == Error {
            _dwTryFilter(upstream, isIncluded, AnySubscriber(subscriber))
        }
    }

    public struct CompactMap<Upstream: Publisher, Output>: Publisher {

        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let transform: (Upstream.Output) -> Output?
        public init(upstream: Upstream, transform: @escaping (Upstream.Output) -> Output?) {
            self.upstream = upstream; self.transform = transform
        }
        public func receive<S: Subscriber>(subscriber: S) where Output == S.Input, S.Failure == Upstream.Failure {
            _dwCompactMap(upstream, transform, AnySubscriber(subscriber))
        }
    }

    public struct TryCompactMap<Upstream: Publisher, Output>: Publisher {

        public typealias Failure = Error
        public let upstream: Upstream
        public let transform: (Upstream.Output) throws -> Output?
        public init(upstream: Upstream, transform: @escaping (Upstream.Output) throws -> Output?) {
            self.upstream = upstream; self.transform = transform
        }
        public func receive<S: Subscriber>(subscriber: S) where Output == S.Input, S.Failure == Error {
            _dwTryCompactMap(upstream, transform, AnySubscriber(subscriber))
        }
    }

    public struct Reduce<Upstream: Publisher, Output>: Publisher {

        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let initial: Output
        public let nextPartialResult: (Output, Upstream.Output) -> Output
        public init(upstream: Upstream, initial: Output, nextPartialResult: @escaping (Output, Upstream.Output) -> Output) {
            self.upstream = upstream; self.initial = initial; self.nextPartialResult = nextPartialResult
        }
        public func receive<S: Subscriber>(subscriber: S) where Output == S.Input, S.Failure == Upstream.Failure {
            _dwReduce(upstream, initial, nextPartialResult, AnySubscriber(subscriber))
        }
    }

    public struct TryReduce<Upstream: Publisher, Output>: Publisher {

        public typealias Failure = Error
        public let upstream: Upstream
        public let initial: Output
        public let nextPartialResult: (Output, Upstream.Output) throws -> Output
        public init(upstream: Upstream, initial: Output, nextPartialResult: @escaping (Output, Upstream.Output) throws -> Output) {
            self.upstream = upstream; self.initial = initial; self.nextPartialResult = nextPartialResult
        }
        public func receive<S: Subscriber>(subscriber: S) where Output == S.Input, S.Failure == Error {
            _dwTryReduce(upstream, initial, nextPartialResult, AnySubscriber(subscriber))
        }
    }

    public struct Scan<Upstream: Publisher, Output>: Publisher {

        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let initialResult: Output
        public let nextPartialResult: (Output, Upstream.Output) -> Output
        public init(upstream: Upstream, initialResult: Output, nextPartialResult: @escaping (Output, Upstream.Output) -> Output) {
            self.upstream = upstream; self.initialResult = initialResult; self.nextPartialResult = nextPartialResult
        }
        public func receive<S: Subscriber>(subscriber: S) where Output == S.Input, S.Failure == Upstream.Failure {
            _dwScan(upstream, initialResult, nextPartialResult, AnySubscriber(subscriber))
        }
    }

    public struct TryScan<Upstream: Publisher, Output>: Publisher {

        public typealias Failure = Error
        public let upstream: Upstream
        public let initialResult: Output
        public let nextPartialResult: (Output, Upstream.Output) throws -> Output
        public init(upstream: Upstream, initialResult: Output, nextPartialResult: @escaping (Output, Upstream.Output) throws -> Output) {
            self.upstream = upstream; self.initialResult = initialResult; self.nextPartialResult = nextPartialResult
        }
        public func receive<S: Subscriber>(subscriber: S) where Output == S.Input, S.Failure == Error {
            _dwTryScan(upstream, initialResult, nextPartialResult, AnySubscriber(subscriber))
        }
    }

    public struct RemoveDuplicates<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let predicate: (Publishers.RemoveDuplicates<Upstream>.Output, Publishers.RemoveDuplicates<Upstream>.Output) -> Bool
        public init(upstream: Upstream, predicate: @escaping (Publishers.RemoveDuplicates<Upstream>.Output, Publishers.RemoveDuplicates<Upstream>.Output) -> Bool) {
            self.upstream = upstream; self.predicate = predicate
        }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            _dwRemoveDuplicates(upstream, predicate, AnySubscriber(subscriber))
        }
    }

    public struct TryRemoveDuplicates<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Error
        public let upstream: Upstream
        public let predicate: (Publishers.TryRemoveDuplicates<Upstream>.Output, Publishers.TryRemoveDuplicates<Upstream>.Output) throws -> Bool
        public init(upstream: Upstream, predicate: @escaping (Publishers.TryRemoveDuplicates<Upstream>.Output, Publishers.TryRemoveDuplicates<Upstream>.Output) throws -> Bool) {
            self.upstream = upstream; self.predicate = predicate
        }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Output == S.Input, S.Failure == Error {
            _dwTryRemoveDuplicates(upstream, predicate, AnySubscriber(subscriber))
        }
    }

    public struct Drop<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let count: Int
        public init(upstream: Upstream, count: Int) { self.upstream = upstream; self.count = count }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            _dwDrop(upstream, count, AnySubscriber(subscriber))
        }
    }

    public struct DropWhile<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let predicate: (Publishers.DropWhile<Upstream>.Output) -> Bool
        public init(upstream: Upstream, predicate: @escaping (Publishers.DropWhile<Upstream>.Output) -> Bool) {
            self.upstream = upstream; self.predicate = predicate
        }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            _dwDropWhile(upstream, predicate, AnySubscriber(subscriber))
        }
    }

    public struct TryDropWhile<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Error
        public let upstream: Upstream
        public let predicate: (Publishers.TryDropWhile<Upstream>.Output) throws -> Bool
        public init(upstream: Upstream, predicate: @escaping (Publishers.TryDropWhile<Upstream>.Output) throws -> Bool) {
            self.upstream = upstream; self.predicate = predicate
        }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Output == S.Input, S.Failure == Error {
            _dwTryDropWhile(upstream, predicate, AnySubscriber(subscriber))
        }
    }

    public struct DropUntilOutput<Upstream: Publisher, Other: Publisher>: Publisher where Upstream.Failure == Other.Failure {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let other: Other
        public init(upstream: Upstream, other: Other) { self.upstream = upstream; self.other = other }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Output == S.Input, Other.Failure == S.Failure {
            _dwDropUntilOutput(upstream, other, subscriber)
        }
    }

    public struct PrefixWhile<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let predicate: (Publishers.PrefixWhile<Upstream>.Output) -> Bool
        public init(upstream: Upstream, predicate: @escaping (Publishers.PrefixWhile<Upstream>.Output) -> Bool) {
            self.upstream = upstream; self.predicate = predicate
        }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            _dwPrefixWhile(upstream, predicate, AnySubscriber(subscriber))
        }
    }

    public struct TryPrefixWhile<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Error
        public let upstream: Upstream
        public let predicate: (Publishers.TryPrefixWhile<Upstream>.Output) throws -> Bool
        public init(upstream: Upstream, predicate: @escaping (Publishers.TryPrefixWhile<Upstream>.Output) throws -> Bool) {
            self.upstream = upstream; self.predicate = predicate
        }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Output == S.Input, S.Failure == Error {
            _dwTryPrefixWhile(upstream, predicate, AnySubscriber(subscriber))
        }
    }

    public struct PrefixUntilOutput<Upstream: Publisher, Other: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let other: Other
        public init(upstream: Upstream, other: Other) { self.upstream = upstream; self.other = other }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            _dwPrefixUntilOutput(upstream, other, AnySubscriber(subscriber))
        }
    }

    public struct First<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public init(upstream: Upstream) { self.upstream = upstream }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            _dwFirst(upstream, AnySubscriber(subscriber))
        }
    }

    public struct FirstWhere<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let predicate: (Publishers.FirstWhere<Upstream>.Output) -> Bool
        public init(upstream: Upstream, predicate: @escaping (Publishers.FirstWhere<Upstream>.Output) -> Bool) {
            self.upstream = upstream; self.predicate = predicate
        }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            _dwFirstWhere(upstream, predicate, AnySubscriber(subscriber))
        }
    }

    public struct TryFirstWhere<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Error
        public let upstream: Upstream
        public let predicate: (Publishers.TryFirstWhere<Upstream>.Output) throws -> Bool
        public init(upstream: Upstream, predicate: @escaping (Publishers.TryFirstWhere<Upstream>.Output) throws -> Bool) {
            self.upstream = upstream; self.predicate = predicate
        }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Output == S.Input, S.Failure == Error {
            _dwTryFirstWhere(upstream, predicate, AnySubscriber(subscriber))
        }
    }

    public struct Last<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public init(upstream: Upstream) { self.upstream = upstream }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            _dwLast(upstream, AnySubscriber(subscriber))
        }
    }

    public struct LastWhere<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let predicate: (Publishers.LastWhere<Upstream>.Output) -> Bool
        public init(upstream: Upstream, predicate: @escaping (Publishers.LastWhere<Upstream>.Output) -> Bool) {
            self.upstream = upstream; self.predicate = predicate
        }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            _dwLastWhere(upstream, predicate, AnySubscriber(subscriber))
        }
    }

    public struct TryLastWhere<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Error
        public let upstream: Upstream
        public let predicate: (Publishers.TryLastWhere<Upstream>.Output) throws -> Bool
        public init(upstream: Upstream, predicate: @escaping (Publishers.TryLastWhere<Upstream>.Output) throws -> Bool) {
            self.upstream = upstream; self.predicate = predicate
        }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Output == S.Input, S.Failure == Error {
            _dwTryLastWhere(upstream, predicate, AnySubscriber(subscriber))
        }
    }

    public struct Count<Upstream: Publisher>: Publisher {

        public typealias Output = Int
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public init(upstream: Upstream) { self.upstream = upstream }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, S.Input == Int {
            _dwCount(upstream, AnySubscriber(subscriber))
        }
    }

    public struct Collect<Upstream: Publisher>: Publisher {

        public typealias Output = [Upstream.Output]
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public init(upstream: Upstream) { self.upstream = upstream }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, S.Input == [Upstream.Output] {
            _dwCollect(upstream, AnySubscriber(subscriber))
        }
    }

    public struct CollectByCount<Upstream: Publisher>: Publisher {

        public typealias Output = [Upstream.Output]
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let count: Int
        public init(upstream: Upstream, count: Int) { self.upstream = upstream; self.count = count }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, S.Input == [Upstream.Output] {
            _dwCollectByCount(upstream, count, AnySubscriber(subscriber))
        }
    }

    public struct CollectByTime<Upstream: Publisher, Context: Scheduler>: Publisher {

        public typealias Output = [Upstream.Output]
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let strategy: Publishers.TimeGroupingStrategy<Context>
        public let options: Context.SchedulerOptions?
        public init(upstream: Upstream, strategy: Publishers.TimeGroupingStrategy<Context>, options: Context.SchedulerOptions?) {
            self.upstream = upstream; self.strategy = strategy; self.options = options
        }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, S.Input == [Upstream.Output] {
            _dwCollectByTime(upstream, strategy, self.options, AnySubscriber(subscriber))
        }
    }

    public struct IgnoreOutput<Upstream: Publisher>: Publisher {

        public typealias Output = Never
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public init(upstream: Upstream) { self.upstream = upstream }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, S.Input == Never {
            _dwIgnoreOutput(upstream, AnySubscriber(subscriber))
        }
    }

    public struct AllSatisfy<Upstream: Publisher>: Publisher {

        public typealias Output = Bool
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let predicate: (Upstream.Output) -> Bool
        public init(upstream: Upstream, predicate: @escaping (Upstream.Output) -> Bool) {
            self.upstream = upstream; self.predicate = predicate
        }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, S.Input == Bool {
            _dwAllSatisfy(upstream, predicate, AnySubscriber(subscriber))
        }
    }

    public struct TryAllSatisfy<Upstream: Publisher>: Publisher {

        public typealias Output = Bool
        public typealias Failure = Error
        public let upstream: Upstream
        public let predicate: (Upstream.Output) throws -> Bool
        public init(upstream: Upstream, predicate: @escaping (Upstream.Output) throws -> Bool) {
            self.upstream = upstream; self.predicate = predicate
        }
        public func receive<S: Subscriber>(subscriber: S) where S.Failure == Error, S.Input == Bool {
            _dwTryAllSatisfy(upstream, predicate, AnySubscriber(subscriber))
        }
    }

    public struct Contains<Upstream: Publisher>: Publisher where Upstream.Output: Equatable {

        public typealias Output = Bool
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let output: Upstream.Output
        public init(upstream: Upstream, output: Upstream.Output) { self.upstream = upstream; self.output = output }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, S.Input == Bool {
            _dwContains(upstream, output, AnySubscriber(subscriber))
        }
    }

    public struct ContainsWhere<Upstream: Publisher>: Publisher {

        public typealias Output = Bool
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let predicate: (Upstream.Output) -> Bool
        public init(upstream: Upstream, predicate: @escaping (Upstream.Output) -> Bool) {
            self.upstream = upstream; self.predicate = predicate
        }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, S.Input == Bool {
            _dwContainsWhere(upstream, predicate, AnySubscriber(subscriber))
        }
    }

    public struct TryContainsWhere<Upstream: Publisher>: Publisher {

        public typealias Output = Bool
        public typealias Failure = Error
        public let upstream: Upstream
        public let predicate: (Upstream.Output) throws -> Bool
        public init(upstream: Upstream, predicate: @escaping (Upstream.Output) throws -> Bool) {
            self.upstream = upstream; self.predicate = predicate
        }
        public func receive<S: Subscriber>(subscriber: S) where S.Failure == Error, S.Input == Bool {
            _dwTryContainsWhere(upstream, predicate, AnySubscriber(subscriber))
        }
    }

    public struct Comparison<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let areInIncreasingOrder: (Upstream.Output, Upstream.Output) -> Bool
        public init(upstream: Upstream, areInIncreasingOrder: @escaping (Upstream.Output, Upstream.Output) -> Bool) {
            self.upstream = upstream; self.areInIncreasingOrder = areInIncreasingOrder
        }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            _dwComparison(upstream, areInIncreasingOrder, AnySubscriber(subscriber))
        }
    }

    public struct TryComparison<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Error
        public let upstream: Upstream
        public let areInIncreasingOrder: (Upstream.Output, Upstream.Output) throws -> Bool
        public init(upstream: Upstream, areInIncreasingOrder: @escaping (Upstream.Output, Upstream.Output) throws -> Bool) {
            self.upstream = upstream; self.areInIncreasingOrder = areInIncreasingOrder
        }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Output == S.Input, S.Failure == Error {
            _dwTryComparison(upstream, areInIncreasingOrder, AnySubscriber(subscriber))
        }
    }

    public struct Output<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let range: CountableRange<Int>
        public init(upstream: Upstream, range: CountableRange<Int>) { self.upstream = upstream; self.range = range }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            _dwOutput(upstream, range, AnySubscriber(subscriber))
        }
    }

    public struct ReplaceEmpty<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let output: Publishers.ReplaceEmpty<Upstream>.Output
        public let upstream: Upstream
        public init(upstream: Upstream, output: Publishers.ReplaceEmpty<Upstream>.Output) { self.upstream = upstream; self.output = output }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            _dwReplaceEmpty(upstream, output, AnySubscriber(subscriber))
        }
    }

    public struct ReplaceError<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Never
        public let output: Publishers.ReplaceError<Upstream>.Output
        public let upstream: Upstream
        public init(upstream: Upstream, output: Publishers.ReplaceError<Upstream>.Output) { self.upstream = upstream; self.output = output }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Output == S.Input, S.Failure == Never {
            _dwReplaceError(upstream, output, AnySubscriber(subscriber))
        }
    }

    public struct MapError<Upstream: Publisher, Failure: Error>: Publisher {

        public typealias Output = Upstream.Output
        public let upstream: Upstream
        public let transform: (Upstream.Failure) -> Failure
        public init(upstream: Upstream, transform: @escaping (Upstream.Failure) -> Failure) {
            self.upstream = upstream; self.transform = transform
        }
        public init(upstream: Upstream, _ map: @escaping (Upstream.Failure) -> Failure) {
            self.upstream = upstream; self.transform = map
        }
        public func receive<S: Subscriber>(subscriber: S) where Failure == S.Failure, Upstream.Output == S.Input {
            _dwMapError(upstream, transform, AnySubscriber(subscriber))
        }
    }

    public struct Catch<Upstream: Publisher, NewPublisher: Publisher>: Publisher where Upstream.Output == NewPublisher.Output {

        public typealias Output = Upstream.Output
        public typealias Failure = NewPublisher.Failure
        public let upstream: Upstream
        public let handler: (Upstream.Failure) -> NewPublisher
        public init(upstream: Upstream, handler: @escaping (Upstream.Failure) -> NewPublisher) {
            self.upstream = upstream; self.handler = handler
        }
        public func receive<S: Subscriber>(subscriber: S) where NewPublisher.Failure == S.Failure, NewPublisher.Output == S.Input {
            _dwCatch(upstream, handler, AnySubscriber(subscriber))
        }
    }

    public struct TryCatch<Upstream: Publisher, NewPublisher: Publisher>: Publisher where Upstream.Output == NewPublisher.Output {

        public typealias Output = Upstream.Output
        public typealias Failure = Error
        public let upstream: Upstream
        public let handler: (Upstream.Failure) throws -> NewPublisher
        public init(upstream: Upstream, handler: @escaping (Upstream.Failure) throws -> NewPublisher) {
            self.upstream = upstream; self.handler = handler
        }
        public func receive<S: Subscriber>(subscriber: S) where NewPublisher.Output == S.Input, S.Failure == Error {
            _dwTryCatch(upstream, handler, AnySubscriber(subscriber))
        }
    }

    public struct Retry<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let retries: Int?
        public init(upstream: Upstream, retries: Int?) { self.upstream = upstream; self.retries = retries }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            _dwRetry(upstream, retries, AnySubscriber(subscriber))
        }
    }

    public struct Buffer<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let size: Int
        public let prefetch: Publishers.PrefetchStrategy
        public let whenFull: Publishers.BufferingStrategy<Publishers.Buffer<Upstream>.Failure>
        public init(upstream: Upstream, size: Int, prefetch: Publishers.PrefetchStrategy, whenFull: Publishers.BufferingStrategy<Publishers.Buffer<Upstream>.Failure>) {
            self.upstream = upstream; self.size = size; self.prefetch = prefetch; self.whenFull = whenFull
        }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            _dwBuffer(upstream, size, prefetch, whenFull, AnySubscriber(subscriber))
        }
    }

    public struct Print<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let prefix: String
        public let upstream: Upstream
        public let stream: (any TextOutputStream)?
        public init(upstream: Upstream, prefix: String, to stream: (any TextOutputStream)? = nil) {
            self.upstream = upstream; self.prefix = prefix; self.stream = stream
        }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            _dwPrint(upstream, prefix, stream, AnySubscriber(subscriber))
        }
    }

    public struct HandleEvents<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public var receiveSubscription: ((any Subscription) -> Void)?
        public var receiveOutput: ((Publishers.HandleEvents<Upstream>.Output) -> Void)?
        public var receiveCompletion: ((Subscribers.Completion<Publishers.HandleEvents<Upstream>.Failure>) -> Void)?
        public var receiveCancel: (() -> Void)?
        public var receiveRequest: ((Subscribers.Demand) -> Void)?
        public init(upstream: Upstream, receiveSubscription: ((any Subscription) -> Void)? = nil, receiveOutput: ((Publishers.HandleEvents<Upstream>.Output) -> Void)? = nil, receiveCompletion: ((Subscribers.Completion<Publishers.HandleEvents<Upstream>.Failure>) -> Void)? = nil, receiveCancel: (() -> Void)? = nil, receiveRequest: ((Subscribers.Demand) -> Void)?) {
            self.upstream = upstream
            self.receiveSubscription = receiveSubscription
            self.receiveOutput = receiveOutput
            self.receiveCompletion = receiveCompletion
            self.receiveCancel = receiveCancel
            self.receiveRequest = receiveRequest
        }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            _dwHandleEvents(upstream, receiveSubscription, receiveOutput, receiveCompletion, receiveCancel, receiveRequest, AnySubscriber(subscriber))
        }
    }

    public struct Breakpoint<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let receiveSubscription: ((any Subscription) -> Bool)?
        public let receiveOutput: ((Upstream.Output) -> Bool)?
        public let receiveCompletion: ((Subscribers.Completion<Publishers.Breakpoint<Upstream>.Failure>) -> Bool)?
        public init(upstream: Upstream, receiveSubscription: ((any Subscription) -> Bool)? = nil, receiveOutput: ((Upstream.Output) -> Bool)? = nil, receiveCompletion: ((Subscribers.Completion<Publishers.Breakpoint<Upstream>.Failure>) -> Bool)? = nil) {
            self.upstream = upstream
            self.receiveSubscription = receiveSubscription
            self.receiveOutput = receiveOutput
            self.receiveCompletion = receiveCompletion
        }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            _dwBreakpoint(upstream, receiveSubscription, receiveOutput, receiveCompletion, AnySubscriber(subscriber))
        }
    }

    public struct AssertNoFailure<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Never
        public let upstream: Upstream
        public let prefix: String
        public let file: StaticString
        public let line: UInt
        public init(upstream: Upstream, prefix: String, file: StaticString, line: UInt) {
            self.upstream = upstream; self.prefix = prefix; self.file = file; self.line = line
        }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Output == S.Input, S.Failure == Never {
            _dwAssertNoFailure(upstream, AnySubscriber(subscriber))
        }
    }

    public struct Decode<Upstream: Publisher, Output: Decodable, Coder: TopLevelDecoder>: Publisher where Upstream.Output == Coder.Input {

        public typealias Failure = Error
        public let upstream: Upstream
        public init(upstream: Upstream, decoder: Coder) { self.upstream = upstream; self._decoder = decoder }
        private let _decoder: Coder
        public func receive<S: Subscriber>(subscriber: S) where Output == S.Input, S.Failure == Error {
            _dwDecode(upstream, _decoder, AnySubscriber(subscriber))
        }
    }

    public struct Encode<Upstream: Publisher, Coder: TopLevelEncoder>: Publisher where Coder: TopLevelEncoder, Upstream.Output: Encodable {

        public typealias Failure = Error
        public typealias Output = Coder.Output
        public let upstream: Upstream
        public init(upstream: Upstream, encoder: Coder) { self.upstream = upstream; self._encoder = encoder }
        private let _encoder: Coder
        public func receive<S: Subscriber>(subscriber: S) where Coder.Output == S.Input, S.Failure == Error {
            _dwEncode(upstream, _encoder, AnySubscriber(subscriber))
        }
    }

    public struct Sequence<Elements, Failure>: Publisher where Elements: Swift.Sequence, Failure: Error {

        public typealias Output = Elements.Element
        public let sequence: Elements
        public init(sequence: Elements) { self.sequence = sequence }
        public init(_ elements: Elements) { self.sequence = elements }
        public func receive<S: Subscriber>(subscriber: S) where Failure == S.Failure, Elements.Element == S.Input {
            subscriber.receive(subscription: Subscriptions.empty)
            for e in sequence { _ = subscriber.receive(e) }
            subscriber.receive(completion: .finished)
        }
    }

    public struct SetFailureType<Upstream: Publisher, Failure: Error>: Publisher where Upstream.Failure == Never {

        public typealias Output = Upstream.Output
        public let upstream: Upstream
        public init(upstream: Upstream) { self.upstream = upstream }
        public func receive<S: Subscriber>(subscriber: S) where Failure == S.Failure, Upstream.Output == S.Input {
            _dwSetFailureType(upstream, AnySubscriber(subscriber))
        }
        public func setFailureType<E: Error>(to failure: E.Type) -> Publishers.SetFailureType<Upstream, E> {
            return Publishers.SetFailureType<Upstream, E>(upstream: upstream)
        }
    }

    public struct FlatMap<NewPublisher: Publisher, Upstream: Publisher>: Publisher where NewPublisher.Failure == Upstream.Failure {

        public typealias Output = NewPublisher.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let maxPublishers: Subscribers.Demand
        public let transform: (Upstream.Output) -> NewPublisher
        public init(upstream: Upstream, maxPublishers: Subscribers.Demand, transform: @escaping (Upstream.Output) -> NewPublisher) {
            self.upstream = upstream; self.maxPublishers = maxPublishers; self.transform = transform
        }
        public func receive<S: Subscriber>(subscriber: S) where NewPublisher.Output == S.Input, Upstream.Failure == S.Failure {
            _dwFlatMap(upstream, transform, AnySubscriber(subscriber))
        }
    }

    public struct SwitchToLatest<P: Publisher, Upstream: Publisher>: Publisher where P == Upstream.Output, P.Failure == Upstream.Failure {

        public typealias Output = P.Output
        public typealias Failure = P.Failure
        public let upstream: Upstream
        public init(upstream: Upstream) { self.upstream = upstream }
        public func receive<S: Subscriber>(subscriber: S) where P.Output == S.Input, Upstream.Failure == S.Failure {
            _dwSwitchToLatest(upstream, AnySubscriber(subscriber))
        }
    }

    public struct MakeConnectable<Upstream: Publisher>: ConnectablePublisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        private let state: _MakeConnectableState<Upstream>
        public init(upstream: Upstream) { self.state = _MakeConnectableState(upstream: upstream) }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            state.add(AnySubscriber(subscriber))
        }
        public func connect() -> Cancellable {
            return state.connect()
        }
    }

    public class Autoconnect<Upstream: ConnectablePublisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        private var connection: Cancellable?
        public init(upstream: Upstream) { self.upstream = upstream }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            upstream.receive(subscriber: subscriber)
            if connection == nil { connection = upstream.connect() }
        }
    }

    public final class Multicast<Upstream: Publisher, SubjectType: Subject>: ConnectablePublisher where Upstream.Failure == SubjectType.Failure, Upstream.Output == SubjectType.Output {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public final let upstream: Upstream
        public final let createSubject: () -> SubjectType
        private var subject: SubjectType?
        private var connection: Cancellable?
        public init(upstream: Upstream, createSubject: @escaping () -> SubjectType) {
            self.upstream = upstream; self.createSubject = createSubject
        }
        public final func receive<S: Subscriber>(subscriber: S) where SubjectType.Failure == S.Failure, SubjectType.Output == S.Input {
            if subject == nil { subject = createSubject() }
            subject!.receive(subscriber: subscriber)
        }
        public final func connect() -> Cancellable {
            if subject == nil { subject = createSubject() }
            let subj = subject!
            if let c = connection { return c }
            let box = _MulticastCancellable()
            upstream.receive(subscriber: AnySubscriber<Upstream.Output, Upstream.Failure>(
                receiveSubscription: { s in subj.send(subscription: s); box.sub = s },
                receiveValue: { v in subj.send(v); return .unlimited },
                receiveCompletion: { c in subj.send(completion: c) }))
            connection = box
            return box
        }
    }

    public enum PrefetchStrategy: Equatable, Hashable {

        case keepFull
        case byRequest
        public static func == (a: Publishers.PrefetchStrategy, b: Publishers.PrefetchStrategy) -> Bool {
            switch (a, b) {
            case (.keepFull, .keepFull), (.byRequest, .byRequest): return true
            default: return false
            }
        }
        public func hash(into hasher: inout Hasher) {
            switch self {
            case .keepFull: hasher.combine(0)
            case .byRequest: hasher.combine(1)
            }
        }
        public var hashValue: Int { switch self { case .keepFull: return 0; case .byRequest: return 1 } }
    }

    public enum BufferingStrategy<Failure: Error> {

        case dropNewest
        case dropOldest
        case customError(() -> Failure)
    }

    public enum TimeGroupingStrategy<Context: Scheduler> {

        case byTime(Context, Context.SchedulerTimeType.Stride)
        case byTimeOrCount(Context, Context.SchedulerTimeType.Stride, Int)
    }

    public struct MapKeyPath<Upstream: Publisher, Output>: Publisher {

        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let keyPath: KeyPath<Upstream.Output, Output>
        public init(upstream: Upstream, keyPath: KeyPath<Upstream.Output, Output>) { self.upstream = upstream; self.keyPath = keyPath }
        public func receive<S: Subscriber>(subscriber: S) where Output == S.Input, Upstream.Failure == S.Failure {
            _dwMap(upstream, { $0[keyPath: self.keyPath] }, AnySubscriber(subscriber))
        }
    }

    public struct MapKeyPath2<Upstream: Publisher, Output0, Output1>: Publisher {

        public typealias Output = (Output0, Output1)
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let keyPath0: KeyPath<Upstream.Output, Output0>
        public let keyPath1: KeyPath<Upstream.Output, Output1>
        public init(upstream: Upstream, keyPath0: KeyPath<Upstream.Output, Output0>, keyPath1: KeyPath<Upstream.Output, Output1>) {
            self.upstream = upstream; self.keyPath0 = keyPath0; self.keyPath1 = keyPath1
        }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, S.Input == (Output0, Output1) {
            _dwMap(upstream, { ($0[keyPath: self.keyPath0], $0[keyPath: self.keyPath1]) }, AnySubscriber(subscriber))
        }
    }

    public struct MapKeyPath3<Upstream: Publisher, Output0, Output1, Output2>: Publisher {

        public typealias Output = (Output0, Output1, Output2)
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let keyPath0: KeyPath<Upstream.Output, Output0>
        public let keyPath1: KeyPath<Upstream.Output, Output1>
        public let keyPath2: KeyPath<Upstream.Output, Output2>
        public init(upstream: Upstream, keyPath0: KeyPath<Upstream.Output, Output0>, keyPath1: KeyPath<Upstream.Output, Output1>, keyPath2: KeyPath<Upstream.Output, Output2>) {
            self.upstream = upstream; self.keyPath0 = keyPath0; self.keyPath1 = keyPath1; self.keyPath2 = keyPath2
        }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, S.Input == (Output0, Output1, Output2) {
            _dwMap(upstream, { ($0[keyPath: self.keyPath0], $0[keyPath: self.keyPath1], $0[keyPath: self.keyPath2]) }, AnySubscriber(subscriber))
        }
    }

    public struct SubscribeOn<Upstream: Publisher, Context: Scheduler>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let scheduler: Context
        public let options: Context.SchedulerOptions?
        public init(upstream: Upstream, scheduler: Context, options: Context.SchedulerOptions?) {
            self.upstream = upstream; self.scheduler = scheduler; self.options = options
        }
        public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            let sub = AnySubscriber(subscriber)
            scheduler.schedule(options: options) { upstream.receive(subscriber: sub) }
        }
    }

    public struct ReceiveOn<Upstream: Publisher, Context: Scheduler>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let scheduler: Context
        public let options: Context.SchedulerOptions?
        public init(upstream: Upstream, scheduler: Context, options: Context.SchedulerOptions?) {
            self.upstream = upstream; self.scheduler = scheduler; self.options = options
        }
        public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            let relay = AnySubscriber<Output, Failure>(
                receiveSubscription: { s in subscriber.receive(subscription: s) },
                receiveValue: { v in
                    self.scheduler.schedule(options: self.options) { _ = subscriber.receive(v) }
                    return .unlimited
                },
                receiveCompletion: { c in
                    self.scheduler.schedule(options: self.options) { subscriber.receive(completion: c) }
                })
            upstream.receive(subscriber: relay)
        }
    }

    public struct MeasureInterval<Upstream: Publisher, Context: Scheduler>: Publisher {

        public typealias Output = Context.SchedulerTimeType.Stride
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let scheduler: Context
        public init(upstream: Upstream, scheduler: Context) { self.upstream = upstream; self.scheduler = scheduler }
        public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            var last = scheduler.now
            upstream.receive(subscriber: AnySubscriber<Upstream.Output, Failure>(
                receiveSubscription: { subscriber.receive(subscription: $0) },
                receiveValue: { _ in
                    let now = self.scheduler.now
                    let d = last.distance(to: now)
                    last = now
                    return subscriber.receive(d)
                },
                receiveCompletion: { subscriber.receive(completion: $0) }))
        }
    }

    public struct Debounce<Upstream: Publisher, Context: Scheduler>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let dueTime: Context.SchedulerTimeType.Stride
        public let scheduler: Context
        public let options: Context.SchedulerOptions?
        public init(upstream: Upstream, dueTime: Context.SchedulerTimeType.Stride, scheduler: Context, options: Context.SchedulerOptions?) {
            self.upstream = upstream; self.dueTime = dueTime; self.scheduler = scheduler; self.options = options
        }
        public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            let state = _DebounceState<Output, Failure, Context>(subscriber: AnySubscriber(subscriber), dueTime: dueTime, scheduler: scheduler, options: options)
            upstream.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { s in state.upstreamSub = s; subscriber.receive(subscription: state) },
                receiveValue: { v in state.receive(v); return .unlimited },
                receiveCompletion: { c in state.finish(c) }))
        }
    }

    public struct Throttle<Upstream: Publisher, Context: Scheduler>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let interval: Context.SchedulerTimeType.Stride
        public let scheduler: Context
        public let latest: Bool
        public init(upstream: Upstream, interval: Context.SchedulerTimeType.Stride, scheduler: Context, latest: Bool) {
            self.upstream = upstream; self.interval = interval; self.scheduler = scheduler; self.latest = latest
        }
        public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            let state = _ThrottleState<Output, Failure, Context>(subscriber: AnySubscriber(subscriber), interval: interval, scheduler: scheduler, latest: latest)
            upstream.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { s in state.upstreamSub = s; subscriber.receive(subscription: state) },
                receiveValue: { v in state.receive(v); return .unlimited },
                receiveCompletion: { c in state.finish(c) }))
        }
    }

    public struct Delay<Upstream: Publisher, Context: Scheduler>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let interval: Context.SchedulerTimeType.Stride
        public let tolerance: Context.SchedulerTimeType.Stride
        public let scheduler: Context
        public let options: Context.SchedulerOptions?
        public init(upstream: Upstream, interval: Context.SchedulerTimeType.Stride, tolerance: Context.SchedulerTimeType.Stride, scheduler: Context, options: Context.SchedulerOptions? = nil) {
            self.upstream = upstream; self.interval = interval; self.tolerance = tolerance; self.scheduler = scheduler; self.options = options
        }
        public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            let lock = _CombineLock()
            var completed = false
            upstream.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { subscriber.receive(subscription: $0) },
                receiveValue: { v in
                    self.scheduler.schedule(after: self.scheduler.now.advanced(by: self.interval), tolerance: self.tolerance, options: self.options) {
                        _ = subscriber.receive(v)
                    }
                    return .unlimited
                },
                receiveCompletion: { c in
                    lock.withLock { if completed { return }; completed = true }
                    self.scheduler.schedule(after: self.scheduler.now.advanced(by: self.interval), tolerance: self.tolerance, options: self.options) {
                        subscriber.receive(completion: c)
                    }
                }))
        }
    }

    public struct Timeout<Upstream: Publisher, Context: Scheduler>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let interval: Context.SchedulerTimeType.Stride
        public let scheduler: Context
        public let options: Context.SchedulerOptions?
        public let customError: (() -> Publishers.Timeout<Upstream, Context>.Failure)?
        public init(upstream: Upstream, interval: Context.SchedulerTimeType.Stride, scheduler: Context, options: Context.SchedulerOptions?, customError: (() -> Publishers.Timeout<Upstream, Context>.Failure)?) {
            self.upstream = upstream; self.interval = interval; self.scheduler = scheduler; self.options = options; self.customError = customError
        }
        public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            let state = _TimeoutState<Output, Failure, Context>(subscriber: AnySubscriber(subscriber), interval: interval, scheduler: scheduler, options: options, customError: customError)
            upstream.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { s in state.upstreamSub = s; subscriber.receive(subscription: state); state.resetTimer() },
                receiveValue: { v in state.receive(v); return .unlimited },
                receiveCompletion: { c in state.finish(c) }))
        }
    }

    public struct Merge<A, B>: Publisher where A: Publisher, B: Publisher, A.Failure == B.Failure, A.Output == B.Output {

        public typealias Output = A.Output
        public typealias Failure = A.Failure
        public let a: A
        public let b: B
        public init(_ a: A, _ b: B) {
            self.a = a
            self.b = b
        }
        public func receive<S: Subscriber>(subscriber: S) where B.Failure == S.Failure, B.Output == S.Input {
            let list: [AnyPublisher<A.Output, A.Failure>] = [a.eraseToAnyPublisher(), b.eraseToAnyPublisher()]
            _dwMergeMany(list, AnySubscriber(subscriber))
        }
    }

    public struct Merge3<A, B, C>: Publisher where A: Publisher, B: Publisher, C: Publisher, A.Failure == B.Failure, A.Output == B.Output, A.Failure == C.Failure, A.Output == C.Output {

        public typealias Output = A.Output
        public typealias Failure = A.Failure
        public let a: A
        public let b: B
        public let c: C
        public init(_ a: A, _ b: B, _ c: C) {
            self.a = a
            self.b = b
            self.c = c
        }
        public func receive<S: Subscriber>(subscriber: S) where C.Failure == S.Failure, C.Output == S.Input {
            let list: [AnyPublisher<A.Output, A.Failure>] = [a.eraseToAnyPublisher(), b.eraseToAnyPublisher(), c.eraseToAnyPublisher()]
            _dwMergeMany(list, AnySubscriber(subscriber))
        }
    }

    public struct Merge4<A, B, C, D>: Publisher where A: Publisher, B: Publisher, C: Publisher, D: Publisher, A.Failure == B.Failure, A.Output == B.Output, A.Failure == C.Failure, A.Output == C.Output, A.Failure == D.Failure, A.Output == D.Output {

        public typealias Output = A.Output
        public typealias Failure = A.Failure
        public let a: A
        public let b: B
        public let c: C
        public let d: D
        public init(_ a: A, _ b: B, _ c: C, _ d: D) {
            self.a = a
            self.b = b
            self.c = c
            self.d = d
        }
        public func receive<S: Subscriber>(subscriber: S) where D.Failure == S.Failure, D.Output == S.Input {
            let list: [AnyPublisher<A.Output, A.Failure>] = [a.eraseToAnyPublisher(), b.eraseToAnyPublisher(), c.eraseToAnyPublisher(), d.eraseToAnyPublisher()]
            _dwMergeMany(list, AnySubscriber(subscriber))
        }
    }

    public struct Merge5<A, B, C, D, E>: Publisher where A: Publisher, B: Publisher, C: Publisher, D: Publisher, E: Publisher, A.Failure == B.Failure, A.Output == B.Output, A.Failure == C.Failure, A.Output == C.Output, A.Failure == D.Failure, A.Output == D.Output, A.Failure == E.Failure, A.Output == E.Output {

        public typealias Output = A.Output
        public typealias Failure = A.Failure
        public let a: A
        public let b: B
        public let c: C
        public let d: D
        public let e: E
        public init(_ a: A, _ b: B, _ c: C, _ d: D, _ e: E) {
            self.a = a
            self.b = b
            self.c = c
            self.d = d
            self.e = e
        }
        public func receive<S: Subscriber>(subscriber: S) where E.Failure == S.Failure, E.Output == S.Input {
            let list: [AnyPublisher<A.Output, A.Failure>] = [a.eraseToAnyPublisher(), b.eraseToAnyPublisher(), c.eraseToAnyPublisher(), d.eraseToAnyPublisher(), e.eraseToAnyPublisher()]
            _dwMergeMany(list, AnySubscriber(subscriber))
        }
    }

    public struct Merge6<A, B, C, D, E, F>: Publisher where A: Publisher, B: Publisher, C: Publisher, D: Publisher, E: Publisher, F: Publisher, A.Failure == B.Failure, A.Output == B.Output, A.Failure == C.Failure, A.Output == C.Output, A.Failure == D.Failure, A.Output == D.Output, A.Failure == E.Failure, A.Output == E.Output, A.Failure == F.Failure, A.Output == F.Output {

        public typealias Output = A.Output
        public typealias Failure = A.Failure
        public let a: A
        public let b: B
        public let c: C
        public let d: D
        public let e: E
        public let f: F
        public init(_ a: A, _ b: B, _ c: C, _ d: D, _ e: E, _ f: F) {
            self.a = a
            self.b = b
            self.c = c
            self.d = d
            self.e = e
            self.f = f
        }
        public func receive<S: Subscriber>(subscriber: S) where F.Failure == S.Failure, F.Output == S.Input {
            let list: [AnyPublisher<A.Output, A.Failure>] = [a.eraseToAnyPublisher(), b.eraseToAnyPublisher(), c.eraseToAnyPublisher(), d.eraseToAnyPublisher(), e.eraseToAnyPublisher(), f.eraseToAnyPublisher()]
            _dwMergeMany(list, AnySubscriber(subscriber))
        }
    }

    public struct Merge7<A, B, C, D, E, F, G>: Publisher where A: Publisher, B: Publisher, C: Publisher, D: Publisher, E: Publisher, F: Publisher, G: Publisher, A.Failure == B.Failure, A.Output == B.Output, A.Failure == C.Failure, A.Output == C.Output, A.Failure == D.Failure, A.Output == D.Output, A.Failure == E.Failure, A.Output == E.Output, A.Failure == F.Failure, A.Output == F.Output, A.Failure == G.Failure, A.Output == G.Output {

        public typealias Output = A.Output
        public typealias Failure = A.Failure
        public let a: A
        public let b: B
        public let c: C
        public let d: D
        public let e: E
        public let f: F
        public let g: G
        public init(_ a: A, _ b: B, _ c: C, _ d: D, _ e: E, _ f: F, _ g: G) {
            self.a = a
            self.b = b
            self.c = c
            self.d = d
            self.e = e
            self.f = f
            self.g = g
        }
        public func receive<S: Subscriber>(subscriber: S) where G.Failure == S.Failure, G.Output == S.Input {
            let list: [AnyPublisher<A.Output, A.Failure>] = [a.eraseToAnyPublisher(), b.eraseToAnyPublisher(), c.eraseToAnyPublisher(), d.eraseToAnyPublisher(), e.eraseToAnyPublisher(), f.eraseToAnyPublisher(), g.eraseToAnyPublisher()]
            _dwMergeMany(list, AnySubscriber(subscriber))
        }
    }

    public struct Merge8<A, B, C, D, E, F, G, H>: Publisher where A: Publisher, B: Publisher, C: Publisher, D: Publisher, E: Publisher, F: Publisher, G: Publisher, H: Publisher, A.Failure == B.Failure, A.Output == B.Output, A.Failure == C.Failure, A.Output == C.Output, A.Failure == D.Failure, A.Output == D.Output, A.Failure == E.Failure, A.Output == E.Output, A.Failure == F.Failure, A.Output == F.Output, A.Failure == G.Failure, A.Output == G.Output, A.Failure == H.Failure, A.Output == H.Output {

        public typealias Output = A.Output
        public typealias Failure = A.Failure
        public let a: A
        public let b: B
        public let c: C
        public let d: D
        public let e: E
        public let f: F
        public let g: G
        public let h: H
        public init(_ a: A, _ b: B, _ c: C, _ d: D, _ e: E, _ f: F, _ g: G, _ h: H) {
            self.a = a
            self.b = b
            self.c = c
            self.d = d
            self.e = e
            self.f = f
            self.g = g
            self.h = h
        }
        public func receive<S: Subscriber>(subscriber: S) where H.Failure == S.Failure, H.Output == S.Input {
            let list: [AnyPublisher<A.Output, A.Failure>] = [a.eraseToAnyPublisher(), b.eraseToAnyPublisher(), c.eraseToAnyPublisher(), d.eraseToAnyPublisher(), e.eraseToAnyPublisher(), f.eraseToAnyPublisher(), g.eraseToAnyPublisher(), h.eraseToAnyPublisher()]
            _dwMergeMany(list, AnySubscriber(subscriber))
        }
    }

    public struct MergeMany<Upstream: Publisher>: Publisher {

        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let publishers: [Upstream]
        public init(_ upstream: Upstream...) { self.publishers = upstream }
        public init<S: Swift.Sequence>(_ upstream: S) where Upstream == S.Element {
            self.publishers = Array(upstream)
        }
        public func receive<S: Subscriber>(subscriber: S) where Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            _dwMergeMany(publishers.map { $0.eraseToAnyPublisher() }, AnySubscriber(subscriber))
        }
        public func merge(with other: Upstream) -> Publishers.MergeMany<Upstream> {
            return Publishers.MergeMany(publishers + [other])
        }
    }

    public struct Zip<A, B>: Publisher where A: Publisher, B: Publisher, A.Failure == B.Failure {

        public typealias Output = (A.Output, B.Output)
        public typealias Failure = A.Failure
        public let a: A
        public let b: B
        public init(_ a: A, _ b: B) {
            self.a = a
            self.b = b
        }
        public func receive<S: Subscriber>(subscriber: S) where B.Failure == S.Failure, S.Input == (A.Output, B.Output) {
            _dwZip2(a, b, AnySubscriber(subscriber))
        }
    }

    public struct Zip3<A, B, C>: Publisher where A: Publisher, B: Publisher, C: Publisher, A.Failure == B.Failure, A.Failure == C.Failure {

        public typealias Output = (A.Output, B.Output, C.Output)
        public typealias Failure = A.Failure
        public let a: A
        public let b: B
        public let c: C
        public init(_ a: A, _ b: B, _ c: C) {
            self.a = a
            self.b = b
            self.c = c
        }
        public func receive<S: Subscriber>(subscriber: S) where C.Failure == S.Failure, S.Input == (A.Output, B.Output, C.Output) {
            _dwZip3(a, b, c, AnySubscriber(subscriber))
        }
    }

    public struct Zip4<A, B, C, D>: Publisher where A: Publisher, B: Publisher, C: Publisher, D: Publisher, A.Failure == B.Failure, A.Failure == C.Failure, A.Failure == D.Failure {

        public typealias Output = (A.Output, B.Output, C.Output, D.Output)
        public typealias Failure = A.Failure
        public let a: A
        public let b: B
        public let c: C
        public let d: D
        public init(_ a: A, _ b: B, _ c: C, _ d: D) {
            self.a = a
            self.b = b
            self.c = c
            self.d = d
        }
        public func receive<S: Subscriber>(subscriber: S) where D.Failure == S.Failure, S.Input == (A.Output, B.Output, C.Output, D.Output) {
            _dwZip4(a, b, c, d, AnySubscriber(subscriber))
        }
    }

    public struct CombineLatest<A, B>: Publisher where A: Publisher, B: Publisher, A.Failure == B.Failure {

        public typealias Output = (A.Output, B.Output)
        public typealias Failure = A.Failure
        public let a: A
        public let b: B
        public init(_ a: A, _ b: B) {
            self.a = a
            self.b = b
        }
        public func receive<S: Subscriber>(subscriber: S) where B.Failure == S.Failure, S.Input == (A.Output, B.Output) {
            _dwCombineLatest2(a, b, AnySubscriber(subscriber))
        }
    }

    public struct CombineLatest3<A, B, C>: Publisher where A: Publisher, B: Publisher, C: Publisher, A.Failure == B.Failure, A.Failure == C.Failure {

        public typealias Output = (A.Output, B.Output, C.Output)
        public typealias Failure = A.Failure
        public let a: A
        public let b: B
        public let c: C
        public init(_ a: A, _ b: B, _ c: C) {
            self.a = a
            self.b = b
            self.c = c
        }
        public func receive<S: Subscriber>(subscriber: S) where C.Failure == S.Failure, S.Input == (A.Output, B.Output, C.Output) {
            _dwCombineLatest3(a, b, c, AnySubscriber(subscriber))
        }
    }

    public struct CombineLatest4<A, B, C, D>: Publisher where A: Publisher, B: Publisher, C: Publisher, D: Publisher, A.Failure == B.Failure, A.Failure == C.Failure, A.Failure == D.Failure {

        public typealias Output = (A.Output, B.Output, C.Output, D.Output)
        public typealias Failure = A.Failure
        public let a: A
        public let b: B
        public let c: C
        public let d: D
        public init(_ a: A, _ b: B, _ c: C, _ d: D) {
            self.a = a
            self.b = b
            self.c = c
            self.d = d
        }
        public func receive<S: Subscriber>(subscriber: S) where D.Failure == S.Failure, S.Input == (A.Output, B.Output, C.Output, D.Output) {
            _dwCombineLatest4(a, b, c, d, AnySubscriber(subscriber))
        }
    }

    public struct Concatenate<Prefix: Publisher, Suffix: Publisher>: Publisher where Prefix.Failure == Suffix.Failure, Prefix.Output == Suffix.Output {

        public typealias Output = Suffix.Output
        public typealias Failure = Suffix.Failure
        public let prefix: Prefix
        public let suffix: Suffix
        public init(prefix: Prefix, suffix: Suffix) { self.prefix = prefix; self.suffix = suffix }
        public func receive<S: Subscriber>(subscriber: S) where Suffix.Failure == S.Failure, Suffix.Output == S.Input {
            _dwConcatenate(prefix, suffix, AnySubscriber(subscriber))
        }
    }

}

extension Publishers.Drop: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.Drop<Upstream>, rhs: Publishers.Drop<Upstream>) -> Bool {
        return lhs.upstream == rhs.upstream
    }
}

extension Publishers.DropUntilOutput: Equatable where Upstream: Equatable, Other: Equatable {
    public static func == (lhs: Publishers.DropUntilOutput<Upstream, Other>, rhs: Publishers.DropUntilOutput<Upstream, Other>) -> Bool {
        return lhs.upstream == rhs.upstream && lhs.other == rhs.other
    }
}

extension Publishers.First: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.First<Upstream>, rhs: Publishers.First<Upstream>) -> Bool {
        return lhs.upstream == rhs.upstream
    }
}

extension Publishers.Last: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.Last<Upstream>, rhs: Publishers.Last<Upstream>) -> Bool {
        return lhs.upstream == rhs.upstream
    }
}

extension Publishers.Count: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.Count<Upstream>, rhs: Publishers.Count<Upstream>) -> Bool {
        return lhs.upstream == rhs.upstream
    }
}

extension Publishers.Collect: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.Collect<Upstream>, rhs: Publishers.Collect<Upstream>) -> Bool {
        return lhs.upstream == rhs.upstream
    }
}

extension Publishers.CollectByCount: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.CollectByCount<Upstream>, rhs: Publishers.CollectByCount<Upstream>) -> Bool {
        return lhs.upstream == rhs.upstream
    }
}

extension Publishers.IgnoreOutput: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.IgnoreOutput<Upstream>, rhs: Publishers.IgnoreOutput<Upstream>) -> Bool {
        return lhs.upstream == rhs.upstream
    }
}

extension Publishers.Contains: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.Contains<Upstream>, rhs: Publishers.Contains<Upstream>) -> Bool {
        return lhs.upstream == rhs.upstream
    }
}

extension Publishers.Output: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.Output<Upstream>, rhs: Publishers.Output<Upstream>) -> Bool {
        return lhs.upstream == rhs.upstream
    }
}

extension Publishers.ReplaceEmpty: Equatable where Upstream: Equatable, Upstream.Output: Equatable {
    public static func == (lhs: Publishers.ReplaceEmpty<Upstream>, rhs: Publishers.ReplaceEmpty<Upstream>) -> Bool {
        return lhs.upstream == rhs.upstream && lhs.output == rhs.output
    }
}

extension Publishers.ReplaceError: Equatable where Upstream: Equatable, Upstream.Output: Equatable {
    public static func == (lhs: Publishers.ReplaceError<Upstream>, rhs: Publishers.ReplaceError<Upstream>) -> Bool {
        return lhs.upstream == rhs.upstream && lhs.output == rhs.output
    }
}

extension Publishers.Retry: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.Retry<Upstream>, rhs: Publishers.Retry<Upstream>) -> Bool {
        return lhs.upstream == rhs.upstream
    }
}

extension Publishers.Sequence: Equatable where Elements: Equatable {
    public static func == (lhs: Publishers.Sequence<Elements, Failure>, rhs: Publishers.Sequence<Elements, Failure>) -> Bool {
        return lhs.sequence == rhs.sequence
    }
}

extension Publishers.SetFailureType: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.SetFailureType<Upstream, Failure>, rhs: Publishers.SetFailureType<Upstream, Failure>) -> Bool {
        return lhs.upstream == rhs.upstream
    }
}

extension Publishers.Merge: Equatable where A: Equatable, B: Equatable {
    public static func == (lhs: Publishers.Merge<A, B>, rhs: Publishers.Merge<A, B>) -> Bool {
        return lhs.a == rhs.a && lhs.b == rhs.b
    }
}

extension Publishers.Merge3: Equatable where A: Equatable, B: Equatable, C: Equatable {
    public static func == (lhs: Publishers.Merge3<A, B, C>, rhs: Publishers.Merge3<A, B, C>) -> Bool {
        return lhs.a == rhs.a && lhs.b == rhs.b && lhs.c == rhs.c
    }
}

extension Publishers.Merge4: Equatable where A: Equatable, B: Equatable, C: Equatable, D: Equatable {
    public static func == (lhs: Publishers.Merge4<A, B, C, D>, rhs: Publishers.Merge4<A, B, C, D>) -> Bool {
        return lhs.a == rhs.a && lhs.b == rhs.b && lhs.c == rhs.c && lhs.d == rhs.d
    }
}

extension Publishers.Merge5: Equatable where A: Equatable, B: Equatable, C: Equatable, D: Equatable, E: Equatable {
    public static func == (lhs: Publishers.Merge5<A, B, C, D, E>, rhs: Publishers.Merge5<A, B, C, D, E>) -> Bool {
        return lhs.a == rhs.a && lhs.b == rhs.b && lhs.c == rhs.c && lhs.d == rhs.d && lhs.e == rhs.e
    }
}

extension Publishers.Merge6: Equatable where A: Equatable, B: Equatable, C: Equatable, D: Equatable, E: Equatable, F: Equatable {
    public static func == (lhs: Publishers.Merge6<A, B, C, D, E, F>, rhs: Publishers.Merge6<A, B, C, D, E, F>) -> Bool {
        return lhs.a == rhs.a && lhs.b == rhs.b && lhs.c == rhs.c && lhs.d == rhs.d && lhs.e == rhs.e && lhs.f == rhs.f
    }
}

extension Publishers.Merge7: Equatable where A: Equatable, B: Equatable, C: Equatable, D: Equatable, E: Equatable, F: Equatable, G: Equatable {
    public static func == (lhs: Publishers.Merge7<A, B, C, D, E, F, G>, rhs: Publishers.Merge7<A, B, C, D, E, F, G>) -> Bool {
        return lhs.a == rhs.a && lhs.b == rhs.b && lhs.c == rhs.c && lhs.d == rhs.d && lhs.e == rhs.e && lhs.f == rhs.f && lhs.g == rhs.g
    }
}

extension Publishers.Merge8: Equatable where A: Equatable, B: Equatable, C: Equatable, D: Equatable, E: Equatable, F: Equatable, G: Equatable, H: Equatable {
    public static func == (lhs: Publishers.Merge8<A, B, C, D, E, F, G, H>, rhs: Publishers.Merge8<A, B, C, D, E, F, G, H>) -> Bool {
        return lhs.a == rhs.a && lhs.b == rhs.b && lhs.c == rhs.c && lhs.d == rhs.d && lhs.e == rhs.e && lhs.f == rhs.f && lhs.g == rhs.g && lhs.h == rhs.h
    }
}

extension Publishers.MergeMany: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.MergeMany<Upstream>, rhs: Publishers.MergeMany<Upstream>) -> Bool {
        return lhs.publishers == rhs.publishers
    }
}

extension Publishers.Zip: Equatable where A: Equatable, B: Equatable {
    public static func == (lhs: Publishers.Zip<A, B>, rhs: Publishers.Zip<A, B>) -> Bool {
        return lhs.a == rhs.a && lhs.b == rhs.b
    }
}

extension Publishers.Zip3: Equatable where A: Equatable, B: Equatable, C: Equatable {
    public static func == (lhs: Publishers.Zip3<A, B, C>, rhs: Publishers.Zip3<A, B, C>) -> Bool {
        return lhs.a == rhs.a && lhs.b == rhs.b && lhs.c == rhs.c
    }
}

extension Publishers.Zip4: Equatable where A: Equatable, B: Equatable, C: Equatable, D: Equatable {
    public static func == (lhs: Publishers.Zip4<A, B, C, D>, rhs: Publishers.Zip4<A, B, C, D>) -> Bool {
        return lhs.a == rhs.a && lhs.b == rhs.b && lhs.c == rhs.c && lhs.d == rhs.d
    }
}

extension Publishers.CombineLatest: Equatable where A: Equatable, B: Equatable {
    public static func == (lhs: Publishers.CombineLatest<A, B>, rhs: Publishers.CombineLatest<A, B>) -> Bool {
        return lhs.a == rhs.a && lhs.b == rhs.b
    }
}

extension Publishers.CombineLatest3: Equatable where A: Equatable, B: Equatable, C: Equatable {
    public static func == (lhs: Publishers.CombineLatest3<A, B, C>, rhs: Publishers.CombineLatest3<A, B, C>) -> Bool {
        return lhs.a == rhs.a && lhs.b == rhs.b && lhs.c == rhs.c
    }
}

extension Publishers.CombineLatest4: Equatable where A: Equatable, B: Equatable, C: Equatable, D: Equatable {
    public static func == (lhs: Publishers.CombineLatest4<A, B, C, D>, rhs: Publishers.CombineLatest4<A, B, C, D>) -> Bool {
        return lhs.a == rhs.a && lhs.b == rhs.b && lhs.c == rhs.c && lhs.d == rhs.d
    }
}

extension Publishers.Concatenate: Equatable where Prefix: Equatable, Suffix: Equatable {
    public static func == (lhs: Publishers.Concatenate<Prefix, Suffix>, rhs: Publishers.Concatenate<Prefix, Suffix>) -> Bool {
        return lhs.prefix == rhs.prefix && lhs.suffix == rhs.suffix
    }
}
