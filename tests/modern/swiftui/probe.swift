// P2.2 SwiftUI depth gate: View rendering pipeline (VStack/HStack/ZStack,
// Text/Image/Button), modifiers (frame/padding/background/foregroundColor),
// Binding round trip, ObservableObject + @Published.
import Foundation
import SwiftUI

@main
struct SwiftUIProbe {
    static func main() {
        let view = VStack(alignment: .leading, spacing: 4) {
            Text("Hello").font(.title).foregroundColor(.red)
            HStack(spacing: 8) {
                Image(systemName: "star")
                Text("World")
            }
            Button("Tap") { }
        }
        .padding(10)
        .background(Color(red: 0.2, green: 0.3, blue: 0.4))

        let r = _SwiftUIRenderer(width: 400, height: 300)
        _ = r.render(view)
        let n = r.rootNode
        print("render=root=\(n != nil) frames=\(n?.frames.count ?? 0) kind=\(n?.kind ?? "")")
        if let f = n?.frames.last {
            print("frame=w=\(Int(f.width)) h=\(Int(f.height))")
        } else {
            print("frame=none")
        }

        // State + Binding round trip
        var count = 0
        let b = Binding<Int>(get: { count }, set: { count = $0 })
        b.wrappedValue = 5
        print("binding=value=\(b.wrappedValue) count=\(count)")

        // ObservableObject
        final class Model: ObservableObject {
            @Published var name: String = "initial"
        }
        let m = Model()
        m.name = "updated"
        print("observed=name=\(m.name)")
        print("SWIFTUI_PROBE_DONE")
    }
}
