// =====================================================================
// Dispatch — self-contained reimplementation of the core libdispatch
// surface used by SwiftUI/Combine apps: DispatchQueue (serial/concurrent
// model backed by a real libsystem worker thread), DispatchTime/
// DispatchWallTime/DispatchTimeInterval, DispatchQoS, DispatchWorkItem,
// DispatchGroup, DispatchSemaphore, DispatchSourceTimer, plus the
// Combine.Scheduler conformances for DispatchQueue and RunLoop.
// =====================================================================

import Combine

// ---- C helpers from libsystem (standard Apple libdispatch / libSystem ABI) ----

@_silgen_name("dispatch_get_global_queue")
func _dispatchGetGlobalQueue(_ identifier: Int, _ flags: UInt) -> UnsafeMutableRawPointer?
@_silgen_name("dispatch_async_f")
func _dispatchAsyncF(_ q: UnsafeMutableRawPointer?, _ ctx: UnsafeMutableRawPointer?, _ f: @convention(c) (UnsafeMutableRawPointer?) -> Void)
@_silgen_name("dispatch_after_f")
func _dispatchAfterF(_ when: UInt64, _ q: UnsafeMutableRawPointer?, _ ctx: UnsafeMutableRawPointer?, _ f: @convention(c) (UnsafeMutableRawPointer?) -> Void)
@_silgen_name("dispatch_time")
func _dispatchTime(_ when: UInt64, _ delta: Int64) -> UInt64
@_silgen_name("dispatch_semaphore_create")
func _dispatchSemaphoreCreate(_ value: Int) -> UnsafeMutableRawPointer?
@_silgen_name("dispatch_semaphore_signal")
@discardableResult
func _dispatchSemaphoreSignal(_ s: UnsafeMutableRawPointer?) -> Int
@_silgen_name("dispatch_semaphore_wait")
func _dispatchSemaphoreWait(_ s: UnsafeMutableRawPointer?, _ timeout: UInt64) -> Int
@_silgen_name("dispatch_release")
func _dispatchRelease(_ o: UnsafeMutableRawPointer?)
@_silgen_name("clock_gettime_nsec_np")
func _clockGettimeNsecNp(_ clk: UInt32) -> UInt64
@_silgen_name("usleep")
func _usleep(_ usec: UInt32) -> Int32
@_silgen_name("pthread_mutex_init")
func _pthreadMutexInit(_ m: UnsafeMutableRawPointer?, _ attr: UnsafeRawPointer?) -> Int32
@_silgen_name("pthread_mutex_destroy")
func _pthreadMutexDestroy(_ m: UnsafeMutableRawPointer?) -> Int32
@_silgen_name("pthread_mutex_lock")
func _pthreadMutexLock(_ m: UnsafeMutableRawPointer?) -> Int32
@_silgen_name("pthread_mutex_unlock")
func _pthreadMutexUnlock(_ m: UnsafeMutableRawPointer?) -> Int32
@_silgen_name("pthread_self")
func _dwPthreadSelf() -> UInt
@_silgen_name("pthread_create")
func _dwPthreadCreate(_ t: UnsafeMutablePointer<UInt>?, _ a: UnsafeRawPointer?, _ f: @convention(c) (UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?, _ arg: UnsafeMutableRawPointer?) -> Int32
@_silgen_name("pthread_detach")
func _dwPthreadDetach(_ t: UInt) -> Int32
@_silgen_name("getenv")
func _dwGetenv(_ name: UnsafePointer<CChar>?) -> UnsafePointer<CChar>?
@_silgen_name("pthread_cond_init")
func _dwPthreadCondInit(_ c: UnsafeMutableRawPointer?, _ a: UnsafeRawPointer?) -> Int32
@_silgen_name("pthread_cond_destroy")
func _dwPthreadCondDestroy(_ c: UnsafeMutableRawPointer?) -> Int32
@_silgen_name("pthread_cond_wait")
func _dwPthreadCondWait(_ c: UnsafeMutableRawPointer?, _ m: UnsafeMutableRawPointer?) -> Int32
@_silgen_name("pthread_cond_signal")
func _dwPthreadCondSignal(_ c: UnsafeMutableRawPointer?) -> Int32
@_silgen_name("pthread_cond_broadcast")
func _dwPthreadCondBroadcast(_ c: UnsafeMutableRawPointer?) -> Int32

func _nowUptimeNs() -> UInt64 { return _clockGettimeNsecNp(8) }
func _nowWallNs() -> UInt64 { return _clockGettimeNsecNp(0) }
func _sleepNs(_ ns: UInt64) {
    var remain = ns
    while remain > 0 {
        let chunk = min(remain, 500_000_000)
        let usec = UInt32(max(1, chunk / 1000))
        _ = _usleep(usec)
        remain -= chunk
    }
}

let _dwGlobalQueue: UnsafeMutableRawPointer? = _dispatchGetGlobalQueue(0, 0)

final class _DwLock {
    let raw: UnsafeMutableRawPointer
    init() {
        raw = UnsafeMutableRawPointer.allocate(byteCount: 64, alignment: 8)
        _ = _pthreadMutexInit(raw, nil)
    }
    deinit {
        _ = _pthreadMutexDestroy(raw)
        raw.deallocate()
    }
    func withLock<T>(_ body: () -> T) -> T {
        _ = _pthreadMutexLock(raw)
        defer { _ = _pthreadMutexUnlock(raw) }
        return body()
    }
}

final class _DwWork {
    let f: () -> Void
    init(_ f: @escaping () -> Void) { self.f = f }
}

let _dwDispatchTramp: @convention(c) (UnsafeMutableRawPointer?) -> Void = { p in
    guard let p = p else { return }
    let w = Unmanaged<_DwWork>.fromOpaque(p).takeRetainedValue()
    w.f()
}

func _dwEnqueue(work: @escaping () -> Void) {
    let box = Unmanaged.passRetained(_DwWork(work)).toOpaque()
    _dispatchAsyncF(_dwGlobalQueue, box, _dwDispatchTramp)
}

func _dwEnqueueAfter(ns: UInt64, work: @escaping () -> Void) {
    let box = Unmanaged.passRetained(_DwWork(work)).toOpaque()
    let delta = Int64(min(ns, UInt64(Int64.max)))
    let when = _dispatchTime(0, delta)
    _dispatchAfterF(when, _dwGlobalQueue, box, _dwDispatchTramp)
}

// ---- real worker threads for serial / concurrent queues -----------------
// The cooperative pump above stays for the main queue and delayed work; a
// serial or concurrent DispatchQueue additionally owns real pthread workers so
// blocking work (sleeps, I/O, locks) does not stall the app thread.
// Set DW_DISPATCH_COOP=1 to force the old single-threaded behaviour.
let _dwUseThreads: Bool = {
    if let p = _dwGetenv("DW_DISPATCH_COOP") { return p.pointee == 0 }
    return true
}()

final class _DwQueueCore {
    let label: String
    let concurrent: Bool
    let lock = _DwLock()
    let cond: UnsafeMutableRawPointer
    var items: [() -> Void] = []
    var workerStarted = false
    var head: Int = 0
    init(label: String, concurrent: Bool) {
        self.label = label
        self.concurrent = concurrent
        cond = UnsafeMutableRawPointer.allocate(byteCount: 48, alignment: 8)
        _ = _dwPthreadCondInit(cond, nil)
    }
    deinit {
        _ = _dwPthreadCondDestroy(cond)
        cond.deallocate()
    }
    func pop() -> (() -> Void)? {
        return lock.withLock {
            if head >= items.count { items.removeAll(keepingCapacity: true); head = 0; return nil }
            let f = items[head]
            head += 1
            if head >= items.count { items.removeAll(keepingCapacity: true); head = 0 }
            return f
        }
    }
}

func _dwStartWorker(_ body: @escaping @convention(block) () -> Void) -> Bool {
    let obj = Unmanaged.passRetained(body as AnyObject).toOpaque()
    var th: UInt = 0
    let rc = _dwPthreadCreate(&th, nil, { p in
        guard let p = p else { return nil }
        let o = Unmanaged<AnyObject>.fromOpaque(p).takeRetainedValue()
        let fn = unsafeBitCast(o, to: (@convention(block) () -> Void).self)
        fn()
        return nil
    }, obj)
    if rc != 0 {
        Unmanaged<AnyObject>.fromOpaque(obj).release()
        return false
    }
    _ = _dwPthreadDetach(th)
    return true
}

// ---- time types --------------------------------------------------------

public typealias dispatch_time_t = UInt64

public struct DispatchTime: Comparable, Sendable {
    public let rawValue: dispatch_time_t
    public static func now() -> DispatchTime { return DispatchTime(uptimeNanoseconds: _nowUptimeNs()) }
    public static let distantFuture = DispatchTime(uptimeNanoseconds: UInt64.max)
    public init(uptimeNanoseconds: UInt64) {
        // libdispatch clamps values below 8 ns to 8 in the raw value; keep the
        // raw value as supplied for our own comparisons.
        self.rawValue = uptimeNanoseconds
    }
    fileprivate init(raw: UInt64) { self.rawValue = raw }
    public var uptimeNanoseconds: UInt64 { return rawValue }
    public static func < (a: DispatchTime, b: DispatchTime) -> Bool { return a.rawValue < b.rawValue }
    public static func == (a: DispatchTime, b: DispatchTime) -> Bool { return a.rawValue == b.rawValue }
}

public struct DispatchWallTime: Comparable, Sendable {
    public let rawValue: dispatch_time_t
    public static func now() -> DispatchWallTime { return DispatchWallTime(rawValue: _nowWallNs()) }
    public static let distantFuture = DispatchWallTime(rawValue: UInt64.max)
    public init(rawValue: dispatch_time_t) { self.rawValue = rawValue }
    public static func < (a: DispatchWallTime, b: DispatchWallTime) -> Bool { return a.rawValue < b.rawValue }
    public static func == (a: DispatchWallTime, b: DispatchWallTime) -> Bool { return a.rawValue == b.rawValue }
}

public enum DispatchTimeInterval: Equatable, Sendable {
    case seconds(Int)
    case milliseconds(Int)
    case microseconds(Int)
    case nanoseconds(Int)
    case never
    public static func == (lhs: DispatchTimeInterval, rhs: DispatchTimeInterval) -> Bool {
        switch (lhs, rhs) {
        case (.never, .never): return true
        case (.never, _), (_, .never): return false
        default: return lhs.nanosecondsValue == rhs.nanosecondsValue
        }
    }
    var nanosecondsValue: Int64 {
        switch self {
        case .seconds(let v): return Int64(v) * 1_000_000_000
        case .milliseconds(let v): return Int64(v) * 1_000_000
        case .microseconds(let v): return Int64(v) * 1_000
        case .nanoseconds(let v): return Int64(v)
        case .never: return Int64.max
        }
    }
}

func _dwIntervalNs(_ i: DispatchTimeInterval) -> Int64 { return i.nanosecondsValue }

public func + (time: DispatchTime, interval: DispatchTimeInterval) -> DispatchTime {
    if interval == .never { return DispatchTime.distantFuture }
    return DispatchTime(raw: time.rawValue &+ UInt64(max(0, interval.nanosecondsValue)))
}
public func - (time: DispatchTime, interval: DispatchTimeInterval) -> DispatchTime {
    if interval == .never { return DispatchTime(raw: 0) }
    let d = UInt64(max(0, interval.nanosecondsValue))
    return DispatchTime(raw: time.rawValue > d ? time.rawValue - d : 0)
}
public func + (time: DispatchTime, seconds: Double) -> DispatchTime {
    return time + .nanoseconds(Int(seconds * 1_000_000_000))
}
public func - (time: DispatchTime, seconds: Double) -> DispatchTime {
    return time - .nanoseconds(Int(seconds * 1_000_000_000))
}
public func + (time: DispatchWallTime, interval: DispatchTimeInterval) -> DispatchWallTime {
    if interval == .never { return DispatchWallTime.distantFuture }
    return DispatchWallTime(rawValue: time.rawValue &+ UInt64(max(0, interval.nanosecondsValue)))
}
public func - (time: DispatchWallTime, interval: DispatchTimeInterval) -> DispatchWallTime {
    if interval == .never { return DispatchWallTime(rawValue: 0) }
    let d = UInt64(max(0, interval.nanosecondsValue))
    return DispatchWallTime(rawValue: time.rawValue > d ? time.rawValue - d : 0)
}
public func + (time: DispatchWallTime, seconds: Double) -> DispatchWallTime {
    return time + .nanoseconds(Int(seconds * 1_000_000_000))
}
public func - (time: DispatchWallTime, seconds: Double) -> DispatchWallTime {
    return time - .nanoseconds(Int(seconds * 1_000_000_000))
}

extension DispatchTime {
    public func distance(to other: DispatchTime) -> DispatchTimeInterval {
        if other.rawValue >= rawValue { return .nanoseconds(Int(min(other.rawValue - rawValue, UInt64(Int64.max)))) }
        return .nanoseconds(-Int(min(rawValue - other.rawValue, UInt64(Int64.max))))
    }
    public func advanced(by n: DispatchTimeInterval) -> DispatchTime {
        if n == .never { return DispatchTime.distantFuture }
        return DispatchTime(raw: rawValue &+ UInt64(max(0, n.nanosecondsValue)))
    }
}

public enum DispatchTimeoutResult: Sendable {
    case success
    case timedOut
}

// ---- QoS / flags -------------------------------------------------------

public struct DispatchQoS: Equatable, Sendable {
    public enum QoSClass: Equatable, Hashable, Sendable {
        case background, utility, userInitiated, userInteractive, unspecified
        case `default`
    }
    public let qosClass: QoSClass
    public let relativePriority: Int
    public static let background = DispatchQoS(qosClass: .background, relativePriority: 0)
    public static let utility = DispatchQoS(qosClass: .utility, relativePriority: 0)
    public static let `default` = DispatchQoS(qosClass: .default, relativePriority: 0)
    public static let userInitiated = DispatchQoS(qosClass: .userInitiated, relativePriority: 0)
    public static let userInteractive = DispatchQoS(qosClass: .userInteractive, relativePriority: 0)
    public static let unspecified = DispatchQoS(qosClass: .unspecified, relativePriority: 0)
    public init(qosClass: QoSClass, relativePriority: Int) {
        self.qosClass = qosClass
        self.relativePriority = relativePriority
    }
    public static func == (a: DispatchQoS, b: DispatchQoS) -> Bool {
        return a.qosClass == b.qosClass && a.relativePriority == b.relativePriority
    }
}

public struct DispatchWorkItemFlags: OptionSet, Sendable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public static let barrier = DispatchWorkItemFlags(rawValue: 1 << 0)
    public static let detached = DispatchWorkItemFlags(rawValue: 1 << 1)
    public static let assignCurrentContext = DispatchWorkItemFlags(rawValue: 1 << 2)
    public static let noQoS = DispatchWorkItemFlags(rawValue: 1 << 3)
    public static let inheritQoS = DispatchWorkItemFlags(rawValue: 1 << 4)
    public static let enforceQoS = DispatchWorkItemFlags(rawValue: 1 << 5)
}

public final class DispatchWorkItem: @unchecked Sendable {
    let block: () -> Void
    var cancelled = false
    let done = DispatchSemaphore(value: 0)
    let stateLock = _DwLock()
    var completed = false
    public init(qos: DispatchQoS = .unspecified, flags: DispatchWorkItemFlags = [], block: @escaping @convention(block) () -> Void) {
        self.block = block
    }
    public init(flags: DispatchWorkItemFlags = [], block: @escaping @convention(block) () -> Void) {
        self.block = block
    }
    public func perform() {
        let run: Bool = stateLock.withLock {
            if completed { return false }
            completed = true
            return !cancelled
        }
        if run { block() }
        done.signal()
    }
    public func wait() { _ = wait(timeout: .distantFuture) }
    public func wait(timeout: DispatchTime) -> DispatchTimeoutResult {
        let already: Bool = stateLock.withLock { completed }
        if already || cancelled { return .success }
        return done.wait(timeout: timeout)
    }
    public func wait(wallTimeout: DispatchWallTime) -> DispatchTimeoutResult {
        let already: Bool = stateLock.withLock { completed }
        if already || cancelled { return .success }
        return done.wait(wallTimeout: wallTimeout)
    }
    public func notify(queue: DispatchQueue, execute work: @escaping @convention(block) () -> Void) {
        _ = _dwStartWorker { _ = self.wait(); queue.async(execute: work) }
    }
    public func cancel() { stateLock.withLock { cancelled = true } }
    public var isCancelled: Bool { return stateLock.withLock { cancelled } }
}

// ---- DispatchSemaphore -------------------------------------------------

public class DispatchSemaphore: @unchecked Sendable {
    let raw: UnsafeMutableRawPointer?
    public init(value: Int) {
        raw = _dispatchSemaphoreCreate(value)
    }
    deinit { _dispatchRelease(raw) }
    @discardableResult
    public func signal() -> Int { return _dispatchSemaphoreSignal(raw) }
    public func wait() { _ = _dispatchSemaphoreWait(raw, UInt64.max) }
    public func wait(timeout: DispatchTime) -> DispatchTimeoutResult {
        if timeout == .distantFuture { _ = _dispatchSemaphoreWait(raw, UInt64.max); return .success }
        let now = _dispatchTime(0, 0)
        let delta: Int64 = timeout.rawValue > now ? Int64(min(UInt64(Int64.max), timeout.rawValue - now)) : 0
        let when = _dispatchTime(0, delta)
        return _dispatchSemaphoreWait(raw, when) == 0 ? .success : .timedOut
    }
    public func wait(wallTimeout timeout: DispatchWallTime) -> DispatchTimeoutResult {
        if timeout == .distantFuture { _ = _dispatchSemaphoreWait(raw, UInt64.max); return .success }
        let now = _nowWallNs()
        let delta: Int64 = timeout.rawValue > now ? Int64(min(UInt64(Int64.max), timeout.rawValue - now)) : 0
        // dispatch_time is relative to the monotonic clock; wall deadlines are
        // converted to a relative delta for the semaphore wait.
        let when = _dispatchTime(0, delta)
        return _dispatchSemaphoreWait(raw, when) == 0 ? .success : .timedOut
    }
}

// ---- DispatchGroup -----------------------------------------------------

public class DispatchGroup: @unchecked Sendable {
    final class State {
        var count = 0
        let sem = DispatchSemaphore(value: 0)
        var notifyWork: [() -> Void] = []
    }
    let state = State()
    let lock = _DwLock()
    public init() {}
    public func enter() { lock.withLock { state.count += 1 } }
    public func leave() {
        let due: [() -> Void] = lock.withLock {
            state.count -= 1
            if state.count <= 0 {
                _ = state.sem.signal()
                let w = state.notifyWork
                state.notifyWork = []
                return w
            }
            return []
        }
        for work in due { work() }
    }
    public func wait() {
        let hasPending: Bool = lock.withLock { state.count > 0 }
        if !hasPending { return }
        state.sem.wait()
        _ = state.sem.signal()
    }
    public func wait(timeout: DispatchTime) -> DispatchTimeoutResult {
        let hasPending: Bool = lock.withLock { state.count > 0 }
        if !hasPending { return .success }
        return state.sem.wait(timeout: timeout)
    }
    public func wait(wallTimeout timeout: DispatchWallTime) -> DispatchTimeoutResult {
        let hasPending: Bool = lock.withLock { state.count > 0 }
        if !hasPending { return .success }
        return state.sem.wait(wallTimeout: timeout)
    }
    public func notify(qos: DispatchQoS = .unspecified, flags: DispatchWorkItemFlags = [], queue: DispatchQueue, execute work: @escaping @convention(block) () -> Void) {
        let fireNow: Bool = lock.withLock {
            if state.count <= 0 { return true }
            state.notifyWork.append { queue.async(execute: work) }
            return false
        }
        if fireNow { queue.async(execute: work) }
    }
    public func notify(queue: DispatchQueue, work: DispatchWorkItem) {
        notify(queue: queue, execute: { work.perform() })
    }
}

// ---- DispatchQueue -----------------------------------------------------

public class DispatchQueue: @unchecked Sendable {
    public struct Attributes: OptionSet, Sendable {
        public let rawValue: UInt64
        public init(rawValue: UInt64) { self.rawValue = rawValue }
        public static let concurrent = Attributes(rawValue: 1 << 0)
        public static let initiallyInactive = Attributes(rawValue: 1 << 1)
    }
    public enum GlobalQueuePriority: Sendable {
        case high, `default`, low, background
    }
    public enum AutoreleaseFrequency: Sendable {
        case inherit, workItem, never
    }

    public let label: String
    public let attributes: Attributes
    public var qos: DispatchQoS
    public var autoreleaseFrequency: AutoreleaseFrequency = .inherit
    public var target: DispatchQueue? = nil
    static let mainQueue: DispatchQueue = DispatchQueue(label: "com.apple.main-thread")
    static let globalDefault: DispatchQueue = DispatchQueue(label: "com.apple.root.default-qos", attributes: [.concurrent])
    // Lazily-created queue machinery; the main queue and the cooperative
    // global queue never spawn workers.
    lazy var _core: _DwQueueCore? = {
        if self.label == "com.apple.main-thread" || self.label == "com.apple.root.default-qos" { return nil }
        return _DwQueueCore(label: self.label, concurrent: self.attributes.contains(.concurrent))
    }()

    public init(label: String, qos: DispatchQoS = .unspecified, attributes: Attributes = [], autoreleaseFrequency: AutoreleaseFrequency = .inherit, target: DispatchQueue? = nil) {
        self.label = label
        self.qos = qos
        self.attributes = attributes
        self.autoreleaseFrequency = autoreleaseFrequency
        self.target = target
    }

    /// Submit one work item to this queue (real worker threads when available).
    func _submit(_ work: @escaping () -> Void) {
        _dwQueueRegister(self)
        let wrapped: () -> Void = { [weak self] in
            if let q = self { _DwSpecificStore.shared.pushCurrent(q) }
            work()
            _DwSpecificStore.shared.popCurrent()
        }
        guard _dwUseThreads, let core = _core else {
            _dwEnqueue(work: wrapped)
            return
        }
        if core.concurrent {
            // Concurrent: one short-lived thread per work item (a real thread
            // pool per queue is overkill for this facade).
            core.lock.withLock { core.items.append(wrapped) }
            _ = _dwStartWorker {
                if let job = core.pop() { job() }
            }
            return
        }
        // Serial: append and wake/start the dedicated worker.
        let startWorker: Bool = core.lock.withLock {
            core.items.append(wrapped)
            if !core.workerStarted {
                core.workerStarted = true
                return true
            }
            _ = _dwPthreadCondSignal(core.cond)
            return false
        }
        if startWorker {
            _ = _dwStartWorker {
                while true {
                    if let job = core.pop() {
                        job()
                        continue
                    }
                    core.lock.withLock {
                        if core.head < core.items.count { return }
                        // No work: sleep until signalled.
                        _ = _dwPthreadCondWait(core.cond, core.lock.raw)
                    }
                }
            }
        }
    }

    public convenience init(label: String, attributes: Attributes) {
        self.init(label: label, qos: .unspecified, attributes: attributes, autoreleaseFrequency: .inherit, target: nil)
    }

    /// Run all work items whose deadline has passed (cooperative scheduler).
    public static func _dwPump() { _ = _usleep(0) }
    public class var main: DispatchQueue { return mainQueue }
    public class func global(priority: GlobalQueuePriority) -> DispatchQueue { return globalDefault }
    public class func global(qos: DispatchQoS.QoSClass = .default) -> DispatchQueue { return globalDefault }

    public func async(execute work: @escaping @convention(block) () -> Void) {
        _submit { work() }
    }
    public func async(group: DispatchGroup, execute work: @escaping @convention(block) () -> Void) {
        group.enter()
        _submit {
            work()
            group.leave()
        }
    }
    public func async(group: DispatchGroup? = nil, qos: DispatchQoS = .unspecified, flags: DispatchWorkItemFlags = [], execute work: @escaping @convention(block) () -> Void) {
        if let g = group { async(group: g, execute: work) } else { async(execute: work) }
    }
    public func async(execute workItem: DispatchWorkItem) {
        _submit { workItem.perform() }
    }
    public func async(group: DispatchGroup, execute workItem: DispatchWorkItem) {
        async(group: group, execute: { workItem.perform() })
    }
    public func asyncAndWait(execute work: @escaping @convention(block) () -> Void) {
        let sem = DispatchSemaphore(value: 0)
        _dwEnqueue { work(); sem.signal() }
        sem.wait()
    }
    public func asyncAndWait(execute workItem: DispatchWorkItem) {
        asyncAndWait(execute: { workItem.perform() })
    }
    public func sync(execute work: @escaping @convention(block) () -> Void) {
        _dwQueueRegister(self)
        _DwSpecificStore.shared.pushCurrent(self)
        work()
        _DwSpecificStore.shared.popCurrent()
    }
    public func sync(execute workItem: DispatchWorkItem) {
        sync(execute: { workItem.perform() })
    }
    public func sync<T>(execute work: () throws -> T) rethrows -> T {
        _dwQueueRegister(self)
        _DwSpecificStore.shared.pushCurrent(self)
        defer { _DwSpecificStore.shared.popCurrent() }
        return try work()
    }
    public func asyncAfter(deadline: DispatchTime, qos: DispatchQoS = .unspecified, flags: DispatchWorkItemFlags = [], execute work: @escaping @convention(block) () -> Void) {
        var delayNs: UInt64 = 0
        if deadline != .distantFuture {
            let now = _nowUptimeNs()
            delayNs = deadline.rawValue > now ? deadline.rawValue - now : 0
        } else {
            delayNs = UInt64.max / 2
        }
        _dwEnqueueAfter(ns: delayNs) { work() }
    }
    public func asyncAfter(deadline: DispatchTime, execute: DispatchWorkItem) {
        asyncAfter(deadline: deadline, execute: { execute.perform() })
    }
    public func asyncAfter(wallDeadline: DispatchWallTime, qos: DispatchQoS = .unspecified, flags: DispatchWorkItemFlags = [], execute work: @escaping @convention(block) () -> Void) {
        let now = _nowWallNs()
        let delayNs: UInt64 = wallDeadline.rawValue > now ? wallDeadline.rawValue - now : 0
        _dwEnqueueAfter(ns: delayNs) { self._submit { work() } }
    }
    public func asyncAfter(wallDeadline: DispatchWallTime, execute: DispatchWorkItem) {
        asyncAfter(wallDeadline: wallDeadline, execute: { execute.perform() })
    }
    public class func concurrentPerform(iterations: Int, execute work: @Sendable (Int) -> Void) {
        if iterations <= 0 { return }
        for i in 0..<iterations { work(i) }
    }
    public static func getSpecific<T: Sendable>(key: DispatchSpecificKey<T>) -> T? {
        return key.get()
    }
    public func setSpecific<T: Sendable>(key: DispatchSpecificKey<T>, value: T?) {
        _dwQueueRegister(self)
        key.set(queue: self, value)
        key.set(value)
    }
    public func getSpecific<T: Sendable>(key: DispatchSpecificKey<T>) -> T? {
        if let v = _DwSpecificStore.shared.get(queue: self, key: key) { return v as? T }
        return key.get()
    }
    public func suspend() {}
    public func resume() {}
}

public final class DispatchSpecificKey<T: Sendable> {
    var value: T? = nil
    let lock = _DwLock()
    public init() {}
    /// Per-queue lookup first (the queue currently executing on this thread),
    /// then the thread-local value set via setSpecific on a foreign queue.
    func get() -> T? {
        if let q = _DwSpecificStore.shared.currentQueue(), let v = _DwSpecificStore.shared.get(queue: q, key: self) {
            return v as? T
        }
        return lock.withLock { value }
    }
    func set(_ v: T?) { lock.withLock { value = v } }
    func set(queue: AnyObject, _ v: T?) { _DwSpecificStore.shared.set(queue: queue, key: self, value: v) }
}

// ---- DispatchSourceTimer ----------------------------------------------

public protocol DispatchSourceProtocol: AnyObject {
    func setEventHandler(qos: DispatchQoS, flags: DispatchWorkItemFlags, handler: (@convention(block) () -> Void)?)
    func setCancelHandler(qos: DispatchQoS, flags: DispatchWorkItemFlags, handler: (@convention(block) () -> Void)?)
    func setRegistrationHandler(qos: DispatchQoS, flags: DispatchWorkItemFlags, handler: (@convention(block) () -> Void)?)
    func activate()
    func cancel()
    func resume()
    func suspend()
    var handle: UInt { get }
    var mask: UInt { get }
    var data: UInt { get }
    var isCancelled: Bool { get }
}

public class DispatchSourceTimer: DispatchSourceProtocol, @unchecked Sendable {
    public typealias DispatchSourceHandler = @convention(block) () -> Void
    public private(set) var handle: UInt = 0
    public var mask: UInt { return 0 }
    public var data: UInt { return 0 }
    public private(set) var isCancelled = false
    var handler: DispatchSourceHandler? = nil
    var cancelHandler: DispatchSourceHandler? = nil
    var registrationHandler: DispatchSourceHandler? = nil
    var queue: DispatchQueue
    var repeating = false
    var cancelledLock = _DwLock()
    public init(queue: DispatchQueue) {
        self.queue = queue
    }
    public func setEventHandler(qos: DispatchQoS = .unspecified, flags: DispatchWorkItemFlags = [], handler: DispatchSourceHandler?) {
        self.handler = handler
    }
    public func setEventHandler(handler: DispatchWorkItem) {
        self.handler = { handler.perform() }
    }
    public func setCancelHandler(qos: DispatchQoS = .unspecified, flags: DispatchWorkItemFlags = [], handler: DispatchSourceHandler?) {
        self.cancelHandler = handler
    }
    public func setCancelHandler(handler: DispatchWorkItem) { self.cancelHandler = { handler.perform() } }
    public func setRegistrationHandler(qos: DispatchQoS = .unspecified, flags: DispatchWorkItemFlags = [], handler: DispatchSourceHandler?) {
        self.registrationHandler = handler
    }
    public func setRegistrationHandler(handler: DispatchWorkItem) { self.registrationHandler = { handler.perform() } }
    public func activate() {}
    public func resume() {}
    public func suspend() {}
    public func cancel() {
        cancelledLock.withLock {
            if isCancelled { return }
            isCancelled = true
        }
        if let h = cancelHandler { h() }
    }
    /// schedule(deadline:repeating:leeway:) — fires the event handler on the
    /// target queue after `deadline` (one-shot when interval == .never, else
    /// repeating with `interval`).
    public func schedule(deadline: DispatchTime, repeating interval: DispatchTimeInterval = .never, leeway: DispatchTimeInterval = .nanoseconds(0)) {
        schedule(deadline: deadline, repeating: interval == .never ? 0 : interval.nanosecondsValue, leeway: leeway)
    }
    public func schedule(deadline: DispatchTime, repeating interval: Double, leeway: DispatchTimeInterval = .nanoseconds(0)) {
        schedule(deadline: deadline, repeating: DispatchTimeInterval.nanoseconds(Int(interval * 1_000_000_000)), leeway: leeway)
    }
    public func schedule(wallDeadline: DispatchWallTime, repeating interval: DispatchTimeInterval = .never, leeway: DispatchTimeInterval = .nanoseconds(0)) {
        let now = _nowWallNs()
        let n = wallDeadline.rawValue > now ? wallDeadline.rawValue - now : 0
        schedule(deadline: DispatchTime(raw: _nowUptimeNs() &+ n), repeating: interval == .never ? 0 : interval.nanosecondsValue, leeway: leeway)
    }
    public func schedule(wallDeadline: DispatchWallTime, repeating interval: Double, leeway: DispatchTimeInterval = .nanoseconds(0)) {
        schedule(wallDeadline: wallDeadline, repeating: .nanoseconds(Int(interval * 1_000_000_000)), leeway: leeway)
    }
    func schedule(deadline: DispatchTime, repeating intervalNs: Int64, leeway: DispatchTimeInterval) {
        let now = _nowUptimeNs()
        let firstDelay: UInt64 = deadline == .distantFuture ? UInt64.max / 2 : (deadline.rawValue > now ? deadline.rawValue - now : 0)
        repeating = intervalNs > 0
        var fire: (() -> Void)?
        fire = {
            let cancelled: Bool = self.cancelledLock.withLock { self.isCancelled }
            if cancelled { return }
            if let h = self.handler { self.queue.async(execute: h) }
            if intervalNs > 0, let f = fire {
                _dwEnqueueAfter(ns: UInt64(intervalNs)) { f() }
            }
        }
        _dwEnqueueAfter(ns: firstDelay) { fire?() }
    }
}

public enum DispatchSource {
    public static func makeTimerSource(flags: DispatchSourceTimerFlags = [], queue: DispatchQueue? = nil) -> DispatchSourceTimer {
        return DispatchSourceTimer(queue: queue ?? DispatchQueue.global())
    }
    public static func makeTimerSource(flags: DispatchSourceTimerFlags = [], queue: DispatchQueue? = nil, eventHandler: @escaping @convention(block) () -> Void) -> DispatchSourceTimer {
        let t = DispatchSourceTimer(queue: queue ?? DispatchQueue.global())
        t.setEventHandler(handler: eventHandler)
        return t
    }
}

public struct DispatchSourceTimerFlags: OptionSet, Sendable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public static let strict = DispatchSourceTimerFlags(rawValue: 1)
}

// ---- Combine.Scheduler conformances ------------------------------------

extension DispatchQueue: Combine.Scheduler {
    public struct SchedulerTimeType: Strideable, Codable, Hashable, Sendable {
        public var dispatchTime: DispatchTime
        public init(_ time: DispatchTime) { self.dispatchTime = time }
        public init(from decoder: Decoder) throws { self.dispatchTime = DispatchTime(uptimeNanoseconds: try decoder.singleValueContainer().decode(UInt64.self)) }
        public func encode(to encoder: Encoder) throws { var c = encoder.singleValueContainer(); try c.encode(dispatchTime.rawValue) }
        public func distance(to other: SchedulerTimeType) -> Stride {
            let ns = other.dispatchTime.rawValue >= dispatchTime.rawValue ? other.dispatchTime.rawValue - dispatchTime.rawValue : 0
            return Stride(.nanoseconds(Int(min(ns, UInt64(Int.max)))))
        }
        public func advanced(by n: Stride) -> SchedulerTimeType {
            return SchedulerTimeType(DispatchTime(uptimeNanoseconds: dispatchTime.rawValue &+ UInt64(max(0, n.nanoseconds))))
        }
        public func hash(into hasher: inout Hasher) { hasher.combine(dispatchTime.rawValue) }
        public static func < (lhs: SchedulerTimeType, rhs: SchedulerTimeType) -> Bool {
            return lhs.dispatchTime < rhs.dispatchTime
        }
        public struct Stride: SchedulerTimeIntervalConvertible, Comparable, SignedNumeric, ExpressibleByFloatLiteral, Hashable, Codable, Sendable {
            public typealias FloatLiteralType = Double
            public typealias IntegerLiteralType = Int
            public typealias Magnitude = Int
            public var magnitude: Int
            public var nanoseconds: Int64
            public var timeInterval: DispatchTimeInterval { return .nanoseconds(Int(nanoseconds)) }
            public init(_ timeInterval: DispatchTimeInterval) { self.nanoseconds = timeInterval.nanosecondsValue; self.magnitude = Int(min(Int64(Int.max), max(0, nanoseconds))) }
            public init(floatLiteral value: Double) { let ns = Int64(value * 1_000_000_000); self.nanoseconds = ns; self.magnitude = Int(min(Int64(Int.max), max(0, ns))) }
            public init(integerLiteral value: Int) { self.nanoseconds = Int64(value); self.magnitude = abs(value) }
            public init?<T: BinaryInteger>(exactly source: T) { guard let v = Int(exactly: source) else { return nil }; self.init(integerLiteral: v) }
            public static func < (lhs: Stride, rhs: Stride) -> Bool { return lhs.nanoseconds < rhs.nanoseconds }
            public static func * (lhs: Stride, rhs: Stride) -> Stride { return Stride(nanoseconds: lhs.nanoseconds * rhs.nanoseconds) }
            public static func + (lhs: Stride, rhs: Stride) -> Stride { return Stride(nanoseconds: lhs.nanoseconds + rhs.nanoseconds) }
            public static func - (lhs: Stride, rhs: Stride) -> Stride { return Stride(nanoseconds: lhs.nanoseconds - rhs.nanoseconds) }
            public static func += (lhs: inout Stride, rhs: Stride) { lhs.nanoseconds += rhs.nanoseconds; lhs.magnitude = Int(min(Int64(Int.max), max(0, lhs.nanoseconds))) }
            public static func -= (lhs: inout Stride, rhs: Stride) { lhs.nanoseconds -= rhs.nanoseconds; lhs.magnitude = Int(min(Int64(Int.max), max(0, lhs.nanoseconds))) }
            public static func *= (lhs: inout Stride, rhs: Stride) { lhs.nanoseconds *= rhs.nanoseconds; lhs.magnitude = Int(min(Int64(Int.max), max(0, lhs.nanoseconds))) }
            public static func seconds(_ s: Int) -> Stride { return Stride(nanoseconds: Int64(s) * 1_000_000_000) }
            public static func seconds(_ s: Double) -> Stride { return Stride(floatLiteral: s) }
            public static func milliseconds(_ ms: Int) -> Stride { return Stride(nanoseconds: Int64(ms) * 1_000_000) }
            public static func microseconds(_ us: Int) -> Stride { return Stride(nanoseconds: Int64(us) * 1_000) }
            public static func nanoseconds(_ ns: Int) -> Stride { return Stride(nanoseconds: Int64(ns)) }
            public static func == (a: Stride, b: Stride) -> Bool { return a.nanoseconds == b.nanoseconds }
            public func hash(into hasher: inout Hasher) { hasher.combine(nanoseconds) }
            public var hashValue: Int { return nanoseconds.hashValue }
            public init(nanoseconds: Int64) { self.nanoseconds = nanoseconds; self.magnitude = Int(min(Int64(Int.max), max(0, nanoseconds))) }
            public func encode(to encoder: Encoder) throws { var c = encoder.singleValueContainer(); try c.encode(nanoseconds) }
            public init(from decoder: Decoder) throws { let ns = try decoder.singleValueContainer().decode(Int64.self); self.init(nanoseconds: ns) }
        }
    }
    public struct SchedulerOptions: Sendable {
        public var qos: DispatchQoS
        public var flags: DispatchWorkItemFlags
        public var group: DispatchGroup?
        public init(qos: DispatchQoS = .unspecified, flags: DispatchWorkItemFlags = [], group: DispatchGroup? = nil) {
            self.qos = qos; self.flags = flags; self.group = group
        }
    }
    public var minimumTolerance: SchedulerTimeType.Stride { return .nanoseconds(0) }
    public var now: SchedulerTimeType { return SchedulerTimeType(DispatchTime.now()) }
    public func schedule(options: SchedulerOptions?, _ action: @escaping () -> Void) {
        _submit { action() }
    }
    public func schedule(after date: SchedulerTimeType, tolerance: SchedulerTimeType.Stride, options: SchedulerOptions?, _ action: @escaping () -> Void) {
        let now = _nowUptimeNs()
        let delay: UInt64 = date.dispatchTime.rawValue > now ? date.dispatchTime.rawValue - now : 0
        _dwEnqueueAfter(ns: delay) { self._submit { action() } }
    }
    public func schedule(after date: SchedulerTimeType, interval: SchedulerTimeType.Stride, tolerance: SchedulerTimeType.Stride, options: SchedulerOptions?, _ action: @escaping () -> Void) -> any Cancellable {
        let box = _RepeatBox()
        let now = _nowUptimeNs()
        let delay: UInt64 = date.dispatchTime.rawValue > now ? date.dispatchTime.rawValue - now : 0
        let intervalNs = max(1, interval.nanoseconds)
        var fire: (() -> Void)?
        fire = {
            if box.cancelled { return }
            self._submit { action() }
            if !box.cancelled, let f = fire {
                _dwEnqueueAfter(ns: UInt64(max(0, intervalNs))) { f() }
            }
        }
        _dwEnqueueAfter(ns: delay) { fire?() }
        return AnyCancellable { box.cancelled = true }
    }
}

final class _RepeatBox { var cancelled = false }
