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
