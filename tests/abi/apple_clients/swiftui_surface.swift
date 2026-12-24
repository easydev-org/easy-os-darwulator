// P27.3: SwiftUI Apple-ABI surface client. Compiled unchanged with the Apple
// macOS 26 SDK; every SwiftUI/Foundation symbol it references must be exported
// by our dylibs (apple_symbol_gate.py).
import SwiftUI

struct SurfaceView: View {
    @State private var flag = false
    @Environment(\.colorScheme) private var scheme
    let count: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("title").font(.title).foregroundStyle(.primary)
            Text("styled")
                .fontWeight(.semibold)
                .italic()
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .truncationMode(.tail)
                .minimumScaleFactor(0.5)
            Label("row", systemImage: "star")
                .labelStyle(.titleAndIcon)
                .badge(3)
            Button("go") { flag.toggle() }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .help("help")
                .accessibilityLabel("go")
                .accessibilityIdentifier("go.button")
                .accessibilityHint("starts")
                .accessibilityValue("1")
            Toggle("on", isOn: $flag).toggleStyle(.switch)
            ProgressView(value: 0.5).progressViewStyle(.linear)
            TextField("name", text: .constant("x")).textFieldStyle(.roundedBorder)
            Rectangle()
                .fill(Color.red)
                .frame(width: 40, height: 20)
                .clipShape(UnevenRoundedRectangle(cornerRadii: RectangleCornerRadii(topLeading: 2, bottomLeading: 2, bottomTrailing: 2, topTrailing: 2)))
                .overlay(Color.blue.opacity(0.3))
                .shadow(radius: 2)
            Rectangle().fill(.linearGradient(colors: [.red, .blue], startPoint: .top, endPoint: .bottom))
                .frame(width: 20, height: 20)
            Circle().stroke(Color.green, lineWidth: 1).frame(width: 10, height: 10)
            Capsule().fill(.regularMaterial).frame(width: 30, height: 10)
            Path { p in
                p.move(to: CGPoint(x: 0, y: 0))
                p.addLine(to: CGPoint(x: 10, y: 10))
                p.addQuadCurve(to: CGPoint(x: 20, y: 0), control: CGPoint(x: 10, y: 5))
                p.closeSubpath()
            }
            .stroke(Color.black, lineWidth: 1)
            .frame(width: 20, height: 20)
            HStack { Text("a"); Text("b") }
                .padding(EdgeInsets(top: 1, leading: 2, bottom: 1, trailing: 2))
                .background(Color.gray.opacity(0.2))
                .cornerRadius(4)
                .opacity(0.9)
            if flag { Text("on") } else { Text("off") }
        }
        .frame(width: 200, height: 300)
        .onAppear {}
        .onDisappear {}
        .animation(.smooth, value: count)
        .transition(.opacity)
    }
}

struct MyTxKey: TransactionKey {
    static var defaultValue: Int { 0 }
}

struct SurfaceApp: View {
    var body: some View {
        List {
            Section("sec") {
                ForEach(0..<3, id: \.self) { i in
                    HStack { Text("row \(i)"); Spacer(); Image(systemName: "chevron.right") }
                }
            }
        }
        .listStyle(.inset)
        .listRowInsets(EdgeInsets(top: 2, leading: 4, bottom: 2, trailing: 4))
        .navigationTitle("Title")
    }
}

@main
struct SurfaceMain {
    static func main() {
        let v = SurfaceView(count: 2)
        print("SURFACE \(type(of: v))")
        let a = Angle(degrees: 90)
        print("ANGLE \(a.radians)")
        print("SPRING \(Spring(duration: 0.4, bounce: 0.2).duration)")
        let ev = EventModifiers([.command, .shift])
        print("MODS \(ev.rawValue)")
        let t = Transaction()
        var t2 = t; t2[MyTxKey.self] = 1; print("TX \(t2[MyTxKey.self])")
        let g = Gradient(colors: [.red, .blue])
        print("GRAD \(g.stops.count)")
        let p = Path { q in q.move(to: .zero); q.addLine(to: CGPoint(x: 3, y: 4)) }
        print("PATH \(p.boundingRect.width) \(p.boundingRect.height)")
        let vs = ViewSpacing()
        print("SPACING \(vs.distance(to: vs, along: .horizontal))")
        let uc = UnitCurve.easeInOut
        print("CURVE \(uc.value(at: 0.5))")
        let r = RectangleCornerRadii(topLeading: 1, bottomLeading: 2, bottomTrailing: 3, topTrailing: 4)
        print("RADII \(r.topLeading) \(r.topTrailing)")
        let k = KeyEquivalent("a")
        print("KEY \(k.character)")
        print("DONE")
    }
}
