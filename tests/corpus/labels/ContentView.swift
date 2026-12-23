// Corpus app "labels": macOS-style SwiftUI/AppKit source that must typecheck
// against the Apple SDK and compile+run on darwulator (host and easyos).
import Foundation
import SwiftUI
import Combine
import OSLog
import UniformTypeIdentifiers


struct ContentView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Label("Home", systemImage: "house")
            Label("Settings", systemImage: "gear")
            Link("Example", destination: URL(string: "https://example.com")!)
            Image(systemName: "star")
            Text("Labels")
        }
        .padding(8)
        .frame(width: 180, height: 110)
        .background(Color(red: 0.95, green: 0.95, blue: 0.95))
    }
}
enum CorpusApp {
    static func checks() -> [String] { return ["check=labels", "labels=2"] }
}

