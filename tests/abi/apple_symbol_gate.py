#!/usr/bin/env python3
"""P25.2b: Apple-SDK client undefined-symbol resolution gate.

Compiles a small set of portable Swift sources against the APPLE SDK (so the
object files are Apple-ABI clients), extracts their undefined SwiftUI symbols
with llvm-nm, and reports how many our libSwiftUI.dylib exports.  This is the
dynamic view of the L2 gap (the static view is tests/oracle/conformance.py).

  DW_ORACLE_REGEN=1  write tests/abi/apple_symbol_gate.json (baseline)
  otherwise          fail if a baseline-resolved symbol disappears or the
                     missing-symbol list changes (new missing symbols fail).

Clients live in tests/abi/apple_clients/*.swift; each must compile unchanged
with the Apple SDK (no imports beyond Apple frameworks).
"""
import json, os, re, subprocess, sys, tempfile, glob

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
HERE = os.path.join(ROOT, "tests", "abi")
CLIENTS = os.path.join(HERE, "apple_clients")
OUT = os.path.join(HERE, "apple_symbol_gate.json")
SDK = os.environ.get("MACOSX_SDK", "/root/work/sdk/MacOSX.sdk")
SWIFTC = os.environ.get("SWIFTC", "/root/work/swift-toolchain/usr/bin/swiftc")
RES = os.environ.get("SWIFT_RESOURCE_DIR", "/root/work/swift-osx/usr/lib/swift")
NM = "/usr/bin/llvm-nm"
# All our framework dylibs participate (SwiftUI, Combine, Observation, ...).
LIBM = {
    "SwiftUI": os.path.join(ROOT, "swift", "SwiftUI", "libSwiftUI.dylib"),
    "Combine": os.path.join(ROOT, "swift", "Combine", "libCombine.dylib"),
    "Observation": os.path.join(ROOT, "swift", "Observation", "libObservation.dylib"),
    "Foundation": os.path.join(ROOT, "swift", "Foundation", "libFoundation.dylib"),
    "AppKit": os.path.join(ROOT, "swift", "AppKit", "libAppKit.dylib"),
}
LIB = LIBM["SwiftUI"]


def exported_symbols(lib):
    if not os.path.isfile(lib):
        return set()
    out = subprocess.run([NM, "-gU", lib], capture_output=True, text=True).stdout
    syms = set()
    for line in out.splitlines():
        p = line.split()
        if len(p) == 3:
            syms.add(p[2])
    return syms


def client_undefined(src, tmp):
    obj = os.path.join(tmp, os.path.basename(src) + ".o")
    r = subprocess.run([SWIFTC, "-target", "x86_64-apple-macosx26.0", "-sdk", SDK,
                        "-resource-dir", RES, "-parse-as-library", "-emit-object",
                        "-I", os.path.join(ROOT, "swift", "CoreTransferable"),
                        "-o", obj, src], capture_output=True, text=True)
    if r.returncode != 0:
        return None, r.stderr[-400:]
    out = subprocess.run([NM, "-u", obj], capture_output=True, text=True).stdout
    und = [l.strip() for l in out.splitlines() if l.strip()]
    return und, ""


def main():
    regen = os.environ.get("DW_ORACLE_REGEN") == "1"
    srcs = sorted(glob.glob(os.path.join(CLIENTS, "*.swift")))
    if not srcs:
        print("PHASE25_APPLE_SYMGATE_SKIP (no clients)")
        return 0
    ours = set()
    for lib in LIBM.values():
        ours |= exported_symbols(lib)
    appkit_objc_classes = set(s for s in exported_symbols(LIBM["AppKit"]) if s.startswith("_OBJC_CLASS_$_NS"))
    clients = {}
    tmp = tempfile.mkdtemp(prefix="dw_abi_gate_")
    for src in srcs:
        name = os.path.basename(src)[:-6]
        und, err = client_undefined(src, tmp)
        if und is None:
            print("CLIENT COMPILE FAIL", name, err)
            return 1
        ui = [s for s in und if "7SwiftUI" in s or "7Combine" in s or "11Observation" in s or "10Foundation" in s
              or "6AppKit" in s or s in appkit_objc_classes]
        missing = sorted(s for s in ui if s not in ours)
        resolved = sorted(s for s in ui if s in ours)
        clients[name] = {"undefined": len(ui), "resolved": len(resolved),
                         "missing": missing}
        print("%-24s undefined=%3d resolved=%3d (%.1f%%) missing=%d" % (
            name, len(ui), len(resolved), 100.0 * len(resolved) / max(1, len(ui)), len(missing)))
    if regen or not os.path.isfile(OUT):
        json.dump(clients, open(OUT, "w"), indent=1, sort_keys=True)
        print("apple_symbol_gate: wrote baseline")
        print("PHASE25_APPLE_SYMGATE_PASS")
        return 0
    base = json.load(open(OUT))
    bad = 0
    for name, c in clients.items():
        b = base.get(name)
        if not b:
            print("NEW CLIENT", name, "(not in baseline; regenerate)")
            bad += 1
            continue
        if c["resolved"] < b["resolved"]:
            print("REGRESSION", name, "resolved", b["resolved"], "->", c["resolved"])
            bad += 1
        newmiss = sorted(set(c["missing"]) - set(b["missing"]))
        if newmiss:
            print("NEW MISSING SYMBOLS", name, len(newmiss))
            for s in newmiss[:20]:
                print("   ", s)
            bad += 1
    if bad:
        print("PHASE25_APPLE_SYMGATE_FAIL")
        return 1
    print("PHASE25_APPLE_SYMGATE_PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
