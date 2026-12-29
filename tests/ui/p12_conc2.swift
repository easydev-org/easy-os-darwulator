// Swift Concurrency with real worker threads: async main, Task off the main
// thread, task-group parallelism, async let and an actor.
import Foundation

@_silgen_name("pthread_self") func p12concSelf() -> UInt
@_silgen_name("usleep") @discardableResult func p12concUsleep(_ u: UInt32) -> Int32

actor Counter {
    var n = 0
    func inc() -> Int { n += 1; return n }
}

func parallelSum() async -> (Int, Double) {
    let t0 = Date().timeIntervalSinceReferenceDate
    var sum = 0
    await withTaskGroup(of: Int.self) { g in
        for i in 0..<8 { g.addTask { p12concUsleep(100_000); return i } }
        for await v in g { sum += v }
    }
    return (sum, Date().timeIntervalSinceReferenceDate - t0)
}

func slow(_ x: Int) async -> Int {
    p12concUsleep(50_000)
    return x
}

@main
struct ConcReal {
    static func main() async {
        let mainTid = p12concSelf()
        var taskTid: UInt = 0
        let c = Counter()
        let t = Task.detached { taskTid = p12concSelf(); return await c.inc() }
        let r = await t.value
        print("task=\(r) offmain=\(taskTid != 0 && taskTid != mainTid)")

        let (sum, elapsed) = await parallelSum()
        print("group=\(sum) parallel=\(elapsed < 0.5)")

        async let a = slow(21)
        async let b = slow(21)
        let av = await a
        let bv = await b
        print("asynclet=\(av + bv)")

        // Actor serializes concurrent increments.
        let cc = Counter()
        await withTaskGroup(of: Int.self) { g in
            for _ in 0..<10 { g.addTask { await cc.inc() } }
            var total = 0
            for await v in g { total += v }
            print("actor=\(total)")
        }
        print("P12_CONC2_DONE")
    }
}
