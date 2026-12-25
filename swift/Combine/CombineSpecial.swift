// =====================================================================
// Combine — Apple-ABI specializations: Just, Publishers.Sequence,
// specialized operator overrides, Merge chains, Optional/Result publishers.
// =====================================================================

extension Just {
    public func allSatisfy(_ predicate: (Output) -> Bool) -> Just<Bool> {
        return Just<Bool>(predicate(output))
    }
    public func tryAllSatisfy(_ predicate: (Output) throws -> Bool) -> Result<Bool, Error>.Publisher {
        do { return Result<Bool, Error>.Publisher(try predicate(output)) }
        catch { return Result<Bool, Error>.Publisher(error) }
    }
    public func collect() -> Just<[Output]> { return Just<[Output]>([output]) }
    public func compactMap<T>(_ transform: (Output) -> T?) -> Optional<T>.Publisher {
        return Optional<T>.Publisher(transform(output))
    }
    public func min(by areInIncreasingOrder: (Output, Output) -> Bool) -> Just<Output> { return self }
    public func max(by areInIncreasingOrder: (Output, Output) -> Bool) -> Just<Output> { return self }
    public func prepend(_ elements: Output...) -> Publishers.Sequence<[Output], Failure> {
        return Publishers.Sequence(sequence: elements + [output])
    }
    public func prepend<S: Sequence>(_ elements: S) -> Publishers.Sequence<[Output], Failure> where Output == S.Element {
        return Publishers.Sequence(sequence: Array(elements) + [output])
    }
    public func append(_ elements: Output...) -> Publishers.Sequence<[Output], Failure> {
        return Publishers.Sequence(sequence: [output] + elements)
    }
    public func append<S: Sequence>(_ elements: S) -> Publishers.Sequence<[Output], Failure> where Output == S.Element {
        return Publishers.Sequence(sequence: [output] + Array(elements))
    }
    public func contains(where predicate: (Output) -> Bool) -> Just<Bool> { return Just<Bool>(predicate(output)) }
    public func tryContains(where predicate: (Output) throws -> Bool) -> Result<Bool, Error>.Publisher {
        do { return Result<Bool, Error>.Publisher(try predicate(output)) }
        catch { return Result<Bool, Error>.Publisher(error) }
    }
    public func count() -> Just<Int> { return Just<Int>(1) }
    public func dropFirst(_ count: Int = 1) -> Optional<Output>.Publisher {
        return Optional<Output>.Publisher(count <= 0 ? output : nil)
    }
    public func drop(while predicate: (Output) -> Bool) -> Optional<Output>.Publisher {
        return Optional<Output>.Publisher(predicate(output) ? nil : output)
    }
    public func first() -> Just<Output> { return self }
    public func first(where predicate: (Output) -> Bool) -> Optional<Output>.Publisher {
        return Optional<Output>.Publisher(predicate(output) ? output : nil)
    }
    public func last() -> Just<Output> { return self }
    public func last(where predicate: (Output) -> Bool) -> Optional<Output>.Publisher {
        return Optional<Output>.Publisher(predicate(output) ? output : nil)
    }
    public func filter(_ isIncluded: (Output) -> Bool) -> Optional<Output>.Publisher {
        return Optional<Output>.Publisher(isIncluded(output) ? output : nil)
    }
    public func ignoreOutput() -> Empty<Output, Failure> { return Empty(completeImmediately: true) }
    public func map<T>(_ transform: (Output) -> T) -> Just<T> { return Just<T>(transform(output)) }
    public func tryMap<T>(_ transform: (Output) throws -> T) -> Result<T, Error>.Publisher {
        do { return Result<T, Error>.Publisher(try transform(output)) }
        catch { return Result<T, Error>.Publisher(error) }
    }
    public func mapError<E: Error>(_ transform: (Failure) -> E) -> Result<Output, E>.Publisher where E: Error {
        return Result<Output, E>.Publisher(output)
    }
    public func output(at index: Int) -> Optional<Output>.Publisher {
        return Optional<Output>.Publisher(index == 0 ? output : nil)
    }
    public func output<R: RangeExpression>(in range: R) -> Optional<Output>.Publisher where R.Bound == Int {
        return Optional<Output>.Publisher(range.contains(0) ? output : nil)
    }
    public func prefix(_ maxLength: Int) -> Optional<Output>.Publisher {
        return Optional<Output>.Publisher(maxLength >= 1 ? output : nil)
    }
    public func prefix(while predicate: (Output) -> Bool) -> Optional<Output>.Publisher {
        return Optional<Output>.Publisher(predicate(output) ? output : nil)
    }
    public func reduce<T>(_ initialResult: T, _ nextPartialResult: (T, Output) -> T) -> Result<T, Failure>.Publisher {
        return Result<T, Failure>.Publisher(nextPartialResult(initialResult, output))
    }
    public func tryReduce<T>(_ initialResult: T, _ nextPartialResult: (T, Output) throws -> T) -> Result<T, Error>.Publisher {
        do { return Result<T, Error>.Publisher(try nextPartialResult(initialResult, output)) }
        catch { return Result<T, Error>.Publisher(error) }
    }
    public func removeDuplicates(by predicate: (Output, Output) -> Bool) -> Just<Output> { return self }
    public func tryRemoveDuplicates(by predicate: (Output, Output) throws -> Bool) -> Result<Output, Error>.Publisher {
        do { _ = try predicate(output, output); return Result<Output, Error>.Publisher(output) }
        catch { return Result<Output, Error>.Publisher(error) }
    }
    public func replaceError(with output: Output) -> Just<Output> { return self }
    public func replaceEmpty(with output: Output) -> Just<Output> { return self }
    public func retry(_ times: Int) -> Just<Output> { return self }
    public func scan<T>(_ initialResult: T, _ nextPartialResult: (T, Output) -> T) -> Result<T, Failure>.Publisher {
        return Result<T, Failure>.Publisher(nextPartialResult(initialResult, output))
    }
    public func tryScan<T>(_ initialResult: T, _ nextPartialResult: (T, Output) throws -> T) -> Result<T, Error>.Publisher {
        do { return Result<T, Error>.Publisher(try nextPartialResult(initialResult, output)) }
        catch { return Result<T, Error>.Publisher(error) }
    }
    public func setFailureType<E: Error>(to failureType: E.Type) -> Result<Output, E>.Publisher where E: Error {
        return Result<Output, E>.Publisher(output)
    }
    public func values2_placeholder() {}
}

extension Just where Output: Comparable {
    public func min() -> Just<Output> { return self }
    public func max() -> Just<Output> { return self }
}

extension Just where Output: Equatable {
    public func contains(_ output: Output) -> Just<Bool> { return Just<Bool>(self.output == output) }
    public func removeDuplicates() -> Just<Output> { return self }
}

// ---- Publishers.Sequence specializations ---------------------------------

extension Publishers.Sequence where Failure == Never {
    public func min(by areInIncreasingOrder: (Publishers.Sequence<Elements, Failure>.Output, Publishers.Sequence<Elements, Failure>.Output) -> Bool) -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        return Optional<Elements.Element>.Publisher(sequence.min(by: areInIncreasingOrder))
    }
    public func max(by areInIncreasingOrder: (Publishers.Sequence<Elements, Failure>.Output, Publishers.Sequence<Elements, Failure>.Output) -> Bool) -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        return Optional<Elements.Element>.Publisher(sequence.max(by: areInIncreasingOrder))
    }
    public func first(where predicate: (Publishers.Sequence<Elements, Failure>.Output) -> Bool) -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        return Optional<Elements.Element>.Publisher(sequence.first(where: predicate))
    }
}

extension Publishers.Sequence {
    public func allSatisfy(_ predicate: (Publishers.Sequence<Elements, Failure>.Output) -> Bool) -> Result<Bool, Failure>.Publisher {
        return Result<Bool, Failure>.Publisher(sequence.allSatisfy(predicate))
    }
    public func tryAllSatisfy(_ predicate: (Publishers.Sequence<Elements, Failure>.Output) throws -> Bool) -> Result<Bool, Error>.Publisher {
        do { return Result<Bool, Error>.Publisher(try sequence.allSatisfy(predicate)) }
        catch { return Result<Bool, Error>.Publisher(error) }
    }
    public func collect() -> Result<[Publishers.Sequence<Elements, Failure>.Output], Failure>.Publisher {
        return Result<[Elements.Element], Failure>.Publisher(Array(sequence))
    }
    public func compactMap<T>(_ transform: (Publishers.Sequence<Elements, Failure>.Output) -> T?) -> Publishers.Sequence<[T], Failure> {
        return Publishers.Sequence<[T], Failure>(sequence: sequence.compactMap(transform))
    }
    public func contains(where predicate: (Publishers.Sequence<Elements, Failure>.Output) -> Bool) -> Result<Bool, Failure>.Publisher {
        return Result<Bool, Failure>.Publisher(sequence.contains(where: predicate))
    }
    public func tryContains(where predicate: (Publishers.Sequence<Elements, Failure>.Output) throws -> Bool) -> Result<Bool, Error>.Publisher {
        do { return Result<Bool, Error>.Publisher(try sequence.contains(where: predicate)) }
        catch { return Result<Bool, Error>.Publisher(error) }
    }
    public func drop(while predicate: (Elements.Element) -> Bool) -> Publishers.Sequence<DropWhileSequence<Elements>, Failure> {
        return Publishers.Sequence<DropWhileSequence<Elements>, Failure>(sequence: sequence.drop(while: predicate))
    }
    public func dropFirst(_ count: Int = 1) -> Publishers.Sequence<DropFirstSequence<Elements>, Failure> {
        return Publishers.Sequence<DropFirstSequence<Elements>, Failure>(sequence: sequence.dropFirst(count))
    }
    public func filter(_ isIncluded: (Publishers.Sequence<Elements, Failure>.Output) -> Bool) -> Publishers.Sequence<[Publishers.Sequence<Elements, Failure>.Output], Failure> {
        return Publishers.Sequence<[Elements.Element], Failure>(sequence: sequence.filter(isIncluded))
    }
    public func ignoreOutput() -> Empty<Publishers.Sequence<Elements, Failure>.Output, Failure> {
        return Empty(completeImmediately: true)
    }
    public func map<T>(_ transform: (Elements.Element) -> T) -> Publishers.Sequence<[T], Failure> {
        return Publishers.Sequence<[T], Failure>(sequence: sequence.map(transform))
    }
    public func prefix(_ maxLength: Int) -> Publishers.Sequence<PrefixSequence<Elements>, Failure> {
        return Publishers.Sequence<PrefixSequence<Elements>, Failure>(sequence: sequence.prefix(maxLength))
    }
    public func prefix(while predicate: (Elements.Element) -> Bool) -> Publishers.Sequence<[Elements.Element], Failure> {
        return Publishers.Sequence<[Elements.Element], Failure>(sequence: sequence.prefix(while: predicate))
    }
    public func reduce<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Publishers.Sequence<Elements, Failure>.Output) -> T) -> Result<T, Failure>.Publisher {
        return Result<T, Failure>.Publisher(sequence.reduce(initialResult, nextPartialResult))
    }
    public func tryReduce<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Publishers.Sequence<Elements, Failure>.Output) throws -> T) -> Result<T, Error>.Publisher {
        do { return Result<T, Error>.Publisher(try sequence.reduce(initialResult, nextPartialResult)) }
        catch { return Result<T, Error>.Publisher(error) }
    }
    public func replaceNil<T>(with output: T) -> Publishers.Sequence<[Publishers.Sequence<Elements, Failure>.Output], Failure> where Elements.Element == T? {
        return Publishers.Sequence<[Elements.Element], Failure>(sequence: sequence.map { $0 ?? output })
    }
    public func scan<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Publishers.Sequence<Elements, Failure>.Output) -> T) -> Publishers.Sequence<[T], Failure> {
        var acc = initialResult
        return Publishers.Sequence<[T], Failure>(sequence: sequence.map { v in acc = nextPartialResult(acc, v); return acc })
    }
    public func setFailureType<E: Error>(to error: E.Type) -> Publishers.Sequence<Elements, E> where E: Error {
        return Publishers.Sequence<Elements, E>(sequence: sequence)
    }
}

extension Publishers.Sequence where Elements.Element: Equatable {
    public func removeDuplicates() -> Publishers.Sequence<[Publishers.Sequence<Elements, Failure>.Output], Failure> {
        var out: [Elements.Element] = []
        for e in sequence { if out.last != e { out.append(e) } }
        return Publishers.Sequence<[Elements.Element], Failure>(sequence: out)
    }
    public func contains(_ output: Elements.Element) -> Result<Bool, Failure>.Publisher {
        return Result<Bool, Failure>.Publisher(sequence.contains(output))
    }
}

extension Publishers.Sequence where Failure == Never, Elements.Element: Comparable {
    public func min() -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        return Optional<Elements.Element>.Publisher(sequence.min())
    }
    public func max() -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        return Optional<Elements.Element>.Publisher(sequence.max())
    }
}

extension Publishers.Sequence where Elements: Collection, Failure == Never {
    public func first() -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        return Optional<Elements.Element>.Publisher(sequence.first)
    }
}

extension Publishers.Sequence where Elements: Collection {
    public func count() -> Result<Int, Failure>.Publisher {
        return Result<Int, Failure>.Publisher(sequence.count)
    }
    public func output(in range: Range<Elements.Index>) -> Publishers.Sequence<[Publishers.Sequence<Elements, Failure>.Output], Failure> {
        return Publishers.Sequence<[Elements.Element], Failure>(sequence: Array(sequence[range]))
    }
}

extension Publishers.Sequence where Elements: RandomAccessCollection, Failure == Never {
    public func output(at index: Elements.Index) -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        return Optional<Elements.Element>.Publisher(index < sequence.endIndex ? sequence[index] : nil)
    }
}

extension Publishers.Sequence where Elements: BidirectionalCollection, Failure == Never {
    public func last() -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        return Optional<Elements.Element>.Publisher(sequence.last)
    }
    public func last(where predicate: (Publishers.Sequence<Elements, Failure>.Output) -> Bool) -> Optional<Publishers.Sequence<Elements, Failure>.Output>.Publisher {
        return Optional<Elements.Element>.Publisher(sequence.last(where: predicate))
    }
}

extension Publishers.Sequence where Elements: RandomAccessCollection, Failure == Never {
    public func count() -> Just<Int> { return Just(sequence.count) }
}

extension Publishers.Sequence where Elements: RandomAccessCollection {
    public func output(in range: Range<Elements.Index>) -> Publishers.Sequence<[Publishers.Sequence<Elements, Failure>.Output], Failure> {
        return Publishers.Sequence<[Elements.Element], Failure>(sequence: Array(sequence[range]))
    }
}

extension Publishers.Sequence where Elements: RangeReplaceableCollection {
    public func prepend(_ elements: Publishers.Sequence<Elements, Failure>.Output...) -> Publishers.Sequence<Elements, Failure> {
        var out = Elements(); out.append(contentsOf: elements); out.append(contentsOf: sequence)
        return Publishers.Sequence<Elements, Failure>(sequence: out)
    }
    public func prepend<S: Sequence>(_ elements: S) -> Publishers.Sequence<Elements, Failure> where Elements.Element == S.Element {
        var out = Elements(); out.append(contentsOf: elements); out.append(contentsOf: sequence)
        return Publishers.Sequence<Elements, Failure>(sequence: out)
    }
    public func prepend(_ publisher: Publishers.Sequence<Elements, Failure>) -> Publishers.Sequence<Elements, Failure> {
        var out = Elements(); out.append(contentsOf: publisher.sequence); out.append(contentsOf: sequence)
        return Publishers.Sequence<Elements, Failure>(sequence: out)
    }
    public func append(_ elements: Publishers.Sequence<Elements, Failure>.Output...) -> Publishers.Sequence<Elements, Failure> {
        var out = Elements(); out.append(contentsOf: sequence); out.append(contentsOf: elements)
        return Publishers.Sequence<Elements, Failure>(sequence: out)
    }
    public func append<S: Sequence>(_ elements: S) -> Publishers.Sequence<Elements, Failure> where Elements.Element == S.Element {
        var out = Elements(); out.append(contentsOf: sequence); out.append(contentsOf: elements)
        return Publishers.Sequence<Elements, Failure>(sequence: out)
    }
    public func append(_ publisher: Publishers.Sequence<Elements, Failure>) -> Publishers.Sequence<Elements, Failure> {
        var out = Elements(); out.append(contentsOf: sequence); out.append(contentsOf: publisher.sequence)
        return Publishers.Sequence<Elements, Failure>(sequence: out)
    }
}

// ---- specialized operator overrides --------------------------------------

extension Publishers.Map {
    public func map<T>(_ transform: @escaping (Output) -> T) -> Publishers.Map<Upstream, T> {
        return Publishers.Map<Upstream, T>(upstream: upstream, transform: { transform(self.transform($0)) })
    }
    public func tryMap<T>(_ transform: @escaping (Output) throws -> T) -> Publishers.TryMap<Upstream, T> {
        return Publishers.TryMap<Upstream, T>(upstream: upstream, transform: { try transform(self.transform($0)) })
    }
}

extension Publishers.TryMap {
    public func map<T>(_ transform: @escaping (Output) -> T) -> Publishers.TryMap<Upstream, T> {
        return Publishers.TryMap<Upstream, T>(upstream: upstream, transform: { transform(try self.transform($0)) })
    }
    public func tryMap<T>(_ transform: @escaping (Output) throws -> T) -> Publishers.TryMap<Upstream, T> {
        return Publishers.TryMap<Upstream, T>(upstream: upstream, transform: { try transform(try self.transform($0)) })
    }
}

extension Publishers.CompactMap {
    public func compactMap<T>(_ transform: @escaping (Output) -> T?) -> Publishers.CompactMap<Upstream, T> {
        return Publishers.CompactMap<Upstream, T>(upstream: upstream, transform: { self.transform($0).flatMap(transform) })
    }
    public func map<T>(_ transform: @escaping (Output) -> T) -> Publishers.CompactMap<Upstream, T> {
        return Publishers.CompactMap<Upstream, T>(upstream: upstream, transform: { self.transform($0).map(transform) })
    }
}

extension Publishers.TryCompactMap {
    public func compactMap<T>(_ transform: @escaping (Output) throws -> T?) -> Publishers.TryCompactMap<Upstream, T> {
        return Publishers.TryCompactMap<Upstream, T>(upstream: upstream, transform: { try self.transform($0).flatMap(transform) })
    }
}

extension Publishers.Filter {
    public func filter(_ isIncluded: @escaping (Publishers.Filter<Upstream>.Output) -> Bool) -> Publishers.Filter<Upstream> {
        return Publishers.Filter<Upstream>(upstream: upstream, isIncluded: { self.isIncluded($0) && isIncluded($0) })
    }
    public func tryFilter(_ isIncluded: @escaping (Publishers.Filter<Upstream>.Output) throws -> Bool) -> Publishers.TryFilter<Upstream> {
        return Publishers.TryFilter<Upstream>(upstream: upstream, isIncluded: { try self.isIncluded($0) && isIncluded($0) })
    }
}

extension Publishers.TryFilter {
    public func filter(_ isIncluded: @escaping (Publishers.TryFilter<Upstream>.Output) -> Bool) -> Publishers.TryFilter<Upstream> {
        return Publishers.TryFilter<Upstream>(upstream: upstream, isIncluded: { try self.isIncluded($0) && isIncluded($0) })
    }
    public func tryFilter(_ isIncluded: @escaping (Publishers.TryFilter<Upstream>.Output) throws -> Bool) -> Publishers.TryFilter<Upstream> {
        return Publishers.TryFilter<Upstream>(upstream: upstream, isIncluded: { try self.isIncluded($0) && isIncluded($0) })
    }
}





extension Publishers.Merge {
    public func merge<P>(with other: P) -> Publishers.Merge3<A, B, P> where B.Failure == P.Failure, B.Output == P.Output {
        return Publishers.Merge3(a, b, other)
    }
    public func merge<Z, Y>(with z: Z, _ y: Y) -> Publishers.Merge4<A, B, Z, Y> where Z: Publisher, Y: Publisher, B.Failure == Z.Failure, B.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output {
        return Publishers.Merge4(a, b, z, y)
    }
    public func merge<Z, Y, X>(with z: Z, _ y: Y, _ x: X) -> Publishers.Merge5<A, B, Z, Y, X> where Z: Publisher, Y: Publisher, X: Publisher, B.Failure == Z.Failure, B.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output, Y.Failure == X.Failure, Y.Output == X.Output {
        return Publishers.Merge5(a, b, z, y, x)
    }
    public func merge<Z, Y, X, W>(with z: Z, _ y: Y, _ x: X, _ w: W) -> Publishers.Merge6<A, B, Z, Y, X, W> where Z: Publisher, Y: Publisher, X: Publisher, W: Publisher, B.Failure == Z.Failure, B.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output, Y.Failure == X.Failure, Y.Output == X.Output, X.Failure == W.Failure, X.Output == W.Output {
        return Publishers.Merge6(a, b, z, y, x, w)
    }
    public func merge<Z, Y, X, W, V>(with z: Z, _ y: Y, _ x: X, _ w: W, _ v: V) -> Publishers.Merge7<A, B, Z, Y, X, W, V> where Z: Publisher, Y: Publisher, X: Publisher, W: Publisher, V: Publisher, B.Failure == Z.Failure, B.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output, Y.Failure == X.Failure, Y.Output == X.Output, X.Failure == W.Failure, X.Output == W.Output, W.Failure == V.Failure, W.Output == V.Output {
        return Publishers.Merge7(a, b, z, y, x, w, v)
    }
    public func merge<Z, Y, X, W, V, U>(with z: Z, _ y: Y, _ x: X, _ w: W, _ v: V, _ u: U) -> Publishers.Merge8<A, B, Z, Y, X, W, V, U> where Z: Publisher, Y: Publisher, X: Publisher, W: Publisher, V: Publisher, U: Publisher, B.Failure == Z.Failure, B.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output, Y.Failure == X.Failure, Y.Output == X.Output, X.Failure == W.Failure, X.Output == W.Output, W.Failure == V.Failure, W.Output == V.Output, V.Failure == U.Failure, V.Output == U.Output {
        return Publishers.Merge8(a, b, z, y, x, w, v, u)
    }
}
extension Publishers.Merge3 {
    public func merge<P>(with other: P) -> Publishers.Merge4<A, B, C, P> where C.Failure == P.Failure, C.Output == P.Output {
        return Publishers.Merge4(a, b, c, other)
    }
    public func merge<Z, Y>(with z: Z, _ y: Y) -> Publishers.Merge5<A, B, C, Z, Y> where Z: Publisher, Y: Publisher, C.Failure == Z.Failure, C.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output {
        return Publishers.Merge5(a, b, c, z, y)
    }
    public func merge<Z, Y, X>(with z: Z, _ y: Y, _ x: X) -> Publishers.Merge6<A, B, C, Z, Y, X> where Z: Publisher, Y: Publisher, X: Publisher, C.Failure == Z.Failure, C.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output, Y.Failure == X.Failure, Y.Output == X.Output {
        return Publishers.Merge6(a, b, c, z, y, x)
    }
    public func merge<Z, Y, X, W>(with z: Z, _ y: Y, _ x: X, _ w: W) -> Publishers.Merge7<A, B, C, Z, Y, X, W> where Z: Publisher, Y: Publisher, X: Publisher, W: Publisher, C.Failure == Z.Failure, C.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output, Y.Failure == X.Failure, Y.Output == X.Output, X.Failure == W.Failure, X.Output == W.Output {
        return Publishers.Merge7(a, b, c, z, y, x, w)
    }
    public func merge<Z, Y, X, W, V>(with z: Z, _ y: Y, _ x: X, _ w: W, _ v: V) -> Publishers.Merge8<A, B, C, Z, Y, X, W, V> where Z: Publisher, Y: Publisher, X: Publisher, W: Publisher, V: Publisher, C.Failure == Z.Failure, C.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output, Y.Failure == X.Failure, Y.Output == X.Output, X.Failure == W.Failure, X.Output == W.Output, W.Failure == V.Failure, W.Output == V.Output {
        return Publishers.Merge8(a, b, c, z, y, x, w, v)
    }
}
extension Publishers.Merge4 {
    public func merge<P>(with other: P) -> Publishers.Merge5<A, B, C, D, P> where D.Failure == P.Failure, D.Output == P.Output {
        return Publishers.Merge5(a, b, c, d, other)
    }
    public func merge<Z, Y>(with z: Z, _ y: Y) -> Publishers.Merge6<A, B, C, D, Z, Y> where Z: Publisher, Y: Publisher, D.Failure == Z.Failure, D.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output {
        return Publishers.Merge6(a, b, c, d, z, y)
    }
    public func merge<Z, Y, X>(with z: Z, _ y: Y, _ x: X) -> Publishers.Merge7<A, B, C, D, Z, Y, X> where Z: Publisher, Y: Publisher, X: Publisher, D.Failure == Z.Failure, D.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output, Y.Failure == X.Failure, Y.Output == X.Output {
        return Publishers.Merge7(a, b, c, d, z, y, x)
    }
    public func merge<Z, Y, X, W>(with z: Z, _ y: Y, _ x: X, _ w: W) -> Publishers.Merge8<A, B, C, D, Z, Y, X, W> where Z: Publisher, Y: Publisher, X: Publisher, W: Publisher, D.Failure == Z.Failure, D.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output, Y.Failure == X.Failure, Y.Output == X.Output, X.Failure == W.Failure, X.Output == W.Output {
        return Publishers.Merge8(a, b, c, d, z, y, x, w)
    }
}
extension Publishers.Merge5 {
    public func merge<P>(with other: P) -> Publishers.Merge6<A, B, C, D, E, P> where E.Failure == P.Failure, E.Output == P.Output {
        return Publishers.Merge6(a, b, c, d, e, other)
    }
    public func merge<Z, Y>(with z: Z, _ y: Y) -> Publishers.Merge7<A, B, C, D, E, Z, Y> where Z: Publisher, Y: Publisher, E.Failure == Z.Failure, E.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output {
        return Publishers.Merge7(a, b, c, d, e, z, y)
    }
    public func merge<Z, Y, X>(with z: Z, _ y: Y, _ x: X) -> Publishers.Merge8<A, B, C, D, E, Z, Y, X> where Z: Publisher, Y: Publisher, X: Publisher, E.Failure == Z.Failure, E.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output, Y.Failure == X.Failure, Y.Output == X.Output {
        return Publishers.Merge8(a, b, c, d, e, z, y, x)
    }
}
extension Publishers.Merge6 {
    public func merge<P>(with other: P) -> Publishers.Merge7<A, B, C, D, E, F, P> where F.Failure == P.Failure, F.Output == P.Output {
        return Publishers.Merge7(a, b, c, d, e, f, other)
    }
    public func merge<Z, Y>(with z: Z, _ y: Y) -> Publishers.Merge8<A, B, C, D, E, F, Z, Y> where Z: Publisher, Y: Publisher, F.Failure == Z.Failure, F.Output == Z.Output, Z.Failure == Y.Failure, Z.Output == Y.Output {
        return Publishers.Merge8(a, b, c, d, e, f, z, y)
    }
}
extension Publishers.Merge7 {
    public func merge<P>(with other: P) -> Publishers.Merge8<A, B, C, D, E, F, G, P> where G.Failure == P.Failure, G.Output == P.Output {
        return Publishers.Merge8(a, b, c, d, e, f, g, other)
    }
}
extension Publishers.Merge8 {
    public func merge(with other: Self) -> Publishers.MergeMany<Self> {
        return Publishers.MergeMany([self, other])
    }
}



// ---- Optional.Publisher / Result.Publisher --------------------------------

extension Optional {
    public var publisher: Optional<Wrapped>.Publisher { return Optional<Wrapped>.Publisher(self) }
    public struct Publisher: Combine.Publisher {
        public typealias Output = Wrapped
        public typealias Failure = Never
        public let output: Wrapped?
        public init(_ output: Wrapped?) { self.output = output }
        public func receive<S: Subscriber>(subscriber: S) where Wrapped == S.Input, S.Failure == Never {
            subscriber.receive(subscription: Subscriptions.empty)
            if let v = output { _ = subscriber.receive(v) }
            subscriber.receive(completion: .finished)
        }
        public func map<T>(_ transform: (Output) -> T) -> Optional<T>.Publisher {
            return Optional<T>.Publisher(output.map(transform))
        }
        public func compactMap<T>(_ transform: (Output) -> T?) -> Optional<T>.Publisher {
            return Optional<T>.Publisher(output.flatMap(transform))
        }
        public func filter(_ isIncluded: (Output) -> Bool) -> Optional<Wrapped>.Publisher {
            return Optional<Wrapped>.Publisher(output.flatMap { isIncluded($0) ? $0 : nil })
        }
        public func allSatisfy(_ predicate: (Output) -> Bool) -> Optional<Bool>.Publisher {
            return Optional<Bool>.Publisher(output.map(predicate))
        }
        public func collect() -> Optional<[Output]>.Publisher {
            return Optional<[Output]>.Publisher(output.map { [$0] })
        }
        public func count() -> Optional<Int>.Publisher {
            return Optional<Int>.Publisher(output.map { _ in 1 })
        }
        public func first() -> Optional<Wrapped>.Publisher { return self }
        public func last() -> Optional<Wrapped>.Publisher { return self }
        public func ignoreOutput() -> Empty<Output, Never> { return Empty(completeImmediately: true) }
        public func replaceEmpty(with output: Output) -> Just<Wrapped> {
            return Just(self.output ?? output)
        }
        public func replaceError(with output: Output) -> Optional<Output>.Publisher {
            return Optional<Output>.Publisher(self.output ?? output)
        }
        public func dropFirst(_ count: Int = 1) -> Optional<Wrapped>.Publisher {
            return Optional<Wrapped>.Publisher(count <= 0 ? output : nil)
        }
        public func prefix(_ maxLength: Int) -> Optional<Wrapped>.Publisher {
            return Optional<Wrapped>.Publisher(maxLength >= 1 ? output : nil)
        }
        public func output(at index: Int) -> Optional<Wrapped>.Publisher {
            return Optional<Wrapped>.Publisher(index == 0 ? output : nil)
        }
        public func reduce<T>(_ initialResult: T, _ nextPartialResult: (T, Output) -> T) -> Optional<T>.Publisher {
            return Optional<T>.Publisher(output.map { nextPartialResult(initialResult, $0) })
        }
        public func scan<T>(_ initialResult: T, _ nextPartialResult: (T, Output) -> T) -> Optional<T>.Publisher {
            return Optional<T>.Publisher(output.map { nextPartialResult(initialResult, $0) })
        }
        public func retry(_ times: Int) -> Optional<Wrapped>.Publisher { return self }
        public func min(by areInIncreasingOrder: (Output, Output) -> Bool) -> Optional<Wrapped>.Publisher { return self }
        public func max(by areInIncreasingOrder: (Output, Output) -> Bool) -> Optional<Wrapped>.Publisher { return self }
        public func drop(while predicate: (Output) -> Bool) -> Optional<Wrapped>.Publisher {
            return Optional<Wrapped>.Publisher(output.flatMap { predicate($0) ? nil : $0 })
        }
        public func first(where predicate: (Output) -> Bool) -> Optional<Wrapped>.Publisher {
            return Optional<Wrapped>.Publisher(output.flatMap { predicate($0) ? $0 : nil })
        }
        public func last(where predicate: (Output) -> Bool) -> Optional<Wrapped>.Publisher {
            return Optional<Wrapped>.Publisher(output.flatMap { predicate($0) ? $0 : nil })
        }
        public func prefix(while predicate: (Output) -> Bool) -> Optional<Wrapped>.Publisher {
            return Optional<Wrapped>.Publisher(output.flatMap { predicate($0) ? $0 : nil })
        }
        public func contains(where predicate: (Output) -> Bool) -> Optional<Bool>.Publisher {
            return Optional<Bool>.Publisher(output.map(predicate))
        }
        public func removeDuplicates(by predicate: (Output, Output) -> Bool) -> Optional<Wrapped>.Publisher { return self }
        public func output<R: RangeExpression>(in range: R) -> Optional<Wrapped>.Publisher where R.Bound == Int {
            return Optional<Wrapped>.Publisher(range.contains(0) ? output : nil)
        }
    }
}

extension Optional.Publisher: Equatable where Wrapped: Equatable {
    public static func == (lhs: Optional<Wrapped>.Publisher, rhs: Optional<Wrapped>.Publisher) -> Bool {
        return lhs.output == rhs.output
    }
}

extension Optional.Publisher where Wrapped: Equatable {
    public func contains(_ output: Optional<Wrapped>.Publisher.Output) -> Optional<Bool>.Publisher {
        return Optional<Bool>.Publisher(self.output.map { $0 == output })
    }
    public func removeDuplicates() -> Optional<Wrapped>.Publisher { return self }
}

extension Optional.Publisher where Wrapped: Comparable {
    public func min() -> Optional<Wrapped>.Publisher { return self }
    public func max() -> Optional<Wrapped>.Publisher { return self }
}

extension Result {
    public var publisher: Result<Success, Failure>.Publisher { return Result<Success, Failure>.Publisher(self) }
    public struct Publisher: Combine.Publisher {
        public typealias Output = Success
        public let result: Result<Success, Failure>
        public init(_ result: Result<Success, Failure>) { self.result = result }
        public init(_ output: Success) { self.result = .success(output) }
        public init(_ failure: Failure) { self.result = .failure(failure) }
        public func receive<S: Subscriber>(subscriber: S) where Success == S.Input, Failure == S.Failure {
            subscriber.receive(subscription: Subscriptions.empty)
            switch result {
            case .success(let v): _ = subscriber.receive(v); subscriber.receive(completion: .finished)
            case .failure(let e): subscriber.receive(completion: .failure(e))
            }
        }
        private var _inner: Result<Success, Failure> { return result }
        public func map<T>(_ transform: (Success) -> T) -> Result<T, Failure>.Publisher {
            return Result<T, Failure>.Publisher(result.map(transform))
        }
        public func mapError<E: Error>(_ transform: (Failure) -> E) -> Result<Success, E>.Publisher where E: Error {
            return Result<Success, E>.Publisher(result.mapError(transform))
        }
        public func allSatisfy(_ predicate: (Success) -> Bool) -> Result<Bool, Failure>.Publisher {
            return Result<Bool, Failure>.Publisher(result.map(predicate))
        }
        public func collect() -> Result<[Success], Failure>.Publisher {
            return Result<[Success], Failure>.Publisher(result.map { [$0] })
        }
        public func contains(where predicate: (Success) -> Bool) -> Result<Bool, Failure>.Publisher {
            return Result<Bool, Failure>.Publisher(result.map(predicate))
        }
        public func count() -> Result<Int, Failure>.Publisher {
            return Result<Int, Failure>.Publisher(result.map { _ in 1 })
        }
        public func first() -> Result<Success, Failure>.Publisher { return self }
        public func last() -> Result<Success, Failure>.Publisher { return self }
        public func ignoreOutput() -> Empty<Success, Failure> { return Empty(completeImmediately: true) }
        public func reduce<T>(_ initialResult: T, _ nextPartialResult: (T, Success) -> T) -> Result<T, Failure>.Publisher {
            return Result<T, Failure>.Publisher(result.map { nextPartialResult(initialResult, $0) })
        }
        public func scan<T>(_ initialResult: T, _ nextPartialResult: (T, Success) -> T) -> Result<T, Failure>.Publisher {
            return Result<T, Failure>.Publisher(result.map { nextPartialResult(initialResult, $0) })
        }
        public func replaceError(with output: Success) -> Result<Success, Never>.Publisher {
            switch result {
            case .success(let v): return Result<Success, Never>.Publisher(v)
            case .failure: return Result<Success, Never>.Publisher(output)
            }
        }
        public func replaceEmpty(with output: Success) -> Result<Success, Failure>.Publisher { return self }
        public func retry(_ times: Int) -> Result<Success, Failure>.Publisher { return self }
        public func removeDuplicates(by predicate: (Success, Success) -> Bool) -> Result<Success, Failure>.Publisher { return self }
        public func min(by areInIncreasingOrder: (Success, Success) -> Bool) -> Result<Success, Failure>.Publisher { return self }
        public func max(by areInIncreasingOrder: (Success, Success) -> Bool) -> Result<Success, Failure>.Publisher { return self }
    }
}

extension Result.Publisher: Equatable where Success: Equatable, Failure: Equatable {
    public static func == (lhs: Result<Success, Failure>.Publisher, rhs: Result<Success, Failure>.Publisher) -> Bool {
        switch (lhs.result, rhs.result) {
        case (.success(let a), .success(let b)): return a == b
        case (.failure(let a), .failure(let b)): return a == b
        default: return false
        }
    }
}

extension Result.Publisher where Success: Equatable {
    public func contains(_ output: Result<Success, Failure>.Publisher.Output) -> Result<Bool, Failure>.Publisher {
        switch result {
        case .success(let v): return Result<Bool, Failure>.Publisher(v == output)
        case .failure(let e): return Result<Bool, Failure>.Publisher(e)
        }
    }
    public func removeDuplicates() -> Result<Success, Failure>.Publisher { return self }
}

extension Result.Publisher where Success: Comparable {
    public func min() -> Result<Success, Failure>.Publisher { return self }
    public func max() -> Result<Success, Failure>.Publisher { return self }
}

extension Result.Publisher where Failure == Never {
    public func setFailureType<E: Error>(to failureType: E.Type) -> Result<Success, E>.Publisher where E: Error {
        switch result {
        case .success(let v): return Result<Success, E>.Publisher(v)
        }
    }
    public func public_shim() {}
}

extension Publisher where Self.Output == Swift.Never {
    // nothing
}
