// P27.3z+26: Apple-SDK client for the remaining macOS-relevant modifiers:
// datePickerStyle/gaugeStyle/progressViewStyle/controlGroupStyle/
// disclosureGroupStyle/labeledContentStyle, environmentObject, gesture/
// highPriorityGesture/simultaneousGesture, transaction, accessibilityActions/
// traits, actionSheet, preference-value modifiers, rowSeparator/rowInsets,
// navigationTitle, foregroundStyle, equatable, indexViewStyle, preview
// orientation, renameAction, textSelectionAffinity, touchBar, dialog*,
// defaultHoverEffect, defaultAdaptableTabBarPlacement, defaultWheelPickerItemHeight,
// disableAutocorrection, accessibility* (labeledPair/linkedGroup/rotorEntry/
// children/representation/quickAction/chartDescriptor/focused/ignoresInvertColors).
import SwiftUI
import CoreGraphics
import UniformTypeIdentifiers

private struct Mod3Key: PreferenceKey {
    static var defaultValue: Int = 0
    static func reduce(value: inout Int, nextValue: () -> Int) { value += nextValue() }
}

final class Mod3Model: ObservableObject {
    @Published var count = 0
}

struct Mod3DateStyle: DatePickerStyle {
    func makeBody(configuration: DatePickerStyleConfiguration) -> some View { Text("DateStyled") }
}
struct Mod3GaugeStyle: GaugeStyle {
    func makeBody(configuration: GaugeStyleConfiguration) -> some View { Text("GaugeStyled") }
}
struct Mod3ProgressStyle: ProgressViewStyle {
    func makeBody(configuration: ProgressViewStyleConfiguration) -> some View { Text("ProgressStyled") }
}
struct Mod3ControlGroupStyle: ControlGroupStyle {
    func makeBody(configuration: ControlGroupStyleConfiguration) -> some View { Text("GroupStyled") }
}
struct Mod3DisclosureStyle: DisclosureGroupStyle {
    func makeBody(configuration: DisclosureGroupStyleConfiguration) -> some View { Text("DisclosureStyled") }
}
struct Mod3LabeledStyle: LabeledContentStyle {
    func makeBody(configuration: LabeledContentStyleConfiguration) -> some View { Text("LabeledStyled") }
}

struct ModifiersExtra3Probe: View {
    @State private var date = Date()
    @State private var flag = true
    @FocusState private var fs: Bool
    @AccessibilityFocusState private var af: Bool
    private let model = Mod3Model()

    var body: some View {
        VStack(spacing: 2) {
            DatePicker("d", selection: $date).datePickerStyle(Mod3DateStyle())
            DatePicker(selection: $date) { Text("d2") }.datePickerStyle(.graphical)
            DatePicker("d3", selection: $date).datePickerStyle(.field)
            Gauge(value: 0.5) { Text("g") }.gaugeStyle(Mod3GaugeStyle())
            Gauge(value: 0.5) { Text("g2") }.gaugeStyle(.accessoryLinear)
            ProgressView(value: 0.5).progressViewStyle(Mod3ProgressStyle())
            ProgressView(value: 0.5).progressViewStyle(.linear)
            ProgressView(value: 0.5).progressViewStyle(.circular)
            ControlGroup { Text("c") }.controlGroupStyle(Mod3ControlGroupStyle())
            ControlGroup { Text("c2") }.controlGroupStyle(.automatic)
            DisclosureGroup("dd") { Text("body") }.disclosureGroupStyle(Mod3DisclosureStyle())
            DisclosureGroup("dd2") { Text("body") }.disclosureGroupStyle(.automatic)
            LabeledContent("name", value: "v").labeledContentStyle(Mod3LabeledStyle())
            LabeledContent("name2", value: "v").labeledContentStyle(.automatic)
            Text("eo").environmentObject(model)
            Text("g1").gesture(TapGesture().onEnded {})
            Text("g2").gesture(TapGesture().onEnded {}, isEnabled: true)
            Text("g3").gesture(TapGesture().onEnded {}, name: "n", isEnabled: true)
            Text("g4").highPriorityGesture(TapGesture().onEnded {})
            Text("g5").highPriorityGesture(TapGesture().onEnded {}, isEnabled: true)
            Text("g6").simultaneousGesture(TapGesture().onEnded {})
            Text("g7").simultaneousGesture(TapGesture().onEnded {}, isEnabled: true)
            Text("g8").gesture(DragGesture().onChanged { _ in })
            Text("txn").transaction { t in t.animation = nil }
            Text("txn2").transaction { t in t.disablesAnimations = true }
            Text("a1").accessibilityActions { Button("act") {} }
            Text("a2").accessibilityActions(category: .edit) { Button("act2") {} }
            Text("a3").accessibilityAddTraits(.isButton)
            Text("a4").accessibilityRemoveTraits(.isButton)
            Text("a5").accessibilityIgnoresInvertColors(true)
            Text("a6").accessibilityFocused($af)
            Text("a7").accessibilityChartDescriptor(ChartDesc())
            Text("a8").accessibilityChildren { Text("ch") }
            Text("a9").accessibilityRepresentation { Text("rep") }
            Text("a10").accessibilityLabeledPair(role: .label, id: 1, in: Namespace().wrappedValue)
            Text("a11").accessibilityLinkedGroup(id: 2, in: Namespace().wrappedValue)
            Text("a12").accessibilityRotorEntry(id: 3, in: Namespace().wrappedValue)
            Text("a14").accessibilityShowsLargeContentViewer { Text("lc") }
            Text("a15").accessibilityShowsLargeContentViewer()
            Text("p1").preference(key: Mod3Key.self, value: 5)
                .overlayPreferenceValue(Mod3Key.self) { v in Text("ov\(v)") }
            Text("p2").preference(key: Mod3Key.self, value: 3)
                .backgroundPreferenceValue(Mod3Key.self) { v in Text("bg\(v)") }
            Text("p3").anchorPreference(key: Mod3Key.self, value: .bounds) { _ in 1 }
            Text("r1").listRowSeparator(.visible)
            Text("r2").listRowSeparator(.hidden)
            Text("r3").listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 0, trailing: 0))
            Text("r4").navigationTitle("Title")
            Text("r5").navigationTitle(Text("Title2"))
            Text("fg").foregroundStyle(Color.red)
            Text("fg2").foregroundStyle(Color.blue, Color.green)
            Text("fg3").foregroundStyle(Color.red, Color.blue, Color.green)
            Text("eq").equatable()
            Text("d4").dialogIcon(nil).dialogSeverity(.standard)
            Text("d5").dialogSuppressionToggle("s", isSuppressed: $flag)
            Text("d6").disableAutocorrection(true)
            Text("d8").previewInterfaceOrientation(.portrait)
            Text("d9").renameAction($fs)
            Text("d10").textSelectionAffinity(.automatic)
            Text("d11").touchBar { Text("tb") }.touchBarCustomizationLabel(Text("l"))
                .touchBarItemPresence(.required("r")).touchBarItemPrincipal(true)
            Text("d12").dismissalConfirmationDialog("t", shouldPresent: false) { Button("ok") {} }
        }
        .frame(width: 140, height: 200)
    }
}

struct ChartDesc: AXChartDescriptorRepresentable {
    func makeChartDescriptor() -> AXChartDescriptor { fatalError() }
}

private struct Mod3Item: Identifiable { let id = 1; let name = "item" }
