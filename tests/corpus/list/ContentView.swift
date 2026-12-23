// Corpus app "list": macOS-style SwiftUI/AppKit source that must typecheck
// against the Apple SDK and compile+run on darwulator (host and easyos).
import Foundation
import SwiftUI
import Combine
import OSLog
import UniformTypeIdentifiers


struct ContentView: View {
    var body: some View {
        List {
            ForEach(0..<5) { i in
                Text("Row \(i)")
            }
            Section {
                Text("Footer row")
            } header: {
                Text("Header")
            }
        }
        .frame(width: 180, height: 160)
    }
}
enum CorpusApp {
    static func checks() -> [String] { return ["check=list", "rows=6"] }
}

