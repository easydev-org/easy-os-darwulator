import SwiftUI
struct V: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("hi").font(.title)
            Button("go") {}
            Color.red.frame(width: 10, height: 10)
        }.padding(8)
    }
}
