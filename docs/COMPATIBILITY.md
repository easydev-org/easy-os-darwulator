
# darwulator compatibility matrix

Status legend: **DONE** = implemented + covered by an E2E test (host and/or
easyos QEMU); **PARTIAL** = core subset implemented, documented gaps remain;
**STUB** = API surface present, minimal/placeholder behaviour.

The machine-checked ABI surface lives in `tests/abi/baseline.json` (symbol
graph gate) and `tests/oracle/conformance_baseline.json` (Apple SDK surface
comparison, see `tests/oracle/conformance.py`).

## 1. Loader / dyld / runtime

| Area | Status | Test |
|---|---|---|
| Mach-O x86_64 parser, segments, LC_MAIN, chained fixups (PTR_64 / PTR_64_OFFSET, MULTI starts) | DONE | `tests/hello/run.sh`, `tests/abi/run.sh` |
| Fat (universal) Mach-O x86_64 slice selection | DONE | `tests/oracle/fuzz.py` |
| LC_LOAD_DYLIB / LC_LOAD_WEAK_DYLIB / LC_REEXPORT_DYLIB | DONE | `tests/oracle/run_dyld_matrix.sh` |
| LC_RPATH, `@rpath`, `@loader_path`, `@executable_path` (per-image rpath chaining) | DONE | `tests/oracle/run_dyld_matrix.sh` |
| Two-level namespace ordinals, weak imports | DONE | `tests/oracle/run_dyld_matrix.sh` |
| `dlopen`/`dlsym`/`dlerror`, `NSClassFromString`, `NSStringFromClass` | DONE | `tests/abi/run.sh`, `tests/oracle/run_dyld_matrix.sh` |
| ObjC `+load`, categories, associated objects, dynamic methods, exceptions `@try/@catch/@throw`, `pthread` | DONE | `tests/abi/run.sh`, `tests/oracle/run_dyld_matrix.sh` |
| Malformed-image hardening (fuzz corpus, no panic/hang) | DONE | `tests/oracle/fuzz.py` |
| ObjC object live-count / leak hook, NSZombie mode (`DW_OBJC_ZOMBIE=1`), Swift assertion diagnostics | DONE | `tests/perf/run.sh` |
| easyos ring-3 darwinserver (VSpace/Frame loading, delegated syscalls) | DONE | `tests/easyos_qemu/run_ring3.sh` |

## 2. libSystem / BSD / Mach syscalls

| Area | Status | Test |
|---|---|---|
| Darwin libc ABI (mem/str/stdio/printf/varargs/math/errno/pthread/sem/dl) | DONE | `tests/hello/*`, `tests/abi/run.sh` |
| BSD sockets over host libc (`socket/connect/send/recv/getaddrinfo/inet_pton/poll/...`) | DONE | `tests/foundation/p22/run.sh` |
| HTTP/1.1 client (`dw_net_http_request`, chunked decode), loopback test server | DONE | `tests/foundation/p22/run.sh` |
| Host process exec (`dw_proc_run`, Foundation `Process`/`NSTask`) | DONE | `tests/foundation/p22/run.sh` |
| easyos ring-3 Darwin BSD syscalls (open/read/write/stat/mmap/mprotect/munmap/lseek/gettimeofday/getdirentries/bsdthread_create/...) | DONE | `tests/easyos_qemu/run_ring3.sh` |
| easyos Mach traps (absolute_time/reply_port/task_self/thread_self/host_self/mach_msg) | PARTIAL | `tests/easyos_qemu/run_ring3.sh` |
| Real cross-process Mach IPC / psynch / kevent / workq | PARTIAL | — |

## 3. CoreFoundation / Foundation

| Area | Status | Test |
|---|---|---|
| CFString/Array/Dictionary/Number/Data/URL/PropertyList/JSON/Boolean/Null, CFRunLoop, CFNotificationCenter | DONE | `tests/hello/run_cf*.sh`, `tests/foundation/run.sh` |
| NSString/NSNumber/NSArray/NSDictionary/NSData/NSURL/NSFileManager/NSDate/NSProcessInfo/NSBundle | DONE | `tests/foundation/run.sh`, `tests/foundation/extapi*/run.sh` |
| NSJSONSerialization, NSPropertyListSerialization, NSKeyedArchiver/Unarchiver | DONE | `tests/foundation/{archives,plcodable,extapi3}/run.sh` |
| NSDateFormatter/NSNumberFormatter/NSDateComponentsFormatter/NSByteCountFormatter, Calendar/TimeZone/Locale, NSTimeZone, NSISO8601DateFormatter | DONE | `tests/foundation/{datecal,locale,relfmt,values,p22}/run.sh` |
| NSRegularExpression, NSPredicate/NSExpression, NSSortDescriptor, NSScanner, NSIndexPath/NSIndexSet/NSOrderedSet, NSUUID | DONE | `tests/foundation/{regex,predicate,values,collections,objects}/run.sh` |
| NSOperation/NSOperationQueue, NSThread, NSRunLoop, NSTimer, NSLock/NSRecursiveLock/NSCondition | PARTIAL | `tests/foundation/{ops,opsdep}/run.sh` |
| NSURLSession (file + real HTTP; synchronous; no TLS/delegate tasks/upload/download) | PARTIAL | `tests/foundation/p22/run.sh` |
| NSURLCache, NSURLSessionConfiguration, NSURLCredential/ProtectionSpace/Challenge | DONE | `tests/foundation/p22/run.sh` |
| NSXMLParser (elements/attrs/entities/CDATA/comments/PI/DOCTYPE, error reporting) | DONE | `tests/foundation/p22/run.sh` |
| NSMeasurement/NSUnit* (length/mass/duration/temperature/area/volume) | DONE | `tests/foundation/p22/run.sh` |
| NSProgress, NSPipe, Process/NSTask, NSHost, NSItemProvider, NSUserActivity, NSPort/NSMachPort/NSMessagePort | DONE | `tests/foundation/p22/run.sh` |
| NSFileWrapper (serialize/deserialize, read/write, matchesContentsOfURL) | DONE | `tests/foundation/p22/run.sh` |
| NSNotificationCenter, NSDistributedNotificationCenter, NSAppleEventManager/Descriptor/NSAppleScript | DONE | `tests/foundation/notify*/run.sh`, `tests/ui/p21.swift` |
| NSAttributedString (CoreText attributes/runs/enumeration) | PARTIAL | `tests/foundation/urlattr/run.sh`, `tests/text/run.sh` |
| NSError, NSException, NSUndoManager, NSFormatter | DONE | `tests/foundation/run.sh`, `tests/ui/p18.swift` |
| `NSBundle` `.app/Contents/{Info.plist,MacOS,Resources}` layout | DONE | `tests/ui/run_p21.sh` |
| `NSUserDefaults` plist persistence | DONE | `tests/foundation/run.sh`, `tests/foundation/extapi/run.sh` |

## 4. System framework modules

| Module | Status | Test |
|---|---|---|
| Combine (Publisher/Subscriber/Subject/PassthroughSubject/CurrentValueSubject/Just/Empty/Fail/SequencePublisher/Future/Deferred, operators map/filter/compactMap/removeDuplicates/dropFirst/prefix/first/count/scan/contains/flatMap/merge/combineLatest/zip/collect/replaceError/setFailureType/sink/assign/handleEvents, @Published, ObservableObject) | DONE | `tests/foundation/p22b/run.sh` |
| Combine schedulers + timing operators (`Scheduler`, `ImmediateScheduler`, `receive(on:)`, `subscribe(on:)`, `debounce`, `throttle`, `delay`, `timeout`, `measureInterval`, `share`, `Publishers.*`) | DONE | `tests/foundation/p22c/run.sh` |
| Dispatch (`DispatchQueue`, `DispatchGroup`, `DispatchSemaphore`, `DispatchWorkItem`, `DispatchSourceTimer`, `DispatchTime`, Combine `Scheduler`; cooperative single-threaded worker) | DONE | `tests/foundation/p22c/run.sh` |
| Combine extra operators (catch/tryCatch/mapError, reduce, allSatisfy, ignoreOutput, first/last/output, replaceEmpty, prepend/append, collect(count), drop/prefix(while:), replaceNil, min/max, try* variants, retry, switchToLatest, buffer) + Sequence.publisher | DONE | `tests/foundation/p22d/run.sh` |
| Foundation Swift `RunLoop` / `Timer` / `Timer.TimerPublisher` (incl. `RunLoop: Combine.Scheduler`) | DONE | `tests/foundation/p22c/run.sh` |
| OSLog (Logger, OSLog, OSLogType, OSLogMessage interpolation + OSLogPrivacy, in-process OSLogStore) | DONE | `tests/foundation/p22b/run.sh` |
| UniformTypeIdentifiers (UTType catalog ~80 types, conformance, extension/MIME lookup, tags) | DONE | `tests/foundation/p22b/run.sh` |
| UserNotifications (in-process model: authorization, settings, content, triggers, requests, categories/actions, center add/pending/delivered/deliver/respond/delegate) | DONE | `tests/foundation/p22b/run.sh` |
| Observation (@Observable macro, ObservationRegistrar, withObservationTracking) | DONE | `tests/ui/run2.sh` |

## 5. Graphics / UI / Metal

| Area | Status | Test |
|---|---|---|
| CoreGraphics recording CGContext, CGPath, colors, gradients, clipping, blend modes, shadows, images, PNG | DONE | `tests/ui/run.sh`, `tests/ui/run_p17.sh`, `tests/ui/run_p9.sh` |
| Software rasterizer (AA spans, polygons, glyphs, TTF via CoreText) + raster cache | DONE | `tests/ui/run_fb.sh`, `tests/perf/run.sh` |
| QuartzCore layers/animations/timing functions/CAMetalLayer | DONE | `tests/ui/run_p17.sh` |
| AppKit (NSWindow chrome, controls, menus, tables, text, panels, pasteboard, Auto Layout, drag & drop) | DONE | `tests/ui/run*.sh`, `tests/ui/p18.swift` |
| SwiftUI (views, layout engine, modifiers, navigation, lists, tables, menus, gestures, animations, observation, NSHostingView, onReceive with Combine) | PARTIAL | `tests/ui/run2.sh`, `tests/ui/run_p19.sh`, `tests/foundation/p22b/run.sh` |
| Metal API + software rasterizer + MSL AST/evaluator | DONE | `tests/metal/run.sh`, `tests/metal/run_p13.sh` |
| Metal → Vulkan real render (lavapipe) + compute dispatch + readback | DONE | `tests/metal/run_p20.sh` |
| Window server / compositor / clipboard / menu bar / Dock / drag-drop / input routing / displays / cursor | DONE | `tests/ui/run_p21.sh`, `tests/easyos_qemu/run_desktop_fb.sh` |
| easyos display scanout (`/dev/fb0`, gpud/displaysrv) | DONE | `tests/easyos_qemu/run_fb.sh`, `run_display.sh`, `run_input_fb.sh` |

## 6. Known gaps (honest status)

- Apple SDK surface coverage measured by `tests/oracle/conformance.py`: 2409
  common symbols of 36,420 recorded (6.6%, Foundation + 9 system modules);
  804 recorded declaration drifts (let vs var, struct vs enum, optionality,
  raw types, convenience inits). SwiftUI's symbol graph is not yet compared
  (too large).
- Live macOS oracle now available for layout/ABI probes: a real macOS 14.8.9
  guest (QEMU/KVM + OpenCore, `tests/macos_vm/start.sh`) ran Apple-SDK Mach-Os
  and produced `tests/abi/apple_layouts.json` (MemoryLayout golden + SwiftUI
  ImageRenderer hash). The 20-app corpus visual/golden comparison on macOS is
  still pending (P28).
- SwiftUI `@frozen` layouts of `Text`, `Color`, `Font`, `Alignment`,
  `HorizontalAlignment`, `VerticalAlignment`, `EdgeInsets` now match the real
  macOS 14 golden (7/7 in `apple_layout_gate.py`). Apple-SDK client symbol
  resolution is 14/15 (min_text), 37/42 (vstack_button) and 10/10 (combine_ops,
  100%); remaining gaps are `CoreGraphics.CGFloat` struct vs `Double` typealias
  mangling, `NSBundle` module qualification, and `_VariadicView.Tree`.
- HTTPS/TLS, async URLSession tasks, cookie persistence; full Mach IPC and
  psynch/kevent/workq; Combine true backpressure/async scheduling and operators
  beyond the implemented set (no buffer/retry/switchToLatest); Dispatch is a
  cooperative single-threaded model (no preemptive thread pool);
  NSXMLParser DTD validation/namespaces/external entities; NSFileWrapper
  binary format differs from Apple's keyed archive; NSMachPort is in-process.
- Metal: only simple passthrough/constant SPIR-V modules are emitted; MSL
  arithmetic is evaluated in Swift/software rasterizer, not compiled to SPIR-V.
- easyos has no Vulkan device (p20 uses `DW_P20_NO_VK=1` software path) and no
  AF_INET (p22 uses `DW_P22_OFFLINE=1`); host process spawn is unavailable.
- Performance: software rasterizer and compositor are within the 16 ms budget
  for the reference views on host (`tests/perf/run.sh`); easyos timings differ
  and are not budget-gated.
