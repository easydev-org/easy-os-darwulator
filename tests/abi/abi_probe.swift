// Phase 15 L1 source-portability probe: compiled against our SDK + modules and
// type-checked (and run) against the Apple macOS 26 SDK.  Uses only the API
// surface common to both Foundation implementations.
import Foundation

let d = Date(timeIntervalSince1970: 1000)
print("date=\(Int(d.timeIntervalSince1970)) \(d.addingTimeInterval(2.5).timeIntervalSince1970)")
let u = URL(fileURLWithPath: "/tmp/some/dir/file.txt")
print("url=\(u.path) \(u.lastPathComponent) \(u.pathExtension)")
let data = Data([1, 2, 3, 4, 5])
print("data=\(data.count) \(data.isEmpty)")
var s = "hello"
s += " abi"
print("str=\(s.count) \(s.uppercased()) \(s.hasPrefix("he"))")
let arr = [1, 2, 3].map { $0 * 2 }
print("arr=\(arr) \(arr.reduce(0, +))")
