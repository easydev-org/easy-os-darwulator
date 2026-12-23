// Corpus app "picker": macOS-style SwiftUI/AppKit source that must typecheck
// against the Apple SDK and compile+run on darwulator (host and easyos).
import Foundation
import SwiftUI
import Combine
import OSLog
import UniformTypeIdentifiers


struct ContentView: View {
    @State var sel = 0
    var body: some View {
        VStack(spacing: 6) {
            Picker("Pick", selection: $sel) {
                Text("One").tag(0)
                Text("Two").tag(1)
                Text("Three").tag(2)
            }
            Text("Selected: \(sel)")
            ProgressView("Loading", value: 0.25)
        }
        .padding(8)
        .frame(width: 180, height: 100)
        .background(Color.gray)
    }
}
enum CorpusApp {
    static func checks() -> [String] { return ["check=picker", "options=3"] }
}

