// =====================================================================
// Combine schedulers + timing operators (P22 follow-up)
//   Scheduler / SchedulerTimeIntervalConvertible / ImmediateScheduler,
//   Publishers.SubscribeOn / ReceiveOn / Debounce / Throttle / Delay /
//   Timeout / MeasureInterval / Share, plus the Publisher conveniences.
//   Timing operators are driven by a single "combine clock" thread that
//   fires due scheduled blocks in timestamp order (real wall-clock delays).
// =====================================================================

public protocol SchedulerTimeIntervalConvertible {
    static func seconds(_ s: Int) -> Self
    static func seconds(_ s: Double) -> Self
    static func milliseconds(_ ms: Int) -> Self
    static func microseconds(_ us: Int) -> Self
    static func nanoseconds(_ ns: Int) -> Self
}

public protocol Scheduler {
    associatedtype SchedulerTimeType: Strideable where SchedulerTimeType.Stride: SchedulerTimeIntervalConvertible
    associatedtype SchedulerOptions
    var now: SchedulerTimeType { get }
    var minimumTolerance: SchedulerTimeType.Stride { get }
    func schedule(options: SchedulerOptions?, _ action: @escaping () -> Void)
    func schedule(after date: SchedulerTimeType, tolerance: SchedulerTimeType.Stride, options: SchedulerOptions?, _ action: @escaping () -> Void)
    func schedule(after date: SchedulerTimeType, interval: SchedulerTimeType.Stride, tolerance: SchedulerTimeType.Stride, options: SchedulerOptions?, _ action: @escaping () -> Void) -> any Cancellable
}

extension Scheduler {
    public func schedule(_ action: @escaping () -> Void) { schedule(options: nil, action) }
    public func schedule(after date: SchedulerTimeType, _ action: @escaping () -> Void) {
        schedule(after: date, tolerance: minimumTolerance, options: nil, action)
    }
    public func schedule(after date: SchedulerTimeType, tolerance: SchedulerTimeType.Stride, _ action: @escaping () -> Void) {
        schedule(after: date, tolerance: tolerance, options: nil, action)
    }
    public func schedule(after date: SchedulerTimeType, interval: SchedulerTimeType.Stride, _ action: @escaping () -> Void) -> any Cancellable {
        return schedule(after: date, interval: interval, tolerance: minimumTolerance, options: nil, action)
    }
    public func schedule(after date: SchedulerTimeType, interval: SchedulerTimeType.Stride, tolerance: SchedulerTimeType.Stride, _ action: @escaping () -> Void) -> any Cancellable {
        return schedule(after: date, interval: interval, tolerance: tolerance, options: nil, action)
    }
}

public struct ImmediateScheduler: Scheduler {
    public typealias SchedulerOptions = Never
    public struct SchedulerTimeType: Strideable {
        public var nanoseconds: UInt64
        public init() { self.nanoseconds = _dwSchedMono() }
        public func distance(to other: SchedulerTimeType) -> Stride {
            let d = Int64(clamping: other.nanoseconds) - Int64(clamping: nanoseconds)
            return Stride(floatLiteral: Double(d) / 1_000_000_000.0)
        }
        public func advanced(by n: Stride) -> SchedulerTimeType {
            var t = SchedulerTimeType()
            t.nanoseconds = nanoseconds &+ UInt64(max(0, Int64(n.seconds * 1_000_000_000.0)))
            return t
        }
        public struct Stride: ExpressibleByFloatLiteral, Comparable, SignedNumeric, Codable, SchedulerTimeIntervalConvertible {
            public typealias FloatLiteralType = Double
            public typealias IntegerLiteralType = Int
            public typealias Magnitude = Int
            public var magnitude: Int
            public var seconds: Double
            public init(_ value: Int) { self.seconds = Double(value); self.magnitude = abs(value) }
            public init(integerLiteral value: Int) { self.seconds = Double(value); self.magnitude = abs(value) }
            public init(floatLiteral value: Double) { self.seconds = value; self.magnitude = Int(abs(value)) }
            public init?<T: BinaryInteger>(exactly source: T) { guard let v = Int(exactly: source) else { return nil }; self.init(v) }
            public static func < (lhs: Stride, rhs: Stride) -> Bool { return lhs.seconds < rhs.seconds }
            public static func * (lhs: Stride, rhs: Stride) -> Stride { return Stride(floatLiteral: lhs.seconds * rhs.seconds) }
            public static func + (lhs: Stride, rhs: Stride) -> Stride { return Stride(floatLiteral: lhs.seconds + rhs.seconds) }
            public static func - (lhs: Stride, rhs: Stride) -> Stride { return Stride(floatLiteral: lhs.seconds - rhs.seconds) }
            public static func -= (lhs: inout Stride, rhs: Stride) { lhs = lhs - rhs }
            public static func *= (lhs: inout Stride, rhs: Stride) { lhs = lhs * rhs }
            public static func += (lhs: inout Stride, rhs: Stride) { lhs = lhs + rhs }
            public static func seconds(_ s: Int) -> Stride { return Stride(floatLiteral: Double(s)) }
            public static func seconds(_ s: Double) -> Stride { return Stride(floatLiteral: s) }
            public static func milliseconds(_ ms: Int) -> Stride { return Stride(floatLiteral: Double(ms) / 1000.0) }
            public static func microseconds(_ us: Int) -> Stride { return Stride(floatLiteral: Double(us) / 1_000_000.0) }
            public static func nanoseconds(_ ns: Int) -> Stride { return Stride(floatLiteral: Double(ns) / 1_000_000_000.0) }
            public static func == (a: Stride, b: Stride) -> Bool { return a.seconds == b.seconds }
            public func encode(to encoder: Encoder) throws { var c = encoder.singleValueContainer(); try c.encode(seconds) }
            public init(from decoder: Decoder) throws {
                let v = try decoder.singleValueContainer().decode(Double.self)
                self.seconds = v; self.magnitude = Int(abs(v))
            }
        }
    }
    public static let shared = ImmediateScheduler()
    public func schedule(options: SchedulerOptions?, _ action: @escaping () -> Void) { action() }
    public var now: SchedulerTimeType { return SchedulerTimeType() }
    public var minimumTolerance: SchedulerTimeType.Stride { return .seconds(0) }
    public func schedule(after date: SchedulerTimeType, tolerance: SchedulerTimeType.Stride, options: SchedulerOptions?, _ action: @escaping () -> Void) {
        action()
    }
    @discardableResult
    public func schedule(after date: SchedulerTimeType, interval: SchedulerTimeType.Stride, tolerance: SchedulerTimeType.Stride, options: SchedulerOptions?, _ action: @escaping () -> Void) -> Cancellable {
        action()
        return AnyCancellable {}
    }
}

// ---- timing engine -----------------------------------------------------

@_silgen_name("dispatch_get_global_queue")
func _csGetGlobalQueue(_ identifier: Int, _ flags: UInt) -> UnsafeMutableRawPointer?
@_silgen_name("dispatch_after_f")
func _csDispatchAfterF(_ when: UInt64, _ q: UnsafeMutableRawPointer?, _ ctx: UnsafeMutableRawPointer?, _ f: @convention(c) (UnsafeMutableRawPointer?) -> Void)
@_silgen_name("dispatch_async_f")
func _csDispatchAsyncF(_ q: UnsafeMutableRawPointer?, _ ctx: UnsafeMutableRawPointer?, _ f: @convention(c) (UnsafeMutableRawPointer?) -> Void)
@_silgen_name("dispatch_time")
func _csDispatchTime(_ when: UInt64, _ delta: Int64) -> UInt64
@_silgen_name("clock_gettime_nsec_np")
func _csClockNsec(_ clk: UInt32) -> UInt64
@_silgen_name("usleep")
func _csUsleep(_ usec: UInt32) -> Int32
@_silgen_name("pthread_mutex_init")
func _csMutexInit(_ m: UnsafeMutableRawPointer?, _ a: UnsafeRawPointer?) -> Int32
@_silgen_name("pthread_mutex_lock")
func _csMutexLock(_ m: UnsafeMutableRawPointer?) -> Int32
@_silgen_name("pthread_mutex_unlock")
func _csMutexUnlock(_ m: UnsafeMutableRawPointer?) -> Int32
@_silgen_name("pthread_mutex_destroy")
func _csMutexDestroy(_ m: UnsafeMutableRawPointer?) -> Int32

let _csGlobalQueue: UnsafeMutableRawPointer? = _csGetGlobalQueue(0, 0)

func _dwSchedMono() -> UInt64 { return _csClockNsec(8) }
func _dwSchedSleep(_ ns: UInt64) {
    var remain = ns
    while remain > 0 {
        let chunk = min(remain, 500_000_000)
        _ = _csUsleep(UInt32(max(1, chunk / 1000)))
        remain -= chunk
    }
}
func _dwSchedPump() -> UInt64 { _ = _csUsleep(0); return 0 }
func _dwSchedNextMs() -> Int64 { return -1 }

// ---- cooperative timing engine ------------------------------------------
// Combine timing operators share the cooperative dispatch queue: due actions
// are pumped by the main thread from waits/sleeps/RunLoop. This matches the
// real-time behavior on both the host and the easyos guest (no background
// threads are required).
func _combinePump() { _ = _dwSchedPump() }
func _combineSleep(_ ns: UInt64) { _dwSchedSleep(ns) }
func _combineAfter(ns: UInt64, _ work: @escaping () -> Void) {
    let box = Unmanaged.passRetained(_CombineWork(work)).toOpaque()
    let delta = Int64(min(ns, UInt64(Int64.max)))
    _csDispatchAfterF(_csDispatchTime(0, delta), _csGlobalQueue, box, _combineTramp)
}
func _combineAsync(_ work: @escaping () -> Void) {
    let box = Unmanaged.passRetained(_CombineWork(work)).toOpaque()
    _csDispatchAsyncF(_csGlobalQueue, box, _combineTramp)
}
final class _CombineLock {
    let raw: UnsafeMutableRawPointer = UnsafeMutableRawPointer.allocate(byteCount: 64, alignment: 8)
    init() { _ = _csMutexInit(raw, nil) }
    deinit { _ = _csMutexDestroy(raw); raw.deallocate() }
    func withLock<T>(_ body: () -> T) -> T {
        _ = _csMutexLock(raw)
        defer { _ = _csMutexUnlock(raw) }
        return body()
    }
}

final class _CombineWork {
    let f: () -> Void
    init(_ f: @escaping () -> Void) { self.f = f }
}

let _combineTramp: @convention(c) (UnsafeMutableRawPointer?) -> Void = { p in
    guard let p = p else { return }
    let w = Unmanaged<_CombineWork>.fromOpaque(p).takeRetainedValue()
    w.f()
}

/// Kept for API compatibility: pumps the cooperative queue.
func _combineEngineEnqueue(delayNs: UInt64, _ action: @escaping () -> Void) -> AnyCancellable {
    _combineAfter(ns: delayNs, action)
    return AnyCancellable {}
}

// ---- Publishers namespace + scheduler operators -----------------------

public enum Publishers {}

extension Publishers {
    /// Apple-ABI `Publishers.Sequence` (the concrete publisher returned by
    /// `Sequence.publisher` on Apple platforms).
    public struct Sequence<Elements: Swift.Sequence, Failure: Error>: Publisher {
        public typealias Output = Elements.Element
        public let sequence: Elements
        public init(sequence: Elements) { self.sequence = sequence }
        public init(_ elements: Elements) { self.sequence = elements }
        public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            subscriber.receive(subscription: Subscriptions.empty)
            for e in sequence { _ = subscriber.receive(e) }
            subscriber.receive(completion: .finished)
        }
    }
}
extension Publishers.Sequence where Failure == Never {
    public init(sequence: Elements) { self.sequence = sequence }
}

extension Publishers {
    public struct SubscribeOn<Upstream: Publisher, Context: Scheduler>: Publisher {
        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let scheduler: Context
        public let options: Context.SchedulerOptions?
        public init(upstream: Upstream, scheduler: Context, options: Context.SchedulerOptions?) {
            self.upstream = upstream; self.scheduler = scheduler; self.options = options
        }
        public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            let sub = AnySubscriber(subscriber)
            scheduler.schedule(options: options) {
                upstream.receive(subscriber: sub)
            }
        }
    }

    public struct ReceiveOn<Upstream: Publisher, Context: Scheduler>: Publisher {
        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let scheduler: Context
        public let options: Context.SchedulerOptions?
        public init(upstream: Upstream, scheduler: Context, options: Context.SchedulerOptions?) {
            self.upstream = upstream; self.scheduler = scheduler; self.options = options
        }
        public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            let lock = _CombineLock()
            var subscribed = false
            let relay = AnySubscriber<Output, Failure>(
                receiveSubscription: { s in
                    subscriber.receive(subscription: s)
                },
                receiveValue: { v in
                    // Deliver on the scheduler asynchronously; the return demand
                    // is forwarded by the upstream as unlimited.
                    _ = lock
                    self.scheduler.schedule(options: self.options) { _ = subscriber.receive(v) }
                    return .unlimited
                },
                receiveCompletion: { c in
                    if !subscribed { subscribed = true }
                    self.scheduler.schedule(options: self.options) { subscriber.receive(completion: c) }
                })
            upstream.receive(subscriber: relay)
        }
    }

    public struct MeasureInterval<Upstream: Publisher, Context: Scheduler>: Publisher {
        public typealias Output = Context.SchedulerTimeType.Stride
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let scheduler: Context
        public init(upstream: Upstream, scheduler: Context) { self.upstream = upstream; self.scheduler = scheduler }
        public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            var last = scheduler.now
            upstream.receive(subscriber: AnySubscriber<Upstream.Output, Failure>(
                receiveSubscription: { subscriber.receive(subscription: $0) },
                receiveValue: { _ in
                    let now = self.scheduler.now
                    let d = last.distance(to: now)
                    last = now
                    return subscriber.receive(d)
                },
                receiveCompletion: { subscriber.receive(completion: $0) }))
        }
    }

    public struct Debounce<Upstream: Publisher, Context: Scheduler>: Publisher {
        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let dueTime: Context.SchedulerTimeType.Stride
        public let scheduler: Context
        public let options: Context.SchedulerOptions?
        public init(upstream: Upstream, dueTime: Context.SchedulerTimeType.Stride, scheduler: Context, options: Context.SchedulerOptions?) {
            self.upstream = upstream; self.dueTime = dueTime; self.scheduler = scheduler; self.options = options
        }
        public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            let state = _DebounceState<Output, Failure, Context>(subscriber: AnySubscriber(subscriber), dueTime: dueTime, scheduler: scheduler, options: options)
            upstream.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { s in state.upstreamSub = s; subscriber.receive(subscription: state) },
                receiveValue: { v in state.receive(v); return .unlimited },
                receiveCompletion: { c in state.finish(c) }))
        }
    }

    public struct Throttle<Upstream: Publisher, Context: Scheduler>: Publisher {
        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let interval: Context.SchedulerTimeType.Stride
        public let scheduler: Context
        public let latest: Bool
        public init(upstream: Upstream, interval: Context.SchedulerTimeType.Stride, scheduler: Context, latest: Bool) {
            self.upstream = upstream; self.interval = interval; self.scheduler = scheduler; self.latest = latest
        }
        public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            let state = _ThrottleState<Output, Failure, Context>(subscriber: AnySubscriber(subscriber), interval: interval, scheduler: scheduler, latest: latest)
            upstream.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { s in state.upstreamSub = s; subscriber.receive(subscription: state) },
                receiveValue: { v in state.receive(v); return .unlimited },
                receiveCompletion: { c in state.finish(c) }))
        }
    }

    public struct Delay<Upstream: Publisher, Context: Scheduler>: Publisher {
        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let interval: Context.SchedulerTimeType.Stride
        public let tolerance: Context.SchedulerTimeType.Stride
        public let scheduler: Context
        public let options: Context.SchedulerOptions?
        public init(upstream: Upstream, interval: Context.SchedulerTimeType.Stride, tolerance: Context.SchedulerTimeType.Stride, scheduler: Context, options: Context.SchedulerOptions? = nil) {
            self.upstream = upstream; self.interval = interval; self.tolerance = tolerance; self.scheduler = scheduler; self.options = options
        }
        public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            let lock = _CombineLock()
            var completed = false
            upstream.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { subscriber.receive(subscription: $0) },
                receiveValue: { v in
                    self.scheduler.schedule(after: self.scheduler.now.advanced(by: self.interval), tolerance: self.tolerance, options: self.options) {
                        _ = subscriber.receive(v)
                    }
                    return .unlimited
                },
                receiveCompletion: { c in
                    lock.withLock { if completed { return }; completed = true }
                    self.scheduler.schedule(after: self.scheduler.now.advanced(by: self.interval), tolerance: self.tolerance, options: self.options) {
                        subscriber.receive(completion: c)
                    }
                }))
        }
    }

    public struct Timeout<Upstream: Publisher, Context: Scheduler>: Publisher {
        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        public let interval: Context.SchedulerTimeType.Stride
        public let scheduler: Context
        public let options: Context.SchedulerOptions?
        public let customError: (() -> Upstream.Failure)?
        public init(upstream: Upstream, interval: Context.SchedulerTimeType.Stride, scheduler: Context, options: Context.SchedulerOptions?, customError: (() -> Upstream.Failure)?) {
            self.upstream = upstream; self.interval = interval; self.scheduler = scheduler; self.options = options; self.customError = customError
        }
        public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            let state = _TimeoutState<Output, Failure, Context>(subscriber: AnySubscriber(subscriber), interval: interval, scheduler: scheduler, options: options, customError: customError)
            upstream.receive(subscriber: AnySubscriber<Output, Failure>(
                receiveSubscription: { s in state.upstreamSub = s; subscriber.receive(subscription: state); state.resetTimer() },
                receiveValue: { v in state.receive(v); return .unlimited },
                receiveCompletion: { c in state.finish(c) }))
        }
    }

    public final class Share<Upstream: Publisher>: Publisher, Equatable {
        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure
        public let upstream: Upstream
        final class Relay: Subscriber, Subscription {
            typealias Input = Upstream.Output
            typealias Failure = Upstream.Failure
            let lock = _CombineLock()
            var subscribers: [AnySubscriber<Upstream.Output, Upstream.Failure>] = []
            var upstreamSub: Subscription? = nil
            var completed: Subscribers.Completion<Upstream.Failure>? = nil
            var started = false
            func receive(subscription: Subscription) {
                lock.withLock { upstreamSub = subscription }
                // Request only when the first downstream subscriber appears.
            }
            func receive(_ input: Upstream.Output) -> Subscribers.Demand {
                let snap: [AnySubscriber<Upstream.Output, Upstream.Failure>] = lock.withLock { subscribers }
                for s in snap { _ = s.receive(input) }
                return .unlimited
            }
            func receive(completion: Subscribers.Completion<Upstream.Failure>) {
                let snap: [AnySubscriber<Upstream.Output, Upstream.Failure>] = lock.withLock {
                    completed = completion
                    let s = subscribers; subscribers = []; return s
                }
                for s in snap { s.receive(completion: completion) }
            }
            func request(_ demand: Subscribers.Demand) {}
            func cancel() {}
        }
        let relay = Relay()
        public init(upstream: Upstream) { self.upstream = upstream }
        public func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            let any = AnySubscriber(subscriber)
            let startNow: Bool = relay.lock.withLock {
                if let c = relay.completed { any.receive(completion: c); return false }
                relay.subscribers.append(any)
                if !relay.started {
                    relay.started = true
                    return true
                }
                return false
            }
            if startNow {
                upstream.receive(subscriber: relay)
            }
        }
        public static func == (lhs: Share<Upstream>, rhs: Share<Upstream>) -> Bool { return lhs === rhs }
    }
}

final class _DebounceState<Output, Failure: Error, Context: Scheduler>: Subscription {
    let subscriber: AnySubscriber<Output, Failure>
    let dueTime: Context.SchedulerTimeType.Stride
    let scheduler: Context
    let options: Context.SchedulerOptions?
    let lock = _CombineLock()
    var upstreamSub: Subscription? = nil
    var latest: Output? = nil
    var hasValue = false
    var generation: UInt64 = 0
    var cancelled = false
    var completed: Subscribers.Completion<Failure>? = nil
    init(subscriber: AnySubscriber<Output, Failure>, dueTime: Context.SchedulerTimeType.Stride, scheduler: Context, options: Context.SchedulerOptions?) {
        self.subscriber = subscriber; self.dueTime = dueTime; self.scheduler = scheduler; self.options = options
    }
    func request(_ demand: Subscribers.Demand) { upstreamSub?.request(demand) }
    func cancel() {
        lock.withLock { cancelled = true; generation &+= 1 }
        upstreamSub?.cancel()
    }
    func receive(_ v: Output) {
        let gen: UInt64 = lock.withLock {
            latest = v; hasValue = true; generation &+= 1; return generation
        }
        let due = scheduler.now.advanced(by: dueTime)
        scheduler.schedule(after: due, tolerance: scheduler.minimumTolerance, options: options) {
            let fire: Output? = self.lock.withLock {
                if self.cancelled || self.generation != gen || !self.hasValue { return nil }
                self.hasValue = false
                return self.latest
            }
            if let out = fire { _ = self.subscriber.receive(out) }
        }
    }
    func finish(_ c: Subscribers.Completion<Failure>) {
        // Debounce flushes the pending latest value after dueTime before
        // delivering completion.
        let pending: Output? = lock.withLock {
            if cancelled { return nil }
            cancelled = true
            generation &+= 1
            if hasValue && !isFailure(c) { hasValue = false; return latest }
            hasValue = false
            return nil
        }
        let due = scheduler.now.advanced(by: dueTime)
        let sub = subscriber
        scheduler.schedule(after: due, tolerance: scheduler.minimumTolerance, options: options) {
            if let out = pending { _ = sub.receive(out) }
            sub.receive(completion: c)
        }
    }
    private func isFailure(_ c: Subscribers.Completion<Failure>) -> Bool {
        if case .failure = c { return true }
        return false
    }
}

final class _ThrottleState<Output, Failure: Error, Context: Scheduler>: Subscription {
    let subscriber: AnySubscriber<Output, Failure>
    let interval: Context.SchedulerTimeType.Stride
    let scheduler: Context
    let latest: Bool
    let lock = _CombineLock()
    var upstreamSub: Subscription? = nil
    var cancelled = false
    var lastSentAt: Context.SchedulerTimeType? = nil
    var pending: Output? = nil
    var hasPending = false
    var pendingGeneration: UInt64 = 0
    init(subscriber: AnySubscriber<Output, Failure>, interval: Context.SchedulerTimeType.Stride, scheduler: Context, latest: Bool) {
        self.subscriber = subscriber; self.interval = interval; self.scheduler = scheduler; self.latest = latest
    }
    func request(_ demand: Subscribers.Demand) { upstreamSub?.request(demand) }
    func cancel() {
        lock.withLock { cancelled = true }
        upstreamSub?.cancel()
    }
    func receive(_ v: Output) {
        let sendNow: Bool = lock.withLock {
            if cancelled { return false }
            let now = scheduler.now
            if let last = lastSentAt, last.distance(to: now) < interval {
                if latest { pending = v; hasPending = true; pendingGeneration &+= 1 }
                return false
            }
            lastSentAt = now
            return true
        }
        if sendNow {
            _ = subscriber.receive(v)
            return
        }
        if latest {
            let gen = lock.withLock { pendingGeneration }
            let due = scheduler.now.advanced(by: interval)
            scheduler.schedule(after: due, tolerance: scheduler.minimumTolerance, options: nil) {
                let out: Output? = self.lock.withLock {
                    if self.cancelled || self.pendingGeneration != gen || !self.hasPending { return nil }
                    self.hasPending = false
                    self.lastSentAt = self.scheduler.now
                    return self.pending
                }
                if let o = out { _ = self.subscriber.receive(o) }
            }
        }
    }
    func finish(_ c: Subscribers.Completion<Failure>) {
        let already: Bool = lock.withLock { if cancelled { return true }; cancelled = true; return false }
        if already { return }
        subscriber.receive(completion: c)
    }
}

final class _TimeoutState<Output, Failure: Error, Context: Scheduler>: Subscription {
    let subscriber: AnySubscriber<Output, Failure>
    let interval: Context.SchedulerTimeType.Stride
    let scheduler: Context
    let options: Context.SchedulerOptions?
    let customError: (() -> Failure)?
    let lock = _CombineLock()
    var upstreamSub: Subscription? = nil
    var cancelled = false
    var generation: UInt64 = 0
    init(subscriber: AnySubscriber<Output, Failure>, interval: Context.SchedulerTimeType.Stride, scheduler: Context, options: Context.SchedulerOptions?, customError: (() -> Failure)?) {
        self.subscriber = subscriber; self.interval = interval; self.scheduler = scheduler; self.options = options; self.customError = customError
    }
    func request(_ demand: Subscribers.Demand) { upstreamSub?.request(demand) }
    func resetTimer() {
        let gen: UInt64 = lock.withLock { generation &+= 1; return generation }
        let due = scheduler.now.advanced(by: interval)
        scheduler.schedule(after: due, tolerance: scheduler.minimumTolerance, options: options) {
            let fire: Bool = self.lock.withLock {
                if self.cancelled || self.generation != gen { return false }
                self.cancelled = true
                return true
            }
            if !fire { return }
            if let e = self.customError {
                self.subscriber.receive(completion: .failure(e()))
            } else {
                self.subscriber.receive(completion: .finished)
            }
            self.upstreamSub?.cancel()
        }
    }
    func cancel() {
        lock.withLock { cancelled = true; generation &+= 1 }
        upstreamSub?.cancel()
    }
    func receive(_ v: Output) {
        let ok: Bool = lock.withLock { !cancelled }
        if !ok { return }
        _ = subscriber.receive(v)
        resetTimer()
    }
    func finish(_ c: Subscribers.Completion<Failure>) {
        let already: Bool = lock.withLock { if cancelled { return true }; cancelled = true; generation &+= 1; return false }
        if already { return }
        subscriber.receive(completion: c)
    }
}

extension Publisher {
    public func subscribe<S: Scheduler>(on scheduler: S, options: S.SchedulerOptions? = nil) -> Publishers.SubscribeOn<Self, S> {
        return Publishers.SubscribeOn(upstream: self, scheduler: scheduler, options: options)
    }
    public func receive<S: Scheduler>(on scheduler: S, options: S.SchedulerOptions? = nil) -> Publishers.ReceiveOn<Self, S> {
        return Publishers.ReceiveOn(upstream: self, scheduler: scheduler, options: options)
    }
    public func measureInterval<S: Scheduler>(using scheduler: S, options: S.SchedulerOptions? = nil) -> Publishers.MeasureInterval<Self, S> {
        return Publishers.MeasureInterval(upstream: self, scheduler: scheduler)
    }
    public func debounce<S: Scheduler>(for dueTime: S.SchedulerTimeType.Stride, scheduler: S, options: S.SchedulerOptions? = nil) -> Publishers.Debounce<Self, S> {
        return Publishers.Debounce(upstream: self, dueTime: dueTime, scheduler: scheduler, options: options)
    }
    public func throttle<S: Scheduler>(for interval: S.SchedulerTimeType.Stride, scheduler: S, latest: Bool) -> Publishers.Throttle<Self, S> {
        return Publishers.Throttle(upstream: self, interval: interval, scheduler: scheduler, latest: latest)
    }
    public func delay<S: Scheduler>(for interval: S.SchedulerTimeType.Stride, tolerance: S.SchedulerTimeType.Stride? = nil, scheduler: S, options: S.SchedulerOptions? = nil) -> Publishers.Delay<Self, S> {
        return Publishers.Delay(upstream: self, interval: interval, tolerance: tolerance ?? scheduler.minimumTolerance, scheduler: scheduler, options: options)
    }
    public func timeout<S: Scheduler>(_ interval: S.SchedulerTimeType.Stride, scheduler: S, options: S.SchedulerOptions? = nil, customError: (() -> Self.Failure)? = nil) -> Publishers.Timeout<Self, S> {
        return Publishers.Timeout(upstream: self, interval: interval, scheduler: scheduler, options: options, customError: customError)
    }
    public func share() -> Publishers.Share<Self> {
        return Publishers.Share(upstream: self)
    }
}
