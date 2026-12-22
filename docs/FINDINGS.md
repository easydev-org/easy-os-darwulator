# Findings

* swift-foundation (FoundationEssentials) is 129k lines of pure Swift, Apache-2.0
  with Runtime Library Exception, portable across Darwin/Glibc/WASI/Windows —
  vendored as third_party (values: Data/URL/Date/JSON/Plist/AttributedString...).
* swift-corelibs-foundation `Sources/CoreFoundation` is 86k lines of C with blocks,
  dispatch and Mach ports, and has no CFNotificationCenter — CoreFoundation and
  libdispatch are rewritten in Rust (C ABI exported).
* swift-corelibs-foundation `Sources/Foundation` NS* classes are plain Swift (no
  ObjC metadata) — the NS* layer is rewritten in Swift with `@objc` over our
  Rust ObjC runtime, porting logic from swift-corelibs-foundation.
* Swift 6.3.3 Linux toolchain can emit x86_64 Mach-O objects against the macOS
  stdlib from swift-6.3.3-RELEASE-osx.pkg; linking with llvm `ld64.lld`.

## Phase 0 results (2026-12-22)

### Toolchain
* Host: Linux swift.org 6.3.3 (`swift-toolchain/usr/bin/swiftc`).
* Darwin stdlib/modules: `swift-6.3.3-RELEASE-osx.pkg` payload `usr/lib/swift/macosx/`
  (use with `-resource-dir`). SDK is a stub `MacOSX.sdk` (only `SDKSettings.json` warning).
* Link: Linux `ld64.lld` (LLVM 21) with `-arch x86_64 -platform_version macos 26.0 26.0
  -undefined dynamic_lookup -L <sdk>/usr/lib -lSystem -L <macosx stdlib> -lswiftCore`.
  The swift.org tarball's own `lld`/`ld64.lld` shim is broken on Ubuntu 26.04
  (ld64.lld -> lld -> shell script loop); use system `ld64.lld`.
* A `-parse-stdlib -nostdimport` Swift file with `@_cdecl("main")` emits `_main`
  that calls `_dw_main` (a stub returning 0); `@_cdecl("dw_main")` is the real
  entry and must be called from `_main` in the loader or the guest must use a
  custom entry. We currently call `LC_MAIN` (`_main`), which calls `dw_main`.

### Mach-O facts observed
* `LC_DYLD_CHAINED_FIXUPS` segment info: `struct dyld_chained_starts_in_segment`
  is `{ size u32, page_size u16, pointer_format u16, segment_offset u64,
  max_valid_pointer u32, page_count u16, page_start[] u16 }` — `page_count` is at
  offset 20, `page_start[]` at 22; `seg_offset[]` entries are relative to the
  start of `dyld_chained_starts_in_image` (starts_offset), and `segment_offset`
  is relative to the image base (slide).
* Chained pointer format 2 (`DYLD_CHAINED_PTR_64`): bind if bit 63 set
  (ordinal bits 0..24, addend bits 24..32), else rebase target bits 0..36.
* `LC_MAIN.entryoff` is relative to `__TEXT` vmaddr.
* The `__stubs` entries are `jmp *got(%rip)`; the GOT is fixed up by the chained
  fixups, so binding imports correctly is all that is needed.

### Swift runtime dependencies (from libswiftCore.dylib, 227 undefined symbols)
The real `libswiftCore.dylib` needs ObjC runtime (`_objc_msgSend`, `_objc_retain`,
`_objc_alloc_init`, `_objc_autoreleasePoolPush`, `__objc_empty_cache`,
`__objc_realizeClassFromSwift`, ...), Mach (`_mach_task_self_`, `_mach_port_deallocate`,
`_mach_thread_self`, `_thread_info`, `_task_threads`), libc (stdio/math/pthread/
malloc), dispatch (`_dispatch_once_f`), and `__Block_copy`/`__Block_release`.
The ObjC runtime and libdispatch must come before the real stdlib can load;
until then `-parse-stdlib` Swift with only our own symbols runs.

### `@objc` classes
Swift 6.3 requires `import Foundation` (module) and an `NSObject` base class to
declare `@objc` classes; our Phase 1 needs a Rust-defined `NSObject` root class
(ObjC ABI) plus a generated `Foundation` module shim so `@objc` classes compile.

## ObjC runtime (Phase 0)

* Swift `@objc` class metadata (x86_64): `class_t` = `{isa, superclass, cache,
  vtable, data}`; `data & ~7` is `class_ro_t` `{flags, instanceStart,
  instanceSize, reserved, ivarLayout, name, baseMethods, baseProtocols, ivars,
  weakIvarLayout, baseProperties}`. `method_list_t = {entsize_flags u32, count
  u32}` immediately followed by contiguous 24-byte `{name, types, imp}` entries
  (the list must be one contiguous object — do not split header and entries).
* `isa`/`superclass`/`data` carry Swift flag bits in the low 3 bits (0x2 on the
  class `data` pointer); mask with `& !7` before dereferencing.
* `swift_isaMask` = `0x00007ffffffffff8` on x86_64 macOS. `$sBOWV` is the Swift
  value witness table for `Builtin.UnknownObject` (size 8, non-POD/non-inline).
* `@objc` Swift classes dispatch through `objc_msgSend` (GOT/`__objc_selrefs`;
  selector = C-string pointer from `__objc_methname`). `super.init()` uses
  `objc_msgSendSuper2` with `struct objc_super { receiver, current_class }`.
* Allocation: `objc_allocWithZone` reads InstanceSize at Swift class + 0x48 when
  `data & 2 != 0`, else `class_ro_t.instanceSize`; we store the refcount in an
  8-byte header before the object (object pointer = block + 8).
* x86_64 `objc_msgSend` asm must keep 16-byte stack alignment at the `call`
  (entry rsp%16==8, six pushes + `sub rsp,8`).
* Compiling `@objc` Swift requires a `Foundation` module; Phase 0 uses a 25-line
  `NSObject.h` (`__attribute__((objc_root_class))`) + modulemap shim so Swift
  emits the ObjC metadata. The real runtime supplies `NSObject`/its metaclass
  via `_OBJC_CLASS_$_NSObject` / `_OBJC_METACLASS_$_NSObject`.
* Result: `tests/hello/run_objc.sh` runs `objc.swift.macho`; `MyThing().ping()`
  dispatches through `objc_msgSend` and prints `dw_report=7` → `PHASE0_OBJC_PASS`.

## Loading the real libswiftCore.dylib (Phase 0, 2026-12-22)

* The macOS stdlib dylibs in swift-6.3.3-RELEASE-osx.pkg are **universal**
  (`0xcafebabe`) with an x86_64 slice at `cpu=0x01000007`; loader now slices
  fat binaries (`x86_64_slice`).
* Dynamic fixups for dylibs use `DYLD_CHAINED_PTR_64_OFFSET` (format 6): rebase
  targets are offsets from the image base; we load each dylib at a distinct
  4 GiB-aligned base (`__TEXT` vmaddr 0) and add `base + slide`. Bind addends
  are the 8-bit signed field bits 24..32.
* Exports: `LC_DYLD_EXPORTS_TRIE` is a ULEB128 trie (child count + edges),
  regular exports give `address = offset_from_base`; needed to resolve
  cross-dylib Swift symbols (`libswiftCore` -> `libswiftSwiftOnoneSupport` ->
  `libswiftCore`).
* Initializers: `__TEXT,__init_offsets` is an array of u32 offsets from
  `__TEXT` to `void(void)` constructors; run after fixups in dependency order
  (libswiftCore has 5, including `_swift_initRuntimePath`).
* Symbols libswiftCore needs: ObjC (~55, extended `class_*`/`object_*`/weak/
  associated/sync stubs added), libc/stdio/strings/math/pthread-TLS/Mach
  port stubs (~148), libc++ (~20: `std::__1::basic_string` append/assign/
  insert/push_back/operator+, `to_string`, `__next_prime`,
  `thread::hardware_concurrency`, cxa guard/demangle, new/delete), blocks
  (`__Block_copy/__Block_release`), C++/compiler builtins (`__udivti3`,
  `__gxx_personality_v0`), `_dispatch_once_f`, `dladdr` (needs a registry of
  loaded images; `_swift_initRuntimePath` calls it and aborts otherwise),
  `_environ` (must point at a valid NULL-terminated envp array, not NULL).
* C variadic printf/scanf (`fprintf`, `snprintf`, `asprintf`, `sscanf`) are
  implemented with an x86_64 SysV `va_list` prologue in `global_asm!` and
  formatted through host glibc `vsnprintf`; Rust can't define C-variadic fns on
  stable.
* libc++ `std::string` ABI shim assumes the libc++ v1 layout
  `{cap_and_flags, size, data}` with the short-string bit in the first byte; the
  shims only cover crash-path/demangler formatting in libswiftCore.
* Result: `tests/hello/run_print.sh` runs `print("hello swift stdlib")` from
  `tests/hello/print.swift.macho` on the real `libswiftCore.dylib` ->
  `PHASE0_SWIFTLIB_PASS`.

## dyld crate + @objc protocols (Phase 0, 2026-12-22)

* `@objc protocol` + `NSObject` subclasses on the real `libswiftCore.dylib`
  run: `MyProto` / `MyImpl` dispatch and `@objc` methods with multiple integer
  arguments (`add(20, 22) == 42`) work (selector = C string, `objc_msgSend`
  integer-arg trampoline).
* The Swift runtime discovers type metadata via `_objc_addLoadImageFunc`
  callbacks (invoked for every registered image) and `getsectiondata`; without
  them generic type instantiation (`__swift_instantiateConcreteTypeFromMangledName`
  -> `swift_getTypeByMangledNameInContext2`) returns null even though libswiftCore
  already contains the conformances.
* Swift runtime caches use `pthread_getspecific`/`pthread_setspecific` with
  keys up to 0x64+; the TLS key table is 512 entries.
* Dynamic linking is now in `crates/dyld` behind `dyld::Host` so the same graph
  loader/fixup engine runs on the easyos `darwinserver` (frames + vspace maps)
  without duplicating code.

## Phase 1 CoreFoundation + ObjC dispatch (2026-12-22)

* CoreFoundation objects are Rust boxes with a common `{type_id, refcount}`
  header; CFString keeps UTF-8 bytes plus a NUL-terminated C buffer so
  `CFStringGetCStringPtr` returns a stable pointer. Strings are compared and
  hashed by content.
* `CFNumberCreate` kind 6/16 must store `f64::to_bits()`, not a numeric cast to
  u64 (otherwise 1.5 round-trips as bits=1).
* CFString formatting uses Darwin's `CFStringCreateWithFormatAndArguments` /
  `CFStringAppendFormatAndArguments` (`va_list` ABI) driven from Swift via
  `withVaList([..] as [CVarArg])`; Swift marks direct C variadic functions
  unavailable.
* ObjC class names live in `__objc_classlist` entries; the runner registers each
  class's `class_ro_t.name` to `dw_objc_register_class` for every image so
  `objc_getClass`/`class_getName`/`class_getSuperclass` work across images.
  Swift `@objc` classes keep InstanceSize at class+0x48 only once the runtime has
  instantiated metadata; fall back to `class_ro_t.instance_size` when it is 0.
* Selectors are C strings in this runtime; `dw_objc_msg0/msg1` dispatch by
  selector-name string for tests/bridges and also work on classes whose methods
  are pure ObjC (no Swift runtime dependency).
* `CFPropertyList` XML parse/serialize supports dict/array/string/integer/real/
  true/false/data and round-trips through CFEqual; multi-line Swift string
  literals pull in `libswift_StringProcessing.dylib` (+ `libswift_RegexParser`),
  which our dyld host loads from `tests/swiftlibs`.
