// Corpus app "shapes": macOS-style SwiftUI/AppKit source that must typecheck
// against the Apple SDK and compile+run on darwulator (host and easyos).
import Foundation
import SwiftUI
import Combine
import OSLog
import UniformTypeIdentifiers


struct ContentView: View {
    var body: some View {
        ZStack {
            Color.blue.frame(width: 120, height: 80)
            RoundedRectangle(cornerRadius: 8).fill(Color.red).frame(width: 60, height: 40)
            Circle().stroke(Color.green, lineWidth: 3).frame(width: 30, height: 30)
        }
        .frame(width: 120, height: 80)
        .cornerRadius(6)
        .shadow(radius: 2)
    }
}
enum CorpusApp {
    static func checks() -> [String] { return ["check=shapes"] }
}

