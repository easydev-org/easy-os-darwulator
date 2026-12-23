// Corpus app "geometry": macOS-style SwiftUI/AppKit source that must typecheck
// against the Apple SDK and compile+run on darwulator (host and easyos).
import Foundation
import SwiftUI
import Combine
import OSLog
import UniformTypeIdentifiers


struct ContentView: View {
    var body: some View {
        GeometryReader { geo in
            VStack {
                Text("W=\(Int(geo.size.width))")
                Text("H=\(Int(geo.size.height))")
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .frame(width: 150, height: 90)
        .background(Color(red: 0.2, green: 0.3, blue: 0.5))
    }
}
enum CorpusApp {
    static func checks() -> [String] { return ["check=geometry", "size=150x90"] }
}

