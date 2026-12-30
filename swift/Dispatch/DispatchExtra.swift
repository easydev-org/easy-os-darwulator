// =====================================================================
// DispatchExtra — P3.2 async depth: DispatchData, DispatchIO,
// poll-backed read/write dispatch sources, user-data sources, and
// queue-specific context storage (thread-local current queue).
// =====================================================================

import Combine

// ---- POSIX helpers (libsystem shims) -----------------------------------

@_silgen_name("read")
private func _dwPosixRead(_ fd: Int32, _ buf: UnsafeMutableRawPointer?, _ n: Int) -> Int
@_silgen_name("write")
private func _dwPosixWrite(_ fd: Int32, _ buf: UnsafeRawPointer?, _ n: Int) -> Int
@_silgen_name("lseek")
private func _dwPosixLseek(_ fd: Int32, _ off: Int64, _ whence: Int32) -> Int64
@_silgen_name("close")
private func _dwPosixClose(_ fd: Int32) -> Int32
@_silgen_name("poll")
private func _dwPosixPoll(_ fds: UnsafeMutablePointer<_DwPollFd>?, _ nfds: UInt32, _ timeout: Int32) -> Int32

struct _DwPollFd {
    var fd: Int32
    var events: Int16
    var revents: Int16
}
let _dwPollIn: Int16 = 1    // POLLIN
let _dwPollOut: Int16 = 4   // POLLOUT
let _dwPollErr: Int16 = 8   // POLLERR
let _dwPollHup: Int16 = 16  // POLLHUP

// ---- queue-specific context store --------------------------------------

final class _DwSpecificStore {
    let lock = _DwLock()
    var byQueue: [ObjectIdentifier: [ObjectIdentifier: Any]] = [:]
    var current: [UInt: [ObjectIdentifier]] = [:]  // thread -> queue stack
    static let shared = _DwSpecificStore()
    func set(queue: AnyObject, key: AnyObject, value: Any?) {
        lock.withLock {
            let qid = ObjectIdentifier(queue)
            var m = byQueue[qid] ?? [:]
            if let v = value { m[ObjectIdentifier(key)] = v } else { m.removeValue(forKey: ObjectIdentifier(key)) }
            byQueue[qid] = m
        }
    }
    func get(queue: AnyObject, key: AnyObject) -> Any? {
        return lock.withLock { byQueue[ObjectIdentifier(queue)]?[ObjectIdentifier(key)] }
    }
    func pushCurrent(_ queue: AnyObject) {
        let tid = _dwPthreadSelf()
        lock.withLock {
            var st = current[tid] ?? []
            st.append(ObjectIdentifier(queue))
            current[tid] = st
        }
    }
    func popCurrent() {
        let tid = _dwPthreadSelf()
        lock.withLock {
            var st = current[tid] ?? []
            if !st.isEmpty { st.removeLast() }
            current[tid] = st
        }
    }
    func currentQueue() -> AnyObject? {
        let tid = _dwPthreadSelf()
        let qid: ObjectIdentifier? = lock.withLock { current[tid]?.last }
        guard let id = qid else { return nil }
        return lock.withLock { _dwQueueRegistry[id] }
    }
    func lookupCurrent(key: AnyObject) -> Any? {
        let tid = _dwPthreadSelf()
        let qid: ObjectIdentifier? = lock.withLock { current[tid]?.last }
        guard let id = qid else { return nil }
        return lock.withLock { byQueue[id]?[ObjectIdentifier(key)] }
    }
}

nonisolated(unsafe) var _dwQueueRegistry: [ObjectIdentifier: AnyObject] = [:]

func _dwQueueRegister(_ q: AnyObject) {
    _DwSpecificStore.shared.lock.withLock { _dwQueueRegistry[ObjectIdentifier(q)] = q }
}

// ---- DispatchData ------------------------------------------------------

public struct DispatchData: Equatable, @unchecked Sendable {
    public enum Deallocator {
        case free
        case unmap
        case custom((UnsafeMutableRawPointer, Int) -> Void)
    }
    private var bytes: [UInt8]
    public init(bytes: [UInt8]) { self.bytes = bytes }
    public init(bytes: UnsafeRawBufferPointer) {
        self.bytes = Array(bytes)
    }
    public init(bytes: UnsafeRawBufferPointer, deallocator: Deallocator) {
        self.bytes = Array(bytes)
    }
    public init(bytesNoCopy: UnsafeRawBufferPointer, deallocator: Deallocator) {
        self.bytes = Array(bytesNoCopy)
    }
    public init<SourceType: Sequence>(bytes: SourceType) where SourceType.Element == UInt8 {
        self.bytes = Array(bytes)
    }
    public static let empty = DispatchData(bytes: [])
    public var count: Int { return bytes.count }
    public var isEmpty: Bool { return bytes.isEmpty }
    public mutating func append(_ other: DispatchData) { bytes.append(contentsOf: other.bytes) }
    public mutating func append(_ bytes: UnsafeRawBufferPointer) { self.bytes.append(contentsOf: bytes) }
    public mutating func append<SourceType: Sequence>(_ bytes: SourceType) where SourceType.Element == UInt8 {
        self.bytes.append(contentsOf: bytes)
    }
    public func withUnsafeBytes<ResultType>(_ body: (UnsafeRawBufferPointer) throws -> ResultType) rethrows -> ResultType {
        return try bytes.withUnsafeBytes { try body($0) }
    }
    public func copyBytes(to pointer: UnsafeMutableRawPointer?, count: Int) {
        guard let p = pointer, count > 0 else { return }
        bytes.withUnsafeBytes { raw in
            let n = min(count, raw.count)
            if n > 0 { p.copyMemory(from: raw.baseAddress!, byteCount: n) }
        }
    }
    public func copyBytes(to pointer: UnsafeMutablePointer<UInt8>?, from start: Int, count: Int) {
        guard let p = pointer, count > 0 else { return }
        let lo = max(0, min(start, bytes.count))
        let n = min(count, bytes.count - lo)
        for i in 0..<n { p[i] = bytes[lo + i] }
    }
    public func copyBytes(to pointer: UnsafeMutablePointer<UInt8>?, count: Int) {
        copyBytes(to: pointer, from: 0, count: count)
    }
    public func subdata(in range: Range<Int>) -> DispatchData {
        let lo = max(0, min(range.lowerBound, bytes.count))
        let hi = max(lo, min(range.upperBound, bytes.count))
        return DispatchData(bytes: Array(bytes[lo..<hi]))
    }
    public static func == (a: DispatchData, b: DispatchData) -> Bool { return a.bytes == b.bytes }
    public func hash(into hasher: inout Hasher) { hasher.combine(bytes) }
    public init(_ bytes: [UInt8]) { self.bytes = bytes }
    public var rawBytes: [UInt8] { return bytes }
}

// ---- DispatchIO --------------------------------------------------------

public final class DispatchIO: @unchecked Sendable {
    public enum StreamType: Sendable { case stream, random }
    public struct CloseFlags: OptionSet, Sendable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public static let stop = CloseFlags(rawValue: 1)
        public static let drain = CloseFlags(rawValue: 2)
    }
    public let fileDescriptor: Int32
    public let type: StreamType
    let queue: DispatchQueue
    var cleanupHandler: ((Int32) -> Void)?
    var closed = false
    let lock = _DwLock()

    public init(type: StreamType, fileDescriptor: Int32, queue: DispatchQueue, cleanupHandler: ((Int32) -> Void)? = nil) {
        self.type = type
        self.fileDescriptor = fileDescriptor
        self.queue = queue
        self.cleanupHandler = cleanupHandler
    }
    deinit {
        if !closed { _ = _dwPosixClose(fileDescriptor); closed = true }
    }

    public func read(offset: Int64, length: Int, queue: DispatchQueue, ioHandler: @escaping (Bool, DispatchData?, Int32) -> Void) {
        let fd = fileDescriptor
        let random = type == .random
        queue.async {
            if random && offset >= 0 { _ = _dwPosixLseek(fd, offset, 0) }
            var data = [UInt8]()
            var done = false
            var err: Int32 = 0
            let want = max(1, length)
            var buf = [UInt8](repeating: 0, count: want)
            let n = buf.withUnsafeMutableBytes { raw in _dwPosixRead(fd, raw.baseAddress, want) }
            if n < 0 {
                err = 5
                done = true
            } else {
                data.append(contentsOf: buf[0..<n])
                done = n < want
            }
            ioHandler(done, DispatchData(bytes: data), err)
        }
    }

    public func write(offset: Int64, data: DispatchData, queue: DispatchQueue, ioHandler: @escaping (Bool, DispatchData?, Int32) -> Void) {
        let fd = fileDescriptor
        let random = type == .random
        queue.async {
            if random && offset >= 0 { _ = _dwPosixLseek(fd, offset, 0) }
            let raw = data.rawBytes
            let n = raw.withUnsafeBytes { p in _dwPosixWrite(fd, p.baseAddress, raw.count) }
            if n < 0 {
                ioHandler(true, nil, 5)
            } else {
                let leftover = n < raw.count ? DispatchData(bytes: Array(raw[n...])) : DispatchData.empty
                ioHandler(n >= raw.count, leftover, 0)
            }
        }
    }

    public func close(flags: CloseFlags = []) {
        let doClose: Bool = lock.withLock {
            if closed { return false }
            closed = true
            return true
        }
        if doClose {
            _ = _dwPosixClose(fileDescriptor)
            if let h = cleanupHandler { queue.async { h(0) } }
        }
    }
    public func setLimit(lowWater: Int, highWater: Int) {}
}

// ---- poll-backed read / write dispatch sources -------------------------

public class DispatchSourceRead: DispatchSourceProtocol, @unchecked Sendable {
    public private(set) var handle: UInt
    public var mask: UInt { return UInt(_dwPollIn) }
    public var data: UInt { return _dataValue }
    public private(set) var isCancelled = false
    var _dataValue: UInt = 0
    var events: Int16 = _dwPollIn
    let fd: Int32
    let queue: DispatchQueue
    let lock = _DwLock()
    var handler: (@convention(block) () -> Void)? = nil
    var cancelHandler: (@convention(block) () -> Void)? = nil
    var registrationHandler: (@convention(block) () -> Void)? = nil
    var started = false

    init(fd: Int32, queue: DispatchQueue, events: Int16) {
        self.fd = fd
        self.queue = queue
        self.events = events
        self.handle = UInt(bitPattern: Int(fd))
    }
    public func setEventHandler(qos: DispatchQoS = .unspecified, flags: DispatchWorkItemFlags = [], handler: (@convention(block) () -> Void)?) {
        self.handler = handler
    }
    public func setEventHandler(handler: DispatchWorkItem) { self.handler = { handler.perform() } }
    public func setCancelHandler(qos: DispatchQoS = .unspecified, flags: DispatchWorkItemFlags = [], handler: (@convention(block) () -> Void)?) {
        self.cancelHandler = handler
    }
    public func setCancelHandler(handler: DispatchWorkItem) { self.cancelHandler = { handler.perform() } }
    public func setRegistrationHandler(qos: DispatchQoS = .unspecified, flags: DispatchWorkItemFlags = [], handler: (@convention(block) () -> Void)?) {
        self.registrationHandler = handler
    }
    public func setRegistrationHandler(handler: DispatchWorkItem) { self.registrationHandler = { handler.perform() } }
    public func activate() { start() }
    public func resume() { start() }
    public func suspend() {}
    func start() {
        let go: Bool = lock.withLock { if started || isCancelled { return false }; started = true; return true }
        if !go { return }
        if let h = registrationHandler { queue.async(execute: h) }
        _ = _dwStartWorker {
            var pfd = _DwPollFd(fd: self.fd, events: self.events, revents: 0)
            while true {
                let cancelled: Bool = self.lock.withLock { self.isCancelled }
                if cancelled { break }
                pfd.revents = 0
                let rc = _dwPosixPoll(&pfd, 1, 40)
                if rc > 0 && (pfd.revents & (self.events | _dwPollErr | _dwPollHup)) != 0 {
                    // Estimate readable bytes for `.data` (1 when ready).
                    self._dataValue = 1
                    if let h = self.handler { self.queue.async(execute: h) }
                    if (pfd.revents & _dwPollHup) != 0 {
                        // Keep firing once more for EOF, then let the handler cancel.
                    }
                }
            }
        }
    }
    public func cancel() {
        let fire: Bool = lock.withLock {
            if isCancelled { return false }
            isCancelled = true
            return true
        }
        if fire, let h = cancelHandler { queue.async(execute: h) }
    }
}

public final class DispatchSourceWrite: DispatchSourceRead {
    init(fd: Int32, queue: DispatchQueue) { super.init(fd: fd, queue: queue, events: _dwPollOut) }
    public override var mask: UInt { return UInt(_dwPollOut) }
}

public final class DispatchSourceUserDataAdd: DispatchSourceProtocol, @unchecked Sendable {
    public private(set) var handle: UInt = 0
    public var mask: UInt { return 0 }
    public var data: UInt { return lock.withLock { accumulated } }
    public private(set) var isCancelled = false
    let queue: DispatchQueue
    let lock = _DwLock()
    var accumulated: UInt = 0
    var handler: (@convention(block) () -> Void)? = nil
    var cancelHandler: (@convention(block) () -> Void)? = nil
    var registrationHandler: (@convention(block) () -> Void)? = nil
    var pending = false
    init(queue: DispatchQueue) { self.queue = queue }
    public func setEventHandler(qos: DispatchQoS = .unspecified, flags: DispatchWorkItemFlags = [], handler: (@convention(block) () -> Void)?) {
        self.handler = handler
    }
    public func setEventHandler(handler: DispatchWorkItem) { self.handler = { handler.perform() } }
    public func setCancelHandler(qos: DispatchQoS = .unspecified, flags: DispatchWorkItemFlags = [], handler: (@convention(block) () -> Void)?) {
        self.cancelHandler = handler
    }
    public func setCancelHandler(handler: DispatchWorkItem) { self.cancelHandler = { handler.perform() } }
    public func setRegistrationHandler(qos: DispatchQoS = .unspecified, flags: DispatchWorkItemFlags = [], handler: (@convention(block) () -> Void)?) {
        self.registrationHandler = handler
    }
    public func setRegistrationHandler(handler: DispatchWorkItem) { self.registrationHandler = { handler.perform() } }
    public func activate() {}
    public func resume() {}
    public func suspend() {}
    public func add(data: UInt) {
        lock.withLock {
            if isCancelled { return }
            accumulated &+= data
            if pending { return }
            pending = true
        }
        queue.async {
            let fire: (@convention(block) () -> Void)? = self.lock.withLock {
                self.pending = false
                if self.isCancelled { return nil }
                return self.handler
            }
            if let h = fire { h() }
        }
    }
    public func cancel() {
        let fire: Bool = lock.withLock {
            if isCancelled { return false }
            isCancelled = true
            return true
        }
        if fire, let h = cancelHandler { queue.async(execute: h) }
    }
}

public extension DispatchSource {
    static func makeReadSource(fileDescriptor: Int32, queue: DispatchQueue? = nil) -> DispatchSourceRead {
        return DispatchSourceRead(fd: fileDescriptor, queue: queue ?? DispatchQueue.global(), events: _dwPollIn)
    }
    static func makeWriteSource(fileDescriptor: Int32, queue: DispatchQueue? = nil) -> DispatchSourceWrite {
        return DispatchSourceWrite(fd: fileDescriptor, queue: queue ?? DispatchQueue.global())
    }
    static func makeUserDataAddSource(queue: DispatchQueue? = nil) -> DispatchSourceUserDataAdd {
        return DispatchSourceUserDataAdd(queue: queue ?? DispatchQueue.global())
    }
}
