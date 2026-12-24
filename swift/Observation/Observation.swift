// Observation — self-contained reimplementation of the Observation module's
// public surface (Observable, ObservationRegistrar, withObservationTracking and
// the @Observable / @ObservationTracked / @ObservationIgnored macros). The
// macro declarations are expanded by the toolchain's ObservationMacros plugin,
// which emits calls into the registrar implemented below.

public protocol Observable {}

@attached(member, names: named(_$observationRegistrar), named(access), named(withMutation), named(shouldNotifyObservers))
@attached(memberAttribute)
@attached(extension, conformances: Observable)
public macro Observable() = #externalMacro(module: "ObservationMacros", type: "ObservableMacro")

@attached(accessor, names: named(init), named(get), named(set), named(_modify))
@attached(peer, names: prefixed(`_`))
public macro ObservationTracked() = #externalMacro(module: "ObservationMacros", type: "ObservationTrackedMacro")

@attached(accessor)
public macro ObservationIgnored() = #externalMacro(module: "ObservationMacros", type: "ObservationIgnoredMacro")

private struct _ObsKey: Hashable {
    let subject: ObjectIdentifier
    let keyPath: AnyKeyPath
}

private final class _ObsWatcher: @unchecked Sendable {
    let onChange: () -> Void
    let key: _ObsKey
    var fired = false
    init(key: _ObsKey, _ cb: @escaping () -> Void) { self.key = key; self.onChange = cb }
}

private final class _ObsFrame {
    var accessed: Set<_ObsKey> = []
    var onChange: (() -> Void)? = nil
}

private final class _ObservationState: @unchecked Sendable {
    static let shared = _ObservationState()
    var frames: [_ObsFrame] = []
    var watchers: [_ObsKey: [_ObsWatcher]] = [:]
    var mutationDepth = 0
    var pending: [_ObsWatcher] = []
}

public struct ObservationRegistrar: Sendable {
    public init() {}

    public func encode(to encoder: Encoder) {
        _ = encoder
    }

    public init(from decoder: Decoder) throws {
        _ = try decoder.singleValueContainer().decode(Int.self)
    }

    public func access<Subject: Observable, Member>(_ subject: Subject, keyPath: KeyPath<Subject, Member>) {
        let st = _ObservationState.shared
        if let f = st.frames.last {
            f.accessed.insert(_ObsKey(subject: ObjectIdentifier(subject as AnyObject), keyPath: keyPath))
        }
    }

    public func willSet<Subject: Observable, Member>(_ subject: Subject, keyPath: KeyPath<Subject, Member>) {
        let st = _ObservationState.shared
        let key = _ObsKey(subject: ObjectIdentifier(subject as AnyObject), keyPath: keyPath)
        if let list = st.watchers.removeValue(forKey: key) {
            for w in list where !w.fired {
                if st.mutationDepth > 0 { st.pending.append(w) }
                else { w.fired = true; w.onChange() }
            }
        }
        // `withMutation` wraps property setters and will fire the willSet
        // watchers after the mutation completes; also notify watchers that
        // were registered via `withObservationTracking` (they are keyed by the
        // key path and removed above).
    }

    public func didSet<Subject: Observable, Member>(_ subject: Subject, keyPath: KeyPath<Subject, Member>) {
        // Notification happens in willSet (matching Observation's semantics of
        // firing once per mutation before the stored value changes).
    }

    public func withMutation<Subject: Observable, Member, T>(of subject: Subject, keyPath: KeyPath<Subject, Member>, _ mutation: () throws -> T) rethrows -> T {
        let st = _ObservationState.shared
        let key = _ObsKey(subject: ObjectIdentifier(subject as AnyObject), keyPath: keyPath)
        var direct: [_ObsWatcher] = []
        if let list = st.watchers.removeValue(forKey: key) { direct = list }
        st.mutationDepth += 1
        defer {
            st.mutationDepth -= 1
            if st.mutationDepth == 0 {
                let batch = direct + st.pending
                st.pending.removeAll()
                for w in batch where !w.fired {
                    w.fired = true
                    w.onChange()
                }
            }
        }
        return try mutation()
    }
}

extension ObservationRegistrar: Codable {}
extension ObservationRegistrar: Hashable {
    public static func == (lhs: ObservationRegistrar, rhs: ObservationRegistrar) -> Bool { return true }
    public func hash(into hasher: inout Hasher) { hasher.combine(0) }
    public var hashValue: Int { return 0 }
}

/// `Observations` — an `AsyncSequence` built from an async emitting closure
/// (new in macOS 26).  Returned by `Observations.untilFinished` / `init(_:)`.
public struct Observations<Element: Sendable, Failure: Error>: AsyncSequence, Sendable {
    public enum Iteration: Sendable {
        case next(Element)
        case finish
    }

    fileprivate final class State: @unchecked Sendable {
        let step: () async throws -> Iteration?
        init(_ step: @escaping () async throws -> Iteration?) { self.step = step }
    }

    fileprivate let state: State

    public init(_ emit: @escaping @isolated(any) @Sendable () throws(Failure) -> Element) {
        self.state = State { .next(try await emit()) }
    }

    private init(step: @escaping () async throws -> Iteration?) {
        self.state = State(step)
    }

    public static func untilFinished(_ emit: @escaping @isolated(any) @Sendable () throws(Failure) -> Iteration) -> Observations<Element, Failure> {
        return Observations { .some(try await emit()) }
    }

    public struct Iterator: AsyncIteratorProtocol {
        private let state: State
        private var done = false
        fileprivate init(_ state: State) { self.state = state }

        private mutating func nextValue() async throws -> Element? {
            if done { return nil }
            guard let it = try await state.step() else {
                done = true
                return nil
            }
            switch it {
            case .next(let value): return value
            case .finish:
                done = true
                return nil
            }
        }

        public mutating func next(isolation iterationIsolation: isolated (any Actor)? = #isolation) async throws(Failure) -> Element? {
            do { return try await nextValue() } catch { throw error as! Failure }
        }
    }

    public func makeAsyncIterator() -> Iterator { return Iterator(state) }
}

private func _notify<Subject: Observable, Member>(subject: Subject, keyPath: KeyPath<Subject, Member>) {
    let st = _ObservationState.shared
    let key = _ObsKey(subject: ObjectIdentifier(subject as AnyObject), keyPath: keyPath)
    guard let list = st.watchers.removeValue(forKey: key) else { return }
    for w in list where !w.fired {
        if st.mutationDepth > 0 {
            st.pending.append(w)
        } else {
            w.fired = true
            w.onChange()
        }
    }
}

/// Runs `apply`, recording which Observable properties it reads. If any of
/// those properties is later mutated, `onChange` is invoked once.
public func withObservationTracking<T>(_ apply: () -> T, onChange: @autoclosure () -> @Sendable () -> Void) -> T {
    let st = _ObservationState.shared
    let frame = _ObsFrame()
    frame.onChange = onChange()
    st.frames.append(frame)
    let result = apply()
    _ = st.frames.popLast()
    if let cb = frame.onChange {
        for key in frame.accessed {
            let w = _ObsWatcher(key: key, cb)
            st.watchers[key, default: []].append(w)
        }
    }
    return result
}

/// True when an observation tracking frame is active (used by SwiftUI to decide
/// whether a view body is being tracked).
@_cdecl("_dwObservationIsTracking")
public func _dwObservationIsTracking() -> Bool {
    return !_ObservationState.shared.frames.isEmpty
}

/// Number of live watchers (diagnostics for tests).
@_cdecl("_dwObservationWatcherCount")
public func _dwObservationWatcherCount() -> Int {
    return _ObservationState.shared.watchers.values.reduce(0) { $0 + $1.count }
}
