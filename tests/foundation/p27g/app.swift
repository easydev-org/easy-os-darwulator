import Foundation
import Dispatch
import Combine

@_silgen_name("usleep")
func p27g_usleep(_ usec: UInt32) -> Int32

final class P27GError: Error { let code: Int; init(_ c: Int) { code = c } }
final class P27GModel: ObservableObject {
    @Published var value: Int = 0
}
final class P27GTarget: ObservableObject {
    @Published var got: Int = 0
}
struct P27GBox { var n: Int }

final class P27GCollector {
    var values: [String] = []
    var completion: String = ""
    func add(_ s: String) { values.append(s) }
}

@main
struct P27G {
    static func main() {
        // 1. Concrete operator publisher types + Just specializations
        let just = Just(21)
        let jm: Just<Int> = just.map { $0 * 2 }
        var jv = 0
        _ = jm.sink { jv = $0 }
        let jc: Just<[Int]> = just.collect()
        var jcv: [Int] = []
        _ = jc.sink { jcv = $0 }
        let jpre = just.prepend(1).append(99)
        var jpv: [Int] = []
        _ = jpre.sink { jpv.append($0) }
        let jf = just.filter { $0 > 100 }
        var jfv: [Int] = []
        _ = jf.sink { jfv.append($0) }
        print("just=mapped=\(jv) collect=\(jcv) chain=\(jpv) filtered=\(jfv)")

        // 2. Publishers.Sequence (Sequence.publisher) specializations
        let seq = [1, 2, 2, 3, 4].publisher
        var sm: [Int] = []
        _ = seq.map { $0 * 3 }.sink { sm.append($0) }
        var sf: [Int] = []
        _ = seq.filter { $0 % 2 == 0 }.sink { sf.append($0) }
        var sd: [Int] = []
        _ = seq.removeDuplicates().sink { sd.append($0) }
        var sfirst = -1
        _ = seq.first().sink { sfirst = $0 }
        var slast = -1
        _ = seq.last().sink { slast = $0 }
        var sat = -1
        _ = seq.output(at: 2).sink { sat = $0 }
        var sin: [Int] = []
        _ = seq.output(in: 1..<3).sink { sin.append($0) }
        var scnt = -1
        _ = seq.count().sink { scnt = $0 }
        var sapp = [Int]()
        _ = seq.prepend(0).append(9).sink { sapp.append($0) }
        print("sequence=map=\(sm) filter=\(sf) dedup=\(sd) first=\(sfirst) last=\(slast) at=\(sat) in=\(sin) count=\(scnt) prependappend=\(sapp)")

        // 3. Optional.publisher and Result.publisher
        let opt: Int? = 5
        var ov: [Int] = []
        _ = opt.publisher.map { $0 * 2 }.filter { $0 > 5 }.sink { ov.append($0) }
        let none: Int? = nil
        var nv: [Int] = []
        _ = none.publisher.replaceEmpty(with: 7).sink { nv.append($0) }
        var ok = -1
        var failCode = 0
        _ = Result<Int, P27GError>.success(3).publisher.map { $0 + 1 }.sink(receiveCompletion: { _ in }, receiveValue: { ok = $0 })
        _ = Result<Int, P27GError>.failure(P27GError(42)).publisher.map { $0 + 1 }.sink(receiveCompletion: { c in
            if case .failure(let e) = c { failCode = e.code }
        }, receiveValue: { _ in })
        print("optional=mapfilter=\(ov) none=\(nv) result=ok=\(ok) fail=\(failCode)")

        // 4. Merge / Zip / CombineLatest multi-arity
        let a = PassthroughSubject<Int, Never>()
        let b = PassthroughSubject<Int, Never>()
        let c = PassthroughSubject<Int, Never>()
        var m3: [Int] = []
        let c1 = a.merge(with: b, c).sink { m3.append($0) }
        a.send(1); b.send(2); c.send(3)
        _ = c1
        var z3: [String] = []
        let c2a = Just(1), c2b = Just("x"), c2c = Just(true)
        _ = c2a.zip(c2b, c2c).sink { z3.append("\($0.0)\($0.1)\($0.2)") }
        var cl3: [String] = []
        let la = PassthroughSubject<Int, Never>()
        let lb = PassthroughSubject<String, Never>()
        let lc = PassthroughSubject<Bool, Never>()
        let c3 = la.combineLatest(lb, lc).sink { cl3.append("\($0.0)\($0.1)\($0.2)") }
        la.send(1); lb.send("a"); lc.send(true); la.send(2)
        _ = c3
        let eight = Just(1).merge(with: Just(2), Just(3), Just(4), Just(5), Just(6), Just(7), Just(8))
        var ev: [Int] = []
        _ = eight.sink { ev.append($0) }
        print("multi=merge3=\(m3) zip3=\(z3) comb3=\(cl3) merge8=\(ev)")

        // 5. flatMap / switchToLatest / catch / mapError / retry
        let fm = [1, 2, 3].publisher.flatMap { Just($0 * 10) }
        var fmv: [Int] = []
        _ = fm.sink { fmv.append($0) }
        let nested = PassthroughSubject<PassthroughSubject<Int, Never>, Never>()
        var sv: [Int] = []
        let c4 = nested.switchToLatest().sink { sv.append($0) }
        let in1 = PassthroughSubject<Int, Never>()
        let in2 = PassthroughSubject<Int, Never>()
        nested.send(in1); in1.send(1); nested.send(in2); in2.send(2); in1.send(3)
        _ = c4
        var caught: [Int] = []
        _ = Fail<Int, P27GError>(error: P27GError(1)).catch { _ in Just(77) }.sink(receiveCompletion: { _ in }, receiveValue: { caught.append($0) })
        var mappedErr = 0
        _ = Fail<Int, P27GError>(error: P27GError(5)).mapError { P27GError($0.code + 100) }.sink(receiveCompletion: { cm in
            if case .failure(let e) = cm { mappedErr = e.code }
        }, receiveValue: { _ in })
        var retryCount = 0
        final class Flaky: Publisher {
            typealias Output = Int
            typealias Failure = P27GError
            var attempts = 0
            func receive<S: Subscriber>(subscriber: S) where S.Input == Int, S.Failure == P27GError {
                attempts += 1
                subscriber.receive(subscription: Subscriptions.empty)
                if attempts < 3 { subscriber.receive(completion: .failure(P27GError(attempts))) }
                else { _ = subscriber.receive(55); subscriber.receive(completion: .finished) }
            }
        }
        let flaky = Flaky()
        var retried: [Int] = []
        _ = flaky.retry(2).sink(receiveCompletion: { _ in }, receiveValue: { retried.append($0); retryCount = flaky.attempts })
        print("ops=flatMap=\(fmv) switch=\(sv) catch=\(caught) mapError=\(mappedErr) retry=\(retried) attempts=\(retryCount)")

        // 6. collect / buffer / handleEvents / print / assertNoFailure / replaceNil / output / drop / prefix / try ops
        let col = [1, 2, 3, 4, 5].publisher.collect(2)
        var cv: [String] = []
        _ = col.sink { cv.append("\($0)") }
        var bufv: [Int] = []
        _ = [1, 2, 3, 4].publisher.buffer(size: 2, prefetch: .keepFull, whenFull: .dropOldest).sink { bufv.append($0) }
        var events: [String] = []
        _ = [1, 2].publisher.handleEvents(receiveSubscription: { _ in events.append("sub") }, receiveOutput: { v in events.append("out:\(v)") }, receiveCompletion: { _ in events.append("done") }, receiveCancel: {}, receiveRequest: { _ in }).sink { _ in }
        var anfv: [Int] = []
        _ = [1, 2, 3].publisher.assertNoFailure().sink { anfv.append($0) }
        var rnv: [Int] = []
        _ = ([1, nil, 3] as [Int?]).publisher.replaceNil(with: 0).sink { rnv.append($0) }
        var tryv: [Int] = []
        _ = [1, 2, 3].publisher.tryMap { v -> Int in if v == 2 { throw P27GError(9) }; return v * 10 }.sink(receiveCompletion: { _ in }, receiveValue: { tryv.append($0) })
        var pv: [Int] = []
        _ = [1, 2, 3].publisher.print("dbg").sink { pv.append($0) }
        var outv: [Int] = []
        _ = [10, 20, 30].publisher.output(in: 1..<3).sink { outv.append($0) }
        print("misc=collect=\(cv) buffer=\(bufv) events=\(events) assert=\(anfv) replaceNil=\(rnv) tryMap=\(tryv) printCount=\(pv.count) out=\(outv)")

        // 7. Record / Future / Deferred / Empty / Fail
        var rec = Record<Int, Never>.Recording()
        rec.receive(1); rec.receive(2); rec.receive(completion: .finished)
        var recv: [Int] = []
        _ = Record<Int, Never>(recording: rec).sink { recv.append($0) }
        let rec2 = Record<Int, Never> { r in r.receive(7); r.receive(completion: .finished) }
        var recv2: [Int] = []
        _ = rec2.sink { recv2.append($0) }
        var fv = 0
        _ = Future<Int, Never> { p in p(.success(88)) }.sink { fv = $0 }
        var dv = 0
        _ = Deferred { Just(66) }.sink { dv = $0 }
        var ev2: [Int] = []
        _ = Empty<Int, Never>().replaceEmpty(with: 3).sink { ev2.append($0) }
        var fv2: [Int] = []
        _ = Fail<Int, P27GError>(error: P27GError(2)).replaceError(with: 9).sink { fv2.append($0) }
        print("concrete=record=\(recv) record2=\(recv2) future=\(fv) deferred=\(dv) empty=\(ev2) fail=\(fv2)")

        // 8. makeConnectable / multicast / share / autoconnect
        let src = PassthroughSubject<Int, Never>()
        var mc: [Int] = []
        let m = src.makeConnectable()
        let cc1 = m.sink { mc.append($0) }
        src.send(1)
        let conn = m.connect()
        src.send(2)
        cc1.cancel(); conn.cancel()
        var mv: [Int] = []
        let multi = src.multicast { PassthroughSubject<Int, Never>() }
        let cc2 = multi.sink { mv.append($0) }
        let mc2 = multi.connect()
        src.send(10); src.send(20)
        cc2.cancel(); mc2.cancel()
        var av: [Int] = []
        let ac = multi.autoconnect().sink { av.append($0) }
        src.send(30)
        ac.cancel()
        print("connectable=makeConnectable=\(mc) multicast=\(mv) autoconnect=\(av)")

        // 9. Schedulers / timing operators still work
        let rs = DispatchQueue(label: "p27g.rx")
        let vs = DispatchQueue(label: "p27g.sub")
        let sspy = P27GCollector()
        let ts = PassthroughSubject<Int, Never>()
        let ct = ts.receive(on: rs).sink { v in sspy.add("rx\(v)") }
        ts.send(1); ts.send(2)
        var spins = 0
        while sspy.values.count < 2 && spins < 10000 { _ = p27g_usleep(100); spins += 1 }
        ct.cancel()
        let cdi = Just(4).subscribe(on: vs).delay(for: .milliseconds(30), scheduler: DispatchQueue(label: "p27g.delay"))
        let dspy = P27GCollector()
        let cd = cdi.sink { v in dspy.add("d\(v)") }
        spins = 0
        while dspy.values.count < 1 && spins < 100000 { _ = p27g_usleep(100); spins += 1 }
        cd.cancel()
        print("sched=receive=\(sspy.values) delay=\(dspy.values)")

        // 10. assign(to:) on @Published publisher, ObservableObject
        let target = P27GTarget()
        let model = P27GModel()
        var assigned = 0
        _ = model.$value.assign(to: &target.$got)
        model.value = 12
        assigned = target.got
        print("published=assign=\(assigned)")

        // 11. try* operators + replaceError / collect / scan / reduce / min max
        var tv: [String] = []
        _ = [1, 2, 3].publisher.tryFilter { $0 > 1 }.tryCompactMap { $0 * 2 }.tryScan(0, +).sink(receiveCompletion: { _ in }, receiveValue: { tv.append("\($0)") })
        var bv: [String] = []
        _ = [1, 2, 3].publisher.allSatisfy { $0 > 1 }.sink { bv.append("\($0)") }
        _ = [1, 2, 3].publisher.contains(2).sink { bv.append("\($0)") }
        _ = [3, 1, 2].publisher.min().max().sink { bv.append("\($0)") }
        var rv = 0
        _ = [1, 2, 3].publisher.reduce(10, +).sink { rv = $0 }
        var scv: [Int] = []
        _ = [1, 2, 3].publisher.scan(0, +).sink { scv.append($0) }
        print("tryops=\(tv) bools=\(bv) reduce=\(rv) scan=\(scv)")

        print("P27G_TEST_DONE")
    }
}
