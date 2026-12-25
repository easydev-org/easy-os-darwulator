// P27.5: Combine Apple-ABI client (compiled unchanged against the macOS 26
// SDK; exercises the full public Combine surface: all Publishers.* types,
// operators, subjects, Just/Empty/Fail/Future/Deferred/Record, Optional and
// Result publishers, @Published/ObservableObject, connectable publishers,
// Encoder/Decoder and AsyncSequence publishers).
import Combine
import Foundation

final class CSModel: ObservableObject {
    @Published var count: Int = 0
}

final class CSDecoder: TopLevelDecoder {
    typealias Input = Data
    func decode<T>(_ type: T.Type, from: Data) throws -> T { fatalError() }
}

final class CSEncoder: TopLevelEncoder {
    typealias Output = Data
    func encode<T>(_ value: T) throws -> Data { fatalError() }
}

private struct CSError: Error {}

func combineSurface() {
    let subject = PassthroughSubject<Int, Never>()
    let cvs = CurrentValueSubject<Int, Never>(0)
    let just = Just(41)
    let empty = Empty<Int, Never>()
    let fail = Fail<Int, CSError>(error: CSError())
    let future = Future<Int, Never> { $0(.success(1)) }
    let deferred = Deferred { Just(1) }

    // ---- Just ----
    _ = just.map { $0 + 1 }.sink { _ in }
    _ = just.filter { $0 > 0 }.sink { _ in }
    _ = just.compactMap { $0 > 0 ? $0 : nil }.sink { _ in }
    _ = just.collect().sink { _ in }
    _ = just.prepend(1, 2).sink { _ in }
    _ = just.append(1, 2).sink { _ in }
    _ = just.prepend([1, 2]).sink { _ in }
    _ = just.append([1, 2]).sink { _ in }
    _ = just.first().sink { _ in }
    _ = just.last().sink { _ in }
    _ = just.first(where: { $0 > 0 }).sink { _ in }
    _ = just.last(where: { $0 > 0 }).sink { _ in }
    _ = just.dropFirst().sink { _ in }
    _ = just.drop(while: { $0 < 0 }).sink { _ in }
    _ = just.prefix(1).sink { _ in }
    _ = just.prefix(while: { $0 > 0 }).sink { _ in }
    _ = just.output(at: 0).sink { _ in }
    _ = just.output(in: 0..<1).sink { _ in }
    _ = just.count().sink { _ in }
    _ = just.contains(41).sink { _ in }
    _ = just.contains(where: { $0 > 0 }).sink { _ in }
    _ = just.allSatisfy({ $0 > 0 }).sink { _ in }
    _ = just.removeDuplicates().sink { _ in }
    _ = just.removeDuplicates(by: ==).sink { _ in }
    _ = just.replaceEmpty(with: 0).sink { _ in }
    _ = just.replaceError(with: 0).sink { _ in }
    _ = just.retry(1).sink { _ in }
    _ = just.ignoreOutput().sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = just.min().sink { _ in }
    _ = just.max().sink { _ in }
    _ = just.min(by: <).sink { _ in }
    _ = just.max(by: <).sink { _ in }
    _ = just.mapError { $0 as Error }.sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = just.setFailureType(to: CSError.self).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = just.tryMap { $0 }.sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = just.reduce(0, +).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = just.scan(0, +).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = just.tryReduce(0, +).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = just.tryScan(0, +).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = just.tryAllSatisfy { $0 > 0 }.sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = just.tryContains { $0 > 0 }.sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = just.tryRemoveDuplicates(by: ==).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = just.eraseToAnyPublisher().sink { _ in }

    // ---- Sequence.publisher ----
    let seq = [1, 2, 3].publisher
    _ = seq.map { $0 * 2 }.sink { _ in }
    _ = seq.filter { $0 > 1 }.sink { _ in }
    _ = seq.compactMap { $0 > 1 ? $0 : nil }.sink { _ in }
    _ = seq.reduce(0, +).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = seq.scan(0, +).sink { _ in }
    _ = seq.allSatisfy { $0 > 0 }.sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = seq.contains(2).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = seq.contains(where: { $0 > 1 }).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = seq.count().sink { _ in }
    _ = seq.first().sink { _ in }
    _ = seq.first(where: { $0 > 1 }).sink { _ in }
    _ = seq.last().sink { _ in }
    _ = seq.last(where: { $0 > 1 }).sink { _ in }
    _ = seq.min().sink { _ in }
    _ = seq.max().sink { _ in }
    _ = seq.min(by: <).sink { _ in }
    _ = seq.max(by: <).sink { _ in }
    _ = seq.output(at: 1).sink { _ in }
    _ = seq.output(in: 1..<2).sink { _ in }
    _ = seq.dropFirst().sink { _ in }
    _ = seq.drop(while: { $0 < 2 }).sink { _ in }
    _ = seq.prefix(2).sink { _ in }
    _ = seq.prefix(while: { $0 < 3 }).sink { _ in }
    _ = seq.removeDuplicates().sink { _ in }
    _ = ([1, nil, 3] as [Int?]).publisher.replaceNil(with: 0).sink { _ in }
    _ = seq.prepend(0).sink { _ in }
    _ = seq.append(4).sink { _ in }
    _ = seq.prepend([0]).sink { _ in }
    _ = seq.append([4]).sink { _ in }
    _ = seq.setFailureType(to: CSError.self).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = seq.ignoreOutput().sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = seq.eraseToAnyPublisher().sink { _ in }

    // ---- Subjects / concrete publishers with operators ----
    _ = empty.eraseToAnyPublisher().sink { _ in }
    _ = fail.eraseToAnyPublisher().map { $0 }.sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = subject.map { $0 * 2 }.filter { $0 > 1 }.sink { _ in }
    _ = subject.compactMap { $0 > 0 ? $0 : nil }.sink { _ in }
    _ = subject.scan(0, +).sink { _ in }
    _ = subject.reduce(0, +).sink { _ in }
    _ = subject.count().sink { _ in }
    _ = subject.collect().sink { _ in }
    _ = subject.collect(2).sink { _ in }
    _ = subject.first().sink { _ in }
    _ = subject.first(where: { $0 > 0 }).sink { _ in }
    _ = subject.last().sink { _ in }
    _ = subject.last(where: { $0 > 0 }).sink { _ in }
    _ = subject.dropFirst().sink { _ in }
    _ = subject.drop(while: { $0 < 0 }).sink { _ in }
    _ = subject.prefix(1).sink { _ in }
    _ = subject.prefix(while: { $0 < 0 }).sink { _ in }
    _ = subject.output(at: 0).sink { _ in }
    _ = subject.output(in: 0..<1).sink { _ in }
    _ = subject.allSatisfy { $0 > 0 }.sink { _ in }
    _ = subject.contains(1).sink { _ in }
    _ = subject.contains(where: { $0 > 0 }).sink { _ in }
    _ = subject.removeDuplicates().sink { _ in }
    _ = subject.removeDuplicates(by: ==).sink { _ in }
    _ = subject.min().sink { _ in }
    _ = subject.max().sink { _ in }
    _ = subject.min(by: <).sink { _ in }
    _ = subject.max(by: <).sink { _ in }
    _ = subject.replaceEmpty(with: 0).sink { _ in }
    _ = subject.replaceError(with: 0).sink { _ in }
    _ = subject.retry(1).sink { _ in }
    _ = subject.ignoreOutput().sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = subject.merge(with: seq).sink { _ in }
    _ = subject.merge(with: cvs, just, future).sink { _ in }
    _ = subject.merge(with: cvs, just, future, deferred, empty).sink { _ in }
    _ = subject.merge(with: cvs, just, future, deferred, empty, Just(1)).sink { _ in }
    _ = subject.zip(cvs).sink { _ in }
    _ = subject.zip(cvs, just).sink { _ in }
    _ = subject.zip(cvs, just, future).sink { _ in }
    _ = subject.zip(cvs) { a, b in a + b }.sink { _ in }
    _ = subject.zip(cvs, just) { a, b, c in a + b + c }.sink { _ in }
    _ = subject.zip(cvs, just, future) { a, b, c, d in a + b + c + d }.sink { _ in }
    _ = subject.combineLatest(cvs).sink { _ in }
    _ = subject.combineLatest(cvs, just).sink { _ in }
    _ = subject.combineLatest(cvs, just, future).sink { _ in }
    _ = subject.combineLatest(cvs) { a, b in a + b }.sink { _ in }
    _ = subject.combineLatest(cvs, just) { a, b, c in a + b + c }.sink { _ in }
    _ = subject.combineLatest(cvs, just, future) { a, b, c, d in a + b + c + d }.sink { _ in }
    _ = subject.prepend(0).sink { _ in }
    _ = subject.append(0).sink { _ in }
    _ = subject.prepend(seq).sink { _ in }
    _ = subject.append(seq).sink { _ in }
    _ = subject.prepend([0]).sink { _ in }
    _ = subject.append([0]).sink { _ in }
    _ = subject.flatMap { Just($0) }.sink { _ in }
    _ = subject.flatMap(maxPublishers: .max(1)) { Just($0) }.sink { _ in }
    _ = subject.mapError { $0 as Error }.sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = subject.catch { _ in Just(0) }.sink { _ in }
    _ = subject.tryCatch { _ in Just(0) }.sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = subject.tryMap { $0 }.sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = subject.tryFilter { $0 > 0 }.sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = subject.tryCompactMap { $0 > 0 ? $0 : nil }.sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = subject.tryDrop(while: { $0 < 0 }).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = subject.tryPrefix(while: { $0 > 0 }).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = subject.tryFirst(where: { $0 > 0 }).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = subject.tryLast(where: { $0 > 0 }).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = subject.tryRemoveDuplicates(by: ==).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = subject.tryScan(0, +).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = subject.tryReduce(0, +).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = subject.tryContains(where: { $0 > 0 }).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = subject.tryAllSatisfy { $0 > 0 }.sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = subject.tryMin(by: <).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = subject.tryMax(by: <).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = subject.buffer(size: 2, prefetch: .keepFull, whenFull: .dropOldest).sink { _ in }
    _ = subject.buffer(size: 2, prefetch: .byRequest, whenFull: .dropNewest).sink { _ in }
    _ = fail.buffer(size: 2, prefetch: .keepFull, whenFull: .customError { CSError() }).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = subject.handleEvents(receiveSubscription: { _ in }, receiveOutput: { _ in }, receiveCompletion: { _ in }, receiveCancel: {}, receiveRequest: { _ in }).sink { _ in }
    _ = subject.print("x").sink { _ in }
    _ = subject.breakpoint(receiveSubscription: { _ in true }, receiveOutput: { _ in false }, receiveCompletion: { _ in false }).sink { _ in }
    _ = subject.breakpointOnError().sink { _ in }
    _ = subject.assertNoFailure().sink { _ in }
    _ = subject.eraseToAnyPublisher().sink { _ in }
    _ = subject.subscribe(cvs)
    _ = subject.subscribe(on: ImmediateScheduler.shared).sink { _ in }
    _ = subject.receive(on: ImmediateScheduler.shared).sink { _ in }
    _ = subject.measureInterval(using: ImmediateScheduler.shared).sink { _ in }
    _ = subject.debounce(for: .seconds(1), scheduler: ImmediateScheduler.shared).sink { _ in }
    _ = subject.throttle(for: .seconds(1), scheduler: ImmediateScheduler.shared, latest: true).sink { _ in }
    _ = subject.delay(for: .seconds(1), scheduler: ImmediateScheduler.shared).sink { _ in }
    _ = subject.timeout(.seconds(1), scheduler: ImmediateScheduler.shared).sink { _ in }
    _ = subject.timeout(.seconds(1), scheduler: ImmediateScheduler.shared, customError: nil).sink { _ in }
    _ = subject.share().sink { _ in }
    _ = subject.makeConnectable().connect()
    _ = subject.makeConnectable().autoconnect().sink { _ in }
    _ = subject.multicast { PassthroughSubject<Int, Never>() }.connect()
    _ = subject.multicast(subject: PassthroughSubject<Int, Never>()).autoconnect().sink { _ in }

    _ = cvs.value
    _ = cvs.map { $0 }.sink { _ in }

    // ---- Optional / Result publishers ----
    let opt: Int? = 1
    _ = opt.publisher.map { $0 + 1 }.sink { _ in }
    _ = opt.publisher.filter { $0 > 0 }.sink { _ in }
    _ = opt.publisher.compactMap { $0 > 0 ? $0 : nil }.sink { _ in }
    _ = opt.publisher.collect().sink { _ in }
    _ = opt.publisher.count().sink { _ in }
    _ = opt.publisher.first().sink { _ in }
    _ = opt.publisher.last().sink { _ in }
    _ = opt.publisher.dropFirst().sink { _ in }
    _ = opt.publisher.prefix(1).sink { _ in }
    _ = opt.publisher.replaceEmpty(with: 0).sink { _ in }
    _ = opt.publisher.replaceError(with: 0).sink { _ in }
    _ = opt.publisher.contains(1).sink { _ in }
    _ = opt.publisher.removeDuplicates().sink { _ in }
    _ = opt.publisher.allSatisfy { $0 > 0 }.sink { _ in }
    _ = opt.publisher.ignoreOutput().sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = opt.publisher.min().sink { _ in }
    _ = opt.publisher.max().sink { _ in }
    _ = opt.publisher.reduce(0, +).sink { _ in }
    _ = opt.publisher.scan(0, +).sink { _ in }
    _ = opt.publisher.retry(1).sink { _ in }

    let res: Result<Int, CSError> = .success(1)
    _ = res.publisher.map { $0 + 1 }.sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = res.publisher.mapError { $0 as Error }.sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = res.publisher.collect().sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = res.publisher.count().sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = res.publisher.first().sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = res.publisher.last().sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = res.publisher.contains(1).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = res.publisher.removeDuplicates().sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = res.publisher.allSatisfy { $0 > 0 }.sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = res.publisher.ignoreOutput().sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = res.publisher.min().sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = res.publisher.max().sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = res.publisher.reduce(0, +).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = res.publisher.scan(0, +).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = res.publisher.replaceError(with: 0).sink { _ in }
    _ = res.publisher.retry(1).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = Result<Int, Never>.success(1).publisher.setFailureType(to: CSError.self).sink(receiveCompletion: { _ in }, receiveValue: { _ in })

    // ---- Record ----
    let rec = Record<Int, CSError> { recording in
        recording.receive(1)
        recording.receive(completion: .finished)
    }
    _ = rec.recording.output
    _ = rec.recording.completion
    _ = Record<Int, CSError>(recording: rec.recording).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = Record<Int, CSError>(output: [1], completion: .finished)
    _ = rec.map { $0 + 1 }.sink(receiveCompletion: { _ in }, receiveValue: { _ in })

    // ---- Future / Deferred / Empty / Fail ----
    // future.value is async; covered in combineSurfaceAsync
    _ = future.map { $0 + 1 }.sink { _ in }
    _ = deferred.map { $0 + 1 }.sink { _ in }
    _ = empty.replaceEmpty(with: 1).sink { _ in }
    _ = Fail<Int, CSError>(error: CSError()).map { $0 + 1 }.sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = Empty<Int, Never>(completeImmediately: false).sink { _ in }

    // ---- @Published / ObservableObject ----
    let model = CSModel()
    _ = model.$count.map { $0 + 1 }.sink { _ in }
    _ = model.objectWillChange.sink { _ in }
    var published = Published(initialValue: 1)
    let p = published.projectedValue
    _ = p.sink { _ in }
    _ = model.count

    // ---- Encoder / Decoder ----
    _ = Just(1).encode(encoder: CSEncoder()).sink(receiveCompletion: { _ in }, receiveValue: { _ in })
    _ = Just(Data()).decode(type: Int.self, decoder: CSDecoder()).sink(receiveCompletion: { _ in }, receiveValue: { _ in })

    // ---- Derived publisher types (type surface) ----
    let mapped: Publishers.Map<Just<Int>, Int> = just.map { $0 }
    _ = mapped.upstream
    _ = mapped.transform
    _ = Publishers.TryMap(upstream: just, transform: { $0 })
    _ = Publishers.Filter(upstream: just, isIncluded: { _ in true })
    _ = Publishers.TryFilter(upstream: just, isIncluded: { _ in true })
    _ = Publishers.CompactMap(upstream: just, transform: { $0 as Int? })
    _ = Publishers.TryCompactMap(upstream: just, transform: { $0 as Int? })
    _ = Publishers.Reduce(upstream: just, initial: 0, nextPartialResult: +)
    _ = Publishers.TryReduce(upstream: just, initial: 0, nextPartialResult: +)
    _ = Publishers.Scan(upstream: just, initialResult: 0, nextPartialResult: +)
    _ = Publishers.TryScan(upstream: just, initialResult: 0, nextPartialResult: +)
    _ = Publishers.RemoveDuplicates(upstream: just, predicate: ==)
    _ = Publishers.TryRemoveDuplicates(upstream: just, predicate: ==)
    _ = Publishers.Drop(upstream: just, count: 1)
    _ = Publishers.DropWhile(upstream: just, predicate: { _ in false })
    _ = Publishers.TryDropWhile(upstream: just, predicate: { _ in false })
    _ = Publishers.DropUntilOutput(upstream: just, other: Just(()))
    _ = Publishers.PrefixWhile(upstream: just, predicate: { _ in true })
    _ = Publishers.TryPrefixWhile(upstream: just, predicate: { _ in true })
    _ = Publishers.PrefixUntilOutput(upstream: just, other: Just(()))
    _ = Publishers.First(upstream: just)
    _ = Publishers.FirstWhere(upstream: just, predicate: { _ in true })
    _ = Publishers.TryFirstWhere(upstream: just, predicate: { _ in true })
    _ = Publishers.Last(upstream: just)
    _ = Publishers.LastWhere(upstream: just, predicate: { _ in true })
    _ = Publishers.TryLastWhere(upstream: just, predicate: { _ in true })
    _ = Publishers.Count(upstream: just)
    _ = Publishers.Collect(upstream: just)
    _ = Publishers.CollectByCount(upstream: just, count: 1)
    _ = Publishers.CollectByTime(upstream: just, strategy: .byTime(ImmediateScheduler.shared, .seconds(1)), options: nil)
    _ = Publishers.CollectByTime(upstream: just, strategy: .byTimeOrCount(ImmediateScheduler.shared, .seconds(1), 2), options: nil)
    _ = Publishers.IgnoreOutput(upstream: just)
    _ = Publishers.AllSatisfy(upstream: just, predicate: { _ in true })
    _ = Publishers.TryAllSatisfy(upstream: just, predicate: { _ in true })
    _ = Publishers.Contains(upstream: just, output: 1)
    _ = Publishers.ContainsWhere(upstream: just, predicate: { _ in true })
    _ = Publishers.TryContainsWhere(upstream: just, predicate: { _ in true })
    _ = Publishers.Comparison(upstream: just, areInIncreasingOrder: <)
    _ = Publishers.TryComparison(upstream: just, areInIncreasingOrder: <)
    _ = Publishers.Output(upstream: just, range: 0..<1)
    _ = Publishers.ReplaceEmpty(upstream: just, output: 0)
    _ = Publishers.ReplaceError(upstream: just, output: 0)
    _ = Publishers.MapError(upstream: just, transform: { $0 as Error })
    _ = Publishers.MapError(upstream: just, { $0 as Error })
    _ = Publishers.Catch(upstream: just, handler: { _ in Just(0) })
    _ = Publishers.TryCatch(upstream: just, handler: { _ in Just(0) })
    _ = Publishers.Retry(upstream: just, retries: 1)
    _ = Publishers.Buffer(upstream: just, size: 1, prefetch: .keepFull, whenFull: .dropOldest)
    _ = Publishers.Print(upstream: just, prefix: "p")
    _ = Publishers.HandleEvents(upstream: just, receiveSubscription: nil, receiveOutput: nil, receiveCompletion: nil, receiveCancel: nil, receiveRequest: { _ in })
    _ = Publishers.Breakpoint(upstream: just, receiveSubscription: nil, receiveOutput: nil, receiveCompletion: nil)
    _ = Publishers.AssertNoFailure(upstream: just, prefix: "", file: #file, line: #line)
    _ = Publishers.Decode<Just<Data>, Int, CSDecoder>(upstream: Just(Data()), decoder: CSDecoder())
    _ = Publishers.Encode(upstream: Just(1), encoder: CSEncoder())
    _ = Publishers.SetFailureType<Just<Int>, CSError>(upstream: just)
    _ = Publishers.FlatMap<Just<Int>, Just<Int>>(upstream: just, maxPublishers: .max(1), transform: { Just($0) })
    _ = Publishers.SwitchToLatest<Just<Int>, Just<Just<Int>>>(upstream: Just(just))
    _ = Publishers.MakeConnectable(upstream: just).connect()
    _ = Publishers.Autoconnect(upstream: Publishers.MakeConnectable(upstream: just))
    _ = Publishers.Multicast(upstream: just, createSubject: { PassthroughSubject<Int, Never>() })
    _ = Publishers.Share(upstream: just)
    _ = Publishers.PrefetchStrategy.keepFull
    _ = Publishers.PrefetchStrategy.byRequest
    _ = Publishers.BufferingStrategy<CSError>.dropNewest
    _ = Publishers.BufferingStrategy<CSError>.dropOldest
    _ = Publishers.BufferingStrategy<CSError>.customError { CSError() }
    _ = Publishers.TimeGroupingStrategy<ImmediateScheduler>.byTime(ImmediateScheduler.shared, .seconds(1))
    _ = Publishers.SubscribeOn(upstream: just, scheduler: ImmediateScheduler.shared, options: nil)
    _ = Publishers.ReceiveOn(upstream: just, scheduler: ImmediateScheduler.shared, options: nil)
    _ = Publishers.MeasureInterval(upstream: just, scheduler: ImmediateScheduler.shared)
    _ = Publishers.Debounce(upstream: just, dueTime: .seconds(1), scheduler: ImmediateScheduler.shared, options: nil)
    _ = Publishers.Throttle(upstream: just, interval: .seconds(1), scheduler: ImmediateScheduler.shared, latest: true)
    _ = Publishers.Delay(upstream: just, interval: .seconds(1), tolerance: .seconds(1), scheduler: ImmediateScheduler.shared, options: nil)
    _ = Publishers.Timeout(upstream: just, interval: .seconds(1), scheduler: ImmediateScheduler.shared, options: nil, customError: nil)
    let mkp: Publishers.MapKeyPath<Just<Int>, Int> = just.map(\.self)
    _ = mkp.upstream; _ = mkp.keyPath
    let mkp2: Publishers.MapKeyPath2<Just<Int>, Int, Int> = just.map(\.self, \.self)
    _ = mkp2.keyPath0; _ = mkp2.keyPath1
    let mkp3: Publishers.MapKeyPath3<Just<Int>, Int, Int, Int> = just.map(\.self, \.self, \.self)
    _ = mkp3.keyPath0; _ = mkp3.keyPath1; _ = mkp3.keyPath2
    _ = Publishers.Sequence<[Int], Never>(sequence: [1, 2])
    _ = Publishers.Merge(just, Just(1))
    _ = Publishers.Merge3(just, just, just)
    _ = Publishers.Merge4(just, just, just, just)
    _ = Publishers.Merge5(just, just, just, just, just)
    _ = Publishers.Merge6(just, just, just, just, just, just)
    _ = Publishers.Merge7(just, just, just, just, just, just, just)
    _ = Publishers.Merge8(just, just, just, just, just, just, just, just)
    _ = Publishers.MergeMany([just, just])
    _ = Publishers.Merge(just, just).merge(with: just)
    _ = Publishers.Merge3(just, just, just).merge(with: just)
    _ = Publishers.Merge4(just, just, just, just).merge(with: just)
    _ = Publishers.Merge5(just, just, just, just, just).merge(with: just)
    _ = Publishers.Merge6(just, just, just, just, just, just).merge(with: just)
    _ = Publishers.Merge7(just, just, just, just, just, just, just).merge(with: just)
    _ = Publishers.Merge8(just, just, just, just, just, just, just, just).merge(with: just)
    _ = Publishers.Zip(just, Just(1))
    _ = Publishers.Zip3(just, just, just)
    _ = Publishers.Zip4(just, just, just, just)
    _ = Publishers.CombineLatest(just, Just(1))
    _ = Publishers.CombineLatest3(just, just, just)
    _ = Publishers.CombineLatest4(just, just, just, just)
    _ = Publishers.Concatenate(prefix: just, suffix: Just(1))

    // ---- switchToLatest ----
    let nested = PassthroughSubject<PassthroughSubject<Int, Never>, Never>()
    _ = nested.switchToLatest().sink { _ in }
    let nestedJust = Just(Just(1))
    _ = nestedJust.switchToLatest().sink { _ in }
}

func combineSurfaceAsync() async {
    let subject = PassthroughSubject<Int, Never>()
    for try await v in subject.values { _ = v }
    for await v in Just(1).values { _ = v }
    let ap = AsyncPublisher(subject)
    var it = ap.makeAsyncIterator()
    _ = await it.next()
    let atp = AsyncThrowingPublisher(subject)
    var it2 = atp.makeAsyncIterator()
    _ = try? await it2.next()
}
