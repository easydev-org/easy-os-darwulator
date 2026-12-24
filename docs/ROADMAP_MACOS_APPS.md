# macOS 现代应用兼容层 — 实现路线图（P27.3 起）

> 目标：让“现代 macOS 应用”（Swift/ObjC 为主，SwiftUI/AppKit 桌面应用，必要时含 C++/Metal/WebKit/媒体栈）在 easyos/darwulator 上加载、显示、交互、读写文件、联网并保持与真机一致的输出。
> 范围不含：Carbon、32 位、ObjC GC、OpenGL/OpenAL/QTKit、x86_64 以外的 Rosetta、内核扩展、Apple 云端/DRM 能力（iCloud/CloudKit、StoreKit 支付、FairPlay、Apple Pay、WeatherKit、Siri 云端、MapKit 瓦片）。
> 原则：**能复用上游开源实现的绝不重写**（Swift 工具链/stdlib/Concurrency、LLVM/Clang/libc++/libc++abi/libunwind/libdispatch、ICU、SQLite、FreeType/HarfBuzz、OpenSSL/BoringSSL、FFmpeg、WebKit/JSC、Vulkan/lavapipe）；**必须自研的是 ABI 门面、Apple 语义、渲染/布局/媒体栈和 easyos 系统集成**。

---

## 1. 总体分层与自研/复用边界

```
┌────────────────────────────────────────────────────────────┐
│  App (Swift / ObjC / C / C++ / Metal / JS)                  │
├────────────────────────────────────────────────────────────┤
│  SwiftUI  AppKit  WebKit  AVFoundation  CoreData  SwiftData │  ← 自研（Swift）
│  Foundation CoreGraphics CoreText CoreAnimation Metal       │
│  Combine Observation  UniformTypeIdentifiers  OSLog ...     │
├────────────────────────────────────────────────────────────┤
│  Runtime ABI: dyld/loader  ObjC runtime  Swift runtime glue │  ← 自研（Rust，含少量 asm）
│               C++ ABI shim  unwind  blocks  KVC/KVO        │
├────────────────────────────────────────────────────────────┤
│  libsystem/libc/pthread/TLS  GCD(main queue)  CF/RunLoop    │  ← 自研 Rust + 复用 libdispatch/CF 移植
├────────────────────────────────────────────────────────────┤
│  easyos kernel syscalls / Mach traps / window server        │  ← 自研 Rust（已有 darwinserver/winsrv）
└────────────────────────────────────────────────────────────┘
```

复用策略：
- 上游 **Swift 工具链/运行时**直接使用；自研只做执行器/主循环/线程/TLS/backtrace 对接。
- 上游 **libc++/libc++abi/libunwind/libdispatch** 交叉编译成 x86_64-apple-macos dylib（`std::__1`、Darwin ABI 配置），由我们的 loader 加载；自研只做平台 shim。
- 上游 **ICU/SQLite/HarfBuzz/FreeType/OpenSSL/FFmpeg/WebKit** 交叉编译或移植，套上 Apple API/ABI 壳。
- **Apple 闭源框架**（SwiftUI/AppKit/Foundation overlay/CoreGraphics/CoreText/CoreAnimation/Metal/Combine/Observation/UTI/OSLog/Security 等）逐符号对齐 `.swiftinterface`、`.tbd` 与类转储，自研实现。

---

## 2. 基础门禁与度量（贯穿所有阶段）

每个里程碑必须满足：
1. Apple SDK 编译的客户端门禁：`tests/abi/apple_clients/*.swift`（`apple_symbol_gate.py`）100% 解析；新增类型/成员用新 client 覆盖。
2. 符号/布局/双跑：`tests/abi/apple_layout_gate.py`、`apple_layouts.json`、`dual_run_gate.py`（Apple 与我们的 dylib 行为对比）。
3. 并发/ABI 全量重建：修改 Swift 模块后重建 `swift/build_ui.sh`/`Foundation/build.sh`、同步 4 个 `tests/*/libs`、重建所有依赖 Mach-O。
4. host `bash tests/run_all.sh` 73/73 以上；easyos 用例接 `matrix.sh`。
5. 关键路径用**真实 macOS VM**（`agent.py` + guest `/tmp/probe`）记录 golden：输出、截图（≤1% 像素）、`MemoryLayout`、符号清单。
6. 每步更新 `docs/PLAN.md` / `COMPATIBILITY.md` / `ABI_NOTES.md` / 本文件，提交推送，工作区 clean。
7. **完成标准**：我们工具链编出的用户二进制只引用 Apple 标准 ABI 符号（无 `_dw_*`），`LC_LOAD_DYLIB` 为 Apple 系统路径；真实 macOS 用系统库，darwulator 用同名实现且行为可对比。

---

## 3. P27.3 — SwiftUI 全量兼容（当前，优先级最高）

现状（`/disks/work/p273_measure.py`）：Apple 公开顶层类型 **479**，我们有 **179**，present 76，**缺 403**；present 类型成员覆盖 **106/251（42.2%）**；View 修饰符 Apple 449 个、我们约 100 个。

### 3.1 阶段 A — 值/枚举/协议/样式基础（预计 1–2 个批次）
按 Apple swiftinterface 精确补齐 `@frozen` 布局、`@inlinable`/`@_alwaysEmitIntoClient` 与 `MemoryLayout`（加入 `apple_layouts.json` 真机 golden）：
- `Angle`（8 字节 radians + degrees/static 工厂，Hashable/Comparable）
- `EventModifiers`（`@frozen OptionSet`，Int rawValue）
- `Axis`（`@frozen enum: Int8`；`Axis.Set` OptionSet）
- `Edge.Set` 对齐（已是）与 `HorizontalEdge`/`VerticalEdge` 及 `.Set`
- `Transaction`（`@frozen` 单 word 存储）+ `TransactionKey` + `withTransaction` 两个签名
- `Namespace`（`@frozen @propertyWrapper` id:Int，`Namespace.ID`）
- `Animatable` / `AnimatablePair` / `EmptyAnimatableData` / `VectorArithmetic`（Float/Double/CGFloat 扩展）+ `Shape` 的 `AnimatableData`/`Body`
- `BlendMode`、`ContentSizeCategory`、`DynamicTypeSize`、`ControlSize`、`ColorSchemeContrast`、`Prominence`、`Visibility`、`ButtonBorderShape`、`ButtonRepeatBehavior`、`ControlActiveState`、`LayoutDirection`、`LayoutDirectionBehavior`、`ShapeRole`、`Gradient.ColorSpace`、`LegibilityWeight`、`SymbolRenderingMode`、`Image.Scale`、`Text.TruncationMode` 等枚举与 CaseIterable/Comparable
- `ProjectionTransform`（9 个 CGFloat = 72 字节）、`ColorMatrix`（20 Float = 80 字节）
- `UnitCurve`（bezier/value/velocity/inverse + 常量）、`Spring`（三组 init + duration/bounce/response/damping/mass/stiffness）
- `ViewSpacing`、`LayoutProperties`、`LayoutValueKey`、`LayoutSubviews`/`LayoutSubview` 完整成员、`ProposedViewSize` 成员、`ViewDimensions` 下标与 Equatable
- `ColorMatrix`、`ShadowStyle`、`ContentTransition`、`Material`/`MaterialActiveAppearance`
- ShapeStyle 家族：`HierarchicalShapeStyle`、`ForegroundStyle`、`BackgroundStyle`、`TintShapeStyle`、`SelectionShapeStyle`、`SeparatorShapeStyle`、`FillShapeStyle`、`LinkShapeStyle`、`PlaceholderTextShapeStyle`、`AnyShapeStyle`、`AnyGradient`、`ShadowStyle`、`Gradient.colorSpace(_:)`、`ShapeStyle.linearGradient/radialGradient/angularGradient/conicGradient/ellipticalGradient` 等静态工厂
- 形状：`RectangleCornerRadii`、`UnevenRoundedRectangle` 对齐 `cornerRadii/style/animatableData`、`ContainerRelativeShape`、`OffsetShape`、`ScaledShape`、`RotatedShape`、`TransformedShape`、`Shape.offset/scale/rotation/transform` 返回这些类型、EllipticalGradient、ImagePaint
- 几何/绘制：`Path` 全量（`cgPath`、`contains(_:eoFill:)`、`strokedPath`、`trimmedPath(from:to:)`、`addRect(s)`、`addLines`、`addRelativeArc/addArc(tangent1End:tangent2End:radius:)`、`addPath`、`currentPoint`、集合布尔（normalized/intersection/union/subtracting/symmetricDifference/lineIntersection/lineSubtraction）、`offsetBy`、`applying`、`Path.Element` case 名对齐 Apple）
- `GraphicsContext`（绘图状态、fill/stroke/draw/transform/clip、`Path`/`Resolved`、`GraphicsContext.Shading`/`Filter`/`BlendMode`、`draw(_:with:)`、`resolve(_:)`）——先实现 CPU/CG 录制语义，渲染由 `darwinserver` 合成
- `KeyEquivalent`/`KeyboardShortcut`、`EventModifiers` 结合
- `Anchor<Value>` / `Anchor.Source`、`AlignmentID`/`AlignmentKey`、`HorizontalAlignment`/`VerticalAlignment` 的 `key`/Combine/`listRowSeparatorLeading/Trailing`、`Alignment` 的 `horizontal`/`vertical`/基线常量
- 杂项协议/工具：`AXChartDescriptorRepresentable`、`AnimatableModifier`、`CustomAnimation`、`CustomHoverEffect`/`HoverEffect`/`EmptyHoverEffect`/`HoverPhase`、`GestureMask`、`GestureState`、`CoordinateSpace`/`CoordinateSpaceProtocol`（Global/Local/Named）、`ScenePhase`、`EditMode`、`SubmitLabel`/`SubmitTriggers`、`TextSelectability`、`LayoutDirection` 等。

### 3.2 阶段 B — 样式协议/配置类型（让 `.buttonStyle`/`.listStyle` 等编译通过）
每个协议 + 默认样式 + `*StyleConfiguration` 按 Apple 签名实现（无需逐像素，但需可渲染）：
`PrimitiveButtonStyle`/`ButtonStyle` + `ButtonStyleConfiguration`、`PrimitiveButtonStyleConfiguration`、`ToggleStyle` + `ToggleStyleConfiguration`、`LabelStyle` + `LabelStyleConfiguration`、`ProgressViewStyle` + `ProgressViewStyleConfiguration`、`TextFieldStyle` + `TextFieldStyleConfiguration`、`MenuStyle` + `MenuStyleConfiguration`、`ListStyle`（Default/Plain/Bordered/Inset/InsetGrouped/Grouped/Sidebar/SidebarRowSize/InsetList/Sidebar/…）、`PickerStyle`（Menu/Inline/Segmented/Palette/RadioGroup/Wheel/Default/NavigationLink）、`FormStyle`、`GroupBoxStyle` + config、`DisclosureGroupStyle` + config、`ControlGroupStyle` + config、`GaugeStyle` + config、`DatePickerStyle` + config、`TableStyle` + config、`TextEditorStyle` + config、`LabeledContentStyle` + config、`MenuButtonStyle`、`NavigationViewStyle`、`TabViewStyle`、`WindowStyle`/`WindowToolbarStyle`/`MenuBarExtraStyle`/`WindowMenuBarExtraStyle`、`ToolbarStyle`、`SearchFieldPlacement`、`ContentShapeKinds`、`SafeAreaRegions`、`ContainerBackgroundPlacement`、`ContentMarginPlacement`、`PresentedWindowStyle`/`PresentationSizing`/`PresentationDetent` 等。
每个修饰符变为 `<S: Style> func buttonStyle(_ style: S)` 等 Apple 泛型签名（保留现有 Int 版本为 `@_disfavoredOverload` 或内部实现）。

### 3.3 阶段 C — State/Environment/App/Scene 补全
- `@State`/`@Environment`/`@EnvironmentObject`/`@StateObject`/`@ObservedObject`/`@AppStorage`/`@FocusState`/`@Namespace`/`@ScaledMetric` 增加 `_makeProperty` 静态方法（Apple DynamicProperty ABI）；`DynamicProperty._makeProperty`/`update`/`_propertyBehaviors`。
- `Binding`：`constant`、`transaction`/`transaction(_:)`、`animation`、集合一致性（`Binding<Value: MutableCollection>` 的索引/Iterator），`Binding.init(get:set:)`、`projectedValue`。
- `EnvironmentValues`：补齐 Apple 属性（`layoutDirection`、`openURL`、`redactionReasons`、`backgroundMaterial`、`materialActiveAppearance`、`symbolRenderingMode`、`multilineTextAlignment`、`truncationMode`、`allowsTightening`、`minimumScaleFactor`、`lineLimit`、`backgroundProminence`、`backgroundStyle`、`appearsActive`、`description`、`sizeCategory`、`headerProminence`、`symbolVariants`、`contentTransition`、`font`、`imageScale`、`displayScale`、`pixelLength`、`legibilityWeight`、`timeZone`、`controlActiveState`、`colorSchemeContrast`、`accessibility*`、`dismiss`、`openWindow`、`isPresented`、`scenePhase`、`undoManager`、`menuOrder`、`keyboardShortcut`、`labelsVisibility`、`presentationMode`、`isFocused`、`toolbarLabelStyle`、`refresh` 等）；`EnvironmentValues` 下标 `objectType`（Observation）。
- `Environment.init(_: Value.Type)`（Observable）；`Bindable<Value>`（`@dynamicMemberLookup @propertyWrapper`）。
- `App`/`Scene`/`SceneBuilder` 全量（`buildBlock` 泛型与 parameter pack 签名、`WindowGroup`/`Window`/`WindowGroup(for:)`、`MenuBarExtra`、`Settings`、`Commands`/`CommandGroup`/`CommandMenu` 占位符 `CommandGroupPlacement` 补齐 singleWindowList/systemServices/windowList 等），`@main` 启动与 `NSApplicationMain` 衔接。
- `Observable`/`@Observable` 与 SwiftUI 失效重绘对接；`@Observable` + `@State` 对象存储、`Bindable`。

### 3.4 阶段 D — View 修饰符全量（449 个）
按模块分批实现 Apple 精确签名（保持现有行为，新增 stub 返回 `some View` 记录到 `_Mod`，渲染层逐步消费）：
- 基础：`frame`(带 alignment 已有的 Apple 签名)、`padding`、`offset`、`position`、`scaleEffect`、`rotationEffect`(Angle)、`rotation3DEffect`、`projectionEffect`、`blur`、`brightness`、`contrast`、`saturation`、`grayscale`、`hueRotation`、`colorMultiply`、`colorInvert`、`blendMode`、`compositingGroup`、`drawingGroup`、`mask`、`overlay`(全部重载)、`background`(全部重载)、`clipShape`/`clipped`/`cornerRadius`、`border`、`shadow`、`opacity`、`zIndex`、`hidden`、`disabled`、`allowsHitTesting`、`contentShape`、`layoutPriority`、`fixedSize`、`aspectRatio`、`scaledToFit/Fill`、`idealSize`/`containerRelativeFrame`、`phaseAnimator`、`keyframeAnimator`、`contentTransition`、`transition`（含 `transition(_: T)` 泛型）、`animation`（value 重载）、`withAnimation`、`withTransaction`、`onGeometryChange`。
- 文本：`font`（含 `.system(_ style:)`/`.custom`/`.system(size:weight:design:)`）、`fontWeight`/`fontDesign`/`fontWidth`/`bold`/`italic`/`underline`/`strikethrough`/`kerning`/`tracking`/`lineSpacing`/`lineLimit`/`multilineTextAlignment(TextAlignment)`/`truncationMode`/`minimumScaleFactor`/`allowsTightening`/`textCase`/`textSelection`/`textInputAutocapitalization`/`autocorrectionDisabled`/`textContentType`/`monospaced`/`monospacedDigit`/`baselineOffset`/`flipsForRightToLeftLayoutDirection`/`writingToolsBehavior`/`typesettingLanguage`。
- 事件/手势：`onTapGesture`(count/coordinateSpace/location 重载)、`onLongPressGesture`、`onPressingChanged`、`gesture(_:including:)`、`highPriorityGesture`、`simultaneousGesture`、`onHover`、`onContinuousHover`、`focusable`、`focused`/`focusedSceneValue`/`focusedValue`、`onKeyPress`（KeyPress 类型）、`keyboardShortcut`、`onSubmit(of:_:)`（SubmitTriggers）、`submitLabel(SubmitLabel)`、`onChange(of:initial:_:)` 三组重载、`task(priority:_:)`/`task(id:priority:_:)`、`onReceive`、`onAppear`/`onDisappear`、`onDrop`/`dropDestination`/`onDrag`/`draggable`/`itemProvider`、`sensoryFeedback`、`handGestureShortcut`、`onScrollGeometryChange`/`onScrollPhaseChange`/`onScrollVisibilityChange`（macOS 现代）。
- 呈现：`sheet`（item/isPresented，Apple 签名）、`fullScreenCover`、`popover`(attachmentAnchor: PopoverAttachmentAnchor, arrowEdge)、`alert`（`Alert` 旧 API + 新 `alert(_:isPresented:presenting:actions:message:)`）、`confirmationDialog`（LocalizedStringKey + titleVisibility: Visibility）、`dialogIcon`/`dialogSeverity`/`dialogSuppressionToggle`、`inspector`、`presentationDetents`/`presentationDragIndicator`/`presentationBackground`/`presentationCornerRadius`/`presentationBackgroundInteraction`/`presentationContentInteraction`/`presentationCompactAdaptation`/`presentationSizing`/`presentationCaptured`、`interactiveDismissDisabled`、`introspect` 类无需。
- 导航：`navigationTitle`（String/LocalizedStringKey/Text）、`navigationSubtitle`、`navigationBarTitleDisplayMode`、`navigationDestination(for:)`/`isPresented:`/`item:`、`navigationSplitViewColumnWidth`、`navigationSplitViewStyle`、`navigationTransition`、`NavigationPath`（append<V: Hashable>/Codable/removeLast/==）、`NavigationStack(path:)`、`NavigationSplitView`、`TabView`（新 `Tab` builder）、`TabRole`/`TabPlacement`/`TabSection`/`tabViewStyle`/`tabItem`/`tabViewCustomization`。
- 列表/集合：`listStyle`（协议泛型）、`listRowInsets`/`listRowBackground`/`listRowSeparator`/`listRowSeparatorTint`/`listRowHoverEffect`/`listSectionSpacing`/`listSectionSeparator`/`listItemTint`/`listRowSelectionDisabled`/`selectionDisabled`/`alternatingRowBackgrounds`/`swipeActions`/`badge`（Int/String/Text/`badgeProminence`）、`contextMenu`（新 `contextMenu(forSelectionType:menu:primaryAction:)`）、`refreshable`、`scrollContentBackground`、`deleteDisabled`/`moveDisabled`、`onInsert`/`onDelete`/`onMove`（DynamicViewContent）。
- 滚动：`ScrollView` 新 init（`scrollTargetBehavior`、`scrollPosition`、`scrollTargetLayout`、`scrollDisabled`、`scrollIndicators`、`scrollDismissesKeyboard`、`scrollBounceBehavior`、`scrollClipDisabled`、`defaultScrollAnchor`、`scrollInputBehavior`、`scrollTransition`、`scrollTargetBehavior` 协议族 + `PagingScrollTargetBehavior`/`ViewAlignedScrollTargetBehavior`/`AnyScrollTargetBehavior`/`ScrollTarget`/`ScrollPosition`/`ScrollGeometry`/`ScrollPhase`、`ScrollViewReader`/`ScrollViewProxy`）。
- 工具栏/搜索：`toolbar`（`ToolbarItem`/`ToolbarItemGroup`/`ToolbarContentBuilder`/`ToolbarContent`/`ToolbarSpacer`/`ToolbarItemPlacement` 全常量 + `.accessoryBar`/`navigationBarLeading`/`topBarTrailing` 等）、`toolbar(removing:)`、`toolbarBackground`/`toolbarColorScheme`/`toolbarTitleDisplayMode`/`toolbarRole`/`toolbarLabelStyle`/`toolbarVisibility`/`toolbarItemHidden`、`searchable`（全部 Apple 重载：placement: SearchFieldPlacement、prompt: Text/LocalizedStringKey/String、isPresented、tokens、suggestions、scopes、searchPresentationToolbarBehavior）、`searchCompletion`/`searchSuggestions`/`searchScopes`/`searchPresentationToolbarBehavior`、`inspector`/`inspectorColumnWidth`、`statusBarHidden`（macOS 可忽略）、`persistentSystemOverlays`。
- 焦点/键盘：`focusEffectDisabled`、`focusScope`、`focusSection`、`defaultFocus`、`focusable`、`focusing`、`focused`、`FocusState` 泛型、`FocusInteractions`、`onKeyPress`（`KeyPress`/`KeyPress.Result`/`KeyPress.Phases`）、`keyboardShortcut(KeyEquivalent, modifiers:)`、`KeyboardShortcut`、`CommandGroupPlacement`。
- 无障碍：Apple 精确签名（`accessibilityLabel(Text/isEnabled:)`、`accessibilityValue`、`accessibilityHint`、`accessibilityIdentifier`、`accessibilityHidden`、`accessibilityElement(children:)`、`accessibilityAddTraits/RemoveTraits`、`accessibilityAction` 系列、`accessibilityAdjustableAction`、`accessibilityActivationPoint`、`accessibilityRotor`/`accessibilityRotorEntry`、`accessibilityLabeledPair`、`accessibilityLinkedGroup`、`accessibilitySortPriority`、`accessibilityRespondsToUserInteraction`、`accessibilityTextContentType`、`accessibilityCustomContent`、`accessibilityHeading`、`accessibilityChildren`、`accessibilityRepresentation`、`accessibilityShowsLargeContentViewer`、`accessibilityZoomAction`、`accessibilityScrollAction`、`accessibilityQuickAction`、`accessibilityDirectTouch`、`accessibilityFocused`、`accessibilityIgnoresInvertColors`、`accessibilityDragPoint/DropPoint`、`accessibilityInputLabels`、`accessibilityAttributedLabel` 等辅助类型 `AccessibilityTraits`/`AccessibilityActionKind`/`AccessibilityChildBehavior`/`AccessibilitySystemRotor`/`AccessibilityTextContentType`/`AccessibilityHeadingLevel`/`AccessibilityAdjustmentDirection`/`AccessibilityZoomGestureAction`/`AccessibilityFocusState`/`AccessibilityRotorEntry`/`AccessibilityTechnologies`/`AccessibilityCustomContentKey`）。
- 环境/样式修饰符：`colorScheme`、`preferredColorScheme`、`accentColor`/`tint`、`environment`/`environmentObject`、`environment(_: Observable)`、`defaultAppStorage`、`defaultFocus`、`controlSize`、`controlActiveState`、`buttonBorderShape`/`buttonRepeatBehavior`、`symbolRenderingMode`/`symbolVariant`/`symbolEffects`、`imageScale`、`labelsHidden`/`labelsVisibility`、`labelStyle`、`headerProminence`、`backgroundStyle`、`foregroundStyle`（S: ShapeStyle 泛型 + overload）、`backgroundProminence`、`textCase`、`dynamicTypeSize`/`allowedDynamicTypeSize`、`redacted(reason:)`/`unredacted`、`privacySensitive`、`invalidatableContent`、`allowsWindowActivationEvents`、`commands`/`commandsRemoved`/`commandsReplaced`、`windowStyle`/`windowToolbarStyle`/`windowResizability`/`defaultSize`/`windowMinimizeBehavior`/`windowResizeBehavior`/`windowIdealSize`/`windowLevel`/`windowPlacement`/`windowBackgroundDragBehavior`/`windowDismissBehavior`/`windowInteractionBehavior`/`windowManagerRole`/`windowFullScreenBehavior`、`handlesExternalEvents`、`defaultSize`、`onOpenURL`、`onContinueUserActivity`、`handlesExternalEvents`、`scenePhase`、`onChange(of: scenePhase)`。
- 文档：`FileDocument`/`ReferenceFileDocument`/`DocumentGroup`/`DocumentGroupLaunchScene`、`.fileImporter`/`.fileExporter`/`.fileMover`/`.fileDialog*`、`ShareLink`/`SharePreview`/`Transferable`。

### 3.5 阶段 E — 渲染/布局/运行时行为与门禁
- 新类型纳入 `swift/SwiftUI/`（或拆 `SwiftUIValue.swift`/`SwiftUIViewModifiers.swift`/`SwiftUIStyles.swift`/`SwiftUIDrawing.swift`，避免单文件膨胀；模块名仍 `SwiftUI` 且符号 mangle 不变）。
- `_ShapeView`/渲染器支持新 shape、gradient、graphics、material（模糊可作为合成器层的降级）。
- 为缺失类型/成员新增 Apple-SDK 客户端 `tests/abi/apple_clients/swiftui_surface.swift`（大量构造 + 使用成员，确保 undefined 符号全部被我们的 dylib 导出）；更新 `apple_symbol_gate.json`、`baseline.json`、`conformance.py`（把 SwiftUI 纳入对比——目前 conformance 未比较 SwiftUI，需加入 `SwiftUI`/`SwiftUICore` 表面并生成 baseline）。
- 真机布局 golden：在 macOS VM 运行小 probe 记录新 `@frozen` 类型的 `MemoryLayout`（Angle/EventModifiers/Transaction/ProjectionTransform/ColorMatrix/HierarchicalShapeStyle/AnyShapeStyle/RectangleCornerRadii/UnitCurve/Spring 等）并更新 `apple_layouts.json`。
- dual-run：`dual_swiftui` 扩展覆盖新 API 的构造/打印输出（Apple 与 darwulator 输出一致，不要求像素一致的部分用源码/结构输出对比）。
- 渲染测试：`tests/ui/` 增加 Path 布尔/trim/stroke、Gradient 新工厂、Shape 变换链、GraphicsContext fill/stroke/clip、Material 降级、Scroll/Tab/Toolbar/Search 渲染树检查。
- 验收：`p273_measure.py` 报告 missing 顶层类型 0（或仅剩 Apple 内部/visionOS 专属不可用类型）；present 类型成员覆盖 ≥95%；View 修饰符覆盖 ≥95%；全部 SwiftUI Apple 客户端 100% 符号解析；73/73+ 全绿；文档与提交。

---

## 4. P27.4 — 运行时 C++ ABI 与真实并发（为 Flutter/C++/现代异步铺路）

### 4.1 C++ ABI（复用 libc++，不重写）
- 引入 LLVM **libc++ + libc++abi + libunwind** 源码（锁定版本，匹配 macOS 26 SDK），用 Clang 交叉编译 `x86_64-apple-macos`，配置 `std::__1`、Darwin ABI 默认开关（校验 `std::string`/`vector`/`shared_ptr`/`function`/`exception` 布局与真机一致）。产物 `libc++.1.dylib`、`libc++abi.dylib` 由 loader 从系统路径解析（`/usr/lib/libc++.1.dylib`）。
- 自研薄层（Rust/C）：`__cxa_atexit`/`__cxa_thread_atexit`、`__cxa_guard_acquire/release`、`__cxa_throw` 与我们的 unwind 对接、`__gxx_personality_v0`、`__cxa_allocate_exception`/`__cxa_begin_catch`/`__cxa_end_catch`/`__cxa_rethrow`、`__dynamic_cast`、`typeinfo`/vtable 支持、`__cxa_pure_virtual`、`_Znwm`/`_Znam`/`_ZdlPv` 等分配符号映射到我们的 malloc、TLS 模型对接。
- 门禁：最小 C++ 程序（`std::string` SSO/长串、`std::vector`、`std::shared_ptr`、虚函数/RTTI/`dynamic_cast`、throw/catch 跨函数、`std::function`、`std::thread`）在 darwulator 上编译、链接、运行并与真机输出一致；Flutter 最小空 app 作为验收里程碑（引擎加载、Dart VM 可执行内存、平台通道）。

### 4.2 并发与调度
- 接入开源 **libdispatch**（或按其 ABI 实现）：主队列绑定窗口事件循环、全局队列线程池、QoS、dispatch source（timer/fd/signal/mach port）、group/semaphore/barrier、`DispatchWorkItem`。
- Swift Concurrency 执行器：MainActor ↔ 主 RunLoop、全局执行器 ↔ 线程池、`swift_task_enqueueGlobal`/`swift_task_enqueueGlobalWithDelay`、async main、Task/TaskGroup/AsyncStream 在真实线程上运行、`@MainActor` 隔离与 SwiftUI 更新循环。
- 真正 POSIX 线程/TLS/Futex：pthread create/join/mutex/cond/rwlock/once/keys、thread_local（含 ObjC `@autoreleasepool` 每线程）、信号处理、`os_unfair_lock`、`os_once`。
- 门禁：GCD + async/await + Combine 背压 + 定时器 + SwiftUI `onAppear`/`task`/`Animation` 多线程测试；并发压力与真机行为对比。

### 4.3 Foundation/网络/安全补齐
- `URLSession` 完整（data/download/upload、delegate、配置、cookie、缓存、重定向、背景会话可降级）、HTTP/2/TLS（复用 BoringSSL/nghttp2 或 OpenSSL）、`Network.framework` 基础（NWConnection/NWListener/NWPathMonitor）。
- `Security`/`Keychain`（SecItem 持久化到用户目录、SecKey/证书/Trust 评估、CryptoKit 壳）、`NSXPCConnection` 走我们 XPC 传输、`Process`/`NSTask`、`NSFileCoordinator`、`FileHandle`、`NSXMLParser`/`XMLDocument`、`NSKeyedArchiver` 完整、`NSRegularExpression`/`NSDataDetector`、`NSUserDefaults` 持久化、`NSNotificationCenter` 跨进程分布式通知、`NSUndoManager`。
- `AttributedString`/`FormatStyle`/`Predicate`/`LocalizedStringResource`/`String(localized:)` 与 ICU 对接。
- 门禁：Foundation 客户端（真实 macOS 与 darwulator 输出一致）；HTTPS 获取本地测试服务；Keychain 往返。

---

## 5. P27.5 — AppKit 深化（目标：普通 AppKit 应用可运行）

现状：AppKit conformance 7.0%（469 drifts），仅基础窗口/控件/菜单/表格/面板/文本。

- **事件与生命周期**：`NSApplication` run loop/事件队列/`nextEvent(matching:)`/`sendEvent`/修饰键/鼠标/键盘/滚轮/触控板手势/压力/`NSTrackingArea`/cursor rect/`NSResponder` 链/`NSMenu` 校验/主菜单/服务菜单/`applicationShouldTerminate`/`NSApplicationDelegate` 全回调/`NSApp.activate`/`NSRunningApplication`/`NSWorkspace` 通知。
- **窗口**：`NSWindow`/`NSWindowController`/`NSPanel`/`NSWindowTab`/`NSTitlebarAccessoryViewController`/`NSWindowToolbar`/`NSWindow.ToolbarStyle`/styleMask/level/collectionBehavior/动画/全屏/Stage Manager 简化/`NSWindowRestoration`/`NSWindowDelegate` 全方法/`NSScreen`/`NSBackingStore`。
- **视图与 Auto Layout**：`NSView` 全部成员（layer-backed、`wantsLayer`、`updateLayer`、`layout()`、`isFlipped`、`frame/bounds/convert`、`hitTest`、`mouse*/key*`、`menu(for:)`、`toolTip`、`NSTrackingArea`、`NSLayoutAnchor`/`NSLayoutConstraint`/`NSLayoutGuide`/`NSStackView`/`NSGrid`/`NSLayoutDimension`/优先级/`NSUserInterfaceLayoutDirection`）、`NSViewController`/presentation/`NSViewAnimator`/`NSView.safeArea`/`NSSplitViewController`/`NSTabViewController`/`NSPageController`/`NSCollectionView`（flow/layout/UICollectionView 式 diffable data source）/`NSTableView` 完整（view-based、cell-based 兼容、排序、拖放、编辑、行高、group row、outline）。
- **控件**：`NSButton`（样式/图片/标题/交替/复选/单选）、`NSTextField`/`NSSecureTextField`/`NSSearchField`/`NSComboBox`/`NSTokenField`、`NSTextView`+`NSTextStorage`/`NSLayoutManager`/`NSTextContainer`/TextKit 2（`NSTextLayoutManager`/`NSTextContentStorage`/`NSTextViewportLayoutController`）、`NSPopUpButton`/`NSMenu`/`NSMenuItem`、`NSSlider`/`NSStepper`/`NSDatePicker`/`NSColorWell`/`NSProgressIndicator`/`NSLevelIndicator`/`NSImageView`/`NSCollectionViewItem`/`NSTabView`/`NSBox`/`NSScrollView`/`NSClipView`/`NSToolbar`/`NSSegmentedControl`/`NSPathControl`/`NSBrowser`。
- **图形/文本**：`NSGraphicsContext`、`NSColor`（空间/语义色/动态色/`NSColorList`）、`NSColorSpace`、`NSGradient`、`NSShadow`、`NSImage`（表示/缓存/符号/动画）、`NSBitmapImageRep`、`NSBezierPath`、`NSFont`/`NSFontManager`/`NSFontDescriptor`/`NSFontCollection`、`NSParagraphStyle`/`NSAttributedString` 扩展、`NSTextAttachment`、`NSTextTable`、`NSImageRep`/`NSCustomImageRep`/`NSPDFImageRep`。
- **系统集成**：`NSOpenPanel`/`NSSavePanel`、`NSAlert`、`NSPrintOperation`/`NSPrintInfo`、`NSPasteboard`（类型/文件 URL/图片/RTF）、`NSDragging`/`NSDraggingSession`、`NSSharingService`、`NSUserNotification` 兼容、`NSStatusItem`/`NSStatusBar`、`NSTouchBar` 可 stub、`NSAccessibility`/`NSAccessibilityElement`/`NSAccessibilityProtocol`、`NSDocument`/`NSDocumentController`（自动保存/版本/恢复）、`NSFilePromiseProvider`、`NSSound`、`NSAppearance`（深色/浅色/动态）、`NSVisualEffectView`（合成器降级）、`NSOpenGLView` 排除。
- 与窗口服务器（`winsrv`）配合实现真实绘制、事件与合成；`NSHostingView`/`NSHostingController` 桥接 SwiftUI。
- 门禁：AppKit conformance ≥80%（drifts 清零主要 API）；新增 `appkit_surface.swift` Apple 客户端；3–5 个真实风格 AppKit 样例 app（文档编辑器、列表/表格、设置窗口、菜单栏 app）在 darwulator 上渲染并与真机比较结构/截图。

---

## 6. P27.6 — 图形/动画/媒体栈

### 6.1 CoreGraphics/CoreText/ImageIO/PDFKit
- CGContext CPU 光栅器完善（抗锯齿、裁剪、混合模式全 16 种、渐变、阴影、虚线、图像插值、离屏 bitmap/PDF context、colorspace、drawingGroup）。
- CoreText 排版：复用 HarfBuzz + FreeType + ICU；实现 `CTFont`/`CTFontCollection`/`CTFontDescriptor`/`CTLine`/`CTRun`/`CTFrame`/`CTFramesetter`/`CTTypesetter`/`CTParagraphStyle`/`CTAttributedString`、字形度量/基线/换行/断词/双向文本/竖排可不支持、字体回退（用开源字体映射 SF 字形替代，例如 Noto/Inter 近似度量，或内置度量表）。
- ImageIO：PNG/JPEG/WebP/HEIC/TIFF/GIF/ICO 编解码（libpng/libjpeg-turbo/libwebp/libheif），`CGImageSource`/`CGImageDestination`/`NSImage` 互操作；PDF 基础读写（可借 mupdf/pdfium 或自研子集）。

### 6.2 QuartzCore/CoreAnimation/CoreVideo
- `CALayer` 树、`CATransaction`、隐式动画、`CABasicAnimation`/`CAKeyframeAnimation`/`CASpringAnimation`/`CAAnimationGroup`/`CAGroup`/`CAMediaTimingFunction`、3D transform（`CATransform3D`、投影、子层坐标/锚点/zPosition）、mask/maskToBounds/cornerRadius/shadow/border/filters、`CAShapeLayer`/`CAGradientLayer`/`CATextLayer`/`CAEmitterLayer`/`CATiledLayer`/`CAReplicatorLayer`/`CAEAGLLayer` 可 stub、`CADisplayLink`/`CAAnimationDelegate`/`CALayerDelegate`。
- 与 `winsrv` 合成器对接（图层树 -> 合成/软件/GPU）；`CVDisplayLink`、`CVTimeStamp`、`CVPixelBuffer`/`CVPixelBufferPool`/`CVMetalTextureCache`、`IOSurface`（共享内存）。

### 6.3 Metal/MetalKit/MPS
- Metal 对象模型完整：`MTLDevice`/`MTLCommandQueue`/`MTLCommandBuffer`/`MTLRenderCommandEncoder`/`MTLComputeCommandEncoder`/`MTLBlitCommandEncoder`/`MTLBuffer`/`MTLTexture`/`MTLSamplerState`/`MTLRenderPipelineState`/`MTLComputePipelineState`/`MTLDepthStencilState`/`MTLArgumentEncoder`/`MTLHeap`/`MTLEvent`/`MTLSharedEvent`/`MTLResidencySet`、`MTLCommandBuffer` 提交与完成回调、资源同步。
- 后端：Vulkan（现有 lavapipe/vulkan_shims）与软件光栅双路径；GPU 可用时走 Vulkan。
- **MSL → SPIR-V/机器码**：上游 Clang/LLVM 加 Metal 前端（或采用已有开源方案如 Metal-Shading-Language 兼容子集），支持 `.metal` 编译、`MTLLibrary`/`MTLFunction` 加载、`MTLComputePipelineState`；`.metallib` 解析；不支持的高级特性（ray tracing、mesh shader）降级报错。
- MPS 常用算子（卷积、矩阵乘、归一化、图像处理）CPU fallback。

### 6.4 音频/视频/相机/屏幕
- `CoreAudio`/`AudioToolbox`/`AVFAudio`：音频队列/图/单元（可映射到 ALSA/PulseAudio/pipewire 或 easyos 声卡驱动）、`AVAudioEngine`/`AVAudioPlayer`/`AVAudioRecorder`/`AVAudioSession`、MIDI stub、音频编解码（FFmpeg）。
- `AVFoundation`：`AVPlayer`/`AVPlayerItem`/`AVAsset`/`AVURLAsset`/`AVAssetReader`/`AVAssetWriter`/`AVAssetExportSession`/`AVCaptureSession`/`AVCaptureDevice`/`AVCaptureVideoPreviewLayer`/`AVPlayerLayer`/`AVPlayerView`/`AVRoutePicker`、CMTime/CMTimeRange/CMFormatDescription/CMBlockBuffer/CMBufferQueue、`AVAudioSession`、`AVKit` 播放 UI。
- 视频解码（FFmpeg/libvpx/VideoToolbox 壳）、摄像头（V4L2）、麦克风、`ScreenCaptureKit`/`AVScreenCapture`（截屏/录制）、`CVDisplayLink`/`CADisplayLink` 帧同步、色彩管理（ICC/ColorSync）。

### 6.5 WebKit / JavaScriptCore
- 复用上游 WebKit（WPE/GTK 端口）或 JSC 作为引擎，自研 `WKWebView`/`WKWebViewConfiguration`/`WKUserContentController`/`WKScriptMessageHandler`/`WKNavigationDelegate`/`WKNavigation`/`WKBackForwardList`/`WKWebsiteDataStore`/`WKHTTPCookieStore`/`WKDownload`/`WKSnapshotConfiguration`/`WKPDFConfiguration`、JS 桥、进程模型（可用线程/进程隔离）、本地文件/CORS/ITP 简化、内容拦截器、`WKWebExtension`（现代）可分级。

### 6.6 数据/机器学习/其它
- `CoreData`（SQLite 持久化、对象图、NSManagedObject 动态子类/属性、`NSFetchRequest`/`NSPredicate`/`NSSortDescriptor`/关系/迁移/并发 `perform`/`viewContext`/`NSPersistentContainer`/`NSPersistentStoreDescription`）；`SwiftData`（`@Model`/`@Query`/`ModelContainer`/`ModelContext`/`ModelActor` 宏与运行时，基于 CoreData 或独立实现）。
- `CoreML`（ONNX/CPU/GPU 后端 + `.mlmodel`/`.mlpackage` 编译支持、`MLModel`/`MLMultiArray`/`VNCoreMLRequest`）；`Vision`（OpenCV 或自研基础 OCR/分类/检测/条形码）；`NaturalLanguage`（ICU + 规则）；`Speech`/`AVSpeechSynthesizer`（TTS 可接开源引擎，STT 可选）。
- `MapKit`（离线/瓦片 stub 或本地地图数据不现实，先 API 存在 + 简单占位）、`EventKit`/`Contacts`/`Photos`/`PhotosUI`（本地 SQLite/文件库 + 选择器 UI）、`StoreKit`/`CloudKit`/`GameKit`/`HealthKit`/`HomeKit`/`WeatherKit`/`AppIntents`：能本地模拟的本地实现，依赖 Apple 云/DRM 的提供可编译 stub 和清晰错误，不假装可用。
- `WidgetKit`（本地 widget 渲染 + 宿主）、`UserNotifications`（持久化、调度、通知中心 UI）、`OSLog`（统一日志/`Logger`/signpost）、`UniformTypeIdentifiers`（UTI 数据库）、`CryptoKit`（可复用 OpenSSL/ring 或自研）、`WatchConnectivity` 等可 stub。

### 6.7 门禁
- 每个框架：symbol gate 客户端 + conformance 表面 >=80%（核心 API）；行为测试与真机输出对比；截图 golden（颜色/布局/字体度量容差）。
- 媒体栈：本地生成的 PNG/JPEG/MP4/WAV/H.264 样本；Metal 三角形/计算 shader；WebKit 本地 HTML/JS 页面；CoreData/SwiftData CRUD 与迁移样本。

---

## 7. P27.7 — 系统服务/桌面集成（winsrv 之外的 OS 语义）

- **launchd 兼容启动器**：app bundle 启动（`Info.plist`、`CFBundle*`、LSMinimumSystemVersion）、`open`/URL scheme/文件关联、单实例/多实例、代理/后台服务（`SMAppService` 基础）、崩溃重启策略。
- **Apple Events**：`NSAppleEventManager`/`NSAppleEventDescriptor` 现代 `open`/`reopen`/`openFiles`/`openURLs`/`printDocuments`/`quit` 支持；Finder 打开文件与 URL。
- **窗口恢复/文档**：`NSWindowRestoration`、`NSDocument` 自动保存、最近文档、`NSUserActivity`/Handoff 可 stub、`NSDocumentController`。
- **输入法/文本服务**：输入法框架基础（`NSTextInputClient` 协议、`IMKInputController` 最小、候选窗）与常见键盘布局（美式/中文拼音可接开源输入法引擎如 librime 可选）、触控板手势、`NSCursor`/隐藏光标、`NSEvent` 压力。
- **权限/沙箱/签名**：TCC 授权数据库与弹窗（摄像头/麦克风/屏幕录制/文件目录/通讯录/日历/Automation）、`NSApplication` 权限 API、entitlement 解析与宽松校验、app sandbox 容器目录映射（若 app 启用则给可写容器并重定向）、Keychain 加密存储（本机 key）、`SecCode`/`SecStaticCode` 签名校验最小实现/宽松模式、Gatekeeper quarantine 忽略或提示、`NSAppTransportSecurity` 生效。
- **文件系统语义**：FSEvents（inotify 封装）、xattr、文件扩展属性/`NSFileManager` 完整、回收站（`NSFileManager.trashItem`）、`NSFilePromiseProvider`、文件锁/`NSFileCoordinator`、资源分支（forks）可忽略、Spotlight 元数据（简化索引）、iCloud 文件占位降级、Finder tags 可选。
- **系统数据库/偏好**：`NSUserDefaults` 持久化到 `~/Library/Preferences`、`CFPreferences`、应用容器目录布局（`~/Library/Application Support`、`Caches`、`Containers`）、`NSBundle` 资源定位、`.app` 结构。
- **打印/外设**：CUPS 打印队列（若 easyos 无 CUPS，可 PDF/文件打印）、扫描仪 stub、蓝牙（BlueZ）、游戏手柄、`IOKit` 常用电池/电源/显示/存储/网络/串口/`IOServiceGetMatchingServices` 基础、显示器管理。
- **崩溃/诊断**：signal/Swift/ObjC/C++ 异常处理、crash report 文本、`ReportCrash` 降级、`os_log` 落盘、`MetricKit` stub、内存压力通知、`NSProcessInfo` 完整。
- **资源与资产**：`Assets.car` 解析（CoreUI/AssetCatalog 格式）、`Assets.xcassets` 源码回退、`.xcstrings`/`.strings`/`.stringsdict` 本地化（ICU MessageFormat 兼容）、`Info.plist`/`PkgInfo`、`Assets` 图像/颜色/AppIcon、`.nib`/`.xib` 边界加载（现代 SwiftUI 少用，AppKit 仍需至少最小 nib 支持，或明确限定范围并在文档说明）。
- **SF Symbols/字体**：不能分发 SF Symbols/SF Pro；提供内置开源替代（Inter/Noto/Symbols 兼容映射）并暴露与真机相同的 API/度量尽量接近；文档标注字形差异。
- **门禁**：在 easyos QEMU 上启动完整 `.app` bundle（含菜单栏/Dock/窗口/输入/剪贴板/文件读写/URL 打开/权限弹窗）的桌面 E2E；`launchd`/Apple Events/文档恢复/输入法测试。

---

## 8. P27.8 — 工具链、宏与开发体验

- **宏插件**：实现 `SwiftUIMacros`（`#Preview`/`@Entry`/`#Previewable` 等）、`ObservationMacros`（`@Observable`/`@ObservationIgnored`/`@ObservationTracked`）、`FoundationMacros`（`@Predicate`/`#Predicate`、`@Expression`）、`SwiftDataMacros`（`@Model`/`@Query`/`@Relationship`/`@Attribute`/`@Transient`）、`AppIntentsMacros`、`CoreDataMacros`（如 `@FetchRequest` 是 SwiftUI 的）。
- 链接：真机 macOS 用系统库；darwulator 用同名实现（`LC_LOAD_DYLIB` 路径一致）；`-fuse-ld=lld`、`tbd` 解析、`-weak_framework`、`-framework` 别名、`@rpath`、embedded frameworks、App Extension 加载（现代 Share/Action/Widget extension 若支持，走 XPC/独立 bundle）。
- `swiftpackage`/`xcodebuild` 非目标；但需支持 SwiftPM 构建产物的 rpath/资源 bundle（`Bundle.module`）。
- 调试符号/dSYM/crash 符号化、`os_signpost`、Instruments 最小（可只做日志）。

---

## 9. P28 — 全量 L3 双向验证

- 真实 macOS VM 跑 20 个语料 app（Apple SDK 编译版）记录输出/截图 golden；`tests/oracle/run.sh` 切换为真 golden（≤1% 像素）。
- 反向：我们 SDK 编译的 Mach-O 在真实 macOS VM 运行（验证 ABI/符号/LC_*/ObjC sections/Swift 元数据）。
- 新增双向语料：SwiftUI 全量 API 样例、AppKit 样例、C++/libc++ 样例、媒体/WebKit/CoreData 样例。
- 门禁 `PHASE28_BIDIRECTIONAL_PASS`。

---

## 10. 阶段里程碑与顺序（建议）

| 阶段 | 内容 | 验收 |
|---|---|---|
| P27.3 A–C | SwiftUI 值类型/样式协议/State·Environment/App·Scene | `p273_measure` missing 大幅下降；新 client 符号 100%；73/73 |
| P27.3 D | View 修饰符 449 个 + Navigation/List/Scroll/Toolbar/Search/Focus/Accessibility | 修饰符覆盖 ≥95%；SwiftUI conformance 入库 |
| P27.3 E | 渲染/布局/双跑/真机 golden | SwiftUI 顶层类型缺失 0（排除内部类型）；dual-run 输出一致 |
| P27.4 | C++ ABI（libc++ 交叉编译 + shim）+ 真并发/GCD/Swift Concurrency + URLSession/Security | 最小 C++/Flutter 空 app；GCD/async 测试 |
| P27.5 | AppKit 深化 | conformance ≥80%；3–5 个 AppKit 样例 app |
| P27.6 | CG/CT/ImageIO → CA/CV → Metal/MPS → 音视频/相机 → WebKit → CoreData/SwiftData/CoreML 等 | 各框架 symbol gate + 行为/截图测试 |
| P27.7 | launchd/Apple Events/TCC/输入法/FSEvents/打印/资产 | easyos 桌面 E2E 完整 .app |
| P27.8 | 宏插件、扩展、调试/符号化 | 宏展开产物可编译运行 |
| P28 | 双向 L3 验证 | `PHASE28_BIDIRECTIONAL_PASS` |

**优先级建议**（有限时间内最大化“现代 app 能跑”）：
1. P27.3 SwiftUI → 2. P27.4 C++/并发/Foundation 网络安全 → 3. P27.5 AppKit → 4. P27.6 CoreGraphics/CoreText/CA/Metal → AVFoundation/WebKit → 5. P27.7 系统服务 → 6. CoreData/SwiftData/CoreML/Widget/AppIntents。

---

## 11. 风险与边界（需在文档中持续明确）

- **Apple 专有资产不可分发**：SF Symbols、SF Pro 字体、系统音效、Apple 云服务/DRM。以开源替代 + 清晰错误/降级处理。
- **像素级一致的边界**：字体度量、抗锯齿、颜色管理、系统控件绘制可通过 golden 容差验收，不承诺逐像素相同。
- **私有/未文档化 ABI**：仅以 `.swiftinterface`、`.tbd`、运行时类转储与真机探针为准；`@usableFromInline`/`package` 符号按需镜像，不凭空猜。
- **web/媒体/机器学习工作量大**：优先复用上游引擎并做 API 壳，避免自研解码器/JS 引擎。
- **easyos 侧内核/驱动**：seL4-align 迁移（P30 剩余）与 winsrv/输入/显示/音频/网络驱动需与框架里程碑并行推进；host 先验证行为，easyos 用 QEMU 桌面 E2E 收口。
- **不承诺**：老式开发方式（Carbon/32 位/ObjC GC/OpenGL/QTKit/Java）、Rosetta/arm64、内核扩展、Apple 云端与支付/DRM、Apple 硬件专有功能（Touch Bar、TrueDepth、Neural Engine 硬件、AirDrop/Continuity 等）。
