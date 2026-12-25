// P27.3z+19: Apple-SDK portability client for modifier rendering/behaviour
// surface: filters/blur/mask/drawingGroup, text truncation/scaling/italic,
// container/safe-area layout, SystemFormatStyle algorithms and
// Image(size:renderer:).
import SwiftUI
import CoreGraphics

struct FullSurfaceProbe: View {
    @State private var text = "Hello"
    @State private var selection: Int = 0
    @State private var list = [1, 2, 3]
    private let epoch = Date(timeIntervalSince1970: 0)

    var body: some View {
        VStack(spacing: 4) {
            Text("Truncated")
                .font(.system(size: 18))
                .truncationMode(.middle)
                .minimumScaleFactor(0.5)
                .monospacedDigit()
                .italic()
                .bold()
                .frame(width: 50, height: 20)
            Rectangle().fill(Color.red).frame(width: 10, height: 10)
                .blur(radius: 2)
                .grayscale(0.4)
                .saturation(0.8)
                .brightness(0.1)
                .contrast(1.1)
                .hueRotation(.degrees(15))
                .colorInvert()
                .colorMultiply(.white)
                .drawingGroup(opaque: false, colorMode: .linear)
                .compositingGroup()
            Rectangle().fill(Color.green).frame(width: 10, height: 10)
                .mask { HStack(spacing: 0) { Color.white; Color.clear } }
                .mask(Rectangle())
            Text("Container")
                .containerRelativeFrame([.horizontal, .vertical])
                .containerRelativeFrame(.horizontal, count: 2, spacing: 4)
                .safeAreaPadding(8)
                .safeAreaPadding(.horizontal, 4)
                .ignoresSafeArea(.container, edges: .bottom)
            Text("fmt \(Date(timeIntervalSince1970: -90), format: off)")
                .contextMenu { Button("x") {} }
            Image(size: CGSize(width: 4, height: 4)) { ctx in
                ctx.fill(Path(CGRect(x: 0, y: 0, width: 2, height: 2)), with: .color(.red))
            }
            let _ = SpatialEventGesture(coordinateSpace: .local)
            let _ = Binding.constant(list).difference(from: [Binding.constant(1), Binding.constant(3)]) { $0.wrappedValue == $1.wrappedValue }
            let _ = SystemFormatStyle.Stopwatch(startingAt: epoch).input(before: epoch)
            let _ = SystemFormatStyle.Timer(countingUpIn: epoch..<Date(timeIntervalSince1970: 60)).input(after: epoch)
            let _ = SystemFormatStyle.DateOffset(to: epoch).input(before: epoch)
            Button("Go") { selection += 1; list.append(4) }
        }
    }

    private var off: SystemFormatStyle.DateOffset { SystemFormatStyle.DateOffset(to: epoch) }
}
