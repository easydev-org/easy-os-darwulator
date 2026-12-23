// Corpus app "modifiers": macOS-style SwiftUI/AppKit source that must typecheck
// against the Apple SDK and compile+run on darwulator (host and easyos).
import Foundation
import SwiftUI
import Combine
import OSLog
import UniformTypeIdentifiers


struct ContentView: View {
    var body: some View {
        Text("Styled")
            .font(.system(size: 16, weight: .bold))
            .italic()
            .foregroundColor(.red)
            .padding(6)
            .background(Color.yellow)
            .cornerRadius(4)
            .opacity(0.9)
            .frame(width: 120, height: 60)
            .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.black, lineWidth: 1))
    }
}
enum CorpusApp {
    static func checks() -> [String] { return ["check=modifiers"] }
}

