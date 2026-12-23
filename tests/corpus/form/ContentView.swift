// Corpus app "form": macOS-style SwiftUI/AppKit source that must typecheck
// against the Apple SDK and compile+run on darwulator (host and easyos).
import Foundation
import SwiftUI
import Combine
import OSLog
import UniformTypeIdentifiers


struct ContentView: View {
    @State var name = "Alice"
    @State var flag = true
    @State var level = 0.5
    @State var count = 2
    var body: some View {
        Form {
            TextField("Name", text: $name)
            Toggle("Enabled", isOn: $flag)
            Slider(value: $level, in: 0...1)
            Stepper("Count", value: $count, in: 0...9)
            Text("Name=\(name) flag=\(flag)")
        }
        .padding(6)
        .frame(width: 200, height: 160)
    }
}
enum CorpusApp {
    static func checks() -> [String] { return ["check=form", "fields=4"] }
}

