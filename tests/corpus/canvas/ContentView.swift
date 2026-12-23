// Corpus app "canvas": macOS-style SwiftUI/AppKit source that must typecheck
// against the Apple SDK and compile+run on darwulator (host and easyos).
import Foundation
import SwiftUI
import Combine
import OSLog
import UniformTypeIdentifiers


struct ContentView: View {
    var body: some View {
        ZStack {
            Rectangle().fill(Color.red).frame(width: 40, height: 40)
            Rectangle().fill(Color.blue).frame(width: 20, height: 40).offset(x: 20)
        }
        .frame(width: 80, height: 40)
    }
}
enum CorpusApp {
    static func checks() -> [String] { return ["check=canvas"] }
}

