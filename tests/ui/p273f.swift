import Foundation
import CoreGraphics
import AppKit
import SwiftUI

final class MyModel: ObservableObject {
    @Published var count = 1
}

struct StyleProbe: View {
    var body: some View {
        VStack {
            DatePicker("d", selection: .constant(Date())).datePickerStyle(MyDateStyle())
            Gauge(value: 0.5) { Text("g") }.gaugeStyle(MyGaugeStyle())
            ProgressView(value: 0.5).progressViewStyle(MyProgressStyle())
            ControlGroup { Text("c1") }.controlGroupStyle(MyControlGroupStyle())
            DisclosureGroup("dd") { Text("body") }.disclosureGroupStyle(MyDisclosureStyle())
            LabeledContent("name", value: "v").labeledContentStyle(MyLabeledStyle())
        }.frame(width: 200, height: 200)
    }
}
struct MyDateStyle: DatePickerStyle {
    func makeBody(configuration: DatePickerStyleConfiguration) -> some View { Text("DateStyled") }
}
struct MyGaugeStyle: GaugeStyle {
    func makeBody(configuration: GaugeStyleConfiguration) -> some View { Text("GaugeStyled") }
}
struct MyProgressStyle: ProgressViewStyle {
    func makeBody(configuration: ProgressViewStyleConfiguration) -> some View { Text("ProgressStyled") }
}
struct MyControlGroupStyle: ControlGroupStyle {
    func makeBody(configuration: ControlGroupStyleConfiguration) -> some View { Text("GroupStyled") }
}
struct MyDisclosureStyle: DisclosureGroupStyle {
    func makeBody(configuration: DisclosureGroupStyleConfiguration) -> some View { Text("DisclosureStyled") }
}
struct MyLabeledStyle: LabeledContentStyle {
    func makeBody(configuration: LabeledContentStyleConfiguration) -> some View { Text("LabeledStyled") }
}

struct EnvObjProbe: View {
    let model = MyModel()
    var body: some View {
        Text("eo").environmentObject(model).frame(width: 60, height: 20)
    }
}

struct GestureProbe: View {
    var body: some View {
        VStack {
            Text("g1").gesture(TapGesture().onEnded {})
            Text("g2").gesture(TapGesture().onEnded {}, isEnabled: true)
            Text("g3").highPriorityGesture(TapGesture().onEnded {})
            Text("g4").simultaneousGesture(TapGesture().onEnded {})
            Text("g5").gesture(TapGesture().onEnded {}, isEnabled: false)
        }.frame(width: 80, height: 80)
    }
}

struct TxnProbe: View {
    var body: some View {
        Text("txn").transaction { t in t.animation = nil }.frame(width: 60, height: 20)
    }
}

struct A11yProbe: View {
    @AccessibilityFocusState var af: Bool
    var body: some View {
        VStack {
            Text("a1").accessibilityActions { Button("act") {} }
            Text("a2").accessibilityAddTraits(.isButton)
            Text("a3").accessibilityIgnoresInvertColors(true)
            Text("a4").accessibilityFocused($af)
            Text("a5").accessibilityChartDescriptor(ChartDesc())
        }.frame(width: 80, height: 80)
    }
}

struct SheetProbe: View {
    var body: some View {
        Text("base").actionSheet(isPresented: .constant(true)) { ActionSheet(title: "Choose") }
            .frame(width: 100, height: 60)
    }
}

struct PrefKey: PreferenceKey {
    static var defaultValue: Int = 0
    static func reduce(value: inout Int, nextValue: () -> Int) { value += nextValue() }
}

struct PrefProbe: View {
    var body: some View {
        VStack {
            Text("p1").preference(key: PrefKey.self, value: 5)
                .overlayPreferenceValue(PrefKey.self) { v in Text("ov\(v)") }
            Text("p2").preference(key: PrefKey.self, value: 3)
                .backgroundPreferenceValue(PrefKey.self) { v in Text("bg\(v)") }
            Text("p3").anchorPreference(key: PrefKey.self, value: .bounds) { _ in 1 }
        }.frame(width: 120, height: 80)
    }
}

struct RowProbe: View {
    var body: some View {
        VStack {
            Text("r1").listRowSeparator(.visible)
            Text("r2").listRowSeparator(.hidden)
            Text("r3").listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 0, trailing: 0))
            Text("r4").navigationTitle("Title")
        }.frame(width: 120, height: 100)
    }
}

struct Misc3Probe: View {
    @FocusState private var fs: Bool
    var body: some View {
        VStack {
            Text("fg").foregroundStyle(Color.red)
            Text("fg2").foregroundStyle(Color.blue, Color.green)
            Text("eq").equatable()
            Text("in").padding(4)
            Text("d1").defaultAdaptableTabBarPlacement(.automatic)
            Text("d2").defaultHoverEffect(nil)
            Text("d3").defaultWheelPickerItemHeight(30)
            Text("d4").dialogIcon(nil).dialogSeverity(.standard)
            Text("d5").dialogSuppressionToggle("s", isSuppressed: .constant(false))
            Text("d6").disableAutocorrection(true)
            Text("d7").indexViewStyle(IndexViewStyle.pageAlways)
            Text("d8").previewInterfaceOrientation(.portrait)
            Text("d9").renameAction($fs)
            Text("d10").textSelectionAffinity(.automatic)
            Text("d11").touchBar { Text("tb") }.touchBarCustomizationLabel(Text("l")).touchBarItemPresence(.required("r")).touchBarItemPrincipal(true)
            Text("d12").accessibilityLabeledPair(role: .label, id: 1, in: Namespace().wrappedValue)
            Text("d13").accessibilityLinkedGroup(id: 2, in: Namespace().wrappedValue)
            Text("d14").accessibilityRotorEntry(id: 3, in: Namespace().wrappedValue)
            Text("d15").accessibilityChildren { Text("ch") }.accessibilityRepresentation { Text("rep") }
        }.frame(width: 140, height: 200)
    }
}

struct ChartDesc: AXChartDescriptorRepresentable {
    func makeChartDescriptor() -> AXChartDescriptor { fatalError() }
}

@main
struct Main {
    static func main() {
        let r1 = _SwiftUIRenderer(width: 200, height: 200)
        _ = r1.render(StyleProbe())
        print("styles=count=\(r1.stats.styleApplications.count) names=\(r1.stats.styleApplications.map { $0.split(separator: ":").first.map(String.init) ?? "" }.sorted()) texts=\(r1.stats.texts)")

        let r2 = _SwiftUIRenderer(width: 60, height: 20)
        _ = r2.render(EnvObjProbe())
        print("envobj=\(r2.stats.envObjects)")

        let r3 = _SwiftUIRenderer(width: 80, height: 80)
        _ = r3.render(GestureProbe())
        print("gesture=\(r3.stats.gestureModifiers)")

        let r4 = _SwiftUIRenderer(width: 60, height: 20)
        _ = r4.render(TxnProbe())
        print("txn=\(r4.stats.transactions)")

        let r5 = _SwiftUIRenderer(width: 80, height: 80)
        _ = r5.render(A11yProbe())
        print("a11y=actions=\(r5.stats.a11yActionCount) traits=\(r5.stats.accessibilityTraits.count) labels=\(r5.stats.accessibilityLabels)")

        let r6 = _SwiftUIRenderer(width: 100, height: 60)
        _ = r6.render(SheetProbe())
        print("sheet=action=\(r6.stats.actionSheets) alerts=\(r6.stats.alerts)")

        let r7 = _SwiftUIRenderer(width: 120, height: 80)
        _ = r7.render(PrefProbe())
        print("pref=\(r7.stats.prefValuesRendered.sorted()) texts=\(r7.stats.texts)")

        let r8 = _SwiftUIRenderer(width: 120, height: 100)
        _ = r8.render(RowProbe())
        print("row=sep=\(r8.stats.rowSeparators) insets=\(r8.stats.listModifiers) nav=\(r8.stats.navTitles)")

        let r9 = _SwiftUIRenderer(width: 140, height: 200)
        _ = r9.render(Misc3Probe())
        print("misc3=fg=\(r9.stats.foregroundStyles) eq=\(r9.stats.texts.contains("eq")) events=\(r9.stats.eventModifiers.count) traits=\(r9.stats.accessibilityTraits.count)")
        print("P273F_TEST_DONE")
    }
}
