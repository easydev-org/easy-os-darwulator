import Foundation
import SwiftUI

@main
struct CorpusMain {
    static func main() {
        let r = _SwiftUIRenderer(width: 200, height: 90)
        let ctx = r.render(ContentView())
        var h: UInt64 = 1469598103934665603
        for b in ctx.rasterize() { h = (h ^ UInt64(b)) &* 1099511628211 }
        let texts = r.stats.texts.joined(separator: "|")
        print("app=foundation")
        print("texts=\(texts)")
        print("ops=\(r.stats.drawingOps) hash=\(h)")
        for line in CorpusApp.checks() { print(line) }
        print("CORPUS_DONE")
    }
}
