// Corpus app "foundation": macOS-style SwiftUI/AppKit source that must typecheck
// against the Apple SDK and compile+run on darwulator (host and easyos).
import Foundation
import SwiftUI
import Combine
import OSLog
import UniformTypeIdentifiers


struct ContentView: View {
    var body: some View {
        VStack(spacing: 4) {
            Text("Foundation")
            Text("Date \(Int(Date(timeIntervalSince1970: 1714521600).timeIntervalSince1970))")
            Text("URL \(URL(fileURLWithPath: "/tmp/a/b.txt").lastPathComponent)")
        }
        .padding(8)
        .frame(width: 200, height: 90)
        .background(Color(red: 0.15, green: 0.25, blue: 0.35))
    }
}
enum CorpusApp {
    static func checks() -> [String] {
        let s = "Hello, Corpus"
        let data = Data([1, 2, 3, 4])
        let u = URL(fileURLWithPath: "/tmp/dir/file.tar.gz")
        let d = Date(timeIntervalSince1970: 1000).addingTimeInterval(2.5)
        return ["check=foundation", "str=\(s.count) \(s.uppercased())", "data=\(data.count)",
                "url=\(u.lastPathComponent) \(u.pathExtension)", "date=\(d.timeIntervalSince1970)"]
    }
}

