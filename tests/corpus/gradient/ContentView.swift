// Corpus app "gradient": macOS-style SwiftUI/AppKit source that must typecheck
// against the Apple SDK and compile+run on darwulator (host and easyos).
import Foundation
import SwiftUI
import Combine
import OSLog
import UniformTypeIdentifiers


struct ContentView: View {
    var body: some View {
        VStack {
            Text("Gradient")
                .foregroundColor(.white)
        }
        .frame(width: 160, height: 80)
        .background(LinearGradient(colors: [Color.red, Color.blue], startPoint: .top, endPoint: .bottom))
    }
}
enum CorpusApp {
    static func checks() -> [String] { return ["check=gradient"] }
}

