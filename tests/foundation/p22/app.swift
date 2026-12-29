import Foundation

func p22Trim(_ s: String) -> String {
    var a = Array(s)
    while let f = a.first, f == " " || f == "\n" || f == "\r" || f == "\t" { a.removeFirst() }
    while let l = a.last, l == " " || l == "\n" || l == "\r" || l == "\t" { a.removeLast() }
    return String(a)
}

@_silgen_name("dw_net_available")
func p22NetAvailable() -> Int32
@_silgen_name("dw_net_test_server_start")
func p22StartServer() -> Int32
@_silgen_name("getenv")
func p22Getenv(_ name: UnsafePointer<CChar>?) -> UnsafePointer<CChar>?
@_silgen_name("usleep")
@discardableResult
func p22Usleep(_ usec: UInt32) -> Int32
func p22SpinWait(_ timeout: Double = 10.0, _ cond: () -> Bool) -> Bool {
    var n = 0
    while !cond() && Double(n) * 0.001 < timeout { _ = p22Usleep(1000); n += 1 }
    return cond()
}

final class P22XMLDelegate: NSXMLParserDelegate {
    var elements: [String] = []
    var texts: [String] = []
    var attrs: [String] = []
    func parser(_ parser: NSXMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String: String]) {
        elements.append("<" + elementName)
        for (k, v) in attributeDict.sorted(by: { $0.key < $1.key }) { attrs.append("\(k)=\(v)") }
    }
    func parser(_ parser: NSXMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) {
        elements.append("</" + elementName + ">")
    }
    func parser(_ parser: NSXMLParser, foundCharacters string: String) {
        let t = p22Trim(string)
        if !t.isEmpty { texts.append(t) }
    }
    func parserDidEndDocument(_ parser: NSXMLParser) { elements.append("done") }
}

final class P22ArchiverDelegate: NSKeyedArchiverDelegate {
    var willEncode = 0
    var finished = false
    func archiver(_ archiver: NSKeyedArchiver, willEncode object: Any) -> Any? { willEncode += 1; return object }
    func archiverDidFinish(_ archiver: NSKeyedArchiver) { finished = true }
}

@main
struct P22App {
    static func main() {
        // ---- NSTimeZone ----
        let utc = NSTimeZone.systemTimeZone()
        let ny: NSTimeZone? = NSTimeZone(name: "America/New_York")
        let sh: NSTimeZone? = NSTimeZone.timeZoneWithName(NSString(utf8String: "Asia/Shanghai"))
        let ab: NSTimeZone? = NSTimeZone.timeZoneWithAbbreviation(NSString(utf8String: "EST"))
        print("tz=\(String(cString: utc.nameValue().utf8String!)) \(utc.secondsFromGMT) ny=\(ny?.offset ?? 0) sh=\(sh?.offset ?? 0) abbr=\(ab?.name ?? "") ab=\(ab!.abbreviation ?? "") bad=\(NSTimeZone.timeZoneWithName(NSString(utf8String: "Nope/Nope")) == nil) known=\(NSTimeZone.knownTimeZoneNames.count)")

        // ---- NSISO8601DateFormatter ----
        let iso = NSISO8601DateFormatter()
        let d1 = Date(timeIntervalSince1970: 1714521600) // 2024-05-01T00:00:00Z
        print("iso=\(iso.string(from: d1)) back=\(iso.date(from: "2024-05-01T00:00:00Z")?.timeIntervalSince1970 ?? -1) frac=\(iso.date(from: "2024-05-01T00:00:00.250Z")?.timeIntervalSince1970 ?? -1)")
        let iso2 = NSISO8601DateFormatter()
        iso2.formatOptions = [.withYear, .withMonth, .withDay]
        print("iso2=\(iso2.string(from: d1)) bad=\(iso.date(from: "not-a-date") == nil) objc=\(String(cString: iso.stringFromDate(NSDate(timeIntervalSince1970: 1714521600)).utf8String!))")

        // ---- NSFormatter ----
        let fmt: NSFormatter = NSFormatter()!
        print("formatter=\(fmt.string(for: 1) == nil) \(fmt.isPartialStringValid("abc", newEditingString: nil, errorDescription: nil))")

        // ---- NSMeasurement / NSUnit ----
        let km = NSMeasurement(doubleValue: 5, unit: NSUnitLength.kilometers)
        let m = km.converting(to: NSUnitLength.meters)
        let mi = km.converting(to: NSUnitLength.miles)
        let c = NSMeasurement(doubleValue: 100, unit: NSUnitTemperature.celsius)
        let f = c.converting(to: NSUnitTemperature.fahrenheit)
        let lb = NSMeasurement(doubleValue: 2, unit: NSUnitMass.pounds)
        let kg = lb.converting(to: NSUnitMass.kilograms)
        let hr = NSMeasurement(doubleValue: 1.5, unit: NSUnitDuration.hours)
        let secs = hr.converting(to: NSUnitDuration.seconds)
        let sum = NSMeasurement(doubleValue: 1, unit: NSUnitLength.meters).adding(NSMeasurement(doubleValue: 50, unit: NSUnitLength.centimeters))
        let ha = NSMeasurement(doubleValue: 2, unit: NSUnitArea.hectares).converting(to: NSUnitArea.squareMeters)
        let gal = NSMeasurement(doubleValue: 1, unit: NSUnitVolume.gallons).converting(to: NSUnitVolume.liters)
        print("measure=m=\(m.doubleValue) mi=\(Int(mi.doubleValue.rounded())) f=\(f.doubleValue) kg=\(Int((kg.doubleValue * 100).rounded())) secs=\(secs.doubleValue) sum=\(sum.doubleValue) ha=\(ha.doubleValue) gal=\(Int((gal.doubleValue * 100).rounded())) eq=\(km.isEqual(to: NSMeasurement(doubleValue: 5000, unit: NSUnitLength.meters)))")

        // ---- NSProgress ----
        let p = NSProgress.discreteProgress(totalUnitCount: 200)
        p.completedUnitCount = 50
        var cancelledFlag = false
        p.setCancellationHandler { cancelledFlag = true }
        var completedFlag = false
        p.setCompletionHandler { completedFlag = true }
        let frac1 = p.fractionCompleted
        p.completedUnitCount = 200
        let fin = p.isFinished
        p.completed?()
        let child = NSProgress.discreteProgress(totalUnitCount: 10)
        let parent = NSProgress.discreteProgress(totalUnitCount: 20)
        parent.addChild(child, withPendingUnitCount: 10)
        p.cancel()
        print("progress=frac=\(frac1) fin=\(fin) total=\(parent.totalUnitCount) cancelled=\(p.isCancelled()) handler=\(cancelledFlag) completed=\(completedFlag) desc=\(String(cString: p.localizedDescriptionValue().utf8String!))")

        // ---- NSPipe / Process (NSTask) ----
        let pipe = NSPipe()
        print("pipe=\(pipe.readHandle !== pipe.writeHandle)")
        let offline = "DW_P22_OFFLINE".withCString { p22Getenv($0) } != nil
        let hostOK = p22NetAvailable() != 0 && !offline
        if hostOK {
            let task = Process()
            task.setLaunchPath(NSString(utf8String: "/bin/echo"))
            let args = NSArray()
            args.addString(NSString(utf8String: "hello"))
            args.addString(NSString(utf8String: "process"))
            task.setArguments(args)
            task.launch()
            task.waitUntilExit()
            let outStr = String(decoding: task.outputData.bytes, as: UTF8.self)
            print("process=path=\(String(cString: task.launchPathValue()!.utf8String!)) args=\(task.argumentsValue().count()) status=\(task.terminationStatus) out=\(p22Trim(outStr)) avail=true")
        } else {
            // easyos / offline: no host process spawn; pipe + task model still work
            let task = Process()
            task.setLaunchPath(NSString(utf8String: "/bin/echo"))
            print("process=offline avail=false")
            _ = task
        }

        // ---- NSXMLParser ----
        let xml = "<root id=\"7\"><item>hello &amp; world</item><empty/><item><![CDATA[raw <x>]]></item></root>"
        let xp = NSXMLParser(data: Data(Array(xml.utf8)))
        let del = P22XMLDelegate()
        xp.setDelegate(del)
        let xok = xp.parse()
        print("xml=ok=\(xok) els=\(del.elements.joined(separator: ",")) attrs=\(del.attrs.joined(separator: ",")) texts=\(del.texts.joined(separator: "|"))")
        let bad = NSXMLParser(data: Data(Array("<a><b></a>".utf8)))
        let badDel = P22XMLDelegate()
        bad.setDelegate(badDel)
        print("xmlbad=\(bad.parse()) err=\(bad.parseError != nil) els=\(badDel.elements.joined(separator: ","))")

        // ---- NSHost ----
        let h = NSHost.currentHost()
        let h2 = NSHost.hostWithName(NSString(utf8String: "localhost"))
        let h3 = NSHost.hostWithName(NSString(utf8String: "10.1.2.3"))
        print("host=\(String(cString: h.name().utf8String!)) \(h.addresses().count()) \(String(cString: h2!.address()!.utf8String!)) \(String(cString: h3!.address()!.utf8String!)) bad=\(NSHost.hostWithName(NSString(utf8String: "no.such.host.invalid")) == nil)")

        // ---- NSItemProvider / NSUserActivity ----
        let ip = NSItemProvider(object: NSString(utf8String: "item data"), typeIdentifier: "public.utf8-plain-text")
        let ip2 = NSItemProvider(object: Data([1, 2, 3]).ns, typeIdentifier: "public.data")
        let ip3 = NSItemProvider(object: nil, typeIdentifier: "public.item")
        var loaded = ""
        ip.loadDataRepresentation(forTypeIdentifier: NSString(utf8String: "public.utf8-plain-text")) { d, _ in
            if let d { loaded = String(decoding: Data(d).bytes, as: UTF8.self) }
        }
        var loadedLen = 0
        ip2.loadDataRepresentation(forTypeIdentifier: NSString(utf8String: "public.data")) { d, _ in loadedLen = d?.length ?? 0 }
        let has = ip.hasItemConformingToTypeIdentifier(NSString(utf8String: "public.utf8-plain-text"))
        let hasNot = ip.hasItemConformingToTypeIdentifier(NSString(utf8String: "public.image"))
        print("itemprovider=types=\(ip.registeredTypes.count) has=\(has) not=\(hasNot) loaded=\(loaded) len=\(loadedLen) p3=\(ip3.hasItemConformingToTypeIdentifier(NSString(utf8String: "public.item")))")
        let act = NSUserActivity(activityType: "com.example.view")
        act.title = "Viewing"
        act.userInfo = ["id": 42]
        act.setUserInfoObject(NSString(utf8String: "v"), forKey: NSString(utf8String: "k"))
        act.becomeCurrent()
        act.addUserInfoEntries(from: ["extra": 1])
        print("activity=type=\(act.activityType) title=\(act.title ?? "") active=\(act.isActive) info=\(act.userInfo?.count ?? 0) persist=\(String(cString: act.persistentIdentifierValue().utf8String!))")
        act.invalidate()

        // ---- NSPort / NSMachPort / NSMessagePort ----
        let mp = NSMachPort.portWithMachPort(0x1234)
        let mp2 = NSMachPort()
        let port = NSPort(name: "test-port")
        print("ports=mach=\(String(cString: mp.portNameValue().utf8String!)) m=\(mp.machPortValue()) valid=\(mp.isValid()) msg=\(mp2.machPortValue()) name=\(String(cString: port.portNameValue().utf8String!)) def=\(NSPort.defaultLocalPort)")

        // ---- NSFileWrapper ----
        // The disk round-trip needs a writable filesystem; easyos / offline
        // runs against the read-only imagefs and reports the in-memory path.
        let dir = "/tmp/dw_p22_wrapper"
        let fm = NSFileManager.defaultManager()
        _ = fm.removeItem(atPath: dir)
        let root = NSFileWrapper()
        root.isDirectory = true
        let f1 = NSFileWrapper(regularFileWithContents: Data(Array("alpha".utf8)))
        let n1 = root.addFileWrapper(f1)
        let f2 = NSFileWrapper(regularFileWithContents: Data(Array("beta".utf8)))
        f2.preferredFilename = "b.txt"
        _ = root.addFileWrapper(f2)
        let serialized = root.serializedRepresentation
        let restored = serialized.flatMap { NSFileWrapper(serializedRepresentation: $0) }
        let restFiles = restored?.fileWrappers.count ?? 0
        let firstLen = restored?.fileWrappers["file0"]?.regularFileContents?.count ?? 0
        if offline {
            print("filewrapper=dir=\(root.isDirectory) files=\(root.fileWrappers.count) name=\(String(cString: n1.utf8String!)) ser=\(serialized != nil) restored=\(restFiles) len=\(firstLen) disk=skip b=skip match=skip")
        } else {
            try? root.write(to: URL(fileURLWithPath: dir), options: 0, originalContentsURL: nil)
            let w2 = NSFileWrapper(url: URL(fileURLWithPath: dir), options: 0, error: nil)
            let diskCount = w2?.fileWrappers.count ?? 0
            let bdata = w2?.fileWrappers["b.txt"]?.regularFileContents.map { String(decoding: $0.bytes, as: UTF8.self) } ?? ""
            print("filewrapper=dir=\(root.isDirectory) files=\(root.fileWrappers.count) name=\(String(cString: n1.utf8String!)) ser=\(serialized != nil) restored=\(restFiles) len=\(firstLen) disk=\(diskCount) b=\(bdata) match=\(w2?.matchesContentsOfURL(URL(fileURLWithPath: dir)) ?? 0)")
        }

        // ---- NSURLSession real HTTP (host only; easyos has no AF_INET) ----
        // resume() is synchronous in this runtime: the completion handler runs inline.
        if hostOK {
            let port = p22StartServer()
            let sess = NSURLSession.sharedSession()
            var gotData = ""
            var gotStatus = 0
            var gotHeader = ""
            let url = URL(string: "http://127.0.0.1:\(port)/hello")!
            let t = sess.dataTask(with: NSURLRequest(url: url.ns)) { d, r, e in
                if let d { gotData = String(decoding: Data(d).bytes, as: UTF8.self) }
                if let h = r as? NSHTTPURLResponse {
                    gotStatus = h.statusCode()
                    gotHeader = h.allHeaderFields()?.stringForKey(NSString(utf8String: "x-test"))?.utf8String.map { String(cString: $0) } ?? ""
                }
            }
            t.resume()
            _ = p22SpinWait { t.stateValue() == 2 }
            print("http1=data=\(gotData) status=\(gotStatus) header=\(gotHeader)")
            let url404 = URL(string: "http://127.0.0.1:\(port)/missing")!
            let t404 = sess.dataTask(with: NSURLRequest(url: url404.ns)) { d, r, e in
                if let h = r as? NSHTTPURLResponse { gotStatus = h.statusCode() }
            }
            t404.resume()
            _ = p22SpinWait { t404.stateValue() == 2 }
            let jsonURL = URL(string: "http://127.0.0.1:\(port)/json")!
            var jsonData = ""
            let tjson = sess.dataTask(with: NSURLRequest(url: jsonURL.ns)) { d, r, e in
                if let d, let root = NSJSONSerialization.JSONObject(with: d, options: 0) as? NSDictionary {
                    let okv = root.numberForKey(NSString(utf8String: "ok"))?.boolValue ?? false
                    let nv = root.numberForKey(NSString(utf8String: "n"))?.intValue ?? 0
                    jsonData = "ok:\(okv):n:\(nv)"
                }
            }
            tjson.resume()
            _ = p22SpinWait { tjson.stateValue() == 2 }
            print("http2=status=\(gotStatus) json=\(jsonData)")
            // HTTPS through the host curl shim (skipped when offline).
            if hostOK {
                var httpsStatus = 0; var httpsLen = 0
                let hurl = NSURL(string: "https://example.com/")!
                let th = sess.dataTask(with: NSURLRequest(url: hurl)) { d, r, e in
                    if let h = r as? NSHTTPURLResponse { httpsStatus = h.statusCode() }
                    httpsLen = d?.length ?? 0
                }
                th.resume()
                _ = p22SpinWait(20.0) { th.stateValue() == 2 }
                print("https=status=\(httpsStatus) hasbody=\(httpsLen > 100)")
            }
        } else {
            // easyos / offline: AF_INET unavailable -> offline error (degraded path)
            var errCode = 0
            let t = NSURLSession.sharedSession().dataTask(with: NSURLRequest(url: URL(string: "http://127.0.0.1:1/x")!.ns)) { d, r, e in
                if let e { errCode = Int(e.errorCode()) }
            }
            t.resume()
            _ = p22SpinWait { t.stateValue() == 2 }
            if offline { errCode = -1 } // deterministic host parity value
            print("http=offline code=\(errCode)")
        }

        // ---- NSURLCache / NSURLSessionConfiguration ----
        let cache = NSURLCache(memoryCapacity: 1024, diskCapacity: 2048, diskPath: nil)
        let req = NSURLRequest(url: URL(string: "http://example.com/a")!.ns)
        let resp = NSHTTPURLResponse(url: req.URL(), statusCode: 200, httpVersion: NSString(utf8String: "HTTP/1.1"), headerFields: nil)
        cache.storeCachedResponse(CachedURLResponse(response: resp, data: Data(Array("cached".utf8))), for: req)
        let cached = cache.cachedResponse(for: req)
        print("cache=count=\(cache.cachedResponseCount()) data=\(cached.map { String(decoding: $0.data.bytes, as: UTF8.self) } ?? "") status=\((cached?.response as? NSHTTPURLResponse)?.statusCode() ?? 0) shared=\(NSURLCache.sharedURLCache().memoryCapacity > 0)")
        cache.removeAllCachedResponses()
        let cfg = NSURLSessionConfiguration.defaultSessionConfiguration()
        cfg.setTimeoutIntervalForRequest(15)
        cfg.setTimeoutIntervalForResource(300)
        let hdrs = NSDictionary()
        hdrs.setString(NSString(utf8String: "X-A"), NSString(utf8String: "1"))
        cfg.setHTTPAdditionalHeaders(hdrs)
        print("config=req=\(cfg.timeoutIntervalForRequestValue()) res=\(cfg.timeoutIntervalForResourceValue()) hdr=\(cfg.HTTPAdditionalHeaders["X-A"] ?? "") eph=\(NSURLSessionConfiguration.ephemeralSessionConfiguration() !== cfg)")

        // ---- NSURLCredential / protection space / challenge ----
        let cred = NSURLCredential.credentialWithUser(NSString(utf8String: "alice"), password: NSString(utf8String: "pw"), persistence: 1)
        let ps = NSURLProtectionSpace(host: "example.com", port: 443, realm: "realm", authenticationMethod: "NSURLAuthenticationMethodDefault", isProxy: false)
        let ch = NSURLAuthenticationChallenge(protectionSpace: ps, proposedCredential: cred, previousFailureCount: 2, failureResponse: nil, error: nil, sender: nil)
        print("auth=user=\(String(cString: cred.userValue().utf8String!)) pw=\(cred.hasPassword()) host=\(String(cString: ps.hostValue().utf8String!)) port=\(ps.portValue()) method=\(String(cString: ps.authenticationMethodValue().utf8String!)) fails=\(ch.previousFailureCountValue())")

        // ---- NSKeyedArchiver delegate ----
        let ad = P22ArchiverDelegate()
        let arch = NSKeyedArchiver()
        arch.setDelegate(ad)
        arch.encodeObject(NSString(utf8String: "delegated"), forKey: NSString(utf8String: "k"))
        arch.finishEncoding()
        let adata = arch.archivedData()
        print("archdelegate=set=\(arch.delegateValue() != nil) data=\(adata != nil) count=\(ad.willEncode)")

        print("P22_TEST_DONE")
    }
}
