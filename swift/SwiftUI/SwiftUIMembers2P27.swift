// P27.3z+10: remaining small surface gaps (gradient Resolved aliases, Shader
// ShapeStyle, FileDocument typealiases, Section/OutlineGroup TableRowContent,
// Set RawValue aliases, Alert.Button.cancel, Flexibility ==).

extension Alert.Button {
    public static func cancel(_ action: (() -> Void)? = {}) -> Alert.Button {
        return Alert.Button(Text("Cancel"), role: .cancel, action: action ?? {})
    }
}

extension FileDocument {
    public typealias ReadConfiguration = FileDocumentReadConfiguration
    public typealias WriteConfiguration = FileDocumentWriteConfiguration
}
extension ReferenceFileDocument {
    public typealias ReadConfiguration = FileDocumentReadConfiguration
    public typealias WriteConfiguration = FileDocumentWriteConfiguration
}

extension AngularGradient { public typealias Resolved = Never }
extension EllipticalGradient { public typealias Resolved = Never }
extension Gradient { public typealias Resolved = Never }
extension LinearGradient { public typealias Resolved = Never }
extension MeshGradient { public typealias Resolved = Never }
extension RadialGradient { public typealias Resolved = Never }
extension Shader { public typealias Resolved = Never }

extension Shader: ShapeStyle {
    public func _apply(to shape: inout _ShapeStyle_Shape) {}
    public static func _apply(to type: inout _ShapeStyle_ShapeType) {}
}

extension FrameResizeDirection.Set { public typealias RawValue = Int8 }
extension SearchSuggestionsPlacement.Set { public typealias RawValue = Int }
extension GraphicsContext.BlendMode { public typealias RawValue = Int32 }
extension HorizontalDirection.Set { public typealias RawValue = Int8 }
extension VerticalDirection.Set { public typealias RawValue = Int8 }

extension Section: TableRowContent where Parent: TableRowContent, Content: TableRowContent, Footer: TableRowContent {
    public typealias TableRowValue = Content.TableRowValue
    public typealias TableRowBody = Never
    public init<V, H>(@TableRowBuilder<V> content: () -> Content, @ViewBuilder header: () -> H) where Parent == TableHeaderRowContent<V, H>, Footer == EmptyTableRowContent<V>, V == Content.TableRowValue, H: View {
        self.content = content(); self.header = TableHeaderRowContent<V, H>(content: header) as! Parent
        self.footer = EmptyTableRowContent<V>() as! Footer
    }
    public init<V>(_ titleKey: LocalizedStringKey, @TableRowBuilder<V> content: () -> Content) where Parent == TableHeaderRowContent<V, Text>, Footer == EmptyTableRowContent<V>, V == Content.TableRowValue {
        self.content = content(); self.header = TableHeaderRowContent<V, Text>(content: { Text(titleKey) }) as! Parent
        self.footer = EmptyTableRowContent<V>() as! Footer
    }
    @_disfavoredOverload public init<V, S: StringProtocol>(_ title: S, @TableRowBuilder<V> content: () -> Content) where Parent == TableHeaderRowContent<V, Text>, Footer == EmptyTableRowContent<V>, V == Content.TableRowValue {
        self.content = content(); self.header = TableHeaderRowContent<V, Text>(content: { Text(String(title)) }) as! Parent
        self.footer = EmptyTableRowContent<V>() as! Footer
    }
    public init<V>(@TableRowBuilder<V> content: () -> Content) where Parent == EmptyTableRowContent<V>, Footer == EmptyTableRowContent<V>, V == Content.TableRowValue {
        self.content = content(); self.header = EmptyTableRowContent<V>() as! Parent
        self.footer = EmptyTableRowContent<V>() as! Footer
    }
}

extension OutlineGroup: TableRowContent where ID == Data.Element.ID, Parent: TableRowContent, Parent == Leaf, Leaf == Subgroup, Data.Element == Parent.TableRowValue {
    public typealias TableRowValue = Leaf.TableRowValue
    public var tableRowBody: some TableRowContent { return EmptyTableRowContent<Leaf.TableRowValue>() }
}

extension SensoryFeedback.Flexibility {
    public static func == (a: SensoryFeedback.Flexibility, b: SensoryFeedback.Flexibility) -> Bool {
        return a.rawValue == b.rawValue
    }
}

extension TableColumnCustomization where RowValue.ID: Hashable {
    public static func == (a: TableColumnCustomization<RowValue>, b: TableColumnCustomization<RowValue>) -> Bool {
        return true
    }
}

extension ModifiedContent: DynamicViewContent where Content: DynamicViewContent, Modifier: ViewModifier {
    public typealias Data = Content.Data
    public var data: Content.Data { return content.data }
}
