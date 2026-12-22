# Plan

## Phase 0 — minimal vertical slice: DONE
- Swift 6.3.3 (Linux host) cross-compiles `x86_64-apple-macosx26.0` Mach-O.
- Rust `loader`: Mach-O parse, segment mapping, chained fixups (PTR_64 /
  PTR_64_OFFSET), fat slicing, exports trie, `__init_offsets`.
- Rust `dyld`: dylib graph, per-dylib 4 GiB bases, dependency-order fixups and
  initializers; platform services behind `dyld::Host`.
- Rust `libsystem`: Darwin libc ABI (stdio via asm va_list, strings, math,
  pthread TLS, Mach stubs, blocks, dladdr/image registry, getsectiondata).
- Rust `objc`: `objc_msgSend/Super2`, class/metadata lookup, NSObject root,
  ARC, `swift_isaMask`, `$sBOWV`, extended objc4 API, class registry from
  `__objc_classlist`, selector-name dispatch (`dw_objc_msg0/1`).
- Real `libswiftCore.dylib` + OnoneSupport + StringProcessing + RegexParser run:
  print/struct/enum/generic/Array/Dictionary/String/closure/@objc/@objc protocol.

## Phase 1 — CoreFoundation (Rust) + Foundation (in progress)
- [x] Rust CoreFoundation: CFString (UTF-8 + C cache, mutable, append, format
  va_list), CFArray, CFDictionary, CFNumber, CFBoolean, CFNull, CFData, CFURL,
  CFPropertyList XML parse/serialize, CFRunLoop timers/sources, CFAbsoluteTime/
  CFDate, CFNotificationCenter, CFEqual/CFHash/CFShow.
- [x] Swift `@objc` library (`tests/kit/DarwulatorKit.dylib`) loaded via
  `@rpath`, bridging a Swift class to Rust CoreFoundation.
- [x] Foundation classes in `libFoundation.dylib` (Swift `@objc` NSObject
  subclasses backed by Rust CF): `NSString`, `NSNumber` (Int64/Double),
  `NSArray`, `NSDictionary`, `NSData`, `NSURL`, `NSFileManager`, `NSDate`,
  `NSProcessInfo`, `NSJSONSerialization` (Rust CF JSON codec); file I/O via host
  fs shims (`dw_fs_*`); imported with plain `import Foundation`, callable from
  Swift API and the ObjC runtime.
- [ ] Vendor `swift-foundation` value types (Date/URL/Formatting) behind the
  Foundation module; `NSStream`/`NSBundle`; route fs shims to `FsSession`.
- [ ] Swift runtime gaps: Swift Concurrency (`_Concurrency`), Foundation
  `Bundle`/`FileManager`/`UserDefaults`/`JSONEncoder` over CF/VFS.
- [ ] easyos `darwinserver` skeleton: easyrt-backed `dyld::Host` (frames +
  vspace maps), fault-endpoint syscall dispatch (BSD + Mach traps), Mach ports,
  `FsSession` lower VFS.

## Phase 2 — CoreGraphics/CoreText/QuartzCore/AppKit + WindowServer protocol
## Phase 3 — SwiftUI (Swift) + ABI alignment with Apple swiftinterface
## Phase 4 — Metal (Swift @objc API) + Metal→Vulkan translator + MSL→SPIR-V
## Phase 5 — easyos zone integration, 5-zone concurrency, macOS oracle regression

---

# Status update (2026-12-22, after P0–P7)

The original Phase 0–5 list above is the starting plan. The work since then
has been driven by explicit milestones; the plan is now tracked as:

## Completed milestones

- **Phase 0** — minimal vertical slice: Swift 6.3.3 cross-compiles
  `x86_64-apple-macosx26.0` Mach-O; Rust `loader` / `dyld` / `libsystem` /
  `objc`; real `libswiftCore` + OnoneSupport + StringProcessing + RegexParser;
  `@objc` classes, protocols, generics, collections, closures.
- **Phase 1** — CoreFoundation (Rust) + Foundation (Swift): CFString/Array/
  Dictionary/Number/Boolean/Null/Data/URL/PropertyList/RunLoop/Date/
  NotificationCenter; Foundation NS* classes; PropertyListEncoder/Decoder
  (XML + binary), CFDate, NSExpression/NSComparisonPredicate/NSBlockPredicate/
  NSCompoundPredicate, format styles, plist/JSON/Codable/AttributedString/
  KeyedArchiver/URL/Date/FileManager/NotificationCenter/RegularExpression/
  Predicate/Formatter surfaces; 42 ObjC Foundation headers.
- **Phase 2** — easyos QEMU verification: real easyos microkernel boot under
  QEMU/KVM with imagefs + linuxserver + darwulator-rt; `tests/easyos_qemu/
  matrix.sh` runs every test in one boot and diffs guest vs host output.
- **Phase 3** — CoreGraphics / QuartzCore / AppKit / SwiftUI headless stack:
  `CGContext` recording backend, `CALayer` tree, `NSApplication`/`NSWindow`/
  `NSView`/controls, SwiftUI value-type Views + property wrappers + ViewBuilder
  + renderer.
- **Phase 4** — Metal API surface over a CPU software rasterizer +
  Metal→Vulkan command recorder (device/buffer/texture/MSL parser/render +
  compute pipelines/encoders/blit).
- **Phase 5** — AppKit/SwiftUI depth: event loop, responder chain, delegates,
  menus, controls, Auto Layout subset, `NSBezierPath`/`NSAttributedString`
  drawing; SwiftUI measure+place layout engine, Shape/Path/Gradients,
  ViewModifier, PreferenceKey, NavigationStack, Sheet/Alert, self-hosted
  Observation (`@Observable`), Environment/State scene persistence,
  animations; `ui2` E2E.
- **Phase 6** — framebuffer presentation: `CGRaster` software rasterizer +
  `CGFramebuffer` + Rust `fb_shims` (`/dev/fb0` fbdev ioctls + file fallback);
  host `fb` E2E and easyos QEMU `run_fb.sh` (pixel readback verified).
- **Phase 7** — rendering polish: macOS title bar traffic lights, per-op text
  color, glyph advance, path commit fix, ShapeStyle backgrounds (gradients),
  modifier precedence, PNG screenshot demo.

Current tests: host `tests/run_all.sh` 50/50; easyos QEMU single tests
`main`/`ui`/`ui2`/`metal`/`fb` pass (full matrix needs batching/timeout tuning).

## Next milestones (P8+)

- **P8 — interactive event loop**: `/dev/input/event0`/`event1` input pump →
  `NSEvent` (keyDown/keyUp, mouse move/down/up, scroll) → AppKit responder
  chain / SwiftUI state update → re-render and present to `/dev/fb0`; E2E with
  injected key/mouse events (launcher `input-page`), verifying pixel/state
  change.
- **P9 — 2D rasterizer quality**: anti-aliasing, arbitrary path/rounded clip,
  image (`CGImage`/PNG) drawing, vector fonts + multi-line/centered text,
  ScrollView clipping, alpha compositing optimizations.
- **P10 — AppKit/SwiftUI breadth**: `NSViewController`, `NSTableView`/
  `NSCollectionView`, `NSImage`/`NSImageView`, `List` reuse/scroll,
  `NavigationSplitView`, real `TabView`, `Layout` protocol, `alignmentGuide`,
  `Canvas`, `standardWindowButton(_:)` and real traffic-light buttons.
- **P11 — real display output**: easyos virtio-gpu scanout via `gpud`/
  `displaysrv` (from easy-os-cube), double-buffered `/dev/fb0`, dirty-rect
  refresh.
- **P12 — runtime/system**: Swift Concurrency (`_Concurrency`, async/await),
  ObjC runtime enhancements (swizzling, associated objects, KVO, full block
  ABI), native easyos ring-3 `darwinserver` + `FsSession`.
- **P13 — Metal→Vulkan real backend**: SPIR-V generation / lavapipe, indexed
  draw, depth/blend/texture sampling, broader MSL subset.
- **P14 — matrix stability**: batch `matrix.sh` or raise `QEMU_TIMEOUT` so
  `EASYOS_TESTS=1 tests/run_all.sh` reports 35/35; keep README/PLAN in sync.

## P8 — interactive event loop (DONE)
- Rust `crates/libsystem/src/input_shims.rs`: `dw_input_open/read/close`
  (Linux evdev `/dev/input/event0` keyboard, `event1` mouse; host tests can
  redirect via `DW_INPUT_FILE`/`DW_INPUT_FILE_MOUSE`). `_open/_read/_close`
  libc exports added.
- AppKit `_DWInputPump`: decodes 24-byte `input_event` records into `NSEvent`s
  (keyDown/keyUp with a default evdev keymap, mouseMoved from REL/ABS deltas,
  left/right mouseDown/mouseUp from BTN_LEFT/BTN_RIGHT), tracks mouse position
  clamped to the screen. `NSApplication.inputPump` + `pumpAndDispatch(window:)`
  + `run()` pumping; `eventHandler` hook; `NSControl`/`NSButton` `mouseDown`
  perform click (target-action).
- Host E2E `tests/ui/input.swift` + `tests/ui/run_input.sh`:
  `PHASE8_INPUT_PASS` (evdev key/mouse -> responder chain click; evdev click on
  NSButton hits action; evdev click on SwiftUI Button increments @State and
  re-render shows `count=1`).
- easyos QEMU E2E `tests/easyos_qemu/run_input_fb.sh` + `input_fb_verify.c`:
  launcher grants 120x80 fb0-buf + `input-page` ring, injector task pushes
  mouse REL moves + BTN_LEFT click, guest `tests/ui/input_fb.swift.macho`
  opens `/dev/fb0` + `/dev/input/event1`, pumps events, clicks the SwiftUI
  Button (count 0 -> 1), re-renders and presents to `/dev/fb0`; verifier reads
  the framebuffer back -> `PHASE8_INPUT_FB_EASYOS_PASS`.
- `CGRaster` gained `drawPixels` (RGBA8 scaled blit into a rect) for images.

## P9/P10 — 2D rasterizer quality + AppKit/SwiftUI breadth (DONE)
- `CGRaster`: anti-aliased rectangle/ellipse/rounded-rect/polygon fills
  (fractional edge coverage), true path clipping (`clipPath()` -> point-in-path
  test, rounded `cornerRadius` clips corners), `drawPixels` RGBA blit for
  images, sub-pixel horizontal text AA, soft drop shadows, ScrollView
  horizontal/vertical clipping, List white background + hairline separators,
  GroupBox rounded border.
- `CGImage` holds RGBA8 pixels; `CGContext.draw(image,in:)` routes to
  `drawPixels`; SwiftUI `Image(CGImage)` renders real pixels.
- AppKit `NSImage` (minimal PNG decoder: zlib/DEFLATE stored+fixed+dynamic
  Huffman, filters 0-4, RGB/RGBA) + `NSImage(contentsOfFile:)` +
  `NSImageView`; `NSWindow.standardWindowButton(.closeButton/.miniaturizeButton/
  .zoomButton)` creates real clickable traffic-light buttons wired to
  close/miniaturize/zoom.
- SwiftUI `NavigationSplitView` (sidebar 35% + detail), `TabView(selection:)`
  real tab switching, `Canvas` (CGContext drawing callback replayed),
  `Layout` protocol + `LayoutSubviews`/`LayoutSubview`/`ProposedViewSize` +
  `VStackLayout`/`HStackLayout` + `_LayoutContainer`, `alignmentGuide`
  (recorded), `ViewDimensions`.
- New E2E `tests/ui/p9.swift` + `tests/ui/p10.swift` + `tests/ui/run_p9.sh`
  -> `PHASE9_P10_PASS`; host 52/52.

## P11 — real display output (DONE)
- easyos QEMU E2E `tests/easyos_qemu/run_display.sh`: boots with
  `-device virtio-gpu-device`; launcher grants a 200x140 zone framebuffer as
  `fb-zone-a` SharedPages (+ `fb0-buf` for /dev/fb0), spawns `gpud` (virtio-gpu
  owner from easy-os-cube) and `displaysrv` (display front-end), guest runs
  `darwulator-rt tests/ui/fb.swift.macho` presenting the SwiftUI view to the
  same pages, then requests scanout through displaysrv. Output:
  `[gpud] res=1 200x140 pages create=1 attach=1`, `[gpud] scanout res=1 set=1
  present=1`, `[displaysrv] show zone=a res=1 ok=1`, `[disp] guest=0
  scanout_res=1` -> `PHASE11_DISPLAY_EASYOS_PASS`.

## P12 — runtime/system (DONE, partial)
- ObjC runtime: dynamic method table (`class_addMethod`, `class_replaceMethod`,
  `class_getInstanceMethod` with dynamic slots, `method_getImplementation`,
  `method_setImplementation`, `method_exchangeImplementations`, `method_getName`),
  associated objects (`objc_getAssociatedObject`/`objc_setAssociatedObject` with
  retain policy, `objc_removeAssociatedObjects`), selector registry
  (`sel_registerName`/`sel_getName`/`sel_isEqual`), `class_getName`,
  `class_respondsToSelector`; exported in the public `ObjectiveC/objc.h`
  header (BOOL, id/SEL/IMP/Method/Class, OBJC_ASSOCIATION_* policies).
- E2E `tests/ui/p12.swift` + `tests/ui/run_p12.sh` -> `PHASE12_OBJC_PASS`.

## P13 — Metal->Vulkan real backend progress (DONE, partial)
- Minimal SPIR-V module emission per shader (`_dwEmitSPIRV`: header,
  Shader capability, Logical/GLSL450 memory model, entry point with stage,
  empty function); `MTLFunction.spirv`/`spirvWordCount`/`spirvMagic`,
  `MTLRenderPipelineState.spirvModules`/`spirvSummary`,
  `MTLComputePipelineState.spirvModule`/`spirvWordCount`.
- `MTLRenderCommandEncoder.drawIndexedPrimitives` (uint16/uint32 indices,
  triangle + triangleStrip) with `vkCmdDrawIndexed` recording.
- Depth: `MTLTexture.depth` (depth32Float), depth clear, compare functions
  (`MTLCompareFunction`), depth write, `setDepthStencilState`.
- Blending: source/destination blend factors + add/subtract/min/max,
  RGB/alpha operations on `MTLRenderPipelineColorAttachmentDescriptor`.
- Texture sampling: `MTLTexture.sample(u:v:linear:)` (nearest/linear),
  `setFragmentSamplerState`, MSL `sample(...)` detection, `setFragmentTexture`
  in the rasterizer; cull mode (none/front/back).
- E2E `tests/metal/p13.swift` + `tests/metal/run_p13.sh` -> `PHASE13_METAL_PASS`
  (SPIR-V counts, indexed draw, depth rejection, 50% blend, texture sampling,
  compute shader module).

## P14 — matrix stability (DONE)
- `tests/easyos_qemu/matrix.sh` and `run.sh` default `QEMU_TIMEOUT` raised to
  600s so all tests run in one QEMU boot: full easyos matrix
  `38 passed, 0 failed` (~2m5s), including main + all Foundation tests +
  ui/ui2/fb/input/p12/metal/p13.

## P12 follow-up — Swift Concurrency + KVO/KVC (DONE)
- Swift Concurrency: `crates/libsystem/src/concurrency_shims.rs` provides the
  `_Concurrency` dylib's dependencies (dispatch_* single-thread inline stubs,
  `_pthread_main_np`, `_nanosleep`, `_clock_getres`, `_memset_s`, `_strncpy`,
  `___cxa_atexit`, `___cxa_pure_virtual`, `_os_release`, `_qos_class_self`,
  signpost/unfair-lock stubs, `__swift_tsan_acquire/release` data slots = 0,
  voucher stubs, `__dispatch_main_q`/`__dispatch_source_type_timer` data
  symbols). `crates/dyld` maps fat Mach-O slices (`x86_64_slice`) so
  `libswift_Concurrency.dylib` loads; `crates/rt` validates `__objc_classlist`
  pointers; `objc_allocWithZone` only walks Swift field-offset vectors when
  the +0x10 slot points into the guest image range.
- Host E2E `tests/ui/p12_conc.swift` + `run_p12_conc.sh`:
  `async/await` functions, `Task { }`, `TaskGroup` -> `PHASE12_CONCURRENCY_PASS`.
- KVO/KVC: `NSObject.addObserver(_:forKeyPath:options:context:)` /
  `removeObserver`, `setValue(_:forKey:)` (dispatches `set<Key>:` through the
  ObjC runtime and notifies observers via `observeValueForKeyPath:ofObject:
  change:context:` with a change dictionary + context), `value(forKey:)`
  (getter dispatch + fallback store), ObjC-selector wrappers
  (`addObserver:forKeyPath:options:context:`, `setValue:forKey:`,
  `valueForKey:`), runtime `dw_objc_msg4`/`class_getSuperclass`.
  Foundation declares the ObjC runtime entry points with `@_silgen_name` in
  Swift (keeping `ObjectiveCClang/objc.h` minimal so SwiftShims' ObjCShims.h
  placeholders stay consistent).
- Host E2E `tests/ui/p12_kvo.swift` + `run_p12_kvo.sh` -> `PHASE12_KVO_PASS`
  (`kvo=before=init after=alpha events=name:kind=0:ctx=1`, removal stops
  notifications).
- easyos QEMU: `easyos/p12`, `easyos/p12_conc`, `easyos/p12_kvo` all PASS;
  host `tests/run_all.sh` 56/56.
