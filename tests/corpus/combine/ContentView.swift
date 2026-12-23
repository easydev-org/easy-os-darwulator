// Corpus app "combine": macOS-style SwiftUI/AppKit source that must typecheck
// against the Apple SDK and compile+run on darwulator (host and easyos).
import Foundation
import SwiftUI
import Combine
import OSLog
import UniformTypeIdentifiers


final class CounterModel: ObservableObject {
    @Published var count = 0
}
struct ContentView: View {
    @StateObject var model = CounterModel()
    @State var value = 0
    var body: some View {
        VStack(spacing: 6) {
            Text("Model: \(model.count)")
            Text("Value: \(value)")
            Button("Bump") { model.count += 1 }
        }
        .padding(8)
        .frame(width: 160, height: 90)
    }
}
enum CorpusApp {
    static func checks() -> [String] {
        let subj = PassthroughSubject<Int, Never>()
        var out: [Int] = []
        let c = subj.map { $0 * 3 }.filter { $0 > 3 }.sink { v in out.append(v) }
        subj.send(1); subj.send(2); subj.send(3)
        _ = c
        let m = CounterModel()
        m.count = 5
        return ["check=combine", "pipeline=\(out)", "model=\(m.count)"]
    }
}

