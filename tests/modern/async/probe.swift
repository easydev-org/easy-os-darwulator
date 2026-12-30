// P3.2 async gate: Swift Dispatch — serial FIFO queue, concurrent queue,
// DispatchGroup enter/leave/wait, DispatchSemaphore, DispatchWorkItem,
// DispatchQueue barrier on a concurrent queue, asyncAfter.
import Foundation
import Dispatch

@main
struct AsyncProbe {
    static func main() {
        // ---- serial queue: FIFO order ----
        let sq = DispatchQueue(label: "modern.serial")
        let lock = NSLock()
        var order: [Int] = []
        let done = DispatchSemaphore(value: 0)
        for i in 0..<6 {
            sq.async {
                lock.lock(); order.append(i); lock.unlock()
                if i == 5 { done.signal() }
            }
        }
        _ = done.wait(timeout: DispatchTime.now() + 5.0)
        lock.lock(); let seq = order; lock.unlock()
        print("serial=order=\(seq.map(String.init).joined(separator: ","))")

        // ---- DispatchGroup: enter/leave from concurrent queue ----
        let cq = DispatchQueue(label: "modern.concurrent", attributes: .concurrent)
        let group = DispatchGroup()
        var total = 0
        for i in 1...4 {
            group.enter()
            cq.async {
                lock.lock(); total += i; lock.unlock()
                group.leave()
            }
        }
        let waited = group.wait(timeout: DispatchTime.now() + 5.0)
        lock.lock(); let sum = total; lock.unlock()
        print("group=wait=\(waited == .success) sum=\(sum)")

        // ---- barrier on a concurrent queue: writer completes before readers ----
        var table: [String: Int] = [:]
        let bg = DispatchGroup()
        for i in 0..<3 {
            cq.async { lock.lock(); table["k\(i)"] = i; lock.unlock() }
        }
        cq.async(flags: .barrier) { lock.lock(); table["barrier"] = 99; lock.unlock() }
        bg.enter()
        cq.async {
            lock.lock(); let b = table["barrier"] ?? -1; lock.unlock()
            bg.leave()
            if b != 99 { lock.lock(); table["bad"] = 1; lock.unlock() }
        }
        _ = bg.wait(timeout: DispatchTime.now() + 5.0)
        lock.lock(); let count = table.count; let bad = table["bad"] ?? 0; lock.unlock()
        print("barrier=entries=\(count) bad=\(bad)")

        // ---- semaphore + work item ----
        let sem = DispatchSemaphore(value: 0)
        var ran = false
        let item = DispatchWorkItem { lock.lock(); ran = true; lock.unlock(); sem.signal() }
        sq.async(execute: item)
        _ = sem.wait(timeout: DispatchTime.now() + 5.0)
        print("workitem=ran=\(ran) cancelled=\(item.isCancelled)")

        // ---- asyncAfter (short delay) ----
        let later = DispatchSemaphore(value: 0)
        var fired = false
        sq.asyncAfter(deadline: DispatchTime.now() + 0.05) { lock.lock(); fired = true; lock.unlock(); later.signal() }
        _ = later.wait(timeout: DispatchTime.now() + 5.0)
        print("asyncAfter=fired=\(fired)")
        print("ASYNC_PROBE_DONE")
    }
}
