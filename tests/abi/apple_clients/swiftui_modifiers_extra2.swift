// P27.3z+25: Apple-SDK client for the second large modifier batch:
// matchedGeometryEffect/matchedTransitionSource, sensoryFeedback, swipeActions,
// listRow*/listSection*, gridCell*/gridColumnAlignment, hoverEffect*,
// symbolVariant, contentTransition, preview*, window*, navigation*,
// focusedValue/focusedSceneValue, scroll*Change, onGeometryChange,
// onContinuousHover, command/key handlers, pointer*, geometryGroup,
// backgroundStyle, luminanceToAlpha, modifierKeyAlternate, move/delete/
// replace/find disabled, submitScope, speech*, headerProminence,
// alternatingRowBackgrounds, defaultAppStorage, typesettingLanguage,
// allowedDynamicRange, flipsForRightToLeftLayoutDirection,
// layoutDirectionBehavior, springLoadingBehavior, persistentSystemOverlays,
// invalidatableContent, typeSelectEquivalent, horizontalRadioGroupLayout,
// onModifierKeysChanged, copyable/cuttable/pasteDestination/itemProvider,
// exportableToServices/exportsItemProviders/importableFromServices/
// importsItemProviders, handlesExternalEvents, onOpenURL, writingToolsBehavior,
// textContentType, textInputCompletion, textInputSuggestions.
import SwiftUI
import CoreGraphics
import UniformTypeIdentifiers

private struct Mod2Key: FocusedValueKey { typealias Value = String }
private struct Mod2LayoutKey: LayoutValueKey { static let defaultValue: Int = 0 }
private struct Mod2Item: Identifiable { let id: Int }

extension FocusedValues {
    var mod2String: String? {
        get { self[Mod2Key.self] }
        set { self[Mod2Key.self] = newValue }
    }
}

struct ModifiersExtra2Probe: View {
    @Namespace private var ns
    @State private var flag = true
    @State private var text = "x"
    @FocusState private var sf: Bool

    var body: some View {
        VStack(spacing: 2) {
            Text("mg").matchedGeometryEffect(id: "a", in: ns)
            Text("mg2").matchedGeometryEffect(id: "a", in: ns, properties: .frame, anchor: .center, isSource: false)
            Text("mt").matchedTransitionSource(id: "b", in: ns)
            Text("sf1").sensoryFeedback(.success, trigger: 1)
            Text("sf2").sensoryFeedback(.impact, trigger: 2) { _, _ in true }
            Text("sf3").sensoryFeedback(trigger: 3) { _, _ in .warning }
            List {
                Text("r1")
                    .listRowBackground(Color.yellow)
                    .listRowSeparator(.hidden)
                    .listRowSeparatorTint(.red)
                    .listRowInsets(EdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4))
                    .listItemTint(.fixed(.red))
                Text("r2").swipeActions(edge: .trailing, allowsFullSwipe: true) { Button("del") {} }
                Section("sec") { Text("r3") }
                    .listSectionSeparator(.hidden)
                    .listSectionSeparatorTint(.blue)
            }
            .scrollContentBackground(.hidden)
            Grid(horizontalSpacing: 2, verticalSpacing: 2) {
                GridRow {
                    Text("g1").gridColumnAlignment(.leading)
                    Text("g2").gridCellColumns(2)
                }
                GridRow {
                    Text("g3").gridCellAnchor(.topLeading)
                    Text("g4").gridCellUnsizedAxes(.vertical)
                }
            }
            Image(systemName: "star").symbolVariant(.fill)
            Text("ct").contentTransition(.opacity)
            Text("p").previewLayout(.sizeThatFits).previewDevice("iPhone").previewDisplayName("n").previewContext(Mod2Context())
            Text("w").windowResizeBehavior(.disabled).windowMinimizeBehavior(.disabled)
            Text("w2").windowDismissBehavior(.disabled)
            Text("n").navigationBarBackButtonHidden(true).navigationSplitViewColumnWidth(120)
            Text("f").focusedValue(\.mod2String, "x").focusedSceneValue(\.mod2String, "y")
            Text("f2").prefersDefaultFocus(true, in: ns)
            Text("sc").scrollIndicatorsFlash(onAppear: true).searchFocused($sf)
            Text("sc2").searchPresentationToolbarBehavior(.automatic)
            Text("sb").tabViewCustomization(nil).toolbarItemHidden(true)
            Text("sb2").tableColumnHeaders(.hidden)
            Text("mn").menuIndicator(.hidden).menuOrder(.fixed).menuActionDismissBehavior(.automatic)
            Text("fd").fileDialogBrowserOptions([.includeHiddenFiles]).fileDialogConfirmationLabel("ok")
            Text("fd2").fileDialogCustomizationID("id").fileDialogDefaultDirectory(nil)
            Text("fd3").fileDialogImportsUnresolvedAliases(false).fileDialogMessage(Text("m"))
            Text("fd4").fileExporterFilenameLabel(Text("f"))
            Text("ev").onGeometryChange(for: CGSize.self) { $0.size } action: { _ in }
                .onScrollGeometryChange(for: CGFloat.self) { $0.contentSize.width } action: { _, _ in }
            Text("ev2").onScrollPhaseChange { _, _ in }
            Text("ev3").onScrollTargetVisibilityChange(idType: Int.self, threshold: 0.5) { _ in }
            Text("ev4").onScrollVisibilityChange(threshold: 0.5) { _ in }.onContinuousHover { _ in }
            Text("ev5").onDeleteCommand {}.onExitCommand {}
            Text("ev6").onKeyPress(.space) { .handled }
            Text("x").pointerStyle(nil).pointerVisibility(.hidden).geometryGroup()
            Text("x2").backgroundStyle(Color.red).luminanceToAlpha().materialActiveAppearance(.automatic)
            Text("x3").modifierKeyAlternate(.option) { Text("alt") }
            Text("x4").moveDisabled(true).deleteDisabled(true)
            Text("x5")
            Text("x6").submitScope(true).speechAdjustedPitch(0.1).speechAlwaysIncludesPunctuation(true)
            Text("x7").speechAnnouncementsQueued(true).speechSpellsOutCharacters(true)
            Text("x8").headerProminence(.increased).alternatingRowBackgrounds(.enabled)
            Text("x9").defaultAppStorage(UserDefaults())
            Text("x10").typesettingLanguage(.init(identifier: "en")).allowedDynamicRange(.high)
            Text("x11").flipsForRightToLeftLayoutDirection(false).layoutDirectionBehavior(.mirrors)
            Text("x12").springLoadingBehavior(.enabled).persistentSystemOverlays(.automatic)
            Text("x13").invalidatableContent().typeSelectEquivalent(Text("x")).horizontalRadioGroupLayout()
            Text("x14").onModifierKeysChanged { _, _ in }.copyable(["x"])
            Text("x15").pasteDestination(for: String.self) { _ in }.itemProvider { nil }
            Text("x16").exportableToServices(["a"]) { _ in true }
            Text("x17").exportsItemProviders([]) { [] } onEdit: { _ in true }
            Text("x18").importableFromServices(for: String.self) { _ in true }
            Text("x19").importsItemProviders([]) { _ in true }
            Text("x20").handlesExternalEvents(preferring: ["a"], allowing: ["b"]).onOpenURL { _ in }
            Text("x21").writingToolsBehavior(.automatic).textContentType(.none)
            Text("x22").textInputCompletion("c").textInputSuggestions([Mod2Item(id: 1)]) { s in Text("\(s.id)") }
        }
        .frame(width: 120, height: 200)
    }
}

private struct Mod2Context: PreviewContext {
    subscript<Key>(key: Key.Type) -> Key.Value where Key: PreviewContextKey { Key.defaultValue }
}
