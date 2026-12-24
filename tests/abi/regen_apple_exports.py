#!/usr/bin/env python3
"""Regenerate tests/abi/apple_exports.json from the connected macOS VM probe."""
import base64, json, os, subprocess, sys, tempfile, urllib.request

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
HERE = os.path.join(ROOT, "tests", "abi")
CLIENTS = os.path.join(HERE, "apple_clients")
SNAP = os.path.join(HERE, "apple_exports.json")
SDK = os.environ.get("MACOSX_SDK", "/root/work/sdk/MacOSX.sdk")
SWIFTC = os.environ.get("SWIFTC", "/root/work/swift-toolchain/usr/bin/swiftc")
RES = os.environ.get("SWIFT_RESOURCE_DIR", "/root/work/swift-osx/usr/lib/swift")
NM = "/usr/bin/llvm-nm"
LD = "/usr/bin/ld64.lld"
KEEP = ("7SwiftUI", "So8NSBundle", "10Foundation", "12CoreGraphics", "QuartzCore",
        "AppKit", "Combine", "7Combine", "11Observation", "So9NSDecimal")
API = "http://127.0.0.1:47591"


def vm_exec(cmd, timeout=120):
    req = urllib.request.Request(API + "/exec",
                                 data=json.dumps({"shell": cmd}).encode())
    return urllib.request.urlopen(req, timeout=timeout).read().decode()


def vm_put(path, data):
    req = urllib.request.Request(API + "/put",
                                 data=json.dumps({"path": path,
                                                  "data_b64": base64.b64encode(data).decode()}).encode())
    return urllib.request.urlopen(req, timeout=30).read().decode()


def main():
    # Collect all symbols referenced by clients in both Apple and our builds.
    syms = set()
    tmp = tempfile.mkdtemp(prefix="dw_regen_")
    for src in sorted(os.listdir(CLIENTS)):
        if not src.endswith(".swift"):
            continue
        path = os.path.join(CLIENTS, src)
        for apple in (True, False):
            for opt in ("Onone", "O"):
                obj = os.path.join(tmp, f"{src}_{apple}_{opt}.o")
                cmd = [SWIFTC, "-target", "x86_64-apple-macosx26.0", "-sdk", SDK,
                       "-resource-dir", RES, "-parse-as-library", "-" + opt]
                if not apple:
                    for d in ("Foundation", "ObjectiveC", "CoreGraphics", "QuartzCore",
                              "AppKit", "SwiftUI", "Observation", "Metal", "Combine",
                              "OSLog", "UniformTypeIdentifiers", "UserNotifications",
                              "Dispatch"):
                        cmd += ["-I", os.path.join(ROOT, "swift", d)]
                    cmd += ["-I", os.path.join(ROOT, "swift", "Foundation", "include")]
                cmd += ["-emit-object", "-o", obj, path]
                r = subprocess.run(cmd, capture_output=True, text=True)
                if r.returncode != 0:
                    continue
                out = subprocess.run([NM, "-u", obj], capture_output=True, text=True).stdout
                for line in out.splitlines():
                    sy = line.strip().split()[-1] if line.strip() else ""
                    if sy and any(k in sy for k in KEEP):
                        syms.add(sy)
    # Entries the current snapshot lists (keep all that still resolve).
    snap = json.load(open(SNAP))
    for sy in snap.get("have", []):
        syms.add(sy)
    syms = sorted(syms)
    vm_put("/tmp/p272_syms.txt", ("\n".join(syms) + "\n").encode())
    out = vm_exec("/tmp/probe /tmp/p272_syms.txt 2>/dev/null", timeout=180)
    try:
        j = json.loads(out)
        text = j.get("stdout", "")
    except Exception:
        text = out
    have, miss = [], []
    for line in text.splitlines():
        parts = line.strip().split(None, 1)
        if len(parts) != 2:
            continue
        tag, name = parts
        if tag == "HAVE":
            have.append(name)
        elif tag == "MISS":
            miss.append(name)
    for sy in syms:
        if sy not in have and sy not in miss:
            miss.append(sy)
    have, miss = sorted(set(have)), sorted(set(miss))
    json.dump({"have": have, "miss": miss}, open(SNAP, "w"), indent=1)
    print(f"apple_exports.json: have={len(have)} miss={len(miss)}")
    for m in miss:
        print("  MISS", m)


if __name__ == "__main__":
    main()
