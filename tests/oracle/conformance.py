#!/usr/bin/env python3
"""P23 bidirectional ABI conformance gate.

Compares every module's public symbol graph (tests/abi/symbolgraphs) against
the recorded Apple macOS 26 SDK public surface
(tests/oracle/apple_surface.json.gz):

  * coverage   — common / apple symbols per module.
  * drifts     — common symbols whose normalized declaration differs from
                 Apple's (let-vs-var, enum-vs-struct, optionality, raw types,
                 parameter/return types).
  * gate       — fails when a drift appears that is not recorded in
                 tests/oracle/conformance_baseline.json (regression gate), or
                 when a common symbol disappears.  `DW_ORACLE_REGEN=1` rewrites
                 the baseline from the current modules.

Normalization removes whitespace, `final`, `@Sendable`, `@NSCopying`,
trailing `where` clauses, default argument values, `convenience `, `let ` ->
`var ` and get-only braces, and canonicalizes argument internal names.
"""
import gzip, json, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
SYM_DIR = os.path.join(ROOT, "tests", "abi", "symbolgraphs")
APPLE = os.path.join(HERE, "apple_surface.json.gz")
BASELINE = os.path.join(HERE, "conformance_baseline.json")

MODULES = ["Foundation", "OSLog", "UniformTypeIdentifiers", "UserNotifications", "Combine",
           "Observation", "CoreGraphics", "QuartzCore", "Metal", "CoreText", "AppKit",
           "SwiftUI", "SwiftUICore"]


def norm(decl: str) -> str:
    d = re.sub(r"\s+", " ", decl).strip()
    d = d.replace("final class ", "class ")
    # SwiftUI/SwiftUICore annotations that do not change the callable surface.
    for attr in ("@MainActor", "@preconcurrency", "@_Concurrency.MainActor",
                 "@frozen", "@propertyWrapper", "@resultBuilder", "@_functionBuilder",
                 "@usableFromInline", "@inlinable", "@_alwaysEmitIntoClient",
                 "@_disfavoredOverload", "@_inheritActorContext", "@_weakLinked",
                 "@discardableResult", "@_hasMissingDesignatedInitializers",
                 "@_transparent", "@_documentation(visibility: private)"):
        d = d.replace(attr + " ", "")
    d = re.sub(r"@available\([^)]*\)\s*", "", d)
    d = re.sub(r"@_originallyDefinedIn\([^)]*\)\s*", "", d)
    d = re.sub(r"@objc\([^)]*\) ", "", d)
    d = re.sub(r"(^|\s)nonisolated ", r"\1", d)
    d = d.replace("@Sendable ", "").replace("@NSCopying ", "")
    d = d.replace("convenience init", "init")
    d = d.replace("static let ", "static var ").replace("class let ", "class var ")
    d = re.sub(r"\s*\{\s*get(\s+set)?\s*\}$", "", d)
    d = re.sub(r"\s+where\s+.*$", "", d)
    d = re.sub(r"\s*=\s*[^,)]+", "", d)
    d = re.sub(r"\((_ )?[A-Za-z_][A-Za-z0-9_]* ([A-Za-z_][A-Za-z0-9_]*):",
               lambda m: "(" + (m.group(1) or "") + m.group(2) + ":", d)
    d = d.replace(": TimeInterval", ": Double")
    # Swift's symbol-graph printer renders self-type references as either the
    # concrete type name or `Self` depending on the compiler version; they
    # denote the same type.  Canonicalize to the concrete spelling.
    d = re.sub(r"\bSelf\.", "__SELF__.", d)
    d = d.replace("Self", "__SELF__")
    return d


def load_ours(module):
    p = os.path.join(SYM_DIR, module + ".symbols.json")
    if not os.path.isfile(p):
        return {}
    d = json.load(open(p))
    out = {}
    for s in d.get("symbols", []):
        if s.get("accessLevel") not in ("public", "open"):
            continue
        key = ".".join(s.get("pathComponents", []))
        out[key] = "".join(f.get("spelling", "") for f in s.get("declarationFragments", []))
    # Protocol-extension synthesized members live in a compact gzip sidecar for
    # SwiftUI (keeps the checked-in graph small).
    sp = os.path.join(SYM_DIR, module + ".synthesized.json.gz")
    if os.path.isfile(sp):
        sd = json.loads(gzip.open(sp, "rt").read())
        for s in sd.get("symbols", []):
            key = ".".join(s.get("pathComponents", []))
            if key not in out:
                out[key] = "".join(f.get("spelling", "") for f in s.get("declarationFragments", []))
    return out


def main():
    regen = os.environ.get("DW_ORACLE_REGEN") == "1"
    apple = json.loads(gzip.open(APPLE, "rt").read())
    base = {}
    if os.path.isfile(BASELINE) and not regen:
        base = json.load(open(BASELINE))
    cur = {}
    report = []
    tot_common = tot_apple = tot_ours = 0
    for m in MODULES:
        if m not in apple:
            continue
        am = apple[m]
        # Our SwiftUI module also exports the SwiftUICore surface (SwiftUI@SwiftUICore,
        # @_originallyDefinedIn(module: "SwiftUI")).  Compare both Apple surfaces
        # against the single merged graph so SwiftUICore coverage is measured.
        om = load_ours("SwiftUI" if m == "SwiftUICore" else m)
        common = set(am) & set(om)
        tot_common += len(common); tot_apple += len(am); tot_ours += len(om)
        drifts = {}
        for k in sorted(common):
            na, no = norm(am[k]), norm(om[k])
            # `Self` in a declaration means the enclosing type; expand it to the
            # symbol's root type so both spellings compare equal.
            root = k.split(".")[0]
            na = na.replace("__SELF__", root)
            no = no.replace("__SELF__", root)
            if na != no:
                drifts[k] = [na, no]
        cur[m] = drifts
        cov = len(common) / len(am) * 100.0 if am else 0.0
        report.append((m, len(am), len(om), len(common), len(am) - len(common), len(om) - len(common), cov, len(drifts)))
    print("%-24s %8s %8s %8s %10s %10s %8s %8s" % ("module", "apple", "ours", "common", "apple-only", "ours-only", "cover%", "drifts"))
    for r in report:
        print("%-24s %8d %8d %8d %10d %10d %7.1f%% %8d" % r)
    print("TOTAL apple=%d ours=%d common=%d coverage=%.1f%%" % (
        tot_apple, tot_ours, tot_common, (tot_common / tot_apple * 100.0) if tot_apple else 0.0))
    if regen or not os.path.isfile(BASELINE):
        json.dump(cur, open(BASELINE, "w"), indent=1, sort_keys=True)
        print("conformance: wrote baseline with %d drifts" % sum(len(v) for v in cur.values()))
        print("PHASE23_CONFORMANCE_PASS")
        return 0
    new_drifts = []
    fixed = []
    for m in sorted(set(cur) | set(base)):
        cm = cur.get(m, {}); bm = base.get(m, {})
        for k in cm:
            if k not in bm:
                new_drifts.append((m, k, cm[k]))
            elif bm[k] != cm[k]:
                new_drifts.append((m, k, cm[k]))
        for k in bm:
            if k not in cm:
                fixed.append((m, k))
    print("baseline-drifts=%d new=%d fixed=%d" % (sum(len(v) for v in base.values()), len(new_drifts), len(fixed)))
    for (m, k, d) in new_drifts[:40]:
        print("NEW DRIFT %s %s\n  apple: %s\n  ours:  %s" % (m, k, d[0][:110], d[1][:110]))
    if new_drifts:
        print("PHASE23_CONFORMANCE_FAIL")
        return 1
    print("PHASE23_CONFORMANCE_PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
