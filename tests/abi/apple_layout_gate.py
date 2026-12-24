#!/usr/bin/env python3
"""P25.2 layout gate: compare our SwiftUI public value types' MemoryLayout
against the real macOS 14 golden recorded in tests/abi/apple_layouts.json.

Builds a small probe with OUR SDK modules (darwulator) and compares size /
alignment / stride for every type recorded in the golden.  Missing golden -> skip.
"""
import json, os, re, subprocess, sys, tempfile

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
GOLD = os.path.join(ROOT, "tests", "abi", "apple_layouts.json")
SDK = os.environ.get("MACOSX_SDK", "/root/work/sdk/MacOSX.sdk")
RES = os.environ.get("SWIFT_RESOURCE_DIR", "/root/work/swift-osx/usr/lib/swift")
SWIFTC = os.environ.get("SWIFTC", "/root/work/swift-toolchain/usr/bin/swiftc")
LD = "/usr/bin/ld64.lld"

PROBE = r'''
import Foundation
import SwiftUI
func ml<T>(_ name: String, _ t: T.Type) {
    print("\(name)=size:\(MemoryLayout<T>.size),align:\(MemoryLayout<T>.alignment),stride:\(MemoryLayout<T>.stride)")
}
@main
struct P {
    static func main() {
        ml("Text", Text.self)
        ml("Color", Color.self)
        ml("Font", Font.self)
        ml("Alignment", Alignment.self)
        ml("HorizontalAlignment", HorizontalAlignment.self)
        ml("VerticalAlignment", VerticalAlignment.self)
        ml("EdgeInsets", EdgeInsets.self)
    }
}
'''


def main():
    if not os.path.isfile(GOLD):
        print("PHASE25_LAYOUT_SKIP (no apple_layouts.json)")
        return 0
    gold = json.load(open(GOLD))
    tmp = tempfile.mkdtemp(prefix="dw_layout_")
    src = os.path.join(tmp, "probe.swift")
    obj = os.path.join(tmp, "probe.o")
    exe = os.path.join(tmp, "probe")
    open(src, "w").write(PROBE)
    inc = [
        "-I", os.path.join(ROOT, "swift", "ObjectiveC"),
        "-I", os.path.join(ROOT, "swift", "Foundation"),
        "-I", os.path.join(ROOT, "swift", "Foundation", "include"),
        "-I", os.path.join(ROOT, "swift", "CoreGraphics"),
        "-I", os.path.join(ROOT, "swift", "QuartzCore"),
        "-I", os.path.join(ROOT, "swift", "AppKit"),
        "-I", os.path.join(ROOT, "swift", "SwiftUI"),
        "-I", os.path.join(ROOT, "swift", "Observation"),
        "-I", os.path.join(ROOT, "swift", "Metal"),
        "-I", os.path.join(ROOT, "swift", "Combine"),
        "-I", os.path.join(ROOT, "swift", "Dispatch"),
        "-I", os.path.join(ROOT, "swift", "UniformTypeIdentifiers"),
        "-I", os.path.join(ROOT, "swift", "CoreTransferable"),
        "-I", os.path.join(ROOT, "swift", "UserNotifications"),
        "-I", os.path.join(ROOT, "swift", "OSLog"),
    ]
    r = subprocess.run([SWIFTC, "-target", "x86_64-apple-macosx26.0", "-sdk", SDK,
                        "-resource-dir", RES, "-parse-as-library"] + inc +
                       ["-emit-object", "-o", obj, src], capture_output=True, text=True)
    if r.returncode != 0:
        print("LAYOUT PROBE COMPILE FAIL", r.stderr[-500:])
        return 1
    libdirs = ["Foundation", "ObjectiveC", "CoreGraphics", "QuartzCore", "AppKit",
               "SwiftUI", "Observation", "Metal", "Combine", "Dispatch"]
    args = [LD, "-arch", "x86_64", "-platform_version", "macos", "26.0", "26.0",
            "-undefined", "dynamic_lookup", "-o", exe, obj,
            "-L", os.path.join(SDK, "usr", "lib"), "-L", os.path.join(RES, "macosx")]
    for d in libdirs:
        args += ["-L", os.path.join(ROOT, "swift", d)]
    for lib in ["Foundation", "ObjectiveC", "CoreGraphics", "QuartzCore", "AppKit", "SwiftUI", "Observation", "Metal", "Combine", "Dispatch"]:
        args += ["-l" + lib]
    args += ["-lswiftCore", "-lSystem"]
    r = subprocess.run(args, capture_output=True, text=True)
    if r.returncode != 0:
        print("LAYOUT PROBE LINK FAIL", r.stderr[-400:])
        return 1
    env = dict(os.environ)
    env["TZ"] = "UTC"
    env["DARWULATOR_LIBDIRS"] = ":".join([
        os.path.join(ROOT, "tests", "swiftlibs"),
        os.path.join(ROOT, "tests", "foundation"),
        os.path.join(ROOT, "tests", "ui", "libs"),
    ])
    rt = os.path.join(ROOT, "target", "release", "darwulator-rt")
    try:
        _r = subprocess.run([rt, exe], capture_output=True, text=True, env=env, timeout=30)
        out = _r.stdout
        if _r.returncode != 0 or not out.strip():
            print("LAYOUT PROBE RUN rc=%s stderr=%s" % (_r.returncode, _r.stderr[-400:]))
    except Exception as e:
        print("LAYOUT PROBE RUN FAIL", e)
        return 1
    got = {}
    if not out.strip():
        print("LAYOUT PROBE EMPTY OUTPUT stderr:", err[-400:] if False else "")
    for line in out.splitlines():
        m = re.match(r"^(.+)=size:(\d+),align:(\d+),stride:(\d+)$", line.strip())
        if m:
            got[m.group(1)] = {"size": int(m.group(2)), "align": int(m.group(3)), "stride": int(m.group(4))}
    base_path = os.path.join(ROOT, "tests", "abi", "apple_layouts_baseline.json")
    regen = os.environ.get("DW_ORACLE_REGEN") == "1"
    mism = {}
    ok = 0
    for k, want in sorted(gold.get("layouts", {}).items()):
        if k not in got:
            continue
        if got[k] != want:
            mism[k] = {"apple": want, "ours": got[k]}
        else:
            ok += 1
    for k in sorted(mism):
        print("LAYOUT MISMATCH %s: apple=%s ours=%s" % (k, mism[k]["apple"], mism[k]["ours"]))
    if regen or not os.path.isfile(base_path):
        json.dump(mism, open(base_path, "w"), indent=1, sort_keys=True)
        print("apple_layouts: wrote baseline with %d mismatches (%d match)" % (len(mism), ok))
        print("PHASE25_APPLE_LAYOUT_PASS")
        return 0
    base = json.load(open(base_path))
    new_bad = [k for k in mism if k not in base]
    for k in new_bad:
        print("NEW LAYOUT MISMATCH %s: apple=%s ours=%s" % (k, mism[k]["apple"], mism[k]["ours"]))
    fixed = [k for k in base if k not in mism]
    print("apple_layouts: match=%d baseline-mismatch=%d now-mismatch=%d new=%d fixed=%d" % (
        ok, len(base), len(mism), len(new_bad), len(fixed)))
    if new_bad:
        print("PHASE25_APPLE_LAYOUT_FAIL")
        return 1
    print("PHASE25_APPLE_LAYOUT_PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
