// P27.3z: Apple-SDK portability client for the newly aligned surface:
// TabContent/TabContentBuilder/TabSection/TabView, Gesture protocol wrappers,
// collections (SubviewsCollection/SpatialEventCollection/IndexedIdentifierCollection),
// TextSelection, KeyframeAnimator, Commands, FocusState.Binding, Color.Resolved,
// EnvironmentValues subscript, ExpandedEnvironment.
import SwiftUI

struct P273ZView: View {
    @State private var sel = 0
    @State private var text = "x"
    @FocusState private var focused: Bool
    @GestureState private var dragState = 0.0
    @Environment(\.colorScheme) private var scheme

    private struct Key: EnvironmentKey { static var defaultValue: Int { 0 } }
    private enum TabV: Hashable { case a, b }

    var body: some View {
        VStack {
            TabView(selection: $sel) {
                Tab("one", systemImage: "1.circle", value: 0) { Text("one") }
                Tab("two", systemImage: "2.circle", value: 1) { Text("two") }
            }
            TabView(selection: .constant(0)) {
                Tab(value: 0) { Text("a") }
                Tab(value: 1) { Text("b") }
            }
            Text("g")
                .gesture(
                    DragGesture(minimumDistance: 5)
                        .updating($dragState) { _, state, _ in state = 1 }
                        .onChanged { _ in }
                        .onEnded { _ in }
                )
            Text("t")
                .gesture(TapGesture(count: 2).onEnded {})
                .gesture(LongPressGesture(minimumDuration: 1).onEnded { _ in })
                .gesture(MagnificationGesture().onChanged { _ in })
                .gesture(RotationGesture().onEnded { _ in })
                .gesture(SpatialTapGesture(count: 1).onEnded { _ in })
            Text("f").focused($focused)
            Text("e").environment(\.self, EnvironmentValues())
            Text("k").keyframeAnimator(initialValue: 0.0) { content, _ in content } keyframes: { _ in
                LinearKeyframe(0.0, duration: 0.1)
            }
            let _: Color.Resolved = Color.red.resolve(in: EnvironmentValues())
            let _: CGColor? = Color.red.cgColor
            let _: AnyGradient = Color.red.gradient
            let _: Font.TextStyle = .body
            let _ = TextSelection(range: text.startIndex..<text.endIndex)
            let _ = TextSelection(ranges: RangeSet(text.startIndex..<text.endIndex))
            let _ = TextSelection(insertionPoint: text.startIndex)
            let _ = EnvironmentValues()[Key.self]
            // subviews collections come from LayoutSubviews
            // section collections come from List sections
            // spatial events come from SpatialEventGesture
            // indexed collections come from List(selection:)
            let _ = AnyLayout(VStackLayout())
            let _ = AnyShape(Rectangle())
            let _ = KeyframeAnimator(initialValue: 0.0, repeating: true) { v in Text("\(v)") } keyframes: { _ in
                LinearKeyframe(1.0, duration: 0.1)
            }
            let _ = GeometryReader { _ in Text("g") }
        }
    }
}

struct P273ZCommands: Commands {
    var body: some Commands {
        CommandGroup(replacing: .newItem) { Button("New") {} }
        CommandMenu("Tools") { Button("Run") {} }
    }
}

struct P273ZScene: Scene {
    var body: some Scene {
        WindowGroup { P273ZView() }.commands { P273ZCommands() }
    }
}
