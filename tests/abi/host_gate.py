#!/usr/bin/env python3
"""Host-OS boundary gate for darwulator (unixulator layout).

The ring-3 server at the repo root (src/, crates/{abi-layout,hostsys,dw-unix,
darwin-lator}) must not touch the host OS directly: the only crate allowed to
is `crates/hostsys` (easyos backend over easyrt/easy-svc).  Everything else is
portable no_std logic.  The host-side development runtime (`crates/rt`,
`crates/hostsys-host`, `crates/{loader,dyld,libsystem,objc,corefoundation}`,
`crates/darwinserver`) is a separate dev workspace and is NOT scanned here.

Usage:
  python3 tests/abi/host_gate.py                  # check against baseline
  python3 tests/abi/host_gate.py --update-baseline
"""
import json, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
BASELINE = os.path.join(HERE, "host_baseline.json")

PATTERNS = [
    ("extern_c", r'extern\s+"C"\s*\{'),
    ("asm_syscall", r'asm!\(\s*"syscall"'),
    ("dlopen", r'\bdlopen\s*\('),
    ("proc_self", r'"/proc/self'),
    ("std_fs", r'std::fs::'),
    ("std_process", r'std::process::'),
    ("std_thread", r'std::thread::'),
    ("std_net", r'std::net::'),
    ("std_path", r'std::path::'),
    ("std_env", r'std::env::'),
]
LABELS = [p[0] for p in PATTERNS]

# The host-boundary layer (easyos backend) is exempt.
EXEMPT_PREFIXES = ("crates/hostsys/",)
SCAN_DIRS = ("src", "crates/abi-layout", "crates/dw-unix", "crates/darwin-lator")

def strip_comments(src):
    src = re.sub(r"//[^\n]*", "", src)
    src = re.sub(r"/\*.*?\*/", "", src, flags=re.S)
    return src

def rel(path):
    return os.path.relpath(path, ROOT).replace(os.sep, "/")

def scan():
    per_file = {}
    for base_rel in SCAN_DIRS:
        base = os.path.join(ROOT, base_rel)
        if not os.path.isdir(base):
            continue
        for dirpath, _dirs, files in os.walk(base):
            for fn in sorted(files):
                if not fn.endswith(".rs"):
                    continue
                path = os.path.join(dirpath, fn)
                r = rel(path)
                if any(r.startswith(p) for p in EXEMPT_PREFIXES):
                    continue
                src = strip_comments(open(path, errors="replace").read())
                counts = {lab: len(re.findall(rx, src)) for lab, rx in PATTERNS}
                if any(counts.values()):
                    per_file[r] = counts
    return per_file

def totals(per_file):
    out = {lab: 0 for lab in LABELS}
    for c in per_file.values():
        for k, v in c.items():
            out[k] += v
    return out

def main():
    update = "--update-baseline" in sys.argv
    per_file = scan()
    cur = totals(per_file)
    base = json.load(open(BASELINE)) if os.path.isfile(BASELINE) else None
    if update or base is None:
        json.dump({"totals": cur, "files": per_file,
                   "policy": {"exempt": list(EXEMPT_PREFIXES),
                              "note": "ring-3 server crates must stay host-free; only crates/hostsys is exempt"}},
                  open(BASELINE, "w"), indent=2, sort_keys=True)
        print("host gate: baseline written")
        return 0
    bt = base.get("totals", {})
    grew = []
    for lab in LABELS:
        if cur[lab] > bt.get(lab, 0):
            grew.append(f"{lab}: {cur[lab]} > baseline {bt.get(lab, 0)}")
    bf = base.get("files", {})
    for r, c in sorted(per_file.items()):
        for lab, v in c.items():
            if v > bf.get(r, {}).get(lab, 0):
                grew.append(f"  {r}: {lab} {v} > {bf.get(r, {}).get(lab, 0)}")
    print("host gate: " + " ".join(f"{lab}={cur[lab]}" for lab in LABELS))
    if grew:
        print("HOST_GATE_FAIL:")
        for g in grew:
            print("  " + g)
        return 1
    print("HOST_GATE_PASS")
    return 0

if __name__ == "__main__":
    sys.exit(main())
