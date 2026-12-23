// Corpus app "groupbox": macOS-style SwiftUI/AppKit source that must typecheck
// against the Apple SDK and compile+run on darwulator (host and easyos).
import Foundation
import SwiftUI
import Combine
import OSLog
import UniformTypeIdentifiers


struct ContentView: View {
    var body: some View {
        VStack(spacing: 6) {
            GroupBox("Group One") {
                Text("Inside one")
            }
            GroupBox("Group Two") {
                Text("Inside two")
            }
            Text("Groups")
        }
        .padding(6)
        .frame(width: 180, height: 120)
    }
}
enum CorpusApp {
    static func checks() -> [String] { return ["check=groupbox", "groups=2"] }
}

