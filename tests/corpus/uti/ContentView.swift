// Corpus app "uti": macOS-style SwiftUI/AppKit source that must typecheck
// against the Apple SDK and compile+run on darwulator (host and easyos).
import Foundation
import SwiftUI
import Combine
import OSLog
import UniformTypeIdentifiers


struct ContentView: View {
    var body: some View {
        VStack(spacing: 4) {
            Text("UTI demo")
            Text("png -> image")
        }
        .padding(8)
        .frame(width: 140, height: 70)
        .background(Color(red: 0.3, green: 0.3, blue: 0.4))
    }
}
enum CorpusApp {
    static func checks() -> [String] {
        let png = UTType(filenameExtension: "png")
        let json = UTType(mimeType: "application/json")
        let app = UTType(filenameExtension: "app")
        return ["check=uti", "png=\(png?.identifier ?? "") \(png?.conforms(to: .image) ?? false)",
                "json=\(json?.identifier ?? "") \(json?.conforms(to: .text) ?? false)",
                "app=\(app?.identifier ?? "") \(app?.conforms(to: .directory) ?? false)"]
    }
}

