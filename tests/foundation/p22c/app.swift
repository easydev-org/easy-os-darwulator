import Foundation
import Dispatch
import Combine

final class Spy {
    let lock = NSLock()
    var events: [String] = []
    func add(_ s: String) { lock.lock(); events.append(s); lock.unlock() }
    func snapshot() -> [String] { lock.lock(); defer { lock.unlock() }; return events }
}

func nsOf(_ i: DispatchTimeInterval) -> Int64 {
    switch i {
    case .seconds(let v): return Int64(v) * 1_000_000_000
    case .milliseconds(let v): return Int64(v) * 1_000_000
    case .microseconds(let v): return Int64(v) * 1_000
    case .nanoseconds(let v): return Int64(v)
    case .never: return Int64.max
    @unknown default: return 0
    }
}

@_silgen_name("usleep")
@discardableResult
func usleep(_ usec: UInt32) -> Int32
@_silgen_name("pthread_self")
func p22cPthreadSelf() -> UInt
func pump() { _ = usleep(0) }
func sleepMs(_ ms: Double) { _ = usleep(UInt32(max(1, ms * 1000.0))) }
func spinWait(_ timeout: Double = 3.0, _ cond: () -> Bool) -> Bool {
    let end = Date().timeIntervalSinceReferenceDate + timeout
    while Date().timeIntervalSinceReferenceDate < end {
        pump()
        if cond() { return true }
        sleepMs(1)
    }
    pump()
    return cond()
}

@main
struct P22C {
    static func main() {
        // 1. DispatchQueue async + serial ordering
        let q = DispatchQueue(label: "test.serial")
        let spy = Spy()
        for i in 0..<10 { q.async { spy.add("q\(i)") } }
        _ = spinWait { spy.snapshot().count == 10 }
        let qev = spy.snapshot()
        print("dq_async=\(qev.count) ordered=\(qev == (0..<10).map { "q\($0)" })")

        // 2. main / global queues
        var mainRan = false
        DispatchQueue.main.async { mainRan = true }
        _ = spinWait { mainRan }
        var globalRan = false
        DispatchQueue.global().async { globalRan = true }
        _ = spinWait { globalRan }
        print("dq_main=\(mainRan) global=\(globalRan) labels=\(DispatchQueue.main.label == "com.apple.main-thread") \(DispatchQueue.global().label)")

        // 3. DispatchGroup
        let g = DispatchGroup()
        let gspy = Spy()
        for i in 0..<4 {
            g.enter()
            DispatchQueue.global().async {
                sleepMs(0.01 * Double(i + 1) * 1000.0)
                gspy.add("g\(i)")
                g.leave()
            }
        }
        let gWait = g.wait(timeout: .now() + .seconds(3))
        print("dq_group=\(gspy.snapshot().count) wait=\(gWait == .success)")

        // 4. DispatchGroup.notify
        let g2 = DispatchGroup()
        var notified = false
        g2.enter()
        DispatchQueue.global().async { sleepMs(0.02 * 1000.0); g2.leave() }
        g2.notify(queue: DispatchQueue.global()) { notified = true }
        _ = spinWait { notified }
        print("dq_notify=\(notified)")
        // 5. DispatchSemaphore
        let sem = DispatchSemaphore(value: 0)
        var semVal = 0
        DispatchQueue.global().async {
            sleepMs(0.02 * 1000.0)
            semVal = 42
            _ = sem.signal()
        }
        let semWait = sem.wait(timeout: .now() + .seconds(3))
        let to = DispatchSemaphore(value: 0).wait(timeout: .now() + .milliseconds(20))
        print("dq_sem=\(semVal) wait=\(semWait == .success) timeout=\(to == .timedOut)")
        // 6. asyncAfter
        let tspy = Spy()
        let t0 = Date().timeIntervalSinceReferenceDate
        var fireDelay = 0.0
        DispatchQueue.global().asyncAfter(deadline: .now() + .milliseconds(60)) {
            fireDelay = Date().timeIntervalSinceReferenceDate - t0
            tspy.add("after")
        }
        _ = spinWait { tspy.snapshot().count == 1 }
        print("dq_after=\(tspy.snapshot().count) delay_ok=\(fireDelay >= 0.04)")

        // 7. DispatchWorkItem
        let item = DispatchWorkItem { tspy.add("wi") }
        DispatchQueue.global().async(execute: item)
        _ = spinWait { tspy.snapshot().contains("wi") }
        let item2 = DispatchWorkItem { tspy.add("wi-cancel") }
        item2.cancel()
        DispatchQueue.global().async(execute: item2)
        sleepMs(0.03 * 1000.0)
        print("dq_workitem=\(tspy.snapshot().contains("wi")) cancel=\(!tspy.snapshot().contains("wi-cancel"))")

        // 8. DispatchSourceTimer (repeating)
        let tsrc = DispatchSource.makeTimerSource(queue: DispatchQueue.global())
        var ticks = 0
        tsrc.setEventHandler { ticks += 1 }
        tsrc.schedule(deadline: .now() + .milliseconds(10), repeating: .milliseconds(20))
        tsrc.resume()
        _ = spinWait { ticks >= 3 }
        tsrc.cancel()
        let ticksAtCancel = ticks
        sleepMs(0.08 * 1000.0)
        print("dq_timer=\(ticksAtCancel >= 3) stopped=\(ticks <= ticksAtCancel + 1)")

        // 9. DispatchQueue as Combine.Scheduler
        let sched = DispatchQueue(label: "sched")
        var ran = false
        sched.schedule { ran = true }
        _ = spinWait { ran }
        print("sched_dispatch=ran=\(ran)")

        // 10. receive(on:)
        let rs = DispatchQueue(label: "rx")
        let subject = PassthroughSubject<Int, Never>()
        let rspy = Spy()
        let c1 = subject.receive(on: rs).sink { v in rspy.add("rx\(v)") }
        subject.send(1); subject.send(2)
        _ = spinWait { rspy.snapshot().count == 2 }
        _ = c1
        print("receive_on=\(rspy.snapshot())")

        // 11. subscribe(on:)
        var subStarted = false
        let c2 = Just(7).subscribe(on: DispatchQueue(label: "sub")).sink { _ in subStarted = true }
        _ = spinWait { subStarted }
        _ = c2
        print("subscribe_on=\(subStarted)")

        // 12. delay(for:)
        let dspy = Spy()
        let d0 = Date().timeIntervalSinceReferenceDate
        var dElapsed = 0.0
        let c3 = Just("d").delay(for: .milliseconds(60), scheduler: DispatchQueue(label: "delay")).sink { v in
            dElapsed = Date().timeIntervalSinceReferenceDate - d0
            dspy.add(v)
        }
        _ = spinWait { dspy.snapshot().count == 1 }
        _ = c3
        print("delay=\(dspy.snapshot()) elapsed_ok=\(dElapsed >= 0.04)")

        // 13. debounce
        let dsub = PassthroughSubject<Int, Never>()
        let dbspy = Spy()
        let c4 = dsub.debounce(for: .milliseconds(50), scheduler: DispatchQueue(label: "deb")).sink { v in dbspy.add("db\(v)") }
        dsub.send(1); dsub.send(2); dsub.send(3)
        _ = spinWait { dbspy.snapshot().count == 1 }
        sleepMs(0.08 * 1000.0)
        dsub.send(4)
        _ = spinWait { dbspy.snapshot().count == 2 }
        _ = c4
        print("debounce=\(dbspy.snapshot())")

        // 14. throttle
        let tsub = PassthroughSubject<Int, Never>()
        let tl0 = Spy()
        let c5 = tsub.throttle(for: .milliseconds(80), scheduler: DispatchQueue(label: "th0"), latest: false).sink { v in tl0.add("t\(v)") }
        tsub.send(1); tsub.send(2); tsub.send(3)
        sleepMs(0.12 * 1000.0)
        _ = c5
        let tsub2 = PassthroughSubject<Int, Never>()
        let tl1 = Spy()
        let c6 = tsub2.throttle(for: .milliseconds(80), scheduler: DispatchQueue(label: "th1"), latest: true).sink { v in tl1.add("t\(v)") }
        tsub2.send(1); tsub2.send(2); tsub2.send(3)
        sleepMs(0.12 * 1000.0)
        _ = c6
        print("throttle=first=\(tl0.snapshot()) latest=\(tl1.snapshot())")

        // 15. share()
        final class CountingSubject: Publisher {
            typealias Output = Int
            typealias Failure = Never
            var subs = 0
            let inner = PassthroughSubject<Int, Never>()
            func receive<S: Subscriber>(subscriber: S) where S.Input == Int, S.Failure == Never {
                subs += 1
                inner.receive(subscriber: subscriber)
            }
            func send(_ v: Int) { inner.send(v) }
        }
        let src = CountingSubject()
        let shared = src.share()
        let sh1 = Spy(), sh2 = Spy()
        let c7 = shared.sink { v in sh1.add("s\(v)") }
        let c8 = shared.sink { v in sh2.add("s\(v)") }
        src.send(10); src.send(20)
        _ = spinWait { sh1.snapshot().count == 2 && sh2.snapshot().count == 2 }
        _ = c7; _ = c8
        print("share=subs=\(src.subs) first=\(sh1.snapshot()) second=\(sh2.snapshot())")

        // 16. measureInterval
        let msub = PassthroughSubject<Int, Never>()
        var intervals: [Double] = []
        let c9 = msub.measureInterval(using: DispatchQueue(label: "m")).sink { s in intervals.append(Double(nsOf(s.timeInterval))) }
        msub.send(1)
        sleepMs(0.03 * 1000.0)
        msub.send(2)
        _ = c9
        print("measure=count=\(intervals.count) positive=\(intervals.count == 2 && intervals[1] > 0.01)")

        // 17. timeout
        let tosub = PassthroughSubject<Int, Never>()
        var toFinished = false
        let c10 = tosub.timeout(.milliseconds(40), scheduler: DispatchQueue(label: "to")).sink(receiveCompletion: { c in
            if case .finished = c { toFinished = true }
        }, receiveValue: { _ in })
        _ = spinWait { toFinished }
        _ = c10
        var toval = -1
        let tosub2 = PassthroughSubject<Int, Never>()
        let c11 = tosub2.timeout(.milliseconds(80), scheduler: DispatchQueue(label: "to2")).sink { v in toval = v }
        tosub2.send(9)
        _ = spinWait { toval == 9 }
        _ = c11
        print("timeout=finished=\(toFinished) value=\(toval)")

        // 18. ImmediateScheduler
        var imm = 0
        ImmediateScheduler.shared.schedule { imm = 1 }
        let st1 = ImmediateScheduler.SchedulerTimeType.Stride.seconds(1.5); let st2 = ImmediateScheduler.SchedulerTimeType.Stride.seconds(2); print("immediate=\(imm) stride=\(st1 < st2)")

        // 19. RunLoop scheduler + Timer
        var rlRan = false
        RunLoop.main.perform { rlRan = true }
        _ = spinWait { rlRan }
        var rlSched = false
        RunLoop.main.schedule { rlSched = true }
        _ = spinWait { rlSched }
        var rlAfter = false
        RunLoop.main.schedule(after: RunLoop.SchedulerTimeType(Date().addingTimeInterval(0.05))) { rlAfter = true }
        _ = spinWait { rlAfter }
        var fired = 0
        let tm = Timer(timeInterval: 0.01, repeats: false) { _ in fired += 1 }
        tm.fire()
        print("runloop=perform=\(rlRan) schedule=\(rlSched) after=\(rlAfter) timer=\(fired) valid=\(!tm.isValid)")

        // 20. Real worker threads: a serial and a concurrent queue run their
        // work off the main thread, and blocking work does not need pumping.
        let mainTid = p22cPthreadSelf()
        let schedLock = NSLock()
        var schedTid: UInt = 0
        let sq = DispatchQueue(label: "p22c.serial.thread")
        sq.async { schedLock.lock(); schedTid = p22cPthreadSelf(); schedLock.unlock() }
        _ = spinWait { schedLock.lock(); let t = schedTid; schedLock.unlock(); return t != 0 }
        schedLock.lock(); let tidCopy = schedTid; schedLock.unlock()
        // 200ms of blocking work on a concurrent queue; the main thread must
        // stay free to observe the gate long before the work finishes.
        let gate = DispatchSemaphore(value: 0)
        let doneFlag = Spy()
        let cq = DispatchQueue(label: "p22c.concurrent", attributes: .concurrent)
        let t0c = Date().timeIntervalSinceReferenceDate
        cq.async {
            sleepMs(200)
            doneFlag.add("done")
            _ = gate.signal()
        }
        // The semaphore wait must time out once (~20ms) while the worker sleeps.
        let earlyWait = gate.wait(timeout: .now() + .milliseconds(20))
        let elapsed = Date().timeIntervalSinceReferenceDate - t0c
        let early = (earlyWait == .timedOut) && elapsed < 0.15
        // Now wait for the worker to finish; this proves it runs concurrently.
        let finalWait = gate.wait(timeout: .now() + .seconds(3))
        print("threads=serialOffMain=\(tidCopy != mainTid) concurrent=\(early) finished=\(finalWait == .success && doneFlag.snapshot().count == 1)")

        print("P22C_TEST_DONE")
    }
}
