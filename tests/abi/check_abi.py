#!/usr/bin/env python3
"""ABI surface gate: compare each module's public symbol graph with the
recorded baseline and fail on removed/changed declarations (ABI drift).

Usage: check_abi.py <baseline.json> <swift-dir>
Set DW_ABI_REGEN=1 to rewrite the baseline from the current modules.
"""
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
SYM_DIR = os.path.join(HERE, "symbolgraphs")
MODULES = ["ObjectiveC", "Observation", "CoreGraphics", "QuartzCore", "CoreText",
           "Foundation", "AppKit", "SwiftUI", "Metal"]


def load_surface():
    surf = {}
    for m in MODULES:
        p = os.path.join(SYM_DIR, m + ".symbols.json")
        if not os.path.isfile(p):
            continue
        d = json.load(open(p))
        syms = {}
        for s in d.get("symbols", []):
            ident = s.get("identifier", {})
            key = ident.get("precise") or ident.get("interfaceLanguage", "") + ":" + s.get("pathComponent", {}).get("title", "")
            decl = s.get("declarationFragments", [])
            sig = "".join(f.get("spelling", "") for f in decl)
            syms[key] = {
                "kind": s.get("kind", {}).get("identifier", ""),
                "title": s.get("pathComponents", []),
                "sig": sig,
                "access": s.get("accessLevel", ""),
            }
        surf[m] = syms
    return surf


def main():
    if len(sys.argv) < 2:
        print("usage: check_abi.py <baseline.json>")
        return 2
    baseline_path = sys.argv[1]
    cur = load_surface()
    if os.environ.get("DW_ABI_REGEN") == "1" or not os.path.isfile(baseline_path):
        json.dump(cur, open(baseline_path, "w"), indent=1, sort_keys=True)
        total = sum(len(v) for v in cur.values())
        print(f"abi: wrote baseline with {total} symbols")
        return 0
    base = json.load(open(baseline_path))
    removed = 0
    changed = 0
    added = 0
    for m in sorted(set(base) | set(cur)):
        b = base.get(m, {})
        c = cur.get(m, {})
        for k in b:
            if k not in c:
                removed += 1
                print(f"ABI REMOVED {m}: {k}")
            elif b[k].get("sig") != c[k].get("sig"):
                changed += 1
                print(f"ABI CHANGED {m}: {k}\n  was: {b[k].get('sig')}\n  now: {c[k].get('sig')}")
        for k in c:
            if k not in b:
                added += 1
    total = sum(len(v) for v in cur.values())
    if removed or changed:
        print(f"abi: modules={len(cur)} symbols={total} added={added} removed={removed} changed={changed}")
        print("PHASE15_ABI_SURFACE_FAIL")
        return 1
    print("PHASE15_ABI_SURFACE_PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
