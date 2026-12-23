// Corpus app "counter": macOS-style SwiftUI/AppKit source that must typecheck
// against the Apple SDK and compile+run on darwulator (host and easyos).
import Foundation
import SwiftUI
import Combine
import OSLog
import UniformTypeIdentifiers


struct ContentView: View {
    @State var count = 0
    var body: some View {
        VStack(spacing: 8) {
            Text("Count: \(count)").font(.headline)
            HStack(spacing: 6) {
                Button("Minus") { count -= 1 }
                Button("Plus") { count += 1 }
            }
            Text("Static label")
        }
        .padding(10)
        .frame(width: 180, height: 90)
        .background(Color(red: 0.1, green: 0.2, blue: 0.4))
    }
}
enum CorpusApp {
    static func checks() -> [String] {
        return ["check=initial", "mode=state"]
    }
}

