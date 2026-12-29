import Foundation
import SwiftUI

// VM-runnable probe: uses ONLY Apple-exact API spellings (LocalizedStringKey
// initializers, Label-based NavigationLink, gradient: LinearGradient form,
// CGContextRef drawing) so the same Mach-O links and runs against BOTH Apple
// system frameworks and darwulator.
@main
struct VMProbe {
    @MainActor
    static func main() {
        let view = VStack(alignment: .leading, spacing: 4) {
            Text("hi").font(.title)
            Button("go") {}
            Color.red.frame(width: 10, height: 10)
        }.padding(8)
        let r = ImageRenderer(content: view)
        r.scale = 1
        if let img = r.cgImage {
            print("oracle=\(img.width)x\(img.height)")
        } else {
            print("oracle=nil")
        }
        print("VM_PROBE_DONE")
    }
}
