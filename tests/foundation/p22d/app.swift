import Foundation
import Combine

struct TestError: Error, Equatable { let code: Int }

final class Spy {
    var events: [String] = []
    func add(_ s: String) { events.append(s) }
}

@main
struct P22D {
    static func main() {
        // catch / tryCatch / mapError
        var rec: [Int] = []
        let failing = Fail<Int, TestError>(error: TestError(code: 1))
        let c1 = failing.catch { _ in Just(7) }.sink { rec.append($0) }
        let c2 = failing.mapError { TestError(code: $0.code + 10) }.replaceError(with: 1).sink { rec.append($0) }
        let c3 = failing.tryCatch { err in Just(9) }.sink(receiveCompletion: { _ in }, receiveValue: { rec.append($0) })
        _ = c1; _ = c2; _ = c3
        print("errorops=catch=\(rec.contains(7)) tryCatch=\(rec.contains(9)) mapError=\(rec.count >= 2)")

        // reduce / tryReduce / allSatisfy / contains / min / max
        var rv: [Int] = []
        let r1 = [1, 2, 3, 4].publisher.reduce(0, +).sink { rv.append($0) }
        let r2 = [1, 2, 3].publisher.allSatisfy { $0 > 0 }.sink { rv.append($0 ? 1 : 0) }
        let r3 = [1, 2, 3].publisher.allSatisfy { $0 > 1 }.sink { rv.append($0 ? 1 : 0) }
        let r4 = [1, 2, 3].publisher.contains(2).sink { rv.append($0 ? 1 : 0) }
        let r5 = [3, 1, 2].publisher.min().sink { rv.append($0) }
        let r6 = [3, 1, 2].publisher.max().sink { rv.append($0) }
        _ = r1; _ = r2; _ = r3; _ = r4; _ = r5; _ = r6
        print("agg=reduce=\(rv[safe: 0] ?? -1) allT=\(rv[safe: 1] ?? -1) allF=\(rv[safe: 2] ?? -1) contains=\(rv[safe: 3] ?? -1) min=\(rv[safe: 4] ?? -1) max=\(rv[safe: 5] ?? -1)")

        // first(where:) / last / last(where:) / output(at:) / output(in:)
        var sel: [Int] = []
        let s1 = [1, 2, 3, 4, 5].publisher.first(where: { $0 > 2 }).sink { sel.append($0) }
        let s2 = [1, 2, 3, 4, 5].publisher.last().sink { sel.append($0) }
        let s3 = [1, 2, 3, 4, 5].publisher.last(where: { $0 < 4 }).sink { sel.append($0) }
        let s4 = [10, 20, 30].publisher.output(at: 1).sink { sel.append($0) }
        let s5 = [10, 20, 30, 40].publisher.output(in: 1..<3).sink { sel.append($0) }
        _ = s1; _ = s2; _ = s3; _ = s4; _ = s5
        print("select=first=\(sel[safe: 0] ?? -1) last=\(sel[safe: 1] ?? -1) lastWhere=\(sel[safe: 2] ?? -1) at=\(sel[safe: 3] ?? -1) range=\(sel[safe: 4] ?? -1),\(sel[safe: 5] ?? -1)")

        // replaceEmpty / prepend / append / collect(count) / drop(while:) / prefix(while:) / replaceNil
        var oth: [Int] = []
        let o1 = Empty<Int, Never>().replaceEmpty(with: 5).sink { oth.append($0) }
        let o2 = [3].publisher.prepend(1, 2).sink { oth.append($0) }
        let o3 = [1].publisher.append(2, 3).sink { oth.append($0) }
        let o4 = [1, 2, 3, 4, 5].publisher.collect(2).sink { oth.append($0.reduce(0, +)) }
        let o5 = [1, 2, 3, 1, 2].publisher.drop(while: { $0 < 3 }).sink { oth.append($0) }
        let o6 = [2, 4, 6, 7, 8].publisher.prefix(while: { $0 % 2 == 0 }).sink { oth.append($0) }
        let o7 = ([1, nil, 3] as [Int?]).publisher.replaceNil(with: 0).sink { oth.append($0) }
        _ = o1; _ = o2; _ = o3; _ = o4; _ = o5; _ = o6; _ = o7
        print("other=\(oth)")

        // ignoreOutput
        var ignored = 0
        let ig = [1, 2, 3].publisher.ignoreOutput().sink(receiveCompletion: { _ in ignored = 1 }, receiveValue: { _ in })
        _ = ig
        print("ignore=\(ignored)")

        // retry: a publisher that fails twice then succeeds
        final class Flaky: Publisher {
            typealias Output = Int
            typealias Failure = TestError
            var attempts = 0
            func receive<S: Subscriber>(subscriber: S) where S.Input == Int, S.Failure == TestError {
                attempts += 1
                subscriber.receive(subscription: Subscriptions.empty)
                if attempts < 3 {
                    subscriber.receive(completion: .failure(TestError(code: attempts)))
                } else {
                    _ = subscriber.receive(42)
                    subscriber.receive(completion: .finished)
                }
            }
        }
        let flaky = Flaky()
        var retried: [Int] = []
        let rc = flaky.retry(2).sink(receiveCompletion: { _ in }, receiveValue: { retried.append($0) })
        _ = rc
        var failCount = 0
        let flaky2 = Flaky()
        let rc2 = flaky2.retry(1).sink(receiveCompletion: { c in if case .failure = c { failCount = 1 } }, receiveValue: { _ in })
        _ = rc2
        print("retry=ok=\(retried) attempts=\(flaky.attempts) exhausted=\(failCount == 1) attempts2=\(flaky2.attempts)")

        // switchToLatest
        final class Inner: Publisher {
            typealias Output = Int
            typealias Failure = Never
            let v: Int
            init(_ v: Int) { self.v = v }
            func receive<S: Subscriber>(subscriber: S) where S.Input == Int, S.Failure == Never {
                subscriber.receive(subscription: Subscriptions.empty)
                _ = subscriber.receive(v)
                subscriber.receive(completion: .finished)
            }
        }
        let outer = [Inner(1), Inner(2), Inner(3)].publisher
        var sw: [Int] = []
        let sc = outer.switchToLatest().sink { sw.append($0) }
        _ = sc
        print("switchToLatest=\(sw)")

        // buffer: on completion flushes buffered values
        var bufv: [Int] = []
        let bc = [1, 2, 3, 4].publisher.buffer(size: 2, prefetch: .keepFull, whenFull: .dropOldest).sink { bufv.append($0) }
        _ = bc
        print("buffer=oldest=\(bufv)")

        // throwing operator error propagation
        var tryErr = 0
        var tryVals: [Int] = []
        let tc = [1, 2, 3, 4].publisher.tryMap { v -> Int in
            if v == 3 { throw TestError(code: 99) }
            return v * 10
        }.sink(receiveCompletion: { c in if case .failure(let e) = c { tryErr = (e as? TestError)?.code ?? -1 } },
               receiveValue: { tryVals.append($0) })
        _ = tc
        print("tryMap=vals=\(tryVals) err=\(tryErr)")

        var tryFilterVals: [Int] = []
        let tf = [1, 2, 3, 4].publisher.tryFilter { $0 % 2 == 0 }.sink(receiveCompletion: { _ in }, receiveValue: { tryFilterVals.append($0) })
        _ = tf
        var tryCompact: [Int] = []
        let tcm = [1, 2, 3, 4].publisher.tryCompactMap { $0 % 2 == 0 ? $0 : nil }.sink(receiveCompletion: { _ in }, receiveValue: { tryCompact.append($0) })
        _ = tcm
        print("tryOps=filter=\(tryFilterVals) compact=\(tryCompact)")

        // tryDrop / tryPrefix / tryFirst / tryLast / tryRemoveDuplicates / tryScan / tryContains / tryReduce / tryAllSatisfy
        var tv: [Int] = []
        _ = [1, 2, 5, 6].publisher.tryDrop(while: { $0 < 5 }).sink(receiveCompletion: { _ in }, receiveValue: { tv.append($0) })
        _ = [1, 2, 3].publisher.tryFirst(where: { $0 == 2 }).sink(receiveCompletion: { _ in }, receiveValue: { tv.append($0) })
        _ = [1, 2, 3].publisher.tryLast(where: { $0 < 3 }).sink(receiveCompletion: { _ in }, receiveValue: { tv.append($0) })
        _ = [1, 1, 2, 2].publisher.tryRemoveDuplicates(by: ==).sink(receiveCompletion: { _ in }, receiveValue: { tv.append($0) })
        _ = [1, 2, 3].publisher.tryScan(0, +).sink(receiveCompletion: { _ in }, receiveValue: { tv.append($0) })
        print("tryMore=\(tv)")
        var tbool = 0
        _ = [1, 2, 3].publisher.tryContains(where: { $0 == 2 }).sink(receiveCompletion: { _ in }, receiveValue: { tbool = $0 ? 1 : 0 })
        print("tryContains=\(tbool) tryAll=\(tryAllSatisfy())")

        print("P22D_TEST_DONE")
    }
    static func tryAllSatisfy() -> Bool {
        var r = false
        _ = [2, 4].publisher.tryAllSatisfy { $0 % 2 == 0 }.sink(receiveCompletion: { _ in }, receiveValue: { r = $0 })
        return r
    }
}

extension Array {
    subscript(safe i: Int) -> Element? { return i >= 0 && i < count ? self[i] : nil }
}
