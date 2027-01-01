#!/usr/bin/env python3
"""Host-OS boundary gate (mirrors windulator's tools/abi/host_gate.py).

`crates/hostsys` (darwulator-hostsys) is the ONLY place allowed to talk to
the host kernel directly: raw syscalls / `asm!`, `extern "C"` libc bindings,
`std::fs`, `std::process`, `std::thread`, `std::net`, `std::time`.

Every other crate is Darwin-ABI logic that will be re-hosted on a microkernel
backend (easyos darwinserver).  This gate reports direct host-API usage
outside crates/hostsys and compares it to tests/abi/host_baseline.json.  Counts
may only go DOWN: a new direct usage fails the gate.  Run with
--update-baseline after migrating code.
"""
import json
import os
import re
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
BASELINE = os.path.join(ROOT, "tests", "abi", "host_baseline.json")

PATTERNS = [
    ("extern_c", r'extern\s+"C"\s*\{'),
    ("std_fs", r'std::fs::'),
    ("std_process", r'std::process::'),
    ("std_thread", r'std::thread::'),
    ("std_net", r'std::net::'),
    ("std_time", r'std::time::(?:SystemTime|Instant)'),
    ("raw_syscall", r'\basm!\(\s*\n?\s*"syscall"'),
    ("dlopen", r'\bdlopen\s*\('),
    ("proc_self", r'"/proc/self'),
]
LABELS = [p[0] for p in PATTERNS]


def strip_comments(src):
    src = re.sub(r'//[^\n]*', '', src)
    src = re.sub(r'/\*.*?\*/', '', src, flags=re.S)
    return src


def scan():
    per_file = {}
    for base, _dirs, files in os.walk(os.path.join(ROOT, "crates")):
        for fn in sorted(files):
            if not fn.endswith(".rs"):
                continue
            path = os.path.join(base, fn)
            rel = os.path.relpath(path, ROOT).replace(os.sep, "/")
            # unixulator layout: crates/hostsys is the easyos boundary (exempt);
            # the host-side dev runtime (crates/rt, hostsys-host, loader, dyld,
            # libsystem, objc, corefoundation, darwinserver) is a separate
            # development workspace, not part of the ring-3 server.
            if rel.startswith("crates/hostsys/") or rel.startswith("crates/hostsys-host/"):
                continue
            if rel.split("/")[1] in ("rt", "loader", "dyld", "libsystem", "objc", "corefoundation", "darwinserver"):
                continue
            # (dw-unix/darwin-lator removed: ux-unix is reused from unixulator)
            src = strip_comments(open(path, errors="replace").read())
            counts = {lab: len(re.findall(rx, src)) for lab, rx in PATTERNS}
            if any(counts.values()):
                per_file[rel] = counts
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
        os.makedirs(os.path.dirname(BASELINE), exist_ok=True)
        json.dump({"totals": cur, "files": per_file}, open(BASELINE, "w"), indent=2, sort_keys=True)
        print("host gate: baseline written")
        return 0
    bt = base.get("totals", {})
    grew = []
    for lab in LABELS:
        if cur[lab] > bt.get(lab, 0):
            grew.append(f"{lab}: {cur[lab]} > baseline {bt.get(lab, 0)}")
    bf = base.get("files", {})
    for rel, c in sorted(per_file.items()):
        for lab, v in c.items():
            if v > bf.get(rel, {}).get(lab, 0):
                grew.append(f"  {rel}: {lab} {v} > {bf.get(rel, {}).get(lab, 0)}")
    if grew:
        print("HOST_GATE_FAIL (direct host API usage grew outside crates/hostsys):")
        for g in grew[:40]:
            print("  " + g)
        print("Migrate the code to darwulator_hostsys::host() or update the baseline with --update-baseline.")
        return 1
    print("HOST_GATE_PASS " + " ".join(f"{k}={cur[k]}" for k in LABELS))
    return 0


if __name__ == "__main__":
    sys.exit(main())
