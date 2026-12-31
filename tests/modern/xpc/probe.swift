// P3.1 XPC gate: NSXPCListener / NSXPCConnection / NSXPCInterface behaviour on
// the in-process transport — named listener + delegate accept, connection
// resume/invalidate with handlers, exported object + remoteObjectProxy, and
// anonymous listener endpoints.
import Foundation

final class EchoService: NSObject {
    var lastValue: Int64 = 0
    var lastEcho: NSString? = nil
    @objc func echo(_ s: NSString) -> NSString {
        let out = NSString(utf8String: "echo:" + String(cString: s.utf8String!))
        lastEcho = out
        return out
    }
    @objc func ping() -> NSString { return NSString(utf8String: "pong") }
    @objc func value() -> Int64 { lastValue }
    @objc func setValue(_ v: Int64) { lastValue = v }
}

final class SvcDelegate: NSObject, NSXPCListenerDelegate {
    var accepted = 0
    var lastConnection: NSXPCConnection? = nil
    var reject = false
    func listener(_ listener: NSXPCListener, shouldAcceptNewConnection newConnection: NSXPCConnection) -> Bool {
        if reject { return false }
        accepted += 1
        lastConnection = newConnection
        let svc = EchoService()
        newConnection.exportedInterface = NSXPCInterface(with: nil)
        newConnection.exportedObject = svc
        return true
    }
}

@main
struct XPCProbe {
    static func main() {
        // ---- listener + connection + delegate accept + exported object ----
        let listener = NSXPCListener(machServiceName: "com.example.dw.xpc")
        let del = SvcDelegate()!
        listener.delegate = del
        listener.resume()

        let conn = NSXPCConnection(machServiceName: "com.example.dw.xpc", options: [])
        conn.remoteObjectInterface = NSXPCInterface(with: nil)
        var invalidated = 0
        conn.invalidationHandler = { invalidated += 1 }
        conn.resume()
        let proxy = conn.remoteObjectProxy as! _DwXPCProxy
        let svc = conn.exportedObject as! EchoService
        let echo = proxy.echo(NSString(utf8String: "hi"))
        let pong = proxy.ping()
        let pongStr = pong.utf8String.map { String(cString: $0) } ?? ""
        proxy.setValue(77)
        _ = svc
        let echoStr = echo.utf8String.map { String(cString: $0) } ?? ""
        print("listener=accepted=\(del.accepted) connected=\(del.lastConnection === conn) name=\(conn.serviceName ?? "nil") pid=\(conn.processIdentifier)")
        print("proxy=echo=\(echoStr) ping=\(pongStr) setvalue=\(proxy.value())")

        conn.invalidate()
        print("invalidate=called=\(invalidated) stillActive=\(del.lastConnection === conn)")

        // ---- rejected connection (delegate returns false) ----
        let l2 = NSXPCListener(machServiceName: "com.example.dw.reject")
        let d2 = SvcDelegate()!; d2.reject = true
        l2.delegate = d2
        l2.resume()
        let c2 = NSXPCConnection(machServiceName: "com.example.dw.reject", options: [])
        var errCount = 0
        _ = c2.remoteObjectProxyWithErrorHandler { _ in errCount += 1 }
        c2.resume()
        print("reject=accepted=\(d2.accepted) errored=\(errCount)")

        // ---- anonymous listener endpoint ----
        let anon = NSXPCListener.anonymous()
        let d3 = SvcDelegate()!
        anon.delegate = d3
        anon.resume()
        let ep = anon.endpoint
        let c3 = NSXPCConnection(listenerEndpoint: ep)
        c3.resume()
        print("anon=accepted=\(d3.accepted) namePrefix=\(c3.serviceName?.hasPrefix("anonymous-") ?? false)")

        // ---- interface bookkeeping + suspend/invalidate lifecycle ----
        let ifc = NSXPCInterface(with: "EchoProtocol" as AnyObject)
        let c4 = NSXPCConnection(serviceName: "com.example.dw.none")
        c4.remoteObjectInterface = ifc
        c4.suspend()
        c4.resume()
        print("iface=set=\(c4.remoteObjectInterface === ifc) proto=\(ifc.interfaceProtocolName ?? "nil")")
        listener.invalidate()
        anon.invalidate()
        l2.invalidate()
        print("XPC_PROBE_DONE")
    }
}
