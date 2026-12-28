#!/usr/bin/env bash
# P28.6 SwiftUI rendering gate: build our-SDK probe, render the cases under
# darwulator-rt, and compare against the real-macOS 14 golden
# (tests/swiftui_vm/golden/*.rgba, recorded on an Apple-SDK build via
# tests/swiftui_vm/capture.sh on the macOS VM).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
export PATH="/root/work/swift-toolchain/usr/bin:/disks/work/rust/bin:$PATH"
bash "$HERE/build.sh" >/dev/null 2>&1 || { echo "SWIFTUI_VM_BUILD_FAIL"; exit 1; }
python3 "$HERE/compare.py"
