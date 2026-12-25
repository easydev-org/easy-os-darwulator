// P27.3z+24: Apple-SDK client for the remaining modifier combinations:
// scrollTransition, containerShape, alignmentGuide, tag/id, draggable/
// dropDestination, fullScreenCover, transformEnvironment, transformPreference,
// anchorPreference, labelsHidden/labelsVisibility, monospaced, imageScale,
// unredacted, accentColor/tint, containerValue/layoutValue, onChange,
// onDisappear, redacted/privacySensitive, blendMode, clipShape, mask.
import SwiftUI
import CoreGraphics
import UniformTypeIdentifiers

private struct MyKey: PreferenceKey {
    static var defaultValue: Int = 0
    static func reduce(value: inout Int, nextValue: () -> Int) { value += nextValue() }
}

struct ModifiersExtraProbe: View {
    @State private var flag = true
    @State private var selection = 1
    @State private var text = "x"

    var body: some View {
        VStack(spacing: 2) {
            Text("st")
                .scrollTransition(.identity, axis: .vertical) { _, _ in EmptyVisualEffect() }
                .scrollTransition(topLeading: .animated, bottomTrailing: .identity, axis: .horizontal) { _, _ in EmptyVisualEffect() }
            VStack(alignment: .leading) {
                Text("g1").alignmentGuide(.leading) { d in d[.leading] }
                Text("g2").alignmentGuide(.top) { d in d[.top] }
                Text("g3").alignmentGuide(HorizontalAlignment.center) { d in d.width / 2 }
                Text("g4").alignmentGuide(VerticalAlignment.center) { d in d.height / 2 }
            }
            Picker("p", selection: $selection) {
                Text("a").tag(1)
                Text("b").tag(2).id("second")
            }
            Text("dr").draggable("payload")
            Text("dr2").draggable("payload") { Text("preview") }
            Text("dd").dropDestination(for: String.self) { _, _ in true } isTargeted: { _ in }
            Text("env").transformEnvironment(\.colorScheme) { $0 = .dark }
            Text("tp").transformPreference(MyKey.self) { $0 += 1 }
            Toggle("L", isOn: $flag).labelsHidden()
            Toggle("V", isOn: $flag).labelsVisibility(.visible)
            Text("mono").monospaced()
            Image(systemName: "star").imageScale(.large)
            Image(systemName: "star").imageScale(.small)
            Text("red").redacted(reason: .placeholder).unredacted()
            Text("priv").privacySensitive(true)
            Text("acc").accentColor(.red).tint(.blue)
            Text("cs").containerShape(RoundedRectangle(cornerRadius: 4))
            Text("lv").layoutValue(key: MyLayoutKey.self, value: 1)
            Text("oc").onChange(of: selection) { _ in }
            Text("oc2").onChange(of: selection, initial: true) { _, _ in }
            Text("oc3").onChange(of: text) { _, _ in }
            Text("od").onDisappear {}
            Text("bm").blendMode(.multiply).clipShape(Capsule()).mask(Rectangle())
            Text("field").textFieldStyle(.roundedBorder)
            Text("lbl").labelStyle(.titleOnly).controlSize(.small).badge(1)
            Text("scroll").scrollDisabled(true).scrollIndicators(.hidden).scrollClipDisabled()
        }
        .frame(width: 120, height: 200)
    }
}

private struct MyLayoutKey: LayoutValueKey {
    static let defaultValue: Int = 0
}
