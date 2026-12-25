import Combine

// =====================================================================
// P22 follow-up — Swift-native RunLoop / Timer (Apple Foundation surface)
// with the Combine.Scheduler conformance.
// =====================================================================

@_silgen_name("CFRunLoopRunInMode")
func _dw_cf_runloop(_ mode: UnsafeRawPointer?, _ seconds: Double, _ after: UInt8) -> Int32
@_silgen_name("dispatch_get_global_queue")
func _rlGlobalQueue(_ identifier: Int, _ flags: UInt) -> UnsafeMutableRawPointer?
@_silgen_name("dispatch_async_f")
func _rlDispatchAsyncF(_ q: UnsafeMutableRawPointer?, _ ctx: UnsafeMutableRawPointer?, _ f: @convention(c) (UnsafeMutableRawPointer?) -> Void)
@_silgen_name("dispatch_after_f")
func _rlDispatchAfterF(_ when: UInt64, _ q: UnsafeMutableRawPointer?, _ ctx: UnsafeMutableRawPointer?, _ f: @convention(c) (UnsafeMutableRawPointer?) -> Void)
@_silgen_name("dispatch_time")
func _rlDispatchTime(_ when: UInt64, _ delta: Int64) -> UInt64
let _rlGlobalQueue: UnsafeMutableRawPointer? = _rlGlobalQueue(0, 0)
func _dw_rl_async(_ f: @convention(c) (UnsafeMutableRawPointer?) -> Void, _ ctx: UnsafeMutableRawPointer?) {
    _rlDispatchAsyncF(_rlGlobalQueue, ctx, f)
}
func _dw_rl_after(_ ns: UInt64, _ f: @convention(c) (UnsafeMutableRawPointer?) -> Void, _ ctx: UnsafeMutableRawPointer?) {
    _rlDispatchAfterF(_rlDispatchTime(0, Int64(min(ns, UInt64(Int64.max)))), _rlGlobalQueue, ctx, f)
}

final class _DwRunLoopWork {
    let f: () -> Void
    init(_ f: @escaping () -> Void) { self.f = f }
}

let _dwRunLoopTramp: @convention(c) (UnsafeMutableRawPointer?) -> Void = { p in
    guard let p = p else { return }
    let w = Unmanaged<_DwRunLoopWork>.fromOpaque(p).takeRetainedValue()
    w.f()
}

func _dwRunLoopSchedule(_ work: @escaping () -> Void) {
    let box = Unmanaged.passRetained(_DwRunLoopWork(work)).toOpaque()
    _dw_rl_async(_dwRunLoopTramp, box)
}

func _dwRunLoopScheduleAfter(_ ns: UInt64, _ work: @escaping () -> Void) {
    let box = Unmanaged.passRetained(_DwRunLoopWork(work)).toOpaque()
    _dw_rl_after(ns, _dwRunLoopTramp, box)
}

// ---- RunLoop -----------------------------------------------------------

public final class RunLoop {
    public struct Mode: Hashable, RawRepresentable, Sendable {
        public let rawValue: String
        public init(_ rawValue: String) { self.rawValue = rawValue }
        public init(rawValue: String) { self.rawValue = rawValue }
        public static let `default` = Mode("kCFRunLoopDefaultMode")
        public static let common = Mode("kCFRunLoopCommonModes")
        public static let eventTracking = Mode("NSEventTrackingRunLoopMode")
        public static let modalPanel = Mode("NSModalPanelRunLoopMode")
    }

    private static let _main = RunLoop()
    public static var main: RunLoop { return _main }
    public static var current: RunLoop { return _main }
    public var currentMode: Mode? = .default

    public init() {}

    public func getCFRunLoop() -> CFRunLoop { return CFRunLoop() }
    public func run() { _dw_cf_runloop(nil, 0.05, 0) }
    public func run(mode: Mode, before limitDate: Date) -> Bool {
        let s = limitDate.timeIntervalSinceNow
        if s <= 0 { return false }
        return _dw_cf_runloop(nil, s, 1) == 4
    }
    public func run(until limitDate: Date) {
        let s = limitDate.timeIntervalSinceNow
        if s > 0 { _dw_cf_runloop(nil, s, 0) }
    }
    public func acceptInput(forMode mode: Mode, before limitDate: Date) {}
    public func limitDate(forMode mode: Mode) -> Date? { return nil }
    public func add(_ aPort: NSPort, forMode mode: Mode) {}
    public func remove(_ aPort: NSPort, forMode mode: Mode) {}
    public func perform(_ block: @escaping @Sendable () -> Void) { _dwRunLoopSchedule { block() } }
    public func perform(inModes modes: [Mode], block: @escaping @Sendable () -> Void) { _dwRunLoopSchedule { block() } }
    public func perform(_ aSEL: SEL, target: Any, argument arg: Any?, order: Int, modes: [Mode]) {}
    public func cancelPerform(_ aSEL: SEL, target: Any, argument arg: Any?) {}
    public func cancelPerformSELs(withTarget target: Any) {}
}

// ---- Timer -------------------------------------------------------------

public class Timer: NSObject {
    var fireAt: Date
    var interval: TimeInterval
    var repeats: Bool
    var block: ((Timer) -> Void)?
    public var tolerance: TimeInterval = 0
    public var userInfo: Any? = nil
    public private(set) var isValid: Bool = true
    public var fireDate: Date {
        get { return fireAt }
        set { fireAt = newValue }
    }
    public var timeInterval: TimeInterval { return interval }

    public init(fireAt date: Date, interval ti: TimeInterval, target t: Any, selector s: SEL?, userInfo ui: Any?, repeats rep: Bool) {
        self.fireAt = date
        self.interval = ti
        self.repeats = rep
        self.userInfo = ui
        super.init()
    }
    public convenience init(fireDate date: Date, interval ti: TimeInterval, repeats rep: Bool, block: @escaping @Sendable (Timer) -> Void) {
        self.init(fireAt: date, interval: ti, target: 0 as Any, selector: nil, userInfo: nil, repeats: rep)
        self.block = block
    }
    public convenience init(fire date: Date, interval: TimeInterval, repeats: Bool, block: @escaping @Sendable (Timer) -> Void) {
        self.init(fireDate: date, interval: interval, repeats: repeats, block: block)
    }
    public convenience init(timeInterval interval: TimeInterval, repeats: Bool, block: @escaping @Sendable (Timer) -> Void) {
        self.init(fireDate: Date(timeIntervalSinceNow: interval), interval: interval, repeats: repeats, block: block)
    }
    public convenience init(timeInterval ti: TimeInterval, target aTarget: Any, selector aSEL: SEL, userInfo ui: Any?, repeats yesOrNo: Bool) {
        self.init(fireAt: Date(timeIntervalSinceNow: ti), interval: ti, target: aTarget, selector: aSEL, userInfo: ui, repeats: yesOrNo)
    }

    public class func scheduledTimer(withTimeInterval interval: TimeInterval, repeats: Bool, block: @escaping @Sendable (Timer) -> Void) -> Timer {
        let t = Timer(timeInterval: interval, repeats: repeats, block: block)
        t.fire()
        return t
    }
    public class func scheduledTimer(timeInterval ti: TimeInterval, target aTarget: Any, selector aSEL: SEL, userInfo ui: Any?, repeats yesOrNo: Bool) -> Timer {
        return Timer(timeInterval: ti, target: aTarget, selector: aSEL, userInfo: ui, repeats: yesOrNo)
    }

    public func fire() {
        if !isValid { return }
        block?(self)
        if !repeats { isValid = false }
    }
    public func invalidate() { isValid = false }

    public static func publish(every interval: TimeInterval, tolerance: TimeInterval? = nil, on runLoop: RunLoop, in mode: RunLoop.Mode, options: RunLoop.SchedulerOptions? = nil) -> TimerPublisher {
        return TimerPublisher(interval: interval, runLoop: runLoop, mode: mode, tolerance: tolerance)
    }
}

/// A CFRunLoopRef placeholder for API parity.
public final class CFRunLoop {
    public init() {}
    public static var main: CFRunLoop { return CFRunLoop() }
    public static var current: CFRunLoop { return CFRunLoop() }
}

// ---- Combine.Scheduler conformance -------------------------------------

extension RunLoop: Combine.Scheduler {
    public struct SchedulerOptions: Sendable {
        public init() {}
    }
    public struct SchedulerTimeType: Strideable, Codable, Hashable, Sendable {
        public var date: Date
        public init(_ date: Date) { self.date = date }
        public init(from decoder: Decoder) throws {
            self.date = Date(timeIntervalSinceReferenceDate: try decoder.singleValueContainer().decode(Double.self))
        }
        public func encode(to encoder: Encoder) throws {
            var c = encoder.singleValueContainer()
            try c.encode(date.timeIntervalSinceReferenceDate)
        }
        public func distance(to other: SchedulerTimeType) -> Stride {
            return Stride(other.date.timeIntervalSinceReferenceDate - date.timeIntervalSinceReferenceDate)
        }
        public func advanced(by n: Stride) -> SchedulerTimeType {
            return SchedulerTimeType(date.addingTimeInterval(n.seconds))
        }
        public func hash(into hasher: inout Hasher) { hasher.combine(date.timeIntervalSinceReferenceDate) }
        public static func == (x: SchedulerTimeType, y: SchedulerTimeType) -> Bool { return x.date == y.date }
        public static func < (x: SchedulerTimeType, y: SchedulerTimeType) -> Bool { return x.date < y.date }
        public static func > (lhs: SchedulerTimeType, rhs: SchedulerTimeType) -> Bool { return lhs.date > rhs.date }
        public static func >= (lhs: SchedulerTimeType, rhs: SchedulerTimeType) -> Bool { return lhs.date >= rhs.date }
        public struct Stride: SchedulerTimeIntervalConvertible, Comparable, SignedNumeric, ExpressibleByFloatLiteral, Hashable, Codable, Sendable {
            public typealias FloatLiteralType = Double
            public typealias IntegerLiteralType = Double
            public typealias Magnitude = Int
            public var magnitude: Int
            public var seconds: Double
            public init(_ timeInterval: TimeInterval) { self.seconds = timeInterval; self.magnitude = Int(abs(timeInterval)) }
            public init(floatLiteral value: TimeInterval) { self.seconds = value; self.magnitude = Int(abs(value)) }
            public init(integerLiteral value: TimeInterval) { self.seconds = value; self.magnitude = Int(abs(value)) }
            public init?<T: BinaryInteger>(exactly source: T) { guard let v = Double(exactly: source) else { return nil }; self.seconds = v; self.magnitude = Int(abs(v)) }
            public static func < (lhs: Stride, rhs: Stride) -> Bool { return lhs.seconds < rhs.seconds }
            public static func * (lhs: Stride, rhs: Stride) -> Stride { return Stride(lhs.seconds * rhs.seconds) }
            public static func + (lhs: Stride, rhs: Stride) -> Stride { return Stride(lhs.seconds + rhs.seconds) }
            public static func - (lhs: Stride, rhs: Stride) -> Stride { return Stride(lhs.seconds - rhs.seconds) }
            public static func += (lhs: inout Stride, rhs: Stride) { lhs.seconds += rhs.seconds; lhs.magnitude = Int(abs(lhs.seconds)) }
            public static func -= (lhs: inout Stride, rhs: Stride) { lhs.seconds -= rhs.seconds; lhs.magnitude = Int(abs(lhs.seconds)) }
            public static func *= (lhs: inout Stride, rhs: Stride) { lhs.seconds *= rhs.seconds; lhs.magnitude = Int(abs(lhs.seconds)) }
            public static func seconds(_ s: Int) -> Stride { return Stride(Double(s)) }
            public static func seconds(_ s: Double) -> Stride { return Stride(s) }
            public static func milliseconds(_ ms: Int) -> Stride { return Stride(Double(ms) / 1000.0) }
            public static func microseconds(_ us: Int) -> Stride { return Stride(Double(us) / 1_000_000.0) }
            public static func nanoseconds(_ ns: Int) -> Stride { return Stride(Double(ns) / 1_000_000_000.0) }
            public static func == (a: Stride, b: Stride) -> Bool { return a.seconds == b.seconds }
            public func hash(into hasher: inout Hasher) { hasher.combine(seconds) }
            public var hashValue: Int { return seconds.hashValue }
            public func encode(to encoder: Encoder) throws { var c = encoder.singleValueContainer(); try c.encode(seconds) }
            public init(from decoder: Decoder) throws {
                let v = try decoder.singleValueContainer().decode(Double.self)
                self.seconds = v; self.magnitude = Int(abs(v))
            }
        }
    }
    public var now: SchedulerTimeType { return SchedulerTimeType(Date()) }
    public var minimumTolerance: SchedulerTimeType.Stride { return .seconds(0) }
    public func schedule(options: SchedulerOptions?, _ action: @escaping () -> Void) {
        _dwRunLoopSchedule { action() }
    }
    public func schedule(after date: SchedulerTimeType, tolerance: SchedulerTimeType.Stride, options: SchedulerOptions?, _ action: @escaping () -> Void) {
        let delta = date.date.timeIntervalSinceReferenceDate - Date().timeIntervalSinceReferenceDate
        if delta <= 0 { _dwRunLoopSchedule { action() }; return }
        _dwRunLoopScheduleAfter(UInt64(delta * 1_000_000_000.0)) { action() }
    }
    public func schedule(after date: SchedulerTimeType, interval: SchedulerTimeType.Stride, tolerance: SchedulerTimeType.Stride, options: SchedulerOptions?, _ action: @escaping () -> Void) -> any Cancellable {
        let box = _RunLoopRepeatBox()
        let delta = date.date.timeIntervalSinceReferenceDate - Date().timeIntervalSinceReferenceDate
        let firstNs: UInt64 = delta > 0 ? UInt64(delta * 1_000_000_000.0) : 0
        let intervalNs = UInt64(max(1_000_000.0, interval.seconds * 1_000_000_000.0))
        var fire: (() -> Void)?
        fire = {
            if box.cancelled { return }
            action()
            if !box.cancelled, let f = fire {
                _dwRunLoopScheduleAfter(intervalNs) { f() }
            }
        }
        _dwRunLoopScheduleAfter(firstNs) { fire?() }
        return AnyCancellable { box.cancelled = true }
    }
}

final class _RunLoopRepeatBox { var cancelled = false }

// ---- Timer.TimerPublisher ---------------------------------------------

extension Timer {
    public final class TimerPublisher: Combine.Publisher, Combine.ConnectablePublisher {
        public typealias Output = Date
        public typealias Failure = Never
        public let interval: TimeInterval
        public let runLoop: RunLoop
        public let mode: RunLoop.Mode
        public let tolerance: TimeInterval?
        init(interval: TimeInterval, runLoop: RunLoop, mode: RunLoop.Mode, tolerance: TimeInterval?) {
            self.interval = interval; self.runLoop = runLoop; self.mode = mode; self.tolerance = tolerance
        }
        public convenience init(every interval: TimeInterval, tolerance: TimeInterval? = nil, runLoop: RunLoop, mode: RunLoop.Mode, options: RunLoop.SchedulerOptions? = nil) {
            self.init(interval: interval, runLoop: runLoop, mode: mode, tolerance: tolerance)
        }
        public func receive<S: Subscriber>(subscriber: S) where S.Input == Date, S.Failure == Never {
            let box = _RunLoopRepeatBox()
            subscriber.receive(subscription: _TimerSub(box: box))
            let intervalNs = UInt64(Swift.max(1_000_000.0, interval * 1_000_000_000.0))
            var fire: (() -> Void)?
            fire = {
                if box.cancelled { return }
                _ = subscriber.receive(Date())
                if !box.cancelled, let f = fire {
                    _dwRunLoopScheduleAfter(intervalNs) { f() }
                }
            }
            _dwRunLoopScheduleAfter(intervalNs) { fire?() }
        }
        public func connect() -> any Cancellable {
            let box = _RunLoopRepeatBox()
            let intervalNs = UInt64(Swift.max(1_000_000.0, interval * 1_000_000_000.0))
            var fire: (() -> Void)?
            fire = {
                if box.cancelled { return }
                if let f = fire { _dwRunLoopScheduleAfter(intervalNs) { f() } }
            }
            _dwRunLoopScheduleAfter(intervalNs) { fire?() }
            return AnyCancellable { box.cancelled = true }
        }
    }
}

final class _TimerSub: Subscription {
    let box: _RunLoopRepeatBox
    init(box: _RunLoopRepeatBox) { self.box = box }
    func request(_ demand: Subscribers.Demand) {}
    func cancel() { box.cancelled = true }
}
