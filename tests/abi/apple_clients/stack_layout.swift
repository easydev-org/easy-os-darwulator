import SwiftUI

struct LayoutDemo: View {
    let on: Bool
    var body: some View {
        VStack(alignment: .trailing, spacing: 12) {
            HStack(alignment: .top, spacing: 4) {
                Text("a")
                Text("b")
                Spacer()
            }
            ZStack(alignment: .bottomLeading) {
                Color.red
                Text("overlay")
            }
            if on {
                Text("branch-true")
            } else {
                Text("branch-false")
            }
            if on {
                Text("optional")
            }
            VStack(spacing: 0) {
                Text("inner1")
                Text("inner2")
                Text("inner3")
            }
            .frame(width: 120)
            .frame(height: 80)
            .frame(minWidth: 10, maxWidth: 200, minHeight: 10, maxHeight: 100, alignment: .center)
            Text("p")
                .padding()
                .padding(.horizontal, 4)
                .padding(.vertical)
                .padding([.top, .bottom], 2)
                .background(Color.blue)
                .background { Color.green }
                .foregroundColor(.white)
        }
        .padding(EdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8))
    }
}
