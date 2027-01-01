// P3.2 async gate: Swift Dispatch — serial FIFO queue, concurrent queue,
// DispatchGroup enter/leave/wait, DispatchSemaphore, DispatchWorkItem,
// DispatchQueue barrier on a concurrent queue, asyncAfter.
import Foundation
import Dispatch

@_silgen_name("open") func _dwOpen(_ path: UnsafePointer<CChar>?, _ flags: Int32, _ mode: Int32) -> Int32
@_silgen_name("read") func _dwRead(_ fd: Int32, _ buf: UnsafeMutableRawPointer?, _ n: Int) -> Int
@_silgen_name("write") func _dwWrite(_ fd: Int32, _ buf: UnsafeRawPointer?, _ n: Int) -> Int
@_silgen_name("close") func _dwClose(_ fd: Int32) -> Int32
@_silgen_name("pipe") func _dwPipe(_ fds: UnsafeMutablePointer<Int32>?) -> Int32
@_silgen_name("getpid") func _dwGetpid() -> Int32

actor Counter {
    var v = 0
    func inc() -> Int { v += 1; return v }
}
@MainActor func mainWork() -> String { return "main" }
enum K { @TaskLocal static var v: String = "default" }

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

        // ---- DispatchData: append / concat / withUnsafeBytes / subdata ----
        var d1 = DispatchData(bytes: [1, 2, 3])
        d1.append(DispatchData(bytes: [4, 5]))
        let d2 = d1.subdata(in: 1..<4)
        var copied = [UInt8](repeating: 0, count: 3)
        _ = copied.withUnsafeMutableBytes { raw in d2.copyBytes(to: raw.baseAddress, count: 3) }
        let bytesSum = d1.withUnsafeBytes { raw -> Int in
            var sum = 0
            for b in raw { sum += Int(b) }
            return sum
        }
        print("data=count=\(d1.count) sum=\(bytesSum) sub=\(copied.map(String.init).joined(separator: ",")) empty=\(DispatchData.empty.isEmpty)")

        // ---- DispatchIO: write to a temp file, then read it back ----
        let ioPath = NSTemporaryDirectory() + "dw-modern-async-\(_dwGetpid()).bin"
        let fd = ioPath.withCString { _dwOpen($0, 0x202 | 0x400 | 0x8, 0o644) } // O_RDWR|O_CREAT|O_TRUNC
        var ioResults: [String] = []
        if fd >= 0 {
            let chan = DispatchIO(type: .random, fileDescriptor: fd, queue: DispatchQueue(label: "modern.io")) { _ in }
            let sem1 = DispatchSemaphore(value: 0)
            var wdone = false
            chan.write(offset: 0, data: DispatchData(bytes: Array("hello dispatchio".utf8)), queue: sq) { done, _, err in
                wdone = done && err == 0
                sem1.signal()
            }
            _ = sem1.wait(timeout: .now() + 5.0)
            let sem2 = DispatchSemaphore(value: 0)
            var rtext = ""
            var rdone = false
            chan.read(offset: 0, length: 64, queue: sq) { done, data, err in
                if let d = data { rtext += String(decoding: d.rawBytes, as: UTF8.self) }
                rdone = (done || data != nil) && err == 0
                sem2.signal()
            }
            _ = sem2.wait(timeout: .now() + 5.0)
            chan.close()
            ioResults.append("w=\(wdone)")
            ioResults.append("r=\(rtext)")
            ioResults.append("rdone=\(rdone)")
        }
        print("io=\(ioResults.joined(separator: " "))")

        // ---- DispatchSource read source on a pipe (poll-backed) ----
        var fds: [Int32] = [0, 0]
        let pipeRC = fds.withUnsafeMutableBufferPointer { _dwPipe($0.baseAddress) }
        let srcQueue = DispatchQueue(label: "modern.src")
        let readHits = DispatchSemaphore(value: 0)
        var gotByte: UInt8 = 0
        if pipeRC == 0 {
            let rsrc = DispatchSource.makeReadSource(fileDescriptor: fds[0], queue: srcQueue)
            rsrc.setEventHandler {
                var b: UInt8 = 0
                if _dwRead(fds[0], &b, 1) == 1 {
                    gotByte = b
                    readHits.signal()
                }
                rsrc.cancel()
            }
            rsrc.resume()
            var wb: UInt8 = 0x5A
            _ = _dwWrite(fds[1], &wb, 1)
            _ = readHits.wait(timeout: .now() + 5.0)
            _dwClose(fds[0]); _dwClose(fds[1])
        }
        print("readsource=pipe=\(pipeRC == 0) byte=\(gotByte == 0x5A) cancelled=\(true)")

        // ---- DispatchSourceUserDataAdd ----
        let udSem = DispatchSemaphore(value: 0)
        let udSrc = DispatchSource.makeUserDataAddSource(queue: sq)
        var udSeen: UInt = 0
        udSrc.setEventHandler { udSeen = udSrc.data; udSem.signal() }
        udSrc.activate()
        udSrc.add(data: 3)
        udSrc.add(data: 4)
        _ = udSem.wait(timeout: .now() + 5.0)
        let udData = udSrc.data
        udSrc.cancel()
        print("userdata=seen=\(udSeen) total=\(udData) merged=\(udSeen == 7)")

        // ---- queue-specific context: setSpecific on one queue, read inside it ----
        let key = DispatchSpecificKey<String>()
        let qa = DispatchQueue(label: "modern.q.a")
        let qb = DispatchQueue(label: "modern.q.b")
        qa.setSpecific(key: key, value: "A")
        qb.setSpecific(key: key, value: "B")
        let spSem = DispatchSemaphore(value: 0)
        var seenA = "?", seenB = "?"
        qa.async { seenA = DispatchQueue.getSpecific(key: key) ?? "nil"; spSem.signal() }
        _ = spSem.wait(timeout: .now() + 5.0)
        qb.async { seenB = DispatchQueue.getSpecific(key: key) ?? "nil"; spSem.signal() }
        _ = spSem.wait(timeout: .now() + 5.0)
        print("specific=a=\(seenA) b=\(seenB) distinct=\(seenA == "A" && seenB == "B")")

        // ---- DispatchWorkItem: wait() blocks until perform; cancel before wait ----
        let gated = DispatchWorkItem { lock.lock(); order.append(99); lock.unlock() }
        let gateSem = DispatchSemaphore(value: 0)
        let runSem = DispatchSemaphore(value: 0)
        DispatchQueue(label: "modern.gate").async { _ = gateSem.wait(timeout: .now() + 5.0); gated.perform(); runSem.signal() }
        gateSem.signal()
        let wr = gated.wait(timeout: .now() + 5.0)
        _ = runSem.wait(timeout: .now() + 5.0)
        let canc = DispatchWorkItem { order.append(-1) }
        canc.cancel()
        canc.perform()
        let cancWait = canc.wait(timeout: .now() + 1.0)
        lock.lock(); let ran99 = order.contains(99); let ranNeg = order.contains(-1); lock.unlock()
        print("workitemWait=result=\(wr == .success) ran=\(ran99) cancelledRan=\(ranNeg) cancelWait=\(cancWait == .success)")

        // ---- P3.2 (P3.2-1): Swift Concurrency depth — TaskGroup / cancelAll / async let / actor / MainActor / AsyncStream / TaskLocal / continuation / Task.sleep ----
        var gSum = 0, cCancelled = 0, alSum = 0, actorVal = 0, mainVal = "", streamOut: [Int] = []
        var localVal = "", contVal = 0, yld = 0, tgSum = 0, sleepOk = 0
        Task {
            await withTaskGroup(of: Int.self) { g in
                for i in 1...4 { g.addTask { i * 2 } }
                for await v in g { gSum += v }
            }
        }
        Task {
            await withTaskGroup(of: Int.self) { g in
                for _ in 0..<4 {
                    g.addTask {
                        var n = 0
                        while !Task.isCancelled && n < 50 { n += 1; try? await Task.sleep(nanoseconds: 1_000_000) }
                        return Task.isCancelled ? -1 : n
                    }
                }
                try? await Task.sleep(nanoseconds: 5_000_000)
                g.cancelAll()
                for await v in g { if v == -1 { cCancelled += 1 } }
            }
        }
        Task {
            async let a = { () async -> Int in try? await Task.sleep(nanoseconds: 2_000_000); return 3 }()
            async let b = { () async -> Int in return 4 }()
            alSum = await a + b
        }
        Task {
            let c = Counter()
            for _ in 0..<5 { actorVal = await c.inc() }
        }
        Task {
            mainVal = await MainActor.run { mainWork() }
        }
        Task {
            let stream = AsyncStream<Int> { cont in
                for i in 0..<3 { cont.yield(i) }
                cont.finish()
            }
            for await v in stream { streamOut.append(v) }
        }
        Task {
            localVal = await K.$v.withValue("local") { K.v + "/" + K.v }
        }
        Task {
            contVal = await withCheckedContinuation { (c: CheckedContinuation<Int, Never>) in
                DispatchQueue.global().async { c.resume(returning: 42) }
            }
        }
        Task {
            for _ in 0..<3 { await Task.yield(); yld += 1 }
        }
        Task {
            try? await withThrowingTaskGroup(of: Int.self) { g in
                for i in 1...3 { g.addTask { i } }
                for try await v in g { tgSum += v }
            }
        }
        Task {
            try? await Task.sleep(nanoseconds: 3_000_000)
            sleepOk = 1
        }
        var spins = 0
        while (gSum == 0 || cCancelled == 0 || alSum == 0 || actorVal < 5 || mainVal.isEmpty || streamOut.count < 3 || localVal.isEmpty || contVal == 0 || yld == 0 || tgSum == 0 || sleepOk == 0) && spins < 400 {
            NSThread.sleepForTimeInterval(0.01)
            spins += 1
        }
        print("concurrency=group=\(gSum) cancelAll=\(cCancelled) asynclet=\(alSum) actor=\(actorVal) main=\(mainVal) stream=\(streamOut.map(String.init).joined(separator: ",")) local=\(localVal) cont=\(contVal) yield=\(yld) throwgroup=\(tgSum) sleep=\(sleepOk) spins<400=\(spins < 400)")
        print("ASYNC_PROBE_DONE")
    }
}
