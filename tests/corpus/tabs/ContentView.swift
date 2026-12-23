// Corpus app "tabs": macOS-style SwiftUI/AppKit source that must typecheck
// against the Apple SDK and compile+run on darwulator (host and easyos).
import Foundation
import SwiftUI
import Combine
import OSLog
import UniformTypeIdentifiers


struct ContentView: View {
    var body: some View {
        TabView {
            Text("Tab A").tabItem { Text("A") }
            Text("Tab B").tabItem { Text("B") }
            Text("Tab C").tabItem { Text("C") }
        }
        .frame(width: 180, height: 100)
    }
}
enum CorpusApp {
    static func checks() -> [String] { return ["check=tabs", "tabs=3"] }
}

