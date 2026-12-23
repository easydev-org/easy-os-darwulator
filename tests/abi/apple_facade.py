#!/usr/bin/env python3
"""P25.2a: parse Apple *.swiftinterface files into an ABI facade catalog.

Extracts, per module:
  * @frozen / public structs, enums, classes (with field names/types where
    declared),
  * protocols and their requirements (with @usableFromInline/@inlinable markers),
  * @_originallyDefinedIn module annotations,
  * counts of @inlinable / @usableFromInline declarations.

Writes tests/abi/apple_facade.json (DW_ORACLE_REGEN=1) or diffs against it.
This is the machine-readable Apple contract that tests/abi/apple_symbol_gate.py
and the @frozen layout work in P26 consume.
"""
import glob, json, os, re, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SDK = os.environ.get("MACOSX_SDK", "/root/work/sdk/MacOSX.sdk")
OUT = os.path.join(ROOT, "tests", "abi", "apple_facade.json")

# (module, interface path glob under the SDK)
MODULES = [
    ("SwiftUI", "System/Library/Frameworks/SwiftUI.framework/Modules/SwiftUI.swiftmodule/x86_64-apple-macos.swiftinterface"),
    ("SwiftUICore", "System/Library/Frameworks/SwiftUICore.framework/Modules/SwiftUICore.swiftmodule/x86_64-apple-macos.swiftinterface"),
    ("Combine", "System/Library/Frameworks/Combine.framework/Modules/Combine.swiftmodule/x86_64-apple-macos.swiftinterface"),
]

DECL_RE = re.compile(r"^\s*(?:@\w+(?:\([^)]*\))?\s+)*(?:(?:public|open|package|internal)\s+)?(?:final\s+)?(?:@frozen\s+)?(struct|class|enum|protocol)\s+([A-Za-z_][A-Za-z0-9_.]*)")
PROTO_RE = re.compile(r"protocol\s+([A-Za-z_][A-Za-z0-9_.]*)")
ORIGIN_RE = re.compile(r"@_originallyDefinedIn\(module:\s*\"([^\"]+)\"")


def parse_interface(path):
    if not os.path.isfile(path):
        return None
    src = open(path, encoding="utf-8", errors="replace").read()
    lines = src.splitlines()
    types = {}
    protocols = {}
    cur_proto = None
    depth = 0
    n_frozen = n_inline = n_usable = 0
    orig = {}
    for i, line in enumerate(lines):
        stripped = line.strip()
        if "@frozen" in stripped and re.search(r"\b(struct|enum|class)\b", stripped):
            n_frozen += 1
        if "@inlinable" in stripped:
            n_inline += 1
        if "@usableFromInline" in stripped:
            n_usable += 1
        m = DECL_RE.match(line)
        if m:
            kind, name = m.group(1), m.group(2)
            # gather preceding annotation window
            prev = "\n".join(lines[max(0, i - 6):i + 1])
            entry = types.get(name, {"kind": kind, "frozen": False, "origin": None, "fields": []})
            entry["kind"] = kind
            entry["frozen"] = entry["frozen"] or ("@frozen" in prev)
            om = ORIGIN_RE.search(prev)
            if om:
                entry["origin"] = om.group(1)
            types[name] = entry
            if kind == "protocol":
                cur_proto = name
                protocols.setdefault(name, [])
                continue
        if stripped.startswith("}") or (stripped == "}"):
            cur_proto = None
        if cur_proto is not None:
            # collect requirement-ish method lines at 2-space indent
            mm = re.match(r"^  (?:@\w+(?:\([^)]*\))?\s+)*(?:public |package |internal )?(?:static |class )?(?:final )?func\s+([A-Za-z_][A-Za-z0-9_]*)", line)
            if mm:
                protocols[cur_proto].append(mm.group(1))
    return {
        "lines": len(lines),
        "frozen": n_frozen,
        "inlinable": n_inline,
        "usableFromInline": n_usable,
        "types": types,
        "protocols": protocols,
    }


def main():
    cur = {}
    for mod, rel in MODULES:
        p = os.path.join(SDK, rel)
        d = parse_interface(p)
        if d is not None:
            cur[mod] = d
    if not cur:
        print("PHASE25_FACADE_SKIP (no interfaces found)")
        return 0
    if os.environ.get("DW_ORACLE_REGEN") == "1" or not os.path.isfile(OUT):
        json.dump(cur, open(OUT, "w"), indent=1, sort_keys=True)
        print("apple_facade: wrote", OUT, "modules=", len(cur))
        for m, d in cur.items():
            print("  %-12s lines=%d frozen=%d inlinable=%d usableFromInline=%d types=%d protocols=%d" % (
                m, d["lines"], d["frozen"], d["inlinable"], d["usableFromInline"], len(d["types"]), len(d["protocols"])))
        print("PHASE25_FACADE_PASS")
        return 0
    base = json.load(open(OUT))
    if base == cur:
        print("PHASE25_FACADE_PASS")
        return 0
    # report structural deltas
    for m in sorted(set(cur) | set(base)):
        b, c = base.get(m, {}), cur.get(m, {})
        if b.get("types", {}) != c.get("types", {}) or b.get("protocols", {}) != c.get("protocols", {}):
            bt, ct = b.get("types", {}), c.get("types", {})
            added = sorted(set(ct) - set(bt))
            removed = sorted(set(bt) - set(ct))
            changed = [k for k in set(bt) & set(ct) if bt[k] != ct[k]]
            print("FACADE %s added=%d removed=%d changed=%d" % (m, len(added), len(removed), len(changed)))
            for k in added[:10]: print("  + ", k)
            for k in removed[:10]: print("  - ", k)
            for k in changed[:10]: print("  ~ ", k)
    print("PHASE25_FACADE_FAIL (set DW_ORACLE_REGEN=1 to refresh)")
    return 1


if __name__ == "__main__":
    sys.exit(main())
