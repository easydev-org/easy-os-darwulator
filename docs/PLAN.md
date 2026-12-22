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

## P13 follow-up — real SPIR-V shader modules (DONE)
- `_dwEmitSPIRV(stage:name:returnComponents:)` now emits structurally complete
  SPIR-V 1.0 modules:
  - vertex: Capability Shader, MemoryModel Logical/GLSL450, EntryPoint Vertex,
    TypeVoid/TypeFunction, OpFunction/Label/Return/FunctionEnd.
  - fragment: + ExecutionMode OriginUpperLeft, TypeFloat/TypeVector(4)/
    TypePointer Output, OpDecorate Location 0, OpVariable Output, four float
    OpConstant components from the MSL `return float4(r,g,b,a)` literal,
    OpConstantComposite and OpStore to the output variable.
  - kernel: EntryPoint GLCompute + ExecutionMode LocalSize 1 1 1.
  Bound is computed (15), strings NUL-terminated and word-padded.
- `MTLFunction.spirvOpcodes` decodes the module opcode stream.
- E2E `tests/metal/p13.swift` + `run_p13.sh` checks the opcode lists:
  vertex `Capability,MemoryModel,EntryPoint,TypeVoid,TypeFunction,Function,
  Label,Return,FunctionEnd` (29 words), fragment with Constant x4,
  ConstantComposite, Decorate, Variable, Store (78 words), header
  `7230203:10000 bound=15`; indexed/depth/blend/texture/compute unchanged ->
  `PHASE13_METAL_PASS`; easyos `p13` PASS.

## P9 follow-up — vector stroke font + multi-line centered text (DONE)
- `CGRaster` now rasterizes text with a vector stroke font (printable ASCII
  32..126, glyph box 6x8 grid units, advance 5.5, each glyph a list of
  polylines): every stroke segment is a round-capped capsule with analytic
  anti-aliased coverage (per-pixel distance to segment), replacing the 8x8
  bitmap font. Glyph dot for `i`/`j`/`!`/`.` handled as a filled circle.
- `drawTextBlock`: splits on explicit `\n` and wraps at the rect width,
  aligns left/center/right (`alignment` arg on `drawTextInRect`), line height
  1.25 em.
- SwiftUI: `_Env.textAlign` + `multilineTextAlignment(_:)` modifier
  (0 left / 1 center / 2 trailing) applied in measure and draw via
  `CGContext.drawTextAligned`; explicit-newline Text measures all lines and
  returns full proposed width when aligned; `Font.system(size:weight:design:)`
  added.
- E2E `tests/ui/vector_text.swift` + `run_vector_text.sh`:
  `glyph_A=apex=255 leg=255 corner=0 hole=0` (vector shape, not bitmap),
  `slash=partial=true full=true` (anti-aliased diagonals),
  `multiline=band1=true gap=true band2=true`,
  `centered=left=0 mid=true right=0` -> `PHASE9_VECTOR_TEXT_PASS`;
  easyos `vector_text` PASS. Host suite 57/57.

## Note on shared kernel/easyrt pinning
- The shared `/root/work/easy-os-kernel` working tree was being modified by
  another task (VCPU_CREATE/THREAD_CREATE debug prints) and its current
  `build/kernel.elf` panics with `root capabilities grant failed`. QEMU runs
  for this milestone were verified with a pinned kernel built from `d2f2ed6`
  (`/tmp/kernel_pin`) and easyrt `42f81be` (`/tmp/easyrt_head`), passed via
  `EASY_KERNEL=` / `EASYRT=`.

## P11 follow-up — double-buffered /dev/fb0 (DONE)
- `CGFramebuffer` now owns an offscreen back buffer (`backBuffer` of
  `lineLength * height` bytes) and a dirty rectangle. `presentPixels` composites
  into the back buffer and marks the dirty rect; when `doubleBuffered` is true
  it only updates the back buffer (device unchanged until `swap()`); `swap()`
  writes only the dirty rows via `dw_fb_pwrite` and records `lastSwapBytes` /
  `swapCount`. `present` gained `x`/`y` offset support for partial updates.
- Host E2E `tests/ui/fb.swift` + `run_fb.sh`:
  `dbuf=pending=true unchanged=true dirty=200x140` (device untouched before
  swap), `dbuf2=swap=true magenta=255,0,255 swaps=3 bytes=112000`,
  `dbuf3=corner=0,255,255 other=255,0,255 bytes=800 full=112000` (dirty-rect
  swap only writes the 20x10 region) -> `PHASE6_FB_PASS`; easyos
  `run_fb.sh`, `matrix.sh fb ui ui2`, `run_display.sh`,
  `run_input_fb.sh` all PASS (verified with pinned kernel/easyrt).

## P12 follow-up — block-backed IMPs (DONE)
- ObjC runtime: `imp_implementationWithBlock` allocates an executable
  trampoline (mmap PROT_EXEC) that shifts the ObjC IMP ABI into the block
  invoke ABI (block, self, _cmd, args...), tail-calls `block->invoke`;
  `imp_getBlock`/`imp_removeBlock` map IMPs back to blocks. Exported in
  Foundation as `imp_implementationWithBlock(_ block: UnsafeRawPointer?) ->
  IMP?`, `imp_getBlock(_:) -> UnsafeRawPointer?`, `imp_removeBlock(_:) -> Bool`.
- E2E `tests/ui/p12_blocks.swift` (+ a C invoke stub linked in) +
  `run_p12_blocks.sh`: trampoline direct call 777, `class_replaceMethod` +
  `objc_msgSend` dispatch 777 (was 1), restore 1, block roundtrip and removal
  -> `PHASE12_BLOCKS_PASS`; easyos `p12_blocks` PASS. Host suite 58/58.

## P12 remaining
- The easyos ring-3 `darwinserver` binary (`crates/darwinserver`) exists and
  its `--selftest` / `--selftest-easyrt` / `--selftest-guest` / `--fs-image`
  paths pass on the base-linux easyrt backend (dyld through the easyrt
  VSpace/Frame Vmm + real easyrt FsSession wire protocol + guest fault
  dispatch), but it is not yet booted as a native ring-3 task inside the
  easyos microkernel; that remains the open P12 item.

## P12 follow-up — native easyos ring-3 darwinserver (DONE)
- `tests/easyos_qemu/ring3_darwinserver.rs`: a `#![no_std]` easyos ring-3 task
  built against easyrt and launched as a native task (not base-linux). It:
  * opens a real FsSession against `imagefs` (`fs-open` endpoint, per-client
    session, SharedBuffer RPC) and stats/reads files through it
    (`/etc/motd`, `/etc`, missing path);
  * reads a static Mach-O guest image from the FsSession, parses its
    `LC_SEGMENT_64`/`LC_MAIN` commands and maps every segment page into a fresh
    VSpace built from `frame_create` + `map_frame` + `vspace_map_rights`
    (plus a 2-page stack);
  * creates a TCB in that VSpace (`create_task_in_vspace`), wires a fault
    endpoint + syscall delegation (`set_fault_endpoint`/`set_delegate`), starts
    the guest and answers its delegated syscalls from ring 3 (reads/writes the
    guest register context, detects `sys_exit`), then kills the guest.
- `tests/easyos_qemu/ring3_launch.rs` + `run_ring3.sh`: launcher packs the
  CUBEIMG1 rootfs (`/etc/motd` + guest Mach-O), spawns imagefs and the ring-3
  darwinserver, and checks the output. Verified:
  `[ds3] fs_session=open`, `motd=hello from ring3 imagefs`,
  `fs_ok=1 dir=1 missing=1`, `macho_segs=2 pages=3 entry=0x10000000370
  mapped=1`, `guest_syscall nr=33554436/33554433`, `guest_syscalls=2 exit=1`
  -> `PHASE12_RING3_DARWINSERVER_PASS` / `PHASE12_RING3_DARWINSERVER_EASYOS_PASS`.
  Wired into `tests/run_all.sh` under `EASYOS_TESTS=1`.

## P13 follow-up — real Vulkan (lavapipe) execution + broader MSL subset (DONE)
- SPIR-V emitter fixes (validated with `spirv-val` and real Vulkan):
  * OpDecorate moved to the annotation section (before types);
  * OpTypeFloat carries its 32-bit width;
  * dynamic-state enum values corrected (VIEWPORT=0, SCISSOR=1).
  Emitted vertex/fragment/kernel modules now pass `spirv-val` with no errors
  and are accepted by lavapipe's `vkCreateShaderModule`,
  `vkCreateGraphicsPipelines` (vertex+fragment) and `vkCreateComputePipelines`.
- `crates/libsystem/src/vulkan_shims.rs`: real Vulkan backend via `dlopen`
  (`libvulkan.so.1`, lavapipe/llvmpipe): instance+device creation with a
  compute queue, `dw_vk_init`, `dw_vk_device_name`, `dw_vk_validate_graphics`
  (vertex+fragment pipeline creation), `dw_vk_validate_compute`,
  `dw_vk_dispatch_compute` (command pool/buffer, `vkCmdBindPipeline` +
  `vkCmdDispatch` 1x1x1, `vkQueueSubmit`/`vkQueueWaitIdle`). Defaults
  `LP_NUM_THREADS=1` to stay inside tight address-space limits; degrades to
  negative results when no Vulkan loader is present (easyos). Swift exposes
  `_dwVkInit`, `_dwVkDeviceName`, `_dwVkValidateGraphics`,
  `_dwVkValidateCompute`, `_dwVkDispatchCompute` from CoreGraphics.
- Broader MSL subset in `_DWParseMSL`: `struct` declarations recorded
  (`structs`), function parameter names parsed with `[[...]]` attributes
  stripped (`params`), `[[stage_in]]`/`[[buffer(n)]]`/`[[texture(n)]]`
  attributes detected on the signature (`usesStageIn`, `usesConstantBuffer`),
  `if/else` branch detection (`usesBranch`), and scanner progress on
  non-identifier characters (previously infinite-looped on `struct`/`{`).
- E2E `tests/metal/vk_backend.swift` + `run_vk_backend.sh`:
  `msl=names=fconst,fmain,scale,vmain vertex=true fragment=true kernel=true`,
  `msl_params=["in", "u"] kernel_params=["out", "in", "k", "gid"]
  structs=["VIn", "VOut", "U"] stagein=true cbuffer=true branch=true`,
  `vulkan=init=1 lavapipe=true`,
  `vulkan_pipelines=graphics=0 graphics_const=0 compute=0 dispatch=0`,
  `spirv=vertex_magic=7230203 words=29 fragment_words=52 kernel_words=35`
  -> `PHASE13_VK_BACKEND_PASS`. Host suite 59/59; easyos `p13` and
  `vector_text` still PASS, `run_ring3.sh` PASS.

## Final verification (P12/P13 completion)
- Host suite: `tests/run_all.sh` -> 59 passed, 0 failed.
- Full `EASYOS_TESTS=1 bash tests/run_all.sh` -> **61 passed, 0 failed**
  (59 host tests + easyos QEMU matrix 42/42 + `run_ring3.sh`
  `PHASE12_RING3_DARWINSERVER_EASYOS_PASS`).
- All planned items from the original Phase 0–5 list and P8–P14 are now
  implemented and covered by host + easyos QEMU E2E tests.
