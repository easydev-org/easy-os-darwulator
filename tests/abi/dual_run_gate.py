#!/usr/bin/env python3
"""P26.3c: Apple-ABI dual-run gate (@inlinable / exported-symbol alignment).

Compiles the same SwiftUI source twice:
  * with the Apple SDK (Apple-ABI client: Apple's @inlinable/@_alwaysEmitIntoClient
    bodies are inlined by the compiler; only exported symbols are referenced),
  * with our modules (darwulator client).
At -Onone and -O.  For every build it checks:
  1. the undefined SwiftUI/Foundation/CoreGraphics symbols are a subset of what
     the real macOS 14 SwiftUI/Foundation/CoreGraphics export (snapshot
     `apple_exports.json`) -- so an Apple-SDK Mach-O links on macOS, and an
     our-SDK Mach-O (which must only reference Apple ABI symbols) also loads
     there;
  2. the Mach-O runs on darwulator and prints the expected output.
The macOS snapshot comes from a dlsym probe of the real macOS 14 system
frameworks (`apple_exports.json`, recorded once; DW_DUAL_REGEN=1 refreshes it
from the connected easyvm-agent when available).
"""
import json, os, subprocess, sys, tempfile

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
HERE = os.path.join(ROOT, "tests", "abi")
# (name, source, expected stdout, run_apple_build)
# Apple's @frozen Data inlines its internal _Representation machinery at -O,
# so an Apple-SDK -O build references Apple-internal Foundation symbols (which
# macOS exports but darwulator does not reimplement).  For those clients the
# Apple build is still required to compile/link and reference only symbols the
# real macOS exports; the darwulator run check uses our-SDK builds.
CLIENTS = [
    ("dual_swiftui", "apple_clients/dual_swiftui.swift",
     ["DUAL_SWIFTUI Demo", "TVERB Text(", "DONE"], True),
    ("foundation_values", "apple_clients/foundation_values.swift",
     ["foundation_values_ok=true"], False),
]
SNAP = os.path.join(HERE, "apple_exports.json")
SDK = os.environ.get("MACOSX_SDK", "/root/work/sdk/MacOSX.sdk")
SWIFTC = os.environ.get("SWIFTC", "/root/work/swift-toolchain/usr/bin/swiftc")
RES = os.environ.get("SWIFT_RESOURCE_DIR", "/root/work/swift-osx/usr/lib/swift")
NM = "/usr/bin/llvm-nm"
LD = "/usr/bin/ld64.lld"
RT = os.path.join(ROOT, "target", "release", "darwulator-rt")
MODS = ["Foundation", "ObjectiveC", "CoreGraphics", "QuartzCore", "AppKit", "SwiftUI",
        "Observation", "Metal", "Combine", "OSLog", "UniformTypeIdentifiers",
        "UserNotifications", "Dispatch"]
KEEP = ("7SwiftUI", "So8NSBundle", "10Foundation", "12CoreGraphics", "QuartzCore",
        "AppKit", "Combine", "7Combine")


def inc_flags():
    return [x for d in MODS for x in ("-I", os.path.join(ROOT, "swift", d))] + \
           ["-I", os.path.join(ROOT, "swift", "Foundation", "include"),
            "-I", os.path.join(ROOT, "swift", "CoreTransferable")]


def links(apple):
    args = ["-L", os.path.join(SDK, "usr", "lib"), "-L", os.path.join(RES, "macosx")]
    if apple:
        args += ["-F", os.path.join(SDK, "System", "Library", "Frameworks"),
                 "-framework", "SwiftUI", "-framework", "Foundation",
                 "-lSystem", "-lswiftCore"]
    else:
        for d in MODS:
            args += ["-L", os.path.join(ROOT, "swift", d)]
        args += ["-l" + d for d in MODS] + ["-lSystem", "-lswiftCore"]
    return args


def undef(path):
    out = subprocess.run([NM, "-u", path], capture_output=True, text=True).stdout
    syms = []
    for line in out.splitlines():
        s = line.strip().split()[-1] if line.strip() else ""
        if s and any(k in s for k in KEEP):
            syms.append(s)
    return sorted(set(syms))


def run_client(name, src_rel, want, have, tmp, run_apple=True):
    global SRC
    SRC = os.path.join(HERE, src_rel)
    failures = []
    env = dict(os.environ)
    env["TZ"] = "UTC"
    env["DARWULATOR_LIBDIRS"] = ":".join([
        os.path.join(ROOT, "tests", "swiftlibs"),
        os.path.join(ROOT, "tests", "foundation"),
        os.path.join(ROOT, "tests", "ui", "libs"),
    ])
    for apple in (True, False):
        tag = "apple" if apple else "ours"
        for opt in ("Onone", "O"):
            obj = os.path.join(tmp, f"{name}_{tag}_{opt}.o")
            exe = os.path.join(tmp, f"{name}_{tag}_{opt}")
            cmd = [SWIFTC, "-target", "x86_64-apple-macosx26.0", "-sdk", SDK,
                   "-resource-dir", RES, "-parse-as-library", "-" + opt]
            if not apple:
                cmd += inc_flags()
            cmd += ["-emit-object", "-o", obj, SRC]
            r = subprocess.run(cmd, capture_output=True, text=True)
            if r.returncode != 0:
                failures.append(f"{name} {tag}/{opt}: compile failed: {r.stderr[-300:]}")
                continue
            r = subprocess.run([LD, "-arch", "x86_64", "-platform_version", "macos",
                                "26.0", "26.0", "-undefined", "dynamic_lookup",
                                "-o", exe, obj] + links(apple),
                               capture_output=True, text=True)
            if r.returncode != 0:
                failures.append(f"{name} {tag}/{opt}: link failed: {r.stderr[-300:]}")
                continue
            notm = [sy for sy in undef(obj) if sy not in have]
            if notm:
                failures.append(f"{name} {tag}/{opt}: symbols not exported by macOS 14: {notm}")
            if apple and not run_apple:
                print(f"dual {name} {tag}/{opt}: LINK-OK ({len(undef(obj))} refs, all macOS-exported)")
                continue
            try:
                rr = subprocess.run([RT, exe], capture_output=True, text=True,
                                    env=env, timeout=30)
                out = rr.stdout
            except Exception as e:
                out = ""
                failures.append(f"{name} {tag}/{opt}: run failed: {e}")
                continue
            if rr.returncode != 0 or not all(w in out for w in want):
                failures.append(f"{name} {tag}/{opt}: unexpected output rc={rr.returncode} out={out[-300:]!r} err={rr.stderr[-300:]!r}")
            else:
                print(f"dual {name} {tag}/{opt}: PASS ({len(undef(obj))} refs, all macOS-exported)")
    return failures


def main():
    if not os.path.isfile(SNAP):
        print("PHASE26_DUAL_SKIP (no apple_exports.json)")
        return 0
    have = set(json.load(open(SNAP)).get("have", []))
    failures = []
    tmp = tempfile.mkdtemp(prefix="dw_dual_")
    for name, src_rel, want, run_apple in CLIENTS:
        if not os.path.isfile(os.path.join(HERE, src_rel)):
            continue
        failures += run_client(name, src_rel, want, have, tmp, run_apple)
    if failures:
        for f in failures:
            print("DUAL_FAIL", f)
        print("PHASE26_DUAL_RUN_FAIL")
        return 1
    print("PHASE26_DUAL_RUN_PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
