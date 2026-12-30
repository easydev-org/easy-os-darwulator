# easy-os-darwulator

Darwin (macOS x86_64, macOS 26 / Darwin 25) compatibility layer for easyos zones:
a Rust + Swift reimplementation of the Darwin user-space ABI (Mach-O loader/dyld,
libSystem, ObjC runtime, CoreFoundation, Foundation, AppKit, SwiftUI, Metal with a
Metal→Vulkan translator).

* **Scope**: `x86_64-apple-macosx26.x` only (no Apple silicon / arm64).
* **No C/ObjC sources of our own**: system/runtime/graphics layers are Rust;
  Darwin API surfaces (NS*, AppKit, SwiftUI, Metal ObjC classes) are Swift using
  `@objc`; C ABI symbols are exported from Rust and headers are generated.
* **No reuse of PureDarwin**: PureDarwin is used only as a read-only reference.
  Upstream Swift toolchain/runtime (swiftlang, Apache-2.0) and LLVM/SPIR-V/Vulkan
  tooling are build dependencies.
* **Backends**: `base-linux` is used only for host-level library development and
  non-easyos unit tests. **All easyos verification runs in a real easyos VM
  under QEMU** (`tests/easyos_qemu/run.sh`): the microkernel loads a launcher
  which starts `imagefs_rs` + `linuxserver` over a CUBEIMG1 rootfs image, and
  the darwulator Mach-O/Foundation test executes inside the easyos zone.

## Layout

```
crates/loader      Mach-O parser, segment mapper, chained-fixup rebaser, dyld-style binding
crates/dyld        minimal dynamic linker: dylib dependency graph, fixups, initializers
                   (platform services behind the `dyld::Host` trait: base-linux mmap
                   host now; easyos `VSPACE_MAP`/`FRAME_MAP` host in `darwinserver`)
crates/libsystem   Darwin libc ABI on top of a PlatformBackend (write/mmap/pthread/...)
crates/objc        objc4 ABI runtime (objc_msgSend, classes, selectors, ARC)
crates/corefoundation  Rust CoreFoundation (CFString/Array/Dictionary/Number/Data/URL/PropertyList, CFRunLoop, CFNotificationCenter)
crates/rt          base-linux runner: dyld::LinuxHost + Rust libSystem/objc/CF tables
swift/             Swift modules (NS*/AppKit/SwiftUI/Metal ObjC surfaces)
tests/hello        Phase 0/1: Swift + @objc + real libswiftCore + CoreFoundation tests
tests/abi          ABI contract checks against Apple SDK metadata
tools/sdkgen       generates our MacOSX.sdk (headers/modulemaps/tbd) from Rust exports
docs/              MODERN_PLAN.md (P0-P3 priority plan), ROADMAP_MACOS_APPS.md (P27.3-P28), PLAN.md, COMPATIBILITY, ABI_NOTES, FINDINGS
```

## Status

Phase 0 in progress: a Swift-compiled `x86_64-apple-macosx26.0` Mach-O `hello`
(LC_MAIN, chained fixups, LC_LOAD_DYLIB) runs under `crates/loader` + a minimal
Rust libSystem on Linux.

## Phase 0 status (2026-12-22)

`tests/hello/run.sh` → `PHASE0_PASS`: a Swift-compiled `x86_64-apple-macosx26.0`
Mach-O (`hello.swift.macho`, built with `swiftc -parse-as-library -parse-stdlib
-nostdimport`, linked with `ld64.lld`) runs under `crates/loader` (Mach-O parse,
segment mapping, `LC_DYLD_CHAINED_FIXUPS` rebase/bind, `LC_MAIN`) with our Rust
`crates/libsystem` exporting the `dw_print_hello` symbol.

### ObjC runtime milestone (2026-12-22)

`tests/hello/run_objc.sh` → `PHASE0_OBJC_PASS`: a Swift `@objc class MyThing:
NSObject` Mach-O (compiled against a minimal Foundation/NSObject shim) runs on
`crates/objc`, a Rust objc4 ABI runtime: `objc_msgSend`/`objc_msgSendSuper2`
(x86_64 asm), class/method lookup over Swift/ObjC metadata, `NSObject` root
class + metaclass, `objc_allocWithZone`/`objc_retain`/`objc_release`, refcount
header, `swift_isaMask`, `$sBOWV`, and assertion stubs. `MyThing().ping()`
returns 7 via ObjC dispatch.

### Real Swift stdlib milestone (2026-12-22)

`tests/hello/run_print.sh` -> `PHASE0_SWIFTLIB_PASS`: `print("hello swift stdlib")`
runs against the real Apple `libswiftCore.dylib` + `libswiftSwiftOnoneSupport.dylib`
(x86_64 slices, universal-binary slicing, `LC_DYLD_EXPORTS_TRIE`, dylib
dependency loading, `__init_offsets` initializers), with Rust libSystem covering
libc/stdio (asm va_list printf family), libc++ string shims, pthread TLS, Mach
port stubs, blocks and `dladdr` (image registry), plus the extended objc4 API.

### dyld crate (2026-12-22)

The runner's dynamic-linking logic moved into `crates/dyld` behind a
`dyld::Host` trait (`map`/`protect`/`copy`/`resolve_host`/`read_file`/
`is_host_lib`/`find_lib`). `LinuxHost` (mmap) is the base-linux implementation;
`darwinserver` will provide an easyrt-backed implementation mapping guest
segments with `UNTYPED_RETYPE(Frame)` + `VSPACE_MAP`. All five Phase 0 tests
still pass (`PHASE0_PASS`, `PHASE0_OBJC_PASS`, `PHASE0_SWIFTLIB_PASS`,
`PHASE0_RICH_PASS`, `PHASE0_OBJC2_PASS`).

### Phase 1 CoreFoundation + ObjC runtime (2026-12-22)

* `crates/corefoundation` (Rust, C ABI): CFString (UTF-8 store + C-string cache,
  mutable/append/format va_list), CFArray, CFDictionary (pointer + string keys),
  CFNumber, CFBoolean, CFNull, CFData, CFURL, CFPropertyList XML parse/serialize,
  CFRunLoop timers/sources, CFAbsoluteTime/CFDate, CFNotificationCenter local
  delivery, CFEqual/CFHash/CFShow.
* `crates/objc`: class registry fed from evevery loaded image's
  `__objc_classlist` (`objc_getClass`, `class_getName/Superclass/InstanceSize`,
  `dw_objc_msg0/msg1` selector-name dispatch), Swift class InstanceSize fallback.
* Tests: `run_cf`, `run_cf2`, `run_cf3`, `run_cf4`, `run_fmt`, `run_plist`,
  `run_objcmap`, `run_objcdispatch` all pass on the real libswiftCore.

### Phase 1 Foundation start (2026-12-22)

`tests/foundation/run.sh` -> `PHASE1_FOUNDATION_PASS`: a Swift `@objc` class
(`DNString: NSObject`) in `libDarwulatorFoundation.dylib` wraps the Rust
CoreFoundation CFString; an app Mach-O imports the module via its `.swiftmodule`
and calls `length` through the ObjC runtime. `tests/run_all.sh` runs every
Phase 0/1 E2E test (16 tests).

This closes the Phase 0 -> Phase 1 milestone: the full chain
Swift source -> x86_64 Mach-O -> Rust loader/dyld (dylib graph, fixups,
initializers) -> Rust libSystem (libc/stdio/pthread TLS/dladdr) -> Rust objc4
runtime (class metadata, msgSend, ARC, class registry) -> Rust CoreFoundation
(CFString/Array/Dictionary/Number/Data/URL/PropertyList/RunLoop/Notification)
-> Swift `@objc` Foundation surface, all on real Apple `libswiftCore.dylib`.

### Phase 1 Foundation surface (2026-12-22)

`tests/foundation/` provides `libDarwulatorFoundation.dylib` (Swift `@objc`):
`DNString`, `DNNumber` (int64/double), `DNArray`, `DNDictionary`, `DNData` —
all `NSObject` subclasses backed by Rust CoreFoundation objects, callable from
Swift API and via the ObjC runtime (`dw_objc_msg0`, `objc_getClass`).

### Foundation module location (2026-12-22)

* `swift/Foundation/Foundation.swift` is the canonical source of the Swift
  `@objc` Foundation surface (`NSString`, `NSNumber`, `NSArray`, `NSDictionary`,
  `NSData`, `NSURL`, `NSFileManager`, `NSDate`, `NSProcessInfo`,
  `NSJSONSerialization`, `NSNull`, `NSValue`, `NSError`, `NSNotificationCenter`,
  `NSRunLoop`, `NSTimer`, `NSUserDefaults`, `NSFileHandle`, `NSDateFormatter`).
* `swift/Foundation/build.sh` rebuilds `libFoundation.dylib` + `Foundation.swiftmodule`.
* `tests/foundation/` holds the compiled artifacts + the E2E test app; the two
  copies are kept in sync (tests/foundation is the one run by `tests/run_all.sh`).
* `crates/objc` now also processes `__objc_catlist` (categories compiled from
  Swift extensions) so ObjC dispatch finds category methods.

### Foundation capability update (2026-12-22)

* **Codable**: `JSONEncoder` / `JSONDecoder` implemented in `swift/Foundation/Foundation.swift`
  over the Rust CF JSON codec (encode/decode structs, nested objects, optionals,
  arrays, Int/Double/Float/Bool/String, prettyPrinted/sortedKeys formatting,
  error on invalid JSON). Test: `tests/foundation/codable/run.sh` ->
  `PHASE1_CODABLE_PASS`.
* **NSError**: `userInfo`, `localizedDescription`, `localizedFailureReason`,
  `errorWithDomain`; **NSFileManager**: `copyItem`, `moveItem`, `fileSize`,
  `modificationDate`, `fileAttributes` (Rust fs shims `dw_fs_copy/move/mtime/mode`).
* **NSStream / NSInputStream / NSOutputStream** (memory + file-backed) and
  swift-foundation style value types: `URLComponents`, `Calendar`,
  `TimeZone`, `Locale`, `Date.FormatStyle`, `ISO8601DateFormatter`
  (Rust civil-time shims `dw_time_components`/`dw_epoch_from_civil`).
  Test: `tests/foundation/values/run.sh` -> `PHASE1_VALUES_PASS`.
* `tests/run_all.sh`: 18 tests (16 + codable + values).

### Foundation update 2 (2026-12-22)

* **Real Foundation module interface**: `swift/Foundation/include/Foundation/{Foundation,NSObject}.h`
  + umbrella `module.modulemap` (`module Foundation { umbrella header ... }`); the
  `DarwulatorObjC.h` prototype shim was removed and `Foundation.swift` now does
  `@_exported import Foundation`.  `swift/Foundation/build.sh` builds both the
  `ObjectiveC` and `Foundation` modules.
* **ObjCBool bridge** (`swift/ObjectiveC`): `ObjCBool` struct + `_convertBoolToObjCBool` /
  `_convertObjCBoolToBool`, so `@objc` methods can take/return Swift `Bool`
  (`tests/foundation/objcbridge`).
* **NSNotification / NSNotificationCenter**: object API (`NSNotification(name:object:userInfo:)`)
  + `addObserver(_:selector:name:object:)`, `removeObserver`, `postNotificationName`/
  `postNotification`, and block-based `addObserverForName(_:object:queue:usingBlock:)`
  with `NSOperationQueue.mainQueue()` (`tests/foundation/notify`, `notifyblock`).
* **Block ABI** (`crates/libsystem/src/libc_extra.rs`): `__NSConcreteStackBlock`/
  `GlobalBlock`/`MallocBlock` symbols, `__Block_copy` heap-copies stack blocks and
  runs descriptor copy/dispose helpers, `__Block_release` drops heap refcounts.
* **FsSession** (`crates/libsystem/src/fs_session.rs`): file-system backend trait;
  `HostFs` (base-linux host fs) is the default, an easyos FsSession backend can be
  installed via `fs_session::install`; all `dw_fs_*` shims route through it
  (`tests/foundation/fssession` installs an in-memory session to prove routing).
* `tests/run_all.sh`: 22 tests.

### darwinserver backend (2026-12-22)

* New crate `crates/darwinserver` (binary `darwinserver`) is the easyos backend:
  * `crates/darwinserver/src/vmm.rs`: `EasyrtVmm` maps Mach-O segments through
    easyrt VSpace/Frame primitives (`frame_create` / `vspace_create` /
    `vspace_map_rights` / `vspace_protect`), written against an `EasyrtSys`
    trait. On base-linux `SimEasyrtSys` models easyrt's backing-memfd frame
    store (4 KiB frames mapped with `MAP_SHARED|MAP_FIXED`); on easyos the same
    Vmm drives easyrt's real syscalls.
  * `crates/darwinserver/src/fsproto.rs`: easyos `FsSession` wire-protocol
    client (`SOP_SIZE`/`SOP_READ`/`SOP_STAT`/`SOP_READDIR`, reply envelope
    bit63=err / bit62=dir, `SESS_HDR`=256 buffer layout) implementing the
    Foundation `FsSession` trait; `InProcImageServer` serves a CUBEIMG1 image
    with the exact imagefs_rs protocol for base-linux tests.
  * `darwinserver --selftest <image> <macho>` runs both: FsSession client
    against the image + dyld (load_dylibs/load_exec/fixups/initializers)
    through `EasyrtVmm`; prints `PHASE1_DARWINSERVER_PASS`.
* `crates/dyld` now has a `Vmm` trait + `VmmHost` (a `Host` whose memory ops go
  through a pluggable Vmm) so the same loader runs over host mmap or easyrt.
* `crates/libsystem`: `fs_session` and `fs_shims` are public; `ImageFs` gained
  `stat`/`kind_of` used by the protocol server.
* `tests/run_all.sh`: 28 tests.

* `darwinserver --fs-image <CUBEIMG1> <macho>` installs the easyos FsSession
  wire-protocol client as the Foundation fs backend and runs a normal Mach-O
  app under it: `tests/foundation/darwinserver/app/run.sh` runs the Swift
  Foundation app (NSFileManager/NSString/NSData/NSJSONSerialization) against
  the image through the protocol client -> `PHASE1_DARWINSERVER_APP_PASS`.

* **NSOperationQueue** now queues `addOperation(_:)` blocks (`runPending` /
  `waitUntilAllOperationsAreFinished` drain FIFO, `setSuspended`, `setName`,
  `operationCount`). **NSError** gained `localizedRecoverySuggestion`,
  `helpAnchor`, `underlyingError` (NSUnderlyingErrorDomain/Code). **NSFileManager**
  gained the error-out variants (`removeItemAtPath:error:`,
  `createDirectoryAtPath:withIntermediateDirectories:attributes:error:`,
  `copyItemAtPath:toPath:error:`, `moveItemAtPath:toPath:error:`,
  `contentsOfDirectoryAtPath:error:`) filling `NSError**` with
  `NSCocoaErrorDomain` codes (4 no-such-file, 516 file-exists, 513 no-permission,
  256 read-unknown). Test: `tests/foundation/ops/run.sh` -> `PHASE1_OPS_PASS`.
* `tests/run_all.sh`: 31 tests.

* **NSPredicate / NSCompoundPredicate**: format parser + evaluator (comparisons,
  AND/OR/NOT, BETWEEN, IN, CONTAINS, BEGINSWITH, ENDSWITH, LIKE, MATCHES,
  `[c]` case-insensitive options, `%@` argument substitution, count/length/
  lowercase/uppercase/abs/floor/ceiling/now functions, TRUEPREDICATE/
  FALSEPREDICATE, and/or/not compound predicates). **NSOperation /
  NSBlockOperation** (start/main/cancel/isFinished/setCompletionBlock,
  addExecutionBlock) integrated with `NSOperationQueue.addOperation`. **NSLocale**
  ObjC wrapper (localeIdentifier/languageCode/regionCode/objectForKey).
  **NSNumberFormatter** localized: per-locale grouping/decimal separators
  (en/de/fr/ja/zh), decimal/currency/percent styles, currency code/symbol,
  min/max fraction digits, numberFromString parsing. Test:
  `tests/foundation/predicate/run.sh` -> `PHASE1_PREDICATE_PASS`.
* `tests/run_all.sh`: 32 tests.

* **NSDateFormatter** style-based formatting (`setDateStyle`/`setTimeStyle`
  short/medium/long/full per locale, used when no explicit dateFormat is set) and
  `dateFormatFromTemplate(_:options:locale:)`. **NSFileManager** Swift URL
  error-out variants (remove/createDirectory/copy/move/contentsOfDirectory with
  URL + NSError**). **NSIndexSet / NSMutableIndexSet** (with, firstIndex,
  lastIndex, containsIndex, indexAt, indexGreaterThanOrEqualToIndex,
  indexLessThanOrEqualToIndex, enumerateIndexes, addIndexes/removeIndexes/
  addIndexesInRange/removeIndexesInRange/shiftIndexesStartingAtIndex,
  isEqualToIndexSet). **NSAttributedString / NSMutableAttributedString**
  (string/length/attributesAtIndex/attribute/rangeOfString, appendAttributedString,
  addAttribute/setAttributes, replaceCharacters). Test:
  `tests/foundation/style/run.sh` -> `PHASE1_STYLE_PASS`.
* `tests/run_all.sh`: 33 tests.

* **Real easyrt backend (default)**: `crates/easyrt` vendors easyrt (with a
  `freestanding` feature so it links into std binaries; `easyrt::linux` is the
  base-linux backend). `darwinserver` now runs on:
  * `vmm::RealEasyrtSys` — real `easyrt::frame_create` / `vspace_create` /
    `vspace_map_rights` / `vspace_protect` per Mach-O page (no more Sim model
    on the default path);
  * `fsproto::EasyrtFsTransport` — a real easyrt per-client fs session
    (`create_endpoint` + `ClientSession::open` + `SharedBuffer` RPC) talking to
    `easyrt::serve_server_session` serving a CUBEIMG1 image with the imagefs_rs
    protocol (`--selftest`, `--selftest-easyrt`, `--fs-image <img> <macho>`).
  Verified: `PHASE1_DARWINSERVER_PASS` (fsclient via easyrt RPC + dyld through
  RealEasyrtSys) and `PHASE1_DARWINSERVER_APP_PASS` (Foundation app over the
  easyrt fs session).

* **NSOrderedSet / NSMutableOrderedSet** (orderedSetWithArray/Objects, count,
  objectAtIndex, containsObject, indexOfObject, first/lastObject, array, set,
  isEqualToOrderedSet; add/remove/insert/replace/exchange/sortUsingComparator).
* **NSByteCountFormatter** (file=1000/memory=1024 count styles, byte/unit
  pluralization, 1-decimal under 10, includesUnit/includesCount/
  includesActualByteCount, class helpers). **NSDateComponentsFormatter**
  (positional/abbreviated/short/full/spellOut unit styles, allowedUnits bitmask,
  maximumUnitCount, stringFromTimeInterval/stringFromDateComponents/
  stringFromDate:to:, approximation/time-remaining phrases).
* **NSError** fuller userInfo: real NSError under `NSUnderlyingErrorKey`
  (`underlyingError` prefers it, falls back to domain/code keys),
  `userInfoValue:`, `recoveryAttempter`, `descriptionString`; `NSDictionary`
  now stores non-CF NSObjects (NSError/NSPredicate/...) in `extras` with
  `allKeys`/`count`/`objectForKey` covering both.
* Removed the residual `SimEasyrtSys` and `InProcImageServer` code: the
  darwinserver default path is `RealEasyrtSys` + `EasyrtFsTransport` only.
  Test: `tests/foundation/objects/run.sh` -> `PHASE1_OBJECTS_PASS`.
* `tests/run_all.sh`: 34 tests.

* **NSRegularExpression / NSTextCheckingResult / NSNotificationQueue**:
  a self-contained backtracking regex engine (classes `[..]`/`[^..]`, escapes
  `\d\w\s`, anchors `^$`, capturing/non-capturing groups, alternation,
  quantifiers `* + ? {n} {n,} {n,m}` plus lazy forms), `matches`/
  `firstMatch`/`numberOfMatches`/`replacementString` (`$1` templates)/
  `stringByReplacingMatches`/`escapedPattern`/`initWithPattern:options:error:`;
  `NSNotificationQueue` (`enqueueNotification` with coalescing mask,
  `dequeueNotifications`, `postNow`, `postOne`, `defaultQueue`).
  Test: `tests/foundation/regex/run.sh` -> `PHASE1_REGEX_PASS`.
* **Guest task entry + fault-endpoint dispatch** (`darwinserver
  --selftest-guest`): `spawn_guest` / `recv_fault` / `guest_regs` /
  `set_guest_regs` / `resume_guest` / `dispatch_guest_faults` over easyrt's
  `create_task_in_vspace`, `set_fault_endpoint`, `set_delegate`,
  `read_regs`/`write_regs`/`reply`; maps a guest stub page, spawns a task,
  receives the delegated kind-3 Call with the guest tid as badge, edits its
  TCB registers and resumes it. Test: `tests/foundation/guest/run.sh` ->
  `PHASE1_GUEST_PASS`.
* **objc runtime refcount/alloc fixes for Swift `@objc` classes**: objects
  allocated by `objc_allocWithZone` are tracked (`alloc_table`) so
  `objc_retain`/`objc_release` only touch our -8 header on objects we
  allocated (never Swift runtime objects); Swift `@objc` class instances keep
  their allocation alive on final ObjC release to avoid racing the Swift
  runtime's own refcounting (fixes `NSTextCheckingResult` use-after-free and
  heap corruption); `dw_objc_isKindOf` class-name walk replaces unreliable
  Swift `as?` dynamic casts on `@objc` classes in Foundation.
* `tests/run_all.sh`: 36 tests.

* **NSKeyedArchiver / NSKeyedUnarchiver + NSPropertyListSerialization**
  (Apple-compatible `$version`/`$archiver`/`$top`/`$objects` keyed-archive plist;
  supports NSString/NSNumber/NSData/NSDate/NSURL/NSArray/NSDictionary/NSSet/
  NSOrderedSet, cyclic graphs via object-identity UIDs, class entries
  `$classname`/`$classes`, `CF$UID` references). **NSURLRequest /
  NSMutableURLRequest / NSURLResponse / NSHTTPURLResponse / NSURLSession** with
  synchronous file-backed `NSURLSessionDataTask` (status 200 + body or
  NSCocoaErrorDomain 260 error) and block completion handlers.
  **NSFileCoordinator** reading/writing accessors. Test:
  `tests/foundation/archives/run.sh` -> `PHASE1_ARCHIVES_PASS` (also exercises
  NSKeyedArchiver/NSPropertyListSerialization roundtrips, manual
  encodeObject:forKey:, NSFileCoordinator).
* `NSObject.className()` / `isKindOfClassNamed:` and `dw_objc_className` /
  `dw_objc_isKindOf` helpers; `dwAs` kind-checked cast helper for @objc classes;
  `wrapCF` returns CF-backed NSArray/NSDictionary/NSData wrappers directly
  (preserves object identity so cyclic graphs terminate).
* `tests/run_all.sh`: 37 tests.

* **NSString utilities** (`uppercaseString`/`lowercaseString`/`hasPrefix`/
  `hasSuffix`/`substring`/`substringWithRange`/`componentsSeparatedByString`/
  `replacingOccurrences`/`stringByAppendingString`/`stringByAppendingPathComponent`/
  `characterAtIndex`/`integerValue`/`isEqualToString`/`rangeOfString`) and
  **NSNumber** (`stringValue`, `compare:`, `isEqualToNumber:`),
  **NSDecimalNumber** (add/subtract/multiply/divide, compare, rounding,
  `NaN`/`Infinity`), **NSEnumerator** (`objectEnumerator`,
  `reverseObjectEnumerator`, `keyEnumerator`, `nextObject`),
  **NSSortDescriptor** + `sortedArrayUsingDescriptors`,
  `sortedArrayUsingComparator`, `filteredArrayUsingPredicate`. Test:
  `tests/foundation/collections/run.sh` -> `PHASE1_COLLECTIONS_PASS`.
* `tests/run_all.sh`: 38 tests.

* **NSAttributedString attribute APIs**: `init(string:attributes:)`, run-list
  model with `addAttribute`/`addAttributes`/`setAttributes`/`removeAttribute`
  (splitting/merging runs, gap filling), `attributes(at:effectiveRange:)` and
  `attribute(_:at:effectiveRange:)`, `insertAttributedString`,
  `deleteCharacters`, attribute-shifting `replaceCharacters`, `runs`.
* **NSURL/URL relative + standardized resolution**: CFURL standardized URL
  (collapsing `.`/`..`, duplicate slashes), non-file URL scheme/path/query/
  fragment parsing, `URLByDeletingLastPathComponent`,
  `URLByAppendingPathExtension`, `URLByDeletingPathExtension`,
  `pathComponents`, `resolvingSymlinksInPathURL`, `URL(string:)`; Swift `URL`
  gains `standardizedFileURL`/`standardized`/`resolvingSymlinksInPath`/
  `deletingLastPathComponent`/`pathComponents`/`scheme`/`query`/`fragment`.
* **NSFileManager completeness**: `attributesOfItemAtPath:error:` (full
  attribute dict: size/type/date/posix permissions/owner ids/system ids,
  NSError with `NSFilePath`/`NSURL` userInfo), `createFileAtPath:contents:
  attributes:`, `changeCurrentDirectoryPath:`, `destinationOfSymbolicLinkAtPath:
  error:`, `enumeratorAtPath:`, `subpathsAtPath:`, `replaceItemAtURL:withItemAtURL:
  backupItemName:options:`; FsSession gains symlink/readlink/realpath/chdir/
  chmod hooks (`dw_fs_symlink`/`dw_fs_readlink`/`dw_fs_realpath`/`dw_fs_chdir`/
  `dw_fs_chmod`). Test: `tests/foundation/urlattr/run.sh` ->
  `PHASE1_URLATTR_PASS`.
* `tests/run_all.sh`: 39 tests.

* **Binary plist (bplist00)**: `CFPropertyListCreateData` format 200 and
  `CFPropertyListCreateWithData` bplist00 reader (objects: null/bool/int/real/
  date/data/ascii+UTF-16BE string/array/dict, UID refs, big-endian trailer);
  `NSPropertyListSerialization` now honours format 200 for writing and reports
  the detected format (100 XML / 200 binary) on read; corrupt binary returns
  nil + NSError. `NSKeyedArchiver` emits binary plist (matching Apple).
* **NSOperation dependencies**: `addDependency`/`removeDependency`/
  `dependencyCount`/`isReady`, `start` refuses unready ops, `waitUntilFinished`
  runs dependencies then self, queue defers blocked ops to the next pass and
  skips cancelled/finished ops; `setQualityOfService`/`threadPriority`.
  Test: `tests/foundation/opsdep/run.sh` -> `PHASE1_OPSDEP_PASS`.
* `tests/run_all.sh`: 37 tests.

* **Relative URL resolution** (`URL(string:relativeTo:)`,
  `NSURL(string:relativeTo:)`, `URLWithString:relativeTo:`): RFC 3986 reference
  resolution (path merge, `..`/`.`/duplicate-slash normalization, query/fragment
  inheritance, `//host` scheme-relative refs), `URL.host`/`port`/`scheme`/
  `query`/`fragment`, `NSURL.hostString`/`portNumber`, `file://` URLs keep
  query/fragment while `path`/`standardizedFileURL`/`deletingLastPathComponent`
  strip them.
* **NSDateComponentsFormatter** extended: `spellOut` up to hundreds
  (`one hundred five`), `zeroFormattingBehavior` (dropTrailing/dropAll),
  approximation/time-remaining phrases, negative intervals, full unit mask
  (weeks/months/years). Localized `NSDateFormatter` styles for de/fr/ja/zh and
  localized grouped/currency `NSNumberFormatter` (de `.`/`,`, fr space/`,`,
  en `,`/`.`).
* **NSFileManager enumeration options**: `enumerator(atPath:options:)` (skip
  descendants bit 0x1, skip hidden bit 0x4), `subpaths(atPath:options:)`,
  URL variant with error handler.
* Test: `tests/foundation/relfmt/run.sh` -> `PHASE1_RELFMT_PASS`.
* `tests/run_all.sh`: 38 tests.

* **NSTextAttachment / NSAttributedString keys**: `NSTextAttachment(data:ofType:)`
  (`contentsData`, `fileType`, `bounds`), `NSAttributedStringKey` constants
  (NSFont/NSColor/NSAttachment/NSLink/...), `attributedString(with:)`
  (`attributedStringWithAttachment:`), `attachmentAt(_:)`,
  `containsAttachments()`, `lengthInUTF16()`.
* **NSKeyedArchiver `$classes` inheritance chains**: NSString/NSNumber/NSValue/
  mutable collection subclasses emit full superclass chains
  (e.g. `NSNumber>NSValue>NSObject`).
* **CF wrapper identity reuse**: `wrapCF` caches CF pointer -> wrapper and
  retains the CF object so the same CF pointer always yields the same
  Foundation wrapper (`===` identity holds for dictionary/array/plist values
  and keyed-archive references).
* **NSFileManager enumeration options + attribute edge cases**:
  `subpaths(atPath:options:)` / `enumerator(atPath:options:)` skip-descendants
  (bit 0x1) and skip-hidden (bit 0x4); missing path -> nil; directory
  attributes (NSFileTypeDirectory, non-negative size, no error).
* Test: `tests/foundation/attach/run.sh` -> `PHASE1_ATTACH_PASS`.
* `tests/run_all.sh`: 39 tests.

* **Enhancement round (NSAttributedString runs / formatter TZ / URL userinfo /
  NSSecureCoding / FileManager errorHandler)**: `NSAttributedString`
  `enumerateAttributes(in:options:usingBlock:)` and `enumerateAttribute(...)`
  (clipped ranges, early stop); `NSDateFormatter.setTimeZone(_:)` /
  `timeZoneName` / `setTimeZoneName` (IANA ids + GMT±HH:MM offsets);
  `NSURL.userString`/`passwordString` + `URL.user`/`password`; keyed archiver
  `requiresSecureCoding`, `archivedData(withRootObject:requiringSecureCoding:)`,
  `encodeObject(_:forKey:requiringSecureCoding:)`, unarchiver
  `decodeObject(of:forKey:)/decodeObject(ofClass:forKey:)`/
  `unarchiveObject(ofClasses:from:)` class filtering via `dw_objc_isKindOf`;
  `NSFileManager.enumerator(at:includingPropertiesForKeys:options:errorHandler:)`
  reports missing paths (NSError 260 + NSFilePath) and returns nil.
  `swift/Foundation/build.sh` disables stack-protector emission as a
  workaround for a Swift 6.3.3 x86_64 cross-compile codegen overlap between
  the canary slot and an Optional tuple temporary in enumerateAttributes.
  Test: `tests/foundation/enhance/run.sh` -> `PHASE1_ENHANCE_PASS`.
* `tests/run_all.sh`: 40 tests.

* **Extended Foundation APIs (strings / data / collections / defaults / URL)**:
  `NSString.dataUsingEncoding`/`init(data:encoding:)`/`stringByTrimmingCharactersInSet`/
  `capitalizedString`/`commonPrefix(with:)`/`caseInsensitiveCompare`/
  `substringFromIndex`/`substringToIndex`/`stringByReplacingOccurrencesOfString:withString:`;
  base64 on `NSData`/`Data`; `NSMutableData.appendData/setLength`;
  `NSMutableArray` insert/remove/replace/exchange/sortUsingComparator/
  `addObjectsFromArray`; `NSArray.componentsJoinedByString`/`subarrayWithRange`/
  arrayByAdding*/enumerateObjectsUsingBlock; `NSDictionary.allValues`/
  `objectsForKeys:notFoundMarker:`/`enumerateKeysAndObjectsUsingBlock`/
  `isEqualToDictionary`; `NSMutableDictionary.addEntriesFromDictionary`/
  `removeObjectsForAllKeys`; `NSUserDefaults` `objectForKey`/`setObject`/
  `registerDefaults`/`boolForKey`/`doubleForKey`/`integerForKey`/
  `dictionaryRepresentation`; `NSBundle` identifier/infoDictionary/pathForResource:
  ofType:/URLForResource; `NSFileManager` temporaryDirectory/URLsForDirectory/
  URLForDirectory/contentsOfDirectoryAtURL; `URLComponents.queryItems`/
  `URLQueryItem`; `NSFileHandle` writing (`writeData`, `seekToFileOffset`,
  `seekToEndOfFile`, `truncateFileAtOffset`, `synchronizeFile`); `NSLock`/
  `NSRecursiveLock`/`NSCondition`; `NSScanner`; `NSProcessInfo` environment/
  processorCount/hostName; `NSDate` arithmetic helpers; `NSHomeDirectory`/
  `NSTemporaryDirectory`; Swift `String` helpers (trimming/capitalized/
  components/range/replacingOccurrences/data(using:)); `NSFileManager`
  extension compile fixes for class funcs. Test:
  `tests/foundation/extapi/run.sh` -> `PHASE1_EXTAPI_PASS`.
* `tests/run_all.sh`: 41 tests.

* **Data URL I/O / selector sorting / NSURLComponents ObjC bridge**:
  `Data(contentsOf:)`/`init(contentsOfFile:)`/`write(to:)` throwing `NSError`
  (`extension NSError: Error`); `NSArray.sortUsingSelector` and
  `NSMutableArray.sortUsingDescriptors`/`sortUsingSelector`; `NSString.compare`/
  `compare:options:`/`localizedCompare`/`localizedCaseInsensitiveCompare`/
  `containsString`/`localizedCaseInsensitiveContainsString`; `NSMutableString`
  `setString`/`insertString`/delete/replace; ObjC-bridged `NSURLComponents` /
  `NSURLQueryItem`; CF wrapper identity registration on every collection insert
  (`registerCFWrapper`) so `objectAtIndex:`/`objectForKey:` return the exact
  inserted Foundation object. Test: `tests/foundation/extapi2/run.sh` ->
  `PHASE1_EXTAPI2_PASS`. `tests/run_all.sh`: 42 tests.

* **Expanded Objective-C headers**: 42 headers under
  `swift/Foundation/include/Foundation/` (added NSLock, NSURLComponents,
  NSKeyedArchiver, NSAttributedString, NSRegularExpression, NSOperation,
  NSScanner, NSPredicate, NSIndexSet, NSOrderedSet, NSByteCountFormatter,
  NSDateComponents, NSLocale, NSFileCoordinator, NSURLSession); ObjC test
  covers NSLock/NSURLComponents/NSIndexSet through `<Foundation/Foundation.h>`
  (`clang -fmodules`).

* **Percent-encoding / set ops / JSON validation**: `NSString`/`String`
  `addingPercentEncoding(withAllowedCharacters:)`/`removingPercentEncoding`;
  URL `CharacterSet` kinds (host/path/query/fragment/newline/punctuation/
  upper/lower); `NSMutableSet` union/minus/intersect/addObjectsFromArray;
  `NSSet.allObjects`/`anyObject`/`isEqualToSet`/`isSubsetOfSet`;
  `NSJSONSerialization.isValidJSONObject`/`writeJSONObject:toBuffer:maxLength:`;
  guarded NSString key casts in dictionary helpers. Test:
  `tests/foundation/extapi3/run.sh` -> `PHASE1_EXTAPI3_PASS`.
  `tests/run_all.sh`: 43 tests.

* **Formatting / file I/O / UUID / locale / bundle / NSLog**:
  printf-style `String(format:)` / `NSString(format:)` (`%@ %d %i %u %f %.Nf
  %x %X %c %s %%`, flags `-+0`, width, precision); `String(contentsOfFile:)`/
  `write(toFile:)` throwing `NSError`; `NSUUID(uuidString:)`/
  `UUIDWithUUIDString:`; `NSIndexPath.indexPathWithIndexes2`/
  `indexPathByAddingIndex`/`indexPathByRemovingLastIndex`/`isEqualToIndexPath`;
  `NSLocale.preferredLanguages`/`availableLocaleIdentifiers`/`localizedString`;
  `NSBundle.bundleURL`/`load`/`localizedString`/`executablePath`; Swift `NSLog`
  to stderr. Test: `tests/foundation/extapi4/run.sh` -> `PHASE1_EXTAPI4_PASS`.
  `tests/run_all.sh`: 44 tests.

* **Swift <-> ObjC dynamic casting & value witness correctness (P0)**:
  `crates/objc` `$sBOWV` (Builtin.UnknownObject value witness table) fixed:
  slot 0 is `initializeBufferWithCopyOfBuffer`, slot 1 is `destroy` (was
  reversed); `flags = 0x0001_0007` (alignMask 7, IsNonPOD) and
  `extraInhabitantCount = 0x7fffffff` matching libswiftCore; witness functions
  retain/release like `ObjCRetainableBox`; `getEnumTagSinglePayload` /
  `storeEnumTagSinglePayload` implement Optional<ObjC-ref> nil/some encoding
  (previously no-ops, which made `it.next() == nil` always false and caused
  infinite loops over arrays of Foundation objects that OOM-killed the pod).
  Result: `Any` holding Foundation objects and Swift `@objc` subclasses support
  `is`/`as?`/`as!`/`type(of:)`; `String(format:)`/`NSString(format:)` accept
  NSNumber/NSString operands again. Test:
  `tests/foundation/swiftcast/run.sh` -> `PHASE1_SWIFTCAST_PASS`.
  All test `run.sh` scripts now wrap `darwulator-rt` in `timeout 20` as a
  hang guard. `tests/run_all.sh`: 45 tests.

* **P1 Foundation completion: PropertyList coders, predicate expressions, number format styles**:
  `PropertyListEncoder` / `PropertyListDecoder` (Codable over XML and binary
  plist; primitives, arrays, dictionaries, enums, nested structs, bad-input
  errors). Rust CoreFoundation dates are now real CFDate objects
  (`CF_TYPE_DATE = 9`) with XML + bplist00 round-trip (`<date>` ISO-8601,
  `0x33` marker); binary plist null/bool markers fixed to Apple's layout
  (`0x00` null, `0x08` false, `0x09` true). `NSExpression`
  (constant/keyPath/variable/function + evaluator), `NSComparisonPredicate`
  (comparison operators/options), `NSBlockPredicate`, integrated with
  `NSCompoundPredicate`; Swift `IntegerFormatStyle` and
  `FloatingPointFormatStyle` (`grouping`, `precision(.fractionLength)`,
  `locale`) with `Int`/`Int64`/`Double.formatted()`. Test:
  `tests/foundation/plcodable/run.sh` -> `PHASE1_PLCODABLE_PASS`.
  `tests/run_all.sh`: 46 tests.

* **P2 easyos QEMU verification matrix**: `tests/easyos_qemu/matrix.sh` boots
  easyos once (kernel.elf + imagefs_rs + linuxserver) with all 31 Foundation
  Mach-O tests embedded in a `/dw/run_batch.sh` guest script, runs each test
  between `==BEGIN/==END` markers, and diffs guest stdout against each test's
  host `run.sh` output. Result: `easyos matrix: 31 passed, 0 failed`.
  Fixes found by the matrix: (1) `unixulator` linuxserver `statx` did not
  populate `stx_mtime`/`stx_atime`/`stx_ctime` (`struct statx_timestamp` at
  offsets 64/96/112), so `NSFileModificationDate > 0` was false in the guest
  (`foundation/urlattr`); (2) `matrix.sh` pre-generates
  `/tmp/dw_cubeimg1.img` inside the guest rootfs for the imagefs test.
  `EASYOS_TESTS=1 tests/run_all.sh` now runs the matrix and requires
  `0 failed`.

* **P3 UI stack start: CoreGraphics / QuartzCore / AppKit / SwiftUI**:
  new Swift `@objc` modules under `swift/` built by `swift/build_ui.sh`
  (`libCoreGraphics.dylib`, `libQuartzCore.dylib`, `libAppKit.dylib`,
  `libSwiftUI.dylib`). CoreGraphics: `CGFloat/CGPoint/CGSize/CGRect/
  CGAffineTransform`, `CGColor`, `CGColorSpace`, `CGImage`, `CGContext`
  (headless command-recording backend: fill/stroke/path/shapes/transforms/GState/
  draw image), display query helpers. QuartzCore: `CALayer` tree with recursive
  `render(in:)`, `CADisplayLink`, `CATransaction`, `CAShapeLayer`. AppKit:
  `NSColor` (system colors, hex/components/withAlphaComponent), `NSFont`,
  `NSResponder`, `NSApplication` (shared app/delegate/events/run), `NSView`
  (subviews, frames, hit-testing in AppKit coordinates, headless `renderInto`),
  `NSControl`/`NSButton`/`NSTextField` (target-action `performClick`),
  `NSStackView`, `NSWindow`/`NSWindowController` (headless `snapshot()`),
  `NSMenu`/`NSMenuItem`, `NSAlert`, `NSGraphicsContext`, `NSEvent`.
  SwiftUI: `View`/`ViewBuilder`/`TupleView`/`_ConditionalContent`/`AnyView`,
  `VStack`/`HStack`/`ZStack`/`ScrollView`/`List`/`Lazy*Stack`/`ForEach`/`Group`/
  `GeometryReader`/`NavigationStack`/`NavigationLink`/`TabView`/`Section`,
  `Text`/`Image`/`Color`/`Rectangle`/`RoundedRectangle`/`Circle`/`Ellipse`/
  `Capsule`/`Spacer`/`Divider`/`LinearGradient`/`Gradient`, `Button`/`Toggle`/
  `Slider`/`Stepper`/`TextField`/`SecureField`/`ProgressView`/`Picker`,
  `@State`/`@Binding`/`@StateObject`/`@ObservedObject`/`@Environment`/
  `@EnvironmentObject`/`@AppStorage`, `Font`, `Color`, `Alignment`, `Edge.Set`,
  `EdgeInsets`, `UnitPoint`, `ColorScheme`, modifiers (frame/padding/background/
  foregroundColor/font/weight/bold/cornerRadius/border/overlay/opacity/offset/
  position/shadow/clipShape/onTapGesture/onAppear...), `App`/`Scene`/
  `WindowGroup`/`Settings`, and a headless renderer (`_SwiftUIRenderer`:
  virtual `_VNode` tree -> CGContext recording + NSWindow/NSView snapshot with
  layout, text/button collection and stats). Test: `tests/ui/run.sh` ->
  `PHASE2_UI_PASS` (47/47 host, easyos QEMU `PHASE1_EASYOS_QEMU_PASS`).
  `tests/run_all.sh`: 47 tests. `tests/easyos_qemu/matrix.sh` now covers 32
  tests (foundation + ui), 32 passed; QEMU is stopped as soon as the guest
  batch reports `all guests exited`.

* **P4 Metal -> Vulkan start**: new Swift `@objc`-style module `swift/Metal/Metal.swift`
  (`libMetal.dylib`, built by `swift/build_ui.sh`). Implements the Metal API
  surface: `MTLDevice` (`MTLCreateSystemDefaultDevice`, `MTLCopyAllDevices`,
  `supportsFamily`, `makeBuffer/makeTexture/makeLibrary/makeRenderPipelineState/
  makeComputePipelineState/makeSamplerState/makeDepthStencilState/
  makeCommandQueue`, `eventLog` recording Vulkan calls), `MTLBuffer` (contents/
  setBytes/readFloats), `MTLTexture` (replace/getBytes/getPixel/setPixel,
  `MTLPixelFormat` raw values + `bytesPerPixel`), `MTLTextureDescriptor`,
  `MTLSamplerState`/`MTLDepthStencilState`, `MTLLibrary` + `MTLFunction` with a
  minimal MSL parser (`vertex/fragment/kernel` functions, `return float4(...)`
  constants, stage-in color usage, kernel body calls), `MTLRenderPipelineDescriptor`
  / `MTLRenderPipelineState` (+ validation errors), `MTLComputePipelineDescriptor`,
  `MTLRenderPassDescriptor`/attachments (clear colors/load/store actions),
  `MTLCommandQueue`/`MTLCommandBuffer` (commit/completed handlers/status),
  `MTLRenderCommandEncoder` (pipeline/vertex buffers/viewport/scissor/
  drawPrimitives + `drawCalls`/`drawnVertices`), `MTLComputeCommandEncoder`
  (dispatchThreadgroups + simple elementwise kernel execution),
  `MTLBlitCommandEncoder` (copy), `MTLVertexDescriptor`, `_VKCommandRecorder`
  emitting `vkCmdBeginRenderPass/vkCmdBindPipeline/vkCmdBindVertexBuffers/
  vkCmdDraw/vkCmdDispatch/vkCmdCopyBuffer/vkCmdEndRenderPass/vkQueueSubmit`
  plus device `vkCreate*` events. Rasterizer: NDC->viewport transform, triangle/
  triangle-strip rasterization with barycentric coverage, fragment color from
  MSL constants or interpolated per-vertex colors, scissor clipping. Test:
  `tests/metal/run.sh` -> `PHASE4_METAL_PASS` (48/48 host, easyos matrix
  33/33). `tests/run_all.sh`: 48 tests.

* **P5 AppKit/SwiftUI depth**: AppKit grew a real event loop and control
  surface — `NSApplication.run()` draining `postEvent`/`sendEvent` through
  `NSWindow` -> hit-test -> `NSResponder` responder chain (mouse/key/scroll,
  `keyDown` bubbling with `beep()`), `NSWindowDelegate`/`NSApplicationDelegate`
  callbacks, `NSMenu` key-equivalent dispatch (`performKeyEquivalent`),
  `sendAction:to:from:` responder-chain lookup, `NSColor` HSB/white/device/
  system palette + `blended/highlight/shadow/getRed/getHue`, `NSFont` metrics
  (ascender/descender/leading/capHeight/xHeight/lineHeight/size), full
  controls (`NSButton` toggle states, `NSTextField` editing/backspace, `NSTextView`,
  `NSSlider`, `NSSwitch`, `NSPopUpButton`, `NSProgressIndicator`, `NSScrollView`,
  `NSClipView`), `NSStackView` horizontal/vertical layout (gravity/fillEqually/
  fillProportionally + alignment + edgeInsets), `NSGridView`, Auto Layout subset
  (`NSLayoutAnchor`/`NSLayoutDimension`/`NSLayoutConstraint` + iterative
  relaxation solver over common ancestors), `NSBezierPath` (recorded
  fill/stroke into the current CGContext), `NSAttributedString`/`NSString`
  drawing & measurement, `NSEvent` typed constructors (`mouseEvent`/`keyEvent`/
  `otherEvent`, `ModifierFlags`), `NSAlert` factory, `NSWindowController`.
  CoreGraphics gained `addRoundedRect/addArc/addCurve/addQuadCurve/
  drawLinearGradient/drawRadialGradient/drawAngularGradient/drawText/
  drawAttributedText/fillRoundedRect/strokeRoundedRect` recording ops.
  SwiftUI was rebuilt around a real measure+place layout engine (`_measure`
  + `_draw`): exact VStack/HStack/ZStack/Spacer/padding/frame/frame.flex/
  alignment geometry, text wrapping/lineLimit, Grid/GridRow/LazyVGrid/LazyHGrid,
  List/Form/GroupBox/Section/ScrollView, GeometryReader with actual proposed
  size, `Shape` protocol + `Path` (move/line/quad/curve/arc/ellipse/roundedRect,
  `applying`, `boundingRect`, `contains`) with Rectangle/RoundedRectangle/Circle/
  Ellipse/Capsule/AnyShape and `.fill/.stroke/.strokeBorder/.inset`, Linear/
  Radial/AngularGradient, ViewModifier + `ModifiedContent` + `.modifier(_:)`,
  PreferenceKey (`.preference`/`.onPreferenceChange` reduction), Environment
  (`.environment(\:)` write-through), `@Observable` integration with the
  self-hosted Observation module (`swift/Observation`, `@Observable` macro via
  toolchain plugin, `ObservationRegistrar`, `withObservationTracking`,
  `renderUntilStable` re-rendering on mutation), `@State` persistence across
  scene re-renders, `NavigationStack(path:)`/`NavigationLink(value:)`/
  `.navigationDestination(for:)` push state, `.sheet(isPresented:)` and
  `.alert(...)` overlays, `onAppear`/`onTapGesture`, `withAnimation`/
  `.animation`/`.transition` recording, `@Environment`/`@AppStorage`/
  `@FocusState`/`@StateObject`/`@ObservedObject`/`@EnvironmentObject`/
  `@Binding` (with `projectedValue` init + `.constant`), `Identifiable`,
  `Label`/`Link`/`Picker`/`ProgressView`/`Slider`/`Stepper`/`Toggle`/
  `TextField`/`SecureField`/`ColorPicker`/`Form`/`Grid`, and a real AppKit
  NSView tree builder (buttons/toggles/sliders/steppers/text fields wired to
  SwiftUI actions/state). New E2E: `tests/ui/app2.swift` + `tests/ui/run2.sh`
  -> `PHASE5_UI2_PASS` (49/49 host).

* **P6 framebuffer presentation (SwiftUI/AppKit -> /dev/fb0)**: new
  `swift/CoreGraphics/CGRaster.swift` software rasterizer turning CGContext's
  recorded command stream into RGBA8 / XRGB8888 pixels (fills, strokes,
  rounded rects, ellipses, scanline polygon paths with quad/cubic/arc
  flattening, linear/radial/angular gradients, alpha blending, rectangular
  clipping, 8x8 bitmap font text), plus `swift/CoreGraphics/CGFramebuffer.swift`
  (`CGFramebuffer`: open/present/readPixel/readRow with Y flip and RGBA->XRGB
  conversion) over new Rust `crates/libsystem/src/fb_shims.rs`
  (`dw_fb_open/pwrite/pread/close`: fbdev FBIOGET_VSCREENINFO/FSCREENINFO
  ioctls on /dev/fb0, regular-file fallback with DW_FB_W/DW_FB_H). New host
  E2E `tests/ui/fb.swift` + `tests/ui/run_fb.sh` -> `PHASE6_FB_PASS` (SwiftUI
  view and AppKit window snapshot rasterized, presented to a fake fb file,
  pixels read back: background 26,51,102, red/green swatches, text; 50/50
  host tests). New easyos QEMU E2E `tests/easyos_qemu/run_fb.sh` +
  `fb_verify.c`: launcher grants 200x140 fb0-buf SharedPages as the zone
  framebuffer, guest runs darwulator-rt tests/ui/fb.swift.macho which presents
  the SwiftUI view to /dev/fb0, then a static verifier preads /dev/fb0 and
  checks pixels -> `PHASE6_FB_EASYOS_PASS` (probe_bg=0,255,0, red=930,
  green=3330, bright=460). `matrix.sh` now also runs `fb` and uses
  `spawn_suspended_chunks` (1 chunk for imagefs, 12 for linuxserver) to match
  the updated easyrt ABI; `tests/run_all.sh`: 50 tests.

* **P7 rendering polish + window chrome**: `NSWindow.drawTitleBar(in:)` draws
  the classic macOS title bar with three traffic-light buttons (red #FF5F57,
  yellow #FEBC2E, green #28C840); `CGRaster` gained proper text colors per
  draw op, 0.55em glyph advance matching layout, `commitCur` fix for shape
  paths; SwiftUI `background(ShapeStyle)`/`foregroundStyle(ShapeStyle)` route
  Color/Gradient into the view tree (gradient backgrounds now render),
  `.foregroundColor`/`.fontWeight` precedence fixed, flexible backgrounds fill
  bounds, Button labels drawn white/centered with stats preserved. New demo
  `tests/ui/shot.swift` + `tests/ui/run_shot.sh` renders a SwiftUI window with
  traffic lights to a 360x248 PNG. Host tests 50/50.

* **P8–P14 summary**: evdev input pump (`_DWInputPump` -> `NSEvent` ->
  AppKit/SwiftUI state -> re-render/present, easyos `run_input_fb.sh` PASS);
  rasterizer quality (anti-aliasing, path clipping, image/PNG drawing,
  NSImage/NSImageView, List separators, ScrollView clipping, shadows);
  AppKit/SwiftUI breadth (`standardWindowButton` traffic lights,
  NavigationSplitView, TabView selection, Canvas, Layout protocol,
  HStackLayout/VStackLayout, CGImage Image); real display output on easyos
  virtio-gpu (gpud + displaysrv scanout of the SwiftUI framebuffer,
  `run_display.sh` PASS); ObjC runtime dynamic methods/associated objects/
  selectors + public ObjectiveC header; Metal indexed draw/depth/blend/
  texture sampling + minimal SPIR-V module emission; full easyos matrix
  38/38 in one boot (`QEMU_TIMEOUT=600`), host tests 54/54.
