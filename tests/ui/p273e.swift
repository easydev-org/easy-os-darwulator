import Foundation
import CoreGraphics
import AppKit
import SwiftUI

struct MatchedProbe: View {
    @Namespace private var ns
    var body: some View {
        HStack(spacing: 0) {
            Color.red.frame(width: 20, height: 20).matchedGeometryEffect(id: "a", in: ns)
            Color.blue.frame(width: 20, height: 20).matchedGeometryEffect(id: "a", in: ns, isSource: false)
            Color.green.frame(width: 10, height: 10).matchedTransitionSource(id: "b", in: ns)
        }.frame(width: 60, height: 20)
    }
}

struct SensoryProbe: View {
    var body: some View {
        VStack {
            Text("s1").sensoryFeedback(.success, trigger: 1)
            Text("s2").sensoryFeedback(trigger: 2) { _, _ in .warning }
            Text("s3").sensoryFeedback(.selection, trigger: 3) { _, _ in true }
        }.frame(width: 60, height: 60)
    }
}

struct ListProbe: View {
    var body: some View {
        List {
            Text("row1")
                .listRowBackground(Color.yellow)
                .listRowSeparator(.hidden)
                .listRowSeparatorTint(.red)
                .listRowSpacing(4)
                .listRowPlatterColor(.green)
                .listRowInsets(EdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4))
                .listRowHoverEffectDisabled()
                .listItemTint(.fixed(.red))
            Text("row2").listRowHoverEffect(nil)
            Section("sec") {
                Text("row3")
            }
            .listSectionSpacing(.compact)
            .listSectionSeparator(.hidden)
            .listSectionSeparatorTint(.blue)
        }
        .scrollContentBackground(.hidden)
        .frame(width: 80, height: 120)
    }
}

struct GridProbe: View {
    var body: some View {
        Grid(horizontalSpacing: 2, verticalSpacing: 2) {
            GridRow {
                Text("g1").gridColumnAlignment(.leading)
                Text("g2").gridCellColumns(2)
            }
            GridRow {
                Text("g3").gridCellAnchor(.topLeading)
                Text("g4").gridCellUnsizedAxes(.vertical)
            }
        }.frame(width: 100, height: 40)
    }
}

struct Misc2Probe: View {
    @FocusState private var sf: Bool
    var body: some View {
        VStack(spacing: 0) {
            Text("h").hoverEffect(.automatic).hoverEffectDisabled(false)
            Image(systemName: "star").symbolVariant(.fill)
            Text("ct").contentTransition(.opacity)
            Text("p").previewLayout(.sizeThatFits).previewDevice("iPhone").previewDisplayName("n").previewContext(PreviewContext())
            Text("w").windowResizeBehavior(.disabled).windowMinimizeBehavior(.disabled)
            Text("w2").windowDismissBehavior(.disabled).windowToolbarFullScreenVisibility(.onHover)
            Text("n").navigationBarHidden(true).navigationBarBackButtonHidden(true).navigationSplitViewColumnWidth(120)
            Text("f").focusedValue(\.focusedString, "x").focusedSceneValue(\.focusedString, "y")
            Text("f2").prefersDefaultFocus(true, in: Namespace().wrappedValue)
            Text("sc").scrollIndicatorsFlash(onAppear: true).searchFocused($sf)
            Text("sc2").searchPresentationToolbarBehavior(.automatic)
            Text("sb").tabViewCustomization(nil).toolbarItemHidden(true)
            Text("sb2").toolbarBackgroundVisibility(.hidden, for: .automatic).tableColumnHeaders(.hidden)
            Text("mn").menuIndicator(.hidden).menuOrder(.fixed)
            Text("mn2").menuButtonStyle(BorderedButtonStyle()).menuActionDismissBehavior(.disabled)
            Text("fd").fileDialogBrowserOptions([.includeHiddenFiles]).fileDialogConfirmationLabel("ok")
            Text("fd2").fileDialogCustomizationID("id").fileDialogDefaultDirectory(nil)
            Text("fd3").fileDialogImportsUnresolvedAliases(false).fileDialogMessage(Text("m"))
            Text("fd4").fileExporterFilenameLabel(Text("f"))
            Text("ev").onGeometryChange(for: CGSize.self) { $0.size } action: { _ in }
                .onScrollGeometryChange(for: CGFloat.self) { $0.contentSize.width } action: { _, _ in }
            Text("ev2").onScrollPhaseChange { _, _ in }
            Text("ev3").onScrollTargetVisibilityChange(idType: Int.self, threshold: 0.5) { _ in }
            Text("ev4").onScrollVisibilityChange(threshold: 0.5) { _ in }.onContinuousHover { _ in }
            Text("ev5").onDeleteCommand {}.onExitCommand {}.onPlayPauseCommand {}
            Text("ev6").onKeyPress(.space) { .handled }
            Text("ev7").onReceive(Just(1)) { _ in }
            Text("x").pointerStyle(nil).pointerVisibility(.hidden).geometryGroup()
            Text("x2").backgroundStyle(Color.red).luminanceToAlpha().materialActiveAppearance(.automatic)
            Text("x3").modifierKeyAlternate(.option) { Text("alt") }
            Text("x4").moveDisabled(true).deleteDisabled(true).replaceDisabled(true)
            Text("x5").findDisabled(true).findNavigator(isPresented: .constant(false))
            Text("x6").submitScope(true).statusBarHidden(true)
            Text("x7").speechAdjustedPitch(0.1).speechAlwaysIncludesPunctuation(true)
            Text("x8").speechAnnouncementsQueued(true).speechSpellsOutCharacters(true)
            Text("x9").headerProminence(.increased).alternatingRowBackgrounds(.enabled)
            Text("x10").defaultAppStorage(UserDefaults())
            Text("x11").colorEffect(Shader(function: ShaderFunction(name: "x")), isEnabled: true)
            Text("x12").distortionEffect(Shader(function: ShaderFunction(name: "x")), maxSampleOffset: .zero)
            Text("x13").layerEffect(Shader(function: ShaderFunction(name: "x")), maxSampleOffset: .zero)
            Text("x14").typesettingLanguage(.init(identifier: "en")).allowedDynamicRange(.high)
            Text("x15").flipsForRightToLeftLayoutDirection(false).layoutDirectionBehavior(.mirrors)
            Text("x16").springLoadingBehavior(.enabled).persistentSystemOverlays(.automatic)
            Text("x17").defersSystemGestures(on: .all).invalidatableContent()
            Text("x18").typeSelectEquivalent(Text("x")).horizontalRadioGroupLayout()
            Text("x19").supportedVolumeViewpoints(.front).onVolumeViewpointChange { _, _ in }
            Text("x20").digitalCrownAccessory { Text("dc") }.digitalCrownRotation(.constant(0.0))
            Text("x21").pageCommand(value: .constant(0), in: 0...3).onModifierKeysChanged { _, _ in }
            Text("x22").copyable(["x"]).cuttable(for: String.self) { _ in [] }
            Text("x23").pasteDestination(for: String.self) { _ in }.itemProvider { nil }
            Text("x24").exportableToServices(["a"]) { _ in true }
            Text("x25").exportsItemProviders([]) { [] } onEdit: { _ in true }
            Text("x26").importableFromServices(for: String.self) { _ in true }
            Text("x27").importsItemProviders([]) { _ in true }
            Text("x28").handlesExternalEvents(preferring: ["a"], allowing: ["b"]).onOpenURL { _ in }
            Text("x29").writingToolsBehavior(.automatic).textContentType(.none)
            Text("x30").textInputCompletion("c").textInputSuggestions([IdentItem(id: 1)]) { s in Text("\(s.id)") }
        }.frame(width: 120, height: 200)
    }
}

struct PreviewContext: SwiftUI.PreviewContext {
    subscript<Key>(key: Key.Type) -> Key.Value where Key: SwiftUI.PreviewContextKey { Key.defaultValue }
}
private struct IdentItem: Identifiable { let id: Int }
private struct FocusKey: FocusedValueKey { typealias Value = String }
extension FocusedValues {
    var focusedString: String? {
        get { self[FocusKey.self] }
        set { self[FocusKey.self] = newValue }
    }
}

@main
struct Main {
    static func main() {
        let r1 = _SwiftUIRenderer(width: 60, height: 20)
        _ = r1.render(MatchedProbe())
        print("matched=geo=\(r1.stats.matchedGeometries) src=\(r1.stats.matchedSources)")

        let r2 = _SwiftUIRenderer(width: 60, height: 60)
        _ = r2.render(SensoryProbe())
        print("sensory=\(r2.stats.sensoryFeedbacks)")

        let r3 = _SwiftUIRenderer(width: 80, height: 120)
        let c3 = r3.render(ListProbe())
        print("list=mods=\(r3.stats.listModifiers.count) rowBg=\(r3.stats.listRowBackgrounds) scbg=\(r3.stats.scrollContentBackgrounds) yellow=\(c3.ops.contains { $0.name == "setFillColor" && $0.args.count >= 4 && $0.args[0] > 0.9 && $0.args[1] > 0.9 && $0.args[2] < 0.1 })")

        let r4 = _SwiftUIRenderer(width: 100, height: 40)
        _ = r4.render(GridProbe())
        print("grid=\(r4.stats.gridModifiers)")

        let r5 = _SwiftUIRenderer(width: 120, height: 200)
        _ = r5.render(Misc2Probe())
        print("misc2=preview=\(r5.stats.previewModifiers.count) win=\(r5.stats.windowModifiers2.count) nav=\(r5.stats.navigationModifiers.count) focus=\(r5.stats.focusValues.count) geom=\(r5.stats.geometryChanges) hover=\(r5.stats.hoverCalls) cmd=\(r5.stats.commandCalls)")
        print("misc2=scroll=\(r5.stats.scrollModifiers.count) events=\(r5.stats.eventModifiers.count) effects=\(r5.stats.effectModifiers.filter { $0.hasPrefix("symbolVariant") || $0.hasPrefix("contentTransition") }.count)")
        print("P273E_TEST_DONE")
    }
}
