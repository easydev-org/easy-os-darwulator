import SwiftUI

struct Demo: View {
    let flag: Bool
    let name: String
    @ViewBuilder var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("hi").font(.title).foregroundColor(.red)
            Text(verbatim: name)
            Text(name)
            Button("go") {}
            Color.red.frame(width: 10, height: 10)
            Color(red: 1, green: 0.5, blue: 0, opacity: 1)
            if flag {
                Text("yes").padding(.horizontal, 4)
            } else {
                Text("no").padding(EdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4))
            }
            Text("bg").background(Color.blue)
            HStack { Text("h") }
            ZStack { Text("z") }
            AnyView(Text("any"))
            EmptyView()
        }.padding(8).background(Color.white)
    }
}

@main
struct Main {
    static func main() {
        let v = Demo(flag: true, name: "n")
        print("DUAL_SWIFTUI \(type(of: v))")
        print("TVERB \(String(describing: Text(verbatim: "hello")))")
        print("DONE")
    }
}
