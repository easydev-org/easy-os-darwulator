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
