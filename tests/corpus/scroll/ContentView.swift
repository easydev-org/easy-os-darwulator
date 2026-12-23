// Corpus app "scroll": macOS-style SwiftUI/AppKit source that must typecheck
// against the Apple SDK and compile+run on darwulator (host and easyos).
import Foundation
import SwiftUI
import Combine
import OSLog
import UniformTypeIdentifiers


struct ContentView: View {
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 4) {
                ForEach(0..<8) { i in Text("Item \(i)") }
            }
        }
        .frame(width: 140, height: 90)
        .background(Color(red: 0.9, green: 0.9, blue: 0.9))
    }
}
enum CorpusApp {
    static func checks() -> [String] { return ["check=scroll", "items=8"] }
}

