// P27.3b: SwiftUI style protocols / configurations / placements / presentations.

public protocol PrimitiveButtonStyle {
    associatedtype Body: View
    typealias Configuration = PrimitiveButtonStyleConfiguration
    @ViewBuilder func makeBody(configuration: Self.Configuration) -> Self.Body
}
extension PrimitiveButtonStyle where Self == DefaultButtonStyle {
    public static var automatic: DefaultButtonStyle { return DefaultButtonStyle() }
}
extension PrimitiveButtonStyle where Self == BorderlessButtonStyle {
    public static var borderless: BorderlessButtonStyle { return BorderlessButtonStyle() }
}
extension PrimitiveButtonStyle where Self == BorderedButtonStyle {
    public static var bordered: BorderedButtonStyle { return BorderedButtonStyle() }
}
extension PrimitiveButtonStyle where Self == PlainButtonStyle {
    public static var plain: PlainButtonStyle { return PlainButtonStyle() }
}
extension PrimitiveButtonStyle where Self == LinkButtonStyle {
    public static var link: LinkButtonStyle { return LinkButtonStyle() }
}
extension PrimitiveButtonStyle where Self == AccessoryBarButtonStyle {
    public static var accessoryBar: AccessoryBarButtonStyle { return AccessoryBarButtonStyle() }
}
extension PrimitiveButtonStyle where Self == AccessoryBarActionButtonStyle {
    public static var accessoryBarAction: AccessoryBarActionButtonStyle { return AccessoryBarActionButtonStyle() }
}
public protocol ButtonStyle {
    associatedtype Body: View
    typealias Configuration = ButtonStyleConfiguration
    @ViewBuilder func makeBody(configuration: Self.Configuration) -> Self.Body
}
extension ButtonStyle where Self == DefaultButtonStyle { public static var automatic: DefaultButtonStyle { return DefaultButtonStyle() } }
extension ButtonStyle where Self == BorderlessButtonStyle { public static var borderless: BorderlessButtonStyle { return BorderlessButtonStyle() } }
extension ButtonStyle where Self == BorderedButtonStyle { public static var bordered: BorderedButtonStyle { return BorderedButtonStyle() } }
extension ButtonStyle where Self == PlainButtonStyle { public static var plain: PlainButtonStyle { return PlainButtonStyle() } }
extension ButtonStyle where Self == LinkButtonStyle { public static var link: LinkButtonStyle { return LinkButtonStyle() } }
extension ButtonStyle where Self == AccessoryBarButtonStyle { public static var accessoryBar: AccessoryBarButtonStyle { return AccessoryBarButtonStyle() } }
extension ButtonStyle where Self == AccessoryBarActionButtonStyle { public static var accessoryBarAction: AccessoryBarActionButtonStyle { return AccessoryBarActionButtonStyle() } }
public struct DefaultButtonStyle: PrimitiveButtonStyle, ButtonStyle {
    public typealias Body = ButtonStyleConfiguration.Label
    public init() {}
    public func makeBody(configuration: PrimitiveButtonStyleConfiguration) -> Body { return ButtonStyleConfiguration.Label(configuration.label.node) }
    public func makeBody(configuration: ButtonStyleConfiguration) -> Body { return configuration.label }
}
public struct BorderlessButtonStyle: PrimitiveButtonStyle, ButtonStyle {
    public typealias Body = ButtonStyleConfiguration.Label
    public init() {}
    public func makeBody(configuration: PrimitiveButtonStyleConfiguration) -> Body { return ButtonStyleConfiguration.Label(configuration.label.node) }
    public func makeBody(configuration: ButtonStyleConfiguration) -> Body { return configuration.label }
}
public struct BorderedButtonStyle: PrimitiveButtonStyle, ButtonStyle {
    public typealias Body = ButtonStyleConfiguration.Label
    public init() {}
    public func makeBody(configuration: PrimitiveButtonStyleConfiguration) -> Body { return ButtonStyleConfiguration.Label(configuration.label.node) }
    public func makeBody(configuration: ButtonStyleConfiguration) -> Body { return configuration.label }
}
public struct BorderedProminentButtonStyle: PrimitiveButtonStyle {
    public typealias Body = ButtonStyleConfiguration.Label
    public init() {}
    public func makeBody(configuration: PrimitiveButtonStyleConfiguration) -> Body { return ButtonStyleConfiguration.Label(configuration.label.node) }
}
public struct PlainButtonStyle: PrimitiveButtonStyle, ButtonStyle {
    public typealias Body = ButtonStyleConfiguration.Label
    public init() {}
    public func makeBody(configuration: PrimitiveButtonStyleConfiguration) -> Body { return ButtonStyleConfiguration.Label(configuration.label.node) }
    public func makeBody(configuration: ButtonStyleConfiguration) -> Body { return configuration.label }
}
public struct LinkButtonStyle: PrimitiveButtonStyle, ButtonStyle {
    public typealias Body = ButtonStyleConfiguration.Label
    public init() {}
    public func makeBody(configuration: PrimitiveButtonStyleConfiguration) -> Body { return ButtonStyleConfiguration.Label(configuration.label.node) }
    public func makeBody(configuration: ButtonStyleConfiguration) -> Body { return configuration.label }
}
public struct AccessoryBarButtonStyle: PrimitiveButtonStyle, ButtonStyle {
    public typealias Body = ButtonStyleConfiguration.Label
    public init() {}
    public func makeBody(configuration: PrimitiveButtonStyleConfiguration) -> Body { return ButtonStyleConfiguration.Label(configuration.label.node) }
    public func makeBody(configuration: ButtonStyleConfiguration) -> Body { return configuration.label }
}
public struct AccessoryBarActionButtonStyle: PrimitiveButtonStyle, ButtonStyle {
    public typealias Body = ButtonStyleConfiguration.Label
    public init() {}
    public func makeBody(configuration: PrimitiveButtonStyleConfiguration) -> Body { return ButtonStyleConfiguration.Label(configuration.label.node) }
    public func makeBody(configuration: ButtonStyleConfiguration) -> Body { return configuration.label }
}
public struct AnyButtonStyle: PrimitiveButtonStyle, ButtonStyle {
    private let _make: (PrimitiveButtonStyleConfiguration) -> AnyView
    public init<S: PrimitiveButtonStyle>(_ style: S) {
        _make = { AnyView(style.makeBody(configuration: $0)) }
    }
    public func makeBody(configuration: PrimitiveButtonStyleConfiguration) -> AnyView { return _make(configuration) }
    public func makeBody(configuration: ButtonStyleConfiguration) -> AnyView { return _make(configuration.primitive) }
}


public struct ButtonStyleConfiguration {
    public struct Label: View, _SwiftUIViewNode {
        public typealias Body = Never
        public var body: Never { fatalError() }
        public let node: _VNode
        init(_ node: _VNode) { self.node = node }
        func _makeNode() -> _VNode { return node }
    }
    public let role: ButtonRole?
    public let label: Label
    public let isPressed: Bool
    public init(role: ButtonRole? = nil, label: Label, isPressed: Bool = false) {
        self.role = role; self.label = label; self.isPressed = isPressed
    }
    /// Text content of the label node (for style bodies that render the label
    /// as text/attributes).
    public var labelText: String { return _labelText(label.node) }
    public var primitive: PrimitiveButtonStyleConfiguration { return PrimitiveButtonStyleConfiguration(role: role, label: label, action: {}) }
}
public struct PrimitiveButtonStyleConfiguration {
    public struct Label: View, _SwiftUIViewNode {
        public typealias Body = Never
        public var body: Never { fatalError() }
        public let node: _VNode
        init(_ node: _VNode) { self.node = node }
        func _makeNode() -> _VNode { return node }
    }
    public let role: ButtonRole?
    public let label: Label
    public let action: () -> Void
    public init(role: ButtonRole? = nil, label: Label, action: @escaping () -> Void = {}) {
        self.role = role; self.label = label; self.action = action
    }
    public init(role: ButtonRole? = nil, label: _VNode, action: @escaping () -> Void = {}) {
        self.role = role; self.label = PrimitiveButtonStyleConfiguration.Label(label); self.action = action
    }
    public init(role: ButtonRole? = nil, label: ButtonStyleConfiguration.Label, action: @escaping () -> Void = {}) {
        self.role = role; self.label = PrimitiveButtonStyleConfiguration.Label(label.node); self.action = action
    }
    public func trigger() { action() }
}

public protocol ToggleStyle {
    associatedtype Body: View
    typealias Configuration = ToggleStyleConfiguration
    @ViewBuilder func makeBody(configuration: Self.Configuration) -> Self.Body
}
extension ToggleStyle where Self == DefaultToggleStyle {
    public static var automatic: DefaultToggleStyle { return DefaultToggleStyle() }
}
extension ToggleStyle where Self == SwitchToggleStyle {
    public static var `switch`: SwitchToggleStyle { return SwitchToggleStyle() }
}
extension ToggleStyle where Self == ButtonToggleStyle {
    public static var button: ButtonToggleStyle { return ButtonToggleStyle() }
}
extension ToggleStyle where Self == CheckboxToggleStyle {
    public static var checkbox: CheckboxToggleStyle { return CheckboxToggleStyle() }
}
public struct DefaultToggleStyle: ToggleStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: ToggleStyleConfiguration) -> AnyView { return AnyView(configuration.label) }
}
public struct SwitchToggleStyle: ToggleStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: ToggleStyleConfiguration) -> AnyView { return AnyView(configuration.label) }
}
public struct ButtonToggleStyle: ToggleStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: ToggleStyleConfiguration) -> AnyView { return AnyView(configuration.label) }
}
public struct CheckboxToggleStyle: ToggleStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: ToggleStyleConfiguration) -> AnyView { return AnyView(configuration.label) }
}
public struct AnyToggleStyle: ToggleStyle {
    private let _make: (ToggleStyleConfiguration) -> AnyView
    public init<S: ToggleStyle>(_ style: S) { _make = { AnyView(style.makeBody(configuration: $0)) } }
    public func makeBody(configuration: ToggleStyleConfiguration) -> AnyView { return _make(configuration) }
}
public struct ToggleStyleConfiguration {
    public struct Label: View, _SwiftUIViewNode {
        public typealias Body = Never
        public var body: Never { fatalError() }
        public let node: _VNode
        init(_ node: _VNode) { self.node = node }
        func _makeNode() -> _VNode { return node }
    }
    public let label: Label
    private let binding: Binding<Bool>
    public var isOn: Bool {
        get { return binding.wrappedValue }
        nonmutating set { binding.wrappedValue = newValue }
    }
    public var isMixed: Bool = false
    public init(label: Label, isOn: Binding<Bool>, isMixed: Bool = false) {
        self.label = label; self.binding = isOn; self.isMixed = isMixed
    }
}

public protocol LabelStyle {
    associatedtype Body: View
    typealias Configuration = LabelStyleConfiguration
    @ViewBuilder func makeBody(configuration: Self.Configuration) -> Self.Body
}
extension LabelStyle where Self == DefaultLabelStyle {
    public static var automatic: DefaultLabelStyle { return DefaultLabelStyle() }
}
extension LabelStyle where Self == IconOnlyLabelStyle {
    public static var iconOnly: IconOnlyLabelStyle { return IconOnlyLabelStyle() }
}
extension LabelStyle where Self == TitleOnlyLabelStyle {
    public static var titleOnly: TitleOnlyLabelStyle { return TitleOnlyLabelStyle() }
}
extension LabelStyle where Self == TitleAndIconLabelStyle {
    public static var titleAndIcon: TitleAndIconLabelStyle { return TitleAndIconLabelStyle() }
}
public struct DefaultLabelStyle: LabelStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: LabelStyleConfiguration) -> AnyView { return AnyView(HStack(spacing: 4) { configuration.icon; configuration.title }) }
}
public struct IconOnlyLabelStyle: LabelStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: LabelStyleConfiguration) -> AnyView { return AnyView(configuration.icon) }
}
public struct TitleOnlyLabelStyle: LabelStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: LabelStyleConfiguration) -> AnyView { return AnyView(configuration.title) }
}
public struct TitleAndIconLabelStyle: LabelStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: LabelStyleConfiguration) -> AnyView { return AnyView(HStack(spacing: 4) { configuration.icon; configuration.title }) }
}
public struct AnyLabelStyle: LabelStyle {
    private let _make: (LabelStyleConfiguration) -> AnyView
    public init<S: LabelStyle>(_ style: S) { _make = { AnyView(style.makeBody(configuration: $0)) } }
    public func makeBody(configuration: LabelStyleConfiguration) -> AnyView { return _make(configuration) }
}
public struct LabelStyleConfiguration {
    public struct Title: View, _SwiftUIViewNode {
        public typealias Body = Never
        public var body: Never { fatalError() }
        public let node: _VNode
        init(_ node: _VNode) { self.node = node }
        func _makeNode() -> _VNode { return node }
    }
    public struct Icon: View, _SwiftUIViewNode {
        public typealias Body = Never
        public var body: Never { fatalError() }
        public let node: _VNode
        init(_ node: _VNode) { self.node = node }
        func _makeNode() -> _VNode { return node }
    }
    public let title: Title
    public let icon: Icon
    public init(title: Title, icon: Icon) { self.title = title; self.icon = icon }
    public var titleText: String { return _labelText(title.node) }
    public var iconText: String { return _labelText(icon.node) }
}

public protocol ProgressViewStyle {
    associatedtype Body: View
    typealias Configuration = ProgressViewStyleConfiguration
    @ViewBuilder func makeBody(configuration: Self.Configuration) -> Self.Body
}
extension ProgressViewStyle where Self == DefaultProgressViewStyle {
    public static var automatic: DefaultProgressViewStyle { return DefaultProgressViewStyle() }
}
extension ProgressViewStyle where Self == LinearProgressViewStyle {
    public static var linear: LinearProgressViewStyle { return LinearProgressViewStyle() }
}
extension ProgressViewStyle where Self == CircularProgressViewStyle {
    public static var circular: CircularProgressViewStyle { return CircularProgressViewStyle() }
}
public struct DefaultProgressViewStyle: ProgressViewStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: ProgressViewStyleConfiguration) -> AnyView { return AnyView(configuration.label != nil ? AnyView(configuration.label!) : AnyView(EmptyView())) }
}
public struct LinearProgressViewStyle: ProgressViewStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: ProgressViewStyleConfiguration) -> AnyView { return AnyView(configuration.label != nil ? AnyView(configuration.label!) : AnyView(EmptyView())) }
}
public struct CircularProgressViewStyle: ProgressViewStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: ProgressViewStyleConfiguration) -> AnyView { return AnyView(configuration.label != nil ? AnyView(configuration.label!) : AnyView(EmptyView())) }
}
public struct AnyProgressViewStyle: ProgressViewStyle {
    private let _make: (ProgressViewStyleConfiguration) -> AnyView
    public init<S: ProgressViewStyle>(_ style: S) { _make = { AnyView(style.makeBody(configuration: $0)) } }
    public func makeBody(configuration: ProgressViewStyleConfiguration) -> AnyView { return _make(configuration) }
}
public struct ProgressViewStyleConfiguration {
    public struct Label: View, _SwiftUIViewNode {
        public typealias Body = Never
        public var body: Never { fatalError() }
        public let node: _VNode
        init(_ node: _VNode) { self.node = node }
        func _makeNode() -> _VNode { return node }
    }
    public struct CurrentValueLabel: View, _SwiftUIViewNode {
        public typealias Body = Never
        public var body: Never { fatalError() }
        public let node: _VNode
        init(_ node: _VNode) { self.node = node }
        func _makeNode() -> _VNode { return node }
    }
    public let fractionCompleted: Double?
    public var label: Label? = nil
    public var currentValueLabel: CurrentValueLabel? = nil
    public init(fractionCompleted: Double? = nil, label: Label? = nil, currentValueLabel: CurrentValueLabel? = nil) {
        self.fractionCompleted = fractionCompleted; self.label = label; self.currentValueLabel = currentValueLabel
    }
}

public protocol TextFieldStyle {
    associatedtype Body: View
    typealias Configuration = TextFieldStyleConfiguration
    @ViewBuilder func makeBody(configuration: Self.Configuration) -> Self.Body
}
extension TextFieldStyle where Self == DefaultTextFieldStyle {
    public static var automatic: DefaultTextFieldStyle { return DefaultTextFieldStyle() }
}
extension TextFieldStyle where Self == PlainTextFieldStyle {
    public static var plain: PlainTextFieldStyle { return PlainTextFieldStyle() }
}
extension TextFieldStyle where Self == RoundedBorderTextFieldStyle {
    public static var roundedBorder: RoundedBorderTextFieldStyle { return RoundedBorderTextFieldStyle() }
}
extension TextFieldStyle where Self == SquareBorderTextFieldStyle {
    public static var squareBorder: SquareBorderTextFieldStyle { return SquareBorderTextFieldStyle() }
}
public struct DefaultTextFieldStyle: TextFieldStyle {
    public init() {}
    public func makeBody(configuration: TextFieldStyleConfiguration) -> some View { return configuration._body }
}
public struct PlainTextFieldStyle: TextFieldStyle {
    public init() {}
    public func makeBody(configuration: TextFieldStyleConfiguration) -> some View { return configuration._body }
}
public struct RoundedBorderTextFieldStyle: TextFieldStyle {
    public init() {}
    public func makeBody(configuration: TextFieldStyleConfiguration) -> some View { return configuration._body }
}
public struct SquareBorderTextFieldStyle: TextFieldStyle {
    public init() {}
    public func makeBody(configuration: TextFieldStyleConfiguration) -> some View { return configuration._body }
}
public struct AnyTextFieldStyle: TextFieldStyle {
    private let _make: (TextFieldStyleConfiguration) -> AnyView
    public init<S: TextFieldStyle>(_ style: S) { _make = { AnyView(style.makeBody(configuration: $0)) } }
    public func makeBody(configuration: TextFieldStyleConfiguration) -> AnyView { return _make(configuration) }
}
public struct TextFieldStyleConfiguration {
    public let _body: AnyView
    public init<V: View>(_ v: V) { _body = AnyView(v) }
}

public struct MenuStyleConfiguration {
    public struct Label: View, _SwiftUIViewNode {
        public typealias Body = Never
        public var body: Never { fatalError() }
        public let node: _VNode
        init(_ node: _VNode) { self.node = node }
        func _makeNode() -> _VNode { return node }
    }
    public struct Content: View, _SwiftUIViewNode {
        public typealias Body = Never
        public var body: Never { fatalError() }
        public let node: _VNode
        init(_ node: _VNode) { self.node = node }
        func _makeNode() -> _VNode { return node }
    }
    public let label: Label
    public let content: Content
    public init(label: Label, content: Content) { self.label = label; self.content = content }
}
public protocol MenuStyle {
    associatedtype Body: View
    typealias Configuration = MenuStyleConfiguration
    @ViewBuilder func makeBody(configuration: Self.Configuration) -> Self.Body
}
extension MenuStyle where Self == DefaultMenuStyle {
    public static var automatic: DefaultMenuStyle { return DefaultMenuStyle() }
}
extension MenuStyle where Self == ButtonMenuStyle {
    public static var button: ButtonMenuStyle { return ButtonMenuStyle() }
}
extension MenuStyle where Self == BorderedButtonMenuStyle {
    public static var borderedButton: BorderedButtonMenuStyle { return BorderedButtonMenuStyle() }
}
extension MenuStyle where Self == BorderlessButtonMenuStyle {
    public static var borderlessButton: BorderlessButtonMenuStyle { return BorderlessButtonMenuStyle() }
}
extension MenuStyle where Self == BorderlessPullDownMenuButtonStyle {
    public static var borderlessPullDownButton: BorderlessPullDownMenuButtonStyle { return BorderlessPullDownMenuButtonStyle() }
}
extension MenuStyle where Self == PullDownMenuButtonStyle {
    public static var pullDownButton: PullDownMenuButtonStyle { return PullDownMenuButtonStyle() }
}
public struct DefaultMenuStyle: MenuStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: MenuStyleConfiguration) -> AnyView { return AnyView(configuration.label) }
}
public struct ButtonMenuStyle: MenuStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: MenuStyleConfiguration) -> AnyView { return AnyView(configuration.label) }
}
public struct BorderedButtonMenuStyle: MenuStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: MenuStyleConfiguration) -> AnyView { return AnyView(configuration.label) }
}
public struct BorderlessButtonMenuStyle: MenuStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: MenuStyleConfiguration) -> AnyView { return AnyView(configuration.label) }
}
public struct BorderlessPullDownMenuButtonStyle: MenuStyle {
    public init() {}
    public func makeBody(configuration: MenuStyleConfiguration) -> some View { return configuration.label }
}
public struct PullDownMenuButtonStyle: MenuStyle {
    public init() {}
    public func makeBody(configuration: MenuStyleConfiguration) -> some View { return configuration.label }
}
public struct AnyMenuStyle: MenuStyle {
    private let _make: (MenuStyleConfiguration) -> AnyView
    public init<S: MenuStyle>(_ style: S) { _make = { AnyView(style.makeBody(configuration: $0)) } }
    public func makeBody(configuration: MenuStyleConfiguration) -> AnyView { return _make(configuration) }
}

public protocol ListStyle {
    associatedtype Body: View
    typealias Configuration = ListStyleConfiguration
    @ViewBuilder func makeBody(configuration: Self.Configuration) -> Self.Body
    associatedtype _Body = Never
}
extension ListStyle where Self == DefaultListStyle {
    public static var automatic: DefaultListStyle { return DefaultListStyle() }
}
extension ListStyle where Self == PlainListStyle {
    public static var plain: PlainListStyle { return PlainListStyle() }
}
extension ListStyle where Self == BorderedListStyle {
    public static var bordered: BorderedListStyle { return BorderedListStyle() }
    public static var borderedAlternatesRowBackgrounds: BorderedListStyle { return BorderedListStyle() }
}
extension ListStyle where Self == InsetListStyle {
    public static var inset: InsetListStyle { return InsetListStyle() }
    public static func inset(alternatesRowBackgrounds: Bool) -> InsetListStyle { return InsetListStyle() }
}
extension ListStyle where Self == GroupedListStyle {
    public static var grouped: GroupedListStyle { return GroupedListStyle() }
}
extension ListStyle where Self == InsetGroupedListStyle {
    public static var insetGrouped: InsetGroupedListStyle { return InsetGroupedListStyle() }
}
extension ListStyle where Self == SidebarListStyle {
    public static var sidebar: SidebarListStyle { return SidebarListStyle() }
}
extension ListStyle where Self == EllipticalListStyle {
    public static var elliptical: EllipticalListStyle { return EllipticalListStyle() }
}
extension ListStyle where Self == CarouselListStyle {
    public static var carousel: CarouselListStyle { return CarouselListStyle() }
}
public struct ListStyleConfiguration {
    public init() {}
}
public struct DefaultListStyle: ListStyle {
    public init() {}
    public func makeBody(configuration: ListStyleConfiguration) -> some View { return EmptyView() }
}
public struct PlainListStyle: ListStyle {
    public init() {}
    public func makeBody(configuration: ListStyleConfiguration) -> some View { return EmptyView() }
}
public struct BorderedListStyle: ListStyle {
    public init() {}
    public func makeBody(configuration: ListStyleConfiguration) -> some View { return EmptyView() }
}
public struct InsetListStyle: ListStyle {
    public init() {}
    public func makeBody(configuration: ListStyleConfiguration) -> some View { return EmptyView() }
}
public struct GroupedListStyle: ListStyle {
    public init() {}
    public func makeBody(configuration: ListStyleConfiguration) -> some View { return EmptyView() }
}
public struct InsetGroupedListStyle: ListStyle {
    public init() {}
    public func makeBody(configuration: ListStyleConfiguration) -> some View { return EmptyView() }
}
public struct SidebarListStyle: ListStyle {
    public init() {}
    public func makeBody(configuration: ListStyleConfiguration) -> some View { return EmptyView() }
}
public struct EllipticalListStyle: ListStyle {
    public init() {}
    public func makeBody(configuration: ListStyleConfiguration) -> some View { return EmptyView() }
}
public struct CarouselListStyle: ListStyle {
    public init() {}
    public func makeBody(configuration: ListStyleConfiguration) -> some View { return EmptyView() }
}
public struct AnyListStyle: ListStyle {
    private let _make: (ListStyleConfiguration) -> AnyView
    public init<S: ListStyle>(_ style: S) { _make = { AnyView(style.makeBody(configuration: $0)) } }
    public func makeBody(configuration: ListStyleConfiguration) -> AnyView { return _make(configuration) }
}

public protocol PickerStyle {
    associatedtype Body: View
    typealias Configuration = PickerStyleConfiguration
    @ViewBuilder func makeBody(configuration: Self.Configuration) -> Self.Body
    associatedtype _Body = Never
}
public struct PickerStyleConfiguration { public init() {} }
extension PickerStyle where Self == DefaultPickerStyle {
    public static var automatic: DefaultPickerStyle { return DefaultPickerStyle() }
}
extension PickerStyle where Self == MenuPickerStyle {
    public static var menu: MenuPickerStyle { return MenuPickerStyle() }
}
extension PickerStyle where Self == InlinePickerStyle {
    public static var inline: InlinePickerStyle { return InlinePickerStyle() }
}
extension PickerStyle where Self == SegmentedPickerStyle {
    public static var segmented: SegmentedPickerStyle { return SegmentedPickerStyle() }
}
extension PickerStyle where Self == PalettePickerStyle {
    public static var palette: PalettePickerStyle { return PalettePickerStyle() }
}
extension PickerStyle where Self == RadioGroupPickerStyle {
    public static var radioGroup: RadioGroupPickerStyle { return RadioGroupPickerStyle() }
}
extension PickerStyle where Self == WheelPickerStyle {
    public static var wheel: WheelPickerStyle { return WheelPickerStyle() }
}
extension PickerStyle where Self == PopUpButtonPickerStyle {
    public static var popUpButton: PopUpButtonPickerStyle { return PopUpButtonPickerStyle() }
}
extension PickerStyle where Self == NavigationLinkPickerStyle {
    public static var navigationLink: NavigationLinkPickerStyle { return NavigationLinkPickerStyle() }
}
public struct DefaultPickerStyle: PickerStyle {
    public init() {}
    public func makeBody(configuration: PickerStyleConfiguration) -> some View { return EmptyView() }
}
public struct MenuPickerStyle: PickerStyle {
    public init() {}
    public func makeBody(configuration: PickerStyleConfiguration) -> some View { return EmptyView() }
}
public struct InlinePickerStyle: PickerStyle {
    public init() {}
    public func makeBody(configuration: PickerStyleConfiguration) -> some View { return EmptyView() }
}
public struct SegmentedPickerStyle: PickerStyle {
    public init() {}
    public func makeBody(configuration: PickerStyleConfiguration) -> some View { return EmptyView() }
}
public struct PalettePickerStyle: PickerStyle {
    public init() {}
    public func makeBody(configuration: PickerStyleConfiguration) -> some View { return EmptyView() }
}
public struct RadioGroupPickerStyle: PickerStyle {
    public init() {}
    public func makeBody(configuration: PickerStyleConfiguration) -> some View { return EmptyView() }
}
public struct WheelPickerStyle: PickerStyle {
    public init() {}
    public func makeBody(configuration: PickerStyleConfiguration) -> some View { return EmptyView() }
}
public struct PopUpButtonPickerStyle: PickerStyle {
    public init() {}
    public func makeBody(configuration: PickerStyleConfiguration) -> some View { return EmptyView() }
}
public struct NavigationLinkPickerStyle: PickerStyle {
    public init() {}
    public func makeBody(configuration: PickerStyleConfiguration) -> some View { return EmptyView() }
}

public protocol FormStyle {
    associatedtype Body: View
    typealias Configuration = FormStyleConfiguration
    @ViewBuilder func makeBody(configuration: Self.Configuration) -> Self.Body
}
extension FormStyle where Self == AutomaticFormStyle {
    public static var automatic: AutomaticFormStyle { return AutomaticFormStyle() }
}
extension FormStyle where Self == ColumnsFormStyle {
    public static var columns: ColumnsFormStyle { return ColumnsFormStyle() }
}
extension FormStyle where Self == GroupedFormStyle {
    public static var grouped: GroupedFormStyle { return GroupedFormStyle() }
}
public struct FormStyleConfiguration {
    public struct Content: View, _SwiftUIViewNode {
        public typealias Body = Never
        public var body: Never { fatalError() }
        public let node: _VNode
        init(_ node: _VNode) { self.node = node }
        func _makeNode() -> _VNode { return node }
    }
    public let content: Content
    public init(content: Content) { self.content = content }
}
public struct AutomaticFormStyle: FormStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: FormStyleConfiguration) -> AnyView { return AnyView(configuration.content) }
}
public struct ColumnsFormStyle: FormStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: FormStyleConfiguration) -> AnyView { return AnyView(configuration.content) }
}
public struct GroupedFormStyle: FormStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: FormStyleConfiguration) -> AnyView { return AnyView(configuration.content) }
}

public protocol GroupBoxStyle {
    associatedtype Body: View
    typealias Configuration = GroupBoxStyleConfiguration
    @ViewBuilder func makeBody(configuration: Self.Configuration) -> Self.Body
}
extension GroupBoxStyle where Self == DefaultGroupBoxStyle {
    public static var automatic: DefaultGroupBoxStyle { return DefaultGroupBoxStyle() }
}
public struct GroupBoxStyleConfiguration {
    public struct Label: View, _SwiftUIViewNode {
        public typealias Body = Never
        public var body: Never { fatalError() }
        public let node: _VNode
        init(_ node: _VNode) { self.node = node }
        func _makeNode() -> _VNode { return node }
    }
    public struct Content: View, _SwiftUIViewNode {
        public typealias Body = Never
        public var body: Never { fatalError() }
        public let node: _VNode
        init(_ node: _VNode) { self.node = node }
        func _makeNode() -> _VNode { return node }
    }
    public let label: Label
    public let content: Content
    public init(label: Label, content: Content) { self.label = label; self.content = content }
}
public struct DefaultGroupBoxStyle: GroupBoxStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: GroupBoxStyleConfiguration) -> AnyView {
        return AnyView(VStack(alignment: .leading) { configuration.label; configuration.content })
    }
}

public protocol DisclosureGroupStyle {
    associatedtype Body: View
    typealias Configuration = DisclosureGroupStyleConfiguration
    @ViewBuilder func makeBody(configuration: Self.Configuration) -> Self.Body
}
extension DisclosureGroupStyle where Self == AutomaticDisclosureGroupStyle {
    public static var automatic: AutomaticDisclosureGroupStyle { return AutomaticDisclosureGroupStyle() }
}
public struct DisclosureGroupStyleConfiguration {
    public struct Label: View, _SwiftUIViewNode {
        public typealias Body = Never
        public var body: Never { fatalError() }
        public let node: _VNode
        init(_ node: _VNode) { self.node = node }
        func _makeNode() -> _VNode { return node }
    }
    public struct Content: View, _SwiftUIViewNode {
        public typealias Body = Never
        public var body: Never { fatalError() }
        public let node: _VNode
        init(_ node: _VNode) { self.node = node }
        func _makeNode() -> _VNode { return node }
    }
    public let label: Label
    public let content: Content
    private let expanded: Binding<Bool>
    public var isExpanded: Bool {
        get { return expanded.wrappedValue }
        nonmutating set { expanded.wrappedValue = newValue }
    }
    public init(label: Label, content: Content, isExpanded: Binding<Bool>) {
        self.label = label; self.content = content; self.expanded = isExpanded
    }
}
public struct AutomaticDisclosureGroupStyle: DisclosureGroupStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: DisclosureGroupStyleConfiguration) -> AnyView {
        return AnyView(VStack(alignment: .leading) { configuration.label; configuration.content })
    }
}

public protocol ControlGroupStyle {
    associatedtype Body: View
    typealias Configuration = ControlGroupStyleConfiguration
    @ViewBuilder func makeBody(configuration: Self.Configuration) -> Self.Body
}
extension ControlGroupStyle where Self == AutomaticControlGroupStyle {
    public static var automatic: AutomaticControlGroupStyle { return AutomaticControlGroupStyle() }
}
extension ControlGroupStyle where Self == NavigationControlGroupStyle {
    public static var navigation: NavigationControlGroupStyle { return NavigationControlGroupStyle() }
}
extension ControlGroupStyle where Self == MenuControlGroupStyle {
    public static var menu: MenuControlGroupStyle { return MenuControlGroupStyle() }
}
extension ControlGroupStyle where Self == CompactMenuControlGroupStyle {
    public static var compactMenu: CompactMenuControlGroupStyle { return CompactMenuControlGroupStyle() }
}
extension ControlGroupStyle where Self == PaletteControlGroupStyle {
    public static var palette: PaletteControlGroupStyle { return PaletteControlGroupStyle() }
}
public struct ControlGroupStyleConfiguration {
    public struct Content: View, _SwiftUIViewNode {
        public typealias Body = Never
        public var body: Never { fatalError() }
        public let node: _VNode
        init(_ node: _VNode) { self.node = node }
        func _makeNode() -> _VNode { return node }
    }
    public struct Label: View, _SwiftUIViewNode {
        public typealias Body = Never
        public var body: Never { fatalError() }
        public let node: _VNode
        init(_ node: _VNode) { self.node = node }
        func _makeNode() -> _VNode { return node }
    }
    public let content: Content
    public let label: Label
    public init(content: Content, label: Label) { self.content = content; self.label = label }
}
public struct AutomaticControlGroupStyle: ControlGroupStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: ControlGroupStyleConfiguration) -> AnyView { return AnyView(configuration.content) }
}
public struct NavigationControlGroupStyle: ControlGroupStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: ControlGroupStyleConfiguration) -> AnyView { return AnyView(configuration.content) }
}
public struct MenuControlGroupStyle: ControlGroupStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: ControlGroupStyleConfiguration) -> AnyView { return AnyView(configuration.content) }
}
public struct CompactMenuControlGroupStyle: ControlGroupStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: ControlGroupStyleConfiguration) -> AnyView { return AnyView(configuration.content) }
}
public struct PaletteControlGroupStyle: ControlGroupStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: ControlGroupStyleConfiguration) -> AnyView { return AnyView(configuration.content) }
}

public protocol GaugeStyle {
    associatedtype Body: View
    typealias Configuration = GaugeStyleConfiguration
    @ViewBuilder func makeBody(configuration: Self.Configuration) -> Self.Body
}
extension GaugeStyle where Self == DefaultGaugeStyle {
    public static var automatic: DefaultGaugeStyle { return DefaultGaugeStyle() }
}
extension GaugeStyle where Self == AccessoryCircularGaugeStyle {
    public static var accessoryCircular: AccessoryCircularGaugeStyle { return AccessoryCircularGaugeStyle() }
}
extension GaugeStyle where Self == AccessoryCircularCapacityGaugeStyle {
    public static var accessoryCircularCapacity: AccessoryCircularCapacityGaugeStyle { return AccessoryCircularCapacityGaugeStyle() }
}
extension GaugeStyle where Self == AccessoryLinearGaugeStyle {
    public static var accessoryLinear: AccessoryLinearGaugeStyle { return AccessoryLinearGaugeStyle() }
}
extension GaugeStyle where Self == AccessoryLinearCapacityGaugeStyle {
    public static var accessoryLinearCapacity: AccessoryLinearCapacityGaugeStyle { return AccessoryLinearCapacityGaugeStyle() }
}
extension GaugeStyle where Self == LinearCapacityGaugeStyle {
    public static var linearCapacity: LinearCapacityGaugeStyle { return LinearCapacityGaugeStyle() }
}
extension GaugeStyle where Self == CircularGaugeStyle {
    public static var circular: CircularGaugeStyle { return CircularGaugeStyle() }
}
public struct GaugeStyleConfiguration {
    public struct Label: View, _SwiftUIViewNode {
        public typealias Body = Never
        public var body: Never { fatalError() }
        public let node: _VNode
        init(_ node: _VNode) { self.node = node }
        func _makeNode() -> _VNode { return node }
    }
    public struct CurrentValueLabel: View, _SwiftUIViewNode {
        public typealias Body = Never
        public var body: Never { fatalError() }
        public let node: _VNode
        init(_ node: _VNode) { self.node = node }
        func _makeNode() -> _VNode { return node }
    }
    public struct MinimumValueLabel: View, _SwiftUIViewNode {
        public typealias Body = Never
        public var body: Never { fatalError() }
        public let node: _VNode
        init(_ node: _VNode) { self.node = node }
        func _makeNode() -> _VNode { return node }
    }
    public struct MaximumValueLabel: View, _SwiftUIViewNode {
        public typealias Body = Never
        public var body: Never { fatalError() }
        public let node: _VNode
        init(_ node: _VNode) { self.node = node }
        func _makeNode() -> _VNode { return node }
    }
    public struct MarkedValueLabel: View, _SwiftUIViewNode {
        public typealias Body = Never
        public var body: Never { fatalError() }
        public let node: _VNode
        init(_ node: _VNode) { self.node = node }
        func _makeNode() -> _VNode { return node }
    }
    public var value: Double = 0
    public var label: Label
    public var currentValueLabel: CurrentValueLabel? = nil
    public var minimumValueLabel: MinimumValueLabel? = nil
    public var maximumValueLabel: MaximumValueLabel? = nil
    public init(value: Double = 0, label: Label) { self.value = value; self.label = label }
}
public struct DefaultGaugeStyle: GaugeStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: GaugeStyleConfiguration) -> AnyView { return AnyView(configuration.label) }
}
public struct AccessoryCircularGaugeStyle: GaugeStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: GaugeStyleConfiguration) -> AnyView { return AnyView(configuration.label) }
}
public struct AccessoryCircularCapacityGaugeStyle: GaugeStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: GaugeStyleConfiguration) -> AnyView { return AnyView(configuration.label) }
}
public struct AccessoryLinearGaugeStyle: GaugeStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: GaugeStyleConfiguration) -> AnyView { return AnyView(configuration.label) }
}
public struct AccessoryLinearCapacityGaugeStyle: GaugeStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: GaugeStyleConfiguration) -> AnyView { return AnyView(configuration.label) }
}
public struct LinearCapacityGaugeStyle: GaugeStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: GaugeStyleConfiguration) -> AnyView { return AnyView(configuration.label) }
}
public struct CircularGaugeStyle: GaugeStyle {
    public init() {}
    public func makeBody(configuration: GaugeStyleConfiguration) -> some View { return configuration.label }
}

public struct DatePickerStyleConfiguration {
    public struct Label: View, _SwiftUIViewNode {
        public typealias Body = Never
        public var body: Never { fatalError() }
        let node: _VNode
        init() { self.node = _VNode(kind: "Text", props: ["text": ""]) }
        func _makeNode() -> _VNode { return node }
    }
    public var label: Label = Label()
    private let selectionBinding: Binding<Date>
    public var selection: Date {
        get { return selectionBinding.wrappedValue }
        nonmutating set { selectionBinding.wrappedValue = newValue }
    }
    public var minimumDate: Date? = nil
    public var maximumDate: Date? = nil
    public var displayedComponents: DatePickerComponents = [.hourAndMinute, .date]
    public init() { self.selectionBinding = Binding.constant(Date()) }
    public init(selection: Binding<Date>) { self.selectionBinding = selection }
}
public protocol DatePickerStyle {
    associatedtype Body: View
    typealias Configuration = DatePickerStyleConfiguration
    @ViewBuilder func makeBody(configuration: Self.Configuration) -> Self.Body
    associatedtype _Body: View = EmptyView
    @ViewBuilder func _body(configuration: DatePicker<Self._Label>) -> Self._Body
    typealias _Label = _DatePickerStyleLabel
}
extension DatePickerStyle where Self._Body == EmptyView {
    public func _body(configuration: DatePicker<Self._Label>) -> EmptyView { return EmptyView() }
}
public struct _DatePickerStyleLabel: View {
    public typealias Body = EmptyView
    public var body: EmptyView { return EmptyView() }
    public init() {}
}
extension DatePickerStyle where Self == DefaultDatePickerStyle {
    public static var automatic: DefaultDatePickerStyle { return DefaultDatePickerStyle() }
}
extension DatePickerStyle where Self == CompactDatePickerStyle {
    public static var compact: CompactDatePickerStyle { return CompactDatePickerStyle() }
}
extension DatePickerStyle where Self == FieldDatePickerStyle {
    public static var field: FieldDatePickerStyle { return FieldDatePickerStyle() }
}
extension DatePickerStyle where Self == GraphicalDatePickerStyle {
    public static var graphical: GraphicalDatePickerStyle { return GraphicalDatePickerStyle() }
}
extension DatePickerStyle where Self == StepperFieldDatePickerStyle {
    public static var stepperField: StepperFieldDatePickerStyle { return StepperFieldDatePickerStyle() }
}
public struct DefaultDatePickerStyle: DatePickerStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: DatePickerStyleConfiguration) -> AnyView { return AnyView(EmptyView()) }
}
public struct CompactDatePickerStyle: DatePickerStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: DatePickerStyleConfiguration) -> AnyView { return AnyView(EmptyView()) }
}
public struct FieldDatePickerStyle: DatePickerStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: DatePickerStyleConfiguration) -> AnyView { return AnyView(EmptyView()) }
}
public struct GraphicalDatePickerStyle: DatePickerStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: DatePickerStyleConfiguration) -> AnyView { return AnyView(EmptyView()) }
}
public struct StepperFieldDatePickerStyle: DatePickerStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: DatePickerStyleConfiguration) -> AnyView { return AnyView(EmptyView()) }
}

public protocol TableStyle {
    associatedtype Body: View
    typealias Configuration = TableStyleConfiguration
    @ViewBuilder func makeBody(configuration: Self.Configuration) -> Self.Body
}
extension TableStyle where Self == AutomaticTableStyle {
    public static var automatic: AutomaticTableStyle { return AutomaticTableStyle() }
}
extension TableStyle where Self == InsetTableStyle {
    public static var inset: InsetTableStyle { return InsetTableStyle() }
    public static func inset(alternatesRowBackgrounds: Bool) -> InsetTableStyle { return InsetTableStyle() }
}
extension TableStyle where Self == BorderedTableStyle {
    public static var bordered: BorderedTableStyle { return BorderedTableStyle() }
}
public struct TableStyleConfiguration { public init() {} }
public struct AutomaticTableStyle: TableStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: TableStyleConfiguration) -> AnyView { return AnyView(EmptyView()) }
}
public struct InsetTableStyle: TableStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: TableStyleConfiguration) -> AnyView { return AnyView(EmptyView()) }
}
public struct BorderedTableStyle: TableStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: TableStyleConfiguration) -> AnyView { return AnyView(EmptyView()) }
}

public struct TextEditorStyleConfiguration { public init() {} }
public protocol TextEditorStyle {
    associatedtype Body: View
    typealias Configuration = TextEditorStyleConfiguration
    @ViewBuilder func makeBody(configuration: Self.Configuration) -> Self.Body
}
extension TextEditorStyle where Self == AutomaticTextEditorStyle {
    public static var automatic: AutomaticTextEditorStyle { return AutomaticTextEditorStyle() }
}
extension TextEditorStyle where Self == PlainTextEditorStyle {
    public static var plain: PlainTextEditorStyle { return PlainTextEditorStyle() }
}
extension TextEditorStyle where Self == RoundedBorderTextEditorStyle {
    public static var roundedBorder: RoundedBorderTextEditorStyle { return RoundedBorderTextEditorStyle() }
}
public struct AutomaticTextEditorStyle: TextEditorStyle {
    public struct Body: View {
        public typealias Body = Never
        public var body: Never { fatalError() }
        public init() {}
    }
    public init() {}
    public func makeBody(configuration: TextEditorStyleConfiguration) -> AutomaticTextEditorStyle.Body { return Body() }
}
public struct PlainTextEditorStyle: TextEditorStyle {
    public typealias Body = Never
    public init() {}
    public func makeBody(configuration: TextEditorStyleConfiguration) -> PlainTextEditorStyle.Body { return AutomaticTextEditorStyle.Body() as! PlainTextEditorStyle.Body }
}
public struct RoundedBorderTextEditorStyle: TextEditorStyle {
    public typealias Body = Never
    public init() {}
    public func makeBody(configuration: TextEditorStyleConfiguration) -> RoundedBorderTextEditorStyle.Body { return AutomaticTextEditorStyle.Body() as! RoundedBorderTextEditorStyle.Body }
}

public struct LabeledContentStyleConfiguration {
    public struct Label: View, _SwiftUIViewNode {
        public typealias Body = Never
        public var body: Never { fatalError() }
        public let node: _VNode
        init(_ node: _VNode) { self.node = node }
        func _makeNode() -> _VNode { return node }
    }
    public struct Content: View, _SwiftUIViewNode {
        public typealias Body = Never
        public var body: Never { fatalError() }
        public let node: _VNode
        init(_ node: _VNode) { self.node = node }
        func _makeNode() -> _VNode { return node }
    }
    public let label: Label
    public let content: Content
    public init(label: Label, content: Content) { self.label = label; self.content = content }
}
public protocol LabeledContentStyle {
    associatedtype Body: View
    typealias Configuration = LabeledContentStyleConfiguration
    @ViewBuilder func makeBody(configuration: Self.Configuration) -> Self.Body
}
extension LabeledContentStyle where Self == AutomaticLabeledContentStyle {
    public static var automatic: AutomaticLabeledContentStyle { return AutomaticLabeledContentStyle() }
}
public struct AutomaticLabeledContentStyle: LabeledContentStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: LabeledContentStyleConfiguration) -> AnyView {
        return AnyView(HStack { configuration.label; Spacer(); configuration.content })
    }
}

public protocol MenuBarExtraStyle {
    associatedtype _Body = Never
}
public struct AutomaticMenuBarExtraStyle: MenuBarExtraStyle {
    public init() {}
}
public struct PullDownMenuBarExtraStyle: MenuBarExtraStyle {
    public init() {}
}
public struct WindowMenuBarExtraStyle: MenuBarExtraStyle {
    public init() {}
}
extension MenuBarExtraStyle where Self == AutomaticMenuBarExtraStyle {
    public static var automatic: AutomaticMenuBarExtraStyle { return AutomaticMenuBarExtraStyle() }
}
extension MenuBarExtraStyle where Self == PullDownMenuBarExtraStyle {
    public static var menu: PullDownMenuBarExtraStyle { return PullDownMenuBarExtraStyle() }
}
extension MenuBarExtraStyle where Self == WindowMenuBarExtraStyle {
    public static var window: WindowMenuBarExtraStyle { return WindowMenuBarExtraStyle() }
}

public protocol WindowStyle {
    associatedtype _Body = Never
}
public struct DefaultWindowStyle: WindowStyle {
    public init() {}
}
public struct PlainWindowStyle: WindowStyle {
    public init() {}
}
public struct HiddenTitleBarWindowStyle: WindowStyle {
    public init() {}
}
public struct TitleBarWindowStyle: WindowStyle {
    public init() {}
}
extension WindowStyle where Self == DefaultWindowStyle {
    public static var automatic: DefaultWindowStyle { return DefaultWindowStyle() }
}
extension WindowStyle where Self == PlainWindowStyle {
    public static var plain: PlainWindowStyle { return PlainWindowStyle() }
}
extension WindowStyle where Self == HiddenTitleBarWindowStyle {
    public static var hiddenTitleBar: HiddenTitleBarWindowStyle { return HiddenTitleBarWindowStyle() }
}
extension WindowStyle where Self == TitleBarWindowStyle {
    public static var titleBar: TitleBarWindowStyle { return TitleBarWindowStyle() }
}

public protocol WindowToolbarStyle {
    associatedtype _Body = Never
}
extension WindowToolbarStyle where Self == DefaultWindowToolbarStyle {
    public static var automatic: DefaultWindowToolbarStyle { return DefaultWindowToolbarStyle() }
}
extension WindowToolbarStyle where Self == ExpandedWindowToolbarStyle {
    public static var expanded: ExpandedWindowToolbarStyle { return ExpandedWindowToolbarStyle() }
}
extension WindowToolbarStyle where Self == UnifiedWindowToolbarStyle {
    public static var unified: UnifiedWindowToolbarStyle { return UnifiedWindowToolbarStyle() }
}
extension WindowToolbarStyle where Self == UnifiedCompactWindowToolbarStyle {
    public static var unifiedCompact: UnifiedCompactWindowToolbarStyle { return UnifiedCompactWindowToolbarStyle() }
}
public struct DefaultWindowToolbarStyle: WindowToolbarStyle { public init() {} }
public struct ExpandedWindowToolbarStyle: WindowToolbarStyle { public init() {} }
public struct UnifiedWindowToolbarStyle: WindowToolbarStyle { public init() {} }
public struct UnifiedCompactWindowToolbarStyle: WindowToolbarStyle { public init() {} }

public protocol NavigationViewStyle {
    associatedtype _Body = Never
    associatedtype _Body2 = Never
}
extension NavigationViewStyle where Self == DefaultNavigationViewStyle {
    public static var automatic: DefaultNavigationViewStyle { return DefaultNavigationViewStyle() }
}
extension NavigationViewStyle where Self == DoubleColumnNavigationViewStyle {
    public static var doubleColumn: DoubleColumnNavigationViewStyle { return DoubleColumnNavigationViewStyle() }
}
extension NavigationViewStyle where Self == ColumnNavigationViewStyle {
    public static var columns: ColumnNavigationViewStyle { return ColumnNavigationViewStyle() }
}
extension NavigationViewStyle where Self == StackNavigationViewStyle {
    public static var stacked: StackNavigationViewStyle { return StackNavigationViewStyle() }
}
public struct DefaultNavigationViewStyle: NavigationViewStyle { public init() {} }
public struct DoubleColumnNavigationViewStyle: NavigationViewStyle { public init() {} }
public struct ColumnNavigationViewStyle: NavigationViewStyle { public init() {} }
public struct StackNavigationViewStyle: NavigationViewStyle { public init() {} }

public protocol TabViewStyle {
    typealias Configuration = TabViewStyleConfiguration
    associatedtype _Body = Never
    associatedtype Body: View
    @ViewBuilder func makeBody(configuration: Self.Configuration) -> Self.Body
}
extension TabViewStyle where Self == DefaultTabViewStyle {
    public static var automatic: DefaultTabViewStyle { return DefaultTabViewStyle() }
}
extension TabViewStyle where Self == PageTabViewStyle {
    public static var page: PageTabViewStyle { return PageTabViewStyle() }
    public static func page(indexDisplayMode: PageTabViewStyle.IndexDisplayMode) -> PageTabViewStyle { return PageTabViewStyle() }
}
extension TabViewStyle where Self == CarouselTabViewStyle {
    public static var carousel: CarouselTabViewStyle { return CarouselTabViewStyle() }
}
extension TabViewStyle where Self == SidebarAdaptableTabViewStyle {
    public static var sidebarAdaptable: SidebarAdaptableTabViewStyle { return SidebarAdaptableTabViewStyle() }
}
extension TabViewStyle where Self == VerticalPageTabViewStyle {
    public static var verticalPage: VerticalPageTabViewStyle { return VerticalPageTabViewStyle() }
    public static func verticalPage(transitionStyle: VerticalPageTabViewStyle.TransitionStyle) -> VerticalPageTabViewStyle { return VerticalPageTabViewStyle() }
}
extension TabViewStyle where Self == TabBarOnlyTabViewStyle {
    public static var tabBarOnly: TabBarOnlyTabViewStyle { return TabBarOnlyTabViewStyle() }
}
public struct DefaultTabViewStyle: TabViewStyle {
    public init() {}
    public func makeBody(configuration: TabViewStyleConfiguration) -> some View { return configuration._body }
}
public struct PageTabViewStyle: TabViewStyle {
    public struct IndexDisplayMode: Hashable, Sendable {
        var rawValue: Int
        public static let automatic = IndexDisplayMode(rawValue: 0)
        public static let always = IndexDisplayMode(rawValue: 1)
        public static let never = IndexDisplayMode(rawValue: 2)
    }
    public init() {}
    public func makeBody(configuration: TabViewStyleConfiguration) -> some View { return configuration._body }
}
public struct CarouselTabViewStyle: TabViewStyle {
    public init() {}
    public func makeBody(configuration: TabViewStyleConfiguration) -> some View { return configuration._body }
}
public struct SidebarAdaptableTabViewStyle: TabViewStyle {
    public init() {}
    public func makeBody(configuration: TabViewStyleConfiguration) -> some View { return configuration._body }
}
public struct VerticalPageTabViewStyle: TabViewStyle {
    public struct TransitionStyle: Hashable, Sendable {
        var rawValue: Int
        public static let automatic = TransitionStyle(rawValue: 0)
        public static let blur = TransitionStyle(rawValue: 1)
        public static let zoom = TransitionStyle(rawValue: 2)
    }
    public init() {}
    public func makeBody(configuration: TabViewStyleConfiguration) -> some View { return configuration._body }
}
public struct TabBarOnlyTabViewStyle: TabViewStyle {
    public init() {}
    public func makeBody(configuration: TabViewStyleConfiguration) -> some View { return configuration._body }
}
public struct TabViewStyleConfiguration {
    public let _body: AnyView
    public init<V: View>(_ v: V) { _body = AnyView(v) }
}

public struct NavigationSplitViewStyleConfiguration { public init() {} }
public protocol NavigationSplitViewStyle {
    associatedtype Body: View
    typealias Configuration = NavigationSplitViewStyleConfiguration
    @ViewBuilder func makeBody(configuration: Self.Configuration) -> Self.Body
}
public struct AutomaticNavigationSplitViewStyle: NavigationSplitViewStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: NavigationSplitViewStyleConfiguration) -> AnyView { return AnyView(EmptyView()) }
}
public struct BalancedNavigationSplitViewStyle: NavigationSplitViewStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: NavigationSplitViewStyleConfiguration) -> AnyView { return AnyView(EmptyView()) }
}
public struct ProminentDetailNavigationSplitViewStyle: NavigationSplitViewStyle {
    public init() {}
    public typealias Body = AnyView
    public func makeBody(configuration: NavigationSplitViewStyleConfiguration) -> AnyView { return AnyView(EmptyView()) }
}
extension NavigationSplitViewStyle where Self == AutomaticNavigationSplitViewStyle {
    public static var automatic: AutomaticNavigationSplitViewStyle { return AutomaticNavigationSplitViewStyle() }
}
extension NavigationSplitViewStyle where Self == BalancedNavigationSplitViewStyle {
    public static var balanced: BalancedNavigationSplitViewStyle { return BalancedNavigationSplitViewStyle() }
}
extension NavigationSplitViewStyle where Self == ProminentDetailNavigationSplitViewStyle {
    public static var prominentDetail: ProminentDetailNavigationSplitViewStyle { return ProminentDetailNavigationSplitViewStyle() }
}

public struct SearchFieldPlacement: Sendable {
    public var rawValue: Int
    init(_ r: Int) { rawValue = r }
    public static let automatic = SearchFieldPlacement(0)
    public static let toolbar = SearchFieldPlacement(1)
    public static let sidebar = SearchFieldPlacement(2)
    public static let navigationBarDrawer = SearchFieldPlacement(3)
    public static func navigationBarDrawer(displayMode: NavigationBarDrawerDisplayMode) -> SearchFieldPlacement { return SearchFieldPlacement(3) }
    public struct NavigationBarDrawerDisplayMode: Sendable {
        var rawValue: Int
        init(_ r: Int) { rawValue = r }
        public static let automatic = NavigationBarDrawerDisplayMode(0)
        public static let always = NavigationBarDrawerDisplayMode(1)
    }
}

public struct PresentationDetent: Hashable, Sendable {
    public var kind: String
    public var value: CGFloat
    init(_ kind: String, _ value: CGFloat = 0) { self.kind = kind; self.value = value }
    public static let medium = PresentationDetent("medium", 0.5)
    public static let large = PresentationDetent("large", 1.0)
    public static func fraction(_ fraction: CGFloat) -> PresentationDetent { return PresentationDetent("fraction", fraction) }
    public static func height(_ height: CGFloat) -> PresentationDetent { return PresentationDetent("height", height) }
    public static func custom<D: CustomPresentationDetent>(_ type: D.Type) -> PresentationDetent { return PresentationDetent("custom", 0) }
    public func hash(into hasher: inout Hasher) { hasher.combine(kind); hasher.combine(value) }
    public static func == (a: PresentationDetent, b: PresentationDetent) -> Bool { return a.kind == b.kind && a.value == b.value }
    public var hashValue: Int { return kind.hashValue }
    @dynamicMemberLookup public struct Context: Sendable {
        public var maxDetentValue: CGFloat { return 600 }
        public subscript<T>(dynamicMember keyPath: KeyPath<EnvironmentValues, T>) -> T {
            return EnvironmentValues.current[keyPath: keyPath]
        }
        public init() {}
    }
}
public protocol CustomPresentationDetent {
    static func height(in context: Self.Context) -> CGFloat?
}
extension CustomPresentationDetent {
    public typealias Context = PresentationDetent.Context
}

public struct PresentationSizingContext { public init() {} }
public struct PresentationSizingRoot {
    public init() {}
    public func sizeThatFits(_ proposal: ProposedViewSize) -> CGSize { return CGSize(width: 400, height: 300) }
    public func proposedSize(for root: PresentationSizingRoot, context: PresentationSizingContext) -> ProposedViewSize { return .unspecified }
}
public protocol PresentationSizing {
    func proposedSize(for root: PresentationSizingRoot, context: PresentationSizingContext) -> ProposedViewSize
}
extension PresentationSizing {
    @_alwaysEmitIntoClient public func sticky(horizontal: Bool = false, vertical: Bool = false) -> some PresentationSizing { return self }
}
extension PresentationSizing {
    @_alwaysEmitIntoClient public func fitted(horizontal: Bool, vertical: Bool) -> some PresentationSizing { return self }
}
extension PresentationSizing where Self == AutomaticPresentationSizing {
    public static var automatic: AutomaticPresentationSizing { return AutomaticPresentationSizing() }
}
extension PresentationSizing where Self == FittedPresentationSizing {
    public static var fitted: FittedPresentationSizing { return FittedPresentationSizing() }
}
extension PresentationSizing where Self == FormPresentationSizing {
    public static var form: FormPresentationSizing { return FormPresentationSizing() }
}
extension PresentationSizing where Self == PagePresentationSizing {
    public static var page: PagePresentationSizing { return PagePresentationSizing() }
}
public struct AutomaticPresentationSizing: PresentationSizing, Sendable {
    public init() {}
    public func proposedSize(for root: PresentationSizingRoot, context: PresentationSizingContext) -> ProposedViewSize { return .unspecified }
}
public struct FittedPresentationSizing: PresentationSizing, Sendable {
    public init() {}
    public func proposedSize(for root: PresentationSizingRoot, context: PresentationSizingContext) -> ProposedViewSize { return .unspecified }
}
public struct FormPresentationSizing: PresentationSizing, Sendable {
    public init() {}
    public func proposedSize(for root: PresentationSizingRoot, context: PresentationSizingContext) -> ProposedViewSize { return .unspecified }
}
public struct PagePresentationSizing: PresentationSizing, Sendable {
    public init() {}
    public func proposedSize(for root: PresentationSizingRoot, context: PresentationSizingContext) -> ProposedViewSize { return .unspecified }
}

public protocol PreviewContextKey {
    associatedtype Value
    static var defaultValue: Self.Value { get }
}
public protocol PreviewContext {
    subscript<Key: PreviewContextKey>(key: Key.Type) -> Key.Value { get }
}
public struct PreviewDevice: RawRepresentable, ExpressibleByStringLiteral, Sendable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public init(stringLiteral value: String) { self.rawValue = value }
    public typealias ExtendedGraphemeClusterLiteralType = String
    public typealias RawValue = String
    public typealias StringLiteralType = String
    public typealias UnicodeScalarLiteralType = String
}
public enum PreviewPlatform: Sendable {
    case iOS, macOS, tvOS, watchOS
}
extension PreviewPlatform: Equatable {}
extension PreviewPlatform: Hashable {
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: self)) }
    public var hashValue: Int { return 0 }
}
// P27.3c: Remaining Apple SwiftUI top-level types not covered by P27.3a/b:
// animation/keyframes/scroll/presentation/windows/documents/toolbars/accessibility.

public struct AnimationCompletionCriteria: Hashable, Sendable {
    var rawValue: Int
    init(_ r: Int) { rawValue = r }
    public static let logicallyComplete = AnimationCompletionCriteria(0)
    public static let removed = AnimationCompletionCriteria(1)
}

public struct BackgroundTask<Request, Response>: Sendable {
    public var name: String
    public init(_ name: String = "", priority: TaskPriority = .userInitiated, @_inheritActorContext _ body: @escaping @Sendable (Request) async -> Response) {
        self.name = name
    }
}

// Keyframe animation surface
public struct _ResolvedKeyframeTrackContent<Value: Animatable> {
    public var value: Value
    public init(value: Value) { self.value = value }
    public var initialValue: Value { return value }
    public var track: [Double] = []
    /// Resolved keyframes as (time, value) pairs in timeline order.
    public var keyframes: [(Double, Value)] = []
    /// Append a keyframe at `duration` seconds after the previous one.
    public mutating func add(_ v: Value, duration: Double) {
        let t = (keyframes.last?.0 ?? 0) + max(0, duration)
        keyframes.append((t, v))
    }
    /// Total duration (time of the last keyframe).
    public var duration: Double { return keyframes.last?.0 ?? 0 }
}
public struct _ResolvedKeyframes<Value> {
    public init() {}
    public var keyframes: [(Double, Value)] = []
}

public protocol KeyframeTrackContent<Value> {
    associatedtype Value: Animatable = Self.Body.Value
    associatedtype Body: KeyframeTrackContent
    @KeyframeTrackContentBuilder<Self.Value> var body: Self.Body { get }
    func _resolve(into resolved: inout _ResolvedKeyframeTrackContent<Self.Value>)
}
extension KeyframeTrackContent where Self.Value == Self.Body.Value {
    public func _resolve(into resolved: inout _ResolvedKeyframeTrackContent<Self.Value>) {
        body._resolve(into: &resolved)
    }
}
@resultBuilder public struct KeyframeTrackContentBuilder<Value: Animatable> {
    public struct Conditional<ConditionalValue: Animatable, First: KeyframeTrackContent, Second: KeyframeTrackContent>: KeyframeTrackContent where ConditionalValue == First.Value, First.Value == Second.Value {
        public typealias Value = ConditionalValue
        public typealias Body = _EitherKeyframeContent<ConditionalValue, First, Second>
        public var body: Body { return _EitherKeyframeContent(first: First.self as! First) }
        public init(first: First) {}
        public init(second: Second) {}
        public func _resolve(into resolved: inout _ResolvedKeyframeTrackContent<ConditionalValue>) {}
    }
    public static func buildExpression<K: KeyframeTrackContent>(_ expression: K) -> K where Value == K.Value { return expression }
    public static func buildBlock() -> EmptyKeyframeTrackContent<Value> { return EmptyKeyframeTrackContent<Value>() }
    public static func buildBlock<K: KeyframeTrackContent>(_ content: K) -> K where Value == K.Value { return content }
    public static func buildEither<First: KeyframeTrackContent, Second: KeyframeTrackContent>(first component: First) -> KeyframeTrackContentBuilder<Value>.Conditional<Value, First, Second> where Value == First.Value, First.Value == Second.Value { return Conditional(first: component) }
    public static func buildPartialBlock<K: KeyframeTrackContent>(first: K) -> K where Value == K.Value { return first }
    public static func buildPartialBlock<A: KeyframeTrackContent, B: KeyframeTrackContent>(accumulated: A, next: B) -> A where Value == A.Value, A.Value == B.Value, Value == B.Value { return accumulated }
}
public struct EmptyKeyframeTrackContent<Value: Animatable>: KeyframeTrackContent {
    public typealias Body = EmptyKeyframeTrackContent<Value>
    public var body: EmptyKeyframeTrackContent<Value> { return self }
    public func _resolve(into resolved: inout _ResolvedKeyframeTrackContent<Value>) {}
}
public protocol Keyframes<Value> {
    associatedtype Value: Animatable = Self.Body.Value
    associatedtype Body: Keyframes
    @KeyframesBuilder<Self.Value> var body: Self.Body { get }
    func _resolve(into resolved: inout _ResolvedKeyframes<Self.Value>, initialValue: Self.Value, initialVelocity: Self.Value?)
}
extension Keyframes where Self.Value == Self.Body.Value {
    public func _resolve(into resolved: inout _ResolvedKeyframes<Self.Value>, initialValue: Self.Value, initialVelocity: Self.Value?) {}
}
@resultBuilder public struct KeyframesBuilder<Value: Animatable> {
    public static func buildArray(_ components: [some KeyframeTrackContent]) -> _ArrayKeyframeTrackContent<Value> { return _ArrayKeyframeTrackContent() }
    public static func buildExpression<K: KeyframeTrackContent>(_ expression: K) -> K where Value == K.Value { return expression }
    public static func buildExpression<Content: Keyframes>(_ expression: Content) -> Content where Value == Content.Value { return expression }
    public static func buildBlock<K: KeyframeTrackContent>(_ content: K) -> K where Value == K.Value { return content }
    public static func buildFinalResult<Content: KeyframeTrackContent>(_ component: Content) -> KeyframeTrack<Value, Value, Content> where Value == Content.Value { return KeyframeTrack<Value, Value, Content>(component) }
    public static func buildFinalResult<Content: Keyframes>(_ component: Content) -> Content where Value == Content.Value { return component }
    public static func buildPartialBlock<Content: Keyframes>(first: Content) -> Content where Value == Content.Value { return first }
    public static func buildEither<First: KeyframeTrackContent, Second: KeyframeTrackContent>(first component: First) -> KeyframeTrackContentBuilder<Value>.Conditional<Value, First, Second> where Value == First.Value, First.Value == Second.Value { return KeyframeTrackContentBuilder<Value>.Conditional(first: component) }
    public static func buildBlock() -> EmptyKeyframeTrackContent<Value> { return EmptyKeyframeTrackContent<Value>() }
    public static func buildPartialBlock<K: KeyframeTrackContent>(first: K) -> K where Value == K.Value { return first }
    public static func buildPartialBlock<A: KeyframeTrackContent, B: KeyframeTrackContent>(accumulated: A, next: B) -> A where Value == A.Value, Value == B.Value { return accumulated }
}
public struct KeyframeTimeline<Value: Animatable> {
    private let initial: Value
    private var resolved: [Value] = []
    private var times: [Double] = []
    public init(initialValue: Value, @KeyframesBuilder<Value> content: () -> some Keyframes<Value>) {
        self.initial = initialValue
        let kf = content()
        var r = _ResolvedKeyframes<Value>()
        kf._resolve(into: &r, initialValue: initialValue, initialVelocity: nil)
        times = [0.0]
        resolved = [initialValue]
        for (t, v) in r.keyframes {
            times.append(t)
            resolved.append(v)
        }
    }
    public var duration: TimeInterval { return times.last ?? 0 }
    public func value(time: Double) -> Value {
        guard resolved.count > 1 else { return initial }
        if time <= 0 { return resolved[0] }
        if time >= duration { return resolved[resolved.count - 1] }
        for i in 1..<times.count where time <= times[i] {
            let t0 = times[i - 1], t1 = times[i]
            let f = t1 > t0 ? (time - t0) / (t1 - t0) : 1.0
            var v = resolved[i - 1]
            v.animatableData.interpolate(towards: resolved[i].animatableData, amount: f)
            return v
        }
        return resolved[resolved.count - 1]
    }
    public func value(progress: Double) -> Value { return value(time: max(0, min(1, progress)) * duration) }
}
extension KeyframeTimeline: Sendable {}

// Scroll target behaviors / geometry / position
public struct ScrollGeometry: Equatable, Sendable {
    public var contentOffset: CGPoint
    public var contentSize: CGSize
    public var contentInsets: EdgeInsets
    public var containerSize: CGSize
    public var visibleRect: CGRect {
        return CGRect(x: contentOffset.x, y: contentOffset.y, width: containerSize.width, height: containerSize.height)
    }
    public var bounds: CGRect {
        return CGRect(x: 0, y: 0, width: contentSize.width, height: contentSize.height)
    }
    public init(contentOffset: CGPoint, contentSize: CGSize, contentInsets: EdgeInsets, containerSize: CGSize) {
        self.contentOffset = contentOffset; self.contentSize = contentSize
        self.contentInsets = contentInsets; self.containerSize = containerSize
    }
    public static func == (a: ScrollGeometry, b: ScrollGeometry) -> Bool {
        return a.contentOffset == b.contentOffset && a.contentSize == b.contentSize && a.contentInsets == b.contentInsets && a.containerSize == b.containerSize
    }
}
extension ScrollGeometry: CustomDebugStringConvertible {
    public var debugDescription: String { return "ScrollGeometry(\(contentOffset), \(contentSize))" }
}
@frozen public enum ScrollPhase: Equatable {
    case idle, tracking, interacting, decelerating, animating
    public var isScrolling: Bool { return self != .idle }
}
extension ScrollPhase: Hashable {
    public func hash(into hasher: inout Hasher) {
        switch self {
        case .idle: hasher.combine(0)
        case .tracking: hasher.combine(1)
        case .interacting: hasher.combine(2)
        case .decelerating: hasher.combine(3)
        case .animating: hasher.combine(4)
        }
    }
    public var hashValue: Int { return 0 }
}
extension ScrollPhase: Sendable {}
extension ScrollPhase: CustomDebugStringConvertible {
    public var debugDescription: String { return String(describing: self) }
}
public struct ScrollTarget {
    public var rect: CGRect
    public var anchor: UnitPoint?
    public init(rect: CGRect, anchor: UnitPoint? = nil) { self.rect = rect; self.anchor = anchor }
}
extension ScrollTarget: Hashable {
    public func hash(into hasher: inout Hasher) { hasher.combine(rect.origin.x); hasher.combine(rect.origin.y); hasher.combine(rect.size.width); hasher.combine(rect.size.height) }
    public static func == (a: ScrollTarget, b: ScrollTarget) -> Bool { return a.rect == b.rect && a.anchor == b.anchor }
    public var hashValue: Int { return 0 }
}
extension ScrollTarget: Sendable {}

public struct ScrollPosition: Sendable {
    public var isPositionedByUser: Bool = false
    public var edge: Edge? = nil
    public var point: CGPoint? = nil
    public var viewID: (any Hashable & Sendable)? = nil
    public init() {}
    public init(id: some Hashable & Sendable, anchor: UnitPoint? = nil) { self.viewID = id }
    public init(idType: (some Hashable & Sendable).Type = Never.self) {}
    public init(idType: (some Hashable & Sendable).Type = Never.self, edge: Edge) { self.edge = edge }
    public init(idType: (some Hashable & Sendable).Type = Never.self, point: CGPoint) { self.point = point }
    public init(idType: (some Hashable & Sendable).Type = Never.self, x: CGFloat, y: CGFloat) { self.point = CGPoint(x: x, y: y) }
    public init(idType: (some Hashable & Sendable).Type = Never.self, x: CGFloat) { self.point = CGPoint(x: x, y: 0) }
    public init(idType: (some Hashable & Sendable).Type = Never.self, y: CGFloat) { self.point = CGPoint(x: 0, y: y) }
    public mutating func scrollTo(id: some Hashable & Sendable, anchor: UnitPoint? = nil) { viewID = id }
    public mutating func scrollTo(edge: Edge) { self.edge = edge }
    public mutating func scrollTo(point: CGPoint) { self.point = point }
    public mutating func scrollTo(x: CGFloat, y: CGFloat) { point = CGPoint(x: x, y: y) }
    public mutating func scrollTo(y: CGFloat) { point = CGPoint(x: point?.x ?? 0, y: y) }
    public func viewID<T: Hashable & Sendable>(type: T.Type) -> T? { return viewID as? T }
}
extension ScrollPosition: Equatable {
    public static func == (lhs: ScrollPosition, rhs: ScrollPosition) -> Bool {
        return lhs.point == rhs.point && lhs.edge == rhs.edge && String(describing: lhs.viewID) == String(describing: rhs.viewID)
    }
}

@dynamicMemberLookup public struct ScrollTargetBehaviorContext: Sendable {
    public var containerSize: CGSize = .zero
    public var contentSize: CGSize = .zero
    public var contentOffset: CGPoint = .zero
    public var contentInsets: EdgeInsets = EdgeInsets()
    public var axes: Axis.Set = [.horizontal, .vertical]
    public var velocity: CGVector = CGVector(dx: 0, dy: 0)
    public init() {}
    public subscript<T>(dynamicMember keyPath: KeyPath<EnvironmentValues, T>) -> T {
        return EnvironmentValues.current[keyPath: keyPath]
    }
}
public struct _ScrollTargetBehaviorEnvironmentContext {
    public init() {}
}
public protocol ScrollTargetBehavior {
    typealias TargetContext = ScrollTargetBehaviorContext
    func updateTarget(_ target: inout ScrollTarget, context: Self.TargetContext)
    static func _makeInputs(_ behavior: _GraphValue<Self>, inputs: inout _ViewInputs)
    func _updateEnvironment(_ env: inout EnvironmentValues, context: _ScrollTargetBehaviorEnvironmentContext)
}
extension ScrollTargetBehavior {
    public static func _makeInputs(_ behavior: _GraphValue<Self>, inputs: inout _ViewInputs) {}
    public func _updateEnvironment(_ env: inout EnvironmentValues, context: _ScrollTargetBehaviorEnvironmentContext) {}
}
public struct PagingScrollTargetBehavior: ScrollTargetBehavior, Sendable {
    public init() {}
    public func updateTarget(_ target: inout ScrollTarget, context: TargetContext) {}
}
extension ScrollTargetBehavior where Self == PagingScrollTargetBehavior {
    @_alwaysEmitIntoClient public static var paging: PagingScrollTargetBehavior { return PagingScrollTargetBehavior() }
}
public struct ViewAlignedScrollTargetBehavior: ScrollTargetBehavior, Sendable {
    public struct LimitBehavior: Sendable {
        var rawValue: Int
        init(_ r: Int) { rawValue = r }
        public static let automatic = LimitBehavior(0)
        public static let always = LimitBehavior(1)
        public static let alwaysByFew = LimitBehavior(2)
        public static let alwaysByOne = LimitBehavior(3)
        public static let never = LimitBehavior(4)
    }
    public var limitBehavior: LimitBehavior
    public init(limitBehavior: LimitBehavior = .automatic) { self.limitBehavior = limitBehavior }
    public func updateTarget(_ target: inout ScrollTarget, context: TargetContext) {}
}
extension ScrollTargetBehavior where Self == ViewAlignedScrollTargetBehavior {
    @_alwaysEmitIntoClient public static var viewAligned: ViewAlignedScrollTargetBehavior { return ViewAlignedScrollTargetBehavior() }
    @_alwaysEmitIntoClient public static func viewAligned(limitBehavior: ViewAlignedScrollTargetBehavior.LimitBehavior) -> Self { return ViewAlignedScrollTargetBehavior(limitBehavior: limitBehavior) }
}
@frozen public struct AnyScrollTargetBehavior: ScrollTargetBehavior {
    public var base: any ScrollTargetBehavior
    @inlinable public init(_ base: some ScrollTargetBehavior) { self.base = base }
    @inlinable public func updateTarget(_ target: inout ScrollTarget, context: TargetContext) { base.updateTarget(&target, context: context) }
}
public struct ScrollTransitionConfiguration: Equatable, Sendable {
    public static let identity = ScrollTransitionConfiguration()
    public static let animated = ScrollTransitionConfiguration()
    public static func animated(_ animation: Animation) -> ScrollTransitionConfiguration { return animated }
    public static func interactive(_ animation: Animation?) -> ScrollTransitionConfiguration { return identity }
    public func animation(_ animation: Animation?) -> ScrollTransitionConfiguration { return self }
}
extension ScrollTransitionConfiguration: Hashable {
    public func hash(into hasher: inout Hasher) {}
    public var hashValue: Int { return 0 }
}
public enum ScrollTransitionPhase: Hashable, Sendable {
    case topLeading
    case identity
    case bottomTrailing
    public var isIdentity: Bool { return self == .identity }
}
public struct ScrollTransitionConfigurationPhaseContext {
    public init() {}
}
public struct ScrollTransitionPhaseContext {
    public init() {}
}
public struct ScrollInputKind: Hashable, Sendable {
    var rawValue: Int
    public static let scrollWheel = ScrollInputKind(rawValue: 0)
    public static let directTouch = ScrollInputKind(rawValue: 1)
    public static let indirectTouch = ScrollInputKind(rawValue: 2)
}
public struct ScrollInputBehavior: Equatable, Sendable {
    var rawValue: Int
    public static let automatic = ScrollInputBehavior(rawValue: 0)
    public static let enabled = ScrollInputBehavior(rawValue: 1)
    public static let disabled = ScrollInputBehavior(rawValue: 2)
    public static func automatic(_ kind: ScrollInputKind) -> ScrollInputBehavior { return automatic }
    public static func enabled(_ kind: ScrollInputKind) -> ScrollInputBehavior { return enabled }
    public static func disabled(_ kind: ScrollInputKind) -> ScrollInputBehavior { return disabled }
}
public struct ScrollAnchorRole: Hashable, Sendable {
    public init(rawValue: Int) { self.rawValue = rawValue }
    var rawValue: Int
    public static let initialization = ScrollAnchorRole(rawValue: 0)
    public static let sizeChanges = ScrollAnchorRole(rawValue: 1)
    public static let alignment = ScrollAnchorRole(rawValue: 2)
    public static let offsetChanges = ScrollAnchorRole(rawValue: 3)
    public static let userScroll = ScrollAnchorRole(rawValue: 4)
    public static let initialOffset = ScrollAnchorRole(rawValue: 5)
}
public struct ScrollContentOffsetAdjustmentBehavior: Equatable, Sendable {
    var rawValue: Int
    public static let automatic = ScrollContentOffsetAdjustmentBehavior(rawValue: 0)
    public static let disabled = ScrollContentOffsetAdjustmentBehavior(rawValue: 1)
}
public struct ScrollPhaseChangeContext {
    public var geometry: ScrollGeometry = ScrollGeometry(contentOffset: .zero, contentSize: .zero, contentInsets: EdgeInsets(), containerSize: .zero)
    public var velocity: CGVector? = nil
    public init() {}
}
public struct ScrollViewProxy {
    public func scrollTo<ID: Hashable>(_ id: ID, anchor: UnitPoint? = nil) {}
    public init() {}
}
public struct ScrollBounceBehaviorExtras {
    public init() {}
}

// Presentation / Window / Scene / Document types
public struct WindowLevel: Hashable, Sendable {
    var rawValue: Int
    public init(rawValue: Int = 0) { self.rawValue = rawValue }
    public static let normal = WindowLevel(rawValue: 0)
    public static let floating = WindowLevel(rawValue: 1)
    public static let submenu = WindowLevel(rawValue: 2)
    public static let tornOffMenu = WindowLevel(rawValue: 3)
    public static let modalPanel = WindowLevel(rawValue: 4)
    public static let mainMenu = WindowLevel(rawValue: 5)
    public static let status = WindowLevel(rawValue: 6)
    public static let popUpMenu = WindowLevel(rawValue: 7)
    public static let screenSaver = WindowLevel(rawValue: 8)
    public static let dock = WindowLevel(rawValue: 9)
    public static let desktopIcon = WindowLevel(rawValue: 10)
    public static let desktop = WindowLevel(rawValue: 11)
    public static let cursor = WindowLevel(rawValue: 12)
    public static let assistiveTechHigh = WindowLevel(rawValue: 13)
    public static let overlay = WindowLevel(rawValue: 14)
    public static let helpTag = WindowLevel(rawValue: 15)
    public static let toolTip = WindowLevel(rawValue: 16)
    public static let critical = WindowLevel(rawValue: 17)
    public static let floatingExtras = WindowLevel(rawValue: 18)
    public static let automatic = WindowLevel(rawValue: 0)
}
public struct WindowPlacement: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = WindowPlacement(rawValue: 0)
    public static let cascading = WindowPlacement(rawValue: 1)
    public static let centered = WindowPlacement(rawValue: 2)
    public static let tiled = WindowPlacement(rawValue: 3)
    public static let offset = WindowPlacement(rawValue: 4)
    public static func offset(x: CGFloat, y: CGFloat) -> WindowPlacement { return .offset }
}
public struct WindowPlacementContext {
    public var defaultDisplay: DisplayProxy = DisplayProxy()
    public var windows: [WindowProxy] = []
    public init() {}
}
public struct WindowIdealSize: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = WindowIdealSize(rawValue: 0)
    public static let fitted = WindowIdealSize(rawValue: 1)
    public static let maximum = WindowIdealSize(rawValue: 2)
}
public struct WindowInteractionBehavior: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = WindowInteractionBehavior(rawValue: 0)
    public static let enabled = WindowInteractionBehavior(rawValue: 1)
    public static let disabled = WindowInteractionBehavior(rawValue: 2)
}
public struct WindowManagerRole: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = WindowManagerRole(rawValue: 0)
    public static let principal = WindowManagerRole(rawValue: 1)
    public static let auxiliary = WindowManagerRole(rawValue: 2)
}
public struct WindowResizability: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = WindowResizability(rawValue: 0)
    public static let contentSize = WindowResizability(rawValue: 1)
    public static let contentMinSize = WindowResizability(rawValue: 2)
}
public struct WindowToolbarFullScreenVisibility: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = WindowToolbarFullScreenVisibility(rawValue: 0)
    public static let visible = WindowToolbarFullScreenVisibility(rawValue: 1)
    public static let hidden = WindowToolbarFullScreenVisibility(rawValue: 2)
}
public struct WindowProxy {
    public var id: String = ""
    public var phase: ScenePhase = .active
    public init() {}
}
public struct WindowLayoutRoot {
    public var proposedSize: ProposedViewSize = .unspecified
    public init() {}
}
public struct WindowBackgroundShapeStyle: ShapeStyle {
    public init() {}
    public typealias Resolved = Never
    public func _apply(to shape: inout _ShapeStyle_Shape) {}
    public func resolve(in environment: EnvironmentValues) -> Never { fatalError() }
}
public struct WindowStyleRenamePlaceholder { public init() {} }

public struct ScenePadding: Hashable, Sendable {
    var rawValue: Int
    public static let minimum = ScenePadding(rawValue: 0)
    public static let standard = ScenePadding(rawValue: 1)
}
public struct SceneLaunchBehavior: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = SceneLaunchBehavior(rawValue: 0)
    public static let suppressed = SceneLaunchBehavior(rawValue: 1)
    public static let presented = SceneLaunchBehavior(rawValue: 2)
}
public struct SceneRestorationBehavior: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = SceneRestorationBehavior(rawValue: 0)
    public static let enabled = SceneRestorationBehavior(rawValue: 1)
    public static let disabled = SceneRestorationBehavior(rawValue: 2)
}
public struct NSHostingSizingOptions: OptionSet, Sendable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }
    public static let intrinsicContentSize = NSHostingSizingOptions(rawValue: 1 << 0)
    public static let minSize = NSHostingSizingOptions(rawValue: 1 << 1)
    public static let maxSize = NSHostingSizingOptions(rawValue: 1 << 2)
    public static let preferredContentSize = NSHostingSizingOptions(rawValue: 1 << 3)
    public static let standardBounds = NSHostingSizingOptions(rawValue: 1 << 4)
    public static let idealSize = NSHostingSizingOptions(rawValue: 1 << 5)
    public typealias ArrayLiteralElement = NSHostingSizingOptions
    public typealias Element = NSHostingSizingOptions
    public typealias RawValue = Int
}
public struct NSHostingSceneBridgingOptions: OptionSet, Sendable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }
    public static let title = NSHostingSceneBridgingOptions(rawValue: 1 << 0)
    public static let toolbars = NSHostingSceneBridgingOptions(rawValue: 1 << 1)
    public static let all: NSHostingSceneBridgingOptions = [.title, .toolbars]
    public typealias ArrayLiteralElement = NSHostingSceneBridgingOptions
    public typealias Element = NSHostingSceneBridgingOptions
    public typealias RawValue = Int
}

public struct NavigationSplitViewColumn: Hashable, Sendable {
    var rawValue: Int
    public static let sidebar = NavigationSplitViewColumn(rawValue: 0)
    public static let content = NavigationSplitViewColumn(rawValue: 1)
    public static let detail = NavigationSplitViewColumn(rawValue: 2)
}
public struct NavigationBarItem: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = NavigationBarItem(rawValue: 0)
    public static let title = NavigationBarItem(rawValue: 1)
    public static let largeTitle = NavigationBarItem(rawValue: 2)
    public static let backButton = NavigationBarItem(rawValue: 3)
}
public protocol NavigationTransition {
    associatedtype Body: View
    @ViewBuilder var body: Self.Body { get }
}
public struct AutomaticNavigationTransition: NavigationTransition {
    public var body: EmptyView { return EmptyView() }
    public init() {}
}
public struct ZoomNavigationTransition: NavigationTransition {
    public var id: AnyHashable
    public var body: EmptyView { return EmptyView() }
    public init(id: AnyHashable) { self.id = id }
}
public protocol MatchedTransitionSourceConfiguration: Sendable {}
extension MatchedTransitionSourceConfiguration {
    public func configuration(_ configuration: some MatchedTransitionSourceConfiguration) -> Self { return self }
}
public struct EmptyMatchedTransitionSourceConfiguration: MatchedTransitionSourceConfiguration {
    public init() {}
}
public struct MatchedGeometryProperties: OptionSet, Sendable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public static let position = MatchedGeometryProperties(rawValue: 1 << 0)
    public static let size = MatchedGeometryProperties(rawValue: 1 << 1)
    public static let frame: MatchedGeometryProperties = [.position, .size]
    public typealias ArrayLiteralElement = MatchedGeometryProperties
    public typealias Element = MatchedGeometryProperties
    public typealias RawValue = UInt32
}
public enum TransitionPhase: Hashable, Sendable {
    case willAppear
    case identity
    case didDisappear
}
public struct TransitionProperties: Sendable {
    public var hasMotion: Bool = true
    public init(hasMotion: Bool = true) { self.hasMotion = hasMotion }
}

// Hashable / document / app extras
public struct FileDocumentConfiguration<Document: FileDocument> {
    public var document: Document
    public var fileURL: URL?
    public var isEditable: Bool = true
    public init(document: Document, fileURL: URL? = nil) { self.document = document; self.fileURL = fileURL }
}
public struct FileDocumentReadConfiguration {
    public var contentType: UTType
    public var file: FileWrapper
    public init(contentType: UTType = .data, file: FileWrapper = FileWrapper()) { self.contentType = contentType; self.file = file }
}
public struct FileDocumentWriteConfiguration {
    public var contentType: UTType
    public var existingDocument: Any?
    public var existingFile: FileWrapper?
    public init(contentType: UTType = .data, existingDocument: Any? = nil, existingFile: FileWrapper? = nil) { self.contentType = contentType; self.existingDocument = existingDocument; self.existingFile = existingFile }
}
public protocol FileDocument: Sendable {
    associatedtype ReadingConfiguration = FileDocumentReadConfiguration
    associatedtype WritingConfiguration = FileDocumentWriteConfiguration
    static var readableContentTypes: [UTType] { get }
    static var writableContentTypes: [UTType] { get }
    init(configuration: Self.ReadingConfiguration) throws
    func fileWrapper(configuration: Self.WritingConfiguration) throws -> FileWrapper
}
public extension FileDocument {
    static var writableContentTypes: [UTType] { return readableContentTypes }
}
public protocol ReferenceFileDocument: AnyObject, ObservableObject, Sendable {
    associatedtype Snapshot = Any
    static var readableContentTypes: [UTType] { get }
    static var writableContentTypes: [UTType] { get }
    init(configuration: FileDocumentReadConfiguration) throws
    func snapshot(contentType: UTType) throws -> Self.Snapshot
    func fileWrapper(snapshot: Self.Snapshot, configuration: FileDocumentWriteConfiguration) throws -> FileWrapper
}
public extension ReferenceFileDocument {
    static var writableContentTypes: [UTType] { return readableContentTypes }
}

public struct SharePreview<Image, Icon> {
    public var title: String
    public var image: Image
    public var icon: Icon
    public init(_ title: String, image: Image, icon: Icon) { self.title = title; self.image = image; self.icon = icon }
}
extension SharePreview where Icon == Never {
    public init(_ title: String, image: Image) { self.title = title; self.image = image; self.icon = Never.self as! Never }
    public init(_ titleKey: LocalizedStringKey, image: Image) { self.title = titleKey.key; self.image = image; self.icon = Never.self as! Never }
    public init<S: StringProtocol>(_ title: S, image: Image) { self.title = String(title); self.image = image; self.icon = Never.self as! Never }
    public init(_ title: Text, image: Image) { self.title = title.content; self.image = image; self.icon = Never.self as! Never }
}
extension SharePreview where Image == Never {
    public init(_ title: String, icon: Icon) { self.title = title; self.image = Never.self as! Never; self.icon = icon }
    public init(_ titleKey: LocalizedStringKey, icon: Icon) { self.title = titleKey.key; self.image = Never.self as! Never; self.icon = icon }
    public init<S: StringProtocol>(_ title: S, icon: Icon) { self.title = String(title); self.image = Never.self as! Never; self.icon = icon }
    public init(_ title: Text, icon: Icon) { self.title = title.content; self.image = Never.self as! Never; self.icon = icon }
}
extension SharePreview where Image == Never, Icon == Never {
    public init(_ title: String) { self.title = title; self.image = Never.self as! Never; self.icon = Never.self as! Never }
    public init(_ titleKey: LocalizedStringKey) { self.title = titleKey.key; self.image = Never.self as! Never; self.icon = Never.self as! Never }
    public init<S: StringProtocol>(_ title: S) { self.title = String(title); self.image = Never.self as! Never; self.icon = Never.self as! Never }
    public init(_ title: Text) { self.title = title.content; self.image = Never.self as! Never; self.icon = Never.self as! Never }
}
public struct SnapshotData {
    public var identifier: String = ""
    public var reason: String = ""
    public init() {}
}
public struct SnapshotResponse {
    public init() {}
}
public struct DisplayProxy {
    public var bounds: CGRect = CGRect(x: 0, y: 0, width: 1920, height: 1080)
    public var visibleRect: CGRect { return bounds }
    public var safeAreaInsets: EdgeInsets = EdgeInsets()
    public init() {}
    public static func == (a: DisplayProxy, b: DisplayProxy) -> Bool { return a.bounds == b.bounds && a.safeAreaInsets == b.safeAreaInsets }
}
public protocol DocumentBaseBox<Document>: AnyObject {
    associatedtype Document
    var base: Document! { get set }
}
public struct DocumentLaunchGeometryProxy {
    public var frame: CGRect = .zero
    public var titleViewFrame: CGRect = .zero
    public init() {}
}
public struct TypesettingLanguage: Hashable, Sendable {
    var value: String
    public init(_ value: String) { self.value = value }
    public static let automatic = TypesettingLanguage("automatic")
    public static func language(_ code: String) -> TypesettingLanguage { return TypesettingLanguage(code) }
}
public struct WritingToolsBehavior: Hashable, Sendable {
    var rawValue: Int
    public init(rawValue: Int = 0) { self.rawValue = rawValue }
    public static let automatic = WritingToolsBehavior(rawValue: 0)
    public static let complete = WritingToolsBehavior(rawValue: 1)
    public static let limited = WritingToolsBehavior(rawValue: 2)
    public static let disabled = WritingToolsBehavior(rawValue: 3)
}
public struct InterfaceOrientation: Hashable, Sendable, CaseIterable, Identifiable {
    public var rawValue: String
    public init(rawValue: String = "portrait") { self.rawValue = rawValue }
    public var id: String { return rawValue }
    public static let portrait = InterfaceOrientation(rawValue: "portrait")
    public static let portraitUpsideDown = InterfaceOrientation(rawValue: "portraitUpsideDown")
    public static let landscapeLeft = InterfaceOrientation(rawValue: "landscapeLeft")
    public static let landscapeRight = InterfaceOrientation(rawValue: "landscapeRight")
    public static let allCases: [InterfaceOrientation] = [.portrait, .portraitUpsideDown, .landscapeLeft, .landscapeRight]
}
public struct AccessibilityActionKind: Equatable, Sendable {
    public var rawValue: Int
    public static let `default` = AccessibilityActionKind(rawValue: 0)
    public static let escape = AccessibilityActionKind(rawValue: 1)
    public static let magicTap = AccessibilityActionKind(rawValue: 2)
    public init(rawValue: Int) { self.rawValue = rawValue }
    public static func named(_ name: String) -> AccessibilityActionKind { return AccessibilityActionKind(rawValue: 100) }
}
public enum AccessibilityAdjustmentDirection: Hashable, Sendable {
    case increment
    case decrement
}
public struct AccessibilityChildBehavior: Hashable, Sendable {
    var rawValue: Int
    public static let ignore = AccessibilityChildBehavior(rawValue: 0)
    public static let contain = AccessibilityChildBehavior(rawValue: 1)
    public static let combine = AccessibilityChildBehavior(rawValue: 2)
}
public enum AccessibilityHeadingLevel: UInt, Hashable, Sendable {
    case unspecified = 0
    case h1 = 1
    case h2 = 2
    case h3 = 3
    case h4 = 4
    case h5 = 5
    case h6 = 6
}
public enum AccessibilityLabeledPairRole: Hashable, Sendable {
    case content
    case label
}
public struct AccessibilityTechnologies: SetAlgebra, Sendable {
    public var rawValue: Int
    public init(rawValue: Int = 0) { self.rawValue = rawValue }
    public init() { rawValue = 0 }
    public static let voiceOver = AccessibilityTechnologies(rawValue: 1 << 0)
    public static let switchControl = AccessibilityTechnologies(rawValue: 1 << 1)
    public static let speech = AccessibilityTechnologies(rawValue: 1 << 2)
    public static let magnification = AccessibilityTechnologies(rawValue: 1 << 3)
    public static let assistiveTouch = AccessibilityTechnologies(rawValue: 1 << 4)
    public func contains(_ member: AccessibilityTechnologies) -> Bool { return rawValue & member.rawValue != 0 }
    public func union(_ other: AccessibilityTechnologies) -> AccessibilityTechnologies { return AccessibilityTechnologies(rawValue: rawValue | other.rawValue) }
    public func intersection(_ other: AccessibilityTechnologies) -> AccessibilityTechnologies { return AccessibilityTechnologies(rawValue: rawValue & other.rawValue) }
    public func symmetricDifference(_ other: AccessibilityTechnologies) -> AccessibilityTechnologies { return AccessibilityTechnologies(rawValue: rawValue ^ other.rawValue) }
    public mutating func formUnion(_ other: AccessibilityTechnologies) { rawValue |= other.rawValue }
    public mutating func formIntersection(_ other: AccessibilityTechnologies) { rawValue &= other.rawValue }
    public mutating func formSymmetricDifference(_ other: AccessibilityTechnologies) { rawValue ^= other.rawValue }
    public mutating func insert(_ newMember: AccessibilityTechnologies) -> (inserted: Bool, memberAfterInsert: AccessibilityTechnologies) { rawValue |= newMember.rawValue; return (true, newMember) }
    public mutating func remove(_ member: AccessibilityTechnologies) -> AccessibilityTechnologies? { rawValue &= ~member.rawValue; return member }
    public mutating func update(with newMember: AccessibilityTechnologies) -> AccessibilityTechnologies? { return nil }
    public static func == (a: AccessibilityTechnologies, b: AccessibilityTechnologies) -> Bool { return a.rawValue == b.rawValue }
}
extension AccessibilityTraits {
    public static let isButton = AccessibilityTraits(rawValue: 1 << 0)
    public static let isHeader = AccessibilityTraits(rawValue: 1 << 2)
    public static let isSelected = AccessibilityTraits(rawValue: 1 << 3)
    public static let isLink = AccessibilityTraits(rawValue: 1 << 1)
    public static let isSearchField = AccessibilityTraits(rawValue: 1 << 11)
    public static let isImage = AccessibilityTraits(rawValue: 1 << 4)
    public static let isKeyboardKey = AccessibilityTraits(rawValue: 1 << 6)
    public static let isStaticText = AccessibilityTraits(rawValue: 1 << 7)
    public static let isSummaryElement = AccessibilityTraits(rawValue: 1 << 8)
    public static let isTabBar = AccessibilityTraits(rawValue: 1 << 18)
}
public struct AccessibilityTraits: SetAlgebra, Sendable {
    public var rawValue: UInt64
    public init(rawValue: UInt64 = 0) { self.rawValue = rawValue }
    public init() { rawValue = 0 }
    public static let button = AccessibilityTraits(rawValue: 1 << 0)
    public static let link = AccessibilityTraits(rawValue: 1 << 1)
    public static let header = AccessibilityTraits(rawValue: 1 << 2)
    public static let selected = AccessibilityTraits(rawValue: 1 << 3)
    public static let image = AccessibilityTraits(rawValue: 1 << 4)
    public static let playsSound = AccessibilityTraits(rawValue: 1 << 5)
    public static let keyboardKey = AccessibilityTraits(rawValue: 1 << 6)
    public static let staticText = AccessibilityTraits(rawValue: 1 << 7)
    public static let summaryElement = AccessibilityTraits(rawValue: 1 << 8)
    public static let notEnabled = AccessibilityTraits(rawValue: 1 << 9)
    public static let updatesFrequently = AccessibilityTraits(rawValue: 1 << 10)
    public static let searchField = AccessibilityTraits(rawValue: 1 << 11)
    public static let startsMediaSession = AccessibilityTraits(rawValue: 1 << 12)
    public static let adjustable = AccessibilityTraits(rawValue: 1 << 13)
    public static let allowsDirectInteraction = AccessibilityTraits(rawValue: 1 << 14)
    public static let causesPageTurn = AccessibilityTraits(rawValue: 1 << 15)
    public static let isModal = AccessibilityTraits(rawValue: 1 << 16)
    public static let isToggle = AccessibilityTraits(rawValue: 1 << 17)
    public func contains(_ m: AccessibilityTraits) -> Bool { return rawValue & m.rawValue != 0 }
    public func union(_ o: AccessibilityTraits) -> AccessibilityTraits { return AccessibilityTraits(rawValue: rawValue | o.rawValue) }
    public func intersection(_ o: AccessibilityTraits) -> AccessibilityTraits { return AccessibilityTraits(rawValue: rawValue & o.rawValue) }
    public func symmetricDifference(_ o: AccessibilityTraits) -> AccessibilityTraits { return AccessibilityTraits(rawValue: rawValue ^ o.rawValue) }
    public mutating func formUnion(_ o: AccessibilityTraits) { rawValue |= o.rawValue }
    public mutating func formIntersection(_ o: AccessibilityTraits) { rawValue &= o.rawValue }
    public mutating func formSymmetricDifference(_ o: AccessibilityTraits) { rawValue ^= o.rawValue }
    public mutating func insert(_ m: AccessibilityTraits) -> (inserted: Bool, memberAfterInsert: AccessibilityTraits) { rawValue |= m.rawValue; return (true, m) }
    public mutating func remove(_ m: AccessibilityTraits) -> AccessibilityTraits? { rawValue &= ~m.rawValue; return m }
    public mutating func update(with m: AccessibilityTraits) -> AccessibilityTraits? { return nil }
    public static func == (a: AccessibilityTraits, b: AccessibilityTraits) -> Bool { return a.rawValue == b.rawValue }
}
extension AccessibilityTextContentType {
    public static let plain = AccessibilityTextContentType("plain")
}
public struct AccessibilityTextContentType: Hashable, Sendable {
    var value: String
    public init(_ v: String) { value = v }
    public static let plainText = AccessibilityTextContentType("plain")
    public static let console = AccessibilityTextContentType("console")
    public static let fileSystem = AccessibilityTextContentType("fileSystem")
    public static let messaging = AccessibilityTextContentType("messaging")
    public static let narrative = AccessibilityTextContentType("narrative")
    public static let numeric = AccessibilityTextContentType("numeric")
    public static let URL = AccessibilityTextContentType("url")
    public static let email = AccessibilityTextContentType("email")
    public static let phoneNumber = AccessibilityTextContentType("phone")
}
public struct AccessibilityCustomContentKey: Hashable, Sendable {
    public var key: String
    public init(_ key: String) { self.key = key }
    public init(_ key: LocalizedStringKey) { self.key = key.key }
    public init(_ key: String, id: String) { self.key = key }
}
public struct AccessibilityActionCategory: Equatable, Sendable {
    var value: String
    public init(_ value: String) { self.value = value }
    public static let edit = AccessibilityActionCategory("edit")
    public static let `default` = AccessibilityActionCategory("default")
}
public struct AccessibilityDirectTouchOptions: OptionSet, Sendable {
    public let rawValue: AccessibilityDirectTouchOptions.RawValue
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public static let silentOnTouch = AccessibilityDirectTouchOptions(rawValue: 1)
    public static let requiresActivation = AccessibilityDirectTouchOptions(rawValue: 2)
    public typealias ArrayLiteralElement = AccessibilityDirectTouchOptions
    public typealias Element = AccessibilityDirectTouchOptions
    public typealias RawValue = UInt
}
public struct AccessibilityZoomGestureAction {
    public enum Direction: Hashable, Sendable { case zoomIn, zoomOut }
    public var id: AnyHashable?
    public var location: UnitPoint = .center
    public var point: CGPoint = .zero
    public var direction: Direction = .zoomIn
}
extension AccessibilitySystemRotor {
    public static let misspelledWords = AccessibilitySystemRotor()
}
public struct AccessibilitySystemRotor: Sendable {
    public struct HeadingLevel: Sendable { var rawValue: UInt; public static let h1 = HeadingLevel(rawValue: 1); public static let h2 = HeadingLevel(rawValue: 2); public static let h3 = HeadingLevel(rawValue: 3); public static let h4 = HeadingLevel(rawValue: 4); public static let h5 = HeadingLevel(rawValue: 5); public static let h6 = HeadingLevel(rawValue: 6) }
    public static let headings = AccessibilitySystemRotor()
    public static func headings(level: HeadingLevel) -> AccessibilitySystemRotor { return AccessibilitySystemRotor() }
    public static let links = AccessibilitySystemRotor()
    public static let tables = AccessibilitySystemRotor()
    public static let lists = AccessibilitySystemRotor()
    public static let images = AccessibilitySystemRotor()
    public static let boldText = AccessibilitySystemRotor()
    public static let italicText = AccessibilitySystemRotor()
    public static let underlineText = AccessibilitySystemRotor()
    public static let landmarks = AccessibilitySystemRotor()
    public static let formControls = AccessibilitySystemRotor()
    public static let textFields = AccessibilitySystemRotor()
    public init() {}
}
public struct AccessibilityRotorEntry<ID: Hashable> {
    public var id: ID
    public init(_ id: ID, in namespace: Namespace.ID, text: Text? = nil) { self.id = id }
    public var handler: (() -> Void)?
}
public protocol AccessibilityRotorContent {
    associatedtype Body: AccessibilityRotorContent
    @AccessibilityRotorContentBuilder var body: Self.Body { get }
    associatedtype _Body = Never
}
public struct _AccessibilityRotorContentEmpty: AccessibilityRotorContent {
    public typealias Body = _AccessibilityRotorContentEmpty
    public var body: _AccessibilityRotorContentEmpty { return self }
}
@resultBuilder public struct AccessibilityRotorContentBuilder {
    public static func buildBlock() -> Never { fatalError() }
    public static func buildBlock<Content: AccessibilityRotorContent>(_ content: Content) -> Content { return content }
    public static func buildOptional(_ content: (any AccessibilityRotorContent)?) -> Never { fatalError() }
    public static func buildExpression<Content: AccessibilityRotorContent>(_ content: Content) -> Content { return content }
    public static func buildEither<TrueContent: AccessibilityRotorContent, FalseContent: AccessibilityRotorContent>(first: TrueContent) -> _ConditionalContent<TrueContent, FalseContent> { _ConditionalContent(storage: .trueContent(first)) }
    public static func buildIf<Content: AccessibilityRotorContent>(_ content: Content?) -> Content? { return content }
}
public protocol AccessibilityQuickActionStyle {
    associatedtype Body: View
    @ViewBuilder func makeBody(configuration: Self.Configuration) -> Self.Body
    typealias Configuration = AccessibilityQuickActionConfiguration
}
public struct AccessibilityQuickActionConfiguration {
    public init() {}
}
public struct AccessibilityQuickActionOutlineStyle: AccessibilityQuickActionStyle {
    public init() {}
    public func makeBody(configuration: AccessibilityQuickActionConfiguration) -> some View { return EmptyView() }
}
public struct AccessibilityQuickActionPromptStyle: AccessibilityQuickActionStyle {
    public init() {}
    public func makeBody(configuration: AccessibilityQuickActionConfiguration) -> some View { return EmptyView() }
}
@propertyWrapper
public struct AccessibilityFocusState<Value: Hashable>: DynamicProperty {
    final class Box { var value: Value; init(_ v: Value) { value = v } }
    var box: Box
    public init() where Value: ExpressibleByNilLiteral { self.box = Box(nil) }
    public init() where Value == Bool { self.box = Box(false as! Value) }
    public init(for technologies: AccessibilityTechnologies) where Value == Bool { self.box = Box(false as! Value) }
    public init(_ value: Value) { self.box = Box(value) }
    public var wrappedValue: Value { get { return box.value } nonmutating set { box.value = newValue } }
    public var projectedValue: AccessibilityFocusState<Value>.Binding { return Binding() }
    public struct Binding {
        public var wrappedValue: Value { get { return Value.self as! Value } nonmutating set {} }
        public init() {}
    }
}
public struct AXChartDescriptor {
    public init() {}
}
public protocol AXChartDescriptorRepresentable {
    func makeChartDescriptor() -> AXChartDescriptor
    func updateChartDescriptor(_ descriptor: AXChartDescriptor)
}
extension AXChartDescriptorRepresentable {
    public func updateChartDescriptor(_ descriptor: AXChartDescriptor) {}
}
public struct DisabledTextSelectability: TextSelectability {
    public static let allowsSelection = false
    public init() {}
}
public struct EnabledTextSelectability: TextSelectability {
    public static let allowsSelection = true
    public init() {}
}
public protocol TextSelectability {
    static var allowsSelection: Bool { get }
}
public struct TextSelection: Equatable, Hashable, Sendable {
    public enum Indices: Equatable, Hashable {
        case selection(Range<String.Index>)
        case multiSelection(RangeSet<String.Index>)
    }
    public var indices: TextSelection.Indices
    public var affinity: TextSelectionAffinity { return .automatic }
    public init(range: Range<String.Index>) { self.indices = .selection(range) }
    public init(ranges: RangeSet<String.Index>) { self.indices = .multiSelection(ranges) }
    public init(insertionPoint: String.Index) { self.indices = .selection(insertionPoint..<insertionPoint) }
    public var isInsertion: Bool {
        if case .selection(let r) = indices { return r.isEmpty }
        return false
    }
    public func hash(into hasher: inout Hasher) { hasher.combine(String(describing: indices)) }
}

// Toolbar / Commands / Window extras
public struct ToolbarPlacement: Hashable, Sendable {
    public init(rawValue: Int) { self.rawValue = rawValue }
    var rawValue: Int
    public static let automatic = ToolbarPlacement(rawValue: 0)
    public static let bottomBar = ToolbarPlacement(rawValue: 1)
    public static let statusBar = ToolbarPlacement(rawValue: 2)
    public static let accessoryBar = ToolbarPlacement(rawValue: 3)
    public static let principal = ToolbarPlacement(rawValue: 4)
}
public struct ToolbarRole: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = ToolbarRole(rawValue: 0)
    public static let editor = ToolbarRole(rawValue: 1)
    public static let navigationStack = ToolbarRole(rawValue: 2)
    public static let browser = ToolbarRole(rawValue: 3)
}
public struct ToolbarTitleDisplayMode: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = ToolbarTitleDisplayMode(rawValue: 0)
    public static let inline = ToolbarTitleDisplayMode(rawValue: 1)
    public static let inlineLarge = ToolbarTitleDisplayMode(rawValue: 2)
    public static let large = ToolbarTitleDisplayMode(rawValue: 3)
}
public struct ToolbarDefaultItemKind: Hashable, Sendable {
    var rawValue: Int
    public static let sidebarToggle = ToolbarDefaultItemKind(rawValue: 0)
    public static let title = ToolbarDefaultItemKind(rawValue: 1)
}
public struct ToolbarCustomizationBehavior: Hashable, Sendable {
    var rawValue: Int
    public static let `default` = ToolbarCustomizationBehavior(rawValue: 0)
    public static let reorderable = ToolbarCustomizationBehavior(rawValue: 1)
    public static let disabled = ToolbarCustomizationBehavior(rawValue: 2)
}
public struct ToolbarCustomizationOptions: OptionSet, Sendable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }
    public static let alwaysBordered = ToolbarCustomizationOptions(rawValue: 1 << 0)
    public typealias ArrayLiteralElement = ToolbarCustomizationOptions
    public typealias Element = ToolbarCustomizationOptions
    public typealias RawValue = Int
}
public protocol ToolbarContent {
    associatedtype Body: ToolbarContent
    @ToolbarContentBuilder var body: Self.Body { get }
    associatedtype _Body = Never
}
public struct TupleToolbarContent<T>: ToolbarContent, CustomizableToolbarContent {
    public let value: T
    public init(_ value: T) { self.value = value }
    public typealias Body = Never
    public var body: Never { return fatalError() }
}

@resultBuilder public struct ToolbarContentBuilder {
    public static func buildBlock() -> some ToolbarContent { return _EmptyToolbarContent() }
    public static func buildBlock<Content: ToolbarContent>(_ content: Content) -> some ToolbarContent { return content }
    public static func buildBlock<C0: ToolbarContent, C1: ToolbarContent>(_ c0: C0, _ c1: C1) -> TupleToolbarContent<(C0, C1)> { return TupleToolbarContent((c0, c1)) }
    public static func buildBlock<C0: ToolbarContent, C1: ToolbarContent, C2: ToolbarContent>(_ c0: C0, _ c1: C1, _ c2: C2) -> TupleToolbarContent<(C0, C1, C2)> { return TupleToolbarContent((c0, c1, c2)) }
    public static func buildExpression<Content: ToolbarContent>(_ content: Content) -> Content { return content }
    public static func buildIf<Content: ToolbarContent>(_ content: Content?) -> Content? { return content }
    public static func buildEither<TrueContent: ToolbarContent, FalseContent: ToolbarContent>(first: TrueContent) -> _ConditionalContent<TrueContent, FalseContent> { return _ConditionalContent(storage: .trueContent(first)) }
    public static func buildEither<TrueContent: ToolbarContent, FalseContent: ToolbarContent>(second: FalseContent) -> _ConditionalContent<TrueContent, FalseContent> { return _ConditionalContent(storage: .falseContent(second)) }
    public static func buildOptional<Content: ToolbarContent>(_ content: Content?) -> Content? { return content }
}
extension Never: ToolbarContent {}
extension Never: CustomizableToolbarContent {}
public struct _EmptyToolbarContent: ToolbarContent {
    public typealias Body = _EmptyToolbarContent
    public var body: _EmptyToolbarContent { return self }
    public init() {}
}
public protocol CustomizableToolbarContent: ToolbarContent where Self.Body: CustomizableToolbarContent {}
public struct CustomizableToolbarContentBuilder {
    public static func buildBlock() -> Never { fatalError() }
    public static func buildBlock<Content: CustomizableToolbarContent>(_ content: Content) -> Content { return content }
    public static func buildExpression<Content: CustomizableToolbarContent>(_ content: Content) -> Content { return content }
}
@resultBuilder public struct CommandsBuilder {
    public static func buildBlock() -> EmptyCommands { return EmptyCommands() }
    public static func buildBlock<C: Commands>(_ content: C) -> C { return content }
    public static func buildExpression<Content: Commands>(_ content: Content) -> Content { return content }
    public static func buildIf<C: Commands>(_ content: C?) -> C? { return content }
    public static func buildEither<T: Commands, F: Commands>(first: T) -> _ConditionalContent<T, F> { return _ConditionalContent(storage: .trueContent(first)) }
    public static func buildEither<T: Commands, F: Commands>(second: F) -> _ConditionalContent<T, F> { return _ConditionalContent(storage: .falseContent(second)) }
    public static func buildBlock<C0: Commands, C1: Commands>(_ c0: C0, _ c1: C1) -> AnyCommands { return AnyCommands() }
    public static func buildBlock<C0: Commands, C1: Commands, C2: Commands>(_ c0: C0, _ c1: C1, _ c2: C2) -> AnyCommands { return AnyCommands() }
    public static func buildBlock<C0: Commands, C1: Commands, C2: Commands, C3: Commands>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3) -> AnyCommands { return AnyCommands() }
}
public struct AnyCommands: Commands {
    public typealias Body = Never
    public var body: Never { fatalError() }
    public init() {}
}

public protocol TabContent<TabValue> {
    associatedtype TabValue: Hashable where Self.TabValue == Self.Body.TabValue
    associatedtype _IdentifiedView: View = _TabContentBodyAdaptor<Self>
    var _identifiedView: Self._IdentifiedView { get }
    associatedtype Body: TabContent
    @TabContentBuilder<Self.TabValue> var body: Self.Body { get }
}
extension Never: TabContent {
    public typealias TabValue = Never
}
public struct _TabContentBodyAdaptor<C: TabContent>: View {
    public let content: C
    public init(content: C) { self.content = content }
    public var body: C.Body._IdentifiedView { fatalError() as! C.Body._IdentifiedView }
}
extension TabContent where Self._IdentifiedView == _TabContentBodyAdaptor<Self> {
    public var _identifiedView: _TabContentBodyAdaptor<Self> { return _TabContentBodyAdaptor(content: self) }
}
public struct AnyTabContent<SelectionValue: Hashable>: TabContent, View, _SwiftUIViewNode {
    public typealias TabValue = SelectionValue
    public typealias Body = AnyTabContent<SelectionValue>
    public typealias _IdentifiedView = AnyView
    public var _identifiedView: AnyView { return AnyView(EmptyView()) }
    public var body: AnyTabContent<SelectionValue> { return self }
    var builders: [() -> _VNode] = []
    public init() {}
    public init<T: TabContent>(_ tabContent: T) where SelectionValue == T.TabValue {
        self.builders = [{ _tabContentViewNode(tabContent) }]
    }
    init(builders: [() -> _VNode]) { self.builders = builders }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Group")
        for b in builders { n.add(b()) }
        return n
    }
}
public struct TabSection<Header: View, Content: TabContent, Footer: View, SelectionValue: Hashable>: TabContent where Content.TabValue == SelectionValue {
    public typealias TabValue = Content.TabValue
    public typealias Body = TabSection<Header, Content, Footer, SelectionValue>
    public var header: Header
    public var content: Content
    public var footer: Footer
    public var body: TabSection<Header, Content, Footer, SelectionValue> { return self }
    public init(@TabContentBuilder<SelectionValue> content: () -> Content, @ViewBuilder header: () -> Header) where Footer == EmptyView {
        self.header = header(); self.content = content(); self.footer = EmptyView() as! Footer
    }
    public init(@TabContentBuilder<SelectionValue> content: () -> Content) where Header == EmptyView, Footer == EmptyView {
        self.header = EmptyView() as! Header; self.content = content(); self.footer = EmptyView() as! Footer
    }
    public init(_ titleKey: LocalizedStringKey, @TabContentBuilder<SelectionValue> content: () -> Content) where Header == Text, Footer == EmptyView {
        self.header = Text(titleKey) as! Header; self.content = content(); self.footer = EmptyView() as! Footer
    }
    @_disfavoredOverload public init<S: StringProtocol>(_ title: S, @TabContentBuilder<SelectionValue> content: () -> Content) where Header == Text, Footer == EmptyView {
        self.header = Text(title) as! Header; self.content = content(); self.footer = EmptyView() as! Footer
    }
}
@resultBuilder public struct TabContentBuilder<TabValue: Hashable> {
    public struct Content<C: TabContent>: View {
        public let content: C
        public init(_ content: C) { self.content = content }
        public typealias Body = Never
        public var body: Never { fatalError() }
        public func _makeNode() -> _VNode { return _tabContentViewNode(content) }
    }
    public static func buildBlock<C: TabContent>(_ content: C) -> Content<C> where C.TabValue == TabValue { return Content(content) }
    public static func buildExpression<C: TabContent>(_ content: C) -> C where C.TabValue == TabValue { return content }
    public static func buildIf(_ content: (some TabContent<TabValue>)?) -> (some TabContent<TabValue>)? { return content }
    public static func buildOptional<C: TabContent>(_ content: C?) -> C? where C.TabValue == TabValue { return content }
    public static func buildEither<T: TabContent, F: TabContent>(first: T) -> _ConditionalContent<T, F> where TabValue == T.TabValue, T.TabValue == F.TabValue { return _ConditionalContent(storage: .trueContent(first)) }
    public static func buildEither<T: TabContent, F: TabContent>(second: F) -> _ConditionalContent<T, F> where TabValue == T.TabValue, T.TabValue == F.TabValue { return _ConditionalContent(storage: .falseContent(second)) }
    public static func buildLimitedAvailability<T: TabContent>(_ content: T) -> AnyTabContent<T.TabValue> { return AnyTabContent<T.TabValue>(content) }
    public static func buildBlock<C0: TabContent, C1: TabContent>(_ c0: C0, _ c1: C1) -> AnyTabContent<TabValue> where TabValue == C0.TabValue, C0.TabValue == C1.TabValue {
        return AnyTabContent<TabValue>(builders: [{ _tabContentViewNode(c0) }, { _tabContentViewNode(c1) }])
    }
    public static func buildBlock<C0: TabContent, C1: TabContent, C2: TabContent>(_ c0: C0, _ c1: C1, _ c2: C2) -> AnyTabContent<TabValue> where TabValue == C0.TabValue, C0.TabValue == C1.TabValue, C1.TabValue == C2.TabValue {
        return AnyTabContent<TabValue>(builders: [{ _tabContentViewNode(c0) }, { _tabContentViewNode(c1) }, { _tabContentViewNode(c2) }])
    }
    public static func buildBlock<C0: TabContent, C1: TabContent, C2: TabContent, C3: TabContent>(_ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3) -> AnyTabContent<TabValue> where TabValue == C0.TabValue, C0.TabValue == C1.TabValue, C1.TabValue == C2.TabValue, C2.TabValue == C3.TabValue {
        return AnyTabContent<TabValue>(builders: [{ _tabContentViewNode(c0) }, { _tabContentViewNode(c1) }, { _tabContentViewNode(c2) }, { _tabContentViewNode(c3) }])
    }
}
extension TabContentBuilder.Content: _SwiftUIViewNode {}
protocol _TabRenderNode { func _makeTabNode() -> _VNode }
private func _tabContentViewNode<C: TabContent>(_ content: C) -> _VNode {
    if let t = content as? _TabRenderNode { return t._makeTabNode() }
    if let v = content as? any View { return _renderAny(v) }
    if let bodyAny = content.body as? any View { return _renderAny(bodyAny) }
    return _VNode(kind: "Empty")
}
public struct _TupleTabContent<T: Hashable, U>: TabContent {
    public typealias TabValue = T
    public typealias Body = _TupleTabContent<T, U>
    public let _identifiedView: AnyView
    public init(_ content: U) { self._identifiedView = AnyView(EmptyView()) }
    public var body: _TupleTabContent<T, U> { return self }
}
extension _ConditionalContent: TabContent where TrueContent: TabContent, FalseContent: TabContent, TrueContent.TabValue == FalseContent.TabValue {
    public typealias TabValue = TrueContent.TabValue
    public typealias Body = _ConditionalContent<TrueContent, FalseContent>
    public typealias _IdentifiedView = AnyView
    public var _identifiedView: AnyView { return AnyView(EmptyView()) }
    public var body: _ConditionalContent<TrueContent, FalseContent> { return self }
}

@resultBuilder public struct TableColumnBuilder<RowValue, Sort> {
    public static func buildBlock<Column>(_ column: Column) -> Column where RowValue == Column.TableRowValue, Sort == Column.TableColumnSortComparator, Column: TableColumnContent { return column }
    public static func buildExpression<Content, Label>(_ column: TableColumn<RowValue, Sort, Content, Label>) -> TableColumn<RowValue, Sort, Content, Label> where Content: View, Label: View { return column }
    public static func buildIf<C>(_ content: C?) -> C? { return content }
    public static func buildOptional<C>(_ content: C?) -> C? { return content }
}
@resultBuilder public struct TableRowBuilder<Value: Identifiable> {
    public static func buildExpression<Content: TableRowContent>(_ content: Content) -> Content where Value == Content.TableRowValue { return content }
    public static func buildBlock<C: TableRowContent>(_ content: C) -> C where Value == C.TableRowValue { return content }
}
@resultBuilder public struct WidgetBundleBuilder {
    public static func buildBlock() -> Never { fatalError() }
    public static func buildExpression<Content>(_ content: Content) -> Content { return content }
    public static func buildBlock<Content>(_ content: Content) -> Content { return content }
}
public struct ControlWidgetConfigurationBuilder {
    public static func buildBlock() -> Never { fatalError() }
    public static func buildExpression<Content>(_ content: Content) -> Content { return content }
    public static func buildBlock<Content>(_ content: Content) -> Content { return content }
}
public struct ControlWidgetTemplateBuilder {
    public static func buildBlock() -> Never { fatalError() }
    public static func buildExpression<Content>(_ content: Content) -> Content { return content }
    public static func buildBlock<Content>(_ content: Content) -> Content { return content }
}
public struct ImmersiveSpaceContentBuilder {
    public static func buildBlock() -> Never { fatalError() }
    public static func buildBlock<Content>(_ content: Content) -> Content { return content }
}

// Display / Hover / Pointer / Menu / Table / Gesture extras
public enum HoverPhase: Hashable, Sendable {
    case active(CGPoint)
    case ended
}
public protocol HoverEffectContent {
    associatedtype Body: HoverEffectContent
    @ViewBuilder var body: Self.Body { get }
}
extension HoverEffectContent {
    public func phaseAnimator<T: Equatable>(_ phases: some Sequence<T>, trigger: T, @ViewBuilder content: @escaping (T) -> some HoverEffectContent) -> some HoverEffectContent { return EmptyHoverEffectContent() }
}
public struct EmptyHoverEffectContent: HoverEffectContent {
    public var body: EmptyHoverEffectContent { return self }
    public init() {}
}
public struct HoverEffectGroup: Hashable, Sendable {
    public struct Behavior: Hashable, Sendable {
        var rawValue: Int
        public static let activatesGroup = Behavior(rawValue: 0)
        public static let overridesGroup = Behavior(rawValue: 1)
    }
    public init() {}
    public init(id: String? = nil, in namespace: Namespace.ID) {}
}
public protocol CustomHoverEffect {
    associatedtype Body: HoverEffectContent
    @ViewBuilder var body: Self.Body { get }
}
public struct HoverEffect: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = HoverEffect(rawValue: 0)
    public static let highlight = HoverEffect(rawValue: 1)
    public static let lift = HoverEffect(rawValue: 2)
}
public struct AutomaticHoverEffect: CustomHoverEffect {
    public var body: EmptyHoverEffectContent { return EmptyHoverEffectContent() }
    public init() {}
}
public struct HighlightHoverEffect: CustomHoverEffect {
    public var body: EmptyHoverEffectContent { return EmptyHoverEffectContent() }
    public init() {}
}
public struct LiftHoverEffect: CustomHoverEffect {
    public var body: EmptyHoverEffectContent { return EmptyHoverEffectContent() }
    public init() {}
}
public struct EmptyHoverEffect: CustomHoverEffect {
    public var body: EmptyHoverEffectContent { return EmptyHoverEffectContent() }
    public init() {}
}
public struct PointerStyle {
    public enum Shape: Hashable, Sendable { case `default`, rectangle, roundedRect, circle, ellipse }
    public init() {}
    public static let `default` = PointerStyle()
    public static func pointer(_ shape: Shape) -> PointerStyle { return PointerStyle() }
}
public struct ListItemTint: Hashable, Sendable {
    public var rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }
    public static let monochrome = ListItemTint(rawValue: 0)
    public static let preferred = ListItemTint(rawValue: 1)
    public static func fixed(_ color: Color) -> ListItemTint { return ListItemTint(rawValue: 2) }
}
public struct ListSectionSpacing: Hashable, Sendable {
    public var rawValue: CGFloat
    public init(rawValue: CGFloat) { self.rawValue = rawValue }
    public static let `default` = ListSectionSpacing(rawValue: 12)
    public static let compact = ListSectionSpacing(rawValue: 4)
    public init(_ spacing: CGFloat) { rawValue = spacing }
}
public struct AlternatingRowBackgroundBehavior: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = AlternatingRowBackgroundBehavior(rawValue: 0)
    public static let enabled = AlternatingRowBackgroundBehavior(rawValue: 1)
    public static let disabled = AlternatingRowBackgroundBehavior(rawValue: 2)
    public static let enabledAlways = AlternatingRowBackgroundBehavior(rawValue: 3)
}
public struct ContentMarginPlacement: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = ContentMarginPlacement(rawValue: 0)
    public static let scrollContent = ContentMarginPlacement(rawValue: 1)
    public static let scrollIndicators = ContentMarginPlacement(rawValue: 2)
}
public struct ContainerBackgroundPlacement: Hashable, Sendable {
    public init(rawValue: Int) { self.rawValue = rawValue }
    var rawValue: Int
    public static let automatic = ContainerBackgroundPlacement(rawValue: 0)
    public static let navigation = ContainerBackgroundPlacement(rawValue: 1)
    public static let tabView = ContainerBackgroundPlacement(rawValue: 2)
    public static let widget = ContainerBackgroundPlacement(rawValue: 3)
}
public struct ContainerValues {
    var values: [ObjectIdentifier: Any] = [:]
    public init() {}
    public subscript<Key: ContainerValueKey>(key: Key.Type) -> Key.Value {
        get { return (values[ObjectIdentifier(key)] as? Key.Value) ?? Key.defaultValue }
        set { values[ObjectIdentifier(key)] = newValue }
    }
    public func tag<V: Hashable>(for type: V.Type) -> V? { return nil }
    public func hasTag<V: Hashable>(_ tag: V) -> Bool { return false }
}
public protocol ContainerValueKey {
    associatedtype Value
    static var defaultValue: Self.Value { get }
}
public struct SafeAreaRegions: OptionSet, Sendable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public static let container = SafeAreaRegions(rawValue: 1 << 0)
    public static let keyboard = SafeAreaRegions(rawValue: 1 << 1)
    public static let all: SafeAreaRegions = [.container, .keyboard]
    public typealias ArrayLiteralElement = SafeAreaRegions
    public typealias Element = SafeAreaRegions
    public typealias RawValue = UInt
}
public struct DialogSeverity: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = DialogSeverity(rawValue: 0)
    public static let standard = DialogSeverity(rawValue: 1)
    public static let critical = DialogSeverity(rawValue: 2)
}
public struct DismissBehavior: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = DismissBehavior(rawValue: 0)
    public static let destructive = DismissBehavior(rawValue: 1)
    public static let cancel = DismissBehavior(rawValue: 2)
}
public struct MenuActionDismissBehavior: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = MenuActionDismissBehavior(rawValue: 0)
    public static let enabled = MenuActionDismissBehavior(rawValue: 1)
    public static let disabled = MenuActionDismissBehavior(rawValue: 2)
}
public struct PresentationAdaptation: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = PresentationAdaptation(rawValue: 0)
    public static let none = PresentationAdaptation(rawValue: 1)
    public static let popover = PresentationAdaptation(rawValue: 2)
    public static let sheet = PresentationAdaptation(rawValue: 3)
    public static let fullScreenCover = PresentationAdaptation(rawValue: 4)
}
public struct PresentationBackgroundInteraction: Equatable, Sendable {
    var rawValue: Int
    public static let automatic = PresentationBackgroundInteraction(rawValue: 0)
    public static let disabled = PresentationBackgroundInteraction(rawValue: 1)
    public static let enabled = PresentationBackgroundInteraction(rawValue: 2)
    public static func enabled(upThrough detent: PresentationDetent) -> PresentationBackgroundInteraction { return .enabled }
}
public struct PresentationContentInteraction: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = PresentationContentInteraction(rawValue: 0)
    public static let resizes = PresentationContentInteraction(rawValue: 1)
    public static let scrolls = PresentationContentInteraction(rawValue: 2)
}
public enum FrameResizePosition: Int8, Hashable, Sendable {
    case top = 1, leading = 4, bottom = 6, trailing = 5
    case topLeading = 2, topTrailing = 3, bottomLeading = 7, bottomTrailing = 8
}
public enum FrameResizeDirection: Int8, Hashable, Sendable {
    case inward = 0, outward = 1
}
public enum TouchBarItemPresence: Hashable, Sendable {
    case `default`(String)
    case optional(String)
    case required(String)
}
public struct DropInfo {
    public var location: CGPoint = .zero
    public init() {}
    public func hasItemsConforming(to contentTypes: [Any]) -> Bool { return false }
    public func itemProviders(for contentTypes: [Any]) -> [NSItemProvider] { return [] }
}
public enum DropOperation: Hashable, Sendable {
    case cancel, forbidden, copy, move
}
public struct DropProposal: Sendable {
    public var operation: DropOperation
    public init(operation: DropOperation = .copy) { self.operation = operation }
}
public struct TableColumnAlignment: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = TableColumnAlignment(rawValue: 0)
    public static let leading = TableColumnAlignment(rawValue: 1)
    public static let center = TableColumnAlignment(rawValue: 2)
    public static let trailing = TableColumnAlignment(rawValue: 3)
}
public struct TableColumnCustomizationBehavior: OptionSet, Sendable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }
    public static let all: TableColumnCustomizationBehavior = [.visibility, .reorderability, .resizability]
    public static let visibility = TableColumnCustomizationBehavior(rawValue: 1)
    public static let reorderability = TableColumnCustomizationBehavior(rawValue: 2)
    public static let resizability = TableColumnCustomizationBehavior(rawValue: 4)
    public typealias ArrayLiteralElement = TableColumnCustomizationBehavior.Element
    public typealias Element = TableColumnCustomizationBehavior
    public typealias RawValue = Int
}
public struct TableColumnCustomization<RowValue: Identifiable>: Equatable where RowValue.ID: Hashable {
    public init() {}
    public init(_ customization: [String]) {}
    public subscript(id: String) -> TableColumnCustomization<RowValue>.ColumnCustomization {
        get { return ColumnCustomization() }
        set {}
    }
    public struct ColumnCustomization: Hashable, Sendable {
        public var isVisible: Bool = true
        public var ordering: Int = 0
        public var width: CGFloat? = nil
        public init() {}
    }
}
public struct TabViewCustomization: Hashable, Sendable {
    public init() {}
    public init(_ customization: [String]) {}
    public subscript(id: String) -> TabCustomization {
        get { return TabCustomization() }
        set {}
    }
    public struct TabCustomization: Hashable, Sendable {
        public var isVisible: Bool = true
        public init() {}
    }
}
public struct TabCustomizationBehavior: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = TabCustomizationBehavior(rawValue: 0)
    public static let reorderable = TabCustomizationBehavior(rawValue: 1)
    public static let disabled = TabCustomizationBehavior(rawValue: 2)
    public static let `default` = TabCustomizationBehavior(rawValue: 3)
    public static let overflowable = TabCustomizationBehavior(rawValue: 4)
    public static let sidebarOnly = TabCustomizationBehavior(rawValue: 5)
}
public struct TabRole: Hashable, Sendable {
    var rawValue: Int
    public init(rawValue: Int = 0) { self.rawValue = rawValue }
    public static let `default` = TabRole(rawValue: 0)
    public static let search = TabRole(rawValue: 1)
    public static let sidebarOnly = TabRole(rawValue: 2)
}
public struct TabPlacement: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = TabPlacement(rawValue: 0)
    public static let sidebarOnly = TabPlacement(rawValue: 1)
    public static let pinned = TabPlacement(rawValue: 2)
}
public struct SectionConfiguration: Identifiable {
    public struct ID: Hashable {
        var raw: Int
        public init(raw: Int = 0) { self.raw = raw }
    }
    public var id: SectionConfiguration.ID = ID()
    public var header: SubviewsCollection = SubviewsCollection()
    public var footer: SubviewsCollection = SubviewsCollection()
    public var content: SubviewsCollection = SubviewsCollection()
    public var containerValues: ContainerValues = ContainerValues()
    public init() {}
}
public struct Subview: View, Identifiable {
    public struct ID: Hashable {
        var raw: Int
        public init(raw: Int = 0) { self.raw = raw }
    }
    public var id: ID
    public var containerValues: ContainerValues
    public let node: _VNode
    public typealias Body = Never
    public var body: Never { fatalError() }
    init(_ node: _VNode, id: Int = 0) { self.node = node; self.id = ID(raw: id); self.containerValues = ContainerValues() }
    func _makeNode() -> _VNode { return node }
}
extension Subview: _SwiftUIViewNode {}

public struct SubviewsCollection: RandomAccessCollection {
    public typealias Element = Subview
    public typealias Index = Int
    public typealias Indices = Range<Int>
    public typealias Iterator = IndexingIterator<SubviewsCollection>
    public typealias SubSequence = SubviewsCollectionSlice
    public var elements: [Subview] = []
    public init() {}
    public init(_ elements: [Subview]) { self.elements = elements }
    public var startIndex: Int { return 0 }
    public var endIndex: Int { return elements.count }
    public func index(after i: Int) -> Int { return i + 1 }
    public func index(before i: Int) -> Int { return i - 1 }
    public subscript(index: Int) -> Subview { return elements[index] }
    public subscript(bounds: Range<Int>) -> SubviewsCollectionSlice { return SubviewsCollectionSlice(Array(elements[bounds])) }
}
public struct SubviewsCollectionSlice: RandomAccessCollection {
    public init(_ elements: [Subview]) { self.elements = elements }
    public typealias Element = Subview
    public typealias Index = Int
    public typealias Indices = Range<Int>
    public typealias Iterator = IndexingIterator<SubviewsCollectionSlice>
    public typealias SubSequence = SubviewsCollectionSlice
    public var elements: [Subview] = []
    public init() {}
    public var startIndex: Int { return 0 }
    public var endIndex: Int { return elements.count }
    public func index(after i: SubviewsCollectionSlice.Index) -> SubviewsCollectionSlice.Index { return i + 1 }
    public func index(before i: SubviewsCollectionSlice.Index) -> SubviewsCollectionSlice.Index { return i - 1 }
    public subscript(index: Int) -> Subview { return elements[index] }
    public subscript(bounds: Range<Int>) -> SubviewsCollectionSlice { return SubviewsCollectionSlice(Array(elements[bounds])) }
}
public struct SectionCollection: RandomAccessCollection {
    public typealias Element = SectionConfiguration
    public typealias Index = Int
    public typealias Indices = Range<Int>
    public typealias Iterator = IndexingIterator<SectionCollection>
    public typealias SubSequence = Slice<SectionCollection>
    public var elements: [SectionConfiguration] = []
    public init() {}
    public init(_ elements: [SectionConfiguration]) { self.elements = elements }
    public var startIndex: Int { return 0 }
    public var endIndex: Int { return elements.count }
    public func index(after i: SectionCollection.Index) -> SectionCollection.Index { return i + 1 }
    public func index(before i: SectionCollection.Index) -> SectionCollection.Index { return i - 1 }
    public subscript(index: Int) -> SectionConfiguration { return elements[index] }
    public subscript(bounds: Range<Int>) -> Slice<SectionCollection> { return Slice(base: self, bounds: bounds) }
}
public struct ForEachSubviewCollection<Content: View>: RandomAccessCollection {
    public typealias Element = Subview
    public typealias Index = Int
    public typealias Indices = Range<Int>
    public typealias Iterator = IndexingIterator<ForEachSubviewCollection<Content>>
    public typealias SubSequence = Slice<ForEachSubviewCollection<Content>>
    public var elements: [Subview] = []
    public init() {}
    public init(_ elements: [Subview]) { self.elements = elements }
    public var startIndex: Int { return 0 }
    public var endIndex: Int { return elements.count }
    public func index(after i: Index) -> Index { return i + 1 }
    public func index(before i: Index) -> Index { return i - 1 }
    public subscript(index: Int) -> Subview { return elements[index] }
    public subscript(bounds: Range<Int>) -> Slice<ForEachSubviewCollection<Content>> { return Slice(base: self, bounds: bounds) }
}
public struct ForEachSectionCollection<Content: View>: RandomAccessCollection {
    public typealias Element = SectionConfiguration
    public typealias Index = Int
    public typealias Indices = Range<Int>
    public typealias Iterator = IndexingIterator<ForEachSectionCollection<Content>>
    public typealias SubSequence = Slice<ForEachSectionCollection<Content>>
    public var elements: [SectionConfiguration] = []
    public init() {}
    public init(_ elements: [SectionConfiguration]) { self.elements = elements }
    public var startIndex: Int { return 0 }
    public var endIndex: Int { return elements.count }
    public func index(after i: Index) -> Index { return i + 1 }
    public func index(before i: Index) -> Index { return i - 1 }
    public subscript(index: Int) -> SectionConfiguration { return elements[index] }
    public subscript(bounds: Range<Int>) -> Slice<ForEachSectionCollection<Content>> { return Slice(base: self, bounds: bounds) }
}
extension IndexedIdentifierCollection: RandomAccessCollection {}
public struct IndexedIdentifierCollection<Base: Collection, ID: Hashable>: Collection where Base.Index == Int {
    public struct Element {
        public var element: Base.Element
        public var id: ID
        public init(element: Base.Element, id: ID) { self.element = element; self.id = id }
    }
    public typealias Index = Base.Index
    public typealias Indices = DefaultIndices<IndexedIdentifierCollection<Base, ID>>
    public typealias Iterator = IndexingIterator<IndexedIdentifierCollection<Base, ID>>
    public typealias SubSequence = Slice<IndexedIdentifierCollection<Base, ID>>
    public var elements: [Base.Element]
    public var ids: [ID]
    public init(elements: [Base.Element] = [], ids: [ID] = []) { self.elements = elements; self.ids = ids }
    public var startIndex: Index { return 0 }
    public var endIndex: Index { return elements.count }
    public subscript(position: Index) -> Element { return Element(element: elements[position], id: ids[position]) }
    public func index(after i: Index) -> Index { return i + 1 }
    public func index(before i: Index) -> Index { return i - 1 }
    public func distance(from start: Index, to end: Index) -> Int { return end - start }
    public func index(_ i: Index, offsetBy distance: Int) -> Index { return i + distance }
    public func reversed() -> [Element] { return elements.indices.reversed().map { Element(element: elements[$0], id: ids[$0]) } }
}
public protocol DynamicViewContent: View {
    associatedtype Data: Collection
    var data: Self.Data { get }
}
public protocol DynamicTableRowContent: TableRowContent {
    associatedtype Data: Collection
    var data: Self.Data { get }
}
public struct EditableCollectionContent<Content: View, Data>: View, _SwiftUIViewNode {
    public var content: Content
    public var data: Data
    public init(content: Content, data: Data) { self.content = content; self.data = data }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { return _renderAny(content) }
}
public struct PinnedScrollableViews: OptionSet, Sendable {
    public let rawValue: UInt32
    public init() { self.rawValue = 0 }
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public static let sectionHeaders = PinnedScrollableViews(rawValue: 1 << 0)
    public static let sectionFooters = PinnedScrollableViews(rawValue: 1 << 1)
    public typealias ArrayLiteralElement = PinnedScrollableViews
    public typealias Element = PinnedScrollableViews
    public typealias RawValue = UInt32
}
public struct FocusedBinding<Value> {
    public var wrappedValue: Value?
    public init(_ value: Value?) { self.wrappedValue = value }
    public var projectedValue: Binding<Value?> { return Binding.constant(wrappedValue) }
}

// Document / file dialog / task / misc
public struct FileDialogBrowserOptions: OptionSet, Sendable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }
    public static let displayFileExtensions = FileDialogBrowserOptions(rawValue: 1 << 0)
    public static let treatPackagesAsDirectories = FileDialogBrowserOptions(rawValue: 1 << 1)
    public static let showHiddenFiles = FileDialogBrowserOptions(rawValue: 1 << 2)
    public typealias ArrayLiteralElement = FileDialogBrowserOptions
    public typealias Element = FileDialogBrowserOptions
    public typealias RawValue = Int
}
public struct DatePickerComponents: OptionSet, Sendable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public static let hourAndMinute = DatePickerComponents(rawValue: 1 << 0)
    public static let date = DatePickerComponents(rawValue: 1 << 1)
    public typealias ArrayLiteralElement = DatePickerComponents
    public typealias Element = DatePickerComponents
    public typealias RawValue = UInt
}
public struct DefaultFocusEvaluationPriority: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = DefaultFocusEvaluationPriority(rawValue: 0)
    public static let userInitiated = DefaultFocusEvaluationPriority(rawValue: 1)
}
public struct SceneStorage<Value>: DynamicProperty {
    final class Box { var value: Value; init(_ v: Value) { value = v } }
    var box: Box
    public init(wrappedValue: Value, _ key: String) { self.box = Box(wrappedValue) }
    public var wrappedValue: Value { get { return box.value } nonmutating set { box.value = newValue } }
    public var projectedValue: Binding<Value> { return Binding(get: { self.box.value }, set: { self.box.value = $0 }) }
}
public struct SearchUnavailableContent {
    public struct Label: View { public init() {}; public typealias Body = EmptyView; public var body: EmptyView { return EmptyView() } }
    public struct Description: View { public init() {}; public typealias Body = EmptyView; public var body: EmptyView { return EmptyView() } }
    public struct Actions: View { public init() {}; public typealias Body = EmptyView; public var body: EmptyView { return EmptyView() } }
}
public struct SearchPresentationToolbarBehavior: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = SearchPresentationToolbarBehavior(rawValue: 0)
    public static let avoidHidingContent = SearchPresentationToolbarBehavior(rawValue: 1)
}
public struct SearchScopeActivation: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = SearchScopeActivation(rawValue: 0)
    public static let onTextEntry = SearchScopeActivation(rawValue: 1)
    public static let onSearchPresentation = SearchScopeActivation(rawValue: 2)
}
public struct SearchScope: Hashable, Sendable { public var value: String; public init(_ value: String) { self.value = value } }
public protocol TextVariantPreference {}
public struct SizeDependentTextVariant: TextVariantPreference, Hashable, Sendable {
    var rawValue: Int
    public init() { self.rawValue = 0 }
    public init(rawValue: Int = 0) { self.rawValue = rawValue }
    public static let automatic = SizeDependentTextVariant(rawValue: 0)
    public static let large = SizeDependentTextVariant(rawValue: 1)
    public static let small = SizeDependentTextVariant(rawValue: 2)
}
public struct FixedTextVariant: TextVariantPreference, Hashable, Sendable { var rawValue: Int
    public init() { self.rawValue = 0 }
    public init(rawValue: Int = 0) { self.rawValue = rawValue }
    public static let `default` = FixedTextVariant(rawValue: 0); public static let large = FixedTextVariant(rawValue: 1); public static let small = FixedTextVariant(rawValue: 2) }
extension TextVariantPreference where Self == FixedTextVariant {
    public static var fixed: FixedTextVariant { return FixedTextVariant() }
}
extension TextVariantPreference where Self == SizeDependentTextVariant {
    public static var sizeDependent: SizeDependentTextVariant { return SizeDependentTextVariant() }
}
public enum SystemFormatStyle {}
public protocol TextAttribute: Hashable {}
public struct TextProxy: Sendable { public var text: Text; public init(_ text: Text = Text("")) { self.text = text } }
public protocol TextRenderer: Animatable {
    func draw(layout: Text.Layout, in ctx: inout GraphicsContext)
    func sizeThatFits(proposal: ProposedViewSize, text: TextProxy) -> CGSize
    var displayPadding: EdgeInsets { get }
}
public extension TextRenderer {
    func sizeThatFits(proposal: ProposedViewSize, text: TextProxy) -> CGSize {
        return CGSize(width: proposal.width ?? 100, height: proposal.height ?? 17)
    }
    var displayPadding: EdgeInsets { return EdgeInsets() }
}
extension TextRenderer where Self.AnimatableData == EmptyAnimatableData {
    public static var animatableData: EmptyAnimatableData {
        get { return EmptyAnimatableData() }
        set {}
    }
}
public struct TextInputDictationActivation: Hashable, Sendable {
    var rawValue: Int
    public static let onSelect = TextInputDictationActivation(rawValue: 0)
    public static let onLook = TextInputDictationActivation(rawValue: 1)
}
public struct TextInputDictationBehavior: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = TextInputDictationBehavior(rawValue: 0)
    public static let inline = TextInputDictationBehavior(rawValue: 1)
    public static let prevent = TextInputDictationBehavior(rawValue: 2)
}
public protocol VisualEffect: Sendable, Animatable {
    func effectValue(size: CGSize) -> VisualEffectValue
}
public struct VisualEffectValue { public var value: Any; public init(_ value: Any = 0) { self.value = value } }
public struct EmptyVisualEffect: VisualEffect {
    public init() {}
    public func effectValue(size: CGSize) -> VisualEffectValue { return VisualEffectValue() }
}
public protocol EnvironmentalModifier: ViewModifier where Body == ModifiedContent<Content, Modifier> {
    associatedtype Modifier: ViewModifier
    associatedtype ResolvedModifier: ViewModifier = Self.Modifier
    func resolve(in environment: EnvironmentValues) -> Self.ResolvedModifier
}
extension EnvironmentalModifier {
    public func resolve(in environment: EnvironmentValues) -> Self.Modifier { fatalError() }
}
public protocol GeometryEffect: Animatable, ViewModifier {
    func effectValue(size: CGSize) -> ProjectionTransform
}
extension GeometryEffect {
    public func effectValue(size: CGSize) -> ProjectionTransform { return ProjectionTransform() }
    public var animatableData: EmptyAnimatableData { get { return EmptyAnimatableData() } set {} }
}
@propertyWrapper
public struct GestureState<Value>: DynamicProperty {
    final class Box { var value: Value; init(_ v: Value) { value = v } }
    let box: Box
    public init(wrappedValue: Value) { self.box = Box(wrappedValue) }
    public init(resetTransaction: Transaction = Transaction()) { fatalError("GestureState must be initialized with wrappedValue") }
    public var wrappedValue: Value {
        get { return box.value }
        nonmutating set { box.value = newValue }
    }
    public var projectedValue: GestureState<Value> { return self }
    public mutating func update(_ newValue: Value) { box.value = newValue }
}
public struct HandGestureShortcut: Hashable, Sendable {
    var rawValue: Int
    public static let primaryAction = HandGestureShortcut(rawValue: 0)
}
public struct PhaseAnimatorState { public init() {} }
public struct PencilDoubleTapGestureValue: Equatable, Hashable {
    public var hoverLocation: CGPoint = .zero
}
public struct PencilHoverPose: Equatable, Hashable {
    public var location: CGPoint = .zero
    public var zDistance: CGFloat = 0
    public var altitude: Angle = Angle()
    public var azimuth: Angle = Angle()
    public var roll: Angle = Angle()
}
public indirect enum PencilSqueezeGesturePhase: Hashable, Sendable {
    case active(PencilSqueezeGestureValue)
    case ended(PencilSqueezeGestureValue)
    case failed
}
public struct PencilSqueezeGestureValue: Hashable {
    public var phase: PencilSqueezeGesturePhase = .failed
    public var hoverPose: PencilHoverPose? = nil
    public init() {}
}
public enum MoveCommandDirection: Hashable, Sendable {
    case up, down, left, right
}
public struct MoveKeyframe<Value: Animatable>: KeyframeTrackContent {
    public typealias Body = MoveKeyframe<Value>
    public var body: MoveKeyframe<Value> { return self }
    public var toValue: Value
    public var initialValue: Value
    public init(to: Value, initialValue: Value) { self.toValue = to; self.initialValue = initialValue }
    public func _resolve(into resolved: inout _ResolvedKeyframeTrackContent<Value>) {
        resolved.add(toValue, duration: 0)
    }
}
public struct ScaleKeyframe: KeyframeTrackContent {
    public typealias Value = UnitPoint
    public typealias Body = ScaleKeyframe
    public var body: ScaleKeyframe { return self }
    public init(_ scale: CGFloat) {}
    public func _resolve(into resolved: inout _ResolvedKeyframeTrackContent<UnitPoint>) {}
}
public struct RotationKeyframe: KeyframeTrackContent {
    public typealias Value = Angle
    public typealias Body = RotationKeyframe
    public var body: RotationKeyframe { return self }
    public init(_ angle: Angle) {}
    public func _resolve(into resolved: inout _ResolvedKeyframeTrackContent<Angle>) {}
}
public struct OpacityKeyframe: KeyframeTrackContent {
    public typealias Value = Double
    public typealias Body = OpacityKeyframe
    public var body: OpacityKeyframe { return self }
    public init(_ opacity: Double) {}
    public func _resolve(into resolved: inout _ResolvedKeyframeTrackContent<Double>) {}
}
public struct SpatialEventCollection: Collection {
    public typealias Element = Event
    public typealias Indices = DefaultIndices<SpatialEventCollection>
    public typealias SubSequence = Slice<SpatialEventCollection>
    public struct Index: Comparable, Hashable {
        var raw: Int
        public init(raw: Int = 0) { self.raw = raw }
        public static func < (lhs: Index, rhs: Index) -> Bool { return lhs.raw < rhs.raw }
    }
    public struct Iterator: IteratorProtocol {
        public typealias Element = SpatialEventCollection.Event
        var elements: [Event]
        var idx = 0
        init(_ elements: [Event]) { self.elements = elements }
        public mutating func next() -> SpatialEventCollection.Event? {
            if idx >= elements.count { return nil }
            let e = elements[idx]; idx += 1; return e
        }
    }
    public struct Event {
        public var id: ID = ID()
        public var timestamp: TimeInterval = 0
        public var location: CGPoint = .zero
        public var kind: Kind = .touch
        public var phase: Phase = .active
        public var modifierKeys: EventModifiers = []
        public struct ID: Hashable { public var raw: Int = 0; public init(raw: Int = 0) { self.raw = raw } }
        public struct InputDevicePose: Hashable { public var altitude: Angle = .zero; public var azimuth: Angle = .zero; public init(altitude: Angle = .zero, azimuth: Angle = .zero) { self.altitude = altitude; self.azimuth = azimuth } }
        public var inputDevicePose: InputDevicePose? = nil
        public enum Kind: Hashable, Sendable { case touch, pointer, stylus }
        public enum Phase: Hashable, Sendable { case active, ended, cancelled }
    }
    public var elements: [Event] = []
    public init() {}
    public var startIndex: Index { return Index(raw: 0) }
    public var endIndex: Index { return Index(raw: elements.count) }
    public subscript(position: Index) -> Event { return elements[position.raw] }
    public subscript(bounds: Range<Index>) -> Slice<SpatialEventCollection> {
        return Slice(base: self, bounds: bounds)
    }
    public func index(after i: Index) -> Index { return Index(raw: i.raw + 1) }
    public func index(before i: Index) -> Index { return Index(raw: i.raw - 1) }
    public func distance(from start: Index, to end: Index) -> Int { return end.raw - start.raw }
    public func index(_ i: Index, offsetBy distance: Int) -> Index { return Index(raw: i.raw + distance) }
    public func reversed() -> [Element] { return Array(elements.reversed()) }
    public func makeIterator() -> Iterator { return Iterator(elements) }
}
public struct SquareAzimuth: Hashable, Sendable {
    public var rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }
    public static let front = SquareAzimuth(rawValue: 0)
    public static let back = SquareAzimuth(rawValue: 1)
    public static let left = SquareAzimuth(rawValue: 2)
    public static let right = SquareAzimuth(rawValue: 3)
    public static let top = SquareAzimuth(rawValue: 4)
    public static let bottom = SquareAzimuth(rawValue: 5)
}
public struct WorldAlignmentBehavior: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = WorldAlignmentBehavior(rawValue: 0)
    public static let gravityAligned = WorldAlignmentBehavior(rawValue: 1)
}
public struct Viewpoint3D: Equatable {
    public var x: Float = 0
    public var y: Float = 0
    public var z: Float = 0
    public init(x: Float = 0, y: Float = 0, z: Float = 0) { self.x = x; self.y = y; self.z = z }
}
public struct VolumeViewpointUpdateStrategy: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = VolumeViewpointUpdateStrategy(rawValue: 0)
    public static let all = VolumeViewpointUpdateStrategy(rawValue: 1)
}
public struct UIGestureRecognizerRepresentableContext {
    public init() {}
}
public struct UIGestureRecognizerRepresentableCoordinateSpaceConverter {
    public var localLocation: CGPoint = .zero
    public var localTranslation: CGSize = .zero
    public var localVelocity: CGPoint = .zero
    public var location: CGPoint { return localLocation }
    public var translation: CGSize { return localTranslation }
    public var velocity: CGPoint { return localVelocity }
    public func convert(_ location: CGPoint, from space: any CoordinateSpaceProtocol) -> CGPoint { return location }
    public init() {}
}
public protocol UIGestureRecognizerRepresentable {
    associatedtype RepresentedGestureRecognizerType
    func makeUIGestureRecognizer(context: UIGestureRecognizerRepresentableContext) -> RepresentedGestureRecognizerType
}
public struct OrnamentAttachmentAnchor: Hashable, Sendable {
    var rawValue: Int
    public static let surface = OrnamentAttachmentAnchor(rawValue: 0)
    public static let scene = OrnamentAttachmentAnchor(rawValue: 1)
}
// P27.3d: remaining Apple SwiftUI top-level types.

public struct ActionSheet {
    public var title: String
    public init(title: String = "") { self.title = title }
}
extension ActionSheet: Hashable { public static func == (a: ActionSheet, b: ActionSheet) -> Bool { return a.title == b.title } }
public struct Alert: View, _SwiftUIViewNode {
    public struct Button: Equatable {
        public var title: Text
        public var role: ButtonRole?
        public var action: () -> Void
        public init(_ titleKey: Text, role: ButtonRole? = nil, action: @escaping () -> Void = {}) {
            self.title = titleKey; self.role = role; self.action = action
        }
        public static func `default`(_ titleKey: Text, action: @escaping () -> Void = {}) -> Button { return Button(titleKey, action: action) }
        public static func cancel(_ titleKey: Text, action: @escaping () -> Void = {}) -> Button { return Button(titleKey, role: .cancel, action: action) }
        public static func destructive(_ titleKey: Text, action: @escaping () -> Void = {}) -> Button { return Button(titleKey, role: .destructive, action: action) }
        public static func == (a: Button, b: Button) -> Bool { return a.title == b.title }
    }
    public var title: Text
    public var message: Text?
    public var primaryButton: Button
    public var secondaryButton: Button?
    public init(title: Text, message: Text? = nil, primaryButton: Button, secondaryButton: Button?) {
        self.title = title; self.message = message; self.primaryButton = primaryButton; self.secondaryButton = secondaryButton
    }
    public init(_ titleKey: LocalizedStringKey, isPresented: Binding<Bool>, actions: () -> AnyView = { AnyView(EmptyView()) }, message: () -> Text = { Text("") }) {
        self.title = Text(titleKey.key)
        self.primaryButton = Button(Text("OK"))
        self.secondaryButton = nil
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { return _VNode(kind: "Alert", props: ["title": String(describing: title)]) }
}
public struct AdaptableTabBarPlacement: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = AdaptableTabBarPlacement(rawValue: 0)
    public static let sidebar = AdaptableTabBarPlacement(rawValue: 1)
    public static let tabBar = AdaptableTabBarPlacement(rawValue: 2)
}
public protocol AnimatableModifier: Animatable, ViewModifier {}
open class AnyLocationBase { public init() {} }
open class AnyLocation<Value>: AnyLocationBase, @unchecked Sendable {
    open var value: Value { fatalError() }
    public override init() { super.init() }
}
public enum ColorRenderingMode: Hashable, Sendable {
    case nonLinear, linear, extendedLinear
}
public struct ContextMenu<MenuItems: View>: View, _SwiftUIViewNode {
    public var menuItems: MenuItems
    public init(@ViewBuilder menuItems: () -> MenuItems) { self.menuItems = menuItems() }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { let n = _VNode(kind: "ContextMenu"); n.add(_renderAny(menuItems)); return n }
}
public protocol CustomAnimation: Hashable {
    func animate<V: VectorArithmetic>(value: V, time: Double, context: inout AnimationContext<V>) -> V?
    func velocity<V: VectorArithmetic>(value: V, time: Double, context: AnimationContext<V>) -> V?
    func shouldMerge<V: VectorArithmetic>(previous: Animation, value: V, time: Double, context: inout AnimationContext<V>) -> Bool
}
extension CustomAnimation {
    public func velocity<V: VectorArithmetic>(value: V, time: Double, context: AnimationContext<V>) -> V? { return nil }
    public func shouldMerge<V: VectorArithmetic>(previous: Animation, value: V, time: Double, context: inout AnimationContext<V>) -> Bool { return false }
}
public struct DefaultMenuButtonStyle: MenuStyle {
    public init() {}
    public func makeBody(configuration: MenuStyleConfiguration) -> some View { return configuration.label }
}
public struct DigitalCrownEvent {
    public var rotationDelta: Double = 0
    public var timestamp: Double = 0
    public var offset: Double = 0
    public var velocity: Double = 0
}
public struct DigitalCrownRotationalSensitivity: Equatable, Hashable {
    public var value: Double
    public init(_ v: Double) { value = v }
    public static let low = DigitalCrownRotationalSensitivity(0.5)
    public static let medium = DigitalCrownRotationalSensitivity(1)
    public static let high = DigitalCrownRotationalSensitivity(2)
}
public struct EditActions<Data>: OptionSet, Sendable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }
    public static var all: EditActions<Data> { return EditActions(rawValue: 1 << 0 | 1 << 1) }
    public typealias ArrayLiteralElement = EditActions<Data>
    public typealias Element = EditActions<Data>
    public typealias RawValue = Int
}
extension EditActions where Data: RangeReplaceableCollection {
    public static var delete: EditActions<Data> { return EditActions(rawValue: 1 << 0) }
    public static var all: EditActions<Data> { return EditActions(rawValue: 1 << 0 | 1 << 1) }
}
extension EditActions where Data: MutableCollection {
    public static var move: EditActions<Data> { return EditActions(rawValue: 1 << 1) }
    public static var all: EditActions<Data> { return EditActions(rawValue: 1 << 0 | 1 << 1) }
}
public struct ExplicitTimelineSchedule<Entries: Sequence>: TimelineSchedule where Entries.Element == Date {
    public var entries: Entries
    public init(_ dates: Entries) { self.entries = dates }
    public func entries(from startDate: Date, mode: TimelineScheduleMode) -> Entries { return entries }
}
public struct FocusedValue<Value> {
    public var wrappedValue: Value?
    public init(_ value: Value?) { self.wrappedValue = value }
}
public struct HierarchicalShapeStyleModifier<Base: ShapeStyle>: ShapeStyle {
    public var base: Base
    public var level: UInt32
    public init(base: Base, level: UInt32) { self.base = base; self.level = level }
    public typealias Resolved = Never
    public func _apply(to shape: inout _ShapeStyle_Shape) {}
    public static func _apply(to type: inout _ShapeStyle_ShapeType) {}
    public func resolve(in environment: EnvironmentValues) -> Never { fatalError() }
}
public enum HorizontalDirection: Int8, Sendable { case leading, trailing }
public enum HorizontalEdge: Int8, CaseIterable, Codable, Hashable, Sendable {
    case leading, trailing
    public static var allCases: [HorizontalEdge] { return [.leading, .trailing] }
    public struct Set: OptionSet, Sendable {
        public typealias Element = HorizontalEdge.Set
        public let rawValue: Int8
        public init(rawValue: Int8) { self.rawValue = rawValue }
        public static let leading = Set(rawValue: 1 << 0)
        public static let trailing = Set(rawValue: 1 << 1)
        public static let all: Set = [.leading, .trailing]
        public init(_ edge: HorizontalEdge) { self = edge == .leading ? .leading : .trailing }
        public typealias ArrayLiteralElement = Set.Element
        public typealias RawValue = Int8
    }
    public typealias RawValue = Int8
}
public enum VerticalEdge: Int8, CaseIterable, Codable, Hashable, Sendable {
    case top, bottom
    public static var allCases: [VerticalEdge] { return [.top, .bottom] }
    public struct Set: OptionSet, Sendable {
        public typealias Element = VerticalEdge.Set
        public let rawValue: Int8
        public init(rawValue: Int8) { self.rawValue = rawValue }
        public static let top = Set(rawValue: 1 << 0)
        public static let bottom = Set(rawValue: 1 << 1)
        public static let all: Set = [.top, .bottom]
        public init(_ e: VerticalEdge) { self = e == .top ? .top : .bottom }
        public typealias ArrayLiteralElement = Set.Element
        public typealias RawValue = Int8
    }
    public typealias RawValue = Int8
}
public enum VerticalDirection: Int8, Sendable { case up, down }
public struct IndexViewStyle: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = IndexViewStyle(rawValue: 0)
    public static let page = IndexViewStyle(rawValue: 1)
    public static let pageAlways = IndexViewStyle(rawValue: 2)
    public static let pageNever = IndexViewStyle(rawValue: 3)
    public static let pageAutomatic = IndexViewStyle(rawValue: 4)
}
public struct PageIndexViewStyle: Hashable, Sendable {
    public struct BackgroundDisplayMode: Hashable, Sendable {
        var rawValue: Int
        public static let automatic = BackgroundDisplayMode(rawValue: 0)
        public static let always = BackgroundDisplayMode(rawValue: 1)
        public static let never = BackgroundDisplayMode(rawValue: 2)
    }
    public init(backgroundDisplayMode: BackgroundDisplayMode = .automatic) {}
}
public protocol MenuButtonStyle {
    associatedtype _Body = Never
}
public struct BorderlessButtonMenuButtonStyle: MenuButtonStyle { public init() {} }
public final class NSHostingMenu<Content: View> {
    public var content: Content
    public init(rootView: Content) { self.content = rootView }
}
public struct PaletteSelectionEffect: Hashable, Sendable {
    var rawValue: Int
    public static let automatic = PaletteSelectionEffect(rawValue: 0)
    public static let none = PaletteSelectionEffect(rawValue: 1)
    public static let symbolOnly = PaletteSelectionEffect(rawValue: 2)
    public static let custom = PaletteSelectionEffect(rawValue: 3)
}
public enum PopoverAttachmentAnchor: Sendable {
    case rect(Anchor<CGRect>.Source)
    case point(UnitPoint)
}
public struct PreferredColorSchemeKey: EnvironmentKey {
    public typealias Value = ColorScheme?
    public static var defaultValue: PreferredColorSchemeKey.Value { return nil }
    public static func reduce(value: inout ColorScheme?, nextValue: () -> ColorScheme?) { value = nextValue() }
}
public struct SensoryFeedback: Hashable, Sendable {
    var rawValue: Int
    public static let success = SensoryFeedback(rawValue: 0)
    public static let warning = SensoryFeedback(rawValue: 1)
    public static let error = SensoryFeedback(rawValue: 2)
    public static let selection = SensoryFeedback(rawValue: 3)
    public static let impact = SensoryFeedback(rawValue: 4)
    public static let impactFlexible = SensoryFeedback(rawValue: 5)
    public static let impactRigid = SensoryFeedback(rawValue: 6)
    public static let impactSoft = SensoryFeedback(rawValue: 7)
    public static let impactSolid = SensoryFeedback(rawValue: 8)
    public static let start = SensoryFeedback(rawValue: 9)
    public static let stop = SensoryFeedback(rawValue: 10)
    public static let alignment = SensoryFeedback(rawValue: 11)
    public static let levelChange = SensoryFeedback(rawValue: 12)
    public static let decrease = SensoryFeedback(rawValue: 13)
    public static let increase = SensoryFeedback(rawValue: 14)
    public static func impact(weight: Double, intensity: Double = 1) -> SensoryFeedback { return .impact }
    public static func impact(intensity: Double) -> SensoryFeedback { return .impact }
    public struct Weight: Hashable, Sendable {
        var rawValue: Int
        public init(rawValue: Int = 0) { self.rawValue = rawValue }
        public static let light = Weight(rawValue: 0)
        public static let medium = Weight(rawValue: 1)
        public static let heavy = Weight(rawValue: 2)
    }
}
public protocol ShapeView<Content>: View {
    associatedtype Content: Shape
    var shape: Self.Content { get }
}
extension _ShapeView: ShapeView {}
extension StrokeShapeView: ShapeView {}
public struct TimeDataSource<Value> {
    public var value: Value
    public init(_ value: Value) { self.value = value }
    public static var now: TimeDataSource<Date> { return TimeDataSource<Date>(Date()) }
}
public enum TimelineScheduleMode: Sendable {
    case normal, lowFrequency
}
extension TimelineScheduleMode: Hashable {
    public func hash(into hasher: inout Hasher) {}
    public var hashValue: Int { return 0 }
}
public struct ZStackLayout: Layout {
    public var alignment: Alignment
    public typealias AnimatableData = EmptyAnimatableData
    public typealias Cache = Void
    public init(alignment: Alignment = .center) { self.alignment = alignment }
    public static var layoutProperties: LayoutProperties { var p = LayoutProperties(); p.stackOrientation = nil; return p }
    public func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
        var w: CGFloat = 0, h: CGFloat = 0
        for i in 0..<subviews.count {
            let s = subviews[i].sizeThatFits(proposal)
            w = max(w, s.width); h = max(h, s.height)
        }
        return CGSize(width: proposal.width ?? w, height: proposal.height ?? h)
    }
    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
        for i in 0..<subviews.count {
            subviews[i].place(at: CGPoint(x: bounds.midX, y: bounds.midY), anchor: .center, proposal: proposal)
        }
    }
    public func updateCache(_ cache: inout Void, subviews: Subviews) {}
}

public struct _SingleKeyframe<Value: Animatable>: Keyframes {
    public typealias Body = _SingleKeyframe<Value>
    public var body: _SingleKeyframe<Value> { return self }
    public init(_ content: Any) {}
    public func _resolve(into resolved: inout _ResolvedKeyframes<Value>, initialValue: Value, initialVelocity: Value?) {}
}


public struct _EitherKeyframeContent<Value: Animatable, First: KeyframeTrackContent, Second: KeyframeTrackContent>: KeyframeTrackContent where Value == First.Value, First.Value == Second.Value {
    public typealias Body = _EitherKeyframeContent<Value, First, Second>
    public var body: _EitherKeyframeContent<Value, First, Second> { return self }
    public init(first: First) {}
    public init(second: Second) {}
    public func _resolve(into resolved: inout _ResolvedKeyframeTrackContent<Value>) {}
}
// P27.3d: support types referenced by the generated Apple View modifier signatures.
extension Font {
    public struct Width: Hashable, Sendable {
        public var value: CGFloat
        public init(_ value: CGFloat) { self.value = value }
        public static let compressed = Width(-0.5)
        public static let condensed = Width(-0.25)
        public static let standard = Width(0.0)
        public static let expanded = Width(0.25)
    }
    public enum Leading: Hashable, Sendable {
        case standard, tight, loose
    }
    public func width(_ width: Width) -> Font { return self }
    public func leading(_ leading: Leading) -> Font { return self }
    public func monospacedDigit() -> Font { return self }
    public func smallCaps() -> Font { return self }
    public func lowercaseSmallCaps() -> Font { return self }
    public func uppercaseSmallCaps() -> Font { return self }
    public static func system(_ style: Font.TextStyle, design: Design? = nil, weight: Weight? = nil) -> Font { return style.font }
    public static func custom(_ name: String, size: CGFloat, relativeTo textStyle: Font.TextStyle) -> Font { return Font(name, size: size) }
    public static let extraLargeTitle = Font(size: 36, weight: .bold)
    public static let extraLargeTitle2 = Font(size: 36, weight: .bold)
}
extension AccessibilityCustomContentKey {
    public struct Importance: Hashable, Sendable {
        var rawValue: Int
        public static let `default` = Importance(rawValue: 0)
        public static let high = Importance(rawValue: 1)
        public static let low = Importance(rawValue: 2)
    }
    public typealias AXCustomContentImportance = Importance
}
extension NavigationBarItem {
    public struct TitleDisplayMode: Hashable, Sendable {
        var rawValue: Int
        public static let automatic = TitleDisplayMode(rawValue: 0)
        public static let inline = TitleDisplayMode(rawValue: 1)
        public static let large = TitleDisplayMode(rawValue: 2)
    }
}
extension SquareAzimuth {
    public struct Set: OptionSet {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
        public static let front = Set(rawValue: 1 << 0)
        public static let back = Set(rawValue: 1 << 1)
        public static let left = Set(rawValue: 1 << 2)
        public static let right = Set(rawValue: 1 << 3)
        public static let top = Set(rawValue: 1 << 4)
        public static let bottom = Set(rawValue: 1 << 5)
        public static let all: Set = [.front, .back, .left, .right, .top, .bottom]
    }
}
extension VolumeViewpointUpdateStrategy {
    public static let supported = VolumeViewpointUpdateStrategy(rawValue: 2)
}
public struct _VNodeView: View, _SwiftUIViewNode {
    public let node: _VNode
    public init(node: _VNode) { self.node = node }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { return node }
}
public struct PlaceholderContentView<Value>: View, _SwiftUIViewNode {
    public let content: Value
    var _override: _VNode? = nil
    public init(_ content: Value) { self.content = content }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        if let o = _override { return o }
        if let v = content as? any View { return _renderAny(v) }
        return _VNode(kind: "Empty")
    }
}
public enum DeveloperToolsSupport {}
extension IndexViewStyle {
    public struct PageIndexViewStyle {}
}
extension Axis {
    public struct SetExtras {}
}

// P27.3f: support types for Transferable/drag-drop/paste/command modifiers.
public typealias UserDefaults = NSUserDefaults
public typealias UTType = UniformTypeIdentifiers.UTType
@_exported import UniformTypeIdentifiers
public struct Predicate<Input> {
    public var format: String
    public init(_ format: String = "") { self.format = format }
}
public struct TouchBar<Content: View> {
    public let content: Content
    public init(@ViewBuilder content: () -> Content) { self.content = content() }
}


// P27.3: supporting public types referenced by Apple-ABI clients.
public struct OpacityTransition: Transition {
    public init() {}
    public typealias Body = PlaceholderContentView<OpacityTransition>
    public func body(content: OpacityTransition.Content, phase: TransitionPhase) -> OpacityTransition.Body { return content }
    public static let properties = TransitionProperties()
    public func _makeContentTransition(transition: inout _Transition_ContentTransition) {}
}
public struct TransitionTraitKey {}
public struct ListRowInsetsTraitKey {}
public struct _AnimationModifier<Value>: ViewModifier {
    public var value: Value
    public init(value: Value) { self.value = value }
    public typealias Body = Never
    public func body(content: _ViewModifierContent) -> Never { fatalError() }
}
public struct _OverlayStyleModifier<Style>: ViewModifier {
    public var style: Style
    public init(style: Style) { self.style = style }
    public typealias Body = Never
    public func body(content: _ViewModifierContent) -> Never { fatalError() }
}
extension _OverlayStyleModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode { return content() }
}
public struct _TraitWritingModifier<Trait>: ViewModifier {
    public init() {}
    public typealias Body = Never
    public func body(content: _ViewModifierContent) -> Never { fatalError() }
}
extension _TraitWritingModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode { return content() }
}
public struct _AppearanceActionModifier: ViewModifier {
    public init() {}
    public typealias Body = Never
    public func body(content: _ViewModifierContent) -> Never { fatalError() }
}
extension _AppearanceActionModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode { return content() }
}
public struct AccessibilityAttachmentModifier: ViewModifier {
    public var label: String? = nil
    public var hint: String? = nil
    public var value: String? = nil
    public var identifier: String? = nil
    public var isHidden: Bool? = nil
    public var addTraits: AccessibilityTraits? = nil
    public var removeTraits: AccessibilityTraits? = nil
    public var sortPriority: Double? = nil
    public var heading: AccessibilityHeadingLevel? = nil
    public var textContentType: AccessibilityTextContentType? = nil
    public var activationPoint: CGPoint? = nil
    public var dragPoint: UnitPoint? = nil
    public var dropPoint: UnitPoint? = nil
    public var inputLabels: [String]? = nil
    public var customContent: String? = nil
    public var actionKind: String? = nil
    public var scrollAction: Bool = false
    public var zoomAction: Bool = false
    public var directTouch: Bool? = nil
    public var responds: Bool? = nil
    public init() {}
    public init(label: String? = nil, hint: String? = nil, value: String? = nil, identifier: String? = nil, isHidden: Bool? = nil,
                addTraits: AccessibilityTraits? = nil, removeTraits: AccessibilityTraits? = nil, sortPriority: Double? = nil,
                heading: AccessibilityHeadingLevel? = nil, textContentType: AccessibilityTextContentType? = nil,
                activationPoint: CGPoint? = nil, dragPoint: UnitPoint? = nil, dropPoint: UnitPoint? = nil,
                inputLabels: [String]? = nil, customContent: String? = nil, actionKind: String? = nil,
                scrollAction: Bool = false, zoomAction: Bool = false, directTouch: Bool? = nil, responds: Bool? = nil) {
        self.label = label; self.hint = hint; self.value = value; self.identifier = identifier; self.isHidden = isHidden
        self.addTraits = addTraits; self.removeTraits = removeTraits; self.sortPriority = sortPriority
        self.heading = heading; self.textContentType = textContentType
        self.activationPoint = activationPoint; self.dragPoint = dragPoint; self.dropPoint = dropPoint
        self.inputLabels = inputLabels; self.customContent = customContent; self.actionKind = actionKind
        self.scrollAction = scrollAction; self.zoomAction = zoomAction; self.directTouch = directTouch; self.responds = responds
    }
    public typealias Body = Never
    public func body(content: _ViewModifierContent) -> AccessibilityAttachmentModifier.Body { fatalError() }
}
extension AccessibilityAttachmentModifier: _SwiftUIModifierNode {
    func _makeModNode(_ content: () -> _VNode) -> _VNode {
        let child = content()
        func wrap(_ name: String, _ args: [String: String] = [:], color: Color? = nil) -> _VNode {
            let node = _VNode(kind: "Modified", props: ["mod": name])
            node.mod = _Mod(name: name, args: args, color: color)
            node.add(child)
            return node
        }
        var result: _VNode = child
        if let hd = isHidden {
            let node = _VNode(kind: "Modified", props: ["mod": "accessibilityHidden"])
            node.mod = _Mod(name: "accessibilityHidden", args: ["hidden": hd ? "1" : "0"]); node.add(result); result = node
        }
        if let l = label {
            let node = _VNode(kind: "Modified", props: ["mod": "accessibilityLabel"])
            node.mod = _Mod(name: "accessibilityLabel", args: ["label": l]); node.add(result); result = node
        }
        if let h = hint {
            let node = _VNode(kind: "Modified", props: ["mod": "accessibilityHint"])
            node.mod = _Mod(name: "accessibilityHint", args: ["hint": h]); node.add(result); result = node
        }
        if let v = value {
            let node = _VNode(kind: "Modified", props: ["mod": "accessibilityValue"])
            node.mod = _Mod(name: "accessibilityValue", args: ["value": v]); node.add(result); result = node
        }
        if let id = identifier {
            let node = _VNode(kind: "Modified", props: ["mod": "accessibilityIdentifier"])
            node.mod = _Mod(name: "accessibilityIdentifier", args: ["id": id]); node.add(result); result = node
        }
        if let tr = addTraits {
            let node = _VNode(kind: "Modified", props: ["mod": "accessibilityTraits"])
            node.mod = _Mod(name: "accessibilityTraits", args: ["traits": "\(tr.rawValue)"]); node.add(result); result = node
        }
        if let sp = sortPriority {
            let node = _VNode(kind: "Modified", props: ["mod": "accessibilitySortPriority"])
            node.mod = _Mod(name: "accessibilitySortPriority", args: ["priority": "\(sp)"]); node.add(result); result = node
        }
        if let hd = heading {
            let node = _VNode(kind: "Modified", props: ["mod": "accessibilityHeading"])
            node.mod = _Mod(name: "accessibilityHeading", args: ["level": "\(hd.rawValue)"]); node.add(result); result = node
        }
        if let tc = textContentType {
            let node = _VNode(kind: "Modified", props: ["mod": "accessibilityTextContentType"])
            node.mod = _Mod(name: "accessibilityTextContentType", args: ["kind": tc.value]); node.add(result); result = node
        }
        if let il = inputLabels {
            let node = _VNode(kind: "Modified", props: ["mod": "accessibilityInputLabels"])
            node.mod = _Mod(name: "accessibilityInputLabels", args: ["labels": il.joined(separator: ",")]); node.add(result); result = node
        }
        if let cc = customContent {
            let node = _VNode(kind: "Modified", props: ["mod": "accessibilityCustomContent"])
            node.mod = _Mod(name: "accessibilityCustomContent", args: ["key": cc]); node.add(result); result = node
        }
        if let ak = actionKind {
            let node = _VNode(kind: "Modified", props: ["mod": "accessibilityAction"])
            node.mod = _Mod(name: "accessibilityAction", args: ["kind": ak]); node.add(result); result = node
        }
        if scrollAction {
            let node = _VNode(kind: "Modified", props: ["mod": "accessibilityScrollAction"])
            node.mod = _Mod(name: "accessibilityScrollAction"); node.add(result); result = node
        }
        if zoomAction {
            let node = _VNode(kind: "Modified", props: ["mod": "accessibilityZoomAction"])
            node.mod = _Mod(name: "accessibilityZoomAction"); node.add(result); result = node
        }
        if let dt = directTouch {
            let node = _VNode(kind: "Modified", props: ["mod": "accessibilityDirectTouch"])
            node.mod = _Mod(name: "accessibilityDirectTouch", args: ["on": dt ? "1" : "0"]); node.add(result); result = node
        }
        if let ap = activationPoint {
            let node = _VNode(kind: "Modified", props: ["mod": "accessibilityActivationPoint"])
            node.mod = _Mod(name: "accessibilityActivationPoint", args: ["x": "\(ap.x)", "y": "\(ap.y)"]); node.add(result); result = node
        }
        return result
    }
    private func mk(_ n: _VNode) -> _VNode { return n }
}
extension Environment {
    public enum Content<Value> {
        case value(Value)
        case keyPath(KeyPath<EnvironmentValues, Value>)
    }
}
extension RectangleCornerRadii {
    public init(topLeft: CGFloat, topRight: CGFloat, bottomRight: CGFloat, bottomLeft: CGFloat) {
        self.init(topLeading: topLeft, bottomLeading: bottomLeft, bottomTrailing: bottomRight, topTrailing: topRight)
    }
}
extension Animation {
    public static func spring(response: Double = 0.55, dampingFraction: Double = 0.825, blendDuration: Double = 0) -> Animation { return .spring }
}


public protocol Transition {
    associatedtype Body: View
    typealias Content = PlaceholderContentView<Self>
    @ViewBuilder func body(content: Self.Content, phase: TransitionPhase) -> Self.Body
    static var properties: TransitionProperties { get }
    func _makeContentTransition(transition: inout _Transition_ContentTransition)
}
extension AnyTransition {
    public init<T: Transition>(_ transition: T) { self.init(name: "\(T.self)") }
}

public struct _ArrayKeyframeTrackContent<Value: Animatable>: KeyframeTrackContent {
    public typealias Body = _ArrayKeyframeTrackContent<Value>
    public var body: _ArrayKeyframeTrackContent<Value> { return self }
    public init() {}
    public func _resolve(into resolved: inout _ResolvedKeyframeTrackContent<Value>) {}
}


// P27.3n remaining
extension AccessibilityActionKind {
    public static let delete = AccessibilityActionKind(rawValue: 3)
    public static let showMenu = AccessibilityActionKind(rawValue: 4)
}
extension TabBarPlacement {
    public static let bottomBar = TabBarPlacement.bottom
    public static let ornament = TabBarPlacement.bottom
    public static let pageIndicator = TabBarPlacement.bottom
    public static let topBar = TabBarPlacement.top
}
extension ToolbarItemPlacement {
    public static let bottomOrnament = ToolbarItemPlacement(rawValue: 20)
    public static let navigationBarLeading = ToolbarItemPlacement(rawValue: 21)
    public static let navigationBarTrailing = ToolbarItemPlacement(rawValue: 22)
    public static let topBarLeading = ToolbarItemPlacement(rawValue: 23)
    public static let topBarTrailing = ToolbarItemPlacement(rawValue: 24)
    public static func accessoryBar<ID: Hashable>(id: ID) -> ToolbarItemPlacement { return ToolbarItemPlacement(rawValue: 25) }
}
extension ToolbarPlacement {
    public static let bottomOrnament = ToolbarPlacement(rawValue: 10)
    public static let navigationBar = ToolbarPlacement(rawValue: 11)
    public static let tabBar = ToolbarPlacement(rawValue: 12)
    public static let windowToolbar = ToolbarPlacement(rawValue: 13)
}
extension WindowPlacement {
    public static let fitToContent = WindowPlacement(rawValue: 5)
}
extension WorldAlignmentBehavior {
    public static let adaptive = WorldAlignmentBehavior(rawValue: 2)
    public func hash(into hasher: inout Hasher) { hasher.combine(rawValue) }
}
extension ScrollInputKind {
    public static let handGestureShortcut = ScrollInputKind(rawValue: 3)
    public func hash(into hasher: inout Hasher) { hasher.combine(rawValue) }
}
extension DismissBehavior {
    public static let interactive = DismissBehavior(rawValue: 3)
}
extension ScenePadding {
    public static let navigationBar = ScenePadding(rawValue: 2)
    public func hash(into hasher: inout Hasher) { hasher.combine(rawValue) }
}
extension TableColumnCustomizationBehavior {
    public static let reorder = TableColumnCustomizationBehavior.reorderability
    public static let resize = TableColumnCustomizationBehavior.resizability
}
extension FileDialogBrowserOptions {
    public static let enumeratePackages = FileDialogBrowserOptions(rawValue: 1 << 3)
    public static let includeHiddenFiles = FileDialogBrowserOptions(rawValue: 1 << 4)
}
extension ListItemTint {
    public static let custom = ListItemTint(rawValue: 4)
}
extension ShaderLibrary {
    public var bundle: NSBundle? { return nil }
}
extension TypesettingLanguage {
    public static let explicit = TypesettingLanguage("explicit")
}
extension TableColumnCustomization {
    public func encode(to encoder: Encoder) throws {}
}
extension TabViewCustomization {
    public func encode(to encoder: Encoder) throws {}
}
extension PencilHoverPose {
    public var anchor: UnitPoint { return .center }
    public func hash(into hasher: inout Hasher) { hasher.combine(location.x) }
}
extension PencilDoubleTapGestureValue {
    public var hoverPose: PencilHoverPose? { return nil }
    public func hash(into hasher: inout Hasher) { hasher.combine(hoverLocation.x) }
}
extension PencilSqueezeGestureValue {
    public func hash(into hasher: inout Hasher) { hasher.combine(0) }
}
extension DigitalCrownRotationalSensitivity {
    public func hash(into hasher: inout Hasher) { hasher.combine(value) }
}
extension Viewpoint3D {
    public var squareAzimuth: SquareAzimuth { return .front }
    public var standard: Viewpoint3D { return Viewpoint3D(x: 0, y: 0, z: 1) }
    public var debugDescription: String { return "Viewpoint3D(\(x), \(y), \(z))" }
}
extension WindowLayoutRoot {
    public func sizeThatFits(_ proposal: ProposedViewSize) -> CGSize { return CGSize(width: proposal.width ?? 400, height: proposal.height ?? 300) }
}

extension NavigationPath {
    public var codable: NavigationPath.CodableRepresentation? { return nil }
}
extension ListSectionSpacing {
    public static let custom = ListSectionSpacing(rawValue: 8)
}
extension TextProxy {
    public func sizeThatFits(_ proposal: ProposedViewSize) -> CGSize { return CGSize(width: proposal.width ?? 100, height: proposal.height ?? 17) }
}
extension WindowToolbarFullScreenVisibility {
    public static let onHover = WindowToolbarFullScreenVisibility(rawValue: 3)
    public func hash(into hasher: inout Hasher) { hasher.combine(rawValue) }
}
extension WindowIdealSize {
    public static let fitToContent = WindowIdealSize(rawValue: 3)
    public func hash(into hasher: inout Hasher) { hasher.combine(rawValue) }
}


// P27.3o: final member completions
extension Alert { public var sideBySideButtons: Bool { return false } }
extension Bindable { public var projectedValue: Bindable<Value> { return self } }
extension DatePickerComponents { public static let hourMinuteAndSecond = DatePickerComponents(rawValue: 1 << 2) }
extension HoverEffectGroup { public var behavior: Behavior { return .activatesGroup } }
extension KeyframeTrackContentBuilder { public static func buildArray(_ components: [some KeyframeTrackContent<Value>]) -> _ArrayKeyframeTrackContent<Value> { return _ArrayKeyframeTrackContent() } }
extension NSHostingMenu { public var rootView: Content { return content } }
extension PaletteSelectionEffect { public static func symbolVariant(_ variant: SymbolVariants) -> PaletteSelectionEffect { return .custom } }
extension PeriodicTimelineSchedule { public func entries(from startDate: Date, mode: TimelineScheduleMode) -> [Date] { return [] } }
extension ScrollTargetBehaviorContext { public var originalTarget: ScrollTarget { return ScrollTarget(rect: .zero) } }
extension ScrollTransitionConfiguration { public var threshold: Double { return 0 } }
extension SensoryFeedback { public static let pathComplete = SensoryFeedback(rawValue: 15) }
extension ShaderFunction { public var library: ShaderLibrary { return ShaderLibrary(name: "default") } }
extension TextInputDictationBehavior { public static let preventDictation = TextInputDictationBehavior(rawValue: 2) }
extension ToolbarCustomizationOptions { public static let alwaysAvailable = ToolbarCustomizationOptions(rawValue: 2) }
extension WindowManagerRole { public static let associated = WindowManagerRole(rawValue: 3) }


// P27.3p: final residual members
extension PencilSqueezeGestureValue { public static func == (a: PencilSqueezeGestureValue, b: PencilSqueezeGestureValue) -> Bool { return a.phase == b.phase } }
extension PencilSqueezeGestureValue { public var hashValue: Int { return phase.hashValue } }
extension TableColumnCustomizationBehavior { public static func == (a: TableColumnCustomizationBehavior, b: TableColumnCustomizationBehavior) -> Bool { return a.rawValue == b.rawValue } }
extension ScenePhase { public static func < (a: ScenePhase, b: ScenePhase) -> Bool { return a.hashValue < b.hashValue } }
extension Image { public static func == (a: Image, b: Image) -> Bool { return a.name == b.name } }

public struct Gauge<Label: View, CurrentValueLabel: View, BoundsLabel: View, MarkedValueLabels: View>: View, _SwiftUIViewNode {
    public var value: Double
    public var label: Label
    public var currentValueLabel: CurrentValueLabel
    public var minimumValueLabel: BoundsLabel?
    public var maximumValueLabel: BoundsLabel?
    public var markedValueLabels: MarkedValueLabels?
    public var bounds: ClosedRange<Double>
    public init<V: BinaryFloatingPoint>(value: V, in bounds: ClosedRange<V> = 0...1, @ViewBuilder label: () -> Label, @ViewBuilder currentValueLabel: () -> CurrentValueLabel, @ViewBuilder minimumValueLabel: () -> BoundsLabel, @ViewBuilder maximumValueLabel: () -> BoundsLabel) where MarkedValueLabels == EmptyView {
        self.value = Double(value); self.bounds = Double(bounds.lowerBound)...Double(bounds.upperBound); self.label = label(); self.currentValueLabel = currentValueLabel()
        self.minimumValueLabel = minimumValueLabel(); self.maximumValueLabel = maximumValueLabel(); self.markedValueLabels = nil
    }
    public init(value: Double, in bounds: ClosedRange<Double> = 0...1, @ViewBuilder label: () -> Label, @ViewBuilder currentValueLabel: () -> CurrentValueLabel, @ViewBuilder minimumValueLabel: () -> BoundsLabel, @ViewBuilder maximumValueLabel: () -> BoundsLabel) where MarkedValueLabels == EmptyView {
        self.value = value; self.bounds = bounds; self.label = label(); self.currentValueLabel = currentValueLabel()
        self.minimumValueLabel = minimumValueLabel(); self.maximumValueLabel = maximumValueLabel(); self.markedValueLabels = nil
    }
    public init<V: BinaryFloatingPoint>(value: V, in bounds: ClosedRange<V> = 0...1, @ViewBuilder label: () -> Label, @ViewBuilder currentValueLabel: () -> CurrentValueLabel, @ViewBuilder markedValueLabels: () -> MarkedValueLabels) where BoundsLabel == EmptyView {
        self.value = Double(value); self.bounds = Double(bounds.lowerBound)...Double(bounds.upperBound); self.label = label(); self.currentValueLabel = currentValueLabel()
        self.minimumValueLabel = nil; self.maximumValueLabel = nil; self.markedValueLabels = markedValueLabels()
    }
    public init(value: Double, in bounds: ClosedRange<Double> = 0...1, @ViewBuilder label: () -> Label, @ViewBuilder currentValueLabel: () -> CurrentValueLabel, @ViewBuilder markedValueLabels: () -> MarkedValueLabels) where BoundsLabel == EmptyView {
        self.value = value; self.bounds = bounds; self.label = label(); self.currentValueLabel = currentValueLabel()
        self.minimumValueLabel = nil; self.maximumValueLabel = nil; self.markedValueLabels = markedValueLabels()
    }
    public init<V: BinaryFloatingPoint>(value: V, in bounds: ClosedRange<V> = 0...1, @ViewBuilder label: () -> Label, @ViewBuilder currentValueLabel: () -> CurrentValueLabel) where BoundsLabel == EmptyView, MarkedValueLabels == EmptyView {
        self.value = Double(value); self.bounds = Double(bounds.lowerBound)...Double(bounds.upperBound); self.label = label(); self.currentValueLabel = currentValueLabel()
        self.minimumValueLabel = nil; self.maximumValueLabel = nil; self.markedValueLabels = nil
    }
    public init(value: Double, in bounds: ClosedRange<Double> = 0...1, @ViewBuilder label: () -> Label, @ViewBuilder currentValueLabel: () -> CurrentValueLabel) where BoundsLabel == EmptyView, MarkedValueLabels == EmptyView {
        self.value = value; self.bounds = bounds; self.label = label(); self.currentValueLabel = currentValueLabel()
        self.minimumValueLabel = nil; self.maximumValueLabel = nil; self.markedValueLabels = nil
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "Gauge", props: ["value": "\(value)"])
        n.add(_renderAny(label)); n.add(_renderAny(currentValueLabel))
        return n
    }
}
extension Gauge where CurrentValueLabel == EmptyView, BoundsLabel == EmptyView, MarkedValueLabels == EmptyView {
    public init(value: Double, in bounds: ClosedRange<Double> = 0...1, @ViewBuilder label: () -> Label) {
        self.value = value; self.bounds = bounds; self.label = label(); self.currentValueLabel = EmptyView() as! CurrentValueLabel
        self.minimumValueLabel = nil; self.maximumValueLabel = nil; self.markedValueLabels = nil
    }
}
extension Gauge {
    public init<V: BinaryFloatingPoint>(value: V, in bounds: ClosedRange<V> = 0...1, @ViewBuilder label: () -> Label) where CurrentValueLabel == EmptyView, BoundsLabel == EmptyView, MarkedValueLabels == EmptyView {
        self.value = Double(value); self.bounds = Double(bounds.lowerBound)...Double(bounds.upperBound); self.label = label()
        self.currentValueLabel = EmptyView() as! CurrentValueLabel
        self.minimumValueLabel = nil; self.maximumValueLabel = nil; self.markedValueLabels = nil
    }
}
public struct ControlGroup<Content: View>: View, _SwiftUIViewNode {
    public var content: Content
    public init(@ViewBuilder content: () -> Content) { self.content = content() }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { let n = _VNode(kind: "ControlGroup"); n.add(_renderAny(content)); return n }
}

extension BlendMode {
    public var cgIndex: Int {
        switch self {
        case .normal: return 0
        case .multiply: return 1
        case .screen: return 2
        case .overlay: return 3
        case .darken: return 4
        case .lighten: return 5
        case .colorDodge: return 6
        case .colorBurn: return 7
        case .softLight: return 8
        case .hardLight: return 9
        case .difference: return 10
        case .exclusion: return 11
        case .hue: return 12
        case .saturation: return 13
        case .color: return 14
        case .luminosity: return 15
        case .sourceAtop: return 16
        case .destinationOver: return 17
        case .destinationOut: return 18
        case .plusDarker: return 19
        case .plusLighter: return 20
        }
    }
}

// P27.3w: types referenced by the Apple-SDK broad client.
public struct TextEditor: View, _SwiftUIViewNode {
    private var text: Binding<String>
    public init(text: Binding<String>) { self.text = text }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { return _VNode(kind: "TextEditor", props: ["text": text.wrappedValue]) }
}
public struct DatePicker<Label: View>: View, _SwiftUIViewNode {
    public var selection: Binding<Date>
    public var label: Label
    public var components: DatePickerComponents
    public init(selection: Binding<Date>, displayedComponents: DatePickerComponents = [.hourAndMinute, .date], @ViewBuilder label: () -> Label) {
        self.selection = selection; self.components = displayedComponents; self.label = label()
    }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode {
        let n = _VNode(kind: "DatePicker", props: ["date": "\(selection.wrappedValue.timeIntervalSince1970)", "components": "\(components.rawValue)"])
        n.add(_renderAny(label)); return n
    }
}
extension DatePicker where Label == Text {
    public init(_ titleKey: LocalizedStringKey, selection: Binding<Date>, displayedComponents: DatePickerComponents = [.hourAndMinute, .date]) {
        self.selection = selection; self.components = displayedComponents; self.label = Text(titleKey)
    }
    @_disfavoredOverload public init<S: StringProtocol>(_ title: S, selection: Binding<Date>, displayedComponents: DatePickerComponents = [.hourAndMinute, .date]) {
        self.selection = selection; self.components = displayedComponents; self.label = Text(title)
    }
}
public struct ZIndexTraitKey: _ViewTraitKey { public static var defaultValue: Double { return 0 } }
public struct LayoutPriorityTraitKey: _ViewTraitKey { public static var defaultValue: Double { return 0 } }
public struct TagValueTraitKey<V: Hashable>: _ViewTraitKey {
    public enum Value: Hashable { case untagged, tagged(V) }
    public static var defaultValue: Value { return .untagged }
}
public struct OutlineSubgroupChildren: View {
    public init() {}
    public var body: Never { fatalError() }
}
public struct _ContextMenuTableRowModifier<M: View>: ViewModifier {
    public var menuItems: () -> M
    public init(menuItems: @escaping () -> M) { self.menuItems = menuItems }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct ItemProviderTableRowModifier: ViewModifier {
    public var action: (() -> NSItemProvider?)?
    public init(action: (() -> NSItemProvider?)? = nil) { self.action = action }
    public typealias Body = Never
    public var body: Never { fatalError() }
}
public struct TableRow<Value: Identifiable>: View, TableRowContent, _SwiftUIViewNode {
    public typealias TableRowValue = Value
    public typealias TableRowBody = Never
    public var value: Value
    public init(_ value: Value) { self.value = value }
    public var body: Never { fatalError() }
    func _makeNode() -> _VNode { return _VNode(kind: "TableRow", props: ["id": "\(value.id)"]) }
    public func contextMenu<M: View>(@ViewBuilder menuItems: @escaping () -> M) -> ModifiedContent<Self, _ContextMenuTableRowModifier<M>> {
        return ModifiedContent(content: self, modifier: _ContextMenuTableRowModifier(menuItems: menuItems))
    }
    public func itemProvider(_ action: (() -> NSItemProvider?)?) -> ModifiedContent<Self, ItemProviderTableRowModifier> {
        return ModifiedContent(content: self, modifier: ItemProviderTableRowModifier(action: action))
    }
    public func contextMenu<M: View, P: View>(@ViewBuilder menuItems: @escaping () -> M, @ViewBuilder preview: @escaping () -> P) -> ModifiedContent<Self, _ContextMenuPreviewTableRowModifier<M, P>> {
        return ModifiedContent(content: self, modifier: _ContextMenuPreviewTableRowModifier(menuItems: menuItems, preview: preview))
    }
}
