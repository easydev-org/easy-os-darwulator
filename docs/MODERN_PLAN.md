# Modern macOS Application Compatibility Plan (P0–P3)

This plan is the condensed, priority-ordered companion to
`docs/ROADMAP_MACOS_APPS.md` (the long P27.3→P28 roadmap).  It was written
after reviewing windulator's `docs/MODERN_PLAN.md` (P3.0–P3.12, commit
`03a50c2`), and borrows its structure: every workstream has goal, concrete
API/ABI surface (measured against this repo's current state), acceptance
probe/gate, dependencies, and explicit non-goals.

Scope: **x86_64-apple-macosx26.x** "modern macOS" apps = Swift/SwiftUI/AppKit
desktop apps, modern ObjC apps, C/C++ apps, CLI tools (Rust/Go/C), and
SwiftPM/`.app` bundles.  Out of scope stays: arm64/Rosetta, 32-bit, Carbon,
ObjC GC, kernel extensions, Apple cloud/DRM (iCloud, StoreKit, FairPlay),
GPU-specific DirectX-level fidelity.

State at time of writing: hosts `tests/run_all.sh` **89/89**, `host_gate`
`extern_c=20`, `corpus_real` **25 real binaries**, GUI matrix
**KeyCastr + Rectangle LOAD_OK (rc=0)**.

---

## P0 — Foundation: ABI / loader / runtime hardening (mostly DONE)

**Goal**: modern app imports never hit `fatalError`/stubs at the ABI level;
dyld/ObjC/CF/Swift ABI edge cases are complete enough for third-party apps.

- **dyld/loader** (DONE): Swift `…Tj` dynamic-thunk → `…F/vg/vs/vM/Ma/Mn/N`
  alias resolution; flat namespace includes main's own exports
  (`__mh_execute_header`); `parse_exports` truncation bounds-check (fuzz 33
  cases bad=0); `libCoreFoundation.dylib` resolved as its own overlay dylib;
  `framework_alias` for OpenGL/CloudKit + stub dylibs.
- **ObjC runtime** (DONE): `objc_msgSend/Super2`, class/metadata lookup,
  `class_addMethod/addIvar/addProtocol`, `class_copyMethodList/copyProtocolList`,
  `ivar_getName/getTypeEncoding`, `objc_getMetaClass`, `objc_allocate/dispose/
  registerClassPair`, ARC retain/release, `$sBOWV` value-witness correctness.
- **CoreFoundation overlay** (DONE): `_CFObject` protocol in
  `libCoreFoundation.dylib` and linked into `libFoundation`; `CFBundle*`,
  `CFRunLoop*`, `CFUUID*`, `CFString*`.
- **libSystem/CRT** (DONE, hostsys boundary): `hosts` is the only host OS
  boundary (`host_gate` extern_c 76 → 20); `os_unfair_lock` real atomic lock;
  blocks copy/dispose; dladdr image registry; asm va_list printf family;
  `_pthread_atfork`; `__strlcat_chk/__strlcpy_chk`; `___sincos_stret/f`; kqueue
  real subset (EVFILT_READ/WRITE/TIMER/USER, NOTE_TRIGGER, dup clone);
  `_vm_page_size`, `_fsctl`, `_fstatfs`, `_futimes`, `_random`, `_strcspn`,
  `_symlinkat`, `_proc_*`, `_malloc_zone_*`.
- **Swift ABI bridges** (DONE): FoundationBridgeP40 (bridge `Data/Date/
  Notification/Locale/Calendar`, `LocalizationValue`, `String.localized`,
  `NSNumber`, `NSNotificationCenter.Publisher`, `NSRunLoop.SchedulerOptions`,
  `CGFloat/Int32/UInt32(truncating:)`, `NSObject ==/_rawHashValue`,
  `KeyValueCodingAndObserving.observe`, `URL CustomStringConvertible`),
  `abi_aliases.s` for `So…`/`AC…` spellings, CoreGraphics/AppKit `ABIP40`
  (`CGImageGet*` C ABI, `CGRect` debugDescription, `NSImage` literal,
  `CGSound` beep).
- **Gates**: `tests/abi` baseline + symbolgraphs sync (`DW_ABI_REGEN=1`);
  `host_gate`; `oracle/fuzz.py`; `tests/corpus_real/scan.py` (0 missing).
- **Remaining (small)**: 20 `extern_c` are same-crate symbol-address externs
  (`objc/unwind.rs`, `lib.rs` `__setjmp/__longjmp`, `tlv.rs`
  `__tlv_bootstrap`) — migration value is low; keep them documented.

---

## P1 — Framework breadth for real apps (IN PROGRESS — this is the next priority)

**Goal**: real `.app` bundles (KeyCastr/Rectangle class: AppKit + SwiftUI +
Foundation + storyboard/delegate assembly) actually create windows, menus and
run their logic — not just `LOAD_OK`.

### P1.0 App assembly (storyboard / delegate / App.main) — **blocks Rectangle**

Current state (measured): `SwiftUI.App.main` renders the scene
(`_SwiftUIRenderer(480x360).renderScene(app.body._sceneNode)` →
`NSWindow` → `makeKeyAndOrderFront` → `NSApplication.run()`), but Rectangle's
`LC_MAIN` calls `AppKit.NSApplicationMain` directly (Apple SwiftUI inlines
`App.main` into `NSApplicationMain`), so it only registers with the window
server (`dw_ws_register_app`, pid name `darwulator`) and **creates no window**.
Root cause: Rectangle is a storyboard app (`Info.plist`
`NSMainStoryboardFile=Main`); `AppKit.NSStoryboard` `init(name:bundle:)` /
`instantiateController` are still `fatalError()` stubs, and
`objc_getClass("AppDelegate")` / `NSApplication` class lookup returns NULL
(Swift class registration path).
- **Do**: implement `NSStoryboard` minimal decoding (`Main.storyboardc` is a
  keyed-archive plist: `NSKeyedUnarchiver` on `objects` → `NSWindowController`
  / `NSViewController` / `NSApplicationDelegate` wiring), real `NSApplication`
  delegate instantiation from `NSPrincipalClass`/storyboard, `NSApp` global.
  Also audit AppKit `fatalError()` stubs along Rectangle/KeyCastr's paths and
  degrade them to defaults/`nil` (windulator P3.12 principle: clean degrade).
- **Acceptance**: `tests/gui_apps/run.sh` logs `Rectangle: WINDOW_CREATED
  title=…` (via `dw_ws_window_create`/`dw_ws_window_title`); KeyCastr still
  `LOAD_OK`; screenshot/structure golden of the window tree.
- **Status (done)**: Rectangle now runs to `WINDOW_CREATED` (via
  `DW_WS_TRACE=1`: `WINDOW_CREATE id=1 title="" 320x380 style=0x8003`).
  `NSWindow` registers with the window server at init time (`_wsSync()` in
  both `init`s) and `title` assignment syncs via `didSet`; `NSWorkspace`'s
  ObjC `sharedWorkspace` lives in an extension (adding members to a Swift
  class body shifts its vtable and breaks prebuilt clients). Gate:
  `tests/modern/window/run.sh` (MODERN_WINDOW_PASS). KeyCastr: LOAD_OK.

### P1.1 Shell / dialogs / tray / drag-drop (mirrors windulator P3.4)

Already have: `NSMenu`/`NSStatusItem`/`NSOpenPanel`/`NSPasteboard`/
`NSWorkspace`/`NSApplicationDelegate`, `dw_ws_menu_*`/`clipboard_*`/`drag_*`
(tests/ui/p21, p12).
**Do**: real `NSOpenPanel`/`NSSavePanel` controller (driven by scripted
clicks), `NSStatusItem` real status-bar button + menu tracking, `.lnk`-style
alias/apple-events open-file (`NSAppleEventManager` minimal),
`NSDocumentController` open/save, `NSSharingService` minimal.
**Acceptance**: `tests/modern/shell` probe (scripted open panel returns a
path); tray entry rendered by winsrv; `.webloc`/URL open.

**Status (done, P1.1 first slice)**: `tests/modern/shell/run.sh` →
`MODERN_SHELL_PASS` covers:
- `crates/libsystem/src/winsrv.rs` owns a dialog table (`dw_ws_dialog_create`,
  `_script`, `_pick`, `_cancel`, `_result`, `_pending`, `_count`) and a tray
  table (`dw_ws_status_register/_update/_remove/_count/_text/_clear_menu/`
  `_add_menu/_click/_menu_open/_menu_select/_rect/_hit`); the compositor draws
  the active dialog panel (title bar, name field, OK/Cancel) and the tray
  buttons at the right edge of the menu bar.
- `AppKitShellP11.swift`: `NSSavePanel.runModal` / `NSOpenPanel.runModal` build
  the dialog from the panel (title/directory/name field/multi-select/
  directory choice), block until scripted pick/cancel (`dw_ws_dialog_script`
  or harness `dw_ws_dialog_pick`), and publish `url`/`urls`; `NSStatusItem`
  registers on creation and syncs title/length/visibility/menu on
  `setTitle:`/`setLength:`/`setMenu:`/… (`NSStatusBarButton.setTitle:` goes
  through `_dwButtonTitleChanged`); `_dwStatusItemClick` /
  `_dwStatusItemSelectMenu` drive tray clicks and menu tracking (dispatches
  target/action or the menu item action).
- `NSWorkspace.open` resolves `.webloc` property lists to their URL and
  delivers it through `NSAppleEventManager` (kAEGetURL); the probe verifies the
  handler receives `https://example.com/from-webloc`.
- `NSDocumentController.openDocument(_:)` runs a scripted `NSOpenPanel` and
  opens the picked file (`openDocument(withContentsOf:display:)` in an
  extension to keep the vtable stable); `NSSharingService(named:)` /
  `perform(withItems:)` / `NSSharingService.Name.*` degrade cleanly (side
  table, no fatalError).
- **Gotcha**: do not add members or stored-property observers (`didSet`) to
  existing AppKit class bodies (NSWorkspace/NSButton/NSDocumentController/…):
  it shifts the vtable/layout and prebuilt clients (p21, modern shell) crash
  with SIGSEGV.  New API goes in `extension`s (AppKitP18 end / AppKitShellP11).

### P1.2 DPI / multi-monitor / display config (mirrors P3.5)

Already have: `dw_ws_display_*`, `CGDisplayBounds/PixelsWide/High/
GetActiveDisplayList`, `NSWindow.screenFrame`.
**Do**: `NSScreen` scale/DPI from display table, `CGDisplay*` for secondary
monitors, `NSWindow.backingScaleFactor`, `NSView.convertToBacking`.
**Acceptance**: `tests/modern/dpi` probe: 2 monitors (1024x768 + 1920x1080),
window `backingScaleFactor`, `CGDisplayBounds` for both.

**Status (done, P1.2 slice)**: `tests/modern/dpi/run.sh` → `MODERN_DPI_PASS`:
- winsrv displays carry an origin (`dw_ws_display_set_origin`,
  `dw_ws_display_bounds` → [x,y,w,h]); `dw_ws_reset`/`_add` keep origins in
  sync with the display list.
- `NSScreen.screens` uses the per-display bounds (multi-monitor frames with
  origins); `CGDisplayBounds` returns the secondary-monitor origin and
  `CGDisplayPixelsWide/High` = points × backing scale (Retina 1440×900@2 →
  2880×1800); `NSWindow.screen` returns the screen intersecting the frame;
  `NSWindow.backingScaleFactor` follows `screenFrame` (or `screen`), and
  `_dwToBacking`/`_dwFromBacking`/`_dwToScreen`/`_dwFromScreen` (NSWindow,
  NSView) scale by the window's backing scale.
- New probe lines: `multimon=scr1=1024,0 1440x900 scr2=100,200 bounds1=1024,0
  cgB1=1024,1440x900 px1=2880x1800 px2=3840x2160` and `winscreen=name=Built-in
  Retina scale=2.0 toB=20,40,60x80 fromB=10,20,30x40`.

### P1.3 Input / IME / hotkeys (mirrors windulator P3.6)

Already have: `input_shims` evdev reader, `NSApplication.inputPump` event
pump, `NSEvent` typed constructors, `_wsPumpEvents`.
**Do**: `NSTrackingArea`, `NSCursor` (real cursor state), `RegisterHotKey`
equivalent → `NSEvent` `WM_HOTKEY`-like dispatch, menu key equivalents
(`performKeyEquivalent` exists), IME composition events scripted
(`NSTextInputClient`), `NSApplication.activate`/foreground window.
**Acceptance**: `tests/modern/input` probe: hover/leave, hotkey fires, Alt+F4
closes window, IME composition string delivered.

**Status (done, P1.3 slice)**: `tests/modern/input/run.sh` → `MODERN_INPUT_PASS`:
- winsrv: IME composition/commit — `dw_ws_ime_set_marked(text)` posts input
  kind 11, `dw_ws_ime_commit(text)` posts kind 12 (clears the composition);
  payload in `State.ime_marked` / `ime_committed`, read via
  `dw_ws_ime_text(kind)` / `dw_ws_ime_committed_count()`.  Global hot keys:
  `dw_ws_hotkey_register(keycode, modifiers)` / `_unregister` / `_fire` /
  `_count` / `_info` (RegisterHotKey equivalent; `fired` counter per key).
- AppKit (`AppKitShellP13.swift`, `AppKitP21.swift`'s `_wsPumpEvents`): kind
  11/12 events are delivered to the key window's first responder via
  `_dwDeliverIME` (`NSTextView.markedText` while composing, `insertText` on
  commit; `NSTextInputClient` setMarkedText/insertText for conformers);
  `dwRegisterHotKey(keycode:modifiers:handler:)` / `dwUnregisterHotKey`
  dispatch on keyDown before normal key handling; Alt+F4 (keyCode 0x3d +
  option) closes the key window.  `NSEvent` keyDown/keyUp Cmd+Q key equivalent
  and evdev pump unchanged.
- New probe lines: `ime=marked1=にほ marked2=にほん text=日本 markedAfter=
  committed=1 last=日本 pendingMarked=true`, `hotkey=id=true count=1 fire=true
  fired=1 none=true unreg=true countAfter=0`, `altf4=before=3 after=2
  closed=true`.

---

## P2 — Graphics / Media / SwiftUI depth

### P2.1 CoreGraphics / CoreText / ImageIO (partly DONE)

Done: CGContext recording backend + CGRaster software rasterizer, text
AA/opsz alignment, `CGImage*` C ABI, `CGImageSource/Destination` ImageIO
tier2 gates, `CGRect/CGPoint/CGSize` extensions, display APIs.
**Do**: `CGFont`/`CTFont`/`CTLine`/`CTFrame` full (HarfBuzz/FreeType-backed,
like `ft_shims`), `CGImageDestination` PNG/JPEG/WebP/HEIC, PDF context
subset, `NSImage`/`NSBitmapImageRep` completeness (PNG encode/decode already
in tier2).  **Acceptance**: `tests/modern/imaging` probe (decode PNG/JPEG/
BMP/ICO → scale → encode PNG → pixel compare; GDI+-equivalent draw text and
check pixels).

**Status (done, P2.1 slice)**: `tests/modern/imaging/run.sh` →
`MODERN_IMAGING_PASS` + `MODERN_IMAGEIO_PASS`:
- ImageIO (`swift/ImageIO/ImageIOC.c`): BMP decode (24/32/8-bpp BI_RGB,
  top-down/bottom-up), ICO decode (PNG-in-ICO and BMP-DIB entries), JPEG
  encode via dlopen'd host libjpeg (`jpeg_CreateCompress`/`jpeg_mem_dest`/
  `jpeg_write_scanlines`; struct offsets verified against jpeglib.h 8),
  BMP encode (24-bit BI_RGB), destination type routing
  (`public.png`/`public.jpeg`/`com.microsoft.bmp`; `__CFConstantString`
  types like `CFSTR("public.jpeg")` are read directly), `CGImageSourceGetType`
  sniffing, `CGImageSourceCreateWithURL` / `CGImageDestinationCreateWithURL`
  via `dw_fs_read_file`/`dw_fs_write_file`.
- New probe lines: `png42=decode=4x2`, `bmp=encode=ok=1 bytes=78 roundtrip=4x2
  pixels=1x1->pngok=1`, `jpeg=encode=ok=1 bytes=662 roundtrip=4x2` (byte
  count is normalised to `N` in run.sh because libjpeg output size varies a
  few bytes), `ico=decode=1x1`; CoreText depth: `ct=glyphs=5 width=81 asc=29
  ink=true bbox=true`, `ctframe=lines=true origins=7 ink=true`.
- Build note: rebuild ImageIO only with `bash $HOME/work/build_imageio.sh`
  (`swift/build_tier2.sh` rebuilds ~112 dylibs); `tests/modern/build_swift.sh`
  now passes `-I swift/CoreText` so probes can `import CoreText`.

**Status (done, P2.1 slice — PDF context/document + WebP/HEIC destinations)**:
new gate `tests/modern/pdf/run.sh` → `MODERN_PDF_PASS` (run_all 104), plus
two new `modern/imaging` lines:
- `swift/CoreGraphics/CoreGraphicsPDF.swift` (new, linked into
  libCoreGraphics.dylib): PDF 1.4 writer — `CGPDFContextCreateWithURL(url,
  mediaBox, aux)` / `CGPDFContextCreate(consumer, mediaBox, aux)`,
  `CGPDFContextBeginPage`, `CGPDFContextEndPage` (serializes the CGContext
  ops recorded for the page: `setFillColor`/`setStrokeColor`/`setLineWidth`/
  `fill`/`stroke`/`fillEllipse`/`drawTextInRect` → `rg`/`RG`/`re f`/`re S`/
  `/F1 Tf Tj` stream operators), `CGPDFContextClose` (writes catalog, pages
  tree, page objects with `/MediaBox`, content streams, xref table and
  trailer; or appends to a CFData via `CGDataConsumerCreateWithCFData`).
  Reader: `CGPDFDocumentCreateWithURL` (validates `%PDF` magic, byte-level
  ASCII scanner for `/Type /Page` and `/MediaBox [a b c d]`),
  `CGPDFDocumentGetNumberOfPages`, `CGPDFDocumentGetPage`,
  `CGPDFPageGetBoxRect`, `CGPDFDocumentRetain/Release`, `CGPDFPageRetain/
  Release`, `GetTypeID`.
  Also adds the C-ABI `CGContext*` entry points C/ObjC clients call:
  `CGContextFillRect`, `StrokeRect`, `SetRGBFillColor`, `SetRGBStrokeColor`,
  `SetLineWidth`, `TranslateCTM`, `ScaleCTM`, `RotateCTM`, `SaveGState`,
  `RestoreGState`, `FillEllipseInRect`, `StrokeEllipseInRect`, `AddRect`,
  `BeginPath`, `MoveToPoint`, `AddLineToPoint`, `ClosePath`, `FillPath`,
  `StrokePath`, `Clip`, `ClipToRect`, `SetAlpha`.
- `swift/ImageIO/ImageIOC.c`: destination type routing now checks `webp` and
  `heic/heif` **before** `bmp` (`org.webmproject.webp` contains the substring
  `bmp` across `webm|p` — it was being misrouted to the BMP encoder);
  `dw_webp_encode_rgba` and `dw_heic_encode_rgba` (libheif context/image/plane/
  encode; writes to a temp file and reads it back).  **Real encoding (fixed
  later)**: the earlier "host libwebp is broken" diagnosis was wrong — the
  flat API was declared with the wrong signature.  libwebp actually declares
  `size_t WebPEncodeRGBA(const uint8_t*, int w, int h, int stride, float q,
  uint8_t **out)` and `size_t WebPEncodeLosslessRGBA(..., uint8_t **out)`
  (returns the size, stores the buffer in `*out`, freed with `WebPFree`).
  With the correct signature the lossy/lossless encoders work; the
  `DW_IMG_WEBP` gate is gone.  HEIC/HEIF selects the first encoder the host
  libheif provides: HEVC (1) → AV1 (4) → JPEG (9); this host has only the
  aomenc plugin, so the AV1 encoder produces a real `ftyp` HEIF container
  (`.heic`).  Probe now: `webp=encode=ok=1 magic=1 vib=1 bytes=148
  roundtrip=4x2` and `heic=encode=ok=1 bytes=481 ftyp=1 png=0`.
- New probe lines: `tests/modern/pdf/probe.c` — `ctx=1`, `closed=1`,
  `magic=%PDF-1.4 eof=1`, `doc=1 pages=2`, `page2=200x100`,
  `page1=200x100 nil=1`, `missing=1`; `imageio.c` adds
  `webp=encode=ok=1 magic=0 bytes=N roundtrip=4x2` and
  `heic=encode=ok=1 bytes=N ftyp=0 png=1` (byte counts normalised in run.sh).
- **CTFont / CGFont full surface (done, P2.1 slice 2)**: new gate
  `tests/modern/coretext/run.sh` → `MODERN_CORETEXT_PASS` (run_all 106):
  - `swift/CoreGraphics/CGFont.swift` (new): side-table `_cgFontData`
    (handle/name/units/ascent/descent/leading/numGlyphs, no stored properties
    on CGFont), loads fonts through the same `text_shims` TrueType engine
    (`dw_ct_font_create_path` / `dw_ct_font_units` / `ascent` / `descent` /
    `linegap` / `num_glyphs` / `glyph_id` / `advance` / `outline`), resolves
    names with the same family policy as CoreText (unknown names → nil).
    Wired CGFont stubs: `ascent/descent/leading/unitsPerEm/capHeight/xHeight/
    numberOfGlyphs/italicAngle/stemV/fontBBox/fullName/postScriptName`,
    `getGlyphAdvances`, `getGlyphBBoxes`, `getGlyphWithGlyphName`,
    `name(for:)`, `table(for:)`, `tableTags`, `variationAxes`,
    `copy(withVariations:)`, `createPostScriptEncoding/Subset`,
    `init?(_ name: CFString)`.
  - `swift/CoreText/CoreTextFontP39.swift` (new) + replacements in
    `CoreTextSurfaceP31.swift` / `CoreTextGlobalsP32.swift`:
    `CTFontGetBoundingBox`, `CTFontGetMatrix`, `CTFontGetSlantAngle`,
    `CTFontGetStringEncoding`, `CTFontGetSymbolicTraits` (name-based:
    bold/italic/mono) + `CTFontSymbolicTraits` statics (`traitBold` …
    `traitVertical`, `boldTrait` … `verticalTrait`) and set-algebra methods,
    `CTFontGetUnderlinePosition/Thickness`, `CTFontGetUnitsPerEm`,
    `CTFontHasTable`, `CTFontCopyAttribute`, `CTFontCopyTraits` (NSFontName/
    Size/SymbolicTraits attributes), `CTFontCopyFontDescriptor`,
    `CTFontCopyGraphicsFont` (→ `_cgFontMake`), `CTFontCreateWithGraphicsFont`,
    `CTFontCopyDisplayName`/`CTFontCopyName`, `CTFontCreatePathForGlyph`
    (outline polygons → CGMutablePath, scaled by pointSize/unitsPerEm, honours
    the matrix), `CTFontGetGlyphWithName`, `CTFontGetBoundingRectsForGlyphs` /
    `CTFontGetOpticalBoundsForGlyphs` (font-unit outline bounds scaled to
    points), `CTFontDrawGlyphs` (rasterizes via `font.rasterizeGlyph`, y-up
    positions converted to the y-down raster), `CTFontCreateCopyWithAttributes`,
    `CTFontCreateCopyWithSymbolicTraits`, `CTFontCreateWithNameAndOptions`,
    `CTFontCreateWithFontDescriptorAndOptions`, `CTFontGetTypeID` /
    `CTFontDescriptorGetTypeID`, descriptor create/copy/attribute helpers.
  - Probe: `font=name=DejaVuSans units=2048 glyphs=true asc=29 desc=7`,
    `metrics=box=true matrix=true underline=true slant=0.0`,
    `traits=normal=true bold=true italic=false mono=true`,
    `path=glyph=true nonnil=true box=true`, `bounds=union=true rect0=true
    rect1=true`, `draw=ink=true`, `cgfont=name=DejaVuSans upem=2048
    glyphs=true asc=1901 desc=-483 adv=true`, `cgbbox=w=true h=true stem=true
    italic=0.0`, `cginit=bold=true missing=true roundtrip=true`,
    `attrs=size=32 name=DejaVuSans copy=true`.
  - **P2.2 remaining modifiers (slice 3 — containerRelativeFrame(length:),
  contentTransition, geometryGroup, overlay(ShapeStyle))**: new probe line in
  `tests/modern/swiftui` → `mods3=rel=true trans=true group=true overlay=true`:
  - `containerRelativeFrame(_:alignment:_:)` now keeps the length closure
    (`_Mod.containerRelativeLength`) and `_draw` sizes the view to
    `length(containerLength, 1)` along each requested axis (placed with the
    alignment); a new `containerRelativeFrame(_ axes: Axis.Set, alignment:_
    length:)` overload in SwiftUIViewOverloadsP27.swift.  `containerRelativeFrames`
    is counted in `_RenderStats`.
  - `contentTransition(_:)` records a stable name (`opacity`/`interpolate`/
    `numericText`/…) in `stats.contentTransitions` (the earlier
    `effectModifiers` entry is kept); `geometryGroup()` increments
    `stats.geometryGroups`.  Both are handled in the early modifier switch
    (before the generic `symbolVariant`/caption lists) so they are not swallowed.
  - `overlay(_ style: ShapeStyle)` / `overlay(_ style:in:)` are real modifier
    nodes (`overlay.shape`): a `Color` fills the bounds (or the shape); other
    ShapeStyles (HierarchicalShapeStyle etc.) draw a placeholder fill in the
    current foreground colour; `stats.overlays` counts them.
  - `coordinateSpace(name:)` is now a modifier node instead of `return self`.
  - Self-golden updates: `tests/ui/run_p273.sh` `ops=273 → 282` (the new
    modifier nodes emit real draw ops), `tests/ui/run_p273e.sh` `events=75 →
    74` (coordinateSpace no longer lands in the eventModifiers bucket).
  - **Generic style makeBody (slice 5)**: the 10 style modifiers with real
    `styleBody` closures (`buttonStyle`, `toggleStyle`, `labelStyle`,
    `pickerStyle`, `textFieldStyle`, `menuStyle`, `formStyle`, `groupBoxStyle`,
    `tabViewStyle`, `tableStyle`) now also set `m.styleName` so
    `stats.styleApplications` records them; `ButtonStyleConfiguration.labelText`,
    `LabelStyleConfiguration.titleText`/`iconText` expose the label/title text
    (Label nodes are `[icon, title]`, so title = `children.last`), enabling
    custom styles that render the label as text.  Probe: `mods5=styles=true
    count=9 text=true other=true`.
  - **Animation depth (slice 6 — PhaseAnimator / KeyframeAnimator)**: new probe
    line `mods6=phase=true all=true kf=true trail=true tl=0.0/5.0/10.0 dur=2.0`:
    - `KeyframeTimeline` evaluates for real: `_ResolvedKeyframeTrackContent`
      collects `(time, value)` pairs (`add(_:duration:)`), `LinearKeyframe` /
      `CubicKeyframe` / `SpringKeyframe` / `MoveKeyframe` implement `_resolve`,
      `KeyframeTrack._resolve` forwards its content, `KeyframeTimeline.value(time:)`
      linearly interpolates via `Animatable.animatableData.interpolate(towards:amount:)`
      and `value(progress:)` maps to `progress * duration`; `KeyframesBuilder`
      gains `buildFinalResult(Keyframes)` / `buildPartialBlock(first: Keyframes)`
      overloads (ABI-additive).  Note: multi-keyframe tracks are limited by the
      recorded ABI of `KeyframesBuilder.buildPartialBlock(accumulated:next:) -> A`
      (the second track is dropped); single-keyframe tracks are complete.
    - `PhaseAnimator._makeNode` stores a `phaseBuilder`; drawing emits
      `stats.phaseAnimatorPhases` (all phases) + `stats.phaseAnimatorTexts`
      (each phase's text) and draws the phase at public `_dwPhaseIndex`
      (default 0).
    - `KeyframeAnimator._makeNode` resolves a `KeyframeTimeline` and stores
      `keyframeBuilder` + `keyframeDuration`; the `keyframeAnimator` modifier
      (all 4 overloads) stores `keyframeEval`/`keyframeDuration`; drawing samples
      0 / 0.5 / 1.0 into `stats.keyframeEvaluated` (e.g.
      `kf=0.0,kf=5.0,kf=10.0`) and draws the value at public `_dwKeyframeTime`.
    - Self-golden: `tests/ui/run_p273.sh` `anim=` line is now
      `anim=texts=phase,p0,k,k2` (PhaseAnimator/KeyframeAnimator draw only the
      selected phase / time value instead of concatenating every phase node).
  - **Private/internal modifiers + `menu` (slice 4)**: the previously unhandled
    `_Mod` names now have `_drawP19Modifier` cases that record stats and draw
    the child: `_statusBarHidden`/`_statusBar` (`stats.statusBarHiddenCount`),
    `_safeAreaInsets` (`safeAreaInsetModifiers`), `_tightPadding`
    (`tightPaddingCount`), `_automaticPadding`/`_ignoresAutomaticPadding`
    (`automaticPaddingCount`/`automaticPaddingIgnored`), `_listLinkedGroup`
    (`listLinkedGroups`), `_colorMatrix` (`colorMatrixModifiers`),
    `_backdropEffect` (`backdropEffects`), `_lineHeightMultiple`
    (`lineHeightMultiples`), `_trait` (`traitModifiers`),
    `_addingBackgroundGroup`/`_addingBackgroundLayer`
    (`addingBackgroundGroups`/`addingBackgroundLayers`), `_defaultContext`
    (`defaultContextCount`), `_detached` (`detachedCount`),
    `_texturedSegmentedControlStyle` (`texturedSegmentedStyles`), `_untagged`
    (`untaggedCount`); all are also appended to `stats.privateModifiers`.
    `menu` (VNode kind "Modified") renders the child and emits
    `[menu:<label>]` into `stats.texts`.  Probe: `mods4=private=true count=15
    statusBar=1 safe=1 tight=1 menu=true` (note `_lineHeightMultiple` is
    `internal` in SwiftUI so the probe cannot call it).
- Gotcha: CGFont is a prebuilt class → state lives in the side table;
    CoreGraphics cannot import CoreText, so CGFont uses its own resolver +
    `_cgFontMake(handle:name:)` / `_cgFontHandle` / `_cgFontNameFor` which
    CoreText calls for `CTFontCopyGraphicsFont` / `CTFontCreateWithGraphicsFont`.
    New source files must be explicitly kept when cleaning untracked files
    (`CoreGraphicsPDF.swift` was lost once this way and restored).
  - Gotchas: in this Foundation build `String.split(whereSeparator:)` +
  `Double(Substring)` returns nothing for ASCII digits, and `Substring`-based
  `range(of:)` is unavailable — the PDF parser therefore scans `[UInt8]`
  directly; `CGContext` C-ABI functions are emitted with `@_cdecl` from Swift
  (the class methods alone are not C symbols).

### P2.2 SwiftUI depth (in progress — the P27.3 work)

Current: Apple-ABI symbols for Sparkle/Rectangle resolved (**0 unresolved
Swift symbols**); `App.main` now renders scene→NSWindow.
**Do**: (per `docs/ROADMAP_MACOS_APPS.md` §3) finish `View` modifiers
(`popoverCore`, `accessibilityElement`, `help`, `ForEach`/`Section`/
`TextField`/`LazyState`/`Bindable`), `NSViewRepresentable` protocol table
stubs (44 C stubs in `FoundationAppleStubs.c` today — replace with real
default implementations), `App`/`Scene` (`WindowGroup`, `Settings`,
`MenuBarExtra`), `@Observable` integration.
**Acceptance**: `tests/ui/run2.sh` + `tests/swiftui_vm` goldens; Apple-ABI
client `swiftui_surface.swift` 100% symbol resolution.

**Status (done, P2.2 slice)**: `tests/modern/swiftui/run.sh` →
`MODERN_SWIFTUI_PASS` (symbol gates `swiftui_surface` 300/300 and
`swiftui_types` 849/849 already 100%; `swiftui_vm` golden PASS):
- **NSViewRepresentable for real**: `_renderAny` detects `any
  NSViewRepresentable` (previously it evaluated the opaque `body` → fatalError)
  via the generic `_dwOpenRepresentable`; `_ViewRepresentableWrapper._makeNode`
  calls `makeCoordinator()` → `makeNSView(context:)` → `updateNSView(_:context:)`
  and stores the NSView on `_VNode.nsView`; `_v2Measure` uses
  `fittingSize`/`intrinsicContentSize`; `_buildAppKitView` returns the hosted
  NSView (so the AppKit tree contains it); stats gain `representableCalls`.
- **Scene trees**: `renderScene` records `stats.sceneKinds` (depth-first
  WindowGroup/Settings/MenuBarExtra/Tuple via `_dwSceneKindList`); probe lines
  `scenes=kinds=Tuple+WindowGroup+Settings+MenuBarExtra titles=Main,,Tray`.
- **@Observable integration**: `renderUntilStable` wraps each action in
  `withObservationTracking` so mutating an `@Observable` property read during
  body evaluation sets `observationInvalidated` → `rerenders` increments and
  the view is re-rendered with the new state.
- **Additional modifiers (P2.2 slice 2)**: `accessibilityElement(children:)` now
  returns a real modifier node (was `return self`), recorded in
  `stats.accessibilityElements`; new `popoverCore(isPresented:attachmentAnchor:
  arrowEdges:content:)` (SwiftUI's internal spelling) builds a `_PopoverCoreView`
  whose node is handled by `_draw`: `stats.popoverCoreCalls += 1`, and when
  presented draws the popover card + content (`stats.popovers += 1`, texts
  include the popover content).  `help(_:)` already records `stats.helpTexts`.
  Probe: `mods=help=true element=true popover=true popText=true`.
- New probe lines: `repr=made=1 updated=1 view=Native cls=NSTextField calls=1`,
  `reprwin=title=RepWin hosted=true kinds=WindowGroup`,
  `observable=tracked=true rerenders=1 text=c=1,inc ctx=true count=1 ctx2=true
  before=2`.

### P2.3 Metal / QuartzCore / CoreVideo

Done: Metal→Vulkan translator (`vulkan_shims`, lavapipe), `MTL*` object model,
`CALayer` tree + render, `CVPixelBuffer`/`IOSurface` tier2.
**Do**: Vulkan-backed render path for real GPU, `MTLComputeCommandEncoder`
dispatch, MSL→SPIR-V minimal, `CALayer` masks/transforms, `CVDisplayLink`.
**Acceptance**: `tests/metal` + `tests/quartzcore` goldens; screenshot diff.

**Status (done, P2.3 slice — MSL software interpreter + real GLES3 backend)**:
`tests/modern/metal` now also runs the MSL interpreter and the real GL path
(`MODERN_METAL_PASS`, 3×):
- **Software renderer with MSL interpretation** (`swift/Metal/MetalMSL.swift`,
  new): when the vertex function returns a struct (`vertex VOut v(...)`),
  `MTLRenderCommandEncoder.drawPrimitives` runs the MSL body — vertex
  attributes (`[[stage_in]]` struct members read through the vertex
  descriptor), `constant U& u [[buffer(n)]]` uniforms (layout aligned 4/8/16
  bytes; `u.field` reads), arithmetic/swizzles/constructors (`float2/3/4`,
  `min/max/clamp/mix/smoothstep/dot/length/normalize/...`), `if/else`,
  `discard_fragment()`, texture `t.sample(s, uv)` with sampler address modes
  (repeat/mirror/clamp/zero), varying interpolation across the triangle,
  `setVertexBytes`/`setFragmentBytes`/`setFragmentBuffer` real.  The old
  `vertex float4` + VB-position path is kept unchanged (2D software path).
  Probe: `swmsl=px=128,128,0,128 uniforms=1` (tint (0,0.5,0,0) + scale 0.5 on
  red → (0.5,0.5,0,0.5)).
- **Real OpenGL ES 3.2 backend (Mesa llvmpipe)** (`swift/Metal/MetalGL.c` +
  `MetalGL.swift`, new; `MetalGL.o` linked into `libMetal.dylib` in
  `build_ui.sh`): loads `libEGL.so.1` at runtime through `dw_host_dlopen`
  (with `__EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/50_mesa.json`
  and `LIBGL_ALWAYS_SOFTWARE=1` so the Mesa software vendor is chosen — the
  default NVIDIA vendor cannot create a context without a DRM device),
  `eglGetPlatformDisplay(EGL_PLATFORM_SURFACELESS_MESA)`, GLES3 config +
  context, compiles arbitrary GLSL ES 3.00 vertex/fragment shaders, binds
  interleaved attributes (`a0`, `a1`, …), named uniforms (`mat4/vec4/vec3/
  float/int`), an optional RGBA8 input texture (`uniform sampler2D tex`) and
  an optional depth renderbuffer (`GL_LESS`), renders to an FBO and reads
  back RGBA8 (rows flipped to top-left origin).  Swift API:
  `dwGLInit()/dwGLRenderer()/dwGLVersion()`, `dwGLRender3D(...)`,
  `MTLDevice.renderGL3D(...)`, `MTLTexture.replaceWithGLRender(...)`,
  `_DWGLUniform`, `_DWGLAttrib`, `_MSLToGLSL.convert(...)`.  Probe lines:
  `gl=init=true renderer=true version=true` (llvmpipe / OpenGL ES 3.2),
  `gl3d=ok=true center=151,183,175,255 corner=0,0,0` (MVP matrix uniform +
  per-vertex colour), `gldepth=ok=true center=0,255,0` (near quad wins over
  far quad), `gltex=ok=true center=255,0,0,255`, `glmtl=ok=true
  px=0,255,0` (render into an MTLTexture).
- **GL backend wired into the Metal command path (`useGLBackend`)**: setting
  `MTLRenderPipelineDescriptor.useGLBackend = true` makes
  `MTLRenderCommandEncoder.drawPrimitives` / `drawIndexedPrimitives` run through
  the real GLES3 backend: `dwGLConvertPipeline(vinfo:finfo:)` turns the MSL
  vertex/fragment functions into GLSL ES 3.00 (`[[stage_in]]` struct members →
  `a0`, `a1`, …; `constant U& u` struct fields → same-named uniforms;
  `o.pos` → `gl_Position`, `o.<varying>` → `v_<varying>`; fragment `return e` →
  `_fragColor = e`; `t.sample(s, uv)` → `texture(t, uv)`), `_dwRunGLPipeline`
  packs the vertex data from the vertex descriptor + bound buffers/bytes, maps
  uniform struct fields (4/8/16-byte aligned), uploads an optional texture and
  the render pass clear colour, calls `dwGLRender3D` and writes the readback
  pixels into the render-target `MTLTexture`; the command recorder logs
  `vkCmdDraw` with `gl-vertexCount=…`.  Default `useGLBackend = false` keeps
  the software rasterizer (2D path).  Probe: `glpipeline=px=128,128,0,128
  same=true ops=true` — identical to the software MSL render of the same
  pipeline.
- **GL compute backend (`MTLComputePipelineDescriptor.useGLBackend`)**:
  `MetalGL.c` gains `dw_gl_compute(glsl, nbufs, buf_nfloats, buf_in, buf_out,
  nx, ny, nz, …)` — compiles a GLSL ES 3.10 compute shader (SSBOs:
  `layout(std430, binding = N) buffer B<N> { float b<N>[]; };`), binds the
  float buffers as SSBOs, dispatches `glDispatchCompute` + `glMemoryBarrier`,
  and reads back through `glMapBufferRange(GL_MAP_READ_BIT)` (llvmpipe's
  `glGetBufferSubData` returns zeroed data — use mapping).  Swift:
  `dwGLCompute(glsl:buffers:groups:localSize:)`; in `Metal.swift`,
  `MTLComputeCommandEncoder.dispatchThreadgroups` with
  `pipe.descriptor.useGLBackend == true` calls `_dwRunGLCompute`, which turns
  the MSL kernel body into GLSL (`buffer(n)` params → `b<n>[]`, `gid` →
  `int(gl_GlobalInvocationID.x)`, `local_size_*` from
  `threadsPerThreadgroup`), dispatches and writes the readback arrays back
  into the bound `MTLBuffer`s.  Probe: `glcompute=[4.0, 7.0, 10.0, 13.0]
  ops=true` (1,2,3,4 * 3 + 1).
- **GL indexed + instanced draws**: `MetalGL.c` gains `dw_gl_draw3d_ex(...,
  indices, nindices, instance_count)` (and `dw_gl_draw3d` forwards to it):
  `indices` → `glDrawElements` / `glDrawElementsInstanced` (`GL_UNSIGNED_INT`),
  `instance_count > 1` → `glDrawArraysInstanced`; `MetalGL.swift`
  `dwGLRender3D` takes `indices:`/`instanceCount:`.  `_dwRunGLPipeline` passes
  the remapped index buffer (from `drawIndexedPrimitives`) and
  `instanceCount`; `[[instance_id]]` params map to GLSL `gl_InstanceID`
  (`_dwReplaceIdent`).  `dwGLConvertPipeline` now strips MSL local struct
  declarations (`VOut o;`) and rewrites `o.<member>` → `gl_Position` /
  `v_<member>` using the variable name after the last `return`, keeps typed
  locals (`float x = …;` — GLSL accepts them once `float4` → `vec4` is
  mapped), and maps `float4/float3/float2` type names in bodies.  Probes:
  `glinstanced=left=255,0,0 right=0,255,0` (two instances: red left, green
  right), `glindexed=px=0,0,255,255` (`drawIndexedPrimitives` via
  `glDrawElements`).
- **GL sampler state (filters / wrap / mipmaps)**: `MetalGL.c` gains
  `dw_gl_draw3d_sampler(..., min_filter, mag_filter, wrap_s, wrap_t, mip)` and
  a `DWGLSampler` struct: `minFilter/magFilter` → `GL_NEAREST`/`GL_LINEAR`,
  `sAddressMode/tAddressMode` → `GL_REPEAT`/`GL_MIRRORED_REPEAT`/
  `GL_CLAMP_TO_EDGE`, `mipFilter != .notMipmapped` → `glGenerateMipmap` +
  `GL_LINEAR_MIPMAP_LINEAR` min filter.  `MetalGL.swift` adds `_DWGLSampler`,
  `dwGLRender3D(..., sampler:)` and `dwGLSamplerFromMTL(_:)`;
  `_dwRunGLPipeline` maps `fragmentSamplers[0].descriptor` into the GL
  sampler.  Probes: `glsampler=nearest=255,255,0 linear=127,128,64
  repeat=255,0,0 clamp=0,255,0` (2×2 texture sampled at 0.5/0.5 with
  nearest vs linear and at 1.25/0.25 with repeat vs clamp) and
  `glsamplerpipe=px=255,0,0,255` (MTL pipeline with texture + sampler through
  `useGLBackend`).
- **GL blend / cull / depth state across draws**: `MetalGL.c` gains
  `DWGLSampler` → `DWGLState` (`blend_enabled`, `src_rgb/dst_rgb/rgb_op`,
  `src_a/dst_a/a_op`, `blend_color`, `cull` 0 none/1 front/2 back,
  `depth_func` = `MTLCompareFunction` raw) with `gl_blend_factor` /
  `gl_blend_op` / `gl_depth_func` mappers and
  `dw_gl_draw3d_state(...)`; `dw_gl_draw3d_persist(...)` also takes
  `initial_rgba` / `initial_depth` and returns `out_depth` (depth texture
  `GL_DEPTH_COMPONENT32F` — GLES3's `DEPTH_COMPONENT24` only accepts
  `GL_UNSIGNED_INT` with `GL_FLOAT` uploads failing).  Swift:
  `_DWGLState`, `dwGLRender3D(..., state:, initialRGBA:, initialDepth:,
  outDepth:)`; `Metal.swift` keeps per-target `_dwGLTargetRGBA` /
  `_dwGLTargetDepth` (seeded on encoder clear) and `_dwRunGLPipeline` maps
  `ca` blend factors/ops, `enc.blendColor`, `enc.cullMode` and the depth
  compare function, passing the accumulated colour/depth back and forth so
  blending and depth tests work across multiple draws in one render pass.
  Probes: `glblend=px=255,255,0` (green then red additive), `glcull=none=0,255
  back=0,0 front=0,255`, `gldepthmulti=px=0,255,0` (near green wins over far
  red with LESS).
- **GL multiple render targets (MRT)**: `MetalGL.c` gains
  `dw_gl_draw3d_mrt(w, h, vs, fs, verts, nverts, stride, attribs, nattribs,
  uniforms, nuniforms, ntargets, out_rgba)`: compiles a GLSL ES 3.00 fragment
  shader with `layout(location = i) out vec4`, attaches up to 4 RGBA8 FBO
  textures (`GL_COLOR_ATTACHMENT0..3`) + `glDrawBuffers`, draws, then reads
  each attachment back via `glReadBuffer(GL_COLOR_ATTACHMENTi)` +
  `glReadPixels` (rows flipped to top-left).  `MetalGL.swift` adds
  `dwGLRender3DMRT(...) -> [_DWGLResult]` (outputs held in one flat `[UInt8]`
  sliced per target — avoids Swift's exclusive-access conflict with multiple
  array pointers).  Probe: `glmrt=count=2 ok=true t0=255,0,0 t1=0,255,0`
  (o0 red, o1 green from a two-output fragment shader).
- **GL stencil test**: `MetalGL.c` gains `glColorMask`/`glStencilFunc`/
  `glStencilOp`/`glStencilMask`/`glClearStencil` and
  `dw_gl_draw3d_stencil(w, h, vs_mask, fs_mask, mask_verts, nmask, mask_stride,
  mask_attribs, nmask_attribs, vs_color, fs_color, color_verts, ncolor,
  color_stride, color_attribs, ncolor_attribs, out_rgba)`: one FBO with an
  RGBA8 colour texture + a `GL_DEPTH24_STENCIL8` renderbuffer (both
  `DEPTH_ATTACHMENT` and `STENCIL_ATTACHMENT`); pass 1 draws the mask with
  `glColorMask(0,0,0,0)` and `GL_REPLACE` → stencil=1; pass 2 draws the colour
  geometry with `GL_EQUAL` 1 / `GL_KEEP`.  `MetalGL.swift` adds
  `dwGLRender3DStencil(...) -> _DWGLResult`.  Probe:
  `glstencil=ok=true left=0,0,255 right=0,0,0` (blue full-screen quad masked
  to the left half).
- Gotchas: EGL attribute arrays must end with `EGL_NONE` (0x3038) or
  `eglCreateContext` returns `EGL_BAD_ATTRIBUTE`; uniform `[[buffer(0)]]` and
  vertex buffer index 0 collide in the software path (`setVertexBytes(0)`
  overwrites the vertex buffer) — use buffer 1 for uniforms; Swift
  `String.trimmingCharacters(in:)` trims the *set* of characters from both
  ends but is unreliable for some inputs here — use a manual trim helper in
  the MSL parser.  In `dwGLConvertPipeline`, `String` slices from
  `range(of:)` are `Substring` — wrap in `String(...)` before
  `trimmingCharacters`.

---

## P3 — System services / distribution / runtime breadth

### P3.1 Networking / TLS / XPC

Done: `net_shims` (socket/bind/listen/accept/connect/send/recv/sendto/
recvfrom/poll), `NSURLSession`/`Network.framework` tier2, XPC in-process
dictionary/array/connection loopback, Mach port IPC (`mach_msg` send/rcv,
timeout, LARGE, bootstrap, reply ports).
**Do**: `NSXPCConnection` over real XPC transport; `SecTrust`/`Certificate`
chain verification (OpenSSL/rustls); `NSURLSession` HTTPS via TLS; WinHTTP
analog = `NSURLSession` real network.  **Acceptance**: `tests/modern/net`
against local Python HTTP/HTTPS server; `tests/tier2` keychain/xpc/mach.

**Status (done, P3.1 slice — NSXPCConnection / Listener / Interface behaviour)**:
new gate `tests/modern/xpc/run.sh` → `MODERN_XPC_PASS` (run_all 105):
- `swift/Foundation/FoundationXPC.swift` (new; compiled with Foundation via
  `Foundation/build.sh`) holds the state tables and transport logic:
  `_dwXPCListeners` (named services), `_dwXPCConnState` (per-connection
  active/suspended/pid/exportedInterface/exportedObject/remoteInterface/
  handlers), `_dwXPCProtocols`, `_dwXPCEndpointNames`.
- `swift/Foundation/FoundationSurfaceP28.swift`: the NSXPC* extensions now
  delegate to those helpers instead of `fatalError`:
  - `NSXPCListener(machServiceName:)`, `anonymous()`, `service()`,
    `delegate`, `endpoint`, `resume()/activate()/suspend()/invalidate()`.
  - `NSXPCConnection(machServiceName:options:)`, `(serviceName:)`,
    `(listenerEndpoint:)`, `current()`, `resume()/activate()`, `suspend()`,
    `invalidate()` (runs invalidationHandler), `exportedInterface`/
    `exportedObject`/`remoteObjectInterface`, `interruptionHandler`,
    `invalidationHandler`, `processIdentifier` (synthetic pid 1),
    `serviceName`, `endpoint`, `remoteObjectProxy` /
    `remoteObjectProxyWithErrorHandler` / `synchronousRemoteObjectProxy…`
    returning `_DwXPCProxy`; `resume()` looks up the listener and calls the
    delegate's `listener(_:shouldAcceptNewConnection:)` (a rejection sets the
    connection inactive and invokes the error handler with code 4099).
  - `NSXPCConnection.Options` is a working OptionSet (`privileged`, union/
    intersection/insert/remove/init(arrayLiteral:)).
  - `NSXPCInterface(with:)` / `(withProtocol:)` record the protocol name
    (`interfaceProtocolName`); classes/forSelector/setClasses degrade to
    no-ops.
  - `_DwXPCProxy` (plain Swift class, *not* an @objc NSObject): `echo:`,
    `ping`, `value`, `setValue:` forward to the connection's exported object
    via the ObjC runtime (`dw_objc_msg1`, the Foundation declaration) and read
    `lastEcho`/`lastValue` through `value(forKey:)`.
- Probe (`tests/modern/xpc/probe.swift`): `listener=accepted=1 connected=true
  name=com.example.dw.xpc pid=1`, `proxy=echo=echo:hi ping=pong
  setvalue=77`, `invalidate=called=1`, `reject=accepted=0 errored=1`,
  `anon=accepted=1 namePrefix=true`, `iface=set=true proto=EchoProtocol`.
- **HTTPS/TLS end-to-end + SecTrust chain verification (done)**:
  `tests/modern/net/run.sh` now also starts a python `ssl` HTTPS server
  (`tests/modern/net/tls-server.py`, certs generated with openssl: CA +
  SAN DNS:localhost leaf + unrelated CA) and runs `tlsprobe.macho` with
  `DW_TLS_CAINFO=tls-ca.pem` → `MODERN_TLS_PASS`:
  - `crates/libsystem/src/net_shims.rs` (`https_via_curl`): when
    `DW_TLS_CAINFO=<ca.pem>` is set (or `DW_TLS_VERIFY=1` for the system
    store) it sets `CURLOPT_SSL_VERIFYPEER=1`, `CURLOPT_SSL_VERIFYHOST=2` and
    `CURLOPT_CAINFO`; otherwise the historical permissive mode stays for
    offline tests.  Probe: good host `https=rc=0 status=200
    body=tls-ok:/secure hdr=1`; wrong host (`127.0.0.1` against a
    localhost-only cert) fails with `rc=-1004`.
  - `swift/Security/SecurityX509.c`: `DWTrust` now carries the SSL policy
    flag, expected hostname (from `SecPolicyCreateSSL`) and explicit anchors
    (`SecTrustSetAnchorCertificates`).  `SecTrustEvaluate` verifies the chain
    with the host OpenSSL (`d2i_X509` / `X509_STORE_new` / `X509_STORE_add_cert`
    / `X509_STORE_CTX_new` / `X509_STORE_CTX_init` / `X509_verify_cert` /
    `X509_VERIFY_PARAM_set1_host`, dlopen `libcrypto.so.3`), including validity
    dates and hostname; result 0 = proceed, 4 = failure.  Falls back to the
    old structural heuristic only when libcrypto is absent.
  - Consequence: the old synthetic cert (unsigned DER) is now correctly
    rejected (`trust=… result=4`, tier2 `eval=0 result=4 … evalWithError=0
    err=1`).  tests/modern/crypto adds real openssl-generated certs and checks
    `chain=good=1 badAnchor=1 badHost=1 caSelf=1 certs=1,1,1` (good leaf under
    its CA + hostname passes; wrong anchor CA fails; wrong hostname fails; a
    self-signed CA as its own anchor passes).
- Gotchas (cost a long bisect of a `modern/sys` regression):
  **never re-declare an existing Foundation/CoreFoundation symbol with
  `@_silgen_name` in a new file of the same module** — adding
  `@_silgen_name("dw_objc_msg1") private func _dwXPCMsg1` in
  FoundationXPC.swift made the module's ObjC→Swift bridge thunks mis-resolve,
  so `-[NSFileManager createDirectoryAtPath:withIntermediateDirectories:
  attributes:error:]` started returning 0 (ObjC callers failed) while Swift
  calls worked.  Call the existing Swift declaration (`dw_objc_msg1`) instead.
  Also keep `_DwXPCProxy` out of the ObjC runtime (no `NSObject` base /
  `@objc` members).  `NSXPCConnection.Options` must implement
  `init(arrayLiteral:)` etc. — `options: []` in probes hits them.

### P3.2 Threads / dispatch / async I/O

Done: `concurrency_shims` (dispatch queues serial/concurrent with worker
threads), `pthread_shim`, `DispatchSourceTimer`, real kqueue for tokio
(yazi/zellij/xh).
**Do**: full `libdispatch` (sources, groups, barriers, `DispatchWorkItem`
cancel), Swift Concurrency executor depth (MainActor ↔ runloop), overlapped/
async I/O semantics, `DispatchIO`, `OperationQueue` QoS.
**Acceptance**: `tests/modern/async` probe; stress loop; `tests/tier2`
dispatch_c.

**Status (done, P3.2 slice — DispatchData / DispatchIO / sources / queue-specific)**:
`tests/modern/async/run.sh` → `MODERN_ASYNC_PASS` (6 new probe lines):
- `swift/Dispatch/DispatchExtra.swift` (new): `DispatchData` (init from
  bytes/`UnsafeRawBufferPointer`/Sequence, `append`, `subdata(in:)`,
  `withUnsafeBytes`, `copyBytes`, `count`/`isEmpty`, `empty`), `DispatchIO`
  (`.stream`/`.random`, `read`/`write` with `ioHandler(done, data, error)`,
  `close`, `cleanupHandler`; implemented with POSIX `read`/`write`/`lseek`/
  `close`), poll-backed `DispatchSourceRead` / `DispatchSourceWrite`
  (`DispatchSource.makeReadSource(fileDescriptor:queue:)` /
  `makeWriteSource`, 40 ms `poll` loop on a worker thread, `.data`, cancel
  handler), `DispatchSourceUserDataAdd` (`add(data:)` coalesces while a
  handler is pending, `.data` returns the accumulated total).
- `swift/Dispatch/Dispatch.swift`: `DispatchWorkItem.wait()/wait(timeout:)/
  wait(wallTimeout:)` actually block on a semaphore until `perform()` (or
  return immediately when cancelled); `DispatchQueue._submit`/`sync` register
  the queue in `_dwQueueRegistry` and maintain a per-thread current-queue
  stack (`_DwSpecificStore`); `setSpecific(key:value:)` is now per-queue and
  `getSpecific` / `DispatchSpecificKey.get()` look up the currently executing
  queue first (then the thread-local fallback).
- New probe lines: `data=count=5 sum=15 sub=2,3,4 empty=true`,
  `io=w=true r=hello dispatchio rdone=true` (temp file write then read at
  offset 0), `readsource=pipe=true byte=true cancelled=true` (pipe + poll
  read source), `userdata=seen=7 total=7 merged=true`,
  `specific=a=A b=B distinct=true`,
  `workitemWait=result=true ran=true cancelledRan=false cancelWait=true`.
- Verified: run_all 101/101, corpus_real PASS, host_gate PASS, tier2 PASS,
  gui_apps (Rectangle WINDOW_CREATED / KeyCastr LOAD_OK), p22c dispatch
  tests unchanged PASS.

### P3.3 Crypto / certificates / keychain

Done: `Security`/Keychain tier2 gate (SecItemAdd/Delete, SecTrust basic).
**Do**: `SecKey` RSA/ECDSA sign/verify, `SecCertificate` X.509 decode,
`SecTrust` chain verify, `CryptoKit` shim (SHA/ECDSA/AES-GCM), Keychain
persistence to user dir.  **Acceptance**: `tests/modern/crypto` probe (RSA-2048,
ECDSA P-256, PBKDF2 vector, X.509 self-signed decode).

**Status (done, P3.3 slice — real SecKey crypto)**: `tests/modern/crypto/run.sh`
→ `MODERN_CRYPTO_PASS` (adds two probe lines):
- `swift/Security/SecurityX509.c`: `SecKeyCreateRandomKey` generates real
  RSA-2048 / EC P-256 keypairs through the host OpenSSL (`libcrypto.so.3`,
  dlopen + dlsym: `EVP_PKEY_CTX_new_id` (EVP_PKEY_RSA=6, EVP_PKEY_EC=408) +
  `EVP_PKEY_keygen` + `PEM_write_bio_PrivateKey` → DER kept in `DWKey.data`);
  `SecKeyCopyPublicKey` derives the SPKI public key; `SecKeyCreateSignature` /
  `SecKeyVerifySignature` use `EVP_DigestSign/Verify` with SHA-256 (ECDSA P-256
  or RSA PKCS#1 v1.5, chosen from the key kind / algorithm name);
  `SecKeyEncrypt` / `SecKeyDecrypt` (PKCS#1 padding via
  `EVP_PKEY_encrypt/decrypt`) and `SecKeyCreateEncryptedData` /
  `SecKeyCreateDecryptedData`; `SecKeyGetBlockSize` returns bits/8 for real keys.
- Probe: `ec=keygen=1 pub=1 sign=1 verify=1 tamper=0 sigok=1` and
  `rsa=keygen=1 pub=1 sign=1 verify=1 tamper=0 siglen=256 blocksize=256 enc=1
  dec=1 match=1` (tampered message fails verification, RSA decrypt round-trips).
- Build note: rebuild Security only with `bash $HOME/work/build_security.sh`
  (compiles SecurityC/SecurityStubs/SecurityX509 + Security.swift into
  `swift/Security/libSecurity.dylib`; copy to `tests/tier2/libSecurity.dylib`).
  **Gotcha**: declare `dw_host_dlopen`/`dw_host_dlsym` at the top of the file
  before first use; `BIO_get_mem_data` is a macro in OpenSSL, use
  `BIO_ctrl(bio, 3 /* BIO_CTRL_INFO */, 0, &pem)` (returns length) instead.

### P3.4 File system / console / FSEvents

Done: `fs_shims` host-backed (all file ops via `host()`), stdio, `fs_session`,
`NSFileManager` breadth, FSEvents tier2.
**Do**: real inotify-backed FSEvents (currently snapshot/placeholder),
`NSFilePresenter`/`NSFileCoordinator`, trash, xattr, extended attributes
`setxattr/getxattr`, `NSFileHandle` async, console VT (already host terminal
pass-through for TUI apps — zellij/yazi run).
**Acceptance**: `tests/modern/fs` probe (change notification on create/rename,
CopyFileWithProgress analog, final path).

**Status (done, P3.4 slice — inotify FSEvents / xattr / trash)**: `tests/modern/fs/run.sh`
→ `MODERN_FS_PASS` + `MODERN_FSEVENTS_PASS`:
- `crates/libsystem/src/watch_shims.rs` (new): inotify-backed recursive
  watch via dlopen of host libc (`inotify_init1` / `inotify_add_watch`):
  `dw_fs_watch_open` / `_next` (272-byte records wd/mask/cookie/name) /
  `_dirdesc` / `_add` / `_close` / `_available`; also the xattr shims
  `dw_xattr_get/set/list/remove` (dlopen libc getxattr/setxattr/listxattr/
  removexattr), wired into `_getxattr`/`_setxattr`/`_listxattr`/`_removexattr`.
- `swift/CoreServices/FSEventsImpl.c`: `fw_inotify_thread` uses the watch when
  available (falls back to the old polling thread otherwise): recursive
  subtree watches (new dirs added via `dw_fs_watch_add`), IN_CREATE/DELETE/
  MODIFY/CLOSE_WRITE/ATTRIB mapping, IN_MOVED_FROM+IN_MOVED_TO renamed pairing,
  `ItemIsFile`/`ItemIsDir` flags.
- `swift/Foundation/FoundationP34.swift` (new): `NSFileManager.moveItemToTrash(at:)`
  (target `$DW_TRASH_DIR` or `~/.Trash`, unique name on collision),
  `setExtendedAttribute`/`extendedAttribute`/`extendedAttributeNames`/
  `removeExtendedAttribute`; added to `swift/Foundation/build.sh`.
- New probes: `tests/modern/fs/fsevents.c` (`create=1 start=1`,
  `events=1 created=1 modified=1 renamed=1 removed=1 isfile=1 last=ok`),
  and `probe.swift` lines `xattr=set=true get=hello-xattr listed=true names=1
  remove=true gone=true`, `trash=moved=true gone=true inTrash=true`.
- Build notes: rebuild CoreServices only with `bash $HOME/work/build_coreservices.sh`;
  rebuild Foundation with `swift/Foundation/build.sh`; copy dylibs to
  `tests/tier2` and `tests/{foundation,swiftlibs,text/libs,ui/libs,metal/libs}`.

### P3.5 Packaging / bundle / launchd / Info.plist

Done: `Info.plist`/`NSBundle` paths, `.app` bundle layout, `NSApplicationMain`
real impl, `appName`/`NSStatusItem` register.
**Do**: `.app` launch via `open`/URL scheme, `LSMinimumSystemVersion`,
single-instance, `SMAppService` minimal, `CodeSign`/`SecStaticCode` permissive
verify, container dirs (`~/Library/Application Support`, Caches),
`NSUserDefaults` persistence to `~/Library/Preferences`, `Assets.car` minimal
decode, `.strings`/`.xcstrings` localization.
**Acceptance**: `tests/modern/sys` probe (version 26/26.x, bundle id,
no-signature error path, `CreateProcess`-equivalent `posix_spawn` with
attributes).

**Status (done, P3.5 slice — search paths / containers / .strings)**: `tests/modern/sys/run.sh`
→ `MODERN_SYS_PASS` (3 new probe lines):
- `swift/Foundation/FoundationP34.swift`: `_dwSearchPath(directory, domain,
  appID)` (NSPathUtilities numeric codes: 1 Applications, 5 Library, 6 Home,
  9 Documents, 12 Desktop, 13 Caches, 14 Application Support, 15 Downloads,
  17 Movies, 18 Music, 19 Pictures, 21 Public, 22 PreferencePanes, 23
  Application Scripts/<bundle-id>, 99 ItemReplacement, 102 Trash),
  `_dwSearchDirRaw(FileManager.SearchPathDirectory)` mapping the Swift enum,
  `NSFileManager.standardDirectoryURL(_:_:create:)`,
  `applicationContainerURL()` / `cachesContainerURL()` (per-app dirs under
  `~/Library/Application Support/<bundle-id>` and `~/Library/Caches/<id>`,
  created on demand), `_dwParseStrings` (classic `.strings` parser with
  `//` and `/* */` comments, quoted keys/values, escapes) and
  `NSBundle.localizedStringFromTable(_:table:value:language:)` (searches
  `<lang>.lproj/<table>.strings` for `DW_APPLE_LANGUAGES` / `AppleLanguages`,
  then `Base.lproj`, then `<table>.strings`, then `value`/key).
- `swift/Foundation/Foundation.swift`: `NSBundle.localizedString(forKey:
  value:table:)` now looks up the `.strings` tables; the NSFileManager int
  flavour `URLForDirectory:inDomain:...`, `URLsForDirectory:inDomains:` and
  `url(for:in:...)` return real paths instead of always `/tmp`.
- `swift/Foundation/FoundationSurfaceP28.swift`: `FileManager.url(for:in:
  appropriateFor:create:)` / `urls(for:in:)` implement real search paths
  (previously `fatalError`).
- Probe lines: `dirs=count=1 sup=1 caches=1 trash=1 exists=1` (Application
  Support / Caches / Trash match `$HOME/Library/...`, dir created),
  `container=dir=1 file=1 defaults=1` (container dir, NSUserDefaults persisted
  to `$DW_DEFAULTS_PATH` and read back with string/int keys),
  `strings=hello=Hello, Modern fallback=fallback` (`.strings` lookup from
  `en.lproj/Localizable.strings` via `DW_APPLE_LANGUAGES=en`).
- Gotchas: `String.trimmingCharacters(in:)` hits the `NSCharacterSet`
  fatalError stubs — use `split`/manual trimming; in ObjC probes create dirs
  with `system("mkdir -p ...")` and write text with C `fopen/fputs` (the
  ObjC `writeToFile:atomically:encoding:error:` selector is not bridged).
- Build: Foundation via `swift/Foundation/build.sh`, then copy
  `libFoundation.dylib` into `tests/{foundation,swiftlibs,text/libs,ui/libs,metal/libs,tier2}`.

### P3.6 Media / WebKit / CoreData / ML (later)

Per `docs/ROADMAP_MACOS_APPS.md` §6: AVFoundation (FFmpeg), WebKit (JSC),
CoreData/SwiftData (SQLite), CoreML/Vision.  **Acceptance**: per-framework
symbol gate + behavioral sample; this is explicitly the lowest priority
after P1/P2.

**Status (done, P3.6 slice — CoreData typed model + real SQLite schema)**:
new gate `tests/modern/coredata/run.sh` → `MODERN_COREDATA_PASS` (run_all 107):
- `swift/CoreData/CoreDataImpl.m`:
  - Model schema: `NSAttributeDescription.attributeType` (NSAttributeType),
    `NSEntityDescription.properties` / `propertiesByName` / `attributesByName`
    (also `init` registers the entity record), so the model describes typed
    attributes (strings / ints / doubles / booleans).
  - `NSManagedObject`: `entity`, `primitiveValueForKey:`/`setPrimitiveValue:`,
    `isDeleted`, `managedObjectContext`, keyPath aliases; persistent object
    ids — `MORec.oidnum` is a global counter mirrored into the SQLite
    `_dw_id` primary key and restored on load (so `objectID` survives reopen).
  - SQLite store: `dw_sqlite_save` builds one table per entity with columns
    from the model schema (INTEGER/REAL/TEXT chosen from `attributeType`),
    records the column list in `_dw_entities (name, attrs)`, runs
    `ALTER TABLE ADD COLUMN` for attributes added later, writes `_dw_id`
    explicitly, and returns the SQLite error message if an INSERT fails
    (save: returns NO and fills `NSError` with `NSSQLiteErrorDomain`).
    `_dwLoadFromStore` coerces TEXT values back to NSNumber using the model's
    attribute types.  On a brand-new database (empty `_dw_entities`) rows of
    entities not in the saved graph are cleared first, so sequential contexts
    saving to the same file do not accumulate stale rows.
  - `NSFetchRequest`: `sortDescriptors` (multi-key stable insertion sort with
    numeric/string comparison, last descriptor applied first), `fetchOffset`
    + `fetchLimit`.
  - `NSPersistentStoreDescription` (`type`/URL/options) and
    `NSPersistentContainer` (`persistentContainerWithName…`, `viewContext`,
    `loadPersistentStoresWithCompletionHandler:` adding the store to the
    coordinator, `newBackgroundContext`, `performBackgroundTask:`) plus
    context conveniences `performBlock:` / `performBlockAndWait:` /
    `obtainPermanentIDsForObjects:error:`.
  - Gotchas: Foundation's ObjC `NSMutableString` has no `appendFormat:` and
    `NSArray` has no `containsObject:` here — build SQL numbers with
    `snprintf` + `stringWithUTF8String:` and de-duplicate columns with a
    manual loop; `NSString componentsSeparatedByString:` also hit an
    unrecognized selector, so `_dw_entities.attrs` is split with `strchr`;
    `atoll`/`atof` are not in libsystem → local `dw_atoll`/`dw_atof`;
    `[NSArray arrayWithObject:]` is unavailable → use
    `[NSMutableArray array]` + `addObject:`.
- Probe (`tests/modern/coredata/probe.m`): `schema=attrs=3 types=700,300,500`,
  `saved=1 err=- count=4`, `sort=Dave,Bob,Alice,Carol` (age asc, name desc),
  `paged=2:Bob,Alice`, `pred=and=1:Alice`, `pred=contains=2`, `pred=or=3`,
  `reopen=count=4 name=Alice age=30 typed=1`, `ids=persisted=1`,
  `incremental=cols=4 nick=1` (ALTER TABLE + reopen), `ctx=block=2 perm=1`.
  Note: `IN`/array membership on NSString is unreliable in the Foundation
  predicate engine → the probe uses AND/BEGINSWITH/CONTAINS/OR combinations.
- Cross-check: the SQLite file contains `_dw_entities` (`Person` →
  `name,age,score`) and a `Person` table with INTEGER/REAL/TEXT columns;
  `tests/tier2` coredata client (insert/fetch/delete + JSON/SQLite file
  round trip) still passes (`persisted name=Carol age=41`).

**Status (done, P3.6 slice — AVFoundation playback timeline + WebKit DOM)**:
new gate `tests/modern/media/run.sh` → `MODERN_MEDIA_PASS` (run_all 108):
- `swift/AVFoundation/AVFoundationImpl.m`:
  - `AVPlayer` state moved to a side table (`AVPlaybackRec`): `rate`
    (setting a positive rate after the end restarts from 0), `currentTime`
    as a `CMTime` (real `-currentTime` replaces the old `double` property),
    `seekToTime:` / `seekToTime:toleranceBefore:toleranceAfter:` /
    `seekToTime:completionHandler:`, `playImmediatelyAtRate:`,
    `replaceCurrentItemWithPlayerItem:`, `actionAtItemEnd`.
  - `addPeriodicTimeObserverForInterval:queue:usingBlock:` and
    `addBoundaryTimeObserverForTimes:queue:usingBlock:` (block observers),
    `removeTimeObserver:`; a driving method `-_dwAdvanceBy:` advances the
    simulated clock by `seconds * rate`, fires the periodic block, fires
    boundary blocks when a threshold is crossed, and on reaching the item
    duration pauses (`AVPlayerActionAtItemEndPause` → rate 0) and posts
    `AVPlayerItemDidPlayToEndTimeNotification` with the item as object; an
    explicit `AVPlayerItemDidPlayToEndTimeNotification` NSString constant is
    defined here (the generated Stubs.c had a weak function stub).
  - `AVURLAsset`: readability probe (`readable`); `AVPlayerItem.status` is
    `AVPlayerItemStatusFailed` (2) for a missing file and ReadyToPlay (1)
    otherwise.  `AVURLAsset.isPlayable` stays YES (tier2 compat).
  - `AVQueuePlayer` (`queuePlayerWithItems:`, `initWithItems:`) added.
- `swift/AVFoundation/AVFoundationShim.c`: CoreMedia `CMTime` C helpers
  (`CMTimeMake`, `CMTimeMakeWithSeconds`, `CMTimeGetSeconds`, `CMTimeCompare`,
  `CMTimeIsValid`) — the runtime has no CoreMedia dylib, so clients that link
  `CMTimeMake` resolve from libAVFoundation.
- `swift/WebKit/WebKitImpl.m` (`evaluateJavaScript:`): the DOM injected into
  Duktape is now real: `document.title`, `document.body.innerHTML` /
  `textContent` / `innerText` (tags stripped from the HTML),
  `document.documentElement.outerHTML`, `document.readyState`, and
  `document.getElementById(id)` / `querySelector` find the element by
  `id="…"` or `name="…"` and return `{id, innerHTML, innerText, textContent,
  value}` (plain JS helpers instead of a Proxy — no trap support needed).
- Probe (`tests/modern/media/probe.m`): writes a 2 s WAV, then
  `media=asset=1 item=1 player=1 playable=1`, `duration=2.00 status=1`,
  `play=rate=1 tcs=2`, `advance=periodic=1 t=0.5`, `advance2=periodic=2
  t=1.5`, `seek=time=0.5 done=1`, `end=rate=0 tcs=0 ended=1 boundary=1
  notify=1`, `missing=asset=1 status=2`, `webkit=title=DOM Page`,
  `dom=DOM Page|Hello DOM text=has-text`, `dom2=byid=Para text`.
- Gotcha (cost a crash): Foundation's `NSMutableArray` has no working ObjC
  `objectAtIndex:` (lookup returned 0x10 → SIGSEGV); in ObjC code enumerate
  with `for (id o in array)` or use `objectAt:`.  The boundary observer used
  `objectAtIndex:` and crashed the probe until switched to fast enumeration.

**Status (done, P3.6 slice — CoreML model prediction + Vision request/handler
objects)**: new gate `tests/modern/ml/run.sh` → `MODERN_ML_PASS` (run_all 109):
- `swift/CoreML/CoreMLImpl.m` (new; linked with `CoreMLShim.o CoreMLStubs.o`
  into `libCoreML.dylib`): `MLFeatureValue` (int64/double/string/pixel
  buffer/multi-array, `undefinedFeatureValueWithType:`, `isEqualToFeatureValue:`),
  `MLDictionaryFeatureProvider` (`initWithDictionary:error:`,
  `objectForKeyedSubscript:`/`featureValueForName:`, `featureNames`),
  `MLArrayBatchProvider` (`initWithFeatureProviderArray:`, `count`,
  `featuresAtIndex:`), `MLModelConfiguration` (`computeUnits`),
  `MLFeatureDescription`, `MLModelDescription`, and **`MLModel`**: loaded from
  a JSON-ish model description (`{"type":"linear","bias":0.5,"output":"score",
  "weights":{"x":2.0,"y":-1.0}}` or `{"type":"constant","value":42,…}`),
  parsed with plain C helpers (no Foundation JSON dependency);
  `predictionFromFeatures:error:` sums `bias + Σ weight*input` (missing
  features count as 0) and returns a provider with the named output feature,
  `predictionFromFeatures:completionHandler:` calls the block,
  `predictionsFromBatch:error:` maps the batch, `loadContentsOfURL:…` and
  `modelWithContentsOfURL:…` return nil + NSError for unreadable/invalid files.
  Note: the `MLFeatureProvider` protocol only declares
  `featureValueForName:`/`featureNames` (no `features` property), so the probe
  uses `[out featureValueForName:@"score"]`.
- `swift/Vision/VisionImpl.m` (new; linked with `VisionShim.o VisionStubs.o`
  into `libVision.dylib`): `VNRequest` (completionHandler, results, revision,
  cancel), `VNImageBasedRequest`, `VNDetectedObjectObservation`,
  `VNRecognizeTextRequest` (recognitionLanguages, recognitionLevel,
  usesLanguageCorrection, customWords, minimumTextHeight,
  `supportedRecognitionLanguagesForTextRecognitionLevel:…`),
  `VNObservation`/`VNRectangleObservation` (confidence, boundingBox, corners),
  `VNRecognizedText` (string, confidence, boundingBoxForRange:) and
  `VNRecognizedTextObservation` (`topCandidates:`), and
  `VNImageRequestHandler` (`initWithCGImage:`/`CVPixelBuffer:`/`CIImage:`/
  `URL:`/`Data:` + orientation variants; `performRequests:error:` resets each
  request's `results` and invokes its completion handler).  There is no OCR
  engine on the host, so `VNRecognizeTextRequest` completes with an empty
  result set (no text detected) — the object/request/handler semantics are
  real.
- Probe (`tests/modern/ml/probe.m`): `fv=int=42 double=2.5 string=hi
  types=1,2,3 undef=0`, `fvundef=1 type=3`, `model=loaded=1 err=1 desc=1`,
  `pred=value=2.5 type=2` (0.5 + 2*3 - 4), `pred2=value=10.5` (missing y=0),
  `async=2.5`, `batch=count=2 v=2.5,10.5`, `fail=model=1 err=1`,
  `vnreq=level=0 corr=1 langs=1 rev=2`, `vn=ok=1 completed=1 results=0`,
  `vnobs=candidates=0`.
  - **Vision face/barcode objects (done)**: `VNDetectFaceRectanglesRequest`
    (revision 3, `results`), `VNDetectBarcodesRequest` (`supportedSymbologies`
    — 18 standard symbology names, `symbologies`/`setSymbologies:`,
    `coalesceCompositeSymbologies`, `results`), `VNFaceObservation`
    (`faceObservationWithRequestRevision:boundingBox:roll:yaw:pitch:`,
    `roll`/`yaw`/`pitch`/`landmarks`/`faceCaptureQuality`) and
    `VNBarcodeObservation` (`symbology`, `payloadStringValue`,
    `payloadData`, `barcodeDescriptor`).  Both requests complete with empty
    results on `performRequests:` (no detector on the host).  Probe adds
    `face_req=rev=3 res=0 done=1 ok=1`, `barcode_req=res=0 done=1 supported=18
    set=1`, `face_obs=roll=0.1 yaw=-0.2 pitch=0.05 lm=1`,
    `barcode_obs=payload=1 desc=1 data=1`.
- **Vision deeper requests (done, P3.6 slice)**: `VisionImpl.m` adds
  `VNGenerateImageFeaturePrintRequest` + `VNFeaturePrintObservation`
  (32-d feature vector from the input CGImage pixels: mean/std RGB, 8-bin
  luminance histogram, 4×4 grid luminance means, aspect; `computeDistance:to…`
  = squared L2), `VNClassifyImageRequest` + `VNClassificationObservation`
  (identifier/confidence from colour/luminance scores), `VNDetectRectanglesRequest`
  (bright-region bounding box → `VNRectangleObservation`), `VNDetectHorizonRequest`
  + `VNHorizonObservation` (angle/transform from vertical-gradient slope),
  `VNGenerateAttentionBasedSaliencyImageRequest` /
  `VNGenerateObjectnessBasedSaliencyImageRequest` + `VNPixelBufferObservation` /
  `VNSaliencyImageObservation`; `VNImageRequestHandler` now keeps an RGBA copy
  of the CGImage and dispatches `performRequests:` per request class.  Probe:
  `vision2=ok=1 fp=32 type=1 dist=1,0.0 cls=4,dark rect=1 hor=1 sal=1`.
- **CGPath.applyWithBlock + ImageIO source properties/thumbnails (done, P2.1
  slice)**: `CGPath.applyWithBlock(_:)` (Swift) now walks the path's elements
  instead of `fatalError`; `swift/ImageIO/ImageIOC.c` adds
  `CGImageSourceCopyPropertiesAtIndex` (PixelWidth/PixelHeight from PNG IHDR /
  GIF / BMP / JPEG SOF / WebP VP8X) and `CGImageSourceCreateThumbnailAtIndex`
  (decode + nearest-neighbour scale to `kCGImageSourceThumbnailMaxPixelSize`,
  preserving aspect).  The ImageIO key constants
  (`kCGImagePropertyPixelWidth/Height`, `kCGImageSourceThumbnailMaxPixelSize`,
  …) are exported as `const CFStringRef` variables pointing at
  `__CFConstantString` records; `corefoundation`'s `cstr_key` now recognises
  that layout so `CFDictionaryGetValue(dict, CFSTR("PixelWidth"))` works.
  Probe (`tests/modern/imaging/imageio.c`): `props=w=4 h=2`, `thumb=1 1x1`
  (4×2 PNG scaled to maxPixelSize 1).
- **NSBitmapImageRep TIFF/JPEG completeness (done, P2.1 slice)**:
  `swift/AppKit/AppKitP18.swift` adds a real TIFF writer (`tiffRepresentation`:
  little-endian `II`, uncompressed baseline RGB/RGBA strip, tags 256/257/258
  (BitsPerSample out-of-line)/259/262/273/277/278/279/284) and TIFF reader
  (`NSBitmapImageRep(data:)` detects `II*`/`MM*` and decodes uncompressed
  8-bit gray/RGB/RGBA strips); `representation(using:)` now routes FileType
  0 (TIFF) → `tiffRepresentation`, 3 (JPEG) → ImageIO's
  `dw_jpeg_encode_rgba` via `_dlopen("libImageIO.dylib")` + `_dlsym`, others
  → PNG.  Probe (`tests/modern/imaging/probe.swift`):
  `rep=tiff=true magic=1 rt=1 2x2 g=255 png=true jpeg=1 rgb=true`.
- **ImageIO destination completeness (done, P2.1 slice)**: `ImageIOC.c` adds
  `CGImageDestinationSetProperties` (stores
  `kCGImageDestinationLossyCompressionQuality` → JPEG/WebP/HEIC quality),
  `CGImageDestinationAddImageFromSource` (decode source image at index →
  `CGImageDestinationAddImage`, applying props) and
  `CGImageDestinationCopyImageSource` (copy + finalize; forward-declare
  `CGImageDestinationFinalize` before it).  `CGImageDestinationAddImage` now
  reads the quality from `props` (CFNumber double type 13) for JPEG (1..100),
  WebP and HEIC.  Probe: `dest=lo=N hi=N copy=1` (quality 0.2 JPEG smaller
  than default 0.9 JPEG; CopyImageSource returns 1).
- **Vision more request types (done, P3.6 slice)**: `VisionImpl.m` adds
  `VNDetectFaceLandmarksRequest` (+ `VNFaceLandmarks`/`VNFaceLandmarks2D`/
  `VNFaceLandmarkRegion`/`VNFaceLandmarkRegion2D`; 5 normalized landmark points
  from the detected box), `VNDetectContoursRequest` (`VNContoursObservation`/
  `VNContour`, contourCount=1 for a bright region), `VNDetectTextRectanglesRequest`
  (`VNTextObservation` + `characterBoxes`), `VNDetectHumanRectanglesRequest`
  (`VNHumanObservation`), `VNRecognizeAnimalsRequest`
  (`VNRecognizedObjectObservation` + `labels`, `supportedIdentifiersAndReturnError:`
  → Dog/Cat), `VNDetectFaceCaptureQualityRequest`.  Probe:
  `vision3=ok=1 contours=1 texts=1 humans=1 animals=1 lm=1 pts=5 labels=1`.
- **CoreText line/frame API + CGPath shape initializers (done, P2.1 slice)**:
  `CoreText.swift` implements `CTLineCreateTruncatedLine` (end/middle/start,
  re-measuring the candidate text with `CTLineCreateWithString` until it fits,
  optional token line), `CTLineCreateJustifiedLine` (spreads the width delta
  over the run's glyph advances), `CTLineGetStringRange`,
  `CTLineGetOffsetForStringIndex`, `CTLineGetPenOffsetForFlush`,
  `CTLineGetTrailingWhitespaceWidth`, `CTLineGetBoundsWithOptions`,
  `CTLineGetImageBounds`, `CTFrameGetPath`, `CTFrameGetStringRange`,
  `CTFrameGetVisibleStringRange`, `CTFramesetterCreateWithTypesetter`,
  `CTFramesetterGetTypesetter`, `CTGetCoreTextVersion` (the matching fatalError
  stubs in `CoreTextSurfaceP31.swift` / `CoreTextGlobalsP32.swift` are
  removed).  `CGPath` gains real `init(rect:transform:)`,
  `init(ellipseIn:transform:)` (4 cubic Béziers, k=0.5522847498) and
  `init(roundedRect:cornerWidth:cornerHeight:transform:)` (replacing the
  `fatalError` stubs in `CoreGraphicsInitsP34.swift`).  Probe
  (`tests/modern/coretext/probe.swift`): `lineinfo=range=0,11 off6=true
  pen=108`, `trunc=w=93 end=Hell… mid=H...d`, `justify=w=400 bounds=true`,
  `frameinfo=path=200x300 len=44 lines=5 typesetter=true ver=true`.
- **CoreText CTRun/CTTypesetter/caret surface + NSImage TIFF (done, P2.1
  slice)**: `CoreText.swift` implements `CTRunGetGlyphCount/Glyphs/Positions/
  Advances/StringIndices/StringRange/Attributes/Status/TextMatrix/
  TypographicBounds`, `CTRunDraw`, `CTLineGetStringIndexForPosition`,
  `CTLineEnumerateCaretOffsets`, `CTTypesetterSuggestLineBreak(WithOffset)` /
  `SuggestClusterBreak(WithOffset)`, `CTTypesetterCreateLine(WithOffset)`,
  `CTFrameGetFrameAttributes` (nil), and the `CT*GetTypeID` constants;
  `CTRunGet*Ptr` return NULL because the run stores Swift arrays (range-copy
  variants are the supported API).  `AppKitSurfaceP28.swift` implements
  `NSImage.tiffRepresentation` (wraps `cgImage.pixels` in an
  `NSBitmapImageRep` and encodes TIFF).  Probes: `typesetter=n=5 glyphs=5
  w=82`, `run=count=5 g0=true pos=true adv=true tw=82 asc=29 range=5`,
  `caret=idx=true count=6`, `typeids=true`; imaging `nsimg=tiff=true rt=1
  4x4`.
- **CTParagraphStyle specifiers (done, P2.1 slice)**: `CTParagraphStyleCreate`
  now decodes the real CoreText specifier raw values (0 alignment, 1
  firstLineHeadIndent, 2 headIndent, 3 tailIndent, 5 defaultTabInterval,
  6 lineBreakMode, 7 lineHeightMultiple, 8 maximumLineHeight,
  9 minimumLineHeight, 10 lineSpacing, 11 paragraphSpacing,
  12 paragraphSpacingBefore, 13 baseWritingDirection) instead of the old
  off-by-one mapping; `CTParagraphStyle` gains `paragraphSpacingBefore`,
  `lineHeightMultiple`, `defaultTabInterval`, `baseWritingDirection` and
  `copyStyle()`; `CTParagraphStyleCreateCopy` is implemented (stub removed).
  Probe (`tests/modern/coretext`): `para=align=2 indent=12 break=4 mult=1.5
  min=20 max=40 psp=6 psb=3 copy=true`.
- **NSImage completeness (done, P2.1 slice)**: `lockFocus`/`unlockFocus` render
  into a fresh `CGContext` exposed through `NSGraphicsContext.current()` and
  turn the raster buffer into `cgImage` on unlock; `representations`,
  `addRepresentation(s):`, `removeRepresentation:`, `bestRepresentation(for:…)`,
  `isTemplate`, `setName(_:)`, `recache`, `init(cgImage:size:)`,
  `init?(contentsOf: URL)`, `init?(data:)` (via `NSBitmapImageRep(data:)` →
  `CGImage`), `drawRepresentation(_:in:)`, `cgImage(forProposedRect:…)`.
  **Gotcha**: adding stored properties to `NSImage` breaks prebuilt clients
  (`tests/ui/p9.swift.macho` segfaulted) → state lives in file-level side
  tables (`_dwNSImageReps/_dwNSImageTemplate/_dwNSImageFocus/_dwNSImageNames`);
  `AppKitSurfaceP32.swift` also had a duplicate `cgImage(forProposedRect:…)`
  fatalError stub that must be removed.  Probe (`tests/modern/imaging`):
  `nsimg2=focus=true 8x6 px=192 data=true reps=1 best=true template=true
  name=dwtest set=true`.
- **PDFKit PDFDocument/PDFPage (done, P2.1 slice)**: new `swift/PDFKit/PDFKitImpl.m`
  (linked with `PDFKitShim.o` + `PDFKitStubs.o` into `libPDFKit.dylib`)
  implements real `PDFDocument` (`initWithURL:` / `initWithData:` via
  `CGPDFDocumentCreateWithURL`, `pageCount`, `pageAtIndex:`,
  `indexForPage:`, `documentRef`, `majorVersion`/`minorVersion`,
  `isEncrypted`/`isLocked`/`unlockWithPassword:`, `dataRepresentation`,
  `writeToURL:`/`writeToFile:`) and `PDFPage` (`pageRef`, `document`,
  `boundsForBox:` → `CGPDFPageGetBoxRect`, `rotation`,
  `drawWithBox:toContext:` → `CGContextDrawPDFPage`,
  `thumbnailOfSize:forBox:` → raster CGContext + `_dwCGImageCreateRGBA` →
  `NSImage`), plus minimal `PDFSelection`/`PDFOutline`.  CoreGraphics gains a
  raster-context C ABI: `CGContextCreateWithBitmap`, `CGContextGetRasterData`,
  `CGContextReleaseRaster`.  Probe (`tests/modern/pdf/pdfkitprobe.m`):
  `pdfkit=doc=1 pages=1 ver=1.4 enc=0`, `pdfkit=page=1 box=100x80 rot=0
  ref=1`, `pdfkit=draw=255,0,0`, `pdfkit=thumb=1 size=8x8` →
  `MODERN_PDFKIT_PASS`.
- **PDF page rendering (done, P2.1 slice)**: `_pdfParse` now extracts each
  page's `/Contents` stream lines into `pageContents`; `CGContextDrawPDFPage`
  replays them into a `CGContext` via `_pdfReplay` (token-by-token operand
  stack: `rg`/`RG`/`w`/`re`/`m`/`l`/`f`/`f*`/`S`), and `CGPDFPageGetDocument`
  / `CGPDFPageGetDictionary` are exported.  **Gotcha**: `Double(String)`
  returns nil in this runtime → the PDF operand parser is hand-written
  (`_pdfParseNum`), otherwise `10 10 30 20 re f` is skipped and nothing is
  drawn.  New gate `tests/modern/pdf/drawprobe.swift` (run by run.sh):
  `ctx=true`, `pages=1`, `red=255,0,0 outside=0,0,0 stroke=0,0,255 ops=5`,
  `DRAW_PROBE_DONE` → `MODERN_PDF_DRAW_PASS`.
- **PDF reader info (done, P2.1 slice)**: `CoreGraphicsPDF.swift` parses the
  `%PDF-M.m` header version, `/Encrypt` (encrypted flag) and per-page
  `/Rotate`; exports `CGPDFDocumentGetVersion`, `CGPDFDocumentIsEncrypted`,
  `CGPDFDocumentIsUnlocked`, `CGPDFPageGetRotationAngle`.  Probe
  (`tests/modern/pdf/probe.c`): `info=ver=1.4 enc=0 unlocked=1 rot=0`.
- **CoreML MLMultiArray + vector-output models (done, P3.6 slice)**:
  `CoreMLImpl.m` adds `MLMultiArray` (side table shape/dataType/count/
  `dataPointer`/`objectAtIndexedSubscript:`/`setObject:atIndexedSubscript:`/
  `initWithShape:dataType:error:`); `MLFeatureValue.featureValueWithMultiArray:`
  keeps the array and `multiArrayValue` returns it.  New model type
  `{"type":"vector","inputs":["x","y"],"weights":[[..],[..]],"bias":[..],"output":"vec"}`
  runs a single linear layer (bias + W·x) and returns an `MLMultiArray`
  output (modelDescription output type `MLFeatureTypeMultiArray`).  Probe:
  `multiarray=count=3 shape=1 v0=0.0 v1=7.5 vec=1 n=2 out=8.5,2.5`
  (2·1+3·2+0.5=8.5, 2·3+3·(-1)-0.5=2.5).
- **CoreML multi-layer / classifier models (done, P3.6 slice)**: the JSON
  model format now also accepts
  `{"type":"mlp","inputs":["x","y"],"layers":[{"weights":[[..],[..]],"bias":[..],"activation":"relu"},…],"output":"score"}`
  and `{"type":"classifier","inputs":[…],"classes":["cat","dog"],"layers":[…]}`
  (`CoreMLImpl.m`: `MLSpec.layers[4]` / `in_names` / `classes`, `ml_forward`
  with relu/sigmoid/tanh activations, `inputs`/`classes` string-array parsing,
  `MLModelDescription` filled with input/output `MLFeatureDescription`s,
  `predictedFeatureName`/`predictedProbabilitiesName` for classifiers,
  `MLFeatureValue.featureValueWithDictionary:` + `dictionaryValue`).
  `predictionFromFeatures:` returns `classLabel` (string) + `classProbability`
  (dictionary of per-class scores) for classifiers, or the scalar output for
  MLPs.  Probe: `mlp=loaded=1 err=1 score=11.00 descIn=2 descOut=1` (relu(2+3,
  2-3)=5,-1 → 2*5 + 3*0 + 1 = 11), `classifier=loaded=1 label=dog probCount=2
  predName=classLabel` (x=0.2, y=0.9 → dog).
- **CoreImage pixel pipeline (done, P3.6 slice)**: new gate
  `tests/modern/coreimage/run.sh` → `MODERN_COREIMAGE_PASS` (run_all 110):
  `swift/CoreImage/CoreImageImpl.m` (new; linked with `CoreImageShim.o
  CoreImageStubs.o` into `libCoreImage.dylib`) implements `CIImage` (RGBA8
  buffer + extent; `imageWithCGImage:` reads the CGImage pixels through
  `_dwCGImageCopyPixels`, `imageWithColor:`, `emptyImage`,
  `imageByCroppingToRect:`, `imageByApplyingTransform:`,
  `imageByCompositingOverImage:`, `imageByApplyingFilter:`),
  `CIVector`/`CIColor`, `CIFilter` (`filterWithName:` for `CIColorMatrix`,
  `CIColorControls`, `CIGaussianBlur`, `CISourceOverCompositing`,
  `CISourceInCompositing`, `CISourceAtopCompositing`, `CIPhotoEffectMono/Noir`;
  unknown names → nil; `setValue:forKey:`/`outputImage`) and `CIContext`
  (`createCGImage:fromRect:` → CGImage via `_dwCGImageCreateRGBA`).
  `swift/CoreGraphics/CoreGraphicsABIP40.swift` adds the two `@_cdecl`
  helpers (`_dwCGImageCopyPixels` with int32 out params — Swift `Int*` is 8
  bytes on x86_64 and mismatches C `int*`; `_dwCGImageCreateRGBA`).
  Probe: `image=extent=4x2`, `matrix=red=128,0,0,255 blue=0,0,255,255`,
  `controls=gray=1 red=76 blue=29`, `bright=blue=128,128,255`,
  `blur=edge=red179 blue179`, `crop=size=2x2 red=255`,
  `transform=size=8x4`, `composite=red=127,64,0,255`, `unknown=nil`.
- **CGContext drawing-state extras (done, P2.1 slice)**: `CoreGraphicsExtraP33.swift`
  extensions add `drawShading(_:)` (linear/radial `CGShading` → recorded
  linearGradient/radialGradient), `setFont(_:)` (records the CGFont
  PostScript name), `setFontSize(_:)`, `showGlyphs(_:at:)` (records positions
  + glyph ids), `strokeLineSegments(between:)` (one move/line/stroke per
  pair), `currentPointOfPath` (reverse scan of the recorded ops for the last
  moveTo/addLineTo), `endPDFPage`, `setFlatness`, `setRenderingIntent`,
  `setShouldSmoothFonts`, `setShouldSubpixelPositionFonts`,
  `setShouldSubpixelQuantizeFonts`, `setTextDrawingMode`, `setFillPattern`,
  `setStrokePattern`; `_dwAppendOp` appends a `CGContextOp` from an extension
  (still no new class-body methods).  Probe:
  `cgextra2=shading=true font=true glyphs=true segs=2 cp=7,8`.
- **CTFontDescriptor creation + CTFontCollection + paragraph specifier
  (done, P2.1 slice)**: `CoreText.swift` implements
  `CTFontDescriptorCreateWithAttributes` (reads `NSFontNameAttribute`/
  `NSFontFamilyAttribute`/`NSFontSizeAttribute` from the attributes dict),
  `CTFontDescriptorCreateCopyWithAttributes`, `…CopyWithFamily`,
  `…CopyWithFeature`/`…CopyWithSymbolicTraits`/`…CopyWithVariation`,
  `…CreateMatchingFontDescriptor(s)`, `CTFontDescriptorCopyLocalizedAttribute`;
  `CTFontCollection` — `CreateFromAvailableFonts` (3 DejaVu descriptors),
  `CreateWithFontDescriptors`, `CreateCopyWithFontDescriptors`,
  `CopyQueryDescriptors`, `CopyExclusionDescriptors` (nil),
  `CreateMatchingFontDescriptors`, `…ForFamily`,
  `…WithOptions`/`…SortedWithCallback`, `CopyFontAttribute(s)`,
  `CreateMutableCopy`/`SetQueryDescriptors`/`SetExclusionDescriptors`,
  `CTFontCollectionGetTypeID`; and `CTParagraphStyleGetValueForSpecifier`
  (raw-value specifier switch, writes CGFloat or Int32 depending on buffer
  size).  **Gotcha**: a `CFArray` bridged with `as? [Any]` came back empty —
  iterate via `(arr as NSArray).count` / `objectAt(i)`.  Probe:
  `fontdesc=name=DejaVuSans-Bold size=20 copy=DejaVuSansMono
  family=DejaVuSans`, `fontcoll=avail=3 fam=1 query=2 spec=true spec2=true`.
- **ImageIO source surface (done, P2.1 slice)**: `ImageIOC.c` adds
  `CGImageSourceCopyTypeIdentifiers` (7 types: png/jpeg/gif/bmp/ico/webp/heic),
  `CGImageSourceCreateIncremental` + `CGImageSourceUpdateData` (copies CFData
  bytes into the source), `CGImageSourceGetPrimaryImageIndex`,
  `CGImageSourceRemoveCacheAtIndex`, `CGImageSourceSetAllowableTypes`,
  `CGImageSourceCopyAuxiliaryDataInfoAtIndex` (nil).
  `CGImageSourceCopyPropertiesAtIndex` now also returns `FileSize`
  (source byte count), `Orientation` (1) and a format dictionary (`PNG` with
  Depth/HasAlpha/Interlaced from IHDR, `GIF` Depth from the packed field,
  `JFIF` Depth/JFIFUnit/JFIFXDensity for JPEG).  Probe:
  `props2=fs=1 orient=1 pngdepth=8 alpha=1 types=7 inc=4x2`.
- **CGContext extension surface (done, P2.1 slice)**: `CoreGraphicsExtraP33.swift`
  implementations replace the fatalError stubs: `addCurve(to:control1:control2:)`
  (alias of `addCurve(to:controlPoint1:controlPoint2:)`),
  `setFillColor(cyan:magenta:yellow:black:alpha:)` / `setStrokeColor(cyan:…)`
  (CMYK→RGB), `stroke(_:width:)`, `drawPath(using:)` (rawValue 0..4 →
  fill/EOFill/stroke/fillStroke/EOFillStroke), `fillPath(using:)` /
  `clip(using:)` (even-odd → `setFillRule` op), `setShadow(offset:blur:)`,
  `beginTransparencyLayer(in:auxiliaryInfo:)`, `draw(_:in:by:options:)`.
  **Gotcha**: the even-odd helper must live in an *extension* — adding a
  method to the `CGContext` class body changes its Swift vtable and makes
  prebuilt binaries (e.g. `tests/ui/app.swift.macho`) call the wrong method
  (`translateBy` invoked `setFillRule`); the extension appends
  `CGContextOp(name: "setFillRule", args: [1], label: "")` directly to
  `ops`.  After rebuilding CoreGraphics, re-sync CoreGraphics/CoreText/
  AppKit/QuartzCore/SwiftUI dylibs into `tests/{swiftlibs,foundation,
  ui/libs,tier2,text/libs,metal/libs}` and rebuild `tests/modern/imaging/
  probe.macho`.  Probe (`tests/modern/imaging`): `cgextra=curve=true cmyk=true
  fill=2 stroke=true shadow=true rule=true`.
- **WebKit CSS box engine (done, P3.6 slice, P3.6-2)**: new\\n  `swift/WebKit/WebKitCSSP40.c` (`dw_css40_render`, called from\\n  `dw_render_html_boxes` in `WebKitImpl.m`) replaces the flat div-bar renderer\\n  used by `-[WKWebView takeSnapshotWithConfiguration:]` with a real CSS box\\n  layout: HTML → DOM tree parse (tags, nesting, `style`/`bgcolor` attrs,\\n  entities, `<style>`/`<script>` skipped); two-pass layout (measure with\\n  `px == NULL`, then paint) so backgrounds/borders paint under children;\\n  **block flow** with `margin`/`padding` shorthand (1–4 values) + longhands,\\n  `border: Npx solid #rrggbb` (painted as a frame), `width`/`height` px or `%`,\\n  `background-color`/`bgcolor` attrs, inherited `color`, `display:none`\\n  subtrees skipped; **nested boxes** laid out inside the parent content box;\\n  **`display:flex` row** (children side by side using their declared widths,\\n  container height = max child height unless explicit, `flex-direction:column`\\n  falls back to block flow); **inline elements** `span/a/b/i/strong/em/code/\\n  small/mark/u/s/br` with own color/background, flowing left-to-right and\\n  wrapping to the next line (line height 14, advance 6px/ASCII char, 3px/space,\\n  8px/UTF-8 lead byte); legacy semantics preserved so old goldens hold\\n  (a box with only a background uses it as the text-bar colour; inline text\\n  bars use the inline background colour).  Existing `csslayout=red=255,0,0\\n  green=0,255,0 white=255,255,255` still passes; new probe\\n  (`tests/modern/webkit/css2.m`): `box=border=0,0,255 outside=255,255,255\\n  pad=255,0,0 nested=0,255,0 at=(160,120)`, `box2=border=1 pad=1 nested=1\\n  outside=1`, `flex=red=1 green=1 white=1`, `inline=red=1 green=1 text=1\\n  blue=1 wrap=1 none=1` → `MODERN_WEBKIT_CSS2_PASS`.  The WebKit dylib is\\n  rebuilt with the same `build_tier2.sh` flags (`clang -O1 -fobjc-arc` for\\n  .m/.c, duktape for `duktape.c`, `ld64.lld` install name WebKit).\\n- **XPC over a real Unix socket (done, P3.1 slice, P3.1-1)**:\n  `crates/libsystem/src/libc_extra.rs` adds a framed cross-process transport\n  (`dw_xpc_listen`, `dw_xpc_accept`, `dw_xpc_send`, `dw_xpc_recv`,\n  `dw_xpc_send_fd`, `dw_xpc_call`, `dw_xpc_close`; registered in the libsystem\n  symbol table).  Socket path = `$DW_XPC_DIR` → `$TMPDIR` → `/tmp` +\n  `/dw-xpc-<sanitized name>.sock`; frames are `u32 LE length + payload`;\n  stale sockets are unlinked through `host().file_unlink` (keeps\n  `host_gate` std_fs at 33).  Probe (`tests/modern/xpc`): `sock_server.c`\n  listens/accepts/recvs and echoes `pong:<msg>`; `sock_client.c` calls via\n  `dw_xpc_call`; run.sh starts the server in the background, waits for the\n  socket file, runs the client and prints both logs → `client=call=14\n  reply=pong:hello-xpc`, `SOCK_CLIENT_DONE`, `server=listen=1`,\n  `server=accept=1`, `server=recv=9 msg=hello-xpc`, `server=sent=14` →\n  `MODERN_XPCSOCK_PASS`.  **Known limitation**: wiring the socket transport into\n  `NSXPCConnection`/`NSXPCListener` (a `pthread_create` accept thread inside\n  `FoundationXPC.swift`) corrupts the module's ObjC→Swift bridge on this\n  runtime (ObjC `-[NSFileManager createDirectoryAtPath:...]` starts returning 0\n  → `modern/sys` fails), so the Swift wiring was reverted; `dw_xpc_*` is\n  callable from C/ObjC clients directly and the in-process NSXPC model is\n  unchanged.\n- **SMAppService (done, P3.5 slice, P3.5-1)**: new `swift/ServiceManagement/ServiceManagement.swift`\n  (module `ServiceManagement`, built by `$HOME/work/build_servicemgmt.sh`, install\n  name `/System/Library/Frameworks/ServiceManagement.framework/Versions/A/ServiceManagement`,\n  mapped by `crates/dyld` `framework_alias` to `libServiceManagement.dylib`):\n  `SMAppService` (`mainApp`, `agent(plistName:)`, `daemon(plistName:)`,\n  `loginItem(identifier:)`, `status` = 0 notRegistered / 1 enabled /\n  2 requiresApproval / 3 notFound, `registerAndReturnError:`,\n  `unregisterAndReturnError:` (fails with code 1 when not registered),\n  `unregister(completionHandler:)`, `statusForLegacyPlist(at:)` → enabled\n  when the file exists else notFound, `openSystemSettingsLoginItems`).\n  Status is persisted per service under `$HOME/Library/Application\n  Support/darwulator-servicemanagement/<kind>-<id>.status` (`DW_SM_DIR`\n  override), so register/unregister round-trips across processes.\n  `tests/modern/build_swift.sh` now passes `-I swift/CryptoKit\n  -I swift/ServiceManagement` and `-lCryptoKit -lServiceManagement`.\n  Probe (`tests/modern/sys/sm.swift`): `sm=initial=main:0 agent:0 daemon:0\n  login:0`, `sm=register=true err=true status=1`, `sm=again=true status=1`,\n  `sm=unregister=true status=0`, `sm=unregMissing=false errCode=1 status=0`,\n  `sm=login=true status=1`, `sm=loginUnreg=true status=0`,\n  `sm=callback=true status=0`, `sm=daemon=true status=1`, `sm=legacy=3` →\n  `MODERN_SM_PASS`.  **Gotcha**: `String.trimmingCharacters(in:\n  .whitespacesAndNewlines)` hits a `fatalError` stub in this Foundation\n  (CharacterSet.whitespacesAndNewlines) — filter whitespace manually.\n- **NSFileCoordinator / NSFilePresenter / NSFileAccessIntent (done, P3.4 slice, P3.4-1)**:\n  new `swift/Foundation/FoundationFileCoord.swift` (added to\n  `swift/Foundation/build.sh`) implements the previously `fatalError`\n  coordinator surface: `addFilePresenter`/`removeFilePresenter`/\n  `filePresenters`, `coordinate(readingItemAt:options:error:byAccessor:)`,\n  `coordinate(writingItemAt:…)`, the two-item reading+writing and\n  writing+writing variants, `coordinate(with:queue:byAccessor:)` (runs the\n  batch accessor immediately and reports errors),\n  `prepare(forReadingItemsAt:…writingItemsAt:…byAccessor:)`,\n  `item(at:didMoveTo:)` / `item(at:willMoveTo:)`,\n  `item(at:didChangeUbiquityAttributes:)`, `purposeIdentifier`,\n  `NSFileAccessIntent.readingIntent/writingIntent/url`, and the\n  `ReadingOptions`/`WritingOptions` bits (`forUploading`, `forReplacing`=16, …).\n  Semantics: a presenter registry filtered by URL/prefix; a per-URL busy set\n  so a re-entrant coordinator for the same URL fails with NSError 2572\n  (`NSCocoaErrorDomain`, "file busy") instead of deadlocking; presenters get\n  `relinquishPresentedItem(toReader:)/(toWriter:)` and\n  `presentedItemDidMove(to:)`; directory presenters match nested URLs.  Probe\n  (`tests/modern/fs/coord.swift`): `coord=registered=true same=true n=1`,\n  `coord=read=… err=true relinqRead=1`, `coord=write=… relinqWrite=1`,\n  `coord=busy=2572 innerRan=false outerErr=true`, `coord=free=true`,\n  `coord=move=moved=1 path=/tmp/dw-coord/new.txt`,\n  `coord=dir=ran=true relinq=1`,\n  `coord=intents=… batch=true n=2`, `coord=opts=1,16`, `coord=removed=true`\n  → `MODERN_FILECOORD_PASS`.  **Gotcha**: on this runtime a cross-module Swift\n  protocol existential (`NSFilePresenter` implemented in the probe, called from\n  Foundation) dispatches to the protocol's default implementation rather than\n  the concrete presenter — so presenters register C hook functions via\n  `dw_coord_set_hooks` (`_dwCoordSetHooks`) for reader/writer/moved/changed;\n  the coordinator tries the hook first, then an `@objc` selector, then the\n  Swift witness.\n- **CryptoKit shim + Keychain persistence (done, P3.3 slice, P3.3-1)**:\n  new `swift/CryptoKit/CryptoKit.swift` (module `CryptoKit`, built by\n  `$HOME/work/build_cryptokit.sh`, install name\n  `/System/Library/Frameworks/CryptoKit.framework/Versions/A/CryptoKit`,\n  mapped in `crates/dyld` `framework_alias` to `libCryptoKit.dylib`):\n  `SHA256`/`SHA512`/`SHA384`, `Insecure.MD5`/`SHA1` (`Digest` protocol +\n  `HashFunction`), `HMAC<H>` (`HashedAuthenticationCode`, `authenticationCode`,\n  `isValidAuthenticationCode`), `SymmetricKey`/`SymmetricKeySize`,\n  `AES.GCM` (`Nonce`, `SealedBox` with `combined`, `seal`/`open` with optional\n  AAD, `authenticationFailure` on tamper), `P256.Signing.PrivateKey`/`PublicKey`\n  /`ECDSASignature` (`rawRepresentation`, `derRepresentation`, `x963`,\n  `pemRepresentation`, `derRepresentation`, `signature(for:)`,\n  `isValidSignature`), `CryptoKitError`, plus `P384`/`P521`/`Curve25519`\n  placeholder namespaces.  All primitives go through the host OpenSSL\n  `libcrypto.so.3` (dlopen): `SHA256/512/384`, `MD5`, `SHA1`, `HMAC(EVP_MD*)`,\n  `EVP_aes_256_gcm`/`EVP_aes_128_gcm` (EVP_CTRL_GCM_SET_IVLEN/SET_TAG/GET_TAG),\n  `EC_KEY_new_by_curve_name(415)`+`EC_KEY_generate_key`, `EC_POINT_point2oct`,\n  `EVP_DigestSign/Verify` with SHA-256, `i2d_PrivateKey`/`d2i_AutoPrivateKey`,\n  `PEM_write_bio_PrivateKey`/`PEM_read_bio_PrivateKey`/`d2i_PKCS8PrivateKey_bio`.\n  **Gotchas**: Foundation's `Data` does not conform to `DataProtocol`/\n  `ContiguousBytes` here, so the CryptoKit generics use `Sequence where\n  Element == UInt8`; `HMAC()`'s first arg is `const EVP_MD*` (pass\n  `EVP_sha256()`), not a name string; `d2i_PrivateKey(0, …)` cannot infer the\n  type → use `d2i_AutoPrivateKey`; `EC_KEY_get0_private_key` needs\n  `UnsafeMutableRawPointer(mutating:)` from the `EVP_PKEY_get1_EC_KEY`\n  result.  Probe (`tests/modern/crypto/cryptokit.swift`):\n  `ck=hash=ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad\n  sha512=ddaf35a193617aba md5=900150983cd24fb0d6963f7d28e17f72`,\n  `ck=hmac=db68b47b63c2397eac785025b1c9c2103ae06c28998234a783b3eb6453d1ad70\n  valid=true`, `ck=aes=ct=14 tag=16 open=secret message tamper=true`,\n  `ck=p256=raw=32 pub=65 sig=64 ok=true bad=false pem=true der=true`.\n- **Keychain persistence to the user directory (done, P3.3 slice)**:\n  `swift/Security/Security.swift` `storePath()` now uses `DW_KEYCHAIN_PATH`\n  when set, else `$HOME/Library/Application Support/darwulator-keychain`\n  (mkdir via `dw_fs_mkdir`), so the store survives across processes and\n  runs; the local `CFArrayCreateMutable`/`CFArrayAppendValue` stubs are\n  replaced by the real CoreFoundation symbols (match-all queries return a\n  real CFArray of CFData).  Probe (`tests/modern/crypto/keychain2.c`):\n  process 1 `kc2=add=0`, `kc2=all=0 count=1 secret=persisted`; process 2\n  `--read` → `kc2read=0 secret=persisted` → `MODERN_KEYCHAIN_PASS`.\n- **Swift Concurrency depth (done, P3.2 slice, P3.2-1)**:\n  `crates/libsystem/src/concurrency_shims.rs` `_dispatch_after_f` now masks\n  the top bit of `when` (`when & 0x7FFF_FFFF_FFFF_FFFF`).  libswift_Concurrency's\n  `_swift_dispatchEnqueueWithDeadline` passes a `dispatch_time_t` with the\n  0x8000_0000_0000_0000 flag OR-ed onto an absolute monotonic nanosecond\n  deadline (observed `0x802eb599a2b78bae`); the old code subtracted\n  `dw_mono_ns()` from the flagged value, producing a ~2^63 ns delay so the\n  timer never fired and **`Task.sleep(nanoseconds:)` hung forever** (this\n  also made every `try await Task.sleep` in task groups / cancellation loops\n  stall).  With the mask, `Task.sleep` resumes promptly.  New probe\n  (`tests/modern/async`):\n  `concurrency=group=20 cancelAll=4 asynclet=7 actor=5 main=main\n  stream=0,1,2 local=local/local cont=42 yield=3 throwgroup=6 sleep=1\n  spins<400=true` — withTaskGroup sum, `cancelAll()` cancelling all 4 child\n  tasks (`Task.isCancelled` observed), `async let` (3+4=7), actor\n  increment (5), `MainActor.run`, `AsyncStream` 0,1,2, `@TaskLocal`\n  withValue, `withCheckedContinuation` resumed from a dispatch queue (42),\n  `Task.yield` ×3, `withThrowingTaskGroup` (6) and `Task.sleep` (1).\n- **AppKit event-path depth (done, P1.1/P1.3 slice, P1-1)**: new\n  `swift/AppKit/AppKitEventP40.swift` (extensions + side tables, no members\n  added to existing class bodies):\n  - **Tracking-area hover dispatch**: `_dwWindowDispatchTracking(window, point)`\n    walks the content view tree for the deepest `trackingAreas` rect containing\n    the point (view frames accumulated up the superview chain), remembers the\n    last hovered view per window, and sends `mouseExited` / `mouseEntered` to\n    the view (and the area's `owner` via `mouseExitedWithEvent:` /\n    `mouseEnteredWithEvent:` when different) when the point crosses an area\n    with `.mouseEnteredAndExited`; areas with `.mouseMoved` get `mouseMoved`.\n    `_dwAppDispatchTracking(app, window)` runs it at the input pump's mouse\n    position.\n  - **Menu key equivalents honour `keyEquivalentModifierMask`**:\n    `_dwMenuPerformKeyEquivalent(menu, event)` matches the item's\n    `keyEquivalent` and `keyEquivalentModifierMask` against the event's\n    device-independent flags, dispatches `target`/`action` only when the\n    target responds (`respondsToSelector:`), otherwise falls through to the\n    responder chain (`sendAction`) / `terminate:`;\n    `_dwAppPerformKeyEquivalent(app, event)` tries the main menu first then the\n    key window.  Probe: `keymask=shiftcmd=true cmdonly=false fired=1`\n    (Cmd+Shift+N fires, Cmd+N alone does not match a [.command,.shift] item).\n  - **Panel completion paths**: `_dwPanelFinish(panel, handler)` runs the\n    panel's scripted dialog and calls the handler with the response;\n    `_dwPanelBeginSheet(panel, window, handler)` records the sheet window and\n    finishes immediately.  Probes: `sheet=resp=1 url=/tmp/sheet-out.txt\n    win=true pending=0`, `begin=resp=1 urls=/tmp/s1.txt,/tmp/s2.txt`.\n  - Probe (`tests/modern/input`): `hover=enter=enter move=move exit=exit\n    log=enter,exit`, `panel=resp=1 url=/tmp/dw-input-panel.txt pending=0`;\n    (`tests/modern/shell`): `sheet=…`, `begin=…`.\n  **Gotcha**: a Swift `NSMenuItem.target` assigned to a local `NSMenuItem`\n  that is not retained elsewhere reads back nil (the menu item's `target` is\n  weak-ish through the ObjC bridge) — keep the target alive in a local\n  `let mt` and assign `newItem.target = mt`.\n- **SwiftUI Animation / Transition depth (done, P2.2 slice, P0-1)**: new\n  `swift/SwiftUI/SwiftUIAnimationP40.swift` adds curve + chained semantics\n  helpers (`_dwAnimCurve(kind:_:)` linear/easeIn/easeOut/easeInOut/spring,\n  `_dwAnimValue(_:at:)` with delay/repeat/repeatForever/speed parsed from the\n  structured label, `_dwAnimDescriptor(_:)` → `easeInOut:dur=0.25`, `_DwAnimMeta`)\n  and transition helpers (`_dwTransitionDescriptor`, `_dwTransitionParts`,\n  `_dwTransitionGeometry(descriptor, progress:)` → alpha/dx/dy/scale for\n  move(edge:)/push(from:)/opacity/slide/scale/offset/blurReplace/asymmetric/\n  combined).  `AnyTransition.move(edge:)` / `push(from:)` / `offset(…)` now\n  carry the edge in the transition name (`move(edge:leading)`), and\n  `asymmetric(insertion:removal:)` encodes `asymmetric(<ins>&<rem>)`;\n  `combined(with:)` concatenates as before.  `_draw`'s animation branch now\n  renders a deterministic intermediate frame at `_dwAnimationProgress`\n  (default 0.5; `DW_SW_ANIM_T` or `_dwSetAnimationProgress(_:)` override):\n  eased alpha = 0.25+0.75·v, scale = 0.8+0.2·v about the frame centre, and\n  records `"<label>@t=<t> alpha=<a> scale=<s>"` in `stats.animationFrames`\n  (plus `stats.animationProgress`); the transition branch records\n  `"<name> => <descriptor>@p=<1-t> alpha=… dx=… dy=… scale=…"` in\n  `stats.transitionDetails`, sets `stats.transitionProgress = 1 - t` and draws\n  the view transformed for that insertion progress.  Both transforms only\n  apply to non-degenerate frames (width/height > 0) so prebuilt probes that\n  measure final layout keep their golden output.  The three new `_RenderStats`\n  fields are appended at the end of the struct to preserve earlier field\n  offsets.  Probe (`tests/modern/swiftui`):\n  `anim2=curve=0.25/0.75/0.5/1.0 desc=easeInOut:dur=0.25 val=0.25`,\n  `anim3=frame=true label=easeInOut:0.25 p=0.5 t0=true t5=true t1=true text=true`,\n  `trans2=names=move(edge:leading)+opacity|asymmetric(scale&opacity)|push(from:bottom)\n  details=3 move=true asym=true push=true p0=0.75`,\n  `trans3=move=0.75,-0.25,0.0 scale=0.5 slide=0.5 asym=1.0,0.5 ident=true`.\n- **CoreText remaining surface (done, P2.1 slice)**: new\n  `swift/CoreText/CoreTextMoreP40.swift` implements ~50 previously\n  `fatalError` CoreText entry points (stubs removed from\n  `CoreTextSurfaceP31.swift` / `CoreTextGlobalsP32.swift`): font fallback\n  (`CTFontCreateForString(_:string:range:)` / `…WithLanguage` — current font\n  when it covers the character, else DejaVuSansMono),\n  `CTFontCreateCopyWithFamily`, `CTFontGetVerticalTranslationsForGlyphs`,\n  `CTFontGetLigatureCaretPositions`, `CTFontGetPlatformFont`,\n  `CTRunGetBaseAdvancesAndOrigins`, `CTRunGetImageBounds`,\n  `CTTypesetterCreateWithAttributedString(_AndOptions)`,\n  `CTGlyphInfoCreateWithGlyph/GlyphName/CharacterIdentifier` + getters,\n  `CTTextTabCreate` + getters, `CTRubyAnnotationCreate` /\n  `…WithAttributes` / `GetTextForPosition` (side table indexed by raw value —\n  `CTRubyPosition` is not `Hashable` in this module), `CTFontManagerCopyAvailable\n  FontFamilyNames/PostScriptNames/FontURLs`, `IsSupportedFont`,\n  `GetScopeForURL`, `Register/UnregisterFontsForURL(s)`,\n  `Register/UnregisterGraphicsFont`, descriptor/URL batch registration,\n  `CTFontDescriptorMatchFontDescriptorsWithProgressHandler`, and the\n  C-parameter overloads `CTLineDraw(_:_:)`, `CTFrameDraw(_:_:)`,\n  `CTLineGetTypographicBounds(_:_:_:_:)`.  Probe (`tests/modern/coretext`):\n  `fallback=has=true missing=true`, `copyfamily=name=DejaVuSerif size=20`,\n  `vertical=trans=true carets=1 pos=true`,\n  `glyphinfo=glyph=true name=true coll=5`, `texttab=align=2 loc=100 type=true`,\n  `ruby=text=true none=true`, `fontmgr=fams=true ps=true urls=true`,\n  `fontmgr=register=true scope=true unregister=true supported=true`,\n  `runmore=adv=true origin=true bounds=true`, `typesetter2=len=16 width=0\n  lines=9`, `cparams=line=12 asc=11 desc=2 frameOps=0 ink=true`.\n  **Gotchas**: `NSMutableArray.add(_:)` is a `fatalError` stub → use\n  `addObject(_:)`; `NSURL(fileURLWithPath:)` is a stub → use\n  `NSURL.fileURLWithPath(AnyObject)`; `CTFontManagerScope` has no `.user`\n  case (only none/persistent/process/session) → `.user` static stub now maps to\n  `.persistent`.\n- **HarfBuzz shaping (done, P2.1 slice)**: new `swift/CoreText/CoreTextHarfBuzz.swift`
  binds HarfBuzz at runtime (`dw_host_dlopen("libharfbuzz.so.0")` +
  `dw_host_dlsym`): `hb_buffer_create/add_utf8/guess_segment_properties/`
  `get_glyph_infos/get_glyph_positions`, `hb_blob_create`,
  `hb_face_create`, `hb_font_create`, `hb_ot_font_set_funcs`,
  `hb_font_set_scale`, `hb_shape`.  Swift API: `harfbuzzShape(text:fontPath:
  pointSize:)` / `harfbuzzShape(text:font:)` → `[HBShapedGlyph]` (glyph,
  advance, xOffset, yOffset, cluster; advances scaled by pointSize/unitsPerEm)
  and `CTLineCreateWithStringHarfBuzz(_:_:color:)` which builds a `CTLine`
  whose glyphs/positions/advances come from HarfBuzz (real GSUB/GPOS
  kerning + ligatures).  **Gotcha**: `hb_blob_create`'s real signature is
  `(data, length, mode, user_data, destroy)` — the `(mode, length, data, …)`
  order found in some bindings segfaults in `hb_font_create`.  Probe
  (`tests/modern/coretext`): `harfbuzz=glyphs=5 width=85 plain=85 kern=true
  adv=[19, 21, 10, 14, 19] pos=[0, 19, 41, 51, 66]`, and the `fi` ligature:
  `harfbuzz=fi=1 vs 2 w=20` (HarfBuzz produces 1 ligature glyph where the
  per-character path produces 2).
- **Native OCR (done, P3.6 slice)**: `VisionImpl.m` now runs real text
  recognition for `VNRecognizeTextRequest` through tesseract (installed into
  the shared pod via `apt-get install tesseract-ocr tesseract-ocr-eng`;
  `libtesseract.so.5` + `eng.traineddata`), loaded at runtime with
  `dw_host_dlopen("libtesseract.so.5")` + `dw_host_dlsym` (TessBaseAPICreate/
  Init3/SetVariable/SetImage/Recognize/GetUTF8Text/GetIterator/
  TessResultIteratorNext/GetUTF8Text/Confidence/Delete/TessPageIteratorBoundingBox/
  TessBaseAPIDelete).  The handler's RGBA copy is converted to packed RGB and
  passed to `TessBaseAPISetImage(api, rgb, w, h, 3, w*3)`; word-level results
  are merged into line observations (vertical-overlap grouping) and turned
  into `VNRecognizedTextObservation`s (text + confidence + Vision-normalised
  bottom-left bounding box).  **Gotcha**: in this tesseract build
  `TessResultIteratorNext` only returns true for `RIL_PARA` (4) — TEXTLINE(2)/
  WORD(1)/BLOCK(3) return 0 — so the iterator is driven at level 4 (each
  paragraph is one line for single-line images).  Probe (`tests/modern/ml`):
  `ocr=ok=1 count=1 text=H conf=0.50 box=1` (a 200×80 synthetic block-letter
  image; the "H" is recognised with a bounding box).  The old empty-result
  OCR probe (`vn=ok=1 completed=1 results=0` with a NULL image) is unchanged.
- **CGPDF object model + content scanner (done, P2.1 slice)**: new
  `swift/CoreGraphics/CoreGraphicsPDFObjects.swift` implements the PDF object
  API on a tiny PDF tokenizer/parser (`_DwPDFLexer`/`_dwPDFParseVal`):
  `CGPDFDictionaryGetCount/Integer/Number/Boolean/Name/String/Array/
  Dictionary/Stream/Object`, `CGPDFArrayGetCount/…`, `CGPDFStreamGetDictionary`,
  `CGPDFStreamCopyData`, `CGPDFStringGetBytePtr/CopyTextString`,
  `CGPDFOperatorTableCreate/Retain/Release/SetCallback`,
  `CGPDFContentStreamCreateWithPage/WithStream/Retain/Release/GetStreams/
  GetResource`, `CGPDFScannerCreate/Retain/Release/GetContentStream/Stop/Scan`
  and `CGPDFScannerPopNumber/Integer/Name/String/Boolean/Array/Dictionary/
  Stream/Object`, plus `CGPDFDictionaryApplyFunction/Block` and
  `CGPDFArrayApplyBlock`; each Swift function has an `@_cdecl` C-ABI wrapper.
  `CGPDFScannerScan` tokenizes the page's content-stream lines (from
  `_dwPDFPageContentLines`) or a stream's data and invokes the registered
  operator callbacks.  **Gotchas**: `CGPDFOperatorCallback` is a C function
  pointer — storing it in a Swift closure-typed dict and calling it directly
  crashed, so the table stores raw addresses and calls them through
  `@convention(c)` `unsafeBitCast`; the create/retain functions return
  non-optional refs to match the Apple headers (otherwise the conformance
  gate reports 7 new drifts).  Probe (`tests/modern/pdf/pdfkitprobe.m`):
  `pdfobj=scan=1 ops=6 nums=3` (re/f/rg/S/w callbacks; 4 numbers popped for
  the first `re`, 3 for `rg`, 3 more callbacks).
- **Real video codecs VP8/VP9 (done, P3.6 slice)**: new\n  `swift/AVFoundation/AVVideoCodec.m` binds libvpx at runtime\n  (`dw_host_dlopen("libvpx.so.12")`; libvpx12 + libvpx-dev installed in the\n  shared pod): `dw_vpx_enc_create` (VP8/VP9 encoder from\n  `vpx_codec_enc_config_default` + `vpx_codec_enc_init_ver` ABI 39,\n  `vpx_img_alloc(VPX_IMG_FMT_I420)`), `dw_vpx_enc_frame` (RGBA→I420 BT.601,\n  `vpx_codec_encode` REALTIME, `vpx_codec_get_cx_data` frame packets),\n  `dw_vpx_dec_create` / `dw_vpx_dec_frame` (`vpx_codec_dec_init_ver` ABI 12,\n  `vpx_codec_decode`, `vpx_codec_get_frame`, I420→RGBA, nearest scaling when\n  dimensions differ), `dw_vpx_*_destroy`.  libvpx structs are accessed via\n  verified offsets (enc_cfg 504 B, vpx_image 136 B, codec_ctx 56 B, cx_pkt\n  136 B).  `AVAssetWriter` with an `AVVideoCodecKey` of `vp08`/`vp09` and\n  `AVVideoWidthKey`/`AVVideoHeightKey` now muxes an **IVF** container\n  (`DKIF` 32-byte header, VP80/VP90 fourcc, 30/1 rate, frame count) from\n  `AVAssetWriterInputPixelBufferAdaptor`'s `appendPixelBuffer:` (each frame\n  encoded to a `u32 size + u64 pts + payload` record);\n  `AVAssetReaderTrackOutput` detects the IVF magic, decodes each record through\n  libvpx and returns a `CMSampleBuffer` carrying a `CVPixelBuffer`\n  (`CMSampleBufferGetImageBuffer` added to `AVFoundationShim.c`).  Probe\n  (`tests/modern/media/vpxprobe.m`): `vpx=vp8 writer=1 appended=3 finished=1\n  ivf=1 fourcc=1 bytes=N reader=1 frames=3 match=3 lastB=N status=2` and the\n  same for vp9 → `MODERN_VPX_PASS`.\n- **Face rectangle detection (done, P3.6 slice)**: `VNDetectFaceRectanglesRequest`
  now runs `dw_vn_detect_face` on the handler's RGBA copy: YCbCr skin-tone
  model (Chai & Ngan: `Y>40`, `77<=Cb<=127`, `133<=Cr<=173`) → bounding box of
  the skin pixels; a region must cover ≥2% of the image and be at least
  w/6 × h/6; returns a `VNFaceObservation` with Vision-normalised
  bottom-left `boundingBox` and confidence 0.85 (empty result otherwise, so
  NULL-image probes still yield 0).  `VNFaceObservation` now exposes
  `boundingBox`.  Probe (`tests/modern/ml`): `face=ok=1 count=1
  box=0.30,0.25,0.40,0.50` (skin-tone oval at x 30..70, y 25..75 of a
  100×100 blue image).
- **AVAudioFile / AVAudioConverter real codecs (done, P3.6 slice)**: new
  `swift/AVFAudio/AVAudioCodecImpl.m` (linked into `libAVFAudio.dylib`)
  implements `AVAudioFile` (`initForReading:error:` / `initForReading:
  commonFormat:interleaved:error:`, `initForWriting:settings:error:`,
  `format`, `fileFormat`, `processingFormat`, `length`, `framePosition`,
  `readIntoBuffer:error:`, `writeFromBuffer:error:`, `close`) and
  `AVAudioConverter` (`initFromFormat:toFormat:`, `convertToBuffer:fromBuffer:error:`,
  `convertToBuffer:error:withInputFromBlock:`, input/output formats, reset,
  prime info).  Backends loaded at runtime: libsndfile for WAV/AIFF/FLAC PCM
  (SF_INFO layout `{frames(8), samplerate(4), channels(4), format(4)}`),
  libmp3lame for PCM→MP3 (16-bit interleaved input, 128 kbps, quality 5,
  flushed at `close`), libmpg123 for MP3→float PCM (format forced to
  `MPG123_ENC_SIGNED_16 = 0xD0`).  `AVAudioConverter` resamples by linear
  interpolation.  `AVAudioEngineImpl.m` exports `dw_pcm_planes` for the
  buffer planes.  Probe (`tests/modern/media/audioprobe3.m`):
  `wav=write=1 read=1 len=22050 rate=44100 ch=1`, `wavread=ok=1 frames=22050`,
  `mp3=write=1 bytes=N magic=1`, `mp3read=ok=1 len=N`, `conv=ok=1
  frames=11025` → `MODERN_AUDIO_CODEC_PASS`.
- **WebKit CSS block layout + painting in snapshots (done, P3.6 slice)**:
  `WebKitImpl.m` adds `dw_render_html_boxes(html, px, w, h)` — a tiny block
  layout engine for `div`/`p`/`h1`/`h2`/`header`/`footer`/`section`/`body`:
  reads inline `style="…"` (`background-color:#rrggbb`/`rgb(…)`,
  `color:#…`, `width`, `height`, `margin`, `margin-top`, `margin-bottom`) and
  `bgcolor`, stacks the blocks top-to-bottom and paints each box's background
  plus a text-coloured bar for its text content.  `takeSnapshotWithConfiguration:`
  now paints the title bar first, then the boxes on the page canvas (white
  when no `<body bgcolor>` is present; `<body bgcolor>` is parsed with the
  leading `#` skipped — it previously produced 15,255,255 for `#ffffff`).
  `AppKitSurfaceP28.swift` exports `_dwNSImageGetCGImage` (C/ObjC accessor for
  `NSImage.cgImage`).  Probe (`tests/modern/webkit`):
  `csslayout=red=255,0,0 green=0,255,0 white=255,255,255` (a red 30px box at
  y=0, a green 20px box at y=35 after a 5px margin, white canvas below).
- **CIImage initializers/methods (done, P3.6 slice)**: `CoreImageImpl.m` adds
  `initWithCGImage:` / `initWithColor:` (instance forms),
  `imageByApplyingOrientation:` (EXIF 1..8 pixel remap) +
  `imageTransformForOrientation:`, `imageByClampingToExtent` /
  `imageByClampingToRect:`, `imageByPremultiplyingAlpha` /
  `imageByUnpremultiplyingAlpha`, `imageBySettingAlphaOneInExtent:`,
  `imageByApplyingGaussianBlurWithSigma:` (delegates to CIGaussianBlur with
  radius = 2σ), `imageBySettingProperties:`, `imageBySamplingLinear` /
  `imageBySamplingNearest` / `imageByInsertingIntermediate(:)`, and
  `imageWithContentsOfURL:` / `imageWithData:` (decode via ImageIO
  `CGImageSourceCreateWithURL` + `CGImageSourceCreateImageAtIndex` → pixels).
  **Gotcha**: don't use `CGAffineTransformIdentity` from ObjC (it is a Swift
  `fatalError` stub symbol) — build the struct literal.  Probe
  (`tests/modern/coreimage`): `init=4x2`, `orient=2x4`, `alpha=4x2`,
  `clampblur=4x2`, `initcolor=1x1`.
- **CIContext image export (done, P3.6 slice)**: `CoreImageImpl.m` implements
  `writePNGRepresentationOfImage:toURL:format:colorSpace:options:error:`,
  `writeJPEGRepresentationOfImage:toURL:colorSpace:options:error:`,
  `writeHEIFRepresentationOfImage:…` and `writeHEIF10RepresentationOfImage:…`
  via `ci_write_image` → `CGImageDestinationCreateWithURL` +
  `CGImageDestinationAddImage` + `Finalize` from libImageIO (libCoreImage now
  links `-needed_library swift/ImageIO/libImageIO.dylib`).  **Gotchas**: the
  ImageIO C code expects its own `DWImage{int w, h; uint8_t *rgba}` — passing
  the Swift CGImage object crashed, so pixels are copied out through
  `_dwCGImageCopyPixels` into a malloc'd DWImage; the CFURL must be built
  with `CFStringCreateWithCString` + `CFURLCreateWithFileSystemPath` (the
  NSURL.fileURLWithPath path lookup is invisible to ImageIO), and no props
  dictionary is passed.  Probe (`tests/modern/coreimage`): `write=png=1 magic=1
  bytes=102 jpeg=1 magicj=1` (2×4 red image → PNG 102 bytes with 0x89 PNG
  magic; JPEG 0xFFD8).
- **CoreImage more pixel filters (done, P3.6 slice)**: `CoreImageImpl.m` adds
  `CISepiaTone` (sepia matrix blended by intensity), `CIColorInvert`,
  `CIExposureAdjust` (gain 2^EV), `CIHueAdjust` (YIQ hue rotation matrix),
  `CIColorPosterize` (levels quantisation), `CIColorMonochrome` (luminance ×
  inputColor × 2 blended by intensity); `CIFilter.filterWithName:` accepts
  them, `setValue:forKey:` handles `inputIntensity`/`inputEV`/`inputAngle`/
  `inputLevels`/`inputColor`.  Probe (`tests/modern/coreimage/probe.m`):
  `invert=red=0,255,255`, `sepia=red=100,89,69`, `exposure=red=255,0,0`,
  `hue=red=254,254,254`, `posterize=red=0,0,0`, `mono=red=111,84,139`
  (source red pixel).
- **CoreData relationships (done, P3.6 slice)**: `CoreDataImpl.m` implements
  `NSRelationshipDescription` (`destinationEntity`, `inverseRelationship`,
  `isToMany`, `maxCount`/`minCount`, `deleteRule`, `isOrdered`, `versionHash`;
  `MORec` carries the relationship fields) and
  `NSEntityDescription.relationshipsByName` (relationship properties in
  `properties`, separate from `attributesByName`).  `isToMany` is derived from
  `maxCount != 1` (Apple semantics: to-one has maxCount 1, to-many 0/undefined
  or >1); the SDK declares `toMany` readonly so callers set `maxCount`.
  Probe (`tests/modern/coredata`): `rel=count=1 attrs=0 toMany=1 dest=Employee
  inv=department rule=2 max=100 ordered=0` (Department.employees → Employee,
  inverse department, NSCascadeDeleteRule).
- **AVAssetWriter / AVAssetWriterInput (done, P3.6 slice)**:
  `AVFoundationImpl.m` adds `AVAssetWriter` (`assetWriterWithURL:fileType:error:`
  / `initWithURL:fileType:error:` — nil URL/type → nil + NSError, `outputURL`,
  `outputFileType`, `status` Unknown→Writing(1)→Completed(2)/Failed(3)/Cancelled(4),
  `inputs`, `canAddInput:`, `addInput:`, `startWriting`,
  `startSessionAtSourceTime:`/`endSessionAtSourceTime:`, `cancelWriting`,
  `finishWriting` — for `AVFileTypeWAVE` wraps the appended bytes in a
  44-byte RIFF/WAVE header (8 kHz mono 16-bit), writes the file and sets
  Completed, `finishWritingWithCompletionHandler:`),
  `AVAssetWriterInput` (`assetWriterInputWithMediaType:outputSettings:`,
  `mediaType`, `isReadyForMoreMediaData`, `appendSampleBuffer:` appends the
  CMBlockBuffer payload to the writer's data, `markAsFinished`,
  `requestMediaDataWhenReadyOnQueue:usingBlock:` invokes the block) and
  `AVAssetWriterInputPixelBufferAdaptor` (`appendPixelBuffer:withPresentationTime:`
  counts frames).  `AVFoundationShim.c` exports `kCMTimeZero`,
  `kCMTimeInvalid`, `kCMTimePositiveInfinity`.  Probe
  (`tests/modern/media/writerprobe.m`): `writer=ok=1 canAdd=1`, `write=started=1
  ready=1 append=1 status=1`, `finish=done=1 status=2 len=1044 riff=1 wave=1`,
  `cancel=status=4 missing=1` → `MODERN_WRITER_PASS`.
- **AVAssetReader / AVAssetReaderTrackOutput (done, P3.6 slice)**:
  `AVFoundationImpl.m` adds `AVAssetTrack`, `AVAssetReaderOutput`,
  `AVAssetReaderTrackOutput` (`assetReaderTrackOutputWithTrack:outputSettings:`,
  `track`, `outputSettings`, `mediaType`, `copyNextSampleBuffer`) and
  `AVAssetReader` (`assetReaderWithAsset:error:` / `initWithAsset:error:`,
  `asset`, `status` Unknown→Reading(1)→Completed(2) / Cancelled(4) / Failed(3),
  `outputs`, `canAddOutput:`, `addOutput:` — loads the AVURLAsset file bytes
  into the track output, `startReading`, `cancelReading`, `timeRange`).
  `copyNextSampleBuffer` hands out 16 KiB chunks as a minimal
  CMBlockBuffer/CMSampleBuffer pair; `AVFoundationShim.c` provides
  `CMBlockBufferGetDataLength`, `CMBlockBufferGetDataPointer`,
  `CMSampleBufferGetDataBuffer`, `CMSampleBufferGetTotalSampleSize`,
  `CMSampleBufferInvalidate`, `CMSampleBufferRelease`.  Probe
  (`tests/modern/media/readerprobe.m`): `reader=asset=1 status=2 canAdd=1
  started=1 chunks=2 total=32044 first=15660 status2=2`, `cancel=before=1
  after=4`, `missing=reader=1` → `MODERN_READER_PASS`.
- **AVAudioEngine offline manual rendering (done, P3.6 slice)**: new
  `swift/AVFAudio/AVAudioEngineImpl.m` (linked into `libAVFAudio.dylib`
  with `AVAudioPlayerImpl.o` + shims) implements `AVAudioFormat`
  (`initStandardFormatWithSampleRate:channels:`,
  `initWithCommonFormat:sampleRate:channels:interleaved:`,
  `initWithStreamDescription:`, sampleRate/channelCount/commonFormat/
  isStandard/isInterleaved/streamDescription), `AVAudioPCMBuffer`
  (`initWithPCMFormat:frameCapacity:`, frameCapacity/frameLength/stride,
  `floatChannelData`/`int16ChannelData`/`audioBufferList` — non-interleaved
  float planes), `AVAudioTime` (`timeWithSampleTime:atRate:`, `timeWithHostTime:`,
  valid flags), `AVAudioNode`, `AVAudioPlayerNode`
  (`scheduleBuffer:completionHandler:`/`scheduleBuffer:atTime:options:…`,
  play/pause/stop/isPlaying), `AVAudioMixerNode`, `AVAudioIONode`/
  `AVAudioOutputNode`/`AVAudioInputNode` and `AVAudioEngine` (attachNode:/
  detachNode:/connect:to:fromBus:toBus:format:/connect:to:format:,
  mainMixerNode/outputNode/inputNode/prepare/startAndReturnError:/pause/stop/
  reset/isRunning, `enableManualRenderingMode:format:maximumFrameCount:error:`,
  `isInManualRenderingMode`, `manualRenderingSampleTime`,
  `renderOffline:toBuffer:error:` mixing queued player-node float samples
  into the caller's output buffer and advancing the sample time).  **Gotcha**:
  the attached-node list and the player queue are plain C arrays of side-table
  slots — `NSMutableArray count/objectAtIndex:`/`for-in` crashed in this
  runtime inside the render path.  Probe (`tests/modern/media/audioprobe2.m`):
  `fmt=rate=48000 ch=1 common=1 std=1 inter=0`, `buf=cap=8 len=4 stride=1
  fc=1`, `eng=ok=1 manual=1 st=0 len=4 out=1,2,3,4 stime=4`, `time=valid=1
  st=100 rate=48000 host=0` → `MODERN_AUDIO_ENGINE_PASS`.
- **AVAssetExportSession (done)**: `AVFoundationImpl.m` adds
  `AVAssetExportSession` (preset/file-type constants as real `NSString`
  consts — the Stubs.c entries were weak *functions*; `allExportPresets`
  (11), `exportPresetsCompatibleWithAsset:`, `determineCompatibilityOf…`,
  `outputURL`/`outputFileType`, `supportedFileTypes` (8),
  `determineCompatibleFileTypesWithCompletionHandler:`, `timeRange`/
  `maxDuration`/`timeRange` setter, `estimateMaximumDurationWith…`,
  `estimateOutputFileLengthWith…`, `fileLengthLimit`); `exportAsynchronously…`
  copies the `AVURLAsset`'s source file bytes to `outputURL`
  (status Exporting → Completed=3, progress 0.5→1.0), `cancelExport` →
  Cancelled=5, invalid/missing source or output → Failed=4.
  `AVFoundationShim.c` gains `CMTimeRangeMake` and drops the four old
  function stubs that collided with the new constants.  `tests/modern/media/
  exportprobe.m` (in `run.sh`) → `MODERN_EXPORT_PASS`: `presets=11
  passthrough=1`, `session=created=1 preset=1 status=1`, `types=8 hasMpeg4=1
  hasQTMovie=1`, `compat=1`, `export=finished=1 status=3 progress=1.0
  size=2048`, `cancel=status=5`, `fail=done=1 status=4`.
- **WKWebView snapshot + PDF (done, P3.6 slice)**: `WebKitImpl.m` adds
  `WKSnapshotConfiguration` (rect/snapshotWidth/afterScreenUpdates) and
  `WKPDFConfiguration` (rect/allowTransparentBackground); `takeSnapshotWithConfiguration:`
  renders the page's background (`<body bgcolor="#rrggbb">`), plus a title bar
  when `<title>` exists, into an RGBA bitmap wrapped in an `NSImage` sized by
  the config rect / snapshotWidth; `createPDFWithConfiguration:` writes a
  real PDF 1.4 via `CGPDFContextCreateWithURL` (CFURL built with
  `CFURLCreateWithFileSystemPath` — the ObjC `NSURL` path lookup is not used by
  the PDF writer), fills the page with the body background and strokes a
  border, reads the file back as `NSData` and removes it.  Probe:
  `snapshot=1 size=64x32 ok=1`, `pdf=ok=1 len=N magic=1` (PDF length
  normalised in run.sh).
- **WKWebView navigation + delegate + user scripts/messages (done, P3.6
  slice)**: new gate `tests/modern/webkit/run.sh` → `MODERN_WEBKIT_PASS`
  (run_all 111): `swift/WebKit/WebKitImpl.m` adds `WKBackForwardList`/
  `WKBackForwardListItem` (real history: loadHTMLString/loadRequest push an
  item, `goBack`/`goForward`/`goToBackForwardListItem:` restore url/title/html,
  `canGoBack`/`canGoForward`, `backList`/`forwardList`/`itemAtIndex:`),
  `WKNavigation`/`WKNavigationAction`/`WKFrameInfo` (delegate lifecycle:
  `decidePolicyForNavigationAction:decisionHandler:` can cancel a load,
  `didStartProvisionalNavigation:`/`didCommitNavigation:`/`didFinishNavigation:`),
  `WKUserScript`/`WKContentWorld` (documentStart/documentEnd scripts injected
  into `evaluateJavaScript`), `WKScriptMessage` + script message handlers
  (`window.webkit.messageHandlers.<name>.postMessage` → native
  `userContentController:didReceiveScriptMessage:`), `WKFindConfiguration`/
  `WKFindResult` (`findString:withConfiguration:completionHandler:`), and
  `WKUserContentController.userScripts`/`addScriptMessageHandler:name:`.
  Probe: `nav=start=2 commit=2 finish=2 title=Page B canBack=1 canFwd=0`,
  `back=title=Page A url=https://example.com/a canBack=0 canFwd=1 js=Page A|Page Aalpha hello`,
  `userscript=js=start:end`, `message=count=1 name=native body=ping-42`,
  `find=hit=1 miss=0`, `cancel=nav=1 title=Page A policy=0`.
- **AVAudioPlayer state machine (done)**: `swift/AVFAudio/AVAudioPlayerImpl.m`
  (new; linked with `AVFAudioShim.o AVFAudioStubs.o` into `libAVFAudio.dylib`):
  `initWithContentsOfURL:error:` / `initWithData:error:` (duration from the
  RIFF/WAVE header), `prepareToPlay`, `play`/`playAtTime:`/`pause`/`stop`,
  `isPlaying`, `currentTime` (settable), `duration`, `numberOfChannels`,
  `volume`/`rate`/`pan`, `enableRate`, `numberOfLoops` (0 = play once, >0 =
  count down and restart, <0 = infinite), `delegate` + the
  `audioPlayerDidFinishPlaying:successfully:` callback on natural end, and
  `-_dwAdvanceBy:` driving the clock.  `tests/modern/media/audioprobe.m`
  (new; in `tests/modern/media/run.sh`) → `MODERN_AUDIO_PASS`: `audio=loaded=1
  err=1 dur=2.0 channels=1`, `adv=time=0.5`, `pause=playing=0 time=0.5`,
  `end=time=2.0 playing=0 finished=1 ok=1`, `replay=time=0.1 playing=1`,
  `loop1=time=0.0 playing=1 loops=0`, `loop2=time=2.0 playing=0 finished=1`,
  `data=loaded=1 dur=2.0`.

---

## Gates and sequencing

| Order | Stream | Depends on | New gate | Status |
|---|---|---|---|---|
| 1 | P0 ABI/loader/runtime | — | `tests/abi` + `host_gate` + fuzz | DONE (89/89) |
| 2 | P1.0 app assembly (storyboard/delegate) | P0 | `tests/gui_apps` window check | DONE slice (`tests/gui_apps`: KeyCastr LOAD_OK, Rectangle WINDOW_CREATED; run_all) |
| 3 | P1.1 shell/dialogs/tray | P0 | `tests/modern/shell` | DONE slice (`tests/modern/shell`, `tests/modern/window`, `tests/modern/dpi`) |
| 4 | P1.2 DPI/monitors | P1.1 | `tests/modern/dpi` | DONE slice (`tests/modern/dpi`, CGDisplay* table, backingScaleFactor) |
| 5 | P1.3 input/IME/hotkeys | P0 | `tests/modern/input` | DONE slice (`tests/modern/input`, global hotkeys via CGEventTap) |
### P2.1 / P3.6 completion status (2026-12-31)

Both P2.1 and P3.6 have now covered every item listed in their "Do" blocks in
this document:

- **P2.1** — `CGFont`/`CTFont`/`CTLine`/`CTFrame` full surface (metrics,
  traits, path-for-glyph, glyph bounds, draw, CTLine truncation/justification/
  ranges, CTRun/CTTypesetter/caret, CTParagraphStyle specifiers,
  CTFontDescriptor creation/copy, CTFontCollection, CTFontManager queries),
  `CGImageDestination` PNG/JPEG/BMP/GIF/WebP/HEIC + quality property,
  ImageIO source properties/thumbnails/incremental source/type identifiers,
  PDF 1.4 context/document + CGPDF object model + content-stream scanner +
  PDFKit PDFDocument/PDFPage + `CGContextDrawPDFPage`, `NSImage`/`NSBitmapImageRep`
  completeness (PNG/TIFF/JPEG encode/decode, lockFocus/representations),
  CGPath rect/ellipse/roundedRect initializers and the CGContext extension
  surface (shading, glyphs, CMYK, even-odd rules, shadows).  Gates:
  `modern/imaging` (`MODERN_IMAGING_PASS`, `MODERN_IMAGEIO_PASS`),
  `modern/coretext` (`MODERN_CORETEXT_PASS`), `modern/pdf`
  (`MODERN_PDF_PASS`, `MODERN_PDF_DRAW_PASS`, `MODERN_PDFKIT_PASS`).
- **P3.6** — CoreData typed model + relationships + SQLite schema, AVFoundation
  timeline/export/`AVAssetReader`/`AVAssetWriter`, AVFAudio `AVAudioPlayer` +
  `AVAudioEngine` offline manual rendering, WKWebView DOM/JS/navigation/user
  scripts + snapshot/PDF, CoreML JSON linear/MLP/classifier/vector +
  MLMultiArray + modelDescription, Vision featureprint/classify/rectangles/
  horizon/saliency/landmarks/contours/text/human/animals, CoreImage pixel
  pipeline + 6 extra filters + CIContext PNG/JPEG/HEIF export.  Gates:
  `modern/coredata`, `modern/media`, `modern/ml`, `modern/coreimage`,
  `modern/webkit` all PASS.
- Remaining out-of-scope items explicitly noted in the P3.6 table (native
  neural detectors such as OCR/face recognition, a full WebKit CSS layout
  engine, real video codecs) require host libraries that are not available in
  this zone; they are not part of the P2.1 "Do" list.

| 6 | P2.1 imaging CG/CT/ImageIO | P0 | `tests/modern/imaging` | PART (CG raster/CTFont/CGFont/ImageIO PNG/JPEG/BMP/GIF/WebP/HEIC, PDF 1.4 write+read (+ version/encrypted/rotation info) + CGContextDrawPDFPage content-stream replay, CGPDF object model + content-stream scanner/operator callbacks, PDFKit PDFDocument/PDFPage (pageCount/bounds/draw/thumbnail), CGPath.applyWithBlock + rect/ellipse/roundedRect initializers, CGContext extras (addCurve alias, CMYK colours, stroke width, drawPath(using:), even-odd rules, shadow), CTLine truncation/justification/ranges + CTFrame info + CTRun/CTTypesetter/caret + CTParagraphStyle specifiers + CTFontDescriptor creation/copy + CTFontCollection + HarfBuzz shaping (kerning/ligatures), NSImage TIFF/lockFocus/representations, ImageIO source properties (FileSize/Orientation/PNG-GIF-JFIF dicts)/type identifiers/incremental source/thumbnails + destination quality/AddImageFromSource/CopyImageSource, NSBitmapImageRep TIFF/JPEG — gates `modern/imaging`, `modern/coretext`, `modern/pdf`) |
| 7 | P2.2 SwiftUI depth | P1.0 | `tests/ui` + `swiftui_vm` | PART (`modern/swiftui`: help/accessibilityElement/popoverCore/containerRelativeFrame(length:)/contentTransition/geometryGroup/overlay(ShapeStyle); Animation curves/chained semantics + deterministic frames + Transition descriptors/geometry) |
| 8 | P2.3 Metal/QuartzCore | P2.1 | `tests/metal` | PART (`modern/metal`: MSL interpreter for vertex-struct shaders (varyings/uniforms/textures/if/discard), real GLES3 3D backend via EGL surfaceless + Mesa llvmpipe (MVP matrix, depth test, texture sampling, FBO readback into MTLTexture), `useGLBackend` pipelines routed through GLES3 from the Metal command path (MSL→GLSL conversion, uniform/texture mapping, readback; identical to software), real GLES3.1 compute via `MTLComputePipelineDescriptor.useGLBackend` (SSBO + `glMapBufferRange` readback), GL indexed (`glDrawElements`) and instanced (`glDrawArraysInstanced`, `instance_id` → `gl_InstanceID`) draws, GL sampler state (nearest/linear, repeat/mirror/clamp, mipmap generation) wired from `MTLSamplerDescriptor`, GL blend/cull/depth-compare state with cross-draw persistent colour+depth targets (additive blend, back/front culling, multi-draw depth test), GL multiple render targets (`dwGLRender3DMRT`, up to 4 colour attachments), GL stencil test (`dwGLRender3DStencil`: mask pass + colour pass with `GL_EQUAL`), MTLDevice/MTLBuffer/MTLTexture/pipelines/compute/blit, Vulkan command recorder; CVDisplayLink, CGContext CTM, CALayer transform/mask/hitTest — `modern/corevideo`, `modern/quartzcore`; real-GPU Vulkan render still software/llvmpipe) |
| 9 | P3.1 net/TLS/XPC | P0 | `tests/modern/net` | PART (`modern/net`: CFHTTPMessage + HTTPS with DW_TLS_CAINFO + hostname verify; `modern/xpc`: NSXPCConnection/Listener/Interface + real AF_UNIX socket transport (dw_xpc_*); `modern/crypto`: OpenSSL SecTrust chain) |
| 10 | P3.2 threads/dispatch/async | P0 | `tests/modern/async` | PART (`modern/async`: GCD/async/await behaviour + TaskGroup/cancelAll/async-let/actor/MainActor/AsyncStream/TaskLocal/continuation/Task.sleep (dispatch_after_f deadline flag fix)) |
| 11 | P3.3 crypto/certs | P3.1 | `tests/modern/crypto` | PART (Keychain persisted to $HOME/Library/Application Support/darwulator-keychain, X.509 parse, OpenSSL SecTrust chain, SecKey RSA/EC sign/verify/encrypt, CryptoKit shim SHA256/512/HMAC/AES-GCM/P256/PEM-DER — `modern/crypto`) |
| 12 | P3.4 fs/console/FSEvents | P0 | `tests/modern/fs` | PART (`modern/fs`, `modern/sys`: FSEvents, session trash/xattr, search paths, NSUserDefaults, .strings, NSFileCoordinator/NSFilePresenter/NSFileAccessIntent) |
| 13 | P3.5 packaging/launchd | P1.0 | `tests/modern/sys` | PART (`modern/sys`: app container, launchd/plist, localization, SMAppService) |
| 14 | P3.6 media/WebKit/CoreData | P2 | per-framework | PART (`modern/coredata`, `modern/media`, `modern/ml`, `modern/coreimage`, `modern/webkit`: CoreData typed model + relationships (NSRelationshipDescription/relationshipsByName) + SQLite schema, AVPlayer timeline, AVFAudio AVAudioPlayer + AVAudioEngine offline manual rendering (format/PCM buffer/time/player node), AVAudioFile WAV/MP3 codecs + AVAudioConverter (libsndfile/libmp3lame/libmpg123), AVAssetExportSession, AVAssetReader/AVAssetReaderTrackOutput (chunked sample buffers + status machine + IVF/VP8/VP9 video decode) + AVAssetWriter/AVAssetWriterInput (WAV mux + IVF/VP8/VP9 video encode via libvpx + status machine), WKWebView DOM+JS + navigation history/delegate/user scripts/messages + snapshot/PDF + CSS block-box layout/painting, MLModel JSON linear/MLP/classifier/vector prediction + modelDescription + MLMultiArray, Vision request/handler/observation objects incl. featureprint/classify/rectangles/horizon/saliency/landmarks/contours/text/human/animals computed from image pixels, CoreImage pixel filters (color matrix/controls/blur/compositing/mono + invert/sepia/exposure/hue/posterize/monochrome) + CIContext PNG/JPEG/HEIF export; remaining: neural (CNN) face detectors, full WebKit CSS layout engine — OCR (tesseract), skin-tone face-rectangle detection and VP8/VP9 video codecs (libvpx, IVF) are implemented) |

**Global acceptance for every stream**
1. Probe(s) compiled against the real Apple SDK headers (or our SDK); gate
   wired into `tests/run_all.sh`; existing 89 gates stay green.
2. `tests/abi` baseline + symbolgraphs consistent (`DW_ABI_REGEN=1`);
   `host_gate` never grows (`extern_c` ≤ 20).
3. Real corpus / GUI matrix stays green (`tests/corpus_real` 25 binaries,
   KeyCastr + Rectangle LOAD_OK).
4. Every new exported symbol is either a real implementation or an explicit
   clean-degrade stub returning 0/nil/error — never a `fatalError`.
5. Docs updated (`DEVELOP.md`, `docs/PLAN.md`, this file) and pushed.

**Explicit non-goals**: arm64/Rosetta; 32-bit; Carbon/ObjC GC/OpenGL/QtKit;
kernel extensions; Apple cloud/DRM (iCloud/StoreKit/FairPlay/Apple Pay);
pixel-identical rendering (tolerance-based goldens instead); full `.nib`
archives beyond the storyboard subset needed by P1.0.

**Revised sequencing note (from windulator review)**: put *app assembly*
(P1.0 storyboard/delegate — the "COM/IStorage base" analog) before shell
dialogs; keep a "real app per stream" list (KeyCastr, Rectangle, zellij,
yazi, tokei, typos, diskus, xh, jq, rg, …) as a hard constraint for every new
stream; measure each stream before/after (symbol counts, gate outputs).

### P2.3 CoreVideo CVDisplayLink (slice)

**Status (done, P2.3 slice — real CVDisplayLink)**: new gate
`tests/modern/corevideo/run.sh` → `MODERN_COREVIDEO_PASS` (run_all now 102):
- `swift/CoreVideo/CoreVideoShim.c`: `CVDisplayLinkCreateWithActiveCGDisplays` /
  `CreateWithCGDisplay` / `CreateWithCGDisplays`, `SetOutputCallback`,
  `SetOutputHandler`, `Start` (returns `kCVReturnDisplayLinkCallbacksNotSet`
  -6673 without a callback, `kCVReturnDisplayLinkAlreadyRunning` -6671 when
  already started), `Stop` (`kCVReturnDisplayLinkNotRunning` -6672),
  `IsRunning`, `Retain`/`Release`, `GetCurrentCGDisplay`/`SetCurrentCGDisplay`,
  `GetNominalOutputVideoRefreshPeriod` (CVTime 1/60), `GetOutputVideoLatency`,
  `GetActualOutputVideoRefreshPeriod`, `GetCurrentTime`; a worker thread fires
  the callback every 16 ms with `CVTimeStamp` (80-byte layout verified against
  the SDK header: `flags` @64, `reserved` @72; videoTimeScale 1e9 ns,
  `kCVTimeStampVideoTimeValid|HostTimeValid|VideoRefreshPeriodValid|
  RateScalarValid`), stopped via `pthread_cond_signal`.
- Probe (`tests/modern/corevideo/probe.c`): `create=0 link=1`, `nominal=1`,
  `startNoCb=-6673`, `setcb=0`, `start=0 running=1`, `startAgain=-6671`,
  `stop=0 frames=1 valid=1 period=1 scalar=1 runningAfter=0`,
  `stopAgain=-6672`, `setDisplay=0 cur=2`.
- Build: `bash $HOME/work/build_corevideo.sh` (CoreVideo only, 473 exports);
  copy `swift/CoreVideo/libCoreVideo.dylib` to `tests/tier2/`.
- Gotcha: the callback must be declared with the exact `CVTimeStamp` layout
  (the earlier 112-byte private struct misread `flags`); the thread must use
  `pthread_cond_timedwait` with `CLOCK_REALTIME` and check `stop` after the
  wait (not `while (!stop)` inside the lock, which delays stop by a frame).

### P2.3 CoreAnimation slices: CGContext affine CTM, CALayer transform / mask / hitTest

**Status (done, P2.3 slice — CoreAnimation)**: new gate
`tests/modern/quartzcore/run.sh` → `MODERN_QUARTZCORE_PASS` (run_all 103):
- `swift/CoreGraphics/CGRaster.swift`: `_RState` carries a full affine CTM
  (`a,b,c,d,tx,ty`); `concat`/`translate`/`scale`/`rotate` compose it like
  `CGAffineTransform`; `fill`/`stroke`/`fillEllipse`/`fillRoundedRect`/
  `addRect`/`addEllipse` transform through polygons when the linear part is
  non-identity (identity path keeps the original fast path so the
  `swiftui_vm` goldens are unchanged).
- `swift/CoreGraphics/CoreGraphics.swift`: `saveGState`/`restoreGState` also
  save/restore `alpha`, `lineWidth`, `userSpaceTransform` (stored in a static
  side table keyed by context — **never add stored properties to CGContext**,
  prebuilt Swift clients crash on the changed layout).
- `swift/QuartzCore/QuartzCore.swift`: `CALayer._render` applies `transform`
  about the anchor point (`translate(anchor) · transform · translate(-anchor)`)
  and `mask` by rendering the mask layer offscreen into a `CGImage` and
  clipping (`ctx.clip(to:mask:)`); `mask` is stored in a side table
  (`_dwLayerMask`/`_dwSetLayerMask`) exposed via the extension in
  `QuartzCoreSurfaceP31.swift` (was `fatalError`).
- `swift/QuartzCore/QuartzCoreSurfaceP31.swift`: `hitTest(_:)` returns the
  topmost visible sublayer containing the point (skipping hidden/transparent
  layers), else `self` when the frame contains it.
- `swift/build_ui.sh`: QuartzCore now relinks with `QuartzCoreC.o` (like
  CoreGraphicsC.o), restoring the C symbols `CACurrentMediaTime`,
  `CATransform3D*`, `kCA*` (their loss made Rectangle fail with
  `unresolved symbol _CACurrentMediaTime`).
- Probe (`tests/modern/quartzcore/probe.swift`): `ctm=red=255,0,0
  green=0,255,0 blue=0,0,255 gap=0 restored=true`,
  `scale=in=255,255 edge=0 orig=255,255`,
  `mask=left=255,255 right=0 set=true`, `hit=deep=b mid=a root=true out=true`.
- Gotchas: after any `build_ui.sh` run copy **every** rebuilt module's dylib
  into all `tests/{ui/libs,text/libs,metal/libs,swiftlibs,foundation,tier2}`
  dirs and rebuild the modern probes that link them — a probe built against a
  different class layout crashes in `objc_allocWithZone`/realize_class.
