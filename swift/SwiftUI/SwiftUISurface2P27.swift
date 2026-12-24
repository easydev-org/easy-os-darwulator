// P27.3z+16: SubviewsCollection View conformance, Scene/TabContent/Tab
// extensions, result-builder multi-argument buildBlock, table/tab modifiers
// and remaining small surface gaps.

// ---- SubviewsCollection / SubviewsCollectionSlice: View --------------------

extension SubviewsCollection: View, _SwiftUIViewNode {
    public typealias Body = Never
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Group")
        for e in elements { n.add(e.node) }
        return n
    }
}
extension SubviewsCollectionSlice: View, _SwiftUIViewNode {
    public typealias Body = Never
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Group")
        for e in elements { n.add(e.node) }
        return n
    }
}

// ---- Scene extensions ------------------------------------------------------

extension Scene {
    public func restorationBehavior(_ behavior: SceneRestorationBehavior) -> some Scene { return self }
    public func windowResizability(_ resizability: WindowResizability) -> some Scene { return self }
    public func windowLevel(_ level: WindowLevel) -> some Scene { return self }
    public func dialogIcon(_ icon: Image?) -> some Scene { return self }
    public func windowBackgroundDragBehavior(_ behavior: WindowInteractionBehavior) -> some Scene { return self }
    public func volumeWorldAlignment(_ behavior: WorldAlignmentBehavior) -> some Scene { return self }
    public func windowStyle<S: WindowStyle>(_ style: S) -> some Scene { return self }
    public func windowManagerRole(_ role: WindowManagerRole) -> some Scene { return self }
    public func defaultPosition(_ position: UnitPoint) -> some Scene { return self }
    public func defaultSize(_ size: CGSize) -> some Scene { return self }
    public func defaultSize(width: CGFloat, height: CGFloat) -> some Scene { return self }
    public func dialogSuppressionToggle(_ titleKey: LocalizedStringKey, isSuppressed: Binding<Bool>) -> some Scene { return self }
    @_disfavoredOverload public func dialogSuppressionToggle<S: StringProtocol>(_ title: S, isSuppressed: Binding<Bool>) -> some Scene { return self }
    public func dialogSuppressionToggle(_ label: Text, isSuppressed: Binding<Bool>) -> some Scene { return self }
    public func dialogSuppressionToggle(isSuppressed: Binding<Bool>) -> some Scene { return self }
    public func environment<V>(_ keyPath: WritableKeyPath<EnvironmentValues, V>, _ value: V) -> some Scene { return self }
    public func transformEnvironment<V>(_ keyPath: WritableKeyPath<EnvironmentValues, V>, transform: @escaping (inout V) -> Void) -> some Scene { return self }
    public func defaultAppStorage(_ store: UserDefaults) -> some Scene { return self }
    public func defaultLaunchBehavior(_ behavior: SceneLaunchBehavior) -> some Scene { return self }
    public func defaultWindowPlacement(_ makePlacement: @escaping (_ content: WindowLayoutRoot, _ context: WindowPlacementContext) -> WindowPlacement) -> some Scene { return self }
    public func windowIdealPlacement(_ makePlacement: @escaping (_ content: WindowLayoutRoot, _ context: WindowPlacementContext) -> WindowPlacement) -> some Scene { return self }
    public func windowIdealSize(_ idealSize: WindowIdealSize) -> some Scene { return self }
    public func handlesExternalEvents(matching conditions: Set<String>) -> some Scene { return self }
    public func persistentSystemOverlays(_ preferredVisibility: Visibility) -> some Scene { return self }
    public func environment<T: AnyObject & Observation.Observable>(_ object: T?) -> some Scene { return self }
    public func environmentObject<T: ObservableObject>(_ object: T) -> some Scene { return self }
    public func menuBarExtraStyle<S: MenuBarExtraStyle>(_ style: S) -> some Scene { return self }
    public func dialogSeverity(_ severity: DialogSeverity) -> some Scene { return self }
    public func backgroundTask<D: Sendable, R: Sendable>(_ task: BackgroundTask<D, R>, action: @escaping @Sendable (D) async -> R) -> some Scene { return self }
    public func windowToolbarStyle<S: WindowToolbarStyle>(_ style: S) -> some Scene { return self }
    public func onChange<V: Equatable>(of value: V, perform action: @escaping (_ newValue: V) -> Void) -> some Scene { return self }
    public func onChange<V: Equatable>(of value: V, initial: Bool = false, _ action: @escaping (_ oldValue: V, _ newValue: V) -> Void) -> some Scene { return self }
    public func onChange<V: Equatable>(of value: V, initial: Bool = false, _ action: @escaping () -> Void) -> some Scene { return self }
    public func keyboardShortcut(_ key: KeyEquivalent, modifiers: EventModifiers = .command, localization: KeyboardShortcut.Localization = .automatic) -> some Scene { return self }
    public func keyboardShortcut(_ shortcut: KeyboardShortcut?) -> some Scene { return self }
    public func windowToolbarLabelStyle(fixed: ToolbarLabelStyle) -> some Scene { return self }
    public func windowToolbarLabelStyle(_ toolbarLabelStyle: Binding<ToolbarLabelStyle>) -> some Scene { return self }
}

// ---- TabContent / Tab extensions -------------------------------------------

public struct _ModifiedTabContent<Content: TabContent>: TabContent {
    public typealias TabValue = Content.TabValue
    public typealias Body = _ModifiedTabContent<Content>
    public let content: Content
    public var body: _ModifiedTabContent<Content> { return self }
    public init(_ content: Content) { self.content = content }
}
extension TabContent {
    public func customizationBehavior(_ behavior: TabCustomizationBehavior, for placements: AdaptableTabBarPlacement...) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    public func customizationID(_ id: String) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    public func defaultVisibility(_ visibility: Visibility, for placements: AdaptableTabBarPlacement...) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    public func hidden(_ hidden: Bool = true) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    public func tabPlacement(_ placement: TabPlacement) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    public func sectionActions<Content: View>(@ViewBuilder content: () -> Content) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    public func springLoadingBehavior(_ behavior: SpringLoadingBehavior) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    public func badge(_ count: Int) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    public func badge(_ label: Text?) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    public func badge(_ key: LocalizedStringKey) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    @_disfavoredOverload public func badge<S: StringProtocol>(_ label: S) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    public func accessibilityLabel(_ label: Text, isEnabled: Bool = true) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    public func accessibilityLabel(_ labelKey: LocalizedStringKey, isEnabled: Bool = true) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    @_disfavoredOverload public func accessibilityLabel<S: StringProtocol>(_ label: S, isEnabled: Bool = true) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    public func accessibilityHint(_ hint: Text, isEnabled: Bool = true) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    public func accessibilityHint(_ hintKey: LocalizedStringKey, isEnabled: Bool = true) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    @_disfavoredOverload public func accessibilityHint<S: StringProtocol>(_ hint: S, isEnabled: Bool = true) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    public func accessibilityValue(_ valueDescription: Text, isEnabled: Bool = true) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    public func accessibilityValue(_ valueKey: LocalizedStringKey, isEnabled: Bool = true) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    @_disfavoredOverload public func accessibilityValue<S: StringProtocol>(_ value: S, isEnabled: Bool = true) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    public func accessibilityIdentifier(_ identifier: String, isEnabled: Bool = true) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    public func accessibilityInputLabels(_ inputLabels: [Text], isEnabled: Bool = true) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    public func accessibilityInputLabels(_ inputLabelKeys: [LocalizedStringKey], isEnabled: Bool = true) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    @_disfavoredOverload public func accessibilityInputLabels<S: StringProtocol>(_ inputLabels: [S], isEnabled: Bool = true) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    public func dropDestination<T: Transferable>(for payloadType: T.Type = T.self, action: @escaping ([T]) -> Void) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    public func contextMenu<M: View>(@ViewBuilder menuItems: () -> M) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    public func swipeActions<T: View>(edge: HorizontalEdge = .trailing, allowsFullSwipe: Bool = true, @ViewBuilder content: () -> T) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    public func popover<Content: View>(isPresented: Binding<Bool>, attachmentAnchor: PopoverAttachmentAnchor = .rect(Anchor<CGRect>.Source(CGRect.zero)), arrowEdge: Edge? = nil, @ViewBuilder content: @escaping () -> Content) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
    public func popover<Item: Identifiable, Content: View>(item: Binding<Item?>, attachmentAnchor: PopoverAttachmentAnchor = .rect(Anchor<CGRect>.Source(CGRect.zero)), arrowEdge: Edge? = nil, @ViewBuilder content: @escaping (Item) -> Content) -> some TabContent<Self.TabValue> { return _ModifiedTabContent(self) }
}

// ---- Result-builder multi-argument buildBlock ------------------------------

extension AccessibilityRotorContentBuilder {
    public static func buildBlock<C0: AccessibilityRotorContent, C1: AccessibilityRotorContent>(_ c0: C0, _ c1: C1) -> some AccessibilityRotorContent { return c0 }
    public static func buildBlock<C0: AccessibilityRotorContent, C1: AccessibilityRotorContent, C2: AccessibilityRotorContent>(_ c0: C0, _ c1: C1, _ c2: C2) -> some AccessibilityRotorContent { return c0 }
    public static func buildBlock<C0: AccessibilityRotorContent, C1: AccessibilityRotorContent, C2: AccessibilityRotorContent, C3: AccessibilityRotorContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3) -> some AccessibilityRotorContent { return c0 }
    public static func buildBlock<C0: AccessibilityRotorContent, C1: AccessibilityRotorContent, C2: AccessibilityRotorContent, C3: AccessibilityRotorContent, C4: AccessibilityRotorContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4) -> some AccessibilityRotorContent { return c0 }
    public static func buildBlock<C0: AccessibilityRotorContent, C1: AccessibilityRotorContent, C2: AccessibilityRotorContent, C3: AccessibilityRotorContent, C4: AccessibilityRotorContent, C5: AccessibilityRotorContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5) -> some AccessibilityRotorContent { return c0 }
    public static func buildBlock<C0: AccessibilityRotorContent, C1: AccessibilityRotorContent, C2: AccessibilityRotorContent, C3: AccessibilityRotorContent, C4: AccessibilityRotorContent, C5: AccessibilityRotorContent, C6: AccessibilityRotorContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6) -> some AccessibilityRotorContent { return c0 }
    public static func buildBlock<C0: AccessibilityRotorContent, C1: AccessibilityRotorContent, C2: AccessibilityRotorContent, C3: AccessibilityRotorContent, C4: AccessibilityRotorContent, C5: AccessibilityRotorContent, C6: AccessibilityRotorContent, C7: AccessibilityRotorContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7) -> some AccessibilityRotorContent { return c0 }
    public static func buildBlock<C0: AccessibilityRotorContent, C1: AccessibilityRotorContent, C2: AccessibilityRotorContent, C3: AccessibilityRotorContent, C4: AccessibilityRotorContent, C5: AccessibilityRotorContent, C6: AccessibilityRotorContent, C7: AccessibilityRotorContent, C8: AccessibilityRotorContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7, _ c8: C8) -> some AccessibilityRotorContent { return c0 }
    public static func buildBlock<C0: AccessibilityRotorContent, C1: AccessibilityRotorContent, C2: AccessibilityRotorContent, C3: AccessibilityRotorContent, C4: AccessibilityRotorContent, C5: AccessibilityRotorContent, C6: AccessibilityRotorContent, C7: AccessibilityRotorContent, C8: AccessibilityRotorContent, C9: AccessibilityRotorContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7, _ c8: C8, _ c9: C9) -> some AccessibilityRotorContent { return c0 }
}
extension ToolbarContentBuilder {
    public static func buildBlock<C0: ToolbarContent, C1: ToolbarContent>(_ c0: C0, _ c1: C1) -> some ToolbarContent { return c0 }
    public static func buildBlock<C0: ToolbarContent, C1: ToolbarContent, C2: ToolbarContent>(_ c0: C0, _ c1: C1, _ c2: C2) -> some ToolbarContent { return c0 }
    public static func buildBlock<C0: ToolbarContent, C1: ToolbarContent, C2: ToolbarContent, C3: ToolbarContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3) -> some ToolbarContent { return c0 }
    public static func buildBlock<C0: ToolbarContent, C1: ToolbarContent, C2: ToolbarContent, C3: ToolbarContent, C4: ToolbarContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4) -> some ToolbarContent { return c0 }
    public static func buildBlock<C0: ToolbarContent, C1: ToolbarContent, C2: ToolbarContent, C3: ToolbarContent, C4: ToolbarContent, C5: ToolbarContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5) -> some ToolbarContent { return c0 }
    public static func buildBlock<C0: ToolbarContent, C1: ToolbarContent, C2: ToolbarContent, C3: ToolbarContent, C4: ToolbarContent, C5: ToolbarContent, C6: ToolbarContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6) -> some ToolbarContent { return c0 }
    public static func buildBlock<C0: ToolbarContent, C1: ToolbarContent, C2: ToolbarContent, C3: ToolbarContent, C4: ToolbarContent, C5: ToolbarContent, C6: ToolbarContent, C7: ToolbarContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7) -> some ToolbarContent { return c0 }
    public static func buildBlock<C0: ToolbarContent, C1: ToolbarContent, C2: ToolbarContent, C3: ToolbarContent, C4: ToolbarContent, C5: ToolbarContent, C6: ToolbarContent, C7: ToolbarContent, C8: ToolbarContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7, _ c8: C8) -> some ToolbarContent { return c0 }
    public static func buildBlock<C0: ToolbarContent, C1: ToolbarContent, C2: ToolbarContent, C3: ToolbarContent, C4: ToolbarContent, C5: ToolbarContent, C6: ToolbarContent, C7: ToolbarContent, C8: ToolbarContent, C9: ToolbarContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7, _ c8: C8, _ c9: C9) -> some ToolbarContent { return c0 }
    public static func buildLimitedAvailability<Content: ToolbarContent>(_ content: Content) -> some ToolbarContent { return content }
}
extension CommandsBuilder {
    public static func buildBlock<C0: Commands, C1: Commands, C2: Commands, C3: Commands, C4: Commands>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4) -> AnyCommands { return AnyCommands() }
    public static func buildBlock<C0: Commands, C1: Commands, C2: Commands, C3: Commands, C4: Commands, C5: Commands>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5) -> AnyCommands { return AnyCommands() }
    public static func buildBlock<C0: Commands, C1: Commands, C2: Commands, C3: Commands, C4: Commands, C5: Commands, C6: Commands>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6) -> AnyCommands { return AnyCommands() }
    public static func buildBlock<C0: Commands, C1: Commands, C2: Commands, C3: Commands, C4: Commands, C5: Commands, C6: Commands, C7: Commands>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7) -> AnyCommands { return AnyCommands() }
    public static func buildBlock<C0: Commands, C1: Commands, C2: Commands, C3: Commands, C4: Commands, C5: Commands, C6: Commands, C7: Commands, C8: Commands>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7, _ c8: C8) -> AnyCommands { return AnyCommands() }
    public static func buildBlock<C0: Commands, C1: Commands, C2: Commands, C3: Commands, C4: Commands, C5: Commands, C6: Commands, C7: Commands, C8: Commands, C9: Commands>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7, _ c8: C8, _ c9: C9) -> AnyCommands { return AnyCommands() }
    public static func buildLimitedAvailability<C: Commands>(_ content: C) -> some Commands { return content }
}
extension TabContentBuilder {
    public static func buildBlock<C0: TabContent, C1: TabContent, C2: TabContent, C3: TabContent, C4: TabContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4) -> AnyTabContent<TabValue> where TabValue == C0.TabValue, C0.TabValue == C1.TabValue, C1.TabValue == C2.TabValue, C2.TabValue == C3.TabValue, C3.TabValue == C4.TabValue { return AnyTabContent<TabValue>() }
    public static func buildBlock<C0: TabContent, C1: TabContent, C2: TabContent, C3: TabContent, C4: TabContent, C5: TabContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5) -> AnyTabContent<TabValue> where TabValue == C0.TabValue, C0.TabValue == C1.TabValue, C1.TabValue == C2.TabValue, C2.TabValue == C3.TabValue, C3.TabValue == C4.TabValue, C4.TabValue == C5.TabValue { return AnyTabContent<TabValue>() }
    public static func buildBlock<C0: TabContent, C1: TabContent, C2: TabContent, C3: TabContent, C4: TabContent, C5: TabContent, C6: TabContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6) -> AnyTabContent<TabValue> where TabValue == C0.TabValue, C0.TabValue == C1.TabValue, C1.TabValue == C2.TabValue, C2.TabValue == C3.TabValue, C3.TabValue == C4.TabValue, C4.TabValue == C5.TabValue, C5.TabValue == C6.TabValue { return AnyTabContent<TabValue>() }
    public static func buildBlock<C0: TabContent, C1: TabContent, C2: TabContent, C3: TabContent, C4: TabContent, C5: TabContent, C6: TabContent, C7: TabContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7) -> AnyTabContent<TabValue> where TabValue == C0.TabValue, C0.TabValue == C1.TabValue, C1.TabValue == C2.TabValue, C2.TabValue == C3.TabValue, C3.TabValue == C4.TabValue, C4.TabValue == C5.TabValue, C5.TabValue == C6.TabValue, C6.TabValue == C7.TabValue { return AnyTabContent<TabValue>() }
    public static func buildBlock<C0: TabContent, C1: TabContent, C2: TabContent, C3: TabContent, C4: TabContent, C5: TabContent, C6: TabContent, C7: TabContent, C8: TabContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7, _ c8: C8) -> AnyTabContent<TabValue> where TabValue == C0.TabValue, C0.TabValue == C1.TabValue, C1.TabValue == C2.TabValue, C2.TabValue == C3.TabValue, C3.TabValue == C4.TabValue, C4.TabValue == C5.TabValue, C5.TabValue == C6.TabValue, C6.TabValue == C7.TabValue, C7.TabValue == C8.TabValue { return AnyTabContent<TabValue>() }
    public static func buildBlock<C0: TabContent, C1: TabContent, C2: TabContent, C3: TabContent, C4: TabContent, C5: TabContent, C6: TabContent, C7: TabContent, C8: TabContent, C9: TabContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7, _ c8: C8, _ c9: C9) -> AnyTabContent<TabValue> where TabValue == C0.TabValue, C0.TabValue == C1.TabValue, C1.TabValue == C2.TabValue, C2.TabValue == C3.TabValue, C3.TabValue == C4.TabValue, C4.TabValue == C5.TabValue, C5.TabValue == C6.TabValue, C6.TabValue == C7.TabValue, C7.TabValue == C8.TabValue, C8.TabValue == C9.TabValue { return AnyTabContent<TabValue>() }
}
extension TableColumnBuilder {
    public static func buildBlock<C0: TableColumnContent, C1: TableColumnContent>(_ c0: C0, _ c1: C1) -> TupleTableColumnContent<RowValue, Sort, (C0, C1)> where RowValue == C0.TableRowValue, C0.TableRowValue == C1.TableRowValue, Sort == C0.TableColumnSortComparator, C0.TableColumnSortComparator == C1.TableColumnSortComparator { return TupleTableColumnContent((c0, c1), valueType: RowValue.self, sortType: Sort.self) }
    public static func buildBlock<C0: TableColumnContent, C1: TableColumnContent, C2: TableColumnContent>(_ c0: C0, _ c1: C1, _ c2: C2) -> TupleTableColumnContent<RowValue, Sort, (C0, C1, C2)> where RowValue == C0.TableRowValue, C0.TableRowValue == C1.TableRowValue, C1.TableRowValue == C2.TableRowValue, Sort == C0.TableColumnSortComparator, C0.TableColumnSortComparator == C1.TableColumnSortComparator, C1.TableColumnSortComparator == C2.TableColumnSortComparator { return TupleTableColumnContent((c0, c1, c2), valueType: RowValue.self, sortType: Sort.self) }
    public static func buildBlock<C0: TableColumnContent, C1: TableColumnContent, C2: TableColumnContent, C3: TableColumnContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3) -> TupleTableColumnContent<RowValue, Sort, (C0, C1, C2, C3)> where RowValue == C0.TableRowValue, C0.TableRowValue == C1.TableRowValue, C1.TableRowValue == C2.TableRowValue, C2.TableRowValue == C3.TableRowValue, Sort == C0.TableColumnSortComparator, C0.TableColumnSortComparator == C1.TableColumnSortComparator, C1.TableColumnSortComparator == C2.TableColumnSortComparator, C2.TableColumnSortComparator == C3.TableColumnSortComparator { return TupleTableColumnContent((c0, c1, c2, c3), valueType: RowValue.self, sortType: Sort.self) }
    public static func buildBlock<C0: TableColumnContent, C1: TableColumnContent, C2: TableColumnContent, C3: TableColumnContent, C4: TableColumnContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4) -> TupleTableColumnContent<RowValue, Sort, (C0, C1, C2, C3, C4)> where RowValue == C0.TableRowValue, C0.TableRowValue == C1.TableRowValue, C1.TableRowValue == C2.TableRowValue, C2.TableRowValue == C3.TableRowValue, C3.TableRowValue == C4.TableRowValue, Sort == C0.TableColumnSortComparator, C0.TableColumnSortComparator == C1.TableColumnSortComparator, C1.TableColumnSortComparator == C2.TableColumnSortComparator, C2.TableColumnSortComparator == C3.TableColumnSortComparator, C3.TableColumnSortComparator == C4.TableColumnSortComparator { return TupleTableColumnContent((c0, c1, c2, c3, c4), valueType: RowValue.self, sortType: Sort.self) }
    public static func buildEither<T: TableColumnContent, F: TableColumnContent>(first: T) -> _ConditionalContent<T, F> where RowValue == T.TableRowValue, T.TableRowValue == F.TableRowValue, Sort == T.TableColumnSortComparator, T.TableColumnSortComparator == F.TableColumnSortComparator { return _ConditionalContent(storage: .trueContent(first)) }
    public static func buildEither<T: TableColumnContent, F: TableColumnContent>(second: F) -> _ConditionalContent<T, F> where RowValue == T.TableRowValue, T.TableRowValue == F.TableRowValue, Sort == T.TableColumnSortComparator, T.TableColumnSortComparator == F.TableColumnSortComparator { return _ConditionalContent(storage: .falseContent(second)) }
    public static func buildLimitedAvailability<C: TableColumnContent>(_ content: C) -> some TableColumnContent { return content }
}
extension TableRowBuilder {
    public static func buildEither<T: TableRowContent, F: TableRowContent>(first: T) -> _ConditionalContent<T, F> where Value == T.TableRowValue, T.TableRowValue == F.TableRowValue { return _ConditionalContent(storage: .trueContent(first)) }
    public static func buildEither<T: TableRowContent, F: TableRowContent>(second: F) -> _ConditionalContent<T, F> where Value == T.TableRowValue, T.TableRowValue == F.TableRowValue { return _ConditionalContent(storage: .falseContent(second)) }
    public static func buildIf<C: TableRowContent>(_ content: C?) -> C? where Value == C.TableRowValue { return content }
}
public protocol _LimitedAvailabilityWidgetMarker {}
public struct _LimitedAvailabilityWidgetPlaceholder: Widget, _LimitedAvailabilityWidgetMarker {
    public init() {}
    public typealias Body = EmptyWidgetConfiguration
    public var body: EmptyWidgetConfiguration { return EmptyWidgetConfiguration() }
}
extension WidgetBundleBuilder {
    public static func buildLimitedAvailability<C: Widget>(_ content: C) -> any Widget & _LimitedAvailabilityWidgetMarker { return _LimitedAvailabilityWidgetPlaceholder() }
}
public protocol _LimitedAvailabilitySceneMarker {}
public struct _LimitedAvailabilityScenePlaceholder: Scene, _LimitedAvailabilitySceneMarker {
    public init() {}
    public var _sceneNode: _SceneNode { return _SceneNode(kind: "Empty") }
}
extension SceneBuilder {
    public static func buildLimitedAvailability<S: Scene>(_ content: S) -> any Scene & _LimitedAvailabilitySceneMarker { return _LimitedAvailabilityScenePlaceholder() }
}

// ---- Table column / row content modifiers ----------------------------------

extension TableColumnContent {
    public func alignment(_ alignment: TableColumnAlignment) -> some TableColumnContent<Self.TableRowValue, Self.TableColumnSortComparator> { return self }
    public func customizationID(_ id: String) -> some TableColumnContent<Self.TableRowValue, Self.TableColumnSortComparator> { return self }
    public func disabledCustomizationBehavior(_ behavior: TableColumnCustomizationBehavior) -> some TableColumnContent<Self.TableRowValue, Self.TableColumnSortComparator> { return self }
}
extension TableColumn {
    public func alignment(_ alignment: TableColumnAlignment) -> some TableColumnContent<RowValue, Sort> { return self }
    public func customizationID(_ id: String) -> some TableColumnContent<RowValue, Sort> { return self }
    public func disabledCustomizationBehavior(_ behavior: TableColumnCustomizationBehavior) -> some TableColumnContent<RowValue, Sort> { return self }
    public func width() -> TableColumn<RowValue, Sort, Content, Label> { return self }
    public func width(_ width: CGFloat) -> TableColumn<RowValue, Sort, Content, Label> { return self }
    public func width(min: CGFloat? = nil, ideal: CGFloat, max: CGFloat? = nil) -> TableColumn<RowValue, Sort, Content, Label> { return self }
}
extension TableColumnForEach {
    public func alignment(_ alignment: TableColumnAlignment) -> some TableColumnContent<RowValue, Sort> { return self }
    public func customizationID(_ id: String) -> some TableColumnContent<RowValue, Sort> { return self }
    public func disabledCustomizationBehavior(_ behavior: TableColumnCustomizationBehavior) -> some TableColumnContent<RowValue, Sort> { return self }
}
extension TupleTableColumnContent {
    public func alignment(_ alignment: TableColumnAlignment) -> some TableColumnContent<RowValue, Sort> { return self }
    public func customizationID(_ id: String) -> some TableColumnContent<RowValue, Sort> { return self }
    public func disabledCustomizationBehavior(_ behavior: TableColumnCustomizationBehavior) -> some TableColumnContent<RowValue, Sort> { return self }
}
extension DynamicTableRowContent {
    public func dropDestination<T: Transferable>(for payloadType: T.Type = T.self, action: @escaping ([T]) -> Void) -> ModifiedContent<Self, OnInsertTableRowModifier> {
        return ModifiedContent(content: self, modifier: OnInsertTableRowModifier())
    }
}
extension ToolbarContent {
    public func hidden(_ hidden: Bool = true) -> some ToolbarContent { return self }
}

// ---- MatchedTransitionSourceConfiguration modifiers ------------------------

extension MatchedTransitionSourceConfiguration {
    public func background<S: ShapeStyle>(_ style: S, ignoresSafeAreaEdges edges: Edge.Set = .all) -> some MatchedTransitionSourceConfiguration { return self }
    public func clipShape<S: Shape>(_ shape: S, style: FillStyle = FillStyle()) -> some MatchedTransitionSourceConfiguration { return self }
    public func shadow(color: Color = Color(red: 0, green: 0, blue: 0, opacity: 0.33), radius: CGFloat, x: CGFloat = 0, y: CGFloat = 0) -> some MatchedTransitionSourceConfiguration { return self }
}
extension EmptyMatchedTransitionSourceConfiguration {
    public func background<S: ShapeStyle>(_ style: S, ignoresSafeAreaEdges edges: Edge.Set = .all) -> some MatchedTransitionSourceConfiguration { return self }
    public func clipShape<S: Shape>(_ shape: S, style: FillStyle = FillStyle()) -> some MatchedTransitionSourceConfiguration { return self }
    public func shadow(color: Color = Color(red: 0, green: 0, blue: 0, opacity: 0.33), radius: CGFloat, x: CGFloat = 0, y: CGFloat = 0) -> some MatchedTransitionSourceConfiguration { return self }
}

// ---- ShapeStyle opacity overloads ------------------------------------------

extension FillShapeStyle { public func opacity(_ opacity: Double) -> some ShapeStyle { return _OpacityShapeStyle(style: self, opacity: opacity) } }
extension LinkShapeStyle { public func opacity(_ opacity: Double) -> some ShapeStyle { return _OpacityShapeStyle(style: self, opacity: opacity) } }
extension PlaceholderTextShapeStyle { public func opacity(_ opacity: Double) -> some ShapeStyle { return _OpacityShapeStyle(style: self, opacity: opacity) } }
extension SelectionShapeStyle { public func opacity(_ opacity: Double) -> some ShapeStyle { return _OpacityShapeStyle(style: self, opacity: opacity) } }
extension WindowBackgroundShapeStyle { public func opacity(_ opacity: Double) -> some ShapeStyle { return _OpacityShapeStyle(style: self, opacity: opacity) } }

// ---- Misc types / aliases --------------------------------------------------

extension AccessibilityTechnologies {
    public typealias ArrayLiteralElement = AccessibilityTechnologies
    public typealias Element = AccessibilityTechnologies
}
extension FocusInteractions {
    public typealias ArrayLiteralElement = FocusInteractions
    public typealias Element = FocusInteractions
}
extension KeyPress.Phases {
    public typealias ArrayLiteralElement = KeyPress.Phases
    public typealias Element = KeyPress.Phases
    public var debugDescription: String { return "" }
}
extension KeyPress { public var debugDescription: String { return "" } }
extension SubmitTriggers {
    public typealias ArrayLiteralElement = SubmitTriggers
    public typealias Element = SubmitTriggers
}
extension FrameResizeDirection.Set {
    public typealias ArrayLiteralElement = FrameResizeDirection.Set.Element
    public typealias Element = FrameResizeDirection.Set
}
extension SearchSuggestionsPlacement.Set {
    public typealias ArrayLiteralElement = SearchSuggestionsPlacement.Set.Element
    public typealias Element = SearchSuggestionsPlacement.Set
}
extension BackgroundTask where Request == String, Response == Void {
    public static var urlSession: BackgroundTask<String, Void> {
        return BackgroundTask<String, Void> { _ in }
    }
}
extension BackgroundTask where Request == Void, Response == Void {
    public static func urlSession(_ session: Any) -> BackgroundTask<Void, Void> {
        return BackgroundTask<Void, Void> { _ in }
    }
}
extension BackgroundTask where Request == String, Response == Void {
    public static func urlSession(matching pattern: String) -> BackgroundTask<String, Void> {
        return BackgroundTask<String, Void> { _ in }
    }
}
extension ScrollTransitionConfiguration.Threshold {
    public static var hidden: ScrollTransitionConfiguration.Threshold { return ScrollTransitionConfiguration.Threshold(value: -1) }
    public func inset(by amount: Double) -> ScrollTransitionConfiguration.Threshold { return ScrollTransitionConfiguration.Threshold(value: value - amount) }
    public func interpolated(towards other: ScrollTransitionConfiguration.Threshold, amount: Double) -> ScrollTransitionConfiguration.Threshold {
        return ScrollTransitionConfiguration.Threshold(value: value + (other.value - value) * amount)
    }
}
extension FocusedBinding { public mutating func update() {} }
extension FocusedValue { public mutating func update() {} }
extension NSApplicationDelegateAdaptor { public mutating func update() {} }
extension AccessibilityActionKind {
    public init(named name: String) { self.init(rawValue: 0) }
}
extension Alert {
    public init(title: Text, message: Text? = nil, dismissButton: Alert.Button? = nil) {
        self.init(title: title, message: message, primaryButton: dismissButton ?? Alert.Button(Text("OK")), secondaryButton: nil)
    }
}
extension DragGesture.Value {
    public var velocity: CGSize { return CGSize(width: translation.width, height: translation.height) }
}
extension IndexedIdentifierCollection {
    public var last: Element? { return nil }
    public func last(where predicate: (Element) throws -> Bool) rethrows -> Element? { return nil }
    public func lastIndex(where predicate: (Element) throws -> Bool) rethrows -> Index? { return nil }
    public func formIndex(before i: inout Index) { i = index(before: i) }
}
extension TabViewCustomization {
    public subscript(sectionID sectionID: String) -> [String]? {
        get { return nil }
        set {}
    }
    public subscript(sidebarVisibility sectionID: String) -> Visibility {
        get { return .automatic }
        set {}
    }
}
extension TableColumnCustomization {
    public subscript(visibility id: String) -> Visibility {
        get { return .automatic }
        set {}
    }
}
extension DismissWindowAction {
    public func callAsFunction() {}
    public func callAsFunction(id: String, value: some Codable & Hashable) {}
}
extension NewDocumentAction {
    public func callAsFunction(_ document: some FileDocument) {}
    public func callAsFunction(contentType: UTType) {}
}
extension OpenDocumentAction {
    public func callAsFunction(at url: URL) {}
}
extension OpenWindowAction {
    public func callAsFunction(id: String, sharingBehavior: OpenWindowAction.SharingBehavior) async throws {}
    public func callAsFunction<D: Codable & Hashable>(id: String, value: D, sharingBehavior: OpenWindowAction.SharingBehavior) async throws {}
    public func callAsFunction<D: Codable & Hashable>(value: D, sharingBehavior: OpenWindowAction.SharingBehavior) async throws {}
}
extension ResetFocusAction {
    public func callAsFunction(in namespace: Namespace.ID) {}
}
extension NSViewControllerRepresentable {
    public typealias Body = Never
    public var body: Never { fatalError() }
    public static func dismantleNSViewController(_ nsViewController: NSViewControllerType, coordinator: Self.Coordinator) {}
    public func sizeThatFits(_ proposal: ProposedViewSize, nsViewController: NSViewControllerType, context: Self.Context) -> CGSize? { return nil }
}
extension NSViewRepresentable {
    public static func dismantleNSView(_ nsView: NSViewType, coordinator: Self.Coordinator) {}
    public func sizeThatFits(_ proposal: ProposedViewSize, nsView: NSViewType, context: Self.Context) -> CGSize? { return nil }
}
extension NSViewControllerRepresentableContext {
    public var transaction: Transaction { return Transaction() }
}
extension NSViewRepresentableContext {
    public var transaction: Transaction { return Transaction() }
}
extension GridLayout {
    public func callAsFunction<V: View>(@ViewBuilder _ content: () -> V) -> some View { return _LayoutCallView(content: content()) }
}
extension AccessibilityRotorEntry {
    public typealias Body = Never
    public var body: Never { fatalError() }
}
extension Alert {
    public static func != (lhs: Alert, rhs: Alert) -> Bool { return false }
}
extension DisplayProxy {
    public static func != (lhs: DisplayProxy, rhs: DisplayProxy) -> Bool { return false }
}
extension FocusedValues {
    public static func != (lhs: FocusedValues, rhs: FocusedValues) -> Bool { return false }
}
extension NavigationPath.CodableRepresentation {
    public static func != (lhs: NavigationPath.CodableRepresentation, rhs: NavigationPath.CodableRepresentation) -> Bool { return false }
}
extension SpatialEventCollection.Event {
    public static func != (lhs: SpatialEventCollection.Event, rhs: SpatialEventCollection.Event) -> Bool { return false }
}
extension BorderedListStyle {
    public init(alternatesRowBackgrounds: Bool) { self.init() }
}
extension BorderedTableStyle {
    public init(alternatesRowBackgrounds: Bool) { self.init() }
}
extension BorderlessButtonMenuStyle {
    public init(showsMenuIndicator: Bool) { self.init() }
}
extension CircularProgressViewStyle {
    public init(tint: Color) { self.init() }
}
extension AccessibilityRotorEntry {
    public init(_ label: Text, id: ID, in namespace: Namespace.ID, textRange: Range<String.Index>? = nil, prepare: @escaping () -> Void = {}) {
        self.id = id; self.handler = prepare
    }
    public init(_ label: LocalizedStringKey, id: ID, in namespace: Namespace.ID, textRange: Range<String.Index>? = nil, prepare: @escaping () -> Void = {}) {
        self.id = id; self.handler = prepare
    }
    public init(_ label: Text, id: ID, textRange: Range<String.Index>? = nil, prepare: @escaping () -> Void = {}) {
        self.id = id; self.handler = prepare
    }
    public init(_ label: LocalizedStringKey, id: ID, textRange: Range<String.Index>? = nil, prepare: @escaping () -> Void = {}) {
        self.id = id; self.handler = prepare
    }
    @_disfavoredOverload public init<L: StringProtocol>(_ label: L, id: ID, textRange: Range<String.Index>? = nil, prepare: @escaping () -> Void = {}) {
        self.id = id; self.handler = prepare
    }
}
extension AnyTabContent {
    public func customizationBehavior(_ behavior: TabCustomizationBehavior, for placements: AdaptableTabBarPlacement...) -> some TabContent<SelectionValue> { return _ModifiedTabContent(self) }
    public func customizationID(_ id: String) -> some TabContent<SelectionValue> { return _ModifiedTabContent(self) }
    public func defaultVisibility(_ visibility: Visibility, for placements: AdaptableTabBarPlacement...) -> some TabContent<SelectionValue> { return _ModifiedTabContent(self) }
    public func hidden(_ hidden: Bool = true) -> some TabContent<SelectionValue> { return _ModifiedTabContent(self) }
    public func tabPlacement(_ placement: TabPlacement) -> some TabContent<SelectionValue> { return _ModifiedTabContent(self) }
}
