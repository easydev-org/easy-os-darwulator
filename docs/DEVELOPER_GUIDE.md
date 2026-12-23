
# darwulator developer guide

## 1. What this is

`easy-os-darwulator` is a Rust + Swift reimplementation of the macOS 26
(x86_64) user-space ABI for easyos: a Mach-O loader/dyld, libSystem, the ObjC
runtime, CoreFoundation, Foundation, CoreGraphics/QuartzCore, AppKit, SwiftUI,
Combine/OSLog/UniformTypeIdentifiers/UserNotifications, Metal (software +
Vulkan via lavapipe), and a window server.  No C/ObjC sources of our own; no
reuse of PureDarwin; no Apple closed-source libraries.

Two run backends share the same loader/dyld/runtime:

* **base-linux host runner** (`target/release/darwulator-rt <macho>`): loads
  Mach-O images with host `mmap`, resolves symbols against the Rust libSystem /
  ObjC / CoreFoundation tables and the Swift dylibs in `DARWULATOR_LIBDIRS`.
  Used for host tests and development.
* **easyos ring-3** (`tests/easyos_qemu/`): the launcher starts `imagefs_rs` +
  `linuxserver` over a CUBEIMG1 rootfs image and runs `darwulator-rt` inside a
  real easyos zone under QEMU; the native ring-3 `darwinserver`
  (`tests/easyos_qemu/ring3_darwinserver.rs`) loads a Mach-O into a fresh
  VSpace from Frame caps and implements the Darwin BSD/Mach syscall layer.

## 2. Repository layout

```
crates/loader          Mach-O parser, segment mapper, chained fixups, exports trie
crates/dyld            dependency graph, @rpath/@loader_path/@executable_path, fixups
crates/libsystem       Darwin libc ABI, sockets/HTTP, fs/fb/input shims, window server
crates/objc            objc4 ABI runtime (msgSend, classes, selectors, ARC, exceptions)
crates/corefoundation  CFString/Array/Dictionary/Number/Data/URL/PropertyList/JSON/runloop
crates/rt              darwulator-rt host runner
crates/darwinserver    easyrt Vmm/FsSession backend for dyld
swift/ObjectiveC       minimal ObjC Swift shim (no id/SEL typedefs; see ABI notes)
swift/Foundation       Foundation (Foundation.swift, FoundationP21/P22, vendor/*)
swift/CoreGraphics     CGContext recording + software rasterizer + CGFramebuffer
swift/CoreText         text/font metrics + TTF glyph rasterizer
swift/QuartzCore       layers, animations, CAMetalLayer
swift/AppKit           AppKit (AppKit.swift, AppKitP18, AppKitP21)
swift/SwiftUI          SwiftUI v1/v2 + renderer
swift/Metal            Metal API, software rasterizer, MSL AST, Vulkan bridge
swift/Observation      @Observable / ObservationRegistrar
swift/Combine          Combine subset
swift/OSLog            Logger / OSLogMessage / OSLogStore
swift/UniformTypeIdentifiers  UTType catalog
swift/UserNotifications       in-process notification center
tests/                 host E2E suites, ABI gate, oracle, perf, easyos QEMU suites
docs/                  PLAN.md, FINDINGS.md, COMPATIBILITY.md, DEVELOPER_GUIDE.md, ABI_NOTES.md
```

## 3. Building

All commands run inside the pod (`kubectl -n sandbox exec ehypdev-fork3 -- bash -c '...'`).

```bash
export PATH=/root/work/rust/bin:/root/work/swift-toolchain/usr/bin:$PATH
export CARGO_HOME=/root/work/.cargo

cargo build --release                  # darwulator-rt
bash swift/Foundation/build.sh         # libFoundation.dylib + module
bash swift/build_ui.sh                 # Observation/Combine/OSLog/UTI/UserNotifications/
                                       # CoreGraphics/QuartzCore/AppKit/SwiftUI/Metal
```

After rebuilding a Swift module, copy its dylib (and `.swiftmodule` where
tests compile against it):

```bash
for d in CoreGraphics QuartzCore AppKit SwiftUI Observation Combine OSLog \
         UniformTypeIdentifiers UserNotifications Metal CoreText; do
  cp swift/$d/lib*.dylib tests/ui/libs/ 2>/dev/null
  cp swift/$d/lib*.dylib tests/metal/libs/ 2>/dev/null
done
cp swift/Foundation/libFoundation.dylib tests/foundation/
cp swift/Foundation/Foundation.swiftmodule tests/foundation/
```

## 4. Writing a darwulator app

1. Write Swift using `import Foundation` (+ `CoreGraphics`, `AppKit`,
   `SwiftUI`, `Combine`, `OSLog`, `UniformTypeIdentifiers`,
   `UserNotifications`, `Metal`).
2. Compile against our modules (or the Apple SDK for ABI-built binaries):

```bash
SWIFTC=/root/work/swift-toolchain/usr/bin/swiftc
SDK=/root/work/sdk/MacOSX.sdk
RES=/root/work/swift-osx/usr/lib/swift
LD=/usr/bin/ld64.lld
$SWIFTC -target x86_64-apple-macosx26.0 -sdk $SDK -resource-dir $RES \
  -parse-as-library \
  -I swift/ObjectiveC -I swift/Foundation -I swift/Foundation/include \
  -I swift/CoreGraphics -I swift/QuartzCore -I swift/AppKit -I swift/SwiftUI \
  -I swift/Observation -I swift/Metal -I swift/Combine -I swift/OSLog \
  -I swift/UniformTypeIdentifiers -I swift/UserNotifications \
  -emit-object -o /tmp/app.o app.swift
$LD -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup \
  -o app.macho /tmp/app.o -L $SDK/usr/lib -L $RES/macosx \
  -L swift/Foundation -L swift/ObjectiveC -L swift/CoreGraphics \
  -L swift/QuartzCore -L swift/AppKit -L swift/SwiftUI -L swift/Observation \
  -L swift/Combine -L swift/OSLog -L swift/UniformTypeIdentifiers \
  -L swift/UserNotifications \
  -lFoundation -lObjectiveC -lCoreGraphics -lQuartzCore -lAppKit -lSwiftUI \
  -lObservation -lCombine -lOSLog -lUniformTypeIdentifiers -lUserNotifications \
  -lSystem -lswiftCore
```

3. Run:

```bash
TZ=UTC DARWULATOR_LIBDIRS="tests/swiftlibs:tests/foundation:tests/ui/libs" \
  ./target/release/darwulator-rt app.macho
```

Useful environment variables:

| Variable | Effect |
|---|---|
| `DARWULATOR_LIBDIRS` | colon-separated dylib search dirs (`@rpath` fallback) |
| `DW_FB_PATH`, `DW_FB_W`, `DW_FB_H` | framebuffer target (file or `/dev/fb0`) |
| `DW_OBJC_ZOMBIE=1` | NSZombie mode: deallocated objects report on message send |
| `DW_OBJC_DEBUG=1` | objc lookup diagnostics |
| `DW_P20_NO_VK=1` | disable Vulkan path (easyos has no GPU device) |
| `DW_P22_OFFLINE=1` | deterministic offline process/HTTP/file-wrapper output |
| `DW_ORACLE_REGEN=1` | rewrite oracle golden fixtures / conformance baseline |
| `DW_ABI_REGEN=1` | rewrite the ABI symbol-graph baseline |

## 5. Porting a macOS app

* Rebuild from source against our modules (L1 source portability): the public
  API is intentionally close to Apple's; `tests/oracle/conformance.py` lists
  the known declaration drifts to be aware of (`let` vs `var`, `struct` vs
  `enum`, optionality, raw types, convenience inits).
* Prebuilt Apple-SDK binaries (L2) work through the Apple framework install
  names mapped in `crates/dyld/src/lib.rs::framework_alias`, the ObjC runtime
  and the exported `NS*`/`CF*`/`CG*` symbols; use `tests/abi` and
  `tests/oracle/run_dyld_matrix.sh` as templates.
* Use `@_silgen_name` for private darwulator C bridges (`dw_ws_*`, `dw_fs_*`,
  `dw_net_*`, `dw_proc_run`, `dw_objc_live_count`, ...).
* `.app` bundles are supported through `NSBundle` (`Contents/Info.plist`,
  `Contents/MacOS`, `Contents/Resources`) and `NSWorkspace.bundleInfo(at:)`.

## 6. Tests

```bash
# host (use ulimit -v 4000000 to catch runaway address-space use)
ulimit -v 4000000; bash tests/run_all.sh

# host + easyos QEMU matrix + ring3 + desktop scanout
EASYOS_TESTS=1 EASY_KERNEL=/tmp/kernel_pin EASYRT=/tmp/easyrt_head bash tests/run_all.sh

# individual suites
bash tests/oracle/run.sh          # oracle output/screenshot/conformance/symleak/dyld/fuzz
bash tests/perf/run.sh            # render budgets + robustness hooks
bash tests/foundation/p22/run.sh  # Foundation completeness
bash tests/ui/run_p21.sh          # window server desktop integration
```

easyos QEMU note: the shared kernel tree may be mid-change; pass pinned
`EASY_KERNEL=/tmp/kernel_pin` and `EASYRT=/tmp/easyrt_head` when the default
kernel panics during boot (`root capabilities grant failed`).  Each test's
guest output is compared against the host `run.sh` output byte-for-byte by
`tests/easyos_qemu/matrix.sh`; tests with timing or host-only features
(`perf`, `p22`, `p20`) normalize or use the `DW_*_OFFLINE`/`NO_VK` flags.

## 7. Adding a new framework class

* Add it to an existing `swift/<Module>/*.swift` or a new file in the module
  directory (module builds glob `*.swift`).
* For Foundation: keep `Foundation.swift` class bodies stable when adding to
  existing classes (vtable layout is part of the prebuilt Mach-O ABI) — put
  new members in `extension` blocks or new files.
* Swift `@objc` methods cannot take Swift structs; use `NSString`/`NSNumber`/
  `NSDictionary` wrappers or `@_silgen_name` C bridges for struct parameters.
* `Double(String)`/`Float(String)` are unavailable in this runtime: use
  `_dwParseDouble` / `_dwParseFloat` or manual digit parsing.
* Add the symbol graph module to `tests/abi/gen_symbolgraphs.sh` and
  `tests/oracle/conformance.py` MODULES when adding a new module; regenerate
  baselines with `DW_ABI_REGEN=1 bash tests/abi/run.sh` and
  `DW_ORACLE_REGEN=1 python3 tests/oracle/conformance.py`.

## 8. easyos ring-3 darwinserver

`tests/easyos_qemu/ring3_darwinserver.rs` runs as a native no_std easyos task:
it opens an `FsSession` to `imagefs`, reads the guest Mach-O, maps segments
into a fresh VSpace from Frame caps (keeping a host-side alias of each frame
so the syscall layer can read/write guest memory), creates a TCB with the
fault endpoint + syscall delegation, and answers delegated syscalls
(BSD + Mach traps).  Run it with `bash tests/easyos_qemu/run_ring3.sh`.

## 9. ABI rules (summary; see `docs/ABI_NOTES.md`)

* Class vtable/instance layout must stay stable for prebuilt Mach-Os: never
  add stored properties or new methods to a class body that old test binaries
  were compiled against; use `extension`.
* `swift/ObjectiveC/objc.h` stays minimal: no `id` typedef, no assoc
  prototypes (they make the ClangImporter reinterpret SwiftShims ObjCShims).
* Exports of our dylibs must be Apple-style metadata/API or `_dw*`/`dw*`
  private bridges (`tests/oracle/symleak.py` enforces this).
* The public symbol surface is gated by `tests/abi/check_abi.py` (no removed
  or changed declarations vs `tests/abi/baseline.json`).
