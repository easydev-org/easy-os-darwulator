import SwiftUI

struct TextDemo: View {
    let n: Int
    let s: String
    var body: some View {
        VStack(alignment: .center, spacing: 6) {
            Text("plain")
            Text(verbatim: "verbatim")
            Text(s)
            Text("n=\(n)")
            Text("t").font(.largeTitle).bold().italic()
            Text("t2").font(.system(size: 14, weight: .semibold, design: .monospaced))
            Text("t3").fontWeight(.heavy).foregroundColor(.blue)
            Text("t4").foregroundStyle(Color.green)
            Text("p").padding()
            Text("p2").padding(.top, 2)
            Text("p3").padding([.leading, .trailing], 3)
        }
        .padding(EdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4))
    }
}
