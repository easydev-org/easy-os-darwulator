// Corpus app "logging": macOS-style SwiftUI/AppKit source that must typecheck
// against the Apple SDK and compile+run on darwulator (host and easyos).
import Foundation
import SwiftUI
import Combine
import OSLog
import UniformTypeIdentifiers


struct ContentView: View {
    var body: some View {
        VStack {
            Text("Logging")
            Text("Second line")
        }
        .padding(8)
        .frame(width: 160, height: 70)
        .background(Color(red: 0.2, green: 0.2, blue: 0.25))
    }
}
enum CorpusApp {
    static func checks() -> [String] {
        let log = Logger(subsystem: "corpus", category: "app")
        log.info("start \(42, privacy: .public)")
        log.debug("secret \(7, privacy: .private)")
        log.error("fail \(1, privacy: .public)")
        var msgs: [String] = []
        if let store = try? OSLogStore.local(),
           let entries = try? store.getEntries(with: [], at: nil, matching: nil) {
            for e in entries { msgs.append(e.composedMessage) }
        }
        return ["check=logging", "count=\(msgs.count)", "msg=\(msgs.first ?? "")",
                "last=\(msgs.last ?? "")"]
    }
}

