#!/usr/bin/env python3
"""Corpus gap scanner: for each app in apps.json, compare its undefined
Mach-O symbols (llvm-nm -u) against the symbols exported by darwulator-rt
(--dump-symbols) and print the missing ones, most-common first.

Usage: python3 tests/corpus_real/scan.py [--json out.json]
This does not run the binaries; it only reports what to implement next.
"""
import json, os, subprocess, sys
from collections import Counter

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
RT = os.path.join(ROOT, "target", "release", "darwulator-rt")


def run(cmd):
    return subprocess.run(cmd, capture_output=True, text=True).stdout


def main():
    apps = json.load(open(os.path.join(HERE, "apps.json")))["apps"]
    rt_syms = set(run([RT, "--dump-symbols"]).split())
    # Framework dylibs (IOKit/Security/Foundation/...) export the rest.
    import glob
    for d in ("tests/tier2", "tests/swiftlibs", "tests/foundation"):
        for f in glob.glob(os.path.join(ROOT, d, "*.dylib")):
            for line in run(["llvm-nm", "-gU", f]).splitlines():
                p = line.split()
                if len(p) >= 3 and p[1] in ("T", "S", "D", "B", "R"):
                    rt_syms.add(p[2])
    common = Counter()
    report = {}
    for a in apps:
        path = os.path.join(HERE, a["binary"])
        need = {l.split()[-1] for l in run(["llvm-nm", "-u", path]).splitlines() if l.strip()}
        # resolve $DARWIN_EXTSN / $INODE64 / $NOCANCEL variants to base names
        missing = sorted(s for s in need
                         if s not in rt_syms and s.split("$")[0] not in rt_syms)
        report[a["name"]] = {"total": len(need), "missing": missing}
        for m in missing:
            common[m] += 1
        print(f"{a['name']}: {len(need)} imports, {len(missing)} missing")
        if missing:
            print("   " + " ".join(missing[:20]) + (" ..." if len(missing) > 20 else ""))
    print("\nmost common missing symbols:")
    for sym, n in common.most_common(20):
        print(f"  {n}x {sym}")
    if "--json" in sys.argv:
        out = sys.argv[sys.argv.index("--json") + 1]
        json.dump(report, open(out, "w"), indent=2)
    return 0


if __name__ == "__main__":
    sys.exit(main())
