// Corpus app "menu": macOS-style SwiftUI/AppKit source that must typecheck
// against the Apple SDK and compile+run on darwulator (host and easyos).
import Foundation
import SwiftUI
import Combine
import OSLog
import UniformTypeIdentifiers


struct ContentView: View {
    var body: some View {
        VStack(spacing: 6) {
            Menu("Actions") {
                Button("Open") {}
                Button("Close") {}
            }
            DisclosureGroup("Details") {
                Text("Hidden text")
            }
            Text("Menu demo")
        }
        .padding(8)
        .frame(width: 160, height: 100)
    }
}
enum CorpusApp {
    static func checks() -> [String] { return ["check=menu"] }
}

