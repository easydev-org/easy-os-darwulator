// =====================================================================
// Combine — extra operators (P22 follow-up):
//   buffer, retry, switchToLatest, catch/tryCatch, mapError, reduce,
//   allSatisfy, ignoreOutput, first(where:), last, output(at:in:),
//   replaceEmpty, prepend, append, collect(count), drop(while:),
//   prefix(while:), replaceNil, min/max, and the throwing variants.
// =====================================================================

extension Publisher {
    public func catchError<P: Publisher>(_ handler: @escaping (Failure) -> P) -> AnyPublisher<Output, P.Failure> where P.Output == Output {
        return AnyPublisher<Output, P.Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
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
    }
    /// Apple spelling: `catch(_:)` (reserved word).
    public func `catch`<P: Publisher>(_ handler: @escaping (Failure) -> P) -> AnyPublisher<Output, P.Failure> where P.Output == Output {
        return catchError(handler)
    }
    public func tryCatch<P: Publisher>(_ handler: @escaping (Failure) throws -> P) -> AnyPublisher<Output, Error> where P.Output == Output {
        return AnyPublisher<Output, Error> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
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
                        } catch {
                            sub.receive(completion: .failure(error))
                        }
                    }
                }))
        }
    }
    public func mapError<E: Error>(_ transform: @escaping (Failure) -> E) -> AnyPublisher<Output, E> {
        return AnyPublisher<Output, E> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in sub.receive(v) },
                receiveCompletion: { c in
                    switch c {
                    case .finished: sub.receive(completion: .finished)
                    case .failure(let e): sub.receive(completion: .failure(transform(e)))
                    }
                }))
        }
    }
    public func reduce<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Output) -> T) -> AnyPublisher<T, Failure> {
        var acc = initialResult
        return AnyPublisher<T, Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in acc = nextPartialResult(acc, v); return .unlimited },
                receiveCompletion: { c in
                    if case .finished = c { _ = sub.receive(acc) }
                    sub.receive(completion: c)
                }))
        }
    }
    public func tryReduce<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Output) throws -> T) -> AnyPublisher<T, Error> {
        var acc = initialResult
        return AnyPublisher<T, Error> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in
                    do { acc = try nextPartialResult(acc, v); return .unlimited }
                    catch { sub.receive(completion: .failure(error)); return .none }
                },
                receiveCompletion: { c in
                    switch c {
                    case .finished: _ = sub.receive(acc); sub.receive(completion: .finished)
                    case .failure(let e): sub.receive(completion: .failure(e))
                    }
                }))
        }
    }
    public func allSatisfy(_ predicate: @escaping (Output) -> Bool) -> AnyPublisher<Bool, Failure> {
        var all = true
        return AnyPublisher<Bool, Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in if !predicate(v) { all = false }; return .unlimited },
                receiveCompletion: { c in
                    if case .finished = c { _ = sub.receive(all) }
                    sub.receive(completion: c)
                }))
        }
    }
    public func tryAllSatisfy(_ predicate: @escaping (Output) throws -> Bool) -> AnyPublisher<Bool, Error> {
        var all = true
        return AnyPublisher<Bool, Error> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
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
    }
    public func ignoreOutput() -> AnyPublisher<Never, Failure> {
        return AnyPublisher<Never, Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { _ in .unlimited },
                receiveCompletion: { sub.receive(completion: $0) }))
        }
    }
    public func first(where predicate: @escaping (Output) -> Bool) -> AnyPublisher<Output, Failure> {
        var done = false
        return AnyPublisher<Output, Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in
                    if !done && predicate(v) { done = true; return sub.receive(v) }
                    return .unlimited
                },
                receiveCompletion: { c in if !done { sub.receive(completion: c) } }))
        }
    }
    public func last() -> AnyPublisher<Output, Failure> {
        var lastVal: Output? = nil
        var has = false
        return AnyPublisher<Output, Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in lastVal = v; has = true; return .unlimited },
                receiveCompletion: { c in
                    if case .finished = c, has, let l = lastVal { _ = sub.receive(l) }
                    sub.receive(completion: c)
                }))
        }
    }
    public func last(where predicate: @escaping (Output) -> Bool) -> AnyPublisher<Output, Failure> {
        var lastVal: Output? = nil
        var has = false
        return AnyPublisher<Output, Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in if predicate(v) { lastVal = v; has = true }; return .unlimited },
                receiveCompletion: { c in
                    if case .finished = c, has, let l = lastVal { _ = sub.receive(l) }
                    sub.receive(completion: c)
                }))
        }
    }
    public func output(at index: Int) -> AnyPublisher<Output, Failure> {
        var n = 0
        return AnyPublisher<Output, Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in let hit = (n == index); n += 1; return hit ? sub.receive(v) : .unlimited },
                receiveCompletion: { sub.receive(completion: $0) }))
        }
    }
    public func output(in range: Range<Int>) -> AnyPublisher<Output, Failure> {
        var n = 0
        return AnyPublisher<Output, Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in let hit = range.contains(n); n += 1; return hit ? sub.receive(v) : .unlimited },
                receiveCompletion: { sub.receive(completion: $0) }))
        }
    }
    public func replaceEmpty(with output: Output) -> AnyPublisher<Output, Failure> {
        var got = false
        return AnyPublisher<Output, Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in got = true; return sub.receive(v) },
                receiveCompletion: { c in
                    if case .finished = c, !got { _ = sub.receive(output) }
                    sub.receive(completion: c)
                }))
        }
    }
    public func prepend<P: Publisher>(_ publisher: P) -> AnyPublisher<Output, Failure> where P.Output == Output, P.Failure == Failure {
        return AnyPublisher<Output, Failure> { sub in
            publisher.receive(subscriber: AnySubscriber<P.Output, P.Failure>(
                receiveSubscription: { _ in },
                receiveValue: { v in sub.receive(v) },
                receiveCompletion: { c in
                    if case .finished = c {
                        self.receive(subscriber: AnySubscriber<Output, Failure>(
                            receiveSubscription: { sub.receive(subscription: $0) },
                            receiveValue: { v in sub.receive(v) },
                            receiveCompletion: { sub.receive(completion: $0) }))
                    } else { sub.receive(completion: c) }
                }))
        }
    }
    public func prepend(_ elements: Output...) -> AnyPublisher<Output, Failure> {
        return AnyPublisher<Output, Failure> { sub in
            for e in elements { _ = sub.receive(e) }
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in sub.receive(v) },
                receiveCompletion: { sub.receive(completion: $0) }))
        }
    }
    public func append<P: Publisher>(_ publisher: P) -> AnyPublisher<Output, Failure> where P.Output == Output, P.Failure == Failure {
        return AnyPublisher<Output, Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in sub.receive(v) },
                receiveCompletion: { c in
                    if case .finished = c {
                        publisher.receive(subscriber: AnySubscriber<P.Output, P.Failure>(
                            receiveSubscription: { _ in },
                            receiveValue: { v in sub.receive(v) },
                            receiveCompletion: { sub.receive(completion: $0) }))
                    } else { sub.receive(completion: c) }
                }))
        }
    }
    public func append(_ elements: Output...) -> AnyPublisher<Output, Failure> {
        return AnyPublisher<Output, Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in sub.receive(v) },
                receiveCompletion: { c in
                    if case .finished = c {
                        for e in elements { _ = sub.receive(e) }
                        sub.receive(completion: .finished)
                    } else { sub.receive(completion: c) }
                }))
        }
    }
    public func collect(_ count: Int) -> AnyPublisher<[Output], Failure> {
        var buf: [Output] = []
        return AnyPublisher<[Output], Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in
                    buf.append(v)
                    if buf.count >= count { let out = buf; buf = []; _ = sub.receive(out) }
                    return .unlimited
                },
                receiveCompletion: { c in
                    if case .finished = c, !buf.isEmpty { _ = sub.receive(buf) }
                    sub.receive(completion: c)
                }))
        }
    }
    public func drop(while predicate: @escaping (Output) -> Bool) -> AnyPublisher<Output, Failure> {
        var dropping = true
        return AnyPublisher<Output, Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in
                    if dropping { if predicate(v) { return .unlimited }; dropping = false }
                    return sub.receive(v)
                },
                receiveCompletion: { sub.receive(completion: $0) }))
        }
    }
    public func prefix(while predicate: @escaping (Output) -> Bool) -> AnyPublisher<Output, Failure> {
        var done = false
        return AnyPublisher<Output, Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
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
    }
    public func replaceNil<T>(with output: T) -> AnyPublisher<T, Failure> where Output == T? {
        return AnyPublisher<T, Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in sub.receive(v ?? output) },
                receiveCompletion: { sub.receive(completion: $0) }))
        }
    }
    public func min(by areInIncreasingOrder: @escaping (Output, Output) -> Bool) -> AnyPublisher<Output, Failure> {
        var best: Output? = nil
        return AnyPublisher<Output, Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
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
    }
    public func min() -> AnyPublisher<Output, Failure> where Output: Comparable {
        return min(by: { $0 < $1 })
    }
    public func max(by areInIncreasingOrder: @escaping (Output, Output) -> Bool) -> AnyPublisher<Output, Failure> {
        return min(by: { areInIncreasingOrder($1, $0) })
    }
    public func max() -> AnyPublisher<Output, Failure> where Output: Comparable {
        return max(by: { $0 < $1 })
    }
    public func tryMap<T>(_ transform: @escaping (Output) throws -> T) -> AnyPublisher<T, Error> {
        return AnyPublisher<T, Error> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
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
    }
    public func tryFilter(_ isIncluded: @escaping (Output) throws -> Bool) -> AnyPublisher<Output, Error> {
        return AnyPublisher<Output, Error> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in
                    do { let ok = try isIncluded(v); return ok ? sub.receive(v) : .unlimited }
                    catch { sub.receive(completion: .failure(error)); return .none }
                },
                receiveCompletion: { c in
                    switch c {
                    case .finished: sub.receive(completion: .finished)
                    case .failure(let e): sub.receive(completion: .failure(e))
                    }
                }))
        }
    }
    public func tryCompactMap<T>(_ transform: @escaping (Output) throws -> T?) -> AnyPublisher<T, Error> {
        return AnyPublisher<T, Error> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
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
    }
    public func tryDrop(while predicate: @escaping (Output) throws -> Bool) -> AnyPublisher<Output, Error> {
        var dropping = true
        return AnyPublisher<Output, Error> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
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
    }
    public func tryPrefix(while predicate: @escaping (Output) throws -> Bool) -> AnyPublisher<Output, Error> {
        var done = false
        return AnyPublisher<Output, Error> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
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
    }
    public func tryFirst(where predicate: @escaping (Output) throws -> Bool) -> AnyPublisher<Output, Error> {
        var done = false
        return AnyPublisher<Output, Error> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in
                    do {
                        let hit = try predicate(v)
                        if !done && hit { done = true; return sub.receive(v) }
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
    }
    public func tryLast(where predicate: @escaping (Output) throws -> Bool) -> AnyPublisher<Output, Error> {
        var lastVal: Output? = nil
        var has = false
        return AnyPublisher<Output, Error> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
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
    }
    public func tryRemoveDuplicates(by predicate: @escaping (Output, Output) throws -> Bool) -> AnyPublisher<Output, Error> {
        var last: Output? = nil
        var hasLast = false
        return AnyPublisher<Output, Error> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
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
    }
    public func tryScan<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Output) throws -> T) -> AnyPublisher<T, Error> {
        var acc = initialResult
        return AnyPublisher<T, Error> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { v in
                    do { acc = try nextPartialResult(acc, v); return sub.receive(acc) }
                    catch { sub.receive(completion: .failure(error)); return .none }
                },
                receiveCompletion: { c in
                    switch c {
                    case .finished: sub.receive(completion: .finished)
                    case .failure(let e): sub.receive(completion: .failure(e))
                    }
                }))
        }
    }
    public func tryContains(where predicate: @escaping (Output) throws -> Bool) -> AnyPublisher<Bool, Error> {
        var found = false
        return AnyPublisher<Bool, Error> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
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
    }
    public func contains(_ output: Output) -> AnyPublisher<Bool, Failure> where Output: Equatable {
        return contains(where: { $0 == output })
    }
    /// Retry the upstream `retries` times on failure (synchronous publishers).
    public func retry(_ retries: Int) -> AnyPublisher<Output, Failure> {
        return AnyPublisher<Output, Failure> { sub in
            var attempt = 0
            var done = false
            while !done {
                var failed = false
                self.receive(subscriber: AnySubscriber<Output, Failure>(
                    receiveSubscription: { s in s.request(.unlimited) },
                    receiveValue: { v in sub.receive(v) },
                    receiveCompletion: { c in
                        switch c {
                        case .finished:
                            done = true
                            sub.receive(completion: .finished)
                        case .failure(let e):
                            if attempt < retries { attempt += 1; failed = true }
                            else { done = true; sub.receive(completion: .failure(e)) }
                        }
                    }))
                if !failed { done = true }
            }
        }
    }
    public func switchToLatest() -> AnyPublisher<Output.Output, Failure> where Output: Publisher, Output.Failure == Failure {
        return AnyPublisher<Output.Output, Failure> { sub in
            self.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { sub.receive(subscription: $0) },
                receiveValue: { inner in
                    inner.receive(subscriber: AnySubscriber<Output.Output, Failure>(
                        receiveSubscription: { _ in },
                        receiveValue: { v in sub.receive(v) },
                        receiveCompletion: { c in sub.receive(completion: c) }))
                    return .unlimited
                },
                receiveCompletion: { sub.receive(completion: $0) }))
        }
    }
    public func buffer(size: Int, prefetch: Publishers.PrefetchStrategy = .keepFull, whenFull: Publishers.BufferingStrategy<Failure> = .dropOldest) -> AnyPublisher<Output, Failure> {
        return AnyPublisher<Output, Failure> { sub in
            var buf: [Output] = []
            var failed = false
            self.receive(subscriber: AnySubscriber<Output, Failure>(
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
    }
}

public extension Publishers {
    enum PrefetchStrategy {
        case keepFull
        case byRequest
    }
    enum BufferingStrategy<Failure: Error> {
        case dropNewest
        case dropOldest
        case customError(() -> Failure)
    }
}
