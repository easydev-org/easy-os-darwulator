# Plan

## Phase 0 — minimal vertical slice (in progress)
- Swift 6.3.3 (Linux host) cross-compiles `x86_64-apple-macosx26.0` Mach-O.
- Rust `loader`: parse Mach-O, map segments, apply chained fixups, bind imports.
- Rust `libsystem`: minimal Darwin libc ABI + minimal Swift runtime symbols to
  run `print()` hello; then load real `libswiftCore.dylib`.
- Rust `objc`: `objc_msgSend`, class metadata, ARC; validate with `@objc` Swift.
- `base-linux` backend first; `easyos` backend is a ring-3 `darwinserver` (sibling of
  the production `linuxserver` in unixulator): easyrt mechanism primitives
  (TCB/vspace/frame/fault endpoint), Mach-O loaded through `VSPACE_MAP`, Darwin
  BSD/Mach trap dispatch, Mach ports, `FsSession` lower VFS, zone `fb-zone-*`
  shared pages for graphics. No supervisor/doorbell model.

## Phase 1 — CoreFoundation (Rust) + Foundation (swift-foundation + Swift @objc NS*)
## Phase 2 — CoreGraphics/CoreText/QuartzCore/AppKit + WindowServer protocol
## Phase 3 — SwiftUI (Swift) + ABI alignment with Apple swiftinterface
## Phase 4 — Metal (Swift @objc API) + Metal→Vulkan translator + MSL→SPIR-V
## Phase 5 — easyos zone integration, 5-zone concurrency, macOS oracle regression
