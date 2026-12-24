// P27.1: Foundation value-type Apple-ABI client (compiled unchanged with the
// Apple macOS 26 SDK; the darwulator Foundation exports the same symbols).
import Foundation

func foundationValues() -> Int {
    var n = 0

    // URL / URLComponents
    let url = URL(string: "https://example.com/a/b.txt?x=1")!
    n += url.path.count + url.lastPathComponent.count + url.pathExtension.count
    n += url.absoluteString.count
    n += (url.host ?? "").count
    n += url.appendingPathComponent("c").path.count
    let comps = URLComponents(string: "https://example.com/a?q=2")!
    n += comps.scheme?.count ?? 0
    n += comps.queryItems?.count ?? 0
    n += URL(fileURLWithPath: "/tmp/f.txt").path.count

    // UUID
    let u = UUID()
    n += u.uuidString.count
    let u2 = UUID(uuidString: "12345678-9abc-def0-1234-56789abcdef0")!
    n += u2.uuidString.count
    n += u2.description.count

    // Data (RandomAccessCollection)
    var d = Data([1, 2, 3])
    d.append(4)
    d.append(contentsOf: [5, 6])
    let dcount: Int = d.count
    let first: UInt8 = d[0]
    let last: UInt8 = d[dcount - 1]
    n += dcount + Int(first) + Int(last)
    let d2 = Data(repeating: 7, count: 3)
    n += d2.count
    n += Data("abc".utf8).count
    n += Data().isEmpty ? 0 : 1
    n += (d == Data([1, 2, 3, 4, 5, 6])) ? 1 : 0
    n += d.hashValue & 1
    d.replaceSubrange(0..<2, with: [9])
    n += d.count
    var it = d.makeIterator()
    if let b = it.next() { n += Int(b) }

    // String.Encoding / String.data(using:)
    let enc: String.Encoding = .utf8
    let sd = "hello".data(using: enc, allowLossyConversion: false)!
    n += sd.count
    let back = String(data: sd, encoding: .utf8)!
    n += back.count
    n += String(decoding: sd, as: UTF8.self).count

    // Calendar.Identifier / Component
    let cal = Calendar(identifier: .gregorian)
    n += cal.identifier.debugDescription.count
    n += (cal.component(.year, from: Date(timeIntervalSince1970: 0)) > 1900) ? 1 : 0
    n += cal.firstWeekday

    // Decimal(string:locale:)
    if let dec = Decimal(string: "1.5") {
        n += dec.description.count
    }

    // Date / TimeZone / Locale
    let date = Date(timeIntervalSince1970: 1000)
    n += Int(date.addingTimeInterval(10).timeIntervalSince1970)
    n += TimeZone(identifier: "UTC")?.secondsFromGMT() ?? 0
    n += Locale(identifier: "en_US").identifier.count

    return n
}

@main
struct Main {
    static func main() {
        print("foundation_values_ok=\(foundationValues() > 0)")
    }
}
