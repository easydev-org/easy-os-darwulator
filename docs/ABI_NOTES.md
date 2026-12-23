
# darwulator ABI notes

## 1. Mach-O loading and fixups

* x86_64 (`CPU_TYPE_X86_64`, `MH_MAGIC_64`) only.  Fat/universal files are
  sliced to the x86_64 slice (`crates/loader::x86_64_slice`).
* Load commands consumed: `LC_SEGMENT_64` (segments + sections), `LC_MAIN`
  (entryoff relative to `__TEXT` vmaddr), `LC_DYLD_CHAINED_FIXUPS`,
  `LC_DYLD_EXPORTS_TRIE`, `LC_LOAD_DYLIB`, `LC_LOAD_WEAK_DYLIB`,
  `LC_REEXPORT_DYLIB`, `LC_RPATH`, `LC_ID_DYLIB`.
* Chained pointer formats: `DYLD_CHAINED_PTR_64` (2) and
  `DYLD_CHAINED_PTR_64_OFFSET` (6); MULTI page starts supported.
  Bind = bit 63 set: ordinal bits 0..24, addend bits 24..32 (signed 8-bit);
  rebase: target bits 0..36, PTR_64 adds slide, PTR_64_OFFSET adds base+slide.
* Exports trie: regular (kind 0) and re-export (kind 1, ordinal + import name,
  forwarded from the dependency's exports).  Stub-resolver (kind 2) skipped.
* Hardening: segment file ranges, chained-fixups ranges, chained-import
  symbol offsets, unreasonable vmsize / unaligned vmaddr are rejected with an
  error; `load_dylibs`/`load_exec` are wrapped in `catch_unwind` so malformed
  images never panic (`tests/oracle/fuzz.py`).

## 2. Dependency resolution

* Apple framework install names are aliased to our dylibs
  (`framework_alias`): Foundation, AppKit, CoreGraphics, QuartzCore, SwiftUI,
  Metal, Observation -> `lib<Name>.dylib` (in `DARWULATOR_LIBDIRS`).
* Host libs (`libSystem.B.dylib`, `libobjc.A.dylib`, `libc++*`,
  `CoreFoundation.framework`) resolve to the Rust host symbol table.
* Install-name forms: absolute, `@rpath/...`, `@loader_path/...`,
  `@executable_path/...`.  Each image's `LC_RPATH` entries (with
  `@loader_path` expanded relative to that image's directory) are tried before
  inherited loader rpaths, matching dyld's upward rpath chaining.
* Weak dylibs that cannot be found are skipped; their imports bind to 0
  (weak_import).
* Libraries are loaded dependencies-first at bases `0x2_0000_0000 +
  n*0x1_0000_0000`; the main executable keeps its preferred vmaddr (slide 0).
  Initializers run dependencies-first before the main entry; `+load` runs on
  every registered ObjC class before dylib initializers.

## 3. Objective-C runtime (`crates/objc`)

* `objc_msgSend`/`objc_msgSendSuper2` are x86_64 assembly stubs saving
  rdi..r9, looking up the IMP through `dw_objc_lookup`, restoring registers
  and tail-jumping.  Class metadata follows the Apple x86_64 `class_t` /
  `class_ro_t` layout (isa at +0, superclass at +8, cache at +16, vtable at
  +32, data at +32&~7 for class objects; `class_ro_t`: flags at 0, instance
  start/size, name at 0x18, method list at 0x20, ...).
* Swift `@objc` classes are detected by the Swift class-data flag (bit 1 of
  `data`); their `InstanceSize` is at class+0x48.  ObjC-allocated objects
  carry an 8-byte refcount header at object-8; Swift classes are never freed
  by the ObjC release path.
* Exception personality hooks: `NSException` is the ObjC exception type;
  `@try/@catch/@finally/@throw/@rethrow`, `+[NSException raise:format:]`,
  `+load`, categories (`__objc_catlist`), associated objects, dynamic method
  addition (`class_addMethod`/`class_replaceMethod`), `imp_implementationWithBlock`.
* `NSClassFromString` / `NSStringFromClass` are exported (Apple-SDK-built
  ObjC binaries link them directly).
* Debug hooks: `dw_objc_live_count()` / `dw_objc_live_reset()` expose the live
  ObjC allocation table; `DW_OBJC_ZOMBIE=1` enables NSZombie mode (poisoned
  isa 0xdead0b1e, message send prints "message sent to deallocated object
  (zombie): <sel>" and aborts); `DW_OBJC_DEBUG=1` prints lookup diagnostics.
* Swift runtime traps call `dw_assertion_failure(prefix, prefixLen, prefixFlags,
  msg, msgLen, msgFlags, file, fileLen, fileFlags, line, flags)`; it prints
  `Fatal error: <msg>\n  in file <file>:<line>` to stderr before aborting.

## 4. Swift ABI / module compatibility

* Swift classes are compiled with `swiftc -target x86_64-apple-macosx26.0`
  against the macOS 26 stdlib resource dir; Swift metadata is discovered
  through `swift_isaMask`, `$sBOWV` and `swift_allocObject`.
* **Vtable stability**: adding stored properties or new non-final methods to
  an existing class body changes the Swift class vtable/field offsets and
  breaks prebuilt Mach-Os.  New API on existing classes (NSBundle, NSPasteboard,
  NSWindow, ...) goes into `extension` blocks or new files.
* `swift/ObjectiveC/objc.h` deliberately has no `id` typedef and no assoc
  prototypes: introducing them into the Clang module makes the ClangImporter
  reinterpret SwiftShims' `ObjCShims.h` placeholders.  ObjC entry points are
  declared in Swift with `@_silgen_name`.
* `@objc` methods cannot take Swift structs (`String`, `Data`, `URL`); use
  `NSString`/`NSData`/`NSURL` or C bridges.  `Double(String)`/`Float(String)`
  are unavailable in this runtime; parse manually or with `_dwParseDouble`.
* Swift `String` graphemes: `\r\n` is a single `Character`; parse wire text
  (HTTP headers, etc.) at the UTF-8 byte level.

## 5. Public surface gates

* `tests/abi/gen_symbolgraphs.sh` extracts symbol graphs for ObjectiveC,
  Observation, Combine, OSLog, UniformTypeIdentifiers, UserNotifications,
  CoreGraphics, QuartzCore, CoreText, Foundation, AppKit, SwiftUI, Metal;
  `tests/abi/check_abi.py` fails on removed or changed declarations against
  `tests/abi/baseline.json` (`DW_ABI_REGEN=1` rewrites it).
* `tests/oracle/apple_surface.json.gz` records the Apple macOS 26 SDK public
  surface for 9 modules (34,188 symbols);
  `tests/oracle/conformance.py` reports coverage/drifts and gates new drifts
  against `tests/oracle/conformance_baseline.json`.
* `tests/oracle/symleak.py` requires every global export of our dylibs to be
  Apple-style metadata/API (`_$s`, `_OBJC_*`, `_NS*`, `_CF*`, `_CG*`, ...) or a
  documented private bridge (`_dw*`/`dw*`).

## 6. easyos ring-3 ABI

* Guest memory is accessed through per-frame host aliases kept by
  `GuestMem` (each guest Frame is mapped both into the guest VSpace and into
  darwinserver's own VSpace); delegated syscalls are dispatched per thread
  using the fault-message badge (tid) and answered with `reply`.
* `bsdthread_create(func, stack, pthread, flags, pth_unique)` creates a TCB in
  the same VSpace with the same fault endpoint and syscall delegation, so
  threads share memory; `bsdthread_terminate` kills the calling thread.
* `stat`/`stat64` write the 144-byte Darwin `struct stat` (mode at +4, size at
  +96); `gettimeofday` uses the Darwin epoch offset + monotonic `clock_ns`.
