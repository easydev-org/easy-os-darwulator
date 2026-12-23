// Corpus app "grid": macOS-style SwiftUI/AppKit source that must typecheck
// against the Apple SDK and compile+run on darwulator (host and easyos).
import Foundation
import SwiftUI
import Combine
import OSLog
import UniformTypeIdentifiers


struct ContentView: View {
    var body: some View {
        Grid {
            GridRow { Text("A"); Text("B") }
            GridRow { Text("C"); Text("D") }
        }
        .padding(6)
        .frame(width: 120, height: 80)
        .border(Color.black, width: 1)
    }
}
enum CorpusApp {
    static func checks() -> [String] { return ["check=grid", "cells=4"] }
}

