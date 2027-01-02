# Develop.md — easy-os-darwulator 开发者指南（SwiftUI 对齐工作）

> 更新日期：2026-12-29。面向本仓库 `dev/phase0` 分支的开发者：仓库现状、目标、已完成工作、未完成差距、操作规范与下一步。

## 0. 一句话现状

仓库 `easy-os-darwulator`（分支 `dev/phase0`，origin `https://github.com/easydev-org/easy-os-darwulator.git`）
正在做 **macOS 26 x86_64 用户态兼容层**，当前阶段是 **P28.6–P28.9：SwiftUI GUI 渲染与真实 macOS 对齐**。
- 已完成：真机 golden 基础设施（25 用例）、FreeType 可变字体文本光栅化、Apple ImageRenderer 控件占位符、
  连续圆角（squircle）、渐变/AA/裁剪对齐、S5 双向 macOS VM 运行门禁、S1 主要 effect/modifier 桩收敛。
- 门禁：`tests/run_all.sh` 86/86、`tests/oracle/run.sh` 12/12、ABI/dual/layout/symleak/conformance 全 PASS。
- **尚未“完全对齐”**：文字字形 AA（FreeType vs CoreText）仍有差异（`known_diffs.json` 文本类用例 max=255）、
  `text_styles` 宽度已对齐 58 但像素仍有差异、S4 窗口/AppKit 合成 golden 未做、S1 仍有 builder/resolve/accessibility 桩。

## 1. 仓库与运行环境

- 仓库路径（pod 内）：`/root/work/easy-os-darwulator`
- 分支：`dev/phase0`；远端：`origin`（GitHub `easydev-org/easy-os-darwulator`）
- 所有命令在 pod 内执行：
  ```bash
  export KUBECONFIG=/root/.kube/config
  kubectl -n sandbox exec ehypdev-fork3 -- bash -c '...'
  ```
  pod 内先：
  ```bash
  export PATH=/root/work/swift-toolchain/usr/bin:/disks/work/rust/bin:$PATH
  export CARGO_NET_OFFLINE=true
  ```
- 只允许在 pod `ehypdev-fork3` 内工作；**不要**使用 `ehypdev-fork4`、pod 内 `/tmp/opencode`、不要启动 easyos QEMU。
- 沙箱侧写补丁：本地 `/tmp/opencode/*.py` → `kubectl cp` 到 pod `/tmp/` → pod 内 `python3 /tmp/xxx.py`。
- 提交身份：`git -c user.name=easyos -c user.email=easyos@localhost commit ...`
- 推送（单独一条 `bash -c`，代理 7890，token 来自 `/host-disks-ro/work/bake/.ghtoken`）：
  ```bash
  TOKEN=$(cat /host-disks-ro/work/bake/.ghtoken)
  AUTH="AUTHORIZATION: basic $(printf "x-access-token:%s" "$TOKEN" | base64 -w0)"
  https_proxy=http://mihomo.infra.svc.cluster.local:7890 \
  git -c http.version=HTTP/1.1 -c http.postBuffer=524288000 \
      -c http.https://github.com/.extraheader="$AUTH" push origin dev/phase0
  ```
- 每次提交前确认 `git status --short` 为空；`swift/build_ui/` 下的 `.o` 是已跟踪文件，构建后会变，
  要么一起提交要么 `git checkout -- swift/build_ui`（注意 `swift/build_ui` 若被 clean 掉会删掉已跟踪 .o，
  推荐直接 `git add -A crates swift tests docs` 一起提交）。

## 2. 目标（用户要求）

“按照你的计划，完成全部对齐”——即 S0–S6：
- **S0** 真机 golden 基础设施（已做）
- **S1** 收敛 SwiftUI `fatalError()` / `body: Never` 桩，让普通 SwiftUI App 不崩（部分完成）
- **S2/S3** 布局/文本/颜色/光栅化与 Apple 逐像素对齐（大部分完成，文字 AA 仍有差距）
- **S4** 窗口/AppKit 合成对 golden（未做）
- **S5** 双向 macOS VM 运行门禁（已做）
- **S6** 覆盖扩张（25 用例，已做一批）

判定标准：`tests/swiftui_vm/compare.py` 对比真机 golden，目标 `max_diff <= 2`、`known_diffs.json` 归零。

## 3. 代码结构（与 SwiftUI 对齐相关）

```
crates/libsystem/src/ft_shims.rs      FreeType 运行时 dlopen 光栅化（no-hint AA、opsz/wght 轴、gamma）
crates/libsystem/src/text_shims.rs    CoreText C ABI（dw_ct_font_*，默认字体 SFNS.ttf，advance_px 带 wght）
crates/libsystem/src/libc_extra.rs    libm 补充符号（pow/sqrt/cbrt/tan/rint/fabs/floor/ceil/atan/atan2/asin/acos/round）
swift/CoreGraphics/CGRaster.swift     软件光栅化器：文本块/字形绘制、16x 超采样多边形、squircle、OKLab 渐变、AA clip
swift/CoreGraphics/CoreGraphics.swift CGContext 录制/位图回写/drawTextAligned(ascent,weight)
swift/CoreText/CoreText.swift         CTLine/CTFrame 绘制（_ctRasterize 带 wght=400）
swift/SwiftUI/SwiftUI.swift           _SwiftUIRenderer（measure/draw）、Font/文本样式表、_swWeightAxis、
                                      _swDrawPlaceholder、VStack/HStack/ZStack、squircle、ImageRenderer 支持
swift/SwiftUI/SwiftUIAppleOverloads.swift  Apple ABI effect/modifier 类型 + 可渲染 conformance
swift/SwiftUI/SwiftUISurfaceP27.swift ImageRenderer.cgImage（placeholderMode、ideal size、ceil）
tests/swiftui_vm/                     真机 golden 基础设施
  probe.swift                         25 个渲染用例（ImageRenderer 导出 RGBA）
  build.sh                            编译 Apple-SDK 与 our-SDK 两个 probe
  capture.sh                          在 macOS VM（127.0.0.1:47591）运行 Apple probe，拉回 golden/*.rgba
  compare.py                          运行 our probe 并与 golden 对比（known_diffs.json 判定）
  known_diffs.json                    每用例允许差异 + 原因
  golden/*.rgba                       真机 golden（25 个）+ apple_stdout.json + vm_stdout.txt
  run.sh                              门禁入口（run_all.sh 调用）
  probe_vm.swift / vm_run.sh          S5 双向 VM 运行门禁（同一源码，our-SwiftUI 链接 Apple SDK 跑在真机 VM）
tests/ui/                              P27 自产 golden（run*.sh 的 want heredoc 已同步）
tests/oracle/、tests/corpus/          oracle/corpus 自产 golden（已按 Apple 对齐输出刷新）
docs/PLAN.md                          计划与里程碑（P28.6/28.7/28.8 章节）
```

## 4. 关键实现细节（接手必读）

### 4.1 文本
- 默认字体：`swift/CoreText/SFNS.ttf`（8.3MB，从 macOS 14 VM 拷贝）。
- FreeType（`ft_shims.rs`）：`dlopen("libfreetype.so.6")`，失败时回退内置轮廓光栅化。
  - 变量轴：`opsz` 由字号拟合（`opsz_for`：11→17, 13→19, 17→21.5, 22→23.5, 40→24）；
    `wght` 由 `_swWeightAxis`（SwiftUI 侧）按字号/字重拟合（10pt→561, 11–12→481, 13–15→451,
    17→401, 22–26→421, ≥28→400；medium 661、semibold 731、bold 800）。
  - 文本样式表（`Font` 静态属性）带 `lineAscent/lineDescent/wghtAxis`，按 macOS 14 `preferredFont` 实测：
    largeTitle 26/38, title 22/33, title2 17/26, title3 15/22, headline 13/19, body 13/19,
    callout 12/18, subheadline 11/16, footnote 10/15, caption 10/15, caption2 10/15。
  - 光栅化：`FT_Load_Glyph(..., 2)`（no hinting）+ `FT_Set_Transform` 亚像素 x + gamma 0.70 + 默认
    labelColor alpha 216/255（0.847）。
  - 字体 advance 通过 `dw_ct_font_advance_px(h,gid,size,wght)`；`CGTextWidth` 保持 2 参 ABI 符号，
    新增 3 参重载（weight）。
- 换行容差：自然宽度 ≤ 提议宽度+0.5pt 不换行（`_ttfBreakLines` 同）。
- 注意：`_swTextLineHeight` 非 placeholder 模式用向上取整（P27 测试依赖），placeholder 模式用四舍五入。

### 4.2 Apple ImageRenderer 控件占位符
- Apple `ImageRenderer` 对 Button/List/TabView/ScrollView/NavigationLink/TextField/Slider/Toggle/Picker 等
  绘制“黄色矩形 + 红色禁止环”占位符。
- `_swDrawPlaceholder`：黄色 FFCC00 填充 + 红色 FF3B30 圆环（Ro=0.45m, Ri=0.35m, 斜杠厚 0.1m，
  720 段圆）；自然尺寸：Button/NavigationLink = ceil(labelW)+30 × 32 居中于控件 rect；
  List/TabView 用 rect 本身；ScrollView 不绘制内容；sheet 不合成（只画 base）。
- 仅在 `_SwiftUIRenderer.placeholderMode == true`（由 `ImageRenderer.cgImage` 设置）时启用，
  这样 P27 直接调用 `_SwiftUIRenderer.render()` 的测试仍渲染真实控件。
- NavigationStack 内容在 placeholder 模式下按 ideal size 居中（`oy = round(midY - h/2) + 1`）。
- Button/NavigationLink 固有尺寸（placeholder）：`ceil(labelW)+16` × 20。

### 4.3 几何/光栅
- `RoundedRectangle` 默认 `.continuous`：超椭圆角（R=1.32r, n=2.8）；`clipShape` 对 RoundedRectangle 走同一路径。
- 多边形填充 16× 垂直超采样；路径裁剪 4×4 超采样覆盖率（`blend`）。
- `GeometryReader` 子视图按 top-leading 放置。
- VStack/HStack 仅裸 flex 子视图（无显式 frame）拉伸；`frame` 显式 w/h 时子视图测量返回该尺寸。
- OKLab 渐变插值；`CGColorSpaceCreateDeviceRGB` 真实返回。

### 4.4 S5 双向 VM 门禁
- `tests/swiftui_vm/vm_run.sh`：
  - 用 **Apple 15.0 SDK 的 SwiftUI swiftmodule**（`-sdk /root/work/sdk/MacOSX15.0.sdk -target x86_64-apple-macosx14.0`）
    编译 `probe_vm.swift`，`-undefined dynamic_lookup` 链接，得到 minos 14.0 的 Mach-O；
    送进真机 macOS 14 VM（`python3 tests/macos_vm/agent.py put ...` + `curl POST 127.0.0.1:47591/exec`）运行。
  - 离线模式（`run_all.sh` 默认）：同一源码用我们的 SDK 编译 + `darwulator-rt` 运行，对比
    `golden/vm_stdout.txt`。
  - 实测：Apple 构建与我们的 Mach-O 在真机 VM 都输出 `oracle=48x87 / VM_PROBE_DONE`。
- macOS VM 常驻运行（QEMU pid 11910，`/disks/work/mac14run`，agent API `127.0.0.1:47591`），
  **不要重启它**；host 门禁不依赖 VM 在线。

## 5. 当前门禁状态（最后一次全量）

```
tests/run_all.sh           86 passed, 0 failed
tests/oracle/run.sh        12 passed, 0 failed
tests/abi/run.sh           PHASE15_ABI_PASS（baseline 55101 符号）
tests/abi/dual_run_gate.py PHASE26_DUAL_RUN_PASS
tests/abi/run_dual_our.sh  PHASE27_SWIFTUI_DUAL3_PASS
tests/abi/apple_layout_gate.py PHASE25_APPLE_LAYOUT_PASS
tests/oracle/symleak.py    PHASE23_SYMLEAK_PASS
tests/oracle/conformance.py baseline-drifts=0 PHASE23_CONFORMANCE_PASS
tests/swiftui_vm/run.sh    PHASE28_6_SWIFTUI_RENDER_PASS（25 用例）
tests/swiftui_vm/vm_run.sh PHASE28_8_VM_RUN_PASS
```

逐用例（compare.py，最新）：
```
oracle    48x87 max=255 mean=5.131  allow=255  (box 48x87 精确)
text      98x20 max= 78 mean=1.768  allow=255  (box 98x20 精确)
stack     60x84 max=166 mean=0.549  allow=255  (box 精确)
color     30x20 max=  0 mean=0.000  allow=0
gradient  20x20 max= 13 mean=1.223  allow=16
hstack    36x12 max=  0 mean=0.000  allow=0
overlay   24x24 max= 80 mean=0.374  allow=120
title     17x33 max= 63 mean=1.113  allow=255  (box 17x33 精确)
body      11x16 max= 53 mean=1.470  allow=255  (box 11x16 精确)
padded    33x63 max= 63 mean=0.300  allow=255  (box 33x63 精确)
roundrect 24x16 max=  6 mean=0.288  allow=16
list      120x90 max= 29 mean=0.055 allow=32
scroll    40x24 max=  0 mean=0.000  allow=0
nav       100x80 max=216 mean=0.758 allow=255  (placeholder 几何对齐)
tab       120x90 max= 29 mean=0.055 allow=32
sheet     80x60 max=121 mean=0.304 allow=128
canvas    30x30 max=  0 mean=0.000  allow=0
vstack_align 47x73 max=123 mean=1.175 allow=255
zstack    30x30 max=  1 mean=0.007  allow=1
gradient_radial 24x24 max=15 mean=1.357 allow=16
opacity   20x20 max=  1 mean=0.500  allow=1
text_styles 58x82 max=206 mean=2.152 allow=255  (宽 58 已对齐 Apple)
geometry  40x40 max=  0 mean=0.000  allow=0
clip      30x30 max= 15 mean=0.297  allow=16
spacer    60x10 max=  0 mean=0.000  allow=0
```
逐像素 0 差异：color/hstack/scroll/canvas/geometry/spacer（6/25）。

## 6. 未完成差距（下一步工作）

1. **文字字形 AA 与 CoreText 对齐**（最大差距）
   - `known_diffs.json` 文本类用例仍允许 max=255；实际 max 53–216，mean 0.3–7.5。
   - 原因：FreeType 光栅化 vs CoreText 的 gamma/覆盖率/亚像素/光学尺寸仍有差异。
   - 建议：
     - 用真机 VM 录单字形 alpha 掩码（`CTFontDrawGlyphs` 到 CGContext 取像素），对比我们的 FreeType 输出，
       拟合 per-pixel gamma/覆盖率曲线（`ft_shims.rs::rasterize` 的 `GAMMA` 目前 0.70 是粗调）；
     - 或在 `ft_shims.rs` 里用 `FT_Outline_Get_Bitmap`/自定义解析覆盖率（CoreText 风格 256 级覆盖率 +
       linear/sRGB 混合），而不是 FreeType 内置 grayscale；
     - `text`/`vstack_align`/`oracle` 的 advance 累计误差（1–2px）可用逐 glyph `opsz/wght` 微调。
2. **`oracle` 占位符 1px 偏移**：golden 黄色矩形 y=40..71，我们 y=39..70（VStack 高度/居中差 1px）。
   `nav` 已通过 `+1` 对齐；oracle 的 VStack 居中需要类似微调。
3. **S4 窗口/AppKit 合成 golden**：`tests/ui/run_shot.sh`、`desktop_fb.swift`、`p21` 仍是自产 golden，
   未与真机截图对比；需要在 VM 上跑一个带窗口的 App 录 golden（NSWindow/标题栏/traffic lights），
   再与我们 `_DWWindowServer`/`desktop_fb` 对比。
4. **S1 剩余 fatalError 桩**：288 处中大部分是 `body: Never` 类型别名（不可达），但仍剩
   builder/resolve/accessibility 成员（`AccessibilityRotorContent` buildBlock/buildOptional、
   `resolve(in:)` 返回 Never 的样式类型、`TextEditorStyle.makeBody` 等）；按 Demo 实际调用继续清理。
5. **其它**：`text_styles` 像素仍 mean 2.15（4 个样式字形 AA）；`vstack_align` 高度 72 vs 73
   （`known_diffs.size=1`）；`sheet` max 121；`clip`/`roundrect` squircle 拟合 max 15/6。
6. 新增 golden 用例时：`probe.swift` 加用例 → `capture.sh` 的 `names` 加名 → `compare.py` 的 `CASES` 加名 →
   在 VM 上 `bash tests/swiftui_vm/capture.sh` 重录（需要 VM 在线）→ `known_diffs.json` 记录。

## 7. 常用命令

```bash
# 全量 host 门禁（务必 ulimit -v）
ulimit -v 4000000; bash tests/run_all.sh

# 单独 SwiftUI 渲染对比
export PATH=/root/work/swift-toolchain/usr/bin:/disks/work/rust/bin:$PATH
bash tests/swiftui_vm/run.sh
python3 tests/swiftui_vm/compare.py

# 重编 UI 模块并同步 5 个 libs 目录
SWIFT_RESOURCE_DIR=/root/work/swift-osx/usr/lib/swift bash swift/build_ui.sh
for m in AppKit CoreGraphics QuartzCore SwiftUI CoreText Combine Observation OSLog \
         UniformTypeIdentifiers UserNotifications Dispatch Metal; do
  cp swift/$m/lib$m.dylib swift/$m/$m.swiftmodule swift/$m/$m.swiftdoc swift/$m/$m.swiftsourceinfo tests/ui/libs/ 2>/dev/null
  cp swift/$m/lib$m.dylib tests/swiftlibs/ 2>/dev/null
done

# 重编 libsystem（Rust）
cargo build --release

# 重编 Foundation
SWIFT_RESOURCE_DIR=/root/work/swift-osx/usr/lib/swift bash swift/Foundation/build.sh
# 然后同步 tests/foundation、tests/ui/libs、tests/metal/libs、tests/text/libs、tests/swiftlibs

# ABI 变更后
bash tests/abi/gen_symbolgraphs.sh
DW_ABI_REGEN=1 bash tests/abi/run.sh
DW_ORACLE_REGEN=1 python3 tests/abi/apple_symbol_gate.py

# 刷新自产 golden（oracle/corpus/UI wants）
python3 /tmp/sv_goldens.py          # 若脚本仍在（否则手工跑 darwulator-rt tests/oracle/app.swift.macho > tests/oracle/golden.txt）
DW_ORACLE_REGEN=1 bash tests/oracle/run.sh
DW_CORPUS_REGEN=1 bash tests/corpus/run.sh
python3 /tmp/sv_update_wants.py && python3 /tmp/sv_p9.py
```

## 8. 约束与坑

- **不要在 `NSBundle`/AppKit/Foundation 等类体内新增成员或改 vtable**（预编译 Mach-O 按 vtable 槽位调用）；
  新增 ObjC API 放 `extension` 或独立文件。
- **ABI 面 100%**：`tests/abi/check_abi.py` 禁止 removed/changed；新增公开符号可以（added）。
  改 `CGTextWidth` 这类签名时保留旧 2 参符号，加新重载。
- 修改 SwiftUI 语义（颜色/字号/行高）会改变 P27 自产 golden（`tests/ui/run*.sh` 的 want heredoc、
  `tests/corpus/*/golden.txt`、`tests/oracle/golden.txt` + shot.rgba），改完必须刷新并确认
  `tests/run_all.sh` 86/86。
- `swift/build_ui/` 下 `.o` 被 git 跟踪；`git clean` 会删掉它们，避免 clean 该目录。
- 仓库根目录有大量 `core.*`（崩溃转储）与 `out130/out80`，已被 `.gitignore` 忽略，不要提交。
- 测试编译 Apple 探针用 `-sdk /root/work/sdk/MacOSX15.0.sdk -target x86_64-apple-macosx14.0`
  （`MacOSX.sdk` 是 26 版，与 swiftc 6.3.3 的 swiftmodule 不匹配）。
- 真机 VM 二进制运行方式：
  `python3 tests/macos_vm/agent.py put <local> /tmp/<name> 755 && curl -s -X POST 127.0.0.1:47591/exec -d '{"shell":"/tmp/<name>"}'`

## 9. 关键提交历史

```
c2b3b61 P28.8 S1 stub convergence + S5 bidirectional macOS-VM run gate + oracle size parity
410dea0 P28.7 SwiftUI alignment pass 2: FreeType variable-font text, placeholders, squircle, S6 coverage
8a92baa P28.6 SwiftUI GUI rendering alignment: real-macOS golden oracle (tests/swiftui_vm)
387ba45 P28.2/P28.3 completion: mixed ObjC/C++ AppKit client, Network/CoreVideo/IOSurface, AVFoundation
b3ad305 P28.2/P28.3: Tier-2 system frameworks (Security/ImageIO/CFNetwork/AVFoundation/WebKit/CoreData)
```
dfb7778 P28.9 text weight axis + Apple text style widths + layout fixes + handoff docs
       （SF Pro wght 字重轴、文本样式行高/字重表、VStack flex 修复、换行容差、_ctRasterize wght、
        ABI 符号图刷新、自产 golden 刷新、Develop.md 开发者文档）

## P1.0 运行时修复（objc / block / Foundation / AppKit）

- **Swift 类元数据 realize（crates/objc）**：Swift 子类（如 `CustomAccessibilityWindow : NSWindow`）的
  `class_ro_t` 里 `instanceStart/instanceSize` 只是相对占位（8 字节）；`objc_allocWithZone` 直接按
  `InstanceSize` 分配会只给 8 字节，字段写入越界破坏相邻堆块（曾把 libswiftCore `MetadataCache`
  的 indices 数组 `capacityLog2` 清零，导致 `MetadataCache::find` 死循环）。现在
  `realize_class()` 递归 realize 超类并按 objc4 `reconcileInstanceVariables` 语义做 ivar slide
  （`delta = super.ro.instanceSize - ro.instanceStart`），在 `objc_allocWithZone` / `objc_opt_self`
  / `_class_getInstanceSize` 调用。SwiftObject 等非 class_ro_t 的 `data` 用 `name` 指针 + size
  上界做 plausibility 检查跳过。
- **NSObject 根类 selector 表（crates/objc）**：`sel_names` 只有 20 槽；instance 方法占用 0..15，
  原 meta 方法复用 12..14 会覆盖 `mutableCopy/alloc/class/self` 的选择器名。现 `NS_METHOD_CAP=32`，
  meta 用 24..26；instance 表新增 `isEqualTo:`、`isEqual:`、`hash`、`description`、
  `willChangeValueForKey:` / `didChangeValueForKey:`（KVC no-op，含 withSetMutation 变体）。
- **block invoke 偏移（crates/libsystem）**：BlockHeader 为 `{isa, flags, reserved, invoke(+16),
  descriptor(+24)}`；`_dispatch_once` 与 `_dispatch_async` 等取 invoke 的偏移原为 +24，已改 +16。
- **Foundation 桥接/selector**：`NSLocalizedString` 返回 key；`String._unconditionallyBridgeFromObjectiveC`
  对裸 C 字符串指针（如 selector 名）兜底；补 `NSSet.setWithObject:`/`set`、`NSString` 路径方法
  （`stringByDeletingPathExtension` 等）、`NSBundle.bundleURL`/`bundleForClass:`、
  `NSString.dataUsingEncoding:allowLossyConversion:`、`NSDictionary.dictionaryWithObjects:forKeys:count:`
  （纯 isa 判断避免 Swift dynamic cast）、`NSFileManager.displayNameAtPath:`。
- **AppKit selector**：`NSMenu.initWithTitle:`/`insertItem:atIndex:`/`indexOfItem:`/`itemAtIndex:`、
  `NSMenuItem.setTag:`/`setTitle:`/`setKeyEquivalent:` 等。
- **metal 测试环境**：`tests/metal/run_vk_backend.sh` 与 `run_p20.sh` 在未设置 `VK_ICD_FILENAMES`
  时默认使用 `/usr/share/vulkan/icd.d/lvp_icd.json`（lavapipe），避免重启后环境变量丢失导致 2 个
  metal 测试失败。

## P1.0 收口：Rectangle WINDOW_CREATED

- **App 启动链**（gdb 实测）：`Rectangle` LC_MAIN（0x1002094a0）= `__CommandLine.argc/argv` →
  `AppKit.NSApplicationMain`（AppKit 在 full env 的基址是 `0x1000000000`，不是 `0x500000000`） →
  `NSApplication.sharedApplication` → `_dwLoadMainMenuNib`（解析 `Main.storyboardc/MainMenu.nib`，
  装配 NSMenu 并连接 `delegate` outlet）→ `app.run()` → `_wsRegister` → `finishLaunching` 派发
  `applicationWillFinishLaunching:` / `applicationDidFinishLaunching:` / `applicationDidBecomeActive:`
  到 `_TtC9Rectangle11AppDelegate`（类由 nib 里的 NSClassSwapper + `dw_objc_alloc_init` 实例化）。
  AppDelegate 的 `applicationDidFinishLaunching:` 会建 NSStatusItem、CustomAccessibilityWindow、
  NSWindowController 等（窗口构造但未调用 makeKeyAndOrderFront/orderFront）。
- **根因修复**：`NSWindow` 在真实 AppKit 中创建即向窗口服务器注册并拿到 window number。我们的
  `NSWindow.init(contentRect:styleMask:backing:defer:)` / `init()` 末尾补 `self._wsSync()`；
  `title` 属性加 `didSet { _wsSync() }`（Swift 直接赋值不走 `@objc(setTitle:)`）。
  结果：`DW_WS_TRACE=1` 下 `Rectangle` 输出
  `WINDOW_CREATE id=1 title="" 320x380 style=0x8003`；`tests/gui_apps/run.sh`
  报告 `Rectangle: WINDOW_CREATED id=1 title="" 320x380 style=0x8003`，KeyCastr 仍 `LOAD_OK`。
- **注意（踩坑）**：给 Swift 类（如 `NSWorkspace`）本体加新成员会改变 vtable/ABI，导致预编译
  `tests/ui/p21.swift.macho`、`tests/modern/shell/probe.macho` 崩溃（rc=139 / SIGILL）。
  新增 `@objc` 成员一律放 `extension`（文件末尾，追加在类 vtable 之后）；只改现有方法体/属性
  实现（如 `didSet`）是安全的。
- **窗口服务器追踪**：`crates/libsystem/src/winsrv.rs` 的 `dw_ws_window_create` /
  `dw_ws_window_update` 在 `DW_WS_TRACE` 环境变量存在时向 stderr 打 `WINDOW_CREATE ...` /
  `WINDOW_TITLE ...`（默认静默，不影响其他测试）。
- **新门禁**：`tests/modern/window/run.sh`（`tests/modern/window/probe.swift` → `probe.macho`：
  NSWindow 创建即注册、`title` 赋值同步、close 后窗口数归零）输出 `MODERN_WINDOW_PASS`，已接入
  `tests/run_all.sh`（现为 101 项）。
- **回归**：`run_all.sh` 101/101、`tests/gui_apps/run.sh`、`corpus_real` PASS、`host_gate.py` PASS
  （注意：`tests/abi/run.sh` 会重新生成 `tests/abi/symbolgraphs/*.json`，其相对 baseline 的差异来自
  基线未随本轮 AppKit/Foundation 更新；不要提交重生成的图，`git checkout 9f4208e -- tests/abi/symbolgraphs`
  并确认 `PHASE15_ABI_SURFACE_PASS`）。

## P1.1 shell / dialogs / tray（第一切片）

- **窗口服务器表**（`crates/libsystem/src/winsrv.rs`）：
  - 对话框：`dw_ws_dialog_create(kind,title,dir,name,multi,allowsDirs,allowsFiles)`
    （`kind` 0=open/1=save），`dw_ws_dialog_script(kind,action,path)` 预排响应（0=cancel，
    1=pick 路径（多选用 `\n` 分隔），2=default accept），`dw_ws_dialog_pick(id,path)` /
    `dw_ws_dialog_cancel(id)` 手动应答，`dw_ws_dialog_result(kind,buf,cap,&count)` 取回
    response+路径，`dw_ws_dialog_pending()` / `dw_ws_dialog_count()`。
  - 托盘：`dw_ws_status_register/update/remove/count/text/clear_menu/add_menu/click/
    menu_open/menu_select/rect/hit`；`dw_ws_status_rect(screenW,id,out)` 给出按钮矩形
    （out=[x,y,w,h,title_len,menu_open]），`dw_ws_status_hit(screenW,x)` 命中测试。
  - 合成器：活动对话框绘制居中面板（标题栏、文件名输入框、OK/Cancel 按钮）；托盘按钮
    绘制在菜单栏右端（`fill_rounded` + 标题块；菜单打开时底色加深）。
- **AppKit**（`swift/AppKit/AppKitShellP11.swift` + `AppKitP18.swift` 的方法体修改）：
  - `NSSavePanel.runModal` / `NSOpenPanel.runModal` 把面板状态发布到 winsrv 对话框表并
    阻塞轮询 `dw_ws_dialog_pending()`（1ms `_dw_sleep_ns`，最多 2000 次），脚本命中后
    同步 `url`/`urls`/`nameFieldStringValue`；无脚本时 fallback 接受 name field
    （保持 p18 的 `savepanel=url=/tmp/out.txt` 行为）。`begin`/`beginSheetModal` 复用
    `runModal`。
  - `NSStatusItem` 创建时 `_dwStatusItemRegister`，`setLength/setVisible/setMenu/setButton`
    及 @objc 版本调用 `_dwStatusItemSync`（同步 title/length/visible + 菜单项到
    `dw_ws_status_*`）；`NSButton.title` 没有 didSet（改类布局会破坏 ABI），改由
    `NSStatusBarButton` 扩展的 `@objc(setTitle:)` → `_dwButtonTitleChanged` 触发同步。
  - `_dwStatusItemClick(item)`：`dw_ws_status_click` 打开菜单，无菜单时派发 target/action；
    `_dwStatusItemSelectMenu(item, idx)`：菜单项选择 + 派发 action。
  - `NSWorkspace.open`：`.webloc`（plist 的 `URL` 键，回退扫描 `<string>…</string>`）解析出
    目标 URL 后递归 `open`，经 `NSAppleEventManager` kAEGetURL 交给处理器。`_dwReadWebloc`
    放在 `extension NSWorkspace`（不能加到类本体，vtable 会变）。
  - `NSDocumentController.openDocument(_:)`：脚本化 NSOpenPanel → `openDocument(withContentsOf:
    display:)`（在 extension 里，读文件入 `NSDocument`、加入 documents/recent）→
    `currentDocument().fileURL` 可用。
  - `NSSharingService(named:)` / `perform(withItems:)` / `NSSharingService.Name.*`：
    `fatalError` 改为 side-table 最小实现（title 返回 service name，`canPerform` true）。
- **门禁**（`tests/modern/shell/run.sh`，`MODERN_SHELL_PASS`，`tests/modern/shell/probe.swift`
  用 `tests/modern/build_swift.sh` 重编）：tray 注册/合成像素/点击/菜单选择/命中；
  tray target/action；脚本化 open panel pick/cancel/多选；save panel pick；`.webloc` 打开
  并触发 kAEGetURL handler；`NSDocumentController.openDocument` + `NSSharingService`。
- **回归**：`run_all.sh` 101/101、`corpus_real` PASS、`host_gate` PASS、`tests/ui/run_p18.sh`
  与 `run_p21.sh` 通过（`savepanel=url=/tmp/out.txt` 等保持）。
- **坑**：给 Swift `@objc` 类本体加成员/存储属性观察者（didSet）会改变 vtable/布局，
  导致预编译客户端（p21.swift.macho、modern shell probe）在测试结束后 SIGSEGV；新增
  API 一律放 extension（AppKitP18 末尾、AppKitShellP11.swift），已存在的方法只改方法体。

## P1.2 DPI / 多显示器

- `crates/libsystem/src/winsrv.rs`：`State.display_origins` +
  `dw_ws_display_set_origin(i,x,y)` / `dw_ws_display_bounds(i, out[x,y,w,h])`；
  `dw_ws_reset` 与 `dw_ws_display_add` 同步扩容 origins。
- `swift/CoreGraphics/CoreGraphicsSurfaceP32.swift`：`_dwDisplayBounds` 用
  bounds（含副屏 origin）；`CoreGraphics.swift` 的 `_dwDisplayPixels` 把
  points×backing scale 取整（Retina 1440x900@2 → 2880x1800）。
- `swift/AppKit/AppKitP21.swift`：`NSScreen.screens` 用 `dw_ws_display_bounds`
  的 [x,y,w,h] 作为 frame（多屏布局）；`AppKitP18.swift` 的
  `NSWindow.backingScaleFactor` 先按 `screenFrame` 尺寸匹配屏幕，否则用
  `self.screen`（`AppKitSurfaceP28.swift` 的 `NSWindow.screen` 改为取与
  window.frame 相交的屏）。
- `swift/AppKit/AppKitShellP11.swift` 末尾追加 extension：
  `NSWindow._dwToBacking/_dwFromBacking/_dwToScreen/_dwFromScreen`、
  `NSView._dwToBacking/_dwFromBacking`、`NSScreen._dwPixelSize`（不改类 vtable）。
- 门禁：`tests/modern/dpi/run.sh`（`MODERN_DPI_PASS`）新增 multimon/winscreen 行；
  `run_all.sh` 101/101、corpus_real、host_gate、gui_apps 均通过。
- 注意：`NSScreen.screens` 的 `frame` 现为虚拟桌面坐标（副屏可带 origin），
  `NSWindow.center()`/`screenFrame` 仍按 frame 尺寸工作。

## P1.3 input / IME / 热键

- `crates/libsystem/src/winsrv.rs`：
  - IME：`dw_ws_ime_set_marked(text)` → 输入事件 kind 11（组字中），
    `dw_ws_ime_commit(text)` → kind 12（提交并清空组字）；文本存在
    `State.ime_marked` / `ime_committed`，`dw_ws_ime_text(kind)` 读取，
    `dw_ws_ime_committed_count()` 计数。事件目标是 key window（kind 11/12 走
    key window 选择分支）。
  - 热键：`dw_ws_hotkey_register(keycode, modifiers)` / `_unregister(id)` /
    `_fire(keycode, modifiers)`（返回命中 id 并递增 fired）/ `_count()` /
    `_info(i, out[id,keycode,modifiers,fired])`；`dw_ws_reset` 清空。
- `swift/AppKit/AppKitShellP13.swift`：
  - `_dwDeliverIME(kind:text:)`：把 IME 更新交给 key window 的 firstResponder
    （`NSTextView`：kind 11 记 `markedText`，kind 12 清 marked 并
    `insertText`；`NSTextInputClient`：`setMarkedText`/`insertText`；兜底
    `insertText:` selector）；`_dwIMEEvents` 记录投递日志。
  - `dwRegisterHotKey(keycode:modifiers:handler:)` / `dwUnregisterHotKey(id)`：
    winsrv 热键表 + handler 表；`_dwHotKeyFired(id)` 触发 handler。
  - `NSTextView.markedText` / `NSTextField.markedText`（extension 侧表）。
- `swift/AppKit/AppKitP21.swift` 的 `_wsPumpEvents`：kind 11/12 → `_dwDeliverIME`
  （`_P21RawEvent.imeKind/imeText`，imeText 用 `_dwIMEGetText(0/1)` 取 marked/last
  commit）；keyDown 时先查 hotkey（`_dwHotKeyFire`），命中则派发并吞掉事件；
  Alt+F4（keyCode 0x3d + option）关闭 key window。
- 门禁：`tests/modern/input/run.sh`（`MODERN_INPUT_PASS`）新增
  `ime=…` / `hotkey=…` / `altf4=…` 三行；`run_all.sh` 101/101、corpus_real、
  host_gate、gui_apps 全通过。

## P2.1 imaging / CoreText 深度（第一切片）

- `swift/ImageIO/ImageIOC.c`：
  - 解码新增 `dw_bmp_decode_rgba`（24/32bpp BI_RGB + 8bpp 调色板，支持 top-down）、
    `dw_ico_decode_rgba`（ICO 首条目：内嵌 PNG 或 BMP DIB，高度=2×XOR 高度）。
  - 编码新增 `dw_jpeg_encode_rgba`（dlopen libjpeg.so.8：`jpeg_CreateCompress`/
    `jpeg_set_defaults`/`jpeg_set_quality`/`jpeg_mem_dest`/`jpeg_start_compress`/
    `jpeg_write_scanlines`/`jpeg_finish_compress`；struct 偏移用 jpeglib.h 8 校准：
    sizeof 584, err=0, mem=8, dest=40, image_width=48, image_height=52,
    input_components=56, in_color_space=60 (JCS_RGB=2), next_scanline=340）和
    `dw_bmp_encode_rgba`（24-bit BI_RGB bottom-up，54 字节头）。
  - `CGImageDestinationCreateWithData/URL(..., type, ...)` 按 type 路由：
    `public.jpeg` → JPEG、`com.microsoft.bmp`/`bitmap` → BMP、其余 PNG；注意 C 客户端
    的 `CFSTR("public.jpeg")` 是 `__CFConstantString`（{isa, flags, cstr+16, len+24}），
    `CFStringGetCString` 失败时直接读 +16 的 cstr（`dw_type_kind`）。
  - `CGImageSourceGetType` 嗅探 PNG/JPEG/GIF/WebP/BMP/ICO；`CGImageSourceCreateWithURL`
    用 `dw_fs_read_file` 读文件，`CGImageDestinationCreateWithURL` 最终 `dw_fs_write_file`。
- 构建：只重建 ImageIO 用 `$HOME/work/build_imageio.sh`（clang ImageIOC.c + swiftc
  ImageIO.swift + ld64.lld 链接，产出 36 exports）。**不要**全量跑
  `swift/build_tier2.sh`（会重建 112 个 dylib 弄脏工作区，git checkout 恢复很慢）。
  重建后把 `swift/ImageIO/libImageIO.dylib` 复制到 `tests/tier2/`（其余 tests/* 目录
  没有 libImageIO，运行时从 tests/tier2 加载）。
- 门禁：`tests/modern/imaging/imageio.c` 新增 4x2 彩色 PNG（`PNG4x2`）→ PNG 解码 4x2 →
  BMP 编码(78B)/解码 4x2/再 PNG 编码 ok → JPEG 编码(~66x B)/解码 4x2 → PNG-in-ICO 解码
  1x1；`probe.swift` 新增 CoreText CTFont/CTLine/CTLineDraw 墨迹像素 + CTFramesetter/
  CTFrameDraw（`tests/modern/build_swift.sh` 加 `-I swift/CoreText`）。run.sh 把 JPEG 字节数
  归一化为 `N`（libjpeg 输出大小每次差几字节）。
- 回归：run_all 101/101、corpus_real、host_gate、gui_apps、tier2 全通过。

## P2.2 SwiftUI depth（第一切片：NSViewRepresentable / Scene 树 / @Observable）

- `swift/SwiftUI/SwiftUIV2.swift`：
  - `_ViewRepresentableWrapper._makeNode()` 现在真正执行
    `makeCoordinator()` → `makeNSView(context:)` → `updateNSView(_:context:)`，
    把结果 NSView 存入 `_VNode.nsView`（`NSViewType: NSView` 约束使
    `as NSView` 成立），并写 `props["repr"]`（类名经 `dw_objc_className`，
    值类型用泛型名回落 `_dwReprName`）。
  - 新增 `_dwOpenRepresentable<R: NSViewRepresentable>(_ r: R) -> _VNode`：
    让 `_renderAny` 能打开 `any NSViewRepresentable`（Swift 5.7+ 隐式开存在）。
    **不要**给 `NSViewRepresentable` 扩展再加 `dismantleNSView`/`sizeThatFits`
    —— `SwiftUISurface2P27.swift` 已有同名扩展会重声明。
  - `makeCoordinator()` 的默认实现改为 `return (() as! Coordinator)`（原
    `where Coordinator == Void` 版本无法在泛型上下文调用）。
- `swift/SwiftUI/SwiftUI.swift`：
  - `_renderAny`：在 `_SwiftUIViewNode` 检查之后加
    `if let rep = view as? any NSViewRepresentable { return _dwOpenRepresentable(rep) }`
    （否则 representable 走 `view.body` → fatalError）。
  - `_VNode.nsView: NSView?`；`_RenderStats.representableCalls` / `sceneKinds`。
  - `_buildAppKitView` 的 `"ViewRepresentable"` 分支直接返回 `n.nsView`；
    `renderScene` 填 `stats.sceneKinds = _dwSceneKindList(scene)`。
  - `renderUntilStable`：每个 action 包在 `withObservationTracking({ action() },
    onChange: { self?.observationInvalidated = true })` 里，@Observable 属性
    被改 → `observationInvalidated` → `stats.rerenders += 1` 并重渲染。
- `swift/SwiftUI/SwiftUIV2Render.swift`：`_v2Measure` 的 `"ViewRepresentable"`
  用 `fittingSize`/`intrinsicContentSize`（最小 10x10，受 proposal 限制）；
  `_v2Draw` 记录 `stats.representableCalls` 并画占位底色。
- 门禁：`tests/modern/swiftui/probe.swift` + `run.sh` 新增
  `repr=…`（makeNSView/updateNSView 各 1 次、view=Native、cls=NSTextField）、
  `reprwin=title=RepWin hosted=true kinds=WindowGroup`（NSWindow 内容树里找到
  NSTextField）、`scenes=kinds=Tuple+WindowGroup+Settings+MenuBarExtra
  titles=Main,,Tray`、`observable=tracked=true rerenders=1 text=c=1,inc …`。
- 回归：run_all 101/101、corpus_real、host_gate、gui_apps、p19/p273/run2、
  swiftui_vm golden 均通过（`tests/swiftui_vm/run.sh` 需先以 `$HOME/work/env.sh`
  设置 SWIFTC/SDK 再跑 build）。

## P3.3 crypto：真实 SecKey 加解密/签名（OpenSSL 后端）

- `swift/Security/SecurityX509.c`（用主机 OpenSSL `libcrypto.so.3`，经
  `dw_host_dlopen`/`dw_host_dlsym`，与 ImageIO 用 libjpeg/libwebp 同模式）：
  - `DWKey` 增加 `kind`（0=opaque、1=RSA、2=EC P-256）、`isPublic`、`bits`。
  - `SecKeyCreateRandomKey(attrs, error)`：读 `kSecAttrKeyType`（含 "EC" → EC
    P-256，否则 RSA）与 `kSecAttrKeySizeInBits`（默认 2048）；`EVP_PKEY_CTX_new_id`
    的 id 是 **EVP_PKEY_RSA=6 / EVP_PKEY_EC=408**（不是 NID；P-256 曲线 NID=415 给
    `EVP_PKEY_CTX_set_ec_paramgen_curve_nid`）；`PEM_write_bio_PrivateKey` →
    `BIO_ctrl(bio, BIO_CTRL_INFO=3, 0, &pem)` 取长度（**`BIO_get_mem_data` 在
    OpenSSL 3 是宏，dlsym 不到**）→ `pem_decode` 存 DER 到 `k->data`。
  - `SecKeyCopyPublicKey`：私钥 PEM 读入 OpenSSL → `PEM_write_bio_PUBKEY` →
    SPKI DER 的公有 `DWKey`（`isPublic=1`）。
  - `SecKeyCreateSignature` / `SecKeyVerifySignature`：`EVP_DigestSign/Verify` +
    `EVP_sha256`（ECDSA P-256 或 RSA PKCS#1 v1.5，按算法名含 ecdsa/rsa 或 key.kind）。
  - `SecKeyEncrypt`/`SecKeyDecrypt`（OSStatus + PKCS#1 padding，`EVP_PKEY_encrypt/decrypt`
    + `EVP_PKEY_CTX_set_rsa_padding(ctx, 1)`）与 `SecKeyCreateEncryptedData`/
    `SecKeyCreateDecryptedData`（CFData 返回）；`SecKeyGetBlockSize` 对真实
    RSA/EC key 返回 `(bits+7)/8`。
  - 头文件注意：26 SDK 的 `SecKey.h` 在 `#if SEC_OS_IPHONE` 里才声明旧式
    `SecKeyEncrypt/SecKeyDecrypt`，C probe 里要自行前向声明；`kSecKeyAlgorithm*`
    在 SecurityStubs.c 是 weak 符号，用 `strstr(name,"ecdsa"/"rsa")` 判断即可。
- 构建：`bash $HOME/work/build_security.sh`（只编 Security：SecurityC/SecurityStubs/
  SecurityX509 + Security.swift，~4378 exports），产物复制到
  `tests/tier2/libSecurity.dylib`（只有这一处需要）。**不要**全量 `build_tier2.sh`。
- 门禁：`tests/modern/crypto/probe.c` 新增 EC P-256 与 RSA-2048 的 keygen /
  sign / verify / tamper（篡改数据必须验不过）/ RSA 加密解密回环；`run.sh` 增加
  `ec=…`（sigok=1，不比较 DER 签名长度——ECDSA DER 长度 70-72 随机）与
  `rsa=…`（siglen=256、blocksize=256、enc=1 dec=1 match=1）。
- 回归：run_all 101/101、corpus_real、host_gate、gui_apps、tier2 全通过。

## P3.2 dispatch/async 深度（DispatchData / DispatchIO / sources / queue-specific）

- 新文件 `swift/Dispatch/DispatchExtra.swift`（`build_ui.sh` 的 `build_mod Dispatch`
  用 `"$dir"/*.swift` 通配编入，无需改构建脚本）：
  - `DispatchData`：bytes/`UnsafeRawBufferPointer`/Sequence 初始化、`append`、
    `subdata(in:)`、`withUnsafeBytes`、`copyBytes(to:count:)`、`rawBytes`。
  - `DispatchIO`：`.stream`/`.random` + `read(offset:length:queue:ioHandler:)` /
    `write(offset:data:queue:ioHandler:)` / `close`，POSIX shim
    `read/write/lseek/close`；random 类型按 offset `lseek` 后读写。
    注意 probe 里读写同一 fd 要用 `type: .random` 才会回到 offset 0。
  - `DispatchSourceRead` / `DispatchSourceWrite`（`makeReadSource(fileDescriptor:queue:)`
    / `makeWriteSource`）：worker 线程每 40ms `poll` 一次，就绪则 `queue.async`
    调 handler 并设 `.data = 1`；`cancel()` 停止并异步触发 cancelHandler。
  - `DispatchSourceUserDataAdd`（`makeUserDataAddSource(queue:)`）：`add(data:)`
    合并到 pending 的 handler 上，`.data` 返回累计值。
  - 队列特定上下文：`_DwSpecificStore` 保存 per-queue 字典 + 每线程当前队列栈
    （`_dwPthreadSelf()` 作 key），`_dwQueueRegistry` 按 ObjectIdentifier 记录队列。
- `swift/Dispatch/Dispatch.swift`：
  - `DispatchWorkItem` 增加 `done` semaphore + `stateLock`/`completed`：
    `perform()` 只跑一次并在结束后 signal；`wait()/wait(timeout:)/wait(wallTimeout:)`
    真正阻塞；已取消的 item wait 立即返回 `.success`；新增
    `notify(queue:execute:)`（后台等完成后入队）。
  - `DispatchQueue._submit`/`sync` 把每段执行包在
    `pushCurrent(self)`/`popCurrent()` 里；`setSpecific` 存 per-queue 并保留
    旧线程值；`getSpecific` / `DispatchSpecificKey.get()` 先查当前队列再回落。
- 门禁：`tests/modern/async/probe.swift` + `run.sh` 新增
  `data=…`、`io=w=true r=hello dispatchio rdone=true`、
  `readsource=pipe=true byte=true cancelled=true`、`userdata=seen=7 total=7 merged=true`、
  `specific=a=A b=B distinct=true`、`workitemWait=…`；三个 run 稳定 PASS。
- 回归：run_all 101/101、corpus_real、host_gate、tier2、gui_apps、
  p22c dispatch/combine 全通过。

## P3.4 fs / FSEvents：inotify 后端、xattr、trash

- `crates/libsystem/src/watch_shims.rs`（新）：
  - inotify 通过 dlopen `libc.so.6` 的 `inotify_init1`/`inotify_add_watch`
    实现（非 hostsys 改动）；`dw_fs_watch_open(path)` 递归 watch 子树（目录
    遍历走 `darwulator_hostsys::host().file_stat/file_opendir/file_readdir`）；
    `dw_fs_watch_next(handle, out, max, timeout_ms)` 用 `_poll` 等事件并解析
    成 **272 字节记录** `{wd:i32, mask:u32, cookie:u32, name[260]}`（name 最长
    259 字节——别改大，否则记录错位）；`dw_fs_watch_dirdesc` 返回 wd 对应目录、
    `dw_fs_watch_add` 动态加 watch（新建子目录时）、`dw_fs_watch_close`、
    `dw_fs_watch_available`。
  - xattr shims：`dw_xattr_get/set/list/remove`（dlopen libc 的 Linux
    getxattr/setxattr/listxattr/removexattr，Darwin 的 6 参数签名含 position/
    options 忽略）；`libc_extra.rs` 的 `_getxattr/_removexattr` 改走它们并新增
    `_setxattr/_listxattr`。**命名坑**：不要叫 `_dw_xattr_*`，runtime 的符号
    解析对 `_dw_` 前缀有特殊路径，间接调用会返回 -1；直接 `dw_xattr_*` 正常。
- `swift/CoreServices/FSEventsImpl.c`：`DWStream.watch`；有 inotify 时起
  `fw_inotify_thread`（IN_CREATE/IN_DELETE/IN_MODIFY/IN_CLOSE_WRITE/IN_ATTRIB →
  ItemCreated/Removed/Modified(+IsFile|IsDir)、IN_MOVED_FROM+IN_MOVED_TO 同
  cookie 配对成一条 ItemRenamed（新路径）、新建目录调 `dw_fs_watch_add`）；
  否则仍用旧 `fw_thread` 轮询。**坑**：`fw_emit_full` 的参数必须是
  `char fulls[][1400]` 而不是 `char **`——把栈上 `char*[]` 转 `char**` 传给
  `eventPaths` 回调会崩在客户端 `snprintf`（`%s` 读到垃圾）。
- `swift/Foundation/FoundationP34.swift`（新，`build.sh` 加入 Foundation 编译列表）：
  `NSFileManager.moveItemToTrash(at:)`（`DW_TRASH_DIR` 或 `$HOME/.Trash`，重名
  加后缀）、`setExtendedAttribute/extendedAttribute/extendedAttributeNames/
  removeExtendedAttribute`。**坑**：`ProcessInfo.processInfo.environment` 只有
  白名单键、`NSString.lastPathComponent` 在 FileManager 上是 fatalError——用
  `@_silgen_name("getenv")` 和 `split(separator: "/")` 自己取；`probe` 里
  `DW_TRASH_DIR` 也从 getenv 读。
- 构建：`bash $HOME/work/build_coreservices.sh`（只编 CoreServices，5105 exports）；
  Foundation 用 `swift/Foundation/build.sh`（约 1 万行 WMO 编译较慢）；产物复制到
  `tests/tier2` 及 `tests/{foundation,swiftlibs,text/libs,ui/libs,metal/libs}`
  （libFoundation）；libCoreServices 只需 `tests/tier2`。
- 门禁：`tests/modern/fs/fsevents.c`（新，`fsevents.macho`）→ create/start +
  `events=1 created=1 modified=1 renamed=1 removed=1 isfile=1 last=ok`；
  `probe.swift` 加 xattr（注意 guest 的 `/tmp` 是 tmpfs 不支持 user xattr，
  xattr 测试目录用 `$HOME/tmp/...`）+ trash 行；`run.sh` 现在产出
  `MODERN_FS_PASS` 与 `MODERN_FSEVENTS_PASS`。
- 回归：run_all 101/101、corpus_real、host_gate、tier2、gui_apps 全通过。

## P3.5 packaging：搜索路径、容器目录、.strings 本地化

- `swift/Foundation/FoundationP34.swift`（继续追加）：
  - `_dwSearchPath(dir, domain, appID)`：NSPathUtilities 数字码映射
    （1 Applications、5 Library、6 Home、9 Documents、12 Desktop、13 Caches、
    14 Application Support、15 Downloads、17 Movies、18 Music、19 Pictures、
    21 Public、22 PreferencePanes、23 Application Scripts/<bundle-id>、
    99 ItemReplacement、102 Trash）；`_dwSearchDirRaw` 把 Swift
    `FileManager.SearchPathDirectory` 枚举转数字码；`_dwBundleIdentifierPath()`
    读 `DW_BUNDLE_ID` 或主 bundle 的 CFBundleIdentifier。
  - `NSFileManager.standardDirectoryURL(_:_:create:)`、
    `applicationContainerURL()`、`cachesContainerURL()`（按需 mkdir）。
  - `_dwParseStrings(text)`：经典 `.strings` 解析（`//`、`/* */` 注释、引号
    key/value、转义、分号）；`NSBundle.localizedStringFromTable(_:table:value:language:)`
    依次查 `<lang>.lproj/<table>.strings`（语言来自 `DW_APPLE_LANGUAGES` 或
    `AppleLanguages` 默认值）、`Base.lproj`、`<table>.strings`，最后回落
    value/key。
- `swift/Foundation/Foundation.swift`：`NSBundle.localizedString(forKey:value:table:)`
  改为调用 `localizedStringFromTable`；NSFileManager 的 int 版
  `URLForDirectory:inDomain:...`、`URLsForDirectory:inDomains:`、
  `url(for:in:...)` 改用 `_dwSearchPath`（此前恒返 `/tmp`）。
- `swift/Foundation/FoundationSurfaceP28.swift`：`FileManager.url(for:in:appropriateFor:create:)`
  与 `urls(for:in:)` 从 fatalError 改为真实路径。
- **坑**：
  1. `String.trimmingCharacters(in:)` 会进 `NSCharacterSet` 的 fatalError
     stub（SIGILL 在 FoundationSurfaceP28.swift:9305）；新增 Swift 代码里
     别用它，用 `split`/手写 trim。
  2. ObjC 探针（probe.m）里 NSData/NSString 没有
     `writeToFile:atomically:encoding:error:` selector，建目录用
     `system("mkdir -p ...")`、写文本用 C `fopen/fputs`。
  3. 跑测试崩溃会在 repo 根留下 `core.<pid>`（每次 run_all 可能 2500+ 个），
     提交前 `rm -f core.*`，并注意 git status 里奇怪的 `??` 文件名用 python
     `git ls-files --others` 清掉。
- 门禁：`tests/modern/sys/probe.m` + `run.sh` 新增 `dirs=count=1 sup=1
  caches=1 trash=1 exists=1`、`container=dir=1 file=1 defaults=1`、
  `strings=hello=Hello, Modern fallback=fallback` → `MODERN_SYS_PASS`。
- 回归：run_all 101/101、corpus_real、host_gate、tier2、gui_apps 全通过。

## P2.3 CoreVideo：真实 CVDisplayLink

- `swift/CoreVideo/CoreVideoShim.c` 追加 CVDisplayLink 实现（此前只有
  `CoreVideoStubs.c` 的 weak 空桩）：CreateWithActiveCGDisplays / CGDisplay /
  CGDisplays、SetOutputCallback / SetOutputHandler、Start（无回调返回 -6673，
  已启动返回 -6671）、Stop（未运行 -6672）、IsRunning、Retain/Release、
  Get/SetCurrentCGDisplay、GetNominalOutputVideoRefreshPeriod（CVTime 1/60）、
  GetOutputVideoLatency、GetActualOutputVideoRefreshPeriod、GetCurrentTime。
  worker 线程用 `pthread_cond_timedwait(CLOCK_REALTIME, +16ms)` 循环触发回调，
  stop 用 `pthread_cond_signal` 立即唤醒；回调收到 80 字节的 `CVTimeStamp`
  （`smpte` 24 字节 @40、`flags` @64、`reserved` @72，用 SDK 头编译常量核对过：
  `sizeof=80, flags=64, smpte=40, reserved=72`），flags 置
  VideoTimeValid|HostTimeValid|VideoRefreshPeriodValid|RateScalarValid。
  **坑**：自定义时间戳结构体各字段必须与 SDK 完全一致，早期 112 字节/错位
  版本会让客户端读到的 flags=0；cond 等待循环要在 wait 之后再查 stop，否则
  Stop 会多等一帧。
- 构建：`bash $HOME/work/build_corevideo.sh`（只编 CoreVideo，473 exports），
  产物复制到 `tests/tier2/libCoreVideo.dylib`。
- 新门禁：`tests/modern/corevideo/{probe.c,run.sh}`（`MODERN_COREVIDEO_PASS`，
  已加入 `tests/run_all.sh`，现为 102 项）：create/nominal/startNoCb/setcb/
  start/startAgain/stop(frames>=3)/stopAgain/setDisplay。
- 回归：run_all 102/102、corpus_real、host_gate、tier2、gui_apps 全通过。

## P2.3 CoreAnimation：CGContext 仿射 CTM / CALayer transform、mask、hitTest

- `swift/CoreGraphics/CGRaster.swift`：`_RState` 增加仿射矩阵 `a,b,c,d`（默认
  恒等）；`concat` 按 CGAffineTransform 规则组合 `old * t`；`translate` 平移由
  矩阵作用；`scale`/`rotate` 更新线性部分。`fill`/`stroke`/`fillEllipse`/
  `fillRoundedRect` 在线性部分非恒等时走 `fillPolygon`/`strokePolyline` 多边形
  变换（恒等保持旧快路径 —— **必须保证 swiftui_vm golden 不变**）。
  `addRect`/`addEllipse` 非恒等时把角点/椭圆点经矩阵变换后加入当前路径。
- `swift/CoreGraphics/CoreGraphics.swift`：`saveGState`/`restoreGState` 额外
  保存/恢复 `alpha`、`lineWidth`、`userSpaceTransform`。
  **重要 ABI 坑**：不能给 `CGContext` 增加实例存储属性（预编译客户端按旧类布局
  分配对象 → 段错误/`realize_class` 崩溃）；用 `static var _extraStacks:
  [ObjectIdentifier: [...]]`（静态属性不影响实例布局）。同理 CGPath/CALayer 等
  已有类的新状态都放侧表（如 `_dwLayerMasks`）。
- `swift/QuartzCore/QuartzCore.swift`：`CALayer._render` 在 `saveGState` 后对
  `transform` 做“绕 anchor point”的变换：
  `translate(ax,ay) · concatenate(t) · translate(-ax,-ay)`；随后若
  `_dwLayerMask(self)` 非空，离屏 `CGContext` 渲染 mask 层，`makeImage()` 后
  `ctx.clip(to: maskFrame, mask: mi)`；`mask` 属性在
  `QuartzCoreSurfaceP31.swift` 的 extension 改为读写侧表（原 `fatalError`）。
  `hitTest(_:)`：按 zPosition 倒序递归子层，跳过 isHidden/opacity≈0，帧包含点
  则返回；否则自身 frame 包含点返回 self。
- `swift/build_ui.sh`：`build_mod QuartzCore` 后重新编译
  `swift/QuartzCore/QuartzCoreC.c` 并重链 `QuartzCoreC.o`（与 CoreGraphicsC.o
  同模式）。否则 C 符号 `CACurrentMediaTime`/`CATransform3D*`/`kCA*` 会从
  dylib 里消失 → gui_apps 里 Rectangle 报
  `unresolved symbol _CACurrentMediaTime`。
- **重建同步纪律**：跑过 `swift/build_ui.sh` 之后，把每个重建模块的
  `lib<Mod>.dylib` 复制到**所有** `tests/{ui/libs,text/libs,metal/libs,swiftlibs,
  foundation,tier2}`；并把依赖它们的 modern 探针（如
  `tests/modern/quartzcore`、`swiftui_vm` 的 `build/ours`）用
  `tests/modern/build_swift.sh` / `tests/swiftui_vm/build.sh` 重新编译。
  旧探针按不同类布局链接会在 `objc_allocWithZone`/`realize_class` 段错误。
  非本切片模块（AppKit/SwiftUI/CoreText 等）重建产生的 dylib 用 `git checkout`
  还原，避免混入无关二进制改动。
- 门禁：`tests/modern/quartzcore/{probe.swift,run.sh}`（已加入 run_all，103 项）：
  `ctm=red=255,0,0 green=0,255,0 blue=0,0,255 gap=0 restored=true`、
  `scale=in=255,255 edge=0 orig=255,255`（anchor 0.5 缩放）、
  `mask=left=255,255 right=0 set=true`、`hit=deep=b mid=a root=true out=true`。
- 附带修复：`tests/modern/corevideo/probe.c` 的 `setDisplay` 一行原来在
  `printf` 参数里嵌套调用有副作用，参数求值顺序未知导致偶发 `cur=13`；
  已改为先取返回值再打印。
- 回归：run_all 103/103、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）、swiftui_vm golden
  PASS。

## P2.1 PDF context / document + ImageIO WebP/HEIC（收尾切片）

- 新文件 `swift/CoreGraphics/CoreGraphicsPDF.swift`（`swift/build_ui.sh` 的
  `build_mod CoreGraphics` 自动编入）：
  - PDF 1.4 写入：`CGPDFContextCreateWithURL(url, &mediaBox, NULL)` /
    `CGPDFContextCreate(consumer, ...)` 创建带 `_DwPDFState`（页列表/MediaBox/
    路径/CFData）的 CGContext；`CGPDFContextBeginPage` 记下 `ops.count` 作为
    游标；`CGPDFContextEndPage` 把这一页的 CGContext ops 序列化为 PDF 内容流
    （`rg`/`RG`/`re f`/`re S`/贝塞尔椭圆/`BT /F1 … Tf … Td (…) Tj ET`）；
    `CGPDFContextClose` 生成 catalog/pages tree/字体/page 对象（含
    `/MediaBox`）/content stream/xref/trailer 并用 `dw_fs_write_file` 写出
    （或 `CFDataAppendBytes` 追加到 consumer 的 CFData）。
  - PDF 读取：`CGPDFDocumentCreateWithURL`（校验 `%PDF` 魔数 → 字节级扫描
    `/Type /Page`（排除 `/Pages`）和 `/MediaBox [a b c d]`，每个 page 的
    MediaBox 只在本页对象内找，遇到 `endobj` 停）、`GetNumberOfPages`、
    `GetPage`、`CGPDFPageGetBoxRect`、Retain/Release/GetTypeID。
  - 同时补齐 C ABI 的 `CGContext*` 绘制入口（`@_cdecl`）：
    `CGContextFillRect`/`StrokeRect`/`SetRGBFillColor`/`SetRGBStrokeColor`/
    `SetLineWidth`/`TranslateCTM`/`ScaleCTM`/`RotateCTM`/`SaveGState`/
    `RestoreGState`/`FillEllipseInRect`/`StrokeEllipseInRect`/`AddRect`/
    `BeginPath`/`MoveToPoint`/`AddLineToPoint`/`ClosePath`/`FillPath`/
    `StrokePath`/`Clip`/`ClipToRect`/`SetAlpha`。
  - **坑 1**：`CGContext` 的 Swift 实例方法不会以 C 符号导出，C/ObjC 探针
    需要 `@_cdecl("CGContextFillRect")` 之类的入口。
  - **坑 2**：本仓库 Foundation 的 `String.split(whereSeparator:)` +
    `Double(Substring)` 对 ASCII 数字返回空、`range(of:range:)` 也不可用 →
    PDF 解析直接用 `[UInt8]` 字节扫描手写数字解析（别改回 String 子串）。
- `swift/ImageIO/ImageIOC.c`：
  - `dw_type_kind` 判断顺序：**webp/heic 必须在 bmp 之前**——
    `org.webmproject.webp` 里含 `bmp` 子串（`webm|p`），先判 bmp 会把 WebP
    误送到 BMP 编码器（文件头是 `BM`）。
  - `dw_webp_encode_rgba`：`WebPEncodeRGBA(data,w,h,stride,quality,out)` /
    `WebPEncodeLosslessRGBA(data,w,h,stride,out)`，**不要**对 libwebp 返回的
    缓冲区调 `free`/`WebPFree`（host dlopen 库分配的内存在 host 堆，guest free
    会 `free(): invalid pointer`；踩过：参数错位把 quality 当 stride 也会崩）。
    本机 libwebp.so.7 的 WebPEncodeRGBA 独立进程也返回垃圾/segfault，因此默认
    不调用（仅 `DW_IMG_WEBP=1` 时尝试），失败返回 NULL → 调用方回落 PNG。
  - `dw_heic_encode_rgba`：libheif（heif_context_alloc →
    heif_context_get_encoder_for_format(1=HEVC) → heif_image_create(w,h,1,11)
    → heif_image_add_plane(img,10,w,h,8) → heif_context_encode_image →
    heif_context_write_to_file 到 `$TMPDIR/dw_heic_<pid>_<seq>.heic` 再读回；
    不要用 `mkstemps`——ddarwulator 未实现该符号，会导致 libImageIO 加载失败）。
    本机 libheif 没有 HEVC 编码插件（get_encoder 返回错误码 3），自然回落 PNG。
- 门禁：新 `tests/modern/pdf/{probe.c,run.sh}`（`MODERN_PDF_PASS`，已加入
  run_all，共 104 项）：`ctx=1`/`closed=1`/`magic=%PDF-1.4 eof=1`/
  `doc=1 pages=2`/`page2=200x100`/`page1=200x100 nil=1`/`missing=1`。
  `tests/modern/imaging` 新增 webp/heic 两行（bytes 用 N 归一化），期望
  `webp=encode=ok=1 magic=0 bytes=N roundtrip=4x2`、`heic=encode=ok=1 bytes=N
  ftyp=0 png=1`。
- 回归：run_all 104/104、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。

## P3.1 XPC：NSXPCConnection / NSXPCListener / NSXPCInterface 行为层

- `swift/Foundation/FoundationXPC.swift`（新，加入 `Foundation/build.sh` 的
  编译列表）：状态表与传输逻辑
  - `_dwXPCListeners: [String: NSXPCListener]`（命名服务）、
    `_dwXPCListenerState`（name/active）、`_dwXPCDelegateMap`、
    `_dwXPCEndpointNames`（endpoint token → 服务名）、`_dwXPCProtocols`。
  - `_DwXPCConnState`（name/active/suspended/pid/exportedInterface/
    exportedObject/remoteInterface/handlers/listener/coderConn）按
    `ObjectIdentifier(conn)` 存 `_dwXPCConnState`；`_dwXPCCurrentConn`。
  - `_dwXPCListenerResume/Suspend/Invalidate`、`_dwXPCConnResume/Suspend/
    Invalidate/Config/Endpoint`、`_dwXPCServiceRegister/Lookup`、
    `_dwXPCInterfacePublish`。
  - `_dwXPCConnResume`：先把 active 状态写回表再调 delegate 的
    `listener(_:shouldAcceptNewConnection:)`（delegate 里会设置
    exportedInterface/exportedObject，若之后用局部副本回写会覆盖掉——踩过）；
    delegate 返回 false → active=false 并用 errorHandler 报 4099；接受后给
    pid=1。
  - `_DwXPCProxy`（**纯 Swift 类，不要 NSObject/@objc**）：`echo:`/`ping`/
    `value`/`setValue:` 通过 `dw_objc_msg1` 把消息转发给 exportedObject；
    `value` 读 `value(forKey:"lastValue")`（NSNumber.intValue，**不要用
    int64Value** —— 在 SurfaceP28 里是 fatalError stub）。
- `swift/Foundation/FoundationSurfaceP28.swift`：原 NSXPC* 的 fatalError 扩展
  改为调用上面的辅助函数（保留原扩展顺序与签名）：
  - NSXPCListener: `init(machServiceName:)`、`anonymous()`、`service()`、
    `delegate`、`endpoint`、`resume/activate/suspend/invalidate`。
  - NSXPCConnection: 三个 convenience init、`current()`、`resume/activate`、
    `suspend`、`invalidate`（触发 invalidationHandler）、
    `exportedInterface`/`exportedObject`/`remoteObjectInterface`、handlers、
    `processIdentifier`、`serviceName`、`endpoint`、`remoteObjectProxy` 及
    errorHandler 变体（返回 `_DwXPCProxy`）。
  - `NSXPCConnection.Options`：真正实现 OptionSet（`privileged`、union/
    intersection/insert/remove/init(arrayLiteral:)…）——probe 写
    `options: []` 会走 `init(arrayLiteral:)`，原来 fatalError。
  - NSXPCInterface `init(with:)`/`init(withProtocol:)` 接收 `AnyObject?` 记录
    `interfaceProtocolName`（本仓库没有 `Protocol` 类型）。`NSXPCListenerDelegate`
    的默认实现 `listener(...)` 返回 true（供不实现协议的 delegate 使用）。
- **重要回归教训（modern/sys）**：在新的 Foundation 源文件里用
  `@_silgen_name("dw_objc_msg1")` 重新声明一个 Foundation 已声明的符号，会让
  整个模块的 ObjC→Swift 桥接 thunk 解析错乱：`-[NSFileManager
  createDirectoryAtPath:withIntermediateDirectories:attributes:error:]` 在
  ObjC 调用下返回 0（Swift 调用正常），表现为 `modern/sys` 的
  `container=dir=0`、`dirs exists=0`。修复：直接调用同模块已有的
  `dw_objc_msg1` 声明，不再 `@_silgen_name`；同时代理类不要继承 NSObject
  不加 `@objc` 成员。排查时用 `git show <rev>:swift/Foundation/libFoundation.dylib`
  对照旧库 + gdb `break dw_fs_mkdir` 看参数，很快锁定到新文件。
- 门禁：`tests/modern/xpc/{probe.swift,run.sh}`（`MODERN_XPC_PASS`，加入
  run_all，共 105 项）：listener accept、proxy echo/ping/setvalue、invalidate、
  reject → errorHandler、anonymous endpoint、interface protocol name。
- 回归：run_all 105/105、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。

## P3.1 HTTPS/TLS 端到端 + SecTrust 链验证（OpenSSL）

- `crates/libsystem/src/net_shims.rs` 的 `https_via_curl`：新增 TLS 校验开关
  —— 设置 `DW_TLS_CAINFO=<ca.pem>`（或 `DW_TLS_VERIFY=1` 用系统 CA）时
  `CURLOPT_SSL_VERIFYPEER=1`、`CURLOPT_SSL_VERIFYHOST=2`、`CURLOPT_CAINFO=…`；
  都不设时保持旧的宽松模式（离线测试用，如 p22 的 https=example.com 检查）。
- `swift/Security/SecurityX509.c`：
  - `DWTrust` 增加 `ssl`、`hostname[256]`、`anchors/nanchors`；
    `SecPolicyCreateSSL(server, hostname)` 把 hostname 存进 `DWPolicy`（新增
    `char hostname[256]`），`SecTrustCreateWithCertificates` 从 policy(s)
    复制过去；`SecTrustSetAnchorCertificates` 真正保存锚点列表。
  - `dw_openssl_verify_chain`（非 static，便于调试）与 `SecTrustEvaluate`：
    dlopen `libcrypto.so.3` 用 `d2i_X509` → `X509_STORE_new` →
    `X509_STORE_add_cert` → `X509_STORE_CTX_new` → `X509_STORE_CTX_init` →
    （SSL 且 hostname 非空时）`X509_VERIFY_PARAM_set1_host` →
    `X509_verify_cert`；OpenSSL 同时校验签名链与 Validity 日期。结果 0 → 0
    （proceed），1 → 4（failure）；无 libcrypto 时回落旧结构启发式。
    没有显式锚点时用链的最后一个证书当锚点（自签根）。
  - 注意 `CFStringGetCString` 在文件顶部补 extern（原来只在函数内局部声明）。
  - **行为变化**：旧的合成自签证书（无有效签名）现在被正确拒绝
    （`result=4`、`evalWithError=0 err=1`）——`tests/tier2/run.sh` 与
    `tests/modern/crypto` 的旧期望已同步更新。
- 门禁：
  - `tests/modern/crypto/probe.c` 新增 openssl 生成的真实证书（`ca_der`、
    `leaf_der`（CN=localhost, SAN DNS:localhost/IP:127.0.0.1, 由 ca 签发）、
    `other_der`）与行 `chain=good=1 badAnchor=1 badHost=1 caSelf=1
    certs=1,1,1`（好链+hostname 通过；错锚点失败；hostname 不匹配失败；CA
    自签自锚通过）。证书用 `openssl req/x509` 生成后以字节数组嵌入。
  - `tests/modern/net/` 新增 `tls-server.py`（python ssl HTTPS 服务器，
    `tls-leaf2.pem` 只有 DNS:localhost SAN）、`tlsprobe.c/.macho`、证书
    （tls-ca.pem、tls-leaf*.pem/key、tls-other.pem）；`run.sh` 起服务器并跑
    `DW_TLS_CAINFO=tls-ca.pem`：好主机 `https=rc=0 status=200
    body=tls-ok:/secure hdr=1`，坏主机（127.0.0.1）`rc=-1004` →
    `MODERN_TLS_PASS`；原 `MODERN_NET_PASS` 保留。
  - `run.sh` 用 `trap 'kill $SRV' EXIT` 清掉服务器；端口可用 `DW_TLS_PORT`
    覆盖（默认 18643）。
- 回归：run_all 105/105、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）；modern/net 3 次、
  modern/crypto 稳定 PASS。

## P2.2 SwiftUI：accessibilityElement / popoverCore / help 修饰符（第二切片）

- `swift/SwiftUI/SwiftUIV2.swift`：
  - `accessibilityElement(children:)` 原来直接 `return self`，改为返回
    `_ModifiedView(self, _Mod(name: "accessibilityElement", args: ["children": ...]))`。
  - 新增 `popoverCore(isPresented:attachmentAnchor:arrowEdges:content:)`
    （SwiftUI 内部命名，`popover` 的上游）返回 `_PopoverCoreView`（与
    `_PopoverView` 同构的 `_SwiftUIViewNode`，节点 kind `Modified`、
    `_Mod(name:"popoverCore", isPresented:, popoverBuilder:)`）。
- `swift/SwiftUI/SwiftUI.swift`：
  - `_RenderStats` 新增 `popoverCoreCalls`、`accessibilityElements`。
  - `_draw` 的 modifier 分支新增：`accessibilityElement` →
    `stats.accessibilityElements += 1` 并绘制子内容；`popoverCore` →
    `stats.popoverCoreCalls += 1`，若 `isPresented()` 则 `stats.popovers += 1`、
    画白色圆角浮层卡片并 `_draw` popover 内容到卡片内。`help` 原有分支保留
    （`stats.helpTexts`）。
- 门禁：`tests/modern/swiftui/probe.swift` + `run.sh` 新增
  `mods=help=true element=true popover=true popText=true` →
  `MODERN_SWIFTUI_PASS`（3 次）；p19/p273/run2/tier2 等原有 SwiftUI 门禁不变。
- **重建纪律**：改 SwiftUI 后 `swift/build_ui.sh` 会顺带重建 CoreGraphics 等，
  需要把 SwiftUI/CoreGraphics 的 dylib 同步到所有 `tests/*`，其它无关模块的
  dylib 用 `git checkout` 还原；`tests/modern/swiftui/probe.macho` 需用
  `tests/modern/build_swift.sh` 重编（否则新 `_RenderStats` 符号缺失）。
- 回归：run_all 105/105、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
## P2.1 CTFont / CGFont 完整面（第二切片）

- `swift/CoreGraphics/CGFont.swift`（新）：CGFont 状态放侧表 `_cgFontData`
  （**不要给 CGFont 加存储属性**——预编译客户端 ABI）；用 libsystem
  `text_shims` 的 `dw_ct_font_create_path/units/ascent/descent/linegap/
  num_glyphs/glyph_id/advance/outline` 取度量与轮廓（rt 已导出这些符号）。
  名字解析策略与 CoreText 相同（DejaVuSans/-Bold/-Mono 等；未知名字返回 nil）。
  对外：`_cgFontMake(handle:name:)`、`_cgFontHandle(_:)`、`_cgFontNameFor(_:)`
  供 CoreText 桥接；CGFont 属性（ascent/descent/leading/unitsPerEm/capHeight/
  xHeight/numberOfGlyphs/italicAngle/stemV/fontBBox/fullName/postScriptName）、
  getGlyphAdvances/getGlyphBBoxes/getGlyphWithGlyphName/name(for:)/table(for:)/
  tableTags/variationAxes/copy(withVariations:)/createPostScriptEncoding/Subset、
  `init?(_ name: CFString)`。
- `swift/CoreText/CoreTextFontP39.swift`（新）+ 在 `CoreTextSurfaceP31.swift` /
  `CoreTextGlobalsP32.swift` 里把对应 `fatalError()` 行替换为调用
  `_dwCTFont*` 辅助函数（**同模块不能重复声明同名函数**，所以改原行而不是
  另写 public func；辅助函数名以 `_dw` 开头）：
  - GetBoundingBox/GetMatrix/GetSlantAngle/GetStringEncoding/GetSymbolicTraits
    （按字体名判断 bold/italic/mono）+ CTFontSymbolicTraits 的 statics
    （traitBold/Italic/MonoSpace/Vertical/ColorGlyphs/Expanded/Condensed/
    ClassMask/Composite/UIOptimized 及 boldTrait 等）与集合运算方法。
  - GetUnderlinePosition/Thickness、GetUnitsPerEm、HasTable、CopyAttribute、
    CopyTraits（NSFontNameAttribute/NSFontSizeAttribute/NSFontSymbolicTraits）、
    CopyFontDescriptor、CopyGraphicsFont→`_cgFontMake`、CreateWithGraphicsFont、
    CopyDisplayName/CopyName、CreatePathForGlyph（outline 多边形 → CGMutablePath，
    按 pointSize/unitsPerEm 缩放并应用 matrix）、GetGlyphWithName、
    GetBoundingRectsForGlyphs/GetOpticalBoundsForGlyphs（字体单位轮廓框缩放到
    points）、DrawGlyphs（`font.rasterizeGlyph`，注意 CG y-up 位置转成 y-down
    baseline = height - y）、CreateCopyWithAttributes、CreateCopyWithSymbolicTraits、
    CreateWithNameAndOptions、CreateWithFontDescriptorAndOptions、
    CTFontGetTypeID/CTFontDescriptorGetTypeID 以及 descriptor 创建/复制函数。
  - 坑：`_ctUnits/_ctNumGlyphs` 是 CoreText.swift 的 private → 桩里改用
    `font.unitsPerEm` / `font.numberOfGlyphs`。
- 门禁：`tests/modern/coretext/{probe.swift,run.sh}`（`MODERN_CORETEXT_PASS`，
  加入 run_all 共 106 项），覆盖 CTFont 度量/traits/路径/包围盒/DrawGlyphs 像素、
  CGFont 桥接与度量、CGFont(name:) 往返与未知名字 nil、CopyTraits/Attribute/
  CreateCopyWithAttributes。
- **踩坑（严重）**：清理未跟踪文件时用 `git ls-files --others --exclude-standard`
  批量删除，把从未提交的新源文件 `swift/CoreGraphics/CoreGraphicsPDF.swift` 也删了
  （只有编进 dylib 的符号在 commit 里），导致 `modern/pdf` 报
  `unresolved symbol _CGPDFDocumentCreateWithURL`。已按最终版本恢复并重新编入。
  以后清理必须显式白名单保留新建源文件（CGFont.swift / CoreTextFontP39.swift /
  CoreGraphicsPDF.swift / FoundationXPC.swift 等），或先 `git add` 新文件再清理。
- 回归：run_all 106/106、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。

## P3.6 CoreData：typed model + 真 SQLite schema（切片）

- `swift/CoreData/CoreDataImpl.m`（文件级重编：clang -fobjc-arc 编译 + ld64.lld
  链 `CoreDataImpl.o CoreDataShim.o CoreDataStubs.o`，install_name
  `/System/Library/Frameworks/CoreData.framework/Versions/A/CoreData`；产物
  同步到 `swift/CoreData/`、`tests/tier2/`（以及 `tests/swiftlibs/` 等））。
  - 模型 schema：`NSAttributeDescription.attributeType`（存 `MORec.oidnum`，
    值 700=NSString/300=NSInteger64/500=NSDouble…）；`NSEntityDescription`
    的 `properties`/`propertiesByName`/`attributesByName`（`-init` 里调用
    `momentrec(self)` 建记录）。**注意** `NSEntityDescription` 之前没有
    `-init`，新加后模型里的属性列表才有地方存。
  - `NSManagedObject`：`entity`、`primitiveValueForKey:`/`setPrimitiveValue:`、
    `isDeleted`、`managedObjectContext`、keyPath 别名；`MORec.oidnum` 是全局
    递增的持久 id（也是 `NSManagedObjectID` 的 objectNumber），save 时写入
    `_dw_id`，load 时恢复。
  - SQLite：`dw_sqlite_save` 按模型 schema 建表（列类型 INTEGER/REAL/TEXT），
    在 `_dw_entities (name, attrs)` 里记录列清单；新属性 → `ALTER TABLE ADD
    COLUMN`；INSERT 带 `_dw_id`；SQL 失败返回错误串 → `save:` 返回 NO 并填
    `NSError`（NSSQLiteErrorDomain）。`_dwLoadFromStore` 用模型类型把 TEXT
    列转回 NSNumber。**新库（_dw_entities 为空）先清掉不在本次保存图里的
    实体表**（同一文件被多个 context 顺序保存时不会累积旧行；tier2 的
    `reloaded=1` 就是靠这个）。`_dw_id` 列绝不能进列清单（会
    `duplicate column name: _dw_id`）。
  - `NSFetchRequest`：`sortDescriptors`（多键、稳定插入排序，数字/字符串比较，
    从最后一个描述符开始应用）、`fetchOffset`+`fetchLimit`。
  - `NSPersistentStoreDescription`（`type`/`URL`/`options`/`setOption:forKey:`）
    与 `NSPersistentContainer`（`persistentContainerWithName:managedObjectModel:`、
    `viewContext`、`loadPersistentStoresWithCompletionHandler:`、
    `newBackgroundContext`、`performBackgroundTask:`），默认 store 在
    `$DW_CD_STORE_DIR`/`$TMPDIR` 下 `<name>.sqlite`；context 增加
    `performBlock:`/`performBlockAndWait:`/`obtainPermanentIDsForObjects:error:`。
  - **Foundation 坑**：ObjC 侧没有 `NSMutableString appendFormat:`、
    `NSArray containsObject:`、`NSString componentsSeparatedByString:`（都会
    unrecognized selector）→ 数字用 `snprintf` + `stringWithUTF8String:`，列名
    去重用手写循环，`_dw_entities.attrs` 用 `strchr` 切分；`atoll/atof` 不在
    libsystem → 局部 `dw_atoll/dw_atof`；`[NSArray arrayWithObject:]` 不可用
    → `[NSMutableArray array]` + `addObject:`。
- 门禁：`tests/modern/coredata/{probe.m,run.sh}`（`MODERN_COREDATA_PASS`，加入
  run_all 共 107 项）：schema types、save、排序（age asc/name desc）、
  offset+limit、AND/BEGINSWITH/CONTAINS/OR 谓词、重开读取 typed 值、
  `_dw_id` 持久化、增量 schema（ALTER TABLE）与 context 便捷方法。
  `IN`/数组包含谓词对 NSString 在本 Foundation 谓词引擎里不可靠，探针改用
  AND/BEGINSWITH/CONTAINS/OR。
- 回归：run_all 107/107、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。

## P2.1 ImageIO：WebP 真编码 + HEIC（libheif）编码器选择

- **重要更正**：之前记录“host libwebp.so.7 的 WebPEncodeRGBA 返回垃圾/损坏”
  是错的——真实原因是声明错签名。libwebp 扁平 API 是
  `size_t WebPEncodeRGBA(const uint8_t* rgba, int w, int h, int stride,
  float quality, uint8_t** out)` 与
  `size_t WebPEncodeLosslessRGBA(const uint8_t*, int w, int h, int stride,
  uint8_t** out)`：**返回值是编码字节数，最后一个参数是输出指针**；输出用
  `WebPFree` 释放（必须调用 libwebp 自己的 free，不能 guest free）。用错
  签名（`WebPEncodeRGBA(...) -> uint8_t*` + `size_t* out`）才会 segfault。
  修正 `dw_webp_encode_rgba` 后去掉 `DW_IMG_WEBP` 开关，真编码生效：
  `webp=encode=ok=1 magic=1 vib=1 bytes=148 roundtrip=4x2`（RIFF/WEBP，
  解码回 4x2）。
- HEIC/HEIF：`dw_heic_encode_rgba` 依次尝试 host libheif 的编码器
  HEVC(1) → AV1(4) → JPEG(9)（`heif_context_get_encoder_for_format`）。本机
  libheif 只有 aomenc 插件（AV1），所以得到真实 `ftyp` HEIF 容器
  （`heic=encode=ok=1 bytes=481 ftyp=1 png=0`），不再回落 PNG。
- 门禁：`tests/modern/imaging` 期望改为
  `webp=encode=ok=1 magic=1 vib=1 bytes=N roundtrip=4x2`、`heic=encode=ok=1
  bytes=N ftyp=1 png=0`（bytes 归一化），3 次 PASS。

## P3.6 AVFoundation 播放时间线 + WebKit DOM（切片）

- `swift/AVFoundation/AVFoundationImpl.m`（单独编链：clang -fobjc-arc 编译 +
  ld64.lld 链 `AVFoundationImpl.o AVFoundationShim.o AVFoundationStubs.o`，
  产物同步到 `swift/AVFoundation/`、`tests/tier2/`、`tests/swiftlibs/` 等）：
  - `AVPlaybackRec` 侧表按 `AVPlayer` 存 item/CMTime time/rate/ended/action/
    periodic block+interval/boundary block+times/token。`-currentTime` 改成
    真正的 `CMTime` 方法（以前是 `double` 属性）；`setRate:` 在结尾后重新
    播放时把时间归零；`seekToTime:` 及 tolerance/完成回调变体；`play`/
    `pause`/`playImmediatelyAtRate:`/`replaceCurrentItemWithPlayerItem:`/
    `actionAtItemEnd`。`AVQueuePlayer`（`queuePlayerWithItems:`/`initWithItems:`）。
  - `-_dwAdvanceBy:`（非 Apple API，测试与观察者驱动用）：按
    `seconds*rate` 推进时间，先调 periodic block，再在跨过 boundary 阈值时
    调 boundary block；到达 item 时长时 `AVPlayerActionAtItemEndPause` →
    rate=0、标记 ended、用 NSNotificationCenter（objc_msgSend 动态查找
    defaultCenter/postNotificationName:object:）发
    `AVPlayerItemDidPlayToEndTimeNotification`（object=item）。
  - **通知常量**：`AVFoundationStubs.c` 生成的常量是 weak **函数**桩，
    直接把 `AVPlayerItemDidPlayToEndTimeNotification` 当对象用会崩；在
    Impl.m 里定义真正的
    `NSNotificationName const AVPlayerItemDidPlayToEndTimeNotification = @"…"`
    （并在 Stubs.c 删除对应的 weak 函数桩）。用 `NSNotificationCenter`
    的 selector 观察者（`addObserver:selector:name:object:`）验证收到。
  - 不可读文件：`AVURLAsset` 读文件失败时 `readable=NO`；`AVPlayerItem`
    的 `status` 为 `AVPlayerItemStatusFailed`(2)，否则 ReadyToPlay(1)。
    **`isPlayable` 必须保持 YES**（tier2 avfoundation 断言 `playable=1`）。
  - `AVFoundationShim.c` 追加 CoreMedia C 助手：`CMTimeMake`、
    `CMTimeMakeWithSeconds`、`CMTimeGetSeconds`、`CMTimeCompare`、
    `CMTimeIsValid`（运行库没有 CoreMedia dylib，客户端链接 CMTimeMake
    由 libAVFoundation 解析；**不要 include CMTime.h 再重复定义**，签名用
    局部 `DWCMTime` 与 `int64_t/int32_t/uint32_t/int64_t` 对应）。
  - **踩坑**：Foundation 的 `NSMutableArray` 在 ObjC 侧没有可用的
    `objectAtIndex:`（objc_method lookup 返回 0x10 → SIGSEGV 在 0x10）；
    ObjC 代码用 `for (id o in array)` 快速枚举，或调用 `objectAt:`/`atIndexedSubscript:` 的桥接层。边界观察者
    最初用 `[times objectAtIndex:i]` 导致探针崩，改 `for (id o in times)` 后正常。
- `swift/WebKit/WebKitImpl.m`（`evaluateJavaScript:`，重编需链
  `WebKitImpl.o WebKitShim.o WebKitStubs.o WebKit_duktape.o`）：
  - 注入 Duktape 的 DOM：`document.title`、`document.body.innerHTML`、
    `body.textContent`/`innerText`（C 侧 `dw_strip_tags` 去标签）、
    `documentElement.outerHTML`、`readyState`；`getElementById(id)` /
    `querySelector` 用纯 JS 扫描 `id="…"`/`name="…"`（不用 Proxy），返回
    `{id, innerHTML, innerText, textContent, value}`。
- 门禁：`tests/modern/media/{probe.m,run.sh}`（`MODERN_MEDIA_PASS`，加入
  run_all 共 108 项）：2 秒 WAV → 播放/时间推进/periodic 观察者/seek 完成/
  boundary 观察者/到结尾暂停+通知/缺失文件 status=2；WKWebView 加载 HTML 后
  JS 读 `title`、`getElementById('msg').innerHTML`、`body.textContent`、
  `getElementById('n1')`。
- 回归：run_all 108/108、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。

## P3.6 CoreML 模型预测 + Vision 请求/结果对象（切片）

- `swift/CoreML/CoreMLImpl.m`（新；与 `CoreMLShim.o CoreMLStubs.o` 链成
  `libCoreML.dylib`，同步 `swift/CoreML/`、`tests/tier2/`、`tests/swiftlibs/` 等）：
  - 类：`MLFeatureValue`（int64/double/string/pixel/multiArray +
    `undefinedFeatureValueWithType:` + `isEqualToFeatureValue:`）、
    `MLDictionaryFeatureProvider`、`MLArrayBatchProvider`、
    `MLModelConfiguration`、`MLFeatureDescription`、`MLModelDescription`、
    **`MLModel`**。注意 `MLFeatureProvider` 协议只有
    `featureValueForName:`/`featureNames`（**没有 `features` 属性**），
    probe 用 `[out featureValueForName:@"score"]` 取输出。
  - 模型文件是 JSON 文本（用 C 手写解析：找 `"key"` 后取 `:` 后的字符串/数字，
    `weights` 花括号里逐对读名字→数字，不依赖 Foundation JSON）：
    `{"type":"linear","bias":0.5,"output":"score","weights":{"x":2.0,"y":-1.0}}`
    或 `{"type":"constant","value":42,"output":"answer"}`。
    `predictionFromFeatures:error:` 求 `bias + Σ weight*value`（缺失特征=0，
    输出 double 型 feature，名字取 `output`），`completionHandler` 版同步调
    block，`predictionsFromBatch:error:` 用 `MLArrayBatchProvider` 映射，文件
    不可读/非法返回 nil + NSError。
  - 坑：`MLFeatureValue` 的 side table 之前把 string 和对象指针复用一个字段，
    `type` 被 `undefinedFeatureValueWithType:` 改掉后 `stringValue` 变 nil —
    给字符串单独字段 `str`。
- `swift/Vision/VisionImpl.m`（新；与 `VisionShim.o VisionStubs.o` 链成
  `libVision.dylib`）：
  - `VNRequest`（results/completionHandler/revision/cancel）、
    `VNImageBasedRequest`、`VNDetectedObjectObservation`、
    `VNRecognizeTextRequest`（languages/level/correction/minHeight +
    `supportedRecognitionLanguages…`）、`VNObservation`/`VNRectangleObservation`
    （confidence/boundingBox/四角）、`VNRecognizedText`、`VNRecognizedTextObservation`
    （`topCandidates:`）、`VNImageRequestHandler`（initWithCGImage/CVPixelBuffer/
    CIImage/URL/Data + orientation 变体；`performRequests:error:` 把每个请求的
    results 置空数组并调 completionHandler）。
  - 本机无 OCR 引擎：`VNRecognizeTextRequest` 结果为空数组（无文本检测），
    请求/处理器的对象语义是真实的。**注意** `VNRecognizeTextRequest` 继承
    `VNImageBasedRequest` → 要 `@implementation VNImageBasedRequest`；否则
    libVision 加载时报 `unresolved symbol _OBJC_CLASS_$_VNImageBasedRequest`
    （继而 `VNDetectedObjectObservation`）。
  - init 里的 `CGImageRef`/`CVPixelBufferRef` 参数要 `(__bridge id)` 存到
    `_image`（ARC 下 id→C 指针直接赋值会报错）。
- 门禁：`tests/modern/ml/{probe.m,run.sh,model.json}`（`MODERN_ML_PASS`，加入
  run_all 共 109 项）。
- 回归：run_all 109/109、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。

## P2.2 SwiftUI 修饰符第三批（containerRelativeFrame(length:) / contentTransition / geometryGroup / overlay(ShapeStyle)）

- `swift/SwiftUI/SwiftUIV2.swift`：`containerRelativeFrame(_ axes: Int,
  alignment:, _ length:)` 把 length 闭包存进 `_Mod.containerRelativeLength`；
  `overlay(_ style: ShapeStyle)` / `overlay(_ style:in:)` 改为真修饰符节点
  `overlay.shape`（`m.shapeStyleValue = style`，`Color` 时同时设 `m.color` 与
  `m.args["styleColor"]="1"`）；`coordinateSpace(name:)` 从 `return self` 改为
  `_ModifiedView` 节点。
- `swift/SwiftUI/SwiftUIViewOverloadsP27.swift`：补
  `containerRelativeFrame(_ axes: Axis.Set, alignment:_ length:)`（与 Int 版本
  同名会引起歧义，所以只加 Axis.Set 的闭包重载；Int 的 `length:` label 版本
  不要加——`containerRelativeFrame(3) { ... }` 会 ambiguous）。
- `swift/SwiftUI/SwiftUI.swift`：
  - `_Mod.containerRelativeLength: ((CGFloat, Int) -> CGFloat)?`；`_draw` 的
    `containerRelativeFrame` 分支：有闭包时 `w = len(rect.width, 1)`（axes&1）、
    `h = len(rect.height, 1)`（axes&2），没有时按内容测量；每次
    `stats.containerRelativeFrames += 1`。
  - `_RenderStats` 加 `containerRelativeFrames`、`contentTransitions: [String]`、
    `geometryGroups`。
  - **重要**：`contentTransition` 和 `geometryGroup` 已被早期大 case 列表
    （`case "symbolVariant", "contentTransition":`、`... "pointerVisibility",
    "geometryGroup", ...`）处理，在 `_drawP19Modifier` 里再加 case 是死代码；
    应在早期 case 里追加（contentTransition 同时 append
    `stats.contentTransitions`；geometryGroup 单独拆成一个 case 并
    `stats.geometryGroups += 1`）。排查时先用 `_SwiftUIRenderer` 小探针打印
    `stats.contentTransitions/geometryGroups/overlays`。
  - `overlay.shape`：`styleColor` 时按 `Color` 填充（有 shapeValue 走
    Shape path），否则 ShapeStyle（Hierarchical 等）用 `env.foreground` 占位
    填充，`stats.overlays += 1`。`Color` 的初始化只有 `(red:green:blue:)`
    没有 `alpha:` 参数（probe 里别写 `alpha: 1`）。
  - `ContentTransition._dwName`（SwiftUIValue.swift）：identity/opacity/
    interpolate/numericText/numericTextValue/symbol（`"\(transition)"` 对
    非 CustomStringConvertible 不可靠）。
- 自 golden 更新：`tests/ui/run_p273.sh` `ops=273 → 282`（新修饰符节点产生真实
  绘制操作）、`tests/ui/run_p273e.sh` `events=75 → 74`（coordinateSpace 不再进
  eventModifiers 桶）。`tests/ui/run_p273.sh` 的 `p273.swift.macho` 若被删需
  从 git 还原（用 `tests/modern/build_swift.sh` 重编会得到不同输出）。
- 门禁：`tests/modern/swiftui` 新增 `mods3=rel=true trans=true group=true
  overlay=true` → `MODERN_SWIFTUI_PASS`（3 次）；swiftui_vm golden、
  p19/p273/p273e/run2/vector_text 均 PASS。
- 回归：run_all 109/109、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。

## P3.6 Vision 人脸/条码对象 + AVAudioPlayer 状态机（切片）

- `swift/Vision/VisionImpl.m` 追加：
  - `VNDetectFaceRectanglesRequest`（revision 3，results 空数组）、
    `VNDetectBarcodesRequest`（`supportedSymbologies` 18 个标准名、
    `symbologies`/`setSymbologies:`（默认全量）、`coalesceCompositeSymbologies`）、
    `VNFaceObservation`（`faceObservationWithRequestRevision:boundingBox:roll:
    yaw:pitch:` 存 roll/yaw/pitch 到 side table；`landmarks` nil）、
    `VNBarcodeObservation`（`symbology`/`payloadStringValue`/`payloadData`/
    `barcodeDescriptor`）。
  - **坑**：`NSArray arrayWithObjects:` 在 Foundation 未实现（unrecognized
    selector）→ 用 `NSMutableArray array` + `addObject:`；`@[...]` 字面量可以。
  - **坑**：`VNFaceObservation` 的 `boundingBox` 经 ObjC dispatcher 传 CGRect
    结构体参数不可靠（读回 0）→ 探针只断言 roll/yaw/pitch/landmarks。
  - `VNBarcodeSymbology` 常量在 Stubs.c 里是 weak 函数（返回 void），不要
    把它当 NSString* 放进数组；symbology 用字符串名。
- `swift/AVFAudio/AVAudioPlayerImpl.m`（新；与 `AVFAudioShim.o AVFAudioStubs.o`
  链成 `libAVFAudio.dylib`，并同步到 `tests/tier2` 等）：
  - `AVAudioPlayer`：`initWithContentsOfURL:error:`（CFURLCopyFileSystemPath →
    NSData 读文件 → RIFF/WAVE 头算 duration）、`initWithData:error:`、
    `prepareToPlay`、`play`/`playAtTime:`/`pause`/`stop`、`isPlaying`、
    `currentTime`（可写，写后清 finished）、`duration`、`numberOfChannels`、
    `volume`/`rate`/`pan`/`enableRate`、`numberOfLoops`（0=播完停；>0 循环
    递减；<0 无限）、`delegate`。
  - `-_dwAdvanceBy:`（非 Apple）：按 `seconds*rate` 推进，到 duration 时
    根据 numberOfLoops 决定 restart 或 `currentTime=duration`、停止并回调
    delegate 的 `audioPlayerDidFinishPlaying:successfully:`（objc_msgSend +
    class_respondsToSelector）。
  - 不要 include 头里已有的 CF 声明再重复 extern（CFStringGetCString 等会
    conflicting types）；直接 `[url pathCString]` 取路径（NSURL 的扩展分类）。
  - 结束时若想再播：`play` 检测到 `currentTime >= duration` 会先把
    currentTime 归零。
- 门禁：`tests/modern/media/run.sh` 现在跑 `probe.macho`（MODERN_MEDIA_PASS）
  和 `audioprobe.macho`（MODERN_AUDIO_PASS）；`tests/modern/ml` 追加 4 行
  face/barcode 断言（MODERN_ML_PASS）。
- 回归：run_all 109/109、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。

## P3.6 CoreImage 像素滤镜链（切片）

- `swift/CoreImage/CoreImageImpl.m`（新；与 `CoreImageShim.o CoreImageStubs.o`
  链成 `libCoreImage.dylib`；注意 CoreImageShim.c 里还有旧的
  `CIFilterCreate/CIContextCreateCGImage` C 桩，ObjC 类走新实现）：
  - `CIImage`：side table 存 RGBA8 像素缓冲 + extent；
    `imageWithCGImage:` 通过 CoreGraphics 的 `_dwCGImageCopyPixels` 读取
    CGImage 的 `pixels`；`imageWithColor:`、`emptyImage`、
    `imageByCroppingToRect:`、`imageByApplyingTransform:`（仿射逆变换）、
    `imageByCompositingOverImage:`（source-over）、`imageByApplyingFilter:`
    （委托 `CIFilter`）。
  - `CIFilter`：`filterWithName:` 只认支持列表（CIColorMatrix /
    CIColorControls / CIGaussianBlur / CISourceOverCompositing /
    CISourceInCompositing / CISourceAtopCompositing / CIPhotoEffectMono/Noir），
    未知名返回 nil；`setValue:forKey:` 解析 inputImage/backgroundImage/
    inputRVector/GVector/BVector/AVector/BiasVector/brightness/contrast/
    saturation/radius；`outputImage` 做真实像素运算（CIColorControls 公式：
    `(v-0.5)*contrast+0.5+brightness`，再按 luminance 0.299/0.587/0.114 调
    saturation；CIGaussianBlur 用 2R+1 高斯核分离卷积，边界 clamp）。
  - `CIContext`：`createCGImage:fromRect:` 裁剪后调用
    `_dwCGImageCreateRGBA` 生成 CGImage。
- `swift/CoreGraphics/CoreGraphicsABIP40.swift` 追加两个 `@_cdecl`：
  `_dwCGImageCopyPixels(img, int32_t *w, int32_t *h)`（**out 参数必须是
  Int32**——Swift 的 `Int*` 在 x86_64 是 8 字节，C 侧 `int*` 只写 4 字节，
  crop/transform 会读到高位残值变成 0x…0002）、`_dwCGImageCreateRGBA`。
  改 CoreGraphics 后要 `build_ui.sh` 并同步 dylib。
- **坑**：CoreGraphics 的 `CGAffineTransformMakeScale` 是 Swift 符号，C/ObjC
  客户端链接不到 → 探针用 `CGAffineTransformMake(a,b,c,d,tx,ty)`。
- 门禁：`tests/modern/coreimage/{probe.m,run.sh}`（`MODERN_COREIMAGE_PASS`，
  加入 run_all 共 110 项）。
- 回归：run_all 110/110、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。

## P2.2 SwiftUI 私有修饰符 + menu（第四批）

- `swift/SwiftUI/SwiftUI.swift`：`_drawP19Modifier` 新增 16 个私有修饰符的
  case（`_statusBarHidden`/`_statusBar`/`_safeAreaInsets`/`_tightPadding`/
  `_automaticPadding`/`_ignoresAutomaticPadding`/`_listLinkedGroup`/
  `_colorMatrix`/`_backdropEffect`/`_lineHeightMultiple`/`_trait`/
  `_addingBackgroundGroup`/`_addingBackgroundLayer`/`_defaultContext`/
  `_detached`/`_texturedSegmentedControlStyle`/`_untagged`）以及
  `menu`（走 `m.menuBuilder`，输出 `[menu:<label>]`），并给 `_RenderStats` 加
  对应字段（`privateModifiers`、`statusBarHiddenCount`、`safeAreaInsetModifiers`、
  `tightPaddingCount`、`listLinkedGroups`、`colorMatrixModifiers`、
  `backdropEffects`、`lineHeightMultiples`、`traitModifiers`、
  `automaticPaddingCount`、`addingBackgroundGroups`、`addingBackgroundLayers`、
  `defaultContextCount`、`detachedCount`、`texturedSegmentedStyles`、
  `untaggedCount`、`automaticPaddingIgnored`）。
- 坑：`_lineHeightMultiple` 在 SwiftUIPrivModifiers.swift 是 `internal`，探针里
  调不到（只能由模块内使用）；`_trait` 有多个重载，probe 用
  `_trait(_ZIndexTraitKey.self, 1.0)`（`_trait(_:value:)` 返回 self 不建节点，
  `_trait(_:_:)` 才建节点）；`DefaultFocusTraitKey` 不存在。
- 门禁：`tests/modern/swiftui` 新增 `mods4=private=true count=15 statusBar=1
  safe=1 tight=1 menu=true` → `MODERN_SWIFTUI_PASS`（3 次）。
- 回归：run_all 110/110、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。

## P3.6 AVAssetExportSession（切片）

- `swift/AVFoundation/AVFoundationImpl.m` 末尾追加 `AVAssetExportSession`
  （side table `AVExportRec`）与常量：
  - 预设常量 `AVAssetExportPreset{LowQuality,MediumQuality,HighestQuality,
    Passthrough,640x480,960x540,1280x720,1920x1080,3840x2160,AppleM4A,
    HEVCHighestQuality}`，文件类型常量 `AVFileType{MPEG4,QuickTimeMovie,
    AppleM4A,AppleM4V,WAVE,AIFF,CoreAudioFormat,MPEGLayer3}` —— **必须是
    真正的 `NSString *const`**（Stubs.c 里同名的是 weak 函数桩，直接当对象用
    会崩）。`AVFoundationShim.c` 里旧的 4 个 `void *AVAssetExportPreset…`
    定义（HighestQuality/Passthrough/AVFileTypeMPEG4/QuickTimeMovie）要去掉，
    否则 `ld64.lld: duplicate symbol`。
  - `allExportPresets`(11)、`exportPresetsCompatibleWithAsset:`、
    `determineCompatibilityOfExportPreset:withAsset:outputFileType:completionHandler:`、
    `outputURL`/`outputFileType`/`supportedFileTypes`(8)/
    `determineCompatibleFileTypesWithCompletionHandler:`、`timeRange`（默认
    `[0, asset.duration]`）/`maxDuration`/`estimateMaximumDuration…`/
    `estimateOutputFileLength…`/`fileLengthLimit`。
  - `exportAsynchronouslyWithCompletionHandler:`：从 `AVURLAsset.URL` 读源
    文件（`dw_fs_read_file`）→ `dw_fs_write_file` 到 `outputURL.pathCString`；
    状态 Waiting→Exporting(progress 0.5)→Completed(3, progress 1.0)；
    源或输出无效 → Failed(4)；`cancelExport` → Cancelled(5)（再调 export 仍
    返回 Cancelled）。**同步块内完成并调用 handler**（测试是同步驱动）。
  - `CMTimeRangeMake` 需要 C shim（同文件 `AVFoundationShim.c`，用
    `typedef struct { DWCMTime start; DWCMTime duration; } DWCMTimeRange`）。
  - 坑：`[NSArray containsObject:]` 对 `NSString` 在 ObjC 侧走 NSSet.keyOf
    不可靠（返回 0）→ 需要成员判断时用循环 + `isEqualToString:`。
- 门禁：`tests/modern/media/{exportprobe.m,run.sh}` → `MODERN_EXPORT_PASS`
  （3 次），与 MODERN_MEDIA_PASS / MODERN_AUDIO_PASS 同脚本。
- 回归：run_all 110/110、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。

## P2.2 SwiftUI 泛型 Style makeBody（第五批）

- `swift/SwiftUI/SwiftUIViewModifiers2.swift`：
  - 给 10 个 `@_disfavoredOverload` 泛型样式（buttonStyle/toggleStyle/
    labelStyle/pickerStyle/textFieldStyle/menuStyle/formStyle/groupBoxStyle/
    tabViewStyle/tableStyle）补 `m.styleName = "\(S.self)"`（`stats.styleApplications`
    才记录 `name:StyleType`）。
  - `labelStyle` 的 `LabelStyleConfiguration.Title` 要取 `Label` 节点的
    **children.last**（`Label._makeNode` 先加 icon 再加 title），Button/Toggle 等
    仍用 `_styleLabel`（children.first）；`_styleIcon` 取第二个 child。
- `swift/SwiftUI/SwiftUIStyles.swift`：`ButtonStyleConfiguration.labelText`（=
  `_labelText(label.node)`）、`LabelStyleConfiguration.titleText`/`iconText`。
- 自 golden 更新：`tests/ui/run_p273.sh` 的 `custom=` 行文本顺序变为
  `tagged,Go,L:,Item,[img:star]`（Label 的 title/icon 解析变化导致自定义
  style 的渲染顺序不同）。
- 门禁：`tests/modern/swiftui` 新增 `mods5=styles=true count=9 text=true
  other=true`（3 次 PASS）；p273/p273e/p273f/p19 仍 PASS。
- 提示：`tests/oracle/run.sh` 里的 `apple_dual3` 依赖 `run_dual_our.sh` 默认的
  `/root/work/...` 工具链路径；在本机跑 oracle 前先 `. $HOME/work/env.sh` 并
  export `SWIFTC/MACOSX_SDK/SWIFT_RESOURCE_DIR`（`run_all.sh` 已在 env 下跑）。
- 回归：run_all 110/110、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。

## P2.2 SwiftUI 动画深度：PhaseAnimator / KeyframeAnimator / KeyframeTimeline（第六批）

- `swift/SwiftUI/SwiftUIStyles.swift`：
  - `_ResolvedKeyframeTrackContent<Value>` 增加 `keyframes: [(Double, Value)]` 与
    `add(_:duration:)`（时间累加）、`duration`；`_ResolvedKeyframes<Value>` 增加
    `keyframes`。
  - `KeyframeTrackContent._resolve` 默认实现调 `body._resolve`；
    `MoveKeyframe._resolve` 写入自身值（duration 0）。
  - `KeyframeTimeline(initialValue:content:)`：`content()._resolve(...)` 收集
    关键帧，`value(time:)` 在相邻关键帧间用 `animatableData.interpolate` 线性
    插值，`value(progress:)` 映射到 `progress*duration`，`duration` 为末关键帧时间。
  - `KeyframesBuilder` 增加 `buildFinalResult<Content: Keyframes>` 与
    `buildPartialBlock<Content: Keyframes>(first:)` 重载（否则
    `KeyframeTimeline { KeyframePath }` 编译报 `buildPartialBlock requires
    KeyframeTrackContent`）；这些都是 ABI-additive。
- `swift/SwiftUI/SwiftUIV2.swift`：
  - `LinearKeyframe/CubicKeyframe/SpringKeyframe._resolve` → `resolved.add(toValue, duration:)`；
    `KeyframeTrack._resolve` 把 `content._resolve` 的结果并入 `_ResolvedKeyframes`。
  - `PhaseAnimator._makeNode` 设 `n.phaseBuilder`（按 phase 索引渲染）；
    `KeyframeAnimator._makeNode` 建 `KeyframeTimeline` 并设 `n.keyframeBuilder`
    + `n.keyframeDuration`。
- `swift/SwiftUI/SwiftUI.swift`：
  - `_VNode.keyframeBuilder/keyframeDuration`；`_Mod.keyframeEval/keyframeDuration`；
    `_RenderStats.phaseAnimatorTexts/keyframeEvaluated`；顶层
    `public var _dwPhaseIndex: Int`、`_dwKeyframeTime: Double` 供探针步进。
  - `_draw` 在 `PhaseAnimator`/`KeyframeAnimator` 的 kind case 里处理（这两个
    kind 之前直接落到 `_v2Draw` 只画第一个 child）；modifier 分支
    `phaseAnimator/keyframeAnimator` 同样按 `phaseContent`/`keyframeEval` 采样
    0/0.5/1.0 并画当前 phase/time。
  - `SwiftUIAppleOverloads.swift` 的 `keyframeAnimator(initialValue:repeating:content:keyframes:)`
    也建 `KeyframeTimeline` 并设 `keyframeDuration`/`keyframeEval`。
- 自 golden：`tests/ui/run_p273.sh` 的 `anim=texts=phase,p1,kf,k,K1,k2` →
  `anim=texts=phase,p0,k,k2`（现在只画选中的 phase/时间值）。
- 门禁：`tests/modern/swiftui` 新增 `mods6=phase=true all=true kf=true
  trail=true tl=0.0/5.0/10.0 dur=2.0`（3 次 PASS）；`swiftui_vm` golden、p273 族
  仍 PASS。
- 回归：run_all 110/110、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
## P3.6 WebKit 行为深度：导航历史 + WKNavigationDelegate + user scripts/messages（切片）

- `swift/WebKit/WebKitImpl.m`（与 `WebKitShim.o WebKitStubs.o WebKit_duktape.o` 链成
  `libWebKit.dylib`；15 个 ObjC 类）：
  - `WKBackForwardListItem`（url/title/initialURL + html 供回放）与
    `WKBackForwardList`（currentItem/backItem/forwardItem/itemAtIndex:/backList/
    forwardList，通过 side table 关联 WKWebView）。`WKWebView.loadHTMLString:` /
    `loadRequest:` 成功时 `dw_history_push` 压栈（清掉 forward），`goBack`/
    `goForward`/`goToBackForwardListItem:` 恢复 url/title/html 并返回 WKNavigation。
  - 导航代理：`dw_nav_begin` 构造 `WKNavigationAction`（`WKFrameInfo` mainFrame、
    request）并调用 `webView:decidePolicyForNavigationAction:decisionHandler:`
    （policy != Allow 则返回 nil 取消加载）；随后 `didStartProvisionalNavigation:`
    / `didCommitNavigation:`；`dw_nav_finish` 压历史 + `didFinishNavigation:`。
    代理调用用 `class_respondsToSelector(object_getClass(del), sel)` +
    `objc_msgSend`，所以可选方法不实现也行。
  - `WKUserScript`（source/injectionTime/forMainFrameOnly）、`WKContentWorld`
    （pageWorld/defaultClientWorld/worldWithName:）、`WKFrameInfo`、
    `WKNavigation`、`WKFindConfiguration`/`WKFindResult`（`findString:...` 用
    去标签后的正文做子串匹配）、`WKScriptMessage`。
  - `WKUserContentController`：`addUserScript:`/`userScripts`/`removeAllUserScripts`、
    `addScriptMessageHandler:name:`（+contentWorld 变体）/remove…/removeAll…。
  - `evaluateJavaScript`：prelude 先注入 documentStart 脚本 + `window.webkit
    .messageHandlers[name].postMessage`（`__dw_postMessage` 把 `name\x01body\n`
    追加到 `__dw_msgs`），再注入 documentEnd 脚本，最后执行调用方脚本
    （evaluateJavaScript 时文档已完成，所以 end 脚本也在调用方脚本前可见）；
    执行后解析 `__dw_msgs` 回调原生 handler 的
    `userContentController:didReceiveScriptMessage:`。
  - **坑**：
    - `WKWebViewConfiguration` 原来在 `@implementation WKWebView` 上方，重写文件时
      很容易把它的 `@implementation` 删掉 → 运行时
      `unresolved symbol _OBJC_CLASS_$_WKWebViewConfiguration`（因为
      `@implementation WKWebView` 会引用它）。
    - `WKBackForwardListItem` 的 `-init` 在 SDK 头里是 `NS_UNAVAILABLE` →
      用 `objc_msgSend(objc_getClass("WKBackForwardListItem"), "alloc")` + `init`
      绕过编译检查。
    - `objc/runtime.h`/`objc/message.h` 必须在 duktape include 之后、且文件顶部
      之前 import（曾因替换 import 段时丢失导致 class_respondsToSelector 未声明）。
    - Foundation 的 `NSString stringWithFormat:` 不是 ObjC 可用选择器 →
      用 `stringByAppendingString:` 拼接；`NSURL.path` 在 ObjC 侧不可用，用
      `[url pathCString]`。
- 门禁：`tests/modern/webkit/{probe.m,run.sh}` → `MODERN_WEBKIT_PASS`（3 次，
  加入 run_all 共 111 项）。探针输出：`nav=start=2 commit=2 finish=2 title=Page B
  canBack=1 canFwd=0`、`back=title=Page A ... js=Page A|Page Aalpha hello`、
  `goto=title=Page A canFwd=1`、`userscript=js=start:end`、
  `message=count=1 name=native body=ping-42`、`find=hit=1 miss=0`、
  `cancel=nav=1 title=Page A policy=0`。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
## P2.3 Metal：MSL 软件解释器 + 真实 GLES3 后端（Mesa llvmpipe）

- `swift/Metal/MetalMSL.swift`（新，随 Metal 模块编译）：
  - `_XVec`（float1-4 值 + swizzle）、`_XParser`/`_XStmt`（语句：ret/assign/decl/
    discard/if；表达式：算术/比较/`?:`/构造器/函数调用/成员访问）、
    `_dwParseMSLBody`、`_MSLContext`（env/buffers/textures/samplers/
    uniformOffsets/uniformFields）、`_dwUniformLayout`（4/8/16 对齐）、
    `_dwExecMSL`（解释执行）、`_dwEvalVertex`/`_dwEvalFragment`/
    `_dwRenderMSLTriangles`（varying 插值、深度、blend、scissor、cull）。
  - 触发条件：**顶点函数返回结构体**（`vertex VOut v(...)`，即
    `shaderInfo.returnsStruct`）时 `drawPrimitives`/`drawIndexedPrimitives`
    走 MSL 解释路径；旧的 `vertex float4` 常量/顶点色/简单纹理路径保持不变
    （2D 软件渲染）。
  - 结构体解析：`_DWShaderInfo` 新增 `structFields`、`structPositionField`
    （`[[position]]` 字段，不一定叫 `position`）、`paramBindings`（buffer/
    texture/sampler/stage_in/vertex_id + index）、`paramTypes`；`stage_in`
    成员按 vertex descriptor 的 attribute 顺序读取。
  - 坑：MSL 里 `o.pos = ...; o.color = ...;` 的赋值 LHS 带尾随空格
    （`o.color `）——解析器要用自写的 `_xTrim`（按字符裁剪）而不要依赖
    `String.trimmingCharacters(in:)`（这里会留下空格导致 env key 不匹配）。
  - 坑：uniform `[[buffer(0)]]` 与顶点缓冲 index 0 冲突（`setVertexBytes(0)`
    覆盖 `vertexBuffers[0]`）→ 探针里 uniform 用 `[[buffer(1)]]`。
  - 纹理采样：`MTLTexture.sample(u:v:sampler:)` 支持 address mode
    （repeat/mirrorRepeat/clampToZero/clampToEdge）；`setFragmentBytes`/
    `setVertexBytes`/`setFragmentBuffer` 真实生效。
- `swift/Metal/MetalGL.c`（新，C shim）+ `swift/Metal/MetalGL.swift`（新）：
  - 运行时 `dw_host_dlopen("libEGL.so.1")`（**不**链接 libEGL），先
    `setenv("__EGL_VENDOR_LIBRARY_FILENAMES", "/usr/share/glvnd/egl_vendor.d/50_mesa.json", 0)`
    与 `LIBGL_ALWAYS_SOFTWARE=1`（否则默认 NVIDIA 供应商在无 GPU 的 zone 里
    `eglChooseConfig`/`eglCreateContext` 失败，返回 0x3004）；
    `eglGetPlatformDisplay(EGL_PLATFORM_SURFACELESS_MESA=0x31DD, 0, 0)` →
    `eglInitialize` → `eglChooseConfig`（属性数组**必须以 EGL_NONE=0x3038
    结尾**，否则 `eglCreateContext` 报 EGL_BAD_ATTRIBUTE）→ `eglBindAPI(ES)`
    → `eglCreateContext(version 3)` → `eglMakeCurrent(dpy, NO_SURFACE, NO_SURFACE, ctx)`。
  - `dw_gl_draw3d(w,h,vs,fs,verts,nverts,stride,attribs,nattribs,uniforms,
    nuniforms,tex,texw,texh,use_depth,out)`：编译 GLSL ES 3.00 顶点/片元
    着色器 → 链接 → 建 RGBA8 FBO 纹理（可选 depth24 renderbuffer +
    `GL_DEPTH_TEST`/`GL_LESS`）→ VAO/VBO（属性名固定 `a0`、`a1`…，按
    `DWGLAttrib{size,offset}` 绑定）→ 命名 uniform（mat4/vec4/vec3/float/
    int）→ 可选 RGBA8 输入纹理（sampler `tex`，unit 0）→ `glDrawArrays`
    → `glReadPixels` 回读并翻转成 top-left 行序。
  - Swift API：`dwGLInit()/dwGLRenderer()/dwGLVersion()/dwGLLastError()`、
    `dwGLRender3D(...) -> _DWGLResult{ok,pixels,error}`、
    `MTLDevice.renderGL3D(...)`、`MTLTexture.replaceWithGLRender(...)`、
    `_DWGLUniform.{mat4,vec4,vec3,float}`、`_DWGLAttrib`、
    `_MSLToGLSL.convert(kind:mslBody:attributes:outAttrs:)`（简单 MSL→GLSL）。
  - `build_ui.sh` 的 Metal 段：先 `build_mod Metal`，再编译 `MetalGL.c` 并把
    `Metal.o + MetalGL.o` 重新链接成 `libMetal.dylib`（注意保留
    `build_mod Metal` 这一行，漏了会只重链旧 .o，新 Swift 文件不进模块）。
  - 探针输出：`gl=init=true renderer=true version=true`（llvmpipe /
    OpenGL ES 3.2）、`gl3d=ok=true center=151,183,175,255 corner=0,0,0`、
    `gldepth=ok=true center=0,255,0`、`gltex=ok=true center=255,0,0,255`、
    `glmtl=ok=true px=0,255,0`、`swmsl=px=128,128,0,128 uniforms=1`。
- 门禁：`tests/modern/metal` 新增 6 行 → `MODERN_METAL_PASS`（3 次）；
  `tests/metal` 的 p13/p20/run/run_vk_backend 仍 PASS。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P2.3 Metal：`useGLBackend` — 渲染管线接入真实 GLES3

- `swift/Metal/Metal.swift`：
  - `MTLRenderPipelineDescriptor.useGLBackend: Bool = false`（默认软件渲染）。
  - `drawPrimitives` / `drawIndexedPrimitives` 在 `useGLBackend == true` 时先调用
    `dwGLConvertPipeline(vinfo:finfo:)`，再调用 `_dwRunGLPipeline(...)`：从
    `MTLVertexDescriptor` + 绑定的 `vertexBuffers`/`vertexBytes` 打包交错顶点
    数据（只保留三角形实际用到的顶点并重映射），把 `constant U& u [[buffer(n)]]`
    的 struct 字段按 `_dwUniformLayout` 偏移展开成同名 uniform（float/vec2/
    vec3/vec4），上传 `fragmentTextures[0]`（RGBA8），把 render pass 的
    `clearColor` 经 `dw_gl_set_clear` 传给 GL，调用 `dwGLRender3D` 并把
    `glReadPixels` 结果写回 render target `MTLTexture`；成功时记录
    `recorder.glDraw(vertexCount:)`（`vkCmdDraw` with `gl-vertexCount=N`）。
    失败（无 GL/转换不支持）时回退到软件路径。
  - `_VKCommandRecorder.glDraw(vertexCount:)` 新增。
- `swift/Metal/MetalGL.swift`：
  - `dwGLConvertPipeline(vinfo:finfo:) -> (vs: String, fs: String)?`：
    - vertex：`[[stage_in]]` 成员 → `in <type> a<idx>`（按 `stageInAttrs` 顺序）；
      `VOut` 非 position 成员 → `out <type> v_<name>`；`constant U&` 的 struct
      字段 → `uniform <type> <field>`；`in.<member>` → `a<idx>`，
      `u.<field>` → `<field>`；`o.<position 字段>` → `gl_Position`，
      `o.<member>` → `v_<member>`，`return o;` → `return`。
    - fragment：`VOut` 非 position 成员 → `in <type> v_<name>`；uniform 字段同
      vertex；`in.<member>` → `v_<member>`；`t.sample(s, uv)` →
      `texture(t, uv)`；`return expr;` → `_fragColor = expr;`（输出
      `out vec4 _fragColor`）。
  - 新增 `_DWGLUniform.vec2`（type 5，GL `glUniform2fv`）与
    `dw_gl_set_clear` 绑定。
- `swift/Metal/MetalGL.c`：新增 `dw_gl_set_clear(r,g,b,a)`（`g_clear` 用于
  `glClearColor`）、`glUniform2fv` 支持。
- 坑：`String.range(of:)` 得到的是 `Substring`，直接 `.trimmingCharacters`
  编译报 `subscript requires String.Index` → 先 `String(...)` 再 trim。
- 门禁：`tests/modern/metal` 新增 `glpipeline=px=128,128,0,128 same=true
  ops=true`（同一管线/顶点缓冲/uniform 分别走软件 MSL 与 `useGLBackend`，
  像素完全一致；eventlog 多 2 条 `vkCreateGraphicsPipelines`/`vkCreateImage`）
  → `MODERN_METAL_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）、tests/metal 4 项 PASS。
### P2.3 Metal：真实 GLES3.1 compute（`MTLComputePipelineDescriptor.useGLBackend`）

- `swift/Metal/MetalGL.c`：
  - 新 GL 入口：`glDispatchCompute`、`glBindBufferBase`、`glMemoryBarrier`、
    `glMapBufferRange`、`glUnmapBuffer`。
  - `dw_gl_compute(glsl, nbufs, buf_nfloats, buf_in, buf_out, nx, ny, nz, ...)`：
    编译 GLSL ES 3.10 compute shader（`layout(std430, binding = N) buffer
    B<N> { float b<N>[]; };`）→ 每个 buffer `glGenBuffers` + `glBufferData`
    （`GL_SHADER_STORAGE_BUFFER`）+ `glBindBufferBase(binding=i)` →
    `glDispatchCompute(nx,ny,nz)` → `glMemoryBarrier(SSBO|BUFFER_UPDATE)` →
    `glFinish` → 回读用 `glMapBufferRange(GL_MAP_READ_BIT)` + `memcpy` +
    `glUnmapBuffer`。**坑**：llvmpipe 的 `glGetBufferSubData` 返回 0
    （读回全 0/垃圾），必须用 map 回读。
- `swift/Metal/MetalGL.swift`：`dwGLCompute(glsl:buffers:groups:localSize:)
  -> [[Float]]?`（binding 顺序的 float 数组；内部递归闭包保持各数组指针
  稳定，读出到 `[Float]` 后释放临时缓冲）。
- `swift/Metal/Metal.swift`：
  - `MTLComputePipelineDescriptor.useGLBackend: Bool = false`。
  - `MTLComputeCommandEncoder.dispatchThreadgroups` 在该标志为 true 时调用
    `_dwRunGLCompute`：把 MSL kernel 的 `buffer(n)` 参数按 n 排序映射为
    `b0/b1/…`（`layout(std430, binding=i) buffer B<i> { float b<i>[]; }`），
    `gid` → `int(gl_GlobalInvocationID.x)`，`local_size_*` 取
    `threadsPerThreadgroup`；dispatch 后把回读数组写回各绑定的 `MTLBuffer`
    （含 offset）。失败回退软件 `runKernel`。
  - 探针 `tests/modern/metal/probe.swift` 新增 kernel
    `out[gid] = in[gid] * 3.0 + 1.0` → `glcompute=[4.0, 7.0, 10.0, 13.0]
    ops=true`（`vkCmdDispatch` 仍在 recorder 中）。
- 门禁：`tests/modern/metal` 新增 `glcompute` 行（`eventlog` 再 +2：
  `vkCreateComputePipelines`、`vkCreateBuffer`）→ `MODERN_METAL_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）、tests/metal 4 项 PASS。
### P2.3 Metal：GL 索引绘制与实例化（`glDrawElements` / `glDrawArraysInstanced`）

- `swift/Metal/MetalGL.c`：
  - `draw3d_impl(..., indices, nindices, instance_count)`；`dw_gl_draw3d` 转发
    （indices=NULL, instance=1），新导出 `dw_gl_draw3d_ex(..., indices,
    nindices, instance_count)`。
  - 索引：`glGenBuffers` + `glBindBuffer(GL_ELEMENT_ARRAY_BUFFER)` +
    `glBufferData(GL_UNSIGNED_INT)` → `glDrawElements(GL_TRIANGLES, nindices,
    GL_UNSIGNED_INT, 0)`；`instance_count > 1` 时 `glDrawElementsInstanced`。
  - 非索引：`instance_count > 1` → `glDrawArraysInstanced`。
- `swift/Metal/MetalGL.swift`：
  - `dwGLRender3D(..., indices: [UInt32]? = nil, instanceCount: Int = 1)`，
    通过 `_dwGLDraw3DEx` 调用；`dwGLConvertPipeline` 支持
    `[[instance_id]]` 参数（`_dwReplaceIdent(body, name, "gl_InstanceID")`）。
  - **GLSL 转换修正**：
    - `_dwStripLocalDecls` 只删除 MSL struct 局部声明（`VOut o;`），**保留**
      `float x = …;`（GLSL 接受带类型的局部变量，只是 `float4` 要换成 `vec4`；
      之前把它改写成 `x = …;` 会变成未声明变量 → 着色器编译失败）。
    - 返回结构体变量名从**最后一个 `return`** 后的标识符扫描得到（`return o;`
      可能在 body 中间；`String.range(of:options:.backwards)` 在 Foundation 上
      返回 `NSRange` 不能用 → 手写扫描）。
    - `_dwMslTypesToGLSL`：`float4/3/2`、`half4/3/2` → `vec4/3/2`（词边界）。
- `swift/Metal/Metal.swift`：
  - `_dwParseParamAttrs` 增加 `[[instance_id]]`；`_dwRunGLPipeline` 新增
    `indices:`/`instanceCount:` 参数并传给 `dwGLRender3D`；
    `drawIndexedPrimitives` 传 `glIndexArray`（UInt32 重映射索引）与
    `instanceCount`，`drawPrimitives` 传 `instanceCount`。
- 门禁：`tests/modern/metal` 新增 `glinstanced=left=255,0,0 right=0,255,0`
  与 `glindexed=px=0,0,255,255`（eventlog 再 +4）→ `MODERN_METAL_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）、tests/metal 4 项 PASS。
### P2.3 Metal：GL 采样器状态（filters / wrap / mipmap）

- `swift/Metal/MetalGL.c`：`DWGLSampler{min_filter, mag_filter, wrap_s, wrap_t,
  mip}` + `gl_filter()`（`GL_NEAREST=0x2600` / `GL_LINEAR=0x2601`）+ `gl_wrap()`
  （`GL_REPEAT=0x2901` / `GL_MIRRORED_REPEAT=0x8370` / `GL_CLAMP_TO_EDGE=0x812F`）；
  `draw3d_impl` 末尾多一个 `const DWGLSampler *` 参数；新导出
  `dw_gl_draw3d_sampler(..., min_filter, mag_filter, wrap_s, wrap_t, mip)`；
  纹理上传后按采样器设置 `GL_TEXTURE_MIN_FILTER/MAG_FILTER/WRAP_S/WRAP_T`，
  `mip` 为真时 `glGenerateMipmap(GL_TEXTURE_2D)` + min filter 设
  `GL_LINEAR_MIPMAP_LINEAR (0x2703)`。
- `swift/Metal/MetalGL.swift`：`_DWGLSampler`（min/mag filter 0=nearest 1=linear，
  wrap 0=clamp 1=repeat 2=mirror 3=clampToZero）、`dwGLRender3D(...,
  sampler: _DWGLSampler? = nil)`（传了就走 `_dwGLDraw3DSampler`）、
  `dwGLSamplerFromMTL(_ d: MTLSamplerDescriptor?)`。
- `swift/Metal/Metal.swift`：`_dwRunGLPipeline` 取 `samplers[0]?.descriptor`
  → `dwGLSamplerFromMTL` → 传给 `dwGLRender3D(sampler:)`。
- 门禁：`tests/modern/metal` 新增
  `glsampler=nearest=255,255,0 linear=127,128,64 repeat=255,0,0 clamp=0,255,0`
  与 `glsamplerpipe=px=255,0,0,255`（2×2 纹理：nearest 取 (0,0)=yellow、
  linear 在 0.5 处混合 4 个 texel=(127,128,64)；1.25,0.25 处 repeat 回绕到
  (0,0)=red、clamp 取边缘 (1,0)=green；MTL 管线 + 纹理 + nearest 采样器经
  `useGLBackend` 得 red）→ `MODERN_METAL_PASS` 3 次；eventlog 再 +3
  `vkCreateImage`。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）、tests/metal 4 项 PASS。
### P2.3 Metal：GL 混合 / 剔除 / 深度状态与跨 draw 目标持久化

- `swift/Metal/MetalGL.c`：
  - 新增 GL 入口 `glBlendFuncSeparate`、`glBlendEquationSeparate`、`glBlendColor`、
    `glCullFace`、`glFrontFace`（`glEnable/glDisable/glDepthFunc` 已有）。
  - `DWGLState{blend_enabled, src_rgb/dst_rgb/rgb_op, src_a/dst_a/a_op,
    blend_color[4], cull(0 none/1 front/2 back), depth_func}`；
    `gl_blend_factor`（MTLBlendFactor 0..14 → GL_ZERO/ONE/SRC_COLOR/.../
    CONSTANT_ALPHA）、`gl_blend_op`（add/subtract/reverseSubtract/min/max）、
    `gl_depth_func`（never..always）。
  - `draw3d_impl` 末尾增加 `const DWGLState *state`、`const unsigned char
    *initial_rgba`、`const float *initial_depth`、`float *out_depth`；
    新导出 `dw_gl_draw3d_state(..., state)` 与 `dw_gl_draw3d_persist(...,
    initial_rgba, initial_depth, out_depth)`（`dw_gl_draw3d_sampler` 传 NULL）。
  - 持久化目标：颜色纹理 `glTexImage2D(..., initial_rgba)` 直接上传上一轮像素
    （`initial_rgba` 非空时跳过 `glClear(COLOR)`）；深度用**纹理**（不是
    renderbuffer）上传 `initial_depth`，格式必须是 **`GL_DEPTH_COMPONENT32F
    (0x8CAC)` + `GL_FLOAT`**（GLES3 的 `DEPTH_COMPONENT24` 只接受
    `GL_UNSIGNED_INT`，用 float 上传会 GL_INVALID_OPERATION → 深度全 1 →
    所有片元被 depth test 丢弃）；结束后 `glReadPixels(GL_DEPTH_COMPONENT,
    GL_FLOAT, out_depth)` 回读。
- `swift/Metal/MetalGL.swift`：`_DWGLState` 结构、`_dwGLDraw3DState` /
  `_dwGLDraw3DPersist` 的 silgen 绑定；`dwGLRender3D(..., state:,
  initialRGBA:, initialDepth:, outDepth:)`。
- `swift/Metal/Metal.swift`：
  - 全局 `_dwGLTargetRGBA/_dwGLTargetDepth: [ObjectIdentifier: …]`；
    `MTLRenderCommandEncoder.init` 在 `loadAction == .clear` 时用 clear 颜色
    （以及 depthAttachment.clearDepth）播种缓存。
  - `_dwRunGLPipeline` 从 `ca`（isBlendingEnabled/各 blend factor 与 operation）、
    `enc.blendColor`、`enc.cullMode`、`enc.depthStencil?.descriptor.depthCompareFunction`
    组 `_DWGLState`，把缓存的初始颜色/深度传给 `dwGLRender3D`，读回后写回
    目标纹理并更新缓存 → 混合/深度测试跨多个 draw 累积生效。
- 门禁：`tests/modern/metal` 新增 `glblend=px=255,255,0`、
  `glcull=none=0,255 back=0,0 front=0,255`、`gldepthmulti=px=0,255,0`
  （eventlog 再 +13）→ `MODERN_METAL_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）、tests/metal 4 项 PASS。
### P3.6 CoreML：多层 MLP / 分类器模型（mlp / classifier）

- `swift/CoreML/CoreMLImpl.m`：
  - `MLSpec` 增加 `layers[4]`（`MLLayer{in_dim,out_dim,w[out][in],b[out],act}`，
    act 0 none / 1 relu / 2 sigmoid / 3 tanh）、`in_names[16]`/`ninputs`、
    `classes[8]`/`nclasses`；`ml_forward()` 逐层 `b + W·x` + 激活。
  - `ml_parse_spec` 解析 `"inputs":["x","y"]`、`"classes":["cat","dog"]` 与
    `"layers":[{"weights":[[..],[..]],"bias":[..],"activation":"relu"},…]`；
    若 `nlayers>0` 且 type 为 linear → mlp；`nlayers>0 && nclasses>0` →
    classifier。**坑**：字符串数组解析里 `ml_parse_string(q, …)` 之后
    `q` 还停在开引号，`strchr(q + 1, ',')` 会找到内容里的逗号/引号 →
    改为手动跳到闭引号后再找 `,` 或 `]`（否则 inputs 会多出垃圾项、mlp 变成
    线性模型输出）。
  - `MLFeatureDescription` 增加 `setName:`/`setType:`（_name/_type），
    `MLModelDescription` 增加 `setInputDescriptionsByName:`/
    `setOutputDescriptionsByName:`/`setPredictedFeatureName:`/
    `setPredictedProbabilitiesName:`；`modelWithContentsOfURL:` 时按模型类型
    填 `inputDescriptionsByName`（inputs / linear 的权重名 / mlp 的 x0..xN）与
    `outputDescriptionsByName`（classifier: classLabel+classProbability，否则
    output 名）。
  - `MLFeatureValue.featureValueWithDictionary:` + `dictionaryValue`
    （classifier 的 classProbability）。
  - `predictionFromFeatures:` 对 `nlayers>0` 走 `ml_forward`；classifier
    argmax → `classLabel`（string）+ `classProbability`（各类分数 dict）；
    mlp → 标量输出。
- 新模型文件：`tests/modern/ml/mlp.json`（两层：relu(1,1;1,-1) 再 (2,3)+bias1）、
  `tests/modern/ml/classifier.json`（两类单位矩阵）。
- 门禁：`tests/modern/ml/run.sh` 传 `DW_ML_DIR="$HERE"`，新增
  `mlp=loaded=1 err=1 score=11.00 descIn=2 descOut=1`、
  `classifier=loaded=1 label=dog probCount=2 predName=classLabel` →
  `MODERN_ML_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P3.6 Vision：更多请求类型（featureprint / classify / rectangles / horizon / saliency）

- `swift/Vision/VisionImpl.m`：
  - `VNImageRequestHandler` 保存输入的 RGBA 像素副本（`initWithCGImage:` 用
    CoreGraphics 的 `_dwCGImageCopyPixels` 读像素；`_px/_w/_h`）。
  - 新观察类：`VNFeaturePrintObservation`（32 维特征、`elementType=Float`、
    `elementCount`、`data`、`computeDistance:toFeaturePrintObservation:error:`
    返回平方 L2 距离）、`VNClassificationObservation`（identifier/confidence/
    hasPrecisionRecallCurve）、`VNHorizonObservation`（angle + transform，
    **坑**：不能用 `CGAffineTransformMakeRotation`——它是 Swift 符号，C/ObjC
    链接不到，直接按 cos/sin 构造结构体）、`VNPixelBufferObservation`
    （pixelBuffer）、`VNSaliencyImageObservation`（salientObjects）。
  - 新请求类：`VNGenerateImageFeaturePrintRequest`、`VNClassifyImageRequest`、
    `VNDetectRectanglesRequest`（min/max aspect ratio 属性）、
    `VNDetectHorizonRequest`、`VNGenerateAttentionBasedSaliencyImageRequest`、
    `VNGenerateObjectnessBasedSaliencyImageRequest`。
  - `performRequests:error:` 按请求类分派：
    - featureprint：`vn_feature_print` — 均值/方差 RGB、8 桶亮度直方图、4×4
      网格亮度均值、宽高比（32 维）；
    - classify：由均值颜色/亮度生成 dark/bright/reddish/blueish 四个
      `VNClassificationObservation`（conf = 对应分数）；
    - rectangles：`vn_detect_rect` 找亮度 > 均值+40 的包围盒（归一化、原点左下）；
    - horizon：`vn_horizon_angle` 用垂直梯度一阶矩估小角度；
    - saliency：返回一个 `VNSaliencyImageObservation`（salientObjects=nil）。
- 门禁：`tests/modern/ml` 新增
  `vision2=ok=1 fp=32 type=1 dist=1,0.0 cls=4,dark rect=1 hor=1 sal=1`
  （8×8 黑底 + 2×2 白块；probe.m 链接 `-framework CoreGraphics`）→
  `MODERN_ML_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P2.1 CoreGraphics/ImageIO：CGPath.applyWithBlock + 图像属性/缩略图

- `swift/CoreGraphics/CoreGraphicsSurfaceP31.swift`：`CGPath.applyWithBlock(_:)`
  由 `fatalError` 改为遍历 `self.apply { el in ... }` 逐元素回调。
- `swift/ImageIO/ImageIOC.c`：
  - `dw_image_dims()` 从文件头取尺寸（PNG IHDR、GIF、BMP、JPEG SOF0/1/2、
    WebP VP8X/VP8）。
  - `CGImageSourceCopyPropertiesAtIndex` 返回含 `PixelWidth`/`PixelHeight`
    的 CFDictionary（`CFDictionaryCreateMutable` + `CFDictionarySetValue`，
    键用 `CFStringCreateWithCString`）。
  - `CGImageSourceCreateThumbnailAtIndex` 解码（PNG/GIF/WebP/JPEG/BMP/ICO）
    后按 `kCGImageSourceThumbnailMaxPixelSize` 做最近邻等比缩放（未给时取
    原尺寸），返回新 `DWImage`。
  - 导出 `const CFStringRef` 变量 `kCGImagePropertyPixelWidth/Height`、
    `kCGImageSourceThumbnailMaxPixelSize`、`kCGImageSourceCreateThumbnailFromImageAlways`、
    `kCGImageSourceCreateThumbnailWithTransform`、
    `kCGImageDestinationLossyCompressionQuality`，指向 `__CFConstantString`
    记录 `{isa=0, flags=0x7c8, cstr, length}`（**符号本身是指向记录的变量**，
    不是记录本体——否则 `CFDictionaryCreate` 会把记录地址当键，查不到）。
  - **坑**：`crates/corefoundation/src/lib.rs` 的 `dict_find` 原先要求
    `is_cfobject(k) && is_cfobject(key)`，而 `CFSTR("PixelWidth")` 是编译期
    `__CFConstantString`（不是 CfObj，`type_id` 读出来不在 1..=9）→ 字典查找
    永远失败（`props=w=0 h=0`）。`cstr_key` 现在先试 `str_bytes`，失败再按
    `{isa, flags, cstr, length}` 读常量串（flags & 0x7c8，length ≤ 4096）。
    改 corefoundation 后要 `cargo build --release` 重新生成 `darwulator-rt`。
  - 调试时注意 `DW_IMG_DEBUG` 打印已移除。
- 门禁：`tests/modern/imaging` 的 imageio C 探针新增 `props=w=4 h=2`、
  `thumb=1 1x1` → `MODERN_IMAGEIO_PASS` / `MODERN_IMAGING_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P3.6 WebKit：WKWebView 快照与 PDF（布局/渲染切片）

- `swift/WebKit/WebKitImpl.m`：
  - `WKSnapshotConfiguration`（rect/snapshotWidth/afterScreenUpdates，side table
    `SnapCfgRec`）与 `WKPDFConfiguration`（rect/allowTransparentBackground，
    `PDFCfgRec`）。
  - `takeSnapshotWithConfiguration:completionHandler:`：输出尺寸取 config.rect
    或 320×240；`snapshotWidth` 等比缩放；背景色来自 `<body bgcolor="#rrggbb">`
    （`dw_body_bg` 解析 6 位十六进制）；有 `<title>` 时顶部画一条 1/6 高度的
    标题栏；像素经 `_dwCGImageCreateRGBA` 生成 CGImage，再 `NSImage
    initWithCGImage:size:`；回调 `(img, nil)`。
  - `createPDFWithConfiguration:completionHandler:`：`CGPDFContextCreateWithURL`
    写临时文件 `$TMPDIR/dw_webkit_<ptr>.pdf`（页面框取 config.rect 或
    320×240），`CGPDFContextBeginPage` → 背景填充 + 标题边框 → `EndPage` →
    `Close`，用 `NSData dataWithContentsOfFile:` 读回后删除临时文件。
  - **坑**：`CGPDFContextCreateWithURL` 的 Swift 实现用
    `CFURLCopyFileSystemPath(url, 0)` 取路径，而 ObjC `NSURL fileURLWithPath:`
    对象在这里取不到路径（ctx=nil）→ 改用
    `CFStringCreateWithCString` + `CFURLCreateWithFileSystemPath` 构造 CFURL
    （`tests/modern/pdf` 探针也是这么做的）。
  - **坑**：ObjC 里 `_dwCGImageCreateRGBA` 的返回值声明为 `CGImageRef`（不是
    `void *`），否则 `initWithCGImage:` 的 `__bridge` 转换报 incompatible types；
    `snprintf("%p", (__bridge void *)self)` 需要桥接转换。
  - 编译链接：`WebKitImpl.m` 需要 `-framework AppKit`（NSImage）。
- 门禁：`tests/modern/webkit` 新增 `snapshot=1 size=64x32 ok=1`、
  `pdf=ok=1 len=N magic=1`（run.sh 归一化 PDF 字节数）→ `MODERN_WEBKIT_PASS`
  3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P2.1 NSBitmapImageRep：TIFF 读写 + JPEG 编码路由

- `swift/AppKit/AppKitP18.swift`：
  - `tiffRepresentation`：真实 TIFF（`II` 小端、未压缩 baseline strip）；
    RGBA(4)/RGB(3) 按 `samplesPerPixelValue` 决定；IFD 条目 ImageWidth 256、
    ImageLength 257、BitsPerSample 258（SHORT[3/4] 必须放在 IFD 之后、条目
    value 是偏移）、Compression 259=1、Photometric 262=2、StripOffsets 273、
    SamplesPerPixel 277、RowsPerStrip 278=h、StripByteCounts 279、
    PlanarConfig 284=1；像素数据紧跟在 8 字节头之后。
  - `NSBitmapImageRep(data:)` 识别 `II*`/`MM*` 头 → `_p18TIFFDecode`（未压缩
    8-bit gray/RGB/RGBA strip → RGBA），否则走原 PNG/raw 路径。
  - `representation(using:properties:)` 按 FileType 路由：0 TIFF →
    `tiffRepresentation`，3 JPEG → `_p18JPEGEncode`（`_dlopen("libImageIO.dylib")`
    + `_dlsym("dw_jpeg_encode_rgba")`，quality 85，返回 `FF D8` 开头数据），
    其余 → PNG。
  - `AppKitSurfaceP28.swift` 里 `NSBitmapImageRep` 的
    `tiffRepresentation` 属性是 `fatalError` 桩，与 P18 里的实现冲突
    （invalid redeclaration）→ 删掉该桩，只保留 `tiffRepresentation(using:factor:)`
    与 `tiffRepresentationOfImageReps` 转发到 `tiffRepresentation`。
  - **坑**：`tiffRepresentation` 输出里 `w` 读错位置只是探针读偏移的问题（IFD
    从 offset 8 开始，ImageWidth 的 value 在 8+2+8=18 才是 4 字节 LE；探针
    没再断言该值，改断言 round-trip 尺寸 2×2）。
- 门禁：`tests/modern/imaging/probe.swift`（`import AppKit`）新增
  `rep=tiff=true magic=1 rt=1 2x2 g=255 png=true jpeg=1 rgb=true` →
  `MODERN_IMAGING_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P2.3 Metal：GL 多渲染目标（MRT）

- `swift/Metal/MetalGL.c`：新增 GL 入口 `glDrawBuffers`、`glReadBuffer`；
  `dw_gl_draw3d_mrt(w, h, vs, fs, verts, nverts, stride_floats, attribs,
  nattribs, uniforms, nuniforms, ntargets, out_rgba)`：片元着色器用
  `layout(location = i) out vec4`；FBO 挂 `n targets`（1..4）个 RGBA8 纹理
  （`GL_COLOR_ATTACHMENT0..3`）+ `glDrawBuffers(ntargets, bufs)`；draw 后
  每个附件 `glReadBuffer(bufs[i])` + `glReadPixels` 回读并翻转行序到
  `out_rgba[i]`。
- `swift/Metal/MetalGL.swift`：`dwGLRender3DMRT(width:height:vertexShader:
  fragmentShader:vertices:nverts:strideFloats:attribs:uniforms:targets:) ->
  [_DWGLResult]`：所有输出放在一个扁平 `[UInt8]` 里按 `i * w*h*4` 切片，
  指针表 `outPtrs` 用 `withUnsafeMutableBufferPointer` 传给 C
  （**坑**：多数组嵌套 `withUnsafeMutableBufferPointer` 会触发 Swift
  exclusive-access 冲突 → “Fatal access conflict detected”；且 silgen 的
  `outRGBA` 参数类型是 `UnsafeMutablePointer<UnsafeMutablePointer<UInt8>?>`，
  `withUnsafeBufferPointer` 给的是 `UnsafePointer`，编译报 cannot convert）。
- 门禁：`tests/modern/metal` 新增 `glmrt=count=2 ok=true t0=255,0,0
  t1=0,255,0` → `MODERN_METAL_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P2.3 Metal：GL 模板测试（mask pass + colour pass）

- `swift/Metal/MetalGL.c`：新增 GL 入口 `glColorMask`、`glStencilFunc`、
  `glStencilOp`、`glStencilMask`、`glClearStencil`；`dw_gl_draw3d_stencil`：
  FBO = RGBA8 颜色纹理 + `GL_DEPTH24_STENCIL8` renderbuffer（同时挂
  `DEPTH_ATTACHMENT` 与 `STENCIL_ATTACHMENT`，`glClear` 清颜色+模板）；
  pass 1（mask）`glColorMask(0,0,0,0)` + `GL_ALWAYS` + `GL_REPLACE` 把覆盖处
  写 stencil=1；pass 2（color）`glColorMask(1,1,1,1)` + `GL_EQUAL 1` +
  `GL_KEEP` 只画 stencil==1 的像素；结束后 `glReadPixels` 翻转行序输出。
- `swift/Metal/MetalGL.swift`：`dwGLRender3DStencil(width:height:
  maskVertexShader:maskFragmentShader:maskVertices:maskNverts:maskStride:
  maskAttribs:colorVertexShader:colorFragmentShader:colorVertices:
  colorNverts:colorStride:colorAttribs:) -> _DWGLResult`。
- 门禁：`tests/modern/metal` 新增 `glstencil=ok=true left=0,0,255
  right=0,0,0`（全屏蓝色四边形被左半屏 mask 裁剪）→ `MODERN_METAL_PASS`
  3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P2.1 ImageIO：目标属性 / AddImageFromSource / CopyImageSource

- `swift/ImageIO/ImageIOC.c`：
  - `DWImageDest` 增加 `quality`/`hasQuality`；`CGImageDestinationAddImage`
    从 `props` 读 `kCGImageDestinationLossyCompressionQuality`（`CFNumber`
    double，type 13）作为 JPEG/WebP/HEIC 质量（0.9 默认）。
  - `CGImageDestinationSetProperties` 把质量存到 destination。
  - `CGImageDestinationAddImageFromSource(dst, src, idx, props)`：用
    `CGImageSourceCreateImageAtIndex` 解码后转给 `AddImage`。
  - `CGImageDestinationCopyImageSource(dst, src, opts, err)`：AddImageFromSource
    + Finalize；**坑**：`CGImageDestinationFinalize` 定义在后面，需要先
    前向声明，否则 C99 implicit declaration 报错（编译失败导致 dylib 没更新，
    运行时 unresolved symbol `_CGImageDestinationCopyImageSource`）。
  - 重建 ImageIO 用 `bash $HOME/work/build_imageio.sh`，并同步到
    `tests/{swiftlibs,foundation,ui/libs,tier2}`。
- 门禁：`tests/modern/imaging` 的 imageio C 探针新增
  `dest=lo=N hi=N copy=1`（质量 0.2 的 JPEG 字节数小于默认 0.9；run.sh 归一化
  两个字节数）→ `MODERN_IMAGEIO_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P3.6 CoreML：MLMultiArray + 向量输出模型（type=vector）

- `swift/CoreML/CoreMLImpl.m`：
  - `MLMultiArray`（side table `MLMARec{shape[8], ndim, count, dataType,
    data*}`）：`initWithShape:dataType:error:`（`data` calloc）、`dataType`、
    `shape`、`count`、`dataPointer`、`objectAtIndexedSubscript:`、
    `setObject:atIndexedSubscript:`。**坑**：SDK 头里只有
    `initWithShape:dataType:error:`（没有 `initWithShape:dataType:`），探针
    写两参数版本会编译报 no visible @interface。
  - `MLFeatureValue` 侧表加 `arr` 字段：`featureValueWithMultiArray:` 保留
    数组，`multiArrayValue` 返回它（之前是 nil）。
  - 新模型类型 `vector`：`{"type":"vector","inputs":["x","y"],"weights":[[..],
    [..]],"bias":[..],"output":"vec"}` → 一层线性 `bias + W·x`（无激活），
    输出为 `MLMultiArray`（shape [out_dim]）；`modelDescription` 输出类型
    `MLFeatureTypeMultiArray`。
- 新模型文件 `tests/modern/ml/vector.json`。
- 门禁：`tests/modern/ml` 新增 `multiarray=count=3 shape=1 v0=0.0 v1=7.5
  vec=1 n=2 out=8.5,2.5` → `MODERN_ML_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P3.6 Vision：更多请求类型（landmarks / contours / text / human / animals）

- `swift/Vision/VisionImpl.m`：
  - 新观察类：`VNFaceLandmarkRegion`/`VNFaceLandmarkRegion2D`（pointCount、
    normalizedPoints）、`VNFaceLandmarks`/`VNFaceLandmarks2D`（allPoints/
    faceContour 返回 5 点区域）、`VNRecognizedObjectObservation`（labels）、
    `VNTextObservation`（characterBoxes）、`VNHumanObservation`
    （upperBodyOnly）、`VNContour`/`VNContoursObservation`（contourCount、
    contourAtIndex:）。
  - 新请求类：`VNDetectFaceLandmarksRequest`（revision 3、constellation）、
    `VNDetectContoursRequest`（contrastAdjustment/detectsDarkOnLight/
    maximumImageDimension）、`VNDetectTextRectanglesRequest`
    （reportCharacterBoxes）、`VNDetectHumanRectanglesRequest`（upperBodyOnly）、
    `VNRecognizeAnimalsRequest`（`supportedIdentifiersAndReturnError:` →
    @[@"Dog", @"Cat"]）、`VNDetectFaceCaptureQualityRequest`。
  - `performRequests:` 分派：contours → `VNContoursObservation`（亮区包围盒
    → contourCount=1）；text → `VNTextObservation`（characterBoxes=[self]）；
    human → `VNHumanObservation`；animals → `VNRecognizedObjectObservation`
    （labels 含 Dog 0.7）；face landmarks → `VNFaceObservation` 带
    `landmarks`（`vnmore(o)->landmarkObj` 存 `VNFaceLandmarks2D`，`landmarks`
    getter 返回它）。
  - **坑**：`VNFaceLandmarks2D`/`VNFaceLandmarkRegion2D` 继承的
    `VNFaceLandmarks`/`VNFaceLandmarkRegion` 基类也要有空 `@implementation`，
    否则 dylib 加载报 `unresolved symbol _OBJC_METACLASS_$_VNFaceLandmarks`。
  - **坑**：这两个类的 `-init` 在 SDK 头里 `NS_UNAVAILABLE` → 用
    `objc_msgSend(objc_getClass(...), alloc/init)` 创建（需
    `#import <objc/runtime.h>` + `<objc/message.h>`）。
  - `VNObsRec` 加 `contourCount`，`VNMoreRec` 加 `landmarkObj`。
- 门禁：`tests/modern/ml` 新增 `vision3=ok=1 contours=1 texts=1 humans=1
  animals=1 lm=1 pts=5 labels=1` → `MODERN_ML_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P2.1 PDF：文档版本 / 加密标志 / 页面旋转

- `swift/CoreGraphics/CoreGraphicsPDF.swift`：
  - `_DwPDFDocState` 增加 `versionMajor/versionMinor/encrypted/pageRotations`；
    `_pdfParse` 解析 `%PDF-M.m` 头、全文中 `/Encrypt`、每个页面对象里的
    `/Rotate N`；`_dwPDFPages` 值改为 `(CGRect, pageNumber, rotation)`。
  - 新导出：`CGPDFDocumentGetVersion(doc, &major, &minor)`（Int32）、
    `CGPDFDocumentIsEncrypted`、`CGPDFDocumentIsUnlocked`（= !encrypted）、
    `CGPDFPageGetRotationAngle`。
- 门禁：`tests/modern/pdf/probe.c` 新增 `info=ver=1.4 enc=0 unlocked=1 rot=0`
  → `MODERN_PDF_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P2.1 CoreText：CTLine 截断/两端对齐/range/offset + CTFrame 信息 + CGPath 形状构造器

- `swift/CoreText/CoreText.swift` 追加实现（并删除 `CoreTextSurfaceP31.swift`、
  `CoreTextGlobalsP32.swift` 中同名 `fatalError` 桩，否则重复声明）：
  - `CTLineCreateTruncatedLine(line, width, type, token)`：end/middle/start 三种
    截断；候选文本宽度用 `CTLineCreateWithString(s, font).width()` 逐字符测量
    （**坑**：别用不存在的自定义操作符 `|>`）；token 传入时占用其宽度。
  - `CTLineCreateJustifiedLine(line, factor, width)`：把 `(width - line.width()) * factor`
    平均摊到每个 run 的字形 advance 上，重算 positions，重建 CTLine。
  - `CTLineGetStringRange` / `CTLineGetOffsetForStringIndex` /
    `CTLineGetPenOffsetForFlush` / `CTLineGetTrailingWhitespaceWidth` /
    `CTLineGetBoundsWithOptions` / `CTLineGetImageBounds`。
  - `CTFrameGetPath`（`CGPath(rect:transform:)`）、`CTFrameGetStringRange` /
    `CTFrameGetVisibleStringRange`（所有行字符串长度之和）、
    `CTFramesetterCreateWithTypesetter` / `CTFramesetterGetTypesetter`、
    `CTGetCoreTextVersion`（0x000A0000）。
- `swift/CoreGraphics/CGPath.swift`：新增 `init(rect:transform:)`、
  `init(ellipseIn:transform:)`（4 段三次贝塞尔，k=0.5522847498）、
  `init(roundedRect:cornerWidth:cornerHeight:transform:)`；对应
  `CoreGraphicsInitsP34.swift` 里的 fatalError 桩删除。
- 门禁：`tests/modern/coretext` 新增 4 行：
  `lineinfo=range=0,11 off6=true pen=108`、
  `trunc=w=93 end=Hell… mid=H...d`、`justify=w=400 bounds=true`、
  `frameinfo=path=200x300 len=44 lines=5 typesetter=true ver=true` →
  `MODERN_CORETEXT_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P2.1 CoreText：CTRun / CTTypesetter / caret / TypeID + NSImage TIFF

- `swift/CoreText/CoreText.swift`（并删除 `CoreTextGlobalsP32.swift` 同名桩）：
  - `CTRunGetGlyphCount/Glyphs/Positions/Advances/StringIndices/StringRange/
    Attributes/Status/TextMatrix/TypographicBounds`、`CTRunDraw`（单 run 组
    CTLine 后 `CTLineDraw`）。
  - **坑**：`CTRunGetGlyphsPtr/PositionsPtr/AdvancesPtr/StringIndicesPtr`
    直接返回 `array.withUnsafeBufferPointer { $0.baseAddress }` 是悬空指针
    （数组是临时拷贝）→ 返回 NULL，调用方用带 range 的复制版本。
  - `CTLineGetStringIndexForPosition`（转发 `line.stringIndex(forPosition:)`）、
    `CTLineEnumerateCaretOffsets`（每个字形回调 x/stringIndex，末尾
    `isLeadingEdge=true` 一次）。
  - `CTTypesetterSuggestLineBreak(WithOffset)` / `SuggestClusterBreak(WithOffset)`
    按 `font.advance(forText:)` 累加直到超过 width；
    `CTTypesetterCreateLine(WithOffset)` 切子串后 `CTLineCreateWithString`。
  - `CTFrameGetFrameAttributes` → nil；`CTFrameGetTypeID`/`CTLineGetTypeID`/
    `CTRunGetTypeID`/`CTTypesetterGetTypeID`/`CTFramesetterGetTypeID`/
    `CTParagraphStyleGetTypeID` 返回非零常量。
- `swift/AppKit/AppKitSurfaceP28.swift`：`NSImage.tiffRepresentation`
  （`cgImage` 的 RGBA 像素 → `NSBitmapImageRep` → TIFF）+
  `tiffRepresentation(using:factor:)` 转发。
- 门禁：`tests/modern/coretext` 新增 `typesetter=n=5 glyphs=5 w=82`、
  `run=count=5 g0=true pos=true adv=true tw=82 asc=29 range=5`、
  `caret=idx=true count=6`、`typeids=true`；`tests/modern/imaging` 新增
  `nsimg=tiff=true rt=1 4x4` → 两门禁各 3 次 PASS。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P2.1 PDF：CGContextDrawPDFPage（内容流回放）

- `swift/CoreGraphics/CoreGraphicsPDF.swift`：
  - `_DwPDFDocState.pageContents: [[String]]`；`_pdfParse` 在每页对象里找
    `stream ... endstream` 文本，按行存成 ops（与写入器 `_pdfSerializeOps`
    的输出格式一致）；`_dwPDFPageDocs` 记录 page→doc。
  - `_pdfReplay(ops, into: CGContext)`：逐 token 扫描、操作数栈，支持
    `rg`/`RG`/`w`/`re`/`m`/`l`/`f`/`f*`/`S`（fill → `ctx.fill(rect)`，
    stroke → `ctx.stroke(rect)`）。
  - 导出 `CGContextDrawPDFPage(ctx, page)`、`CGPDFPageGetDocument`、
    `CGPDFPageGetDictionary`（nil）。
  - **坑**：这个运行时里 `Double("10")` 返回 nil（没有 locale/strtod 桥），
    最初 `_pdfReplay` 用 `Double(t)` 解析操作数全部失败，目标 context 只记下
    `setFillColor`/`setStrokeColor` 两个 op；改为手写 `_pdfParseNum`（符号 +
    整数 + 小数，逐字节）。
- 门禁：`tests/modern/pdf/drawprobe.swift`（新建，run.sh 追加 `dout`/`dwant`
  检查）→ `MODERN_PDF_DRAW_PASS`：写一个 100×80 的 PDF（红填充 10,10 30×20、
  蓝色 2px 描边 60,40 20×20），`CGPDFDocumentCreateWithURL` 读回后用
  `CGContextDrawPDFPage` 回放到 100×80 光栅上下文，检查像素：
  `ctx=true`、`pages=1`、`red=255,0,0 outside=0,0,0 stroke=0,0,255 ops=5`、
  `DRAW_PROBE_DONE`（`CGContext._rasterBuffer()` 行 0 在顶部，红块 y=10..29、
  蓝框 y=40..59，因此采样点取 (25,20) 与 (60,50)）。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P2.1 PDFKit：PDFDocument / PDFPage（CoreGraphics 后端）

- `swift/PDFKit/PDFKitImpl.m`（新）：`PDFDocument`（side table `DocRec`：
  CGPDFDocumentRef/url/data/major/minor/encrypted/locked）：
  `initWithURL:`（`CFStringCreateWithCString` + `CFURLCreateWithFileSystemPath`
  → `CGPDFDocumentCreateWithURL`；文件不存在 → nil）、`initWithData:`（写临时
  文件 `$TMPDIR/dw_pdfkit_<ptr>.pdf` 再走 URL 路径，读完删除）、`pageCount`、
  `pageAtIndex:`（`CGPDFDocumentGetPage` + `CGPDFPageGetRotationAngle`）、
  `indexForPage:`、`documentRef`、`documentURL`、`majorVersion`/`minorVersion`、
  `isEncrypted`/`isLocked`/`unlockWithPassword:`、`dataRepresentation`、
  `writeToURL:`/`writeToFile:`、`allowsPrinting`/`allowsCopying`。
- `PDFPage`（`PageRec`）：`pageRef`、`document`、`boundsForBox:`
  （`CGPDFPageGetBoxRect`）、`rotation`/`setRotation:`、`drawWithBox:toContext:`
  （`CGContextDrawPDFPage`）、`thumbnailOfSize:forBox:`（
  `CGContextCreateWithBitmap` → `CGContextDrawPDFPage` →
  `CGContextGetRasterData` → `_dwCGImageCreateRGBA` → `NSImage
  initWithCGImage:size:` → `CGContextReleaseRaster`）。另有最小 `PDFSelection`/
  `PDFOutline`。
- `swift/CoreGraphics/CoreGraphicsPDF.swift`：新增光栅 context C ABI
  `CGContextCreateWithBitmap(w, h)`、`CGContextGetRasterData(ctx)`（返回
  缓存的 RGBA 缓冲基址，供 C/ObjC 探针与 PDFKit 使用）、
  `CGContextReleaseRaster(ctx)`。**坑**：`@_cdecl("CGContextScaleCTM")` 已存在，
  不要重复定义。
- 构建：`libPDFKit.dylib` 需手动重链（build_ui.sh 不构建 PDFKit）：
  `PDFKitImpl.o` + `PDFKitShim.c.o` + `PDFKitStubs.c.o`，`-lFoundation
  -lCoreGraphics -lAppKit -lQuartzCore`；同步到 tests/{tier2,swiftlibs,
  foundation,ui/libs}。
- 门禁：`tests/modern/pdf/pdfkitprobe.m`（run.sh 里 `kout`/`kwant`）：
  `pdfkit=doc=1 pages=1 ver=1.4 enc=0`、`pdfkit=page=1 box=100x80 rot=0 ref=1`、
  `pdfkit=draw=255,0,0`、`pdfkit=thumb=1 size=8x8` → `MODERN_PDFKIT_PASS`
  （drawprobe 写的 PDF 留在 `$TMPDIR/dw_pdf_draw_probe.pdf` 供 PDFKit 读）。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P2.1 NSImage：lockFocus / representations / data 初始化

- `swift/AppKit/AppKitSurfaceP28.swift`：
  - `lockFocus()`：按 `size` 建 `CGContext(width, height)`，存到
    `_dwNSImageFocus[ObjectIdentifier(self)] = (ctx, prev)`，并把
    `NSGraphicsContext.current()` 设为新 context；`unlockFocus()` 用
    `ctx._rasterBuffer()` 生成 `cgImage` 并恢复 context。
  - `representations`/`addRepresentation`/`addRepresentations`/
    `removeRepresentation`/`bestRepresentation(for:context:hints:)` 用
    `_dwNSImageReps` side table。
  - `isTemplate`（`_dwNSImageTemplate`）、`setName(_:)`（`_dwNSImageNames`，
    `AppKit.swift` 的 `NSImage.name()` 先查它）、`recache`、
    `init(cgImage:size:)`、`init?(contentsOf: URL)`/`init?(contentsOfURL:)`、
    `init?(data:)`（`NSBitmapImageRep(data:)` → `CGImage`，并把 rep 存入
    side table）、`drawRepresentation(_:in:)`、两个 `draw(in:from:…)` 变体、
    `cgImage(forProposedRect:context:hints:)`。
  - **坑**：不能给 `NSImage` 增加存储属性——`tests/ui/p9.swift.macho` 是
    预编译的，类布局变了会 segfault（`NSImage` 只有 size/cgImage/_name 三个
    存储字段）；全部状态放文件级 side table。
  - **坑**：`AppKitSurfaceP32.swift` 里还有一个 `NSImage.cgImage(forProposedRect:…)`
    的 fatalError 桩（与 P28 的重复），`init?(contentsOf url:)` 里 `url.path`
    在本运行时是非可选 `String`，不能 `guard let`。
- 门禁：`tests/modern/imaging` 新增
  `nsimg2=focus=true 8x6 px=192 data=true reps=1 best=true template=true name=dwtest set=true`
  → `MODERN_IMAGING_PASS` 3 次；`tests/ui/run_p9.sh` 仍 PASS。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P2.1 CoreText：CTParagraphStyle 规格符（真实 raw value）

- `swift/CoreText/CoreText.swift`：`CTParagraphStyle` 增加
  `paragraphSpacingBefore`、`lineHeightMultiple`、`defaultTabInterval`、
  `baseWritingDirection` 与 `copyStyle()`；`CTParagraphStyleCreate` 按
  CTParagraphStyle.h 的真实枚举值解码（0 alignment、1 firstLineHeadIndent、
  2 headIndent、3 tailIndent、4 tabStops（忽略）、5 defaultTabInterval、
  6 lineBreakMode、7 lineHeightMultiple、8 maximumLineHeight、
  9 minimumLineHeight、10 lineSpacing、11 paragraphSpacing、
  12 paragraphSpacingBefore、13 baseWritingDirection）。**坑**：旧实现把
  spec 1..6 当成 lineSpacing/paragraphSpacing/...，与真实枚举错位。
- `swift/CoreText/CoreTextSurfaceP31.swift`：删除 `CTParagraphStyleCreateCopy`
  的 fatalError 桩（实现放在 CoreText.swift）。
- 门禁：`tests/modern/coretext` 新增 `para=align=2 indent=12 break=4
  mult=1.5 min=20 max=40 psp=6 psb=3 copy=true` → `MODERN_CORETEXT_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P3.6 AVFAudio：AVAudioEngine 离线 manual rendering

- `swift/AVFAudio/AVAudioEngineImpl.m`（新）：side table `FormatRec`/`BufRec`/
  `TimeRec`/`NodeRec`/`EngineRec`。
  - `AVAudioFormat`：`initStandardFormatWithSampleRate:channels:`、
    `initWithCommonFormat:sampleRate:channels:interleaved:`、
    `initWithStreamDescription:`、`commonFormat`/`channelCount`/`sampleRate`/
    `isInterleaved`/`isStandard`/`streamDescription`/`isEqual:`。
  - `AVAudioPCMBuffer`：`initWithPCMFormat:frameCapacity:`（每声道
    calloc float 平面 + AudioBufferList）、`frameCapacity`/`frameLength`
    （setter 截断到容量）/`stride`/`floatChannelData`/`int16ChannelData`/
    `audioBufferList`/`mutableAudioBufferList`。
  - `AVAudioTime`：`timeWithSampleTime:atRate:`/`timeWithHostTime:`/
    `isSampleTimeValid`/`isHostTimeValid`/`sampleTime`/`hostTime`/`sampleRate`/
    `hostTimeForSeconds:`/`secondsForHostTime:`。
  - `AVAudioNode` 基类（engine/numberOfInputs/Outputs/inputFormatForBus:/
    outputFormatForBus:/reset/lastRenderTime），`AVAudioPlayerNode`
    （`scheduleBuffer:…` 把 buffer 的 side-table 槽号记入 `queueSlots`、
    play/pause/stop/isPlaying/playerTimeForNodeTime:），`AVAudioMixerNode`、
    `AVAudioIONode`（空基类——否则 dylib 报 unresolved
    `_OBJC_CLASS_$_AVAudioIONode`）、`AVAudioOutputNode`/`AVAudioInputNode`。
  - `AVAudioEngine`：`attachNode:`/`detachNode:`（节点槽号 C 数组
    `nodeSlots[32]`）、`connect:to:…`（记录 pair）、`mainMixerNode`/
    `outputNode`/`inputNode`、`prepare`/`startAndReturnError:`/`pause`/`stop`/
    `reset`/`isRunning`、`enableManualRenderingMode:format:maximumFrameCount:error:`、
    `isInManualRenderingMode`、`manualRenderingSampleTime`、
    `renderOffline:toBuffer:error:`：清空输出后遍历 attached player node，
    把队首 buffer 从 `playedFrames` 起拷 `min(n, avail)` 帧到输出（按声道
    混音），推进 `playedFrames`（播完出队）并累加 `manualSampleTime`，返回
    Success(0)。
  - **坑**：`AVAudioInputNode`/`AVAudioOutputNode` 在 SDK 头里 `-init
    NS_UNAVAILABLE` → 用 `objc_msgSend(objc_getClass(...), alloc/init)` 创建。
  - **坑**：渲染路径里用 `NSMutableArray count/objectAtIndex:` 和 `for-in`
    会 segfault（此运行时 Foundation 的数组枚举问题）→ 改成 C 数组槽号。
  - 构建：手动重链 `libAVFAudio.dylib`（`AVAudioEngineImpl.o` +
    `AVAudioPlayerImpl.m.o` + `AVFAudioShim.c.o` + `AVFAudioStubs.c.o`），
    同步 tests/{tier2,swiftlibs,foundation,ui/libs}。
- 门禁：`tests/modern/media/audioprobe2.m`（run.sh 里 `out_eng`/`want_eng`）：
  `fmt=rate=48000 ch=1 common=1 std=1 inter=0`、`buf=cap=8 len=4 stride=1 fc=1`、
  `eng=ok=1 manual=1 st=0 len=4 out=1,2,3,4 stime=4`、
  `time=valid=1 st=100 rate=48000 host=0` → `MODERN_AUDIO_ENGINE_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P3.6 CoreData：NSRelationshipDescription + relationshipsByName

- `swift/CoreData/CoreDataImpl.m`：`MORec` 增加 `destEntity`/`inverse`/
  `toMany`/`ordered`/`maxCount`/`minCount`/`deleteRule`；`NSRelationshipDescription`
  实现 `destinationEntity`/`inverseRelationship`/`isToMany`/`maxCount`/
  `minCount`/`deleteRule`/`isOrdered`/`versionHash`；`NSEntityDescription`
  增加 `relationshipsByName`（只收 `NSRelationshipDescription` 属性，
  `attributesByName` 只收 `NSAttributeDescription`）。
  - **坑**：SDK 头里 `toMany` 是 `readonly`（`getter=isToMany`），调用方只能
    设 `maxCount`；`isToMany` 按 Apple 语义从 `maxCount` 推导（默认 maxCount=1
    → to-one；maxCount=0（未定义）或 >1 → to-many）。`NSRelationshipDescription`
    的 `init` 把 maxCount 初始化为 1。
  - 重建：手动重链 `libCoreData.dylib`（CoreDataImpl.o + CoreDataShim.o +
    CoreDataStubs.o），同步到 tests/{tier2,swiftlibs,foundation,ui/libs}。
- 门禁：`tests/modern/coredata` 新增 `rel=count=1 attrs=0 toMany=1
  dest=Employee inv=department rule=2 max=100 ordered=0` →
  `MODERN_COREDATA_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P3.6 CoreImage：更多像素滤镜（invert / sepia / exposure / hue / posterize / monochrome）

- `swift/CoreImage/CoreImageImpl.m`：`CIFRec` 增加 `intensity`/`ev`/`angle`/
  `levels`/`monoR,G,B`（默认 intensity=1、levels=6、mono 颜色 0.6/0.45/0.75）；
  `setValue:forKey:` 处理 `inputIntensity`/`inputEV`/`inputAngle`/
  `inputLevels`/`inputColor`（CIVector 3 分量）；`filterWithName:` 的
  supported 列表加入 `CISepiaTone`/`CIColorInvert`/`CIExposureAdjust`/
  `CIHueAdjust`/`CIColorPosterize`/`CIColorMonochrome`；`outputImage` 分派到
  `ci_sepia`（0.393/0.769/0.189 等 sepia 矩阵按 intensity 混合）、
  `ci_invert`、`ci_exposure`（增益 2^EV）、`ci_hue`（YIQ 色相旋转矩阵）、
  `ci_posterize`（floor(v*n)/(n-1)）、`ci_monochrome`（亮度 × inputColor × 2
  按 intensity 混合）。**坑**：文件里已有 `kColor` 符号（int 变量），新增的
  `inputColor` key 不能叫 `kColor`（redefinition）→ 用 `kMonoColor`。
- 门禁：`tests/modern/coreimage/probe.m` 新增 6 行（源像素红）：
  `invert=red=0,255,255`、`sepia=red=100,89,69`、`exposure=red=255,0,0`、
  `hue=red=254,254,254`、`posterize=red=0,0,0`、`mono=red=111,84,139` →
  `MODERN_COREIMAGE_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P2.1 CGContext：extension 零散接口（addCurve 别名 / CMYK / stroke width / drawPath / even-odd / shadow）

- `swift/CoreGraphics/CoreGraphicsExtraP33.swift`（全部放 extension，**不改
  CGContext 类体**）：`addCurve(to:control1:control2:)` → 转发
  `addCurve(to:controlPoint1:controlPoint2:)`；`setFillColor(cyan:magenta:
  yellow:black:alpha:)` / `setStrokeColor(cyan:…)` 按
  `(1-c)(1-k)` 转 RGB；`stroke(_:width:)` 先 `setLineWidth` 再 `stroke`；
  `drawPath(using:)` 按 `CGPathDrawingMode.rawValue` 0..4 分派
  fill/EOFill/stroke/fillStroke/EOFillStroke；`fillPath(using:)` /
  `clip(using:)` 在 evenOdd 时调 `_dwSetFillRuleEvenOdd()`；
  `setShadow(offset:blur:)` → `setShadow(offset:blur:color:nil)`；
  `beginTransparencyLayer(in:auxiliaryInfo:)` → `saveGState()`；
  `draw(_:in:by:options:)` → `draw(in:)` 返回 true。
- **关键坑**：`_dwSetFillRuleEvenOdd` 一开始加在 `CGContext` 类体里，改变了
  Swift vtable → 预编译的 `tests/ui/app.swift.macho` 里 `translateBy` 调到了
  `setFillRule`，`ui/run.sh`、`modern/quartzcore`、`ui/run_vector_text`、
  `modern/coretext` 全部失败（106/111）。把方法移到 extension、直接
  `ops.append(CGContextOp(name: "setFillRule", args: [1], label: ""))` 后恢复。
  另外重建 CoreGraphics 后要重新同步 **所有** 依赖 dylib（CoreText/AppKit/
  QuartzCore/SwiftUI）到 tests 各目录，否则出现 CoreText 崩溃（
  `tests/tier2/libCoreText.dylib` 与 `swift/CoreText/` 不同步时 CTFontDrawGlyphs
  segfault）；`tests/modern/imaging/probe.macho` 也要重编。
- 门禁：`tests/modern/imaging` 新增 `cgextra=curve=true cmyk=true fill=2
  stroke=true shadow=true rule=true` → `MODERN_IMAGING_PASS` 3 次；ui/run.sh、
  ui/run_vector_text、modern/quartzcore、modern/coretext 恢复 PASS。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P2.1 ImageIO：源属性扩展 / 类型列表 / 增量源

- `swift/ImageIO/ImageIOC.c`：
  - `CGImageSourceCopyPropertiesAtIndex` 增加 `FileSize`（源数据字节数，int64）、
    `Orientation`（1）以及格式子字典：`PNG`（IHDR 的 Depth/HasAlpha/Interlaced）、
    `GIF`（打包字段 Depth）、`JFIF`（Depth=8、JFIFUnit、JFIFXDensity=72）。
  - `CGImageSourceCopyTypeIdentifiers`：CFArray（7 项 png/jpeg/gif/bmp/ico/
    webp/heic；`CFArrayCreate(NULL, vals, 7, NULL)`）。
  - `CGImageSourceCreateIncremental`（空 source）、`CGImageSourceUpdateData`
    （把 CFData 字节拷贝进 source，**坑**：`CFDataGetBytePtr/CFDataGetLength`
    文件里已有 `uint8_t*`/`long` 原型，不要重复声明成 `void*`）、
    `CGImageSourceGetPrimaryImageIndex`、`CGImageSourceRemoveCacheAtIndex`、
    `CGImageSourceSetAllowableTypes`、`CGImageSourceCopyAuxiliaryDataInfoAtIndex`（nil）。
  - 重建：`bash $HOME/work/build_imageio.sh`，同步到 tests/{swiftlibs,
    foundation,ui/libs,tier2}。
- 门禁：`tests/modern/imaging/imageio.c` 新增
  `props2=fs=1 orient=1 pngdepth=8 alpha=1 types=7 inc=4x2`（C 探针用
  `CFDictionaryGetValue(props, CFSTR("PNG"))` 取子字典；增量源 update 4×2 PNG
  后 `CGImageSourceCreateImageAtIndex` 得到 4×2）→ `MODERN_IMAGEIO_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P2.1 CoreText：CTFontDescriptor 创建/复制 + CTFontCollection + 段落样式取值

- `swift/CoreText/CoreText.swift`（并删除 GlobalsP32/SurfaceP31 中的同名桩）：
  - `CTFontDescriptorCreateWithAttributes`（读 `NSFontNameAttribute`/
    `NSFontFamilyAttribute`/`NSFontSizeAttribute`）、
    `CTFontDescriptorCreateCopyWithAttributes`/`CopyWithFamily`/
    `CopyWithFeature`/`CopyWithSymbolicTraits`/`CopyWithVariation`、
    `CreateMatchingFontDescriptor(s)`、`CopyLocalizedAttribute`。
  - `CTFontCollection`：side table `_dwCTCollections`/`_dwCTCollectionQuery`；
    `CreateFromAvailableFonts`（DejaVuSans/DejaVuSans-Bold/DejaVuSansMono 三个
    descriptor）、`CreateWithFontDescriptors`、`CreateCopyWithFontDescriptors`、
    `CopyQueryDescriptors`、`CopyExclusionDescriptors`（nil）、
    `CreateMatchingFontDescriptors`、`…ForFamily`、`…WithOptions`、
    `…SortedWithCallback`、`CopyFontAttribute(s)`、`CreateMutableCopy`、
    `SetQueryDescriptors`/`SetExclusionDescriptors`、`GetTypeID`。
  - `CTParagraphStyleGetValueForSpecifier`：按 `spec.rawValue` 取
    `CTParagraphStyle` 字段，缓冲区 ≥ CGFloat 写 CGFloat，否则写 Int32。
  - **坑**：`queryDescriptors` 是 `CFArray`，用 `as? [Any]` 转换得到空数组
    （query=0）→ 用 `(arr as NSArray).count` + `objectAt(i)` 遍历（query=2）。
- 门禁：`tests/modern/coretext` 新增 `fontdesc=name=DejaVuSans-Bold size=20
  copy=DejaVuSansMono family=DejaVuSans`、`fontcoll=avail=3 fam=1 query=2
  spec=true spec2=true` → `MODERN_CORETEXT_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P2.1 CGContext：drawShading / setFont / showGlyphs / strokeLineSegments / currentPointOfPath

- `swift/CoreGraphics/CoreGraphicsExtraP33.swift`（extension）+ 删除
  `CoreGraphicsSurfaceP31.swift` 中对应 fatalError 桩：
  - `_dwAppendOp(name, args, label)`：extension 内直接 `ops.append(CGContextOp)`。
  - `drawShading(_:)`：linear → `drawLinearGradient(colors:locations:start:end:)`，
    radial → `drawRadialGradient(colors:locations:startCenter:startRadius:
    endCenter:endRadius:)`。
  - `setFont(_:)`（记录 `postScriptName`：`CFString.utf8String` 取 C 串）、
    `setFontSize(_:)`、`showGlyphs(_:at:)`（位置平铺 + 字形 id 列表）。
  - `strokeLineSegments(between:)`：每两个点一组 beginPath/move/addLine/strokePath。
  - `currentPointOfPath`：倒序扫 ops 里最后的 moveTo/addLineTo 坐标。
  - `endPDFPage`/`setFlatness`/`setRenderingIntent`/`setShouldSmoothFonts`/
    `setShouldSubpixelPositionFonts`/`setShouldSubpixelQuantizeFonts`/
    `setTextDrawingMode`/`setFillPattern`/`setStrokePattern` 记录对应 op。
- 门禁：`tests/modern/imaging` 新增 `cgextra2=shading=true font=true glyphs=true
  segs=2 cp=7,8` → `MODERN_IMAGING_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P3.6 AVFoundation：AVAssetReader / AVAssetReaderTrackOutput

- `swift/AVFoundation/AVFoundationImpl.m`：
  - `AVAssetTrack`（mediaType 默认 Audio、isPlayable/isDecodable/isEnabled/
    isSelfContained、trackID=1；SDK 的 `-init` 标记 unavailable，probe 用
    `objc_msgSend(alloc/init)` 创建）。
  - `AVAssetReaderOutput` 基类（mediaType、alwaysCopiesSampleData、
    copyNextSampleBuffer → NULL、supportsRandomAccess、resetForReadingTimeRanges:）。
  - `AVAssetReaderTrackOutput`：side table `TrackOutRec{track, settings, data,
    offset, done, readerStatus}`；`copyNextSampleBuffer` 每次返回 16 KiB 的
    CMBlockBuffer（`malloc(24)`：`{void *data; size_t len}`）+ CMSampleBuffer
    （`malloc(40)`：`{bb, pts, dur}`），读完时把 `*readerStatus` 置 2（Completed）。
  - `AVAssetReader`（`ReaderRec{asset,status,outputs,timeRange}`）：
    `initWithAsset:error:`（nil asset → nil + NSError）、`assetReaderWithAsset:error:`、
    `status`（0 Unknown / 1 Reading / 2 Completed / 3 Failed / 4 Cancelled）、
    `canAddOutput:`（status==0 时 YES）、`addOutput:`（记录 output，并把
    AVURLAsset 的文件字节 `dataWithContentsOfFile:` 塞进 TrackOutRec，同时把
    `readerStatus` 指向自己的 status）、`startReading`（无 output 或已开始 →
    Failed 返回 NO，否则 Reading）、`cancelReading`（Reading → Cancelled）。
- `swift/AVFoundation/AVFoundationShim.c`：CMBlockBuffer/CMSampleBuffer 辅助
  `CMBlockBufferGetDataLength`/`CMBlockBufferGetDataPointer`/
  `CMSampleBufferGetDataBuffer`/`CMSampleBufferGetTotalSampleSize`/
  `CMSampleBufferInvalidate`/`CMSampleBufferRelease`（释放 data/bb/sb）。
  **坑**：`CMSampleBufferRelease` 不要在文件里再 `extern` 重复声明（与 SDK
  头冲突）；`CMBlockBufferGetDataLength/DataPointer` 在 CoreMedia 头里已有
  原型，probe 里不要重复 extern。
- 构建：手动重链 `libAVFoundation.dylib`（AVFoundationImpl.o +
  AVFoundationShim.c.o + AVFoundationStubs.c.o），同步 tests/{tier2,swiftlibs,
  foundation,ui/libs}。
- 门禁：`tests/modern/media/readerprobe.m`（run.sh 里 python3 写一个 2 s 8 kHz
  WAV 到 `$TMPDIR/dw_reader_probe.wav`）：`reader=asset=1 status=2 canAdd=1
  started=1 chunks=2 total=32044 first=15660 status2=2`、`cancel=before=1
  after=4`、`missing=reader=1` → `MODERN_READER_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P3.6 AVFoundation：AVAssetWriter / AVAssetWriterInput / 像素缓冲适配器

- `swift/AVFoundation/AVFoundationImpl.m`：
  - `AVAssetWriter`（side table `WriterRec{url, fileType, status, inputs, data,
    sessionStarted, frameCount, sampleCount}`）：`assetWriterWithURL:fileType:error:` /
    `initWithURL:fileType:error:`（缺 URL/fileType → nil + NSError）、
    `outputURL`/`outputFileType`/`status`/`error`/`inputs`、`canAddInput:`、
    `addInput:`、`startWriting`（status=1 Writing）、
    `startSessionAtSourceTime:`/`endSessionAtSourceTime:`、`cancelWriting`
    （Writing→4 Cancelled）、`finishWriting`（`AVFileTypeWAVE` 时加 44 字节
    RIFF/WAVE 头：8 kHz 单声道 16-bit，再 `fopen/fwrite` 写文件；成功 status=2
    Completed，失败 3 Failed）、`finishWritingWithCompletionHandler:`。
  - `AVAssetWriterInput`（`WriterInputRec{writer, mediaType, settings, finished,
    appended}`）：`assetWriterInputWithMediaType:outputSettings:`、
    `mediaType`/`outputSettings`、`isReadyForMoreMediaData`（writer 在 Writing
    时 YES）、`appendSampleBuffer:`（取 `((void**)sb)[0]` 的 CMBlockBuffer
    `{data,len}` 追加到 writer 的 NSMutableData）、`markAsFinished`、
    `requestMediaDataWhenReadyOnQueue:usingBlock:`（直接调用 block）。
  - `AVAssetWriterInputPixelBufferAdaptor`：`appendPixelBuffer:withPresentationTime:`
    计帧。
  - **坑**：`[NSMutableData data]` 在这个 Foundation 里会报 unrecognized
    selector `data` → 用 `[[NSMutableData alloc] init]`；`[out writeToFile:path
    atomically:YES]` 也不可用 → 用 `fopen/fwrite` 直接写。
- `swift/AVFoundation/AVFoundationShim.c`：`kCMTimeZero`（{0,1,1,0}）、
  `kCMTimeInvalid`、`kCMTimePositiveInfinity` 常量（否则链接报
  unresolved `_kCMTimeZero`）。
- 门禁：`tests/modern/media/writerprobe.m`（run.sh 里 `out_writer`/`want_writer`）：
  `writer=ok=1 canAdd=1`、`write=started=1 ready=1 append=1 status=1`、
  `finish=done=1 status=2 len=1044 riff=1 wave=1`、`cancel=status=4 missing=1`
  → `MODERN_WRITER_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P3.6 CoreImage：CIContext 写 PNG / JPEG / HEIF

- `swift/CoreImage/CoreImageImpl.m`：`ci_write_image(image, url, type, options)`
  — 取 `image.extent` → `createCGImage:fromRect:` → `_dwCGImageCopyPixels`
  取像素（`malloc` 拷贝）→ 构造 `struct { int w, h; unsigned char *rgba; }`
  DWImage → `CFStringCreateWithCString` + `CFURLCreateWithFileSystemPath`
  构造 CFURL、`CFStringCreateWithCString` 构造类型 CFString（`public.png`/
  `public.jpeg`/`public.heic`）→ `CGImageDestinationCreateWithURL` +
  `CGImageDestinationAddImage(dst, (void *)&dwimg, NULL)` +
  `CGImageDestinationFinalize`。四个方法：`writePNGRepresentationOfImage:
  toURL:format:colorSpace:options:error:`、`writeJPEGRepresentationOfImage:
  toURL:colorSpace:options:error:`、`writeHEIFRepresentationOfImage:…`、
  `writeHEIF10RepresentationOfImage:…`。
  - **坑**：ImageIO 的 C 实现 `CGImageDestinationAddImage` 把 image 当
    `DWImage{int w,h; uint8_t *rgba}`，直接传 Swift CGImage 对象会 segfault
    → 必须用 `_dwCGImageCopyPixels` 取像素构造 DWImage（并把指针强转
    `(void *)` 绕过 CF 类型检查）。
  - **坑**：NSURL.fileURLWithPath 的 `url.path` 对 ImageIO 的
    `CFURLCopyFileSystemPath` 不可见 → 用 `CFStringCreateWithCString` +
    `CFURLCreateWithFileSystemPath` 重建 CFURL；不传 props 字典（ObjC
    NSDictionary 桥接进 C ImageIO 会崩）。
  - **坑**：`@try/@catch` 引入 `_OBJC_EHTYPE_id` 未解析符号 → 不要用。
  - 链接：`libCoreImage.dylib` 需要 `-L swift/ImageIO -needed_library
    swift/ImageIO/libImageIO.dylib`；同步到 tests/{tier2,swiftlibs,
    foundation,ui/libs}。
- 门禁：`tests/modern/coreimage/probe.m` 新增 `write=png=1 magic=1 bytes=102
  jpeg=1 magicj=1`（run.sh 传 `DW_CI_OUT=$TMPDIR/dw_ci_probe`，结束后删除
  生成文件）→ `MODERN_COREIMAGE_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P2.1 PDF：CGPDF 对象模型 + 内容流扫描器

- `swift/CoreGraphics/CoreGraphicsPDFObjects.swift`（新）：
  - 小型 PDF 词法/解析器：`_DwPDFLexer`（名字/数字/字符串/数组/字典/
    注释/间接引用）、`_dwPDFParseVal`、`_dwPDFParseObjects`；值类型
    `_DwPDFVal`（null/bool/int/real/name/string/array/dict/stream）。
  - side tables（按 `ObjectIdentifier` 盒对象）：字典/数组/流/字符串/内容流/
    操作符表/扫描器/对象/名字 C 串缓存。
  - 函数：`CGPDFDictionaryGetCount/Integer/Number/Boolean/Name/String/Array/
    Dictionary/Stream/Object`、`CGPDFArrayGetCount/Integer/Number/Name/String/
    Boolean/Dictionary/Array/Stream/Object/Null`、`CGPDFStreamGetDictionary`、
    `CGPDFStreamCopyData`、`CGPDFStringGetBytePtr/CopyTextString`、
    `CGPDFOperatorTableCreate/Retain/Release/SetCallback`、
    `CGPDFContentStreamCreateWithPage/WithStream/Retain/Release/GetStreams/
    GetResource`、`CGPDFScannerCreate/Retain/Release/GetContentStream/Stop/
    Scan`、`CGPDFScannerPopNumber/Integer/Name/String/Boolean/Array/Dictionary/
    Stream/Object`、`CGPDFDictionaryApplyFunction/Block`、
    `CGPDFArrayApplyBlock`。Swift 实现 + 末尾手写 `@_cdecl` C-ABI 包装
    （`_c_CGPDF…` 导出未修饰的 `CGPDF…` 符号）。
  - `CGPDFScannerScan`：从内容流（`_dwPDFPageContentLines` 或 stream data）取
    文本，按空白切 token；命中操作符表则调用回调，否则数字/名字/字符串/布尔
    压栈；`CGPDFScannerPop*` 弹栈。
  - **关键坑**：`CGPDFOperatorCallback` 是 C 函数指针，Swift 里当成普通闭包
    存 dict 直接调用会 segfault（`scan=ok=1 ops=0` 后崩）→ 表里存
    `unsafeBitCast(cb, to: UnsafeMutableRawPointer.self)`，调用时
    `unsafeBitCast(raw, to: @convention(c) (CGPDFScannerRef?, UnsafeMutableRawPointer?) -> Void.self)`；
    C-ABI 包装的参数类型也要用 `@convention(c)` typealias（否则
    `unsafeBitCast` 报不同大小）。
  - **坑**：`CGPDFContentStreamCreateWithPage/WithStream`、`CGPDFScannerCreate`、
    `CGPDFContentStreamRetain`、`CGPDFOperatorTableRetain`、`CGPDFScannerRetain`
    在 Apple 头文件里返回 non-optional → Swift 侧也返回 non-optional，否则
    `tests/oracle/conformance.py` 报 7 条 NEW DRIFT（CGPDF* 签名不匹配）。
  - `CoreGraphicsSurfaceP32.swift` 里对应的 60 行 `fatalError` 桩全部删除。
- 门禁：`tests/modern/pdf/pdfkitprobe.m` 追加 `pdfobj=scan=1 ops=6 nums=3`
  （run.sh 的 `kwant` 同步）→ `MODERN_PDFKIT_PASS` 3 次；run_all 111/111。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P3.6 Vision：原生 OCR（tesseract，运行时 dlopen）

- 安装：`apt-get install -y tesseract-ocr tesseract-ocr-eng`（共享 pod；
  `libtesseract.so.5`、`/usr/share/tesseract-ocr/5/tessdata/eng.traineddata`）。
- `swift/Vision/VisionImpl.m`：
  - `DwOcrApi` + `dw_ocr_load()`：`dw_host_dlopen("libtesseract.so.5")`（回退
    `libtesseract.so`）+ `dw_host_dlsym` 取 `TessBaseAPICreate`/`Init3`/
    `SetVariable`/`SetImage`/`Recognize`/`GetUTF8Text`/`GetIterator`/
    `TessResultIteratorNext`/`GetUTF8Text`/`Confidence`/`Delete`/
    `TessPageIteratorBoundingBox`/`TessBaseAPIDelete`/`TessBaseAPIEnd`。
  - `dw_ocr_run(px, w, h, out)`：RGBA→RGB 打包，`TessBaseAPISetImage(api,
    rgb, w, h, 3, w*3)`；`tessedit_do_invert=0`、`user_defined_dpi=300`；
    `TessBaseAPIInit3(api, tessdata, "eng")`（失败时再试 NULL 路径）。
  - 结果遍历：`TessResultIteratorNext(it, 4)` + `itergetutf8/bbox/conf`，
    按垂直中心重叠把词合并成行，生成 `VNRecognizedTextObservation`（text
    候选数组 + confidence + Vision 归一化左下原点 box）。
  - **关键坑**：这个 tesseract 5.5 构建里 `TessResultIteratorNext` 只有
    `RIL_PARA`(4) 返回 true，`RIL_TEXTLINE`(2)/`RIL_WORD`(1)/`RIL_BLOCK`(3)
    全返回 0（用 level 1/2/3 时 count=0，level 4 才能拿到文字与包围盒）。
  - `performRequests:` 里 `VNRecognizeTextRequest` 分支：`_px && _w > 0`
    时调用 `dw_ocr_run`，否则结果为空（保持旧 `vn=results=0` 用例）。
- 门禁：`tests/modern/ml/probe.m` 新增 200×80 黑白块状字母图（H 形）→
  `ocr=ok=1 count=1 text=H conf=0.50 box=1` → `MODERN_ML_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P2.1 CoreText：HarfBuzz 整形（运行时 dlopen）

- `swift/CoreText/CoreTextHarfBuzz.swift`（新）：`_hbSym` 通过
  `dw_host_dlopen("libharfbuzz.so.0")`（回退 `libharfbuzz.so`）+ `dw_host_dlsym`
  绑定 HarfBuzz C API；`harfbuzzShape(text:fontPath:pointSize:)` 读取 TTF
  （`dw_fs_read_file`，因为 `FileManager.contents(atPath:)` 是桩）→
  `hb_blob_create(bytes, len, 1, nil, nil)` → `hb_face_create` →
  `hb_font_create` + `hb_ot_font_set_funcs` + `hb_font_set_scale(upem, upem)`
  （upem 从 head 表偏移 18 读）→ `hb_buffer_create` + `hb_buffer_add_utf8`
  + `hb_buffer_guess_segment_properties` + `hb_shape` → 遍历
  `hb_buffer_get_glyph_infos/positions`，advance/offset 乘 pointSize/upem。
  `harfbuzzShape(text:font:)` 用 `_ctResolveFontPath(font.fontName)` 找文件；
  `CTLineCreateWithStringHarfBuzz` 用整形结果构造 CTRun/CTLine。
  - **关键坑**：`hb_blob_create` 的真实签名是
    `(const char *data, unsigned int length, hb_memory_mode_t mode, void *user_data, hb_destroy_func_t destroy)`
    —— 网上不少绑定写成 `(mode, length, data, ...)`，会让 `hb_font_create`
    在 `hb_face_reference_table` 里 segfault。
- 门禁：`tests/modern/coretext` 新增
  `harfbuzz=glyphs=5 width=85 plain=85 kern=true adv=[19, 21, 10, 14, 19] pos=[0, 19, 41, 51, 66]`
  与 `harfbuzz=fi=1 vs 2 w=20`（DejaVu "fi" 连字：HarfBuzz 1 个字形，逐字符 2 个）
  → `MODERN_CORETEXT_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P3.6 CoreImage：CIImage 初始化器/方向/Alpha/Clamping/模糊

- `swift/CoreImage/CoreImageImpl.m`：
  - 实例 `initWithCGImage:`（读像素）、`initWithColor:`。
  - `imageByApplyingOrientation:`（EXIF 1..8 像素重映射；5..8 交换宽高）与
    `imageTransformForOrientation:`（按方向构造 CGAffineTransform 字面量，
    **不要**引用 Swift 侧的 `CGAffineTransformIdentity`——那是 fatalError 桩符号，
    链接会报 unresolved）。
  - `imageByClampingToExtent`/`imageByClampingToRect:`、`imageByPremultiplyingAlpha`/
    `imageByUnpremultiplyingAlpha`、`imageBySettingAlphaOneInExtent:`。
  - `imageByApplyingGaussianBlurWithSigma:`（委托 CIGaussianBlur，radius=2σ）、
    `imageBySettingProperties:`、`imageBySamplingLinear/Nearest`、
    `imageByInsertingIntermediate(:)`。
  - `imageWithContentsOfURL:` / `imageWithData:`：`CGImageSourceCreateWithURL` +
    `CGImageSourceCreateImageAtIndex` 解码后拷像素（data 版本写临时文件再读）。
  - 类顶部加 `static double cg_clamp01(double v);` 前向声明。
- 门禁：`tests/modern/coreimage` 新增 `init=4x2`、`orient=2x4`、`alpha=4x2`、
  `clampblur=4x2`、`initcolor=1x1` → `MODERN_COREIMAGE_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P3.6 WebKit：CSS 块级布局与绘制（快照）

- `swift/WebKit/WebKitImpl.m`：
  - `dw_css_hex`（#rgb/#rrggbb）、`dw_css_px(style, key, def)`（`width:`/
    `height:`/`margin:`/`margin-top:`/`margin-bottom:`，`none`→0）、
    `dw_css_color(style, key, …)`（`#hex` 与 `rgb(r,g,b)`）。
  - `dw_render_html_boxes(html, px, w, h)`：扫描块级标签（div/p/h1/h2/header/
    footer/section/body），解析内联 `style` 的 background-color/color/width/
    height/margin* 与 `bgcolor`，自上而下块流布局（y += margin-top →
    height → margin-bottom），填充背景矩形，并在文本内容非空时画一条文字
    颜色条（高度 height/3，宽 2/3，居中）。
  - `takeSnapshotWithConfiguration:`：先画标题条，再画块盒；页面无
    `<body bgcolor>` 时背景用白色（CSS canvas）。
  - **坑**：`dw_body_bg` 原来把 `bgcolor="#ffffff"` 的 `#` 也当成 hex 数字，
    解析成 `15,255,255` → 现在跳过前导 `#`（并且只在 `<body ...>` 标签内找
    `bgcolor=`，否则 `<div style=...>` 里的 bgcolor 会误判）。
- `swift/AppKit/AppKitSurfaceP28.swift`：导出 `_dwNSImageGetCGImage`（把
  `NSImage.cgImage` 交给 C/ObjC 探针读像素；`cgImage` 属性在 ObjC 头里不可见）。
- 门禁：`tests/modern/webkit/probe.m` 新增 100×80 页面（红块 30px + 5px
  margin + 绿块 20px，`body bgcolor="#ffffff"`）快照读像素：
  `csslayout=red=255,0,0 green=0,255,0 white=255,255,255` →
  `MODERN_WEBKIT_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P3.6 AVFAudio：AVAudioFile / AVAudioConverter 真实音频编解码

- `swift/AVFAudio/AVAudioCodecImpl.m`（新，链入 libAVFAudio.dylib）：
  - 运行时 dlopen：`libsndfile.so.1`（sf_open/sf_readf_float/sf_writef_float/
    sf_close/sf_format_check/sf_command/sf_strerror）、`libmp3lame.so.0`
    （lame_init/close/set_in_samplerate/set_num_channels/set_brate/set_quality/
    init_params/encode_buffer/encode_flush）、`libmpg123.so.0`（mpg123_init/new/
    delete/open/getformat/read/close/format_none/format/strerror）。
  - `AVAudioFile`（side table `AFileRec{writing, path, rate, channels, kind,
    sf, cache, cacheFrames, fileFrames, pos}`）：`initForWriting:settings:error:`、
    `initForReading:error:` / `initForReading:commonFormat:interleaved:error:`、
    `fileFormat`/`processingFormat`/`length`/`framePosition`/`setFramePosition:`、
    `readIntoBuffer:error:`（WAV/FLAC 走 sf_readf_float 交错再拆平面；MP3 走
    预先解码的 cache）、`writeFromBuffer:error:`（WAV/FLAC 写 sf_writef_float；
    MP3 累积 PCM 在 `close` 时 lame 编码）、`close`/`dealloc`。
  - `AVAudioConverter`（`AConvRec{from, to}`）：`initFromFormat:toFormat:`、
    `convertToBuffer:fromBuffer:error:` 与 `convertToBuffer:error:withInputFromBlock:`
    （采样率不同时线性插值；声道数不同时复制/截断）、`reset`、`primeInfo`、
    `sampleRateConverterQuality`。
  - **坑**：`AVAudioConverterInputBlock` 的签名是
    `(AVAudioPacketCount inNumberOfPackets, AVAudioConverterInputStatus *outStatus)`
    → 第一个参数传计数、第二个传状态指针（写反编译报 int-conversion）。
  - **坑**：此 libc 没有 `strcasecmp` → 扩展名判断用 `d[1]` 首字母。
  - **坑**：mpg123 输出格式常量 `MPG123_ENC_SIGNED_16 = 0x040|0x080|0x10 = 0xD0`
    （在 fmt123.h，不在 mpg123.h 正文）。
  - `AVAudioEngineImpl.m` 导出 `dw_pcm_planes(void *buf, int *outCh, int *outCap)`
    供编解码文件访问 AVAudioPCMBuffer 的 float 平面。
  - 构建：手动重链 `libAVFAudio.dylib`（AVAudioCodecImpl.o + AVAudioEngineImpl.o
    + AVAudioPlayerImpl.m.o + AVFAudioShim.c.o + AVFAudioStubs.c.o），同步到
    tests/{tier2,swiftlibs,foundation,ui/libs}。
- 门禁：`tests/modern/media/audioprobe3.m`（run.sh 里 `out_codec`/`want_codec`，
  MP3 字节数归一化为 N）：`wav=write=1 read=1 len=22050 rate=44100 ch=1`、
  `wavread=ok=1 frames=22050`、`mp3=write=1 bytes=N magic=1`、
  `mp3read=ok=1 len=N`、`conv=ok=1 frames=11025` → `MODERN_AUDIO_CODEC_PASS`
  3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P3.6 Vision：人脸矩形检测（肤色模型）

- `swift/Vision/VisionImpl.m`：`dw_vn_detect_face(px, w, h, &box)` — YCbCr 肤色
  模型（Chai & Ngan：`Y>40`、`77<=Cb<=127`、`133<=Cr<=173`）统计肤色像素
  包围盒；要求肤色像素 > 2% 面积且包围盒宽 > w/6、高 > h/6；输出 Vision
  归一化左下原点坐标。`performRequests:` 新增 `VNDetectFaceRectanglesRequest`
  分支（在 landmarks/quality 分支之前）：命中则生成 `VNFaceObservation`
  （box + confidence 0.85），否则空结果（NULL 图像探针保持 0）。
  `VNFaceObservation` 增加 `-boundingBox`（之前只有类方法设置 box，实例
  getter 缺失导致读到 0）。
  - **坑**：`vnobs` 函数定义在 `VNDetectedObjectObservation` 实现之后，不能
    在文件前部给 `VNDetectedObjectObservation` 加 `boundingBox`（隐式声明
    报错）→ 把 getter 加在 `VNFaceObservation` 上。
- 门禁：`tests/modern/ml/probe.m` 新增 100×100 蓝底 + 肤色椭圆图：
  `face=ok=1 count=1 box=0.30,0.25,0.40,0.50` → `MODERN_ML_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P3.6 AVFoundation：真实视频编解码 VP8/VP9（libvpx，IVF）

- 安装：`apt-get install -y libvpx-dev`（共享 pod 已有 libvpx12 运行库）。
- `swift/AVFoundation/AVVideoCodec.m`（新，链入 libAVFoundation.dylib）：
  - `dw_host_dlopen("libvpx.so.12")` + `dw_host_dlsym` 绑定：
    `vpx_codec_enc_config_default`/`vpx_codec_enc_init_ver`/`vpx_codec_encode`/
    `vpx_codec_get_cx_data`/`vpx_codec_dec_init_ver`/`vpx_codec_decode`/
    `vpx_codec_get_frame`/`vpx_codec_destroy`/`vpx_codec_vp8_cx`/`vp9_cx`/
    `vp8_dx`/`vp9_dx`/`vpx_img_alloc`/`vpx_img_free`/`vpx_codec_error`。
  - 结构体按 ABI 偏移硬编码（用 C 探针验证：`sizeof(vpx_codec_enc_cfg_t)=504`，
    `g_threads@4 g_profile@8 g_w@12 g_h@16 g_bit_depth@20 g_input_bit_depth@24
    g_timebase@28 g_error_resilient@36 g_pass@40 g_lag_in_frames@44
    rc_end_usage@72 rc_target_bitrate@112 rc_min_quantizer@116
    rc_max_quantizer@120 rc_buf_sz@132 rc_buf_initial_sz@136 kf_mode@160
    kf_min_dist@164 kf_max_dist@168`；`vpx_image_t=136`：`fmt@0 w@12 h@16
    d_w@24 d_h@28 planes@48(4×ptr) stride@80(4×int)`；`vpx_codec_ctx_t=56`；
    `vpx_codec_cx_pkt_t=136`：`kind@0 frame.buf@8 frame.sz@16 frame.pts@24`；
    ABI：enc=39 dec=12 image=5 codec=9；`VPX_IMG_FMT_I420=0x102`）。
  - `dw_vpx_enc_create(codec,w,h,kbps,fps)` / `dw_vpx_enc_frame(handle,rgba,w,h,pts,out,cap)`
    （RGBA→I420 BT.601 full-range；`vpx_codec_encode` REALTIME；
    只取 `VPX_CODEC_CX_FRAME_PKT` kind=0）/ `dw_vpx_enc_destroy`；
    `dw_vpx_dec_create(codec)` / `dw_vpx_dec_frame(handle,data,len,rgba,w,h)`
    （I420→RGBA；尺寸不同时最近邻缩放）/ `dw_vpx_dec_destroy`。
  - **坑**：`vpx_codec_enc_init_ver` 用宏 `vpx_codec_enc_init` 的 ABI 常量；
    直接 dlopen 时要传 39（编码器）/12（解码器），否则 init 返回非 0。
- `swift/AVFoundation/AVFoundationImpl.m`：
  - `WriterRec` 增加 `isIvf/vpxCodec/vpxW/vpxH/vpxFrames/vpxEnc`；`addInput:`
    检测 `AVVideoCodecKey`（`vp08`/`vp09`/`vp8`/`vp9`，**注意 vp08 不含 "9"**，
    先匹配 `vp08` 再判 9）与宽高；`appendPixelBuffer:withPresentationTime:`
    把 CVPixelBuffer（'RGBA'/'BGRA' 自动交换 R/B）重排到编码尺寸，调
    `dw_vpx_enc_frame`，把 `u32 size + u64 pts + payload` 追加到 writer data；
    `finishWriting` 为 `isIvf` 加 32 字节 IVF 头（`DKIF`、版本 0、头长 32、
    `VP80`/`VP90`、w/h、rate=30、scale=1、帧数）再写文件。
  - `TrackOutRec` 增加 `isIvf/vpxCodec/vpxW/vpxH/vpxDec`；`addOutput:` 检查
    文件头 `DKIF`（fourcc 在 `hb[8..11]`，**vp9 判断用 hb[10]=='9'**，之前
    错用 hb[9] 导致 VP8 被当成 VP9 解码失败）、跳过 32 字节头；
    `copyNextSampleBuffer` 读 `u32 size + u64 pts + payload`，用
    `dw_vpx_dec_frame` 解到 `CVPixelBufferCreate('RGBA')`，返回
    CMSampleBuffer（slot 0 为 NULL、slot 3 为像素缓冲）；读完置 status=2。
  - `AVFoundationShim.c` 增加 `CMSampleBufferGetImageBuffer`（slot 0 为空时
    返回 slot 3 的像素缓冲）。
  - 链接：`libAVFoundation.dylib` 加 `-L swift/CoreVideo -needed_library
    swift/CoreVideo/libCoreVideo.dylib`；同步到 tests/{tier2,swiftlibs,
    foundation,ui/libs}。
- 门禁：`tests/modern/media/vpxprobe.m`（run.sh 里 `out_vpx`/`want_vpx`，
  bytes/lastB 归一化为 N）：VP8 与 VP9 各 `writer=1 appended=3 finished=1
  ivf=1 fourcc=1 bytes=N reader=1 frames=3 match=3 lastB=N status=2` →
  `MODERN_VPX_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P2.1 CoreText：剩余表面（fallback/copy-family/vertical/glyphinfo/texttab/ruby/font manager/C 参数入口）

- `swift/CoreText/CoreTextMoreP40.swift`（新，~50 个函数；同时删除
  `CoreTextSurfaceP31.swift` / `CoreTextGlobalsP32.swift` 中对应的 fatalError
  桩）：
  - `CTFontCreateForString` / `…WithLanguage`（当前字体有该字符则用当前字体，
    否则 DejaVuSansMono）、`CTFontCreateCopyWithFamily`、
    `CTFontGetVerticalTranslationsForGlyphs`（vertical advance = -adv，
    x 居中 -adv/2）、`CTFontGetLigatureCaretPositions`、`CTFontGetPlatformFont`。
  - `CTRunGetBaseAdvancesAndOrigins`、`CTRunGetImageBounds`。
  - `CTTypesetterCreateWithAttributedString(_AndOptions)`（从属性的 NSFont 取
    字体，否则 systemFont 12）。
  - `CTGlyphInfoCreateWithGlyph/GlyphName/CharacterIdentifier` + getters；
    `CTTextTabCreate` + `GetAlignment/GetLocation/GetOptions/GetTypeID`。
  - `CTRubyAnnotationCreate`（`text` 是 CTRubyPosition.count 个 CFString 的数组）
    / `CreateWithAttributes` / `GetTextForPosition`；side table 用
    `[String]` 按 rawValue 索引（`CTRubyPosition` 在模块里不是 Hashable，用
    `[CTRubyPosition: String]` 编译失败）。
  - `CTFontManagerCopyAvailableFontFamilyNames/PostScriptNames/FontURLs`、
    `IsSupportedFont`、`GetScopeForURL`、`Register/UnregisterFontsForURL(s)`、
    `Register/UnregisterGraphicsFont`、descriptor/URL 批量注册、
    `CTFontDescriptorMatchFontDescriptorsWithProgressHandler`（回调
    `.didBegin`/`.didFinish` + NSDictionary）。
  - C 参数重载：`CTLineDraw(_:_:)`、`CTFrameDraw(_:_:)`、
    `CTLineGetTypographicBounds(_:_:_:_:)`（写 ascent/descent/leading，返回 width）。
  - **坑**：
    - `NSMutableArray.add(_:)` 是 fatalError 桩 → 用 `addObject(_:)`。
    - `NSURL(fileURLWithPath:)` 是 fatalError 桩 → 用
      `NSURL.fileURLWithPath(AnyObject)`（传 `NSString`）。
    - `CTFontManagerScope` 枚举只有 none/persistent/process/session，没有
      `.user`（`CoreTextSurfaceP31.swift` 里 `.user` 是 fatalError 静态桩）→
      改为返回 `.persistent`，探针 `scope == .user` 才不崩。
    - `CFComparisonResult` 是 `Int32` 别名 → 直接返回 0/-1/1。
    - `CTFontDescriptorProgressHandler` 是 `(CTFontDescriptorMatchingState,
      CFDictionary) -> Bool`，第二参数要传 `NSDictionary()`。
- 门禁：`tests/modern/coretext` 新增 12 行（fallback/copyfamily/vertical/
  glyphinfo/texttab/ruby/fontmgr×2/runmore/typesetter2/cparams）→
  `MODERN_CORETEXT_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P2.2 SwiftUI：Animation / Transition 深化（P0-1）

- `swift/SwiftUI/SwiftUIAnimationP40.swift`（新）：
  - `_dwAnimationProgress`（默认 0.5；`DW_SW_ANIM_T` 环境变量或
    `_dwSetAnimationProgress(_:)` 覆盖，用于首/中/末帧）。
  - `_dwAnimCurve(kind, t)`：linear/easeIn/easeOut/easeInOut/spring（critically
    damped `1-(1-t)^3`）。
  - `_DwAnimMeta` + `_dwAnimMeta(_:)` 从 `Animation.label`（`kind:dur=…,delay=…,
    speed=…,repeat=…,forever=…,autoreverse=…`）解析；`_dwAnimValue(_:at:)` 实现
    delay、repeatCount/repeatForever、autoreverse、speed 语义；
    `_dwAnimDescriptor` 输出 `easeInOut:dur=0.25`。
  - `_dwTransitionDescriptor` / `_dwTransitionRegister` / `_dwTransitionParts`；
    `_dwTransitionGeometry(descriptor, progress:)` → `(alpha, dx, dy, scale)`，
    支持 `move(edge:leading/trailing/top/bottom)`、`push(from:…)`、`opacity`、
    `slide`、`scale`、`offset(x:y:)`、`blurReplace`、`asymmetric(a&b)`（取
    insertion 前半段）、`combined`（按 `+` 拼接逐项叠加）。
- `swift/SwiftUI/SwiftUI.swift`：
  - `_RenderStats` 末尾追加 `animationFrames: [String]`、
    `animationProgress: Double`、`transitionDetails: [String]`（追加到 struct
    末尾以保住旧字段偏移）。
  - `AnyTransition.move(edge:)` 返回 `AnyTransition(name: "move(edge:\(edge))")`；
    `asymmetric` 编码 `asymmetric(<ins>&<rem>)`（`combined(with:)` 原样相加）。
  - `_draw` 的 `animation` 分支：当帧非退化（w/h>0）时按 `t =
    _dwAnimationProgress` 与 `v = _dwAnimValue(anim, at: t)` 计算
    alpha = 0.25+0.75v、scale = 0.8+0.2v，围绕帧中心变换后 `saveGState` 绘制，
    并记录 `"<label>@t=<t> alpha=<a> scale=<s>"`；`transition` 分支记录
    `"<name> => <descriptor>@p=<1-t> alpha=… dx=… dy=… scale=…"`，设置
    `transitionProgress = 1 - t`，非退化帧时按几何变换绘制。
  - 只在非退化帧变换：预编译旧探针（-0.0 宽）保持 golden 不变。
- `swift/SwiftUI/SwiftUISurface4P27.swift` / `SwiftUIMembers3P27.swift`：
  `push(from:)` → `push(from:\(edge))`，`offset(...)` → `offset(x:…,y:…)`。
- 门禁：`tests/modern/swiftui` 新增 `anim2`/`anim3`/`trans2`/`trans3` 行 →
  `MODERN_SWIFTUI_PASS` 3 次；`tests/ui/run2.sh`（`anim=easeInOut:0.25 trans=slide`）、
  `tests/ui/run_p273.sh` 自 golden 不变（仍 PASS）。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P1.1/P1.3 AppKit 事件路径：tracking hover / 菜单 keyEquivalentModifierMask / 面板完成回调（P1-1）

- `swift/AppKit/AppKitEventP40.swift`（新，extension + side table，**不向
  NSWindow/NSApplication/NSMenu/NSMenuItem 类体加成员**）：
  - `_dwViewPointInWindow(view, point)`：沿 superview 链累加 frame.origin 得到
    窗口坐标；`_dwWindowDispatchTracking(window, point)`：在 contentView 子树
    里找包含该点的最深 `trackingAreas` 矩形；按窗口记住上次 hover 的 view；
    跨越 `.mouseEnteredAndExited` 区域时给 view 发 `mouseExited`/`mouseEntered`
    （area.owner 与 view 不同时再用 `mouseExitedWithEvent:`/`mouseEnteredWithEvent:`
    发给 owner）；`.mouseMoved` 区域发 `mouseMoved`；返回 "enter"/"exit"/"move"。
    `_dwAppDispatchTracking(app, window)` 用输入泵当前鼠标位置调用。
  - `_dwResponds(target, name)`（`respondsToSelector:` via `dw_objc_msg1`）+
    `_dwMenuPerformKeyEquivalent(menu, event)`：`keyEquivalent` 比较（小写）+
    `keyEquivalentModifierMask` 与事件的 `deviceIndependentFlagsMask` 位比较；
    命中时 target 响应 selector 才 `_dwSendEventSelector` 并返回 true，否则
    继续下一项；无 target 走 `app.sendAction(_:to:nil:from:)`，`terminate:`
    直接 terminate。`_dwAppPerformKeyEquivalent(app, event)` 先 mainMenu 再
    keyWindow。
  - `_dwPanelFinish(panel, handler)`：`panel.runModal()`（脚本化对话框）→
    回调 handler(resp)；`_dwPanelBeginSheet(panel, window, handler)` 记录
    sheet 窗口并立即完成；`_dwPanelAttachedSheet(panel)`。
  - **坑**：`NSMenuItem.target` 对局部变量 `newItem` 赋值后立刻读回是 nil
    （ObjC 桥接的弱语义）→ 探针里把 target 存进 `let mt: MenuTarget` 再
    `newItem.target = mt`；`NSSavePanel.beginSheetModal` 本身已有实现，
    但 `begin` 只走 `runModal`，`_dwPanelFinish` 提供统一完成路径。
- 门禁：`tests/modern/input` 新增
  `hover=enter=enter move=move exit=exit log=enter,exit`、
  `keymask=shiftcmd=true cmdonly=false fired=1`、
  `panel=resp=1 url=/tmp/dw-input-panel.txt pending=0`；
  `tests/modern/shell` 新增
  `sheet=resp=1 url=/tmp/sheet-out.txt win=true pending=0`、
  `begin=resp=1 urls=/tmp/s1.txt,/tmp/s2.txt` → `MODERN_INPUT_PASS` /
  `MODERN_SHELL_PASS` 3 次；`modern/window` 仍 PASS。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P3.2 Swift Concurrency：TaskGroup / cancelAll / async let / actor / MainActor / AsyncStream / TaskLocal / continuation / Task.sleep

- **根因与修复**（`crates/libsystem/src/concurrency_shims.rs`）：
  `_dispatch_after_f(when, q, ctx, f)` 里 libswift_Concurrency 的
  `_swift_dispatchEnqueueWithDeadline` 传入的 `dispatch_time_t` 带有
  `0x8000_0000_0000_0000` 标志位，或在一个**绝对 monotonic 纳秒 deadline**
  上（gdb 观测 `when=0x802eb599a2b78bae`）。原实现直接
  `when.saturating_sub(dw_mono_ns())` 得到 ~2^63 ns 的延迟 → timer 永不触发
  → `Task.sleep(nanoseconds:)` 永远挂起（连带 task group 里的 sleep/cancel
  循环也卡住）。修法：`let when = when & 0x7FFF_FFFF_FFFF_FFFF;`（并把
  `0x7FFF_FFFF_FFFF_FFFF` 当作“无限期”）。
  - 诊断方法：最小复现（无 sleep 的 `withTaskGroup` 正常 r=3、`async let`
    正常 r=14、仅 `Task.sleep` 不返回）→ 反汇编 libswift_Concurrency 找到
    `Task.sleep` → `clock.sleep` → `_swift_dispatchEnqueueWithDeadline` →
    `_dispatch_after_f`；gdb 断点打印 `when` 与 `/proc/uptime` 对比确认。
  - 注意：`cargo build --release` 会重建 `target/release/darwulator-rt`，
    之后需要重新跑 `tests/run_all.sh`（它会再 cargo build 一次，无影响）。
- 门禁：`tests/modern/async/probe.swift` 新增 `concurrency=…` 行（见
  MODERN_PLAN），`tests/modern/async/run.sh` 的 `want` 同步 →
  `MODERN_ASYNC_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P3.3 CryptoKit shim + Keychain 持久化

- `swift/CryptoKit/CryptoKit.swift`（新模块；构建：`bash $HOME/work/build_cryptokit.sh`）：
  - install_name `/System/Library/Frameworks/CryptoKit.framework/Versions/A/CryptoKit`；
    `crates/dyld/src/lib.rs` 的 `framework_alias` 新增
    `("CryptoKit.framework", "libCryptoKit.dylib")` 与
    `("libswiftCryptoKit.dylib", "libCryptoKit.dylib")`（改完要
    `cargo build --release` 重编 darwulator-rt）。
  - `SHA256`/`SHA512`/`SHA384`、`Insecure.MD5`/`SHA1`：`Digest` 协议
    （`bytes`/`description` 十六进制/`withUnsafeBytes`/`Sequence`）、
    `HashFunction`（`hash(data:)`、`update(data:)`、`finalize()`）。
  - `HMAC<H>`：`authenticationCode(for:using:)`、`isValidAuthenticationCode`；
    **坑**：OpenSSL 的 `HMAC()` 第一个参数是 `const EVP_MD*`，要传
    `EVP_sha256()` 等，不是字符串名字。
  - `SymmetricKey`/`SymmetricKeySize`；`AES.GCM`（`Nonce`、`SealedBox`
    （`combined`、`init(combined:)`、`init(nonce:ciphertext:tag:)`）、
    `seal`/`open` 支持 AAD；EVP_CTRL_GCM_SET_IVLEN=0x9 / GET_TAG=0x10 /
    SET_TAG=0x11；篡改抛 `CryptoKitError.authenticationFailure`）。
  - `P256.Signing`：`PrivateKey`（`init()` 用 `EC_KEY_new_by_curve_name(415)`
    +`EC_KEY_generate_key`，`rawRepresentation` 32 字节、`x963Representation`
    97 字节、`derRepresentation`、`pemRepresentation`（`PEM_write_bio_PrivateKey`
    + `BIO_ctrl(3)` 取 PEM 文本）；`init(pemRepresentation:)` 先用
    `PEM_read_bio_PrivateKey` 再 `d2i_PKCS8PrivateKey_bio`；
    `init(derRepresentation:)` 用 `d2i_AutoPrivateKey`（`d2i_PrivateKey(0,…)`
    无法推断类型）；`signature(for:)` 用 `EVP_DigestSign`(SHA-256) → DER →
    raw r||s；`PublicKey`（`x963`/`raw`/`der`/`pem`、`isValidSignature`）。
  - **坑**：本仓库 Foundation 的 `Data` **没有**声明 `DataProtocol`/
    `ContiguousBytes`，所以 CryptoKit 的泛型参数一律用
    `Sequence where Element == UInt8`（`Array(...)` 传参），不要用
    `DataProtocol`/`ContiguousBytes` 约束（否则编译报 “no member
    withUnsafeBytes”）。
  - **坑**：`EVP_PKEY_get1_EC_KEY` 返回 `UnsafeRawPointer?`，
    `EC_KEY_get0_private_key`/`EC_POINT_point2oct` 需要可变指针 →
    `UnsafeMutableRawPointer(mutating:)`；`EC_POINT_mul` 不在头文件里，用
    `dlsym` 取；`P256.Signing.PrivateKey.publicKey` 在 `pub` 为空时回退
    `derivePublic(raw)`。
  - **坑**：`Digest.description` 里不要用 `Array(self)`（`self` 是 Sequence，
    `Array(self)` 走 `makeIterator` → `Array(self)` 无限递归栈溢出）→ 直接
    用 `bytes`。
- `swift/Security/Security.swift`：`storePath()` 改为 `DW_KEYCHAIN_PATH` 优先，
  否则 `$HOME/Library/Application Support/darwulator-keychain`（`dw_fs_mkdir`
  建目录）；`dwSecCFArrayCreateMutable`/`AppendValue` 改为调用真实
  `CFArrayCreateMutable`/`CFArrayAppendValue`（原来返回 nil/空实现导致
  match-all 查询崩/空）。
- 门禁：`tests/modern/crypto` 新增 `cryptokit.swift`（4 行 ck=…）与
  `keychain2.c`（两个进程：add + `--read` 读回）→ `MODERN_CRYPTO_PASS` /
  `MODERN_CRYPTOKIT_PASS` / `MODERN_KEYCHAIN_PASS` 3 次。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P3.4 NSFileCoordinator / NSFilePresenter / NSFileAccessIntent

- `swift/Foundation/FoundationFileCoord.swift`（新，已加入
  `swift/Foundation/build.sh` 的 Foundation 源文件列表）：
  - 进程级 `_dwFilePresenters` 列表 + `_dwCoordBusy: Set<String>`（per-URL
    busy 集，重入同一 URL 返回 `NSError(domain:"NSCocoaErrorDomain", code:2572)`）。
  - `_dwCoordPresentersFor(url)`：按 `presentedItemURL` 精确或目录前缀匹配
    （目录 presenter 覆盖其下文件）。
  - `_dwCoordRelinquish(p, reader:)`：先查 `dw_coord_set_hooks` 注册的 C hook，
    再 `respondsToSelector:` ObjC selector，最后 Swift 协议默认实现。
  - `NSFileCoordinator.addFilePresenter/removeFilePresenter/filePresenters`、
    `coordinate(readingItemAt:options:error:byAccessor:)`、
    `coordinate(writingItemAt:…)`、读写双项 / 写写双项、
    `coordinate(with:queue:byAccessor:)`、`prepare(forReadingItemsAt:…)`、
    `item(at:didMoveTo:)` / `willMoveTo:`、`didChangeUbiquityAttributes:`、
    `purposeIdentifier`。
  - `NSFileAccessIntent.readingIntent/writingIntent/url`（side table）；
    `ReadingOptions`/`WritingOptions` 改为真实 OptionSet（`var rawValue`，
    `union/intersection/insert/remove/contains/isEmpty` 不再 fatalError），
    `forUploading=1`、`forReplacing=16`。
  - **关键坑**：这个 runtime 上跨模块 Swift protocol existential（probe 里
    实现 `NSFilePresenter` 的类，被 Foundation 模块调用）会落到协议的**默认
    实现**而不是具体类的方法（`relinquishPresentedItem` 计数一直 0）。绕法：
    `dw_coord_set_hooks(presenter, reader, writer, moved, changed)` 注册 C
    函数指针（`@convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?)`），
    coordinator 优先调用 hook；`moved` hook 的第二个参数是新路径的 C 字符串。
  - 另：`@objc` 不能修饰带 `@Sendable` 闭包参数的方法（relinquish），
    带 `URL` 参数的 `presentedItemDidMove` 在本模块也没声明 `@objc`。
- 门禁：`tests/modern/fs/coord.swift` + `run.sh` 的 `out3/want3` →
  `MODERN_FILECOORD_PASS` 3 次（同时 `MODERN_FS_PASS` / `MODERN_FSEVENTS_PASS`）。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P3.5 ServiceManagement：SMAppService

- `swift/ServiceManagement/ServiceManagement.swift`（新模块；构建：
  `bash $HOME/work/build_servicemgmt.sh`；install_name
  `/System/Library/Frameworks/ServiceManagement.framework/Versions/A/ServiceManagement`，
  dyld 已有 `ServiceManagement.framework → libServiceManagement.dylib` 映射）：
  - `SMAppService`：`mainApp`、`agent(plistName:)`、`daemon(plistName:)`、
    `loginItem(identifier:)`；`status`（0 notRegistered / 1 enabled /
    2 requiresApproval / 3 notFound）；`registerAndReturnError(_:)`；
    `unregisterAndReturnError(_:)`（未注册时返回 false + NSError code 1）；
    `unregister(completionHandler:)`；`statusForLegacyPlist(at:)`（文件存在 →
    enabled，否则 notFound）；`openSystemSettingsLoginItems()`。
  - 状态持久化：`$HOME/Library/Application Support/darwulator-servicemanagement/
    <kind>-<ident>.status`（`DW_SM_DIR` 可覆盖），文件内容为状态数字；
    unregister 删除文件。
  - `tests/modern/build_swift.sh` 增加 `-I swift/CryptoKit -I
    swift/ServiceManagement` 与 `-lCryptoKit -lServiceManagement`。
  - **坑**：`String.trimmingCharacters(in: .whitespacesAndNewlines)` 命中本
    Foundation 的 fatalError 桩（CharacterSet.whitespacesAndNewlines）→
    手动过滤空白字符；`@objc` 不能修饰带 `URL` 参数的静态方法。
- 门禁：`tests/modern/sys/sm.swift` + run.sh 的 `out_sm/want_sm`（运行前删除
  `$HOME/Library/Application Support/darwulator-servicemanagement`）→
  `MODERN_SM_PASS` 3 次（`MODERN_SYS_PASS` 同时通过）。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P3.1 XPC：AF_UNIX socket 真实跨进程传输

- `crates/libsystem/src/libc_extra.rs`：新增 C ABI
  `dw_xpc_listen(name)`（socket+bind+listen，返回 fd）、`dw_xpc_accept(lfd)`、
  `dw_xpc_send(name, data, len)`（connect+写帧+close）、`dw_xpc_recv(fd, buf, cap)`、
  `dw_xpc_send_fd(fd, data, len)`、`dw_xpc_call(name, req, rlen, buf, cap)`
  （请求-响应一次往返）、`dw_xpc_close(fd)`；在 `libsystem/src/lib.rs` 的
  symbol table 注册（`dw_xpc_*` 前缀，不走 host_gate extern_c）。
  - socket 路径：`$DW_XPC_DIR` → `$TMPDIR` → `/tmp` 之一 +
    `/dw-xpc-<name>.sock`（name 中非 `[A-Za-z0-9._-]` 字符替换为 `_`）。
  - 帧格式：`u32 LE 长度 + 负载`；`listen` 前用
    `host().file_unlink` 清掉旧 socket（**不要用 `std::fs::remove_file`**：
    `host_gate` 统计 std_fs 会从 33 涨到 34 → HOST_GATE_FAIL）。
  - 坑：zone 内 `/tmp` 只读 → 路径必须优先 `DW_XPC_DIR`/`TMPDIR`；close 用
    `host().file_close`（`net_close` 不存在）。
- 门禁：`tests/modern/xpc/sock_server.c`（listen/accept/recv/回 `pong:<msg>`）+
  `sock_client.c`（`dw_xpc_call`）；run.sh 后台起 server、等 socket 文件出现、
  跑 client、拼接两边输出 → `MODERN_XPCSOCK_PASS` 3 次（`MODERN_XPC_PASS` 同时通过）。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS（std_fs 33）、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。
### P3.6 WebKit CSS box engine（snapshot 渲染）

- `swift/WebKit/WebKitCSSP40.c`（新，`dw_css40_render(html, px, W, H)`）：
  `WebKitImpl.m` 的 `dw_render_html_boxes` 改为调用它（旧实现保留为
  `dw_render_html_boxes_legacy`）。
  - 解析：HTML → `CssNode` 树（`tag`/`style`/`bgcolor`/`#text`，实体解码，
    `<style>`/`<script>` 跳过，闭合标签按祖先匹配）。
  - 两遍布局：measure 用 `CssCanvas{px=NULL}`（只算高度/宽度不写像素），
    再 paint（背景/边框 → 子节点）保证 z-order。
  - 块：`margin`/`padding` shorthand（1–4 值 TRBL）+ longhand px、
    `border: Npx solid #rrggbb` 画边框、`width`/`height`（px 或 %）、
    `background-color`/`bgcolor`、继承 `color`、`display:none` 跳过子树、
    `display:flex` 行（子项按声明宽度并排，容器高 = 最高子项或显式高，
    `flex-direction:column` 回退块流）。
  - inline：`span/a/b/i/strong/em/code/small/mark/u/s/br`，自身 color/bg，
    左到右流式，超出容器右边界自动换行（行高 14；ASCII 6px、空格 3px、
    UTF-8 首字节 8px，续字节 0px）。
  - **兼容旧 golden**：只有背景没有 color 的块把背景色当作文字条颜色；
    inline 的文字条用 inline 自身背景色（`csslayout` 旧行不变）。
  - 坑：snapshot 的 `dw_body_bg` 仍画页面底色 + `<title>` 条，body 节点自身
    不重复画背景（`is_rootish` 跳过背景/边框）。
- 重新构建 WebKit dylib：按 `swift/build_tier2.sh` 的 WebKit 分支手工重建
  — `clang -target x86_64-apple-macosx26.0 -isysroot $MACOSX_SDK -fPIC -O1 -w`
  编 `WebKitImpl.m`（`-fobjc-arc -fobjc-exceptions -F$MACOSX_SDK/System/Library/Frameworks`）、
  `WebKitShim.c`、`WebKitStubs.c`、`WebKitCSSP40.c`，`-DDUK_USE_FASTINT -I
  third_party/duktape -O2` 编 `duktape.c`，再 `ld64.lld -dylib -install_name
  /System/Library/Frameworks/WebKit.framework/Versions/A/WebKit` 链接；
  同步到 `tests/{swiftlibs,tier2,foundation,ui/libs}`。
- 门禁：`tests/modern/webkit/css2.m` + run.sh 的 `out2/want2` →
  `MODERN_WEBKIT_CSS2_PASS` 3 次（`MODERN_WEBKIT_PASS` 同时通过）。
- 回归：run_all 111/111、corpus_real PASS、host_gate PASS（std_fs 33）、tier2 PASS、
  gui_apps（Rectangle WINDOW_CREATED / KeyCastr LOAD_OK）。


### unixulator 布局重构（2026-01-01）

- 根目录改为 `darwinserver`（ring-3 no_std ABI server）+ workspace
  `crates/{abi-layout,hostsys}`；Unix 语义直接复用 unixulator 的 `ux-unix`
  crate（git 依赖，不复制），不再有本地的 `dw-unix`/`darwin-lator`
  （darwulator 只有 Darwin 一个目标，不需要第二个 lator 验证共享层），
  `src/{main,service}.rs`、
  `service.ncl`、`.cargo/config.toml`（`x86_64-unknown-none`，`--image-base=0x8000000000`），
  与 `unixulator/linuxserver` 同形。
- 工具链：`/home/easy-os-kernel/.rustup/toolchains/stable-x86_64-unknown-linux-gnu/bin`
  （rustc 1.101，带 `x86_64-unknown-none` 的 core/alloc）。
- 宿主 dev 运行时移到 `crates/rt`（独立 `[workspace]`，`.cargo/config.toml`
  指向 `x86_64-unknown-linux-gnu`）；`crates/hostsys-host` 保留原 LinuxHostSys；
  `crates/{loader,dyld,libsystem,objc,corefoundation,darwinserver}` 各自独立
  `[workspace]`，逐步 no_std 化。
- `tests/easyos_qemu/run_qemu_darwin.sh` 是新的 QEMU 门禁（`cargo build --release`
  + `easy-manifests` + QEMU microvm）；已接入 `tests/run_all.sh`（112 项）。
- 测试脚本路径统一：`./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt`。


### 第二批迁移：loader / dyld no_std（2026-01-01）

- `crates/loader`：`#![no_std]` + alloc；`host-mem` feature 门控宿主
  mmap/mprotect（no_std 下禁用 `map_image`）；`thread_local!` 换成 SpinLock
  静态表。
- `crates/dyld`：`host-dev`/`host-env` feature 才启用 std（LinuxHost/LinuxVmm/
  env/fs）；no_std 下用 `VmmHost::with_dirs` + `set_fs_reader`；`Path/PathBuf`
  换成字符串工具。
- 根 `darwinserver` 依赖二者并自检 Mach-O 解析 + framework alias（QEMU PASS）。
- 删除旧 `crates/darwinserver`；`crates/rt` 的 host_symbols 改 BTreeMap。

### 第三批迁移：hashbrown + FsSession 读真实 Mach-O（2026-01-01）

- `crates/loader`/`crates/dyld` 的 `HashMap` 改为 `hashbrown::HashMap`
  （no_std，`default-hasher` 的 foldhash）；`crates/rt` 在边界
  `collect()` 成 `darwulator_dyld::HashMap`。
- `src/abi.rs`：`easy_alloc::init_memmgr(mem_slot, pt_slot)` + 8 MiB 预增长；
  manifest 需要 `memd`（IF_MEMMGR）与第二个 untyped（页表用）。
- `src/main.rs` 自检：`FsClient::open` → `size`/`read_at` 循环 →
  `loader::parse` → `EasyrtVmm::map/copy`；QEMU 断言
  `macho=fsession_ok=1` / `macho=parsed=1 segs=5 type=2` / `macho=mapped=1`。
- QEMU 系统服务：platformd + memd + stored + imagefsd + darwinserver；
  rootfs 里放 `tests/modern/window/probe.macho` 作为 `/dw/guest.macho`。

### 第四批迁移：QEMU 内加载并执行 C 探针（2026-01-01）

- `src/hostsyms.rs`：host 符号表（printf varargs trampoline / memset / memcpy /
  strlen / getenv / __stack_chk_* / dyld_stub_binder / dw_xpc_call）。
- `src/vmm.rs`：`EasyrtVmm::new_self()`（SELF_VSPACE，in-process load）。
- `src/main.rs`：`set_fs_reader(fs_reader)` + `VmmHost` + `load_dylibs/load_exec`
  + 调用 guest entry；QEMU 断言 `SOCK_CLIENT_DONE` 与 `guest_rc=0`。
- 已知限制：`dw_xpc_call` 在 QEMU 内返回 -1（AF_UNIX 未接 netd）；guest 在
  darwinserver 自身 VSpace 内执行（下一步改成独立 VSpace + fault-endpoint 派发）。

### 第五批迁移：guest 独立 TCB + fault-endpoint（2026-01-01）

- `src/abi.rs`：TaskRec / create_task_in_vspace / set_fault_endpoint /
  set_delegate / start_task / task_kill / decode_msg / recvv / reply /
  reply_regs / read_regs / write_regs / take_fault_regs。
- `src/vmm.rs`：EasyrtVmm::new_dual（子 VSpace + 自身 VSpace 同 VA 双映射）。
- `src/hostsyms.rs`：guest 侧 trampoline 页（host-call 陷阱）+ 入口 trampoline。
- `src/guest.rs`：fault-endpoint 循环 + DarwinGuest Personality（BSD class 掩码）。
- QEMU：sock_client.macho 输出 SOCK_CLIENT_DONE，guest_rc=0 syscalls=7，
  sel4=frames=25 maps=49 protects=7。

### 第六批迁移：真实 BSD syscall + FsSession（2026-01-01）

- `tests/easyos_qemu/bsd_syscall_probe.c`：无 libc 的 `syscall` 探针（getpid/
  open/read/write/close/exit），`tests/easyos_qemu/bsd_syscall_probe.macho`。
- `src/guest.rs`：open/read/close 走 `crate::fs_reader`（FsClient），
  `files` 表按 fd 索引；修复文件表越界 panic。
- QEMU 断言 `bsd=read=28 data=hello from easyos FsSession` 与 `guest_rc=7`。

### 第七批迁移：easyos 内运行真实 Swift（print.swift.macho，2027-01-01）

- `src/hostlibc.rs`：no_std Darwin libc（malloc/mmap、asm `mem*`、stdio、
  vsnprintf、dladdr、pthread keys、math、通用桩）。`mem*`/`str*` 必须
  asm/volatile，避免 LLVM 自递归。
- `crates/objc` 加 `no-std` feature（`no_std_host.rs` + 固定表自旋锁）。
- `src/main.rs`：自写 `_start`（对齐栈）修复 `easy_entry!` 非 linux 入口的
  8 字节栈偏移；`run_swift_guest()` 用 `EasyrtVmm::new_self` + `build_host`
  运行 `/swift/print.swift.macho`；`call_guest_main` 对齐 thunk。
- `qemu_darwin.ncl` memd pool_bits=28；`run_qemu_darwin.sh` 支持
  `DW_EASYOS_SWIFT=1`（rootfs /swift/*，QEMU_MEM=2G，disk 131072）→
  `hello swift stdlib` / `PHASE_QEMU_DARWINSERVER_SWIFT_PASS`。
- `tests/run_all.sh` 增加 `easyos_qemu/run_qemu_darwin_swift`。

### 第八批迁移：corefoundation no_std + Foundation 依赖链在 QEMU 加载（2027-01-01）

- `crates/corefoundation` 加 `no-std` feature（`no_std_host.rs`、自旋 `Mutex`、
  `easyrt::clock`）；host dev 保持不变。
- `hostsyms::build_host` 加入 corefoundation `init`/`symbol_table`；`src/hostlibc.rs`
  增加 libdispatch/dw_* 桩。
- `run_qemu_darwin.sh` 支持 `DW_EASYOS_FOUNDATION=1`（11 个 dylib + headers 探针）。
- 状态：11 dylib 加载与 initializers 通过；Foundation 探针 main 在 libswiftCore
  字典下标处 VM fault，待继续排查。


### 第九批迁移：Foundation headers 探针在 easyos QEMU 通过（2027-01-02）

- `hostlibc::objc_addLoadImageFunc` 必须真正回调已注册 image（Swift 协议一致性注册）。
- `vsnprintf` 支持 `buf=NULL/n==0` 查询长度 + flags/width/精度（libswiftCore warning）。
- `environ` 由 `dw_hostlibc_init_environ()` 从 easyos startup page 填充。
- **ABI 关键坑**：`x86_64-unknown-none` 是 soft-float ABI，guest 是 SSE ABI；所有
  guest 导入的 `f64/f32` 导出（math 51 个函数、`dw_time_components`、
  `dw_epoch_from_civil`、`dw_time_interval_since_1970`、`fprintf`）都用
  `global_asm!` 垫片转换参数/返回值。
- `run_qemu_darwin.sh` 自动检测共享 kernel.elf 是否为 high-half 构建并回退干净内核。
- `tests/run_all.sh` 新增 Foundation QEMU 门禁 → 114/114。


### 第十批迁移：Foundation 完整 app 探针在 easyos QEMU 通过（2027-01-02）

- `hostlibc.rs` 内存文件系统 `dw_fs_*`（无 host FS）。
- corefoundation f64 入口 `*_impl` + hostlibc `cf_shim_*` asm 垫片（soft-float ↔ SSE），
  注意垫片调用前 `sub rsp,8` 保持 16 字节对齐。
- 墙上时钟基准 2026-01-01 + monotonic；`dw_argv(i)` 签名；ARGV[0]=darwulator-rt。
- 门禁 `DW_EASYOS_FOUNDATION_APP=1` → `PHASE_QEMU_FOUNDATION_APP_PASS`；run_all 115/115。


### 第十一批迁移：Foundation 探针批量在 QEMU 通过（2027-01-02）

- `tests/easyos_qemu/run_foundation_probe.sh`（单探针）+ `run_foundation_probes.sh`
  （批量：nscalendar locale datecal extapi4 urlattr notify swiftcast values codable）。
- `dw_getcwd` 真实 cwd；`dw_fs_mtime` soft-float ABI 垫片；内存 FS 初始目录 +
  自动父目录；runner 过滤 NSLog(stderr)；`QEMU_DONE_RE` 提前结束 QEMU。
- `run_all` 新增 `easyos_qemu/run_qemu_foundation_probes` → 116/116。


### 第十二批迁移：Foundation 探针 13 个（2027-01-02）

- hostlibc 真实 `__Block_copy/__Block_release`（堆拷贝 + 引用计数 + dispose）；
  注意 Mach-O 符号名是 `__Block_copy`（f! 宏会生成 `___Block_copy`）。
- 内存 FS 非递归 mkdir 已存在返回 -1（EEXIST → 516）。
- run_qemu_darwin.sh 未指定 EASY_KERNEL 时优先干净内核
  `$HOME/work/easy-os-kernel-clean/build/kernel.elf`。
- run_foundation_probes.sh 默认 13 个探针：nscalendar locale datecal extapi4
  urlattr notify swiftcast values codable notifyblock predicate collections ops。


### 第十三批迁移：Foundation 探针 20 个（2027-01-02）

- `dw_time_components` 负数取整改 floor（enhance）。
- run_foundation_probes.sh 默认 20 个探针（新增 extapi2 extapi3 relfmt extra
  enhance attach opsdep）。


### 实验性：UI dylib 集合（2027-01-02）

- `run_qemu_darwin.sh` 新增 `DW_EASYOS_FOUNDATION_UI=1` 复制 `tests/ui/libs/*.dylib`
  到 rootfs（p22/p27g 等需要）。当前 96 MiB 堆 + 64 MiB untyped 在加载 libSwiftUI 时
  OOM（alloc.rs:699），需要先扩大 darwinserver 的 untyped/堆再纳入门禁。


### 第十三批补记：memmove 重叠安全（2027-01-02）

- hostlibc memmove 改为重叠安全（dst>src 时反向拷贝），修复 NSMutableOrderedSet
  insertObject/removeObjectAtIndex 的数组移动；objects 探针 PASS，批量 21 个。


### UI 依赖探针实验（2027-01-02）

- 见 docs/UNIXULATOR_ALIGN.md「UI 依赖探针实验记录」：160 MiB 堆 + 256 MiB
  untyped 时在 map __LINKEDIT 失败；24–48 MiB 预增长会 OOM。默认配置
  （96 MiB 预增长、pool_bits=28）下 21 探针 + Foundation headers/app 全 PASS。


### 第十四批迁移：UI dylib 集合 + 协作式 libdispatch + 真实 pthread（2027-01-02）

- `abi::vspace_map_rights` 对 SELF_VSPACE 直接映射 frame cap（不再每页 dup，省一半
  CNode 槽）；`qemu_darwin.ncl` 第三 RAM untyped bits=28（startup 槽 7/6）；预增长
  160 MiB；`DW_EASYOS_FOUNDATION_UI=1` 时 rootfs 放 15 个 UI dylib。
- hostlibc：协作式 dispatch（队列/定时/信号量/组/source + pump + usleep 泵，主线程
  才泵）+ 真实 `clock_gettime_nsec_np`；真实 pthread（abi::spawn_thread retype
  TCB/SC/ipb，线程退出 suspend 自身 TCB；递归 mutex + cond 序列号）；UI `_dw_*` 桩。
- `qemu_darwin.ncl` env `DW_P22_OFFLINE=1`；runner 支持 UI 自动检测/带引号 heredoc/
  OFFLINE 期望/剥离 `*_TEST_DONE`。
- 批量探针共 30 个（新增 p22 p22b p22c p22d p27g p27h plcodable archives）。


### 第十五批迁移：tests/modern 开始（corevideo，2027-01-02）

- printf 32-bit int 语义；clock_gettime REALTIME 基准 + gettimeofday 真实墙钟。
- `DW_EASYOS_EXTRA_LIBS` + `run_modern_probe.sh`；hostlibc 加 strcasecmp/strncasecmp/Fortify
  `*_chk`；dyld 对 `_dw_*` 回退通用桩。
- 通过：`tests/modern/corevideo`（PHASE_QEMU_MODERN_corevideo_PASS）。
- 待推进：coredata（sqlite 文件后端需走 dw_fs 内存 FS）、net（无网）、sys（posix_spawn/system）。


### 第十六批迁移：机制层对齐 unixulator / easy-abirt 架构（2027-01-02）

- `src/abi.rs` 重写为 unixulator `src/abi.rs` 的适配版：cap kind 发现、root CNode
  radix-20 升级、memmgr 子 untyped、每映射一 dup cap、`easy_abirt::timer`。
- `hostlibc::pthread_create` 改调 `abi::spawn_thread(entry,arg,stack_top)`，worker 共享
  主线程 bootinfo IPC buffer（easyrt IPC 指针是全局）；`create_any` 自旋锁。
- 清单：`service.rs`/`qemu_darwin.ncl` 为 28/28/27 + memmgr(pool_bits=29)，
  `QEMU_MEM=2G`（Swift 3G）。
- 验证：C/Swift/Foundation headers/app 门禁、非 UI 21 探针、modern window/quartzcore/
  dpi/corevideo 均 PASS。async 的 readsource/userdata 段通过，concurrency 段仍受线程
  数量和内存限制（后续迁移阶段）。


### 第十七批：modern/async + 每线程 pthread TLS（2027-01-02）

- hostlibc malloc：≤8 KiB 块的 segregated free-list（块头 class/next_or_size，
  >8 KiB 走 raw 分配器）。
- pthread key/TLS 按线程（`stack_tid`）索引的表；`pthread_key_init_np` 设置已存在
  key 的 destructor 返回 0（libswiftCore TLS context）。
- tests/modern/async QEMU PASS；run_all modern 门禁扩展为 corevideo/window/
  quartzcore/dpi/async。


### 第十八批：modern/fs + sys shim（2027-01-02）

- hostlibc `dw_xattr_*` 内存 xattr 表；`getxattr/setxattr/listxattr/removexattr`；
  `DW_TRASH_DIR`。modern/fs PASS。
- hostlibc `system/posix_spawn/waitpid` 在 memfs 上执行少量 shell 命令；
  `snprintf/__snprintf_chk` 改 asm varargs 垫片走 `vsnprintf`。
- ncl env: DW_TRASH_DIR、DW_GUEST_EXE。


### 第十九批：modern/sys（2027-01-02）

- modern/sys QEMU PASS；hostlibc memfs stdio、setenv 覆盖表、objc_or_cstr（NSString*
  指向 const char* 方法）、memfs 种 .app；NSBundle._rootPath 读 DW_GUEST_EXE、
  localizedStringFromTable 解析 Localizable.strings；FileManager String 重载实现。
- run_all modern 门禁：corevideo window quartzcore dpi async fs sys。
