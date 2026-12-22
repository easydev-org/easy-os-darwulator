import Foundation
@_silgen_name("strdup")
func dw_strdup(_ s: UnsafePointer<CChar>) -> UnsafeMutablePointer<CChar>?

@main
struct App {
    static func main() {
        // URLComponents
        if let c = URLComponents(string: "https://user:pw@example.com:8443/a/b?x=1&y=2#frag") {
            print("urlc=\(c.scheme ?? "") \(c.user ?? "") \(c.password ?? "") \(c.host ?? "") \(c.port ?? 0) \(c.path) \(c.query ?? "") \(c.fragment ?? "")")
            let c2 = URLComponents(string: "http://localhost:8080/hello?a=b")
            print("urlc2=\(c2?.string ?? "nil") scheme=\(c2?.scheme ?? "nil") path=\(c2?.path ?? "nil")")
            var c3 = URLComponents()
            c3.scheme = "file"
            c3.path = "/tmp/x"
            c3.fragment = "top"
            print("urlc3=\(c3.string ?? "nil")")
        } else { print("urlc=nil") }
        print("urlbad=\(URLComponents(string: "not a url") == nil)")

        // Calendar / TimeZone / Locale
        var cal = Calendar(identifier: "gregorian")
        cal.timeZone = TimeZone(secondsFromGMT: 0)
        let d = Date(timeIntervalSince1970: 0)
        let comps = cal.dateComponents([.year, .month, .day, .hour, .minute, .second, .weekday], from: d)
        print("cal=\(comps.year ?? 0)-\(comps.month ?? 0)-\(comps.day ?? 0) \(comps.hour ?? 0):\(comps.minute ?? 0):\(comps.second ?? 0) wd=\(comps.weekday ?? 0)")
        let d0 = cal.date(from: comps)!
        print("calround=\(d0.timeIntervalSince1970)")
        print("cal2024=\(cal.dateComponents([.year, .month, .day, .weekday], from: Date(timeIntervalSince1970: 1714521600)).year ?? 0) \(cal.dateComponents([.month, .day], from: Date(timeIntervalSince1970: 1714521600)).month ?? 0)-\(cal.dateComponents([.day], from: Date(timeIntervalSince1970: 1714521600)).day ?? 0)")
        let tz = TimeZone(identifier: "Asia/Shanghai")!
        print("tz=\(tz.identifier) \(tz.secondsFromGMT) gmt=\(TimeZone.gmt.identifier)")
        let loc = Locale(identifier: "en_US")
        print("loc=\(loc.identifier) \(loc.languageCode ?? "") \(loc.regionCode ?? "")")
        print("loc2=\(Locale(identifier: "zh-Hans-CN").languageCode ?? "") \(Locale(identifier: "zh-Hans-CN").regionCode ?? "")")

        // Date.FormatStyle
        let fmt = Date.FormatStyle(date: .numeric, time: .short)
        print("fmtstyle=\(d.formatted(fmt))")
        let iso = Date.FormatStyle(date: .iso8601, time: .short)
        print("iso=\(Date(timeIntervalSince1970: 1714521600).formatted(iso))")
        let long = Date.FormatStyle(date: .long, time: .none)
        print("long=\(Date(timeIntervalSince1970: 1714521600).formatted(long))")
        let isof = ISO8601DateFormatter()
        print("isof=\(isof.string(from: d)) back=\(isof.date(from: NSString(utf8String: "1970-01-01T00:00:00Z"))?.timeIntervalSince1970 ?? -1)")

        // NSStream / NSInputStream / NSOutputStream
        let os = NSOutputStream.outputStreamToMemory()
        os.open()
        var bytes: [UInt8] = [65, 66, 67, 68]
        let w = bytes.withUnsafeBufferPointer { os.writeBytes($0.baseAddress, length: $0.count) }
        let written = os.propertyForKey(NSString(utf8String: "NSStreamData")) as! NSMutableData
        let isx = NSInputStream.inputStreamWithData(written)
        isx.open()
        var buf = [UInt8](repeating: 0, count: 2)
        let n1 = buf.withUnsafeMutableBufferPointer { isx.readInto($0.baseAddress, maxLength: 2) }
        let s1 = String(decoding: buf, as: UTF8.self)
        var buf2 = [UInt8](repeating: 0, count: 10)
        let n2 = buf2.withUnsafeMutableBufferPointer { isx.readInto($0.baseAddress, maxLength: 10) }
        let s2 = String(decoding: buf2[0..<Int(n2)], as: UTF8.self)
        print("stream=\(w) \(s1) \(s2) avail=\(isx.hasBytesAvailable()) status=\(os.streamStatus())")
        let tmpPath = "/tmp/dw_stream_file.txt"
        _ = NSString(utf8String: "stream file").writeToFile(UnsafePointer(dw_strdup(tmpPath)!))
        let ifs = NSInputStream.inputStreamWithFileAtPath(UnsafePointer(dw_strdup(tmpPath)!))
        ifs?.open()
        var fb = [UInt8](repeating: 0, count: 32)
        let fn = fb.withUnsafeMutableBufferPointer { ifs!.readInto($0.baseAddress, maxLength: 32) }
        print("streamfile=\(ifs != nil) \(String(decoding: fb[0..<Int(fn)], as: UTF8.self))")
    }
}
