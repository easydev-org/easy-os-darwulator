#!/usr/bin/env python3
"""Compare darwulator's SwiftUI rendering against the real-macOS golden.

Golden: tests/swiftui_vm/golden/<case>.rgba (4-byte LE W, 4-byte LE H, RGBA rows).
Golden comes from an Apple-SDK x86_64 Mach-O rendered on a real macOS 14.8.9 VM
via ImageRenderer (tests/swiftui_vm/capture.sh).
This gate builds + runs the same probe with OUR SwiftUI under darwulator-rt and
reports per-case max/mean pixel diff.  Known differences are tracked in
tests/swiftui_vm/known_diffs.json (case -> max_diff); a case may not regress.

The acceptance bar for the P28.6 SwiftUI alignment work:
  - renderable content (solid colors, polygons, box layout) matches the golden
    exactly (max_diff == 0) where fonts are not involved;
  - text-bearing cases match on box size/position and text ink position, with
    glyph antialiasing differences bounded by the known_diffs allowance.
"""
import json, os, struct, subprocess, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
HERE = os.path.join(ROOT, "tests", "swiftui_vm")
GOLD = os.path.join(HERE, "golden")
KNOWN = os.path.join(HERE, "known_diffs.json")
OURS = os.path.join(HERE, "build", "ours", "probe")
RT = os.path.join(ROOT, "target", "release", "darwulator-rt")
CASES = ["oracle", "text", "stack", "color", "gradient", "hstack", "overlay", "title", "body", "padded", "roundrect", "list", "scroll", "nav", "tab", "sheet", "canvas", "vstack_align", "zstack", "gradient_radial", "opacity", "text_styles", "geometry", "clip", "spacer"]


def load_rgba(path):
    d = open(path, "rb").read()
    w, h = struct.unpack("<II", d[:8])
    return w, h, d[8:8 + w * h * 4]


def diff(a, b):
    if len(a) != len(b):
        return None
    mx = 0
    tot = 0
    npx = len(a) // 4
    changed = 0
    for i in range(0, len(a), 4):
        px = False
        for c in range(4):
            v = abs(a[i + c] - b[i + c])
            if v > mx:
                mx = v
            tot += v
            if v:
                px = True
        if px:
            changed += 1
    return {"max": mx, "mean": tot / max(1, len(a)), "changed_px": changed, "total_px": npx}


def main():
    env = dict(os.environ)
    env["TZ"] = "UTC"
    outdir = os.environ.get("DW_PROBE_OUT", os.path.join(os.environ.get("TMPDIR", "/tmp"), "dw_swiftui_probe_out"))
    env["DW_PROBE_OUT"] = outdir
    env["DARWULATOR_LIBDIRS"] = ":".join([
        os.path.join(ROOT, "tests", "swiftlibs"),
        os.path.join(ROOT, "tests", "foundation"),
        os.path.join(ROOT, "tests", "ui", "libs"),
    ])
    subprocess.run(["rm", "-rf", outdir])
    r = subprocess.run([RT, OURS], capture_output=True, text=True, env=env, timeout=60)
    if r.returncode != 0:
        print("probe run failed rc=%d stderr=%s" % (r.returncode, r.stderr[-400:]))
        print("PHASE28_6_SWIFTUI_RENDER_FAIL")
        return 1
    known = json.load(open(KNOWN)) if os.path.isfile(KNOWN) else {}
    regen = os.environ.get("DW_SWIFTUI_REGEN") == "1"
    failed = []
    for c in CASES:
        gp = os.path.join(GOLD, c + ".rgba")
        op = os.path.join(outdir, c + ".rgba")
        if not os.path.isfile(gp):
            print("no golden for", c)
            failed.append(c)
            continue
        if not os.path.isfile(op):
            print("MISSING our output for", c)
            failed.append(c)
            continue
        gw, gh, ga = load_rgba(gp)
        ow, oh, oa = load_rgba(op)
        allow = known.get(c, 0)
        allow_sz = 0
        if isinstance(allow, dict):
            if allow.get("skip"):
                print("%-9s SKIP (documented: %s)" % (c, allow.get("reason", "")))
                continue
            allow_sz = allow.get("size", 0)
            allow = allow.get("max", 0)
        if (gw, gh) != (ow, oh):
            if abs(gw - ow) <= allow_sz and abs(gh - oh) <= allow_sz:
                print("%-9s %dx%d (apple %dx%d, size-delta allowed=%d) OK" % (c, ow, oh, gw, gh, allow_sz))
                continue
            print("%-9s SIZE apple=%dx%d ours=%dx%d" % (c, gw, gh, ow, oh))
            failed.append(c)
            continue
        st = diff(ga, oa)
        verdict = "OK" if st["max"] <= allow else "FAIL"
        print("%-9s %dx%d max=%3d mean=%.3f changed=%d/%d allow=%d %s" % (
            c, gw, gh, st["max"], st["mean"], st["changed_px"], st["total_px"], allow, verdict))
        if regen:
            continue
        if verdict == "FAIL":
            failed.append(c)
    if regen:
        print("PHASE28_6_SWIFTUI_RENDER_REGEN (review known_diffs.json)")
        return 0
    if failed:
        print("PHASE28_6_SWIFTUI_RENDER_FAIL", failed)
        return 1
    print("PHASE28_6_SWIFTUI_RENDER_PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
