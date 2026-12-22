import Foundation

func add(_ a: Int, _ b: Int) async -> Int {
    return a + b
}

func compute() async -> String {
    let x = await add(20, 22)
    let y = await add(x, 8)
    return "async=\(y)"
}

@main
struct ConcTest {
    static func main() {
        var result = "none"
        var done = false
        Task {
            result = await compute()
            done = true
        }
        var spins = 0
        while !done && spins < 400 {
            NSThread.sleepForTimeInterval(0.01)
            spins += 1
        }
        print(result)
        print("done=\(done) spins<400=\(spins < 400)")
        print("P12_CONCURRENCY_DONE")
    }
}
