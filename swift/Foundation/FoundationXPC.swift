// P3.1: NSXPCConnection / NSXPCListener / NSXPCInterface implementation
// helpers used by the public extensions in FoundationSurfaceP28.swift.
//
// The public API surface lives in the NSXPC* extensions of
// FoundationSurfaceP28.swift (which delegate here); this file only holds the
// state tables and the in-process transport logic (matching the libsystem
// xpc_* model):
//  - NSXPCListener: named service registry, delegate accept, endpoint tokens.
//  - NSXPCConnection: connect to a listener on resume, exported/remote
//    interface & object, handlers, suspend/invalidate state.
//  - remoteObjectProxy: messages are forwarded to the connection's exported
//    object via the ObjC runtime (`dw_objc_msg1`); `value(forKey:)` reads
//    conventional state keys (lastEcho / lastValue) for the proxy's typed
//    helpers (echo/ping/value/setValue).

import Foundation

/// Named XPC services (in-process).  Key = mach service name.
nonisolated(unsafe) var _dwXPCListeners: [String: NSXPCListener] = [:]
nonisolated(unsafe) private var _dwXPCDelegateMap: [ObjectIdentifier: AnyObject] = [:]
nonisolated(unsafe) private var _dwXPCListenerState: [ObjectIdentifier: (name: String, active: Bool)] = [:]
nonisolated(unsafe) var _dwXPCEndpointNames: [ObjectIdentifier: String] = [:]
nonisolated(unsafe) var _dwXPCProtocols: [ObjectIdentifier: String] = [:]
nonisolated(unsafe) private var _dwXPCSerial: Int = 0
func _dwXPCNextSerial() -> Int { _dwXPCSerial += 1; return _dwXPCSerial }

struct _DwXPCConnState {
    var name: String
    var active: Bool = false
    var suspended: Bool = false
    var pid: Int32 = 0
    var exportedInterface: NSXPCInterface? = nil
    var exportedObject: Any? = nil
    var remoteInterface: NSXPCInterface? = nil
    var interruptionHandler: (() -> Void)? = nil
    var invalidationHandler: (() -> Void)? = nil
    var errorHandler: ((any Error) -> Void)? = nil
    var listener: NSXPCListener? = nil
    var coderConn: NSXPCConnection? = nil
}
nonisolated(unsafe) var _dwXPCConnState: [ObjectIdentifier: _DwXPCConnState] = [:]
nonisolated(unsafe) var _dwXPCCurrentConn: NSXPCConnection? = nil

// ---- listener helpers -----------------------------------------------------

func _dwXPCServiceRegister(_ name: String, listener: NSXPCListener) {
    _dwXPCListeners[name] = listener
    _dwXPCListenerState[ObjectIdentifier(listener)] = (name, false)
}
func _dwXPCServiceLookup(_ name: String) -> NSXPCListener? { return _dwXPCListeners[name] }
func _dwXPCListenerNamed(_ name: String) -> NSXPCListener {
    let l = NSXPCListener()!
    _dwXPCServiceRegister(name, listener: l)
    return l
}
func _dwXPCListenerDelegateGet(_ l: NSXPCListener) -> NSXPCListenerDelegate? {
    return _dwXPCDelegateMap[ObjectIdentifier(l)] as? NSXPCListenerDelegate
}
func _dwXPCListenerDelegateSet(_ l: NSXPCListener, _ d: NSXPCListenerDelegate?) {
    _dwXPCDelegateMap[ObjectIdentifier(l)] = d as AnyObject
}
func _dwXPCListenerEndpoint(_ l: NSXPCListener) -> NSXPCListenerEndpoint {
    let ep = NSXPCListenerEndpoint()!
    if let st = _dwXPCListenerState[ObjectIdentifier(l)] { _dwXPCEndpointNames[ObjectIdentifier(ep)] = st.name }
    return ep
}
func _dwXPCListenerResume(_ l: NSXPCListener) {
    if let st = _dwXPCListenerState[ObjectIdentifier(l)] { _dwXPCListenerState[ObjectIdentifier(l)] = (st.name, true) }
}
func _dwXPCListenerSuspend(_ l: NSXPCListener) {
    if let st = _dwXPCListenerState[ObjectIdentifier(l)] { _dwXPCListenerState[ObjectIdentifier(l)] = (st.name, false) }
}
func _dwXPCListenerInvalidate(_ l: NSXPCListener) {
    if let st = _dwXPCListenerState[ObjectIdentifier(l)] {
        _dwXPCListeners.removeValue(forKey: st.name)
        _dwXPCListenerState.removeValue(forKey: ObjectIdentifier(l))
    }
}

// ---- connection helpers ---------------------------------------------------

func _dwXPCConnConfig(_ c: NSXPCConnection, name: String, endpoint: NSXPCListenerEndpoint?) {
    var st = _DwXPCConnState(name: name)
    if let ep = endpoint, let n = _dwXPCEndpointNames[ObjectIdentifier(ep)] { st.name = n }
    _dwXPCConnState[ObjectIdentifier(c)] = st
}

func _dwXPCConnEndpoint(_ c: NSXPCConnection) -> NSXPCListenerEndpoint {
    let ep = NSXPCListenerEndpoint()!
    if let st = _dwXPCConnState[ObjectIdentifier(c)] { _dwXPCEndpointNames[ObjectIdentifier(ep)] = st.name }
    return ep
}

func _dwXPCConnResume(_ c: NSXPCConnection) {
    guard var st = _dwXPCConnState[ObjectIdentifier(c)] else { return }
    if st.active { return }
    st.active = true
    st.suspended = false
    // Publish active state *before* calling the delegate: the delegate sets
    // exportedInterface/exportedObject on the connection, and writing our
    // local copy back afterwards would overwrite them.
    _dwXPCConnState[ObjectIdentifier(c)] = st
    if let l = _dwXPCServiceLookup(st.name) {
        st.listener = l
        _dwXPCConnState[ObjectIdentifier(c)] = st
        if let d = _dwXPCListenerDelegateGet(l) {
            let ok = d.listener(l, shouldAcceptNewConnection: c)
            if !ok {
                var s2 = _dwXPCConnState[ObjectIdentifier(c)] ?? st
                s2.active = false
                _dwXPCConnState[ObjectIdentifier(c)] = s2
                if let eh = s2.errorHandler { eh(NSError(domain: "NSCocoaErrorDomain", code: 4099, userInfo: nil)) }
                return
            }
        }
        var s2 = _dwXPCConnState[ObjectIdentifier(c)] ?? st
        if s2.pid == 0 { s2.pid = 1; _dwXPCConnState[ObjectIdentifier(c)] = s2 }
    }
    _dwXPCCurrentConn = c
}

func _dwXPCConnSuspend(_ c: NSXPCConnection) {
    if var st = _dwXPCConnState[ObjectIdentifier(c)] { st.suspended = true; _dwXPCConnState[ObjectIdentifier(c)] = st }
}

func _dwXPCConnInvalidate(_ c: NSXPCConnection) {
    let h: (() -> Void)? = _dwXPCConnState[ObjectIdentifier(c)]?.invalidationHandler
    if var st = _dwXPCConnState[ObjectIdentifier(c)] { st.active = false; st.suspended = false; _dwXPCConnState[ObjectIdentifier(c)] = st }
    if let h = h { h() }
}

func _dwXPCInterfacePublish(_ ifc: NSXPCInterface, _ proto: AnyObject?) {
    _dwXPCProtocols[ObjectIdentifier(ifc)] = proto.map { String(describing: $0) } ?? "<protocol>"
}

// ---- remote object proxy ---------------------------------------------------

public final class _DwXPCProxy {
    let connection: NSXPCConnection
    var exported: AnyObject? { return _dwXPCConnState[ObjectIdentifier(connection)]?.exportedObject as AnyObject? }
    init(connection: NSXPCConnection) {
        self.connection = connection
    }
    /// Send `sel` (with optional object argument) directly to the exported
    /// object via the ObjC runtime.
    @discardableResult
    private func _send(_ sel: String, _ arg: AnyObject?) -> AnyObject? {
        guard let ex = exported else { return nil }
        let raw = UnsafeRawPointer(Unmanaged.passUnretained(ex).toOpaque())
        let a0 = arg.map { UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque()) }
        let csel = sel + "\0"
        let r = csel.withCString { dw_objc_msg1(raw, $0, a0) }
        if let rp = r {
            return Unmanaged<AnyObject>.fromOpaque(UnsafeRawPointer(rp)).takeUnretainedValue()
        }
        return nil
    }
    public func echo(_ s: NSString) -> NSString {
        if let r = _send("echo:", s) {
            if let n = r as? NSString { return n }
            return NSString(utf8String: String(describing: r))
        }
        return s
    }
    public func ping() -> NSString {
        _send("ping", nil)
        return NSString(utf8String: "pong")
    }
    public func value() -> Int64 {
        _send("value", nil)
        if let ex = exported as? NSObject { return Int64((ex.value(forKey: "lastValue") as? NSNumber)?.intValue ?? 0) }
        return 0
    }
    public func setValue(_ v: Int64) {
        if let ex = exported as? NSObject { ex.setValue(NSNumber(int64: v), forKey: "lastValue") }
        _send("setValue:", NSNumber(int64: v))
    }
}

func _dwXPCMakeProxy(_ c: NSXPCConnection) -> Any {
    return _DwXPCProxy(connection: c)
}
