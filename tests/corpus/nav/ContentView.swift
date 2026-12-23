// Corpus app "nav": macOS-style SwiftUI/AppKit source that must typecheck
// against the Apple SDK and compile+run on darwulator (host and easyos).
import Foundation
import SwiftUI
import Combine
import OSLog
import UniformTypeIdentifiers


struct ContentView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 6) {
                Text("Root")
                NavigationLink("Detail") { Text("Detail View") }
            }
            .navigationTitle("Home")
        }
        .frame(width: 200, height: 120)
    }
}
enum CorpusApp {
    static func checks() -> [String] { return ["check=nav", "title=Home"] }
}

